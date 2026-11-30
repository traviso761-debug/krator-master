"""Godot-Native Lizardmen (*Great Rift Six-Caste Saurian Autarky*) Wardrobe Kit (`lizardmen_native.py`).

Builds the complete 100% Godot-native v2 `lizardmen` cultural wardrobe directly into `godot/data/characters/`:
  - 10 symmetric M+F tiers x 6 slots = 120 rigged 1K PBR + `UV2`-beveled garments (`60` `mpfb_male` + `60` `mpfb_female`
    `lzn_{m,f}_*.{glb,gshapes.bin}`)
  - Showcases ALL 23 `liz_*` & `msh_lizardman_*` cultural weapons, shields, tools, and snout-safe vessels in `props.json`
  - Isolated culture manifest (`godot/tools/godot_native_garments/out/lizardmen_manifest.json`)
  - Zero files written or touched inside `core/charactermodels/`!

Strict Saurian Anatomy & Cultural Material Taboos (`LORE.md` §6.20, `garments-and-armor.md` §2.7 & §3.4):
  1. `0.00` Ferrous Iron / Steel & `0.00` Woven Loom Cloth! Every single `Part` uses archaic Shang/Zhou verdigris &
     burnished cast bronze (`metal.bronze`, `metal.bronze.verdigris`, `armor.lamellar.bronze`), oxblood & ebony
     beetle-wing lacquer (`armor.lamellar.urushi`), butchered Great-Rift hexapod chitin (`leather.chitin.carapace`,
     `armor.lamellar.chitin`), carved bone/osteoderm (`armor.osteoderm.scute`), nephrite/nacre (`shell.nacre`),
     flaked obsidian (`stone.obsidian.pancake_flaked`), reptile rawhide (`leather.reptile.scute`), and bundled
     marsh-reed (`straw.reed.plaited`), bound to `core/materials/patterns/lizardmen/*`.
  2. Reptile Head, Neck Crest & Sacral Tail Clearance (`scale = 1.25`, `mods = ["mod_head_lizard", "mod_tail"]`):
     - Every `head` item sets `fits_beast=True, covers_face=False, covers_hair=True` and conforms cleanly outside
       BOTH the human skull and `mod_head_lizard.glb` upper cranium with zero human face masks.
     - Every `torso` item sets `open_torso=True` (omitting `hide` and `'Human.nipple'`) and keeps the dorsal cervical
       midline open so `crest_neck` dorsal scales are preserved.
     - Every `legs` item sets `legged=False, fits_beast=True` (`hides <= 40`) using open-seat `arc=(0.28*pi, 1.72*pi)`
       Shang bronze/chitin/reed pteruges, aprons, and tassets clearing the sacral `mod_tail` root.

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/lizardmen_native.py
"""
from __future__ import annotations

from contextlib import contextmanager
import json
import math
import os
import struct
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
PROPS_JSON = GODOT_CHAR_DIR / "props.json"

if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))
if str(CHAR_TOOLS) not in sys.path:
    sys.path.insert(0, str(CHAR_TOOLS))

import arms2
import compiler as _compiler
from compiler import (
    compile_godot_garment,
    register_palette,
    write_culture_manifest,
)
import glbio
from garments import core
from garments import paint as paint_mod
from garments.core import (
    Part, J, L, R, FastBVH, set_body, spine_at, first_hit, head_frame, chest_front,
)
from garments.paint import P, B, PN, C, leathery
from garments.types.torso import torso_tube, collar_disc, band
from garments.types.limbs import sleeve
from garments.types.footwear import sandal
from garments.types.headgear import crest, horn
from garments.types.accoutrements import blob, tube as _acc_tube
from garments.types import armor as garmor
from garments.types import plate_forge as pf


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

ALLOWED_SAURIAN_FABRICS = {
    "metal.bronze",
    "metal.bronze.verdigris",
    "armor.lamellar.bronze",
    "armor.lamellar.urushi",
    "leather.chitin.carapace",
    "armor.lamellar.chitin",
    "armor.osteoderm.scute",
    "leather.reptile.scute",
    "straw.reed.plaited",
    "shell.nacre",
    "stone.obsidian.pancake_flaked",
}

FORBIDDEN_TABOO_TOKENS = (
    "iron", "steel", "mail", "lorica", "republic", "uruk", "salvage",
    "cloth", "wool", "cotton", "linen", "silk", "felt", "velvet", "canvas", "bazin", "brocade",
)

# ===========================================================================================================
# 1. LIZARDMEN PALETTE & ALL 6 ON-DISK PATTERNS (`core/materials/patterns/lizardmen/*`)
# ===========================================================================================================
LZN_PALETTE_HEX = {
    "lzn_verdigris":    "#478f7c",
    "lzn_patina_deep":  "#275e52",
    "lzn_cast_bronze":  "#8c6b39",
    "lzn_gilt_bronze":  "#caa048",
    "lzn_oxblood":      "#751c20",
    "lzn_crimson_lac":  "#962828",
    "lzn_ebon_lac":     "#1f1b1c",
    "lzn_chitin_moss":  "#334f36",
    "lzn_chitin_olive": "#4a6638",
    "lzn_gila_amber":   "#d47a1e",
    "lzn_bone_ivory":   "#d8ceb4",
    "lzn_marsh_reed":   "#8c8556",
    "lzn_sedge_dark":   "#595336",
    "lzn_rawhide":      "#6e5238",
    "lzn_nephrite":     "#388764",
    "lzn_obsidian":     "#1a1d21",
}

LZN_PATTERNS = {
    "lzn_shang_lam":    "lizardmen/shang-leiwen-lamellar",
    "lzn_leiwen":       "lizardmen/leiwen",
    "lzn_leiwen_b":     "lizardmen/leiwen-b",
    "lzn_spiral_eye":   "lizardmen/spiral-eye",
    "lzn_glyph_band":   "lizardmen/glyph-band",
    "lzn_glyph_band_b": "lizardmen/glyph-band-b",
}
_LZN_MOTIF_CACHE: Dict[str, np.ndarray] = {}
_BEAST_BVH_CACHE: Dict[str, FastBVH] = {}
_SAURIAN_CHEST_CACHE: Dict[str, Tuple[FastBVH, np.ndarray, cKDTree]] = {}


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
    if "spiral-eye" in rel_path:
        # Neutralize raw purple cast in spiral-eye source sheet into warm antique bronze/jade relief while keeping full contrast
        lum_se = 0.299 * alb_srgb[..., 0] + 0.587 * alb_srgb[..., 1] + 0.114 * alb_srgb[..., 2]
        warm_se = np.dstack([lum_se * 1.04, lum_se * 1.02, lum_se * 0.86])
        alb_srgb = np.clip(0.82 * warm_se + 0.18 * alb_srgb, 0.0, 1.0)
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
        rgh = np.full((size, size), 0.45, dtype=np.float32)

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


