"""Shared Layer-Audit & PBR Helpers for Godot-Native v2 Arms-Matched Wardrobe Suites (`arms_wardrobe_lib.py`).

Provides:
  - LFS-safe cultural pattern & library PBR loaders (`keep >= 0.72` true multi-hue chromaticity)
  - Non-destructive `peoples.json` tier merging (`0.0`-share entries strictly LAST, positive sum == `1.000000`)
  - Layer-Audit-compliant single-wall tunics, armscye pre-expansion (`_pre_expand_trunk_for_sleeves`),
    proud `role='band'` collars/gorgets/sashes/belts, two-surface `_dorsal_pad` back packs (`GODOT_CHAR_DIR`),
    scapula-clear dorsal capes, and wrist-in-vambrace / trouser-in-boot tucks.
"""
from __future__ import annotations

from contextlib import contextmanager
import copy
import json
import math
import os
import sys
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

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms2  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, L, R, FRONT, spine_at, first_hit, head_frame, chest_front  # noqa: E402
from garments.paint import P, B, PN, C  # noqa: E402
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape  # noqa: E402
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves  # noqa: E402
from garments.types.footwear import boots  # noqa: E402
from garments.types.headgear import horn  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)
_MOTIF_LIN_CACHE: Dict[str, np.ndarray] = {}


def lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        with open(rp, "rb") as f:
            if f.read(32).startswith(b"version https://git-lfs"):
                return None
        return rp
    return None


