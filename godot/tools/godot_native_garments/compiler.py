"""Godot-Native 1K PBR Garment & Prop Compiler (`godot/tools/godot_native_garments/compiler.py`).

Bypasses legacy HTML/Three.js parity (`512px` WebGL limits, `.morph.bin`, `build.py` base64 HTML bundling,
`check_twin.py` constraints) and emits directly into `godot/data/characters/`:
  - `1024x1024` sRGB Albedo (`PNG`/`JPEG` Q95) sampling `core/materials/patterns/*` & `library/*`
  - `1024x1024` OpenGL Tangent-Space Normal Map (`normalTexture`, `scale = 0.92`) combining real on-disk
    `patterns/*/normal.jpg` + `library/*/normal.jpg` + procedural quilting/kozane/scute/cuneiform relief
  - `1024x1024` glTF 2.0 Packed ORM (`R = AO`, `G = Roughness`, `B = Metallic`) bound to BOTH
    `metallicRoughnessTexture` and `occlusionTexture`, read per-pixel in `kchar_push.gdshader` & `StandardMaterial3D`
  - Optional `emissiveTexture` + `emissiveFactor` for bioluminescent fungi, glowing vugs & forge embers
  - Analytical Lengyel `TANGENT` (`VEC4`, `5126`) vertex attribute on every glTF primitive
  - Direct `GSH1` `.gshapes.bin` blend-shape binary emission (zero `.morph.bin` intermediate!)
  - Automatic 4-arm (`arms=4`) lower-sleeve generation (`mods.fit_four` + `mods.split_lower` -> `.sleeves2.glb`)
  - Automatic volumetric fur-shell strip emission (`entry['fur']` for `kchar_fur.gdshader`)
  - Zero files written into `core/charactermodels/`!
"""
from __future__ import annotations

import copy
import io
import json
import math
import os
import shutil
import struct
import sys
import tempfile
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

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
LIBRARY_ROOT = REPO_ROOT / "core" / "materials" / "library"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_MANIFEST_DIR = HERE / "out"

if str(CHAR_TOOLS) not in sys.path:
    sys.path.insert(0, str(CHAR_TOOLS))

import arms2
import glbio
import make_mpfb
import mods
from garments import core as gcore
from garments import paint as gpaint

TEX_NATIVE = 1024
_PATTERN_PBR_CACHE: Dict[str, Dict[str, np.ndarray]] = {}
_LIB_PBR_CACHE: Dict[str, Dict[str, np.ndarray]] = {}


def srgb_hex_to_lin(hx: str) -> Tuple[float, float, float]:
    """Convert `#RRGGBB` sRGB hex to linear `(r, g, b)` tuple expected by `garments.paint`."""
    h = hx.lstrip("#")
    vals = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    lin = [((c / 12.92) if c <= 0.04045 else (((c + 0.055) / 1.055) ** 2.4)) for c in vals]
    return (round(lin[0], 5), round(lin[1], 5), round(lin[2], 5))


def register_palette(colors_hex_or_lin: Dict[str, Any]) -> None:
    """Register palette keys into `garments.paint.C` (accepts `#hex` strings or linear RGB tuples)."""
    for k, v in colors_hex_or_lin.items():
        if isinstance(v, str):
            gpaint.C[k] = srgb_hex_to_lin(v)
        else:
            gpaint.C[k] = tuple(float(x) for x in v)


def _resolve_lfs_path(p: Path) -> Path:
    if not p.exists():
        return p
    if hasattr(gpaint, "_resolve_lfs"):
        rp = gpaint._resolve_lfs(str(p))
        if rp:
            return Path(rp)
    return p


def _is_real_file(p: Path) -> bool:
    rp = _resolve_lfs_path(p)
    if not rp.exists() or rp.stat().st_size < 512:
        return False
    with open(rp, "rb") as f:
        head = f.read(64)
    return not head.startswith(b"version https://git-lfs")


