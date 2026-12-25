#!/usr/bin/env python3
"""Godot-Native 1K PBR Hand Props & Edibles Builder for Wave #5 — The Iron Republic
(`godot/tools/godot_native_garments/iron_republic_props_native.py`).

Builds all 34 Iron Republic (`people: "iron_republic"`) hand props, firearms, guild survey/horology
instruments, Footfall salvage tools, Lipp customs gear, canal/alpine tools, and `Bite_*`/`Sip_*` edibles:
  - Pure Slavic / Carpathian / Novgorodian + Swiss-Alpine hydro-industrial aesthetic:
      * Three-arm sword triskelion emblem (`hlEmblem`), Carpathian 6-petal `rozetka` compass-rosettes,
        falu-red & pine/larch/walnut timber, Zsolnay iridescent teal/green ceramic glazes, riveted dark
        steel, burnished Stahlborn clockwork brass, copper DC busbars, and salvaged cyan-tinted Footfall
        Ancient optical glass.
      * STRICT ZERO Tlingit / Pacific-Northwest ovoids, eye-joints, or raven/bear formline!
      * STRICT 0% English text on dials, plaques, or bearer bonds (geometric three-arm triskelion,
        `rozetka` compass-rosettes, vernier tick arcs, and angular Hajlandsk/runic strokes only!).
  - Strict File Isolation:
      * Writes ONLY `godot/tools/godot_native_garments/out/iron_republic_props_manifest.json`
        and `godot/data/characters/pieces/props/<id>.glb` for the exact 34 owned Iron Republic prop IDs.
      * Touches ZERO shared files (`godot_native_props.json`, `activities.json`, etc.).
"""
from __future__ import annotations

import gc
import io
import json
import math
import os
import struct
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
TOOLS_DIR = GODOT_DIR / "tools"
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_PROPS_DIR = GODOT_CHAR_DIR / "pieces" / "props"
MANIFEST_OUT = HERE / "out" / "iron_republic_props_manifest.json"

for _p in (str(HERE), str(TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

from _trailside_pbr import assert_glb_100pct_pbr, load_pbr_source  # noqa: E402

try:
    import ash_andaru_props_native as _aap  # noqa: E402
    import compiler as gnat  # noqa: E402

    _add_lathe_y = _aap._add_lathe_y
    _add_lathe_z = _aap._add_lathe_z
    _add_swept_tube = _aap._add_swept_tube
    _add_helical_cord = _aap._add_helical_cord
except FileNotFoundError:
    class _StandaloneNativePropMesh:
        """Exact `compiler.NativePropMesh` kernel without requiring `mpfb_male/base.glb`."""

        def __init__(self) -> None:
            self.P: List[np.ndarray] = []
            self.N: List[np.ndarray] = []
            self.UV: List[np.ndarray] = []
            self.UV2: List[np.ndarray] = []
            self.T: List[np.ndarray] = []
            self.MAT_ID: List[int] = []
            self._v_off = 0

        def add_blade(
            self,
            spine_yz: Sequence[Tuple[float, float, float, float]],
            offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
            mat_slot: int = 0,
        ) -> None:
            R_cnt = len(spine_yz)
            C_cnt = 5
            pts = np.zeros((R_cnt, C_cnt, 3), dtype=np.float32)
            uvs = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
            uv2s = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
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
                    uv2s[i, j] = (2.0 * (j / 4.0) - 1.0, 2.0 * v_c - 1.0)
            self._append_grid(pts, uvs, mat_slot, uv2s=uv2s)

        def add_box(
            self,
            center: Tuple[float, float, float],
            half_extents: Tuple[float, float, float],
            mat_slot: int = 0,
            bevel: float = 0.0035,
        ) -> None:
            cx, cy, cz = center
            hx, hy, hz = half_extents
            bv = min(bevel, 0.28 * min(hx, hy, hz))
            axes = [np.array([hx, 0, 0]), np.array([0, hy, 0]), np.array([0, 0, hz])]
            c = np.array([cx, cy, cz], dtype=np.float32)
            for fi in range(3):
                ua, va = axes[(fi + 1) % 3], axes[(fi + 2) % 3]
                lu = max(float(np.linalg.norm(ua)), 1e-6)
                lv = max(float(np.linalg.norm(va)), 1e-6)
                su = max(0.55, (lu - bv) / lu)
                sv = max(0.55, (lv - bv) / lv)
                for sgn in (1.0, -1.0):
                    out_v = sgn * axes[fi]
                    u_ax, v_ax = ua * su, va * sv
                    if np.cross(u_ax, v_ax).dot(out_v) < 0:
                        u_ax, v_ax = v_ax, u_ax
                    fc = c + out_v
                    quad = np.array([
                        [fc - u_ax - v_ax, fc + u_ax - v_ax],
                        [fc - u_ax + v_ax, fc + u_ax + v_ax],
                    ], dtype=np.float32)
                    uv = np.array([[[0.0, 0.0], [1.0, 0.0]], [[0.0, 1.0], [1.0, 1.0]]], dtype=np.float32)
                    uv2 = np.array([[[-1.0, -1.0], [1.0, -1.0]], [[-1.0, 1.0], [1.0, 1.0]]], dtype=np.float32)
                    self._append_grid(quad, uv, mat_slot, uv2s=uv2)

        def _append_grid(
            self,
            pts: np.ndarray,
            uvs: np.ndarray,
            mat_slot: int,
            flip: bool = False,
            uv2s: Optional[np.ndarray] = None,
        ) -> None:
            R_cnt, C_cnt = pts.shape[:2]
            flat_p = pts.reshape(-1, 3)
            flat_uv = uvs.reshape(-1, 2)
            flat_uv2 = uv2s.reshape(-1, 2) if uv2s is not None else np.zeros_like(flat_uv)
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
            self.P.append(flat_p.astype(np.float32))
            self.N.append(vn.astype(np.float32))
            self.UV.append(flat_uv.astype(np.float32))
            self.UV2.append(flat_uv2.astype(np.float32))
            self.T.append(t_arr + self._v_off)
            self.MAT_ID.append(np.full(len(flat_p), mat_slot, dtype=np.int32))
            self._v_off += len(flat_p)

    class _StandaloneGnat:
        NativePropMesh = _StandaloneNativePropMesh

        @staticmethod
        def srgb_hex_to_lin(hx: str) -> Tuple[float, float, float]:
            h = hx.lstrip("#")
            vals = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
            lin = [((c / 12.92) if c <= 0.04045 else (((c + 0.055) / 1.055) ** 2.4)) for c in vals]
            return (round(lin[0], 5), round(lin[1], 5), round(lin[2], 5))

        @staticmethod
        def _procedural_relief(
            relief_kind: str, h: int, w: int, circ: float, length: float
        ) -> Tuple[np.ndarray, np.ndarray, Optional[np.ndarray]]:
            v = (np.arange(h, dtype=np.float32)[:, None] + 0.5) / max(h, 1)
            u = (np.arange(w, dtype=np.float32)[None, :] + 0.5) / max(w, 1)
            tau = 2.0 * math.pi
            if relief_kind == "salamander_scute":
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
                return np.broadcast_to(hgt, (h, w)).copy(), np.broadcast_to(ao, (h, w)).copy(), None
            if relief_kind == "quilted_kazaghand":
                nu = max(8, int(round(circ / 0.048)))
                nv = max(3, int(round(length / 0.048)))
                d1 = np.abs(((u * nu + v * nv) % 1.0) - 0.5) * 2.0
                d2 = np.abs(((u * nu - v * nv) % 1.0) - 0.5) * 2.0
                puff = np.clip(np.minimum(d1, d2) ** 0.55, 0.0, 1.0)
                cx = ((u * nu + v * nv) % 1.0) - 0.5
                cy = ((u * nu - v * nv) % 1.0) - 0.5
                stud = np.clip(1.0 - np.hypot(cx, cy) / 0.11, 0.0, 1.0)
                hgt = np.clip(0.24 + 0.58 * puff + 0.28 * stud, 0.0, 1.0)
                ao = np.clip(0.66 + 0.34 * puff, 0.55, 1.0)
                return hgt.astype(np.float32), ao.astype(np.float32), None
            if relief_kind == "pleated_hakama":
                n_pl = max(10, int(round(circ / 0.042)))
                saw = np.broadcast_to(1.0 - np.abs(((u * n_pl) % 1.0) * 2.0 - 1.0), (h, w))
                return np.clip(0.25 + 0.62 * saw, 0.0, 1.0).astype(np.float32), np.clip(0.68 + 0.32 * saw, 0.58, 1.0).astype(np.float32), None
            if relief_kind == "watered_fluted":
                n_fl = max(12, int(round(circ / 0.022)))
                flute = np.abs(np.sin(math.pi * ((u * n_fl) % 1.0))) ** 0.75
                damascus = 0.06 * np.sin(tau * (u * 22.0 + 0.35 * np.sin(tau * v * 9.0)) + tau * v * 14.0)
                hgt = np.clip(0.28 + 0.58 * flute + damascus, 0.0, 1.0)
                ao = np.broadcast_to(np.clip(0.72 + 0.28 * flute, 0.62, 1.0), (h, w))
                return hgt.astype(np.float32), ao.astype(np.float32).copy(), None
            drape = 0.025 * np.sin(tau * u * 12.0) + 0.020 * np.sin(tau * v * 8.0)
            edge_welt = np.exp(-((np.minimum(v, 1.0 - v) / 0.035) ** 2)) * 0.18
            hgt = np.clip(0.50 + drape + edge_welt, 0.0, 1.0)
            ao = np.broadcast_to(np.clip(0.96 - 0.14 * np.exp(-((np.minimum(v, 1.0 - v) / 0.022) ** 2)), 0.72, 1.0), (h, w))
            return hgt.astype(np.float32), ao.astype(np.float32).copy(), None

        @staticmethod
        def _sobel_height_to_normal(hgt: np.ndarray, strength: float = 3.2) -> np.ndarray:
            hl, hr = np.roll(hgt, 1, axis=1), np.roll(hgt, -1, axis=1)
            hu, hd = np.roll(hgt, 1, axis=0), np.roll(hgt, -1, axis=0)
            dx = ((np.roll(hr, 1, axis=0) + 2.0 * hr + np.roll(hr, -1, axis=0))
                  - (np.roll(hl, 1, axis=0) + 2.0 * hl + np.roll(hl, -1, axis=0))) * (0.125 * strength)
            dy = ((np.roll(hd, 1, axis=1) + 2.0 * hd + np.roll(hd, -1, axis=1))
                  - (np.roll(hu, 1, axis=1) + 2.0 * hu + np.roll(hu, -1, axis=1))) * (0.125 * strength)
            n = np.dstack([-dx, -dy, np.ones_like(dx)])
            return (n / np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-6)).astype(np.float32)

        @staticmethod
        def compute_lengyel_tangents(P: np.ndarray, N: np.ndarray, UV: np.ndarray, T: np.ndarray) -> np.ndarray:
            n_v = len(P)
            tan1 = np.zeros((n_v, 3), dtype=np.float64)
            tan2 = np.zeros((n_v, 3), dtype=np.float64)
            i0, i1, i2 = T[:, 0], T[:, 1], T[:, 2]
            v0, v1, v2 = P[i0].astype(np.float64), P[i1].astype(np.float64), P[i2].astype(np.float64)
            w0, w1, w2 = UV[i0].astype(np.float64), UV[i1].astype(np.float64), UV[i2].astype(np.float64)
            e1, e2 = v1 - v0, v2 - v0
            du1, dv1 = w1[:, 0] - w0[:, 0], w1[:, 1] - w0[:, 1]
            du2, dv2 = w2[:, 0] - w0[:, 0], w2[:, 1] - w0[:, 1]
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

    gnat = _StandaloneGnat  # type: ignore[assignment]

    def _add_swept_tube(
        mesh: Any,
        spine_pts: Sequence[Tuple[float, float, float]],
        radii: Sequence[Tuple[float, float]],
        mat_slot: int = 0,
        n_seg: int = 16,
        cap_ends: bool = True,
        twist_rad: float = 0.0,
        flute_amp: float = 0.0,
        flute_freq: int = 6,
    ) -> None:
        pts_c = np.asarray(spine_pts, dtype=np.float64)
        r_arr = np.asarray(radii, dtype=np.float64)
        if cap_ends:
            t0 = pts_c[1] - pts_c[0]
            t0 /= max(float(np.linalg.norm(t0)), 1e-9)
            t1 = pts_c[-1] - pts_c[-2]
            t1 /= max(float(np.linalg.norm(t1)), 1e-9)
            pts_c = np.vstack([pts_c[0] - t0 * 0.0018, pts_c, pts_c[-1] + t1 * 0.0018])
            r_arr = np.vstack([[r_arr[0] * 0.04], r_arr, [r_arr[-1] * 0.04]])
        R_n = len(pts_c)
        C_n = n_seg + 1
        grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
        uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
        uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
        prev_n = np.array([1.0, 0.0, 0.0], dtype=np.float64)
        for i in range(R_n):
            tang = (pts_c[1] - pts_c[0]) if i == 0 else ((pts_c[-1] - pts_c[-2]) if i == R_n - 1 else (pts_c[i + 1] - pts_c[i - 1]))
            tang /= max(float(np.linalg.norm(tang)), 1e-9)
            n_vec = prev_n - tang * float(np.dot(prev_n, tang))
            if float(np.linalg.norm(n_vec)) < 1e-5:
                alt = np.array([0.0, 0.0, 1.0]) if abs(tang[2]) < 0.85 else np.array([0.0, 1.0, 0.0])
                n_vec = np.cross(tang, alt)
            n_vec /= max(float(np.linalg.norm(n_vec)), 1e-9)
            b_vec = np.cross(tang, n_vec)
            b_vec /= max(float(np.linalg.norm(b_vec)), 1e-9)
            prev_n = n_vec
            rn, rb = float(r_arr[i, 0]), float(r_arr[i, 1])
            vc = i / float(max(R_n - 1, 1))
            for j in range(C_n):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                fl = 1.0 + flute_amp * math.cos(flute_freq * ang + twist_rad * vc)
                grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn * fl) + b_vec * (math.sin(ang) * rb * fl)
                uvs[i, j] = (j / float(n_seg), vc)
                uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
        mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)

    def _add_helical_cord(
        mesh: Any,
        center_fn: Callable[[float], Tuple[float, float, float]],
        n_steps: int,
        r_cord: float,
        mat_slot: int,
        n_seg: int = 8,
    ) -> None:
        pts = [center_fn(i / float(max(n_steps - 1, 1))) for i in range(n_steps)]
        _add_swept_tube(mesh, pts, [(r_cord, r_cord)] * n_steps, mat_slot=mat_slot, n_seg=n_seg, flute_amp=0.14, flute_freq=3, twist_rad=18.0)

    def _add_lathe_y(
        mesh: Any,
        profile_yr: Sequence[Tuple[float, float]],
        n_seg: int = 28,
        mat_slot: int = 0,
        offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        scale_xz: Tuple[float, float] = (1.0, 1.0),
        flute_amp: float = 0.0,
        flute_freq: int = 8,
    ) -> None:
        R_n = len(profile_yr)
        C_n = n_seg + 1
        grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
        uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
        uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
        ox, oy, oz = offset
        sx, sz = scale_xz
        for i, (yv, rv) in enumerate(profile_yr):
            vc = i / float(max(R_n - 1, 1))
            for j in range(C_n):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
                grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + yv, oz + math.sin(ang) * rv * sz * fl)
                uvs[i, j] = (j / float(n_seg), vc)
                uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
        mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)

    def _add_lathe_z(
        mesh: Any,
        profile_zr: Sequence[Tuple[float, float]],
        n_seg: int = 28,
        mat_slot: int = 0,
        offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        scale_xy: Tuple[float, float] = (1.0, 1.0),
        flute_amp: float = 0.0,
        flute_freq: int = 8,
    ) -> None:
        R_n = len(profile_zr)
        C_n = n_seg + 1
        grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
        uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
        uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
        ox, oy, oz = offset
        sx, sy = scale_xy
        for i, (zv, rv) in enumerate(profile_zr):
            vc = i / float(max(R_n - 1, 1))
            for j in range(C_n):
                ang = (j % n_seg) * (2.0 * math.pi / n_seg)
                fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
                grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + math.sin(ang) * rv * sy * fl, oz + zv)
                uvs[i, j] = (j / float(n_seg), vc)
                uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
        mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)

TAU = 2.0 * math.pi

