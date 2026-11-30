#!/usr/bin/env python3
"""Godot-Native Kuruneva `Ikki` 2D-to-3D Arsenal Builder (`godot/tools/godot_native_garments/kuruneva_ikki_arms_native.py`).

Builds all 13 Kuruneva `Ikki` (`timpar_kuran` — "Kuruneva (Ikki Leagues)" / "Kuruneva — Ikki") weapons, scabbards,
bow, arrow, and shields directly from the orthographic FRONT + SIDE technical concept sheet
(`media_1796005504802_2fac070e.jpg`, 1024x682):
  1.  `kur_ikki_naginata`          (upswept +Z convex-edge steel naginata blade, brass lotus collar, 3-node Verlet Tassel_0 -> Tassel_0_tip)
  2.  `kur_ikki_yari`              (4-bevel symmetrical diamond-section yari spearhead, brass ferrule, green urushi shaft, diamond sleeves)
  3.  `kur_ikki_katana`            (slender curved shinogi-zukuri katana blade, +Z convex edge, 3D tsuba & habaki, diamond-wrapped tsuka)
  4.  `kur_ikki_katana_scabbard`   (curved green urushi saya w/ gold moreu scrolls, diamond collar, brass kojiri, 3D green silk sageo knot)
  5.  `kur_ikki_dha`               (broader upswept tip-heavy dha sabre blade, +Z convex edge, disc guard, flared conical brass pommel)
  6.  `kur_ikki_dha_scabbard`      (broader curved green urushi scabbard w/ gold moreu arches, diamond collar, crimson wraps, 3D green silk tie)
  7.  `kur_ikki_bow`               (gull-wing reflexed green urushi bow, rattan riser at [0,0,0], brass siyahs, ZERO static bowstring!)
  8.  `kur_ikki_arrow`             (0.78 m +Z nock-to-tip contract, green urushi shaft, 3 cream/white feather vanes, crimson sinew, steel bodkin)
  9.  `kur_ikki_tate_shield`       (0.54x0.88 m green-plank tate, twin sight cutouts, 4 3D brass L-corners, 3D 8-spoke golden Dharma wheel, rear grip)
  10. `kur_ikki_round_shield`      (0.70 m green-plank round shield, 3D domed steel umbo + 8-rivet brass flange, cross-quartered diamond bands)
  11. `kur_ikki_oval_shield`       (0.76x0.58 m wide horizontal rattan wicker oval shield — NEVER rotated sideways! — upright 3D Dharma wheel)
  12. `kur_ikki_buckler`           (0.44 m compact fist buckler, 3D domed steel boss over 8-ray diamond sunburst, 8-rivet brass rim, rear fist bar)
  13. `kur_ikki_curved_shield`     (0.54x0.90 m waisted/flared cylindrical-camber green-plank tower shield, 4 brass corners, 3D Dharma wheel)

Architecture:
  - Lean glTF 2.0 binaries (`<= 580 KB` each, `0` untextured primitives)
  - `1024x1024` sRGB Albedo (JPEG Q95) + `1024x1024` OpenGL Tangent Normal (JPEG Q95)
  - `512x512` 4:4:4 Packed ORM (`R=3D Baked cKDTree AO, G=Roughness, B=Metallic`)
  - Analytical Lengyel `TANGENT`s + signed `[-1..+1]` `TEXCOORD_1` (`UV2`) edge-bevel coordinates on 100% of primitives
  - Isolated manifest `godot/tools/godot_native_garments/out/kuruneva_ikki_arms_manifest.json` (`0` files in `core/charactermodels/`)

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/kuruneva_ikki_arms_native.py
"""
from __future__ import annotations

import os

# MUST precede numpy/scipy imports so parallel agent processes on Windows never hit OpenBLAS thread-pool exhaustion!
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import io
import json
import math
import struct
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageFilter
from scipy.ndimage import binary_closing, distance_transform_edt, gaussian_filter
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
LIBRARY_ROOT = REPO_ROOT / "core" / "materials" / "library"
GODOT_PROPS_DIR = GODOT_DIR / "data" / "characters" / "pieces" / "props"
OUT_MANIFEST = HERE / "out" / "kuruneva_ikki_arms_manifest.json"

DEFAULT_CONCEPT_SHEET = Path(
    r"C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/.user_uploaded/media_1796005504802_2fac070e.jpg"
)

if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))
if str(CHAR_TOOLS) not in sys.path:
    sys.path.insert(0, str(CHAR_TOOLS))

from compiler import (  # noqa: E402
    _blend_rnm,
    _sobel_height_to_normal,
    _tile_sample_2d,
    compute_lengyel_tangents,
    load_library_pbr,
    srgb_hex_to_lin,
    write_culture_manifest,
)
import glbio  # noqa: E402

TEX_SIZE = 1024
ORM_SIZE = 512
MAX_GLB_BYTES = 580 * 1024

CULTURE_ID = "timpar_kuran"
CULTURE_LABEL = "Kuruneva (Ikki Leagues)"
SUBSET_LABEL = "Kuruneva — Ikki"

# Exact measured pixel bounding boxes `(x0, y0, x1, y1)` on `media_1796005504802_2fac070e.jpg` (1024x682)
PANEL_BOXES: Dict[str, Tuple[int, int, int, int]] = {
    "naginata_front":         (112, 29, 566, 67),    # Clean blade + lotus collar + shaft (excludes "FRONT" label!)
    "yari_front":             (130, 152, 567, 188),
    "katana_front":           (133, 280, 565, 317),  # Excludes "FRONT" text at y>=318!
    "katana_scabbard_front":  (210, 319, 554, 355),
    "dha_front":              (147, 403, 550, 445),
    "dha_scabbard_front":     (225, 445, 515, 480),
    "bow_front":              (133, 526, 565, 583),  # Bowstring & "FRONT" masked cleanly in extractor!
    "bow_side":               (136, 638, 561, 658),  # Straightened full-stave orthographic view!
    "arrow_front":            (216, 586, 501, 602),
    "tate_front":             (739, 11, 845, 143),
    "round_front":            (726, 149, 855, 272),
    "oval_front":             (716, 277, 867, 396),
    "buckler_front":          (737, 403, 846, 509),
    "curved_front":           (729, 516, 855, 671),
}

PARCHMENT_RGB = np.array([234.0, 212.0, 180.0], dtype=np.float32)


# ===========================================================================================================
# 1. ROTATION, HARD-CREASED NORMALS, SIGNED `UV2` BEVELS & SCULPTED 3D GEOMETRY PRIMITIVES
# ===========================================================================================================

def rot_x(deg: float) -> np.ndarray:
    r = math.radians(deg)
    c, s = math.cos(r), math.sin(r)
    return np.array([[1.0, 0.0, 0.0], [0.0, c, -s], [0.0, s, c]], dtype=np.float64)


def rot_y(deg: float) -> np.ndarray:
    r = math.radians(deg)
    c, s = math.cos(r), math.sin(r)
    return np.array([[c, 0.0, s], [0.0, 1.0, 0.0], [-s, 0.0, c]], dtype=np.float64)


def rot_z(deg: float) -> np.ndarray:
    r = math.radians(deg)
    c, s = math.cos(r), math.sin(r)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]], dtype=np.float64)


# Canonical shield rotation: `(u_x=Right, u_y=Up, u_z=Front)` -> `(-X=Front, -Y=Top/Thumb-Upright, -Z=Viewer-Right)`
R_SHIELD_CANON = rot_x(180.0) @ rot_y(-90.0)