def verify_lzn_patterns() -> None:
    for k, rel in LZN_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 1024:
            raise FileNotFoundError(f"Missing Lizardmen pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_lzn_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.24) -> np.ndarray:
    if key not in _LZN_MOTIF_CACHE:
        rel = LZN_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _LZN_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _LZN_MOTIF_CACHE[key]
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
    eff_blend = 0.80 if key == "lzn_spiral_eye" else blend
    return np.clip((1.0 - eff_blend) * samp + eff_blend * pal, 0.0, 1.0)


@contextmanager
def lizardmen_motif_scope():
    verify_lzn_patterns()
    register_palette(LZN_PALETTE_HEX)
    orig_motif = paint_mod.motif
    orig_pat_loader = _compiler.load_pattern_pbr
    orig_lib_loader = _compiler.load_library_pbr

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in LZN_PATTERNS:
            return _sample_lzn_motif(base, w, h, fg, bg, aspect=aspect)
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
# 2. SAURIAN ANATOMY (`mod_head_lizard`, `crest_neck`, `mod_tail`) & ZERO-IRON/CLOTH HELPERS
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


def _restore_paint(parts_or_part: Any, paint_dict: Dict[str, Any]) -> Any:
    """Guarantee `armor.py` / `plate_forge.py` never overwrite non-ferrous fabrics with `'metal.steel'`!"""
    for pt in _flat([parts_or_part]):
        pt.paint = dict(paint_dict)
    return parts_or_part


def _get_lizard_head_bvh(body_id: str) -> FastBVH:
    """Load `mod_head_lizard.glb` upper reptile cranium (excluding thin sagittal crest blades) from `godot/data/characters/`."""
    if body_id in _BEAST_BVH_CACHE:
        return _BEAST_BVH_CACHE[body_id]
    glb_p = GODOT_CHAR_DIR / "pieces" / body_id / "mod_head_lizard.glb"
    j, buf = glbio.read_glb(glb_p.read_bytes())
    pts, tris = [], []
    voff = 0
    for m in j["meshes"]:
        for pr in m["primitives"]:
            if "POSITION" not in pr["attributes"] or "indices" not in pr:
                continue
            mat_nm = j["materials"][pr["material"]].get("name", "") if "material" in pr else ""
            if "crest" in mat_nm.lower() or "eye" in mat_nm.lower():
                continue
            P_bl = arms2.from_gl(glbio.accessor(j, buf, pr["attributes"]["POSITION"]))
            T_arr = glbio.accessor(j, buf, pr["indices"]).reshape(-1, 3)
            tri_ctr = (P_bl[T_arr[:, 0]] + P_bl[T_arr[:, 1]] + P_bl[T_arr[:, 2]]) / 3.0
            keep = ~((np.abs(tri_ctr[:, 0]) < 0.009) & (tri_ctr[:, 1] > 0.045))
            if keep.any():
                pts.append(P_bl)
                tris.append(T_arr[keep] + voff)
                voff += len(P_bl)
    bvh = FastBVH(np.vstack(pts), np.vstack(tris))
    _BEAST_BVH_CACHE[body_id] = bvh
    return bvh


def _saurian_cranial_band(
    name: str,
    paint: Dict[str, Any],
    f_bot: float = 0.65,
    f_top: float = 0.82,
    ease: float = 0.020,
    flare: float = 0.010,
    rows: int = 7,
    n: int = 40,
    brow_arch: float = 0.04,
    closed_dome: bool = False,
) -> Part:
    """Upper-cranium reptile crown/casque seated cleanly outside BOTH `base.glb` and `mod_head_lizard.glb` (`f >= 0.63`)."""
    a, b, up, bk, left = head_frame()
    liz_bvh = _get_lizard_head_bvh(core.BODY_ID)
    angs = np.linspace(0.0, 2.0 * math.pi, n, endpoint=False)
    ds = [bk * math.cos(an) + left * math.sin(an) for an in angs]
    r_cap_off = max(0.032, float(ease) + 0.012)
    Q: List[List[np.ndarray]] = []
    if closed_dome:
        f_apex = max(float(f_top), 1.04)
        n_dome = 5
        fs_ring = np.linspace(0.84, f_bot, rows)
        for i_d in range(n_dome):
            u_d = i_d / float(n_dome)
            if i_d == 0:
                apex_pt = a + (b - a) * f_apex + up * 0.006
                Q.append([apex_pt + d * 0.004 for d in ds])
                continue
            f_d = f_apex + (0.84 - f_apex) * (u_d ** 0.85)
            c_d = a + (b - a) * f_d
            c_ray = a + (b - a) * min(max(f_d, 0.56), 0.88)
            dome_scale = math.sin(0.5 * math.pi * u_d) ** 0.72
            row_d = []
            for d in ds:
                h_hum = first_hit(c_ray, d) or 0.088
                h_liz = liz_bvh.ray_cast(c_ray, d, maxd=0.28)
                r_eq = min(max(float(h_hum), float(h_liz) if h_liz is not None else 0.0) + ease, float(h_hum) + r_cap_off)
                h_cur_l = liz_bvh.ray_cast(c_d, d, maxd=0.28) if f_d <= 0.88 else None
                h_cur_h = first_hit(c_d, d) if f_d <= 0.96 else None
                r_min_c = max(
                    (float(h_cur_h) + ease) if (h_cur_h is not None and h_cur_h < 0.145) else 0.0,
                    (float(h_cur_l) + ease) if (h_cur_l is not None and h_cur_l < 0.165) else 0.0,
                )
                row_d.append(c_d + d * max(r_eq * dome_scale, r_min_c))
            Q.append(row_d)
        fs = fs_ring
    else:
        fs = np.linspace(f_top, f_bot, rows)

    for i, f_base in enumerate(fs):
        v = i / float(max(len(fs) - 1, 1))
        row = []
        for an, d in zip(angs, ds):
            front_w = max(0.0, math.cos(an - math.pi)) ** 1.6
            back_w = max(0.0, math.cos(an)) ** 2.4
            f_ij = f_base + v * (brow_arch * front_w + 0.025 * back_w)
            c_ij = a + (b - a) * f_ij
            c_ray = a + (b - a) * min(max(f_ij, 0.56), 0.88)
            h_hum = first_hit(c_ray, d) or 0.092
            h_liz = liz_bvh.ray_cast(c_ray, d, maxd=0.28)
            r_base = max(float(h_hum), float(h_liz) if h_liz is not None else 0.0)
            r_use = min(r_base + ease, float(h_hum) + r_cap_off) + flare * (1.0 - v)
            row.append(c_ij + d * r_use)
        Q.append(row)

    Q_arr = np.array(Q, dtype=np.float64)
    r_start = 1 if closed_dome else 0
    for _ in range(2):
        Q_arr[r_start:] = 0.50 * Q_arr[r_start:] + 0.25 * (np.roll(Q_arr[r_start:], 1, axis=1) + np.roll(Q_arr[r_start:], -1, axis=1))
    for ri in range(r_start, Q_arr.shape[0]):
        for j, d in enumerate(ds):
            v_rel = Q_arr[ri, j] - a
            f_cur = float(np.dot(v_rel, b - a) / max(float(np.dot(b - a, b - a)), 1e-9))
            if 0.55 <= f_cur <= 0.88:
                c_cur = a + (b - a) * f_cur
                rad_vec = Q_arr[ri, j] - c_cur
                rad_vec = rad_vec - up * float(np.dot(rad_vec, up))
                r_cur = float(np.linalg.norm(rad_vec))
                if r_cur > 1e-6:
                    u_rad = rad_vec / r_cur
                    hl = liz_bvh.ray_cast(c_cur, u_rad, maxd=0.28)
                    if hl is not None and r_cur < float(hl) + ease * 0.88:
                        Q_arr[ri, j] = c_cur + u_rad * (float(hl) + ease * 0.88)
    tot_rows = Q_arr.shape[0]
    return Part(name, Q_arr, True, ["top"] + ["body"] * (tot_rows - 2) + ["bottom"], dict(paint), rigid_joint="Head")


def _anchor_on_part(host_part: Part, target_pt: Any, sink: float = 0.0025) -> Tuple[np.ndarray, np.ndarray]:
    P_flat = host_part.P.reshape(-1, 3)
    target = np.asarray(target_pt, dtype=np.float64)
    idx = int(np.argmin(np.linalg.norm(P_flat - target[None, :], axis=1)))
    pt = P_flat[idx].copy()
    ctr = P_flat.mean(axis=0)
    out = pt - ctr
    nrm = float(np.linalg.norm(out))
    out = (out / nrm) if nrm > 1e-6 else np.array([0.0, -1.0, 0.0])
    return pt - out * sink, out


def _dense_surface_pts(host_parts: Any) -> Optional[np.ndarray]:
    chunks = []
    for hp in _flat([host_parts]):
        if getattr(hp, "P", None) is None or hp.P.ndim != 3:
            continue
        Pg = hp.P
        Pw = np.concatenate([Pg, Pg[:, :1]], axis=1) if getattr(hp, "closed", False) else Pg
        chunks.append(Pg.reshape(-1, 3))
        if Pw.shape[1] >= 2:
            chunks.append((0.5 * (Pw[:, :-1] + Pw[:, 1:])).reshape(-1, 3))
        if Pw.shape[0] >= 2:
            for ur in (0.25, 0.50, 0.75):
                Pr = (1.0 - ur) * Pw[:-1] + ur * Pw[1:]
                chunks.append(Pr[:, :-1].reshape(-1, 3) if getattr(hp, "closed", False) else Pr.reshape(-1, 3))
                if Pr.shape[1] >= 2:
                    chunks.append((0.5 * (Pr[:, :-1] + Pr[:, 1:])).reshape(-1, 3))
    return np.vstack(chunks) if chunks else None


def _get_saurian_chest_surface(body_id: str) -> Tuple[FastBVH, np.ndarray, cKDTree]:
    """Build a strictly head/jaw/throat-free & lateral-arm-free trunk BVH (`z <= core.TOP - 0.008`, `|x| <= x_arm - 0.008`)."""
    if body_id in _SAURIAN_CHEST_CACHE:
        return _SAURIAN_CHEST_CACHE[body_id]
    x_trunk_max = abs(float(J("LeftArm")[0])) - 0.008
    keep_t = (core.BVH_T.tmax[:, 2] <= (core.TOP - 0.008)) & (np.maximum(np.abs(core.BVH_T.tmin[:, 0]), np.abs(core.BVH_T.tmax[:, 0])) <= x_trunk_max + 0.012)
    chest_bvh = FastBVH(core.BVH_T.V, core.BVH_T.T[keep_t])

    base_pts = core.CO[
        (~core.ARM)
        & (core.CO[:, 2] >= core.WAIST - 0.08)
        & (core.CO[:, 2] <= core.TOP - 0.008)
        & (np.abs(core.CO[:, 0]) <= x_trunk_max)
    ]
    res = (chest_bvh, base_pts, cKDTree(base_pts))
    _SAURIAN_CHEST_CACHE[body_id] = res
    return res


def _dorsal_open_collar(name: str, paint: Dict[str, Any], drop: float = 0.098, ease: float = 0.025, rows: int = 9) -> Part:
    """3D ribcage-centered pectoral & clavicle crescent collar (`arc = 0.24*pi .. 1.76*pi`, `role='band'`) staying
    strictly below `core.TOP - 0.015`, hugging both Male & Female shoulders snugly without lateral spikes, dipping
    cleanly below `Mod.head_lizard_jaw` at the sternum, and keeping dorsal `crest_neck` wide open!"""
    chest_bvh, chest_pts, chest_tree = _get_saurian_chest_surface(core.BODY_ID)
    R_s = max(int(rows), 9)
    C_s = 42
    angs = np.linspace(0.24 * math.pi, 1.76 * math.pi, C_s)

    c_origin = spine_at(core.SHOULDER - 0.042)
    z_grid_cap = core.TOP - 0.020
    base_clr = max(float(ease), 0.022)
    x_acromion = abs(float(J("LeftArm")[0])) - 0.014
    drop_scale = min(1.12, max(0.82, float(drop) / 0.100))

    Q = np.zeros((R_s, C_s, 3), dtype=np.float64)
    U_ray = np.zeros((R_s, C_s, 3), dtype=np.float64)
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        clr = base_clr + 0.0020 * math.sin(math.pi * u_r)
        for c_i, an in enumerate(angs):
            w_front = max(0.0, -math.cos(an)) ** 2.0
            w_back = max(0.0, math.cos(an)) ** 2.0
            w_lat = abs(math.sin(an)) ** 1.6
            w_sum = max(w_front + w_back + w_lat, 1e-6)
            wf, wb, wl = w_front / w_sum, w_back / w_sum, w_lat / w_sum

            el_in = 0.42 * wf + 0.80 * wl + 0.58 * wb
            el_span = (0.52 * wf + 0.30 * wl + 0.42 * wb) * drop_scale
            el = el_in - u_r * el_span

            d_3d = np.array([
                math.cos(el) * math.sin(an),
                math.cos(el) * math.cos(an),
                math.sin(el),
            ], dtype=np.float64)
            d_3d /= max(float(np.linalg.norm(d_3d)), 1e-9)
            U_ray[r_i, c_i] = d_3d

            h_hit = first_hit(c_origin, d_3d, maxd=0.30, bvh=chest_bvh)
            r_surf = float(h_hit) if (h_hit is not None and 0.055 < h_hit < 0.25) else 0.105
            p_probe = c_origin + d_3d * r_surf
            d_nn, i_nn = chest_tree.query(p_probe, k=min(28, len(chest_pts)))
            nb = chest_pts[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.065]]
            if len(nb):
                nb_v = nb - c_origin[None, :]
                nb_L = np.linalg.norm(nb_v, axis=1)
                cone = (nb_v @ d_3d) / np.maximum(nb_L, 1e-6) >= math.cos(0.28)
                if cone.any():
                    r_surf = max(r_surf, float((nb_v[cone] @ d_3d).max()))

            pt_cur = c_origin + d_3d * (r_surf + clr)
            if abs(pt_cur[0]) > x_acromion:
                scale_x = x_acromion / abs(pt_cur[0])
                pt_cur[0] *= scale_x
            pt_cur[2] = min(pt_cur[2], z_grid_cap)
            Q[r_i, c_i] = pt_cur

    # Smooth 2 passes across columns & rows, then re-verify 3D radial clearance along `U_ray` (never horizontal XY!)
    for _ in range(2):
        Q[:, 1:-1, :] = 0.50 * Q[:, 1:-1, :] + 0.25 * (Q[:, :-2, :] + Q[:, 2:, :])
        Q[1:-1, :, :] = 0.60 * Q[1:-1, :, :] + 0.20 * (Q[:-2, :, :] + Q[2:, :, :])

    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        clr = base_clr + 0.0020 * math.sin(math.pi * u_r)
        for c_i in range(C_s):
            v_cur = Q[r_i, c_i] - c_origin
            L_cur = float(np.linalg.norm(v_cur))
            if L_cur <= 1e-6:
                continue
            u_d = v_cur / L_cur
            h_hit = first_hit(c_origin, u_d, maxd=0.30, bvh=chest_bvh)
            r_req = (float(h_hit) + clr) if (h_hit is not None and 0.055 < h_hit < 0.25) else L_cur
            d_nn, i_nn = chest_tree.query(Q[r_i, c_i], k=min(24, len(chest_pts)))
            nb = chest_pts[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.055]]
            if len(nb):
                nb_v = nb - c_origin[None, :]
                nb_L = np.linalg.norm(nb_v, axis=1)
                cone = (nb_v @ u_d) / np.maximum(nb_L, 1e-6) >= math.cos(0.26)
                if cone.any():
                    r_req = max(r_req, float((nb_v[cone] @ u_d).max()) + clr)
            if r_req > L_cur:
                Q[r_i, c_i] = c_origin + u_d * r_req
            if abs(float(Q[r_i, c_i, 0])) > x_acromion:
                Q[r_i, c_i, 0] = math.copysign(x_acromion, float(Q[r_i, c_i, 0]))
            Q[r_i, c_i, 2] = min(float(Q[r_i, c_i, 2]), z_grid_cap)

    pt = pf.solidify_plate_grid(
        name, Q, dict(paint), ref_origin=c_origin, thick=0.0038, rim_lip=0.0014, role="band", no_conform=True
    )
    pt.P[..., 2] = np.minimum(pt.P[..., 2], core.TOP - 0.015)
    pt.paint = dict(paint)
    return pt


def _cervical_slotted_cuirass(
    gid: str,
    plate_paint: Dict[str, Any],
    trim_paint: Dict[str, Any],
    style: str = "lamellar",
    ease: float = 0.029,
    keel: float = 0.016,
) -> List[Part]:
    """Sculpted 3D cast-bronze / urushi cuirass dipping at dorsal cervical spine (`crest_neck`) and anterior throat (`jaw`)!"""
    cuir = garmor.cuirass_plate(
        gid, dict(plate_paint), trim_paint=dict(trim_paint), style=style,
        z_top=core.TOP - 0.036, z_bot=core.WAIST - 0.056,
        ease=ease, keel=keel, faulds=0, open_torso=True,
    )
    _restore_paint(cuir, plate_paint)
    P_c = cuir[0].P
    C_cnt = P_c.shape[1]
    angs = np.linspace(0.0, 2.0 * math.pi, C_cnt, endpoint=False)
    back_cerv = np.maximum(0.0, np.cos(angs)) ** 3.2
    front_throat = np.maximum(0.0, -np.cos(angs)) ** 2.6
    z_cuir_cap = core.TOP - 0.018
    for r_sh in range(min(6, P_c.shape[0])):
        fade = 1.0 - (r_sh / 6.0)
        # Carve smooth dorsal cervical V-scoop (`crest_neck`) and anterior sternal U-scoop (`Mod.head_lizard_jaw`)
        P_c[r_sh, :, 2] -= (0.026 * back_cerv + 0.016 * front_throat) * fade
        P_c[r_sh, :, 2] = np.minimum(P_c[r_sh, :, 2], z_cuir_cap - 0.0025 * r_sh)
    P_c[..., 2] = np.minimum(P_c[..., 2], z_cuir_cap)
    return cuir


def _saurian_pauldrons(
    gid: str,
    sides: Sequence[str],
    plate_paint: Dict[str, Any],
    trim_paint: Dict[str, Any],
    lames: int = 3,
    haute_piece: bool = False,
    ease: float = 0.025,
) -> List[Part]:
    """Articulated saurian bronze/urushi pauldrons with outward-canting low stop-ribs staying strictly below `core.TOP - 0.018`."""
    out: List[Part] = []
    z_pld_cap = core.TOP - 0.018
    for s in sides:
        pts = garmor.articulated_pauldron(gid, s, dict(plate_paint), trim_paint=dict(trim_paint), lames=lames, haute_piece=haute_piece, ease=ease)
        _restore_paint(pts, plate_paint)
        for p in pts:
            if "hautepiece" in (p.name or "").lower():
                # Flare low shoulder guard slightly outward over deltoid cop instead of inward toward reptile jaw
                s_out = 1.0 if s == L else -1.0
                base_row = p.P[0].copy()
                for ri, frac in enumerate((0.0, 0.35, 0.72, 1.0)):
                    p.P[ri, :, 0] = base_row[:, 0] + s_out * 0.005 * frac
                    p.P[ri, :, 2] = np.minimum(base_row[:, 2] + 0.014 * frac, z_pld_cap)
            else:
                p.P[..., 2] = np.minimum(p.P[..., 2], z_pld_cap)
        out.extend(pts)
    return out


def _proud_liz_belt(name: str, z_bot: float, z_top: float, paint: Dict[str, Any], host_parts: Any, clearance: float = 0.0085, sacral_arch: float = 0.018) -> Part:
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    b_pt = torso_tube(name, z0, z1, 0.032, dict(paint), n=52, rows=7, hull_from=z0, role="band")
    surf = _dense_surface_pts(host_parts)
    R_b, C_b = b_pt.P.shape[:2]
    angs_b = np.linspace(0.0, 2.0 * math.pi, C_b, endpoint=False)
    for r_i in range(R_b):
        v_r = r_i / float(max(R_b - 1, 1))
        pz_base = z0 + (z1 - z0) * v_r
        bolster = 0.0024 * math.sin(math.pi * v_r)
        for c_i, an in enumerate(angs_b):
            back_arch = sacral_arch * (v_r ** 1.3) * (max(0.0, math.cos(an)) ** 3.2)
            pz = pz_base + back_arch
            b_pt.P[r_i, c_i, 2] = pz
            c_sp = spine_at(min(pz, core.TOP))
            c2 = c_sp[:2]
            dx = float(b_pt.P[r_i, c_i, 0] - c2[0])
            dy = float(b_pt.P[r_i, c_i, 1] - c2[1])
            rc = math.hypot(dx, dy)
            if rc <= 1e-6:
                continue
            u_dir = np.array([dx / rc, dy / rc])
            h_sk = first_hit(c_sp, np.array([u_dir[0], u_dir[1], 0.0]), bvh=core.BVH_T) or 0.125
            r_req = float(h_sk) + 0.019 + bolster
            if surf is not None and len(surf) >= 16:
                z_m = np.abs(surf[:, 2] - pz) <= 0.024
                if z_m.any():
                    tv = surf[z_m]
                    tv_d = tv[:, :2] - c2[None, :]
                    tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                    sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                    if sec.any():
                        r_req = max(r_req, float(tv_r[sec].max()) + clearance + bolster)
            b_pt.P[r_i, c_i, 0] = c2[0] + u_dir[0] * r_req
            b_pt.P[r_i, c_i, 1] = c2[1] + u_dir[1] * r_req
    b_pt.no_conform = True
    b_pt.role = "band"
    return b_pt


