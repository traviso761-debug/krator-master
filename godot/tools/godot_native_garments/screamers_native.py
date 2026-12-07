"""Godot-Native Screamers (*Screamers of the Hexahedron & Fort Kalor*) Expansion Builder (`screamers_native.py`).

Expands `screamers` from 8 -> 12 symmetric `mpfb_male` + `mpfb_female` tiers across all 4 Broods:
  - Preserves all 8 existing `peoples.json` tiers (`tg_*`, `hc_*`, `rs_*`, `sm_*` using `scr_*` from `kit.json`)
  - Compiles 4 new bespoke Godot-native v2 1K PBR + `UV2` beveled M+F tiers (`4 x 6 x 2 = 48` garments, `scn_{m,f}_*`),
    coordinating colors & livery with Screamer acoustic weapons & shields in `props.json`:
      9. `hexahedron_echo_cantor`    — Hexahedron Acoustic Vault Echo-Cantor (`R: msh_screamer_whistling_staff_sling`)
     10. `rust_horn_berserker`       — Fort Kalor Rust-Horn Shock Berserker (`R: msh_screamer_megaphone_maul`, `L: msh_voth_drum_panel_shield`)
     11. `fumarole_ash_ambusher`     — Boiling-Bay Fumarole Ash & Ghostpipe Ambusher (`R: msh_screamer_tuning_fork_man_catcher`)
     12. `speaker_tower_arch_warden` — Hexahedron Speaker-Tower Arch-Warden (`R: msh_screamer_megaphone_maul`, `L: msh_voth_eclipse_carapace_shield`)
  - Emits isolated manifest `godot/tools/godot_native_garments/out/screamers_manifest.json` (`0` files in `core/charactermodels/`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/screamers_native.py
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
from garments.types.footwear import boots, sandal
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
# 1. SCREAMERS PALETTE & ON-DISK PATTERN SHEETS (`patterns/screamers/*`, `patterns/port/hazard`)
# ===========================================================================================================
SCN_PALETTE_HEX = {
    "scn_rust_oxide":     "#9c3d1e",
    "scn_bloodwood":      "#7c1c1c",
    "scn_kaolin_chalk":   "#dfd8ca",
    "scn_ironwood_dark":  "#2d1d16",
    "scn_howlbamboo":     "#9e8842",
    "scn_raffia_tan":     "#b89958",
    "scn_sulfur_ochre":   "#c7a822",
    "scn_fumarole_ash":   "#4a4742",
    "scn_kalor_iron":     "#34302e",
    "scn_rebar_dark":     "#1f1d1c",
    "scn_pvc_cyan":       "#229fb8",
    "scn_horn_brass":     "#b8883c",
    "scn_megaphone_gold": "#d8aa54",
    "scn_hazard_amber":   "#d8961e",
    "scn_tyre_soot":      "#222124",
    "scn_bladder_hide":   "#6d5b42",
}

SCN_PATTERNS = {
    "scn_dot_skull":      "screamers/dot-skull-hardwood",
    "scn_hide_figure":    "screamers/hide-figure",
    "scn_plastic_mosaic": "screamers/plastic-rust-mosaic",
    "scn_hazard":         "port/hazard",
}
_SCN_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        return rp
    return None


def verify_scn_patterns() -> None:
    for k, rel in SCN_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 1024:
            raise FileNotFoundError(f"Missing Screamer pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_scn_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.24) -> np.ndarray:
    if key not in _SCN_MOTIF_CACHE:
        rel = SCN_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _SCN_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _SCN_MOTIF_CACHE[key]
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
def scn_motif_scope():
    verify_scn_patterns()
    register_palette(SCN_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in SCN_PATTERNS:
            return _sample_scn_motif(base, w, h, fg, bg, aspect=aspect)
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


def _cuff_wraps(gid: str, paint: Any, f0: float = 0.50, f1: float = 0.95, bangle_paint: Any = None) -> List[Part]:
    out = []
    for side in (L, R):
        c28 = sleeve(f"{gid}_cuff_{side[0]}", side, paint, f0=f0, f1=f1, ease=0.0085, flare=0.003, rows=9, n=28)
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
            for kb, fb in enumerate((0.66, 0.84)):
                bg = sleeve(f"{gid}_coil{kb}_{side[0]}", side, bangle_paint, f0=fb - 0.04, f1=fb + 0.04, ease=0.0165, flare=0.001, rows=4, n=28)
                bg.role = "cuff"
                bg.side = side[0]
                _tag_pbr(bg, metallic=0.90, roughness=0.28)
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


def _safe_sandals(gid: str, sole_paint: Any, strap_paint: Any) -> List[Part]:
    pts = list(sandal(f"{gid}_snd", sole_paint, strap_paint))
    for pt in pts:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.000)
        if "strap" in getattr(pt, "name", ""):
            pt.role = "band"
    return pts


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
            megaphone_jut = 0.012 * (max(0.0, math.cos(az)) ** 3.5) * math.sin(math.pi * vf)
            Q[ri, cj] = c_ax + d_r * (r_skin + clearance + megaphone_jut)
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


def _scn_compile(gid: str, label: str, slot: str, parts: Sequence[Any], covers_hair: bool = False, covers_face: bool = False, legged: bool = False, open_torso: bool = False) -> Dict[str, Any]:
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
        culture="screamers",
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
# 3. SHARED SCREAMER PAINTS (`patterns/screamers/*`)
# ===========================================================================================================
def _p_plastic_mosaic(base: str = "scn_bloodwood", trim: str = "scn_pvc_cyan") -> Any:
    return P(base, 0.04, [
        B("top", 0.0, 0.018, "solid", trim),
        B("bottom", 0.0, 0.026, "scn_plastic_mosaic", trim, base),
    ], [
        PN(0.0, 1.0, "scn_plastic_mosaic", trim, base, 0.22),
    ], fabric="armor.ancient.hex_weave")


def _p_dot_skull(base: str = "scn_ironwood_dark", trim: str = "scn_kaolin_chalk") -> Any:
    return P(base, 0.05, [
        B("top", 0.0, 0.016, "solid", "scn_bloodwood"),
        B("bottom", 0.0, 0.028, "scn_dot_skull", trim, base),
    ], [
        PN(0.0, 1.0, "scn_dot_skull", trim, base, 0.22),
    ], fabric="leather.cuir_bouilli")


def _p_hide_figure(base: str = "scn_sulfur_ochre", trim: str = "scn_fumarole_ash") -> Any:
    return P(base, 0.06, [
        B("top", 0.0, 0.018, "solid", trim),
        B("bottom", 0.0, 0.032, "scn_hide_figure", "scn_bloodwood", base),
    ], [
        PN(0.0, 1.0, "scn_hide_figure", "scn_bloodwood", base, 0.24),
    ], fabric="hide.sealslick.oiled")


def _p_kalor_tread() -> Any:
    return P("scn_kalor_iron", 0.04, [
        B("top", 0.0, 0.015, "solid", "scn_rust_oxide"),
        B("bottom", 0.0, 0.018, "solid", "scn_hazard_amber"),
    ], [
        PN(0.0, 1.0, "scn_hazard", "scn_hazard_amber", "scn_kalor_iron", 0.16),
    ], fabric="armor.salvage.tread_plate")


def _p_horn_brass() -> Any:
    return P("scn_horn_brass", 0.03, [
        B("top", 0.0, 0.014, "solid", "scn_megaphone_gold"),
        B("bottom", 0.0, 0.016, "solid", "scn_rust_oxide"),
    ], fabric="metal.brass")


# ===========================================================================================================
# 4. FOUR NEW V2 1K PBR SCREAMER TIERS
# ===========================================================================================================
def build_screamers_expansion_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    p_mosaic = _p_plastic_mosaic()
    p_skull = _p_dot_skull()
    p_hide = _p_hide_figure()
    p_tread = _p_kalor_tread()
    p_brass = _p_horn_brass()
    p_raffia = P("scn_raffia_tan", 0.07, [B("bottom", 0.0, 0.024, "solid", "scn_bloodwood")], fabric="straw.reed.plaited")
    p_bamboo = P("scn_howlbamboo", 0.05, [B("bottom", 0.0, 0.018, "solid", "scn_ironwood_dark")], fabric="straw.plaited")
    p_tyre = leathery(P("scn_tyre_soot", 0.05, [B("bottom", 0.0, 0.014, "solid", "scn_rust_oxide")], fabric="rubber.tyre"))
    p_ash_wrap = P("scn_fumarole_ash", 0.06, [B("bottom", 0.0, 0.022, "solid", "scn_sulfur_ochre")], fabric="cloth.oiled.alkali")

    # -------------------------------------------------------------------------------------------------------
    # TIER 9: `hexahedron_echo_cantor` — Matched to `msh_screamer_whistling_staff_sling` (brass resonance!)
    # -------------------------------------------------------------------------------------------------------
    gid = f"scn_{s}_cantor_horn_mitre"
    dome_c = _tag_pbr(_spherical_skull_dome(f"{gid}_mitre", p_mosaic, f_brow=0.64, f_low=-0.09, ease=0.0180, crown_lift=0.0190), pattern="screamers/plastic-rust-mosaic")
    visor_c = _tag_pbr(_outside_in_faceplate(f"{gid}_dot_visor", p_skull, f_top=0.52, f_bot=0.06, span_pi=0.44, clearance=0.0195, solid=True), pattern="screamers/dot-skull-hardwood")
    a, b, up, bk, left = head_frame()
    bell_l = _tag_pbr(tube(f"{gid}_bell_l", [a + (b - a) * 0.68 + left * 0.078, a + (b - a) * 0.88 + left * 0.135], [0.014, 0.032], p_brass, n=12, rigid_joint="Head"), metallic=0.92, roughness=0.26)
    bell_r = _tag_pbr(tube(f"{gid}_bell_r", [a + (b - a) * 0.68 - left * 0.078, a + (b - a) * 0.88 - left * 0.135], [0.014, 0.032], p_brass, n=12, rigid_joint="Head"), metallic=0.92, roughness=0.26)
    items.append(_scn_compile(gid, "Hexahedron Twin-Gramophone Brass Mitre & Dot-Visor", "head", [dome_c, visor_c, bell_l, bell_r], covers_hair=True, covers_face=True))

    gid = f"scn_{s}_cantor_mosaic_vestment"
    trunk_c = _tag_pbr(torso_tube(f"{gid}_vestment", core.TOP - 0.004, core.WAIST - 0.056, 0.022, p_mosaic, n=52, rows=22), pattern="screamers/plastic-rust-mosaic")
    slv_c = _tag_pbr(_tapered_sleeves(gid, p_raffia, ease=0.015, ease_end=0.0078, f_end=0.76))
    _pre_expand_trunk_for_sleeves(trunk_c, slv_c)
    gor_c = _tag_pbr(_proud_shawl(f"{gid}_chime_collar", 0.108, p_brass, [trunk_c], drop=0.088, scallop=0.010), metallic=0.92, roughness=0.26)
    sash_c = _tag_pbr(_proud_crossed_sash(f"{gid}_cable_sash", p_skull, [trunk_c, gor_c], width=0.052), pattern="screamers/dot-skull-hardwood")
    belt_c = _tag_pbr(_proud_belt(f"{gid}_belt", core.WAIST + 0.022, core.WAIST - 0.038, p_brass, [trunk_c, sash_c]), metallic=0.90, roughness=0.28)
    cone_c = _tag_pbr(_centerline_disc(f"{gid}_speaker_cone", core.CHEST - 0.014, 0.036, p_brass, [trunk_c, gor_c]), metallic=0.94, roughness=0.24)
    items.append(_scn_compile(gid, "Plastic-Rust Mosaic Liturgical Vestment & Brass Speaker Collar", "torso", [trunk_c, slv_c, gor_c, sash_c, belt_c, cone_c]))

    gid = f"scn_{s}_cantor_brass_cuffs"
    cuffs_c = _cuff_wraps(gid, p_mosaic, f0=0.48, f1=0.95, bangle_paint=p_brass)
    items.append(_scn_compile(gid, "Coiled Brass Speaker-Wire & Mosaic Cantor Cuffs", "gloves", cuffs_c))

    gid = f"scn_{s}_cantor_pleated_kilt"
    kilt_c = pf.forged_pteruges_skirt(gid, p_raffia, p_ash_wrap, metal_trim_paint=p_brass, z_bot=core.KNEE + 0.055, n_straps=16, with_tassets=False)
    items.append(_scn_compile(gid, "Plaited Raffia & Brass-Chime Acoustic Vault Kilt", "legs", kilt_c, legged=True))

    gid = f"scn_{s}_cantor_coil_sandals"
    snd_c = _safe_sandals(gid, p_tyre, p_raffia)
    items.append(_scn_compile(gid, "Vulcanized Cable-Sole & Liana Terrace Sandals", "feet", snd_c))

    gid = f"scn_{s}_cantor_resonator_pipes"
    pad_c, pm_c = _dorsal_pad(gid, p_skull, size=(0.19, 0.042, 0.23))
    chest_box, c_cb = _dorsal_box(f"{gid}_soundbox", pm_c, -0.03, 0.0, 0.20, 0.16, 0.065, p_mosaic, sink=0.003)
    pipes_c = []
    for k_p, (dx_p, top_z) in enumerate(((-0.072, 0.19), (-0.036, 0.24), (0.0, 0.28), (0.036, 0.24), (0.072, 0.19))):
        pp = tube(f"{gid}_organ_pipe_{k_p}", [
            c_cb + np.array([dx_p, 0.025, 0.02]),
            c_cb + np.array([dx_p * 1.12, 0.038, top_z]),
        ], [0.013, 0.021], p_brass, n=10, rigid_joint="Spine2")
        _tag_pbr(pp, metallic=0.92, roughness=0.26)
        pipes_c.append(pp)
    items.append(_scn_compile(gid, "Five-Pipe Brass Hexahedron Echo-Resonator Organ Rack", "back", _lock_dorsal([pad_c, chest_box, pipes_c])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 10: `rust_horn_berserker` — Matched to `msh_screamer_megaphone_maul` + `msh_voth_drum_panel_shield`
    # -------------------------------------------------------------------------------------------------------
    gid = f"scn_{s}_berserker_skull_helm"
    dome_r = _tag_pbr(_spherical_skull_dome(f"{gid}_helm", p_tread, f_brow=0.64, f_low=-0.09, ease=0.0185, crown_lift=0.0190), pattern="port/hazard", metallic=0.84, roughness=0.40)
    jaw_r = _tag_pbr(_outside_in_faceplate(f"{gid}_jaw_grille", p_skull, f_top=0.42, f_bot=-0.08, span_pi=0.48, clearance=0.0200, solid=True), pattern="screamers/dot-skull-hardwood")
    horn_rl = _tag_pbr(tube(f"{gid}_megahorn_l", [a + (b - a) * 0.62 + left * 0.082, a + (b - a) * 0.78 + left * 0.150 - bk * 0.04], [0.016, 0.036], p_brass, n=12, rigid_joint="Head"), metallic=0.88, roughness=0.32)
    horn_rr = _tag_pbr(tube(f"{gid}_megahorn_r", [a + (b - a) * 0.62 - left * 0.082, a + (b - a) * 0.78 - left * 0.150 - bk * 0.04], [0.016, 0.036], p_brass, n=12, rigid_joint="Head"), metallic=0.88, roughness=0.32)
    items.append(_scn_compile(gid, "Fort Kalor Rust-Skull Casque & Twin Megaphone Ear-Horns", "head", [dome_r, jaw_r, horn_rl, horn_rr], covers_hair=True, covers_face=True))

    gid = f"scn_{s}_berserker_tread_harness"
    cuir_r, ov_fn_r = pf.forged_cuirass(gid, p_tread, trim_paint=p_brass, style="uruk_slab", ease=0.024, plackart=True, rivets=True)
    _tag_pbr(cuir_r, pattern="port/hazard", metallic=0.85, roughness=0.40)
    slv_r = _tag_pbr(_tapered_sleeves(gid, p_skull, ease=0.016, ease_end=0.0078), pattern="screamers/dot-skull-hardwood")
    _pre_expand_trunk_for_sleeves(cuir_r, slv_r)
    ov_r = _tag_pbr(ov_fn_r(cuir_r), metallic=0.88, roughness=0.34)
    gor_r = _tag_pbr(_proud_shawl(f"{gid}_gorget", 0.102, p_skull, [cuir_r] + _flat([ov_r]), drop=0.080), pattern="screamers/dot-skull-hardwood")
    belt_r = _tag_pbr(_proud_belt(f"{gid}_belt", core.WAIST + 0.024, core.WAIST - 0.040, p_tyre, [cuir_r] + _flat([ov_r])))
    buck_r = _tag_pbr(_centerline_disc(f"{gid}_megaphone_boss", core.WAIST - 0.008, 0.036, p_brass, [cuir_r, belt_r]), metallic=0.90, roughness=0.28)
    paul_r = _tag_pbr(pf.forged_pauldrons(gid, p_tread, trim_paint=p_brass, lames=3, haute_piece=True, ease=0.025), metallic=0.85, roughness=0.40)
    items.append(_scn_compile(gid, "Fort Kalor Rusted Tread-Plate Cuirass & Dot-Skull Gorget", "torso", [cuir_r, slv_r, ov_r, gor_r, belt_r, buck_r, paul_r]))

    gid = f"scn_{s}_berserker_rebar_gauntlets"
    glv_r = pf.forged_plate_gauntlets(gid, p_tread, p_brass, finger_paint=p_tyre, couter=True, f0=0.40)
    items.append(_scn_compile(gid, "Welded Rebar & Brass-Knuckle Berserker Gauntlets", "gloves", glv_r))

    gid = f"scn_{s}_berserker_dot_tassets"
    kilt_r = pf.forged_pteruges_skirt(gid, p_skull, p_tyre, metal_trim_paint=p_brass, z_bot=core.KNEE + 0.055, n_straps=14, with_tassets=True, tasset_paint=p_tread)
    _tag_pbr(kilt_r[1], pattern="screamers/dot-skull-hardwood")
    items.append(_scn_compile(gid, "Dot-Skull Hardwood Slat Kilt & Kalor Tread-Plate Tassets", "legs", kilt_r, legged=True))

    gid = f"scn_{s}_berserker_tread_greaves"
    bt_r = pf.forged_greaves_and_sabatons(gid, p_tread, trim_paint=p_brass, boot_leather_paint=p_tyre, poleyn=True, sabatons=True)
    items.append(_scn_compile(gid, "Kalor Scrap-Hull Sabatons & Spiked Rebar Greaves", "feet", bt_r))

    gid = f"scn_{s}_berserker_siren_rack"
    pad_r, pm_r = _dorsal_pad(gid, p_tyre, size=(0.19, 0.042, 0.23))
    siren_box, c_sr = _dorsal_box(f"{gid}_siren_housing", pm_r, 0.0, 0.0, 0.18, 0.22, 0.075, p_tread, sink=0.003)
    siren_drum = rosette(f"{gid}_siren_rotor", c_sr + np.array([0.0, 0.042, 0.02]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.056, p_brass, n=16, thick=0.020, rigid_joint="Spine2")
    _tag_pbr(siren_drum, metallic=0.90, roughness=0.28)
    flare_top = _tag_pbr(tube(f"{gid}_siren_horn", [c_sr + np.array([0.0, 0.03, 0.09]), c_sr + np.array([0.0, 0.05, 0.22])], [0.018, 0.042], p_brass, n=12, rigid_joint="Spine2"), metallic=0.90, roughness=0.28)
    items.append(_scn_compile(gid, "Hand-Cranked Kalor Air-Raid Siren & Megaphone Trophy Rack", "back", _lock_dorsal([pad_r, siren_box, siren_drum, flare_top])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 11: `fumarole_ash_ambusher` — Matched to `msh_screamer_tuning_fork_man_catcher`
    # -------------------------------------------------------------------------------------------------------
    gid = f"scn_{s}_ambusher_sulfur_cowl"
    dome_f = _tag_pbr(_spherical_skull_dome(f"{gid}_hood", p_hide, f_brow=0.64, f_low=-0.10, ease=0.0180, crown_lift=0.0180, bulge=0.006), pattern="screamers/hide-figure")
    mask_f = _tag_pbr(_outside_in_faceplate(f"{gid}_breather", p_ash_wrap, f_top=0.40, f_bot=-0.08, span_pi=0.46, clearance=0.0195, solid=False))
    filt_l = tube(f"{gid}_filt_l", [a + (b - a) * 0.20 + left * 0.052 - bk * 0.095, a + (b - a) * 0.12 + left * 0.085 - bk * 0.125], [0.016, 0.020], p_bamboo, n=10, rigid_joint="Head")
    filt_r = tube(f"{gid}_filt_r", [a + (b - a) * 0.20 - left * 0.052 - bk * 0.095, a + (b - a) * 0.12 - left * 0.085 - bk * 0.125], [0.016, 0.020], p_bamboo, n=10, rigid_joint="Head")
    items.append(_scn_compile(gid, "Oiled Sulfur-Hide Fumarole Cowl & Howlbamboo Filter-Tubes", "head", [dome_f, mask_f, filt_l, filt_r], covers_hair=True, covers_face=True))

    gid = f"scn_{s}_ambusher_hide_jerkin"
    trunk_f = _tag_pbr(torso_tube(f"{gid}_jerkin", core.TOP - 0.004, core.WAIST - 0.056, 0.022, p_hide, n=52, rows=22), pattern="screamers/hide-figure")
    slv_f = _tag_pbr(_tapered_sleeves(gid, p_ash_wrap, ease=0.015, ease_end=0.0078))
    _pre_expand_trunk_for_sleeves(trunk_f, slv_f)
    poncho_f = _tag_pbr(_proud_shawl(f"{gid}_mist_capelet", 0.112, p_hide, [trunk_f], drop=0.092, scallop=0.010), pattern="screamers/hide-figure")
    sash_f = _tag_pbr(_proud_crossed_sash(f"{gid}_culm_bandolier", p_bamboo, [trunk_f, poncho_f], width=0.054))
    belt_f = _tag_pbr(_proud_belt(f"{gid}_belt", core.WAIST + 0.022, core.WAIST - 0.038, p_skull, [trunk_f, sash_f]), pattern="screamers/dot-skull-hardwood")
    fork_badge = _tag_pbr(_centerline_disc(f"{gid}_tuning_seal", core.WAIST - 0.008, 0.032, p_brass, [trunk_f, belt_f]), metallic=0.90, roughness=0.28)
    items.append(_scn_compile(gid, "Sulfur-Cured Hide-Figure Ambusher Jerkin & Howlbamboo Bandolier", "torso", [trunk_f, slv_f, poncho_f, sash_f, belt_f, fork_badge]))

    gid = f"scn_{s}_ambusher_culm_wraps"
    glv_f = _sealed_gloves(gid, p_bamboo, p_ash_wrap, finger_paint=p_tyre, f0=0.42, ease=0.0160)
    items.append(_scn_compile(gid, "Lashed Howlbamboo Splint Bracers & Scald-Proof Mitts", "gloves", glv_f))

    gid = f"scn_{s}_ambusher_ash_leggings"
    tr_f = _tag_pbr(_tucked_trousers(gid, p_ash_wrap, ease=0.012, ease_end=0.0078, bag=0.007))
    items.append(_scn_compile(gid, "Alkali-Oiled Fumarole Stalker Leggings", "legs", tr_f, legged=True))

    gid = f"scn_{s}_ambusher_fumarole_boots"
    bt_f = _welt_boots(gid, p_tyre, p_hide, cuff_paint=p_bamboo, top=0.36, ease_top=0.0090)
    items.append(_scn_compile(gid, "Sulfur-Hide & Tyre-Sole Boiling-Coast Boots", "feet", bt_f))

    gid = f"scn_{s}_ambusher_vent_quiver"
    pad_f, pm_f = _dorsal_pad(gid, p_ash_wrap, size=(0.19, 0.042, 0.23))
    rack_f, _ = _dorsal_box(f"{gid}_culm_frame", pm_f, 0.0, 0.0, 0.18, 0.22, 0.050, p_bamboo, sink=0.003)
    pot_blob, _ = _mount_blob_on_pad(f"{gid}_sulfur_gourd", pm_f, -0.04, -0.042, (0.10, 0.10, 0.12), p_hide, sink=-0.024)
    culm_1 = tube(f"{gid}_culm_1", [pm_f + np.array([0.042, 0.018, -0.10]), pm_f + np.array([0.052, 0.032, 0.17])], 0.022, p_bamboo, n=10, rigid_joint="Spine2")
    culm_2 = tube(f"{gid}_culm_2", [pm_f + np.array([0.076, 0.014, -0.09]), pm_f + np.array([0.086, 0.028, 0.14])], 0.018, p_bamboo, n=10, rigid_joint="Spine2")
    items.append(_scn_compile(gid, "Sulfur-Smoke Gourd & Twin Ghostpipe Dart-Culm Quiver", "back", _lock_dorsal([pad_f, rack_f, pot_blob, culm_1, culm_2])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 12: `speaker_tower_arch_warden` — Matched to `msh_screamer_megaphone_maul` + `msh_voth_eclipse_carapace_shield`
    # -------------------------------------------------------------------------------------------------------
    gid = f"scn_{s}_archwarden_speaker_crest"
    dome_a = _tag_pbr(_spherical_skull_dome(f"{gid}_helm", p_brass, f_brow=0.64, f_low=-0.09, ease=0.0185, crown_lift=0.0190), metallic=0.90, roughness=0.28)
    mask_a = _tag_pbr(_outside_in_faceplate(f"{gid}_acoustic_mask", p_mosaic, f_top=0.54, f_bot=-0.06, span_pi=0.47, clearance=0.0200, solid=True), pattern="screamers/plastic-rust-mosaic")
    brim_a = _tag_pbr(brim(f"{gid}_halo_brim", 0.65, 0.038, p_tread, ease=0.019, lift=0.014, rows=4), metallic=0.86, roughness=0.36)
    brim_a.rigid_joint = "Head"
    items.append(_scn_compile(gid, "Arch-Warden Brass Acoustic Mask & Speaker-Halo Casque", "head", [dome_a, mask_a, brim_a], covers_hair=True, covers_face=True))

    gid = f"scn_{s}_archwarden_hex_cuirass"
    cuir_a, ov_fn_a = pf.forged_cuirass(gid, p_mosaic, trim_paint=p_brass, style="ancient_hex", ease=0.024, plackart=True, rivets=True)
    _tag_pbr(cuir_a, pattern="screamers/plastic-rust-mosaic")
    slv_a = _tag_pbr(_tapered_sleeves(gid, p_skull, ease=0.015, ease_end=0.0078), pattern="screamers/dot-skull-hardwood")
    _pre_expand_trunk_for_sleeves(cuir_a, slv_a)
    ov_a = _tag_pbr(ov_fn_a(cuir_a), metallic=0.92, roughness=0.26)
    gor_a = _tag_pbr(_proud_shawl(f"{gid}_collar", 0.106, p_brass, [cuir_a] + _flat([ov_a]), drop=0.084), metallic=0.92, roughness=0.26)
    belt_a = _tag_pbr(_proud_belt(f"{gid}_belt", core.WAIST + 0.024, core.WAIST - 0.040, p_tread, [cuir_a] + _flat([ov_a])), metallic=0.86, roughness=0.38)
    disc_a = _tag_pbr(_centerline_disc(f"{gid}_hex_medallion", core.WAIST - 0.008, 0.036, p_brass, [cuir_a, belt_a]), metallic=0.94, roughness=0.24)
    paul_a = _tag_pbr(pf.forged_pauldrons(gid, p_brass, trim_paint=p_tread, lames=3, haute_piece=True, ease=0.025), metallic=0.90, roughness=0.28)
    items.append(_scn_compile(gid, "Hexahedron Speaker-Grille Cuirass & Treasure-Collar Pauldrons", "torso", [cuir_a, slv_a, ov_a, gor_a, belt_a, disc_a, paul_a]))

    gid = f"scn_{s}_archwarden_conduit_vambraces"
    glv_a = _sealed_gloves(gid, p_brass, p_skull, finger_paint=p_tyre, f0=0.40, ease=0.0165)
    vamb_a = _tag_pbr(pf.forged_vambraces(gid, p_brass, trim_paint=p_tread, couter=True), metallic=0.90, roughness=0.28)
    items.append(_scn_compile(gid, "Braided-Conduit & Brass Resonance Vambrace Gauntlets", "gloves", glv_a + vamb_a))

    gid = f"scn_{s}_archwarden_mosaic_tassets"
    kilt_a = pf.forged_pteruges_skirt(gid, p_mosaic, p_ash_wrap, metal_trim_paint=p_brass, z_bot=core.KNEE + 0.055, n_straps=16, with_tassets=True, tasset_paint=p_brass)
    _tag_pbr(kilt_a[1], pattern="screamers/plastic-rust-mosaic")
    items.append(_scn_compile(gid, "Plastic-Rust Mosaic Pteruges & Chased-Brass Thigh Tassets", "legs", kilt_a, legged=True))

    gid = f"scn_{s}_archwarden_hull_sabatons"
    bt_a = pf.forged_greaves_and_sabatons(gid, p_brass, trim_paint=p_tread, boot_leather_paint=p_tyre, poleyn=True, sabatons=True)
    items.append(_scn_compile(gid, "Hexahedron Brass-Keeled Greaves & Hull-Plate Sabatons", "feet", bt_a))

    gid = f"scn_{s}_archwarden_tower_pylon"
    pad_a, pm_a = _dorsal_pad(gid, p_tread, size=(0.19, 0.042, 0.23))
    pylon_box, c_py = _dorsal_box(f"{gid}_pylon_mast", pm_a, 0.02, 0.0, 0.14, 0.28, 0.055, p_tread, sink=0.003)
    cone_l = _tag_pbr(tube(f"{gid}_tower_cone_l", [c_py + np.array([-0.02, 0.03, 0.11]), c_py + np.array([-0.10, 0.05, 0.17])], [0.016, 0.042], p_brass, n=12, rigid_joint="Spine2"), metallic=0.92, roughness=0.26)
    cone_r = _tag_pbr(tube(f"{gid}_tower_cone_r", [c_py + np.array([0.02, 0.03, 0.11]), c_py + np.array([0.10, 0.05, 0.17])], [0.016, 0.042], p_brass, n=12, rigid_joint="Spine2"), metallic=0.92, roughness=0.26)
    items.append(_scn_compile(gid, "Dorsal Hexahedron Twin-Loudspeaker Broadcast Pylon", "back", _lock_dorsal([pad_a, pylon_box, cone_l, cone_r])))

    return items


# ===========================================================================================================
# 5. 12-TIER `peoples.json` OVERRIDE BUILDER (PRESERVING EXISTING 8 TIERS + ADDING 4 NEW V2 TIERS)
# ===========================================================================================================
def _build_people_entry() -> Dict[str, Any]:
    peoples_data = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_sc = copy.deepcopy(next(p for p in peoples_data if p["id"] == "screamers"))

    base_sc["tiers"] = [
        ["tg_speaker_elder",          0.08],
        ["tg_hex_warden",             0.10],
        ["hc_reed_piper",             0.09],
        ["hc_net_catcher",            0.10],
        ["rs_megaphone_brute",        0.09],
        ["rs_rebar_warchief",         0.08],
        ["sm_whistle_raider",         0.08],
        ["sm_fumarole_stalker",       0.08],
        ["hexahedron_echo_cantor",    0.08],
        ["rust_horn_berserker",       0.08],
        ["fumarole_ash_ambusher",     0.07],
        ["speaker_tower_arch_warden", 0.07],
    ]
    base_sc["tier_labels"].update({
        "hexahedron_echo_cantor":    "Hexahedron Acoustic Vault Echo-Cantor (Talk-Good Brood)",
        "rust_horn_berserker":       "Fort Kalor Rust-Horn Shock Berserker (Rust-Skull Brood)",
        "fumarole_ash_ambusher":     "Boiling-Bay Fumarole Ash & Ghostpipe Ambusher (Scald-Mist Brood)",
        "speaker_tower_arch_warden": "Hexahedron Speaker-Tower Arch-Warden (Hexahedron Brood)",
    })

    for sex_key, s in (("male", "m"), ("female", "f")):
        if "tg_hex_warden" in base_sc["outfits"][sex_key]:
            base_sc["outfits"][sex_key]["tg_hex_warden"]["hold"] = {
                "R": "scr_kalor_scrap_spear",
                "L": "scr_kalor_skull_scrap_shield",
            }
        if "rs_rebar_warchief" in base_sc["outfits"][sex_key]:
            base_sc["outfits"][sex_key]["rs_rebar_warchief"]["hold"] = {
                "R": "msh_screamer_megaphone_maul",
                "L": "scr_kalor_skull_scrap_shield",
            }
        base_sc["outfits"][sex_key].update({
            "hexahedron_echo_cantor": {
                "head":   f"scn_{s}_cantor_horn_mitre",
                "torso":  f"scn_{s}_cantor_mosaic_vestment",
                "gloves": f"scn_{s}_cantor_brass_cuffs",
                "legs":   f"scn_{s}_cantor_pleated_kilt",
                "feet":   f"scn_{s}_cantor_coil_sandals",
                "back":   f"scn_{s}_cantor_resonator_pipes",
                "hold":   {"R": "msh_screamer_whistling_staff_sling"},
            },
            "rust_horn_berserker": {
                "head":   f"scn_{s}_berserker_skull_helm",
                "torso":  f"scn_{s}_berserker_tread_harness",
                "gloves": f"scn_{s}_berserker_rebar_gauntlets",
                "legs":   f"scn_{s}_berserker_dot_tassets",
                "feet":   f"scn_{s}_berserker_tread_greaves",
                "back":   f"scn_{s}_berserker_siren_rack",
                "hold":   {"R": "msh_screamer_megaphone_maul", "L": "scr_kalor_skull_scrap_shield"},
            },
            "fumarole_ash_ambusher": {
                "head":   f"scn_{s}_ambusher_sulfur_cowl",
                "torso":  f"scn_{s}_ambusher_hide_jerkin",
                "gloves": f"scn_{s}_ambusher_culm_wraps",
                "legs":   f"scn_{s}_ambusher_ash_leggings",
                "feet":   f"scn_{s}_ambusher_fumarole_boots",
                "back":   f"scn_{s}_ambusher_vent_quiver",
                "hold":   {"R": "msh_screamer_tuning_fork_man_catcher"},
            },
            "speaker_tower_arch_warden": {
                "head":   f"scn_{s}_archwarden_speaker_crest",
                "torso":  f"scn_{s}_archwarden_hex_cuirass",
                "gloves": f"scn_{s}_archwarden_conduit_vambraces",
                "legs":   f"scn_{s}_archwarden_mosaic_tassets",
                "feet":   f"scn_{s}_archwarden_hull_sabatons",
                "back":   f"scn_{s}_archwarden_tower_pylon",
                "hold":   {"R": "msh_screamer_megaphone_maul", "L": "scr_kalor_skull_scrap_shield"},
            },
        })
    base_sc["godot_native"] = True
    return base_sc


def main() -> None:
    t0 = time.perf_counter()
    with scn_motif_scope():
        print("[screamers_native] Compiling 24 mpfb_male Screamer expansion garments (4 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_screamers_expansion_for_sex("m")
        _compiler._PATTERN_PBR_CACHE.clear()
        _compiler._LIB_PBR_CACHE.clear()
        gc.collect()

        print("[screamers_native] Compiling 24 mpfb_female Screamer expansion garments (4 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_screamers_expansion_for_sex("f")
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
        culture_id="screamers",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
