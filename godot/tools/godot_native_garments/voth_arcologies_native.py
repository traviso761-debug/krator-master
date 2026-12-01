"""Godot-Native Voth Arcologies (`Drum & Torus · Twin Arcologies & Auxiliaries`) Expansion (`voth_arcologies_native.py`).

Expands `voth_arcologies` from `7 -> 12` symmetric `mpfb_male` + `mpfb_female` tiers:
  - Preserves all 7 existing `peoples.json` tiers (`drum_fin_rigger` .. `aux_scyvoi_outrider`), their `42` male +
    `42` female `arc_{m,f}_*` items in `kit.json`, their `region` tags, `beard` locks, and `hold` loadouts.
  - Compiles **5 new symmetric M+F Godot-native v2 1K PBR + `UV2` beveled tiers = `60` bespoke garments**
    (`30` `mpfb_male` + `30` `mpfb_female` `van_{m,f}_*.{glb,gshapes.bin}`):
      1. `drum_barrel_shield_brawler`    (`region: "scrap_vothic"`, equips `msh_voth_drum_rail_sword` +
                                          `msh_voth_drum_barrel_shield` + `msh_voth_drum_rail_sword_scabbard`)
      2. `under_drum_salvage_broker`     (`region: "arcology_civilian"`, equips `msh_voth_drum_curved_blade` +
                                          `msh_voth_drum_panel_shield`)
      3. `torus_canopy_graft_tender`     (`region: "arcology_civilian"`, equips `scyvoi_kumis_horn_flask`)
      4. `drum_ordinator_bastion_guard`  (`region: "scrap_vothic"`, equips `msh_voth_drum_rail_sword` +
                                          `msh_voth_drum_door_shield` + `msh_voth_drum_rail_sword_scabbard`)
      5. `aux_hetanini_boarding_captain` (`region: "crown_auxiliary"`, equips `msh_isl_shark_knuckle_trident` +
                                          `msh_isl_kapkap_shield`)
  - Emits isolated manifest `godot/tools/godot_native_garments/out/voth_arcologies_manifest.json` (`sum == 1.000000`).
  - Strict Canon: ZERO House Redoran bulbous raw-chitin carapaces (`armor.lamellar.chitin` / `chitin.*` banned).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/voth_arcologies_native.py
"""
from __future__ import annotations

from contextlib import contextmanager
import copy
import json
import math
import os
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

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
    write_culture_manifest,
)
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame
from garments.paint import P, B, PN
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, crown_band, brim, crest, horn
from garments.types.accoutrements import tube as _acc_tube, rosette
from garments.types import plate_forge as pf


CULTURE_ID = "voth_arcologies"
BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. PALETTE & ON-DISK PATTERN BINDINGS (Coordinated with `msh_voth_drum_*` & `voth/*` + `islander/*`)
# ===========================================================================================================
VAN_PALETTE_HEX: Dict[str, str] = {
    "van_barrel_rust":    "#62422c",  # Rusted Drum oil-barrel & road-plate steel (`#62462a` match)
    "van_oxblood_cord":   "#482826",  # Dark oxblood rail-sword grip & barrel-shield paint (`#462a2a` match)
    "van_soot_tyre":      "#18181c",  # Vulcanized truck-tyre & conveyor rubber (`#0e0e0e` match)
    "van_rail_steel":     "#7c8086",  # Ground arcology monorail & hatch steel (`#7e7e7e` match)
    "van_louver_alloy":   "#b5bec6",  # Brushed Ancient arcology louver aluminum-titanium
    "van_ash_white":      "#eae4da",  # Dripping ash-white Vothic diamond blazon & tax-tally chalk
    "van_blitrit_purple": "#4d1462",  # Imperial Blïtrit blood-reed purple service sash
    "van_plum_dark":      "#2a0e36",  # Deep shadowed Vothic plum
    "van_tzun_gold":      "#dfb038",  # Gleaming Tzun solar gold & Crown Auxiliary trim
    "van_citadel_brass":  "#b68d3c",  # Hammered Ordinator bastion brass
    "van_bone_paste":     "#d2bd96",  # Calcined architectural ash-paste (strictly non-chitin!)
    "van_ord_emerald":    "#1c6b54",  # Ordinator citadel emerald-verdigris
    "van_poly_canvas":    "#565c53",  # Reclaimed Ancient utility polymer canvas
    "van_canopy_olive":   "#4b5c36",  # Rinkvolk upper-torus waxed orchard linen
    "van_reed_straw":     "#bfa062",  # Plaited Torus river-reed & scion basketry
    "van_tapa_bark":      "#c4a678",  # Hetānini Sikau beaten bark-cloth tapa
    "van_ikat_indigo":    "#1c2f54",  # Hetānini Hinggi-ikat maritime indigo
    "van_ikat_madder":    "#8e2c24",  # Hetānini Hinggi-ikat rust-crimson
    "van_nacre_shell":    "#e6ece8",  # Iridescent pearl-shell kapkap inlay
}

VAN_PATTERNS: Dict[str, str] = {
    "van_blitrit":   "voth/blitrit-diamond-brocade",
    "van_damask":    "voth/damask-purple-gold",
    "van_ordinator": "voth/ordinator-emerald-frieze",
    "van_banner":    "voth/banner-ordinator",
    "van_tile_grn":  "voth/tile-green-glazed",
    "van_ikat":      "islander/kautoa-hinggi-ikat",
    "van_tapa":      "islander/hukoa-tapa-bark",
}
_VAN_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 2048:
        return rp
    return None


