#!/usr/bin/env python3
"""Godot-Native Kuruneva `Suudme` 2D-to-3D Arsenal Builder (`godot/tools/godot_native_garments/kuruneva_suudme_arms_native.py`).

Builds all 13 museum-grade Godot-native 1K PBR props (`kur_suud_*.glb`) for the Kuruneva `Suudme` River-Courts
(`people: "hayrant"`) directly from the orthographic Front + Side concept sheet (`media_1796005528073_cdb7b883.jpg`):
  - Extracts, masks, de-shadows, Voronoi-inpaints, and de-lights exact FRONT orthographic artwork panels, paired
    with semantic per-pixel PBR material classification:
      * Imperial emerald-jade urushi lacquer (`rough=0.25..0.32, metal=0.0`) & dyed basketry (`rough=0.72..0.78, metal=0.0`)
      * Burnished temple gold (`metal=0.92, rough=0.22`) — sculpted lotus blossoms, pagodas, solar crests & river waves
      * Inlaid ivory / celadon 8-petal floral stars (`rough=0.34, metal=0.0`)
      * Fullered & 4-bevel high-carbon steel (`metal=0.93, rough=0.23`)
  - Sculpts 13 true-3D props matching both FRONT and SIDE technical views:
      1.  `kur_suud_dha_sword`            (curved single-edged dha sabre, +Z convex edge, 3D lotus guard/ricasso/pommel)
      2.  `kur_suud_dha_scabbard`         (curved emerald/gold lotus scabbard, mouth [0,+0.045,0], 2 3D gold rings on -Z)
      3.  `kur_suud_longsword`            (straight fullered double-edged blade, 3D S-scrolled gold lotus guard & pommel)
      4.  `kur_suud_longsword_scabbard`   (straight pagoda/sun/wave emerald scabbard, 2 3D gold suspension rings on -Z)
      5.  `kur_suud_spear`                (4-bevel steel leaf head, 3D gold lotus-calyx socket, emerald/star shaft, butt-cap)
      6.  `kur_suud_axe`                  (flared bearded steel battle-axe, +Z convex bit, S-curved emerald/gold haft, lotus pommel)
      7.  `kur_suud_bow`                  (double-reflexed gull-wing emerald/gold composite bow, ZERO static bowstring, gold siyahs)
      8.  `kur_suud_arrow`                (+Z 0.78 m nock-to-tip contract, golden hardwood shaft, 3 emerald vanes, silver leaf head)
      9.  `kur_suud_round_shield`         (~0.72 m dia, 3D steel umbo + sculpted 12-petal gold lotus, pagoda/waves, riveted rim)
      10. `kur_suud_oval_shield`          (~0.68x0.76 m dyed-emerald woven basketry dish, 3D coiled golden-rattan stitched rim)
      11. `kur_suud_buckler`              (~0.42 m dia fist-buckler, 3D steel central boss, 4 floral stars, riveted gold rim)
      12. `kur_suud_rectangular_shield`   (~0.78 m W x 0.54 m H wide horizontal upright plank shield, sun/pagoda/waves/lotus)
      13. `kur_suud_curved_shield`        (~0.56 m W x 0.84 m H heater/kite cambered shield, 16-ray sun, pagoda, waves & lotus)
  - Emits lean glTF 2.0 binaries (`<= 580 KB` each, `0` untextured primitives) with `1024x1024` sRGB Albedo (JPEG Q95),
    `1024x1024` OpenGL Tangent Normal (JPEG Q95), `512x512` 4:4:4 Packed ORM (`R=3D Baked AO, G=Roughness, B=Metallic`),
    analytical Lengyel `TANGENT`s, and signed `[-1..+1]` `TEXCOORD_1` (`UV2`) bevel coordinates on 100% of primitives.
  - Writes isolated manifest `godot/tools/godot_native_garments/out/kuruneva_suudme_arms_manifest.json` (`0` files in
    `core/charactermodels/`, `0` direct edits to `godot_native_props.json`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/kuruneva_suudme_arms_native.py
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
OUT_MANIFEST = HERE / "out" / "kuruneva_suudme_arms_manifest.json"

DEFAULT_CONCEPT_SHEET = Path(
    r"C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/.user_uploaded/media_1796005528073_cdb7b883.jpg"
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

CULTURE_ID = "hayrant"
CULTURE_LABEL = "Kuruneva (Suudme River-Courts)"
SUBSET_LABEL = "Kuruneva — Suudme"

# Exact measured pixel bounding boxes `(x0, y0, x1, y1)` of FRONT artwork in `media_1796005528073_cdb7b883.jpg` (1024x682)
PANEL_BOXES: Dict[str, Tuple[int, int, int, int]] = {
    "dha_sword":      (45,  29, 476,  96),
    "dha_scabbard":   (92,  94, 470, 145),
    "longsword":      (27, 178, 485, 256),
    "long_scabbard":  (77, 248, 489, 295),
    "spear":          (28, 363, 490, 385),
    "axe":           (125, 434, 470, 525),
    "bow":            (56, 554, 474, 609),
    "arrow":         (149, 616, 401, 632),
    "round_shield":  (718,  16, 870, 161),
    "oval_shield":   (720, 166, 867, 316),
    "buckler":       (745, 321, 839, 411),
    "rect_shield":   (737, 421, 908, 523),
    "curved_shield": (738, 533, 851, 665),
}

PARCHMENT_RGB = np.array([238.0, 219.0, 193.0], dtype=np.float32)


# ===========================================================================================================
# 1. ROTATION, NORMAL, UV2 BEVEL & SCULPTED 3D MESH PRIMITIVES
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
# Includes +6.5 deg external forearm clearance tilt around Y so wide/cambered rims never clip bulky LeftForeArm sleeves!
R_SHIELD_CANON = rot_y(6.5) @ rot_x(180.0) @ rot_y(-90.0)


def split_crease_normals(
    P: np.ndarray,
    UV: np.ndarray,
    UV2: np.ndarray,
    T: np.ndarray,
    crease_deg: float = 38.0,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Compute crisp hard-creased vertex normals by splitting vertices across sharp dihedral edges (`> crease_deg`)."""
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
    """High-precision procedural 3D prop mesh builder with UV rect mapping, signed UV2 bevels, and crease control."""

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
        crease_deg: float = 42.0,
        ao_bias: float = 1.0,
        UV2: Optional[np.ndarray] = None,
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
        closed_cols: bool = False,
    ) -> None:
        R_cnt, C_cnt = pts.shape[:2]
        flat_p = pts.reshape(-1, 3).astype(np.float32)
        flat_uv = uvs.reshape(-1, 2).astype(np.float32)

        # Signed [-1..+1] `UV2` (`TEXCOORD_1`) strip/rim edge-bevel coordinates matching `compiler.py`
        v_lin = np.linspace(-1.0, 1.0, R_cnt, dtype=np.float32)[:, None]
        if closed_cols:
            u_lin = np.zeros((1, C_cnt), dtype=np.float32)
        else:
            u_lin = np.linspace(-1.0, 1.0, C_cnt, dtype=np.float32)[None, :]
        uv2_grid = np.dstack([np.broadcast_to(u_lin, (R_cnt, C_cnt)), np.broadcast_to(v_lin, (R_cnt, C_cnt))])
        flat_uv2 = uv2_grid.reshape(-1, 2).astype(np.float32)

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
        self.append_raw(flat_p, flat_uv, np.asarray(tris, dtype=np.int32), crease_deg=crease_deg, ao_bias=ao_bias, UV2=flat_uv2)

    def add_lathe_y(
        self,
        stations: Sequence[Tuple[float, float, float]],
        uv_rect: Tuple[float, float, float, float],
        n_seg: int = 20,
        offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        crease_deg: float = 48.0,
        ortho_uv_y_span: Optional[Tuple[float, float]] = None,
        flute_lobes: int = 0,
        flute_amp: float = 0.0,
        ao_bias: float = 1.0,
    ) -> None:
        """Revolve `(y, rx, rz)` stations around `+Y`. Note `ortho_uv_y_span=(y_at_u0, y_at_u1)` supports both
        left-to-right (`y_at_u0 < y_at_u1`) and right-to-left (`y_at_u0 > y_at_u1`, e.g. spear/axe) concept panels!"""
        R_cnt = len(stations)
        C_cnt = n_seg + 1
        pts = np.zeros((R_cnt, C_cnt, 3), dtype=np.float32)
        uvs = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
        u0, v0, u1, v1 = uv_rect
        ox, oy, oz = offset
        for i, (yv, rx, rz) in enumerate(stations):
            t_v = i / max(R_cnt - 1, 1)
            lobe_env = math.sin(math.pi * np.clip(t_v, 0.0, 1.0)) if flute_lobes > 0 else 0.0
            for j in range(C_cnt):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                fl = 1.0 + flute_amp * lobe_env * math.cos(flute_lobes * ang) if flute_lobes > 0 else 1.0
                pts[i, j] = (ox + math.cos(ang) * rx * fl, oy + yv, oz + math.sin(ang) * rz * fl)
                if ortho_uv_y_span is not None:
                    ya, yb = ortho_uv_y_span
                    denom = yb - ya
                    u_f = np.clip((yv - ya) / (denom if abs(denom) > 1e-6 else 1e-6), 0.0, 1.0)
                    v_f = 0.5 - 0.46 * math.sin(ang)
                    uvs[i, j] = (u0 + u_f * (u1 - u0), v0 + v_f * (v1 - v0))
                else:
                    uvs[i, j] = (u0 + (j / float(n_seg)) * (u1 - u0), v0 + t_v * (v1 - v0))
        self.add_grid(pts, uvs, crease_deg=crease_deg, ao_bias=ao_bias, closed_cols=True)

    def add_lotus_calyx_y(
        self,
        y_base: float,
        y_tip: float,
        r_base_x: float,
        r_base_z: float,
        r_flare_x: float,
        r_flare_z: float,
        n_petals: int,
        uv_rect: Tuple[float, float, float, float],
        invert: bool = False,
        z_offset: float = 0.0,
        ao_bias: float = 0.92,
    ) -> None:
        """Sculpt a 3D multi-petal golden lotus crown / calyx ring around `+Y`."""
        u0, v0, u1, v1 = uv_rect
        for kp in range(n_petals):
            a_mid = kp * (2.0 * math.pi / n_petals)
            da = (math.pi / n_petals) * 0.96
            R_p, C_p = 5, 5
            pts = np.zeros((R_p, C_p, 3), dtype=np.float32)
            uvs = np.zeros((R_p, C_p, 2), dtype=np.float32)
            for i in range(R_p):
                tv = i / float(R_p - 1)
                yv = (y_tip + (1.0 - tv) * (y_base - y_tip)) if invert else (y_base + tv * (y_tip - y_base))
                # Petal narrows gracefully to a pointed lotus tip at tv=1
                w_frac = math.cos(0.46 * math.pi * (tv ** 1.35))
                flare = tv ** 0.85
                rx = r_base_x + flare * (r_flare_x - r_base_x)
                rz = r_base_z + flare * (r_flare_z - r_base_z)
                for j in range(C_p):
                    un = (j / float(C_p - 1)) * 2.0 - 1.0
                    ang = a_mid + un * da * max(0.06, w_frac)
                    # Raised central petal midrib!
                    rib = 1.0 + 0.14 * (1.0 - un * un) * math.sin(math.pi * min(1.0, tv * 1.15))
                    pts[i, j] = (math.cos(ang) * rx * rib, yv, z_offset + math.sin(ang) * rz * rib)
                    uvs[i, j] = (u0 + (0.5 + 0.45 * un * w_frac) * (u1 - u0), v0 + tv * (v1 - v0))
            self.add_grid(pts, uvs, flip=invert, crease_deg=34.0, ao_bias=ao_bias)

    def add_tube_path(
        self,
        path_xyz: Sequence[Sequence[float]],
        radii: Any,
        uv_rect: Tuple[float, float, float, float],
        n_sides: int = 10,
        cap_ends: bool = True,
        crease_deg: float = 52.0,
        ao_bias: float = 0.94,
    ) -> None:
        """Sweep a smooth 3D tube along `path_xyz` using parallel-transport frames (zero Frenet twist!)."""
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
        for i, (cp, nv, bv, rr) in enumerate(stations):
            tv = i / max(R_cnt - 1, 1)
            for j in range(C_cnt):
                ang = (j % n_sides) * (2.0 * math.pi / n_sides)
                grid[i, j] = cp + (math.cos(ang) * nv + math.sin(ang) * bv) * rr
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
        """Build a solid 6-face beveled/cambered plank, collar, or batten aligned to `(ax_u, ax_v, ax_w)`."""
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
# 2. CONCEPT SHEET EXTRACTION, DE-LIGHTING & KURUNEVA EMERALD-LACQUER / TEMPLE-GOLD 1K PBR SYNTHESIZER
# ===========================================================================================================

