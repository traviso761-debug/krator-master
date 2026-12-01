"""Godot-Native Dalabites (*Mound-Builders of Dalab*) Wardrobe Kit (`dalabites_native.py`).

Builds the complete 100% Godot-native v2 `dalabites` cultural kit directly into `godot/data/characters/`:
  - 12 symmetric M+F tiers x 6 slots = 144 rigged 1K PBR + `UV2` beveled garments
    (`72` `mpfb_male` + `72` `mpfb_female` `dlb_{m,f}_*.{glb,gshapes.bin}`)
  - Isolated culture manifest (`godot/tools/godot_native_garments/out/dalabites_manifest.json`)
  - Wires all 17 `dalab_*` & `msh_dalab_*` weapons, shields, sacred implements & edibles from `props.json`

Canonical Ecology, Castes & Photosynthetic Skin Law (`LORE.md` §6.1):
  - Chloroplast-spliced green-skinned descendants (`["#9cae78", "#7f9a5c", "#647f46", "#4c6436"]`) of the
    Ancient Genetic Laboratory of Dalab, combining Cahokian copper-repoussé monumentality, Tiwanaku Solar-Eye
    megaliths, and Moebius clean-line bio-engineering ("The red marks what is holy. Priests wear white with
    gold head-dresses.").
  - CRITICAL PHOTOSYNTHETIC SKIN LAW: 9 of 12 tiers (`peasant`, `rammed_mound_mason`, `lizard_herd_drover`,
    `wind_bruk_reed_boatman`, `trade`, `boulder_sling_levy`, `tiwanaku_spear_warden`, `rhomphaia_mound_guard`,
    and `noble` Megalithic Span-Arena Lord) use `open_torso=True` sun-basking Cahokian/Tiwanaku pectorals,
    solar-eye yoke collars, crossed sashes, and waist-kilts exposing shoulders, back, and midriff to sunlight
    (zero `Human.nipple` hide on `open_torso=True`).
  - Sealed `armor.biogel.vat` + `metal.bronze` / copper-repoussé corselets and white liturgical robes are
    reserved for night `skinchanger_sica_agent` infiltrators, `solar_eye_high_priest` mound hierophants, and
    Hall of Reformation `arch_biologist`s.

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/dalabites_native.py
"""
from __future__ import annotations

from contextlib import contextmanager
import gc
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
from garments.core import (
    Part, J, L, R, set_body, spine_at, first_hit, head_frame, frame,
    ring_points, smooth_push, hull_rows,
)
from garments.paint import P, B, PN
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape, pauldron
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots, sandal
from garments.types.headgear import head_landmarks_exact, crown_band, crest
from garments.types.accoutrements import blob, rosette
from garments.types import plate_forge as pf


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)
FRONT_DIR = np.array([0.0, -1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. DALABITE PALETTE & ON-DISK PATTERN SHEET BINDINGS (`core/materials/patterns/dalab/*`)
# ===========================================================================================================
DLB_PALETTE_HEX: Dict[str, str] = {
    "dlb_cream":          "#EDE4D2",  # Sun-bleached solar cotton & temple linen
    "dlb_white_holy":     "#F5F3EE",  # Priestly Hall-of-Reformation pure white
    "dlb_holy_red":       "#C42824",  # "The red marks what is holy" vermilion-crimson
    "dlb_terracotta":     "#B85234",  # Fired Cahokian mound-clay terracotta
    "dlb_rammed_earth":   "#7A563C",  # Compacted Ashfold/Cornwell rammed earth
    "dlb_andesite_grey":  "#6C7074",  # Megalithic Tiwanaku trilithon grey stone
    "dlb_copper":         "#C66838",  # Cahokian repoussé native glacier-copper
    "dlb_bronze":         "#B8823A",  # Hammered tin-bronze mound-guard plate
    "dlb_solar_gold":     "#E2B23B",  # Rayed Sun-Halo & Mitre-of-the-Eye gold
    "dlb_godteal":        "#24B6A6",  # The God's cabinet-bank AI eye teal-cyan
    "dlb_turq_bead":      "#2E8B92",  # Blakhed/Span trade turquoise glass beadwork
    "dlb_biogel_white":   "#E4ECEA",  # Moebius Ancient Lab-Dome vat biogel ceramic
    "dlb_biogel_dark":    "#232B2A",  # Nocturnal Skinchanger stealth vat-elastomer
    "dlb_reed_ochre":     "#C89C4C",  # Reedholm woven lake-sedge & sprawl-oak bast
    "dlb_lizard_hide":    "#5A6A42",  # Daranch 2.4m striped-lizard scute leather
    "dlb_char_slate":     "#2C3034",  # Blade/Span tunnel-ash & iron-shod slate
    "dlb_coffee_umbe":    "#442C1E",  # Dark roasted rattlepod & sprawl-oak bark leather
    "dlb_maize_amber":    "#D4882A",  # Cornwell solar-grain warm ochre-amber
}

DLB_PATTERNS: Dict[str, str] = {
    "dlb_copper_rep":     "dalab/cahokia-copper-repousse",
    "dlb_god_eye":        "dalab/god-eye-tiwanaku",
    "dlb_harlequin":      "dalab/checker-harlequin",
    "dlb_mural_eye":      "dalab/mural-eye-god",
    "dlb_mural_priests":  "dalab/mural-priests",
    "dlb_mural_soldiers": "dalab/mural-soldiers",
    "dlb_chevron":        "dalab/relief-chevron",
    "dlb_tile_teal":      "dalab/relief-tile-teal",
    "dlb_tile_red":       "dalab/relief-tile-red",
    "dlb_mosaic":         "dalab/mosaic",
}
_DLB_MOTIF_CACHE: Dict[str, np.ndarray] = {}

REQUIRED_DALAB_PROPS: Tuple[str, ...] = (
    "msh_dalab_boulder_staff_sling",
    "dalab_rammed_earth_tamper",
    "dalab_lizard_drover_hook",
    "dalab_trader_steelyard_tablet",
    "msh_dalab_spear",
    "dalab_tiwanaku_eye_shield",
    "msh_dalab_rhomphaia",
    "msh_dalab_rhomphaia_breaker",
    "msh_dalab_falx",
    "msh_dalab_axe",
    "msh_dalab_sica_dagger",
    "msh_dalab_sica_sheath",
    "dalab_solar_eye_staff",
    "dalab_gene_splicer_lancet",
    "dalab_specimen_cryo_caddy",
    "dalab_rattle_coffee_gourd",
    "dalab_acorn_flamecake_wedge",
)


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
        rgh = np.full((size, size), 0.74, dtype=np.float32)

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


def verify_dalab_patterns() -> None:
    for k, rel in DLB_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 2048:
            raise FileNotFoundError(f"Missing/stub Dalab pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_dlb_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.26) -> np.ndarray:
    if key not in _DLB_MOTIF_CACHE:
        rel = DLB_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB").resize((512, 512), Image.LANCZOS), dtype=np.float32) / 255.0
        _DLB_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _DLB_MOTIF_CACHE[key]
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
def dalabites_motif_scope():
    verify_dalab_patterns()
    register_palette(DLB_PALETTE_HEX)
    orig_motif = paint_mod.motif
    orig_pat_loader = _compiler.load_pattern_pbr
    orig_lib_loader = _compiler.load_library_pbr

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in DLB_PATTERNS:
            return _sample_dlb_motif(base, w, h, fg, bg, aspect=aspect)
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
# 2. PBR TAGGING, PHOTOSYNTHETIC SUN-BASKING HARNESSES, MITRE OF THE EYE & CONFORMANCE HELPERS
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
        out_d = dict(parts_or_part)
        cur = dict(out_d.get("_pbr") or {})
        cur.update(pbr_kwargs)
        out_d["_pbr"] = cur
        return out_d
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


def _bare_trunk_dense_pts(z_lo: float, z_hi: float) -> np.ndarray:
    V = core.CO
    T = core.BT
    va, vb, vc = V[T[:, 0]], V[T[:, 1]], V[T[:, 2]]
    tc = (va + vb + vc) / 3.0
    m = (np.abs(tc[:, 0]) <= 0.235) & (tc[:, 2] >= z_lo) & (tc[:, 2] <= z_hi)
    va_m, vb_m, vc_m = va[m], vb[m], vc[m]
    return np.vstack([
        V[(np.abs(V[:, 0]) <= 0.235) & (V[:, 2] >= z_lo) & (V[:, 2] <= z_hi)],
        (va_m + vb_m + vc_m) / 3.0,
        0.5 * (va_m + vb_m),
        0.5 * (vb_m + vc_m),
        0.5 * (vc_m + va_m),
    ])


def _pre_expand_trunk_for_sleeves(trunk_pt: Part, slv_parts: Sequence[Part]) -> None:
    """Pre-expand trunk armscyes BEFORE conforming pectorals, sashes, or belts (`Rule A`)."""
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


def _dlb_sleeves(gid: str, paint: Any, ease: float = 0.016, ease_end: float = 0.0078, f_end: float = 0.84, rows: int = 13, n: int = 28) -> List[Part]:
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


def _dlb_breast_band(name: str, paint: Any, rows: int = 10, n: int = 44, ease: float = 0.019) -> Part:
    """Contoured strapless Cahokian/Tiwanaku solar breast-band (`CHEST + 0.062 .. CHEST - 0.068`)
    keeping green photosynthetic shoulders, back, and belly open to the sun."""
    z_top = core.CHEST + 0.062
    z_bot = core.CHEST - 0.068
    zs = np.linspace(z_top, z_bot, rows)
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    x_ax, y_ax = np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0])
    x_arm_lim = abs(float(J("LeftArm")[0])) - 0.008

    Q = np.array([
        ring_points(spine_at(zz), x_ax, y_ax, angles, ease, rmin=0.06, rmax=0.205, bvh=core.BVH_T)
        for zz in zs
    ], dtype=np.float64)

    for i, zz in enumerate(zs):
        c_sp = spine_at(zz)
        for j in range(n):
            px = float(Q[i, j, 0])
            if abs(px) > x_arm_lim:
                px = math.copysign(x_arm_lim, px)
                Q[i, j, 0] = px
                dy_rel = float(Q[i, j, 1] - c_sp[1])
                dy_sgn = -1.0 if dy_rel < 0.0 else 1.0
                hy = first_hit(np.array([px, c_sp[1], zz]), np.array([0.0, dy_sgn, 0.0]), bvh=core.BVH_T)
                if hy is not None:
                    Q[i, j, 1] = c_sp[1] + dy_sgn * (float(hy) + ease)

    Q = smooth_push(Q, True, ease, iters=3, bvh=core.BVH_T)
    axes = [spine_at(zz) for zz in zs]
    Q = hull_rows(Q, axes, list(range(rows)))
    for i in range(rows):
        Q[i, :, 0] = np.clip(Q[i, :, 0], -x_arm_lim, x_arm_lim)

    pt = Part(name, Q, True, ["body"] * rows, paint, role="yoke")
    pt.no_conform = True
    return pt


def _dlb_solar_yoke_collar(
    name: str,
    paint: Any,
    host_parts: Any = (),
    include_bare_skin: bool = False,
    width: float = 0.114,
    drop: float = 0.086,
    scallop: float = 0.04,
    clearance: float = 0.0098,
) -> Part:
    """52-col Cahokian copper-repoussé / Tiwanaku stepped solar-eye yoke collar (`role='band'`, clamped medial to acromion)."""
    sh = collar_disc(name, min(float(width), 0.120), paint, drop=min(float(drop), 0.098),
                     rows=9, n=52, scallop=scallop, ease=0.022)
    sh.P[0, :, 2] += 0.005
    sh.P[1, :, 2] += 0.0025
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

    surf_chunks = []
    hp_pts = _dense_surface_pts(host_parts)
    if hp_pts is not None and len(hp_pts):
        surf_chunks.append(hp_pts)
    if include_bare_skin or not surf_chunks:
        surf_chunks.append(_bare_trunk_dense_pts(core.CHEST - 0.06, core.TOP + 0.03))
    surf = np.vstack(surf_chunks)
    surf = surf[np.abs(surf[:, 0]) <= x_acromion + 0.035]
    if len(surf) >= 16:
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
    sh.P[:, :, 0] = np.clip(sh.P[:, :, 0], -x_acromion, x_acromion)
    sh.role = "band"
    sh.no_conform = True
    return sh


def _dlb_sun_sash(
    name: str,
    paint: Any,
    host_parts: Any = (),
    include_bare_skin: bool = True,
    high_angle: float = -math.pi * 0.45,
    width: float = 0.064,
    clearance: float = 0.0094,
) -> Part:
    """64-col diagonal sun-basking sash conformed `+9.4 mm` proud over `host_parts` & bare photosynthetic skin."""
    s = band(name, core.WAIST - 0.016, core.SHOULDER + 0.014, width, 0.026, paint, high=high_angle, rows=7, n=64)
    surf_chunks = []
    hp_pts = _dense_surface_pts(host_parts)
    if hp_pts is not None and len(hp_pts):
        surf_chunks.append(hp_pts)
    if include_bare_skin or not surf_chunks:
        surf_chunks.append(_bare_trunk_dense_pts(core.WAIST - 0.09, core.TOP + 0.03))
    surf = np.vstack(surf_chunks)
    x_max = abs(float(J("LeftArm")[0])) - 0.006
    surf = surf[np.abs(surf[:, 0]) <= x_max + 0.035]
    tree = cKDTree(surf)

    R_s, C_s = s.P.shape[:2]
    for r_i in range(R_s):
        clr = clearance + 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
        for c_i in range(C_s):
            px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
            u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
            x_lim = min(x_max, (1.0 - u_sh) * 0.144 + u_sh * 0.104)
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
                    ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.40)
                    if ok.any():
                        proj = float((nb_v[ok] @ u_out).max())
                        s.P[r_i, c_i] = c_ref + u_out * (proj + clr)
            px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
            if pz2 < core.TOP - 0.024:
                dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                rc = math.hypot(dx, dy)
                if rc > 1e-6:
                    u_xy = np.array([dx / rc, dy / rc])
                    z_m = np.abs(surf[:, 2] - pz2) <= 0.022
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
    s.P[:, :, 0] = np.clip(s.P[:, :, 0], -x_max, x_max)
    s.role = "band"
    s.no_conform = True
    return s


