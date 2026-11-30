#!/usr/bin/env python3
"""Godot-Native Mole Tribe 2D-to-3D Arsenal Builder (`godot/tools/godot_native_garments/mole_tribe_arms_native.py`).

Proves a Meshy-free, museum-grade 2D orthographic concept-sheet -> 3D Godot-native 1K PBR prop pipeline:
  - Extracts, masks, boundary-inpaints, and de-lights exact FRONT orthographic artwork panels from the
    Mole Tribe technical sheet (`media_1796003173130_a80c9c19.jpg`), paired with real on-disk PBR material
    sets (`core/materials/library/*` wood, hammered steel, granite, rawhide, coiled reed, raptor plumage).
  - Sculpts 12 crisp, true-3D props matching both FRONT and SIDE technical profiles:
      1. `mole_spear`                 (tapered hardwood shaft, 3 raised trariwe sleeves, 3D rawhide cross-lashings, 4-bevel steel leaf head)
      2. `mole_macana_club`           (mushroom pommel, trariwe grip, carved mole collar, 3D rawhide ring, chiseled 8-facet polyhedral head)
      3. `mole_clava`                 (bulbous pommel, mole carving + trariwe grip, rawhide neck, pecked granite cobble + 3D rawhide cross-thongs)
      4. `mole_short_sword`           (fluted silver-pewter pommel & engraved bolster, trariwe grip, 3D gladius steel blade w/ recessed fuller)
      5. `mole_short_sword_scabbard`  (silver fretwork throat locket, foliate repousse chape, mole tapestry body, 2 3D leather belt-loops + rivets)
      6. `mole_bow`                   (double-reflexed gull-wing wooden bow, ZERO static bowstring, 3D rawhide wraps, mole & trariwe riser)
      7. `mole_arrow`                 (+Z 0.78 m nock-to-tip convention matching `arrow.glb`, 3 3D barred hawk vanes, cresting rings, steel broadhead)
      8. `mole_round_shield`          (convex wicker/hide dish, 3D coiled stitched rim, 3D domed riveted iron umbo boss, rear battens & handle)
      9. `mole_oval_shield`           (wide horizontal oval 0.78x0.56 m w/ upright mole, basketry & greca relief, stitched rim, battens & handle)
     10. `mole_buckler`               (compact deep-dished fist buckler, 3D forged iron rim band + 12 dome rivets, battens & handle)
     11. `mole_rectangular_shield`    (wide horizontal rectangular 0.78x0.50 m w/ upright mole, lashed cane rails, 4 3D riveted iron L-brackets)
     12. `mole_curved_shield`         (tall concave-waisted hourglass tower shield 0.52x0.84 m, strong cylindrical camber, coiled lashed rim)
  - Emits lean glTF 2.0 binaries (`<= 580 KB` each) with `1024x1024` sRGB Albedo (JPEG Q95), `1024x1024` OpenGL
    Tangent Normal (JPEG Q95), `512x512` 4:4:4 Packed ORM (`R=3D Baked AO, G=Roughness, B=Metallic`), and analytical
    Lengyel `TANGENT`s on 100% of primitives.
  - Writes isolated manifest `godot/tools/godot_native_garments/out/mole_tribe_arms_manifest.json` (`0` files in
    `core/charactermodels/`, `0` direct edits to `godot_native_props.json` or `props.json`).

Run standalone from repo root:
    python -u godot/tools/godot_native_garments/mole_tribe_arms_native.py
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
from scipy.ndimage import binary_closing, binary_dilation, distance_transform_edt, gaussian_filter
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
LIBRARY_ROOT = REPO_ROOT / "core" / "materials" / "library"
GODOT_PROPS_DIR = GODOT_DIR / "data" / "characters" / "pieces" / "props"
OUT_MANIFEST = HERE / "out" / "mole_tribe_arms_manifest.json"

DEFAULT_CONCEPT_SHEET = Path(
    r"C:/Users/travi/.gemini/antigravity/brain/90fc1231-0f9f-4770-9ae3-2ed1dc1add67/.user_uploaded/media_1796003173130_a80c9c19.jpg"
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

CULTURE_ID = "mole_tribe"
CULTURE_LABEL = "Mole Tribe (Subterranean & Terrace Clans)"
SUBSET_LABEL = "Mole Tribe Woven-Trariwe & Hardwood Arms"

# Exact measured pixel bounding boxes `(x0, y0, x1, y1)` of FRONT artwork in `media_1796003173130_a80c9c19.jpg` (950x1024)
PANEL_BOXES: Dict[str, Tuple[int, int, int, int]] = {
    "spear_front":    (15, 89, 478, 128),
    "macana_front":   (24, 271, 455, 355),
    "clava_front":    (40, 447, 448, 526),
    "sword_front":    (59, 643, 447, 683),
    "scabbard_side":  (65, 691, 452, 760),
    "bow_front":      (17, 834, 478, 874),   # Excludes horizontal bowstring at y=875..882!
    "arrow_front":    (85, 899, 417, 922),
    "round_front":    (604, 37, 808, 229),
    "oval_front":     (582, 254, 827, 424),
    "buckler_front":  (618, 446, 768, 590),
    "rect_front":     (590, 622, 847, 769),
    "curved_front":   (644, 795, 782, 977),
}

PARCHMENT_RGB = np.array([236.0, 202.0, 164.0], dtype=np.float32)


# ===========================================================================================================
# 1. ROTATION, NORMAL & MESH SCULPTING PRIMITIVES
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
    T: np.ndarray,
    crease_deg: float = 38.0,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Compute crisp hard-creased vertex normals by splitting vertices across sharp dihedral edges (`> crease_deg`)."""
    v0 = P[T[:, 0]].astype(np.float64)
    v1 = P[T[:, 1]].astype(np.float64)
    v2 = P[T[:, 2]].astype(np.float64)
    fn = np.cross(v1 - v0, v2 - v0)
    fl = np.linalg.norm(fn, axis=1, keepdims=True)
    fn_unit = np.where(fl > 1e-12, fn / np.maximum(fl, 1e-12), np.array([[0.0, 0.0, 1.0]]))

    if crease_deg <= 1.0:
        # Pure flat-faceted normals per triangle
        P_out = P[T.reshape(-1)].astype(np.float32)
        UV_out = UV[T.reshape(-1)].astype(np.float32)
        N_out = np.repeat(fn_unit, 3, axis=0).astype(np.float32)
        T_out = np.arange(len(P_out), dtype=np.int32).reshape(-1, 3)
        return P_out, N_out, UV_out, T_out

    # Group triangle corners sharing quantized 3D position + compatible face normal + close UV
    cos_thr = math.cos(math.radians(crease_deg))
    q_pos = np.rint(P * 20000.0).astype(np.int64)
    buckets: Dict[Tuple[int, int, int], List[Tuple[int, np.ndarray, np.ndarray]]] = {}

    new_P: List[np.ndarray] = []
    new_UV: List[np.ndarray] = []
    acc_N: List[np.ndarray] = []
    ref_N: List[np.ndarray] = []
    new_T = np.empty_like(T, dtype=np.int32)

    for ti in range(len(T)):
        f_n = fn_unit[ti]
        f_w = fn[ti]  # Area-weighted normal accumulation
        for ci in range(3):
            vi = int(T[ti, ci])
            key = (int(q_pos[vi, 0]), int(q_pos[vi, 1]), int(q_pos[vi, 2]))
            uv_c = UV[vi]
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
                acc_N.append(f_w.copy())
                ref_N.append(f_n.copy())
                buckets.setdefault(key, []).append((matched, f_n, uv_c))
            else:
                acc_N[matched] += f_w
            new_T[ti, ci] = matched

    P_arr = np.asarray(new_P, dtype=np.float32)
    UV_arr = np.asarray(new_UV, dtype=np.float32)
    N_raw = np.asarray(acc_N, dtype=np.float64)
    N_len = np.linalg.norm(N_raw, axis=1, keepdims=True)
    N_arr = np.where(N_len > 1e-12, N_raw / np.maximum(N_len, 1e-12), np.asarray(ref_N, dtype=np.float64)).astype(np.float32)
    return P_arr, N_arr, UV_arr, new_T


class SculptMesh:
    """High-precision procedural 3D prop mesh builder with UV rect mapping and per-part crease control."""

    def __init__(self) -> None:
        self.P: List[np.ndarray] = []
        self.N: List[np.ndarray] = []
        self.UV: List[np.ndarray] = []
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
    ) -> None:
        P_c, N_c, UV_c, T_c = split_crease_normals(P, UV, T, crease_deg=crease_deg)
        self.P.append(P_c)
        self.N.append(N_c)
        self.UV.append(UV_c)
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
    ) -> None:
        R_cnt, C_cnt = pts.shape[:2]
        flat_p = pts.reshape(-1, 3).astype(np.float32)
        flat_uv = uvs.reshape(-1, 2).astype(np.float32)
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
        self.append_raw(flat_p, flat_uv, np.asarray(tris, dtype=np.int32), crease_deg=crease_deg, ao_bias=ao_bias)

    def add_lathe_y(
        self,
        stations: Sequence[Tuple[float, float, float]],
        uv_rect: Tuple[float, float, float, float],
        n_seg: int = 20,
        offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        crease_deg: float = 48.0,
        ortho_uv_y_span: Optional[Tuple[float, float]] = None,
        ao_bias: float = 1.0,
    ) -> None:
        """Revolve `(y, rx, rz)` stations around `+Y`. If `ortho_uv_y_span=(y0, y1)` is given, maps `u` along `Y`
        matching horizontal FRONT artwork strips!"""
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
                # ang=0 -> +X (front view center!), ang=pi/2 -> +Z (top/bottom edge), ang=pi -> -X (other flat!)
                pts[i, j] = (ox + math.cos(ang) * rx, oy + yv, oz + math.sin(ang) * rz)
                if ortho_uv_y_span is not None:
                    ya, yb = ortho_uv_y_span
                    u_f = np.clip((yv - ya) / max(yb - ya, 1e-6), 0.0, 1.0)
                    # Mirror cleanly across +-X so both sides of grip/collar show crisp unstretched motif!
                    v_f = 0.5 - 0.46 * math.sin(ang)
                    uvs[i, j] = (u0 + u_f * (u1 - u0), v0 + v_f * (v1 - v0))
                else:
                    uvs[i, j] = (u0 + (j / float(n_seg)) * (u1 - u0), v0 + t_v * (v1 - v0))
        self.add_grid(pts, uvs, crease_deg=crease_deg, ao_bias=ao_bias)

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
        self.add_grid(grid, uvs, crease_deg=crease_deg, ao_bias=ao_bias)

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
        self.add_grid(pts, uvs, crease_deg=55.0, ao_bias=0.92)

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
        """Build a solid 6-face beveled/cambered plank or batten aligned to `(ax_u, ax_v, ax_w)`."""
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

        # Front (+w) and Back (-w) faces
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

        # 4 Side walls
        # Top/Bottom along u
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

        # Left/Right along v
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

    def finalize(self) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
        P_all = np.concatenate(self.P, axis=0).astype(np.float32)
        N_all = np.concatenate(self.N, axis=0).astype(np.float32)
        UV_all = np.concatenate(self.UV, axis=0).astype(np.float32)
        T_all = np.concatenate(self.T, axis=0).astype(np.int32)
        AO_all = np.concatenate(self.AO_BIAS, axis=0).astype(np.float32)
        return P_all, N_all, UV_all, T_all, AO_all


# ===========================================================================================================
# 2. CONCEPT SHEET EXTRACTION, DE-LIGHTING & HYBRID 1K PBR ATLAS SYNTHESIZER
# ===========================================================================================================

