"""Godot-Native NW Tarn-Crag Sasquatch Wardrobe Kit (`sasquatch_native.py`).

Builds the complete 100% Godot-native v2 `sasquatch` (`NW Tarn-Crag Sasquatch`) cultural kit directly into
`godot/data/characters/`:
  - 8 symmetric M+F tiers x 5 worn slots (`head`, `torso`, `gloves`, `legs`, `back`, with `"feet": None`!)
    = 80 rigged 1K PBR + `UV2` beveled garments (`40` `mpfb_male` + `40` `mpfb_female` `sqn_{m,f}_*.{glb,gshapes.bin}`)
  - Isolated culture manifest (`godot/tools/godot_native_garments/out/sasquatch_manifest.json`)

Lore & Design (`LORE.md` §6.18, Ruling #61):
  - Isolationist giant-stature (`scale: 1.35`) furred hominids (`coat: "pelt"`) of the high NW Outer Wall tarn-crags
    above Leng & Skywatch who barter winter-shed `qiviut`, placer copper/gold nuggets, birch-tar pitch, and
    Silent-Moot white truce-quartz.
  - STRICT FUR & BARE-FEET LAWS:
      * `"coat": "pelt"` and `"feet": None` preserved on every tier (bare snow-adapted plantigrade feet).
      * Every `torso` sets `open_torso=True` and strips `'Human.nipple'` from `hide_parts`, keeping chest and
        abdomen open so their 24-layer shaggy `pelt` fur coat renders proudly!
      * Every `head` piece is a snug brow band (`covers_hair=False`, `f = 0.66..0.74`, `ease = 0.004`, `< 12 mm`
        skull clearance) preserving their cranial mane.
  - Zero files touched in `core/charactermodels/`.

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/sasquatch_native.py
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
from garments.core import Part, J, L, R, set_body, spine_at, first_hit
from garments.paint import P, B, PN, C, WOOL, leathery
from garments.types.torso import torso_tube, collar_disc, band
from garments.types.limbs import sleeve, trousers
from garments.types.headgear import head_landmarks_exact, head_rings, horn
from garments.types.accoutrements import blob, tube as _acc_tube, rosette


BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

# ===========================================================================================================
# 1. SASQUATCH TARN-CLANS (`sasquatch`) PALETTE & PATTERN BINDINGS
# ===========================================================================================================
SQN_PALETTE_HEX: Dict[str, str] = {
    "sqn_muskox_dark":   "#2a211b",
    "sqn_caribou_hide":  "#6c503a",
    "sqn_tarn_leather":  "#825d42",
    "sqn_qiviut_cream":  "#e6ddc9",
    "sqn_qiviut_oat":    "#c9bda4",
    "sqn_birch_pitch":   "#211f1e",
    "sqn_larch_wood":    "#8f6741",
    "sqn_cedar_bark":    "#754d32",
    "sqn_antler_ivory":  "#ebe4d3",
    "sqn_amber_resin":   "#d88424",
    "sqn_truce_quartz":  "#f2f5f7",
    "sqn_wallhemp":      "#aa9876",
    "sqn_placer_copper": "#b67446",
}

SQN_PATTERNS: Dict[str, str] = {
    "sqn_amur_mosaic":     "khaayken/amur-scroll-fur-mosaic",
    "sqn_fur_mosaic":      "khaayken/fur-mosaic",
    "sqn_engraved_antler": "khaayken/engraved-antler",
    "sqn_serge_carving":   "khaayken/serge-carving",
    "sqn_basket_coil":     "common/basket-coil",
    "sqn_rawhide":         "common/rawhide",
}
_SQN_MOTIF_CACHE: Dict[str, np.ndarray] = {}


def _lfs_real(p: Path) -> Optional[Path]:
    if not p.exists():
        return None
    rp = paint_mod._resolve_lfs(p)
    if rp.is_file() and rp.stat().st_size >= 512:
        return rp
    return None


def verify_sqn_patterns() -> None:
    for k, rel in SQN_PATTERNS.items():
        rp = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if rp is None or rp.stat().st_size < 2048:
            raise FileNotFoundError(f"Missing/unpulled Sasquatch pattern sheet for {k}: {PATTERNS_ROOT / rel}")


def _sample_sqn_motif(key: str, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0, blend: float = 0.28) -> np.ndarray:
    if key not in _SQN_MOTIF_CACHE:
        rel = SQN_PATTERNS[key]
        ap = _lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or _lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None
        px = np.asarray(Image.open(ap).convert("RGB"), dtype=np.float32) / 255.0
        _SQN_MOTIF_CACHE[key] = np.power(np.clip(px, 0.0, 1.0), 2.2)
    src = _SQN_MOTIF_CACHE[key]
    H, W = max(int(h), 1), max(int(w), 1)
    sh, sw = src.shape[:2]
    rx = max(1.0, round(max(aspect, 0.5) * 1.4))
    ry = max(1.0, round(1.4 / max(aspect, 0.5)))
    yy = ((np.linspace(0.0, ry, H, endpoint=False) % 1.0) * sh).astype(int) % sh
    xx = ((np.linspace(0.0, rx, W, endpoint=False) % 1.0) * sw).astype(int) % sw
    samp = src[np.ix_(yy, xx)].astype(np.float64)
    lum = 0.299 * samp[..., 0] + 0.587 * samp[..., 1] + 0.114 * samp[..., 2]
    p10, p90 = float(np.percentile(lum, 10)), float(np.percentile(lum, 90))
    t = np.clip((lum - p10) / max(p90 - p10, 0.06), 0.0, 1.0)[..., None]
    pal = np.asarray(bg)[None, None, :] * (1.0 - t) + np.asarray(fg)[None, None, :] * t
    return np.clip((1.0 - blend) * samp + blend * pal, 0.0, 1.0)


@contextmanager
def sqn_motif_scope():
    verify_sqn_patterns()
    register_palette(SQN_PALETTE_HEX)
    orig_motif = paint_mod.motif

    def _wrapped(style, w, h, fg, bg, aspect=1.0):
        base = style.split(":")[0] if isinstance(style, str) else ""
        if base in SQN_PATTERNS:
            return _sample_sqn_motif(base, w, h, fg, bg, aspect=aspect)
        return orig_motif(style, w, h, fg, bg, aspect=aspect)

    paint_mod.motif = _wrapped
    try:
        yield
    finally:
        paint_mod.motif = orig_motif


# ===========================================================================================================
# 2. PELT-CLEAR GEOMETRY HELPERS (`open_torso=True`, `covers_hair=False`, `feet=None`)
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


def _bare_trunk_surface_pts() -> np.ndarray:
    CO = core.CO
    TRIS = core.BT
    v_mask = (CO[:, 2] >= core.WAIST - 0.12) & (CO[:, 2] <= core.TOP + 0.05) & (np.abs(CO[:, 0]) <= 0.25)
    t_mask = v_mask[TRIS].all(axis=1)
    if not t_mask.any():
        return CO[v_mask]
    sub_t = TRIS[t_mask]
    va, vb, vc = CO[sub_t[:, 0]], CO[sub_t[:, 1]], CO[sub_t[:, 2]]
    return np.vstack([
        CO[v_mask],
        (va + vb + vc) / 3.0,
        0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va),
    ])


def _dense_surface_pts(host_parts: Any) -> np.ndarray:
    chunks = [_bare_trunk_surface_pts()]
    for hp in _flat([host_parts]):
        if getattr(hp, "P", None) is None or hp.P.ndim != 3:
            continue
        Pg = hp.P
        Pw = np.concatenate([Pg, Pg[:, :1]], axis=1) if getattr(hp, "closed", False) else Pg
        chunks.append(Pg.reshape(-1, 3))
        if Pw.shape[1] >= 2:
            chunks.append((0.5 * (Pw[:, :-1] + Pw[:, 1:])).reshape(-1, 3))
        if Pw.shape[0] >= 2:
            Pr = 0.5 * (Pw[:-1] + Pw[1:])
            chunks.append(Pr[:, :-1].reshape(-1, 3) if getattr(hp, "closed", False) else Pr.reshape(-1, 3))
    return np.vstack(chunks)


def _sqn_brow_band(
    gid: str,
    band_paint: Any,
    f0: float = 0.67,
    f1: float = 0.73,
    token_paint: Any = None,
    side_antlers: bool = False,
    branched_crown: bool = False,
) -> List[Part]:
    """Gate 2D safe (`< 12.0 mm` skull clearance, `covers_hair=False`) Sasquatch brow band + antler tines/tokens."""
    hb = head_rings(f"{gid}_band", float(f0), float(f1), 0.004, band_paint, n=38, rows=5)
    parts: List[Part] = [hb]
    a_h, b_h, up_h, bk_h, lf_h, _, _, _, _, _ = head_landmarks_exact()
    fwd_h = -bk_h
    c_mid = a_h + (b_h - a_h) * (0.5 * (f0 + f1))
    hb_pts = hb.P.reshape(-1, 3)
    if token_paint is not None:
        idx = int(np.argmin(np.linalg.norm(hb_pts - (c_mid + fwd_h * 0.11), axis=1)))
        p_f = hb_pts[idx]
        n_f = p_f - c_mid
        n_f /= max(float(np.linalg.norm(n_f)), 1e-6)
        parts.append(rosette(f"{gid}_token", p_f + n_f * 0.0025, n_f, up_h, 0.015, token_paint,
                             n=12, thick=0.009, rigid_joint="Head"))
    if side_antlers or branched_crown:
        for sgn, tag in ((-1.0, "R"), (1.0, "L")):
            t_dir = fwd_h * 0.55 + lf_h * (0.83 * sgn)
            idx_s = int(np.argmin(np.linalg.norm(hb_pts - (c_mid + t_dir * 0.11), axis=1)))
            p_s = hb_pts[idx_s]
            main_tine = horn(
                f"{gid}_tine_{tag}",
                [p_s - t_dir * 0.003, p_s + t_dir * 0.024 + up_h * 0.030, p_s + t_dir * 0.034 + up_h * 0.068],
                0.010, 0.003, token_paint or band_paint, n=8, rows=5, rigid_joint="Head",
            )
            parts.append(main_tine)
            if branched_crown:
                p_fork = p_s + t_dir * 0.020 + up_h * 0.026
                parts.append(horn(
                    f"{gid}_browtine_{tag}",
                    [p_fork - t_dir * 0.004, p_fork + fwd_h * 0.026 + up_h * 0.034],
                    0.007, 0.0025, token_paint or band_paint, n=8, rows=5, rigid_joint="Head",
                ))
    return parts


def _sqn_diagonal_strap(name: str, paint: Any, host_parts: Any, flip_side: bool = False, width: float = 0.058, clearance: float = 0.0115) -> Part:
    """64-col diagonal hide/wallhemp harness strap conformed proudly over bare furred chest & back (`open_torso=True`)."""
    s = band(name, core.WAIST - 0.022, core.SHOULDER + 0.012, width, 0.026, paint,
             high=math.pi * 0.45, rows=7, n=64)
    if flip_side:
        s.P[..., 0] *= -1.0
        s.P = s.P[:, ::-1, :]
    surf = _dense_surface_pts(host_parts)
    surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.035]
    tree = cKDTree(surf)
    R_s, C_s = s.P.shape[:2]
    for r_i in range(R_s):
        clr = clearance + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
        for c_i in range(C_s):
            px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
            u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
            x_lim = (1.0 - u_sh) * 0.142 + u_sh * 0.102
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
                        s.P[r_i, c_i] = c_ref + u_out * (float((nb_v[ok] @ u_out).max()) + clr)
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


def _sqn_waist_cinch(name: str, z_bot: float, z_top: float, paint: Any, host_parts: Any, clearance: float = 0.0110) -> Part:
    z0, z1 = max(float(z_bot), float(z_top)), min(float(z_bot), float(z_top))
    b_pt = torso_tube(name, z0, z1, 0.026, paint, n=52, rows=7, hull_from=z0, role="band")
    surf = _dense_surface_pts(host_parts)
    R_b, C_b = b_pt.P.shape[:2]
    for r_i in range(R_b):
        pz = float(np.median(b_pt.P[r_i, :, 2]))
        b_pt.P[r_i, :, 2] = pz
        bolster = 0.0020 * math.sin(math.pi * r_i / max(R_b - 1, 1))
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


def _sqn_shoulder_drape(name: str, paint: Any, host_parts: Any, drop: float = 0.096, clearance: float = 0.0115) -> Part:
    """High-collar shoulder mantle leaving lower chest and belly fur pelt completely bare (`open_torso=True`)."""
    sh = collar_disc(name, 0.122, paint, drop=drop, rows=9, n=52, scallop=0.014, ease=0.022)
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
    surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.040]
    tree = cKDTree(surf)
    for r_i in range(R_s):
        clr = clearance + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            c2 = spine_at(min(pz, core.TOP))[:2]
            c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.024)], dtype=np.float64)
            v_out = sh.P[r_i, c_i] - c_ref
            L_out = float(np.linalg.norm(v_out))
            if L_out > 1e-6:
                u_out = v_out / L_out
                d_nn, i_nn = tree.query(sh.P[r_i, c_i], k=min(48, len(surf)))
                nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.11]]
                if len(nb):
                    nb_v = nb - c_ref[None, :]
                    nb_L = np.linalg.norm(nb_v, axis=1)
                    ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                    if ok.any():
                        req_L = float((nb_v[ok] @ u_out).max()) + clr
                        if req_L > L_out:
                            sh.P[r_i, c_i] = c_ref + u_out * req_L
    sh.no_conform = True
    sh.role = "band"
    return sh


def _sqn_pectoral_token(name: str, z_pos: float, radius: float, paint: Any, host_parts: Any) -> Part:
    """Snap amber/quartz pectoral token directly onto strap/drape (`+3.5 mm` proud -> zero sternum float)."""
    surf = _dense_surface_pts(host_parts)
    c2 = spine_at(min(float(z_pos), core.TOP))[:2]
    tx = float(c2[0])
    y_front = -0.135
    m = (np.abs(surf[:, 0] - tx) <= 0.022) & (np.abs(surf[:, 2] - float(z_pos)) <= 0.024) & (surf[:, 1] < -0.03)
    if m.any():
        y_front = float(np.percentile(surf[m, 1], 6))
    n_out = np.array([0.0, -1.0, 0.0], dtype=np.float64)
    side_v = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    pt = rosette(name, np.array([tx, y_front - 0.0035, float(z_pos)]), n_out, side_v, float(radius), paint, n=14, thick=0.011)
    pt.role = "band"
    pt.no_conform = True
    return pt


def _sqn_forearm_wraps(gid: str, paint: Any, f0: float = 0.56, f1: float = 0.95, tally_paint: Any = None) -> List[Part]:
    """28-col bare-hand forearm wraps/bracers (`< 17.5 mm` off forearm, leaving furred hands bare)."""
    out: List[Part] = []
    for side in (L, R):
        s_tag = side[0]
        c28 = sleeve(f"{gid}_wrap_{s_tag}", side, paint, f0=f0, f1=f1, ease=0.011, flare=0.003, rows=8, n=28)
        c28.role = "cuff"
        c28.side = s_tag
        out.append(c28)
        if tally_paint is not None:
            ring = sleeve(f"{gid}_tally_{s_tag}", side, tally_paint, f0=0.72, f1=0.80, ease=0.0155, flare=0.001, rows=4, n=28)
            ring.role = "cuff"
            ring.side = s_tag
            out.append(ring)
    return out


def _dorsal_pad(
    gid: str,
    pad_paint: Any,
    size: Tuple[float, float, float] = (0.20, 0.044, 0.24),
    host_torso: Any = None,
) -> Tuple[List[Part], np.ndarray]:
    """Two-surface `_dorsal_pad` (`+12 mm` inner, `>= +56 mm` outer) + flush `5x7` `closed=False` lashing-mat."""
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
            Q[r_i, j] = [xx, y_mount - 0.0020 * ((x_raw / max(hw, 1e-4)) ** 2), zz]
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


def _mount_blob_on_pad(
    name: str, p_mount: np.ndarray, dz: float, dx: float, size: Tuple[float, float, float], paint: Any, sink: float = 0.0035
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


def _sqn_compile(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    open_torso: bool = False,
    legged: bool = False,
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
        culture="sasquatch",
        covers_hair=covers_hair,
        covers_face=False,
        legged=legged,
        open_torso=open_torso,
    )
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
    return ent


# ===========================================================================================================
# 3. EIGHT SYMMETRIC M+F SASQUATCH TARN-CLAN TIERS (`80` PIECES = `40M + 40F`, `feet: None`)
# ===========================================================================================================
SQN_TIERS: List[List[Any]] = [
    ["frost_jaw_forager",      0.18],
    ["hoar_wind_packer",       0.17],
    ["bone_larch_elder",       0.14],
    ["scree_tooth_panner",     0.13],
    ["ice_crevasse_spearman",  0.12],
    ["larch_resin_gatherer",   0.10],
    ["whitelake_truce_warden", 0.09],
    ["moot_quartz_patriarch",  0.07],
]

SQN_TIER_LABELS: Dict[str, str] = {
    "frost_jaw_forager":      "Frost-Jaw Tarn Crag Forager & Pitch-Gatherer",
    "hoar_wind_packer":       "Hoar-Wind High-Pass Qiviut Bale Packer",
    "bone_larch_elder":       "Bone-Larch Truce-Quartz & Tally Clan-Elder",
    "scree_tooth_panner":     "Scree-Tooth Glacial Stream Placer-Panner",
    "ice_crevasse_spearman":  "Ice-Crevasse Glacier-Horn Spearman",
    "larch_resin_gatherer":   "Subalpine Larch-Resin & Amber-Tear Gatherer",
    "whitelake_truce_warden": "Whitelake Cairn & Silent-Moot Truce Warden",
    "moot_quartz_patriarch":  "Silent-Moot Great-Antler & Truce-Quartz Patriarch",
}


def build_sasquatch_for_sex(s: str) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []

    p_hide = leathery(P("sqn_caribou_hide", 0.05, [B("bottom", 0.0, 0.12, "sqn_rawhide", "sqn_qiviut_cream", "sqn_muskox_dark", 0.16)], fabric="leather.buckskin"))
    p_leather = leathery(P("sqn_tarn_leather", 0.05, [
        B("bottom", 0.0, 0.14, "sqn_basket_coil", "sqn_qiviut_cream", "sqn_birch_pitch", 0.18),
        B("top", 0.0, 0.08, "solid", "sqn_qiviut_cream"),
    ], fabric="leather.cuir_bouilli"))
    p_muskox = P("sqn_muskox_dark", 0.05, [
        B("bottom", 0.0, 0.16, "sqn_amur_mosaic", "sqn_qiviut_cream", "sqn_caribou_hide", 0.18),
    ], [PN(0.12, 0.88, "sqn_fur_mosaic", "sqn_caribou_hide", "sqn_muskox_dark", 0.20)], fabric="fur.muskox")
    p_caribou_fur = P("sqn_caribou_hide", 0.05, [
        B("bottom", 0.0, 0.16, "sqn_amur_mosaic", "sqn_qiviut_cream", "sqn_muskox_dark", 0.18),
    ], [PN(0.10, 0.90, "sqn_amur_mosaic", "sqn_qiviut_cream", "sqn_caribou_hide", 0.22)], fabric="fur.caribou")
    p_qiviut = P("sqn_qiviut_cream", 0.04, [
        B("bottom", 0.0, 0.18, "sqn_engraved_antler", "sqn_caribou_hide", "sqn_qiviut_cream", 0.18),
    ], [PN(0.12, 0.88, "sqn_amur_mosaic", "sqn_qiviut_oat", "sqn_qiviut_cream", 0.20)], fabric=WOOL)
    p_antler = P("sqn_antler_ivory", 0.03, [], [
        PN(0.0, 1.0, "sqn_engraved_antler", "sqn_birch_pitch", "sqn_antler_ivory", 0.22),
    ], fabric="armor.lamellar.horn")
    p_hemp = P("sqn_wallhemp", 0.05, [], [
        PN(0.0, 1.0, "sqn_basket_coil", "sqn_caribou_hide", "sqn_wallhemp", 0.22),
    ], fabric="straw.reed.plaited")
    p_pitch = leathery(P("sqn_birch_pitch", 0.05, [B("top", 0.0, 0.16, "solid", "sqn_wallhemp")], fabric="cloth.oilskin.tarred_seams"))
    p_larch = P("sqn_larch_wood", 0.05, [B("bottom", 0.0, 0.14, "sqn_serge_carving", "sqn_qiviut_cream", "sqn_cedar_bark", 0.16)], fabric="cloth.bark.cedar")
    p_bark = P("sqn_cedar_bark", 0.05, [B("bottom", 0.0, 0.16, "sqn_basket_coil", "sqn_wallhemp", "sqn_birch_pitch", 0.18)], fabric="cloth.bark.cedar")
    p_amber = P("sqn_amber_resin", 0.02, fabric="beads.glass")
    p_quartz = P("sqn_truce_quartz", 0.02, fabric="ceramic.mask.porcelain")
    p_copper = P("sqn_placer_copper", 0.03, fabric="metal.bronze")

    # -------------------------------------------------------------------------------------------------------
    # SQ1: `frost_jaw_forager` (0.18, `nw_tarn_crags`) — 5 slots (`open_torso=True`, `feet=None`)
    # -------------------------------------------------------------------------------------------------------
    items.append(_sqn_compile(f"sqn_{s}_brow_thong", "Frost-Jaw Braided Rawhide & Pitch Brow Thong", "head",
                              _sqn_brow_band(f"sqn_{s}_brow_thong", p_hide, f0=0.67, f1=0.73, token_paint=p_antler),
                              covers_hair=False))

    s1_a = _sqn_diagonal_strap(f"sqn_{s}_for1_sa", p_hide, [], flip_side=False, width=0.058, clearance=0.0115)
    s1_b = _sqn_diagonal_strap(f"sqn_{s}_for1_sb", p_hide, [s1_a], flip_side=True, width=0.058, clearance=0.0135)
    b1_w = _sqn_waist_cinch(f"sqn_{s}_for1_belt", core.WAIST - 0.040, core.WAIST + 0.024, p_pitch, [s1_a, s1_b], clearance=0.0125)
    items.append(_sqn_compile(f"sqn_{s}_open_hide_harness", "Frost-Jaw Open-Chest Smoked-Hide Forager Harness", "torso",
                              [s1_a, s1_b, b1_w], open_torso=True))

    items.append(_sqn_compile(f"sqn_{s}_wrist_cordage", "Braided Sinew & Birch-Pitch Wrist Cordage", "gloves",
                              _sqn_forearm_wraps(f"sqn_{s}_wrist_cordage", p_hemp, f0=0.60, f1=0.95)))

    kilt1 = _tag_pbr(torso_tube(f"sqn_{s}_for1_kilt", core.KNEE + 0.025, core.WAIST + 0.020, 0.024, p_muskox, n=44, rows=14,
                                hang_from=core.WAIST - 0.02, flare=0.075), pattern="khaayken/fur-mosaic", fur="trim")
    items.append(_sqn_compile(f"sqn_{s}_muskox_kilt", "Shaggy Dark-Muskox & Fur-Mosaic Crag Kilt", "legs", [kilt1], legged=False))

    pads1, mnt1 = _dorsal_pad(f"sqn_{s}_birchtar_larch_frame", p_larch, host_torso=[s1_a, s1_b])
    creel1, c_cr1 = _mount_blob_on_pad(f"sqn_{s}_for1_creel", mnt1, dz=-0.015, dx=0.0, size=(0.24, 0.12, 0.25), paint=p_hemp)
    pole_l1 = tube(f"sqn_{s}_for1_pole_L", [c_cr1 + np.array([-0.105, 0.022, -0.15]), c_cr1 + np.array([-0.095, 0.030, 0.17])], 0.016, p_larch, n=10, rigid_joint="Spine2")
    pole_r1 = tube(f"sqn_{s}_for1_pole_R", [c_cr1 + np.array([0.105, 0.022, -0.15]), c_cr1 + np.array([0.095, 0.030, 0.17])], 0.016, p_larch, n=10, rigid_joint="Spine2")
    pot1 = blob(f"sqn_{s}_for1_pot", c_cr1 + BACK_DIR * 0.054 + np.array([0.0, 0.0, -0.05]), (0.11, 0.085, 0.11), p_pitch, n=12, rows=6, out=BACK_DIR, rigid_joint="Spine2")
    items.append(_sqn_compile(f"sqn_{s}_birchtar_larch_frame", "Steamed-Larch & Birch-Tar Pitch Forager Frame", "back",
                              [*pads1, *_lock_dorsal([creel1, pole_l1, pole_r1, pot1])]))

    # -------------------------------------------------------------------------------------------------------
    # SQ2: `hoar_wind_packer` (0.17, `frontier_pass`) — 5 slots (`open_torso=True`, `feet=None`)
    # -------------------------------------------------------------------------------------------------------
    items.append(_sqn_compile(f"sqn_{s}_hoar_wind_band", "Woven Qiviut & Wallhemp Hoar-Wind Packer Headband", "head",
                              _sqn_brow_band(f"sqn_{s}_hoar_wind_band", p_qiviut, f0=0.66, f1=0.74),
                              covers_hair=False))

    s2_a = _sqn_diagonal_strap(f"sqn_{s}_pck2_sa", p_hemp, [], flip_side=False, width=0.062, clearance=0.0115)
    s2_b = _sqn_diagonal_strap(f"sqn_{s}_pck2_sb", p_hemp, [s2_a], flip_side=True, width=0.062, clearance=0.0135)
    b2_w = _sqn_waist_cinch(f"sqn_{s}_pck2_belt", core.WAIST - 0.042, core.WAIST + 0.026, p_hide, [s2_a, s2_b], clearance=0.0125)
    items.append(_sqn_compile(f"sqn_{s}_crossed_wallhemp_sling", "Crossed Braided-Wallhemp & Hide Load-Packer Sling", "torso",
                              [s2_a, s2_b, b2_w], open_torso=True))

    items.append(_sqn_compile(f"sqn_{s}_hide_bracers", "Thick Smoked-Muskox Load-Packer Forearm Bracers", "gloves",
                              _sqn_forearm_wraps(f"sqn_{s}_hide_bracers", p_hide, f0=0.50, f1=0.95)))

    br2_pts = list(trousers(f"sqn_{s}_tarn_hide_breeches", p_caribou_fur, cuff=core.KNEE - 0.04, ease=0.014, ease_end=0.011, bag=0.006))
    if br2_pts and br2_pts[0].P.ndim == 3 and br2_pts[0].P.shape[0] >= 2:
        br2_pts[0].P[0, :, 2] = np.maximum(br2_pts[0].P[0, :, 2], core.WAIST + 0.020)
    items.append(_sqn_compile(f"sqn_{s}_tarn_hide_breeches", "Knee-Cropped Tarn-Hide & Muskox Packer Breeches", "legs", br2_pts, legged=True))

    pads2, mnt2 = _dorsal_pad(f"sqn_{s}_giant_qiviut_bale_frame", p_hemp, size=(0.22, 0.046, 0.26), host_torso=[s2_a, s2_b])
    bale_b2, c_bb2 = _mount_blob_on_pad(f"sqn_{s}_pck2_bale_bot", mnt2, dz=-0.055, dx=0.0, size=(0.28, 0.14, 0.16), paint=p_qiviut)
    bale_t2, c_bt2 = _mount_blob_on_pad(f"sqn_{s}_pck2_bale_top", mnt2, dz=0.075, dx=0.0, size=(0.27, 0.14, 0.16), paint=p_qiviut)
    arch2 = horn(f"sqn_{s}_pck2_arch",
                 [c_bb2 + np.array([-0.125, 0.042, -0.06]), c_bt2 + np.array([0.0, 0.058, 0.085]), c_bb2 + np.array([0.125, 0.042, -0.06])],
                 0.018, 0.018, p_larch, n=10, rows=7, rigid_joint="Spine2")
    items.append(_sqn_compile(f"sqn_{s}_giant_qiviut_bale_frame", "Giant Corded Winter-Shed Qiviut Double-Bale Larch Frame", "back",
                              [*pads2, *_lock_dorsal([bale_b2, bale_t2, arch2])]))

    # -------------------------------------------------------------------------------------------------------
    # SQ3: `bone_larch_elder` (0.14, `silent_moot`) — 5 slots (`open_torso=True`, `feet=None`)
    # -------------------------------------------------------------------------------------------------------
    items.append(_sqn_compile(f"sqn_{s}_amber_antler_band", "Carved Antler-Tine & Fossil-Amber Elder Brow Band", "head",
                              _sqn_brow_band(f"sqn_{s}_amber_antler_band", p_antler, f0=0.66, f1=0.74, token_paint=p_amber, side_antlers=True),
                              covers_hair=False))

    drape3 = _tag_pbr(_sqn_shoulder_drape(f"sqn_{s}_eld3_drape", p_qiviut, [], drop=0.098, clearance=0.0120), pattern="khaayken/amur-scroll-fur-mosaic")
    sash3 = _sqn_diagonal_strap(f"sqn_{s}_eld3_sash", p_antler, [drape3], flip_side=False, width=0.054, clearance=0.0120)
    belt3 = _sqn_waist_cinch(f"sqn_{s}_eld3_belt", core.WAIST - 0.040, core.WAIST + 0.024, p_qiviut, [drape3, sash3], clearance=0.0120)
    items.append(_sqn_compile(f"sqn_{s}_qiviut_shoulder_drape", "Spun Cream-Qiviut & Antler-Tally Elder Shoulder Drape", "torso",
                              [drape3, sash3, belt3], open_torso=True))

    items.append(_sqn_compile(f"sqn_{s}_bone_tally_cuffs", "Engraved-Antler & Notched Bone-Tally Elder Cuffs", "gloves",
                              _sqn_forearm_wraps(f"sqn_{s}_bone_tally_cuffs", p_antler, f0=0.55, f1=0.95, tally_paint=p_amber)))

    wrap3 = _tag_pbr(torso_tube(f"sqn_{s}_eld3_wrap", core.KNEE + 0.015, core.WAIST + 0.020, 0.025, p_qiviut, n=44, rows=14,
                                hang_from=core.WAIST - 0.02, flare=0.080), pattern="khaayken/amur-scroll-fur-mosaic")
    items.append(_sqn_compile(f"sqn_{s}_braided_pelt_wrap", "Braided Cream-Qiviut & Fur-Mosaic Elder Pelt Wrap", "legs", [wrap3], legged=False))

    pads3, mnt3 = _dorsal_pad(f"sqn_{s}_quartz_tally_pack", p_qiviut, host_torso=[drape3, sash3])
    sat3, c_st3 = _mount_blob_on_pad(f"sqn_{s}_eld3_satchel", mnt3, dz=-0.022, dx=0.0, size=(0.23, 0.11, 0.22), paint=p_hide)
    qc_l3 = horn(f"sqn_{s}_eld3_q_L", [c_st3 + np.array([-0.055, 0.025, 0.04]), c_st3 + np.array([-0.072, 0.045, 0.165])], 0.028, 0.008, p_quartz, n=6, rows=5, rigid_joint="Spine2")
    qc_r3 = horn(f"sqn_{s}_eld3_q_R", [c_st3 + np.array([0.055, 0.025, 0.04]), c_st3 + np.array([0.072, 0.045, 0.165])], 0.028, 0.008, p_quartz, n=6, rows=5, rigid_joint="Spine2")
    amb3 = rosette(f"sqn_{s}_eld3_amber", c_st3 + BACK_DIR * 0.050, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.036, p_amber, n=12, thick=0.014, rigid_joint="Spine2")
    items.append(_sqn_compile(f"sqn_{s}_quartz_tally_pack", "Silent-Moot White Truce-Quartz & Bone-Tally Elder Pack", "back",
                              [*pads3, *_lock_dorsal([sat3, qc_l3, qc_r3, amb3])]))

    # -------------------------------------------------------------------------------------------------------
    # SQ4: `scree_tooth_panner` (0.13, `glacial_tarn`) — 5 slots (`open_torso=True`, `feet=None`)
    # -------------------------------------------------------------------------------------------------------
    items.append(_sqn_compile(f"sqn_{s}_amber_bead_cord", "Sinew & Placer-Amber Bead Brow Cord", "head",
                              _sqn_brow_band(f"sqn_{s}_amber_bead_cord", p_pitch, f0=0.67, f1=0.73, token_paint=p_amber),
                              covers_hair=False))

    # Open-front 130-deg bare furred chest opening (`arc=(-0.64*pi, 0.64*pi)`)!
    vest4 = torso_tube(f"sqn_{s}_pan4_vest", core.WAIST - 0.044, core.TOP - 0.014, 0.0165, p_leather, n=36, rows=13,
                       arc=(-0.64 * math.pi, 0.64 * math.pi), role="band")
    belt4 = _sqn_waist_cinch(f"sqn_{s}_pan4_belt", core.WAIST - 0.044, core.WAIST + 0.022, p_pitch, [vest4], clearance=0.0110)
    items.append(_sqn_compile(f"sqn_{s}_open_leather_vest", "Open-Chest Cured Tarn-Leather Panner Vest", "torso",
                              [vest4, belt4], open_torso=True))

    items.append(_sqn_compile(f"sqn_{s}_pitch_wraps", "Waterproof Birch-Pitch & Wallhemp Panner Wraps", "gloves",
                              _sqn_forearm_wraps(f"sqn_{s}_pitch_wraps", p_pitch, f0=0.58, f1=0.95)))

    apron4 = torso_tube(f"sqn_{s}_pan4_apron", core.KNEE + 0.030, core.WAIST + 0.020, 0.024, p_hide, n=44, rows=14,
                        hang_from=core.WAIST - 0.02, flare=0.072)
    items.append(_sqn_compile(f"sqn_{s}_caribou_apron_kilt", "Pitch-Edged Caribou-Hide Stream-Panner Apron Kilt", "legs", [apron4], legged=False))

    pads4, mnt4 = _dorsal_pad(f"sqn_{s}_placer_pan_creel", p_pitch, host_torso=[vest4])
    creel4, c_cr4 = _mount_blob_on_pad(f"sqn_{s}_pan4_creel", mnt4, dz=-0.018, dx=0.0, size=(0.23, 0.11, 0.23), paint=p_hemp)
    pan4 = rosette(f"sqn_{s}_pan4_pan", c_cr4 + BACK_DIR * 0.052, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.115, p_copper, n=20, thick=0.026, rigid_joint="Spine2")
    nug4 = rosette(f"sqn_{s}_pan4_nugget", c_cr4 + BACK_DIR * 0.066, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.032, p_amber, n=12, thick=0.016, rigid_joint="Spine2")
    items.append(_sqn_compile(f"sqn_{s}_placer_pan_creel", "Woven Willow Scree-Creel & Hammered Copper Placer Pan", "back",
                              [*pads4, *_lock_dorsal([creel4, pan4, nug4])]))

    # -------------------------------------------------------------------------------------------------------
    # SQ5: `ice_crevasse_spearman` (0.12, `nw_tarn_crags`) — 5 slots (`open_torso=True`, `feet=None`)
    # -------------------------------------------------------------------------------------------------------
    items.append(_sqn_compile(f"sqn_{s}_crevasse_horn_band", "Engraved Glacier-Horn & Rawhide Spearman Brow Band", "head",
                              _sqn_brow_band(f"sqn_{s}_crevasse_horn_band", p_hide, f0=0.66, f1=0.74, token_paint=p_antler, side_antlers=True),
                              covers_hair=False))

    drape5 = _tag_pbr(_sqn_shoulder_drape(f"sqn_{s}_crv5_yoke", p_muskox, [], drop=0.088, clearance=0.0120), fur="trim")
    s5_a = _sqn_diagonal_strap(f"sqn_{s}_crv5_sa", p_antler, [drape5], flip_side=True, width=0.058, clearance=0.0120)
    b5_w = _sqn_waist_cinch(f"sqn_{s}_crv5_belt", core.WAIST - 0.042, core.WAIST + 0.024, p_antler, [drape5, s5_a], clearance=0.0120)
    pec5 = _sqn_pectoral_token(f"sqn_{s}_crv5_pec", core.CHEST + 0.022, 0.032, p_amber, [drape5, s5_a])
    items.append(_sqn_compile(f"sqn_{s}_crevasse_antler_harness", "Open-Chest Muskox-Yoke & Antler-Slat Spearman Harness", "torso",
                              [drape5, s5_a, b5_w, pec5], open_torso=True))

    items.append(_sqn_compile(f"sqn_{s}_crevasse_splint_guards", "Engraved-Antler Splint & Sinew Forearm Guards", "gloves",
                              _sqn_forearm_wraps(f"sqn_{s}_crevasse_splint_guards", p_antler, f0=0.50, f1=0.95, tally_paint=p_pitch)))

    kilt5 = _tag_pbr(torso_tube(f"sqn_{s}_crv5_kilt", core.KNEE + 0.020, core.WAIST + 0.020, 0.024, p_caribou_fur, n=44, rows=14,
                                hang_from=core.WAIST - 0.02, flare=0.076), pattern="khaayken/amur-scroll-fur-mosaic", fur="trim")
    items.append(_sqn_compile(f"sqn_{s}_crevasse_fur_kilt", "Caribou Fur-Mosaic & Antler-Trim Crevasse Kilt", "legs", [kilt5], legged=False))

    pads5, mnt5 = _dorsal_pad(f"sqn_{s}_crevasse_harpoon_quiver", p_larch, host_torso=[drape5, s5_a])
    qv5, c_qv5 = _mount_blob_on_pad(f"sqn_{s}_crv5_quiver", mnt5, dz=-0.010, dx=0.0, size=(0.19, 0.10, 0.26), paint=p_hide)
    stake_l5 = horn(f"sqn_{s}_crv5_stk_L", [c_qv5 + np.array([-0.052, 0.018, 0.06]), c_qv5 + np.array([-0.068, 0.030, 0.22])], 0.014, 0.004, p_antler, n=8, rows=5, rigid_joint="Spine2")
    stake_r5 = horn(f"sqn_{s}_crv5_stk_R", [c_qv5 + np.array([0.052, 0.018, 0.06]), c_qv5 + np.array([0.068, 0.030, 0.22])], 0.014, 0.004, p_antler, n=8, rows=5, rigid_joint="Spine2")
    coil5 = rosette(f"sqn_{s}_crv5_coil", c_qv5 + BACK_DIR * 0.048, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.068, p_hemp, n=16, thick=0.020, rigid_joint="Spine2")
    items.append(_sqn_compile(f"sqn_{s}_crevasse_harpoon_quiver", "Steamed-Larch Ice-Stake Quiver & Braided Wallhemp Coil", "back",
                              [*pads5, *_lock_dorsal([qv5, stake_l5, stake_r5, coil5])]))

    # -------------------------------------------------------------------------------------------------------
    # SQ6: `larch_resin_gatherer` (0.10, `nw_tarn_crags`) — 5 slots (`open_torso=True`, `feet=None`)
    # -------------------------------------------------------------------------------------------------------
    items.append(_sqn_compile(f"sqn_{s}_resin_bark_band", "Plaited Cedar-Bark & Amber-Tear Gatherer Brow Band", "head",
                              _sqn_brow_band(f"sqn_{s}_resin_bark_band", p_bark, f0=0.67, f1=0.73, token_paint=p_amber),
                              covers_hair=False))

    vest6 = _tag_pbr(torso_tube(f"sqn_{s}_res6_flanks", core.WAIST - 0.044, core.TOP - 0.014, 0.0165, p_bark, n=36, rows=13,
                                arc=(-0.62 * math.pi, 0.62 * math.pi), role="band"), pattern="common/basket-coil")
    s6_a = _sqn_diagonal_strap(f"sqn_{s}_res6_strap", p_hemp, [vest6], flip_side=False, width=0.052, clearance=0.0115)
    b6_w = _sqn_waist_cinch(f"sqn_{s}_res6_belt", core.WAIST - 0.044, core.WAIST + 0.022, p_pitch, [vest6, s6_a], clearance=0.0115)
    items.append(_sqn_compile(f"sqn_{s}_resin_open_jerkin", "Open-Front Plaited-Bark & Birch-Pitch Resin Gatherer Jerkin", "torso",
                              [vest6, s6_a, b6_w], open_torso=True))

    items.append(_sqn_compile(f"sqn_{s}_resin_bark_cuffs", "Tarred Birch-Pitch & Plaited-Bark Forearm Guards", "gloves",
                              _sqn_forearm_wraps(f"sqn_{s}_resin_bark_cuffs", p_bark, f0=0.56, f1=0.95, tally_paint=p_pitch)))

    wrap6 = _tag_pbr(torso_tube(f"sqn_{s}_res6_wrap", core.KNEE + 0.028, core.WAIST + 0.020, 0.024, p_hemp, n=44, rows=14,
                                hang_from=core.WAIST - 0.02, flare=0.072), pattern="common/basket-coil")
    items.append(_sqn_compile(f"sqn_{s}_resin_breech_wrap", "Woven Wallhemp & Smoked-Hide Gatherer Wrap-Kilt", "legs", [wrap6], legged=False))

    pads6, mnt6 = _dorsal_pad(f"sqn_{s}_resin_cask_creel", p_bark, host_torso=[vest6, s6_a])
    cask6, c_ck6 = _mount_blob_on_pad(f"sqn_{s}_res6_cask", mnt6, dz=-0.015, dx=0.0, size=(0.24, 0.12, 0.24), paint=p_bark)
    grd_l6 = blob(f"sqn_{s}_res6_gourd_L", c_ck6 + BACK_DIR * 0.050 + np.array([-0.065, 0.0, -0.04]), (0.085, 0.075, 0.10), p_pitch, n=12, rows=6, out=BACK_DIR, rigid_joint="Spine2")
    grd_r6 = blob(f"sqn_{s}_res6_gourd_R", c_ck6 + BACK_DIR * 0.050 + np.array([0.065, 0.0, -0.04]), (0.085, 0.075, 0.10), p_pitch, n=12, rows=6, out=BACK_DIR, rigid_joint="Spine2")
    tear6 = rosette(f"sqn_{s}_res6_amber", c_ck6 + BACK_DIR * 0.056 + np.array([0.0, 0.0, 0.04]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.038, p_amber, n=12, thick=0.016, rigid_joint="Spine2")
    items.append(_sqn_compile(f"sqn_{s}_resin_cask_creel", "Plaited Bark Resin-Creel & Twin Birch-Pitch Gourds", "back",
                              [*pads6, *_lock_dorsal([cask6, grd_l6, grd_r6, tear6])]))

    # -------------------------------------------------------------------------------------------------------
    # SQ7: `whitelake_truce_warden` (0.09, `silent_moot`) — 5 slots (`open_torso=True`, `feet=None`)
    # -------------------------------------------------------------------------------------------------------
    items.append(_sqn_compile(f"sqn_{s}_truce_quartz_band", "White Truce-Quartz & Cream-Qiviut Warden Brow Band", "head",
                              _sqn_brow_band(f"sqn_{s}_truce_quartz_band", p_qiviut, f0=0.66, f1=0.74, token_paint=p_quartz),
                              covers_hair=False))

    s7_a = _sqn_diagonal_strap(f"sqn_{s}_trc7_sa", p_qiviut, [], flip_side=False, width=0.060, clearance=0.0115)
    s7_b = _sqn_diagonal_strap(f"sqn_{s}_trc7_sb", p_antler, [s7_a], flip_side=True, width=0.056, clearance=0.0135)
    b7_w = _sqn_waist_cinch(f"sqn_{s}_trc7_belt", core.WAIST - 0.042, core.WAIST + 0.026, p_muskox, [s7_a, s7_b], clearance=0.0125)
    qtok7 = _sqn_pectoral_token(f"sqn_{s}_trc7_qtok", core.CHEST + 0.010, 0.034, p_quartz, [s7_a, s7_b])
    items.append(_sqn_compile(f"sqn_{s}_truce_qiviut_harness", "Open-Chest Crossed Qiviut & White-Quartz Truce Harness", "torso",
                              [s7_a, s7_b, b7_w, qtok7], open_torso=True))

    items.append(_sqn_compile(f"sqn_{s}_truce_antler_bracers", "Carved White-Antler & Copper-Rivet Truce Bracers", "gloves",
                              _sqn_forearm_wraps(f"sqn_{s}_truce_antler_bracers", p_antler, f0=0.50, f1=0.95, tally_paint=p_copper)))

    br7_pts = list(trousers(f"sqn_{s}_truce_mosaic_breeches", p_qiviut, cuff=core.KNEE - 0.04, ease=0.014, ease_end=0.011, bag=0.006))
    if br7_pts and br7_pts[0].P.ndim == 3 and br7_pts[0].P.shape[0] >= 2:
        br7_pts[0].P[0, :, 2] = np.maximum(br7_pts[0].P[0, :, 2], core.WAIST + 0.020)
    items.append(_sqn_compile(f"sqn_{s}_truce_mosaic_breeches", "Knee-Cropped Cream-Qiviut & Fur-Mosaic Warden Breeches", "legs", br7_pts, legged=True))

    pads7, mnt7 = _dorsal_pad(f"sqn_{s}_truce_cairn_standard", p_qiviut, host_torso=[s7_a, s7_b])
    roll7, c_rl7 = _mount_blob_on_pad(f"sqn_{s}_trc7_roll", mnt7, dz=-0.020, dx=0.0, size=(0.24, 0.11, 0.22), paint=p_qiviut)
    mast7 = tube(f"sqn_{s}_trc7_mast", [c_rl7 + np.array([0.0, 0.018, -0.10]), c_rl7 + np.array([0.0, 0.028, 0.23])], [0.018, 0.014], p_larch, n=10, rigid_joint="Spine2")
    fin_q7 = horn(f"sqn_{s}_trc7_quartz_top", [c_rl7 + np.array([0.0, 0.026, 0.19]), c_rl7 + np.array([0.0, 0.034, 0.30])], 0.030, 0.008, p_quartz, n=6, rows=5, rigid_joint="Spine2")
    items.append(_sqn_compile(f"sqn_{s}_truce_cairn_standard", "Dorsal Larch-Pole Silent-Moot White-Quartz Standard", "back",
                              [*pads7, *_lock_dorsal([roll7, mast7, fin_q7])]))

    # -------------------------------------------------------------------------------------------------------
    # SQ8: `moot_quartz_patriarch` (0.07, `silent_moot`) — 5 slots (`open_torso=True`, `feet=None`)
    # -------------------------------------------------------------------------------------------------------
    items.append(_sqn_compile(f"sqn_{s}_patriarch_crown_band", "Branched Great-Antler & White Truce-Quartz Patriarch Crown-Band", "head",
                              _sqn_brow_band(f"sqn_{s}_patriarch_crown_band", p_antler, f0=0.66, f1=0.74, token_paint=p_quartz, branched_crown=True),
                              covers_hair=False))

    drape8 = _tag_pbr(_sqn_shoulder_drape(f"sqn_{s}_pat8_mantle", p_qiviut, [], drop=0.098, clearance=0.0120), pattern="khaayken/amur-scroll-fur-mosaic", fur="plush")
    s8_a = _sqn_diagonal_strap(f"sqn_{s}_pat8_sa", p_antler, [drape8], flip_side=False, width=0.056, clearance=0.0120)
    s8_b = _sqn_diagonal_strap(f"sqn_{s}_pat8_sb", p_muskox, [drape8, s8_a], flip_side=True, width=0.056, clearance=0.0138)
    b8_w = _sqn_waist_cinch(f"sqn_{s}_pat8_belt", core.WAIST - 0.042, core.WAIST + 0.026, p_antler, [drape8, s8_a, s8_b], clearance=0.0125)
    pec8 = _sqn_pectoral_token(f"sqn_{s}_pat8_pec", core.CHEST + 0.012, 0.038, p_amber, [drape8, s8_a, s8_b])
    items.append(_sqn_compile(f"sqn_{s}_patriarch_mantle_pectoral", "Open-Chest Plush-Qiviut Mantle & Fossil-Amber Patriarch Pectoral", "torso",
                              [drape8, s8_a, s8_b, b8_w, pec8], open_torso=True))

    items.append(_sqn_compile(f"sqn_{s}_patriarch_amber_cuffs", "Engraved-Antler, Placer-Copper & Amber Patriarch Cuffs", "gloves",
                              _sqn_forearm_wraps(f"sqn_{s}_patriarch_amber_cuffs", p_antler, f0=0.52, f1=0.95, tally_paint=p_amber)))

    kilt8 = _tag_pbr(torso_tube(f"sqn_{s}_pat8_kilt", core.KNEE + 0.010, core.WAIST + 0.020, 0.025, p_qiviut, n=46, rows=15,
                                hang_from=core.WAIST - 0.02, flare=0.084), pattern="khaayken/amur-scroll-fur-mosaic", fur="trim")
    items.append(_sqn_compile(f"sqn_{s}_patriarch_qiviut_kilt", "Ceremonial Cream-Qiviut & Muskox Fur-Mosaic Patriarch Kilt", "legs", [kilt8], legged=False))

    pads8, mnt8 = _dorsal_pad(f"sqn_{s}_patriarch_truce_reliquary", p_muskox, size=(0.21, 0.045, 0.25), host_torso=[drape8, s8_a, s8_b])
    rel8, c_rl8 = _mount_blob_on_pad(f"sqn_{s}_pat8_pack", mnt8, dz=-0.018, dx=0.0, size=(0.25, 0.12, 0.23), paint=p_muskox)
    qz_c8 = horn(f"sqn_{s}_pat8_qz_C", [c_rl8 + np.array([0.0, 0.025, 0.05]), c_rl8 + np.array([0.0, 0.046, 0.21])], 0.032, 0.009, p_quartz, n=6, rows=5, rigid_joint="Spine2")
    qz_l8 = horn(f"sqn_{s}_pat8_qz_L", [c_rl8 + np.array([-0.068, 0.022, 0.03]), c_rl8 + np.array([-0.092, 0.042, 0.17])], 0.025, 0.007, p_quartz, n=6, rows=5, rigid_joint="Spine2")
    qz_r8 = horn(f"sqn_{s}_pat8_qz_R", [c_rl8 + np.array([0.068, 0.022, 0.03]), c_rl8 + np.array([0.092, 0.042, 0.17])], 0.025, 0.007, p_quartz, n=6, rows=5, rigid_joint="Spine2")
    sun_a8 = rosette(f"sqn_{s}_pat8_sun", c_rl8 + BACK_DIR * 0.056, BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.044, p_amber, n=14, thick=0.016, rigid_joint="Spine2")
    items.append(_sqn_compile(f"sqn_{s}_patriarch_truce_reliquary", "Dorsal Carved-Larch & Three-Prism Truce-Quartz Patriarch Reliquary", "back",
                              [*pads8, *_lock_dorsal([rel8, qz_c8, qz_l8, qz_r8, sun_a8])]))

    return items


def _outfits_for(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        "frost_jaw_forager": {
            "head":   f"sqn_{s}_brow_thong",
            "torso":  f"sqn_{s}_open_hide_harness",
            "gloves": f"sqn_{s}_wrist_cordage",
            "legs":   f"sqn_{s}_muskox_kilt",
            "feet":   None,
            "back":   f"sqn_{s}_birchtar_larch_frame",
            "region": "nw_tarn_crags",
            "hold":   {"R": "msh_khaayken_spear"},
        },
        "hoar_wind_packer": {
            "head":   f"sqn_{s}_hoar_wind_band",
            "torso":  f"sqn_{s}_crossed_wallhemp_sling",
            "gloves": f"sqn_{s}_hide_bracers",
            "legs":   f"sqn_{s}_tarn_hide_breeches",
            "feet":   None,
            "back":   f"sqn_{s}_giant_qiviut_bale_frame",
            "region": "frontier_pass",
            "hold":   {"L": "feedbag"},
        },
        "bone_larch_elder": {
            "head":   f"sqn_{s}_amber_antler_band",
            "torso":  f"sqn_{s}_qiviut_shoulder_drape",
            "gloves": f"sqn_{s}_bone_tally_cuffs",
            "legs":   f"sqn_{s}_braided_pelt_wrap",
            "feet":   None,
            "back":   f"sqn_{s}_quartz_tally_pack",
            "region": "silent_moot",
            "hold":   {"R": "cairn_truce_clapper"},
        },
        "scree_tooth_panner": {
            "head":   f"sqn_{s}_amber_bead_cord",
            "torso":  f"sqn_{s}_open_leather_vest",
            "gloves": f"sqn_{s}_pitch_wraps",
            "legs":   f"sqn_{s}_caribou_apron_kilt",
            "feet":   None,
            "back":   f"sqn_{s}_placer_pan_creel",
            "region": "glacial_tarn",
            "hold":   {"R": "sack"},
        },
        "ice_crevasse_spearman": {
            "head":   f"sqn_{s}_crevasse_horn_band",
            "torso":  f"sqn_{s}_crevasse_antler_harness",
            "gloves": f"sqn_{s}_crevasse_splint_guards",
            "legs":   f"sqn_{s}_crevasse_fur_kilt",
            "feet":   None,
            "back":   f"sqn_{s}_crevasse_harpoon_quiver",
            "region": "nw_tarn_crags",
            "hold":   {"R": "msh_khaayken_whale_harpoon", "L": "msh_khaayken_forearm_guard"},
        },
        "larch_resin_gatherer": {
            "head":   f"sqn_{s}_resin_bark_band",
            "torso":  f"sqn_{s}_resin_open_jerkin",
            "gloves": f"sqn_{s}_resin_bark_cuffs",
            "legs":   f"sqn_{s}_resin_breech_wrap",
            "feet":   None,
            "back":   f"sqn_{s}_resin_cask_creel",
            "region": "nw_tarn_crags",
            "hold":   {"R": "cut_circle_lichen_scraper", "L": "basket"},
        },
        "whitelake_truce_warden": {
            "head":   f"sqn_{s}_truce_quartz_band",
            "torso":  f"sqn_{s}_truce_qiviut_harness",
            "gloves": f"sqn_{s}_truce_antler_bracers",
            "legs":   f"sqn_{s}_truce_mosaic_breeches",
            "feet":   None,
            "back":   f"sqn_{s}_truce_cairn_standard",
            "region": "silent_moot",
            "hold":   {"R": "msh_khaayken_glacier_maul"},
        },
        "moot_quartz_patriarch": {
            "head":   f"sqn_{s}_patriarch_crown_band",
            "torso":  f"sqn_{s}_patriarch_mantle_pectoral",
            "gloves": f"sqn_{s}_patriarch_amber_cuffs",
            "legs":   f"sqn_{s}_patriarch_qiviut_kilt",
            "feet":   None,
            "back":   f"sqn_{s}_patriarch_truce_reliquary",
            "region": "silent_moot",
            "hold":   {"R": "cairn_truce_clapper", "L": "split_tally_stick"},
        },
    }


def _build_people_entry() -> Dict[str, Any]:
    return {
        "id": "sasquatch",
        "name": "Sasquatch",
        "godot_native": True,
        "note": (
            "Isolationist giant-stature (scale: 1.35) furred hominids of the high NW Outer Wall tarn-crags "
            "above Leng and Skywatch (LORE.md §6.18; Ruling #61): shaggy dark-umber to chestnut 24-layer body "
            "pelt (coat: 'pelt'), bare snow-adapted plantigrade feet (feet: null), open-chest hide harnesses "
            "and qiviut shoulder drapes displaying their torso coat, and heavy larch-framed qiviut bales and "
            "white truce-quartz tallies brought to the NW Silent Moot (8 symmetric M+F Godot-native v2 tiers = 80 pieces)."
        ),
        "scale": 1.35,
        "coat": "pelt",
        "ancestry": {
            "african":   [0.25, 0.55],
            "asian":     [0.25, 0.55],
            "caucasian": [0.10, 0.30],
        },
        "skin": ["#5a483e", "#463830", "#342924"],
        "hair": ["#4a3222", "#5c3d28", "#3b281c", "#6e4b32", "#2e221b"],
        "eyes": ["#6b4624", "#8a5c2e", "#4a321c"],
        "grey": 0.65,
        "beard": 0.0,
        "morph": {
            "height": [0.70, 1.00],
            "muscle": [0.50, 1.00],
            "weight": [0.30, 0.90],
        },
        "styles": {
            "male":   ["long01", "short02"],
            "female": ["long01", "braid01"],
        },
        "style_share": 1,
        "tiers": SQN_TIERS,
        "tier_labels": SQN_TIER_LABELS,
        "outfits": {
            "male":   _outfits_for("m"),
            "female": _outfits_for("f"),
        },
    }


def main() -> None:
    t0 = time.perf_counter()
    props_db = json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))
    raw_props = props_db.get("props", props_db)
    valid_props = set(raw_props.keys()) if isinstance(raw_props, dict) else {p["id"] for p in raw_props}

    with sqn_motif_scope():
        print("[sasquatch_native] Compiling 40 mpfb_male Sasquatch garments (8 tiers x 5 worn slots, feet: None)...")
        set_body("mpfb_male")
        male_items = build_sasquatch_for_sex("m")

        print("[sasquatch_native] Compiling 40 mpfb_female Sasquatch garments (8 tiers x 5 worn slots, feet: None)...")
        set_body("mpfb_female")
        female_items = build_sasquatch_for_sex("f")

    people_entry = _build_people_entry()
    tier_sum = round(sum(float(w) for _, w in people_entry["tiers"]), 6)
    assert abs(tier_sum - 1.0) < 1e-9, f"Tier shares sum to {tier_sum} != 1.0!"
    assert len(male_items) == 40 and len(female_items) == 40, f"Expected 40M+40F, got {len(male_items)}M+{len(female_items)}F!"

    m_ids = {it["id"]: it for it in male_items}
    f_ids = {it["id"]: it for it in female_items}
    for sex_key, id_map in (("male", m_ids), ("female", f_ids)):
        for tid, outf in people_entry["outfits"][sex_key].items():
            assert outf.get("feet") is None, f"Sasquatch {sex_key}.{tid}.feet MUST be None!"
            for sl in ("head", "torso", "gloves", "legs", "back"):
                gid = outf.get(sl)
                assert gid in id_map and id_map[gid]["slot"] == sl, f"Missing/mismatched {sex_key}.{tid}.{sl}: {gid}"
                assert gid.startswith("sqn_"), f"Non-sqn garment {gid} in {sex_key}.{tid}.{sl}!"
                if sl == "torso":
                    assert id_map[gid].get("open_torso") is True, f"Sasquatch torso {gid} MUST set open_torso=True!"
                    assert "Human.nipple" not in (id_map[gid].get("hide_parts") or []), f"Sasquatch torso {gid} hid Human.nipple!"
            for hk in ("R", "L"):
                if hk in outf.get("hold", {}):
                    pid = outf["hold"][hk]
                    assert pid in valid_props, f"Unverified prop {pid} in {sex_key}.{tid}!"

    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id="sasquatch",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=elapsed,
    )


if __name__ == "__main__":
    main()
