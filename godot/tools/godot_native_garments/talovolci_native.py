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
    "tlv_sarina_dun":    "#8c7555",  # Fulled highland dun-ochre chieftess riding wool
    "tlv_sarina_dun_dk": "#5e4a33",  # Oiled dark oak-dun cap & boot leather
    "tlv_sarina_white_fur":"#eee9dc",# Winter cloud-wolf / highland hare white fur trim
    "tlv_sarina_linen":  "#e2dbc9",  # Bleached highland flax-linen wraps & pleated under-tunica
    "tlv_sarina_crimson":"#a82620",  # Royal Vrivolci madder-crimson ringed sashes & piping
    "tlv_sarina_woad_br":"#2e5b98",  # Bright Gaulish woad-blue lappet borders, clavi & arrow fletching
    "tlv_sarina_quiver": "#6d462e",  # Tooled russet oxhide gorytos bow-case leather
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


def _strip_non_head_jaw_bleed(glb_path: Path, slot: str) -> None:
    """Guarantee strictly 0.0 `Head` bone weight on all non-`head` slots by transferring any residual neck-top `Head` weight to `Neck`."""
    if slot == "head" or not glb_path.exists():
        return
    import struct
    j, b_raw = _compiler.glbio.read_glb(glb_path.read_bytes())
    if not j.get("skins"):
        return
    jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in j["skins"][0]["joints"]]
    if "Head" not in jnames or "Neck" not in jnames:
        return
    head_i = jnames.index("Head")
    neck_i = jnames.index("Neck")
    at = j["meshes"][0]["primitives"][0]["attributes"]
    if "JOINTS_0" not in at or "WEIGHTS_0" not in at:
        return
    JJ = _compiler.glbio.accessor(j, b_raw, at["JOINTS_0"]).copy()
    WW_f = _compiler.glbio.accessor(j, b_raw, at["WEIGHTS_0"]).astype(np.float64)
    mask = (JJ == head_i) & (WW_f > 1e-7)
    if not mask.any():
        return
    for vi in np.nonzero(mask.any(axis=1))[0]:
        hm = mask[vi]
        w_move = float(WW_f[vi, hm].sum())
        WW_f[vi, hm] = 0.0
        JJ[vi, hm] = 0
        nk_cols = np.nonzero((JJ[vi] == neck_i) & (WW_f[vi] > 1e-7))[0]
        if len(nk_cols):
            c0 = int(nk_cols[0])
            WW_f[vi, c0] = WW_f[vi, c0] + w_move
        else:
            z_cols = np.nonzero(WW_f[vi] <= 1e-7)[0]
            c0 = int(z_cols[0])
            JJ[vi, c0] = neck_i
            WW_f[vi, c0] = w_move
        s_f = float(WW_f[vi].sum())
        if s_f > 1e-9:
            WW_f[vi] /= s_f

    b_mut = bytearray(b_raw)
    dtype_map = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
    # Pack JOINTS_0
    acc_j = j["accessors"][at["JOINTS_0"]]
    bv_j = j["bufferViews"][acc_j["bufferView"]]
    raw_j = np.ascontiguousarray(JJ.astype(dtype_map[int(acc_j["componentType"])])).tobytes()
    off_j = bv_j.get("byteOffset", 0) + acc_j.get("byteOffset", 0)
    assert len(raw_j) <= bv_j["byteLength"]
    b_mut[off_j:off_j + len(raw_j)] = raw_j

    # Pack WEIGHTS_0 (glbio.accessor returns normalized [0..1] floats -> quantize back to exact-sum-255 u8 when componentType==5121!)
    acc_w = j["accessors"][at["WEIGHTS_0"]]
    bv_w = j["bufferViews"][acc_w["bufferView"]]
    if int(acc_w["componentType"]) == 5121 and acc_w.get("normalized"):
        W_i = np.clip(np.rint(np.clip(WW_f, 0.0, 1.0) * 255.0), 0, 255).astype(np.int32)
        diff_w = 255 - W_i.sum(axis=1)
        max_col = np.argmax(W_i, axis=1)
        W_i[np.arange(len(W_i)), max_col] = np.clip(W_i[np.arange(len(W_i)), max_col] + diff_w, 0, 255)
        raw_w = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
    else:
        raw_w = np.ascontiguousarray(WW_f.astype(dtype_map[int(acc_w["componentType"])])).tobytes()
    off_w = bv_w.get("byteOffset", 0) + acc_w.get("byteOffset", 0)
    assert len(raw_w) <= bv_w["byteLength"]
    b_mut[off_w:off_w + len(raw_w)] = raw_w
    js_bytes = json.dumps(j, separators=(",", ":")).encode()
    js_bytes += b" " * ((-len(js_bytes)) % 4)
    bin_bytes = bytes(b_mut) + b"\0" * ((-len(b_mut)) % 4)
    j["buffers"] = [{"byteLength": len(bin_bytes)}]
    js_bytes = json.dumps(j, separators=(",", ":")).encode()
    js_bytes += b" " * ((-len(js_bytes)) % 4)
    out_glb = (
        struct.pack("<III", 0x46546C67, 2, 28 + len(js_bytes) + len(bin_bytes))
        + struct.pack("<II", len(js_bytes), 0x4E4F534A) + js_bytes
        + struct.pack("<II", len(bin_bytes), 0x004E4942) + bin_bytes
    )
    glb_path.write_bytes(out_glb)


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
    dst_glb = out_dir / f"{gid}.glb"
    if ckpt_p and Path(ckpt_p).exists():
        ck = json.loads(Path(ckpt_p).read_text(encoding="utf-8"))
        k_id = f"{body_id}:{gid}"
        if k_id in ck and dst_glb.exists() and (out_dir / f"{gid}.gshapes.bin").exists():
            _strip_non_head_jaw_bleed(dst_glb, slot)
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
    _strip_non_head_jaw_bleed(dst_glb, slot)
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
    items.append(_tlv_compile(f"tlv_{sex}_climber_boots", "Iron-Cleated Bretholadra Lung-Stair Climbing Boots", "feet",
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

    # -------------------------------------------------------------------------------------------------------
    # TIER 13 (HERO, 0.0 crowd share): `sarina_talovo_chieftess` — Sarina · Talovolci Gaulish Chieftess (`talovo`)
    # -------------------------------------------------------------------------------------------------------
    items.extend(_build_sarina_chieftess_for_sex(sex))

    return items


def _sculpted_diamond_plaque(
    name: str,
    ctr: np.ndarray,
    n_out: np.ndarray,
    up_ax: np.ndarray,
    dh: float,
    dw: float,
    paint: Any,
    thick: float = 0.0085,
    rigid_joint: Optional[str] = None,
    role: Optional[str] = "band",
) -> Part:
    """Watertight 3D beveled diamond/lozenge repoussé plaque (`4`-ring stepped facet profile)."""
    u_n = np.asarray(n_out, dtype=np.float64)
    u_n /= max(float(np.linalg.norm(u_n)), 1e-9)
    u_v = np.asarray(up_ax, dtype=np.float64) - u_n * float(np.dot(up_ax, n_out))
    u_v /= max(float(np.linalg.norm(u_v)), 1e-9)
    u_h = np.cross(u_v, u_n)
    u_h /= max(float(np.linalg.norm(u_h)), 1e-9)
    c0 = np.asarray(ctr, dtype=np.float64)
    # 8-col rounded-corner diamond ring
    dirs = [
        (0.0, 1.0), (0.48, 0.52), (1.0, 0.0), (0.48, -0.52),
        (0.0, -1.0), (-0.48, -0.52), (-1.0, 0.0), (-0.48, 0.52),
    ]
    Q_d = []
    for rs, z_n in (
        (0.03, thick * 0.95),
        (0.54, thick * 0.92),
        (0.86, thick * 0.72),
        (1.00, thick * 0.25),
        (0.96, -thick * 0.35),
    ):
        Q_d.append([c0 + u_h * (hx * dw * rs) + u_v * (vy * dh * rs) + u_n * z_n for hx, vy in dirs])
    pt = Part(name, np.array(Q_d, dtype=np.float64), True, ["body"] * len(Q_d), paint, rigid_joint=rigid_joint, role=role)
    pt.no_conform = True
    return pt


def _build_sarina_chieftess_for_sex(sex: str) -> List[Dict[str, Any]]:
    """Build all 6 bespoke 1K PBR pieces for Sarina, Talovolci Gaulish Chieftess (`tlv_{sex}_sarina_*`)."""
    out_items: List[Dict[str, Any]] = []
    TOP, SHOULDER, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.SHOULDER, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )

    # Bespoke Gaulish Chieftess Palette & Material Mixes
    p_gold = P("tlv_rix_gold", 0.018, [
        B("top", 0.0, 0.012, "solid", "tlv_weld_yellow"),
        B("bottom", 0.0, 0.012, "solid", "tlv_torc_bronze"),
    ], fabric="metal.gold")
    p_gold_spiral = P("tlv_rix_gold", 0.018, [
        B("top", 0.0, 0.018, "tlv_spiral", "tlv_weld_yellow", "tlv_torc_bronze"),
    ], panels=[PN(0.0, 1.0, "tlv_spiral", "tlv_rix_gold", "tlv_torc_bronze")], fabric="metal.gold")
    p_bronze_rich = P("tlv_torc_bronze", 0.022, [
        B("top", 0.0, 0.018, "solid", "tlv_rix_gold"),
        B("bottom", 0.0, 0.018, "solid", "tlv_rix_gold"),
    ], panels=[PN(0.05, 0.95, "tlv_spiral", "tlv_rix_gold", "tlv_torc_bronze")], fabric="metal.bronze")
    p_white_fur = P("tlv_sarina_white_fur", 0.05, [
        B("bottom", 0.0, 0.018, "solid", "tlv_cream_fleece"),
    ], fabric="fur.wolf")
    p_crimson = P("tlv_sarina_crimson", 0.05, [
        B("bottom", 0.0, 0.032, "stripes_v", "tlv_madder_deep", "tlv_sarina_crimson"),
    ], fabric="cloth.wool.fulled")
    p_woad_pleat = P("tlv_sarina_woad_br", 0.05, [
        B("top", 0.0, 0.022, "solid", "tlv_woad_indigo"),
        B("bottom", 0.0, 0.022, "solid", "tlv_woad_indigo"),
    ], fabric="cloth.weave.twill")
    p_woad_clavus = P("tlv_sarina_woad_br", 0.04, [
        B("top", 0.0, 0.015, "solid", "tlv_rix_gold"),
        B("bottom", 0.0, 0.015, "solid", "tlv_rix_gold"),
    ], panels=[
        PN(0.00, 0.22, "solid", "tlv_woad_indigo", "tlv_woad_indigo"),
        PN(0.22, 0.78, "stripes_h", "tlv_sarina_linen", "tlv_sarina_woad_br"),
        PN(0.78, 1.00, "solid", "tlv_woad_indigo", "tlv_woad_indigo"),
    ], fabric="cloth.weave.twill")
    p_linen_pleat = P("tlv_sarina_linen", 0.05, [
        B("bottom", 0.0, 0.024, "stripes_v", "tlv_cream_fleece", "tlv_sarina_linen"),
    ], panels=[PN(0.0, 1.0, "stripes_v", "tlv_cream_fleece", "tlv_sarina_linen")], fabric="cloth.weave.twill")
    p_oxhide_strap = P("tlv_oxhide_dark", 0.035, [
        B("top", 0.0, 0.014, "solid", "tlv_rix_gold"),
        B("bottom", 0.0, 0.014, "solid", "tlv_rix_gold"),
    ], fabric="leather.cuir_bouilli")
    p_quiver_hide = P("tlv_sarina_quiver", 0.04, [
        B("top", 0.0, 0.035, "solid", "tlv_oxhide_dark"),
        B("bottom", 0.0, 0.028, "solid", "tlv_rix_gold"),
    ], fabric="leather.cuir_bouilli")
    p_scabbard_woad = P("tlv_sarina_woad_br", 0.03, [
        B("top", 0.0, 0.045, "solid", "tlv_rix_gold"),
        B("bottom", 0.0, 0.055, "solid", "tlv_rix_gold"),
    ], panels=[
        PN(0.00, 0.14, "solid", "tlv_rix_gold", "tlv_rix_gold"),
        PN(0.14, 0.86, "tlv_spiral", "tlv_sarina_woad_br", "tlv_woad_indigo"),
        PN(0.86, 1.00, "solid", "tlv_rix_gold", "tlv_rix_gold"),
    ], fabric="leather.polished")
    p_fletch_woad = P("tlv_sarina_woad_br", 0.03, [
        B("top", 0.0, 0.032, "solid", "tlv_sarina_linen"),
    ], fabric="plumage.feathers.raptor")
    p_arrow_wood = P("tlv_oak_tan", 0.04, fabric="leather.foundry.pigskin")
    p_sarina_braccae = P("tlv_woad_blue", 0.08, [
        B("bottom", 0.00, 0.055, "tlv_ogham", "tlv_madder_red", "tlv_cream_fleece"),
        B("top", 0.00, 0.035, "tlv_spiral", "tlv_weld_yellow", "tlv_woad_indigo"),
    ], panels=[PN(0.0, 1.0, "tlv_tartan", "tlv_weld_yellow", "tlv_woad_blue")], fabric="cloth.wool.fulled")

    # =======================================================================================================
    # 1. HEAD: `tlv_{sex}_sarina_winged_cap` — Winged Gaulish Chieftess Phrygian Cap, Fur Roll & Coin-Brow
    # =======================================================================================================
    gid_h = f"tlv_{sex}_sarina_winged_cap"
    a_r, b_r, up_r, bk_r, _, _, f_eyes, _, _, _ = head_landmarks_exact()
    a = np.array([0.0, float(a_r[1]), float(a_r[2])], dtype=np.float64)
    b = np.array([0.0, float(b_r[1]), float(b_r[2])], dtype=np.float64)
    up = np.array([0.0, float(up_r[1]), float(up_r[2])], dtype=np.float64)
    up /= max(float(np.linalg.norm(up)), 1e-9)
    bk = np.array([0.0, float(bk_r[1]), float(bk_r[2])], dtype=np.float64)
    bk /= max(float(np.linalg.norm(bk)), 1e-9)
    left = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    h_span = max(0.18, float(np.linalg.norm(b - a)))
    sc = h_span / 0.232

    p_cap_gaul = P("tlv_sarina_dun", 0.06, [
        B("top", 0.0, 0.045, "solid", "tlv_sarina_crimson"),
        B("bottom", 0.0, 0.030, "solid", "tlv_sarina_dun_dk"),
    ], panels=[
        PN(0.06, 0.44, "tlv_tartan", "tlv_weld_yellow", "tlv_woad_blue"),
        PN(0.465, 0.535, "tlv_spiral", "tlv_rix_gold", "tlv_sarina_woad_br"),
        PN(0.56, 0.94, "tlv_tartan", "tlv_weld_yellow", "tlv_woad_blue"),
    ], fabric="cloth.wool.fulled")

    # 1A. High forward-nodding Phrygian-Gaulish soft war-cap (`rows=22, n=44`)
    rows_c, n_c = 22, 44
    angs_c = np.linspace(0.0, 2.0 * math.pi, n_c, endpoint=False)
    ds_c = [bk * math.cos(an) + left * math.sin(an) for an in angs_c]
    c_sph = a + (b - a) * 0.56
    h_top_sk = first_hit(c_sph, up)
    r_top_sk = (float(h_top_sk) if (h_top_sk is not None and 0.05 < h_top_sk < 0.18) else 0.110) + 0.019
    f_brow_cap = max(float(f_eyes) + 0.12, 0.65)
    f_low_cap = -0.06
    ease_cap = 0.0192

    rim_c = np.zeros((n_c, 3), dtype=np.float64)
    r_eq_c = np.zeros(n_c, dtype=np.float64)
    for j, (an, d_v) in enumerate(zip(angs_c, ds_c)):
        he = first_hit(c_sph, d_v)
        r_eq_c[j] = (float(he) if (he is not None and 0.045 < he < 0.16) else 0.096) + ease_cap
        af = abs(an - math.pi)
        w_f = (0.5 + 0.5 * math.cos(math.pi * af / (0.55 * math.pi))) ** 0.80 if af < 0.55 * math.pi else 0.0
        f0_j = f_low_cap + (f_brow_cap - f_low_cap) * w_f
        c_r0 = a + (b - a) * max(f0_j, 0.18)
        h0 = first_hit(c_r0, d_v)
        r0 = (float(h0) if (h0 is not None and 0.040 < h0 < 0.16) else (r_eq_c[j] - ease_cap)) + ease_cap
        rim_c[j] = (a + (b - a) * f0_j) + d_v * r0

    Q_cap = np.zeros((rows_c, n_c, 3), dtype=np.float64)
    Q_cap[0] = rim_c
    p_crown_base = c_sph + up * (r_top_sk * 0.58)
    for ri in range(1, rows_c):
        u_c = ri / float(rows_c - 1)
        if u_c <= 0.38:
            # Conform cleanly around lower/mid skull
            t_l = u_c / 0.38
            for j, (an, d_v) in enumerate(zip(angs_c, ds_c)):
                p_mid = c_sph + d_v * (r_eq_c[j] * 0.96) + up * (r_top_sk * 0.52)
                Q_cap[ri, j] = (1.0 - t_l) * rim_c[j] + t_l * p_mid
        else:
            # Rise and curl forward into an authentic Phrygian-Gaulish nodding peak
            s_p = (u_c - 0.38) / 0.62
            c_spine = (
                p_crown_base
                + up * (0.172 * sc * (math.sin(0.5 * math.pi * min(1.0, s_p * 1.08)) ** 0.84))
                - bk * (0.106 * sc * (s_p ** 1.75))
            )
            taper = max(0.20, (1.0 - 0.78 * (s_p ** 1.12)))
            pitch = 0.74 * (s_p ** 1.40)  # Tilt cross-section forward as peak nods
            u_bk_t = bk * math.cos(pitch) + up * math.sin(pitch)
            for j, an in enumerate(angs_c):
                flute = 1.0 + 0.032 * math.cos(an * 6.0) * (1.0 - s_p * 0.6)
                rx_p = r_eq_c[j] * 0.92 * taper * flute
                ry_p = r_eq_c[j] * 0.98 * taper * flute
                pt_raw = c_spine + u_bk_t * (math.cos(an) * ry_p) + left * (math.sin(an) * rx_p)
                if s_p < 0.28:
                    w_bl = s_p / 0.28
                    p_mid = c_sph + ds_c[j] * (r_eq_c[j] * 0.96) + up * (r_top_sk * 0.52)
                    pt_raw = (1.0 - w_bl) * p_mid + w_bl * pt_raw
                Q_cap[ri, j] = pt_raw

    cap_pt = _tag_pbr(
        Part(gid_h + "_phrygian_cone", Q_cap, True, ["body"] * rows_c, p_cap_gaul, rigid_joint="Head"),
        pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.34,
    )
    cap_pt.no_conform = True
    head_parts: List[Any] = [cap_pt]

    # Raised 3D Woad-Blue & Gold-Piped Sagittal Front Stripe running up the front of the Phrygian cap
    mid_j = n_c // 2  # an == pi (-bk front center)
    fb_cols = [mid_j - 1, mid_j, mid_j + 1]
    Q_fband = np.zeros((rows_c - 4, 3, 3), dtype=np.float64)
    for idx_fb, ri_fb in enumerate(range(3, rows_c - 1)):
        ctr_fb = Q_cap[ri_fb].mean(axis=0)
        for cj_fb, col_c in enumerate(fb_cols):
            dv_fb = Q_cap[ri_fb, col_c] - ctr_fb
            dn_fb = max(float(np.linalg.norm(dv_fb)), 1e-6)
            lift_fb = 0.0040 * sc if cj_fb == 1 else 0.0020 * sc
            Q_fband[idx_fb, cj_fb] = ctr_fb + dv_fb * ((dn_fb + lift_fb) / dn_fb)
    p_front_stripe = P("tlv_sarina_woad_br", 0.04, [], panels=[
        PN(0.00, 0.20, "solid", "tlv_rix_gold", "tlv_rix_gold"),
        PN(0.20, 0.80, "solid", "tlv_sarina_woad_br", "tlv_sarina_woad_br"),
        PN(0.80, 1.00, "solid", "tlv_rix_gold", "tlv_rix_gold"),
    ], fabric="cloth.weave.twill")
    fband_pt = pf.solidify_plate_grid(gid_h + "_front_woad_stripe", Q_fband, p_front_stripe, ref_origin=c_sph, thick=0.0028 * sc, rim_lip=0.0010 * sc, rigid_joint="Head")
    fband_pt.no_conform = True
    head_parts.append(fband_pt)

    # Forward-curling crimson collar & hammered gold bulb finial at the Phrygian apex
    p_apex_ctr = Q_cap[-1].mean(axis=0)
    d_apex = (-bk * 0.94 - up * 0.20)
    d_apex /= np.linalg.norm(d_apex)
    apex_col = rosette(gid_h + "_apex_crimson", p_apex_ctr - d_apex * (0.004 * sc), d_apex, left, 0.032 * sc, p_crimson, n=14, thick=0.017 * sc, rigid_joint="Head")
    apex_gold = rosette(gid_h + "_apex_gold_finial", p_apex_ctr + d_apex * (0.009 * sc), d_apex, left, 0.027 * sc, p_gold, n=16, thick=0.024 * sc, rigid_joint="Head")
    apex_col.no_conform = apex_gold.no_conform = True
    head_parts.extend([apex_col, apex_gold])

    # 1B. Plush White Highland Wolf/Hare Fur Brow-Roll + Crimson Upper Piping
    fur_roll = crown_band(gid_h + "_fur_brow", p_white_fur, f0=0.635, f1=0.775, ease=0.0235, flare=0.005, rows=7, n=44)
    R_fr = fur_roll.P.shape[0]
    for ri in range(R_fr):
        u_fr = ri / float(max(R_fr - 1, 1))
        bolster = 0.0085 * math.sin(math.pi * u_fr)
        ctr_fr = fur_roll.P[ri].mean(axis=0)
        dv_fr = fur_roll.P[ri] - ctr_fr
        dn_fr = np.maximum(np.linalg.norm(dv_fr, axis=1, keepdims=True), 1e-6)
        fur_roll.P[ri] = ctr_fr + dv_fr * ((dn_fr + bolster) / dn_fr)
    fur_roll.no_conform = True
    _tag_pbr(fur_roll, fur="plush")
    crimson_pipe = crown_band(gid_h + "_crimson_pipe", p_crimson, f0=0.765, f1=0.815, ease=0.0225, flare=0.002, rows=4, n=44)
    crimson_pipe.no_conform = True
    head_parts.extend([fur_roll, crimson_pipe])

    # 1C. Pair of Sculpted 5-Feather 3D Repoussé Gold Gaulish Raven/Eagle Wings at Temples
    for s_tag, sgn in (("L", 1.0), ("R", -1.0)):
        p_w_root = a + (b - a) * 0.74 + left * (sgn * 0.096 * sc) - bk * (0.022 * sc)
        # Sculpted gold wing-covert socket boss
        sock = rosette(f"{gid_h}_wing_sock_{s_tag}", p_w_root, left * sgn - bk * 0.25, up, 0.022 * sc, p_gold_spiral, n=12, thick=0.011 * sc, rigid_joint="Head")
        sock.no_conform = True
        head_parts.append(sock)

        # 5 overlapping 3D faceted golden primary-feather blades fanning upward & outward (authentic La Tène winged helm!)
        feather_specs = [
            (0.088, 0.092, 0.016, 0.015, 0.000),  # Top longest primary pinion
            (0.082, 0.072, 0.024, 0.014, 0.007),
            (0.074, 0.052, 0.030, 0.013, 0.014),
            (0.064, 0.034, 0.034, 0.012, 0.020),
            (0.052, 0.018, 0.036, 0.011, 0.026),  # Lowest covert pinion
        ]
        for kf, (lat_m, up_m, bk_m, w_f, z_drop) in enumerate(feather_specs):
            p_f0 = p_w_root - up * (z_drop * sc) + bk * (0.004 * kf * sc)
            f_dir = left * (sgn * lat_m * sc) + up * (up_m * sc) + bk * (bk_m * sc)
            f_len = float(np.linalg.norm(f_dir))
            u_fd = f_dir / max(f_len, 1e-9)
            u_fn = np.cross(u_fd, up) * sgn
            if np.linalg.norm(u_fn) < 1e-6:
                u_fn = -bk
            u_fn /= np.linalg.norm(u_fn)
            u_fw = np.cross(u_fn, u_fd)
            u_fw /= np.linalg.norm(u_fw)

            R_fb = 6
            Q_fb = np.zeros((R_fb, 4, 3), dtype=np.float64)
            for r_f in range(R_fb):
                uf = r_f / float(R_fb - 1)
                tap_f = max(0.06, (1.0 - uf ** 1.25))
                arch_c = p_f0 + u_fd * (f_len * uf) - bk * (0.006 * sc * math.sin(math.pi * uf))
                hw_f = w_f * sc * (0.65 + 0.35 * math.sin(math.pi * min(1.0, uf * 1.2))) * (1.0 - 0.65 * (uf ** 2))
                th_f = 0.0045 * sc * tap_f
                Q_fb[r_f, 0] = arch_c + u_fw * hw_f
                Q_fb[r_f, 1] = arch_c + u_fn * th_f
                Q_fb[r_f, 2] = arch_c - u_fw * hw_f
                Q_fb[r_f, 3] = arch_c - u_fn * th_f
            fb_pt = Part(f"{gid_h}_wing_feather_{s_tag}_{kf}", Q_fb, True, ["body"] * R_fb, p_gold, rigid_joint="Head")
            fb_pt.no_conform = True
            head_parts.append(fb_pt)

    # 1D. Central 3D Embossed Gold Diamond Brow-Plaque + Upper Arched Triskele Crest-Boss
    idx_fr_front = int(np.argmin(fur_roll.P[R_fr // 2, :, 1]))
    p_brow_front = np.array([0.0, float(fur_roll.P[R_fr // 2, idx_fr_front, 1]) - 0.004 * sc, float(fur_roll.P[R_fr // 2, idx_fr_front, 2])], dtype=np.float64)
    brow_diam = _tag_pbr(
        _sculpted_diamond_plaque(gid_h + "_brow_diamond", p_brow_front, -bk, up, 0.028 * sc, 0.038 * sc, p_gold_spiral, thick=0.009 * sc, rigid_joint="Head", role=None),
        pattern="talovolci/right-spiral-triskele", pat_albedo_mix=0.32,
    )
    brow_gem = rosette(gid_h + "_brow_gem", p_brow_front - bk * (0.009 * sc), -bk, left, 0.011 * sc, p_gold, n=12, thick=0.006 * sc, rigid_joint="Head")
    p_upper_boss = p_brow_front + up * (0.033 * sc) + bk * (0.005 * sc)
    brow_upper = _tag_pbr(
        rosette(gid_h + "_brow_triskele_boss", p_upper_boss, -bk + up * 0.15, left, 0.021 * sc, p_gold_spiral, n=16, thick=0.009 * sc, rigid_joint="Head"),
        pattern="talovolci/right-spiral-triskele", pat_albedo_mix=0.38,
    )
    brow_gem.no_conform = brow_upper.no_conform = True
    head_parts.extend([brow_diam, brow_gem, brow_upper])

    # 1E. Row of 9 Dangling Golden Coin/Disc Brow-Pendilia (strictly above eye sightline -> covers_face=False!)
    z_eye_safe = float((a + (b - a) * (float(f_eyes) + 0.052))[2])
    coin_angs = np.linspace(math.pi - 0.24 * math.pi, math.pi + 0.24 * math.pi, 9)
    for kc, an_c in enumerate(coin_angs):
        j_near = int(round((an_c / (2.0 * math.pi)) * n_c)) % n_c
        p_rim_bot = fur_roll.P[-1, j_near].copy()
        alt_drop = 0.0025 * sc * (kc % 2)
        p_coin = p_rim_bot - up * (0.0085 * sc + alt_drop) - bk * (0.003 * sc)
        p_coin[2] = max(float(p_coin[2]), z_eye_safe)
        d_out_c = bk * math.cos(an_c) + left * math.sin(an_c)
        d_side_c = np.cross(up, d_out_c)
        d_side_c /= max(float(np.linalg.norm(d_side_c)), 1e-9)
        coin_pt = rosette(f"{gid_h}_brow_coin_{kc}", p_coin, d_out_c, d_side_c, 0.0074 * sc, p_gold, n=12, thick=0.0032 * sc, rigid_joint="Head")
        coin_pt.no_conform = True
        head_parts.append(coin_pt)

    # 1F. Woad-Blue & Gaulish-Tartan Framed Shoulder-Veil / Cheek-Lappets (draping beside face & neck to shoulders!)
    p_veil_gaul = P("tlv_woad_indigo", 0.06, [
        B("bottom", 0.0, 0.048, "tlv_ogham", "tlv_rix_gold", "tlv_sarina_woad_br"),
    ], panels=[
        PN(0.00, 0.14, "solid", "tlv_sarina_woad_br", "tlv_sarina_woad_br"),
        PN(0.14, 0.86, "tlv_tartan", "tlv_weld_yellow", "tlv_woad_indigo"),
        PN(0.86, 1.00, "solid", "tlv_sarina_woad_br", "tlv_sarina_woad_br"),
    ], fabric="cloth.wool.fulled")
    R_v, C_v = 13, 31
    v_angs = np.linspace(-0.48 * math.pi, 0.48 * math.pi, C_v)  # 0 = +bk rear, +/-0.48*pi = cheeks/jaw frame
    z_veil_top = float((a + (b - a) * 0.65)[2])
    z_veil_bot = TOP - 0.032
    Q_veil = np.zeros((R_v, C_v, 3), dtype=np.float64)
    for ri in range(R_v):
        v_t = ri / float(R_v - 1)
        zv = z_veil_top + (z_veil_bot - z_veil_top) * v_t
        c_ax = np.array([0.0, float(a[1]), zv], dtype=np.float64)
        flare_v = 0.048 * sc * (v_t ** 1.18)
        for cj, an_v in enumerate(v_angs):
            d_rv = bk * math.cos(an_v) + left * math.sin(an_v)
            d_rv /= max(float(np.linalg.norm(d_rv)), 1e-9)
            t_in = first_hit(c_ax + d_rv * 0.30, -d_rv, maxd=0.30, bvh=core.BVH)
            r_sk = (0.30 - float(t_in)) if (t_in is not None and 0.042 < (0.30 - float(t_in)) < 0.180) else (0.092 * sc)
            # Cheek-frame lappet drape forward beside jaw & flaring onto clavicles
            edge_w = max(0.0, (abs(an_v) - 0.34 * math.pi) / (0.14 * math.pi))
            fwd_frame = -bk * (0.030 * sc * edge_w * (0.30 + 0.70 * v_t))
            Q_veil[ri, cj] = c_ax + d_rv * (r_sk + 0.022 * sc + flare_v) + fwd_frame

    veil_pt = _tag_pbr(
        pf.solidify_plate_grid(gid_h + "_tartan_veil", Q_veil, p_veil_gaul, ref_origin=a + (b - a) * 0.45, thick=0.0036 * sc, rim_lip=0.0014 * sc, rigid_joint="Head"),
        pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.44,
    )
    veil_pt.no_conform = True
    head_parts.append(veil_pt)

    # Raised 3D Woad-Blue & Gold-Piped Cheek-Lappet Trim Strips + Bottom Corner Gold Studs
    p_lappet_blue = P("tlv_sarina_woad_br", 0.04, [
        B("bottom", 0.0, 0.038, "solid", "tlv_rix_gold"),
    ], panels=[
        PN(0.00, 0.18, "solid", "tlv_rix_gold", "tlv_rix_gold"),
        PN(0.18, 0.82, "solid", "tlv_sarina_woad_br", "tlv_sarina_woad_br"),
        PN(0.82, 1.00, "solid", "tlv_rix_gold", "tlv_rix_gold"),
    ], fabric="cloth.weave.twill")
    for s_tag, cols_idx, sgn in (("R", [0, 1, 2, 3], -1.0), ("L", [C_v - 4, C_v - 3, C_v - 2, C_v - 1], 1.0)):
        Q_lap = Q_veil[:, cols_idx, :].copy()
        Q_lap += (left * (sgn * 0.0038 * sc) - bk * (0.0035 * sc))
        lap_pt = pf.solidify_plate_grid(f"{gid_h}_lappet_border_{s_tag}", Q_lap, p_lappet_blue, ref_origin=a + (b - a) * 0.45, thick=0.0034 * sc, rim_lip=0.0012 * sc, rigid_joint="Head")
        lap_pt.no_conform = True
        head_parts.append(lap_pt)
        stud_p = Q_lap[-1, 1 if sgn < 0 else 2] - bk * (0.003 * sc)
        stud = rosette(f"{gid_h}_lappet_stud_{s_tag}", stud_p, left * sgn - bk * 0.6, up, 0.0075 * sc, p_gold, n=10, thick=0.004 * sc, rigid_joint="Head")
        stud.no_conform = True
        head_parts.append(stud)

    out_items.append(_tlv_compile(
        gid_h,
        "Sarina's Winged Gaulish Chieftess Helm-Cap & Coin-Brow",
        "head",
        head_parts,
        covers_hair=True,
        covers_face=False,
    ))

    # =======================================================================================================
    # 2. TORSO: `tlv_{sex}_sarina_gaulish_coat` — Gaulish-Tartan Coat, Lunula Torc-Gorget & Left-Hip Panoply
    # =======================================================================================================
    gid_t = f"tlv_{sex}_sarina_gaulish_coat"
    z_top_safe = TOP - 0.014  # Strictly below jaw/neck boundary (0 Head bone weight!)

    p_coat_upper = P("tlv_sarina_dun", 0.06, [
        B("bottom", 0.0, 0.028, "tlv_ogham", "tlv_sarina_woad_br", "tlv_sarina_linen"),
    ], panels=[
        PN(0.00, 0.37, "tlv_tartan", "tlv_weld_yellow", "tlv_woad_blue"),
        PN(0.37, 0.63, "tlv_tartan", "tlv_sarina_dun", "tlv_weld_deep"),
        PN(0.63, 1.00, "tlv_tartan", "tlv_weld_yellow", "tlv_woad_blue"),
    ], fabric="cloth.wool.fulled")

    p_coat_sleeve = P("tlv_sarina_dun", 0.06, [
        B("bottom", 0.00, 0.055, "stripes_h", "tlv_sarina_crimson", "tlv_sarina_woad_br"),
        B("bottom", 0.42, 0.052, "tlv_ogham", "tlv_sarina_crimson", "tlv_sarina_woad_br"),
    ], panels=[
        PN(0.10, 0.90, "tlv_tartan", "tlv_sarina_dun", "tlv_woad_blue"),
    ], fabric="cloth.wool.fulled")

    # 2A. Single-wall upper coat trunk (`z <= TOP - 0.014`) + Riding sleeves + Armscye pre-expansion
    trunk = _tag_pbr(
        torso_tube(gid_t + "_trunk", z_top_safe, WAIST - 0.032, 0.021, p_coat_upper, ease_bottom=0.019, n=52, rows=18, hull_from=CHEST + 0.02),
        pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.40,
    )
    slvs: List[Part] = []
    for side_s in (L, R):
        a_j, e_j, h_j = J(side_s + "Arm"), J(side_s + "ForeArm"), J(side_s + "Hand")
        sp = limb_tube(
            f"{gid_t}_slv_{side_s[0]}", None, None, 0.0185, p_coat_sleeve, n=28, rows=15,
            ease_end=0.0082, start_back=0.055, path=[a_j, e_j, e_j + (h_j - e_j) * 0.68],
            bvh=core.BVH_A, rmax=0.140, role="sleeve", side=side_s[0],
        )
        # Gentle fuller riding-sleeve cut through bicep/elbow, tapering cleanly into archer wrist wraps
        R_sl = sp.P.shape[0]
        for ri in range(2, R_sl - 2):
            u_sl = ri / float(R_sl - 1)
            swell = 0.0085 * math.sin(math.pi * u_sl)
            ctr_sl = sp.P[ri].mean(axis=0)
            dv_sl = sp.P[ri] - ctr_sl
            dn_sl = np.maximum(np.linalg.norm(dv_sl, axis=1, keepdims=True), 1e-6)
            sp.P[ri] = ctr_sl + dv_sl * ((dn_sl + swell) / dn_sl)
        _tag_pbr(sp, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.35)
        slvs.append(sp)

    _pre_expand_trunk_for_sleeves(trunk, slvs)

    # Outer-sleeve Woad-Check Clavi + Thick 3D Solidified Plush White Highland Fur Diagonal Elbow/Forearm Trim
    slv_trims: List[Part] = []
    for sp in slvs:
        s_ch = getattr(sp, "side", "L")
        R_sl, C_sl = sp.P.shape[:2]
        top_cols = []
        for ri in range(1, min(10, R_sl)):
            ctr_r = sp.P[ri].mean(axis=0)
            rel_r = sp.P[ri] - ctr_r
            score = rel_r[:, 2] - 0.45 * rel_r[:, 1]
            c_best = int(np.argmax(score))
            if not top_cols:
                c_anchor = c_best
            top_cols.append(c_anchor)
        c_anc = top_cols[0]
        cl_cols = [(c_anc + dc) % C_sl for dc in (-2, -1, 0, 1, 2)]
        Q_aclav = np.zeros((9, 5, 3), dtype=np.float64)
        for idx_r, ri in enumerate(range(1, 10)):
            ctr_r = sp.P[ri].mean(axis=0)
            for idx_c, cc in enumerate(cl_cols):
                dv = sp.P[ri, cc] - ctr_r
                dn = max(float(np.linalg.norm(dv)), 1e-6)
                lift = 0.0046 if idx_c in (1, 2, 3) else 0.0020
                Q_aclav[idx_r, idx_c] = ctr_r + dv * ((dn + lift) / dn)
        aclav_pt = Part(f"{gid_t}_sleeve_clavus_{s_ch}", Q_aclav, False, ["body"] * 9, p_woad_clavus, role="sleeve", side=s_ch)
        aclav_pt.is_arm = True
        aclav_pt.no_conform = True
        slv_trims.append(aclav_pt)

        # Thick 3D solidified plush white wolf-fur diagonal welt sweeping across outer/under elbow & forearm (rows 6..14)
        fur_rows_idx = list(range(6, R_sl))
        Q_afur = np.zeros((len(fur_rows_idx), 9, 3), dtype=np.float64)
        for idx_r, ri in enumerate(fur_rows_idx):
            u_f = idx_r / float(max(len(fur_rows_idx) - 1, 1))
            ctr_r = sp.P[ri].mean(axis=0)
            rel_r = sp.P[ri] - ctr_r
            # Sweep visibly across outer-front/under curve of elbow & forearm (-Y/+Z -> -Z/+Y)
            target_dir = np.array([0.0, -0.35 + 0.85 * u_f, 0.65 - 1.35 * u_f], dtype=np.float64)
            c_fur_mid = int(np.argmax(rel_r @ target_dir))
            f_cols = [(c_fur_mid + dc) % C_sl for dc in range(-4, 5)]
            for idx_c, cc in enumerate(f_cols):
                dv = sp.P[ri, cc] - ctr_r
                dn = max(float(np.linalg.norm(dv)), 1e-6)
                prof_c = math.sin(math.pi * (idx_c / 8.0))
                loft = 0.0040 + 0.0135 * prof_c * math.sin(math.pi * (0.10 + 0.82 * u_f))
                Q_afur[idx_r, idx_c] = ctr_r + dv * ((dn + loft) / dn)
        afur_pt = _tag_pbr(
            pf.solidify_plate_grid(f"{gid_t}_sleeve_fur_{s_ch}", Q_afur, p_white_fur, ref_origin=sp.P.mean(axis=(0, 1)), thick=0.0085, rim_lip=0.0030),
            fur="plush",
        )
        afur_pt.role = "sleeve"
        afur_pt.side = s_ch
        afur_pt.is_arm = True
        afur_pt.no_conform = True
        slv_trims.append(afur_pt)

    # Twin Front-Chest Vertical Woad-and-Linen Checked Clavi Ribbons
    chest_clavi: List[Part] = []
    trunk_surf = _dense_surface_pts([trunk])
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        x_cl = sgn * 0.056
        zs_cl = np.linspace(TOP - 0.095, WAIST + 0.025, 9)
        Q_ccl = np.zeros((len(zs_cl), 5, 3), dtype=np.float64)
        hw_cl = 0.012
        for ri, zc in enumerate(zs_cl):
            yf = -0.135
            if trunk_surf is not None:
                mc = (np.abs(trunk_surf[:, 0] - x_cl) <= 0.022) & (np.abs(trunk_surf[:, 2] - zc) <= 0.024) & (trunk_surf[:, 1] < -0.02)
                if mc.any():
                    yf = float(np.percentile(trunk_surf[mc, 1], 6))
            for cj, u_w in enumerate((-1.0, -0.5, 0.0, 0.5, 1.0)):
                arch = 0.0040 if cj in (1, 2, 3) else 0.0015
                Q_ccl[ri, cj] = [x_cl + u_w * hw_cl, yf - arch, zc]
        ccl_pt = Part(f"{gid_t}_chest_clavus_{tag}", Q_ccl, False, ["body"] * len(zs_cl), p_woad_clavus, role="band")
        ccl_pt.no_conform = True
        chest_clavi.append(ccl_pt)

    # 2B. Snug Woad-Blue Pleated Throat Scarf + Crimson-Bordered Woad V-Yoke + Wide Crescentic Gold Lunula & Throat Torc
    R_ns, C_ns = 6, 40
    ns_angs = np.linspace(0.0, 2.0 * math.pi, C_ns, endpoint=False)
    Q_ns = np.zeros((R_ns, C_ns, 3), dtype=np.float64)
    c_nk_top = spine_at(TOP - 0.012)
    for ri in range(R_ns):
        u_ns = ri / float(R_ns - 1)
        z_ns = (TOP - 0.012) - 0.032 * u_ns
        pleat_r = 0.0020 * math.sin(ri * 2.6)
        for cj, an_ns in enumerate(ns_angs):
            d_ns = np.array([math.sin(an_ns), math.cos(an_ns), 0.0])
            h_ns = first_hit(c_nk_top, d_ns, bvh=core.BVH_T)
            r_base_ns = min(max(float(h_ns) if h_ns is not None else 0.056, 0.052), 0.068)
            r_ns = r_base_ns + 0.010 + 0.010 * u_ns + pleat_r
            Q_ns[ri, cj] = [c_nk_top[0] + d_ns[0] * r_ns, c_nk_top[1] + d_ns[1] * r_ns, z_ns]
    neck_scarf = Part(gid_t + "_neck_scarf", Q_ns, True, ["body"] * R_ns, p_woad_pleat, role="band")
    neck_scarf.no_conform = True

    p_vyoke = P("tlv_sarina_woad_br", 0.05, [
        B("bottom", 0.00, 0.032, "solid", "tlv_sarina_crimson"),
        B("top", 0.00, 0.016, "solid", "tlv_woad_indigo"),
    ], fabric="cloth.wool.fulled")
    v_yoke = _proud_shawl(gid_t + "_v_yoke", 0.102, p_vyoke, [trunk, *chest_clavi], drop=0.086, clearance=0.0095)
    R_vy, C_vy = v_yoke.P.shape[:2]
    vy_angs = np.linspace(0.0, 2.0 * math.pi, C_vy, endpoint=False)
    for ri in range(R_vy):
        u_vy = ri / float(max(R_vy - 1, 1))
        for cj, an_vy in enumerate(vy_angs):
            front_v = max(0.0, -math.cos(an_vy)) ** 1.6
            v_yoke.P[ri, cj, 2] -= 0.042 * front_v * (u_vy ** 0.9)
    v_yoke.P[..., 2] = np.minimum(v_yoke.P[..., 2], TOP - 0.013)
    v_yoke.no_conform = True

    # Wide Crescentic Repoussé Gold Gaulish Lunula Gorget Plate across Upper Chest
    yoke_surf = _dense_surface_pts([trunk, v_yoke])
    R_lu, C_lu = 8, 25
    lu_angs = np.linspace(0.68 * math.pi, 1.32 * math.pi, C_lu)  # Wide front chest crescent around an=pi
    Q_lun = np.zeros((R_lu, C_lu, 3), dtype=np.float64)
    for cj, an_l in enumerate(lu_angs):
        u_arc = abs(an_l - math.pi) / (0.32 * math.pi)
        cres_w = 0.070 * max(0.24, math.cos(0.42 * math.pi * u_arc) ** 0.80)
        z_top_l = (TOP - 0.030) - 0.016 * (1.0 - u_arc ** 1.4)
        z_bot_l = z_top_l - cres_w
        dx_l, dy_l = math.sin(an_l), math.cos(an_l)
        for ri in range(R_lu):
            v_l = ri / float(R_lu - 1)
            zl = min(TOP - 0.016, z_top_l + (z_bot_l - z_top_l) * v_l)
            c2_l = spine_at(zl)[:2]
            r_host = 0.112
            if yoke_surf is not None:
                zm_l = np.abs(yoke_surf[:, 2] - zl) <= 0.020
                if zm_l.any():
                    tv_l = yoke_surf[zm_l]
                    tv_d = tv_l[:, :2] - c2_l[None, :]
                    tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                    sec_l = (tv_d[:, 0] * dx_l + tv_d[:, 1] * dy_l) / np.maximum(tv_r, 1e-6) >= math.cos(0.26)
                    if sec_l.any():
                        r_host = float(tv_r[sec_l].max())
            camber_l = 0.0040 * math.sin(math.pi * v_l)
            rl = r_host + 0.0085 + camber_l
            Q_lun[ri, cj] = [c2_l[0] + dx_l * rl, c2_l[1] + dy_l * rl, zl]

    gold_lunula = _tag_pbr(
        pf.solidify_plate_grid(gid_t + "_gold_lunula", Q_lun, p_gold_spiral, ref_origin=spine_at(CHEST + 0.04), thick=0.0048, rim_lip=0.0020),
        pattern="talovolci/right-spiral-triskele", pat_albedo_mix=0.28, relief="cuneiform_scale",
    )
    gold_lunula.role = "band"
    gold_lunula.no_conform = True

    # Sculpted Snug Throat-Base Gaulish Buffer-Terminal Gold Torc (`r ~ 0.084..0.094 m`, never a wide shoulder hoop!)
    torc_pts = []
    for ang_t in np.linspace(-0.84 * math.pi, 0.84 * math.pi, 24):
        dx_t, dy_t = math.sin(ang_t), math.cos(ang_t)
        fw_t = max(0.0, -dy_t)
        pz_t = (TOP - 0.015) - 0.018 * (fw_t ** 1.2)
        h_nt = first_hit(c_nk_top, np.array([dx_t, dy_t, 0.0]), bvh=core.BVH_T)
        r_nt = min(max(float(h_nt) if h_nt is not None else 0.058, 0.054), 0.070) + 0.022 + 0.006 * fw_t + 0.0014 * math.sin(ang_t * 9.0)
        # Ensure front terminals clear v_yoke surface cleanly without flaring out to lateral deltoids
        if yoke_surf is not None and fw_t > 0.25:
            zm_t = np.abs(yoke_surf[:, 2] - pz_t) <= 0.016
            if zm_t.any():
                tv_t = yoke_surf[zm_t]
                tv_dt = tv_t[:, :2] - c_nk_top[:2][None, :]
                tv_rt = np.hypot(tv_dt[:, 0], tv_dt[:, 1])
                sec_t = (tv_dt[:, 0] * dx_t + tv_dt[:, 1] * dy_t) / np.maximum(tv_rt, 1e-6) >= math.cos(0.24)
                if sec_t.any():
                    r_nt = max(r_nt, min(float(tv_rt[sec_t].max()) + 0.009, 0.118))
        torc_pts.append(np.array([c_nk_top[0] + dx_t * r_nt, c_nk_top[1] + dy_t * r_nt, pz_t], dtype=np.float64))
    t_ring = tube(gid_t + "_torc_ring", torc_pts, 0.0088, p_gold, n=10)
    t_ring.role = "band"
    t_ring.no_conform = True
    gold_torc: List[Part] = [t_ring]
    for tag_tb, p_e, p_pr in (("L", torc_pts[0], torc_pts[1]), ("R", torc_pts[-1], torc_pts[-2])):
        d_ax_t = p_e - p_pr
        d_ax_t /= max(float(np.linalg.norm(d_ax_t)), 1e-9)
        s_vt = np.array([0.0, 0.0, 1.0]) - d_ax_t * d_ax_t[2]
        s_vt /= max(float(np.linalg.norm(s_vt)), 1e-9)
        buf_t = rosette(f"{gid_t}_torc_buf_{tag_tb}", p_e + d_ax_t * 0.004, d_ax_t, s_vt, 0.014, p_gold, n=12, thick=0.011)
        buf_t.role = "band"
        buf_t.no_conform = True
        gold_torc.append(buf_t)

    # 2C. Sleek Tailored Gaulish-Tartan & Fulled-Dun Riding Coat Skirt + Narrow Pleated Linen Slit (`z ~ 0.22 m`)
    z_sk_top = WAIST - 0.018
    z_sk_hem = ANKLE + 0.145
    R_sk = 16
    sk_ref = torso_tube(
        gid_t + "_sk_ref", z_sk_top, z_sk_hem, 0.016, p_coat_upper,
        ease_bottom=0.018, hang_from=WAIST, flare=0.010, n=64, rows=R_sk, scale=(0.94, 0.92),
    )
    ref_P = sk_ref.P
    # Keep lateral hip width tailored (`<= 0.168 m` half-width) so skirt drapes sleekly like a warrior riding coat!
    for ri_r in range(R_sk):
        zr_m = float(ref_P[ri_r, :, 2].mean())
        c2_r = spine_at(min(zr_m, TOP))[:2]
        dx_r = ref_P[ri_r, :, 0] - c2_r[0]
        ref_P[ri_r, :, 0] = c2_r[0] + np.clip(dx_r, -0.168, 0.168)
    z_ref_rows = ref_P[:, :, 2].mean(axis=1)

    def _eval_sk_pt(zq: float, ang_q: float, extra_r: float = 0.0) -> np.ndarray:
        tz = float(np.clip((z_ref_rows[0] - zq) / max(z_ref_rows[0] - z_ref_rows[-1], 1e-6), 0.0, 1.0)) * (R_sk - 1)
        r0 = min(int(math.floor(tz)), R_sk - 1)
        r1 = min(r0 + 1, R_sk - 1)
        wz = tz - r0
        ua = ((ang_q % (2.0 * math.pi)) / (2.0 * math.pi)) * 64.0
        c0 = int(math.floor(ua)) % 64
        c1 = (c0 + 1) % 64
        wa = ua - math.floor(ua)
        p_int = (1.0 - wz) * ((1.0 - wa) * ref_P[r0, c0] + wa * ref_P[r0, c1]) + wz * ((1.0 - wa) * ref_P[r1, c0] + wa * ref_P[r1, c1])
        c2_q = spine_at(min(zq, TOP))[:2]
        dv = p_int[:2] - c2_q
        dn = max(float(np.hypot(dv[0], dv[1])), 1e-6)
        return np.array([c2_q[0] + dv[0] * ((dn + extra_r) / dn), c2_q[1] + dv[1] * ((dn + extra_r) / dn), zq], dtype=np.float64)

    # Narrow center-front pleated cream-linen under-tunica gore (`an = 0.962*pi .. 1.038*pi`)
    C_gore = 9
    gore_angs = np.linspace(0.962 * math.pi, 1.038 * math.pi, C_gore)
    Q_gore = np.zeros((R_sk, C_gore, 3), dtype=np.float64)
    for ri in range(R_sk):
        vr = ri / float(R_sk - 1)
        zq = z_sk_top + ((z_sk_hem + 0.010) - z_sk_top) * vr
        for cj, an_g in enumerate(gore_angs):
            pleat_g = 0.0028 * math.cos(cj * 2.5) * (0.25 + 0.75 * vr)
            Q_gore[ri, cj] = _eval_sk_pt(zq, an_g, extra_r=0.001 + pleat_g)
    linen_gore = _tag_pbr(
        Part(gid_t + "_linen_slit_gore", Q_gore, False, ["body"] * R_sk, p_linen_pleat, role="drape"),
        relief="pleated_hakama",
    )
    linen_gore.cloth = {"start": 2, "stiff": 0.90, "layer": 1}
    linen_gore.no_conform = True

    # Outer Gaulish-Tartan & Dun Riding Coat Skirt w/ crisp Woad-Check Clavi & Layered Crimson/Woad Hem
    p_coat_skirt = P("tlv_sarina_dun", 0.06, [
        B("bottom", 0.000, 0.032, "solid", "tlv_sarina_crimson"),
        B("bottom", 0.032, 0.056, "tlv_ogham", "tlv_sarina_woad_br", "tlv_sarina_linen"),
    ], panels=[
        PN(0.000, 0.028, "stripes_h", "tlv_sarina_linen", "tlv_sarina_woad_br"),
        PN(0.028, 0.115, "tlv_tartan", "tlv_sarina_dun", "tlv_weld_deep"),
        PN(0.115, 0.155, "stripes_h", "tlv_sarina_linen", "tlv_sarina_woad_br"),
        PN(0.155, 0.845, "tlv_tartan", "tlv_weld_yellow", "tlv_woad_blue"),
        PN(0.845, 0.885, "stripes_h", "tlv_sarina_linen", "tlv_sarina_woad_br"),
        PN(0.885, 0.972, "tlv_tartan", "tlv_sarina_dun", "tlv_weld_deep"),
        PN(0.972, 1.000, "stripes_h", "tlv_sarina_linen", "tlv_sarina_woad_br"),
    ], fabric="cloth.wool.fulled")

    C_sk = 54
    Q_sk = np.zeros((R_sk, C_sk, 3), dtype=np.float64)
    for ri in range(R_sk):
        vr = ri / float(R_sk - 1)
        zq = z_sk_top + (z_sk_hem - z_sk_top) * vr
        slit_half = 0.006 * math.pi + 0.022 * math.pi * (max(0.0, (vr - 0.22) / 0.78) ** 1.15)
        span_sk = 2.0 * math.pi - 2.0 * slit_half
        for cj in range(C_sk):
            u_c = cj / float(C_sk - 1)
            an_s = (math.pi + slit_half) + u_c * span_sk
            pleat_s = 0.0024 * math.cos(u_c * 12.0 * math.pi) * (vr ** 0.85)
            Q_sk[ri, cj] = _eval_sk_pt(zq, an_s, extra_r=0.004 + 0.005 * (vr ** 1.15) + pleat_s)
    coat_skirt = _tag_pbr(
        Part(gid_t + "_riding_coat_skirt", Q_sk, False, ["body"] * R_sk, p_coat_skirt, role="drape"),
        pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.22,
    )
    coat_skirt.cloth = {"start": 2, "stiff": 0.90, "layer": 1}
    coat_skirt.no_conform = True

    # 2D. Cross-Chest Oiled Oxhide Baldric (Right Shoulder X<0 -> Left Hip X>0) + Embossed La Tène Belt & Giant Gold Diamond Buckle
    baldric = band(gid_t + "_baldric", WAIST - 0.022, SHOULDER + 0.010, 0.040, 0.032, p_oxhide_strap, high=-math.pi * 0.48, rows=6, n=64)
    b_hosts = [trunk, v_yoke, gold_lunula, *chest_clavi]
    b_surf = _dense_surface_pts(b_hosts)
    if b_surf is not None and len(b_surf) >= 16:
        b_surf = b_surf[np.abs(b_surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.035]
        b_tree = cKDTree(b_surf)
        R_bd, C_bd = baldric.P.shape[:2]
        for ri in range(R_bd):
            clr_bd = 0.0105 + 0.0020 * math.sin(math.pi * ri / max(R_bd - 1, 1))
            for cj in range(C_bd):
                px, py, pz = float(baldric.P[ri, cj, 0]), float(baldric.P[ri, cj, 1]), min(float(baldric.P[ri, cj, 2]), TOP - 0.022)
                baldric.P[ri, cj, 2] = pz
                c2_b = spine_at(pz)[:2]
                c_ref = np.array([c2_b[0], c2_b[1], min(pz, SHOULDER - 0.020)], dtype=np.float64)
                v_out = baldric.P[ri, cj] - c_ref
                L_out = float(np.linalg.norm(v_out))
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = b_tree.query(baldric.P[ri, cj], k=min(48, len(b_surf)))
                    nb = b_surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.085]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.40)
                        if ok.any():
                            baldric.P[ri, cj] = c_ref + u_out * (float((nb_v[ok] @ u_out).max()) + clr_bd)
    baldric.P[..., 2] = np.minimum(baldric.P[..., 2], TOP - 0.020)
    baldric.role = "band"
    baldric.no_conform = True

    belt = _tag_pbr(
        _proud_belt(gid_t + "_la_tene_belt", WAIST - 0.038, WAIST + 0.036, p_bronze_rich, [trunk, baldric, coat_skirt, linen_gore], clearance=0.0115),
        pattern="talovolci/right-spiral-triskele", pat_albedo_mix=0.45,
    )
    belt_surf = _dense_surface_pts([belt, coat_skirt, linen_gore])
    y_belt_f = -0.150
    if belt_surf is not None:
        mb = (np.abs(belt_surf[:, 0]) <= 0.024) & (np.abs(belt_surf[:, 2] - WAIST) <= 0.032) & (belt_surf[:, 1] < -0.03)
        if mb.any():
            y_belt_f = float(np.percentile(belt_surf[mb, 1], 5))
    p_buckle_ctr = np.array([0.0, y_belt_f - 0.004, WAIST - 0.002], dtype=np.float64)
    belt_diamond = _tag_pbr(
        _sculpted_diamond_plaque(gid_t + "_belt_diamond_buckle", p_buckle_ctr, np.array([0.0, -1.0, 0.0]), np.array([0.0, 0.0, 1.0]), 0.052, 0.050, p_gold_spiral, thick=0.011),
        pattern="talovolci/right-spiral-triskele", pat_albedo_mix=0.35,
    )
    belt_inner = _sculpted_diamond_plaque(gid_t + "_belt_diamond_inner", p_buckle_ctr + np.array([0.0, -0.006, 0.0]), np.array([0.0, -1.0, 0.0]), np.array([0.0, 0.0, 1.0]), 0.024, 0.022, p_gold, thick=0.008)

    # 2E. Crimson Gold-Ringed Hanging Sash on Right-Front Thigh (`RightUpLeg`) + Twin Left-Front Crimson Tassel-Cords (`LeftUpLeg`)
    hip_acc_parts: List[Part] = []
    sk_surf = _dense_surface_pts([coat_skirt, linen_gore, belt])

    def _front_skirt_y(xq: float, zq: float) -> float:
        if sk_surf is not None:
            ms = (np.abs(sk_surf[:, 0] - xq) <= 0.035) & (np.abs(sk_surf[:, 2] - zq) <= 0.036) & (sk_surf[:, 1] < -0.02)
            if ms.any():
                return float(np.percentile(sk_surf[ms, 1], 5))
        return -0.155

    # Long right-front crimson sash pinched through 2 forged gold rings
    z_sash_top = WAIST - 0.032
    z_sash_bot = KNEE + 0.025
    R_sh, C_sh = 20, 14
    sh_angs = np.linspace(0.0, 2.0 * math.pi, C_sh, endpoint=False)
    Q_sash = np.zeros((R_sh, C_sh, 3), dtype=np.float64)
    x_sash_r = -0.056
    ring_centers_r: List[np.ndarray] = []
    for ri in range(R_sh):
        us = ri / float(R_sh - 1)
        zs = z_sash_top + (z_sash_bot - z_sash_top) * us
        ys = _front_skirt_y(x_sash_r, zs) - 0.026 - 0.012 * us
        pinch1 = math.exp(-(((us - 0.36) / 0.065) ** 2))
        pinch2 = math.exp(-(((us - 0.68) / 0.065) ** 2))
        pinch = max(pinch1, pinch2)
        tassel_flare = 1.0 + 0.16 * max(0.0, (us - 0.72) / 0.28)
        rx_s = (0.024 * (1.0 - 0.48 * pinch)) * tassel_flare
        ry_s = 0.0070 * (1.0 - 0.22 * pinch)
        for cj, an_sh in enumerate(sh_angs):
            pleat_sh = 1.0 + 0.10 * math.cos(an_sh * 5.0) * (1.0 - pinch)
            Q_sash[ri, cj] = [x_sash_r + math.cos(an_sh) * rx_s * pleat_sh, ys + math.sin(an_sh) * ry_s * pleat_sh, zs]
        if ri in (int(round(0.36 * (R_sh - 1))), int(round(0.68 * (R_sh - 1)))):
            ring_centers_r.append(np.array([x_sash_r, ys, zs], dtype=np.float64))

    sash_r_pt = Part(gid_t + "_crimson_ring_sash_R", Q_sash, True, ["body"] * R_sh, p_crimson, rigid_joint="RightUpLeg", role="drape")
    sash_r_pt.no_conform = True
    hip_acc_parts.append(sash_r_pt)

    for kr, c_rng in enumerate(ring_centers_r):
        # Sculpted 3D gold ring encircling the pinched crimson sash
        R_rg, C_rg = 7, 16
        Q_rg = np.zeros((R_rg, C_rg, 3), dtype=np.float64)
        for i_r in range(R_rg):
            phi_r = (i_r / float(R_rg - 1) - 0.5) * math.pi * 1.6
            z_off_r = 0.0085 * math.sin(phi_r)
            rad_boost = 0.0055 * math.cos(phi_r)
            for j_r, th_r in enumerate(np.linspace(0.0, 2.0 * math.pi, C_rg, endpoint=False)):
                Q_rg[i_r, j_r] = c_rng + np.array([
                    math.cos(th_r) * (0.0155 + rad_boost),
                    math.sin(th_r) * (0.0105 + rad_boost * 0.7),
                    z_off_r,
                ])
        rg_pt = Part(f"{gid_t}_sash_gold_ring_{kr}", Q_rg, True, ["body"] * R_rg, p_gold, rigid_joint="RightUpLeg", role="drape")
        rg_pt.no_conform = True
        hip_acc_parts.append(rg_pt)

    # Two shorter gold-capped crimson cord-tassels on left-front thigh (`LeftUpLeg`)
    for kt, (xt, z_bot_t) in enumerate(((0.016, CROTCH - 0.045), (0.048, KNEE + 0.115))):
        zt0 = WAIST - 0.036
        ym0 = _front_skirt_y(xt, zt0) - 0.015
        ym1 = _front_skirt_y(xt, z_bot_t) - 0.018
        cord_p = [np.array([xt, ym0, zt0]), np.array([xt + 0.004, 0.5 * (ym0 + ym1), 0.5 * (zt0 + z_bot_t) + 0.03]), np.array([xt + 0.006, ym1, z_bot_t + 0.065])]
        c_tube = tube(f"{gid_t}_crimson_cord_{kt}", cord_p, 0.0055, p_crimson, n=8, rigid_joint="LeftUpLeg")
        c_cap = horn(f"{gid_t}_tassel_bell_{kt}", [cord_p[-1], cord_p[-1] - np.array([0.0, 0.001, 0.020])], 0.008, 0.013, p_gold, n=10, rows=4, rigid_joint="LeftUpLeg")
        c_fringe = horn(f"{gid_t}_tassel_fringe_{kt}", [cord_p[-1] - np.array([0.0, 0.001, 0.018]), np.array([xt + 0.008, ym1 - 0.003, z_bot_t])], 0.012, 0.020, p_crimson, n=12, rows=5, rigid_joint="LeftUpLeg")
        for tp_c in (c_tube, c_cap, c_fringe):
            tp_c.no_conform = True
            hip_acc_parts.append(tp_c)

    # 2F. Left-Hip Sculpted 3D Leather Gorytos Bow-Case Quiver (w/ Blue-Fletched Arrows!) + La Tène Short-Sword (`LeftUpLeg`)
    def _left_hip_outer(zq: float, ang_deg: float) -> Tuple[np.ndarray, np.ndarray]:
        an = math.radians(ang_deg)  # 90=pure Left(+X), 180=pure Front(-Y)
        dx, dy = math.sin(an), math.cos(an)
        c2 = spine_at(min(zq, TOP))[:2]
        r_h = 0.145
        if sk_surf is not None:
            zm = np.abs(sk_surf[:, 2] - zq) <= 0.034
            if zm.any():
                tv = sk_surf[zm]
                tv_d = tv[:, :2] - c2[None, :]
                tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                sec = (tv_d[:, 0] * dx + tv_d[:, 1] * dy) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                if sec.any():
                    r_h = float(tv_r[sec].max())
        n_lat = np.array([dx, dy, 0.0], dtype=np.float64)
        return np.array([c2[0] + dx * r_h, c2[1] + dy * r_h, zq], dtype=np.float64), n_lat

    # Repoussé Gold Hip Suspension Plaque below the belt at front-left hip (`ang ~ 132 deg`)
    p_plq_surf, n_plq = _left_hip_outer(WAIST - 0.068, 132.0)
    hanger_plq = _tag_pbr(
        _sculpted_diamond_plaque(gid_t + "_hip_hanger_plaque", p_plq_surf + n_plq * 0.012, n_plq, np.array([-0.22, 0.0, 0.97]), 0.048, 0.042, p_gold_spiral, thick=0.009, rigid_joint="LeftUpLeg", role="drape"),
        pattern="talovolci/right-spiral-triskele", pat_albedo_mix=0.40,
    )
    hip_acc_parts.append(hanger_plq)

    # Gorytos Leather Quiver Case along outer-left hip/thigh (`ang 118 deg -> 95 deg`, `z = WAIST + 0.005` down to `KNEE - 0.055`)
    p_qv_top_s, n_qv_top = _left_hip_outer(WAIST + 0.005, 118.0)
    p_qv_bot_s, n_qv_bot = _left_hip_outer(KNEE - 0.055, 95.0)
    p_qv_top = p_qv_top_s + n_qv_top * 0.064
    p_qv_bot = p_qv_bot_s + n_qv_bot * 0.074
    u_qv_ax = p_qv_bot - p_qv_top
    L_qv = max(float(np.linalg.norm(u_qv_ax)), 1e-6)
    u_qv_ax /= L_qv
    u_qv_out = 0.5 * (n_qv_top + n_qv_bot)
    u_qv_out -= u_qv_ax * float(np.dot(u_qv_out, u_qv_ax))
    u_qv_out /= max(float(np.linalg.norm(u_qv_out)), 1e-9)
    u_qv_tan = np.cross(u_qv_ax, u_qv_out)
    u_qv_tan /= max(float(np.linalg.norm(u_qv_tan)), 1e-9)

    R_qv, C_qv = 16, 20
    qv_angs = np.linspace(0.0, 2.0 * math.pi, C_qv, endpoint=False)
    Q_qv = np.zeros((R_qv, C_qv, 3), dtype=np.float64)
    for ri in range(R_qv):
        vq = ri / float(R_qv - 1)
        c_q = p_qv_top + u_qv_ax * (L_qv * vq)
        taper_q = 1.0 - 0.28 * (vq ** 1.25)
        w_tan = 0.058 * taper_q
        w_out = 0.032 * taper_q
        for cj, th_q in enumerate(qv_angs):
            # Scalloped Gorytos upper mouth lip at ri == 0..2
            scallop_z = -0.022 * (1.0 - min(1.0, vq / 0.18)) * (0.5 + 0.5 * math.cos(th_q * 2.0))
            welt = 1.0 + 0.05 * math.cos(th_q * 4.0)
            Q_qv[ri, cj] = (
                c_q
                + u_qv_ax * scallop_z
                + u_qv_tan * (math.cos(th_q) * w_tan * welt)
                + u_qv_out * (math.sin(th_q) * w_out * welt)
            )
    quiver_case = Part(gid_t + "_gorytos_quiver", Q_qv, True, ["body"] * R_qv, p_quiver_hide, rigid_joint="LeftUpLeg", role="drape")
    quiver_case.no_conform = True
    hip_acc_parts.append(quiver_case)

    # Two 3D Gold-Edged Leather Binding Straps + Gold Diamond Clasps + Upper Gold Suspension Loop + Bottom Gold Chape & Crimson Tassel
    for ks, vs_pos in enumerate((0.36, 0.72)):
        c_st = p_qv_top + u_qv_ax * (L_qv * vs_pos)
        taper_s = 1.0 - 0.28 * (vs_pos ** 1.25)
        Q_qst = np.zeros((4, C_qv, 3), dtype=np.float64)
        for i_s, dz_s in enumerate((-0.011, -0.004, 0.004, 0.011)):
            bol = 0.0048 if i_s in (1, 2) else 0.0032
            for cj, th_q in enumerate(qv_angs):
                Q_qst[i_s, cj] = (
                    c_st + u_qv_ax * dz_s
                    + u_qv_tan * (math.cos(th_q) * (0.058 * taper_s + bol))
                    + u_qv_out * (math.sin(th_q) * (0.032 * taper_s + bol))
                )
        qst_pt = Part(f"{gid_t}_quiver_strap_{ks}", Q_qst, True, ["body"] * 4, p_gold, rigid_joint="LeftUpLeg", role="drape")
        qst_pt.no_conform = True
        hip_acc_parts.append(qst_pt)
        clasp_q = _sculpted_diamond_plaque(
            f"{gid_t}_quiver_clasp_{ks}", c_st + u_qv_out * (0.032 * taper_s + 0.006),
            u_qv_out, -u_qv_ax, 0.016, 0.014, p_gold, thick=0.006, rigid_joint="LeftUpLeg", role="drape",
        )
        hip_acc_parts.append(clasp_q)

    qv_loop = rosette(gid_t + "_quiver_baldric_loop", p_qv_top - u_qv_tan * 0.055 + u_qv_ax * 0.035, u_qv_out, -u_qv_ax, 0.018, p_gold, n=12, thick=0.008, rigid_joint="LeftUpLeg")
    qv_chape = horn(gid_t + "_quiver_gold_chape", [p_qv_bot - u_qv_ax * 0.025, p_qv_bot + u_qv_ax * 0.042], 0.040, 0.010, p_gold, n=14, rows=6, rigid_joint="LeftUpLeg")
    qv_ring = rosette(gid_t + "_quiver_tip_ring", p_qv_bot + u_qv_ax * 0.052, u_qv_out, u_qv_tan, 0.014, p_gold, n=12, thick=0.006, rigid_joint="LeftUpLeg")
    qv_tassel = horn(gid_t + "_quiver_tip_tassel", [p_qv_bot + u_qv_ax * 0.058, p_qv_bot + u_qv_ax * 0.058 - np.array([0.0, 0.0, 0.088])], 0.010, 0.024, p_crimson, n=12, rows=6, rigid_joint="LeftUpLeg")
    for qp_x in (qv_loop, qv_chape, qv_ring, qv_tassel):
        qp_x.no_conform = True
        hip_acc_parts.append(qp_x)

    # 8 Protruding Wooden Arrows w/ Bold Vibrant Woad-Blue & Linen Raptor Fletchings
    arr_offsets = [
        (-0.036, -0.008, 0.145), (-0.020, 0.009, 0.158), (-0.004, -0.007, 0.152),
        (0.014, 0.008, 0.162), (0.030, -0.005, 0.148), (0.040, 0.004, 0.138),
        (-0.028, 0.005, 0.136), (0.022, -0.002, 0.142),
    ]
    for ka, (dt_a, do_a, h_a) in enumerate(arr_offsets):
        p_a0 = p_qv_top + u_qv_ax * 0.035 + u_qv_tan * dt_a + u_qv_out * do_a
        p_a1 = p_qv_top - u_qv_ax * h_a + u_qv_tan * (dt_a * 1.18) + u_qv_out * (do_a * 1.18)
        shaft_a = tube(f"{gid_t}_quiver_shaft_{ka}", [p_a0, p_a1], 0.0048, p_arrow_wood, n=6, rigid_joint="LeftUpLeg")
        p_fl0 = p_qv_top - u_qv_ax * (h_a * 0.30) + u_qv_tan * (dt_a * 1.06) + u_qv_out * (do_a * 1.06)
        fletch_a = horn(f"{gid_t}_quiver_fletch_{ka}", [p_fl0, p_a1], 0.0085, 0.0175, p_fletch_woad, n=6, rows=5, rigid_joint="LeftUpLeg")
        shaft_a.no_conform = fletch_a.no_conform = True
        hip_acc_parts.extend([shaft_a, fletch_a])

    # La Tène Anthropoid/Winged-Hilted Short-Sword in Woad-Blue & Gold Diamond-Studded Scabbard (proud alongside front of quiver!)
    p_sw_top_s, n_sw_top = _left_hip_outer(WAIST - 0.042, 146.0)
    p_sw_bot_s, n_sw_bot = _left_hip_outer(KNEE - 0.035, 116.0)
    p_sw_pom = p_sw_top_s + n_sw_top * 0.048
    p_sw_tip = p_sw_bot_s + n_sw_bot * 0.064
    u_sw_ax = p_sw_tip - p_sw_pom
    L_sw = max(float(np.linalg.norm(u_sw_ax)), 1e-6)
    u_sw_ax /= L_sw
    u_sw_out = 0.5 * (n_sw_top + n_sw_bot)
    u_sw_out -= u_sw_ax * float(np.dot(u_sw_out, u_sw_ax))
    u_sw_out /= max(float(np.linalg.norm(u_sw_out)), 1e-9)
    u_sw_tan = np.cross(u_sw_ax, u_sw_out)
    u_sw_tan /= max(float(np.linalg.norm(u_sw_tan)), 1e-9)

    p_guard = p_sw_pom + u_sw_ax * 0.115
    # Ribbed gold-and-oak grip + La Tène anthropoid twin-knobbed pommel + bell-winged gold guard
    sw_grip = horn(gid_t + "_sword_grip", [p_sw_pom + u_sw_ax * 0.018, p_guard - u_sw_ax * 0.012], 0.0125, 0.0145, p_gold_spiral, n=12, rows=7, rigid_joint="LeftUpLeg")
    sw_pom_c = rosette(gid_t + "_sword_pommel_c", p_sw_pom, u_sw_out, u_sw_tan, 0.017, p_gold, n=12, thick=0.016, rigid_joint="LeftUpLeg")
    sw_pom_l = rosette(gid_t + "_sword_pommel_l", p_sw_pom - u_sw_tan * 0.018 + u_sw_ax * 0.005, u_sw_out, u_sw_tan, 0.009, p_gold, n=10, thick=0.010, rigid_joint="LeftUpLeg")
    sw_pom_r = rosette(gid_t + "_sword_pommel_r", p_sw_pom + u_sw_tan * 0.018 + u_sw_ax * 0.005, u_sw_out, u_sw_tan, 0.009, p_gold, n=10, thick=0.010, rigid_joint="LeftUpLeg")
    # Curved bell-winged La Tène guard
    g_pts_sw = [
        p_guard - u_sw_tan * 0.044 + u_sw_ax * 0.012,
        p_guard - u_sw_tan * 0.020 - u_sw_ax * 0.004,
        p_guard,
        p_guard + u_sw_tan * 0.020 - u_sw_ax * 0.004,
        p_guard + u_sw_tan * 0.044 + u_sw_ax * 0.012,
    ]
    sw_guard = tube(gid_t + "_sword_guard", g_pts_sw, 0.012, p_gold, n=10, rigid_joint="LeftUpLeg")
    for sp_h in (sw_grip, sw_pom_c, sw_pom_l, sw_pom_r, sw_guard):
        sp_h.no_conform = True
        hip_acc_parts.append(sp_h)

    # Tapering Woad-Blue & Gold Scabbard (`p_guard` -> `p_sw_tip`) + Cross-Bands + 2 Gold Diamond Studs + Gold Chape
    R_sc, C_sc = 12, 12
    sc_angs = np.linspace(0.0, 2.0 * math.pi, C_sc, endpoint=False)
    Q_scab = np.zeros((R_sc, C_sc, 3), dtype=np.float64)
    L_scab = float(np.linalg.norm(p_sw_tip - p_guard))
    for ri in range(R_sc):
        v_sc = ri / float(R_sc - 1)
        c_sc = p_guard + u_sw_ax * (L_scab * v_sc)
        tap_sc = max(0.22, 1.0 - 0.72 * (v_sc ** 1.35))
        for cj, th_s in enumerate(sc_angs):
            Q_scab[ri, cj] = c_sc + u_sw_tan * (math.cos(th_s) * 0.026 * tap_sc) + u_sw_out * (math.sin(th_s) * 0.011 * tap_sc)
    scabbard_pt = Part(gid_t + "_sword_scabbard", Q_scab, True, ["body"] * R_sc, p_scabbard_woad, rigid_joint="LeftUpLeg", role="drape")
    scabbard_pt.no_conform = True
    hip_acc_parts.append(scabbard_pt)

    for kb, vb_pos in enumerate((0.06, 0.44, 0.78)):
        c_sb = p_guard + u_sw_ax * (L_scab * vb_pos)
        tap_b = max(0.26, 1.0 - 0.72 * (vb_pos ** 1.35))
        Q_sb = np.zeros((3, C_sc, 3), dtype=np.float64)
        for i_b, dz_b in enumerate((-0.007, 0.0, 0.007)):
            for cj, th_s in enumerate(sc_angs):
                Q_sb[i_b, cj] = c_sb + u_sw_ax * dz_b + u_sw_tan * (math.cos(th_s) * (0.026 * tap_b + 0.0035)) + u_sw_out * (math.sin(th_s) * (0.011 * tap_b + 0.0035))
        sb_pt = Part(f"{gid_t}_scabbard_mount_{kb}", Q_sb, True, ["body"] * 3, p_gold, rigid_joint="LeftUpLeg", role="drape")
        sb_pt.no_conform = True
        hip_acc_parts.append(sb_pt)

    for kd, vd_pos in enumerate((0.26, 0.61)):
        c_sd = p_guard + u_sw_ax * (L_scab * vd_pos)
        tap_d = max(0.30, 1.0 - 0.72 * (vd_pos ** 1.35))
        stud_d = _sculpted_diamond_plaque(
            f"{gid_t}_scabbard_diamond_{kd}", c_sd + u_sw_out * (0.011 * tap_d + 0.003),
            u_sw_out, -u_sw_ax, 0.015 * tap_d + 0.004, 0.012 * tap_d + 0.003, p_gold, thick=0.005, rigid_joint="LeftUpLeg", role="drape",
        )
        hip_acc_parts.append(stud_d)

    sw_chape = horn(gid_t + "_scabbard_chape", [p_sw_tip - u_sw_ax * 0.028, p_sw_tip + u_sw_ax * 0.018], 0.012, 0.004, p_gold, n=10, rows=4, rigid_joint="LeftUpLeg")
    sw_chape.no_conform = True
    hip_acc_parts.append(sw_chape)

    out_items.append(_tlv_compile(
        gid_t,
        "Sarina's Gaulish-Tartan Coat, Repoussé Torc-Gorget & Hip Panoply",
        "torso",
        [
            trunk, *slvs, *slv_trims, *chest_clavi,
            neck_scarf, v_yoke, gold_lunula, *gold_torc,
            linen_gore, coat_skirt,
            baldric, belt, belt_diamond, belt_inner,
            *hip_acc_parts,
        ],
    ))

    # =======================================================================================================
    # 3. GLOVES: `tlv_{sex}_sarina_archer_wraps` — Woad-Trimmed Linen Archer Wraps & Gold Diamond Wrist-Charm
    # =======================================================================================================
    gid_g = f"tlv_{sex}_sarina_archer_wraps"
    # Note: in `sleeve()`, row 0 (`v=0` -> `B("bottom")`) is proximal forearm cuff, row -1 (`v=1` -> `B("top")`) is distal wrist!
    p_wrap_cuff = P("tlv_sarina_linen", 0.05, [
        B("bottom", 0.00, 0.24, "tlv_ogham", "tlv_rix_gold", "tlv_sarina_woad_br"),
        B("bottom", 0.24, 0.16, "solid", "tlv_sarina_crimson"),
        B("top", 0.00, 0.10, "stripes_h", "tlv_cream_fleece", "tlv_sarina_linen"),
    ], fabric="cloth.weave.twill")
    p_wrap_palm = P("tlv_sarina_linen", 0.05, [
        B("bottom", 0.00, 0.10, "stripes_h", "tlv_cream_fleece", "tlv_sarina_linen"),
    ], panels=[PN(0.0, 1.0, "stripes_h", "tlv_cream_fleece", "tlv_sarina_linen")], fabric="cloth.weave.twill")

    # Extract nimble open-finger palm wraps + proud woad-and-crimson cuffed linen wrist wraps (`f0=0.69..0.99`)
    raw_fg = list(full_gloves(gid_g, p_wrap_cuff, p_wrap_palm, finger_paint=None, f0=0.69, ease=0.0125))
    glove_pts: List[Part] = []
    for pt_g in raw_fg:
        nm_g = getattr(pt_g, "name", "")
        if "_cuff_" in nm_g:
            side_g = L if nm_g.endswith("_L") else R
            c28 = sleeve(nm_g, side_g, p_wrap_cuff, f0=0.69, f1=0.99, ease=0.0120, flare=0.004, rows=9, n=28)
            c28.role = "cuff"
            c28.side = side_g[0]
            R_cg = c28.P.shape[0]
            for r_i in range(R_cg):
                ctr = c28.P[r_i].mean(axis=0)
                d = c28.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                boost = 0.0035 if r_i == R_cg - 1 else (0.0085 if r_i < 3 else 0.0068)
                c28.P[r_i] = ctr + d * ((nrm + boost) / np.maximum(nrm, 1e-6))
            _tag_pbr(c28, pattern="talovolci/ogham-stave-hem", pat_albedo_mix=0.22)
            glove_pts.append(c28)

            # Dangling 3D embossed Gold Diamond Wrist-Charm on cord (as seen on her bow wrist in the painting!)
            j_fa_nm = side_g + "ForeArm"
            ring_wr = c28.P[-3]
            ctr_wr = ring_wr.mean(axis=0)
            idx_low = int(np.argmin(ring_wr[:, 2]))
            dv_wr = ring_wr[idx_low] - ctr_wr
            dn_wr = max(float(np.linalg.norm(dv_wr)), 1e-6)
            p_wr0 = ctr_wr + dv_wr * ((dn_wr + 0.008) / dn_wr)
            p_wr1 = p_wr0 - np.array([0.0, 0.006, 0.056])
            cord_w = tube(f"{gid_g}_charm_cord_{side_g[0]}", [p_wr0, p_wr1], 0.0028, p_oxhide_strap, n=6, rigid_joint=j_fa_nm)
            diam_w = _sculpted_diamond_plaque(
                f"{gid_g}_charm_diamond_{side_g[0]}", p_wr1 - np.array([0.0, 0.002, 0.022]),
                np.array([0.0, -1.0, 0.0]), np.array([0.0, 0.0, 1.0]), 0.026, 0.020, p_gold, thick=0.006, rigid_joint=j_fa_nm, role="cuff",
            )
            cord_w.no_conform = diam_w.no_conform = True
            glove_pts.extend([cord_w, diam_w])
        elif "_palm_" in nm_g:
            for r_i in (0, 1, 2):
                ctr = pt_g.P[r_i].mean(axis=0)
                d = pt_g.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt_g.P[r_i] = ctr + d * ((nrm + 0.0038) / np.maximum(nrm, 1e-6))
            glove_pts.append(pt_g)
        # Omit finger tubes intentionally so fingers stay bare & nimble for bow-drawing!

    out_items.append(_tlv_compile(gid_g, "Sarina's Woad-Trimmed Linen Archer Wraps & Bracers", "gloves", glove_pts))

    # =======================================================================================================
    # 4. LEGS: `tlv_{sex}_sarina_gaulish_braccae` — Checked Gaulish Tartan Braccae Trews
    # =======================================================================================================
    gid_l = f"tlv_{sex}_sarina_gaulish_braccae"
    br_sarina = _tlv_braccae(gid_l, p_sarina_braccae, ease=0.012, ease_end=0.0075, bag=0.0055)
    _tag_pbr(br_sarina, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.72)
    out_items.append(_tlv_compile(gid_l, "Sarina's Checked Gaulish Braccae Trews", "legs", br_sarina, legged=True))

    # =======================================================================================================
    # 5. FEET: `tlv_{sex}_sarina_chieftess_boots` — Gold-Buckled Gaulish Riding Boots w/ Center Seam
    # =======================================================================================================
    gid_f = f"tlv_{sex}_sarina_chieftess_boots"
    p_boot_shaft = P("tlv_sarina_dun_dk", 0.04, [
        B("top", 0.00, 0.036, "solid", "tlv_oxhide_dark"),
        B("bottom", 0.00, 0.026, "solid", "tlv_rix_gold"),
    ], panels=[
        PN(0.478, 0.522, "solid", "tlv_oxhide_dark", "tlv_oxhide_dark"),
    ], fabric="leather.polished")
    p_boot_cuff = P("tlv_oxhide_dark", 0.04, [
        B("top", 0.00, 0.024, "solid", "tlv_rix_gold"),
    ], fabric="leather.cuir_bouilli")

    boot_pts = _tlv_boots(gid_f, p_oxhide_strap, p_boot_shaft, cuff_paint=p_boot_cuff, top=0.35, ease_top=0.0092)
    for s_tag, s_full in (("L", "Left"), ("R", "Right")):
        # Sculpt crisp 3D center-front vamp seam-ridge directly into the boot foot/shaft upper
        for bp in boot_pts:
            bnm = getattr(bp, "name", "")
            if bnm.endswith(f"_{s_tag}") and "sole" not in bnm and bp.P.ndim == 3:
                for rv in range(bp.P.shape[0]):
                    if float(bp.P[rv, :, 2].mean()) >= 0.022:
                        idx_vf = int(np.argmin(bp.P[rv, :, 1]))
                        bp.P[rv, idx_vf, 1] -= 0.0030
                        bp.P[rv, idx_vf, 2] += 0.0018

        sh_pt = next((bp for bp in boot_pts if getattr(bp, "name", "").endswith(f"_{s_tag}") and "sole" not in getattr(bp, "name", "") and bp.P.ndim == 3 and bp.P.shape[0] >= 8), None)
        if sh_pt is not None and sh_pt.P.ndim == 3:
            R_b, C_b = sh_pt.P.shape[:2]
            # Pick ankle ring strictly above z = 0.085 m so sole check (z <= 0.045) is 100% untouched
            z_rows_b = sh_pt.P[:, :, 2].mean(axis=1)
            r_ank = int(np.argmin(np.abs(z_rows_b - (ANKLE + 0.032))))
            ring_ank = sh_pt.P[r_ank]
            ctr_ank = ring_ank.mean(axis=0)
            Q_astr = np.zeros((3, C_b, 3), dtype=np.float64)
            for ia, dz_a in enumerate((-0.011, 0.0, 0.011)):
                dv_a = ring_ank - ctr_ank
                dn_a = np.maximum(np.linalg.norm(dv_a, axis=1, keepdims=True), 1e-6)
                Q_astr[ia] = ctr_ank + dv_a * ((dn_a + 0.0042) / dn_a) + np.array([0.0, 0.0, dz_a])
            astr_pt = Part(f"{gid_f}_ankle_strap_{s_tag}", Q_astr, True, ["body"] * 3, p_oxhide_strap, rigid_joint=s_full + "Foot", role="band")
            astr_pt.no_conform = True
            boot_pts.append(astr_pt)

            # Prominent 3D Square Embossed Gold Ankle-Buckle on front of ankle (exact match to painting!)
            idx_bf = int(np.argmin(ring_ank[:, 1]))
            p_bk_f = ring_ank[idx_bf].copy() + np.array([0.0, -0.007, 0.0])
            p_bk_f[2] = max(float(p_bk_f[2]), 0.085)
            sq_dirs = [(1.0, 1.0), (1.0, -1.0), (-1.0, -1.0), (-1.0, 1.0)]
            Q_sq = []
            hw_sq, hh_sq = 0.017, 0.016
            for rs_q, yn_q in ((0.42, 0.003), (0.62, -0.006), (1.00, -0.005), (1.06, 0.003)):
                Q_sq.append([p_bk_f + np.array([sx * hw_sq * rs_q, yn_q, sz * hh_sq * rs_q]) for sx, sz in sq_dirs])
            sq_pt = Part(f"{gid_f}_gold_square_buckle_{s_tag}", np.array(Q_sq, dtype=np.float64), True, ["body"] * 4, p_gold, rigid_joint=s_full + "Foot", role="band")
            sq_pt.no_conform = True
            boot_pts.append(sq_pt)
            # Dark leather center recess + gold buckle pin so the square frame reads unmistakably as a buckle!
            Q_sq_in = [[p_bk_f + np.array([sx * hw_sq * rs_i, -0.0068, sz * hh_sq * rs_i]) for sx, sz in sq_dirs] for rs_i in (0.04, 0.54)]
            sq_in_pt = Part(f"{gid_f}_buckle_well_{s_tag}", np.array(Q_sq_in, dtype=np.float64), True, ["body"] * 2, p_oxhide_strap, rigid_joint=s_full + "Foot", role="band")
            sq_in_pt.no_conform = True
            boot_pts.append(sq_in_pt)

    out_items.append(_tlv_compile(gid_f, "Sarina's Gold-Buckled Gaulish Riding Boots", "feet", boot_pts))

    # =======================================================================================================
    # 6. BACK: `tlv_{sex}_sarina_tartan_brat` — Woad-and-Tartan Gaulish Brat Shoulder-Mantle
    # =======================================================================================================
    gid_b = f"tlv_{sex}_sarina_tartan_brat"
    p_brat_gaul = P("tlv_woad_indigo", 0.07, [
        B("bottom", 0.00, 0.068, "tlv_ogham", "tlv_rix_gold", "tlv_sarina_crimson"),
        B("top", 0.00, 0.032, "tlv_spiral", "tlv_rix_gold", "tlv_sarina_woad_br"),
    ], panels=[
        PN(0.00, 0.08, "tlv_spiral", "tlv_rix_gold", "tlv_sarina_woad_br"),
        PN(0.08, 0.92, "tlv_tartan", "tlv_weld_yellow", "tlv_woad_blue"),
        PN(0.92, 1.00, "tlv_spiral", "tlv_rix_gold", "tlv_sarina_woad_br"),
    ], fabric="cloth.wool.fulled")

    brat_cp = cape(gid_b + "_brat", KNEE + 0.03, p_brat_gaul, span=0.38, ease=0.026, flare=0.095, back_push=0.115)
    R_br, C_br = brat_cp.P.shape[:2]
    # Keep scapular rows 0..3 strictly seated (< 28 mm clearance); drape proud behind belt & coat skirt below!
    for ri in range(4, R_br):
        u_b = (ri - 3) / float(max(R_br - 4, 1))
        rear_clear = 0.038 * (u_b ** 0.80)
        pleat_amp = 0.0075 * min(1.0, u_b / 0.35)
        brat_cp.P[ri, :, 1] += rear_clear
        for cj in range(2, C_br - 2):
            u_col = cj / float(C_br - 1)
            fade = math.sin(math.pi * u_col) ** 0.75
            brat_cp.P[ri, cj, 1] += pleat_amp * fade * math.cos(u_col * 7.0 * 2.0 * math.pi)
    _tag_pbr(brat_cp, pattern="talovolci/gaulish-tartan", pat_albedo_mix=0.66, relief="pleated_hakama")

    # Twin La Tène Gold Spiral Rear-Shoulder Brooches pinning the folded Gaulish brat
    brat_parts: List[Part] = [brat_cp]
    for s_tag, cj_pin in (("L", 2), ("R", C_br - 3)):
        p_pin = brat_cp.P[2, cj_pin].copy() + np.array([0.0, 0.005, 0.004])
        pin_disc = _tag_pbr(
            rosette(f"{gid_b}_fibula_{s_tag}", p_pin, np.array([0.0, 0.88, 0.47]), np.array([1.0, 0.0, 0.0]), 0.022, p_gold_spiral, n=14, thick=0.009),
            pattern="talovolci/right-spiral-triskele", pat_albedo_mix=0.40,
        )
        pin_disc.no_conform = True
        brat_parts.append(pin_disc)

    out_items.append(_tlv_compile(gid_b, "Sarina's Woad-and-Tartan Gaulish Brat Mantle", "back", brat_parts))

    return out_items


# ===========================================================================================================
# 4. `peoples.json` OVERLAY ENTRY (`12` CROWD TIERS `sum == 1.000000` + `1` HERO TIER STRICTLY LAST)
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
    ["sarina_talovo_chieftess",   0.00],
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
    "sarina_talovo_chieftess":   "Sarina · Talovolci Gaulish Chieftess",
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
        "sarina_talovo_chieftess": {
            "type":         "important_npc",
            "godot_native": True,
            "head":         f"tlv_{s}_sarina_winged_cap",
            "torso":        f"tlv_{s}_sarina_gaulish_coat",
            "gloves":       f"tlv_{s}_sarina_archer_wraps",
            "legs":         f"tlv_{s}_sarina_gaulish_braccae",
            "feet":         f"tlv_{s}_sarina_chieftess_boots",
            "back":         f"tlv_{s}_sarina_tartan_brat",
            "hold":         {"L": "msh_talovolci_celtic_bow_arrow", "arrow": "msh_talovolci_celtic_arrow"},
        },
    }


def _build_people_entry() -> Dict[str, Any]:
    return {
        "id": "talovolci",
        "aliases": ["cloud_giants", "crag_men", "talovo"],
        "tier_aliases": {
            "talovo": "sarina_talovo_chieftess",
            "sarina": "sarina_talovo_chieftess",
        },
        "name": "Talovolci · Cloud Giants",
        "godot_native": True,
        "note": (
            "Two-armed bluish-white Cloud Giants of the Southern Highlands, Spirladunon, Clivobredos Cliff-Lungs, "
            "Godstep Lava-Stair, and Daridel (2.3–2.6 m, scale [1.33, 1.43]; LORE.md §6.21): Gaulish/La Tène clockwise "
            "spiral civilization wearing weld-yellow, woad-blue & madder-red checked tartan braccae and sagum cloaks, "
            "twisted bronze/silver/gold torcs, Scinropos lung-skin climbing harnesses, Godstep volcanic copper & "
            "aura-quartz, returning Izani Legion comandaros gear, and Gaulish Chieftess Sarina (12 crowd tiers + 1 hero = 156 v2 1K PBR garments)."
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
        print("[talovolci_native] Compiling 78 mpfb_male Cloud Giant garments (12 crowd tiers + Sarina hero x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_talovolci_for_sex("m")

        print("[talovolci_native] Compiling 78 mpfb_female Cloud Giant garments (12 crowd tiers + Sarina hero x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_talovolci_for_sex("f")

    people_entry = _build_people_entry()
    seen_zero = False
    pos_sum = 0.0
    for tid, w in people_entry["tiers"]:
        wf = float(w)
        if wf == 0.0:
            seen_zero = True
        else:
            assert not seen_zero, f"Positive-share tier {tid} placed AFTER a 0.0-share tier!"
            pos_sum += wf
    tier_sum = round(pos_sum, 6)
    assert abs(tier_sum - 1.0) < 1e-6, f"Positive tier shares sum to {tier_sum} != 1.0!"
    assert people_entry["tiers"][-1] == ["sarina_talovo_chieftess", 0.0], f"Hero tier must be last, got {people_entry['tiers'][-1]}"
    assert len(male_items) == 78 and len(female_items) == 78, f"Expected 78M+78F, got {len(male_items)}M+{len(female_items)}F!"

    props_db = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}
    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
            for hk in ("R", "L", "arrow"):
                if hk in outf.get("hold", {}):
                    pid = outf["hold"][hk]
                    assert pid in props_db, f"Missing prop {pid} in {sex_key}.{tid}"

    # Verify 0 Head bone weight on all non-head slots + UV2 bevels + TANGENT + 1K PBR across all 156 GLBs
    for body_id, items_list in (("mpfb_male", male_items), ("mpfb_female", female_items)):
        for it in items_list:
            glb_p = GODOT_CHAR_DIR / it["glb"]
            j_g, b_g = _compiler.glbio.read_glb(glb_p.read_bytes())
            at_g = j_g["meshes"][0]["primitives"][0]["attributes"]
            assert "TEXCOORD_1" in at_g and "TANGENT" in at_g, f"Missing UV2/TANGENT on {it['id']}"
            assert len(j_g.get("images", [])) >= 3, f"Missing 3-map PBR textures on {it['id']}"
            if j_g.get("skins"):
                WW_g = _compiler.glbio.accessor(j_g, b_g, at_g["WEIGHTS_0"])
                w_sums = WW_g.sum(axis=1)
                assert float(np.abs(w_sums - 1.0).max()) < 0.02, f"Broken WEIGHTS_0 sum on {body_id}:{it['id']} (min={w_sums.min():.4f}, max={w_sums.max():.4f})"
                if it["slot"] != "head":
                    jns = [j_g["nodes"][k].get("name", "").split(":")[-1] for k in j_g["skins"][0]["joints"]]
                    if "Head" in jns:
                        hi = jns.index("Head")
                        JJ_g = _compiler.glbio.accessor(j_g, b_g, at_g["JOINTS_0"])
                        hw_sum = float(WW_g[JJ_g == hi].sum())
                        assert hw_sum == 0.0, f"Head weight bleed ({hw_sum}) on non-head piece {body_id}:{it['id']}"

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
