#!/usr/bin/env python3
"""Godot-Native 1K PBR Hand Props & Edibles Builder for Wave #7 — Pilgrimages & Diplomacy:
  - 10 Per-Faith & Provisional Civic/Shrine Pilgrim Tokens (6 canon faiths + 4 provisional)
  - 10 Pilgrimage Gear & Gourds
  - 9 Diplomacy & Legation Props
  - 5 Pilgrim & Feast Edibles (`Bite_0..2` / `Sip_0..2`)
(`godot/tools/godot_native_garments/pilgrimage_diplomacy_props_native.py`)

Strict Isolation:
  - Writes ONLY `godot/tools/godot_native_garments/out/pilgrimage_diplomacy_props_manifest.json`
    and `godot/data/characters/pieces/props/<id>.glb` for the exact 34 owned Wave #7 props.
  - Touches ZERO shared files (`godot_native_props.json`, `activities.json`, `hero_station_rig.gd`,
    `trailside_setpieces.gd`, `item_catalog.gd`, etc.).
  - Enforces 0% English text across all tokens, passports, treaties, seals, and bannerets.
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
MANIFEST_OUT = HERE / "out" / "pilgrimage_diplomacy_props_manifest.json"

for _p in (str(HERE), str(TOOLS_DIR)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

from _trailside_pbr import _compute_lengyel_tangents, assert_glb_100pct_pbr  # noqa: E402

LIBRARY_ROOT = REPO_ROOT / "core" / "materials" / "library"
_LIB_PBR_CACHE: Dict[str, Optional[Dict[str, Any]]] = {}
TAU = 2.0 * math.pi


class _GnatNamespace:
    """Self-contained Godot-Native 1K PBR prop kernel matching `compiler.py` without loading MPFB body rigs."""

    class NativePropMesh:
        def __init__(self) -> None:
            self.P: List[np.ndarray] = []
            self.N: List[np.ndarray] = []
            self.UV: List[np.ndarray] = []
            self.UV2: List[np.ndarray] = []
            self.T: List[np.ndarray] = []
            self.MAT_ID: List[np.ndarray] = []
            self._v_off = 0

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
                    quad = np.array(
                        [[fc - u_ax - v_ax, fc + u_ax - v_ax], [fc - u_ax + v_ax, fc + u_ax + v_ax]],
                        dtype=np.float32,
                    )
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

            self.P.append(flat_p)
            self.N.append(vn.astype(np.float32))
            self.UV.append(flat_uv)
            self.UV2.append(flat_uv2)
            self.T.append(t_arr + self._v_off)
            self.MAT_ID.append(np.full(len(flat_p), mat_slot, dtype=np.int32))
            self._v_off += len(flat_p)

    @staticmethod
    def srgb_hex_to_lin(hx: str) -> Tuple[float, float, float]:
        h = hx.lstrip("#")
        vals = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
        lin = [((c / 12.92) if c <= 0.04045 else (((c + 0.055) / 1.055) ** 2.4)) for c in vals]
        return (round(lin[0], 5), round(lin[1], 5), round(lin[2], 5))

    @staticmethod
    def _sobel_height_to_normal(hgt: np.ndarray, strength: float = 3.2) -> np.ndarray:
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

    @staticmethod
    def _blend_rnm(n1: np.ndarray, n2: np.ndarray, weight: float = 0.65) -> np.ndarray:
        d = n2.copy()
        d[..., 0] *= weight
        d[..., 1] *= weight
        rx = n1[..., 0] + d[..., 0]
        ry = n1[..., 1] + d[..., 1]
        rz = np.maximum(0.2, n1[..., 2] * np.maximum(0.3, d[..., 2]))
        out = np.dstack([rx, ry, rz])
        return out / np.maximum(np.linalg.norm(out, axis=-1, keepdims=True), 1e-6)

    @staticmethod
    def _tile_sample_2d(arr: np.ndarray, out_h: int, out_w: int, rep_u: float, rep_v: float) -> np.ndarray:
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

    @staticmethod
    def _procedural_relief(
        relief_kind: str, h: int, w: int, circ: float, length: float
    ) -> Tuple[np.ndarray, np.ndarray, Optional[np.ndarray]]:
        v = (np.arange(h, dtype=np.float32)[:, None] + 0.5) / max(h, 1)
        u = (np.arange(w, dtype=np.float32)[None, :] + 0.5) / max(w, 1)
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
            return hgt, ao, None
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
            return hgt, ao, None
        if relief_kind == "pleated_hakama":
            n_pl = max(10, int(round(circ / 0.042)))
            saw = np.broadcast_to(1.0 - np.abs(((u * n_pl) % 1.0) * 2.0 - 1.0), (h, w)).copy()
            return np.clip(0.25 + 0.62 * saw, 0.0, 1.0), np.clip(0.68 + 0.32 * saw, 0.58, 1.0), None
        if relief_kind == "cuneiform_scale":
            n_rows = max(4, int(round(length / 0.032)))
            n_cols = max(12, int(round(circ / 0.028)))
            rv = (v * n_rows) % 1.0
            cu = ((u * n_cols + 0.5 * (np.floor(v * n_rows) % 2.0)) % 1.0) - 0.5
            arch = np.maximum(np.abs(cu) * 1.6, np.abs(rv - 0.42) * 1.4)
            step = np.where(arch < 0.42, 0.72, 0.32)
            rib = np.exp(-((cu / 0.09) ** 2)) * (arch < 0.38)
            return np.clip(step + 0.20 * rib - 0.15 * rv, 0.0, 1.0), np.clip(1.0 - 0.35 * (arch >= 0.42), 0.54, 1.0), None
        if relief_kind == "watered_fluted":
            n_fl = max(12, int(round(circ / 0.022)))
            flute = np.abs(np.sin(math.pi * ((u * n_fl) % 1.0))) ** 0.75
            damascus = 0.06 * np.sin(TAU * (u * 22.0 + 0.35 * np.sin(TAU * v * 9.0)) + TAU * v * 14.0)
            return np.clip(0.28 + 0.58 * flute + damascus, 0.0, 1.0), np.clip(0.72 + 0.28 * flute, 0.62, 1.0), None
        drape = 0.025 * np.sin(TAU * u * 12.0) + 0.020 * np.sin(TAU * v * 8.0)
        edge_welt = np.exp(-((np.minimum(v, 1.0 - v) / 0.035) ** 2)) * 0.18
        return np.clip(0.50 + drape + edge_welt, 0.0, 1.0), np.clip(0.96 - 0.14 * np.exp(-((np.minimum(v, 1.0 - v) / 0.022) ** 2)), 0.72, 1.0), None

    @staticmethod
    def load_library_pbr(lib_id: str, size: int = 256) -> Optional[Dict[str, Any]]:
        if not lib_id:
            return None
        key = f"{lib_id}@{size}"
        if key in _LIB_PBR_CACHE:
            return _LIB_PBR_CACHE[key]
        ldir = LIBRARY_ROOT / lib_id
        if not ldir.is_dir():
            _LIB_PBR_CACHE[key] = None
            return None

        def _real(p: Path) -> bool:
            if not p.is_file() or p.stat().st_size < 512:
                return False
            with open(p, "rb") as fb:
                return not fb.read(64).startswith(b"version https://git-lfs")

        chroma_mul = None
        for afn in ("albedo.jpg", "albedo.png"):
            ap = ldir / afn
            if _real(ap):
                with Image.open(ap) as im:
                    a_srgb = np.asarray(im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
                a_lin = np.power(np.clip(a_srgb, 0.0, 1.0), 2.2)
                mean_rgb = np.maximum(a_lin.mean(axis=(0, 1), keepdims=True), 0.04)
                rgb_ratio = np.clip(a_lin / mean_rgb, 0.58, 1.55)
                lum = a_lin @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
                lum_ratio = np.clip(lum / max(float(lum.mean()), 0.04), 0.58, 1.55)[..., None]
                chroma_mul = np.clip(1.0 + 0.72 * (rgb_ratio / np.maximum(lum_ratio, 0.25) - 1.0), 0.76, 1.28).astype(np.float32)
                break

        n_xyz = None
        for nfn in ("normal.jpg", "normal.png"):
            np_p = ldir / nfn
            if _real(np_p):
                with Image.open(np_p) as im:
                    n_raw = np.asarray(im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
                n_xyz = n_raw * 2.0 - 1.0
                n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
                break

        if n_xyz is None and chroma_mul is None:
            _LIB_PBR_CACHE[key] = None
            return None

        rgh = None
        for fn in ("roughness.png", "roughness.jpg"):
            rp = ldir / fn
            if _real(rp):
                with Image.open(rp) as im:
                    rgh = np.asarray(im.convert("L").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
                break
        ao = None
        for fn in ("ao.jpg", "ao.png"):
            ap = ldir / fn
            if _real(ap):
                with Image.open(ap) as im:
                    ao = np.asarray(im.convert("L").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
                break

        res = {"chroma_mul": chroma_mul, "normal_xyz": n_xyz, "roughness": rgh, "ao": ao}
        _LIB_PBR_CACHE[key] = res
        return res

    @staticmethod
    def compute_lengyel_tangents(P: np.ndarray, N: np.ndarray, UV: np.ndarray, T: np.ndarray) -> np.ndarray:
        return _compute_lengyel_tangents(P, N, UV, T.reshape(-1).astype(np.uint32))


gnat = _GnatNamespace


def _add_swept_tube(
    mesh: gnat.NativePropMesh,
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
        tang = (
            (pts_c[1] - pts_c[0])
            if i == 0
            else ((pts_c[-1] - pts_c[-2]) if i == R_n - 1 else (pts_c[i + 1] - pts_c[i - 1]))
        )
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
            ang = (j % n_seg) * (TAU / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang + twist_rad * vc)
            grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn * fl) + b_vec * (math.sin(ang) * rb * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _add_helical_cord(
    mesh: gnat.NativePropMesh,
    center_fn: Callable[[float], Tuple[float, float, float]],
    n_steps: int,
    r_cord: float,
    mat_slot: int,
    n_seg: int = 8,
) -> None:
    pts = [center_fn(i / float(max(n_steps - 1, 1))) for i in range(n_steps)]
    _add_swept_tube(
        mesh, pts, [(r_cord, r_cord)] * n_steps,
        mat_slot=mat_slot, n_seg=n_seg, flute_amp=0.14, flute_freq=3, twist_rad=18.0,
    )


def _add_lathe_y(
    mesh: gnat.NativePropMesh,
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
            ang = (j % n_seg) * (TAU / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
            grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + yv, oz + math.sin(ang) * rv * sz * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _add_lathe_z(
    mesh: gnat.NativePropMesh,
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
            ang = (j % n_seg) * (TAU / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
            grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + math.sin(ang) * rv * sy * fl, oz + zv)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


EXPECTED_34_PROPS: List[str] = [
    # 10 Per-Faith & Provisional Civic/Shrine Pilgrim Tokens
    "pil_token_xanadu_broken_wheel",
    "pil_token_jimjam_double_dark_ecliptic",
    "pil_token_voth_ash_sun_medallion",
    "pil_token_dalab_solar_eye_ampoule",
    "pil_token_order_singing_gjar_pipe",
    "pil_token_coyote_gods_road_paw",
    "pil_token_iziz_civic_orb_tessera",
    "pil_token_yuni_aquifer_well_drop",
    "pil_token_beastrider_deeproot_fang",
    "pil_token_hykkousoi_amphitriton_nacre",
    # 10 Pilgrimage Gear & Gourds
    "pil_passport_stamp_tablet",
    "pil_khata_silk_prayer_scarf",
    "pil_prayer_scarf_bundle",
    "pil_butter_votive_lamp",
    "pil_woven_offering_basket",
    "pil_marigold_lotus_garland",
    "pil_lacquered_pilgrim_gourd",
    "pil_nacre_amphitriton_flask",
    "pil_carved_horn_sky_flask",
    "pil_cohort_warden_tally_baton",
    # 9 Diplomacy & Legation Props
    "dip_lead_stamped_pouch",
    "dip_envoy_credentials_case",
    "dip_inlaid_gift_casket",
    "dip_imperial_brocade_bolt",
    "dip_chancery_wax_stick_and_matrix",
    "dip_witnessed_treaty_diptych",
    "dip_herald_tabard_trumpet",
    "dip_protecting_power_pennant",
    "dip_hostage_ward_signet_ring",
    # 5 Pilgrim & Feast Edibles
    "Bite_PilgrimBarleyTsampaBall",
    "Bite_PilgrimSaffronPrasadSweet",
    "Bite_JimjamDoubleDarkFastingCake",
    "Sip_AlphGhatHoneyMilkCup",
    "Bite_FestivalSesameFlatbread",
]


# ==============================================================================
# 1. PROCEDURAL 0%-ENGLISH SCRIPT & MOTIF PAINTERS FOR 1K PBR BANDS
# ==============================================================================

def _paint_nonlatin_vellum_folio(alb: np.ndarray, hgt: np.ndarray, rgh: np.ndarray) -> None:
    """Two-column non-Latin reed-brush rulings & rubrication bars (0% English)."""
    sh, sw = alb.shape[:2]
    im = Image.fromarray(np.rint(np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2) * 255.0).astype(np.uint8), "RGB")
    hm = Image.new("L", (sw, sh), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    ink = (46, 36, 28)
    rubric = (168, 42, 32)
    gold = (208, 162, 54)
    dc.rectangle([16, 8, sw - 16, sh - 8], outline=rubric, width=4)
    dh.rectangle([16, 8, sw - 16, sh - 8], outline=150, width=4)
    n_lines = max(5, sh // 24)
    for r in range(n_lines):
        yy = int(16 + (r + 0.5) * (sh - 32) / n_lines)
        for col_x0, col_x1 in ((36, sw // 2 - 24), (sw // 2 + 24, sw - 36)):
            is_head = (r % 5 == 0)
            c_use = rubric if is_head else ink
            dc.line([(col_x0, yy), (col_x1, yy)], fill=c_use, width=3 if is_head else 2)
            # Non-Latin vertical/curved diacritic ticks along line
            step = 26
            for k, xx in enumerate(range(col_x0 + 8, col_x1 - 8, step)):
                dy = 5 if ((r + k) % 2 == 0) else -5
                dc.line([(xx, yy), (xx + 7, yy + dy)], fill=c_use, width=2)
                dh.line([(xx, yy), (xx + 7, yy + dy)], fill=104, width=2)
        dc.ellipse([sw // 2 - 6, yy - 4, sw // 2 + 6, yy + 4], outline=gold, width=2)
    srgb = np.asarray(im, dtype=np.float32) / 255.0
    alb[:] = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
    hgt[:] = np.clip(hgt + (np.asarray(hm, dtype=np.float32) / 255.0 - 0.5) * 0.35, 0.0, 1.0)
    rgh[:] = np.clip(rgh, 0.42, 0.88)


def _paint_imperial_brocade(alb: np.ndarray, hgt: np.ndarray, rgh: np.ndarray) -> None:
    """Crimson-and-gold lotus/diamond silk tribute brocade (0% English)."""
    sh, sw = alb.shape[:2]
    im = Image.fromarray(np.rint(np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2) * 255.0).astype(np.uint8), "RGB")
    hm = Image.new("L", (sw, sh), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    gold = (232, 188, 68)
    saffron = (218, 132, 34)
    step_x = 96
    step_y = max(48, sh // 3)
    for cy in range(step_y // 2, sh + step_y // 2, step_y):
        for cx in range(step_x // 2, sw + step_x // 2, step_x):
            rx, ry = 34, min(26, step_y // 2 - 4)
            poly = [(cx, cy - ry), (cx + rx, cy), (cx, cy + ry), (cx - rx, cy)]
            dc.line(poly + [poly[0]], fill=gold, width=4)
            dh.line(poly + [poly[0]], fill=196, width=4)
            dc.ellipse([cx - 11, cy - 9, cx + 11, cy + 9], fill=gold, outline=saffron, width=2)
            dh.ellipse([cx - 11, cy - 9, cx + 11, cy + 9], fill=215)
    srgb = np.asarray(im, dtype=np.float32) / 255.0
    alb[:] = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
    hgt[:] = np.clip(hgt + (np.asarray(hm, dtype=np.float32) / 255.0 - 0.5) * 0.45, 0.0, 1.0)
    rgh[:] = np.where(np.asarray(hm, dtype=np.float32) > 165.0, 0.24, rgh)


def _paint_pietra_dura_lapis(alb: np.ndarray, hgt: np.ndarray, rgh: np.ndarray) -> None:
    """Lapis-lazuli ground inlaid with mother-of-pearl stars & gilt fillets (0% English)."""
    sh, sw = alb.shape[:2]
    im = Image.fromarray(np.rint(np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2) * 255.0).astype(np.uint8), "RGB")
    hm = Image.new("L", (sw, sh), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    nacre = (238, 236, 228)
    gold = (224, 180, 66)
    turq = (62, 182, 174)
    dc.rectangle([10, 6, sw - 10, sh - 6], outline=gold, width=5)
    dh.rectangle([10, 6, sw - 10, sh - 6], outline=186, width=5)
    for cx in (sw // 4, sw // 2, 3 * sw // 4):
        cy = sh // 2
        r_out = min(38, sh // 2 - 10)
        pts = []
        for k in range(16):
            ang = k * TAU / 16.0
            rr = r_out if (k % 2 == 0) else (r_out * 0.46)
            pts.append((cx + math.cos(ang) * rr, cy + math.sin(ang) * rr))
        dc.polygon(pts, fill=nacre, outline=gold)
        dh.polygon(pts, fill=176)
        dc.ellipse([cx - 8, cy - 8, cx + 8, cy + 8], fill=turq)
    srgb = np.asarray(im, dtype=np.float32) / 255.0
    alb[:] = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
    hgt[:] = np.clip(hgt + (np.asarray(hm, dtype=np.float32) / 255.0 - 0.5) * 0.32, 0.0, 1.0)
    rgh[:] = np.clip(rgh * 0.65, 0.08, 0.30)


# ==============================================================================
# 2. 1K PBR EXPORTER + SCULPTED GEOMETRY HELPERS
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
        col_lin = np.asarray(
            gnat.srgb_hex_to_lin(sm["color"]) if isinstance(sm["color"], str) else sm["color"],
            dtype=np.float32,
        )
        met = float(sm.get("metallic", 0.0))
        rgh = float(sm.get("roughness", 0.50))
        relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else "salamander_scute"))
        hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.28, 0.36)
        alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)
        rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

        painter_fn: Optional[Callable[[np.ndarray, np.ndarray, np.ndarray], None]] = sm.get("painter")
        if painter_fn is not None:
            painter_fn(alb_s, hgt_s, rgh_arr)

        nrm_s = gnat._sobel_height_to_normal(hgt_s, float(sm.get("relief_strength", 2.8)))

        fab = sm.get("fabric")
        if fab:
            lib_pbr = gnat.load_library_pbr(str(fab), size=256)
            if lib_pbr is not None:
                if lib_pbr.get("chroma_mul") is not None:
                    cmul = gnat._tile_sample_2d(lib_pbr["chroma_mul"], sh, W, 2.0, 1.0)
                    alb_s = np.clip(alb_s * cmul, 0.0, 1.0)
                if lib_pbr.get("normal_xyz") is not None:
                    lnrm = gnat._tile_sample_2d(lib_pbr["normal_xyz"], sh, W, 2.0, 1.0)
                    nrm_s = gnat._blend_rnm(nrm_s, lnrm, 0.55)
                if lib_pbr.get("roughness") is not None:
                    lrgh = gnat._tile_sample_2d(lib_pbr["roughness"], sh, W, 2.0, 1.0)
                    rgh_arr = np.clip(rgh_arr + 0.28 * (lrgh - float(lrgh.mean())), 0.08, 0.96)
                if lib_pbr.get("ao") is not None:
                    lao = gnat._tile_sample_2d(lib_pbr["ao"], sh, W, 2.0, 1.0)
                    ao_s = np.clip(ao_s * (0.78 + 0.22 * lao), 0.44, 1.0)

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
    Image.fromarray(np.rint(alb_srgb * 255.0).astype(np.uint8), "RGB").save(
        alb_buf, "JPEG", quality=95, subsampling=1, optimize=True
    )
    tx_alb = _put_img_bytes(alb_buf.getvalue(), "image/jpeg", "albedo")

    orm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(orm_512, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(
        orm_buf, "JPEG", quality=95, subsampling=0, optimize=True
    )
    tx_orm = _put_img_bytes(orm_buf.getvalue(), "image/jpeg", "orm")

    nrm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(nrm, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(
        nrm_buf, "JPEG", quality=95, subsampling=1, optimize=True
    )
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
        "asset": {"version": "2.0", "generator": "Krator Pilgrimage & Diplomacy 1K Prop Compiler v2"},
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
    n_u: int = 28,
    n_v: int = 10,
    tilt_x: float = 0.0,
    tilt_z: float = 0.0,
    arc_frac: float = 1.0,
) -> None:
    cx, cy, cz = center
    ca_x, sa_x = math.cos(tilt_x), math.sin(tilt_x)
    ca_z, sa_z = math.cos(tilt_z), math.sin(tilt_z)
    pts: List[Tuple[float, float, float]] = []
    rads: List[Tuple[float, float]] = []
    for i in range(n_u + 1):
        ang = (TAU * arc_frac * i) / n_u
        lx = major_r * math.cos(ang)
        ly = 0.0
        lz = major_r * math.sin(ang)
        y1 = ly * ca_x - lz * sa_x
        z1 = ly * sa_x + lz * ca_x
        x2 = lx * ca_z - y1 * sa_z
        y2 = lx * sa_z + y1 * ca_z
        pts.append((cx + x2, cy + y2, cz + z1))
        rads.append((minor_r, minor_r))
    _add_swept_tube(mesh, pts, rads, mat_slot=mat_slot, n_seg=n_v, cap_ends=(arc_frac < 0.999))


def _add_ellipsoid(
    mesh: gnat.NativePropMesh,
    center: Tuple[float, float, float],
    radii: Tuple[float, float, float],
    mat_slot: int = 0,
    n_seg: int = 20,
    n_rings: int = 12,
    flute_amp: float = 0.0,
    flute_freq: int = 8,
) -> None:
    cx, cy, cz = center
    rx, ry, rz = radii
    prof = []
    for i in range(n_rings + 1):
        ph = -0.5 * math.pi + math.pi * (i / n_rings)
        yv = math.sin(ph) * ry
        rv = max(0.0008, math.cos(ph))
        prof.append((yv, rv))
    _add_lathe_y(
        mesh, prof, n_seg=n_seg, mat_slot=mat_slot, offset=(cx, cy, cz),
        scale_xz=(rx, rz), flute_amp=flute_amp, flute_freq=flute_freq,
    )


def _add_medallion_cord_and_bail(
    mesh: gnat.NativePropMesh,
    top_xyz: Tuple[float, float, float],
    mat_bail: int,
    mat_cord: int,
    cord_h: float = 0.085,
    cord_w: float = 0.036,
) -> None:
    tx, ty, tz = top_xyz
    # Suspension bail ring
    _add_ring_xz(mesh, (tx, ty + 0.009, tz), 0.011, 0.0032, mat_slot=mat_bail, n_u=18, n_v=8, tilt_x=math.pi * 0.5)
    # Braided neck/palm silk cord loop rising into the hand grip near (0,0,0)
    cord_pts: List[Tuple[float, float, float]] = []
    n_pts = 26
    for i in range(n_pts + 1):
        a = TAU * (i / n_pts)
        px = tx + math.sin(a) * cord_w
        py = ty + 0.012 + (0.5 - 0.5 * math.cos(a)) * cord_h
        pz = tz - 0.004 * math.sin(a * 2.0)
        cord_pts.append((px, py, pz))
    _add_swept_tube(
        mesh, cord_pts, [(0.0034, 0.0034)] * len(cord_pts),
        mat_slot=mat_cord, n_seg=8, cap_ends=False, flute_amp=0.14, flute_freq=3, twist_rad=16.0,
    )


def _add_rot_panel(
    mesh: gnat.NativePropMesh,
    center: Tuple[float, float, float],
    size_xyz: Tuple[float, float, float],
    yaw_y: float,
    mat_slot: int,
) -> None:
    """Rotated 3D leaf/folio board around Y axis with clean normals & UVs."""
    cx, cy, cz = center
    hx, hy, hz = 0.5 * size_xyz[0], 0.5 * size_xyz[1], 0.5 * size_xyz[2]
    cy_a, sy_a = math.cos(yaw_y), math.sin(yaw_y)

    def _rot(x: float, y: float, z: float) -> Tuple[float, float, float]:
        return (cx + x * cy_a + z * sy_a, cy + y, cz - x * sy_a + z * cy_a)

    # Front (+Z), Back (-Z), Top (+Y), Bottom (-Y), Left (-X), Right (+X)
    faces = [
        ([(-hx, -hy, +hz), (+hx, -hy, +hz), (-hx, +hy, +hz), (+hx, +hy, +hz)], False),
        ([(+hx, -hy, -hz), (-hx, -hy, -hz), (+hx, +hy, -hz), (-hx, +hy, -hz)], False),
        ([(-hx, +hy, +hz), (+hx, +hy, +hz), (-hx, +hy, -hz), (+hx, +hy, -hz)], False),
        ([(-hx, -hy, -hz), (+hx, -hy, -hz), (-hx, -hy, +hz), (+hx, -hy, +hz)], False),
        ([(-hx, -hy, -hz), (-hx, -hy, +hz), (-hx, +hy, -hz), (-hx, +hy, +hz)], False),
        ([(+hx, -hy, +hz), (+hx, -hy, -hz), (+hx, +hy, +hz), (+hx, +hy, -hz)], False),
    ]
    uv = np.array([[[0.0, 0.0], [1.0, 0.0]], [[0.0, 1.0], [1.0, 1.0]]], dtype=np.float32)
    uv2 = np.array([[[-1.0, -1.0], [1.0, -1.0]], [[-1.0, 1.0], [1.0, 1.0]]], dtype=np.float32)
    for corners, fl in faces:
        q = np.array([[_rot(*corners[0]), _rot(*corners[1])], [_rot(*corners[2]), _rot(*corners[3])]], dtype=np.float32)
        mesh._append_grid(q, uv, mat_slot, flip=fl, uv2s=uv2)


def _add_draped_cloth_strip(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Tuple[float, float, float]],
    half_widths: Sequence[float],
    thick: float,
    mat_slot: int,
    pleat_amp: float = 0.0025,
    pleat_freq: int = 5,
) -> None:
    """Watertight 2-sided pleated silk ribbon/scarf along a 3D spine."""
    pts_c = np.asarray(spine_pts, dtype=np.float64)
    Rn = len(pts_c)
    Cn = 15
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    for i in range(Rn):
        tang = (
            (pts_c[1] - pts_c[0])
            if i == 0
            else ((pts_c[-1] - pts_c[-2]) if i == Rn - 1 else (pts_c[i + 1] - pts_c[i - 1]))
        )
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        lat = np.array([0.0, 0.0, 1.0], dtype=np.float64)
        if abs(float(np.dot(tang, lat))) > 0.90:
            lat = np.array([1.0, 0.0, 0.0], dtype=np.float64)
        lat = lat - tang * float(np.dot(lat, tang))
        lat /= max(float(np.linalg.norm(lat)), 1e-9)
        nrm_v = np.cross(tang, lat)
        nrm_v /= max(float(np.linalg.norm(nrm_v)), 1e-9)
        hw = float(half_widths[i])
        vc = i / float(max(Rn - 1, 1))
        # Closed cross-section around width [-hw..+hw] top & bottom faces
        for j in range(Cn):
            ang = TAU * (j / float(Cn - 1))
            s_w = math.cos(ang) * hw
            pleat = pleat_amp * math.sin(s_w / max(hw, 1e-4) * math.pi * pleat_freq)
            s_n = math.sin(ang) * (0.5 * thick) + pleat
            grid[i, j] = pts_c[i] + lat * s_w + nrm_v * s_n
            uvs[i, j] = (0.5 + 0.5 * math.cos(ang), vc)
            uv2s[i, j] = (math.cos(ang), 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


# ==============================================================================
# 3. BUILD ALL 34 WAVE #7 PROPS & EDIBLES
# ==============================================================================

def build_all_34_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # =========================================================================
    # A. 10 PER-FAITH & PROVISIONAL CIVIC/SHRINE PILGRIM TOKENS
    # =========================================================================

    # 1. pil_token_xanadu_broken_wheel — Gilt-bronze & crimson-lacquer 8-spoke Broken Wheel lotus medallion
    m = gnat.NativePropMesh()
    mc = (0.012, -0.052, 0.014)
    # 16-petal lotus gilt-bronze outer bezel + crimson urushi lacquer recessed field
    _add_lathe_z(
        m,
        [(-0.007, 0.004), (-0.006, 0.052), (-0.002, 0.055), (0.003, 0.055), (0.006, 0.046), (0.0065, 0.004)],
        n_seg=32, mat_slot=1, offset=mc, flute_amp=0.055, flute_freq=16,
    )
    _add_ring_xz(m, (mc[0], mc[1], mc[2] + 0.003), 0.044, 0.0065, mat_slot=0, n_u=28, n_v=10, tilt_x=math.pi * 0.5)
    # Broken outer rim segment (gaping 8th sector at upper-right, canonical Broken Wheel!) + 7 intact spokes + 1 snapped spoke
    _add_ring_xz(m, (mc[0], mc[1], mc[2] + 0.0065), 0.032, 0.0042, mat_slot=0, n_u=24, n_v=8, tilt_x=math.pi * 0.5, arc_frac=0.84)
    _add_lathe_z(m, [(0.002, 0.012), (0.009, 0.011), (0.011, 0.003)], n_seg=18, mat_slot=0, offset=mc)
    for k in range(8):
        ang = (k + 0.5) * (TAU / 8.0)
        r_end = 0.017 if k == 0 else 0.032  # Spoke 0 is visibly snapped!
        _add_swept_tube(
            m,
            [(mc[0] + math.cos(ang) * 0.008, mc[1] + math.sin(ang) * 0.008, mc[2] + 0.0065),
             (mc[0] + math.cos(ang) * r_end, mc[1] + math.sin(ang) * r_end, mc[2] + 0.0065)],
            [(0.0030, 0.0026), (0.0026, 0.0024)], mat_slot=0, n_seg=8,
        )
    _add_medallion_cord_and_bail(m, (mc[0], mc[1] + 0.052, mc[2]), mat_bail=0, mat_cord=2)
    # Bottom crimson silk tassel drop
    _add_swept_tube(m, [(mc[0], mc[1] - 0.054, mc[2]), (mc[0], mc[1] - 0.098, mc[2])], [(0.004, 0.004), (0.009, 0.009)], mat_slot=2, n_seg=10)
    props.append(_export_prop_glb(
        "pil_token_xanadu_broken_wheel",
        m,
        [
            {"color": "#e2b43e", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted", "fabric": "metal.gold"},
            {"color": "#9e1c18", "metallic": 0.04, "roughness": 0.16, "relief": "salamander_scute", "fabric": "armor.lamellar.urushi"},
            {"color": "#c83222", "metallic": 0.00, "roughness": 0.52, "relief": "pleated_hakama", "fabric": "cloth.silk"},
        ],
        {
            "label": "Xanadu Gilt-Bronze & Crimson-Lacquer Broken-Wheel Pilgrim Token",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "xanadu",
            "culture_label": "Xanadu",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 2. pil_token_jimjam_double_dark_ecliptic — Burnished brass & white-alabaster Double-Dark eclipse ring badge
    m = gnat.NativePropMesh()
    mc = (0.012, -0.050, 0.014)
    # Outer graduated burnished-brass ecliptic ring with 8 solstice/node bosses
    _add_ring_xz(m, mc, 0.048, 0.0068, mat_slot=0, n_u=32, n_v=10, tilt_x=math.pi * 0.5)
    for k in range(8):
        ang = k * TAU / 8.0
        _add_ellipsoid(m, (mc[0] + math.cos(ang) * 0.048, mc[1] + math.sin(ang) * 0.048, mc[2] + 0.005), (0.005, 0.005, 0.004), mat_slot=0, n_seg=10, n_rings=6)
    # White-alabaster corona sun disc + offset dark oxidized-bronze Double-Dark occulting moon disc
    _add_lathe_z(m, [(-0.004, 0.004), (-0.003, 0.036), (0.004, 0.036), (0.005, 0.004)], n_seg=28, mat_slot=1, offset=(mc[0] - 0.006, mc[1] + 0.004, mc[2]))
    _add_lathe_z(m, [(-0.002, 0.004), (0.002, 0.031), (0.008, 0.030), (0.009, 0.004)], n_seg=28, mat_slot=2, offset=(mc[0] + 0.009, mc[1] - 0.003, mc[2]))
    _add_medallion_cord_and_bail(m, (mc[0], mc[1] + 0.049, mc[2]), mat_bail=0, mat_cord=3)
    props.append(_export_prop_glb(
        "pil_token_jimjam_double_dark_ecliptic",
        m,
        [
            {"color": "#d6a43a", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted", "fabric": "metal.brass.burnished"},
            {"color": "#f2ece0", "metallic": 0.02, "roughness": 0.22, "relief": "salamander_scute", "fabric": "stone.alabaster"},
            {"color": "#2b2832", "metallic": 0.84, "roughness": 0.30, "relief": "watered_fluted", "fabric": "metal.bronze.cast"},
            {"color": "#1e2f5c", "metallic": 0.00, "roughness": 0.54, "relief": "pleated_hakama", "fabric": "cloth.silk"},
        ],
        {
            "label": "Jimjam Burnished-Brass & Alabaster Double-Dark Eclipse Ring Badge",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "jimjam",
            "culture_label": "Jimjam",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 3. pil_token_voth_ash_sun_medallion — Flaked black-obsidian & gilt-bronze Solar/Ancestor urn medallion
    m = gnat.NativePropMesh()
    mc = (0.012, -0.052, 0.014)
    # Conchoidal-flaked black obsidian sun disc (`n_seg=14` faceted bevel)
    _add_lathe_z(m, [(-0.006, 0.004), (-0.005, 0.045), (0.004, 0.042), (0.006, 0.004)], n_seg=14, mat_slot=0, offset=mc, flute_amp=0.04, flute_freq=14)
    # 12 gilt-bronze solar rays around perimeter
    for k in range(12):
        ang = k * TAU / 12.0
        r_tip = 0.058 if (k % 2 == 0) else 0.051
        _add_swept_tube(
            m,
            [(mc[0] + math.cos(ang) * 0.038, mc[1] + math.sin(ang) * 0.038, mc[2]),
             (mc[0] + math.cos(ang) * r_tip, mc[1] + math.sin(ang) * r_tip, mc[2])],
            [(0.0042, 0.0028), (0.0012, 0.0010)], mat_slot=1, n_seg=6,
        )
    # Central gilt-bronze Dhelv ancestor cinerary urn relief on +Z face
    _add_lathe_y(
        m,
        [(-0.022, 0.004), (-0.020, 0.012), (-0.006, 0.018), (0.010, 0.010), (0.018, 0.013), (0.024, 0.005)],
        n_seg=16, mat_slot=1, offset=(mc[0], mc[1], mc[2] + 0.005), scale_xz=(1.0, 0.55),
    )
    _add_medallion_cord_and_bail(m, (mc[0], mc[1] + 0.052, mc[2]), mat_bail=1, mat_cord=2)
    props.append(_export_prop_glb(
        "pil_token_voth_ash_sun_medallion",
        m,
        [
            {"color": "#18191e", "metallic": 0.08, "roughness": 0.12, "relief": "cuneiform_scale", "fabric": "stone.obsidian"},
            {"color": "#dfb040", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted", "fabric": "metal.gold"},
            {"color": "#58244e", "metallic": 0.00, "roughness": 0.58, "relief": "pleated_hakama", "fabric": "cloth.silk"},
        ],
        {
            "label": "Voth Flaked-Obsidian & Gilt-Bronze Solar Ancestor Urn Medallion",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "voth",
            "culture_label": "Voth",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 4. pil_token_dalab_solar_eye_ampoule — Emerald-green blown glass & bronze Solar Eye reformation ampoule token
    m = gnat.NativePropMesh()
    mc = (0.010, -0.050, 0.014)
    # Almond-shaped bronze "Solar Eye" upper & lower eyelid arcs
    for sgn in (-1.0, 1.0):
        lid_pts = [
            (mc[0] - 0.052, mc[1], mc[2]),
            (mc[0] - 0.024, mc[1] + sgn * 0.026, mc[2]),
            (mc[0], mc[1] + sgn * 0.032, mc[2]),
            (mc[0] + 0.024, mc[1] + sgn * 0.026, mc[2]),
            (mc[0] + 0.052, mc[1], mc[2]),
        ]
        _add_swept_tube(m, lid_pts, [(0.0040, 0.0040)] * len(lid_pts), mat_slot=0, n_seg=10)
    # Radial bronze eyelash sunbeams
    for ang_d in (-55, -28, 0, 28, 55):
        a = math.radians(ang_d)
        for sy in (-1.0, 1.0):
            _add_swept_tube(
                m,
                [(mc[0] + math.sin(a) * 0.026, mc[1] + sy * 0.026 * math.cos(a * 0.6), mc[2]),
                 (mc[0] + math.sin(a) * 0.038, mc[1] + sy * 0.040 * math.cos(a * 0.6), mc[2])],
                [(0.0024, 0.0024), (0.0010, 0.0010)], mat_slot=0, n_seg=6,
            )
    # Blown emerald-green glass reformation ampoule suspended in eye pupil + bronze stopper
    _add_lathe_y(
        m,
        [(-0.026, 0.002), (-0.014, 0.015), (0.004, 0.018), (0.018, 0.008), (0.026, 0.009)],
        n_seg=22, mat_slot=1, offset=mc,
    )
    _add_lathe_y(m, [(0.024, 0.010), (0.032, 0.007)], n_seg=16, mat_slot=0, offset=mc)
    _add_medallion_cord_and_bail(m, (mc[0], mc[1] + 0.042, mc[2]), mat_bail=0, mat_cord=2)
    props.append(_export_prop_glb(
        "pil_token_dalab_solar_eye_ampoule",
        m,
        [
            {"color": "#c89442", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted", "fabric": "metal.bronze"},
            {"color": "#1b9e62", "metallic": 0.06, "roughness": 0.10, "emissive": "#147848", "emissive_energy": 0.55, "relief": ""},
            {"color": "#ece8dc", "metallic": 0.00, "roughness": 0.52, "relief": "pleated_hakama", "fabric": "cloth.silk"},
        ],
        {
            "label": "Dalab Blown Emerald-Glass & Bronze Solar-Eye Reformation Ampoule Token",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "people": "dalab",
            "culture_label": "Dalab",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 5. pil_token_order_singing_gjar_pipe — Saffron-corded miniature twin bronze Singing Gjar wind-pipe badge
    m = gnat.NativePropMesh()
    mc = (0.012, -0.048, 0.012)
    # Basalt vug backing shield + twin asymmetric bronze harmonic wind-pipes
    m.add_box((mc[0], mc[1], mc[2] - 0.005), (0.034, 0.044, 0.004), mat_slot=2)
    for px, y_bot, y_top, r_p in ((mc[0] - 0.013, mc[1] - 0.048, mc[1] + 0.044, 0.0095), (mc[0] + 0.013, mc[1] - 0.038, mc[1] + 0.036, 0.0082)):
        _add_lathe_y(
            m,
            [(y_bot, r_p * 1.22), (y_bot + 0.010, r_p), (y_top - 0.010, r_p), (y_top, r_p * 1.18), (y_top + 0.003, r_p * 0.5)],
            n_seg=18, mat_slot=0, offset=(px, 0.0, mc[2] + 0.005),
        )
        # Acoustic labium window notch
        m.add_box((px, mc[1] - 0.012, mc[2] + 0.013), (r_p * 0.65, 0.006, 0.003), mat_slot=2)
    # Paktong binding straps across twin pipes
    for yb in (mc[1] - 0.024, mc[1] + 0.020):
        m.add_box((mc[0], yb, mc[2] + 0.005), (0.028, 0.0055, 0.012), mat_slot=1)
    _add_medallion_cord_and_bail(m, (mc[0], mc[1] + 0.046, mc[2]), mat_bail=1, mat_cord=3)
    props.append(_export_prop_glb(
        "pil_token_order_singing_gjar_pipe",
        m,
        [
            {"color": "#c68e42", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted", "fabric": "metal.bronze"},
            {"color": "#cfd6dc", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted", "fabric": "metal.paktong.brushed"},
            {"color": "#2c2e36", "metallic": 0.02, "roughness": 0.48, "relief": "salamander_scute", "fabric": "stone.basalt.polished"},
            {"color": "#e09a24", "metallic": 0.00, "roughness": 0.52, "relief": "pleated_hakama", "fabric": "cloth.silk"},
        ],
        {
            "label": "Order of Historians Saffron-Corded Twin Bronze Singing-Gjar Pipe Badge",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 6. pil_token_coyote_gods_road_paw — Turquoise-inlaid cast-bronze Coyote trickster paw-track token
    m = gnat.NativePropMesh()
    mc = (0.012, -0.050, 0.014)
    # Oval sand-cast bronze medallion disc with notched desert horizon rim
    _add_lathe_z(
        m,
        [(-0.006, 0.004), (-0.005, 0.046), (0.004, 0.048), (0.006, 0.042), (0.0065, 0.004)],
        n_seg=28, mat_slot=0, offset=mc, scale_xy=(0.88, 1.08), flute_amp=0.03, flute_freq=14,
    )
    # Turquoise-inlaid Coyote paw-track: central bilobed heel pad + 4 fanned claw-tipped toe pads!
    _add_ellipsoid(m, (mc[0], mc[1] - 0.014, mc[2] + 0.0065), (0.015, 0.012, 0.0045), mat_slot=1, n_seg=16, n_rings=8)
    for tx_o, ty_o in ((-0.019, 0.006), (-0.007, 0.017), (0.007, 0.017), (0.019, 0.006)):
        _add_ellipsoid(m, (mc[0] + tx_o, mc[1] + ty_o, mc[2] + 0.0065), (0.0058, 0.0082, 0.0042), mat_slot=1, n_seg=12, n_rings=8)
        # Tiny bronze claw tip above each toe
        _add_ellipsoid(m, (mc[0] + tx_o * 1.12, mc[1] + ty_o + 0.010, mc[2] + 0.0065), (0.0022, 0.0038, 0.0030), mat_slot=0, n_seg=8, n_rings=6)
    _add_medallion_cord_and_bail(m, (mc[0], mc[1] + 0.051, mc[2]), mat_bail=0, mat_cord=2)
    props.append(_export_prop_glb(
        "pil_token_coyote_gods_road_paw",
        m,
        [
            {"color": "#b47c38", "metallic": 0.90, "roughness": 0.28, "relief": "watered_fluted", "fabric": "metal.bronze.cast"},
            {"color": "#2cb8b2", "metallic": 0.04, "roughness": 0.16, "relief": "salamander_scute", "fabric": "rock.turquoise.vein"},
            {"color": "#9c4828", "metallic": 0.00, "roughness": 0.68, "relief": "pleated_hakama", "fabric": "leather.buckskin"},
        ],
        {
            "label": "Coyote Gods-Road Turquoise-Inlaid Cast-Bronze Trickster Paw Token",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "coyote",
            "culture_label": "Coyote Road-Runners",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 7. pil_token_iziz_civic_orb_tessera — Provisional Iziz: Imperial orange-enamel & bronze lararium orb tessera
    m = gnat.NativePropMesh()
    mc = (0.010, -0.050, 0.014)
    # Architectural Roman-Moebius bronze lararium aedicula tablet + pediment gable
    m.add_box(mc, (0.036, 0.044, 0.0055), mat_slot=0)
    for sx in (-0.030, 0.030):
        _add_lathe_y(m, [(-0.040, 0.0055), (0.036, 0.0050), (0.042, 0.0070)], n_seg=12, mat_slot=0, offset=(mc[0] + sx, mc[1], mc[2] + 0.004))
    # Pediment arch lintel
    _add_swept_tube(m, [(mc[0] - 0.038, mc[1] + 0.042, mc[2] + 0.004), (mc[0], mc[1] + 0.058, mc[2] + 0.004), (mc[0] + 0.038, mc[1] + 0.042, mc[2] + 0.004)], [(0.005, 0.005)] * 3, mat_slot=0, n_seg=8)
    # Raised Imperial Iziz orange-cloisonne enamel civic orb + bronze meridian bands
    _add_ellipsoid(m, (mc[0], mc[1] - 0.002, mc[2] + 0.008), (0.022, 0.022, 0.014), mat_slot=1, n_seg=20, n_rings=12)
    _add_ring_xz(m, (mc[0], mc[1] - 0.002, mc[2] + 0.008), 0.023, 0.0028, mat_slot=0, n_u=22, n_v=8, tilt_x=0.35)
    _add_ring_xz(m, (mc[0], mc[1] - 0.002, mc[2] + 0.008), 0.023, 0.0028, mat_slot=0, n_u=22, n_v=8, tilt_x=math.pi * 0.5)
    _add_medallion_cord_and_bail(m, (mc[0], mc[1] + 0.058, mc[2]), mat_bail=0, mat_cord=2)
    props.append(_export_prop_glb(
        "pil_token_iziz_civic_orb_tessera",
        m,
        [
            {"color": "#c8923e", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted", "fabric": "metal.bronze"},
            {"color": "#e85c18", "metallic": 0.06, "roughness": 0.14, "relief": "salamander_scute"},
            {"color": "#f0ece2", "metallic": 0.00, "roughness": 0.54, "relief": "pleated_hakama", "fabric": "cloth.silk"},
        ],
        {
            "label": "Iziz Provisional Civic Lararium Orange-Enamel & Bronze Orb Tessera",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "people": "iziz",
            "culture_label": "Iziz (Provisional Civic Cult)",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 8. pil_token_yuni_aquifer_well_drop — Provisional Yuni: hammered copper & cobalt-glass Deep Aquifer water-drop amulet
    m = gnat.NativePropMesh()
    mc = (0.012, -0.052, 0.014)
    # Parabolic Gaudi-Sahelian hammered copper arch frame & stepped wellhead ring
    arch_pts = [
        (mc[0] - 0.036, mc[1] - 0.038, mc[2]),
        (mc[0] - 0.038, mc[1] + 0.006, mc[2]),
        (mc[0] - 0.018, mc[1] + 0.044, mc[2]),
        (mc[0], mc[1] + 0.052, mc[2]),
        (mc[0] + 0.018, mc[1] + 0.044, mc[2]),
        (mc[0] + 0.038, mc[1] + 0.006, mc[2]),
        (mc[0] + 0.036, mc[1] - 0.038, mc[2]),
        (mc[0], mc[1] - 0.048, mc[2]),
        (mc[0] - 0.036, mc[1] - 0.038, mc[2]),
    ]
    _add_swept_tube(m, arch_pts, [(0.0055, 0.0050)] * len(arch_pts), mat_slot=0, n_seg=10, cap_ends=False)
    # Central luminous cobalt-glass Deep Aquifer teardrop cabochon
    _add_lathe_y(
        m,
        [(-0.028, 0.002), (-0.020, 0.018), (-0.004, 0.021), (0.016, 0.011), (0.032, 0.002)],
        n_seg=24, mat_slot=1, offset=mc, scale_xz=(1.0, 0.65),
    )
    _add_medallion_cord_and_bail(m, (mc[0], mc[1] + 0.052, mc[2]), mat_bail=0, mat_cord=2)
    props.append(_export_prop_glb(
        "pil_token_yuni_aquifer_well_drop",
        m,
        [
            {"color": "#cc6e3c", "metallic": 0.93, "roughness": 0.22, "relief": "watered_fluted", "fabric": "metal.copper.mantra"},
            {"color": "#1848b8", "metallic": 0.08, "roughness": 0.10, "emissive": "#10328c", "emissive_energy": 0.50, "relief": ""},
            {"color": "#243a72", "metallic": 0.00, "roughness": 0.58, "relief": "pleated_hakama", "fabric": "cloth.cotton.coarse"},
        ],
        {
            "label": "Yuni Provisional Hammered-Copper & Cobalt-Glass Deep-Aquifer Amulet",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "yuni",
            "culture_label": "Yuni (Provisional Deep Aquifer)",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 9. pil_token_beastrider_deeproot_fang — Provisional Beast Riders: carved hyper-mahogany & fossil-ivory raptor-fang totem
    m = gnat.NativePropMesh()
    mc = (0.010, -0.045, 0.014)
    # Curved fluted fossil-ivory raptor fang sweeping downward
    fang_pts = [
        (mc[0] - 0.014, mc[1] + 0.036, mc[2]),
        (mc[0] - 0.004, mc[1] + 0.010, mc[2] + 0.004),
        (mc[0] + 0.010, mc[1] - 0.022, mc[2] + 0.006),
        (mc[0] + 0.024, mc[1] - 0.052, mc[2] + 0.002),
        (mc[0] + 0.034, mc[1] - 0.074, mc[2] - 0.004),
    ]
    fang_r = [(0.016, 0.012), (0.015, 0.011), (0.012, 0.009), (0.007, 0.0055), (0.0018, 0.0015)]
    _add_swept_tube(m, fang_pts, fang_r, mat_slot=1, n_seg=18, flute_amp=0.06, flute_freq=8)
    # Intertwined carved hyper-mahogany Deep-Root crown mount clasping fang root + amber resin boss
    _add_lathe_y(m, [(0.012, 0.017), (0.028, 0.022), (0.044, 0.019), (0.050, 0.010)], n_seg=16, mat_slot=0, offset=(mc[0] - 0.010, mc[1], mc[2]), flute_amp=0.08, flute_freq=6)
    _add_ellipsoid(m, (mc[0] - 0.010, mc[1] + 0.028, mc[2] + 0.018), (0.008, 0.008, 0.006), mat_slot=3, n_seg=14, n_rings=8)
    _add_medallion_cord_and_bail(m, (mc[0] - 0.010, mc[1] + 0.048, mc[2]), mat_bail=0, mat_cord=2)
    props.append(_export_prop_glb(
        "pil_token_beastrider_deeproot_fang",
        m,
        [
            {"color": "#682418", "metallic": 0.00, "roughness": 0.34, "relief": "salamander_scute", "fabric": "wood.mahogany"},
            {"color": "#e8dcc2", "metallic": 0.00, "roughness": 0.26, "relief": "watered_fluted", "fabric": "bone.ivory"},
            {"color": "#583c24", "metallic": 0.00, "roughness": 0.72, "relief": "pleated_hakama", "fabric": "leather.buckskin"},
            {"color": "#dc881c", "metallic": 0.04, "roughness": 0.12, "emissive": "#9c5206", "emissive_energy": 0.35, "relief": ""},
        ],
        {
            "label": "Beast-Rider Provisional Hyper-Mahogany & Fossil-Ivory Deep-Root Fang Totem",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "people": "beast-rider",
            "culture_label": "Beast Riders (Provisional Deep-Root Shrine)",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 10. pil_token_hykkousoi_amphitriton_nacre — Provisional Hykkousoi: iridescent giant-tridacna nacre & bronze scallop
    m = gnat.NativePropMesh()
    mc = (0.012, -0.050, 0.014)
    # Radial 7-ribbed giant-tridacna nacre scallop fan
    for k in range(-3, 4):
        ang = k * 0.24 - math.pi * 0.5
        r_len = 0.054 - abs(k) * 0.0035
        lobe_pts = [
            (mc[0], mc[1] + 0.032, mc[2]),
            (mc[0] + math.cos(ang) * r_len * 0.55, mc[1] + 0.032 + math.sin(ang) * r_len * 0.55, mc[2] + 0.005),
            (mc[0] + math.cos(ang) * r_len, mc[1] + 0.032 + math.sin(ang) * r_len, mc[2] + 0.002),
        ]
        _add_swept_tube(m, lobe_pts, [(0.006, 0.004), (0.0095, 0.005), (0.011, 0.0035)], mat_slot=0, n_seg=12)
    # Verdigris-and-gilt marine bronze hinge & pearl boss at shell umbo
    _add_lathe_z(m, [(-0.006, 0.018), (0.006, 0.018), (0.008, 0.005)], n_seg=18, mat_slot=1, offset=(mc[0], mc[1] + 0.032, mc[2]))
    _add_ellipsoid(m, (mc[0], mc[1] + 0.012, mc[2] + 0.009), (0.008, 0.008, 0.007), mat_slot=2, n_seg=14, n_rings=10)
    _add_medallion_cord_and_bail(m, (mc[0], mc[1] + 0.048, mc[2]), mat_bail=1, mat_cord=3)
    props.append(_export_prop_glb(
        "pil_token_hykkousoi_amphitriton_nacre",
        m,
        [
            {"color": "#e8f2f2", "metallic": 0.18, "roughness": 0.16, "relief": "watered_fluted", "fabric": "shell.nacre.ys"},
            {"color": "#4c8874", "metallic": 0.80, "roughness": 0.30, "relief": "watered_fluted", "fabric": "metal.bronze.verdigris"},
            {"color": "#faf6ee", "metallic": 0.16, "roughness": 0.10, "relief": "", "fabric": "shell.nacre"},
            {"color": "#26586e", "metallic": 0.00, "roughness": 0.52, "relief": "pleated_hakama", "fabric": "cloth.silk"},
        ],
        {
            "label": "Hykkousoi Provisional Giant-Tridacna Nacre & Bronze Amphitriton Scallop",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "hykkousoi",
            "culture_label": "Hykkousoi League (Provisional Amphitriton Truce)",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # =========================================================================
    # B. PILGRIMAGE GEAR & GOURDS (10: #11-#20)
    # =========================================================================

    # 11. pil_passport_stamp_tablet — Hinged boxwood & ivory safe-conduct diptych w/ 5 colored wax shrine-stamp recesses
    m = gnat.NativePropMesh()
    # Brass central hinge barrel along Y + twin open boxwood leaves angled +-22 deg
    _add_lathe_y(m, [(-0.085, 0.0055), (0.095, 0.0055)], n_seg=14, mat_slot=2, offset=(0.0, 0.005, 0.012))
    for sgn, yaw in ((-1.0, 0.38), (1.0, -0.38)):
        lx = sgn * 0.046
        lz = 0.012 + 0.018
        _add_rot_panel(m, (lx, 0.005, lz), (0.086, 0.175, 0.009), yaw, mat_slot=0)
        _add_rot_panel(m, (lx, 0.005, lz + 0.004), (0.072, 0.155, 0.004), yaw, mat_slot=1)
    # 5 distinct colored wax shrine-stamp seals in recessed wells across the two leaves (0% English!)
    stamp_positions = [
        (-0.046, 0.048, 0.036, 3),  # Crimson Broken-Wheel wax
        (-0.046, -0.008, 0.036, 4), # Saffron Gjar wax
        (-0.046, -0.056, 0.036, 2), # Gold Solstice bull
        (0.046, 0.032, 0.036, 3),   # Crimson Circuit wax
        (0.046, -0.032, 0.036, 4),  # Saffron Sanctuary wax
    ]
    for sx, sy, sz, m_s in stamp_positions:
        _add_lathe_z(m, [(-0.002, 0.016), (0.004, 0.016), (0.006, 0.011), (0.007, 0.003)], n_seg=18, mat_slot=m_s, offset=(sx, sy, sz))
    props.append(_export_prop_glb(
        "pil_passport_stamp_tablet",
        m,
        [
            {"color": "#b88a4c", "metallic": 0.00, "roughness": 0.42, "relief": "salamander_scute", "fabric": "wood.carved"},
            {"color": "#efe6cf", "metallic": 0.00, "roughness": 0.32, "relief": "pleated_hakama", "fabric": "bone.ivory", "painter": _paint_nonlatin_vellum_folio},
            {"color": "#d4a43c", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted", "fabric": "metal.brass.burnished"},
            {"color": "#b4241c", "metallic": 0.02, "roughness": 0.24, "relief": "cuneiform_scale", "fabric": "wax.candle"},
            {"color": "#da881e", "metallic": 0.02, "roughness": 0.24, "relief": "cuneiform_scale", "fabric": "wax.candle"},
        ],
        {
            "label": "Hinged Boxwood & Ivory Pilgrim Safe-Conduct Passport Diptych (5 Shrine Stamps)",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "xanadu",
            "culture_label": "Pan-Continental Pilgrimage",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 12. pil_khata_silk_prayer_scarf — Draped ivory-and-gold ceremonial silk khata offering scarf
    m = gnat.NativePropMesh()
    # Graceful U-draped pleated ivory silk scarf over the left palm/wrist with hanging ends
    khata_spine = [
        (-0.048, -0.275, 0.042),
        (-0.046, -0.180, 0.036),
        (-0.040, -0.075, 0.026),
        (-0.024, 0.012, 0.012),
        (0.000, 0.032, 0.000),
        (0.026, 0.012, -0.012),
        (0.042, -0.075, -0.024),
        (0.048, -0.180, -0.032),
        (0.050, -0.275, -0.038),
    ]
    khata_hw = [0.058, 0.054, 0.048, 0.042, 0.040, 0.042, 0.048, 0.054, 0.058]
    _add_draped_cloth_strip(m, khata_spine, khata_hw, thick=0.006, mat_slot=0, pleat_amp=0.0032, pleat_freq=6)
    # Woven gold brocade end-bands & silk fringe tassels at both scarf ends
    for ex, ez in ((-0.048, 0.042), (0.050, -0.038)):
        m.add_box((ex, -0.245, ez), (0.006, 0.018, 0.056), mat_slot=1)
        for fk in range(-3, 4):
            fz = ez + fk * 0.014
            _add_swept_tube(m, [(ex, -0.272, fz), (ex, -0.318, fz + 0.004)], [(0.0022, 0.0022), (0.0014, 0.0014)], mat_slot=1, n_seg=6)
    props.append(_export_prop_glb(
        "pil_khata_silk_prayer_scarf",
        m,
        [
            {"color": "#f6f2e6", "metallic": 0.02, "roughness": 0.38, "relief": "pleated_hakama", "fabric": "cloth.silk"},
            {"color": "#e4b844", "metallic": 0.86, "roughness": 0.24, "relief": "watered_fluted", "fabric": "cloth.silk.golden_cable"},
        ],
        {
            "label": "Ceremonial Ivory-and-Gold Silk Khata Offering Scarf",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "xanadu",
            "culture_label": "Xanadu & Highrift Pilgrimage",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 13. pil_prayer_scarf_bundle — Tied bundle of saffron, indigo, crimson & white silk prayer scarves
    m = gnat.NativePropMesh()
    # Four rolled & folded silk prayer scarves bundled side-by-side along Y
    scarf_offsets = [(-0.020, 0.018, 0), (0.020, 0.018, 1), (-0.018, -0.018, 2), (0.018, -0.018, 3)]
    for ox, oz, ms in scarf_offsets:
        pts_b = [
            (ox * 1.15, -0.155, oz * 1.15),
            (ox, -0.065, oz),
            (ox * 0.92, 0.0, oz * 0.92),
            (ox, 0.075, oz),
            (ox * 1.18, 0.165, oz * 1.18),
        ]
        _add_swept_tube(m, pts_b, [(0.024, 0.022), (0.022, 0.020), (0.019, 0.018), (0.022, 0.020), (0.025, 0.022)], mat_slot=ms, n_seg=16, flute_amp=0.07, flute_freq=6)
    # Braided gold-silk presentation tie & knot cinching the waist at y=0
    _add_helical_cord(m, lambda t: (math.cos(t * 20.0) * 0.040, -0.028 + 0.056 * t, math.sin(t * 20.0) * 0.040), 30, 0.0038, mat_slot=4, n_seg=8)
    _add_ellipsoid(m, (0.0, 0.0, 0.042), (0.012, 0.014, 0.010), mat_slot=4, n_seg=12, n_rings=8)
    props.append(_export_prop_glb(
        "pil_prayer_scarf_bundle",
        m,
        [
            {"color": "#e69c24", "metallic": 0.02, "roughness": 0.44, "relief": "pleated_hakama", "fabric": "cloth.silk"},
            {"color": "#20366c", "metallic": 0.02, "roughness": 0.46, "relief": "pleated_hakama", "fabric": "cloth.silk"},
            {"color": "#b42420", "metallic": 0.02, "roughness": 0.44, "relief": "pleated_hakama", "fabric": "cloth.silk"},
            {"color": "#f4efe2", "metallic": 0.02, "roughness": 0.42, "relief": "pleated_hakama", "fabric": "cloth.silk"},
            {"color": "#e0b23e", "metallic": 0.84, "roughness": 0.24, "relief": "watered_fluted", "fabric": "cloth.silk.golden_cable"},
        ],
        {
            "label": "Tied Bundle of Saffron, Indigo, Crimson & White Silk Prayer Scarves",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "people": "xanadu",
            "culture_label": "Xanadu Pilgrim Circuit",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 14. pil_butter_votive_lamp — Hammered gilt-copper chalice butter lamp w/ warm emissive flame
    m = gnat.NativePropMesh()
    # Turned lotus foot + waisted stem at grip (0,0,0) + flared hammered gilt-copper chalice bowl
    _add_lathe_y(
        m,
        [
            (-0.068, 0.004), (-0.065, 0.044), (-0.052, 0.038), (-0.036, 0.016),
            (0.0, 0.015), (0.024, 0.022), (0.038, 0.017), (0.056, 0.046),
            (0.088, 0.058), (0.094, 0.060), (0.094, 0.053), (0.068, 0.044),
        ],
        n_seg=28, mat_slot=0, flute_amp=0.04, flute_freq=12,
    )
    # Turquoise boss ring around stem knop
    _add_ring_xz(m, (0.0, 0.024, 0.0), 0.023, 0.0042, mat_slot=1, n_u=22, n_v=8)
    # Clarified golden yak-butter pool + cotton wick + sculpted warm emissive teardrop flame
    _add_lathe_y(m, [(0.074, 0.002), (0.080, 0.048), (0.082, 0.002)], n_seg=24, mat_slot=2)
    _add_lathe_y(m, [(0.080, 0.003), (0.096, 0.0022)], n_seg=10, mat_slot=1)
    _add_lathe_y(
        m,
        [(0.092, 0.002), (0.102, 0.011), (0.118, 0.0085), (0.136, 0.0035), (0.146, 0.0008)],
        n_seg=16, mat_slot=3,
    )
    props.append(_export_prop_glb(
        "pil_butter_votive_lamp",
        m,
        [
            {"color": "#da9838", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted", "fabric": "metal.copper.mantra"},
            {"color": "#28b4ac", "metallic": 0.04, "roughness": 0.18, "relief": "salamander_scute", "fabric": "rock.turquoise.vein"},
            {"color": "#e8ba42", "metallic": 0.02, "roughness": 0.14, "relief": "", "fabric": "wax.candle"},
            {"color": "#ffd268", "metallic": 0.00, "roughness": 0.08, "emissive": "#ff921c", "emissive_energy": 2.9, "relief": ""},
        ],
        {
            "label": "Hammered Gilt-Copper Chalice Butter Votive Lamp",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "people": "xanadu",
            "culture_label": "Pan-Shrine Votive",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 15. pil_woven_offering_basket — Lidded bamboo-and-reed pilgrim offering basket w/ lotus/fruit
    m = gnat.NativePropMesh()
    # Arched rattan bail handle centered on palm (0,0,0) with woven basket suspended below
    bail = [(-0.088, -0.058, 0.0), (-0.082, 0.002, 0.0), (0.0, 0.020, 0.0), (0.082, 0.002, 0.0), (0.088, -0.058, 0.0)]
    _add_swept_tube(m, bail, [(0.0085, 0.0085)] * len(bail), mat_slot=1, n_seg=12, flute_amp=0.12, flute_freq=4, twist_rad=12.0)
    # Flared woven bamboo-and-reed basket body (y = -0.185 .. -0.055)
    _add_lathe_y(
        m,
        [(-0.185, 0.004), (-0.182, 0.078), (-0.120, 0.096), (-0.058, 0.102), (-0.052, 0.108), (-0.052, 0.094), (-0.095, 0.082), (-0.100, 0.004)],
        n_seg=28, mat_slot=0, flute_amp=0.025, flute_freq=14,
    )
    # Half-resting stepped woven lid cocked to -Z side so offerings remain visible!
    _add_lathe_y(m, [(0.0, 0.068), (0.018, 0.048), (0.032, 0.014)], n_seg=20, mat_slot=1, offset=(0.0, -0.054, -0.042))
    # Sacred pink lotus buds & golden temple citrus/pomegranates nestled inside basket
    for fx_o, fz_o in ((-0.032, 0.024), (0.034, 0.022), (0.0, 0.046)):
        _add_ellipsoid(m, (fx_o, -0.052, fz_o), (0.024, 0.022, 0.024), mat_slot=3, n_seg=14, n_rings=8)
    for lx_o, lz_o in ((-0.020, -0.004), (0.022, -0.004)):
        _add_lathe_y(m, [(-0.012, 0.004), (0.0, 0.020), (0.024, 0.012), (0.036, 0.002)], n_seg=14, mat_slot=2, offset=(lx_o, -0.048, lz_o), flute_amp=0.14, flute_freq=8)
    props.append(_export_prop_glb(
        "pil_woven_offering_basket",
        m,
        [
            {"color": "#c89e52", "metallic": 0.00, "roughness": 0.66, "relief": "quilted_kazaghand", "fabric": "fibre.bamboo.lattice"},
            {"color": "#8e5c2c", "metallic": 0.00, "roughness": 0.58, "relief": "pleated_hakama", "fabric": "fibre.rattan"},
            {"color": "#e46c8c", "metallic": 0.00, "roughness": 0.42, "relief": "pleated_hakama"},
            {"color": "#e48c20", "metallic": 0.00, "roughness": 0.34, "relief": "salamander_scute"},
        ],
        {
            "label": "Lidded Woven Bamboo-and-Reed Pilgrim Offering Basket with Lotus & Fruit",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "xanadu",
            "culture_label": "Pan-Shrine Pilgrimage",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 16. pil_marigold_lotus_garland — Ring garland of saffron marigold & pink lotus blossoms
    m = gnat.NativePropMesh()
    # Draped floral loop suspended from palm (0,0,0) down to y = -0.26
    n_blossoms = 22
    loop_pts = []
    for i in range(n_blossoms + 1):
        a = TAU * (i / n_blossoms)
        px = 0.010 * math.sin(a * 2.0)
        py = -0.125 + 0.135 * math.cos(a)
        pz = 0.078 * math.sin(a)
        loop_pts.append((px, py, pz))
    _add_swept_tube(m, loop_pts, [(0.004, 0.004)] * len(loop_pts), mat_slot=3, n_seg=8, cap_ends=False)
    for i in range(n_blossoms):
        bx, by, bz = loop_pts[i]
        if i == n_blossoms // 2:
            # Large sacred pink lotus pendant at bottom apex
            _add_ellipsoid(m, (bx, by - 0.012, bz), (0.028, 0.024, 0.028), mat_slot=2, n_seg=16, n_rings=10, flute_amp=0.18, flute_freq=10)
        else:
            ms = 0 if (i % 3 != 0) else (2 if (i % 6 == 0) else 1)
            _add_ellipsoid(m, (bx, by, bz), (0.018, 0.016, 0.018), mat_slot=ms, n_seg=14, n_rings=8, flute_amp=0.16, flute_freq=9)
    props.append(_export_prop_glb(
        "pil_marigold_lotus_garland",
        m,
        [
            {"color": "#f08616", "metallic": 0.00, "roughness": 0.56, "relief": "quilted_kazaghand"},
            {"color": "#f4be22", "metallic": 0.00, "roughness": 0.54, "relief": "quilted_kazaghand"},
            {"color": "#e6688e", "metallic": 0.00, "roughness": 0.46, "relief": "pleated_hakama"},
            {"color": "#2f6e34", "metallic": 0.00, "roughness": 0.62, "relief": "pleated_hakama"},
        ],
        {
            "label": "Saffron Marigold & Pink Lotus Temple Garland",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "people": "jimjam",
            "culture_label": "Jimjam & Xanadu Shrine Offering",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 17. pil_lacquered_pilgrim_gourd — Crimson-and-gilt double-bulb Xanadu/Jimjam/Order pilgrim calabash w/ silk tassels
    m = gnat.NativePropMesh()
    # Double-bulb figure-8 calabash gripped at waist (y = 0.0)
    _add_lathe_y(
        m,
        [
            (-0.142, 0.004), (-0.138, 0.036), (-0.105, 0.064), (-0.055, 0.062),
            (-0.014, 0.026), (0.008, 0.022), (0.038, 0.044), (0.076, 0.042),
            (0.106, 0.016), (0.124, 0.018), (0.128, 0.014),
        ],
        n_seg=28, mat_slot=0,
    )
    # Gilt-bronze waist collar, foot ring, mouth ferrule & rosewood stopper
    for yc, rc in ((-0.136, 0.038), (0.0, 0.0245), (0.118, 0.0195)):
        _add_lathe_y(m, [(yc - 0.006, rc * 0.96), (yc, rc), (yc + 0.006, rc * 0.96)], n_seg=24, mat_slot=1)
    _add_lathe_y(m, [(0.126, 0.013), (0.146, 0.016), (0.156, 0.006)], n_seg=18, mat_slot=3)
    # Braided crimson-and-gold silk waist cord & hanging twin tassels
    _add_helical_cord(m, lambda t: (math.cos(t * 16.0) * 0.026, -0.012 + 0.024 * t, math.sin(t * 16.0) * 0.026), 24, 0.0032, mat_slot=2, n_seg=8)
    for sgn in (-1.0, 1.0):
        t_pts = [(0.026, 0.0, sgn * 0.010), (0.042, -0.048, sgn * 0.018), (0.046, -0.108, sgn * 0.022)]
        _add_swept_tube(m, t_pts, [(0.0032, 0.0032), (0.0040, 0.0040), (0.0085, 0.0085)], mat_slot=2, n_seg=8)
    props.append(_export_prop_glb(
        "pil_lacquered_pilgrim_gourd",
        m,
        [
            {"color": "#9c1c16", "metallic": 0.04, "roughness": 0.16, "relief": "salamander_scute", "fabric": "armor.lamellar.urushi"},
            {"color": "#e0b03e", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted", "fabric": "metal.gold"},
            {"color": "#d43824", "metallic": 0.02, "roughness": 0.48, "relief": "pleated_hakama", "fabric": "cloth.silk"},
            {"color": "#482218", "metallic": 0.00, "roughness": 0.36, "relief": "salamander_scute", "fabric": "wood.mahogany"},
        ],
        {
            "label": "Crimson-and-Gilt Double-Bulb Lacquered Pilgrim Calabash Gourd",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "xanadu",
            "culture_label": "Xanadu / Jimjam / Order Pilgrimage",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 18. pil_nacre_amphitriton_flask — Bronze-strapped iridescent nacre Ring-Sea pilgrim canteen
    m = gnat.NativePropMesh()
    fx = 0.018
    # Fluted lenticular iridescent nacre moon-canteen
    _add_lathe_y(
        m,
        [(-0.088, 0.004), (-0.084, 0.042), (-0.036, 0.074), (0.024, 0.072), (0.068, 0.036), (0.098, 0.018), (0.112, 0.020)],
        n_seg=28, mat_slot=0, offset=(fx, 0.0, 0.0), scale_xz=(1.0, 0.56), flute_amp=0.045, flute_freq=12,
    )
    # Bronze harness straps & 4 lug rings + coral-capped stopper
    _add_ring_xz(m, (fx, -0.006, 0.0), 0.074, 0.0055, mat_slot=1, n_u=28, n_v=8, tilt_x=math.pi * 0.5)
    _add_lathe_y(m, [(0.086, 0.021), (0.114, 0.022), (0.128, 0.014)], n_seg=18, mat_slot=1, offset=(fx, 0.0, 0.0))
    _add_ellipsoid(m, (fx, 0.132, 0.0), (0.012, 0.010, 0.012), mat_slot=2, n_seg=14, n_rings=8)
    _add_helical_cord(m, lambda t: (fx + math.cos(t * TAU) * 0.076, -0.006 + math.sin(t * TAU) * 0.076, 0.0), 28, 0.0038, mat_slot=3, n_seg=8)
    props.append(_export_prop_glb(
        "pil_nacre_amphitriton_flask",
        m,
        [
            {"color": "#e8f2f2", "metallic": 0.18, "roughness": 0.16, "relief": "watered_fluted", "fabric": "shell.nacre.ys"},
            {"color": "#588c78", "metallic": 0.84, "roughness": 0.28, "relief": "watered_fluted", "fabric": "metal.bronze.verdigris"},
            {"color": "#d64838", "metallic": 0.02, "roughness": 0.24, "relief": "salamander_scute"},
            {"color": "#b4925a", "metallic": 0.00, "roughness": 0.68, "relief": "pleated_hakama", "fabric": "fibre.rope.twist"},
        ],
        {
            "label": "Bronze-Strapped Iridescent Nacre Ring-Sea Amphitriton Pilgrim Flask",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "people": "hykkousoi",
            "culture_label": "League of Ys / Ring Sea",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 19. pil_carved_horn_sky_flask — Carved ibex/aurochs horn & turquoise sky-pilgrim flask
    m = gnat.NativePropMesh()
    # Crescent-curved dark ibex/aurochs drinking/water horn with annular ridges
    horn_pts = [
        (-0.042, -0.135, -0.036),
        (-0.018, -0.088, -0.012),
        (0.004, -0.028, 0.006),
        (0.012, 0.036, 0.010),
        (0.006, 0.098, 0.002),
        (-0.008, 0.136, -0.012),
    ]
    horn_r = [(0.004, 0.004), (0.016, 0.015), (0.028, 0.026), (0.036, 0.033), (0.042, 0.038), (0.044, 0.040)]
    _add_swept_tube(m, horn_pts, horn_r, mat_slot=0, n_seg=20, flute_amp=0.05, flute_freq=10)
    # Silver/paktong mouth collar studded with turquoise cabochons + carved bone plug
    _add_swept_tube(m, [(0.002, 0.112, -0.003), (-0.010, 0.140, -0.014)], [(0.045, 0.041), (0.046, 0.042)], mat_slot=1, n_seg=20)
    _add_swept_tube(m, [(-0.008, 0.136, -0.012), (-0.016, 0.160, -0.020)], [(0.036, 0.034), (0.018, 0.018)], mat_slot=3, n_seg=16)
    for k in range(6):
        ang = k * TAU / 6.0
        _add_ellipsoid(m, (-0.004 + math.cos(ang) * 0.045, 0.126, -0.008 + math.sin(ang) * 0.042), (0.006, 0.006, 0.006), mat_slot=2, n_seg=10, n_rings=6)
    props.append(_export_prop_glb(
        "pil_carved_horn_sky_flask",
        m,
        [
            {"color": "#2c2420", "metallic": 0.02, "roughness": 0.34, "relief": "watered_fluted", "fabric": "bone.horn"},
            {"color": "#cfd6dc", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted", "fabric": "metal.paktong.brushed"},
            {"color": "#28b8b0", "metallic": 0.04, "roughness": 0.16, "relief": "salamander_scute", "fabric": "rock.turquoise.vein"},
            {"color": "#e8dec4", "metallic": 0.00, "roughness": 0.32, "relief": "salamander_scute", "fabric": "bone.ivory"},
        ],
        {
            "label": "Carved Ibex-Horn & Turquoise Sky-Pilgrim Flask",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "northern_pass_caravaneers",
            "culture_label": "Skywatch & High-Pass Pilgrims",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 20. pil_cohort_warden_tally_baton — Brass-ferruled cedar shrine-warden pilgrim-cohort counting staff w/ sliding rings
    m = gnat.NativePropMesh()
    # Polished red-cedar staff/baton (y = -0.64 .. +0.78) with brass butt-shoe & octagonal brass finial
    _add_lathe_y(
        m,
        [(-0.64, 0.006), (-0.60, 0.018), (-0.52, 0.016), (0.48, 0.017), (0.68, 0.018), (0.72, 0.024)],
        n_seg=20, mat_slot=0,
    )
    _add_lathe_y(m, [(-0.645, 0.005), (-0.62, 0.019), (-0.52, 0.018)], n_seg=20, mat_slot=1)
    _add_lathe_y(m, [(0.68, 0.020), (0.73, 0.028), (0.78, 0.022), (0.81, 0.006)], n_seg=8, mat_slot=1)
    # Corded grip wrap at (0,0,0)
    _add_helical_cord(m, lambda t: (math.cos(t * 28.0) * 0.0185, -0.11 + 0.22 * t, math.sin(t * 28.0) * 0.0185), 34, 0.0032, mat_slot=3, n_seg=8)
    # Parallel brass tally-rail along +Z side of upper shaft (y = 0.22 .. 0.64) + 7 sliding cohort-counting rings!
    _add_swept_tube(
        m,
        [(0.0, 0.22, 0.017), (0.0, 0.24, 0.036), (0.0, 0.62, 0.036), (0.0, 0.64, 0.017)],
        [(0.004, 0.004)] * 4, mat_slot=1, n_seg=10,
    )
    for k, ry in enumerate((0.27, 0.31, 0.35, 0.45, 0.49, 0.54, 0.58)):
        _add_ring_xz(m, (0.0, ry, 0.036), 0.012, 0.0036, mat_slot=(1 if k < 4 else 2), n_u=16, n_v=8)
    props.append(_export_prop_glb(
        "pil_cohort_warden_tally_baton",
        m,
        [
            {"color": "#7a3622", "metallic": 0.00, "roughness": 0.36, "relief": "watered_fluted", "fabric": "wood.cedar.moorish"},
            {"color": "#d8a83e", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted", "fabric": "metal.brass.burnished"},
            {"color": "#cc6e3a", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted", "fabric": "metal.copper.mantra"},
            {"color": "#223458", "metallic": 0.00, "roughness": 0.56, "relief": "pleated_hakama", "fabric": "cloth.silk"},
        ],
        {
            "label": "Brass-Ferruled Cedar Shrine-Warden Pilgrim-Cohort Tally Baton",
            "hand": "R",
            "kind": "staff",
            "grip": "fist",
            "blade": [0.58, 0.81],
            "people": "eternian",
            "culture_label": "Eternian & Shrine Cohort Wardens",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # =========================================================================
    # C. DIPLOMACY & LEGATION PROPS (9: #21-#29)
    # =========================================================================

    # 21. dip_lead_stamped_pouch — Oiled crimson leather diplomatic satchel w/ heavy stamped lead bull on cord
    m = gnat.NativePropMesh()
    # Leather carry handle centered at palm (0,0,0) + gusseted crimson cuir-bouilli dispatch satchel below
    h_pts = [(-0.068, -0.032, 0.0), (-0.064, 0.014, 0.0), (0.0, 0.024, 0.0), (0.064, 0.014, 0.0), (0.068, -0.032, 0.0)]
    _add_swept_tube(m, h_pts, [(0.008, 0.006)] * len(h_pts), mat_slot=0, n_seg=10)
    # Main satchel body (y = -0.235 .. -0.035) + arched storm flap + brass corner straps & twin buckles
    m.add_box((0.0, -0.135, 0.0), (0.138, 0.098, 0.056), mat_slot=0, bevel=0.012)
    m.add_box((0.0, -0.088, 0.034), (0.134, 0.056, 0.028), mat_slot=0, bevel=0.010)
    for sx in (-0.075, 0.075):
        m.add_box((sx, -0.132, 0.058), (0.014, 0.082, 0.006), mat_slot=2)
        m.add_box((sx, -0.155, 0.063), (0.019, 0.016, 0.006), mat_slot=2)
    # Braided security cord + heavy stamped grey lead diplomatic bull seal hanging on +Z front!
    _add_swept_tube(m, [(0.0, -0.115, 0.060), (0.0, -0.165, 0.068)], [(0.004, 0.004), (0.004, 0.004)], mat_slot=3, n_seg=8)
    _add_lathe_z(m, [(-0.008, 0.030), (0.008, 0.030), (0.011, 0.022), (0.012, 0.005)], n_seg=22, mat_slot=1, offset=(0.0, -0.182, 0.068), flute_amp=0.04, flute_freq=8)
    props.append(_export_prop_glb(
        "dip_lead_stamped_pouch",
        m,
        [
            {"color": "#7c1c1a", "metallic": 0.02, "roughness": 0.34, "relief": "salamander_scute", "fabric": "leather.cuir_bouilli"},
            {"color": "#6c727a", "metallic": 0.86, "roughness": 0.38, "relief": "cuneiform_scale", "fabric": "metal.pewter"},
            {"color": "#d6a63c", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted", "fabric": "metal.brass.burnished"},
            {"color": "#d8be7a", "metallic": 0.00, "roughness": 0.62, "relief": "pleated_hakama", "fabric": "fibre.rope.twist"},
        ],
        {
            "label": "Oiled Crimson-Leather Diplomatic Satchel with Stamped Lead Bull",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "iziz",
            "culture_label": "Tier-A Diplomatic Courier",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 22. dip_envoy_credentials_case — Cylindrical gilt-tooled leather & paktong envoy lettere-di-credenza tube
    m = gnat.NativePropMesh()
    # Gilt-tooled leather scroll cylinder (y = -0.165 .. +0.165) with paktong lotus caps
    _add_lathe_y(
        m,
        [(-0.155, 0.026), (0.155, 0.026)],
        n_seg=12, mat_slot=0, flute_amp=0.02, flute_freq=12,
    )
    for sgn in (-1.0, 1.0):
        _add_lathe_y(
            m,
            [(sgn * 0.132, 0.0275), (sgn * 0.162, 0.0285), (sgn * 0.178, 0.018), (sgn * 0.188, 0.005)],
            n_seg=20, mat_slot=1,
        )
    # Gilt-tooled collar rings & clasp rib + hanging amber-wax seal
    for yb in (-0.075, 0.0, 0.075):
        _add_lathe_y(m, [(yb - 0.008, 0.0272), (yb, 0.0285), (yb + 0.008, 0.0272)], n_seg=24, mat_slot=2)
    m.add_box((0.0, 0.0, 0.028), (0.005, 0.148, 0.004), mat_slot=1)
    _add_lathe_z(m, [(0.0, 0.017), (0.008, 0.016), (0.010, 0.004)], n_seg=18, mat_slot=3, offset=(0.0, 0.095, 0.032))
    props.append(_export_prop_glb(
        "dip_envoy_credentials_case",
        m,
        [
            {"color": "#6e1c24", "metallic": 0.04, "roughness": 0.30, "relief": "quilted_kazaghand", "fabric": "leather.cuir_bouilli", "painter": _paint_imperial_brocade},
            {"color": "#cfd6dc", "metallic": 0.95, "roughness": 0.20, "relief": "watered_fluted", "fabric": "metal.paktong.brushed"},
            {"color": "#e0b03e", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted", "fabric": "metal.gold"},
            {"color": "#c84418", "metallic": 0.02, "roughness": 0.22, "relief": "cuneiform_scale", "fabric": "wax.candle"},
        ],
        {
            "label": "Gilt-Tooled Leather & Paktong Envoy Lettere-di-Credenza Tube",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "people": "voth",
            "culture_label": "Legation Chancery",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 23. dip_inlaid_gift_casket — Mother-of-pearl & lapis pietra-dura presentation casket
    m = gnat.NativePropMesh()
    cx_c = 0.018
    # Ebony base & casket walls + lapis-and-nacre pietra-dura side panels + chamfered hipped lid + gilt feet/clasp
    m.add_box((cx_c, 0.038, 0.0), (0.098, 0.044, 0.068), mat_slot=0, bevel=0.006)
    m.add_box((cx_c, 0.038, 0.0), (0.088, 0.034, 0.071), mat_slot=1, bevel=0.003)
    m.add_box((cx_c, 0.038, 0.0), (0.101, 0.034, 0.058), mat_slot=1, bevel=0.003)
    # Stepped hipped presentation lid + mother-of-pearl crown cabochon & gilt finial
    m.add_box((cx_c, 0.088, 0.0), (0.102, 0.012, 0.072), mat_slot=0, bevel=0.005)
    m.add_box((cx_c, 0.104, 0.0), (0.076, 0.012, 0.052), mat_slot=1, bevel=0.004)
    _add_ellipsoid(m, (cx_c, 0.118, 0.0), (0.022, 0.010, 0.016), mat_slot=2, n_seg=16, n_rings=8)
    # Four gilt-bronze paw feet & front clasp
    for sx in (-0.084, 0.084):
        for sz in (-0.056, 0.056):
            _add_ellipsoid(m, (cx_c + sx, -0.010, sz), (0.012, 0.009, 0.012), mat_slot=3, n_seg=10, n_rings=6)
    m.add_box((cx_c, 0.072, 0.072), (0.018, 0.022, 0.006), mat_slot=3)
    props.append(_export_prop_glb(
        "dip_inlaid_gift_casket",
        m,
        [
            {"color": "#221816", "metallic": 0.02, "roughness": 0.24, "relief": "salamander_scute", "fabric": "wood.mahogany"},
            {"color": "#1c3c8e", "metallic": 0.06, "roughness": 0.14, "relief": "salamander_scute", "fabric": "stone.pietra-dura", "painter": _paint_pietra_dura_lapis},
            {"color": "#f4f0e8", "metallic": 0.18, "roughness": 0.12, "relief": "watered_fluted", "fabric": "shell.nacre"},
            {"color": "#e2b23e", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted", "fabric": "metal.gold"},
        ],
        {
            "label": "Mother-of-Pearl & Lapis Pietra-Dura Diplomatic Gift Casket",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "people": "yuni",
            "culture_label": "Court Tribute & Embassy Gift",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 24. dip_imperial_brocade_bolt — Rolled crimson-and-gold silk tribute brocade bolt w/ jade clasp
    m = gnat.NativePropMesh()
    # Heavy spiral-rolled bolt of crimson-and-gold brocade (y = -0.19 .. +0.19) on lacquered core rod
    _add_lathe_y(
        m,
        [(-0.190, 0.044), (-0.186, 0.048), (0.186, 0.048), (0.190, 0.044)],
        n_seg=28, mat_slot=0, scale_xz=(1.08, 0.92),
    )
    # Protruding lacquered cedar roller core & gilt end-knobs
    for sgn in (-1.0, 1.0):
        _add_lathe_y(
            m,
            [(sgn * 0.185, 0.016), (sgn * 0.215, 0.015), (sgn * 0.228, 0.022), (sgn * 0.238, 0.008)],
            n_seg=18, mat_slot=3,
        )
    # Ivory silk waist sash band + carved celadon/nephrite jade bi-ring & toggle clasp on +Z
    _add_lathe_y(m, [(-0.032, 0.050), (0.032, 0.050)], n_seg=28, mat_slot=1, scale_xz=(1.08, 0.92))
    _add_ring_xz(m, (0.0, 0.0, 0.048), 0.020, 0.0055, mat_slot=2, n_u=20, n_v=8, tilt_x=math.pi * 0.5)
    _add_swept_tube(m, [(-0.024, -0.012, 0.054), (0.024, 0.012, 0.054)], [(0.0045, 0.0045), (0.0045, 0.0045)], mat_slot=2, n_seg=10)
    props.append(_export_prop_glb(
        "dip_imperial_brocade_bolt",
        m,
        [
            {"color": "#a61c1c", "metallic": 0.14, "roughness": 0.32, "relief": "pleated_hakama", "fabric": "cloth.silk", "painter": _paint_imperial_brocade},
            {"color": "#f2ece0", "metallic": 0.02, "roughness": 0.42, "relief": "pleated_hakama", "fabric": "cloth.silk"},
            {"color": "#2e7858", "metallic": 0.06, "roughness": 0.16, "relief": "salamander_scute", "fabric": "stone.nephrite"},
            {"color": "#dfb03e", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted", "fabric": "metal.gold"},
        ],
        {
            "label": "Rolled Crimson-and-Gold Imperial Silk Brocade Bolt with Jade Clasp",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "xanadu",
            "culture_label": "Imperial Tribute Silk",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 25. dip_chancery_wax_stick_and_matrix — Stick of vermilion sealing wax paired w/ a heavy bronze signet matrix
    m = gnat.NativePropMesh()
    # Heavy turned bronze baluster signet matrix at x = -0.012
    _add_lathe_y(
        m,
        [(-0.052, 0.026), (-0.040, 0.028), (-0.032, 0.016), (0.010, 0.011), (0.055, 0.018), (0.078, 0.022), (0.092, 0.008)],
        n_seg=22, mat_slot=0, offset=(-0.012, 0.0, 0.0),
    )
    # Engraved die face at y = -0.055
    _add_lathe_y(m, [(-0.056, 0.024), (-0.052, 0.026)], n_seg=22, mat_slot=2, offset=(-0.012, 0.0, 0.0))
    # Paired chamfered square stick of glossy vermilion sealing wax at x = +0.018 + blackened wick tip
    m.add_box((0.018, 0.012, 0.008), (0.0095, 0.082, 0.0095), mat_slot=1, bevel=0.0025)
    _add_lathe_y(m, [(0.094, 0.0035), (0.108, 0.0018)], n_seg=10, mat_slot=3, offset=(0.018, 0.0, 0.008))
    # Braided gold chancery tie uniting matrix & wax stick in the palm grip
    _add_helical_cord(m, lambda t: (0.003 + math.cos(t * 18.0) * 0.028, -0.015 + 0.035 * t, 0.004 + math.sin(t * 18.0) * 0.018), 26, 0.0028, mat_slot=2, n_seg=8)
    props.append(_export_prop_glb(
        "dip_chancery_wax_stick_and_matrix",
        m,
        [
            {"color": "#c08a3e", "metallic": 0.92, "roughness": 0.24, "relief": "watered_fluted", "fabric": "metal.bronze.cast"},
            {"color": "#c82218", "metallic": 0.02, "roughness": 0.18, "relief": "cuneiform_scale", "fabric": "wax.candle"},
            {"color": "#e2b442", "metallic": 0.94, "roughness": 0.18, "relief": "watered_fluted", "fabric": "metal.gold"},
            {"color": "#26201e", "metallic": 0.00, "roughness": 0.80, "relief": "pleated_hakama"},
        ],
        {
            "label": "Vermilion Chancery Sealing-Wax Stick & Heavy Bronze Signet Matrix",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "people": "amber_seal",
            "culture_label": "Chancery & Treaty Notary",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 26. dip_witnessed_treaty_diptych — Open cedar-and-parchment two-column treaty folio w/ twin hanging wax & amber seals
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.115, 0.006), (0.125, 0.006)], n_seg=14, mat_slot=2, offset=(0.0, 0.010, 0.010))
    for sgn, yaw in ((-1.0, 0.34), (1.0, -0.34)):
        lx = sgn * 0.062
        lz = 0.010 + 0.022
        _add_rot_panel(m, (lx, 0.010, lz), (0.118, 0.235, 0.009), yaw, mat_slot=0)
        _add_rot_panel(m, (lx, 0.010, lz + 0.0045), (0.104, 0.212, 0.004), yaw, mat_slot=1)
    # Twin hanging braided cords at bottom margin carrying 1 vermilion chancery wax seal & 1 translucent honey-amber bull!
    for sx, m_seal in ((-0.038, 3), (0.038, 4)):
        _add_swept_tube(m, [(sx, -0.102, 0.028), (sx * 1.15, -0.168, 0.036)], [(0.0032, 0.0032), (0.0032, 0.0032)], mat_slot=2, n_seg=8)
        _add_lathe_z(m, [(-0.006, 0.024), (0.006, 0.024), (0.009, 0.016), (0.010, 0.004)], n_seg=20, mat_slot=m_seal, offset=(sx * 1.15, -0.186, 0.036))
    props.append(_export_prop_glb(
        "dip_witnessed_treaty_diptych",
        m,
        [
            {"color": "#743420", "metallic": 0.00, "roughness": 0.38, "relief": "salamander_scute", "fabric": "wood.cedar.moorish"},
            {"color": "#ede2c6", "metallic": 0.00, "roughness": 0.62, "relief": "pleated_hakama", "fabric": "paper.parchment", "painter": _paint_nonlatin_vellum_folio},
            {"color": "#dcb03e", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted", "fabric": "metal.gold"},
            {"color": "#be241a", "metallic": 0.02, "roughness": 0.22, "relief": "cuneiform_scale", "fabric": "wax.candle"},
            {"color": "#dc8c1c", "metallic": 0.04, "roughness": 0.12, "emissive": "#a45808", "emissive_energy": 0.45, "relief": ""},
        ],
        {
            "label": "Open Cedar-and-Parchment Witnessed Treaty Diptych with Wax & Amber Seals",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "historians",
            "culture_label": "Order-Witnessed / Amber-Seal Treaty",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 27. dip_herald_tabard_trumpet — Long silvered-brass legation herald's fanfare trumpet w/ embroidered banneret
    m = gnat.NativePropMesh()
    # Long silvered-brass fanfare trumpet (y = -0.18 .. +0.76) with brass knops & flared bell
    _add_lathe_y(
        m,
        [
            (-0.18, 0.013), (-0.16, 0.008), (-0.04, 0.010), (0.04, 0.011),
            (0.32, 0.012), (0.56, 0.018), (0.68, 0.038), (0.74, 0.072),
            (0.76, 0.088), (0.76, 0.078), (0.68, 0.032),
        ],
        n_seg=26, mat_slot=0,
    )
    for yk in (-0.05, 0.05, 0.30, 0.54):
        _add_lathe_y(m, [(yk - 0.012, 0.014), (yk, 0.020), (yk + 0.012, 0.014)], n_seg=22, mat_slot=1)
    # Hanging embroidered crimson-and-gold silk heraldic tabard banneret along +Z (`0% English`!)
    for z_ring in (0.16, 0.48):
        _add_ring_xz(m, (0.0, z_ring, 0.016), 0.010, 0.0028, mat_slot=1, n_u=14, n_v=6)
    m.add_box((0.0, 0.32, 0.135), (0.004, 0.185, 0.112), mat_slot=2, bevel=0.002)
    # Gold fringe trim along bottom edge (z = +0.25)
    m.add_box((0.0, 0.32, 0.250), (0.005, 0.185, 0.012), mat_slot=1, bevel=0.002)
    props.append(_export_prop_glb(
        "dip_herald_tabard_trumpet",
        m,
        [
            {"color": "#dce2e8", "metallic": 0.96, "roughness": 0.16, "relief": "watered_fluted", "fabric": "metal.paktong.brushed"},
            {"color": "#e2b23e", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted", "fabric": "metal.gold"},
            {"color": "#a81e1c", "metallic": 0.12, "roughness": 0.36, "relief": "pleated_hakama", "fabric": "cloth.silk", "painter": _paint_imperial_brocade},
        ],
        {
            "label": "Silvered-Brass Legation Herald Fanfare Trumpet & Brocade Banneret",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "people": "iziz",
            "culture_label": "Embassy Herald",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 28. dip_protecting_power_pennant — Brass-finial envoy truce lance flying a split saffron-and-white protecting-power pennant
    m = gnat.NativePropMesh()
    # Cedar envoy truce lance shaft (y = -0.82 .. +1.18) + brass butt-shoe + open brass truce olive/lotus finial (y = 1.18..1.36)
    _add_lathe_y(m, [(-0.82, 0.006), (-0.76, 0.017), (1.16, 0.016), (1.20, 0.022)], n_seg=18, mat_slot=0)
    _add_lathe_y(m, [(-0.825, 0.005), (-0.78, 0.018), (-0.70, 0.0175)], n_seg=18, mat_slot=1)
    # Openwork brass truce ring & lotus finial (non-lethal diplomatic standard!)
    _add_ring_xz(m, (0.0, 1.27, 0.0), 0.048, 0.0065, mat_slot=1, n_u=24, n_v=8, tilt_x=math.pi * 0.5)
    _add_lathe_y(m, [(1.20, 0.020), (1.27, 0.014), (1.36, 0.004)], n_seg=16, mat_slot=1)
    _add_helical_cord(m, lambda t: (math.cos(t * 26.0) * 0.018, -0.14 + 0.28 * t, math.sin(t * 26.0) * 0.018), 32, 0.0030, mat_slot=1, n_seg=8)
    # Waving split saffron-and-white protecting-power swallowtail pennant streaming +Z (y = 0.68 .. 1.14)
    for half_i, (y_lo, y_hi, ms) in enumerate([(0.91, 1.14, 2), (0.68, 0.91, 3)]):
        y_mid = 0.5 * (y_lo + y_hi)
        hh = 0.5 * (y_hi - y_lo)
        pen_spine = [
            (0.0, y_mid, 0.018),
            (0.012, y_mid, 0.16),
            (-0.010, y_mid, 0.32),
            (0.014, y_mid + (0.022 if half_i == 0 else -0.022), 0.48),
        ]
        _add_draped_cloth_strip(m, pen_spine, [hh, hh * 0.95, hh * 0.78, hh * 0.42], thick=0.005, mat_slot=ms, pleat_amp=0.002, pleat_freq=3)
    props.append(_export_prop_glb(
        "dip_protecting_power_pennant",
        m,
        [
            {"color": "#6e3820", "metallic": 0.00, "roughness": 0.38, "relief": "watered_fluted", "fabric": "wood.cedar.moorish"},
            {"color": "#ddb040", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted", "fabric": "metal.brass.burnished"},
            {"color": "#ea981e", "metallic": 0.02, "roughness": 0.46, "relief": "pleated_hakama", "fabric": "cloth.silk"},
            {"color": "#f4f0e6", "metallic": 0.02, "roughness": 0.46, "relief": "pleated_hakama", "fabric": "cloth.silk"},
        ],
        {
            "label": "Brass-Finial Envoy Truce Lance with Split Saffron-and-White Protecting-Power Pennant",
            "hand": "R",
            "kind": "spear",
            "grip": "fist",
            "support": [0.0, -0.34, 0.0, 0.0, 0.34, 0.0],
            "blade": [1.18, 1.36],
            "people": "historians",
            "culture_label": "Tier-C Caretaker & Truce Envoy",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # 29. dip_hostage_ward_signet_ring — Velvet-lined bronze presentation dish holding a royal hostage-ward signet ring & ivory tally
    m = gnat.NativePropMesh()
    dx = 0.016
    # Chased bronze presentation tazza/dish + deep royal-purple cut-velvet cushion liner
    _add_lathe_y(
        m,
        [(-0.028, 0.004), (-0.026, 0.044), (-0.014, 0.022), (0.0, 0.026), (0.016, 0.082), (0.026, 0.092), (0.026, 0.082), (0.012, 0.072), (0.010, 0.004)],
        n_seg=28, mat_slot=0, offset=(dx, 0.0, 0.0), flute_amp=0.03, flute_freq=14,
    )
    _add_ellipsoid(m, (dx, 0.018, 0.0), (0.068, 0.012, 0.068), mat_slot=1, n_seg=22, n_rings=10)
    # Upright oversized gold-and-garnet royal hostage-ward signet ring + cabochon bezel
    _add_ring_xz(m, (dx - 0.016, 0.042, 0.006), 0.020, 0.0052, mat_slot=2, n_u=24, n_v=10, tilt_x=math.pi * 0.5)
    _add_ellipsoid(m, (dx - 0.016, 0.064, 0.006), (0.011, 0.007, 0.009), mat_slot=3, n_seg=14, n_rings=8)
    # Notched ivory fosterage/collateral tally resting beside signet ring
    m.add_box((dx + 0.024, 0.030, -0.004), (0.012, 0.005, 0.046), mat_slot=4, bevel=0.002)
    for zn in (-0.028, -0.010, 0.008, 0.026):
        m.add_box((dx + 0.036, 0.031, zn), (0.003, 0.006, 0.004), mat_slot=2)
    props.append(_export_prop_glb(
        "dip_hostage_ward_signet_ring",
        m,
        [
            {"color": "#bd883e", "metallic": 0.92, "roughness": 0.24, "relief": "watered_fluted", "fabric": "metal.bronze"},
            {"color": "#58163a", "metallic": 0.00, "roughness": 0.78, "relief": "quilted_kazaghand", "fabric": "cloth.velvet.cut"},
            {"color": "#eab83e", "metallic": 0.96, "roughness": 0.16, "relief": "watered_fluted", "fabric": "metal.gold"},
            {"color": "#9e1422", "metallic": 0.08, "roughness": 0.10, "emissive": "#680812", "emissive_energy": 0.40, "relief": ""},
            {"color": "#efe4ca", "metallic": 0.00, "roughness": 0.28, "relief": "salamander_scute", "fabric": "bone.ivory"},
        ],
        {
            "label": "Velvet-Lined Bronze Dish with Royal Hostage-Ward Signet Ring & Ivory Tally",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "people": "voth",
            "culture_label": "Royal Ward & Treaty Collateral",
            "subset": "Pilgrimage & Diplomacy",
        },
    ))

    # =========================================================================
    # D. PILGRIM & FEAST EDIBLES (5: #30-#34 — `Bite_0..2` / `Sip_0..2`)
    # =========================================================================

    # 30. Bite_PilgrimBarleyTsampaBall — Wooden bowl holding 3 kneaded roasted-barley tsampa & butter balls
    m = gnat.NativePropMesh()
    bx_off = 0.014
    _add_lathe_y(
        m,
        [
            (-0.026, 0.004), (-0.024, 0.038), (-0.012, 0.056), (0.016, 0.068),
            (0.028, 0.070), (0.028, 0.062), (0.004, 0.050), (-0.006, 0.004),
        ],
        n_seg=26, mat_slot=0, offset=(bx_off, 0.0, 0.0),
    )
    _add_ring_xz(m, (bx_off, 0.026, 0.0), 0.067, 0.0032, mat_slot=1, n_u=24, n_v=6)

    tsampa_stages = []
    for st_i, (st_nm, ox_t, oz_t) in enumerate([
        ("Bite_0", 0.0, 0.026),
        ("Bite_1", -0.022, -0.014),
        ("Bite_2", 0.024, -0.014),
    ]):
        bm = gnat.NativePropMesh()
        _add_ellipsoid(bm, (0.0, 0.0, 0.0), (0.022, 0.019, 0.021), mat_slot=2, n_seg=16, n_rings=10, flute_amp=0.08, flute_freq=4)
        _add_ellipsoid(bm, (0.0, 0.015, 0.0), (0.012, 0.005, 0.012), mat_slot=3, n_seg=12, n_rings=6)
        tsampa_stages.append((st_nm, bm, (bx_off + ox_t, 0.022, oz_t), {"stage": st_i, "edible": "food"}))

    props.append(_export_prop_glb(
        "Bite_PilgrimBarleyTsampaBall",
        m,
        [
            {"color": "#6c2c1c", "metallic": 0.02, "roughness": 0.30, "relief": "salamander_scute", "fabric": "wood.carved.reddish"},
            {"color": "#cfd6dc", "metallic": 0.92, "roughness": 0.22, "relief": "watered_fluted", "fabric": "metal.paktong.brushed"},
            {"color": "#b89668", "metallic": 0.00, "roughness": 0.76, "relief": "salamander_scute"},
            {"color": "#e8be4c", "metallic": 0.02, "roughness": 0.26, "relief": ""},
        ],
        {
            "label": "Pilgrim Wooden Phob Bowl with Roasted-Barley Tsampa & Butter Balls",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "point": [bx_off, 0.040, 0.026],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "xanadu",
            "culture_label": "Xanadu & Highrift Pilgrim Ration",
            "subset": "Pilgrimage & Diplomacy",
        },
        stage_nodes=tsampa_stages,
        marker_nodes=[("Bite_Pos", (bx_off, 0.040, 0.026), {"socket": "Bite_Pos"})],
    ))

    # 31. Bite_PilgrimSaffronPrasadSweet — Lotus-leaf tray w/ 3 saffron-pistachio prasad temple sweets
    m = gnat.NativePropMesh()
    px_off = 0.014
    # Cupped fluted emerald lotus-leaf tray
    _add_lathe_y(
        m,
        [(-0.012, 0.004), (-0.008, 0.048), (0.010, 0.072), (0.016, 0.074), (0.012, 0.068), (-0.004, 0.004)],
        n_seg=24, mat_slot=0, offset=(px_off, 0.0, 0.0), flute_amp=0.06, flute_freq=10,
    )
    prasad_stages = []
    for st_i, (st_nm, ox_p, oz_p) in enumerate([
        ("Bite_0", 0.0, 0.028),
        ("Bite_1", -0.024, -0.016),
        ("Bite_2", 0.024, -0.016),
    ]):
        bm = gnat.NativePropMesh()
        _add_ellipsoid(bm, (0.0, 0.0, 0.0), (0.021, 0.017, 0.021), mat_slot=1, n_seg=16, n_rings=10, flute_amp=0.05, flute_freq=8)
        # Crushed green pistachio crown & silver vark fleck
        _add_ellipsoid(bm, (0.0, 0.015, 0.0), (0.009, 0.004, 0.009), mat_slot=2, n_seg=10, n_rings=6)
        bm.add_box((0.005, 0.016, 0.003), (0.004, 0.0015, 0.004), mat_slot=3)
        prasad_stages.append((st_nm, bm, (px_off + ox_p, 0.016, oz_p), {"stage": st_i, "edible": "food"}))

    props.append(_export_prop_glb(
        "Bite_PilgrimSaffronPrasadSweet",
        m,
        [
            {"color": "#2d6e36", "metallic": 0.00, "roughness": 0.48, "relief": "watered_fluted"},
            {"color": "#f0a21c", "metallic": 0.00, "roughness": 0.52, "relief": "quilted_kazaghand"},
            {"color": "#6ea838", "metallic": 0.00, "roughness": 0.60, "relief": "salamander_scute"},
            {"color": "#e8edf2", "metallic": 0.94, "roughness": 0.16, "relief": ""},
        ],
        {
            "label": "Lotus-Leaf Tray of Saffron-Pistachio Temple Prasad Sweets",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "point": [px_off, 0.032, 0.028],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "jimjam",
            "culture_label": "Shrine & Festival Offering",
            "subset": "Pilgrimage & Diplomacy",
        },
        stage_nodes=prasad_stages,
        marker_nodes=[("Bite_Pos", (px_off, 0.032, 0.028), {"socket": "Bite_Pos"})],
    ))

    # 32. Bite_JimjamDoubleDarkFastingCake — Banana-leaf wrapped sesame-and-jaggery eclipse fasting cake
    m = gnat.NativePropMesh()
    # Folded green banana-leaf wrapper boat with palm-fiber tie at rear
    m.add_box((0.0, -0.012, 0.0), (0.048, 0.005, 0.056), mat_slot=0)
    m.add_box((-0.046, 0.002, 0.0), (0.004, 0.014, 0.052), mat_slot=0)
    m.add_box((0.046, 0.002, 0.0), (0.004, 0.014, 0.052), mat_slot=0)
    m.add_box((0.0, 0.004, -0.052), (0.048, 0.016, 0.005), mat_slot=0)

    eclipse_stages = []
    for st_i, (st_nm, zc) in enumerate([
        ("Bite_0", 0.034),
        ("Bite_1", 0.002),
        ("Bite_2", -0.030),
    ]):
        bm = gnat.NativePropMesh()
        # Dense black-sesame & dark palm-jaggery cake slice + white-sesame eclipse crescent inlay
        bm.add_box((0.0, 0.012, zc), (0.038, 0.015, 0.014), mat_slot=1, bevel=0.003)
        _add_ring_xz(bm, (0.0, 0.028, zc), 0.012, 0.0028, mat_slot=2, n_u=14, n_v=6, arc_frac=0.65)
        eclipse_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))

    props.append(_export_prop_glb(
        "Bite_JimjamDoubleDarkFastingCake",
        m,
        [
            {"color": "#386e2c", "metallic": 0.00, "roughness": 0.44, "relief": "pleated_hakama"},
            {"color": "#281e1c", "metallic": 0.02, "roughness": 0.62, "relief": "salamander_scute"},
            {"color": "#ead8b0", "metallic": 0.00, "roughness": 0.58, "relief": "quilted_kazaghand"},
        ],
        {
            "label": "Banana-Leaf Wrapped Black-Sesame & Jaggery Double-Dark Fasting Cake",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "point": [0.0, 0.028, 0.038],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "jimjam",
            "culture_label": "Jimjam Double-Dark Vigil",
            "subset": "Pilgrimage & Diplomacy",
        },
        stage_nodes=eclipse_stages,
        marker_nodes=[("Bite_Pos", (0.0, 0.028, 0.038), {"socket": "Bite_Pos"})],
    ))

    # 33. Sip_AlphGhatHoneyMilkCup — Carved alabaster ghat libation cup filled w/ spiced honey-milk
    m = gnat.NativePropMesh()
    cx_cup = 0.018
    _add_lathe_y(
        m,
        [
            (-0.056, 0.004), (-0.054, 0.034), (-0.038, 0.024), (-0.010, 0.036),
            (0.038, 0.044), (0.068, 0.048), (0.072, 0.050), (0.072, 0.043),
            (0.018, 0.036), (0.012, 0.004),
        ],
        n_seg=28, mat_slot=0, offset=(cx_cup, 0.0, 0.0), flute_amp=0.04, flute_freq=12,
    )
    _add_lathe_y(m, [(0.066, 0.0505), (0.072, 0.051)], n_seg=28, mat_slot=1, offset=(cx_cup, 0.0, 0.0))

    milk_stages = []
    for si_k, (snm, sy_l, sr_l) in enumerate([
        ("Sip_0", 0.062, 0.043),
        ("Sip_1", 0.044, 0.039),
        ("Sip_2", 0.026, 0.035),
    ]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(sm_w, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.012)], n_seg=24, mat_slot=2)
        # Saffron thread accent floating on honey-milk meniscus
        sm_w.add_box((0.0, 0.0025, 0.0), (0.010, 0.001, 0.002), mat_slot=3)
        milk_stages.append((snm, sm_w, (cx_cup, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))

    props.append(_export_prop_glb(
        "Sip_AlphGhatHoneyMilkCup",
        m,
        [
            {"color": "#f2ece0", "metallic": 0.02, "roughness": 0.20, "relief": "watered_fluted", "fabric": "stone.alabaster"},
            {"color": "#e2b23e", "metallic": 0.94, "roughness": 0.20, "relief": "watered_fluted", "fabric": "metal.gold"},
            {"color": "#f6e6be", "metallic": 0.02, "roughness": 0.12, "relief": ""},
            {"color": "#d84818", "metallic": 0.00, "roughness": 0.40, "relief": ""},
        ],
        {
            "label": "Carved Alabaster Alph-Ghat Libation Cup of Spiced Honey-Milk",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "point": [cx_cup, 0.072, 0.044],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "xanadu",
            "culture_label": "Qiblai Alph-Ghat Libation",
            "subset": "Pilgrimage & Diplomacy",
        },
        stage_nodes=milk_stages,
        marker_nodes=[("Sip_Pos", (cx_cup, 0.072, 0.044), {"socket": "Sip_Pos"})],
    ))

    # 34. Bite_FestivalSesameFlatbread — Stamped ring-shaped truce-festival sesame flatbread
    m = gnat.NativePropMesh()
    # Folded linen bread-napkin cuff around the bottom grip arc so `m` always has clean base geometry
    m.add_box((0.0, -0.022, -0.012), (0.036, 0.024, 0.024), mat_slot=2, bevel=0.004)

    bread_stages = []
    # Divide the golden sesame bread ring (in YZ/XY vertical-tilted plane) into 3 progressive 120-deg arcs!
    ring_c = (0.010, 0.042, 0.022)
    ring_R = 0.068
    for st_i, (st_nm, a0, a1) in enumerate([
        ("Bite_0", -0.35, 1.74),
        ("Bite_1", 1.74, 3.84),
        ("Bite_2", 3.84, 5.93),
    ]):
        bm = gnat.NativePropMesh()
        arc_pts = []
        n_a = 12
        for k in range(n_a + 1):
            ang = a0 + (a1 - a0) * (k / n_a)
            arc_pts.append((ring_c[0], ring_c[1] + math.sin(ang) * ring_R, ring_c[2] + math.cos(ang) * ring_R))
        _add_swept_tube(bm, arc_pts, [(0.017, 0.021)] * len(arc_pts), mat_slot=0, n_seg=14, flute_amp=0.10, flute_freq=5, twist_rad=6.0)
        # Stamped sesame rosette bosses along bread arc
        mid_a = 0.5 * (a0 + a1)
        _add_ellipsoid(bm, (ring_c[0] + 0.016, ring_c[1] + math.sin(mid_a) * ring_R, ring_c[2] + math.cos(mid_a) * ring_R), (0.005, 0.012, 0.012), mat_slot=1, n_seg=10, n_rings=6)
        bread_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))

    props.append(_export_prop_glb(
        "Bite_FestivalSesameFlatbread",
        m,
        [
            {"color": "#cc8836", "metallic": 0.00, "roughness": 0.68, "relief": "salamander_scute"},
            {"color": "#ecd6a2", "metallic": 0.00, "roughness": 0.62, "relief": "quilted_kazaghand"},
            {"color": "#e8e0ce", "metallic": 0.00, "roughness": 0.72, "relief": "pleated_hakama", "fabric": "cloth.weave.twill"},
        ],
        {
            "label": "Stamped Ring-Shaped Truce-Festival Sesame Flatbread",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "point": [0.010, 0.095, 0.072],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "northern_pass_caravaneers",
            "culture_label": "Skywatch Moot & Truce Festival",
            "subset": "Pilgrimage & Diplomacy",
        },
        stage_nodes=bread_stages,
        marker_nodes=[("Bite_Pos", (0.010, 0.095, 0.072), {"socket": "Bite_Pos"})],
    ))

    return props


def main() -> None:
    t0 = time.perf_counter()
    print("=== Building 34 Wave #7 Pilgrimage & Diplomacy 1K PBR Hand Props & Edibles ===")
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
        "culture": "pilgrimage_diplomacy",
        "module": "pilgrimage_diplomacy_props",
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
    with open(MANIFEST_OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write(json.dumps(manifest, indent=1) + "\n")
    print(f"[OK] Built 34/34 props ({manifest['total_glb_mb']} MB) in {elapsed:.2f}s -> {MANIFEST_OUT}")


if __name__ == "__main__":
    main()