def _proud_belt(
    name: str,
    z_bot: float,
    z_top: float,
    paint: Any,
    host_parts: Any = (),
    include_bare_skin: bool = False,
    clearance: float = 0.0094,
) -> Part:
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    b_pt = torso_tube(name, z0, z1, 0.034, paint, n=52, rows=7, hull_from=z0, role="band")
    surf_chunks = []
    hp_pts = _dense_surface_pts(host_parts)
    if hp_pts is not None and len(hp_pts):
        surf_chunks.append(hp_pts)
    if include_bare_skin or not surf_chunks:
        surf_chunks.append(_bare_trunk_dense_pts(z1 - 0.035, z0 + 0.035))
    surf = np.vstack(surf_chunks)
    if len(surf) >= 16:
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
    b_pt.role = "band"
    b_pt.no_conform = True
    return b_pt


def _flush_eye_of_dalab(name: str, host_parts: Any, z_target: float, size: float = 0.068, include_bare_skin: bool = False, lit: bool = False) -> List[Part]:
    """Concentric `dlb_white_holy` sclera + `dlb_godteal` iris Eye of Dalab embedded 1.5mm into anterior chest/belt (`0` float!)."""
    surf_chunks = []
    hp = _dense_surface_pts(host_parts)
    if hp is not None and len(hp):
        surf_chunks.append(hp)
    if include_bare_skin or not surf_chunks:
        surf_chunks.append(_bare_trunk_dense_pts(z_target - 0.04, z_target + 0.04))
    surf = np.vstack(surf_chunks)
    near = surf[(np.abs(surf[:, 0]) <= 0.030) & (np.abs(surf[:, 2] - z_target) <= 0.024) & (surf[:, 1] < -0.02)]
    y_front = float(np.percentile(near[:, 1], 4)) if len(near) else -0.140

    sclera = blob(name, np.array([0.0, y_front, z_target]), (size, 0.018, size * 0.62),
                  P("dlb_white_holy", 0.02, fabric="ceramic.mask.porcelain"), n=14, rows=6, out=FRONT_DIR, role="band")
    dy_sc = (y_front + 0.0018) - float(sclera.P[:, :, 1].max())
    sclera.P[:, :, 1] += dy_sc
    sclera.no_conform = True

    y_sc_front = float(sclera.P[:, :, 1].min())
    iris = blob(f"{name}_iris", np.array([0.0, y_sc_front, z_target]), (size * 0.40, 0.013, size * 0.40),
                P("dlb_godteal", 0.02, fabric="glass.moonglass.leaded"), n=12, rows=5, out=FRONT_DIR, role="band")
    dy_ir = (y_sc_front + 0.0020) - float(iris.P[:, :, 1].max())
    iris.P[:, :, 1] += dy_ir
    iris.no_conform = True
    if lit:
        _tag_pbr(iris, emissive="#24B6A6", emissive_energy=1.9)
    return [sclera, iris]


def _dlb_armbands(gid: str, paint: Any, f: float = 0.46, w: float = 0.040, ease: float = 0.010) -> List[Part]:
    """20-col Cahokian copper or turquoise-bead upper-arm bands seated on bare green biceps."""
    out = []
    for s in (L, R):
        a, e = J(s + "Arm"), J(s + "ForeArm")
        u_ae = (e - a) / max(float(np.linalg.norm(e - a)), 1e-6)
        c0 = a + (e - a) * f
        c1 = c0 + u_ae * w
        pt = limb_tube(f"{gid}_armband_{s[0]}", c0, c1, ease, paint, n=20, rows=4, bvh=core.BVH_A, role="armwear", side=s[0])
        out.append(pt)
    return out


def _dlb_cuffs_or_bracers(gid: str, paint: Any, trim_paint: Any = None, f0: float = 0.50, f1: float = 0.94, solid_plate: bool = False) -> List[Part]:
    if solid_plate:
        return pf.forged_vambraces(gid, paint, trim_paint=trim_paint or paint, couter=True)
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
        if trim_paint is not None:
            for kb, fb in enumerate((f0 + 0.08, f1 - 0.08)):
                bg = sleeve(f"{gid}_ring{kb}_{side[0]}", side, trim_paint, f0=fb - 0.03, f1=fb + 0.03,
                            ease=0.0162, flare=0.001, rows=4, n=28)
                bg.role = "cuff"
                bg.side = side[0]
                out.append(bg)
    return out


def _dlb_kilt(gid: str, paint: Any, hem_z: float, flare: float = 0.11, rows: int = 16) -> Part:
    return torso_tube(
        gid, core.WAIST + 0.020, float(hem_z), 0.021, paint,
        n=44, rows=rows,
        hang_from=core.WAIST - 0.028,
        flare=flare,
        group_below=core.CROTCH + 0.025,
        hull_from=core.WAIST + 0.010,
    )