def split_crease_normals(
    P: np.ndarray,
    UV: np.ndarray,
    UV2: np.ndarray,
    T: np.ndarray,
    crease_deg: float = 38.0,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Compute crisp hard-creased vertex normals while preserving `UV` (`TEXCOORD_0`) & `UV2` (`TEXCOORD_1`)."""
    v0 = P[T[:, 0]].astype(np.float64)
    v1 = P[T[:, 1]].astype(np.float64)
    v2 = P[T[:, 2]].astype(np.float64)
    fn = np.cross(v1 - v0, v2 - v0)
    fl = np.linalg.norm(fn, axis=1, keepdims=True)
    fn_unit = np.where(fl > 1e-12, fn / np.maximum(fl, 1e-12), np.array([[0.0, 0.0, 1.0]]))

    if crease_deg <= 1.0:
        idx_flat = T.reshape(-1)
        P_out = P[idx_flat].astype(np.float32)
        UV_out = UV[idx_flat].astype(np.float32)
        UV2_out = UV2[idx_flat].astype(np.float32)
        N_out = np.repeat(fn_unit, 3, axis=0).astype(np.float32)
        T_out = np.arange(len(P_out), dtype=np.int32).reshape(-1, 3)
        return P_out, N_out, UV_out, UV2_out, T_out

    cos_thr = math.cos(math.radians(crease_deg))
    q_pos = np.rint(P * 20000.0).astype(np.int64)
    buckets: Dict[Tuple[int, int, int], List[Tuple[int, np.ndarray, np.ndarray]]] = {}

    new_P: List[np.ndarray] = []
    new_UV: List[np.ndarray] = []
    new_UV2: List[np.ndarray] = []
    acc_N: List[np.ndarray] = []
    ref_N: List[np.ndarray] = []
    new_T = np.empty_like(T, dtype=np.int32)

    for ti in range(len(T)):
        f_n = fn_unit[ti]
        f_w = fn[ti]
        for ci in range(3):
            vi = int(T[ti, ci])
            key = (int(q_pos[vi, 0]), int(q_pos[vi, 1]), int(q_pos[vi, 2]))
            uv_c = UV[vi]
            uv2_c = UV2[vi]
            matched = -1
            if key in buckets:
                for cand_idx, cand_n, cand_uv in buckets[key]:
                    if float(np.dot(cand_n, f_n)) >= cos_thr and float(np.max(np.abs(cand_uv - uv_c))) <= 0.06:
                        matched = cand_idx
                        break
            if matched < 0:
                matched = len(new_P)
                new_P.append(P[vi])
                new_UV.append(uv_c)
                new_UV2.append(uv2_c)
                acc_N.append(f_w.copy())
                ref_N.append(f_n.copy())
                buckets.setdefault(key, []).append((matched, f_n, uv_c))
            else:
                acc_N[matched] += f_w
            new_T[ti, ci] = matched

    P_arr = np.asarray(new_P, dtype=np.float32)
    UV_arr = np.asarray(new_UV, dtype=np.float32)
    UV2_arr = np.asarray(new_UV2, dtype=np.float32)
    N_raw = np.asarray(acc_N, dtype=np.float64)
    N_len = np.linalg.norm(N_raw, axis=1, keepdims=True)
    N_arr = np.where(N_len > 1e-12, N_raw / np.maximum(N_len, 1e-12), np.asarray(ref_N, dtype=np.float64)).astype(np.float32)
    return P_arr, N_arr, UV_arr, UV2_arr, new_T


class SculptMesh:
    """High-precision procedural 3D prop mesh builder with UV rect mapping, signed `UV2` bevel coords, and crease control."""

    def __init__(self) -> None:
        self.P: List[np.ndarray] = []
        self.N: List[np.ndarray] = []
        self.UV: List[np.ndarray] = []
        self.UV2: List[np.ndarray] = []
        self.T: List[np.ndarray] = []
        self.AO_BIAS: List[np.ndarray] = []
        self._v_off = 0

    def append_raw(
        self,
        P: np.ndarray,
        UV: np.ndarray,
        T: np.ndarray,
        UV2: Optional[np.ndarray] = None,
        crease_deg: float = 42.0,
        ao_bias: float = 1.0,
    ) -> None:
        if UV2 is None:
            UV2 = np.zeros_like(UV, dtype=np.float32)
        P_c, N_c, UV_c, UV2_c, T_c = split_crease_normals(P, UV, UV2, T, crease_deg=crease_deg)
        self.P.append(P_c)
        self.N.append(N_c)
        self.UV.append(UV_c)
        self.UV2.append(UV2_c)
        self.T.append(T_c + self._v_off)
        self.AO_BIAS.append(np.full(len(P_c), float(ao_bias), dtype=np.float32))
        self._v_off += len(P_c)

    def add_grid(
        self,
        pts: np.ndarray,
        uvs: np.ndarray,
        flip: bool = False,
        crease_deg: float = 48.0,
        ao_bias: float = 1.0,
        uv2s: Optional[np.ndarray] = None,
        closed_cols: bool = False,
    ) -> None:
        R_cnt, C_cnt = pts.shape[:2]
        if uv2s is None:
            uv2s = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
            if R_cnt >= 2:
                uv2s[:, :, 1] = np.linspace(-1.0, 1.0, R_cnt, dtype=np.float32)[:, None]
            if C_cnt >= 2 and not closed_cols:
                uv2s[:, :, 0] = np.linspace(-1.0, 1.0, C_cnt, dtype=np.float32)[None, :]
        flat_p = pts.reshape(-1, 3).astype(np.float32)
        flat_uv = uvs.reshape(-1, 2).astype(np.float32)
        flat_uv2 = uv2s.reshape(-1, 2).astype(np.float32)
        tris: List[Tuple[int, int, int]] = []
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
        self.append_raw(
            flat_p,
            flat_uv,
            np.asarray(tris, dtype=np.int32),
            UV2=flat_uv2,
            crease_deg=crease_deg,
            ao_bias=ao_bias,
        )

    def add_lathe_y(
        self,
        stations: Sequence[Tuple[float, float, float]],
        uv_rect: Tuple[float, float, float, float],
        n_seg: int = 20,
        offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        crease_deg: float = 48.0,
        ortho_uv_y_span: Optional[Tuple[float, float]] = None,
        u_reverse: bool = False,
        flute_amp: float = 0.0,
        flute_freq: int = 8,
        ao_bias: float = 1.0,
    ) -> None:
        """Revolve `(y, rx, rz)` stations around `+Y`. If `ortho_uv_y_span=(y0, y1)` is given, maps `u` along `Y`."""
        R_cnt = len(stations)
        C_cnt = n_seg + 1
        pts = np.zeros((R_cnt, C_cnt, 3), dtype=np.float32)
        uvs = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
        ox, oy, oz = offset
        u0, v0, u1, v1 = uv_rect
        for i, (yv, rx, rz) in enumerate(stations):
            t_v = i / max(R_cnt - 1, 1)
            flute_env = math.sin(math.pi * t_v) if flute_amp != 0.0 else 0.0
            for j in range(C_cnt):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                fl = 1.0 + flute_amp * flute_env * math.cos(flute_freq * ang)
                pts[i, j] = (ox + math.cos(ang) * rx * fl, oy + yv, oz + math.sin(ang) * rz * fl)
                if ortho_uv_y_span is not None:
                    ya, yb = ortho_uv_y_span
                    u_f = float(np.clip((yv - ya) / max(yb - ya, 1e-6), 0.0, 1.0))
                    if u_reverse:
                        u_f = 1.0 - u_f
                    v_f = 0.5 + 0.46 * math.sin(ang)
                    uvs[i, j] = (u0 + u_f * (u1 - u0), v0 + v_f * (v1 - v0))
                else:
                    uvs[i, j] = (u0 + (j / float(n_seg)) * (u1 - u0), v0 + t_v * (v1 - v0))
        self.add_grid(pts, uvs, crease_deg=crease_deg, ao_bias=ao_bias, closed_cols=True)

    def add_tube_path(
        self,
        path_xyz: Sequence[Sequence[float]],
        radii: Any,
        uv_rect: Tuple[float, float, float, float],
        n_sides: int = 10,
        cap_ends: bool = True,
        scale_nb: Tuple[float, float] = (1.0, 1.0),
        crease_deg: float = 52.0,
        ao_bias: float = 0.94,
    ) -> None:
        """Sweep a smooth 3D tube/strap along `path_xyz` using parallel-transport frames (zero Frenet twist!)."""
        pts_c = np.asarray(path_xyz, dtype=np.float64)
        M = len(pts_c)
        assert M >= 2
        if isinstance(radii, (int, float)):
            r_arr = np.full(M, float(radii), dtype=np.float64)
        else:
            r_arr = np.asarray(radii, dtype=np.float64)
            if len(r_arr) != M:
                r_arr = np.interp(np.linspace(0.0, 1.0, M), np.linspace(0.0, 1.0, len(r_arr)), r_arr)

        tang = np.zeros_like(pts_c)
        tang[0] = pts_c[1] - pts_c[0]
        tang[-1] = pts_c[-1] - pts_c[-2]
        if M > 2:
            tang[1:-1] = pts_c[2:] - pts_c[:-2]
        tang /= np.maximum(np.linalg.norm(tang, axis=1, keepdims=True), 1e-9)

        up0 = np.array([1.0, 0.0, 0.0]) if abs(float(tang[0, 0])) < 0.85 else np.array([0.0, 1.0, 0.0])
        nrm0 = np.cross(tang[0], up0)
        nrm0 /= max(float(np.linalg.norm(nrm0)), 1e-9)
        normals = [nrm0]
        for i in range(1, M):
            prev_n = normals[-1]
            proj = prev_n - tang[i] * float(np.dot(prev_n, tang[i]))
            pl = float(np.linalg.norm(proj))
            if pl < 1e-6:
                alt = np.array([0.0, 0.0, 1.0]) if abs(float(tang[i, 2])) < 0.85 else np.array([0.0, 1.0, 0.0])
                proj = np.cross(tang[i], alt)
                pl = max(float(np.linalg.norm(proj)), 1e-9)
            normals.append(proj / pl)

        stations: List[Tuple[np.ndarray, np.ndarray, np.ndarray, float]] = []
        if cap_ends and r_arr[0] > 1e-5:
            stations.append((pts_c[0] - tang[0] * (r_arr[0] * 0.35), normals[0], np.cross(tang[0], normals[0]), r_arr[0] * 0.04))
        for i in range(M):
            stations.append((pts_c[i], normals[i], np.cross(tang[i], normals[i]), float(r_arr[i])))
        if cap_ends and r_arr[-1] > 1e-5:
            stations.append((pts_c[-1] + tang[-1] * (r_arr[-1] * 0.35), normals[-1], np.cross(tang[-1], normals[-1]), r_arr[-1] * 0.04))

        R_cnt = len(stations)
        C_cnt = n_sides + 1
        grid = np.zeros((R_cnt, C_cnt, 3), dtype=np.float32)
        uvs = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
        u0, v0, u1, v1 = uv_rect
        sn, sb = scale_nb
        for i, (cp, nv, bv, rr) in enumerate(stations):
            tv = i / max(R_cnt - 1, 1)
            for j in range(C_cnt):
                ang = (j % n_sides) * (2.0 * math.pi / n_sides)
                grid[i, j] = cp + (math.cos(ang) * sn * nv + math.sin(ang) * sb * bv) * rr
                uvs[i, j] = (u0 + (j / float(n_sides)) * (u1 - u0), v0 + tv * (v1 - v0))
        self.add_grid(grid, uvs, crease_deg=crease_deg, ao_bias=ao_bias, closed_cols=True)

    def add_dome_rivet(
        self,
        center: Sequence[float],
        axis_out: Sequence[float],
        radius: float,
        height: float,
        uv_rect: Tuple[float, float, float, float],
        n_seg: int = 10,
    ) -> None:
        """Add a crisp 3D forged hemispherical dome rivet along `axis_out`."""
        c = np.asarray(center, dtype=np.float64)
        ax = np.asarray(axis_out, dtype=np.float64)
        ax /= max(float(np.linalg.norm(ax)), 1e-9)
        ref = np.array([0.0, 1.0, 0.0]) if abs(float(ax[1])) < 0.85 else np.array([1.0, 0.0, 0.0])
        e1 = np.cross(ref, ax)
        e1 /= max(float(np.linalg.norm(e1)), 1e-9)
        e2 = np.cross(ax, e1)

        rings = [
            (-0.15 * height, radius * 1.04),
            (0.05 * height, radius * 1.00),
            (0.48 * height, radius * 0.84),
            (0.82 * height, radius * 0.52),
            (1.00 * height, radius * 0.04),
        ]
        R_cnt = len(rings)
        C_cnt = n_seg + 1
        pts = np.zeros((R_cnt, C_cnt, 3), dtype=np.float32)
        uvs = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
        u0, v0, u1, v1 = uv_rect
        um, vm = 0.5 * (u0 + u1), 0.5 * (v0 + v1)
        uh, vh = 0.45 * (u1 - u0), 0.45 * (v1 - v0)
        for i, (dh, rr) in enumerate(rings):
            rf = rr / max(radius, 1e-6)
            for j in range(C_cnt):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                pts[i, j] = c + ax * dh + (math.cos(ang) * e1 + math.sin(ang) * e2) * rr
                uvs[i, j] = (um + uh * rf * math.cos(ang), vm + vh * rf * math.sin(ang))
        self.add_grid(pts, uvs, crease_deg=55.0, ao_bias=0.92, closed_cols=True)

    def add_oriented_box(
        self,
        center: Sequence[float],
        ax_u: Sequence[float],
        ax_v: Sequence[float],
        ax_w: Sequence[float],
        half_uvw: Tuple[float, float, float],
        uv_rect: Tuple[float, float, float, float],
        camber_fn: Optional[Callable[[float, float], float]] = None,
        subdiv_uv: Tuple[int, int] = (2, 2),
        crease_deg: float = 30.0,
        ao_bias: float = 0.94,
    ) -> None:
        """Build a solid 6-face beveled/cambered plank, bracket, or strap aligned to `(ax_u, ax_v, ax_w)`."""
        c = np.asarray(center, dtype=np.float64)
        eu = np.asarray(ax_u, dtype=np.float64)
        ev = np.asarray(ax_v, dtype=np.float64)
        ew = np.asarray(ax_w, dtype=np.float64)
        hu, hv, hw = half_uvw
        nu, nv = max(2, subdiv_uv[0]), max(2, subdiv_uv[1])
        u0, v0, u1, v1 = uv_rect

        us = np.linspace(-hu, hu, nu)
        vs = np.linspace(-hv, hv, nv)

        def _pt(u_val: float, v_val: float, w_val: float) -> np.ndarray:
            dw = camber_fn(u_val, v_val) if camber_fn is not None else 0.0
            return c + eu * u_val + ev * v_val + ew * (w_val + dw)

        for sgn, flip in ((1.0, False), (-1.0, True)):
            g = np.zeros((nv, nu, 3), dtype=np.float32)
            guv = np.zeros((nv, nu, 2), dtype=np.float32)
            for iv, vv in enumerate(vs):
                for iu, uu in enumerate(us):
                    g[iv, iu] = _pt(float(uu), float(vv), sgn * hw)
                    guv[iv, iu] = (
                        u0 + ((uu + hu) / max(2.0 * hu, 1e-6)) * (u1 - u0),
                        v0 + ((vv + hv) / max(2.0 * hv, 1e-6)) * (v1 - v0),
                    )
            self.add_grid(g, guv, flip=flip, crease_deg=crease_deg, ao_bias=ao_bias)

        for v_edge, flip in ((hv, True), (-hv, False)):
            g = np.zeros((2, nu, 3), dtype=np.float32)
            guv = np.zeros((2, nu, 2), dtype=np.float32)
            for iu, uu in enumerate(us):
                g[0, iu] = _pt(float(uu), v_edge, -hw)
                g[1, iu] = _pt(float(uu), v_edge, +hw)
                tu = (uu + hu) / max(2.0 * hu, 1e-6)
                guv[0, iu] = (u0 + tu * (u1 - u0), v0)
                guv[1, iu] = (u0 + tu * (u1 - u0), v1)
            self.add_grid(g, guv, flip=flip, crease_deg=crease_deg, ao_bias=ao_bias * 0.95)

        for u_edge, flip in ((-hu, True), (hu, False)):
            g = np.zeros((2, nv, 3), dtype=np.float32)
            guv = np.zeros((2, nv, 2), dtype=np.float32)
            for iv, vv in enumerate(vs):
                g[0, iv] = _pt(u_edge, float(vv), -hw)
                g[1, iv] = _pt(u_edge, float(vv), +hw)
                tv = (vv + hv) / max(2.0 * hv, 1e-6)
                guv[0, iv] = (u0, v0 + tv * (v1 - v0))
                guv[1, iv] = (u1, v0 + tv * (v1 - v0))
            self.add_grid(g, guv, flip=flip, crease_deg=crease_deg, ao_bias=ao_bias * 0.95)

    def transform_all(self, R_mat: np.ndarray, pre_translate: Optional[Sequence[float]] = None) -> None:
        if pre_translate is not None:
            tr = np.asarray(pre_translate, dtype=np.float32)[None, :]
            self.P = [p + tr for p in self.P]
        Rf = R_mat.astype(np.float32)
        self.P = [p @ Rf.T for p in self.P]
        self.N = [(n @ Rf.T) / np.maximum(np.linalg.norm(n @ Rf.T, axis=1, keepdims=True), 1e-9) for n in self.N]

    def finalize(self) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
        P_all = np.concatenate(self.P, axis=0).astype(np.float32)
        N_all = np.concatenate(self.N, axis=0).astype(np.float32)
        UV_all = np.concatenate(self.UV, axis=0).astype(np.float32)
        UV2_all = np.concatenate(self.UV2, axis=0).astype(np.float32)
        T_all = np.concatenate(self.T, axis=0).astype(np.int32)
        AO_all = np.concatenate(self.AO_BIAS, axis=0).astype(np.float32)
        return P_all, N_all, UV_all, UV2_all, T_all, AO_all


# ===========================================================================================================
# 2. CONCEPT SHEET EXTRACTION, SPINE UNWRAPPING & KURUNEVA `IKKI` 1K PBR ATLAS SYNTHESIZER
# ===========================================================================================================

class IkkiConceptExtractor:
    """Extracts, masks, spine-unwraps, de-lights, and classifies Kuruneva `Ikki` orthographic panels."""

    def __init__(self, sheet_path: Path = DEFAULT_CONCEPT_SHEET) -> None:
        if not sheet_path.is_file():
            raise FileNotFoundError(f"Missing Kuruneva Ikki concept sheet: {sheet_path}")
        self.sheet_rgb = np.asarray(Image.open(sheet_path).convert("RGB"), dtype=np.float32)

    def _segment_foreground(self, sub: np.ndarray, panel_key: str) -> np.ndarray:
        """Surgical foreground segmentation rejecting warm cream parchment, paper-grain bright flecks,
        cast drop-shadows, bowstring chord, and `FRONT` caption letters while retaining 100% of cool silver steel."""
        H, W, _ = sub.shape
        r, g, b = sub[..., 0], sub[..., 1], sub[..., 2]
        lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
        diff_bg = np.linalg.norm(sub - PARCHMENT_RGB[None, None, :], axis=-1)

        warmth = r - b  # Parchment warmth ~ +54; cool steel/silver ~ -6..+24
        is_cool_steel = (warmth < 28.0) & (lum > 92.0) & (np.abs(r - g) < 16.0)

        # Reject warm parchment bright paper flecks & faint warm drop-shadows
        is_paper_bright = (lum > 202.0) & (warmth > 24.0) & ((r - g) > 8.0) & ((r - g) < 32.0)
        ratio = sub / PARCHMENT_RGB[None, None, :]
        rm = ratio.mean(axis=-1)
        rs = ratio.max(axis=-1) - ratio.min(axis=-1)
        is_drop_shadow = (rm > 0.72) & (rm < 1.05) & (rs < 0.095) & (~is_cool_steel)

        fg = ((diff_bg > 27.0) | is_cool_steel) & (~is_paper_bright) & (~is_drop_shadow)

        # Panel-specific surgical masks (bowstring chord & caption text)
        if panel_key == "bow_front":
            # Mask horizontal bowstring at top (`y <= 8` across inner chord `x in [44..388]`)
            fg[:9, 44:max(45, W - 44)] = False
            # Mask "FRONT" caption at bottom-left (`y >= 42, x in [20..76]`)
            fg[42:, 20:76] = False
        elif panel_key == "katana_front":
            fg[34:, 20:68] = False  # Guarantee zero "FRONT" top-pixel bleed
        elif panel_key == "naginata_front":
            # Mask hanging tassel cords below shaft (`y >= 34` outside blade `x >= 136`) so shaft unwrap stays pure!
            fg[35:, 136:] = False

        fg = binary_closing(fg, structure=np.ones((3, 3), dtype=bool))
        dist_in = distance_transform_edt(fg)
        core_fg = dist_in >= 1.25
        if core_fg.sum() > 0.60 * max(int(fg.sum()), 1):
            return core_fg
        return fg

    def extract_panel(
        self,
        panel_key: str,
        out_w: int,
        out_h: int,
        unwrap_curved: bool = False,
        force_metal_u_ranges: Sequence[Tuple[float, float]] = (),
        force_lacquer: bool = False,
        is_wicker: bool = False,
    ) -> Dict[str, np.ndarray]:
        """Extract `(albedo_lin, normal_xyz, roughness, metallic, ao)` at `(out_h, out_w)`."""
        x0, y0, x1, y1 = PANEL_BOXES[panel_key]
        sub = self.sheet_rgb[y0:y1, x0:x1].copy()
        fg_clean = self._segment_foreground(sub, panel_key)

        # Voronoi nearest-foreground extrapolation across all background pixels -> ZERO parchment bleed!
        if fg_clean.any() and not fg_clean.all():
            _, nearest_idx = distance_transform_edt(~fg_clean, return_indices=True)
            filled_srgb = sub[nearest_idx[0], nearest_idx[1]].copy()
        else:
            filled_srgb = sub.copy()

        # Optional per-column vertical spine-straightening (`unwrap_curved=True`) for curved scabbards & gull-wing bow!
        if unwrap_curved and fg_clean.any():
            Hs, Ws, _ = filled_srgb.shape
            y_lo = np.zeros(Ws, dtype=np.float32)
            y_hi = np.full(Ws, float(Hs - 1), dtype=np.float32)
            valid_cols = np.zeros(Ws, dtype=bool)
            for ix in range(Ws):
                ys = np.where(fg_clean[:, ix])[0]
                if len(ys) >= 2:
                    # Reject vertical protrusions like hanging sageo loops via robust 8..92 percentile!
                    y_lo[ix] = float(np.percentile(ys, 6))
                    y_hi[ix] = float(np.percentile(ys, 94))
                    valid_cols[ix] = True
            if valid_cols.any():
                xs_all = np.arange(Ws, dtype=np.float32)
                y_lo = np.interp(xs_all, xs_all[valid_cols], y_lo[valid_cols])
                y_hi = np.interp(xs_all, xs_all[valid_cols], y_hi[valid_cols])
                y_lo = gaussian_filter(y_lo, sigma=4.5, mode="nearest")
                y_hi = gaussian_filter(y_hi, sigma=4.5, mode="nearest")
                span = np.maximum(y_hi - y_lo, 4.0)

                unwrapped = np.zeros((out_h, Ws, 3), dtype=np.float32)
                v_t = np.linspace(0.0, 1.0, out_h, dtype=np.float32)[:, None]
                y_src = np.clip(y_lo[None, :] + v_t * span[None, :], 0.0, float(Hs - 1.001))
                y_i0 = np.floor(y_src).astype(np.int32)
                y_i1 = np.minimum(y_i0 + 1, Hs - 1)
                wy = (y_src - y_i0)[..., None]
                x_idx = np.arange(Ws, dtype=np.int32)[None, :]
                unwrapped = (1.0 - wy) * filled_srgb[y_i0, x_idx] + wy * filled_srgb[y_i1, x_idx]
                im_up = Image.fromarray(np.clip(np.rint(unwrapped), 0, 255).astype(np.uint8), "RGB").resize(
                    (out_w, out_h), Image.LANCZOS
                )
            else:
                im_up = Image.fromarray(np.clip(np.rint(filled_srgb), 0, 255).astype(np.uint8), "RGB").resize(
                    (out_w, out_h), Image.LANCZOS
                )
        else:
            im_up = Image.fromarray(np.clip(np.rint(filled_srgb), 0, 255).astype(np.uint8), "RGB").resize(
                (out_w, out_h), Image.LANCZOS
            )

        srgb = np.asarray(im_up, dtype=np.float32) / 255.0

        # Gentle De-Lighting: remove broad vignette/cast bias while keeping rich Kuruneva green lacquer & gold contrast
        lum = 0.2126 * srgb[..., 0] + 0.7152 * srgb[..., 1] + 0.0722 * srgb[..., 2]
        sigma_y = max(6.0, out_h * 0.24)
        sigma_x = max(8.0, out_w * 0.20)
        illum_low = gaussian_filter(lum, sigma=(sigma_y, sigma_x), mode="nearest")
        target_mean = float(np.clip(np.median(lum), 0.22, 0.54))
        delight_gain = np.clip((target_mean / np.maximum(illum_low, 0.14)) ** 0.30, 0.82, 1.22)
        srgb_delit = np.clip(srgb * delight_gain[..., None], 0.0, 1.0)
        alb_lin = np.power(srgb_delit, 2.2).astype(np.float32)

        # Kuruneva `Ikki` Semantic Per-Pixel Material Classification:
        #   - Polished Steel Blades & Umbo Bosses (`metal=0.93, rough=0.22`)
        #   - Gold `Moreu` Scrollwork, Dharma Wheel & Brass Mounts (`metal=0.88..0.91, rough=0.27`)
        #   - Deep Forest-Green `Urushi` Lacquer Planks & Shafts (`metal=0.0, rough=0.22`)
        #   - Cream/Crimson/Green Diamond-Weave & Rattan Basketry (`metal=0.0, rough=0.80`)
        #   - Crimson Silk Cord Wraps (`metal=0.0, rough=0.46`)
        r_c, g_c, b_c = srgb_delit[..., 0], srgb_delit[..., 1], srgb_delit[..., 2]
        sat = np.maximum(np.maximum(r_c, g_c), b_c) - np.minimum(np.minimum(r_c, g_c), b_c)
        warm_01 = r_c - b_c

        # 1) Cool silver/steel detection
        steel_mask = (
            np.clip((0.12 - warm_01) / 0.09, 0.0, 1.0)
            * np.clip((0.15 - sat) / 0.10, 0.0, 1.0)
            * np.clip((lum - 0.25) / 0.16, 0.0, 1.0)
        )
        u_grid = (np.arange(out_w, dtype=np.float32)[None, :] + 0.5) / max(out_w, 1)
        for ua, ub in force_metal_u_ranges:
            in_u = ((u_grid >= ua) & (u_grid <= ub)).astype(np.float32)
            steel_mask = np.maximum(steel_mask, in_u * 0.95)

        # 2) Gold moreu scrollwork & brass mounts (`r > g > b`, warm golden yellow, distinct from crimson & pale rattan)
        gold_mask = (
            np.clip((r_c - 0.40) / 0.18, 0.0, 1.0)
            * np.clip((warm_01 - 0.19) / 0.14, 0.0, 1.0)
            * np.clip((0.20 - np.abs((r_c - g_c) - 0.09)) / 0.12, 0.0, 1.0)
            * (0.35 if is_wicker else 1.0)
        )

        # 3) Deep forest-green urushi lacquer (`g_c` dominant, dark-to-mid luminance -> glossy `rough=0.22`!)
        green_lacquer_mask = np.clip(((g_c - r_c) + 0.03) / 0.08, 0.0, 1.0) * np.clip((g_c - b_c - 0.04) / 0.10, 0.0, 1.0)
        if force_lacquer and not is_wicker:
            green_lacquer_mask = np.maximum(green_lacquer_mask, np.clip((0.36 - lum) / 0.18, 0.0, 0.85) * (1.0 - steel_mask))

        # 4) Crimson cord & diamond-weave / rattan basketry
        crimson_mask = np.clip(((r_c - g_c) - 0.16) / 0.12, 0.0, 1.0) * np.clip((r_c - 0.28) / 0.14, 0.0, 1.0)
        weave_mask = np.clip((lum - 0.48) / 0.18, 0.0, 1.0) * (1.0 - steel_mask) * (1.0 - 0.7 * gold_mask)
        if is_wicker:
            weave_mask = np.maximum(weave_mask, (1.0 - green_lacquer_mask * 0.65) * (1.0 - gold_mask) * 0.90)

        metallic = np.clip(np.maximum(steel_mask * 0.93, gold_mask * 0.88), 0.0, 0.94).astype(np.float32)

        non_metal_rough = (
            green_lacquer_mask * 0.22
            + crimson_mask * (1.0 - green_lacquer_mask) * 0.46
            + weave_mask * (1.0 - green_lacquer_mask) * 0.81
            + np.maximum(0.0, 1.0 - green_lacquer_mask - crimson_mask - weave_mask) * (0.78 if is_wicker else 0.34)
        )
        metal_rough = np.where(steel_mask >= gold_mask, 0.22, 0.28)
        roughness = metallic * metal_rough + (1.0 - metallic) * non_metal_rough
        roughness = np.clip(roughness + 0.04 * (0.5 - lum), 0.16, 0.90).astype(np.float32)

        # Multi-Scale OpenGL Tangent Normal Synthesis
        v_grid = (np.arange(out_h, dtype=np.float32)[:, None] + 0.5) / max(out_h, 1)
        TAU = 2.0 * math.pi
        if is_wicker:
            # Crisp horizontal over-under rattan basketry weave!
            warp = 0.5 + 0.5 * np.sin(TAU * u_grid * (out_w / 9.0) + math.pi * np.floor(v_grid * (out_h / 6.5)))
            weft = 0.5 + 0.5 * np.sin(TAU * v_grid * (out_h / 6.5))
            weave_hgt = 0.62 * warp + 0.38 * weft
        else:
            # Crisp diagonal tsuka-ito / diamond-weave braid relief!
            d1 = 0.5 + 0.5 * np.sin(TAU * (u_grid * (out_w / 7.5) + v_grid * (out_h / 7.5)))
            d2 = 0.5 + 0.5 * np.sin(TAU * (u_grid * (out_w / 7.5) - v_grid * (out_h / 7.5)))
            weave_hgt = 0.5 * (d1 + d2)

        lum_hi = lum - gaussian_filter(lum, sigma=3.2)
        # Raised gold moreu scrollwork + plank seam grooves + woven braid micro-relief!
        hgt_comp = np.clip(
            0.50 + 1.35 * lum_hi + 0.10 * gold_mask + 0.16 * weave_mask * (weave_hgt - 0.5),
            0.0,
            1.0,
        )
        nrm_art = _sobel_height_to_normal(hgt_comp.astype(np.float32), strength=3.2)

        lib_steel = load_library_pbr("metal.steel.brushed", size=256)
        lib_base = load_library_pbr("straw.reed.plaited" if is_wicker else "wood.mahogany", size=256)
        if lib_steel is not None and lib_steel.get("normal_xyz") is not None:
            n_st = _tile_sample_2d(lib_steel["normal_xyz"], out_h, out_w, max(1.0, out_w / 200.0), max(1.0, out_h / 200.0))
            nrm_art = np.where(metallic[..., None] > 0.45, _blend_rnm(nrm_art, n_st, 0.40), nrm_art)
        if lib_base is not None and lib_base.get("normal_xyz") is not None:
            n_wd = _tile_sample_2d(lib_base["normal_xyz"], out_h, out_w, max(1.0, out_w / 170.0), max(1.0, out_h / 170.0))
            w_str = 0.50 if is_wicker else 0.22  # Subtle wood grain under smooth glossy urushi lacquer!
            nrm_art = np.where(metallic[..., None] <= 0.45, _blend_rnm(nrm_art, n_wd, w_str), nrm_art)

        nrm_art /= np.maximum(np.linalg.norm(nrm_art, axis=-1, keepdims=True), 1e-6)
        ao_det = np.clip(0.89 + 0.26 * lum_hi, 0.62, 1.0).astype(np.float32)

        return {
            "albedo_lin": alb_lin,
            "normal_xyz": nrm_art.astype(np.float32),
            "roughness": roughness,
            "metallic": metallic,
            "ao": ao_det,
        }


def make_ikki_strip(
    lib_id: str,
    tint_hex: str,
    out_w: int,
    out_h: int,
    roughness: float,
    metallic: float = 0.0,
    rep_u: float = 4.0,
    rep_v: float = 1.5,
    extra_relief: str = "",
) -> Dict[str, np.ndarray]:
    """Synthesize a Kuruneva `Ikki` PBR material swatch strip backed by `core/materials/library/<lib_id>`."""
    col_lin = np.asarray(srgb_hex_to_lin(tint_hex), dtype=np.float32)
    alb = np.broadcast_to(col_lin[None, None, :], (out_h, out_w, 3)).copy()
    rgh = np.full((out_h, out_w), float(roughness), dtype=np.float32)
    met = np.full((out_h, out_w), float(metallic), dtype=np.float32)
    ao = np.ones((out_h, out_w), dtype=np.float32)
    nrm = np.dstack([np.zeros((out_h, out_w), np.float32), np.zeros((out_h, out_w), np.float32), np.ones((out_h, out_w), np.float32)])

    lib = load_library_pbr(lib_id, size=256)
    if lib is not None:
        if lib.get("chroma_mul") is not None:
            cm = _tile_sample_2d(lib["chroma_mul"], out_h, out_w, rep_u, rep_v)
            alb = np.clip(alb * (0.35 + 0.65 * cm), 0.0, 1.0)
        if lib.get("normal_xyz") is not None:
            ln = _tile_sample_2d(lib["normal_xyz"], out_h, out_w, rep_u, rep_v)
            n_w = 0.32 if extra_relief == "urushi_plank" else 0.78
            nrm = _blend_rnm(nrm, ln, n_w)
            grain = 0.92 + 0.15 * np.clip(ln[..., 0] * 0.5 + 0.5, 0.0, 1.0)
            alb = np.clip(alb * grain[..., None], 0.0, 1.0)
        if lib.get("roughness") is not None and extra_relief != "urushi_plank":
            lr = _tile_sample_2d(lib["roughness"], out_h, out_w, rep_u, rep_v)
            rgh = np.clip(0.68 * rgh + 0.32 * lr, 0.14, 0.94)
        if lib.get("ao") is not None:
            la = _tile_sample_2d(lib["ao"], out_h, out_w, rep_u, rep_v)
            ao = np.clip(0.45 + 0.55 * la, 0.55, 1.0)

    v = (np.arange(out_h, dtype=np.float32)[:, None] + 0.5) / max(out_h, 1)
    u = (np.arange(out_w, dtype=np.float32)[None, :] + 0.5) / max(out_w, 1)
    TAU = 2.0 * math.pi

    if extra_relief == "urushi_plank":
        # Deep forest-green mirror-gloss urushi lacquer (`rough=0.22`) with subtle plank bevel seams
        plank_seam = 1.0 - 0.35 * np.exp(-((np.sin(math.pi * u * 6.0) / 0.06) ** 2))
        hgt = plank_seam.astype(np.float32)
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(hgt, 2.2), 0.65)
        alb = np.clip(alb * (0.88 + 0.14 * plank_seam[..., None]), 0.0, 1.0)
        rgh = np.clip(rgh + 0.08 * (1.0 - plank_seam), 0.18, 0.34).astype(np.float32)
        ao = np.clip(ao * (0.78 + 0.22 * plank_seam), 0.55, 1.0).astype(np.float32)
    elif extra_relief == "hamon_steel":
        # Tempered Japanese/Kuruneva folded steel with wavy hamon temper line along +Z edge (`u ~ 0` and `u ~ 1`)!
        edge_prox = np.cos(TAU * u) * 0.5 + 0.5  # 1.0 at +Z cutting edge (`u=0/1`), 0.0 at -Z spine (`u=0.5`)
        wave = 0.08 * np.sin(TAU * v * 11.0) + 0.04 * np.sin(TAU * v * 23.0 + 1.1)
        yakiba = np.clip((edge_prox - (0.64 + wave)) / 0.08, 0.0, 1.0)
        bright_edge = np.asarray(srgb_hex_to_lin("#dde2e7"), dtype=np.float32)
        dark_ji = np.asarray(srgb_hex_to_lin("#9da5ae"), dtype=np.float32)
        alb = dark_ji[None, None, :] * (1.0 - yakiba[..., None]) + bright_edge[None, None, :] * yakiba[..., None]
        rgh = (0.26 * (1.0 - yakiba) + 0.18 * yakiba).astype(np.float32)
        met = np.full((out_h, out_w), 0.94, dtype=np.float32)
    elif extra_relief == "rattan_wrap":
        coils = 0.5 + 0.5 * np.sin(TAU * v * 18.0)
        strands = 0.5 + 0.5 * np.sin(TAU * u * 24.0)
        hgt = (0.72 * coils + 0.28 * strands).astype(np.float32)
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(hgt, 3.0), 0.78)
        alb = np.clip(alb * (0.84 + 0.28 * coils[..., None]), 0.0, 1.0)
        ao = np.clip(ao * (0.76 + 0.24 * coils), 0.50, 1.0).astype(np.float32)
    elif extra_relief == "silk_cord":
        twist = np.abs(np.sin(math.pi * (v * 14.0 + u * 3.0))) ** 0.65
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(twist.astype(np.float32), 2.8), 0.72)
        alb = np.clip(alb * (0.82 + 0.28 * twist[..., None]), 0.0, 1.0)
        ao = np.clip(ao * (0.76 + 0.24 * twist), 0.50, 1.0).astype(np.float32)
    elif extra_relief == "white_vane":
        # Crisp cream-white goose/swan feather fletching vanes with diagonal barbules & dark shaft shadow!
        barbs = 0.5 + 0.5 * np.sin(TAU * (v * 52.0 - u * 16.0))
        quill = np.exp(-(((u - 0.08) / 0.06) ** 2))
        cream_col = np.asarray(srgb_hex_to_lin("#ebe1c8"), dtype=np.float32)
        shade_col = np.asarray(srgb_hex_to_lin("#baa985"), dtype=np.float32)
        alb = (shade_col[None, None, :] * (1.0 - barbs[..., None] * 0.65) + cream_col[None, None, :] * (barbs[..., None] * 0.65))
        alb = np.clip(alb * (1.0 - 0.12 * quill[..., None]), 0.0, 1.0).astype(np.float32)
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(barbs.astype(np.float32), 2.6), 0.82)
        ao = np.clip(0.82 + 0.18 * barbs, 0.65, 1.0).astype(np.float32)

    return {"albedo_lin": alb, "normal_xyz": nrm, "roughness": rgh, "metallic": met, "ao": ao}


# Canonical 6-Band 1024x1024 Kuruneva `Ikki` Atlas Layout per Prop:
#   Band 0 (Hero Orthographic Panel):       y in [0 .. 544)    -> UV v in [0.004, 0.527]
#   Band 1 (Deep Forest-Green Urushi):      y in [544 .. 640)  -> UV v in [0.536, 0.620]
#   Band 2 (Sculpted Gold / Brass Rinbo):   y in [640 .. 736)  -> UV v in [0.630, 0.714]
#   Band 3 (Tempered / Brushed Steel):      y in [736 .. 832)  -> UV v in [0.724, 0.808]
#   Band 4 (Pale Rattan / Coiled Wicker):   y in [832 .. 928)  -> UV v in [0.818, 0.902]
#   Band 5 (Crimson / Sageo Silk / Vane):   y in [928 .. 1024) -> UV v in [0.912, 0.995]
UV_HERO    = (0.004, 0.004, 0.996, 0.527)
UV_LACQUER = (0.010, 0.536, 0.990, 0.620)
UV_BRASS   = (0.010, 0.630, 0.990, 0.714)
UV_STEEL   = (0.010, 0.724, 0.990, 0.808)
UV_RATTAN  = (0.010, 0.818, 0.990, 0.902)
UV_SILK    = (0.010, 0.912, 0.990, 0.995)


def hero_sub_uv(u_lo: float, u_hi: float, v_lo: float = 0.0, v_hi: float = 1.0) -> Tuple[float, float, float, float]:
    hu0, hv0, hu1, hv1 = UV_HERO
    return (
        hu0 + u_lo * (hu1 - hu0),
        hv0 + v_lo * (hv1 - hv0),
        hu0 + u_hi * (hu1 - hu0),
        hv0 + v_hi * (hv1 - hv0),
    )


def build_ikki_prop_atlas(
    extractor: IkkiConceptExtractor,
    panel_key: str,
    unwrap_curved: bool = False,
    force_metal_u_ranges: Sequence[Tuple[float, float]] = (),
    force_lacquer: bool = True,
    is_wicker: bool = False,
    lacquer_hex: str = "#1e4220",
    brass_hex: str = "#d2a84a",
    steel_hex: str = "#c6cdd4",
    steel_relief: str = "hamon_steel",
    rattan_hex: str = "#cbb27c",
    silk_lib: str = "cloth.silk",
    silk_hex: str = "#961e1a",
    silk_rough: float = 0.44,
    silk_relief: str = "silk_cord",
) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Assemble full `1024x1024` `(albedo_lin, normal_xyz, orm_1024)` for a Kuruneva `Ikki` prop."""
    H = W = TEX_SIZE
    alb = np.zeros((H, W, 3), dtype=np.float32)
    nrm = np.zeros((H, W, 3), dtype=np.float32)
    nrm[..., 2] = 1.0
    orm = np.zeros((H, W, 3), dtype=np.float32)
    orm[..., 0] = 1.0
    orm[..., 1] = 0.50

    strips = [
        (0, 544, extractor.extract_panel(
            panel_key, W, 544,
            unwrap_curved=unwrap_curved,
            force_metal_u_ranges=force_metal_u_ranges,
            force_lacquer=force_lacquer,
            is_wicker=is_wicker,
        )),
        (544, 640, make_ikki_strip("wood.mahogany", lacquer_hex, W, 96, roughness=0.22, metallic=0.0, rep_u=5.0, rep_v=1.2, extra_relief="urushi_plank")),
        (640, 736, make_ikki_strip("metal.brass", brass_hex, W, 96, roughness=0.27, metallic=0.91, rep_u=4.0, rep_v=1.2)),
        (736, 832, make_ikki_strip("metal.steel.brushed", steel_hex, W, 96, roughness=0.23, metallic=0.93, rep_u=4.0, rep_v=1.2, extra_relief=steel_relief)),
        (832, 928, make_ikki_strip("straw.reed.plaited", rattan_hex, W, 96, roughness=0.72, metallic=0.0, rep_u=6.0, rep_v=1.5, extra_relief="rattan_wrap")),
        (928, 1024, make_ikki_strip(silk_lib, silk_hex, W, 96, roughness=silk_rough, metallic=0.0, rep_u=5.0, rep_v=1.5, extra_relief=silk_relief)),
    ]
    for y0, y1, st in strips:
        alb[y0:y1] = st["albedo_lin"]
        nrm[y0:y1] = st["normal_xyz"]
        orm[y0:y1, :, 0] = st["ao"]
        orm[y0:y1, :, 1] = st["roughness"]
        orm[y0:y1, :, 2] = st["metallic"]

    return alb, nrm, orm


def bake_prop_3d_ao_into_orm(
    P: np.ndarray,
    N: np.ndarray,
    UV: np.ndarray,
    ao_bias: np.ndarray,
    orm_1024: np.ndarray,
) -> np.ndarray:
    """Bake real 3D `cKDTree` cavity/contact Ambient Occlusion across all sculpted parts into `512x512` ORM.r!"""
    ao_512 = 0.25 * (orm_1024[0::2, 0::2, 0] + orm_1024[1::2, 0::2, 0] + orm_1024[0::2, 1::2, 0] + orm_1024[1::2, 1::2, 0])
    rgh_512 = 0.25 * (orm_1024[0::2, 0::2, 1] + orm_1024[1::2, 0::2, 1] + orm_1024[0::2, 1::2, 1] + orm_1024[1::2, 1::2, 1])
    met_512 = 0.25 * (orm_1024[0::2, 0::2, 2] + orm_1024[1::2, 0::2, 2] + orm_1024[0::2, 1::2, 2] + orm_1024[1::2, 1::2, 2])

    if len(P) >= 16:
        tree = cKDTree(P)
        k_q = min(20, len(P))
        dists, idxs = tree.query(P, k=k_q, distance_upper_bound=0.045)
        if k_q > 1:
            d_nb = dists[:, 1:]
            i_nb = idxs[:, 1:]
            valid = np.isfinite(d_nb) & (d_nb > 2e-4) & (i_nb < len(P))
            safe_i = np.where(valid, i_nb, 0)
            diff = P[safe_i] - P[:, None, :]
            dir_nb = diff * np.where(valid, 1.0 / np.maximum(d_nb, 2e-4), 0.0)[..., None]
            cos_up = np.sum(dir_nb * N[:, None, :], axis=-1)
            n_dot = np.sum(N[safe_i] * N[:, None, :], axis=-1)
            occ = np.where(valid & (cos_up > 0.16) & (n_dot < 0.78), np.clip(cos_up - 0.12, 0.0, 1.0) * np.exp(-d_nb / 0.018), 0.0)
            v_ao = np.clip((1.0 - 0.55 * occ.mean(axis=1)) * ao_bias, 0.38, 1.0).astype(np.float32)

            ao_splat = np.ones((ORM_SIZE, ORM_SIZE), dtype=np.float32)
            ux = np.clip((UV[:, 0] * (ORM_SIZE - 1)).astype(np.int32), 0, ORM_SIZE - 1)
            vy = np.clip((UV[:, 1] * (ORM_SIZE - 1)).astype(np.int32), 0, ORM_SIZE - 1)
            np.minimum.at(ao_splat, (vy, ux), v_ao)
            ao_smooth = gaussian_filter(ao_splat, sigma=2.2)
            ao_512 = np.clip(ao_512 * (0.25 + 0.75 * ao_smooth), 0.28, 1.0)

    return np.dstack([ao_512, np.clip(rgh_512, 0.08, 0.98), np.clip(met_512, 0.0, 1.0)]).astype(np.float32)


def pack_native_prop_glb(
    prop_id: str,
    mesh: SculptMesh,
    alb_lin: np.ndarray,
    nrm_xyz: np.ndarray,
    orm_1024: np.ndarray,
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Sequence[float], float, float, SculptMesh, SculptMesh]] = None,
) -> Dict[str, Any]:
    """Pack binary glTF 2.0 (`<= 580 KB`) with 1K JPEG Q95 Albedo/Normal + 512 ORM + Lengyel `TANGENT` + `TEXCOORD_1` (`UV2`),
    plus optional 3-node Verlet `Tassel_0 -> Tassel_0_tip` hierarchy."""
    GODOT_PROPS_DIR.mkdir(parents=True, exist_ok=True)

    mesh_parts: List[Tuple[str, np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]] = []
    P0, N0, UV0, UV2_0, T0, AO0 = mesh.finalize()
    TAN0 = compute_lengyel_tangents(P0, N0, UV0, T0)
    mesh_parts.append((prop_id, P0, N0, TAN0, UV0, UV2_0, T0))

    P_ao_list = [P0]
    N_ao_list = [N0]
    UV_ao_list = [UV0]
    AO_b_list = [AO0]

    if tassel_spec is not None:
        attach_xyz, l1_val, l2_val, m_seg1, m_seg2 = tassel_spec
        P1, N1, UV1, UV2_1, T1, AO1 = m_seg1.finalize()
        TAN1 = compute_lengyel_tangents(P1, N1, UV1, T1)
        mesh_parts.append(("Tassel_0_mesh", P1, N1, TAN1, UV1, UV2_1, T1))

        P2, N2, UV2_m, UV2_2, T2, AO2 = m_seg2.finalize()
        TAN2 = compute_lengyel_tangents(P2, N2, UV2_m, T2)
        mesh_parts.append(("Tassel_0_tip_mesh", P2, N2, TAN2, UV2_m, UV2_2, T2))

        att = np.asarray(attach_xyz, dtype=np.float32)
        P_ao_list.extend([P1 + att[None, :], P2 + (att + np.array([0.0, 0.0, float(l1_val)], dtype=np.float32))[None, :]])
        N_ao_list.extend([N1, N2])
        UV_ao_list.extend([UV1, UV2_m])
        AO_b_list.extend([AO1, AO2])

    orm_512 = bake_prop_3d_ao_into_orm(
        np.concatenate(P_ao_list, axis=0),
        np.concatenate(N_ao_list, axis=0),
        np.concatenate(UV_ao_list, axis=0),
        np.concatenate(AO_b_list, axis=0),
        orm_1024,
    )

    srgb_u8 = np.rint(np.power(np.clip(alb_lin, 0.0, 1.0), 1.0 / 2.2) * 255.0).astype(np.uint8)
    nrm_u8 = np.rint(np.clip(nrm_xyz * 0.5 + 0.5, 0.0, 1.0) * 255.0).astype(np.uint8)
    orm_u8 = np.rint(np.clip(orm_512, 0.0, 1.0) * 255.0).astype(np.uint8)

    alb_pil = Image.fromarray(srgb_u8, "RGB")
    nrm_pil = Image.fromarray(nrm_u8, "RGB")
    orm_pil = Image.fromarray(orm_u8, "RGB")

    q_steps = [
        (95, 95, 95, 0.0),
        (93, 92, 92, 0.28),
        (90, 88, 90, 0.40),
        (87, 84, 86, 0.50),
        (84, 79, 83, 0.62),
        (80, 74, 78, 0.74),
        (76, 70, 75, 0.86),
    ]

    glb_bytes = b""
    total_tris = sum(len(mp[6]) for mp in mesh_parts)
    for qa, qn, qo, n_blur in q_steps:
        bvs: List[Dict[str, Any]] = []
        accs: List[Dict[str, Any]] = []
        blobs: List[bytes] = []

        def _put_arr(arr: np.ndarray, ctype: int, vtype: str, target: int, minmax: bool = False, norm: bool = False) -> int:
            ac = np.ascontiguousarray(arr)
            raw = ac.tobytes()
            bv_i = len(bvs)
            bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw), "target": target})
            blobs.append(raw)
            a_d: Dict[str, Any] = {"bufferView": bv_i, "componentType": ctype, "count": len(ac), "type": vtype}
            if norm:
                a_d["normalized"] = True
            if minmax:
                a_d["min"] = [float(x) for x in ac.min(axis=0)]
                a_d["max"] = [float(x) for x in ac.max(axis=0)]
            ai = len(accs)
            accs.append(a_d)
            return ai

        gltf_meshes: List[Dict[str, Any]] = []
        for m_name, Pm, Nm, TANm, UVm, UV2m, Tm in mesh_parts:
            ai_p = _put_arr(Pm, 5126, "VEC3", 34962, minmax=True)
            ai_n = _put_arr(Nm, 5126, "VEC3", 34962)
            ai_t = _put_arr(TANm, 5126, "VEC4", 34962)
            uv_u16 = np.rint(np.clip(UVm, 0.0, 1.0) * 65535.0).astype(np.uint16)
            ai_u = _put_arr(uv_u16, 5123, "VEC2", 34962, norm=True)
            # Compact signed normalized INT16 or FLOAT32 for TEXCOORD_1 (`UV2`): use FLOAT32 if budget allows, INT16 fallback
            if qa >= 90 and len(Pm) <= 4500:
                ai_uv2 = _put_arr(UV2m.astype(np.float32), 5126, "VEC2", 34962)
            else:
                uv2_i16 = np.rint(np.clip(UV2m, -1.0, 1.0) * 32767.0).astype(np.int16)
                ai_uv2 = _put_arr(uv2_i16, 5122, "VEC2", 34962, norm=True)
            if len(Pm) < 65535:
                ai_i = _put_arr(Tm.reshape(-1).astype(np.uint16), 5123, "SCALAR", 34963)
            else:
                ai_i = _put_arr(Tm.reshape(-1).astype(np.uint32), 5125, "SCALAR", 34963)

            gltf_meshes.append({
                "name": m_name,
                "primitives": [{
                    "attributes": {
                        "POSITION": ai_p,
                        "NORMAL": ai_n,
                        "TANGENT": ai_t,
                        "TEXCOORD_0": ai_u,
                        "TEXCOORD_1": ai_uv2,
                    },
                    "indices": ai_i,
                    "material": 0,
                }],
            })

        images: List[Dict[str, Any]] = []
        textures: List[Dict[str, Any]] = []

        def _put_jpg(im: Image.Image, q: int, tag: str, subsampling: int = 2) -> int:
            buf = io.BytesIO()
            im.save(buf, "JPEG", quality=q, subsampling=subsampling, optimize=True)
            raw = buf.getvalue()
            bv_i = len(bvs)
            bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
            blobs.append(raw)
            im_i = len(images)
            images.append({"bufferView": bv_i, "mimeType": "image/jpeg", "name": f"{prop_id}_{tag}"})
            tx_i = len(textures)
            textures.append({"sampler": 0, "source": im_i})
            return tx_i

        nrm_use = nrm_pil.filter(ImageFilter.GaussianBlur(radius=n_blur)) if n_blur > 0.0 else nrm_pil
        tx_alb = _put_jpg(alb_pil, qa, "baseColor", subsampling=1 if qa >= 93 else 2)
        tx_orm = _put_jpg(orm_pil, qo, "orm", subsampling=0)
        tx_nrm = _put_jpg(nrm_use, qn, "normal", subsampling=1 if qn >= 93 else 2)

        mat_def = {
            "name": f"prop.{prop_id}",
            "doubleSided": True,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": tx_alb},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": tx_orm},
            },
            "occlusionTexture": {"index": tx_orm, "strength": 0.92},
            "normalTexture": {"index": tx_nrm, "scale": 0.95},
        }

        if tassel_spec is not None:
            attach_xyz, l1_val, l2_val, _, _ = tassel_spec
            nodes_list: List[Dict[str, Any]] = [
                {"name": prop_id, "mesh": 0, "children": [1]},
                {
                    "name": "Tassel_0",
                    "mesh": 1,
                    "translation": [round(float(x), 5) for x in attach_xyz],
                    "children": [2],
                    "extras": {"l1": round(float(l1_val), 4), "l2": round(float(l2_val), 4)},
                },
                {
                    "name": "Tassel_0_tip",
                    "mesh": 2,
                    "translation": [0.0, 0.0, round(float(l1_val), 5)],
                },
            ]
        else:
            nodes_list = [{"name": prop_id, "mesh": 0}]

        off = 0
        packed: List[bytes] = []
        for k_i, raw in enumerate(blobs):
            pad = (-off) % 4
            if pad:
                packed.append(b"\0" * pad)
                off += pad
            bvs[k_i]["byteOffset"] = off
            bvs[k_i]["byteLength"] = len(raw)
            packed.append(raw)
            off += len(raw)
        binb = b"".join(packed) + b"\0" * ((-off) % 4)

        gltf_j = {
            "asset": {"version": "2.0", "generator": "Krator Kuruneva Ikki Hybrid 2D-to-3D Compiler"},
            "scene": 0,
            "scenes": [{"nodes": [0]}],
            "nodes": nodes_list,
            "meshes": gltf_meshes,
            "materials": [mat_def],
            "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}],
            "images": images,
            "textures": textures,
            "bufferViews": bvs,
            "accessors": accs,
            "buffers": [{"byteLength": len(binb)}],
        }
        js = json.dumps(gltf_j, separators=(",", ":")).encode("utf-8")
        js += b" " * ((-len(js)) % 4)
        glb_bytes = (
            struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
            + struct.pack("<II", len(js), 0x4E4F534A) + js
            + struct.pack("<II", len(binb), 0x004E4942) + binb
        )
        if len(glb_bytes) <= MAX_GLB_BYTES:
            break

    assert len(glb_bytes) <= MAX_GLB_BYTES, f"{prop_id}.glb exceeded 580 KB ({len(glb_bytes) / 1024.0:.1f} KB)"
    out_path = GODOT_PROPS_DIR / f"{prop_id}.glb"
    out_path.write_bytes(glb_bytes)

    rec = dict(prop_meta)
    rec["id"] = prop_id
    rec.setdefault("name", rec["label"])
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["people"] = CULTURE_ID
    rec["culture_label"] = CULTURE_LABEL
    rec["subset"] = SUBSET_LABEL
    rec["godot_native"] = True

    span = np.ptp(P0, axis=0).round(3).tolist()
    extra_tag = " + Tassel_0->Tassel_0_tip" if tassel_spec is not None else ""
    print(f"  [OK] {prop_id:28s} | {rec['hand']} | {rec['kind']:8s} | {total_tris:4d} tris | span={span} | {len(glb_bytes)/1024.0:5.1f} KB{extra_tag}")
    return rec