def verify_van_patterns() -> None:
    for k, rel in VAN_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_van_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.24) -> np.ndarray:
    if key not in _VAN_MOTIF_CACHE:
        rel = VAN_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _VAN_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _VAN_MOTIF_CACHE[key]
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
def van_motif_scope():
    verify_van_patterns()
    register_palette(VAN_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in VAN_PATTERNS:
            return _sample_van_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. GEOMETRY & CONFORMANCE HELPERS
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


def _van_sleeves(gid: str, paint: Any, ease: float = 0.016, ease_end: float = 0.0078, f_end: float = 0.84) -> List[Part]:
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


def _proud_shawl(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.088, clearance: float = 0.0098) -> Part:
    sh = collar_disc(name, min(float(width), 0.120), paint, drop=min(float(drop), 0.100), rows=9, n=52, scallop=0.0, ease=0.022)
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


def _centerline_disc(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any) -> Part:
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    tx = float(c2[0])
    y_front = -0.140
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - tx) <= 0.018) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.022) & (surf[:, 1] < -0.03)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    n_out = np.array([0.0, -1.0, 0.0], dtype=np.float64)
    side_v = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    p_ctr = np.array([tx, y_front - 0.0042, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=16, thick=0.011)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _van_cuff_wraps(gid: str, paint: Any, bangle_paint: Any = None) -> List[Part]:
    out = []
    for side in (L, R):
        c28 = sleeve(f"{gid}_cuff_{side[0]}", side, paint, f0=0.48, f1=0.95, ease=0.0085, flare=0.003, rows=9, n=28)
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
            bg = sleeve(f"{gid}_bng_{side[0]}", side, bangle_paint, f0=0.72, f1=0.80, ease=0.0165, flare=0.001, rows=4, n=28)
            bg.role = "cuff"
            bg.side = side[0]
            out.append(bg)
    return out


def _van_sealed_gloves(gid: str, cuff_paint: Any, hand_paint: Any, finger_paint: Any = None, f0: float = 0.44, ease: float = 0.0155) -> List[Part]:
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


def _van_trousers(gid: str, paint: Any, bag: float = 0.006) -> List[Part]:
    pts = list(trousers(gid, paint, ease=0.013, ease_end=0.0078, cuff=core.ANKLE + 0.026, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _van_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.36) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=0.0090, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0015)
    return bt


def _spherical_skull_dome(name: str, paint: Any, f_brow: float = 0.64, f_low: float = -0.09, ease: float = 0.0178, crown_lift: float = 0.0185) -> Part:
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.635)
    ease_use = max(float(ease), 0.0168)
    z_skull_apex = float(core.CO[:, 2].max())
    z_cap_max = z_skull_apex + min(float(crown_lift), 0.0205)

    c_sph = a + (b - a) * 0.54
    h_top = first_hit(c_sph, up)
    r_top = (float(h_top) if (h_top is not None and 0.05 < h_top < 0.18) else 0.112) + min(float(crown_lift), 0.0190)
    apex = c_sph + up * r_top
    if float(apex[2]) > z_cap_max:
        apex[2] = z_cap_max

    rows, n = 16, 40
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
        phi0 = math.atan2(float(np.dot(v0, up)), max(float(np.dot(v0, d)), 1e-4))
        phi_top = 0.5 * math.pi - 0.035
        for i in range(1, rows):
            u = i / float(rows - 1)
            phi = phi0 + (phi_top - phi0) * u
            if phi < 0.04:
                z_cur = float(c_sph[2]) + math.tan(phi) * r_eq[j] if phi > -0.65 else (float(rim_pts[j, 2]) + (float(c_sph[2]) - float(rim_pts[j, 2])) * (u / 0.45))
                z_cur = max(float(rim_pts[j, 2]), min(float(c_sph[2]) + 0.008, z_cur))
                f_eqv = (z_cur - float(a[2])) / max(float(b[2] - a[2]), 0.16)
                hh = first_hit(a + (b - a) * max(f_eqv, 0.18), d)
                rr = (float(hh) if (hh is not None and 0.040 < hh < 0.155) else (r_eq[j] - ease_use)) + ease_use
                pt = np.array([float(c_sph[0]), float(c_sph[1]), z_cur]) + d * rr
            else:
                u_sph = d * math.cos(phi) + up * math.sin(phi)
                u_sph /= max(float(np.linalg.norm(u_sph)), 1e-9)
                hs = first_hit(c_sph, u_sph)
                rs_base = float(hs) if (hs is not None and 0.045 < hs < 0.165) else (r_eq[j] - ease_use)
                s_top = math.sin(phi) ** 2
                pt = c_sph + u_sph * (rs_base + (1.0 - s_top) * ease_use + s_top * min(float(crown_lift), 0.0190))
            if float(pt[2]) > z_cap_max:
                pt[2] = z_cap_max
            Q[i, j] = pt
    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _outside_in_war_mask(name: str, paint: Any, f_top: float = 0.66, f_bot: float = -0.08) -> Part:
    """Outside-in raycast Ordinator-bastion brass & calcined-paste war-mask (`>= +19.5 mm` nose clearance!)."""
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    R_v, C_v = 13, 25
    Q = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-0.48 * math.pi, 0.48 * math.pi, C_v)
    for ri in range(R_v):
        vf = ri / float(R_v - 1)
        f_cur = f_top * (1.0 - vf) + f_bot * vf
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.195) else 0.112
            u_mid = max(0.0, math.cos(az)) ** 2.2
            brow_m = 0.0065 * math.exp(-(((vf - 0.18) / 0.08) ** 2)) * u_mid
            nose_m = 0.0105 * math.exp(-(((vf - 0.46) / 0.16) ** 2)) * (max(0.0, math.cos(az)) ** 5.0)
            Q[ri, cj] = c_ax + d_r * (r_skin + 0.0195 + brow_m + nose_m)
    hc = a + up * (0.50 * h_span)
    return pf.solidify_plate_grid(name, Q, paint, ref_origin=hc, thick=0.0040, rim_lip=0.0016, rigid_joint="Head")


def _dorsal_pad(gid: str, pad_paint: Any, size: Tuple[float, float, float] = (0.19, 0.042, 0.23), host_torso: Any = None) -> Tuple[List[Part], np.ndarray]:
    zc = core.CHEST - 0.012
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
            Q[r_i, j] = [xx, y_mount - 0.0020 * ((x_raw / max(hw, 1e-4)) ** 2), zz]
        for j, x_raw in enumerate(xs_b):
            xx = x_raw * taper * 0.92
            hd = first_hit(np.array([xx, 0.36, zz], dtype=np.float64), np.array([0.0, -1.0, 0.0]), maxd=0.34, bvh=core.BVH_T)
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