def _proud_liz_band(name: str, paint: Dict[str, Any], host_parts: Any = None, high: float = math.pi * 0.45, width: float = 0.054, clearance: float = 0.010, skin_clearance: float = 0.022) -> Part:
    """Diagonal chest bandolier / harness strap seated smoothly over `_dorsal_open_collar` (`z_max <= core.TOP - 0.016`)!"""
    chest_bvh, body_pts, body_tree = _get_saurian_chest_surface(core.BODY_ID)
    x_arm = abs(float(J("LeftArm")[0]))
    w_scale = min(1.05, max(0.76, x_arm / 0.190))
    x_waist_lim = 0.146 * w_scale
    x_clav_lim = 0.104 * w_scale
    z_band_high = min(core.SHOULDER + 0.016, core.TOP - 0.072)
    z_band_cap = core.TOP - 0.018
    s = band(name, core.WAIST - 0.014, z_band_high, width * w_scale, 0.024, dict(paint), high=high, rows=9, n=72)
    host_surf = _dense_surface_pts(host_parts) if host_parts else None
    host_tree = cKDTree(host_surf) if (host_surf is not None and len(host_surf)) else None
    R_s, C_s = s.P.shape[:2]
    for r_i in range(R_s):
        bolster = 0.0024 * math.sin(math.pi * r_i / max(R_s - 1, 1))
        for c_i in range(C_s):
            px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), min(float(s.P[r_i, c_i, 2]), z_band_cap)
            u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
            x_lim = (1.0 - u_sh) * x_waist_lim + u_sh * x_clav_lim
            if abs(px) > x_lim:
                px = math.copysign(x_lim, px)
            c_sp = spine_at(pz)
            c2 = c_sp[:2]
            dy_rel = py - float(c2[1])
            if pz >= core.SHOULDER - 0.040 and abs(px) >= 0.072 * w_scale and abs(dy_rel) <= 0.058:
                hd_sh = first_hit(np.array([px, py, core.TOP - 0.008]), np.array([0.0, 0.0, -1.0]), maxd=0.24, bvh=chest_bvh)
                if hd_sh is not None:
                    pz = min(max(pz, (core.TOP - 0.008 - float(hd_sh)) + skin_clearance + bolster), z_band_cap)
            s.P[r_i, c_i] = [px, py, pz]
            c_ref = spine_at(min(pz, core.SHOULDER - 0.038))
            v_out = s.P[r_i, c_i] - c_ref
            L_out = float(np.linalg.norm(v_out))
            if L_out > 1e-6:
                u_out = v_out / L_out
                h_ray = first_hit(c_ref, u_out, maxd=0.28, bvh=chest_bvh)
                proj_skin = float(h_ray) if (h_ray is not None and h_ray < 0.25) else 0.0
                d_b, i_b = body_tree.query(s.P[r_i, c_i], k=min(28, len(body_pts)))
                nb_b = body_pts[np.atleast_1d(i_b)[np.atleast_1d(d_b) <= 0.065]]
                if len(nb_b):
                    nb_v = nb_b - c_ref[None, :]
                    nb_L = np.linalg.norm(nb_v, axis=1)
                    ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.32)
                    if ok.any():
                        proj_skin = max(proj_skin, float((nb_v[ok] @ u_out).max()))
                req = (proj_skin + skin_clearance + bolster) if proj_skin > 0.02 else L_out
                if host_tree is not None:
                    d_h, i_h = host_tree.query(s.P[r_i, c_i], k=min(28, len(host_surf)))
                    nb_h = host_surf[np.atleast_1d(i_h)[np.atleast_1d(d_h) <= 0.055]]
                    if len(nb_h):
                        nh_v = nb_h - c_ref[None, :]
                        nh_L = np.linalg.norm(nh_v, axis=1)
                        ok_h = ((nh_v @ u_out) / np.maximum(nh_L, 1e-6)) >= math.cos(0.30)
                        if ok_h.any():
                            req = max(req, float((nh_v[ok_h] @ u_out).max()) + clearance + bolster)
                if req > 0.02:
                    p_new = c_ref + u_out * req
                    p_new[2] = min(float(p_new[2]), z_band_cap)
                    s.P[r_i, c_i] = p_new

    # Periodic column smoothing along closed diagonal loop + final 3D cone skin/host clearance check
    for _ in range(2):
        s.P = 0.56 * s.P + 0.22 * (np.roll(s.P, 1, axis=1) + np.roll(s.P, -1, axis=1))
    for r_i in range(R_s):
        bolster = 0.0024 * math.sin(math.pi * r_i / max(R_s - 1, 1))
        for c_i in range(C_s):
            pz = min(float(s.P[r_i, c_i, 2]), z_band_cap)
            s.P[r_i, c_i, 2] = pz
            c_ref = spine_at(min(pz, core.SHOULDER - 0.038))
            v_out = s.P[r_i, c_i] - c_ref
            L_out = float(np.linalg.norm(v_out))
            if L_out > 1e-6:
                u_out = v_out / L_out
                req = L_out
                h_ray = first_hit(c_ref, u_out, maxd=0.28, bvh=chest_bvh)
                if h_ray is not None and h_ray < 0.25:
                    req = max(req, float(h_ray) + skin_clearance + bolster)
                if host_tree is not None:
                    d_h, i_h = host_tree.query(s.P[r_i, c_i], k=min(20, len(host_surf)))
                    nb_h = host_surf[np.atleast_1d(i_h)[np.atleast_1d(d_h) <= 0.048]]
                    if len(nb_h):
                        nh_v = nb_h - c_ref[None, :]
                        nh_L = np.linalg.norm(nh_v, axis=1)
                        ok_h = ((nh_v @ u_out) / np.maximum(nh_L, 1e-6)) >= math.cos(0.28)
                        if ok_h.any():
                            req = max(req, float((nh_v[ok_h] @ u_out).max()) + clearance + bolster)
                if req > L_out:
                    p_new = c_ref + u_out * req
                    p_new[2] = min(float(p_new[2]), z_band_cap)
                    s.P[r_i, c_i] = p_new
    s.role = "band"
    s.no_conform = True
    return s


def _tail_safe_kilt(
    gid: str,
    belt_paint: Dict[str, Any],
    kilt_paint: Dict[str, Any],
    z_bot: float,
    flare: float = 0.075,
    jagged: float = 0.0,
    front_plaque_paint: Optional[Dict[str, Any]] = None,
    extra_hosts: Optional[Sequence[Part]] = None,
    pat_kilt: Optional[str] = None,
) -> List[Part]:
    """Open-seat `arc=(0.28*pi, 1.72*pi)` Shang bronze/chitin/reed pteruges apron clearing sacral `mod_tail` (`legged=False`)."""
    z0 = core.WAIST + 0.016
    kilt = torso_tube(
        f"{gid}_split_kilt", z0, z_bot, 0.022, dict(kilt_paint),
        n=44, rows=18, arc=(0.28 * math.pi, 1.72 * math.pi),
        hang_from=core.WAIST - 0.02, flare=flare, jagged=jagged,
        group_below=core.CROTCH + 0.02, hull_from=z0, stiff=0.18,
    )
    if pat_kilt:
        _tag_pbr(kilt, pattern=pat_kilt, pat_albedo_mix=0.68)
    hosts = [kilt] + (list(extra_hosts) if extra_hosts else [])
    belt = _proud_liz_belt(
        f"{gid}_girdle", core.WAIST - 0.024, core.WAIST + 0.036, dict(belt_paint),
        hosts, clearance=0.0082, sacral_arch=0.022,
    )
    parts: List[Part] = [belt, kilt]
    if front_plaque_paint is not None:
        anch, out_v = _anchor_on_part(belt, chest_front(core.WAIST + 0.008, 0.032), sink=0.002)
        parts.append(blob(f"{gid}_buckle_boss", anch, (0.068, 0.024, 0.062), dict(front_plaque_paint), n=14, rows=6, out=out_v, role="trinket"))
    return parts


def _claw_cuffs(gid: str, paint: Dict[str, Any], boss_paint: Optional[Dict[str, Any]] = None, f0: float = 0.44, f1: float = 0.91, ease: float = 0.016, pattern: Optional[str] = None) -> List[Part]:
    """Forearm bracers stopping at `f1 <= 0.92` so saurian hand claws stay completely exposed."""
    out: List[Part] = []
    for side in (L, R):
        sl = sleeve(f"{gid}_{side[0]}", side, dict(paint), f0=f0, f1=f1, ease=ease, flare=0.003, rows=9, n=24)
        sl.role = "cuff"
        sl.side = side[0]
        if pattern:
            _tag_pbr(sl, pattern=pattern, pat_albedo_mix=0.65)
        out.append(sl)
        if boss_paint is not None:
            mid_r = sl.P[sl.P.shape[0] // 2]
            idx_top = int(np.argmax(mid_r[:, 2]))
            anch = mid_r[idx_top].copy()
            c_row = mid_r.mean(axis=0)
            out_v = anch - c_row
            out_v /= max(float(np.linalg.norm(out_v)), 1e-6)
            out.append(blob(
                f"{gid}_boss_{side[0]}", anch - out_v * 0.002, (0.032, 0.018, 0.042),
                dict(boss_paint), n=12, rows=5, out=out_v, rigid_joint=side + "ForeArm",
            ))
    return out


def _dorsal_pad(
    gid: str,
    pad_paint: Dict[str, Any],
    size: Tuple[float, float, float] = (0.18, 0.042, 0.21),
    z_center: Optional[float] = None,
    host_torso: Any = None,
) -> Tuple[List[Part], np.ndarray]:
    """Two-surface `_dorsal_pad` (`+12.0 mm` inner face, `>= +54.0 mm` outer face on `Spine2`) + flush `5x7` lashing mat."""
    zc = (0.5 * (core.CHEST + core.SHOULDER) - 0.018) if z_center is None else float(z_center)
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

    pad = Part(f"{gid}_dorsal_pad", Q, True, ["body"] * rows_p, dict(pad_paint), rigid_joint="Spine2", role="drape")
    pad.no_conform = True

    rows_m, cols_m = 5, 7
    Q_m = np.zeros((rows_m, cols_m, 3), dtype=np.float64)
    for rm in range(rows_m):
        uz = (rm / float(rows_m - 1) - 0.5) * 2.0
        for cm in range(cols_m):
            ux = (cm / float(cols_m - 1) - 0.5) * 2.0
            Q_m[rm, cm] = [ux * hw * 0.84, y_mount + 0.001 - 0.0022 * (ux * ux + uz * uz), zc - uz * hh * 0.84]
    lashmat = Part(f"{gid}_lashmat", Q_m, False, ["body"] * rows_m, dict(pad_paint), rigid_joint="Spine2", role="drape")
    lashmat.no_conform = True

    return [pad, lashmat], np.array([0.0, y_mount, zc], dtype=np.float64)


def _mount_blob_on_pad(
    name: str, p_mount: np.ndarray, dz: float, dx: float, size: Tuple[float, float, float], paint: Dict[str, Any], sink: float = 0.0030
) -> Tuple[Part, np.ndarray]:
    c = np.array([
        float(p_mount[0]) + float(dx),
        float(p_mount[1]) + 0.125 * float(size[1]) - float(sink),
        float(p_mount[2]) + float(dz),
    ], dtype=np.float64)
    pt = blob(name, c, size, dict(paint), n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt, c


def _lock_dorsal(parts: Sequence[Any]) -> List[Part]:
    flat = _flat(parts)
    for pt in flat:
        pt.no_conform = True
        pt.role = "drape"
        pt.rigid_joint = "Spine2"
    return flat


def _scrub_torso_cranial_weights(glb_path: Path, gid: str) -> None:
    """Explicitly scrub 100% of `Head*` bone weights (`<= 0.000`) and cap `Neck*` weights (`<= 0.095 <= 0.12`),
    redistributing freed weight smoothly onto `Spine2` + `LeftShoulder` / `RightShoulder` so `mod_head_lizard`
    snout/jaw scaling and beast posture can NEVER pull torso/shoulder geometry toward the lizard face or eyes!"""
    raw_glb = glb_path.read_bytes()
    j, buf = glbio.read_glb(raw_glb)
    bin_mut = bytearray(buf)

    skin = j["skins"][0]
    joint_names = [j["nodes"][ni].get("name", "").split(":")[-1] for ni in skin["joints"]]
    n_joints = len(joint_names)
    head_ids = [idx for idx, nm in enumerate(joint_names) if nm == "Head" or nm.startswith("Head")]
    neck_ids = [idx for idx, nm in enumerate(joint_names) if nm == "Neck" or nm.startswith("Neck")]
    sp2_id = joint_names.index("Spine2")
    lsh_id = joint_names.index("LeftShoulder")
    rsh_id = joint_names.index("RightShoulder")

    z_lim = float(core.TOP - 0.010)
    for m_obj in j["meshes"]:
        for pr in m_obj["primitives"]:
            at = pr["attributes"]
            P_gl = glbio.accessor(j, buf, at["POSITION"]).astype(np.float64)
            y_max_gl = float(P_gl[:, 1].max())
            assert y_max_gl <= z_lim + 1e-4, (
                f"{gid} ({core.BODY_ID}) torso/shoulder y_max={y_max_gl:.4f} exceeds core.TOP-0.010 ({z_lim:.4f})!"
            )

            j_acc = j["accessors"][at["JOINTS_0"]]
            w_acc = j["accessors"][at["WEIGHTS_0"]]
            J0 = glbio.accessor(j, buf, at["JOINTS_0"]).astype(np.int32)
            W0_raw = glbio.accessor(j, buf, at["WEIGHTS_0"]).astype(np.float64)
            W0 = (W0_raw / 255.0) if (w_acc.get("componentType") == 5121 and w_acc.get("normalized")) else W0_raw

            n_v = len(P_gl)
            W_dense = np.zeros((n_v, n_joints), dtype=np.float64)
            rows_idx = np.arange(n_v)[:, None]
            np.add.at(W_dense, (rows_idx, J0), W0)

            freed = np.zeros(n_v, dtype=np.float64)
            if head_ids:
                freed += W_dense[:, head_ids].sum(axis=1)
                W_dense[:, head_ids] = 0.0
            for nk_i in neck_ids:
                w_nk = W_dense[:, nk_i]
                # Smooth C^inf attenuation <= w_nk everywhere and strictly < 0.095 (<= 24/255 = 0.0941 <= 0.12)
                w_nk_new = 0.095 * np.tanh(w_nk / 0.25)
                freed += np.maximum(0.0, w_nk - w_nk_new)
                W_dense[:, nk_i] = w_nk_new

            has_freed = freed > 1e-9
            if has_freed.any():
                u_lat = np.clip((np.abs(P_gl[:, 0]) - 0.055) / 0.080, 0.0, 1.0)
                f_sh = 0.38 * (u_lat * u_lat * (3.0 - 2.0 * u_lat))
                W_dense[:, sp2_id] += freed * (1.0 - f_sh)
                left_m = P_gl[:, 0] >= 0.0
                W_dense[left_m, lsh_id] += freed[left_m] * f_sh[left_m]
                W_dense[~left_m, rsh_id] += freed[~left_m] * f_sh[~left_m]

            top_j = np.argsort(-W_dense, axis=1)[:, :4]
            top_w = np.take_along_axis(W_dense, top_j, axis=1)
            w_sum = np.maximum(top_w.sum(axis=1, keepdims=True), 1e-9)
            top_w = np.clip(top_w / w_sum, 0.0, 1.0)

            W_u8 = np.clip(np.rint(top_w * 255.0), 0, 255).astype(np.int32)
            # Hard-cap any quantized Neck slot at <= 25/255 (0.0980 <= 0.12) and Head slot at 0
            if head_ids:
                hm = np.isin(top_j, head_ids)
                if hm.any():
                    W_u8[hm] = 0
            if neck_ids:
                nm_mask = np.isin(top_j, neck_ids) & (W_u8 > 25)
                if nm_mask.any():
                    W_u8[nm_mask] = 25
            diff_w = 255 - W_u8.sum(axis=1)
            # Add residual rounding delta to highest non-Neck/non-Head slot (or slot 0 if needed)
            non_cerv = ~(np.isin(top_j, head_ids + neck_ids))
            score_slot = np.where(non_cerv, W_u8 + 1000, -1)
            best_col = np.argmax(score_slot, axis=1)
            no_non_cerv = score_slot[np.arange(n_v), best_col] < 0
            if no_non_cerv.any():
                top_j[no_non_cerv, 0] = sp2_id
                best_col[no_non_cerv] = 0
            W_u8[np.arange(n_v), best_col] = np.clip(W_u8[np.arange(n_v), best_col] + diff_w, 0, 255)
            top_j[W_u8 == 0] = sp2_id

            # Verify zero Head weight and Neck <= 0.12 post-quantization
            if head_ids:
                assert int((np.where(np.isin(top_j, head_ids), W_u8, 0).sum(axis=1) > 0).sum()) == 0
            if neck_ids:
                assert int((np.where(np.isin(top_j, neck_ids), W_u8, 0).sum(axis=1) > 30).sum()) == 0

            j_bv = j["bufferViews"][j_acc["bufferView"]]
            j_off = int(j_bv.get("byteOffset", 0) + j_acc.get("byteOffset", 0))
            j_dtype = np.uint16 if j_acc["componentType"] == 5123 else np.uint8
            j_bytes = np.ascontiguousarray(top_j.astype(j_dtype)).tobytes()
            bin_mut[j_off:j_off + len(j_bytes)] = j_bytes

            w_bv = j["bufferViews"][w_acc["bufferView"]]
            w_off = int(w_bv.get("byteOffset", 0) + w_acc.get("byteOffset", 0))
            if w_acc["componentType"] == 5121:
                w_bytes = np.ascontiguousarray(W_u8.astype(np.uint8)).tobytes()
            else:
                w_bytes = np.ascontiguousarray((W_u8.astype(np.float32) / 255.0)).tobytes()
            bin_mut[w_off:w_off + len(w_bytes)] = w_bytes

    js_bytes = json.dumps(j, separators=(",", ":")).encode("utf-8")
    js_bytes += b" " * ((-len(js_bytes)) % 4)
    bin_bytes = bytes(bin_mut) + b"\0" * ((-len(bin_mut)) % 4)
    out_glb = (
        struct.pack("<III", 0x46546C67, 2, 28 + len(js_bytes) + len(bin_bytes))
        + struct.pack("<II", len(js_bytes), 0x4E4F534A) + js_bytes
        + struct.pack("<II", len(bin_bytes), 0x004E4942) + bin_bytes
    )
    glb_path.write_bytes(out_glb)


def _lzn_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
) -> Dict[str, Any]:
    """Compile a Lizardmen garment with strict pre- & post-compile enforcement of ALL saurian taboos and clearance flags!"""
    flat_pts = _flat(parts)
    for pt in flat_pts:
        pnt = getattr(pt, "paint", None) or {}
        fab = str(pnt.get("fabric") or "")
        assert fab in ALLOWED_SAURIAN_FABRICS, (
            f"TABOO VIOLATION on {gid}.{getattr(pt, 'name', '?')}: fabric={fab!r} not in ALLOWED_SAURIAN_FABRICS!"
        )
        for bad in FORBIDDEN_TABOO_TOKENS:
            assert bad not in fab.lower(), f"TABOO TOKEN {bad!r} in {gid} fabric {fab!r}!"
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d["disable_auto_band_metal"] = True
        pt.pbr = pbr_d

    is_head = (slot == "head")
    is_torso = (slot == "torso")
    is_shoulders = (slot == "shoulders")
    is_legs = (slot == "legs")

    ent = compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture="lizardmen",
        covers_hair=True if is_head else False,
        covers_face=False,
        legged=False,
        open_torso=True if is_torso else False,
    )

    if is_torso or is_shoulders:
        _scrub_torso_cranial_weights(GODOT_CHAR_DIR / ent["glb"], gid)

    if is_head:
        ent["fits_beast"] = True
        ent["covers_hair"] = True
        ent["covers_face"] = False
        assert "Human.lips" not in (ent.get("hide_parts") or []), f"{gid} must NOT hide Human.lips!"
    if is_torso:
        ent["open_torso"] = True
        ent["fits_beast"] = True
        ent.pop("hide", None)
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
    if is_shoulders:
        ent["fits_beast"] = True
    if is_legs:
        ent["legged"] = False
        ent["fits_beast"] = True
        assert int(ent.get("hides", 0)) < 900, f"{gid} legs hides={ent.get('hides')} >= 900!"
    if slot == "feet":
        assert int(ent.get("hides", 0)) <= 40, f"{gid} feet hides={ent.get('hides')} > 40!"

    return ent