# ===========================================================================================================
# 3. SHARED KURUNEVA `IKKI` SCULPTED HARDWARE HELPERS (CORD WRAPS, CURVED BLADES, SAGEO, DHARMA WHEEL, REAR GRIP)
# ===========================================================================================================

def _add_cord_whipping_rings(
    mesh: SculptMesh,
    y_start: float,
    y_end: float,
    rx_base: float,
    rz_base: float,
    n_turns: int = 5,
    r_cord: float = 0.0028,
    z_center_fn: Optional[Callable[[float], float]] = None,
    uv_rect: Tuple[float, float, float, float] = UV_SILK,
) -> None:
    """Sculpt a crisp 3D multi-turn corrugated cord whipping sleeve in a single watertight grid (lean vertex budget + zero hidden caps!)."""
    if abs(y_end - y_start) < 1e-5 or n_turns <= 1:
        yc = 0.5 * (y_start + y_end)
        zc = z_center_fn(float(yc)) if z_center_fn is not None else 0.0
        ring_pts = [
            [math.cos(k * 2.0 * math.pi / 14.0) * (rx_base + r_cord * 0.65), float(yc), zc + math.sin(k * 2.0 * math.pi / 14.0) * (rz_base + r_cord * 0.65)]
            for k in range(15)
        ]
        mesh.add_tube_path(ring_pts, r_cord, uv_rect, n_sides=6, cap_ends=False, ao_bias=0.88)
        return

    n_rows = 2 * n_turns + 3
    n_seg = 16
    pts = np.zeros((n_rows, n_seg + 1, 3), dtype=np.float32)
    uvs = np.zeros((n_rows, n_seg + 1, 2), dtype=np.float32)
    u0, v0, u1, v1 = uv_rect
    span = y_end - y_start
    for i in range(n_rows):
        if i == 0:
            yv = y_start - r_cord * 0.35
            dr = -0.0003
        elif i == n_rows - 1:
            yv = y_end + r_cord * 0.35
            dr = -0.0003
        else:
            ti = (i - 1) / float(2 * n_turns)
            yv = y_start + ti * span
            # Alternating proud cord crests and tight inter-strand grooves!
            is_crest = ((i - 1) % 2 == 1)
            dr = r_cord * (0.95 if is_crest else 0.28)
        zc = z_center_fn(float(yv)) if z_center_fn is not None else 0.0
        tv = i / float(n_rows - 1)
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            pts[i, j] = (math.cos(ang) * (rx_base + dr), float(yv), zc + math.sin(ang) * (rz_base + dr))
            uvs[i, j] = (u0 + (j / float(n_seg)) * (u1 - u0), v0 + tv * (v1 - v0))
    mesh.add_grid(pts, uvs, crease_deg=38.0, ao_bias=0.89, closed_cols=True)