EXPECTED_34_PROPS: List[str] = [
    "rep_steampunk_pistol",
    "msh_rep_roketstad_rifled_musket",
    "msh_rep_foundry_spontoon_halberd",
    "rep_roketstad_spin_rocket_tube",
    "rep_spin_rocket_round",
    "rep_artillerist_linstock_quadrant",
    "rep_tunnel_sapper_petard_auger",
    "rep_urverkstad_marine_chronometer",
    "rep_urverkstad_refractor_spyglass",
    "rep_guild_theodolite_alidade",
    "rep_clockmaker_escapement_caliper",
    "rep_footfall_ancient_lens_blank",
    "rep_salvager_insulated_busbar_tongs",
    "rep_salvager_circuit_assay_slate",
    "rep_blast_furnace_tapping_bar",
    "rep_wire_draw_swage_plate",
    "rep_hydro_sluice_ratchet_key",
    "rep_lipp_assay_touchstone_case",
    "rep_ting_embargo_lead_seal_stamp",
    "rep_ting_clearing_bearer_bond",
    "rep_nauen_barge_boathook",
    "rep_korsvatn_sounding_lead",
    "rep_alpine_alpenstock_iceaxe",
    "rep_stahlborn_brass_ingot_tongs",
    "rep_salpeter_leach_hydrometer",
    "rep_slavic_gusli_zither",
    "rep_first_citizen_triskelion_mace",
    "rep_frikompani_officer_sabre",
    "Bite_RepAlpineGruyereWheelWedge",
    "Bite_RepFrostoatMeatPirog",
    "Bite_RepCloudberryRyeKvassBread",
    "Sip_RepFootfallPeatScotchFlask",
    "Sip_RepLavauxCanyonWineFlagon",
    "Sip_RepIvanchaiBrassSamovarCup",
]


def _hex_u8(hx: str) -> Tuple[int, int, int]:
    h = hx.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


def _tile_lib_albedo_lin(lib_id: str, sh: int, W: int) -> np.ndarray:
    la_srgb, _, _ = load_pbr_source(lib_id, 512)
    reps_y = max(1, (sh + 511) // 512)
    la = np.tile(la_srgb, (reps_y, 2, 1))[:sh, :W]
    return np.power(np.clip(la, 0.0, 1.0), 2.2).astype(np.float32)


# ==============================================================================
# 1. PURE SLAVIC / CARPATHIAN / REPUBLICAN 1K BAND PAINTERS (0% ENGLISH!)
# ==============================================================================

def _draw_rozetka_pil(
    dc: ImageDraw.ImageDraw,
    dh: ImageDraw.ImageDraw,
    cx: float,
    cy: float,
    rad: float,
    col_ring: Tuple[int, int, int],
    col_petal: Tuple[int, int, int],
    col_hub: Tuple[int, int, int],
) -> None:
    """Carpathian 6-petal compass-rosette (`rozetka`) — 0% formline, 0% English."""
    dc.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], outline=col_ring, width=max(2, int(rad * 0.10)))
    dh.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], outline=228, width=max(2, int(rad * 0.10)))
    for k in range(6):
        a = k * TAU / 6.0
        pts = []
        for st in range(13):
            u = st / 12.0
            w = math.sin(u * math.pi) * rad * 0.24
            d = u * rad * 0.92
            nx, ny = -math.sin(a), math.cos(a)
            pts.append((cx + math.cos(a) * d + nx * w, cy + math.sin(a) * d + ny * w))
        for st in range(12, -1, -1):
            u = st / 12.0
            w = -math.sin(u * math.pi) * rad * 0.24
            d = u * rad * 0.92
            nx, ny = -math.sin(a), math.cos(a)
            pts.append((cx + math.cos(a) * d + nx * w, cy + math.sin(a) * d + ny * w))
        dc.polygon(pts, fill=col_petal, outline=col_ring)
        dh.polygon(pts, fill=232)
    hr = rad * 0.20
    dc.ellipse([cx - hr, cy - hr, cx + hr, cy + hr], fill=col_hub, outline=col_ring)
    dh.ellipse([cx - hr, cy - hr, cx + hr, cy + hr], fill=242)


def _draw_sword_triskelion_pil(
    dc: ImageDraw.ImageDraw,
    dh: ImageDraw.ImageDraw,
    cx: float,
    cy: float,
    rad: float,
    sleeve_rgb: Tuple[int, int, int] = (168, 42, 34),
    blade_rgb: Tuple[int, int, int] = (224, 230, 236),
    brass_rgb: Tuple[int, int, int] = (218, 174, 66),
    cuff_rgb: Tuple[int, int, int] = (38, 76, 124),
) -> None:
    """Canonical Iron Republic emblem: three bent arms in a triskelion holding upright swords."""
    dc.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], outline=brass_rgb, width=max(2, int(rad * 0.09)))
    dh.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], outline=235, width=max(2, int(rad * 0.09)))
    for k in range(3):
        a0 = k * TAU / 3.0 - math.pi * 0.5
        ca, sa = math.cos(a0), math.sin(a0)

        def _rot(lx: float, ly: float) -> Tuple[float, float]:
            return (cx + (lx * ca - ly * sa) * rad, cy + (lx * sa + ly * ca) * rad)

        # Bent arm from hub -> elbow -> fist
        p_sh = _rot(0.0, -0.05)
        p_el = _rot(0.0, -0.44)
        p_wr = _rot(0.28, -0.44)
        arm_w = max(3, int(rad * 0.16))
        dc.line([p_sh, p_el, p_wr], fill=sleeve_rgb, width=arm_w)
        dh.line([p_sh, p_el, p_wr], fill=224, width=arm_w)
        p_cf = _rot(0.22, -0.44)
        dc.line([p_cf, p_wr], fill=cuff_rgb, width=arm_w + 1)
        # Sword blade + crossguard + pommel perpendicular to forearm
        b_base = _rot(0.34, -0.50)
        b_tip = _rot(0.34, -0.92)
        dc.line([b_base, b_tip], fill=blade_rgb, width=max(2, int(rad * 0.10)))
        dh.line([b_base, b_tip], fill=244, width=max(2, int(rad * 0.10)))
        g_l, g_r = _rot(0.18, -0.50), _rot(0.50, -0.50)
        dc.line([g_l, g_r], fill=brass_rgb, width=max(2, int(rad * 0.08)))
        dh.line([g_l, g_r], fill=238, width=max(2, int(rad * 0.08)))
        pm = _rot(0.34, -0.32)
        pr = max(2.0, rad * 0.06)
        dc.ellipse([pm[0] - pr, pm[1] - pr, pm[0] + pr, pm[1] + pr], fill=brass_rgb)
    hr = max(3.0, rad * 0.15)
    dc.ellipse([cx - hr, cy - hr, cx + hr, cy + hr], fill=brass_rgb, outline=sleeve_rgb)
    dh.ellipse([cx - hr, cy - hr, cx + hr, cy + hr], fill=244)


def _draw_hajlandsk_runes_pil(
    dc: ImageDraw.ImageDraw,
    dh: ImageDraw.ImageDraw,
    x0: float,
    y0: float,
    x1: float,
    y1: float,
    n_glyphs: int,
    col: Tuple[int, int, int],
    h_val: int = 86,
) -> None:
    """Purely geometric angular Hajlandsk/runic tally strokes (0% Latin/English characters!)."""
    span_w = max(12.0, x1 - x0)
    gh = max(8.0, y1 - y0)
    step = span_w / max(1, n_glyphs)
    lw = max(2, int(gh * 0.12))
    for i in range(n_glyphs):
        gx = x0 + (i + 0.5) * step
        hw = step * 0.28
        dc.line([(gx, y0), (gx, y1)], fill=col, width=lw)
        dh.line([(gx, y0), (gx, y1)], fill=h_val, width=lw)
        kind = (i * 5 + 3) % 5
        ym = 0.5 * (y0 + y1)
        if kind == 0:
            dc.line([(gx - hw, y0 + gh * 0.25), (gx + hw, ym)], fill=col, width=lw)
            dh.line([(gx - hw, y0 + gh * 0.25), (gx + hw, ym)], fill=h_val, width=lw)
        elif kind == 1:
            dc.line([(gx, y0 + gh * 0.18), (gx + hw, ym), (gx, y1 - gh * 0.18)], fill=col, width=lw)
            dh.line([(gx, y0 + gh * 0.18), (gx + hw, ym), (gx, y1 - gh * 0.18)], fill=h_val, width=lw)
        elif kind == 2:
            dc.line([(gx - hw, ym - gh * 0.22), (gx + hw, ym + gh * 0.22)], fill=col, width=lw)
            dh.line([(gx - hw, ym - gh * 0.22), (gx + hw, ym + gh * 0.22)], fill=h_val, width=lw)
        elif kind == 3:
            dc.line([(gx - hw, y1 - gh * 0.15), (gx, ym - gh * 0.15), (gx + hw, y1 - gh * 0.15)], fill=col, width=lw)
            dh.line([(gx - hw, y1 - gh * 0.15), (gx, ym - gh * 0.15), (gx + hw, y1 - gh * 0.15)], fill=h_val, width=lw)
        else:
            dc.line([(gx - hw, y0 + gh * 0.20), (gx, ym), (gx - hw, y1 - gh * 0.20)], fill=col, width=lw)
            dh.line([(gx - hw, y0 + gh * 0.20), (gx, ym), (gx - hw, y1 - gh * 0.20)], fill=h_val, width=lw)