# ===========================================================================================================
# 3. ALL 10 SYMMETRIC M+F LIZARDMEN TIERS (`60` MALE + `60` FEMALE = `120` GARMENTS)
# ===========================================================================================================
LIZARDMEN_TIERS = [
    ["skink_forager",             0.15],
    ["iguana_fisher",             0.13],
    ["calamine_crucible_founder", 0.10],
    ["gila_venom_spitter",        0.11],
    ["atlatl_dart_skirmisher",    0.11],
    ["basilisk_stalker",          0.10],
    ["ge_halberd_phalanx",        0.10],
    ["komodo_juggernaut",         0.08],
    ["tuatara_crest_priest",      0.06],
    ["jade_jian_reborn_champion", 0.06],
]

LIZARDMEN_TIER_LABELS = {
    "skink_forager":             "Tender Caste · Marsh-Reed & Bronze-Tally Forager",
    "iguana_fisher":             "Maker Caste · Lagoon Fisher & Chitin-Bronze Artisan",
    "calamine_crucible_founder": "Maker Caste · Calamine Crucible Bronze-Founder",
    "gila_venom_spitter":        "Drover Caste · Gila-Lacquer Sledge-Drover & Crossbowman",
    "atlatl_dart_skirmisher":    "Rift-Fen Caste · Nephrite-Atlatl & Obsidian-Dart Skirmisher",
    "basilisk_stalker":          "Basilisk Vanguard · Sail-Crest Spear Skirmisher",
    "ge_halberd_phalanx":        "Line-Warrior Caste · Shang Ge Dagger-Axe Phalanx",
    "komodo_juggernaut":         "Bulwark Caste · Taotie Cast-Bronze Shock Juggernaut",
    "tuatara_crest_priest":      "Interpreter Caste · 7-Turn Leiwen Spiral Crest-Priest",
    "jade_jian_reborn_champion": "Reborn Coil-Memory · Bronze Jian & Spiral-Eye Champion",
}