def _add_shinogi_curved_blade(
    mesh: SculptMesh,
    stations_yzwt: Sequence[Tuple[float, float, float, float, float]],
    uv_rect: Tuple[float, float, float, float] = UV_STEEL,
) -> None:
    """Sculpt a razor-crisp single-edged Japanese/Kuruneva *shinogi-zukuri* blade (`+Y` tip, **convex cutting edge strictly `+Z`**).
    Each station is `(y, z_spine, z_edge, half_thick_shinogi_x, fuller_depth_x)`:
      - `z_edge > z_spine` so cutting edge (`ha`) faces strictly `+Z` and back spine (`mune`) faces `-Z`!
      - Distinct `shinogi` bevel ridge at `32%` from `-Z` spine + optional spine fuller (`bo-hi`)!
    """
    R_cnt = len(stations_yzwt)
    C_cnt = 9
    pts = np.zeros((R_cnt, C_cnt, 3), dtype=np.float32)
    uvs = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
    u0, v0, u1, v1 = uv_rect
    y_min = stations_yzwt[0][0]
    y_max = stations_yzwt[-1][0]

    for i, (yv, z_sp, z_ed, hx, f_dep) in enumerate(stations_yzwt):
        tv = (yv - y_min) / max(y_max - y_min, 1e-6)
        w = max(0.0006, z_ed - z_sp)
        z_shinogi = z_sp + 0.32 * w       # Classic shinogi ridge line
        z_fuller = z_sp + 0.16 * w        # Spine fuller groove along mune-side flat
        hx_mune = hx * 0.72               # Peaked iori-mune spine shoulder
        hx_full = max(0.0006, hx - f_dep) # Recessed bo-hi fuller floor

        ring = [
            (0.0, yv, z_ed),              # 0: Razor +Z convex cutting edge (ha) -> u=0.0 (yakiba hamon!)
            (+hx, yv, z_shinogi),         # 1: +X shinogi bevel ridge
            (+hx_full, yv, z_fuller),     # 2: +X fuller groove / shinogi-ji flat
            (+hx_mune, yv, z_sp + 0.04 * w),  # 3: +X mune shoulder
            (0.0, yv, z_sp),              # 4: -Z peaked iori-mune spine ridge -> u=0.5
            (-hx_mune, yv, z_sp + 0.04 * w),  # 5: -X mune shoulder
            (-hx_full, yv, z_fuller),     # 6: -X fuller groove / shinogi-ji flat
            (-hx, yv, z_shinogi),         # 7: -X shinogi bevel ridge
            (0.0, yv, z_ed),              # 8: Wrap back to +Z cutting edge -> u=1.0 (yakiba hamon!)
        ]
        u_coords = [0.02, 0.24, 0.36, 0.45, 0.50, 0.55, 0.64, 0.76, 0.98]
        for j in range(C_cnt):
            pts[i, j] = ring[j]
            uvs[i, j] = (u0 + u_coords[j] * (u1 - u0), v0 + tv * (v1 - v0))

    # Low crease_deg=22 deg keeps the +Z edge, +-X shinogi ridges, and -Z mune spine crisp!
    mesh.add_grid(pts, uvs, crease_deg=22.0, ao_bias=0.98, closed_cols=True)


def _add_sageo_knot_on_kurikata(
    mesh: SculptMesh,
    y_kuri: float,
    z_spine: float,
    rx_saya: float,
    uv_lacquer: Tuple[float, float, float, float],
    uv_green_silk: Tuple[float, float, float, float],
) -> None:
    """Sculpt a real 3D lacquered *kurikata* cleat + double-looped green silk *sageo* bow knot & twin hanging tails on `-Z`!"""
    # 1. Sculpted 3D Kurikata cord-cleat block on -Z spine
    mesh.add_oriented_box(
        center=(0.0, y_kuri, z_spine - 0.0055),
        ax_u=(0.0, 1.0, 0.0),
        ax_v=(1.0, 0.0, 0.0),
        ax_w=(0.0, 0.0, -1.0),
        half_uvw=(0.015, 0.0065, 0.0065),
        uv_rect=uv_lacquer,
        crease_deg=34.0,
        ao_bias=0.88,
    )
    # 2. Wrap-around sageo binding bands around the scabbard (`3` parallel silk cord wraps)
    for dy in (-0.006, 0.0, +0.006):
        ring_p = [
            [math.cos(a) * (rx_saya + 0.0024), y_kuri + dy, (z_spine + 0.021) + math.sin(a) * 0.0235]
            for a in np.linspace(0.0, 2.0 * math.pi, 19)
        ]
        mesh.add_tube_path(ring_p, 0.0030, uv_green_silk, n_sides=7, cap_ends=False, ao_bias=0.86)

    # 3. Left & Right horizontal bow loops along `-Z` spine (matching `katana_scabbard` & `dha_scabbard` drawings!)
    for sgn_y in (-1.0, 1.0):
        loop_pts = [
            [0.000, y_kuri + sgn_y * 0.004, z_spine - 0.011],
            [0.004 * sgn_y, y_kuri + sgn_y * 0.024, z_spine - 0.016],
            [0.002 * sgn_y, y_kuri + sgn_y * 0.044, z_spine - 0.014],
            [-0.003 * sgn_y, y_kuri + sgn_y * 0.042, z_spine - 0.008],
            [0.000, y_kuri + sgn_y * 0.008, z_spine - 0.009],
        ]
        mesh.add_tube_path(loop_pts, 0.0038, uv_green_silk, n_sides=8, scale_nb=(1.45, 0.72), cap_ends=True, ao_bias=0.88)

    # 4. Central knot collar + Twin hanging silk ribbon tails draping across `+X`/`-X` toward `+Z`!
    knot_ring = [
        [math.cos(a) * 0.0065, y_kuri + math.sin(a) * 0.0075, z_spine - 0.012]
        for a in np.linspace(0.0, 2.0 * math.pi, 13)
    ]
    mesh.add_tube_path(knot_ring, 0.0038, uv_green_silk, n_sides=7, cap_ends=False, ao_bias=0.86)

    for sgn_y, sx_bias in ((-1.0, +1.0), (+1.0, -1.0)):
        tail_pts = [
            [sx_bias * 0.005, y_kuri + sgn_y * 0.005, z_spine - 0.011],
            [sx_bias * (rx_saya + 0.0045), y_kuri + sgn_y * 0.011, z_spine + 0.010],
            [sx_bias * (rx_saya + 0.0042), y_kuri + sgn_y * 0.016, z_spine + 0.036],
            [sx_bias * 0.006, y_kuri + sgn_y * 0.020, z_spine + 0.060],
        ]
        mesh.add_tube_path(
            tail_pts,
            [0.0036, 0.0042, 0.0048, 0.0052],
            uv_green_silk,
            n_sides=8,
            scale_nb=(1.55, 0.65),
            cap_ends=True,
            ao_bias=0.90,
        )


def _add_3d_dharma_wheel(
    mesh: SculptMesh,
    cx: float,
    cy: float,
    r_wheel: float,
    camber_fn: Callable[[float, float], float],
    thick: float,
    uv_brass: Tuple[float, float, float, float] = UV_BRASS,
) -> None:
    """Sculpt a real 3D 8-spoke golden Dharma wheel (*rinbo*, `metal=0.91, rough=0.27`) standing proud on the shield front!
    Includes: turned lotus hub + dome finial, circular outer felloe rim ring, and 8 turned baluster spokes with external vajra tips."""
    z_surf = lambda x, y: camber_fn(x, y) + 0.5 * thick

    # 1. Outer circular felloe rim hugging the cambered shield surface
    r_felloe = r_wheel * 0.80
    felloe_pts = []
    for k in range(37):
        ang = (k % 36) * (2.0 * math.pi / 36.0)
        px = cx + r_felloe * math.cos(ang)
        py = cy + r_felloe * math.sin(ang)
        felloe_pts.append([px, py, z_surf(px, py) + 0.0048])
    mesh.add_tube_path(felloe_pts, 0.0056, uv_brass, n_sides=9, scale_nb=(1.15, 0.88), cap_ends=False, ao_bias=0.92)

    # Inner concentric lotus ring around hub
    r_hub = r_wheel * 0.24
    hub_ring_pts = []
    for k in range(25):
        ang = (k % 24) * (2.0 * math.pi / 24.0)
        px = cx + r_hub * math.cos(ang)
        py = cy + r_hub * math.sin(ang)
        hub_ring_pts.append([px, py, z_surf(px, py) + 0.0055])
    mesh.add_tube_path(hub_ring_pts, 0.0042, uv_brass, n_sides=8, cap_ends=False, ao_bias=0.90)

    # Central raised golden hub boss
    mesh.add_dome_rivet((cx, cy, z_surf(cx, cy) + 0.001), (0.0, 0.0, 1.0), r_hub * 0.92, 0.0125, uv_brass, n_seg=14)

    # 2. 8 Sculpted Baluster Spokes + Projecting Outer Lotus-Bud Vajra Finials (at 0, 45, 90, ..., 315 deg — strictly upright!)
    for ks in range(8):
        ang = ks * (math.pi / 4.0)
        ca, sa = math.cos(ang), math.sin(ang)
        spoke_r_fracs = [0.18, 0.34, 0.50, 0.66, 0.80, 0.89, 0.96, 1.03]
        spoke_radii = [0.0034, 0.0042, 0.0050, 0.0040, 0.0038, 0.0052, 0.0040, 0.0014]
        s_pts = []
        for rf in spoke_r_fracs:
            px = cx + (r_wheel * rf) * ca
            py = cy + (r_wheel * rf) * sa
            s_pts.append([px, py, z_surf(px, py) + 0.0046])
        mesh.add_tube_path(s_pts, spoke_radii, uv_brass, n_sides=8, cap_ends=True, ao_bias=0.91)


def _add_ikki_shield_rear_grip(
    mesh: SculptMesh,
    width_x: float,
    height_y: float,
    camber_fn: Callable[[float, float], float],
    thick: float,
    handle_half_y: float = 0.088,
    batten_x_frac: float = 0.27,
    batten_h_frac: float = 0.78,
) -> float:
    """Sculpt the exact Kuruneva `Ikki` rear shield hardware seen in all 5 `SIDE` views:
    2 vertical lacquered hardwood backing battens + 2 flanged brass standoff posts + stout pale rattan-wrapped vertical grip bar!
    Returns `z_grip` center in canonical `(u_x, u_y, u_z)` space before `R_SHIELD_CANON`."""
    bx_off = width_x * batten_x_frac
    bh_half = 0.5 * height_y * batten_h_frac
    bw_half = 0.016
    bt_half = 0.0050

    # 1. Two vertical green-lacquered wooden reinforcement battens on `-u_z` back face
    for sx in (-1.0, 1.0):
        cx = sx * bx_off

        def _b_camber(u_loc: float, v_loc: float, _cx: float = cx) -> float:
            return -camber_fn(_cx + u_loc, v_loc)

        mesh.add_oriented_box(
            center=(cx, 0.0, -(0.5 * thick + bt_half - 0.001)),
            ax_u=(1.0, 0.0, 0.0),
            ax_v=(0.0, 1.0, 0.0),
            ax_w=(0.0, 0.0, -1.0),
            half_uvw=(bw_half, bh_half, bt_half),
            uv_rect=UV_LACQUER,
            camber_fn=_b_camber,
            subdiv_uv=(2, 9),
            crease_deg=32.0,
            ao_bias=0.90,
        )
        for vy_f in (-0.70, 0.0, +0.70):
            ry = vy_f * bh_half
            rz = camber_fn(cx, ry) - (0.5 * thick + 2.0 * bt_half - 0.001)
            mesh.add_dome_rivet((cx, ry, rz), (0.0, 0.0, -1.0), 0.0048, 0.0032, UV_BRASS, n_seg=8)

    # 2. Stout Rattan-Wrapped Vertical Grip Bar + Top/Bottom Brass Flanged Standoff Posts (exact SIDE profile!)
    z_back_ctr = camber_fn(0.0, 0.0) - 0.5 * thick
    handle_clear = 0.048  # 4.8 cm forearm/knuckle clearance -> zero LeftForeArm clipping!
    z_grip = z_back_ctr - handle_clear
    hy = handle_half_y

    for sgn_y in (-1.0, 1.0):
        py_p = sgn_y * hy
        z_board = camber_fn(0.0, py_p) - 0.5 * thick
        # Brass base mounting plate on rear board
        mesh.add_oriented_box(
            center=(0.0, py_p, z_board - 0.003),
            ax_u=(1.0, 0.0, 0.0),
            ax_v=(0.0, 1.0, 0.0),
            ax_w=(0.0, 0.0, -1.0),
            half_uvw=(0.024, 0.016, 0.0035),
            uv_rect=UV_BRASS,
            crease_deg=28.0,
            ao_bias=0.88,
        )
        for sx_r in (-0.015, +0.015):
            mesh.add_dome_rivet((sx_r, py_p, z_board - 0.0065), (0.0, 0.0, -1.0), 0.0042, 0.0030, UV_BRASS, n_seg=8)

        # Horizontal/angled rattan-wrapped standoff strut from rear board to grip bar corner + brass elbow collar!
        strut_pts = [
            [0.0, py_p * 1.04, z_board + 0.002],
            [0.0, py_p * 1.01, 0.5 * (z_board + z_grip)],
            [0.0, py_p * 0.96, z_grip],
        ]
        mesh.add_tube_path(strut_pts, [0.0135, 0.0120, 0.0135], UV_RATTAN, n_sides=10, cap_ends=True, ao_bias=0.90)
        # Brass elbow cap ring at corner `(0, py_p * 0.96, z_grip)`
        elbow_pts = [
            [0.0, py_p * 1.06, z_grip],
            [0.0, py_p * 0.86, z_grip],
        ]
        mesh.add_tube_path(elbow_pts, [0.0152, 0.0152], UV_BRASS, n_sides=10, cap_ends=True, ao_bias=0.92)

    # Vertical pale rattan-wrapped cylindrical grip bar spanning `-hy*0.88 .. +hy*0.88` at `z_grip`!
    bar_pts = [[0.0, float(yv), z_grip] for yv in np.linspace(-hy * 0.88, +hy * 0.88, 11)]
    bar_rad = [0.0138 if k in (0, 10) else 0.0146 for k in range(11)]
    mesh.add_tube_path(bar_pts, bar_rad, UV_RATTAN, n_sides=12, cap_ends=False, ao_bias=0.94)

    return z_grip


# ===========================================================================================================
# 4. LEFT COLUMN — POLEARMS, SWORDS, SCABBARDS, BOW & ARROW (`8` `.glb`s)
# ===========================================================================================================

