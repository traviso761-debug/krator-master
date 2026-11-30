"""Godot-Native Talovolci (*Cloud Giants*) Wardrobe Kit (`talovolci_native.py`).

Builds the complete 100% Godot-native v2 1K PBR + `UV2` beveled `talovolci` (`Talovolci · Cloud Giants`)
cultural roster directly into `godot/data/characters/`:
  - 12 symmetric M+F tiers x 6 unique bespoke slots = `144` rigged 1K PBR garments (`72` `mpfb_male` +
    `72` `mpfb_female` `tlv_{m,f}_*.{glb,gshapes.bin}`)
  - Isolated culture manifest (`godot/tools/godot_native_garments/out/talovolci_manifest.json`)
  - Equips ALL 11 `msh_talovolci_*` Celtic arms & shields in `props.json` (including all 8 previously
    unequipped `msh_talovolci_*` items) plus `axe` (`axeman`), keeping `axeman` and `envoy` tier IDs.

Owner-Locked Lore (`LORE.md` §6.21, `clivobredos/PLAN.md`, `godstep/PLAN.md`, `PROPOSAL-GUARI-TALOVOLCI.md`):
  - Two-armed Cloud Giants (`2.3–2.6 m` -> `"scale": [1.33, 1.43]`), **bluish-white skin**
    (`["#dce5f0", "#cbd7e6", "#b9c8dc", "#a6b7cf"]`) and **black hair** (`["#0d0f14", "#161a22", "#202530"]`).
  - Gaulish / La Tène spiral civilization (`patterns/talovolci/*`: `gaulish-tartan`, `right-spiral-triskele`,
    `ogham-stave-hem`): weld-yellow (`#d8b838`), woad-blue (`#2c4c7e`), and madder-red (`#9e2a22`) checked &
    striped wool (`braccae`, `sagum` cloaks, tunics), strictly right-handed (`+1`) twisted bronze/silver/gold
    torcs, `clivobredos` *Scinropos* `lung-skin` climbing harnesses, `Godstep` volcanic copper & iridescent
    `aura-quartz`, and returning Izani Legion *comandaros* officers.

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/talovolci_native.py
"""
from __future__ import annotations

from contextlib import contextmanager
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

import compiler as _compiler
from compiler import (
    compile_godot_garment,
    register_palette,
    write_culture_manifest,
)
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame
from garments.paint import P, B, PN, C, WOOL
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, crown_band, hood, brim, crest, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette
from garments.types import plate_forge as pf


CULTURE_ID = "talovolci"
BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. TALOVOLCI PALETTE & ON-DISK PATTERN BINDINGS (`core/materials/patterns/talovolci/*`)
# Coordinated directly with `msh_talovolci_*` GLB palette (`#d29a2a`/`#ee9a2a` bronze-gold, `#0e2a62` woad,
# `#7e6246`/`#62462a` seasoned oak/ash & leather, `#622a0e` madder-russet) and `talovolci/*.meta.json`.
# ===========================================================================================================
TLV_PALETTE_HEX: Dict[str, str] = {
    "tlv_weld_yellow":   "#d8b838",  # Highland weld-dyed wool check
    "tlv_weld_deep":     "#b59224",  # Warm golden-weld shadow
    "tlv_woad_blue":     "#2c4c7e",  # Deep Gaulish woad-blue wool & warpaint
    "tlv_woad_indigo":   "#1d3358",  # Dark woad-indigo stave-line & La Tène sword inlay (`#0e2a62` match)
    "tlv_madder_red":    "#9e2a22",  # Vrivolci-traded madder-crimson wool
    "tlv_madder_deep":   "#6c1b16",  # Dark oxblood madder
    "tlv_cloud_moss":    "#4a5838",  # Spirladunon cloud-forest moss green overcheck
    "tlv_cream_fleece":  "#e8e0cc",  # Undyed highland cloud-sheep fleece
    "tlv_slate_wool":    "#4d5866",  # Godstep basalt-slate undyed wool
    "tlv_lung_skin":     "#384846",  # Cured Clivobredos Scinropos lung-skin leather (teal-charcoal)
    "tlv_lung_rib":      "#6e7e76",  # Pale desiccated cliff-lung rib cordage
    "tlv_oak_tan":       "#7a5c3e",  # Seasoned cloud-oak & shield leather (`#7e6246` match)
    "tlv_oxhide_dark":   "#3b2a1e",  # Oiled highland cattle-hide (`#462a2a` match)
    "tlv_torc_bronze":   "#c99232",  # Tin-bronze torc & La Tène hilt alloy (`#d29a2a` match)
    "tlv_godstep_copper":"#b85d30",  # C4 Godostepos native volcanic copper
    "tlv_silver":        "#cdd4dc",  # C4 Godostepos bullion silver
    "tlv_rix_gold":      "#e5b33a",  # Stream-panned Gowld Brük & Agris royal gold (`#ee9a2a` match)
    "tlv_iron_bloom":    "#5a6068",  # Spirladunon meteoric nickel-iron bloomery steel
    "tlv_aura_quartz":   "#6ed4d8",  # Iridescent Godstep volcanic aura-quartz cabochon
    "tlv_coral_inlay":   "#c84638",  # Agris-style red coral La Tène stud inlay
    "tlv_izani_porphyry":"#6e1d2a",  # Returning Izani Legion comandaros cloak crimson
}

TLV_PATTERNS: Dict[str, str] = {
    "tlv_tartan":  "talovolci/gaulish-tartan",
    "tlv_spiral":  "talovolci/right-spiral-triskele",
    "tlv_ogham":   "talovolci/ogham-stave-hem",
    "tlv_legion":  "iziz/lamellar-ancient-watch",
}
_TLV_MOTIF_CACHE: Dict[str, np.ndarray] = {}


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


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 2048:
        return rp
    return None


def verify_talovolci_patterns() -> None:
    for k, rel in TLV_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing or LFS-stub pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_tlv_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.22) -> np.ndarray:
    if key not in _TLV_MOTIF_CACHE:
        rel = TLV_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _TLV_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _TLV_MOTIF_CACHE[key]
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
def talovolci_motif_scope():
    verify_talovolci_patterns()
    register_palette(TLV_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in TLV_PATTERNS:
            return _sample_tlv_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. LAYER-AUDIT-CLEAN GEOMETRY & PBR HELPERS (Single-Wall, Pre-Expanded Armscyes, Torcs, Spherical Helms)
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


def _tlv_sleeves(gid: str, paint: Any, ease: float = 0.016, ease_end: float = 0.0078, f_end: float = 0.84, rows: int = 14) -> List[Part]:
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        path = [a, e, e + (h - e) * f_end] if f_end > 0.52 else [a, a + (e - a) * (f_end / 0.50)]
        out.append(limb_tube(
            f"{gid}_slv_{s[0]}", None, None, ease, paint, n=28, rows=rows,
            ease_end=ease_end, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role="sleeve", side=s[0],
        ))
    return out


def _proud_shawl(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.088, scallop: float = 0.0, clearance: float = 0.0098) -> Part:
    sh = collar_disc(name, min(float(width), 0.120), paint, drop=min(float(drop), 0.100),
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


def _centerline_disc(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, x_off: float = 0.0) -> Part:
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    tx = float(c2[0]) + float(x_off)
    y_front = -0.140
    if surf is not None and len(surf):
        m = (np.abs(surf[:, 0] - tx) <= 0.018) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.022) & (surf[:, 1] < -0.03)
        if m.any():
            y_front = float(np.percentile(surf[m, 1], 8))
    n_out = np.array([float(x_off) * 1.8, -1.0, 0.0], dtype=np.float64)
    n_out /= np.linalg.norm(n_out)
    side_v = np.cross(np.array([0.0, 0.0, 1.0]), n_out)
    side_v /= np.linalg.norm(side_v)
    p_ctr = np.array([tx, y_front - 0.0042, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=16, thick=0.011)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _gaulish_spiral_torc(name: str, paint: Any, host_parts: Any, r_tube: float = 0.0095) -> List[Part]:
    """Sculpted open-front La Tène buffer-terminal twisted torc seated proudly around the clavicle/collar (`role='band'`)."""
    surf = _dense_surface_pts(host_parts)
    z_base = core.TOP - 0.022
    c2 = spine_at(z_base)[:2]
    # Sweep from front-left buffer terminal around the nape to front-right buffer terminal
    n_path = 24
    angs = np.linspace(-0.86 * math.pi, 0.86 * math.pi, n_path)  # 0 = +Y back, +/-pi = -Y front
    pts = []
    for k, ang in enumerate(angs):
        dx = math.sin(ang)
        dy = math.cos(ang)
        # Clavicle dip toward front (-Y)
        front_w = max(0.0, -dy)
        pz = z_base - 0.024 * (front_w ** 1.2)
        r_req = 0.082
        if surf is not None and len(surf):
            zm = np.abs(surf[:, 2] - pz) <= 0.022
            if zm.any():
                tv = surf[zm]
                tv_d = tv[:, :2] - c2[None, :]
                tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                sec = (tv_d[:, 0] * dx + tv_d[:, 1] * dy) / np.maximum(tv_r, 1e-6) >= math.cos(0.34)
                if sec.any():
                    r_req = max(r_req, float(tv_r[sec].max()))
        # Right-handed (+1) subtle helical twist modulation along circumference
        twist_r = 0.0016 * math.sin(ang * 9.0)
        rr = r_req + r_tube + 0.0045 + twist_r
        pts.append(np.array([float(c2[0]) + dx * rr, float(c2[1]) + dy * rr, pz], dtype=np.float64))

    torc_ring = tube(f"{name}_ring", pts, r_tube, paint, n=10)
    torc_ring.role = "band"
    torc_ring.no_conform = True

    # Twin flared La Tène buffer terminals at front gap
    out = [torc_ring]
    for tag_t, p_end, p_prev in (("L", pts[0], pts[1]), ("R", pts[-1], pts[-2])):
        d_ax = p_end - p_prev
        d_ax /= max(float(np.linalg.norm(d_ax)), 1e-9)
        side_v = np.array([0.0, 0.0, 1.0], dtype=np.float64)
        side_v -= d_ax * float(np.dot(side_v, d_ax))
        side_v /= max(float(np.linalg.norm(side_v)), 1e-9)
        buf = rosette(f"{name}_buf_{tag_t}", p_end + d_ax * 0.004, d_ax, side_v, r_tube * 1.55, paint, n=12, thick=0.012)
        buf.role = "band"
        buf.no_conform = True
        out.append(buf)
    return out


def _tlv_cuff_wraps(gid: str, paint: Any, bangle_paint: Any = None, f0: float = 0.48, f1: float = 0.95) -> List[Part]:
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
                bg = sleeve(f"{gid}_torc_bng{kb}_{side[0]}", side, bangle_paint, f0=fb - 0.04, f1=fb + 0.04,
                            ease=0.0165, flare=0.001, rows=4, n=28)
                bg.role = "cuff"
                bg.side = side[0]
                _tag_pbr(bg, metallic=0.92, roughness=0.26)
                out.append(bg)
    return out


def _tlv_sealed_gloves(gid: str, cuff_paint: Any, hand_paint: Any, finger_paint: Any = None, f0: float = 0.44, ease: float = 0.0155) -> List[Part]:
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


def _tlv_braccae(gid: str, paint: Any, ease: float = 0.013, ease_end: float = 0.0078, bag: float = 0.008) -> List[Part]:
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=core.ANKLE + 0.026, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _tlv_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.36, ease_top: float = 0.0090) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=ease_top, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0015)
    return bt


