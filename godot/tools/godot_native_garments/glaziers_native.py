"""Godot-Native Laitwal Glaziers (`glaziers` · *The Mara*) Wardrobe Kit (`glaziers_native.py`).

Builds the complete 100%-bespoke Godot-native v2 1K PBR + `UV2`-beveled `glaziers` cultural kit
directly into `godot/data/characters/`:
  - 10 symmetric `mpfb_male` + `mpfb_female` tiers x 6 slots = 120 rigged 1K PBR garments
    (`60` `mpfb_male` + `60` `mpfb_female` `glz_{m,f}_*.{glb,gshapes.bin}`)
  - Isolated culture manifest (`godot/tools/godot_native_garments/out/glaziers_manifest.json`)
  - Zero files written or modified in `core/charactermodels/`!

Canonical Lore & Material Culture (`kits/tungang/PLAN.md` §1.4–1.5, `settlements/lightwall/PLAN.md`, `LORE.md` §6.13):
  - Orientalized Tungang–Xanadu diaspora of `Lāitwāl` (`Lightwall`), `Opal-Ford`, & `Iridescent`:
    compact `0.94`-scale nocturnal-eyed (`eye-scale-decr-incr: [0.75, 1.0]`) opal-miners, potch-delvers,
    leaded moonglass cutters, molten glassblowers (*gāphars*), crystal-opal lens-grinders, and *Mara* *loj*
    stewards with pale colourless skin, cropped brow-clearing hair (`beard: 0`), and **long bare tactile
    fingertips** (100% of `slot='gloves'` pieces use open-fingertip palm wraps, brass jeweler's wrist-guards,
    or knuckle-stop furnace heat-shields so bare fingertips & fingernails remain exposed).
  - Unlocks v2 Forward+ `CLEARCOAT` (`0.90` on `glass.moonglass.leaded`, `0.84` + `ANISOTROPY` on
    `stone.ammolite.opalshell`, `0.82` on `beads.glass`), `EMISSION` on moonglass & lamp-code lanterns,
    and authentic `glazier/*`, `xanadu/*`, and `common/zellige-*` 1K PBR pattern sheets.

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/glaziers_native.py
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
from garments.core import Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame, surface_out, chest_front
from garments.paint import P, B, PN, COTTON, WOOL
from garments.types.torso import torso_tube, stand_collar, collar_disc, band
from garments.types.limbs import limb_tube, sleeve, trousers
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, head_rings, crown_band, brim, horn, wing
from garments.types.accoutrements import blob, tube as _acc_tube, rosette, strap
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
# 1. LAITWAL GLAZIERS (`glaziers`) PALETTE & ON-DISK PATTERN BINDINGS (`glazier/*`, `xanadu/*`, `common/*`)
# ===========================================================================================================
GLZ_PALETTE_HEX = {
    "glz_lime_white":     "#eae6dc",
    "glz_potch_milk":     "#dce6e8",
    "glz_moonglass":      "#bfd8de",
    "glz_tarn_celadon":   "#8fb6a8",
    "glz_cholet_teal":    "#237d7c",
    "glz_cholet_rose":    "#b83c58",
    "glz_cholet_saffron": "#df9b28",
    "glz_alecap_purple":  "#552864",
    "glz_ebad_indigo":    "#1c2c54",
    "glz_order_blue":     "#1f4c86",
    "glz_peacock_silk":   "#165b68",
    "glz_steward_orange": "#c8783e",
    "glz_bead_shine":     "#e2e2da",
    "glz_wax_charcoal":   "#383a3e",
    "glz_basalt_slate":   "#4a4e54",
    "glz_fungus_oat":     "#cbbba0",
    "glz_fungus_tan":     "#a8906c",
    "glz_fungus_dark":    "#6e5c44",
    "glz_tyre_soot":      "#222326",
    "glz_came_copper":    "#b6633c",
    "glz_loupe_brass":    "#c69846",
    "glz_xanadu_gilt":    "#e5b642",
    "glz_paktong_silver": "#c9cfd4",
    "glz_black_opal":     "#183848",
    "glz_fire_opal":      "#d95b2b",
    "glz_glare_visor":    "#1e262c",
    "glz_cobalt_visor":   "#162c5e",
    "glz_lamp_amber":     "#f0a63a",
    "glz_lamp_glowcap":   "#9fe8c0",
}

GLZ_PATTERNS = {
    "glz_cholet_front":      "glazier/cholet-front",
    "glz_vein_register":     "glazier/vein-register",
    "glz_pangden_stripe":    "xanadu/cholet-pangden-stripe",
    "glz_moonglass_opal":    "xanadu/moonglass-opal",
    "glz_khalat_wheel":      "xanadu/khalat-wheel-brocade",
    "glz_prismarchy_wheel":  "xanadu/prismarchy-eight-spoke",
    "glz_haft_rangi":        "xanadu/haft-rangi",
    "glz_mosaic_brocade":    "xanadu/xanadu-mosaic-brocade",
    "glz_two_horns":         "xanadu/two-horns-brocade",
    "glz_zellige_star":      "xanadu/zellige-star",
    "glz_zellige_blue":      "common/zellige-blue",
    "glz_zellige_lotus":     "common/zellige-lotus-teal",
    "glz_zellige_rosette":   "common/zellige-rosette-colour",
}
_GLZ_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 2048:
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
        rgh = np.full((size, size), 0.72, dtype=np.float32)

    res = {"albedo_lin": alb_lin, "normal_xyz": n_xyz, "roughness": rgh}
    _compiler._PATTERN_PBR_CACHE[key] = res
    return res


def _lfs_load_library_pbr(lib_id: str, size: int = 256) -> Optional[Dict[str, Any]]:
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


def verify_glazier_patterns() -> None:
    for k, rel in GLZ_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing Glazier/Xanadu pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_glz_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.25) -> np.ndarray:
    if key not in _GLZ_MOTIF_CACHE:
        rel = GLZ_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _GLZ_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _GLZ_MOTIF_CACHE[key]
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
def glazier_motif_scope():
    verify_glazier_patterns()
    register_palette(GLZ_PALETTE_HEX)
    orig_motif = paint_mod.motif
    orig_pat_loader = _compiler.load_pattern_pbr
    orig_lib_loader = _compiler.load_library_pbr

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in GLZ_PATTERNS:
            return _sample_glz_motif(base, w, h, fg, bg, aspect=aspect)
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
# 2. GEOMETRY, CONFORMANCE & TACTILE OPEN-FINGERTIP HELPERS (`garments-and-armor.md`)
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
    if isinstance(parts_or_part, dict):
        d = dict(parts_or_part)
        cur = dict(d.get("_pbr") or {})
        cur.update(pbr_kwargs)
        d["_pbr"] = cur
        return d
    for pt in _flat([parts_or_part]):
        if isinstance(pt, dict):
            cur = dict(pt.get("_pbr") or {})
            cur.update(pbr_kwargs)
            pt["_pbr"] = cur
        else:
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
    """Pre-expand trunk armscyes BEFORE conforming collars, aprons, sashes, baldrics, or belts."""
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


def _glz_sleeves(gid: str, paint: Any, ease: float = 0.0155, ease_end: float = 0.0078, f_end: float = 0.84, rows: int = 13, n: int = 28) -> List[Part]:
    """Tapered 28-col sleeves (`ease_end = 0.0078`) tucked cleanly inside fingerless wrist-wraps/cuffs."""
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


def _proud_shawl(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.088, scallop: float = 0.0, clearance: float = 0.0098) -> Part:
    """Wide collar/yoke clamped medial to `|x| <= acromion - 6 mm` with `role='band'` (`Idle` clavicle-dive proof!)."""
    sh = collar_disc(name, min(float(width), 0.120), paint, drop=min(float(drop), 0.100),
                     rows=9, n=52, scallop=scallop, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    R_s, C_s = sh.P.shape[:2]
    x_acromion = abs(float(J("LeftArm")[0])) - 0.006
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.090 + (x_acromion - 0.090) * (u_r ** 0.75)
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


def _proud_crossed_sash(name: str, paint: Any, host_parts: Any, width: float = 0.052, clearance: float = 0.0098) -> Part:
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


def _proud_front_apron(name: str, z_bot: float, z_top: float, paint: Any, host_parts: Any, width: float = 0.28, clearance: float = 0.0095) -> Part:
    """Contoured `26 x 29` front glass-cutter / furnace / tarn-wading apron seated `+9.5 mm` proud of host trunk."""
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    half_ang = max(0.20, min(0.54, width * 1.40))
    rows, cols = 26, 29
    zs = np.linspace(z0, z1, rows)
    angs = np.linspace(math.pi - half_ang, math.pi + half_ang, cols)
    surf = _dense_surface_pts(host_parts)
    Q = np.zeros((rows, cols, 3), dtype=np.float64)
    for r_i, zz in enumerate(zs):
        c_sp = spine_at(max(zz, core.CROTCH + 0.04))
        c2 = c_sp[:2]
        z_m = (np.abs(surf[:, 2] - zz) <= 0.024) if surf is not None else np.zeros(0, dtype=bool)
        tv = surf[z_m] if (surf is not None and z_m.any()) else surf
        tv_d = (tv[:, :2] - c2[None, :]) if tv is not None else None
        tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1]) if tv_d is not None else None
        for c_i, an in enumerate(angs):
            u_dir = np.array([math.sin(an), math.cos(an)])
            h_sk = first_hit(c_sp, np.array([u_dir[0], u_dir[1], 0.0]), bvh=core.BVH_T) or 0.125
            r_req = float(h_sk) + 0.025
            if tv_d is not None and len(tv_d):
                sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.16)
                if sec.any():
                    r_req = max(r_req, float(tv_r[sec].max()) + clearance)
            Q[r_i, c_i] = [c2[0] + u_dir[0] * r_req, c2[1] + u_dir[1] * r_req, zz]
    r_waist = int(np.argmin(np.abs(zs - (core.WAIST - 0.02))))
    for r_i in range(r_waist + 1, rows):
        c_cur = spine_at(max(zs[r_i], core.CROTCH + 0.04))[:2]
        c_prv = spine_at(max(zs[r_i - 1], core.CROTCH + 0.04))[:2]
        dz_step = max(0.0, float(zs[r_i - 1] - zs[r_i]))
        for c_i in range(cols):
            d_cur = Q[r_i, c_i, :2] - c_cur
            d_prv = Q[r_i - 1, c_i, :2] - c_prv
            rc = float(np.linalg.norm(d_cur))
            rp = float(np.linalg.norm(d_prv))
            want_r = rp + 0.11 * dz_step
            if rc < want_r and rc > 1e-6:
                Q[r_i, c_i, :2] = c_cur + d_cur * (want_r / rc)
    grp = ["helper-skirt" if float(Q[i, :, 2].mean()) < (core.CROTCH + 0.02) else "body" for i in range(rows)]
    pt = Part(name, Q, False, grp, paint, role="drape")
    pt.no_conform = True
    if z1 < core.CROTCH + 0.02:
        z_sp_mid = 0.5 * (float(J("Spine")[2]) + float(J("Spine1")[2])) - 0.015
        r_cl = int(np.argmin(np.abs(zs - z_sp_mid)))
        if r_cl < rows - 2:
            pt.cloth = {"start": r_cl, "stiff": 0.14, "layer": 2}
    return pt


def _centerline_disc(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any, x_off: float = 0.0, thick: float = 0.009) -> Part:
    """Snap pectoral badge/buckle/cabochon (`+4.0 mm` proud) directly onto host surface so female sternum never floats."""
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
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=14, thick=thick)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _hip_pouch(name: str, belt_pt: Part, ang_deg: float, width: float, height: float, depth: float, paint: Any) -> Part:
    """Snap belt pouch/tool onto belt outer perimeter (`+10 mm` proud)."""
    mid_row = belt_pt.P[belt_pt.P.shape[0] // 2]
    pz = float(mid_row[:, 2].mean())
    c2 = spine_at(pz)[:2]
    rad = math.radians(ang_deg)
    d = np.array([math.sin(rad), -math.cos(rad), 0.0], dtype=np.float64)
    d /= np.linalg.norm(d)
    rel = mid_row[:, :2] - c2[None, :]
    best_j = int(np.argmax((rel[:, 0] * d[0] + rel[:, 1] * d[1]) / np.maximum(np.hypot(rel[:, 0], rel[:, 1]), 1e-6)))
    p_base = mid_row[best_j] + d * (0.5 * depth + 0.004) + np.array([0.0, 0.0, -0.30 * height])
    side = np.cross(np.array([0.0, 0.0, 1.0]), d)
    side /= np.linalg.norm(side)
    n = 14
    ring = []
    for a in np.linspace(0.0, 2.0 * math.pi, n, endpoint=False):
        ca, sa = math.cos(a), math.sin(a)
        k = 0.82 * (1.0 / max(abs(ca), abs(sa))) + 0.18 * (1.0 / math.hypot(ca, sa))
        ring.append(side * (ca * k * width * 0.5) + d * (sa * k * depth * 0.5))
    ring_arr = np.array(ring, dtype=np.float64)
    rows = []
    for dz, sc in ((height * 0.5, 0.06), (height * 0.5, 1.0), (0.0, 1.0), (-height * 0.5, 1.0), (-height * 0.5, 0.06)):
        rows.append(p_base + np.array([0.0, 0.0, dz]) + ring_arr * sc)
    pt = Part(name, np.array(rows), True, ["body"] * len(rows), paint, rigid_joint="Hips", role="accessory")
    pt.no_conform = True
    return pt


def _glz_open_fingertip_gloves(
    gid: str,
    cuff_paint: Any,
    palm_paint: Any,
    f0: float = 0.54,
    add_rings: bool = False,
    ring_paint: Any = None,
    dorsal_shield_paint: Any = None,
) -> List[Part]:
    """Tactile Glazier wrist-wraps / jeweler's wrist-guards / knuckle-stop furnace shields.
    NEVER emits `_finger_` tubes — bare fingertips & `Human.fingernails` stay 100% exposed!
    """
    out: List[Part] = []
    for side in (L, R):
        c28 = sleeve(f"{gid}_cuff_{side[0]}", side, cuff_paint, f0=f0, f1=0.98,
                     ease=0.0085, flare=0.003, rows=8, n=28)
        c28.role = "cuff"
        c28.side = side[0]
        R_c = c28.P.shape[0]
        for r_i in range(R_c):
            ctr = c28.P[r_i].mean(axis=0)
            d = c28.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            boost = 0.0040 if r_i == R_c - 1 else (0.0080 if r_i == 0 else 0.0072)
            c28.P[r_i] = ctr + d * ((nrm + boost) / np.maximum(nrm, 1e-6))
        out.append(c28)

        # Open-fingertip metacarpal palm wrap stopping at 0.86 of wrist-to-MCP knuckles
        w_pt = J(side + "Hand")
        idx1, pnk1 = J(side + "HandIndex1"), J(side + "HandPinky1")
        knuckles = 0.25 * (idx1 + J(side + "HandMiddle1") + J(side + "HandRing1") + pnk1)
        d_hand = knuckles - w_pt
        u_ax = d_hand / max(float(np.linalg.norm(d_hand)), 1e-6)
        x_ax = (idx1 - pnk1) - u_ax * float(np.dot(idx1 - pnk1, u_ax))
        x_ax /= max(float(np.linalg.norm(x_ax)), 1e-6)
        y_ax = np.cross(u_ax, x_ax)
        y_ax /= max(float(np.linalg.norm(y_ax)), 1e-6)
        rows = []
        for t in np.linspace(0.02, 0.86, 6):
            cc = w_pt + d_hand * float(t)
            rx = 0.041 + 0.005 * float(t)
            ry = 0.022 * (1.0 - 0.08 * float(t))
            rows.append([
                cc + x_ax * (math.cos(an) * rx) + y_ax * (math.sin(an) * ry)
                for an in np.linspace(0.0, 2.0 * math.pi, 22, endpoint=False)
            ])
        palm = Part(f"{gid}_palm_{side[0]}", np.array(rows), True, ["helper-tights"] * len(rows), palm_paint,
                    rigid_joint=side + "Hand", role="cuff", side=side[0])
        palm.is_arm = True
        out.append(palm)

        if add_rings and ring_paint is not None:
            for kb, fb in enumerate((0.68, 0.84)):
                bg = sleeve(f"{gid}_ring{kb}_{side[0]}", side, ring_paint, f0=fb - 0.035, f1=fb + 0.035,
                            ease=0.0162, flare=0.001, rows=4, n=28)
                bg.role = "cuff"
                bg.side = side[0]
                out.append(bg)

        if dorsal_shield_paint is not None:
            # Solidified dorsal metacarpal heat-deflector plate stopping before finger joints (`t <= 0.88`)
            sgn_d = 1.0 if float(y_ax[1]) < 0.0 else -1.0
            n_dors = y_ax * sgn_d
            Q_sh = np.zeros((5, 9, 3), dtype=np.float64)
            for ri_s, ts in enumerate(np.linspace(0.08, 0.88, 5)):
                cc_s = w_pt + d_hand * float(ts)
                for cj_s, a_s in enumerate(np.linspace(-0.42 * math.pi, 0.42 * math.pi, 9)):
                    Q_sh[ri_s, cj_s] = cc_s + x_ax * (math.sin(a_s) * 0.044) + n_dors * (math.cos(a_s) * 0.026 + 0.004)
            sh_pt = pf.solidify_plate_grid(
                f"{gid}_heatshield_{side[0]}", Q_sh, dorsal_shield_paint,
                ref_origin=w_pt, thick=0.0036, rim_lip=0.0014, rigid_joint=side + "Hand", role="cuff", side=side[0],
            )
            sh_pt.is_arm = True
            out.append(sh_pt)
    return out


def _glz_trousers(gid: str, paint: Any, ease: float = 0.013, ease_end: float = 0.0078, bag: float = 0.006, cuff: Optional[float] = None) -> List[Part]:
    cuff_use = (core.ANKLE + 0.026) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _glz_boots(
    gid: str,
    sole_paint: Any,
    shaft_paint: Any,
    cuff_paint: Any = None,
    top: float = 0.40,
    ease_top: float = 0.0090,
    upturned_etik_paint: Any = None,
) -> List[Part]:
    """Welt-matched Laitwal Ancient-tyre-sole boots + optional Xanadui upturned *etik* toe-scroll (`z >= 0.048 m`)."""
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=ease_top, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0015)

    if upturned_etik_paint is not None:
        for s_tag, s_full in (("L", "Left"), ("R", "Right")):
            foot_pt = next((p for p in bt if getattr(p, "name", "").endswith(f"_foot_{s_tag}")), None)
            if foot_pt is not None:
                v_ft = foot_pt.P.reshape(-1, 3)
                i_toe = int(np.argmin(v_ft[:, 1]))
                p_tip = v_ft[i_toe].copy()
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


def _spherical_turban_dome(
    name: str,
    paint: Any,
    f_brow: float = 0.64,
    f_low: float = 0.08,
    ease: float = 0.0180,
    crown_lift: float = 0.0190,
    bulge: float = 0.024,
    rows: int = 16,
    n: int = 40,
) -> Part:
    """Spherical center-fixed Xanadu–Mara turban dome (`<= +20.5 mm` above skull apex — zero spire distortion!)."""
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
            lat_swell = float(bulge) * (math.sin(math.pi * min(1.0, max(0.0, (u - 0.10) / 0.78))) ** 0.85) * math.cos(max(0.0, phi))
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
    pt_out = Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")
    pt_out.role = "headgear"
    return pt_out


def _outside_in_silica_veil(name: str, paint: Any, f_top: float = 0.40, f_bot: float = -0.08, span_pi: float = 0.50, clearance: float = 0.0185) -> Part:
    """Outside-in raycast wax-cloth silica dust / sun-glare veil (`>= +18.5 mm` nose clearance — oral-cavity proof!)."""
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    R_v, C_v = 12, 23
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
            drape = 0.0038 * (vf ** 1.3) * (0.5 + 0.5 * math.cos(az * 7.0))
            Q[ri, cj] = c_ax + d_r * (r_skin + clearance + drape)
    pt = Part(name, Q, False, ["body"] * R_v, paint, rigid_joint="Head", role="headgear")
    return pt


def _glz_goggles(
    gid: str,
    down: bool,
    strap_paint: Any,
    cup_paint: Any,
    rim_paint: Any,
    lens_paint: Any,
    over: float = 0.022,
    double_loupe: bool = False,
) -> List[Part]:
    """Brass-rimmed crystal-opal or dark smoked moonglass goggles (`down=True` on surface/furnace, `down=False` flipped up in caverns!).
    Uses outside-in raycasting so goggle cups never sink into eye sockets or clip turban folds.
    """
    a, b, up, bk, left = head_frame()
    a = a.copy()
    b = b.copy()
    a[0] = 0.0
    b[0] = 0.0
    f = 0.405 if down else 0.685
    c = a + (b - a) * f
    over_use = 0.008 if down else float(over)
    pts: List[Part] = []

    st = head_rings(f"{gid}_gstrap", f - 0.042, f + 0.042, 0.007 + over_use, strap_paint, n=36, rows=4)
    st.role = "headgear"
    pts.append(st)

    t_nose = first_hit(c - bk * 0.30, bk, maxd=0.30, bvh=core.BVH)
    h_nose = ((0.30 - float(t_nose)) if (t_nose is not None and 0.035 < (0.30 - float(t_nose)) < 0.195) else 0.106) + over_use
    ends = []
    for k, sx in enumerate((-1.0, 1.0)):
        p_sock = c + left * (0.033 * sx)
        d = -bk + left * (0.14 * sx)
        d /= np.linalg.norm(d)
        t_s = first_hit(p_sock + d * 0.30, -d, maxd=0.30, bvh=core.BVH)
        h_s = ((0.30 - float(t_s)) if (t_s is not None and 0.035 < (0.30 - float(t_s)) < 0.190) else 0.095) + over_use
        p0 = p_sock + d * (h_s - 0.004)
        p1 = p_sock + d * max(h_s + 0.020, h_nose + 0.002)
        cup = tube(f"{gid}_gcup{k}", [p0, p1], 0.027, cup_paint, n=14, rigid_joint="Head")
        rim = rosette(f"{gid}_grim{k}", p1, d, left, 0.029, rim_paint, n=14, thick=0.006, rigid_joint="Head")
        lens = rosette(f"{gid}_glens{k}", p1 + d * 0.0035, d, left, 0.022, lens_paint, n=14, thick=0.005, rigid_joint="Head")
        _tag_pbr(lens, clearcoat=(0.90, 0.07))
        for gp in (cup, rim, lens):
            gp.role = "headgear"
            pts.append(gp)
        if double_loupe and k == 0:
            # Articulated flip-out optician's secondary jewel-loupe barrel on right eye cup
            p_l2 = p1 + d * 0.014 - left * 0.010
            l_arm = rosette(f"{gid}_loupe_rim", p_l2, d, left, 0.017, rim_paint, n=12, thick=0.006, rigid_joint="Head")
            l_gl = rosette(f"{gid}_loupe_lens", p_l2 + d * 0.003, d, left, 0.013, lens_paint, n=12, thick=0.004, rigid_joint="Head")
            _tag_pbr(l_gl, clearcoat=(0.90, 0.07))
            l_arm.role = "headgear"
            l_gl.role = "headgear"
            pts.extend([l_arm, l_gl])
        ends.append(p1 - d * 0.006 - left * (0.020 * sx))
        d_tmp = -bk * 0.42 + left * (0.91 * sx)
        d_tmp /= np.linalg.norm(d_tmp)
        t_tmp = first_hit(c + d_tmp * 0.28, -d_tmp, maxd=0.28, bvh=core.BVH)
        h_tmp = ((0.28 - float(t_tmp)) if (t_tmp is not None and 0.035 < (0.28 - float(t_tmp)) < 0.180) else 0.090) + 0.007 + over_use
        tab = strap(f"{gid}_gtab{k}", [p1 - d * 0.008 + left * (0.023 * sx), c + d_tmp * h_tmp], 0.013, strap_paint, rigid_joint="Head")
        tab.role = "headgear"
        pts.append(tab)

    br_mid = c + up * 0.003 - bk * (h_nose + 0.004)
    br = strap(f"{gid}_gbridge", [ends[0], br_mid, ends[1]], 0.011, rim_paint, rigid_joint="Head")
    br.role = "headgear"
    pts.append(br)
    return pts


def _dorsal_pad(
    gid: str,
    pad_paint: Any,
    size: Tuple[float, float, float] = (0.19, 0.042, 0.23),
    z_center: Optional[float] = None,
) -> Tuple[List[Part], np.ndarray]:
    """Two-surface `_dorsal_pad` (`+12.0 mm` inner face, `+55.0 mm` outer face on `Spine2`) + flush `5x7` open lashing mat."""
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


def _glz_compile(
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
        pnt = getattr(pt, "paint", None)
        if isinstance(pnt, dict) and "_pbr" in pnt:
            merged = dict(pnt["_pbr"])
            merged.update(getattr(pt, "pbr", None) or {})
            pt.pbr = merged
    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture="glaziers",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    if slot == "gloves":
        # Tactile Glazier rule: open-fingertip wraps NEVER hide fingernails or bare fingertips!
        ent.pop("hide_parts", None)
    return ent


# ===========================================================================================================
# 3. TEN SYMMETRIC M+F LAITWAL GLAZIER TIERS (`10 x 6 = 60` pieces/body = `120` total)
# ===========================================================================================================
def build_glaziers_for_sex(sex: str) -> List[Dict[str, Any]]:
    TOP, SHOULDER, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.SHOULDER, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    a_h, b_h, up_h, bk_h, left_h, _, _, f_brow_h, _, _ = head_landmarks_exact()
    a_c = np.array([0.0, float(a_h[1]), float(a_h[2])], dtype=np.float64)
    b_c = np.array([0.0, float(b_h[1]), float(b_h[2])], dtype=np.float64)

    items: List[Dict[str, Any]] = []

    brass_p = P("glz_loupe_brass", 0.02, fabric="metal.brass")
    copper_p = P("glz_came_copper", 0.02, fabric="metal.bronze")
    gilt_p = P("glz_xanadu_gilt", 0.02, fabric="metal.gold")
    paktong_p = P("glz_paktong_silver", 0.02, fabric="metal.paktong.brushed")
    tyre_p = P("glz_tyre_soot", 0.06, fabric="rubber.tyre")
    moonglass_lens_p = P("glz_moonglass", 0.01, [B("top", 0.0, 0.008, "solid", "glz_potch_milk")], fabric="glass.moonglass.leaded")
    glare_lens_p = P("glz_glare_visor", 0.01, [B("top", 0.0, 0.006, "solid", "glz_moonglass")], fabric="glass.moonglass.leaded")
    cobalt_lens_p = P("glz_cobalt_visor", 0.01, [B("top", 0.0, 0.006, "solid", "glz_lamp_amber")], fabric="glass.moonglass.leaded")
    opal_cab_p = P("glz_black_opal", 0.02, [B("top", 0.0, 0.012, "glz_moonglass_opal", "glz_cholet_teal", "glz_cholet_rose", 0.06)], fabric="stone.ammolite.opalshell")

    # -------------------------------------------------------------------------------------------------------
    # TIER 1: `xan_glazier_cutter` — Laitwal Mara Potch-Delver & Moonglass Cutter (Cavern tier: goggles UP + silica veil)
    # -------------------------------------------------------------------------------------------------------
    lime_turb_p = _tag_pbr(
        P("glz_lime_white", 0.05, [
            B("bottom", 0.0, 0.026, "glz_cholet_front", "glz_cholet_rose", "glz_cholet_teal", 0.05),
            B("top", 0.0, 0.018, "solid", "glz_potch_milk"),
        ], fabric=COTTON),
        pattern="glazier/cholet-front", pat_albedo_mix=0.36,
    )
    h1_dome = _spherical_turban_dome(f"glz_{sex}_cutter_turb", lime_turb_p, bulge=0.028)
    h1_fold = crown_band(f"glz_{sex}_cutter_fold", lime_turb_p, f0=0.55, f1=0.78, ease=0.024, flare=0.008, rows=6, n=38)
    h1_fold.role = "headgear"
    h1_veil = _outside_in_silica_veil(f"glz_{sex}_cutter_veil", P("glz_lime_white", 0.05, [B("top", 0.0, 0.014, "solid", "glz_cholet_teal")], fabric="cloth.canvas.oiled"))
    h1_gog = _glz_goggles(
        f"glz_{sex}_cutter", down=False,
        strap_paint=P("glz_fungus_dark", 0.04, fabric="leather.buckskin"),
        cup_paint=P("glz_fungus_oat", 0.04, [B("top", 0.0, 0.008, "solid", "glz_loupe_brass")], fabric="leather.buckskin"),
        rim_paint=brass_p, lens_paint=moonglass_lens_p, over=0.026,
    )
    items.append(_glz_compile(f"glz_{sex}_cutter_turban", "Laitwal Cutter Silica-Veil Turban & Clear-Opal Brow Goggles", "head",
                              [h1_dome, h1_fold, h1_veil, h1_gog], covers_hair=True, covers_face=True))

    t1_coat_p = _tag_pbr(
        P("glz_wax_charcoal", 0.05, [
            B("bottom", 0.0, 0.036, "glz_cholet_front", "glz_cholet_rose", "glz_cholet_teal", 0.06),
        ], [PN(0.48, 0.52, "buttons", "glz_loupe_brass", "glz_wax_charcoal", 0.08, down=0.34)], fabric="cloth.canvas.oiled"),
        pattern="glazier/cholet-front", pat_albedo_mix=0.22,
    )
    t1_trunk = torso_tube(f"glz_{sex}_cutter_coat_t", TOP - 0.004, KNEE - 0.03, 0.016, t1_coat_p,
                          n=48, rows=20, hang_from=WAIST - 0.02, hang_side=CROTCH + 0.05, flare=0.10,
                          group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    t1_slvs = _glz_sleeves(f"glz_{sex}_cutter", P("glz_wax_charcoal", 0.05, [B("bottom", 0.0, 0.042, "glz_pangden_stripe", "glz_cholet_rose", "glz_cholet_teal", 0.05)], fabric="cloth.canvas.oiled"))
    _pre_expand_trunk_for_sleeves(t1_trunk, t1_slvs)
    t1_col = stand_collar(f"glz_{sex}_cutter_col", P("glz_wax_charcoal", 0.04, [B("top", 0.0, 0.008, "solid", "glz_lamp_amber")], fabric="cloth.canvas.oiled"), high=0.038)
    t1_apron_p = _tag_pbr(
        P("glz_fungus_oat", 0.05, [
            B("top", 0.0, 0.024, "solid", "glz_fungus_tan"),
            B("bottom", 0.0, 0.042, "glz_cholet_front", "glz_cholet_rose", "glz_cholet_teal", 0.06),
        ], fabric="leather.buckskin"),
        pattern="glazier/cholet-front", pat_albedo_mix=0.28,
    )
    t1_apron = _proud_front_apron(f"glz_{sex}_cutter_apron", KNEE + 0.06, CHEST + 0.02, t1_apron_p, [t1_trunk], width=0.28)
    t1_belt = _proud_belt(f"glz_{sex}_cutter_belt", WAIST - 0.032, WAIST + 0.026,
                          P("glz_fungus_dark", 0.04, [B("top", 0.0, 0.008, "solid", "glz_came_copper")], fabric="leather.cuir_bouilli"),
                          [t1_trunk, t1_apron])
    t1_buckle = _centerline_disc(f"glz_{sex}_cutter_bkl", WAIST - 0.003, 0.022, copper_p, [t1_belt])
    t1_badge = _centerline_disc(f"glz_{sex}_cutter_lampbadge", CHEST + 0.055, 0.016,
                                _tag_pbr(P("glz_lamp_amber", 0.01, [B("bottom", 0.0, 0.006, "solid", "glz_loupe_brass")], fabric="beads.glass"), emissive="#f0a63a", emissive_energy=1.2),
                                [t1_trunk, t1_apron], x_off=-0.055)
    t1_pouch = _hip_pouch(f"glz_{sex}_cutter_pch", t1_belt, -74.0, 0.095, 0.115, 0.052, P("glz_fungus_tan", 0.04, [B("top", 0.0, 0.020, "solid", "glz_came_copper")], fabric="leather.buckskin"))
    items.append(_glz_compile(f"glz_{sex}_cutter_coat", "Laitwal Cutter Waxed Coat & Fungus-Leather Glass Apron", "torso",
                              [t1_trunk, t1_col, t1_apron, t1_belt, t1_buckle, t1_badge, t1_pouch, t1_slvs]))

    items.append(_glz_compile(
        f"glz_{sex}_cutter_gloves", "Laitwal Cutter Fingerless Fungus-Leather Potch Wraps", "gloves",
        _glz_open_fingertip_gloves(
            f"glz_{sex}_cutter_glv",
            P("glz_wax_charcoal", 0.04, [B("top", 0.0, 0.018, "glz_pangden_stripe", "glz_cholet_rose", "glz_cholet_teal", 0.04)], fabric="cloth.canvas.oiled"),
            P("glz_fungus_oat", 0.05, fabric="leather.buckskin"),
            add_rings=True, ring_paint=copper_p,
        ),
    ))
    items.append(_glz_compile(
        f"glz_{sex}_cutter_trousers", "Laitwal Cutter Silica-Dusted Wax-Cloth Trousers", "legs",
        _glz_trousers(f"glz_{sex}_cutter_tr", P("glz_basalt_slate", 0.05, [B("bottom", 0.0, 0.045, "solid", "glz_lime_white")], fabric="cloth.canvas.oiled")),
        legged=True,
    ))
    items.append(_glz_compile(
        f"glz_{sex}_cutter_boots", "Laitwal Cutter Tarn-Wet Tyre-Sole Boots", "feet",
        _glz_boots(f"glz_{sex}_cutter_bt", tyre_p,
                   P("glz_wax_charcoal", 0.05, [B("top", 0.0, 0.032, "solid", "glz_fungus_oat"), B("bottom", 0.0, 0.020, "solid", "glz_came_copper")], fabric="cloth.canvas.oiled")),
    ))
    b1_pad, b1_m = _dorsal_pad(f"glz_{sex}_cutter_bk", P("glz_fungus_dark", 0.05, fabric="leather.buckskin"))
    b1_frame, b1_c = _dorsal_box(f"glz_{sex}_cutter_cradle", b1_m, 0.0, 0.0, 0.23, 0.27, 0.078,
                                 P("glz_fungus_dark", 0.05, [B("top", 0.0, 0.022, "solid", "glz_came_copper"), B("bottom", 0.0, 0.022, "solid", "glz_came_copper")], fabric="leather.cuir_bouilli"))
    b1_pane_p = _tag_pbr(
        P("glz_moonglass", 0.01, [B("top", 0.0, 0.016, "solid", "glz_came_copper"), B("bottom", 0.0, 0.016, "solid", "glz_came_copper")],
          [PN(0.08, 0.92, "glz_moonglass_opal", "glz_potch_milk", "glz_moonglass", 0.14)], fabric="glass.moonglass.leaded"),
        pattern="xanadu/moonglass-opal", pat_albedo_mix=0.45, clearcoat=(0.90, 0.07),
    )
    b1_pane, _ = _dorsal_box(f"glz_{sex}_cutter_pane", np.array([b1_c[0] - 0.018, b1_c[1] + 0.036, b1_c[2] + 0.010]), 0.0, 0.0, 0.17, 0.23, 0.024, b1_pane_p, sink=0.004)
    b1_flask = tube(f"glz_{sex}_cutter_flask", [b1_c + np.array([0.105, 0.010, 0.092]), b1_c + np.array([0.105, 0.010, -0.092])], 0.024, copper_p, n=12, rigid_joint="Spine2")
    items.append(_glz_compile(f"glz_{sex}_cutter_cradle", "Laitwal Cutter Leaded Moonglass Cradle & Tarn Wet-Drill Flask", "back",
                              _lock_dorsal([b1_pad, b1_frame, b1_pane, b1_flask])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 2: `potch_seam_delver` — Great Potch-Line Fault-Scarp Miner (Cavern tier: goggles UP + brow lamp)
    # -------------------------------------------------------------------------------------------------------
    h2_cap_p = _tag_pbr(
        P("glz_fungus_dark", 0.06, [B("bottom", 0.0, 0.028, "glz_pangden_stripe", "glz_cholet_saffron", "glz_cholet_teal", 0.05)], fabric="cloth.felt.boiled"),
        pattern="xanadu/cholet-pangden-stripe", pat_albedo_mix=0.30,
    )
    h2_dome = _spherical_turban_dome(f"glz_{sex}_delver_dome", h2_cap_p, bulge=0.020)
    h2_band = crown_band(f"glz_{sex}_delver_band", P("glz_cholet_teal", 0.04, [B("top", 0.0, 0.008, "solid", "glz_came_copper")], fabric=COTTON),
                         f0=0.54, f1=0.72, ease=0.022, flare=0.006, rows=5, n=36)
    h2_band.role = "headgear"
    h2_gog = _glz_goggles(
        f"glz_{sex}_delver", down=False,
        strap_paint=P("glz_tyre_soot", 0.05, fabric="rubber.tyre"),
        cup_paint=P("glz_fungus_tan", 0.04, fabric="leather.cuir_bouilli"),
        rim_paint=copper_p, lens_paint=moonglass_lens_p, over=0.024,
    )
    c_lamp = a_c + (b_c - a_c) * (f_brow_h + 0.18)
    t_lh = first_hit(c_lamp - bk_h * 0.28, bk_h, maxd=0.28, bvh=core.BVH)
    p_lamp = c_lamp - bk_h * (((0.28 - float(t_lh)) if t_lh is not None else 0.102) + 0.028)
    h2_lamp = rosette(f"glz_{sex}_delver_lamp", p_lamp, -bk_h, up_h, 0.020,
                      _tag_pbr(P("glz_lamp_glowcap", 0.01, [B("bottom", 0.0, 0.007, "solid", "glz_came_copper")], fabric="glass.moonglass.leaded"),
                               emissive="#9fe8c0", emissive_energy=1.6, clearcoat=(0.90, 0.07)),
                      n=12, thick=0.010, rigid_joint="Head")
    h2_lamp.role = "headgear"
    items.append(_glz_compile(f"glz_{sex}_delver_cap", "Potch-Line Felt Cushion-Turban, Glow-Lamp & Brow Goggles", "head",
                              [h2_dome, h2_band, h2_gog, h2_lamp], covers_hair=True, covers_face=False))

    t2_smock_p = _tag_pbr(
        P("glz_basalt_slate", 0.06, [
            B("bottom", 0.0, 0.038, "glz_pangden_stripe", "glz_cholet_saffron", "glz_cholet_teal", 0.05),
        ], [PN(0.16, 0.84, "quilt", "glz_wax_charcoal", "glz_basalt_slate", 0.11, down=0.36)], fabric="cloth.quilted"),
        pattern="glazier/cholet-front", pat_albedo_mix=0.20,
    )
    t2_trunk = torso_tube(f"glz_{sex}_delver_smock_t", TOP - 0.004, CROTCH - 0.05, 0.018, t2_smock_p,
                          n=48, rows=18, hang_from=WAIST - 0.02, hang_side=CROTCH + 0.05, flare=0.06,
                          group_below=CROTCH + 0.02, hull_from=WAIST)
    t2_slvs = _glz_sleeves(f"glz_{sex}_delver", P("glz_wax_charcoal", 0.05, [B("bottom", 0.0, 0.035, "solid", "glz_fungus_tan")], fabric="cloth.canvas.oiled"))
    _pre_expand_trunk_for_sleeves(t2_trunk, t2_slvs)
    t2_yoke = _proud_shawl(f"glz_{sex}_delver_yoke", 0.108, P("glz_fungus_tan", 0.05, [B("bottom", 0.0, 0.014, "solid", "glz_came_copper")], fabric="leather.foundry.pigskin"), [t2_trunk])
    t2_belt = _proud_belt(f"glz_{sex}_delver_belt", WAIST - 0.030, WAIST + 0.026, P("glz_tyre_soot", 0.05, [B("top", 0.0, 0.008, "solid", "glz_came_copper")], fabric="rubber.tyre"), [t2_trunk])
    t2_bkl = _centerline_disc(f"glz_{sex}_delver_bkl", WAIST - 0.002, 0.022, copper_p, [t2_belt])
    t2_p1 = _hip_pouch(f"glz_{sex}_delver_pchL", t2_belt, 76.0, 0.092, 0.110, 0.050, P("glz_fungus_oat", 0.05, fabric="leather.buckskin"))
    t2_p2 = _hip_pouch(f"glz_{sex}_delver_pchR", t2_belt, -76.0, 0.092, 0.110, 0.050, P("glz_fungus_oat", 0.05, fabric="leather.buckskin"))
    items.append(_glz_compile(f"glz_{sex}_delver_smock", "Potch-Line Quilted Adit Smock & Leather Rock-Yoke", "torso",
                              [t2_trunk, t2_yoke, t2_belt, t2_bkl, t2_p1, t2_p2, t2_slvs]))

    items.append(_glz_compile(
        f"glz_{sex}_delver_wraps", "Potch-Line Open-Fingertip Rawhide Seam-Grip Wraps", "gloves",
        _glz_open_fingertip_gloves(
            f"glz_{sex}_delver_glv",
            P("glz_fungus_dark", 0.05, [B("top", 0.0, 0.014, "solid", "glz_cholet_saffron")], fabric="leather.foundry.pigskin"),
            P("glz_fungus_tan", 0.05, fabric="leather.cuir_bouilli"),
            add_rings=True, ring_paint=copper_p,
        ),
    ))
    items.append(_glz_compile(
        f"glz_{sex}_delver_breeches", "Potch-Line Knee-Patched Basalt Delving Trousers", "legs",
        _glz_trousers(f"glz_{sex}_delver_tr", P("glz_wax_charcoal", 0.06, [
            B("top", 0.34, 0.50, "quilt", "glz_fungus_tan", "glz_fungus_dark", 0.06),
            B("bottom", 0.0, 0.035, "solid", "glz_lime_white"),
        ], fabric="cloth.canvas.oiled")),
        legged=True,
    ))
    items.append(_glz_compile(
        f"glz_{sex}_delver_boots", "Potch-Line Heavy Tyre-Tread Fault Boots", "feet",
        _glz_boots(f"glz_{sex}_delver_bt", tyre_p,
                   P("glz_fungus_dark", 0.05, [B("top", 0.0, 0.030, "solid", "glz_cholet_teal"), B("bottom", 0.0, 0.025, "solid", "glz_tyre_soot")], fabric="leather.cuir_bouilli"),
                   top=0.44),
    ))
    b2_pad, b2_m = _dorsal_pad(f"glz_{sex}_delver_bk", P("glz_fungus_dark", 0.05, fabric="leather.foundry.pigskin"))
    b2_hod, b2_c = _dorsal_box(f"glz_{sex}_delver_hod", b2_m, 0.0, 0.0, 0.22, 0.25, 0.095,
                               P("glz_fungus_tan", 0.06, [B("top", 0.0, 0.024, "solid", "glz_came_copper"), B("bottom", 0.0, 0.024, "solid", "glz_fungus_dark")], fabric="straw.reed.plaited"))
    b2_nod0 = blob(f"glz_{sex}_delver_opal0", b2_c + np.array([-0.042, 0.015, 0.132]), (0.068, 0.052, 0.058), opal_cab_p, n=12, rows=6, out=BACK_DIR, rigid_joint="Spine2", role="drape")
    b2_nod1 = blob(f"glz_{sex}_delver_opal1", b2_c + np.array([0.044, 0.012, 0.128]), (0.060, 0.048, 0.054),
                   _tag_pbr(P("glz_moonglass", 0.01, fabric="glass.moonglass.leaded"), clearcoat=(0.90, 0.07)), n=12, rows=6, out=BACK_DIR, rigid_joint="Spine2", role="drape")
    items.append(_glz_compile(f"glz_{sex}_delver_hod", "Potch-Line Wicker Ore-Hod & Rift-Black-Opal Nodules", "back",
                              _lock_dorsal([b2_pad, b2_hod, b2_nod0, b2_nod1])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 3: `opal_ford_washer` — Opal-Ford Milky-Tarn Siever & Lotus Gatherer (Surface tarn tier: glare goggles DOWN)
    # -------------------------------------------------------------------------------------------------------
    h3_hat_p = _tag_pbr(
        P("glz_tarn_celadon", 0.05, [
            B("bottom", 0.0, 0.025, "glz_zellige_lotus", "glz_cholet_teal", "glz_lime_white", 0.05),
        ], fabric="straw.plaited"),
        pattern="common/zellige-lotus-teal", pat_albedo_mix=0.34,
    )
    h3_dome = _spherical_turban_dome(f"glz_{sex}_washer_dome", h3_hat_p, bulge=0.022)
    h3_brim = brim(f"glz_{sex}_washer_brim", 0.58, 0.072, P("glz_cholet_teal", 0.04, [B("bottom", 0.0, 0.012, "solid", "glz_cholet_saffron")], fabric="straw.plaited"),
                   droop=0.016, rows=5, n=40)
    h3_brim.role = "headgear"
    h3_gog = _glz_goggles(
        f"glz_{sex}_washer", down=True,
        strap_paint=P("glz_ebad_indigo", 0.04, fabric="leather.polished"),
        cup_paint=P("glz_fungus_oat", 0.04, fabric="leather.buckskin"),
        rim_paint=brass_p, lens_paint=glare_lens_p,
    )
    items.append(_glz_compile(f"glz_{sex}_washer_sunhat", "Opal-Ford Tarn Sun-Brim Turban & Dark Glare Goggles", "head",
                              [h3_dome, h3_brim, h3_gog], covers_hair=True, covers_face=True))

    t3_tunic_p = _tag_pbr(
        P("glz_cholet_teal", 0.04, [
            B("bottom", 0.0, 0.036, "glz_zellige_lotus", "glz_lime_white", "glz_cholet_saffron", 0.06),
        ], fabric="cloth.kelp.oilskin"),
        pattern="common/zellige-lotus-teal", pat_albedo_mix=0.35,
    )
    t3_trunk = torso_tube(f"glz_{sex}_washer_tunic_t", TOP - 0.004, CROTCH - 0.04, 0.016, t3_tunic_p,
                          n=48, rows=18, hang_from=WAIST - 0.02, hang_side=CROTCH + 0.05, flare=0.07,
                          group_below=CROTCH + 0.02, hull_from=WAIST)
    t3_slvs = _glz_sleeves(f"glz_{sex}_washer", P("glz_tarn_celadon", 0.04, [B("bottom", 0.0, 0.030, "solid", "glz_cholet_teal")], fabric="cloth.canvas.oiled"), f_end=0.68)
    _pre_expand_trunk_for_sleeves(t3_trunk, t3_slvs)
    t3_col = stand_collar(f"glz_{sex}_washer_col", P("glz_ebad_indigo", 0.04, [B("top", 0.0, 0.008, "solid", "glz_cholet_saffron")], fabric=COTTON), high=0.034)
    t3_apron = _proud_front_apron(f"glz_{sex}_washer_wader", CROTCH - 0.03, CHEST + 0.03,
                                  P("glz_potch_milk", 0.03, [B("top", 0.0, 0.022, "solid", "glz_cholet_teal"), B("bottom", 0.0, 0.030, "glz_cholet_front", "glz_cholet_rose", "glz_cholet_teal", 0.05)], fabric="hide.sealslick.oiled"),
                                  [t3_trunk], width=0.26)
    t3_belt = _proud_belt(f"glz_{sex}_washer_belt", WAIST - 0.028, WAIST + 0.028,
                          P("glz_cholet_saffron", 0.04, [B("top", 0.0, 0.008, "solid", "glz_ebad_indigo")], fabric=COTTON),
                          [t3_trunk, t3_apron])
    t3_cab = _centerline_disc(f"glz_{sex}_washer_opal", WAIST, 0.020, opal_cab_p, [t3_belt])
    items.append(_glz_compile(f"glz_{sex}_washer_tunic", "Opal-Ford Oilskin Tarn Tunic & Waterproof Sorting Apron", "torso",
                              [t3_trunk, t3_col, t3_apron, t3_belt, t3_cab, t3_slvs]))

    items.append(_glz_compile(
        f"glz_{sex}_washer_cuffs", "Opal-Ford Open-Fingertip Oiled Wet-Sorting Cuffs", "gloves",
        _glz_open_fingertip_gloves(
            f"glz_{sex}_washer_glv",
            P("glz_cholet_teal", 0.03, [B("top", 0.0, 0.016, "solid", "glz_cholet_saffron")], fabric="hide.sealslick.oiled"),
            P("glz_fungus_oat", 0.04, fabric="hide.sealslick.oiled"),
            f0=0.60,
        ),
    ))
    items.append(_glz_compile(
        f"glz_{sex}_washer_waders", "Opal-Ford Waxed Tarn-Wading Breeches", "legs",
        _glz_trousers(f"glz_{sex}_washer_tr", _tag_pbr(
            P("glz_ebad_indigo", 0.04, [B("bottom", 0.0, 0.050, "glz_cholet_front", "glz_cholet_rose", "glz_tarn_celadon", 0.05)], fabric="cloth.kelp.oilskin"),
            pattern="glazier/cholet-front", pat_albedo_mix=0.25,
        )),
        legged=True,
    ))
    items.append(_glz_compile(
        f"glz_{sex}_washer_boots", "Opal-Ford Tall Waterproof Tarn-Wading Boots", "feet",
        _glz_boots(f"glz_{sex}_washer_bt", tyre_p,
                   P("glz_tarn_celadon", 0.03, [B("top", 0.0, 0.032, "solid", "glz_ebad_indigo"), B("bottom", 0.0, 0.022, "solid", "glz_tyre_soot")], fabric="hide.sealslick.oiled"),
                   top=0.52),
    ))
    b3_pad, b3_m = _dorsal_pad(f"glz_{sex}_washer_bk", P("glz_fungus_tan", 0.05, fabric="straw.reed.plaited"))
    b3_bsk, b3_c = _dorsal_box(f"glz_{sex}_washer_basket", b3_m, -0.01, 0.0, 0.22, 0.24, 0.088,
                               P("glz_fungus_oat", 0.06, [B("top", 0.0, 0.025, "solid", "glz_cholet_teal")], fabric="straw.reed.plaited"))
    b3_sieve = rosette(f"glz_{sex}_washer_sieve", b3_c + np.array([0.0, 0.052, 0.015]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.088,
                       P("glz_came_copper", 0.02, [B("top", 0.0, 0.018, "solid", "glz_potch_milk")], fabric="metal.bronze"),
                       n=18, thick=0.014, rigid_joint="Spine2")
    items.append(_glz_compile(f"glz_{sex}_washer_sievepack", "Opal-Ford Copper Tarn-Riddle Sieve & Lotus Creel", "back",
                              _lock_dorsal([b3_pad, b3_bsk, b3_sieve])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 4: `molten_furnace_gaffer` — Lightwall Glass-Shop Molten Gather Gaffer (Furnace tier: cobalt goggles DOWN)
    # -------------------------------------------------------------------------------------------------------
    h4_turb_p = _tag_pbr(
        P("glz_lime_white", 0.05, [
            B("bottom", 0.0, 0.028, "glz_moonglass_opal", "glz_fire_opal", "glz_cholet_rose", 0.05),
        ], fabric="cloth.felt.boiled"),
        pattern="xanadu/moonglass-opal", pat_albedo_mix=0.30,
    )
    h4_dome = _spherical_turban_dome(f"glz_{sex}_gaffer_dome", h4_turb_p, bulge=0.026)
    h4_fold = crown_band(f"glz_{sex}_gaffer_fold", P("glz_cholet_rose", 0.04, [B("top", 0.0, 0.008, "solid", "glz_loupe_brass")], fabric=WOOL),
                         f0=0.55, f1=0.76, ease=0.024, flare=0.007, rows=6, n=38)
    h4_fold.role = "headgear"
    h4_gog = _glz_goggles(
        f"glz_{sex}_gaffer", down=True,
        strap_paint=P("glz_fungus_dark", 0.05, fabric="leather.foundry.pigskin"),
        cup_paint=brass_p, rim_paint=copper_p, lens_paint=cobalt_lens_p,
    )
    h4_chin = _outside_in_silica_veil(f"glz_{sex}_gaffer_baffle", P("glz_fungus_oat", 0.05, [B("top", 0.0, 0.012, "solid", "glz_came_copper")], fabric="leather.foundry.pigskin"),
                                      f_top=0.32, f_bot=-0.09, clearance=0.0190)
    items.append(_glz_compile(f"glz_{sex}_gaffer_turban", "Glass-Shop Gaffer Heat-Turban & Cobalt Furnace Goggles", "head",
                              [h4_dome, h4_fold, h4_chin, h4_gog], covers_hair=True, covers_face=True))

    t4_coat_p = _tag_pbr(
        P("glz_fungus_dark", 0.06, [
            B("bottom", 0.0, 0.035, "glz_cholet_front", "glz_fire_opal", "glz_cholet_saffron", 0.06),
        ], fabric="leather.foundry.pigskin"),
        pattern="xanadu/moonglass-opal", pat_albedo_mix=0.24,
    )
    t4_trunk = torso_tube(f"glz_{sex}_gaffer_coat_t", TOP - 0.004, KNEE - 0.02, 0.018, t4_coat_p,
                          n=48, rows=20, hang_from=WAIST - 0.02, hang_side=CROTCH + 0.05, flare=0.09,
                          group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    t4_slvs = _glz_sleeves(f"glz_{sex}_gaffer", P("glz_wax_charcoal", 0.05, [B("bottom", 0.0, 0.036, "solid", "glz_came_copper")], fabric="cloth.felt.boiled"))
    _pre_expand_trunk_for_sleeves(t4_trunk, t4_slvs)
    t4_shawl = _proud_shawl(f"glz_{sex}_gaffer_capelet", 0.112,
                            _tag_pbr(P("glz_cholet_rose", 0.04, [B("bottom", 0.0, 0.016, "solid", "glz_loupe_brass")], fabric="leather.cuir_bouilli"),
                                     pattern="common/zellige-lotus-teal", pat_albedo_mix=0.22),
                            [t4_trunk])
    t4_apron = _proud_front_apron(f"glz_{sex}_gaffer_apron", KNEE + 0.04, CHEST + 0.02,
                                  P("glz_lime_white", 0.05, [B("top", 0.0, 0.022, "solid", "glz_came_copper"), B("bottom", 0.0, 0.028, "solid", "glz_fungus_tan")], fabric="leather.foundry.pigskin"),
                                  [t4_trunk], width=0.30)
    t4_belt = _proud_belt(f"glz_{sex}_gaffer_belt", WAIST - 0.030, WAIST + 0.028, P("glz_tyre_soot", 0.05, [B("top", 0.0, 0.008, "solid", "glz_loupe_brass")], fabric="leather.cuir_bouilli"),
                          [t4_trunk, t4_apron])
    t4_bkl = _centerline_disc(f"glz_{sex}_gaffer_bkl", WAIST, 0.024, brass_p, [t4_belt])
    t4_caliper = _hip_pouch(f"glz_{sex}_gaffer_shears", t4_belt, -78.0, 0.082, 0.125, 0.044, copper_p)
    items.append(_glz_compile(f"glz_{sex}_gaffer_coat", "Glass-Shop Gaffer Pigskin Furnace Coat & Marvering Apron", "torso",
                              [t4_trunk, t4_shawl, t4_apron, t4_belt, t4_bkl, t4_caliper, t4_slvs]))

    items.append(_glz_compile(
        f"glz_{sex}_gaffer_gauntlets", "Glass-Shop Gaffer Knuckle-Stop Brass Heat-Shield Gauntlets", "gloves",
        _glz_open_fingertip_gloves(
            f"glz_{sex}_gaffer_glv",
            P("glz_fungus_oat", 0.05, [B("top", 0.0, 0.018, "solid", "glz_came_copper")], fabric="leather.foundry.pigskin"),
            P("glz_fungus_dark", 0.05, fabric="leather.foundry.pigskin"),
            f0=0.46, dorsal_shield_paint=copper_p,
        ),
    ))
    items.append(_glz_compile(
        f"glz_{sex}_gaffer_trousers", "Glass-Shop Gaffer Singed Felt & Pigskin Trousers", "legs",
        _glz_trousers(f"glz_{sex}_gaffer_tr", P("glz_wax_charcoal", 0.06, [B("bottom", 0.0, 0.045, "solid", "glz_fungus_tan")], fabric="cloth.felt.boiled")),
        legged=True,
    ))
    items.append(_glz_compile(
        f"glz_{sex}_gaffer_boots", "Glass-Shop Gaffer Brass-Toe Slag & Tyre Boots", "feet",
        _glz_boots(f"glz_{sex}_gaffer_bt", tyre_p,
                   P("glz_fungus_dark", 0.05, [B("top", 0.0, 0.028, "solid", "glz_cholet_rose"), B("bottom", 0.0, 0.026, "solid", "glz_came_copper")], fabric="leather.foundry.pigskin"),
                   top=0.42),
    ))
    b4_pad, b4_m = _dorsal_pad(f"glz_{sex}_gaffer_bk", P("glz_fungus_dark", 0.05, fabric="leather.foundry.pigskin"))
    b4_pot, b4_c = _dorsal_box(f"glz_{sex}_gaffer_leer", b4_m, 0.0, 0.0, 0.21, 0.25, 0.090,
                               _tag_pbr(P("glz_lime_white", 0.02, [B("top", 0.0, 0.026, "solid", "glz_came_copper"), B("bottom", 0.0, 0.026, "solid", "glz_came_copper")], fabric="ceramic.mask.porcelain"),
                                        clearcoat=(0.86, 0.08)))
    b4_glow = rosette(f"glz_{sex}_gaffer_vent", b4_c + np.array([0.0, 0.048, 0.015]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.052,
                      _tag_pbr(P("glz_fire_opal", 0.01, [B("bottom", 0.0, 0.012, "solid", "glz_loupe_brass")], fabric="glass.moonglass.leaded"),
                               emissive="#f07828", emissive_energy=1.5, clearcoat=(0.90, 0.07)),
                      n=14, thick=0.012, rigid_joint="Spine2")
    items.append(_glz_compile(f"glz_{sex}_gaffer_annealer", "Glass-Shop Gaffer Porcelain Annealing Pot & Cullet Vent", "back",
                              _lock_dorsal([b4_pad, b4_pot, b4_glow])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 5: `prism_lens_optician` — Upper-Riser Crystal-Opal Lens Grinder & Optician (Cavern tier: twin loupes UP)
    # -------------------------------------------------------------------------------------------------------
    h5_turb_p = _tag_pbr(
        P("glz_alecap_purple", 0.04, [
            B("bottom", 0.0, 0.024, "glz_haft_rangi", "glz_tarn_celadon", "glz_xanadu_gilt", 0.05),
        ], fabric="cloth.velvet"),
        pattern="xanadu/haft-rangi", pat_albedo_mix=0.38,
    )
    h5_dome = _spherical_turban_dome(f"glz_{sex}_opt_dome", h5_turb_p, bulge=0.025)
    h5_wrap = crown_band(f"glz_{sex}_opt_wrap", P("glz_tarn_celadon", 0.03, [B("top", 0.0, 0.008, "solid", "glz_loupe_brass")], fabric="cloth.silk"),
                         f0=0.54, f1=0.75, ease=0.023, flare=0.006, rows=6, n=38)
    h5_wrap.role = "headgear"
    h5_gog = _glz_goggles(
        f"glz_{sex}_opt", down=False,
        strap_paint=P("glz_ebad_indigo", 0.03, fabric="leather.polished"),
        cup_paint=brass_p, rim_paint=paktong_p, lens_paint=moonglass_lens_p,
        over=0.025, double_loupe=True,
    )
    items.append(_glz_compile(f"glz_{sex}_optician_turban", "Upper-Riser Optician Velvet Kulah & Twin Crystal-Opal Loupes", "head",
                              [h5_dome, h5_wrap, h5_gog], covers_hair=True, covers_face=False))

    t5_coat_p = _tag_pbr(
        P("glz_alecap_purple", 0.04, [
            B("bottom", 0.0, 0.042, "glz_vein_register", "glz_tarn_celadon", "glz_loupe_brass", 0.06),
        ], [PN(0.46, 0.54, "glz_haft_rangi", "glz_tarn_celadon", "glz_alecap_purple", 0.14, down=0.40)], fabric="cloth.silk.slub"),
        pattern="xanadu/haft-rangi", pat_albedo_mix=0.34,
    )
    t5_trunk = torso_tube(f"glz_{sex}_opt_coat_t", TOP - 0.004, KNEE - 0.04, 0.016, t5_coat_p,
                          n=48, rows=20, hang_from=WAIST - 0.01, hang_side=CROTCH + 0.05, flare=0.12,
                          group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    t5_slvs = _glz_sleeves(f"glz_{sex}_opt", P("glz_ebad_indigo", 0.03, [B("bottom", 0.0, 0.038, "solid", "glz_tarn_celadon")], fabric="cloth.silk"))
    _pre_expand_trunk_for_sleeves(t5_trunk, t5_slvs)
    t5_col = stand_collar(f"glz_{sex}_opt_col", P("glz_tarn_celadon", 0.03, [B("top", 0.0, 0.008, "solid", "glz_loupe_brass")], fabric="cloth.silk"), high=0.038)
    t5_sash = _proud_crossed_sash(f"glz_{sex}_opt_baldric", P("glz_ebad_indigo", 0.03, [B("top", 0.0, 0.007, "solid", "glz_loupe_brass"), B("bottom", 0.0, 0.007, "solid", "glz_loupe_brass")], fabric="leather.polished"), [t5_trunk], width=0.044)
    t5_belt = _proud_belt(f"glz_{sex}_opt_belt", WAIST - 0.028, WAIST + 0.028, P("glz_tarn_celadon", 0.03, [B("top", 0.0, 0.008, "solid", "glz_loupe_brass")], fabric="cloth.silk"), [t5_trunk, t5_sash])
    t5_disc = _centerline_disc(f"glz_{sex}_opt_prism", WAIST, 0.022, opal_cab_p, [t5_belt])
    t5_case = _hip_pouch(f"glz_{sex}_opt_caliper", t5_belt, -72.0, 0.085, 0.115, 0.045, P("glz_order_blue", 0.03, [B("top", 0.0, 0.018, "solid", "glz_loupe_brass")], fabric="leather.polished"))
    items.append(_glz_compile(f"glz_{sex}_optician_coat", "Upper-Riser Optician Alecap-Silk Coat & Lens-Caliper Sash", "torso",
                              [t5_trunk, t5_col, t5_sash, t5_belt, t5_disc, t5_case, t5_slvs]))

    items.append(_glz_compile(
        f"glz_{sex}_optician_guards", "Upper-Riser Optician Open-Fingertip Brass Jeweler Wrist-Guards", "gloves",
        _glz_open_fingertip_gloves(
            f"glz_{sex}_opt_glv",
            P("glz_ebad_indigo", 0.03, [B("top", 0.0, 0.016, "solid", "glz_tarn_celadon")], fabric="leather.polished"),
            P("glz_fungus_oat", 0.03, fabric="leather.buckskin"),
            f0=0.58, add_rings=True, ring_paint=paktong_p,
        ),
    ))
    items.append(_glz_compile(
        f"glz_{sex}_optician_trousers", "Upper-Riser Optician Celadon-Piped Indigo Silk Trousers", "legs",
        _glz_trousers(f"glz_{sex}_opt_tr", P("glz_ebad_indigo", 0.03, [B("bottom", 0.0, 0.040, "solid", "glz_tarn_celadon")], fabric="cloth.silk")),
        legged=True,
    ))
    items.append(_glz_compile(
        f"glz_{sex}_optician_boots", "Upper-Riser Optician Quiet-Gallery Upturned Leather Boots", "feet",
        _glz_boots(f"glz_{sex}_opt_bt", tyre_p,
                   P("glz_alecap_purple", 0.04, [B("top", 0.0, 0.030, "solid", "glz_tarn_celadon"), B("bottom", 0.0, 0.018, "solid", "glz_loupe_brass")], fabric="leather.polished"),
                   upturned_etik_paint=brass_p),
    ))
    b5_pad, b5_m = _dorsal_pad(f"glz_{sex}_opt_bk", P("glz_ebad_indigo", 0.04, fabric="leather.polished"))
    b5_box, b5_c = _dorsal_box(f"glz_{sex}_opt_case", b5_m, 0.0, 0.0, 0.22, 0.25, 0.082,
                               P("glz_order_blue", 0.03, [B("top", 0.0, 0.022, "solid", "glz_loupe_brass"), B("bottom", 0.0, 0.022, "solid", "glz_tarn_celadon")], fabric="leather.polished"))
    b5_mirror = rosette(f"glz_{sex}_opt_mirror", b5_c + np.array([0.0, 0.046, 0.010]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.068,
                        _tag_pbr(P("glz_moonglass", 0.01, [B("top", 0.0, 0.014, "solid", "glz_paktong_silver"), B("bottom", 0.0, 0.014, "glz_moonglass_opal", "glz_tarn_celadon", "glz_cholet_rose", 0.05)], fabric="glass.moonglass.leaded"),
                                 clearcoat=(0.90, 0.07)),
                        n=18, thick=0.012, rigid_joint="Spine2")
    items.append(_glz_compile(f"glz_{sex}_optician_case", "Crystal-Opal Seeing-Mirror & Dispersion-Lens Case", "back",
                              _lock_dorsal([b5_pad, b5_box, b5_mirror])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 6: `cholet_glaze_mason` — Cliff-Face Cholet Front & Copper-Came Glazier (Surface cliff tier: glare goggles DOWN)
    # -------------------------------------------------------------------------------------------------------
    h6_turb_p = _tag_pbr(
        P("glz_cholet_rose", 0.04, [
            B("bottom", 0.0, 0.028, "glz_cholet_front", "glz_lime_white", "glz_cholet_teal", 0.05),
        ], fabric=COTTON),
        pattern="glazier/cholet-front", pat_albedo_mix=0.42,
    )
    h6_dome = _spherical_turban_dome(f"glz_{sex}_mason_dome", h6_turb_p, bulge=0.026)
    h6_band = crown_band(f"glz_{sex}_mason_band", P("glz_lime_white", 0.04, [B("top", 0.0, 0.008, "solid", "glz_came_copper")], fabric=COTTON),
                         f0=0.55, f1=0.74, ease=0.023, flare=0.007, rows=5, n=38)
    h6_band.role = "headgear"
    h6_gog = _glz_goggles(
        f"glz_{sex}_mason", down=True,
        strap_paint=P("glz_fungus_dark", 0.04, fabric="leather.cuir_bouilli"),
        cup_paint=copper_p, rim_paint=brass_p, lens_paint=glare_lens_p,
    )
    items.append(_glz_compile(f"glz_{sex}_mason_turban", "Cholet Cliff-Mason Turban & Smoked Scarp-Glare Goggles", "head",
                              [h6_dome, h6_band, h6_gog], covers_hair=True, covers_face=True))

    t6_jkt_p = _tag_pbr(
        P("glz_lime_white", 0.05, [
            B("bottom", 0.0, 0.048, "glz_cholet_front", "glz_cholet_rose", "glz_cholet_teal", 0.06),
        ], [PN(0.38, 0.62, "glz_pangden_stripe", "glz_cholet_rose", "glz_cholet_saffron", 0.14, down=0.38)], fabric="cloth.canvas.oiled"),
        pattern="glazier/cholet-front", pat_albedo_mix=0.38,
    )
    t6_trunk = torso_tube(f"glz_{sex}_mason_jkt_t", TOP - 0.004, CROTCH - 0.06, 0.017, t6_jkt_p,
                          n=48, rows=19, hang_from=WAIST - 0.02, hang_side=CROTCH + 0.05, flare=0.08,
                          group_below=CROTCH + 0.02, hull_from=WAIST)
    t6_slvs = _glz_sleeves(f"glz_{sex}_mason", P("glz_cholet_teal", 0.04, [B("bottom", 0.0, 0.038, "solid", "glz_cholet_rose")], fabric="cloth.canvas.oiled"))
    _pre_expand_trunk_for_sleeves(t6_trunk, t6_slvs)
    t6_col = stand_collar(f"glz_{sex}_mason_col", P("glz_cholet_rose", 0.04, [B("top", 0.0, 0.008, "solid", "glz_came_copper")], fabric=COTTON), high=0.036)
    t6_rope = _proud_crossed_sash(f"glz_{sex}_mason_rope", P("glz_fungus_tan", 0.06, [B("top", 0.0, 0.010, "solid", "glz_came_copper")], fabric="cloth.weave.burlap"), [t6_trunk], width=0.050)
    t6_belt = _proud_belt(f"glz_{sex}_mason_belt", WAIST - 0.030, WAIST + 0.028, P("glz_fungus_dark", 0.05, [B("top", 0.0, 0.008, "solid", "glz_came_copper")], fabric="leather.cuir_bouilli"), [t6_trunk, t6_rope])
    t6_bkl = _centerline_disc(f"glz_{sex}_mason_bkl", WAIST, 0.022, copper_p, [t6_belt])
    t6_putty = _hip_pouch(f"glz_{sex}_mason_putty", t6_belt, 74.0, 0.088, 0.112, 0.050, P("glz_came_copper", 0.02, fabric="metal.bronze"))
    items.append(_glz_compile(f"glz_{sex}_mason_jacket", "Cholet Cliff-Mason Scarp Jacket & Copper-Came Harness", "torso",
                              [t6_trunk, t6_col, t6_rope, t6_belt, t6_bkl, t6_putty, t6_slvs]))

    items.append(_glz_compile(
        f"glz_{sex}_mason_bracers", "Cholet Cliff-Mason Open-Fingertip Came-Crimping Bracers", "gloves",
        _glz_open_fingertip_gloves(
            f"glz_{sex}_mason_glv",
            P("glz_fungus_dark", 0.05, [B("top", 0.0, 0.016, "solid", "glz_cholet_rose")], fabric="leather.cuir_bouilli"),
            P("glz_fungus_tan", 0.05, fabric="leather.buckskin"),
            f0=0.50, add_rings=True, ring_paint=copper_p,
        ),
    ))
    items.append(_glz_compile(
        f"glz_{sex}_mason_breeches", "Cholet Cliff-Mason Scarp-Climbing Trousers", "legs",
        _glz_trousers(f"glz_{sex}_mason_tr", _tag_pbr(
            P("glz_ebad_indigo", 0.05, [
                B("top", 0.34, 0.50, "glz_pangden_stripe", "glz_cholet_rose", "glz_cholet_saffron", 0.05),
                B("bottom", 0.0, 0.038, "solid", "glz_lime_white"),
            ], fabric="cloth.canvas.oiled"),
            pattern="xanadu/cholet-pangden-stripe", pat_albedo_mix=0.22,
        )),
        legged=True,
    ))
    items.append(_glz_compile(
        f"glz_{sex}_mason_boots", "Cholet Cliff-Mason Brass-Welt Crag & Tyre Boots", "feet",
        _glz_boots(f"glz_{sex}_mason_bt", tyre_p,
                   P("glz_fungus_dark", 0.05, [B("top", 0.0, 0.030, "solid", "glz_cholet_rose"), B("bottom", 0.0, 0.022, "solid", "glz_came_copper")], fabric="leather.cuir_bouilli"),
                   top=0.43),
    ))
    b6_pad, b6_m = _dorsal_pad(f"glz_{sex}_mason_bk", P("glz_fungus_dark", 0.05, fabric="leather.cuir_bouilli"))
    b6_arch, b6_c = _dorsal_box(f"glz_{sex}_mason_frame", b6_m, 0.0, 0.0, 0.23, 0.28, 0.068, copper_p)
    b6_glass, _ = _dorsal_box(f"glz_{sex}_mason_glass", np.array([b6_c[0], b6_c[1] + 0.028, b6_c[2]]), 0.0, 0.0, 0.18, 0.23, 0.022,
                              _tag_pbr(P("glz_moonglass", 0.01, [B("top", 0.0, 0.014, "solid", "glz_cholet_teal")], fabric="glass.moonglass.leaded"),
                                       pattern="xanadu/moonglass-opal", pat_albedo_mix=0.40, clearcoat=(0.90, 0.07)), sink=0.004)
    items.append(_glz_compile(f"glz_{sex}_mason_casement", "Cusped Copper-Came Moonglass Casement Rack", "back",
                              _lock_dorsal([b6_pad, b6_arch, b6_glass])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 7: `surface_glare_courier` — Stair-Foot & Lake-Ferry Opal-Fifth Courier (Surface tier: glare goggles DOWN)
    # -------------------------------------------------------------------------------------------------------
    h7_shroud_p = _tag_pbr(
        P("glz_ebad_indigo", 0.04, [
            B("bottom", 0.0, 0.028, "glz_zellige_blue", "glz_cholet_saffron", "glz_potch_milk", 0.05),
        ], fabric="cloth.oiled"),
        pattern="common/zellige-blue", pat_albedo_mix=0.35,
    )
    h7_dome = _spherical_turban_dome(f"glz_{sex}_courier_dome", h7_shroud_p, f_low=-0.06, bulge=0.022)
    h7_veil = _outside_in_silica_veil(f"glz_{sex}_courier_veil", P("glz_ebad_indigo", 0.04, [B("top", 0.0, 0.012, "solid", "glz_cholet_saffron")], fabric="cloth.oiled"))
    h7_gog = _glz_goggles(
        f"glz_{sex}_courier", down=True,
        strap_paint=P("glz_tyre_soot", 0.04, fabric="leather.polished"),
        cup_paint=P("glz_ebad_indigo", 0.03, fabric="leather.polished"),
        rim_paint=brass_p, lens_paint=glare_lens_p,
    )
    items.append(_glz_compile(f"glz_{sex}_courier_shroud", "Stair-Foot Courier Sun-Shroud Turban & Lake-Glare Goggles", "head",
                              [h7_dome, h7_veil, h7_gog], covers_hair=True, covers_face=True))

    t7_khalat_p = _tag_pbr(
        P("glz_peacock_silk", 0.04, [
            B("bottom", 0.0, 0.045, "glz_mosaic_brocade", "glz_cholet_saffron", "glz_ebad_indigo", 0.06),
        ], [PN(0.45, 0.55, "glz_zellige_blue", "glz_cholet_saffron", "glz_peacock_silk", 0.14, down=0.42)], fabric="cloth.oiled"),
        pattern="xanadu/xanadu-mosaic-brocade", pat_albedo_mix=0.36,
    )
    t7_trunk = torso_tube(f"glz_{sex}_courier_khalat_t", TOP - 0.004, KNEE - 0.03, 0.017, t7_khalat_p,
                          n=48, rows=20, hang_from=WAIST - 0.01, hang_side=CROTCH + 0.05, flare=0.13,
                          group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    t7_slvs = _glz_sleeves(f"glz_{sex}_courier", P("glz_ebad_indigo", 0.04, [B("bottom", 0.0, 0.035, "solid", "glz_cholet_saffron")], fabric="cloth.oiled"))
    _pre_expand_trunk_for_sleeves(t7_trunk, t7_slvs)
    t7_shawl = _proud_shawl(f"glz_{sex}_courier_mantle", 0.110, P("glz_ebad_indigo", 0.04, [B("bottom", 0.0, 0.014, "solid", "glz_cholet_saffron")], fabric="cloth.oiled"), [t7_trunk])
    t7_sash = _proud_crossed_sash(f"glz_{sex}_courier_baldric", P("glz_cholet_saffron", 0.04, [B("top", 0.0, 0.008, "solid", "glz_xanadu_gilt")], fabric="leather.polished"), [t7_trunk], width=0.048)
    t7_belt = _proud_belt(f"glz_{sex}_courier_belt", WAIST - 0.030, WAIST + 0.028, P("glz_fungus_dark", 0.04, [B("top", 0.0, 0.008, "solid", "glz_loupe_brass")], fabric="leather.polished"), [t7_trunk, t7_sash])
    t7_seal = _centerline_disc(f"glz_{sex}_courier_seal", WAIST, 0.023, gilt_p, [t7_belt])
    t7_pouch = _hip_pouch(f"glz_{sex}_courier_pouch", t7_belt, -75.0, 0.095, 0.115, 0.048, P("glz_ebad_indigo", 0.03, [B("top", 0.0, 0.020, "solid", "glz_xanadu_gilt")], fabric="leather.polished"))
    items.append(_glz_compile(f"glz_{sex}_courier_khalat", "Stair-Foot Courier Oiled-Silk Khalat & Fifth-Seal Baldric", "torso",
                              [t7_trunk, t7_shawl, t7_sash, t7_belt, t7_seal, t7_pouch, t7_slvs]))

    items.append(_glz_compile(
        f"glz_{sex}_courier_gloves", "Stair-Foot Courier Open-Fingertip Brass-Cuff Riding Wraps", "gloves",
        _glz_open_fingertip_gloves(
            f"glz_{sex}_courier_glv",
            P("glz_ebad_indigo", 0.04, [B("top", 0.0, 0.016, "solid", "glz_cholet_saffron")], fabric="leather.polished"),
            P("glz_fungus_tan", 0.04, fabric="leather.polished"),
            f0=0.52, dorsal_shield_paint=brass_p,
        ),
    ))
    items.append(_glz_compile(
        f"glz_{sex}_courier_shalwar", "Stair-Foot Courier Tapered Oiled-Silk Shalwar", "legs",
        _glz_trousers(f"glz_{sex}_courier_tr", P("glz_ebad_indigo", 0.04, [B("bottom", 0.0, 0.040, "solid", "glz_cholet_saffron")], fabric="cloth.silk"), bag=0.010),
        legged=True,
    ))
    items.append(_glz_compile(
        f"glz_{sex}_courier_boots", "Stair-Foot Courier Upturned Ferryman Tyre-Sole Boots", "feet",
        _glz_boots(f"glz_{sex}_courier_bt", tyre_p,
                   P("glz_peacock_silk", 0.04, [B("top", 0.0, 0.030, "solid", "glz_cholet_saffron"), B("bottom", 0.0, 0.018, "solid", "glz_loupe_brass")], fabric="leather.polished"),
                   upturned_etik_paint=brass_p),
    ))
    b7_pad, b7_m = _dorsal_pad(f"glz_{sex}_courier_bk", P("glz_fungus_dark", 0.04, fabric="leather.polished"))
    b7_chest, b7_c = _dorsal_box(f"glz_{sex}_courier_strongbox", b7_m, 0.0, 0.0, 0.22, 0.24, 0.088,
                                 P("glz_ebad_indigo", 0.03, [B("top", 0.0, 0.024, "solid", "glz_xanadu_gilt"), B("bottom", 0.0, 0.024, "solid", "glz_xanadu_gilt")], fabric="leather.cuir_bouilli"))
    b7_lamp = rosette(f"glz_{sex}_courier_siglamp", b7_c + np.array([0.0, 0.048, 0.012]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.036,
                      _tag_pbr(P("glz_lime_white", 0.01, [B("bottom", 0.0, 0.010, "solid", "glz_loupe_brass")], fabric="glass.moonglass.leaded"),
                               emissive="#f6f3ea", emissive_energy=1.4, clearcoat=(0.90, 0.07)),
                      n=14, thick=0.012, rigid_joint="Spine2")
    items.append(_glz_compile(f"glz_{sex}_courier_strongbox", "Sultan's-Fifth Opal Strongbox & Hooded Signal Lamp", "back",
                              _lock_dorsal([b7_pad, b7_chest, b7_lamp])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 8: `xan_glazier_steward` — Laitwal Mara Opal-Factor & Loj Steward (Cavern tier: goggles UP + orange bead sash)
    # -------------------------------------------------------------------------------------------------------
    h8_turb_p = _tag_pbr(
        P("glz_alecap_purple", 0.03, [
            B("bottom", 0.0, 0.026, "glz_khalat_wheel", "glz_xanadu_gilt", "glz_steward_orange", 0.05),
        ], fabric="cloth.silk"),
        pattern="xanadu/khalat-wheel-brocade", pat_albedo_mix=0.40,
    )
    h8_dome = _spherical_turban_dome(f"glz_{sex}_steward_dome", h8_turb_p, bulge=0.030)
    h8_band = crown_band(f"glz_{sex}_steward_band", P("glz_steward_orange", 0.02, [B("top", 0.0, 0.008, "solid", "glz_bead_shine")], fabric="beads.glass"),
                         f0=0.54, f1=0.72, ease=0.024, flare=0.007, rows=5, n=38)
    h8_band.role = "headgear"
    _tag_pbr(h8_band, clearcoat=(0.88, 0.08))
    h8_gog = _glz_goggles(
        f"glz_{sex}_steward", down=False,
        strap_paint=P("glz_ebad_indigo", 0.03, fabric="leather.polished"),
        cup_paint=brass_p, rim_paint=gilt_p, lens_paint=moonglass_lens_p, over=0.026,
    )
    c_op = a_c + (b_c - a_c) * (f_brow_h + 0.08)
    t_op = first_hit(c_op - bk_h * 0.28, bk_h, maxd=0.28, bvh=core.BVH)
    p_op = c_op - bk_h * (((0.28 - float(t_op)) if t_op is not None else 0.102) + 0.028)
    h8_cab = blob(f"glz_{sex}_steward_opal", p_op, (0.026, 0.014, 0.030), opal_cab_p, n=12, rows=5, out=-bk_h, rigid_joint="Head", role="headgear")
    items.append(_glz_compile(f"glz_{sex}_steward_turban", "Laitwal Mara Steward Silk Turban, Opal Aigrette & Brow Goggles", "head",
                              [h8_dome, h8_band, h8_gog, h8_cab], covers_hair=True, covers_face=False))

    t8_coat_p = _tag_pbr(
        P("glz_alecap_purple", 0.03, [
            B("bottom", 0.0, 0.052, "glz_cholet_front", "glz_cholet_rose", "glz_cholet_teal", 0.06),
        ], [PN(0.36, 0.64, "glz_khalat_wheel", "glz_xanadu_gilt", "glz_ebad_indigo", 0.16, down=0.45)], fabric="cloth.brocade.damask"),
        pattern="xanadu/khalat-wheel-brocade", pat_albedo_mix=0.40,
    )
    t8_trunk = torso_tube(f"glz_{sex}_steward_coat_t", TOP - 0.004, KNEE - 0.06, 0.017, t8_coat_p,
                          n=48, rows=21, hang_from=WAIST - 0.01, hang_side=CROTCH + 0.05, flare=0.14,
                          group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    t8_slvs = _glz_sleeves(f"glz_{sex}_steward", P("glz_ebad_indigo", 0.03, [B("bottom", 0.0, 0.042, "glz_pangden_stripe", "glz_steward_orange", "glz_cholet_teal", 0.04)], fabric="cloth.silk"))
    _pre_expand_trunk_for_sleeves(t8_trunk, t8_slvs)
    t8_col = stand_collar(f"glz_{sex}_steward_col", P("glz_order_blue", 0.03, [B("top", 0.0, 0.008, "solid", "glz_xanadu_gilt")], fabric="cloth.silk"), high=0.040)
    # Traditional Tungang steward's orange worn as a high-shine `beads.glass` sash (`kits/tungang/PLAN.md` §1.5)!
    steward_sash_p = _tag_pbr(
        P("glz_steward_orange", 0.02, [
            B("top", 0.0, 0.010, "beads", "glz_bead_shine", "glz_xanadu_gilt", 0.018),
            B("bottom", 0.0, 0.010, "beads", "glz_bead_shine", "glz_xanadu_gilt", 0.018),
        ], fabric="beads.glass"),
        clearcoat=(0.90, 0.07),
    )
    t8_sash_diag = _proud_crossed_sash(f"glz_{sex}_steward_orangestrap", steward_sash_p, [t8_trunk], width=0.054)
    t8_belt = _proud_belt(f"glz_{sex}_steward_sash", WAIST - 0.034, WAIST + 0.030, steward_sash_p, [t8_trunk, t8_sash_diag])
    t8_bkl = _centerline_disc(f"glz_{sex}_steward_bkl", WAIST, 0.025, opal_cab_p, [t8_belt])
    t8_badges = [
        _centerline_disc(f"glz_{sex}_steward_bdg{k}", CHEST + dz, 0.014,
                         _tag_pbr(P("glz_order_blue" if k != 1 else "glz_steward_orange", 0.01, [B("bottom", 0.0, 0.005, "solid", "glz_xanadu_gilt")], fabric="beads.glass"), clearcoat=(0.88, 0.08)),
                         [t8_trunk, t8_sash_diag], x_off=dx)
        for k, (dx, dz) in enumerate(((0.055, 0.042), (0.084, 0.042), (0.070, 0.012)))
    ]
    items.append(_glz_compile(f"glz_{sex}_steward_coat", "Laitwal Mara Steward Brocade Coat & Shine-Bead Orange Sash", "torso",
                              [t8_trunk, t8_col, t8_sash_diag, t8_belt, t8_bkl, t8_badges, t8_slvs]))

    items.append(_glz_compile(
        f"glz_{sex}_steward_gloves", "Laitwal Mara Steward Open-Fingertip Silk & Gilt Tally Cuffs", "gloves",
        _glz_open_fingertip_gloves(
            f"glz_{sex}_steward_glv",
            P("glz_alecap_purple", 0.03, [B("top", 0.0, 0.018, "solid", "glz_steward_orange")], fabric="cloth.silk"),
            P("glz_ebad_indigo", 0.03, fabric="cloth.silk"),
            f0=0.56, add_rings=True, ring_paint=gilt_p,
        ),
    ))
    items.append(_glz_compile(
        f"glz_{sex}_steward_trousers", "Laitwal Mara Steward Indigo Silk Trousers", "legs",
        _glz_trousers(f"glz_{sex}_steward_tr", P("glz_ebad_indigo", 0.03, [B("bottom", 0.0, 0.048, "glz_pangden_stripe", "glz_cholet_rose", "glz_cholet_teal", 0.04)], fabric="cloth.silk")),
        legged=True,
    ))
    items.append(_glz_compile(
        f"glz_{sex}_steward_boots", "Laitwal Mara Steward Upturned Alecap-Leather & Tyre Boots", "feet",
        _glz_boots(f"glz_{sex}_steward_bt", tyre_p,
                   P("glz_alecap_purple", 0.04, [B("top", 0.0, 0.032, "glz_pangden_stripe", "glz_steward_orange", "glz_cholet_teal", 0.04), B("bottom", 0.0, 0.018, "solid", "glz_xanadu_gilt")], fabric="leather.polished"),
                   upturned_etik_paint=gilt_p),
    ))
    b8_pad, b8_m = _dorsal_pad(f"glz_{sex}_steward_bk", P("glz_fungus_tan", 0.04, fabric="leather.polished"))
    b8_sat, b8_c = _dorsal_box(f"glz_{sex}_steward_timetable", b8_m, 0.0, 0.0, 0.23, 0.26, 0.086,
                               P("glz_fungus_tan", 0.04, [B("top", 0.0, 0.026, "solid", "glz_steward_orange"), B("bottom", 0.0, 0.020, "solid", "glz_xanadu_gilt")], fabric="leather.polished"))
    b8_plaque, _ = _dorsal_box(
        f"glz_{sex}_steward_register", np.array([b8_c[0], b8_c[1] + 0.040, b8_c[2] + 0.008]), 0.0, 0.0, 0.16, 0.16, 0.018,
        _tag_pbr(
            P("glz_order_blue", 0.01, [B("top", 0.0, 0.014, "solid", "glz_xanadu_gilt"), B("bottom", 0.0, 0.014, "solid", "glz_xanadu_gilt")],
              [PN(0.08, 0.92, "glz_vein_register", "glz_lime_white", "glz_order_blue", 0.16)], fabric="beads.glass"),
            pattern="glazier/vein-register", pat_albedo_mix=0.52, clearcoat=(0.88, 0.08),
        ),
        sink=0.003,
    )
    items.append(_glz_compile(f"glz_{sex}_steward_satchel", "Timetable Satchel & Order-Blue Enamel Vein-Register Plaque", "back",
                              _lock_dorsal([b8_pad, b8_sat, b8_plaque])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 9: `iridescent_guild_factor` — Iridescent & Stair-Foot Master Opal-Assayer & Factor
    # -------------------------------------------------------------------------------------------------------
    h9_turb_p = _tag_pbr(
        P("glz_peacock_silk", 0.03, [
            B("bottom", 0.0, 0.028, "glz_zellige_star", "glz_xanadu_gilt", "glz_cholet_rose", 0.05),
        ], fabric="cloth.silk.shot"),
        pattern="xanadu/zellige-star", pat_albedo_mix=0.42,
    )
    h9_dome = _spherical_turban_dome(f"glz_{sex}_factor_dome", h9_turb_p, bulge=0.032)
    h9_wrap = crown_band(f"glz_{sex}_factor_wrap", P("glz_xanadu_gilt", 0.02, [B("bottom", 0.0, 0.008, "solid", "glz_peacock_silk")], fabric="cloth.silk.golden_cable"),
                         f0=0.53, f1=0.76, ease=0.025, flare=0.008, rows=6, n=40)
    h9_wrap.role = "headgear"
    h9_gog = _glz_goggles(
        f"glz_{sex}_factor", down=False,
        strap_paint=P("glz_peacock_silk", 0.03, fabric="leather.polished"),
        cup_paint=paktong_p, rim_paint=gilt_p, lens_paint=cobalt_lens_p, over=0.027, double_loupe=True,
    )
    h9_aig = rosette(f"glz_{sex}_factor_aig", p_op, -bk_h, up_h, 0.026, opal_cab_p, n=14, thick=0.010, rigid_joint="Head")
    h9_aig.role = "headgear"
    items.append(_glz_compile(f"glz_{sex}_factor_mitre", "Iridescent Master Assayer Shot-Silk Turban & Filter Loupes", "head",
                              [h9_dome, h9_wrap, h9_gog, h9_aig], covers_hair=True, covers_face=False))

    t9_khalat_p = _tag_pbr(
        P("glz_peacock_silk", 0.03, [
            B("bottom", 0.0, 0.055, "glz_zellige_rosette", "glz_xanadu_gilt", "glz_cholet_rose", 0.06),
        ], [PN(0.35, 0.65, "glz_two_horns", "glz_xanadu_gilt", "glz_peacock_silk", 0.16, down=0.46)], fabric="cloth.silk.shot"),
        pattern="xanadu/two-horns-brocade", pat_albedo_mix=0.42,
    )
    t9_trunk = torso_tube(f"glz_{sex}_factor_khalat_t", TOP - 0.004, KNEE - 0.08, 0.017, t9_khalat_p,
                          n=48, rows=22, hang_from=WAIST - 0.01, hang_side=CROTCH + 0.05, flare=0.16,
                          group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    t9_slvs = _glz_sleeves(f"glz_{sex}_factor", P("glz_cholet_rose", 0.03, [B("bottom", 0.0, 0.045, "glz_zellige_star", "glz_xanadu_gilt", "glz_peacock_silk", 0.04)], fabric="cloth.silk.shot"))
    _pre_expand_trunk_for_sleeves(t9_trunk, t9_slvs)
    t9_shawl = _proud_shawl(f"glz_{sex}_factor_collar", 0.114,
                            _tag_pbr(P("glz_xanadu_gilt", 0.02, [B("bottom", 0.0, 0.016, "solid", "glz_peacock_silk")], fabric="cloth.silk.golden_cable"),
                                     pattern="common/zellige-rosette-colour", pat_albedo_mix=0.35),
                            [t9_trunk])
    t9_belt = _proud_belt(f"glz_{sex}_factor_cummerbund", WAIST - 0.036, WAIST + 0.032,
                          P("glz_cholet_rose", 0.03, [B("top", 0.0, 0.010, "solid", "glz_xanadu_gilt"), B("bottom", 0.0, 0.010, "solid", "glz_xanadu_gilt")], fabric="cloth.brocade.damask"),
                          [t9_trunk])
    t9_med0 = _centerline_disc(f"glz_{sex}_factor_med0", CHEST + 0.038, 0.022, opal_cab_p, [t9_trunk])
    t9_med1 = _centerline_disc(f"glz_{sex}_factor_med1", WAIST, 0.026, gilt_p, [t9_belt])
    t9_scales = _hip_pouch(f"glz_{sex}_factor_assaybox", t9_belt, -74.0, 0.092, 0.118, 0.046, paktong_p)
    items.append(_glz_compile(f"glz_{sex}_factor_khalat", "Iridescent Guild-Factor Shot-Silk Khalat & Opal Pectoral", "torso",
                              [t9_trunk, t9_shawl, t9_belt, t9_med0, t9_med1, t9_scales, t9_slvs]))

    items.append(_glz_compile(
        f"glz_{sex}_factor_wristlets", "Iridescent Factor Open-Fingertip Paktong & Opal Assay Guards", "gloves",
        _glz_open_fingertip_gloves(
            f"glz_{sex}_factor_glv",
            P("glz_peacock_silk", 0.03, [B("top", 0.0, 0.018, "solid", "glz_xanadu_gilt")], fabric="cloth.silk.shot"),
            P("glz_cholet_rose", 0.03, fabric="cloth.silk"),
            f0=0.52, add_rings=True, ring_paint=paktong_p, dorsal_shield_paint=opal_cab_p,
        ),
    ))
    items.append(_glz_compile(
        f"glz_{sex}_factor_shalwar", "Iridescent Guild-Factor Brocaded Silk Shalwar", "legs",
        _glz_trousers(f"glz_{sex}_factor_tr", _tag_pbr(
            P("glz_ebad_indigo", 0.03, [B("bottom", 0.0, 0.048, "glz_zellige_star", "glz_xanadu_gilt", "glz_peacock_silk", 0.05)], fabric="cloth.silk.shot"),
            pattern="xanadu/zellige-star", pat_albedo_mix=0.25,
        ), bag=0.010),
        legged=True,
    ))
    items.append(_glz_compile(
        f"glz_{sex}_factor_boots", "Iridescent Guild-Factor Gilt-Welt Upturned Bazaar Boots", "feet",
        _glz_boots(f"glz_{sex}_factor_bt", gilt_p,
                   P("glz_cholet_rose", 0.03, [B("top", 0.0, 0.032, "solid", "glz_xanadu_gilt"), B("bottom", 0.0, 0.020, "solid", "glz_xanadu_gilt")], fabric="leather.polished"),
                   upturned_etik_paint=gilt_p),
    ))
    b9_pad, b9_m = _dorsal_pad(f"glz_{sex}_factor_bk", P("glz_peacock_silk", 0.03, fabric="leather.polished"))
    b9_cab, b9_c = _dorsal_box(f"glz_{sex}_factor_cabinet", b9_m, 0.0, 0.0, 0.22, 0.26, 0.086,
                               P("glz_alecap_purple", 0.03, [B("top", 0.0, 0.024, "solid", "glz_xanadu_gilt"), B("bottom", 0.0, 0.024, "solid", "glz_xanadu_gilt")], fabric="leather.polished"))
    b9_tray, _ = _dorsal_box(f"glz_{sex}_factor_opals", np.array([b9_c[0], b9_c[1] + 0.040, b9_c[2]]), 0.0, 0.0, 0.16, 0.18, 0.020, opal_cab_p, sink=0.004)
    items.append(_glz_compile(f"glz_{sex}_factor_cabinet", "Iridescent Assay Cabinet & Celadon Tea-Brick Chest", "back",
                              _lock_dorsal([b9_pad, b9_cab, b9_tray])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 10: `mara_grand_prismarch` — Mara Eight-Spoked Keeper of the Vein-Register & Click-Wheel
    # -------------------------------------------------------------------------------------------------------
    h10_crown_p = _tag_pbr(
        P("glz_cholet_saffron", 0.03, [
            B("bottom", 0.0, 0.026, "glz_prismarchy_wheel", "glz_xanadu_gilt", "glz_order_blue", 0.05),
            B("top", 0.0, 0.022, "solid", "glz_xanadu_gilt"),
        ], fabric="cloth.silk.golden_cable"),
        pattern="xanadu/prismarchy-eight-spoke", pat_albedo_mix=0.45,
    )
    h10_dome = _spherical_turban_dome(f"glz_{sex}_prism_dome", h10_crown_p, bulge=0.030)
    h10_diadem = crown_band(f"glz_{sex}_prism_diadem",
                            _tag_pbr(P("glz_moonglass", 0.01, [B("top", 0.0, 0.008, "solid", "glz_xanadu_gilt"), B("bottom", 0.0, 0.008, "solid", "glz_xanadu_gilt")], fabric="glass.moonglass.leaded"),
                                     clearcoat=(0.90, 0.07)),
                            f0=0.55, f1=0.76, ease=0.026, flare=0.009, rows=6, n=40)
    h10_diadem.role = "headgear"
    lappet_p = P("glz_order_blue", 0.03, [B("bottom", 0.0, 0.018, "solid", "glz_xanadu_gilt")], fabric="cloth.silk")
    h10_lapL = wing(f"glz_{sex}_prism_lapL", 1.0, 0.020, 0.105, lappet_p, rows=6, cols=7, rise=-0.03, curl=0.02, f=0.46)
    h10_lapR = wing(f"glz_{sex}_prism_lapR", -1.0, 0.020, 0.105, lappet_p, rows=6, cols=7, rise=-0.03, curl=0.02, f=0.46)
    h10_lapL.role = "headgear"
    h10_lapR.role = "headgear"
    h10_gog = _glz_goggles(
        f"glz_{sex}_prism", down=False,
        strap_paint=P("glz_order_blue", 0.03, fabric="cloth.silk"),
        cup_paint=gilt_p, rim_paint=gilt_p, lens_paint=moonglass_lens_p, over=0.028,
    )
    h10_wheel = rosette(f"glz_{sex}_prism_wheel", p_op + up_h * 0.012, -bk_h, up_h, 0.030, opal_cab_p, n=16, thick=0.010, rigid_joint="Head")
    h10_wheel.role = "headgear"
    items.append(_glz_compile(f"glz_{sex}_prismarch_crown", "Mara Grand Prismarch Eight-Spoked Moonglass Crown & Loupes", "head",
                              [h10_dome, h10_diadem, h10_lapL, h10_lapR, h10_gog, h10_wheel], covers_hair=True, covers_face=False))

    t10_robe_p = _tag_pbr(
        P("glz_order_blue", 0.03, [
            B("bottom", 0.0, 0.060, "glz_prismarchy_wheel", "glz_xanadu_gilt", "glz_cholet_saffron", 0.07),
        ], [
            PN(0.0, 0.44, "glz_prismarchy_wheel", "glz_xanadu_gilt", "glz_cholet_saffron", 0.20),
            PN(0.56, 1.0, "glz_vein_register", "glz_potch_milk", "glz_order_blue", 0.20),
            PN(0.44, 0.56, "glz_cholet_front", "glz_cholet_rose", "glz_xanadu_gilt", 0.18),
        ], fabric="cloth.silk.golden_cable"),
        pattern="xanadu/prismarchy-eight-spoke", pat_albedo_mix=0.44,
    )
    t10_trunk = torso_tube(f"glz_{sex}_prism_robe_t", TOP - 0.004, ANKLE + 0.08, 0.017, t10_robe_p,
                           n=48, rows=23, hang_from=WAIST - 0.01, hang_side=CROTCH + 0.05, flare=0.18,
                           group_below=CROTCH + 0.02, hull_from=CHEST + 0.02)
    t10_slvs = _glz_sleeves(f"glz_{sex}_prism", P("glz_cholet_saffron", 0.03, [B("bottom", 0.0, 0.048, "glz_prismarchy_wheel", "glz_xanadu_gilt", "glz_order_blue", 0.05)], fabric="cloth.silk.golden_cable"))
    _pre_expand_trunk_for_sleeves(t10_trunk, t10_slvs)
    t10_gorget = _proud_shawl(
        f"glz_{sex}_prism_gorget", 0.118,
        _tag_pbr(P("glz_moonglass", 0.01, [B("bottom", 0.0, 0.016, "solid", "glz_xanadu_gilt")], fabric="glass.moonglass.leaded"),
                 pattern="glazier/vein-register", pat_albedo_mix=0.35, clearcoat=(0.90, 0.07)),
        [t10_trunk], scallop=0.012,
    )
    t10_sash = _proud_crossed_sash(f"glz_{sex}_prism_sash", steward_sash_p, [t10_trunk], width=0.056)
    t10_belt = _proud_belt(f"glz_{sex}_prism_belt", WAIST - 0.036, WAIST + 0.032,
                           _tag_pbr(P("glz_xanadu_gilt", 0.02, [B("top", 0.0, 0.008, "solid", "glz_steward_orange")], fabric="metal.gold")),
                           [t10_trunk, t10_sash])
    t10_wheel = _centerline_disc(f"glz_{sex}_prism_seal", WAIST, 0.028, opal_cab_p, [t10_belt])
    items.append(_glz_compile(f"glz_{sex}_prismarch_robe", "Mara Grand Prismarch Eight-Spoked Vein-Register Robe", "torso",
                              [t10_trunk, t10_gorget, t10_sash, t10_belt, t10_wheel, t10_slvs]))

    items.append(_glz_compile(
        f"glz_{sex}_prismarch_cuffs", "Mara Grand Prismarch Open-Fingertip Gold & Opal Chime Cuffs", "gloves",
        _glz_open_fingertip_gloves(
            f"glz_{sex}_prism_glv",
            P("glz_order_blue", 0.02, [B("top", 0.0, 0.018, "solid", "glz_xanadu_gilt")], fabric="cloth.silk.golden_cable"),
            P("glz_cholet_saffron", 0.03, fabric="cloth.silk"),
            f0=0.50, add_rings=True, ring_paint=gilt_p, dorsal_shield_paint=opal_cab_p,
        ),
    ))
    items.append(_glz_compile(
        f"glz_{sex}_prismarch_trousers", "Mara Grand Prismarch Saffron & Order-Blue Silk Trousers", "legs",
        _glz_trousers(f"glz_{sex}_prism_tr", P("glz_order_blue", 0.03, [B("bottom", 0.0, 0.048, "solid", "glz_cholet_saffron")], fabric="cloth.silk")),
        legged=True,
    ))
    items.append(_glz_compile(
        f"glz_{sex}_prismarch_boots", "Mara Grand Prismarch Gilt & Moonglass Sanctum Boots", "feet",
        _glz_boots(f"glz_{sex}_prism_bt", gilt_p,
                   P("glz_order_blue", 0.03, [B("top", 0.0, 0.036, "glz_prismarchy_wheel", "glz_xanadu_gilt", "glz_cholet_saffron", 0.04), B("bottom", 0.0, 0.020, "solid", "glz_xanadu_gilt")], fabric="leather.polished"),
                   upturned_etik_paint=gilt_p),
    ))
    b10_pad, b10_m = _dorsal_pad(f"glz_{sex}_prism_bk", P("glz_order_blue", 0.03, fabric="leather.polished"))
    b10_shrine, b10_c = _dorsal_box(f"glz_{sex}_prism_shrine", b10_m, 0.0, 0.0, 0.23, 0.27, 0.088, gilt_p)
    b10_lantern = rosette(
        f"glz_{sex}_prism_moonglass_wheel", b10_c + np.array([0.0, 0.048, 0.010]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.082,
        _tag_pbr(
            P("glz_moonglass", 0.01, [B("top", 0.0, 0.016, "solid", "glz_xanadu_gilt"), B("bottom", 0.0, 0.016, "glz_prismarchy_wheel", "glz_xanadu_gilt", "glz_cholet_rose", 0.05)],
              fabric="glass.moonglass.leaded"),
            emissive="#ffe8b8", emissive_energy=1.5, clearcoat=(0.90, 0.07),
        ),
        n=16, thick=0.014, rigid_joint="Spine2",
    )
    b10_chimeL = tube(f"glz_{sex}_prism_chimeL", [b10_c + np.array([-0.105, 0.015, 0.11]), b10_c + np.array([-0.105, 0.015, -0.11])], 0.014, paktong_p, n=10, rigid_joint="Spine2")
    b10_chimeR = tube(f"glz_{sex}_prism_chimeR", [b10_c + np.array([0.105, 0.015, 0.11]), b10_c + np.array([0.105, 0.015, -0.11])], 0.014, paktong_p, n=10, rigid_joint="Spine2")
    items.append(_glz_compile(f"glz_{sex}_prismarch_shrine", "Eight-Spoked Glowing Moonglass Lantern-Shrine & Silica Chimes", "back",
                              _lock_dorsal([b10_pad, b10_shrine, b10_lantern, b10_chimeL, b10_chimeR])))

    return items


# ===========================================================================================================
# 4. `peoples.json` OVERLAY ENTRY (`sum == 1.000000`, `scale = 0.94`, `beard = 0`, 10 symmetric M+F tiers)
# ===========================================================================================================
GLAZIER_TIERS: List[List[Any]] = [
    ["xan_glazier_cutter",      0.180000],
    ["potch_seam_delver",       0.160000],
    ["opal_ford_washer",        0.130000],
    ["molten_furnace_gaffer",   0.110000],
    ["prism_lens_optician",     0.100000],
    ["cholet_glaze_mason",      0.090000],
    ["surface_glare_courier",   0.080000],
    ["xan_glazier_steward",     0.070000],
    ["iridescent_guild_factor", 0.050000],
    ["mara_grand_prismarch",    0.030000],
]

GLAZIER_TIER_LABELS: Dict[str, str] = {
    "xan_glazier_cutter":      "Laitwal Mara Potch-Delver & Moonglass Cutter (0.94 Scale)",
    "potch_seam_delver":       "Great Potch-Line Fault-Scarp Miner",
    "opal_ford_washer":        "Opal-Ford Milky-Tarn Siever & Lotus Gatherer",
    "molten_furnace_gaffer":   "Lightwall Glass-Shop Molten Gather Gaffer",
    "prism_lens_optician":     "Upper-Riser Crystal-Opal Lens Grinder & Optician",
    "cholet_glaze_mason":      "Cliff-Face Cholet Front & Copper-Came Glazier",
    "surface_glare_courier":   "Stair-Foot & Lake-Ferry Opal-Fifth Courier",
    "xan_glazier_steward":     "Laitwal Mara Opal-Factor & Loj Steward (0.94 Scale)",
    "iridescent_guild_factor": "Iridescent & Stair-Foot Master Opal-Assayer",
    "mara_grand_prismarch":    "Mara Eight-Spoked Grand Prismarch of the Vein-Register",
}


def _build_people_entry() -> Dict[str, Any]:
    def _outfits_for(s: str) -> Dict[str, Any]:
        return {
            "xan_glazier_cutter": {
                "head":   f"glz_{s}_cutter_turban",
                "torso":  f"glz_{s}_cutter_coat",
                "gloves": f"glz_{s}_cutter_gloves",
                "legs":   f"glz_{s}_cutter_trousers",
                "feet":   f"glz_{s}_cutter_boots",
                "back":   f"glz_{s}_cutter_cradle",
                "hold":   {"R": "glazier_potch_wire_saw", "L": "moonglass_pane"},
            },
            "potch_seam_delver": {
                "head":   f"glz_{s}_delver_cap",
                "torso":  f"glz_{s}_delver_smock",
                "gloves": f"glz_{s}_delver_wraps",
                "legs":   f"glz_{s}_delver_breeches",
                "feet":   f"glz_{s}_delver_boots",
                "back":   f"glz_{s}_delver_hod",
                "hold":   {"R": "pickaxe", "L": "lantern"},
            },
            "opal_ford_washer": {
                "head":   f"glz_{s}_washer_sunhat",
                "torso":  f"glz_{s}_washer_tunic",
                "gloves": f"glz_{s}_washer_cuffs",
                "legs":   f"glz_{s}_washer_waders",
                "feet":   f"glz_{s}_washer_boots",
                "back":   f"glz_{s}_washer_sievepack",
                "hold":   {"R": "msh_glazier_obsidian_shard_sling", "L": "tungang_bait_tin_open"},
            },
            "molten_furnace_gaffer": {
                "head":   f"glz_{s}_gaffer_turban",
                "torso":  f"glz_{s}_gaffer_coat",
                "gloves": f"glz_{s}_gaffer_gauntlets",
                "legs":   f"glz_{s}_gaffer_trousers",
                "feet":   f"glz_{s}_gaffer_boots",
                "back":   f"glz_{s}_gaffer_annealer",
                "hold":   {"R": "msh_glazier_blowpipe_punt_lance", "L": "moonglass_pane"},
            },
            "prism_lens_optician": {
                "head":   f"glz_{s}_optician_turban",
                "torso":  f"glz_{s}_optician_coat",
                "gloves": f"glz_{s}_optician_guards",
                "legs":   f"glz_{s}_optician_trousers",
                "feet":   f"glz_{s}_optician_boots",
                "back":   f"glz_{s}_optician_case",
                "hold":   {"R": "iridescent_opal_prism", "L": "lantern"},
            },
            "cholet_glaze_mason": {
                "head":   f"glz_{s}_mason_turban",
                "torso":  f"glz_{s}_mason_jacket",
                "gloves": f"glz_{s}_mason_bracers",
                "legs":   f"glz_{s}_mason_breeches",
                "feet":   f"glz_{s}_mason_boots",
                "back":   f"glz_{s}_mason_casement",
                "hold":   {"R": "glazier_potch_wire_saw", "L": "moonglass_pane"},
            },
            "surface_glare_courier": {
                "head":   f"glz_{s}_courier_shroud",
                "torso":  f"glz_{s}_courier_khalat",
                "gloves": f"glz_{s}_courier_gloves",
                "legs":   f"glz_{s}_courier_shalwar",
                "feet":   f"glz_{s}_courier_boots",
                "back":   f"glz_{s}_courier_strongbox",
                "hold":   {"R": "msh_glazier_obsidian_shard_sling", "L": "lantern"},
            },
            "xan_glazier_steward": {
                "head":   f"glz_{s}_steward_turban",
                "torso":  f"glz_{s}_steward_coat",
                "gloves": f"glz_{s}_steward_gloves",
                "legs":   f"glz_{s}_steward_trousers",
                "feet":   f"glz_{s}_steward_boots",
                "back":   f"glz_{s}_steward_satchel",
                "hold":   {"R": "glazier_opal_click_wheel", "L": "tungang_bait_tin_open"},
            },
            "iridescent_guild_factor": {
                "head":   f"glz_{s}_factor_mitre",
                "torso":  f"glz_{s}_factor_khalat",
                "gloves": f"glz_{s}_factor_wristlets",
                "legs":   f"glz_{s}_factor_shalwar",
                "feet":   f"glz_{s}_factor_boots",
                "back":   f"glz_{s}_factor_cabinet",
                "hold":   {"R": "iridescent_opal_prism", "L": "moonglass_pane"},
            },
            "mara_grand_prismarch": {
                "head":   f"glz_{s}_prismarch_crown",
                "torso":  f"glz_{s}_prismarch_robe",
                "gloves": f"glz_{s}_prismarch_cuffs",
                "legs":   f"glz_{s}_prismarch_trousers",
                "feet":   f"glz_{s}_prismarch_boots",
                "back":   f"glz_{s}_prismarch_shrine",
                "hold":   {"R": "glazier_opal_click_wheel", "L": "lantern"},
            },
        }

    return {
        "id": "glaziers",
        "aliases": ["glazier", "laitwal_glaziers", "mara"],
        "name": "Laitwal Glaziers · The Mara",
        "godot_native": True,
        "note": (
            "Orientalized Tungang-Xanadu diaspora of Laitwal (Lightwall), Opal-Ford, & Iridescent "
            "(kits/tungang/PLAN.md §1.4-1.5, settlements/lightwall/PLAN.md): 0.94-scale compact nocturnal-eyed "
            "opal-miners, potch-delvers, leaded moonglass cutters, molten glassblowers, crystal-opal lens-grinders, "
            "and Mara loj stewards with pale colourless skin, cropped brow-clearing hair, zero beards, and bare "
            "tactile fingertips (10 symmetric M+F Godot-native v2 1K PBR tiers)."
        ),
        "scale": 0.94,
        "ancestry": {
            "african":   [0.10, 0.35],
            "asian":     [0.30, 0.65],
            "caucasian": [0.20, 0.55],
        },
        "skin": ["#ece9e4", "#e2ded8", "#d6d0c8", "#ccc5bc"],
        "hair": ["#e8e6e0", "#d4d0c8", "#bab5ac", "#2a2830"],
        "eyes": ["#c8d2d8", "#aebcc4", "#d2ccb8", "#94a2ac"],
        "grey": 0.30,
        "beard": 0,
        "morph": {
            "height": [-0.75, -0.45],
            "muscle": [0.00, 0.35],
            "weight": [-0.20, 0.15],
            "proportions": [-0.30, 0.10],
            "eye-scale-decr-incr": [0.75, 1.00],
        },
        "styles": {
            "male": [
                "Low_Fade",
                "short01",
                "hair_s2_06_shaved_swept_crest",
                "hair_s3_02_thick_curled_crop",
                "hair_s4_04_short_parted_curls",
                "hair_cyb_03_spiky_fauxhawk_fade",
                "hair_cyb_06_slicked_back_pompadour_undercut",
            ],
            "female": [
                "hair_s2_06_shaved_swept_crest",
                "hair_s3_01_short_wavy_crop",
                "hair_s3_02_thick_curled_crop",
                "hair_s4_04_short_parted_curls",
                "hair_sp_f04_urchin_crown_spikes",
                "hair_cyb_03_spiky_fauxhawk_fade",
                "hair_cyb_06_slicked_back_pompadour_undercut",
            ],
        },
        "style_share": 1,
        "tiers": GLAZIER_TIERS,
        "tier_labels": GLAZIER_TIER_LABELS,
        "outfits": {
            "male": _outfits_for("m"),
            "female": _outfits_for("f"),
        },
    }


def _load_existing_prop_ids() -> set:
    ids = set()
    for fn in ("props.json", "godot_native_props.json"):
        fp = GODOT_CHAR_DIR / fn
        if not fp.exists():
            continue
        raw = json.loads(fp.read_text(encoding="utf-8"))
        plist = raw.get("props", raw) if isinstance(raw, dict) else raw
        if isinstance(plist, dict):
            ids.update(plist.keys())
        elif isinstance(plist, list):
            ids.update(x["id"] for x in plist if isinstance(x, dict) and "id" in x)
    return ids


def main() -> None:
    t0 = time.perf_counter()
    with glazier_motif_scope():
        print("[glaziers_native] Compiling 60 mpfb_male Laitwal Glazier garments (10 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_glaziers_for_sex("m")

        print("[glaziers_native] Compiling 60 mpfb_female Laitwal Glazier garments (10 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_glaziers_for_sex("f")

    people_entry = _build_people_entry()
    tier_sum = round(sum(float(w) for _, w in people_entry["tiers"]), 6)
    assert abs(tier_sum - 1.0) < 1e-6, f"Tier shares sum to {tier_sum} != 1.0!"
    assert len(male_items) == 60 and len(female_items) == 60, f"Expected 60M+60F, got {len(male_items)}M+{len(female_items)}F!"

    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    p_ids = _load_existing_prop_ids()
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
        culture_id="glaziers",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem="glaziers",
    )


if __name__ == "__main__":
    main()
