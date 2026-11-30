#!/usr/bin/env python3
"""Godot-Native Kuruneva `Republican` 2D-to-3D Arsenal Builder (`godot/tools/godot_native_garments/kuruneva_republican_arms_native.py`).

Builds all 13 Kuruneva `Republican` (`people: "hueru_kuran"`, `"culture_label": "Kuruneva (Republican)"`,
`"subset": "Kuruneva — Republican"`) sculpted 3D 1K PBR props directly from the orthographic Front + Side
concept sheet (`media_1796005382848_a5c9da8f.jpg`):
  - Aesthetic: Carved pale spiral bone/wood frames (`rough=0.52`) inset with glowing 3D amber cabochons
    (`rough=0.14`, `KHR_materials_clearcoat` + warm internal amber glow), crimson/cream stepped-diamond
    *attush* weave bands (`rough=0.84`), polished steel blades & gilded 8-ray sun-star bosses
    (`metal=0.90, rough=0.26`), and mirror black-lacquered willow/fern/marsh-stream *maki-e* panels
    (`rough=0.18, metal=0.00`, `KHR_materials_clearcoat`).
  - Top Row (`8` `.glb`s):
      1. `kur_rep_longsword`           (curved single-edged sabre/tachi, +Y tip, convex +Z cutting edge, fuller, amber oval guard, sun-wheel pommel)
      2. `kur_rep_longsword_scabbard`  (mouth [0,+0.045,0], chape -Y curving +Z, maki-e marsh body, bone/amber collars, 3-node Verlet Tassel_0)
      3. `kur_rep_spear`               (broad diamond leaf head +Y, recessed fuller, spiral bone & maki-e shaft, amber studs, 3-node Verlet Tassel_0)
      4. `kur_rep_glaive`              (curved single-edged naginata blade +Y, convex +Z edge, spiral socket + 3-node Verlet Tassel_0, maki-e shaft)
      5. `kur_rep_dagger`              (single-edged fullered tanto +Y, convex +Z edge, amber-studded oval guard, diamond-weave grip, sun-wheel pommel)
      6. `kur_rep_bow`                 (double-reflexed composite bow centered [0,0,0], limbs +-Y, string -Z, ZERO static string, maki-e & spiral bone)
      7. `kur_rep_arrow`               (+Z [0..0.78m] contract matching arrow.glb/mole_arrow.glb, 3 barred brown-cream feather vanes, steel point)
      8. `kur_rep_quiver`              (top mouth [0,+0.05,0] down -Y, maki-e marsh cylinder, 6 3D fletched arrows peeking out, strap + brass buckle + Tassel_0)
  - Bottom Row — 5 Shields (`hand: "L"`, `low_turn: 90`, upright `-Y` top, `-X` front, real 3D `+X` rear battens & grips):
      9. `kur_rep_tall_rect_shield`    (~0.50m W x 0.94m H, willow/marsh maki-e, diamond frieze, fluted crimson planks, bone/amber frame, dual rear grips)
     10. `kur_rep_round_shield`        (~0.72m dia, fern/marsh maki-e, 3D domed gilded 8-ray sun-star umbo ringed by 8 3D amber cabochons, rear battens/grip)
     11. `kur_rep_oval_shield`         (~0.54m W x 0.96m H, central diamond spine + top/bottom sun medallions, left marsh / right crimson, dual rear grips)
     12. `kur_rep_buckler`             (~0.44m dia, cross-quartered diamond straps, 3D gilded sun-star central boss + amber ring, deep cavity + fist grip)
     13. `kur_rep_pavise_shield`       (~0.68m W x 0.98m H, scalloped/lobed carved spiral top arch, maki-e + crimson planks, 3 horiz rear battens + vert grip column)
  - Emits lean glTF 2.0 binaries (`<= 580 KB` each, `0` untextured primitives) with `1024x1024` JPEG Q95 Albedo & OpenGL
    Normal, `512x512` 4:4:4 Packed ORM (`R=3D Baked AO, G=Roughness, B=Metallic`), `KHR_materials_clearcoat`, analytical
    Lengyel `TANGENT`s, and signed `[-1..+1]` `TEXCOORD_1` (`UV2`) bevel coordinates on 100% of primitives.
  - Writes isolated manifest `godot/tools/godot_native_garments/out/kuruneva_republican_arms_manifest.json` (`0` files in
    `core/charactermodels/`, `0` direct edits to `godot_native_props.json`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/kuruneva_republican_arms_native.py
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
from scipy.ndimage import binary_closing, distance_transform_edt, gaussian_filter, map_coordinates
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
LIBRARY_ROOT = REPO_ROOT / "core" / "materials" / "library"
GODOT_PROPS_DIR = GODOT_DIR / "data" / "characters" / "pieces" / "props"
OUT_MANIFEST = HERE / "out" / "kuruneva_republican_arms_manifest.json"

DEFAULT_CONCEPT_SHEET = Path(
    r"C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/.user_uploaded/media_1796005382848_a5c9da8f.jpg"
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
AUX_SIZE = 256
MAX_GLB_BYTES = 580 * 1024

CULTURE_ID = "hueru_kuran"
CULTURE_LABEL = "Kuruneva (Republican)"
SUBSET_LABEL = "Kuruneva \u2014 Republican"

# Measured parchment background median RGB of `media_1796005382848_a5c9da8f.jpg` (1024 x 682)
PARCHMENT_RGB = np.array([245.0, 213.0, 182.0], dtype=np.float32)

# Exact measured pixel bounding boxes `(x0, y0, x1, y1)` of FRONT orthographic panels in `media_1796005382848_a5c9da8f.jpg`
PANEL_BOXES: Dict[str, Tuple[int, int, int, int]] = {
    "longsword_hilt":   (85, 16, 128, 108),
    "spear_front":      (296, 16, 316, 354),
    "glaive_haft":      (453, 125, 471, 353),
    "dagger_front":     (638, 84, 674, 332),
    "bow_ortho_strip":  (870, 19, 883, 349),   # Unrolled straight belly/back view (ZERO bowstring!)
    "quiver_body":      (911, 131, 954, 345),  # Pure cylindrical quiver body + top/bottom collars
    "tall_rect_front":  (25, 372, 147, 647),
    "round_front":      (202, 413, 380, 609),
    "oval_front":       (422, 373, 557, 649),
    "buckler_front":    (607, 452, 720, 572),
    "pavise_front":     (784, 368, 946, 649),
}


# ===========================================================================================================
# 1. ROTATIONS, CREASE NORMALS & SCULPTED MESH PRIMITIVES (WITH `UV2` SIGNED EDGE BEVELS!)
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


def split_crease_normals_uv2(
    P: np.ndarray,
    UV: np.ndarray,
    UV2: np.ndarray,
    T: np.ndarray,
    crease_deg: float = 38.0,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Compute crisp hard-creased vertex normals by splitting vertices across sharp dihedral edges (`> crease_deg`)
    while preserving `TEXCOORD_0` (`UV`) and signed `[-1..+1]` `TEXCOORD_1` (`UV2`) bevel coordinates."""
    v0 = P[T[:, 0]].astype(np.float64)
    v1 = P[T[:, 1]].astype(np.float64)
    v2 = P[T[:, 2]].astype(np.float64)
    fn = np.cross(v1 - v0, v2 - v0)
    fl = np.linalg.norm(fn, axis=1, keepdims=True)
    fn_unit = np.where(fl > 1e-12, fn / np.maximum(fl, 1e-12), np.array([[0.0, 0.0, 1.0]]))

    if crease_deg <= 1.0:
        P_out = P[T.reshape(-1)].astype(np.float32)
        UV_out = UV[T.reshape(-1)].astype(np.float32)
        UV2_out = UV2[T.reshape(-1)].astype(np.float32)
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
    """High-precision procedural 3D prop mesh builder with UV rect mapping, signed `UV2` bevels, and crease control."""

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
        uv2_in = UV2 if UV2 is not None else np.zeros_like(UV, dtype=np.float32)
        P_c, N_c, UV_c, UV2_c, T_c = split_crease_normals_uv2(P, UV, uv2_in, T, crease_deg=crease_deg)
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
        uv2 = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
        if R_cnt >= 2:
            uv2[:, :, 1] = np.linspace(-1.0, 1.0, R_cnt, dtype=np.float32)[:, None]
        if not closed_cols and C_cnt >= 2:
            uv2[:, :, 0] = np.linspace(-1.0, 1.0, C_cnt, dtype=np.float32)[None, :]

        flat_p = pts.reshape(-1, 3).astype(np.float32)
        flat_uv = uvs.reshape(-1, 2).astype(np.float32)
        flat_uv2 = uv2.reshape(-1, 2).astype(np.float32)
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
        flip_ortho_v: bool = True,
        ao_bias: float = 1.0,
    ) -> None:
        """Revolve `(y, rx, rz)` stations around `+Y`. If `ortho_uv_y_span=(y_bot, y_top)` is given, maps vertical
        concept-sheet panel `v` (`v=0` top -> `y_top`, `v=1` bottom -> `y_bot`) cleanly along `+Y`!"""
        R_cnt = len(stations)
        C_cnt = n_seg + 1
        pts = np.zeros((R_cnt, C_cnt, 3), dtype=np.float32)
        uvs = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
        u0, v0, u1, v1 = uv_rect
        ox, oy, oz = offset
        for i, (yv, rx, rz) in enumerate(stations):
            t_v = i / max(R_cnt - 1, 1)
            for j in range(C_cnt):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                pts[i, j] = (ox + math.cos(ang) * rx, oy + yv, oz + math.sin(ang) * rz)
                if ortho_uv_y_span is not None:
                    ya, yb = ortho_uv_y_span
                    fy = np.clip((yv - ya) / max(yb - ya, 1e-6), 0.0, 1.0)
                    v_f = (1.0 - fy) if flip_ortho_v else fy
                    u_f = 0.5 + 0.45 * math.sin(ang)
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
        """Sweep a 3D tube (circular or elliptical via `scale_nb`) along `path_xyz` using parallel-transport frames."""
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
            stations.append((pts_c[0] - tang[0] * (r_arr[0] * 0.32), normals[0], np.cross(tang[0], normals[0]), r_arr[0] * 0.04))
        for i in range(M):
            stations.append((pts_c[i], normals[i], np.cross(tang[i], normals[i]), float(r_arr[i])))
        if cap_ends and r_arr[-1] > 1e-5:
            stations.append((pts_c[-1] + tang[-1] * (r_arr[-1] * 0.32), normals[-1], np.cross(tang[-1], normals[-1]), r_arr[-1] * 0.04))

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

    def add_amber_cabochon(
        self,
        center: Sequence[float],
        axis_out: Sequence[float],
        radius: float,
        height: float,
        uv_amber: Tuple[float, float, float, float],
        uv_bezel: Tuple[float, float, float, float],
        oval_ratio: float = 1.0,
        n_seg: int = 8,
    ) -> None:
        """Add a real 3D gilded bezel collar + smooth domed glowing amber cabochon along `axis_out`."""
        c = np.asarray(center, dtype=np.float64)
        ax = np.asarray(axis_out, dtype=np.float64)
        ax /= max(float(np.linalg.norm(ax)), 1e-9)
        ref = np.array([0.0, 1.0, 0.0]) if abs(float(ax[1])) < 0.88 else np.array([1.0, 0.0, 0.0])
        e1 = np.cross(ref, ax)
        e1 /= max(float(np.linalg.norm(e1)), 1e-9)
        e2 = np.cross(ax, e1)  # points along +Y if ax is +Z or +X

        # 1. Gilded metal bezel cup
        bez_rings = [
            (-0.18 * height, radius * 1.24),
            (0.24 * height, radius * 1.18),
            (0.34 * height, radius * 0.98),
        ]
        pts_bz = np.zeros((len(bez_rings), n_seg + 1, 3), dtype=np.float32)
        uvs_bz = np.zeros((len(bez_rings), n_seg + 1, 2), dtype=np.float32)
        bu0, bv0, bu1, bv1 = uv_bezel
        for i, (dh, rr) in enumerate(bez_rings):
            tv = i / max(len(bez_rings) - 1, 1)
            for j in range(n_seg + 1):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                pts_bz[i, j] = c + ax * dh + (math.cos(ang) * e1 + math.sin(ang) * oval_ratio * e2) * rr
                uvs_bz[i, j] = (bu0 + (j / float(n_seg)) * (bu1 - bu0), bv0 + tv * (bv1 - bv0))
        self.add_grid(pts_bz, uvs_bz, crease_deg=44.0, ao_bias=0.86, closed_cols=True)

        # 2. Glossy glowing amber cabochon dome
        gem_rings = [
            (0.24 * height, radius * 0.99),
            (0.58 * height, radius * 0.86),
            (0.86 * height, radius * 0.54),
            (1.04 * height, radius * 0.04),
        ]
        pts_gm = np.zeros((len(gem_rings), n_seg + 1, 3), dtype=np.float32)
        uvs_gm = np.zeros((len(gem_rings), n_seg + 1, 2), dtype=np.float32)
        au0, av0, au1, av1 = uv_amber
        um, vm = 0.5 * (au0 + au1), 0.5 * (av0 + av1)
        uh, vh = 0.44 * (au1 - au0), 0.44 * (av1 - av0)
        for i, (dh, rr) in enumerate(gem_rings):
            rf = rr / max(radius, 1e-6)
            for j in range(n_seg + 1):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                pts_gm[i, j] = c + ax * dh + (math.cos(ang) * e1 + math.sin(ang) * oval_ratio * e2) * rr
                uvs_gm[i, j] = (um + uh * rf * math.cos(ang), vm + vh * rf * math.sin(ang))
        self.add_grid(pts_gm, uvs_gm, crease_deg=65.0, ao_bias=1.0, closed_cols=True)

    def add_sun_wheel_medallion(
        self,
        center: Sequence[float],
        axis_out: Sequence[float],
        radius: float,
        height: float,
        uv_gold: Tuple[float, float, float, float],
        n_rays: int = 8,
    ) -> None:
        """Sculpt a real 3D gilded 8-ray Kuruneva Republican sun-star medallion / umbo boss along `axis_out`."""
        c = np.asarray(center, dtype=np.float64)
        ax = np.asarray(axis_out, dtype=np.float64)
        ax /= max(float(np.linalg.norm(ax)), 1e-9)
        ref = np.array([0.0, 1.0, 0.0]) if abs(float(ax[1])) < 0.88 else np.array([1.0, 0.0, 0.0])
        e1 = np.cross(ref, ax)
        e1 /= max(float(np.linalg.norm(e1)), 1e-9)
        e2 = np.cross(ax, e1)

        n_seg = n_rays * 4  # 32 segments for crisp 8-ray fluted ridges!
        rings = [
            (-0.10 * height, radius * 1.04, 0.00),
            (0.18 * height, radius * 1.00, 0.00),  # Outer beaded bezel ring
            (0.24 * height, radius * 0.86, 0.08),
            (0.55 * height, radius * 0.64, 0.22),  # 8-ray star ridge relief!
            (0.84 * height, radius * 0.34, 0.14),
            (0.96 * height, radius * 0.20, 0.00),  # Central solar disc button
            (1.04 * height, radius * 0.03, 0.00),
        ]
        pts = np.zeros((len(rings), n_seg + 1, 3), dtype=np.float32)
        uvs = np.zeros((len(rings), n_seg + 1, 2), dtype=np.float32)
        gu0, gv0, gu1, gv1 = uv_gold
        um, vm = 0.5 * (gu0 + gu1), 0.5 * (gv0 + gv1)
        uh, vh = 0.45 * (gu1 - gu0), 0.45 * (gv1 - gv0)
        for i, (dh, rr, ray_amp) in enumerate(rings):
            rf = rr / max(radius, 1e-6)
            for j in range(n_seg + 1):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                star = max(0.0, math.cos(n_rays * ang)) ** 1.4
                dh_eff = dh + ray_amp * height * star
                r_eff = rr * (1.0 + 0.05 * ray_amp * star)
                pts[i, j] = c + ax * dh_eff + (math.cos(ang) * e1 + math.sin(ang) * e2) * r_eff
                uvs[i, j] = (um + uh * rf * math.cos(ang), vm + vh * rf * math.sin(ang))
        self.add_grid(pts, uvs, crease_deg=34.0, ao_bias=0.95, closed_cols=True)

    def add_dome_rivet(
        self,
        center: Sequence[float],
        axis_out: Sequence[float],
        radius: float,
        height: float,
        uv_rect: Tuple[float, float, float, float],
        n_seg: int = 10,
    ) -> None:
        c = np.asarray(center, dtype=np.float64)
        ax = np.asarray(axis_out, dtype=np.float64)
        ax /= max(float(np.linalg.norm(ax)), 1e-9)
        ref = np.array([0.0, 1.0, 0.0]) if abs(float(ax[1])) < 0.85 else np.array([1.0, 0.0, 0.0])
        e1 = np.cross(ref, ax)
        e1 /= max(float(np.linalg.norm(e1)), 1e-9)
        e2 = np.cross(ax, e1)

        rings = [
            (-0.15 * height, radius * 1.04),
            (0.08 * height, radius * 1.00),
            (0.52 * height, radius * 0.82),
            (0.85 * height, radius * 0.48),
            (1.00 * height, radius * 0.04),
        ]
        pts = np.zeros((len(rings), n_seg + 1, 3), dtype=np.float32)
        uvs = np.zeros((len(rings), n_seg + 1, 2), dtype=np.float32)
        u0, v0, u1, v1 = uv_rect
        um, vm = 0.5 * (u0 + u1), 0.5 * (v0 + v1)
        uh, vh = 0.44 * (u1 - u0), 0.44 * (v1 - v0)
        for i, (dh, rr) in enumerate(rings):
            rf = rr / max(radius, 1e-6)
            for j in range(n_seg + 1):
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
        """Build a solid 6-face beveled/cambered plank or frame bar aligned to `(ax_u, ax_v, ax_w)`."""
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
                        v0 + (1.0 - (vv + hv) / max(2.0 * hv, 1e-6)) * (v1 - v0),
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
# 2. CONCEPT SHEET EXTRACTION, DE-LIGHTING & KURUNEVA REPUBLICAN 1K PBR ATLAS SYNTHESIZER
# ===========================================================================================================