class ConceptSheetExtractor:
    """Extracts, masks, Voronoi-inpaints, de-lights, and semantically classifies Kuruneva `Suudme` panels."""

    def __init__(self, sheet_path: Path = DEFAULT_CONCEPT_SHEET) -> None:
        if not sheet_path.is_file():
            raise FileNotFoundError(f"Missing Kuruneva Suudme concept sheet: {sheet_path}")
        self.sheet_rgb = np.asarray(Image.open(sheet_path).convert("RGB"), dtype=np.float32)

    def _apply_panel_mask_cleanups(self, panel_key: str, fg: np.ndarray) -> np.ndarray:
        """Strip adjacent label text, scabbard ring tips, or static bowstrings before Voronoi border extrapolation!"""
        h, w = fg.shape
        yy, xx = np.ogrid[:h, :w]
        if panel_key == "dha_sword":
            # Strip 'Dha Sword' label at top-left while preserving curved blade tip on right; strip scabbard ring tips at bottom
            fg = fg & ~((yy < 16) & (xx < 265))
            fg = fg & ~((yy > 61) & (((xx > 102) & (xx < 140)) | ((xx > 298) & (xx < 336))))
        elif panel_key == "dha_scabbard":
            # Exclude protruding suspension ring arches at top (sculpted in real 3D!) so scabbard spine UVs stay clean
            fg = fg & ~((yy < 11) & (((xx > 52) & (xx < 88)) | ((xx > 248) & (xx < 284))))
        elif panel_key == "longsword":
            # Keep tall S-scrolled crossguard quillons at xx in [90..128], strip 'Long Sword' text & scabbard ring elsewhere
            outside_guard = (xx < 90) | (xx > 128)
            fg = fg & ~(outside_guard & ((yy < 20) | (yy > 53)))
        elif panel_key == "long_scabbard":
            # Exclude top suspension ring arches (sculpted in real 3D!)
            fg = fg & ~(yy < 15)
        elif panel_key == "bow":
            # ZERO static bowstring pixels (`yy in [9..22], xx in [38..380]`)!
            fg = fg & ~((yy >= 9) & (yy <= 22) & (xx >= 38) & (xx <= 380))
        return fg

    def extract_panel(
        self,
        panel_key: str,
        out_w: int,
        out_h: int,
        force_steel_u_ranges: Sequence[Tuple[float, float]] = (),
        force_gold_u_ranges: Sequence[Tuple[float, float]] = (),
        steel_center_disc_r: float = 0.0,
        is_basketry: bool = False,
        is_wood_shaft_u_range: Optional[Tuple[float, float]] = None,
    ) -> Dict[str, np.ndarray]:
        """Return `(albedo_lin, normal_xyz, roughness, metallic, ao)` at `(out_h, out_w)`."""
        x0, y0, x1, y1 = PANEL_BOXES[panel_key]
        sub = self.sheet_rgb[y0:y1, x0:x1].copy()

        # 1. Foreground segmentation rejecting warm parchment & drop shadows while preserving silver steel & ivory
        diff_bg = np.linalg.norm(sub - PARCHMENT_RGB[None, None, :], axis=-1)
        warmth = sub[..., 0] - sub[..., 2]  # Parchment warmth ~ +45; steel warmth ~ +12..+26; emerald warmth < 0
        is_steel_or_emerald = (warmth < 30.0) & (sub.mean(axis=-1) > 65.0)
        ratio = sub / PARCHMENT_RGB[None, None, :]
        rm = ratio.mean(axis=-1)
        rs = ratio.max(axis=-1) - ratio.min(axis=-1)
        is_drop_shadow = (rm > 0.72) & (rm < 1.03) & (rs < 0.088) & (~is_steel_or_emerald)
        fg = ((diff_bg > 25.0) | is_steel_or_emerald) & (~is_drop_shadow)
        fg = binary_closing(fg, structure=np.ones((3, 3), dtype=bool))
        fg = self._apply_panel_mask_cleanups(panel_key, fg)

        dist_in = distance_transform_edt(fg)
        core_fg = dist_in >= 1.25
        fg_clean = core_fg if core_fg.sum() > 0.62 * max(int(fg.sum()), 1) else fg

        # 2. Nearest-foreground Voronoi extrapolation across all background pixels -> ZERO parchment bleed!
        if fg_clean.any() and not fg_clean.all():
            _, nearest_idx = distance_transform_edt(~fg_clean, return_indices=True)
            filled_srgb = sub[nearest_idx[0], nearest_idx[1]]
        else:
            filled_srgb = sub

        im_up = Image.fromarray(np.clip(np.rint(filled_srgb), 0, 255).astype(np.uint8), "RGB").resize(
            (out_w, out_h), Image.LANCZOS
        )
        srgb = np.asarray(im_up, dtype=np.float32) / 255.0

        # 3. Gentle De-Lighting: remove broad vignette shading while keeping emerald/gold/ivory contrast crisp
        lum = 0.2126 * srgb[..., 0] + 0.7152 * srgb[..., 1] + 0.0722 * srgb[..., 2]
        sigma_y = max(6.0, out_h * 0.22)
        sigma_x = max(8.0, out_w * 0.18)
        illum_low = gaussian_filter(lum, sigma=(sigma_y, sigma_x), mode="nearest")
        target_mean = float(np.clip(np.median(lum), 0.28, 0.58))
        delight_gain = np.clip((target_mean / np.maximum(illum_low, 0.14)) ** 0.30, 0.84, 1.22)
        srgb_delit = np.clip(srgb * delight_gain[..., None], 0.0, 1.0)

        # 4. Semantic Per-Pixel PBR Classification:
        #    (A) Emerald-Jade Lacquer / Woven Basketry (`G - R > 0.05`)
        #    (B) Burnished Temple Gold (`R - B > 0.21` & `G - R < -0.04` & not outer rattan/wood shaft)
        #    (C) Polished High-Carbon Steel (`force_steel_u_ranges` / `steel_center_disc_r` / cool neutral metallic)
        #    (D) Inlaid Ivory / Celadon 8-Petal Floral Stars (`sat < 0.20, lum > 0.44`, non-steel)
        r_c, g_c, b_c = srgb_delit[..., 0], srgb_delit[..., 1], srgb_delit[..., 2]
        sat = np.maximum(np.maximum(r_c, g_c), b_c) - np.minimum(np.minimum(r_c, g_c), b_c)
        warm_rb = r_c - b_c
        green_dom = g_c - r_c

        u_grid = (np.arange(out_w, dtype=np.float32)[None, :] + 0.5) / max(out_w, 1)
        v_grid = (np.arange(out_h, dtype=np.float32)[:, None] + 0.5) / max(out_h, 1)
        rad_center = np.sqrt((u_grid - 0.5) ** 2 + (v_grid - 0.5) ** 2) * 2.0  # 0 at center, ~1 at edge

        emerald_w = np.clip((green_dom - 0.03) / 0.10, 0.0, 1.0)

        # Steel mask
        steel_w = np.zeros((out_h, out_w), dtype=np.float32)
        for ua, ub in force_steel_u_ranges:
            steel_w = np.maximum(steel_w, ((u_grid >= ua) & (u_grid <= ub)).astype(np.float32) * (1.0 - emerald_w))
        if steel_center_disc_r > 0.0:
            disc_w = np.clip((steel_center_disc_r - rad_center) / 0.035, 0.0, 1.0)
            steel_w = np.maximum(steel_w, disc_w)

        # Gold mask (excluding coiled rattan rim on `oval_shield` at `rad_center > 0.83` and hardwood arrow shaft!)
        gold_chroma = (
            np.clip((warm_rb - 0.19) / 0.13, 0.0, 1.0)
            * np.clip((-0.03 - green_dom) / 0.08, 0.0, 1.0)
            * np.clip((r_c - 0.34) / 0.16, 0.0, 1.0)
            * (1.0 - steel_w)
        )
        if is_basketry:
            # Outer coiled rim on `oval_shield` is natural golden rattan (`metal=0.0`), while inner lotus/pagoda/waves are gold!
            rattan_rim_gate = np.clip((0.83 - rad_center) / 0.05, 0.0, 1.0)
            gold_chroma *= rattan_rim_gate
        if is_wood_shaft_u_range is not None:
            wa, wb = is_wood_shaft_u_range
            in_shaft = ((u_grid >= wa) & (u_grid <= wb)).astype(np.float32)
            gold_chroma *= (1.0 - in_shaft)
        for ua, ub in force_gold_u_ranges:
            in_g = ((u_grid >= ua) & (u_grid <= ub)).astype(np.float32) * (1.0 - steel_w) * (1.0 - emerald_w * 0.85)
            gold_chroma = np.maximum(gold_chroma, in_g * 0.95)

        # Ivory floral stars mask
        ivory_w = (
            np.clip((lum - 0.44) / 0.14, 0.0, 1.0)
            * np.clip((0.21 - sat) / 0.10, 0.0, 1.0)
            * (1.0 - steel_w)
            * (1.0 - gold_chroma)
            * (1.0 - emerald_w)
        )

        # Conductor Albedo Conditioning:
        #   - On `metallic=0.92` temple gold, shadowed 2D paint (`R~0.48`) would render dark muddy brown in Forward+ PBR;
        #     lift gold baseColor cleanly toward luminous 22k temple gold `(0.90, 0.73, 0.34)` while keeping relief shading!
        #   - On `metallic=0.93` forged steel, neutralize warm parchment tint toward crisp polished silver-steel `(0.80, 0.83, 0.86)`!
        gold_ref = np.array([0.91, 0.74, 0.35], dtype=np.float32)[None, None, :] * np.clip(0.72 + 0.42 * lum[..., None], 0.68, 1.06)
        steel_ref = np.array([0.79, 0.82, 0.86], dtype=np.float32)[None, None, :] * np.clip(0.66 + 0.44 * lum[..., None], 0.58, 1.04)
        srgb_pbr = (
            srgb_delit * (1.0 - 0.55 * gold_chroma[..., None] - 0.68 * steel_w[..., None])
            + gold_ref * (0.55 * gold_chroma[..., None])
            + steel_ref * (0.68 * steel_w[..., None])
        )
        alb_lin = np.power(np.clip(srgb_pbr, 0.0, 1.0), 2.2).astype(np.float32)

        metallic = np.clip(0.92 * gold_chroma + 0.93 * steel_w, 0.0, 0.94).astype(np.float32)

        # Roughness spread:
        #   - Burnished temple gold: `0.22`
        #   - Brushed/forged steel: `0.24`
        #   - Imperial emerald-jade urushi lacquer: `0.27` (or dyed woven basketry `0.75` when `is_basketry=True`!)
        #   - Inlaid ivory floral stars: `0.34`
        emerald_rough = 0.75 if is_basketry else 0.27
        non_metal_rough = (
            emerald_w * emerald_rough
            + ivory_w * 0.34
            + np.maximum(0.0, 1.0 - emerald_w - ivory_w) * (0.56 if is_basketry else 0.36)
        )
        roughness = (
            gold_chroma * 0.22
            + steel_w * 0.24
            + np.maximum(0.0, 1.0 - gold_chroma - steel_w) * non_metal_rough
        )
        roughness = np.clip(roughness + 0.04 * (0.5 - lum), 0.16, 0.90).astype(np.float32)

        # 5. Multi-Scale OpenGL Tangent Normal Synthesis:
        #    Crisp embossed golden filigree/lotus/pagoda/wave step relief + basketry weave (where applicable) + library micro-normals!
        TAU = 2.0 * math.pi
        lum_hi = lum - gaussian_filter(lum, sigma=3.2)
        gold_step = gold_chroma - gaussian_filter(gold_chroma, sigma=2.0)
        basket_hgt = 0.0
        if is_basketry:
            warp = 0.5 + 0.5 * np.sin(TAU * u_grid * (out_w / 7.5))
            weft = 0.5 + 0.5 * np.sin(TAU * v_grid * (out_h / 5.0))
            basket_hgt = 0.18 * emerald_w * (0.55 * warp + 0.45 * weft - 0.5)

        hgt_comp = np.clip(0.50 + 1.25 * lum_hi + 0.32 * gold_step + basket_hgt, 0.0, 1.0)
        nrm_art = _sobel_height_to_normal(hgt_comp.astype(np.float32), strength=3.3)

        lib_gold = load_library_pbr("metal.gold", size=256)
        lib_steel = load_library_pbr("metal.steel.brushed", size=256)
        lib_surf = load_library_pbr("straw.reed.plaited" if is_basketry else "wood.lacquer", size=256)
        if lib_gold is not None and lib_gold.get("normal_xyz") is not None:
            n_au = _tile_sample_2d(lib_gold["normal_xyz"], out_h, out_w, max(1.0, out_w / 200.0), max(1.0, out_h / 200.0))
            nrm_art = np.where(gold_chroma[..., None] > 0.38, _blend_rnm(nrm_art, n_au, 0.42), nrm_art)
        if lib_steel is not None and lib_steel.get("normal_xyz") is not None:
            n_st = _tile_sample_2d(lib_steel["normal_xyz"], out_h, out_w, max(1.0, out_w / 180.0), max(1.0, out_h / 180.0))
            nrm_art = np.where(steel_w[..., None] > 0.38, _blend_rnm(nrm_art, n_st, 0.48), nrm_art)
        if lib_surf is not None and lib_surf.get("normal_xyz") is not None:
            n_sf = _tile_sample_2d(lib_surf["normal_xyz"], out_h, out_w, max(1.0, out_w / 160.0), max(1.0, out_h / 160.0))
            nrm_art = np.where((gold_chroma + steel_w)[..., None] <= 0.38, _blend_rnm(nrm_art, n_sf, 0.48 if is_basketry else 0.25), nrm_art)

        nrm_art /= np.maximum(np.linalg.norm(nrm_art, axis=-1, keepdims=True), 1e-6)
        ao_det = np.clip(0.90 + 0.26 * lum_hi, 0.64, 1.0).astype(np.float32)

        return {
            "albedo_lin": alb_lin,
            "normal_xyz": nrm_art.astype(np.float32),
            "roughness": roughness,
            "metallic": metallic,
            "ao": ao_det,
        }


def make_library_strip(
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
    """Synthesize a rich PBR swatch strip backed by `core/materials/library/<lib_id>` (`albedo`, `normal`, `roughness`, `ao`)."""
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
            # Keep metallic gold/steel clean and bright; apply fuller texture chroma on wood/rattan/cloth
            cm_blend = 0.42 if metallic > 0.6 else 0.85
            alb = np.clip(alb * ((1.0 - cm_blend) + cm_blend * cm), 0.0, 1.0)
        if lib.get("normal_xyz") is not None:
            ln = _tile_sample_2d(lib["normal_xyz"], out_h, out_w, rep_u, rep_v)
            nrm = _blend_rnm(nrm, ln, 0.65 if metallic > 0.6 else 0.85)
            grain = 0.93 + 0.14 * np.clip(ln[..., 0] * 0.5 + 0.5, 0.0, 1.0)
            alb = np.clip(alb * grain[..., None], 0.0, 1.0)
        if lib.get("roughness") is not None:
            lr = _tile_sample_2d(lib["roughness"], out_h, out_w, rep_u, rep_v)
            rgh = np.clip(0.72 * rgh + 0.28 * lr, 0.12, 0.95)
        if lib.get("ao") is not None:
            la = _tile_sample_2d(lib["ao"], out_h, out_w, rep_u, rep_v)
            ao = np.clip(0.45 + 0.55 * la, 0.55, 1.0)

    if extra_relief == "coiled_cane":
        v = (np.arange(out_h, dtype=np.float32)[:, None] + 0.5) / max(out_h, 1)
        u = (np.arange(out_w, dtype=np.float32)[None, :] + 0.5) / max(out_w, 1)
        coils = 0.5 + 0.5 * np.sin(2.0 * math.pi * v * 9.0)
        bind = 0.5 + 0.5 * np.sin(2.0 * math.pi * u * 28.0)
        hgt = np.clip(0.65 * coils + 0.35 * bind, 0.0, 1.0).astype(np.float32)
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(hgt, 2.9), 0.75)
        alb = np.clip(alb * (0.86 + 0.24 * coils[..., None]), 0.0, 1.0)
        ao = np.clip(ao * (0.78 + 0.22 * coils), 0.50, 1.0)
    elif extra_relief == "emerald_cord":
        v = (np.arange(out_h, dtype=np.float32)[:, None] + 0.5) / max(out_h, 1)
        u = (np.arange(out_w, dtype=np.float32)[None, :] + 0.5) / max(out_w, 1)
        ribs = np.abs(np.sin(math.pi * (u * 34.0 + 0.35 * np.sin(2.0 * math.pi * v * 4.0)))) ** 0.62
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(ribs.astype(np.float32), 3.0), 0.78)
        alb = np.clip(alb * (0.82 + 0.28 * ribs[..., None]), 0.0, 1.0)
        ao = np.clip(ao * (0.76 + 0.24 * ribs), 0.48, 1.0)
    elif extra_relief == "emerald_vane":
        v = (np.arange(out_h, dtype=np.float32)[:, None] + 0.5) / max(out_h, 1)
        u = (np.arange(out_w, dtype=np.float32)[None, :] + 0.5) / max(out_w, 1)
        barbs = 0.5 + 0.5 * np.sin(2.0 * math.pi * (v * 48.0 - u * 16.0))
        sheen = 0.5 + 0.5 * np.cos(2.0 * math.pi * (v * 3.0))
        deep_em = np.asarray(srgb_hex_to_lin("#11452d"), dtype=np.float32)
        bright_em = np.asarray(srgb_hex_to_lin("#257a52"), dtype=np.float32)
        t_em = np.clip(0.35 + 0.45 * sheen, 0.0, 1.0)[..., None]
        alb = (deep_em[None, None, :] * (1.0 - t_em) + bright_em[None, None, :] * t_em) * (0.86 + 0.20 * barbs[..., None])
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(barbs.astype(np.float32), 2.7), 0.82)
        ao = np.clip(0.80 + 0.20 * barbs, 0.62, 1.0).astype(np.float32)

    return {"albedo_lin": alb, "normal_xyz": nrm, "roughness": rgh, "metallic": met, "ao": ao}


