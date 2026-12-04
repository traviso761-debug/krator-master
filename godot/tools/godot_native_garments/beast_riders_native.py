"""Godot-Native Beast Riders (*Tł'aai Confederacy & Loyalist Land-Crab Tribe*) Wardrobe Kit (`beast_riders_native.py`).

Builds the complete 100% Godot-native v2 `beast_riders` cultural wardrobe directly into `godot/data/characters/`:
  - 12 symmetric M+F tiers x 6 slots = 144 rigged 1K PBR + `UV2`-beveled garments (`72` `mpfb_male` + `72` `mpfb_female`
    `brn_{m,f}_*.{glb,gshapes.bin}`)
  - Isolated culture manifest (`godot/tools/godot_native_garments/out/beast_riders_manifest.json`)
  - Zero files written or touched inside `core/charactermodels/`!

Canonical Tribes & Ecology (`LORE.md` §6.6):
  - `Mav's Refuge` (300–480 m hypertree canopy city, 1.9 atm, 33 °C), `Girder` (30-storey rusted frame-tower ruin),
    `Pinnacle Rock` (red sandstone mesa & flyer roost stacks), `Talon` (quetzal / wingclaw / nightwing flyers),
    `Longcrawler` (far-ranging overland caravan clan), & the **Iziz-loyalist littoral Land-Crab Tribe**.
  - Aesthetic synthesis: Mongol/Scythian crossover `deel` & Pazyryk appliquéd felt + Apache/Lakota hairpipe bone
    breastplates, quillwork yokes, animal-totem plaque belts, emerald quetzal-saurian lamellar, & crimson
    land-crab carapace lacquer (`core/materials/patterns/beast-riders/*`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/beast_riders_native.py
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
PROPS_JSON = GODOT_DIR / "data" / "characters" / "props.json"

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
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame, frame
from garments.paint import P, B, PN, C, COTTON, WOOL, leathery
from garments.types.torso import torso_tube, stand_collar, collar_disc, band
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, crown_band, brim, crest, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette
from garments.types import armor as garmor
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
# 1. BEAST RIDERS (`beast_riders`) PALETTE & ALL 21 ON-DISK PATTERNS (`core/materials/patterns/beast-riders/*`)
# ===========================================================================================================
BRN_PALETTE_HEX = {
    "brn_canopy_moss":    "#2e5233",
    "brn_quetzal_emerald":"#1d7a58",
    "brn_quetzal_teal":   "#19636b",
    "brn_claw_jade":      "#388e52",
    "brn_tapa_ecru":      "#d8ccb4",
    "brn_spider_silk":    "#e8e0cf",
    "brn_buckskin":       "#a67846",
    "brn_smoked_hide":    "#69482a",
    "brn_ironwood":       "#3b2618",
    "brn_liana_bark":     "#4e3824",
    "brn_quill_red":      "#b23224",
    "brn_quill_ochre":    "#d88c28",
    "brn_quill_turq":     "#2c8c99",
    "brn_pazyryk_crimson":"#8d2224",
    "brn_pazyryk_felt":   "#dfd4be",
    "brn_pazyryk_gold":   "#d69e36",
    "brn_sabercat_amber": "#c88232",
    "brn_sabercat_dark":  "#261c16",
    "brn_hairpipe_bone":  "#ded5c0",
    "brn_horn_dark":      "#2f2822",
    "brn_crab_crimson":   "#9e1e1c",
    "brn_crab_vermilion": "#c93824",
    "brn_crab_dark":      "#3b1212",
    "brn_girder_rust":    "#7a3c22",
    "brn_salvage_bronze": "#b07c38",
    "brn_gilt_bronze":    "#dca842",
    "brn_sandstone_red":  "#a8462c",
}

BRN_PATTERNS = {
    "brn_awning":       "beast-riders/awning",
    "brn_bone_inlay":   "beast-riders/bone-inlay",
    "brn_claw_tap":     "beast-riders/claw-tapestry",
    "brn_cloth_1":      "beast-riders/cloth-1",
    "brn_cloth_2":      "beast-riders/cloth-2",
    "brn_cloth_3":      "beast-riders/cloth-3",
    "brn_cloth_4":      "beast-riders/cloth-4",
    "brn_cloth_5":      "beast-riders/cloth-5",
    "brn_cloth_6":      "beast-riders/cloth-6",
    "brn_crab_lacquer": "beast-riders/crab-carapace-lacquer",
    "brn_emblem":       "beast-riders/emblem",
    "brn_hairpipe":     "beast-riders/hairpipe-bone-breastplate",
    "brn_quillwork":    "beast-riders/lakota-quillwork-yoke",
    "brn_pennant":      "beast-riders/pennant",
    "brn_plaque":       "beast-riders/plaque",
    "brn_quetzal_lam":  "beast-riders/quetzal-saurian-lamellar",
    "brn_saddle":       "beast-riders/saddle",
    "brn_pazyryk":      "beast-riders/scythian-pazyryk-felt",
    "brn_sabercat":     "beast-riders/tiger-sabercat-pelt",
    "brn_totem":        "beast-riders/totem",
    "brn_trim":         "beast-riders/trim",
}
_BRN_MOTIF_CACHE: Dict[str, np.ndarray] = {}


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
        rgh = np.full((size, size), 0.72, dtype=np.float32)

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


def verify_brn_patterns() -> None:
    for k, rel in BRN_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 1024:
            raise FileNotFoundError(f"Missing Beast Riders pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_brn_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.24) -> np.ndarray:
    if key not in _BRN_MOTIF_CACHE:
        rel = BRN_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _BRN_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _BRN_MOTIF_CACHE[key]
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
def beast_riders_motif_scope():
    verify_brn_patterns()
    register_palette(BRN_PALETTE_HEX)
    orig_motif = paint_mod.motif
    orig_pat_loader = _compiler.load_pattern_pbr
    orig_lib_loader = _compiler.load_library_pbr

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in BRN_PATTERNS:
            return _sample_brn_motif(base, w, h, fg, bg, aspect=aspect)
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
    for pt in _flat([parts_or_part]):
        cur = dict(getattr(pt, "pbr", None) or {})
        cur.update(pbr_kwargs)
        pt.pbr = cur
    return parts_or_part


def _solidify_preserve_fabric(
    name: str,
    Q_outer: np.ndarray,
    paint: Dict[str, Any],
    ref_origin: Any = None,
    thick: float = 0.0042,
    rim_lip: float = 0.0018,
    rigid_joint: Optional[str] = None,
    role: Optional[str] = None,
    side: Optional[str] = None,
    no_conform: bool = False,
) -> Part:
    """Solidify an open curved plate while strictly preserving non-steel fabrics (`leather.chitin.carapace`, etc.)."""
    pt = pf.solidify_plate_grid(
        name, Q_outer, paint, ref_origin=ref_origin, thick=thick, rim_lip=rim_lip,
        rigid_joint=rigid_joint, role=role, side=side, no_conform=no_conform,
    )
    if isinstance(paint, dict):
        pt.paint = dict(paint)
    return pt


def _skull_bowl_preserve_fabric(
    name: str,
    paint: Dict[str, Any],
    f_brow: float = 0.63,
    f_low: float = -0.09,
    ease: float = 0.0178,
    rows: int = 18,
    n: int = 42,
    medial_comb: float = 0.0030,
) -> Part:
    pt = pf.forged_skull_bowl(name, paint, f_brow=f_brow, f_low=f_low, ease=ease, rows=rows, n=n, medial_comb=medial_comb)
    if isinstance(paint, dict):
        pt.paint = dict(paint)
    return pt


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


def _brn_sleeves(gid: str, paint: Any, ease: float = 0.015, ease_end: float = 0.0078, f_end: float = 0.84, rows: int = 14, n: int = 28) -> List[Part]:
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


def _proud_sash(name: str, paint: Any, host_parts: Any, width: float = 0.056, high: float = math.pi * 0.45, clearance: float = 0.0098) -> Part:
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.015, width, 0.032, paint, high=high, rows=7, n=64)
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
    p_ctr = np.array([tx, y_front - 0.0042, float(z_pos)], dtype=np.float64)
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=16, thick=0.011)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _brn_cuff_wraps(gid: str, paint: Any, f0: float = 0.48, f1: float = 0.95, add_bangles: bool = False, bangle_paint: Any = None) -> List[Part]:
    out = []
    for side in (L, R):
        c28 = sleeve(f"{gid}_cuff_{side[0]}", side, paint, f0=f0, f1=f1,
                     ease=0.0086, flare=0.003, rows=9, n=28)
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
            for kb, fb in enumerate((0.66, 0.84)):
                bg = sleeve(f"{gid}_bangle{kb}_{side[0]}", side, bangle_paint, f0=fb - 0.04, f1=fb + 0.04,
                            ease=0.0165, flare=0.001, rows=4, n=28)
                bg.role = "cuff"
                bg.side = side[0]
                out.append(bg)
    return out


def _brn_sealed_gloves(gid: str, cuff_paint: Any, hand_paint: Any, finger_paint: Any = None, f0: float = 0.44, ease: float = 0.0155) -> List[Part]:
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


def _brn_trousers(gid: str, paint: Any, ease: float = 0.012, ease_end: float = 0.0078, bag: float = 0.006, cuff: Optional[float] = None) -> List[Part]:
    cuff_use = (core.ANKLE + 0.026) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _brn_boots(
    gid: str,
    sole_paint: Any,
    shaft_paint: Any,
    cuff_paint: Any = None,
    top: float = 0.34,
    ease_top: float = 0.0090,
    upturned_scroll_paint: Any = None,
) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=ease_top, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], -0.0015)

    if upturned_scroll_paint is not None:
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
                curl = tube(f"{gid}_toe_scroll_{s_tag}", curl_pts, [0.011, 0.009, 0.007, 0.004],
                            upturned_scroll_paint, n=8, rigid_joint=s_full + "ToeBase")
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


def _nose_safe_quetzal_visor(name: str, paint: Dict[str, Any], f_top: float = 0.66, f_bot: float = -0.05) -> Part:
    """Outside-in raycast Quetzal-beak lamellar face-visor (`>= +19 mm` nose clearance, solidified with preserved fabric)."""
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    R_v, C_v = 13, 25
    Q = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-0.46 * math.pi, 0.46 * math.pi, C_v)
    for ri in range(R_v):
        vf = ri / float(R_v - 1)
        f_cur = f_top * (1.0 - vf) + f_bot * vf
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            h_hit = (0.30 - float(t_in)) if t_in is not None else None
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.195) else 0.118
            beak = 0.020 * math.sin(min(1.0, max(0.0, (vf - 0.14) / 0.68)) * math.pi) * (max(0.0, math.cos(az)) ** 3.4)
            Q[ri, cj] = c_ax + d_r * (r_skin + 0.0195 + beak)
    hc = a + up * (0.50 * h_span)
    return _solidify_preserve_fabric(name, Q, paint, ref_origin=hc, thick=0.0040, rim_lip=0.0016, rigid_joint="Head")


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


def _brn_compile(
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
        pt.pbr = pbr_d
    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture="beast_riders",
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
# 3. ALL 12 SYMMETRIC M+F BEAST RIDERS TIERS (`72` MALE + `72` FEMALE = `144` GARMENTS)
# ===========================================================================================================
BEAST_RIDERS_TIERS = [
    ["peasant",                  0.14],
    ["mav_bough_gatherer",       0.11],
    ["girder_ruin_rigger",       0.10],
    ["trade",                    0.10],
    ["talon_skyray_handler",     0.09],
    ["amazon",                   0.09],
    ["stalker",                  0.09],
    ["lancer",                   0.08],
    ["land_crab_loyalist_heavy", 0.07],
    ["bai_saltlick_shaman",      0.05],
    ["cataphract",               0.04],
    ["noble",                    0.04],
]

BEAST_RIDERS_TIER_LABELS = {
    "peasant":                  "Mav's Refuge Canopy Tribesfolk",
    "mav_bough_gatherer":       "Mav's Refuge Highbough Silk & Sap Gatherer",
    "girder_ruin_rigger":       "Girder Rusted-Tower Liana Rigger",
    "trade":                    "Longcrawler Clan Caravan Rider",
    "talon_skyray_handler":     "Talon & Pinnacle Rock Sky-Ray Handler",
    "amazon":                   "Hyperjungle Sabercat-Pelt Huntress",
    "stalker":                  "Canopy Dragline & Blowgun Stalker",
    "lancer":                   "Raptor & Threehorn Saddle Lancer",
    "land_crab_loyalist_heavy": "Iziz-Loyalist Land-Crab Carapace Marine",
    "bai_saltlick_shaman":      "Deep-Root & Bai Saltlick Totem Shaman",
    "cataphract":               "Quetzal-Noyan Saurian-Lamellar Sky-Cataphract",
    "noble":                    "Mav's Crown Confederacy Council Chief",
}


def build_beast_riders_for_sex(sex: str) -> List[Dict[str, Any]]:
    """Build all 72 `brn_{m|f}_*` pieces across all 12 Beast Rider tiers for the currently loaded `BODY_ID`."""
    entries: List[Dict[str, Any]] = []
    a_h, b_h, up_h, bk_h, lf_h, _, _, _, _, _ = head_landmarks_exact()
    fwd_h = -bk_h
    rgt_h = -lf_h

    p_bronze    = P("brn_salvage_bronze", 0.03, fabric="metal.bronze")
    p_gilt      = P("brn_gilt_bronze", 0.02, fabric="metal.gold")
    p_bone      = P("brn_hairpipe_bone", 0.04, [PN(0.0, 1.0, "brn_bone_inlay", "brn_smoked_hide", "brn_hairpipe_bone", 0.16)] if False else [],
                    [PN(0.0, 1.0, "brn_bone_inlay", "brn_smoked_hide", "brn_hairpipe_bone", 0.18)], fabric="armor.osteoderm.scute")
    p_buckskin  = leathery(P("brn_buckskin", 0.05, fabric="leather.buckskin"))
    p_smoked    = leathery(P("brn_smoked_hide", 0.05, fabric="leather.cuir_bouilli"))
    p_saddle    = leathery(P("brn_smoked_hide", 0.04, [], [PN(0.0, 1.0, "brn_saddle", "brn_buckskin", "brn_smoked_hide", 0.18)], fabric="leather.polished"))
    p_totem_blt = leathery(P("brn_smoked_hide", 0.04, [], [PN(0.0, 1.0, "brn_totem", "brn_pazyryk_gold", "brn_smoked_hide", 0.22)], fabric="leather.cuir_bouilli"))
    p_plaque_b  = P("brn_salvage_bronze", 0.03, [], [PN(0.0, 1.0, "brn_plaque", "brn_gilt_bronze", "brn_salvage_bronze", 0.20)], fabric="metal.bronze")

    # =======================================================================================================
    # TIER 1: `peasant` (0.14) — Mav's Refuge Canopy Tribesfolk
    # =======================================================================================================
    p_t1_hb = P("brn_quill_red", 0.03, [], [PN(0.0, 1.0, "brn_trim", "brn_quill_ochre", "brn_quill_red", 0.20)], fabric=WOOL)
    t1_band = crown_band(f"brn_{sex}_peasant_hb_ring", p_t1_hb, f0=0.64, f1=0.77, ease=0.017, flare=0.003, rows=5, n=40)
    _tag_pbr(t1_band, pattern="beast-riders/trim", pat_albedo_mix=0.62)
    p_raptor_f = P("brn_quetzal_emerald", 0.03, fabric="plumage.feathers.raptor")
    f_anch = t1_band.P[2, 8].copy()
    t1_feath = horn(f"brn_{sex}_peasant_hb_feather", [f_anch, f_anch + up_h * 0.065 + bk_h * 0.030, f_anch + up_h * 0.125 + bk_h * 0.075],
                    0.012, 0.003, p_raptor_f, n=8, rows=7, rigid_joint="Head")
    entries.append(_brn_compile(f"brn_{sex}_peasant_headband", "Mav's Refuge Beaded Claw-Trim Headband", "head",
                                [t1_band, t1_feath], covers_hair=False, covers_face=False))

    p_t1_shirt = P("brn_tapa_ecru", 0.05, [
        B("bottom", 0.0, 0.16, "brn_trim", "brn_quill_red", "brn_tapa_ecru", 0.20),
    ], [PN(0.18, 0.90, "brn_cloth_1", "brn_canopy_moss", "brn_tapa_ecru", 0.22)], fabric="cloth.bark.tapa")
    p_t1_yoke = P("brn_quill_red", 0.04, [], [PN(0.0, 1.0, "brn_quillwork", "brn_quill_turq", "brn_quill_red", 0.18)], fabric="beads.glass")
    t1_tr = torso_tube(f"brn_{sex}_peasant_shirt_tr", core.CROTCH - 0.055, core.TOP - 0.005, ease=0.020,
                       paint=p_t1_shirt, n=48, hang_from=core.WAIST - 0.02, flare=0.032, rows=18)
    _tag_pbr(t1_tr, pattern="beast-riders/cloth-1", pat_albedo_mix=0.55)
    t1_slv = _brn_sleeves(f"brn_{sex}_peasant_shirt", p_t1_shirt, f_end=0.80)
    _tag_pbr(t1_slv, pattern="beast-riders/cloth-1", pat_albedo_mix=0.45)
    _pre_expand_trunk_for_sleeves(t1_tr, t1_slv)
    t1_yoke = _proud_shawl(f"brn_{sex}_peasant_yoke", 0.105, p_t1_yoke, [t1_tr], drop=0.082)
    _tag_pbr(t1_yoke, pattern="beast-riders/lakota-quillwork-yoke", pat_albedo_mix=0.72)
    t1_belt = _proud_belt(f"brn_{sex}_peasant_belt", core.WAIST - 0.036, core.WAIST + 0.024, p_totem_blt, [t1_tr, t1_yoke])
    _tag_pbr(t1_belt, pattern="beast-riders/totem", pat_albedo_mix=0.62)
    t1_bkl = _centerline_disc(f"brn_{sex}_peasant_bkl", float(t1_belt.P[:, :, 2].mean()), 0.022, p_bone, [t1_belt])
    entries.append(_brn_compile(f"brn_{sex}_peasant_shirt", "Canopy Tapa-Linen Tunic & Quillwork Yoke", "torso",
                                [t1_tr, stand_collar(f"brn_{sex}_peasant_col", p_t1_hb, high=0.024), *t1_slv, t1_yoke, t1_belt, t1_bkl]))

    t1_glv = _brn_cuff_wraps(f"brn_{sex}_peasant_wraps", p_t1_hb, f0=0.52, f1=0.94)
    _tag_pbr(t1_glv, pattern="beast-riders/trim", pat_albedo_mix=0.58)
    entries.append(_brn_compile(f"brn_{sex}_peasant_wraps", "Liana & Beaded Buckskin Wrist-Wraps", "gloves", t1_glv))

    p_t1_trw = P("brn_canopy_moss", 0.05, [], [PN(0.0, 1.0, "brn_cloth_2", "brn_quill_ochre", "brn_canopy_moss", 0.22)], fabric="cloth.weave.twill")
    t1_legs = _brn_trousers(f"brn_{sex}_peasant_trousers", p_t1_trw)
    _tag_pbr(t1_legs, pattern="beast-riders/cloth-2", pat_albedo_mix=0.56)
    entries.append(_brn_compile(f"brn_{sex}_peasant_trousers", "Woven Canopy Riding Trousers", "legs", t1_legs, legged=True))

    t1_ft = _brn_boots(f"brn_{sex}_peasant_moccasins", p_smoked, p_buckskin, cuff_paint=p_t1_yoke, top=0.28)
    _tag_pbr(t1_ft, pattern="beast-riders/lakota-quillwork-yoke", pat_albedo_mix=0.35)
    entries.append(_brn_compile(f"brn_{sex}_peasant_moccasins", "Beaded Buckskin Canopy Moccasins", "feet", t1_ft))

    p_t1_bsk = P("brn_buckskin", 0.05, [], [PN(0.0, 1.0, "brn_awning", "brn_liana_bark", "brn_buckskin", 0.20)], fabric="straw.plaited")
    t1_pad, t1_pm = _dorsal_pad(f"brn_{sex}_peasant_bsk", p_buckskin, size=(0.18, 0.040, 0.22), host_torso=[t1_tr])
    t1_box, t1_bc = _dorsal_box(f"brn_{sex}_peasant_creel", t1_pm, 0.0, 0.0, 0.19, 0.24, 0.11, p_t1_bsk)
    _tag_pbr(t1_box, pattern="beast-riders/awning", pat_albedo_mix=0.55)
    t1_rope, _ = _mount_blob_on_pad(f"brn_{sex}_peasant_rope", t1_pm, 0.11, 0.0, (0.14, 0.07, 0.06), p_saddle, sink=0.004)
    entries.append(_brn_compile(f"brn_{sex}_peasant_sap_basket", "Plaited Baobab-Bark Gathering Basket", "back",
                                _lock_dorsal([*t1_pad, t1_box, t1_rope])))

    # =======================================================================================================
    # TIER 2: `mav_bough_gatherer` (0.11) — Mav's Refuge Highbough Silk & Sap Gatherer
    # =======================================================================================================
    p_t2_hat = P("brn_pazyryk_felt", 0.04, [], [PN(0.0, 1.0, "brn_awning", "brn_claw_jade", "brn_pazyryk_felt", 0.20)], fabric="straw.plaited")
    t2_dome = _spherical_skull_dome(f"brn_{sex}_bough_dome", p_t2_hat, f_brow=0.65, f_low=0.28, ease=0.0175, crown_lift=0.017)
    t2_brim = brim(f"brn_{sex}_bough_brim", 0.66, 0.068, p_t2_hat, ease=0.019, rows=5, n=42, droop=0.012)
    t2_hband = crown_band(f"brn_{sex}_bough_hband", p_t1_yoke, f0=0.65, f1=0.74, ease=0.021, flare=0.002, rows=4, n=42)
    _tag_pbr([t2_dome, t2_brim], pattern="beast-riders/awning", pat_albedo_mix=0.58)
    entries.append(_brn_compile(f"brn_{sex}_bough_sun_brim", "Highbough Woven Canopy Sun-Brim Hat", "head",
                                [t2_dome, t2_brim, t2_hband], covers_hair=True, covers_face=False))

    p_t2_silk = P("brn_spider_silk", 0.03, [
        B("bottom", 0.0, 0.18, "brn_trim", "brn_quetzal_emerald", "brn_spider_silk", 0.20),
    ], [PN(0.15, 0.92, "brn_cloth_3", "brn_quetzal_teal", "brn_spider_silk", 0.22)], fabric="cloth.silk.spider")
    t2_tr = torso_tube(f"brn_{sex}_bough_tunic_tr", core.CROTCH - 0.085, core.TOP - 0.005, ease=0.022,
                       paint=p_t2_silk, n=48, hang_from=core.WAIST - 0.02, flare=0.045, rows=20)
    _tag_pbr(t2_tr, pattern="beast-riders/cloth-3", pat_albedo_mix=0.58)
    t2_slv = _brn_sleeves(f"brn_{sex}_bough_tunic", p_t2_silk, f_end=0.84)
    _tag_pbr(t2_slv, pattern="beast-riders/cloth-3", pat_albedo_mix=0.48)
    _pre_expand_trunk_for_sleeves(t2_tr, t2_slv)
    t2_shawl = _proud_shawl(f"brn_{sex}_bough_yoke", 0.110, p_t1_yoke, [t2_tr], drop=0.085)
    _tag_pbr(t2_shawl, pattern="beast-riders/lakota-quillwork-yoke", pat_albedo_mix=0.72)
    t2_sash = _proud_sash(f"brn_{sex}_bough_baldric", p_saddle, [t2_tr, t2_shawl], width=0.052)
    _tag_pbr(t2_sash, pattern="beast-riders/saddle", pat_albedo_mix=0.55)
    t2_belt = _proud_belt(f"brn_{sex}_bough_belt", core.WAIST - 0.038, core.WAIST + 0.024, p_saddle, [t2_tr, t2_shawl, t2_sash])
    t2_bkl = _centerline_disc(f"brn_{sex}_bough_bkl", float(t2_belt.P[:, :, 2].mean()), 0.022, p_plaque_b, [t2_belt])
    entries.append(_brn_compile(f"brn_{sex}_bough_silk_tunic", "Spider-Loft Silk Tunic & Quillwork Yoke", "torso",
                                [t2_tr, stand_collar(f"brn_{sex}_bough_col", p_t1_yoke, high=0.026), *t2_slv, t2_shawl, t2_sash, t2_belt, t2_bkl]))

    t2_glv = _brn_cuff_wraps(f"brn_{sex}_bough_grip_cuffs", p_bone, f0=0.46, f1=0.94, add_bangles=True, bangle_paint=p_bronze)
    _tag_pbr(t2_glv[0:2], pattern="beast-riders/bone-inlay", pat_albedo_mix=0.64)
    entries.append(_brn_compile(f"brn_{sex}_bough_grip_cuffs", "Bone-Inlay & Sap-Waxed Climbing Cuffs", "gloves", t2_glv))

    p_t2_leg = P("brn_quetzal_teal", 0.04, [], [PN(0.0, 1.0, "brn_cloth_4", "brn_spider_silk", "brn_quetzal_teal", 0.22)], fabric="cloth.weave.twill")
    t2_legs = _brn_trousers(f"brn_{sex}_bough_leggings", p_t2_leg)
    _tag_pbr(t2_legs, pattern="beast-riders/cloth-4", pat_albedo_mix=0.58)
    entries.append(_brn_compile(f"brn_{sex}_bough_leggings", "Spider-Silk & Twill Highbough Leggings", "legs", t2_legs, legged=True))

    t2_ft = _brn_boots(f"brn_{sex}_bough_climb_boots", p_smoked, p_saddle, cuff_paint=p_t1_hb, top=0.35)
    _tag_pbr(t2_ft, pattern="beast-riders/saddle", pat_albedo_mix=0.45)
    entries.append(_brn_compile(f"brn_{sex}_bough_climb_boots", "Liana-Laced Highbough Climbing Boots", "feet", t2_ft))

    t2_pad, t2_pm = _dorsal_pad(f"brn_{sex}_bough_spools", p_saddle, size=(0.19, 0.042, 0.23), host_torso=[t2_tr])
    sp_l, _ = _mount_blob_on_pad(f"brn_{sex}_bough_spool_l", t2_pm, 0.04, -0.055, (0.085, 0.095, 0.16), p_t2_silk)
    sp_r, _ = _mount_blob_on_pad(f"brn_{sex}_bough_spool_r", t2_pm, 0.04, 0.055, (0.085, 0.095, 0.16), p_t2_silk)
    grd, _ = _mount_blob_on_pad(f"brn_{sex}_bough_gourd", t2_pm, -0.08, 0.0, (0.12, 0.085, 0.095), p_bone)
    entries.append(_brn_compile(f"brn_{sex}_bough_silk_spools", "Spider-Silk Dragline Spools & Resin Gourd", "back",
                                _lock_dorsal([*t2_pad, sp_l, sp_r, grd])))

    # =======================================================================================================
    # TIER 3: `girder_ruin_rigger` (0.10) — Girder Rusted-Tower Liana Rigger
    # =======================================================================================================
    p_t3_cap = leathery(P("brn_girder_rust", 0.05, [], [PN(0.0, 1.0, "brn_plaque", "brn_salvage_bronze", "brn_girder_rust", 0.22)], fabric="leather.cuir_bouilli"))
    t3_dome = _spherical_skull_dome(f"brn_{sex}_girder_cap_dome", p_t3_cap, f_brow=0.64, f_low=-0.06, ease=0.0178, crown_lift=0.018)
    t3_rib = crown_band(f"brn_{sex}_girder_cap_rib", p_plaque_b, f0=0.63, f1=0.71, ease=0.021, flare=0.004, rows=4, n=40)
    _tag_pbr(t3_dome, pattern="beast-riders/plaque", pat_albedo_mix=0.52)
    entries.append(_brn_compile(f"brn_{sex}_girder_rigger_cap", "Girder Riveted Leather & Bronze Rigger Cap", "head",
                                [t3_dome, t3_rib], covers_hair=True, covers_face=False))

    p_t3_jrk = P("brn_girder_rust", 0.05, [
        B("bottom", 0.0, 0.16, "brn_trim", "brn_quill_ochre", "brn_girder_rust", 0.20),
    ], [PN(0.12, 0.90, "brn_cloth_5", "brn_quill_ochre", "brn_girder_rust", 0.24)], fabric="cloth.canvas.oiled")
    t3_tr = torso_tube(f"brn_{sex}_girder_jrk_tr", core.CROTCH - 0.065, core.TOP - 0.005, ease=0.022,
                       paint=p_t3_jrk, n=48, hang_from=core.WAIST - 0.02, flare=0.036, rows=19)
    _tag_pbr(t3_tr, pattern="beast-riders/cloth-5", pat_albedo_mix=0.58)
    t3_slv = _brn_sleeves(f"brn_{sex}_girder_jrk", p_t3_jrk, f_end=0.84)
    _tag_pbr(t3_slv, pattern="beast-riders/cloth-5", pat_albedo_mix=0.48)
    _pre_expand_trunk_for_sleeves(t3_tr, t3_slv)
    t3_yoke = _proud_shawl(f"brn_{sex}_girder_yoke", 0.108, p_smoked, [t3_tr], drop=0.084)
    t3_sash1 = _proud_sash(f"brn_{sex}_girder_sash1", p_saddle, [t3_tr, t3_yoke], width=0.050, high=math.pi * 0.45)
    t3_sash2 = _proud_sash(f"brn_{sex}_girder_sash2", p_saddle, [t3_tr, t3_yoke, t3_sash1], width=0.050, high=-math.pi * 0.45, clearance=0.0108)
    t3_belt = _proud_belt(f"brn_{sex}_girder_belt", core.WAIST - 0.040, core.WAIST + 0.026, p_totem_blt, [t3_tr, t3_yoke, t3_sash1, t3_sash2])
    _tag_pbr(t3_belt, pattern="beast-riders/totem", pat_albedo_mix=0.60)
    t3_bkl = _centerline_disc(f"brn_{sex}_girder_bkl", float(t3_belt.P[:, :, 2].mean()), 0.024, p_plaque_b, [t3_belt])
    entries.append(_brn_compile(f"brn_{sex}_girder_rigger_jerkin", "Girder Oiled-Canvas & Harness Rigger Jerkin", "torso",
                                [t3_tr, stand_collar(f"brn_{sex}_girder_col", p_smoked, high=0.028), *t3_slv, t3_yoke, t3_sash1, t3_sash2, t3_belt, t3_bkl]))

    p_t3_glv = leathery(P("brn_ironwood", 0.05, [], [PN(0.0, 1.0, "brn_bone_inlay", "brn_hairpipe_bone", "brn_ironwood", 0.18)], fabric="leather.foundry.pigskin"))
    t3_glv = _brn_sealed_gloves(f"brn_{sex}_girder_cable_gloves", p_t3_glv, p_smoked, f0=0.45)
    _tag_pbr(t3_glv, pattern="beast-riders/bone-inlay", pat_albedo_mix=0.45)
    entries.append(_brn_compile(f"brn_{sex}_girder_cable_gloves", "Pigskin & Bone-Splint Cable-Rigging Gloves", "gloves", t3_glv))

    t3_legs = _brn_trousers(f"brn_{sex}_girder_harness_trews", p_saddle)
    _tag_pbr(t3_legs, pattern="beast-riders/saddle", pat_albedo_mix=0.55)
    entries.append(_brn_compile(f"brn_{sex}_girder_harness_trews", "Saddle-Leather Tower Rigger Trews", "legs", t3_legs, legged=True))

    t3_ft = _brn_boots(f"brn_{sex}_girder_tower_boots", p_smoked, p_t3_cap, cuff_paint=p_plaque_b, top=0.38)
    _tag_pbr(t3_ft, pattern="beast-riders/plaque", pat_albedo_mix=0.42)
    entries.append(_brn_compile(f"brn_{sex}_girder_tower_boots", "Salvage-Shanked Tower Rigger Boots", "feet", t3_ft))

    t3_pad, t3_pm = _dorsal_pad(f"brn_{sex}_girder_pack", p_smoked, size=(0.20, 0.042, 0.24), host_torso=[t3_tr])
    t3_box, _ = _dorsal_box(f"brn_{sex}_girder_winch", t3_pm, 0.02, 0.0, 0.18, 0.22, 0.10, p_t3_jrk)
    t3_ply, _ = _mount_blob_on_pad(f"brn_{sex}_girder_pulley", t3_pm, -0.09, 0.0, (0.11, 0.09, 0.09), p_plaque_b)
    entries.append(_brn_compile(f"brn_{sex}_girder_pulley_pack", "Salvaged Bronze Pulley & Grapnel Pack", "back",
                                _lock_dorsal([*t3_pad, t3_box, t3_ply])))

    # =======================================================================================================
    # TIER 4: `trade` (0.10) — Longcrawler Clan Caravan Rider
    # =======================================================================================================
    p_t4_paz = P("brn_pazyryk_crimson", 0.04, [], [PN(0.0, 1.0, "brn_pazyryk", "brn_pazyryk_gold", "brn_pazyryk_crimson", 0.20)], fabric="cloth.felt.boiled")
    p_t4_fur = P("brn_sabercat_amber", 0.05, fabric="fur.sable.sheared")
    t4_dome = _spherical_skull_dome(f"brn_{sex}_trade_hat_dome", p_t4_paz, f_brow=0.68, f_low=0.22, ease=0.018, crown_lift=0.019)
    _tag_pbr(t4_dome, pattern="beast-riders/scythian-pazyryk-felt", pat_albedo_mix=0.68)
    t4_fband = crown_band(f"brn_{sex}_trade_hat_fur", p_t4_fur, f0=0.63, f1=0.76, ease=0.023, flare=0.008, rows=5, n=40)
    _tag_pbr(t4_fband, fur="trim")
    entries.append(_brn_compile(f"brn_{sex}_trade_hat", "Scythian-Mongol Fur-Brimmed Pazyryk Hat", "head",
                                [t4_dome, t4_fband], covers_hair=True, covers_face=False))

    p_t4_deel = P("brn_pazyryk_felt", 0.04, [
        B("bottom", 0.0, 0.22, "brn_pazyryk", "brn_pazyryk_crimson", "brn_pazyryk_felt", 0.18),
    ], [PN(0.20, 0.90, "brn_cloth_6", "brn_pazyryk_crimson", "brn_pazyryk_felt", 0.22)], fabric="cloth.felt.boiled")
    t4_tr = torso_tube(f"brn_{sex}_trade_deel_tr", core.KNEE - 0.025, core.TOP - 0.004, ease=0.024,
                       paint=p_t4_deel, n=48, hang_from=core.WAIST - 0.02, flare=0.064 if sex == "f" else 0.054, rows=22)
    _tag_pbr(t4_tr, pattern="beast-riders/cloth-6", pat_albedo_mix=0.58)
    t4_slv = _brn_sleeves(f"brn_{sex}_trade_deel", p_t4_deel, f_end=0.85)
    _tag_pbr(t4_slv, pattern="beast-riders/scythian-pazyryk-felt", pat_albedo_mix=0.52)
    _pre_expand_trunk_for_sleeves(t4_tr, t4_slv)
    t4_lapel = _proud_shawl(f"brn_{sex}_trade_lapel", 0.112, p_t4_paz, [t4_tr], drop=0.088)
    _tag_pbr(t4_lapel, pattern="beast-riders/scythian-pazyryk-felt", pat_albedo_mix=0.72)
    t4_belt = _proud_belt(f"brn_{sex}_trade_belt", core.WAIST - 0.042, core.WAIST + 0.026, p_totem_blt, [t4_tr, t4_lapel])
    _tag_pbr(t4_belt, pattern="beast-riders/totem", pat_albedo_mix=0.65)
    t4_bkl = _centerline_disc(f"brn_{sex}_trade_bkl", float(t4_belt.P[:, :, 2].mean()), 0.025, p_plaque_b, [t4_belt])
    entries.append(_brn_compile(f"brn_{sex}_trade_deel", "Longcrawler Pazyryk-Felt Crossover Deel", "torso",
                                [t4_tr, stand_collar(f"brn_{sex}_trade_col", p_t4_paz, high=0.028), *t4_slv, t4_lapel, t4_belt, t4_bkl]))

    t4_glv = _brn_cuff_wraps(f"brn_{sex}_trade_gauntlets", p_t4_paz, f0=0.48, f1=0.95, add_bangles=True, bangle_paint=p_plaque_b)
    _tag_pbr(t4_glv[0:2], pattern="beast-riders/trim", pat_albedo_mix=0.58)
    entries.append(_brn_compile(f"brn_{sex}_trade_gauntlets", "Pazyryk Felt & Bronze-Bangle Riding Cuffs", "gloves", t4_glv))

    t4_legs = _brn_trousers(f"brn_{sex}_trade_trousers", p_t4_deel)
    _tag_pbr(t4_legs, pattern="beast-riders/cloth-6", pat_albedo_mix=0.52)
    entries.append(_brn_compile(f"brn_{sex}_trade_trousers", "Caravan Wool & Felt Riding Trousers", "legs", t4_legs, legged=True))

    t4_ft = _brn_boots(f"brn_{sex}_trade_boots", p_smoked, p_saddle, cuff_paint=p_t4_paz, top=0.36, upturned_scroll_paint=p_t4_paz)
    _tag_pbr(t4_ft, pattern="beast-riders/saddle", pat_albedo_mix=0.50)
    entries.append(_brn_compile(f"brn_{sex}_trade_boots", "Upturned Mongol-Canopy Caravan Boots", "feet", t4_ft))

    t4_pad, t4_pm = _dorsal_pad(f"brn_{sex}_trade_sbag", p_saddle, size=(0.20, 0.042, 0.23), host_torso=[t4_tr])
    sb_l, _ = _dorsal_box(f"brn_{sex}_trade_bag_l", t4_pm, 0.0, -0.062, 0.095, 0.22, 0.10, p_t4_paz)
    sb_r, _ = _dorsal_box(f"brn_{sex}_trade_bag_r", t4_pm, 0.0, 0.062, 0.095, 0.22, 0.10, p_t4_paz)
    _tag_pbr([sb_l, sb_r], pattern="beast-riders/scythian-pazyryk-felt", pat_albedo_mix=0.68)
    entries.append(_brn_compile(f"brn_{sex}_trade_saddlebag", "Longcrawler Twin Pazyryk Felt Saddle-Packs", "back",
                                _lock_dorsal([*t4_pad, sb_l, sb_r])))

    # =======================================================================================================
    # TIER 5: `talon_skyray_handler` (0.09) — Talon & Pinnacle Rock Sky-Ray Handler
    # =======================================================================================================
    p_t5_lam = P("brn_quetzal_emerald", 0.04, [], [PN(0.0, 1.0, "brn_quetzal_lam", "brn_pazyryk_gold", "brn_quetzal_emerald", 0.20)], fabric="leather.reptile.scute")
    p_t5_emb = P("brn_sandstone_red", 0.04, [], [PN(0.0, 1.0, "brn_emblem", "brn_pazyryk_gold", "brn_sandstone_red", 0.20)], fabric="leather.cuir_bouilli")
    t5_bowl = _skull_bowl_preserve_fabric(f"brn_{sex}_talon_bowl", p_t5_emb, f_brow=0.63, f_low=-0.08, ease=0.0178)
    _tag_pbr(t5_bowl, pattern="beast-riders/emblem", pat_albedo_mix=0.58)
    t5_w_l = horn(f"brn_{sex}_talon_wing_l", [t5_bowl.P[5, 0], t5_bowl.P[5, 0] + rgt_h * 0.035 + bk_h * 0.055 + up_h * 0.045,
                                               t5_bowl.P[5, 0] + rgt_h * 0.050 + bk_h * 0.115 + up_h * 0.085],
                  0.016, 0.004, p_t5_lam, n=8, rows=7, rigid_joint="Head")
    t5_w_r = horn(f"brn_{sex}_talon_wing_r", [t5_bowl.P[5, 21], t5_bowl.P[5, 21] - rgt_h * 0.035 + bk_h * 0.055 + up_h * 0.045,
                                               t5_bowl.P[5, 21] - rgt_h * 0.050 + bk_h * 0.115 + up_h * 0.085],
                  0.016, 0.004, p_t5_lam, n=8, rows=7, rigid_joint="Head")
    entries.append(_brn_compile(f"brn_{sex}_talon_aviator_hood", "Pinnacle Rock Winged Flyer Helm", "head",
                                [t5_bowl, t5_w_l, t5_w_r], covers_hair=True, covers_face=False))

    p_t5_coat = P("brn_sandstone_red", 0.04, [
        B("bottom", 0.0, 0.20, "brn_trim", "brn_pazyryk_gold", "brn_sandstone_red", 0.20),
    ], [PN(0.18, 0.90, "brn_cloth_4", "brn_quetzal_emerald", "brn_sandstone_red", 0.22)], fabric="cloth.oiled")
    t5_tr = torso_tube(f"brn_{sex}_talon_coat_tr", core.CROTCH - 0.10, core.TOP - 0.004, ease=0.023,
                       paint=p_t5_coat, n=48, hang_from=core.WAIST - 0.02, flare=0.052, rows=21)
    _tag_pbr(t5_tr, pattern="beast-riders/cloth-4", pat_albedo_mix=0.55)
    t5_slv = _brn_sleeves(f"brn_{sex}_talon_coat", p_t5_coat, f_end=0.84)
    _pre_expand_trunk_for_sleeves(t5_tr, t5_slv)
    t5_gor = _proud_shawl(f"brn_{sex}_talon_yoke", 0.114, p_t5_lam, [t5_tr], drop=0.090)
    _tag_pbr(t5_gor, pattern="beast-riders/quetzal-saurian-lamellar", pat_albedo_mix=0.70)
    t5_sash = _proud_sash(f"brn_{sex}_talon_tether", p_bone, [t5_tr, t5_gor], width=0.052)
    _tag_pbr(t5_sash, pattern="beast-riders/bone-inlay", pat_albedo_mix=0.62)
    t5_belt = _proud_belt(f"brn_{sex}_talon_belt", core.WAIST - 0.040, core.WAIST + 0.025, p_saddle, [t5_tr, t5_gor, t5_sash])
    t5_bkl = _centerline_disc(f"brn_{sex}_talon_bkl", float(t5_belt.P[:, :, 2].mean()), 0.024, p_plaque_b, [t5_belt])
    entries.append(_brn_compile(f"brn_{sex}_talon_wind_coat", "Talon Saurian-Scale & Oiled Flyer Coat", "torso",
                                [t5_tr, stand_collar(f"brn_{sex}_talon_col", p_t5_lam, high=0.030), *t5_slv, t5_gor, t5_sash, t5_belt, t5_bkl]))

    t5_glv = _brn_sealed_gloves(f"brn_{sex}_talon_falconer_gloves", p_t5_lam, p_smoked, f0=0.40)
    _tag_pbr(t5_glv, pattern="beast-riders/quetzal-saurian-lamellar", pat_albedo_mix=0.58)
    entries.append(_brn_compile(f"brn_{sex}_talon_falconer_gloves", "Sky-Ray Perch Saurian-Scute Gauntlets", "gloves", t5_glv))

    p_t5_br = P("brn_buckskin", 0.04, [], [PN(0.0, 1.0, "brn_cloth_1", "brn_sandstone_red", "brn_buckskin", 0.20)], fabric="leather.buckskin")
    t5_legs = _brn_trousers(f"brn_{sex}_talon_riding_breeches", p_t5_br)
    _tag_pbr(t5_legs, pattern="beast-riders/cloth-1", pat_albedo_mix=0.48)
    entries.append(_brn_compile(f"brn_{sex}_talon_riding_breeches", "Windproof Buckskin Roost Breeches", "legs", t5_legs, legged=True))

    t5_ft = _brn_boots(f"brn_{sex}_talon_stirrup_boots", p_smoked, p_saddle, cuff_paint=p_bone, top=0.40)
    _tag_pbr(t5_ft, pattern="beast-riders/saddle", pat_albedo_mix=0.52)
    entries.append(_brn_compile(f"brn_{sex}_talon_stirrup_boots", "Hooked-Stirrup Flyer Roost Boots", "feet", t5_ft))

    p_t5_pen = P("brn_quetzal_emerald", 0.03, [], [PN(0.0, 1.0, "brn_pennant", "brn_pazyryk_gold", "brn_quetzal_emerald", 0.18)], fabric="cloth.silk")
    t5_pad, t5_pm = _dorsal_pad(f"brn_{sex}_talon_pen", p_saddle, size=(0.18, 0.040, 0.22), host_torso=[t5_tr])
    t5_mast = tube(f"brn_{sex}_talon_mast", [t5_pm + np.array([0.0, 0.020, -0.08]), t5_pm + np.array([0.0, 0.032, 0.28])], 0.012, p_bone, n=8, rigid_joint="Spine2")
    t5_banner, _ = _dorsal_box(f"brn_{sex}_talon_flag", t5_pm, 0.16, 0.055, 0.11, 0.20, 0.022, p_t5_pen, sink=0.0)
    _tag_pbr(t5_banner, pattern="beast-riders/pennant", pat_albedo_mix=0.72)
    entries.append(_brn_compile(f"brn_{sex}_talon_lure_pennant", "Talon Wing-Roost Signal Pennant & Horn", "back",
                                _lock_dorsal([*t5_pad, t5_mast, t5_banner])))

    # =======================================================================================================
    # TIER 6: `amazon` (0.09) — Hyperjungle Sabercat-Pelt Huntress / Bravo (100% M & F Parity!)
    # =======================================================================================================
    p_t6_pelt = P("brn_sabercat_amber", 0.05, [], [PN(0.0, 1.0, "brn_sabercat", "brn_sabercat_dark", "brn_sabercat_amber", 0.16)], fabric="fur.short")
    p_t6_hp   = P("brn_hairpipe_bone", 0.04, [], [PN(0.0, 1.0, "brn_hairpipe", "brn_quill_turq", "brn_hairpipe_bone", 0.18)], fabric="armor.osteoderm.scute")
    p_t6_claw = P("brn_canopy_moss", 0.04, [], [PN(0.0, 1.0, "brn_claw_tap", "brn_pazyryk_gold", "brn_canopy_moss", 0.20)], fabric=WOOL)

    t6_circ = crown_band(f"brn_{sex}_amazon_circ", p_t6_pelt, f0=0.64, f1=0.78, ease=0.0185, flare=0.005, rows=5, n=40)
    _tag_pbr(t6_circ, pattern="beast-riders/tiger-sabercat-pelt", pat_albedo_mix=0.74, fur="short")
    t6_fang_l = horn(f"brn_{sex}_amazon_fang_l", [t6_circ.P[1, 14], t6_circ.P[1, 14] + up_h * 0.048 + fwd_h * 0.012], 0.010, 0.002, p_bone, n=8, rows=6, rigid_joint="Head")
    t6_fang_r = horn(f"brn_{sex}_amazon_fang_r", [t6_circ.P[1, 26], t6_circ.P[1, 26] + up_h * 0.048 + fwd_h * 0.012], 0.010, 0.002, p_bone, n=8, rows=6, rigid_joint="Head")
    entries.append(_brn_compile(f"brn_{sex}_amazon_torc", "Sabercat-Pelt & Fang War-Circlet", "head",
                                [t6_circ, t6_fang_l, t6_fang_r], covers_hair=False, covers_face=False))

    t6_tr = torso_tube(f"brn_{sex}_amazon_tr", core.WAIST - 0.052, core.TOP - 0.012, ease=0.020,
                       paint=p_t6_pelt, n=48, rows=18)
    _tag_pbr(t6_tr, pattern="beast-riders/tiger-sabercat-pelt", pat_albedo_mix=0.72)
    t6_slv = _brn_sleeves(f"brn_{sex}_amazon_slv", p_buckskin, f_end=0.38, rows=8)
    _pre_expand_trunk_for_sleeves(t6_tr, t6_slv)
    t6_yoke = _proud_shawl(f"brn_{sex}_amazon_hp_yoke", 0.115, p_t6_hp, [t6_tr], drop=0.095)
    _tag_pbr(t6_yoke, pattern="beast-riders/hairpipe-bone-breastplate", pat_albedo_mix=0.76)
    t6_belt = _proud_belt(f"brn_{sex}_amazon_belt", core.WAIST - 0.042, core.WAIST + 0.026, p_totem_blt, [t6_tr, t6_yoke])
    _tag_pbr(t6_belt, pattern="beast-riders/totem", pat_albedo_mix=0.65)
    t6_bkl = _centerline_disc(f"brn_{sex}_amazon_bkl", float(t6_belt.P[:, :, 2].mean()), 0.025, p_bone, [t6_belt])
    entries.append(_brn_compile(f"brn_{sex}_amazon_harness", "Sabercat-Pelt & Hairpipe-Bone War Harness", "torso",
                                [t6_tr, *t6_slv, t6_yoke, t6_belt, t6_bkl]))

    t6_glv = _brn_cuff_wraps(f"brn_{sex}_amazon_claw_bracers", p_t6_hp, f0=0.44, f1=0.93, add_bangles=True, bangle_paint=p_t6_pelt)
    _tag_pbr(t6_glv[0:2], pattern="beast-riders/hairpipe-bone-breastplate", pat_albedo_mix=0.70)
    entries.append(_brn_compile(f"brn_{sex}_amazon_claw_bracers", "Hairpipe-Bone & Sabercat Bracers", "gloves", t6_glv))

    t6_kilt = torso_tube(f"brn_{sex}_amazon_kilt_sk", core.WAIST + 0.018, core.KNEE + 0.045, 0.022, p_t6_claw,
                         n=48, rows=16, hang_from=core.WAIST - 0.02, flare=0.072, jagged=0.04, hull_from=core.WAIST + 0.018)
    _tag_pbr(t6_kilt, pattern="beast-riders/claw-tapestry", pat_albedo_mix=0.68)
    t6_kbelt = _proud_belt(f"brn_{sex}_amazon_kbelt", core.WAIST - 0.022, core.WAIST + 0.032, p_t6_pelt, [t6_kilt], clearance=0.0082)
    _tag_pbr(t6_kbelt, pattern="beast-riders/tiger-sabercat-pelt", pat_albedo_mix=0.72, fur="short")
    entries.append(_brn_compile(f"brn_{sex}_amazon_kilt", "Claw-Tapestry & Sabercat-Pelt War-Kilt", "legs",
                                [t6_kilt, t6_kbelt], legged=False))

    t6_ft = _brn_boots(f"brn_{sex}_amazon_boots", p_smoked, p_buckskin, cuff_paint=p_t6_pelt, top=0.38)
    _tag_pbr(t6_ft, pattern="beast-riders/tiger-sabercat-pelt", pat_albedo_mix=0.45)
    entries.append(_brn_compile(f"brn_{sex}_amazon_boots", "Sabercat-Cuffed Huntress Moccasin-Boots", "feet", t6_ft))

    t6_pad, t6_pm = _dorsal_pad(f"brn_{sex}_amazon_trophy", p_t6_pelt, size=(0.19, 0.042, 0.22), host_torso=[t6_tr])
    t6_shd, _ = _mount_blob_on_pad(f"brn_{sex}_amazon_buckler", t6_pm, 0.01, 0.0, (0.21, 0.065, 0.21), p_t6_claw)
    _tag_pbr(t6_shd, pattern="beast-riders/claw-tapestry", pat_albedo_mix=0.68)
    entries.append(_brn_compile(f"brn_{sex}_amazon_trophy_pelts", "Sabercat-Pelt & Claw-Totem Dorsal Buckler", "back",
                                _lock_dorsal([*t6_pad, t6_shd])))

    # =======================================================================================================
    # TIER 7: `stalker` (0.09) — Canopy Dragline & Blowgun Stalker
    # =======================================================================================================
    t7_hood = _spherical_skull_dome(f"brn_{sex}_stalker_hood", p_t6_pelt, f_brow=0.64, f_low=-0.08, ease=0.018, crown_lift=0.018)
    _tag_pbr(t7_hood, pattern="beast-riders/tiger-sabercat-pelt", pat_albedo_mix=0.70)
    t7_crest = crest(f"brn_{sex}_stalker_plume", 0.085, p_raptor_f, rows=5, cols=15, sweep=0.065, a0=-0.55, a1=1.45, thick=0.010, host_part=t7_hood)
    entries.append(_brn_compile(f"brn_{sex}_stalker_crest", "Tiger-Pelt & Raptor-Plume Stalker Hood", "head",
                                [t7_hood, t7_crest], covers_hair=True, covers_face=False))

    p_t7_camo = P("brn_canopy_moss", 0.05, [
        B("bottom", 0.0, 0.16, "brn_claw_tap", "brn_claw_jade", "brn_canopy_moss", 0.20),
    ], [PN(0.15, 0.90, "brn_cloth_2", "brn_claw_jade", "brn_canopy_moss", 0.22)], fabric="cloth.oiled")
    t7_tr = torso_tube(f"brn_{sex}_stalker_tr", core.CROTCH - 0.070, core.TOP - 0.005, ease=0.021,
                       paint=p_t7_camo, n=48, hang_from=core.WAIST - 0.02, flare=0.040, rows=19)
    _tag_pbr(t7_tr, pattern="beast-riders/cloth-2", pat_albedo_mix=0.58)
    t7_slv = _brn_sleeves(f"brn_{sex}_stalker_slv", p_t7_camo, f_end=0.84)
    _pre_expand_trunk_for_sleeves(t7_tr, t7_slv)
    t7_mantle = _proud_shawl(f"brn_{sex}_stalker_mantle", 0.118, p_t6_pelt, [t7_tr], drop=0.094, scallop=0.015)
    _tag_pbr(t7_mantle, pattern="beast-riders/tiger-sabercat-pelt", pat_albedo_mix=0.72, fur="short")
    t7_sash = _proud_sash(f"brn_{sex}_stalker_baldric", p_bone, [t7_tr, t7_mantle], width=0.052)
    _tag_pbr(t7_sash, pattern="beast-riders/bone-inlay", pat_albedo_mix=0.65)
    t7_belt = _proud_belt(f"brn_{sex}_stalker_belt", core.WAIST - 0.038, core.WAIST + 0.024, p_totem_blt, [t7_tr, t7_mantle, t7_sash])
    entries.append(_brn_compile(f"brn_{sex}_stalker_harness", "Canopy-Moss & Tiger-Pelt Stalker Harness", "torso",
                                [t7_tr, stand_collar(f"brn_{sex}_stalker_col", p_smoked, high=0.026), *t7_slv, t7_mantle, t7_sash, t7_belt]))

    p_t7_chit = P("brn_canopy_moss", 0.04, [], [PN(0.0, 1.0, "brn_bone_inlay", "brn_hairpipe_bone", "brn_canopy_moss", 0.20)], fabric="leather.chitin.carapace")
    t7_glv = _brn_cuff_wraps(f"brn_{sex}_stalker_archery_bracers", p_t7_chit, f0=0.42, f1=0.94)
    _tag_pbr(t7_glv, pattern="beast-riders/bone-inlay", pat_albedo_mix=0.58)
    entries.append(_brn_compile(f"brn_{sex}_stalker_archery_bracers", "Chitin & Bone-Inlay Bow-Guard Bracers", "gloves", t7_glv))

    t7_legs = _brn_trousers(f"brn_{sex}_stalker_kilt", p_t6_claw)
    _tag_pbr(t7_legs, pattern="beast-riders/claw-tapestry", pat_albedo_mix=0.56)
    entries.append(_brn_compile(f"brn_{sex}_stalker_kilt", "Claw-Tapestry Canopy Stalker Trews", "legs", t7_legs, legged=True))

    t7_ft = _brn_boots(f"brn_{sex}_stalker_moccasins", p_smoked, p_buckskin, cuff_paint=p_t1_hb, top=0.30)
    _tag_pbr(t7_ft, pattern="beast-riders/trim", pat_albedo_mix=0.45)
    entries.append(_brn_compile(f"brn_{sex}_stalker_moccasins", "Silent Liana-Bound Stalker Moccasins", "feet", t7_ft))

    t7_pad, t7_pm = _dorsal_pad(f"brn_{sex}_stalker_quiv", p_smoked, size=(0.17, 0.040, 0.22), host_torso=[t7_tr])
    q_bot = t7_pm + np.array([-0.035, 0.042, -0.11])
    q_top = t7_pm + np.array([0.042, 0.050, 0.14])
    t7_qtube = horn(f"brn_{sex}_stalker_qcase", [q_bot, 0.5 * (q_bot + q_top), q_top], 0.038, 0.048, p_bone, n=18, rows=14, rigid_joint="Spine2", role="drape")
    _tag_pbr(t7_qtube, pattern="beast-riders/bone-inlay", pat_albedo_mix=0.65)
    t7_darts = [
        horn(f"brn_{sex}_stalker_dart_{kd}", [q_top + np.array([dx, 0.0, -0.03]), q_top + np.array([dx * 1.2, 0.006, 0.13])],
             0.007, 0.003, p_raptor_f, n=8, rows=5, rigid_joint="Spine2", role="drape")
        for kd, dx in enumerate((-0.016, 0.0, 0.016))
    ]
    entries.append(_brn_compile(f"brn_{sex}_stalker_dart_quiver", "Bone-Inlay Canopy Blowgun-Dart Quiver", "back",
                                _lock_dorsal([*t7_pad, t7_qtube, *t7_darts])))

    # =======================================================================================================
    # TIER 8: `lancer` (0.08) — Raptor & Threehorn Saddle Lancer
    # =======================================================================================================
    p_t8_horn = P("brn_horn_dark", 0.04, [], [PN(0.0, 1.0, "brn_hairpipe", "brn_hairpipe_bone", "brn_horn_dark", 0.20)], fabric="armor.lamellar.horn")
    t8_bowl = _skull_bowl_preserve_fabric(f"brn_{sex}_lancer_bowl", p_t8_horn, f_brow=0.63, f_low=-0.09, ease=0.0182, medial_comb=0.0035)
    _tag_pbr(t8_bowl, pattern="beast-riders/hairpipe-bone-breastplate", pat_albedo_mix=0.66)
    t8_brib = crown_band(f"brn_{sex}_lancer_brib", p_plaque_b, f0=0.62, f1=0.69, ease=0.0215, flare=0.006, rows=4, n=42)
    t8_cr = crest(f"brn_{sex}_lancer_crest", 0.090, p_raptor_f, rows=5, cols=16, sweep=0.070, a0=-0.60, a1=1.50, thick=0.011, host_part=t8_bowl)
    entries.append(_brn_compile(f"brn_{sex}_lancer_casque", "Horn-Lamellar & Raptor-Crest Lancer Casque", "head",
                                [t8_bowl, t8_brib, t8_cr], covers_hair=True, covers_face=False))

    t8_cuir = garmor.cuirass_plate(f"brn_{sex}_lancer_cuir", p_t8_horn, trim_paint=p_plaque_b, style="lamellar",
                                   z_top=core.TOP - 0.008, z_bot=core.WAIST - 0.052, ease=0.024, keel=0.014, faulds=0)
    t8_cuir[0].paint = dict(p_t8_horn)
    _tag_pbr(t8_cuir[0], pattern="beast-riders/hairpipe-bone-breastplate", pat_albedo_mix=0.72)
    t8_slv = _brn_sleeves(f"brn_{sex}_lancer_slv", p_buckskin, f_end=0.84)
    _pre_expand_trunk_for_sleeves(t8_cuir[0], t8_slv)
    t8_gor = _proud_shawl(f"brn_{sex}_lancer_gorget", 0.116, p_t1_yoke, [t8_cuir[0]], drop=0.088)
    _tag_pbr(t8_gor, pattern="beast-riders/lakota-quillwork-yoke", pat_albedo_mix=0.70)
    t8_plds = garmor.articulated_pauldrons(f"brn_{sex}_lancer_pld", p_t8_horn, trim_paint=p_plaque_b, lames=3, haute_piece=False, ease=0.024)
    for pp in t8_plds:
        pp.paint = dict(p_t8_horn)
    t8_belt = _proud_belt(f"brn_{sex}_lancer_belt", core.WAIST - 0.044, core.WAIST + 0.024, p_totem_blt, [t8_cuir[0], t8_gor])
    t8_bkl = _centerline_disc(f"brn_{sex}_lancer_bkl", float(t8_belt.P[:, :, 2].mean()), 0.026, p_plaque_b, [t8_belt])
    entries.append(_brn_compile(f"brn_{sex}_lancer_hauberk", "Hairpipe-Bone & Horn-Lamellar Saddle Hauberk", "torso",
                                [*t8_cuir, *t8_slv, t8_gor, *t8_plds, t8_belt, t8_bkl]))

    t8_vamb = garmor.sculpted_vambraces(f"brn_{sex}_lancer_vamb", p_t8_horn, trim_paint=p_plaque_b, couter=True, ease=0.017)
    for vp in t8_vamb:
        vp.paint = dict(p_t8_horn)
    _tag_pbr(t8_vamb, pattern="beast-riders/bone-inlay", pat_albedo_mix=0.62)
    entries.append(_brn_compile(f"brn_{sex}_lancer_vambraces", "Horn-Splint & Bone-Inlay Lance Vambraces", "gloves", t8_vamb))

    t8_trw = _brn_trousers(f"brn_{sex}_lancer_chaps_tr", p_saddle)
    t8_tass = garmor.hinged_tassets(f"brn_{sex}_lancer_tass", p_t8_horn, trim_paint=p_plaque_b, lames=2, ease=0.025)
    for tp in t8_tass:
        tp.paint = dict(p_t8_horn)
    _tag_pbr(t8_trw, pattern="beast-riders/saddle", pat_albedo_mix=0.58)
    entries.append(_brn_compile(f"brn_{sex}_lancer_chaps", "Horn-Tasset & Saddle-Leather Riding Chaps", "legs",
                                [*t8_trw, *t8_tass], legged=True))

    t8_ft = _brn_boots(f"brn_{sex}_lancer_boots", p_smoked, p_saddle, cuff_paint=p_plaque_b, top=0.40)
    _tag_pbr(t8_ft, pattern="beast-riders/plaque", pat_albedo_mix=0.45)
    entries.append(_brn_compile(f"brn_{sex}_lancer_boots", "Bone-Spur Raptor Saddle Boots", "feet", t8_ft))

    t8_pad, t8_pm = _dorsal_pad(f"brn_{sex}_lancer_pen", p_saddle, size=(0.18, 0.042, 0.23), host_torso=[t8_cuir[0]])
    t8_pole = tube(f"brn_{sex}_lancer_pole", [t8_pm + np.array([0.0, 0.022, -0.09]), t8_pm + np.array([0.0, 0.034, 0.30])], 0.013, p_bone, n=8, rigid_joint="Spine2")
    t8_flag, _ = _dorsal_box(f"brn_{sex}_lancer_banner", t8_pm, 0.17, 0.058, 0.12, 0.22, 0.022, p_t6_claw, sink=0.0)
    _tag_pbr(t8_flag, pattern="beast-riders/claw-tapestry", pat_albedo_mix=0.74)
    entries.append(_brn_compile(f"brn_{sex}_lancer_pennant_case", "Wing-Barracks Three-Talon Saddle Pennant", "back",
                                _lock_dorsal([*t8_pad, t8_pole, t8_flag])))

    # =======================================================================================================
    # TIER 9: `land_crab_loyalist_heavy` (0.07) — Iziz-Loyalist Land-Crab Carapace Marine
    # =======================================================================================================
    p_t9_crab = P("brn_crab_crimson", 0.04, [
        B("top", 0.0, 0.08, "solid", "brn_gilt_bronze"),
        B("bottom", 0.0, 0.08, "solid", "brn_crab_vermilion"),
    ], [PN(0.0, 1.0, "brn_crab_lacquer", "brn_crab_vermilion", "brn_crab_crimson", 0.16)], fabric="leather.chitin.carapace")

    t9_bowl = _skull_bowl_preserve_fabric(f"brn_{sex}_crab_helm_bowl", p_t9_crab, f_brow=0.625, f_low=-0.09, ease=0.0185, medial_comb=0.0038)
    _tag_pbr(t9_bowl, pattern="beast-riders/crab-carapace-lacquer", pat_albedo_mix=0.76)
    t9_brib = crown_band(f"brn_{sex}_crab_helm_rib", p_plaque_b, f0=0.62, f1=0.69, ease=0.022, flare=0.008, rows=4, n=42)
    # Twin forward-swept crimson crab-chela mandibles on brow
    t9_ch_l = horn(f"brn_{sex}_crab_chela_l", [t9_brib.P[1, 14], t9_brib.P[1, 14] + up_h * 0.045 + fwd_h * 0.028, t9_brib.P[1, 14] + up_h * 0.088 + fwd_h * 0.010],
                   0.015, 0.004, p_t9_crab, n=8, rows=7, rigid_joint="Head")
    t9_ch_r = horn(f"brn_{sex}_crab_chela_r", [t9_brib.P[1, 28], t9_brib.P[1, 28] + up_h * 0.045 + fwd_h * 0.028, t9_brib.P[1, 28] + up_h * 0.088 + fwd_h * 0.010],
                   0.015, 0.004, p_t9_crab, n=8, rows=7, rigid_joint="Head")
    entries.append(_brn_compile(f"brn_{sex}_crab_carapace_helm", "Land-Crab Crimson Carapace & Iziz-Clasp Galea", "head",
                                [t9_bowl, t9_brib, t9_ch_l, t9_ch_r], covers_hair=True, covers_face=False))

    t9_cuir = garmor.cuirass_plate(f"brn_{sex}_crab_cuir", p_t9_crab, trim_paint=p_plaque_b, style="laminar",
                                   z_top=core.TOP - 0.008, z_bot=core.WAIST - 0.050, ease=0.025, keel=0.017, faulds=0)
    t9_cuir[0].paint = dict(p_t9_crab)
    _tag_pbr(t9_cuir[0], pattern="beast-riders/crab-carapace-lacquer", pat_albedo_mix=0.78)
    t9_slv = _brn_sleeves(f"brn_{sex}_crab_slv", P("brn_crab_dark", 0.04, fabric="cloth.kelp.oilskin"), f_end=0.84)
    _pre_expand_trunk_for_sleeves(t9_cuir[0], t9_slv)
    t9_gor = _proud_shawl(f"brn_{sex}_crab_gorget", 0.118, p_plaque_b, [t9_cuir[0]], drop=0.088)
    _tag_pbr(t9_gor, pattern="beast-riders/plaque", pat_albedo_mix=0.65)
    t9_plds = garmor.articulated_pauldrons(f"brn_{sex}_crab_pld", p_t9_crab, trim_paint=p_plaque_b, lames=3, haute_piece=True, ease=0.025)
    for pp in t9_plds:
        pp.paint = dict(p_t9_crab)
    _tag_pbr(t9_plds, pattern="beast-riders/crab-carapace-lacquer", pat_albedo_mix=0.72)
    t9_belt = _proud_belt(f"brn_{sex}_crab_belt", core.WAIST - 0.045, core.WAIST + 0.025, p_plaque_b, [t9_cuir[0], t9_gor])
    t9_bkl = _centerline_disc(f"brn_{sex}_crab_bkl", float(t9_belt.P[:, :, 2].mean()), 0.028, p_gilt, [t9_belt])
    entries.append(_brn_compile(f"brn_{sex}_crab_loyalist_cuirass", "Iziz-Loyalist Land-Crab Carapace Cuirass", "torso",
                                [*t9_cuir, *t9_slv, t9_gor, *t9_plds, t9_belt, t9_bkl]))

    t9_glv = _brn_sealed_gloves(f"brn_{sex}_crab_chela_gauntlets", p_t9_crab, p_t9_crab, f0=0.42)
    _tag_pbr(t9_glv, pattern="beast-riders/crab-carapace-lacquer", pat_albedo_mix=0.74)
    entries.append(_brn_compile(f"brn_{sex}_crab_chela_gauntlets", "Crimson Crab-Chitin Boarding Gauntlets", "gloves", t9_glv))

    t9_trw = _brn_trousers(f"brn_{sex}_crab_trw", P("brn_crab_dark", 0.04, fabric="cloth.kelp.oilskin"))
    t9_tass = garmor.hinged_tassets(f"brn_{sex}_crab_tass", p_t9_crab, trim_paint=p_plaque_b, lames=3, ease=0.026)
    for tp in t9_tass:
        tp.paint = dict(p_t9_crab)
    _tag_pbr(t9_tass, pattern="beast-riders/crab-carapace-lacquer", pat_albedo_mix=0.76)
    entries.append(_brn_compile(f"brn_{sex}_crab_littoral_tassets", "Land-Crab Carapace Tassets & Mangrove Trews", "legs",
                                [*t9_trw, *t9_tass], legged=True))

    t9_ft = _brn_boots(f"brn_{sex}_crab_mangrove_greaves", p_smoked, p_t9_crab, cuff_paint=p_plaque_b, top=0.42)
    _tag_pbr(t9_ft, pattern="beast-riders/crab-carapace-lacquer", pat_albedo_mix=0.68)
    entries.append(_brn_compile(f"brn_{sex}_crab_mangrove_greaves", "Crab-Carapace Littoral Boarding Greave-Boots", "feet", t9_ft))

    t9_pad, t9_pm = _dorsal_pad(f"brn_{sex}_crab_shell", p_t9_crab, size=(0.20, 0.044, 0.24), host_torso=[t9_cuir[0]])
    t9_dome_bk, _ = _mount_blob_on_pad(f"brn_{sex}_crab_dorsal_carapace", t9_pm, 0.01, 0.0, (0.24, 0.085, 0.27), p_t9_crab)
    _tag_pbr(t9_dome_bk, pattern="beast-riders/crab-carapace-lacquer", pat_albedo_mix=0.80)
    entries.append(_brn_compile(f"brn_{sex}_crab_imperial_shell_pack", "Domed Crimson Land-Crab Dorsal Carapace", "back",
                                _lock_dorsal([*t9_pad, t9_dome_bk])))

    # =======================================================================================================
    # TIER 10: `bai_saltlick_shaman` (0.05) — Deep-Root & Bai Saltlick Totem Shaman
    # =======================================================================================================
    p_t10_tot = P("brn_pazyryk_crimson", 0.04, [], [PN(0.0, 1.0, "brn_totem", "brn_pazyryk_gold", "brn_pazyryk_crimson", 0.20)], fabric="cloth.felt.boiled")
    t10_dome = _spherical_skull_dome(f"brn_{sex}_shaman_dome", p_t10_tot, f_brow=0.64, f_low=0.10, ease=0.0185, crown_lift=0.018)
    _tag_pbr(t10_dome, pattern="beast-riders/totem", pat_albedo_mix=0.68)
    t10_ant_l = horn(f"brn_{sex}_shaman_ant_l", [t10_dome.P[6, 10], t10_dome.P[6, 10] + lf_h * 0.055 + up_h * 0.065, t10_dome.P[6, 10] + lf_h * 0.085 + up_h * 0.145],
                     0.016, 0.004, p_bone, n=8, rows=8, rigid_joint="Head")
    t10_ant_r = horn(f"brn_{sex}_shaman_ant_r", [t10_dome.P[6, 30], t10_dome.P[6, 30] - lf_h * 0.055 + up_h * 0.065, t10_dome.P[6, 30] - lf_h * 0.085 + up_h * 0.145],
                     0.016, 0.004, p_bone, n=8, rows=8, rigid_joint="Head")
    entries.append(_brn_compile(f"brn_{sex}_shaman_antler_crown", "Staghorn-Mandible & Totem Shaman Crown", "head",
                                [t10_dome, t10_ant_l, t10_ant_r], covers_hair=True, covers_face=False))

    t10_tr = torso_tube(f"brn_{sex}_shaman_robe_tr", core.KNEE - 0.045, core.TOP - 0.004, ease=0.025,
                        paint=p_t6_claw, n=48, hang_from=core.WAIST - 0.02, flare=0.075, rows=23)
    _tag_pbr(t10_tr, pattern="beast-riders/claw-tapestry", pat_albedo_mix=0.68)
    t10_slv = _brn_sleeves(f"brn_{sex}_shaman_robe", p_t4_paz, f_end=0.85)
    _tag_pbr(t10_slv, pattern="beast-riders/scythian-pazyryk-felt", pat_albedo_mix=0.62)
    _pre_expand_trunk_for_sleeves(t10_tr, t10_slv)
    t10_shawl = _proud_shawl(f"brn_{sex}_shaman_shawl", 0.120, p_t6_hp, [t10_tr], drop=0.098, scallop=0.012)
    _tag_pbr(t10_shawl, pattern="beast-riders/hairpipe-bone-breastplate", pat_albedo_mix=0.74)
    t10_belt = _proud_belt(f"brn_{sex}_shaman_belt", core.WAIST - 0.042, core.WAIST + 0.026, p_totem_blt, [t10_tr, t10_shawl])
    t10_bkl = _centerline_disc(f"brn_{sex}_shaman_bkl", float(t10_belt.P[:, :, 2].mean()), 0.028, p_bone, [t10_belt])
    entries.append(_brn_compile(f"brn_{sex}_shaman_ritual_robe", "Rain-Mother Claw-Tapestry & Hairpipe Shaman Robe", "torso",
                                [t10_tr, stand_collar(f"brn_{sex}_shaman_col", p_t10_tot, high=0.028), *t10_slv, t10_shawl, t10_belt, t10_bkl]))

    t10_glv = _brn_cuff_wraps(f"brn_{sex}_shaman_bone_cuffs", p_bone, f0=0.44, f1=0.94, add_bangles=True, bangle_paint=p_gilt)
    _tag_pbr(t10_glv[0:2], pattern="beast-riders/bone-inlay", pat_albedo_mix=0.68)
    entries.append(_brn_compile(f"brn_{sex}_shaman_bone_cuffs", "Carved Bone-Inlay & Rattle-Bead Cuffs", "gloves", t10_glv))

    t10_legs = _brn_trousers(f"brn_{sex}_shaman_totem_trews", p_t4_paz)
    _tag_pbr(t10_legs, pattern="beast-riders/scythian-pazyryk-felt", pat_albedo_mix=0.62)
    entries.append(_brn_compile(f"brn_{sex}_shaman_totem_trews", "Pazyryk-Felt Ceremonial Shaman Trews", "legs", t10_legs, legged=True))

    t10_ft = _brn_boots(f"brn_{sex}_shaman_quill_boots", p_smoked, p_t1_yoke, cuff_paint=p_t4_fur, top=0.36)
    _tag_pbr(t10_ft, pattern="beast-riders/lakota-quillwork-yoke", pat_albedo_mix=0.62)
    entries.append(_brn_compile(f"brn_{sex}_shaman_quill_boots", "Quillwork & Fur-Cuffed Ritual Boots", "feet", t10_ft))

    t10_pad, t10_pm = _dorsal_pad(f"brn_{sex}_shaman_totem", p_t10_tot, size=(0.19, 0.042, 0.24), host_torso=[t10_tr])
    t10_drum, _ = _mount_blob_on_pad(f"brn_{sex}_shaman_drum", t10_pm, 0.0, 0.0, (0.22, 0.075, 0.22), p_t10_tot)
    _tag_pbr(t10_drum, pattern="beast-riders/totem", pat_albedo_mix=0.74)
    t10_sk_l = horn(f"brn_{sex}_shaman_pole_l", [t10_pm + np.array([-0.065, 0.03, 0.04]), t10_pm + np.array([-0.085, 0.04, 0.24])], 0.012, 0.005, p_bone, n=8, rows=6, rigid_joint="Spine2", role="drape")
    t10_sk_r = horn(f"brn_{sex}_shaman_pole_r", [t10_pm + np.array([0.065, 0.03, 0.04]), t10_pm + np.array([0.085, 0.04, 0.24])], 0.012, 0.005, p_bone, n=8, rows=6, rigid_joint="Spine2", role="drape")
    entries.append(_brn_compile(f"brn_{sex}_shaman_skull_totem", "Deep-Root Skull-Pole & Totem Shaman Drum", "back",
                                _lock_dorsal([*t10_pad, t10_drum, t10_sk_l, t10_sk_r])))

    # =======================================================================================================
    # TIER 11: `cataphract` (0.04) — Quetzal-Noyan Saurian-Lamellar Sky-Cataphract
    # =======================================================================================================
    p_t11_qlam = P("brn_quetzal_emerald", 0.03, [
        B("top", 0.0, 0.08, "solid", "brn_gilt_bronze"),
        B("bottom", 0.0, 0.08, "solid", "brn_gilt_bronze"),
    ], [PN(0.0, 1.0, "brn_quetzal_lam", "brn_pazyryk_gold", "brn_quetzal_emerald", 0.16)], fabric="armor.lamellar.chitin")

    t11_bowl = _skull_bowl_preserve_fabric(f"brn_{sex}_cataphract_bowl", p_t11_qlam, f_brow=0.63, f_low=-0.10, ease=0.0185, medial_comb=0.0038)
    _tag_pbr(t11_bowl, pattern="beast-riders/quetzal-saurian-lamellar", pat_albedo_mix=0.76)
    t11_visor = _nose_safe_quetzal_visor(f"brn_{sex}_cataphract_visor", p_plaque_b)
    t11_crest = crest(f"brn_{sex}_cataphract_crest", 0.105, p_raptor_f, rows=6, cols=18, sweep=0.080, a0=-0.65, a1=1.55, thick=0.011, host_part=t11_bowl)
    entries.append(_brn_compile(f"brn_{sex}_cataphract_helm", "Quetzal-Noyan Beak-Visored Lamellar Helm", "head",
                                [t11_bowl, t11_visor, t11_crest], covers_hair=True, covers_face=True))

    t11_cuir = garmor.cuirass_plate(f"brn_{sex}_cataphract_cuir", p_t11_qlam, trim_paint=p_gilt, style="lamellar",
                                    z_top=core.TOP - 0.006, z_bot=core.WAIST - 0.048, ease=0.025, keel=0.018, faulds=0)
    t11_cuir[0].paint = dict(p_t11_qlam)
    _tag_pbr(t11_cuir[0], pattern="beast-riders/quetzal-saurian-lamellar", pat_albedo_mix=0.78)
    t11_slv = _brn_sleeves(f"brn_{sex}_cataphract_slv", p_t2_silk, f_end=0.84)
    _pre_expand_trunk_for_sleeves(t11_cuir[0], t11_slv)
    t11_gor = _proud_shawl(f"brn_{sex}_cataphract_gor", 0.120, p_plaque_b, [t11_cuir[0]], drop=0.090)
    _tag_pbr(t11_gor, pattern="beast-riders/plaque", pat_albedo_mix=0.68)
    t11_plds = garmor.articulated_pauldrons(f"brn_{sex}_cataphract_pld", p_t11_qlam, trim_paint=p_gilt, lames=4, haute_piece=True, ease=0.026)
    for pp in t11_plds:
        pp.paint = dict(p_t11_qlam)
    _tag_pbr(t11_plds, pattern="beast-riders/quetzal-saurian-lamellar", pat_albedo_mix=0.74)
    t11_belt = _proud_belt(f"brn_{sex}_cataphract_belt", core.WAIST - 0.045, core.WAIST + 0.025, p_plaque_b, [t11_cuir[0], t11_gor])
    t11_bkl = _centerline_disc(f"brn_{sex}_cataphract_bkl", float(t11_belt.P[:, :, 2].mean()), 0.028, p_gilt, [t11_belt])
    entries.append(_brn_compile(f"brn_{sex}_cataphract_cuirass", "Quetzal-Noyan Saurian-Lamellar Sky Cuirass", "torso",
                                [*t11_cuir, *t11_slv, t11_gor, *t11_plds, t11_belt, t11_bkl]))

    t11_glv = _brn_sealed_gloves(f"brn_{sex}_cataphract_gauntlets", p_t11_qlam, p_plaque_b, f0=0.40)
    _tag_pbr(t11_glv, pattern="beast-riders/quetzal-saurian-lamellar", pat_albedo_mix=0.72)
    entries.append(_brn_compile(f"brn_{sex}_cataphract_gauntlets", "Quetzal-Lamellar & Gilt Sky-Gauntlets", "gloves", t11_glv))

    t11_trw = _brn_trousers(f"brn_{sex}_cataphract_trw", p_t5_lam)
    t11_tass = garmor.hinged_tassets(f"brn_{sex}_cataphract_tass", p_t11_qlam, trim_paint=p_gilt, lames=3, ease=0.027)
    for tp in t11_tass:
        tp.paint = dict(p_t11_qlam)
    _tag_pbr([*t11_trw, *t11_tass], pattern="beast-riders/quetzal-saurian-lamellar", pat_albedo_mix=0.74)
    entries.append(_brn_compile(f"brn_{sex}_cataphract_cuisses", "Saurian-Lamellar Sky-Cataphract Cuisses", "legs",
                                [*t11_trw, *t11_tass], legged=True))

    t11_ft = _brn_boots(f"brn_{sex}_cataphract_boots", p_smoked, p_t11_qlam, cuff_paint=p_gilt, top=0.43)
    _tag_pbr(t11_ft, pattern="beast-riders/quetzal-saurian-lamellar", pat_albedo_mix=0.68)
    entries.append(_brn_compile(f"brn_{sex}_cataphract_boots", "Laminated Saurian-Scute Sky-Sabaton Boots", "feet", t11_ft))

    t11_pad, t11_pm = _dorsal_pad(f"brn_{sex}_cataphract_wings", p_t11_qlam, size=(0.20, 0.044, 0.24), host_torso=[t11_cuir[0]])
    w_l, _ = _dorsal_box(f"brn_{sex}_cataphract_wbanner_l", t11_pm, 0.14, -0.075, 0.095, 0.28, 0.020, p_t5_pen, sink=0.0)
    w_r, _ = _dorsal_box(f"brn_{sex}_cataphract_wbanner_r", t11_pm, 0.14, 0.075, 0.095, 0.28, 0.020, p_t5_pen, sink=0.0)
    _tag_pbr([w_l, w_r], pattern="beast-riders/pennant", pat_albedo_mix=0.76)
    entries.append(_brn_compile(f"brn_{sex}_cataphract_wing_standard", "Twin Quetzal-Noyan Dorsal Wing-Pennants", "back",
                                _lock_dorsal([*t11_pad, w_l, w_r])))

    # =======================================================================================================
    # TIER 12: `noble` (0.04) — Mav's Crown Confederacy Council Chief
    # =======================================================================================================
    p_t12_emb = P("brn_pazyryk_crimson", 0.03, [], [PN(0.0, 1.0, "brn_emblem", "brn_gilt_bronze", "brn_pazyryk_crimson", 0.18)], fabric="cloth.silk.shot")
    t12_dome = _spherical_skull_dome(f"brn_{sex}_noble_dome", p_t12_emb, f_brow=0.66, f_low=0.18, ease=0.0185, crown_lift=0.019)
    _tag_pbr(t12_dome, pattern="beast-riders/emblem", pat_albedo_mix=0.72)
    t12_coronet = crown_band(f"brn_{sex}_noble_coronet", p_gilt, f0=0.64, f1=0.75, ease=0.022, flare=0.010, rows=5, n=42)
    t12_w_l = horn(f"brn_{sex}_noble_wing_l", [t12_coronet.P[1, 10], t12_coronet.P[1, 10] + lf_h * 0.050 + up_h * 0.060 + bk_h * 0.025,
                                               t12_coronet.P[1, 10] + lf_h * 0.075 + up_h * 0.130 + bk_h * 0.055],
                   0.017, 0.004, p_gilt, n=10, rows=8, rigid_joint="Head")
    t12_w_r = horn(f"brn_{sex}_noble_wing_r", [t12_coronet.P[1, 32], t12_coronet.P[1, 32] - lf_h * 0.050 + up_h * 0.060 + bk_h * 0.025,
                                               t12_coronet.P[1, 32] - lf_h * 0.075 + up_h * 0.130 + bk_h * 0.055],
                   0.017, 0.004, p_gilt, n=10, rows=8, rigid_joint="Head")
    entries.append(_brn_compile(f"brn_{sex}_noble_crown", "Mav's Crown Winged Confederacy Chief Diadem", "head",
                                [t12_dome, t12_coronet, t12_w_l, t12_w_r], covers_hair=True, covers_face=False))

    p_t12_deel = P("brn_quetzal_emerald", 0.03, [
        B("bottom", 0.0, 0.22, "brn_pazyryk", "brn_gilt_bronze", "brn_pazyryk_crimson", 0.18),
    ], [PN(0.18, 0.90, "brn_claw_tap", "brn_gilt_bronze", "brn_quetzal_emerald", 0.20)], fabric="cloth.silk.shot")
    t12_tr = torso_tube(f"brn_{sex}_noble_deel_tr", core.KNEE - 0.040, core.TOP - 0.004, ease=0.025,
                        paint=p_t12_deel, n=48, hang_from=core.WAIST - 0.02, flare=0.072 if sex == "f" else 0.060, rows=23)
    _tag_pbr(t12_tr, pattern="beast-riders/claw-tapestry", pat_albedo_mix=0.68)
    t12_slv = _brn_sleeves(f"brn_{sex}_noble_deel", p_t12_emb, f_end=0.86)
    _tag_pbr(t12_slv, pattern="beast-riders/scythian-pazyryk-felt", pat_albedo_mix=0.62)
    _pre_expand_trunk_for_sleeves(t12_tr, t12_slv)
    t12_col_shawl = _proud_shawl(f"brn_{sex}_noble_shawl", 0.120, p_t1_yoke, [t12_tr], drop=0.095)
    _tag_pbr(t12_col_shawl, pattern="beast-riders/lakota-quillwork-yoke", pat_albedo_mix=0.74, fur="trim")
    t12_belt = _proud_belt(f"brn_{sex}_noble_belt", core.WAIST - 0.044, core.WAIST + 0.026, p_plaque_b, [t12_tr, t12_col_shawl])
    _tag_pbr(t12_belt, pattern="beast-riders/plaque", pat_albedo_mix=0.70)
    t12_bkl = _centerline_disc(f"brn_{sex}_noble_bkl", float(t12_belt.P[:, :, 2].mean()), 0.030, p_gilt, [t12_belt])
    entries.append(_brn_compile(f"brn_{sex}_noble_deel", "Mav's Crown Shot-Silk & Claw-Tapestry Royal Deel", "torso",
                                [t12_tr, stand_collar(f"brn_{sex}_noble_col", p_gilt, high=0.030), *t12_slv, t12_col_shawl, t12_belt, t12_bkl]))

    t12_glv = _brn_cuff_wraps(f"brn_{sex}_noble_cuffs", p_t1_yoke, f0=0.45, f1=0.95, add_bangles=True, bangle_paint=p_gilt)
    _tag_pbr(t12_glv[0:2], pattern="beast-riders/lakota-quillwork-yoke", pat_albedo_mix=0.70)
    entries.append(_brn_compile(f"brn_{sex}_noble_cuffs", "Quillwork & Chased-Gold Council Cuffs", "gloves", t12_glv))

    p_t12_trw = P("brn_pazyryk_crimson", 0.03, [], [PN(0.0, 1.0, "brn_cloth_5", "brn_gilt_bronze", "brn_pazyryk_crimson", 0.20)], fabric="cloth.silk")
    t12_legs = _brn_trousers(f"brn_{sex}_noble_trousers", p_t12_trw)
    _tag_pbr(t12_legs, pattern="beast-riders/cloth-5", pat_albedo_mix=0.58)
    entries.append(_brn_compile(f"brn_{sex}_noble_trousers", "Royal Spider-Silk Council Riding Trousers", "legs", t12_legs, legged=True))

    t12_ft = _brn_boots(f"brn_{sex}_noble_boots", p_smoked, p_t4_paz, cuff_paint=p_gilt, top=0.38, upturned_scroll_paint=p_gilt)
    _tag_pbr(t12_ft, pattern="beast-riders/scythian-pazyryk-felt", pat_albedo_mix=0.66)
    entries.append(_brn_compile(f"brn_{sex}_noble_boots", "Gilded Upturned Pazyryk Council Boots", "feet", t12_ft))

    t12_pad, t12_pm = _dorsal_pad(f"brn_{sex}_noble_std", p_t12_emb, size=(0.20, 0.044, 0.24), host_torso=[t12_tr])
    t12_tot, _ = _mount_blob_on_pad(f"brn_{sex}_noble_medallion", t12_pm, 0.02, 0.0, (0.22, 0.070, 0.24), p_plaque_b)
    _tag_pbr(t12_tot, pattern="beast-riders/totem", pat_albedo_mix=0.72)
    t12_pl_l = horn(f"brn_{sex}_noble_plume_l", [t12_pm + np.array([-0.06, 0.04, 0.08]), t12_pm + np.array([-0.10, 0.06, 0.28])], 0.015, 0.004, p_raptor_f, n=8, rows=7, rigid_joint="Spine2", role="drape")
    t12_pl_r = horn(f"brn_{sex}_noble_plume_r", [t12_pm + np.array([0.06, 0.04, 0.08]), t12_pm + np.array([0.10, 0.06, 0.28])], 0.015, 0.004, p_raptor_f, n=8, rows=7, rigid_joint="Spine2", role="drape")
    entries.append(_brn_compile(f"brn_{sex}_noble_council_mantle", "Mav's Crown Three-Talon Royal Totem Standard", "back",
                                _lock_dorsal([*t12_pad, t12_tot, t12_pl_l, t12_pl_r])))

    return entries


def _build_people_entry() -> Dict[str, Any]:
    def _outfits_for(s: str) -> Dict[str, Dict[str, Any]]:
        return {
            "peasant": {
                "head":   f"brn_{s}_peasant_headband",
                "torso":  f"brn_{s}_peasant_shirt",
                "gloves": f"brn_{s}_peasant_wraps",
                "legs":   f"brn_{s}_peasant_trousers",
                "feet":   f"brn_{s}_peasant_moccasins",
                "back":   f"brn_{s}_peasant_sap_basket",
                "hold":   {"R": "msh_jungle_hatchet"},
            },
            "mav_bough_gatherer": {
                "head":   f"brn_{s}_bough_sun_brim",
                "torso":  f"brn_{s}_bough_silk_tunic",
                "gloves": f"brn_{s}_bough_grip_cuffs",
                "legs":   f"brn_{s}_bough_leggings",
                "feet":   f"brn_{s}_bough_climb_boots",
                "back":   f"brn_{s}_bough_silk_spools",
                "hold":   {"R": "msh_jungle_machete"},
            },
            "girder_ruin_rigger": {
                "head":   f"brn_{s}_girder_rigger_cap",
                "torso":  f"brn_{s}_girder_rigger_jerkin",
                "gloves": f"brn_{s}_girder_cable_gloves",
                "legs":   f"brn_{s}_girder_harness_trews",
                "feet":   f"brn_{s}_girder_tower_boots",
                "back":   f"brn_{s}_girder_pulley_pack",
                "hold":   {"R": "msh_jungle_hatchet", "L": "msh_jungle_bark_shield"},
            },
            "trade": {
                "head":   f"brn_{s}_trade_hat",
                "torso":  f"brn_{s}_trade_deel",
                "gloves": f"brn_{s}_trade_gauntlets",
                "legs":   f"brn_{s}_trade_trousers",
                "feet":   f"brn_{s}_trade_boots",
                "back":   f"brn_{s}_trade_saddlebag",
                "hold":   {"R": "msh_jungle_baton", "L": "msh_jungle_woven_shield"},
            },
            "talon_skyray_handler": {
                "head":   f"brn_{s}_talon_aviator_hood",
                "torso":  f"brn_{s}_talon_wind_coat",
                "gloves": f"brn_{s}_talon_falconer_gloves",
                "legs":   f"brn_{s}_talon_riding_breeches",
                "feet":   f"brn_{s}_talon_stirrup_boots",
                "back":   f"brn_{s}_talon_lure_pennant",
                "hold":   {"R": "msh_beast_goad_hook_lance", "L": "msh_jungle_leaf_panel_shield"},
            },
            "amazon": {
                "head":   f"brn_{s}_amazon_torc",
                "torso":  f"brn_{s}_amazon_harness",
                "gloves": f"brn_{s}_amazon_claw_bracers",
                "legs":   f"brn_{s}_amazon_kilt",
                "feet":   f"brn_{s}_amazon_boots",
                "back":   f"brn_{s}_amazon_trophy_pelts",
                "hold":   {"R": "msh_jungle_machete", "L": "msh_jungle_woven_shield"},
            },
            "stalker": {
                "head":   f"brn_{s}_stalker_crest",
                "torso":  f"brn_{s}_stalker_harness",
                "gloves": f"brn_{s}_stalker_archery_bracers",
                "legs":   f"brn_{s}_stalker_kilt",
                "feet":   f"brn_{s}_stalker_moccasins",
                "back":   f"brn_{s}_stalker_dart_quiver",
                "hold":   {"L": "msh_beast_canopy_blowgun_bow"},
            },
            "lancer": {
                "head":   f"brn_{s}_lancer_casque",
                "torso":  f"brn_{s}_lancer_hauberk",
                "gloves": f"brn_{s}_lancer_vambraces",
                "legs":   f"brn_{s}_lancer_chaps",
                "feet":   f"brn_{s}_lancer_boots",
                "back":   f"brn_{s}_lancer_pennant_case",
                "hold":   {"R": "msh_beast_goad_hook_lance", "L": "msh_jungle_bark_shield"},
            },
            "land_crab_loyalist_heavy": {
                "head":   f"brn_{s}_crab_carapace_helm",
                "torso":  f"brn_{s}_crab_loyalist_cuirass",
                "gloves": f"brn_{s}_crab_chela_gauntlets",
                "legs":   f"brn_{s}_crab_littoral_tassets",
                "feet":   f"brn_{s}_crab_mangrove_greaves",
                "back":   f"brn_{s}_crab_imperial_shell_pack",
                "hold":   {"R": "msh_izani_crab_boarding_corvus_pike", "L": "msh_jungle_curved_shield"},
            },
            "bai_saltlick_shaman": {
                "head":   f"brn_{s}_shaman_antler_crown",
                "torso":  f"brn_{s}_shaman_ritual_robe",
                "gloves": f"brn_{s}_shaman_bone_cuffs",
                "legs":   f"brn_{s}_shaman_totem_trews",
                "feet":   f"brn_{s}_shaman_quill_boots",
                "back":   f"brn_{s}_shaman_skull_totem",
                "hold":   {"R": "msh_jungle_staff", "L": "msh_jungle_leaf_panel_shield"},
            },
            "cataphract": {
                "head":   f"brn_{s}_cataphract_helm",
                "torso":  f"brn_{s}_cataphract_cuirass",
                "gloves": f"brn_{s}_cataphract_gauntlets",
                "legs":   f"brn_{s}_cataphract_cuisses",
                "feet":   f"brn_{s}_cataphract_boots",
                "back":   f"brn_{s}_cataphract_wing_standard",
                "hold":   {"R": "msh_jungle_straight_sword", "L": "msh_jungle_curved_shield"},
            },
            "noble": {
                "head":   f"brn_{s}_noble_crown",
                "torso":  f"brn_{s}_noble_deel",
                "gloves": f"brn_{s}_noble_cuffs",
                "legs":   f"brn_{s}_noble_trousers",
                "feet":   f"brn_{s}_noble_boots",
                "back":   f"brn_{s}_noble_council_mantle",
                "hold":   {"R": "msh_jungle_straight_sword", "L": "msh_jungle_scabbard"},
            },
        }

    return {
        "id": "beast_riders",
        "godot_native": True,
        "name": "Beast Riders · Mav's Refuge, Girder, Talon & Land-Crab Tribe",
        "note": (
            "Hyperjungle Tlh'aai Confederacy tribes of Mav's Refuge (300–480 m hypertree canopy), Girder, Pinnacle Rock, "
            "and Talon — plus the Iziz-loyalist littoral Land-Crab 13th tribe (LORE.md §6.6): Mongol/Scythian crossover "
            "deel & Pazyryk felt + Apache/Lakota hairpipe bone breastplates, quillwork yokes, animal-totem belts, "
            "quetzal-saurian lamellar, and crimson land-crab carapace lacquer (12 symmetric M+F 1K PBR tiers)."
        ),
        "scale": 1.0,
        "ancestry": {
            "african":   [0.00, 0.15],
            "asian":     [0.50, 0.85],
            "caucasian": [0.10, 0.40],
        },
        "skin": ["#d9ae86", "#c48f62", "#a8744a", "#8c5c38"],
        "hair": ["#d8b56a", "#c49a52", "#a87b3e", "#86602f", "#6a4a26", "#4e3720"],
        "eyes": ["#3b2414", "#5a3a22", "#7a5a2a", "#8a6a2a"],
        "grey": 0.50,
        "beard": 0.30,
        "morph": {
            "muscle": [0.05, 0.65],
            "cheek-bones-decr-incr": [0.05, 0.55],
        },
        "styles": {
            "male": [
                "sonntag78_junglebook_hair",
                "ponytail01",
                "braid01",
                "long01",
                "culturalibre_hair_02",
                "cortu_short_messy_hair",
                "braided_curly_beads4",
                "fourstrandbraid",
                "elvs_unkempt_french_braid",
                "Dreads_with_Fade",
            ],
            "female": [
                "braid01",
                "ponytail01",
                "elvs_double_mh_braid",
                "long01",
                "elvs_lady_hippy_hair",
                "braided_curly_beads4",
                "chrissy_piggies_2025",
                "elvs_unkempt_french_braid",
            ],
        },
        "tiers": BEAST_RIDERS_TIERS,
        "tier_labels": BEAST_RIDERS_TIER_LABELS,
        "outfits": {
            "male": _outfits_for("m"),
            "female": _outfits_for("f"),
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    raw_props = json.loads(PROPS_JSON.read_text(encoding="utf-8"))
    prop_list_src = raw_props["props"] if isinstance(raw_props, dict) and "props" in raw_props else raw_props
    known_props = {p["id"]: p for p in prop_list_src} if isinstance(prop_list_src, list) else dict(prop_list_src)

    with beast_riders_motif_scope():
        print("[beast_riders_native] Compiling 72 mpfb_male Beast Rider garments (12 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_beast_riders_for_sex("m")

        print("[beast_riders_native] Compiling 72 mpfb_female Beast Rider garments (12 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_beast_riders_for_sex("f")

    people_entry = _build_people_entry()
    tier_sum = round(sum(float(w) for _, w in people_entry["tiers"]), 6)
    assert abs(tier_sum - 1.0) < 1e-6, f"Tier shares sum to {tier_sum} != 1.0!"
    assert len(male_items) == 72 and len(female_items) == 72, f"Expected 72M+72F, got {len(male_items)}M+{len(female_items)}F!"

    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
            for hk in ("R", "L"):
                if hk in outf.get("hold", {}):
                    pid = outf["hold"][hk]
                    assert pid in known_props, f"Missing prop {pid} in {sex_key}.{tid}"
                    assert known_props[pid].get("hand") == hk, f"Hand mismatch for {pid}: expected {hk}, got {known_props[pid].get('hand')}"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="beast_riders",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