class ConceptSheetExtractor:
    """Extracts, masks, boundary-extrapolates, de-lights, and classifies Mole Tribe orthographic panels."""

    def __init__(self, sheet_path: Path = DEFAULT_CONCEPT_SHEET) -> None:
        if not sheet_path.is_file():
            raise FileNotFoundError(f"Missing Mole Tribe concept sheet: {sheet_path}")
        self.sheet_rgb = np.asarray(Image.open(sheet_path).convert("RGB"), dtype=np.float32)

    def extract_panel(
        self,
        panel_key: str,
        out_w: int,
        out_h: int,
        force_metal_u_ranges: Sequence[Tuple[float, float]] = (),
        is_shield_or_tapestry: bool = False,
    ) -> Dict[str, np.ndarray]:
        """Return `(albedo_lin, normal_xyz, roughness, metallic, ao_detail)` at `(out_h, out_w)`."""
        x0, y0, x1, y1 = PANEL_BOXES[panel_key]
        sub = self.sheet_rgb[y0:y1, x0:x1].copy()

        # 1. Foreground segmentation rejecting warm parchment AND warm tan cast drop-shadows while keeping silver/steel
        diff_bg = np.linalg.norm(sub - PARCHMENT_RGB[None, None, :], axis=-1)
        warmth = sub[..., 0] - sub[..., 2]  # Parchment warmth ~ +72; silver/pewter/steel warmth ~ -5..+36
        is_silver_like = (warmth < 44.0) & (sub.mean(axis=-1) > 85.0)
        ratio = sub / PARCHMENT_RGB[None, None, :]
        rm = ratio.mean(axis=-1)
        rs = ratio.max(axis=-1) - ratio.min(axis=-1)
        is_drop_shadow = (rm > 0.70) & (rm < 1.03) & (rs < 0.092) & (~is_silver_like)
        fg = ((diff_bg > 29.0) | is_silver_like) & (~is_drop_shadow)
        fg = binary_closing(fg, structure=np.ones((3, 3), dtype=bool))

        # Erode 1px at outer parchment contact if needed to kill 1px anti-aliased parchment fringe, keeping thin shafts intact
        dist_in = distance_transform_edt(fg)
        core_fg = dist_in >= 1.35
        if core_fg.sum() > 0.65 * max(int(fg.sum()), 1):
            fg_clean = core_fg
        else:
            fg_clean = fg

        # 2. Nearest-foreground Voronoi extrapolation across all background pixels -> ZERO parchment bleed at UV borders!
        if fg_clean.any() and not fg_clean.all():
            _, nearest_idx = distance_transform_edt(~fg_clean, return_indices=True)
            filled_srgb = sub[nearest_idx[0], nearest_idx[1]]
        else:
            filled_srgb = sub

        # Upsample cleanly to `(out_h, out_w)`
        im_up = Image.fromarray(np.clip(np.rint(filled_srgb), 0, 255).astype(np.uint8), "RGB").resize(
            (out_w, out_h), Image.LANCZOS
        )
        srgb = np.asarray(im_up, dtype=np.float32) / 255.0

        # 3. Gentle De-Lighting: remove broad cast-vignette illumination bias while preserving 100% rich hue & weave contrast
        lum = 0.2126 * srgb[..., 0] + 0.7152 * srgb[..., 1] + 0.0722 * srgb[..., 2]
        sigma_y = max(6.0, out_h * 0.22)
        sigma_x = max(8.0, out_w * 0.18)
        illum_low = gaussian_filter(lum, sigma=(sigma_y, sigma_x), mode="nearest")
        target_mean = float(np.clip(np.median(lum), 0.26, 0.56))
        delight_gain = np.clip((target_mean / np.maximum(illum_low, 0.14)) ** 0.34, 0.80, 1.24)
        srgb_delit = np.clip(srgb * delight_gain[..., None], 0.0, 1.0)
        alb_lin = np.power(srgb_delit, 2.2).astype(np.float32)

        # 4. Semantic Per-Pixel Material Classification (Metal vs Wood vs Woven Wool/Basketry vs Mole Fur/Leather)
        r_c, g_c, b_c = srgb_delit[..., 0], srgb_delit[..., 1], srgb_delit[..., 2]
        sat = np.maximum(np.maximum(r_c, g_c), b_c) - np.minimum(np.minimum(r_c, g_c), b_c)
        warm_01 = r_c - b_c

        # Neutral cool/silver metallic pixels (blades, spearhead, silver locket/chape/pommel/bolster, iron umbo/rivets/corner plates)
        metal_chroma = np.clip((0.14 - warm_01) / 0.10, 0.0, 1.0) * np.clip((0.18 - sat) / 0.12, 0.0, 1.0) * np.clip((lum - 0.22) / 0.18, 0.0, 1.0)
        u_grid = (np.arange(out_w, dtype=np.float32)[None, :] + 0.5) / max(out_w, 1)
        for ua, ub in force_metal_u_ranges:
            in_u = ((u_grid >= ua) & (u_grid <= ub)).astype(np.float32)
            metal_chroma = np.maximum(metal_chroma, in_u * 0.94)
        metallic = np.clip(metal_chroma * 0.91, 0.0, 0.92).astype(np.float32)

        # Crimson / Indigo / Cream woven trariwe wool detection
        is_crimson = (r_c > 0.34) & ((r_c - g_c) > 0.14)
        is_indigo = (b_c > r_c * 0.92) & (lum < 0.38)
        is_cream_weave = (lum > 0.56) & (sat < 0.28) & (metallic < 0.25)
        weave_mask = np.clip((is_crimson | is_indigo | is_cream_weave).astype(np.float32), 0.0, 1.0)
        if is_shield_or_tapestry:
            weave_mask = np.maximum(weave_mask, (1.0 - metallic) * 0.78)

        # Roughness map: polished/forged metal (0.26..0.31), oiled hardwood (0.41), woven wool & basketry (0.83..0.87)
        roughness = (
            metallic * 0.27
            + (1.0 - metallic) * (weave_mask * 0.84 + (1.0 - weave_mask) * 0.44)
        )
        # Micro-variation from luminance
        roughness = np.clip(roughness + 0.05 * (0.5 - lum), 0.18, 0.92).astype(np.float32)

        # 5. Multi-Scale Tangent Normal Synthesis:
        #    Macro embossed motif edges + crisp woven *trariwe* warp/weft thread relief + library wood/steel micro-normals!
        v_grid = (np.arange(out_h, dtype=np.float32)[:, None] + 0.5) / max(out_h, 1)
        TAU = 2.0 * math.pi
        warp = 0.5 + 0.5 * np.sin(TAU * u_grid * (out_w / 5.5))
        weft = 0.5 + 0.5 * np.sin(TAU * v_grid * (out_h / 5.5))
        weave_hgt = 0.55 * warp + 0.45 * weft

        # High-pass luminance relief from artwork (embosses stepped diamonds, mole claws, fur tufts, fretwork engraving!)
        lum_hi = lum - gaussian_filter(lum, sigma=3.5)
        hgt_comp = np.clip(0.50 + 1.35 * lum_hi + 0.14 * weave_mask * (weave_hgt - 0.5), 0.0, 1.0)
        nrm_art = _sobel_height_to_normal(hgt_comp.astype(np.float32), strength=3.4)

        # Blend library hammered steel normal on metal pixels & wood/reed normal on non-metal pixels
        lib_steel = load_library_pbr("metal.steel.hammered", size=256)
        lib_wood = load_library_pbr("straw.reed.plaited" if is_shield_or_tapestry else "wood.mahogany", size=256)
        if lib_steel is not None and lib_steel.get("normal_xyz") is not None:
            n_st = _tile_sample_2d(lib_steel["normal_xyz"], out_h, out_w, max(1.0, out_w / 180.0), max(1.0, out_h / 180.0))
            nrm_art = np.where(metallic[..., None] > 0.4, _blend_rnm(nrm_art, n_st, 0.55), nrm_art)
        if lib_wood is not None and lib_wood.get("normal_xyz") is not None:
            n_wd = _tile_sample_2d(lib_wood["normal_xyz"], out_h, out_w, max(1.0, out_w / 160.0), max(1.0, out_h / 160.0))
            nrm_art = np.where(metallic[..., None] <= 0.4, _blend_rnm(nrm_art, n_wd, 0.45), nrm_art)

        nrm_art /= np.maximum(np.linalg.norm(nrm_art, axis=-1, keepdims=True), 1e-6)
        ao_det = np.clip(0.88 + 0.28 * lum_hi, 0.62, 1.0).astype(np.float32)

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
            alb = np.clip(alb * cm, 0.0, 1.0)
        if lib.get("normal_xyz") is not None:
            ln = _tile_sample_2d(lib["normal_xyz"], out_h, out_w, rep_u, rep_v)
            nrm = _blend_rnm(nrm, ln, 0.85)
            # Subtle luminance grain from normal Z/X so wood grain and hammered steel facets read in diffuse/specular!
            grain = 0.90 + 0.18 * np.clip(ln[..., 0] * 0.5 + 0.5, 0.0, 1.0)
            alb = np.clip(alb * grain[..., None], 0.0, 1.0)
        if lib.get("roughness") is not None:
            lr = _tile_sample_2d(lib["roughness"], out_h, out_w, rep_u, rep_v)
            rgh = np.clip(0.62 * rgh + 0.38 * lr, 0.12, 0.95)
        if lib.get("ao") is not None:
            la = _tile_sample_2d(lib["ao"], out_h, out_w, rep_u, rep_v)
            ao = np.clip(0.35 + 0.65 * la, 0.50, 1.0)

    if extra_relief == "coiled_cane":
        v = (np.arange(out_h, dtype=np.float32)[:, None] + 0.5) / max(out_h, 1)
        u = (np.arange(out_w, dtype=np.float32)[None, :] + 0.5) / max(out_w, 1)
        coils = 0.5 + 0.5 * np.sin(2.0 * math.pi * v * 9.0)
        bind = 0.5 + 0.5 * np.sin(2.0 * math.pi * u * 28.0)
        hgt = np.clip(0.65 * coils + 0.35 * bind, 0.0, 1.0).astype(np.float32)
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(hgt, 3.0), 0.75)
        alb = np.clip(alb * (0.84 + 0.28 * coils[..., None]), 0.0, 1.0)
        ao = np.clip(ao * (0.76 + 0.24 * coils), 0.45, 1.0)
    elif extra_relief == "rawhide_cord":
        v = (np.arange(out_h, dtype=np.float32)[:, None] + 0.5) / max(out_h, 1)
        u = (np.arange(out_w, dtype=np.float32)[None, :] + 0.5) / max(out_w, 1)
        strands = np.abs(np.sin(math.pi * (v * 8.0 + u * 2.0))) ** 0.65
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(strands.astype(np.float32), 2.8), 0.70)
        alb = np.clip(alb * (0.85 + 0.24 * strands[..., None]), 0.0, 1.0)
        ao = np.clip(ao * (0.78 + 0.22 * strands), 0.48, 1.0)
    elif extra_relief == "hawk_vane":
        v = (np.arange(out_h, dtype=np.float32)[:, None] + 0.5) / max(out_h, 1)
        u = (np.arange(out_w, dtype=np.float32)[None, :] + 0.5) / max(out_w, 1)
        # Authentic barred hawk feather stripes + diagonal barbules!
        bars = 0.5 + 0.5 * np.cos(2.0 * math.pi * (v * 7.5 + 0.12 * np.sin(math.pi * u)))
        barbs = 0.5 + 0.5 * np.sin(2.0 * math.pi * (v * 46.0 - u * 18.0))
        dark_col = np.asarray(srgb_hex_to_lin("#2b1e16"), dtype=np.float32)
        buff_col = np.asarray(srgb_hex_to_lin("#cbb089"), dtype=np.float32)
        t_bar = np.clip((bars - 0.25) / 0.50, 0.0, 1.0)[..., None]
        alb = (dark_col[None, None, :] * (1.0 - t_bar) + buff_col[None, None, :] * t_bar) * (0.88 + 0.18 * barbs[..., None])
        nrm = _blend_rnm(nrm, _sobel_height_to_normal(barbs.astype(np.float32), 2.6), 0.80)
        ao = np.clip(0.80 + 0.20 * barbs, 0.60, 1.0).astype(np.float32)

    return {"albedo_lin": alb, "normal_xyz": nrm, "roughness": rgh, "metallic": met, "ao": ao}