def build_kur_ikki_naginata(extractor: IkkiConceptExtractor) -> Dict[str, Any]:
    """1. `kur_ikki_naginata.glb`: Upswept +Z convex-edge naginata blade, brass lotus collar, 3-node Verlet twin crimson tassels."""
    mesh = SculptMesh()
    # Span: y = -0.730 m (brass butt-cap) .. +1.250 m (upswept naginata tip) -> 1.980 m total!

    # 1. Deep forest-green urushi-lacquered pole shaft (`y in [-0.692, +0.580]`)
    shaft_st = [
        (-0.695, 0.0138, 0.0150),
        (-0.350, 0.0148, 0.0164),
        (0.000, 0.0152, 0.0170),
        (0.350, 0.0155, 0.0174),
        (0.582, 0.0162, 0.0182),
    ]
    mesh.add_lathe_y(shaft_st, UV_LACQUER, n_seg=18, crease_deg=54.0)

    # 2. Molded Brass Ishizuki Butt-Cap (`y in [-0.732, -0.688]`)
    butt_st = [
        (-0.732, 0.003, 0.003),
        (-0.725, 0.0135, 0.0148),
        (-0.710, 0.0165, 0.0180),
        (-0.695, 0.0158, 0.0172),
        (-0.688, 0.0140, 0.0152),
    ]
    mesh.add_lathe_y(butt_st, UV_BRASS, n_seg=18, crease_deg=44.0)

    # 3. Two Raised Cream/Crimson/Green Diamond-Weave Grip Sleeves (exact stations from `naginata_front`!)
    #    Note: in `naginata_front`, blade tip is at u=0.0 (left) and butt-cap is at u=1.0 (right)!
    diamond_sleeves = [
        (-0.535, -0.355, 0.785, 0.892, 0.0164, 0.0182),  # Lower diamond-weave sleeve
        (-0.065, +0.125, 0.515, 0.625, 0.0170, 0.0188),  # Central diamond-weave grip sleeve
    ]
    for yb0, yb1, ua, ub, rx_s, rz_s in diamond_sleeves:
        st = [
            (yb0, rx_s - 0.0014, rz_s - 0.0014),
            (yb0 + 0.008, rx_s, rz_s),
            (0.5 * (yb0 + yb1), rx_s + 0.0005, rz_s + 0.0005),
            (yb1 - 0.008, rx_s, rz_s),
            (yb1, rx_s - 0.0014, rz_s - 0.0014),
        ]
        mesh.add_lathe_y(st, hero_sub_uv(ua, ub, 0.56, 0.88), n_seg=20, ortho_uv_y_span=(yb0, yb1), u_reverse=True, ao_bias=0.95)
        # Flanking thin brass trim rings on each diamond sleeve
        for y_tr in (yb0 + 0.003, yb1 - 0.003):
            _add_cord_whipping_rings(mesh, y_tr, y_tr, rx_s - 0.0005, rz_s - 0.0005, n_turns=1, r_cord=0.0018, uv_rect=UV_BRASS)

    # 4. Three Sculpted Multi-Turn Crimson Silk Cord Binding Rings (`y ~ -0.19`, `+0.29`, and `+0.545` tassel collar!)
    for yc_a, yc_b, nt in [(-0.205, -0.168, 5), (+0.275, +0.312, 5), (+0.530, +0.570, 6)]:
        _add_cord_whipping_rings(mesh, yc_a, yc_b, 0.0158, 0.0178, n_turns=nt, r_cord=0.0028, uv_rect=UV_SILK)

    # 5. Sculpted Brass Lotus-Petal Ferrule Collar + Habaki Throat (`y in [+0.575, +0.685]`)
    lotus_st = [
        (0.575, 0.0165, 0.0185),
        (0.592, 0.0210, 0.0235),
        (0.618, 0.0255, 0.0285),  # Gadrooned brass lotus torus!
        (0.642, 0.0225, 0.0255),
        (0.660, 0.0175, 0.0215),
        (0.686, 0.0115, 0.0195),  # Brass habaki collar seating the blade!
    ]
    mesh.add_lathe_y(lotus_st, UV_BRASS, n_seg=20, flute_amp=0.08, flute_freq=10, crease_deg=38.0, ao_bias=0.93)

    # 6. Upswept Curved Steel Naginata Blade (`y in [+0.684, +1.250]`, **convex cutting edge strictly `+Z`**!)
    #    Coming out of habaki (`y=0.684`), blade sweeps backward (`z` toward `-Z`) as `y -> +1.250`,
    #    making `d2(z_edge)/dy2 < 0` strictly convex along the entire `+Z` cutting edge!
    ys_b = np.linspace(0.684, 1.250, 26)
    blade_st = []
    for yv in ys_b:
        t = (yv - 0.684) / (1.250 - 0.684)
        # Upswept naginata curve (`z_ctr` sweeps to -0.105 m at kissaki tip!)
        z_ctr = +0.008 * t - 0.112 * (t ** 2.35)
        # Broadens gracefully toward the upper sweep (`t ~ 0.66`) before curving to keen kissaki point!
        w = 0.036 * (1.0 + 0.34 * math.sin(math.pi * min(1.0, t * 0.92)))
        if t > 0.80:
            kt = (t - 0.80) / 0.20
            w *= max(0.025, (1.0 - kt ** 1.45))
        hx = 0.0068 * (1.0 - 0.55 * t) + 0.0010
        f_dep = 0.0024 * (1.0 - np.clip((t - 0.62) / 0.16, 0.0, 1.0))  # Spine bo-hi fuller!
        blade_st.append((float(yv), float(z_ctr - 0.46 * w), float(z_ctr + 0.54 * w), float(hx), float(f_dep)))
    _add_shinogi_curved_blade(mesh, blade_st, uv_rect=UV_STEEL)

    # 7. Dynamic 3-Node Verlet `Tassel_0 -> Tassel_0_tip` Twin Crimson Silk Tassels at `[0.0, 0.550, +0.020]`!
    #    Geometry built along local `+Z` (`[0..L1]` and `[0..L2]`) per `kchar_figure.gd:_tassels` contract!
    L1, L2 = 0.064, 0.092
    seg1 = SculptMesh()
    # Brass suspension ring + twin diverging crimson silk cords (`z in [0.0, L1]`)
    seg1.add_dome_rivet((0.0, 0.0, 0.004), (0.0, 0.0, 1.0), 0.0065, 0.0060, UV_BRASS, n_seg=10)
    for dy_t in (-0.013, +0.013):
        c_pts = [
            [0.0, dy_t * 0.25, 0.002],
            [0.0, dy_t * 0.68, L1 * 0.52],
            [0.0, dy_t * 1.00, L1],
        ]
        seg1.add_tube_path(c_pts, [0.0028, 0.0026, 0.0036], UV_SILK, n_sides=7, cap_ends=True, ao_bias=0.90)

    seg2 = SculptMesh()
    # Twin flared pleated crimson silk bell-tassels with brass cap crowns (`z in [0.0, L2]`, matching FRONT & SIDE drawings!)
    for dy_t in (-0.013, +0.013):
        # Brass lotus cap bead at top of each tassel (`z in [0.0, 0.018]`)
        cap_pts = [[0.0, dy_t, 0.000], [0.0, dy_t, 0.008], [0.0, dy_t, 0.017]]
        seg2.add_tube_path(cap_pts, [0.0048, 0.0078, 0.0065], UV_BRASS, n_sides=10, cap_ends=True, ao_bias=0.92)

        # Flared pleated crimson silk skirt (`z in [0.015, L2]`) with fluted fringe silhouette!
        bell_rings = [
            (0.015, 0.0062),
            (0.032, 0.0102),
            (0.058, 0.0145),
            (0.082, 0.0172),
            (L2 - 0.003, 0.0165),
            (L2, 0.0035),
        ]
        n_bs = 16
        pts_tb = np.zeros((len(bell_rings), n_bs + 1, 3), dtype=np.float32)
        uvs_tb = np.zeros((len(bell_rings), n_bs + 1, 2), dtype=np.float32)
        su0, sv0, su1, sv1 = UV_SILK
        for ir, (zv, rr) in enumerate(bell_rings):
            tv = ir / float(len(bell_rings) - 1)
            pleat_w = np.clip((zv - 0.020) / 0.050, 0.0, 1.0)
            for j in range(n_bs + 1):
                ang = (j % n_bs) * (2.0 * math.pi / n_bs)
                fl = 1.0 + 0.11 * pleat_w * math.cos(8.0 * ang)
                pts_tb[ir, j] = (math.cos(ang) * rr * fl, dy_t + math.sin(ang) * rr * fl, zv)
                uvs_tb[ir, j] = (su0 + (j / float(n_bs)) * (su1 - su0), sv0 + tv * (sv1 - sv0))
        seg2.add_grid(pts_tb, uvs_tb, flip=True, crease_deg=42.0, ao_bias=0.92, closed_cols=True)

    alb, nrm, orm = build_ikki_prop_atlas(
        extractor,
        "naginata_front",
        force_metal_u_ranges=[(0.0, 0.30)],
        silk_hex="#9b1d19",
    )
    return pack_native_prop_glb(
        "kur_ikki_naginata",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Ikki Lacquered Naginata",
            "hand": "R",
            "kind": "spear",
            "subkind": "polearm",
            "support": [0.0, 0.24, 0.0, 0.0, 0.66, 0.0],
            "blade": [0.68, 1.25],
        },
        tassel_spec=([0.0, 0.550, 0.020], L1, L2, seg1, seg2),
    )


def build_kur_ikki_yari(extractor: IkkiConceptExtractor) -> Dict[str, Any]:
    """2. `kur_ikki_yari.glb`: Crisp 4-bevel symmetrical diamond-section yari spearhead, brass ferrule, green urushi shaft."""
    mesh = SculptMesh()
    # Span: y = -0.720 m (brass butt-cap) .. +1.220 m (diamond yari tip) -> 1.940 m total!

    # 1. Green urushi-lacquered shaft (`y in [-0.685, +0.745]`)
    shaft_st = [
        (-0.688, 0.0138, 0.0145),
        (-0.300, 0.0150, 0.0156),
        (+0.200, 0.0154, 0.0160),
        (+0.746, 0.0160, 0.0166),
    ]
    mesh.add_lathe_y(shaft_st, UV_LACQUER, n_seg=18, crease_deg=54.0)

    # 2. Brass Ishizuki Butt-Cap (`y in [-0.720, -0.682]`)
    butt_st = [
        (-0.720, 0.003, 0.003),
        (-0.713, 0.0138, 0.0145),
        (-0.698, 0.0165, 0.0172),
        (-0.682, 0.0142, 0.0148),
    ]
    mesh.add_lathe_y(butt_st, UV_BRASS, n_seg=18, crease_deg=44.0)

    # 3. Two Raised Cream/Crimson/Green Diamond-Weave Sleeves (exact `yari_front` stations!)
    for yb0, yb1, ua, ub in [(-0.535, -0.360, 0.805, 0.905), (+0.015, +0.195, 0.470, 0.575)]:
        r_s = 0.0172
        st = [
            (yb0, r_s - 0.0014, r_s - 0.0014),
            (yb0 + 0.008, r_s, r_s),
            (0.5 * (yb0 + yb1), r_s + 0.0005, r_s + 0.0005),
            (yb1 - 0.008, r_s, r_s),
            (yb1, r_s - 0.0014, r_s - 0.0014),
        ]
        mesh.add_lathe_y(st, hero_sub_uv(ua, ub, 0.62, 0.96), n_seg=20, ortho_uv_y_span=(yb0, yb1), u_reverse=True, ao_bias=0.95)
        for y_tr in (yb0 + 0.003, yb1 - 0.003):
            _add_cord_whipping_rings(mesh, y_tr, y_tr, r_s - 0.0004, r_s - 0.0004, n_turns=1, r_cord=0.0018, uv_rect=UV_BRASS)

    # 4. Two Multi-Turn Crimson Silk Cord Binding Bands (`y ~ -0.15` and `+0.42`, matching `yari_front`!)
    for yc_a, yc_b in [(-0.172, -0.130), (+0.398, +0.440)]:
        _add_cord_whipping_rings(mesh, yc_a, yc_b, 0.0160, 0.0166, n_turns=6, r_cord=0.0028, uv_rect=UV_SILK)

    # 5. Sculpted Tiered Brass Ferrule Collar (`y in [+0.742, +0.842]`)
    ferrule_st = [
        (0.742, 0.0162, 0.0168),
        (0.758, 0.0195, 0.0202),
        (0.785, 0.0218, 0.0228),
        (0.812, 0.0188, 0.0200),
        (0.842, 0.0115, 0.0145),
    ]
    mesh.add_lathe_y(ferrule_st, UV_BRASS, n_seg=18, flute_amp=0.06, flute_freq=8, crease_deg=40.0, ao_bias=0.94)

    # 6. Crisp 4-Bevel Symmetrical Diamond-Section Yari Spearhead (`y in [+0.840, +1.220]`, `+-Z` edges, `+-X` central midrib!)
    yari_stations = [
        # (y, half_width_z, midrib_half_thick_x)
        (0.840, 0.0135, 0.0095),
        (0.875, 0.0220, 0.0110),
        (0.935, 0.0365, 0.0122),  # Crisp wide diamond shoulders matching `yari_front`!
        (1.015, 0.0280, 0.0102),
        (1.095, 0.0182, 0.0076),
        (1.165, 0.0088, 0.0042),
        (1.220, 0.0006, 0.0006),
    ]
    R_y = len(yari_stations)
    pts_y = np.zeros((R_y, 5, 3), dtype=np.float32)
    uvs_y = np.zeros((R_y, 5, 2), dtype=np.float32)
    su0, sv0, su1, sv1 = UV_STEEL
    for i, (yv, hz, hx) in enumerate(yari_stations):
        tv = (yv - 0.840) / (1.220 - 0.840)
        ring = [(0.0, yv, +hz), (+hx, yv, 0.0), (0.0, yv, -hz), (-hx, yv, 0.0), (0.0, yv, +hz)]
        u_map = [0.02, 0.25, 0.50, 0.75, 0.98]
        for j in range(5):
            pts_y[i, j] = ring[j]
            uvs_y[i, j] = (su0 + u_map[j] * (su1 - su0), sv0 + tv * (sv1 - sv0))
    mesh.add_grid(pts_y, uvs_y, crease_deg=20.0, ao_bias=0.98, closed_cols=True)

    alb, nrm, orm = build_ikki_prop_atlas(
        extractor,
        "yari_front",
        force_metal_u_ranges=[(0.0, 0.22)],
    )
    return pack_native_prop_glb(
        "kur_ikki_yari",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Ikki Diamond-Head Yari",
            "hand": "R",
            "kind": "spear",
            "subkind": "polearm",
            "support": [0.0, 0.24, 0.0, 0.0, 0.66, 0.0],
            "blade": [0.84, 1.22],
        },
    )


def build_kur_ikki_katana(extractor: IkkiConceptExtractor) -> Dict[str, Any]:
    """3. `kur_ikki_katana.glb`: Slender curved katana (`+Y` tip, **convex edge strictly `+Z`**), 3D tsuba & habaki, diamond tsuka."""
    mesh = SculptMesh()
    # Span: y = -0.235 m (brass kashira pommel) .. +0.805 m (kissaki tip) -> 1.040 m total!

    # 1. Brass Kashira Pommel Cap (`y in [-0.235, -0.206]`)
    kashira_st = [
        (-0.235, 0.003, 0.004),
        (-0.230, 0.0128, 0.0185),
        (-0.218, 0.0142, 0.0202),
        (-0.206, 0.0138, 0.0196),
    ]
    mesh.add_lathe_y(kashira_st, UV_BRASS, n_seg=20, offset=(0.0, 0.0, -0.003), crease_deg=42.0)

    # 2. Cream/Green/Red Diamond-Weave Wrapped Tsuka Hilt (`y in [-0.208, +0.035]`, mapped from `katana_front` u in [0.785..0.975])
    #    Subtle classic katana tsuka waist & slight curve matching blade tang!
    R_ts = 16
    n_ts = 22
    pts_ts = np.zeros((R_ts, n_ts + 1, 3), dtype=np.float32)
    uvs_ts = np.zeros((R_ts, n_ts + 1, 2), dtype=np.float32)
    hu0, hv0, hu1, hv1 = hero_sub_uv(0.785, 0.975, 0.27, 0.68)
    for i, yv in enumerate(np.linspace(-0.208, +0.035, R_ts)):
        t = (yv - (-0.208)) / (0.035 - (-0.208))
        zc = -0.003 * (1.0 - t)
        rx = 0.0136 * (0.96 + 0.05 * math.sin(math.pi * t))
        rz = 0.0194 * (0.96 + 0.05 * math.sin(math.pi * t))
        # Subtle tsuka-ito diamond braid undulation
        braid = 1.0 + 0.035 * math.sin(2.0 * math.pi * t * 6.0)
        u_f = 1.0 - t  # y=+0.035 -> u=0.785 (near tsuba), y=-0.208 -> u=0.975 (near kashira)!
        for j in range(n_ts + 1):
            ang = (j % n_ts) * (2.0 * math.pi / n_ts)
            pts_ts[i, j] = (math.cos(ang) * rx * braid, float(yv), zc + math.sin(ang) * rz * braid)
            v_f = 0.5 + 0.45 * math.sin(ang)
            uvs_ts[i, j] = (hu0 + u_f * (hu1 - hu0), hv0 + v_f * (hv1 - hv0))
    mesh.add_grid(pts_ts, uvs_ts, crease_deg=48.0, ao_bias=0.96, closed_cols=True)

    # 3. Brass Fuchi Hilt Collar (`y in [+0.034, +0.052]`)
    fuchi_st = [
        (0.034, 0.0142, 0.0200),
        (0.044, 0.0150, 0.0208),
        (0.052, 0.0148, 0.0205),
    ]
    mesh.add_lathe_y(fuchi_st, UV_BRASS, n_seg=20, crease_deg=40.0, ao_bias=0.92)

    # 4. Sculpted 3D Circular/Oval Iron-and-Brass Rimmed Tsuba Disc Guard (`y in [+0.052, +0.062]`) + Seppa Washers!
    #    Dark iron web center + raised gilded brass outer rim!
    tsuba_st = [
        (0.051, 0.016, 0.022),   # Rear seppa washer
        (0.053, 0.033, 0.039),
        (0.057, 0.035, 0.042),   # Raised brass outer rim
        (0.061, 0.033, 0.039),
        (0.063, 0.015, 0.021),   # Front seppa washer
    ]
    mesh.add_lathe_y(tsuba_st, UV_BRASS, n_seg=26, crease_deg=32.0, ao_bias=0.92)
    # Recessed dark patinated web plates on +-Y faces of tsuba
    for y_w, sgn_w in ((0.0524, -1.0), (0.0616, +1.0)):
        mesh.add_dome_rivet((0.0, y_w, 0.0), (0.0, sgn_w, 0.0), 0.029, 0.0012, UV_LACQUER, n_seg=18)

    # 5. Brass Habaki Blade Collar (`y in [+0.062, +0.090]`)
    habaki_st = [
        (0.062, 0.0105, 0.0182),
        (0.076, 0.0098, 0.0175),
        (0.090, 0.0085, 0.0166),
    ]
    mesh.add_lathe_y(habaki_st, UV_BRASS, n_seg=12, crease_deg=28.0, ao_bias=0.94)

    # 6. Slender Curved Katana Blade (`y in [+0.088, +0.805]`, **convex cutting edge strictly `+Z`**!)
    #    Dips slightly into `+Z` along mid-sori and sweeps gracefully backward to `-Z` at kissaki (`d2z/dy2 < 0` everywhere!)
    ys_k = np.linspace(0.088, 0.805, 30)
    kat_st = []
    for yv in ys_k:
        t = (yv - 0.088) / (0.805 - 0.088)
        z_ctr = +0.026 * t - 0.072 * (t ** 1.92)
        w = 0.030 * (1.0 - 0.16 * t)
        if t > 0.88:
            kt = (t - 0.88) / 0.12  # Crisp geometric yokote / chu-kissaki point!
            w *= max(0.03, (1.0 - kt ** 1.35))
        hx = 0.0056 * (1.0 - 0.45 * t) + 0.0009
        f_dep = 0.0015 * (1.0 - np.clip((t - 0.72) / 0.14, 0.0, 1.0))
        kat_st.append((float(yv), float(z_ctr - 0.48 * w), float(z_ctr + 0.52 * w), float(hx), float(f_dep)))
    _add_shinogi_curved_blade(mesh, kat_st, uv_rect=UV_STEEL)

    alb, nrm, orm = build_ikki_prop_atlas(
        extractor,
        "katana_front",
        force_metal_u_ranges=[(0.0, 0.77)],
    )
    return pack_native_prop_glb(
        "kur_ikki_katana",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Ikki Shinogi Katana",
            "hand": "R",
            "kind": "sword",
            "sheath": "kur_ikki_katana_scabbard",
            "blade": [0.090, 0.805],
        },
    )