def build_lizardmen_for_sex(sex: str) -> List[Dict[str, Any]]:
    """Build all 60 `lzn_{m|f}_*` pieces across all 10 Saurian tiers for the currently loaded `BODY_ID`."""
    entries: List[Dict[str, Any]] = []
    a_h, b_h, up_h, bk_h, lf_h = head_frame()

    # Zero-iron, zero-cloth archaic Shang/Zhou bronze, urushi, chitin, bone, nephrite, obsidian & marsh-reed paints
    p_verdigris = P("lzn_verdigris", 0.04, [
        B("top", 0.0, 0.08, "solid", "lzn_gilt_bronze"),
        B("bottom", 0.0, 0.08, "lzn_leiwen", "lzn_gilt_bronze", "lzn_cast_bronze", 0.18),
    ], [PN(0.0, 1.0, "lzn_leiwen", "lzn_gilt_bronze", "lzn_verdigris", 0.20)], fabric="metal.bronze.verdigris")

    p_cast_brz = P("lzn_cast_bronze", 0.04, [
        B("top", 0.0, 0.08, "solid", "lzn_gilt_bronze"),
        B("bottom", 0.0, 0.08, "solid", "lzn_verdigris"),
    ], [PN(0.0, 1.0, "lzn_leiwen_b", "lzn_verdigris", "lzn_cast_bronze", 0.20)], fabric="metal.bronze")

    p_gilt_brz = P("lzn_gilt_bronze", 0.03, [], [
        PN(0.0, 1.0, "lzn_spiral_eye", "lzn_verdigris", "lzn_gilt_bronze", 0.18),
    ], fabric="metal.bronze")

    p_shang_lam = P("lzn_verdigris", 0.03, [
        B("top", 0.0, 0.08, "solid", "lzn_gilt_bronze"),
        B("bottom", 0.0, 0.08, "solid", "lzn_oxblood"),
    ], [PN(0.0, 1.0, "lzn_shang_lam", "lzn_gilt_bronze", "lzn_verdigris", 0.16)], fabric="armor.lamellar.bronze")

    p_oxblood = P("lzn_oxblood", 0.03, [
        B("top", 0.0, 0.08, "solid", "lzn_verdigris"),
        B("bottom", 0.0, 0.08, "solid", "lzn_gilt_bronze"),
    ], [PN(0.0, 1.0, "lzn_glyph_band", "lzn_gilt_bronze", "lzn_oxblood", 0.20)], fabric="armor.lamellar.urushi")

    p_ebon_urushi = P("lzn_ebon_lac", 0.03, [
        B("top", 0.0, 0.08, "solid", "lzn_gilt_bronze"),
        B("bottom", 0.0, 0.08, "solid", "lzn_oxblood"),
    ], [PN(0.0, 1.0, "lzn_spiral_eye", "lzn_oxblood", "lzn_ebon_lac", 0.20)], fabric="armor.lamellar.urushi")

    p_gila_lac = P("lzn_gila_amber", 0.04, [
        B("top", 0.0, 0.08, "solid", "lzn_ebon_lac"),
        B("bottom", 0.0, 0.08, "solid", "lzn_oxblood"),
    ], [PN(0.0, 1.0, "lzn_glyph_band_b", "lzn_ebon_lac", "lzn_gila_amber", 0.20)], fabric="armor.lamellar.urushi")

    p_moss_chit = P("lzn_chitin_moss", 0.04, [
        B("top", 0.0, 0.08, "solid", "lzn_verdigris"),
    ], [PN(0.0, 1.0, "lzn_shang_lam", "lzn_chitin_olive", "lzn_chitin_moss", 0.22)], fabric="leather.chitin.carapace")

    p_lam_chit = P("lzn_chitin_olive", 0.04, [], [
        PN(0.0, 1.0, "lzn_glyph_band", "lzn_verdigris", "lzn_chitin_olive", 0.20),
    ], fabric="armor.lamellar.chitin")

    p_reed = P("lzn_marsh_reed", 0.06, [
        B("top", 0.0, 0.08, "solid", "lzn_rawhide"),
        B("bottom", 0.0, 0.08, "solid", "lzn_oxblood"),
    ], [PN(0.0, 1.0, "lzn_glyph_band_b", "lzn_sedge_dark", "lzn_marsh_reed", 0.22)], fabric="straw.reed.plaited")

    p_bone = P("lzn_bone_ivory", 0.04, [
        B("top", 0.0, 0.06, "solid", "lzn_oxblood"),
    ], [PN(0.0, 1.0, "lzn_leiwen", "lzn_rawhide", "lzn_bone_ivory", 0.22)], fabric="armor.osteoderm.scute")

    p_rawhide = leathery(P("lzn_rawhide", 0.05, [], [
        PN(0.0, 1.0, "lzn_glyph_band", "lzn_cast_bronze", "lzn_rawhide", 0.22),
    ], fabric="leather.reptile.scute"))

    p_nephrite = P("lzn_nephrite", 0.02, [], [
        PN(0.0, 1.0, "lzn_spiral_eye", "lzn_gilt_bronze", "lzn_nephrite", 0.18),
    ], fabric="shell.nacre")

    p_obsidian = P("lzn_obsidian", 0.02, fabric="stone.obsidian.pancake_flaked")

    # =======================================================================================================
    # TIER 1: `skink_forager` (0.15) — Tender Caste: Marsh-Reed & Bronze-Tally Forager
    # =======================================================================================================
    t1_band = _saurian_cranial_band(f"lzn_{sex}_skink_band", p_reed, f_bot=0.66, f_top=0.79, ease=0.019)
    _tag_pbr(t1_band, pattern="lizardmen/glyph-band-b", pat_albedo_mix=0.58)
    t1_cr = crest(f"lzn_{sex}_skink_quills", 0.075, p_bone, rows=5, cols=15, sweep=0.055, a0=-0.55, a1=1.45, thick=0.009, host_part=t1_band)
    anch1, out1 = _anchor_on_part(t1_band, t1_band.P[2, t1_band.P.shape[1] // 2], sink=0.002)
    t1_jade = blob(f"lzn_{sex}_skink_jade", anch1, (0.034, 0.018, 0.030), p_nephrite, n=12, rows=5, out=out1, rigid_joint="Head")
    entries.append(_lzn_compile(f"lzn_{sex}_skink_reed_crest", "Tender Bundled-Reed & Bone Cranial Crest", "head", [t1_band, t1_cr, t1_jade]))

    t1_col = _dorsal_open_collar(f"lzn_{sex}_skink_col", p_reed, drop=0.095, ease=0.025)
    _tag_pbr(t1_col, pattern="lizardmen/glyph-band-b", pat_albedo_mix=0.55)
    t1_sash = _proud_liz_band(f"lzn_{sex}_skink_sash", p_rawhide, host_parts=[t1_col], width=0.050)
    t1_wbelt = _proud_liz_belt(f"lzn_{sex}_skink_wbelt", core.WAIST - 0.020, core.WAIST + 0.024, p_rawhide, [t1_sash])
    anch_t1, out_t1 = _anchor_on_part(t1_sash, chest_front(core.CHEST - 0.01, 0.028), sink=0.002)
    t1_tally = blob(f"lzn_{sex}_skink_tally", anch_t1, (0.068, 0.022, 0.068), p_verdigris, n=16, rows=6, out=out_t1, role="trinket")
    _tag_pbr(t1_tally, pattern="lizardmen/leiwen", pat_albedo_mix=0.68)
    entries.append(_lzn_compile(f"lzn_{sex}_skink_tally_collar", "Tender Reed Throat-Crescent & Spiral Bronze Tally", "torso",
                                [t1_col, t1_sash, t1_wbelt, t1_tally]))

    entries.append(_lzn_compile(f"lzn_{sex}_skink_reed_cuffs", "Tender Plaited Marsh-Reed Forearm Cuffs", "gloves",
                                _claw_cuffs(f"lzn_{sex}_skink_cuff", p_reed, f0=0.58, f1=0.91, pattern="lizardmen/glyph-band-b")))

    entries.append(_lzn_compile(f"lzn_{sex}_skink_reed_apron", "Tender Bundled-Reed & Bone Split Apron", "legs",
                                _tail_safe_kilt(f"lzn_{sex}_skink_apron", p_rawhide, p_reed, core.CROTCH - 0.11, flare=0.065, jagged=0.04,
                                                front_plaque_paint=p_bone, pat_kilt="lizardmen/glyph-band-b")))

    entries.append(_lzn_compile(f"lzn_{sex}_skink_anklets", "Tender Bronze Ankle-Ring Marsh Sandals", "feet",
                                sandal(f"lzn_{sex}_skink_anklets", p_reed, p_verdigris, guard=False, laces=2)))

    t1_pad, t1_pm = _dorsal_pad(f"lzn_{sex}_skink_cradle", p_rawhide, size=(0.16, 0.040, 0.19))
    t1_creel, _ = _mount_blob_on_pad(f"lzn_{sex}_skink_basket", t1_pm, 0.0, 0.0, (0.17, 0.095, 0.21), p_reed)
    _tag_pbr(t1_creel, pattern="lizardmen/glyph-band-b", pat_albedo_mix=0.60)
    t1_egg, _ = _mount_blob_on_pad(f"lzn_{sex}_skink_relic", t1_pm, 0.07, 0.0, (0.095, 0.075, 0.085), p_verdigris, sink=0.006)
    entries.append(_lzn_compile(f"lzn_{sex}_skink_egg_cradle", "Tender Marsh-Reed Hatchery Relic Cradle", "back",
                                _lock_dorsal([*t1_pad, t1_creel, t1_egg])))

    # =======================================================================================================
    # TIER 2: `iguana_fisher` (0.13) — Maker Caste: Lagoon Fisher & Chitin-Bronze Artisan
    # =======================================================================================================
    t2_band = _saurian_cranial_band(f"lzn_{sex}_iguana_band", p_verdigris, f_bot=0.65, f_top=0.80, ease=0.020)
    _tag_pbr(t2_band, pattern="lizardmen/leiwen", pat_albedo_mix=0.68)
    t2_cr = crest(f"lzn_{sex}_iguana_fin", 0.105, p_oxblood, rows=6, cols=17, sweep=0.075, a0=-0.65, a1=1.55, thick=0.010, host_part=t2_band)
    entries.append(_lzn_compile(f"lzn_{sex}_iguana_spine_crown", "Maker Verdigris-Bronze & Chitin Iguana Fin-Crown", "head", [t2_band, t2_cr]))

    t2_col = _dorsal_open_collar(f"lzn_{sex}_iguana_col", p_oxblood, drop=0.105, ease=0.025)
    _tag_pbr(t2_col, pattern="lizardmen/glyph-band", pat_albedo_mix=0.68)
    t2_s1 = _proud_liz_band(f"lzn_{sex}_iguana_s1", p_rawhide, host_parts=[t2_col], high=math.pi * 0.45, width=0.052)
    t2_s2 = _proud_liz_band(f"lzn_{sex}_iguana_s2", p_rawhide, host_parts=[t2_col, t2_s1], high=-math.pi * 0.45, width=0.052, clearance=0.0108)
    t2_wb = _proud_liz_belt(f"lzn_{sex}_iguana_wb", core.WAIST - 0.022, core.WAIST + 0.026, p_verdigris, [t2_s1, t2_s2])
    anch_t2, out_t2 = _anchor_on_part(t2_s2, chest_front(core.CHEST, 0.030), sink=0.002)
    t2_whorl = blob(f"lzn_{sex}_iguana_whorl", anch_t2, (0.076, 0.024, 0.076), p_verdigris, n=16, rows=6, out=out_t2, role="trinket")
    _tag_pbr(t2_whorl, pattern="lizardmen/spiral-eye", pat_albedo_mix=0.72)
    entries.append(_lzn_compile(f"lzn_{sex}_iguana_carapace_harness", "Maker Oxblood-Chitin & Bronze Whorl Harness", "torso",
                                [t2_col, t2_s1, t2_s2, t2_wb, t2_whorl]))

    entries.append(_lzn_compile(f"lzn_{sex}_iguana_chitin_bracers", "Maker Oxblood-Lacquered Chitin Bracers", "gloves",
                                _claw_cuffs(f"lzn_{sex}_iguana_bracer", p_oxblood, boss_paint=p_verdigris, f0=0.44, f1=0.91, pattern="lizardmen/glyph-band")))

    entries.append(_lzn_compile(f"lzn_{sex}_iguana_hip_scutes", "Maker Chitin Hip-Scutes & Leiwen Split Kilt", "legs",
                                _tail_safe_kilt(f"lzn_{sex}_iguana_scutes", p_verdigris, p_oxblood, core.CROTCH - 0.13, flare=0.072,
                                                front_plaque_paint=p_cast_brz, pat_kilt="lizardmen/glyph-band")))

    entries.append(_lzn_compile(f"lzn_{sex}_iguana_marsh_sandals", "Maker Lacquered-Chitin Wading Sandals", "feet",
                                sandal(f"lzn_{sex}_iguana_sandals", p_rawhide, p_oxblood, guard=True, laces=2, strap_paint2=p_verdigris)))

    t2_pad, t2_pm = _dorsal_pad(f"lzn_{sex}_iguana_creel", p_oxblood, size=(0.17, 0.042, 0.20))
    t2_body, _ = _mount_blob_on_pad(f"lzn_{sex}_iguana_fishcreel", t2_pm, 0.0, 0.0, (0.18, 0.090, 0.22), p_reed)
    t2_ing_l = _acc_tube(f"lzn_{sex}_iguana_ing_l", [t2_pm + np.array([-0.068, 0.045, -0.09]), t2_pm + np.array([-0.068, 0.045, 0.10])], 0.017, p_verdigris, n=10, rigid_joint="Spine2")
    t2_ing_r = _acc_tube(f"lzn_{sex}_iguana_ing_r", [t2_pm + np.array([0.068, 0.045, -0.09]), t2_pm + np.array([0.068, 0.045, 0.10])], 0.017, p_verdigris, n=10, rigid_joint="Spine2")
    entries.append(_lzn_compile(f"lzn_{sex}_iguana_ingot_creel", "Maker Reed Fish-Creel & Cast-Bronze Ingot Rack", "back",
                                _lock_dorsal([*t2_pad, t2_body, t2_ing_l, t2_ing_r])))

    # =======================================================================================================
    # TIER 3: `calamine_crucible_founder` (0.10) — Maker Caste: Calamine Crucible Bronze-Founder
    # =======================================================================================================
    t3_band = _saurian_cranial_band(f"lzn_{sex}_founder_band", p_cast_brz, f_bot=0.64, f_top=0.83, ease=0.021, flare=0.012)
    _tag_pbr(t3_band, pattern="lizardmen/leiwen-b", pat_albedo_mix=0.72)
    t3_hn_l = horn(f"lzn_{sex}_founder_hn_l", [t3_band.P[1, 10], t3_band.P[1, 10] + lf_h * 0.045 + up_h * 0.055 + bk_h * 0.020,
                                                t3_band.P[1, 10] + lf_h * 0.065 + up_h * 0.105 + bk_h * 0.035],
                   0.016, 0.005, p_verdigris, n=8, rows=7, rigid_joint="Head")
    t3_hn_r = horn(f"lzn_{sex}_founder_hn_r", [t3_band.P[1, 30], t3_band.P[1, 30] - lf_h * 0.045 + up_h * 0.055 + bk_h * 0.020,
                                                t3_band.P[1, 30] - lf_h * 0.065 + up_h * 0.105 + bk_h * 0.035],
                   0.016, 0.005, p_verdigris, n=8, rows=7, rigid_joint="Head")
    entries.append(_lzn_compile(f"lzn_{sex}_founder_crucible_crown", "Maker Cast-Bronze Crucible Horn-Brow Crown", "head",
                                [t3_band, t3_hn_l, t3_hn_r]))

    t3_col = _dorsal_open_collar(f"lzn_{sex}_founder_col", p_cast_brz, drop=0.112, ease=0.026)
    _tag_pbr(t3_col, pattern="lizardmen/leiwen-b", pat_albedo_mix=0.72)
    t3_s1 = _proud_liz_band(f"lzn_{sex}_founder_s1", p_oxblood, host_parts=[t3_col], high=math.pi * 0.45, width=0.056)
    t3_s2 = _proud_liz_band(f"lzn_{sex}_founder_s2", p_oxblood, host_parts=[t3_col, t3_s1], high=-math.pi * 0.45, width=0.056, clearance=0.011)
    t3_wb = _proud_liz_belt(f"lzn_{sex}_founder_wb", core.WAIST - 0.024, core.WAIST + 0.026, p_cast_brz, [t3_s1, t3_s2])
    anch_t3, out_t3 = _anchor_on_part(t3_s2, chest_front(core.CHEST - 0.01, 0.030), sink=0.002)
    t3_ingot_boss = blob(f"lzn_{sex}_founder_oxhide", anch_t3, (0.084, 0.026, 0.078), p_gilt_brz, n=16, rows=6, out=out_t3, role="trinket")
    entries.append(_lzn_compile(f"lzn_{sex}_founder_bronze_apron_harness", "Maker Crucible Cast-Bronze & Urushi Foundry Harness", "torso",
                                [t3_col, t3_s1, t3_s2, t3_wb, t3_ingot_boss]))

    t3_vamb = garmor.sculpted_vambraces(f"lzn_{sex}_founder_vamb", p_cast_brz, trim_paint=p_verdigris, couter=True, ease=0.0155)
    _restore_paint(t3_vamb, p_cast_brz)
    _tag_pbr(t3_vamb, pattern="lizardmen/leiwen-b", pat_albedo_mix=0.68)
    entries.append(_lzn_compile(f"lzn_{sex}_founder_slag_vambraces", "Maker Cast-Bronze Foundry Kiln Vambraces", "gloves", t3_vamb))

    entries.append(_lzn_compile(f"lzn_{sex}_founder_chitin_tassets", "Maker Oxblood-Chitin & Bronze Foundry Apron", "legs",
                                _tail_safe_kilt(f"lzn_{sex}_founder_apron", p_cast_brz, p_ebon_urushi, core.KNEE + 0.04, flare=0.078,
                                                front_plaque_paint=p_verdigris, pat_kilt="lizardmen/leiwen-b")))

    entries.append(_lzn_compile(f"lzn_{sex}_founder_cinder_sandals", "Maker Bronze-Guarded Kiln Sandals", "feet",
                                sandal(f"lzn_{sex}_founder_sandals", p_ebon_urushi, p_cast_brz, guard=True, laces=2, greave=p_oxblood)))

    t3_pad, t3_pm = _dorsal_pad(f"lzn_{sex}_founder_rack", p_cast_brz, size=(0.18, 0.042, 0.21))
    t3_cruc, _ = _mount_blob_on_pad(f"lzn_{sex}_founder_pot", t3_pm, 0.01, 0.0, (0.19, 0.095, 0.21), p_cast_brz)
    _tag_pbr(t3_cruc, pattern="lizardmen/leiwen-b", pat_albedo_mix=0.72)
    entries.append(_lzn_compile(f"lzn_{sex}_founder_ingot_bellows_rack", "Maker Dorsal Bronze Crucible & Oxhide Ingot Rack", "back",
                                _lock_dorsal([*t3_pad, t3_cruc])))

    # =======================================================================================================
    # TIER 4: `gila_venom_spitter` (0.11) — Drover Caste: Gila-Lacquer Sledge-Drover & Crossbowman
    # =======================================================================================================
    t4_band = _saurian_cranial_band(f"lzn_{sex}_gila_band", p_gila_lac, f_bot=0.65, f_top=0.81, ease=0.020)
    _tag_pbr(t4_band, pattern="lizardmen/glyph-band-b", pat_albedo_mix=0.72)
    t4_rays = [t4_band]
    for k_sp, col_idx in enumerate((6, 12, 18, 22, 28, 34)):
        anch_s, out_s = _anchor_on_part(t4_band, t4_band.P[1, col_idx % t4_band.P.shape[1]], sink=0.003)
        dir_s = 0.65 * up_h + 0.35 * out_s + 0.22 * bk_h
        dir_s /= np.linalg.norm(dir_s)
        t4_rays.append(horn(
            f"lzn_{sex}_gila_ray_{k_sp}", [anch_s, anch_s + dir_s * 0.055, anch_s + dir_s * 0.105 + bk_h * 0.018],
            0.013, 0.003, p_bone if k_sp % 2 else p_verdigris, n=8, rows=7, rigid_joint="Head",
        ))
    entries.append(_lzn_compile(f"lzn_{sex}_gila_bead_crest", "Drover Gila-Lacquer Sun-Ray Cranial Crest", "head", t4_rays))

    t4_col = _dorsal_open_collar(f"lzn_{sex}_gila_col", p_gila_lac, drop=0.102, ease=0.025)
    _tag_pbr(t4_col, pattern="lizardmen/glyph-band-b", pat_albedo_mix=0.72)
    t4_bl = _proud_liz_band(f"lzn_{sex}_gila_bl", p_gila_lac, host_parts=[t4_col], high=math.pi * 0.45, width=0.056)
    t4_br = _proud_liz_band(f"lzn_{sex}_gila_br", p_gila_lac, host_parts=[t4_col, t4_bl], high=-math.pi * 0.45, width=0.056, clearance=0.011)
    t4_wb = _proud_liz_belt(f"lzn_{sex}_gila_wb", core.WAIST - 0.022, core.WAIST + 0.025, p_gila_lac, [t4_bl, t4_br])
    anch_t4, out_t4 = _anchor_on_part(t4_br, chest_front(core.CHEST, 0.030), sink=0.002)
    t4_boss = blob(f"lzn_{sex}_gila_boss", anch_t4, (0.082, 0.026, 0.082), p_cast_brz, n=16, rows=6, out=out_t4, role="trinket")
    entries.append(_lzn_compile(f"lzn_{sex}_gila_yoke_harness", "Drover Gila-Lacquer Sledge & Crossbow Yoke", "torso",
                                [t4_col, t4_bl, t4_br, t4_wb, t4_boss]))

    entries.append(_lzn_compile(f"lzn_{sex}_gila_venom_bracers", "Drover Gila-Banded Chitin Venom Bracers", "gloves",
                                _claw_cuffs(f"lzn_{sex}_gila_bracer", p_gila_lac, boss_paint=p_verdigris, f0=0.40, f1=0.91, pattern="lizardmen/glyph-band-b")))

    entries.append(_lzn_compile(f"lzn_{sex}_gila_sledge_kilt", "Drover Gila-Lacquer & Bronze Split Sledge-Kilt", "legs",
                                _tail_safe_kilt(f"lzn_{sex}_gila_kilt", p_verdigris, p_gila_lac, core.CROTCH - 0.14, flare=0.075, jagged=0.05,
                                                front_plaque_paint=p_verdigris, pat_kilt="lizardmen/glyph-band-b")))

    entries.append(_lzn_compile(f"lzn_{sex}_gila_shin_greaves", "Drover Gila-Lacquer Shin-Greave Sandals", "feet",
                                sandal(f"lzn_{sex}_gila_greaves", p_rawhide, p_gila_lac, guard=True, greave=p_gila_lac)))

    t4_pad, t4_pm = _dorsal_pad(f"lzn_{sex}_gila_rack", p_gila_lac, size=(0.18, 0.042, 0.20))
    t4_grd, _ = _mount_blob_on_pad(f"lzn_{sex}_gila_gourd", t4_pm, 0.03, 0.0, (0.16, 0.095, 0.17), p_gila_lac)
    t4_bell, _ = _mount_blob_on_pad(f"lzn_{sex}_gila_bell", t4_pm, -0.08, 0.0, (0.09, 0.075, 0.10), p_verdigris)
    entries.append(_lzn_compile(f"lzn_{sex}_gila_gourd_bell_rack", "Drover Spore-Venom Gourd & Clapperless Bronze Bell", "back",
                                _lock_dorsal([*t4_pad, t4_grd, t4_bell])))

    # =======================================================================================================
    # TIER 5: `atlatl_dart_skirmisher` (0.11) — Rift-Fen Caste: Nephrite-Atlatl & Obsidian-Dart Skirmisher
    # =======================================================================================================
    t5_band = _saurian_cranial_band(f"lzn_{sex}_atlatl_band", p_moss_chit, f_bot=0.65, f_top=0.81, ease=0.020)
    _tag_pbr(t5_band, pattern="lizardmen/spiral-eye", pat_albedo_mix=0.68)
    t5_cr = crest(f"lzn_{sex}_atlatl_obs_crest", 0.095, p_obsidian, rows=6, cols=17, sweep=0.080, a0=-0.60, a1=1.50, thick=0.009, host_part=t5_band)
    anch5, out5 = _anchor_on_part(t5_band, t5_band.P[2, t5_band.P.shape[1] // 2], sink=0.002)
    t5_jade = blob(f"lzn_{sex}_atlatl_brow_jade", anch5, (0.038, 0.018, 0.034), p_nephrite, n=12, rows=5, out=out5, rigid_joint="Head")
    entries.append(_lzn_compile(f"lzn_{sex}_atlatl_obsidian_crest", "Rift-Fen Obsidian-Blade & Nephrite Cranial Crest", "head",
                                [t5_band, t5_cr, t5_jade]))

    t5_col = _dorsal_open_collar(f"lzn_{sex}_atlatl_col", p_moss_chit, drop=0.100, ease=0.025)
    _tag_pbr(t5_col, pattern="lizardmen/spiral-eye", pat_albedo_mix=0.70)
    t5_s1 = _proud_liz_band(f"lzn_{sex}_atlatl_s1", p_lam_chit, host_parts=[t5_col], high=math.pi * 0.45, width=0.054)
    t5_wb = _proud_liz_belt(f"lzn_{sex}_atlatl_wb", core.WAIST - 0.022, core.WAIST + 0.025, p_moss_chit, [t5_s1])
    anch_t5, out_t5 = _anchor_on_part(t5_s1, chest_front(core.CHEST, 0.028), sink=0.002)
    t5_eye = blob(f"lzn_{sex}_atlatl_eye_boss", anch_t5, (0.074, 0.022, 0.074), p_nephrite, n=14, rows=6, out=out_t5, role="trinket")
    entries.append(_lzn_compile(f"lzn_{sex}_atlatl_bandolier_harness", "Rift-Fen Chitin & Nephrite Dart-Bandolier Harness", "torso",
                                [t5_col, t5_s1, t5_wb, t5_eye]))

    entries.append(_lzn_compile(f"lzn_{sex}_atlatl_throwing_bracers", "Chitin & Bone Wrist-Whip Atlatl Bracers", "gloves",
                                _claw_cuffs(f"lzn_{sex}_atlatl_bracer", p_moss_chit, boss_paint=p_bone, f0=0.45, f1=0.91, pattern="lizardmen/shang-leiwen-lamellar")))

    entries.append(_lzn_compile(f"lzn_{sex}_atlatl_reed_pteruges", "Rift-Fen Marsh-Reed & Chitin Split Pteruges", "legs",
                                _tail_safe_kilt(f"lzn_{sex}_atlatl_kilt", p_moss_chit, p_reed, core.CROTCH - 0.13, flare=0.074, jagged=0.05,
                                                front_plaque_paint=p_nephrite, pat_kilt="lizardmen/glyph-band")))

    entries.append(_lzn_compile(f"lzn_{sex}_atlatl_fen_sandals", "Rift-Fen Chitin & Reed Strider Sandals", "feet",
                                sandal(f"lzn_{sex}_atlatl_sandals", p_reed, p_moss_chit, guard=True, laces=2)))

    t5_pad, t5_pm = _dorsal_pad(f"lzn_{sex}_atlatl_sheaf", p_moss_chit, size=(0.16, 0.040, 0.20))
    q5_bot = t5_pm + np.array([0.032, 0.044, -0.11])
    q5_top = t5_pm + np.array([-0.038, 0.052, 0.14])
    t5_quiv = horn(f"lzn_{sex}_atlatl_qcase", [q5_bot, 0.5 * (q5_bot + q5_top), q5_top], 0.042, 0.052, p_reed, n=18, rows=14, rigid_joint="Spine2", role="drape")
    t5_darts = [
        horn(f"lzn_{sex}_atlatl_dart_{kd}", [q5_top + np.array([dx, 0.0, -0.03]), q5_top + np.array([dx * 1.2, 0.005, 0.15])],
             0.008, 0.003, p_obsidian, n=8, rows=6, rigid_joint="Spine2", role="drape")
        for kd, dx in enumerate((-0.020, -0.007, 0.007, 0.020))
    ]
    entries.append(_lzn_compile(f"lzn_{sex}_atlatl_dart_sheaf", "Lacquered Cane & Obsidian Atlatl-Dart Sheaf", "back",
                                _lock_dorsal([*t5_pad, t5_quiv, *t5_darts])))

    # =======================================================================================================
    # TIER 6: `basilisk_stalker` (0.10) — Basilisk Vanguard: Sail-Crest Spear Skirmisher
    # =======================================================================================================
    t6_band = _saurian_cranial_band(f"lzn_{sex}_basilisk_bowl", p_moss_chit, f_bot=0.64, f_top=0.84, ease=0.022)
    _tag_pbr(t6_band, pattern="lizardmen/shang-leiwen-lamellar", pat_albedo_mix=0.72)
    t6_cr = crest(f"lzn_{sex}_basilisk_sail", 0.125, p_verdigris, rows=6, cols=19, sweep=0.095, a0=-0.75, a1=1.65, thick=0.010, host_part=t6_band)
    entries.append(_lzn_compile(f"lzn_{sex}_basilisk_fin_casque", "Basilisk Sail-Fin Chitin & Bronze Casque", "head", [t6_band, t6_cr]))

    t6_cuir = _cervical_slotted_cuirass(f"lzn_{sex}_basilisk_cuir", p_verdigris, p_cast_brz, style="laminar", ease=0.029, keel=0.014)
    _tag_pbr(t6_cuir[0], pattern="lizardmen/leiwen", pat_albedo_mix=0.74)
    t6_belt = _proud_liz_belt(f"lzn_{sex}_basilisk_wb", core.WAIST - 0.045, core.WAIST + 0.024, p_cast_brz, t6_cuir)
    t6_pld_r = _saurian_pauldrons(f"lzn_{sex}_basilisk_pld", (R,), p_cast_brz, p_verdigris, lames=3, haute_piece=False, ease=0.024)
    anch_t6, out_t6 = _anchor_on_part(t6_cuir[0], chest_front(core.CHEST + 0.015, 0.028), sink=0.002)
    t6_boss = blob(f"lzn_{sex}_basilisk_boss", anch_t6, (0.076, 0.024, 0.074), p_gilt_brz, n=14, rows=6, out=out_t6, role="trinket")
    entries.append(_lzn_compile(f"lzn_{sex}_basilisk_stalker_harness", "Basilisk Laminar Verdigris-Bronze Vanguard Cuirass", "torso",
                                [*t6_cuir, t6_belt, *t6_pld_r, t6_boss]))

    t6_vamb = garmor.sculpted_vambraces(f"lzn_{sex}_basilisk_vamb", p_verdigris, trim_paint=p_cast_brz, couter=True, ease=0.0155)
    _restore_paint(t6_vamb, p_verdigris)
    _tag_pbr(t6_vamb, pattern="lizardmen/leiwen", pat_albedo_mix=0.68)
    entries.append(_lzn_compile(f"lzn_{sex}_basilisk_fin_vambraces", "Basilisk Sculpted Bronze Fluted Vambraces", "gloves", t6_vamb))

    entries.append(_lzn_compile(f"lzn_{sex}_basilisk_pteruges", "Basilisk Chitin & Bronze Split Pteruges", "legs",
                                _tail_safe_kilt(f"lzn_{sex}_basilisk_kilt", p_verdigris, p_moss_chit, core.CROTCH - 0.15, flare=0.080, jagged=0.06,
                                                front_plaque_paint=p_verdigris, pat_kilt="lizardmen/shang-leiwen-lamellar")))

    t6_grv = garmor.sculpted_greaves(f"lzn_{sex}_basilisk_sgrv", p_verdigris, trim_paint=p_cast_brz, poleyn=True, ease=0.014)
    _restore_paint(t6_grv, p_verdigris)
    entries.append(_lzn_compile(f"lzn_{sex}_basilisk_fen_greaves", "Basilisk Sculpted Verdigris-Bronze Shin-Greaves", "feet",
                                sandal(f"lzn_{sex}_basilisk_snd", p_rawhide, p_moss_chit, guard=True, laces=2) + t6_grv))

    t6_pad, t6_pm = _dorsal_pad(f"lzn_{sex}_basilisk_quiv", p_moss_chit, size=(0.16, 0.042, 0.20), host_torso=t6_cuir)
    q6_bot = t6_pm + np.array([-0.035, 0.046, -0.12])
    q6_top = t6_pm + np.array([0.045, 0.054, 0.14])
    t6_qcase = horn(f"lzn_{sex}_basilisk_qcase", [q6_bot, 0.5 * (q6_bot + q6_top), q6_top], 0.040, 0.050, p_moss_chit, n=18, rows=14, rigid_joint="Spine2", role="drape")
    t6_javs = [
        horn(f"lzn_{sex}_basilisk_jav_{kj}", [q6_top + np.array([dx, 0.0, -0.04]), q6_top + np.array([dx * 1.2, 0.004, 0.16])],
             0.008, 0.004, p_gilt_brz, n=8, rows=6, rigid_joint="Spine2", role="drape")
        for kj, dx in enumerate((-0.018, 0.0, 0.018))
    ]
    entries.append(_lzn_compile(f"lzn_{sex}_basilisk_war_quiver", "Basilisk Chitin Harpoon-Javelin War Quiver", "back",
                                _lock_dorsal([*t6_pad, t6_qcase, *t6_javs])))

    # =======================================================================================================
    # TIER 7: `ge_halberd_phalanx` (0.10) — Line-Warrior Caste: Shang Ge Dagger-Axe Phalanx
    # =======================================================================================================
    t7_bowl = _saurian_cranial_band(f"lzn_{sex}_ge_bowl", p_shang_lam, f_bot=0.635, f_top=1.02, ease=0.025, flare=0.010, closed_dome=True)
    _tag_pbr(t7_bowl, pattern="lizardmen/shang-leiwen-lamellar", pat_albedo_mix=0.76)
    t7_cr = crest(f"lzn_{sex}_ge_crest", 0.090, p_gilt_brz, rows=5, cols=17, sweep=0.055, a0=-0.60, a1=1.50, thick=0.011, host_part=t7_bowl)
    entries.append(_lzn_compile(f"lzn_{sex}_ge_leiwen_casque", "Shang Leiwen Bronze Phalanx Casque", "head", [t7_bowl, t7_cr]))

    t7_cuir = _cervical_slotted_cuirass(f"lzn_{sex}_ge_cuir", p_shang_lam, p_oxblood, style="lamellar", ease=0.030, keel=0.016)
    _tag_pbr(t7_cuir[0], pattern="lizardmen/shang-leiwen-lamellar", pat_albedo_mix=0.78)
    t7_belt = _proud_liz_belt(f"lzn_{sex}_ge_wb", core.WAIST - 0.045, core.WAIST + 0.024, p_oxblood, t7_cuir)
    t7_plds = _saurian_pauldrons(f"lzn_{sex}_ge_pld", (L, R), p_shang_lam, p_gilt_brz, lames=3, haute_piece=False, ease=0.025)
    _tag_pbr(t7_plds, pattern="lizardmen/shang-leiwen-lamellar", pat_albedo_mix=0.72)
    anch_t7, out_t7 = _anchor_on_part(t7_cuir[0], chest_front(core.CHEST + 0.015, 0.032), sink=0.002)
    t7_boss = blob(f"lzn_{sex}_ge_boss", anch_t7, (0.088, 0.026, 0.084), p_gilt_brz, n=16, rows=6, out=out_t7, role="trinket")
    entries.append(_lzn_compile(f"lzn_{sex}_ge_lamellar_cuirass", "Shang Leiwen Cast-Bronze Lamellar Phalanx Cuirass", "torso",
                                [*t7_cuir, t7_belt, *t7_plds, t7_boss]))

    t7_vamb = garmor.sculpted_vambraces(f"lzn_{sex}_ge_vamb", p_shang_lam, trim_paint=p_oxblood, couter=True, ease=0.0155)
    _restore_paint(t7_vamb, p_shang_lam)
    _tag_pbr(t7_vamb, pattern="lizardmen/shang-leiwen-lamellar", pat_albedo_mix=0.72)
    entries.append(_lzn_compile(f"lzn_{sex}_ge_bronze_vambraces", "Shang Leiwen Bronze Phalanx Vambraces", "gloves", t7_vamb))

    t7_htass = garmor.hinged_tassets(f"lzn_{sex}_ge_htass", p_shang_lam, trim_paint=p_oxblood, lames=3, ease=0.027)
    _restore_paint(t7_htass, p_shang_lam)
    _tag_pbr(t7_htass, pattern="lizardmen/shang-leiwen-lamellar", pat_albedo_mix=0.74)
    entries.append(_lzn_compile(f"lzn_{sex}_ge_lamellar_pteruges", "Shang Leiwen Bronze Tassets & Split Apron", "legs",
                                _tail_safe_kilt(f"lzn_{sex}_ge_apron", p_oxblood, p_shang_lam, core.KNEE + 0.04, flare=0.086,
                                                front_plaque_paint=p_gilt_brz, extra_hosts=t7_htass, pat_kilt="lizardmen/shang-leiwen-lamellar") + t7_htass))

    t7_grv = garmor.sculpted_greaves(f"lzn_{sex}_ge_sgrv", p_shang_lam, trim_paint=p_oxblood, poleyn=True, ease=0.014)
    _restore_paint(t7_grv, p_shang_lam)
    entries.append(_lzn_compile(f"lzn_{sex}_ge_bronze_greaves", "Shang Leiwen Bronze Phalanx Shin-Greaves", "feet",
                                sandal(f"lzn_{sex}_ge_snd", p_oxblood, p_shang_lam, guard=True, laces=2) + t7_grv))

    t7_pad, t7_pm = _dorsal_pad(f"lzn_{sex}_ge_stela", p_oxblood, size=(0.18, 0.044, 0.22), host_torso=t7_cuir)
    t7_slab, _ = _mount_blob_on_pad(f"lzn_{sex}_ge_tablet", t7_pm, 0.02, 0.0, (0.19, 0.065, 0.25), p_shang_lam)
    _tag_pbr(t7_slab, pattern="lizardmen/glyph-band", pat_albedo_mix=0.76)
    entries.append(_lzn_compile(f"lzn_{sex}_ge_stela_standard", "Inscribed Coil-Glyph Bronze Phalanx Dorsal Stela", "back",
                                _lock_dorsal([*t7_pad, t7_slab])))

    # =======================================================================================================
    # TIER 8: `komodo_juggernaut` (0.08) — Bulwark Caste: Taotie Cast-Bronze Shock Juggernaut
    # =======================================================================================================
    t8_bowl = _saurian_cranial_band(f"lzn_{sex}_komodo_bowl", p_cast_brz, f_bot=0.63, f_top=1.04, ease=0.027, flare=0.012, closed_dome=True)
    _tag_pbr(t8_bowl, pattern="lizardmen/leiwen-b", pat_albedo_mix=0.76)
    t8_cr = crest(f"lzn_{sex}_komodo_crest", 0.095, p_oxblood, rows=5, cols=17, sweep=0.065, a0=-0.65, a1=1.55, thick=0.012, host_part=t8_bowl)
    t8_hparts: List[Part] = [t8_bowl, t8_cr]
    for sgn, tag, col_idx in ((1.0, "L", 10), (-1.0, "R", 30)):
        anch_hn, _ = _anchor_on_part(t8_bowl, t8_bowl.P[6, col_idx % t8_bowl.P.shape[1]], sink=0.003)
        t8_hparts.append(horn(
            f"lzn_{sex}_komodo_horn_{tag}",
            [anch_hn, anch_hn + lf_h * (0.055 * sgn) + up_h * 0.035 + bk_h * 0.015,
             anch_hn + lf_h * (0.095 * sgn) + up_h * 0.095 + bk_h * 0.035,
             anch_hn + lf_h * (0.075 * sgn) + up_h * 0.145 + bk_h * 0.010],
            0.020, 0.005, p_gilt_brz, n=10, rows=9, rigid_joint="Head",
        ))
    entries.append(_lzn_compile(f"lzn_{sex}_komodo_taotie_casque", "Bulwark Horned Taotie Cast-Bronze War-Casque", "head", t8_hparts))

    t8_cuir = _cervical_slotted_cuirass(f"lzn_{sex}_komodo_cuir", p_cast_brz, p_gilt_brz, style="lamellar", ease=0.031, keel=0.018)
    _tag_pbr(t8_cuir[0], pattern="lizardmen/shang-leiwen-lamellar", pat_albedo_mix=0.78)
    t8_belt = _proud_liz_belt(f"lzn_{sex}_komodo_wb", core.WAIST - 0.045, core.WAIST + 0.024, p_gilt_brz, t8_cuir)
    t8_plds = _saurian_pauldrons(f"lzn_{sex}_komodo_pld", (L, R), p_cast_brz, p_gilt_brz, lames=3, haute_piece=True, ease=0.026)
    _tag_pbr(t8_plds, pattern="lizardmen/leiwen-b", pat_albedo_mix=0.72)
    anch_t8, out_t8 = _anchor_on_part(t8_cuir[0], chest_front(core.CHEST + 0.015, 0.034), sink=0.002)
    t8_mask = blob(f"lzn_{sex}_komodo_taotie", anch_t8, (0.096, 0.028, 0.092), p_gilt_brz, n=16, rows=6, out=out_t8, role="trinket")
    entries.append(_lzn_compile(f"lzn_{sex}_komodo_bronze_lamellar", "Bulwark Shang Cast-Bronze & Oxblood Cuirass", "torso",
                                [*t8_cuir, t8_belt, *t8_plds, t8_mask]))

    t8_vamb = garmor.sculpted_vambraces(f"lzn_{sex}_komodo_cestus", p_cast_brz, trim_paint=p_gilt_brz, couter=True, ease=0.0155)
    _restore_paint(t8_vamb, p_cast_brz)
    _tag_pbr(t8_vamb, pattern="lizardmen/leiwen-b", pat_albedo_mix=0.72)
    entries.append(_lzn_compile(f"lzn_{sex}_komodo_bronze_cestus", "Bulwark Sculpted Cast-Bronze Cestus Vambraces", "gloves", t8_vamb))

    t8_htass = garmor.hinged_tassets(f"lzn_{sex}_komodo_htass", p_cast_brz, trim_paint=p_gilt_brz, lames=3, ease=0.028)
    _restore_paint(t8_htass, p_cast_brz)
    _tag_pbr(t8_htass, pattern="lizardmen/leiwen-b", pat_albedo_mix=0.74)
    entries.append(_lzn_compile(f"lzn_{sex}_komodo_bronze_tassets", "Bulwark Cast-Bronze Hinged Tassets & Split Apron", "legs",
                                _tail_safe_kilt(f"lzn_{sex}_komodo_apron", p_cast_brz, p_verdigris, core.KNEE + 0.035, flare=0.092,
                                                front_plaque_paint=p_gilt_brz, extra_hosts=t8_htass, pat_kilt="lizardmen/leiwen") + t8_htass))

    t8_grv = garmor.sculpted_greaves(f"lzn_{sex}_komodo_sgrv", p_cast_brz, trim_paint=p_gilt_brz, poleyn=True, ease=0.015)
    _restore_paint(t8_grv, p_cast_brz)
    entries.append(_lzn_compile(f"lzn_{sex}_komodo_digi_greaves", "Bulwark Sculpted Cast-Bronze Taotie Shin-Greaves", "feet",
                                sandal(f"lzn_{sex}_komodo_snd", p_oxblood, p_cast_brz, guard=True, laces=2) + t8_grv))

    t8_pad, t8_pm = _dorsal_pad(f"lzn_{sex}_komodo_rack", p_cast_brz, size=(0.20, 0.044, 0.22), host_torso=t8_cuir)
    t8_tot, _ = _mount_blob_on_pad(f"lzn_{sex}_komodo_shield", t8_pm, 0.0, 0.0, (0.23, 0.075, 0.25), p_cast_brz)
    _tag_pbr(t8_tot, pattern="lizardmen/leiwen-b", pat_albedo_mix=0.76)
    t8_hn_l = horn(f"lzn_{sex}_komodo_th_l", [t8_pm + np.array([-0.085, 0.04, 0.06]), t8_pm + np.array([-0.14, 0.06, 0.20])], 0.020, 0.005, p_bone, n=10, rows=8, rigid_joint="Spine2", role="drape")
    t8_hn_r = horn(f"lzn_{sex}_komodo_th_r", [t8_pm + np.array([0.085, 0.04, 0.06]), t8_pm + np.array([0.14, 0.06, 0.20])], 0.020, 0.005, p_bone, n=10, rows=8, rigid_joint="Spine2", role="drape")
    entries.append(_lzn_compile(f"lzn_{sex}_komodo_horn_rack", "Bulwark Taotie Bronze War-Totem & Horn Rack", "back",
                                _lock_dorsal([*t8_pad, t8_tot, t8_hn_l, t8_hn_r])))

    # =======================================================================================================
    # TIER 9: `tuatara_crest_priest` (0.06) — Interpreter Caste: 7-Turn Leiwen Spiral Crest-Priest
    # =======================================================================================================
    t9_band = _saurian_cranial_band(f"lzn_{sex}_tuatara_base", p_verdigris, f_bot=0.64, f_top=0.83, ease=0.021, flare=0.014)
    _tag_pbr(t9_band, pattern="lizardmen/spiral-eye", pat_albedo_mix=0.74)
    t9_hparts: List[Part] = [t9_band]
    for idx_h, c_idx in enumerate((20, 15, 25, 11, 29, 6, 34)):
        anch_h, out_h = _anchor_on_part(t9_band, t9_band.P[0, c_idx % t9_band.P.shape[1]], sink=0.003)
        sgn_tw = -1.0 if idx_h == 4 else 1.0  # One deliberate flaw in the 7-spire band ("the Lie", LORE.md §6.20!)
        h_len = 0.135 - 0.010 * (idx_h // 2)
        t9_hparts.append(horn(
            f"lzn_{sex}_tuatara_coil_{idx_h}",
            [anch_h, anch_h + up_h * (0.45 * h_len) + out_h * 0.018 + lf_h * (0.014 * sgn_tw),
             anch_h + up_h * (0.88 * h_len) + bk_h * 0.022 - lf_h * (0.012 * sgn_tw),
             anch_h + up_h * h_len + out_h * 0.010 + bk_h * 0.032],
            0.015, 0.004, p_gilt_brz if idx_h == 0 else p_oxblood, n=10, rows=9, rigid_joint="Head",
        ))
    anch_j9, out_j9 = _anchor_on_part(t9_band, t9_band.P[2, t9_band.P.shape[1] // 2], sink=0.002)
    t9_hparts.append(blob(f"lzn_{sex}_tuatara_eye", anch_j9, (0.038, 0.020, 0.038), p_nephrite, n=14, rows=6, out=out_j9, rigid_joint="Head"))
    entries.append(_lzn_compile(f"lzn_{sex}_tuatara_coil_crown", "Interpreter 7-Turn Leiwen Spiral Bronze Crown", "head", t9_hparts))

    t9_col = _dorsal_open_collar(f"lzn_{sex}_tuatara_pec", p_verdigris, drop=0.115, ease=0.025, rows=11)
    _tag_pbr(t9_col, pattern="lizardmen/leiwen", pat_albedo_mix=0.76)
    t9_bl = _proud_liz_band(f"lzn_{sex}_tuatara_bl", p_oxblood, host_parts=[t9_col], high=math.pi * 0.45, width=0.056)
    t9_br = _proud_liz_band(f"lzn_{sex}_tuatara_br", p_oxblood, host_parts=[t9_col, t9_bl], high=-math.pi * 0.45, width=0.056, clearance=0.011)
    t9_wb = _proud_liz_belt(f"lzn_{sex}_tuatara_wb", core.WAIST - 0.022, core.WAIST + 0.025, p_oxblood, [t9_bl, t9_br])
    anch_t9, out_t9 = _anchor_on_part(t9_br, chest_front(core.CHEST - 0.015, 0.030), sink=0.002)
    t9_oracle = blob(f"lzn_{sex}_tuatara_oracle", anch_t9, (0.088, 0.026, 0.095), p_gilt_brz, n=16, rows=6, out=out_t9, role="trinket")
    _tag_pbr(t9_oracle, pattern="lizardmen/spiral-eye", pat_albedo_mix=0.76)
    entries.append(_lzn_compile(f"lzn_{sex}_tuatara_seven_pectoral", "Interpreter Seven-Ring Shang Bronze & Oxblood Pectoral", "torso",
                                [t9_col, t9_bl, t9_br, t9_wb, t9_oracle]))

    entries.append(_lzn_compile(f"lzn_{sex}_tuatara_spiral_cuffs", "Interpreter Coiled Bronze & Nephrite Oracle Cuffs", "gloves",
                                _claw_cuffs(f"lzn_{sex}_tuatara_cuff", p_gilt_brz, boss_paint=p_nephrite, f0=0.38, f1=0.91, pattern="lizardmen/spiral-eye")))

    entries.append(_lzn_compile(f"lzn_{sex}_tuatara_stela_apron", "Interpreter Leiwen Stela Bronze Split Apron", "legs",
                                _tail_safe_kilt(f"lzn_{sex}_tuatara_apron", p_gilt_brz, p_verdigris, core.KNEE + 0.03, flare=0.085,
                                                front_plaque_paint=p_nephrite, pat_kilt="lizardmen/leiwen")))

    entries.append(_lzn_compile(f"lzn_{sex}_tuatara_gilt_talons", "Interpreter Gilt-Bronze Ankle-Ring Sandals", "feet",
                                sandal(f"lzn_{sex}_tuatara_talons", p_oxblood, p_gilt_brz, guard=True, laces=3)))

    t9_pad, t9_pm = _dorsal_pad(f"lzn_{sex}_tuatara_arch", p_verdigris, size=(0.18, 0.042, 0.20))
    t9_arch = horn(
        f"lzn_{sex}_tuatara_beam",
        [t9_pm + np.array([-0.085, 0.024, -0.04]), t9_pm + np.array([-0.125, 0.048, 0.08]),
         t9_pm + np.array([0.0, 0.060, 0.14]), t9_pm + np.array([0.125, 0.048, 0.08]),
         t9_pm + np.array([0.085, 0.024, -0.04])],
        0.022, 0.022, p_gilt_brz, n=18, rows=16, rigid_joint="Spine2", role="drape",
    )
    t9_bells = [
        blob(f"lzn_{sex}_tuatara_bell_{kb}", t9_arch.P[r_idx].mean(axis=0) + np.array([0.0, 0.008, -0.046]),
             (b_sz * 0.78, b_sz * 0.58, b_sz * 1.15), p_verdigris, n=14, rows=6, out=BACK_DIR, rigid_joint="Spine2", role="drape")
        for kb, (r_idx, b_sz) in enumerate(((3, 0.066), (8, 0.080), (12, 0.066)))
    ]
    entries.append(_lzn_compile(f"lzn_{sex}_tuatara_bell_arch", "Interpreter Three-Bell Bianzhong Bronze Arch", "back",
                                _lock_dorsal([*t9_pad, t9_arch, *t9_bells])))

    # =======================================================================================================
    # TIER 10: `jade_jian_reborn_champion` (0.06) — Reborn Coil-Memory: Bronze Jian & Spiral-Eye Champion
    # =======================================================================================================
    t10_band = _saurian_cranial_band(f"lzn_{sex}_reborn_diadem_base", p_gilt_brz, f_bot=0.64, f_top=0.84, ease=0.022, flare=0.014)
    _tag_pbr(t10_band, pattern="lizardmen/spiral-eye", pat_albedo_mix=0.78)
    t10_cr = crest(f"lzn_{sex}_reborn_crest", 0.115, p_ebon_urushi, rows=6, cols=19, sweep=0.085, a0=-0.70, a1=1.60, thick=0.011, host_part=t10_band)
    anch10, out10 = _anchor_on_part(t10_band, t10_band.P[2, t10_band.P.shape[1] // 2], sink=0.002)
    t10_eye = blob(f"lzn_{sex}_reborn_jade_eye", anch10, (0.042, 0.022, 0.040), p_nephrite, n=14, rows=6, out=out10, rigid_joint="Head")
    entries.append(_lzn_compile(f"lzn_{sex}_reborn_spiral_diadem", "Reborn Champion Spiral-Eye Gilt-Bronze Diadem", "head",
                                [t10_band, t10_cr, t10_eye]))

    t10_cuir = _cervical_slotted_cuirass(f"lzn_{sex}_reborn_cuir", p_ebon_urushi, p_gilt_brz, style="laminar", ease=0.030, keel=0.018)
    _tag_pbr(t10_cuir[0], pattern="lizardmen/spiral-eye", pat_albedo_mix=0.76)
    t10_belt = _proud_liz_belt(f"lzn_{sex}_reborn_wb", core.WAIST - 0.045, core.WAIST + 0.025, p_gilt_brz, t10_cuir)
    t10_plds = _saurian_pauldrons(f"lzn_{sex}_reborn_pld", (L, R), p_gilt_brz, p_ebon_urushi, lames=4, haute_piece=True, ease=0.026)
    _tag_pbr(t10_plds, pattern="lizardmen/leiwen", pat_albedo_mix=0.72)
    anch_t10, out_t10 = _anchor_on_part(t10_cuir[0], chest_front(core.CHEST + 0.015, 0.032), sink=0.002)
    t10_boss = blob(f"lzn_{sex}_reborn_coil_boss", anch_t10, (0.090, 0.028, 0.090), p_nephrite, n=16, rows=6, out=out_t10, role="trinket")
    entries.append(_lzn_compile(f"lzn_{sex}_reborn_urushi_cuirass", "Reborn Ebony-Urushi & Gilt-Bronze Laminar Cuirass", "torso",
                                [*t10_cuir, t10_belt, *t10_plds, t10_boss]))

    t10_vamb = garmor.sculpted_vambraces(f"lzn_{sex}_reborn_vamb", p_gilt_brz, trim_paint=p_ebon_urushi, couter=True, ease=0.0155)
    _restore_paint(t10_vamb, p_gilt_brz)
    _tag_pbr(t10_vamb, pattern="lizardmen/spiral-eye", pat_albedo_mix=0.72)
    entries.append(_lzn_compile(f"lzn_{sex}_reborn_jian_vambraces", "Reborn Gilt-Bronze & Urushi Duelist Vambraces", "gloves", t10_vamb))

    t10_htass = garmor.hinged_tassets(f"lzn_{sex}_reborn_htass", p_ebon_urushi, trim_paint=p_gilt_brz, lames=3, ease=0.028)
    _restore_paint(t10_htass, p_ebon_urushi)
    _tag_pbr(t10_htass, pattern="lizardmen/glyph-band", pat_albedo_mix=0.76)
    entries.append(_lzn_compile(f"lzn_{sex}_reborn_coil_tassets", "Reborn Urushi & Bronze Coil-Glyph Tassets", "legs",
                                _tail_safe_kilt(f"lzn_{sex}_reborn_apron", p_gilt_brz, p_ebon_urushi, core.KNEE + 0.035, flare=0.088,
                                                front_plaque_paint=p_nephrite, extra_hosts=t10_htass, pat_kilt="lizardmen/glyph-band") + t10_htass))

    t10_grv = garmor.sculpted_greaves(f"lzn_{sex}_reborn_sgrv", p_gilt_brz, trim_paint=p_ebon_urushi, poleyn=True, ease=0.014)
    _restore_paint(t10_grv, p_gilt_brz)
    entries.append(_lzn_compile(f"lzn_{sex}_reborn_talon_greaves", "Reborn Gilt-Bronze & Urushi Talon Shin-Greaves", "feet",
                                sandal(f"lzn_{sex}_reborn_snd", p_ebon_urushi, p_gilt_brz, guard=True, laces=3) + t10_grv))

    t10_pad, t10_pm = _dorsal_pad(f"lzn_{sex}_reborn_halo", p_ebon_urushi, size=(0.19, 0.044, 0.22), host_torso=t10_cuir)
    ring_pts = [
        t10_pm + np.array([0.13 * math.cos(a_r), 0.048, 0.06 + 0.13 * math.sin(a_r)])
        for a_r in np.linspace(-0.25 * math.pi, 1.25 * math.pi, 11)
    ]
    t10_ring = horn(f"lzn_{sex}_reborn_coil_ring", ring_pts, 0.020, 0.020, p_gilt_brz, n=16, rows=16, rigid_joint="Spine2", role="drape")
    _tag_pbr(t10_ring, pattern="lizardmen/spiral-eye", pat_albedo_mix=0.74)
    t10_core, _ = _mount_blob_on_pad(f"lzn_{sex}_reborn_core", t10_pm, 0.04, 0.0, (0.11, 0.065, 0.11), p_nephrite)
    entries.append(_lzn_compile(f"lzn_{sex}_reborn_reliquary_halo", "Reborn Five-Glyph Coil Bronze Ring-Reliquary", "back",
                                _lock_dorsal([*t10_pad, t10_ring, t10_core])))

    return entries


def _build_people_entry() -> Dict[str, Any]:
    def _outfits_for(s: str) -> Dict[str, Dict[str, Any]]:
        is_m = (s == "m")
        return {
            "skink_forager": {
                "head":   f"lzn_{s}_skink_reed_crest",
                "torso":  f"lzn_{s}_skink_tally_collar",
                "gloves": f"lzn_{s}_skink_reed_cuffs",
                "legs":   f"lzn_{s}_skink_reed_apron",
                "feet":   f"lzn_{s}_skink_anklets",
                "back":   f"lzn_{s}_skink_egg_cradle",
                "hold":   (
                    {"R": "liz_bronze_salt_rake_adze", "L": "liz_oracle_bone_stylus_slab"}
                    if is_m else
                    {"R": "liz_shang_jue_spore_cup", "L": "liz_pressed_lakecake_skewer"}
                ),
            },
            "iguana_fisher": {
                "head":   f"lzn_{s}_iguana_spine_crown",
                "torso":  f"lzn_{s}_iguana_carapace_harness",
                "gloves": f"lzn_{s}_iguana_chitin_bracers",
                "legs":   f"lzn_{s}_iguana_hip_scutes",
                "feet":   f"lzn_{s}_iguana_marsh_sandals",
                "back":   f"lzn_{s}_iguana_ingot_creel",
                "hold":   {"R": "liz_barbed_bronze_harpoon", "L": "msh_lizardman_oval_shield"},
            },
            "calamine_crucible_founder": {
                "head":   f"lzn_{s}_founder_crucible_crown",
                "torso":  f"lzn_{s}_founder_bronze_apron_harness",
                "gloves": f"lzn_{s}_founder_slag_vambraces",
                "legs":   f"lzn_{s}_founder_chitin_tassets",
                "feet":   f"lzn_{s}_founder_cinder_sandals",
                "back":   f"lzn_{s}_founder_ingot_bellows_rack",
                "hold":   (
                    {"R": "msh_lizardman_dao_sword", "L": "liz_crucible_bronze_ingot_tongs"}
                    if is_m else
                    {"R": "msh_lizardman_dao_sword", "L": "msh_lizardman_dao_scabbard"}
                ),
            },
            "gila_venom_spitter": {
                "head":   f"lzn_{s}_gila_bead_crest",
                "torso":  f"lzn_{s}_gila_yoke_harness",
                "gloves": f"lzn_{s}_gila_venom_bracers",
                "legs":   f"lzn_{s}_gila_sledge_kilt",
                "feet":   f"lzn_{s}_gila_shin_greaves",
                "back":   f"lzn_{s}_gila_gourd_bell_rack",
                "hold":   (
                    {"R": "liz_gila_sledge_venom_goad", "L": "msh_lizardman_round_shield"}
                    if is_m else
                    {"R": "msh_lizardman_crossbow"}
                ),
            },
            "atlatl_dart_skirmisher": {
                "head":   f"lzn_{s}_atlatl_obsidian_crest",
                "torso":  f"lzn_{s}_atlatl_bandolier_harness",
                "gloves": f"lzn_{s}_atlatl_throwing_bracers",
                "legs":   f"lzn_{s}_atlatl_reed_pteruges",
                "feet":   f"lzn_{s}_atlatl_fen_sandals",
                "back":   f"lzn_{s}_atlatl_dart_sheaf",
                "hold":   {"R": "msh_lizardman_jade_atlatl_dart", "L": "msh_lizardman_narrow_shield"},
            },
            "basilisk_stalker": {
                "head":   f"lzn_{s}_basilisk_fin_casque",
                "torso":  f"lzn_{s}_basilisk_stalker_harness",
                "gloves": f"lzn_{s}_basilisk_fin_vambraces",
                "legs":   f"lzn_{s}_basilisk_pteruges",
                "feet":   f"lzn_{s}_basilisk_fen_greaves",
                "back":   f"lzn_{s}_basilisk_war_quiver",
                "hold":   {"R": "msh_lizardman_spear", "L": "msh_lizardman_round_shield"},
            },
            "ge_halberd_phalanx": {
                "head":   f"lzn_{s}_ge_leiwen_casque",
                "torso":  f"lzn_{s}_ge_lamellar_cuirass",
                "gloves": f"lzn_{s}_ge_bronze_vambraces",
                "legs":   f"lzn_{s}_ge_lamellar_pteruges",
                "feet":   f"lzn_{s}_ge_bronze_greaves",
                "back":   f"lzn_{s}_ge_stela_standard",
                "hold":   {"R": "msh_lizardman_ge_dagger_axe", "L": "msh_lizardman_standing_shield"},
            },
            "komodo_juggernaut": {
                "head":   f"lzn_{s}_komodo_taotie_casque",
                "torso":  f"lzn_{s}_komodo_bronze_lamellar",
                "gloves": f"lzn_{s}_komodo_bronze_cestus",
                "legs":   f"lzn_{s}_komodo_bronze_tassets",
                "feet":   f"lzn_{s}_komodo_digi_greaves",
                "back":   f"lzn_{s}_komodo_horn_rack",
                "hold":   {"R": "msh_lizardman_fang_macuahuitl", "L": "msh_lizardman_tall_shield"},
            },
            "tuatara_crest_priest": {
                "head":   f"lzn_{s}_tuatara_coil_crown",
                "torso":  f"lzn_{s}_tuatara_seven_pectoral",
                "gloves": f"lzn_{s}_tuatara_spiral_cuffs",
                "legs":   f"lzn_{s}_tuatara_stela_apron",
                "feet":   f"lzn_{s}_tuatara_gilt_talons",
                "back":   f"lzn_{s}_tuatara_bell_arch",
                "hold":   {"R": "liz_tuatara_coil_bell_staff", "L": "liz_lakecake_reed_platter"},
            },
            "jade_jian_reborn_champion": {
                "head":   f"lzn_{s}_reborn_spiral_diadem",
                "torso":  f"lzn_{s}_reborn_urushi_cuirass",
                "gloves": f"lzn_{s}_reborn_jian_vambraces",
                "legs":   f"lzn_{s}_reborn_coil_tassets",
                "feet":   f"lzn_{s}_reborn_talon_greaves",
                "back":   f"lzn_{s}_reborn_reliquary_halo",
                "hold":   {"R": "msh_lizardman_jian_sword", "L": "msh_lizardman_jian_scabbard"},
            },
        }

    return {
        "id": "lizardmen",
        "godot_native": True,
        "name": "Lizardmen · Great Rift Six-Caste Saurian Autarky",
        "note": (
            "Hypertropic ectothermic saurian autarky of the Great Rift (LORE.md §6.20): six biological size/role castes "
            "at 1.25x scale wearing reptile heads and counterbalancing tails (`mod_head_lizard`, `mod_tail`). Zero trade, "
            "zero ferrous iron/steel, and zero woven cloth — all regalia and panoply are archaic Shang/Zhou verdigris & "
            "burnished cast bronze (`leiwen` thunder-spirals, `spiral-eye` bosses, `taotie` masks), oxblood & ebony "
            "beetle-wing urushi lacquer, butchered hexapod chitin, carved bone/nephrite, flaked obsidian, and bundled "
            "marsh-reed (10 symmetric M+F 1K PBR tiers showcasing all 23 cultural arms, shields & vessels)."
        ),
        "scale": 1.25,
        "mods": ["mod_head_lizard", "mod_tail"],
        "ancestry": {
            "african":   [0.25, 0.45],
            "asian":     [0.35, 0.55],
            "caucasian": [0.15, 0.35],
        },
        "skin": ["#5c6e3e", "#465931", "#3a4d2c", "#6b633b", "#2f4028"],
        "hair": ["#1e2418", "#2b3022", "#3a3d2c"],
        "eyes": ["#d49b24", "#c47a18", "#b8a028", "#8f5614"],
        "grey": 0.85,
        "beard": 0.0,
        "morph": {
            "muscle": [0.25, 0.85],
            "height": [-0.10, 0.55],
            "weight": [-0.05, 0.45],
        },
        "styles": {
            "male": ["short02", "long01"],
            "female": ["long01", "braid01"],
        },
        "tiers": LIZARDMEN_TIERS,
        "tier_labels": LIZARDMEN_TIER_LABELS,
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
    all_liz_props = {pid for pid in known_props if pid.startswith(("liz_", "msh_lizardman_"))}

    with lizardmen_motif_scope():
        print("[lizardmen_native] Compiling 60 mpfb_male Lizardmen garments (10 tiers x 6 slots)...")
        set_body("mpfb_male")
        male_items = build_lizardmen_for_sex("m")

        print("[lizardmen_native] Compiling 60 mpfb_female Lizardmen garments (10 tiers x 6 slots)...")
        set_body("mpfb_female")
        female_items = build_lizardmen_for_sex("f")

    people_entry = _build_people_entry()
    tier_sum = round(sum(float(w) for _, w in people_entry["tiers"]), 6)
    assert abs(tier_sum - 1.0) < 1e-6, f"Tier shares sum to {tier_sum} != 1.0!"
    assert len(male_items) == 60 and len(female_items) == 60, f"Expected 60M+60F, got {len(male_items)}M+{len(female_items)}F!"

    m_ids = {it["id"]: it["slot"] for it in male_items}
    f_ids = {it["id"]: it["slot"] for it in female_items}
    used_props = set()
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
                    used_props.add(pid)

    missing_liz = all_liz_props - used_props
    assert not missing_liz, f"Unused liz_*/msh_lizardman_* props: {sorted(missing_liz)}"
    print(f"[lizardmen_native] Verified 100% showcase of all {len(used_props)}/{len(all_liz_props)} liz_* & msh_lizardman_* props!")

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="lizardmen",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