def _lock_dorsal(parts: Sequence[Any]) -> List[Part]:
    flat = _flat(parts)
    for pt in flat:
        pt.no_conform = True
        pt.role = "drape"
        pt.rigid_joint = "Spine2"
    return flat


def _van_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
) -> Dict[str, Any]:
    import gc
    ckpt_p = os.environ.get("KRATOR_GNAT_CKPT")
    body_id = core.BODY_ID
    out_dir = GODOT_CHAR_DIR / "pieces" / body_id
    if ckpt_p and Path(ckpt_p).exists():
        ck = json.loads(Path(ckpt_p).read_text(encoding="utf-8"))
        k_id = f"{body_id}:{gid}"
        if k_id in ck and (out_dir / f"{gid}.glb").exists() and (out_dir / f"{gid}.gshapes.bin").exists():
            return ck[k_id]
    res = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture=CULTURE_ID,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
    )
    if ckpt_p:
        ck = json.loads(Path(ckpt_p).read_text(encoding="utf-8")) if Path(ckpt_p).exists() else {}
        ck[f"{body_id}:{gid}"] = res
        Path(ckpt_p).write_text(json.dumps(ck), encoding="utf-8")
    gc.collect()
    return res


# ===========================================================================================================
# 3. 5 NEW SYMMETRIC M+F VOTH ARCOLOGY TIERS (`30M + 30F = 60` BESPOKE GARMENTS)
# ===========================================================================================================
def build_voth_arcologies_for_sex(sex: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    a_h, b_h, up_h, bk_h, left_h = head_frame()

    # Materials & Cultural Paints (STRICTLY ZERO Redoran bug-chitin!)
    p_barrel_plate = P("van_barrel_rust", 0.04, [
        B("bottom", 0.00, 0.036, "diamonds", "van_ash_white", "van_oxblood_cord"),
    ], fabric="armor.salvage.tread_plate")
    p_tyre = P("van_soot_tyre", 0.05, fabric="rubber.tyre")
    p_oxblood = P("van_oxblood_cord", 0.05, fabric="leather.cuir_bouilli")
    p_rail_steel = P("van_rail_steel", 0.03, fabric="metal.steel.hammered")
    p_louver = P("van_louver_alloy", 0.02, fabric="metal.steel.brushed")
    p_brass = P("van_citadel_brass", 0.02, fabric="metal.brass")
    p_gold = P("van_tzun_gold", 0.02, fabric="metal.gold")
    p_bone_paste = P("van_bone_paste", 0.02, fabric="ceramic.mask.porcelain")
    p_nacre = P("van_nacre_shell", 0.01, fabric="shell.nacre")

    p_blitrit_sash = P("van_blitrit_purple", 0.06, [
        B("bottom", 0.00, 0.030, "diamonds", "van_ash_white", "van_blitrit_purple"),
    ], panels=[PN(0.0, 1.0, "van_blitrit", "van_ash_white", "van_blitrit_purple")], fabric="cloth.brocade.damask")

    p_broker_canvas = P("van_poly_canvas", 0.06, [
        B("bottom", 0.00, 0.055, "van_damask", "van_tzun_gold", "van_blitrit_purple"),
    ], panels=[PN(0.18, 0.82, "van_damask", "van_tzun_gold", "van_plum_dark")], fabric="cloth.canvas.oiled")

    p_canopy_linen = P("van_canopy_olive", 0.06, [
        B("bottom", 0.00, 0.050, "van_tile_grn", "van_reed_straw", "van_canopy_olive"),
    ], fabric="cloth.oiled")
    p_reed = P("van_reed_straw", 0.07, fabric="straw.reed.plaited")
    p_buckskin = P("van_tapa_bark", 0.06, fabric="leather.buckskin")

    p_ordinator_cloth = P("van_ord_emerald", 0.05, [
        B("bottom", 0.00, 0.055, "van_ordinator", "van_tzun_gold", "van_plum_dark"),
    ], panels=[PN(0.10, 0.90, "van_ordinator", "van_tzun_gold", "van_ord_emerald")], fabric="cloth.quilted.diamond")

    p_hetanini_ikat = P("van_ikat_indigo", 0.07, [
        B("bottom", 0.00, 0.055, "van_ikat", "van_ikat_madder", "van_tapa_bark"),
    ], panels=[PN(0.0, 1.0, "van_ikat", "van_tapa_bark", "van_ikat_indigo")], fabric="cloth.bark.tapa")
    p_bronze_scale = P("van_citadel_brass", 0.03, [
        B("bottom", 0.00, 0.032, "solid", "van_tzun_gold", "van_blitrit_purple"),
    ], fabric="armor.lamellar.bronze")

    # -------------------------------------------------------------------------------------------------------
    # NEW TIER 1: `drum_barrel_shield_brawler` (`region: "scrap_vothic"`)
    # Matched directly to `msh_voth_drum_barrel_shield` + `msh_voth_drum_rail_sword` (+ scabbard)!
    # -------------------------------------------------------------------------------------------------------
    bw1 = _spherical_skull_dome(f"van_{sex}_brawler_drum_helm_b", p_barrel_plate, f_brow=0.63, f_low=-0.08, ease=0.0182)
    rm1 = crown_band(f"van_{sex}_brawler_drum_helm_r", p_rail_steel, f0=0.60, f1=0.69, ease=0.0210, flare=0.004)
    # Rebar nose-brow cage bar
    bar1 = horn(
        f"van_{sex}_brawler_rebar",
        [(a_h + (b_h - a_h) * 0.72) - bk_h * 0.122, (a_h + (b_h - a_h) * 0.42) - bk_h * 0.145],
        0.009, 0.008, p_rail_steel, n=8, rows=5, rigid_joint="Head",
    )
    items.append(_van_compile(f"van_{sex}_brawler_drum_helm", "Welded Oil-Drum & Rebar Scrap-Vothic Brawler Helm", "head", [bw1, rm1, bar1], covers_hair=True))

    c1_main, c1_ov_fn = pf.forged_cuirass(
        f"van_{sex}_brawler_cuir", p_barrel_plate, trim_paint=p_tyre,
        style="musculata", z_top=core.TOP - 0.010, z_bot=core.WAIST - 0.046, ease=0.024, keel=0.015,
    )
    sl1 = _van_sleeves(f"van_{sex}_brawler_harness", p_oxblood, f_end=0.58)
    _pre_expand_trunk_for_sleeves(c1_main, sl1)
    c1_pts = [c1_main, *_flat(c1_ov_fn(c1_main))]
    col1 = stand_collar(f"van_{sex}_brawler_col", p_tyre, high=0.048)
    pld1 = _flat(pf.forged_pauldrons(f"van_{sex}_brawler_pld", p_barrel_plate, trim_paint=p_rail_steel, sides=("Left", "Right"), lames=3, haute_piece=False, ease=0.026))
    sash1 = _proud_crossed_sash(f"van_{sex}_brawler_sash", p_blitrit_sash, [*c1_pts], width=0.056, clearance=0.0108)
    _tag_pbr(sash1, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.68)
    blt1 = _proud_belt(f"van_{sex}_brawler_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_tyre, [*c1_pts, sash1], clearance=0.0105)
    bkl1 = _centerline_disc(f"van_{sex}_brawler_buckle", core.WAIST - 0.002, 0.026, p_rail_steel, [*c1_pts, blt1])
    items.append(_van_compile(f"van_{sex}_brawler_barrel_harness", "Riveted Oil-Drum Stave & Tyre-Tread Brawler Harness", "torso",
                              [*c1_pts, *sl1, col1, *pld1, sash1, blt1, bkl1]))

    items.append(_van_compile(f"van_{sex}_brawler_gauntlets", "Rail-Plate & Conveyor-Rubber Knuckle Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"van_{sex}_brawler_gauntlets", p_barrel_plate, p_tyre, finger_paint=p_oxblood)))
    tr1 = _van_trousers(f"van_{sex}_brawler_breeches", p_tyre)
    tas1 = _flat(pf.forged_tassets(f"van_{sex}_brawler_tas", p_barrel_plate, trim_paint=p_rail_steel, lames=3, ease=0.026))
    items.append(_van_compile(f"van_{sex}_brawler_breeches", "Barrel-Stave Tasseted Vulcanized Tyre-Leather Breeches", "legs", [*tr1, *tas1], legged=True))
    items.append(_van_compile(f"van_{sex}_brawler_boots", "Steel-Capped Rail-Scrap & Tyre-Tread Brawler Boots", "feet",
                              _van_boots(f"van_{sex}_brawler_boots", p_tyre, p_barrel_plate, cuff_paint=p_oxblood, top=0.40)))
    pads1, mnt1 = _dorsal_pad(f"van_{sex}_brawler_trophy_rack", p_tyre, host_torso=[c1_pts[0], blt1])
    bx1, c_b1 = _dorsal_box(f"van_{sex}_brawler_drum_can", mnt1, -0.015, 0.0, 0.19, 0.26, 0.10, p_barrel_plate)
    reb1 = horn(f"van_{sex}_brawler_spike_L", [mnt1 + np.array([-0.06, 0.04, 0.10]), mnt1 + np.array([-0.09, 0.05, 0.24])], 0.012, 0.006, p_rail_steel, n=8, rows=5, rigid_joint="Spine2")
    reb2 = horn(f"van_{sex}_brawler_spike_R", [mnt1 + np.array([0.06, 0.04, 0.10]), mnt1 + np.array([0.09, 0.05, 0.24])], 0.012, 0.006, p_rail_steel, n=8, rows=5, rigid_joint="Spine2")
    blz1 = rosette(f"van_{sex}_brawler_blazon", c_b1 + np.array([0.0, 0.054, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.030, p_blitrit_sash, n=8, thick=0.009, rigid_joint="Spine2")
    items.append(_van_compile(f"van_{sex}_brawler_trophy_rack", "Welded Oil-Drum & Rebar Vothic-Diamond Back-Rack", "back", [*pads1, *_lock_dorsal([bx1, reb1, reb2, blz1])]))

    # -------------------------------------------------------------------------------------------------------
    # NEW TIER 2: `under_drum_salvage_broker` (`region: "arcology_civilian"`)
    # Matched to `msh_voth_drum_panel_shield` + `msh_voth_drum_curved_blade`!
    # -------------------------------------------------------------------------------------------------------
    cp2 = _spherical_skull_dome(f"van_{sex}_broker_visor_cap_d", p_broker_canvas, f_brow=0.65, f_low=0.06, ease=0.0176)
    br2 = brim(f"van_{sex}_broker_visor_br", 0.64, 0.036, p_louver, ease=0.019, droop=0.008)
    lp2 = rosette(f"van_{sex}_broker_loupe", (a_h + (b_h - a_h) * 0.67) + left_h * 0.045 - bk_h * 0.112, -bk_h, left_h, 0.016, p_brass, n=12, thick=0.010, rigid_joint="Head")
    items.append(_van_compile(f"van_{sex}_broker_visor_cap", "Brushed-Louver Billed Cap & Brass Appraisal Loupe", "head", [cp2, br2, lp2], covers_hair=True))

    tr2_body = torso_tube(f"van_{sex}_broker_coat_b", core.TOP - 0.004, core.WAIST - 0.056, 0.021, p_broker_canvas, n=48, rows=20)
    _tag_pbr(tr2_body, pattern="voth/damask-purple-gold", pat_albedo_mix=0.45)
    sl2 = _van_sleeves(f"van_{sex}_broker_coat", p_broker_canvas, f_end=0.84)
    _pre_expand_trunk_for_sleeves(tr2_body, sl2)
    col2 = stand_collar(f"van_{sex}_broker_col", p_blitrit_sash, high=0.054)
    shw2 = _proud_shawl(f"van_{sex}_broker_yoke", 0.114, p_louver, [tr2_body], drop=0.084)
    sash2 = _proud_crossed_sash(f"van_{sex}_broker_sash", p_blitrit_sash, [tr2_body, shw2], width=0.052)
    _tag_pbr(sash2, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.66)
    blt2 = _proud_belt(f"van_{sex}_broker_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_oxblood, [tr2_body, shw2, sash2])
    med2 = _centerline_disc(f"van_{sex}_broker_seal", core.CHEST + 0.036, 0.025, p_brass, [tr2_body, shw2, sash2])
    items.append(_van_compile(f"van_{sex}_broker_coat", "Louver-Yoked Polymer-Canvas & Blïtrit Court Salvage Coat", "torso",
                              [tr2_body, *sl2, col2, shw2, sash2, blt2, med2]))

    items.append(_van_compile(f"van_{sex}_broker_gloves", "Insulated Conduit-Leather Sorting Gloves w/ Brass Rings", "gloves",
                              _van_sealed_gloves(f"van_{sex}_broker_gloves", p_louver, p_oxblood)))
    items.append(_van_compile(f"van_{sex}_broker_trousers", "Reinforced Reclaimed-Canvas Salvage Factor Trousers", "legs",
                              _van_trousers(f"van_{sex}_broker_trousers", p_broker_canvas), legged=True))
    items.append(_van_compile(f"van_{sex}_broker_boots", "Brass-Buckled Oiled Leather Court-Market Boots", "feet",
                              _van_boots(f"van_{sex}_broker_boots", p_tyre, p_oxblood, cuff_paint=p_louver, top=0.36)))
    pads2, mnt2 = _dorsal_pad(f"van_{sex}_broker_sample_case", p_oxblood, host_torso=[tr2_body, shw2, blt2])
    case2, c_c2 = _dorsal_box(f"van_{sex}_louver_case", mnt2, -0.015, 0.0, 0.22, 0.25, 0.095, p_louver)
    tube2 = horn(f"van_{sex}_blueprint_tube", [mnt2 + np.array([-0.105, 0.032, 0.125]), mnt2 + np.array([0.105, 0.032, 0.125])], 0.030, 0.030, p_brass, n=12, rows=5, rigid_joint="Spine2")
    seal2 = rosette(f"van_{sex}_tax_stamp", c_c2 + np.array([0.0, 0.052, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.026, p_gold, n=12, thick=0.008, rigid_joint="Spine2")
    items.append(_van_compile(f"van_{sex}_broker_sample_case", "Brushed-Alloy Arcology Louver & Tally Appraisal Case", "back", [*pads2, *_lock_dorsal([case2, tube2, seal2])]))

    # -------------------------------------------------------------------------------------------------------
    # NEW TIER 3: `torus_canopy_graft_tender` (`region: "arcology_civilian"`)
    # Equips `scyvoi_kumis_horn_flask`!
    # -------------------------------------------------------------------------------------------------------
    cp3 = _spherical_skull_dome(f"van_{sex}_graft_cowl_d", p_reed, f_brow=0.66, f_low=0.08, ease=0.0176)
    br3 = brim(f"van_{sex}_graft_cowl_br", 0.65, 0.058, p_reed, ease=0.020, droop=0.014)
    bd3 = crown_band(f"van_{sex}_graft_cowl_bd", p_blitrit_sash, f0=0.63, f1=0.72, ease=0.0205, flare=0.003)
    items.append(_van_compile(f"van_{sex}_graft_sun_cowl", "Plaited Torus-Reed Canopy Sun-Hat w/ Blïtrit Tithe-Band", "head", [cp3, br3, bd3], covers_hair=True))

    tr3_body = torso_tube(f"van_{sex}_graft_smock_b", core.TOP - 0.004, core.WAIST - 0.056, 0.021, p_canopy_linen, n=48, rows=20)
    _tag_pbr(tr3_body, pattern="voth/tile-green-glazed", pat_albedo_mix=0.35)
    sl3 = _van_sleeves(f"van_{sex}_graft_smock", p_canopy_linen, f_end=0.80)
    _pre_expand_trunk_for_sleeves(tr3_body, sl3)
    col3 = stand_collar(f"van_{sex}_graft_col", p_buckskin, high=0.050)
    shw3 = _proud_shawl(f"van_{sex}_graft_yoke", 0.112, p_buckskin, [tr3_body], drop=0.086)
    sash3 = _proud_crossed_sash(f"van_{sex}_graft_baldric", p_reed, [tr3_body, shw3], width=0.050)
    blt3 = _proud_belt(f"van_{sex}_graft_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_oxblood, [tr3_body, shw3, sash3])
    tag3 = _centerline_disc(f"van_{sex}_graft_tally", core.WAIST - 0.002, 0.024, p_bone_paste, [tr3_body, blt3])
    items.append(_van_compile(f"van_{sex}_graft_smock", "Waxed Canopy-Olive Rinkvolk Arborist Smock & Tithe-Tally", "torso",
                              [tr3_body, *sl3, col3, shw3, sash3, blt3, tag3]))

    items.append(_van_compile(f"van_{sex}_graft_wraps", "Sap-Waxed Buckskin & Plaited-Reed Grafting Cuffs", "gloves",
                              _van_cuff_wraps(f"van_{sex}_graft_wraps", p_buckskin, bangle_paint=p_brass)))
    items.append(_van_compile(f"van_{sex}_graft_breeches", "Knee-Reinforced Forest-Ring Orchardist Breeches", "legs",
                              _van_trousers(f"van_{sex}_graft_breeches", p_canopy_linen, bag=0.008), legged=True))
    items.append(_van_compile(f"van_{sex}_graft_boots", "Coir-and-Leather Torus Truss-Climbing Boots", "feet",
                              _van_boots(f"van_{sex}_graft_boots", p_tyre, p_buckskin, cuff_paint=p_reed, top=0.35)))
    pads3, mnt3 = _dorsal_pad(f"van_{sex}_graft_scion_pannier", p_buckskin, host_torso=[tr3_body, shw3, blt3])
    pan3, c_p3 = _dorsal_box(f"van_{sex}_reed_creel", mnt3, -0.015, 0.0, 0.22, 0.26, 0.11, p_reed)
    roll3 = horn(f"van_{sex}_bark_roll", [mnt3 + np.array([-0.10, 0.034, 0.13]), mnt3 + np.array([0.10, 0.034, 0.13])], 0.034, 0.034, p_canopy_linen, n=12, rows=5, rigid_joint="Spine2")
    seal3 = rosette(f"van_{sex}_granary_seal", c_p3 + np.array([0.0, 0.058, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.026, p_blitrit_sash, n=10, thick=0.008, rigid_joint="Spine2")
    items.append(_van_compile(f"van_{sex}_graft_scion_pannier", "Woven-Reed Upper-Torus Orchard Scion & Spore Pannier", "back", [*pads3, *_lock_dorsal([pan3, roll3, seal3])]))

    # -------------------------------------------------------------------------------------------------------
    # NEW TIER 4: `drum_ordinator_bastion_guard` (`region: "scrap_vothic"`)
    # Equips `msh_voth_drum_door_shield` + `msh_voth_drum_rail_sword` (+ scabbard)!
    # -------------------------------------------------------------------------------------------------------
    bw4 = _spherical_skull_dome(f"van_{sex}_bastion_helm_b", p_brass, f_brow=0.64, f_low=-0.09, ease=0.0182)
    msk4 = _outside_in_war_mask(f"van_{sex}_bastion_mask", p_bone_paste, f_top=0.66, f_bot=-0.08)
    cr4 = crest(f"van_{sex}_bastion_crest", 0.058, p_brass, rows=5, cols=15, a0=-0.95, a1=1.75, thick=0.010, host_part=bw4)
    items.append(_van_compile(f"van_{sex}_bastion_mask_helm", "Calcined-Paste & Brass Sky-Gate Bastion War-Mask Helm", "head",
                              [bw4, msk4, cr4], covers_hair=True, covers_face=True))

    c4_main, c4_ov_fn = pf.forged_cuirass(
        f"van_{sex}_bastion_cuir", p_rail_steel, trim_paint=p_brass,
        style="musculata", z_top=core.TOP - 0.010, z_bot=core.WAIST - 0.046, ease=0.024, keel=0.017,
    )
    sl4 = _van_sleeves(f"van_{sex}_bastion_cuirass", p_ordinator_cloth, f_end=0.84)
    _tag_pbr(sl4, pattern="voth/ordinator-emerald-frieze", pat_albedo_mix=0.60)
    _pre_expand_trunk_for_sleeves(c4_main, sl4)
    c4_pts = [c4_main, *_flat(c4_ov_fn(c4_main))]
    col4 = stand_collar(f"van_{sex}_bastion_col", p_brass, high=0.050)
    gor4 = _flat(pf.forged_gorget(f"van_{sex}_bastion_gor", p_bone_paste, p_brass, [c4_main], width=0.114, drop=0.084))
    pld4 = _flat(pf.forged_pauldrons(f"van_{sex}_bastion_pld", p_rail_steel, trim_paint=p_brass, lames=4, haute_piece=False, ease=0.026))
    sash4 = _proud_crossed_sash(f"van_{sex}_bastion_sash", p_ordinator_cloth, [*c4_pts, *gor4], width=0.054, clearance=0.0108)
    _tag_pbr(sash4, pattern="voth/ordinator-emerald-frieze", pat_albedo_mix=0.70)
    blt4 = _proud_belt(f"van_{sex}_bastion_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_brass, [*c4_pts, *gor4, sash4], clearance=0.0105)
    sun4 = _centerline_disc(f"van_{sex}_bastion_sun", core.CHEST + 0.024, 0.028, p_gold, [*c4_pts, *gor4, sash4])
    items.append(_van_compile(f"van_{sex}_bastion_cuirass", "Arcology Hatch-Steel & Brass-Inlaid Bastion Cuirass", "torso",
                              [*c4_pts, *sl4, col4, *gor4, *pld4, sash4, blt4, sun4]))

    items.append(_van_compile(f"van_{sex}_bastion_gauntlets", "Brass-Trimmed Hatch-Steel Bastion Plate Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"van_{sex}_bastion_gauntlets", p_rail_steel, p_brass, finger_paint=p_oxblood)))
    tr4 = _van_trousers(f"van_{sex}_bastion_tassets", p_ordinator_cloth)
    _tag_pbr(tr4, pattern="voth/ordinator-emerald-frieze", pat_albedo_mix=0.55)
    tas4 = _flat(pf.forged_tassets(f"van_{sex}_bastion_tas", p_rail_steel, trim_paint=p_brass, lames=4, ease=0.026))
    items.append(_van_compile(f"van_{sex}_bastion_tassets", "Hatch-Plate Tassets over Emerald-Quilted Bastion Breeches", "legs", [*tr4, *tas4], legged=True))
    items.append(_van_compile(f"van_{sex}_bastion_greaves", "Brass-Rimmed Steel Sky-Gate Bastion Greave-Boots", "feet",
                              pf.forged_greaves_and_sabatons(f"van_{sex}_bastion_greaves", p_rail_steel, trim_paint=p_brass, boot_leather_paint=p_oxblood)))
    pads4, mnt4 = _dorsal_pad(f"van_{sex}_bastion_banner", p_oxblood, host_torso=[c4_main, *gor4, blt4])
    mast4 = horn(f"van_{sex}_bastion_mast", [mnt4 + np.array([0.0, 0.032, -0.10]), mnt4 + np.array([0.0, 0.036, 0.42])], 0.012, 0.010, p_brass, n=10, rows=6, rigid_joint="Spine2")
    flag4, _ = _dorsal_box(f"van_{sex}_bastion_flag", mnt4, 0.22, 0.0, 0.18, 0.26, 0.024, p_blitrit_sash, sink=-0.020)
    _tag_pbr(flag4, pattern="voth/banner-ordinator", pat_albedo_mix=0.74)
    fin4 = rosette(f"van_{sex}_bastion_finial", mnt4 + np.array([0.0, 0.038, 0.435]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.028, p_gold, n=12, thick=0.009, rigid_joint="Spine2")
    items.append(_van_compile(f"van_{sex}_bastion_banner", "Sky-Gate Ordinator Citadel Watch-Standard", "back", [*pads4, *_lock_dorsal([mast4, flag4, fin4])]))

    # -------------------------------------------------------------------------------------------------------
    # NEW TIER 5: `aux_hetanini_boarding_captain` (`region: "crown_auxiliary"`)
    # Equips `msh_isl_shark_knuckle_trident` + `msh_isl_kapkap_shield`!
    # -------------------------------------------------------------------------------------------------------
    bw5 = _spherical_skull_dome(f"van_{sex}_hetanini_helm_b", p_bronze_scale, f_brow=0.64, f_low=-0.07, ease=0.0180)
    rm5 = crown_band(f"van_{sex}_hetanini_helm_r", p_hetanini_ikat, f0=0.61, f1=0.71, ease=0.0206, flare=0.004)
    _tag_pbr(rm5, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.70)
    cr5 = crest(f"van_{sex}_hetanini_crest", 0.060, p_blitrit_sash, rows=5, cols=15, a0=-0.9, a1=1.75, thick=0.011, host_part=bw5)
    kap5 = rosette(f"van_{sex}_hetanini_brow_kap", (a_h + (b_h - a_h) * 0.67) - bk_h * 0.118, -bk_h, left_h, 0.019, p_nacre, n=14, thick=0.009, rigid_joint="Head")
    items.append(_van_compile(f"van_{sex}_hetanini_crest_helm", "Bronze & Pearl-Kapkap Hetānini Boarding Captain Casque", "head", [bw5, rm5, cr5, kap5], covers_hair=True))

    c5_main, c5_ov_fn = pf.forged_cuirass(
        f"van_{sex}_hetanini_cuir", p_bronze_scale, trim_paint=p_gold,
        style="musculata", z_top=core.TOP - 0.010, z_bot=core.WAIST - 0.046, ease=0.023, keel=0.015,
    )
    sl5 = _van_sleeves(f"van_{sex}_hetanini_corslet", p_hetanini_ikat, f_end=0.68)
    _tag_pbr(sl5, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.68)
    _pre_expand_trunk_for_sleeves(c5_main, sl5)
    c5_pts = [c5_main, *_flat(c5_ov_fn(c5_main))]
    col5 = stand_collar(f"van_{sex}_hetanini_col", p_blitrit_sash, high=0.048)
    shw5 = _proud_shawl(f"van_{sex}_hetanini_gor", 0.112, p_hetanini_ikat, [c5_main], drop=0.084)
    _tag_pbr(shw5, pattern="islander/hukoa-tapa-bark", pat_albedo_mix=0.65)
    sash5 = _proud_crossed_sash(f"van_{sex}_hetanini_sash", p_blitrit_sash, [*c5_pts, shw5], width=0.058, clearance=0.0108)
    _tag_pbr(sash5, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.72)
    blt5 = _proud_belt(f"van_{sex}_hetanini_belt", core.WAIST - 0.028, core.WAIST + 0.026, p_gold, [*c5_pts, shw5, sash5], clearance=0.0105)
    kap_chest5 = _centerline_disc(f"van_{sex}_hetanini_kapkap", core.CHEST + 0.028, 0.030, p_nacre, [*c5_pts, shw5, sash5])
    items.append(_van_compile(f"van_{sex}_hetanini_corslet", "Bronze-Scale & Kapkap Boarding Corslet w/ Vothic Crown Sash", "torso",
                              [*c5_pts, *sl5, col5, shw5, sash5, blt5, kap_chest5]))

    items.append(_van_compile(f"van_{sex}_hetanini_vambraces", "Bronze-Splint & Rayskin Bireme Captain Vambrace Gloves", "gloves",
                              pf.forged_plate_gauntlets(f"van_{sex}_hetanini_vambraces", p_bronze_scale, p_gold, finger_paint=p_oxblood)))
    tr5 = _van_trousers(f"van_{sex}_hetanini_ikat_breeches", p_hetanini_ikat, bag=0.008)
    _tag_pbr(tr5, pattern="islander/kautoa-hinggi-ikat", pat_albedo_mix=0.70)
    tas5 = _flat(pf.forged_tassets(f"van_{sex}_hetanini_tas", p_bronze_scale, trim_paint=p_gold, lames=3, ease=0.025))
    items.append(_van_compile(f"van_{sex}_hetanini_ikat_breeches", "Bronze-Tasseted Hinggi-Ikat Marine Captain Breeches", "legs", [*tr5, *tas5], legged=True))
    items.append(_van_compile(f"van_{sex}_hetanini_greaves", "Brine-Waxed Bronze & Leather Boarding Deck Greave-Boots", "feet",
                              _van_boots(f"van_{sex}_hetanini_greaves", p_tyre, p_bronze_scale, cuff_paint=p_blitrit_sash, top=0.40)))
    cp5 = cape(f"van_{sex}_hetanini_cloak_c", core.KNEE - 0.04, p_blitrit_sash, span=0.50, ease=0.032, flare=0.085, back_push=0.022)
    _tag_pbr(cp5, pattern="voth/blitrit-diamond-brocade", pat_albedo_mix=0.68)
    items.append(_van_compile(f"van_{sex}_hetanini_grapnel_cloak", "Imperial Blïtrit & Solar-Gold Crown Auxiliary Sea-Cloak", "back", [cp5]))

    return items


# ===========================================================================================================
# 4. 12-TIER `peoples.json` OVERLAY (`7` EXISTING `arc_*` TIERS + `5` NEW `van_*` TIERS, `sum == 1.000000`)
# ===========================================================================================================
VOTH_ARCOLOGIES_TIERS: List[List[Any]] = [
    ["drum_fin_rigger",               0.13],
    ["torus_ring_terracer",           0.14],
    ["arcology_client_chief",         0.05],
    ["scrap_vothic_militia",          0.11],
    ["scrap_vothic_enforcer",         0.08],
    ["aux_islander_marine",           0.07],
    ["aux_scyvoi_outrider",           0.07],
    ["drum_barrel_shield_brawler",    0.09],
    ["under_drum_salvage_broker",     0.07],
    ["torus_canopy_graft_tender",     0.08],
    ["drum_ordinator_bastion_guard",  0.06],
    ["aux_hetanini_boarding_captain", 0.05],
]

NEW_TIER_LABELS: Dict[str, str] = {
    "drum_barrel_shield_brawler":    "Drïm Oil-Drum Shield Brawler & Rail-Sword Shock-Fighter",
    "under_drum_salvage_broker":     "Under-Drum Court Salvage Broker & Louver Factor",
    "torus_canopy_graft_tender":     "Torus Upper-Ring Canopy Graft-Tender & Shrine Arborist",
    "drum_ordinator_bastion_guard":  "Drïm Sky-Gate Bastion Guard & Calcined-Mask Warden",
    "aux_hetanini_boarding_captain": "Hetānini Crown-Auxiliary Bireme Boarding Captain",
}


def _new_outfits_for_sex(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        "drum_barrel_shield_brawler": {
            "head":   f"van_{s}_brawler_drum_helm",
            "torso":  f"van_{s}_brawler_barrel_harness",
            "gloves": f"van_{s}_brawler_gauntlets",
            "legs":   f"van_{s}_brawler_breeches",
            "feet":   f"van_{s}_brawler_boots",
            "back":   f"van_{s}_brawler_trophy_rack",
            "beard":  None,
            "region": "scrap_vothic",
            "hold": {
                "R": "msh_voth_drum_rail_sword",
                "L": "msh_voth_drum_barrel_shield",
                "sheath": "msh_voth_drum_rail_sword_scabbard",
            },
        },
        "under_drum_salvage_broker": {
            "head":   f"van_{s}_broker_visor_cap",
            "torso":  f"van_{s}_broker_coat",
            "gloves": f"van_{s}_broker_gloves",
            "legs":   f"van_{s}_broker_trousers",
            "feet":   f"van_{s}_broker_boots",
            "back":   f"van_{s}_broker_sample_case",
            "region": "arcology_civilian",
            "hold": {
                "R": "msh_voth_drum_curved_blade",
                "L": "msh_voth_drum_panel_shield",
            },
        },
        "torus_canopy_graft_tender": {
            "head":   f"van_{s}_graft_sun_cowl",
            "torso":  f"van_{s}_graft_smock",
            "gloves": f"van_{s}_graft_wraps",
            "legs":   f"van_{s}_graft_breeches",
            "feet":   f"van_{s}_graft_boots",
            "back":   f"van_{s}_graft_scion_pannier",
            "region": "arcology_civilian",
            "hold": {
                "R": "scyvoi_kumis_horn_flask",
            },
        },
        "drum_ordinator_bastion_guard": {
            "head":   f"van_{s}_bastion_mask_helm",
            "torso":  f"van_{s}_bastion_cuirass",
            "gloves": f"van_{s}_bastion_gauntlets",
            "legs":   f"van_{s}_bastion_tassets",
            "feet":   f"van_{s}_bastion_greaves",
            "back":   f"van_{s}_bastion_banner",
            "beard":  None,
            "region": "scrap_vothic",
            "hold": {
                "R": "msh_voth_drum_rail_sword",
                "L": "msh_voth_drum_door_shield",
                "sheath": "msh_voth_drum_rail_sword_scabbard",
            },
        },
        "aux_hetanini_boarding_captain": {
            "head":   f"van_{s}_hetanini_crest_helm",
            "torso":  f"van_{s}_hetanini_corslet",
            "gloves": f"van_{s}_hetanini_vambraces",
            "legs":   f"van_{s}_hetanini_ikat_breeches",
            "feet":   f"van_{s}_hetanini_greaves",
            "back":   f"van_{s}_hetanini_grapnel_cloak",
            "region": "crown_auxiliary",
            "hold": {
                "R": "msh_isl_shark_knuckle_trident",
                "L": "msh_isl_kapkap_shield",
            },
        },
    }


def _build_people_entry() -> Dict[str, Any]:
    peoples_raw = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_entry = copy.deepcopy(next(p for p in peoples_raw if p["id"] == CULTURE_ID))
    base_entry["godot_native"] = True
    base_entry["note"] = (
        "Subject arcology chiefdoms of Drum (Vinvolk) & Torus (Rinkvolk) plus Vothic Crown Auxiliaries "
        "(settlements/drum/PLAN.md, settlements/torus/PLAN.md, LORE.md §6.12): 12 symmetric M+F tiers combining "
        "the 7 core arcology/auxiliary tiers (`arc_*`) with 5 Godot-native v2 1K PBR tiers (`van_*`: Drum barrel-shield "
        "brawlers, Under-Drum louver salvage brokers, Torus canopy graft-tenders, Sky-Gate Ordinator bastion guards, "
        "and Hetānini Crown-Auxiliary boarding captains)."
    )
    base_entry["tiers"] = VOTH_ARCOLOGIES_TIERS
    base_entry["tier_labels"].update(NEW_TIER_LABELS)
    base_entry["outfits"]["male"].update(_new_outfits_for_sex("m"))
    base_entry["outfits"]["female"].update(_new_outfits_for_sex("f"))
    return base_entry


def main() -> None:
    t0 = time.perf_counter()
    with van_motif_scope():
        print("[voth_arcologies_native] Compiling 30 mpfb_male Arcology & Auxiliary garments (5 new tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_voth_arcologies_for_sex("m")

        print("[voth_arcologies_native] Compiling 30 mpfb_female Arcology & Auxiliary garments (5 new tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_voth_arcologies_for_sex("f")

    people_entry = _build_people_entry()
    tier_sum = round(sum(float(w) for _, w in people_entry["tiers"]), 6)
    assert abs(tier_sum - 1.0) < 1e-6, f"Tier shares sum to {tier_sum} != 1.0!"
    assert len(people_entry["tiers"]) == 12, f"Expected 12 tiers, got {len(people_entry['tiers'])}!"
    assert len(male_items) == 30 and len(female_items) == 30, f"Expected 30M+30F, got {len(male_items)}M+{len(female_items)}F!"

    core_m = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_male" / "kit.json").read_text(encoding="utf-8"))["items"]}
    core_f = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_female" / "kit.json").read_text(encoding="utf-8"))["items"]}
    m_ids = {**core_m, **{it["id"]: it["slot"] for it in male_items}}
    f_ids = {**core_f, **{it["id"]: it["slot"] for it in female_items}}
    props_db = {p["id"] for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}

    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        assert len(people_entry["outfits"][sex_key]) == 12
        for tid, outf in people_entry["outfits"][sex_key].items():
            assert "region" in outf, f"Missing region tag on {sex_key}.{tid}"
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
            for hk in ("R", "L", "sheath"):
                if hk in outf.get("hold", {}):
                    assert outf["hold"][hk] in props_db, f"Missing prop {outf['hold'][hk]} in {sex_key}.{tid}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