def _spherical_skull_dome(
    name: str,
    paint: Any,
    f_brow: float = 0.64,
    f_low: float = -0.09,
    ease: float = 0.0178,
    crown_lift: float = 0.0185,
    bulge: float = 0.0,
    rows: int = 16,
    n: int = 40,
) -> Part:
    """Spherical center-fixed cranium bowl (`<= +20 mm` above skull apex — zero ogive spire!)."""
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


def _cheek_and_nape_guards(gid: str, plate_paint: Any) -> List[Part]:
    """Outside-in raycast La Tène / Montefortino cheek-plates + rear neck flange (`>= 18.5 mm` clearance)."""
    a, b, up, bk, left = head_frame()
    h_span = max(0.16, float(b[2] - a[2]))
    hc = a + up * (0.50 * h_span)
    parts = []
    # Cheek-guards (left & right lateral sectors)
    for s_tag, sgn in (("L", 1.0), ("R", -1.0)):
        R_c, C_c = 7, 7
        Q_c = np.zeros((R_c, C_c, 3), dtype=np.float64)
        for ri in range(R_c):
            vf = ri / float(R_c - 1)
            f_cur = 0.56 * (1.0 - vf) + 0.08 * vf
            c_ax = a + up * (f_cur * h_span)
            w_taper = 1.0 - 0.38 * (vf ** 1.4)
            for cj in range(C_c):
                uf = (cj / float(C_c - 1) - 0.5) * 2.0
                an = sgn * (0.52 * math.pi + uf * 0.16 * math.pi * w_taper)  # around +/-left
                d_r = (-bk) * math.cos(an) + (-left) * (-math.sin(an))
                d_r /= max(float(np.linalg.norm(d_r)), 1e-9)
                t_in = first_hit(c_ax + d_r * 0.28, -d_r, maxd=0.28, bvh=core.BVH)
                r_skin = (0.28 - float(t_in)) if (t_in is not None and 0.035 < (0.28 - float(t_in)) < 0.185) else 0.088
                Q_c[ri, cj] = c_ax + d_r * (r_skin + 0.0195)
        parts.append(pf.solidify_plate_grid(f"{gid}_cheek_{s_tag}", Q_c, plate_paint, ref_origin=hc, thick=0.0038, rim_lip=0.0015, rigid_joint="Head"))

    # Rear Gallic neck-guard flange
    R_n, C_n = 6, 15
    Q_n = np.zeros((R_n, C_n, 3), dtype=np.float64)
    for ri in range(R_n):
        vf = ri / float(R_n - 1)
        f_cur = 0.04 - 0.22 * vf
        c_ax = a + up * (f_cur * h_span)
        flare = 0.024 * (vf ** 1.2)
        for cj, an in enumerate(np.linspace(-0.42 * math.pi, 0.42 * math.pi, C_n)):
            d_r = bk * math.cos(an) + left * math.sin(an)
            t_in = first_hit(c_ax + d_r * 0.26, -d_r, maxd=0.26, bvh=core.BVH)
            r_skin = (0.26 - float(t_in)) if (t_in is not None and 0.035 < (0.26 - float(t_in)) < 0.165) else 0.086
            Q_n[ri, cj] = c_ax + d_r * (r_skin + 0.020 + flare)
    parts.append(pf.solidify_plate_grid(f"{gid}_nape", Q_n, plate_paint, ref_origin=hc, thick=0.0038, rim_lip=0.0015, rigid_joint="Head"))
    return parts


def _dorsal_pad(
    gid: str,
    pad_paint: Any,
    size: Tuple[float, float, float] = (0.19, 0.042, 0.23),
    host_torso: Any = None,
) -> Tuple[List[Part], np.ndarray]:
    """Two-surface `_dorsal_pad` (`+12.0 mm` inner face, `>= +54.0 mm` outer face on `Spine2`) + flush `5x7` lashing mat."""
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


def _tlv_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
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
        open_torso=open_torso,
    )
    if ckpt_p:
        ck = json.loads(Path(ckpt_p).read_text(encoding="utf-8")) if Path(ckpt_p).exists() else {}
        ck[f"{body_id}:{gid}"] = res
        Path(ckpt_p).write_text(json.dumps(ck), encoding="utf-8")
    gc.collect()
    return res