def load_pattern_pbr(rel_path: str, size: int = 512) -> Optional[Dict[str, np.ndarray]]:
    """Load real on-disk `(albedo_lin, normal_xyz, roughness)` from `core/materials/patterns/<rel_path>`."""
    key = f"{rel_path}@{size}"
    if key in _PATTERN_PBR_CACHE:
        return _PATTERN_PBR_CACHE[key]
    pdir = PATTERNS_ROOT / rel_path
    alb_p = _resolve_lfs_path(pdir / "albedo.jpg")
    if not _is_real_file(alb_p):
        alb_p = _resolve_lfs_path(pdir / "albedo.png")
    if not _is_real_file(alb_p):
        _PATTERN_PBR_CACHE[key] = None
        return None

    alb_srgb = np.asarray(Image.open(alb_p).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
    alb_lin = np.power(np.clip(alb_srgb, 0.0, 1.0), 2.2)

    nrm_p = _resolve_lfs_path(pdir / "normal.jpg")
    if not _is_real_file(nrm_p):
        nrm_p = _resolve_lfs_path(pdir / "normal.png")
    if _is_real_file(nrm_p):
        n_raw = np.asarray(Image.open(nrm_p).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
        n_xyz = n_raw * 2.0 - 1.0
        n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
    else:
        lum = 0.2126 * alb_srgb[..., 0] + 0.7152 * alb_srgb[..., 1] + 0.0722 * alb_srgb[..., 2]
        dx = (np.roll(lum, -1, axis=1) - np.roll(lum, 1, axis=1)) * 2.0
        dy = (np.roll(lum, -1, axis=0) - np.roll(lum, 1, axis=0)) * 2.0
        n_xyz = np.dstack([-dx, -dy, np.ones_like(dx)])
        n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)

    rgh_p = _resolve_lfs_path(pdir / "roughness.png")
    if not _is_real_file(rgh_p):
        rgh_p = _resolve_lfs_path(pdir / "roughness.jpg")
    if _is_real_file(rgh_p):
        rgh = np.asarray(Image.open(rgh_p).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
    else:
        rgh = np.full((size, size), 0.76, dtype=np.float32)

    res = {"albedo_lin": alb_lin, "normal_xyz": n_xyz, "roughness": rgh}
    _PATTERN_PBR_CACHE[key] = res
    return res


def load_library_pbr(lib_id: str, size: int = 256) -> Optional[Dict[str, np.ndarray]]:
    """Load `(normal_xyz, roughness, ao)` from `core/materials/library/<lib_id>` if present on disk."""
    if not lib_id:
        return None
    key = f"{lib_id}@{size}"
    if key in _LIB_PBR_CACHE:
        return _LIB_PBR_CACHE[key]
    ldir = LIBRARY_ROOT / lib_id
    if not ldir.is_dir():
        _LIB_PBR_CACHE[key] = None
        return None
    nrm_p = _resolve_lfs_path(ldir / "normal.jpg")
    if not _is_real_file(nrm_p):
        nrm_p = _resolve_lfs_path(ldir / "normal.png")
    if not _is_real_file(nrm_p):
        _LIB_PBR_CACHE[key] = None
        return None
    n_raw = np.asarray(Image.open(nrm_p).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
    n_xyz = n_raw * 2.0 - 1.0
    n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)

    rgh = None
    for fn in ("roughness.png", "roughness.jpg"):
        rp = _resolve_lfs_path(ldir / fn)
        if _is_real_file(rp):
            rgh = np.asarray(Image.open(rp).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
            break
    ao = None
    for fn in ("ao.jpg", "ao.png"):
        ap = _resolve_lfs_path(ldir / fn)
        if _is_real_file(ap):
            ao = np.asarray(Image.open(ap).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
            break

    res = {"normal_xyz": n_xyz, "roughness": rgh, "ao": ao}
    _LIB_PBR_CACHE[key] = res
    return res


def _tile_sample_2d(arr: np.ndarray, out_h: int, out_w: int, rep_u: float, rep_v: float) -> np.ndarray:
    """Fast bilinear periodic tile sampler for `(H_src, W_src[, C])` into `(out_h, out_w[, C])`."""
    sh, sw = arr.shape[:2]
    u = ((np.arange(out_w, dtype=np.float32) + 0.5) / max(out_w, 1) * max(rep_u, 0.25)) % 1.0
    v = ((np.arange(out_h, dtype=np.float32) + 0.5) / max(out_h, 1) * max(rep_v, 0.25)) % 1.0
    fx = u * sw - 0.5
    fy = v * sh - 0.5
    x0 = np.floor(fx).astype(np.int32) % sw
    y0 = np.floor(fy).astype(np.int32) % sh
    x1 = (x0 + 1) % sw
    y1 = (y0 + 1) % sh
    wx = (fx - np.floor(fx))[None, :]
    wy = (fy - np.floor(fy))[:, None]
    if arr.ndim == 3:
        wx = wx[..., None]
        wy = wy[..., None]
    c00 = arr[np.ix_(y0, x0)]
    c10 = arr[np.ix_(y0, x1)]
    c01 = arr[np.ix_(y1, x0)]
    c11 = arr[np.ix_(y1, x1)]
    return (1.0 - wy) * ((1.0 - wx) * c00 + wx * c10) + wy * ((1.0 - wx) * c01 + wx * c11)


def _sobel_height_to_normal(hgt: np.ndarray, strength: float = 3.2) -> np.ndarray:
    """Convert `(H, W)` heightfield in `[0, 1]` to unit tangent-space `xyz` normal array."""
    hl = np.roll(hgt, 1, axis=1)
    hr = np.roll(hgt, -1, axis=1)
    hu = np.roll(hgt, 1, axis=0)
    hd = np.roll(hgt, -1, axis=0)
    dx = ((np.roll(hr, 1, axis=0) + 2.0 * hr + np.roll(hr, -1, axis=0))
          - (np.roll(hl, 1, axis=0) + 2.0 * hl + np.roll(hl, -1, axis=0))) * (0.125 * strength)
    dy = ((np.roll(hd, 1, axis=1) + 2.0 * hd + np.roll(hd, -1, axis=1))
          - (np.roll(hu, 1, axis=1) + 2.0 * hu + np.roll(hu, -1, axis=1))) * (0.125 * strength)
    n = np.dstack([-dx, -dy, np.ones_like(dx)])
    return n / np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-6)


def _blend_rnm(n1: np.ndarray, n2: np.ndarray, weight: float = 0.65) -> np.ndarray:
    """Reoriented normal blending between two unit `xyz` normal maps."""
    d = n2.copy()
    d[..., 0] *= weight
    d[..., 1] *= weight
    rx = n1[..., 0] + d[..., 0]
    ry = n1[..., 1] + d[..., 1]
    rz = np.maximum(0.2, n1[..., 2] * np.maximum(0.3, d[..., 2]))
    out = np.dstack([rx, ry, rz])
    return out / np.maximum(np.linalg.norm(out, axis=-1, keepdims=True), 1e-6)


def _procedural_relief(
    relief_kind: str, h: int, w: int, circ: float, length: float
) -> Tuple[np.ndarray, np.ndarray, Optional[np.ndarray]]:
    """Generate crisp micro-relief `(height_01, ao_mul, optional_metal_boost)` for Godot-native surface styles."""
    v = (np.arange(h, dtype=np.float32)[:, None] + 0.5) / max(h, 1)
    u = (np.arange(w, dtype=np.float32)[None, :] + 0.5) / max(w, 1)
    TAU = 2.0 * math.pi

    if relief_kind == "kozane_lacquer":
        # Sengoku/Shumari laced crimson urushi kozane lamellar rows + silk odoshi lacing cords
        n_rows = max(3, int(round(length / 0.042)))
        n_cols = max(12, int(round(circ / 0.024)))
        rv = (v * n_rows) % 1.0
        cu = (u * n_cols + 0.5 * np.floor(v * n_rows)) % 1.0
        lame_step = 0.72 * (1.0 - rv)
        seam_u = np.exp(-((np.minimum(cu, 1.0 - cu) / 0.08) ** 2))
        cord_v = np.exp(-(((rv - 0.22) / 0.09) ** 2)) * (0.5 + 0.5 * np.cos(TAU * cu * 2.0))
        hgt = np.clip(0.38 + 0.42 * lame_step - 0.22 * seam_u + 0.24 * cord_v, 0.0, 1.0)
        ao = np.clip(1.0 - 0.34 * np.exp(-((rv / 0.14) ** 2)) - 0.18 * seam_u, 0.52, 1.0)
        return hgt, ao, None

    if relief_kind == "salamander_scute":
        # Scyvoi overlapping heat-cured crater-salamander scutes & dorsal keel ridges
        n_rows = max(4, int(round(length / 0.036)))
        n_cols = max(10, int(round(circ / 0.034)))
        rv = (v * n_rows) % 1.0
        row_i = np.floor(v * n_rows)
        cu = ((u * n_cols + 0.5 * (row_i % 2.0)) % 1.0) - 0.5
        d = np.sqrt((cu * 1.35) ** 2 + ((rv - 0.35) * 1.1) ** 2)
        keel = np.exp(-((cu / 0.11) ** 2)) * (1.0 - np.clip(d * 1.6, 0.0, 1.0))
        rim = np.clip(1.0 - np.abs(d - 0.44) / 0.10, 0.0, 1.0)
        hgt = np.clip(0.62 - 0.40 * np.clip(d * 1.4, 0.0, 1.0) + 0.25 * keel - 0.12 * rim, 0.0, 1.0)
        ao = np.clip(1.0 - 0.36 * np.clip((d - 0.34) / 0.18, 0.0, 1.0), 0.50, 1.0)
        return hgt, ao, None

    if relief_kind == "quilted_kazaghand":
        # Diamond-stitched padded kazaghand / gambeson trapunto channels with brass stud bosses
        nu = max(8, int(round(circ / 0.048)))
        nv = max(3, int(round(length / 0.048)))
        d1 = np.abs(((u * nu + v * nv) % 1.0) - 0.5) * 2.0
        d2 = np.abs(((u * nu - v * nv) % 1.0) - 0.5) * 2.0
        stitch = np.minimum(d1, d2)
        puff = np.clip(stitch ** 0.55, 0.0, 1.0)
        cx = ((u * nu + v * nv) % 1.0) - 0.5
        cy = ((u * nu - v * nv) % 1.0) - 0.5
        stud = np.clip(1.0 - np.hypot(cx, cy) / 0.11, 0.0, 1.0)
        hgt = np.clip(0.24 + 0.58 * puff + 0.28 * stud, 0.0, 1.0)
        ao = np.clip(0.66 + 0.34 * puff, 0.55, 1.0)
        met_boost = (stud > 0.35).astype(np.float32) * 0.90
        return hgt, ao, met_boost

    if relief_kind == "pleated_hakama":
        # Crisp vertical architectural hakama / kiva pleats
        n_pl = max(10, int(round(circ / 0.042)))
        pu = (u * n_pl) % 1.0
        saw = 1.0 - np.abs(pu * 2.0 - 1.0)
        hgt = np.clip(0.25 + 0.62 * saw, 0.0, 1.0)
        ao = np.clip(0.68 + 0.32 * saw, 0.58, 1.0)
        return hgt, ao, None

    if relief_kind == "cuneiform_scale":
        # Zeijani overlapping cast-bronze / Raufarhólshellir basalt scales & stepped-arch embossing
        n_rows = max(4, int(round(length / 0.032)))
        n_cols = max(12, int(round(circ / 0.028)))
        rv = (v * n_rows) % 1.0
        row_i = np.floor(v * n_rows)
        cu = ((u * n_cols + 0.5 * (row_i % 2.0)) % 1.0) - 0.5
        arch = np.maximum(np.abs(cu) * 1.6, np.abs(rv - 0.42) * 1.4)
        step = np.where(arch < 0.42, 0.72, 0.32)
        rib = np.exp(-((cu / 0.09) ** 2)) * (arch < 0.38)
        hgt = np.clip(step + 0.20 * rib - 0.15 * rv, 0.0, 1.0)
        ao = np.clip(1.0 - 0.35 * (arch >= 0.42), 0.54, 1.0)
        return hgt, ao, None

    if relief_kind == "watered_fluted":
        # Shumari fluted watered-steel kula-khud / kabuto / vambrace ridges
        n_fl = max(12, int(round(circ / 0.022)))
        fu = (u * n_fl) % 1.0
        flute = np.abs(np.sin(math.pi * fu)) ** 0.75
        damascus = 0.06 * np.sin(TAU * (u * 22.0 + 0.35 * np.sin(TAU * v * 9.0)) + TAU * v * 14.0)
        hgt = np.clip(0.28 + 0.58 * flute + damascus, 0.0, 1.0)
        ao = np.clip(0.72 + 0.28 * flute, 0.62, 1.0)
        return hgt, ao, None

    # Default woven/felted micro-seam + border welt relief
    weave = 0.05 * np.sin(TAU * u * max(24.0, circ * 180.0)) + 0.05 * np.sin(TAU * v * max(16.0, length * 180.0))
    edge_welt = np.exp(-((np.minimum(v, 1.0 - v) / 0.035) ** 2)) * 0.18
    hgt = np.clip(0.50 + weave + edge_welt, 0.0, 1.0)
    ao = np.clip(0.96 - 0.14 * np.exp(-((np.minimum(v, 1.0 - v) / 0.022) ** 2)), 0.72, 1.0)
    return hgt, ao, None


def synthesize_godot_native_pbr_atlas(
    parts: Sequence[Any],
    lens: Sequence[Tuple[float, float]],
    share: Sequence[float],
    base_albedo_lin: np.ndarray,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, Optional[np.ndarray], Optional[Tuple[float, float, float]]]:
    """Build full `1024x1024` `(albedo_lin, orm_rgb, normal_rgb01, emissive_rgb01, emissive_factor)` for a piece."""
    H = W = TEX_NATIVE
    alb = base_albedo_lin.astype(np.float32).copy()
    ao_full = np.ones((H, W), dtype=np.float32)
    rgh_full = np.full((H, W), 0.80, dtype=np.float32)
    met_full = np.zeros((H, W), dtype=np.float32)
    nrm_xyz_full = np.dstack([
        np.zeros((H, W), dtype=np.float32),
        np.zeros((H, W), dtype=np.float32),
        np.ones((H, W), dtype=np.float32),
    ])
    emissive_full: Optional[np.ndarray] = None
    max_emissive = np.zeros(3, dtype=np.float32)

    y0 = 0
    for k, (p, (circ, length)) in enumerate(zip(parts, lens)):
        sh_h = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
        if y0 + sh_h > H:
            sh_h = max(1, H - y0)
        p_spec = getattr(p, "paint", None) or {}
        pbr_cfg: Dict[str, Any] = getattr(p, "pbr", None) or {}
        fab = str(p_spec.get("fabric") or "").lower()

        # 1. Base material defaults from fabric + explicit `p.pbr`
        is_metal_fab = fab.startswith(("metal.", "armor.")) and not any(t in fab for t in ("leather", "rawhide", "antler", "quilted"))
        is_lacquer = pbr_cfg.get("lacquer", False) or "lacquer" in fab or "urushi" in str(pbr_cfg.get("relief", ""))
        is_silk = "silk" in fab or "brocade" in fab or "damask" in fab or "velvet" in fab
        is_leather = fab.startswith(("leather.", "rubber.", "skin.", "chitin."))

        def_met = 0.91 if is_metal_fab else 0.0
        def_rgh = (
            0.22 if is_lacquer else
            0.28 if (is_metal_fab and any(t in fab for t in ("gold", "silver", "brass", "chrome", "paktong"))) else
            0.35 if is_metal_fab else
            0.48 if is_silk else
            0.58 if is_leather else
            0.84
        )
        base_met = float(pbr_cfg.get("metallic", def_met))
        base_rgh = float(pbr_cfg.get("roughness", def_rgh))
        relief_kind = str(pbr_cfg.get("relief", ""))
        if not relief_kind:
            if "squamata" in fab or "reptile" in fab:
                relief_kind = "salamander_scute"
            elif "lames" in fab or "lamellar" in fab:
                relief_kind = "kozane_lacquer"
            elif "quilted" in fab:
                relief_kind = "quilted_kazaghand"

        hgt_s, ao_s, met_boost = _procedural_relief(relief_kind, sh_h, W, max(circ, 0.04), max(length, 0.04))
        nrm_s = _sobel_height_to_normal(hgt_s, float(pbr_cfg.get("relief_strength", 3.2)))
        rgh_s = np.full((sh_h, W), base_rgh, dtype=np.float32)
        met_s = np.full((sh_h, W), base_met, dtype=np.float32)
        if met_boost is not None:
            met_s = np.maximum(met_s, met_boost)
            rgh_s = np.where(met_boost > 0.3, 0.28, rgh_s)

        # 2. Blend library surface normal/roughness/AO if available on disk
        lib_pbr = load_library_pbr(fab)
        if lib_pbr is not None:
            tile_m = max(float(gpaint.FABRIC.get(fab, 0.16)), 0.05)
            rep_u = max(1.0, round(max(circ, 0.05) / tile_m))
            rep_v = max(1.0, max(length, 0.05) / tile_m)
            lnrm = _tile_sample_2d(lib_pbr["normal_xyz"], sh_h, W, rep_u, rep_v)
            nrm_s = _blend_rnm(nrm_s, lnrm, 0.55)
            if lib_pbr["roughness"] is not None:
                lrgh = _tile_sample_2d(lib_pbr["roughness"], sh_h, W, rep_u, rep_v)
                rgh_s = np.clip(base_rgh + 0.35 * (lrgh - float(lrgh.mean())), 0.12, 0.95)
            if lib_pbr["ao"] is not None:
                lao = _tile_sample_2d(lib_pbr["ao"], sh_h, W, rep_u, rep_v)
                ao_s = np.clip(ao_s * (0.75 + 0.25 * lao), 0.45, 1.0)

        # 3. Blend real on-disk cultural pattern sheet (`albedo.jpg` + `normal.jpg` + `roughness.png`)!
        pat_rel = pbr_cfg.get("pattern")
        if pat_rel:
            pat = load_pattern_pbr(str(pat_rel), size=512)
            if pat is not None:
                rep_u = float(pbr_cfg.get("pat_rep_u", max(1.0, round(max(circ, 0.12) / 0.22))))
                rep_v = float(pbr_cfg.get("pat_rep_v", max(0.5, max(length, 0.08) / 0.22)))
                palb = _tile_sample_2d(pat["albedo_lin"], sh_h, W, rep_u, rep_v)
                pnrm = _tile_sample_2d(pat["normal_xyz"], sh_h, W, rep_u, rep_v)
                prgh = _tile_sample_2d(pat["roughness"], sh_h, W, rep_u, rep_v)
                albedo_mix = float(pbr_cfg.get("pat_albedo_mix", 0.62))
                tint_col = pbr_cfg.get("pat_tint")
                if tint_col is not None:
                    tc = np.asarray(srgb_hex_to_lin(tint_col) if isinstance(tint_col, str) else tint_col, dtype=np.float32)
                    lum_p = palb.mean(axis=-1, keepdims=True)
                    rel_l = np.clip(lum_p / max(float(lum_p.mean()), 0.06), 0.35, 1.75)
                    palb_tinted = 0.55 * palb + 0.45 * (tc[None, None, :] * rel_l)
                else:
                    palb_tinted = palb
                # Preserve painted trim bands (`p_spec['bands']`) at top/bottom while enriching main field
                alb[y0:y0 + sh_h] = np.clip(
                    alb[y0:y0 + sh_h] * (1.0 - albedo_mix) + palb_tinted * albedo_mix,
                    0.0, 1.0,
                )
                nrm_s = _blend_rnm(nrm_s, pnrm, float(pbr_cfg.get("pat_normal_mix", 0.80)))
                rgh_s = np.clip(0.55 * rgh_s + 0.45 * prgh, 0.12, 0.94)

        # 4. Per-band metallic/lacquer/embossed PBR overrides on single-wall garments!
        #    Any `band` in `p_spec['bands']` or `pbr_cfg['metal_bands']` (`[(f0, f1, met, rgh, bev)]`)
        #    gives crisp gilt/silver/urushi trim directly on matte cloth!
        len_m = max(length, 1e-4)
        for mb in pbr_cfg.get("pbr_bands", []):
            f0_b, f1_b, b_met, b_rgh = float(mb[0]), float(mb[1]), float(mb[2]), float(mb[3])
            r0_b = int(np.clip(round(f0_b / len_m * sh_h), 0, sh_h))
            r1_b = int(np.clip(round(f1_b / len_m * sh_h), 0, sh_h))
            if r1_b > r0_b:
                met_s[r0_b:r1_b, :] = b_met
                rgh_s[r0_b:r1_b, :] = b_rgh
                # Embossed raised border lip normal + seam AO
                bh_sub = np.zeros((sh_h, W), dtype=np.float32)
                bh_sub[r0_b:r1_b, :] = 0.35
                nrm_s = _blend_rnm(nrm_s, _sobel_height_to_normal(bh_sub, 2.6), 0.65)
                if r0_b > 1:
                    ao_s[max(0, r0_b - 2):r0_b, :] *= 0.78
                if r1_b < sh_h - 1:
                    ao_s[r1_b:min(sh_h, r1_b + 2), :] *= 0.78

        # Automatically detect bright metallic gold/silver/brass painted `bands` in `p_spec['bands']`
        if not pbr_cfg.get("disable_auto_band_metal", False):
            for b_tup in p_spec.get("bands", []):
                if len(b_tup) >= 5:
                    f0_b, f1_b, _, _, fg_c = b_tup[:5]
                    fg_arr = np.asarray(fg_c, dtype=np.float32)
                    # Warm gold/brass or bright silver trim band on non-metal cloth
                    is_goldish = (fg_arr[0] > 0.32 and fg_arr[1] > 0.18 and fg_arr[0] > fg_arr[2] * 1.6)
                    is_silverish = (fg_arr.min() > 0.42 and (fg_arr.max() - fg_arr.min()) < 0.12 and base_met < 0.2 and pbr_cfg.get("silver_trim", False))
                    if is_goldish or is_silverish:
                        if f0_b < 0 or f1_b < 0:
                            r0_b = int(np.clip(round((1.0 + f0_b / len_m) * sh_h), 0, sh_h))
                            r1_b = int(np.clip(round((1.0 + f1_b / len_m) * sh_h), 0, sh_h))
                        else:
                            r0_b = int(np.clip(round(f0_b / len_m * sh_h), 0, sh_h))
                            r1_b = int(np.clip(round(f1_b / len_m * sh_h), 0, sh_h))
                        if r1_b < r0_b:
                            r0_b, r1_b = r1_b, r0_b
                        if r1_b - r0_b >= 2:
                            strip_sub = alb[y0 + r0_b:y0 + r1_b]
                            dist_fg = np.linalg.norm(strip_sub - fg_arr[None, None, :], axis=-1)
                            fg_mask = np.clip(1.0 - dist_fg / 0.28, 0.0, 1.0)
                            met_s[r0_b:r1_b] = np.maximum(met_s[r0_b:r1_b], fg_mask * 0.88)
                            rgh_s[r0_b:r1_b] = np.where(fg_mask > 0.35, 0.28, rgh_s[r0_b:r1_b])

        # 5. Optional Emissive channel (e.g. Zeijani glow-fungus phials, bismuth vugs, forge/ember glow)
        em_col = pbr_cfg.get("emissive")
        if em_col is not None:
            if emissive_full is None:
                emissive_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = np.asarray(srgb_hex_to_lin(em_col) if isinstance(em_col, str) else em_col, dtype=np.float32)
            strength_e = float(pbr_cfg.get("emissive_energy", 1.8))
            em_val = ec * strength_e
            max_emissive = np.maximum(max_emissive, em_val)
            emissive_full[y0:y0 + sh_h] = em_val[None, None, :] * (0.75 + 0.25 * hgt_s[..., None])

        ao_full[y0:y0 + sh_h] = ao_s
        rgh_full[y0:y0 + sh_h] = rgh_s
        met_full[y0:y0 + sh_h] = met_s
        nrm_xyz_full[y0:y0 + sh_h] = nrm_s
        y0 = min(H - 1, y0 + sh_h)

    orm_rgb = np.dstack([
        np.clip(ao_full, 0.0, 1.0),
        np.clip(rgh_full, 0.06, 1.0),
        np.clip(met_full, 0.0, 1.0),
    ])
    nrm_rgb01 = np.clip(nrm_xyz_full * 0.5 + 0.5, 0.0, 1.0)

    em_tex01: Optional[np.ndarray] = None
    em_factor: Optional[Tuple[float, float, float]] = None
    if emissive_full is not None and float(max_emissive.max()) > 1e-4:
        scale_e = float(max_emissive.max())
        em_tex01 = np.clip(emissive_full / scale_e, 0.0, 1.0)
        em_factor = (round(scale_e, 4), round(scale_e, 4), round(scale_e, 4))

    return alb, orm_rgb, nrm_rgb01, em_tex01, em_factor


def compute_lengyel_tangents(P: np.ndarray, N: np.ndarray, UV: np.ndarray, T: np.ndarray) -> np.ndarray:
    """Compute exact Lengyel `VEC4` (`tx, ty, tz, sign`) vertex tangents for glTF 2.0 / Godot 4.7.2."""
    n_v = len(P)
    tan1 = np.zeros((n_v, 3), dtype=np.float64)
    tan2 = np.zeros((n_v, 3), dtype=np.float64)

    i0, i1, i2 = T[:, 0], T[:, 1], T[:, 2]
    v0, v1, v2 = P[i0].astype(np.float64), P[i1].astype(np.float64), P[i2].astype(np.float64)
    w0, w1, w2 = UV[i0].astype(np.float64), UV[i1].astype(np.float64), UV[i2].astype(np.float64)

    e1 = v1 - v0
    e2 = v2 - v0
    du1 = w1[:, 0] - w0[:, 0]
    dv1 = w1[:, 1] - w0[:, 1]
    du2 = w2[:, 0] - w0[:, 0]
    dv2 = w2[:, 1] - w0[:, 1]

    det = du1 * dv2 - du2 * dv1
    valid = np.abs(det) > 1e-10
    r = np.where(valid, 1.0 / np.where(valid, det, 1.0), 0.0)[:, None]
    sdir = (dv2[:, None] * e1 - dv1[:, None] * e2) * r
    tdir = (du1[:, None] * e2 - du2[:, None] * e1) * r

    for idx_arr in (i0, i1, i2):
        np.add.at(tan1, idx_arr, sdir)
        np.add.at(tan2, idx_arr, tdir)

    n_f64 = N.astype(np.float64)
    t_ortho = tan1 - n_f64 * np.sum(n_f64 * tan1, axis=1, keepdims=True)
    t_len = np.linalg.norm(t_ortho, axis=1, keepdims=True)
    fallback = np.where(np.abs(n_f64[:, 1:2]) < 0.9, np.array([[0.0, 1.0, 0.0]]), np.array([[1.0, 0.0, 0.0]]))
    fb_tan = np.cross(fallback, n_f64)
    fb_tan /= np.maximum(np.linalg.norm(fb_tan, axis=1, keepdims=True), 1e-8)
    t_unit = np.where(t_len > 1e-7, t_ortho / np.maximum(t_len, 1e-8), fb_tan)
    handed = np.where(np.sum(np.cross(n_f64, t_unit) * tan2, axis=1) < 0.0, -1.0, 1.0)
    return np.hstack([t_unit, handed[:, None]]).astype(np.float32)


def _upgrade_glb_with_godot_pbr(
    glb_path: Path,
    gid: str,
    alb_lin: np.ndarray,
    orm_rgb: np.ndarray,
    nrm_rgb01: np.ndarray,
    em_tex01: Optional[np.ndarray],
    em_factor: Optional[Tuple[float, float, float]],
    promote_joints_u16: bool = False,
) -> None:
    """Upgrade an assembled `.glb` in-place with 1K Albedo + 1K ORM + 1K OpenGL Normal + Emissive + `TANGENT`."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]

    P = glbio.accessor(j, b, at["POSITION"]).astype(np.float32)
    N = glbio.accessor(j, b, at["NORMAL"]).astype(np.float32)
    UV = glbio.accessor(j, b, at["TEXCOORD_0"]).astype(np.float32)
    T = glbio.accessor(j, b, prim["indices"]).reshape(-1, 3).astype(np.int32)
    tangents = compute_lengyel_tangents(P, N, UV, T)

    blobs: Dict[int, bytes] = {}
    if promote_joints_u16:
        j_acc = j["accessors"][at["JOINTS_0"]]
        if j_acc["componentType"] == 5121:
            JJ_u16 = glbio.accessor(j, b, at["JOINTS_0"]).astype(np.uint16)
            j_acc["componentType"] = 5123
            j["bufferViews"][j_acc["bufferView"]].pop("byteStride", None)
            blobs[j_acc["bufferView"]] = np.ascontiguousarray(JJ_u16).tobytes()

    # Add TANGENT attribute
    tan_bv = len(j["bufferViews"])
    j["bufferViews"].append({"buffer": 0, "byteOffset": 0, "byteLength": 0, "target": 34962})
    blobs[tan_bv] = np.ascontiguousarray(tangents).tobytes()
    tan_acc = len(j["accessors"])
    j["accessors"].append({
        "bufferView": tan_bv,
        "componentType": 5126,
        "count": len(tangents),
        "type": "VEC4",
    })
    at["TANGENT"] = tan_acc

    # Rebuild clean images & textures array: [0]=Albedo (1024 JPG Q95), [1]=ORM (1024 PNG), [2]=Normal (1024 JPG Q94), optional [3]=Emissive
    srgb = np.power(np.clip(alb_lin, 0.0, 1.0), 1.0 / 2.2)
    alb_buf = io.BytesIO()
    Image.fromarray(np.rint(srgb * 255.0).astype(np.uint8), "RGB").save(alb_buf, "JPEG", quality=95, subsampling=0)

    orm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(orm_rgb, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(orm_buf, "PNG", optimize=True)

    nrm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(nrm_rgb01, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(nrm_buf, "JPEG", quality=94, subsampling=0)

    if not j.get("samplers"):
        j["samplers"] = [{}]

    # Replace image[0] in-place and reset any older extra textures
    im0_bv = j["images"][0]["bufferView"]
    blobs[im0_bv] = alb_buf.getvalue()
    j["images"] = [{"bufferView": im0_bv, "mimeType": "image/jpeg", "name": f"{gid}_albedo"}]
    j["textures"] = [{"sampler": 0, "source": 0}]

    def _add_tex(raw_bytes: bytes, mime: str, tag: str) -> int:
        bv_i = len(j["bufferViews"])
        j["bufferViews"].append({"buffer": 0, "byteOffset": 0, "byteLength": 0})
        blobs[bv_i] = raw_bytes
        im_i = len(j["images"])
        j["images"].append({"bufferView": bv_i, "mimeType": mime, "name": f"{gid}_{tag}"})
        tx_i = len(j["textures"])
        j["textures"].append({"sampler": 0, "source": im_i})
        return tx_i

    orm_tx = _add_tex(orm_buf.getvalue(), "image/png", "orm")
    nrm_tx = _add_tex(nrm_buf.getvalue(), "image/jpeg", "normal")

    mat = j["materials"][0]
    mat["name"] = gid
    mat["doubleSided"] = True
    mat.pop("extensions", None)
    pbr = {
        "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
        "baseColorTexture": {"index": 0},
        "metallicFactor": 1.0,
        "roughnessFactor": 1.0,
        "metallicRoughnessTexture": {"index": orm_tx},
    }
    mat["pbrMetallicRoughness"] = pbr
    mat["occlusionTexture"] = {"index": orm_tx, "strength": 0.90}
    mat["normalTexture"] = {"index": nrm_tx, "scale": 0.92}

    if em_tex01 is not None and em_factor is not None:
        em_srgb = np.power(np.clip(em_tex01, 0.0, 1.0), 1.0 / 2.2)
        em_buf = io.BytesIO()
        Image.fromarray(np.rint(em_srgb * 255.0).astype(np.uint8), "RGB").save(em_buf, "PNG", optimize=True)
        em_tx = _add_tex(em_buf.getvalue(), "image/png", "emissive")
        mat["emissiveTexture"] = {"index": em_tx}
        mat["emissiveFactor"] = list(em_factor)
    else:
        mat.pop("emissiveTexture", None)
        mat.pop("emissiveFactor", None)

    buf_parts, off = [], 0
    for k_bv, v_bv in enumerate(j["bufferViews"]):
        o = v_bv.get("byteOffset", 0)
        data = blobs.get(k_bv, bytes(b[o:o + v_bv["byteLength"]]))
        pad = (-off) % 4
        buf_parts.append(b"\0" * pad)
        off += pad
        v_bv["byteOffset"], v_bv["byteLength"] = off, len(data)
        buf_parts.append(data)
        off += len(data)
    binb = b"".join(buf_parts) + b"\0" * ((-off) % 4)
    j["buffers"] = [{"byteLength": len(binb)}]
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    with open(glb_path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb)))
        f.write(struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(binb), 0x004E4942) + binb)


def _write_direct_gshapes(glb_path: Path, gsh_out: Path, gid: str) -> int:
    """Emit Godot `GSH1` `.gshapes.bin` directly from `BASE_MORPH_D` without `.morph.bin`!"""
    j, b = glbio.read_glb(glb_path.read_bytes())
    prim = j["meshes"][0]["primitives"][0]
    VI_arr = np.rint(glbio.accessor(j, b, prim["attributes"]["_VIDX"]).reshape(-1)).astype(np.int32)
    P_arr = glbio.accessor(j, b, prim["attributes"]["POSITION"]).astype(np.float64)

    # Map each vertex's _VIDX to nearest base body vertex morph delta
    _, near_base = gcore.BASE_TREE_GL.query(P_arr)
    used_vi = np.unique(VI_arr)
    first_gi = np.zeros(int(used_vi.max()) + 1, dtype=np.int32)
    for gi, vi in enumerate(VI_arr):
        first_gi[vi] = gi
    base_vidx_for_vi = gcore.BASE_VIDX[near_base[first_gi[used_vi]]]
    D_garment = np.zeros((gcore.BASE_MORPH_D.shape[0], int(used_vi.max()) + 1, 3), dtype=np.float32)
    D_garment[:, used_vi, :] = gcore.BASE_MORPH_D[:, base_vidx_for_vi, :]
    gsh_bytes = make_mpfb.godot_shapes(str(glb_path), lambda _n: gid, {"d_" + gid: D_garment})
    gsh_out.write_bytes(gsh_bytes)
    return len(gsh_bytes)


def _make_lower_arm_parts(upper_arm_parts: Sequence[Any]) -> List[Any]:
    """Transform upper-arm sleeve/cuff `Part`s onto the lower-arm pair (`Left2Arm`/`Right2Arm`) for `arms=4` tops!"""
    body_obj = mods.Body(str(gcore.BASE_GLB))
    out_parts = []
    for p in upper_arm_parts:
        P_gl = arms2.to_gl(p.P.reshape(-1, 3)).reshape(p.P.shape)
        sx = 1.0 if float(P_gl[..., 0].mean()) >= 0.0 else -1.0
        side = "Left" if sx > 0 else "Right"
        drop = arms2.drop_of(body_obj.bind, body_obj.jidx)
        off = np.array([-sx * arms2.INSET, -drop, arms2.fwd(drop)], dtype=np.float64)
        pv, R_mat = mods.hang(side, sx, body_obj.bind, body_obj.jidx)
        v_flat = P_gl.reshape(-1, 3) + off[None, :]
        v_rot = (v_flat - pv[None, :]) @ R_mat.T + pv[None, :]
        P_char = arms2.from_gl(v_rot).reshape(p.P.shape)
        p_low = copy.deepcopy(p)
        p_low.name = p.name + "_low2"
        p_low.P = P_char
        out_parts.append(p_low)
    return out_parts


def compile_godot_garment(
    gid: str,
    label: str,
    slot: str,
    parts: List[Any],
    culture: str,
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    allow_floating: bool = False,
    arms: int = 2,
    auto_clone_lower_sleeves: bool = True,
    lower_parts: Optional[List[Any]] = None,
) -> Dict[str, Any]:
    """Compile a single garment piece natively into `godot/data/characters/pieces/{BODY_ID}/` with 1K PBR + `GSH1`."""
    body_id = gcore.BODY_ID
    out_dir = GODOT_CHAR_DIR / "pieces" / body_id
    out_dir.mkdir(parents=True, exist_ok=True)

    full_parts = list(parts)
    lower_vi_ranges: List[List[int]] = []
    if arms == 4 and slot == "torso":
        if lower_parts is None and auto_clone_lower_sleeves:
            src_arm_parts = [
                p for p in full_parts
                if getattr(p, "is_arm", False) or "sleeve" in (getattr(p, "name", "") or "").lower() or "arm" in (getattr(p, "name", "") or "").lower()
            ]
            lower_parts = _make_lower_arm_parts(src_arm_parts)
        if lower_parts:
            vi_cur = sum(int(p.P.shape[0] * p.P.shape[1]) for p in full_parts)
            for lp in lower_parts:
                n_vi = int(lp.P.shape[0] * lp.P.shape[1])
                lower_vi_ranges.append([vi_cur, vi_cur + n_vi])
                vi_cur += n_vi
                full_parts.append(lp)

    # Redirect `gcore`'s temporary `.glb` + `.morph.bin` write away from `core/charactermodels/pieces` so core stays 100% clean!
    core_glb_path = gcore.ROOT / "pieces" / body_id / f"{gid}.glb"
    core_morph_path = gcore.ROOT / "pieces" / body_id / f"{gid}.morph.bin"
    existed_before = core_glb_path.exists()

    entry = gcore.assemble_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=full_parts,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
        culture=culture,
        allow_floating=allow_floating,
    )

    dst_glb = out_dir / f"{gid}.glb"
    shutil.move(str(core_glb_path), str(dst_glb))
    if core_morph_path.exists() and not existed_before:
        core_morph_path.unlink()

    # Recompute exact part lengths & shares matching `assemble_garment` (`core.py:1326-1337`) so our 1K PBR strips align pixel-for-pixel!
    lens = [p.lengths() for p in full_parts]
    raw_w = []
    for p_item, l_item in zip(full_parts, lens):
        pnt = getattr(p_item, "paint", None) or {}
        if pnt.get("panels"):
            raw_w.append(2.2 * max(0.10, l_item[1]))
        elif pnt.get("bands"):
            raw_w.append(max(0.05, l_item[1]))
        else:
            raw_w.append(max(0.015, 0.25 * l_item[1]))
    tot_w = sum(raw_w)
    share = [rw / tot_w for rw in raw_w]

    # Extract linear base albedo already baked by `assemble_garment` and enrich with full 1K PBR channels!
    j_tmp, b_tmp = glbio.read_glb(dst_glb.read_bytes())
    im0 = j_tmp["images"][0]
    bv0 = j_tmp["bufferViews"][im0["bufferView"]]
    raw_im0 = bytes(b_tmp[bv0.get("byteOffset", 0):bv0.get("byteOffset", 0) + bv0["byteLength"]])
    base_srgb = np.asarray(Image.open(io.BytesIO(raw_im0)).convert("RGB").resize((TEX_NATIVE, TEX_NATIVE), Image.LANCZOS), dtype=np.float32) / 255.0
    base_lin = np.power(np.clip(base_srgb, 0.0, 1.0), 2.2)

    alb_lin, orm_rgb, nrm_rgb01, em_tex01, em_factor = synthesize_godot_native_pbr_atlas(
        full_parts, lens, share, base_lin
    )
    _upgrade_glb_with_godot_pbr(
        dst_glb, gid, alb_lin, orm_rgb, nrm_rgb01, em_tex01, em_factor,
        promote_joints_u16=(arms == 4),
    )

    # Extract volumetric `fur` strips (`kchar_fur.gdshader`) if any Part declares `p.pbr['fur']`
    fur_rows = []
    y0_f = 0
    for k_f, (p_f, (circ_f, len_f)) in enumerate(zip(full_parts, lens)):
        sh_f = TEX_NATIVE - y0_f if k_f == len(full_parts) - 1 else max(4, int(round(share[k_f] * TEX_NATIVE)))
        if y0_f + sh_f > TEX_NATIVE:
            sh_f = max(1, TEX_NATIVE - y0_f)
        fur_kind = (getattr(p_f, "pbr", None) or {}).get("fur")
        if fur_kind in ("short", "plush", "pelt", "astrakhan", "trim"):
            v0_uv = round(y0_f / float(TEX_NATIVE), 5)
            v1_uv = round((y0_f + sh_f) / float(TEX_NATIVE), 5)
            fur_rows.append([v0_uv, v1_uv, fur_kind, round(max(circ_f, 0.08), 4), round(max(len_f, 0.04), 4)])
        y0_f = min(TEX_NATIVE - 1, y0_f + sh_f)
    if fur_rows:
        entry["fur"] = fur_rows

    # 4-Arm `Gēdu-šu` support (`mods.fit_four` + `mods.split_lower`)
    if arms == 4 and slot == "torso" and lower_vi_ranges:
        entry["arms"] = 4
        flesh_glb = GODOT_CHAR_DIR / "pieces" / body_id / "mod_arms_flesh.glb"
        mods.fit_four(str(dst_glb), str(flesh_glb), lower_vi_ranges)
        slv2_glb = out_dir / f"{gid}.sleeves2.glb"
        if mods.split_lower(str(dst_glb), str(slv2_glb), lower_vi_ranges):
            entry["sleeves2"] = f"pieces/{body_id}/{gid}.sleeves2.glb"
            _write_direct_gshapes(slv2_glb, out_dir / f"{gid}.sleeves2.gshapes.bin", gid)

    _write_direct_gshapes(dst_glb, out_dir / f"{gid}.gshapes.bin", gid)
    entry["made_by"] = "godot_native"
    entry["godot_native"] = True
    entry.pop("_body", None)
    return entry


# ===========================================================================================================
# GODOT-NATIVE HELD WEAPON & SHIELD COMPILER (`godot/data/characters/pieces/props/<prop_id>.glb`)
# ===========================================================================================================

class NativePropMesh:
    """Fast procedural 3D weapon/shield builder in `skeleton.json` hand grip space (`+Y` shaft/blade, `+Z` edge/front, `+X` palm out)."""

    def __init__(self) -> None:
        self.P: List[np.ndarray] = []
        self.N: List[np.ndarray] = []
        self.UV: List[np.ndarray] = []
        self.T: List[np.ndarray] = []
        self.MAT_ID: List[int] = []
        self._v_off = 0

    def add_lathe(
        self,
        yz_profile: Sequence[Tuple[float, float, float]],
        n_seg: int = 18,
        scale_xz: Tuple[float, float] = (1.0, 1.0),
        offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        mat_slot: int = 0,
    ) -> None:
        """Revolve `(y, r)` or `(y, rx, rz)` profile around `+Y` axis."""
        prof = [(p[0], p[1], p[1]) if len(p) == 2 else p for p in yz_profile]
        R_cnt = len(prof)
        C_cnt = n_seg + 1
        pts = np.zeros((R_cnt, C_cnt, 3), dtype=np.float32)
        uvs = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
        ox, oy, oz = offset
        sx, sz = scale_xz
        for i, (yv, rx, rz) in enumerate(prof):
            v_c = i / max(R_cnt - 1, 1)
            for j in range(C_cnt):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                pts[i, j] = (ox + math.cos(ang) * rx * sx, oy + yv, oz + math.sin(ang) * rz * sz)
                uvs[i, j] = (j / float(n_seg), v_c)
        self._append_grid(pts, uvs, mat_slot)

    def add_blade(
        self,
        spine_yz: Sequence[Tuple[float, float, float, float]],
        offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        mat_slot: int = 0,
    ) -> None:
        """Build a sharp diamond-section curved or straight blade from `(y, z_center, width_z, half_thick_x)` stations."""
        R_cnt = len(spine_yz)
        C_cnt = 5  # diamond section: edge+ (+Z), flat+ (+X), spine (-Z), flat- (-X), edge+ (+Z seam)
        pts = np.zeros((R_cnt, C_cnt, 3), dtype=np.float32)
        uvs = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
        ox, oy, oz = offset
        for i, (yv, zc, wz, tx) in enumerate(spine_yz):
            v_c = i / max(R_cnt - 1, 1)
            ring = [
                (ox, oy + yv, oz + zc + wz * 0.5),
                (ox + tx, oy + yv, oz + zc),
                (ox, oy + yv, oz + zc - wz * 0.5),
                (ox - tx, oy + yv, oz + zc),
                (ox, oy + yv, oz + zc + wz * 0.5),
            ]
            for j in range(C_cnt):
                pts[i, j] = ring[j]
                uvs[i, j] = (j / 4.0, v_c)
        self._append_grid(pts, uvs, mat_slot)

    def add_shield_dish(
        self,
        radius_y: float,
        radius_z: float,
        dome_x: float = 0.055,
        thick: float = 0.012,
        n_rings: int = 7,
        n_seg: int = 28,
        center: Tuple[float, float, float] = (0.045, 0.0, 0.0),
        mat_front: int = 0,
        mat_rim: int = 1,
    ) -> None:
        """Build a double-sided domed shield dish facing `+X` (out of left palm in `skeleton.json` grip space!)."""
        cx, cy, cz = center
        for sign_face, dx_off, m_id in ((1.0, thick * 0.5, mat_front), (-1.0, -thick * 0.5, mat_rim)):
            pts = np.zeros((n_rings, n_seg + 1, 3), dtype=np.float32)
            uvs = np.zeros((n_rings, n_seg + 1, 2), dtype=np.float32)
            for i in range(n_rings):
                t = i / max(n_rings - 1, 1)
                r_f = max(0.004, t)
                arch = dome_x * (1.0 - t * t)
                for j in range(n_seg + 1):
                    ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                    py = cy + math.cos(ang) * radius_y * r_f
                    pz = cz + math.sin(ang) * radius_z * r_f
                    px = cx + arch + dx_off
                    pts[i, j] = (px, py, pz)
                    uvs[i, j] = (0.5 + 0.48 * t * math.cos(ang), 0.5 + 0.48 * t * math.sin(ang))
            self._append_grid(pts, uvs, m_id, flip=(sign_face < 0))

    def add_box(
        self,
        center: Tuple[float, float, float],
        half_extents: Tuple[float, float, float],
        mat_slot: int = 0,
    ) -> None:
        cx, cy, cz = center
        hx, hy, hz = half_extents
        axes = [np.array([hx, 0, 0]), np.array([0, hy, 0]), np.array([0, 0, hz])]
        c = np.array([cx, cy, cz], dtype=np.float32)
        for fi in range(3):
            ua, va = axes[(fi + 1) % 3], axes[(fi + 2) % 3]
            for sgn in (1.0, -1.0):
                out_v = sgn * axes[fi]
                u_ax, v_ax = ua, va
                if np.cross(u_ax, v_ax).dot(out_v) < 0:
                    u_ax, v_ax = v_ax, u_ax
                fc = c + out_v
                quad = np.array([
                    [fc - u_ax - v_ax, fc + u_ax - v_ax],
                    [fc - u_ax + v_ax, fc + u_ax + v_ax],
                ], dtype=np.float32)
                uv = np.array([[[0.0, 0.0], [1.0, 0.0]], [[0.0, 1.0], [1.0, 1.0]]], dtype=np.float32)
                self._append_grid(quad, uv, mat_slot)

    def _append_grid(self, pts: np.ndarray, uvs: np.ndarray, mat_slot: int, flip: bool = False) -> None:
        R_cnt, C_cnt = pts.shape[:2]
        flat_p = pts.reshape(-1, 3)
        flat_uv = uvs.reshape(-1, 2)
        tris = []
        for i in range(R_cnt - 1):
            for j in range(C_cnt - 1):
                a = i * C_cnt + j
                b = (i + 1) * C_cnt + j
                c = (i + 1) * C_cnt + (j + 1)
                d = i * C_cnt + (j + 1)
                if flip:
                    tris.append((a, c, b))
                    tris.append((a, d, c))
                else:
                    tris.append((a, b, c))
                    tris.append((a, c, d))
        t_arr = np.array(tris, dtype=np.int32)
        va, vb, vc = flat_p[t_arr[:, 0]], flat_p[t_arr[:, 1]], flat_p[t_arr[:, 2]]
        fn = np.cross(vb - va, vc - va)
        vn = np.zeros_like(flat_p, dtype=np.float64)
        for k in range(3):
            np.add.at(vn, t_arr[:, k], fn)
        vn /= np.maximum(np.linalg.norm(vn, axis=1, keepdims=True), 1e-9)

        self.P.append(flat_p)
        self.N.append(vn.astype(np.float32))
        self.UV.append(flat_uv)
        self.T.append(t_arr + self._v_off)
        self.MAT_ID.append(np.full(len(flat_p), mat_slot, dtype=np.int32))
        self._v_off += len(flat_p)


def export_native_prop_glb(
    prop_id: str,
    mesh: NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
) -> Dict[str, Any]:
    """Export a multi-slot PBR weapon/shield `.glb` directly to `godot/data/characters/pieces/props/<prop_id>.glb`."""
    out_dir = GODOT_CHAR_DIR / "pieces" / "props"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / f"{prop_id}.glb"

    n_slots = max(1, len(slot_materials))
    H = W = 512
    alb = np.zeros((H, W, 3), dtype=np.float32)
    orm = np.dstack([np.ones((H, W), np.float32), np.full((H, W), 0.5, np.float32), np.zeros((H, W), np.float32)])
    nrm = np.dstack([np.zeros((H, W), np.float32), np.zeros((H, W), np.float32), np.ones((H, W), np.float32)])
    em_full: Optional[np.ndarray] = None
    em_max = 0.0

    band_h = H // n_slots
    for si, sm in enumerate(slot_materials):
        y0 = si * band_h
        y1 = H if si == n_slots - 1 else (si + 1) * band_h
        sh = y1 - y0
        col_lin = np.asarray(srgb_hex_to_lin(sm["color"]) if isinstance(sm["color"], str) else sm["color"], dtype=np.float32)
        met = float(sm.get("metallic", 0.0))
        rgh = float(sm.get("roughness", 0.55))
        relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else ""))
        hgt_s, ao_s, _ = _procedural_relief(relief, sh, W, 0.25, 0.35)
        nrm_s = _sobel_height_to_normal(hgt_s, 2.8)
        alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)

        pat_rel = sm.get("pattern")
        if pat_rel:
            pat = load_pattern_pbr(str(pat_rel), size=256)
            if pat is not None:
                palb = _tile_sample_2d(pat["albedo_lin"], sh, W, 2.0, 1.5)
                pnrm = _tile_sample_2d(pat["normal_xyz"], sh, W, 2.0, 1.5)
                prgh = _tile_sample_2d(pat["roughness"], sh, W, 2.0, 1.5)
                mix_a = float(sm.get("pat_mix", 0.65))
                alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                nrm_s = _blend_rnm(nrm_s, pnrm, 0.75)
                rgh_arr = np.clip(0.5 * rgh + 0.5 * prgh, 0.12, 0.92)
            else:
                rgh_arr = np.full((sh, W), rgh, dtype=np.float32)
        else:
            rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = np.asarray(srgb_hex_to_lin(sm["emissive"]) if isinstance(sm["emissive"], str) else sm["emissive"], dtype=np.float32)
            e_en = float(sm.get("emissive_energy", 2.0))
            em_full[y0:y1] = ec[None, None, :] * e_en
            em_max = max(em_max, float((ec * e_en).max()))

        alb[y0:y1] = alb_s
        orm[y0:y1, :, 0] = ao_s
        orm[y0:y1, :, 1] = rgh_arr
        orm[y0:y1, :, 2] = met
        nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

    P_all = np.concatenate(mesh.P, axis=0).astype(np.float32)
    N_all = np.concatenate(mesh.N, axis=0).astype(np.float32)
    UV_raw = np.concatenate(mesh.UV, axis=0).astype(np.float32)
    M_all = np.concatenate(mesh.MAT_ID, axis=0)
    T_all = np.concatenate(mesh.T, axis=0).astype(np.uint16)

    # Remap UV.y into each vertex's material band
    UV_all = UV_raw.copy()
    for si in range(n_slots):
        mask = M_all == si
        v0 = (si * band_h + 2.0) / H
        v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 2.0) / H
        UV_all[mask, 1] = v0 + np.clip(UV_raw[mask, 1], 0.0, 1.0) * (v1 - v0)

    TAN_all = compute_lengyel_tangents(P_all, N_all, UV_all, T_all.astype(np.int32))

    # Encode glTF 2.0 binary
    bvs, accs, blobs = [], [], []

    def _put_arr(arr: np.ndarray, ctype: int, vtype: str, target: int, minmax: bool = False) -> int:
        raw = np.ascontiguousarray(arr).tobytes()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw), "target": target})
        blobs.append(raw)
        a_obj: Dict[str, Any] = {"bufferView": bv_i, "componentType": ctype, "count": len(arr), "type": vtype}
        if minmax:
            a_obj["min"] = [float(x) for x in arr.min(axis=0)]
            a_obj["max"] = [float(x) for x in arr.max(axis=0)]
        ai = len(accs)
        accs.append(a_obj)
        return ai

    ai_pos = _put_arr(P_all, 5126, "VEC3", 34962, minmax=True)
    ai_nrm = _put_arr(N_all, 5126, "VEC3", 34962)
    ai_tan = _put_arr(TAN_all, 5126, "VEC4", 34962)
    ai_uv = _put_arr(UV_all, 5126, "VEC2", 34962)
    ai_idx = _put_arr(T_all.reshape(-1), 5123, "SCALAR", 34963)

    images, textures = [], []

    def _put_img(rgb01: np.ndarray, is_srgb: bool, fmt: str, tag: str) -> int:
        vis = np.power(np.clip(rgb01, 0.0, 1.0), 1.0 / 2.2) if is_srgb else np.clip(rgb01, 0.0, 1.0)
        buf = io.BytesIO()
        im = Image.fromarray(np.rint(vis * 255.0).astype(np.uint8), "RGB")
        if fmt == "PNG":
            im.save(buf, "PNG", optimize=True)
            mime = "image/png"
        else:
            im.save(buf, "JPEG", quality=94, subsampling=0)
            mime = "image/jpeg"
        raw = buf.getvalue()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": mime, "name": f"{prop_id}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    tx_alb = _put_img(alb, True, "JPEG", "alb")
    tx_orm = _put_img(orm, False, "PNG", "orm")
    tx_nrm = _put_img(nrm, False, "JPEG", "nrm")

    mat_def: Dict[str, Any] = {
        "name": prop_id,
        "doubleSided": True,
        "pbrMetallicRoughness": {
            "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
            "baseColorTexture": {"index": tx_alb},
            "metallicFactor": 1.0,
            "roughnessFactor": 1.0,
            "metallicRoughnessTexture": {"index": tx_orm},
        },
        "occlusionTexture": {"index": tx_orm, "strength": 0.90},
        "normalTexture": {"index": tx_nrm, "scale": 0.90},
    }
    if em_full is not None and em_max > 1e-4:
        tx_em = _put_img(em_full / em_max, True, "PNG", "em")
        mat_def["emissiveTexture"] = {"index": tx_em}
        mat_def["emissiveFactor"] = [round(em_max, 4)] * 3

    off = 0
    packed_parts = []
    for k_i, raw in enumerate(blobs):
        pad = (-off) % 4
        packed_parts.append(b"\0" * pad)
        off += pad
        bvs[k_i]["byteOffset"] = off
        bvs[k_i]["byteLength"] = len(raw)
        packed_parts.append(raw)
        off += len(raw)
    binb = b"".join(packed_parts) + b"\0" * ((-off) % 4)

    gltf_j = {
        "asset": {"version": "2.0", "generator": "Krator Godot-Native Prop Compiler"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": prop_id, "mesh": 0}],
        "meshes": [{
            "name": prop_id,
            "primitives": [{
                "attributes": {"POSITION": ai_pos, "NORMAL": ai_nrm, "TANGENT": ai_tan, "TEXCOORD_0": ai_uv},
                "indices": ai_idx,
                "material": 0,
            }],
        }],
        "materials": [mat_def],
        "samplers": [{}],
        "images": images,
        "textures": textures,
        "bufferViews": bvs,
        "accessors": accs,
        "buffers": [{"byteLength": len(binb)}],
    }
    js = json.dumps(gltf_j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    with open(out_path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb)))
        f.write(struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(binb), 0x004E4942) + binb)

    rec = dict(prop_meta)
    rec["id"] = prop_id
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["godot_native"] = True
    return rec


def write_culture_manifest(
    culture_id: str,
    people_entry: Dict[str, Any],
    male_items: List[Dict[str, Any]],
    female_items: List[Dict[str, Any]],
    props_list: List[Dict[str, Any]],
    elapsed_sec: float,
) -> Path:
    """Save isolated per-culture Godot-native manifest to `godot/tools/godot_native_garments/out/<culture_id>_manifest.json`."""
    OUT_MANIFEST_DIR.mkdir(parents=True, exist_ok=True)
    people_entry = dict(people_entry)
    people_entry["godot_native"] = True
    out_path = OUT_MANIFEST_DIR / f"{culture_id}_manifest.json"

    m_glb_bytes = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in male_items if (GODOT_CHAR_DIR / it["glb"]).exists())
    f_glb_bytes = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in female_items if (GODOT_CHAR_DIR / it["glb"]).exists())
    p_glb_bytes = sum((GODOT_CHAR_DIR / p["glb"]).stat().st_size for p in props_list if (GODOT_CHAR_DIR / p["glb"]).exists())

    payload = {
        "culture": culture_id,
        "compile_seconds": round(elapsed_sec, 2),
        "male_count": len(male_items),
        "female_count": len(female_items),
        "prop_count": len(props_list),
        "total_glb_mb": round((m_glb_bytes + f_glb_bytes + p_glb_bytes) / (1024.0 * 1024.0), 2),
        "people": people_entry,
        "male_items": male_items,
        "female_items": female_items,
        "props": props_list,
    }
    out_path.write_text(json.dumps(payload, indent=1), encoding="utf-8", newline="\n")
    print(
        f"[GODOT-NATIVE OK] {culture_id}: {len(male_items)}M + {len(female_items)}F garments + {len(props_list)} props "
        f"({payload['total_glb_mb']} MiB) compiled in {elapsed_sec:.2f}s -> {out_path}"
    )
    return out_path