def lfs_load_pattern_pbr(rel_path: str, size: int = 512) -> Optional[Dict[str, np.ndarray]]:
    key = f"{rel_path}@{size}"
    if key in gnat._PATTERN_PBR_CACHE:
        return gnat._PATTERN_PBR_CACHE[key]
    pdir = PATTERNS_ROOT / rel_path
    alb_p = lfs_real(pdir / "albedo.jpg") or lfs_real(pdir / "albedo.png")
    if alb_p is None:
        gnat._PATTERN_PBR_CACHE[key] = None
        return None
    alb_srgb = np.asarray(Image.open(alb_p).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
    alb_lin = np.power(np.clip(alb_srgb, 0.0, 1.0), 2.2)

    nrm_p = lfs_real(pdir / "normal.jpg") or lfs_real(pdir / "normal.png")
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

    rgh_p = lfs_real(pdir / "roughness.png") or lfs_real(pdir / "roughness.jpg")
    if rgh_p is not None:
        rgh = np.asarray(Image.open(rgh_p).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
    else:
        rgh = np.full((size, size), 0.72, dtype=np.float32)

    res = {"albedo_lin": alb_lin, "normal_xyz": n_xyz, "roughness": rgh}
    gnat._PATTERN_PBR_CACHE[key] = res
    return res


def lfs_load_library_pbr(lib_id: str, size: int = 256) -> Optional[Dict[str, Any]]:
    if not lib_id:
        return None
    key = f"{lib_id}@{size}"
    if key in gnat._LIB_PBR_CACHE:
        return gnat._LIB_PBR_CACHE[key]
    ldir = gnat.LIBRARY_ROOT / lib_id
    if not ldir.is_dir():
        gnat._LIB_PBR_CACHE[key] = None
        return None
    nrm_p = lfs_real(ldir / "normal.jpg") or lfs_real(ldir / "normal.png")
    if nrm_p is None:
        gnat._LIB_PBR_CACHE[key] = None
        return None
    n_raw = np.asarray(Image.open(nrm_p).convert("RGB").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0
    n_xyz = n_raw * 2.0 - 1.0
    n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
    rgh_p = lfs_real(ldir / "roughness.png") or lfs_real(ldir / "roughness.jpg")
    rgh = (np.asarray(Image.open(rgh_p).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0) if rgh_p else None
    ao_p = lfs_real(ldir / "ao.jpg") or lfs_real(ldir / "ao.png")
    ao = (np.asarray(Image.open(ao_p).convert("L").resize((size, size), Image.LANCZOS), dtype=np.float32) / 255.0) if ao_p else None
    res = {"normal_xyz": n_xyz, "roughness": rgh, "ao": ao}
    gnat._LIB_PBR_CACHE[key] = res
    return res


def sample_pattern_motif(rel_path: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.25) -> np.ndarray:
    if rel_path not in _MOTIF_LIN_CACHE:
        ap = lfs_real(PATTERNS_ROOT / rel_path / "albedo.jpg") or lfs_real(PATTERNS_ROOT / rel_path / "albedo.png")
        if ap is None:
            raise FileNotFoundError(f"Missing cultural pattern sheet on disk: {PATTERNS_ROOT / rel_path}")
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _MOTIF_LIN_CACHE[rel_path] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _MOTIF_LIN_CACHE[rel_path]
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
def cultural_motif_scope(colors_dict: Dict[str, Any], pattern_map: Dict[str, str], custom_fn: Any = None):
    """Register palette colors + real on-disk `core/materials/patterns/*` motifs + LFS-safe PBR loaders."""
    for mk, rel in pattern_map.items():
        ap = lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if ap is None:
            raise FileNotFoundError(f"Missing pattern sheet for '{mk}': {PATTERNS_ROOT / rel}")
    gnat.register_palette(colors_dict)
    orig_motif = paint_mod.motif
    orig_pat_loader = gnat.load_pattern_pbr
    orig_lib_loader = gnat.load_library_pbr
    orig_motif_pats = dict(getattr(gnat, "_MOTIF_TO_PATTERN_REL", {}))

    if hasattr(gnat, "_MOTIF_TO_PATTERN_REL"):
        for mk, rel in pattern_map.items():
            gnat._MOTIF_TO_PATTERN_REL[mk] = rel

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in pattern_map:
            return sample_pattern_motif(pattern_map[base], w, h, fg, bg, aspect=aspect, blend=0.25)
        if custom_fn is not None:
            res = custom_fn(style, w, h, fg, bg, aspect=aspect)
            if res is not None:
                return res
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    gnat.load_pattern_pbr = lfs_load_pattern_pbr
    gnat.load_library_pbr = lfs_load_library_pbr
    try:
        yield
    finally:
        paint_mod.motif = orig_motif
        gnat.load_pattern_pbr = orig_pat_loader
        gnat.load_library_pbr = orig_lib_loader
        if hasattr(gnat, "_MOTIF_TO_PATTERN_REL"):
            gnat._MOTIF_TO_PATTERN_REL.clear()
            gnat._MOTIF_TO_PATTERN_REL.update(orig_motif_pats)


def merge_people_with_new_tiers(
    culture_id: str,
    new_tier_weights: Sequence[Tuple[str, float]],
    new_tier_labels: Dict[str, str],
    new_male_outfits: Dict[str, Dict[str, Any]],
    new_female_outfits: Dict[str, Dict[str, Any]],
    new_share_total: float = 0.12,
) -> Dict[str, Any]:
    """Load canonical `culture_id` from `godot/data/characters/peoples.json`, preserve 100% of existing
    tiers/outfits/fields, append new M+F tiers, place all `0.0`-share entries strictly LAST, and normalize
    positive shares to `1.000000`!"""
    peoples_raw = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    base_p = next((copy.deepcopy(p) for p in peoples_raw if p["id"] == culture_id), None)
    if base_p is None:
        raise KeyError(f"Culture '{culture_id}' not found in godot/data/characters/peoples.json")

    orig_tiers = base_p["tiers"]
    orig_ids = {t[0] for t in orig_tiers}
    for tid, _ in new_tier_weights:
        assert tid not in orig_ids, f"Collision with existing tier '{tid}' in {culture_id}!"
        assert tid in new_male_outfits and tid in new_female_outfits, f"Missing M/F outfit for '{tid}'"

    pos_existing = [[str(tid), float(w)] for tid, w in orig_tiers if float(w) > 0.0]
    zero_existing = [[str(tid), 0.0] for tid, w in orig_tiers if float(w) == 0.0]
    pos_new_raw = [[str(tid), float(w)] for tid, w in new_tier_weights if float(w) > 0.0]
    zero_new = [[str(tid), 0.0] for tid, w in new_tier_weights if float(w) == 0.0]

    old_sum = sum(w for _, w in pos_existing)
    new_raw_sum = sum(w for _, w in pos_new_raw)
    assert old_sum > 0.0 and new_raw_sum > 0.0

    keep_frac = 1.0 - float(new_share_total)
    merged_pos: List[List[Any]] = []
    for tid, w in pos_existing:
        merged_pos.append([tid, round((w / old_sum) * keep_frac, 6)])
    for tid, w in pos_new_raw:
        merged_pos.append([tid, round((w / new_raw_sum) * float(new_share_total), 6)])

    # Exact 6-decimal closure on largest tier so sum(positive shares) == 1.000000
    max_idx = max(range(len(merged_pos)), key=lambda idx: merged_pos[idx][1])
    diff = round(1.0 - sum(x[1] for x in merged_pos), 6)
    merged_pos[max_idx][1] = round(merged_pos[max_idx][1] + diff, 6)

    final_tiers = merged_pos + zero_existing + zero_new
    pos_check = round(sum(float(w) for _, w in final_tiers if float(w) > 0.0), 6)
    assert abs(pos_check - 1.0) < 1e-9, f"{culture_id}: positive shares sum to {pos_check} != 1.000000"

    # Verify all 0.0 entries sit strictly LAST
    seen_zero = False
    for tid, w in final_tiers:
        if float(w) == 0.0:
            seen_zero = True
        elif seen_zero:
            raise AssertionError(f"{culture_id}: positive tier '{tid}' appears after a 0.0 tier!")

    base_p["tiers"] = final_tiers
    base_p.setdefault("tier_labels", {}).update(new_tier_labels)
    base_p["outfits"]["male"].update(new_male_outfits)
    base_p["outfits"]["female"].update(new_female_outfits)
    base_p["godot_native"] = True
    return base_p


def verify_props_and_outfits(
    culture_id: str,
    people_entry: Dict[str, Any],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
    required_prop_ids: Sequence[str],
) -> None:
    """Verify every new item & hold prop ID against `props.json` (`R` vs `L`, solo bow/trigger rifle)."""
    props_all = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}
    nat_p_file = GODOT_CHAR_DIR / "godot_native_props.json"
    if nat_p_file.exists():
        for p in json.loads(nat_p_file.read_text(encoding="utf-8")).get("props", []):
            props_all[p["id"]] = p

    core_m = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_male" / "kit.json").read_text(encoding="utf-8"))["items"]}
    core_f = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_female" / "kit.json").read_text(encoding="utf-8"))["items"]}
    for it in male_items:
        core_m[it["id"]] = it["slot"]
    for it in female_items:
        core_f[it["id"]] = it["slot"]

    orig_tier_ids = {
        t[0]
        for p in json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
        if p["id"] == culture_id
        for t in p["tiers"]
    }
    equipped_m = set()
    equipped_f = set()
    for sex_key, slot_map, eq_set in (("male", core_m, equipped_m), ("female", core_f, equipped_f)):
        outfits = people_entry["outfits"][sex_key]
        for tid, _ in people_entry["tiers"]:
            assert tid in outfits, f"{culture_id}.{sex_key}: missing tier '{tid}'"
            o = outfits[tid]
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = o.get(sl)
                if gid is not None:
                    assert gid in slot_map and slot_map[gid] == sl, f"{culture_id}.{sex_key}.{tid}.{sl} invalid gid '{gid}'"
            hold = o.get("hold") or {}
            for hk in ("R", "L"):
                pid = hold.get(hk)
                if pid is not None:
                    assert pid in props_all, f"{culture_id}.{sex_key}.{tid}.hold.{hk}: unknown prop '{pid}'"
                    p_hand = props_all[pid].get("hand")
                    if tid not in orig_tier_ids:
                        assert p_hand == hk, f"{culture_id}.{sex_key}.{tid}: prop '{pid}' has hand='{p_hand}' but placed in '{hk}'!"
                    eq_set.add(pid)
            if tid not in orig_tier_ids and "L" in hold and props_all[hold["L"]].get("kind") == "bow":
                assert "R" not in hold, f"{culture_id}.{sex_key}.{tid}: bow '{hold['L']}' must not carry an R weapon!"

    for req_p in required_prop_ids:
        assert req_p in equipped_m and req_p in equipped_f, (
            f"{culture_id}: required prop '{req_p}' not equipped on both M & F! (M={req_p in equipped_m}, F={req_p in equipped_f})"
        )


# ===========================================================================================================
# GEOMETRY & LAYER-SEPARATION PRIMITIVES
# ===========================================================================================================

def capped_tube(name: str, path: Sequence[Any], r0: float, r1: float, paint: Any, n: int = 10, rigid_joint: Optional[str] = None) -> Part:
    pts = np.asarray(path, dtype=np.float64)
    d0 = pts[1] - pts[0]
    d0 /= max(float(np.linalg.norm(d0)), 1e-9)
    d1 = pts[-1] - pts[-2]
    d1 /= max(float(np.linalg.norm(d1)), 1e-9)
    body_part = horn(name, pts, float(r0), float(r1), paint, n=n, rows=max(5, len(pts) * 2), rigid_joint=rigid_joint)
    Qb = body_part.P
    c_top = pts[0] - d0 * (r0 * 0.06)
    c_bot = pts[-1] + d1 * (r1 * 0.06)
    Qc = np.concatenate([
        [c_top + (Qb[0] - pts[0]) * 0.02, c_top + (Qb[0] - pts[0]) * 0.94],
        Qb,
        [c_bot + (Qb[-1] - pts[-1]) * 0.94, c_bot + (Qb[-1] - pts[-1]) * 0.02],
    ], axis=0)
    return Part(name, Qc, True, ["body"] * len(Qc), paint, rigid_joint=rigid_joint)


def anchor_on_part(host_part: Any, target_pt: Any, sink: float = 0.002) -> Tuple[np.ndarray, np.ndarray]:
    if isinstance(host_part, (list, tuple)):
        P_flat = np.vstack([hp.P.reshape(-1, 3) for hp in host_part if hp is not None and getattr(hp, "P", None) is not None])
    else:
        P_flat = host_part.P.reshape(-1, 3)
    tgt = np.asarray(target_pt, dtype=np.float64)
    idx = int(np.argmin(np.linalg.norm(P_flat - tgt[None, :], axis=1)))
    p = P_flat[idx].copy()
    c_ref = spine_at(min(max(float(p[2]), core.CROTCH), core.TOP)) if p[2] < core.NECK[2] + 0.02 else core.HEAD
    nrm = np.array([p[0] - c_ref[0], p[1] - c_ref[1], 0.0], dtype=np.float64)
    L_n = float(np.linalg.norm(nrm))
    nrm = (nrm / L_n) if L_n > 1e-5 else FRONT.copy()
    return p - nrm * float(sink), nrm


def dense_surface_pts(host_parts: Any) -> Optional[np.ndarray]:
    if host_parts is None:
        return None
    if not isinstance(host_parts, (list, tuple)):
        host_parts = [host_parts]
    chunks = []
    for hp in host_parts:
        if isinstance(hp, (list, tuple)):
            sub = dense_surface_pts(hp)
            if sub is not None:
                chunks.append(sub)
            continue
        if hp is None or getattr(hp, "P", None) is None or hp.P.ndim != 3:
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


def bare_trunk_surface_pts() -> np.ndarray:
    CO, TRIS = core.CO, core.BT
    v_mask = (~core.ARM) & (CO[:, 2] >= core.WAIST - 0.12) & (CO[:, 2] <= core.TOP + 0.05) & (np.abs(CO[:, 0]) <= 0.24)
    t_mask = v_mask[TRIS].all(axis=1)
    if not t_mask.any():
        return CO[v_mask]
    sub_t = TRIS[t_mask]
    va, vb, vc = CO[sub_t[:, 0]], CO[sub_t[:, 1]], CO[sub_t[:, 2]]
    return np.vstack([CO[v_mask], (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])


def pre_expand_trunk_for_sleeves(trunk_pt: Part, slv_parts: Sequence[Part]) -> None:
    """Pre-apply `assemble_garment`'s sleeve-root armscye expansion BEFORE conforming gorgets/sashes/belts."""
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


def tapered_sleeves(gid: str, paint: Any, end: str = "wrist", ease: float = 0.014, ease_end: float = 0.0078) -> List[Part]:
    """24-col tapered sleeves (`ease_end=0.0078` tucks cleanly under +14..15 mm vambraces/cuffs)."""
    out = []
    for s in (L, R):
        a_j, e_j, h_j = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        if end == "elbow":
            path = [a_j, a_j + (e_j - a_j) * 0.84]
        elif end == "wrist":
            path = [a_j, e_j, e_j + (h_j - e_j) * 0.86]
        else:
            path = [a_j, a_j + (e_j - a_j) * float(end)]
        out.append(
            limb_tube(
                f"{gid}_sleeve_{s[0]}", None, None, ease, paint, n=24, rows=11 if end == "wrist" else 9,
                ease_end=ease_end, start_back=0.052, path=path, bvh=core.BVH_A, rmax=0.130, role="sleeve", side=s[0],
            )
        )
    return out


def proud_collar_shawl(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.094, clearance: float = 0.0102) -> Part:
    """54-col proud shoulder collar/yoke (`role='band'`, `.no_conform=True`, medial to acromion)."""
    sh = collar_disc(name, min(float(width), 0.125), paint, drop=min(float(drop), 0.102), rows=10, n=54, scallop=0.025, ease=0.023)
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
                        sh.P[r_i, c_i, 2] = max(pz, (core.TOP + 0.12 - float(hd)) + 0.023)

    chunks = [bare_trunk_surface_pts()]
    hp_pts = dense_surface_pts(host_parts)
    if hp_pts is not None and len(hp_pts):
        chunks.append(hp_pts[np.abs(hp_pts[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.035])
    surf = np.vstack(chunks)
    tree = cKDTree(surf)
    for r_i in range(R_s):
        bolster = 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
        clr = float(clearance) + bolster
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
    sh.role = "band"
    sh.no_conform = True
    return sh


def proud_sash_baldric(name: str, paint: Any, host_parts: Any = None, width: float = 0.068, high: float = math.pi * 0.45) -> Part:
    """68-col proud diagonal baldric/sash (`role='band'`, `.no_conform=True`)."""
    s = band(name, core.WAIST - 0.016, core.SHOULDER + 0.015, width, 0.030, paint, high=high, rows=9, n=68)
    body_pts = bare_trunk_surface_pts()
    body_tree = cKDTree(body_pts)
    hp_pts = dense_surface_pts(host_parts) if host_parts else None
    if hp_pts is not None and len(hp_pts):
        hp_pts = hp_pts[np.abs(hp_pts[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.035]
    hp_tree = cKDTree(hp_pts) if (hp_pts is not None and len(hp_pts) >= 16) else None

    x_sh_lim = min(0.104, abs(float(J("LeftArm")[0])) - 0.042)
    x_wa_lim = min(0.142, abs(float(J("LeftArm")[0])) - 0.008)
    R_s, C_s = s.P.shape[:2]
    for r_i in range(R_s):
        bolster = 0.0022 * math.sin(math.pi * r_i / max(R_s - 1, 1))
        for c_i in range(C_s):
            px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
            u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
            x_lim = (1.0 - u_sh) * x_wa_lim + u_sh * x_sh_lim
            if abs(px) > x_lim:
                px = math.copysign(x_lim, px)
                s.P[r_i, c_i, 0] = px
            if pz >= core.SHOULDER - 0.040 and abs(px) >= 0.048:
                hd_sh = first_hit(np.array([px, py, core.TOP + 0.14]), np.array([0.0, 0.0, -1.0]), maxd=0.34, bvh=core.BVH_T)
                if hd_sh is not None:
                    pz = max(pz, (core.TOP + 0.14 - float(hd_sh)) + 0.0195 + bolster)
                    s.P[r_i, c_i, 2] = pz
            c2 = spine_at(min(pz, core.TOP))[:2]
            c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.020)], dtype=np.float64)
            v_out = s.P[r_i, c_i] - c_ref
            L_out = float(np.linalg.norm(v_out))
            if L_out > 1e-6:
                u_out = v_out / L_out
                h_ray = first_hit(c_ref, u_out, bvh=core.BVH_T)
                proj_sk = float(h_ray) if (h_ray is not None and h_ray < 0.26) else 0.0
                d_b, i_b = body_tree.query(s.P[r_i, c_i], k=min(40, len(body_pts)))
                nb_b = body_pts[np.atleast_1d(i_b)[np.atleast_1d(d_b) <= 0.085]]
                if len(nb_b):
                    nb_v = nb_b - c_ref[None, :]
                    nb_L = np.linalg.norm(nb_v, axis=1)
                    ok_b = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                    if ok_b.any():
                        proj_sk = max(proj_sk, float((nb_v[ok_b] @ u_out).max()))
                req_L = (proj_sk + 0.0195 + bolster) if proj_sk > 0.02 else L_out
                if hp_tree is not None:
                    d_h, i_h = hp_tree.query(s.P[r_i, c_i], k=min(48, len(hp_pts)))
                    nb_h = hp_pts[np.atleast_1d(i_h)[np.atleast_1d(d_h) <= 0.085]]
                    if len(nb_h):
                        nh_v = nb_h - c_ref[None, :]
                        nh_L = np.linalg.norm(nh_v, axis=1)
                        ok_h = ((nh_v @ u_out) / np.maximum(nh_L, 1e-6)) >= math.cos(0.40)
                        if ok_h.any():
                            req_L = max(req_L, float((nh_v[ok_h] @ u_out).max()) + 0.0098 + bolster)
                if req_L > 0.02:
                    s.P[r_i, c_i] = c_ref + u_out * req_L
    s.role = "band"
    s.no_conform = True
    return s


def proud_waist_belt(name: str, z_bot: float, z_top: float, paint: Any, host_parts: Any = None, sacral_arch: float = 0.0) -> Part:
    """56-col proud waist belt/girdle (`role='band'`, `.no_conform=True`, `z_top >= WAIST + 0.020`)."""
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.032, paint, n=56, rows=7, hull_from=z0, role="band")
    surf = dense_surface_pts(host_parts) if host_parts else None
    bare = bare_trunk_surface_pts()
    R_b, C_b = b_pt.P.shape[:2]
    angs_b = np.linspace(0.0, 2.0 * math.pi, C_b, endpoint=False)
    for r_i in range(R_b):
        v_r = r_i / float(max(R_b - 1, 1))
        pz_base = z0 + (z1 - z0) * v_r
        bolster = 0.0022 * math.sin(math.pi * v_r)
        for c_i, an in enumerate(angs_b):
            back_arch = float(sacral_arch) * (v_r ** 1.3) * (max(0.0, math.cos(an)) ** 3.2)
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
            r_skin_max = float(h_sk)
            bm = np.abs(bare[:, 2] - pz) <= 0.020
            if bm.any():
                bv = bare[bm][:, :2] - c2[None, :]
                br = np.hypot(bv[:, 0], bv[:, 1])
                bsec = (bv @ u_dir) / np.maximum(br, 1e-6) >= math.cos(0.28)
                if bsec.any():
                    r_skin_max = max(r_skin_max, float(br[bsec].max()))
            r_req = r_skin_max + 0.019 + bolster
            if surf is not None and len(surf) >= 16:
                z_m = np.abs(surf[:, 2] - pz) <= 0.024
                if z_m.any():
                    tv = surf[z_m]
                    tv_d = tv[:, :2] - c2[None, :]
                    tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                    sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.30)
                    if sec.any():
                        r_req = max(r_req, float(tv_r[sec].max()) + 0.0090 + bolster)
            b_pt.P[r_i, c_i, 0] = c2[0] + u_dir[0] * r_req
            b_pt.P[r_i, c_i, 1] = c2[1] + u_dir[1] * r_req
    b_pt.role = "band"
    b_pt.no_conform = True
    return b_pt


def dorsal_pack_pad(
    gid: str,
    torso_ent: Optional[Dict[str, Any]],
    paint: Any,
    w_pad: float = 0.16,
    h_pad: float = 0.18,
    z_center: Optional[float] = None,
    gap: float = 0.0048,
    thick: float = 0.026,
) -> Tuple[Part, np.ndarray]:
    """Two-surface contoured Spine2 dorsal mounting pad reading `GODOT_CHAR_DIR / torso_ent['glb']`."""
    zc = float(z_center) if z_center is not None else (core.CHEST + 0.015)
    c_sp = spine_at(zc)
    hw, hh = 0.5 * float(w_pad), 0.5 * float(h_pad)

    ref_chunks = [core.CO[(~core.ARM) & (core.CO[:, 1] > 0.01) & (np.abs(core.CO[:, 0]) <= hw + 0.04) & (np.abs(core.CO[:, 2] - zc) <= hh + 0.04)]]
    if torso_ent is not None and "glb" in torso_ent:
        tglb = GODOT_CHAR_DIR / torso_ent["glb"]
        if tglb.exists():
            tj, tb = glbio.read_glb(tglb.read_bytes())
            pr_t = tj["meshes"][0]["primitives"][0]
            Pt = arms2.from_gl(glbio.accessor(tj, tb, pr_t["attributes"]["POSITION"]).astype(np.float64))
            Tt = glbio.accessor(tj, tb, pr_t["indices"]).reshape(-1, 3)
            va, vb, vc = Pt[Tt[:, 0]], Pt[Tt[:, 1]], Pt[Tt[:, 2]]
            T_sub = np.vstack([Pt, (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])
            T_bk = T_sub[(T_sub[:, 1] > 0.01) & (np.abs(T_sub[:, 0]) <= hw + 0.04) & (np.abs(T_sub[:, 2] - zc) <= hh + 0.04)]
            if len(T_bk):
                ref_chunks.append(T_bk)
    ref_pts = np.vstack(ref_chunks)

    def _y_back_at(qx: float, qz: float) -> float:
        near = ref_pts[(np.abs(ref_pts[:, 0] - qx) <= 0.026) & (np.abs(ref_pts[:, 2] - qz) <= 0.026)]
        if len(near):
            return float(near[:, 1].max())
        near2 = ref_pts[(np.abs(ref_pts[:, 0] - qx) <= 0.048) & (np.abs(ref_pts[:, 2] - qz) <= 0.048)]
        if len(near2):
            return float(near2[:, 1].max())
        h_b = first_hit(spine_at(qz), BACK_DIR, bvh=core.BVH_T) or 0.11
        return float(spine_at(qz)[1]) + float(h_b) + 0.024

    rows_p, cols_p = 12, 20
    angs = np.linspace(0.0, 2.0 * math.pi, cols_p, endpoint=False)
    Q = np.zeros((rows_p, cols_p, 3), dtype=np.float64)
    for i in range(rows_p):
        v = i / float(rows_p - 1)
        z_i = (zc + hh) - 2.0 * hh * v
        taper = 0.24 if i in (0, rows_p - 1) else (0.78 if i in (1, rows_p - 2) else 1.0)
        for j, an in enumerate(angs):
            px = float(c_sp[0]) + math.cos(an) * hw * taper
            yb = _y_back_at(px, z_i)
            u_depth = 0.5 * (1.0 + math.sin(an))
            py = yb + float(gap) + float(thick) * taper * u_depth
            Q[i, j] = [px, py, z_i]

    pad = Part(f"{gid}_dorsal_pad", Q, True, ["body"] * rows_p, paint, rigid_joint="Spine2", role="drape")
    pad.no_conform = True
    outer_center = np.array([float(c_sp[0]), _y_back_at(float(c_sp[0]), zc) + float(gap) + float(thick), zc], dtype=np.float64)
    return pad, outer_center


def dorsal_cloth_cape(
    gid: str,
    torso_ent: Optional[Dict[str, Any]],
    paint_cape: Any,
    z_hem: Optional[float] = None,
    *,
    under_ents: Optional[Sequence[Dict[str, Any]]] = None,
    natural_drape: bool = False,
) -> List[Part]:
    """Scapula-clear monotonic posterior cloth cape (`slot='back'`, `<36mm` Gate 5B, Gate 5D clean)."""
    zb = float(z_hem) if z_hem is not None else (core.KNEE + 0.05)
    pt = cape(f"{gid}_cape", zb, paint_cape, ease=0.024, flare=0.11, rows=28, n=38, stiff=0.88, back_push=0.0)
    R_p, C_p = pt.P.shape[:2]
    z_sh_lo = core.SHOULDER - 0.180
    z_cr = core.CROTCH

    if natural_drape:
        # Optional natural vertical drape & full-height under-garment clearance (gated behind `natural_drape=True` so the
        # other ~70 callers of `dorsal_cloth_cape` keep their exact existing geometry):
        # 1. Resamples `R_p` to <= 34 rows so `KCharCape` (`kchar_cape.gd:110`, which rejects `vl.size() > 48`) simulates
        #    full-length capes as live 2D Verlet cloth sheets instead of leaving `52..56`-row grids frozen as boards.
        # 2. Clears both `torso_ent` and any `under_ents` (e.g. tassets / scale skirts) down the entire back.
        # 3. Anchors below-crotch flare to `y_at_cr` rather than cumulatively adding `0.088 * t_low` onto `pt.P[k - 1]`
        #    every row (which otherwise compounds to 1.5-1.6 m behind ankle-length cloaks).
        if R_p > 34:
            t_src = np.linspace(0.0, 1.0, R_p)
            t_dst = np.linspace(0.0, 1.0, 34)
            P_res = np.zeros((34, C_p, 3), dtype=pt.P.dtype)
            for cj in range(C_p):
                for ax_i in range(3):
                    P_res[:, cj, ax_i] = np.interp(t_dst, t_src, pt.P[:, cj, ax_i])
            pt.P = P_res
            if isinstance(getattr(pt, "groups", None), list) and len(pt.groups) == R_p:
                idx_g = np.clip(np.rint(t_dst * (R_p - 1)).astype(int), 0, R_p - 1)
                pt.groups = [pt.groups[int(ii)] for ii in idx_g]
            R_p = 34

        surf_chunks: List[np.ndarray] = []
        for ent_u in ([torso_ent] + list(under_ents or [])):
            if ent_u is None or "glb" not in ent_u:
                continue
            uglb = GODOT_CHAR_DIR / ent_u["glb"]
            if not uglb.exists():
                continue
            uj, ub = glbio.read_glb(uglb.read_bytes())
            pr_u = uj["meshes"][0]["primitives"][0]
            Pu = arms2.from_gl(glbio.accessor(uj, ub, pr_u["attributes"]["POSITION"]).astype(np.float64))
            Tu = glbio.accessor(uj, ub, pr_u["indices"]).reshape(-1, 3)
            va, vb, vc = Pu[Tu[:, 0]], Pu[Tu[:, 1]], Pu[Tu[:, 2]]
            u_surf = np.vstack([Pu, (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])
            rear_u = u_surf[u_surf[:, 1] > 0.020]
            if len(rear_u):
                surf_chunks.append(rear_u)

        if surf_chunks:
            tb_all = np.vstack(surf_chunks)
            tb_tree = cKDTree(tb_all[:, [0, 2]])
            extra_low = 0.010 if under_ents else 0.0
            for k in range(1, R_p):
                z_r = float(pt.P[k, :, 2].mean())
                w_top_keep = float(np.clip((core.SHOULDER - 0.014 - z_r) / 0.016, 0.0, 1.0))
                if w_top_keep <= 0.02:
                    continue
                y_row = pt.P[k, :, 1].copy()
                y_req_floor = pt.P[k, :, 1].copy()
                for j in range(C_p):
                    px, py, pz = float(pt.P[k, j, 0]), float(pt.P[k, j, 1]), float(pt.P[k, j, 2])
                    d_n, i_n = tb_tree.query([px, pz], k=min(32, len(tb_all)))
                    near_idx = np.atleast_1d(i_n)[np.atleast_1d(d_n) <= 0.040]
                    if len(near_idx):
                        pad_y = 0.011 + (0.016 + extra_low) * min(1.0, max(0.0, (core.SHOULDER - 0.040 - pz) / 0.42))
                        y_tb = float(np.percentile(tb_all[near_idx, 1], 97)) + pad_y
                        y_target = (1.0 - w_top_keep) * py + w_top_keep * y_tb
                        if y_target > y_row[j]:
                            y_row[j] = y_target
                            y_req_floor[j] = y_target - 0.002
                if C_p >= 6:
                    for _ in range(2):
                        y_sm = y_row.copy()
                        y_sm[1:-1] = 0.60 * y_row[1:-1] + 0.20 * (y_row[:-2] + y_row[2:])
                        y_row = np.maximum(y_sm, y_req_floor)
                pt.P[k, :, 1] = y_row

        for k in range(2, R_p):
            z_r = float(pt.P[k, :, 2].mean())
            if z_sh_lo < z_r <= core.SHOULDER - 0.040:
                dz_k = max(0.015, float(pt.P[k - 1, :, 2].mean()) - z_r)
                mid_step = 0.145 * dz_k
                for j in range(C_p):
                    ax = abs(float(pt.P[k, j, 0]))
                    max_in = mid_step if ax <= 0.082 else (mid_step + 0.012 * min(1.0, (ax - 0.082) / 0.040))
                    if pt.P[k, j, 1] < pt.P[k - 1, j, 1] - max_in:
                        pt.P[k, j, 1] = pt.P[k - 1, j, 1] - max_in

        glute_m = (np.abs(core.CO[:, 0]) <= 0.14) & (np.abs(core.CO[:, 2] - z_cr) <= 0.045) & (core.CO[:, 1] > 0.04)
        y_glute = float(core.CO[glute_m, 1].max()) if glute_m.any() else 0.140
        y_target_cr = y_glute + 0.032
        k_anchor = 0
        for k in range(R_p):
            if float(pt.P[k, :, 2].mean()) >= z_sh_lo:
                k_anchor = k
        y_anchor = pt.P[k_anchor, :, 1].copy()
        z_anchor = float(pt.P[k_anchor, :, 2].mean())
        y_at_cr = np.maximum(y_anchor, y_target_cr)

        for k in range(k_anchor + 1, R_p):
            z_r = float(pt.P[k, :, 2].mean())
            if z_r >= z_cr:
                t_mid = float(np.clip((z_anchor - z_r) / max(z_anchor - z_cr, 1e-6), 0.0, 1.0))
                y_ramp = y_anchor + np.maximum(0.016, y_target_cr - y_anchor) * (t_mid ** 1.05)
                pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_ramp)
                y_at_cr = np.maximum(pt.P[k, :, 1], y_target_cr)
            else:
                t_low = min(1.0, (z_cr - z_r) / 0.65)
                pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_at_cr + 0.022 * t_low)
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], pt.P[k - 1, :, 1] + 0.0006)
    else:
        if torso_ent is not None and "glb" in torso_ent:
            tglb = GODOT_CHAR_DIR / torso_ent["glb"]
            if tglb.exists():
                tj, tb = glbio.read_glb(tglb.read_bytes())
                pr_t = tj["meshes"][0]["primitives"][0]
                Pt = arms2.from_gl(glbio.accessor(tj, tb, pr_t["attributes"]["POSITION"]).astype(np.float64))
                Tt = glbio.accessor(tj, tb, pr_t["indices"]).reshape(-1, 3)
                va, vb, vc = Pt[Tt[:, 0]], Pt[Tt[:, 1]], Pt[Tt[:, 2]]
                t_surf = np.vstack([Pt, (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])
                tb_pts = t_surf[(t_surf[:, 1] > 0.035) & (np.abs(t_surf[:, 0]) <= 0.155)]
                if len(tb_pts):
                    for k in range(R_p):
                        z_r = float(pt.P[k, :, 2].mean())
                        w_top_keep = float(np.clip((core.SHOULDER - 0.014 - z_r) / 0.014, 0.0, 1.0))
                        if w_top_keep > 0.02 and z_r >= z_sh_lo - 0.015:
                            w_lo = 1.0 if z_r >= z_sh_lo else max(0.0, (z_r - (z_sh_lo - 0.015)) / 0.015)
                            w_u = w_top_keep * w_lo
                            y_row = pt.P[k, :, 1].copy()
                            for j in range(C_p):
                                px, py, pz = float(pt.P[k, j, 0]), float(pt.P[k, j, 1]), float(pt.P[k, j, 2])
                                near_tb = tb_pts[(np.abs(tb_pts[:, 0] - px) <= 0.020) & (np.abs(tb_pts[:, 2] - pz) <= 0.016)]
                                if len(near_tb):
                                    y_tb = float(np.percentile(near_tb[:, 1], 95))
                                    y_row[j] = (1.0 - w_u) * py + w_u * (y_tb + 0.0085)
                            if C_p >= 6:
                                y_sm = y_row.copy()
                                y_sm[1:-1] = 0.60 * y_row[1:-1] + 0.20 * (y_row[:-2] + y_row[2:])
                                y_row = y_sm
                            pt.P[k, :, 1] = y_row

        for k in range(2, R_p):
            z_r = float(pt.P[k, :, 2].mean())
            if z_sh_lo < z_r <= core.SHOULDER - 0.040:
                dz_k = max(0.015, float(pt.P[k - 1, :, 2].mean()) - z_r)
                mid_step = 0.145 * dz_k
                for j in range(C_p):
                    ax = abs(float(pt.P[k, j, 0]))
                    max_in = mid_step if ax <= 0.082 else (mid_step + 0.012 * min(1.0, (ax - 0.082) / 0.040))
                    if pt.P[k, j, 1] < pt.P[k - 1, j, 1] - max_in:
                        pt.P[k, j, 1] = pt.P[k - 1, j, 1] - max_in

        glute_m = (np.abs(core.CO[:, 0]) <= 0.14) & (np.abs(core.CO[:, 2] - z_cr) <= 0.045) & (core.CO[:, 1] > 0.04)
        y_glute = float(core.CO[glute_m, 1].max()) if glute_m.any() else 0.140
        y_target_cr = y_glute + 0.086
        k_anchor = 0
        for k in range(R_p):
            if float(pt.P[k, :, 2].mean()) >= z_sh_lo:
                k_anchor = k
        y_anchor = pt.P[k_anchor, :, 1].copy()
        z_anchor = float(pt.P[k_anchor, :, 2].mean())

        for k in range(k_anchor + 1, R_p):
            z_r = float(pt.P[k, :, 2].mean())
            if z_r >= z_cr:
                t_mid = float(np.clip((z_anchor - z_r) / max(z_anchor - z_cr, 1e-6), 0.0, 1.0))
                y_ramp = y_anchor + np.maximum(0.032, y_target_cr - y_anchor) * (t_mid ** 1.08)
                pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_ramp)
            else:
                t_low = min(1.0, (z_cr - z_r) / 0.65)
                y_cr_row = np.maximum(pt.P[k - 1, :, 1], y_target_cr)
                pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_cr_row + 0.088 * t_low)
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], pt.P[k - 1, :, 1] + 0.0022)

    z_lim = float(core.J("Spine1")[2]) - 0.030
    r_spine = int(np.argmin(np.abs(pt.P[:, :, 2].mean(axis=1) - z_lim)))
    while r_spine < R_p - 3 and float(pt.P[r_spine, :, 2].max()) + 0.02 >= float(core.J("Spine1")[2]) - 1e-4:
        r_spine += 1
    pt.cloth = {"start": r_spine, "stiff": 0.88, "layer": 2}
    pt.no_conform = True
    return [pt]