def _dlb_trousers(gid: str, paint: Any, cuff: Optional[float] = None, ease: float = 0.013, bag: float = 0.008) -> List[Part]:
    cuff_use = (core.ANKLE + 0.028) if cuff is None else float(cuff)
    pts = list(trousers(gid, paint, ease=ease, ease_end=0.0078, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _spherical_skull_dome(
    name: str,
    paint: Any,
    f_brow: float = 0.64,
    f_low: float = -0.09,
    ease: float = 0.0175,
    crown_lift: float = 0.0185,
    rows: int = 15,
    n: int = 40,
) -> Part:
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_brow_use = max(float(f_brow), float(f_eyes) + 0.10, 0.64)
    ease_use = max(float(ease), 0.0170)
    z_skull_apex = float(core.CO[:, 2].max())
    z_cap_max = z_skull_apex + min(float(crown_lift), 0.0205)

    c_sph = a + (b - a) * 0.56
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
            if phi < 0.04:
                z_cur = float(c_sph[2]) + math.tan(phi) * r_eq[j] if phi > -0.65 else (float(rim_pts[j, 2]) + (float(c_sph[2]) - float(rim_pts[j, 2])) * (u / 0.45))
                z_cur = max(float(rim_pts[j, 2]), min(float(c_sph[2]) + 0.008, z_cur))
                f_eqv = (z_cur - float(a[2])) / max(float(b[2] - a[2]), 0.16)
                c_ray = a + (b - a) * max(f_eqv, 0.18)
                hh = first_hit(c_ray, d)
                rr = (float(hh) if (hh is not None and 0.040 < hh < 0.155) else (r_eq[j] - ease_use)) + ease_use
                pt = np.array([float(c_sph[0]), float(c_sph[1]), z_cur]) + d * rr
            else:
                u_sph = d * math.cos(phi) + up * math.sin(phi)
                u_sph /= max(float(np.linalg.norm(u_sph)), 1e-9)
                hs = first_hit(c_sph, u_sph)
                rs_base = float(hs) if (hs is not None and 0.045 < hs < 0.165) else (r_eq[j] - ease_use)
                s_top = math.sin(phi) ** 2
                clr_s = (1.0 - s_top) * ease_use + s_top * min(float(crown_lift), 0.0190)
                pt = c_sph + u_sph * (rs_base + clr_s)
            if float(pt[2]) > z_cap_max:
                pt[2] = z_cap_max
            Q[i, j] = pt

    Q[-1] = apex + (Q[-1] - apex) * 0.05
    Q[-1, :, 2] = np.minimum(Q[-1, :, 2], z_cap_max)
    return Part(name, Q, True, ["body"] * rows, paint, rigid_joint="Head")


def _tiwanaku_stepped_diadem(gid: str, band_paint: Any, plaque_paint: Any, with_eye: bool = True) -> List[Part]:
    """Snug bare-head Tiwanaku/Cahokian brow-band (`ease=0.0045, flare=0.003`, `Gate 2D <= 7.5 mm`) + solid 3D stepped copper/gold front plaque."""
    cb = crown_band(f"{gid}_band", band_paint, f0=0.58, f1=0.73, ease=0.0045, flare=0.003)
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    f_anc = max(0.65, float(f_eyes) + 0.12)
    c_anc = a + (b - a) * f_anc
    h_fr = first_hit(c_anc, -bk)
    r_fr = (float(h_fr) if (h_fr is not None and 0.04 < h_fr < 0.16) else 0.098) + 0.0045
    p_root = np.array([0.0, float((c_anc - bk * r_fr)[1]) + 0.0018, float(c_anc[2])], dtype=np.float64)

    # Stepped 3-tier Tiwanaku Gateway plaque (`solidify_plate_grid`)
    n_r, n_c = 6, 15
    Q_pl = np.zeros((n_r, n_c, 3), dtype=np.float64)
    for ri in range(n_r):
        v = ri / float(n_r - 1)
        # Stepped ziggurat top contour
        for cj in range(n_c):
            uc = (cj / float(n_c - 1)) * 2.0 - 1.0
            auc = abs(uc)
            step_h = 0.072 if auc < 0.30 else (0.050 if auc < 0.65 else 0.030)
            zz = v * step_h
            xx = uc * 0.068
            camber = 0.008 * (uc * uc)
            Q_pl[ri, cj] = p_root + left * xx + up * zz + bk * camber

    pl_pt = pf.solidify_plate_grid(
        f"{gid}_stepped_plaque", Q_pl, plaque_paint, ref_origin=c_anc, thick=0.0038, rim_lip=0.0014, rigid_joint="Head"
    )
    out = [cb, pl_pt]
    if with_eye:
        p_eye = p_root + up * 0.028 - bk * 0.005
        eye_ir = blob(f"{gid}_eye_gem", p_eye, (0.024, 0.012, 0.020),
                      P("dlb_godteal", 0.02, fabric="glass.moonglass.leaded"), n=12, rows=5, out=-bk, rigid_joint="Head")
        out.append(eye_ir)
    return out


def _mitre_of_the_solar_eye(gid: str, sex: str, lit_eye: bool = True) -> List[Part]:
    """Tall golden/holyred rayed Mitre of the Eye + closed 3D sculpted Sun-Halo Fan + flush Godteal Eye of Dalab."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    H = float(np.linalg.norm(b - a))
    extra_h = 0.22 if sex == "m" else 0.195
    high = 1.0 + extra_h / max(H, 0.18)
    ease = 0.018
    f_low = -0.06
    f_brow = max(0.64, float(f_eyes) + 0.10)

    n, rows = 40, 16
    angles = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angles]
    f_rim = np.full(n, f_low, dtype=np.float64)
    half_span = 0.54 * math.pi
    for j, an in enumerate(angles):
        af = abs(an - math.pi)
        if af < half_span:
            w = 0.5 + 0.5 * math.cos(math.pi * af / half_span)
            f_rim[j] = f_low + (f_brow - f_low) * (w ** 0.78)

    c_eq = a + (b - a) * 0.60
    r_eq = np.zeros(n, dtype=np.float64)
    for j, d in enumerate(ds):
        h_eq = first_hit(c_eq, d)
        r_eq[j] = (float(h_eq) if (h_eq is not None and 0.045 < h_eq < 0.145) else 0.095) + ease

    Q = np.zeros((rows, n, 3), dtype=np.float64)
    for i in range(rows):
        u = 1.0 - i / float(max(rows - 1, 1))
        for j, d in enumerate(ds):
            f_ij = float(f_rim[j]) + (high - float(f_rim[j])) * u
            c_pos = a + (b - a) * f_ij
            if f_ij <= 0.68:
                c_ray = a + (b - a) * max(f_ij, 0.16)
                h_hit = first_hit(c_ray, d)
                r_ij = (float(h_hit) if (h_hit is not None and 0.045 < h_hit < 0.145) else (r_eq[j] - ease)) + ease
            else:
                s = min(1.0, (f_ij - 0.68) / max(0.08, high - 0.68))
                scale = (1.0 + 0.22 * (s / 0.88)) if s < 0.88 else max(0.04, 1.22 * (1.0 - (s - 0.88) / 0.12))
                r_ij = r_eq[j] * scale
                if f_ij <= 0.96:
                    h_hit = first_hit(c_pos, d)
                    if h_hit is not None and 0.020 < h_hit < 0.145:
                        r_ij = max(r_ij, float(h_hit) + ease)
            Q[i, j] = c_pos + d * r_ij

    apex = b + up * extra_h
    Q[0] = apex + (Q[0] - apex) * 0.03
    mitre_p = P("dlb_solar_gold", 0.02, [
        B("bottom", 0.0, 0.025, "solid", "dlb_holy_red"),
        B("top", 0.0, 0.025, "solid", "dlb_holy_red"),
        B("top", 0.03, 0.18, "rays", "dlb_holy_red", "dlb_solar_gold", 0.04),
    ], fabric="metal.gold")
    mitre = _tag_pbr(Part(gid, Q, True, ["body"] * rows, mitre_p, rigid_joint="Head"),
                     pattern="dalab/god-eye-tiwanaku", pat_albedo_mix=0.38)

    r_rear_wall = float(np.linalg.norm((Q[rows // 2, 0] - (a + (b - a) * float((f_rim[0] + high) * 0.5)))[:2]))
    c_halo = a + (b - a) * 0.78 + bk * max(0.015, r_rear_wall - 0.045)
    tilt = 0.08
    up_h = up * math.cos(tilt) + bk * math.sin(tilt)
    up_h /= np.linalg.norm(up_h)
    bk_h = np.cross(left, up_h)
    bk_h /= np.linalg.norm(bk_h)

    r0, r1 = 0.045, (0.265 if sex == "m" else 0.235)
    spread = 1.60
    n_hrows, n_half = 9, 19
    half_thk = 0.0045
    u_fan = np.linspace(-1.0, 1.0, n_half)
    Q_halo = []
    for ri in range(n_hrows):
        t_rad = 1.0 - ri / float(n_hrows - 1)
        r_cur = r0 + (r1 - r0) * t_rad
        thk_r = half_thk * (0.45 if ri == 0 else (0.70 if ri == n_hrows - 1 else 1.0))
        ring = []
        for uf in u_fan:
            an_f = uf * spread
            ray_sc = (0.006 * math.cos(an_f * 10.0) * t_rad) if ri < 3 else 0.0
            rr = r_cur + ray_sc
            edg = math.sqrt(max(0.10, 1.0 - (uf * 0.96) ** 2))
            base_pt = c_halo + left * (math.sin(an_f) * rr) + up_h * (math.cos(an_f) * rr)
            ring.append(base_pt - bk_h * (thk_r * edg))
        for uf in reversed(u_fan):
            an_f = uf * spread
            ray_sc = (0.006 * math.cos(an_f * 10.0) * t_rad) if ri < 3 else 0.0
            rr = r_cur + ray_sc
            edg = math.sqrt(max(0.10, 1.0 - (uf * 0.96) ** 2))
            base_pt = c_halo + left * (math.sin(an_f) * rr) + up_h * (math.cos(an_f) * rr)
            ring.append(base_pt + bk_h * (thk_r * edg))
        Q_halo.append(ring)

    halo_p = P("dlb_solar_gold", 0.02, [
        B("top", 0.0, 0.48, "rays", "dlb_white_holy", "dlb_solar_gold", 0.035),
        B("top", 0.0, 0.04, "solid", "dlb_holy_red"),
    ], fabric="metal.gold")
    halo = Part(f"{gid}_halo", np.array(Q_halo, dtype=np.float64), True, ["body"] * n_hrows, halo_p, rigid_joint="Head")

    j_front = n // 2
    r_eye_row = 5
    p_wall = 0.5 * (Q[r_eye_row, j_front] + Q[r_eye_row + 1, j_front])
    v_wall = Q[r_eye_row, j_front] - Q[r_eye_row + 2, j_front]
    v_wall /= max(float(np.linalg.norm(v_wall)), 1e-6)
    n_front = np.cross(left, v_wall)
    if float(np.dot(n_front, -bk)) < 0.0:
        n_front = -n_front
    n_front /= max(float(np.linalg.norm(n_front)), 1e-6)

    eye_size = 0.108 if sex == "m" else 0.098
    eye_sc = blob(f"{gid}_eye", p_wall + n_front * 0.003, (eye_size, 0.020, eye_size * 0.62),
                  P("dlb_white_holy", 0.02, fabric="ceramic.mask.porcelain"), n=16, rows=6, out=n_front, rigid_joint="Head")
    eye_ir = blob(f"{gid}_eye_iris", p_wall + n_front * 0.012, (eye_size * 0.38, 0.014, eye_size * 0.38),
                  P("dlb_godteal", 0.02, fabric="glass.moonglass.leaded"), n=14, rows=5, out=n_front, rigid_joint="Head")
    if lit_eye:
        _tag_pbr(eye_ir, emissive="#24B6A6", emissive_energy=2.0)
    return [mitre, halo, eye_sc, eye_ir]


def _outside_in_biogel_visor_helm(gid: str, bowl_paint: Any, visor_paint: Any, eye_paint: Any, lit: bool = True) -> List[Part]:
    """Spherical Moebius Lab-Dome / Skinchanger helm (`forged_skull_bowl`) + outside-in raycast full visor (`>= +19.5 mm` nose clearance!)."""
    bowl = pf.forged_skull_bowl(f"{gid}_dome", bowl_paint, f_brow=0.64, f_low=-0.10, ease=0.0185, medial_comb=0.003)
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    hc = a + up * (0.50 * h_span)

    R_v, C_v = 13, 25
    Q_v = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-0.52 * math.pi, 0.52 * math.pi, C_v)
    for ri in range(R_v):
        vf = ri / float(R_v - 1)
        f_cur = 0.68 * (1.0 - vf) + (-0.08) * vf
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.190) else 0.112
            smooth_dome = 0.0065 * (max(0.0, math.cos(az)) ** 2.0) * math.sin(vf * math.pi)
            Q_v[ri, cj] = c_ax + d_r * (r_skin + 0.0198 + smooth_dome)

    vis = pf.solidify_plate_grid(
        f"{gid}_visor", Q_v, visor_paint, ref_origin=hc, thick=0.0040, rim_lip=0.0016, rigid_joint="Head"
    )

    # Central Moebius Cyclopean Godteal Optical Lens seated flush on visor brow-bridge (`az=0`, `ri=4`)
    p_lens = Q_v[4, C_v // 2] + fwd * 0.0035
    lens = blob(f"{gid}_optic", p_lens, (0.044, 0.014, 0.028), eye_paint, n=14, rows=5, out=fwd, rigid_joint="Head")
    if lit:
        _tag_pbr(lens, emissive="#24B6A6", emissive_energy=2.2)
    return [bowl, vis, lens]


def _dorsal_pad(
    gid: str,
    pad_paint: Any,
    size: Tuple[float, float, float] = (0.19, 0.042, 0.23),
    z_center: Optional[float] = None,
    host_torso: Any = None,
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


def _dorsal_mound_mantle(name: str, z_bot: float, paint: Any, host_torso: Any = None, span: float = 0.50, flare: float = 0.090) -> Part:
    _ = host_torso
    return cape(name, float(z_bot), paint, span=span, ease=0.028, flare=flare, back_push=0.020)


def _dlb_compile(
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
            merged_pbr = dict(pnt["_pbr"])
            merged_pbr.update(getattr(pt, "pbr", None) or {})
            pt.pbr = merged_pbr
    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture="dalabites",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
        if isinstance(ent.get("hides"), list):
            ent["hides"] = [hp for hp in ent["hides"] if hp != "Human.nipple"]
    return ent


# ===========================================================================================================
# 3. TWELVE SYMMETRIC M+F DALABITE TIERS (`72M + 72F = 144` 1K PBR + `UV2` GARMENTS)
# ===========================================================================================================
DALABITES_TIERS: List[Tuple[str, float]] = [
    ("peasant",                0.165000),
    ("rammed_mound_mason",     0.130000),
    ("lizard_herd_drover",     0.120000),
    ("wind_bruk_reed_boatman", 0.100000),
    ("trade",                  0.105000),
    ("boulder_sling_levy",     0.095000),
    ("tiwanaku_spear_warden",  0.080000),
    ("rhomphaia_mound_guard",  0.065000),
    ("skinchanger_sica_agent", 0.040000),
    ("solar_eye_high_priest",  0.035000),
    ("noble",                  0.045000),
    ("arch_biologist",         0.020000),
]

DALABITES_TIER_LABELS: Dict[str, str] = {
    "peasant":                "Greenmarch & Cornwell Sun-Basking Commoner",
    "rammed_mound_mason":     "Cahokian Rammed-Earth & Trilithon Mound Mason",
    "lizard_herd_drover":     "Daranch Striped-Lizard & Frilled-Bull Drover",
    "wind_bruk_reed_boatman": "Reedholm & Wind-Bruk Sedge-Skiff Boatman",
    "trade":                  "Span & Blakhed Tunnel-Road Steelyard Trader",
    "boulder_sling_levy":     "Blade & Span Canyon-Pillar Fustibalus Slinger",
    "tiwanaku_spear_warden":  "Stepped Tiwanaku Monolith & Embassy Spear Warden",
    "rhomphaia_mound_guard":  "Ring-Earthwork Copper-Repousse Rhomphaia Guard",
    "skinchanger_sica_agent": "Nocturnal Gene-Acquisition Skinchanger Sica Agent",
    "solar_eye_high_priest":  "Mound Temple High Priest of the Solar Eye",
    "noble":                  "Megalithic Mound-Lord & Span Arena Champion",
    "arch_biologist":         "Arch-Biologist of the Lab Dome & Hall of Reformation",
}


def build_dalabites_for_sex(sex: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    items: List[Dict[str, Any]] = []
    outfits: Dict[str, Dict[str, Any]] = {}

    def _reg(
        tid: str,
        h_e: Dict[str, Any],
        t_e: Dict[str, Any],
        g_e: Dict[str, Any],
        l_e: Dict[str, Any],
        f_e: Dict[str, Any],
        b_e: Dict[str, Any],
        hold: Dict[str, Any],
        extra: Optional[Dict[str, Any]] = None,
    ) -> None:
        items.extend([h_e, t_e, g_e, l_e, f_e, b_e])
        of: Dict[str, Any] = {
            "head":   h_e["id"],
            "torso":  t_e["id"],
            "gloves": g_e["id"],
            "legs":   l_e["id"],
            "feet":   f_e["id"],
            "back":   b_e["id"],
            "hold":   hold,
        }
        if extra:
            of.update(extra)
        outfits[tid] = of
        gc.collect()

    p_copper = P("dlb_copper", 0.03, fabric="metal.bronze")
    p_bronze = P("dlb_bronze", 0.03, fabric="metal.bronze")
    p_gold = P("dlb_solar_gold", 0.02, fabric="metal.gold")
    p_turq = P("dlb_turq_bead", 0.02, fabric="beads.glass")
    p_earth = P("dlb_rammed_earth", 0.06, fabric="leather.buckskin")
    p_lizard = P("dlb_lizard_hide", 0.05, fabric="leather.reptile.scute")
    p_biogel_w = P("dlb_biogel_white", 0.02, fabric="armor.biogel.vat")
    p_biogel_d = P("dlb_biogel_dark", 0.03, fabric="armor.biogel.vat")

    # =======================================================================================================
    # 1. `peasant` — Greenmarch & Cornwell Sun-Basking Commoner (`open_torso=True` #1!)
    # =======================================================================================================
    d1_h = _dlb_compile(
        f"dlb_{sex}_peasant_band", "Cornwell Woven Sedge & Turquoise Sun-Fillet", "head",
        [_tag_pbr(crown_band(f"dlb_{sex}_peasant_band", P("dlb_cream", 0.05, [
            B("bottom", 0.0, 0.02, "dlb_chevron", "dlb_terracotta", "dlb_cream", 0.04),
        ], fabric="cloth.ramie.stepped"), f0=0.58, f1=0.73, ease=0.0045, flare=0.003),
            pattern="dalab/relief-chevron", pat_albedo_mix=0.45)],
        covers_hair=False,
    )

    p_d1_sash = P("dlb_cream", 0.04, [
        B("top", 0.0, 0.015, "solid", "dlb_terracotta"),
        B("bottom", 0.0, 0.015, "solid", "dlb_terracotta"),
        B("top", 0.02, 0.06, "dlb_chevron", "dlb_terracotta", "dlb_cream", 0.05),
    ], fabric="cloth.ramie.stepped")
    d1_t_pts: List[Part] = []
    if sex == "f":
        d1_t_pts.append(_tag_pbr(_dlb_breast_band(f"dlb_{sex}_peasant_bband", p_d1_sash),
                                 pattern="dalab/relief-chevron", pat_albedo_mix=0.38))
    d1_sash = _tag_pbr(_dlb_sun_sash(f"dlb_{sex}_peasant_sash_b", p_d1_sash, d1_t_pts, width=0.068),
                       pattern="dalab/relief-chevron", pat_albedo_mix=0.45)
    d1_arms = _dlb_armbands(f"dlb_{sex}_peasant_sash", p_turq)
    d1_blt = _proud_belt(f"dlb_{sex}_peasant_belt", core.WAIST - 0.034, core.WAIST + 0.018, p_earth, [*d1_t_pts, d1_sash], include_bare_skin=True)
    d1_t_pts.extend([d1_sash, *d1_arms, d1_blt])
    d1_t = _dlb_compile(f"dlb_{sex}_peasant_sash", "Photosynthetic Sun-Basking Stepped Sash & Turquoise Armbands", "torso",
                        d1_t_pts, open_torso=True)

    d1_g = _dlb_compile(
        f"dlb_{sex}_peasant_wraps", "Terracotta & Turquoise Bead Wristlets", "gloves",
        _dlb_cuffs_or_bracers(f"dlb_{sex}_peasant_wraps", P("dlb_terracotta", 0.05, fabric="cloth.ramie.stepped"),
                              trim_paint=p_turq, f0=0.60, f1=0.92),
    )

    p_d1_kilt = P("dlb_terracotta", 0.05, [
        B("bottom", 0.0, 0.08, "dlb_chevron", "dlb_cream", "dlb_terracotta", 0.08),
    ], fabric="cloth.ramie.stepped")
    d1_l = _dlb_compile(
        f"dlb_{sex}_peasant_kilt", "Terracotta Stepped-Chevron Mound Kilt", "legs",
        [_tag_pbr(_dlb_kilt(f"dlb_{sex}_peasant_kilt", p_d1_kilt, core.KNEE + 0.03 if sex == "m" else core.ANKLE + 0.10),
                  pattern="dalab/relief-chevron", pat_albedo_mix=0.45)],
        legged=False,
    )

    d1_f = _dlb_compile(
        f"dlb_{sex}_peasant_sandals", "Greenmarch Rammed-Earth Mound Sandals", "feet",
        sandal(f"dlb_{sex}_peasant_sandals", p_earth, P("dlb_terracotta", 0.05, fabric="leather.buckskin"), guard=False, laces=2),
    )

    d1_pad, d1_pm = _dorsal_pad(f"dlb_{sex}_peasant_basket", p_earth, size=(0.18, 0.040, 0.22), host_torso=d1_t_pts)
    d1_bsk, _ = _dorsal_box(f"dlb_{sex}_peasant_acorn_bsk", d1_pm, 0.01, 0.0, 0.16, 0.21, 0.095,
                            _tag_pbr(P("dlb_reed_ochre", 0.05, fabric="leather.buckskin"), pattern="dalab/relief-chevron", pat_albedo_mix=0.45))
    d1_b = _dlb_compile(f"dlb_{sex}_peasant_basket", "Sprawl-Oak Acorn & Rattlepod Harvest Basket", "back", _lock_dorsal([*d1_pad, d1_bsk]))

    _reg("peasant", d1_h, d1_t, d1_g, d1_l, d1_f, d1_b,
         {"R": "dalab_rattle_coffee_gourd", "L": "dalab_acorn_flamecake_wedge"})

    # =======================================================================================================
    # 2. `rammed_mound_mason` — Cahokian Rammed-Earth & Trilithon Mound Mason (`open_torso=True` #2!)
    # =======================================================================================================
    d2_h = _dlb_compile(
        f"dlb_{sex}_mason_band", "Stonebrook Copper-Repousse & Andesite Mason Headband", "head",
        _tag_pbr(_tiwanaku_stepped_diadem(f"dlb_{sex}_mason_band", p_earth, p_copper, with_eye=False),
                 pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.58),
        covers_hair=False,
    )

    d2_t_pts: List[Part] = []
    if sex == "f":
        d2_t_pts.append(_tag_pbr(_dlb_breast_band(f"dlb_{sex}_mason_bband", P("dlb_andesite_grey", 0.05, fabric="cloth.canvas.oiled")),
                                 pattern="dalab/relief-tile-teal", pat_albedo_mix=0.45))
    d2_yoke = _tag_pbr(_dlb_solar_yoke_collar(f"dlb_{sex}_mason_yoke", p_copper, d2_t_pts, include_bare_skin=True, width=0.114, drop=0.076),
                       pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.62)
    d2_blt = _tag_pbr(_proud_belt(f"dlb_{sex}_mason_belt", core.WAIST - 0.038, core.WAIST + 0.024, p_copper, [*d2_t_pts, d2_yoke], include_bare_skin=True),
                      pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.55)
    d2_t_pts.extend([d2_yoke, d2_blt])
    d2_t = _dlb_compile(f"dlb_{sex}_mason_yoke", "Cahokian Copper-Repousse Sun-Basking Mason Yoke & Girdle", "torso", d2_t_pts, open_torso=True)

    d2_g = _dlb_compile(
        f"dlb_{sex}_mason_bracers", "Rammed-Earth Tamper Leather & Copper Wrist-Guards", "gloves",
        _tag_pbr(_dlb_cuffs_or_bracers(f"dlb_{sex}_mason_bracers", p_earth, trim_paint=p_copper, f0=0.48, f1=0.93),
                 pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.42),
    )

    d2_l = _dlb_compile(
        f"dlb_{sex}_mason_kilt", "Andesite-Grey & Teal Relief-Tile Mason Apron-Kilt", "legs",
        [_tag_pbr(_dlb_kilt(f"dlb_{sex}_mason_kilt", P("dlb_andesite_grey", 0.05, [
            B("bottom", 0.0, 0.08, "dlb_tile_teal", "dlb_turq_bead", "dlb_andesite_grey", 0.08),
        ], fabric="cloth.canvas.oiled"), core.KNEE + 0.02), pattern="dalab/relief-tile-teal", pat_albedo_mix=0.52)],
        legged=False,
    )

    d2_f = _dlb_compile(
        f"dlb_{sex}_mason_boots", "Trilithon Quarry Heavy Laced Sandals", "feet",
        sandal(f"dlb_{sex}_mason_boots", p_earth, P("dlb_andesite_grey", 0.05, fabric="leather.cuir_bouilli"), guard=True, laces=3, strap_paint2=p_copper),
    )

    d2_pad, d2_pm = _dorsal_pad(f"dlb_{sex}_mason_hod", p_earth, size=(0.19, 0.042, 0.23), host_torso=d2_t_pts)
    d2_hod, _ = _dorsal_box(f"dlb_{sex}_mason_clay_hod", d2_pm, 0.01, 0.0, 0.17, 0.22, 0.095,
                            _tag_pbr(P("dlb_terracotta", 0.05, fabric="leather.cuir_bouilli"), pattern="dalab/relief-tile-red", pat_albedo_mix=0.48))
    d2_plumb, _ = _mount_blob_on_pad(f"dlb_{sex}_mason_plumb", d2_pm, -0.07, 0.0, (0.08, 0.07, 0.09), p_copper)
    d2_b = _dlb_compile(f"dlb_{sex}_mason_hod", "Cahokian Rammed-Clay Hod & Bronze Plumb-Bob", "back", _lock_dorsal([*d2_pad, d2_hod, d2_plumb]))

    _reg("rammed_mound_mason", d2_h, d2_t, d2_g, d2_l, d2_f, d2_b, {"R": "dalab_rammed_earth_tamper"})

    # =======================================================================================================
    # 3. `lizard_herd_drover` — Daranch Striped-Lizard & Frilled-Bull Drover (`open_torso=True` #3!)
    # =======================================================================================================
    p_d3_cap = P("dlb_reed_ochre", 0.05, [
        B("bottom", 0.0, 0.04, "dlb_harlequin", "dlb_terracotta", "dlb_cream", 0.05),
    ], fabric="leather.reptile.scute")
    d3_h = _dlb_compile(
        f"dlb_{sex}_drover_cap", "Daranch Striped-Lizard Scute & Rattlepod Sun-Cap", "head",
        [_tag_pbr(_spherical_skull_dome(f"dlb_{sex}_drover_cap", p_d3_cap, f_brow=0.64, f_low=-0.08),
                  pattern="dalab/checker-harlequin", pat_albedo_mix=0.42)],
        covers_hair=True,
    )

    d3_t_pts: List[Part] = []
    if sex == "f":
        d3_t_pts.append(_dlb_breast_band(f"dlb_{sex}_drover_bband", p_lizard))
    d3_b1 = _tag_pbr(_dlb_sun_sash(f"dlb_{sex}_drover_sash1", p_lizard, d3_t_pts, high_angle=math.pi * 0.45, width=0.056),
                     pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.40)
    d3_b2 = _dlb_sun_sash(f"dlb_{sex}_drover_sash2", P("dlb_terracotta", 0.04, fabric="leather.buckskin"),
                          [*d3_t_pts, d3_b1], high_angle=-math.pi * 0.45, width=0.048)
    d3_arms = _dlb_armbands(f"dlb_{sex}_drover_harness", p_copper)
    d3_blt = _proud_belt(f"dlb_{sex}_drover_belt", core.WAIST - 0.036, core.WAIST + 0.022, p_lizard, [*d3_t_pts, d3_b1, d3_b2], include_bare_skin=True)
    d3_t_pts.extend([d3_b1, d3_b2, *d3_arms, d3_blt])
    d3_t = _dlb_compile(f"dlb_{sex}_drover_harness", "Daranch Lizard-Scute Crossed Sun-Harness & Copper Armbands", "torso",
                        d3_t_pts, open_torso=True)

    d3_g = _dlb_compile(
        f"dlb_{sex}_drover_cuffs", "Frilled-Bull Rawhide & Copper-Rivet Bracers", "gloves",
        _dlb_cuffs_or_bracers(f"dlb_{sex}_drover_cuffs", p_lizard, trim_paint=p_copper, f0=0.48, f1=0.93),
    )

    d3_l = _dlb_compile(
        f"dlb_{sex}_drover_chaps", "Daranch Striped-Lizard Hide Riding Breeches", "legs",
        _tag_pbr(_dlb_trousers(f"dlb_{sex}_drover_chaps", p_lizard, cuff=core.ANKLE + 0.08),
                 pattern="dalab/checker-harlequin", pat_albedo_mix=0.35),
        legged=True,
    )

    d3_f = _dlb_compile(
        f"dlb_{sex}_drover_boots", "Paddock Lizard-Hide Laced Drover Boots", "feet",
        boots(f"dlb_{sex}_drover_boots", p_earth, p_lizard, top=0.36, cuff_paint=p_copper),
    )

    d3_pad, d3_pm = _dorsal_pad(f"dlb_{sex}_drover_pack", p_lizard, size=(0.19, 0.042, 0.22), host_torso=d3_t_pts)
    d3_lasso, _ = _mount_blob_on_pad(f"dlb_{sex}_drover_lasso", d3_pm, 0.02, 0.0, (0.15, 0.075, 0.14), P("dlb_reed_ochre", 0.05, fabric="leather.buckskin"))
    d3_gourd, _ = _mount_blob_on_pad(f"dlb_{sex}_drover_rattle", d3_pm, -0.07, 0.04, (0.085, 0.075, 0.095), P("dlb_terracotta", 0.04, fabric="ceramic.mask.porcelain"))
    d3_b = _dlb_compile(f"dlb_{sex}_drover_pack", "Daranch Herding-Lasso Coil & Rattlepod Gourd", "back",
                        _lock_dorsal([*d3_pad, d3_lasso, d3_gourd]))

    _reg("lizard_herd_drover", d3_h, d3_t, d3_g, d3_l, d3_f, d3_b, {"R": "dalab_lizard_drover_hook"})

    # =======================================================================================================
    # 4. `wind_bruk_reed_boatman` — Reedholm & Wind-Bruk Sedge-Skiff Boatman (`open_torso=True` #4!)
    # =======================================================================================================
    d4_h = _dlb_compile(
        f"dlb_{sex}_boatman_cap", "Reedholm Plaited Sedge & Teal-Bead Skiff Cap", "head",
        [_tag_pbr(_spherical_skull_dome(f"dlb_{sex}_boatman_cap", P("dlb_reed_ochre", 0.06, [
            B("bottom", 0.0, 0.03, "dlb_tile_teal", "dlb_turq_bead", "dlb_reed_ochre", 0.05),
        ], fabric="cloth.ramie.stepped"), f_brow=0.64, f_low=-0.08), pattern="dalab/relief-tile-teal", pat_albedo_mix=0.40)],
        covers_hair=True,
    )

    d4_t_pts: List[Part] = []
    if sex == "f":
        d4_t_pts.append(_dlb_breast_band(f"dlb_{sex}_boatman_bband", P("dlb_turq_bead", 0.04, fabric="cloth.ramie.stepped")))
    d4_yoke = _tag_pbr(_dlb_solar_yoke_collar(f"dlb_{sex}_boatman_yoke", P("dlb_reed_ochre", 0.05, fabric="cloth.ramie.stepped"),
                                              d4_t_pts, include_bare_skin=True, width=0.112, drop=0.072),
                       pattern="dalab/relief-tile-teal", pat_albedo_mix=0.54)
    d4_sash = _dlb_sun_sash(f"dlb_{sex}_boatman_sash", P("dlb_turq_bead", 0.04, fabric="cloth.ramie.stepped"),
                            [*d4_t_pts, d4_yoke], width=0.056)
    d4_blt = _proud_belt(f"dlb_{sex}_boatman_belt", core.WAIST - 0.034, core.WAIST + 0.020, p_earth, [*d4_t_pts, d4_yoke, d4_sash], include_bare_skin=True)
    d4_t_pts.extend([d4_yoke, d4_sash, d4_blt])
    d4_t = _dlb_compile(f"dlb_{sex}_boatman_yoke", "Wind-Bruk Sedge-Collar & Sun-Basking Pole-Sash", "torso", d4_t_pts, open_torso=True)

    d4_g = _dlb_compile(
        f"dlb_{sex}_boatman_wraps", "Waxed Reed-Cordage Punt-Pole Wraps", "gloves",
        _dlb_cuffs_or_bracers(f"dlb_{sex}_boatman_wraps", P("dlb_reed_ochre", 0.05, fabric="cloth.oiled"), trim_paint=p_turq, f0=0.54, f1=0.92),
    )

    d4_l = _dlb_compile(
        f"dlb_{sex}_boatman_kilt", "Reedholm Oiled-Ramie & Teal-Fret River Kilt", "legs",
        [_tag_pbr(_dlb_kilt(f"dlb_{sex}_boatman_kilt", P("dlb_cream", 0.05, [
            B("bottom", 0.0, 0.08, "dlb_tile_teal", "dlb_turq_bead", "dlb_cream", 0.07),
        ], fabric="cloth.oiled"), core.CROTCH - 0.16, rows=14), pattern="dalab/relief-tile-teal", pat_albedo_mix=0.48)],
        legged=False,
    )

    d4_f = _dlb_compile(
        f"dlb_{sex}_boatman_sandals", "Marsh-Sedge Strapped Skiff Sandals", "feet",
        sandal(f"dlb_{sex}_boatman_sandals", p_earth, P("dlb_turq_bead", 0.04, fabric="leather.buckskin"), guard=False, laces=3),
    )

    d4_pad, d4_pm = _dorsal_pad(f"dlb_{sex}_boatman_creel", p_earth, size=(0.18, 0.040, 0.22), host_torso=d4_t_pts)
    d4_creel, _ = _dorsal_box(f"dlb_{sex}_boatman_fish_creel", d4_pm, 0.01, 0.0, 0.15, 0.22, 0.095,
                              _tag_pbr(P("dlb_reed_ochre", 0.05, fabric="leather.buckskin"), pattern="dalab/mosaic", pat_albedo_mix=0.45))
    d4_b = _dlb_compile(f"dlb_{sex}_boatman_creel", "Wind-Bruk Woven Reed Fish-Trap Creel", "back", _lock_dorsal([*d4_pad, d4_creel]))

    _reg("wind_bruk_reed_boatman", d4_h, d4_t, d4_g, d4_l, d4_f, d4_b, {"R": "msh_dalab_axe"})

    # =======================================================================================================
    # 5. `trade` — Span & Blakhed Tunnel-Road Steelyard Trader (`open_torso=True` #5!)
    # =======================================================================================================
    p_d5_cap = P("dlb_turq_bead", 0.03, [
        B("bottom", 0.0, 0.03, "solid", "dlb_terracotta"),
        B("top", 0.0, 0.24, "beads", "dlb_cream", "dlb_turq_bead", 0.03),
    ], fabric="beads.glass")
    d5_h = _dlb_compile(
        f"dlb_{sex}_trade_cap", "Span Caravan Turquoise & Terracotta Glass-Bead Cap", "head",
        [_tag_pbr(_spherical_skull_dome(f"dlb_{sex}_trade_cap", p_d5_cap, f_brow=0.64, f_low=-0.08),
                  pattern="dalab/mosaic", pat_albedo_mix=0.48)],
        covers_hair=True,
    )

    p_d5_harl = P("dlb_terracotta", 0.04, [
        B("top", 0.0, 0.02, "solid", "dlb_turq_bead"),
        B("bottom", 0.0, 0.02, "solid", "dlb_solar_gold"),
    ], fabric="cloth.brocade.damask")
    d5_t_pts: List[Part] = []
    if sex == "f":
        d5_t_pts.append(_tag_pbr(_dlb_breast_band(f"dlb_{sex}_trade_bband", p_d5_harl),
                                 pattern="dalab/checker-harlequin", pat_albedo_mix=0.55))
    d5_yoke = _tag_pbr(_dlb_solar_yoke_collar(f"dlb_{sex}_trade_pectoral", p_turq, d5_t_pts, include_bare_skin=True, width=0.116, drop=0.082),
                       pattern="dalab/checker-harlequin", pat_albedo_mix=0.58)
    d5_sash = _tag_pbr(_dlb_sun_sash(f"dlb_{sex}_trade_sash", p_d5_harl, [*d5_t_pts, d5_yoke], width=0.072),
                       pattern="dalab/checker-harlequin", pat_albedo_mix=0.62)
    d5_blt = _proud_belt(f"dlb_{sex}_trade_belt", core.WAIST - 0.038, core.WAIST + 0.024, p_copper, [*d5_t_pts, d5_yoke, d5_sash], include_bare_skin=True)
    d5_arms = _dlb_armbands(f"dlb_{sex}_trade_tabard", p_turq, f=0.48)
    d5_t_pts.extend([d5_yoke, d5_sash, d5_blt, *d5_arms])
    d5_t = _dlb_compile(f"dlb_{sex}_trade_tabard", "Blakhed Toll-Factor Harlequin Sun-Pectoral & Turquoise Sash", "torso",
                        d5_t_pts, open_torso=True)

    d5_g = _dlb_compile(
        f"dlb_{sex}_trade_cuffs", "Brass-Scale & Turquoise Tally-Factor Cuffs", "gloves",
        _tag_pbr(_dlb_cuffs_or_bracers(f"dlb_{sex}_trade_cuffs", p_turq, trim_paint=p_gold, f0=0.54, f1=0.93),
                 pattern="dalab/mosaic", pat_albedo_mix=0.45),
    )

    d5_l = _dlb_compile(
        f"dlb_{sex}_trade_trousers", "Tailored Cream & Harlequin-Cuffed Caravan Trousers", "legs",
        _tag_pbr(_dlb_trousers(f"dlb_{sex}_trade_trousers", P("dlb_cream", 0.04, [
            B("bottom", 0.0, 0.06, "dlb_harlequin", "dlb_terracotta", "dlb_turq_bead", 0.06),
        ], fabric="cloth.ramie.stepped"), cuff=core.ANKLE + 0.10), pattern="dalab/checker-harlequin", pat_albedo_mix=0.38),
        legged=True,
    )

    d5_f = _dlb_compile(
        f"dlb_{sex}_trade_sandals", "Tunnel-Road Laced Heel-Guarded Trader Sandals", "feet",
        sandal(f"dlb_{sex}_trade_sandals", p_earth, P("dlb_terracotta", 0.04, fabric="leather.polished"), guard=True, laces=3, strap_paint2=p_turq),
    )

    d5_pad, d5_pm = _dorsal_pad(f"dlb_{sex}_trade_pack", p_earth, size=(0.19, 0.044, 0.24), host_torso=d5_t_pts)
    d5_coffer, _ = _dorsal_box(f"dlb_{sex}_trade_coffer", d5_pm, 0.01, 0.0, 0.17, 0.23, 0.10,
                               _tag_pbr(P("dlb_terracotta", 0.04, fabric="leather.cuir_bouilli"), pattern="dalab/checker-harlequin", pat_albedo_mix=0.58))
    d5_b = _dlb_compile(f"dlb_{sex}_trade_pack", "Span Caravan Copper-Bound Sample Coffer", "back", _lock_dorsal([*d5_pad, d5_coffer]))

    _reg("trade", d5_h, d5_t, d5_g, d5_l, d5_f, d5_b,
         {"R": "msh_dalab_falx", "L": "dalab_trader_steelyard_tablet"})

    # =======================================================================================================
    # 6. `boulder_sling_levy` — Blade & Span Canyon-Pillar Fustibalus Slinger (`open_torso=True` #6!)
    # =======================================================================================================
    d6_helm = pf.forged_galea(
        f"dlb_{sex}_sling_cap", P("dlb_terracotta", 0.05, fabric="leather.cuir_bouilli"), p_copper,
        cheek_guards=False, neck_guard=True, brow_peak=True, brow_f=0.64,
    )
    _tag_pbr(d6_helm[0], pattern="dalab/mural-soldiers", pat_albedo_mix=0.45)
    d6_h = _dlb_compile(f"dlb_{sex}_sling_cap", "Blade Arcology Boiled-Hide & Copper Watch Casque", "head", d6_helm, covers_hair=True)

    d6_t_pts: List[Part] = []
    if sex == "f":
        d6_t_pts.append(_tag_pbr(_dlb_breast_band(f"dlb_{sex}_sling_bband", P("dlb_terracotta", 0.05, fabric="leather.cuir_bouilli")),
                                 pattern="dalab/mural-soldiers", pat_albedo_mix=0.42))
    d6_s1 = _tag_pbr(_dlb_sun_sash(f"dlb_{sex}_sling_baldric1", P("dlb_terracotta", 0.05, fabric="leather.cuir_bouilli"),
                                   d6_t_pts, high_angle=math.pi * 0.45, width=0.060),
                     pattern="dalab/mural-soldiers", pat_albedo_mix=0.48)
    d6_s2 = _dlb_sun_sash(f"dlb_{sex}_sling_baldric2", p_copper, [*d6_t_pts, d6_s1], high_angle=-math.pi * 0.45, width=0.044)
    d6_blt = _proud_belt(f"dlb_{sex}_sling_belt", core.WAIST - 0.036, core.WAIST + 0.022, p_copper, [*d6_t_pts, d6_s1, d6_s2], include_bare_skin=True)
    d6_t_pts.extend([d6_s1, d6_s2, d6_blt])
    d6_t = _dlb_compile(f"dlb_{sex}_sling_harness", "Canyon-Pillar Sun-Basking Sling-Pouch Baldric", "torso", d6_t_pts, open_torso=True)

    d6_g = _dlb_compile(
        f"dlb_{sex}_sling_bracers", "Fustibalus Whip-Cord & Copper Forearm Guards", "gloves",
        _dlb_cuffs_or_bracers(f"dlb_{sex}_sling_bracers", P("dlb_terracotta", 0.05, fabric="leather.cuir_bouilli"),
                              trim_paint=p_copper, f0=0.46, f1=0.93),
    )

    d6_l = _dlb_compile(
        f"dlb_{sex}_sling_kilt", "Mural-Soldiers Stepped Frontier Levy Kilt", "legs",
        [_tag_pbr(_dlb_kilt(f"dlb_{sex}_sling_kilt", P("dlb_cream", 0.05, [
            B("bottom", 0.0, 0.08, "dlb_mural_soldiers", "dlb_terracotta", "dlb_char_slate", 0.08),
        ], fabric="cloth.ramie.stepped"), core.KNEE + 0.02), pattern="dalab/mural-soldiers", pat_albedo_mix=0.52)],
        legged=False,
    )

    d6_f = _dlb_compile(
        f"dlb_{sex}_sling_boots", "Pillar-Stair Laced Crag Sandals", "feet",
        sandal(f"dlb_{sex}_sling_boots", p_earth, P("dlb_char_slate", 0.05, fabric="leather.cuir_bouilli"), guard=True, laces=3, strap_paint2=p_copper),
    )

    d6_pad, d6_pm = _dorsal_pad(f"dlb_{sex}_sling_pannier", p_earth, size=(0.19, 0.042, 0.22), host_torso=d6_t_pts)
    d6_bag, _ = _dorsal_box(f"dlb_{sex}_sling_stone_bag", d6_pm, 0.0, 0.0, 0.17, 0.21, 0.095,
                            P("dlb_andesite_grey", 0.05, fabric="leather.cuir_bouilli"))
    d6_b = _dlb_compile(f"dlb_{sex}_sling_pannier", "Dressed-Andesite Sling-Boulder Hopper", "back", _lock_dorsal([*d6_pad, d6_bag]))

    _reg("boulder_sling_levy", d6_h, d6_t, d6_g, d6_l, d6_f, d6_b, {"R": "msh_dalab_boulder_staff_sling"})

    # =======================================================================================================
    # 7. `tiwanaku_spear_warden` — Stepped Tiwanaku Monolith & Embassy Spear Warden (`open_torso=True` #7!)
    # =======================================================================================================
    d7_helm = pf.forged_galea(
        f"dlb_{sex}_warden_helm", p_bronze, p_gold,
        crest_paint=P("dlb_turq_bead", 0.03, [B("top", 0.0, 0.03, "solid", "dlb_holy_red")], fabric="plumage.feathers.raptor"),
        cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True, brow_f=0.64,
    )
    _tag_pbr(d7_helm[0], pattern="dalab/god-eye-tiwanaku", pat_albedo_mix=0.46)
    d7_h = _dlb_compile(f"dlb_{sex}_warden_helm", "Tiwanaku Stepped-Bronze & Turquoise-Crested Warden Helm", "head", d7_helm, covers_hair=True)

    d7_t_pts: List[Part] = []
    if sex == "f":
        d7_t_pts.append(_tag_pbr(_dlb_breast_band(f"dlb_{sex}_warden_bband", p_bronze),
                                 pattern="dalab/god-eye-tiwanaku", pat_albedo_mix=0.52))
    d7_yoke = _tag_pbr(_dlb_solar_yoke_collar(f"dlb_{sex}_warden_pectoral", p_bronze, d7_t_pts, include_bare_skin=True, width=0.118, drop=0.088),
                       pattern="dalab/god-eye-tiwanaku", pat_albedo_mix=0.62)
    d7_pld = _tag_pbr(pf.forged_pauldrons(f"dlb_{sex}_warden_pauld", p_bronze, trim_paint=p_gold, lames=3, haute_piece=False),
                      pattern="dalab/relief-tile-teal", pat_albedo_mix=0.38)
    d7_blt = _tag_pbr(_proud_belt(f"dlb_{sex}_warden_belt", core.WAIST - 0.038, core.WAIST + 0.024, p_bronze, [*d7_t_pts, d7_yoke], include_bare_skin=True),
                      pattern="dalab/god-eye-tiwanaku", pat_albedo_mix=0.55)
    d7_eye = _flush_eye_of_dalab(f"dlb_{sex}_warden_eye", [d7_yoke], core.TOP - 0.048, size=0.056)
    d7_t_pts.extend([d7_yoke, *d7_pld, d7_blt, *d7_eye])
    d7_t = _dlb_compile(f"dlb_{sex}_warden_pectoral", "Tiwanaku Solar-Eye Bronze Sun-Basking Pectoral & Pauldrons", "torso",
                        d7_t_pts, open_torso=True)

    d7_g = _dlb_compile(
        f"dlb_{sex}_warden_vambraces", "Embassy-Gate Stepped Bronze & Teal Vambraces", "gloves",
        _tag_pbr(_dlb_cuffs_or_bracers(f"dlb_{sex}_warden_vambraces", p_bronze, trim_paint=p_gold, solid_plate=True),
                 pattern="dalab/relief-tile-teal", pat_albedo_mix=0.38),
    )

    d7_l_pts = pf.forged_pteruges_skirt(
        f"dlb_{sex}_warden_kilt",
        P("dlb_turq_bead", 0.04, fabric="leather.pteruges.studded"),
        P("dlb_cream", 0.04, fabric="cloth.ramie.stepped"),
        metal_trim_paint=p_bronze, with_tassets=True, tasset_paint=p_bronze,
    )
    d7_l = _dlb_compile(f"dlb_{sex}_warden_kilt", "Tiwanaku Boiled-Hide & Bronze-Tasset Spear Kilt", "legs", d7_l_pts, legged=False)

    d7_f = _dlb_compile(
        f"dlb_{sex}_warden_greaves", "Monolith Warden Bronze Shin-Greaves & Boots", "feet",
        pf.forged_greaves_and_sabatons(f"dlb_{sex}_warden_greaves", p_bronze, trim_paint=p_gold, boot_leather_paint=p_earth, sabatons=False),
    )

    d7_cp = _tag_pbr(_dorsal_mound_mantle(f"dlb_{sex}_warden_cape", core.KNEE - 0.04,
                                          P("dlb_turq_bead", 0.04, [B("bottom", 0.0, 0.08, "solid", "dlb_holy_red")], fabric="cloth.ramie.stepped"),
                                          host_torso=d7_t_pts),
                     pattern="dalab/mural-eye-god", pat_albedo_mix=0.52)
    d7_b = _dlb_compile(f"dlb_{sex}_warden_cape", "Embassy Quarter Eye-God Mural Half-Cloak", "back", [d7_cp])

    _reg("tiwanaku_spear_warden", d7_h, d7_t, d7_g, d7_l, d7_f, d7_b,
         {"R": "msh_dalab_spear", "L": "dalab_tiwanaku_eye_shield"})

    # =======================================================================================================
    # 8. `rhomphaia_mound_guard` — Ring-Earthwork Copper-Repousse Rhomphaia Guard (`open_torso=True` #8!)
    # =======================================================================================================
    d8_helm = pf.forged_galea(
        f"dlb_{sex}_guard_helm", p_copper, p_gold,
        crest_paint=P("dlb_holy_red", 0.03, [B("top", 0.0, 0.03, "solid", "dlb_solar_gold")], fabric="plumage.feathers.raptor"),
        transverse=True, cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True, brow_f=0.64,
    )
    _tag_pbr(d8_helm[0], pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.56)
    d8_h = _dlb_compile(f"dlb_{sex}_guard_helm", "Ring-Earthwork Repousse-Copper & Holy-Red Crested Helm", "head", d8_helm, covers_hair=True)

    d8_t_pts: List[Part] = []
    if sex == "f":
        d8_t_pts.append(_tag_pbr(_dlb_breast_band(f"dlb_{sex}_guard_bband", p_copper),
                                 pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.58))
    d8_yoke = _tag_pbr(_dlb_solar_yoke_collar(f"dlb_{sex}_guard_gorget", p_copper, d8_t_pts, include_bare_skin=True, width=0.120, drop=0.092),
                       pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.66)
    d8_sash = _tag_pbr(_dlb_sun_sash(f"dlb_{sex}_guard_baldric", P("dlb_holy_red", 0.03, [
        B("top", 0.0, 0.02, "solid", "dlb_solar_gold"), B("bottom", 0.0, 0.02, "solid", "dlb_solar_gold"),
    ], fabric="cloth.brocade.damask"), [*d8_t_pts, d8_yoke], width=0.068),
                       pattern="dalab/relief-tile-red", pat_albedo_mix=0.50)
    d8_pld = _tag_pbr(pf.forged_pauldrons(f"dlb_{sex}_guard_pauld", p_copper, trim_paint=p_gold, lames=4, haute_piece=True),
                      pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.54)
    d8_blt = _tag_pbr(_proud_belt(f"dlb_{sex}_guard_belt", core.WAIST - 0.040, core.WAIST + 0.026, p_copper, [*d8_t_pts, d8_yoke, d8_sash], include_bare_skin=True),
                      pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.58)
    d8_t_pts.extend([d8_yoke, d8_sash, *d8_pld, d8_blt])
    d8_t = _dlb_compile(f"dlb_{sex}_guard_harness", "Cahokian Copper-Repousse Sun-Basking Guard Gorget & Baldric", "torso",
                        d8_t_pts, open_torso=True)

    d8_g = _dlb_compile(
        f"dlb_{sex}_guard_gauntlets", "Repousse-Copper Two-Handed Rhomphaia Gauntlets", "gloves",
        _tag_pbr(pf.forged_plate_gauntlets(f"dlb_{sex}_guard_gauntlets", p_copper, p_gold, finger_paint=p_earth, couter=True),
                 pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.50),
    )

    d8_l_pts = pf.forged_pteruges_skirt(
        f"dlb_{sex}_guard_tassets",
        P("dlb_holy_red", 0.04, fabric="leather.pteruges.studded"),
        P("dlb_cream", 0.04, fabric="cloth.ramie.stepped"),
        metal_trim_paint=p_gold, with_tassets=True, tasset_paint=p_copper,
    )
    d8_l = _dlb_compile(f"dlb_{sex}_guard_tassets", "Holy-Red Temple-Ring Pteruges & Copper-Repousse Tassets", "legs", d8_l_pts, legged=False)

    d8_f = _dlb_compile(
        f"dlb_{sex}_guard_greaves", "Repousse-Copper & Gold Mound-Guard Greaves", "feet",
        pf.forged_greaves_and_sabatons(f"dlb_{sex}_guard_greaves", p_copper, trim_paint=p_gold, boot_leather_paint=p_earth),
    )

    d8_cp = _tag_pbr(_dorsal_mound_mantle(f"dlb_{sex}_guard_cloak", core.KNEE - 0.02,
                                          P("dlb_holy_red", 0.03, [B("bottom", 0.0, 0.08, "solid", "dlb_solar_gold")], fabric="cloth.brocade.damask"),
                                          host_torso=d8_t_pts),
                     pattern="dalab/mural-soldiers", pat_albedo_mix=0.50)
    d8_b = _dlb_compile(f"dlb_{sex}_guard_cloak", "High-Mound Holy-Red & Gold Rhomphaia Mantle", "back", [d8_cp])

    _reg("rhomphaia_mound_guard", d8_h, d8_t, d8_g, d8_l, d8_f, d8_b, {"R": "msh_dalab_rhomphaia"})

    # =======================================================================================================
    # 9. `skinchanger_sica_agent` — Nocturnal Gene-Acquisition Skinchanger Infiltrator (SEALED `armor.biogel.vat`!)
    # =======================================================================================================
    d9_h = _dlb_compile(
        f"dlb_{sex}_skinchanger_helm", "Skinchanger Sealed Biogel & Godteal Night-Optic Visor Helm", "head",
        _tag_pbr(_outside_in_biogel_visor_helm(f"dlb_{sex}_skinchanger_helm", p_biogel_d, p_biogel_d,
                                               P("dlb_godteal", 0.02, fabric="glass.moonglass.leaded"), lit=True),
                 pattern="dalab/checker-harlequin", pat_albedo_mix=0.25),
        covers_hair=True, covers_face=True,
    )

    d9_cuir, d9_ov_fn = pf.forged_cuirass(
        f"dlb_{sex}_skinchanger_corselet", p_biogel_d, trim_paint=p_copper, style="ancient_hex", plackart=False, rivets=False,
    )
    _tag_pbr(d9_cuir, pattern="dalab/checker-harlequin", pat_albedo_mix=0.28)
    d9_slv = _dlb_sleeves(f"dlb_{sex}_skinchanger_corselet", P("dlb_char_slate", 0.03, fabric="cloth.cryo.elastomer"), f_end=0.86, rows=14)
    _pre_expand_trunk_for_sleeves(d9_cuir, d9_slv)
    d9_ov = d9_ov_fn(d9_cuir)
    d9_sash = _tag_pbr(_dlb_sun_sash(f"dlb_{sex}_skinchanger_harness", P("dlb_char_slate", 0.04, fabric="leather.polished"),
                                     [d9_cuir], include_bare_skin=False, width=0.052),
                       pattern="dalab/relief-tile-teal", pat_albedo_mix=0.35)
    d9_blt = _proud_belt(f"dlb_{sex}_skinchanger_belt", core.WAIST - 0.040, core.WAIST + 0.022, p_copper, [d9_cuir, d9_sash], include_bare_skin=False)
    d9_t = _dlb_compile(f"dlb_{sex}_skinchanger_corselet", "Sealed Nocturnal Biogel-Vat & Copper Skinchanger Corselet", "torso",
                        [d9_cuir, *d9_slv, *d9_ov, d9_sash, d9_blt], open_torso=False)

    d9_g = _dlb_compile(
        f"dlb_{sex}_skinchanger_gloves", "Silent Biogel-Elastomer Gene-Thief Gauntlets", "gloves",
        pf.forged_plate_gauntlets(f"dlb_{sex}_skinchanger_gloves", p_biogel_d, p_copper, finger_paint=p_biogel_d, couter=False),
    )

    d9_l = _dlb_compile(
        f"dlb_{sex}_skinchanger_trews", "Night-Camo Elastomer & Lizard-Hide Stalking Trousers", "legs",
        _tag_pbr(_dlb_trousers(f"dlb_{sex}_skinchanger_trews", P("dlb_char_slate", 0.03, fabric="cloth.cryo.elastomer"), bag=0.004),
                 pattern="dalab/checker-harlequin", pat_albedo_mix=0.24),
        legged=True,
    )

    d9_f = _dlb_compile(
        f"dlb_{sex}_skinchanger_boots", "Soft-Soled Nocturnal Infiltrator Boots", "feet",
        boots(f"dlb_{sex}_skinchanger_boots", p_biogel_d, P("dlb_char_slate", 0.04, fabric="leather.polished"), top=0.38, cuff_paint=p_copper),
    )

    d9_pad, d9_pm = _dorsal_pad(f"dlb_{sex}_skinchanger_rig", p_biogel_d, size=(0.18, 0.040, 0.22), host_torso=[d9_cuir])
    d9_vials, _ = _dorsal_box(f"dlb_{sex}_skinchanger_cryopack", d9_pm, 0.03, 0.0, 0.15, 0.16, 0.085, p_biogel_d)
    d9_glow, _ = _mount_blob_on_pad(f"dlb_{sex}_skinchanger_cell", d9_pm, -0.07, 0.0, (0.095, 0.075, 0.085),
                                    _tag_pbr(P("dlb_godteal", 0.02, fabric="glass.moonglass.leaded"), emissive="#24B6A6", emissive_energy=1.8),
                                    sink=0.0030)
    d9_b = _dlb_compile(f"dlb_{sex}_skinchanger_rig", "Field Tissue-Sample Cryo-Canister Pack", "back",
                        _lock_dorsal([*d9_pad, d9_vials, d9_glow]))

    _reg("skinchanger_sica_agent", d9_h, d9_t, d9_g, d9_l, d9_f, d9_b,
         {"R": "msh_dalab_sica_dagger", "L": "msh_dalab_sica_sheath"})

    # =======================================================================================================
    # 10. `solar_eye_high_priest` — Mound Temple High Priest of the Solar Eye (White + Holy-Red + Gold Mitre!)
    # =======================================================================================================
    d10_h = _dlb_compile(
        f"dlb_{sex}_priest_mitre", "Golden Rayed Mitre of the Eye & Sun-Halo Fan", "head",
        _mitre_of_the_solar_eye(f"dlb_{sex}_priest_mitre", sex, lit_eye=True),
        covers_hair=True,
    )

    p_d10_robe = P("dlb_white_holy", 0.03, [
        B("top", 0.0, 0.02, "solid", "dlb_solar_gold"),
        B("bottom", 0.0, 0.05, "dlb_mural_priests", "dlb_holy_red", "dlb_solar_gold", 0.06),
    ], [PN(0.45, 0.55, "solid", "dlb_holy_red", "dlb_holy_red")], fabric="cloth.silk.slub")
    d10_tr = torso_tube(f"dlb_{sex}_priest_robe_tr", core.TOP - 0.004, core.WAIST - 0.046, 0.024, p_d10_robe, n=50, rows=19)
    d10_col = stand_collar(f"dlb_{sex}_priest_col", p_gold, high=0.034)
    d10_slv = _tag_pbr(_dlb_sleeves(f"dlb_{sex}_priest_robe", p_d10_robe, f_end=0.80, rows=13),
                       pattern="dalab/mural-priests", pat_albedo_mix=0.35)
    _pre_expand_trunk_for_sleeves(d10_tr, d10_slv)
    d10_pec = _tag_pbr(_dlb_solar_yoke_collar(f"dlb_{sex}_priest_pectoral", p_gold, [d10_tr], include_bare_skin=False, width=0.118, drop=0.090),
                       pattern="dalab/god-eye-tiwanaku", pat_albedo_mix=0.52)
    d10_blt = _proud_belt(f"dlb_{sex}_priest_sash", core.WAIST - 0.040, core.WAIST + 0.026,
                          P("dlb_holy_red", 0.03, [B("top", 0.0, 0.015, "solid", "dlb_solar_gold")], fabric="cloth.silk.golden_cable"),
                          [d10_tr], include_bare_skin=False)
    d10_eye = _flush_eye_of_dalab(f"dlb_{sex}_priest_chest_eye", [d10_tr, d10_pec], 0.58 * core.TOP + 0.42 * core.WAIST, size=0.068, lit=True)
    d10_t = _dlb_compile(f"dlb_{sex}_priest_robe", "White & Holy-Red Temple Tunic, Solar Pectoral & Eye of Dalab", "torso",
                         [d10_tr, d10_col, *d10_slv, d10_pec, d10_blt, *d10_eye], open_torso=False)

    d10_g = _dlb_compile(
        f"dlb_{sex}_priest_cuffs", "Gilt Prompt-Litany & Holy-Red Liturgical Cuffs", "gloves",
        _tag_pbr(_dlb_cuffs_or_bracers(f"dlb_{sex}_priest_cuffs", p_gold, trim_paint=P("dlb_holy_red", 0.03, fabric="cloth.silk.golden_cable"),
                                       f0=0.54, f1=0.94),
                 pattern="dalab/mural-priests", pat_albedo_mix=0.42),
    )

    p_d10_sk = P("dlb_white_holy", 0.03, [
        B("bottom", 0.0, 0.12, "dlb_mural_priests", "dlb_holy_red", "dlb_solar_gold", 0.10),
    ], fabric="cloth.silk.slub")
    d10_l = _dlb_compile(
        f"dlb_{sex}_priest_skirt", "Ankle-Length White & Holy-Red Mural-Priests Temple Skirt", "legs",
        [_tag_pbr(_dlb_kilt(f"dlb_{sex}_priest_skirt", p_d10_sk, core.ANKLE + 0.05, flare=0.12, rows=22),
                  pattern="dalab/mural-priests", pat_albedo_mix=0.46)],
        legged=False,
    )

    d10_f = _dlb_compile(
        f"dlb_{sex}_priest_sandals", "White & Gilt Mound-Sanctuary Temple Sandals", "feet",
        sandal(f"dlb_{sex}_priest_sandals", p_gold, P("dlb_white_holy", 0.03, fabric="leather.polished"),
               guard=True, laces=4, strap_paint2=P("dlb_holy_red", 0.03, fabric="leather.polished")),
    )

    d10_cp = _tag_pbr(_dorsal_mound_mantle(f"dlb_{sex}_priest_mantle", core.ANKLE + 0.08,
                                           P("dlb_white_holy", 0.03, [B("bottom", 0.0, 0.10, "solid", "dlb_holy_red")], fabric="cloth.silk.golden_cable"),
                                           host_torso=[d10_tr, d10_pec], span=0.54),
                      pattern="dalab/mural-eye-god", pat_albedo_mix=0.48)
    d10_b = _dlb_compile(f"dlb_{sex}_priest_mantle", "Sanctuary of the Eye White, Gold & Holy-Red Hierophant Mantle", "back", [d10_cp])

    _reg("solar_eye_high_priest", d10_h, d10_t, d10_g, d10_l, d10_f, d10_b,
         {"R": "dalab_solar_eye_staff"}, extra={"type": "important_npc"})

    # =======================================================================================================
    # 11. `noble` — Megalithic Mound-Lord & Span Arena Champion (`open_torso=True` #9: royal sun-basking panoply!)
    # =======================================================================================================
    d11_h = _dlb_compile(
        f"dlb_{sex}_noble_crown", "Megalithic Mound-Lord Stepped Gold & Godteal Solar Crown", "head",
        _tag_pbr(_tiwanaku_stepped_diadem(f"dlb_{sex}_noble_crown", p_gold, p_gold, with_eye=True),
                 pattern="dalab/god-eye-tiwanaku", pat_albedo_mix=0.58),
        covers_hair=False,
    )

    d11_t_pts: List[Part] = []
    if sex == "f":
        d11_t_pts.append(_tag_pbr(_dlb_breast_band(f"dlb_{sex}_noble_bband", p_gold),
                                  pattern="dalab/god-eye-tiwanaku", pat_albedo_mix=0.55))
    d11_yoke = _tag_pbr(_dlb_solar_yoke_collar(f"dlb_{sex}_noble_pectoral", p_gold, d11_t_pts, include_bare_skin=True, width=0.120, drop=0.092, scallop=0.06),
                        pattern="dalab/god-eye-tiwanaku", pat_albedo_mix=0.64)
    d11_sash = _tag_pbr(_dlb_sun_sash(f"dlb_{sex}_noble_sash", P("dlb_holy_red", 0.03, [
        B("top", 0.0, 0.02, "solid", "dlb_solar_gold"), B("bottom", 0.0, 0.02, "solid", "dlb_solar_gold"),
    ], fabric="cloth.silk.golden_cable"), [*d11_t_pts, d11_yoke], width=0.076),
                        pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.50)
    d11_pld = _tag_pbr(pf.forged_pauldrons(f"dlb_{sex}_noble_pauld", p_gold, trim_paint=p_copper, lames=3, haute_piece=False),
                       pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.52)
    d11_blt = _tag_pbr(_proud_belt(f"dlb_{sex}_noble_girdle", core.WAIST - 0.040, core.WAIST + 0.026, p_gold, [*d11_t_pts, d11_yoke, d11_sash], include_bare_skin=True),
                       pattern="dalab/god-eye-tiwanaku", pat_albedo_mix=0.58)
    d11_eye = _flush_eye_of_dalab(f"dlb_{sex}_noble_eye", [d11_yoke, d11_sash], core.TOP - 0.050, size=0.062, lit=True)
    d11_t_pts.extend([d11_yoke, d11_sash, *d11_pld, d11_blt, *d11_eye])
    d11_t = _dlb_compile(f"dlb_{sex}_noble_pectoral", "Mound-Lord Gilt Tiwanaku Sun-Basking Pectoral & Span Champion Sash", "torso",
                         d11_t_pts, open_torso=True)

    d11_g = _dlb_compile(
        f"dlb_{sex}_noble_vambraces", "Span Arena Gilt-Bronze & Copper-Repousse Vambraces", "gloves",
        _tag_pbr(_dlb_cuffs_or_bracers(f"dlb_{sex}_noble_vambraces", p_gold, trim_paint=p_copper, solid_plate=True),
                 pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.52),
    )

    d11_l_pts = pf.forged_pteruges_skirt(
        f"dlb_{sex}_noble_kilt",
        P("dlb_andesite_grey", 0.04, fabric="cloth.brocade.damask"),
        P("dlb_holy_red", 0.03, fabric="cloth.silk.golden_cable"),
        metal_trim_paint=p_gold, with_tassets=True, tasset_paint=p_gold,
    )
    d11_l = _dlb_compile(f"dlb_{sex}_noble_kilt", "Megalithic Grey-Silk & Gilt-Tasset Noble War-Kilt", "legs", d11_l_pts, legged=False)

    d11_f = _dlb_compile(
        f"dlb_{sex}_noble_greaves", "Gilt-Bronze & Turquoise Mound-Lord Greaves & Sabatons", "feet",
        pf.forged_greaves_and_sabatons(f"dlb_{sex}_noble_greaves", p_gold, trim_paint=p_copper, boot_leather_paint=p_earth, sabatons=True),
    )

    d11_cp = _tag_pbr(_dorsal_mound_mantle(f"dlb_{sex}_noble_mantle", core.ANKLE + 0.08,
                                           P("dlb_andesite_grey", 0.03, [B("bottom", 0.0, 0.10, "solid", "dlb_solar_gold")], fabric="cloth.silk.golden_cable"),
                                           host_torso=d11_t_pts, span=0.54),
                      pattern="dalab/god-eye-tiwanaku", pat_albedo_mix=0.54)
    d11_b = _dlb_compile(f"dlb_{sex}_noble_mantle", "Megalithic Noble Stepped Solar-Eye State Mantle", "back", [d11_cp])

    _reg("noble", d11_h, d11_t, d11_g, d11_l, d11_f, d11_b,
         {"R": "msh_dalab_rhomphaia_breaker", "L": "dalab_tiwanaku_eye_shield"},
         extra={"type": "important_npc"})

    # =======================================================================================================
    # 12. `arch_biologist` — Arch-Biologist of the Lab Dome & Hall of Reformation (SEALED `armor.biogel.vat` + Copper!)
    # =======================================================================================================
    d12_h = _dlb_compile(
        f"dlb_{sex}_archon_helm", "Lab-Dome White-Ceramic, Gold & Godteal Cyclopean Biologist Helm", "head",
        _tag_pbr(_outside_in_biogel_visor_helm(f"dlb_{sex}_archon_helm", p_biogel_w, p_gold,
                                               P("dlb_godteal", 0.02, fabric="glass.moonglass.leaded"), lit=True),
                 pattern="dalab/god-eye-tiwanaku", pat_albedo_mix=0.36),
        covers_hair=True, covers_face=True,
    )

    d12_cuir, d12_ov_fn = pf.forged_cuirass(
        f"dlb_{sex}_archon_corselet", p_biogel_w, trim_paint=p_gold, style="ancient_hex", plackart=True, rivets=True,
    )
    _tag_pbr(d12_cuir, pattern="dalab/relief-tile-teal", pat_albedo_mix=0.35)
    d12_slv = _tag_pbr(_dlb_sleeves(f"dlb_{sex}_archon_corselet", P("dlb_white_holy", 0.02, fabric="armor.biogel.vat"), f_end=0.86, rows=14),
                       pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.28)
    _pre_expand_trunk_for_sleeves(d12_cuir, d12_slv)
    d12_ov = _tag_pbr(d12_ov_fn(d12_cuir), pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.48)
    d12_gor = _tag_pbr(pf.forged_gorget(f"dlb_{sex}_archon_gorget", p_gold, p_copper, [d12_cuir], width=0.120, drop=0.092),
                       pattern="dalab/god-eye-tiwanaku", pat_albedo_mix=0.56)
    d12_pld = _tag_pbr(pf.forged_pauldrons(f"dlb_{sex}_archon_pauld", p_biogel_w, trim_paint=p_gold, lames=4, haute_piece=True),
                       pattern="dalab/cahokia-copper-repousse", pat_albedo_mix=0.42)
    d12_eye = _flush_eye_of_dalab(f"dlb_{sex}_archon_eye", [d12_cuir, *d12_gor], 0.58 * core.TOP + 0.42 * core.WAIST, size=0.068, lit=True)
    d12_t = _dlb_compile(f"dlb_{sex}_archon_corselet", "Hall of Reformation Sealed Biogel-Vat, Gold & Copper-Repousse Corselet", "torso",
                         [d12_cuir, *d12_slv, *d12_ov, *d12_gor, *d12_pld, *d12_eye], open_torso=False)

    d12_g = _dlb_compile(
        f"dlb_{sex}_archon_gauntlets", "Arch-Biologist Sterile White-Biogel & Gilt Surgical Gauntlets", "gloves",
        pf.forged_plate_gauntlets(f"dlb_{sex}_archon_gauntlets", p_biogel_w, p_gold, finger_paint=p_biogel_w, couter=True),
    )

    d12_l = _dlb_compile(
        f"dlb_{sex}_archon_trousers", "Lab-Dome Sealed Biogel & Holy-Red Trim Trousers", "legs",
        _tag_pbr(_dlb_trousers(f"dlb_{sex}_archon_trousers", P("dlb_biogel_white", 0.02, [
            B("bottom", 0.0, 0.05, "solid", "dlb_holy_red"),
        ], fabric="armor.biogel.vat"), bag=0.005), pattern="dalab/relief-tile-teal", pat_albedo_mix=0.28),
        legged=True,
    )

    d12_f = _dlb_compile(
        f"dlb_{sex}_archon_boots", "Arch-Biologist Laced Golden & Biogel Lab-Dome Boots", "feet",
        pf.forged_greaves_and_sabatons(f"dlb_{sex}_archon_boots", p_biogel_w, trim_paint=p_gold, boot_leather_paint=p_gold),
    )

    d12_pad, d12_pm = _dorsal_pad(f"dlb_{sex}_archon_vatpack", p_biogel_w, size=(0.20, 0.044, 0.24), host_torso=[d12_cuir])
    d12_vat, _ = _dorsal_box(f"dlb_{sex}_archon_biovat", d12_pm, 0.03, 0.0, 0.17, 0.17, 0.095, p_biogel_w)
    d12_core, _ = _mount_blob_on_pad(f"dlb_{sex}_archon_godteal_vat", d12_pm, -0.075, 0.0, (0.11, 0.080, 0.090),
                                     _tag_pbr(P("dlb_godteal", 0.02, fabric="glass.moonglass.leaded"), emissive="#24B6A6", emissive_energy=2.2),
                                     sink=0.0030)
    d12_b = _dlb_compile(f"dlb_{sex}_archon_vatpack", "Sunken-Shrine Godteal Gene-Culture Vat Backpack", "back",
                         _lock_dorsal([*d12_pad, d12_vat, d12_core]))

    _reg("arch_biologist", d12_h, d12_t, d12_g, d12_l, d12_f, d12_b,
         {"R": "dalab_gene_splicer_lancet", "L": "dalab_specimen_cryo_caddy"},
         extra={"hair": None, "beard": None, "type": "important_npc"})

    return items, outfits


def _build_people_entry(male_outfits: Dict[str, Any], female_outfits: Dict[str, Any]) -> Dict[str, Any]:
    return {
        "id": "dalabites",
        "aliases": ["dalab"],
        "name": "Dalabites · Mound-Builders of Dalab",
        "godot_native": True,
        "note": (
            "Photosynthetic green-skinned mound-builders of Dalab, Daranch, Span, and Ledge (LORE.md §6.1): Cahokian "
            "copper-repousse monumentality + Tiwanaku Solar-Eye monoliths + Moebius clean-line bio-engineering across "
            "12 symmetric M+F 1K PBR tiers (9 open-torso sun-basking tiers + sealed biogel-vat Arch-Biologist & "
            "nocturnal Skinchanger corselets and white/gold/holyred Solar-Eye High-Priest vestments)."
        ),
        "scale": 1.0,
        "ancestry": {
            "african":   [0.20, 0.50],
            "asian":     [0.20, 0.50],
            "caucasian": [0.20, 0.40],
        },
        "skin": ["#9cae78", "#7f9a5c", "#647f46", "#4c6436"],
        "hair": ["#1a1712", "#2b2618", "#3c3420", "#24301c"],
        "eyes": ["#2a1a10", "#3b2414", "#6e5a2e", "#7a6a1a"],
        "grey": 0.60,
        "beard": 0.25,
        "styles": {
            "male": [
                "hair_meso_01_cropped_fringe_cap",
                "hair_s5_02_compact_martial_bun",
                "braid01",
                "fourstrandbraid",
                "ponytail01",
                "long01",
                "hair_cf_04_parted_twin_back_braids",
            ],
            "female": [
                "hair_meso_01_cropped_fringe_cap",
                "hair_f1_03_twin_shoulder_braids",
                "hair_f1_05_braided_low_chignon",
                "hair_cf_04_parted_twin_back_braids",
                "elvs_braid_bun",
                "elvs_double_mh_braid",
                "braid01",
                "fourstrandbraid",
            ],
        },
        "tiers": DALABITES_TIERS,
        "tier_labels": DALABITES_TIER_LABELS,
        "outfits": {
            "male": male_outfits,
            "female": female_outfits,
        },
    }


def main() -> None:
    t0 = time.perf_counter()

    # Verify all 17 canonical `dalab_*` & `msh_dalab_*` props exist in `godot/data/characters/props.json`
    core_props_data = json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))
    core_prop_ids = {p["id"]: p for p in (core_props_data["props"] if isinstance(core_props_data, dict) else core_props_data)}
    for req_p in REQUIRED_DALAB_PROPS:
        assert req_p in core_prop_ids, f"Missing required Dalabite prop in props.json: {req_p}"

    with dalabites_motif_scope():
        print("[dalabites_native] Compiling 72 mpfb_male Dalabite garments (12 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items, male_outfits = build_dalabites_for_sex("m")

        print("[dalabites_native] Compiling 72 mpfb_female Dalabite garments (12 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items, female_outfits = build_dalabites_for_sex("f")

    people_entry = _build_people_entry(male_outfits, female_outfits)
    tier_sum = round(sum(float(w) for _, w in people_entry["tiers"]), 6)
    assert abs(tier_sum - 1.0) < 1e-6, f"Dalabite tier shares sum to {tier_sum} != 1.0!"
    assert all(w > 0.0 for _, w in people_entry["tiers"]), "All 12 Dalabite tiers have positive crowd share!"
    assert len(male_items) == 72 and len(female_items) == 72, f"Expected 72M+72F, got {len(male_items)}M+{len(female_items)}F!"
    assert len(people_entry["hair"]) >= 1, "hair hex array must never be empty!"

    # Verify all 17 `dalab_*` & `msh_dalab_*` props are wired across outfits and all slots match
    wired_props = set()
    for sex_key, id_map in (("male", {it["id"]: it for it in male_items}), ("female", {it["id"]: it for it in female_items})):
        open_torso_cnt = 0
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid]["slot"] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
                assert gid.startswith("dlb_"), f"Garment ID {gid} must start with 'dlb_'!"
            t_it = id_map[outf["torso"]]
            if t_it.get("open_torso"):
                open_torso_cnt += 1
                assert "Human.nipple" not in (t_it.get("hide_parts") or []), f"{t_it['id']} open_torso must NOT hide Human.nipple!"
            for hk in ("R", "L"):
                if hk in outf.get("hold", {}):
                    pid = outf["hold"][hk]
                    assert pid in core_prop_ids, f"Unknown prop {pid} in {sex_key}.{tid}"
                    assert core_prop_ids[pid].get("hand", hk) == hk, f"Hand mismatch for {pid}: expected {core_prop_ids[pid].get('hand')}, got {hk}"
                    wired_props.add(pid)
        assert open_torso_cnt >= 8, f"Expected majority open_torso sun-basking tiers for {sex_key}, got {open_torso_cnt}!"

    missing_wired = set(REQUIRED_DALAB_PROPS) - wired_props
    assert not missing_wired, f"Unwired Dalabite props: {sorted(missing_wired)}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="dalabites",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
