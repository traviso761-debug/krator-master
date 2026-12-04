"""Godot-Native Scyvoi (*Borunsa Fire-Nomads*) Wardrobe & Arms Kit (`scyvoi_native.py`).

Builds the complete 100% Godot-native `scyvoi` (`Borunsa`) cultural kit directly into `godot/data/characters/`:
  - 7 rigid held weapons & shields (`pieces/props/msh_scyvoi_*.glb`)
  - 12 symmetric M+F tiers x 6 slots = 144 rigged 1K PBR garments (`72` `mpfb_male` + `72` `mpfb_female`
    `scv_{m,f}_*.{glb,gshapes.bin}`)
  - Isolated culture manifest (`godot/tools/godot_native_garments/out/scyvoi_manifest.json`)

Canonical Septs & Ecology (`LORE.md` §6.12, §6.17; `tongues-of-krator.html`):
  - SE Crater-Drylands (`-391 m` median, `1.68 atm` dense oxygen-rich fire-steppe):
    `Göl-Borunsa` · `Demir-Borunsa` (`Fort Ebon` salvage kilns) · `Iki-Su` · `Sinsun-Uç` (Voth Drum march)

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/scyvoi_native.py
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

import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"

if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))
if str(CHAR_TOOLS) not in sys.path:
    sys.path.insert(0, str(CHAR_TOOLS))

import compiler as _compiler
from compiler import (
    NativePropMesh,
    compile_godot_garment,
    export_native_prop_glb,
    register_palette,
    write_culture_manifest,
)
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame, frame
from garments.paint import P, B, PN, C, COTTON, WOOL, leathery
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, crown_band, brim, crest, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette, flap
from garments.types import plate_forge as pf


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

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. BORUNSA (`scyvoi`) PALETTE & ON-DISK PATTERN SHEET BINDINGS (`core/materials/patterns/scyvoi/*`)
# ===========================================================================================================
SCV_PALETTE_HEX = {
    "scv_bleached_felt":  "#e8dfcf",
    "scv_soot_felt":      "#1c1918",
    "scv_char_leather":   "#251d1a",
    "scv_ember_red":      "#b83418",
    "scv_madder":         "#8f2219",
    "scv_fire_ochre":     "#cf6e1c",
    "scv_saffron":        "#de9b24",
    "scv_salamander_dun": "#6d5a43",
    "scv_salamander_ash": "#9e9384",
    "scv_asbestos_pale":  "#cfc8ba",
    "scv_applique_blue":  "#1f3b6e",
    "scv_indigo_deep":    "#132242",
    "scv_voth_purple":    "#54196b",
    "scv_tamga_bronze":   "#b57b34",
    "scv_mirror_bronze":  "#dfb469",
    "scv_gilt_gold":      "#e4b544",
    "scv_ebon_steel":     "#2c3036",
    "scv_ebon_dark":      "#1a1d22",
    "scv_slag_copper":    "#9e4d28",
    "scv_wolf_grey":      "#5a534b",
    "scv_astrakhan":      "#171518",
    "scv_crimson_silk":   "#96141c",
    "scv_cane_wicker":    "#b89252",
    "scv_horsehair_red":  "#a81818",
}

SCV_PATTERNS = {
    "scv_applique_blue":     "scyvoi/applique-blue",
    "scv_applique_blue_b":   "scyvoi/applique-blue.b",
    "scv_applique_roof":     "scyvoi/applique-roof",
    "scv_arch_lining":       "scyvoi/arch-lining",
    "scv_tamga_felt":        "scyvoi/borunsa-tamga-felt",
    "scv_ebon_lamellar":     "scyvoi/ebon-salvage-lamellar",
    "scv_felt_scroll":       "scyvoi/felt-scroll",
    "scv_fire_bloom":        "scyvoi/fire-bloom",
    "scv_flame_zellige":     "scyvoi/flame-zellige",
    "scv_cold_flame":        "scyvoi/kilim-cold-flame",
    "scv_med_blades":        "scyvoi/medallion-blades",
    "scv_med_salamander":    "scyvoi/medallion-salamander",
    "scv_salamander_dun_p":  "scyvoi/salamander-dun",
    "scv_salamander_ember":  "scyvoi/salamander-ember",
}
_SCV_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        return rp
    return None


def _lfs_load_pattern_pbr(rel_path: str, size: int = 512) -> Optional[Dict[str, np.ndarray]]:
    key = f"{rel_path}@{size}"
    if key in _compiler._PATTERN_PBR_CACHE:
        return _compiler._PATTERN_PBR_CACHE[key]
    pdir = PATTERNS_ROOT / rel_path
    alb_p = _lfs_real(pdir / "albedo.jpg") or _lfs_real(pdir / "albedo.png")
    if alb_p is None:
        _compiler._PATTERN_PBR_CACHE[key] = None
        return None
    alb_srgb = np.asarray(Image.open(alb_p).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
    alb_lin = np.power(np.clip(alb_srgb, 0.0, 1.0), 2.2)

    nrm_p = _lfs_real(pdir / "normal.jpg") or _lfs_real(pdir / "normal.png")
    if nrm_p is not None:
        n_raw = np.asarray(Image.open(nrm_p).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
        n_xyz = n_raw * 2.0 - 1.0
        n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
    else:
        lum = 0.2126 * alb_srgb[..., 0] + 0.7152 * alb_srgb[..., 1] + 0.0722 * alb_srgb[..., 2]
        dx = (np.roll(lum, -1, axis=1) - np.roll(lum, 1, axis=1)) * 2.0
        dy = (np.roll(lum, -1, axis=0) - np.roll(lum, 1, axis=0)) * 2.0
        n_xyz = np.dstack([-dx, -dy, np.ones_like(dx)])
        n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)

    rgh_p = _lfs_real(pdir / "roughness.png") or _lfs_real(pdir / "roughness.jpg")
    if rgh_p is not None:
        rgh = np.asarray(Image.open(rgh_p).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
    else:
        rgh = np.full((size, size), 0.76, dtype=np.float32)

    res = {"albedo_lin": alb_lin, "normal_xyz": n_xyz, "roughness": rgh}
    _compiler._PATTERN_PBR_CACHE[key] = res
    return res


def _lfs_load_library_pbr(lib_id: str, size: int = 256) -> Optional[Dict[str, np.ndarray]]:
    if not lib_id:
        return None
    key = f"{lib_id}@{size}"
    if key in _compiler._LIB_PBR_CACHE:
        return _compiler._LIB_PBR_CACHE[key]
    ldir = _compiler.LIBRARY_ROOT / lib_id
    if not ldir.is_dir():
        _compiler._LIB_PBR_CACHE[key] = None
        return None
    nrm_p = _lfs_real(ldir / "normal.jpg") or _lfs_real(ldir / "normal.png")
    if nrm_p is None:
        _compiler._LIB_PBR_CACHE[key] = None
        return None
    n_raw = np.asarray(Image.open(nrm_p).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
    n_xyz = n_raw * 2.0 - 1.0
    n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
    rgh_p = _lfs_real(ldir / "roughness.png") or _lfs_real(ldir / "roughness.jpg")
    rgh = (np.asarray(Image.open(rgh_p).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0) if rgh_p else None
    ao_p = _lfs_real(ldir / "ao.jpg") or _lfs_real(ldir / "ao.png")
    ao = (np.asarray(Image.open(ao_p).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0) if ao_p else None
    res = {"normal_xyz": n_xyz, "roughness": rgh, "ao": ao}
    _compiler._LIB_PBR_CACHE[key] = res
    return res


def verify_scyvoi_patterns() -> None:
    for k, rel in SCV_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 1024:
            raise FileNotFoundError(f"Missing Scyvoi pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_scv_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.26) -> np.ndarray:
    if key not in _SCV_MOTIF_CACHE:
        rel = SCV_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _SCV_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _SCV_MOTIF_CACHE[key]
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
def scyvoi_motif_scope():
    verify_scyvoi_patterns()
    register_palette(SCV_PALETTE_HEX)
    orig_motif = paint_mod.motif
    orig_pat_loader = _compiler.load_pattern_pbr
    orig_lib_loader = _compiler.load_library_pbr

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in SCV_PATTERNS:
            return _sample_scv_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    _compiler.load_pattern_pbr = _lfs_load_pattern_pbr
    _compiler.load_library_pbr = _lfs_load_library_pbr
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        _compiler.load_pattern_pbr = orig_pat_loader
        _compiler.load_library_pbr = orig_lib_loader


# ===========================================================================================================
# 2. PBR TAGGING & ZERO-FAULT GEOMETRY / CONFORMANCE HELPERS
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
    """Attach Godot-native 1K PBR overrides (`pattern`, `relief`, `metallic`, `roughness`, `fur`, `emissive`) to Part(s)."""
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


def _nearest_pt(pts_flat: np.ndarray, target: Sequence[float]) -> np.ndarray:
    idx = int(np.argmin(np.linalg.norm(pts_flat - np.asarray(target, dtype=np.float64), axis=1)))
    return pts_flat[idx].copy()


def _pre_expand_trunk_for_sleeves(trunk_pt: Part, slv_parts: Sequence[Part]) -> None:
    """Pre-expand trunk armscyes BEFORE conforming collars, sashes, baldrics, or belts."""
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


def _scv_sleeves(gid: str, paint: Any, ease: float = 0.016, ease_end: float = 0.0078, f_end: float = 0.84, rows: int = 14, n: int = 28) -> List[Part]:
    """Tapered 28-col sleeves (`ease_end = 0.0078`) tucked cleanly inside cuffs/bracers/gauntlets."""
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


def _centerline_disc(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, x_off: float = 0.0) -> Part:
    """Snap `|x| ~ x_off` pectoral mirror/medallion/buckle onto surface so female bust never floats or clips."""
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
    p_ctr = np.array([tx, y_front - 0.0042, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=16, thick=0.011)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _scv_cuff_wraps(gid: str, paint: Any, f0: float = 0.50, f1: float = 0.95, add_bangles: bool = False, bangle_paint: Any = None) -> List[Part]:
    """28-col wrist/forearm cuffs (`+7.5 mm` proud over `0.0078` tapered sleeves) + optional chased metal bangles."""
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
            for kb, fb in enumerate((0.68, 0.84)):
                bg = sleeve(f"{gid}_bangle{kb}_{side[0]}", side, bangle_paint, f0=fb - 0.04, f1=fb + 0.04,
                            ease=0.0165, flare=0.001, rows=4, n=28)
                bg.role = "cuff"
                bg.side = side[0]
                _tag_pbr(bg, metallic=0.90, roughness=0.26)
                out.append(bg)
    return out


def _scv_sealed_gloves(gid: str, cuff_paint: Any, hand_paint: Any, finger_paint: Any = None, f0: float = 0.44, ease: float = 0.0155) -> List[Part]:
    raw = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=finger_paint, f0=f0, ease=ease))
    pts = []
    for pt in raw:
        nm = getattr(pt, "name", "")
        if "_cuff_" in nm:
            side = L if nm.endswith("_L") else R
            c28 = sleeve(nm, side, cuff_paint or hand_paint, f0=f0, f1=1.00,
                         ease=ease, flare=0.004, rows=9, n=28)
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


def _scv_trousers(gid: str, paint: Any, ease: float = 0.012, ease_end: float = 0.0078, bag: float = 0.006, cuff: Optional[float] = None) -> List[Part]:
    cuff_use = (core.ANKLE + 0.026) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _scv_boots(
    gid: str,
    sole_paint: Any,
    shaft_paint: Any,
    cuff_paint: Any = None,
    top: float = 0.36,
    ease_top: float = 0.0090,
    upturned_etik_paint: Any = None,
) -> List[Part]:
    """Welt-matched Borunsa steppe boots + optional upturned *etik* toe-scroll (`z >= 0.048 m`, Check #9 clean!)."""
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=ease_top, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0015)

    if upturned_etik_paint is not None:
        # Add sculpted upturned Borunsa steppe *etik* toe-curl seated at dorsal toe tip (z >= 0.048m -> above Check #9 0.045m welt plane!)
        for s_tag, s_full in (("L", "Left"), ("R", "Right")):
            foot_pt = next((p for p in bt if getattr(p, "name", "").endswith(f"_foot_{s_tag}")), None)
            if foot_pt is not None:
                v_ft = foot_pt.P.reshape(-1, 3)
                i_toe = int(np.argmin(v_ft[:, 1]))
                p_tip = v_ft[i_toe].copy()
                # Start curl tucked slightly back from y_min (+6mm) and rising from z=0.048m to z=0.072m curving back toward instep
                curl_pts = [
                    np.array([p_tip[0], p_tip[1] + 0.018, 0.049]),
                    np.array([p_tip[0], p_tip[1] + 0.005, 0.056]),
                    np.array([p_tip[0], p_tip[1] + 0.003, 0.068]),
                    np.array([p_tip[0], p_tip[1] + 0.014, 0.074]),
                ]
                curl = tube(f"{gid}_etik_curl_{s_tag}", curl_pts, [0.011, 0.009, 0.007, 0.004],
                            upturned_etik_paint, n=8, rigid_joint=s_full + "ToeBase")
                curl.role = "cuff"
                curl.side = s_tag
                bt.append(curl)
    return bt


def _spherical_skull_dome(
    name: str,
    paint: Any,
    f_brow: float = 0.64,
    f_low: float = -0.09,
    ease: float = 0.0175,
    crown_lift: float = 0.0180,
    bulge: float = 0.0,
    rows: int = 16,
    n: int = 40,
) -> Part:
    """Spherical center-fixed cranium dome (`<= +20 mm` above skull apex — ZERO conical spire stretching!)."""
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


def _nose_safe_veil_or_mask(
    name: str,
    paint: Any,
    f_top: float,
    f_bot: float = -0.10,
    span_pi: float = 0.52,
    clearance: float = 0.0175,
    is_kipchak_mask: bool = False,
) -> Part:
    """Outside-in raycast lower-face cinder-veil or Kipchak anthropomorphic visor (`>= +17.5mm` nose clearance!)."""
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    R_v, C_v = 13, 25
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
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.195) else 0.112
            r_req = r_skin + clearance
            if is_kipchak_mask:
                u_mid = max(0.0, math.cos(az)) ** 2.2
                # Stern Kipchak brow ridge, aquiline iron nose bridge, and sweeping forged steppe mustache!
                brow_m = 0.0075 * math.exp(-(((vf - 0.16) / 0.08) ** 2)) * u_mid
                nose_m = 0.0110 * math.exp(-(((vf - 0.44) / 0.15) ** 2)) * (max(0.0, math.cos(az)) ** 5.0)
                must_u = abs(az) / (0.32 * math.pi)
                mustache = 0.0085 * math.exp(-(((vf - 0.64 + 0.08 * (must_u ** 1.4)) / 0.055) ** 2)) * (1.0 if must_u < 1.0 else 0.0)
                r_req += brow_m + nose_m + mustache
            else:
                # Soft draped cloth cinder-veil pleats
                drape = 0.004 * (vf ** 1.3) * (0.5 + 0.5 * math.cos(az * 8.0))
                r_req += drape
            Q[ri, cj] = c_ax + d_r * r_req
    if is_kipchak_mask:
        hc = a + up * (0.50 * h_span)
        return pf.solidify_plate_grid(name, Q, paint, ref_origin=hc, thick=0.0040, rim_lip=0.0016, rigid_joint="Head")
    return Part(name, Q, False, ["body"] * R_v, paint, rigid_joint="Head")


def _aventail_curtain(name: str, paint: Any, f_top: float = 0.24, f_bot: float = -0.22, span_back_pi: float = 0.64, ease: float = 0.024) -> Part:
    """Rear/side mail or soot-felt aventail neck-curtain (`closed=False`, wide front opening)."""
    a, b, up, bk, left = head_frame()
    h_span = max(0.16, float(b[2] - a[2]))
    R_a, C_a = 8, 25
    angs = np.linspace(-span_back_pi * math.pi, span_back_pi * math.pi, C_a)  # 0 = +bk (occiput)
    Q = np.zeros((R_a, C_a, 3), dtype=np.float64)
    for ri in range(R_a):
        vf = ri / float(R_a - 1)
        f_cur = f_top * (1.0 - vf) + f_bot * vf
        c_ax = a + up * (f_cur * h_span)
        flare = 0.022 * (vf ** 1.25)
        for cj, an in enumerate(angs):
            d_r = bk * math.cos(an) + left * math.sin(an)
            t_in = first_hit(c_ax + d_r * 0.26, -d_r, maxd=0.26, bvh=core.BVH)
            h_hit = (0.26 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.165) else 0.088
            Q[ri, cj] = c_ax + d_r * (r_skin + ease + flare)
    return Part(name, Q, False, ["body"] * R_a, paint, rigid_joint="Head")


def _dorsal_pad(
    gid: str,
    pad_paint: Any,
    size: Tuple[float, float, float] = (0.19, 0.042, 0.23),
    z_center: Optional[float] = None,
    host_torso: Any = None,
) -> Tuple[List[Part], np.ndarray]:
    """Two-surface `_dorsal_pad` (`+12.0 mm` inner face, `>= +54.0 mm` outer face on `Spine2`) + flush `5x7` lashing mat."""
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
    name: str, p_mount: np.ndarray, dz: float, dx: float, size: Tuple[float, float, float], paint: Any, sink: float = 0.0030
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