def build_kur_ikki_katana_scabbard(extractor: IkkiConceptExtractor) -> Dict[str, Any]:
    """4. `kur_ikki_katana_scabbard.glb`: Mouth `[0, +0.045, 0]`, chape down `-Y` curving `+Z`, gold moreu scrolls, 3D green sageo knot."""
    mesh = SculptMesh()
    # Span: y = +0.045 m (brass koiguchi mouth) down to y = -0.685 m (brass kojiri chape), curving smoothly into +Z!
    y_top, y_bot = +0.045, -0.685
    L_saya = y_top - y_bot

    def _saya_z(yv: float) -> float:
        t = np.clip((y_top - yv) / L_saya, 0.0, 1.0)
        return float(0.052 * (t ** 1.88))

    # 1. Curved Forest-Green Urushi Saya Body (`R_s = 28`) mapped cleanly to spine-unwrapped `katana_scabbard_front`!
    #    Note: in `katana_scabbard_front`, left (`u=0`) is chape (`y=-0.685`) and right (`u=1`) is mouth (`y=+0.045`)!
    ys_s = np.linspace(y_bot, y_top, 28)
    n_seg = 24
    pts_s = np.zeros((len(ys_s), n_seg + 1, 3), dtype=np.float32)
    uvs_s = np.zeros((len(ys_s), n_seg + 1, 2), dtype=np.float32)
    hu0, hv0, hu1, hv1 = hero_sub_uv(0.008, 0.992, 0.08, 0.92)

    for i, yv in enumerate(ys_s):
        tu = float(np.clip((yv - y_bot) / L_saya, 0.0, 1.0))  # u=0 -> chape, u=1 -> mouth!
        zc = _saya_z(float(yv))
        t_tip = np.clip((y_bot + 0.042 - yv) / 0.042, 0.0, 1.0)
        t_lip = np.clip((yv - (y_top - 0.006)) / 0.006, 0.0, 1.0)
        taper = (1.0 - 0.78 * (t_tip ** 1.6)) * (1.0 - 0.45 * t_lip)
        # Slight raised step over the diamond-weave collar (`u in [0.43..0.52]`)
        weave_bump = 0.0014 if (0.43 <= tu <= 0.52) else 0.0
        rx = (0.0135 + weave_bump) * taper
        rz = (0.0222 + weave_bump) * taper
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            pts_s[i, j] = (math.cos(ang) * rx, float(yv), zc + math.sin(ang) * rz)
            # ang=-pi/2 (z = zc - rz, -Z spine) -> top of image (`v=0`), ang=+pi/2 (+Z convex edge) -> bottom (`v=1`)!
            tv = 0.5 + 0.46 * math.sin(ang)
            uvs_s[i, j] = (hu0 + tu * (hu1 - hu0), hv0 + tv * (hv1 - hv0))
    mesh.add_grid(pts_s, uvs_s, crease_deg=44.0, ao_bias=0.96, closed_cols=True)

    # 2. Brass Koiguchi Throat Rim (`y = +0.036..+0.045`) & Brass Kojiri Chape Collar (`y = -0.685..-0.642`)
    for y_r, rx_r, rz_r in [(+0.040, 0.0145, 0.0235), (-0.645, 0.0138, 0.0225)]:
        zc_r = _saya_z(y_r)
        ring_p = [[math.cos(a) * rx_r, y_r, zc_r + math.sin(a) * rz_r] for a in np.linspace(0.0, 2.0 * math.pi, 21)]
        mesh.add_tube_path(ring_p, 0.0022, UV_BRASS, n_sides=8, cap_ends=False, ao_bias=0.90)

    # 3. Sculpted 3D Crimson Cord Wraps flanking the diamond-weave band (`u ~ 0.42` and `u ~ 0.53` -> `y ~ -0.375` and `-0.295`)
    _add_cord_whipping_rings(mesh, -0.386, -0.368, 0.0142, 0.0228, n_turns=4, r_cord=0.0024, z_center_fn=_saya_z, uv_rect=UV_RATTAN)
    _add_cord_whipping_rings(mesh, -0.304, -0.286, 0.0142, 0.0228, n_turns=4, r_cord=0.0024, z_center_fn=_saya_z, uv_rect=UV_RATTAN)

    # 4. Sculpted 3D Forest-Green Silk *Sageo* Bow Knot & Twin Hanging Tails on `-Z` *Kurikata* (`y = -0.215 m`)!
    #    Note: For scabbard, we bind `UV_SILK` to rich forest-green sageo silk (`#265b28`) and `UV_RATTAN` to crimson cord (`#981d18`)!
    y_kuri = -0.215
    _add_sageo_knot_on_kurikata(mesh, y_kuri, _saya_z(y_kuri) - 0.0222, 0.0138, UV_LACQUER, UV_SILK)

    alb, nrm, orm = build_ikki_prop_atlas(
        extractor,
        "katana_scabbard_front",
        unwrap_curved=True,
        force_metal_u_ranges=[(0.0, 0.055), (0.955, 1.00)],
        rattan_hex="#981d18",
        silk_hex="#285e2a",
        silk_rough=0.40,
    )
    return pack_native_prop_glb(
        "kur_ikki_katana_scabbard",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Ikki Moreu-Lacquer Katana Saya",
            "hand": "L",
            "kind": "sheath",
            "for_weapon": "kur_ikki_katana",
        },
    )


def build_kur_ikki_dha(extractor: IkkiConceptExtractor) -> Dict[str, Any]:
    """5. `kur_ikki_dha.glb`: Broader upswept tip-heavy dha sabre (`+Y` tip, **convex edge strictly `+Z`**), flared conical brass pommel."""
    mesh = SculptMesh()
    # Span: y = -0.235 m (flared conical lotus/trumpet brass pommel!) .. +0.725 m (upswept dha point) -> 0.960 m total!

    # 1. Signature Flared Conical Brass Pommel (`y in [-0.235, -0.186]`, matching `Dha SIDE` trumpet-bell profile!)
    pommel_st = [
        (-0.235, 0.004, 0.004),
        (-0.231, 0.0235, 0.0255),  # Wide flared conical brass pommel cap!
        (-0.222, 0.0250, 0.0270),
        (-0.208, 0.0185, 0.0205),
        (-0.194, 0.0155, 0.0180),
        (-0.186, 0.0150, 0.0176),
    ]
    mesh.add_lathe_y(pommel_st, UV_BRASS, n_seg=22, flute_amp=0.05, flute_freq=10, crease_deg=38.0, ao_bias=0.94)

    # 2. Cream/Green/Red Diamond-Weave Hilt (`y in [-0.188, +0.040]`, mapped from `dha_front` u in [0.785..0.968])
    R_dh = 16
    n_dh = 22
    pts_dh = np.zeros((R_dh, n_dh + 1, 3), dtype=np.float32)
    uvs_dh = np.zeros((R_dh, n_dh + 1, 2), dtype=np.float32)
    hu0, hv0, hu1, hv1 = hero_sub_uv(0.785, 0.968, 0.28, 0.66)
    for i, yv in enumerate(np.linspace(-0.188, +0.040, R_dh)):
        t = (yv - (-0.188)) / (0.040 - (-0.188))
        rx = 0.0152 * (0.97 + 0.05 * math.sin(math.pi * t))
        rz = 0.0188 * (0.97 + 0.05 * math.sin(math.pi * t))
        braid = 1.0 + 0.035 * math.sin(2.0 * math.pi * t * 5.5)
        u_f = 1.0 - t
        for j in range(n_dh + 1):
            ang = (j % n_dh) * (2.0 * math.pi / n_dh)
            pts_dh[i, j] = (math.cos(ang) * rx * braid, float(yv), math.sin(ang) * rz * braid)
            v_f = 0.5 + 0.45 * math.sin(ang)
            uvs_dh[i, j] = (hu0 + u_f * (hu1 - hu0), hv0 + v_f * (hv1 - hv0))
    mesh.add_grid(pts_dh, uvs_dh, crease_deg=48.0, ao_bias=0.96, closed_cols=True)

    # 3. Stepped Brass Hilt Ferrule + Circular Disc Guard + Lotus Bolster (`y in [+0.038, +0.088]`)
    guard_st = [
        (0.038, 0.0156, 0.0192),
        (0.048, 0.0175, 0.0215),
        (0.051, 0.0320, 0.0375),  # Circular brass disc guard!
        (0.056, 0.0335, 0.0390),
        (0.060, 0.0315, 0.0370),
        (0.063, 0.0185, 0.0235),  # Stepped brass lotus habaki bolster!
        (0.076, 0.0145, 0.0210),
        (0.088, 0.0102, 0.0195),
    ]
    mesh.add_lathe_y(guard_st, UV_BRASS, n_seg=24, crease_deg=34.0, ao_bias=0.93)

    # 4. Broader Tip-Heavy Upswept Dha Sabre Blade (`y in [+0.086, +0.725]`, **convex cutting edge strictly `+Z`**!)
    #    Widens toward the forward cutting belly (`w` from 3.2 cm to 4.7 cm at `t ~ 0.68`) before sweeping sharply to tip!
    ys_d = np.linspace(0.086, 0.725, 28)
    dha_st = []
    for yv in ys_d:
        t = (yv - 0.086) / (0.725 - 0.086)
        z_ctr = +0.028 * t - 0.092 * (t ** 2.10)
        w = 0.032 + 0.016 * math.sin(math.pi * min(1.0, t * 0.86))
        if t > 0.78:
            kt = (t - 0.78) / 0.22
            w *= max(0.025, (1.0 - kt ** 1.45))
        hx = 0.0064 * (1.0 - 0.48 * t) + 0.0010
        f_dep = 0.0018 * (1.0 - np.clip((t - 0.65) / 0.16, 0.0, 1.0))
        dha_st.append((float(yv), float(z_ctr - 0.45 * w), float(z_ctr + 0.55 * w), float(hx), float(f_dep)))
    _add_shinogi_curved_blade(mesh, dha_st, uv_rect=UV_STEEL)

    alb, nrm, orm = build_ikki_prop_atlas(
        extractor,
        "dha_front",
        force_metal_u_ranges=[(0.0, 0.76)],
    )
    return pack_native_prop_glb(
        "kur_ikki_dha",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Ikki Lotus-Pommel Dha Sabre",
            "hand": "R",
            "kind": "sword",
            "sheath": "kur_ikki_dha_scabbard",
            "blade": [0.088, 0.725],
        },
    )


def build_kur_ikki_dha_scabbard(extractor: IkkiConceptExtractor) -> Dict[str, Any]:
    """6. `kur_ikki_dha_scabbard.glb`: Broader forest-green lacquered scabbard (`[0,+0.045,0]` mouth, chape `-Y` curving `+Z`)."""
    mesh = SculptMesh()
    y_top, y_bot = +0.045, -0.595
    L_scab = y_top - y_bot

    def _dha_saya_z(yv: float) -> float:
        t = np.clip((y_top - yv) / L_scab, 0.0, 1.0)
        return float(0.060 * (t ** 1.95))

    ys_s = np.linspace(y_bot, y_top, 26)
    n_seg = 24
    pts_s = np.zeros((len(ys_s), n_seg + 1, 3), dtype=np.float32)
    uvs_s = np.zeros((len(ys_s), n_seg + 1, 2), dtype=np.float32)
    hu0, hv0, hu1, hv1 = hero_sub_uv(0.008, 0.992, 0.08, 0.92)

    for i, yv in enumerate(ys_s):
        tu = float(np.clip((yv - y_bot) / L_scab, 0.0, 1.0))  # u=0 -> chape, u=1 -> mouth!
        zc = _dha_saya_z(float(yv))
        # Broader scabbard swelling slightly in lower third to house tip-heavy dha blade!
        swell = 1.0 + 0.14 * math.sin(math.pi * (1.0 - tu) * 0.85)
        t_tip = np.clip((y_bot + 0.032 - yv) / 0.032, 0.0, 1.0)
        t_lip = np.clip((yv - (y_top - 0.006)) / 0.006, 0.0, 1.0)
        taper = swell * (1.0 - 0.65 * (t_tip ** 1.7)) * (1.0 - 0.42 * t_lip)
        weave_bump = 0.0016 if (0.50 <= tu <= 0.60) else 0.0
        rx = (0.0148 + weave_bump) * taper
        rz = (0.0258 + weave_bump) * taper
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            pts_s[i, j] = (math.cos(ang) * rx, float(yv), zc + math.sin(ang) * rz)
            tv = 0.5 + 0.46 * math.sin(ang)
            uvs_s[i, j] = (hu0 + tu * (hu1 - hu0), hv0 + tv * (hv1 - hv0))
    mesh.add_grid(pts_s, uvs_s, crease_deg=42.0, ao_bias=0.96, closed_cols=True)

    # Brass throat & chape rims
    for y_r, rx_r, rz_r in [(+0.040, 0.0156, 0.0268), (-0.578, 0.0142, 0.0245)]:
        zc_r = _dha_saya_z(y_r)
        ring_p = [[math.cos(a) * rx_r, y_r, zc_r + math.sin(a) * rz_r] for a in np.linspace(0.0, 2.0 * math.pi, 21)]
        mesh.add_tube_path(ring_p, 0.0024, UV_BRASS, n_sides=8, cap_ends=False, ao_bias=0.90)

    # Crimson cord bands (`u ~ 0.50` and `u ~ 0.80` -> `y ~ -0.275` and `-0.085` matching `dha_scabbard_front`!)
    _add_cord_whipping_rings(mesh, -0.290, -0.270, 0.0158, 0.0272, n_turns=4, r_cord=0.0025, z_center_fn=_dha_saya_z, uv_rect=UV_RATTAN)
    _add_cord_whipping_rings(mesh, -0.098, -0.076, 0.0155, 0.0268, n_turns=5, r_cord=0.0026, z_center_fn=_dha_saya_z, uv_rect=UV_RATTAN)

    # Sculpted 3D Green Silk Tie / Sageo Bow Knot on `-Z` (`y = -0.175 m`, matching `dha_scabbard_front`!)
    y_kuri = -0.175
    _add_sageo_knot_on_kurikata(mesh, y_kuri, _dha_saya_z(y_kuri) - 0.0262, 0.0155, UV_LACQUER, UV_SILK)

    alb, nrm, orm = build_ikki_prop_atlas(
        extractor,
        "dha_scabbard_front",
        unwrap_curved=True,
        force_metal_u_ranges=[(0.0, 0.045), (0.96, 1.00)],
        rattan_hex="#9a1e19",
        silk_hex="#2a612c",
        silk_rough=0.40,
    )
    return pack_native_prop_glb(
        "kur_ikki_dha_scabbard",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Ikki Moreu-Arch Dha Scabbard",
            "hand": "L",
            "kind": "sheath",
            "for_weapon": "kur_ikki_dha",
        },
    )


def build_kur_ikki_bow(extractor: IkkiConceptExtractor) -> Dict[str, Any]:
    """7. `kur_ikki_bow.glb`: Gull-wing reflexed green-lacquered bow (`[0,0,0]` at pale rattan riser, limbs `+-Y`, string `-Z`, ZERO static string!)."""
    mesh = SculptMesh()

    # Exact symmetric gull-wing reflexed limb curve `(y, z_center, rx_flat, rz_depth)`:
    # Riser centered at `[0, 0, 0]`; inner limbs arch toward `+Z` (front belly `+0.032 m` at `|y|=0.29 m`)
    # then sweep gracefully back toward `-Z` string nocks (`y = +-0.704 m, z = -0.082 m`) with brass siyah tips!
    half_curve = [
        (0.000, +0.000, 0.0165, 0.0205),  # Central rattan-wrapped riser grip `[0,0,0]`!
        (0.088, +0.003, 0.0162, 0.0200),
        (0.165, +0.016, 0.0156, 0.0190),
        (0.265, +0.032, 0.0148, 0.0178),  # Gull-wing forward arch peak (+Z, gold moreu scroll belly!)
        (0.375, +0.022, 0.0138, 0.0164),
        (0.475, -0.010, 0.0126, 0.0148),  # Diamond-weave outer limb band
        (0.575, -0.048, 0.0112, 0.0132),
        (0.655, -0.074, 0.0098, 0.0116),
        (0.704, -0.082, 0.0088, 0.0104),  # String nock groove (`[0, +-0.704, -0.082]`)!
        (0.722, -0.077, 0.0076, 0.0090),  # Reflexed brass siyah tip!
        (0.732, -0.072, 0.0025, 0.0025),
    ]
    full_curve = [(-yv, zc, rx, rz) for (yv, zc, rx, rz) in reversed(half_curve[1:])] + list(half_curve)

    # 1. Smooth D-section Bow Stave mapped end-to-end onto `bow_side` (the crisp straight full-stave artwork in the sheet!)
    #    Every single gold moreu scroll, diamond-weave band, rattan riser, and brass siyah maps 1:1 with zero chord warp!
    M = len(full_curve)
    n_seg = 20
    pts_b = np.zeros((M, n_seg + 1, 3), dtype=np.float32)
    uvs_b = np.zeros((M, n_seg + 1, 2), dtype=np.float32)
    centers = np.array([[0.0, yv, zc] for (yv, zc, _, _) in full_curve], dtype=np.float64)
    tang = np.zeros_like(centers)
    tang[0] = centers[1] - centers[0]
    tang[-1] = centers[-1] - centers[-2]
    tang[1:-1] = centers[2:] - centers[:-2]
    tang /= np.maximum(np.linalg.norm(tang, axis=1, keepdims=True), 1e-9)

    hu0, hv0, hu1, hv1 = hero_sub_uv(0.006, 0.994, 0.14, 0.86)
    for i, (yv, zc, rx, rz) in enumerate(full_curve):
        t_dir = tang[i]
        n_x = np.array([1.0, 0.0, 0.0])
        b_z = np.cross(t_dir, n_x)
        b_z /= max(float(np.linalg.norm(b_z)), 1e-9)
        tu = float(np.clip((yv + 0.732) / 1.464, 0.0, 1.0))
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            pts_b[i, j] = centers[i] + math.cos(ang) * rx * n_x + math.sin(ang) * rz * b_z
            tv = 0.5 + 0.45 * math.sin(ang)
            uvs_b[i, j] = (hu0 + tu * (hu1 - hu0), hv0 + tv * (hv1 - hv0))
    mesh.add_grid(pts_b, uvs_b, crease_deg=50.0, ao_bias=0.97, closed_cols=True)

    # 2. Proud 3D Pale Rattan-Wrapped Central Riser Grip (`|y| <= 0.088 m`)!
    _add_cord_whipping_rings(
        mesh, -0.082, +0.082, 0.0166, 0.0206, n_turns=16, r_cord=0.0024,
        z_center_fn=lambda y: float(np.interp(abs(y), [p[0] for p in half_curve], [p[1] for p in half_curve])),
        uv_rect=UV_RATTAN,
    )

    # 3. Crimson Silk Cord Binding Rings flanking riser (`|y| in [0.086..0.108]`), flanking diamond sleeves (`|y| ~ 0.39`), and brass siyahs!
    _bow_zc = lambda y: float(np.interp(abs(y), [p[0] for p in half_curve], [p[1] for p in half_curve]))
    for sgn in (-1.0, 1.0):
        for ya, yb, nt, rc, uv_use in [
            (0.086, 0.108, 4, 0.0024, UV_SILK),
            (0.382, 0.402, 3, 0.0020, UV_SILK),
            (0.648, 0.672, 4, 0.0020, UV_SILK),
            (0.680, 0.726, 5, 0.0018, UV_BRASS),  # Sculpted 3D brass siyah nock reinforcement!
        ]:
            y0_s, y1_s = sorted((sgn * ya, sgn * yb))
            ym_abs = 0.5 * (ya + yb)
            rx_m = float(np.interp(ym_abs, [p[0] for p in half_curve], [p[2] for p in half_curve]))
            rz_m = float(np.interp(ym_abs, [p[0] for p in half_curve], [p[3] for p in half_curve]))
            _add_cord_whipping_rings(mesh, y0_s, y1_s, rx_m, rz_m, n_turns=nt, r_cord=rc, z_center_fn=_bow_zc, uv_rect=uv_use)

    alb, nrm, orm = build_ikki_prop_atlas(
        extractor,
        "bow_side",
        force_metal_u_ranges=[(0.0, 0.05), (0.95, 1.00)],
        rattan_hex="#d4be8e",
        silk_hex="#9c1e19",
    )
    return pack_native_prop_glb(
        "kur_ikki_bow",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Ikki Lacquered Reflex Bow",
            "hand": "L",
            "kind": "bow",
            "arrow_arm": 1.65,
            "string": [0.0, 0.704, -0.082, 0.0, -0.704, -0.082],
            "arrow": "kur_ikki_arrow",
        },
    )


