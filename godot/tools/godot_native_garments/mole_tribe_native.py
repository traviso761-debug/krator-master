#!/usr/bin/env python3
"""Godot-Native Mole Tribe (`mole_tribe` · *Mōlü-che Yaodong Clans*) Wardrobe Kit (`mole_tribe_native.py`).

Builds the complete arms-matched 100% Godot-native v2 1K PBR + `UV2` beveled wardrobe for `mole_tribe`:
  - `10` symmetric `mpfb_male` + `mpfb_female` tiers x 6 slots = **`120` rigged 1K PBR garments** (`mol_{m,f}_*`)
  - Isolated culture manifest `godot/tools/godot_native_garments/out/mole_tribe_manifest.json`
    (preserves `out/mole_tribe_arms_manifest.json` untouched!)
  - Matches & equips ALL **12 `mole_*` arms** from `mole_tribe_arms_manifest.json` (`mole_spear`,
    `mole_macana_club`, `mole_clava`, `mole_short_sword`, `mole_short_sword_scabbard`, `mole_bow`,
    `mole_arrow` via `mole_bow`, `mole_round_shield`, `mole_oval_shield`, `mole_buckler`,
    `mole_rectangular_shield`, `mole_curved_shield`).

Visual & Cultural Canon (`CROOK-RIA-SCOPE.md` lines 67 & 115 + `mole_tribe_godot_native_arsenal_verified.png`):
  - Sunken-loess *dikengyuan* courtyard clans of `Moleshelf`, speaking Mapuche-shifted *Mōlu-Dungu*
    (`Mōlü-che` mole-folk, `dīpü-yāduwe` deep-yard), herding burrowing *Talpatheres* and running the
    northern overland bypass around `Weeping Valley`.
  - Stepped crimson (`#a42921`), deep slate-indigo (`#233349`), and unbleached cream (`#eae0cf`) *trariwe*
    diamond-cross (*lukutuel*) & *greca* fret tapestries (`makun` ponchos, `chamal` wraps, `trariwe` sashes,
    `trarilonko` silver-coin brow-bands).
  - Warm buff rawhide & coiled basketry wicker cuirasses/pauldrons/vambraces bound with sinew lashings
    and embossed dark-earth burrowing-mole (*Talpathere*) emblems.
  - Hammered iron umbo bosses & corner L-brackets (`metal.iron`) + Mapuche brushed silver *trapelakucha*
    and *tupu* chest-plaques (`metal.paktong.brushed`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/mole_tribe_native.py
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from contextlib import contextmanager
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
    _sobel_height_to_normal,
    compile_godot_garment,
    register_palette,
    srgb_hex_to_lin,
    write_culture_manifest,
)
from garments import core
from garments import paint as paint_mod
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame
from garments.paint import P, B, PN, COTTON, WOOL, leathery
from garments.types.torso import torso_tube, stand_collar, collar_disc, band
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves
from garments.types.footwear import boots
from garments.types.headgear import head_landmarks_exact, crown_band, brim, crest, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette
from garments.types import plate_forge as pf

CULTURE_ID = "mole_tribe"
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
# 1. MŌLÜ-CHE (`mole_tribe`) PALETTE & PATTERN BINDINGS (MATCHING `mole_tribe_godot_native_arsenal_verified.png`)
# ===========================================================================================================
MOL_PALETTE_HEX: Dict[str, str] = {
    "mol_cream":          "#eae0cf",  # Unbleached highland sheep/camelid wool cream
    "mol_warm_ecru":      "#ddd0ba",  # Natural warp-faced ecru
    "mol_crimson":        "#a42921",  # Stepped trariwe cochineal/madder crimson
    "mol_crimson_bright": "#bf382c",  # Bright festive trariwe diamond red
    "mol_indigo":         "#233349",  # Deep Mapuche küpam / trariwe slate-indigo
    "mol_indigo_dark":    "#172233",  # Midnight indigo chupalla & chamal ground
    "mol_loess_ochre":    "#c99238",  # Moleshelf dikengyuan sunken-loess golden ochre
    "mol_rawhide_buff":   "#c9a36d",  # Warm buff stretched rawhide (shield rim & cuirass match)
    "mol_wicker_coil":    "#b68a50",  # Coiled basketry reed/cane wicker
    "mol_sinew_tan":      "#d8be92",  # Pale sinew cross-thong lashings
    "mol_mole_brown":     "#4c3322",  # Tooled dark-earth Talpathere mole emblem brown
    "mol_dark_earth":     "#332116",  # Deep burrow-loam hide & hardwood haft
    "mol_hardwood":       "#6d4329",  # Polished macana / spear hardwood
    "mol_granite":        "#85817b",  # Pecked granite clava grey
    "mol_iron":           "#68707a",  # Hammered iron umbo boss, 12-rivet rim & L-brackets
    "mol_iron_dark":      "#434952",  # Dark forged iron fuller/nasal
    "mol_silver":         "#c8cdd4",  # Brushed Mapuche trapelakucha / tupu / trarilonko silver
    "mol_hawk_cream":     "#e2d8c3",  # Barred steppe-hawk fletching cream
    "mol_hawk_barred":    "#593d28",  # Barred steppe-hawk pinion brown
}

MOL_DISK_PATTERNS: Dict[str, str] = {
    "mol_puna_weave":   "guari/tiguantin-puna-weave",
    "mol_chakana_red":  "reedlake/chakana-textile-red",
    "mol_chakana_terr": "reedlake/chakana-textile-terracotta",
    "mol_basket_coil":  "common/basket-coil",
    "mol_rawhide_pat":  "common/rawhide",
}

_MOL_PROC_PBR: Dict[str, Dict[str, np.ndarray]] = {}
_MOL_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _build_procedural_trariwe_and_mole_patterns(size: int = 512) -> Dict[str, Dict[str, np.ndarray]]:
    """Synthesize crisp 512x512 Mapuche *trariwe* stepped-diamond + *greca* fret tapestry and
    tooled *Talpathere* burrowing-mole rawhide PBR sheets matching `mole_tribe_godot_native_arsenal_verified.png`."""
    if _MOL_PROC_PBR:
        return _MOL_PROC_PBR

    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    u = xx / float(size)
    v = yy / float(size)

    cream = np.array(srgb_hex_to_lin("#eae0cf"), dtype=np.float32)
    ecru = np.array(srgb_hex_to_lin("#d8c8ae"), dtype=np.float32)
    crimson = np.array(srgb_hex_to_lin("#a42921"), dtype=np.float32)
    indigo = np.array(srgb_hex_to_lin("#233349"), dtype=np.float32)
    ochre = np.array(srgb_hex_to_lin("#c99238"), dtype=np.float32)
    buff = np.array(srgb_hex_to_lin("#c9a36d"), dtype=np.float32)
    mole_dk = np.array(srgb_hex_to_lin("#462e1e"), dtype=np.float32)
    loam = np.array(srgb_hex_to_lin("#6e4c32"), dtype=np.float32)

    # --- Sheet A: `mole_tribe/trariwe-cream-crimson` (Stepped diamond-cross + greca fret tapestry) ---
    alb_a = np.broadcast_to(cream, (size, size, 3)).copy()
    # Warp/weft rib grain
    weave = 0.035 * np.sin(2.0 * math.pi * xx / 4.0) + 0.025 * np.cos(2.0 * math.pi * yy / 3.0)

    # Quantized 64x64 textile grid for crisp stepped Mapuche loom pixels
    gx = np.floor(u * 64.0).astype(np.int32) % 16  # 4 repeats across width
    gy = np.floor(v * 64.0).astype(np.int32) % 32  # 2 repeats vertically

    # Central stepped diamond-cross (`lukutuel` / `chakana`) in rows 6..25
    dx = np.abs(gx - 7.5)
    dy = np.abs(gy - 15.5)
    manh = dx + dy
    outer_step = (manh <= 7.2) & (manh >= 5.2)
    inner_fill = manh < 5.2
    cross_arm = ((dx <= 1.6) & (dy <= 3.6)) | ((dy <= 1.6) & (dx <= 3.6))
    center_eye = (dx <= 0.8) & (dy <= 0.8)

    alb_a[outer_step] = indigo
    alb_a[inner_fill] = crimson
    alb_a[cross_arm] = cream
    alb_a[center_eye] = indigo

    # Top & bottom stepped `greca` key-fret borders (gy in 1..4 and 27..30)
    border_band = ((gy >= 1) & (gy <= 4)) | ((gy >= 27) & (gy <= 30))
    alb_a[border_band] = ecru
    bx = gx % 8
    by = np.where(gy <= 4, gy - 1, 30 - gy)
    greca_on = (
        border_band
        & (
            (by == 0)
            | ((by == 1) & (bx <= 5))
            | ((by == 2) & ((bx == 0) | ((bx >= 3) & (bx <= 5))))
            | ((by == 3) & ((bx <= 2) | (bx == 5)))
        )
    )
    alb_a[greca_on] = indigo
    # Narrow crimson guard stripes at gy == 0, 5, 26, 31
    guard = (gy == 0) | (gy == 5) | (gy == 26) | (gy == 31)
    guard_col = np.where(((gx // 2) % 2 == 0)[..., None], crimson, ochre)
    alb_a = np.where(guard[..., None], guard_col, alb_a)

    alb_a = np.clip(alb_a * (1.0 + weave[..., None]), 0.0, 1.0)
    hgt_a = 0.35 * weave + 0.30 * outer_step.astype(np.float32) + 0.25 * inner_fill.astype(np.float32) + 0.28 * greca_on.astype(np.float32)
    nrm_a = _sobel_height_to_normal(hgt_a, strength=2.2)
    rgh_a = np.full((size, size), 0.82, dtype=np.float32) - 0.05 * weave

    # --- Sheet B: `mole_tribe/talpathere-rawhide` (Tooled buff rawhide + burrowing Talpathere mole emblem) ---
    alb_b = np.broadcast_to(buff, (size, size, 3)).copy()
    grain = 0.03 * np.sin(u * 90.0 + 1.7 * np.cos(v * 70.0)) + 0.02 * np.cos(v * 130.0)

    # Tile 2x2 embossed mole medallions with stepped rawhide borders
    lu = (u * 2.0) % 1.0 - 0.5
    lv = (v * 2.0) % 1.0 - 0.5
    # Arching earth burrow mound beneath mole
    mound_arch = (lv > 0.08 + 0.22 * (lu * lu * 4.0)) & (lv < 0.36) & (np.abs(lu) < 0.42)
    mound_furrow = mound_arch & (((np.floor((lv - 0.10) * 28.0).astype(np.int32) + np.floor(lu * 18.0).astype(np.int32)) % 2) == 0)
    # Mole ovoid body + tapered snout (-lu) + fore-digging claws
    body_ell = (((lu - 0.03) / 0.24) ** 2 + ((lv + 0.01) / 0.14) ** 2) <= 1.0
    snout_cone = (lu >= -0.34) & (lu <= -0.15) & (np.abs(lv + 0.02 - 0.12 * (lu + 0.20)) <= 0.075 * (1.0 - (-0.15 - lu) / 0.22))
    fore_claw = (((lu + 0.17) / 0.09) ** 2 + ((lv - 0.10) / 0.055) ** 2) <= 1.0
    mole_mask = body_ell | snout_cone | fore_claw
    claw_tines = fore_claw & (lu < -0.19) & ((np.floor((lv - 0.05) * 60.0).astype(np.int32) % 2) == 0)
    # Top/bottom stitched sinew & greca rawhide frame
    rim_band = (np.abs(lv) > 0.40) | (np.abs(lu) > 0.43)
    stitch = rim_band & (((np.floor(u * 48.0).astype(np.int32) + np.floor(v * 48.0).astype(np.int32)) % 2) == 0)

    alb_b[mound_arch] = loam
    alb_b[mound_furrow] = buff * 0.82
    alb_b[mole_mask] = mole_dk
    alb_b[claw_tines] = np.array(srgb_hex_to_lin("#dfd2b8"), dtype=np.float32)
    alb_b[rim_band] = loam * 0.90
    alb_b[stitch] = np.array(srgb_hex_to_lin("#e0caa0"), dtype=np.float32)
    alb_b = np.clip(alb_b * (1.0 + grain[..., None]), 0.0, 1.0)

    hgt_b = (
        0.25 * grain
        + 0.55 * mole_mask.astype(np.float32)
        + 0.35 * mound_arch.astype(np.float32)
        - 0.20 * mound_furrow.astype(np.float32)
        + 0.40 * stitch.astype(np.float32)
    )
    nrm_b = _sobel_height_to_normal(hgt_b, strength=2.8)
    rgh_b = np.where(mole_mask, 0.46, 0.62).astype(np.float32)

    _MOL_PROC_PBR["mole_tribe/trariwe-cream-crimson"] = {"albedo_lin": alb_a, "normal_xyz": nrm_a, "roughness": rgh_a}
    _MOL_PROC_PBR["mole_tribe/talpathere-rawhide"] = {"albedo_lin": alb_b, "normal_xyz": nrm_b, "roughness": rgh_b}
    return _MOL_PROC_PBR


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        return rp
    return None


def _mol_load_pattern_pbr(rel_path: str, size: int = 512) -> Optional[Dict[str, np.ndarray]]:
    proc = _build_procedural_trariwe_and_mole_patterns(512)
    if rel_path in proc:
        src = proc[rel_path]
        if size == 512:
            return src
        alb_u8 = np.rint(np.clip(src["albedo_lin"], 0.0, 1.0) * 255.0).astype(np.uint8)
        alb_r = np.asarray(Image.fromarray(alb_u8).resize((size, size), Image.BILINEAR), dtype=np.float32) / 255.0
        n_u8 = np.rint((src["normal_xyz"] * 0.5 + 0.5) * 255.0).astype(np.uint8)
        n_r = np.asarray(Image.fromarray(n_u8).resize((size, size), Image.BILINEAR), dtype=np.float32) / 255.0 * 2.0 - 1.0
        n_r /= np.maximum(np.linalg.norm(n_r, axis=-1, keepdims=True), 1e-6)
        r_u8 = np.rint(np.clip(src["roughness"], 0.0, 1.0) * 255.0).astype(np.uint8)
        r_r = np.asarray(Image.fromarray(r_u8).resize((size, size), Image.BILINEAR), dtype=np.float32) / 255.0
        return {"albedo_lin": alb_r, "normal_xyz": n_r, "roughness": r_r}
    return _ORIG_LOAD_PATTERN_PBR(rel_path, size=size)


_ORIG_LOAD_PATTERN_PBR = _compiler.load_pattern_pbr


def _sample_mol_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.22) -> np.ndarray:
    if key not in _MOL_MOTIF_CACHE:
        proc = _build_procedural_trariwe_and_mole_patterns(512)
        if key == "mol_trariwe":
            _MOL_MOTIF_CACHE[key] = proc["mole_tribe/trariwe-cream-crimson"]["albedo_lin"]
        elif key == "mol_talpathere":
            _MOL_MOTIF_CACHE[key] = proc["mole_tribe/talpathere-rawhide"]["albedo_lin"]
        else:
            rel = MOL_DISK_PATTERNS[key]
            ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
            assert ap is not None, f"Missing pattern {rel}"
            px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
            _MOL_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _MOL_MOTIF_CACHE[key]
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
def mole_motif_scope():
    for k, rel in MOL_DISK_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None:
            raise FileNotFoundError(f"Missing disk pattern {rel} for {k}")
    _build_procedural_trariwe_and_mole_patterns(512)
    register_palette(MOL_PALETTE_HEX)
    orig_motif = paint_mod.motif
    orig_pat_loader = _compiler.load_pattern_pbr

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in ("mol_trariwe", "mol_talpathere") or base in MOL_DISK_PATTERNS:
            return _sample_mol_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    _compiler.load_pattern_pbr = _mol_load_pattern_pbr
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        _compiler.load_pattern_pbr = orig_pat_loader


# ===========================================================================================================
# 2. ZERO-CLIPPING / ZERO-FLOATING GEOMETRY & PBR HELPERS (`garments-and-armor.md`)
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


def _mol_sleeves(gid: str, paint: Any, ease: float = 0.016, ease_end: float = 0.0078, f_end: float = 0.84, rows: int = 14, n: int = 28) -> List[Part]:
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


def _proud_shawl(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.092, scallop: float = 0.0, clearance: float = 0.0098) -> Part:
    """Wide Mapuche *makun* poncho yoke / collar (`role='band'`, clamped medial to acromion)."""
    sh = collar_disc(name, min(float(width), 0.122), paint, drop=min(float(drop), 0.104),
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
    """Snap `|x| ~ x_off` silver *tupu* / *trapelakucha* / iron umbo boss onto surface at `+4 mm`."""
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
    pt = rosette(name, p_ctr, n_out, side_v, float(radius), paint, n=16, thick=0.010)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _trapelakucha_pectoral(gid: str, silver_paint: Any, host_parts: Any) -> List[Part]:
    """Sculpted 3D Mapuche *tupu* shawl-pin disc + 3-tier articulated silver *trapelakucha* chest-plaques."""
    z_top_pin = 0.72 * core.TOP + 0.28 * core.WAIST
    z_mid = 0.54 * core.TOP + 0.46 * core.WAIST
    z_bot_cross = 0.36 * core.TOP + 0.64 * core.WAIST
    tupu = _centerline_disc(f"{gid}_tupu_pin", z_top_pin, 0.028, silver_paint, host_parts)
    mid_plaque = _centerline_disc(f"{gid}_trapela_mid", z_mid, 0.024, silver_paint, host_parts)
    bot_plaque = _centerline_disc(f"{gid}_trapela_cross", z_bot_cross, 0.032, silver_paint, host_parts)
    l_pendant = _centerline_disc(f"{gid}_trapela_pendL", z_bot_cross - 0.022, 0.012, silver_paint, host_parts, x_off=-0.024)
    r_pendant = _centerline_disc(f"{gid}_trapela_pendR", z_bot_cross - 0.022, 0.012, silver_paint, host_parts, x_off=0.024)
    pts = [tupu, mid_plaque, bot_plaque, l_pendant, r_pendant]
    _tag_pbr(pts, metallic=0.94, roughness=0.22)
    return pts


def _mol_cuff_wraps(gid: str, paint: Any, f0: float = 0.48, f1: float = 0.95, add_bangles: bool = False, bangle_paint: Any = None) -> List[Part]:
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
            for kb, fb in enumerate((0.66, 0.83)):
                bg = sleeve(f"{gid}_bangle{kb}_{side[0]}", side, bangle_paint, f0=fb - 0.04, f1=fb + 0.04,
                            ease=0.0162, flare=0.001, rows=4, n=28)
                bg.role = "cuff"
                bg.side = side[0]
                _tag_pbr(bg, metallic=0.92, roughness=0.24)
                out.append(bg)
    return out


def _mol_sealed_gloves(gid: str, cuff_paint: Any, hand_paint: Any, finger_paint: Any = None, f0: float = 0.44, ease: float = 0.0155) -> List[Part]:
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


def _mol_trousers(gid: str, paint: Any, ease: float = 0.012, ease_end: float = 0.0078, bag: float = 0.006, cuff: Optional[float] = None) -> List[Part]:
    cuff_use = (core.ANKLE + 0.026) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.020)
    return pts


def _mol_boots(gid: str, sole_paint: Any, shaft_paint: Any, cuff_paint: Any = None, top: float = 0.36, ease_top: float = 0.0090) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, shaft_paint, top=top, ease_top=ease_top, cuff_paint=cuff_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.0005)
    return bt


def _spherical_skull_dome(
    name: str,
    paint: Any,
    f_brow: float = 0.64,
    f_low: float = -0.09,
    ease: float = 0.0175,
    crown_lift: float = 0.0180,
    rows: int = 16,
    n: int = 40,
) -> Part:
    """Spherical center-fixed cranium dome (`<= +20 mm` above skull apex — zero ogive spire!)."""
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


def _nose_safe_dust_veil(name: str, paint: Any, f_top: float, f_bot: float = -0.12, span_pi: float = 0.56, clearance: float = 0.0195) -> Part:
    """Outside-in raycast lower-face loess dust-veil (`>= +19.5 mm` nose clearance, `covers_face=True`)."""
    a, b, up, bk, left = head_frame()
    fwd = -bk
    rgt = -left
    h_span = max(0.16, float(b[2] - a[2]))
    R_v, C_v = 12, 25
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
            r_skin = float(h_hit) if (h_hit is not None and 0.035 < h_hit < 0.190) else 0.114
            drape = 0.0040 * (vf ** 1.25) * (0.5 + 0.5 * math.cos(az * 8.0))
            Q[ri, cj] = c_ax + d_r * (r_skin + clearance + drape)
    return Part(name, Q, False, ["body"] * R_v, paint, rigid_joint="Head")


def _scapula_war_cape(gid: str, paint: Any, z_hem: Optional[float] = None) -> Part:
    """Gate 5B/5D clean pure-cloth dorsal cape (`closed=False`, zero rigid subparts, monotonic posterior slope)."""
    zt = core.SHOULDER - 0.006
    zb = (core.CROTCH - 0.04) if z_hem is None else float(z_hem)
    R_c, C_c = 14, 19
    Q = np.zeros((R_c, C_c, 3), dtype=np.float64)
    y_prev_mid = -999.0
    for ri in range(R_c):
        v = ri / float(R_c - 1)
        zz = zt * (1.0 - v) + zb * v
        hw = 0.145 + 0.095 * (v ** 0.90)
        xs = np.linspace(-hw, hw, C_c)
        ro_mid = np.array([0.0, 0.36, min(zz, core.TOP - 0.02)], dtype=np.float64)
        hd_mid = first_hit(ro_mid, np.array([0.0, -1.0, 0.0]), maxd=0.34, bvh=core.BVH_T)
        y_skin_m = (0.36 - float(hd_mid)) if hd_mid is not None else 0.105
        y_base = max(y_prev_mid + 0.0025, y_skin_m + 0.018 + 0.058 * (v ** 1.15))
        y_prev_mid = y_base
        for cj, xx in enumerate(xs):
            u_x = xx / max(hw, 1e-4)
            pleat = 0.0035 * math.cos(u_x * 4.0 * math.pi) * min(1.0, v * 2.0)
            wrap_y = -0.016 * (u_x * u_x) * (1.0 - 0.55 * v)
            Q[ri, cj] = [xx, y_base + wrap_y + pleat, zz]
    cp = Part(f"{gid}_cape", Q, False, ["body"] * R_c, paint, role="drape")
    cp.no_conform = True
    return cp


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
    name: str, p_mount: np.ndarray, dz: float, dx: float, size: Tuple[float, float, float], paint: Any, sink: float = 0.0028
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


def _mol_compile(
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
    ckpt_env = os.environ.get("KRATOR_GNAT_CHECKPOINT", "")
    ckpt_key = f"{core.BODY_ID}:{gid}"
    if ckpt_env and Path(ckpt_env).is_file():
        try:
            ck_map = json.loads(Path(ckpt_env).read_text(encoding="utf-8"))
            if ckpt_key in ck_map:
                cached_ent = ck_map[ckpt_key]
                glb_p = GODOT_CHAR_DIR / cached_ent["glb"]
                if glb_p.is_file() and glb_p.with_suffix(".gshapes.bin").is_file():
                    return cached_ent
        except Exception:
            pass

    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d["disable_auto_band_metal"] = True
        pt.pbr = pbr_d

    ent: Optional[Dict[str, Any]] = None
    for attempt in range(8):
        try:
            ent = compile_godot_garment(
                gid=gid,
                label=label,
                slot=slot,
                parts=flat_pts,
                culture=CULTURE_ID,
                covers_hair=covers_hair,
                covers_face=covers_face,
                legged=legged,
                open_torso=open_torso,
            )
            break
        except MemoryError:
            _compiler._PATTERN_PBR_CACHE.clear()
            _compiler._LIB_PBR_CACHE.clear()
            gc.collect()
            if attempt == 7:
                raise
            time.sleep(2.5 + attempt * 1.5)
        finally:
            for ext in (".glb", ".morph.bin"):
                tmp_p = core.ROOT / "pieces" / core.BODY_ID / f"{gid}{ext}"
                if tmp_p.exists():
                    tmp_p.unlink()
    assert ent is not None
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
    if len(_compiler._LIB_PBR_CACHE) > 12:
        _compiler._LIB_PBR_CACHE.clear()
    gc.collect()
    if ckpt_env:
        ck_p = Path(ckpt_env)
        ck_map = json.loads(ck_p.read_text(encoding="utf-8")) if ck_p.is_file() else {}
        ck_map[ckpt_key] = ent
        ck_p.write_text(json.dumps(ck_map), encoding="utf-8")
    return ent


# ===========================================================================================================
# 3. TEN SYMMETRIC M+F TIERS (`120` GARMENTS `mol_{m,f}_*`) MATCHING ALL 12 `mole_*` ARMS
# ===========================================================================================================
MOLE_TIERS: List[List[Any]] = [
    ["dikengyuan_loess_delver",      0.14],
    ["talpathere_burrow_herder",     0.13],
    ["trariwe_loom_weaver",          0.12],
    ["weeping_bypass_caravaneer",    0.11],
    ["wicker_oval_spearman",         0.11],
    ["macana_buckler_brave",         0.10],
    ["granite_clava_breaker",        0.08],
    ["gladius_rect_vanguard",        0.08],
    ["gullwing_steppe_archer",       0.08],
    ["lonko_curved_shield_warleader", 0.05],
]

MOLE_TIER_LABELS: Dict[str, str] = {
    "dikengyuan_loess_delver":       "Dikengyuan Sunken-Loess Courtyard Delver",
    "talpathere_burrow_herder":      "Mōlü-che Talpathere Burrow-Herd Drover",
    "trariwe_loom_weaver":           "Trariwe Tapestry & Silver Trapelakucha Weaver",
    "weeping_bypass_caravaneer":     "Weeping-Valley Overland Bypass Caravaneer",
    "wicker_oval_spearman":          "Greca-Basketry Oval-Shield Clan Spearman",
    "macana_buckler_brave":          "Hardwood Macana & Iron-Rim Buckler Brave",
    "granite_clava_breaker":         "Rawhide-Bound Granite Clava & Iron-Umbo Breaker",
    "gladius_rect_vanguard":         "Trariwe-Hilt Gladius & Iron-Cornered Shield Vanguard",
    "gullwing_steppe_archer":        "Double-Reflexed Gull-Wing Steppe Bowyer",
    "lonko_curved_shield_warleader": "Lonko Trapelakucha & Cambered-Shield Warleader",
}


def build_mole_tribe_for_sex(sex: str) -> List[Dict[str, Any]]:
    entries: List[Dict[str, Any]] = []
    a_h, b_h, up_h, bk_h, left_h, _, f_ey, _, _, _ = head_landmarks_exact()
    fwd_h = -bk_h
    rgt_h = -left_h
    h_span = max(0.16, float(b_h[2] - a_h[2]))

    # Shared culturally matched paints
    p_iron = P("mol_iron", 0.03, fabric="metal.iron")
    p_iron_dk = P("mol_iron_dark", 0.03, fabric="metal.steel.hammered")
    p_silver = P("mol_silver", 0.02, fabric="metal.paktong.brushed")
    p_rawhide = leathery(P("mol_rawhide_buff", 0.04, [], [
        PN(0.0, 1.0, "mol_rawhide_pat", "mol_sinew_tan", "mol_rawhide_buff", 0.22),
    ], fabric="leather.cuir_bouilli"))
    p_mole_hide = leathery(P("mol_rawhide_buff", 0.03, [], [
        PN(0.0, 1.0, "mol_talpathere", "mol_mole_brown", "mol_rawhide_buff", 0.22),
    ], fabric="leather.cuir_bouilli"))
    p_wicker = P("mol_wicker_coil", 0.04, [], [
        PN(0.0, 1.0, "mol_basket_coil", "mol_sinew_tan", "mol_wicker_coil", 0.22),
    ], fabric="straw.reed.plaited")
    p_dark_hide = leathery(P("mol_dark_earth", 0.05, fabric="leather.polished"))
    p_hardwood = leathery(P("mol_hardwood", 0.04, fabric="leather.cuir_bouilli"))
    p_trariwe_cream = P("mol_cream", 0.04, [
        B("bottom", 0.0, 0.22, "mol_trariwe", "mol_crimson", "mol_cream", 0.16),
        B("top", 0.0, 0.08, "mol_puna_weave", "mol_indigo", "mol_cream", 0.14),
    ], [PN(0.18, 0.88, "mol_trariwe", "mol_crimson", "mol_cream", 0.24)], fabric="cloth.wool.fulled")
    p_trariwe_crimson = P("mol_crimson", 0.04, [
        B("bottom", 0.0, 0.22, "mol_puna_weave", "mol_cream", "mol_indigo", 0.16),
    ], [PN(0.12, 0.90, "mol_chakana_red", "mol_cream", "mol_crimson", 0.22)], fabric="cloth.wool.fulled")
    p_chamal_indigo = P("mol_indigo", 0.04, [
        B("bottom", 0.0, 0.20, "mol_trariwe", "mol_crimson", "mol_cream", 0.15),
    ], [PN(0.18, 0.88, "mol_puna_weave", "mol_cream", "mol_indigo", 0.20)], fabric="cloth.wool.fulled")
    p_hawk_plume = P("mol_hawk_cream", 0.04, [
        B("top", 0.0, 0.35, "solid", "mol_hawk_barred"),
        B("bottom", 0.0, 0.22, "solid", "mol_crimson"),
    ], fabric="plumage.feathers.raptor")

    # ===================================================================================================
    # TIER 1: `dikengyuan_loess_delver` (0.14) — `mole_macana_club`
    # ===================================================================================================
    t1_hb = crown_band(f"mol_{sex}_loess_trarilonko_bd", p_trariwe_crimson, f0=0.62, f1=0.76, ease=0.0185, flare=0.006, rows=5, n=40)
    _tag_pbr(t1_hb, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.68)
    entries.append(_mol_compile(f"mol_{sex}_loess_trarilonko", "Stepped-Crimson Trarilonko Brow-Band", "head",
                                [t1_hb], covers_hair=False))

    p_t1_tunic = P("mol_loess_ochre", 0.05, [
        B("bottom", 0.0, 0.20, "mol_chakana_terr", "mol_cream", "mol_mole_brown", 0.16),
    ], [PN(0.20, 0.86, "mol_puna_weave", "mol_cream", "mol_loess_ochre", 0.18)], fabric=WOOL)
    t1_trunk = torso_tube(f"mol_{sex}_dikengyuan_tunic_tr", core.CROTCH + 0.015, core.TOP - 0.004, ease=0.023,
                          paint=p_t1_tunic, n=48, hang_from=core.WAIST - 0.02, flare=0.042, rows=19)
    _tag_pbr(t1_trunk, pattern="reedlake/chakana-textile-terracotta", pat_albedo_mix=0.45)
    t1_slv = _mol_sleeves(f"mol_{sex}_dikengyuan_tunic", P("mol_cream", 0.05, fabric=COTTON), f_end=0.48, rows=9)
    _pre_expand_trunk_for_sleeves(t1_trunk, t1_slv)
    t1_yoke = _proud_shawl(f"mol_{sex}_dikengyuan_yoke", 0.108, p_rawhide, [t1_trunk], drop=0.082)
    _tag_pbr(t1_yoke, pattern="common/rawhide", pat_albedo_mix=0.55)
    t1_belt = _proud_belt(f"mol_{sex}_dikengyuan_belt", core.WAIST - 0.044, core.WAIST + 0.024, p_trariwe_crimson, [t1_trunk])
    _tag_pbr(t1_belt, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.72)
    t1_bkl = _centerline_disc(f"mol_{sex}_dikengyuan_bkl", float(t1_belt.P[:, :, 2].mean()), 0.020, p_iron, [t1_belt])
    entries.append(_mol_compile(f"mol_{sex}_dikengyuan_tunic", "Dikengyuan Loess-Ochre Courtyard Tunic & Trariwe Belt", "torso",
                                [t1_trunk, stand_collar(f"mol_{sex}_dikengyuan_tunic", p_trariwe_crimson, high=0.026), *t1_slv, t1_yoke, t1_belt, t1_bkl]))

    t1_glv = _mol_cuff_wraps(f"mol_{sex}_sinew_delver_wraps", p_rawhide, f0=0.44, f1=0.95)
    _tag_pbr(t1_glv, pattern="common/rawhide", pat_albedo_mix=0.58)
    entries.append(_mol_compile(f"mol_{sex}_sinew_delver_wraps", "Sinew-Lashed Rawhide Loess-Delver Wraps", "gloves", t1_glv))

    p_t1_legs = P("mol_mole_brown", 0.05, [B("bottom", 0.0, 0.16, "mol_puna_weave", "mol_cream", "mol_crimson", 0.14)], fabric=WOOL)
    t1_legs = _mol_trousers(f"mol_{sex}_loess_courtyard_trews", p_t1_legs, bag=0.008)
    _tag_pbr(t1_legs, pattern="guari/tiguantin-puna-weave", pat_albedo_mix=0.28)
    entries.append(_mol_compile(f"mol_{sex}_loess_courtyard_trews", "Earth-Wool Dikengyuan Courtyard Trews", "legs", t1_legs, legged=True))

    t1_ft = _mol_boots(f"mol_{sex}_rawhide_ojota_boots", p_dark_hide, p_rawhide, cuff_paint=p_trariwe_crimson, top=0.34)
    _tag_pbr(t1_ft, pattern="common/rawhide", pat_albedo_mix=0.48)
    entries.append(_mol_compile(f"mol_{sex}_rawhide_ojota_boots", "Sinew-Bound Rawhide Courtyard Boots", "feet", t1_ft))

    t1_pad, t1_anc = _dorsal_pad(f"mol_{sex}_coiled_loess_hod", p_rawhide, size=(0.19, 0.042, 0.23), host_torso=t1_trunk)
    t1_hod, t1_hc = _dorsal_box(f"mol_{sex}_loess_hod_basket", t1_anc, dz=0.01, dx=0.0, width=0.19, height=0.26, depth=0.085, paint=p_wicker)
    _tag_pbr(t1_hod, pattern="common/basket-coil", pat_albedo_mix=0.72)
    t1_rim_t = tube(f"mol_{sex}_hod_rim", [t1_hc + np.array([-0.09, 0.01, 0.13]), t1_hc + np.array([0.09, 0.01, 0.13])],
                    0.014, p_rawhide, n=10, rigid_joint="Spine2")
    entries.append(_mol_compile(f"mol_{sex}_coiled_loess_hod", "Coiled-Basketry Loess Hod & Rawhide Frame", "back",
                                _lock_dorsal([*t1_pad, t1_hod, t1_rim_t])))

    # ===================================================================================================
    # TIER 2: `talpathere_burrow_herder` (0.13) — `mole_spear` (2H)
    # ===================================================================================================
    t2_crown = _spherical_skull_dome(f"mol_{sex}_chupalla_crown", p_wicker, f_brow=0.66, f_low=0.18, ease=0.0175, crown_lift=0.018)
    t2_brim = brim(f"mol_{sex}_chupalla_brim", 0.65, 0.088, p_wicker, ease=0.020, rows=5, n=42, droop=0.010)
    t2_band = crown_band(f"mol_{sex}_chupalla_band", p_trariwe_crimson, f0=0.64, f1=0.74, ease=0.0215, flare=0.004, rows=4, n=42)
    _tag_pbr([t2_crown, t2_brim], pattern="common/basket-coil", pat_albedo_mix=0.72)
    _tag_pbr(t2_band, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.75)
    entries.append(_mol_compile(f"mol_{sex}_brimmed_straw_chupalla", "Plaited Coiled-Straw Chupalla & Trariwe Hatband", "head",
                                [t2_crown, t2_brim, t2_band], covers_hair=True))

    t2_trunk = torso_tube(f"mol_{sex}_herder_makun_tr", core.KNEE + 0.045, core.TOP - 0.004, ease=0.024,
                          paint=p_trariwe_cream, n=48, hang_from=core.WAIST - 0.02, flare=0.062, rows=21)
    _tag_pbr(t2_trunk, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.68)
    t2_slv = _mol_sleeves(f"mol_{sex}_herder_makun_poncho", P("mol_warm_ecru", 0.04, fabric=WOOL))
    _pre_expand_trunk_for_sleeves(t2_trunk, t2_slv)
    t2_poncho_yoke = _proud_shawl(f"mol_{sex}_herder_makun_yoke", 0.118, p_trariwe_crimson, [t2_trunk], drop=0.098, scallop=0.010)
    _tag_pbr(t2_poncho_yoke, pattern="guari/tiguantin-puna-weave", pat_albedo_mix=0.72)
    t2_belt = _proud_belt(f"mol_{sex}_herder_makun_belt", core.WAIST - 0.044, core.WAIST + 0.026, p_mole_hide, [t2_trunk])
    t2_med = _centerline_disc(f"mol_{sex}_herder_mole_boss", float(t2_belt.P[:, :, 2].mean()), 0.028, p_mole_hide, [t2_belt])
    _tag_pbr([t2_belt, t2_med], pattern="mole_tribe/talpathere-rawhide", pat_albedo_mix=0.78)
    entries.append(_mol_compile(f"mol_{sex}_herder_makun_poncho", "Unbleached Cream Makun Poncho & Talpathere Belt", "torso",
                                [t2_trunk, stand_collar(f"mol_{sex}_herder_makun_poncho", p_chamal_indigo, high=0.028), *t2_slv, t2_poncho_yoke, t2_belt, t2_med]))

    t2_glv = _mol_cuff_wraps(f"mol_{sex}_rawhide_herder_cuffs", p_mole_hide, f0=0.48, f1=0.95)
    _tag_pbr(t2_glv, pattern="mole_tribe/talpathere-rawhide", pat_albedo_mix=0.62)
    entries.append(_mol_compile(f"mol_{sex}_rawhide_herder_cuffs", "Tooled Talpathere-Rawhide Herder Cuffs", "gloves", t2_glv))

    t2_legs = _mol_trousers(f"mol_{sex}_chamal_herder_leggings", p_chamal_indigo, bag=0.008)
    _tag_pbr(t2_legs, pattern="guari/tiguantin-puna-weave", pat_albedo_mix=0.35)
    entries.append(_mol_compile(f"mol_{sex}_chamal_herder_leggings", "Indigo Chamal-Trimmed Herder Leggings", "legs", t2_legs, legged=True))

    p_mole_fur = P("mol_mole_brown", 0.05, fabric="fur.sable.sheared")
    t2_ft = _mol_boots(f"mol_{sex}_talpathere_hide_boots", p_dark_hide, p_rawhide, cuff_paint=p_mole_fur, top=0.38)
    _tag_pbr(t2_ft, pattern="common/rawhide", pat_albedo_mix=0.50)
    entries.append(_mol_compile(f"mol_{sex}_talpathere_hide_boots", "Talpathere-Pelt Cuffed Steppe Herder Boots", "feet", t2_ft))

    t2_pad, t2_anc = _dorsal_pad(f"mol_{sex}_burrow_gourd_pack", p_wicker, size=(0.18, 0.040, 0.22), host_torso=t2_trunk)
    t2_pan, _ = _dorsal_box(f"mol_{sex}_fodder_pannier", t2_anc, dz=0.02, dx=-0.035, width=0.13, height=0.22, depth=0.075, paint=p_wicker)
    _tag_pbr([*t2_pad, t2_pan], pattern="common/basket-coil", pat_albedo_mix=0.68)
    t2_gourd, _ = _mount_blob_on_pad(f"mol_{sex}_water_gourd", t2_anc, dz=-0.03, dx=0.052, size=(0.11, 0.085, 0.16), paint=p_mole_hide)
    _tag_pbr(t2_gourd, pattern="mole_tribe/talpathere-rawhide", pat_albedo_mix=0.65)
    entries.append(_mol_compile(f"mol_{sex}_burrow_gourd_pack", "Coiled Fodder Pannier & Tooled Rawhide Gourd", "back",
                                _lock_dorsal([*t2_pad, t2_pan, t2_gourd])))

    # ===================================================================================================
    # TIER 3: `trariwe_loom_weaver` (0.12) — `mole_clava` + Mapuche silver `trapelakucha` / `tupu`!
    # ===================================================================================================
    t3_band = crown_band(f"mol_{sex}_llenzoken_band", p_chamal_indigo, f0=0.62, f1=0.77, ease=0.0185, flare=0.006, rows=5, n=42)
    _tag_pbr(t3_band, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.72)
    t3_coins = []
    ring_m3 = t3_band.P[2]
    for ci_k in range(0, 42, 6):
        p_c = ring_m3[ci_k]
        out_c = p_c - (a_h + up_h * (0.68 * h_span))
        out_c[2] = 0.0
        out_c /= max(float(np.linalg.norm(out_c)), 1e-6)
        sd_c = np.cross(up_h, out_c)
        sd_c /= max(float(np.linalg.norm(sd_c)), 1e-6)
        cn = rosette(f"mol_{sex}_trarilonko_coin_{ci_k}", p_c + out_c * 0.004, out_c, sd_c, radius=0.011, paint=p_silver, n=12, thick=0.005, rigid_joint="Head")
        _tag_pbr(cn, metallic=0.94, roughness=0.22)
        t3_coins.append(cn)
    entries.append(_mol_compile(f"mol_{sex}_silver_llenzoken_band", "Silver-Coin Trarilonko Tapestry Headband", "head",
                                [t3_band, *t3_coins], covers_hair=False))

    t3_trunk = torso_tube(f"mol_{sex}_kupan_tunic_tr", core.WAIST - 0.054, core.TOP - 0.004, ease=0.023,
                          paint=p_chamal_indigo, n=48, rows=18)
    _tag_pbr(t3_trunk, pattern="guari/tiguantin-puna-weave", pat_albedo_mix=0.52)
    t3_slv = _mol_sleeves(f"mol_{sex}_kupan_trapelakucha_tunic", p_trariwe_cream)
    _tag_pbr(t3_slv, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.58)
    _pre_expand_trunk_for_sleeves(t3_trunk, t3_slv)
    t3_shawl = _proud_shawl(f"mol_{sex}_ikulla_shawl", 0.116, p_trariwe_crimson, [t3_trunk], drop=0.092)
    _tag_pbr(t3_shawl, pattern="reedlake/chakana-textile-red", pat_albedo_mix=0.68)
    t3_sash = _proud_belt(f"mol_{sex}_trariwe_waist_sash", core.WAIST - 0.048, core.WAIST + 0.032, p_trariwe_cream, [t3_trunk, t3_shawl])
    _tag_pbr(t3_sash, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.82)
    t3_silver = _trapelakucha_pectoral(f"mol_{sex}_weaver", p_silver, [t3_trunk, t3_shawl, t3_sash])
    entries.append(_mol_compile(f"mol_{sex}_kupan_trapelakucha_tunic", "Indigo Küpam Tunic & Silver Trapelakucha Pectoral", "torso",
                                [t3_trunk, stand_collar(f"mol_{sex}_kupan_trapelakucha_tunic", p_trariwe_cream, high=0.026), *t3_slv, t3_shawl, t3_sash, *t3_silver]))

    t3_glv = _mol_cuff_wraps(f"mol_{sex}_silver_loom_bangles", p_trariwe_crimson, f0=0.52, f1=0.94, add_bangles=True, bangle_paint=p_silver)
    _tag_pbr(t3_glv[0], pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.68)
    entries.append(_mol_compile(f"mol_{sex}_silver_loom_bangles", "Trariwe Cuffs & Chased Mapuche Silver Bangles", "gloves", t3_glv))

    t3_skirt = pf.forged_pteruges_skirt(f"mol_{sex}_trariwe_chamal_skirt", p_chamal_indigo, P("mol_cream", 0.04, fabric=WOOL),
                                        metal_trim_paint=p_silver, z_bot=core.KNEE - 0.015, n_straps=18, with_tassets=False)
    for pt in t3_skirt:
        pt.paint = p_chamal_indigo if "pteruges" in pt.name else P("mol_cream", 0.04, fabric=WOOL)
    _tag_pbr(t3_skirt[-1], pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.65, metallic=0.0, roughness=0.82)
    entries.append(_mol_compile(f"mol_{sex}_trariwe_chamal_skirt", "Pleated Indigo & Stepped-Crimson Chamal Wrap-Skirt", "legs", t3_skirt, legged=True))

    t3_ft = _mol_boots(f"mol_{sex}_woven_cuff_moccasins", p_dark_hide, p_dark_hide, cuff_paint=p_trariwe_cream, top=0.34)
    _tag_pbr(t3_ft, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.45)
    entries.append(_mol_compile(f"mol_{sex}_woven_cuff_moccasins", "Trariwe-Cuffed Soft Leather Loom Moccasins", "feet", t3_ft))

    t3_pad, t3_anc = _dorsal_pad(f"mol_{sex}_backstrap_loom_roll", p_trariwe_cream, size=(0.19, 0.040, 0.22), host_torso=t3_trunk)
    t3_roll = tube(f"mol_{sex}_tapestry_roll", [t3_anc + np.array([-0.14, 0.030, 0.05]), t3_anc + np.array([0.14, 0.030, 0.05])],
                   0.046, p_trariwe_crimson, n=16, rigid_joint="Spine2")
    _tag_pbr([*t3_pad, t3_roll], pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.78)
    t3_beam = tube(f"mol_{sex}_loom_batten", [t3_anc + np.array([-0.15, 0.012, -0.04]), t3_anc + np.array([0.15, 0.012, -0.04])],
                   0.016, p_hardwood, n=10, rigid_joint="Spine2")
    entries.append(_mol_compile(f"mol_{sex}_backstrap_loom_roll", "Rolled Makun Tapestry & Hardwood Backstrap-Loom Beam", "back",
                                _lock_dorsal([*t3_pad, t3_roll, t3_beam])))

    # ===================================================================================================
    # TIER 4: `weeping_bypass_caravaneer` (0.11) — `mole_short_sword` + `mole_short_sword_scabbard`
    # ===================================================================================================
    t4_crown = _spherical_skull_dome(f"mol_{sex}_caravan_hat_cr", p_wicker, f_brow=0.65, f_low=0.05, ease=0.0175, crown_lift=0.018)
    t4_brim = brim(f"mol_{sex}_caravan_hat_br", 0.64, 0.082, p_rawhide, ease=0.020, rows=5, n=42, droop=0.012)
    t4_veil = _nose_safe_dust_veil(f"mol_{sex}_caravan_dust_veil", P("mol_cream", 0.04, fabric=COTTON),
                                   f_top=max(float(f_ey) - 0.04, 0.42), f_bot=-0.12)
    _tag_pbr(t4_crown, pattern="common/basket-coil", pat_albedo_mix=0.70)
    _tag_pbr(t4_brim, pattern="guari/tiguantin-puna-weave", pat_albedo_mix=0.55)
    entries.append(_mol_compile(f"mol_{sex}_dust_veil_chupalla", "Weeping-Bypass Coiled Caravan Hat & Loess Dust-Veil", "head",
                                [t4_crown, t4_brim, t4_veil], covers_hair=True, covers_face=True))

    p_t4_coat = leathery(P("mol_rawhide_buff", 0.04, [
        B("bottom", 0.0, 0.22, "mol_puna_weave", "mol_crimson", "mol_indigo", 0.16),
    ], [PN(0.18, 0.86, "mol_puna_weave", "mol_mole_brown", "mol_rawhide_buff", 0.22)], fabric="cloth.canvas.oiled"))
    t4_coat = torso_tube(f"mol_{sex}_caravan_coat_tr", core.KNEE + 0.025, core.TOP - 0.004, ease=0.024,
                         paint=p_t4_coat, n=48, hang_from=core.WAIST - 0.02, flare=0.056, rows=21)
    _tag_pbr(t4_coat, pattern="guari/tiguantin-puna-weave", pat_albedo_mix=0.58)
    t4_slv = _mol_sleeves(f"mol_{sex}_caravan_greca_coat", p_chamal_indigo)
    _pre_expand_trunk_for_sleeves(t4_coat, t4_slv)
    t4_baldric = _proud_crossed_sash(f"mol_{sex}_caravan_baldric", p_mole_hide, [t4_coat], width=0.052)
    _tag_pbr(t4_baldric, pattern="mole_tribe/talpathere-rawhide", pat_albedo_mix=0.70)
    t4_belt = _proud_belt(f"mol_{sex}_caravan_belt", core.WAIST - 0.045, core.WAIST + 0.025, p_dark_hide, [t4_coat, t4_baldric])
    t4_seal = _centerline_disc(f"mol_{sex}_caravan_silver_bkl", float(t4_belt.P[:, :, 2].mean()), 0.022, p_silver, [t4_belt])
    entries.append(_mol_compile(f"mol_{sex}_caravan_greca_coat", "Oiled Greca-Bordered Weeping-Bypass Caravan Coat", "torso",
                                [t4_coat, stand_collar(f"mol_{sex}_caravan_greca_coat", p_trariwe_crimson, high=0.028), *t4_slv, t4_baldric, t4_belt, t4_seal]))

    t4_glv = _mol_sealed_gloves(f"mol_{sex}_trail_gauntlets", p_mole_hide, p_dark_hide)
    _tag_pbr(t4_glv[0:2], pattern="mole_tribe/talpathere-rawhide", pat_albedo_mix=0.58)
    entries.append(_mol_compile(f"mol_{sex}_trail_gauntlets", "Rawhide-Cuffed Overland Caravan Gauntlets", "gloves", t4_glv))

    t4_legs = _mol_trousers(f"mol_{sex}_steppe_trail_breeches", P("mol_indigo_dark", 0.05, fabric="cloth.canvas.oiled"), bag=0.007)
    entries.append(_mol_compile(f"mol_{sex}_steppe_trail_breeches", "Oiled Indigo Overland Trail Breeches", "legs", t4_legs, legged=True))

    t4_ft = _mol_boots(f"mol_{sex}_iron_heel_caravan_boots", p_iron_dk, p_dark_hide, cuff_paint=p_silver, top=0.40)
    entries.append(_mol_compile(f"mol_{sex}_iron_heel_caravan_boots", "Silver-Trimmed Overland Caravan Boots", "feet", t4_ft))

    t4_pad, t4_anc = _dorsal_pad(f"mol_{sex}_bypass_bale_frame", p_rawhide, size=(0.20, 0.044, 0.24), host_torso=t4_coat)
    t4_bale, _ = _dorsal_box(f"mol_{sex}_bypass_bale", t4_anc, dz=0.02, dx=0.0, width=0.20, height=0.26, depth=0.090, paint=p_trariwe_cream)
    _tag_pbr(t4_bale, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.76)
    t4_cord = tube(f"mol_{sex}_bale_cord", [t4_anc + np.array([-0.10, 0.09, -0.10]), t4_anc + np.array([0.10, 0.09, 0.12])],
                   0.011, p_rawhide, n=8, rigid_joint="Spine2")
    entries.append(_mol_compile(f"mol_{sex}_bypass_bale_frame", "Lashed Trariwe Trade-Bale & Bypass Pack Frame", "back",
                                _lock_dorsal([*t4_pad, t4_bale, t4_cord])))

    # ===================================================================================================
    # TIER 5: `wicker_oval_spearman` (0.11) — `mole_spear` + `mole_oval_shield`
    # ===================================================================================================
    t5_helm = pf.forged_galea(f"mol_{sex}_coiled_wicker_casque", p_wicker, p_rawhide,
                              cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    for pt in t5_helm:
        pt.paint = p_wicker if "bowl" in pt.name else p_rawhide
        _tag_pbr(pt, metallic=0.0, roughness=0.68, pattern="common/basket-coil", pat_albedo_mix=0.72)
    t5_hb = crown_band(f"mol_{sex}_wicker_casque_trariwe", p_trariwe_crimson, f0=0.63, f1=0.71, ease=0.0235, flare=0.004, rows=4, n=42)
    _tag_pbr(t5_hb, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.78)
    entries.append(_mol_compile(f"mol_{sex}_coiled_wicker_casque", "Coiled-Basketry & Trariwe Clan Spearman Casque", "head",
                                [*t5_helm, t5_hb], covers_hair=True))

    t5_cuir, t5_ov_fn = pf.forged_cuirass(f"mol_{sex}_wicker_pectoral_makun", p_wicker, trim_paint=p_rawhide, style="lamellar", ease=0.024)
    t5_cuir.paint = p_wicker
    _tag_pbr(t5_cuir, metallic=0.0, roughness=0.68, pattern="common/basket-coil", pat_albedo_mix=0.74)
    t5_slv = _mol_sleeves(f"mol_{sex}_wicker_pectoral_makun", p_trariwe_cream)
    _tag_pbr(t5_slv, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.65)
    _pre_expand_trunk_for_sleeves(t5_cuir, t5_slv)
    t5_ov = t5_ov_fn(t5_cuir)
    t5_gor = _proud_shawl(f"mol_{sex}_wicker_gorget", 0.114, p_trariwe_crimson, [t5_cuir], drop=0.086)
    _tag_pbr(t5_gor, pattern="guari/tiguantin-puna-weave", pat_albedo_mix=0.72)
    t5_pauld = pf.forged_pauldrons(f"mol_{sex}_wicker_pauld", p_wicker, trim_paint=p_rawhide, lames=3, haute_piece=False)
    for pt in t5_pauld:
        pt.paint = p_wicker
        _tag_pbr(pt, metallic=0.0, roughness=0.66, pattern="common/basket-coil", pat_albedo_mix=0.70)
    t5_mole_plaque = _centerline_disc(f"mol_{sex}_wicker_mole_emblem", 0.56 * core.TOP + 0.44 * core.WAIST, 0.040, p_mole_hide, [t5_cuir, t5_gor])
    _tag_pbr(t5_mole_plaque, pattern="mole_tribe/talpathere-rawhide", pat_albedo_mix=0.82, metallic=0.0, roughness=0.52)
    t5_belt = _proud_belt(f"mol_{sex}_wicker_belt", core.WAIST - 0.045, core.WAIST + 0.025, p_trariwe_crimson, [t5_cuir])
    _tag_pbr(t5_belt, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.78)
    entries.append(_mol_compile(f"mol_{sex}_wicker_pectoral_makun", "Coiled-Basketry Laminar Cuirass & Talpathere Emblem", "torso",
                                [t5_cuir, *t5_ov, t5_gor, *t5_slv, *t5_pauld, t5_mole_plaque, t5_belt]))

    t5_glv = pf.forged_vambraces(f"mol_{sex}_coiled_wicker_vambraces", p_wicker, trim_paint=p_rawhide, couter=False, laminated_manica=True)
    for pt in t5_glv:
        pt.paint = p_wicker
        _tag_pbr(pt, metallic=0.0, roughness=0.68, pattern="common/basket-coil", pat_albedo_mix=0.72)
    entries.append(_mol_compile(f"mol_{sex}_coiled_wicker_vambraces", "Coiled-Basketry & Sinew-Lashed Vambraces", "gloves", t5_glv))

    t5_sub = _mol_trousers(f"mol_{sex}_wicker_tasset_trews", p_trariwe_cream, bag=0.006)
    _tag_pbr(t5_sub, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.45)
    t5_tas = pf.forged_tassets(f"mol_{sex}_wicker_tasset_trews", p_wicker, trim_paint=p_rawhide, lames=3, ease=0.026)
    for pt in t5_tas:
        pt.paint = p_wicker
        _tag_pbr(pt, metallic=0.0, roughness=0.66, pattern="common/basket-coil", pat_albedo_mix=0.72)
    entries.append(_mol_compile(f"mol_{sex}_wicker_tasset_trews", "Cream Trariwe Trews & Coiled-Wicker Thigh-Tassets", "legs",
                                [*t5_sub, *t5_tas], legged=True))

    t5_ft = pf.forged_greaves_and_sabatons(f"mol_{sex}_sinew_lashed_greaves", p_wicker, trim_paint=p_rawhide,
                                           boot_leather_paint=p_dark_hide, poleyn=False, sabatons=False)
    for pt in t5_ft:
        if "greave" in pt.name:
            pt.paint = p_wicker
            _tag_pbr(pt, metallic=0.0, roughness=0.68, pattern="common/basket-coil", pat_albedo_mix=0.72)
    entries.append(_mol_compile(f"mol_{sex}_sinew_lashed_greaves", "Coiled-Wicker Shin Greaves & Rawhide War-Boots", "feet", t5_ft))

    t5_cape = _scapula_war_cape(f"mol_{sex}_trariwe_spear_cape", p_trariwe_cream)
    _tag_pbr(t5_cape, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.78)
    entries.append(_mol_compile(f"mol_{sex}_trariwe_spear_cape", "Stepped-Diamond Trariwe Spearman Mantle", "back", [t5_cape]))

    # ===================================================================================================
    # TIER 6: `macana_buckler_brave` (0.10) — `mole_macana_club` + `mole_buckler`
    # ===================================================================================================
    t6_hb = crown_band(f"mol_{sex}_brave_trarilonko", p_trariwe_crimson, f0=0.62, f1=0.78, ease=0.0190, flare=0.008, rows=5, n=42)
    _tag_pbr(t6_hb, pattern="reedlake/chakana-textile-red", pat_albedo_mix=0.74)
    t6_studs = []
    for ci_s in (16, 21, 26):
        p_st = t6_hb.P[2, ci_s]
        out_st = p_st - (a_h + up_h * (0.68 * h_span))
        out_st[2] = 0.0
        out_st /= max(float(np.linalg.norm(out_st)), 1e-6)
        sd_st = np.cross(up_h, out_st)
        sd_st /= max(float(np.linalg.norm(sd_st)), 1e-6)
        st = rosette(f"mol_{sex}_brave_stud_{ci_s}", p_st + out_st * 0.004, out_st, sd_st, radius=0.010, paint=p_iron, n=10, thick=0.006, rigid_joint="Head")
        t6_studs.append(st)
    # Upright barred hawk-feather pinions seated directly into temple vertices of headband
    t6_plumes = []
    hb6_pts = t6_hb.P.reshape(-1, 3)
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        tgt_p = a_h + up_h * (0.72 * h_span) + rgt_h * (sgn * 0.088) - fwd_h * 0.025
        p_base = hb6_pts[int(np.argmin(np.linalg.norm(hb6_pts - tgt_p, axis=1)))].copy() - rgt_h * (sgn * 0.002)
        pl = tube(f"mol_{sex}_hawk_pinion_{tag}",
                  [p_base, p_base + up_h * 0.075 - fwd_h * 0.022 + rgt_h * (sgn * 0.012), p_base + up_h * 0.135 - fwd_h * 0.048],
                  [0.011, 0.015, 0.004], p_hawk_plume, n=8, rigid_joint="Head")
        t6_plumes.append(pl)
    entries.append(_mol_compile(f"mol_{sex}_hawk_plume_trarilonko", "Iron-Studded Trarilonko & Barred Hawk-Feather Plumes", "head",
                                [t6_hb, *t6_studs, *t6_plumes], covers_hair=False))

    t6_jerkin = torso_tube(f"mol_{sex}_mole_jerkin_tr", core.WAIST - 0.052, core.TOP - 0.004, ease=0.025,
                           paint=p_mole_hide, n=48, rows=18)
    _tag_pbr(t6_jerkin, pattern="mole_tribe/talpathere-rawhide", pat_albedo_mix=0.76, roughness=0.52)
    t6_slv = _mol_sleeves(f"mol_{sex}_talpathere_rawhide_jerkin", p_trariwe_crimson, f_end=0.45, rows=9)
    _tag_pbr(t6_slv, pattern="reedlake/chakana-textile-red", pat_albedo_mix=0.65)
    _pre_expand_trunk_for_sleeves(t6_jerkin, t6_slv)
    t6_sash = _proud_crossed_sash(f"mol_{sex}_brave_sash", p_trariwe_cream, [t6_jerkin], width=0.056)
    _tag_pbr(t6_sash, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.78)
    t6_belt = _proud_belt(f"mol_{sex}_brave_belt", core.WAIST - 0.046, core.WAIST + 0.024, p_iron, [t6_jerkin, t6_sash])
    entries.append(_mol_compile(f"mol_{sex}_talpathere_rawhide_jerkin", "Tooled Talpathere-Rawhide Jerkin & Trariwe Sash", "torso",
                                [t6_jerkin, stand_collar(f"mol_{sex}_talpathere_rawhide_jerkin", p_rawhide, high=0.026), *t6_slv, t6_sash, t6_belt]))

    t6_glv = pf.forged_vambraces(f"mol_{sex}_iron_rivet_bracers", p_mole_hide, trim_paint=p_iron, couter=True)
    for pt in t6_glv:
        if "couter" not in pt.name:
            pt.paint = p_mole_hide
            _tag_pbr(pt, metallic=0.08, roughness=0.50, pattern="mole_tribe/talpathere-rawhide", pat_albedo_mix=0.65)
    entries.append(_mol_compile(f"mol_{sex}_iron_rivet_bracers", "Iron-Rimmed Rawhide Buckler-Brave Bracers", "gloves", t6_glv))

    t6_kilt = pf.forged_pteruges_skirt(f"mol_{sex}_brave_pteruges_kilt", p_trariwe_crimson, p_chamal_indigo,
                                       metal_trim_paint=p_iron, z_bot=core.KNEE + 0.035, n_straps=16, with_tassets=False)
    for pt in t6_kilt:
        pt.paint = p_trariwe_crimson if "pteruges" in pt.name else p_chamal_indigo
    _tag_pbr(t6_kilt[-1], pattern="reedlake/chakana-textile-red", pat_albedo_mix=0.70, metallic=0.0, roughness=0.80)
    entries.append(_mol_compile(f"mol_{sex}_brave_pteruges_kilt", "Stepped-Chakana Crimson War-Kilt & Indigo Breeches", "legs", t6_kilt, legged=True))

    t6_ft = _mol_boots(f"mol_{sex}_skirmisher_shin_wraps", p_dark_hide, p_mole_hide, cuff_paint=p_iron, top=0.40)
    _tag_pbr(t6_ft, pattern="common/rawhide", pat_albedo_mix=0.52)
    entries.append(_mol_compile(f"mol_{sex}_skirmisher_shin_wraps", "Iron-Cuffed Rawhide Skirmisher Boots", "feet", t6_ft))

    t6_pad, t6_anc = _dorsal_pad(f"mol_{sex}_rawhide_trophy_totem", p_mole_hide, size=(0.18, 0.040, 0.22), host_torso=t6_jerkin)
    t6_post = tube(f"mol_{sex}_totem_post", [t6_anc + np.array([0.0, 0.018, -0.10]), t6_anc + np.array([0.0, 0.020, 0.21])],
                   [0.026, 0.022], p_hardwood, n=12, rigid_joint="Spine2")
    t6_disc = rosette(f"mol_{sex}_totem_mole_disc", t6_anc + np.array([0.0, 0.032, 0.05]), BACK_DIR, np.array([1.0, 0.0, 0.0]),
                      radius=0.075, paint=p_mole_hide, n=18, thick=0.018, rigid_joint="Spine2")
    _tag_pbr(t6_disc, pattern="mole_tribe/talpathere-rawhide", pat_albedo_mix=0.85)
    entries.append(_mol_compile(f"mol_{sex}_rawhide_trophy_totem", "Carved Hardwood & Talpathere-Medallion Clan Totem", "back",
                                _lock_dorsal([*t6_pad, t6_post, t6_disc])))

    # ===================================================================================================
    # TIER 7: `granite_clava_breaker` (0.08) — `mole_clava` + `mole_round_shield`
    # ===================================================================================================
    t7_bowl = pf.forged_skull_bowl(f"mol_{sex}_umbo_helm_bowl", p_iron, f_brow=0.63, f_low=-0.09, ease=0.0175, medial_comb=0.0032)
    _tag_pbr(t7_bowl, metallic=0.89, roughness=0.36)
    t7_brow = crown_band(f"mol_{sex}_umbo_helm_rim", p_rawhide, f0=0.62, f1=0.69, ease=0.0215, flare=0.006, rows=4, n=42)
    _tag_pbr(t7_brow, pattern="common/rawhide", pat_albedo_mix=0.65)
    t_ns7 = first_hit(a_h + up_h * (0.48 * h_span) + fwd_h * 0.28, -fwd_h, maxd=0.28, bvh=core.BVH)
    r_ns7 = ((0.28 - float(t_ns7)) if (t_ns7 is not None and 0.05 < (0.28 - float(t_ns7)) < 0.19) else 0.125) + 0.022
    t7_nasal = tube(f"mol_{sex}_umbo_helm_nasal", [
        a_h + up_h * (0.68 * h_span) + fwd_h * (r_ns7 - 0.006),
        a_h + up_h * (0.48 * h_span) + fwd_h * r_ns7,
        a_h + up_h * (0.34 * h_span) + fwd_h * (r_ns7 + 0.002),
    ], [0.009, 0.008, 0.011], p_iron, n=8, rigid_joint="Head")
    entries.append(_mol_compile(f"mol_{sex}_iron_umbo_pot_helm", "Hammered Iron Nasal Pot-Helm & Rawhide Rim", "head",
                                [t7_bowl, t7_brow, t7_nasal], covers_hair=True))

    t7_cuir, t7_ov_fn = pf.forged_cuirass(f"mol_{sex}_iron_boss_cuir", p_mole_hide, trim_paint=p_iron, style="uruk_slab", ease=0.025)
    t7_cuir.paint = p_mole_hide
    _tag_pbr(t7_cuir, metallic=0.05, roughness=0.52, pattern="mole_tribe/talpathere-rawhide", pat_albedo_mix=0.76)
    t7_slv = _mol_sleeves(f"mol_{sex}_iron_boss_rawhide_cuirass", p_trariwe_crimson)
    _tag_pbr(t7_slv, pattern="reedlake/chakana-textile-red", pat_albedo_mix=0.65)
    _pre_expand_trunk_for_sleeves(t7_cuir, t7_slv)
    t7_ov = t7_ov_fn(t7_cuir)
    t7_gor = pf.forged_gorget(f"mol_{sex}_iron_boss_gorget", p_iron, p_rawhide, [t7_cuir], width=0.114, drop=0.084)
    t7_pauld = pf.forged_pauldrons(f"mol_{sex}_iron_boss_pauld", p_iron, trim_paint=p_rawhide, lames=3, haute_piece=True)
    # Central 3D hammered iron umbo boss matching `mole_round_shield`!
    t7_umbo = _centerline_disc(f"mol_{sex}_chest_iron_umbo", 0.56 * core.TOP + 0.44 * core.WAIST, 0.044, p_iron, [t7_cuir, *t7_gor])
    _tag_pbr(t7_umbo, metallic=0.90, roughness=0.34)
    t7_belt = _proud_belt(f"mol_{sex}_iron_boss_belt", core.WAIST - 0.046, core.WAIST + 0.024, p_trariwe_cream, [t7_cuir])
    _tag_pbr(t7_belt, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.78)
    entries.append(_mol_compile(f"mol_{sex}_iron_boss_rawhide_cuirass", "Iron-Umbo Rawhide Shock Cuirass & Iron Pauldrons", "torso",
                                [t7_cuir, *t7_ov, *t7_gor, *t7_slv, *t7_pauld, t7_umbo, t7_belt]))

    t7_glv = pf.forged_plate_gauntlets(f"mol_{sex}_rawhide_thong_gauntlets", p_rawhide, p_iron, finger_paint=p_dark_hide, couter=True)
    entries.append(_mol_compile(f"mol_{sex}_rawhide_thong_gauntlets", "Rawhide-Thonged & Iron-Knuckle Clava Gauntlets", "gloves", t7_glv))

    t7_sub = _mol_trousers(f"mol_{sex}_rawhide_lame_cuisses", p_trariwe_crimson, bag=0.006)
    _tag_pbr(t7_sub, pattern="reedlake/chakana-textile-red", pat_albedo_mix=0.58)
    t7_tas = pf.forged_tassets(f"mol_{sex}_rawhide_lame_cuisses", p_mole_hide, trim_paint=p_iron, lames=4, ease=0.026)
    for pt in t7_tas:
        if "tasset3" not in pt.name:
            pt.paint = p_mole_hide
            _tag_pbr(pt, metallic=0.08, roughness=0.52, pattern="common/rawhide", pat_albedo_mix=0.68)
    entries.append(_mol_compile(f"mol_{sex}_rawhide_lame_cuisses", "Chakana Wool Trews & Iron-Edged Rawhide Tassets", "legs",
                                [*t7_sub, *t7_tas], legged=True))

    t7_ft = pf.forged_greaves_and_sabatons(f"mol_{sex}_iron_shod_clava_greaves", p_iron, trim_paint=p_rawhide,
                                           boot_leather_paint=p_dark_hide, poleyn=True, sabatons=False)
    entries.append(_mol_compile(f"mol_{sex}_iron_shod_clava_greaves", "Hammered Iron Shin Greaves & Clava Breaker Boots", "feet", t7_ft))

    t7_cape = _scapula_war_cape(f"mol_{sex}_wicker_shield_mantle", p_trariwe_crimson)
    _tag_pbr(t7_cape, pattern="reedlake/chakana-textile-red", pat_albedo_mix=0.76)
    entries.append(_mol_compile(f"mol_{sex}_wicker_shield_mantle", "Crimson Chakana Diamond-Cross Breaker Mantle", "back", [t7_cape]))

    # ===================================================================================================
    # TIER 8: `gladius_rect_vanguard` (0.08) — `mole_short_sword` + `mole_rectangular_shield`
    # ===================================================================================================
    t8_helm = pf.forged_galea(f"mol_{sex}_iron_bracket_casque", p_iron, p_silver,
                              cheek_guards=True, squared_cheeks=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    _tag_pbr(t8_helm[0], metallic=0.90, roughness=0.34)
    entries.append(_mol_compile(f"mol_{sex}_iron_bracket_casque", "Iron-Bracketed & Silver-Trimmed Vanguard Galea", "head",
                                t8_helm, covers_hair=True))

    t8_cuir, t8_ov_fn = pf.forged_cuirass(f"mol_{sex}_greca_lamellar_corselet", p_iron, trim_paint=p_silver, style="lamellar", plackart=True, ease=0.024)
    _tag_pbr(t8_cuir, metallic=0.88, roughness=0.35)
    t8_slv = _mol_sleeves(f"mol_{sex}_greca_lamellar_corselet", p_chamal_indigo)
    _tag_pbr(t8_slv, pattern="guari/tiguantin-puna-weave", pat_albedo_mix=0.62)
    _pre_expand_trunk_for_sleeves(t8_cuir, t8_slv)
    t8_ov = t8_ov_fn(t8_cuir)
    t8_gor = pf.forged_gorget(f"mol_{sex}_greca_gorget", p_iron, p_silver, [t8_cuir], width=0.116, drop=0.086)
    t8_pauld = pf.forged_pauldrons(f"mol_{sex}_greca_pauld", p_iron, trim_paint=p_silver, lames=4, haute_piece=True)
    t8_sash = _proud_crossed_sash(f"mol_{sex}_greca_vanguard_sash", p_trariwe_cream, [t8_cuir, *t8_ov], width=0.054, clearance=0.011)
    _tag_pbr(t8_sash, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.80)
    t8_belt = _proud_belt(f"mol_{sex}_greca_vanguard_belt", core.WAIST - 0.046, core.WAIST + 0.024, p_silver, [t8_cuir, t8_sash])
    entries.append(_mol_compile(f"mol_{sex}_greca_lamellar_corselet", "Iron-and-Silver Lamellar Corselet & Trariwe Baldric", "torso",
                                [t8_cuir, *t8_ov, *t8_gor, *t8_slv, *t8_pauld, t8_sash, t8_belt]))

    t8_glv = pf.forged_vambraces(f"mol_{sex}_iron_splint_vambraces", p_iron, trim_paint=p_silver, couter=True, laminated_manica=True)
    entries.append(_mol_compile(f"mol_{sex}_iron_splint_vambraces", "Forged Iron & Silver-Trimmed Vanguard Vambraces", "gloves", t8_glv))

    t8_kilt = pf.forged_pteruges_skirt(f"mol_{sex}_greca_armored_kilt", p_trariwe_cream, p_chamal_indigo,
                                       metal_trim_paint=p_iron, z_bot=core.KNEE + 0.045, n_straps=16, with_tassets=True, tasset_paint=p_iron)
    _tag_pbr(t8_kilt[1], pattern="guari/tiguantin-puna-weave", pat_albedo_mix=0.72, metallic=0.0, roughness=0.80)
    entries.append(_mol_compile(f"mol_{sex}_greca_armored_kilt", "Greca-Tapestry Pteruges & Iron Vanguard Tassets", "legs", t8_kilt, legged=True))

    t8_ft = pf.forged_greaves_and_sabatons(f"mol_{sex}_iron_keel_greaves", p_iron, trim_paint=p_silver,
                                           boot_leather_paint=p_dark_hide, poleyn=True, sabatons=True)
    entries.append(_mol_compile(f"mol_{sex}_iron_keel_greaves", "Forged Iron Anterior-Keel Vanguard Greaves & Sabatons", "feet", t8_ft))

    t8_pad, t8_anc = _dorsal_pad(f"mol_{sex}_scabbard_ration_pack", p_mole_hide, size=(0.20, 0.042, 0.24), host_torso=t8_cuir)
    t8_chest, _ = _dorsal_box(f"mol_{sex}_iron_corner_chest", t8_anc, dz=0.01, dx=0.0, width=0.20, height=0.22, depth=0.075, paint=p_mole_hide)
    _tag_pbr(t8_chest, pattern="mole_tribe/talpathere-rawhide", pat_albedo_mix=0.80)
    t8_rope = tube(f"mol_{sex}_vanguard_coil", [t8_anc + np.array([-0.09, 0.022, 0.11]), t8_anc + np.array([0.09, 0.022, 0.11])],
                   0.026, p_wicker, n=12, rigid_joint="Spine2")
    _tag_pbr(t8_rope, pattern="common/basket-coil", pat_albedo_mix=0.72)
    entries.append(_mol_compile(f"mol_{sex}_scabbard_ration_pack", "Iron-Cornered Talpathere Field-Chest & Coiled Rope", "back",
                                _lock_dorsal([*t8_pad, t8_chest, t8_rope])))

    # ===================================================================================================
    # TIER 9: `gullwing_steppe_archer` (0.08) — `mole_bow` (+ live-drawn `mole_arrow`!)
    # ===================================================================================================
    t9_cap = _spherical_skull_dome(f"mol_{sex}_archer_cap_dome", p_mole_hide, f_brow=0.66, f_low=0.04, ease=0.0175, crown_lift=0.017)
    _tag_pbr(t9_cap, pattern="common/rawhide", pat_albedo_mix=0.65)
    t9_band = crown_band(f"mol_{sex}_archer_cap_band", p_trariwe_cream, f0=0.64, f1=0.74, ease=0.0205, flare=0.005, rows=4, n=40)
    _tag_pbr(t9_band, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.78)
    tb9_pts = t9_band.P.reshape(-1, 3)
    p_fth_root = tb9_pts[int(np.argmin(np.linalg.norm(tb9_pts - (a_h + up_h * (0.70 * h_span) + rgt_h * 0.090), axis=1)))].copy() - rgt_h * 0.002
    t9_fth = tube(f"mol_{sex}_archer_pinion",
                  [p_fth_root,
                   p_fth_root + up_h * 0.065 + rgt_h * 0.010 - fwd_h * 0.045,
                   p_fth_root + up_h * 0.120 + rgt_h * 0.006 - fwd_h * 0.105],
                  [0.010, 0.014, 0.004], p_hawk_plume, n=8, rigid_joint="Head")
    entries.append(_mol_compile(f"mol_{sex}_archer_hawk_cap", "Rawhide & Trariwe Steppe-Archer Cap w/ Hawk Pinion", "head",
                                [t9_cap, t9_band, t9_fth], covers_hair=True))

    t9_brig = torso_tube(f"mol_{sex}_archer_brig_tr", core.WAIST - 0.052, core.TOP - 0.004, ease=0.024,
                         paint=p_trariwe_cream, n=48, rows=18)
    _tag_pbr(t9_brig, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.72)
    t9_slv = _mol_sleeves(f"mol_{sex}_archer_trariwe_brigandine", p_chamal_indigo)
    _pre_expand_trunk_for_sleeves(t9_brig, t9_slv)
    t9_chest_pad = _proud_shawl(f"mol_{sex}_archer_string_guard", 0.112, p_mole_hide, [t9_brig], drop=0.088)
    _tag_pbr(t9_chest_pad, pattern="mole_tribe/talpathere-rawhide", pat_albedo_mix=0.75)
    t9_baldric = _proud_crossed_sash(f"mol_{sex}_archer_quiver_strap", p_rawhide, [t9_brig, t9_chest_pad], width=0.048)
    t9_belt = _proud_belt(f"mol_{sex}_archer_belt", core.WAIST - 0.044, core.WAIST + 0.024, p_trariwe_crimson, [t9_brig, t9_baldric])
    _tag_pbr(t9_belt, pattern="reedlake/chakana-textile-red", pat_albedo_mix=0.75)
    entries.append(_mol_compile(f"mol_{sex}_archer_trariwe_brigandine", "Trariwe Tapestry & Talpathere-Rawhide Archer Brigandine", "torso",
                                [t9_brig, stand_collar(f"mol_{sex}_archer_trariwe_brigandine", p_rawhide, high=0.026), *t9_slv, t9_chest_pad, t9_baldric, t9_belt]))

    t9_glv = pf.forged_vambraces(f"mol_{sex}_bowyer_shooting_bracer", p_mole_hide, trim_paint=p_rawhide, couter=False)
    for pt in t9_glv:
        pt.paint = p_mole_hide
        _tag_pbr(pt, metallic=0.0, roughness=0.50, pattern="mole_tribe/talpathere-rawhide", pat_albedo_mix=0.72)
    entries.append(_mol_compile(f"mol_{sex}_bowyer_shooting_bracer", "Tooled Rawhide Gull-Wing Bowyer Bracers", "gloves", t9_glv))

    t9_legs = _mol_trousers(f"mol_{sex}_steppe_archer_trews", p_rawhide, bag=0.006)
    _tag_pbr(t9_legs, pattern="common/rawhide", pat_albedo_mix=0.45)
    entries.append(_mol_compile(f"mol_{sex}_steppe_archer_trews", "Supple Buff-Buckskin Steppe Archer Trews", "legs", t9_legs, legged=True))

    t9_ft = _mol_boots(f"mol_{sex}_stalker_soft_boots", p_dark_hide, p_dark_hide, cuff_paint=p_trariwe_cream, top=0.38)
    _tag_pbr(t9_ft, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.48)
    entries.append(_mol_compile(f"mol_{sex}_stalker_soft_boots", "Trariwe-Cuffed Soft-Sole Steppe Stalker Boots", "feet", t9_ft))

    t9_pad, t9_anc = _dorsal_pad(f"mol_{sex}_hawk_fletched_quiver", p_mole_hide, size=(0.18, 0.040, 0.24), host_torso=t9_brig)
    t9_qtube = tube(f"mol_{sex}_quiver_cyl",
                    [t9_anc + np.array([-0.04, 0.028, -0.14]), t9_anc + np.array([0.05, 0.032, 0.16])],
                    [0.044, 0.050], p_trariwe_cream, n=16, rigid_joint="Spine2")
    _tag_pbr(t9_qtube, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.82)
    t9_qrim = tube(f"mol_{sex}_quiver_silver_locket",
                   [t9_anc + np.array([0.044, 0.031, 0.13]), t9_anc + np.array([0.052, 0.033, 0.165])],
                   [0.052, 0.053], p_silver, n=16, rigid_joint="Spine2")
    t9_arrows = [
        tube(f"mol_{sex}_qarrow_{ka}",
             [t9_anc + np.array([0.035 + 0.014 * ka, 0.032, 0.15]), t9_anc + np.array([0.055 + 0.018 * ka, 0.038, 0.29])],
             [0.006, 0.011], p_hawk_plume, n=8, rigid_joint="Spine2")
        for ka in range(4)
    ]
    entries.append(_mol_compile(f"mol_{sex}_hawk_fletched_quiver", "Silver-Locket Trariwe Quiver & Hawk-Fletched Arrows", "back",
                                _lock_dorsal([*t9_pad, t9_qtube, t9_qrim, *t9_arrows])))

    # ===================================================================================================
    # TIER 10: `lonko_curved_shield_warleader` (0.05) — `mole_short_sword` + `mole_curved_shield`
    # ===================================================================================================
    t10_helm = pf.forged_galea(f"mol_{sex}_lonko_silver_crest_helm", p_iron, p_silver, crest_paint=p_hawk_plume,
                               cheek_guards=True, neck_guard=True, brow_peak=True, brow_f=0.63)
    _tag_pbr(t10_helm[0], metallic=0.90, roughness=0.30, relief="watered_fluted")
    # Silver coin diadem studs around Lonko brow-rib
    t10_coins = []
    for ci_l in (15, 18, 21, 24, 27):
        p_cl = t10_helm[1].P[2, ci_l]
        out_cl = p_cl - (a_h + up_h * (0.66 * h_span))
        out_cl[2] = 0.0
        out_cl /= max(float(np.linalg.norm(out_cl)), 1e-6)
        sd_cl = np.cross(up_h, out_cl)
        sd_cl /= max(float(np.linalg.norm(sd_cl)), 1e-6)
        cn_l = rosette(f"mol_{sex}_lonko_coin_{ci_l}", p_cl + out_cl * 0.004, out_cl, sd_cl, radius=0.011, paint=p_silver, n=12, thick=0.006, rigid_joint="Head")
        _tag_pbr(cn_l, metallic=0.95, roughness=0.20)
        t10_coins.append(cn_l)
    entries.append(_mol_compile(f"mol_{sex}_lonko_silver_crest_helm", "Lonko Silver-Coin Diadem & Hawk-Crested Warleader Helm", "head",
                                [*t10_helm, *t10_coins], covers_hair=True))

    t10_cuir, t10_ov_fn = pf.forged_cuirass(f"mol_{sex}_lonko_cuir", p_iron, trim_paint=p_silver, style="talia_plate", plackart=True, ease=0.024)
    _tag_pbr(t10_cuir, metallic=0.90, roughness=0.30)
    t10_slv = _mol_sleeves(f"mol_{sex}_lonko_trapelakucha_cuirass", p_trariwe_crimson)
    _tag_pbr(t10_slv, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.72)
    _pre_expand_trunk_for_sleeves(t10_cuir, t10_slv)
    t10_ov = t10_ov_fn(t10_cuir)
    t10_gor = pf.forged_gorget(f"mol_{sex}_lonko_gorget", p_silver, p_iron, [t10_cuir], width=0.118, drop=0.088)
    _tag_pbr(t10_gor, metallic=0.94, roughness=0.22)
    t10_pauld = pf.forged_pauldrons(f"mol_{sex}_lonko_pauld", p_iron, trim_paint=p_silver, lames=4, haute_piece=True)
    t10_belt = _proud_belt(f"mol_{sex}_lonko_trariwe_belt", core.WAIST - 0.046, core.WAIST + 0.026, p_trariwe_cream, [t10_cuir, *t10_ov])
    _tag_pbr(t10_belt, pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.82)
    t10_silver = _trapelakucha_pectoral(f"mol_{sex}_lonko", p_silver, [t10_cuir, *t10_ov, *t10_gor, t10_belt])
    entries.append(_mol_compile(f"mol_{sex}_lonko_trapelakucha_cuirass", "Lonko Iron-and-Silver Cuirass & Grand Trapelakucha Pectoral", "torso",
                                [t10_cuir, *t10_ov, *t10_gor, *t10_slv, *t10_pauld, t10_belt, *t10_silver]))

    t10_glv = pf.forged_plate_gauntlets(f"mol_{sex}_lonko_silver_gauntlets", p_silver, p_iron, finger_paint=p_silver, couter=True)
    _tag_pbr(t10_glv, metallic=0.93, roughness=0.24)
    entries.append(_mol_compile(f"mol_{sex}_lonko_silver_gauntlets", "Repoussé Silver & Iron Lonko Warleader Gauntlets", "gloves", t10_glv))

    t10_kilt = pf.forged_pteruges_skirt(f"mol_{sex}_lonko_tapestry_tassets", p_trariwe_crimson, p_chamal_indigo,
                                        metal_trim_paint=p_silver, z_bot=core.KNEE + 0.040, n_straps=18, with_tassets=True, tasset_paint=p_silver)
    _tag_pbr(t10_kilt[1], pattern="mole_tribe/trariwe-cream-crimson", pat_albedo_mix=0.76, metallic=0.0, roughness=0.78)
    entries.append(_mol_compile(f"mol_{sex}_lonko_tapestry_tassets", "Royal Trariwe War-Kilt & Fluted Silver Lonko Tassets", "legs", t10_kilt, legged=True))

    t10_ft = pf.forged_greaves_and_sabatons(f"mol_{sex}_lonko_silver_greaves", p_silver, trim_paint=p_iron,
                                            boot_leather_paint=p_dark_hide, poleyn=True, sabatons=True)
    _tag_pbr(t10_ft, metallic=0.92, roughness=0.26)
    entries.append(_mol_compile(f"mol_{sex}_lonko_silver_greaves", "Silver-Trimmed Iron Greaves, Winged Poleyns & Sabatons", "feet", t10_ft))

    t10_cape = _scapula_war_cape(f"mol_{sex}_lonko_talpathere_mantle", p_mole_hide, z_hem=core.CROTCH - 0.06)
    _tag_pbr(t10_cape, pattern="mole_tribe/talpathere-rawhide", pat_albedo_mix=0.82, roughness=0.55)
    entries.append(_mol_compile(f"mol_{sex}_lonko_talpathere_mantle", "Lonko Tooled-Talpathere & Trariwe Warleader Mantle", "back", [t10_cape]))

    return entries


def _build_people_entry() -> Dict[str, Any]:
    def _outfits_for(s: str) -> Dict[str, Any]:
        return {
            "dikengyuan_loess_delver": {
                "head":   f"mol_{s}_loess_trarilonko",
                "torso":  f"mol_{s}_dikengyuan_tunic",
                "gloves": f"mol_{s}_sinew_delver_wraps",
                "legs":   f"mol_{s}_loess_courtyard_trews",
                "feet":   f"mol_{s}_rawhide_ojota_boots",
                "back":   f"mol_{s}_coiled_loess_hod",
                "hold":   {"R": "mole_macana_club"},
            },
            "talpathere_burrow_herder": {
                "head":   f"mol_{s}_brimmed_straw_chupalla",
                "torso":  f"mol_{s}_herder_makun_poncho",
                "gloves": f"mol_{s}_rawhide_herder_cuffs",
                "legs":   f"mol_{s}_chamal_herder_leggings",
                "feet":   f"mol_{s}_talpathere_hide_boots",
                "back":   f"mol_{s}_burrow_gourd_pack",
                "hold":   {"R": "mole_spear", "both": True},
            },
            "trariwe_loom_weaver": {
                "head":   f"mol_{s}_silver_llenzoken_band",
                "torso":  f"mol_{s}_kupan_trapelakucha_tunic",
                "gloves": f"mol_{s}_silver_loom_bangles",
                "legs":   f"mol_{s}_trariwe_chamal_skirt",
                "feet":   f"mol_{s}_woven_cuff_moccasins",
                "back":   f"mol_{s}_backstrap_loom_roll",
                "hold":   {"R": "mole_clava"},
            },
            "weeping_bypass_caravaneer": {
                "head":   f"mol_{s}_dust_veil_chupalla",
                "torso":  f"mol_{s}_caravan_greca_coat",
                "gloves": f"mol_{s}_trail_gauntlets",
                "legs":   f"mol_{s}_steppe_trail_breeches",
                "feet":   f"mol_{s}_iron_heel_caravan_boots",
                "back":   f"mol_{s}_bypass_bale_frame",
                "hold":   {"R": "mole_short_sword", "L": "mole_short_sword_scabbard"},
            },
            "wicker_oval_spearman": {
                "head":   f"mol_{s}_coiled_wicker_casque",
                "torso":  f"mol_{s}_wicker_pectoral_makun",
                "gloves": f"mol_{s}_coiled_wicker_vambraces",
                "legs":   f"mol_{s}_wicker_tasset_trews",
                "feet":   f"mol_{s}_sinew_lashed_greaves",
                "back":   f"mol_{s}_trariwe_spear_cape",
                "hold":   {"R": "mole_spear", "L": "mole_oval_shield"},
            },
            "macana_buckler_brave": {
                "head":   f"mol_{s}_hawk_plume_trarilonko",
                "torso":  f"mol_{s}_talpathere_rawhide_jerkin",
                "gloves": f"mol_{s}_iron_rivet_bracers",
                "legs":   f"mol_{s}_brave_pteruges_kilt",
                "feet":   f"mol_{s}_skirmisher_shin_wraps",
                "back":   f"mol_{s}_rawhide_trophy_totem",
                "facepaint": {"style": "seeker_chevrons", "color1": "#a42921", "color2": "#eae0cf", "amount": 0.45},
                "hold":   {"R": "mole_macana_club", "L": "mole_buckler"},
            },
            "granite_clava_breaker": {
                "head":   f"mol_{s}_iron_umbo_pot_helm",
                "torso":  f"mol_{s}_iron_boss_rawhide_cuirass",
                "gloves": f"mol_{s}_rawhide_thong_gauntlets",
                "legs":   f"mol_{s}_rawhide_lame_cuisses",
                "feet":   f"mol_{s}_iron_shod_clava_greaves",
                "back":   f"mol_{s}_wicker_shield_mantle",
                "facepaint": {"style": "war_tears", "color1": "#233349", "color2": "#a42921", "amount": 0.50},
                "hold":   {"R": "mole_clava", "L": "mole_round_shield"},
            },
            "gladius_rect_vanguard": {
                "head":   f"mol_{s}_iron_bracket_casque",
                "torso":  f"mol_{s}_greca_lamellar_corselet",
                "gloves": f"mol_{s}_iron_splint_vambraces",
                "legs":   f"mol_{s}_greca_armored_kilt",
                "feet":   f"mol_{s}_iron_keel_greaves",
                "back":   f"mol_{s}_scabbard_ration_pack",
                "hold":   {"R": "mole_short_sword", "L": "mole_rectangular_shield"},
            },
            "gullwing_steppe_archer": {
                "head":   f"mol_{s}_archer_hawk_cap",
                "torso":  f"mol_{s}_archer_trariwe_brigandine",
                "gloves": f"mol_{s}_bowyer_shooting_bracer",
                "legs":   f"mol_{s}_steppe_archer_trews",
                "feet":   f"mol_{s}_stalker_soft_boots",
                "back":   f"mol_{s}_hawk_fletched_quiver",
                "hold":   {"L": "mole_bow"},
            },
            "lonko_curved_shield_warleader": {
                "head":   f"mol_{s}_lonko_silver_crest_helm",
                "torso":  f"mol_{s}_lonko_trapelakucha_cuirass",
                "gloves": f"mol_{s}_lonko_silver_gauntlets",
                "legs":   f"mol_{s}_lonko_tapestry_tassets",
                "feet":   f"mol_{s}_lonko_silver_greaves",
                "back":   f"mol_{s}_lonko_talpathere_mantle",
                "facepaint": {"style": "ash_gold_pillar", "color1": "#a42921", "color2": "#233349", "amount": 0.55},
                "hold":   {"R": "mole_short_sword", "L": "mole_curved_shield"},
            },
        }

    return {
        "id": "mole_tribe",
        "aliases": ["molu_che", "moleshelf"],
        "name": "Mole Tribe · Mōlü-che Yaodong Clans",
        "godot_native": True,
        "note": (
            "Sunken-loess dikengyuan courtyard clans of Moleshelf (CROOK-RIA-SCOPE.md §1.2 & §4; Mapuche-shifted Mōlu-Dungu "
            "speech): Talpathere burrow-herders, Weeping-Valley northern bypass caravaneers, silver-trapelakucha trariwe "
            "weavers, coiled-wicker & rawhide clansmen, and Lonko cambered-shield warleaders (10 symmetric M+F tiers)."
        ),
        "scale": 1.0,
        "ancestry": {
            "african":   [0.04, 0.16],
            "asian":     [0.42, 0.74],
            "caucasian": [0.20, 0.48],
        },
        "skin": ["#c8966e", "#b48058", "#996845", "#7d5235"],
        "hair": ["#14100e", "#201813", "#30221a", "#422e21"],
        "eyes": ["#342012", "#4a2e18", "#5c3d22", "#3e3824"],
        "grey": 0.52,
        "beard": 0.25,
        "morph": {
            "muscle": [0.14, 0.68],
            "weight": [-0.12, 0.38],
            "cheek-bones-decr-incr": [0.18, 0.62],
        },
        "styles": {
            "male": [
                "hair_meso_02_parted_jaw_bob",
                "hair_meso_05_sleek_parted_back_braid",
                "hair_meso_08_sleek_parted_low_ponytail",
                "hair_meso_10_stepped_fringe_shoulder_bob",
                "hair_cm_01_sleek_straight_shoulder",
                "braid01",
                "ponytail01",
                "short02",
            ],
            "female": [
                "hair_f1_03_twin_shoulder_braids",
                "hair_f5_07_thick_twin_dutch_braids",
                "hair_cf_04_parted_twin_back_braids",
                "hair_meso_09_parted_twin_looped_braids",
                "hair_f1_02_single_back_braid",
                "hair_f2_02_looped_ear_braids",
                "braid01",
                "fourstrandbraid",
            ],
        },
        "tiers": MOLE_TIERS,
        "tier_labels": MOLE_TIER_LABELS,
        "outfits": {
            "male": _outfits_for("m"),
            "female": _outfits_for("f"),
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    arms_manifest_path = HERE / "out" / "mole_tribe_arms_manifest.json"
    assert arms_manifest_path.is_file(), f"Missing {arms_manifest_path}!"
    arms_data = json.loads(arms_manifest_path.read_text(encoding="utf-8"))
    arm_ids = {p["id"] for p in arms_data.get("props", [])}
    assert len(arm_ids) == 12, f"Expected 12 mole_* arms, found {len(arm_ids)}"

    with mole_motif_scope():
        print("[mole_tribe_native] Compiling 60 mpfb_male Mōlü-che garments (10 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_mole_tribe_for_sex("m")

        print("[mole_tribe_native] Compiling 60 mpfb_female Mōlü-che garments (10 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_mole_tribe_for_sex("f")

    people_entry = _build_people_entry()
    tier_sum = round(sum(float(w) for _, w in people_entry["tiers"]), 6)
    assert abs(tier_sum - 1.0) < 1e-6, f"Tier shares sum to {tier_sum} != 1.0!"
    assert len(male_items) == 60 and len(female_items) == 60, f"Expected 60M+60F, got {len(male_items)}M+{len(female_items)}F!"

    # Verify hair IDs against kit.json & every outfit slot + prop reference against mole_tribe_arms_manifest.json
    for body_id, sex_k in (("mpfb_male", "male"), ("mpfb_female", "female")):
        kit_j = json.loads((GODOT_CHAR_DIR / body_id / "kit.json").read_text(encoding="utf-8"))
        valid_hairs = {it["id"] for it in kit_j["items"] if it.get("slot") == "hair"}
        for hid in people_entry["styles"][sex_k]:
            assert hid in valid_hairs, f"Invalid {sex_k} hair ID '{hid}' not in {body_id}/kit.json!"

    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    used_arms = set()
    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        for tid, outf in people_entry["outfits"][sex_key].items():
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
            for hk in ("R", "L"):
                if hk in outf.get("hold", {}):
                    pid = outf["hold"][hk]
                    assert pid in arm_ids, f"Unknown arm {pid} in {sex_key}.{tid}"
                    used_arms.add(pid)
    if "mole_bow" in used_arms and "mole_arrow" in arm_ids:
        used_arms.add("mole_arrow")
    assert used_arms == arm_ids, f"Unmatched mole_* arms: {arm_ids - used_arms}"

    elapsed = time.perf_counter() - t0
    # Write ONLY `mole_tribe_manifest.json` — DO NOT touch `mole_tribe_arms_manifest.json`!
    write_culture_manifest(
        culture_id="mole_tribe",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
        manifest_stem="mole_tribe",
    )


if __name__ == "__main__":
    main()
