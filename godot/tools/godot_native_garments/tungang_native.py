"""Godot-Native Rift-Line Tungang Union Lodges (`tungang`) Wardrobe Kit (`tungang_native.py`).

Builds the complete 100%-bespoke Godot-native v2 1K PBR + `UV2`-beveled `tungang` cultural kit
directly into `godot/data/characters/`:
  - 10 symmetric `mpfb_male` + `mpfb_female` tiers x 6 slots = 120 rigged 1K PBR garments
    (`60` `mpfb_male` + `60` `mpfb_female` `tng_{m,f}_*.{glb,gshapes.bin}`)
  - Isolated culture manifest (`godot/tools/godot_native_garments/out/tungang_manifest.json`)
  - Zero borrowed `fell_*` pieces, zero shared trousers/boots across tiers, and zero files touched
    in `core/charactermodels/`!

Canonical Lore & Material Culture (`LORE.md` §6.1, §6.20; `kits/tungang/PLAN.md` §1.5; `TUNGANG-OUTFITS.md`):
  - Engineered Ancient railway union worker-caste of the Rift Line (`Loj Twenny`, `Loj Fower`, `Loj Nahn`):
    **NOT dwarves** — `0.94` compact scale, zero beards (`beard: 0`), zero braids, zero fantasy battle-axes,
    pale colourless skin, cropped brow-clearing hair, large nocturnal eyes, and open tactile climbing fingers.
  - Unlocks in Godot-native v2 Forward+ PBR what legacy WebGL (`TUNGANG-OUTFITS.md` §"Owed") could not:
      1. Real high-gloss `CLEARCOAT` (`0.90`) on `beads.glass` retroreflective safety bead-stripes
         (`tungang/highvis-bead-stencil`) and on 3D smoked visor goggle lenses (`glass.moonglass.leaded`,
         `goggles_up` indoors/underground vs. `goggles_down` on the surface & arc-flash zones)!
      2. Real `EMISSION` (`etex`) on Tungang Lamp-Code signal housings (Green `#46c27a` = the Line,
         Amber `#f0a63a` = Work, Red `#d8462e` = Home, Glow-Cap `#9fe8c0` = Passages, White `#f6f3ea` = Surface)!
      3. All 6 `core/materials/patterns/tungang/*` 1K PBR sheets (`crew-mosaic`, `enamel-signs`,
         `highvis-bead-stencil`, `loj-banner`, `loj-banner.b`, `loj-banner.c`), dark canvas (`#45423a`),
         Fixer canvas (`#8a8264`), fungus-leather aprons (`#b59a72`), Ancient tyre-tread boot soles
         (`armor.salvage.tread_plate` / `rubber.tyre`), 3D enamel berth-number & lodge badges, brass
         pressure gauges, and 100%-bespoke welded rail-plate & drill-hub Strike-Champion armor.

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/tungang_native.py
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
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame
from garments.paint import P, B, PN, COTTON, WOOL
from garments.types.torso import torso_tube, stand_collar, collar_disc, band
from garments.types.limbs import limb_tube, sleeve, trousers
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, head_rings, crown_band, brim, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette, strap
from garments.types import plate_forge as pf

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)
BERTH_DIGITS = {"m": ("4", "7"), "f": ("1", "2")}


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
# 1. TUNGANG (`tungang`) CANONICAL PALETTE (`kits/tungang/PLAN.md` §1.5.1) & PATTERN BINDINGS (`tungang/*`)
# ===========================================================================================================
TNG_PALETTE_HEX = {
    "tng_canvas_dark":   "#45423a",
    "tng_fixer_canvas":  "#8a8264",
    "tng_mat_felt":      "#6a5a48",
    "tng_fungus_leather": "#b59a72",
    "tng_leather_dark":  "#8a7450",
    "tng_steward_orange": "#c8783e",
    "tng_orange_worn":   "#b46a3a",
    "tng_bead_shine":    "#dcdcd4",
    "tng_shine_shadow":  "#9a9a94",
    "tng_visor_smoke":   "#2e3438",
    "tng_bookman_coat":  "#2c2a30",
    "tng_blanket_grey":  "#6a6a64",
    "tng_blanket_brown": "#5e4a3a",
    "tng_blanket_red":   "#8a3028",
    "tng_enamel_cream":  "#e2d8bc",
    "tng_enamel_red":    "#a8382c",
    "tng_enamel_blue":   "#24486e",
    "tng_enamel_chip":   "#2a2826",
    "tng_tyre_rubber":   "#222325",
    "tng_gauge_brass":   "#b08a48",
    "tng_rail_steel":    "#5b6066",
    "tng_rail_dark":     "#34383d",
    "tng_copper_wind":   "#b5643b",
    "tng_berth_rose":    "#c88478",
    "tng_lamp_amber":    "#f0a63a",
    "tng_lamp_green":    "#46c27a",
    "tng_lamp_red":      "#d8462e",
    "tng_lamp_glowcap":  "#9fe8c0",
    "tng_lamp_white":    "#f6f3ea",
}

TNG_PATTERNS = {
    "tng_crew_mosaic":     "tungang/crew-mosaic",
    "tng_enamel_signs":    "tungang/enamel-signs",
    "tng_highvis_stencil": "tungang/highvis-bead-stencil",
    "tng_loj_banner":      "tungang/loj-banner",
    "tng_loj_banner_b":    "tungang/loj-banner.b",
    "tng_loj_banner_c":    "tungang/loj-banner.c",
}
_TNG_MOTIF_CACHE: Dict[str, np.ndarray] = {}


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
        rgh = np.full((size, size), 0.74, dtype=np.float32)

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


def verify_tungang_patterns() -> None:
    for k, rel in TNG_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing Tungang pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_tng_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.25) -> np.ndarray:
    if key not in _TNG_MOTIF_CACHE:
        rel = TNG_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _TNG_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _TNG_MOTIF_CACHE[key]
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
def tungang_motif_scope():
    verify_tungang_patterns()
    register_palette(TNG_PALETTE_HEX)
    orig_motif = paint_mod.motif
    orig_pat_loader = _compiler.load_pattern_pbr
    orig_lib_loader = _compiler.load_library_pbr

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in TNG_PATTERNS:
            return _sample_tng_motif(base, w, h, fg, bg, aspect=aspect)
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
# 2. GEOMETRY, CONFORMANCE, GOGGLE, GAUGE, ARMOR & TACTILE GLOVE HELPERS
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


def _tng_sleeves(gid: str, paint: Any, ease: float = 0.0155, ease_end: float = 0.0078, f_end: float = 0.84, rows: int = 13, n: int = 28) -> List[Part]:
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


def _proud_front_apron(name: str, z_bot: float, z_top: float, paint: Any, host_parts: Any, width: float = 0.29, clearance: float = 0.0095) -> Part:
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    half_ang = max(0.20, min(0.55, width * 1.40))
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


def _brass_pressure_gauge(name: str, belt_pt: Part, ang_deg: float = 34.0) -> List[Part]:
    """Signature Tungang Fixer / Steam-Door 3D brass & cream-enamel pressure gauge on the belt."""
    mid_row = belt_pt.P[belt_pt.P.shape[0] // 2]
    pz = float(mid_row[:, 2].mean())
    c2 = spine_at(pz)[:2]
    rad = math.radians(ang_deg)
    d = np.array([math.sin(rad), -math.cos(rad), 0.0], dtype=np.float64)
    d /= np.linalg.norm(d)
    rel = mid_row[:, :2] - c2[None, :]
    best_j = int(np.argmax((rel[:, 0] * d[0] + rel[:, 1] * d[1]) / np.maximum(np.hypot(rel[:, 0], rel[:, 1]), 1e-6)))
    p_g = mid_row[best_j] + d * 0.009
    side = np.cross(np.array([0.0, 0.0, 1.0]), d)
    side /= np.linalg.norm(side)
    case_pt = rosette(f"{name}_case", p_g, d, side, 0.028, P("tng_gauge_brass", 0.02, fabric="metal.brass"), n=14, thick=0.011, rigid_joint="Hips")
    dial_pt = rosette(
        f"{name}_dial", p_g + d * 0.004, d, side, 0.021,
        _tag_pbr(P("tng_enamel_cream", 0.0, [B("top", 0.0, 0.006, "solid", "tng_enamel_red"), B("bottom", 0.0, 0.005, "solid", "tng_enamel_chip")], fabric="beads.glass"),
                 clearcoat=(0.86, 0.08)),
        n=14, thick=0.005, rigid_joint="Hips",
    )
    case_pt.role = "accessory"
    dial_pt.role = "accessory"
    case_pt.no_conform = True
    dial_pt.no_conform = True
    return [case_pt, dial_pt]


def _hip_pouch(name: str, belt_pt: Part, ang_deg: float, width: float, height: float, depth: float, paint: Any) -> Part:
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


def _tng_fingerless_gloves(
    gid: str,
    cuff_paint: Any,
    palm_paint: Any,
    f0: float = 0.54,
    add_rings: bool = False,
    ring_paint: Any = None,
    dorsal_plate_paint: Any = None,
) -> List[Part]:
    """Tungang climbing/feel fingerless gloves & vambraces (fingers & fingernails remain 100% bare!)."""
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

        if dorsal_plate_paint is not None:
            sgn_d = 1.0 if float(y_ax[1]) < 0.0 else -1.0
            n_dors = y_ax * sgn_d
            Q_sh = np.zeros((5, 9, 3), dtype=np.float64)
            for ri_s, ts in enumerate(np.linspace(0.08, 0.88, 5)):
                cc_s = w_pt + d_hand * float(ts)
                for cj_s, a_s in enumerate(np.linspace(-0.42 * math.pi, 0.42 * math.pi, 9)):
                    Q_sh[ri_s, cj_s] = cc_s + x_ax * (math.sin(a_s) * 0.044) + n_dors * (math.cos(a_s) * 0.026 + 0.004)
            sh_pt = pf.solidify_plate_grid(
                f"{gid}_plate_{side[0]}", Q_sh, dorsal_plate_paint,
                ref_origin=w_pt, thick=0.0038, rim_lip=0.0015, rigid_joint=side + "Hand", role="cuff", side=side[0],
            )
            sh_pt.is_arm = True
            out.append(sh_pt)
    return out


def _tng_trousers(
    gid: str,
    paint: Any,
    ease: float = 0.013,
    ease_end: float = 0.0078,
    bag: float = 0.005,
    tasset_paint: Any = None,
) -> List[Part]:
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=core.ANKLE + 0.026, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    if tasset_paint is not None:
        # Solidified `UpLeg`-weighted welded rail-plate thigh tassets for Strike-Champion (`garments-and-armor.md` §3.1)
        for s_tag, s_full, sgn_x in (("L", "LeftUpLeg", 1.0), ("R", "RightUpLeg", -1.0)):
            p_hip = J(s_full)
            p_kn = J("LeftLeg" if s_tag == "L" else "RightLeg")
            u_leg = p_kn - p_hip
            Q_t = np.zeros((7, 11, 3), dtype=np.float64)
            for ri, tv in enumerate(np.linspace(0.08, 0.62, 7)):
                c_ax = p_hip + u_leg * float(tv)
                for cj, ang in enumerate(np.linspace(-0.46 * math.pi, 0.34 * math.pi, 11)):
                    d_r = np.array([sgn_x * math.cos(ang), -math.sin(ang), 0.0], dtype=np.float64)
                    d_r /= np.linalg.norm(d_r)
                    hd = first_hit(c_ax, d_r, maxd=0.22, bvh=core.BVH)
                    r_sk = float(hd) if (hd is not None and 0.035 < hd < 0.16) else 0.088
                    Q_t[ri, cj] = c_ax + d_r * (r_sk + 0.020)
            tas = pf.solidify_plate_grid(
                f"{gid}_tasset_{s_tag}", Q_t, tasset_paint,
                ref_origin=p_hip, thick=0.0040, rim_lip=0.0016, rigid_joint=s_full, role="cuff", side=s_tag, no_conform=True,
            )
            pts.append(tas)
    return pts


def _tng_boots(
    gid: str,
    sole_paint: Any,
    shaft_paint: Any,
    cuff_paint: Any = None,
    top: float = 0.44,
    ease_top: float = 0.0090,
) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=ease_top, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0015)
    return bt


def _spherical_skull_dome(
    name: str,
    paint: Any,
    f_brow: float = 0.64,
    f_low: float = -0.08,
    ease: float = 0.0180,
    crown_lift: float = 0.0185,
    bulge: float = 0.008,
    rows: int = 16,
    n: int = 40,
) -> Part:
    """Spherical center-fixed hood/cap/helmet bowl (`<= +20 mm` above skull apex — zero ogive spire!)."""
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
    pt_out = Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head", role="headgear")
    return pt_out


def _outside_in_face_guard(
    name: str,
    paint: Any,
    f_top: float = 0.40,
    f_bot: float = -0.09,
    span_pi: float = 0.50,
    clearance: float = 0.0195,
    solid_plate: bool = False,
) -> Part:
    """Outside-in raycast lower-face frost veil or welded rail-plate Strike-Champion faceguard (`>= +19.5 mm`!)."""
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
            if solid_plate:
                # Angular welded rail-flange prow ridge (zero mustache/dwarf ornament!)
                prow = 0.0095 * (max(0.0, math.cos(az)) ** 2.6) * (0.4 + 0.6 * vf)
                Q[ri, cj] = c_ax + d_r * (r_skin + clearance + prow)
            else:
                drape = 0.0038 * (vf ** 1.3) * (0.5 + 0.5 * math.cos(az * 7.0))
                Q[ri, cj] = c_ax + d_r * (r_skin + clearance + drape)
    if solid_plate:
        hc = a + up * (0.50 * h_span)
        pt = pf.solidify_plate_grid(name, Q, paint, ref_origin=hc, thick=0.0042, rim_lip=0.0018, rigid_joint="Head", role="headgear")
        return pt
    return Part(name, Q, False, ["body"] * R_v, paint, rigid_joint="Head", role="headgear")


def _tng_goggles(
    gid: str,
    down: bool,
    strap_paint: Any,
    cup_paint: Any,
    rim_paint: Any,
    lens_paint: Any,
    over: float = 0.015,
    right_lens_paint: Any = None,
) -> List[Part]:
    """High-gloss 3D Ancient smoked visor-glass goggles (`CLEARCOAT=0.90`, `goggles_up` in holds vs `goggles_down` on surface)."""
    a, b, up, bk, left = head_frame()
    a = a.copy()
    b = b.copy()
    a[0] = 0.0
    b[0] = 0.0
    f = 0.400 if down else 0.680
    c = a + (b - a) * f
    over_use = 0.007 if down else float(over)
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
        cup = tube(f"{gid}_gcup{k}", [p0, p1], 0.028, cup_paint, n=14, rigid_joint="Head")
        rim = rosette(f"{gid}_grim{k}", p1, d, left, 0.030, rim_paint, n=14, thick=0.006, rigid_joint="Head")
        lp_use = right_lens_paint if (k == 0 and right_lens_paint is not None) else lens_paint
        lens = rosette(f"{gid}_glens{k}", p1 + d * 0.0035, d, left, 0.023, lp_use, n=14, thick=0.005, rigid_joint="Head")
        _tag_pbr(lens, clearcoat=(0.90, 0.07))
        for gp in (cup, rim, lens):
            gp.role = "headgear"
            pts.append(gp)
        ends.append(p1 - d * 0.006 - left * (0.020 * sx))
        d_tmp = -bk * 0.42 + left * (0.91 * sx)
        d_tmp /= np.linalg.norm(d_tmp)
        t_tmp = first_hit(c + d_tmp * 0.28, -d_tmp, maxd=0.28, bvh=core.BVH)
        h_tmp = ((0.28 - float(t_tmp)) if (t_tmp is not None and 0.035 < (0.28 - float(t_tmp)) < 0.180) else 0.090) + 0.007 + over_use
        tab = strap(f"{gid}_gtab{k}", [p1 - d * 0.008 + left * (0.024 * sx), c + d_tmp * h_tmp], 0.014, strap_paint, rigid_joint="Head")
        tab.role = "headgear"
        pts.append(tab)

    br_mid = c + up * 0.003 - bk * (h_nose + 0.004)
    br = strap(f"{gid}_gbridge", [ends[0], br_mid, ends[1]], 0.012, rim_paint, rigid_joint="Head")
    br.role = "headgear"
    pts.append(br)
    return pts


def _dorsal_pad(
    gid: str,
    pad_paint: Any,
    size: Tuple[float, float, float] = (0.19, 0.042, 0.23),
    z_center: Optional[float] = None,
) -> Tuple[List[Part], np.ndarray]:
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


def _tng_compile(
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
        culture="tungang",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    if slot == "gloves":
        ent.pop("hide_parts", None)
    return ent


# ===========================================================================================================
# 3. TEN SYMMETRIC M+F RIFT-LINE TUNGANG TIERS (`10 x 6 = 60` pieces/body = `120` total)
# ===========================================================================================================
def build_tungang_for_sex(sex: str) -> List[Dict[str, Any]]:
    TOP, SHOULDER, CHEST, WAIST, CROTCH, KNEE, ANKLE = (
        core.TOP, core.SHOULDER, core.CHEST, core.WAIST, core.CROTCH, core.KNEE, core.ANKLE
    )
    a_h, b_h, up_h, bk_h, left_h, _, _, f_brow_h, _, _ = head_landmarks_exact()
    a_c = np.array([0.0, float(a_h[1]), float(a_h[2])], dtype=np.float64)
    b_c = np.array([0.0, float(b_h[1]), float(b_h[2])], dtype=np.float64)
    d0_berth, d1_berth = BERTH_DIGITS[sex]

    items: List[Dict[str, Any]] = []

    brass_p = P("tng_gauge_brass", 0.02, fabric="metal.brass")
    copper_p = P("tng_copper_wind", 0.02, fabric="metal.bronze")
    rail_steel_p = P("tng_rail_steel", 0.03, fabric="metal.steel.hammered")
    tread_plate_p = P("tng_rail_dark", 0.04, fabric="armor.salvage.tread_plate")
    tyre_p = P("tng_tyre_rubber", 0.06, fabric="rubber.tyre")

    visor_lens_p = _tag_pbr(
        P("tng_visor_smoke", 0.01, [B("top", 0.0, 0.006, "solid", "tng_shine_shadow")], fabric="glass.moonglass.leaded"),
        clearcoat=(0.90, 0.07),
    )
    highvis_bead_p = _tag_pbr(
        P("tng_bead_shine", 0.01, [
            B("top", 0.0, 0.010, "tng_highvis_stencil", "tng_bead_shine", "tng_steward_orange", 0.03),
            B("bottom", 0.0, 0.010, "tng_highvis_stencil", "tng_bead_shine", "tng_steward_orange", 0.03),
        ], fabric="beads.glass"),
        pattern="tungang/highvis-bead-stencil", pat_albedo_mix=0.45, clearcoat=(0.90, 0.07),
    )
    enamel_red_p = _tag_pbr(
        P("tng_enamel_cream", 0.0, [B("top", 0.0, 0.014, "solid", "tng_enamel_red"), B("bottom", 0.0, 0.004, "solid", "tng_enamel_chip")], fabric="beads.glass"),
        clearcoat=(0.88, 0.08),
    )
    enamel_blue_p = _tag_pbr(
        P("tng_enamel_cream", 0.0, [B("top", 0.0, 0.014, "solid", "tng_enamel_blue"), B("bottom", 0.0, 0.004, "solid", "tng_enamel_chip")], fabric="beads.glass"),
        clearcoat=(0.88, 0.08),
    )

    # -------------------------------------------------------------------------------------------------------
    # TIER 1: `crew` — Rift-Line Gallery Crew (Felt hood + goggles UP, dark canvas & mat-felt vest, bedroll)
    # -------------------------------------------------------------------------------------------------------
    h1_hood_p = _tag_pbr(
        P("tng_mat_felt", 0.06, [B("bottom", 0.0, 0.024, "tng_crew_mosaic", "tng_blanket_brown", "tng_canvas_dark", 0.05)], fabric="cloth.felt.boiled"),
        pattern="tungang/crew-mosaic", pat_albedo_mix=0.34,
    )
    h1_dome = _spherical_skull_dome(f"tng_{sex}_crew_dome", h1_hood_p, f_low=-0.10, bulge=0.014)
    h1_gog = _tng_goggles(
        f"tng_{sex}_crew", down=False,
        strap_paint=P("tng_leather_dark", 0.04, fabric="leather.cuir_bouilli"),
        cup_paint=P("tng_fungus_leather", 0.04, [B("top", 0.0, 0.008, "solid", "tng_gauge_brass")], fabric="leather.cuir_bouilli"),
        rim_paint=brass_p, lens_paint=visor_lens_p, over=0.024,
    )
    items.append(_tng_compile(f"tng_{sex}_crew_hood_up", "Tungang Line-Crew Felt Hood & Brow Goggles", "head",
                              [h1_dome, h1_gog], covers_hair=True, covers_face=False))

    vest_h = TOP - WAIST + 0.03
    t1_jkt_p = _tag_pbr(
        P("tng_canvas_dark", 0.07, [
            B("bottom", 0.0, 0.028, "solid", "tng_mat_felt"),
        ], [
            PN(0.00, 0.17, "quilt", "tng_blanket_brown", "tng_mat_felt", 0.14, down=vest_h),
            PN(0.83, 1.00, "quilt", "tng_blanket_brown", "tng_mat_felt", 0.14, down=vest_h),
            PN(0.33, 0.47, "tng_crew_mosaic", "tng_blanket_brown", "tng_mat_felt", 0.16, down=vest_h),
            PN(0.53, 0.67, "tng_crew_mosaic", "tng_blanket_brown", "tng_mat_felt", 0.16, down=vest_h),
        ], fabric="cloth.canvas.oiled"),
        pattern="tungang/crew-mosaic", pat_albedo_mix=0.28,
    )
    t1_trunk = torso_tube(f"tng_{sex}_crew_jkt_t", TOP - 0.004, CROTCH - 0.06, 0.018, t1_jkt_p,
                          n=48, rows=19, hang_from=WAIST - 0.02, hang_side=CROTCH + 0.05, flare=0.06,
                          group_below=CROTCH + 0.02, hull_from=WAIST)
    t1_slvs = _tng_sleeves(f"tng_{sex}_crew", P("tng_canvas_dark", 0.07, [B("bottom", 0.0, 0.042, "solid", "tng_mat_felt")], fabric="cloth.canvas.oiled"))
    _pre_expand_trunk_for_sleeves(t1_trunk, t1_slvs)
    t1_cowl = _proud_shawl(f"tng_{sex}_crew_cowl", 0.104, P("tng_mat_felt", 0.06, [B("bottom", 0.0, 0.014, "solid", "tng_blanket_red")], fabric="cloth.felt.boiled"), [t1_trunk])
    t1_belt = _proud_belt(f"tng_{sex}_crew_belt", WAIST - 0.030, WAIST + 0.026,
                          P("tng_fixer_canvas", 0.06, [B("top", 0.0, 0.008, "solid", "tng_enamel_chip")], fabric="cloth.canvas.oiled"),
                          [t1_trunk])
    t1_bkl = _centerline_disc(f"tng_{sex}_crew_bkl", WAIST, 0.021, brass_p, [t1_belt])
    t1_p1 = _hip_pouch(f"tng_{sex}_crew_pchL", t1_belt, 76.0, 0.092, 0.108, 0.048, P("tng_fungus_leather", 0.05, [B("top", 0.0, 0.022, "solid", "tng_leather_dark")], fabric="leather.cuir_bouilli"))
    t1_p2 = _hip_pouch(f"tng_{sex}_crew_pchR", t1_belt, -76.0, 0.092, 0.108, 0.048, P("tng_fungus_leather", 0.05, [B("top", 0.0, 0.022, "solid", "tng_leather_dark")], fabric="leather.cuir_bouilli"))
    items.append(_tng_compile(f"tng_{sex}_crew_jacket", "Tungang Line-Crew Dark Canvas Jacket & Mat-Felt Vest", "torso",
                              [t1_trunk, t1_cowl, t1_belt, t1_bkl, t1_p1, t1_p2, t1_slvs]))

    items.append(_tng_compile(
        f"tng_{sex}_crew_fingerless", "Tungang Line-Crew Fingerless Fungus-Leather Climbing Gloves", "gloves",
        _tng_fingerless_gloves(
            f"tng_{sex}_crew_glv",
            P("tng_mat_felt", 0.06, [B("top", 0.0, 0.014, "solid", "tng_leather_dark")], fabric="cloth.felt.boiled"),
            P("tng_fungus_leather", 0.05, fabric="leather.cuir_bouilli"),
        ),
    ))
    items.append(_tng_compile(
        f"tng_{sex}_crew_trousers", "Tungang Line-Crew Dark Canvas Gallery Trousers", "legs",
        _tng_trousers(f"tng_{sex}_crew_tr", P("tng_canvas_dark", 0.07, [B("bottom", 0.0, 0.035, "solid", "tng_mat_felt")], fabric="cloth.canvas.oiled")),
        legged=True,
    ))
    items.append(_tng_compile(
        f"tng_{sex}_crew_boots", "Tungang Line-Crew Felt Boots with Ancient Tyre Soles", "feet",
        _tng_boots(f"tng_{sex}_crew_bt", tyre_p,
                   P("tng_mat_felt", 0.06, [B("top", 0.0, 0.030, "solid", "tng_leather_dark"), B("bottom", 0.0, 0.030, "solid", "tng_tyre_rubber")], fabric="cloth.felt.boiled")),
    ))
    b1_pad, b1_m = _dorsal_pad(f"tng_{sex}_crew_bk", P("tng_blanket_brown", 0.06, fabric=WOOL))
    b1_roll, b1_c = _dorsal_box(f"tng_{sex}_crew_bedroll", b1_m, 0.01, 0.0, 0.25, 0.21, 0.088,
                                P("tng_blanket_grey", 0.07, [B("top", 0.0, 0.030, "solid", "tng_blanket_red"), B("bottom", 0.0, 0.030, "solid", "tng_blanket_red")], fabric="cloth.wool.fulled"))
    b1_jar = rosette(f"tng_{sex}_crew_glowjar", b1_c + np.array([0.0, 0.048, -0.045]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.032,
                     _tag_pbr(P("tng_lamp_glowcap", 0.01, [B("bottom", 0.0, 0.008, "solid", "tng_gauge_brass")], fabric="glass.moonglass.leaded"),
                              emissive="#9fe8c0", emissive_energy=1.5, clearcoat=(0.90, 0.07)),
                     n=12, thick=0.012, rigid_joint="Spine2")
    items.append(_tng_compile(f"tng_{sex}_crew_blanket_roll", "Grey Union Blanket Roll & Glow-Cap Passage Jar", "back",
                              _lock_dorsal([b1_pad, b1_roll, b1_jar])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 2: `crew_surface` — Night-Turn Surface & Shaft-Head Crew (Oilskin hood + goggles DOWN + frost veil)
    # -------------------------------------------------------------------------------------------------------
    h2_hood_p = _tag_pbr(
        P("tng_canvas_dark", 0.05, [B("bottom", 0.0, 0.026, "tng_loj_banner", "tng_blanket_red", "tng_enamel_cream", 0.05)], fabric="cloth.oilskin.tarred_seams"),
        pattern="tungang/crew-mosaic", pat_albedo_mix=0.28,
    )
    h2_dome = _spherical_skull_dome(f"tng_{sex}_surf_dome", h2_hood_p, f_low=-0.10, bulge=0.016)
    h2_veil = _outside_in_face_guard(f"tng_{sex}_surf_veil", P("tng_canvas_dark", 0.05, [B("top", 0.0, 0.012, "solid", "tng_blanket_red")], fabric="cloth.oilskin.tarred_seams"))
    h2_gog = _tng_goggles(
        f"tng_{sex}_surf", down=True,
        strap_paint=P("tng_tyre_rubber", 0.05, fabric="rubber.tyre"),
        cup_paint=P("tng_leather_dark", 0.04, fabric="leather.cuir_bouilli"),
        rim_paint=brass_p, lens_paint=visor_lens_p,
    )
    items.append(_tng_compile(f"tng_{sex}_surface_hood_down", "Tungang Surface-Turn Tarred Hood & Smoked Glare Goggles", "head",
                              [h2_dome, h2_veil, h2_gog], covers_hair=True, covers_face=True))

    t2_parka_p = _tag_pbr(
        P("tng_canvas_dark", 0.05, [
            B("bottom", 0.0, 0.036, "tng_loj_banner", "tng_blanket_red", "tng_enamel_cream", 0.05),
        ], [PN(0.46, 0.54, "buttons", "tng_gauge_brass", "tng_enamel_chip", 0.08, down=0.36)], fabric="cloth.oilskin.tarred_seams"),
        pattern="tungang/loj-banner", pat_albedo_mix=0.22,
    )
    t2_trunk = torso_tube(f"tng_{sex}_surf_parka_t", TOP - 0.004, CROTCH - 0.08, 0.019, t2_parka_p,
                          n=48, rows=20, hang_from=WAIST - 0.02, hang_side=CROTCH + 0.05, flare=0.08,
                          group_below=CROTCH + 0.02, hull_from=WAIST)
    t2_slvs = _tng_sleeves(f"tng_{sex}_surf", P("tng_canvas_dark", 0.05, [B("bottom", 0.0, 0.040, "solid", "tng_tyre_rubber")], fabric="cloth.oilskin.tarred_seams"))
    _pre_expand_trunk_for_sleeves(t2_trunk, t2_slvs)
    t2_yoke = _proud_shawl(f"tng_{sex}_surf_yoke", 0.110, P("tng_blanket_grey", 0.06, [B("bottom", 0.0, 0.016, "solid", "tng_blanket_red")], fabric="cloth.felt.boiled"), [t2_trunk])
    t2_belt = _proud_belt(f"tng_{sex}_surf_belt", WAIST - 0.030, WAIST + 0.028, tyre_p, [t2_trunk])
    t2_bkl = _centerline_disc(f"tng_{sex}_surf_bkl", WAIST, 0.022, rail_steel_p, [t2_belt])
    t2_pch = _hip_pouch(f"tng_{sex}_surf_spikes", t2_belt, -76.0, 0.098, 0.120, 0.052, P("tng_leather_dark", 0.05, [B("top", 0.0, 0.020, "solid", "tng_gauge_brass")], fabric="leather.cuir_bouilli"))
    items.append(_tng_compile(f"tng_{sex}_surface_parka", "Tungang Surface-Turn Tarred Oilskin Parka & Spike Belt", "torso",
                              [t2_trunk, t2_yoke, t2_belt, t2_bkl, t2_pch, t2_slvs]))

    items.append(_tng_compile(
        f"tng_{sex}_surface_gloves", "Tungang Surface-Turn Fingerless Insulated Winch Wraps", "gloves",
        _tng_fingerless_gloves(
            f"tng_{sex}_surf_glv",
            P("tng_canvas_dark", 0.05, [B("top", 0.0, 0.016, "solid", "tng_blanket_red")], fabric="cloth.oilskin.tarred_seams"),
            P("tng_leather_dark", 0.05, fabric="leather.foundry.pigskin"),
            f0=0.50,
        ),
    ))
    items.append(_tng_compile(
        f"tng_{sex}_surface_trousers", "Tungang Surface-Turn Tarred Windproof Shaft Trousers", "legs",
        _tng_trousers(f"tng_{sex}_surf_tr", P("tng_canvas_dark", 0.05, [
            B("top", 0.35, 0.50, "solid", "tng_tyre_rubber"),
            B("bottom", 0.0, 0.040, "solid", "tng_mat_felt"),
        ], fabric="cloth.oilskin.tarred_seams")),
        legged=True,
    ))
    items.append(_tng_compile(
        f"tng_{sex}_surface_boots", "Tungang Surface-Turn Salvage Tread-Plate & Tyre Ice Boots", "feet",
        _tng_boots(f"tng_{sex}_surf_bt", tread_plate_p,
                   P("tng_tyre_rubber", 0.06, [B("top", 0.0, 0.032, "solid", "tng_mat_felt"), B("bottom", 0.0, 0.025, "solid", "tng_rail_steel")], fabric="rubber.tyre"),
                   top=0.48),
    ))
    b2_pad, b2_m = _dorsal_pad(f"tng_{sex}_surf_bk", P("tng_canvas_dark", 0.05, fabric="cloth.oilskin.tarred_seams"))
    b2_pack, b2_c = _dorsal_box(f"tng_{sex}_surf_pack", b2_m, 0.0, 0.0, 0.22, 0.25, 0.088,
                                P("tng_blanket_grey", 0.06, [B("top", 0.0, 0.024, "solid", "tng_tyre_rubber"), B("bottom", 0.0, 0.024, "solid", "tng_blanket_red")], fabric="cloth.canvas.oiled"))
    b2_lamp = rosette(f"tng_{sex}_surf_whitelamp", b2_c + np.array([0.0, 0.048, 0.015]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.034,
                      _tag_pbr(P("tng_lamp_white", 0.01, [B("top", 0.0, 0.012, "solid", "tng_enamel_chip")], fabric="glass.moonglass.leaded"),
                               emissive="#f6f3ea", emissive_energy=1.5, clearcoat=(0.90, 0.07)),
                      n=14, thick=0.012, rigid_joint="Spine2")
    items.append(_tng_compile(f"tng_{sex}_surface_winch_pack", "Shaft-Head Winch Cable Pack & Hooded White Danger-Lamp", "back",
                              _lock_dorsal([b2_pad, b2_pack, b2_lamp])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 3: `fixer` — Line Fixer & Bogie Machinist (Bare-headed `goggles_up` + `#8a8264` coveralls + fungus apron + gauge)
    # -------------------------------------------------------------------------------------------------------
    h3_gog = _tng_goggles(
        f"tng_{sex}_fixer", down=False,
        strap_paint=P("tng_leather_dark", 0.04, [B("top", 0.0, 0.004, "solid", "tng_enamel_chip")], fabric="leather.cuir_bouilli"),
        cup_paint=P("tng_fungus_leather", 0.04, [B("top", 0.0, 0.008, "solid", "tng_gauge_brass")], fabric="leather.cuir_bouilli"),
        rim_paint=brass_p, lens_paint=visor_lens_p, over=0.015,
    )
    items.append(_tng_compile(f"tng_{sex}_fixer_goggles", "Tungang Fixer Bare-Headed Smoked Brow Goggles", "head",
                              h3_gog, covers_hair=False, covers_face=False))

    t3_cov_p = _tag_pbr(
        P("tng_fixer_canvas", 0.07, [
            B("bottom", 0.0, 0.025, "solid", "tng_canvas_dark"),
        ], [
            PN(0.485, 0.515, "buttons", "tng_gauge_brass", "tng_canvas_dark", 0.07, down=TOP - WAIST),
        ], fabric="cloth.canvas.oiled"),
        pattern="tungang/crew-mosaic", pat_albedo_mix=0.18,
    )
    t3_trunk = torso_tube(f"tng_{sex}_fixer_cov_t", TOP - 0.004, WAIST - 0.052, 0.015, t3_cov_p, n=48, rows=14, hull_from=WAIST)
    t3_slvs = _tng_sleeves(f"tng_{sex}_fixer", P("tng_fixer_canvas", 0.07, [B("bottom", 0.0, 0.040, "solid", "tng_canvas_dark")], fabric="cloth.canvas.oiled"), f_end=0.56, rows=9)
    _pre_expand_trunk_for_sleeves(t3_trunk, t3_slvs)
    # Fixer's signature amber lamp-code work kerchief (`TUNGANG-OUTFITS.md`)
    t3_kerchief = _proud_shawl(f"tng_{sex}_fixer_kerchief", 0.098, P("tng_lamp_amber", 0.05, [B("bottom", 0.0, 0.010, "solid", "tng_orange_worn")], fabric=COTTON), [t3_trunk], drop=0.072)
    t3_apron = _proud_front_apron(
        f"tng_{sex}_fixer_apron", KNEE + 0.08, CHEST + 0.02,
        P("tng_fungus_leather", 0.05, [
            B("top", 0.0, 0.022, "solid", "tng_leather_dark"),
            B("bottom", 0.0, 0.020, "solid", "tng_leather_dark"),
            B("top", 0.28, 0.42, "quilt", "tng_leather_dark", "tng_fungus_leather", 0.09),
        ], fabric="leather.foundry.pigskin"),
        [t3_trunk], width=0.31,
    )
    t3_belt = _proud_belt(f"tng_{sex}_fixer_belt", WAIST - 0.032, WAIST + 0.028,
                          P("tng_leather_dark", 0.05, [B("top", 0.0, 0.008, "solid", "tng_gauge_brass")], fabric="leather.cuir_bouilli"),
                          [t3_trunk, t3_apron])
    t3_bkl = _centerline_disc(f"tng_{sex}_fixer_bkl", WAIST, 0.022, brass_p, [t3_belt])
    t3_gauge = _brass_pressure_gauge(f"tng_{sex}_fixer_gauge", t3_belt, ang_deg=34.0)
    t3_spanner = _hip_pouch(f"tng_{sex}_fixer_holster", t3_belt, -78.0, 0.082, 0.130, 0.044, rail_steel_p)
    items.append(_tng_compile(f"tng_{sex}_fixer_coveralls", "Tungang Fixer Canvas Coveralls, Fungus-Leather Apron & Gauge", "torso",
                              [t3_trunk, t3_kerchief, t3_apron, t3_belt, t3_bkl, t3_gauge, t3_spanner, t3_slvs]))

    items.append(_tng_compile(
        f"tng_{sex}_fixer_wraps", "Tungang Fixer Fingerless Bearing-Grease Leather Wraps", "gloves",
        _tng_fingerless_gloves(
            f"tng_{sex}_fixer_glv",
            P("tng_leather_dark", 0.05, [B("top", 0.0, 0.014, "solid", "tng_lamp_amber")], fabric="leather.foundry.pigskin"),
            P("tng_fungus_leather", 0.05, fabric="leather.foundry.pigskin"),
            f0=0.62, add_rings=True, ring_paint=brass_p,
        ),
    ))
    items.append(_tng_compile(
        f"tng_{sex}_fixer_legs", "Tungang Fixer Coverall Trousers with Fungus-Leather Knee Patches", "legs",
        _tng_trousers(f"tng_{sex}_fixer_tr", P("tng_fixer_canvas", 0.07, [
            B("top", 0.34, 0.50, "quilt", "tng_leather_dark", "tng_fungus_leather", 0.06),
            B("bottom", 0.0, 0.032, "solid", "tng_canvas_dark"),
        ], fabric="cloth.canvas.oiled")),
        legged=True,
    ))
    items.append(_tng_compile(
        f"tng_{sex}_fixer_boots", "Tungang Fixer Oil-Proof Pigskin & Ancient Tyre Boots", "feet",
        _tng_boots(f"tng_{sex}_fixer_bt", tyre_p,
                   P("tng_leather_dark", 0.05, [B("top", 0.0, 0.028, "solid", "tng_fixer_canvas"), B("bottom", 0.0, 0.026, "solid", "tng_tyre_rubber")], fabric="leather.foundry.pigskin")),
    ))
    b3_pad, b3_m = _dorsal_pad(f"tng_{sex}_fixer_bk", P("tng_leather_dark", 0.05, fabric="leather.foundry.pigskin"))
    b3_box, b3_c = _dorsal_box(
        f"tng_{sex}_fixer_toolbox", b3_m, -0.01, 0.0, 0.23, 0.24, 0.086,
        _tag_pbr(P("tng_enamel_blue", 0.02, [B("top", 0.0, 0.022, "solid", "tng_enamel_chip"), B("bottom", 0.0, 0.022, "solid", "tng_gauge_brass")], fabric="metal.tin.patchwork"),
                 pattern="tungang/enamel-signs", pat_albedo_mix=0.45),
    )
    b3_spool = tube(f"tng_{sex}_fixer_coil", [b3_c + np.array([-0.085, 0.025, 0.135]), b3_c + np.array([0.085, 0.025, 0.135])], 0.028, copper_p, n=12, rigid_joint="Spine2")
    items.append(_tng_compile(f"tng_{sex}_fixer_grease_rig", "Enamel Station Toolbox, Hearth-Wax Drum & Copper Winding Spool", "back",
                              _lock_dorsal([b3_pad, b3_box, b3_spool])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 4: `third_rail_lineman` — Hot-Door Power-Hall & Third-Rail Lineman (Insulated rubber cap + goggles DOWN)
    # -------------------------------------------------------------------------------------------------------
    h4_cap_p = _tag_pbr(
        P("tng_tyre_rubber", 0.05, [B("bottom", 0.0, 0.024, "tng_enamel_signs", "tng_enamel_cream", "tng_enamel_red", 0.05)], fabric="rubber.tyre"),
        pattern="tungang/enamel-signs", pat_albedo_mix=0.30,
    )
    h4_dome = _spherical_skull_dome(f"tng_{sex}_line_dome", h4_cap_p, f_low=-0.04, bulge=0.010)
    h4_gog = _tng_goggles(
        f"tng_{sex}_line", down=True,
        strap_paint=tyre_p, cup_paint=copper_p, rim_paint=brass_p, lens_paint=visor_lens_p,
    )
    items.append(_tng_compile(f"tng_{sex}_lineman_cap", "Hot-Door Lineman Insulated Rubber Cap & Arc-Visor Goggles", "head",
                              [h4_dome, h4_gog], covers_hair=True, covers_face=True))

    t4_jkt_p = _tag_pbr(
        P("tng_canvas_dark", 0.05, [
            B("bottom", 0.0, 0.036, "tng_highvis_stencil", "tng_bead_shine", "tng_lamp_amber", 0.05),
        ], fabric="cloth.oiled.alkali"),
        pattern="tungang/crew-mosaic", pat_albedo_mix=0.22,
    )
    t4_trunk = torso_tube(f"tng_{sex}_line_jkt_t", TOP - 0.004, CROTCH - 0.05, 0.018, t4_jkt_p,
                          n=48, rows=19, hang_from=WAIST - 0.02, hang_side=CROTCH + 0.05, flare=0.07,
                          group_below=CROTCH + 0.02, hull_from=WAIST)
    t4_slvs = _tng_sleeves(f"tng_{sex}_line", P("tng_tyre_rubber", 0.05, [B("bottom", 0.0, 0.036, "solid", "tng_copper_wind")], fabric="rubber.tyre"))
    _pre_expand_trunk_for_sleeves(t4_trunk, t4_slvs)
    t4_capelet = _proud_shawl(f"tng_{sex}_line_capelet", 0.114, P("tng_tyre_rubber", 0.05, [B("bottom", 0.0, 0.016, "solid", "tng_lamp_amber")], fabric="rubber.tyre"), [t4_trunk])
    t4_sash = _proud_crossed_sash(f"tng_{sex}_line_busbar", P("tng_leather_dark", 0.04, [B("top", 0.0, 0.008, "solid", "tng_copper_wind")], fabric="leather.cuir_bouilli"), [t4_trunk], width=0.048)
    t4_belt = _proud_belt(f"tng_{sex}_line_belt", WAIST - 0.030, WAIST + 0.028, tyre_p, [t4_trunk, t4_sash])
    t4_bkl = _centerline_disc(f"tng_{sex}_line_bkl", WAIST, 0.022, copper_p, [t4_belt])
    t4_gauge = _brass_pressure_gauge(f"tng_{sex}_line_volt", t4_belt, ang_deg=-36.0)
    t4_amber = _centerline_disc(f"tng_{sex}_line_amber", CHEST + 0.045, 0.016,
                                _tag_pbr(P("tng_lamp_amber", 0.01, [B("bottom", 0.0, 0.006, "solid", "tng_gauge_brass")], fabric="beads.glass"),
                                         emissive="#f0a63a", emissive_energy=1.4, clearcoat=(0.88, 0.08)),
                                [t4_trunk, t4_sash], x_off=0.055)
    items.append(_tng_compile(f"tng_{sex}_lineman_jerkin", "Hot-Door Lineman Dielectric Rubber-Mantle Coat & Voltmeter Belt", "torso",
                              [t4_trunk, t4_capelet, t4_sash, t4_belt, t4_bkl, t4_gauge, t4_amber, t4_slvs]))

    items.append(_tng_compile(
        f"tng_{sex}_lineman_gauntlets", "Hot-Door Lineman Knuckle-Stop Dielectric Rubber Gauntlets", "gloves",
        _tng_fingerless_gloves(
            f"tng_{sex}_line_glv",
            P("tng_tyre_rubber", 0.05, [B("top", 0.0, 0.018, "solid", "tng_lamp_amber")], fabric="rubber.tyre"),
            P("tng_fungus_leather", 0.05, fabric="rubber.tyre"),
            f0=0.46, add_rings=True, ring_paint=copper_p,
        ),
    ))
    items.append(_tng_compile(
        f"tng_{sex}_lineman_breeches", "Hot-Door Lineman Rubber-Aproned Power-Hall Trousers", "legs",
        _tng_trousers(f"tng_{sex}_line_tr", P("tng_canvas_dark", 0.06, [
            B("top", 0.30, 0.54, "solid", "tng_tyre_rubber"),
            B("bottom", 0.0, 0.036, "solid", "tng_copper_wind"),
        ], fabric="cloth.oiled.alkali")),
        legged=True,
    ))
    items.append(_tng_compile(
        f"tng_{sex}_lineman_boots", "Hot-Door Lineman Double-Vulcanized Dielectric Tyre Boots", "feet",
        _tng_boots(f"tng_{sex}_line_bt", tyre_p,
                   P("tng_tyre_rubber", 0.05, [B("top", 0.0, 0.028, "solid", "tng_lamp_amber"), B("bottom", 0.0, 0.022, "solid", "tng_copper_wind")], fabric="rubber.tyre"),
                   top=0.46),
    ))
    b4_pad, b4_m = _dorsal_pad(f"tng_{sex}_line_bk", tyre_p)
    b4_cell, b4_c = _dorsal_box(
        f"tng_{sex}_line_cells", b4_m, 0.0, 0.0, 0.22, 0.25, 0.090,
        _tag_pbr(P("tng_rail_steel", 0.02, [B("top", 0.0, 0.024, "solid", "tng_copper_wind"), B("bottom", 0.0, 0.024, "solid", "tng_copper_wind")], fabric="armor.ancient.hex_weave"),
                 pattern="tungang/enamel-signs", pat_albedo_mix=0.30),
    )
    b4_live = rosette(f"tng_{sex}_line_greenlamp", b4_c + np.array([0.0, 0.048, 0.015]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.034,
                      _tag_pbr(P("tng_lamp_green", 0.01, [B("bottom", 0.0, 0.008, "solid", "tng_gauge_brass")], fabric="glass.moonglass.leaded"),
                               emissive="#46c27a", emissive_energy=1.6, clearcoat=(0.90, 0.07)),
                      n=14, thick=0.012, rigid_joint="Spine2")
    items.append(_tng_compile(f"tng_{sex}_lineman_cell_pack", "Recharged Ancient Power-Cell Rack & Green Line-Live Lamp", "back",
                              _lock_dorsal([b4_pad, b4_cell, b4_live])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 5: `bore_shield_sapper` — Collapsed-Bore & Precast-Ring Heavy Sapper (Salvage-steel Brodie helm + goggles UP)
    # -------------------------------------------------------------------------------------------------------
    h5_bowl = _spherical_skull_dome(f"tng_{sex}_sapper_bowl", tread_plate_p, f_low=0.04, crown_lift=0.0190, bulge=0.006)
    h5_brim = brim(f"tng_{sex}_sapper_brim", 0.58, 0.048, rail_steel_p, droop=0.012, rows=4, n=40)
    h5_brim.role = "headgear"
    h5_gog = _tng_goggles(
        f"tng_{sex}_sapper", down=False,
        strap_paint=P("tng_leather_dark", 0.04, fabric="leather.cuir_bouilli"),
        cup_paint=rail_steel_p, rim_paint=brass_p, lens_paint=visor_lens_p, over=0.025,
    )
    c_sl = a_c + (b_c - a_c) * (f_brow_h + 0.18)
    t_sl = first_hit(c_sl - bk_h * 0.28, bk_h, maxd=0.28, bvh=core.BVH)
    p_sl = c_sl - bk_h * (((0.28 - float(t_sl)) if t_sl is not None else 0.102) + 0.028)
    h5_lamp = rosette(f"tng_{sex}_sapper_lamp", p_sl, -bk_h, up_h, 0.020,
                      _tag_pbr(P("tng_lamp_green", 0.01, [B("bottom", 0.0, 0.007, "solid", "tng_gauge_brass")], fabric="glass.moonglass.leaded"),
                               emissive="#46c27a", emissive_energy=1.6, clearcoat=(0.90, 0.07)),
                      n=12, thick=0.010, rigid_joint="Head")
    h5_lamp.role = "headgear"
    items.append(_tng_compile(f"tng_{sex}_sapper_helm", "Bore-Sapper Salvage-Steel Tunnel Brodie Helm & Line Lamp", "head",
                              [h5_bowl, h5_brim, h5_gog, h5_lamp], covers_hair=True, covers_face=False))

    t5_brig_p = _tag_pbr(
        P("tng_canvas_dark", 0.06, [
            B("bottom", 0.0, 0.038, "solid", "tng_rail_dark"),
        ], [PN(0.20, 0.80, "tng_crew_mosaic", "tng_rail_steel", "tng_canvas_dark", 0.20, down=0.36)], fabric="armor.salvage.tread_plate"),
        pattern="tungang/crew-mosaic", pat_albedo_mix=0.26,
    )
    t5_trunk = torso_tube(f"tng_{sex}_sapper_brig_t", TOP - 0.004, CROTCH - 0.05, 0.019, t5_brig_p,
                          n=48, rows=19, hang_from=WAIST - 0.02, hang_side=CROTCH + 0.05, flare=0.06,
                          group_below=CROTCH + 0.02, hull_from=WAIST)
    t5_slvs = _tng_sleeves(f"tng_{sex}_sapper", P("tng_mat_felt", 0.06, [B("bottom", 0.0, 0.036, "solid", "tng_rail_dark")], fabric="cloth.quilted"))
    _pre_expand_trunk_for_sleeves(t5_trunk, t5_slvs)
    t5_yoke = _proud_shawl(f"tng_{sex}_sapper_gorget", 0.114, rail_steel_p, [t5_trunk])
    t5_belt = _proud_belt(f"tng_{sex}_sapper_belt", WAIST - 0.032, WAIST + 0.028, P("tng_leather_dark", 0.05, [B("top", 0.0, 0.008, "solid", "tng_rail_steel")], fabric="leather.cuir_bouilli"), [t5_trunk])
    t5_bkl = _centerline_disc(f"tng_{sex}_sapper_bkl", WAIST, 0.024, rail_steel_p, [t5_belt])
    t5_gauge = _brass_pressure_gauge(f"tng_{sex}_sapper_gauge", t5_belt, ang_deg=36.0)
    t5_wedges = _hip_pouch(f"tng_{sex}_sapper_wedges", t5_belt, -76.0, 0.095, 0.120, 0.050, tread_plate_p)
    items.append(_tng_compile(f"tng_{sex}_sapper_brigandine", "Bore-Sapper Bolted Tread-Plate Brigandine & Wedge Belt", "torso",
                              [t5_trunk, t5_yoke, t5_belt, t5_bkl, t5_gauge, t5_wedges, t5_slvs]))

    items.append(_tng_compile(
        f"tng_{sex}_sapper_bracers", "Bore-Sapper Fingerless Tread-Plate Splint Bracers", "gloves",
        _tng_fingerless_gloves(
            f"tng_{sex}_sapper_glv",
            tread_plate_p,
            P("tng_leather_dark", 0.05, fabric="leather.foundry.pigskin"),
            f0=0.46, dorsal_plate_paint=rail_steel_p,
        ),
    ))
    items.append(_tng_compile(
        f"tng_{sex}_sapper_trousers", "Bore-Sapper Rubble-Padded Canvas & Tread-Knee Trousers", "legs",
        _tng_trousers(f"tng_{sex}_sapper_tr", P("tng_canvas_dark", 0.06, [
            B("top", 0.34, 0.52, "solid", "tng_rail_dark"),
            B("bottom", 0.0, 0.040, "solid", "tng_mat_felt"),
        ], fabric="cloth.quilted")),
        legged=True,
    ))
    items.append(_tng_compile(
        f"tng_{sex}_sapper_boots", "Bore-Sapper Iron-Shod Tread-Plate & Tyre Boots", "feet",
        _tng_boots(f"tng_{sex}_sapper_bt", tread_plate_p,
                   P("tng_rail_dark", 0.04, [B("top", 0.0, 0.030, "solid", "tng_leather_dark"), B("bottom", 0.0, 0.025, "solid", "tng_rail_steel")], fabric="armor.salvage.tread_plate"),
                   top=0.46),
    ))
    b5_pad, b5_m = _dorsal_pad(f"tng_{sex}_sapper_bk", P("tng_leather_dark", 0.05, fabric="leather.cuir_bouilli"))
    b5_cradle, b5_c = _dorsal_box(f"tng_{sex}_sapper_jack", b5_m, 0.0, 0.0, 0.22, 0.26, 0.088, tread_plate_p)
    b5_screw = tube(f"tng_{sex}_sapper_screw", [b5_c + np.array([0.0, 0.038, 0.145]), b5_c + np.array([0.0, 0.038, -0.145])], 0.022, rail_steel_p, n=12, rigid_joint="Spine2")
    items.append(_tng_compile(f"tng_{sex}_sapper_jack_pack", "Precast Bore-Ring Screw-Jack & Timbering Bolt Rig", "back",
                              _lock_dorsal([b5_pad, b5_cradle, b5_screw])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 6: `lamp_code_signalman` — Crossover & Airlock Lamp-Code Signalman (High-vis bead chevrons + 3-aspect rack)
    # -------------------------------------------------------------------------------------------------------
    h6_cap = _spherical_skull_dome(f"tng_{sex}_sig_cap", P("tng_canvas_dark", 0.06, fabric="cloth.canvas.oiled"), f_low=0.06, bulge=0.012)
    h6_band = crown_band(f"tng_{sex}_sig_band", highvis_bead_p, f0=0.54, f1=0.72, ease=0.023, flare=0.006, rows=5, n=38)
    h6_band.role = "headgear"
    green_lens_p = _tag_pbr(P("tng_lamp_green", 0.01, fabric="glass.moonglass.leaded"), clearcoat=(0.90, 0.07))
    amber_lens_p = _tag_pbr(P("tng_lamp_amber", 0.01, fabric="glass.moonglass.leaded"), clearcoat=(0.90, 0.07))
    h6_gog = _tng_goggles(
        f"tng_{sex}_sig", down=False,
        strap_paint=P("tng_leather_dark", 0.04, fabric="leather.cuir_bouilli"),
        cup_paint=brass_p, rim_paint=brass_p, lens_paint=green_lens_p, right_lens_paint=amber_lens_p, over=0.024,
    )
    items.append(_tng_compile(f"tng_{sex}_signal_hood", "Signalman High-Vis Bead Cap & Green-Amber Filter Goggles", "head",
                              [h6_cap, h6_band, h6_gog], covers_hair=True, covers_face=False))

    t6_coat_p = _tag_pbr(
        P("tng_canvas_dark", 0.06, [
            B("bottom", 0.04, 0.11, "tng_highvis_stencil", "tng_bead_shine", "tng_steward_orange", 0.06),
            B("bottom", 0.0, 0.03, "solid", "tng_mat_felt"),
        ], [
            PN(0.38, 0.42, "beads", "tng_bead_shine", "tng_shine_shadow", 0.016, down=0.42),
            PN(0.58, 0.62, "beads", "tng_bead_shine", "tng_shine_shadow", 0.016, down=0.42),
        ], fabric="cloth.canvas.oiled"),
        pattern="tungang/highvis-bead-stencil", pat_albedo_mix=0.35, clearcoat=(0.86, 0.09),
    )
    t6_trunk = torso_tube(f"tng_{sex}_sig_coat_t", TOP - 0.004, KNEE - 0.12, 0.018, t6_coat_p,
                          n=48, rows=20, hang_from=WAIST - 0.02, hang_side=CROTCH + 0.05, flare=0.08,
                          group_below=CROTCH + 0.02, hull_from=WAIST)
    t6_slvs = _tng_sleeves(f"tng_{sex}_sig", P("tng_canvas_dark", 0.06, [B("bottom", 0.0, 0.045, "tng_highvis_stencil", "tng_bead_shine", "tng_steward_orange", 0.04)], fabric="cloth.canvas.oiled"))
    _pre_expand_trunk_for_sleeves(t6_trunk, t6_slvs)
    t6_col = stand_collar(f"tng_{sex}_sig_col", P("tng_canvas_dark", 0.05, [B("top", 0.0, 0.008, "solid", "tng_bead_shine")], fabric="cloth.canvas.oiled"), high=0.042)
    t6_sash = _proud_crossed_sash(f"tng_{sex}_sig_sash", highvis_bead_p, [t6_trunk], width=0.050)
    t6_belt = _proud_belt(f"tng_{sex}_sig_belt", WAIST - 0.030, WAIST + 0.028, P("tng_leather_dark", 0.04, [B("top", 0.0, 0.008, "solid", "tng_gauge_brass")], fabric="leather.cuir_bouilli"), [t6_trunk, t6_sash])
    t6_bkl = _centerline_disc(f"tng_{sex}_sig_bkl", WAIST, 0.022, brass_p, [t6_belt])
    t6_aspects = [
        _centerline_disc(
            f"tng_{sex}_sig_lamp{k}", CHEST + 0.035, 0.013,
            _tag_pbr(P(col_k, 0.01, [B("bottom", 0.0, 0.005, "solid", "tng_gauge_brass")], fabric="beads.glass"),
                     emissive=hex_k, emissive_energy=1.3, clearcoat=(0.90, 0.07)),
            [t6_trunk, t6_sash], x_off=dx_k,
        )
        for k, (dx_k, col_k, hex_k) in enumerate(((-0.068, "tng_lamp_green", "#46c27a"), (-0.038, "tng_lamp_amber", "#f0a63a"), (-0.008, "tng_lamp_red", "#d8462e")))
    ]
    items.append(_tng_compile(f"tng_{sex}_signal_coat", "Signalman Retroreflective Bead-Stripe Greatcoat & Aspect Badges", "torso",
                              [t6_trunk, t6_col, t6_sash, t6_belt, t6_bkl, t6_aspects, t6_slvs]))

    items.append(_tng_compile(
        f"tng_{sex}_signal_cuffs", "Signalman Fingerless Retroreflective Bead-Cuff Gloves", "gloves",
        _tng_fingerless_gloves(
            f"tng_{sex}_sig_glv",
            highvis_bead_p,
            P("tng_leather_dark", 0.04, fabric="leather.cuir_bouilli"),
            f0=0.52,
        ),
    ))
    items.append(_tng_compile(
        f"tng_{sex}_signal_trousers", "Signalman Line-Walker Trousers with Bead-Stencil Ankles", "legs",
        _tng_trousers(f"tng_{sex}_sig_tr", _tag_pbr(
            P("tng_canvas_dark", 0.06, [B("bottom", 0.0, 0.048, "tng_highvis_stencil", "tng_bead_shine", "tng_steward_orange", 0.04)], fabric="cloth.canvas.oiled"),
            pattern="tungang/highvis-bead-stencil", pat_albedo_mix=0.22,
        )),
        legged=True,
    ))
    items.append(_tng_compile(
        f"tng_{sex}_signal_boots", "Signalman Brass-Strapped Felt & Tyre Crossover Boots", "feet",
        _tng_boots(f"tng_{sex}_sig_bt", tyre_p,
                   P("tng_mat_felt", 0.05, [B("top", 0.0, 0.028, "solid", "tng_bead_shine"), B("bottom", 0.0, 0.022, "solid", "tng_gauge_brass")], fabric="cloth.felt.boiled")),
    ))
    b6_pad, b6_m = _dorsal_pad(f"tng_{sex}_sig_bk", P("tng_leather_dark", 0.05, fabric="leather.cuir_bouilli"))
    b6_rack, b6_c = _dorsal_box(f"tng_{sex}_sig_rack", b6_m, 0.0, 0.0, 0.19, 0.27, 0.078, rail_steel_p)
    b6_lamps = [
        rosette(
            f"tng_{sex}_sig_asp{k}", b6_c + np.array([0.0, 0.044, dz_l]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.028,
            _tag_pbr(P(col_l, 0.01, [B("bottom", 0.0, 0.008, "solid", "tng_gauge_brass")], fabric="glass.moonglass.leaded"),
                     emissive=hex_l, emissive_energy=1.6, clearcoat=(0.90, 0.07)),
            n=14, thick=0.012, rigid_joint="Spine2",
        )
        for k, (dz_l, col_l, hex_l) in enumerate(((0.078, "tng_lamp_green", "#46c27a"), (0.0, "tng_lamp_amber", "#f0a63a"), (-0.078, "tng_lamp_red", "#d8462e")))
    ]
    items.append(_tng_compile(f"tng_{sex}_signal_lantern_rack", "Triple-Aspect Glowing Lamp-Code Signal Frame", "back",
                              _lock_dorsal([b6_pad, b6_rack, b6_lamps])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 7: `bookman` — Loj Bookman & Keeper of the Minutes (Bare-headed `goggles_up` + soot-black long coat + Book satchel)
    # -------------------------------------------------------------------------------------------------------
    h7_gog = _tng_goggles(
        f"tng_{sex}_book", down=False,
        strap_paint=P("tng_bookman_coat", 0.03, [B("top", 0.0, 0.005, "solid", "tng_enamel_red")], fabric="leather.polished"),
        cup_paint=brass_p, rim_paint=brass_p, lens_paint=visor_lens_p, over=0.015,
    )
    items.append(_tng_compile(f"tng_{sex}_bookman_goggles", "Tungang Bookman Brass-Rimmed Smoked Brow Goggles", "head",
                              h7_gog, covers_hair=False, covers_face=False))

    t7_coat_p = _tag_pbr(
        P("tng_bookman_coat", 0.05, [
            B("bottom", 0.0, 0.035, "tng_loj_banner_b", "tng_enamel_red", "tng_enamel_cream", 0.05),
        ], [PN(0.490, 0.510, "solid", "tng_enamel_chip", "tng_bookman_coat", 1.0)], fabric="cloth.wool.fulled"),
        pattern="tungang/loj-banner.b", pat_albedo_mix=0.18,
    )
    t7_trunk = torso_tube(f"tng_{sex}_book_coat_t", TOP - 0.004, KNEE - 0.14, 0.017, t7_coat_p,
                          n=48, rows=21, hang_from=WAIST - 0.02, hang_side=CROTCH + 0.05, flare=0.09,
                          group_below=CROTCH + 0.02, hull_from=WAIST)
    t7_slvs = _tng_sleeves(f"tng_{sex}_book", P("tng_bookman_coat", 0.05, [B("bottom", 0.0, 0.045, "solid", "tng_enamel_chip"), B("bottom", 0.045, 0.054, "solid", "tng_gauge_brass")], fabric="cloth.wool.fulled"))
    _pre_expand_trunk_for_sleeves(t7_trunk, t7_slvs)
    t7_col = stand_collar(f"tng_{sex}_book_col", P("tng_bookman_coat", 0.04, [B("top", 0.0, 0.008, "solid", "tng_gauge_brass")], fabric="cloth.wool.fulled"), high=0.048)
    t7_sash = _proud_crossed_sash(f"tng_{sex}_book_strap", P("tng_fungus_leather", 0.04, [B("top", 0.0, 0.006, "solid", "tng_leather_dark"), B("bottom", 0.0, 0.006, "solid", "tng_leather_dark")], fabric="leather.cuir_bouilli"), [t7_trunk], width=0.044)
    t7_belt = _proud_belt(f"tng_{sex}_book_belt", WAIST - 0.028, WAIST + 0.026, P("tng_leather_dark", 0.04, [B("top", 0.0, 0.008, "solid", "tng_gauge_brass")], fabric="leather.polished"), [t7_trunk, t7_sash])
    t7_btns = [_centerline_disc(f"tng_{sex}_book_btn{kb}", zp, 0.009, brass_p, [t7_trunk], thick=0.006)
               for kb, zp in enumerate(np.linspace(CHEST + 0.055, WAIST + 0.040, 4))]
    t7_badge = _centerline_disc(f"tng_{sex}_book_redbadge", TOP - 0.042, 0.015, enamel_red_p, [t7_trunk], x_off=0.048)
    t7_min = _hip_pouch(f"tng_{sex}_book_minutes", t7_belt, -74.0, 0.115, 0.140, 0.052,
                        P("tng_fungus_leather", 0.05, [B("top", 0.0, 0.028, "solid", "tng_leather_dark"), B("bottom", 0.0, 0.012, "solid", "tng_gauge_brass")], fabric="leather.cuir_bouilli"))
    items.append(_tng_compile(f"tng_{sex}_bookman_coat", "Tungang Bookman Soot-Black Long Coat & Enamel Collar Badge", "torso",
                              [t7_trunk, t7_col, t7_sash, t7_belt, t7_btns, t7_badge, t7_min, t7_slvs]))

    items.append(_tng_compile(
        f"tng_{sex}_bookman_cuffs", "Tungang Bookman Fingerless Soot-Wool & Brass Scribe Cuffs", "gloves",
        _tng_fingerless_gloves(
            f"tng_{sex}_book_glv",
            P("tng_bookman_coat", 0.04, [B("top", 0.0, 0.014, "solid", "tng_gauge_brass")], fabric="cloth.wool.fulled"),
            P("tng_leather_dark", 0.04, fabric="leather.polished"),
            f0=0.58,
        ),
    ))
    items.append(_tng_compile(
        f"tng_{sex}_bookman_trousers", "Tungang Bookman Pressed Soot-Wool Station Trousers", "legs",
        _tng_trousers(f"tng_{sex}_book_tr", P("tng_bookman_coat", 0.05, [B("bottom", 0.0, 0.035, "solid", "tng_enamel_chip")], fabric="cloth.wool.fulled")),
        legged=True,
    ))
    items.append(_tng_compile(
        f"tng_{sex}_bookman_boots", "Tungang Bookman Polished Fungus-Leather & Tyre Boots", "feet",
        _tng_boots(f"tng_{sex}_book_bt", tyre_p,
                   P("tng_enamel_chip", 0.04, [B("top", 0.0, 0.028, "solid", "tng_leather_dark"), B("bottom", 0.0, 0.020, "solid", "tng_gauge_brass")], fabric="leather.polished")),
    ))
    b7_pad, b7_m = _dorsal_pad(f"tng_{sex}_book_bk", P("tng_fungus_leather", 0.05, fabric="leather.cuir_bouilli"))
    b7_sat, b7_c = _dorsal_box(
        f"tng_{sex}_book_satchel_box", b7_m, 0.0, 0.0, 0.26, 0.24, 0.088,
        P("tng_fungus_leather", 0.05, [B("top", 0.0, 0.035, "solid", "tng_leather_dark"), B("bottom", 0.0, 0.018, "solid", "tng_gauge_brass")], fabric="leather.cuir_bouilli"),
    )
    b7_sign, _ = _dorsal_box(
        f"tng_{sex}_book_enamelsign", np.array([b7_c[0], b7_c[1] + 0.040, b7_c[2]]), 0.0, 0.0, 0.18, 0.14, 0.016,
        _tag_pbr(P("tng_enamel_cream", 0.01, [B("top", 0.0, 0.014, "solid", "tng_enamel_red"), B("bottom", 0.0, 0.014, "solid", "tng_enamel_chip")],
                   [PN(0.08, 0.92, "tng_enamel_signs", "tng_enamel_chip", "tng_enamel_cream", 0.18)], fabric="beads.glass"),
                 pattern="tungang/enamel-signs", pat_albedo_mix=0.55, clearcoat=(0.88, 0.08)),
        sink=0.003,
    )
    items.append(_tng_compile(f"tng_{sex}_bookman_satchel", "The Book's Fungus-Leather Satchel & Enamel Station Sign", "back",
                              _lock_dorsal([b7_pad, b7_sat, b7_sign])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 8: `steward` — Elected Loj Steward (`goggles_up` + faded orange tabard, `CLEARCOAT` bead shine, berth # & 3 badges)
    # -------------------------------------------------------------------------------------------------------
    h8_gog = _tng_goggles(
        f"tng_{sex}_steward", down=False,
        strap_paint=highvis_bead_p,
        cup_paint=P("tng_steward_orange", 0.04, [B("top", 0.0, 0.008, "solid", "tng_gauge_brass")], fabric="leather.cuir_bouilli"),
        rim_paint=brass_p, lens_paint=visor_lens_p, over=0.015,
    )
    items.append(_tng_compile(f"tng_{sex}_steward_goggles", "Loj Steward Shine-Strap Smoked Brow Goggles", "head",
                              h8_gog, covers_hair=False, covers_face=False))

    hem_st = CROTCH - (0.08 if sex == "m" else 0.10)
    stripe_h = (TOP - hem_st) - 0.095
    t8_tab_p = _tag_pbr(
        P("tng_steward_orange", 0.06, [
            B("bottom", 0.0, 0.030, "solid", "tng_orange_worn"),
            B("bottom", 0.055, 0.125, "tng_highvis_stencil", "tng_bead_shine", "tng_orange_worn", 0.08),
            B("top", 0.0, 0.015, "solid", "tng_orange_worn"),
        ], [
            PN(0.380, 0.418, "beads", "tng_bead_shine", "tng_shine_shadow", 0.014, down=stripe_h),
            PN(0.582, 0.620, "beads", "tng_bead_shine", "tng_shine_shadow", 0.014, down=stripe_h),
            PN(0.110, 0.148, "beads", "tng_bead_shine", "tng_shine_shadow", 0.014, down=stripe_h),
            PN(0.852, 0.890, "beads", "tng_bead_shine", "tng_shine_shadow", 0.014, down=stripe_h),
            PN(0.900, 1.000, "stencil<:" + d1_berth, "tng_berth_rose", "tng_enamel_chip", 0.30, down=0.30),
            PN(0.000, 0.100, "stencil<:" + d0_berth, "tng_berth_rose", "tng_enamel_chip", 0.30, down=0.30),
            PN(0.900, 1.000, "solid", "tng_steward_orange", "tng_steward_orange", 1.0, down=0.125),
            PN(0.000, 0.100, "solid", "tng_steward_orange", "tng_steward_orange", 1.0, down=0.125),
        ], fabric="beads.glass"),
        pattern="tungang/highvis-bead-stencil", pat_albedo_mix=0.28, clearcoat=(0.90, 0.07), roughness=0.26,
    )
    t8_trunk = torso_tube(f"tng_{sex}_steward_tab_t", TOP - 0.004, hem_st, 0.020, t8_tab_p,
                          n=48, rows=19, hang_from=WAIST - 0.02, hang_side=CROTCH + 0.05, flare=0.06,
                          group_below=CROTCH + 0.02, hull_from=WAIST)
    t8_slvs = _tng_sleeves(f"tng_{sex}_steward", P("tng_canvas_dark", 0.07, [B("bottom", 0.0, 0.040, "solid", "tng_mat_felt")], fabric="cloth.canvas.oiled"))
    _pre_expand_trunk_for_sleeves(t8_trunk, t8_slvs)
    t8_col = stand_collar(f"tng_{sex}_steward_col", P("tng_canvas_dark", 0.06, [B("top", 0.0, 0.008, "solid", "tng_bead_shine")], fabric="cloth.canvas.oiled"), high=0.044)
    # 3D high-gloss retroreflective `beads.glass` (`CLEARCOAT=0.90`) shoulder/waist shine harness + 3 enamel crew badges
    t8_shine_belt = _proud_belt(f"tng_{sex}_steward_belt", WAIST - 0.032, WAIST + 0.028, highvis_bead_p, [t8_trunk])
    t8_bkl = _centerline_disc(f"tng_{sex}_steward_bkl", WAIST, 0.023, brass_p, [t8_shine_belt])
    t8_gauge = _brass_pressure_gauge(f"tng_{sex}_steward_gauge", t8_shine_belt, ang_deg=-34.0)
    t8_badges = [
        _centerline_disc(f"tng_{sex}_steward_bdg{k}", CHEST + dz, 0.015, enamel_red_p if k != 1 else enamel_blue_p, [t8_trunk], x_off=dx)
        for k, (dx, dz) in enumerate(((0.056, 0.040), (0.088, 0.040), (0.072, 0.008)))
    ]
    items.append(_tng_compile(f"tng_{sex}_steward_tabard", "Loj Steward Faded-Orange Tabard, Glass-Bead Shine & Berth Number", "torso",
                              [t8_trunk, t8_col, t8_shine_belt, t8_bkl, t8_gauge, t8_badges, t8_slvs]))

    items.append(_tng_compile(
        f"tng_{sex}_steward_cuffs", "Loj Steward Fingerless Orange & Glass-Bead Tally Cuffs", "gloves",
        _tng_fingerless_gloves(
            f"tng_{sex}_steward_glv",
            P("tng_steward_orange", 0.04, [B("top", 0.0, 0.018, "beads", "tng_bead_shine", "tng_shine_shadow", 0.016)], fabric="beads.glass"),
            P("tng_fungus_leather", 0.04, fabric="leather.cuir_bouilli"),
            f0=0.56, add_rings=True, ring_paint=brass_p,
        ),
    ))
    items.append(_tng_compile(
        f"tng_{sex}_steward_trousers", "Loj Steward Dark Canvas Trousers with Bead-Shine Piping", "legs",
        _tng_trousers(f"tng_{sex}_steward_tr", P("tng_canvas_dark", 0.06, [B("bottom", 0.0, 0.042, "tng_highvis_stencil", "tng_bead_shine", "tng_steward_orange", 0.04)], fabric="cloth.canvas.oiled")),
        legged=True,
    ))
    items.append(_tng_compile(
        f"tng_{sex}_steward_boots", "Loj Steward Brass-Buckled Felt & Ancient Tyre Boots", "feet",
        _tng_boots(f"tng_{sex}_steward_bt", tyre_p,
                   P("tng_mat_felt", 0.05, [B("top", 0.0, 0.030, "solid", "tng_steward_orange"), B("bottom", 0.0, 0.024, "solid", "tng_gauge_brass")], fabric="cloth.felt.boiled")),
    ))
    b8_pad, b8_m = _dorsal_pad(f"tng_{sex}_steward_bk", P("tng_leather_dark", 0.05, fabric="leather.cuir_bouilli"))
    b8_ban, b8_c = _dorsal_box(
        f"tng_{sex}_steward_banner", b8_m, 0.0, 0.0, 0.22, 0.26, 0.082,
        _tag_pbr(P("tng_blanket_red", 0.04, [B("top", 0.0, 0.024, "solid", "tng_gauge_brass"), B("bottom", 0.0, 0.024, "solid", "tng_gauge_brass")],
                   [PN(0.06, 0.94, "tng_loj_banner", "tng_enamel_cream", "tng_blanket_red", 0.18)], fabric="cloth.wool.fulled"),
                 pattern="tungang/loj-banner", pat_albedo_mix=0.52),
    )
    b8_plaque, _ = _dorsal_box(
        f"tng_{sex}_steward_berthsign", np.array([b8_c[0], b8_c[1] + 0.040, b8_c[2]]), 0.0, 0.0, 0.15, 0.13, 0.016,
        enamel_red_p, sink=0.003,
    )
    items.append(_tng_compile(f"tng_{sex}_steward_banner_pack", "Elected Steward's Loj Banner Case & Enamel Berth Plaque", "back",
                              _lock_dorsal([b8_pad, b8_ban, b8_plaque])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 9: `lodge_master_dispatcher` — Big-Meeting Timetable Dispatcher & Tpresden Delegate
    # -------------------------------------------------------------------------------------------------------
    h9_cap_p = _tag_pbr(
        P("tng_bookman_coat", 0.04, [
            B("bottom", 0.0, 0.022, "solid", "tng_blanket_red"),
            B("top", 0.0, 0.016, "solid", "tng_steward_orange"),
        ], fabric="cloth.wool.fulled"),
        pattern="tungang/loj-banner.c", pat_albedo_mix=0.26,
    )
    h9_dome = _spherical_skull_dome(f"tng_{sex}_disp_dome", h9_cap_p, f_low=0.08, bulge=0.018)
    h9_peak = brim(f"tng_{sex}_disp_visor", 0.58, 0.044, P("tng_enamel_chip", 0.02, [B("bottom", 0.0, 0.010, "solid", "tng_gauge_brass")], fabric="leather.polished"),
                   droop=0.014, rows=4, n=38)
    h9_peak.role = "headgear"
    h9_gog = _tng_goggles(
        f"tng_{sex}_disp", down=False,
        strap_paint=P("tng_blanket_red", 0.03, fabric="leather.polished"),
        cup_paint=brass_p, rim_paint=brass_p, lens_paint=visor_lens_p, over=0.025,
    )
    h9_cockade = rosette(f"tng_{sex}_disp_badge", p_sl, -bk_h, up_h, 0.020, enamel_red_p, n=12, thick=0.008, rigid_joint="Head")
    h9_cockade.role = "headgear"
    items.append(_tng_compile(f"tng_{sex}_dispatcher_cap", "Tpresden Dispatcher Peaked Station Cap & Brow Goggles", "head",
                              [h9_dome, h9_peak, h9_gog, h9_cockade], covers_hair=True, covers_face=False))

    t9_coat_p = _tag_pbr(
        P("tng_bookman_coat", 0.04, [
            B("bottom", 0.0, 0.048, "tng_loj_banner_c", "tng_enamel_cream", "tng_blanket_red", 0.06),
        ], [
            PN(0.42, 0.58, "tng_loj_banner_c", "tng_steward_orange", "tng_bookman_coat", 0.16, down=0.42),
        ], fabric="cloth.wool.fulled"),
        pattern="tungang/loj-banner.c", pat_albedo_mix=0.32,
    )
    t9_trunk = torso_tube(f"tng_{sex}_disp_coat_t", TOP - 0.004, KNEE - 0.12, 0.018, t9_coat_p,
                          n=48, rows=21, hang_from=WAIST - 0.01, hang_side=CROTCH + 0.05, flare=0.11,
                          group_below=CROTCH + 0.02, hull_from=WAIST)
    t9_slvs = _tng_sleeves(f"tng_{sex}_disp", P("tng_bookman_coat", 0.04, [B("bottom", 0.0, 0.045, "tng_highvis_stencil", "tng_bead_shine", "tng_blanket_red", 0.04)], fabric="cloth.wool.fulled"))
    _pre_expand_trunk_for_sleeves(t9_trunk, t9_slvs)
    t9_epaulet = _proud_shawl(f"tng_{sex}_disp_mantle", 0.114,
                              _tag_pbr(P("tng_blanket_red", 0.04, [B("bottom", 0.0, 0.014, "solid", "tng_bead_shine")], fabric="cloth.wool.fulled"),
                                       pattern="tungang/loj-banner", pat_albedo_mix=0.35),
                              [t9_trunk])
    t9_sash = _proud_crossed_sash(f"tng_{sex}_disp_sash", highvis_bead_p, [t9_trunk], width=0.054)
    t9_belt = _proud_belt(f"tng_{sex}_disp_belt", WAIST - 0.032, WAIST + 0.030, P("tng_enamel_chip", 0.03, [B("top", 0.0, 0.008, "solid", "tng_gauge_brass")], fabric="leather.polished"), [t9_trunk, t9_sash])
    t9_bkl = _centerline_disc(f"tng_{sex}_disp_bkl", WAIST, 0.025, enamel_red_p, [t9_belt])
    t9_gauge = _brass_pressure_gauge(f"tng_{sex}_disp_clock", t9_belt, ang_deg=34.0)
    items.append(_tng_compile(f"tng_{sex}_dispatcher_greatcoat", "Tpresden Dispatcher Union Greatcoat, Bead Sash & Station Clock", "torso",
                              [t9_trunk, t9_epaulet, t9_sash, t9_belt, t9_bkl, t9_gauge, t9_slvs]))

    items.append(_tng_compile(
        f"tng_{sex}_dispatcher_cuffs", "Tpresden Dispatcher Fingerless Crimson-Piped Leather Cuffs", "gloves",
        _tng_fingerless_gloves(
            f"tng_{sex}_disp_glv",
            P("tng_bookman_coat", 0.04, [B("top", 0.0, 0.016, "solid", "tng_blanket_red")], fabric="leather.polished"),
            P("tng_leather_dark", 0.04, fabric="leather.polished"),
            f0=0.52, add_rings=True, ring_paint=brass_p,
        ),
    ))
    items.append(_tng_compile(
        f"tng_{sex}_dispatcher_trousers", "Tpresden Dispatcher Soot-Wool Trousers with Union Stripe", "legs",
        _tng_trousers(f"tng_{sex}_disp_tr", P("tng_bookman_coat", 0.04, [B("bottom", 0.0, 0.042, "solid", "tng_blanket_red")], fabric="cloth.wool.fulled")),
        legged=True,
    ))
    items.append(_tng_compile(
        f"tng_{sex}_dispatcher_boots", "Tpresden Dispatcher Polished Carriage-Deck & Tread-Plate Boots", "feet",
        _tng_boots(f"tng_{sex}_disp_bt", tread_plate_p,
                   P("tng_enamel_chip", 0.03, [B("top", 0.0, 0.032, "solid", "tng_blanket_red"), B("bottom", 0.0, 0.022, "solid", "tng_gauge_brass")], fabric="leather.polished"),
                   top=0.48),
    ))
    b9_pad, b9_m = _dorsal_pad(f"tng_{sex}_disp_bk", P("tng_enamel_chip", 0.04, fabric="leather.polished"))
    b9_board, b9_c = _dorsal_box(
        f"tng_{sex}_disp_board_box", b9_m, 0.0, 0.0, 0.24, 0.27, 0.080,
        _tag_pbr(P("tng_enamel_blue", 0.01, [B("top", 0.0, 0.020, "solid", "tng_gauge_brass"), B("bottom", 0.0, 0.020, "solid", "tng_gauge_brass")],
                   [PN(0.06, 0.94, "tng_enamel_signs", "tng_enamel_cream", "tng_enamel_blue", 0.20)], fabric="beads.glass"),
                 pattern="tungang/enamel-signs", pat_albedo_mix=0.55, clearcoat=(0.88, 0.08)),
    )
    b9_lL = rosette(f"tng_{sex}_disp_lL", b9_c + np.array([-0.082, 0.036, 0.135]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.022,
                    _tag_pbr(P("tng_lamp_green", 0.01, fabric="glass.moonglass.leaded"), emissive="#46c27a", emissive_energy=1.6, clearcoat=(0.90, 0.07)),
                    n=12, thick=0.010, rigid_joint="Spine2")
    b9_lR = rosette(f"tng_{sex}_disp_lR", b9_c + np.array([0.082, 0.036, 0.135]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.022,
                    _tag_pbr(P("tng_lamp_green", 0.01, fabric="glass.moonglass.leaded"), emissive="#46c27a", emissive_energy=1.6, clearcoat=(0.90, 0.07)),
                    n=12, thick=0.010, rigid_joint="Spine2")
    items.append(_tng_compile(f"tng_{sex}_dispatcher_board", "Big-Meeting Enamel Station-Count Board & Line-Clear Lamps", "back",
                              _lock_dorsal([b9_pad, b9_board, b9_lL, b9_lR])))

    # -------------------------------------------------------------------------------------------------------
    # TIER 10: `wildcat_boast_hero` — 100%-Bespoke Tungang Strike-Line Union Champion (Welded Rail-Plate & Drill-Hub Armor!)
    # -------------------------------------------------------------------------------------------------------
    champ_plate_p = _tag_pbr(
        P("tng_rail_steel", 0.03, [
            B("bottom", 0.0, 0.024, "tng_loj_banner", "tng_blanket_red", "tng_enamel_cream", 0.05),
        ], fabric="armor.salvage.tread_plate"),
        pattern="tungang/enamel-signs", pat_albedo_mix=0.22,
    )
    h10_bowl = _spherical_skull_dome(f"tng_{sex}_champ_bowl", champ_plate_p, f_low=-0.08, crown_lift=0.0195, bulge=0.008)
    h10_guard = _outside_in_face_guard(f"tng_{sex}_champ_faceplate", rail_steel_p, f_top=0.36, f_bot=-0.09, clearance=0.0200, solid_plate=True)
    h10_gog = _tng_goggles(
        f"tng_{sex}_champ", down=True,
        strap_paint=tread_plate_p, cup_paint=rail_steel_p, rim_paint=brass_p, lens_paint=visor_lens_p,
    )
    h10_badge = rosette(f"tng_{sex}_champ_crest", p_sl, -bk_h, up_h, 0.024, enamel_red_p, n=14, thick=0.009, rigid_joint="Head")
    h10_badge.role = "headgear"
    items.append(_tng_compile(f"tng_{sex}_champion_helm", "Strike-Champion Welded Rail-Plate Helm & Smoked Visor Goggles", "head",
                              [h10_bowl, h10_guard, h10_gog, h10_badge], covers_hair=True, covers_face=True))

    t10_cuir_p = _tag_pbr(
        P("tng_rail_steel", 0.03, [
            B("bottom", 0.0, 0.038, "tng_highvis_stencil", "tng_bead_shine", "tng_steward_orange", 0.06),
            B("top", 0.0, 0.020, "solid", "tng_gauge_brass"),
        ], [
            PN(0.36, 0.64, "tng_loj_banner", "tng_blanket_red", "tng_rail_dark", 0.18, down=0.38),
        ], fabric="armor.salvage.tread_plate"),
        pattern="tungang/loj-banner", pat_albedo_mix=0.26,
    )
    # Single-wall cuirass trunk (`TOP - 0.004 .. WAIST - 0.052`) bridging sternum cleanly
    t10_trunk = torso_tube(f"tng_{sex}_champ_cuir_t", TOP - 0.004, WAIST - 0.052, 0.021, t10_cuir_p, n=48, rows=15, hull_from=CHEST + 0.03)
    t10_slvs = _tng_sleeves(f"tng_{sex}_champ", P("tng_mat_felt", 0.06, [B("bottom", 0.0, 0.040, "solid", "tng_blanket_red")], fabric="cloth.quilted"))
    _pre_expand_trunk_for_sleeves(t10_trunk, t10_slvs)
    t10_gorget = _proud_shawl(f"tng_{sex}_champ_gorget", 0.118, rail_steel_p, [t10_trunk])
    t10_sash = _proud_crossed_sash(f"tng_{sex}_champ_chain", highvis_bead_p, [t10_trunk], width=0.052)
    t10_belt = _proud_belt(f"tng_{sex}_champ_belt", WAIST - 0.034, WAIST + 0.030, tread_plate_p, [t10_trunk, t10_sash])
    t10_hub = _centerline_disc(f"tng_{sex}_champ_drillhub", CHEST + 0.032, 0.030, brass_p, [t10_trunk, t10_sash], thick=0.011)
    t10_bkl = _centerline_disc(f"tng_{sex}_champ_bkl", WAIST, 0.026, enamel_red_p, [t10_belt])
    t10_gauge = _brass_pressure_gauge(f"tng_{sex}_champ_gauge", t10_belt, ang_deg=36.0)
    items.append(_tng_compile(f"tng_{sex}_champion_cuirass", "Strike-Champion Welded Rail-Plate & Drill-Hub Cuirass", "torso",
                              [t10_trunk, t10_gorget, t10_sash, t10_belt, t10_hub, t10_bkl, t10_gauge, t10_slvs]))

    items.append(_tng_compile(
        f"tng_{sex}_champion_vambraces", "Strike-Champion Fingerless Welded Rail-Steel Vambraces", "gloves",
        _tng_fingerless_gloves(
            f"tng_{sex}_champ_glv",
            rail_steel_p,
            P("tng_leather_dark", 0.05, fabric="leather.cuir_bouilli"),
            f0=0.44, add_rings=True, ring_paint=brass_p, dorsal_plate_paint=tread_plate_p,
        ),
    ))
    items.append(_tng_compile(
        f"tng_{sex}_champion_cuisses", "Strike-Champion Quilted Breeches & Salvage-Plate Thigh Tassets", "legs",
        _tng_trousers(
            f"tng_{sex}_champ_tr",
            P("tng_canvas_dark", 0.06, [B("bottom", 0.0, 0.042, "solid", "tng_blanket_red")], fabric="cloth.quilted"),
            tasset_paint=champ_plate_p,
        ),
        legged=True,
    ))
    items.append(_tng_compile(
        f"tng_{sex}_champion_greaves", "Strike-Champion Welded Rail-Greave & Tyre-Tread Sabaton Boots", "feet",
        _tng_boots(f"tng_{sex}_champ_bt", tread_plate_p,
                   P("tng_rail_steel", 0.03, [B("top", 0.0, 0.032, "solid", "tng_blanket_red"), B("bottom", 0.0, 0.026, "solid", "tng_gauge_brass")], fabric="metal.steel.hammered"),
                   top=0.50),
    ))
    b10_pad, b10_m = _dorsal_pad(f"tng_{sex}_champ_bk", tread_plate_p)
    b10_ban, b10_c = _dorsal_box(
        f"tng_{sex}_champ_standard", b10_m, 0.02, 0.0, 0.24, 0.29, 0.076,
        _tag_pbr(
            P("tng_blanket_red", 0.03, [B("top", 0.0, 0.024, "solid", "tng_gauge_brass"), B("bottom", 0.0, 0.024, "solid", "tng_bead_shine")],
              [PN(0.05, 0.95, "tng_loj_banner", "tng_enamel_cream", "tng_blanket_red", 0.22)], fabric="cloth.wool.fulled"),
            pattern="tungang/loj-banner", pat_albedo_mix=0.58,
        ),
    )
    b10_mastL = tube(f"tng_{sex}_champ_pipeL", [b10_c + np.array([-0.11, 0.012, 0.16]), b10_c + np.array([-0.11, 0.012, -0.14])], 0.015, rail_steel_p, n=10, rigid_joint="Spine2")
    b10_mastR = tube(f"tng_{sex}_champ_pipeR", [b10_c + np.array([0.11, 0.012, 0.16]), b10_c + np.array([0.11, 0.012, -0.14])], 0.015, rail_steel_p, n=10, rigid_joint="Spine2")
    b10_beacon = rosette(
        f"tng_{sex}_champ_beacon", b10_c + np.array([0.0, 0.044, 0.115]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.030,
        _tag_pbr(P("tng_lamp_amber", 0.01, [B("bottom", 0.0, 0.008, "solid", "tng_gauge_brass")], fabric="glass.moonglass.leaded"),
                 emissive="#f0a63a", emissive_energy=1.7, clearcoat=(0.90, 0.07)),
        n=14, thick=0.012, rigid_joint="Spine2",
    )
    items.append(_tng_compile(f"tng_{sex}_champion_picket_standard", "Guideway-Pipe All-Out Strike Banner & Amber Beacon", "back",
                              _lock_dorsal([b10_pad, b10_ban, b10_mastL, b10_mastR, b10_beacon])))

    return items


# ===========================================================================================================
# 4. `peoples.json` OVERLAY ENTRY (`sum == 1.000000`, `scale = 0.94`, `beard = 0`, 10 symmetric M+F tiers)
# ===========================================================================================================
TUNGANG_TIERS: List[List[Any]] = [
    ["crew",                    0.260000],
    ["fixer",                   0.160000],
    ["third_rail_lineman",      0.110000],
    ["crew_surface",            0.100000],
    ["bore_shield_sapper",      0.090000],
    ["lamp_code_signalman",     0.080000],
    ["bookman",                 0.080000],
    ["steward",                 0.060000],
    ["lodge_master_dispatcher", 0.040000],
    ["wildcat_boast_hero",      0.020000],
]

TUNGANG_TIER_LABELS: Dict[str, str] = {
    "crew":                    "Rift-Line Gallery Crew (Felt Hood, Brow Goggles & Blanket Roll)",
    "crew_surface":            "Night-Turn Surface & Shaft-Head Crew (Tarred Hood & Glare Goggles Down)",
    "fixer":                   "Line Fixer & Bogie Machinist (Coveralls, Fungus-Leather Apron & Gauge)",
    "third_rail_lineman":      "Hot-Door Power-Hall & Third-Rail Dielectric Lineman",
    "bore_shield_sapper":      "Collapsed-Bore & Precast-Ring Salvage-Plate Sapper",
    "lamp_code_signalman":     "Crossover & Airlock Triple-Aspect Lamp-Code Signalman",
    "bookman":                 "Loj Bookman & Keeper of the Minutes (Soot-Black Coat & Book Satchel)",
    "steward":                 "Elected Loj Steward (Faded-Orange Tabard, Glass-Bead Shine & Berth Number)",
    "lodge_master_dispatcher": "Big-Meeting Timetable Dispatcher & Tpresden Delegate",
    "wildcat_boast_hero":      "Strike-Line Union Picket Champion (Welded Rail-Plate & Drill-Hub Armor)",
}


def _build_people_entry() -> Dict[str, Any]:
    def _outfits_for(s: str) -> Dict[str, Any]:
        return {
            "crew": {
                "head":   f"tng_{s}_crew_hood_up",
                "torso":  f"tng_{s}_crew_jacket",
                "gloves": f"tng_{s}_crew_fingerless",
                "legs":   f"tng_{s}_crew_trousers",
                "feet":   f"tng_{s}_crew_boots",
                "back":   f"tng_{s}_crew_blanket_roll",
                "hold":   {"R": "msh_tungang_mining_pick", "L": "msh_tungang_drill_hub_shield"},
            },
            "crew_surface": {
                "head":   f"tng_{s}_surface_hood_down",
                "torso":  f"tng_{s}_surface_parka",
                "gloves": f"tng_{s}_surface_gloves",
                "legs":   f"tng_{s}_surface_trousers",
                "feet":   f"tng_{s}_surface_boots",
                "back":   f"tng_{s}_surface_winch_pack",
                "hold":   {"R": "msh_tungang_pneumatic_bolt_driver"},
            },
            "fixer": {
                "head":   f"tng_{s}_fixer_goggles",
                "torso":  f"tng_{s}_fixer_coveralls",
                "gloves": f"tng_{s}_fixer_wraps",
                "legs":   f"tng_{s}_fixer_legs",
                "feet":   f"tng_{s}_fixer_boots",
                "back":   f"tng_{s}_fixer_grease_rig",
                "hold":   {"R": "msh_tungang_third_rail_wrench_pike", "L": "msh_tungang_mesh_shield"},
            },
            "third_rail_lineman": {
                "head":   f"tng_{s}_lineman_cap",
                "torso":  f"tng_{s}_lineman_jerkin",
                "gloves": f"tng_{s}_lineman_gauntlets",
                "legs":   f"tng_{s}_lineman_breeches",
                "feet":   f"tng_{s}_lineman_boots",
                "back":   f"tng_{s}_lineman_cell_pack",
                "hold":   {"R": "msh_tungang_pry_bar", "L": "msh_tungang_timber_rail_shield"},
            },
            "bore_shield_sapper": {
                "head":   f"tng_{s}_sapper_helm",
                "torso":  f"tng_{s}_sapper_brigandine",
                "gloves": f"tng_{s}_sapper_bracers",
                "legs":   f"tng_{s}_sapper_trousers",
                "feet":   f"tng_{s}_sapper_boots",
                "back":   f"tng_{s}_sapper_jack_pack",
                "hold":   {"R": "msh_tungang_splitting_wedge", "L": "msh_tungang_drill_hub_shield"},
            },
            "lamp_code_signalman": {
                "head":   f"tng_{s}_signal_hood",
                "torso":  f"tng_{s}_signal_coat",
                "gloves": f"tng_{s}_signal_cuffs",
                "legs":   f"tng_{s}_signal_trousers",
                "feet":   f"tng_{s}_signal_boots",
                "back":   f"tng_{s}_signal_lantern_rack",
                "hold":   {"R": "msh_tungang_lamp_staff", "L": "tungang_bait_tin_open"},
            },
            "bookman": {
                "head":   f"tng_{s}_bookman_goggles",
                "torso":  f"tng_{s}_bookman_coat",
                "gloves": f"tng_{s}_bookman_cuffs",
                "legs":   f"tng_{s}_bookman_trousers",
                "feet":   f"tng_{s}_bookman_boots",
                "back":   f"tng_{s}_bookman_satchel",
                "hold":   {"R": "msh_tungang_lamp_staff", "L": "msh_tungang_mesh_shield"},
            },
            "steward": {
                "head":   f"tng_{s}_steward_goggles",
                "torso":  f"tng_{s}_steward_tabard",
                "gloves": f"tng_{s}_steward_cuffs",
                "legs":   f"tng_{s}_steward_trousers",
                "feet":   f"tng_{s}_steward_boots",
                "back":   f"tng_{s}_steward_banner_pack",
                "hold":   {"R": "msh_tungang_third_rail_wrench_pike", "L": "tungang_bait_tin_open"},
            },
            "lodge_master_dispatcher": {
                "head":   f"tng_{s}_dispatcher_cap",
                "torso":  f"tng_{s}_dispatcher_greatcoat",
                "gloves": f"tng_{s}_dispatcher_cuffs",
                "legs":   f"tng_{s}_dispatcher_trousers",
                "feet":   f"tng_{s}_dispatcher_boots",
                "back":   f"tng_{s}_dispatcher_board",
                "hold":   {"R": "msh_tungang_lamp_staff", "L": "msh_tungang_mine_door_shield"},
            },
            "wildcat_boast_hero": {
                "type":   "important_npc",
                "head":   f"tng_{s}_champion_helm",
                "torso":  f"tng_{s}_champion_cuirass",
                "gloves": f"tng_{s}_champion_vambraces",
                "legs":   f"tng_{s}_champion_cuisses",
                "feet":   f"tng_{s}_champion_greaves",
                "back":   f"tng_{s}_champion_picket_standard",
                "hold":   {"R": "msh_tungang_mining_hammer", "L": "msh_tungang_mine_door_shield"},
            },
        }

    return {
        "id": "tungang",
        "aliases": ["tungangs", "rift_line_union", "loj"],
        "name": "Tungangs · Rift Line Union Lodges",
        "godot_native": True,
        "note": (
            "Rift-line Ancient railway union lodges (LORE.md §6.1, §6.20; TUNGANG-OUTFITS.md): 0.94-scale "
            "compact nocturnal tunnel folk — NOT dwarves (zero beards, zero braids, zero fantasy battle-axes) — "
            "with pale colourless skin, cropped brow-clearing hair, large nocturnal eyes, high-gloss CLEARCOAT "
            "retroreflective glass-bead safety stripes & smoked 3D visor goggles, glowing Lamp-Code signal housings, "
            "Ancient tyre-tread boot soles, and welded rail-plate union champion armor (10 symmetric M+F 1K PBR tiers)."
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
            "muscle": [0.05, 0.42],
            "weight": [-0.20, 0.18],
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
        "tiers": TUNGANG_TIERS,
        "tier_labels": TUNGANG_TIER_LABELS,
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
    with tungang_motif_scope():
        print("[tungang_native] Compiling 60 mpfb_male Rift-Line Tungang garments (10 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_tungang_for_sex("m")

        print("[tungang_native] Compiling 60 mpfb_female Rift-Line Tungang garments (10 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_tungang_for_sex("f")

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
                assert gid.startswith("tng_"), f"Non-bespoke borrowed item {gid} in {sex_key}.{tid}.{sl}!"
                assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
            for hk in ("R", "L"):
                if hk in outf.get("hold", {}):
                    assert outf["hold"][hk] in p_ids, f"Missing prop {outf['hold'][hk]} in {sex_key}.{tid}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="tungang",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem="tungang",
    )


if __name__ == "__main__":
    main()