def build_quiver_or_case_back(
    gid: str,
    torso_ent: Optional[Dict[str, Any]],
    pad_paint: Any,
    case_paint: Any,
    accent_paint: Any,
    fletch_paint: Optional[Any] = None,
    n_projectiles: int = 4,
    tilt_x: float = 0.11,
) -> List[Part]:
    """Two-surface dorsal pad + angled cylindrical quiver/scroll-case + optional projectile shafts."""
    pad, oc = dorsal_pack_pad(gid, torso_ent, pad_paint, w_pad=0.16, h_pad=0.19, z_center=core.CHEST + 0.012)
    p_bot = oc + np.array([-tilt_x * 0.55, 0.020, -0.14], dtype=np.float64)
    p_mid = oc + np.array([0.0, 0.024, 0.0], dtype=np.float64)
    p_top = oc + np.array([tilt_x * 0.75, 0.028, 0.15], dtype=np.float64)
    q_body = capped_tube(f"{gid}_case", [p_bot, p_mid, p_top], 0.036, 0.042, case_paint, n=14, rigid_joint="Spine2")
    q_body.no_conform = True
    rim_lo = p_top - (p_top - p_bot) * 0.14
    q_rim = capped_tube(f"{gid}_rim", [rim_lo, p_top + (p_top - p_bot) * 0.02], 0.045, 0.046, accent_paint, n=14, rigid_joint="Spine2")
    q_rim.no_conform = True
    parts: List[Part] = [pad, q_body, q_rim]
    if fletch_paint is not None and n_projectiles > 0:
        axis = p_top - p_bot
        axis /= max(float(np.linalg.norm(axis)), 1e-9)
        for k in range(n_projectiles):
            ang = 2.0 * math.pi * k / float(n_projectiles)
            off = np.array([0.016 * math.cos(ang), 0.012 * math.sin(ang), 0.0], dtype=np.float64)
            s0 = p_top - axis * 0.03 + off
            s1 = p_top + axis * 0.13 + off
            sh = capped_tube(f"{gid}_proj_{k}", [s0, s1], 0.0055, 0.0085, fletch_paint, n=8, rigid_joint="Spine2")
            sh.no_conform = True
            parts.append(sh)
    return parts


def tucked_trousers_and_boots(
    gid_legs: str,
    gid_feet: str,
    paint_legs: Any,
    paint_vamp: Any,
    paint_shaft: Any,
    paint_cuff: Any = None,
    bag: float = 0.010,
    boot_top: float = 0.40,
) -> Tuple[List[Part], List[Part]]:
    """Matched `Gate 7`/`7B` trousers (`ease_end=0.0076`) + boots (`ease_top=0.0095`)."""
    tr_parts = list(trousers(gid_legs, paint_legs, ease=0.012, ease_end=0.0076, bag=bag, cuff=core.ANKLE + 0.024))
    bt_parts = list(boots(gid_feet, paint_vamp, paint_shaft, top=boot_top, cuff_paint=paint_cuff or paint_vamp, ease_top=0.0095))
    return tr_parts, bt_parts