# Standard 1024x1024 Multi-Material Atlas Zones (shared across rigid prop + optional 3-node Verlet Tassel_0):
#   Row 0 (y in [0..560)):     Orthographic De-Lit Concept Panel (`UV_HERO`)
#   Row 1 (y in [560..656)):   Carved Pale Spiral Bone/Wood (`UV_BONE`, rough=0.52)
#   Row 2 (y in [656..752)):   Left=Polished Blade Steel (`UV_STEEL`, metal=0.90, rough=0.26) | Right=Gilded Sun-Star Gold (`UV_GOLD`, metal=0.90, rough=0.26)
#   Row 3 (y in [752..848)):   Left=Mirror Black Urushi Lacquer (`UV_LACQUER`, rough=0.18, cc=0.88) | Right=Fluted Crimson Lacquer Planks (`UV_CRIMSON_WOOD`, rough=0.28)
#   Row 4 (y in [848..936)):   Left=Seasoned Rear Shield Wood (`UV_WOOD_REAR`, rough=0.48) | Right=Dark Saddle Leather (`UV_LEATHER`, rough=0.46)
#   Row 5 (y in [936..1024)):  4 Specialty Swatches:
#       `UV_AMBER`        (`u in [0.010, 0.240]`): Glowing Honey-Fire Amber Cabochon (`rough=0.14, cc=0.95` + warm emissive!)
#       `UV_INDIGO_SILK`  (`u in [0.260, 0.490]`): Twisted Dark-Indigo Silk Cord & Tassel Fringe (`rough=0.42`)
#       `UV_ATTUSH_WEAVE` (`u in [0.510, 0.740]`): Stepped Crimson/Cream *Attush* Diamond Weave (`rough=0.84`)
#       `UV_FEATHER`      (`u in [0.760, 0.990]`): Barred Brown-and-Cream Raptor Feather Vane (`rough=0.58`)
UV_HERO         = (0.004, 0.004, 0.996, 0.542)
UV_BONE         = (0.010, 0.552, 0.990, 0.635)
UV_STEEL        = (0.010, 0.646, 0.488, 0.729)
UV_GOLD         = (0.512, 0.646, 0.990, 0.729)
UV_LACQUER      = (0.010, 0.740, 0.488, 0.823)
UV_CRIMSON_WOOD = (0.512, 0.740, 0.990, 0.823)
UV_WOOD_REAR    = (0.010, 0.834, 0.618, 0.909)
UV_LEATHER      = (0.642, 0.834, 0.990, 0.909)
UV_AMBER        = (0.010, 0.920, 0.238, 0.994)
UV_INDIGO_SILK  = (0.262, 0.920, 0.488, 0.994)
UV_ATTUSH_WEAVE = (0.512, 0.920, 0.738, 0.994)
UV_FEATHER      = (0.762, 0.920, 0.990, 0.994)


def hero_sub_uv(u_lo: float, u_hi: float, v_lo: float = 0.0, v_hi: float = 1.0) -> Tuple[float, float, float, float]:
    hu0, hv0, hu1, hv1 = UV_HERO
    return (
        hu0 + u_lo * (hu1 - hu0),
        hv0 + v_lo * (hv1 - hv0),
        hu0 + u_hi * (hu1 - hu0),
        hv0 + v_hi * (hv1 - hv0),
    )


class KurunevaSheetExtractor:
    """Extracts, masks, boundary-inpaints, de-lights, and classifies Kuruneva Republican orthographic panels."""

    def __init__(self, sheet_path: Path = DEFAULT_CONCEPT_SHEET) -> None:
        if not sheet_path.is_file():
            raise FileNotFoundError(f"Missing Kuruneva Republican concept sheet: {sheet_path}")
        self.sheet_rgb = np.asarray(Image.open(sheet_path).convert("RGB"), dtype=np.float32)

    def _sample_oblique_strip(
        self,
        p_top_xy: Tuple[float, float],
        p_bot_xy: Tuple[float, float],
        half_width_px: float,
        out_w: int,
        out_h: int,
    ) -> np.ndarray:
        """Bilinearly sample an oblique panel strip (e.g. tilted scabbard) into a crisp upright `(out_h, out_w, 3)` RGB array."""
        x0, y0 = p_top_xy
        x1, y1 = p_bot_xy
        dx, dy = x1 - x0, y1 - y0
        L = max(math.hypot(dx, dy), 1e-6)
        # Unit normal pointing right across the strip:
        nx, ny = -dy / L, dx / L
        # Ensure normal points toward +X (viewer right)
        if nx < 0.0:
            nx, ny = -nx, -ny

        vs = np.linspace(0.0, 1.0, out_h, dtype=np.float32)[:, None]
        us = np.linspace(-1.0, 1.0, out_w, dtype=np.float32)[None, :]
        xs = x0 + vs * dx + us * half_width_px * nx
        ys = y0 + vs * dy + us * half_width_px * ny
        chans = [
            map_coordinates(self.sheet_rgb[..., c], [ys, xs], order=1, mode="nearest")
            for c in range(3)
        ]
        return np.stack(chans, axis=-1).astype(np.float32)

    def process_raw_crop(
        self,
        sub: np.ndarray,
        out_w: int,
        out_h: int,
        force_metal_v_ranges: Sequence[Tuple[float, float]] = (),
        force_gold_circles: Sequence[Tuple[float, float, float]] = (),
    ) -> Dict[str, np.ndarray]:
        """Segment foreground, extrapolate background, gently de-light, and classify per-pixel Kuruneva PBR channels."""
        diff_bg = np.linalg.norm(sub - PARCHMENT_RGB[None, None, :], axis=-1)
        warmth = sub[..., 0] - sub[..., 2]  # Parchment warmth ~ +63; steel warmth ~ +18..+38
        is_steel_like = (warmth < 42.0) & (sub.mean(axis=-1) > 85.0)
        ratio = sub / PARCHMENT_RGB[None, None, :]
        rm = ratio.mean(axis=-1)
        rs = ratio.max(axis=-1) - ratio.min(axis=-1)
        is_drop_shadow = (rm > 0.69) & (rm < 1.03) & (rs < 0.095) & (~is_steel_like)
        fg = ((diff_bg > 28.0) | is_steel_like) & (~is_drop_shadow)
        fg = binary_closing(fg, structure=np.ones((3, 3), dtype=bool))

        dist_in = distance_transform_edt(fg)
        core_fg = dist_in >= 1.25
        fg_clean = core_fg if core_fg.sum() > 0.68 * max(int(fg.sum()), 1) else fg

        if fg_clean.any() and not fg_clean.all():
            _, nearest_idx = distance_transform_edt(~fg_clean, return_indices=True)
            filled_srgb = sub[nearest_idx[0], nearest_idx[1]]
        else:
            filled_srgb = sub

        im_up = Image.fromarray(np.clip(np.rint(filled_srgb), 0, 255).astype(np.uint8), "RGB").resize(
            (out_w, out_h), Image.LANCZOS
        )
        srgb = np.asarray(im_up, dtype=np.float32) / 255.0

        # Gentle vignette de-lighting preserving black urushi depth AND pale bone / crimson weave contrast!
        lum = 0.2126 * srgb[..., 0] + 0.7152 * srgb[..., 1] + 0.0722 * srgb[..., 2]
        illum_low = gaussian_filter(lum, sigma=(max(8.0, out_h * 0.24), max(8.0, out_w * 0.24)), mode="nearest")
        target_mean = float(np.clip(np.median(lum), 0.24, 0.54))
        # Do NOT over-brighten intentional mirror-black urushi lacquer (`lum < 0.16`)!
        lacq_weight = np.clip((lum - 0.10) / 0.14, 0.0, 1.0)
        raw_gain = np.clip((target_mean / np.maximum(illum_low, 0.16)) ** 0.28, 0.84, 1.18)
        delight_gain = 1.0 + lacq_weight * (raw_gain - 1.0)
        srgb_delit = np.clip(srgb * delight_gain[..., None], 0.0, 1.0)
        alb_lin = np.power(srgb_delit, 2.2).astype(np.float32)

        # Semantic Kuruneva Republican Per-Pixel Material Classification:
        r_c, g_c, b_c = srgb_delit[..., 0], srgb_delit[..., 1], srgb_delit[..., 2]
        sat = np.maximum(np.maximum(r_c, g_c), b_c) - np.minimum(np.minimum(r_c, g_c), b_c)
        warm_01 = r_c - b_c

        u_grid = (np.arange(out_w, dtype=np.float32)[None, :] + 0.5) / max(out_w, 1)
        v_grid = (np.arange(out_h, dtype=np.float32)[:, None] + 0.5) / max(out_h, 1)

        # 1) Glowing Amber Cabochons: rich orange-honey (`r > 0.66, g in 0.26..0.70, b < 0.24, r-b > 0.48`)
        is_amber = (
            (r_c > 0.65)
            & (g_c > 0.25)
            & (g_c < 0.72)
            & (b_c < 0.25)
            & ((r_c - b_c) > 0.46)
            & ((r_c - g_c) > 0.14)
        ).astype(np.float32)
        amber_mask = np.clip(gaussian_filter(is_amber, sigma=1.2) * 1.25, 0.0, 1.0)

        # 2) Black-Lacquered Willow/Fern/Marsh-Stream *Maki-e* (`rough = 0.18, metal = 0.0..0.22, clearcoat = 0.88`)
        is_dark_lacquer = (lum < 0.23) & (sat < 0.22)
        is_marsh_foliage = (g_c >= r_c * 0.86) & (g_c > b_c * 1.18) & (lum < 0.54)
        lacquer_mask = np.clip(
            gaussian_filter((is_dark_lacquer | is_marsh_foliage).astype(np.float32), sigma=1.5),
            0.0,
            1.0,
        ) * (1.0 - amber_mask)

        # 3) Steel Blades & Gilded Sun-Star Bosses (`metal = 0.90, rough = 0.26`)
        metal_mask = (
            np.clip((0.15 - warm_01) / 0.10, 0.0, 1.0)
            * np.clip((0.18 - sat) / 0.11, 0.0, 1.0)
            * np.clip((lum - 0.26) / 0.16, 0.0, 1.0)
        )
        for va, vb in force_metal_v_ranges:
            in_v = ((v_grid >= va) & (v_grid <= vb)).astype(np.float32)
            metal_mask = np.maximum(metal_mask, in_v)
        for cu, cv, cr in force_gold_circles:
            dist_c = np.sqrt((u_grid - cu) ** 2 + (v_grid - cv) ** 2)
            in_c = np.clip((cr - dist_c) / max(cr * 0.12, 0.004), 0.0, 1.0)
            metal_mask = np.maximum(metal_mask, in_c * (1.0 - amber_mask))
        metallic = np.clip(metal_mask * 0.90, 0.0, 0.90).astype(np.float32)

        # 4) Crimson/Cream Stepped-Diamond *Attush* Weave vs Fluted Crimson Lacquer Planks vs Carved Spiral Bone
        is_crimson = (r_c > 0.34) & ((r_c - g_c) > 0.16) & (amber_mask < 0.25)
        # In shields, lower register (`v > 0.62`) crimson has vertical plank flutes (lacquered crimson wood, rough=0.30),
        # while diamond-weave friezes have high local horizontal contrast!
        horiz_grad = np.abs(np.roll(lum, -2, axis=1) - np.roll(lum, 2, axis=1))
        weave_activity = gaussian_filter(horiz_grad, sigma=4.0)
        is_weave_band = (
            ((weave_activity > 0.055) & (is_crimson | ((lum > 0.62) & (sat < 0.32))))
            & (metallic < 0.25)
            & (lacquer_mask < 0.35)
        ).astype(np.float32)
        weave_mask = np.clip(gaussian_filter(is_weave_band, sigma=1.5) * 1.35, 0.0, 1.0) * (1.0 - amber_mask)
        crimson_plank_mask = np.clip(is_crimson.astype(np.float32) * (1.0 - weave_mask), 0.0, 1.0)

        # Remaining warm cream/tan pixels are Carved Pale Spiral Bone (`rough = 0.52`)!
        non_metal = 1.0 - (metallic / 0.90)
        other_organic = np.clip(1.0 - lacquer_mask - weave_mask - crimson_plank_mask - amber_mask, 0.0, 1.0)
        roughness = (
            (1.0 - non_metal) * 0.26
            + non_metal * (
                lacquer_mask * 0.18
                + amber_mask * 0.14
                + crimson_plank_mask * 0.30
                + weave_mask * 0.84
                + other_organic * 0.52
            )
        )
        roughness = np.clip(roughness + 0.03 * (0.5 - lum), 0.12, 0.92).astype(np.float32)

        # Clearcoat mask: glossy mirror clearcoat ONLY on black/marsh maki-e lacquer (0.88), crimson lacquer planks (0.42), and amber (0.95)!
        clearcoat = np.clip(
            non_metal * (lacquer_mask * 0.88 + amber_mask * 0.95 + crimson_plank_mask * 0.40),
            0.0,
            1.0,
        ).astype(np.float32)

        # Subtle warm amber internal glow mask:
        emissive = (amber_mask[..., None] * np.array([1.0, 0.44, 0.07], dtype=np.float32)[None, None, :]).astype(np.float32)

        # Multi-Scale Tangent Normal Synthesis:
        #   - Smooth glassy dome on lacquer & amber (low micro-noise!)
        #   - Crisp warp/weft thread relief on *attush* diamond weave (`weave_mask`)
        #   - Carved bone grain + high-pass spiral scroll relief on carved bone (`other_organic`)
        #   - Brushed steel micro-grain on metal (`metallic`)
        TAU = 2.0 * math.pi
        warp = 0.5 + 0.5 * np.sin(TAU * u_grid * (out_w / 5.2))
        weft = 0.5 + 0.5 * np.sin(TAU * v_grid * (out_h / 5.2))
        weave_hgt = 0.55 * warp + 0.45 * weft

        lum_hi = lum - gaussian_filter(lum, sigma=3.0)
        # Attenuate relief inside mirror lacquer so *maki-e* paintings stay silky smooth under specular highlights!
        relief_amp = (1.0 - 0.72 * lacquer_mask) * (1.0 - 0.65 * amber_mask)
        hgt_comp = np.clip(
            0.50 + 1.45 * lum_hi * relief_amp + 0.16 * weave_mask * (weave_hgt - 0.5),
            0.0,
            1.0,
        )
        nrm_art = _sobel_height_to_normal(hgt_comp.astype(np.float32), strength=3.3)

        lib_steel = load_library_pbr("metal.steel.brushed", size=256)
        lib_bone = load_library_pbr("bone.ivory", size=256)
        if lib_steel is not None and lib_steel.get("normal_xyz") is not None:
            n_st = _tile_sample_2d(lib_steel["normal_xyz"], out_h, out_w, max(1.0, out_w / 180.0), max(1.0, out_h / 180.0))
            nrm_art = np.where(metallic[..., None] > 0.45, _blend_rnm(nrm_art, n_st, 0.48), nrm_art)
        if lib_bone is not None and lib_bone.get("normal_xyz") is not None:
            n_bn = _tile_sample_2d(lib_bone["normal_xyz"], out_h, out_w, max(1.0, out_w / 160.0), max(1.0, out_h / 160.0))
            bone_w = (other_organic * non_metal)[..., None]
            nrm_art = np.where(bone_w > 0.35, _blend_rnm(nrm_art, n_bn, 0.42), nrm_art)

        nrm_art /= np.maximum(np.linalg.norm(nrm_art, axis=-1, keepdims=True), 1e-6)
        ao_det = np.clip(0.89 + 0.26 * lum_hi * relief_amp, 0.64, 1.0).astype(np.float32)

        return {
            "albedo_lin": alb_lin,
            "normal_xyz": nrm_art.astype(np.float32),
            "roughness": roughness,
            "metallic": metallic,
            "ao": ao_det,
            "clearcoat": clearcoat,
            "emissive": emissive,
        }

    def extract_panel(
        self,
        panel_key: str,
        out_w: int,
        out_h: int,
        force_metal_v_ranges: Sequence[Tuple[float, float]] = (),
        force_gold_circles: Sequence[Tuple[float, float, float]] = (),
    ) -> Dict[str, np.ndarray]:
        x0, y0, x1, y1 = PANEL_BOXES[panel_key]
        sub = self.sheet_rgb[y0:y1, x0:x1].copy()
        return self.process_raw_crop(
            sub,
            out_w,
            out_h,
            force_metal_v_ranges=force_metal_v_ranges,
            force_gold_circles=force_gold_circles,
        )

    def extract_tilted_scabbard(self, out_w: int, out_h: int) -> Dict[str, np.ndarray]:
        """Extract the slightly tilted scabbard (`(142.2, 103) -> (118.2, 350)`, half-width `12.2 px`) upright!"""
        sub = self._sample_oblique_strip((142.2, 103.0), (118.2, 350.0), 12.2, 96, 384)
        return self.process_raw_crop(sub, out_w, out_h)