# ===========================================================================================================
# 3. 12 SYMMETRIC M+F TALOVOLCI TIERS (`72M + 72F = 144` BESPOKE GARMENTS)
# ===========================================================================================================
def build_talovolci_for_sex(sex: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []

    # Shared Cultural Paints (`talovolci/*` 1K patterns + forged metals + lung-skin + foundry leather)
    p_tartan_classic = P("tlv_woad_blue", 0.08, [
        B("bottom", 0.00, 0.055, "tlv_ogham", "tlv_madder_red", "tlv_cream_fleece"),
        B("top", 0.00, 0.035, "tlv_spiral", "tlv_weld_yellow", "tlv_woad_indigo"),
    ], panels=[PN(0.0, 1.0, "tlv_tartan", "tlv_weld_yellow", "tlv_woad_blue")], fabric="cloth.wool.fulled")

    p_tartan_madder = P("tlv_madder_red", 0.08, [
        B("bottom", 0.00, 0.050, "tlv_spiral", "tlv_rix_gold", "tlv_woad_indigo"),
    ], panels=[PN(0.0, 1.0, "tlv_tartan", "tlv_weld_yellow", "tlv_madder_red")], fabric="cloth.wool.fulled")

    p_tartan_weld = P("tlv_weld_yellow", 0.08, [
        B("bottom", 0.00, 0.048, "tlv_ogham", "tlv_woad_indigo", "tlv_cream_fleece"),
    ], panels=[PN(0.0, 1.0, "tlv_tartan", "tlv_woad_blue", "tlv_weld_yellow")], fabric="cloth.wool.fulled")

    p_tartan_moss = P("tlv_cloud_moss", 0.07, [
        B("bottom", 0.00, 0.048, "tlv_ogham", "tlv_weld_yellow", "tlv_cream_fleece"),
    ], panels=[PN(0.0, 1.0, "tlv_tartan", "tlv_cloud_moss", "tlv_woad_blue")], fabric="cloth.oiled")

    p_woad_stave = P("tlv_woad_indigo", 0.07, [
        B("bottom", 0.00, 0.065, "tlv_ogham", "tlv_madder_red", "tlv_cream_fleece"),
        B("top", 0.00, 0.045, "tlv_spiral", "tlv_rix_gold", "tlv_woad_indigo"),
    ], panels=[PN(0.12, 0.88, "tlv_spiral", "tlv_weld_yellow", "tlv_woad_blue")], fabric="cloth.weave.twill")

    p_druid_cream = P("tlv_cream_fleece", 0.07, [
        B("bottom", 0.00, 0.075, "tlv_ogham", "tlv_woad_indigo", "tlv_cream_fleece"),
        B("top", 0.00, 0.048, "tlv_spiral", "tlv_rix_gold", "tlv_woad_blue"),
    ], panels=[PN(0.14, 0.86, "tlv_ogham", "tlv_madder_red", "tlv_cream_fleece")], fabric="cloth.weave.twill")

    p_lung_skin = P("tlv_lung_skin", 0.04, [
        B("bottom", 0.00, 0.036, "stripes_h", "tlv_lung_rib", "tlv_lung_skin"),
    ], fabric="hide.sealslick.oiled")
    p_lung_cord = P("tlv_lung_rib", 0.06, fabric="cloth.canvas.oiled")
    p_pigskin = P("tlv_oak_tan", 0.05, fabric="leather.foundry.pigskin")
    p_oxhide = P("tlv_oxhide_dark", 0.04, fabric="leather.cuir_bouilli")
    p_slate_wool = P("tlv_slate_wool", 0.07, [
        B("bottom", 0.00, 0.045, "stripes_h", "tlv_godstep_copper", "tlv_slate_wool"),
    ], fabric="cloth.weave.twill")

    p_bronze = P("tlv_torc_bronze", 0.02, fabric="metal.bronze")
    p_copper = P("tlv_godstep_copper", 0.02, fabric="metal.bronze")
    p_silver = P("tlv_silver", 0.02, fabric="metal.paktong.brushed")
    p_gold = P("tlv_rix_gold", 0.02, fabric="metal.gold")
    p_iron = P("tlv_iron_bloom", 0.03, fabric="metal.iron")
    p_mail = P("tlv_iron_bloom", 0.04, [
        B("bottom", 0.00, 0.030, "solid", "tlv_torc_bronze", "tlv_torc_bronze"),
    ], fabric="armor.mail.hamata")
    p_lorica = P("tlv_torc_bronze", 0.02, [
        B("bottom", 0.00, 0.032, "solid", "tlv_rix_gold", "tlv_madder_red"),
    ], fabric="armor.lorica.lames")
    p_quartz = P("tlv_aura_quartz", 0.01, fabric="stone.ammolite.opalshell")
    p_coral = P("tlv_coral_inlay", 0.02, fabric="beads.glass")
    p_porphyry_sagum = P("tlv_izani_porphyry", 0.07, [
        B("bottom", 0.00, 0.070, "tlv_spiral", "tlv_rix_gold", "tlv_woad_indigo"),
    ], panels=[PN(0.10, 0.90, "tlv_tartan", "tlv_weld_yellow", "tlv_madder_red")], fabric="cloth.weave.twill")

    def _build_tunic_torso(
        gid: str,
        label: str,
        trunk_paint: Any,
        slv_paint: Any,
        shawl_paint: Any,
        belt_paint: Any,
        torc_paint: Any,
        brooch_paint: Any,
        pat_trunk: Optional[str] = "talovolci/gaulish-tartan",
        pat_shawl: Optional[str] = "talovolci/right-spiral-triskele",
        with_sash: Optional[Any] = None,
        f_slv: float = 0.84,
    ) -> Tuple[Dict[str, Any], List[Part]]:
        tr = torso_tube(f"{gid}_body", core.TOP - 0.004, core.WAIST - 0.056, 0.021, trunk_paint, n=48, rows=20)
        if pat_trunk:
            _tag_pbr(tr, pattern=pat_trunk, pat_albedo_mix=0.62)
        slvs = _tlv_sleeves(gid, slv_paint, f_end=f_slv)
        if pat_trunk and slv_paint is trunk_paint:
            _tag_pbr(slvs, pattern=pat_trunk, pat_albedo_mix=0.55)
        _pre_expand_trunk_for_sleeves(tr, slvs)
        col = stand_collar(f"{gid}_col", shawl_paint, high=0.052)
        shw = _proud_shawl(f"{gid}_shawl", 0.112, shawl_paint, [tr], drop=0.086)
        if pat_shawl:
            _tag_pbr(shw, pattern=pat_shawl, pat_albedo_mix=0.66)
        hosts: List[Part] = [tr, shw]
        extra: List[Part] = []
        if with_sash is not None:
            sash = _proud_crossed_sash(f"{gid}_sash", with_sash, hosts, width=0.054)
            hosts.append(sash)
            extra.append(sash)
        blt = _proud_belt(f"{gid}_belt", core.WAIST - 0.030, core.WAIST + 0.026, belt_paint, hosts)
        hosts.append(blt)
        torc = _gaulish_spiral_torc(f"{gid}_torc", torc_paint, hosts)
        brooch = _centerline_disc(f"{gid}_brooch", core.CHEST + 0.045, 0.024, brooch_paint, hosts)
        buckle = _centerline_disc(f"{gid}_buckle", core.WAIST - 0.002, 0.026, torc_paint, hosts)
        all_pts = [tr, *slvs, col, shw, *extra, blt, *torc, brooch, buckle]
        return _tlv_compile(gid, label, "torso", all_pts), [tr, shw, blt]

    def _build_armored_torso(
        gid: str,
        label: str,
        cuirass_paint: Any,
        trim_paint: Any,
        slv_paint: Any,
        torc_paint: Any,
        boss_paint: Any,
        with_pauldrons: bool = False,
        sash_paint: Optional[Any] = None,
    ) -> Tuple[Dict[str, Any], List[Part]]:
        c_main, c_ov_fn = pf.forged_cuirass(
            f"{gid}_cuir", cuirass_paint, trim_paint=trim_paint,
            style="musculata", z_top=core.TOP - 0.010, z_bot=core.WAIST - 0.046,
            ease=0.024, keel=0.016, rivets=True,
        )
        slvs = _tlv_sleeves(gid, slv_paint, f_end=0.84)
        _tag_pbr(slvs, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.58)
        _pre_expand_trunk_for_sleeves(c_main, slvs)
        c_pts = [c_main, *_flat(c_ov_fn(c_main))]
        col = stand_collar(f"{gid}_col", trim_paint, high=0.048)
        gor = _flat(pf.forged_gorget(f"{gid}_gor", cuirass_paint, trim_paint, [c_main], width=0.112, drop=0.082))
        hosts: List[Part] = [*c_pts, *gor]
        extra: List[Part] = []
        if with_pauldrons:
            pld = _flat(pf.forged_pauldrons(f"{gid}_pld", cuirass_paint, trim_paint=trim_paint, lames=3, haute_piece=False, ease=0.026))
            extra.extend(pld)
        if sash_paint is not None:
            sash = _proud_crossed_sash(f"{gid}_sash", sash_paint, hosts, width=0.052, clearance=0.0108)
            _tag_pbr(sash, pattern="talovolci/right-spiral-triskele", pat_albedo_mix=0.68)
            hosts.append(sash)
            extra.append(sash)
        blt = _proud_belt(f"{gid}_belt", core.WAIST - 0.028, core.WAIST + 0.026, trim_paint, hosts, clearance=0.0105)
        hosts.append(blt)
        torc = _gaulish_spiral_torc(f"{gid}_torc", torc_paint, hosts, r_tube=0.0105)
        boss = _centerline_disc(f"{gid}_triskele_boss", core.CHEST + 0.020, 0.028, boss_paint, hosts)
        all_pts = [*c_pts, *slvs, col, *gor, *extra, blt, *torc, boss]
        return _tlv_compile(gid, label, "torso", all_pts), [c_main, *gor, blt]

    def _build_sagum_cloak(gid: str, label: str, cloak_paint: Any, pat: str, drop_to: float) -> Dict[str, Any]:
        cp = cape(f"{gid}_sagum", drop_to, cloak_paint, span=0.50, ease=0.032, flare=0.085, back_push=0.022)
        _tag_pbr(cp, pattern=pat, pat_albedo_mix=0.66)
        return _tlv_compile(gid, label, "back", [cp])

    # -------------------------------------------------------------------------------------------------------
    # TIER 1: `axeman` — Talovolci Cloud-Timber Axeman & Murus Gallicus Forester
    # -------------------------------------------------------------------------------------------------------
    a1, b1, up1, bk1, left1 = head_frame()
    cap1 = _spherical_skull_dome(f"tlv_{sex}_axeman_cap_d", p_tartan_classic, f_brow=0.66, f_low=0.08, ease=0.0175)
    _tag_pbr(cap1, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.64)
    band1 = crown_band(f"tlv_{sex}_axeman_cap_b", p_oxhide, f0=0.60, f1=0.73, ease=0.0195, flare=0.004)
    pin1 = rosette(f"tlv_{sex}_axeman_pin", (a1 + (b1 - a1) * 0.68) - bk1 * 0.118, -bk1, left1, 0.018, p_bronze, n=12, thick=0.009, rigid_joint="Head")
    items.append(_tlv_compile(f"tlv_{sex}_axeman_cap", "Gaulish Tartan Forester Cap w/ Bronze Spiral Pin", "head", [cap1, band1, pin1], covers_hair=True))

    e_t1, h_t1 = _build_tunic_torso(
        f"tlv_{sex}_axeman_tunic", "Checked Weld-and-Woad Cloud-Timber Axeman Tunic & Bronze Torc",
        p_tartan_classic, p_tartan_classic, p_oxhide, p_oxhide, p_bronze, p_bronze,
        pat_shawl=None, with_sash=p_pigskin,
    )
    items.append(e_t1)
    items.append(_tlv_compile(f"tlv_{sex}_axeman_mitts", "Heavy Pigskin Timber-Felling Gauntlet Mitts", "gloves",
                              _tlv_sealed_gloves(f"tlv_{sex}_axeman_mitts", p_oxhide, p_pigskin)))
    br1 = _tlv_braccae(f"tlv_{sex}_axeman_braccae", p_tartan_classic)
    _tag_pbr(br1, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.65)
    items.append(_tlv_compile(f"tlv_{sex}_axeman_braccae", "Checked Woad-and-Weld Wool Braccae Trousers", "legs", br1, legged=True))
    items.append(_tlv_compile(f"tlv_{sex}_axeman_boots", "Hobnailed Oxhide Cloud-Forest Timber Boots", "feet",
                              _tlv_boots(f"tlv_{sex}_axeman_boots", p_iron, p_oxhide, cuff_paint=p_pigskin, top=0.38)))
    pads1, mnt1 = _dorsal_pad(f"tlv_{sex}_axeman_timber_rig", p_oxhide, host_torso=h_t1)
    bx1, c_bx1 = _dorsal_box(f"tlv_{sex}_axeman_pack", mnt1, -0.015, 0.0, 0.21, 0.25, 0.10, p_pigskin)
    coil1 = horn(f"tlv_{sex}_axeman_rope", [mnt1 + np.array([-0.10, 0.03, 0.125]), mnt1 + np.array([0.10, 0.03, 0.125])],
                 0.034, 0.034, p_lung_cord, n=12, rows=6, rigid_joint="Spine2")
    seal1 = rosette(f"tlv_{sex}_axeman_boss", c_bx1 + np.array([0.0, 0.054, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.028, p_bronze, n=12, thick=0.009, rigid_joint="Spine2")
    items.append(_tlv_compile(f"tlv_{sex}_axeman_timber_rig", "Murus Gallicus Iron-Wedge & Lung-Rope Timber Pack", "back", [*pads1, *_lock_dorsal([bx1, coil1, seal1])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 2: `envoy` — Daridel Treaty Envoy & Stave-Law Remembrancer
    # -------------------------------------------------------------------------------------------------------
    fil2 = crown_band(f"tlv_{sex}_envoy_fillet_b", p_silver, f0=0.62, f1=0.74, ease=0.0175, flare=0.003)
    gem2 = rosette(f"tlv_{sex}_envoy_fillet_gem", (a1 + (b1 - a1) * 0.68) - bk1 * 0.114, -bk1, left1, 0.016, p_quartz, n=12, thick=0.009, rigid_joint="Head")
    items.append(_tlv_compile(f"tlv_{sex}_envoy_fillet", "Silver Spiral-Stamped Daridel Envoy Brow-Fillet", "head", [fil2, gem2], covers_hair=False))

    e_t2, _ = _build_tunic_torso(
        f"tlv_{sex}_envoy_tunic", "Woad-Indigo & Ogham-Stave Daridel Treaty Tunic w/ Silver Torc",
        p_woad_stave, p_woad_stave, p_tartan_madder, p_oxhide, p_silver, p_quartz,
        pat_trunk="talovolci/ogham-stave-hem", pat_shawl="talovolci/right-spiral-triskele",
    )
    items.append(e_t2)
    cf2 = _tlv_cuff_wraps(f"tlv_{sex}_envoy_cuffs", p_woad_stave, bangle_paint=p_silver)
    _tag_pbr(cf2[0], pattern="talovolci/ogham-stave-hem", pat_albedo_mix=0.65)
    _tag_pbr(cf2[1], pattern="talovolci/ogham-stave-hem", pat_albedo_mix=0.65)
    items.append(_tlv_compile(f"tlv_{sex}_envoy_cuffs", "Tablet-Woven Stave-Script Cuffs & Silver Spiral Bangles", "gloves", cf2))
    br2 = _tlv_braccae(f"tlv_{sex}_envoy_braccae", p_tartan_madder, bag=0.006)
    _tag_pbr(br2, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.64)
    items.append(_tlv_compile(f"tlv_{sex}_envoy_braccae", "Madder-and-Woad Checked Envoy Braccae", "legs", br2, legged=True))
    items.append(_tlv_compile(f"tlv_{sex}_envoy_boots", "Silver-Buckled Calfskin Treaty Envoy Boots", "feet",
                              _tlv_boots(f"tlv_{sex}_envoy_boots", p_oxhide, p_oxhide, cuff_paint=p_woad_stave, top=0.36)))
    items.append(_build_sagum_cloak(f"tlv_{sex}_envoy_sagum", "Pleated Woad-and-Gold Triskele Envoy Sagum Cloak",
                                    p_woad_stave, "talovolci/right-spiral-triskele", core.KNEE - 0.05))

    # -------------------------------------------------------------------------------------------------------
    # TIER 3: `spirladunon_oath_spearman` — Spirladunon Spiral-Moot Oath-Spearman
    # -------------------------------------------------------------------------------------------------------
    bowl3 = _spherical_skull_dome(f"tlv_{sex}_spearman_helm_b", p_bronze, f_brow=0.63, f_low=-0.08, ease=0.0180)
    rim3 = crown_band(f"tlv_{sex}_spearman_helm_r", p_gold, f0=0.61, f1=0.68, ease=0.0205, flare=0.003)
    chk3 = _cheek_and_nape_guards(f"tlv_{sex}_spearman_helm", p_bronze)
    items.append(_tlv_compile(f"tlv_{sex}_spearman_helm", "Bronze Montefortino-Style La Tène Oath-Helm", "head", [bowl3, rim3, *chk3], covers_hair=True))

    e_t3, _ = _build_tunic_torso(
        f"tlv_{sex}_spearman_hauberk", "Ring-Mail & Gaulish-Tartan Oath-Spearman Hauberk w/ Bronze Torc",
        p_mail, p_tartan_classic, p_mail, p_oxhide, p_bronze, p_bronze,
        pat_trunk=None, pat_shawl=None, with_sash=p_tartan_madder,
    )
    items.append(e_t3)
    items.append(_tlv_compile(f"tlv_{sex}_spearman_bracers", "Bronze-Splint & Leather Oath-Spearman Vambrace Gloves", "gloves",
                              _tlv_sealed_gloves(f"tlv_{sex}_spearman_bracers", p_bronze, p_oxhide)))
    br3 = _tlv_braccae(f"tlv_{sex}_spearman_braccae", p_tartan_classic)
    _tag_pbr(br3, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.65)
    items.append(_tlv_compile(f"tlv_{sex}_spearman_braccae", "Heavy Woad-and-Weld Tartan Spearman Braccae", "legs", br3, legged=True))
    items.append(_tlv_compile(f"tlv_{sex}_spearman_boots", "Bronze-Shinned Highland Spearman March-Boots", "feet",
                              _tlv_boots(f"tlv_{sex}_spearman_boots", p_iron, p_bronze, cuff_paint=p_oxhide, top=0.42)))
    items.append(_build_sagum_cloak(f"tlv_{sex}_spearman_sagum", "Checked Madder-and-Woad Spearman Sagum Cloak",
                                    p_tartan_madder, "talovolci/gaulish-tartan", core.KNEE - 0.02))

    # -------------------------------------------------------------------------------------------------------
    # TIER 4: `gaesum_skirmisher` — Brantomagos Plaid Gaesum Javelineer
    # -------------------------------------------------------------------------------------------------------
    circ4 = crown_band(f"tlv_{sex}_skirmisher_band_b", p_pigskin, f0=0.61, f1=0.73, ease=0.0175, flare=0.004)
    med4 = rosette(f"tlv_{sex}_skirmisher_med", (a1 + (b1 - a1) * 0.67) - bk1 * 0.114, -bk1, left1, 0.017, p_bronze, n=12, thick=0.008, rigid_joint="Head")
    items.append(_tlv_compile(f"tlv_{sex}_skirmisher_band", "Braided Leather & Bronze Spiral Javelineer Headband", "head", [circ4, med4], covers_hair=False))

    e_t4, h_t4 = _build_tunic_torso(
        f"tlv_{sex}_skirmisher_jerkin", "Weld-Yellow & Woad Tartan Gaesum Skirmisher Jerkin w/ Bronze Torc",
        p_tartan_weld, p_tartan_weld, p_pigskin, p_oxhide, p_bronze, p_coral,
        pat_trunk="talovolci/gaulish-tartan", pat_shawl=None, with_sash=p_oxhide, f_slv=0.46,
    )
    items.append(e_t4)
    items.append(_tlv_compile(f"tlv_{sex}_skirmisher_wraps", "Rawhide Javelin-Thrower Forearm & Wrist Wraps", "gloves",
                              _tlv_cuff_wraps(f"tlv_{sex}_skirmisher_wraps", p_pigskin, bangle_paint=p_bronze)))
    br4 = _tlv_braccae(f"tlv_{sex}_skirmisher_braccae", p_tartan_madder)
    _tag_pbr(br4, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.66)
    items.append(_tlv_compile(f"tlv_{sex}_skirmisher_braccae", "Bold Madder-and-Weld Tartan Skirmisher Braccae", "legs", br4, legged=True))
    items.append(_tlv_compile(f"tlv_{sex}_skirmisher_boots", "Supple Deerskin Highland Crag-Runner Gillie Boots", "feet",
                              _tlv_boots(f"tlv_{sex}_skirmisher_boots", p_oxhide, p_pigskin, cuff_paint=p_tartan_weld, top=0.33)))
    pads4, mnt4 = _dorsal_pad(f"tlv_{sex}_gaesum_quiver", p_oxhide, host_torso=h_t4)
    qv4, _ = _dorsal_box(f"tlv_{sex}_gaesum_case", mnt4, -0.01, 0.02, 0.14, 0.30, 0.085, p_oxhide)
    darts4 = [
        horn(f"tlv_{sex}_gaesum_dart_{kd}", [mnt4 + np.array([dx_d, 0.042, 0.12]), mnt4 + np.array([dx_d + 0.012, 0.048, 0.25])],
             0.012, 0.008, p_iron if kd == 1 else p_bronze, n=8, rows=5, rigid_joint="Spine2")
        for kd, dx_d in enumerate((-0.035, 0.005, 0.045))
    ]
    items.append(_tlv_compile(f"tlv_{sex}_gaesum_quiver", "Boiled-Leather Three-Gaesum Dorsal Javelin Quiver", "back", [*pads4, *_lock_dorsal([qv4, *darts4])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 5: `cloud_forest_archer` — Arduenna Cloud-Scarp Yew-Bow Hunter
    # -------------------------------------------------------------------------------------------------------
    hd5 = hood(f"tlv_{sex}_archer_hood_h", p_tartan_moss, ease=0.032, ease_low=0.050, open_front=0.96, low=-0.32, peak=0.035)
    _tag_pbr(hd5, pattern="talovolci/ogham-stave-hem", pat_albedo_mix=0.45)
    items.append(_tlv_compile(f"tlv_{sex}_archer_hood", "Oiled Cloud-Moss Wool Rain-Hood w/ Stave Trim", "head", [hd5], covers_hair=True))

    e_t5, h_t5 = _build_tunic_torso(
        f"tlv_{sex}_archer_tunic", "Oiled Cloud-Moss & Woad Bowman Tunic w/ Leather Bracer-Guard",
        p_tartan_moss, p_tartan_moss, p_pigskin, p_oxhide, p_bronze, p_bronze,
        pat_trunk="talovolci/gaulish-tartan", pat_shawl=None, with_sash=p_oxhide,
    )
    items.append(e_t5)
    items.append(_tlv_compile(f"tlv_{sex}_archer_gloves", "Reinforced Oxhide Celtic Yew-Bow Archer Gloves", "gloves",
                              _tlv_sealed_gloves(f"tlv_{sex}_archer_gloves", p_oxhide, p_pigskin)))
    br5 = _tlv_braccae(f"tlv_{sex}_archer_braccae", p_tartan_moss)
    _tag_pbr(br5, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.60)
    items.append(_tlv_compile(f"tlv_{sex}_archer_braccae", "Cloud-Moss & Woad Checked Stalker Braccae", "legs", br5, legged=True))
    items.append(_tlv_compile(f"tlv_{sex}_archer_boots", "Quiet-Soled Oiled Leather Cloud-Forest Stalker Boots", "feet",
                              _tlv_boots(f"tlv_{sex}_archer_boots", p_oxhide, p_lung_skin, cuff_paint=p_pigskin, top=0.37)))
    pads5, mnt5 = _dorsal_pad(f"tlv_{sex}_archer_quiver", p_pigskin, host_torso=h_t5)
    qv5, _ = _dorsal_box(f"tlv_{sex}_arrow_tube", mnt5, -0.015, 0.04, 0.12, 0.31, 0.085, p_pigskin)
    fletch5 = horn(f"tlv_{sex}_arrow_fletch", [mnt5 + np.array([0.04, 0.045, 0.13]), mnt5 + np.array([0.065, 0.052, 0.24])],
                   0.032, 0.038, p_tartan_weld, n=10, rows=5, rigid_joint="Spine2")
    wax5, _ = _dorsal_box(f"tlv_{sex}_wax_pouch", mnt5, -0.06, -0.065, 0.08, 0.12, 0.065, p_lung_skin)
    items.append(_tlv_compile(f"tlv_{sex}_archer_quiver", "Tooled-Hide Celtic Arrow Quiver & Lung-Wax Pouch", "back", [*pads5, *_lock_dorsal([qv5, fletch5, wax5])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 6: `clivobredos_lung_climber` — Clivobredos Cliff-Lung Stair & Rope Harvester
    # -------------------------------------------------------------------------------------------------------
    cap6 = _spherical_skull_dome(f"tlv_{sex}_climber_cap_d", p_lung_skin, f_brow=0.65, f_low=0.02, ease=0.0175)
    brm6 = brim(f"tlv_{sex}_climber_cap_br", 0.64, 0.032, p_lung_cord, ease=0.019, droop=0.008)
    ring6 = rosette(f"tlv_{sex}_climber_baro", (a1 + (b1 - a1) * 0.68) - bk1 * 0.116, -bk1, left1, 0.017, p_copper, n=12, thick=0.008, rigid_joint="Head")
    items.append(_tlv_compile(f"tlv_{sex}_climber_cap", "Cured Clivobredos Lung-Skin Mist-Cap & Pressure Ring", "head", [cap6, brm6, ring6], covers_hair=True))

    e_t6, h_t6 = _build_tunic_torso(
        f"tlv_{sex}_climber_harness", "Cured Scinropos Lung-Skin Climbing Harness over Woad Wool Tunic",
        p_tartan_classic, p_lung_skin, p_lung_skin, p_lung_cord, p_copper, p_copper,
        pat_trunk="talovolci/gaulish-tartan", pat_shawl=None, with_sash=p_lung_cord,
    )
    items.append(e_t6)
    items.append(_tlv_compile(f"tlv_{sex}_climber_mitts", "Resin-Gripped Lung-Skin Rope-Hauler Mitts", "gloves",
                              _tlv_sealed_gloves(f"tlv_{sex}_climber_mitts", p_lung_skin, p_lung_cord)))
    br6 = _tlv_braccae(f"tlv_{sex}_climber_braccae", p_lung_skin, bag=0.005)
    items.append(_tlv_compile(f"tlv_{sex}_climber_braccae", "Salt-Proof Lung-Skin & Wool Scarp-Climber Braccae", "legs", br6, legged=True))
    items.append(_tlv_compile(f"tlv_{sex}_climber_boots", "Iron-Cleated Bređoladra Lung-Stair Climbing Boots", "feet",
                              _tlv_boots(f"tlv_{sex}_climber_boots", p_iron, p_lung_skin, cuff_paint=p_lung_cord, top=0.39)))
    pads6, mnt6 = _dorsal_pad(f"tlv_{sex}_climber_hawser_pack", p_lung_skin, host_torso=h_t6)
    basket6, c_b6 = _dorsal_box(f"tlv_{sex}_comb_creel", mnt6, -0.02, 0.0, 0.22, 0.26, 0.11, p_lung_cord)
    hawser6 = horn(f"tlv_{sex}_scinropos_coil", [mnt6 + np.array([-0.11, 0.035, 0.13]), mnt6 + np.array([0.11, 0.035, 0.13])],
                   0.040, 0.040, p_lung_skin, n=12, rows=6, rigid_joint="Spine2")
    hook6 = rosette(f"tlv_{sex}_rib_clamp", c_b6 + np.array([0.0, 0.058, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.030, p_iron, n=10, thick=0.010, rigid_joint="Spine2")
    items.append(_tlv_compile(f"tlv_{sex}_climber_hawser_pack", "Coiled Scinropos Lung-Skin Hawser & Comb-Harvester Creel", "back", [*pads6, *_lock_dorsal([basket6, hawser6, hook6])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 7: `godstep_copper_smith` — Godostepos Lava-Rille Copper-Bronze & Aura-Quartz Smith
    # -------------------------------------------------------------------------------------------------------
    cap7 = _spherical_skull_dome(f"tlv_{sex}_smith_cap_d", p_copper, f_brow=0.65, f_low=0.04, ease=0.0176)
    bnd7 = crown_band(f"tlv_{sex}_smith_cap_b", p_pigskin, f0=0.60, f1=0.71, ease=0.0195, flare=0.003)
    qtz7 = rosette(f"tlv_{sex}_smith_quartz", (a1 + (b1 - a1) * 0.67) - bk1 * 0.116, -bk1, left1, 0.018, p_quartz, n=12, thick=0.010, rigid_joint="Head")
    items.append(_tlv_compile(f"tlv_{sex}_smith_cap", "Hammered Godstep Copper Skullcap w/ Aura-Quartz Cabochon", "head", [cap7, bnd7, qtz7], covers_hair=True))

    e_t7, h_t7 = _build_tunic_torso(
        f"tlv_{sex}_smith_apron_tunic", "Foundry-Pigskin & Basalt-Wool Godstep Copper-Smith Jerkin",
        p_pigskin, p_slate_wool, p_copper, p_oxhide, p_copper, p_quartz,
        pat_trunk=None, pat_shawl=None, with_sash=p_copper, f_slv=0.62,
    )
    items.append(e_t7)
    items.append(_tlv_compile(f"tlv_{sex}_smith_gauntlets", "Copper-Riveted Foundry-Pigskin Rille-Smith Gauntlets", "gloves",
                              _tlv_sealed_gloves(f"tlv_{sex}_smith_gauntlets", p_copper, p_pigskin)))
    br7 = _tlv_braccae(f"tlv_{sex}_smith_braccae", p_slate_wool, bag=0.005)
    items.append(_tlv_compile(f"tlv_{sex}_smith_braccae", "Basalt-Slate & Copper-Striped Lava-Tube Work Braccae", "legs", br7, legged=True))
    items.append(_tlv_compile(f"tlv_{sex}_smith_boots", "Copper-Capped Titanium-Basalt Slag-Proof Smith Boots", "feet",
                              _tlv_boots(f"tlv_{sex}_smith_boots", p_iron, p_pigskin, cuff_paint=p_copper, top=0.38)))
    pads7, mnt7 = _dorsal_pad(f"tlv_{sex}_smith_ingot_frame", p_pigskin, host_torso=h_t7)
    fr7, c_f7 = _dorsal_box(f"tlv_{sex}_ingot_hod", mnt7, -0.015, 0.0, 0.21, 0.25, 0.10, p_oxhide)
    ing7a = horn(f"tlv_{sex}_copper_bar", [mnt7 + np.array([-0.095, 0.035, 0.125]), mnt7 + np.array([0.095, 0.035, 0.125])],
                 0.028, 0.028, p_copper, n=10, rows=5, rigid_joint="Spine2")
    geode7 = rosette(f"tlv_{sex}_quartz_seal", c_f7 + np.array([0.0, 0.055, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.028, p_quartz, n=12, thick=0.011, rigid_joint="Spine2")
    items.append(_tlv_compile(f"tlv_{sex}_smith_ingot_frame", "Godstep Copper-Ingot & Aura-Quartz Crucible Hod", "back", [*pads7, *_lock_dorsal([fr7, ing7a, geode7])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 8: `nemeton_spiral_druid` — Spirladunon Sacred-Grove Spiral Druid & Ogham Seer
    # -------------------------------------------------------------------------------------------------------
    hd8 = hood(f"tlv_{sex}_druid_hood_h", p_druid_cream, ease=0.034, ease_low=0.054, open_front=0.95, low=-0.36, peak=0.04)
    _tag_pbr(hd8, pattern="talovolci/ogham-stave-hem", pat_albedo_mix=0.52)
    crn8 = crown_band(f"tlv_{sex}_druid_wreath", p_gold, f0=0.63, f1=0.72, ease=0.038, flare=0.004)
    items.append(_tlv_compile(f"tlv_{sex}_druid_hood", "White Cloud-Fleece Druidic Hood & Gold Spiral Fillet", "head", [hd8, crn8], covers_hair=True))

    e_t8, _ = _build_tunic_torso(
        f"tlv_{sex}_druid_vestment", "Bleached Cloud-Wool Sacred-Grove Vestment w/ Gold Torc & Stave Hems",
        p_druid_cream, p_druid_cream, p_woad_stave, p_gold, p_gold, p_quartz,
        pat_trunk="talovolci/ogham-stave-hem", pat_shawl="talovolci/right-spiral-triskele",
    )
    items.append(e_t8)
    cf8 = _tlv_cuff_wraps(f"tlv_{sex}_druid_bangles", p_druid_cream, bangle_paint=p_gold)
    _tag_pbr(cf8[0], pattern="talovolci/ogham-stave-hem", pat_albedo_mix=0.62)
    _tag_pbr(cf8[1], pattern="talovolci/ogham-stave-hem", pat_albedo_mix=0.62)
    items.append(_tlv_compile(f"tlv_{sex}_druid_bangles", "Ogham-Stave Wristbands & Gold Clockwise-Spiral Bangles", "gloves", cf8))
    br8 = _tlv_braccae(f"tlv_{sex}_druid_braccae", p_druid_cream, bag=0.007)
    _tag_pbr(br8, pattern="talovolci/ogham-stave-hem", pat_albedo_mix=0.55)
    items.append(_tlv_compile(f"tlv_{sex}_druid_braccae", "Undyed Cloud-Wool Stave-Hemmed Druidic Braccae", "legs", br8, legged=True))
    items.append(_tlv_compile(f"tlv_{sex}_druid_boots", "Gilt-Trimmed Pale Buckskin Nemeton Ritual Boots", "feet",
                              _tlv_boots(f"tlv_{sex}_druid_boots", p_pigskin, p_druid_cream, cuff_paint=p_gold, top=0.35)))
    items.append(_build_sagum_cloak(f"tlv_{sex}_druid_mantle", "Sacred Clockwise-Spiral & Stave-Script Druidic Mantle",
                                    p_druid_cream, "talovolci/right-spiral-triskele", core.KNEE - 0.08))

    # -------------------------------------------------------------------------------------------------------
    # TIER 9: `lake_pass_plaid_weaver` — Nemetos Brucos Loom-Steading Plaid Faktor
    # -------------------------------------------------------------------------------------------------------
    toq9 = _spherical_skull_dome(f"tlv_{sex}_weaver_toque_d", p_tartan_weld, f_brow=0.65, f_low=0.10, ease=0.0176, bulge=0.008)
    _tag_pbr(toq9, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.66)
    bnd9 = crown_band(f"tlv_{sex}_weaver_toque_b", p_druid_cream, f0=0.60, f1=0.72, ease=0.0195, flare=0.003)
    _tag_pbr(bnd9, pattern="talovolci/ogham-stave-hem", pat_albedo_mix=0.70)
    pin9 = rosette(f"tlv_{sex}_weaver_brooch", (a1 + (b1 - a1) * 0.66) - bk1 * 0.116, -bk1, left1, 0.016, p_silver, n=12, thick=0.008, rigid_joint="Head")
    items.append(_tlv_compile(f"tlv_{sex}_weaver_toque", "Tablet-Braided Tartan Loom-Master Toque & Silver Brooch", "head", [toq9, bnd9, pin9], covers_hair=True))

    e_t9, h_t9 = _build_tunic_torso(
        f"tlv_{sex}_weaver_tunic", "Multi-Sett Weld, Woad & Madder Plaid-Faktor Tunic & Silver Torc",
        p_tartan_madder, p_tartan_weld, p_tartan_classic, p_pigskin, p_silver, p_silver,
        pat_trunk="talovolci/gaulish-tartan", pat_shawl="talovolci/gaulish-tartan", with_sash=p_druid_cream,
    )
    items.append(e_t9)
    cf9 = _tlv_cuff_wraps(f"tlv_{sex}_weaver_mitts", p_tartan_weld, bangle_paint=p_silver)
    _tag_pbr(cf9[0], pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.62)
    _tag_pbr(cf9[1], pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.62)
    items.append(_tlv_compile(f"tlv_{sex}_weaver_mitts", "Card-Weaver Tartan Cuffs & Silver Thread-Rings", "gloves", cf9))
    br9 = _tlv_braccae(f"tlv_{sex}_weaver_braccae", p_tartan_weld, bag=0.009)
    _tag_pbr(br9, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.68)
    items.append(_tlv_compile(f"tlv_{sex}_weaver_braccae", "Weld-Gold & Woad Checked Loom-Clan Braccae", "legs", br9, legged=True))
    items.append(_tlv_compile(f"tlv_{sex}_weaver_boots", "Buckled Tan Calfskin Lake-Truce Market Boots", "feet",
                              _tlv_boots(f"tlv_{sex}_weaver_boots", p_oxhide, p_pigskin, cuff_paint=p_tartan_madder, top=0.34)))
    pads9, mnt9 = _dorsal_pad(f"tlv_{sex}_weaver_bale", p_pigskin, host_torso=h_t9)
    bale9, c_b9 = _dorsal_box(f"tlv_{sex}_plaid_bale", mnt9, -0.015, 0.0, 0.22, 0.25, 0.11, p_tartan_classic)
    _tag_pbr(bale9, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.72)
    skein9 = horn(f"tlv_{sex}_madder_skein", [mnt9 + np.array([-0.105, 0.032, 0.128]), mnt9 + np.array([0.105, 0.032, 0.128])],
                  0.036, 0.036, p_tartan_madder, n=12, rows=6, rigid_joint="Spine2")
    tally9 = rosette(f"tlv_{sex}_bale_seal", c_b9 + np.array([0.0, 0.058, 0.0]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.026, p_silver, n=12, thick=0.008, rigid_joint="Spine2")
    items.append(_tlv_compile(f"tlv_{sex}_weaver_bale", "Folded Breacan Plaid Trade-Bale & Vrivolci Madder Skein", "back", [*pads9, *_lock_dorsal([bale9, skein9, tally9])]))

    # -------------------------------------------------------------------------------------------------------
    # TIER 10: `gaisatai_torc_champion` — Torc-Sworn La Tène Heavy Sword-Champion
    # -------------------------------------------------------------------------------------------------------
    bowl10 = _spherical_skull_dome(f"tlv_{sex}_champion_helm_b", p_bronze, f_brow=0.63, f_low=-0.09, ease=0.0182)
    rim10 = crown_band(f"tlv_{sex}_champion_helm_r", p_gold, f0=0.61, f1=0.69, ease=0.0208, flare=0.004)
    chk10 = _cheek_and_nape_guards(f"tlv_{sex}_champion_helm", p_bronze)
    cr10 = crest(f"tlv_{sex}_champion_crest", 0.055, p_tartan_madder, rows=5, cols=15, a0=-0.9, a1=1.7, thick=0.012, host_part=bowl10)
    # Twin compact La Tène bronze trumpet-wings seated against temples
    wings10 = []
    for s_tag, sgn in (("L", 1.0), ("R", -1.0)):
        p_base = (a1 + (b1 - a1) * 0.72) + left1 * (sgn * 0.106) - bk1 * 0.015
        w_path = [
            p_base,
            p_base + left1 * (sgn * 0.032) + up1 * 0.034 - bk1 * 0.012,
            p_base + left1 * (sgn * 0.018) + up1 * 0.068 + bk1 * 0.014,
        ]
        wings10.append(horn(f"tlv_{sex}_champ_wing_{s_tag}", w_path, 0.015, 0.005, p_gold, n=10, rows=6, rigid_joint="Head"))
    items.append(_tlv_compile(f"tlv_{sex}_champion_helm", "Winged Bronze-and-Gold La Tène Champion War-Helm", "head", [bowl10, rim10, *chk10, cr10, *wings10], covers_hair=True))

    e_t10, _ = _build_armored_torso(
        f"tlv_{sex}_champion_cuirass", "Sculpted Bronze La Tène Champion Cuirass & Heavy Gold Torc",
        p_bronze, p_gold, p_tartan_madder, p_gold, p_coral, with_pauldrons=True, sash_paint=p_woad_stave,
    )
    items.append(e_t10)
    items.append(_tlv_compile(f"tlv_{sex}_champion_gauntlets", "Forged Bronze-and-Gold La Tène Plate Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"tlv_{sex}_champion_gauntlets", p_bronze, p_gold, finger_paint=p_oxhide)))
    br10 = _tlv_braccae(f"tlv_{sex}_champion_braccae", p_tartan_madder)
    _tag_pbr(br10, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.66)
    tas10 = _flat(pf.forged_tassets(f"tlv_{sex}_champion_tas", p_bronze, trim_paint=p_gold, lames=3, ease=0.026))
    items.append(_tlv_compile(f"tlv_{sex}_champion_braccae", "Bronze-Tasseted Madder-and-Weld Champion Braccae", "legs", [*br10, *tas10], legged=True))
    items.append(_tlv_compile(f"tlv_{sex}_champion_greaves", "Forged Bronze-and-Gold Champion Greaves & War-Boots", "feet",
                              pf.forged_greaves_and_sabatons(f"tlv_{sex}_champion_greaves", p_bronze, trim_paint=p_gold, boot_leather_paint=p_oxhide)))
    items.append(_build_sagum_cloak(f"tlv_{sex}_champion_sagum", "Madder-Crimson & Gold Triskele Champion War-Sagum",
                                    p_tartan_madder, "talovolci/right-spiral-triskele", core.KNEE - 0.06))

    # -------------------------------------------------------------------------------------------------------
    # TIER 11: `izani_legion_comandaros` — Returning Izani Legion Giant Comandaros Officer
    # -------------------------------------------------------------------------------------------------------
    gal11 = _flat(pf.forged_galea(
        f"tlv_{sex}_comandaros_galea", p_bronze, p_gold, crest_paint=p_porphyry_sagum,
        transverse=True, cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63,
    ))
    items.append(_tlv_compile(f"tlv_{sex}_comandaros_galea", "Gilded Izani-Gallic Transverse-Crested Comandaros Galea", "head", gal11, covers_hair=True))

    e_t11, _ = _build_armored_torso(
        f"tlv_{sex}_comandaros_lorica", "Izani-Gallic Bronze Lorica Cuirass w/ Gold Torc & Tartan Arming-Sleeves",
        p_lorica, p_gold, p_tartan_classic, p_gold, p_gold, with_pauldrons=True, sash_paint=p_porphyry_sagum,
    )
    items.append(e_t11)
    items.append(_tlv_compile(f"tlv_{sex}_comandaros_manica", "Laminated Bronze-and-Steel Legion Officer Manica Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"tlv_{sex}_comandaros_manica", p_lorica, p_gold, finger_paint=p_oxhide)))
    br11 = _tlv_braccae(f"tlv_{sex}_comandaros_braccae", p_tartan_classic)
    _tag_pbr(br11, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.64)
    tas11 = _flat(pf.forged_tassets(f"tlv_{sex}_comandaros_tas", p_lorica, trim_paint=p_gold, lames=4, ease=0.026))
    items.append(_tlv_compile(f"tlv_{sex}_comandaros_braccae", "Pteruges-Tasseted Gaulish Tartan Comandaros Braccae", "legs", [*br11, *tas11], legged=True))
    items.append(_tlv_compile(f"tlv_{sex}_comandaros_greaves", "Gilded Legion Greaves over Hobnailed Highland Caligae-Boots", "feet",
                              pf.forged_greaves_and_sabatons(f"tlv_{sex}_comandaros_greaves", p_lorica, trim_paint=p_gold, boot_leather_paint=p_oxhide)))
    items.append(_build_sagum_cloak(f"tlv_{sex}_comandaros_cloak", "Imperial Porphyry & Clockwise-Triskele Comandaros Paludamentum",
                                    p_porphyry_sagum, "talovolci/right-spiral-triskele", core.KNEE - 0.06))

    # -------------------------------------------------------------------------------------------------------
    # TIER 12: `gedorix_spiral_high_chief` — Spirladunon Gold-Torc High Rix & Warlord
    # -------------------------------------------------------------------------------------------------------
    bowl12 = _spherical_skull_dome(f"tlv_{sex}_rix_helm_b", p_gold, f_brow=0.64, f_low=-0.09, ease=0.0184)
    rim12 = crown_band(f"tlv_{sex}_rix_helm_r", p_woad_stave, f0=0.61, f1=0.71, ease=0.0210, flare=0.005)
    _tag_pbr(rim12, pattern="talovolci/right-spiral-triskele", pat_albedo_mix=0.70)
    chk12 = _cheek_and_nape_guards(f"tlv_{sex}_rix_helm", p_gold)
    cr12 = crest(f"tlv_{sex}_rix_crest", 0.062, p_gold, rows=5, cols=15, a0=-1.0, a1=1.8, thick=0.011, host_part=bowl12)
    qtz12 = rosette(f"tlv_{sex}_rix_brow_gem", (a1 + (b1 - a1) * 0.67) - bk1 * 0.120, -bk1, left1, 0.020, p_quartz, n=14, thick=0.011, rigid_joint="Head")
    items.append(_tlv_compile(f"tlv_{sex}_rix_helm", "Agris-Style Repoussé Gold, Woad-Enamel & Aura-Quartz High-Rix Helm", "head", [bowl12, rim12, *chk12, cr12, qtz12], covers_hair=True))

    e_t12, _ = _build_armored_torso(
        f"tlv_{sex}_rix_cuirass", "Gilded Bronze & Spiral-Filigree High-Rix Royal Cuirass w/ Gold Torc",
        p_gold, p_bronze, p_woad_stave, p_gold, p_quartz, with_pauldrons=True, sash_paint=p_tartan_madder,
    )
    items.append(e_t12)
    items.append(_tlv_compile(f"tlv_{sex}_rix_gauntlets", "Gilded Repoussé Spiral-Scroll Royal War-Gauntlets", "gloves",
                              pf.forged_plate_gauntlets(f"tlv_{sex}_rix_gauntlets", p_gold, p_bronze, finger_paint=p_oxhide)))
    br12 = _tlv_braccae(f"tlv_{sex}_rix_braccae", p_woad_stave)
    _tag_pbr(br12, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.68)
    tas12 = _flat(pf.forged_tassets(f"tlv_{sex}_rix_tas", p_gold, trim_paint=p_bronze, lames=4, ease=0.026))
    items.append(_tlv_compile(f"tlv_{sex}_rix_braccae", "Gold-Tasseted Royal Tartan & Triskele High-Rix Braccae", "legs", [*br12, *tas12], legged=True))
    items.append(_tlv_compile(f"tlv_{sex}_rix_greaves", "Repoussé Gold & Tin-Bronze High-Rix Royal Greave-Boots", "feet",
                              pf.forged_greaves_and_sabatons(f"tlv_{sex}_rix_greaves", p_gold, trim_paint=p_bronze, boot_leather_paint=p_oxhide)))
    items.append(_build_sagum_cloak(f"tlv_{sex}_rix_mantle", "Spirladunon High-Rix Gold-Couched Clockwise-Triskele Royal Mantle",
                                    p_woad_stave, "talovolci/right-spiral-triskele", core.KNEE - 0.08))

    return items


# ===========================================================================================================
# 4. `peoples.json` OVERLAY ENTRY (`12` SYMMETRIC TIERS, `sum == 1.000000`, ALL 8+3 ARMS EQUIPPED)
# ===========================================================================================================
TALOVOLCI_TIERS: List[List[Any]] = [
    ["axeman",                    0.12],
    ["envoy",                     0.06],
    ["spirladunon_oath_spearman", 0.12],
    ["gaesum_skirmisher",         0.11],
    ["cloud_forest_archer",       0.10],
    ["clivobredos_lung_climber",  0.09],
    ["godstep_copper_smith",      0.08],
    ["nemeton_spiral_druid",      0.05],
    ["lake_pass_plaid_weaver",    0.09],
    ["gaisatai_torc_champion",    0.07],
    ["izani_legion_comandaros",   0.06],
    ["gedorix_spiral_high_chief", 0.05],
]

TALOVOLCI_TIER_LABELS: Dict[str, str] = {
    "axeman":                    "Talovolci Cloud-Timber Axeman & Murus Gallicus Forester",
    "envoy":                     "Daridel Treaty Envoy & Stave-Law Remembrancer",
    "spirladunon_oath_spearman": "Spirladunon Spiral-Moot Oath-Spearman",
    "gaesum_skirmisher":         "Brantomagos Plaid Gaesum Javelineer",
    "cloud_forest_archer":       "Arduenna Cloud-Scarp Yew-Bow Hunter",
    "clivobredos_lung_climber":  "Clivobredos Cliff-Lung Stair & Rope Harvester",
    "godstep_copper_smith":      "Godostepos Lava-Rille Copper-Bronze & Aura-Quartz Smith",
    "nemeton_spiral_druid":      "Spirladunon Sacred-Grove Spiral Druid & Ogham Seer",
    "lake_pass_plaid_weaver":    "Nemetos Brucos Loom-Steading Plaid Faktor",
    "gaisatai_torc_champion":    "Torc-Sworn La Tène Heavy Sword-Champion",
    "izani_legion_comandaros":   "Returning Izani Legion Giant Comandaros Officer",
    "gedorix_spiral_high_chief": "Spirladunon Gold-Torc High Rix & Warlord",
}


def _outfits_for_sex(s: str) -> Dict[str, Dict[str, Any]]:
    is_m = (s == "m")
    axeman_o: Dict[str, Any] = {
        "head":   f"tlv_{s}_axeman_cap",
        "torso":  f"tlv_{s}_axeman_tunic",
        "gloves": f"tlv_{s}_axeman_mitts",
        "legs":   f"tlv_{s}_axeman_braccae",
        "feet":   f"tlv_{s}_axeman_boots",
        "back":   f"tlv_{s}_axeman_timber_rig",
        "hold":   {"R": "axe", "L": "msh_talovolci_round_shield"},
    }
    if is_m:
        axeman_o["beard"] = "rustic_m_axeman_stache"

    return {
        "axeman": axeman_o,
        "envoy": {
            "head":   f"tlv_{s}_envoy_fillet",
            "torso":  f"tlv_{s}_envoy_tunic",
            "gloves": f"tlv_{s}_envoy_cuffs",
            "legs":   f"tlv_{s}_envoy_braccae",
            "feet":   f"tlv_{s}_envoy_boots",
            "back":   f"tlv_{s}_envoy_sagum",
            "hold":   {"R": "msh_talovolci_la_tene_dagger"},
        },
        "spirladunon_oath_spearman": {
            "head":   f"tlv_{s}_spearman_helm",
            "torso":  f"tlv_{s}_spearman_hauberk",
            "gloves": f"tlv_{s}_spearman_bracers",
            "legs":   f"tlv_{s}_spearman_braccae",
            "feet":   f"tlv_{s}_spearman_boots",
            "back":   f"tlv_{s}_spearman_sagum",
            "hold":   {"R": "msh_talovolci_gallic_spear", "L": "msh_talovolci_long_oval_shield"},
        },
        "gaesum_skirmisher": {
            "head":   f"tlv_{s}_skirmisher_band",
            "torso":  f"tlv_{s}_skirmisher_jerkin",
            "gloves": f"tlv_{s}_skirmisher_wraps",
            "legs":   f"tlv_{s}_skirmisher_braccae",
            "feet":   f"tlv_{s}_skirmisher_boots",
            "back":   f"tlv_{s}_gaesum_quiver",
            "facepaint": {"style": "seeker_chevrons", "color1": "#2c4c7e", "color2": "#dce5f0", "amount": 0.72},
            "hold":   {"R": "msh_talovolci_gaesum", "L": "msh_talovolci_oblong_shield"},
        },
        "cloud_forest_archer": {
            "head":   f"tlv_{s}_archer_hood",
            "torso":  f"tlv_{s}_archer_tunic",
            "gloves": f"tlv_{s}_archer_gloves",
            "legs":   f"tlv_{s}_archer_braccae",
            "feet":   f"tlv_{s}_archer_boots",
            "back":   f"tlv_{s}_archer_quiver",
            "hold":   {"L": "msh_talovolci_celtic_bow_arrow", "arrow": "msh_talovolci_celtic_arrow"},
        },
        "clivobredos_lung_climber": {
            "head":   f"tlv_{s}_climber_cap",
            "torso":  f"tlv_{s}_climber_harness",
            "gloves": f"tlv_{s}_climber_mitts",
            "legs":   f"tlv_{s}_climber_braccae",
            "feet":   f"tlv_{s}_climber_boots",
            "back":   f"tlv_{s}_climber_hawser_pack",
            "hold":   {"R": "msh_talovolci_la_tene_dagger"},
        },
        "godstep_copper_smith": {
            "head":   f"tlv_{s}_smith_cap",
            "torso":  f"tlv_{s}_smith_apron_tunic",
            "gloves": f"tlv_{s}_smith_gauntlets",
            "legs":   f"tlv_{s}_smith_braccae",
            "feet":   f"tlv_{s}_smith_boots",
            "back":   f"tlv_{s}_smith_ingot_frame",
            "hold":   {"R": "msh_talovolci_la_tene_dagger"},
        },
        "nemeton_spiral_druid": {
            "head":   f"tlv_{s}_druid_hood",
            "torso":  f"tlv_{s}_druid_vestment",
            "gloves": f"tlv_{s}_druid_bangles",
            "legs":   f"tlv_{s}_druid_braccae",
            "feet":   f"tlv_{s}_druid_boots",
            "back":   f"tlv_{s}_druid_mantle",
            "hold":   {"R": "msh_talovolci_gallic_spear"},
        },
        "lake_pass_plaid_weaver": {
            "head":   f"tlv_{s}_weaver_toque",
            "torso":  f"tlv_{s}_weaver_tunic",
            "gloves": f"tlv_{s}_weaver_mitts",
            "legs":   f"tlv_{s}_weaver_braccae",
            "feet":   f"tlv_{s}_weaver_boots",
            "back":   f"tlv_{s}_weaver_bale",
        },
        "gaisatai_torc_champion": {
            "head":   f"tlv_{s}_champion_helm",
            "torso":  f"tlv_{s}_champion_cuirass",
            "gloves": f"tlv_{s}_champion_gauntlets",
            "legs":   f"tlv_{s}_champion_braccae",
            "feet":   f"tlv_{s}_champion_greaves",
            "back":   f"tlv_{s}_champion_sagum",
            "facepaint": {"style": "war_tears", "color1": "#2c4c7e", "color2": "#dce5f0", "amount": 0.78},
            "hold":   {"R": "msh_talovolci_la_tene_long_sword", "L": "msh_talovolci_hexagonal_shield"},
        },
        "izani_legion_comandaros": {
            "head":   f"tlv_{s}_comandaros_galea",
            "torso":  f"tlv_{s}_comandaros_lorica",
            "gloves": f"tlv_{s}_comandaros_manica",
            "legs":   f"tlv_{s}_comandaros_braccae",
            "feet":   f"tlv_{s}_comandaros_greaves",
            "back":   f"tlv_{s}_comandaros_cloak",
            "hold":   {"R": "msh_talovolci_la_tene_long_sword", "L": "msh_talovolci_rectangular_shield"},
        },
        "gedorix_spiral_high_chief": {
            "head":   f"tlv_{s}_rix_helm",
            "torso":  f"tlv_{s}_rix_cuirass",
            "gloves": f"tlv_{s}_rix_gauntlets",
            "legs":   f"tlv_{s}_rix_braccae",
            "feet":   f"tlv_{s}_rix_greaves",
            "back":   f"tlv_{s}_rix_mantle",
            "hold":   {"R": "msh_talovolci_la_tene_long_sword", "L": "msh_talovolci_oblong_shield"},
        },
    }


def _build_people_entry() -> Dict[str, Any]:
    return {
        "id": "talovolci",
        "aliases": ["cloud_giants", "crag_men"],
        "name": "Talovolci · Cloud Giants",
        "godot_native": True,
        "note": (
            "Two-armed bluish-white Cloud Giants of the Southern Highlands, Spirladunon, Clivobredos Cliff-Lungs, "
            "Godstep Lava-Stair, and Daridel (2.3–2.6 m, scale [1.33, 1.43]; LORE.md §6.21): Gaulish/La Tène clockwise "
            "spiral civilization wearing weld-yellow, woad-blue & madder-red checked tartan braccae and sagum cloaks, "
            "twisted bronze/silver/gold torcs, Scinropos lung-skin climbing harnesses, Godstep volcanic copper & "
            "aura-quartz, and returning Izani Legion comandaros gear (12 symmetric M+F tiers = 144 v2 1K PBR garments)."
        ),
        "scale": [1.33, 1.43],
        "ancestry": {
            "african":   [0.00, 0.05],
            "asian":     [0.00, 0.18],
            "caucasian": [0.78, 1.00],
        },
        "skin": ["#dce5f0", "#cbd7e6", "#b9c8dc", "#a6b7cf"],
        "hair": ["#0d0f14", "#161a22", "#202530"],
        "eyes": ["#486884", "#5c7d99", "#3c5872", "#6b889e"],
        "grey": 0.42,
        "beard": 0.65,
        "morph": {
            "muscle": [0.18, 0.68],
            "weight": [-0.10, 0.35],
        },
        "styles": {
            "male": [
                "braid01",
                "long01",
                "scalpviking",
                "fourstrandbraid",
                "hair_barb_02_braided_temple_lion_mane",
                "hair_barb_04_chevron_crown_braid_mane",
                "hair_barb_10_half_topknot_braided_mane",
                "hair_s3_10_long_back_plait",
            ],
            "female": [
                "braid01",
                "fourstrandbraid",
                "long01",
                "hair_f1_02_single_back_braid",
                "hair_f1_03_twin_shoulder_braids",
                "hair_f5_07_thick_twin_dutch_braids",
                "hair_cf_02_crown_braid_long_waves",
                "hair_cf_04_parted_twin_back_braids",
            ],
        },
        "tiers": TALOVOLCI_TIERS,
        "tier_labels": TALOVOLCI_TIER_LABELS,
        "outfits": {
            "male": _outfits_for_sex("m"),
            "female": _outfits_for_sex("f"),
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    with talovolci_motif_scope():
        print("[talovolci_native] Compiling 72 mpfb_male Cloud Giant garments (12 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_talovolci_for_sex("m")

        print("[talovolci_native] Compiling 72 mpfb_female Cloud Giant garments (12 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_talovolci_for_sex("f")

    people_entry = _build_people_entry()
    tier_sum = round(sum(float(w) for _, w in people_entry["tiers"]), 6)
    assert abs(tier_sum - 1.0) < 1e-6, f"Tier shares sum to {tier_sum} != 1.0!"
    assert len(male_items) == 72 and len(female_items) == 72, f"Expected 72M+72F, got {len(male_items)}M+{len(female_items)}F!"

    props_db = {p["id"] for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}
    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
            for hk in ("R", "L", "arrow"):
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