def build_kur_ikki_arrow(extractor: IkkiConceptExtractor) -> Dict[str, Any]:
    """8. `kur_ikki_arrow.glb`: Exact `+Z` `[0.0 .. +0.78 m]` nock-to-tip contract, green urushi shaft, 3 cream/white vanes, steel bodkin."""
    mesh = SculptMesh()

    # Build along +Y first, then `rot_x(+90)` maps `+Y -> +Z` (`z=0.0` nock -> `z=+0.78` bodkin point)!
    # 1. Brass/Horn Slotted Nock (`0.000..0.018`) + Deep Forest-Green Urushi Shaft (`0.018..0.708`, `r = 0.0042 m`)
    nock_st = [
        (0.000, 0.0022, 0.0046),
        (0.008, 0.0048, 0.0048),
        (0.018, 0.0043, 0.0043),
    ]
    mesh.add_lathe_y(nock_st, UV_BRASS, n_seg=14, crease_deg=48.0)

    shaft_st = [
        (0.018, 0.0042, 0.0042),
        (0.688, 0.0042, 0.0042),
        (0.710, 0.0050, 0.0050),
        (0.714, 0.0022, 0.0022),
    ]
    mesh.add_lathe_y(shaft_st, UV_LACQUER, n_seg=14, crease_deg=52.0)

    # 2. Crimson Sinew Whipping Collars behind nock (`0.016..0.026`), ahead of vanes (`0.144..0.162`), and behind bodkin (`0.684..0.708`)
    #    Note: For arrow, `UV_RATTAN` carries rich crimson sinew cord (`#9c1e18`) while `UV_SILK` carries `white_vane` feather plumage!
    for ya, yb, nt in [(0.015, 0.025, 3), (0.144, 0.162, 4), (0.684, 0.708, 5)]:
        _add_cord_whipping_rings(mesh, ya, yb, 0.0043, 0.0043, n_turns=nt, r_cord=0.0010, uv_rect=UV_RATTAN)

    # 3. 3 Sculpted Double-Sided Cream/White Parabolic Feather Fletching Vanes (`0.026..0.144`, spaced 120 deg)
    vane_prof = [
        (0.026, 0.0040, 0.0003),
        (0.036, 0.0138, 0.0005),
        (0.062, 0.0162, 0.0006),
        (0.098, 0.0148, 0.0006),
        (0.128, 0.0102, 0.0005),
        (0.144, 0.0040, 0.0003),
    ]
    vu0, vv0, vu1, vv1 = UV_SILK  # `white_vane` strip!
    for k_v in range(3):
        ang_v = math.radians(90.0 + k_v * 120.0)
        er = np.array([math.cos(ang_v), 0.0, math.sin(ang_v)], dtype=np.float64)
        et = np.array([-math.sin(ang_v), 0.0, math.cos(ang_v)], dtype=np.float64)
        R_v = len(vane_prof)
        pts_v = np.zeros((R_v, 5, 3), dtype=np.float32)
        uvs_v = np.zeros((R_v, 5, 2), dtype=np.float32)
        for i, (yv, rh, ht) in enumerate(vane_prof):
            tv = (yv - 0.026) / (0.144 - 0.026)
            r_in = 0.0038
            r_mid = 0.5 * (r_in + rh)
            ring = [
                er * r_in + np.array([0.0, yv, 0.0]),
                er * r_mid + et * ht + np.array([0.0, yv, 0.0]),
                er * rh + np.array([0.0, yv, 0.0]),
                er * r_mid - et * ht + np.array([0.0, yv, 0.0]),
                er * r_in + np.array([0.0, yv, 0.0]),
            ]
            u_map = [0.05, 0.50, 0.95, 0.50, 0.05]
            for j in range(5):
                pts_v[i, j] = ring[j]
                uvs_v[i, j] = (vu0 + u_map[j] * (vu1 - vu0), vv0 + tv * (vv1 - vv0))
        mesh.add_grid(pts_v, uvs_v, crease_deg=32.0, ao_bias=0.96, closed_cols=True)

    # 4. Forged Steel 4-Bevel Armor-Piercing Bodkin War-Point (`0.708..0.780`, exact +0.780 m tip!)
    bodkin_stations = [
        (0.708, 0.0052, 0.0052),
        (0.720, 0.0098, 0.0076),  # Crisp 4-bevel diamond bodkin shoulders matching `Arrows` in sheet!
        (0.742, 0.0072, 0.0058),
        (0.764, 0.0038, 0.0032),
        (0.780, 0.0004, 0.0004),
    ]
    pts_bh = np.zeros((len(bodkin_stations), 5, 3), dtype=np.float32)
    uvs_bh = np.zeros((len(bodkin_stations), 5, 2), dtype=np.float32)
    su0, sv0, su1, sv1 = UV_STEEL
    for i, (yv, hw, ht) in enumerate(bodkin_stations):
        tv = (yv - 0.708) / (0.780 - 0.708)
        ring = [(+hw, yv, 0.0), (0.0, yv, +ht), (-hw, yv, 0.0), (0.0, yv, -ht), (+hw, yv, 0.0)]
        for j in range(5):
            pts_bh[i, j] = ring[j]
            uvs_bh[i, j] = (su0 + (j / 4.0) * (su1 - su0), sv0 + tv * (sv1 - sv0))
    mesh.add_grid(pts_bh, uvs_bh, crease_deg=20.0, ao_bias=0.98, closed_cols=True)

    # Rotate +Y -> +Z (`rot_x(+90.0)`) matching `mole_arrow.glb` / `arrow.glb`!
    mesh.transform_all(rot_x(90.0))

    alb, nrm, orm = build_ikki_prop_atlas(
        extractor,
        "arrow_front",
        force_metal_u_ranges=[(0.0, 0.14)],
        rattan_hex="#9c1e18",
        silk_lib="plumage.feathers.raptor",
        silk_hex="#e8dec4",
        silk_rough=0.58,
        silk_relief="white_vane",
    )
    return pack_native_prop_glb(
        "kur_ikki_arrow",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Ikki White-Fletched Bodkin Arrow",
            "hand": "R",
            "kind": "arrow",
            "length": 0.78,
            "for_weapon": "kur_ikki_bow",
        },
    )


# ===========================================================================================================
# 5. RIGHT COLUMN — 5 KURUNEVA `IKKI` SHIELDS (`L`, `low_turn: 90`, `-Y` TOP, `-X` FRONT, `+X` REAR GRIP)
# ===========================================================================================================

def _add_brass_l_corner_brackets(
    mesh: SculptMesh,
    corner_fn: Callable[[float, float], Tuple[float, float]],
    camber_fn: Callable[[float, float], float],
    thick: float,
    arm_len: float = 0.088,
    arm_w: float = 0.032,
) -> None:
    """Sculpt 4 real 3D riveted brass L-corner brackets (`metal=0.91, rough=0.27`) enclosing all 4 shield corners!"""
    br_half_w = 0.5 * thick + 0.0045
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            cx_c, cy_c = corner_fn(sx, sy)
            zc = camber_fn(cx_c, cy_c)
            # Horizontal leg along X
            mesh.add_oriented_box(
                center=(cx_c - sx * (0.5 * arm_len - 0.004), cy_c - sy * (0.5 * arm_w - 0.004), zc),
                ax_u=(1.0, 0.0, 0.0),
                ax_v=(0.0, 1.0, 0.0),
                ax_w=(0.0, 0.0, 1.0),
                half_uvw=(0.5 * arm_len, 0.5 * arm_w, br_half_w),
                uv_rect=UV_BRASS,
                subdiv_uv=(3, 2),
                crease_deg=26.0,
                ao_bias=0.90,
            )
            # Vertical leg along Y
            mesh.add_oriented_box(
                center=(cx_c - sx * (0.5 * arm_w - 0.004), cy_c - sy * (0.5 * arm_len - 0.004), zc),
                ax_u=(1.0, 0.0, 0.0),
                ax_v=(0.0, 1.0, 0.0),
                ax_w=(0.0, 0.0, 1.0),
                half_uvw=(0.5 * arm_w, 0.5 * arm_len, br_half_w),
                uv_rect=UV_BRASS,
                subdiv_uv=(2, 3),
                crease_deg=26.0,
                ao_bias=0.90,
            )
            # 3 raised brass dome rivets per L-bracket
            for dx_r, dy_r in [(0.012, 0.012), (arm_len - 0.016, 0.014), (0.014, arm_len - 0.016)]:
                rx_p = cx_c - sx * dx_r
                ry_p = cy_c - sy * dy_r
                mesh.add_dome_rivet((rx_p, ry_p, camber_fn(rx_p, ry_p) + br_half_w + 0.0005), (0.0, 0.0, 1.0), 0.0052, 0.0036, UV_BRASS, n_seg=8)


def _add_domed_steel_umbo_with_brass_flange(
    mesh: SculptMesh,
    cx: float,
    cy: float,
    r_flange: float,
    r_dome: float,
    h_dome: float,
    camber_fn: Callable[[float, float], float],
    thick: float,
    n_rivets: int = 8,
) -> None:
    """Sculpt a real 3D domed brushed-steel central umbo boss (`UV_STEEL`) encircled by a riveted brass flange (`UV_BRASS`)."""
    z0 = camber_fn(cx, cy) + 0.5 * thick - 0.001

    # 1. Brass outer flange collar ring (`r in [r_dome*0.96 .. r_flange]`)
    flange_rings = [
        (-0.002, r_flange * 1.01),
        (0.0040, r_flange),
        (0.0052, r_dome * 1.02),
        (0.0010, r_dome * 0.96),
    ]
    n_seg = 32
    pts_f = np.zeros((len(flange_rings), n_seg + 1, 3), dtype=np.float32)
    uvs_f = np.zeros((len(flange_rings), n_seg + 1, 2), dtype=np.float32)
    bu0, bv0, bu1, bv1 = UV_BRASS
    for i, (dz, rr) in enumerate(flange_rings):
        tv = i / float(len(flange_rings) - 1)
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            pts_f[i, j] = (cx + rr * math.cos(ang), cy + rr * math.sin(ang), z0 + dz)
            uvs_f[i, j] = (bu0 + (j / float(n_seg)) * (bu1 - bu0), bv0 + tv * (bv1 - bv0))
    mesh.add_grid(pts_f, uvs_f, flip=False, crease_deg=36.0, ao_bias=0.92, closed_cols=True)

    # 8 dome rivets around the brass flange!
    r_riv = 0.5 * (r_flange + r_dome * 1.02)
    for kr in range(n_rivets):
        ang = kr * (2.0 * math.pi / n_rivets) + math.pi / n_rivets
        mesh.add_dome_rivet(
            (cx + r_riv * math.cos(ang), cy + r_riv * math.sin(ang), z0 + 0.0046),
            (0.0, 0.0, 1.0),
            0.0048,
            0.0034,
            UV_BRASS,
            n_seg=8,
        )

    # 2. Hemispherical brushed-steel central umbo boss (`UV_STEEL`)!
    dome_rings = [
        (0.002, r_dome),
        (0.28 * h_dome, r_dome * 0.93),
        (0.58 * h_dome, r_dome * 0.75),
        (0.84 * h_dome, r_dome * 0.46),
        (1.00 * h_dome, r_dome * 0.04),
    ]
    pts_d = np.zeros((len(dome_rings), n_seg + 1, 3), dtype=np.float32)
    uvs_d = np.zeros((len(dome_rings), n_seg + 1, 2), dtype=np.float32)
    su0, sv0, su1, sv1 = UV_STEEL
    for i, (dz, rr) in enumerate(dome_rings):
        rf = rr / max(r_dome, 1e-6)
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            pts_d[i, j] = (cx + rr * math.cos(ang), cy + rr * math.sin(ang), z0 + dz)
            # Keep u away from hamon edge (`0.30..0.70`) for smooth brushed steel umbo!
            uvs_d[i, j] = (su0 + (0.5 + 0.18 * rf * math.cos(ang)) * (su1 - su0), sv0 + (0.5 - 0.44 * rf * math.sin(ang)) * (sv1 - sv0))
    mesh.add_grid(pts_d, uvs_d, flip=False, crease_deg=48.0, ao_bias=0.95, closed_cols=True)