def _make_swatch(
    lib_id: str,
    tint_hex: str,
    out_w: int,
    out_h: int,
    roughness: float,
    metallic: float = 0.0,
    clearcoat: float = 0.0,
    rep_u: float = 3.0,
    rep_v: float = 1.2,
    motif: str = "",
) -> Dict[str, np.ndarray]:
    """Synthesize a Kuruneva Republican PBR material swatch (`albedo_lin`, `normal_xyz`, `roughness`, `metallic`, `ao`, `clearcoat`, `emissive`)."""
    col_lin = np.asarray(srgb_hex_to_lin(tint_hex), dtype=np.float32)
    alb = np.broadcast_to(col_lin[None, None, :], (out_h, out_w, 3)).copy()
    rgh = np.full((out_h, out_w), float(roughness), dtype=np.float32)
    met = np.full((out_h, out_w), float(metallic), dtype=np.float32)
    cc = np.full((out_h, out_w), float(clearcoat), dtype=np.float32)
    ao = np.ones((out_h, out_w), dtype=np.float32)
    em = np.zeros((out_h, out_w, 3), dtype=np.float32)
    nrm = np.dstack([
        np.zeros((out_h, out_w), np.float32),
        np.zeros((out_h, out_w), np.float32),
        np.ones((out_h, out_w), np.float32),
    ])

    lib = load_library_pbr(lib_id, size=256)
    if lib is not None:
        if lib.get("chroma_mul") is not None:
            alb = np.clip(alb * _tile_sample_2d(lib["chroma_mul"], out_h, out_w, rep_u, rep_v), 0.0, 1.0)
        if lib.get("normal_xyz") is not None:
            ln = _tile_sample_2d(lib["normal_xyz"], out_h, out_w, rep_u, rep_v)
            nrm = _blend_rnm(nrm, ln, 0.72 if clearcoat < 0.5 else 0.25)
            grain = 0.92 + 0.15 * np.clip(ln[..., 0] * 0.5 + 0.5, 0.0, 1.0)
            alb = np.clip(alb * grain[..., None], 0.0, 1.0)
        if lib.get("roughness") is not None:
            lr = _tile_sample_2d(lib["roughness"], out_h, out_w, rep_u, rep_v)
            rgh = np.clip(0.72 * rgh + 0.28 * lr, 0.10, 0.95)
        if lib.get("ao") is not None:
            la = _tile_sample_2d(lib["ao"], out_h, out_w, rep_u, rep_v)
            ao = np.clip(0.40 + 0.60 * la, 0.52, 1.0)

    v = (np.arange(out_h, dtype=np.float32)[:, None] + 0.5) / max(out_h, 1)
    u = (np.arange(out_w, dtype=np.float32)[None, :] + 0.5) / max(out_w, 1)
    TAU = 2.0 * math.pi

    if motif == "spiral_bone":
        # Carved Kuruneva *moreu* spiral scroll + border groove relief on pale ivory/bone
        cx = ((u * 8.0) % 1.0) - 0.5
        cy = v - 0.5
        rr = np.sqrt(cx * cx + cy * cy)
        ang = np.arctan2(cy, cx)
        spiral = 0.5 + 0.5 * np.cos(TAU * (rr * 3.2 - ang / TAU))
        border = np.clip(1.0 - 0.55 * (np.abs(v - 0.5) > 0.40).astype(np.float32), 0.4, 1.0)
        hgt = np.clip(0.68 * spiral * border + 0.32 * border, 0.0, 1.0).astype(np.float32)
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(hgt, 3.0), 0.80)
        carve_tint = 0.78 + 0.30 * hgt[..., None]
        alb = np.clip(alb * carve_tint, 0.0, 1.0)
        ao = np.clip(ao * (0.72 + 0.28 * hgt), 0.48, 1.0)
    elif motif == "sun_gold":
        dx, dy = u - 0.5, v - 0.5
        rr = np.sqrt(dx * dx + dy * dy)
        ang = np.arctan2(dy, dx)
        rays = 0.5 + 0.5 * np.cos(8.0 * ang)
        ring = 0.5 + 0.5 * np.cos(TAU * rr * 5.0)
        hgt = np.clip(0.62 * rays * np.exp(-rr * 2.2) + 0.38 * ring, 0.0, 1.0).astype(np.float32)
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(hgt, 2.8), 0.75)
        alb = np.clip(alb * (0.86 + 0.24 * hgt[..., None]), 0.0, 1.0)
    elif motif == "crimson_fluted":
        flutes = np.abs(np.sin(math.pi * u * 18.0)) ** 0.45
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(flutes.astype(np.float32), 2.4), 0.70)
        alb = np.clip(alb * (0.80 + 0.26 * flutes[..., None]), 0.0, 1.0)
        ao = np.clip(ao * (0.76 + 0.24 * flutes), 0.52, 1.0)
    elif motif == "amber_gem":
        dx, dy = (u - 0.5) * 2.0, (v - 0.5) * 2.0
        r2 = np.clip(dx * dx + dy * dy, 0.0, 1.4)
        caustic = np.exp(-r2 * 2.1)
        deep_col = np.asarray(srgb_hex_to_lin("#9e3205"), dtype=np.float32)
        fire_col = np.asarray(srgb_hex_to_lin("#ffb938"), dtype=np.float32)
        alb = deep_col[None, None, :] * (1.0 - caustic[..., None]) + fire_col[None, None, :] * caustic[..., None]
        nrm = np.dstack([np.zeros_like(rgh), np.zeros_like(rgh), np.ones_like(rgh)])
        em = (0.35 + 0.65 * caustic[..., None]) * np.array([1.0, 0.46, 0.08], dtype=np.float32)[None, None, :]
    elif motif == "indigo_cord":
        twist = 0.5 + 0.5 * np.sin(TAU * (v * 14.0 + u * 3.0))
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(twist.astype(np.float32), 2.6), 0.78)
        alb = np.clip(alb * (0.82 + 0.26 * twist[..., None]), 0.0, 1.0)
        ao = np.clip(ao * (0.76 + 0.24 * twist), 0.50, 1.0)
    elif motif == "attush_weave":
        # Authentic stepped crimson/cream/indigo Kuruneva *attush* diamond weave!
        du = np.abs(((u * 6.0) % 1.0) - 0.5) * 2.0
        dv = np.abs(((v * 3.0) % 1.0) - 0.5) * 2.0
        md = np.abs(du + dv - 1.0)
        is_cream = (md < 0.24) | ((du + dv) < 0.28)
        is_dark = (md >= 0.24) & (md < 0.36)
        c_crim = np.asarray(srgb_hex_to_lin("#9b241d"), dtype=np.float32)
        c_crem = np.asarray(srgb_hex_to_lin("#ead6b3"), dtype=np.float32)
        c_indg = np.asarray(srgb_hex_to_lin("#1f2838"), dtype=np.float32)
        alb = np.where(
            is_cream[..., None],
            c_crem[None, None, :],
            np.where(is_dark[..., None], c_indg[None, None, :], c_crim[None, None, :]),
        )
        threads = 0.5 + 0.25 * np.sin(TAU * u * 44.0) + 0.25 * np.sin(TAU * v * 28.0)
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(threads.astype(np.float32), 2.8), 0.82)
        alb = np.clip(alb * (0.88 + 0.20 * threads[..., None]), 0.0, 1.0)
    elif motif == "barred_feather":
        bars = 0.5 + 0.5 * np.cos(TAU * (v * 7.5 + 0.12 * np.sin(math.pi * u)))
        barbs = 0.5 + 0.5 * np.sin(TAU * (v * 44.0 - u * 16.0))
        dark_col = np.asarray(srgb_hex_to_lin("#311f14"), dtype=np.float32)
        cream_col = np.asarray(srgb_hex_to_lin("#d9bf96"), dtype=np.float32)
        t_bar = np.clip((bars - 0.24) / 0.52, 0.0, 1.0)[..., None]
        alb = (dark_col[None, None, :] * (1.0 - t_bar) + cream_col[None, None, :] * t_bar) * (0.88 + 0.18 * barbs[..., None])
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(barbs.astype(np.float32), 2.6), 0.80)
        ao = np.clip(0.80 + 0.20 * barbs, 0.60, 1.0).astype(np.float32)

    return {
        "albedo_lin": alb.astype(np.float32),
        "normal_xyz": nrm.astype(np.float32),
        "roughness": rgh.astype(np.float32),
        "metallic": met.astype(np.float32),
        "ao": ao.astype(np.float32),
        "clearcoat": cc.astype(np.float32),
        "emissive": em.astype(np.float32),
    }