# Standard 5-Band 1024x1024 Atlas Layout per Prop:
#   Band 0 (Hero Orthographic Panel): y in [0 .. 576)    -> UV v in [0.004, 0.558]
#   Band 1 (Oiled Andean Hardwood):   y in [576 .. 688)  -> UV v in [0.568, 0.666]
#   Band 2 (Coiled Cane / Rawhide):   y in [688 .. 800)  -> UV v in [0.678, 0.775]
#   Band 3 (Forged Steel / Silver):   y in [800 .. 912)  -> UV v in [0.787, 0.885]
#   Band 4 (Accent: Leather/Stone/Vane): y in [912..1024)-> UV v in [0.896, 0.994]
UV_HERO   = (0.004, 0.004, 0.996, 0.558)
UV_WOOD   = (0.010, 0.568, 0.990, 0.666)
UV_CANE   = (0.010, 0.678, 0.990, 0.775)
UV_STEEL  = (0.010, 0.787, 0.990, 0.885)
UV_ACCENT = (0.010, 0.896, 0.990, 0.994)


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
    force_metal_u_ranges: Sequence[Tuple[float, float]] = (),
    is_shield_or_tapestry: bool = False,
    wood_hex: str = "#6a3c22",
    cane_hex: str = "#b88a52",
    cane_relief: str = "rawhide_cord",
    steel_hex: str = "#b9bfc6",
    steel_rough: float = 0.27,
    steel_metal: float = 0.91,
    accent_lib: str = "leather.cuir_bouilli",
    accent_hex: str = "#5b351e",
    accent_rough: float = 0.52,
    accent_metal: float = 0.0,
    accent_relief: str = "",
) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Assemble full `1024x1024` `(albedo_lin, normal_xyz, orm_1024)` for a Mole Tribe prop."""
    H = W = TEX_SIZE
    alb = np.zeros((H, W, 3), dtype=np.float32)
    nrm = np.zeros((H, W, 3), dtype=np.float32)
    nrm[..., 2] = 1.0
    orm = np.zeros((H, W, 3), dtype=np.float32)
    orm[..., 0] = 1.0
    orm[..., 1] = 0.65

    strips = [
        (0, 576, extractor.extract_panel(panel_key, W, 576, force_metal_u_ranges=force_metal_u_ranges, is_shield_or_tapestry=is_shield_or_tapestry)),
        (576, 688, make_library_strip("wood.mahogany", wood_hex, W, 112, roughness=0.41, metallic=0.0, rep_u=5.0, rep_v=1.2)),
        (688, 800, make_library_strip("straw.reed.plaited" if cane_relief == "coiled_cane" else "armor.lamellar.rawhide", cane_hex, W, 112, roughness=0.64, metallic=0.0, rep_u=6.0, rep_v=1.5, extra_relief=cane_relief)),
        (800, 912, make_library_strip("metal.steel.hammered", steel_hex, W, 112, roughness=steel_rough, metallic=steel_metal, rep_u=4.0, rep_v=1.2)),
        (912, 1024, make_library_strip(accent_lib, accent_hex, W, 112, roughness=accent_rough, metallic=accent_metal, rep_u=4.0, rep_v=1.2, extra_relief=accent_relief)),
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

            # Splat vertex AO softly into 512x512 UV grid where AO < 0.96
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
) -> Dict[str, Any]:
    """Pack binary glTF 2.0 (`<= 580 KB`) with 1K JPEG Q95 Albedo/Normal + 512 ORM (4:4:4) + Lengyel `TANGENT`s."""
    GODOT_PROPS_DIR.mkdir(parents=True, exist_ok=True)
    P, N, UV, T, AO_B = mesh.finalize()
    TAN = compute_lengyel_tangents(P, N, UV, T)
    orm_512 = bake_prop_3d_ao_into_orm(P, N, UV, AO_B, orm_1024)

    srgb_u8 = np.rint(np.power(np.clip(alb_lin, 0.0, 1.0), 1.0 / 2.2) * 255.0).astype(np.uint8)
    nrm_u8 = np.rint(np.clip(nrm_xyz * 0.5 + 0.5, 0.0, 1.0) * 255.0).astype(np.uint8)
    orm_u8 = np.rint(np.clip(orm_512, 0.0, 1.0) * 255.0).astype(np.uint8)

    alb_pil = Image.fromarray(srgb_u8, "RGB")
    nrm_pil = Image.fromarray(nrm_u8, "RGB")
    orm_pil = Image.fromarray(orm_u8, "RGB")

    # Quality ladder starting at strict Q95/Q95/Q95 and guaranteeing <= 580 KB
    q_steps = [
        (95, 95, 95, 0.0),
        (93, 92, 92, 0.30),
        (90, 88, 90, 0.42),
        (87, 84, 86, 0.52),
        (85, 80, 84, 0.62),
        (82, 76, 80, 0.72),
        (79, 73, 78, 0.80),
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
            "asset": {"version": "2.0", "generator": "Krator Mole Tribe Hybrid 2D-to-3D Compiler"},
            "scene": 0,
            "scenes": [{"nodes": [0]}],
            "nodes": [{"name": prop_id, "mesh": 0}],
            "meshes": [{
                "name": prop_id,
                "primitives": [{
                    "attributes": {"POSITION": ai_p, "NORMAL": ai_n, "TANGENT": ai_t, "TEXCOORD_0": ai_u},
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
    print(f"  [OK] {prop_id:28s} | {rec['hand']} | {rec['kind']:8s} | {len(T):4d} tris | span={span} | {len(glb_bytes)/1024.0:5.1f} KB")
    return rec


# ===========================================================================================================
# 3. LEFT COLUMN — MELEE WEAPONS, SCABBARD, BOW & ARROW (7 PROPS)
# ===========================================================================================================

def _add_rawhide_whipping_rings(
    mesh: SculptMesh,
    y_start: float,
    y_end: float,
    rx_base: float,
    rz_base: float,
    n_turns: int = 6,
    r_cord: float = 0.0036,
    uv_rect: Tuple[float, float, float, float] = UV_CANE,
) -> None:
    """Add real 3D multi-turn rawhide cord whipping rings around a haft/collar."""
    ys = np.linspace(y_start, y_end, n_turns)
    for y_c in ys:
        ring_pts = []
        for k in range(17):
            ang = k * (2.0 * math.pi / 16.0)
            ring_pts.append([math.cos(ang) * (rx_base + r_cord * 0.65), y_c, math.sin(ang) * (rz_base + r_cord * 0.65)])
        mesh.add_tube_path(ring_pts, r_cord, uv_rect, n_sides=8, cap_ends=False, ao_bias=0.88)


def build_mole_spear(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """1. `mole_spear.glb`: ~1.95 m hardwood shaft, 3 raised trariwe textile bands, 3D criss-cross rawhide collar, 4-bevel steel leaf head."""
    mesh = SculptMesh()
    y_butt, y_tip = -0.72, 1.23  # Total 1.95 m

    # Oiled hardwood shaft (`-0.72 .. +0.88`)
    shaft_stations = [
        (-0.720, 0.003, 0.003),
        (-0.712, 0.0135, 0.0135),
        (-0.660, 0.0142, 0.0142),
        (-0.200, 0.0155, 0.0155),
        (0.250, 0.0160, 0.0160),
        (0.660, 0.0162, 0.0162),
        (0.875, 0.0185, 0.0185),
    ]
    mesh.add_lathe_y(shaft_stations, UV_WOOD, n_seg=18, crease_deg=55.0)

    # 3 Raised Woven Stepped-Diamond Trariwe Grip Bands (exact horizontal stations in `spear_front`: u in [0.06..0.14], [0.27..0.49], [0.64..0.71])
    trariwe_bands = [
        (-0.625, -0.470, 0.055, 0.140, 0.0158),  # Butt band
        (-0.215, +0.215, 0.268, 0.492, 0.0174),  # Wide central stepped-diamond grip sleeve
        (+0.520, +0.660, 0.638, 0.712, 0.0178),  # Fore-grip crimson/indigo band
    ]
    for yb0, yb1, ua, ub, r_b in trariwe_bands:
        st = [
            (yb0, r_b - 0.0014, r_b - 0.0014),
            (yb0 + 0.008, r_b, r_b),
            (0.5 * (yb0 + yb1), r_b + 0.0004, r_b + 0.0004),
            (yb1 - 0.008, r_b, r_b),
            (yb1, r_b - 0.0014, r_b - 0.0014),
        ]
        mesh.add_lathe_y(st, hero_sub_uv(ua, ub, 0.24, 0.76), n_seg=20, ortho_uv_y_span=(yb0, yb1), ao_bias=0.95)

    # Sculpted Rawhide Socket Collar (`y in [0.660, 0.880]`) + Real 3D Criss-Crossing Rawhide Lashings!
    collar_st = [
        (0.660, 0.0168, 0.0168),
        (0.710, 0.0185, 0.0185),
        (0.805, 0.0205, 0.0205),
        (0.855, 0.0235, 0.0235),
        (0.882, 0.0195, 0.0195),
    ]
    mesh.add_lathe_y(collar_st, UV_CANE, n_seg=18, ao_bias=0.90)
    _add_rawhide_whipping_rings(mesh, 0.665, 0.695, 0.0172, 0.0172, n_turns=4, r_cord=0.0028)
    _add_rawhide_whipping_rings(mesh, 0.818, 0.872, 0.0218, 0.0218, n_turns=6, r_cord=0.0034)

    # 4 Helical Criss-Cross Rawhide Thongs (`y in [0.695, 0.820]`)
    for sgn in (-1.0, 1.0):
        for phase in (0.0, math.pi):
            pts_h = []
            for k in range(15):
                t = k / 14.0
                yy = 0.695 + t * (0.820 - 0.695)
                rr = 0.0185 + t * 0.0028 + 0.0022
                ang = phase + sgn * t * 2.2 * math.pi
                pts_h.append([math.cos(ang) * rr, yy, math.sin(ang) * rr])
            mesh.add_tube_path(pts_h, 0.0028, UV_CANE, n_sides=7, cap_ends=True, ao_bias=0.86)

    # Forged Steel Conical Socket (`y in [0.878, 0.940]`) + Crisp 4-Bevel Diamond-Section Leaf Spearhead (`y in [0.932, 1.230]`)
    # Wide blade flats face +-X (normals +-X), sharp cutting edges along +-Z (`wz`), central midrib spine along +-X (`tx`)!
    mesh.add_lathe_y(
        [(0.878, 0.0192, 0.0192), (0.910, 0.0155, 0.0155), (0.942, 0.0120, 0.0135)],
        UV_STEEL,
        n_seg=16,
        crease_deg=45.0,
    )
    leaf_stations = [
        # (y, half_width_z, midrib_half_thick_x)
        (0.932, 0.013, 0.0105),
        (0.960, 0.036, 0.0115),
        (0.992, 0.045, 0.0112),
        (1.045, 0.039, 0.0098),
        (1.115, 0.027, 0.0076),
        (1.180, 0.013, 0.0046),
        (1.230, 0.0008, 0.0008),
    ]
    R_b = len(leaf_stations)
    pts_b = np.zeros((R_b, 5, 3), dtype=np.float32)
    uvs_b = np.zeros((R_b, 5, 2), dtype=np.float32)
    u0, v0, u1, v1 = hero_sub_uv(0.835, 0.995, 0.08, 0.92)
    for i, (yv, hz, hx) in enumerate(leaf_stations):
        tu = (yv - 0.932) / (1.230 - 0.932)
        ring = [(0.0, yv, +hz), (+hx, yv, 0.0), (0.0, yv, -hz), (-hx, yv, 0.0), (0.0, yv, +hz)]
        v_map = [0.08, 0.50, 0.92, 0.50, 0.08]
        for j in range(5):
            pts_b[i, j] = ring[j]
            uvs_b[i, j] = (u0 + tu * (u1 - u0), v0 + v_map[j] * (v1 - v0))
    # Low crease_deg=22 deg keeps all 4 diamond bevel planes & central midrib razor-sharp!
    mesh.add_grid(pts_b, uvs_b, crease_deg=22.0, ao_bias=0.98)

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "spear_front",
        force_metal_u_ranges=[(0.83, 1.00)],
        wood_hex="#6c3d22",
        cane_hex="#b5894f",
        steel_hex="#c2c8cf",
        steel_rough=0.27,
        steel_metal=0.91,
    )
    return pack_native_prop_glb(
        "mole_spear",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Mole Tribe Trariwe-Wrapped Leaf Spear",
            "hand": "R",
            "kind": "spear",
            "subkind": "polearm",
            "support": [0.0, 0.25, 0.0, 0.0, 0.66, 0.0],
            "blade": [0.89, 1.23],
        },
    )


def build_mole_macana_club(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """2. `mole_macana_club.glb`: Flared pommel, trariwe grip, carved mole collar, 3D rawhide ring, 8-facet polyhedral war-club head."""
    mesh = SculptMesh()

    # 1. Flared Mushroom Hardwood Pommel + Tapered Haft Core (`y in [-0.190, +0.365]`)
    pommel_haft = [
        (-0.190, 0.004, 0.004),
        (-0.184, 0.019, 0.024),
        (-0.168, 0.025, 0.032),  # Flared mushroom cap (`rz=0.032` FRONT, `rx=0.025` flatter SIDE!)
        (-0.150, 0.019, 0.023),
        (-0.142, 0.017, 0.020),
        (+0.055, 0.017, 0.020),
        (+0.062, 0.0185, 0.0225),
        (+0.185, 0.0195, 0.0240),
        (+0.248, 0.0190, 0.0225),
        (+0.315, 0.0210, 0.0255),
        (+0.368, 0.0235, 0.0290),
    ]
    mesh.add_lathe_y(pommel_haft, UV_WOOD, n_seg=20, crease_deg=46.0)

    # 2. Raised Woven Stepped-Diamond Trariwe Grip (`y in [-0.142, +0.056]`, `u in [0.065, 0.305]` of `macana_front`)
    grip_st = [
        (-0.142, 0.0172, 0.0202),
        (-0.134, 0.0188, 0.0220),
        (-0.045, 0.0192, 0.0224),
        (+0.048, 0.0188, 0.0220),
        (+0.056, 0.0174, 0.0204),
    ]
    mesh.add_lathe_y(grip_st, hero_sub_uv(0.065, 0.305, 0.28, 0.72), n_seg=22, ortho_uv_y_span=(-0.142, 0.056), ao_bias=0.95)

    # 3. Pyrographed / Carved Emerging-Mole Collar Band (`y in [+0.056, +0.188]`, `u in [0.308, 0.478]` of `macana_front`)
    mole_collar = [
        (0.056, 0.0184, 0.0222),
        (0.065, 0.0198, 0.0242),
        (0.122, 0.0204, 0.0250),
        (0.180, 0.0198, 0.0242),
        (0.188, 0.0186, 0.0225),
    ]
    mesh.add_lathe_y(mole_collar, hero_sub_uv(0.308, 0.478, 0.26, 0.74), n_seg=24, ortho_uv_y_span=(0.056, 0.188), ao_bias=0.95)

    # 4. Sculpted 3D Multi-Turn Rawhide Whipping Ring (`y in [0.190, 0.248]`)
    _add_rawhide_whipping_rings(mesh, 0.192, 0.246, 0.0195, 0.0235, n_turns=7, r_cord=0.0038)

    # 5. Signature Chiseled 8-Facet Polyhedral Hardwood War-Club Head (`y in [0.355, 0.672]`)
    # Exact FRONT (`hz` half-height) & flatter SIDE (`hx` half-thickness) profiles from `macana_front` + `macana_side`!
    # 8-vertex chiseled cross-section per station -> crisp planar facets when split at crease_deg=22 deg!
    head_stations = [
        # (y, hx_side, hz_front, bevel_frac)
        (0.355, 0.023, 0.029, 0.52),  # Neck transition
        (0.435, 0.033, 0.054, 0.46),  # Lower faceted shoulder ridge
        (0.495, 0.035, 0.051, 0.42),  # Slight waist facet Plane
        (0.575, 0.043, 0.072, 0.44),  # Main wide lozenge facet apex!
        (0.658, 0.026, 0.044, 0.48),  # Tapered blunt strike crown rim
        (0.672, 0.002, 0.003, 0.50),  # Closed flat terminal strike face
    ]
    R_h = len(head_stations)
    pts_h = np.zeros((R_h, 9, 3), dtype=np.float32)
    uvs_h = np.zeros((R_h, 9, 2), dtype=np.float32)
    u0, v0, u1, v1 = hero_sub_uv(0.640, 0.992, 0.05, 0.95)
    for i, (yv, hx, hz, bf) in enumerate(head_stations):
        tu = np.clip((yv - 0.355) / (0.672 - 0.355), 0.0, 1.0)
        # 8 sharp octagonal/lozenge vertices: top edge (+Z), upper-front bevel, center ridge (+X), lower-front bevel, bottom edge (-Z), ...
        ring = [
            (0.0, yv, +hz),
            (+hx * 0.74, yv, +hz * bf),
            (+hx, yv, 0.0),
            (+hx * 0.74, yv, -hz * bf),
            (0.0, yv, -hz),
            (-hx * 0.74, yv, -hz * bf),
            (-hx, yv, 0.0),
            (-hx * 0.74, yv, +hz * bf),
            (0.0, yv, +hz),
        ]
        v_coords = [0.06, 0.26, 0.50, 0.74, 0.94, 0.74, 0.50, 0.26, 0.06]
        for j in range(9):
            pts_h[i, j] = ring[j]
            uvs_h[i, j] = (u0 + tu * (u1 - u0), v0 + v_coords[j] * (v1 - v0))
    mesh.add_grid(pts_h, uvs_h, crease_deg=20.0, ao_bias=0.97)

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "macana_front",
        wood_hex="#734124",
        cane_hex="#bfa06c",
    )
    return pack_native_prop_glb(
        "mole_macana_club",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Mole Tribe Faceted Hardwood Macana War-Club",
            "hand": "R",
            "kind": "mace",
            "blade": [0.35, 0.67],
        },
    )


def build_mole_clava(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """3. `mole_clava.glb`: Bulbous pommel, carved mole + trariwe grip, rawhide neck, pecked river-granite head + 3D rawhide cross-thongs."""
    mesh = SculptMesh()

    # 1. Bulbous Hardwood Pommel + Tapered Shaft (`y in [-0.180, +0.430]`)
    shaft_st = [
        (-0.180, 0.004, 0.004),
        (-0.172, 0.020, 0.022),
        (-0.154, 0.025, 0.027),  # Rounded bulbous pommel
        (-0.136, 0.017, 0.018),
        (-0.020, 0.018, 0.019),
        (+0.135, 0.018, 0.019),
        (+0.355, 0.019, 0.020),
        (+0.425, 0.028, 0.032),
    ]
    mesh.add_lathe_y(shaft_st, UV_WOOD, n_seg=20, crease_deg=48.0)

    # 2. Carved Emerging-Mole Lower Grip (`y in [-0.134, -0.020]`, `u in [0.082, 0.255]` of `clava_front`)
    mole_grip = [
        (-0.134, 0.0175, 0.0185),
        (-0.126, 0.0192, 0.0205),
        (-0.028, 0.0194, 0.0208),
        (-0.020, 0.0180, 0.0192),
    ]
    mesh.add_lathe_y(mole_grip, hero_sub_uv(0.082, 0.255, 0.30, 0.70), n_seg=22, ortho_uv_y_span=(-0.134, -0.020))

    # 3. Woven Crimson/Indigo/Cream Stepped-Diamond Upper Grip (`y in [-0.020, +0.136]`, `u in [0.258, 0.482]` of `clava_front`)
    trariwe_grip = [
        (-0.020, 0.0180, 0.0192),
        (-0.012, 0.0196, 0.0210),
        (+0.128, 0.0196, 0.0210),
        (+0.136, 0.0180, 0.0192),
    ]
    mesh.add_lathe_y(trariwe_grip, hero_sub_uv(0.258, 0.482, 0.30, 0.70), n_seg=22, ortho_uv_y_span=(-0.020, 0.136))

    # 4. Flared 3D Multi-Turn Rawhide Neck Collar (`y in [+0.355, +0.440]`)
    for k in range(8):
        t = k / 7.0
        yy = 0.358 + t * (0.436 - 0.358)
        rx = 0.0195 + (t ** 1.3) * 0.014
        rz = 0.0210 + (t ** 1.3) * 0.019
        ring_pts = [[math.cos(a) * (rx + 0.003), yy, math.sin(a) * (rz + 0.003)] for a in np.linspace(0.0, 2.0 * math.pi, 17)]
        mesh.add_tube_path(ring_pts, 0.0044, UV_CANE, n_sides=8, cap_ends=False, ao_bias=0.86)

    # 5. Sculpted 3D Pecked Grey-Brown River-Granite Cobble Macehead (`y in [+0.422, +0.622]`)
    # Uses `UV_ACCENT` (`rock.granite.tor`, `rough=0.86, metal=0.0`) with subtle organic cobble facets!
    yc_stone = 0.522
    ry_stone = 0.100
    rx_stone = 0.050  # Flatter SIDE profile (54px)
    rz_stone = 0.072  # Broader FRONT profile (79px)

    def _stone_surf(phi: float, theta: float) -> np.ndarray:
        # Deterministic natural river-cobble asymmetry & pecked facets (zero random jitter!)
        undul = (
            1.0
            + 0.055 * math.cos(3.0 * theta + 0.6) * math.sin(phi)
            + 0.042 * math.sin(2.0 * phi + 2.0 * theta)
            - 0.035 * math.cos(4.0 * theta - 0.4) * (math.sin(phi) ** 2)
        )
        sy = math.cos(phi)
        sr = math.sin(phi)
        # Slightly wider toward top half of cobble matching `clava_front`
        swell = 1.0 + 0.09 * sy
        px = sr * math.cos(theta) * rx_stone * swell * undul
        py = yc_stone - sy * ry_stone * (0.96 if sy > 0 else 1.04)
        pz = sr * math.sin(theta) * rz_stone * swell * undul
        return np.array([px, py, pz], dtype=np.float64)

    n_phi, n_th = 16, 26
    pts_st = np.zeros((n_phi, n_th + 1, 3), dtype=np.float32)
    uvs_st = np.zeros((n_phi, n_th + 1, 2), dtype=np.float32)
    au0, av0, au1, av1 = UV_ACCENT
    for i in range(n_phi):
        phi = 0.03 + (math.pi - 0.06) * (i / (n_phi - 1))
        tv = i / (n_phi - 1)
        for j in range(n_th + 1):
            th = (j % n_th) * (2.0 * math.pi / n_th)
            pts_st[i, j] = _stone_surf(phi, th)
            uvs_st[i, j] = (au0 + (j / float(n_th)) * (au1 - au0), av0 + tv * (av1 - av0))
    mesh.add_grid(pts_st, uvs_st, flip=True, crease_deg=38.0, ao_bias=0.94)

    # 6. Real 3D Raised Rawhide Cross-Thongs Hugging the Granite Cobble!
    # 4 diagonal X-cradle thongs wrapping from the rawhide neck collar (`phi ~ 0.22`) across the crown (`phi ~ pi`) to the opposite neck!
    thong_angles = [
        (0.35, 0.35 + math.pi + 0.42),
        (-0.35, -0.35 + math.pi - 0.42),
        (math.pi - 0.35, -0.35 - 0.42),
        (math.pi + 0.35, 0.35 + 0.42),
    ]
    for th_a, th_b in thong_angles:
        t_pts = []
        for k in range(23):
            u = k / 22.0
            # Sweep from neck (`u=0`), up over crown (`u=0.5`), down to opposite neck (`u=1`)
            if u <= 0.5:
                phi = 0.20 + (u / 0.5) * (math.pi - 0.20)
                th = th_a + (u / 0.5) * 0.22
            else:
                v = (u - 0.5) / 0.5
                phi = math.pi - v * (math.pi - 0.20)
                th = th_b - (1.0 - v) * 0.22
            sp = _stone_surf(phi, th)
            n_out = sp - np.array([0.0, yc_stone, 0.0])
            n_out /= max(float(np.linalg.norm(n_out)), 1e-9)
            t_pts.append(sp + n_out * 0.0040)
        mesh.add_tube_path(t_pts, 0.0052, UV_CANE, n_sides=8, cap_ends=True, ao_bias=0.86)

    # Plus 1 equatorial rawhide cinch strap locking the cross-thongs mid-stone!
    eq_pts = []
    for k in range(29):
        th = (k % 28) * (2.0 * math.pi / 28.0)
        sp = _stone_surf(0.54 * math.pi, th)
        n_out = sp - np.array([0.0, yc_stone, 0.0])
        n_out /= max(float(np.linalg.norm(n_out)), 1e-9)
        eq_pts.append(sp + n_out * 0.0044)
    mesh.add_tube_path(eq_pts, 0.0048, UV_CANE, n_sides=8, cap_ends=False, ao_bias=0.86)

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "clava_front",
        wood_hex="#6e3e22",
        cane_hex="#c6a46c",
        accent_lib="rock.granite.tor",
        accent_hex="#736b63",
        accent_rough=0.86,
        accent_metal=0.0,
    )
    return pack_native_prop_glb(
        "mole_clava",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Mole Tribe Rawhide-Bound Granite Clava Mace",
            "hand": "R",
            "kind": "mace",
            "blade": [0.40, 0.62],
        },
    )


def build_mole_short_sword(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """4. `mole_short_sword.glb`: Gadrooned silver-pewter pommel, trariwe grip, engraved bolster, gladius steel blade w/ 3D fuller."""
    mesh = SculptMesh()

    # 1. Gadrooned / Fluted Silver-Pewter Bulbous Pommel (`y in [-0.145, -0.094]`, `metal=0.88, rough=0.30`)
    pom_rings = [
        (-0.145, 0.002, 0.002),
        (-0.140, 0.012, 0.015),
        (-0.128, 0.021, 0.027),
        (-0.112, 0.022, 0.028),
        (-0.098, 0.016, 0.021),
        (-0.093, 0.014, 0.019),
    ]
    n_seg = 24
    pts_p = np.zeros((len(pom_rings), n_seg + 1, 3), dtype=np.float32)
    uvs_p = np.zeros((len(pom_rings), n_seg + 1, 2), dtype=np.float32)
    su0, sv0, su1, sv1 = hero_sub_uv(0.005, 0.088, 0.12, 0.88)
    for i, (yv, rx, rz) in enumerate(pom_rings):
        tu = (yv - (-0.145)) / (-0.093 - (-0.145))
        gadroon_w = math.sin(math.pi * np.clip(tu, 0.0, 1.0))
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            flute = 1.0 + 0.065 * gadroon_w * math.cos(12.0 * ang)
            pts_p[i, j] = (math.cos(ang) * rx * flute, yv, math.sin(ang) * rz * flute)
            uvs_p[i, j] = (su0 + tu * (su1 - su0), sv0 + (0.5 - 0.45 * math.sin(ang)) * (sv1 - sv0))
    mesh.add_grid(pts_p, uvs_p, crease_deg=38.0, ao_bias=0.95)

    # 2. Woven Crimson/Indigo/Cream Stepped-Diamond Grip (`y in [-0.093, +0.048]`, `u in [0.090, 0.305]` of `sword_front`)
    grip_st = [
        (-0.093, 0.0142, 0.0192),
        (-0.082, 0.0155, 0.0212),
        (-0.022, 0.0164, 0.0224),
        (+0.038, 0.0156, 0.0214),
        (+0.048, 0.0148, 0.0202),
    ]
    mesh.add_lathe_y(grip_st, hero_sub_uv(0.090, 0.305, 0.18, 0.82), n_seg=22, ortho_uv_y_span=(-0.093, 0.048), ao_bias=0.96)

    # 3. Straight Engraved Silver-Pewter Collar Bolster Guard (`y in [+0.048, +0.084]`, `u in [0.308, 0.365]`)
    mesh.add_oriented_box(
        center=(0.0, 0.066, 0.0),
        ax_u=(0.0, 1.0, 0.0),
        ax_v=(0.0, 0.0, 1.0),
        ax_w=(1.0, 0.0, 0.0),
        half_uvw=(0.018, 0.029, 0.0165),
        uv_rect=hero_sub_uv(0.308, 0.365, 0.08, 0.92),
        camber_fn=lambda u, v: 0.0022 * (1.0 - (v / 0.029) ** 2),
        subdiv_uv=(4, 7),
        crease_deg=28.0,
        ao_bias=0.94,
    )

    # 4. Crisp 3D Double-Edged Gladius/Leaf Steel Blade with Recessed Central Fuller (`y in [+0.082, +0.495]`)
    # 10-point cross-section per station: razor +Z edge -> upper bevel shoulder -> recessed concave fuller -> lower bevel shoulder -> razor -Z edge!
    blade_stations = [
        # (y, half_width_z, bevel_thick_x, fuller_depth_x)
        (0.082, 0.0235, 0.0058, 0.0024),
        (0.115, 0.0228, 0.0056, 0.0025),
        (0.220, 0.0222, 0.0053, 0.0024),
        (0.335, 0.0230, 0.0050, 0.0021),  # Subtle leaf swell before spear-point taper!
        (0.395, 0.0205, 0.0046, 0.0010),  # Fuller terminates cleanly into diamond point!
        (0.450, 0.0135, 0.0034, 0.0000),
        (0.482, 0.0055, 0.0018, 0.0000),
        (0.495, 0.0005, 0.0004, 0.0000),
    ]
    R_bl = len(blade_stations)
    C_bl = 11
    pts_bl = np.zeros((R_bl, C_bl, 3), dtype=np.float32)
    uvs_bl = np.zeros((R_bl, C_bl, 2), dtype=np.float32)
    bu0, bv0, bu1, bv1 = UV_STEEL
    for i, (yv, hz, tx, fd) in enumerate(blade_stations):
        tu = (yv - 0.082) / (0.495 - 0.082)
        fx = max(0.0010, tx - fd)  # Recessed fuller floor thickness
        fz = hz * 0.28             # Fuller half-width
        sz = hz * 0.48             # Bevel ridge half-width
        ring = [
            (0.0, yv, +hz),        # 0: +Z cutting edge
            (+tx, yv, +sz),        # 1: +X upper bevel ridge
            (+fx, yv, +fz),        # 2: +X fuller upper floor
            (+fx, yv, -fz),        # 3: +X fuller lower floor
            (+tx, yv, -sz),        # 4: +X lower bevel ridge
            (0.0, yv, -hz),        # 5: -Z cutting edge
            (-tx, yv, -sz),        # 6: -X lower bevel ridge
            (-fx, yv, -fz),        # 7: -X fuller lower floor
            (-fx, yv, +fz),        # 8: -X fuller upper floor
            (-tx, yv, +sz),        # 9: -X upper bevel ridge
            (0.0, yv, +hz),        # 10: wrap to +Z cutting edge
        ]
        for j in range(C_bl):
            pts_bl[i, j] = ring[j]
            uvs_bl[i, j] = (bu0 + tu * (bu1 - bu0), bv0 + (j / float(C_bl - 1)) * (bv1 - bv0))
    mesh.add_grid(pts_bl, uvs_bl, crease_deg=22.0, ao_bias=0.97)

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "sword_front",
        force_metal_u_ranges=[(0.0, 0.09), (0.305, 1.00)],
        steel_hex="#c6ccd2",
        steel_rough=0.25,
        steel_metal=0.92,
    )
    return pack_native_prop_glb(
        "mole_short_sword",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Mole Tribe Trariwe-Hilt Gladius Short Sword",
            "hand": "R",
            "kind": "sword",
            "sheath": "mole_short_sword_scabbard",
            "blade": [0.084, 0.495],
        },
    )


def build_mole_short_sword_scabbard(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """5. `mole_short_sword_scabbard.glb`: Mouth `[0,+0.045,0]`, chape `-Y`, silver locket & chape, mole tapestry, 2 3D leather belt-loops on `-Z`."""
    mesh = SculptMesh()
    # Scabbard spans y in [-0.455 (chape tip) .. +0.045 (throat mouth)]
    # In `scabbard_side` (387x69): belt loops protrude upward on top ~14px (`v in [0.0..0.22]`), scabbard body fills `v in [0.21..0.98]`!
    body_stations = [
        # (y, half_thick_x, half_width_z)
        (+0.045, 0.004, 0.026),  # Mouth inner lip
        (+0.043, 0.0155, 0.0325),
        (-0.004, 0.0152, 0.0320),
        (-0.008, 0.0138, 0.0308),  # Tapestry body start
        (-0.185, 0.0138, 0.0305),
        (-0.345, 0.0128, 0.0282),
        (-0.365, 0.0138, 0.0292),  # Raised silver chape collar
        (-0.415, 0.0102, 0.0195),
        (-0.446, 0.0055, 0.0075),
        (-0.455, 0.0025, 0.0025),  # Chape finial button
    ]
    R_s = len(body_stations)
    n_seg = 24
    pts_s = np.zeros((R_s, n_seg + 1, 3), dtype=np.float32)
    uvs_s = np.zeros((R_s, n_seg + 1, 2), dtype=np.float32)
    hu0, hv0, hu1, hv1 = hero_sub_uv(0.005, 0.995, 0.22, 0.97)
    for i, (yv, rx, rz) in enumerate(body_stations):
        # y=+0.045 -> u=0.0 (left throat locket), y=-0.455 -> u=1.0 (right pointed chape)!
        tu = np.clip((0.045 - yv) / (0.045 - (-0.455)), 0.0, 1.0)
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            pts_s[i, j] = (math.cos(ang) * rx, yv, math.sin(ang) * rz)
            # z=-rz (ang=-pi/2) -> top spine edge (v=0.0 of body strip, mole's back & belt-loops!)
            # z=+rz (ang=+pi/2) -> bottom edge (v=1.0 of body strip, earth mound!)
            tv = 0.5 + 0.48 * math.sin(ang)
            uvs_s[i, j] = (hu0 + tu * (hu1 - hu0), hv0 + tv * (hv1 - hv0))
    mesh.add_grid(pts_s, uvs_s, crease_deg=42.0, ao_bias=0.96)

    # Raised 3D Silver Throat Locket Rim & Foliate Chape Collar Ridges for unmistakable physical step!
    for y_rim, rx_r, rz_r in [(0.041, 0.0164, 0.0335), (-0.003, 0.0162, 0.0332), (-0.366, 0.0145, 0.0300)]:
        ring_p = [[math.cos(a) * rx_r, y_rim, math.sin(a) * rz_r] for a in np.linspace(0.0, 2.0 * math.pi, 21)]
        mesh.add_tube_path(ring_p, 0.0022, UV_STEEL, n_sides=8, cap_ends=False, ao_bias=0.90)

    # Two Real 3D Looped Brown Saddle-Leather Belt-Suspension Straps + Silver Dome Rivets along `-Z` Upper Spine!
    # In `scabbard_side`, strap 1 is at u ~ 0.305 (`y = -0.105`) and strap 2 is at u ~ 0.725 (`y = -0.315`)!
    for y_st, rx_b, rz_b in [(-0.105, 0.0144, 0.0312), (-0.312, 0.0135, 0.0294)]:
        # Wrap-around leather band hugging scabbard body (`width_y = 0.024 m`)
        band_st = [
            (y_st - 0.012, rx_b - 0.0005, rz_b - 0.0005),
            (y_st - 0.010, rx_b + 0.0020, rz_b + 0.0020),
            (y_st + 0.010, rx_b + 0.0020, rz_b + 0.0020),
            (y_st + 0.012, rx_b - 0.0005, rz_b - 0.0005),
        ]
        mesh.add_lathe_y(band_st, UV_ACCENT, n_seg=20, crease_deg=36.0, ao_bias=0.90)

        # Real 3D Hollow Belt-Suspension Loop Arch extending out along `-Z` (`z` to `-0.064 m`)!
        loop_path = [
            (+rx_b * 0.82, y_st, -rz_b + 0.002),
            (+0.011, y_st, -rz_b - 0.014),
            (+0.009, y_st, -rz_b - 0.031),
            (0.000, y_st, -rz_b - 0.036),
            (-0.009, y_st, -rz_b - 0.031),
            (-0.011, y_st, -rz_b - 0.014),
            (-rx_b * 0.82, y_st, -rz_b + 0.002),
        ]
        # Flatten tube slightly into a wide leather strap via 2 side-by-side stitched leather tubes forming a 2.2cm wide strap loop!
        for dy_s in (-0.0052, +0.0052):
            lp = [[px, py + dy_s, pz] for (px, py, pz) in loop_path]
            mesh.add_tube_path(lp, 0.0056, UV_ACCENT, n_sides=8, cap_ends=True, ao_bias=0.88)

        # Silver-Pewter Dome Rivets on both `+X` and `-X` faces of the leather suspension tab!
        for sx in (-1.0, 1.0):
            mesh.add_dome_rivet(
                center=(sx * (rx_b + 0.0022), y_st, -rz_b * 0.68),
                axis_out=(sx, 0.0, 0.0),
                radius=0.0048,
                height=0.0032,
                uv_rect=UV_STEEL,
                n_seg=10,
            )

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "scabbard_side",
        force_metal_u_ranges=[(0.0, 0.095), (0.875, 1.00)],
        is_shield_or_tapestry=True,
        steel_hex="#bfc5cc",
        steel_rough=0.28,
        steel_metal=0.90,
        accent_lib="leather.cuir_bouilli",
        accent_hex="#5c331c",
        accent_rough=0.46,
    )
    return pack_native_prop_glb(
        "mole_short_sword_scabbard",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Mole Tribe Tapestry & Repousse Short-Sword Scabbard",
            "hand": "L",
            "kind": "sheath",
            "for_weapon": "mole_short_sword",
        },
    )


def build_mole_bow(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """6. `mole_bow.glb`: Double-reflexed gull-wing wooden bow (`[0,0,0]` at riser, limbs `+-Y`, string `-Z`, ZERO static string!)."""
    mesh = SculptMesh()

    # Trace exact double-reflexed gull-wing centerline `(y, z_center, rx, rz)` symmetric across +-Y:
    half_curve = [
        (0.000, +0.002, 0.0175, 0.0215),  # Thick central riser grip
        (0.085, +0.004, 0.0170, 0.0210),
        (0.165, +0.010, 0.0160, 0.0195),
        (0.245, +0.020, 0.0145, 0.0175),
        (0.335, +0.026, 0.0132, 0.0158),  # Forward gull-wing arch peak (+Z)
        (0.435, +0.014, 0.0120, 0.0142),
        (0.535, -0.018, 0.0108, 0.0126),
        (0.625, -0.056, 0.0098, 0.0114),
        (0.682, -0.076, 0.0092, 0.0106),  # String nock groove (`y=+-0.682, z=-0.076`)!
        (0.704, -0.069, 0.0082, 0.0095),  # Reflexed horn/wood tip curl
        (0.715, -0.062, 0.0025, 0.0025),
    ]
    full_curve = [(0.0, zc, rx, rz) if yv == 0 else (-yv, zc, rx, rz) for (yv, zc, rx, rz) in reversed(half_curve[1:])] + list(half_curve)

    # Build smooth D-section wooden bow stave along curved `(0, y, zc)` spine
    M = len(full_curve)
    n_seg = 18
    pts_b = np.zeros((M, n_seg + 1, 3), dtype=np.float32)
    uvs_b = np.zeros((M, n_seg + 1, 2), dtype=np.float32)
    centers = np.array([[0.0, yv, zc] for (yv, zc, _, _) in full_curve], dtype=np.float64)
    tang = np.zeros_like(centers)
    tang[0] = centers[1] - centers[0]
    tang[-1] = centers[-1] - centers[-2]
    tang[1:-1] = centers[2:] - centers[:-2]
    tang /= np.maximum(np.linalg.norm(tang, axis=1, keepdims=True), 1e-9)

    wu0, wv0, wu1, wv1 = UV_WOOD
    for i, (yv, zc, rx, rz) in enumerate(full_curve):
        t_dir = tang[i]
        n_x = np.array([1.0, 0.0, 0.0])
        b_z = np.cross(t_dir, n_x)
        b_z /= max(float(np.linalg.norm(b_z)), 1e-9)
        tv = (yv + 0.715) / 1.430
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            # Authentic bow D-section: slightly flatter back (+Z), rounded belly (-Z)
            pts_b[i, j] = centers[i] + math.cos(ang) * rx * n_x + math.sin(ang) * rz * b_z
            uvs_b[i, j] = (wu0 + (j / float(n_seg)) * (wu1 - wu0), wv0 + tv * (wv1 - wv0))
    mesh.add_grid(pts_b, uvs_b, crease_deg=52.0)

    # Raised Central Riser Sleeve (Carved Mole Leather `|y| <= 0.105` + Flanking Stepped-Diamond Trariwe Wraps `|y| in [0.105, 0.225]`)
    # Mapped directly to the central riser in `bow_front` (`u in [0.345, 0.655]`)!
    riser_ys = np.linspace(-0.225, +0.225, 25)
    pts_r = np.zeros((len(riser_ys), 23, 3), dtype=np.float32)
    uvs_r = np.zeros((len(riser_ys), 23, 2), dtype=np.float32)
    ru0, rv0, ru1, rv1 = hero_sub_uv(0.345, 0.655, 0.14, 0.62)
    for i, yv in enumerate(riser_ys):
        ay = abs(float(yv))
        zc = float(np.interp(ay, [p[0] for p in half_curve], [p[1] for p in half_curve]))
        rx = float(np.interp(ay, [p[0] for p in half_curve], [p[2] for p in half_curve]))
        rz = float(np.interp(ay, [p[0] for p in half_curve], [p[3] for p in half_curve]))
        lip = 0.0002 if i in (0, len(riser_ys) - 1) else 0.0018
        tu = (yv + 0.225) / 0.450
        for j in range(23):
            ang = (j % 22) * (2.0 * math.pi / 22.0)
            pts_r[i, j] = (math.cos(ang) * (rx + lip), yv, zc + math.sin(ang) * (rz + lip))
            uvs_r[i, j] = (ru0 + tu * (ru1 - ru0), rv0 + (0.5 - 0.45 * math.sin(ang)) * (rv1 - rv0))
    mesh.add_grid(pts_r, uvs_r, crease_deg=48.0, ao_bias=0.95)

    # 3D Multi-Turn Rawhide Whipping Collars flanking riser (`|y| in [0.226, 0.262]`) AND at both nocks (`|y| in [0.640, 0.692]`)!
    for sgn in (-1.0, 1.0):
        for y_a, y_b, n_t, rc in [(0.226, 0.260, 5, 0.0030), (0.640, 0.690, 6, 0.0028)]:
            for y_abs in np.linspace(y_a, y_b, n_t):
                yv = sgn * float(y_abs)
                zc = float(np.interp(y_abs, [p[0] for p in half_curve], [p[1] for p in half_curve]))
                rx = float(np.interp(y_abs, [p[0] for p in half_curve], [p[2] for p in half_curve]))
                rz = float(np.interp(y_abs, [p[0] for p in half_curve], [p[3] for p in half_curve]))
                ring_p = [[math.cos(a) * (rx + rc * 0.65), yv, zc + math.sin(a) * (rz + rc * 0.65)] for a in np.linspace(0.0, 2.0 * math.pi, 15)]
                mesh.add_tube_path(ring_p, rc, UV_CANE, n_sides=7, cap_ends=False, ao_bias=0.88)

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "bow_front",
        wood_hex="#764222",
        cane_hex="#c8a86e",
    )
    return pack_native_prop_glb(
        "mole_bow",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Mole Tribe Double-Reflexed Gull-Wing Bow",
            "hand": "L",
            "kind": "bow",
            "arrow_arm": 1.65,
            "string": [0.0, 0.682, -0.076, 0.0, -0.682, -0.076],
            "arrow": "mole_arrow",
        },
    )


def build_mole_arrow(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """7. `mole_arrow.glb`: Exact `arrow.glb` `+Z` contract (`z=0.0` nock -> `z=+0.78` broadhead tip!), 3 barred hawk vanes, cresting rings."""
    mesh = SculptMesh()

    # Build shaft & cresting along +Y first, then rotate Rx(+90) so +Y -> +Z (`z in [0.0, +0.78]`)!
    # 1. Cedar Shaft (`z in [0.0, 0.718]`, `r = 0.0042 m`) with sculpted nock bulb at `z=0`
    shaft_st = [
        (0.000, 0.0022, 0.0046),
        (0.008, 0.0048, 0.0048),
        (0.022, 0.0042, 0.0042),
        (0.685, 0.0042, 0.0042),
        (0.715, 0.0050, 0.0050),
        (0.720, 0.0020, 0.0020),
    ]
    mesh.add_lathe_y(shaft_st, UV_WOOD, n_seg=14, crease_deg=52.0)

    # 2. Crimson / Indigo / Cream Cresting Bands (`z in [0.148, 0.228]`, mapped to `arrow_front` `u in [0.18, 0.34]`)
    crest_st = [
        (0.148, 0.0042, 0.0042),
        (0.151, 0.0045, 0.0045),
        (0.225, 0.0045, 0.0045),
        (0.228, 0.0042, 0.0042),
    ]
    mesh.add_lathe_y(crest_st, hero_sub_uv(0.18, 0.34, 0.35, 0.65), n_seg=14, ortho_uv_y_span=(0.148, 0.228))

    # 3. Sinew / Rawhide Whipping Rings behind nock (`0.010..0.024`), ahead of vanes (`0.134..0.148`), and behind broadhead (`0.686..0.712`)
    for ya, yb, nt in [(0.010, 0.022, 3), (0.135, 0.147, 3), (0.688, 0.712, 5)]:
        _add_rawhide_whipping_rings(mesh, ya, yb, 0.0043, 0.0043, n_turns=nt, r_cord=0.0011)

    # 4. 3 Sculpted Double-Sided Parabolic Barred Hawk-Feather Vanes (`z in [0.024, 0.134]`, spaced 120 deg)
    vane_prof = [
        # (y_along_shaft, radial_height, half_thick)
        (0.024, 0.0040, 0.0003),
        (0.032, 0.0135, 0.0005),
        (0.052, 0.0168, 0.0006),
        (0.082, 0.0152, 0.0006),
        (0.112, 0.0102, 0.0005),
        (0.134, 0.0040, 0.0003),
    ]
    vu0, vv0, vu1, vv1 = UV_ACCENT  # `hawk_vane` barred plumage strip!
    for k_v in range(3):
        ang_v = math.radians(90.0 + k_v * 120.0)
        er = np.array([math.cos(ang_v), 0.0, math.sin(ang_v)], dtype=np.float64)
        et = np.array([-math.sin(ang_v), 0.0, math.cos(ang_v)], dtype=np.float64)
        R_v = len(vane_prof)
        pts_v = np.zeros((R_v, 5, 3), dtype=np.float32)
        uvs_v = np.zeros((R_v, 5, 2), dtype=np.float32)
        for i, (yv, rh, ht) in enumerate(vane_prof):
            tv = (yv - 0.024) / (0.134 - 0.024)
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
        mesh.add_grid(pts_v, uvs_v, crease_deg=32.0, ao_bias=0.96)

    # 5. Forged Steel 4-Bevel Triangular Broadhead (`z in [0.710, 0.780]`, barbed shoulders + midrib)
    bh_stations = [
        (0.708, 0.0055, 0.0045),
        (0.716, 0.0135, 0.0042),  # Wide barbed broadhead shoulders!
        (0.738, 0.0098, 0.0034),
        (0.762, 0.0050, 0.0020),
        (0.780, 0.0004, 0.0004),  # Keen point at exactly +0.780 m!
    ]
    pts_bh = np.zeros((len(bh_stations), 5, 3), dtype=np.float32)
    uvs_bh = np.zeros((len(bh_stations), 5, 2), dtype=np.float32)
    su0, sv0, su1, sv1 = UV_STEEL
    for i, (yv, hw, ht) in enumerate(bh_stations):
        tv = (yv - 0.708) / (0.780 - 0.708)
        ring = [(+hw, yv, 0.0), (0.0, yv, +ht), (-hw, yv, 0.0), (0.0, yv, -ht), (+hw, yv, 0.0)]
        for j in range(5):
            pts_bh[i, j] = ring[j]
            uvs_bh[i, j] = (su0 + (j / 4.0) * (su1 - su0), sv0 + tv * (sv1 - sv0))
    mesh.add_grid(pts_bh, uvs_bh, crease_deg=20.0, ao_bias=0.98)

    # Rotate +Y -> +Z (`rot_x(+90.0)` maps `(0, +1, 0)` -> `(0, 0, +1)`) matching `arrow.glb` `[0..+0.78]` Z convention!
    mesh.transform_all(rot_x(90.0))

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "arrow_front",
        force_metal_u_ranges=[(0.88, 1.00)],
        wood_hex="#8c5a32",
        cane_hex="#b58d58",
        steel_hex="#c4cad0",
        steel_rough=0.25,
        steel_metal=0.92,
        accent_lib="plumage.feathers.raptor",
        accent_hex="#7d6448",
        accent_rough=0.58,
        accent_relief="hawk_vane",
    )
    return pack_native_prop_glb(
        "mole_arrow",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Mole Tribe Hawk-Fletched Broadhead Arrow",
            "hand": "R",
            "kind": "arrow",
            "length": 0.78,
            "for_weapon": "mole_bow",
        },
    )


# ===========================================================================================================
# 4. RIGHT COLUMN — 5 MOLE TRIBE SHIELDS (`-X` FRONT, `-Y` TOP UPRIGHT, `+X` BATTENS & HANDLE)
# ===========================================================================================================

def _add_shield_rear_battens_and_handle(
    mesh: SculptMesh,
    width_x: float,
    height_y: float,
    camber_fn: Callable[[float, float], float],
    thick: float,
    batten_x_frac: float = 0.27,
    batten_h_frac: float = 0.78,
    handle_half_y: float = 0.072,
) -> float:
    """Build two vertical wooden reinforcement battens + sculpted central wooden grip handle w/ iron brackets & rivets
    on the `-u_z` rear face (which maps to `+X` after `R_SHIELD_CANON`), and return `z_grip` center in canonical space."""
    bx_off = width_x * batten_x_frac
    bh_half = 0.5 * height_y * batten_h_frac
    bw_half = 0.017
    bt_half = 0.0055

    # Two vertical beveled hardwood reinforcement battens on `-u_z` back face (matching all 5 SIDE drawings!)
    for sx in (-1.0, 1.0):
        cx = sx * bx_off

        def _b_camber(u_loc: float, v_loc: float, _cx: float = cx) -> float:
            # Note `ax_w = (0, 0, -1)` points toward rear, so positive camber in `-u_z` means `-camber_fn`!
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
        # 3 iron rivets along each batten
        for vy_f in (-0.72, 0.0, +0.72):
            ry = vy_f * bh_half
            rz = camber_fn(cx, ry) - (0.5 * thick + 2.0 * bt_half - 0.001)
            mesh.add_dome_rivet((cx, ry, rz), (0.0, 0.0, -1.0), 0.0052, 0.0035, UV_STEEL, n_seg=8)

    # Central vertical wooden grip handle + top/bottom forged iron mounting brackets (`u_x = 0`, spanning `u_y`)
    z_back_ctr = camber_fn(0.0, 0.0) - 0.5 * thick
    handle_clear = 0.044  # Generous 4.4 cm forearm/knuckle clearance behind inner board!
    z_grip = z_back_ctr - handle_clear

    hy = handle_half_y
    z_anchor_top = camber_fn(0.0, +hy * 1.18) - 0.5 * thick
    z_anchor_bot = camber_fn(0.0, -hy * 1.18) - 0.5 * thick
    h_path = [
        (0.0, -hy * 1.15, z_anchor_bot + 0.004),
        (0.0, -hy * 0.96, z_anchor_bot - 0.016),
        (0.0, -hy * 0.65, z_grip - 0.002),
        (0.0, 0.0, z_grip - 0.004),
        (0.0, +hy * 0.65, z_grip - 0.002),
        (0.0, +hy * 0.96, z_anchor_top - 0.016),
        (0.0, +hy * 1.15, z_anchor_top + 0.004),
    ]
    h_rad = [0.0145, 0.0130, 0.0122, 0.0132, 0.0122, 0.0130, 0.0145]
    mesh.add_tube_path(h_path, h_rad, UV_WOOD, n_sides=12, cap_ends=True, ao_bias=0.92)

    # Forged iron handle mounting plates + pairs of dome rivets at top & bottom of grip bar (visible in all 5 SIDE views!)
    for sgn_y in (-1.0, 1.0):
        py_m = sgn_y * hy * 1.14
        pz_m = camber_fn(0.0, py_m) - 0.5 * thick - 0.003
        mesh.add_oriented_box(
            center=(0.0, py_m, pz_m),
            ax_u=(1.0, 0.0, 0.0),
            ax_v=(0.0, 1.0, 0.0),
            ax_w=(0.0, 0.0, -1.0),
            half_uvw=(0.026, 0.014, 0.0035),
            uv_rect=UV_STEEL,
            subdiv_uv=(2, 2),
            crease_deg=28.0,
            ao_bias=0.88,
        )
        for sx_r in (-0.016, +0.016):
            mesh.add_dome_rivet((sx_r, py_m, pz_m - 0.0035), (0.0, 0.0, -1.0), 0.0048, 0.0032, UV_STEEL, n_seg=8)

    return z_grip


def _add_stitched_perimeter_rim(
    mesh: SculptMesh,
    perim_fn: Callable[[float], Tuple[float, float, float]],
    r_rim: float,
    n_pts: int = 48,
    n_stitches: int = 20,
    uv_rim: Tuple[float, float, float, float] = UV_CANE,
    uv_stitch: Tuple[float, float, float, float] = UV_CANE,
) -> None:
    """Sweep a 3D coiled wicker/cane perimeter rim tube + `n_stitches` real 3D radial rawhide binding wraps!"""
    rim_pts = [perim_fn((k % n_pts) / float(n_pts)) for k in range(n_pts + 1)]
    mesh.add_tube_path(rim_pts, r_rim, uv_rim, n_sides=10, cap_ends=False, ao_bias=0.92)

    for ks in range(n_stitches):
        t0 = (ks + 0.5) / float(n_stitches)
        p_c = np.asarray(perim_fn(t0), dtype=np.float64)
        p_prev = np.asarray(perim_fn((t0 - 0.01) % 1.0), dtype=np.float64)
        p_next = np.asarray(perim_fn((t0 + 0.01) % 1.0), dtype=np.float64)
        tang = p_next - p_prev
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        rad_out = np.array([p_c[0], p_c[1], 0.0], dtype=np.float64)
        rad_out /= max(float(np.linalg.norm(rad_out)), 1e-9)
        b_z = np.cross(tang, rad_out)
        b_z /= max(float(np.linalg.norm(b_z)), 1e-9)
        st_pts = []
        for j in range(9):
            ang = j * (2.0 * math.pi / 8.0)
            st_pts.append(p_c + (math.cos(ang) * rad_out + math.sin(ang) * b_z) * (r_rim + 0.0022))
        mesh.add_tube_path(st_pts, 0.0034, uv_stitch, n_sides=5, cap_ends=False, ao_bias=0.86)


def _add_elliptical_shield_board(
    mesh: SculptMesh,
    rx: float,
    ry: float,
    camber_fn: Callable[[float, float], float],
    thick: float,
    n_rings: int = 12,
    n_seg: int = 48,
) -> None:
    """Build double-sided convex shield board in canonical `(u_x=Right, u_y=Up, u_z=Front)` space with distortion-free ortho UVs."""
    hu0, hv0, hu1, hv1 = UV_HERO
    wu0, wv0, wu1, wv1 = UV_WOOD
    for sgn, dz, is_front in ((1.0, +0.5 * thick, True), (-1.0, -0.5 * thick, False)):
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
                # Note: image top (`v=0`) corresponds to `+py` (UP!), image right (`u=1`) corresponds to `+px` (RIGHT!)
                u_n = 0.5 + 0.492 * (px / rx)
                v_n = 0.5 - 0.492 * (py / ry)
                if is_front:
                    uvs[i, j] = (hu0 + u_n * (hu1 - hu0), hv0 + v_n * (hv1 - hv0))
                else:
                    uvs[i, j] = (wu0 + u_n * (wu1 - wu0), wv0 + v_n * (wv1 - wv0))
        # Polar grid `(rf * cos, rf * sin)` with `(a,b,c)` has normal `-Z`, so `flip=True` faces `+Z` (front)!
        mesh.add_grid(pts, uvs, flip=is_front, crease_deg=55.0, ao_bias=0.98 if is_front else 0.93)


def build_mole_round_shield(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """8. `mole_round_shield.glb`: 0.68 m convex round shield, coiled stitched rim, 3D domed riveted iron umbo boss, battens & handle."""
    mesh = SculptMesh()
    R = 0.332
    thick = 0.013
    dome = 0.048
    camber = lambda x, y: dome * max(0.0, 1.0 - (x * x + y * y) / (R * R))

    _add_elliptical_shield_board(mesh, R, R, camber, thick, n_rings=12, n_seg=48)
    _add_stitched_perimeter_rim(
        mesh,
        lambda t: (R * math.cos(2.0 * math.pi * t), R * math.sin(2.0 * math.pi * t), 0.0),
        r_rim=0.0165,
        n_pts=60,
        n_stitches=24,
    )

    # Real 3D Domed Riveted Iron Central Umbo Boss (`metal=0.89, rough=0.30`) at exact `round_front` center (`u_y = +0.020 m`)!
    umbo_y = 0.020
    umbo_z0 = camber(0.0, umbo_y) + 0.5 * thick - 0.001
    umbo_rings = [
        (-0.002, 0.072),  # Flange seat
        (0.003, 0.071),   # Flat riveted iron flange outer edge
        (0.005, 0.054),   # Flange inner step
        (0.018, 0.049),   # Hemispherical iron boss wall
        (0.031, 0.036),
        (0.039, 0.018),
        (0.042, 0.002),   # Boss apex protruding cleanly in profile (matches `round_side`!)
    ]
    n_u = 28
    pts_u = np.zeros((len(umbo_rings), n_u + 1, 3), dtype=np.float32)
    uvs_u = np.zeros((len(umbo_rings), n_u + 1, 2), dtype=np.float32)
    su0, sv0, su1, sv1 = UV_STEEL
    for i, (dz, rr) in enumerate(umbo_rings):
        rf = rr / 0.072
        for j in range(n_u + 1):
            ang = (j % n_u) * (2.0 * math.pi / n_u)
            pts_u[i, j] = (rr * math.cos(ang), umbo_y + rr * math.sin(ang), umbo_z0 + dz)
            uvs_u[i, j] = (su0 + (0.5 + 0.46 * rf * math.cos(ang)) * (su1 - su0), sv0 + (0.5 - 0.46 * rf * math.sin(ang)) * (sv1 - sv0))
    mesh.add_grid(pts_u, uvs_u, flip=False, crease_deg=44.0, ao_bias=0.94)

    # 8 Real 3D Dome Iron Rivets around the umbo flange!
    for kr in range(8):
        ang = kr * (2.0 * math.pi / 8.0) + math.pi / 8.0
        rx_r = 0.062 * math.cos(ang)
        ry_r = umbo_y + 0.062 * math.sin(ang)
        mesh.add_dome_rivet((rx_r, ry_r, umbo_z0 + 0.0035), (0.0, 0.0, 1.0), 0.0046, 0.0032, UV_STEEL, n_seg=8)

    z_grip = _add_shield_rear_battens_and_handle(mesh, 2.0 * R, 2.0 * R, camber, thick, batten_x_frac=0.25, batten_h_frac=0.80)
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "round_front",
        is_shield_or_tapestry=True,
        wood_hex="#6f4124",
        cane_hex="#b58348",
        cane_relief="coiled_cane",
        steel_hex="#afb5bc",
        steel_rough=0.30,
        steel_metal=0.89,
    )
    return pack_native_prop_glb(
        "mole_round_shield",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Mole Tribe Iron-Umbo Wicker Round Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_mole_oval_shield(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """9. `mole_oval_shield.glb`: Wide horizontal oval (`0.78 m W x 0.55 m H`, mole 100% upright!), coiled stitched rim, battens & handle."""
    mesh = SculptMesh()
    rx, ry = 0.382, 0.268  # Wide horizontal aspect matching 245x170 in `oval_front`!
    thick = 0.013
    dome = 0.044
    camber = lambda x, y: dome * max(0.0, 1.0 - (x / rx) ** 2 - (y / ry) ** 2)

    _add_elliptical_shield_board(mesh, rx, ry, camber, thick, n_rings=12, n_seg=52)
    _add_stitched_perimeter_rim(
        mesh,
        lambda t: (rx * math.cos(2.0 * math.pi * t), ry * math.sin(2.0 * math.pi * t), 0.0),
        r_rim=0.0160,
        n_pts=64,
        n_stitches=28,
    )

    z_grip = _add_shield_rear_battens_and_handle(mesh, 2.0 * rx, 2.0 * ry, camber, thick, batten_x_frac=0.26, batten_h_frac=0.78)
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "oval_front",
        is_shield_or_tapestry=True,
        wood_hex="#734527",
        cane_hex="#c09356",
        cane_relief="coiled_cane",
        steel_hex="#adb3ba",
        steel_rough=0.32,
        steel_metal=0.88,
    )
    return pack_native_prop_glb(
        "mole_oval_shield",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Mole Tribe Greca-Basketry Wide Oval Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_mole_buckler(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """10. `mole_buckler.glb`: Compact circular fist-buckler (`0.44 m` dia), 3D forged iron rim band + 12 raised dome rivets, deep dish."""
    mesh = SculptMesh()
    R = 0.214
    thick = 0.012
    dome = 0.042  # Deep convex buckler camber matching `buckler_side`!
    camber = lambda x, y: dome * max(0.0, 1.0 - (x * x + y * y) / (R * R))

    # Inner dish (`r <= 0.194`, leaving outer 2.2 cm for the proud 3D riveted iron rim band!)
    _add_elliptical_shield_board(mesh, R, R, camber, thick, n_rings=10, n_seg=44)

    # Real 3D Forged Iron Rim Band (`r in [0.188, 0.220]`, wrapping front -> outer edge -> back lip, `metal=0.89, rough=0.31`)!
    rim_sec = [
        (0.187, camber(0.187, 0.0) + 0.5 * thick - 0.001),
        (0.189, camber(0.189, 0.0) + 0.5 * thick + 0.0038),
        (0.215, 0.5 * thick + 0.0035),
        (0.221, 0.0),
        (0.215, -0.5 * thick - 0.0032),
        (0.192, camber(0.192, 0.0) - 0.5 * thick - 0.0030),
        (0.190, camber(0.190, 0.0) - 0.5 * thick + 0.001),
    ]
    n_seg = 48
    pts_r = np.zeros((len(rim_sec), n_seg + 1, 3), dtype=np.float32)
    uvs_r = np.zeros((len(rim_sec), n_seg + 1, 2), dtype=np.float32)
    su0, sv0, su1, sv1 = UV_STEEL
    for i, (rr, zz) in enumerate(rim_sec):
        tv = i / float(len(rim_sec) - 1)
        for j in range(n_seg + 1):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            pts_r[i, j] = (rr * math.cos(ang), rr * math.sin(ang), zz)
            uvs_r[i, j] = (su0 + (j / float(n_seg)) * (su1 - su0), sv0 + tv * (sv1 - sv0))
    mesh.add_grid(pts_r, uvs_r, flip=True, crease_deg=32.0, ao_bias=0.92)

    # 12 Real 3D Raised Iron Dome Rivets around the iron rim band (matching `buckler_front` & `buckler_side`!)
    for kr in range(12):
        ang = kr * (2.0 * math.pi / 12.0) + math.pi / 12.0
        rr_v = 0.202
        px = rr_v * math.cos(ang)
        py = rr_v * math.sin(ang)
        pz = camber(px, py) + 0.5 * thick + 0.0036
        mesh.add_dome_rivet((px, py, pz), (0.08 * math.cos(ang), 0.08 * math.sin(ang), 1.0), 0.0052, 0.0038, UV_STEEL, n_seg=8)

    z_grip = _add_shield_rear_battens_and_handle(
        mesh, 2.0 * R, 2.0 * R, camber, thick, batten_x_frac=0.27, batten_h_frac=0.76, handle_half_y=0.064
    )
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "buckler_front",
        is_shield_or_tapestry=True,
        wood_hex="#6c3f22",
        cane_hex="#b5884d",
        cane_relief="coiled_cane",
        steel_hex="#9ca2a9",
        steel_rough=0.31,
        steel_metal=0.89,
    )
    return pack_native_prop_glb(
        "mole_buckler",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Mole Tribe Iron-Rimmed Fist Buckler",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_mole_rectangular_shield(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """11. `mole_rectangular_shield.glb`: Wide horizontal rectangular (`0.78 m W x 0.46 m H`, mole 100% upright!), lashed cane border + 4 3D riveted iron L-brackets."""
    mesh = SculptMesh()
    hx, hy = 0.382, 0.224  # Exact wide horizontal aspect matching 257x147 in `rect_front`!
    thick = 0.013
    camber = lambda x, y: 0.032 * max(0.0, 1.0 - 0.72 * (x / hx) ** 2 - 0.35 * (y / hy) ** 2)

    # 1. Double-sided cambered rectangular tapestry board (`nx=24, ny=16`)
    nx, ny = 24, 16
    xs = np.linspace(-hx, hx, nx)
    ys = np.linspace(-hy, hy, ny)
    hu0, hv0, hu1, hv1 = UV_HERO
    wu0, wv0, wu1, wv1 = UV_WOOD
    for dz, is_front in ((+0.5 * thick, True), (-0.5 * thick, False)):
        pts = np.zeros((ny, nx, 3), dtype=np.float32)
        uvs = np.zeros((ny, nx, 2), dtype=np.float32)
        for iy, yy in enumerate(ys):
            for ix, xx in enumerate(xs):
                pts[iy, ix] = (xx, yy, camber(float(xx), float(yy)) + dz)
                un = 0.5 + 0.488 * (xx / hx)
                vn = 0.5 - 0.488 * (yy / hy)
                uvs[iy, ix] = (hu0 + un * (hu1 - hu0), hv0 + vn * (hv1 - hv0)) if is_front else (wu0 + un * (wu1 - wu0), wv0 + vn * (wv1 - wv0))
        mesh.add_grid(pts, uvs, flip=not is_front, crease_deg=48.0, ao_bias=0.98 if is_front else 0.93)

    # 2. 4 Straight Cane Border Rails + Real 3D Crimson/Rawhide Binding Wraps along all 4 sides!
    r_rail = 0.0145
    edges = [
        ([(-hx, +hy, camber(x, +hy)) for x in np.linspace(-hx, hx, 25)], 10),
        ([(-hx, -hy, camber(x, -hy)) for x in np.linspace(-hx, hx, 25)], 10),
        ([(+hx, y, camber(+hx, y)) for y in np.linspace(-hy, hy, 17)], 6),
        ([(-hx, y, camber(-hx, y)) for y in np.linspace(-hy, hy, 17)], 6),
    ]
    # Horizontal top/bottom rails along X:
    top_rail = [(float(x), +hy, camber(float(x), +hy)) for x in np.linspace(-hx, hx, 25)]
    bot_rail = [(float(x), -hy, camber(float(x), -hy)) for x in np.linspace(-hx, hx, 25)]
    rgt_rail = [(+hx, float(y), camber(+hx, float(y))) for y in np.linspace(-hy, hy, 17)]
    lft_rail = [(-hx, float(y), camber(-hx, float(y))) for y in np.linspace(-hy, hy, 17)]
    for rail_pts, n_wraps, is_horiz in [(top_rail, 9, True), (bot_rail, 9, True), (rgt_rail, 5, False), (lft_rail, 5, False)]:
        mesh.add_tube_path(rail_pts, r_rail, UV_CANE, n_sides=10, cap_ends=True, ao_bias=0.92)
        for kw in range(1, n_wraps):
            f = kw / float(n_wraps)
            if abs(f - 0.0) < 0.14 or abs(f - 1.0) < 0.14:
                continue  # Leave corners clear for the 4 iron L-brackets!
            idx_f = f * (len(rail_pts) - 1)
            i0 = min(len(rail_pts) - 2, int(idx_f))
            tf = idx_f - i0
            pc = (1.0 - tf) * np.asarray(rail_pts[i0]) + tf * np.asarray(rail_pts[i0 + 1])
            w_pts = []
            for j in range(13):
                ang = j * (2.0 * math.pi / 12.0)
                if is_horiz:
                    w_pts.append([pc[0], pc[1] + math.cos(ang) * (r_rail + 0.0022), pc[2] + math.sin(ang) * (r_rail + 0.0022)])
                else:
                    w_pts.append([pc[0] + math.cos(ang) * (r_rail + 0.0022), pc[1], pc[2] + math.sin(ang) * (r_rail + 0.0022)])
            mesh.add_tube_path(w_pts, 0.0032, UV_ACCENT, n_sides=6, cap_ends=False, ao_bias=0.86)

    # 3. 4 Real 3D Riveted Forged-Iron L-Corner Brackets (`metal=0.90, rough=0.29`, 3 dome rivets per corner = 12 rivets)!
    arm_len = 0.088
    arm_w = 0.032
    br_thick = 0.0185  # Encloses the cane border rail cleanly front-to-back!
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            zc = camber(sx * hx, sy * hy)
            # Horizontal arm of L-bracket
            mesh.add_oriented_box(
                center=(sx * (hx - 0.5 * arm_len + 0.012), sy * (hy - 0.5 * arm_w + 0.014), zc),
                ax_u=(1.0, 0.0, 0.0),
                ax_v=(0.0, 1.0, 0.0),
                ax_w=(0.0, 0.0, 1.0),
                half_uvw=(0.5 * arm_len, 0.5 * arm_w, br_thick),
                uv_rect=UV_STEEL,
                subdiv_uv=(3, 2),
                crease_deg=26.0,
                ao_bias=0.90,
            )
            # Vertical arm of L-bracket
            mesh.add_oriented_box(
                center=(sx * (hx - 0.5 * arm_w + 0.014), sy * (hy - 0.5 * arm_len + 0.012), zc),
                ax_u=(1.0, 0.0, 0.0),
                ax_v=(0.0, 1.0, 0.0),
                ax_w=(0.0, 0.0, 1.0),
                half_uvw=(0.5 * arm_w, 0.5 * arm_len, br_thick),
                uv_rect=UV_STEEL,
                subdiv_uv=(2, 3),
                crease_deg=26.0,
                ao_bias=0.90,
            )
            # 3 raised dome iron rivets per L-corner bracket (apex + both legs, matching `rect_front`!)
            for dx_r, dy_r in [(0.002, 0.002), (0.056, 0.002), (0.002, 0.056)]:
                rx_p = sx * (hx - dx_r)
                ry_p = sy * (hy - dy_r)
                mesh.add_dome_rivet((rx_p, ry_p, zc + br_thick + 0.0005), (0.0, 0.0, 1.0), 0.0052, 0.0036, UV_STEEL, n_seg=8)

    z_grip = _add_shield_rear_battens_and_handle(mesh, 2.0 * hx, 2.0 * hy, camber, thick, batten_x_frac=0.26, batten_h_frac=0.76)
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "rect_front",
        is_shield_or_tapestry=True,
        wood_hex="#704224",
        cane_hex="#bb8f53",
        cane_relief="coiled_cane",
        steel_hex="#b6bcc3",
        steel_rough=0.29,
        steel_metal=0.90,
        accent_lib="cloth.wool",
        accent_hex="#8f201a",
        accent_rough=0.78,
    )
    return pack_native_prop_glb(
        "mole_rectangular_shield",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Mole Tribe Iron-Cornered Greca Rectangular Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


def build_mole_curved_shield(extractor: ConceptSheetExtractor) -> Dict[str, Any]:
    """12. `mole_curved_shield.glb`: Tall concave-waisted hourglass tower shield (`0.52 m W x 0.84 m H`), cylindrical camber, coiled lashed rim."""
    mesh = SculptMesh()
    hx_max = 0.258  # 0.516 m flared top/bottom width
    hy_max = 0.415  # 0.830 m tall tower height (matching 138x182 aspect in `curved_front`!)
    thick = 0.013

    def _half_w(v_norm: float) -> float:
        # Concave-waisted hourglass lateral curve (`0.81` at waist `v=0`, flaring to `1.00` at top & bottom corners `v=+-1`!)
        return hx_max * (0.81 + 0.19 * (v_norm * v_norm))

    def _arch_y(u_norm: float, v_norm: float) -> float:
        # Top & bottom rims arch gracefully (`curved_front` convex top crest & concave/arched bottom scallop!)
        base_y = v_norm * hy_max * 0.94
        arch = 0.026 * (1.0 - u_norm * u_norm)
        return base_y + arch * (1.0 if v_norm >= 0 else 0.35) * abs(v_norm)

    def _camber_xy(x: float, y: float) -> float:
        # Strong wrap-around cylindrical + vertical longitudinal camber matching `curved_side`!
        un = np.clip(x / hx_max, -1.0, 1.0)
        vn = np.clip(y / hy_max, -1.0, 1.0)
        return float(0.058 * (1.0 - 0.62 * (un * un) - 0.55 * (vn * vn)))

    # 1. Double-sided hourglass curved board (`nx=22, ny=28`) mapped cleanly into `curved_front`!
    nx, ny = 22, 28
    us = np.linspace(-1.0, 1.0, nx)
    vs = np.linspace(-1.0, 1.0, ny)
    hu0, hv0, hu1, hv1 = UV_HERO
    wu0, wv0, wu1, wv1 = UV_WOOD
    for dz, is_front in ((+0.5 * thick, True), (-0.5 * thick, False)):
        pts = np.zeros((ny, nx, 3), dtype=np.float32)
        uvs = np.zeros((ny, nx, 2), dtype=np.float32)
        for iy, vn in enumerate(vs):
            hw = _half_w(float(vn))
            for ix, un in enumerate(us):
                px = float(un) * hw
                py = _arch_y(float(un), float(vn))
                pz = _camber_xy(px, py) + dz
                pts[iy, ix] = (px, py, pz)
                # Map exact `(px / hx_max, py / hy_max)` orthographically into `curved_front` crop!
                u_img = np.clip(0.5 + 0.485 * (px / hx_max), 0.01, 0.99)
                v_img = np.clip(0.5 - 0.485 * (py / hy_max), 0.01, 0.99)
                uvs[iy, ix] = (hu0 + u_img * (hu1 - hu0), hv0 + v_img * (hv1 - hv0)) if is_front else (wu0 + u_img * (wu1 - wu0), wv0 + v_img * (wv1 - wv0))
        mesh.add_grid(pts, uvs, flip=not is_front, crease_deg=50.0, ao_bias=0.98 if is_front else 0.93)

    # 2. Continuous Coiled Cane Hourglass Perimeter Rim + 28 Real 3D Rawhide Binding Stitches!
    perim_loop: List[Tuple[float, float, float]] = []
    # Trace clockwise: top (-1 -> +1), right (+1 -> -1), bottom (+1 -> -1), left (-1 -> +1)
    for un in np.linspace(-1.0, 1.0, 16, endpoint=False):
        px, py = float(un) * _half_w(1.0), _arch_y(float(un), 1.0)
        perim_loop.append((px, py, _camber_xy(px, py)))
    for vn in np.linspace(1.0, -1.0, 22, endpoint=False):
        px, py = _half_w(float(vn)), _arch_y(1.0, float(vn))
        perim_loop.append((px, py, _camber_xy(px, py)))
    for un in np.linspace(1.0, -1.0, 16, endpoint=False):
        px, py = float(un) * _half_w(-1.0), _arch_y(float(un), -1.0)
        perim_loop.append((px, py, _camber_xy(px, py)))
    for vn in np.linspace(-1.0, 1.0, 22, endpoint=False):
        px, py = -_half_w(float(vn)), _arch_y(-1.0, float(vn))
        perim_loop.append((px, py, _camber_xy(px, py)))

    perim_arr = np.asarray(perim_loop, dtype=np.float64)
    N_p = len(perim_arr)

    def _hourglass_perim(t: float) -> Tuple[float, float, float]:
        ft = (t % 1.0) * N_p
        i0 = int(math.floor(ft)) % N_p
        i1 = (i0 + 1) % N_p
        w = ft - math.floor(ft)
        p = (1.0 - w) * perim_arr[i0] + w * perim_arr[i1]
        return (float(p[0]), float(p[1]), float(p[2]))

    _add_stitched_perimeter_rim(mesh, _hourglass_perim, r_rim=0.0165, n_pts=76, n_stitches=28)

    z_grip = _add_shield_rear_battens_and_handle(
        mesh, 2.0 * hx_max * 0.82, 2.0 * hy_max * 0.90, _camber_xy, thick, batten_x_frac=0.26, batten_h_frac=0.78, handle_half_y=0.078
    )
    mesh.transform_all(R_SHIELD_CANON, pre_translate=(0.0, 0.0, -z_grip))

    alb, nrm, orm = build_prop_atlas(
        extractor,
        "curved_front",
        is_shield_or_tapestry=True,
        wood_hex="#6f4023",
        cane_hex="#ba8b4e",
        cane_relief="coiled_cane",
        steel_hex="#adb3ba",
        steel_rough=0.31,
        steel_metal=0.89,
    )
    return pack_native_prop_glb(
        "mole_curved_shield",
        mesh,
        alb,
        nrm,
        orm,
        {
            "label": "Mole Tribe Hourglass Cambered Tower Shield",
            "hand": "L",
            "kind": "shield",
            "slot": "shield",
            "low_turn": 90,
        },
    )


# ===========================================================================================================
# 5. BUILD ALL 12 PROPS & STRICT AUTOMATED GLB QA AUDIT
# ===========================================================================================================

def audit_all_mole_glbs(props_list: Sequence[Dict[str, Any]]) -> None:
    """Assert 0 untextured primitives, 100% Lengyel `TANGENT`s, 1K Albedo/Normal + 512 ORM, and `<= 580 KB`."""
    assert len(props_list) == 12, f"Expected 12 Mole Tribe props, got {len(props_list)}"
    for rec in props_list:
        pid = rec["id"]
        glb_p = GODOT_DIR / "data" / "characters" / rec["glb"]
        assert glb_p.is_file(), f"Missing output GLB: {glb_p}"
        sz = glb_p.stat().st_size
        assert sz <= MAX_GLB_BYTES, f"{pid}.glb size {sz / 1024.0:.1f} KB exceeds 580 KB limit!"
        j, b = glbio.read_glb(glb_p.read_bytes())
        assert len(j.get("materials", [])) >= 1, f"{pid}: missing materials"
        for m_obj in j["meshes"]:
            for pr in m_obj["primitives"]:
                at = pr["attributes"]
                for req in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0"):
                    assert req in at, f"{pid}: primitive missing {req}!"
                mat = j["materials"][pr["material"]]
                pbr = mat.get("pbrMetallicRoughness", {})
                assert "baseColorTexture" in pbr, f"{pid}: untextured primitive (missing baseColorTexture)!"
                assert "metallicRoughnessTexture" in pbr, f"{pid}: missing metallicRoughnessTexture!"
                assert "normalTexture" in mat, f"{pid}: missing normalTexture!"
                T_tan = glbio.accessor(j, b, at["TANGENT"])
                assert T_tan.shape[1] == 4 and np.isfinite(T_tan).all(), f"{pid}: invalid TANGENT accessor!"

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


def build_all_mole_tribe_arms(sheet_path: Path = DEFAULT_CONCEPT_SHEET) -> List[Dict[str, Any]]:
    extractor = ConceptSheetExtractor(sheet_path=sheet_path)
    builders = [
        build_mole_spear,
        build_mole_macana_club,
        build_mole_clava,
        build_mole_short_sword,
        build_mole_short_sword_scabbard,
        build_mole_bow,
        build_mole_arrow,
        build_mole_round_shield,
        build_mole_oval_shield,
        build_mole_buckler,
        build_mole_rectangular_shield,
        build_mole_curved_shield,
    ]
    return [fn(extractor) for fn in builders]


def main() -> None:
    t0 = time.perf_counter()
    print("=== Compiling 12 Godot-Native 1K PBR Mole Tribe Props (2D Orthographic Concept -> Sculpted 3D) ===")
    props_list = build_all_mole_tribe_arms()
    audit_all_mole_glbs(props_list)
    elapsed = time.perf_counter() - t0
    write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=None,
        male_items=[],
        female_items=[],
        props_list=props_list,
        elapsed_sec=elapsed,
        manifest_stem="mole_tribe_arms",
    )


if __name__ == "__main__":
    main()