def _band_vernier_chronometer_dial() -> Callable[[int, int], Dict[str, Any]]:
    """Precision Urverkstad ivory-enamel & brass vernier dial (0% English — tick arcs & triskelion only)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        im = Image.new("RGB", (W, sh_h), (236, 230, 212))
        hm = Image.new("L", (W, sh_h), 132)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        cx, cy = W * 0.5, sh_h * 0.5
        r_m = min(W, sh_h) * 0.44
        brass = (196, 152, 54)
        ink = (26, 30, 38)
        teal = (28, 124, 118)
        dc.ellipse([cx - r_m, cy - r_m, cx + r_m, cy + r_m], outline=brass, width=max(3, int(r_m * 0.10)))
        dh.ellipse([cx - r_m, cy - r_m, cx + r_m, cy + r_m], outline=235, width=max(3, int(r_m * 0.10)))
        for k in range(36):
            ang = k * TAU / 36.0
            r0 = r_m * (0.74 if k % 3 == 0 else 0.82)
            r1 = r_m * 0.92
            col = teal if k % 9 == 0 else ink
            dc.line([(cx + math.cos(ang) * r0, cy + math.sin(ang) * r0), (cx + math.cos(ang) * r1, cy + math.sin(ang) * r1)], fill=col, width=max(2, int(r_m * 0.03)))
            dh.line([(cx + math.cos(ang) * r0, cy + math.sin(ang) * r0), (cx + math.cos(ang) * r1, cy + math.sin(ang) * r1)], fill=90, width=max(2, int(r_m * 0.03)))
        _draw_sword_triskelion_pil(dc, dh, cx, cy, r_m * 0.36)
        dc.line([(cx, cy), (cx + r_m * 0.56, cy - r_m * 0.34)], fill=(28, 52, 92), width=max(3, int(r_m * 0.05)))
        dc.line([(cx, cy), (cx - r_m * 0.28, cy - r_m * 0.62)], fill=(28, 52, 92), width=max(2, int(r_m * 0.04)))
        srgb = np.asarray(im, np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        hgt = np.asarray(hm, np.float32) / 255.0
        rgh = np.full((sh_h, W), 0.22, dtype=np.float32)
        met = np.where(hgt > 0.85, 0.85, 0.04).astype(np.float32)
        ao = np.clip(0.75 + 0.25 * hgt, 0.55, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 2.8}
    return _fn


def _band_ting_bearer_bond() -> Callable[[int, int], Dict[str, Any]]:
    """Linen-rag Ting Clearing Bearer Bond w/ Carpathian rozetka border & Hajlandsk strokes (0% English)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        im = Image.new("RGB", (W, sh_h), (232, 222, 198))
        hm = Image.new("L", (W, sh_h), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        falu = (148, 38, 30)
        blue = (36, 72, 118)
        ochre = (196, 148, 52)
        ink = (42, 34, 28)
        dc.rectangle([14, 10, W - 14, sh_h - 10], outline=falu, width=max(3, sh_h // 32))
        dh.rectangle([14, 10, W - 14, sh_h - 10], outline=212, width=max(3, sh_h // 32))
        _draw_rozetka_pil(dc, dh, W * 0.16, sh_h * 0.50, min(W, sh_h) * 0.28, falu, ochre, blue)
        _draw_sword_triskelion_pil(dc, dh, W * 0.84, sh_h * 0.50, min(W, sh_h) * 0.28)
        _draw_hajlandsk_runes_pil(dc, dh, W * 0.30, sh_h * 0.20, W * 0.70, sh_h * 0.44, 8, ink, 88)
        _draw_hajlandsk_runes_pil(dc, dh, W * 0.30, sh_h * 0.56, W * 0.70, sh_h * 0.80, 8, blue, 88)
        srgb = np.asarray(im, np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        alb_lin = np.clip(0.84 * alb_lin + 0.16 * _tile_lib_albedo_lin("cloth.linen.sea", sh_h, W), 0.0, 1.0)
        hgt = np.asarray(hm, np.float32) / 255.0
        rgh = np.full((sh_h, W), 0.68, dtype=np.float32)
        ao = np.clip(0.76 + 0.24 * hgt, 0.55, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin, "roughness": rgh, "metallic": np.zeros((sh_h, W), np.float32), "height": hgt, "ao": ao, "normal_strength": 2.6}
    return _fn


def _band_quiet_copy_wafer() -> Callable[[int, int], Dict[str, Any]]:
    """Salvaged Footfall / Quiet-Copy silicon-cyan dielectric wafer w/ pure geometric gold bus traces (0% English)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        im = Image.new("RGB", (W, sh_h), (22, 68, 76))
        hm = Image.new("L", (W, sh_h), 116)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        gold = (232, 188, 64)
        cyan = (72, 212, 208)
        for k in range(1, 8):
            yk = int(sh_h * k / 8.0)
            dc.line([(36, yk), (W - 36, yk)], fill=gold if k % 2 == 1 else cyan, width=max(2, sh_h // 48))
            dh.line([(36, yk), (W - 36, yk)], fill=232, width=max(2, sh_h // 48))
        for k in range(1, 10):
            xk = int(W * k / 10.0)
            dc.line([(xk, 18), (xk, sh_h - 18)], fill=gold, width=max(2, sh_h // 52))
            dh.line([(xk, 18), (xk, sh_h - 18)], fill=236, width=max(2, sh_h // 52))
            dc.rectangle([xk - 8, sh_h // 2 - 8, xk + 8, sh_h // 2 + 8], fill=gold)
            dh.rectangle([xk - 8, sh_h // 2 - 8, xk + 8, sh_h // 2 + 8], fill=245)
        srgb = np.asarray(im, np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        hgt = np.asarray(hm, np.float32) / 255.0
        met = np.where(hgt > 0.72, 0.94, 0.12).astype(np.float32)
        rgh = np.where(hgt > 0.72, 0.20, 0.14).astype(np.float32)
        ao = np.clip(0.74 + 0.26 * hgt, 0.55, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}
    return _fn


def _band_carpathian_rozetka_wood(bg_hex: str = "#9e6234") -> Callable[[int, int], Dict[str, Any]]:
    """Carved Carpathian maple/larch wood band with 6-petal rozetka rosettes (0% formline, 0% English)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        im = Image.new("RGB", (W, sh_h), _hex_u8(bg_hex))
        hm = Image.new("L", (W, sh_h), 130)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        falu = (156, 40, 32)
        ochre = (214, 166, 62)
        cream = (238, 228, 206)
        for fx in (0.22, 0.50, 0.78):
            _draw_rozetka_pil(dc, dh, W * fx, sh_h * 0.50, min(W * 0.14, sh_h * 0.38), falu, ochre, cream)
        srgb = np.asarray(im, np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        alb_lin = np.clip(0.76 * alb_lin + 0.24 * _tile_lib_albedo_lin("wood.carved", sh_h, W), 0.0, 1.0)
        hgt = np.asarray(hm, np.float32) / 255.0
        rgh = np.full((sh_h, W), 0.46, dtype=np.float32)
        ao = np.clip(0.72 + 0.28 * hgt, 0.52, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin, "roughness": rgh, "metallic": np.zeros((sh_h, W), np.float32), "height": hgt, "ao": ao, "normal_strength": 3.1}
    return _fn


# ==============================================================================
# 2. 1K PBR EXPORTER & GEOMETRY HELPERS
# ==============================================================================

def _export_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: List[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    stage_nodes: Optional[List[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[List[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    assert prop_id in EXPECTED_34_PROPS, f"Unexpected prop_id: {prop_id}"
    OUT_PROPS_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_PROPS_DIR / f"{prop_id}.glb"

    n_slots = max(1, len(slot_materials))
    H = W = 1024
    alb = np.zeros((H, W, 3), dtype=np.float32)
    ao_1k = np.ones((H, W), dtype=np.float32)
    rgh_1k = np.full((H, W), 0.50, dtype=np.float32)
    met_1k = np.zeros((H, W), dtype=np.float32)
    nrm = np.dstack([np.zeros((H, W), np.float32), np.zeros((H, W), np.float32), np.ones((H, W), np.float32)])
    em_full: Optional[np.ndarray] = None
    em_max = 0.0

    band_h = H // n_slots
    for si, sm in enumerate(slot_materials):
        y0 = si * band_h
        y1 = H if si == n_slots - 1 else (si + 1) * band_h
        sh = y1 - y0

        custom_fn = sm.get("custom_band_fn")
        if custom_fn is not None:
            res = custom_fn(sh, W)
            alb[y0:y1] = np.clip(res["albedo_lin"], 0.0, 1.0)
            ao_1k[y0:y1] = np.clip(res["ao"], 0.25, 1.0)
            rgh_1k[y0:y1] = np.clip(res["roughness"], 0.06, 0.96)
            met_1k[y0:y1] = np.clip(res["metallic"], 0.0, 1.0)
            nrm_s = gnat._sobel_height_to_normal(res["height"].astype(np.float32), float(res.get("normal_strength", 2.8)))
            nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)
            continue

        col_lin = np.asarray(
            gnat.srgb_hex_to_lin(sm["color"]) if isinstance(sm["color"], str) else sm["color"],
            dtype=np.float32,
        )
        met = float(sm.get("metallic", 0.0))
        rgh = float(sm.get("roughness", 0.50))
        relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else "quilted_kazaghand"))
        hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.28, 0.36)
        nrm_s = gnat._sobel_height_to_normal(hgt_s, float(sm.get("relief_strength", 2.7)))
        alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)
        rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

        lib_id = sm.get("library")
        if lib_id:
            lib_alb_srgb, lib_nrm, lib_rgh = load_pbr_source(str(lib_id), 512)
            reps_y = max(1, (sh + 511) // 512)
            la = np.tile(lib_alb_srgb, (reps_y, 2, 1))[:sh, :W]
            ln = np.tile(lib_nrm, (reps_y, 2, 1))[:sh, :W] * 2.0 - 1.0
            lr = np.tile(lib_rgh, (reps_y, 2))[:sh, :W]
            lum = 0.2126 * la[..., 0] + 0.7152 * la[..., 1] + 0.0722 * la[..., 2]
            grain = np.clip(lum / max(float(lum.mean()), 0.08), 0.58, 1.42)[..., None]
            alb_s = np.clip(alb_s * (0.35 + 0.65 * grain), 0.0, 1.0)
            rgh_arr = np.clip(0.58 * rgh_arr + 0.42 * (lr + (rgh - 0.5)), 0.06, 0.96)
            nx = nrm_s[..., 0] * 0.55 + ln[..., 0] * 0.65
            ny = nrm_s[..., 1] * 0.55 + ln[..., 1] * 0.65
            nz = np.maximum(0.2, nrm_s[..., 2] * ln[..., 2])
            inv = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz + 1e-8)
            nrm_s = np.dstack([nx * inv, ny * inv, nz * inv])

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = np.asarray(
                gnat.srgb_hex_to_lin(sm["emissive"]) if isinstance(sm["emissive"], str) else sm["emissive"],
                dtype=np.float32,
            )
            e_en = float(sm.get("emissive_energy", 2.0))
            em_val = ec[None, None, :] * e_en * (0.78 + 0.22 * hgt_s[..., None])
            em_full[y0:y1] = em_val
            em_max = max(em_max, float(em_val.max()))

        alb[y0:y1] = np.clip(alb_s, 0.0, 1.0)
        ao_1k[y0:y1] = ao_s
        rgh_1k[y0:y1] = rgh_arr
        met_1k[y0:y1] = met
        nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

    ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
    rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
    met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
    orm_512 = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])

    bvs: List[Dict[str, Any]] = []
    accs: List[Dict[str, Any]] = []
    blobs: List[bytes] = []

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

    def _emit_mesh_obj(m_obj: gnat.NativePropMesh, m_name: str) -> Dict[str, Any]:
        P_all = np.concatenate(m_obj.P, axis=0).astype(np.float32)
        N_all = np.concatenate(m_obj.N, axis=0).astype(np.float32)
        UV_raw = np.concatenate(m_obj.UV, axis=0).astype(np.float32)
        UV2_all = np.concatenate(m_obj.UV2, axis=0).astype(np.float32)
        M_all = np.concatenate(m_obj.MAT_ID, axis=0)
        assert len(P_all) < 65535, f"{prop_id}:{m_name} exceeds u16 index limit ({len(P_all)})"
        T_all = np.concatenate(m_obj.T, axis=0).astype(np.uint16)

        UV_all = UV_raw.copy()
        for si in range(n_slots):
            mask = M_all == si
            v0 = (si * band_h + 2.0) / H
            v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 2.0) / H
            UV_all[mask, 1] = v0 + np.clip(UV_raw[mask, 1], 0.0, 1.0) * (v1 - v0)

        TAN_all = gnat.compute_lengyel_tangents(P_all, N_all, UV_all, T_all.astype(np.int32))
        return {
            "name": m_name,
            "primitives": [{
                "attributes": {
                    "POSITION": _put_arr(P_all, 5126, "VEC3", 34962, minmax=True),
                    "NORMAL": _put_arr(N_all, 5126, "VEC3", 34962),
                    "TANGENT": _put_arr(TAN_all, 5126, "VEC4", 34962),
                    "TEXCOORD_0": _put_arr(UV_all, 5126, "VEC2", 34962),
                    "TEXCOORD_1": _put_arr(UV2_all, 5126, "VEC2", 34962),
                },
                "indices": _put_arr(T_all.reshape(-1), 5123, "SCALAR", 34963),
                "material": 0,
            }],
        }

    gltf_meshes: List[Dict[str, Any]] = []
    root_children: List[int] = []
    if len(mesh.P) > 0:
        gltf_meshes.append(_emit_mesh_obj(mesh, prop_id))
        gltf_nodes: List[Dict[str, Any]] = [{"name": prop_id, "mesh": 0}]
    else:
        gltf_nodes = [{"name": prop_id}]

    if stage_nodes is not None:
        for st_name, st_mesh, st_tr, st_ex in stage_nodes:
            m_i = len(gltf_meshes)
            gltf_meshes.append(_emit_mesh_obj(st_mesh, f"{st_name}_mesh"))
            nd_i = len(gltf_nodes)
            root_children.append(nd_i)
            nd_obj: Dict[str, Any] = {"name": st_name, "mesh": m_i, "extras": dict(st_ex)}
            if any(abs(float(c)) > 1e-6 for c in st_tr):
                nd_obj["translation"] = [round(float(c), 4) for c in st_tr]
            gltf_nodes.append(nd_obj)

    if marker_nodes is not None:
        for mk_name, mk_tr, mk_ex in marker_nodes:
            nd_i = len(gltf_nodes)
            root_children.append(nd_i)
            gltf_nodes.append({
                "name": mk_name,
                "translation": [round(float(c), 4) for c in mk_tr],
                "extras": dict(mk_ex),
            })

    if root_children:
        gltf_nodes[0]["children"] = root_children

    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []

    def _put_img_bytes(raw: bytes, mime: str, tag: str) -> int:
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": mime, "name": f"{prop_id}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    alb_srgb = np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2)
    alb_buf = io.BytesIO()
    Image.fromarray(np.rint(alb_srgb * 255.0).astype(np.uint8), "RGB").save(alb_buf, "JPEG", quality=95, subsampling=1, optimize=True)
    tx_alb = _put_img_bytes(alb_buf.getvalue(), "image/jpeg", "albedo")

    orm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(orm_512, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(orm_buf, "JPEG", quality=95, subsampling=0, optimize=True)
    tx_orm = _put_img_bytes(orm_buf.getvalue(), "image/jpeg", "orm")

    nrm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(nrm, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(nrm_buf, "JPEG", quality=95, subsampling=1, optimize=True)
    tx_nrm = _put_img_bytes(nrm_buf.getvalue(), "image/jpeg", "normal")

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
        "normalTexture": {"index": tx_nrm, "scale": 0.92},
    }
    if em_full is not None and em_max > 1e-4:
        em_srgb = np.power(np.clip(em_full / em_max, 0.0, 1.0), 1.0 / 2.2)
        em_buf = io.BytesIO()
        Image.fromarray(np.rint(em_srgb * 255.0).astype(np.uint8), "RGB").save(em_buf, "JPEG", quality=95)
        tx_em = _put_img_bytes(em_buf.getvalue(), "image/jpeg", "emissive")
        mat_def["emissiveTexture"] = {"index": tx_em}
        mat_def["emissiveFactor"] = [round(em_max, 4)] * 3

    off = 0
    packed_parts: List[bytes] = []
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
        "asset": {"version": "2.0", "generator": "Krator Iron Republic 1K Prop Compiler v2"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": gltf_nodes,
        "meshes": gltf_meshes,
        "materials": [mat_def],
        "samplers": [{}],
        "images": images,
        "textures": textures,
        "bufferViews": bvs,
        "accessors": accs,
        "buffers": [{"byteLength": len(binb)}],
    }
    js = json.dumps(gltf_j, separators=(",", ":")).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    out_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )

    rec = dict(prop_meta)
    rec["id"] = prop_id
    rec.setdefault("name", rec.get("label", prop_id))
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["people"] = "iron_republic"
    rec.setdefault("culture_label", "Iron Republic")
    rec["godot_native"] = True
    del alb, ao_1k, rgh_1k, met_1k, nrm, em_full, orm_512
    gc.collect()
    return rec


def _add_ring_xz(
    mesh: gnat.NativePropMesh,
    center: Tuple[float, float, float],
    major_r: float,
    minor_r: float,
    mat_slot: int = 0,
    n_u: int = 26,
    n_v: int = 8,
    tilt_x: float = 0.0,
    tilt_z: float = 0.0,
    arc_span: float = TAU,
    arc_start: float = 0.0,
) -> None:
    cx, cy, cz = center
    ca_x, sa_x = math.cos(tilt_x), math.sin(tilt_x)
    ca_z, sa_z = math.cos(tilt_z), math.sin(tilt_z)
    pts: List[Tuple[float, float, float]] = []
    rads: List[Tuple[float, float]] = []
    for i in range(n_u + 1):
        ang = arc_start + (arc_span * i) / n_u
        lx = major_r * math.cos(ang)
        ly = 0.0
        lz = major_r * math.sin(ang)
        y1 = ly * ca_x - lz * sa_x
        z1 = ly * sa_x + lz * ca_x
        x2 = lx * ca_z - y1 * sa_z
        y2 = lx * sa_z + y1 * ca_z
        pts.append((cx + x2, cy + y2, cz + z1))
        rads.append((minor_r, minor_r))
    _add_swept_tube(mesh, pts, rads, mat_slot=mat_slot, n_seg=n_v, cap_ends=(arc_span < TAU - 1e-3))


def _add_single_edged_sabre_blade(
    mesh: gnat.NativePropMesh,
    stations_yzw_t: Sequence[Tuple[float, float, float, float]],
    mat_slot: int = 0,
) -> None:
    """Single-edged sabre blade: sharp cutting edge on `+Z` (`zc + 0.5*w`), thicker flat spine on `-Z` (`zc - 0.5*w`)."""
    R_cnt = len(stations_yzw_t)
    C_cnt = 7
    pts = np.zeros((R_cnt, C_cnt, 3), dtype=np.float32)
    uvs = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
    uv2s = np.zeros((R_cnt, C_cnt, 2), dtype=np.float32)
    for i, (yv, zc, wz, tx) in enumerate(stations_yzw_t):
        vc = i / max(R_cnt - 1, 1)
        z_edge = zc + 0.5 * wz
        z_bevel = zc + 0.08 * wz
        z_spine = zc - 0.5 * wz
        ring = [
            (0.0, yv, z_edge),
            (tx * 0.72, yv, z_bevel),
            (tx, yv, z_spine),
            (0.0, yv, z_spine - 0.0005),
            (-tx, yv, z_spine),
            (-tx * 0.72, yv, z_bevel),
            (0.0, yv, z_edge),
        ]
        for j in range(C_cnt):
            pts[i, j] = ring[j]
            uvs[i, j] = (j / 6.0, vc)
            uv2s[i, j] = (1.0 if j in (0, 6) else (-1.0 if j == 3 else 0.0), 2.0 * vc - 1.0)
    mesh._append_grid(pts, uvs, mat_slot, uv2s=uv2s)


def _add_3d_triskelion_crest(
    mesh: gnat.NativePropMesh,
    center: Tuple[float, float, float],
    radius: float,
    mat_ring: int,
    mat_blades: int,
    face_z: bool = True,
) -> None:
    """Sculpted 3D three-arm sword triskelion roundel in XY (`face_z=True`) or YZ (`face_z=False`)."""
    cx, cy, cz = center
    if face_z:
        _add_ring_xz(mesh, center, radius, radius * 0.12, mat_slot=mat_ring, n_u=24, n_v=8, tilt_x=math.pi * 0.5)
        for k in range(3):
            a = k * TAU / 3.0 + math.pi * 0.5
            ca, sa = math.cos(a), math.sin(a)
            p_hub = (cx, cy, cz)
            p_elb = (cx + ca * radius * 0.42, cy + sa * radius * 0.42, cz)
            p_tip = (cx + math.cos(a + 0.62) * radius * 0.88, cy + math.sin(a + 0.62) * radius * 0.88, cz)
            _add_swept_tube(mesh, [p_hub, p_elb], [(radius * 0.11, radius * 0.09)] * 2, mat_slot=mat_ring, n_seg=8)
            _add_swept_tube(mesh, [p_elb, p_tip], [(radius * 0.09, radius * 0.05), (radius * 0.03, radius * 0.02)], mat_slot=mat_blades, n_seg=8)
    else:
        _add_ring_xz(mesh, center, radius, radius * 0.12, mat_slot=mat_ring, n_u=24, n_v=8, tilt_z=math.pi * 0.5)
        for k in range(3):
            a = k * TAU / 3.0 + math.pi * 0.5
            ca, sa = math.cos(a), math.sin(a)
            p_hub = (cx, cy, cz)
            p_elb = (cx, cy + sa * radius * 0.42, cz + ca * radius * 0.42)
            p_tip = (cx, cy + math.sin(a + 0.62) * radius * 0.88, cz + math.cos(a + 0.62) * radius * 0.88)
            _add_swept_tube(mesh, [p_hub, p_elb], [(radius * 0.11, radius * 0.09)] * 2, mat_slot=mat_ring, n_seg=8)
            _add_swept_tube(mesh, [p_elb, p_tip], [(radius * 0.09, radius * 0.05), (radius * 0.03, radius * 0.02)], mat_slot=mat_blades, n_seg=8)


# ==============================================================================
# 3. CANONICAL IRON REPUBLIC MATERIAL SLOTS
# ==============================================================================

MAT_WALNUT = {"color": "#4f3422", "metallic": 0.00, "roughness": 0.48, "library": "wood.carved.reddish", "relief": "pleated_hakama"}
MAT_ASH_LARCH = {"color": "#9b7042", "metallic": 0.00, "roughness": 0.54, "library": "wood.softwood", "relief": "pleated_hakama"}
MAT_FALU_RED = {"color": "#8e261e", "metallic": 0.00, "roughness": 0.58, "library": "wood.painted", "relief": "pleated_hakama"}
MAT_BRASS = {"color": "#d6a43e", "metallic": 0.94, "roughness": 0.23, "library": "metal.brass.burnished", "relief": "watered_fluted"}
MAT_COPPER = {"color": "#ca6838", "metallic": 0.93, "roughness": 0.25, "library": "metal.copper.mantra", "relief": "watered_fluted"}
MAT_STEEL_DARK = {"color": "#383d45", "metallic": 0.90, "roughness": 0.34, "library": "metal.plate.riveted.painted", "relief": "watered_fluted"}
MAT_STEEL_BRIGHT = {"color": "#c6cdd6", "metallic": 0.95, "roughness": 0.21, "library": "metal.steel.brushed", "relief": "watered_fluted"}
MAT_IRON_FORGED = {"color": "#282b30", "metallic": 0.88, "roughness": 0.42, "library": "metal.iron.pitted", "relief": "salamander_scute"}
MAT_PEWTER_LEAD = {"color": "#7c828a", "metallic": 0.86, "roughness": 0.36, "library": "metal.steel.hammered", "relief": "salamander_scute"}
MAT_LEATHER_DARK = {"color": "#342319", "metallic": 0.00, "roughness": 0.56, "library": "leather.foundry.pigskin", "relief": "quilted_kazaghand"}
MAT_RUBBER_INSUL = {"color": "#1e2024", "metallic": 0.00, "roughness": 0.68, "library": "leather.foundry.pigskin", "relief": "pleated_hakama"}
MAT_ZSOLNAY_TEAL = {"color": "#1b7a74", "metallic": 0.08, "roughness": 0.16, "library": "roof.tile.zsolnay.teal", "relief": "salamander_scute"}
MAT_CYAN_OPTIC = {
    "color": "#64e8ea", "metallic": 0.08, "roughness": 0.09, "library": "glass.moonglass",
    "emissive": "#2ed4dc", "emissive_energy": 1.65, "relief": "",
}
MAT_SLAG_GLOW = {
    "color": "#ff9e2c", "metallic": 0.05, "roughness": 0.18,
    "emissive": "#ff6210", "emissive_energy": 2.85, "relief": "",
}
MAT_ROPE_HEMP = {"color": "#a88c5c", "metallic": 0.00, "roughness": 0.78, "library": "fibre.rope.twist", "relief": "pleated_hakama"}


# ==============================================================================
# 4. BUILD ALL 34 IRON REPUBLIC PROPS & EDIBLES
# ==============================================================================

def build_all_34_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # 1. rep_steampunk_pistol (`grip: "trigger"`, `kind: "pistol"`, `+Z` octagonal barrel)
    m = gnat.NativePropMesh()
    # Checkered walnut raked pistol grip (`-Z` / `-Y`) + brass pommel cap
    _add_swept_tube(
        m,
        [(0.0, -0.106, -0.072), (0.0, -0.068, -0.050), (0.0, -0.028, -0.028), (0.0, 0.012, -0.008)],
        [(0.016, 0.024), (0.0155, 0.023), (0.015, 0.022), (0.016, 0.022)],
        mat_slot=0, n_seg=16,
    )
    _add_lathe_y(m, [(-0.012, 0.004), (-0.004, 0.022), (0.006, 0.020)], n_seg=16, mat_slot=1, offset=(0.0, -0.108, -0.074))
    # Stahlborn brass breech receiver & toggle block (`z = -0.02 .. +0.075`)
    m.add_box((0.0, 0.030, 0.028), (0.018, 0.022, 0.048), mat_slot=1, bevel=0.003)
    # Octagonal rifled dark-steel barrel (`n_seg=8`, `z = +0.065 .. +0.265`) + brass muzzle collar
    _add_lathe_z(m, [(0.065, 0.0145), (0.252, 0.0130), (0.265, 0.0145), (0.268, 0.008)], n_seg=8, mat_slot=2, offset=(0.0, 0.038, 0.0))
    _add_lathe_z(m, [(0.145, 0.0155), (0.162, 0.0160)], n_seg=16, mat_slot=1, offset=(0.0, 0.038, 0.0))
    # Under-barrel Stahlborn brass pneumatic/recoil cylinder + copper transfer tube
    _add_lathe_z(m, [(0.068, 0.004), (0.074, 0.0105), (0.215, 0.0105), (0.222, 0.004)], n_seg=16, mat_slot=1, offset=(0.0, 0.014, 0.0))
    _add_lathe_z(m, [(0.080, 0.0035), (0.195, 0.0035)], n_seg=10, mat_slot=3, offset=(0.015, 0.024, 0.0))
    # Top `+Y` brass sights, cocked steel hammer & trigger guard
    m.add_box((0.0, 0.056, 0.015), (0.004, 0.006, 0.008), mat_slot=1)
    m.add_box((0.0, 0.055, 0.248), (0.0025, 0.007, 0.006), mat_slot=1)
    _add_swept_tube(m, [(0.0, 0.042, -0.012), (0.0, 0.068, -0.024), (0.0, 0.062, -0.005)], [(0.0035, 0.005)] * 3, mat_slot=2, n_seg=8)
    _add_swept_tube(m, [(0.0, 0.006, -0.012), (0.0, -0.028, 0.018), (0.0, 0.008, 0.048)], [(0.0035, 0.005)] * 3, mat_slot=1, n_seg=10)
    props.append(_export_prop_glb(
        "rep_steampunk_pistol", m,
        [MAT_WALNUT, MAT_BRASS, MAT_STEEL_DARK, MAT_COPPER],
        {
            "label": "Stahlborn Brass & Walnut Octagonal Breech-Loading Pistol",
            "hand": "R", "kind": "pistol", "grip": "trigger",
            "subset": "Republic Firearms",
            "support": [0.04, -0.03, 0.02, 0.04, -0.03, 0.02],
        },
    ))

    # 2. msh_rep_roketstad_rifled_musket (`grip: "trigger"`, `kind: "rifle"`, `+Z` barrel)
    m = gnat.NativePropMesh()
    # Carpathian walnut buttstock (`z = -0.37 .. -0.02`) & forend (`z = +0.02 .. +0.54`)
    _add_swept_tube(
        m,
        [(0.0, -0.058, -0.37), (0.0, -0.040, -0.24), (0.0, -0.018, -0.10), (0.0, 0.006, -0.01), (0.0, 0.014, 0.28), (0.0, 0.016, 0.54)],
        [(0.017, 0.052), (0.016, 0.044), (0.015, 0.028), (0.017, 0.024), (0.016, 0.018), (0.013, 0.015)],
        mat_slot=0, n_seg=14,
    )
    m.add_box((0.0, -0.058, -0.372), (0.018, 0.053, 0.006), mat_slot=1)  # Brass buttplate
    # Roketstad falling-block steel breech receiver (`z = -0.02 .. +0.13`)
    m.add_box((0.0, 0.026, 0.055), (0.019, 0.024, 0.075), mat_slot=2, bevel=0.004)
    # Octagonal-to-round rifled steel barrel (`z = +0.12 .. +0.84`) + cleaning rod
    _add_lathe_z(m, [(0.12, 0.0145), (0.34, 0.0135)], n_seg=8, mat_slot=2, offset=(0.0, 0.032, 0.0))
    _add_lathe_z(m, [(0.33, 0.0132), (0.82, 0.0118), (0.84, 0.0132), (0.845, 0.007)], n_seg=16, mat_slot=3, offset=(0.0, 0.032, 0.0))
    _add_lathe_z(m, [(0.16, 0.0042), (0.78, 0.0042)], n_seg=10, mat_slot=3, offset=(0.0, 0.008, 0.0))
    # Three Stahlborn brass barrel bands + elevated brass tangent ladder sight (`+Y`) + trigger guard
    for zb in (0.20, 0.36, 0.52):
        m.add_box((0.0, 0.022, zb), (0.018, 0.022, 0.012), mat_slot=1, bevel=0.003)
    m.add_box((0.0, 0.064, 0.16), (0.007, 0.020, 0.005), mat_slot=1)  # Brass tangent ladder sight
    m.add_box((0.0, 0.050, 0.80), (0.003, 0.008, 0.008), mat_slot=1)  # Front sight
    _add_swept_tube(m, [(0.0, 0.002, -0.02), (0.0, -0.034, 0.02), (0.0, 0.006, 0.065)], [(0.004, 0.006)] * 3, mat_slot=1, n_seg=10)
    props.append(_export_prop_glb(
        "msh_rep_roketstad_rifled_musket", m,
        [MAT_WALNUT, MAT_BRASS, MAT_STEEL_DARK, MAT_STEEL_BRIGHT],
        {
            "label": "Roketstad Steel-Breech Rifled Musket w/ Brass Tangent Sight",
            "hand": "R", "kind": "rifle", "grip": "trigger",
            "subset": "Republic Firearms",
            "support": [0.0, 0.05, 0.16, 0.0, 0.05, 0.44],
            "stock": [0.0, 0.0, -0.08, 0.0, 0.0, -0.37, 0.045, 0.02, 0.06],
        },
    ))

    # 3. msh_rep_foundry_spontoon_halberd (`+Y` shaft/blade, riveted steel & ash w/ triskelion pierce)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.78, 0.003), (-0.70, 0.018), (-0.64, 0.0165), (0.68, 0.0165), (0.76, 0.021)], n_seg=12, mat_slot=0)
    _add_lathe_y(m, [(-0.79, 0.002), (-0.71, 0.019), (-0.65, 0.0175)], n_seg=12, mat_slot=2)  # Steel butt-spike
    _add_lathe_y(m, [(0.56, 0.0175), (0.68, 0.0185)], n_seg=14, mat_slot=4)  # Falu-red guild collar
    _add_helical_cord(m, lambda t: (math.cos(t * 24.0) * 0.0175, -0.08 + 0.22 * t, math.sin(t * 24.0) * 0.0175), 28, 0.003, mat_slot=3, n_seg=6)
    # Riveted dark-steel socket & side langets + brass cross-lug bar
    _add_lathe_y(m, [(0.68, 0.019), (0.78, 0.024), (0.84, 0.020)], n_seg=12, mat_slot=2)
    m.add_box((0.0, 0.80, 0.0), (0.010, 0.012, 0.115), mat_slot=1, bevel=0.003)
    # Broad spontoon spearhead (`y = 0.82 .. 1.36`) + central brass triskelion medallion at `y = 0.90`
    m.add_blade([
        (0.82, 0.0, 0.068, 0.0075),
        (0.92, 0.0, 0.092, 0.0070),
        (1.08, 0.0, 0.064, 0.0058),
        (1.24, 0.0, 0.034, 0.0042),
        (1.36, 0.0, 0.003, 0.0015),
    ], mat_slot=1 if False else 5)
    _add_3d_triskelion_crest(m, (0.009, 0.91, 0.0), 0.028, mat_ring=1, mat_blades=5, face_z=False)
    _add_3d_triskelion_crest(m, (-0.009, 0.91, 0.0), 0.028, mat_ring=1, mat_blades=5, face_z=False)
    # Forward `+Z` halberd axe-fluke & rear `-Z` armor beak (`y = 0.78 .. 0.98`)
    _add_swept_tube(m, [(0.0, 0.86, 0.02), (0.0, 0.88, 0.09), (0.0, 0.96, 0.135), (0.0, 0.78, 0.132)], [(0.005, 0.022), (0.004, 0.048), (0.002, 0.028), (0.002, 0.026)], mat_slot=5, n_seg=8)
    _add_swept_tube(m, [(0.0, 0.87, -0.02), (0.0, 0.85, -0.085), (0.0, 0.81, -0.125)], [(0.006, 0.018), (0.005, 0.012), (0.002, 0.004)], mat_slot=5, n_seg=8)
    props.append(_export_prop_glb(
        "msh_rep_foundry_spontoon_halberd", m,
        [MAT_ASH_LARCH, MAT_BRASS, MAT_STEEL_DARK, MAT_LEATHER_DARK, MAT_FALU_RED, MAT_STEEL_BRIGHT],
        {
            "label": "Republic Foundry Guild Spontoon-Halberd w/ Triskelion Pierce",
            "hand": "R", "kind": "spear", "grip": "fist",
            "subset": "Republic Arms",
            "support": [0.0, 0.25, 0.0, 0.0, 0.58, 0.0],
            "blade": [0.76, 1.36],
        },
    ))

    # 4. rep_roketstad_spin_rocket_tube (`grip: "trigger"`, `kind: "rifle"`, `+Z` vented steel tube w/ brass blast shield)
    m = gnat.NativePropMesh()
    # Vented riveted dark-steel launcher tube (`z = -0.37 .. +0.66`, centered at `y = +0.056`)
    _add_lathe_z(
        m,
        [(-0.37, 0.058), (-0.30, 0.044), (0.62, 0.044), (0.66, 0.050), (0.665, 0.036), (-0.365, 0.036)],
        n_seg=22, mat_slot=0, offset=(0.0, 0.056, 0.0),
    )
    # Falu-red ordnance band & four riveted brass reinforcing collars
    _add_lathe_z(m, [(0.42, 0.0455), (0.52, 0.0455)], n_seg=22, mat_slot=3, offset=(0.0, 0.056, 0.0))
    for zr in (-0.22, 0.02, 0.26, 0.58):
        _add_lathe_z(m, [(zr - 0.014, 0.046), (zr, 0.0485), (zr + 0.014, 0.046)], n_seg=22, mat_slot=1, offset=(0.0, 0.056, 0.0))
    # Walnut rear pistol grip at `(0,0,0)`, padded shoulder saddle (`z = -0.24..-0.10`), and forward support handle (`z = +0.30`)
    _add_swept_tube(m, [(0.0, -0.088, -0.035), (0.0, -0.020, -0.010), (0.0, 0.020, 0.005)], [(0.016, 0.022)] * 3, mat_slot=2, n_seg=12)
    m.add_box((0.0, 0.002, -0.19), (0.024, 0.018, 0.085), mat_slot=4, bevel=0.004)
    _add_swept_tube(m, [(0.0, -0.045, 0.30), (0.0, 0.018, 0.30)], [(0.015, 0.019)] * 2, mat_slot=2, n_seg=12)
    _add_swept_tube(m, [(0.0, -0.005, -0.01), (0.0, -0.038, 0.025), (0.0, 0.012, 0.055)], [(0.004, 0.006)] * 3, mat_slot=1, n_seg=8)
    # Angled Stahlborn burnished brass blast shield (`z = +0.20`) w/ cyan Footfall sighting port & quadrant sight
    m.add_box((-0.058, 0.082, 0.20), (0.042, 0.068, 0.006), mat_slot=1, bevel=0.002)
    m.add_box((-0.058, 0.112, 0.205), (0.018, 0.014, 0.007), mat_slot=5, bevel=0.002)
    m.add_box((0.0, 0.118, 0.20), (0.005, 0.020, 0.018), mat_slot=1)
    props.append(_export_prop_glb(
        "rep_roketstad_spin_rocket_tube", m,
        [MAT_STEEL_DARK, MAT_BRASS, MAT_WALNUT, MAT_FALU_RED, MAT_LEATHER_DARK, MAT_CYAN_OPTIC],
        {
            "label": "Roketstad Vented Steel Spin-Rocket Launcher Tube w/ Brass Blast Shield",
            "hand": "R", "kind": "rifle", "grip": "trigger",
            "subset": "Republic Ordnance",
            "support": [0.0, 0.05, 0.16, 0.0, 0.05, 0.44],
            "stock": [0.0, 0.0, -0.08, 0.0, 0.0, -0.37, 0.045, 0.02, 0.06],
        },
    ))

    # 5. rep_spin_rocket_round (machined steel ogive spin-stabilized rocket shell w/ angled base venturi nozzles & falu-red band)
    m = gnat.NativePropMesh()
    _add_lathe_y(
        m,
        [(-0.21, 0.005), (-0.205, 0.041), (0.09, 0.042), (0.16, 0.036), (0.23, 0.022), (0.275, 0.009)],
        n_seg=26, mat_slot=0,
    )
    # Brass point-detonating nose fuze + bourrelet driving bands + falu-red warhead band
    _add_lathe_y(m, [(0.268, 0.010), (0.295, 0.006), (0.305, 0.002)], n_seg=18, mat_slot=1)
    for yb in (-0.15, 0.06):
        _add_lathe_y(m, [(yb - 0.008, 0.0435), (yb + 0.008, 0.0435)], n_seg=26, mat_slot=1)
    _add_lathe_y(m, [(0.08, 0.043), (0.145, 0.039)], n_seg=26, mat_slot=2)
    # 6 angled base spin-stabilizing venturi nozzles around `r = 0.027`
    for k in range(6):
        ang = k * TAU / 6.0
        bx, bz = math.cos(ang) * 0.026, math.sin(ang) * 0.026
        tx, tz = -math.sin(ang) * 0.012, math.cos(ang) * 0.012
        _add_swept_tube(
            m,
            [(bx, -0.20, bz), (bx + tx, -0.255, bz + tz)],
            [(0.0075, 0.0075), (0.0115, 0.0115)],
            mat_slot=3, n_seg=12,
        )
    props.append(_export_prop_glb(
        "rep_spin_rocket_round", m,
        [MAT_STEEL_BRIGHT, MAT_BRASS, MAT_FALU_RED, MAT_STEEL_DARK],
        {
            "label": "Roketstad Machined Ogive Spin-Stabilized Rocket Round",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "subset": "Republic Ordnance",
        },
    ))

    # 6. rep_artillerist_linstock_quadrant (brass gunner's elevation quadrant & slowmatch linstock staff)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.66, 0.003), (-0.58, 0.016), (0.76, 0.0155), (0.82, 0.021)], n_seg=16, mat_slot=0)
    _add_lathe_y(m, [(-0.67, 0.002), (-0.58, 0.017)], n_seg=14, mat_slot=2)
    _add_helical_cord(m, lambda t: (math.cos(t * 20.0) * 0.0165, -0.10 + 0.22 * t, math.sin(t * 20.0) * 0.0165), 26, 0.0028, mat_slot=3, n_seg=6)
    # Graduated 90-deg brass elevation quadrant arc (`y = 0.80..0.98, z = 0..+0.16`) + plumb-bob
    _add_ring_xz(m, (0.0, 0.80, 0.0), 0.145, 0.006, mat_slot=1, n_u=16, n_v=8, tilt_z=math.pi * 0.5, arc_span=math.pi * 0.55, arc_start=0.0)
    m.add_box((0.0, 0.80, 0.072), (0.004, 0.008, 0.072), mat_slot=1)
    _add_swept_tube(m, [(0.0, 0.94, 0.02), (0.0, 0.82, 0.055)], [(0.002, 0.002)] * 2, mat_slot=3, n_seg=6)
    _add_lathe_y(m, [(0.79, 0.002), (0.815, 0.012), (0.825, 0.004)], n_seg=12, mat_slot=1, offset=(0.0, 0.0, 0.055))
    # Forked brass slowmatch serpentine jaws (`+-Z`) + glowing smoldering slowmatch tips
    for sgn in (-1.0, 1.0):
        _add_swept_tube(
            m,
            [(0.0, 0.82, 0.0), (0.0, 0.90, sgn * 0.075), (0.0, 1.01, sgn * 0.095)],
            [(0.009, 0.009), (0.0075, 0.0075), (0.006, 0.006)],
            mat_slot=1, n_seg=10,
        )
        _add_swept_tube(
            m,
            [(0.0, 0.99, sgn * 0.092), (0.0, 1.045, sgn * 0.118)],
            [(0.0055, 0.0055), (0.0045, 0.0045)],
            mat_slot=4, n_seg=8,
        )
    props.append(_export_prop_glb(
        "rep_artillerist_linstock_quadrant", m,
        [MAT_ASH_LARCH, MAT_BRASS, MAT_STEEL_DARK, MAT_ROPE_HEMP, MAT_SLAG_GLOW],
        {
            "label": "Republic Artillerist Brass Quadrant & Slowmatch Linstock Staff",
            "hand": "R", "kind": "staff", "grip": "fist",
            "subset": "Republic Ordnance",
            "blade": [0.80, 1.05],
        },
    ))

    # 7. rep_tunnel_sapper_petard_auger (T-handle Alpine rock-boring spiral auger w/ brass depth collar)
    m = gnat.NativePropMesh()
    # Cross T-handle at `y = -0.15` along `+-Z` + leather-wrapped grip stem around `[0,0,0]`
    _add_swept_tube(m, [(0.0, -0.15, -0.175), (0.0, -0.15, 0.175)], [(0.016, 0.016)] * 2, mat_slot=0, n_seg=14)
    for sz in (-0.178, 0.178):
        _add_lathe_z(m, [(sz - 0.008, 0.018), (sz + 0.008, 0.018)], n_seg=14, mat_slot=1, offset=(0.0, -0.15, 0.0))
    _add_lathe_y(m, [(-0.15, 0.015), (0.16, 0.0145), (0.62, 0.010)], n_seg=14, mat_slot=2)
    _add_lathe_y(m, [(-0.07, 0.0165), (0.08, 0.0165)], n_seg=16, mat_slot=3)
    # Adjustable Stahlborn brass depth-stop collar w/ wing-screw at `y = +0.16`
    _add_lathe_y(m, [(0.145, 0.025), (0.180, 0.025)], n_seg=18, mat_slot=1)
    m.add_box((0.0, 0.162, 0.032), (0.006, 0.014, 0.016), mat_slot=1)
    # Bold twisted spiral rock-boring auger flights (`y = +0.20 .. +0.62`) + fishtail carbide bit (`+0.66`)
    _add_swept_tube(
        m,
        [(0.0, 0.20 + 0.035 * k, 0.0) for k in range(13)],
        [(0.028, 0.007)] * 11 + [(0.022, 0.006), (0.008, 0.004)],
        mat_slot=4, n_seg=14, flute_amp=0.22, flute_freq=2, twist_rad=22.0,
    )
    m.add_blade([(0.60, 0.0, 0.044, 0.006), (0.645, 0.0, 0.036, 0.005), (0.675, 0.0, 0.004, 0.002)], mat_slot=4)
    props.append(_export_prop_glb(
        "rep_tunnel_sapper_petard_auger", m,
        [MAT_ASH_LARCH, MAT_BRASS, MAT_STEEL_DARK, MAT_LEATHER_DARK, MAT_STEEL_BRIGHT],
        {
            "label": "Karst-Tunnel Sapper T-Handle Spiral Petard Rock Auger",
            "hand": "R", "kind": "tool", "grip": "fist",
            "subset": "Republic Engineering",
        },
    ))

    # 8. rep_urverkstad_marine_chronometer (`hand: "L"`, gimbaled brass chronometer in open Carpathian walnut box)
    m = gnat.NativePropMesh()
    ox = 0.042
    # Open Carpathian walnut box walls & base + brass corner brackets
    m.add_box((ox, -0.018, 0.0), (0.076, 0.010, 0.076), mat_slot=0, bevel=0.003)
    for sx in (-0.068, 0.068):
        m.add_box((ox + sx, 0.012, 0.0), (0.008, 0.024, 0.076), mat_slot=0, bevel=0.002)
    for sz in (-0.068, 0.068):
        m.add_box((ox, 0.012, sz), (0.062, 0.024, 0.008), mat_slot=0, bevel=0.002)
    m.add_box((ox, 0.012, 0.076), (0.024, 0.012, 0.004), mat_slot=1)  # Front brass clasp
    # Hinged open walnut lid at `-Z` inlaid with Carpathian rozetka medallion
    m.add_box((ox, 0.098, -0.076), (0.075, 0.066, 0.007), mat_slot=0, bevel=0.003)
    m.add_box((ox, 0.098, -0.068), (0.056, 0.046, 0.002), mat_slot=3)
    # Concentric Stahlborn brass gimbal ring + central chronometer bowl & non-English vernier dial
    _add_ring_xz(m, (ox, 0.024, 0.0), 0.054, 0.0045, mat_slot=1, n_u=24, n_v=8)
    _add_lathe_y(m, [(-0.012, 0.038), (0.028, 0.044), (0.032, 0.046)], n_seg=26, mat_slot=1, offset=(ox, 0.0, 0.0))
    _add_lathe_y(m, [(0.0325, 0.002), (0.033, 0.042)], n_seg=26, mat_slot=2, offset=(ox, 0.0, 0.0))
    props.append(_export_prop_glb(
        "rep_urverkstad_marine_chronometer", m,
        [
            MAT_WALNUT,
            MAT_BRASS,
            {"custom_band_fn": _band_vernier_chronometer_dial()},
            {"custom_band_fn": _band_carpathian_rozetka_wood("#6a4228")},
        ],
        {
            "label": "Urverkstad Gimbaled Brass Lake-Barge Chronometer in Walnut Box",
            "hand": "L", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "subset": "Urverkstad Horology & Optics",
        },
    ))

    # 9. rep_urverkstad_refractor_spyglass (3-draw burnished brass & leather refractor telescope w/ cyan Footfall objective lens)
    m = gnat.NativePropMesh()
    # 3-draw stepped burnished brass tubes (`y = -0.18 .. +0.33`) + stitched leather barrel grip
    _add_lathe_y(
        m,
        [
            (-0.185, 0.008), (-0.178, 0.018), (-0.095, 0.018), (-0.092, 0.023),
            (0.025, 0.023), (0.028, 0.029), (0.195, 0.029), (0.200, 0.035),
            (0.325, 0.035), (0.330, 0.031), (0.295, 0.030),
        ],
        n_seg=28, mat_slot=0,
    )
    _add_lathe_y(m, [(0.035, 0.0302), (0.188, 0.0302)], n_seg=28, mat_slot=1)  # Leather wrap
    for yc, rc in ((-0.093, 0.0245), (0.027, 0.031), (0.198, 0.0368)):
        _add_lathe_y(m, [(yc - 0.006, rc), (yc + 0.006, rc)], n_seg=28, mat_slot=0)  # Knurled draw collars
    # Salvaged cyan-glowing Footfall optical glass objective lens (`y = +0.305`) & eyepiece (`-0.184`)
    _add_lathe_y(m, [(0.302, 0.030), (0.312, 0.016), (0.315, 0.002)], n_seg=24, mat_slot=2)
    _add_lathe_y(m, [(-0.186, 0.002), (-0.184, 0.011)], n_seg=18, mat_slot=2)
    props.append(_export_prop_glb(
        "rep_urverkstad_refractor_spyglass", m,
        [MAT_BRASS, MAT_LEATHER_DARK, MAT_CYAN_OPTIC],
        {
            "label": "Urverkstad 3-Draw Brass Refractor Spyglass w/ Footfall Cyan Objective",
            "hand": "R", "kind": "tool", "grip": "fist",
            "subset": "Urverkstad Horology & Optics",
        },
    ))

    # 10. rep_guild_theodolite_alidade (precision brass vernier alidade & spirit-level surveying rule)
    m = gnat.NativePropMesh()
    # Central grip pedestal around `(0,0,0)` + beveled brass vernier surveying rule (`y = -0.23 .. +0.25`)
    _add_lathe_y(m, [(-0.055, 0.015), (0.055, 0.015)], n_seg=16, mat_slot=3)
    m.add_box((0.020, 0.010, 0.0), (0.006, 0.240, 0.026), mat_slot=0, bevel=0.002)
    # Tubular cyan/green glass spirit-level bubble vial in brass cradle (`y = -0.04..+0.06, z = +0.022`)
    _add_lathe_y(m, [(-0.045, 0.008), (0.065, 0.008)], n_seg=16, mat_slot=2, offset=(0.026, 0.0, 0.018))
    for yc in (-0.042, 0.062):
        m.add_box((0.026, yc, 0.014), (0.010, 0.006, 0.014), mat_slot=0)
    # Twin folding slotted brass sighting vanes projecting `+Z` at `y = -0.21` and `y = +0.23` + compass box
    for yv in (-0.21, 0.23):
        m.add_box((0.026, yv, 0.052), (0.004, 0.012, 0.052), mat_slot=0, bevel=0.0015)
        m.add_box((0.026, yv, 0.056), (0.005, 0.003, 0.038), mat_slot=1)
    _add_lathe_z(m, [(0.004, 0.028), (0.018, 0.028)], n_seg=20, mat_slot=0, offset=(0.026, 0.12, 0.0))
    _add_lathe_z(m, [(0.0185, 0.023), (0.019, 0.002)], n_seg=20, mat_slot=4, offset=(0.026, 0.12, 0.0))
    props.append(_export_prop_glb(
        "rep_guild_theodolite_alidade", m,
        [MAT_BRASS, MAT_STEEL_BRIGHT, MAT_CYAN_OPTIC, MAT_WALNUT, {"custom_band_fn": _band_vernier_chronometer_dial()}],
        {
            "label": "Mechanics' Guild Brass Vernier Alidade & Spirit-Level Rule",
            "hand": "R", "kind": "tool", "grip": "fist",
            "subset": "Urverkstad Horology & Optics",
        },
    ))

    # 11. rep_clockmaker_escapement_caliper (fine steel & brass deadbeat-escapement depthing tool / vernier caliper)
    m = gnat.NativePropMesh()
    # Knurled brass grip stem (`y = -0.10 .. +0.04`) + H-frame depthing crossbar
    _add_lathe_y(m, [(-0.105, 0.005), (-0.095, 0.014), (0.035, 0.014), (0.045, 0.018)], n_seg=18, mat_slot=0)
    m.add_box((0.0, 0.052, 0.0), (0.009, 0.014, 0.068), mat_slot=0, bevel=0.002)
    # Micrometer brass adjusting screw spanning `+-Z`
    _add_swept_tube(m, [(0.0, 0.095, -0.078), (0.0, 0.095, 0.078)], [(0.0045, 0.0045)] * 2, mat_slot=0, n_seg=12)
    _add_lathe_z(m, [(0.074, 0.015), (0.088, 0.015)], n_seg=18, mat_slot=0, offset=(0.0, 0.095, 0.0))
    # Twin curved brushed-steel caliper horns (`y = +0.05 .. +0.23`) converging on a miniature toothed brass escapement wheel!
    for sgn in (-1.0, 1.0):
        _add_swept_tube(
            m,
            [(0.0, 0.052, sgn * 0.058), (0.0, 0.135, sgn * 0.066), (0.0, 0.205, sgn * 0.038), (0.0, 0.228, sgn * 0.012)],
            [(0.006, 0.010), (0.005, 0.009), (0.004, 0.007), (0.002, 0.003)],
            mat_slot=1, n_seg=10,
        )
    # Miniature brass deadbeat escapement wheel (`y = +0.228`) held in caliper jaws
    _add_lathe_x_ring = _add_ring_xz(m, (0.0, 0.226, 0.0), 0.026, 0.0035, mat_slot=0, n_u=18, n_v=8, tilt_z=math.pi * 0.5)
    m.add_box((0.0, 0.226, 0.0), (0.011, 0.003, 0.025), mat_slot=0)
    m.add_box((0.0, 0.226, 0.0), (0.011, 0.025, 0.003), mat_slot=0)
    props.append(_export_prop_glb(
        "rep_clockmaker_escapement_caliper", m,
        [MAT_BRASS, MAT_STEEL_BRIGHT],
        {
            "label": "Urverkstad Clockmaker's Deadbeat-Escapement Depthing Caliper",
            "hand": "R", "kind": "tool", "grip": "fist",
            "subset": "Urverkstad Horology & Optics",
        },
    ))

    # 12. rep_footfall_ancient_lens_blank (`hand: "L"`, brass-clamped cyan-glowing Footfall salvaged optical glass blank)
    m = gnat.NativePropMesh()
    ox = 0.036
    # Thick meniscus salvaged cyan-glowing Footfall optical glass blank (`r = 0.082`, facing `X`)
    _add_ring_xz(m, (ox, 0.048, 0.0), 0.084, 0.012, mat_slot=0, n_u=28, n_v=10, tilt_z=math.pi * 0.5)
    # Convex glass faces along `X`
    for sgn in (-1.0, 1.0):
        pts_l = np.zeros((6, 25, 3), dtype=np.float32)
        uv_l = np.zeros((6, 25, 2), dtype=np.float32)
        for ri in range(6):
            t = ri / 5.0
            rr = max(0.003, t * 0.080)
            xx = ox + sgn * (0.016 - 0.007 * t * t)
            for si in range(25):
                ang = si * TAU / 24.0
                pts_l[ri, si] = (xx, 0.048 + math.cos(ang) * rr, math.sin(ang) * rr)
                uv_l[ri, si] = (si / 24.0, t)
        m._append_grid(pts_l, uv_l, 1, flip=(sgn < 0))
    # 3 leather-padded brass salvage clamping dogs + lower palm cradle handle & triskelion assay tag
    for k in range(3):
        ang = k * TAU / 3.0 - math.pi * 0.5
        cy_c, cz_c = 0.048 + math.cos(ang) * 0.086, math.sin(ang) * 0.086
        m.add_box((ox, cy_c, cz_c), (0.020, 0.014, 0.014), mat_slot=2, bevel=0.002)
    m.add_box((ox - 0.012, -0.038, 0.0), (0.014, 0.014, 0.056), mat_slot=2, bevel=0.003)
    _add_3d_triskelion_crest(m, (ox + 0.020, -0.022, 0.068), 0.018, mat_ring=0, mat_blades=3, face_z=False)
    props.append(_export_prop_glb(
        "rep_footfall_ancient_lens_blank", m,
        [MAT_BRASS, MAT_CYAN_OPTIC, MAT_LEATHER_DARK, MAT_STEEL_BRIGHT],
        {
            "label": "Footfall Salvaged Cyan-Tinted Ancient Optical Glass Blank",
            "hand": "L", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "subset": "Footfall Salvagers",
        },
    ))

    # 13. rep_salvager_insulated_busbar_tongs (rubber-and-leather insulated copper salvage tongs from Footfall Brotherhood)
    m = gnat.NativePropMesh()
    # Twin ribbed vulcanized rubber & leather insulated grip handles (`y = -0.18 .. +0.10`) + flared dielectric hand-guards
    for sgn in (-1.0, 1.0):
        _add_swept_tube(
            m,
            [(0.0, -0.18, sgn * 0.036), (0.0, -0.04, sgn * 0.026), (0.0, 0.08, sgn * 0.020), (0.0, 0.16, 0.0)],
            [(0.013, 0.013), (0.014, 0.014), (0.013, 0.013), (0.011, 0.011)],
            mat_slot=0, n_seg=12, flute_amp=0.08, flute_freq=6,
        )
        _add_lathe_y(m, [(0.072, 0.026), (0.084, 0.026)], n_seg=16, mat_slot=1, offset=(0.0, 0.0, sgn * 0.021))
        # Curved forged-steel & copper-lined pincer jaws (`y = +0.16 .. +0.34`)
        _add_swept_tube(
            m,
            [(0.0, 0.16, 0.0), (0.0, 0.24, sgn * 0.038), (0.0, 0.33, sgn * 0.018)],
            [(0.010, 0.012), (0.009, 0.011), (0.008, 0.010)],
            mat_slot=2, n_seg=10,
        )
    _add_lathe_z(m, [(-0.018, 0.018), (0.018, 0.018)], n_seg=16, mat_slot=1, offset=(0.0, 0.16, 0.0))
    # Gripped salvaged heavy Copper DC Busbar (`metal.copper.mantra`) w/ cyan Footfall ceramic standoff ring!
    m.add_box((0.0, 0.345, 0.0), (0.088, 0.020, 0.012), mat_slot=3, bevel=0.003)
    _add_lathe_z(m, [(-0.016, 0.026), (0.016, 0.026)], n_seg=16, mat_slot=4, offset=(0.048, 0.345, 0.0))
    props.append(_export_prop_glb(
        "rep_salvager_insulated_busbar_tongs", m,
        [MAT_RUBBER_INSUL, MAT_LEATHER_DARK, MAT_STEEL_DARK, MAT_COPPER, MAT_CYAN_OPTIC],
        {
            "label": "Footfall Brotherhood Rubber-Insulated Copper Busbar Tongs",
            "hand": "R", "kind": "tool", "grip": "fist",
            "subset": "Footfall Salvagers",
        },
    ))

    # 14. rep_salvager_circuit_assay_slate (`hand: "L"`, walnut-framed Quiet-Copy inspection slate w/ salvaged gold-trace wafer & brass loupe)
    m = gnat.NativePropMesh()
    ox = 0.034
    # Walnut frame & dark slate backing (`y = -0.05..+0.19, z = -0.085..+0.085`)
    m.add_box((ox, 0.070, 0.0), (0.008, 0.122, 0.086), mat_slot=0, bevel=0.003)
    m.add_box((ox + 0.007, 0.070, 0.0), (0.003, 0.104, 0.068), mat_slot=1, bevel=0.001)
    # Salvaged gold-trace Quiet-Copy wafer clamped onto slate (`0%` English!)
    m.add_box((ox + 0.010, 0.072, 0.0), (0.0025, 0.072, 0.052), mat_slot=2)
    for sy, sz in ((-0.002, -0.052), (-0.002, 0.052), (0.146, -0.052), (0.146, 0.052)):
        m.add_box((ox + 0.012, sy, sz), (0.004, 0.008, 0.008), mat_slot=3)
    # Articulated swing-arm burnished brass loupe magnifier w/ cyan Footfall lens poised over wafer
    _add_swept_tube(m, [(ox + 0.010, 0.165, 0.068), (ox + 0.038, 0.135, 0.036), (ox + 0.042, 0.088, 0.008)], [(0.0045, 0.0045)] * 3, mat_slot=3, n_seg=8)
    _add_ring_xz(m, (ox + 0.042, 0.072, 0.0), 0.026, 0.004, mat_slot=3, n_u=20, n_v=8, tilt_z=math.pi * 0.5)
    m.add_box((ox + 0.042, 0.072, 0.0), (0.003, 0.018, 0.018), mat_slot=4)
    props.append(_export_prop_glb(
        "rep_salvager_circuit_assay_slate", m,
        [MAT_WALNUT, MAT_IRON_FORGED, {"custom_band_fn": _band_quiet_copy_wafer()}, MAT_BRASS, MAT_CYAN_OPTIC],
        {
            "label": "Quiet-Copy Walnut Inspection Slate w/ Gold-Trace Wafer & Brass Loupe",
            "hand": "L", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "subset": "Footfall Salvagers",
        },
    ))

    # 15. rep_blast_furnace_tapping_bar (long forged steel smelter's tapping lance w/ glowing slag tip)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.62, 0.022), (-0.58, 0.014), (0.64, 0.014), (1.16, 0.012)], n_seg=8, mat_slot=0)
    _add_ring_xz(m, (0.0, -0.645, 0.0), 0.024, 0.005, mat_slot=0, n_u=16, n_v=6, tilt_x=math.pi * 0.5)
    _add_helical_cord(m, lambda t: (math.cos(t * 22.0) * 0.0155, -0.08 + 0.52 * t, math.sin(t * 22.0) * 0.0155), 32, 0.003, mat_slot=1, n_seg=6)
    # Conical riveted-steel & brass radiant-heat hand shield at `y = +0.66`
    _add_lathe_y(m, [(0.63, 0.020), (0.66, 0.072), (0.675, 0.070), (0.65, 0.018)], n_seg=20, mat_slot=2)
    _add_lathe_y(m, [(0.658, 0.0735), (0.676, 0.0715)], n_seg=20, mat_slot=3)
    # White-orange glowing molten slag lance tip (`y = +1.14 .. +1.38`)
    _add_lathe_y(m, [(1.14, 0.0125), (1.24, 0.015), (1.33, 0.009), (1.38, 0.002)], n_seg=14, mat_slot=4, flute_amp=0.08, flute_freq=5)
    props.append(_export_prop_glb(
        "rep_blast_furnace_tapping_bar", m,
        [MAT_IRON_FORGED, MAT_LEATHER_DARK, MAT_STEEL_DARK, MAT_BRASS, MAT_SLAG_GLOW],
        {
            "label": "Republic Blast-Furnace Smelter's Tapping Bar w/ Glowing Slag Tip",
            "hand": "R", "kind": "spear", "grip": "fist",
            "subset": "Republic Metallurgy",
            "support": [0.0, 0.28, 0.0, 0.0, 0.56, 0.0],
            "blade": [0.95, 1.38],
        },
    ))

    # 16. rep_wire_draw_swage_plate (hardened steel multi-hole wire-drawing die plate w/ twin handles)
    m = gnat.NativePropMesh()
    # Lower handle (`y = -0.16..+0.03`, gripped at `[0,0,0]`) & upper twin handle (`y = +0.26..+0.38`)
    _add_lathe_y(m, [(-0.165, 0.005), (-0.155, 0.017), (0.025, 0.016), (0.040, 0.022)], n_seg=16, mat_slot=0)
    _add_lathe_y(m, [(0.255, 0.022), (0.270, 0.016), (0.375, 0.017), (0.385, 0.005)], n_seg=16, mat_slot=0)
    # Thick beveled hardened steel wortle / swage die plate (`y = +0.04..+0.26`)
    m.add_box((0.0, 0.148, 0.0), (0.013, 0.108, 0.038), mat_slot=1, bevel=0.0035)
    # 8 graduated brass-bushed conical wire-drawing die holes on `+-X` + coiled drawn copper wire tail
    for r_i, (yv, zv, rad_d) in enumerate([
        (0.075, -0.018, 0.009), (0.075, 0.018, 0.0085),
        (0.122, -0.018, 0.008), (0.122, 0.018, 0.0075),
        (0.170, -0.018, 0.007), (0.170, 0.018, 0.0065),
        (0.218, -0.018, 0.006), (0.218, 0.018, 0.0055),
    ]):
        _add_ring_xz(m, (0.0135, yv, zv), rad_d, 0.0025, mat_slot=2, n_u=14, n_v=6, tilt_z=math.pi * 0.5)
        _add_ring_xz(m, (-0.0135, yv, zv), rad_d, 0.0025, mat_slot=2, n_u=14, n_v=6, tilt_z=math.pi * 0.5)
    _add_helical_cord(m, lambda t: (0.016 + 0.055 * t, 0.170 + 0.018 * math.sin(t * 10.0), 0.018 + 0.018 * math.cos(t * 10.0)), 22, 0.0028, mat_slot=3, n_seg=6)
    props.append(_export_prop_glb(
        "rep_wire_draw_swage_plate", m,
        [MAT_WALNUT, MAT_STEEL_BRIGHT, MAT_BRASS, MAT_COPPER],
        {
            "label": "Cascade Wire-Works Hardened Multi-Hole Swage Die Plate",
            "hand": "R", "kind": "tool", "grip": "fist",
            "subset": "Republic Metallurgy",
        },
    ))

    # 17. rep_hydro_sluice_ratchet_key (heavy T-bar forged iron & brass Pelton sluice-valve wrench)
    m = gnat.NativePropMesh()
    # Forged octagonal iron shaft (`y = -0.18 .. +0.52`) + bottom T-bar cross-handle (`y = -0.18, z = -0.19..+0.19`)
    _add_lathe_y(m, [(-0.18, 0.017), (0.50, 0.0165)], n_seg=8, mat_slot=0)
    _add_swept_tube(m, [(0.0, -0.18, -0.19), (0.0, -0.18, 0.19)], [(0.015, 0.015)] * 2, mat_slot=0, n_seg=12)
    for sz in (-0.192, 0.192):
        _add_lathe_z(m, [(sz - 0.012, 0.022), (sz + 0.012, 0.022)], n_seg=16, mat_slot=1, offset=(0.0, -0.18, 0.0))
    _add_lathe_y(m, [(-0.07, 0.0185), (0.08, 0.0185)], n_seg=16, mat_slot=3)
    # Heavy ratcheting Pelton sluice-valve gear-socket head at `y = +0.52` (`axis = X`) + spring pawl
    _add_lathe_y(m, [(0.46, 0.024), (0.59, 0.024)], n_seg=16, mat_slot=2)
    _add_ring_xz(m, (0.0, 0.535, 0.0), 0.056, 0.014, mat_slot=1, n_u=18, n_v=8, tilt_z=math.pi * 0.5)
    m.add_box((0.0, 0.535, 0.0), (0.044, 0.036, 0.036), mat_slot=2, bevel=0.004)
    m.add_box((0.0, 0.485, 0.042), (0.012, 0.028, 0.014), mat_slot=1)  # Ratchet pawl lever
    props.append(_export_prop_glb(
        "rep_hydro_sluice_ratchet_key", m,
        [MAT_IRON_FORGED, MAT_BRASS, MAT_STEEL_DARK, MAT_FALU_RED],
        {
            "label": "Snou Bruk T-Bar Forged Iron & Brass Pelton Sluice Ratchet Key",
            "hand": "R", "kind": "tool", "grip": "fist",
            "subset": "Republic Hydropower",
            "support": [0.0, 0.22, 0.0, 0.0, 0.42, 0.0],
        },
    ))

    # 18. rep_lipp_assay_touchstone_case (`hand: "L"`, black Lydian touchstone & brass acid-vial customs case)
    m = gnat.NativePropMesh()
    ox = 0.040
    # Falu-red & brass-bound customs box (`y = -0.018..+0.022`) + open vertical lid at `-Z`
    m.add_box((ox, -0.008, 0.0), (0.068, 0.014, 0.082), mat_slot=0, bevel=0.003)
    m.add_box((ox, 0.065, -0.080), (0.066, 0.058, 0.007), mat_slot=0, bevel=0.003)
    _add_3d_triskelion_crest(m, (ox, 0.065, -0.071), 0.032, mat_ring=1, mat_blades=4, face_z=True)
    # Matte-black Lydian basalt touchstone slab (`z = +0.024`) w/ gold & brass alloy test streaks
    m.add_box((ox, 0.012, 0.026), (0.048, 0.009, 0.038), mat_slot=2, bevel=0.002)
    for sx_s, ms_s in ((-0.022, 1), (0.0, 4), (0.022, 1)):
        m.add_box((ox + sx_s, 0.0215, 0.026), (0.005, 0.001, 0.026), mat_slot=ms_s)
    # Three stoppered cyan/amber nitric-acid glass vials in brass rack (`z = -0.042`)
    m.add_box((ox, 0.022, -0.042), (0.052, 0.012, 0.016), mat_slot=1, bevel=0.002)
    for vx in (-0.032, 0.0, 0.032):
        _add_lathe_y(m, [(0.008, 0.009), (0.046, 0.009), (0.052, 0.005), (0.058, 0.007)], n_seg=14, mat_slot=3, offset=(ox + vx, 0.0, -0.042))
    props.append(_export_prop_glb(
        "rep_lipp_assay_touchstone_case", m,
        [MAT_FALU_RED, MAT_BRASS, MAT_IRON_FORGED, MAT_CYAN_OPTIC, MAT_STEEL_BRIGHT],
        {
            "label": "Lipp Customs Lydian Touchstone & Nitric-Acid Assay Case",
            "hand": "L", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "subset": "Lipp Customs & Ting",
        },
    ))

    # 19. rep_ting_embargo_lead_seal_stamp (heavy brass-and-steel Lipp anti-smuggling die stamp w/ triskelion matrix)
    m = gnat.NativePropMesh()
    # Turned Carpathian walnut & fluted brass bell-handle (`y = -0.01 .. +0.165`)
    _add_lathe_y(
        m,
        [(-0.008, 0.022), (0.025, 0.015), (0.075, 0.019), (0.125, 0.028), (0.152, 0.022), (0.166, 0.006)],
        n_seg=24, mat_slot=0,
    )
    _add_lathe_y(m, [(0.150, 0.016), (0.174, 0.012), (0.182, 0.003)], n_seg=18, mat_slot=1)
    # Flared octagonal brushed-steel die collar (`y = -0.046 .. -0.008`) + engraved brass triskelion matrix face (`-0.058`)
    _add_lathe_y(m, [(-0.046, 0.042), (-0.018, 0.036), (-0.008, 0.024)], n_seg=8, mat_slot=2)
    _add_lathe_y(m, [(-0.058, 0.038), (-0.046, 0.041)], n_seg=24, mat_slot=1)
    _add_ring_xz(m, (0.0, -0.059, 0.0), 0.028, 0.0035, mat_slot=3, n_u=20, n_v=6)
    props.append(_export_prop_glb(
        "rep_ting_embargo_lead_seal_stamp", m,
        [MAT_WALNUT, MAT_BRASS, MAT_STEEL_BRIGHT, MAT_FALU_RED],
        {
            "label": "Lipp Anti-Smuggling Heavy Brass & Steel Triskelion Die Stamp",
            "hand": "R", "kind": "tool", "grip": "fist",
            "upright": [0, 1, 0],
            "subset": "Lipp Customs & Ting",
        },
    ))

    # 20. rep_ting_clearing_bearer_bond (`hand: "L"`, folded linen-paper Ting clearing bond w/ stamped lead & red-wax triskelion seals)
    m = gnat.NativePropMesh()
    ox = 0.030
    # Tri-folded cream linen Ting clearing bearer bond (`0%` English — Hajlandsk runes & rozetka border!)
    m.add_box((ox, 0.068, 0.0), (0.006, 0.112, 0.082), mat_slot=0, bevel=0.002)
    m.add_box((ox - 0.005, 0.068, -0.004), (0.004, 0.108, 0.078), mat_slot=0, bevel=0.002)
    # Falu-red silk ribbon band + two hanging cords carrying a Lead Bulla & a Red-Wax Triskelion Seal!
    m.add_box((ox + 0.0065, -0.008, 0.0), (0.002, 0.010, 0.083), mat_slot=1)
    for sz_s, y_drop, m_seal in ((-0.028, -0.062, 2), (0.028, -0.076, 1)):
        _add_swept_tube(m, [(ox + 0.006, -0.012, sz_s), (ox + 0.008, y_drop + 0.018, sz_s)], [(0.0025, 0.0025)] * 2, mat_slot=3, n_seg=6)
        _add_ring_xz(m, (ox + 0.009, y_drop, sz_s), 0.019, 0.005, mat_slot=m_seal, n_u=20, n_v=6, tilt_z=math.pi * 0.5)
        _add_3d_triskelion_crest(m, (ox + 0.014, y_drop, sz_s), 0.015, mat_ring=3, mat_blades=2, face_z=False)
    props.append(_export_prop_glb(
        "rep_ting_clearing_bearer_bond", m,
        [{"custom_band_fn": _band_ting_bearer_bond()}, MAT_FALU_RED, MAT_PEWTER_LEAD, MAT_BRASS],
        {
            "label": "Ting Clearing Bourse Bearer Bond w/ Lead & Red-Wax Triskelion Seals",
            "hand": "L", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "subset": "Lipp Customs & Ting",
        },
    ))

    # 21. rep_nauen_barge_boathook (larch-pole Kors-Slussen canal barge boathook w/ forged steel spike & hook)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.66, 0.005), (-0.62, 0.0175), (0.96, 0.0165)], n_seg=16, mat_slot=0)
    # Falu-red canal draught-gauge rings + hemp rope turk's-head grip fenders
    for yr in (-0.42, -0.22, 0.22, 0.42, 0.62, 0.82):
        _add_lathe_y(m, [(yr - 0.012, 0.0176), (yr + 0.012, 0.0176)], n_seg=16, mat_slot=1)
    _add_helical_cord(m, lambda t: (math.cos(t * 20.0) * 0.018, -0.09 + 0.18 * t, math.sin(t * 20.0) * 0.018), 24, 0.0032, mat_slot=2, n_seg=6)
    # Brass collar + forged steel socket, straight ice-fending spike (`y = +1.04..+1.34`), and `+Z` barge gaff hook
    _add_lathe_y(m, [(0.92, 0.0185), (0.97, 0.021)], n_seg=16, mat_slot=3)
    _add_lathe_y(m, [(0.97, 0.021), (1.06, 0.019), (1.22, 0.010), (1.34, 0.002)], n_seg=14, mat_slot=4)
    _add_swept_tube(
        m,
        [(0.0, 1.05, 0.012), (0.0, 1.13, 0.075), (0.0, 1.18, 0.118), (0.0, 1.11, 0.136), (0.0, 1.05, 0.112)],
        [(0.009, 0.011), (0.008, 0.009), (0.007, 0.008), (0.0055, 0.006), (0.0025, 0.003)],
        mat_slot=4, n_seg=10,
    )
    props.append(_export_prop_glb(
        "rep_nauen_barge_boathook", m,
        [MAT_ASH_LARCH, MAT_FALU_RED, MAT_ROPE_HEMP, MAT_BRASS, MAT_IRON_FORGED],
        {
            "label": "Kors-Slussen Larch-Pole Nauen Barge Boathook",
            "hand": "R", "kind": "spear", "grip": "fist",
            "subset": "Korsvatn & Canal Craft",
            "support": [0.0, 0.28, 0.0, 0.0, 0.60, 0.0],
            "blade": [0.98, 1.34],
        },
    ))

    # 22. rep_korsvatn_sounding_lead (octagonal tallow-armed bronze lake sounding plummet & coiled line reel)
    m = gnat.NativePropMesh()
    # Turned larch & brass hand-reel gripped at `(0,0,0)` w/ coiled tarred sounding cord
    _add_lathe_y(m, [(-0.08, 0.015), (0.08, 0.015)], n_seg=16, mat_slot=0)
    for sy in (-0.075, 0.075):
        m.add_box((0.0, sy, 0.0), (0.014, 0.008, 0.078), mat_slot=0, bevel=0.002)
    m.add_box((0.0, 0.0, 0.062), (0.010, 0.078, 0.010), mat_slot=1)
    m.add_box((0.0, 0.0, -0.062), (0.010, 0.078, 0.010), mat_slot=1)
    _add_helical_cord(m, lambda t: (math.cos(t * 28.0) * 0.036, -0.055 + 0.11 * t, math.sin(t * 28.0) * 0.052), 36, 0.0042, mat_slot=2, n_seg=6)
    # Taut sounding line dropping to octagonal cast-bronze plummet (`y = -0.35 .. -0.15`) w/ recessed white tallow cup!
    _add_swept_tube(m, [(0.0, -0.06, 0.042), (0.0, -0.155, 0.042)], [(0.003, 0.003)] * 2, mat_slot=2, n_seg=6)
    _add_ring_xz(m, (0.0, -0.152, 0.042), 0.014, 0.0035, mat_slot=1, n_u=14, n_v=6, tilt_x=math.pi * 0.5)
    _add_lathe_y(m, [(-0.345, 0.032), (-0.28, 0.029), (-0.17, 0.020), (-0.155, 0.008)], n_seg=8, mat_slot=1, offset=(0.0, 0.0, 0.042))
    _add_lathe_y(m, [(-0.350, 0.004), (-0.347, 0.025)], n_seg=16, mat_slot=3, offset=(0.0, 0.0, 0.042))  # Cream tallow arming cup
    props.append(_export_prop_glb(
        "rep_korsvatn_sounding_lead", m,
        [MAT_ASH_LARCH, MAT_BRASS, MAT_ROPE_HEMP, {"color": "#ebe2c8", "metallic": 0.0, "roughness": 0.42, "relief": "salamander_scute"}],
        {
            "label": "Korsvatn Octagonal Tallow-Armed Bronze Sounding Lead & Reel",
            "hand": "R", "kind": "tool", "grip": "fist",
            "upright": [0, 1, 0],
            "subset": "Korsvatn & Canal Craft",
        },
    ))

    # 23. rep_alpine_alpenstock_iceaxe (ash-shafted Carpathian-Alpine mountaineer ice-axe w/ adze & serrated pick)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.50, 0.015), (0.64, 0.016)], n_seg=16, mat_slot=0, scale_xz=(0.82, 1.16))
    _add_lathe_y(m, [(-0.58, 0.002), (-0.50, 0.0165), (-0.45, 0.0155)], n_seg=14, mat_slot=2)  # Bottom glacier ferrule spike
    _add_lathe_y(m, [(0.59, 0.018), (0.645, 0.021)], n_seg=16, mat_slot=1)  # Carved Carpathian brass collar
    _add_helical_cord(m, lambda t: (math.cos(t * 18.0) * 0.016, -0.07 + 0.16 * t, math.sin(t * 18.0) * 0.019), 22, 0.0028, mat_slot=3, n_seg=6)
    # Forged brushed-steel ice-axe head (`y = +0.67`): curved serrated pick (`-Z`) + flared step-cutting adze (`+Z`)
    m.add_box((0.0, 0.675, 0.0), (0.015, 0.026, 0.032), mat_slot=4, bevel=0.003)
    _add_swept_tube(
        m,
        [(0.0, 0.682, -0.025), (0.0, 0.675, -0.115), (0.0, 0.648, -0.195), (0.0, 0.625, -0.235)],
        [(0.007, 0.020), (0.006, 0.016), (0.0045, 0.011), (0.0018, 0.003)],
        mat_slot=4, n_seg=10,
    )
    _add_swept_tube(
        m,
        [(0.0, 0.680, 0.025), (0.0, 0.672, 0.085), (0.0, 0.658, 0.138)],
        [(0.014, 0.014), (0.028, 0.008), (0.038, 0.003)],
        mat_slot=4, n_seg=10,
    )
    props.append(_export_prop_glb(
        "rep_alpine_alpenstock_iceaxe", m,
        [MAT_ASH_LARCH, MAT_BRASS, MAT_STEEL_DARK, MAT_LEATHER_DARK, MAT_STEEL_BRIGHT],
        {
            "label": "Jernhorn-Alperna Mountaineer Ash Alpenstock & Serrated Ice-Axe",
            "hand": "R", "kind": "axe", "grip": "fist",
            "subset": "Alpine & Frontier Gear",
            "support": [0.0, 0.20, 0.0, 0.0, 0.44, 0.0],
            "blade": [0.58, 0.72],
        },
    ))

    # 24. rep_stahlborn_brass_ingot_tongs (box-jointed crucible tongs gripping a bright cast brass bar)
    m = gnat.NativePropMesh()
    for sgn in (-1.0, 1.0):
        _add_swept_tube(
            m,
            [(0.0, -0.20, sgn * 0.032), (0.0, 0.02, sgn * 0.022), (0.0, 0.16, 0.0), (0.0, 0.26, sgn * 0.038), (0.0, 0.36, sgn * 0.025)],
            [(0.009, 0.009), (0.010, 0.010), (0.012, 0.012), (0.009, 0.012), (0.008, 0.014)],
            mat_slot=0, n_seg=10,
        )
    m.add_box((0.0, 0.16, 0.0), (0.016, 0.022, 0.022), mat_slot=0, bevel=0.003)  # Box-joint hinge
    _add_ring_xz(m, (0.0, -0.16, 0.0), 0.036, 0.004, mat_slot=0, n_u=18, n_v=6)  # Keeper ring
    # Gripped bright cast Stahlborn brass trapezoidal bar ingot (`y = +0.38`) w/ stamped triskelion relief
    m.add_box((0.0, 0.385, 0.0), (0.068, 0.032, 0.024), mat_slot=1, bevel=0.005)
    _add_3d_triskelion_crest(m, (0.0, 0.385, 0.025), 0.020, mat_ring=2, mat_blades=1, face_z=True)
    props.append(_export_prop_glb(
        "rep_stahlborn_brass_ingot_tongs", m,
        [MAT_IRON_FORGED, MAT_BRASS, MAT_COPPER],
        {
            "label": "Stahlborn Box-Jointed Crucible Tongs Gripping Cast Brass Ingot",
            "hand": "R", "kind": "tool", "grip": "fist",
            "subset": "Republic Metallurgy",
        },
    ))

    # 25. rep_salpeter_leach_hydrometer (brass-caged glass Baumé saltpeter-brine hydrometer cylinder)
    m = gnat.NativePropMesh()
    # Brass base foot (`y = -0.15`), top collar (`y = +0.18`), grip ring & 4 protective brass cage bars
    _add_lathe_y(m, [(-0.155, 0.044), (-0.135, 0.040), (-0.125, 0.036)], n_seg=22, mat_slot=0)
    _add_lathe_y(m, [(0.165, 0.036), (0.185, 0.041), (0.190, 0.032)], n_seg=22, mat_slot=0)
    for k in range(4):
        ang = k * TAU / 4.0 + 0.4
        _add_swept_tube(m, [(math.cos(ang) * 0.037, -0.13, math.sin(ang) * 0.037), (math.cos(ang) * 0.037, 0.17, math.sin(ang) * 0.037)], [(0.0045, 0.0045)] * 2, mat_slot=0, n_seg=8)
    _add_ring_xz(m, (0.0, 0.215, 0.0), 0.028, 0.004, mat_slot=0, n_u=18, n_v=6, tilt_x=math.pi * 0.5)
    # Glass sample cylinder (`r = 0.031`) + Baumé float bulb & graduated non-English stem rising to `+0.22`
    _add_lathe_y(m, [(-0.125, 0.031), (0.175, 0.031)], n_seg=24, mat_slot=1)
    _add_lathe_y(m, [(-0.08, 0.003), (-0.05, 0.016), (-0.01, 0.014), (0.02, 0.005), (0.21, 0.005), (0.215, 0.002)], n_seg=16, mat_slot=2)
    props.append(_export_prop_glb(
        "rep_salpeter_leach_hydrometer", m,
        [MAT_BRASS, MAT_CYAN_OPTIC, {"color": "#e8c868", "metallic": 0.10, "roughness": 0.16, "relief": "watered_fluted"}],
        {
            "label": "Alchemists' Brass-Caged Baumé Saltpeter-Brine Hydrometer",
            "hand": "R", "kind": "tool", "grip": "fist",
            "upright": [0, 1, 0],
            "subset": "Republic Ordnance",
        },
    ))

    # 26. rep_slavic_gusli_zither (`hand: "L"`, carved Carpathian `rozetka` maple wing-gusli psaltery w/ brass strings)
    m = gnat.NativePropMesh()
    ox = 0.034
    # Asymmetric Novgorodian/Carpathian wing-gusli resonant soundbox (`y = -0.09 .. +0.34, z = -0.10 .. +0.16`)
    wing_rows = [
        (-0.095, -0.045, 0.045, 0.016),
        (0.020, -0.075, 0.082, 0.018),
        (0.160, -0.095, 0.128, 0.018),
        (0.290, -0.085, 0.162, 0.016),
        (0.355, -0.035, 0.135, 0.013),
    ]
    Rn = len(wing_rows)
    for is_back, dx_w, m_slot in ((False, 0.014, 0), (True, -0.014, 1)):
        g_w = np.zeros((Rn, 6, 3), dtype=np.float32)
        uv_w = np.zeros((Rn, 6, 2), dtype=np.float32)
        for ri, (yv, z0, z1, _) in enumerate(wing_rows):
            for cj in range(6):
                u = cj / 5.0
                zv = z0 + (z1 - z0) * u
                g_w[ri, cj] = (ox + dx_w, yv, zv)
                uv_w[ri, cj] = (u, ri / (Rn - 1.0))
        m._append_grid(g_w, uv_w, m_slot, flip=is_back)
    # Side ribs & falu-red wing-crest rail (`otkryлок`)
    _add_swept_tube(m, [(ox, r[0], r[1]) for r in wing_rows], [(0.014, 0.008)] * Rn, mat_slot=1, n_seg=8)
    _add_swept_tube(m, [(ox, r[0], r[2]) for r in wing_rows], [(0.015, 0.010)] * Rn, mat_slot=2, n_seg=8)
    # Brass tailpin bar (`y = -0.075`) + 9 tuning pegs & 9 fanned burnished Stahlborn brass strings across soundboard!
    m.add_box((ox + 0.018, -0.072, 0.0), (0.005, 0.008, 0.036), mat_slot=3)
    for si_s in range(9):
        u_s = si_s / 8.0
        z_bot = -0.028 + 0.056 * u_s
        y_top = 0.245 + 0.085 * u_s
        z_top = -0.068 + 0.195 * u_s
        _add_swept_tube(m, [(ox + 0.020, -0.068, z_bot), (ox + 0.020, y_top, z_top)], [(0.0014, 0.0014)] * 2, mat_slot=3, n_seg=6)
        _add_lathe_z(m, [(z_top - 0.004, 0.004), (z_top + 0.004, 0.004)], n_seg=8, mat_slot=1, offset=(ox + 0.024, y_top, 0.0))
    props.append(_export_prop_glb(
        "rep_slavic_gusli_zither", m,
        [{"custom_band_fn": _band_carpathian_rozetka_wood("#c88e4e")}, MAT_WALNUT, MAT_FALU_RED, MAT_BRASS],
        {
            "label": "Carpathian Rozetka-Carved Maple Wing-Gusli Psaltery w/ Brass Strings",
            "hand": "L", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "subset": "Republic Civic & Folk",
        },
    ))

    # 27. rep_first_citizen_triskelion_mace (ceremonial fluted steel & gilt-brass canton burgomaster mace crowned w/ 3-arm triskelion)
    m = gnat.NativePropMesh()
    # Ceremonial shaft (`y = -0.22 .. +0.44`) w/ *kubyshka* gilt-brass knops & falu-red leather grip
    _add_lathe_y(
        m,
        [(-0.23, 0.005), (-0.21, 0.026), (-0.18, 0.016), (0.12, 0.016), (0.14, 0.028), (0.16, 0.017), (0.42, 0.018), (0.44, 0.028)],
        n_seg=22, mat_slot=0,
    )
    _add_lathe_y(m, [(-0.14, 0.0175), (0.11, 0.0175)], n_seg=20, mat_slot=2)  # Falu-red grip
    _add_helical_cord(m, lambda t: (math.cos(t * 20.0) * 0.0182, -0.12 + 0.22 * t, math.sin(t * 20.0) * 0.0182), 26, 0.0022, mat_slot=1, n_seg=6)
    # 8-flanged Novgorodian/Cantonal *bulava* mace head (`y = +0.44 .. +0.58`)
    _add_lathe_y(m, [(0.44, 0.026), (0.51, 0.044), (0.58, 0.026)], n_seg=24, mat_slot=1)
    for k in range(8):
        ang = k * TAU / 8.0
        ca, sa = math.cos(ang), math.sin(ang)
        _add_swept_tube(
            m,
            [(ca * 0.026, 0.445, sa * 0.026), (ca * 0.064, 0.512, sa * 0.064), (ca * 0.026, 0.578, sa * 0.026)],
            [(0.004, 0.010), (0.005, 0.022), (0.004, 0.010)],
            mat_slot=3, n_seg=8,
        )
    # Crowned w/ 3D gilt-brass & steel 3-arm sword triskelion finial (`y = +0.58 .. +0.71`)
    _add_lathe_y(m, [(0.58, 0.022), (0.605, 0.014)], n_seg=16, mat_slot=1)
    _add_3d_triskelion_crest(m, (0.0, 0.655, 0.0), 0.052, mat_ring=1, mat_blades=3, face_z=False)
    props.append(_export_prop_glb(
        "rep_first_citizen_triskelion_mace", m,
        [MAT_STEEL_DARK, MAT_BRASS, MAT_FALU_RED, MAT_STEEL_BRIGHT],
        {
            "label": "First Citizen's Fluted Steel & Gilt-Brass Triskelion Canton Mace",
            "hand": "R", "kind": "mace", "grip": "fist",
            "subset": "Republic Civic & Folk",
            "blade": [0.42, 0.71],
        },
    ))

    # 28. rep_frikompani_officer_sabre (`+Z` convex edge, pierced brass triskelion basket hilt)
    m = gnat.NativePropMesh()
    # Leather-and-brass-wire grip (`y = -0.10 .. +0.075`) + lion/stepped brass pommel cap
    _add_lathe_y(m, [(-0.125, 0.006), (-0.108, 0.022), (-0.092, 0.016), (0.072, 0.017)], n_seg=18, mat_slot=2, scale_xz=(0.78, 1.18))
    _add_lathe_y(m, [(-0.128, 0.005), (-0.105, 0.0235), (-0.090, 0.017)], n_seg=18, mat_slot=1, scale_xz=(0.82, 1.22))
    _add_helical_cord(m, lambda t: (math.cos(t * 26.0) * 0.014, -0.085 + 0.145 * t, math.sin(t * 26.0) * 0.021), 30, 0.0022, mat_slot=1, n_seg=6)
    # Pierced Stahlborn brass triskelion basket hilt wrapping `+Z` knuckles & `+-X` cheek bars!
    m.add_box((0.0, 0.080, 0.004), (0.024, 0.008, 0.068), mat_slot=1, bevel=0.003)  # S-guard quillon plate
    for sx_b in (-0.028, 0.0, 0.028):
        _add_swept_tube(
            m,
            [(sx_b * 0.6, 0.078, 0.048), (sx_b, 0.025, 0.072), (sx_b * 0.85, -0.045, 0.062), (0.0, -0.105, 0.018)],
            [(0.0045, 0.0065)] * 4,
            mat_slot=1, n_seg=10,
        )
    _add_3d_triskelion_crest(m, (0.032, 0.018, 0.048), 0.026, mat_ring=1, mat_blades=0, face_z=False)
    # Slightly curved polished steel sabre blade (`y = +0.085 .. +0.88`, CONVEX cutting edge strictly toward `+Z`!)
    # Notice `d^2 z / dy^2 < 0`: `zc` bows `+Z` mid-blade (`+0.016`) and sweeps `-Z` (`-0.044`) toward tip!
    _add_single_edged_sabre_blade(
        m,
        [
            (0.084, 0.002, 0.034, 0.0048),
            (0.240, 0.012, 0.033, 0.0044),
            (0.420, 0.016, 0.031, 0.0040),
            (0.600, 0.008, 0.029, 0.0035),
            (0.760, -0.014, 0.025, 0.0028),
            (0.850, -0.032, 0.015, 0.0018),
            (0.885, -0.044, 0.003, 0.0008),
        ],
        mat_slot=0,
    )
    props.append(_export_prop_glb(
        "rep_frikompani_officer_sabre", m,
        [MAT_STEEL_BRIGHT, MAT_BRASS, MAT_LEATHER_DARK],
        {
            "label": "Frikompani Officer Polished Sabre w/ Pierced Brass Triskelion Basket Hilt",
            "hand": "R", "kind": "sword", "grip": "fist",
            "subset": "Republic Arms",
            "blade": [0.09, 0.88],
        },
    ))

    # =========================================================================
    # EDIBLES & DRINKS (29..34)
    # =========================================================================

    # 29. Bite_RepAlpineGruyereWheelWedge (`Bite_0..2` aged yellow Alpine gruyère cheese wedge on carved pine board)
    m = gnat.NativePropMesh()
    bx = 0.024
    m.add_box((bx, -0.006, 0.0), (0.056, 0.006, 0.072), mat_slot=0, bevel=0.002)
    m.add_box((bx, -0.006, -0.088), (0.018, 0.006, 0.024), mat_slot=0, bevel=0.002)  # Paddle handle
    # Small brass cheese-paring knife resting on side of board
    m.add_box((bx + 0.038, 0.004, -0.028), (0.006, 0.005, 0.022), mat_slot=3)
    m.add_box((bx + 0.038, 0.004, 0.018), (0.007, 0.0015, 0.026), mat_slot=4)

    gruyere_stages = []
    for st_i, (st_nm, z0_w, z1_w, hw0, hw1, has_rind) in enumerate([
        ("Bite_0", 0.020, 0.054, 0.022, 0.004, False),
        ("Bite_1", -0.016, 0.020, 0.034, 0.022, False),
        ("Bite_2", -0.052, -0.016, 0.044, 0.034, True),
    ]):
        bm = gnat.NativePropMesh()
        zc_w = 0.5 * (z0_w + z1_w)
        hz_w = 0.5 * (z1_w - z0_w)
        hw_m = 0.5 * (hw0 + hw1)
        bm.add_box((bx - 0.006, 0.020, zc_w), (hw_m, 0.020, hz_w), mat_slot=1, bevel=0.003)
        if has_rind:
            bm.add_box((bx - 0.006, 0.020, z0_w - 0.003), (hw0 + 0.002, 0.021, 0.004), mat_slot=2, bevel=0.002)
        gruyere_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))

    props.append(_export_prop_glb(
        "Bite_RepAlpineGruyereWheelWedge", m,
        [
            {"custom_band_fn": _band_carpathian_rozetka_wood("#b88650")},
            {"color": "#e8be4a", "metallic": 0.00, "roughness": 0.44, "relief": "salamander_scute"},
            {"color": "#7c4c22", "metallic": 0.00, "roughness": 0.62, "relief": "pleated_hakama"},
            MAT_WALNUT,
            MAT_BRASS,
        ],
        {
            "label": "Aged Alpine Gruyère Wheel Wedge on Carved Carpathian Pine Board",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.025, 0.020, 0.046],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "subset": "Republic Provisions & Edibles",
        },
        stage_nodes=gruyere_stages,
        marker_nodes=[("Bite_Pos", (0.025, 0.020, 0.046), {"socket": "Bite_Pos"})],
    ))

    # 30. Bite_RepFrostoatMeatPirog (`Bite_0..2` golden-baked Slavic crimped `pirog` meat hand-pie)
    m = gnat.NativePropMesh()
    px = 0.022
    # Embroidered red-and-white Slavic rushnyk linen napkin cradled in hand
    m.add_box((px, -0.010, 0.0), (0.046, 0.005, 0.056), mat_slot=0, bevel=0.002)
    m.add_box((px, 0.002, -0.052), (0.044, 0.014, 0.005), mat_slot=1, bevel=0.002)

    pirog_stages = []
    for st_i, (st_nm, zc_p, sx_p) in enumerate([
        ("Bite_0", 0.036, 0.026),
        ("Bite_1", 0.000, 0.034),
        ("Bite_2", -0.036, 0.026),
    ]):
        bm = gnat.NativePropMesh()
        # Plump golden egg-washed pastry body + braided crimped top ridge + savory spiced meat seam
        _add_lathe_z(
            bm,
            [(zc_p - 0.019, 0.014), (zc_p - 0.010, sx_p), (zc_p + 0.010, sx_p), (zc_p + 0.019, 0.014)],
            n_seg=20, mat_slot=2, offset=(px, 0.016, 0.0), scale_xy=(1.05, 0.68),
        )
        _add_helical_cord(
            bm,
            lambda t, z0=zc_p - 0.017: (px + 0.003 * math.sin(t * 14.0), 0.035, z0 + 0.034 * t),
            12, 0.005, mat_slot=3, n_seg=8,
        )
        pirog_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))

    props.append(_export_prop_glb(
        "Bite_RepFrostoatMeatPirog", m,
        [
            {"color": "#ece4d4", "metallic": 0.00, "roughness": 0.72, "library": "cloth.linen.sea"},
            MAT_FALU_RED,
            {"color": "#d48c32", "metallic": 0.00, "roughness": 0.34, "relief": "salamander_scute"},
            {"color": "#9c561c", "metallic": 0.00, "roughness": 0.42, "relief": "pleated_hakama"},
        ],
        {
            "label": "Golden-Baked Slavic Crimped Frostoat & Spiced Mutton Pirog",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.042, 0.020, 0.041],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "subset": "Republic Provisions & Edibles",
        },
        stage_nodes=pirog_stages,
        marker_nodes=[("Bite_Pos", (0.042, 0.020, 0.041), {"socket": "Bite_Pos"})],
    ))

    # 31. Bite_RepCloudberryRyeKvassBread (`Bite_0..2` dark Carpathian rye bread topped w/ amber cloudberry jam)
    m = gnat.NativePropMesh()
    rx = 0.024
    _add_lathe_y(m, [(-0.012, 0.052), (-0.004, 0.064), (0.002, 0.060), (-0.002, 0.004)], n_seg=24, mat_slot=0, offset=(rx, 0.0, 0.0))

    rye_stages = []
    for st_i, (st_nm, zc_r) in enumerate([
        ("Bite_0", 0.030),
        ("Bite_1", 0.000),
        ("Bite_2", -0.030),
    ]):
        bm = gnat.NativePropMesh()
        # Dense malted dark Carpathian rye-kvass slice + glistening golden-amber cloudberry jam crown
        bm.add_box((rx, 0.015, zc_r), (0.038, 0.013, 0.014), mat_slot=1, bevel=0.003)
        _add_lathe_y(
            bm,
            [(0.026, 0.030), (0.033, 0.024), (0.037, 0.004)],
            n_seg=18, mat_slot=2, offset=(rx, 0.0, zc_r), scale_xz=(1.05, 0.38), flute_amp=0.10, flute_freq=7,
        )
        rye_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))

    props.append(_export_prop_glb(
        "Bite_RepCloudberryRyeKvassBread", m,
        [
            MAT_ASH_LARCH,
            {"color": "#382214", "metallic": 0.00, "roughness": 0.78, "relief": "salamander_scute"},
            {"color": "#e48c18", "metallic": 0.02, "roughness": 0.14, "relief": "salamander_scute"},
        ],
        {
            "label": "Dark Carpathian Rye-Kvass Bread Topped w/ Amber Cloudberry Jam",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.056, 0.020, 0.036],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "subset": "Republic Provisions & Edibles",
        },
        stage_nodes=rye_stages,
        marker_nodes=[("Bite_Pos", (0.056, 0.020, 0.036), {"socket": "Bite_Pos"})],
    ))

    # 32. Sip_RepFootfallPeatScotchFlask (`Sip_0..2` riveted pewter-and-leather highland peat-spirit flask)
    m = gnat.NativePropMesh()
    fx = 0.024
    # Elliptical hip-flask pewter body (`y = -0.078..+0.078`) + stitched leather jacket + open brass captive cap
    _add_lathe_y(
        m,
        [
            (-0.078, 0.005), (-0.074, 0.048), (0.056, 0.050), (0.074, 0.022),
            (0.108, 0.018), (0.112, 0.015), (0.074, 0.015),
        ],
        n_seg=28, mat_slot=0, offset=(fx, 0.0, 0.0), scale_xz=(0.62, 1.15),
    )
    _add_lathe_y(m, [(-0.054, 0.050), (0.044, 0.0515)], n_seg=28, mat_slot=1, offset=(fx, 0.0, 0.0), scale_xz=(0.64, 1.17))
    _add_3d_triskelion_crest(m, (fx + 0.033, -0.004, 0.0), 0.024, mat_ring=2, mat_blades=0, face_z=False)
    # Hinged captive brass screw-cap swung open on `-Z`
    _add_swept_tube(m, [(fx, 0.095, -0.018), (fx, 0.106, -0.038)], [(0.003, 0.003)] * 2, mat_slot=2, n_seg=6)
    _add_lathe_y(m, [(0.098, 0.016), (0.114, 0.016)], n_seg=16, mat_slot=2, offset=(fx, 0.0, -0.042))

    scotch_sips = []
    for si_k, (snm, sy_l, sr_l) in enumerate([
        ("Sip_0", 0.102, 0.0135),
        ("Sip_1", 0.084, 0.0135),
        ("Sip_2", 0.064, 0.0150),
    ]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(sm_w, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=18, mat_slot=3, scale_xz=(0.75, 1.0))
        scotch_sips.append((snm, sm_w, (fx, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))

    props.append(_export_prop_glb(
        "Sip_RepFootfallPeatScotchFlask", m,
        [
            MAT_PEWTER_LEAD,
            MAT_LEATHER_DARK,
            MAT_BRASS,
            {"color": "#c8781c", "metallic": 0.04, "roughness": 0.08, "relief": ""},
        ],
        {
            "label": "Footfall Riveted Pewter & Leather Highland Peat-Spirit Flask",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.033, 0.112, -0.007],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "subset": "Republic Provisions & Edibles",
        },
        stage_nodes=scotch_sips,
        marker_nodes=[("Sip_Pos", (0.033, 0.112, -0.007), {"socket": "Sip_Pos"})],
    ))

    # 33. Sip_RepLavauxCanyonWineFlagon (`Sip_0..2` Zsolnay teal-glazed stoneware canyon-terrace wine flagon)
    m = gnat.NativePropMesh()
    wx = 0.028
    _add_lathe_y(
        m,
        [
            (-0.086, 0.005), (-0.082, 0.044), (-0.042, 0.058), (0.015, 0.056),
            (0.062, 0.034), (0.112, 0.030), (0.120, 0.034), (0.122, 0.028),
            (0.062, 0.027), (0.012, 0.042), (-0.035, 0.005),
        ],
        n_seg=30, mat_slot=0, offset=(wx, 0.0, 0.0), flute_amp=0.025, flute_freq=10,
    )
    # Pewter foot-ring, lip collar & gold-ochre Carpathian rozetka belly band + stoneware ear handle at `-Z`
    for yb, rb in ((-0.078, 0.046), (0.116, 0.035)):
        _add_lathe_y(m, [(yb - 0.005, rb), (yb + 0.005, rb)], n_seg=28, mat_slot=1, offset=(wx, 0.0, 0.0))
    _add_lathe_y(m, [(-0.018, 0.0585), (0.018, 0.0575)], n_seg=30, mat_slot=2, offset=(wx, 0.0, 0.0))
    _add_swept_tube(
        m,
        [(wx, 0.095, -0.028), (wx, 0.088, -0.068), (wx, 0.025, -0.076), (wx, -0.022, -0.054)],
        [(0.007, 0.010)] * 4,
        mat_slot=0, n_seg=10,
    )

    wine_sips = []
    for si_k, (snm, sy_l, sr_l) in enumerate([
        ("Sip_0", 0.108, 0.026),
        ("Sip_1", 0.076, 0.027),
        ("Sip_2", 0.042, 0.034),
    ]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(sm_w, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=22, mat_slot=3)
        wine_sips.append((snm, sm_w, (wx, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))

    props.append(_export_prop_glb(
        "Sip_RepLavauxCanyonWineFlagon", m,
        [
            MAT_ZSOLNAY_TEAL,
            MAT_PEWTER_LEAD,
            {"custom_band_fn": _band_carpathian_rozetka_wood("#cfa042")},
            {"color": "#5e1224", "metallic": 0.03, "roughness": 0.08, "relief": ""},
        ],
        {
            "label": "Zsolnay Teal-Glazed Glasklar Terrace Canyon-Wine Flagon",
            "hand": "R", "kind": "cup", "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.056, 0.121, -0.021],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "subset": "Republic Provisions & Edibles",
        },
        stage_nodes=wine_sips,
        marker_nodes=[("Sip_Pos", (0.056, 0.121, -0.021), {"socket": "Sip_Pos"})],
    ))

    # 34. Sip_RepIvanchaiBrassSamovarCup (`Sip_0..2` filigree brass `podstakannik` tea-glass holder w/ amber `ivan-chai`)
    m = gnat.NativePropMesh()
    tx = 0.026
    # Filigree burnished Stahlborn brass *podstakannik* holder (`y = -0.068..+0.046`) + scrolled handle + triskelion crest
    _add_lathe_y(
        m,
        [
            (-0.068, 0.004), (-0.065, 0.044), (-0.056, 0.034), (-0.046, 0.038),
            (0.042, 0.039), (0.048, 0.042), (0.048, 0.037), (-0.044, 0.036),
        ],
        n_seg=24, mat_slot=0, offset=(tx, 0.0, 0.0), flute_amp=0.03, flute_freq=12,
    )
    _add_3d_triskelion_crest(m, (tx + 0.040, 0.002, 0.0), 0.024, mat_ring=0, mat_blades=1, face_z=False)
    _add_swept_tube(
        m,
        [(tx, 0.042, -0.038), (tx, 0.052, -0.068), (tx, 0.005, -0.072), (tx, -0.038, -0.046), (tx, -0.035, -0.036)],
        [(0.005, 0.009)] * 5,
        mat_slot=0, n_seg=10,
    )
    # Tall 12-faceted crystal tea-tumbler (`stakan`, `y = -0.042..+0.104`) rising out of brass holder
    _add_lathe_y(
        m,
        [(-0.042, 0.033), (0.102, 0.036), (0.105, 0.033), (0.020, 0.031), (-0.036, 0.003)],
        n_seg=14, mat_slot=2, offset=(tx, 0.0, 0.0),
    )

    tea_sips = []
    for si_k, (snm, sy_l, sr_l) in enumerate([
        ("Sip_0", 0.090, 0.0325),
        ("Sip_1", 0.062, 0.0315),
        ("Sip_2", 0.034, 0.0305),
    ]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(sm_w, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=20, mat_slot=3)
        tea_sips.append((snm, sm_w, (tx, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))

    props.append(_export_prop_glb(
        "Sip_RepIvanchaiBrassSamovarCup", m,
        [
            MAT_BRASS,
            MAT_STEEL_BRIGHT,
            {"color": "#d6eef2", "metallic": 0.06, "roughness": 0.10, "library": "glass.moonglass", "relief": "watered_fluted"},
            {"color": "#d47616", "metallic": 0.03, "roughness": 0.08, "emissive": "#9e4808", "emissive_energy": 0.35, "relief": ""},
        ],
        {
            "label": "Filigree Stahlborn Brass Podstakannik Samovar Cup of Amber Ivan-Chai",
            "hand": "R", "kind": "cup", "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.051, 0.105, -0.020],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "subset": "Republic Provisions & Edibles",
        },
        stage_nodes=tea_sips,
        marker_nodes=[("Sip_Pos", (0.051, 0.105, -0.020), {"socket": "Sip_Pos"})],
    ))

    return props


def main() -> None:
    t0 = time.perf_counter()
    print("=== Building 34 1K PBR Props & Edibles for Wave #5 — The Iron Republic ===")
    props = build_all_34_props()
    built_ids = [p["id"] for p in props]
    assert built_ids == EXPECTED_34_PROPS, f"Mismatch: {built_ids} != {EXPECTED_34_PROPS}"

    total_bytes = 0
    for idx, rec in enumerate(props, 1):
        glb_path = OUT_PROPS_DIR / f"{rec['id']}.glb"
        assert glb_path.is_file() and glb_path.stat().st_size > 1024, f"Missing/empty GLB: {glb_path}"
        assert_glb_100pct_pbr(glb_path)
        sz = glb_path.stat().st_size
        total_bytes += sz
        print(f"  [{idx:2d}/34] {rec['id'] + '.glb':<44} | {sz / 1024.0:6.1f} KB | 100% 1K PBR OK")

    elapsed = time.perf_counter() - t0
    manifest = {
        "compiler_version": 2,
        "culture": "iron_republic",
        "module": "iron_republic_props",
        "compile_seconds": round(elapsed, 2),
        "male_count": 0,
        "female_count": 0,
        "prop_count": len(props),
        "avg_garment_kb": 0.0,
        "total_glb_mb": round(total_bytes / (1024.0 * 1024.0), 2),
        "people": None,
        "male_items": [],
        "female_items": [],
        "props": props,
    }
    MANIFEST_OUT.parent.mkdir(parents=True, exist_ok=True)
    with open(MANIFEST_OUT, "w", encoding="utf-8", newline="\n") as f_out:
        f_out.write(json.dumps(manifest, indent=1) + "\n")
    print(f"[OK] Built 34/34 Iron Republic props ({manifest['total_glb_mb']} MB) in {elapsed:.2f}s -> {MANIFEST_OUT}")


if __name__ == "__main__":
    main()