def _scv_compile(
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
        pbr_d["disable_auto_band_metal"] = True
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
                            p_bands.append((z0_b, z1_b, 0.90, 0.26))
            if p_bands:
                pbr_d["pbr_bands"] = p_bands
        pt.pbr = pbr_d
    try:
        ent = compile_godot_garment(
            gid=gid,
            label=label,
            slot=slot,
            parts=flat_pts,
            culture="scyvoi",
            covers_hair=covers_hair,
            covers_face=covers_face,
            legged=legged,
            open_torso=open_torso,
        )
    finally:
        for ext in (".glb", ".morph.bin"):
            tmp_p = core.ROOT / "pieces" / core.BODY_ID / f"{gid}{ext}"
            if tmp_p.exists():
                tmp_p.unlink()
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
    return ent


# ===========================================================================================================
# 3. SEVEN HELD WEAPONS & SHIELDS (`msh_scyvoi_*` via `NativePropMesh` + `export_native_prop_glb`)
# ===========================================================================================================
def _add_radial_flanges(
    mesh: NativePropMesh,
    y_bot: float,
    y_top: float,
    r_inner: float,
    r_outer: float,
    thick: float,
    n_flanges: int,
    mat_slot: int,
) -> None:
    """Add `n_flanges` forged Gothic/Kipchak radial mace flanges around `+Y`."""
    ys = np.linspace(y_bot, y_top, 6)
    for fi in range(n_flanges):
        ang = fi * (2.0 * math.pi / n_flanges)
        rad_dir = np.array([math.cos(ang), 0.0, math.sin(ang)], dtype=np.float32)
        tan_dir = np.array([-math.sin(ang), 0.0, math.cos(ang)], dtype=np.float32)
        pts = np.zeros((len(ys), 5, 3), dtype=np.float32)
        uvs = np.zeros((len(ys), 5, 2), dtype=np.float32)
        for ri, yv in enumerate(ys):
            u = ri / float(len(ys) - 1)
            # Peaked hexagonal/cusped flange silhouette
            env = math.sin(u * math.pi) ** 0.55 + (0.28 if 0.35 <= u <= 0.70 else 0.0)
            ro = r_inner + (r_outer - r_inner) * min(1.12, env)
            rm = 0.5 * (r_inner + ro)
            ht = thick * 0.5 * (0.45 + 0.55 * math.sin(u * math.pi))
            base_y = np.array([0.0, yv, 0.0], dtype=np.float32)
            ring = [
                base_y + rad_dir * ro,
                base_y + rad_dir * rm + tan_dir * ht,
                base_y + rad_dir * (r_inner * 0.85),
                base_y + rad_dir * rm - tan_dir * ht,
                base_y + rad_dir * ro,
            ]
            for cj in range(5):
                pts[ri, cj] = ring[cj]
                uvs[ri, cj] = (cj / 4.0, u)
        mesh._append_grid(pts, uvs, mat_slot)


def build_scyvoi_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # 1. `msh_scyvoi_salamander_goad` — iron-pronged bronze-ringed salamander handling pole
    m_goad = NativePropMesh()
    # Charred ashwood shaft (-0.68 .. 0.96) + wrapped leather grip
    m_goad.add_lathe([(-0.68, 0.004), (-0.62, 0.015), (-0.22, 0.016), (0.28, 0.017), (0.96, 0.016)], n_seg=14, mat_slot=0)
    m_goad.add_lathe([(-0.14, 0.0185), (0.16, 0.0190)], n_seg=14, mat_slot=3)
    # Bronze tamga socket & jingling collar rings
    m_goad.add_lathe([(-0.69, 0.002), (-0.63, 0.018), (-0.58, 0.017)], n_seg=14, mat_slot=1)
    m_goad.add_lathe([(0.94, 0.017), (0.99, 0.025), (1.03, 0.021), (1.07, 0.027), (1.12, 0.020)], n_seg=16, mat_slot=1)
    # Central forged iron goad spike + twin curved salamander-jaw handling prongs
    m_goad.add_blade([(1.10, 0.0, 0.030, 0.009), (1.22, 0.0, 0.022, 0.007), (1.36, 0.0, 0.010, 0.004), (1.44, 0.0, 0.002, 0.001)], mat_slot=2)
    for sgn in (1.0, -1.0):
        m_goad.add_blade([
            (1.06, sgn * 0.016, 0.018, 0.006),
            (1.13, sgn * 0.056, 0.016, 0.005),
            (1.20, sgn * 0.082, 0.013, 0.004),
            (1.26, sgn * 0.068, 0.006, 0.002),
        ], mat_slot=2)
    props.append(export_native_prop_glb(
        "msh_scyvoi_salamander_goad",
        m_goad,
        [
            {"color": "#3d2b1e", "metallic": 0.0, "roughness": 0.72},
            {"color": "#c6893a", "metallic": 0.90, "roughness": 0.28, "relief": "watered_fluted"},
            {"color": "#42464d", "metallic": 0.88, "roughness": 0.38, "relief": "watered_fluted"},
            {"color": "#6d5a43", "metallic": 0.0, "roughness": 0.58, "pattern": "scyvoi/salamander-dun", "relief": "salamander_scute"},
        ],
        {
            "label": "Borunsa Salamander Handling Goad",
            "slot": "hand",
            "hand": "R",
            "grip": "fist",
            "kind": "spear",
            "support": [0.0, 0.24, 0.0, 0.0, 0.82, 0.0],
            "people": "scyvoi",
            "culture_label": "Scyvoi (Borunsa)",
            "subset": "Borunsa Arms",
        },
    ))

    # 2. `msh_scyvoi_horn_bow` — recurved composite horn-and-sinew steppe bow (`both: True`)
    m_bow = NativePropMesh()
    # Reflex-recurved Turko-Mongol / Scythian composite profile: grip at y=0, limbs sweep forward (+Z) then recurve back (-Z) to siyahs
    limb_stations = []
    for k_s in range(25):
        u = (k_s / 24.0) * 2.0 - 1.0  # -1 .. +1
        au = abs(u)
        yv = u * 0.64
        # Classic M-shaped double-curve steppe bow profile
        zc = 0.012 - 0.072 * math.sin(au * math.pi * 0.88) - 0.045 * (max(0.0, (au - 0.72) / 0.28) ** 1.6)
        wz = 0.032 * (1.0 - 0.42 * (au ** 1.5))
        tx = 0.014 * (1.0 - 0.35 * au)
        limb_stations.append((yv, zc, wz, tx))
    m_bow.add_blade(limb_stations, mat_slot=0)
    # Wrapped crimson leather riser grip + bone siyah ear-plates + taut sinew string
    m_bow.add_lathe([(-0.09, 0.019), (0.0, 0.021), (0.09, 0.019)], n_seg=12, offset=(0.0, 0.0, 0.010), mat_slot=1)
    for sgn in (-1.0, 1.0):
        m_bow.add_blade([
            (sgn * 0.54, -0.056, 0.022, 0.010),
            (sgn * 0.61, -0.088, 0.018, 0.008),
            (sgn * 0.66, -0.112, 0.012, 0.006),
        ], mat_slot=2)
    m_bow.add_lathe([(-0.62, 0.0022), (0.62, 0.0022)], n_seg=6, offset=(0.0, 0.0, -0.105), mat_slot=2)
    props.append(export_native_prop_glb(
        "msh_scyvoi_horn_bow",
        m_bow,
        [
            {"color": "#2b221c", "metallic": 0.08, "roughness": 0.42, "pattern": "scyvoi/fire-bloom", "pat_mix": 0.40},
            {"color": "#96141c", "metallic": 0.0, "roughness": 0.56},
            {"color": "#dfd4be", "metallic": 0.0, "roughness": 0.46},
        ],
        {
            "label": "Borunsa Composite Horn-and-Sinew Bow",
            "slot": "hand",
            "hand": "R",
            "grip": "fist",
            "both": True,
            "kind": "bow",
            "support": [0.0, 0.14, 0.0, 0.0, 0.34, 0.0],
            "string": [0.0, 0.62, -0.105, 0.0, -0.62, -0.105],
            "arrow": "arrow",
            "arrow_arm": 1.65,
            "people": "scyvoi",
            "culture_label": "Scyvoi (Borunsa)",
            "subset": "Borunsa Arms",
        },
    ))

    # 3. `msh_scyvoi_steppe_sabre` — curved Borunsa steppe sabre with bronze tamga crossguard
    m_sabre = NativePropMesh()
    # Cant-angled horn/shagreen steppe grip + bronze bird/salamander pommel
    m_sabre.add_lathe([(-0.13, 0.014, 0.019), (-0.06, 0.013, 0.017), (0.05, 0.014, 0.019)], n_seg=12, mat_slot=2)
    m_sabre.add_lathe([(-0.16, 0.005, 0.006), (-0.14, 0.019, 0.025), (-0.12, 0.015, 0.020)], n_seg=12, offset=(0.0, 0.0, -0.008), mat_slot=1)
    # Bronze tamga quillon crossguard + diamond langets
    m_sabre.add_box((0.0, 0.062, 0.0), (0.013, 0.012, 0.076), mat_slot=1)
    m_sabre.add_box((0.0, 0.065, 0.0), (0.016, 0.028, 0.020), mat_slot=1)
    # Curved watered-steel kilij/sabre blade with widened yelman tip
    sabre_stations = []
    for k_b in range(18):
        u = k_b / 17.0
        yv = 0.075 + u * 0.805
        zc = -0.058 * (u ** 2.15)
        yelman = 0.010 * math.exp(-(((u - 0.78) / 0.14) ** 2))
        wz = (0.036 * (1.0 - 0.22 * u) + yelman) * (1.0 - (max(0.0, (u - 0.90) / 0.10) ** 1.6))
        wz = max(0.002, wz)
        tx = max(0.0008, 0.0048 * (1.0 - 0.65 * u))
        sabre_stations.append((yv, zc, wz, tx))
    m_sabre.add_blade(sabre_stations, mat_slot=0)
    props.append(export_native_prop_glb(
        "msh_scyvoi_steppe_sabre",
        m_sabre,
        [
            {"color": "#b4bac2", "metallic": 0.94, "roughness": 0.24, "relief": "watered_fluted"},
            {"color": "#c98c38", "metallic": 0.91, "roughness": 0.28},
            {"color": "#281d19", "metallic": 0.0, "roughness": 0.55, "pattern": "scyvoi/salamander-dun"},
        ],
        {
            "label": "Borunsa Curved Steppe Sabre",
            "slot": "hand",
            "hand": "R",
            "grip": "fist",
            "kind": "sword",
            "blade": [0.09, 0.88],
            "people": "scyvoi",
            "culture_label": "Scyvoi (Borunsa)",
            "subset": "Borunsa Arms",
        },
    ))

    # 4. `msh_scyvoi_ebon_mace` — flanged dark `Fort Ebon` salvage-steel mace
    m_mace = NativePropMesh()
    m_mace.add_lathe([(-0.18, 0.020), (-0.15, 0.015), (0.14, 0.015), (0.42, 0.016)], n_seg=10, mat_slot=1)
    m_mace.add_lathe([(-0.12, 0.0175), (0.12, 0.0175)], n_seg=12, mat_slot=2)
    m_mace.add_lathe([(0.40, 0.018), (0.44, 0.026), (0.64, 0.026), (0.67, 0.016), (0.73, 0.002)], n_seg=12, mat_slot=0)
    m_mace.add_lathe([(0.41, 0.024), (0.44, 0.024)], n_seg=14, mat_slot=3)
    m_mace.add_lathe([(0.63, 0.024), (0.66, 0.024)], n_seg=14, mat_slot=3)
    _add_radial_flanges(m_mace, y_bot=0.44, y_top=0.64, r_inner=0.022, r_outer=0.068, thick=0.009, n_flanges=6, mat_slot=0)
    props.append(export_native_prop_glb(
        "msh_scyvoi_ebon_mace",
        m_mace,
        [
            {"color": "#2c3038", "metallic": 0.90, "roughness": 0.32, "pattern": "scyvoi/ebon-salvage-lamellar", "pat_mix": 0.35, "relief": "watered_fluted"},
            {"color": "#3c4047", "metallic": 0.86, "roughness": 0.38},
            {"color": "#7a1b18", "metallic": 0.0, "roughness": 0.62},
            {"color": "#b87e34", "metallic": 0.90, "roughness": 0.28},
        ],
        {
            "label": "Fort Ebon Flanged Salvage-Steel Mace",
            "slot": "hand",
            "hand": "R",
            "grip": "fist",
            "kind": "mace",
            "support": [0.0, -0.10, 0.0, 0.0, 0.34, 0.0],
            "people": "scyvoi",
            "culture_label": "Scyvoi (Borunsa)",
            "subset": "Borunsa Arms",
        },
    ))

    # 5. `msh_scyvoi_fire_lance` — long socketed bronze-and-iron steppe fire-lance with naphtha pot collar & crimson horsehair tuft
    m_lance = NativePropMesh()
    # Long iron-shod steppe lance shaft (-0.72 .. 1.34)
    m_lance.add_lathe([(-0.74, 0.003), (-0.66, 0.017), (-0.60, 0.015), (0.35, 0.017), (1.16, 0.015)], n_seg=14, mat_slot=0)
    # Flared crimson horsehair tugh tassel below head
    m_lance.add_lathe([(1.06, 0.044), (1.12, 0.036), (1.17, 0.022)], n_seg=16, mat_slot=2)
    # Perforated bronze-and-ceramic naphtha fire-pot collar + glowing ember ring
    m_lance.add_lathe([(1.16, 0.020), (1.20, 0.042), (1.27, 0.046), (1.32, 0.036), (1.35, 0.022)], n_seg=16, mat_slot=1)
    m_lance.add_lathe([(1.28, 0.047), (1.31, 0.044)], n_seg=16, mat_slot=4)
    # Broad leaf-shaped socketed steel lancehead
    m_lance.add_blade([
        (1.34, 0.0, 0.022, 0.011),
        (1.42, 0.0, 0.052, 0.010),
        (1.54, 0.0, 0.040, 0.008),
        (1.66, 0.0, 0.020, 0.005),
        (1.74, 0.0, 0.002, 0.001),
    ], mat_slot=3)
    props.append(export_native_prop_glb(
        "msh_scyvoi_fire_lance",
        m_lance,
        [
            {"color": "#38261b", "metallic": 0.0, "roughness": 0.68},
            {"color": "#c48434", "metallic": 0.88, "roughness": 0.30, "relief": "cuneiform_scale"},
            {"color": "#a81618", "metallic": 0.0, "roughness": 0.78, "relief": "pleated_hakama"},
            {"color": "#9ca3ad", "metallic": 0.93, "roughness": 0.26, "relief": "watered_fluted"},
            {"color": "#ff6418", "metallic": 0.10, "roughness": 0.35, "emissive": "#ff5814", "emissive_energy": 1.85},
        ],
        {
            "label": "Borunsa Naphtha-Collar Steppe Fire-Lance",
            "slot": "hand",
            "hand": "R",
            "grip": "fist",
            "kind": "spear",
            "blade": [1.34, 1.74],
            "support": [0.0, 0.28, 0.0, 0.0, 0.96, 0.0],
            "people": "scyvoi",
            "culture_label": "Scyvoi (Borunsa)",
            "subset": "Borunsa Arms",
        },
    ))

    # 6. `msh_scyvoi_salamander_kalkan` — domed salamander-scute & bronze boss round shield facing `+X`
    m_skalk = NativePropMesh()
    m_skalk.add_shield_dish(
        radius_y=0.33, radius_z=0.33, dome_x=0.062, thick=0.014,
        n_rings=8, n_seg=32, center=(0.046, 0.0, 0.0), mat_front=0, mat_rim=1,
    )
    # Central bronze umbo dome facing +X + 4 cardinal bronze bosses + inner leather grip handle
    m_skalk.add_shield_dish(
        radius_y=0.088, radius_z=0.088, dome_x=0.036, thick=0.008,
        n_rings=5, n_seg=20, center=(0.108, 0.0, 0.0), mat_front=1, mat_rim=1,
    )
    for ang_b in (0.0, 0.5 * math.pi, math.pi, 1.5 * math.pi):
        by, bz = 0.20 * math.cos(ang_b), 0.20 * math.sin(ang_b)
        m_skalk.add_shield_dish(
            radius_y=0.026, radius_z=0.026, dome_x=0.012, thick=0.005,
            n_rings=3, n_seg=12, center=(0.092, by, bz), mat_front=1, mat_rim=1,
        )
    m_skalk.add_lathe([(-0.075, 0.012), (0.075, 0.012)], n_seg=10, offset=(0.012, 0.0, 0.0), mat_slot=2)
    props.append(export_native_prop_glb(
        "msh_scyvoi_salamander_kalkan",
        m_skalk,
        [
            {"color": "#7b4e34", "metallic": 0.14, "roughness": 0.50, "pattern": "scyvoi/medallion-salamander", "pat_mix": 0.78, "relief": "salamander_scute"},
            {"color": "#cc903c", "metallic": 0.91, "roughness": 0.27, "relief": "watered_fluted"},
            {"color": "#382419", "metallic": 0.0, "roughness": 0.68},
        ],
        {
            "label": "Borunsa Salamander-Scute & Bronze Kalkan",
            "slot": "shield",
            "hand": "L",
            "grip": "fist",
            "low_turn": 90,
            "kind": "shield",
            "pattern": "scyvoi/medallion-salamander",
            "people": "scyvoi",
            "culture_label": "Scyvoi (Borunsa)",
            "subset": "Borunsa Shields",
        },
    ))

    # 7. `msh_scyvoi_wicker_kalkan` — spiral cane-and-wool steppe kalkan with iron boss facing `+X`
    m_wkalk = NativePropMesh()
    m_wkalk.add_shield_dish(
        radius_y=0.31, radius_z=0.31, dome_x=0.056, thick=0.013,
        n_rings=8, n_seg=32, center=(0.045, 0.0, 0.0), mat_front=0, mat_rim=2,
    )
    m_wkalk.add_shield_dish(
        radius_y=0.082, radius_z=0.082, dome_x=0.034, thick=0.008,
        n_rings=5, n_seg=20, center=(0.102, 0.0, 0.0), mat_front=1, mat_rim=1,
    )
    for k_st in range(6):
        ang_b = k_st * (math.pi / 3.0)
        by, bz = 0.185 * math.cos(ang_b), 0.185 * math.sin(ang_b)
        m_wkalk.add_shield_dish(
            radius_y=0.022, radius_z=0.022, dome_x=0.010, thick=0.005,
            n_rings=3, n_seg=10, center=(0.088, by, bz), mat_front=1, mat_rim=1,
        )
    m_wkalk.add_lathe([(-0.072, 0.012), (0.072, 0.012)], n_seg=10, offset=(0.012, 0.0, 0.0), mat_slot=2)
    props.append(export_native_prop_glb(
        "msh_scyvoi_wicker_kalkan",
        m_wkalk,
        [
            {"color": "#b89054", "metallic": 0.08, "roughness": 0.62, "pattern": "scyvoi/medallion-blades", "pat_mix": 0.78},
            {"color": "#3d424a", "metallic": 0.89, "roughness": 0.33, "relief": "watered_fluted"},
            {"color": "#8c1e18", "metallic": 0.0, "roughness": 0.74},
        ],
        {
            "label": "Borunsa Spiral Cane-and-Wool Kalkan",
            "slot": "shield",
            "hand": "L",
            "grip": "fist",
            "low_turn": 90,
            "kind": "shield",
            "pattern": "scyvoi/medallion-blades",
            "people": "scyvoi",
            "culture_label": "Scyvoi (Borunsa)",
            "subset": "Borunsa Shields",
        },
    ))

    return props


# ===========================================================================================================
# 4. ALL 12 SYMMETRIC M+F BORUNSA TIERS (`72` MALE + `72` FEMALE = `144` GARMENTS)
# ===========================================================================================================
SCYVOI_TIERS = [
    ["kraal_felt_herder",         0.13],
    ["fire_season_outrider",      0.12],
    ["salamander_wrangler",       0.11],
    ["applique_tent_weaver",      0.09],
    ["demir_kiln_smelter",        0.08],
    ["gol_trigon_horse_archer",   0.10],
    ["baelu_redoubt_warden",      0.09],
    ["chariot_fire_lancer",       0.08],
    ["sinsun_drum_gladiator",     0.06],
    ["fort_ebon_iron_cataphract", 0.06],
    ["ember_oracle_kam",          0.04],
    ["borunsa_vardo_khan",        0.04],
]

SCYVOI_TIER_LABELS = {
    "kraal_felt_herder":         "Iki-Su Kraal Felt Herder",
    "fire_season_outrider":      "Fire-Season Steppe Outrider",
    "salamander_wrangler":       "Crater-Salamander Wrangler",
    "applique_tent_weaver":      "Borunsa Appliqué Pavilion Weaver",
    "demir_kiln_smelter":        "Demir-Borunsa Salvage Kiln Smelter",
    "gol_trigon_horse_archer":   "Göl-Borunsa Trigon Horse-Archer",
    "baelu_redoubt_warden":      "Baelu Fire-Redoubt Warden",
    "chariot_fire_lancer":       "Borunsa Chariot Fire-Lancer",
    "sinsun_drum_gladiator":     "Sinsun-Uch Drum Arena Veteran",
    "fort_ebon_iron_cataphract": "Fort Ebon Salvage-Steel Cataphract",
    "ember_oracle_kam":          "Borunsa Ember-Oracle Kam Shaman",
    "borunsa_vardo_khan":        "Borunsa Chief's Vardo Khagan",
}


def build_scyvoi_for_sex(sex: str) -> List[Dict[str, Any]]:
    """Build all 72 `scv_{m|f}_*` pieces across all 12 Borunsa tiers for the currently loaded `BODY_ID`."""
    entries: List[Dict[str, Any]] = []
    a_h, b_h, up_h, bk_h, lf_h, _, f_ey, _, _, _ = head_landmarks_exact()
    fwd_h = -bk_h
    rgt_h = -lf_h
    h_span = max(0.16, float(b_h[2] - a_h[2]))

    p_bronze = P("scv_tamga_bronze", 0.03, fabric="metal.bronze")
    p_mirror = P("scv_mirror_bronze", 0.01, fabric="metal.gold")
    p_gilt   = P("scv_gilt_gold", 0.02, fabric="metal.gold")
    p_iron   = P("scv_ebon_steel", 0.04, fabric="metal.iron")
    p_ebon   = P("scv_ebon_dark", 0.03, fabric="metal.steel.hammered")
    p_copper = P("scv_slag_copper", 0.03, fabric="metal.copper.mantra")
    p_char_l = leathery(P("scv_char_leather", 0.05, fabric="leather.cuir_bouilli"))
    p_sadd_l = leathery(P("saddle", 0.05, fabric="leather.polished"))
    p_soot_f = P("scv_soot_felt", 0.04, fabric="cloth.felt.boiled")

    # =======================================================================================================
    # TIER 1: `kraal_felt_herder` (0.13)
    # =======================================================================================================
    # head: `felt_kalpak` (`covers_hair=False` — high-seated white/soot split-cuff felt kalpak with `felt-scroll`)
    p_t1_kalpak = P("scv_bleached_felt", 0.03, [
        B("bottom", 0.0, 0.28, "scv_felt_scroll", "scv_soot_felt", "scv_bleached_felt", 0.14),
    ], fabric="cloth.felt.boiled")
    kal_crown = _spherical_skull_dome(f"scv_{sex}_felt_kalpak_crown", p_t1_kalpak, f_brow=0.72, f_low=0.42, ease=0.0175, crown_lift=0.018)
    _tag_pbr(kal_crown, pattern="scyvoi/felt-scroll", pat_albedo_mix=0.48)
    kal_cuff = crown_band(f"scv_{sex}_felt_kalpak_cuff", p_soot_f, f0=0.62, f1=0.80, ease=0.021, flare=0.015, rows=5, n=40)
    # Split V-notches on lateral cuff brims
    angs_k = np.linspace(0.0, 2.0 * math.pi, 40, endpoint=False)
    for ri in range(2):
        kal_cuff.P[ri, :, 2] -= 0.012 * (1.0 - ri * 0.5) * (np.abs(np.sin(angs_k)) ** 6.0)
    entries.append(_scv_compile(f"scv_{sex}_felt_kalpak", "Iki-Su Split-Brim Felt Kalpak", "head",
                                [kal_crown, kal_cuff], covers_hair=False))

    # torso: `kraal_deel` (`scyvoi/borunsa-tamga-felt` + `scyvoi/kilim-cold-flame` hem)
    p_t1_deel = P("scv_bleached_felt", 0.04, [
        B("bottom", 0.0, 0.20, "scv_cold_flame", "scv_madder", "scv_bleached_felt", 0.16),
        B("top", 0.0, 0.06, "solid", "scv_madder"),
    ], [PN(0.22, 0.88, "scv_tamga_felt", "scv_madder", "scv_bleached_felt", 0.20)], fabric="cloth.felt.boiled")
    t1_coat = torso_tube(f"scv_{sex}_kraal_deel_coat", core.KNEE - 0.032, core.TOP - 0.004, ease=0.024,
                         paint=p_t1_deel, n=48, hang_from=core.WAIST - 0.02, flare=0.068 if sex == "f" else 0.056, rows=22)
    _tag_pbr(t1_coat, pattern="scyvoi/borunsa-tamga-felt", pat_albedo_mix=0.52)
    t1_slv = _scv_sleeves(f"scv_{sex}_kraal_deel", p_t1_deel)
    _tag_pbr(t1_slv, pattern="scyvoi/felt-scroll", pat_albedo_mix=0.38)
    _pre_expand_trunk_for_sleeves(t1_coat, t1_slv)
    p_t1_hem = P("scv_madder", 0.03, [], [PN(0.0, 1.0, "scv_cold_flame", "scv_saffron", "scv_madder", 0.16)], fabric=WOOL)
    t1_lapel = _proud_shawl(f"scv_{sex}_kraal_deel_lapel", 0.108, p_t1_hem, [t1_coat], drop=0.084)
    _tag_pbr(t1_lapel, pattern="scyvoi/kilim-cold-flame", pat_albedo_mix=0.65)
    t1_belt = _proud_belt(f"scv_{sex}_kraal_deel_belt", core.WAIST - 0.042, core.WAIST + 0.026, p_sadd_l, [t1_coat, t1_lapel])
    t1_bkl = _centerline_disc(f"scv_{sex}_kraal_deel_buckle", float(t1_belt.P[:, :, 2].mean()), 0.021, p_bronze, [t1_belt])
    _tag_pbr(t1_bkl, metallic=0.90, roughness=0.28)
    entries.append(_scv_compile(f"scv_{sex}_kraal_deel", "Borunsa Tamga-Felt Crossover Deel", "torso",
                                [t1_coat, stand_collar(f"scv_{sex}_kraal_deel", p_t1_hem, high=0.028), *t1_slv, t1_lapel, t1_belt, t1_bkl]))

    # gloves: `herder_wraps`
    p_t1_wrp = P("scv_salamander_dun", 0.04, [B("top", 0.0, 0.18, "scv_cold_flame", "scv_madder", "scv_bleached_felt", 0.10)], fabric="cloth.felt")
    t1_glv = _scv_cuff_wraps(f"scv_{sex}_herder_wraps", p_t1_wrp, f0=0.46, f1=0.95)
    _tag_pbr(t1_glv, pattern="scyvoi/felt-scroll", pat_albedo_mix=0.35)
    entries.append(_scv_compile(f"scv_{sex}_herder_wraps", "Felt-and-Rawhide Herder Wraps", "gloves", t1_glv))

    # legs: `steppe_shalwar` (`legged=True`)
    p_t1_leg = P("scv_soot_felt", 0.05, fabric=WOOL)
    entries.append(_scv_compile(f"scv_{sex}_steppe_shalwar", "Wool Steppe Riding Shalwar", "legs",
                                _scv_trousers(f"scv_{sex}_steppe_shalwar", p_t1_leg, bag=0.010), legged=True))

    # feet: `upturned_etik`
    p_t1_boot = P("scv_madder", 0.04, [B("top", 0.0, 0.14, "scv_felt_scroll", "scv_bleached_felt", "scv_madder", 0.10)], fabric="leather.buckskin")
    t1_ft = _scv_boots(f"scv_{sex}_upturned_etik", p_char_l, p_t1_boot, cuff_paint=p_t1_kalpak, upturned_etik_paint=p_t1_boot)
    entries.append(_scv_compile(f"scv_{sex}_upturned_etik", "Upturned Leather Kraal Etik Boots", "feet", t1_ft))

    # back: `kumis_flask`
    t1_pad, t1_anc = _dorsal_pad(f"scv_{sex}_kumis_flask", p_sadd_l, size=(0.17, 0.040, 0.21), host_torso=t1_coat)
    t1_flask, t1_fc = _mount_blob_on_pad(f"scv_{sex}_kumis_flask_body", t1_anc, dz=-0.015, dx=0.0, size=(0.15, 0.095, 0.22), paint=p_sadd_l)
    _tag_pbr(t1_flask, pattern="scyvoi/borunsa-tamga-felt", pat_albedo_mix=0.35)
    t1_neck = tube(f"scv_{sex}_kumis_flask_neck", [t1_fc + np.array([0.0, 0.0, 0.09]), t1_fc + np.array([0.0, 0.01, 0.15])],
                   [0.024, 0.018], p_bronze, n=10, rigid_joint="Spine2")
    entries.append(_scv_compile(f"scv_{sex}_kumis_flask", "Stitched Horsehide Kumis Flask", "back",
                                _lock_dorsal([*t1_pad, t1_flask, t1_neck])))

    # =======================================================================================================
    # TIER 2: `fire_season_outrider` (0.12)
    # =======================================================================================================
    # head: `cinder_kalpak` (`covers_hair=True, covers_face=True` cinder-veil!)
    p_t2_cap = P("scv_soot_felt", 0.04, [B("bottom", 0.0, 0.22, "scv_fire_bloom", "scv_fire_ochre", "scv_soot_felt", 0.14)], fabric="cloth.felt.boiled")
    t2_dome = _spherical_skull_dome(f"scv_{sex}_cinder_kalpak_dome", p_t2_cap, f_brow=0.63, f_low=-0.10, ease=0.0175)
    _tag_pbr(t2_dome, pattern="scyvoi/fire-bloom", pat_albedo_mix=0.45)
    p_t2_veil = P("scv_ember_red", 0.04, [], [PN(0.0, 1.0, "scv_fire_bloom", "scv_fire_ochre", "scv_ember_red", 0.18)], fabric=COTTON)
    t2_veil = _nose_safe_veil_or_mask(f"scv_{sex}_cinder_kalpak_veil", p_t2_veil, f_top=max(float(f_ey) - 0.04, 0.42), f_bot=-0.14, span_pi=0.58)
    _tag_pbr(t2_veil, pattern="scyvoi/fire-bloom", pat_albedo_mix=0.52)
    t2_brow = crown_band(f"scv_{sex}_cinder_kalpak_brow", p_bronze, f0=0.62, f1=0.68, ease=0.021, flare=0.004, rows=4, n=40)
    entries.append(_scv_compile(f"scv_{sex}_cinder_kalpak", "Soot-Felt Cinder-Veil Outrider Kalpak", "head",
                                [t2_dome, t2_veil, t2_brow], covers_hair=True, covers_face=True))

    # torso: `outrider_kaftan` (`scyvoi/fire-bloom`)
    p_t2_kaf = leathery(P("scv_char_leather", 0.04, [
        B("bottom", 0.0, 0.18, "scv_fire_bloom", "scv_fire_ochre", "scv_char_leather", 0.16),
    ], [PN(0.20, 0.88, "scv_fire_bloom", "scv_ember_red", "scv_char_leather", 0.22)], fabric="leather.polished"))
    t2_coat = torso_tube(f"scv_{sex}_outrider_kaftan_coat", core.KNEE + 0.020, core.TOP - 0.004, ease=0.024,
                         paint=p_t2_kaf, n=48, hang_from=core.WAIST - 0.02, flare=0.056, rows=20)
    _tag_pbr(t2_coat, pattern="scyvoi/fire-bloom", pat_albedo_mix=0.58, roughness=0.50)
    t2_slv = _scv_sleeves(f"scv_{sex}_outrider_kaftan", p_t2_kaf)
    _tag_pbr(t2_slv, pattern="scyvoi/fire-bloom", pat_albedo_mix=0.42)
    _pre_expand_trunk_for_sleeves(t2_coat, t2_slv)
    t2_baldric = _proud_crossed_sash(f"scv_{sex}_outrider_kaftan_baldric", p_sadd_l, [t2_coat], width=0.048)
    t2_belt = _proud_belt(f"scv_{sex}_outrider_kaftan_belt", core.WAIST - 0.044, core.WAIST + 0.024, p_sadd_l, [t2_coat, t2_baldric])
    t2_bkl = _centerline_disc(f"scv_{sex}_outrider_kaftan_buckle", float(t2_belt.P[:, :, 2].mean()), 0.020, p_bronze, [t2_belt])
    entries.append(_scv_compile(f"scv_{sex}_outrider_kaftan", "Oiled Char-Leather Fire-Bloom Riding Kaftan", "torso",
                                [t2_coat, stand_collar(f"scv_{sex}_outrider_kaftan", p_t2_veil, high=0.030), *t2_slv, t2_baldric, t2_belt, t2_bkl]))

    # gloves: `riding_cuffs`
    t2_glv = _scv_sealed_gloves(f"scv_{sex}_riding_cuffs", p_char_l, p_sadd_l)
    _tag_pbr(t2_glv, pattern="scyvoi/fire-bloom", pat_albedo_mix=0.35)
    entries.append(_scv_compile(f"scv_{sex}_riding_cuffs", "Oiled Leather Outrider Riding Cuffs", "gloves", t2_glv))

    # legs: `leather_chaps` (`legged=True`)
    p_t2_chaps = leathery(P("scv_char_leather", 0.05, [B("bottom", 0.0, 0.14, "solid", "scv_fire_ochre")], fabric="leather.cuir_bouilli"))
    t2_legs = _scv_trousers(f"scv_{sex}_leather_chaps", p_t2_chaps, ease=0.013, bag=0.005)
    _tag_pbr(t2_legs, roughness=0.52)
    entries.append(_scv_compile(f"scv_{sex}_leather_chaps", "Oiled Steppe Leather Riding Chaps", "legs", t2_legs, legged=True))

    # feet: `stirrup_boots`
    t2_ft = _scv_boots(f"scv_{sex}_stirrup_boots", p_ebon, p_char_l, cuff_paint=p_bronze, top=0.40)
    entries.append(_scv_compile(f"scv_{sex}_stirrup_boots", "Iron-Heel Steppe Stirrup Boots", "feet", t2_ft))

    # back: `gorytos_bowcase`
    t2_pad, t2_anc = _dorsal_pad(f"scv_{sex}_gorytos_bowcase", p_char_l, size=(0.19, 0.042, 0.24), host_torso=t2_coat)
    t2_case, t2_cc = _dorsal_box(f"scv_{sex}_gorytos_case", t2_anc, dz=-0.01, dx=0.02, width=0.15, height=0.32, depth=0.068, paint=p_t2_kaf)
    _tag_pbr(t2_case, pattern="scyvoi/fire-bloom", pat_albedo_mix=0.68)
    t2_arrows = [
        tube(f"scv_{sex}_gorytos_arr_{ka}",
             [t2_cc + np.array([-0.03 + 0.03 * ka, 0.0, 0.14]), t2_cc + np.array([-0.04 + 0.035 * ka, 0.01, 0.28])],
             [0.006, 0.010], P("scv_horsehair_red", 0.03, fabric=WOOL), n=8, rigid_joint="Spine2")
        for ka in range(3)
    ]
    entries.append(_scv_compile(f"scv_{sex}_gorytos_bowcase", "Scythian Embossed Gorytos Bow-and-Arrow Case", "back",
                                _lock_dorsal([*t2_pad, t2_case, *t2_arrows])))

    # =======================================================================================================
    # TIER 3: `salamander_wrangler` (0.11)
    # =======================================================================================================
    p_t3_scute = leathery(P("scv_salamander_dun", 0.04, [], [
        PN(0.0, 1.0, "scv_salamander_dun_p", "scv_salamander_ash", "scv_salamander_dun", 0.20),
    ], fabric="skin.reptile.scutes"))

    # head: `scute_cap` (`covers_hair=False`, `scyvoi/salamander-dun`, `relief: "salamander_scute"`)
    t3_cap = _spherical_skull_dome(f"scv_{sex}_scute_cap_dome", p_t3_scute, f_brow=0.68, f_low=0.18, ease=0.0175, crown_lift=0.017)
    _tag_pbr(t3_cap, pattern="scyvoi/salamander-dun", relief="salamander_scute", pat_albedo_mix=0.68, roughness=0.48)
    t3_rim = crown_band(f"scv_{sex}_scute_cap_rim", p_bronze, f0=0.65, f1=0.72, ease=0.0205, flare=0.005, rows=4, n=40)
    entries.append(_scv_compile(f"scv_{sex}_scute_cap", "Heat-Cured Salamander-Scute Skullcap", "head",
                                [t3_cap, t3_rim], covers_hair=False))

    # torso: `wrangler_jerkin` (`scyvoi/salamander-dun`, `relief: "salamander_scute"`)
    p_t3_shirt = P("scv_saffron", 0.04, fabric=COTTON)
    t3_jerkin = torso_tube(f"scv_{sex}_wrangler_jerkin_body", core.WAIST - 0.056, core.TOP - 0.004,
                           ease=0.025, paint=p_t3_scute, n=48, rows=18)
    _tag_pbr(t3_jerkin, pattern="scyvoi/salamander-dun", relief="salamander_scute", pat_albedo_mix=0.70, roughness=0.48)
    t3_slv = _scv_sleeves(f"scv_{sex}_wrangler_jerkin", p_t3_shirt)
    _pre_expand_trunk_for_sleeves(t3_jerkin, t3_slv)
    t3_shawl = _proud_shawl(f"scv_{sex}_wrangler_jerkin_yoke", 0.114, p_t3_scute, [t3_jerkin], drop=0.086)
    _tag_pbr(t3_shawl, pattern="scyvoi/salamander-dun", relief="salamander_scute", pat_albedo_mix=0.68)
    t3_belt = _proud_belt(f"scv_{sex}_wrangler_jerkin_belt", core.WAIST - 0.048, core.WAIST + 0.022, p_char_l, [t3_jerkin])
    t3_drings = [
        _centerline_disc(f"scv_{sex}_wrangler_dring_{kd}", float(t3_belt.P[:, :, 2].mean()), 0.017, p_iron, [t3_belt], x_off=xo)
        for kd, xo in enumerate((-0.055, 0.0, 0.055))
    ]
    entries.append(_scv_compile(f"scv_{sex}_wrangler_jerkin", "Heat-Proof Salamander-Scute Wrangler Jerkin", "torso",
                                [t3_jerkin, stand_collar(f"scv_{sex}_wrangler_jerkin", p_t3_shirt, high=0.026), *t3_slv, t3_shawl, t3_belt, *t3_drings]))

    # gloves: `asbestos_hide_gauntlets`
    p_t3_asb = leathery(P("scv_asbestos_pale", 0.04, fabric="leather.foundry.pigskin"))
    t3_glv = _scv_sealed_gloves(f"scv_{sex}_asbestos_hide_gauntlets", p_t3_scute, p_t3_asb, f0=0.28, ease=0.0160)
    _tag_pbr(t3_glv[0:2], pattern="scyvoi/salamander-dun", relief="salamander_scute", pat_albedo_mix=0.60)
    entries.append(_scv_compile(f"scv_{sex}_asbestos_hide_gauntlets", "Mineral-Tanned Asbestos & Scute Handling Gauntlets", "gloves", t3_glv))

    # legs: `scute_chaps` (`legged=True`)
    t3_legs = _scv_trousers(f"scv_{sex}_scute_chaps", p_t3_scute, ease=0.013, bag=0.005)
    _tag_pbr(t3_legs, pattern="scyvoi/salamander-dun", relief="salamander_scute", pat_albedo_mix=0.65, roughness=0.50)
    entries.append(_scv_compile(f"scv_{sex}_scute_chaps", "Salamander-Scute Heat-Shield Chaps", "legs", t3_legs, legged=True))

    # feet: `ash_boots`
    t3_ft = _scv_boots(f"scv_{sex}_ash_boots", p_ebon, p_t3_scute, cuff_paint=p_t3_asb, top=0.38)
    _tag_pbr(t3_ft, pattern="scyvoi/salamander-dun", relief="salamander_scute", pat_albedo_mix=0.45)
    entries.append(_scv_compile(f"scv_{sex}_ash_boots", "Heavy Ash-Bed Salamander Wrangler Boots", "feet", t3_ft))

    # back: `chain_pitch_harness`
    t3_pad, t3_anc = _dorsal_pad(f"scv_{sex}_chain_pitch_harness", p_t3_scute, size=(0.20, 0.042, 0.24), host_torso=t3_jerkin)
    _tag_pbr(t3_pad, pattern="scyvoi/salamander-dun", relief="salamander_scute")
    t3_pot, _ = _mount_blob_on_pad(f"scv_{sex}_pitch_pot", t3_anc, dz=-0.03, dx=-0.045, size=(0.12, 0.09, 0.16),
                                   paint=P("terracotta", 0.04, fabric="leather.cuir_bouilli"))
    t3_coil = rosette(f"scv_{sex}_tether_coil", t3_anc + np.array([0.048, 0.020, 0.025]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                      radius=0.068, paint=p_iron, n=16, thick=0.026, rigid_joint="Spine2")
    entries.append(_scv_compile(f"scv_{sex}_chain_pitch_harness", "Iron Tether-Chain & Clay Pitch-Pot Harness", "back",
                                _lock_dorsal([*t3_pad, t3_pot, t3_coil])))

    # =======================================================================================================
    # TIER 4: `applique_tent_weaver` (0.09)
    # =======================================================================================================
    p_t4_app = P("scv_applique_blue", 0.03, [
        B("bottom", 0.0, 0.22, "scv_applique_roof", "scv_madder", "scv_saffron", 0.15),
    ], [PN(0.22, 0.90, "scv_applique_blue", "scv_bleached_felt", "scv_applique_blue", 0.22)], fabric="cloth.quilted")

    # head: `applique_toque` (`covers_hair=False`, `scyvoi/applique-blue`; `f` adds silver coin temple-chains)
    t4_toque = crown_band(f"scv_{sex}_applique_toque_band", p_t4_app, f0=0.63, f1=0.88, ease=0.0185, flare=0.010, rows=7, n=40)
    t4_top = _spherical_skull_dome(f"scv_{sex}_applique_toque_top", p_t4_app, f_brow=0.80, f_low=0.68, ease=0.0180, crown_lift=0.017)
    _tag_pbr([t4_toque, t4_top], pattern="scyvoi/applique-blue", pat_albedo_mix=0.70)
    t4_h_parts = [t4_top, t4_toque]
    if sex == "f":
        p_silv = P("silver", 0.02, fabric="metal.paktong.brushed")
        toq_pts = t4_toque.P.reshape(-1, 3)
        for sgn, tag in ((-1.0, "L"), (1.0, "R")):
            p_tm = _nearest_pt(toq_pts, a_h + up_h * (0.63 * h_span) + rgt_h * (sgn * 0.11) + fwd_h * 0.04)
            ch = tube(f"scv_f_applique_coin_{tag}", [p_tm, p_tm - up_h * 0.068 + fwd_h * 0.008], [0.005, 0.007], p_silv, n=8, rigid_joint="Head")
            _tag_pbr(ch, metallic=0.92, roughness=0.22)
            t4_h_parts.append(ch)
    entries.append(_scv_compile(f"scv_{sex}_applique_toque", "Quilted Indigo Appliqué Pillbox Toque", "head",
                                t4_h_parts, covers_hair=False))

    # torso: `applique_chuba` (`scyvoi/applique-blue` + bronze tamga pectoral)
    t4_coat = torso_tube(f"scv_{sex}_applique_chuba_coat", core.KNEE - 0.038, core.TOP - 0.004, ease=0.024,
                         paint=p_t4_app, n=48, hang_from=core.WAIST - 0.02, flare=0.072 if sex == "f" else 0.058, rows=22)
    _tag_pbr(t4_coat, pattern="scyvoi/applique-blue", pat_albedo_mix=0.68)
    t4_slv = _scv_sleeves(f"scv_{sex}_applique_chuba", p_t4_app)
    _tag_pbr(t4_slv, pattern="scyvoi/applique-blue.b", pat_albedo_mix=0.62)
    _pre_expand_trunk_for_sleeves(t4_coat, t4_slv)
    p_t4_sash = P("scv_saffron", 0.03, fabric="cloth.silk.slub")
    t4_shawl = _proud_shawl(f"scv_{sex}_applique_chuba_collar", 0.112, p_t4_app, [t4_coat], drop=0.086, scallop=0.012)
    _tag_pbr(t4_shawl, pattern="scyvoi/applique-roof", pat_albedo_mix=0.65)
    t4_belt = _proud_belt(f"scv_{sex}_applique_chuba_sash", core.WAIST - 0.046, core.WAIST + 0.030, p_t4_sash, [t4_coat, t4_shawl])
    z_pec4 = 0.60 * core.TOP + 0.40 * core.WAIST
    t4_pec = _centerline_disc(f"scv_{sex}_applique_tamga_pec", z_pec4, 0.030, p_bronze, [t4_coat, t4_shawl])
    _tag_pbr(t4_pec, metallic=0.92, roughness=0.24)
    entries.append(_scv_compile(f"scv_{sex}_applique_chuba", "Indigo-and-Madder Appliqué Chuba & Tamga Pectoral", "torso",
                                [t4_coat, stand_collar(f"scv_{sex}_applique_chuba", p_t4_sash, high=0.028), *t4_slv, t4_shawl, t4_belt, t4_pec]))

    # gloves: `weaver_bangles`
    t4_glv = _scv_cuff_wraps(f"scv_{sex}_weaver_bangles", p_t4_app, f0=0.54, f1=0.94, add_bangles=True, bangle_paint=p_bronze)
    _tag_pbr(t4_glv[0], pattern="scyvoi/applique-blue.b", pat_albedo_mix=0.65)
    entries.append(_scv_compile(f"scv_{sex}_weaver_bangles", "Embroidered Cuffs & Chased Weaver Bangles", "gloves", t4_glv))

    # legs: `indigo_trousers` (`legged=True`)
    p_t4_leg = P("scv_indigo_deep", 0.04, [B("bottom", 0.0, 0.16, "scv_applique_blue_b", "scv_bleached_felt", "scv_indigo_deep", 0.12)], fabric=WOOL)
    t4_legs = _scv_trousers(f"scv_{sex}_indigo_trousers", p_t4_leg, bag=0.008)
    _tag_pbr(t4_legs, pattern="scyvoi/applique-blue.b", pat_albedo_mix=0.35)
    entries.append(_scv_compile(f"scv_{sex}_indigo_trousers", "Indigo Appliqué-Trimmed Steppe Trousers", "legs", t4_legs, legged=True))

    # feet: `embroidered_etik`
    p_t4_etik = P("scv_madder", 0.03, [B("top", 0.0, 0.22, "scv_applique_blue", "scv_bleached_felt", "scv_madder", 0.12)], fabric="leather.polished")
    t4_ft = _scv_boots(f"scv_{sex}_embroidered_etik", p_char_l, p_t4_etik, cuff_paint=p_t4_sash, upturned_etik_paint=p_t4_etik)
    _tag_pbr(t4_ft, pattern="scyvoi/applique-roof", pat_albedo_mix=0.45)
    entries.append(_scv_compile(f"scv_{sex}_embroidered_etik", "Appliqué-Embroidered Upturned Etik Boots", "feet", t4_ft))

    # back: `felt_roll`
    t4_pad, t4_anc = _dorsal_pad(f"scv_{sex}_felt_roll", p_sadd_l, size=(0.20, 0.042, 0.22), host_torso=t4_coat)
    p_t4_roll = P("scv_madder", 0.03, [], [PN(0.0, 1.0, "scv_applique_roof", "scv_saffron", "scv_applique_blue", 0.20)], fabric="cloth.felt.boiled")
    t4_roll = tube(f"scv_{sex}_felt_roll_cyl",
                   [t4_anc + np.array([-0.15, 0.032, 0.06]), t4_anc + np.array([0.15, 0.032, 0.06])],
                   0.048, p_t4_roll, n=16, rigid_joint="Spine2")
    _tag_pbr(t4_roll, pattern="scyvoi/applique-roof", pat_albedo_mix=0.72)
    t4_bag, _ = _dorsal_box(f"scv_{sex}_weaver_satchel", t4_anc, dz=-0.045, dx=0.0, width=0.18, height=0.14, depth=0.060, paint=p_t4_app)
    _tag_pbr(t4_bag, pattern="scyvoi/applique-blue", pat_albedo_mix=0.65)
    entries.append(_scv_compile(f"scv_{sex}_felt_roll", "Rolled Appliqué Pavilion-Felt Bundle", "back",
                                _lock_dorsal([*t4_pad, t4_roll, t4_bag])))

    # =======================================================================================================
    # TIER 5: `demir_kiln_smelter` (0.08)
    # =======================================================================================================
    # head: `slag_visor_cap` (`covers_hair=True`, perforated bronze spark-visor)
    t5_dome = _spherical_skull_dome(f"scv_{sex}_slag_visor_dome", p_soot_f, f_brow=0.64, f_low=-0.09, ease=0.0175)
    # Hinged perforated bronze spark-visor guarding upper forehead & brow ridge (`covers_face=False`)
    R_sv, C_sv = 6, 21
    Q_sv = np.zeros((R_sv, C_sv, 3), dtype=np.float64)
    az_sv = np.linspace(-0.40 * math.pi, 0.40 * math.pi, C_sv)
    for ri in range(R_sv):
        vf = ri / float(R_sv - 1)
        f_cur = 0.72 * (1.0 - vf) + max(float(f_ey) + 0.045, 0.56) * vf
        c_ax = a_h + up_h * (f_cur * h_span)
        for cj, az in enumerate(az_sv):
            d_r = math.cos(az) * fwd_h + math.sin(az) * rgt_h
            t_in = first_hit(c_ax + d_r * 0.28, -d_r, maxd=0.28, bvh=core.BVH)
            r_sk = (0.28 - float(t_in)) if (t_in is not None and 0.04 < (0.28 - float(t_in)) < 0.18) else 0.102
            Q_sv[ri, cj] = c_ax + d_r * (r_sk + 0.022 + 0.012 * vf)
    t5_visor = pf.solidify_plate_grid(f"scv_{sex}_slag_spark_visor", Q_sv, p_copper, ref_origin=a_h + up_h * (0.52 * h_span),
                                      thick=0.0038, rim_lip=0.0015, rigid_joint="Head")
    _tag_pbr(t5_visor, metallic=0.90, roughness=0.30, relief="cuneiform_scale")
    entries.append(_scv_compile(f"scv_{sex}_slag_visor_cap", "Soot-Felt Cap & Perforated Bronze Spark-Visor", "head",
                                [t5_dome, t5_visor], covers_hair=True, covers_face=False))

    # torso: `kiln_apron_coat` (charred leather smelter apron over saffron tunic)
    p_t5_tunic = P("scv_saffron", 0.05, [B("bottom", 0.0, 0.12, "solid", "scv_ember_red")], fabric=COTTON)
    p_t5_apron = leathery(P("scv_char_leather", 0.05, [
        B("bottom", 0.0, 0.14, "solid", "scv_slag_copper"),
    ], fabric="leather.foundry.pigskin"))
    t5_base = torso_tube(f"scv_{sex}_kiln_tunic", core.KNEE + 0.05, core.TOP - 0.004, ease=0.023,
                         paint=p_t5_apron, n=48, hang_from=core.WAIST - 0.02, flare=0.046, rows=20)
    _tag_pbr(t5_base, roughness=0.58)
    t5_slv = _scv_sleeves(f"scv_{sex}_kiln_apron_coat", p_t5_tunic, f_end=0.45, rows=9)
    _pre_expand_trunk_for_sleeves(t5_base, t5_slv)
    t5_bib = _proud_shawl(f"scv_{sex}_kiln_chest_bib", 0.118, p_t5_apron, [t5_base], drop=0.098)
    t5_strap = _proud_crossed_sash(f"scv_{sex}_kiln_harness", p_copper, [t5_base, t5_bib], width=0.046)
    t5_belt = _proud_belt(f"scv_{sex}_kiln_belt", core.WAIST - 0.045, core.WAIST + 0.025, p_iron, [t5_base, t5_strap])
    entries.append(_scv_compile(f"scv_{sex}_kiln_apron_coat", "Demir-Borunsa Charred Smelter Apron & Saffron Tunic", "torso",
                                [t5_base, stand_collar(f"scv_{sex}_kiln_apron_coat", p_t5_tunic, high=0.026), *t5_slv, t5_bib, t5_strap, t5_belt]))

    # gloves: `forge_mitts`
    t5_glv = _scv_sealed_gloves(f"scv_{sex}_forge_mitts", p_t5_apron, p_char_l, finger_paint=p_ebon, f0=0.36, ease=0.0165)
    entries.append(_scv_compile(f"scv_{sex}_forge_mitts", "Heavy Charred-Pigskin & Iron-Riveted Kiln Mitts", "gloves", t5_glv))

    # legs: `soot_breeches` (`legged=True`)
    t5_legs = _scv_trousers(f"scv_{sex}_soot_breeches", P("scv_soot_felt", 0.06, fabric="cloth.canvas.oiled"), ease=0.012, bag=0.005)
    entries.append(_scv_compile(f"scv_{sex}_soot_breeches", "Soot-Darkened Heavy Canvas Smelter Breeches", "legs", t5_legs, legged=True))

    # feet: `iron_toe_boots`
    t5_ft = _scv_boots(f"scv_{sex}_iron_toe_boots", p_ebon, p_char_l, cuff_paint=p_iron, top=0.35)
    entries.append(_scv_compile(f"scv_{sex}_iron_toe_boots", "Forged Iron-Toe Kiln Smelter Boots", "feet", t5_ft))

    # back: `bellows_ingot_pack`
    t5_pad, t5_anc = _dorsal_pad(f"scv_{sex}_bellows_ingot_pack", p_char_l, size=(0.20, 0.044, 0.25), host_torso=t5_base)
    t5_bellows, t5_bc = _mount_blob_on_pad(f"scv_{sex}_kiln_bellows", t5_anc, dz=0.03, dx=-0.035, size=(0.14, 0.085, 0.22), paint=p_sadd_l)
    t5_nozzle = tube(f"scv_{sex}_bellows_nozzle", [t5_bc + np.array([0.0, 0.0, -0.09]), t5_bc + np.array([0.0, 0.01, -0.17])],
                     [0.022, 0.012], p_copper, n=10, rigid_joint="Spine2")
    t5_ingot1, _ = _dorsal_box(f"scv_{sex}_ebon_ingot1", t5_anc, dz=-0.03, dx=0.055, width=0.058, height=0.18, depth=0.044, paint=p_ebon)
    t5_ingot2, _ = _dorsal_box(f"scv_{sex}_ebon_ingot2", t5_anc, dz=0.04, dx=0.055, width=0.054, height=0.16, depth=0.040, paint=p_iron)
    _tag_pbr([t5_ingot1, t5_ingot2], pattern="scyvoi/ebon-salvage-lamellar", metallic=0.88, roughness=0.34)
    entries.append(_scv_compile(f"scv_{sex}_bellows_ingot_pack", "Twin Kiln Bellows & Fort Ebon Salvage Ingot Pack", "back",
                                _lock_dorsal([*t5_pad, t5_bellows, t5_nozzle, t5_ingot1, t5_ingot2])))

    # =======================================================================================================
    # TIER 6: `gol_trigon_horse_archer` (0.10)
    # =======================================================================================================
    # head: `wolf_malakhai` (`covers_hair=True`, `p.pbr["fur"] = "short"` on earflaps!)
    p_t6_crown = P("scv_crimson_silk", 0.03, [B("bottom", 0.0, 0.16, "solid", "scv_gilt_gold")], fabric="cloth.felt.boiled")
    p_t6_fur = P("scv_wolf_grey", 0.06, fabric="fur.wolf")
    t6_dome = _spherical_skull_dome(f"scv_{sex}_wolf_malakhai_dome", p_t6_crown, f_brow=0.65, f_low=-0.06, ease=0.0175, crown_lift=0.0185)
    t6_fur_brim = crown_band(f"scv_{sex}_wolf_malakhai_brim", p_t6_fur, f0=0.60, f1=0.74, ease=0.023, flare=0.010, rows=5, n=40)
    t6_nape_flap = _aventail_curtain(f"scv_{sex}_wolf_malakhai_flaps", p_t6_fur, f_top=0.52, f_bot=-0.18, span_back_pi=0.68, ease=0.025)
    _tag_pbr([t6_fur_brim, t6_nape_flap], fur="short", roughness=0.86)
    t6_finial = rosette(f"scv_{sex}_wolf_malakhai_boss", t6_dome.P[-1].mean(axis=0) + up_h * 0.003, up_h, fwd_h,
                        radius=0.020, paint=p_bronze, n=12, thick=0.008, rigid_joint="Head")
    entries.append(_scv_compile(f"scv_{sex}_wolf_malakhai", "Göl-Borunsa Wolf-Fur Four-Flap Malakhai", "head",
                                [t6_dome, t6_fur_brim, t6_nape_flap, t6_finial], covers_hair=True))

    # torso: `kazaghand` (`relief: "quilted_kazaghand"`, `scyvoi/medallion-blades` chest roundel)
    p_t6_kaz = P("scv_madder", 0.04, [
        B("bottom", 0.0, 0.16, "scv_cold_flame", "scv_saffron", "scv_madder", 0.14),
    ], [PN(0.18, 0.88, "scv_med_blades", "scv_saffron", "scv_madder", 0.22)], fabric="cloth.quilted.diamond")
    t6_coat = torso_tube(f"scv_{sex}_kazaghand_coat", core.KNEE + 0.015, core.TOP - 0.004, ease=0.025,
                         paint=p_t6_kaz, n=48, hang_from=core.WAIST - 0.02, flare=0.056, rows=21)
    _tag_pbr(t6_coat, relief="quilted_kazaghand", roughness=0.72)
    t6_slv = _scv_sleeves(f"scv_{sex}_kazaghand", p_t6_kaz)
    _tag_pbr(t6_slv, relief="quilted_kazaghand", roughness=0.72)
    _pre_expand_trunk_for_sleeves(t6_coat, t6_slv)
    p_t6_roundel = P("scv_tamga_bronze", 0.03, [], [PN(0.0, 1.0, "scv_med_blades", "scv_saffron", "scv_madder", 0.18)], fabric="metal.bronze")
    z_rnd6 = 0.58 * core.TOP + 0.42 * core.WAIST
    t6_roundel = _centerline_disc(f"scv_{sex}_kazaghand_roundel", z_rnd6, 0.044, p_t6_roundel, [t6_coat])
    _tag_pbr(t6_roundel, pattern="scyvoi/medallion-blades", pat_albedo_mix=0.75, metallic=0.82, roughness=0.30)
    t6_belt = _proud_belt(f"scv_{sex}_kazaghand_belt", core.WAIST - 0.045, core.WAIST + 0.025, p_sadd_l, [t6_coat])
    t6_bkl = _centerline_disc(f"scv_{sex}_kazaghand_buckle", float(t6_belt.P[:, :, 2].mean()), 0.020, p_bronze, [t6_belt])
    entries.append(_scv_compile(f"scv_{sex}_kazaghand", "Diamond-Quilted Madder Kazaghand & Medallion Roundel", "torso",
                                [t6_coat, stand_collar(f"scv_{sex}_kazaghand", p_t6_kaz, high=0.030), *t6_slv, t6_roundel, t6_belt, t6_bkl]))

    # gloves: `archer_bracers`
    t6_glv = pf.forged_vambraces(f"scv_{sex}_archer_bracers", p_sadd_l, trim_paint=p_bronze, couter=False)
    for pt in t6_glv:
        pt.paint = p_sadd_l
        _tag_pbr(pt, metallic=0.08, roughness=0.48, pattern="scyvoi/medallion-blades", pat_albedo_mix=0.38)
    entries.append(_scv_compile(f"scv_{sex}_archer_bracers", "Tooled Cuir-Bouilli Horse-Archer Bracers", "gloves", t6_glv))

    # legs: `riding_wool_trews` (`legged=True`)
    p_t6_leg = P("scv_indigo_deep", 0.04, [B("bottom", 0.0, 0.16, "scv_cold_flame", "scv_madder", "scv_saffron", 0.12)], fabric="cloth.wool.fulled")
    t6_legs = _scv_trousers(f"scv_{sex}_riding_wool_trews", p_t6_leg, bag=0.007)
    _tag_pbr(t6_legs, pattern="scyvoi/kilim-cold-flame", pat_albedo_mix=0.32)
    entries.append(_scv_compile(f"scv_{sex}_riding_wool_trews", "Fulled Wool Trigon Riding Trews", "legs", t6_legs, legged=True))

    # feet: `horseman_boots`
    t6_ft = _scv_boots(f"scv_{sex}_horseman_boots", p_char_l, p_sadd_l, cuff_paint=p_bronze, top=0.42)
    entries.append(_scv_compile(f"scv_{sex}_horseman_boots", "Cuffed Steppe Cavalry Boots", "feet", t6_ft))

    # back: `steppe_quiver`
    t6_pad, t6_anc = _dorsal_pad(f"scv_{sex}_steppe_quiver", p_sadd_l, size=(0.18, 0.040, 0.24), host_torso=t6_coat)
    t6_quiv = tube(f"scv_{sex}_quiver_tube",
                   [t6_anc + np.array([-0.04, 0.026, -0.14]), t6_anc + np.array([0.05, 0.030, 0.16])],
                   [0.042, 0.048], p_sadd_l, n=16, rigid_joint="Spine2")
    _tag_pbr(t6_quiv, pattern="scyvoi/medallion-blades", pat_albedo_mix=0.58)
    t6_qarr = [
        tube(f"scv_{sex}_quiver_arr_{ka}",
             [t6_anc + np.array([0.03 + 0.015 * ka, 0.030, 0.15]), t6_anc + np.array([0.05 + 0.02 * ka, 0.035, 0.28])],
             [0.006, 0.010], P("scv_horsehair_red", 0.03, fabric=WOOL), n=8, rigid_joint="Spine2")
        for ka in range(4)
    ]
    entries.append(_scv_compile(f"scv_{sex}_steppe_quiver", "Birchbark-and-Bronze Steppe Cylinder Quiver", "back",
                                _lock_dorsal([*t6_pad, t6_quiv, *t6_qarr])))

    # =======================================================================================================
    # TIER 7: `baelu_redoubt_warden` (0.09)
    # =======================================================================================================
    # head: `bronze_shishak` (spherical `forged_skull_bowl` fluted bronze shishak nasal helm + soot-felt aventail)
    t7_bowl = pf.forged_skull_bowl(f"scv_{sex}_bronze_shishak_bowl", p_bronze, f_brow=0.63, f_low=-0.08, ease=0.0175, medial_comb=0.0032)
    _tag_pbr(t7_bowl, metallic=0.92, roughness=0.28, relief="watered_fluted")
    t7_brow = crown_band(f"scv_{sex}_bronze_shishak_brow", p_gilt, f0=0.62, f1=0.69, ease=0.0215, flare=0.006, rows=4, n=42)
    # Sliding bronze nasal guard clear of nose tip (`+22mm` outside-in)
    c_ns_top = a_h + up_h * (0.68 * h_span)
    c_ns_bot = a_h + up_h * (0.34 * h_span)
    t_ns = first_hit(a_h + up_h * (0.48 * h_span) + fwd_h * 0.28, -fwd_h, maxd=0.28, bvh=core.BVH)
    r_ns = ((0.28 - float(t_ns)) if (t_ns is not None and 0.05 < (0.28 - float(t_ns)) < 0.19) else 0.125) + 0.022
    t7_nasal = tube(f"scv_{sex}_shishak_nasal",
                    [c_ns_top + fwd_h * (r_ns - 0.006), a_h + up_h * (0.48 * h_span) + fwd_h * r_ns, c_ns_bot + fwd_h * (r_ns + 0.002)],
                    [0.008, 0.007, 0.010], p_gilt, n=8, rigid_joint="Head")
    t7_aventail = _aventail_curtain(f"scv_{sex}_shishak_aventail", p_soot_f, f_top=0.30, f_bot=-0.20, span_back_pi=0.65, ease=0.024)
    _tag_pbr(t7_aventail, pattern="scyvoi/flame-zellige", pat_albedo_mix=0.35)
    entries.append(_scv_compile(f"scv_{sex}_bronze_shishak", "Fluted Bronze Shishak Nasal Helm & Soot-Felt Aventail", "head",
                                [t7_bowl, t7_brow, t7_nasal, t7_aventail], covers_hair=True))

    # torso: `baelu_coat` (`scyvoi/flame-zellige` + bronze scale pauldrons)
    p_t7_coat = P("scv_soot_felt", 0.04, [
        B("bottom", 0.0, 0.18, "scv_flame_zellige", "scv_fire_ochre", "scv_soot_felt", 0.16),
    ], [PN(0.20, 0.88, "scv_flame_zellige", "scv_ember_red", "scv_soot_felt", 0.22)], fabric="cloth.wool.fulled")
    t7_trunk = torso_tube(f"scv_{sex}_baelu_coat_trunk", core.KNEE + 0.01, core.TOP - 0.004, ease=0.024,
                          paint=p_t7_coat, n=48, hang_from=core.WAIST - 0.02, flare=0.056, rows=21)
    _tag_pbr(t7_trunk, pattern="scyvoi/flame-zellige", pat_albedo_mix=0.62)
    t7_slv = _scv_sleeves(f"scv_{sex}_baelu_coat", p_t7_coat)
    _pre_expand_trunk_for_sleeves(t7_trunk, t7_slv)
    t7_gorget = pf.forged_gorget(f"scv_{sex}_baelu_gorget", p_bronze, p_gilt, [t7_trunk], width=0.114, drop=0.084)
    t7_pauldrons = pf.forged_pauldrons(f"scv_{sex}_baelu_pauld", p_bronze, trim_paint=p_gilt, lames=3, haute_piece=False)
    _tag_pbr(t7_pauldrons, metallic=0.91, roughness=0.29, relief="cuneiform_scale")
    t7_mirror = _centerline_disc(f"scv_{sex}_baelu_krug", 0.56 * core.TOP + 0.44 * core.WAIST, 0.042, p_mirror, [t7_trunk, *t7_gorget])
    _tag_pbr(t7_mirror, metallic=0.94, roughness=0.20)
    t7_belt = _proud_belt(f"scv_{sex}_baelu_belt", core.WAIST - 0.045, core.WAIST + 0.025, p_bronze, [t7_trunk])
    entries.append(_scv_compile(f"scv_{sex}_baelu_coat", "Baelu Fire-Redoubt Garrison Coat & Bronze Scale Pauldrons", "torso",
                                [t7_trunk, *t7_gorget, *t7_slv, *t7_pauldrons, t7_mirror, t7_belt]))

    # gloves: `scale_vambraces`
    t7_glv = pf.forged_vambraces(f"scv_{sex}_scale_vambraces", p_bronze, trim_paint=p_gilt, couter=True)
    _tag_pbr(t7_glv, metallic=0.91, roughness=0.30, relief="cuneiform_scale")
    entries.append(_scv_compile(f"scv_{sex}_scale_vambraces", "Bronze Scale Redoubt Vambraces & Couters", "gloves", t7_glv))

    # legs: `tasset_shalwar` (`legged=True`)
    t7_sub = _scv_trousers(f"scv_{sex}_tasset_shalwar", P("scv_char_leather", 0.04, fabric=WOOL), bag=0.006)
    t7_tas = pf.forged_tassets(f"scv_{sex}_tasset_shalwar", p_bronze, trim_paint=p_gilt, lames=3, ease=0.027)
    _tag_pbr(t7_tas, metallic=0.91, roughness=0.30, relief="cuneiform_scale")
    entries.append(_scv_compile(f"scv_{sex}_tasset_shalwar", "Steppe Shalwar & Bronze Scale Thigh-Tassets", "legs",
                                [*t7_sub, *t7_tas], legged=True))

    # feet: `garrison_boots`
    t7_ft = pf.forged_greaves_and_sabatons(f"scv_{sex}_garrison_boots", p_bronze, trim_paint=p_gilt,
                                           boot_leather_paint=p_char_l, poleyn=False, sabatons=False)
    entries.append(_scv_compile(f"scv_{sex}_garrison_boots", "Bronze-Splinted Redoubt Garrison Boots", "feet", t7_ft))

    # back: `round_shield_strap`
    t7_pad, t7_anc = _dorsal_pad(f"scv_{sex}_round_shield_strap", p_char_l, size=(0.20, 0.042, 0.24), host_torso=t7_trunk)
    p_t7_bklr = P("scv_tamga_bronze", 0.03, [], [PN(0.0, 1.0, "scv_arch_lining", "scv_saffron", "scv_soot_felt", 0.18)], fabric="metal.bronze")
    t7_buckler = rosette(f"scv_{sex}_dorsal_buckler", t7_anc + np.array([0.0, 0.022, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                         radius=0.145, paint=p_t7_bklr, n=24, thick=0.022, rigid_joint="Spine2")
    _tag_pbr(t7_buckler, pattern="scyvoi/arch-lining", pat_albedo_mix=0.55, metallic=0.78, roughness=0.32)
    t7_boss = rosette(f"scv_{sex}_dorsal_buckler_boss", t7_anc + np.array([0.0, 0.038, 0.01]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                      radius=0.048, paint=p_gilt, n=16, thick=0.018, rigid_joint="Spine2")
    entries.append(_scv_compile(f"scv_{sex}_round_shield_strap", "Stowed Baelu Reserve Buckler & Strap", "back",
                                _lock_dorsal([*t7_pad, t7_buckler, t7_boss])))

    # =======================================================================================================
    # TIER 8: `chariot_fire_lancer` (0.08)
    # =======================================================================================================
    # head: `plumed_chariot_helm` (spherical bronze/iron bowl + crimson horsehair crest, `covers_hair=True`)
    p_t8_crest = P("scv_horsehair_red", 0.03, fabric=WOOL)
    t8_helm = pf.forged_galea(f"scv_{sex}_plumed_chariot_helm", p_bronze, p_iron, crest_paint=p_t8_crest,
                              cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    _tag_pbr(t8_helm[0], metallic=0.92, roughness=0.28, relief="watered_fluted")
    entries.append(_scv_compile(f"scv_{sex}_plumed_chariot_helm", "Crimson-Plumed Chariot Fire-Lancer Helm", "head",
                                t8_helm, covers_hair=True))

    # torso: `ember_lamellar` (`scyvoi/salamander-ember`, `relief: "salamander_scute"`)
    p_t8_lam = P("scv_ember_red", 0.04, [], [
        PN(0.0, 1.0, "scv_salamander_ember", "scv_fire_ochre", "scv_ember_red", 0.20),
    ], fabric="armor.lamellar.bronze")
    t8_cuir, t8_ov_fn = pf.forged_cuirass(f"scv_{sex}_ember_lamellar", p_t8_lam, trim_paint=p_bronze, style="lamellar", ease=0.024)
    _tag_pbr(t8_cuir, pattern="scyvoi/salamander-ember", relief="salamander_scute", pat_albedo_mix=0.72, metallic=0.35, roughness=0.42)
    t8_slv = _scv_sleeves(f"scv_{sex}_ember_lamellar", P("scv_soot_felt", 0.04, fabric="cloth.quilted"))
    _pre_expand_trunk_for_sleeves(t8_cuir, t8_slv)
    t8_ov = t8_ov_fn(t8_cuir)
    t8_gor = pf.forged_gorget(f"scv_{sex}_ember_gorget", p_bronze, p_gilt, [t8_cuir], width=0.116, drop=0.086)
    t8_pauld = pf.forged_pauldrons(f"scv_{sex}_ember_pauld", p_t8_lam, trim_paint=p_bronze, lames=3, haute_piece=True)
    _tag_pbr(t8_pauld, pattern="scyvoi/salamander-ember", relief="salamander_scute", pat_albedo_mix=0.65, metallic=0.45, roughness=0.38)
    t8_boss = _centerline_disc(f"scv_{sex}_ember_boss", 0.56 * core.TOP + 0.44 * core.WAIST, 0.038, p_bronze, [t8_cuir, *t8_gor])
    _tag_pbr(t8_boss, pattern="scyvoi/medallion-salamander", pat_albedo_mix=0.68, metallic=0.88, roughness=0.26)
    t8_belt = _proud_belt(f"scv_{sex}_ember_belt", core.WAIST - 0.046, core.WAIST + 0.024, p_bronze, [t8_cuir])
    entries.append(_scv_compile(f"scv_{sex}_ember_lamellar", "Salamander-Ember Scute & Bronze Lamellar Cuirass", "torso",
                                [t8_cuir, *t8_ov, *t8_gor, *t8_slv, *t8_pauld, t8_boss, t8_belt]))

    # gloves: `splint_bazuband`
    t8_glv = pf.forged_vambraces(f"scv_{sex}_splint_bazuband", p_bronze, trim_paint=p_iron, couter=True, laminated_manica=True)
    _tag_pbr(t8_glv, metallic=0.90, roughness=0.30)
    entries.append(_scv_compile(f"scv_{sex}_splint_bazuband", "Splinted Bronze-and-Iron Chariot Bazuband", "gloves", t8_glv))

    # legs: `lamellar_cuisses` (`legged=True`)
    t8_sub = _scv_trousers(f"scv_{sex}_lamellar_cuisses", p_char_l, bag=0.005)
    t8_tas = pf.forged_tassets(f"scv_{sex}_lamellar_cuisses", p_t8_lam, trim_paint=p_bronze, lames=4, ease=0.026)
    _tag_pbr(t8_tas, pattern="scyvoi/salamander-ember", relief="salamander_scute", pat_albedo_mix=0.68, metallic=0.40, roughness=0.40)
    entries.append(_scv_compile(f"scv_{sex}_lamellar_cuisses", "Ember-Lamellar Charioteer Thigh-Cuisses", "legs",
                                [*t8_sub, *t8_tas], legged=True))

    # feet: `charioteer_greaves`
    t8_ft = pf.forged_greaves_and_sabatons(f"scv_{sex}_charioteer_greaves", p_bronze, trim_paint=p_gilt,
                                           boot_leather_paint=p_char_l, poleyn=True, sabatons=False)
    entries.append(_scv_compile(f"scv_{sex}_charioteer_greaves", "Winged-Poleyn Bronze Charioteer Greaves", "feet", t8_ft))

    # back: `naphtha_javelin_case` (with subtle warm ember `emissive` on naphtha pot!)
    t8_pad, t8_anc = _dorsal_pad(f"scv_{sex}_naphtha_javelin_case", p_char_l, size=(0.19, 0.042, 0.24), host_torso=t8_cuir)
    t8_jtube = tube(f"scv_{sex}_jav_tube",
                    [t8_anc + np.array([0.045, 0.028, -0.14]), t8_anc + np.array([0.055, 0.032, 0.16])],
                    [0.038, 0.044], p_bronze, n=14, rigid_joint="Spine2")
    t8_javs = [
        tube(f"scv_{sex}_jav_{kj}",
             [t8_anc + np.array([0.04 + 0.015 * kj, 0.032, 0.15]), t8_anc + np.array([0.05 + 0.02 * kj, 0.038, 0.34])],
             [0.008, 0.003], p_iron, n=8, rigid_joint="Spine2")
        for kj in range(3)
    ]
    p_t8_ember_pot = P("scv_ember_red", 0.03, [B("top", 0.0, 0.25, "solid", "scv_fire_ochre")], fabric="metal.copper.mantra")
    t8_npot, _ = _mount_blob_on_pad(f"scv_{sex}_naphtha_pot", t8_anc, dz=-0.035, dx=-0.050, size=(0.115, 0.090, 0.155), paint=p_t8_ember_pot)
    _tag_pbr(t8_npot, pattern="scyvoi/salamander-ember", pat_albedo_mix=0.55, emissive="#ff5a18", emissive_energy=1.35, roughness=0.38)
    entries.append(_scv_compile(f"scv_{sex}_naphtha_javelin_case", "Bronze Fire-Javelin Tube & Glowing Naphtha Pot", "back",
                                _lock_dorsal([*t8_pad, t8_jtube, *t8_javs, t8_npot])))

    # =======================================================================================================
    # TIER 9: `sinsun_drum_gladiator` (0.06)
    # =======================================================================================================
    # head: `drum_arena_helm` (open-cheek crested arena helm, `covers_hair=True`)
    t9_helm = pf.forged_galea(f"scv_{sex}_drum_arena_helm", p_bronze, p_t3_scute, crest_paint=p_t8_crest,
                              cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    _tag_pbr(t9_helm[0], metallic=0.91, roughness=0.29, relief="watered_fluted")
    entries.append(_scv_compile(f"scv_{sex}_drum_arena_helm", "Sinsun-Uch Open-Cheek Crested Drum Arena Helm", "head",
                                t9_helm, covers_hair=True))

    # torso: `gladiator_harness` (`m` `open_torso=True` asym salamander pauldron + Voth purple silk sash; `f` bronze-scale battle-halter `open_torso=False` + purple sash)
    p_t9_purple = P("scv_voth_purple", 0.03, [
        B("top", 0.0, 0.14, "solid", "scv_gilt_gold"),
        B("bottom", 0.0, 0.14, "solid", "scv_gilt_gold"),
    ], fabric="cloth.silk.shot")
    t9_pauld_r = pf.forged_pauldrons(f"scv_{sex}_glad_pauld", p_t8_lam, trim_paint=p_bronze, sides=(R,), lames=4, haute_piece=True)
    _tag_pbr(t9_pauld_r, pattern="scyvoi/salamander-ember", relief="salamander_scute", pat_albedo_mix=0.70, metallic=0.38, roughness=0.42)
    if sex == "m":
        t9_sash = band(f"scv_m_glad_baldric", core.WAIST - 0.020, core.SHOULDER + 0.012, 0.062, 0.024, p_char_l, high=math.pi * 0.45, rows=7, n=60)
        t9_waist = torso_tube(f"scv_m_glad_purple_sash", core.WAIST - 0.052, core.WAIST + 0.036, 0.026, p_t9_purple, n=48, rows=7, hull_from=core.WAIST + 0.04, role="band")
        _tag_pbr(t9_waist, roughness=0.38)
        t9_med = _centerline_disc(f"scv_m_glad_boss", core.CHEST - 0.02, 0.032, p_bronze, [t9_sash])
        entries.append(_scv_compile(f"scv_m_gladiator_harness", "Drum-Arena Asymmetrical Salamander Pauldron & Voth Purple Sash", "torso",
                                    [t9_sash, t9_waist, *t9_pauld_r, t9_med], open_torso=True))
    else:
        p_t9_halter = P("scv_tamga_bronze", 0.03, [
            B("top", 0.0, 0.12, "solid", "scv_gilt_gold"),
            B("bottom", 0.0, 0.12, "solid", "scv_voth_purple"),
        ], fabric="armor.scale.squamata")
        t9_halter = torso_tube(f"scv_f_glad_halter", core.WAIST - 0.046, core.CHEST + 0.068, ease=0.022, paint=p_t9_halter, n=48, rows=14)
        _tag_pbr(t9_halter, metallic=0.88, roughness=0.30, relief="cuneiform_scale")
        t9_strap = _proud_crossed_sash(f"scv_f_glad_sash", p_t9_purple, [t9_halter], width=0.052)
        t9_waist = _proud_belt(f"scv_f_glad_purple_belt", core.WAIST - 0.052, core.WAIST + 0.032, p_t9_purple, [t9_halter, t9_strap])
        _tag_pbr([t9_strap, t9_waist], roughness=0.38)
        entries.append(_scv_compile(f"scv_f_gladiator_harness", "Bronze-Scale Arena Battle-Halter & Voth Purple Silk Sash", "torso",
                                    [t9_halter, t9_strap, t9_waist, *t9_pauld_r], open_torso=False))

    # gloves: `manica_blade_guard`
    t9_glv = pf.forged_vambraces(f"scv_{sex}_manica_blade_guard", p_bronze, trim_paint=p_t8_lam, couter=True, laminated_manica=True)
    _tag_pbr(t9_glv, metallic=0.88, roughness=0.30)
    entries.append(_scv_compile(f"scv_{sex}_manica_blade_guard", "Laminated Bronze Arena Manica Blade-Guards", "gloves", t9_glv))

    # legs: `arena_loin_kilt` (`legged=False` — sculpted pteruges arena loin-kilt!)
    p_t9_kilt = P("scv_voth_purple", 0.03, [
        B("top", 0.0, 0.16, "solid", "scv_tamga_bronze"),
        B("bottom", 0.0, 0.18, "scv_med_salamander", "scv_gilt_gold", "scv_voth_purple", 0.14),
    ], fabric="leather.pteruges.studded")
    t9_kilt = torso_tube(f"scv_{sex}_arena_kilt", core.KNEE + 0.085, core.WAIST + 0.024, ease=0.024,
                         paint=p_t9_kilt, n=56, rows=14, hang_from=core.WAIST - 0.02, flare=0.065)
    # Sculpt physical 3D pteruges strap channels
    angs_9 = np.linspace(0.0, 2.0 * math.pi, 56, endpoint=False)
    in_str9 = np.sin(((angs_9 / (2.0 * math.pi) * 14.0) % 1.0) * math.pi) ** 0.55
    for r9 in range(2, 14):
        c2_9 = spine_at(float(t9_kilt.P[r9, :, 2].mean()))[:2]
        d9 = t9_kilt.P[r9, :, :2] - c2_9
        rn9 = np.linalg.norm(d9, axis=1)
        t9_kilt.P[r9, :, :2] = c2_9 + (d9 / np.maximum(rn9[:, None], 1e-6)) * (rn9 + 0.0055 * in_str9)[:, None]
    _tag_pbr(t9_kilt, pattern="scyvoi/medallion-salamander", pat_albedo_mix=0.45, roughness=0.46)
    entries.append(_scv_compile(f"scv_{sex}_arena_loin_kilt", "Salamander-Studded & Voth-Purple Arena Loin-Kilt", "legs",
                                [t9_kilt], legged=False))

    # feet: `bronze_shin_greaves`
    t9_ft = pf.forged_greaves_and_sabatons(f"scv_{sex}_bronze_shin_greaves", p_bronze, trim_paint=p_gilt,
                                           boot_leather_paint=p_sadd_l, poleyn=True, sabatons=False)
    entries.append(_scv_compile(f"scv_{sex}_bronze_shin_greaves", "High-Crested Bronze Drum-Arena Shin Greaves", "feet", t9_ft))

    # back: `arena_trophy_chains`
    t9_pad, t9_anc = _dorsal_pad(f"scv_{sex}_arena_trophy_chains", p_t9_purple, size=(0.18, 0.040, 0.21))
    t9_ring = rosette(f"scv_{sex}_trophy_medallion", t9_anc + np.array([0.0, 0.022, 0.015]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                      radius=0.072, paint=p_gilt, n=16, thick=0.020, rigid_joint="Spine2")
    _tag_pbr(t9_ring, pattern="scyvoi/medallion-salamander", pat_albedo_mix=0.55, metallic=0.92, roughness=0.24)
    t9_ch1 = tube(f"scv_{sex}_trophy_ch_L", [t9_anc + np.array([-0.08, 0.016, 0.08]), t9_anc + np.array([0.08, 0.016, -0.07])], 0.014, p_bronze, n=10, rigid_joint="Spine2")
    t9_ch2 = tube(f"scv_{sex}_trophy_ch_R", [t9_anc + np.array([0.08, 0.022, 0.08]), t9_anc + np.array([-0.08, 0.022, -0.07])], 0.014, p_bronze, n=10, rigid_joint="Spine2")
    entries.append(_scv_compile(f"scv_{sex}_arena_trophy_chains", "Voth-Drum Champion Trophy Chains & Medallion", "back",
                                _lock_dorsal([*t9_pad, t9_ring, t9_ch1, t9_ch2])))

    # =======================================================================================================
    # TIER 10: `fort_ebon_iron_cataphract` (0.06)
    # =======================================================================================================
    p_t10_ebon = P("scv_ebon_steel", 0.03, [], [
        PN(0.0, 1.0, "scv_ebon_lamellar", "scv_ebon_steel", "scv_crimson_silk", 0.18),
    ], fabric="armor.lamellar.iron")

    # head: `ebon_mask_helm` (`covers_hair=True, covers_face=True`, Kipchak/Cuman dark steel anthropomorphic visor-helm + mail aventail)
    t10_bowl = pf.forged_skull_bowl(f"scv_{sex}_ebon_helm_bowl", p_ebon, f_brow=0.63, f_low=-0.09, ease=0.0175, medial_comb=0.0035)
    t10_brow = crown_band(f"scv_{sex}_ebon_helm_brow", p_bronze, f0=0.62, f1=0.69, ease=0.0215, flare=0.006, rows=4, n=42)
    t10_mask = _nose_safe_veil_or_mask(f"scv_{sex}_ebon_kipchak_mask", p_ebon, f_top=0.66, f_bot=-0.07, span_pi=0.46, clearance=0.019, is_kipchak_mask=True)
    _tag_pbr([t10_bowl, t10_mask], metallic=0.90, roughness=0.32, relief="watered_fluted")
    t10_mail = _aventail_curtain(f"scv_{sex}_ebon_mail_aventail", P("scv_ebon_steel", 0.04, fabric="armor.mail.hamata"),
                                 f_top=0.28, f_bot=-0.22, span_back_pi=0.66, ease=0.025)
    _tag_pbr(t10_mail, metallic=0.85, roughness=0.40)
    entries.append(_scv_compile(f"scv_{sex}_ebon_mask_helm", "Fort Ebon Kipchak Anthropomorphic Visor-Helm & Mail Aventail", "head",
                                [t10_bowl, t10_brow, t10_mask, t10_mail], covers_hair=True, covers_face=True))

    # torso: `ebon_cataphract_coat` (`scyvoi/ebon-salvage-lamellar`, `metallic: 0.88, roughness: 0.34, relief: "kozane_lacquer"`)
    t10_hauberk = torso_tube(f"scv_{sex}_ebon_hauberk", core.KNEE - 0.020, core.TOP - 0.004, ease=0.026,
                             paint=p_t10_ebon, n=52, hang_from=core.WAIST - 0.02, flare=0.058, rows=24)
    _tag_pbr(t10_hauberk, pattern="scyvoi/ebon-salvage-lamellar", pat_albedo_mix=0.72, metallic=0.88, roughness=0.34, relief="kozane_lacquer")
    t10_slv = _scv_sleeves(f"scv_{sex}_ebon_cataphract_coat", P("scv_ebon_steel", 0.04, fabric="armor.mail.hamata"))
    _tag_pbr(t10_slv, metallic=0.85, roughness=0.38)
    _pre_expand_trunk_for_sleeves(t10_hauberk, t10_slv)
    t10_gor = pf.forged_gorget(f"scv_{sex}_ebon_gorget", p_ebon, p_bronze, [t10_hauberk], width=0.118, drop=0.088)
    t10_pauld = pf.forged_pauldrons(f"scv_{sex}_ebon_pauld", p_ebon, trim_paint=p_bronze, lames=4, haute_piece=True, besagew=True)
    _tag_pbr([*t10_gor, *t10_pauld], pattern="scyvoi/ebon-salvage-lamellar", pat_albedo_mix=0.40, metallic=0.88, roughness=0.34, relief="kozane_lacquer")
    t10_belt = _proud_belt(f"scv_{sex}_ebon_belt", core.WAIST - 0.046, core.WAIST + 0.026, p_bronze, [t10_hauberk])
    entries.append(_scv_compile(f"scv_{sex}_ebon_cataphract_coat", "Fort Ebon Salvage-Steel Lamellar Cataphract Hauberk", "torso",
                                [t10_hauberk, *t10_gor, *t10_slv, *t10_pauld, t10_belt]))

    # gloves: `ebon_gauntlets`
    t10_glv = pf.forged_plate_gauntlets(f"scv_{sex}_ebon_gauntlets", p_ebon, p_iron, finger_paint=p_ebon, couter=True)
    _tag_pbr(t10_glv, metallic=0.89, roughness=0.33)
    entries.append(_scv_compile(f"scv_{sex}_ebon_gauntlets", "Fort Ebon Articulated Salvage-Steel Gauntlets", "gloves", t10_glv))

    # legs: `steel_tassets` (`legged=True`)
    t10_sub = _scv_trousers(f"scv_{sex}_steel_tassets", P("scv_crimson_silk", 0.04, fabric="cloth.quilted"), bag=0.005)
    t10_tas = pf.forged_tassets(f"scv_{sex}_steel_tassets", p_ebon, trim_paint=p_bronze, lames=4, ease=0.027)
    _tag_pbr(t10_tas, pattern="scyvoi/ebon-salvage-lamellar", pat_albedo_mix=0.55, metallic=0.88, roughness=0.34, relief="kozane_lacquer")
    entries.append(_scv_compile(f"scv_{sex}_steel_tassets", "Fort Ebon Salvage-Steel Cataphract Tassets", "legs",
                                [*t10_sub, *t10_tas], legged=True))

    # feet: `laminar_sabatons`
    t10_ft = pf.forged_greaves_and_sabatons(f"scv_{sex}_laminar_sabatons", p_ebon, trim_paint=p_bronze,
                                            boot_leather_paint=p_char_l, poleyn=True, sabatons=True)
    _tag_pbr(t10_ft, metallic=0.89, roughness=0.33)
    entries.append(_scv_compile(f"scv_{sex}_laminar_sabatons", "Laminar Dark-Steel Cataphract Sabatons & Greaves", "feet", t10_ft))

    # back: `pennant_lance_socket`
    t10_pad, t10_anc = _dorsal_pad(f"scv_{sex}_pennant_lance_socket", p_ebon, size=(0.19, 0.042, 0.24), host_torso=t10_hauberk)
    _tag_pbr(t10_pad, pattern="scyvoi/ebon-salvage-lamellar", metallic=0.88, roughness=0.34)
    t10_sock = tube(f"scv_{sex}_lance_pole", [t10_anc + np.array([0.04, 0.018, -0.11]), t10_anc + np.array([0.04, 0.024, 0.36])],
                    [0.022, 0.014], p_ebon, n=12, rigid_joint="Spine2")
    p_t10_pen = P("scv_crimson_silk", 0.03, [], [PN(0.0, 1.0, "scv_med_blades", "scv_gilt_gold", "scv_crimson_silk", 0.16)], fabric="cloth.silk")
    t10_pen = flap(f"scv_{sex}_lance_pennant", t10_anc + np.array([0.082, 0.026, 0.34]), width=0.088, length=0.22,
                   out=BACK_DIR, paint=p_t10_pen, cols=7, rows=9, push=False, rigid_joint="Spine2")
    _tag_pbr(t10_pen, pattern="scyvoi/medallion-blades", pat_albedo_mix=0.55)
    entries.append(_scv_compile(f"scv_{sex}_pennant_lance_socket", "Cataphract Dorsal Lance-Socket & Swallowtail Pennant", "back",
                                _lock_dorsal([*t10_pad, t10_sock, t10_pen])))

    # =======================================================================================================
    # TIER 11: `ember_oracle_kam` (0.04)
    # =======================================================================================================
    # head: `kam_flame_crown` (forged iron/copper flame-antler crown, `covers_hair=False`)
    t11_band = crown_band(f"scv_{sex}_kam_crown_band", p_iron, f0=0.60, f1=0.70, ease=0.0175, flare=0.005, rows=5, n=42)
    _tag_pbr(t11_band, metallic=0.88, roughness=0.34)
    band11_pts = t11_band.P.reshape(-1, 3)
    t11_tines: List[Part] = []
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        p_root = _nearest_pt(band11_pts, a_h + up_h * (0.68 * h_span) + rgt_h * (sgn * 0.085) + fwd_h * 0.065)
        p_mid = p_root + up_h * 0.058 + rgt_h * (sgn * 0.026) + fwd_h * 0.008
        tine_main = tube(f"scv_{sex}_kam_antler_{tag}", [
            p_root,
            p_mid,
            p_root + up_h * 0.115 + rgt_h * (sgn * 0.046) - fwd_h * 0.006,
            p_root + up_h * 0.162 + rgt_h * (sgn * 0.030),
        ], [0.009, 0.007, 0.005, 0.002], p_copper, n=8, rigid_joint="Head")
        tine_branch = tube(f"scv_{sex}_kam_branch_{tag}", [
            p_mid,
            p_mid + up_h * 0.056 - rgt_h * (sgn * 0.018) + fwd_h * 0.022,
        ], [0.006, 0.002], p_gilt, n=7, rigid_joint="Head")
        _tag_pbr([tine_main, tine_branch], metallic=0.92, roughness=0.25)
        t11_tines.extend([tine_main, tine_branch])
    p_ctr11 = _nearest_pt(band11_pts, a_h + up_h * (0.69 * h_span) + fwd_h * 0.13)
    t11_flame_ctr = tube(f"scv_{sex}_kam_center_flame", [
        p_ctr11,
        p_ctr11 + up_h * 0.072 + fwd_h * 0.006,
    ], [0.008, 0.002], p_gilt, n=8, rigid_joint="Head")
    entries.append(_scv_compile(f"scv_{sex}_kam_flame_crown", "Forged Iron-and-Copper Kam Flame-Antler Crown", "head",
                                [t11_band, *t11_tines, t11_flame_ctr], covers_hair=False))

    # torso: `kam_mirror_robe` (`scyvoi/fire-bloom` + 5 polished bronze steppe mirror discs `metallic: 0.94, roughness: 0.18`)
    p_t11_robe = P("scv_soot_felt", 0.04, [
        B("bottom", 0.0, 0.22, "scv_fire_bloom", "scv_fire_ochre", "scv_soot_felt", 0.18),
    ], [PN(0.22, 0.90, "scv_fire_bloom", "scv_ember_red", "scv_soot_felt", 0.22)], fabric="cloth.silk.slub")
    t11_coat = torso_tube(f"scv_{sex}_kam_robe_coat", core.CROTCH - 0.04, core.TOP - 0.004, ease=0.025,
                          paint=p_t11_robe, n=48, hang_from=core.WAIST - 0.02, flare=0.055, rows=19)
    _tag_pbr(t11_coat, pattern="scyvoi/fire-bloom", pat_albedo_mix=0.68, roughness=0.52)
    t11_slv = _scv_sleeves(f"scv_{sex}_kam_mirror_robe", p_t11_robe)
    _tag_pbr(t11_slv, pattern="scyvoi/fire-bloom", pat_albedo_mix=0.55)
    _pre_expand_trunk_for_sleeves(t11_coat, t11_slv)
    t11_shawl = _proud_shawl(f"scv_{sex}_kam_mantle", 0.118, p_t11_robe, [t11_coat], drop=0.094, scallop=0.015)
    _tag_pbr(t11_shawl, pattern="scyvoi/kilim-cold-flame", pat_albedo_mix=0.60)
    t11_belt = _proud_belt(f"scv_{sex}_kam_sash", core.WAIST - 0.045, core.WAIST + 0.028, P("scv_ember_red", 0.03, fabric="cloth.silk"), [t11_coat, t11_shawl])
    # 5 polished bronze steppe *toli* shaman mirrors (`metallic: 0.94, roughness: 0.18`)
    z_hi11 = 0.64 * core.TOP + 0.36 * core.WAIST
    z_mid11 = 0.46 * core.TOP + 0.54 * core.WAIST
    t11_mirrors = [
        _centerline_disc(f"scv_{sex}_toli_ctr", z_mid11, 0.038, p_mirror, [t11_coat, t11_shawl], x_off=0.0),
        _centerline_disc(f"scv_{sex}_toli_hi_L", z_hi11, 0.025, p_mirror, [t11_coat, t11_shawl], x_off=0.058),
        _centerline_disc(f"scv_{sex}_toli_hi_R", z_hi11, 0.025, p_mirror, [t11_coat, t11_shawl], x_off=-0.058),
        _centerline_disc(f"scv_{sex}_toli_lo_L", core.WAIST + 0.055, 0.024, p_mirror, [t11_coat], x_off=0.052),
        _centerline_disc(f"scv_{sex}_toli_lo_R", core.WAIST + 0.055, 0.024, p_mirror, [t11_coat], x_off=-0.052),
    ]
    _tag_pbr(t11_mirrors, metallic=0.94, roughness=0.18)
    entries.append(_scv_compile(f"scv_{sex}_kam_mirror_robe", "Ember-Silk Kam Robe & Five Polished Bronze Toli Mirrors", "torso",
                                [t11_coat, stand_collar(f"scv_{sex}_kam_mirror_robe", p_copper, high=0.028), *t11_slv, t11_shawl, t11_belt, *t11_mirrors]))

    # gloves: `ribbon_cuffs`
    t11_glv = _scv_cuff_wraps(f"scv_{sex}_ribbon_cuffs", p_t11_robe, f0=0.46, f1=0.95, add_bangles=True, bangle_paint=p_copper)
    _tag_pbr(t11_glv[0], pattern="scyvoi/fire-bloom", pat_albedo_mix=0.65)
    entries.append(_scv_compile(f"scv_{sex}_ribbon_cuffs", "Prayer-Silk Ribbon Cuffs & Copper Bell Bangles", "gloves", t11_glv))

    # legs: `ember_skirt_trews` (`legged=False` — flowing shaman ritual skirt!)
    p_t11_sk = P("scv_soot_felt", 0.04, [
        B("bottom", 0.0, 0.28, "scv_cold_flame", "scv_fire_ochre", "scv_ember_red", 0.18),
    ], [PN(0.28, 0.92, "scv_fire_bloom", "scv_ember_red", "scv_soot_felt", 0.22)], fabric=WOOL)
    t11_skirt = torso_tube(f"scv_{sex}_ember_skirt", core.ANKLE + 0.095, core.WAIST + 0.024, ease=0.024,
                           paint=p_t11_sk, n=52, rows=18, hang_from=core.WAIST - 0.02, flare=0.115)
    _tag_pbr(t11_skirt, pattern="scyvoi/fire-bloom", pat_albedo_mix=0.62)
    entries.append(_scv_compile(f"scv_{sex}_ember_skirt_trews", "Layered Fire-Bloom & Cold-Flame Kam Ritual Skirt", "legs",
                                [t11_skirt], legged=False))

    # feet: `ritual_etik`
    p_t11_etik = P("scv_ember_red", 0.03, [B("top", 0.0, 0.18, "solid", "scv_slag_copper")], fabric="leather.buckskin")
    t11_ft = _scv_boots(f"scv_{sex}_ritual_etik", p_char_l, p_t11_etik, cuff_paint=p_copper, upturned_etik_paint=p_copper)
    entries.append(_scv_compile(f"scv_{sex}_ritual_etik", "Copper-Belled Ritual Kam Etik Boots", "feet", t11_ft))

    # back: `tamga_shaman_drum`
    t11_pad, t11_anc = _dorsal_pad(f"scv_{sex}_tamga_shaman_drum", p_soot_f, size=(0.20, 0.042, 0.24), host_torso=t11_coat)
    p_t11_drum = P("scv_bleached_felt", 0.03, [], [PN(0.0, 1.0, "scv_tamga_felt", "scv_ember_red", "scv_bleached_felt", 0.20)], fabric="leather.buckskin")
    t11_drum = rosette(f"scv_{sex}_kam_drum", t11_anc + np.array([0.0, 0.026, 0.015]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                       radius=0.175, paint=p_t11_drum, n=28, thick=0.042, rigid_joint="Spine2")
    _tag_pbr(t11_drum, pattern="scyvoi/borunsa-tamga-felt", pat_albedo_mix=0.75)
    t11_beater = tube(f"scv_{sex}_drum_beater",
                      [t11_anc + np.array([-0.10, 0.044, -0.09]), t11_anc + np.array([0.10, 0.046, 0.10])],
                      [0.010, 0.018], p_copper, n=10, rigid_joint="Spine2")
    entries.append(_scv_compile(f"scv_{sex}_tamga_shaman_drum", "Tamga-Painted Steppe Kam Frame Drum & Beater", "back",
                                _lock_dorsal([*t11_pad, t11_drum, t11_beater])))

    # =======================================================================================================
    # TIER 12: `borunsa_vardo_khan` (0.04)
    # =======================================================================================================
    p_t12_ast = P("scv_astrakhan", 0.03, fabric="fur.astrakhan")
    p_t12_broc = P("scv_crimson_silk", 0.03, [
        B("bottom", 0.0, 0.22, "scv_applique_roof", "scv_gilt_gold", "scv_crimson_silk", 0.16),
    ], [PN(0.22, 0.90, "scv_med_salamander", "scv_gilt_gold", "scv_crimson_silk", 0.20)], fabric="cloth.brocade.damask")

    # head: `khan_bork` (`covers_hair=True`, astrakhan `fur: "astrakhan"` crown-hat + gilt tamga aigrette; spherical dome!)
    t12_dome = _spherical_skull_dome(f"scv_{sex}_khan_bork_dome", p_t12_broc, f_brow=0.65, f_low=-0.08, ease=0.0180, crown_lift=0.0195)
    _tag_pbr(t12_dome, pattern="scyvoi/applique-roof", pat_albedo_mix=0.58, roughness=0.42)
    t12_cuff = crown_band(f"scv_{sex}_khan_bork_astrakhan", p_t12_ast, f0=0.61, f1=0.86, ease=0.0235, flare=0.014, rows=7, n=42)
    _tag_pbr(t12_cuff, fur="astrakhan", roughness=0.82)
    p_aig_base = _nearest_pt(t12_cuff.P.reshape(-1, 3), a_h + up_h * (0.76 * h_span) + fwd_h * 0.14)
    t12_aig_boss = rosette(f"scv_{sex}_khan_aigrette_boss", p_aig_base + fwd_h * 0.003, fwd_h, rgt_h, radius=0.024, paint=p_gilt, n=14, thick=0.010, rigid_joint="Head")
    t12_aig_plume = tube(f"scv_{sex}_khan_aigrette_plume", [
        p_aig_base + up_h * 0.004,
        p_aig_base + up_h * 0.052 + fwd_h * 0.006,
        p_aig_base + up_h * 0.092 - fwd_h * 0.008,
    ], [0.009, 0.013, 0.003], P("white", 0.02, fabric="cloth.silk"), n=8, rigid_joint="Head")
    _tag_pbr(t12_aig_boss, metallic=0.95, roughness=0.20)
    entries.append(_scv_compile(f"scv_{sex}_khan_bork", "Royal Astrakhan Börk Crown-Hat & Gilt Tamga Aigrette", "head",
                                [t12_dome, t12_cuff, t12_aig_boss, t12_aig_plume], covers_hair=True))

    # torso: `vardo_khalat` (`scyvoi/medallion-salamander` + `scyvoi/applique-roof` royal brocade + gilt pectoral)
    t12_khalat = torso_tube(f"scv_{sex}_vardo_khalat_coat", core.ANKLE + 0.16, core.TOP - 0.004, ease=0.025,
                            paint=p_t12_broc, n=52, hang_from=core.WAIST - 0.02, flare=0.088 if sex == "f" else 0.072, rows=24)
    _tag_pbr(t12_khalat, pattern="scyvoi/medallion-salamander", pat_albedo_mix=0.65, roughness=0.42)
    t12_slv = _scv_sleeves(f"scv_{sex}_vardo_khalat", p_t12_broc, ease=0.018)
    _tag_pbr(t12_slv, pattern="scyvoi/applique-roof", pat_albedo_mix=0.62, roughness=0.44)
    _pre_expand_trunk_for_sleeves(t12_khalat, t12_slv)
    t12_fur_collar = _proud_shawl(f"scv_{sex}_vardo_astrakhan_collar", 0.120, p_t12_ast, [t12_khalat], drop=0.096)
    _tag_pbr(t12_fur_collar, fur="astrakhan", roughness=0.82)
    t12_pec = _centerline_disc(f"scv_{sex}_vardo_gilt_pec", 0.56 * core.TOP + 0.44 * core.WAIST, 0.044, p_gilt, [t12_khalat, t12_fur_collar])
    _tag_pbr(t12_pec, pattern="scyvoi/medallion-salamander", pat_albedo_mix=0.45, metallic=0.95, roughness=0.20)
    t12_belt = _proud_belt(f"scv_{sex}_vardo_gilt_belt", core.WAIST - 0.046, core.WAIST + 0.028, p_gilt, [t12_khalat, t12_fur_collar])
    _tag_pbr(t12_belt, metallic=0.92, roughness=0.24)
    entries.append(_scv_compile(f"scv_{sex}_vardo_khalat", "Chief's Vardo Brocade Khalat, Astrakhan Mantle & Gilt Pectoral", "torso",
                                [t12_khalat, stand_collar(f"scv_{sex}_vardo_khalat", p_gilt, high=0.030), *t12_slv, t12_fur_collar, t12_pec, t12_belt]))

    # gloves: `gilt_bazuband`
    t12_glv = pf.forged_vambraces(f"scv_{sex}_gilt_bazuband", p_gilt, trim_paint=p_bronze, couter=True)
    _tag_pbr(t12_glv, metallic=0.94, roughness=0.22, relief="watered_fluted")
    entries.append(_scv_compile(f"scv_{sex}_gilt_bazuband", "Damascened Gilt-Bronze Khagan Bazuband", "gloves", t12_glv))

    # legs: `silk_riding_shalwar` (`legged=True`)
    p_t12_leg = P("scv_applique_blue", 0.03, [
        B("bottom", 0.0, 0.18, "scv_applique_roof", "scv_gilt_gold", "scv_crimson_silk", 0.14),
    ], fabric="cloth.brocade.damask")
    t12_legs = _scv_trousers(f"scv_{sex}_silk_riding_shalwar", p_t12_leg, bag=0.010)
    _tag_pbr(t12_legs, pattern="scyvoi/applique-roof", pat_albedo_mix=0.52, roughness=0.44)
    entries.append(_scv_compile(f"scv_{sex}_silk_riding_shalwar", "Royal Brocade Silk Riding Shalwar", "legs", t12_legs, legged=True))

    # feet: `crimson_gilt_etik`
    p_t12_etik = P("scv_crimson_silk", 0.03, [B("top", 0.0, 0.20, "solid", "scv_gilt_gold")], fabric="leather.polished")
    t12_ft = _scv_boots(f"scv_{sex}_crimson_gilt_etik", p_gilt, p_t12_etik, cuff_paint=p_gilt, top=0.40, upturned_etik_paint=p_gilt)
    entries.append(_scv_compile(f"scv_{sex}_crimson_gilt_etik", "Crimson Morocco-Leather & Gilt-Heel Royal Etik", "feet", t12_ft))

    # back: `tugh_horsetail_standard`
    t12_pad, t12_anc = _dorsal_pad(f"scv_{sex}_tugh_horsetail_standard", p_t12_broc, size=(0.20, 0.044, 0.24), host_torso=t12_khalat)
    _tag_pbr(t12_pad, pattern="scyvoi/medallion-salamander", pat_albedo_mix=0.55)
    t12_tugh_parts: List[Part] = [*t12_pad]
    for sgn, col_tail in ((-1.0, "scv_horsehair_red"), (1.0, "scv_bleached_felt")):
        px_t = sgn * 0.068
        pole_t = tube(f"scv_{sex}_tugh_pole_{'L' if sgn < 0 else 'R'}",
                      [t12_anc + np.array([px_t, 0.018, -0.10]), t12_anc + np.array([px_t * 1.12, 0.026, 0.38])],
                      [0.014, 0.011], p_gilt, n=10, rigid_joint="Spine2")
        fin_t = rosette(f"scv_{sex}_tugh_finial_{'L' if sgn < 0 else 'R'}",
                        t12_anc + np.array([px_t * 1.12, 0.026, 0.385]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                        radius=0.026, paint=p_gilt, n=12, thick=0.014, rigid_joint="Spine2")
        tail_t = tube(f"scv_{sex}_tugh_tail_{'L' if sgn < 0 else 'R'}", [
            t12_anc + np.array([px_t * 1.12, 0.032, 0.36]),
            t12_anc + np.array([px_t * 1.20, 0.048, 0.22]),
            t12_anc + np.array([px_t * 1.16, 0.044, 0.08]),
        ], [0.020, 0.034, 0.012], P(col_tail, 0.03, fabric=WOOL), n=12, rigid_joint="Spine2")
        _tag_pbr([pole_t, fin_t], metallic=0.94, roughness=0.22)
        t12_tugh_parts.extend([pole_t, fin_t, tail_t])
    entries.append(_scv_compile(f"scv_{sex}_tugh_horsetail_standard", "Twin Gilt-Flame & Horsetail Khagan Tugh Standard", "back",
                                _lock_dorsal(t12_tugh_parts)))

    return entries


def _build_people_entry() -> Dict[str, Any]:
    """Assemble the complete `peoples.json`-compatible `scyvoi` (`Borunsa`) cultural record."""
    def _outfits_for(s: str) -> Dict[str, Any]:
        return {
            "kraal_felt_herder": {
                "head":   f"scv_{s}_felt_kalpak",
                "torso":  f"scv_{s}_kraal_deel",
                "gloves": f"scv_{s}_herder_wraps",
                "legs":   f"scv_{s}_steppe_shalwar",
                "feet":   f"scv_{s}_upturned_etik",
                "back":   f"scv_{s}_kumis_flask",
                "hold":   {"R": "msh_scyvoi_salamander_goad"},
            },
            "fire_season_outrider": {
                "head":   f"scv_{s}_cinder_kalpak",
                "torso":  f"scv_{s}_outrider_kaftan",
                "gloves": f"scv_{s}_riding_cuffs",
                "legs":   f"scv_{s}_leather_chaps",
                "feet":   f"scv_{s}_stirrup_boots",
                "back":   f"scv_{s}_gorytos_bowcase",
                "hold":   {"R": "msh_scyvoi_horn_bow", "both": True},
            },
            "salamander_wrangler": {
                "head":   f"scv_{s}_scute_cap",
                "torso":  f"scv_{s}_wrangler_jerkin",
                "gloves": f"scv_{s}_asbestos_hide_gauntlets",
                "legs":   f"scv_{s}_scute_chaps",
                "feet":   f"scv_{s}_ash_boots",
                "back":   f"scv_{s}_chain_pitch_harness",
                "facepaint": {"style": "ash_gold_pillar", "color1": "#241d19", "color2": "#cf6e1c", "amount": 0.50},
                "hold":   {"R": "msh_scyvoi_salamander_goad", "L": "msh_scyvoi_salamander_kalkan"},
            },
            "applique_tent_weaver": {
                "head":   f"scv_{s}_applique_toque",
                "torso":  f"scv_{s}_applique_chuba",
                "gloves": f"scv_{s}_weaver_bangles",
                "legs":   f"scv_{s}_indigo_trousers",
                "feet":   f"scv_{s}_embroidered_etik",
                "back":   f"scv_{s}_felt_roll",
                "hold":   {"R": "msh_scyvoi_steppe_sabre"},
            },
            "demir_kiln_smelter": {
                "head":   f"scv_{s}_slag_visor_cap",
                "torso":  f"scv_{s}_kiln_apron_coat",
                "gloves": f"scv_{s}_forge_mitts",
                "legs":   f"scv_{s}_soot_breeches",
                "feet":   f"scv_{s}_iron_toe_boots",
                "back":   f"scv_{s}_bellows_ingot_pack",
                "facepaint": {"style": "tear_blades", "color1": "#181615", "color2": "#9e4d28", "amount": 0.65},
                "hold":   {"R": "msh_scyvoi_ebon_mace"},
            },
            "gol_trigon_horse_archer": {
                "head":   f"scv_{s}_wolf_malakhai",
                "torso":  f"scv_{s}_kazaghand",
                "gloves": f"scv_{s}_archer_bracers",
                "legs":   f"scv_{s}_riding_wool_trews",
                "feet":   f"scv_{s}_horseman_boots",
                "back":   f"scv_{s}_steppe_quiver",
                "facepaint": {"style": "seeker_chevrons", "color1": "#8f2219", "color2": "#de9b24", "amount": 0.45},
                "hold":   {"R": "msh_scyvoi_horn_bow", "both": True},
            },
            "baelu_redoubt_warden": {
                "head":   f"scv_{s}_bronze_shishak",
                "torso":  f"scv_{s}_baelu_coat",
                "gloves": f"scv_{s}_scale_vambraces",
                "legs":   f"scv_{s}_tasset_shalwar",
                "feet":   f"scv_{s}_garrison_boots",
                "back":   f"scv_{s}_round_shield_strap",
                "facepaint": {"style": "war_tears", "color1": "#b83418", "color2": "#1c1918", "amount": 0.50},
                "hold":   {"R": "msh_scyvoi_steppe_sabre", "L": "msh_scyvoi_wicker_kalkan"},
            },
            "chariot_fire_lancer": {
                "head":   f"scv_{s}_plumed_chariot_helm",
                "torso":  f"scv_{s}_ember_lamellar",
                "gloves": f"scv_{s}_splint_bazuband",
                "legs":   f"scv_{s}_lamellar_cuisses",
                "feet":   f"scv_{s}_charioteer_greaves",
                "back":   f"scv_{s}_naphtha_javelin_case",
                "facepaint": {"style": "ash_gold_pillar", "color1": "#c85a1e", "color2": "#1c1918", "amount": 0.65},
                "hold":   {"R": "msh_scyvoi_fire_lance", "L": "msh_scyvoi_salamander_kalkan"},
            },
            "sinsun_drum_gladiator": {
                "head":   f"scv_{s}_drum_arena_helm",
                "torso":  f"scv_{s}_gladiator_harness",
                "gloves": f"scv_{s}_manica_blade_guard",
                "legs":   f"scv_{s}_arena_loin_kilt",
                "feet":   f"scv_{s}_bronze_shin_greaves",
                "back":   f"scv_{s}_arena_trophy_chains",
                "facepaint": {"style": "voth_jaguar", "color1": "#b83418", "color2": "#54196b", "amount": 0.75},
                "hold":   {"R": "msh_scyvoi_steppe_sabre", "L": "msh_scyvoi_salamander_kalkan"},
            },
            "fort_ebon_iron_cataphract": {
                "head":   f"scv_{s}_ebon_mask_helm",
                "torso":  f"scv_{s}_ebon_cataphract_coat",
                "gloves": f"scv_{s}_ebon_gauntlets",
                "legs":   f"scv_{s}_steel_tassets",
                "feet":   f"scv_{s}_laminar_sabatons",
                "back":   f"scv_{s}_pennant_lance_socket",
                "hold":   {"R": "msh_scyvoi_ebon_mace", "L": "msh_scyvoi_wicker_kalkan"},
            },
            "ember_oracle_kam": {
                "head":   f"scv_{s}_kam_flame_crown",
                "torso":  f"scv_{s}_kam_mirror_robe",
                "gloves": f"scv_{s}_ribbon_cuffs",
                "legs":   f"scv_{s}_ember_skirt_trews",
                "feet":   f"scv_{s}_ritual_etik",
                "back":   f"scv_{s}_tamga_shaman_drum",
                "facepaint": {"style": "halo_star_dots", "color1": "#de9b24", "color2": "#e8dfcf", "amount": 0.80},
                "hold":   {"R": "msh_scyvoi_fire_lance"},
            },
            "borunsa_vardo_khan": {
                "head":   f"scv_{s}_khan_bork",
                "torso":  f"scv_{s}_vardo_khalat",
                "gloves": f"scv_{s}_gilt_bazuband",
                "legs":   f"scv_{s}_silk_riding_shalwar",
                "feet":   f"scv_{s}_crimson_gilt_etik",
                "back":   f"scv_{s}_tugh_horsetail_standard",
                "hold":   {"R": "msh_scyvoi_steppe_sabre", "L": "msh_scyvoi_salamander_kalkan"},
            },
        }

    return {
        "id": "scyvoi",
        "aliases": ["borunsa"],
        "name": "Scyvoi · Borunsa Fire-Nomads",
        "note": (
            "Semi-nomadic Borunsa fire-steppe confederations of the SE Crater-Drylands (-391 m, 1.68 atm; LORE.md §6.12, §6.17; "
            "Boruntun Turkish-Jurchen tongue): salamander wranglers, Baelu redoubt wardens, Demir-Borunsa Fort Ebon salvage-steel "
            "cataphracts, Göl-Borunsa horse-archers, Sinsun-Uch Drum gladiators, and Chief's Vardo Khagans (12 symmetric M+F tiers)."
        ),
        "scale": 1.0,
        "ancestry": {
            "african":   [0.02, 0.14],
            "asian":     [0.45, 0.78],
            "caucasian": [0.22, 0.50],
        },
        "skin": ["#c4946c", "#b07f58", "#966644", "#7a5034"],
        "hair": ["#161210", "#221a15", "#32241c", "#443022"],
        "eyes": ["#3b2414", "#54341c", "#6c4824", "#4b422a"],
        "grey": 0.52,
        "beard": 0.55,
        "morph": {
            "muscle": [0.10, 0.72],
            "weight": [-0.20, 0.40],
            "cheek-bones-decr-incr": [0.15, 0.65],
            "eye-eyefold-angle-down-up": [0.05, 0.55],
        },
        "styles": {
            "male": [
                "hair_s2_07_oselepets_forelock",
                "hair_s5_06_shaved_forehead_queue",
                "hair_s5_07_shaved_thick_nape_braid",
                "hair_s5_09_high_shaved_long_queue",
                "hair_s2_09_shaved_side_braid",
                "hair_barb_10_half_topknot_braided_mane",
                "braid01",
                "ponytail01",
                "fourstrandbraid",
            ],
            "female": [
                "hair_f1_03_twin_shoulder_braids",
                "hair_f2_04_coiled_ram_ear_buns",
                "hair_f5_07_thick_twin_dutch_braids",
                "hair_f1_02_single_back_braid",
                "hair_f2_02_looped_ear_braids",
                "hair_cf_04_parted_twin_back_braids",
                "braid01",
                "fourstrandbraid",
            ],
        },
        "tiers": SCYVOI_TIERS,
        "tier_labels": SCYVOI_TIER_LABELS,
        "outfits": {
            "male": _outfits_for("m"),
            "female": _outfits_for("f"),
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    with scyvoi_motif_scope():
        print("[scyvoi_native] Building 7 rigid held weapons & shields...")
        props_list = build_scyvoi_props()

        print("[scyvoi_native] Compiling 72 mpfb_male Borunsa garments (12 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_scyvoi_for_sex("m")

        print("[scyvoi_native] Compiling 72 mpfb_female Borunsa garments (12 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_scyvoi_for_sex("f")

    people_entry = _build_people_entry()
    tier_sum = round(sum(float(w) for _, w in people_entry["tiers"]), 6)
    assert abs(tier_sum - 1.0) < 1e-6, f"Tier shares sum to {tier_sum} != 1.0!"
    assert len(male_items) == 72 and len(female_items) == 72, f"Expected 72M+72F, got {len(male_items)}M+{len(female_items)}F!"
    assert len(props_list) == 7, f"Expected 7 props, got {len(props_list)}!"

    # Verify every outfit slot & prop reference resolves 100%
    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    p_ids = {pr["id"] for pr in props_list}
    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
            for hk in ("R", "L"):
                if hk in outf.get("hold", {}):
                    assert outf["hold"][hk] in p_ids, f"Missing prop {outf['hold'][hk]} in {sex_key}.{tid}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="scyvoi",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