# Standard 5-Band 1024x1024 Kuruneva `Suudme` Atlas Layout per Prop:
#   Band 0 (Hero Orthographic Panel):      y in [0 .. 576)    -> UV v in [0.004, 0.558]
#   Band 1 (Burnished Temple Gold):        y in [576 .. 688)  -> UV v in [0.568, 0.666] (`metal=0.92, rough=0.22`)
#   Band 2 (Emerald Lacquer / Cord / Cane):y in [688 .. 800)  -> UV v in [0.678, 0.775]
#   Band 3 (Forged Fullered Steel):        y in [800 .. 912)  -> UV v in [0.787, 0.885] (`metal=0.93, rough=0.23`)
#   Band 4 (River-Teak Wood / Emerald Vane):y in [912 .. 1024)-> UV v in [0.896, 0.994]
UV_HERO    = (0.004, 0.004, 0.996, 0.558)
UV_GOLD    = (0.010, 0.568, 0.990, 0.666)
UV_EMERALD = (0.010, 0.678, 0.990, 0.775)
UV_STEEL   = (0.010, 0.787, 0.990, 0.885)
UV_WOOD    = (0.010, 0.896, 0.990, 0.994)


def hero_sub_uv(u_lo: float, u_hi: float, v_lo: float = 0.0, v_hi: float = 1.0) -> Tuple[float, float, float, float]:
    """Map normalized `[0..1]` panel sub-coordinates into `UV_HERO`."""
    hu0, hv0, hu1, hv1 = UV_HERO
    return (
        hu0 + u_lo * (hu1 - hu0),
        hv0 + v_lo * (hv1 - hv0),
        hu0 + u_hi * (hu1 - hu0),
        hv0 + v_hi * (hv1 - hv0),
    )