def build_kur_ikki_tate_shield(extractor: IkkiConceptExtractor) -> Dict[str, Any]:
    """9. `kur_ikki_tate_shield.glb`: 0.54x0.88 m green-plank tate, sight cutouts, 4 3D brass L-corners, 3D Dharma wheel, rear grip."""
    mesh = SculptMesh()
    hx, hy = 0.270, 0.440  # 0.54 m W x 0.88 m H
    thick = 0.015
    # Gently arched top crest (`Tate FRONT`) + shallow cylindrical camber (`Tate SIDE`!)
    arch_top = lambda x: 0.018 * (1.0 - (x / hx) ** 2)
    camber = lambda x, y: float(0.026 * (1.0 - 0.78 * (x / hx) ** 2 - 0.18 * (y / hy) ** 2))

    # 1. Double-sided cambered rectangular green-plank board + closed perimeter plank edges (`nx=22, ny=26`)
    nx, ny = 22, 26
    us = np.linspace(-1.0, 1.0, nx)
    vs = np.linspace(-1.0, 1.0, ny)
    hu0, hv0, hu1, hv1 = UV_HERO
    lu0, lv0, lu1, lv1 = UV_LACQUER

    def _board_xy(un: float, vn: float) -> Tuple[float, float]:
        px = un * hx
        # Upper rim (`vn=+1`) arches gently by +1.8 cm matching `tate_front`!
        py = vn * (hy - 0.009) + 0.009 * (vn + 1.0) * 0.5 * (1.0 - un * un) * 2.0 - 0.009
        return px, py

    front_grid = np.zeros((ny, nx, 3), dtype=np.float32)
    back_grid = np.zeros((ny, nx, 3), dtype=np.float32)
    f_uv = np.zeros((ny, nx, 2), dtype=np.float32)
    b_uv = np.zeros((ny, nx, 2), dtype=np.float32)
    for iy, vn in enumerate(vs):
        for ix, un in enumerate(us):
            px, py = _board_xy(float(un), float(vn))
            # Recessed twin sight-cutout pockets (`vn in [0.47..0.54]`, `|un| in [0.34..0.58]`, exact `tate_front` position!)
            in_notch = (0.46 <= vn <= 0.54) and (0.34 <= abs(un) <= 0.58)
            notch_dep = -0.0065 if in_notch else 0.0
            u_i = np.clip(0.5 + 0.490 * un, 0.005, 0.995)
            v_i = np.clip(0.5 - 0.490 * (py / hy), 0.005, 0.995)
            # Seamless 3D raised relief along the 2 horizontal diamond-weave bands (`v_i` in [0.335..0.415] & [0.760..0.855])!
            in_band = (0.335 <= v_i <= 0.415) or (0.760 <= v_i <= 0.855)
            band_lift = +0.0032 if in_band else 0.0
            zc = camber(px, py)
            front_grid[iy, ix] = (px, py, zc + 0.5 * thick + notch_dep + band_lift)
            back_grid[iy, ix] = (px, py, zc - 0.5 * thick)
            f_uv[iy, ix] = (hu0 + u_i * (hu1 - hu0), hv0 + v_i * (hv1 - hv0))
            b_uv[iy, ix] = (lu0 + u_i * (lu1 - lu0), lv0 + v_i * (lv1 - lv0))

    mesh.add_grid(front_grid, f_uv, flip=False, crease_deg=36.0, ao_bias=0.98)
    mesh.add_grid(back_grid, b_uv, flip=True, crease_deg=44.0, ao_bias=0.93)

    # Watertight side walls around all 4 edges!
    for edge_pts_f, edge_pts_b, flip_w in [
        (front_grid[-1, :], back_grid[-1, :], True),
        (front_grid[0, :], back_grid[0, :], False),
        (front_grid[:, 0], back_grid[:, 0], True),
        (front_grid[:, -1], back_grid[:, -1], False),
    ]:
        wall_g = np.stack([edge_pts_b, edge_pts_f], axis=0)
        wall_uv = np.zeros((2, len(edge_pts_f), 2), dtype=np.float32)
        for k in range(len(edge_pts_f)):
            tk = k / max(len(edge_pts_f) - 1, 1)
            wall_uv[0, k] = (lu0 + tk * (lu1 - lu0), lv0)
            wall_uv[1, k] = (lu0 + tk * (lu1 - lu0), lv1)
        mesh.add_grid(wall_g, wall_uv, flip=flip_w, crease_deg=32.0, ao_bias=0.92)

    # 2. 4 Real 3D Riveted Brass L-Corner Brackets!
    _add_brass_l_corner_brackets(
        mesh,
        lambda sx, sy: _board_xy(sx, sy),
        camber,
        thick,
        arm_len=0.092,
        arm_w=0.034,
    )

    # 3. Real 3D Sculpted 8-Spoke Golden Dharma Wheel (*Rinbo*) concentric over `tate_front` wheel (`u_y = -0.028 m`, `r = 0.080 m`)!
    _add_3d_dharma_wheel(mesh, 0.0, -0.028, 0.080, camber, thick, UV_BRASS)

    # 6. Real 3D Rattan-Wrapped Rear Vertical Grip Handle + Brass Standoffs on `+X`!
    z_grip = _add_ikki_shield_rear_grip(mesh, 2.0 * hx, 2.0 * hy, camber, thick, handle_half_y=0.098)
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_ikki_prop_atlas(extractor, "tate_front", force_lacquer=True)
    return pack_native_prop_glb(
        "kur_ikki_tate_shield",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Ikki Dharma-Crest Tate Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_kur_ikki_round_shield(extractor: IkkiConceptExtractor) -> Dict[str, Any]:
    """10. `kur_ikki_round_shield.glb`: 0.70 m green-plank round shield, 3D domed steel umbo + 8-rivet brass flange, cross-quartered bands."""
    mesh = SculptMesh()
    R = 0.350  # 0.70 m diameter
    thick = 0.014
    dome = 0.048
    camber = lambda x, y: float(dome * max(0.0, 1.0 - (x * x + y * y) / (R * R)))

    # 1. Double-sided convex circular board (`n_rings=14, n_seg=64`) with seamless 3D embossed cross-quartered diamond bands!
    n_rings, n_seg = 14, 64
    hu0, hv0, hu1, hv1 = UV_HERO
    lu0, lv0, lu1, lv1 = UV_LACQUER
    for dz, is_front in ((+0.5 * thick, True), (-0.5 * thick, False)):
        pts = np.zeros((n_rings, n_seg + 1, 3), dtype=np.float32)
        uvs = np.zeros((n_rings, n_seg + 1, 2), dtype=np.float32)
        for i in range(n_rings):
            rf = 0.003 + 0.997 * (i / float(n_rings - 1))
            for j in range(n_seg + 1):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                px, py = R * rf * math.cos(ang), R * rf * math.sin(ang)
                cross_lift = +0.0028 if (is_front and (abs(px) <= 0.036 or abs(py) <= 0.036)) else 0.0
                pts[i, j] = (px, py, camber(px, py) + dz + cross_lift)
                un = 0.5 + 0.490 * (px / R)
                vn = 0.5 - 0.490 * (py / R)
                uvs[i, j] = (hu0 + un * (hu1 - hu0), hv0 + vn * (hv1 - hv0)) if is_front else (lu0 + un * (lu1 - lu0), lv0 + vn * (lv1 - lv0))
        mesh.add_grid(pts, uvs, flip=is_front, crease_deg=44.0 if is_front else 54.0, ao_bias=0.98 if is_front else 0.93, closed_cols=True)

    # 2. Forged 3D Brass Perimeter Rim Ring (`metal=0.91, rough=0.27`) + 16 perimeter brass rivets
    rim_pts = [[R * math.cos(2.0 * math.pi * k / 56.0), R * math.sin(2.0 * math.pi * k / 56.0), 0.0] for k in range(57)]
    mesh.add_tube_path(rim_pts, 0.0135, UV_BRASS, n_sides=10, scale_nb=(1.1, 0.95), cap_ends=False, ao_bias=0.93)
    for kr in range(16):
        ang = kr * (2.0 * math.pi / 16.0) + math.pi / 16.0
        px, py = (R - 0.008) * math.cos(ang), (R - 0.008) * math.sin(ang)
        mesh.add_dome_rivet((px, py, camber(px, py) + 0.5 * thick + 0.004), (0.0, 0.0, 1.0), 0.0044, 0.0030, UV_BRASS, n_seg=8)

    # 3. Real 3D Domed Brushed-Steel Central Umbo Boss (`r_dome=0.066 m, h_dome=0.042 m`) + 8-Rivet Brass Flange!
    _add_domed_steel_umbo_with_brass_flange(mesh, 0.0, 0.0, r_flange=0.088, r_dome=0.066, h_dome=0.042, camber_fn=camber, thick=thick + 0.004, n_rivets=8)

    # 5. Real 3D Rattan-Wrapped Rear Grip Handle + Brass Standoffs on `+X`!
    z_grip = _add_ikki_shield_rear_grip(mesh, 2.0 * R, 2.0 * R, camber, thick, handle_half_y=0.086, batten_x_frac=0.25, batten_h_frac=0.76)
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_ikki_prop_atlas(extractor, "round_front", force_lacquer=True, steel_relief="")
    return pack_native_prop_glb(
        "kur_ikki_round_shield",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Ikki Cross-Band Umbo Round Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_kur_ikki_oval_shield(extractor: IkkiConceptExtractor) -> Dict[str, Any]:
    """11. `kur_ikki_oval_shield.glb`: Wide horizontal rounded-oval woven wicker shield (`0.76 m W x 0.58 m H` — NEVER rotated sideways!)."""
    mesh = SculptMesh()
    # Wide horizontal rounded-oblong superellipse (`rx = 0.380 m -> 0.76 m W`, `ry = 0.290 m -> 0.58 m H`, exponent `p = 2.45`!)
    rx, ry = 0.380, 0.290
    p_exp = 2.45
    thick = 0.014
    dome = 0.045

    def _superellipse_xy(rf: float, ang: float) -> Tuple[float, float]:
        ca, sa = math.cos(ang), math.sin(ang)
        pw = 2.0 / p_exp
        px = rx * rf * math.copysign(abs(ca) ** pw, ca)
        py = ry * rf * math.copysign(abs(sa) ** pw, sa)
        return px, py

    camber = lambda x, y: float(dome * max(0.0, 1.0 - (abs(x / rx) ** p_exp + abs(y / ry) ** p_exp)))

    # 1. Double-sided convex pale rattan basketry board (`n_rings=10, n_seg=48`)
    n_rings, n_seg = 10, 48
    hu0, hv0, hu1, hv1 = UV_HERO
    ru0, rv0, ru1, rv1 = UV_RATTAN
    for dz, is_front in ((+0.5 * thick, True), (-0.5 * thick, False)):
        pts = np.zeros((n_rings, n_seg + 1, 3), dtype=np.float32)
        uvs = np.zeros((n_rings, n_seg + 1, 2), dtype=np.float32)
        for i in range(n_rings):
            rf = 0.003 + 0.997 * (i / float(n_rings - 1))
            for j in range(n_seg + 1):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                px, py = _superellipse_xy(rf, ang)
                pts[i, j] = (px, py, camber(px, py) + dz)
                un = np.clip(0.5 + 0.492 * (px / rx), 0.005, 0.995)
                vn = np.clip(0.5 - 0.492 * (py / ry), 0.005, 0.995)
                uvs[i, j] = (hu0 + un * (hu1 - hu0), hv0 + vn * (hv1 - hv0)) if is_front else (ru0 + un * (ru1 - ru0), rv0 + vn * (rv1 - rv0))
        mesh.add_grid(pts, uvs, flip=is_front, crease_deg=54.0, ao_bias=0.98 if is_front else 0.94, closed_cols=True)

    # 2. Coiled & Stitched Rattan Perimeter Rim (`n_pts=48` + `20` radial binding stitches!)
    rim_pts = []
    for k in range(49):
        px, py = _superellipse_xy(1.0, (k % 48) * (2.0 * math.pi / 48.0))
        rim_pts.append([px, py, 0.0])
    mesh.add_tube_path(rim_pts, 0.0155, UV_RATTAN, n_sides=8, cap_ends=False, ao_bias=0.92)

    for ks in range(20):
        ang = (ks + 0.5) * (2.0 * math.pi / 20.0)
        px, py = _superellipse_xy(1.0, ang)
        px_prev, py_prev = _superellipse_xy(1.0, ang - 0.03)
        px_next, py_next = _superellipse_xy(1.0, ang + 0.03)
        tang = np.array([px_next - px_prev, py_next - py_prev, 0.0], dtype=np.float64)
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        rad_out = np.array([-tang[1], tang[0], 0.0], dtype=np.float64)
        if rad_out[0] * px + rad_out[1] * py < 0:
            rad_out = -rad_out
        bz = np.cross(tang, rad_out)
        st_pts = [
            np.array([px, py, 0.0]) + (math.cos(a) * rad_out + math.sin(a) * bz) * 0.0176
            for a in np.linspace(0.0, 2.0 * math.pi, 7)
        ]
        mesh.add_tube_path(st_pts, 0.0032, UV_RATTAN, n_sides=5, cap_ends=False, ao_bias=0.86)

    # 3. Proud 3D Vertical & Horizontal Forest-Green Spine Straps + Brass Studs (matching exact 2.8cm strap width of `Oval Shield FRONT`!)
    mesh.add_oriented_box(
        center=(0.0, -0.003, 0.5 * thick + 0.0016),
        ax_u=(1.0, 0.0, 0.0),
        ax_v=(0.0, 1.0, 0.0),
        ax_w=(0.0, 0.0, 1.0),
        half_uvw=(rx - 0.016, 0.0145, 0.0020),
        uv_rect=UV_LACQUER,
        camber_fn=camber,
        subdiv_uv=(16, 2),
        crease_deg=32.0,
        ao_bias=0.95,
    )
    mesh.add_oriented_box(
        center=(0.0, 0.0, 0.5 * thick + 0.0016),
        ax_u=(1.0, 0.0, 0.0),
        ax_v=(0.0, 1.0, 0.0),
        ax_w=(0.0, 0.0, 1.0),
        half_uvw=(0.0145, ry - 0.016, 0.0020),
        uv_rect=UV_LACQUER,
        camber_fn=camber,
        subdiv_uv=(2, 14),
        crease_deg=32.0,
        ao_bias=0.95,
    )
    for dx_s in (-0.31, -0.22, -0.13, +0.13, +0.22, +0.31):
        mesh.add_dome_rivet((dx_s, -0.003, camber(dx_s, -0.003) + 0.5 * thick + 0.0038), (0.0, 0.0, 1.0), 0.0044, 0.0030, UV_BRASS, n_seg=8)
    for dy_s in (-0.23, -0.14, +0.14, +0.23):
        mesh.add_dome_rivet((0.0, dy_s, camber(0.0, dy_s) + 0.5 * thick + 0.0038), (0.0, 0.0, 1.0), 0.0044, 0.0030, UV_BRASS, n_seg=8)

    # 4. Real 3D Upright 8-Spoke Golden Dharma Wheel (*Rinbo*) concentric at center (`r = 0.075 m`)!
    _add_3d_dharma_wheel(mesh, 0.0, -0.003, 0.075, camber, thick + 0.004, UV_BRASS)

    # 5. Real 3D Rattan-Wrapped Rear Grip Handle on `+X` (keeping horizontal width 0.76 m wide along Z and height 0.58 m upright along Y!)
    z_grip = _add_ikki_shield_rear_grip(mesh, 2.0 * rx, 2.0 * ry, camber, thick, handle_half_y=0.080, batten_x_frac=0.28, batten_h_frac=0.76)
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_ikki_prop_atlas(
        extractor,
        "oval_front",
        force_lacquer=False,
        is_wicker=True,
        rattan_hex="#cdb47a",
    )
    return pack_native_prop_glb(
        "kur_ikki_oval_shield",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Ikki Wide Rattan Dharma Oval Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_kur_ikki_buckler(extractor: IkkiConceptExtractor) -> Dict[str, Any]:
    """12. `kur_ikki_buckler.glb`: 0.44 m compact circular fist-buckler, 3D domed steel boss over 8-ray sunburst, 8-rivet brass rim."""
    mesh = SculptMesh()
    R = 0.220  # 0.44 m diameter
    thick = 0.012
    dome = 0.040
    camber = lambda x, y: float(dome * max(0.0, 1.0 - (x * x + y * y) / (R * R)))

    # 1. Double-sided convex circular board (`n_rings=10, n_seg=48`)
    n_rings, n_seg = 10, 48
    hu0, hv0, hu1, hv1 = UV_HERO
    lu0, lv0, lu1, lv1 = UV_LACQUER
    for dz, is_front in ((+0.5 * thick, True), (-0.5 * thick, False)):
        pts = np.zeros((n_rings, n_seg + 1, 3), dtype=np.float32)
        uvs = np.zeros((n_rings, n_seg + 1, 2), dtype=np.float32)
        for i in range(n_rings):
            rf = 0.004 + 0.996 * (i / float(n_rings - 1))
            for j in range(n_seg + 1):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                px, py = R * rf * math.cos(ang), R * rf * math.sin(ang)
                pts[i, j] = (px, py, camber(px, py) + dz)
                un = 0.5 + 0.490 * (px / R)
                vn = 0.5 - 0.490 * (py / R)
                uvs[i, j] = (hu0 + un * (hu1 - hu0), hv0 + vn * (hv1 - hv0)) if is_front else (lu0 + un * (lu1 - lu0), lv0 + vn * (lv1 - lv0))
        mesh.add_grid(pts, uvs, flip=is_front, crease_deg=52.0, ao_bias=0.98 if is_front else 0.93, closed_cols=True)

    # 2. Forged 3D Brass Perimeter Rim Band + 8 Raised Brass Dome Rivets (+ 8 inter-ray brass studs on green planks!)
    rim_pts = [[R * math.cos(2.0 * math.pi * k / 48.0), R * math.sin(2.0 * math.pi * k / 48.0), 0.0] for k in range(49)]
    mesh.add_tube_path(rim_pts, 0.0125, UV_BRASS, n_sides=10, scale_nb=(1.15, 0.92), cap_ends=False, ao_bias=0.92)

    for kr in range(8):
        # Rim dome rivet at ray tip (`0, 45, 90... deg`)
        ang_ray = kr * (math.pi / 4.0)
        px_r, py_r = (R - 0.005) * math.cos(ang_ray), (R - 0.005) * math.sin(ang_ray)
        mesh.add_dome_rivet((px_r, py_r, camber(px_r, py_r) + 0.5 * thick + 0.0055), (0.0, 0.0, 1.0), 0.0050, 0.0036, UV_BRASS, n_seg=8)
        # Inter-ray brass stud on green lacquer triangle (`22.5, 67.5... deg`, matching `buckler_front`!)
        ang_mid = ang_ray + math.pi / 8.0
        px_m, py_m = (R * 0.72) * math.cos(ang_mid), (R * 0.72) * math.sin(ang_mid)
        mesh.add_dome_rivet((px_m, py_m, camber(px_m, py_m) + 0.5 * thick + 0.0012), (0.0, 0.0, 1.0), 0.0042, 0.0030, UV_BRASS, n_seg=8)

    # 3. Real 3D Deep-Domed Brushed-Steel Central Boss (`r_dome=0.052 m, h_dome=0.036 m`) + 8-Rivet Brass Flange!
    _add_domed_steel_umbo_with_brass_flange(mesh, 0.0, 0.0, r_flange=0.068, r_dome=0.052, h_dome=0.036, camber_fn=camber, thick=thick, n_rivets=8)

    # 4. Central Rear Rattan-Wrapped Fist Handle + Brass Standoffs on `+X`!
    z_grip = _add_ikki_shield_rear_grip(mesh, 2.0 * R, 2.0 * R, camber, thick, handle_half_y=0.068, batten_x_frac=0.28, batten_h_frac=0.74)
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_ikki_prop_atlas(extractor, "buckler_front", force_lacquer=True, steel_relief="")
    return pack_native_prop_glb(
        "kur_ikki_buckler",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Ikki Sunburst Steel-Boss Buckler",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_kur_ikki_curved_shield(extractor: IkkiConceptExtractor) -> Dict[str, Any]:
    """13. `kur_ikki_curved_shield.glb`: 0.54x0.90 m slightly waisted/flared cylindrical-camber green-plank shield, 3D Dharma wheel."""
    mesh = SculptMesh()
    hx_max = 0.270  # 0.54 m flared top/bottom width
    hy_max = 0.450  # 0.90 m tall tower shield height
    thick = 0.015

    def _half_w(vn: float) -> float:
        # Subtle graceful concave waist (`0.87` at `vn=0`, flaring to `1.00` at top & bottom corners `vn=+-1` — exact `Curved Panel FRONT`!)
        return hx_max * (0.87 + 0.13 * (vn * vn))

    def _arch_y(un: float, vn: float) -> float:
        # Gently arched top & bottom rims matching `Curved Panel FRONT`!
        base_y = vn * (hy_max - 0.014)
        arch = 0.018 * (1.0 - un * un)
        return base_y + arch * vn

    def _camber_xy(x: float, y: float) -> float:
        # Strong wrap-around cylindrical + longitudinal camber (`0.068 m` depth matching `Curved Panel SIDE`!)
        un = float(np.clip(x / hx_max, -1.0, 1.0))
        vn = float(np.clip(y / hy_max, -1.0, 1.0))
        return float(0.068 * (1.0 - 0.76 * (un * un) - 0.24 * (vn * vn)))

    # 1. Double-sided cambered waisted board + closed perimeter walls (`nx=22, ny=28`)
    nx, ny = 22, 28
    us = np.linspace(-1.0, 1.0, nx)
    vs = np.linspace(-1.0, 1.0, ny)
    hu0, hv0, hu1, hv1 = UV_HERO
    lu0, lv0, lu1, lv1 = UV_LACQUER

    front_g = np.zeros((ny, nx, 3), dtype=np.float32)
    back_g = np.zeros((ny, nx, 3), dtype=np.float32)
    f_uv = np.zeros((ny, nx, 2), dtype=np.float32)
    b_uv = np.zeros((ny, nx, 2), dtype=np.float32)
    for iy, vn in enumerate(vs):
        hw = _half_w(float(vn))
        for ix, un in enumerate(us):
            px = float(un) * hw
            py = _arch_y(float(un), float(vn))
            u_i = np.clip(0.5 + 0.490 * (px / hx_max), 0.005, 0.995)
            v_i = np.clip(0.5 - 0.490 * (py / hy_max), 0.005, 0.995)
            in_band = (0.265 <= v_i <= 0.350) or (0.785 <= v_i <= 0.875)
            band_lift = +0.0032 if in_band else 0.0
            zc = _camber_xy(px, py)
            front_g[iy, ix] = (px, py, zc + 0.5 * thick + band_lift)
            back_g[iy, ix] = (px, py, zc - 0.5 * thick)
            f_uv[iy, ix] = (hu0 + u_i * (hu1 - hu0), hv0 + v_i * (hv1 - hv0))
            b_uv[iy, ix] = (lu0 + u_i * (lu1 - lu0), lv0 + v_i * (lv1 - lv0))

    mesh.add_grid(front_g, f_uv, flip=False, crease_deg=38.0, ao_bias=0.98)
    mesh.add_grid(back_g, b_uv, flip=True, crease_deg=48.0, ao_bias=0.93)

    for edge_f, edge_b, flip_w in [
        (front_g[-1, :], back_g[-1, :], True),
        (front_g[0, :], back_g[0, :], False),
        (front_g[:, 0], back_g[:, 0], True),
        (front_g[:, -1], back_g[:, -1], False),
    ]:
        wg = np.stack([edge_b, edge_f], axis=0)
        wuv = np.zeros((2, len(edge_f), 2), dtype=np.float32)
        for k in range(len(edge_f)):
            tk = k / max(len(edge_f) - 1, 1)
            wuv[0, k] = (lu0 + tk * (lu1 - lu0), lv0)
            wuv[1, k] = (lu0 + tk * (lu1 - lu0), lv1)
        mesh.add_grid(wg, wuv, flip=flip_w, crease_deg=32.0, ao_bias=0.92)

    # 2. Top & Bottom Arched Brass Sill Trim Bands!
    for vn_rim in (-0.985, +0.985):
        rim_p = []
        for un in np.linspace(-1.0, 1.0, 23):
            px = float(un) * _half_w(vn_rim)
            py = _arch_y(float(un), vn_rim)
            rim_p.append([px, py, _camber_xy(px, py)])
        mesh.add_tube_path(rim_p, 0.0105, UV_BRASS, n_sides=8, scale_nb=(1.2, 0.9), cap_ends=True, ao_bias=0.92)

    # 3. 4 Real 3D Riveted Brass Corner Mounts!
    _add_brass_l_corner_brackets(
        mesh,
        lambda sx, sy: (sx * _half_w(sy), _arch_y(sx, sy)),
        _camber_xy,
        thick,
        arm_len=0.084,
        arm_w=0.032,
    )

    # 4. Real 3D Central 8-Spoke Golden Dharma Wheel (*Rinbo*, `u_y = +0.018 m`, `r = 0.068 m`)!
    _add_3d_dharma_wheel(mesh, 0.0, +0.018, 0.068, _camber_xy, thick, UV_BRASS)

    # 5. Real 3D Rattan-Wrapped Rear Vertical Grip Bar + Brass Standoffs on `+X` (exact `Curved Panel SIDE` profile)!
    z_grip = _add_ikki_shield_rear_grip(
        mesh, 2.0 * hx_max * 0.88, 2.0 * hy_max * 0.90, _camber_xy, thick, handle_half_y=0.098, batten_x_frac=0.25, batten_h_frac=0.78
    )
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_ikki_prop_atlas(extractor, "curved_front", force_lacquer=True)
    return pack_native_prop_glb(
        "kur_ikki_curved_shield",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Ikki Dharma Curved Tower Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


# ===========================================================================================================
# 6. BUILD ALL 13 PROPS & STRICT AUTOMATED GLB QA AUDIT
# ===========================================================================================================

def audit_all_ikki_glbs(props_list: Sequence[Dict[str, Any]]) -> None:
    """Assert 13 GLBs, `0` untextured primitives, 100% Lengyel `TANGENT` + `TEXCOORD_1` (`UV2`), Verlet `Tassel_0`,
    1K Albedo/Normal + 512 ORM, wide horizontal `oval_shield`, and `<= 580 KB` each."""
    assert len(props_list) == 13, f"Expected 13 Kuruneva Ikki props, got {len(props_list)}"
    for rec in props_list:
        pid = rec["id"]
        assert rec["people"] == "timpar_kuran"
        assert rec["culture_label"] == "Kuruneva (Ikki Leagues)"
        assert rec["subset"] == "Kuruneva — Ikki"
        assert rec["godot_native"] is True

        glb_p = GODOT_DIR / "data" / "characters" / rec["glb"]
        assert glb_p.is_file(), f"Missing output GLB: {glb_p}"
        sz = glb_p.stat().st_size
        assert sz <= MAX_GLB_BYTES, f"{pid}.glb size {sz / 1024.0:.1f} KB exceeds 580 KB limit!"
        j, b = glbio.read_glb(glb_p.read_bytes())
        assert len(j.get("materials", [])) >= 1, f"{pid}: missing materials"

        for m_obj in j["meshes"]:
            for pr in m_obj["primitives"]:
                at = pr["attributes"]
                for req in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1"):
                    assert req in at, f"{pid}: primitive missing {req}!"
                mat = j["materials"][pr["material"]]
                pbr = mat.get("pbrMetallicRoughness", {})
                assert "baseColorTexture" in pbr, f"{pid}: untextured primitive (missing baseColorTexture)!"
                assert "metallicRoughnessTexture" in pbr, f"{pid}: missing metallicRoughnessTexture!"
                assert "normalTexture" in mat, f"{pid}: missing normalTexture!"
                T_tan = glbio.accessor(j, b, at["TANGENT"])
                assert T_tan.shape[1] == 4 and np.isfinite(T_tan).all(), f"{pid}: invalid TANGENT accessor!"

        # Check Verlet Tassel_0 -> Tassel_0_tip node hierarchy on naginata
        if pid == "kur_ikki_naginata":
            node_names = [n.get("name") for n in j["nodes"]]
            assert node_names == ["kur_ikki_naginata", "Tassel_0", "Tassel_0_tip"], f"Invalid naginata nodes: {node_names}"
            assert "l1" in j["nodes"][1].get("extras", {}) and "l2" in j["nodes"][1].get("extras", {})

        # Check wide horizontal oval_shield aspect (`ptp(Z) > ptp(Y)` in canonical `-X` front shield space!)
        if pid == "kur_ikki_oval_shield":
            P_ov = glbio.accessor(j, b, j["meshes"][0]["primitives"][0]["attributes"]["POSITION"])
            span_y = float(np.ptp(P_ov[:, 1]))
            span_z = float(np.ptp(P_ov[:, 2]))
            assert span_z > span_y * 1.20, f"kur_ikki_oval_shield rotated sideways! span_z={span_z:.3f}, span_y={span_y:.3f}"

        # Check image dimensions (`1024x1024` baseColor & normal, `512x512` orm)
        for im_meta in j["images"]:
            bv = j["bufferViews"][im_meta["bufferView"]]
            raw = bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])
            im = Image.open(io.BytesIO(raw))
            nm = im_meta.get("name", "")
            if nm.endswith("_orm"):
                assert im.size == (512, 512), f"{pid}: expected 512x512 ORM, got {im.size}"
            else:
                assert im.size == (1024, 1024), f"{pid}: expected 1024x1024 {nm}, got {im.size}"


def build_all_kuruneva_ikki_arms(sheet_path: Path = DEFAULT_CONCEPT_SHEET) -> List[Dict[str, Any]]:
    extractor = IkkiConceptExtractor(sheet_path=sheet_path)
    builders = [
        build_kur_ikki_naginata,
        build_kur_ikki_yari,
        build_kur_ikki_katana,
        build_kur_ikki_katana_scabbard,
        build_kur_ikki_dha,
        build_kur_ikki_dha_scabbard,
        build_kur_ikki_bow,
        build_kur_ikki_arrow,
        build_kur_ikki_tate_shield,
        build_kur_ikki_round_shield,
        build_kur_ikki_oval_shield,
        build_kur_ikki_buckler,
        build_kur_ikki_curved_shield,
    ]
    return [fn(extractor) for fn in builders]


def main() -> None:
    t0 = time.perf_counter()
    print("=== Compiling 13 Godot-Native 1K PBR Kuruneva `Ikki` Props (2D Orthographic Concept -> Sculpted 3D) ===")
    props_list = build_all_kuruneva_ikki_arms()
    audit_all_ikki_glbs(props_list)
    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=None,
        male_items=[],
        female_items=[],
        props_list=props_list,
        elapsed_sec=elapsed,
        manifest_stem="kuruneva_ikki_arms",
    )


if __name__ == "__main__":
    main()