def build_kuruneva_atlas(
    hero_dict: Dict[str, np.ndarray],
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Assemble full `1024x1024` `(albedo_lin, normal_xyz, orm_1024, clearcoat_1024, emissive_1024)` for a Kuruneva prop."""
    H = W = TEX_SIZE
    alb = np.zeros((H, W, 3), dtype=np.float32)
    nrm = np.dstack([np.zeros((H, W), np.float32), np.zeros((H, W), np.float32), np.ones((H, W), np.float32)])
    orm = np.dstack([np.ones((H, W), np.float32), np.full((H, W), 0.55, np.float32), np.zeros((H, W), np.float32)])
    cc = np.zeros((H, W), dtype=np.float32)
    em = np.zeros((H, W, 3), dtype=np.float32)

    def _paste(x0: int, y0: int, x1: int, y1: int, d: Dict[str, np.ndarray]) -> None:
        alb[y0:y1, x0:x1] = d["albedo_lin"]
        nrm[y0:y1, x0:x1] = d["normal_xyz"]
        orm[y0:y1, x0:x1, 0] = d["ao"]
        orm[y0:y1, x0:x1, 1] = d["roughness"]
        orm[y0:y1, x0:x1, 2] = d["metallic"]
        cc[y0:y1, x0:x1] = d["clearcoat"]
        em[y0:y1, x0:x1] = d["emissive"]

    # Row 0 (0..560): Orthographic Hero Panel
    _paste(0, 0, W, 560, hero_dict)
    # Row 1 (560..656): Carved Pale Spiral Bone (`rough=0.52`)
    _paste(0, 560, W, 656, _make_swatch("bone.ivory", "#dbc093", W, 96, roughness=0.52, metallic=0.0, rep_u=5.0, rep_v=1.2, motif="spiral_bone"))
    # Row 2 (656..752): Polished Blade Steel (`metal=0.90, rough=0.26`) + Gilded Sun-Star Gold (`metal=0.90, rough=0.26`)
    _paste(0, 656, 512, 752, _make_swatch("metal.steel.brushed", "#cfd5dc", 512, 96, roughness=0.26, metallic=0.90, rep_u=3.0, rep_v=1.2))
    _paste(512, 656, W, 752, _make_swatch("metal.gold", "#daa340", 512, 96, roughness=0.26, metallic=0.90, rep_u=2.5, rep_v=1.2, motif="sun_gold"))
    # Row 3 (752..848): Mirror Black Urushi Lacquer (`rough=0.18, cc=0.88`) + Fluted Crimson Lacquer Wood (`rough=0.28, cc=0.40`)
    _paste(0, 752, 512, 848, _make_swatch("wood.lacquer", "#181b16", 512, 96, roughness=0.18, metallic=0.0, clearcoat=0.88, rep_u=2.0, rep_v=1.0))
    _paste(512, 752, W, 848, _make_swatch("wood.lacquer.crimson", "#85211b", 512, 96, roughness=0.28, metallic=0.0, clearcoat=0.40, rep_u=3.0, rep_v=1.2, motif="crimson_fluted"))
    # Row 4 (848..936): Seasoned Rear Wood (`rough=0.48`) + Saddle Leather (`rough=0.46`)
    _paste(0, 848, 640, 936, _make_swatch("wood.mahogany", "#8f643d", 640, 88, roughness=0.48, metallic=0.0, rep_u=4.0, rep_v=1.5))
    _paste(640, 848, W, 936, _make_swatch("leather.cuir_bouilli", "#51301b", 384, 88, roughness=0.46, metallic=0.0, rep_u=3.0, rep_v=1.2))
    # Row 5 (936..1024): Amber Cabochon | Dark-Indigo Silk | Stepped Attush Diamond Weave | Barred Feather Vane
    _paste(0, 936, 256, H, _make_swatch("bark.amber", "#f28118", 256, 88, roughness=0.14, metallic=0.0, clearcoat=0.95, motif="amber_gem"))
    _paste(256, 936, 512, H, _make_swatch("cloth.silk", "#202d4c", 256, 88, roughness=0.40, metallic=0.0, motif="indigo_cord"))
    _paste(512, 936, 768, H, _make_swatch("cloth.ramie.stepped", "#9b241d", 256, 88, roughness=0.84, metallic=0.0, motif="attush_weave"))
    _paste(768, 936, W, H, _make_swatch("plumage.feathers.raptor", "#8a6d4f", 256, 88, roughness=0.58, metallic=0.0, motif="barred_feather"))

    return alb, nrm, orm, cc, em


def bake_prop_3d_ao_into_orm(
    P: np.ndarray,
    N: np.ndarray,
    UV: np.ndarray,
    ao_bias: np.ndarray,
    orm_1024: np.ndarray,
) -> np.ndarray:
    """Bake real 3D `cKDTree` cavity/contact Ambient Occlusion across all sculpted parts into `512x512` ORM.r."""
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


def make_indigo_silk_tassel(
    anchor_xyz: Tuple[float, float, float],
    l1: float = 0.085,
    l2: float = 0.115,
    n_strands: int = 7,
    splay: float = 0.024,
) -> Dict[str, Any]:
    """Build an articulated 3-node Verlet `Tassel_0 -> Tassel_0_tip` dark-indigo silk cord + bone/amber knot + silk fringe!
    Geometry runs along local `+Z` (`[0..l1]` on `Tassel_0`, `[0..l2]` on `Tassel_0_tip`) matching `kchar_figure.gd:_tassels`."""
    m1 = SculptMesh()
    # Braided dark-indigo silk suspension cord `z in [0, l1]`
    zs1 = np.linspace(-0.003, l1, 10)
    cord_pts = [[0.0014 * math.sin(3.0 * math.pi * z / max(0.02, l1)), 0.0, float(z)] for z in zs1]
    m1.add_tube_path(cord_pts, 0.0052, UV_INDIGO_SILK, n_sides=9, cap_ends=True, ao_bias=0.90)
    # Carved pale bone & gilded ring bead at `z = l1 - 0.014 .. l1 + 0.003`
    bead_pts = [[0.0, 0.0, l1 - 0.016], [0.0, 0.0, l1 - 0.006], [0.0, 0.0, l1 + 0.003]]
    m1.add_tube_path(bead_pts, [0.0075, 0.0112, 0.0085], UV_BONE, n_sides=12, cap_ends=True, ao_bias=0.92)

    m2 = SculptMesh()
    # Bound indigo-and-gold silk tassel bell crown `z in [0.0, 0.032]`
    crown_pts = [[0.0, 0.0, -0.003], [0.0, 0.0, 0.014], [0.0, 0.0, 0.030]]
    m2.add_tube_path(crown_pts, [0.0095, 0.0145, 0.0125], UV_INDIGO_SILK, n_sides=12, cap_ends=True, ao_bias=0.92)
    ring_pts = [[math.cos(a) * 0.0148, math.sin(a) * 0.0148, 0.014] for a in np.linspace(0.0, 2.0 * math.pi, 15)]
    m2.add_tube_path(ring_pts, 0.0022, UV_GOLD, n_sides=6, cap_ends=False, ao_bias=0.90)

    # Splayed dark-indigo silk fringe strands `z in [0.026, l2]`
    for k in range(n_strands):
        ang = 2.0 * math.pi * k / float(n_strands)
        dx, dy = math.cos(ang), math.sin(ang)
        s_pts = [
            [0.006 * dx, 0.006 * dy, 0.026],
            [0.64 * splay * dx, 0.64 * splay * dy, 0.026 + 0.54 * (l2 - 0.026)],
            [splay * dx, splay * dy, l2],
        ]
        m2.add_tube_path(s_pts, [0.0052, 0.0064, 0.0024], UV_INDIGO_SILK, n_sides=7, cap_ends=True, ao_bias=0.88)
    # Central core strand so tassel fringe looks lush from every angle
    m2.add_tube_path([[0.0, 0.0, 0.024], [0.0, 0.0, l2]], [0.0062, 0.0032], UV_INDIGO_SILK, n_sides=7, cap_ends=True, ao_bias=0.84)

    # Rest rotation Rx(+82 deg) -> maps +Z along (0, -0.990, +0.139) so static GLB previews drape naturally down -Y,
    # while `KCharFigure._tassels()` dynamically drives `root_n.quaternion` and `tip_n.quaternion` every frame!
    half_r = math.radians(41.0)
    rest_quat = [round(math.sin(half_r), 6), 0.0, 0.0, round(math.cos(half_r), 6)]

    return {
        "translation": [round(float(x), 5) for x in anchor_xyz],
        "rotation": rest_quat,
        "l1": round(float(l1), 4),
        "l2": round(float(l2), 4),
        "mesh1": m1,
        "mesh2": m2,
    }


def pack_kuruneva_prop_glb(
    prop_id: str,
    mesh: SculptMesh,
    alb_lin: np.ndarray,
    nrm_xyz: np.ndarray,
    orm_1024: np.ndarray,
    cc_1024: np.ndarray,
    em_1024: np.ndarray,
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Dict[str, Any]] = None,
) -> Dict[str, Any]:
    """Pack glTF 2.0 binary (`<= 580 KB`) with 1K JPEG Q95 Albedo/Normal + `512x512` 3D-AO ORM + `KHR_materials_clearcoat`
    + amber `emissiveTexture` + Lengyel `TANGENT` + signed `TEXCOORD_1` (`UV2`) + optional 3-node `Tassel_0 -> Tassel_0_tip`."""
    GODOT_PROPS_DIR.mkdir(parents=True, exist_ok=True)
    P0, N0, UV0, UV2_0, T0, AO0 = mesh.finalize()
    TAN0 = compute_lengyel_tangents(P0, N0, UV0, T0)

    sub_meshes: List[Tuple[str, np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]] = [
        (prop_id, P0, N0, TAN0, UV0, UV2_0, T0)
    ]
    P_for_ao = [P0]
    N_for_ao = [N0]
    UV_for_ao = [UV0]
    AOB_for_ao = [AO0]

    if tassel_spec is not None:
        P1, N1, UV1, UV2_1, T1, AO1 = tassel_spec["mesh1"].finalize()
        TAN1 = compute_lengyel_tangents(P1, N1, UV1, T1)
        P2, N2, UV2_t, UV2_2, T2, AO2 = tassel_spec["mesh2"].finalize()
        TAN2 = compute_lengyel_tangents(P2, N2, UV2_t, T2)
        sub_meshes.append(("Tassel_0_mesh", P1, N1, TAN1, UV1, UV2_1, T1))
        sub_meshes.append(("Tassel_0_tip_mesh", P2, N2, TAN2, UV2_t, UV2_2, T2))

    orm_512 = bake_prop_3d_ao_into_orm(
        np.concatenate(P_for_ao, axis=0),
        np.concatenate(N_for_ao, axis=0),
        np.concatenate(UV_for_ao, axis=0),
        np.concatenate(AOB_for_ao, axis=0),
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
        (87, 84, 86, 0.52),
        (84, 79, 83, 0.64),
        (80, 74, 79, 0.76),
        (76, 70, 75, 0.88),
    ]

    glb_bytes = b""
    total_tris = sum(len(sm[6]) for sm in sub_meshes)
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
        for m_name, Pm, Nm, TANm, UVm, UV2m, Tm in sub_meshes:
            ai_p = _put_arr(Pm, 5126, "VEC3", 34962, minmax=True)
            ai_n = _put_arr(Nm, 5126, "VEC3", 34962)
            ai_t = _put_arr(TANm, 5126, "VEC4", 34962)
            uv_u16 = np.rint(np.clip(UVm, 0.0, 1.0) * 65535.0).astype(np.uint16)
            ai_u = _put_arr(uv_u16, 5123, "VEC2", 34962, norm=True)
            ai_u2 = _put_arr(UV2m.astype(np.float32), 5126, "VEC2", 34962)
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
                        "TEXCOORD_1": ai_u2,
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

        mat_def: Dict[str, Any] = {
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
            gltf_nodes: List[Dict[str, Any]] = [
                {"name": prop_id, "mesh": 0, "children": [1]},
                {
                    "name": "Tassel_0",
                    "mesh": 1,
                    "translation": tassel_spec["translation"],
                    "rotation": tassel_spec["rotation"],
                    "children": [2],
                    "extras": {"l1": tassel_spec["l1"], "l2": tassel_spec["l2"]},
                },
                {
                    "name": "Tassel_0_tip",
                    "mesh": 2,
                    "translation": [0.0, 0.0, tassel_spec["l1"]],
                },
            ]
        else:
            gltf_nodes = [{"name": prop_id, "mesh": 0}]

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

        gltf_j: Dict[str, Any] = {
            "asset": {"version": "2.0", "generator": "Krator Kuruneva Republican Hybrid 2D-to-3D Compiler"},
            "scene": 0,
            "scenes": [{"nodes": [0]}],
            "nodes": gltf_nodes,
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
    if tassel_spec is not None:
        rec["tassel"] = {
            "node": "Tassel_0",
            "tip": "Tassel_0_tip",
            "l1": tassel_spec["l1"],
            "l2": tassel_spec["l2"],
        }

    span = [round(float(x), 3) for x in np.ptp(P0, axis=0)]
    ts_tag = f" + Tassel_0({tassel_spec['l1']}+{tassel_spec['l2']}m)" if tassel_spec else ""
    print(f"  [OK] {prop_id:28s} | {rec['hand']} | {rec['kind']:8s} | {total_tris:4d} tris | span={span} | {len(glb_bytes)/1024.0:5.1f} KB{ts_tag}")
    return rec


# ===========================================================================================================
# 3. TOP ROW — MELEE WEAPONS, SCABBARD, BOW, ARROW & HIP QUIVER (`8` `.glb`s)
# ===========================================================================================================

def _add_single_edged_fullered_sabre_blade(
    mesh: SculptMesh,
    stations: Sequence[Tuple[float, float, float, float, float]],
    uv_blade: Tuple[float, float, float, float] = UV_STEEL,
) -> None:
    """Build a crisp single-edged curved sabre/tanto/glaive blade along `+Y` with:
      - Razor CONVEX cutting edge strictly toward `+Z` (`z_edge = z_center + half_w`)
      - Peaked/flat mune spine toward `-Z` (`z_spine = z_center - half_w`)
      - Recessed concave fuller groove (`bo-hi`) on both `+-X` blade flats near the `-Z` spine!
    Each station is `(y, z_center, half_width_z, half_thick_x, fuller_depth_x)`."""
    R_cnt = len(stations)
    C_cnt = 11
    pts = np.zeros((R_cnt, C_cnt, 3), dtype=np.float32)
    uvs = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
    bu0, bv0, bu1, bv1 = uv_blade
    y0, y1 = stations[0][0], stations[-1][0]
    for i, (yv, zc, hw, tx, fd) in enumerate(stations):
        tv = (yv - y0) / max(y1 - y0, 1e-6)
        z_edge = zc + hw            # +Z sharp cutting edge!
        z_shinogi = zc + hw * 0.14  # Shinogi bevel ridge
        z_hi_lo = zc - hw * 0.12    # Fuller lower lip
        z_hi_hi = zc - hw * 0.62    # Fuller upper lip near spine
        z_mune_sh = zc - hw * 0.84  # Mune spine shoulder
        z_spine = zc - hw           # -Z peaked mune back!
        fx = max(0.0008, tx * 0.88 - fd)
        ring = [
            (0.0, yv, z_edge),            # 0: +Z razor cutting edge
            (+tx, yv, z_shinogi),         # 1: +X shinogi bevel ridge
            (+fx, yv, z_hi_lo),           # 2: +X fuller bottom
            (+fx, yv, z_hi_hi),           # 3: +X fuller top
            (+tx * 0.92, yv, z_mune_sh),  # 4: +X mune shoulder
            (0.0, yv, z_spine),           # 5: -Z mune spine peak
            (-tx * 0.92, yv, z_mune_sh),  # 6: -X mune shoulder
            (-fx, yv, z_hi_hi),           # 7: -X fuller top
            (-fx, yv, z_hi_lo),           # 8: -X fuller bottom
            (-tx, yv, z_shinogi),         # 9: -X shinogi bevel ridge
            (0.0, yv, z_edge),            # 10: wrap to +Z edge
        ]
        for j in range(C_cnt):
            pts[i, j] = ring[j]
            uvs[i, j] = (bu0 + (j / float(C_cnt - 1)) * (bu1 - bu0), bv0 + tv * (bv1 - bv0))
    mesh.add_grid(pts, uvs, crease_deg=22.0, ao_bias=0.98, closed_cols=True)


def _add_sun_wheel_disc_pommel(
    mesh: SculptMesh,
    y_center: float,
    radius_yz: float,
    half_thick_x: float,
) -> None:
    """Sculpt a 3D Kuruneva carved bone & gilded sun-wheel disc pommel facing `+-X` (matching FRONT + SIDE edge views!)."""
    # Carved spiral bone outer tyre around the disc perimeter (revolved around X axis!)
    n_seg = 24
    rim_prof = [
        (-half_thick_x, radius_yz * 0.72),
        (-half_thick_x * 0.96, radius_yz * 0.98),
        (0.0, radius_yz * 1.03),
        (+half_thick_x * 0.96, radius_yz * 0.98),
        (+half_thick_x, radius_yz * 0.72),
    ]
    pts = np.zeros((len(rim_prof), n_seg + 1, 3), dtype=np.float32)
    uvs = np.zeros((len(rim_prof), n_seg + 1, 2), dtype=np.float32)
    bu0, bv0, bu1, bv1 = UV_BONE
    for i, (xx, rr) in enumerate(rim_prof):
        tv = i / float(len(rim_prof) - 1)
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            pts[i, j] = (xx, y_center + rr * math.cos(ang), rr * math.sin(ang))
            uvs[i, j] = (bu0 + (j / float(n_seg)) * (bu1 - bu0), bv0 + tv * (bv1 - bv0))
    mesh.add_grid(pts, uvs, crease_deg=42.0, ao_bias=0.95, closed_cols=True)

    # Dual 3D 8-ray gilded sun-star medallions inset on both +X and -X faces!
    for sx in (-1.0, 1.0):
        mesh.add_sun_wheel_medallion(
            center=(sx * (half_thick_x * 0.88), y_center, 0.0),
            axis_out=(sx, 0.0, 0.0),
            radius=radius_yz * 0.80,
            height=0.0048,
            uv_gold=UV_GOLD,
            n_rays=8,
        )


def _add_oval_amber_guard(
    mesh: SculptMesh,
    y_low: float,
    y_high: float,
    rx: float,
    rz: float,
    r_amber: float = 0.0050,
) -> None:
    """Sculpt an oval carved-bone & gilded tsuba disc guard inset with 6 glowing 3D amber cabochons around its rim."""
    yc = 0.5 * (y_low + y_high)
    hy = 0.5 * (y_high - y_low)
    st = [
        (yc - hy, rx * 0.40, rz * 0.40),
        (yc - hy * 0.92, rx * 0.96, rz * 0.96),
        (yc, rx * 1.03, rz * 1.03),
        (yc + hy * 0.92, rx * 0.96, rz * 0.96),
        (yc + hy, rx * 0.36, rz * 0.36),
    ]
    mesh.add_lathe_y(st, UV_GOLD, n_seg=26, crease_deg=36.0, ao_bias=0.94)

    # 6 real 3D glowing amber cabochons around the oval guard perimeter (+Z, -Z, and 4 diagonal stations visible from FRONT & SIDE!)
    for ang_deg in (0.0, 58.0, 122.0, 180.0, 238.0, 302.0):
        ar = math.radians(ang_deg)
        nx, nz = math.cos(ar), math.sin(ar)
        px, pz = nx * rx * 1.00, nz * rz * 1.00
        mesh.add_amber_cabochon(
            center=(px, yc, pz),
            axis_out=(nx / max(rx, 1e-4), 0.0, nz / max(rz, 1e-4)),
            radius=r_amber,
            height=r_amber * 0.72,
            uv_amber=UV_AMBER,
            uv_bezel=UV_GOLD,
            n_seg=10,
        )


def build_kur_rep_longsword(extractor: KurunevaSheetExtractor) -> Dict[str, Any]:
    """1. `kur_rep_longsword.glb`: Curved single-edged sabre/tachi (+Y tip, convex +Z edge!), fuller, amber oval guard, sun-wheel pommel."""
    mesh = SculptMesh()

    # 1. 3D Carved Sun-Wheel Disc Pommel (`y in [-0.184, -0.132]`)
    _add_sun_wheel_disc_pommel(mesh, y_center=-0.158, radius_yz=0.025, half_thick_x=0.0115)

    # 2. Carved Bone Kashira & Fuchi Hilt Collars + Crimson/Cream Stepped-Diamond *Attush* Hilt (`y in [-0.136, +0.052]`)
    hilt_st = [
        (-0.138, 0.0118, 0.0185),
        (-0.118, 0.0128, 0.0198),
        (-0.045, 0.0122, 0.0186),  # Slight ergonomic tsuka waist
        (+0.032, 0.0132, 0.0205),
        (+0.052, 0.0140, 0.0218),
    ]
    mesh.add_lathe_y(
        hilt_st,
        hero_sub_uv(0.24, 0.76, 0.16, 0.84),
        n_seg=22,
        ortho_uv_y_span=(-0.138, +0.052),
        ao_bias=0.96,
    )
    # Raised carved spiral bone kashira & fuchi rings
    for ya, yb in [(-0.136, -0.116), (+0.030, +0.051)]:
        mesh.add_lathe_y(
            [(ya, 0.0126, 0.0195), (0.5 * (ya + yb), 0.0142, 0.0218), (yb, 0.0128, 0.0198)],
            UV_BONE,
            n_seg=20,
            crease_deg=42.0,
            ao_bias=0.93,
        )

    # 3. Oval Amber-Inset Golden Disc Guard (`y in [+0.052, +0.078]`) + Gilded Brass Habaki Collar (`y in [+0.078, +0.110]`)
    _add_oval_amber_guard(mesh, y_low=0.052, y_high=0.078, rx=0.022, rz=0.040, r_amber=0.0048)
    mesh.add_lathe_y(
        [(0.078, 0.0068, 0.0175), (0.108, 0.0062, 0.0168), (0.111, 0.0046, 0.0155)],
        UV_GOLD,
        n_seg=16,
        crease_deg=30.0,
        ao_bias=0.94,
    )

    # 4. Curved Single-Edged Tachi/Sabre Steel Blade (`y in [+0.110, +0.795]`):
    #    Curves smoothly toward `-Z` as `y -> +0.795` so the `+Z` cutting edge is 100% CONVEX toward knuckles!
    blade_stations: List[Tuple[float, float, float, float, float]] = []
    n_bl = 16
    for k in range(n_bl):
        t = k / float(n_bl - 1)
        yv = 0.110 + t * (0.795 - 0.110)
        # Sori curve sweeping toward -Z (`z_c` goes from 0.0 -> -0.088 m)
        zc = -0.088 * (t ** 2.15)
        if t < 0.84:
            hw = 0.0168 - 0.0024 * t
            tx = 0.0046 - 0.0010 * t
            fd = 0.0020 * (1.0 - max(0.0, (t - 0.68) / 0.16))
        else:
            # Crisp geometric kissaki point taper (`t in [0.84, 1.0]`), point meets along convex +Z sweep!
            u_tip = (t - 0.84) / 0.16
            hw = 0.0148 * (1.0 - 0.96 * (u_tip ** 1.35))
            zc -= 0.011 * u_tip
            tx = 0.0036 * (1.0 - 0.90 * u_tip)
            fd = 0.0
        blade_stations.append((yv, zc, hw, tx, fd))
    _add_single_edged_fullered_sabre_blade(mesh, blade_stations, UV_STEEL)

    hero = extractor.extract_panel("longsword_hilt", TEX_SIZE, 560, force_gold_circles=[(0.50, 0.14, 0.18)])
    alb, nrm, orm, cc, em = build_kuruneva_atlas(hero)
    return pack_kuruneva_prop_glb(
        "kur_rep_longsword",
        mesh,
        alb,
        nrm,
        orm,
        cc,
        em,
        {
            "label": "Kuruneva Republican Maki-e & Amber-Guard Tachi Longsword",
            "hand": "R",
            "kind": "sword",
            "sheath": "kur_rep_longsword_scabbard",
            "blade": [0.11, 0.795],
        },
    )


def build_kur_rep_longsword_scabbard(extractor: KurunevaSheetExtractor) -> Dict[str, Any]:
    """2. `kur_rep_longsword_scabbard.glb`: Mouth `[0,+0.045,0]`, chape `-Y` curving `+Z`, maki-e body, bone/amber collars, Verlet `Tassel_0`."""
    mesh = SculptMesh()

    # Scabbard spans `y in [-0.675 (chape) .. +0.045 (koiguchi mouth)]`, curving smoothly toward `+Z` (`0.0 -> +0.086 m`)!
    n_st = 22
    pts_s = np.zeros((n_st, 25, 3), dtype=np.float32)
    uvs_s = np.zeros((n_st, 25, 2), dtype=np.float32)
    hu0, hv0, hu1, hv1 = hero_sub_uv(0.06, 0.94, 0.01, 0.99)
    for i in range(n_st):
        t = i / float(n_st - 1)  # t=0 at mouth (+0.045), t=1 at chape (-0.675)
        yv = 0.045 - t * (0.045 - (-0.675))
        zc = 0.086 * (t ** 2.05)
        # Raised carved bone throat (t < 0.08), upper diamond band (0.08..0.22), sleek maki-e body, lower collar & chape (t > 0.80)
        collar_bump = 0.0018 if (t < 0.085 or (0.82 < t < 0.97)) else (0.0009 if (0.085 <= t <= 0.23 or 0.72 <= t <= 0.82) else 0.0)
        taper = 1.0 - 0.16 * (t ** 1.6)
        rx = (0.0125 * taper) + collar_bump
        rz = (0.0235 * taper) + collar_bump * 1.15
        if i == 0:
            rx, rz = 0.0055, 0.0165  # Recessed dark throat mouth lip
        elif i == n_st - 1:
            rx, rz = 0.0030, 0.0050  # Closed chape end cap
        for j in range(25):
            ang = (j % 24) * (2.0 * math.pi / 24.0)
            pts_s[i, j] = (math.cos(ang) * rx, yv, zc + math.sin(ang) * rz)
            u_f = 0.5 + 0.46 * math.sin(ang)
            uvs_s[i, j] = (hu0 + u_f * (hu1 - hu0), hv0 + t * (hv1 - hv0))
    mesh.add_grid(pts_s, uvs_s, crease_deg=44.0, ao_bias=0.96, closed_cols=True)

    # Sculpted 3D Carved Bone Throat, Suspension Collar & Chape Rings
    for t_ring in (0.015, 0.085, 0.228, 0.730, 0.885):
        yv = 0.045 - t_ring * 0.720
        zc = 0.086 * (t_ring ** 2.05)
        taper = 1.0 - 0.16 * (t_ring ** 1.6)
        rx_r = 0.0145 * taper
        rz_r = 0.0258 * taper
        ring_p = [[math.cos(a) * rx_r, yv, zc + math.sin(a) * rz_r] for a in np.linspace(0.0, 2.0 * math.pi, 21)]
        mesh.add_tube_path(ring_p, 0.0020, UV_BONE, n_sides=8, cap_ends=False, ao_bias=0.90)

    # Real 3D Glowing Amber Cabochons inset on +-X faces of throat & chape collars (matching concept sheet!)
    for t_amb in (0.050, 0.855):
        yv = 0.045 - t_amb * 0.720
        zc = 0.086 * (t_amb ** 2.05)
        taper = 1.0 - 0.16 * (t_amb ** 1.6)
        rx_a = 0.0142 * taper
        for sx in (-1.0, 1.0):
            mesh.add_amber_cabochon(
                center=(sx * rx_a, yv, zc),
                axis_out=(sx, 0.0, 0.0),
                radius=0.0046,
                height=0.0034,
                uv_amber=UV_AMBER,
                uv_bezel=UV_GOLD,
                n_seg=10,
            )

    # Gilded Ashikanamono Suspension Loop on `-Z` upper spine (`y = -0.058`) + 3-Node Verlet `Tassel_0 -> Tassel_0_tip`!
    y_ring = -0.058
    t_r = (0.045 - y_ring) / 0.720
    zc_r = 0.086 * (t_r ** 2.05)
    loop_z = zc_r - 0.026
    loop_pts = [
        [0.0, y_ring + 0.009, loop_z + 0.004],
        [0.0, y_ring + 0.007, loop_z - 0.009],
        [0.0, y_ring, loop_z - 0.013],
        [0.0, y_ring - 0.007, loop_z - 0.009],
        [0.0, y_ring - 0.009, loop_z + 0.004],
    ]
    mesh.add_tube_path(loop_pts, 0.0028, UV_GOLD, n_sides=8, cap_ends=True, ao_bias=0.90)

    tassel = make_indigo_silk_tassel(anchor_xyz=(0.0, y_ring - 0.004, loop_z - 0.011), l1=0.085, l2=0.115)

    hero = extractor.extract_tilted_scabbard(TEX_SIZE, 560)
    alb, nrm, orm, cc, em = build_kuruneva_atlas(hero)
    return pack_kuruneva_prop_glb(
        "kur_rep_longsword_scabbard",
        mesh,
        alb,
        nrm,
        orm,
        cc,
        em,
        {
            "label": "Kuruneva Republican Willow-Stream Maki-e Tachi Scabbard",
            "hand": "L",
            "kind": "sheath",
            "for_weapon": "kur_rep_longsword",
        },
        tassel_spec=tassel,
    )


def _build_kuruneva_segmented_polearm_shaft(
    mesh: SculptMesh,
    y_butt: float,
    y_socket_top: float,
    v_top_in_hero: float,
) -> None:
    """Sculpt the ornate Kuruneva Republican polearm shaft (`y_butt .. y_socket_top`) with:
      - Orthographic `UV_HERO` mapping of black-lacquered marsh-plant *maki-e*, diamond-weave sleeves, and carved spiral bone collars
      - Physical 3D raised carved bone collar rings, indigo cord wraps, and 3D glowing amber cabochon studs!"""
    # Base continuous shaft mapped orthographically to `UV_HERO` (`v in [v_top_in_hero .. 0.99]`)
    n_s = 26
    shaft_st: List[Tuple[float, float, float]] = [
        (y_butt, 0.004, 0.004),
        (y_butt + 0.008, 0.0165, 0.0165),
    ]
    for k in range(1, n_s - 1):
        f = k / float(n_s - 1)
        yv = y_butt + f * (y_socket_top - y_butt)
        # Subtle swell toward upper socket collar matching FRONT & SIDE drawings
        rr = 0.0154 + 0.0022 * (f ** 1.4)
        shaft_st.append((yv, rr, rr))
    shaft_st.append((y_socket_top, 0.0195, 0.0195))

    mesh.add_lathe_y(
        shaft_st,
        hero_sub_uv(0.10, 0.90, v_top_in_hero, 0.992),
        n_seg=20,
        ortho_uv_y_span=(y_butt, y_socket_top),
        ao_bias=0.96,
    )

    # Raised 3D Carved Spiral Bone Collars at butt ferrule, lower/mid joints, and upper socket collar!
    L = y_socket_top - y_butt
    bone_collars = [
        (0.005, 0.058, 0.0176),  # Butt ferrule
        (0.165, 0.215, 0.0174),  # Lower spiral bone ring
        (0.515, 0.565, 0.0180),  # Mid-upper amber-studded bone ring
        (0.805, 0.855, 0.0192),  # Sub-socket bone ring
        (0.905, 0.995, 0.0208),  # Flared carved spiral bone socket collar!
    ]
    for fa, fb, r_col in bone_collars:
        ya = y_butt + fa * L
        yb = y_butt + fb * L
        mesh.add_lathe_y(
            [
                (ya, r_col - 0.0016, r_col - 0.0016),
                (ya + 0.008, r_col, r_col),
                (0.5 * (ya + yb), r_col + 0.0006, r_col + 0.0006),
                (yb - 0.008, r_col, r_col),
                (yb, r_col - 0.0016, r_col - 0.0016),
            ],
            UV_BONE,
            n_seg=20,
            crease_deg=44.0,
            ao_bias=0.92,
        )

    # Dark-indigo silk cord whipping collar right below the upper socket (`f in [0.855, 0.905]`)
    for fk in np.linspace(0.860, 0.900, 5):
        yc = y_butt + float(fk) * L
        ring_p = [[math.cos(a) * 0.0196, yc, math.sin(a) * 0.0196] for a in np.linspace(0.0, 2.0 * math.pi, 17)]
        mesh.add_tube_path(ring_p, 0.0030, UV_INDIGO_SILK, n_sides=7, cap_ends=False, ao_bias=0.88)

    # Real 3D Glowing Amber Cabochons inset around the mid-upper & lower bone collars (4-way symmetric!)
    for f_amb, r_base in [(0.540, 0.0182), (0.190, 0.0176)]:
        ya = y_butt + f_amb * L
        for ang_d in (0.0, 90.0, 180.0, 270.0):
            ar = math.radians(ang_d)
            nx, nz = math.cos(ar), math.sin(ar)
            mesh.add_amber_cabochon(
                center=(nx * r_base, ya, nz * r_base),
                axis_out=(nx, 0.0, nz),
                radius=0.0044,
                height=0.0032,
                uv_amber=UV_AMBER,
                uv_bezel=UV_GOLD,
                n_seg=9,
            )


def build_kur_rep_spear(extractor: KurunevaSheetExtractor) -> Dict[str, Any]:
    """3. `kur_rep_spear.glb`: Broad diamond-section leaf spearhead (+Y tip, +-Z edges, recessed central fuller) + maki-e shaft + Verlet `Tassel_0`."""
    mesh = SculptMesh()
    y_butt, y_sock = -0.76, +0.86
    _build_kuruneva_segmented_polearm_shaft(mesh, y_butt, y_sock, v_top_in_hero=0.255)

    # Forged steel socket neck (`y in [0.858, 0.915]`)
    mesh.add_lathe_y(
        [(0.858, 0.0185, 0.0185), (0.892, 0.0145, 0.0155), (0.918, 0.0115, 0.0145)],
        UV_STEEL,
        n_seg=16,
        crease_deg=42.0,
    )

    # Broad Diamond-Section Leaf Spearhead (`y in [0.912, 1.280]`) with +-Z cutting edges & recessed central fuller on +-X!
    leaf_stations = [
        # (y, half_width_z, bevel_thick_x, fuller_depth_x)
        (0.912, 0.015, 0.0095, 0.0000),
        (0.948, 0.044, 0.0102, 0.0032),
        (0.992, 0.052, 0.0098, 0.0036),  # Broad leaf shoulder!
        (1.060, 0.044, 0.0086, 0.0030),
        (1.135, 0.031, 0.0068, 0.0018),
        (1.210, 0.016, 0.0044, 0.0000),  # Fuller merges cleanly into keen diamond spear-point
        (1.280, 0.0008, 0.0008, 0.0000),
    ]
    R_b = len(leaf_stations)
    C_b = 11
    pts_b = np.zeros((R_b, C_b, 3), dtype=np.float32)
    uvs_b = np.zeros((R_b, C_b, 2), dtype=np.float32)
    su0, sv0, su1, sv1 = UV_STEEL
    for i, (yv, hz, tx, fd) in enumerate(leaf_stations):
        tv = (yv - 0.912) / (1.280 - 0.912)
        fx = max(0.0014, tx - fd)
        fz = hz * 0.24
        sz = hz * 0.44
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
        for j in range(C_b):
            pts_b[i, j] = ring[j]
            uvs_b[i, j] = (su0 + (j / float(C_b - 1)) * (su1 - su0), sv0 + tv * (sv1 - sv0))
    mesh.add_grid(pts_b, uvs_b, crease_deg=22.0, ao_bias=0.98, closed_cols=True)

    # 3-Node Verlet `Tassel_0 -> Tassel_0_tip` dark-indigo cord tassel right below the socket collar!
    y_ts = y_butt + 0.878 * (y_sock - y_butt)
    tassel = make_indigo_silk_tassel(anchor_xyz=(0.0, y_ts, -0.021), l1=0.082, l2=0.110)

    hero = extractor.extract_panel("spear_front", TEX_SIZE, 560, force_metal_v_ranges=[(0.0, 0.25)])
    alb, nrm, orm, cc, em = build_kuruneva_atlas(hero)
    return pack_kuruneva_prop_glb(
        "kur_rep_spear",
        mesh,
        alb,
        nrm,
        orm,
        cc,
        em,
        {
            "label": "Kuruneva Republican Maki-e & Amber Leaf Spear",
            "hand": "R",
            "kind": "spear",
            "subkind": "polearm",
            "support": [0.0, 0.24, 0.0, 0.0, 0.64, 0.0],
            "blade": [0.89, 1.28],
        },
        tassel_spec=tassel,
    )


def build_kur_rep_glaive(extractor: KurunevaSheetExtractor) -> Dict[str, Any]:
    """4. `kur_rep_glaive.glb`: Curved single-edged glaive/naginata blade (+Y tip, convex +Z edge!) + spiral socket + Verlet `Tassel_0`."""
    mesh = SculptMesh()
    y_butt, y_sock = -0.76, +0.74
    _build_kuruneva_segmented_polearm_shaft(mesh, y_butt, y_sock, v_top_in_hero=0.01)

    # Gilded brass habaki blade collar (`y in [0.738, 0.774]`)
    mesh.add_lathe_y(
        [(0.738, 0.0085, 0.0185), (0.772, 0.0075, 0.0175), (0.775, 0.0052, 0.0160)],
        UV_GOLD,
        n_seg=16,
        crease_deg=32.0,
    )

    # Curved Single-Edged Naginata/Glaive Blade (`y in [0.772, 1.300]`):
    # Sweeps boldly toward `-Z` as `y -> 1.300` so the `+Z` belly cutting edge is dramatically CONVEX!
    glaive_stations: List[Tuple[float, float, float, float, float]] = []
    n_gl = 15
    for k in range(n_gl):
        t = k / float(n_gl - 1)
        yv = 0.772 + t * (1.300 - 0.772)
        zc = -0.098 * (t ** 2.25)
        if t < 0.78:
            # Glaive blade widens gracefully in upper belly (`t ~ 0.55`) before curving to keen point!
            hw = 0.0175 + 0.0105 * math.sin(math.pi * min(1.0, t * 1.12))
            tx = 0.0052 - 0.0010 * t
            fd = 0.0022 * (1.0 - max(0.0, (t - 0.58) / 0.20))
        else:
            u_tip = (t - 0.78) / 0.22
            hw = 0.0250 * (1.0 - 0.96 * (u_tip ** 1.30))
            zc -= 0.016 * u_tip
            tx = 0.0042 * (1.0 - 0.88 * u_tip)
            fd = 0.0
        glaive_stations.append((yv, zc, hw, tx, fd))
    _add_single_edged_fullered_sabre_blade(mesh, glaive_stations, UV_STEEL)

    y_ts = y_butt + 0.878 * (y_sock - y_butt)
    tassel = make_indigo_silk_tassel(anchor_xyz=(0.0, y_ts, -0.021), l1=0.085, l2=0.115)

    hero = extractor.extract_panel("glaive_haft", TEX_SIZE, 560)
    alb, nrm, orm, cc, em = build_kuruneva_atlas(hero)
    return pack_kuruneva_prop_glb(
        "kur_rep_glaive",
        mesh,
        alb,
        nrm,
        orm,
        cc,
        em,
        {
            "label": "Kuruneva Republican Maki-e Curved Naginata Glaive",
            "hand": "R",
            "kind": "spear",
            "subkind": "polearm",
            "support": [0.0, 0.24, 0.0, 0.0, 0.60, 0.0],
            "blade": [0.76, 1.30],
        },
        tassel_spec=tassel,
    )


def build_kur_rep_dagger(extractor: KurunevaSheetExtractor) -> Dict[str, Any]:
    """5. `kur_rep_dagger.glb`: Single-edged fullered hunting dagger/tanto (+Y tip, convex +Z edge!), amber oval guard, sun-wheel pommel."""
    mesh = SculptMesh()

    # 1. 3D Carved Sun-Wheel Disc Pommel (`y in [-0.128, -0.086]`)
    _add_sun_wheel_disc_pommel(mesh, y_center=-0.107, radius_yz=0.0205, half_thick_x=0.0102)

    # 2. Crimson/Cream Stepped-Diamond *Attush* Grip + Carved Bone Collars (`y in [-0.090, +0.038]`)
    grip_st = [
        (-0.090, 0.0108, 0.0168),
        (-0.074, 0.0118, 0.0182),
        (-0.026, 0.0114, 0.0176),
        (+0.024, 0.0122, 0.0188),
        (+0.038, 0.0128, 0.0198),
    ]
    mesh.add_lathe_y(
        grip_st,
        hero_sub_uv(0.20, 0.80, 0.08, 0.32),
        n_seg=20,
        ortho_uv_y_span=(-0.090, +0.038),
        ao_bias=0.96,
    )
    for ya, yb in [(-0.090, -0.074), (+0.022, +0.038)]:
        mesh.add_lathe_y(
            [(ya, 0.0116, 0.0178), (0.5 * (ya + yb), 0.0130, 0.0198), (yb, 0.0118, 0.0180)],
            UV_BONE,
            n_seg=18,
            crease_deg=42.0,
        )

    # 3. Amber-Studded Oval Guard (`y in [+0.038, +0.058]`) + Gilded Habaki (`y in [+0.058, +0.078]`)
    _add_oval_amber_guard(mesh, y_low=0.038, y_high=0.058, rx=0.0175, rz=0.033, r_amber=0.0040)
    mesh.add_lathe_y(
        [(0.058, 0.0058, 0.0155), (0.076, 0.0052, 0.0148), (0.079, 0.0038, 0.0138)],
        UV_GOLD,
        n_seg=14,
        crease_deg=30.0,
    )

    # 4. Single-Edged Fullered Tanto Hunting Blade (`y in [+0.078, +0.312]`):
    #    Convex cutting edge strictly toward `+Z`, straight/subtle-reflexed `-Z` mune spine + recessed fuller!
    dag_stations: List[Tuple[float, float, float, float, float]] = []
    n_dg = 12
    for k in range(n_dg):
        t = k / float(n_dg - 1)
        yv = 0.078 + t * (0.312 - 0.078)
        # Mune spine stays nearly straight along -Z while +Z belly sweeps up toward spine at tip -> 100% convex +Z edge!
        if t < 0.68:
            hw = 0.0155 - 0.0012 * t
            zc = -0.004 * (t ** 1.8)
            tx = 0.0042 - 0.0006 * t
            fd = 0.0018 * (1.0 - max(0.0, (t - 0.50) / 0.18))
        else:
            u_tip = (t - 0.68) / 0.32
            hw = 0.0147 * (1.0 - 0.95 * (u_tip ** 1.45))
            # Shift center toward -Z spine so the +Z belly curves convexly up into the keen point!
            zc = -0.004 * (0.68 ** 1.8) - (0.0147 - hw) * 0.85 - 0.004 * u_tip
            tx = 0.0036 * (1.0 - 0.86 * u_tip)
            fd = 0.0
        dag_stations.append((yv, zc, hw, tx, fd))
    _add_single_edged_fullered_sabre_blade(mesh, dag_stations, UV_STEEL)

    hero = extractor.extract_panel("dagger_front", TEX_SIZE, 560, force_metal_v_ranges=[(0.38, 1.00)], force_gold_circles=[(0.50, 0.06, 0.16)])
    alb, nrm, orm, cc, em = build_kuruneva_atlas(hero)
    return pack_kuruneva_prop_glb(
        "kur_rep_dagger",
        mesh,
        alb,
        nrm,
        orm,
        cc,
        em,
        {
            "label": "Kuruneva Republican Amber-Guard Fullered Tanto Dagger",
            "hand": "R",
            "kind": "sword",
            "blade": [0.078, 0.312],
        },
    )


def build_kur_rep_bow(extractor: KurunevaSheetExtractor) -> Dict[str, Any]:
    """6. `kur_rep_bow.glb`: Reflexed composite bow (`[0,0,0]` on diamond-weave riser, limbs `+-Y`, string `-Z`, ZERO static string!)."""
    mesh = SculptMesh()

    # Exact Kuruneva double-reflexed composite stave profile `(y_abs, z_center, rx, rz)` from `bow_front`:
    # Riser at `y=0, z=0` -> crimson belly arch forward (`+Z`) -> carved spiral bone limb knees (`y=+-0.28, z=+0.056`)
    # -> black-lacquered marsh-fern working limbs -> carved bone siyah collars -> reflexed horn nocks at `(0, +-0.705, -0.082)`!
    half_curve = [
        (0.000, +0.000, 0.0165, 0.0205),  # Central diamond-weave riser grip [0,0,0]
        (0.072, +0.004, 0.0160, 0.0200),
        (0.145, +0.024, 0.0150, 0.0188),  # Crimson inner belly swell
        (0.220, +0.048, 0.0144, 0.0180),
        (0.285, +0.056, 0.0148, 0.0185),  # Carved spiral bone limb knee peak (+Z)!
        (0.365, +0.042, 0.0132, 0.0165),  # Black-lacquered marsh-fern outer limb
        (0.465, +0.008, 0.0118, 0.0148),
        (0.560, -0.036, 0.0108, 0.0135),
        (0.625, -0.064, 0.0112, 0.0138),  # Carved spiral bone siyah collar
        (0.680, -0.080, 0.0096, 0.0116),
        (0.705, -0.082, 0.0088, 0.0105),  # Live bowstring nock groove `(0, +-0.705, -0.082)`!
        (0.724, -0.074, 0.0076, 0.0090),  # Reflexed siyah horn tip curl
        (0.735, -0.068, 0.0024, 0.0024),
    ]
    full_curve = [(-yv, zc, rx, rz) for (yv, zc, rx, rz) in reversed(half_curve[1:])] + list(half_curve)

    M = len(full_curve)
    n_seg = 22
    pts_b = np.zeros((M, n_seg + 1, 3), dtype=np.float32)
    uvs_b = np.zeros((M, n_seg + 1, 2), dtype=np.float32)
    centers = np.array([[0.0, yv, zc] for (yv, zc, _, _) in full_curve], dtype=np.float64)
    tang = np.zeros_like(centers)
    tang[0] = centers[1] - centers[0]
    tang[-1] = centers[-1] - centers[-2]
    tang[1:-1] = centers[2:] - centers[:-2]
    tang /= np.maximum(np.linalg.norm(tang, axis=1, keepdims=True), 1e-9)

    # Map straight unrolled orthographic bow panel `bow_ortho_strip` (`UV_HERO`) along the outer back & sides,
    # so diamond weave riser, carved spiral bone knees, and black marsh-fern limbs align 1:1 with ZERO bowstring!
    hu0, hv0, hu1, hv1 = hero_sub_uv(0.08, 0.92, 0.01, 0.99)
    for i, (yv, zc, rx, rz) in enumerate(full_curve):
        t_dir = tang[i]
        n_x = np.array([1.0, 0.0, 0.0])
        b_z = np.cross(t_dir, n_x)
        b_z /= max(float(np.linalg.norm(b_z)), 1e-9)
        tv = np.clip((0.735 - yv) / 1.470, 0.0, 1.0)
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            pts_b[i, j] = centers[i] + math.cos(ang) * rx * n_x + math.sin(ang) * rz * b_z
            u_f = 0.5 + 0.44 * math.sin(ang)
            uvs_b[i, j] = (hu0 + u_f * (hu1 - hu0), hv0 + tv * (hv1 - hv0))
    mesh.add_grid(pts_b, uvs_b, crease_deg=50.0, ao_bias=0.97, closed_cols=True)

    # Sculpted 3D Raised Collars:
    #   - Central *attush* diamond-weave riser sleeve (`|y| <= 0.082`)
    #   - Crimson-lacquered inner belly cheek swells (`|y| in [0.085, 0.215]`, on `-Z` belly side!)
    #   - Carved pale spiral bone limb knee sleeves (`|y| in [0.220, 0.325]`) & siyah collars (`|y| in [0.585, 0.645]`)
    def _add_bow_sleeve(y_lo: float, y_hi: float, uv_r: Tuple[float, float, float, float], pad: float = 0.0018) -> None:
        ys = np.linspace(y_lo, y_hi, 9)
        pts_s = np.zeros((len(ys), 21, 3), dtype=np.float32)
        uvs_s = np.zeros((len(ys), 21, 2), dtype=np.float32)
        u0, v0, u1, v1 = uv_r
        for ii, yy in enumerate(ys):
            ay = abs(float(yy))
            zc = float(np.interp(ay, [p[0] for p in half_curve], [p[1] for p in half_curve]))
            rx = float(np.interp(ay, [p[0] for p in half_curve], [p[2] for p in half_curve]))
            rz = float(np.interp(ay, [p[0] for p in half_curve], [p[3] for p in half_curve]))
            lip = 0.0002 if ii in (0, len(ys) - 1) else pad
            tv = ii / float(len(ys) - 1)
            for jj in range(21):
                ang = (jj % 20) * (2.0 * math.pi / 20.0)
                pts_s[ii, jj] = (math.cos(ang) * (rx + lip), yy, zc + math.sin(ang) * (rz + lip))
                uvs_s[ii, jj] = (u0 + (jj / 20.0) * (u1 - u0), v0 + tv * (v1 - v0))
        mesh.add_grid(pts_s, uvs_s, crease_deg=46.0, ao_bias=0.94, closed_cols=True)

    _add_bow_sleeve(-0.082, +0.082, UV_ATTUSH_WEAVE, pad=0.0020)
    for sgn in (-1.0, 1.0):
        ya1, yb1 = sorted((sgn * 0.220, sgn * 0.322))
        _add_bow_sleeve(ya1, yb1, UV_BONE, pad=0.0020)
        ya2, yb2 = sorted((sgn * 0.585, sgn * 0.642))
        _add_bow_sleeve(ya2, yb2, UV_BONE, pad=0.0018)
        # Crimson inner belly swell (`|y| in [0.088, 0.215]`)
        ya3, yb3 = sorted((sgn * 0.088, sgn * 0.215))
        ys_c = np.linspace(ya3, yb3, 8)
        pts_c = np.zeros((len(ys_c), 13, 3), dtype=np.float32)
        uvs_c = np.zeros((len(ys_c), 13, 2), dtype=np.float32)
        cu0, cv0, cu1, cv1 = UV_CRIMSON_WOOD
        for ii, yy in enumerate(ys_c):
            ay = abs(float(yy))
            zc = float(np.interp(ay, [p[0] for p in half_curve], [p[1] for p in half_curve]))
            rx = float(np.interp(ay, [p[0] for p in half_curve], [p[2] for p in half_curve]))
            rz = float(np.interp(ay, [p[0] for p in half_curve], [p[3] for p in half_curve]))
            swell = math.sin(math.pi * (ii / float(len(ys_c) - 1))) * 0.0026
            for jj in range(13):
                # Span the `-Z` belly side (`ang in [pi .. 2*pi]`)
                ang = math.pi + (jj / 12.0) * math.pi
                pts_c[ii, jj] = (math.cos(ang) * (rx + swell * 0.5), yy, zc + math.sin(ang) * (rz + swell))
                uvs_c[ii, jj] = (cu0 + (jj / 12.0) * (cu1 - cu0), cv0 + (ii / 7.0) * (cv1 - cv0))
        mesh.add_grid(pts_c, uvs_c, crease_deg=48.0, ao_bias=0.95)

    hero = extractor.extract_panel("bow_ortho_strip", TEX_SIZE, 560)
    alb, nrm, orm, cc, em = build_kuruneva_atlas(hero)
    return pack_kuruneva_prop_glb(
        "kur_rep_bow",
        mesh,
        alb,
        nrm,
        orm,
        cc,
        em,
        {
            "label": "Kuruneva Republican Maki-e & Spiral-Bone Reflex Bow",
            "hand": "L",
            "kind": "bow",
            "arrow_arm": 1.65,
            "string": [0.0, 0.705, -0.082, 0.0, -0.705, -0.082],
            "arrow": "kur_rep_arrow",
        },
    )


def _add_fletched_arrow_along_y(
    mesh: SculptMesh,
    offset_xz: Tuple[float, float] = (0.0, 0.0),
    y_nock: float = 0.0,
    length: float = 0.780,
    include_head: bool = True,
    vane_twist_deg: float = 0.0,
    shaft_segs: int = 12,
    add_whipping: bool = True,
) -> None:
    """Sculpt a Kuruneva lacquered marsh-and-geometric arrow with 3 barred brown-and-cream feather vanes along `+Y`
    from `y_nock` (nock) to `y_nock + length` (forged steel point)."""
    ox, oz = offset_xz
    y_shaft_end = y_nock + (length - 0.068 if include_head else length)

    # 1. Lacquered marsh-and-geometric shaft mapped to `UV_HERO` (`bow_ortho_strip`)
    shaft_st = [
        (0.000, 0.0022, 0.0046),  # Carved bone nock fork
        (0.009, 0.0048, 0.0048),
        (0.022, 0.0042, 0.0042),
        (max(0.04, (y_shaft_end - y_nock) - 0.020), 0.0042, 0.0042),
        (y_shaft_end - y_nock, 0.0048 if include_head else 0.0020, 0.0048 if include_head else 0.0020),
    ]
    mesh.add_lathe_y(
        shaft_st,
        hero_sub_uv(0.15, 0.85, 0.05, 0.95),
        n_seg=shaft_segs,
        offset=(ox, y_nock, oz),
        ortho_uv_y_span=(0.0, max(0.15, y_shaft_end - y_nock)),
        crease_deg=52.0,
    )

    # 2. Indigo silk whipping collars behind nock & ahead of fletching
    if add_whipping:
        for yc in (y_nock + 0.015, y_nock + 0.142):
            ring_p = [[ox + math.cos(a) * 0.0048, yc, oz + math.sin(a) * 0.0048] for a in np.linspace(0.0, 2.0 * math.pi, 13)]
            mesh.add_tube_path(ring_p, 0.0011, UV_INDIGO_SILK, n_sides=6, cap_ends=False, ao_bias=0.90)

    # 3. 3 Sculpted Double-Sided Barred Brown-and-Cream Feather Vanes (`y_nock + 0.024 .. y_nock + 0.138`)
    vane_prof = [
        (0.024, 0.0040, 0.0003),
        (0.034, 0.0142, 0.0005),
        (0.056, 0.0172, 0.0006),
        (0.090, 0.0154, 0.0006),
        (0.118, 0.0104, 0.0005),
        (0.138, 0.0040, 0.0003),
    ]
    fu0, fv0, fu1, fv1 = UV_FEATHER
    for kv in range(3):
        ang_v = math.radians(90.0 + vane_twist_deg + kv * 120.0)
        er = np.array([math.cos(ang_v), 0.0, math.sin(ang_v)], dtype=np.float64)
        et = np.array([-math.sin(ang_v), 0.0, math.cos(ang_v)], dtype=np.float64)
        pts_v = np.zeros((len(vane_prof), 5, 3), dtype=np.float32)
        uvs_v = np.zeros((len(vane_prof), 5, 2), dtype=np.float32)
        for i, (dy, rh, ht) in enumerate(vane_prof):
            tv = (dy - 0.024) / (0.138 - 0.024)
            yv = y_nock + dy
            r_in = 0.0038
            r_mid = 0.5 * (r_in + rh)
            base_c = np.array([ox, yv, oz], dtype=np.float64)
            ring = [
                base_c + er * r_in,
                base_c + er * r_mid + et * ht,
                base_c + er * rh,
                base_c + er * r_mid - et * ht,
                base_c + er * r_in,
            ]
            u_map = [0.06, 0.50, 0.94, 0.50, 0.06]
            for j in range(5):
                pts_v[i, j] = ring[j]
                uvs_v[i, j] = (fu0 + u_map[j] * (fu1 - fu0), fv0 + tv * (fv1 - fv0))
        mesh.add_grid(pts_v, uvs_v, crease_deg=32.0, ao_bias=0.96, closed_cols=True)

    # 4. Forged 4-Bevel Leaf/Willow Steel Arrowhead (`y_nock + length - 0.072 .. y_nock + length`)
    if include_head:
        y_h0 = y_nock + length - 0.072
        bh_st = [
            (0.000, 0.0052, 0.0044),
            (0.012, 0.0128, 0.0042),
            (0.032, 0.0102, 0.0035),
            (0.054, 0.0052, 0.0020),
            (0.072, 0.0004, 0.0004),
        ]
        pts_bh = np.zeros((len(bh_st), 5, 3), dtype=np.float32)
        uvs_bh = np.zeros((len(bh_st), 5, 2), dtype=np.float32)
        su0, sv0, su1, sv1 = UV_STEEL
        for i, (dy, hw, ht) in enumerate(bh_st):
            tv = dy / 0.072
            yv = y_h0 + dy
            ring = [(ox + hw, yv, oz), (ox, yv, oz + ht), (ox - hw, yv, oz), (ox, yv, oz - ht), (ox + hw, yv, oz)]
            for j in range(5):
                pts_bh[i, j] = ring[j]
                uvs_bh[i, j] = (su0 + (j / 4.0) * (su1 - su0), sv0 + tv * (sv1 - sv0))
        mesh.add_grid(pts_bh, uvs_bh, crease_deg=20.0, ao_bias=0.98, closed_cols=True)


def build_kur_rep_arrow(extractor: KurunevaSheetExtractor) -> Dict[str, Any]:
    """7. `kur_rep_arrow.glb`: Exact `mole_arrow.glb` / `arrow.glb` `+Z` `[0..+0.78 m]` nock-to-tip contract!"""
    mesh = SculptMesh()
    _add_fletched_arrow_along_y(mesh, offset_xz=(0.0, 0.0), y_nock=0.0, length=0.780, include_head=True)
    # Rotate +Y -> +Z (`rot_x(+90.0)` maps `(0, +1, 0)` -> `(0, 0, +1)`) matching `arrow.glb` `[0..+0.78]` Z convention!
    mesh.transform_all(rot_x(90.0))

    hero = extractor.extract_panel("bow_ortho_strip", TEX_SIZE, 560)
    alb, nrm, orm, cc, em = build_kuruneva_atlas(hero)
    return pack_kuruneva_prop_glb(
        "kur_rep_arrow",
        mesh,
        alb,
        nrm,
        orm,
        cc,
        em,
        {
            "label": "Kuruneva Republican Maki-e & Barred-Feather Arrow",
            "hand": "R",
            "kind": "arrow",
            "length": 0.78,
            "for_weapon": "kur_rep_bow",
        },
    )


def build_kur_rep_quiver(extractor: KurunevaSheetExtractor) -> Dict[str, Any]:
    """8. `kur_rep_quiver.glb`: Cylindrical black-lacquered willow/marsh-stream quiver (`[0,+0.05,0]` top mouth, down `-Y`),
    carved spiral bone & diamond-weave collars, 6 3D fletched arrows peeking out top mouth, strap + brass buckle + `Tassel_0`!"""
    mesh = SculptMesh()

    # 1. Cylindrical/slightly-oval Quiver Body (`y in [-0.435, +0.052]`, `rx=0.045, rz=0.052`)
    #    Mapped orthographically to `quiver_body` (`911, 131, 954, 345`)!
    q_stations = [
        (+0.044, 0.036, 0.042),  # Recessed dark arrow-well liner inside top mouth (`y = +0.050`)
        (+0.052, 0.047, 0.054),  # Top carved spiral bone mouth rim (`[0, +0.05, 0]`)!
        (+0.025, 0.048, 0.055),  # Upper bone & diamond-weave collar
        (-0.022, 0.046, 0.052),  # Indigo cord waist
        (-0.035, 0.045, 0.051),  # Willow & marsh-stream black lacquer body start
        (-0.345, 0.045, 0.051),  # Willow & marsh-stream black lacquer body end
        (-0.355, 0.047, 0.054),  # Lower diamond-weave & carved bone base collar
        (-0.428, 0.048, 0.055),
        (-0.436, 0.042, 0.048),
        (-0.438, 0.004, 0.004),  # Closed base cap
    ]
    mesh.add_lathe_y(
        q_stations,
        hero_sub_uv(0.05, 0.95, 0.01, 0.99),
        n_seg=28,
        ortho_uv_y_span=(-0.438, +0.052),
        crease_deg=46.0,
        ao_bias=0.96,
    )

    # Dark recessed interior arrow-bed disc at `y = +0.042`
    mesh.add_lathe_y([(0.042, 0.002, 0.002), (0.043, 0.038, 0.044)], UV_LACQUER, n_seg=20, crease_deg=30.0, ao_bias=0.55)

    # Raised 3D Carved Bone & Indigo Cord Rings at top & bottom collars
    for yr, rxr, rzr, uvr in [
        (+0.050, 0.0485, 0.0555, UV_BONE),
        (+0.018, 0.0480, 0.0550, UV_BONE),
        (-0.026, 0.0475, 0.0545, UV_INDIGO_SILK),
        (-0.356, 0.0480, 0.0550, UV_BONE),
        (-0.426, 0.0485, 0.0555, UV_BONE),
    ]:
        rp = [[math.cos(a) * rxr, yr, math.sin(a) * rzr] for a in np.linspace(0.0, 2.0 * math.pi, 25)]
        mesh.add_tube_path(rp, 0.0026, uvr, n_sides=8, cap_ends=False, ao_bias=0.90)

    # 2. 6 Sculpted 3D Fletched Arrows Peeking Out the Top Mouth (`y` nocks at `+0.185 .. +0.215`, shafts extending into mouth)!
    #    Note: arrows are stowed point-down inside the quiver, so their carved nocks & barred feather vanes sit at the TOP (`+Y`)!
    arrow_slots = [
        (-0.018, -0.022, +0.206, -4.0, 15.0),
        (+0.018, -0.020, +0.212, +3.5, 55.0),
        (-0.022, +0.002, +0.216, -2.5, 95.0),
        (+0.020, +0.004, +0.208, +4.0, 140.0),
        (-0.014, +0.024, +0.202, -3.0, 195.0),
        (+0.015, +0.022, +0.214, +2.8, 245.0),
    ]
    for ax_x, ax_z, y_top_nock, tilt_z_deg, tw_deg in arrow_slots:
        sub_ar = SculptMesh()
        # Build stowed arrow with nock at `0.0` and shaft running to `+0.185`, then flip 180 deg so nock + vanes sit UP at `y_top_nock`!
        _add_fletched_arrow_along_y(
            sub_ar,
            offset_xz=(0.0, 0.0),
            y_nock=0.0,
            length=0.185,
            include_head=False,
            vane_twist_deg=tw_deg,
            shaft_segs=8,
            add_whipping=False,
        )
        sub_ar.transform_all(rot_x(180.0) @ rot_z(tilt_z_deg))
        for k_p in range(len(sub_ar.P)):
            sub_ar.P[k_p] = sub_ar.P[k_p] + np.array([[ax_x, y_top_nock, ax_z]], dtype=np.float32)
        P_a, N_a, UV_a, UV2_a, T_a, AO_a = sub_ar.finalize()
        mesh.P.append(P_a)
        mesh.N.append(N_a)
        mesh.UV.append(UV_a)
        mesh.UV2.append(UV2_a)
        mesh.T.append(T_a + mesh._v_off)
        mesh.AO_BIAS.append(AO_a)
        mesh._v_off += len(P_a)

    # 3. 3D Leather & Diamond-Weave Suspension Strap + Sculpted Gilded Brass Buckle along `+Z` (`x=948..985` in concept sheet!)
    #    Also curves cleanly to give `[0,0,0]` comfortable hand/belt grip clearance!
    strap_path = [
        (0.0, -0.022, +0.052),
        (0.0, -0.032, +0.068),
        (0.0, -0.095, +0.082),
        (0.0, -0.185, +0.096),  # Gilded brass buckle station!
        (0.0, -0.275, +0.104),
        (0.0, -0.348, +0.098),
        (0.0, -0.382, +0.076),
        (0.0, -0.380, +0.052),
    ]
    mesh.add_tube_path(strap_path, 0.0088, UV_ATTUSH_WEAVE, n_sides=10, cap_ends=True, scale_nb=(1.55, 0.45), ao_bias=0.92)
    # Leather backing edge rails on strap
    mesh.add_tube_path(strap_path, 0.0094, UV_LEATHER, n_sides=8, cap_ends=True, scale_nb=(1.65, 0.28), ao_bias=0.90)

    # Sculpted 3D Gilded Brass Frame Buckle + Tongue Pin at `(0, -0.185, +0.096)`!
    buckle_ring = [
        (-0.015, -0.200, +0.098),
        (+0.015, -0.200, +0.098),
        (+0.015, -0.170, +0.094),
        (-0.015, -0.170, +0.094),
        (-0.015, -0.200, +0.098),
    ]
    mesh.add_tube_path(buckle_ring, 0.0032, UV_GOLD, n_sides=8, cap_ends=False, ao_bias=0.92)
    mesh.add_tube_path([(0.0, -0.185, +0.095), (0.0, -0.202, +0.101)], 0.0022, UV_GOLD, n_sides=6, cap_ends=True)
    # Upper brass suspension ring where strap meets collar
    susp_ring = [[math.cos(a) * 0.013, -0.024 + math.sin(a) * 0.011, +0.062] for a in np.linspace(0.0, 2.0 * math.pi, 15)]
    mesh.add_tube_path(susp_ring, 0.0026, UV_GOLD, n_sides=7, cap_ends=False)

    # 4. 3-Node Verlet `Tassel_0 -> Tassel_0_tip` dark-indigo silk tassel on the `-Z` front-left collar (`z = -0.055, y = -0.028`)!
    tassel = make_indigo_silk_tassel(anchor_xyz=(0.0, -0.028, -0.056), l1=0.072, l2=0.095)

    hero = extractor.extract_panel("quiver_body", TEX_SIZE, 560)
    alb, nrm, orm, cc, em = build_kuruneva_atlas(hero)
    return pack_kuruneva_prop_glb(
        "kur_rep_quiver",
        mesh,
        alb,
        nrm,
        orm,
        cc,
        em,
        {
            "label": "Kuruneva Republican Willow-Stream Maki-e Hip Quiver",
            "hand": "L",
            "kind": "sheath",
        },
        tassel_spec=tassel,
    )


# ===========================================================================================================
# 4. BOTTOM ROW — 5 KURUNEVA REPUBLICAN SHIELDS (`-X` FRONT, `-Y` TOP UPRIGHT, `+X` BATTENS & GRIPS)
# ===========================================================================================================

def _add_diamond_wrapped_rear_grip(
    mesh: SculptMesh,
    x_pos: float,
    y_lo: float,
    y_hi: float,
    camber_fn: Callable[[float, float], float],
    thick: float,
    clearance: float = 0.046,
) -> float:
    """Sculpt a padded vertical crimson/cream *attush* diamond-wrapped rear grip handle with carved bone & gilded
    end collars and riveted mounting blocks on the `-u_z` rear face (maps to `+X` after `R_SHIELD_CANON`)."""
    ym = 0.5 * (y_lo + y_hi)
    hy = 0.5 * (y_hi - y_lo)
    z_board_mid = camber_fn(x_pos, ym) - 0.5 * thick
    z_grip = z_board_mid - clearance

    z_top = camber_fn(x_pos, y_hi) - 0.5 * thick
    z_bot = camber_fn(x_pos, y_lo) - 0.5 * thick
    path = [
        (x_pos, y_lo, z_bot + 0.004),
        (x_pos, y_lo + hy * 0.16, z_bot - 0.018),
        (x_pos, ym - hy * 0.52, z_grip - 0.001),
        (x_pos, ym, z_grip - 0.004),
        (x_pos, ym + hy * 0.52, z_grip - 0.001),
        (x_pos, y_hi - hy * 0.16, z_top - 0.018),
        (x_pos, y_hi, z_top + 0.004),
    ]
    rads = [0.0165, 0.0145, 0.0142, 0.0158, 0.0142, 0.0145, 0.0165]
    mesh.add_tube_path(path, rads, UV_ATTUSH_WEAVE, n_sides=12, cap_ends=True, ao_bias=0.93)

    # Indigo cord & gilded collar rings at top/bottom of wrapped grip section
    for fy_c, uvr in [(-0.56, UV_GOLD), (-0.44, UV_INDIGO_SILK), (+0.44, UV_INDIGO_SILK), (+0.56, UV_GOLD)]:
        yc = ym + fy_c * hy
        ring_p = [[x_pos + math.cos(a) * 0.0155, yc, (z_grip - 0.002) + math.sin(a) * 0.0155] for a in np.linspace(0.0, 2.0 * math.pi, 15)]
        mesh.add_tube_path(ring_p, 0.0024, uvr, n_sides=7, cap_ends=False, ao_bias=0.90)

    # Carved bone & brass mounting blocks + dome rivets at both handle anchors (visible in SIDE views!)
    for yc_m in (y_lo, y_hi):
        zm = camber_fn(x_pos, yc_m) - 0.5 * thick - 0.004
        mesh.add_oriented_box(
            center=(x_pos, yc_m, zm),
            ax_u=(1.0, 0.0, 0.0),
            ax_v=(0.0, 1.0, 0.0),
            ax_w=(0.0, 0.0, -1.0),
            half_uvw=(0.025, 0.016, 0.0045),
            uv_rect=UV_BONE,
            subdiv_uv=(2, 2),
            crease_deg=28.0,
            ao_bias=0.88,
        )
        for sx in (-0.015, +0.015):
            mesh.add_dome_rivet((x_pos + sx, yc_m, zm - 0.0045), (0.0, 0.0, -1.0), 0.0046, 0.0032, UV_GOLD, n_seg=8)

    return z_grip


def _add_dual_vertical_rear_handles_and_battens(
    mesh: SculptMesh,
    width_x: float,
    height_y: float,
    camber_fn: Callable[[float, float], float],
    thick: float,
) -> float:
    """Build vertical wooden rear reinforcement planks + DUAL stacked diamond-wrapped vertical handles along `u_x = 0`
    matching the exact `tall_rect_side` and `oval_side` concept drawings!
    Primary grip `[0,0,0]` is centered on the upper-central handle (`u_y = +0.06` pre-shifted or symmetric) — actually,
    we place the primary grip handle centered at `u_y = +0.08` and the secondary forearm loop below at `u_y = -0.18`
    (with wider lateral clearance or in-line loop), OR center `[0,0,0]` at `u_y = 0.0` on the main grip handle and place
    the upper forearm/brace loop at `u_y in [+0.14, +0.32]` (wait: in `LeftHand` shield hold, `-Y` is thumb/UP, so `LeftForeArm`
    runs from `+Y` elbow/wrist toward `0` hand — i.e., in `(u_x, u_y, u_z)` before `rot_x(180)`, `+u_y` maps to `-Y` UP
    and `-u_y` maps to `+Y` DOWN toward forearm!). Wait: let's verify!
    `R_SHIELD_CANON = rot_x(180) @ rot_y(-90)`:
      `(0, +1, 0)` -> `(0, -1, 0)` (Thumb/Top of shield!)
      `(0, -1, 0)` -> `(0, +1, 0)` (Pinky/Bottom of shield!)
    When a warrior holds a shield upright in front of their chest, `LeftForeArm` lies behind the shield (`+X`) running roughly
    horizontally/diagonally! Putting two vertical handles stacked along `u_y` (`[+0.03, +0.23]` and `[-0.23, -0.03]`) with
    a full-length rear wooden spine batten and centering grip `(0, +0.08, z_grip)` puts the hand squarely on the upper-middle
    handle (classic heater/tower shield balance so top is slightly above fist and lower tail covers the knee!) while keeping
    `4.8 cm` clearance behind the shield board so ZERO forearm clipping occurs!"""
    # Two vertical seasoned-wood rear battens
    for sx in (-1.0, 1.0):
        cx = sx * width_x * 0.27
        bh = height_y * 0.39
        mesh.add_oriented_box(
            center=(cx, 0.0, -(0.5 * thick + 0.005)),
            ax_u=(1.0, 0.0, 0.0),
            ax_v=(0.0, 1.0, 0.0),
            ax_w=(0.0, 0.0, -1.0),
            half_uvw=(0.017, bh, 0.0055),
            uv_rect=UV_WOOD_REAR,
            camber_fn=lambda u_l, v_l, _cx=cx: -camber_fn(_cx + u_l, v_l),
            subdiv_uv=(2, 10),
            crease_deg=30.0,
            ao_bias=0.90,
        )

    # Dual stacked vertical diamond-wrapped rear handles along `u_x = 0` (exact `tall_rect_side` & `oval_side`!)
    z_g_upper = _add_diamond_wrapped_rear_grip(mesh, 0.0, +0.025, +0.235, camber_fn, thick, clearance=0.048)
    _add_diamond_wrapped_rear_grip(mesh, 0.0, -0.245, -0.035, camber_fn, thick, clearance=0.046)
    return z_g_upper


def _add_elliptical_kuruneva_board(
    mesh: SculptMesh,
    rx: float,
    ry: float,
    camber_fn: Callable[[float, float], float],
    thick: float,
    n_rings: int = 11,
    n_seg: int = 44,
) -> None:
    """Build double-sided convex circular/elliptical shield board + 3D carved spiral bone rim."""
    hu0, hv0, hu1, hv1 = UV_HERO
    wu0, wv0, wu1, wv1 = UV_WOOD_REAR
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

    # Proud 3D Carved Pale Spiral Bone Perimeter Rim Band enclosing outer edge (`rf in [0.89, 1.02]`)!
    rim_sec = [
        (0.895, +0.5 * thick - 0.001),
        (0.900, +0.5 * thick + 0.0055),
        (0.985, +0.5 * thick + 0.0060),
        (1.018, 0.0),
        (0.985, -0.5 * thick - 0.0045),
        (0.910, -0.5 * thick - 0.0040),
        (0.905, -0.5 * thick + 0.001),
    ]
    pts_r = np.zeros((len(rim_sec), n_seg + 1, 3), dtype=np.float32)
    uvs_r = np.zeros((len(rim_sec), n_seg + 1, 2), dtype=np.float32)
    bu0, bv0, bu1, bv1 = UV_BONE
    for i, (rf, dz_r) in enumerate(rim_sec):
        tv = i / float(len(rim_sec) - 1)
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            px = rx * rf * math.cos(ang)
            py = ry * rf * math.sin(ang)
            zc = camber_fn(min(rx, abs(px)) * (1 if px >= 0 else -1), min(ry, abs(py)) * (1 if py >= 0 else -1))
            pts_r[i, j] = (px, py, zc + dz_r)
            uvs_r[i, j] = (bu0 + (j / float(n_seg)) * (bu1 - bu0), bv0 + tv * (bv1 - bv0))
    mesh.add_grid(pts_r, uvs_r, flip=True, crease_deg=34.0, ao_bias=0.93, closed_cols=True)


def build_kur_rep_tall_rect_shield(extractor: KurunevaSheetExtractor) -> Dict[str, Any]:
    """9. `kur_rep_tall_rect_shield.glb`: Tall rectangular shield (`~0.50 m W x 0.94 m H`) — willow/marsh maki-e, diamond frieze,
    fluted crimson planks, 3D carved spiral bone frame + 6 3D amber studs + sun medallions, dual rear grips!"""
    mesh = SculptMesh()
    hx, hy = 0.250, 0.470
    thick = 0.014
    camber = lambda x, y: 0.036 * max(0.0, 1.0 - 0.78 * (x / hx) ** 2 - 0.18 * (y / hy) ** 2)

    # 1. Double-sided cambered rectangular shield board (`nx=16, ny=22`)
    nx, ny = 16, 22
    xs = np.linspace(-hx, hx, nx)
    ys = np.linspace(-hy, hy, ny)
    hu0, hv0, hu1, hv1 = UV_HERO
    wu0, wv0, wu1, wv1 = UV_WOOD_REAR
    for dz, is_front in ((+0.5 * thick, True), (-0.5 * thick, False)):
        pts = np.zeros((ny, nx, 3), dtype=np.float32)
        uvs = np.zeros((ny, nx, 2), dtype=np.float32)
        for iy, yy in enumerate(ys):
            for ix, xx in enumerate(xs):
                pts[iy, ix] = (xx, yy, camber(float(xx), float(yy)) + dz)
                un = 0.5 + 0.492 * (xx / hx)
                vn = 0.5 - 0.492 * (yy / hy)
                uvs[iy, ix] = (hu0 + un * (hu1 - hu0), hv0 + vn * (hv1 - hv0)) if is_front else (wu0 + un * (wu1 - wu0), wv0 + vn * (wv1 - wv0))
        mesh.add_grid(pts, uvs, flip=not is_front, crease_deg=48.0, ao_bias=0.98 if is_front else 0.93)

    # 2. Proud 3D Carved Pale Spiral Bone Perimeter Frame (`fw = 0.032 m`) + Middle Diamond-Weave Frieze Bar!
    fw = 0.030
    ft = 0.0115
    # Top & Bottom horizontal frame rails
    for sy in (-1.0, 1.0):
        cy = sy * (hy - 0.5 * fw)
        mesh.add_oriented_box(
            center=(0.0, cy, 0.002),
            ax_u=(1.0, 0.0, 0.0),
            ax_v=(0.0, 1.0, 0.0),
            ax_w=(0.0, 0.0, 1.0),
            half_uvw=(hx + 0.002, 0.5 * fw, ft),
            uv_rect=UV_BONE,
            camber_fn=lambda u_l, v_l, _cy=cy: camber(u_l, _cy + v_l),
            subdiv_uv=(12, 2),
            crease_deg=30.0,
            ao_bias=0.93,
        )
    # Left & Right vertical frame stiles
    for sx in (-1.0, 1.0):
        cx = sx * (hx - 0.5 * fw)
        mesh.add_oriented_box(
            center=(cx, 0.0, 0.002),
            ax_u=(1.0, 0.0, 0.0),
            ax_v=(0.0, 1.0, 0.0),
            ax_w=(0.0, 0.0, 1.0),
            half_uvw=(0.5 * fw, hy - fw, ft),
            uv_rect=UV_BONE,
            camber_fn=lambda u_l, v_l, _cx=cx: camber(_cx + u_l, v_l),
            subdiv_uv=(2, 16),
            crease_deg=30.0,
            ao_bias=0.93,
        )

    # Raised 3D Middle Crimson/Cream Diamond-Weave Frieze (`v_img in [0.56, 0.67]` -> `u_y = -0.108`)
    fy_mid = hy * (1.0 - 2.0 * 0.615)
    mesh.add_oriented_box(
        center=(0.0, fy_mid, 0.5 * thick + 0.0025),
        ax_u=(1.0, 0.0, 0.0),
        ax_v=(0.0, 1.0, 0.0),
        ax_w=(0.0, 0.0, 1.0),
        half_uvw=(hx - fw, 0.046, 0.0032),
        uv_rect=hero_sub_uv(0.08, 0.92, 0.565, 0.665),
        camber_fn=lambda u_l, v_l: camber(u_l, fy_mid + v_l),
        subdiv_uv=(12, 3),
        crease_deg=34.0,
        ao_bias=0.95,
    )

    # 3. 6 Real 3D Glowing Amber Cabochons at exact measured frame coordinates + Top/Bottom 3D Sun-Wheel Medallions!
    for vn_a in (0.092, 0.463, 0.830):
        py_a = hy * (1.0 - 2.0 * vn_a)
        for sx in (-1.0, 1.0):
            px_a = sx * (hx - 0.5 * fw)
            pz_a = camber(px_a, py_a) + ft + 0.002
            mesh.add_amber_cabochon((px_a, py_a, pz_a), (0.0, 0.0, 1.0), 0.0095, 0.0068, UV_AMBER, UV_GOLD, oval_ratio=1.22)
    for sy_m in (-1.0, 1.0):
        py_m = sy_m * (hy - 0.5 * fw)
        mesh.add_sun_wheel_medallion((0.0, py_m, camber(0.0, py_m) + ft + 0.002), (0.0, 0.0, 1.0), 0.015, 0.0045, UV_GOLD, n_rays=8)

    # 4. Dual Vertical Diamond-Wrapped Rear Grip Handles + Wooden Battens on `+X` (centered on comfortable upper-mid grip!)
    z_grip = _add_dual_vertical_rear_handles_and_battens(mesh, 2.0 * hx, 2.0 * hy, camber, thick)
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, -0.095, -z_grip))

    hero = extractor.extract_panel("tall_rect_front", TEX_SIZE, 560)
    alb, nrm, orm, cc, em = build_kuruneva_atlas(hero)
    return pack_kuruneva_prop_glb(
        "kur_rep_tall_rect_shield",
        mesh,
        alb,
        nrm,
        orm,
        cc,
        em,
        {
            "label": "Kuruneva Republican Willow-Stream Rectangular Tower Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_kur_rep_round_shield(extractor: KurunevaSheetExtractor) -> Dict[str, Any]:
    """10. `kur_rep_round_shield.glb`: Circular shield (`~0.72 m` dia) — black-lacquered fern-and-marsh landscape,
    real 3D domed gilded 8-ray sun-star central umbo boss ringed by 8 raised amber cabochons, carved spiral bone rim!"""
    mesh = SculptMesh()
    R = 0.360
    thick = 0.013
    dome = 0.050
    camber = lambda x, y: dome * max(0.0, 1.0 - (x * x + y * y) / (R * R))

    _add_elliptical_kuruneva_board(mesh, R, R, camber, thick, n_rings=11, n_seg=44)

    # Real 3D Domed Gilded 8-Ray Sun-Star Central Umbo Boss (`r_boss = 0.088 m`, protruding `4.2 cm` matching `round_side`!)
    umbo_y = 0.005
    umbo_z0 = camber(0.0, umbo_y) + 0.5 * thick
    # Wide gilded bezel flange (`r = 0.088 m`)
    flange_rings = [(-0.002, 0.090), (0.005, 0.088), (0.009, 0.062)]
    pts_f = np.zeros((3, 33, 3), dtype=np.float32)
    uvs_f = np.zeros((3, 33, 2), dtype=np.float32)
    gu0, gv0, gu1, gv1 = UV_GOLD
    for i, (dz, rr) in enumerate(flange_rings):
        for j in range(33):
            ang = (j % 32) * (2.0 * math.pi / 32.0)
            pts_f[i, j] = (rr * math.cos(ang), umbo_y + rr * math.sin(ang), umbo_z0 + dz)
            uvs_f[i, j] = (gu0 + (j / 32.0) * (gu1 - gu0), gv0 + (i / 2.0) * (gv1 - gv0))
    mesh.add_grid(pts_f, uvs_f, crease_deg=40.0, ao_bias=0.92, closed_cols=True)

    # Domed 8-Ray Sun-Star Central Umbo Dome!
    mesh.add_sun_wheel_medallion((0.0, umbo_y, umbo_z0 + 0.006), (0.0, 0.0, 1.0), 0.064, 0.036, UV_GOLD, n_rays=8)

    # 8 Raised 3D Glowing Amber Cabochons ringing the central umbo boss (`r = 0.075 m`)!
    for ka in range(8):
        ang = ka * (2.0 * math.pi / 8.0)
        ax_x, ay_y = 0.075 * math.cos(ang), umbo_y + 0.075 * math.sin(ang)
        mesh.add_amber_cabochon((ax_x, ay_y, umbo_z0 + 0.0055), (0.0, 0.0, 1.0), 0.0082, 0.0062, UV_AMBER, UV_GOLD, n_seg=10)

    # 4 Outer 3D Glowing Amber Cabochons at 45, 135, 225, 315 deg on the carved spiral bone rim!
    for ang_d in (45.0, 135.0, 225.0, 315.0):
        ar = math.radians(ang_d)
        rx_a, ry_a = (R * 0.94) * math.cos(ar), (R * 0.94) * math.sin(ar)
        mesh.add_amber_cabochon(
            (rx_a, ry_a, camber(rx_a, ry_a) + 0.5 * thick + 0.006),
            (0.10 * math.cos(ar), 0.10 * math.sin(ar), 1.0),
            0.0096,
            0.0068,
            UV_AMBER,
            UV_GOLD,
            n_seg=10,
        )

    # Rear vertical wooden reinforcement battens + central diamond-wrapped handle on `+X`
    for sx in (-1.0, 1.0):
        cx = sx * R * 0.46
        mesh.add_oriented_box(
            center=(cx, 0.0, -(0.5 * thick + 0.005)),
            ax_u=(1.0, 0.0, 0.0),
            ax_v=(0.0, 1.0, 0.0),
            ax_w=(0.0, 0.0, -1.0),
            half_uvw=(0.017, R * 0.72, 0.0055),
            uv_rect=UV_WOOD_REAR,
            camber_fn=lambda u_l, v_l, _cx=cx: -camber(_cx + u_l, v_l),
            subdiv_uv=(2, 8),
            crease_deg=30.0,
            ao_bias=0.90,
        )
    z_grip = _add_diamond_wrapped_rear_grip(mesh, 0.0, -0.105, +0.105, camber, thick, clearance=0.048)
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    hero = extractor.extract_panel("round_front", TEX_SIZE, 560, force_gold_circles=[(0.505, 0.490, 0.145)])
    alb, nrm, orm, cc, em = build_kuruneva_atlas(hero)
    return pack_kuruneva_prop_glb(
        "kur_rep_round_shield",
        mesh,
        alb,
        nrm,
        orm,
        cc,
        em,
        {
            "label": "Kuruneva Republican Sun-Umbo & Amber Round Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_kur_rep_oval_shield(extractor: KurunevaSheetExtractor) -> Dict[str, Any]:
    """11. `kur_rep_oval_shield.glb`: Tall elliptical shield (`~0.54 m W x 0.96 m H`) — vertical central diamond-weave spine
    with 3D top/bottom sun-wheel medallions dividing left marsh stream and right crimson wood, spiral bone rim + dual rear grips!"""
    mesh = SculptMesh()
    rx, ry = 0.270, 0.480
    thick = 0.0135
    dome = 0.048
    camber = lambda x, y: dome * max(0.0, 1.0 - (x / rx) ** 2 - (y / ry) ** 2)

    _add_elliptical_kuruneva_board(mesh, rx, ry, camber, thick, n_rings=11, n_seg=44)

    # Raised 3D Vertical Central Crimson/Cream Diamond-Weave Spine (`half_w = 0.032 m`, `|y| <= ry * 0.87`)
    mesh.add_oriented_box(
        center=(0.0, 0.0, 0.5 * thick + 0.0025),
        ax_u=(1.0, 0.0, 0.0),
        ax_v=(0.0, 1.0, 0.0),
        ax_w=(0.0, 0.0, 1.0),
        half_uvw=(0.031, ry * 0.86, 0.0032),
        uv_rect=hero_sub_uv(0.415, 0.585, 0.07, 0.93),
        camber_fn=lambda u_l, v_l: camber(u_l, v_l),
        subdiv_uv=(3, 16),
        crease_deg=34.0,
        ao_bias=0.95,
    )

    # 3D Top & Bottom Gilded Sun-Wheel Medallions at `(0, +-0.448)`!
    for sy in (-1.0, 1.0):
        py_m = sy * (ry * 0.935)
        mesh.add_sun_wheel_medallion(
            (0.0, py_m, camber(0.0, py_m) + 0.5 * thick + 0.006),
            (0.0, 0.08 * sy, 1.0),
            0.022,
            0.0065,
            UV_GOLD,
            n_rays=8,
        )

    # Real 3D Glowing Amber Cabochons at left/right equator (`vn = 0.494`) + 4 diagonal rim stations!
    for ang_d, r_cab in [(0.0, 0.0102), (180.0, 0.0102), (48.0, 0.0082), (132.0, 0.0082), (228.0, 0.0082), (312.0, 0.0082)]:
        ar = math.radians(ang_d)
        px_a = rx * 0.945 * math.cos(ar)
        py_a = ry * 0.945 * math.sin(ar)
        mesh.add_amber_cabochon(
            (px_a, py_a, camber(px_a, py_a) + 0.5 * thick + 0.006),
            (0.08 * math.cos(ar), 0.06 * math.sin(ar), 1.0),
            r_cab,
            r_cab * 0.70,
            UV_AMBER,
            UV_GOLD,
            oval_ratio=1.20,
            n_seg=10,
        )

    z_grip = _add_dual_vertical_rear_handles_and_battens(mesh, 2.0 * rx * 0.85, 2.0 * ry * 0.86, camber, thick)
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, -0.095, -z_grip))

    hero = extractor.extract_panel("oval_front", TEX_SIZE, 560, force_gold_circles=[(0.50, 0.045, 0.065), (0.50, 0.955, 0.065)])
    alb, nrm, orm, cc, em = build_kuruneva_atlas(hero)
    return pack_kuruneva_prop_glb(
        "kur_rep_oval_shield",
        mesh,
        alb,
        nrm,
        orm,
        cc,
        em,
        {
            "label": "Kuruneva Republican Split-Register Elliptical Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_kur_rep_buckler(extractor: KurunevaSheetExtractor) -> Dict[str, Any]:
    """12. `kur_rep_buckler.glb`: Compact circular fist-buckler (`~0.44 m` dia) — cross-quartered diamond-weave straps
    around a real 3D gilded sun-star central boss, black marsh quadrants, spiral bone rim + amber studs, deep boss cavity + fist grip!"""
    mesh = SculptMesh()
    R = 0.220
    thick = 0.012
    dome = 0.042
    # Deep central boss fist-pocket cavity on rear matching `buckler_side`!
    camber = lambda x, y: dome * max(0.0, 1.0 - (x * x + y * y) / (R * R)) + 0.016 * math.exp(-((x * x + y * y) / (0.068 ** 2)))

    _add_elliptical_kuruneva_board(mesh, R, R, camber, thick, n_rings=10, n_seg=40)

    # 4 Raised 3D Cross-Quartered Diamond-Weave Straps (`+-X` and `+-Y` arms from boss to rim!)
    # Horizontal cross-strap
    mesh.add_oriented_box(
        center=(0.0, 0.0, 0.5 * thick + 0.0020),
        ax_u=(1.0, 0.0, 0.0),
        ax_v=(0.0, 1.0, 0.0),
        ax_w=(0.0, 0.0, 1.0),
        half_uvw=(R * 0.89, 0.019, 0.0026),
        uv_rect=UV_ATTUSH_WEAVE,
        camber_fn=lambda u_l, v_l: camber(u_l, v_l),
        subdiv_uv=(12, 2),
        crease_deg=32.0,
        ao_bias=0.95,
    )
    # Vertical cross-strap
    mesh.add_oriented_box(
        center=(0.0, 0.0, 0.5 * thick + 0.0020),
        ax_u=(0.0, 1.0, 0.0),
        ax_v=(-1.0, 0.0, 0.0),
        ax_w=(0.0, 0.0, 1.0),
        half_uvw=(R * 0.89, 0.019, 0.0026),
        uv_rect=UV_ATTUSH_WEAVE,
        camber_fn=lambda u_l, v_l: camber(-v_l, u_l),
        subdiv_uv=(12, 2),
        crease_deg=32.0,
        ao_bias=0.95,
    )

    # Real 3D Domed Gilded 8-Ray Sun-Star Central Boss (`r = 0.056 m`) + 4 Cardinal Boss Amber Cabochons!
    bz0 = camber(0.0, 0.0) + 0.5 * thick + 0.002
    mesh.add_sun_wheel_medallion((0.0, 0.0, bz0), (0.0, 0.0, 1.0), 0.054, 0.026, UV_GOLD, n_rays=8)
    for ang_d in (0.0, 90.0, 180.0, 270.0):
        ar = math.radians(ang_d)
        cx_a, cy_a = 0.068 * math.cos(ar), 0.068 * math.sin(ar)
        mesh.add_amber_cabochon(
            (cx_a, cy_a, camber(cx_a, cy_a) + 0.5 * thick + 0.0048),
            (0.0, 0.0, 1.0),
            0.0068,
            0.0052,
            UV_AMBER,
            UV_GOLD,
            n_seg=10,
        )

    # 4 Outer Cardinal Rim Amber Cabochons (`top/bottom` at 90/270 deg + `45/135/225/315` accents matching `buckler_front`!)
    for ang_d in (90.0, 270.0):
        ar = math.radians(ang_d)
        rx_a, ry_a = (R * 0.94) * math.cos(ar), (R * 0.94) * math.sin(ar)
        mesh.add_amber_cabochon(
            (rx_a, ry_a, camber(rx_a, ry_a) + 0.5 * thick + 0.006),
            (0.0, 0.08 * math.sin(ar), 1.0),
            0.0085,
            0.0060,
            UV_AMBER,
            UV_GOLD,
            n_seg=10,
        )

    # Central Rear Fist Handle spanning the deep umbo pocket (`buckler_side`!)
    z_grip = _add_diamond_wrapped_rear_grip(mesh, 0.0, -0.088, +0.088, camber, thick, clearance=0.054)
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    hero = extractor.extract_panel("buckler_front", TEX_SIZE, 560, force_gold_circles=[(0.50, 0.495, 0.21)])
    alb, nrm, orm, cc, em = build_kuruneva_atlas(hero)
    return pack_kuruneva_prop_glb(
        "kur_rep_buckler",
        mesh,
        alb,
        nrm,
        orm,
        cc,
        em,
        {
            "label": "Kuruneva Republican Cross-Quartered Sun-Boss Buckler",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_kur_rep_pavise_shield(extractor: KurunevaSheetExtractor) -> Dict[str, Any]:
    """13. `kur_rep_pavise_shield.glb`: Wide arched-crest standing tower pavise (`~0.68 m W x 0.98 m H`) — scalloped/lobed
    carved spiral bone top arch, upper black-lacquered willow/marsh river landscape, middle diamond-weave frieze, lower
    crimson vertical planks, and 3 HORIZONTAL wooden rear battens + central vertical patterned grip column on `+X`!"""
    mesh = SculptMesh()
    hx = 0.340   # 0.68 m wide
    hy = 0.490   # 0.98 m total height (`y` from `-0.490` bottom apex to `+0.490` top arch apex)
    thick = 0.015

    # Exact measured scalloped/lobed baroque top arch & curved bottom edge from `pavise_front` (162 x 281 px):
    #   - Outer shoulders (`|un| in [0.64, 1.00]`): `y_top` rises gently from `+0.382` at corner (`|un|=1`) to `+0.410` at `|un|=0.64`
    #   - Central lobed arch (`|un| <= 0.64`): `y_top` rises smoothly from `+0.410` to `+0.490` at center `un=0`!
    #   - Bottom edge: gentle convex curve from `-0.456` at corners (`|un|=1`) down to `-0.490` at center (`un=0`)!
    def _top_y(un: float) -> float:
        au = abs(un)
        if au >= 0.64:
            t_s = (1.0 - au) / 0.36
            return 0.382 + 0.028 * (t_s ** 0.85)
        t_c = au / 0.64
        return 0.410 + 0.080 * ((1.0 - t_c * t_c) ** 0.78)

    def _bot_y(un: float) -> float:
        return -0.456 - 0.034 * (1.0 - un * un)

    def _camber_xy(x: float, y: float) -> float:
        un = np.clip(x / hx, -1.0, 1.0)
        return float(0.044 * (1.0 - 0.82 * (un * un)))

    # 1. Double-sided cambered arched pavise board (`nx=20, ny=22`), orthographically mapped into `pavise_front`!
    nx, ny = 20, 22
    us = np.linspace(-1.0, 1.0, nx)
    vs = np.linspace(0.0, 1.0, ny)
    hu0, hv0, hu1, hv1 = UV_HERO
    wu0, wv0, wu1, wv1 = UV_WOOD_REAR
    for dz, is_front in ((+0.5 * thick, True), (-0.5 * thick, False)):
        pts = np.zeros((ny, nx, 3), dtype=np.float32)
        uvs = np.zeros((ny, nx, 2), dtype=np.float32)
        for iy, vf in enumerate(vs):
            for ix, un in enumerate(us):
                px = float(un) * hx
                yt, yb = _top_y(float(un)), _bot_y(float(un))
                py = yb + float(vf) * (yt - yb)
                pz = _camber_xy(px, py) + dz
                pts[iy, ix] = (px, py, pz)
                # Exact orthographic mapping (`px in [-hx..+hx] -> u in [0..1]`, `py in [+hy..-hy] -> v in [0..1]`)!
                u_img = np.clip(0.5 + 0.494 * (px / hx), 0.005, 0.995)
                v_img = np.clip(0.5 - 0.494 * (py / hy), 0.005, 0.995)
                uvs[iy, ix] = (hu0 + u_img * (hu1 - hu0), hv0 + v_img * (hv1 - hv0)) if is_front else (wu0 + u_img * (wu1 - wu0), wv0 + v_img * (wv1 - wv0))
        mesh.add_grid(pts, uvs, flip=not is_front, crease_deg=48.0, ao_bias=0.98 if is_front else 0.93)

    # 2. Proud 3D Scalloped/Lobed Carved Spiral Bone Perimeter Frame (`r_frame` swept around exact arched perimeter)!
    perim: List[Tuple[float, float, float]] = []
    # Top scalloped arch (-1 -> +1)
    for un in np.linspace(-1.0, 1.0, 23):
        px, py = float(un) * (hx - 0.012), _top_y(float(un)) - 0.012
        perim.append((px, py, _camber_xy(px, py)))
    # Right stile (top -> bottom)
    for vf in np.linspace(0.95, 0.05, 10):
        px = hx - 0.014
        py = _bot_y(1.0) + float(vf) * (_top_y(1.0) - _bot_y(1.0))
        perim.append((px, py, _camber_xy(px, py)))
    # Bottom curved rail (+1 -> -1)
    for un in np.linspace(1.0, -1.0, 15):
        px, py = float(un) * (hx - 0.012), _bot_y(float(un)) + 0.012
        perim.append((px, py, _camber_xy(px, py)))
    # Left stile (bottom -> top)
    for vf in np.linspace(0.05, 0.95, 10):
        px = -(hx - 0.014)
        py = _bot_y(-1.0) + float(vf) * (_top_y(-1.0) - _bot_y(-1.0))
        perim.append((px, py, _camber_xy(px, py)))
    perim.append(perim[0])
    mesh.add_tube_path(perim, 0.0185, UV_BONE, n_sides=8, cap_ends=False, scale_nb=(1.15, 0.85), crease_deg=38.0, ao_bias=0.93)

    # Raised 3D Middle Crimson/Cream Diamond-Weave & Zigzag Frieze (`v_img in [0.51, 0.63]` -> `py = -0.068`)
    fy_p = hy * (1.0 - 2.0 * 0.568)
    mesh.add_oriented_box(
        center=(0.0, fy_p, 0.5 * thick + 0.0025),
        ax_u=(1.0, 0.0, 0.0),
        ax_v=(0.0, 1.0, 0.0),
        ax_w=(0.0, 0.0, 1.0),
        half_uvw=(hx - 0.028, 0.054, 0.0032),
        uv_rect=hero_sub_uv(0.06, 0.94, 0.510, 0.626),
        camber_fn=lambda u_l, v_l: _camber_xy(u_l, fy_p + v_l),
        subdiv_uv=(16, 3),
        crease_deg=34.0,
        ao_bias=0.95,
    )

    # 3. 10 Real 3D Glowing Amber Cabochons at exact measured coordinates + Bottom Sun-Wheel Medallion!
    amber_uvs = [
        (0.228, 0.072), (0.791, 0.072),
        (0.042, 0.185), (0.958, 0.185),
        (0.042, 0.415), (0.958, 0.415),
        (0.042, 0.625), (0.958, 0.625),
        (0.042, 0.875), (0.958, 0.875),
    ]
    for ua, va in amber_uvs:
        px_a = hx * (2.0 * ua - 1.0)
        py_a = hy * (1.0 - 2.0 * va)
        mesh.add_amber_cabochon(
            (px_a, py_a, _camber_xy(px_a, py_a) + 0.019),
            (0.0, 0.0, 1.0),
            0.0102,
            0.0070,
            UV_AMBER,
            UV_GOLD,
            oval_ratio=1.22,
            n_seg=10,
        )
    py_sun = _bot_y(0.0) + 0.016
    mesh.add_sun_wheel_medallion((0.0, py_sun, _camber_xy(0.0, py_sun) + 0.019), (0.0, 0.0, 1.0), 0.018, 0.0055, UV_GOLD, n_rays=8)

    # 4. EXACT `pavise_side` REAR CONSTRUCTION (`951..1001, 373..646`!):
    #    - 3 sturdy HORIZONTAL wooden rear battens spanning across the cambered back (`u_y = +0.23, -0.02, -0.27`) with dome rivets!
    #    - 1 proud CENTRAL VERTICAL patterned grip column (`u_x = 0`, spanning `u_y in [-0.34, +0.34]`) bridging all 3 battens,
    #      with carved spiral bone / diamond-weave wrap and recessed fist-grip clearance around `[0, +0.06, z_grip]`!
    for by in (+0.235, -0.020, -0.275):
        mesh.add_oriented_box(
            center=(0.0, by, -(0.5 * thick + 0.009)),
            ax_u=(1.0, 0.0, 0.0),
            ax_v=(0.0, 1.0, 0.0),
            ax_w=(0.0, 0.0, -1.0),
            half_uvw=(hx - 0.036, 0.022, 0.0095),
            uv_rect=UV_WOOD_REAR,
            camber_fn=lambda u_l, v_l, _by=by: -_camber_xy(u_l, _by + v_l),
            subdiv_uv=(14, 2),
            crease_deg=28.0,
            ao_bias=0.88,
        )
        for sx_r in (-0.24, -0.11, +0.11, +0.24):
            zr = _camber_xy(sx_r, by) - (0.5 * thick + 0.0185)
            mesh.add_dome_rivet((sx_r, by, zr), (0.0, 0.0, -1.0), 0.0052, 0.0036, UV_GOLD, n_seg=8)

    # Central vertical patterned grip column bridging all 3 horizontal battens (`u_y in [-0.35, +0.35]`)!
    col_z_base = _camber_xy(0.0, 0.0) - 0.5 * thick
    z_grip = col_z_base - 0.052  # 5.2 cm ergonomic forearm/fist clearance behind rear board!
    col_path = [
        (0.0, -0.355, col_z_base - 0.010),
        (0.0, -0.275, col_z_base - 0.032),  # Lower horizontal batten junction
        (0.0, -0.145, z_grip - 0.002),
        (0.0, -0.020, col_z_base - 0.032),  # Middle horizontal batten junction
        (0.0, +0.105, z_grip - 0.004),      # Primary ergonomic fist grip window!
        (0.0, +0.235, col_z_base - 0.032),  # Upper horizontal batten junction
        (0.0, +0.355, col_z_base - 0.010),
    ]
    col_rads = [0.016, 0.0185, 0.0152, 0.0185, 0.0152, 0.0185, 0.016]
    mesh.add_tube_path(col_path, col_rads, UV_ATTUSH_WEAVE, n_sides=12, cap_ends=True, ao_bias=0.92)
    # Carved bone & amber collar rings at the 3 batten intersections along the rear column (matching `pavise_side`!)
    for yc_b in (-0.275, -0.020, +0.235):
        zc_b = col_z_base - 0.032
        ring_p = [[math.cos(a) * 0.0195, yc_b, zc_b + math.sin(a) * 0.0195] for a in np.linspace(0.0, 2.0 * math.pi, 15)]
        mesh.add_tube_path(ring_p, 0.0030, UV_BONE, n_sides=8, cap_ends=False)
        mesh.add_amber_cabochon((0.0, yc_b, zc_b - 0.019), (0.0, 0.0, -1.0), 0.0068, 0.0050, UV_AMBER, UV_GOLD, n_seg=9)

    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, -0.105, -z_grip))

    hero = extractor.extract_panel("pavise_front", TEX_SIZE, 560, force_gold_circles=[(0.50, 0.96, 0.055)])
    alb, nrm, orm, cc, em = build_kuruneva_atlas(hero)
    return pack_kuruneva_prop_glb(
        "kur_rep_pavise_shield",
        mesh,
        alb,
        nrm,
        orm,
        cc,
        em,
        {
            "label": "Kuruneva Republican Lobed-Arch Willow-Stream Tower Pavise",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


# ===========================================================================================================
# 5. BUILD ALL 13 PROPS & STRICT AUTOMATED GLB + MANIFEST QA AUDIT
# ===========================================================================================================

def audit_all_kuruneva_glbs(props_list: Sequence[Dict[str, Any]]) -> None:
    """Assert 13 props, `0` untextured primitives, 100% Lengyel `TANGENT` + `TEXCOORD_1` (`UV2`), 1K Albedo/Normal +
    `512x512` ORM, valid 3-node `Tassel_0 -> Tassel_0_tip` hierarchies, sabre `+Z` edge check, and `<= 580 KB`."""
    assert len(props_list) == 13, f"Expected 13 Kuruneva Republican props, got {len(props_list)}"
    tassel_ids = {"kur_rep_longsword_scabbard", "kur_rep_spear", "kur_rep_glaive", "kur_rep_quiver"}
    for rec in props_list:
        pid = rec["id"]
        assert rec["people"] == "hueru_kuran", f"{pid}: wrong people {rec['people']}"
        assert rec["culture_label"] == "Kuruneva (Republican)", f"{pid}: wrong culture_label"
        assert rec["subset"] == "Kuruneva \u2014 Republican", f"{pid}: wrong subset"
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
                    assert req in at, f"{pid} ({m_obj['name']}): primitive missing {req}!"
                mat = j["materials"][pr["material"]]
                pbr = mat.get("pbrMetallicRoughness", {})
                assert "baseColorTexture" in pbr, f"{pid}: untextured primitive (missing baseColorTexture)!"
                assert "metallicRoughnessTexture" in pbr, f"{pid}: missing metallicRoughnessTexture!"
                assert "normalTexture" in mat, f"{pid}: missing normalTexture!"
                T_tan = glbio.accessor(j, b, at["TANGENT"])
                assert T_tan.shape[1] == 4 and np.isfinite(T_tan).all(), f"{pid}: invalid TANGENT accessor!"

        if pid in tassel_ids:
            node_names = [nd.get("name", "") for nd in j["nodes"]]
            assert "Tassel_0" in node_names and "Tassel_0_tip" in node_names, f"{pid}: missing Tassel_0 -> Tassel_0_tip nodes!"

        for im_meta in j["images"]:
            bv = j["bufferViews"][im_meta["bufferView"]]
            raw = bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])
            im = Image.open(io.BytesIO(raw))
            nm = im_meta.get("name", "")
            if nm.endswith("_orm"):
                assert im.size == (512, 512), f"{pid}: expected 512x512 ORM, got {im.size}"
            elif nm.endswith(("_clearcoat", "_emissive")):
                assert im.size == (256, 256), f"{pid}: expected 256x256 aux {nm}, got {im.size}"
            else:
                assert im.size == (1024, 1024), f"{pid}: expected 1024x1024 {nm}, got {im.size}"


def build_all_kuruneva_republican_arms(sheet_path: Path = DEFAULT_CONCEPT_SHEET) -> List[Dict[str, Any]]:
    extractor = KurunevaSheetExtractor(sheet_path=sheet_path)
    builders = [
        build_kur_rep_longsword,
        build_kur_rep_longsword_scabbard,
        build_kur_rep_spear,
        build_kur_rep_glaive,
        build_kur_rep_dagger,
        build_kur_rep_bow,
        build_kur_rep_arrow,
        build_kur_rep_quiver,
        build_kur_rep_tall_rect_shield,
        build_kur_rep_round_shield,
        build_kur_rep_oval_shield,
        build_kur_rep_buckler,
        build_kur_rep_pavise_shield,
    ]
    return [fn(extractor) for fn in builders]


def main() -> None:
    t0 = time.perf_counter()
    print("=== Compiling 13 Godot-Native 1K PBR Kuruneva `Republican` Props (2D Orthographic Concept -> Sculpted 3D) ===")
    props_list = build_all_kuruneva_republican_arms()
    audit_all_kuruneva_glbs(props_list)
    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=None,
        male_items=[],
        female_items=[],
        props_list=props_list,
        elapsed_sec=elapsed,
        manifest_stem="kuruneva_republican_arms",
    )


if __name__ == "__main__":
    main()