def build_prop_atlas(
    extractor: ConceptSheetExtractor,
    panel_key: str,
    force_steel_u_ranges: Sequence[Tuple[float, float]] = (),
    force_gold_u_ranges: Sequence[Tuple[float, float]] = (),
    steel_center_disc_r: float = 0.0,
    is_basketry: bool = False,
    is_wood_shaft_u_range: Optional[Tuple[float, float]] = None,
    gold_hex: str = "#e4bb55",
    emerald_lib: str = "wood.lacquer",
    emerald_hex: str = "#16573b",
    emerald_rough: float = 0.27,
    emerald_relief: str = "",
    steel_hex: str = "#cbd1d8",
    steel_rough: float = 0.23,
    steel_metal: float = 0.93,
    wood_lib: str = "wood.mahogany",
    wood_hex: str = "#734627",
    wood_rough: float = 0.40,
    wood_relief: str = "",
) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Assemble full `1024x1024` `(albedo_lin, normal_xyz, orm_1024)` for a Kuruneva `Suudme` prop."""
    H = W = TEX_SIZE
    alb = np.zeros((H, W, 3), dtype=np.float32)
    nrm = np.zeros((H, W, 3), dtype=np.float32)
    nrm[..., 2] = 1.0
    orm = np.zeros((H, W, 3), dtype=np.float32)
    orm[..., 0] = 1.0
    orm[..., 1] = 0.50

    strips = [
        (
            0,
            576,
            extractor.extract_panel(
                panel_key,
                W,
                576,
                force_steel_u_ranges=force_steel_u_ranges,
                force_gold_u_ranges=force_gold_u_ranges,
                steel_center_disc_r=steel_center_disc_r,
                is_basketry=is_basketry,
                is_wood_shaft_u_range=is_wood_shaft_u_range,
            ),
        ),
        (576, 688, make_library_strip("metal.gold", gold_hex, W, 112, roughness=0.22, metallic=0.92, rep_u=4.0, rep_v=1.2)),
        (688, 800, make_library_strip(emerald_lib, emerald_hex, W, 112, roughness=emerald_rough, metallic=0.0, rep_u=5.0, rep_v=1.4, extra_relief=emerald_relief)),
        (800, 912, make_library_strip("metal.steel.brushed", steel_hex, W, 112, roughness=steel_rough, metallic=steel_metal, rep_u=4.0, rep_v=1.2)),
        (912, 1024, make_library_strip(wood_lib, wood_hex, W, 112, roughness=wood_rough, metallic=0.0, rep_u=4.5, rep_v=1.2, extra_relief=wood_relief)),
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
            v_ao = np.clip((1.0 - 0.52 * occ.mean(axis=1)) * ao_bias, 0.40, 1.0).astype(np.float32)

            ao_splat = np.ones((ORM_SIZE, ORM_SIZE), dtype=np.float32)
            ux = np.clip((UV[:, 0] * (ORM_SIZE - 1)).astype(np.int32), 0, ORM_SIZE - 1)
            vy = np.clip((UV[:, 1] * (ORM_SIZE - 1)).astype(np.int32), 0, ORM_SIZE - 1)
            np.minimum.at(ao_splat, (vy, ux), v_ao)
            ao_smooth = gaussian_filter(ao_splat, sigma=2.2)
            ao_512 = np.clip(ao_512 * (0.25 + 0.75 * ao_smooth), 0.30, 1.0)

    return np.dstack([ao_512, np.clip(rgh_512, 0.08, 0.98), np.clip(met_512, 0.0, 1.0)]).astype(np.float32)


def pack_native_prop_glb(
    prop_id: str,
    mesh: SculptMesh,
    alb_lin: np.ndarray,
    nrm_xyz: np.ndarray,
    orm_1024: np.ndarray,
    prop_meta: Dict[str, Any],
) -> Dict[str, Any]:
    """Pack binary glTF 2.0 (`<= 580 KB`) with 1K JPEG Q95 Albedo/Normal + 512 ORM (4:4:4) + Lengyel `TANGENT` + `TEXCOORD_1` (`UV2`)."""
    GODOT_PROPS_DIR.mkdir(parents=True, exist_ok=True)
    P, N, UV, UV2, T, AO_B = mesh.finalize()
    TAN = compute_lengyel_tangents(P, N, UV, T)
    orm_512 = bake_prop_3d_ao_into_orm(P, N, UV, AO_B, orm_1024)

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
        (80, 74, 79, 0.72),
    ]

    glb_bytes = b""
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

        ai_p = _put_arr(P, 5126, "VEC3", 34962, minmax=True)
        ai_n = _put_arr(N, 5126, "VEC3", 34962)
        ai_t = _put_arr(TAN, 5126, "VEC4", 34962)
        uv_u16 = np.rint(np.clip(UV, 0.0, 1.0) * 65535.0).astype(np.uint16)
        ai_u = _put_arr(uv_u16, 5123, "VEC2", 34962, norm=True)
        ai_u2 = _put_arr(UV2.astype(np.float32), 5126, "VEC2", 34962)
        if len(P) < 65535:
            ai_i = _put_arr(T.reshape(-1).astype(np.uint16), 5123, "SCALAR", 34963)
        else:
            ai_i = _put_arr(T.reshape(-1).astype(np.uint32), 5125, "SCALAR", 34963)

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
            "asset": {"version": "2.0", "generator": "Krator Kuruneva Suudme Hybrid 2D-to-3D Compiler"},
            "scene": 0,
            "scenes": [{"nodes": [0]}],
            "nodes": [{"name": prop_id, "mesh": 0}],
            "meshes": [{
                "name": prop_id,
                "primitives": [{
                    "attributes": {
                        "POSITION": ai_p,
                        "NORMAL": ai_n,
                        "TANGENT": ai_t,
                        "TEXCOORD_0": ai_u,
                        "TEXCOORD_1": ai_u2,
                    },
                    "indices": ai_i,
                    "material": 0,
                }],
            }],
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

    span = np.ptp(P, axis=0).round(3).tolist()
    print(f"  [OK] {prop_id:30s} | {rec['hand']} | {rec['kind']:8s} | {len(T):4d} tris | span={span} | {len(glb_bytes)/1024.0:5.1f} KB")
    return rec


# ===========================================================================================================
# 3. LEFT COLUMN — SWORDS, SCABBARDS, SPEAR, BEARDED AXE, BOW & ARROW (8 PROPS)
# ===========================================================================================================

def _add_gold_lotus_pommel(
    mesh: SculptMesh,
    y_tip: float,
    y_collar: float,
    rx_max: float,
    rz_max: float,
    z_off: float = 0.0,
) -> None:
    """Sculpt a 3D multi-tiered burnished-gold lotus-bud pommel (`y_tip < y_collar`) matching the Kuruneva hilts."""
    dy = y_collar - y_tip
    stations = [
        (y_tip, 0.0020, 0.0020),
        (y_tip + 0.12 * dy, rx_max * 0.36, rz_max * 0.36),  # Terminal lotus finial button
        (y_tip + 0.22 * dy, rx_max * 0.26, rz_max * 0.26),  # Neck groove
        (y_tip + 0.45 * dy, rx_max * 0.88, rz_max * 0.92),  # Swelling 8-petal lotus bud belly
        (y_tip + 0.64 * dy, rx_max * 1.00, rz_max * 1.00),  # Wide lotus crown
        (y_tip + 0.78 * dy, rx_max * 0.72, rz_max * 0.74),  # Upper lotus waist
        (y_tip + 0.90 * dy, rx_max * 0.80, rz_max * 0.82),  # Beaded collar torus
        (y_collar, rx_max * 0.64, rz_max * 0.66),
    ]
    mesh.add_lathe_y(stations, UV_GOLD, n_seg=24, offset=(0.0, 0.0, z_off), crease_deg=42.0, flute_lobes=8, flute_amp=0.075, ao_bias=0.94)
    # 8-petal 3D lotus calyx embracing the lotus bud!
    mesh.add_lotus_calyx_y(
        y_base=y_tip + 0.82 * dy,
        y_tip=y_tip + 0.38 * dy,
        r_base_x=rx_max * 0.68,
        r_base_z=rz_max * 0.70,
        r_flare_x=rx_max * 1.04,
        r_flare_z=rz_max * 1.06,
        n_petals=8,
        uv_rect=UV_GOLD,
        invert=True,
        z_offset=z_off,
        ao_bias=0.90,
    )


def _add_gold_ferrule_ring(mesh: SculptMesh, y_c: float, rx: float, rz: float, r_tube: float = 0.0026, z_c: float = 0.0) -> None:
    """Add a crisp 3D burnished-gold collar torus ring around `(0, y_c, z_c)`."""
    pts = [[math.cos(a) * rx, y_c, z_c + math.sin(a) * rz] for a in np.linspace(0.0, 2.0 * math.pi, 21)]
    mesh.add_tube_path(pts, r_tube, UV_GOLD, n_sides=8, cap_ends=False, ao_bias=0.90)


def _add_scabbard_gold_suspension_ring(
    mesh: SculptMesh,
    y_st: float,
    z_scab_center: float,
    rx_b: float,
    rz_b: float,
) -> None:
    """Sculpt a gilded wrap-around scabbard collar band + dorsal lug + true 3D hollow golden suspension ring on `-Z`!"""
    band_st = [
        (y_st - 0.013, rx_b - 0.0004, rz_b - 0.0004),
        (y_st - 0.011, rx_b + 0.0022, rz_b + 0.0022),
        (y_st + 0.011, rx_b + 0.0022, rz_b + 0.0022),
        (y_st + 0.013, rx_b - 0.0004, rz_b - 0.0004),
    ]
    mesh.add_lathe_y(band_st, UV_GOLD, n_seg=22, offset=(0.0, 0.0, z_scab_center), crease_deg=34.0, ao_bias=0.92)
    _add_gold_ferrule_ring(mesh, y_st - 0.011, rx_b + 0.0026, rz_b + 0.0026, r_tube=0.0018, z_c=z_scab_center)
    _add_gold_ferrule_ring(mesh, y_st + 0.011, rx_b + 0.0026, rz_b + 0.0026, r_tube=0.0018, z_c=z_scab_center)

    # Sculpted golden dorsal staple/lug on `-Z` upper spine
    z_spine = z_scab_center - rz_b
    lug_pts = [
        (0.0, y_st - 0.006, z_spine + 0.002),
        (0.0, y_st - 0.004, z_spine - 0.009),
        (0.0, y_st + 0.004, z_spine - 0.009),
        (0.0, y_st + 0.006, z_spine + 0.002),
    ]
    mesh.add_tube_path(lug_pts, 0.0042, UV_GOLD, n_sides=8, cap_ends=True, ao_bias=0.88)

    # True 3D hollow circular golden suspension ring (`r_major = 0.0145 m, r_minor = 0.0034 m`) standing in the YZ plane on `-Z`!
    r_maj = 0.0145
    z_ring_ctr = z_spine - 0.019
    ring_pts = [
        (0.0012 * math.sin(2.0 * a), y_st + r_maj * math.cos(a), z_ring_ctr + r_maj * math.sin(a))
        for a in np.linspace(0.0, 2.0 * math.pi, 23)
    ]
    mesh.add_tube_path(ring_pts, 0.0034, UV_GOLD, n_sides=8, cap_ends=False, ao_bias=0.90)


def build_kur_suud_dha_sword(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """1. `kur_suud_dha_sword.glb`: Curved single-edged dha sabre (`+Y` tip, `+Z` convex edge!), 3D gold lotus guard/ricasso/pommel."""
    mesh = SculptMesh()

    # 1. 3D Burnished-Gold Lotus-Bud Pommel (`y in [-0.168, -0.106]`)
    _add_gold_lotus_pommel(mesh, y_tip=-0.168, y_collar=-0.106, rx_max=0.022, rz_max=0.028)

    # 2. Emerald Cord-Wrapped Grip (`y in [-0.106, +0.036]`, `u in [0.075, 0.212]`)
    grip_st = [
        (-0.106, 0.0142, 0.0188),
        (-0.088, 0.0154, 0.0205),
        (-0.035, 0.0162, 0.0218),
        (+0.020, 0.0156, 0.0210),
        (+0.036, 0.0165, 0.0224),
    ]
    mesh.add_lathe_y(grip_st, UV_EMERALD, n_seg=22, crease_deg=46.0, ao_bias=0.95)
    _add_gold_ferrule_ring(mesh, -0.104, 0.0155, 0.0204, r_tube=0.0022)
    _add_gold_ferrule_ring(mesh, +0.033, 0.0172, 0.0232, r_tube=0.0024)

    # 3. Sculpted 3D Golden Lotus-Petal Crossguard (`y in [+0.034, +0.070]`) + Foliate Golden Ricasso Blade-Collar (`y in [+0.068, +0.146]`)
    # Flared sculpted lotus quillon block (`rz = +-0.046 m` in front view, `rx = 0.0185 m` in side view!)
    guard_st = [
        (+0.034, 0.0170, 0.0240),
        (+0.044, 0.0195, 0.0455),
        (+0.054, 0.0190, 0.0465),
        (+0.064, 0.0168, 0.0350),
        (+0.072, 0.0145, 0.0265),
    ]
    mesh.add_lathe_y(guard_st, hero_sub_uv(0.212, 0.275, 0.05, 0.95), n_seg=24, ortho_uv_y_span=(0.034, 0.072), flute_lobes=6, flute_amp=0.05, ao_bias=0.92)
    # 3D sculpted lotus petals blooming forward around the guard collar
    mesh.add_lotus_calyx_y(
        y_base=0.048,
        y_tip=0.092,
        r_base_x=0.0155,
        r_base_z=0.0280,
        r_flare_x=0.0175,
        r_flare_z=0.0340,
        n_petals=8,
        uv_rect=UV_GOLD,
        ao_bias=0.90,
    )

    # Sculpted 3D Foliate Golden Ricasso Collar (`habaki`-lotus cusp embracing the blade root `y in [0.068, 0.148]`, `u in [0.272, 0.352]`)
    ricasso_stations = [
        # (y, z_spine, z_edge, half_thick_x)
        (0.068, -0.0225, +0.0245, 0.0108),
        (0.095, -0.0195, +0.0225, 0.0092),
        (0.124, -0.0168, +0.0205, 0.0074),
        (0.148, -0.0125, +0.0145, 0.0052),
    ]
    R_rc = len(ricasso_stations)
    pts_rc = np.zeros((R_rc, 7, 3), dtype=np.float32)
    uvs_rc = np.zeros((R_rc, 7, 2), dtype=np.float32)
    ru0, rv0, ru1, rv1 = hero_sub_uv(0.268, 0.352, 0.24, 0.84)
    for i, (yv, zs, ze, hx) in enumerate(ricasso_stations):
        tu = (yv - 0.068) / (0.148 - 0.068)
        zm = 0.5 * (zs + ze)
        ring = [
            (0.0, yv, ze),
            (+hx, yv, zm + 0.25 * (ze - zs)),
            (+hx, yv, zm - 0.25 * (ze - zs)),
            (0.0, yv, zs),
            (-hx, yv, zm - 0.25 * (ze - zs)),
            (-hx, yv, zm + 0.25 * (ze - zs)),
            (0.0, yv, ze),
        ]
        v_map = [0.95, 0.65, 0.35, 0.05, 0.35, 0.65, 0.95]
        for j in range(7):
            pts_rc[i, j] = ring[j]
            uvs_rc[i, j] = (ru0 + tu * (ru1 - ru0), rv0 + v_map[j] * (rv1 - rv0))
    mesh.add_grid(pts_rc, uvs_rc, crease_deg=28.0, ao_bias=0.93, closed_cols=True)

    # 4. Sweeping Curved Single-Edged Steel *Dha* Sabre Blade (`y in [+0.070, +0.710]`)
    # STRICT CONTRACT: `+Y` tip, CONVEX cutting edge strictly toward `+Z`, CONCAVE spine toward `-Z`!
    n_bl = 20
    pts_bl = np.zeros((n_bl, 9, 3), dtype=np.float32)
    uvs_bl = np.zeros((n_bl, 9, 2), dtype=np.float32)
    su0, sv0, su1, sv1 = UV_STEEL
    for i in range(n_bl):
        t = i / float(n_bl - 1)
        yv = 0.070 + t * (0.710 - 0.070)
        # Smooth inward sabre sweep: belly bulges convexly into +Z (`+0.032` at mid-blade), tip sweeps to `z = -0.068`
        # Second derivative d^2 z / dt^2 < 0 everywhere -> +Z edge is 100% CONVEX, -Z spine is 100% CONCAVE!
        z_center = 0.036 * math.sin(math.pi * t) - 0.070 * (t ** 2.15)
        chord_w = (0.037 + 0.005 * math.sin(math.pi * (t ** 0.85))) * (1.0 - (max(0.0, (t - 0.76) / 0.24) ** 1.55))
        chord_w = max(0.0010, chord_w)
        zs = z_center - 0.48 * chord_w
        ze = z_center + 0.52 * chord_w
        hx_spine = max(0.0004, 0.0046 * (1.0 - 0.82 * (t ** 1.4)))
        hx_bevel = hx_spine * 0.72
        z_bevel = zs + 0.66 * (ze - zs)
        z_fuller = zs + 0.26 * (ze - zs)
        hx_fuller = max(0.0003, hx_spine * 0.62 if t < 0.78 else hx_spine * 0.85)

        ring = [
            (0.0, yv, ze),                  # 0: Razor +Z convex cutting edge!
            (+hx_bevel, yv, z_bevel),       # 1: +X primary grind ridge
            (+hx_fuller, yv, z_fuller),     # 2: +X shallow fuller groove
            (+hx_spine, yv, zs + 0.002),    # 3: +X thick back-spine shoulder
            (0.0, yv, zs),                  # 4: -Z concave spine crest
            (-hx_spine, yv, zs + 0.002),    # 5: -X thick back-spine shoulder
            (-hx_fuller, yv, z_fuller),     # 6: -X shallow fuller groove
            (-hx_bevel, yv, z_bevel),       # 7: -X primary grind ridge
            (0.0, yv, ze),                  # 8: Wrap to +Z cutting edge
        ]
        for j in range(9):
            pts_bl[i, j] = ring[j]
            uvs_bl[i, j] = (su0 + t * (su1 - su0), sv0 + (j / 8.0) * (sv1 - sv0))
    mesh.add_grid(pts_bl, uvs_bl, crease_deg=22.0, ao_bias=0.98, closed_cols=True)

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "dha_sword",
        force_steel_u_ranges=[(0.355, 1.00)],
        force_gold_u_ranges=[(0.00, 0.075), (0.212, 0.352)],
        emerald_lib="cloth.silk",
        emerald_hex="#145036",
        emerald_rough=0.68,
        emerald_relief="emerald_cord",
    )
    return pack_native_prop_glb(
        "kur_suud_dha_sword",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Suudme Lotus-Hilt Dha Sabre",
            "hand": "R",
            "kind": "sword",
            "sheath": "kur_suud_dha_scabbard",
            "blade": [0.072, 0.710],
        },
    )


def build_kur_suud_dha_scabbard(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """2. `kur_suud_dha_scabbard.glb`: Mouth `[0,+0.045,0]`, chape `-Y` curving `+Z`, emerald/gold lotus scabbard + 2 3D gold rings on `-Z`."""
    mesh = SculptMesh()

    # Scabbard spans y in [+0.045 (mouth) .. -0.645 (upturned golden wave-lotus chape)]
    # Curve `z_c(t)`: convex lower edge along `+Z`, concave upper ring-spine along `-Z`!
    n_st = 26
    n_seg = 24
    pts_s = np.zeros((n_st, n_seg + 1, 3), dtype=np.float32)
    uvs_s = np.zeros((n_st, n_seg + 1, 2), dtype=np.float32)
    hu0, hv0, hu1, hv1 = hero_sub_uv(0.005, 0.995, 0.24, 0.98)

    def _scab_curve(t: float) -> Tuple[float, float, float, float]:
        yv = 0.045 - t * 0.690
        zc = 0.048 * math.sin(math.pi * t) - 0.026 * (t ** 2.0)
        if t < 0.008:
            rx, rz = 0.006, 0.019  # Inner mouth lip
        elif t < 0.92:
            taper = 1.0 - 0.22 * (t ** 1.4)
            rx = 0.0135 * taper
            rz = 0.0255 * taper
        else:
            # Upturned wave-crested golden chape tip (`t in [0.92..1.00]`)
            f = (t - 0.92) / 0.08
            rx = max(0.0022, 0.0105 * (1.0 - 0.78 * f))
            rz = max(0.0028, 0.0198 * (1.0 - 0.85 * (f ** 1.2)))
        return yv, zc, rx, rz

    for i in range(n_st):
        t = 0.0 if i == 0 else (0.009 + 0.991 * ((i - 1) / float(n_st - 2)))
        yv, zc, rx, rz = _scab_curve(t)
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            px = math.cos(ang) * rx
            pz_loc = math.sin(ang) * rz
            pts_s[i, j] = (px, yv, zc + pz_loc)
            # Exact orthographic Z-projection (`pz_loc / rz`): `-rz` (-Z ring spine) -> v=0.0 (top), `+rz` (+Z belly) -> v=1.0 (bottom)!
            tv = 0.5 + 0.485 * (pz_loc / max(rz, 1e-6))
            uvs_s[i, j] = (hu0 + t * (hu1 - hu0), hv0 + tv * (hv1 - hv0))
    mesh.add_grid(pts_s, uvs_s, crease_deg=44.0, ao_bias=0.96, closed_cols=True)

    # Raised 3D Golden Throat Locket Rim (`t=0.012`), Locket Step (`t=0.112`), and Chape Step (`t=0.875`)
    for t_rim in (0.012, 0.112, 0.875):
        yv, zc, rx, rz = _scab_curve(t_rim)
        _add_gold_ferrule_ring(mesh, yv, rx + 0.0018, rz + 0.0018, r_tube=0.0020, z_c=zc)

    # Two Real 3D Golden Suspension Rings + Gilded Collar Bands on `-Z` Upper Spine (`t=0.195` & `t=0.700`)!
    for t_ring in (0.195, 0.700):
        yv, zc, rx, rz = _scab_curve(t_ring)
        _add_scabbard_gold_suspension_ring(mesh, yv, zc, rx, rz)

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "dha_scabbard",
        force_gold_u_ranges=[(0.00, 0.115), (0.875, 1.00)],
    )
    return pack_native_prop_glb(
        "kur_suud_dha_scabbard",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Suudme Gilded Lotus Dha Scabbard",
            "hand": "L",
            "kind": "sheath",
            "for_weapon": "kur_suud_dha_sword",
        },
    )


def build_kur_suud_longsword(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """3. `kur_suud_longsword.glb`: Straight fullered double-edged steel longsword (`+Y` tip), 3D S-scrolled gold lotus guard & pommel."""
    mesh = SculptMesh()

    # 1. Sculpted 3D Golden Lotus-Bud Pommel (`y in [-0.185, -0.118]`)
    _add_gold_lotus_pommel(mesh, y_tip=-0.185, y_collar=-0.118, rx_max=0.023, rz_max=0.029)

    # 2. Emerald-and-Gold Diamond-Trellis Grip (`y in [-0.118, +0.038]`, mapped orthographically to `longsword` grip `u in [0.078, 0.212]`)
    grip_st = [
        (-0.118, 0.0145, 0.0195),
        (-0.098, 0.0158, 0.0215),
        (-0.040, 0.0166, 0.0226),
        (+0.022, 0.0158, 0.0215),
        (+0.038, 0.0168, 0.0228),
    ]
    mesh.add_lathe_y(grip_st, hero_sub_uv(0.078, 0.212, 0.44, 0.70), n_seg=24, ortho_uv_y_span=(-0.118, 0.038), ao_bias=0.95)
    _add_gold_ferrule_ring(mesh, -0.115, 0.0158, 0.0210, r_tube=0.0022)
    _add_gold_ferrule_ring(mesh, +0.036, 0.0174, 0.0236, r_tube=0.0024)

    # 3. Sculpted 3D S-Scrolled Golden Lotus Crossguard (`y in [+0.038, +0.102]`)!
    # Central sculpted golden lotus ecusson block + blade-root cusp
    ecusson_st = [
        (+0.038, 0.0175, 0.0260),
        (+0.052, 0.0195, 0.0320),
        (+0.068, 0.0165, 0.0275),
        (+0.088, 0.0115, 0.0195),
        (+0.104, 0.0072, 0.0105),
    ]
    mesh.add_lathe_y(ecusson_st, UV_GOLD, n_seg=20, crease_deg=38.0, flute_lobes=4, flute_amp=0.06, ao_bias=0.92)

    # Two graceful S-scrolled golden quillon arms sweeping out to `z = +-0.086 m` with curled lotus-volute tips!
    for sgn_z in (-1.0, 1.0):
        q_pts = []
        q_rad = []
        for k in range(15):
            f = k / 14.0
            zz = sgn_z * (0.018 + f * 0.068)
            # Authentic S-scrolled quillon curve matching `longsword` crossguard!
            yy = 0.055 + 0.014 * math.sin(math.pi * f * 1.15) - 0.022 * (f ** 2.4)
            rr = 0.0115 * (1.0 - 0.42 * f) + 0.0045 * math.exp(-((f - 0.92) / 0.10) ** 2)
            q_pts.append([0.0, yy, zz])
            q_rad.append(rr)
        mesh.add_tube_path(q_pts, q_rad, UV_GOLD, n_sides=10, cap_ends=True, ao_bias=0.90)
        # Curled golden volute bead at each quillon tip
        mesh.add_dome_rivet((0.0, q_pts[-1][1] - 0.003, sgn_z * 0.087), (0.0, 0.0, sgn_z), 0.0085, 0.0065, UV_GOLD, n_seg=10)

    # 4. Straight Double-Edged Fullered Steel Longsword Blade (`y in [+0.068, +0.765]`, `+-Z` keen cutting edges!)
    blade_stations = [
        # (y, half_width_z, bevel_thick_x, fuller_depth_x)
        (0.068, 0.0245, 0.0060, 0.0026),
        (0.120, 0.0235, 0.0058, 0.0027),
        (0.280, 0.0218, 0.0054, 0.0026),
        (0.460, 0.0196, 0.0049, 0.0023),
        (0.585, 0.0172, 0.0044, 0.0012),  # Fuller terminates cleanly into 4-bevel diamond point
        (0.675, 0.0125, 0.0035, 0.0000),
        (0.738, 0.0058, 0.0019, 0.0000),
        (0.765, 0.0005, 0.0004, 0.0000),
    ]
    R_bl = len(blade_stations)
    C_bl = 11
    pts_bl = np.zeros((R_bl, C_bl, 3), dtype=np.float32)
    uvs_bl = np.zeros((R_bl, C_bl, 2), dtype=np.float32)
    bu0, bv0, bu1, bv1 = UV_STEEL
    for i, (yv, hz, tx, fd) in enumerate(blade_stations):
        tu = (yv - 0.068) / (0.765 - 0.068)
        fx = max(0.0009, tx - fd)
        fz = hz * 0.27
        sz = hz * 0.50
        ring = [
            (0.0, yv, +hz),
            (+tx, yv, +sz),
            (+fx, yv, +fz),
            (+fx, yv, -fz),
            (+tx, yv, -sz),
            (0.0, yv, -hz),
            (-tx, yv, -sz),
            (-fx, yv, -fz),
            (-fx, yv, +fz),
            (-tx, yv, +sz),
            (0.0, yv, +hz),
        ]
        for j in range(C_bl):
            pts_bl[i, j] = ring[j]
            uvs_bl[i, j] = (bu0 + tu * (bu1 - bu0), bv0 + (j / float(C_bl - 1)) * (bv1 - bv0))
    mesh.add_grid(pts_bl, uvs_bl, crease_deg=22.0, ao_bias=0.98, closed_cols=True)

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "longsword",
        force_steel_u_ranges=[(0.285, 1.00)],
        force_gold_u_ranges=[(0.00, 0.078), (0.212, 0.285)],
    )
    return pack_native_prop_glb(
        "kur_suud_longsword",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Suudme Lotus-Guard Fullered Longsword",
            "hand": "R",
            "kind": "sword",
            "sheath": "kur_suud_longsword_scabbard",
            "blade": [0.088, 0.765],
        },
    )


def build_kur_suud_longsword_scabbard(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """4. `kur_suud_longsword_scabbard.glb`: Straight emerald scabbard (`[0,+0.045,0]`..`-0.695`), pagoda/sun/waves + 2 3D gold rings on `-Z`."""
    mesh = SculptMesh()

    # Straight flattened-oval scabbard (`y in [+0.045 .. -0.695]`)
    body_stations = [
        # (y, half_thick_x, half_width_z)
        (+0.045, 0.0050, 0.0230),  # Mouth inner lip
        (+0.043, 0.0145, 0.0295),  # Golden throat locket top
        (-0.012, 0.0142, 0.0292),  # Throat step
        (-0.016, 0.0132, 0.0282),  # Emerald body start (8-petal star band)
        (-0.320, 0.0128, 0.0272),  # Central pagoda & rising sun over river waves
        (-0.590, 0.0120, 0.0256),  # Lower 8-petal floral star panel
        (-0.635, 0.0128, 0.0265),  # Raised golden lotus chape collar
        (-0.678, 0.0102, 0.0210),
        (-0.692, 0.0062, 0.0115),
        (-0.696, 0.0022, 0.0030),  # Rounded golden chape tip
    ]
    R_s = len(body_stations)
    n_seg = 24
    pts_s = np.zeros((R_s, n_seg + 1, 3), dtype=np.float32)
    uvs_s = np.zeros((R_s, n_seg + 1, 2), dtype=np.float32)
    hu0, hv0, hu1, hv1 = hero_sub_uv(0.004, 0.996, 0.35, 0.98)
    for i, (yv, rx, rz) in enumerate(body_stations):
        tu = np.clip((0.045 - yv) / (0.045 - (-0.696)), 0.0, 1.0)
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            px = math.cos(ang) * rx
            pz = math.sin(ang) * rz
            pts_s[i, j] = (px, yv, pz)
            # Orthographic Z-projection keeps pagoda spire, sun rays & 8-petal stars 100% unstretched on +-X faces!
            tv = 0.5 + 0.485 * (pz / max(rz, 1e-6))
            uvs_s[i, j] = (hu0 + tu * (hu1 - hu0), hv0 + tv * (hv1 - hv0))
    mesh.add_grid(pts_s, uvs_s, crease_deg=44.0, ao_bias=0.96, closed_cols=True)

    # Raised 3D Golden Throat & Chape Mouldings
    for y_rim, rx_r, rz_r in [(+0.042, 0.0155, 0.0308), (-0.013, 0.0150, 0.0300), (-0.635, 0.0138, 0.0276)]:
        _add_gold_ferrule_ring(mesh, y_rim, rx_r, rz_r, r_tube=0.0020)

    # Two Real 3D Golden Suspension Rings on `-Z` (`u = 0.200 -> y = -0.103`, `u = 0.815 -> y = -0.558`)!
    _add_scabbard_gold_suspension_ring(mesh, -0.103, 0.0, 0.0132, 0.0280)
    _add_scabbard_gold_suspension_ring(mesh, -0.558, 0.0, 0.0122, 0.0258)

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "long_scabbard",
        force_gold_u_ranges=[(0.00, 0.065), (0.935, 1.00)],
    )
    return pack_native_prop_glb(
        "kur_suud_longsword_scabbard",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Suudme Pagoda & Sun Longsword Scabbard",
            "hand": "L",
            "kind": "sheath",
            "for_weapon": "kur_suud_longsword",
        },
    )


def build_kur_suud_spear(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """5. `kur_suud_spear.glb`: ~2.00 m emerald-lacquered spear, 3 ivory/gold star bands, 3D gold lotus-calyx socket, 4-bevel steel leaf head."""
    mesh = SculptMesh()
    # Note: in `spear` concept panel, Tip (+Y) is at LEFT (`u=0.0`) and Butt (-Y) is at RIGHT (`u=1.0`)!

    # 1. Sculpted 3D Golden Butt-Cap Ferrule (`y in [-0.740, -0.682]`, `u in [0.968, 1.000]`)
    butt_st = [
        (-0.740, 0.0025, 0.0025),
        (-0.732, 0.0155, 0.0155),
        (-0.718, 0.0185, 0.0185),
        (-0.702, 0.0160, 0.0160),
        (-0.682, 0.0175, 0.0175),
        (-0.678, 0.0150, 0.0150),
    ]
    mesh.add_lathe_y(butt_st, UV_GOLD, n_seg=18, crease_deg=46.0, flute_lobes=8, flute_amp=0.05, ao_bias=0.94)

    # 2. Glossy Emerald-Green Lacquered Hardwood Shaft (`y in [-0.680, +0.720]`)
    shaft_st = [
        (-0.680, 0.0148, 0.0148),
        (-0.300, 0.0155, 0.0155),
        (+0.200, 0.0160, 0.0160),
        (+0.680, 0.0164, 0.0164),
        (+0.725, 0.0172, 0.0172),
    ]
    mesh.add_lathe_y(shaft_st, UV_EMERALD, n_seg=18, crease_deg=55.0)

    # 3. 3 Raised Ivory-and-Gold 8-Petal Star & Diamond-Trellis Shaft Sleeves + Flanking 3D Golden Ferrule Rings!
    # Since `u=0` is tip and `u=1` is butt, `ortho_uv_y_span = (yb1, yb0)` maps `yb1 -> u_lo` and `yb0 -> u_hi`!
    star_bands = [
        (-0.585, -0.375, 0.805, 0.918, 0.0168),  # Butt star & diamond band
        (-0.145, +0.135, 0.512, 0.650, 0.0176),  # Central grip star & diamond band
        (+0.445, +0.665, 0.335, 0.445, 0.0178),  # Fore-shaft star & diamond band
    ]
    for yb0, yb1, u_lo, u_hi, r_b in star_bands:
        st = [
            (yb0, r_b - 0.0014, r_b - 0.0014),
            (yb0 + 0.008, r_b, r_b),
            (0.5 * (yb0 + yb1), r_b + 0.0004, r_b + 0.0004),
            (yb1 - 0.008, r_b, r_b),
            (yb1, r_b - 0.0014, r_b - 0.0014),
        ]
        mesh.add_lathe_y(st, hero_sub_uv(u_lo, u_hi, 0.20, 0.80), n_seg=20, ortho_uv_y_span=(yb1, yb0), ao_bias=0.95)
        _add_gold_ferrule_ring(mesh, yb0 + 0.004, r_b + 0.0008, r_b + 0.0008, r_tube=0.0020)
        _add_gold_ferrule_ring(mesh, yb1 - 0.004, r_b + 0.0008, r_b + 0.0008, r_tube=0.0020)

    # 4. Sculpted 3D Burnished-Gold Lotus-Calyx Socket Collar (`y in [+0.720, +0.932]`, `u in [0.185, 0.318]`)!
    socket_st = [
        (+0.720, 0.0168, 0.0168),
        (+0.735, 0.0195, 0.0195),
        (+0.790, 0.0182, 0.0182),
        (+0.845, 0.0212, 0.0212),
        (+0.888, 0.0175, 0.0175),
        (+0.928, 0.0142, 0.0158),
    ]
    mesh.add_lathe_y(socket_st, hero_sub_uv(0.188, 0.318, 0.18, 0.82), n_seg=20, ortho_uv_y_span=(0.928, 0.720), flute_lobes=8, flute_amp=0.045, ao_bias=0.93)
    _add_gold_ferrule_ring(mesh, 0.728, 0.0202, 0.0202, r_tube=0.0024)
    _add_gold_ferrule_ring(mesh, 0.846, 0.0218, 0.0218, r_tube=0.0025)
    mesh.add_lotus_calyx_y(
        y_base=0.880,
        y_tip=0.955,
        r_base_x=0.0155,
        r_base_z=0.0170,
        r_flare_x=0.0185,
        r_flare_z=0.0260,
        n_petals=8,
        uv_rect=UV_GOLD,
        ao_bias=0.90,
    )

    # 5. Crisp 4-Bevel Diamond-Section Steel Leaf Spearhead (`y in [+0.922, +1.260]`, `+-Z` cutting edges, `+-X` midrib!)
    leaf_stations = [
        (0.922, 0.014, 0.0110),
        (0.962, 0.038, 0.0122),
        (1.005, 0.046, 0.0118),
        (1.068, 0.039, 0.0102),
        (1.138, 0.027, 0.0078),
        (1.205, 0.013, 0.0046),
        (1.260, 0.0008, 0.0008),
    ]
    R_b = len(leaf_stations)
    pts_b = np.zeros((R_b, 5, 3), dtype=np.float32)
    uvs_b = np.zeros((R_b, 5, 2), dtype=np.float32)
    su0, sv0, su1, sv1 = UV_STEEL
    for i, (yv, hz, hx) in enumerate(leaf_stations):
        tu = (yv - 0.922) / (1.260 - 0.922)
        ring = [(0.0, yv, +hz), (+hx, yv, 0.0), (0.0, yv, -hz), (-hx, yv, 0.0), (0.0, yv, +hz)]
        for j in range(5):
            pts_b[i, j] = ring[j]
            uvs_b[i, j] = (su0 + tu * (su1 - su0), sv0 + (j / 4.0) * (sv1 - sv0))
    mesh.add_grid(pts_b, uvs_b, crease_deg=20.0, ao_bias=0.98, closed_cols=True)

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "spear",
        force_steel_u_ranges=[(0.00, 0.186)],
        force_gold_u_ranges=[(0.186, 0.318), (0.965, 1.00)],
    )
    return pack_native_prop_glb(
        "kur_suud_spear",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Suudme Lotus-Calyx Leaf Spear",
            "hand": "R",
            "kind": "spear",
            "subkind": "polearm",
            "support": [0.0, 0.24, 0.0, 0.0, 0.65, 0.0],
            "blade": [0.92, 1.26],
        },
    )


def build_kur_suud_axe(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """6. `kur_suud_axe.glb`: Flared bearded steel battle-axe (`+Y` top, `+Z` convex cutting bit!), S-curved emerald/gold haft, lotus pommel."""
    mesh = SculptMesh()

    def _haft_z(yv: float) -> float:
        # Graceful S-curved haft matching `axe` panel!
        t = np.clip((yv - (-0.175)) / (0.405 - (-0.175)), 0.0, 1.0)
        return float(0.0075 * math.sin(2.0 * math.pi * (t - 0.12)))

    # 1. 3D Sculpted Golden Lotus-Bud Pommel (`y in [-0.242, -0.172]`)
    _add_gold_lotus_pommel(mesh, y_tip=-0.242, y_collar=-0.172, rx_max=0.025, rz_max=0.032, z_off=_haft_z(-0.172))

    # 2. Gracefully S-Curved Emerald-Green Lacquered Haft Inlaid w/ Golden Scrollwork & Central 8-Petal Star (`y in [-0.172, +0.402]`)
    # In `axe` panel (`125..470, 434..525`), socket is at `u=0.235` (`y=+0.402`) and pommel collar is at `u=0.918` (`y=-0.172`), `v in [0.20, 0.45]`!
    n_h = 28
    n_seg = 22
    pts_h = np.zeros((n_h, n_seg + 1, 3), dtype=np.float32)
    uvs_h = np.zeros((n_h, n_seg + 1, 2), dtype=np.float32)
    hu0, hv0, hu1, hv1 = hero_sub_uv(0.235, 0.918, 0.20, 0.45)
    ys_h = np.linspace(-0.172, +0.402, n_h)
    for i, yv in enumerate(ys_h):
        t_y = (yv - (-0.172)) / (0.402 - (-0.172))
        u_f = 1.0 - t_y  # y=+0.402 -> u=0.235 (left socket), y=-0.172 -> u=0.918 (right pommel)!
        zc = _haft_z(float(yv))
        rx = 0.0155 + 0.0025 * (t_y ** 1.6)
        rz = 0.0212 + 0.0035 * (t_y ** 1.6)
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            px = math.cos(ang) * rx
            pz = math.sin(ang) * rz
            pts_h[i, j] = (px, yv, zc + pz)
            # Note: in `axe` panel, top of haft (`v=0.20`) is poll `-Z` (`pz=-rz`), bottom (`v=0.45`) is beard `+Z` (`pz=+rz`)!
            v_f = 0.5 + 0.47 * (pz / max(rz, 1e-6))
            uvs_h[i, j] = (hu0 + u_f * (hu1 - hu0), hv0 + v_f * (hv1 - hv0))
    mesh.add_grid(pts_h, uvs_h, crease_deg=48.0, ao_bias=0.96, closed_cols=True)

    # Raised 3D Golden Ferrule Collars framing the central 8-petal star (`y = +0.055, +0.165`) and gilded neck (`y = +0.335, +0.398`)!
    for yf in (-0.168, +0.055, +0.165, +0.335, +0.398):
        zf = _haft_z(yf)
        tf = (yf - (-0.172)) / (0.402 - (-0.172))
        _add_gold_ferrule_ring(mesh, yf, 0.0168 + 0.0025 * tf, 0.0226 + 0.0035 * tf, r_tube=0.0023, z_c=zf)

    # 3. Heavy Forged-Steel Socket Eye (`y in [+0.400, +0.532]`) + Golden Poll Cap (`y in [+0.530, +0.548]`)
    sock_st = [
        (0.400, 0.0195, 0.0275),
        (0.415, 0.0225, 0.0320),
        (0.468, 0.0230, 0.0330),
        (0.520, 0.0225, 0.0320),
        (0.532, 0.0195, 0.0275),
    ]
    mesh.add_lathe_y(sock_st, UV_STEEL, n_seg=20, offset=(0.0, 0.0, -0.003), crease_deg=36.0, ao_bias=0.94)
    cap_st = [
        (0.530, 0.0198, 0.0278),
        (0.538, 0.0175, 0.0245),
        (0.546, 0.0110, 0.0155),
        (0.550, 0.0020, 0.0025),
    ]
    mesh.add_lathe_y(cap_st, UV_GOLD, n_seg=18, offset=(0.0, 0.0, -0.003), crease_deg=42.0, ao_bias=0.94)

    # 4. Flared Bearded Forged-Steel Battle-Axe Blade — CONVEX CUTTING BIT STRICTLY TOWARD `+Z`!
    # Sweeps `s in [0..1]` from lower bearded heel (`s=0, y=0.334`) up to flared upper horn (`s=1, y=0.530`)!
    n_rows = 18
    pts_ax = np.zeros((n_rows, 7, 3), dtype=np.float32)
    uvs_ax = np.zeros((n_rows, 7, 2), dtype=np.float32)
    su0, sv0, su1, sv1 = UV_STEEL
    for i in range(n_rows):
        s = i / float(n_rows - 1)  # 0 = lower beard tip, 1 = upper horn
        # Root curve along socket (`z_root`, `y_root`):
        y_root = 0.412 + s * (0.520 - 0.412)
        z_root = 0.016
        # Convex outer cutting bit (`z_bit`, `y_bit`) with deep downward beard (`y=0.334` at `s=0`) and forward belly (`z=+0.172`)!
        y_bit = 0.334 + (s ** 0.88) * (0.532 - 0.334)
        z_bit = 0.104 + 0.068 * math.sin(math.pi * (0.18 + 0.72 * s))
        # Intermediate bevel shoulder at 74% chord (crisp ground bevel visible in `axe`!)
        y_bev = y_root + 0.74 * (y_bit - y_root)
        z_bev = z_root + 0.74 * (z_bit - z_root)
        y_mid = y_root + 0.36 * (y_bit - y_root)
        z_mid = z_root + 0.36 * (z_bit - z_root)

        # Taper cheek thickness cleanly toward top/bottom margins so beard & top horn have crisp forged spine edges
        edge_taper = 0.35 + 0.65 * math.sin(math.pi * np.clip(s, 0.04, 0.96))
        hx_r = 0.0145 * edge_taper
        hx_m = 0.0102 * edge_taper
        hx_b = 0.0052 * edge_taper

        ring = [
            (0.0, y_bit, z_bit),       # 0: Razor +Z convex cutting bit!
            (+hx_b, y_bev, z_bev),     # 1: +X ground bevel shoulder
            (+hx_m, y_mid, z_mid),     # 2: +X forged cheek
            (+hx_r, y_root, z_root),   # 3: +X socket root
            (-hx_r, y_root, z_root),   # 4: -X socket root
            (-hx_m, y_mid, z_mid),     # 5: -X forged cheek
            (-hx_b, y_bev, z_bev),     # 6: -X ground bevel shoulder
        ]
        # Close loop cleanly with 8th col back to cutting bit
        for j in range(7):
            pts_ax[i, j] = ring[j]
            uvs_ax[i, j] = (su0 + s * (su1 - su0), sv0 + (j / 6.0) * (sv1 - sv0))

    # Append closed 8-col loop + top/bottom cheek cap strips!
    pts_ax8 = np.concatenate([pts_ax, pts_ax[:, 0:1, :]], axis=1)
    uvs_ax8 = np.concatenate([uvs_ax, uvs_ax[:, 0:1, :]], axis=1)
    mesh.add_grid(pts_ax8, uvs_ax8, crease_deg=22.0, ao_bias=0.97, closed_cols=True)

    # Close bottom concave beard arch (`i=0`) and top cheek (`i=n_rows-1`) cleanly!
    for r_idx, flip_cap in ((0, True), (n_rows - 1, False)):
        r_ring = pts_ax[r_idx]
        cap_g = np.zeros((2, 4, 3), dtype=np.float32)
        cap_uv = np.zeros((2, 4, 2), dtype=np.float32)
        cap_g[0] = [r_ring[0], r_ring[1], r_ring[2], r_ring[3]]
        cap_g[1] = [r_ring[0], r_ring[6], r_ring[5], r_ring[4]]
        for iu in range(4):
            cap_uv[0, iu] = (su0 + (iu / 3.0) * (su1 - su0), sv0 + 0.2)
            cap_uv[1, iu] = (su0 + (iu / 3.0) * (su1 - su0), sv0 + 0.8)
        mesh.add_grid(cap_g, cap_uv, flip=flip_cap, crease_deg=24.0, ao_bias=0.94)

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "axe",
        force_steel_u_ranges=[(0.00, 0.232)],
        force_gold_u_ranges=[(0.232, 0.285), (0.915, 1.00)],
    )
    return pack_native_prop_glb(
        "kur_suud_axe",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Suudme Gilded-Haft Bearded Battle-Axe",
            "hand": "R",
            "kind": "axe",
            "blade": [0.33, 0.54],
        },
    )


def build_kur_suud_bow(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """7. `kur_suud_bow.glb`: Double-reflexed gull-wing emerald/gold composite bow (`[0,0,0]` at riser, limbs `+-Y`, nocks `-Z`, ZERO static string!)."""
    mesh = SculptMesh()

    # Exact double-reflexed gull-wing curve `(y, z_center, rx, rz)` symmetric across +-Y:
    # Limbs swell forward (+Z) in graceful gull-wing arcs, then recurve sharply toward `-Z` into golden siyah nocks!
    half_curve = [
        (0.000, +0.002, 0.0170, 0.0210),  # Emerald cord-wrapped central riser grip
        (0.092, +0.004, 0.0168, 0.0208),
        (0.138, +0.012, 0.0162, 0.0198),  # Gilded riser collar
        (0.235, +0.032, 0.0148, 0.0182),
        (0.335, +0.038, 0.0136, 0.0165),  # Forward gull-wing arch peak (+Z)
        (0.435, +0.018, 0.0124, 0.0148),
        (0.535, -0.022, 0.0112, 0.0132),  # 8-petal floral star limb band
        (0.625, -0.064, 0.0102, 0.0118),
        (0.678, -0.088, 0.0095, 0.0110),  # Golden siyah string nock (`[0, +-0.678, -0.088]`)!
        (0.706, -0.080, 0.0082, 0.0096),  # Upturned golden siyah ear scroll
        (0.720, -0.070, 0.0026, 0.0028),
    ]
    full_curve = [(0.0, zc, rx, rz) if yv == 0 else (-yv, zc, rx, rz) for (yv, zc, rx, rz) in reversed(half_curve[1:])] + list(half_curve)

    # 1. Smooth D-section emerald-lacquered composite bow limbs mapped to hero artwork (`bow` panel `u in [0.02, 0.98]`)!
    # Interpolate dense stations so golden scrollwork, 8-petal stars & golden siyahs align smoothly along +-Y!
    ys_dense = np.linspace(-0.720, +0.720, 49)
    hc_y = [p[0] for p in half_curve]
    hc_z = [p[1] for p in half_curve]
    hc_rx = [p[2] for p in half_curve]
    hc_rz = [p[3] for p in half_curve]

    centers = np.zeros((len(ys_dense), 3), dtype=np.float64)
    rxs = np.zeros(len(ys_dense), dtype=np.float64)
    rzs = np.zeros(len(ys_dense), dtype=np.float64)
    for i, yv in enumerate(ys_dense):
        ay = abs(float(yv))
        centers[i] = (0.0, yv, float(np.interp(ay, hc_y, hc_z)))
        rxs[i] = float(np.interp(ay, hc_y, hc_rx))
        rzs[i] = float(np.interp(ay, hc_y, hc_rz))

    tang = np.zeros_like(centers)
    tang[0] = centers[1] - centers[0]
    tang[-1] = centers[-1] - centers[-2]
    tang[1:-1] = centers[2:] - centers[:-2]
    tang /= np.maximum(np.linalg.norm(tang, axis=1, keepdims=True), 1e-9)

    n_seg = 18
    pts_b = np.zeros((len(ys_dense), n_seg + 1, 3), dtype=np.float32)
    uvs_b = np.zeros((len(ys_dense), n_seg + 1, 2), dtype=np.float32)
    eu0, ev0, eu1, ev1 = UV_EMERALD
    gu0, gv0, gu1, gv1 = UV_GOLD
    hu0, hv0, hu1, hv1 = hero_sub_uv(0.04, 0.96, 0.26, 0.94)

    for i, yv in enumerate(ys_dense):
        ay = abs(float(yv))
        n_x = np.array([1.0, 0.0, 0.0])
        b_z = np.cross(tang[i], n_x)
        b_z /= max(float(np.linalg.norm(b_z)), 1e-9)
        u_hero = np.clip(0.5 + 0.48 * (yv / 0.720), 0.01, 0.99)
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            pts_b[i, j] = centers[i] + math.cos(ang) * rxs[i] * n_x + math.sin(ang) * rzs[i] * b_z
            if ay >= 0.615:
                # Burnished golden siyah tips!
                uvs_b[i, j] = (gu0 + (j / float(n_seg)) * (gu1 - gu0), gv0 + ((ay - 0.615) / 0.105) * (gv1 - gv0))
            else:
                v_f = 0.5 + 0.44 * math.sin(ang)
                uvs_b[i, j] = (hu0 + u_hero * (hu1 - hu0), hv0 + v_f * (hv1 - hv0))
    mesh.add_grid(pts_b, uvs_b, crease_deg=48.0, ao_bias=0.96, closed_cols=True)

    # 2. Raised Emerald Cord-Wrapped Central Riser Grip (`|y| <= 0.095`)!
    grip_ys = np.linspace(-0.095, +0.095, 17)
    pts_g = np.zeros((len(grip_ys), 21, 3), dtype=np.float32)
    uvs_g = np.zeros((len(grip_ys), 21, 2), dtype=np.float32)
    for i, yv in enumerate(grip_ys):
        ay = abs(float(yv))
        zc = float(np.interp(ay, hc_y, hc_z))
        rx = float(np.interp(ay, hc_y, hc_rx))
        rz = float(np.interp(ay, hc_y, hc_rz))
        lip = 0.0002 if i in (0, len(grip_ys) - 1) else 0.0018
        tu = (yv + 0.095) / 0.190
        for j in range(21):
            ang = (j % 20) * (2.0 * math.pi / 20.0)
            pts_g[i, j] = (math.cos(ang) * (rx + lip), yv, zc + math.sin(ang) * (rz + lip))
            uvs_g[i, j] = (eu0 + tu * (eu1 - eu0), ev0 + (j / 20.0) * (ev1 - ev0))
    mesh.add_grid(pts_g, uvs_g, crease_deg=48.0, ao_bias=0.94, closed_cols=True)

    # 3. Sculpted 3D Golden Riser Collars (`|y| in [0.096, 0.136]`), Star-Band Ferrules (`|y|=0.39, 0.55`) & Siyah Nock Collars (`|y|=0.615, 0.678`)!
    for sgn in (-1.0, 1.0):
        for y_abs, r_tb in [(0.098, 0.0026), (0.134, 0.0024), (0.390, 0.0020), (0.555, 0.0020), (0.618, 0.0024), (0.678, 0.0022)]:
            yv = sgn * y_abs
            zc = float(np.interp(y_abs, hc_y, hc_z))
            rx = float(np.interp(y_abs, hc_y, hc_rx))
            rz = float(np.interp(y_abs, hc_y, hc_rz))
            _add_gold_ferrule_ring(mesh, yv, rx + 0.0014, rz + 0.0014, r_tube=r_tb, z_c=zc)

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "bow",
        force_gold_u_ranges=[(0.00, 0.12), (0.36, 0.43), (0.57, 0.64), (0.88, 1.00)],
        emerald_lib="cloth.silk",
        emerald_hex="#145238",
        emerald_rough=0.68,
        emerald_relief="emerald_cord",
    )
    return pack_native_prop_glb(
        "kur_suud_bow",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Suudme Gull-Wing Emerald & Gold Composite Bow",
            "hand": "L",
            "kind": "bow",
            "arrow_arm": 1.65,
            "string": [0.0, 0.678, -0.088, 0.0, -0.678, -0.088],
            "arrow": "kur_suud_arrow",
        },
    )


def build_kur_suud_arrow(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """8. `kur_suud_arrow.glb`: Exact `mole_arrow.glb` / `arrow.glb` `+Z` contract (`z=0.0` nock -> `z=+0.78` silver leaf broadhead!), 3 emerald vanes."""
    mesh = SculptMesh()

    # Build along +Y first (`0.0` nock -> `+0.780` broadhead tip), then rotate Rx(+90) so +Y -> +Z (`z in [0.0, +0.78]`)!
    # 1. Warm Golden-Hardwood Shaft (`z in [0.012, 0.706]`, `r = 0.0042 m`) + Sculpted Golden Nock (`z in [0.0, 0.014]`)
    nock_st = [
        (0.000, 0.0022, 0.0048),
        (0.007, 0.0050, 0.0050),
        (0.015, 0.0043, 0.0043),
    ]
    mesh.add_lathe_y(nock_st, UV_GOLD, n_seg=14, crease_deg=48.0)

    shaft_st = [
        (0.014, 0.0042, 0.0042),
        (0.682, 0.0042, 0.0042),
        (0.706, 0.0048, 0.0048),
        (0.712, 0.0020, 0.0020),
    ]
    mesh.add_lathe_y(shaft_st, UV_WOOD, n_seg=14, crease_deg=52.0)

    # 2. Burnished-Gold Whipping Rings behind nock (`0.014..0.025`), ahead of vanes (`0.138..0.156`), and behind broadhead (`0.680..0.704`)!
    for ya, yb, nt in [(0.015, 0.024, 3), (0.139, 0.155, 4), (0.682, 0.704, 5)]:
        for yc in np.linspace(ya, yb, nt):
            _add_gold_ferrule_ring(mesh, float(yc), 0.0045, 0.0045, r_tube=0.0010)

    # 3. 3 Sculpted Double-Sided Dyed Emerald-Green Feather Vanes (`z in [0.024, 0.138]`, spaced 120 deg)
    vane_prof = [
        (0.024, 0.0040, 0.0003),
        (0.034, 0.0142, 0.0005),
        (0.056, 0.0172, 0.0006),
        (0.088, 0.0154, 0.0006),
        (0.118, 0.0104, 0.0005),
        (0.138, 0.0040, 0.0003),
    ]
    vu0, vv0, vu1, vv1 = UV_EMERALD
    for k_v in range(3):
        ang_v = math.radians(90.0 + k_v * 120.0)
        er = np.array([math.cos(ang_v), 0.0, math.sin(ang_v)], dtype=np.float64)
        et = np.array([-math.sin(ang_v), 0.0, math.cos(ang_v)], dtype=np.float64)
        R_v = len(vane_prof)
        pts_v = np.zeros((R_v, 5, 3), dtype=np.float32)
        uvs_v = np.zeros((R_v, 5, 2), dtype=np.float32)
        for i, (yv, rh, ht) in enumerate(vane_prof):
            tv = (yv - 0.024) / (0.138 - 0.024)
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

    # 4. Silver-Steel 4-Bevel Leaf Broadhead (`z in [0.704, 0.780]`, graceful leaf shoulders + central midrib)
    bh_stations = [
        (0.704, 0.0052, 0.0044),
        (0.718, 0.0128, 0.0044),
        (0.734, 0.0142, 0.0040),  # Graceful leaf-shaped broadhead swell
        (0.756, 0.0086, 0.0026),
        (0.780, 0.0004, 0.0004),  # Keen point at exactly +0.780 m!
    ]
    pts_bh = np.zeros((len(bh_stations), 5, 3), dtype=np.float32)
    uvs_bh = np.zeros((len(bh_stations), 5, 2), dtype=np.float32)
    su0, sv0, su1, sv1 = UV_STEEL
    for i, (yv, hw, ht) in enumerate(bh_stations):
        tv = (yv - 0.704) / (0.780 - 0.704)
        ring = [(+hw, yv, 0.0), (0.0, yv, +ht), (-hw, yv, 0.0), (0.0, yv, -ht), (+hw, yv, 0.0)]
        for j in range(5):
            pts_bh[i, j] = ring[j]
            uvs_bh[i, j] = (su0 + (j / 4.0) * (su1 - su0), sv0 + tv * (sv1 - sv0))
    mesh.add_grid(pts_bh, uvs_bh, crease_deg=20.0, ao_bias=0.98, closed_cols=True)

    # Rotate +Y -> +Z (`rot_x(+90.0)` maps `(0, +1, 0)` -> `(0, 0, +1)`) matching `mole_arrow.glb` / `arrow.glb`!
    mesh.transform_all(rot_x(90.0))

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "arrow",
        force_steel_u_ranges=[(0.00, 0.145)],
        is_wood_shaft_u_range=(0.15, 0.82),
        emerald_lib="plumage.feathers.raptor",
        emerald_hex="#1b6643",
        emerald_rough=0.56,
        emerald_relief="emerald_vane",
        wood_hex="#bd8c46",
        wood_rough=0.38,
    )
    return pack_native_prop_glb(
        "kur_suud_arrow",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Suudme Emerald-Fletched Leaf Arrow",
            "hand": "R",
            "kind": "arrow",
            "length": 0.78,
            "for_weapon": "kur_suud_bow",
        },
    )


# ===========================================================================================================
# 4. RIGHT COLUMN — 5 KURUNEVA `SUUDME` SHIELDS (`-X` FRONT, `-Y` TOP UPRIGHT, `+X` BATTENS & HANDLE)
# ===========================================================================================================

def _add_shield_rear_battens_and_handle(
    mesh: SculptMesh,
    width_x: float,
    height_y: float,
    camber_fn: Callable[[float, float], float],
    thick: float,
    batten_x_frac: float = 0.26,
    batten_h_frac: float = 0.76,
    handle_half_y: float = 0.074,
) -> float:
    """Build two vertical wooden reinforcement battens + sculpted central wooden grip handle w/ gilded/iron brackets
    on the `-u_z` rear face (which maps to `+X` after `R_SHIELD_CANON`), returning `z_grip` in pre-rotated space."""
    bx_off = width_x * batten_x_frac
    bh_half = 0.5 * height_y * batten_h_frac
    bw_half = 0.017
    bt_half = 0.0055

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
            uv_rect=UV_WOOD,
            camber_fn=_b_camber,
            subdiv_uv=(2, 9),
            crease_deg=32.0,
            ao_bias=0.90,
        )
        for vy_f in (-0.70, 0.0, +0.70):
            ry = vy_f * bh_half
            rz = camber_fn(cx, ry) - (0.5 * thick + 2.0 * bt_half - 0.001)
            mesh.add_dome_rivet((cx, ry, rz), (0.0, 0.0, -1.0), 0.0048, 0.0032, UV_GOLD, n_seg=8)

    # Central vertical wooden handle bar + top/bottom dark-bronze/iron bracket blocks (`5.8 cm` forearm clearance!)
    z_back_ctr = camber_fn(0.0, 0.0) - 0.5 * thick
    handle_clear = 0.058
    z_grip = z_back_ctr - handle_clear

    hy = handle_half_y
    z_anchor_top = camber_fn(0.0, +hy * 1.18) - 0.5 * thick
    z_anchor_bot = camber_fn(0.0, -hy * 1.18) - 0.5 * thick
    h_path = [
        (0.0, -hy * 1.15, z_anchor_bot + 0.004),
        (0.0, -hy * 0.96, z_anchor_bot - 0.018),
        (0.0, -hy * 0.65, z_grip - 0.002),
        (0.0, 0.0, z_grip - 0.004),
        (0.0, +hy * 0.65, z_grip - 0.002),
        (0.0, +hy * 0.96, z_anchor_top - 0.018),
        (0.0, +hy * 1.15, z_anchor_top + 0.004),
    ]
    h_rad = [0.0145, 0.0130, 0.0124, 0.0135, 0.0124, 0.0130, 0.0145]
    mesh.add_tube_path(h_path, h_rad, UV_WOOD, n_sides=12, cap_ends=True, ao_bias=0.92)

    for sgn_y in (-1.0, 1.0):
        py_m = sgn_y * hy * 1.14
        pz_m = camber_fn(0.0, py_m) - 0.5 * thick - 0.0035
        mesh.add_oriented_box(
            center=(0.0, py_m, pz_m),
            ax_u=(1.0, 0.0, 0.0),
            ax_v=(0.0, 1.0, 0.0),
            ax_w=(0.0, 0.0, -1.0),
            half_uvw=(0.025, 0.015, 0.0040),
            uv_rect=UV_WOOD,
            subdiv_uv=(2, 2),
            crease_deg=28.0,
            ao_bias=0.88,
        )
        for sx_r in (-0.015, +0.015):
            mesh.add_dome_rivet((sx_r, py_m, pz_m - 0.0040), (0.0, 0.0, -1.0), 0.0048, 0.0032, UV_GOLD, n_seg=8)

    return z_grip


def _add_elliptical_shield_board(
    mesh: SculptMesh,
    rx: float,
    ry: float,
    camber_fn: Callable[[float, float], float],
    thick: float,
    n_rings: int = 12,
    n_seg: int = 48,
) -> None:
    """Build double-sided convex shield board in `(u_x=Right, u_y=Up, u_z=Front)` space with distortion-free ortho UVs."""
    hu0, hv0, hu1, hv1 = UV_HERO
    wu0, wv0, wu1, wv1 = UV_WOOD
    for dz, is_front in ((+0.5 * thick, True), (-0.5 * thick, False)):
        pts = np.zeros((n_rings, n_seg + 1, 3), dtype=np.float32)
        uvs = np.zeros((n_rings, n_seg + 1, 2), dtype=np.float32)
        for i in range(n_rings):
            rf = 0.003 + 0.997 * (i / float(n_rings - 1))
            for j in range(n_seg + 1):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                px = rx * rf * math.cos(ang)
                py = ry * rf * math.sin(ang)
                pz = camber_fn(px, py) + dz
                pts[i, j] = (px, py, pz)
                u_n = 0.5 + 0.492 * (px / rx)
                v_n = 0.5 - 0.492 * (py / ry)
                if is_front:
                    uvs[i, j] = (hu0 + u_n * (hu1 - hu0), hv0 + v_n * (hv1 - hv0))
                else:
                    uvs[i, j] = (wu0 + u_n * (wu1 - wu0), wv0 + v_n * (wv1 - wv0))
        mesh.add_grid(pts, uvs, flip=is_front, crease_deg=55.0, ao_bias=0.98 if is_front else 0.93, closed_cols=True)


def _add_riveted_gold_perimeter_rim(
    mesh: SculptMesh,
    perim_fn: Callable[[float], Tuple[float, float, float]],
    r_rim: float,
    n_pts: int = 56,
    n_rivets: int = 20,
) -> None:
    """Sweep a 3D burnished-gold perimeter rim moulding + `n_rivets` real 3D golden dome rivets on the front face!"""
    rim_pts = [perim_fn((k % n_pts) / float(n_pts)) for k in range(n_pts + 1)]
    mesh.add_tube_path(rim_pts, r_rim, UV_GOLD, n_sides=10, cap_ends=False, ao_bias=0.92)

    for kr in range(n_rivets):
        t0 = (kr + 0.5) / float(n_rivets)
        px, py, pz = perim_fn(t0)
        rad_len = max(math.hypot(px, py), 1e-6)
        in_x = px - (px / rad_len) * (r_rim * 0.25)
        in_y = py - (py / rad_len) * (r_rim * 0.25)
        mesh.add_dome_rivet((in_x, in_y, pz + r_rim * 0.92), (0.06 * (px / rad_len), 0.06 * (py / rad_len), 1.0), 0.0052, 0.0038, UV_GOLD, n_seg=8)


def _add_steel_umbo_boss(
    mesh: SculptMesh,
    umbo_z0: float,
    r_flange: float,
    r_dome: float,
    h_apex: float,
    n_lotus_petals: int = 0,
    r_lotus_outer: float = 0.0,
) -> None:
    """Sculpt a real 3D domed polished-steel central umbo boss (`UV_STEEL`), framed by a gilded collar + optional 3D golden lotus petals!"""
    # Optional raised 3D sculpted 12-petal golden lotus rosette around the central boss!
    if n_lotus_petals > 0 and r_lotus_outer > r_flange:
        gu0, gv0, gu1, gv1 = UV_GOLD
        for kp in range(n_lotus_petals):
            a_mid = kp * (2.0 * math.pi / n_lotus_petals)
            da = (math.pi / n_lotus_petals) * 0.94
            pts_p = np.zeros((5, 5, 3), dtype=np.float32)
            uvs_p = np.zeros((5, 5, 2), dtype=np.float32)
            for i in range(5):
                tv = i / 4.0
                rr = r_flange * 0.92 + tv * (r_lotus_outer - r_flange * 0.92)
                w_f = math.sin(math.pi * (0.18 + 0.78 * tv)) * (1.0 - 0.65 * (tv ** 2.2))
                for j in range(5):
                    un = (j / 4.0) * 2.0 - 1.0
                    ang = a_mid + un * da * max(0.08, w_f)
                    # Raised 3D lotus petal crest!
                    dz_p = 0.0052 * (1.0 - 0.75 * un * un) * math.sin(math.pi * min(1.0, tv * 1.05)) - 0.008 * (tv ** 1.6)
                    pts_p[i, j] = (rr * math.cos(ang), rr * math.sin(ang), umbo_z0 + dz_p)
                    uvs_p[i, j] = (gu0 + (0.5 + 0.44 * un) * (gu1 - gu0), gv0 + tv * (gv1 - gv0))
            mesh.add_grid(pts_p, uvs_p, flip=True, crease_deg=34.0, ao_bias=0.93)

    # Golden beaded bezel ring around the steel dome base
    bezel_pts = [(r_flange * math.cos(a), r_flange * math.sin(a), umbo_z0 + 0.0035) for a in np.linspace(0.0, 2.0 * math.pi, 29)]
    mesh.add_tube_path(bezel_pts, 0.0055, UV_GOLD, n_sides=8, cap_ends=False, ao_bias=0.90)

    # Hemispherical polished-steel central boss (`metal=0.93, rough=0.22`) protruding boldly in SIDE view!
    umbo_rings = [
        (-0.002, r_flange * 0.98),
        (0.005, r_dome),
        (0.36 * h_apex, r_dome * 0.90),
        (0.68 * h_apex, r_dome * 0.68),
        (0.90 * h_apex, r_dome * 0.36),
        (1.00 * h_apex, 0.0020),
    ]
    n_u = 28
    pts_u = np.zeros((len(umbo_rings), n_u + 1, 3), dtype=np.float32)
    uvs_u = np.zeros((len(umbo_rings), n_u + 1, 2), dtype=np.float32)
    su0, sv0, su1, sv1 = UV_STEEL
    for i, (dz, rr) in enumerate(umbo_rings):
        rf = rr / max(r_flange, 1e-6)
        for j in range(n_u + 1):
            ang = (j % n_u) * (2.0 * math.pi / n_u)
            pts_u[i, j] = (rr * math.cos(ang), rr * math.sin(ang), umbo_z0 + dz)
            uvs_u[i, j] = (su0 + (0.5 + 0.45 * rf * math.cos(ang)) * (su1 - su0), sv0 + (0.5 - 0.45 * rf * math.sin(ang)) * (sv1 - sv0))
    mesh.add_grid(pts_u, uvs_u, flip=False, crease_deg=48.0, ao_bias=0.95, closed_cols=True)


def build_kur_suud_round_shield(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """9. `kur_suud_round_shield.glb`: ~0.72 m dia emerald/gold round shield, 3D steel umbo + 12-petal gold lotus, pagoda/waves, riveted rim."""
    mesh = SculptMesh()
    R = 0.358
    thick = 0.013
    dome = 0.046
    camber = lambda x, y: dome * max(0.0, 1.0 - (x * x + y * y) / (R * R))

    _add_elliptical_shield_board(mesh, R, R, camber, thick, n_rings=12, n_seg=48)
    _add_riveted_gold_perimeter_rim(
        mesh,
        lambda t: (R * math.cos(2.0 * math.pi * t), R * math.sin(2.0 * math.pi * t), 0.0),
        r_rim=0.0155,
        n_pts=60,
        n_rivets=24,
    )

    umbo_z0 = camber(0.0, 0.0) + 0.5 * thick
    _add_steel_umbo_boss(
        mesh,
        umbo_z0=umbo_z0,
        r_flange=0.068,
        r_dome=0.060,
        h_apex=0.044,
        n_lotus_petals=12,
        r_lotus_outer=0.128,
    )

    z_grip = _add_shield_rear_battens_and_handle(mesh, 2.0 * R, 2.0 * R, camber, thick, batten_x_frac=0.25, batten_h_frac=0.80)
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "round_shield",
        steel_center_disc_r=0.19,
        steel_rough=0.21,
        steel_metal=0.94,
    )
    return pack_native_prop_glb(
        "kur_suud_round_shield",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Suudme Lotus-Umbo Emerald Round Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_kur_suud_oval_shield(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """10. `kur_suud_oval_shield.glb`: ~0.68 m W x 0.76 m H upright dyed-emerald woven basketry oval shield, 3D coiled golden-rattan rim."""
    mesh = SculptMesh()
    rx, ry = 0.340, 0.378  # Broad rounded upright oval (`0.68 m W x 0.756 m H`)!
    thick = 0.014
    dome = 0.046
    camber = lambda x, y: dome * max(0.0, 1.0 - (x / rx) ** 2 - (y / ry) ** 2)

    _add_elliptical_shield_board(mesh, rx, ry, camber, thick, n_rings=12, n_seg=52)

    # Real 3D Coiled Golden-Rattan Stitched Perimeter Rim (`UV_EMERALD` configured as coiled golden rattan!)
    perim_fn = lambda t: (rx * math.cos(2.0 * math.pi * t), ry * math.sin(2.0 * math.pi * t), 0.0)
    rim_pts = [perim_fn((k % 64) / 64.0) for k in range(65)]
    r_rim = 0.0205
    mesh.add_tube_path(rim_pts, r_rim, UV_EMERALD, n_sides=10, cap_ends=False, ao_bias=0.92)
    for ks in range(24):
        t0 = (ks + 0.5) / 24.0
        p_c = np.asarray(perim_fn(t0), dtype=np.float64)
        p_prev = np.asarray(perim_fn((t0 - 0.01) % 1.0), dtype=np.float64)
        p_next = np.asarray(perim_fn((t0 + 0.01) % 1.0), dtype=np.float64)
        tang = p_next - p_prev
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        rad_out = np.array([p_c[0], p_c[1], 0.0], dtype=np.float64)
        rad_out /= max(float(np.linalg.norm(rad_out)), 1e-9)
        b_z = np.cross(tang, rad_out)
        b_z /= max(float(np.linalg.norm(b_z)), 1e-9)
        st_pts = [p_c + (math.cos(j * (2.0 * math.pi / 8.0)) * rad_out + math.sin(j * (2.0 * math.pi / 8.0)) * b_z) * (r_rim + 0.0024) for j in range(9)]
        mesh.add_tube_path(st_pts, 0.0038, UV_EMERALD, n_sides=6, cap_ends=False, ao_bias=0.86)

    z_grip = _add_shield_rear_battens_and_handle(mesh, 2.0 * rx, 2.0 * ry, camber, thick, batten_x_frac=0.25, batten_h_frac=0.78)
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "oval_shield",
        is_basketry=True,
        emerald_lib="straw.reed.plaited",
        emerald_hex="#c6984a",  # Golden coiled rattan rim strip!
        emerald_rough=0.56,
        emerald_relief="coiled_cane",
    )
    return pack_native_prop_glb(
        "kur_suud_oval_shield",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Suudme Dyed-Emerald Basketry Oval Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_kur_suud_buckler(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """11. `kur_suud_buckler.glb`: Compact circular fist-buckler (`~0.42 m` dia), 3D steel central boss, 4 floral stars, riveted brass/gold rim."""
    mesh = SculptMesh()
    R = 0.210
    thick = 0.012
    dome = 0.036
    camber = lambda x, y: dome * max(0.0, 1.0 - (x * x + y * y) / (R * R))

    _add_elliptical_shield_board(mesh, R, R, camber, thick, n_rings=10, n_seg=44)
    _add_riveted_gold_perimeter_rim(
        mesh,
        lambda t: (R * math.cos(2.0 * math.pi * t), R * math.sin(2.0 * math.pi * t), 0.0),
        r_rim=0.0135,
        n_pts=48,
        n_rivets=16,
    )

    umbo_z0 = camber(0.0, 0.0) + 0.5 * thick
    _add_steel_umbo_boss(
        mesh,
        umbo_z0=umbo_z0,
        r_flange=0.062,
        r_dome=0.054,
        h_apex=0.040,
        n_lotus_petals=0,
    )

    z_grip = _add_shield_rear_battens_and_handle(
        mesh, 2.0 * R, 2.0 * R, camber, thick, batten_x_frac=0.27, batten_h_frac=0.74, handle_half_y=0.064
    )
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "buckler",
        steel_center_disc_r=0.28,
        steel_rough=0.21,
        steel_metal=0.94,
    )
    return pack_native_prop_glb(
        "kur_suud_buckler",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Suudme Steel-Boss Floral Fist Buckler",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_kur_suud_rectangular_shield(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """12. `kur_suud_rectangular_shield.glb`: WIDE HORIZONTAL rectangular shield (`~0.78 m W x 0.54 m H` — 100% upright sun/pagoda/waves/lotus!)."""
    mesh = SculptMesh()
    hx, hy = 0.390, 0.270  # Wide horizontal `0.78 m W x 0.54 m H` — NEVER rotated sideways!
    r_corner = 0.028
    thick = 0.014
    camber = lambda x, y: 0.024 * max(0.0, 1.0 - 0.72 * (x / hx) ** 2 - 0.35 * (y / hy) ** 2)

    # 1. Double-sided gently cambered wide rectangular plank board (`nx=26, ny=18`) with subtly rounded corners
    nx, ny = 26, 18
    us = np.linspace(-1.0, 1.0, nx)
    vs = np.linspace(-1.0, 1.0, ny)
    hu0, hv0, hu1, hv1 = UV_HERO
    wu0, wv0, wu1, wv1 = UV_WOOD

    def _rounded_rect_xy(un: float, vn: float) -> Tuple[float, float]:
        px = un * hx
        py = vn * hy
        # Subtle corner rounding matching `rect_shield`!
        dx = max(0.0, abs(px) - (hx - r_corner))
        dy = max(0.0, abs(py) - (hy - r_corner))
        d_c = math.hypot(dx, dy)
        if d_c > r_corner and d_c > 1e-6:
            px = math.copysign((hx - r_corner) + dx * (r_corner / d_c), px)
            py = math.copysign((hy - r_corner) + dy * (r_corner / d_c), py)
        return px, py

    for dz, is_front in ((+0.5 * thick, True), (-0.5 * thick, False)):
        pts = np.zeros((ny, nx, 3), dtype=np.float32)
        uvs = np.zeros((ny, nx, 2), dtype=np.float32)
        for iy, vn in enumerate(vs):
            for ix, un in enumerate(us):
                px, py = _rounded_rect_xy(float(un), float(vn))
                pts[iy, ix] = (px, py, camber(px, py) + dz)
                u_img = 0.5 + 0.490 * (px / hx)
                v_img = 0.5 - 0.490 * (py / hy)
                uvs[iy, ix] = (hu0 + u_img * (hu1 - hu0), hv0 + v_img * (hv1 - hv0)) if is_front else (wu0 + u_img * (wu1 - wu0), wv0 + v_img * (wv1 - wv0))
        mesh.add_grid(pts, uvs, flip=not is_front, crease_deg=48.0, ao_bias=0.98 if is_front else 0.93)

    # 2. Continuous Rounded-Rectangle Burnished-Gold Perimeter Frame + `28` Real 3D Golden Dome Rivets!
    perim_loop: List[Tuple[float, float, float]] = []
    for un in np.linspace(-1.0, 1.0, 22, endpoint=False):
        px, py = _rounded_rect_xy(float(un), 1.0)
        perim_loop.append((px, py, camber(px, py)))
    for vn in np.linspace(1.0, -1.0, 16, endpoint=False):
        px, py = _rounded_rect_xy(1.0, float(vn))
        perim_loop.append((px, py, camber(px, py)))
    for un in np.linspace(1.0, -1.0, 22, endpoint=False):
        px, py = _rounded_rect_xy(float(un), -1.0)
        perim_loop.append((px, py, camber(px, py)))
    for vn in np.linspace(-1.0, 1.0, 16, endpoint=False):
        px, py = _rounded_rect_xy(-1.0, float(vn))
        perim_loop.append((px, py, camber(px, py)))
    perim_arr = np.asarray(perim_loop, dtype=np.float64)
    N_p = len(perim_arr)

    def _rect_perim(t: float) -> Tuple[float, float, float]:
        ft = (t % 1.0) * N_p
        i0 = int(math.floor(ft)) % N_p
        i1 = (i0 + 1) % N_p
        w = ft - math.floor(ft)
        p = (1.0 - w) * perim_arr[i0] + w * perim_arr[i1]
        return (float(p[0]), float(p[1]), float(p[2]))

    _add_riveted_gold_perimeter_rim(mesh, _rect_perim, r_rim=0.0150, n_pts=76, n_rivets=28)

    z_grip = _add_shield_rear_battens_and_handle(mesh, 2.0 * hx, 2.0 * hy, camber, thick, batten_x_frac=0.28, batten_h_frac=0.78)
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_prop_atlas(extractor, "rect_shield")
    return pack_native_prop_glb(
        "kur_suud_rectangular_shield",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Suudme Rising-Sun & Pagoda Wide Rectangular Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_kur_suud_curved_shield(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """13. `kur_suud_curved_shield.glb`: Heater/kite-shaped curved shield (`~0.56 m W x 0.84 m H`), 16-ray golden sun, pagoda, waves & lotus."""
    mesh = SculptMesh()
    hx_max = 0.280  # 0.56 m width across upper shoulders
    hy_max = 0.420  # 0.84 m upright height from arched crown (`+hy_max`) to rounded lower heater point (`-hy_max`)!
    thick = 0.014

    def _heater_xy(un: float, vn: float) -> Tuple[float, float]:
        """Exact heater/kite silhouette matching `curved_shield` (`113x132` crop):
        arched convex top (`vn=+1`), full width near upper shoulders, tapering smoothly to a rounded point at `vn=-1`!"""
        # Top arch drops 0.048 m at outer shoulders (`|un|=1, vn=+1`); bottom converges cleanly to `(0, -hy_max)`!
        s_up = 0.5 * (vn + 1.0)  # 0 at bottom point, 1 at top crown
        # Smooth heater half-width profile matching measured `rel_w` in `curved_shield`:
        # `s_up=0.85 -> 1.00`, `s_up=0.50 -> 0.91`, `s_up=0.15 -> 0.72`, `s_up=0.0 -> 0.14` (rounded point!)
        hw = hx_max * (0.14 + 0.86 * (math.sin(0.5 * math.pi * min(1.0, s_up / 0.86)) ** 0.72)) * (1.0 - 0.03 * max(0.0, s_up - 0.86) / 0.14)
        px = un * hw

        y_top = hy_max - 0.048 * (un * un)
        y_bot = -hy_max + 0.038 * (un * un)
        py = y_bot + s_up * (y_top - y_bot)
        return px, py

    def _camber_xy(x: float, y: float) -> float:
        # Bold wrap-around cylindrical + vertical longitudinal camber matching `curved_shield` SIDE view!
        un = np.clip(x / hx_max, -1.0, 1.0)
        vn = np.clip(y / hy_max, -1.0, 1.0)
        return float(0.064 * max(0.0, 1.0 - 0.74 * (un * un) - 0.42 * (vn * vn)))

    # 1. Double-sided heater/kite curved board (`nx=24, ny=30`) with exact orthographic UV projection into `curved_shield`!
    nx, ny = 24, 30
    us = np.linspace(-1.0, 1.0, nx)
    vs = np.linspace(-1.0, 1.0, ny)
    hu0, hv0, hu1, hv1 = UV_HERO
    wu0, wv0, wu1, wv1 = UV_WOOD
    for dz, is_front in ((+0.5 * thick, True), (-0.5 * thick, False)):
        pts = np.zeros((ny, nx, 3), dtype=np.float32)
        uvs = np.zeros((ny, nx, 2), dtype=np.float32)
        for iy, vn in enumerate(vs):
            for ix, un in enumerate(us):
                px, py = _heater_xy(float(un), float(vn))
                pts[iy, ix] = (px, py, _camber_xy(px, py) + dz)
                u_img = np.clip(0.5 + 0.488 * (px / hx_max), 0.01, 0.99)
                v_img = np.clip(0.5 - 0.490 * (py / hy_max), 0.01, 0.99)
                uvs[iy, ix] = (hu0 + u_img * (hu1 - hu0), hv0 + v_img * (hv1 - hv0)) if is_front else (wu0 + u_img * (wu1 - wu0), wv0 + v_img * (wv1 - wv0))
        mesh.add_grid(pts, uvs, flip=not is_front, crease_deg=50.0, ao_bias=0.98 if is_front else 0.93)

    # 2. Continuous Burnished-Gold / Brass Heater Perimeter Rim + `26` Real 3D Golden Dome Rivets!
    perim_loop: List[Tuple[float, float, float]] = []
    for un in np.linspace(-1.0, 1.0, 18, endpoint=False):
        px, py = _heater_xy(float(un), 1.0)
        perim_loop.append((px, py, _camber_xy(px, py)))
    for vn in np.linspace(1.0, -1.0, 24, endpoint=False):
        px, py = _heater_xy(1.0, float(vn))
        perim_loop.append((px, py, _camber_xy(px, py)))
    for un in np.linspace(1.0, -1.0, 8, endpoint=False):
        px, py = _heater_xy(float(un), -1.0)
        perim_loop.append((px, py, _camber_xy(px, py)))
    for vn in np.linspace(-1.0, 1.0, 24, endpoint=False):
        px, py = _heater_xy(-1.0, float(vn))
        perim_loop.append((px, py, _camber_xy(px, py)))
    perim_arr = np.asarray(perim_loop, dtype=np.float64)
    N_p = len(perim_arr)

    def _heater_perim(t: float) -> Tuple[float, float, float]:
        ft = (t % 1.0) * N_p
        i0 = int(math.floor(ft)) % N_p
        i1 = (i0 + 1) % N_p
        w = ft - math.floor(ft)
        p = (1.0 - w) * perim_arr[i0] + w * perim_arr[i1]
        return (float(p[0]), float(p[1]), float(p[2]))

    _add_riveted_gold_perimeter_rim(mesh, _heater_perim, r_rim=0.0150, n_pts=74, n_rivets=26)

    z_grip = _add_shield_rear_battens_and_handle(
        mesh, 2.0 * hx_max * 0.72, 2.0 * hy_max * 0.74, _camber_xy, thick, batten_x_frac=0.25, batten_h_frac=0.72, handle_half_y=0.078
    )
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_prop_atlas(extractor, "curved_shield")
    return pack_native_prop_glb(
        "kur_suud_curved_shield",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Kuruneva Suudme Solar-Crest Cambered Heater Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


# ===========================================================================================================
# 5. BUILD ALL 13 KURUNEVA `SUUDME` PROPS & STRICT AUTOMATED GLB QA AUDIT
# ===========================================================================================================

def audit_all_kuruneva_suudme_glbs(props_list: Sequence[Dict[str, Any]]) -> None:
    """Assert 13 props, 0 untextured primitives, 100% Lengyel `TANGENT` + `TEXCOORD_1` (`UV2`), 1K Albedo/Normal + 512 ORM, and `<= 580 KB`."""
    assert len(props_list) == 13, f"Expected 13 Kuruneva Suudme props, got {len(props_list)}"
    for rec in props_list:
        pid = rec["id"]
        assert rec["people"] == "hayrant", f"{pid}: expected people='hayrant', got {rec['people']}"
        assert rec["culture_label"] == "Kuruneva (Suudme River-Courts)", f"{pid}: wrong culture_label"
        assert rec["subset"] == "Kuruneva — Suudme", f"{pid}: wrong subset"
        assert rec["godot_native"] is True, f"{pid}: godot_native must be True"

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

        for im_meta in j["images"]:
            bv = j["bufferViews"][im_meta["bufferView"]]
            raw = bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])
            im = Image.open(io.BytesIO(raw))
            nm = im_meta.get("name", "")
            if nm.endswith("_orm"):
                assert im.size == (512, 512), f"{pid}: expected 512x512 ORM, got {im.size}"
            else:
                assert im.size == (1024, 1024), f"{pid}: expected 1024x1024 {nm}, got {im.size}"


def build_all_kuruneva_suudme_arms(sheet_path: Path = DEFAULT_CONCEPT_SHEET) -> List[Dict[str, Any]]:
    extractor = ConceptSheetExtractor(sheet_path=sheet_path)
    builders = [
        build_kur_suud_dha_sword,
        build_kur_suud_dha_scabbard,
        build_kur_suud_longsword,
        build_kur_suud_longsword_scabbard,
        build_kur_suud_spear,
        build_kur_suud_axe,
        build_kur_suud_bow,
        build_kur_suud_arrow,
        build_kur_suud_round_shield,
        build_kur_suud_oval_shield,
        build_kur_suud_buckler,
        build_kur_suud_rectangular_shield,
        build_kur_suud_curved_shield,
    ]
    return [fn(extractor) for fn in builders]


def main() -> None:
    t0 = time.perf_counter()
    print("=== Compiling 13 Godot-Native 1K PBR Kuruneva `Suudme` Props (2D Orthographic Concept -> Sculpted 3D) ===")
    props_list = build_all_kuruneva_suudme_arms()
    audit_all_kuruneva_suudme_glbs(props_list)
    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=None,
        male_items=[],
        female_items=[],
        props_list=props_list,
        elapsed_sec=elapsed,
        manifest_stem="kuruneva_suudme_arms",
    )


if __name__ == "__main__":
    main()
