#!/usr/bin/env python3
"""Godot-Native 1K PBR Hand Props & Edibles Builder for Wave #1:
  - Screamers of the Hexahedron (17 — STRICT 0% script/glyphs, skull + bloodwood-red dots,
    rusted Fort Kalor rebar/scrap + bright salvaged plastic mosaic prized as treasure)
  - Bandits & Fellgangs (`BF-01..BF-10`, 22)
  - Free-Company Mercenaries (`MC-01..MC-12`, 15)
(`godot/tools/godot_native_garments/bandits_screamers_mercs_props_native.py`)

Strict Isolation:
  - Writes ONLY `godot/tools/godot_native_garments/out/bandits_screamers_mercs_props_manifest.json`
    and `godot/data/characters/pieces/props/<id>.glb` for the owned Wave #1 props.
  - Touches ZERO shared files (`godot_native_props.json`, `godot_native_peoples.json`, etc.).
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
from PIL import Image

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
TOOLS_DIR = GODOT_DIR / "tools"
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_PROPS_DIR = GODOT_CHAR_DIR / "pieces" / "props"
MANIFEST_OUT = HERE / "out" / "bandits_screamers_mercs_props_manifest.json"

PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
LIBRARY_ROOT = REPO_ROOT / "core" / "materials" / "library"

for _p in (str(HERE), str(TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

from _trailside_pbr import _compute_lengyel_tangents, assert_glb_100pct_pbr  # noqa: E402

_PATTERN_CACHE: Dict[str, Optional[Dict[str, Any]]] = {}
_LIBRARY_CACHE: Dict[str, Optional[Dict[str, Any]]] = {}


class _GnatNamespace:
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
                    quad = np.array([[fc - u_ax - v_ax, fc + u_ax - v_ax], [fc - u_ax + v_ax, fc + u_ax + v_ax]], dtype=np.float32)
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
        s = hx.lstrip("#")
        return tuple((int(s[i:i + 2], 16) / 255.0) ** 2.2 for i in (0, 2, 4))  # type: ignore[return-value]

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
        return (1.0 - wy) * ((1.0 - wx) * arr[np.ix_(y0, x0)] + wx * arr[np.ix_(y0, x1)]) + wy * (
            (1.0 - wx) * arr[np.ix_(y1, x0)] + wx * arr[np.ix_(y1, x1)]
        )

    @staticmethod
    def _sobel_height_to_normal(hgt: np.ndarray, strength: float = 3.2) -> np.ndarray:
        hl, hr = np.roll(hgt, 1, axis=1), np.roll(hgt, -1, axis=1)
        hu, hd = np.roll(hgt, 1, axis=0), np.roll(hgt, -1, axis=0)
        dx = ((np.roll(hr, 1, axis=0) + 2.0 * hr + np.roll(hr, -1, axis=0)) - (np.roll(hl, 1, axis=0) + 2.0 * hl + np.roll(hl, -1, axis=0))) * (0.125 * strength)
        dy = ((np.roll(hd, 1, axis=1) + 2.0 * hd + np.roll(hd, -1, axis=1)) - (np.roll(hu, 1, axis=1) + 2.0 * hu + np.roll(hu, -1, axis=1))) * (0.125 * strength)
        n = np.dstack([-dx, -dy, np.ones_like(dx)])
        return n / np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-6)

    @staticmethod
    def _blend_rnm(n1: np.ndarray, n2: np.ndarray, weight: float = 0.65) -> np.ndarray:
        d = n2 * np.array([weight, weight, 1.0], dtype=np.float32)
        rx, ry = n1[..., 0] + d[..., 0], n1[..., 1] + d[..., 1]
        rz = n1[..., 2] * np.maximum(0.2, d[..., 2])
        inv = 1.0 / np.sqrt(rx * rx + ry * ry + rz * rz + 1e-8)
        return np.stack([rx * inv, ry * inv, rz * inv], axis=-1)

    @staticmethod
    def _procedural_relief(relief_kind: str, h: int, w: int, circ: float, length: float) -> Tuple[np.ndarray, np.ndarray, Optional[np.ndarray]]:
        v = (np.arange(h, dtype=np.float32)[:, None] + 0.5) / max(h, 1)
        u = (np.arange(w, dtype=np.float32)[None, :] + 0.5) / max(w, 1)
        TAU = 2.0 * math.pi
        if relief_kind == "salamander_scute":
            n_rows, n_cols = max(4, int(round(length / 0.036))), max(10, int(round(circ / 0.034)))
            rv = (v * n_rows) % 1.0
            cu = ((u * n_cols + 0.5 * (np.floor(v * n_rows) % 2.0)) % 1.0) - 0.5
            d = np.sqrt((cu * 1.35) ** 2 + ((rv - 0.35) * 1.1) ** 2)
            keel = np.exp(-((cu / 0.11) ** 2)) * (1.0 - np.clip(d * 1.6, 0.0, 1.0))
            rim = np.clip(1.0 - np.abs(d - 0.44) / 0.10, 0.0, 1.0)
            return np.clip(0.62 - 0.40 * np.clip(d * 1.4, 0.0, 1.0) + 0.25 * keel - 0.12 * rim, 0.0, 1.0), np.clip(1.0 - 0.36 * np.clip((d - 0.34) / 0.18, 0.0, 1.0), 0.50, 1.0), None
        if relief_kind == "quilted_kazaghand":
            nu, nv = max(8, int(round(circ / 0.048))), max(3, int(round(length / 0.048)))
            stitch = np.minimum(np.abs(((u * nu + v * nv) % 1.0) - 0.5) * 2.0, np.abs(((u * nu - v * nv) % 1.0) - 0.5) * 2.0)
            puff = np.clip(stitch ** 0.55, 0.0, 1.0)
            stud = np.clip(1.0 - np.hypot(((u * nu + v * nv) % 1.0) - 0.5, ((u * nu - v * nv) % 1.0) - 0.5) / 0.11, 0.0, 1.0)
            return np.clip(0.24 + 0.58 * puff + 0.28 * stud, 0.0, 1.0), np.clip(0.66 + 0.34 * puff, 0.55, 1.0), None
        if relief_kind == "pleated_hakama":
            saw = 1.0 - np.abs(((u * max(10, int(round(circ / 0.042)))) % 1.0) * 2.0 - 1.0)
            return np.clip(0.25 + 0.62 * saw, 0.0, 1.0), np.clip(0.68 + 0.32 * saw, 0.58, 1.0), None
        if relief_kind == "watered_fluted":
            fu = (u * max(12, int(round(circ / 0.022)))) % 1.0
            flute = np.abs(np.sin(math.pi * fu)) ** 0.75
            dam = 0.06 * np.sin(TAU * (u * 22.0 + 0.35 * np.sin(TAU * v * 9.0)) + TAU * v * 14.0)
            return np.clip(0.28 + 0.58 * flute + dam, 0.0, 1.0), np.clip(0.72 + 0.28 * flute, 0.62, 1.0), None
        drape = 0.025 * np.sin(TAU * u * 12.0) + 0.020 * np.sin(TAU * v * 8.0)
        return np.clip(0.50 + drape, 0.0, 1.0), np.full((h, w), 0.94, dtype=np.float32), None

    @staticmethod
    def compute_lengyel_tangents(pos: np.ndarray, nrm: np.ndarray, uv: np.ndarray, tris: np.ndarray) -> np.ndarray:
        return _compute_lengyel_tangents(pos, nrm, uv, tris.reshape(-1).astype(np.uint32))


class _LibNamespace:
    @staticmethod
    def _valid_img(p: Path) -> bool:
        return p.is_file() and p.stat().st_size > 1024

    @classmethod
    def lfs_load_library_pbr(cls, lib_id: str, size: int = 256) -> Optional[Dict[str, Any]]:
        key = f"{lib_id}@{size}"
        if key in _LIBRARY_CACHE:
            return _LIBRARY_CACHE[key]
        ldir = LIBRARY_ROOT / lib_id
        if not ldir.is_dir():
            _LIBRARY_CACHE[key] = None
            return None
        n_xyz = None
        for nfn in ("normal.jpg", "normal.png"):
            np_p = ldir / nfn
            if cls._valid_img(np_p):
                with Image.open(np_p) as im:
                    n_raw = np.asarray(im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
                n_xyz = n_raw * 2.0 - 1.0
                n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
                break
        rgh = None
        for rfn in ("roughness.png", "roughness.jpg"):
            rp_p = ldir / rfn
            if cls._valid_img(rp_p):
                with Image.open(rp_p) as im:
                    rgh = np.asarray(im.convert("L").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
                break
        res = {"normal_xyz": n_xyz, "roughness": rgh}
        _LIBRARY_CACHE[key] = res
        return res

    @classmethod
    def lfs_load_pattern_pbr(cls, rel_path: str, size: int = 256) -> Optional[Dict[str, Any]]:
        key = f"{rel_path}@{size}"
        if key in _PATTERN_CACHE:
            return _PATTERN_CACHE[key]
        pdir = PATTERNS_ROOT / rel_path
        if not pdir.is_dir():
            _PATTERN_CACHE[key] = None
            return None
        alb_p = pdir / "albedo.jpg"
        if not cls._valid_img(alb_p):
            alb_p = pdir / "albedo.png"
        if not cls._valid_img(alb_p):
            _PATTERN_CACHE[key] = None
            return None
        with Image.open(alb_p) as im:
            alb_srgb = np.asarray(im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(alb_srgb, 0.0, 1.0), 2.2)
        n_xyz = None
        for nfn in ("normal.jpg", "normal.png"):
            np_p = pdir / nfn
            if cls._valid_img(np_p):
                with Image.open(np_p) as im:
                    n_raw = np.asarray(im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
                n_xyz = n_raw * 2.0 - 1.0
                n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
                break
        if n_xyz is None:
            lum = 0.2126 * alb_srgb[..., 0] + 0.7152 * alb_srgb[..., 1] + 0.0722 * alb_srgb[..., 2]
            n_xyz = _GnatNamespace._sobel_height_to_normal(lum, 2.5)
        res = {"albedo_lin": alb_lin, "normal_xyz": n_xyz}
        _PATTERN_CACHE[key] = res
        return res


gnat = _GnatNamespace
lib = _LibNamespace


def _add_swept_tube(
    mesh: _GnatNamespace.NativePropMesh,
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
    R_n, C_n = len(pts_c), n_seg + 1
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
    mesh: _GnatNamespace.NativePropMesh,
    center_fn: Callable[[float], Tuple[float, float, float]],
    n_steps: int,
    r_cord: float,
    mat_slot: int,
    n_seg: int = 8,
) -> None:
    pts = [center_fn(i / float(max(n_steps - 1, 1))) for i in range(n_steps)]
    _add_swept_tube(mesh, pts, [(r_cord, r_cord)] * n_steps, mat_slot=mat_slot, n_seg=n_seg, flute_amp=0.14, flute_freq=3, twist_rad=18.0)


def _add_lathe_y(
    mesh: _GnatNamespace.NativePropMesh,
    profile_yr: Sequence[Tuple[float, float]],
    n_seg: int = 28,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale_xz: Tuple[float, float] = (1.0, 1.0),
    flute_amp: float = 0.0,
    flute_freq: int = 8,
) -> None:
    R_n, C_n = len(profile_yr), n_seg + 1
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
    mesh: _GnatNamespace.NativePropMesh,
    profile_zr: Sequence[Tuple[float, float]],
    n_seg: int = 28,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale_xy: Tuple[float, float] = (1.0, 1.0),
    flute_amp: float = 0.0,
    flute_freq: int = 8,
) -> None:
    R_n, C_n = len(profile_zr), n_seg + 1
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

EXPECTED_PROPS: List[str] = [
    # 1. Screamers (17)
    "msh_screamer_megaphone_maul",
    "msh_screamer_tuning_fork_man_catcher",
    "msh_screamer_whistling_staff_sling",
    "scr_kalor_skull_scrap_shield",
    "scr_weighted_capture_net",
    "scr_liana_lasso",
    "scr_ghostpipe_blowpipe",
    "scr_ghostpipe_dart_quiver",
    "scr_kalor_rebar_machete",
    "scr_kalor_scrap_spear",
    "scr_skull_pod_rattle",
    "scr_punji_stake_bundle",
    "scr_bloodwood_paint_gourd",
    "scr_millipede_goad",
    "Bite_ScreamerRoastMillipede",
    "Bite_ScreamerShadeManiocCake",
    "Sip_ScreamerKavaWarBeerGourd",
    # 2. Bandits & Fellgangs (22)
    "msh_bandit_camel_jezail",
    "msh_bandit_salvage_arbalest",
    "bdt_naphtha_fire_pot",
    "bdt_tin_skull_wax_pot",
    "clan_turned_bronze_disc",
    "qirba_waterskin",
    "msh_fell_lochaber_axe",
    "msh_fell_slate_targe",
    "msh_fell_icecutter_war_pick",
    "msh_fell_blakhed_cliff_crossbow",
    "fg_bellseed_starberry_bannock",
    "fg_wildcat_boast_aurochs_horn",
    "bdt_dry_fleet_rusted_cutlass",
    "bdt_brass_pass_token",
    "bdt_tally_firebrand_torch",
    "bdt_neck_ring_chain_flail",
    "bdt_skein_cutter_sickle",
    "bdt_ash_lung_breaker_pick",
    "bdt_inverted_mask_obsidian_knife",
    "bdt_warrant_signet",
    "Bite_BanditStolenHardtackJerky",
    "Bite_BanditRansomSaltCone",
    # 3. Mercenaries (15)
    "msh_caravan_packhook_partisane",
    "msh_izani_aidol_voltigeur_musket",
    "msh_dasri_jezail_musket",
    "ardent_bronze_horn",
    "msh_stalker_salvaged_hook_blade",
    "merc_jernknekt_pike",
    "merc_republic_rifled_musket",
    "merc_watch_riot_shield",
    "merc_yuni_long_rifle",
    "merc_company_charter_scroll",
    "merc_paybook_ledger",
    "merc_talent_purse",
    "Bite_MercHardtackSaltPork",
    "Sip_MercTeaBrickCanteen",
    "Sip_MercSpiritsFlask",
]


def _export_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
    stage_nodes: Optional[Sequence[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[Sequence[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    assert prop_id in EXPECTED_PROPS, f"Unexpected prop_id: {prop_id}"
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
        nrm_s = gnat._sobel_height_to_normal(hgt_s, float(sm.get("relief_strength", 2.8)))
        alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)

        lib_id = sm.get("library")
        if lib_id:
            lp = lib.lfs_load_library_pbr(str(lib_id), size=256)
            if lp is not None and lp.get("normal_xyz") is not None:
                lnrm = gnat._tile_sample_2d(lp["normal_xyz"], sh, W, 2.0, 2.0)
                nrm_s = gnat._blend_rnm(nrm_s, lnrm, 0.58)
            if lp is not None and lp.get("roughness") is not None:
                lrgh = gnat._tile_sample_2d(lp["roughness"], sh, W, 2.0, 2.0)
                rgh_arr = np.clip(0.65 * rgh + 0.35 * lrgh, 0.08, 0.94)
            else:
                rgh_arr = np.full((sh, W), rgh, dtype=np.float32)
        else:
            rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

        pat_rel = sm.get("pattern")
        if pat_rel:
            pat = lib.lfs_load_pattern_pbr(str(pat_rel), size=256)
            if pat is not None:
                rep_u = float(sm.get("pat_rep_u", 2.0))
                rep_v = float(sm.get("pat_rep_v", 1.5))
                palb = gnat._tile_sample_2d(pat["albedo_lin"], sh, W, rep_u, rep_v)
                pnrm = gnat._tile_sample_2d(pat["normal_xyz"], sh, W, rep_u, rep_v)
                mix_a = float(sm.get("pat_mix", 0.68))
                alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.72)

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

    if tassel_spec is not None:
        sock_xyz, l1_v, l2_v, m_t1, m_t2 = tassel_spec
        m1_i = len(gltf_meshes)
        gltf_meshes.append(_emit_mesh_obj(m_t1, "Tassel_0"))
        m2_i = len(gltf_meshes)
        gltf_meshes.append(_emit_mesh_obj(m_t2, "Tassel_0_tip"))
        n1_i = len(gltf_nodes)
        n2_i = n1_i + 1
        root_children.append(n1_i)
        gltf_nodes.append({
            "name": "Tassel_0",
            "mesh": m1_i,
            "translation": [round(float(x), 4) for x in sock_xyz],
            "children": [n2_i],
            "extras": {"l1": round(float(l1_v), 4), "l2": round(float(l2_v), 4)},
        })
        gltf_nodes.append({
            "name": "Tassel_0_tip",
            "mesh": m2_i,
            "translation": [0.0, 0.0, round(float(l1_v), 4)],
        })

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
        "asset": {"version": "2.0", "generator": "Krator Bandits/Screamers/Mercs 1K Prop Compiler v2"},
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
    n_u: int = 24,
    n_v: int = 8,
    tilt_x: float = 0.0,
    tilt_z: float = 0.0,
) -> None:
    cx, cy, cz = center
    ca_x, sa_x = math.cos(tilt_x), math.sin(tilt_x)
    ca_z, sa_z = math.cos(tilt_z), math.sin(tilt_z)
    pts: List[Tuple[float, float, float]] = []
    rads: List[Tuple[float, float]] = []
    for i in range(n_u + 1):
        ang = (2.0 * math.pi * i) / n_u
        lx, ly, lz = major_r * math.cos(ang), 0.0, major_r * math.sin(ang)
        y1 = ly * ca_x - lz * sa_x
        z1 = ly * sa_x + lz * ca_x
        x2 = lx * ca_z - y1 * sa_z
        y2 = lx * sa_z + y1 * ca_z
        pts.append((cx + x2, cy + y2, cz + z1))
        rads.append((minor_r, minor_r))
    _add_swept_tube(mesh, pts, rads, mat_slot=mat_slot, n_seg=n_v, cap_ends=False)


def _add_domed_round_shield(
    mesh: gnat.NativePropMesh,
    radius: float,
    depth: float,
    thickness: float,
    mat_front: int = 0,
    mat_rim: int = 1,
    mat_boss: int = 2,
    mat_back: int = 3,
    n_seg: int = 32,
) -> None:
    """Shield lying in XY plane, front facing +Z, palm grip at origin."""
    rings = 7
    for side in (0, 1):
        mat = mat_front if side == 0 else mat_back
        z_off = 0.022 if side == 0 else (0.022 - thickness)
        pts_g = np.zeros((rings + 1, n_seg + 1, 3), dtype=np.float32)
        uvs_g = np.zeros((rings + 1, n_seg + 1, 2), dtype=np.float32)
        uv2s_g = np.zeros((rings + 1, n_seg + 1, 2), dtype=np.float32)
        for ri in range(rings + 1):
            t = ri / rings
            rr = max(0.004, t * radius)
            zz = z_off + depth * (1.0 - t * t)
            for si in range(n_seg + 1):
                ang = (2.0 * math.pi * si) / n_seg
                pts_g[ri, si] = (rr * math.cos(ang), rr * math.sin(ang), zz)
                uvs_g[ri, si] = (0.5 + 0.48 * t * math.cos(ang), 0.5 + 0.48 * t * math.sin(ang))
                uv2s_g[ri, si] = (0.0, 2.0 * t - 1.0)
        mesh._append_grid(pts_g, uvs_g, mat, flip=(side == 1), uv2s=uv2s_g)

    rim_pts = [
        (radius * math.cos(2.0 * math.pi * i / n_seg), radius * math.sin(2.0 * math.pi * i / n_seg), 0.022 - thickness * 0.5)
        for i in range(n_seg + 1)
    ]
    _add_swept_tube(mesh, rim_pts, [(thickness * 0.65, thickness * 0.72)] * len(rim_pts), mat_slot=mat_rim, n_seg=10, cap_ends=False)

    boss_pts = [
        (0.0, 0.0, 0.022 + depth - 0.008),
        (0.0, 0.0, 0.022 + depth + 0.014),
        (0.0, 0.0, 0.022 + depth + 0.036),
        (0.0, 0.0, 0.022 + depth + 0.052),
        (0.0, 0.0, 0.022 + depth + 0.062),
    ]
    boss_r = [(0.088, 0.088), (0.078, 0.078), (0.058, 0.058), (0.028, 0.028), (0.005, 0.005)]
    _add_swept_tube(mesh, boss_pts, boss_r, mat_slot=mat_boss, n_seg=22, cap_ends=True)

    mesh.add_box((0.0, 0.0, -0.006), (0.014, 0.072, 0.012), mat_slot=mat_back)
    mesh.add_box((0.0, 0.066, 0.008), (0.016, 0.012, 0.018), mat_slot=mat_rim)
    mesh.add_box((0.0, -0.066, 0.008), (0.016, 0.012, 0.018), mat_slot=mat_rim)


def _add_trigger_rifle_base(
    mesh: gnat.NativePropMesh,
    barrel_len: float = 0.78,
    stock_drop: float = -0.058,
    curved_jezail: bool = False,
    mat_stock: int = 0,
    mat_barrel: int = 1,
    mat_mount: int = 2,
) -> None:
    """Trigger firearm (`grip: 'trigger'`): barrel along +Z, sights +Y, buttstock -Z."""
    if curved_jezail:
        stock_pts = [
            (0.0, stock_drop - 0.030, -0.38),
            (0.0, stock_drop + 0.005, -0.25),
            (0.0, -0.014, -0.11),
            (0.0, 0.006, 0.00),
            (0.0, 0.008, barrel_len * 0.68),
        ]
        stock_r = [(0.018, 0.058), (0.015, 0.036), (0.015, 0.026), (0.016, 0.024), (0.013, 0.015)]
    else:
        stock_pts = [
            (0.0, stock_drop, -0.37),
            (0.0, stock_drop * 0.65, -0.24),
            (0.0, -0.016, -0.10),
            (0.0, 0.005, 0.00),
            (0.0, 0.006, barrel_len * 0.58),
        ]
        stock_r = [(0.016, 0.052), (0.016, 0.042), (0.015, 0.028), (0.016, 0.024), (0.013, 0.016)]
    _add_swept_tube(mesh, stock_pts, stock_r, mat_slot=mat_stock, n_seg=12)
    # Lockplate, hammer & trigger guard around palm (0,0,0)
    mesh.add_box((0.016, 0.014, 0.045), (0.005, 0.020, 0.068), mat_slot=mat_mount)
    mesh.add_box((0.0, -0.024, 0.025), (0.010, 0.020, 0.042), mat_slot=mat_mount)
    _add_swept_tube(mesh, [(0.020, 0.018, 0.03), (0.022, 0.045, 0.042), (0.016, 0.036, 0.062)], [(0.004, 0.004)] * 3, mat_slot=mat_mount, n_seg=8)
    # Main barrel & ramrod along +Z
    _add_swept_tube(
        mesh,
        [(0.0, 0.022, -0.02), (0.0, 0.022, barrel_len * 0.5), (0.0, 0.022, barrel_len)],
        [(0.015, 0.015), (0.013, 0.013), (0.0125, 0.0125)],
        mat_slot=mat_barrel,
        n_seg=14,
    )
    _add_swept_tube(
        mesh,
        [(0.0, -0.004, 0.12), (0.0, -0.002, barrel_len - 0.03)],
        [(0.0045, 0.0045), (0.004, 0.004)],
        mat_slot=mat_mount,
        n_seg=8,
    )
    # Front/rear sights (+Y) & barrel bands
    mesh.add_box((0.0, 0.038, 0.12), (0.006, 0.006, 0.012), mat_slot=mat_mount)
    mesh.add_box((0.0, 0.037, barrel_len - 0.025), (0.004, 0.007, 0.008), mat_slot=mat_mount)
    for zb in (0.18, barrel_len * 0.52, barrel_len * 0.84):
        mesh.add_box((0.0, 0.014, zb), (0.017, 0.021, 0.012), mat_slot=mat_mount)


def build_screamer_props() -> List[Dict[str, Any]]:
    """Build 17 Screamer 1K PBR props (0% script/glyphs, skull + bloodwood dots, rust & plastic treasure)."""
    props: List[Dict[str, Any]] = []

    # 1. msh_screamer_megaphone_maul — Rusted salvage megaphone bell lashed as acoustic war-maul
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.28, 0.018), (-0.12, 0.016), (0.18, 0.017), (0.48, 0.020), (0.64, 0.024)], n_seg=18, mat_slot=0)
    # Rusted acoustic megaphone horn oriented horizontally (+Z mouth) with rebar counterweight (-Z)
    horn_pts = [(0.0, 0.56, -0.08), (0.0, 0.56, 0.02), (0.0, 0.56, 0.12), (0.0, 0.56, 0.22)]
    horn_r = [(0.028, 0.028), (0.042, 0.042), (0.078, 0.078), (0.118, 0.118)]
    _add_swept_tube(m, horn_pts, horn_r, mat_slot=1, n_seg=22)
    m.add_box((0.0, 0.56, -0.11), (0.038, 0.042, 0.055), mat_slot=1)
    # Bright salvaged blue/orange plastic zip-tie lashings & skull pommel
    for yc in (0.49, 0.56, 0.62):
        _add_ring_xz(m, (0.0, yc, 0.0), 0.030, 0.005, mat_slot=2, n_u=18, n_v=6)
    _add_helical_cord(m, lambda t: (math.cos(t * 24.0) * 0.018, -0.08 + 0.22 * t, math.sin(t * 24.0) * 0.018), 30, 0.0032, mat_slot=3, n_seg=8)
    _add_lathe_y(m, [(-0.33, 0.008), (-0.30, 0.032), (-0.27, 0.022)], n_seg=14, mat_slot=4)
    props.append(_export_prop_glb(
        "msh_screamer_megaphone_maul", m,
        [
            {"color": "#4c2c1c", "metallic": 0.00, "roughness": 0.62, "pattern": "screamers/dot-skull-hardwood", "pat_mix": 0.72},
            {"color": "#7a3b24", "metallic": 0.68, "roughness": 0.58, "library": "metal.rust.plate"},
            {"color": "#1d8ce0", "metallic": 0.04, "roughness": 0.24, "library": "plastic.moulded"},
            {"color": "#a8241c", "metallic": 0.00, "roughness": 0.54, "library": "bark.bloodwood"},
            {"color": "#e4dcc8", "metallic": 0.00, "roughness": 0.46, "library": "bone.skull"},
        ],
        {
            "label": "Screamer Hexahedron Megaphone War-Maul",
            "hand": "R", "kind": "mace", "grip": "fist",
            "support": [0.0, -0.10, 0.0, 0.0, 0.42, 0.0],
            "blade": [0.48, 0.76],
            "people": "screamers", "culture_label": "Screamers", "subset": "Hexahedron & Ruin Cult Arms",
        },
    ))

    # 2. msh_screamer_tuning_fork_man_catcher — Two-pronged resonant Fort Kalor conduit man-catcher polearm
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.62, 0.015), (-0.20, 0.016), (0.45, 0.017), (0.86, 0.022)], n_seg=16, mat_slot=0)
    for sgn in (-1.0, 1.0):
        prong = [
            (0.0, 0.86, 0.0),
            (sgn * 0.068, 0.94, 0.0),
            (sgn * 0.118, 1.08, 0.0),
            (sgn * 0.092, 1.21, 0.0),
            (sgn * 0.045, 1.25, 0.0),
        ]
        _add_swept_tube(m, prong, [(0.014, 0.014), (0.013, 0.013), (0.012, 0.012), (0.010, 0.010), (0.007, 0.007)], mat_slot=1, n_seg=12)
        # Inward spring-steel non-lethal capture barbs
        _add_swept_tube(m, [(sgn * 0.108, 1.10, 0.0), (sgn * 0.056, 1.06, 0.0)], [(0.005, 0.005), (0.002, 0.002)], mat_slot=2, n_seg=8)
    _add_helical_cord(m, lambda t: (math.cos(t * 28.0) * 0.023, 0.78 + 0.10 * t, math.sin(t * 28.0) * 0.023), 26, 0.004, mat_slot=3, n_seg=8)
    props.append(_export_prop_glb(
        "msh_screamer_tuning_fork_man_catcher", m,
        [
            {"color": "#58341e", "metallic": 0.00, "roughness": 0.60, "pattern": "screamers/dot-skull-hardwood", "pat_mix": 0.70},
            {"color": "#7c4328", "metallic": 0.72, "roughness": 0.50, "library": "metal.rail.rusted"},
            {"color": "#9098a0", "metallic": 0.86, "roughness": 0.34, "library": "metal.scrap"},
            {"color": "#f26a1b", "metallic": 0.02, "roughness": 0.26, "library": "plastic.moulded"},
        ],
        {
            "label": "Hexahedron Acoustic Tuning-Fork Man-Catcher",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.24, 0.0, 0.0, 0.56, 0.0],
            "blade": [0.87, 1.25],
            "people": "screamers", "culture_label": "Screamers", "subset": "Hexahedron & Ruin Cult Arms",
        },
    ))

    # 3. msh_screamer_whistling_staff_sling — Bored bamboo & perforated whistling gourd staff-sling
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.56, 0.015), (-0.15, 0.016), (0.35, 0.017), (0.85, 0.018), (1.08, 0.014)], n_seg=16, mat_slot=0)
    for yn in (-0.30, 0.05, 0.40, 0.75):
        _add_lathe_y(m, [(yn - 0.008, 0.019), (yn, 0.021), (yn + 0.008, 0.019)], n_seg=16, mat_slot=0)
    # Perforated acoustic whistling calabash gourd below sling tip
    _add_lathe_y(m, [(0.82, 0.018), (0.87, 0.058), (0.93, 0.052), (0.97, 0.020)], n_seg=20, mat_slot=1)
    # Curved release hook & liana sling pouch
    _add_swept_tube(m, [(0.0, 1.06, 0.0), (0.0, 1.13, 0.032), (0.0, 1.10, 0.058)], [(0.008, 0.008), (0.006, 0.006), (0.004, 0.004)], mat_slot=2, n_seg=10)
    _add_swept_tube(m, [(0.0, 0.98, 0.016), (0.0, 0.84, 0.068), (0.0, 1.06, 0.032)], [(0.004, 0.004), (0.016, 0.028), (0.004, 0.004)], mat_slot=3, n_seg=10)
    props.append(_export_prop_glb(
        "msh_screamer_whistling_staff_sling", m,
        [
            {"color": "#b49048", "metallic": 0.00, "roughness": 0.48, "library": "bark.bamboo.bored"},
            {"color": "#9c4e24", "metallic": 0.00, "roughness": 0.46, "pattern": "screamers/dot-skull-hardwood", "pat_mix": 0.65},
            {"color": "#7e4028", "metallic": 0.70, "roughness": 0.52, "library": "metal.rust.plate"},
            {"color": "#6c5234", "metallic": 0.00, "roughness": 0.72, "library": "fibre.rope.twist"},
        ],
        {
            "label": "Screamer Bored-Bamboo & Whistling Gourd Staff-Sling",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.22, 0.0, 0.0, 0.65, 0.0],
            "blade": [0.85, 1.13],
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Arms",
        },
    ))

    # 4. scr_kalor_skull_scrap_shield — Fort Kalor tread-plate, tyre rubber & bright plastic mosaic shield w/ skull boss
    m = gnat.NativePropMesh()
    _add_domed_round_shield(m, radius=0.32, depth=0.052, thickness=0.016, mat_front=0, mat_rim=1, mat_boss=2, mat_back=3, n_seg=30)
    # Bright salvaged plastic mosaic tiles & bloodwood dot studs around the bleached skull boss
    for k in range(8):
        ang = k * (math.pi / 4.0)
        px, py = 0.19 * math.cos(ang), 0.19 * math.sin(ang)
        m.add_box((px, py, 0.062), (0.032, 0.022, 0.006), mat_slot=4 if (k % 2 == 0) else 5)
    props.append(_export_prop_glb(
        "scr_kalor_skull_scrap_shield", m,
        [
            {"color": "#743c26", "metallic": 0.58, "roughness": 0.56, "pattern": "screamers/plastic-rust-mosaic", "pat_mix": 0.78},
            {"color": "#262628", "metallic": 0.02, "roughness": 0.78, "library": "rubber.tyre"},
            {"color": "#e8e0cc", "metallic": 0.00, "roughness": 0.44, "library": "bone.skull"},
            {"color": "#4e301e", "metallic": 0.00, "roughness": 0.64, "library": "wood.reclaimed"},
            {"color": "#1892e8", "metallic": 0.04, "roughness": 0.22, "library": "plastic.moulded"},
            {"color": "#b41e18", "metallic": 0.00, "roughness": 0.50, "library": "bark.bloodwood"},
        ],
        {
            "label": "Screamer Fort Kalor Tread-Plate, Plastic Mosaic & Skull-Boss Shield",
            "hand": "L", "kind": "shield", "grip": "fist",
            "shield_rot": [0.0, 0.0, 0.0],
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Arms",
        },
    ))

    # 5. scr_weighted_capture_net — Folded liana capture net w/ stone & scrap-bolt sinkers
    m = gnat.NativePropMesh()
    _add_ring_xz(m, (0.0, 0.01, 0.0), 0.062, 0.012, mat_slot=0, n_u=20, n_v=8, tilt_x=0.3)
    # Draped folded net bundle hanging down (-Y) & forward (+Z) with scrap hex-nut/stone weights
    for i in range(-2, 3):
        ang = i * 0.28
        spine = [
            (0.035 * math.sin(ang), 0.0, 0.015),
            (0.085 * math.sin(ang), -0.14, 0.045 + 0.02 * abs(i)),
            (0.115 * math.sin(ang), -0.32, 0.055 + 0.025 * abs(i)),
        ]
        _add_swept_tube(m, spine, [(0.014, 0.014), (0.024, 0.018), (0.018, 0.014)], mat_slot=0, n_seg=10)
        # Rusted bolt/stone sinker at each hem tip
        m.add_box((0.118 * math.sin(ang), -0.34, 0.058 + 0.025 * abs(i)), (0.016, 0.020, 0.016), mat_slot=1 if (i % 2 == 0) else 2)
    for yb, rz in ((-0.12, 0.045), (-0.24, 0.052)):
        _add_swept_tube(m, [(-0.10, yb, rz), (0.0, yb - 0.015, rz + 0.02), (0.10, yb, rz)], [(0.008, 0.008)] * 3, mat_slot=3, n_seg=8)
    props.append(_export_prop_glb(
        "scr_weighted_capture_net", m,
        [
            {"color": "#745c3a", "metallic": 0.00, "roughness": 0.76, "library": "fibre.net"},
            {"color": "#7c3c24", "metallic": 0.72, "roughness": 0.56, "library": "metal.rust.heavy"},
            {"color": "#585652", "metallic": 0.00, "roughness": 0.80, "library": "stone.basalt.polished"},
            {"color": "#f06818", "metallic": 0.02, "roughness": 0.28, "library": "plastic.moulded"},
        ],
        {
            "label": "Screamer Weighted Liana & Scrap-Bolt Capture Net",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Raid Gear",
        },
    ))

    # 6. scr_liana_lasso — Coiled braided liana & bone-ring noose
    m = gnat.NativePropMesh()
    for ci, off_z in enumerate((-0.014, 0.0, 0.014)):
        _add_ring_xz(m, (0.0, -0.13, off_z), 0.135 + 0.006 * ci, 0.010, mat_slot=0, n_u=26, n_v=8, tilt_x=math.pi * 0.5)
    # Grip wrap at palm + carved bone honda eye-ring & bloodwood tassel tag
    m.add_box((0.0, 0.0, 0.0), (0.022, 0.036, 0.026), mat_slot=2)
    _add_ring_xz(m, (0.055, 0.045, 0.022), 0.024, 0.006, mat_slot=1, n_u=18, n_v=8, tilt_x=0.8)
    _add_swept_tube(m, [(0.0, 0.01, 0.014), (0.055, 0.045, 0.022), (0.095, -0.04, 0.032)], [(0.008, 0.008)] * 3, mat_slot=0, n_seg=8)
    props.append(_export_prop_glb(
        "scr_liana_lasso", m,
        [
            {"color": "#6e5332", "metallic": 0.00, "roughness": 0.74, "library": "bark.cord.braided"},
            {"color": "#e6dec8", "metallic": 0.00, "roughness": 0.42, "library": "bone.ivory"},
            {"color": "#a82218", "metallic": 0.00, "roughness": 0.54, "library": "bark.bloodwood"},
        ],
        {
            "label": "Screamer Coiled Braided-Liana & Bone-Honda Capture Lasso",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Raid Gear",
        },
    ))

    # 7. scr_ghostpipe_blowpipe — 2-stage banded bamboo blowpipe w/ bloodwood-red dot rings
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [
        (-0.22, 0.024), (-0.18, 0.028), (-0.14, 0.019), (0.35, 0.018),
        (0.85, 0.016), (1.18, 0.015), (1.22, 0.020),
    ], n_seg=18, mat_slot=0)
    for yb in (-0.05, 0.22, 0.52, 0.82, 1.08):
        _add_lathe_y(m, [(yb - 0.014, 0.020), (yb, 0.022), (yb + 0.014, 0.020)], n_seg=18, mat_slot=1)
    # Bone mouthpiece & resin sighting bead
    _add_lathe_y(m, [(-0.25, 0.016), (-0.22, 0.026)], n_seg=18, mat_slot=2)
    m.add_box((0.0, 1.12, 0.018), (0.006, 0.014, 0.008), mat_slot=3)
    props.append(_export_prop_glb(
        "scr_ghostpipe_blowpipe", m,
        [
            {"color": "#b8964c", "metallic": 0.00, "roughness": 0.44, "library": "wood.bamboo001c"},
            {"color": "#a82018", "metallic": 0.00, "roughness": 0.50, "pattern": "screamers/dot-skull-hardwood", "pat_mix": 0.68},
            {"color": "#e6dec8", "metallic": 0.00, "roughness": 0.40, "library": "bone.skull"},
            {"color": "#1ca4e8", "metallic": 0.04, "roughness": 0.24, "library": "plastic.moulded"},
        ],
        {
            "label": "Howl-Culm Two-Stage Banded Bamboo Ghostpipe Blowpipe",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.18, 0.0, 0.0, 0.48, 0.0],
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Raid Gear",
        },
    ))

    # 8. scr_ghostpipe_dart_quiver — Stoppered gourd-and-culm poison dart quiver w/ bright plastic cord
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.18, 0.006), (-0.16, 0.036), (0.10, 0.038), (0.14, 0.042), (0.15, 0.034)], n_seg=20, mat_slot=0)
    # Small ghostpipe sedative resin gourd lashed to side + feathered dart butts protruding top
    _add_lathe_y(m, [(-0.08, 0.005), (-0.05, 0.028), (-0.01, 0.016), (0.02, 0.022), (0.04, 0.008)], n_seg=16, mat_slot=1, offset=(0.0, 0.0, 0.048))
    for dx, dz in ((-0.012, -0.008), (0.012, -0.006), (0.0, 0.012), (-0.008, 0.014)):
        _add_lathe_y(m, [(0.13, 0.003), (0.19, 0.003), (0.21, 0.010), (0.22, 0.002)], n_seg=8, mat_slot=2, offset=(dx, 0.0, dz))
    _add_helical_cord(m, lambda t: (math.cos(t * 20.0) * 0.040, -0.06 + 0.14 * t, math.sin(t * 20.0) * 0.040), 26, 0.0035, mat_slot=3, n_seg=8)
    props.append(_export_prop_glb(
        "scr_ghostpipe_dart_quiver", m,
        [
            {"color": "#9c7c3e", "metallic": 0.00, "roughness": 0.50, "library": "wood.bamboo001c"},
            {"color": "#a8241a", "metallic": 0.00, "roughness": 0.48, "pattern": "screamers/dot-skull-hardwood", "pat_mix": 0.72},
            {"color": "#ece6d8", "metallic": 0.00, "roughness": 0.66, "library": "bark.ghostwood"},
            {"color": "#1894ec", "metallic": 0.04, "roughness": 0.24, "library": "plastic.moulded"},
        ],
        {
            "label": "Howl-Culm Bamboo & Gourd Ghostpipe Sedative Dart Quiver",
            "hand": "L", "kind": "tool", "grip": "fist",
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Raid Gear",
        },
    ))

    # 9. scr_kalor_rebar_machete — Twisted ribbed rebar & ground hull-plate machete (convex cutting edge +Z!)
    m = gnat.NativePropMesh()
    # Ribbed rebar handle & tyre-rubber knuckle wrap
    _add_lathe_y(m, [(-0.13, 0.018), (-0.10, 0.015), (0.06, 0.016), (0.09, 0.022)], n_seg=14, mat_slot=0, flute_amp=0.10, flute_freq=6)
    _add_helical_cord(m, lambda t: (math.cos(t * 22.0) * 0.017, -0.09 + 0.15 * t, math.sin(t * 22.0) * 0.017), 24, 0.0032, mat_slot=2, n_seg=8)
    # Broad heavy Fort Kalor scrap hull-plate machete blade (convex edge toward +Z)
    blade_pts = [
        (0.0, 0.09, 0.006),
        (0.0, 0.22, 0.016),
        (0.0, 0.38, 0.026),
        (0.0, 0.52, 0.022),
        (0.0, 0.61, 0.006),
    ]
    blade_r = [(0.005, 0.024), (0.005, 0.036), (0.0045, 0.044), (0.004, 0.038), (0.002, 0.010)]
    _add_swept_tube(m, blade_pts, blade_r, mat_slot=1, n_seg=12)
    # Bright ground bevel along +Z cutting edge
    _add_swept_tube(m, [(0.0, 0.11, 0.028), (0.0, 0.38, 0.066), (0.0, 0.60, 0.014)], [(0.002, 0.008)] * 3, mat_slot=3, n_seg=8)
    props.append(_export_prop_glb(
        "scr_kalor_rebar_machete", m,
        [
            {"color": "#743a22", "metallic": 0.72, "roughness": 0.56, "library": "metal.rail.rusted"},
            {"color": "#623826", "metallic": 0.68, "roughness": 0.54, "library": "armor.salvage.tread_plate"},
            {"color": "#e85c18", "metallic": 0.02, "roughness": 0.28, "library": "plastic.moulded"},
            {"color": "#b8c0c8", "metallic": 0.92, "roughness": 0.24, "library": "metal.steel.brushed"},
        ],
        {
            "label": "Rust-Skull Fort Kalor Rebar & Ground Hull-Plate Machete",
            "hand": "R", "kind": "scimitar", "grip": "fist",
            "blade": [0.09, 0.61],
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Arms",
        },
    ))

    # 10. scr_kalor_scrap_spear — Barbed rebar & hull-shard spear lashed w/ bright blue/orange plastic wire
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.68, 0.014), (-0.20, 0.016), (0.45, 0.016), (0.86, 0.018)], n_seg=16, mat_slot=0)
    # Jagged Fort Kalor hull-shard spearhead + asymmetrical rebar barb
    _add_swept_tube(
        m,
        [(0.0, 0.85, 0.0), (0.0, 0.98, 0.0), (0.0, 1.14, 0.0), (0.0, 1.28, 0.0)],
        [(0.006, 0.022), (0.005, 0.036), (0.004, 0.022), (0.0015, 0.003)],
        mat_slot=1, n_seg=10,
    )
    _add_swept_tube(m, [(0.0, 0.95, 0.018), (0.0, 0.88, 0.052)], [(0.005, 0.005), (0.002, 0.002)], mat_slot=1, n_seg=8)
    _add_helical_cord(m, lambda t: (math.cos(t * 28.0) * 0.020, 0.78 + 0.12 * t, math.sin(t * 28.0) * 0.020), 28, 0.0038, mat_slot=2, n_seg=8)
    props.append(_export_prop_glb(
        "scr_kalor_scrap_spear", m,
        [
            {"color": "#54321e", "metallic": 0.00, "roughness": 0.60, "pattern": "screamers/dot-skull-hardwood", "pat_mix": 0.72},
            {"color": "#7c4228", "metallic": 0.78, "roughness": 0.46, "library": "metal.rust.plate"},
            {"color": "#1c8ee6", "metallic": 0.04, "roughness": 0.24, "library": "plastic.moulded"},
        ],
        {
            "label": "Rust-Skull Barbed Hull-Shard & Plastic-Lashed War Spear",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.22, 0.0, 0.0, 0.58, 0.0],
            "blade": [0.85, 1.28],
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Arms",
        },
    ))

    # 11. scr_skull_pod_rattle — Dried seed-pods & small bleached skull rattle on carved wood handle
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.12, 0.012), (-0.08, 0.015), (0.08, 0.015), (0.14, 0.018)], n_seg=16, mat_slot=0)
    # Small bleached monkey/bird cranium + cluster of 5 dried skull-pod seed rattles
    _add_lathe_y(m, [(0.13, 0.018), (0.17, 0.046), (0.22, 0.042), (0.25, 0.012)], n_seg=18, mat_slot=1)
    for k in range(5):
        ang = k * (2.0 * math.pi / 5.0)
        px, pz = 0.046 * math.cos(ang), 0.046 * math.sin(ang)
        _add_lathe_y(m, [(0.11, 0.004), (0.13, 0.018), (0.155, 0.005)], n_seg=12, mat_slot=2, offset=(px, 0.0, pz))
    _add_helical_cord(m, lambda t: (math.cos(t * 18.0) * 0.017, -0.05 + 0.14 * t, math.sin(t * 18.0) * 0.017), 20, 0.003, mat_slot=3, n_seg=8)
    props.append(_export_prop_glb(
        "scr_skull_pod_rattle", m,
        [
            {"color": "#4c2c1a", "metallic": 0.00, "roughness": 0.58, "library": "wood.carved"},
            {"color": "#e8e0cc", "metallic": 0.00, "roughness": 0.44, "library": "bone.skull"},
            {"color": "#8c5c30", "metallic": 0.00, "roughness": 0.62, "library": "bark.cratered"},
            {"color": "#b42018", "metallic": 0.00, "roughness": 0.50, "library": "bark.bloodwood"},
        ],
        {
            "label": "Screamer Dried Skull-Pod & Cranium Raid Rattle",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Raid Gear",
        },
    ))

    # 12. scr_punji_stake_bundle — Lashed bundle of fire-hardened sharpened hyperbamboo stakes
    m = gnat.NativePropMesh()
    stake_offsets = [(0.0, 0.0), (0.024, 0.014), (-0.024, 0.014), (0.024, -0.014), (-0.024, -0.014), (0.0, 0.028), (0.0, -0.028)]
    for ox, oz in stake_offsets:
        _add_lathe_y(m, [(-0.22, 0.011), (0.18, 0.012), (0.28, 0.002)], n_seg=10, mat_slot=0, offset=(ox, 0.0, oz))
        _add_lathe_y(m, [(0.16, 0.0125), (0.28, 0.0025)], n_seg=10, mat_slot=1, offset=(ox, 0.0, oz))
    for yb in (-0.08, 0.06):
        _add_ring_xz(m, (0.0, yb, 0.0), 0.042, 0.006, mat_slot=2, n_u=20, n_v=8)
    props.append(_export_prop_glb(
        "scr_punji_stake_bundle", m,
        [
            {"color": "#b89648", "metallic": 0.00, "roughness": 0.48, "library": "wood.bamboo001c"},
            {"color": "#261c16", "metallic": 0.00, "roughness": 0.68, "library": "bark.char"},
            {"color": "#6e5234", "metallic": 0.00, "roughness": 0.74, "library": "fibre.rope.twist"},
        ],
        {
            "label": "Howl-Gate Fire-Hardened Hyperbamboo Punji Stake Bundle",
            "hand": "L", "kind": "tool", "grip": "wide",
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Raid Gear",
        },
    ))

    # 13. scr_bloodwood_paint_gourd — Stoppered calabash paint pot smeared w/ crimson bloodwood pigment
    m = gnat.NativePropMesh()
    gx = 0.022
    _add_lathe_y(m, [
        (-0.075, 0.006), (-0.068, 0.046), (-0.025, 0.062), (0.025, 0.052),
        (0.055, 0.028), (0.078, 0.032), (0.082, 0.024),
    ], n_seg=24, mat_slot=0, offset=(gx, 0.0, 0.0))
    # Bloodwood crimson pigment smears around lip + bone dauber stopper
    _add_lathe_y(m, [(0.038, 0.042), (0.068, 0.033), (0.084, 0.026)], n_seg=24, mat_slot=1, offset=(gx, 0.0, 0.0))
    _add_lathe_y(m, [(0.075, 0.018), (0.115, 0.012), (0.128, 0.016)], n_seg=14, mat_slot=2, offset=(gx, 0.0, 0.0))
    _add_helical_cord(m, lambda t: (gx + math.cos(t * 14.0) * 0.054, -0.03 + 0.06 * t, math.sin(t * 14.0) * 0.054), 20, 0.0035, mat_slot=3, n_seg=8)
    props.append(_export_prop_glb(
        "scr_bloodwood_paint_gourd", m,
        [
            {"color": "#9c6c34", "metallic": 0.00, "roughness": 0.46, "pattern": "screamers/dot-skull-hardwood", "pat_mix": 0.58},
            {"color": "#b81814", "metallic": 0.02, "roughness": 0.28, "library": "bark.bloodwood"},
            {"color": "#e6dec8", "metallic": 0.00, "roughness": 0.44, "library": "bone.ivory"},
            {"color": "#6e5234", "metallic": 0.00, "roughness": 0.74, "library": "fibre.rope.twist"},
        ],
        {
            "label": "Talk-Good Elders Calabash War-Paint Gourd (Crimson Bloodwood Sap)",
            "hand": "L", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Ranch & Rite Gear",
        },
    ))

    # 14. scr_millipede_goad — Hooked chitin-and-bamboo ranching prod
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.42, 0.015), (-0.05, 0.016), (0.45, 0.017), (0.76, 0.019)], n_seg=16, mat_slot=0)
    # Curved millipede mandible/leg chitin hook (+Z) & blunt prod tip
    _add_swept_tube(
        m,
        [(0.0, 0.74, 0.0), (0.0, 0.84, 0.035), (0.0, 0.89, 0.095), (0.0, 0.83, 0.135)],
        [(0.016, 0.016), (0.013, 0.016), (0.009, 0.012), (0.003, 0.004)],
        mat_slot=1, n_seg=12,
    )
    _add_lathe_y(m, [(0.76, 0.018), (0.94, 0.008), (0.96, 0.014)], n_seg=14, mat_slot=1)
    _add_helical_cord(m, lambda t: (math.cos(t * 22.0) * 0.020, 0.68 + 0.10 * t, math.sin(t * 22.0) * 0.020), 22, 0.0035, mat_slot=2, n_seg=8)
    props.append(_export_prop_glb(
        "scr_millipede_goad", m,
        [
            {"color": "#b49046", "metallic": 0.00, "roughness": 0.48, "library": "wood.bamboo001c"},
            {"color": "#38241c", "metallic": 0.06, "roughness": 0.22, "library": "chitin.millipede"},
            {"color": "#b42018", "metallic": 0.00, "roughness": 0.52, "library": "bark.bloodwood"},
        ],
        {
            "label": "Screamer Hooked Chitin & Bamboo Millipede-Ranching Goad",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.18, 0.0, 0.0, 0.48, 0.0],
            "blade": [0.74, 0.96],
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Ranch & Rite Gear",
        },
    ))

    # 15. Bite_ScreamerRoastMillipede — 3-segment skewered roasted jungle millipede tail (`Bite_0..2`)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.10, 0.006), (0.04, 0.006), (0.25, 0.004), (0.28, 0.0015)], n_seg=10, mat_slot=0)
    bite_stages = []
    for st_i, (st_nm, yc) in enumerate([("Bite_0", 0.205), ("Bite_1", 0.138), ("Bite_2", 0.072)]):
        bm = gnat.NativePropMesh()
        # Roasted glossy segmented carapace ring + pale steamed meat core + crisped legs
        _add_lathe_y(bm, [(-0.028, 0.022), (-0.012, 0.032), (0.012, 0.032), (0.028, 0.022)], n_seg=18, mat_slot=1, scale_xz=(1.05, 0.88))
        _add_lathe_y(bm, [(-0.030, 0.003), (-0.028, 0.020), (0.028, 0.020), (0.030, 0.003)], n_seg=16, mat_slot=2)
        for sgn in (-1.0, 1.0):
            _add_swept_tube(bm, [(sgn * 0.026, 0.0, 0.010), (sgn * 0.044, -0.012, 0.026)], [(0.003, 0.003), (0.0015, 0.0015)], mat_slot=1, n_seg=6)
        bite_stages.append((st_nm, bm, (0.0, yc, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_ScreamerRoastMillipede", m,
        [
            {"color": "#9c7c3c", "metallic": 0.00, "roughness": 0.54, "library": "wood.bamboo001c"},
            {"color": "#6e2818", "metallic": 0.04, "roughness": 0.24, "library": "chitin.millipede"},
            {"color": "#dfd0b4", "metallic": 0.00, "roughness": 0.58, "relief": "salamander_scute"},
        ],
        {
            "label": "Screamer Skewered Fire-Roasted Orchard Millipede Tail",
            "hand": "R", "kind": "tool", "grip": "fist",
            "point": [0.034, 0.205, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Provisions",
        },
        stage_nodes=bite_stages,
        marker_nodes=[("Bite_Pos", (0.034, 0.205, 0.0), {"socket": "Bite_Pos"})],
    ))

    # 16. Bite_ScreamerShadeManiocCake — Leaf-wrapped pressed shade-manioc flatbread (`Bite_0..2`)
    m = gnat.NativePropMesh()
    m.add_box((0.0, -0.012, 0.0), (0.052, 0.006, 0.056), mat_slot=0)
    m.add_box((0.0, 0.005, -0.048), (0.048, 0.018, 0.006), mat_slot=0)
    manioc_stages = []
    for st_i, (st_nm, zc) in enumerate([("Bite_0", 0.034), ("Bite_1", 0.002), ("Bite_2", -0.028)]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.0, 0.012, zc), (0.042, 0.014, 0.014), mat_slot=1)
        bm.add_box((0.0, 0.026, zc), (0.036, 0.003, 0.011), mat_slot=2)
        manioc_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_ScreamerShadeManiocCake", m,
        [
            {"color": "#2f5c28", "metallic": 0.00, "roughness": 0.48, "library": "card.bamboo.leaf"},
            {"color": "#d8c89e", "metallic": 0.00, "roughness": 0.72, "relief": "salamander_scute"},
            {"color": "#8c3c1e", "metallic": 0.00, "roughness": 0.64, "relief": "pleated_hakama"},
        ],
        {
            "label": "Screamer Banana-Leaf Shade-Manioc & Chilli Flatbread",
            "hand": "R", "kind": "tool", "grip": "wide",
            "point": [0.036, 0.014, 0.040],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Provisions",
        },
        stage_nodes=manioc_stages,
        marker_nodes=[("Bite_Pos", (0.036, 0.014, 0.040), {"socket": "Bite_Pos"})],
    ))

    # 17. Sip_ScreamerKavaWarBeerGourd — Carved skull-dot calabash bowl of kava & sugar-cane war-beer (`Sip_0..2`)
    m = gnat.NativePropMesh()
    gx = 0.026
    _add_lathe_y(m, [
        (-0.068, 0.005), (-0.062, 0.048), (-0.020, 0.066), (0.030, 0.068),
        (0.068, 0.056), (0.072, 0.050), (0.030, 0.058), (-0.020, 0.054), (-0.050, 0.005),
    ], n_seg=26, mat_slot=0, offset=(gx, 0.0, 0.0))
    _add_lathe_y(m, [(0.042, 0.066), (0.066, 0.058)], n_seg=26, mat_slot=1, offset=(gx, 0.0, 0.0))
    sip_stages = []
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.058, 0.050), ("Sip_1", 0.034, 0.054), ("Sip_2", 0.008, 0.050)]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(sm_w, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=22, mat_slot=2)
        sip_stages.append((snm, sm_w, (gx, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "Sip_ScreamerKavaWarBeerGourd", m,
        [
            {"color": "#8e5828", "metallic": 0.00, "roughness": 0.46, "pattern": "screamers/dot-skull-hardwood", "pat_mix": 0.66},
            {"color": "#b41e18", "metallic": 0.00, "roughness": 0.48, "library": "bark.bloodwood"},
            {"color": "#9c8858", "metallic": 0.02, "roughness": 0.14, "relief": ""},
        ],
        {
            "label": "Screamer Bloodwood-Dotted Calabash of Kava & Cane War-Beer",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.070, 0.068, -0.034],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "screamers", "culture_label": "Screamers", "subset": "Screamer Provisions",
        },
        stage_nodes=sip_stages,
        marker_nodes=[("Sip_Pos", (0.070, 0.068, -0.034), {"socket": "Sip_Pos"})],
    ))

    return props


def _add_trigger_crossbow(
    mesh: gnat.NativePropMesh,
    prod_half_w: float = 0.28,
    tiller_len: float = 0.46,
    mat_tiller: int = 0,
    mat_prod: int = 1,
    mat_mount: int = 2,
    mat_bolt: int = 3,
) -> None:
    """Trigger crossbow (`grip: 'trigger'`): flight groove along +Z, sights/nut +Y, buttstock -Z."""
    stock_pts = [
        (0.0, -0.045, -0.37),
        (0.0, -0.025, -0.22),
        (0.0, -0.008, -0.08),
        (0.0, 0.010, 0.04),
        (0.0, 0.014, tiller_len),
    ]
    stock_r = [(0.018, 0.048), (0.017, 0.036), (0.016, 0.026), (0.018, 0.024), (0.016, 0.020)]
    _add_swept_tube(mesh, stock_pts, stock_r, mat_slot=mat_tiller, n_seg=12)
    # Trigger tickler & guard under palm (0,0,0)
    mesh.add_box((0.0, -0.024, 0.02), (0.008, 0.022, 0.046), mat_slot=mat_mount)
    # Prod bow lath curving back slightly from z = tiller_len - 0.04 across +-X
    prod_pts = [
        (-prod_half_w, 0.016, tiller_len - 0.14),
        (-prod_half_w * 0.55, 0.016, tiller_len - 0.05),
        (0.0, 0.018, tiller_len - 0.02),
        (prod_half_w * 0.55, 0.016, tiller_len - 0.05),
        (prod_half_w, 0.016, tiller_len - 0.14),
    ]
    prod_r = [(0.007, 0.012), (0.011, 0.018), (0.014, 0.022), (0.011, 0.018), (0.007, 0.012)]
    _add_swept_tube(mesh, prod_pts, prod_r, mat_slot=mat_prod, n_seg=10)
    # Drawn string back to brass nut at z = 0.08 + loaded quarrel bolt pointing +Z
    for sgn in (-1.0, 1.0):
        _add_swept_tube(
            mesh,
            [(sgn * prod_half_w, 0.018, tiller_len - 0.14), (0.0, 0.030, 0.08)],
            [(0.0025, 0.0025), (0.0025, 0.0025)],
            mat_slot=mat_mount, n_seg=6,
        )
    mesh.add_box((0.0, 0.016, tiller_len - 0.02), (0.026, 0.026, 0.024), mat_slot=mat_mount)
    # Foot stirrup at front (+Z) + loaded quarrel bolt
    _add_ring_xz(mesh, (0.0, 0.012, tiller_len + 0.055), 0.045, 0.005, mat_slot=mat_mount, n_u=18, n_v=6)
    _add_swept_tube(
        mesh,
        [(0.0, 0.034, 0.08), (0.0, 0.034, tiller_len + 0.06), (0.0, 0.034, tiller_len + 0.12)],
        [(0.0045, 0.0045), (0.0045, 0.0045), (0.001, 0.001)],
        mat_slot=mat_bolt, n_seg=8,
    )


def build_bandit_props() -> List[Dict[str, Any]]:
    """Build 22 Bandit & Fellgang (`BF-01..BF-10`) 1K PBR props."""
    props: List[Dict[str, Any]] = []

    # 18. msh_bandit_camel_jezail — Long brass-banded curved-stock camel jezail (`grip: "trigger"`, +Z)
    m = gnat.NativePropMesh()
    _add_trigger_rifle_base(m, barrel_len=0.88, stock_drop=-0.068, curved_jezail=True, mat_stock=0, mat_barrel=1, mat_mount=2)
    for zb in (0.30, 0.62, 0.80):
        m.add_box((0.0, 0.015, zb), (0.018, 0.022, 0.010), mat_slot=2)
    props.append(_export_prop_glb(
        "msh_bandit_camel_jezail", m,
        [
            {"color": "#58341c", "metallic": 0.00, "roughness": 0.48, "library": "wood.carved.reddish"},
            {"color": "#3d4248", "metallic": 0.90, "roughness": 0.30, "library": "metal.steel.hammered"},
            {"color": "#cfa03c", "metallic": 0.94, "roughness": 0.22, "library": "metal.brass.burnished"},
        ],
        {
            "label": "Outlaw Brass-Banded Curved-Stock Camel Jezail",
            "hand": "R", "kind": "rifle", "grip": "trigger",
            "support": [0.0, 0.05, 0.16, 0.0, 0.05, 0.44],
            "stock": [0.0, 0.0, -0.08, 0.0, 0.0, -0.37, 0.045, 0.02, 0.06],
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Arms",
        },
    ))

    # 19. msh_bandit_salvage_arbalest — Leaf-spring steel salvage arbalest (`grip: "trigger"`, +Z)
    m = gnat.NativePropMesh()
    _add_trigger_crossbow(m, prod_half_w=0.30, tiller_len=0.46, mat_tiller=0, mat_prod=1, mat_mount=2, mat_bolt=3)
    props.append(_export_prop_glb(
        "msh_bandit_salvage_arbalest", m,
        [
            {"color": "#4c3220", "metallic": 0.00, "roughness": 0.62, "library": "wood.reclaimed"},
            {"color": "#525860", "metallic": 0.88, "roughness": 0.36, "library": "armor.salvage.tread_plate"},
            {"color": "#824628", "metallic": 0.72, "roughness": 0.50, "library": "metal.rust.plate"},
            {"color": "#b8c0c8", "metallic": 0.92, "roughness": 0.26, "library": "metal.steel.brushed"},
        ],
        {
            "label": "Shipbreaker Leaf-Spring Steel Salvage Arbalest",
            "hand": "R", "kind": "crossbow", "grip": "trigger",
            "support": [0.0, 0.05, 0.16, 0.0, 0.05, 0.44],
            "stock": [0.0, 0.0, -0.08, 0.0, 0.0, -0.37, 0.045, 0.02, 0.06],
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Arms",
        },
    ))

    # 20. bdt_naphtha_fire_pot — Cord-slung glazed ceramic naphtha grenade pot w/ glowing slowmatch wick
    m = gnat.NativePropMesh()
    px = 0.020
    _add_lathe_y(m, [
        (-0.078, 0.006), (-0.072, 0.048), (-0.025, 0.068), (0.025, 0.064),
        (0.058, 0.036), (0.080, 0.040), (0.086, 0.030),
    ], n_seg=24, mat_slot=0, offset=(px, 0.0, 0.0))
    _add_helical_cord(m, lambda t: (px + math.cos(t * 16.0) * 0.064, -0.04 + 0.09 * t, math.sin(t * 16.0) * 0.064), 24, 0.004, mat_slot=1, n_seg=8)
    # Tarred plug + glowing ember slowmatch fuse wick
    _add_lathe_y(m, [(0.080, 0.028), (0.102, 0.022), (0.106, 0.005)], n_seg=16, mat_slot=2, offset=(px, 0.0, 0.0))
    _add_swept_tube(m, [(px, 0.102, 0.0), (px + 0.015, 0.135, 0.022), (px + 0.028, 0.148, 0.042)], [(0.005, 0.005), (0.005, 0.005), (0.007, 0.007)], mat_slot=3, n_seg=8)
    props.append(_export_prop_glb(
        "bdt_naphtha_fire_pot", m,
        [
            {"color": "#385c48", "metallic": 0.04, "roughness": 0.22, "library": "ceramic.glaze"},
            {"color": "#745a38", "metallic": 0.00, "roughness": 0.74, "library": "fibre.rope.twist"},
            {"color": "#221e1c", "metallic": 0.00, "roughness": 0.68, "library": "wood.tarred"},
            {"color": "#ff6a18", "metallic": 0.00, "roughness": 0.35, "emissive": "#ff5e12", "emissive_energy": 2.6},
        ],
        {
            "label": "BF-06 Glass-Eaters Glazed Ceramic Naphtha Fire-Pot",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Gear",
        },
    ))

    # 21. bdt_tin_skull_wax_pot — Stamped tin fat-wax lamp pot
    m = gnat.NativePropMesh()
    tx = 0.020
    _add_lathe_y(m, [
        (-0.065, 0.005), (-0.062, 0.052), (0.035, 0.056), (0.048, 0.060),
        (0.052, 0.052), (0.025, 0.048),
    ], n_seg=24, mat_slot=0, offset=(tx, 0.0, 0.0), flute_amp=0.04, flute_freq=10)
    # Congealed machine-wax fill + riveted stalker scrap faceplate badge on +Z
    _add_lathe_y(m, [(0.024, 0.004), (0.032, 0.048), (0.036, 0.004)], n_seg=20, mat_slot=1, offset=(tx, 0.0, 0.0))
    m.add_box((tx, -0.01, 0.056), (0.028, 0.034, 0.006), mat_slot=2)
    props.append(_export_prop_glb(
        "bdt_tin_skull_wax_pot", m,
        [
            {"color": "#9ca4ac", "metallic": 0.88, "roughness": 0.32, "library": "metal.tin.patchwork"},
            {"color": "#d8c27c", "metallic": 0.00, "roughness": 0.36, "relief": "salamander_scute"},
            {"color": "#d8dce0", "metallic": 0.82, "roughness": 0.24, "library": "metal.ancient.white"},
        ],
        {
            "label": "BF-07 Tin-Skulls Stamped Tin Machine-Wax Lamp Pot",
            "hand": "L", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Gear",
        },
    ))

    # 22. clan_turned_bronze_disc — Turned bronze clan safe-passage disc (BF-04 / MC-06)
    m = gnat.NativePropMesh()
    _add_swept_tube(m, [(0.0, 0.02, -0.008), (0.0, 0.02, 0.008)], [(0.072, 0.072), (0.072, 0.072)], mat_slot=0, n_seg=28)
    _add_ring_xz(m, (0.0, 0.02, 0.0), 0.074, 0.006, mat_slot=1, n_u=28, n_v=8, tilt_x=math.pi * 0.5)
    # Inverted notched chevron relief & crimson cord loop
    m.add_box((0.0, 0.015, 0.010), (0.038, 0.008, 0.004), mat_slot=1)
    m.add_box((0.0, 0.035, 0.010), (0.022, 0.028, 0.004), mat_slot=2)
    _add_ring_xz(m, (0.0, -0.058, 0.0), 0.020, 0.004, mat_slot=2, n_u=18, n_v=6, tilt_x=math.pi * 0.5)
    props.append(_export_prop_glb(
        "clan_turned_bronze_disc", m,
        [
            {"color": "#b8843c", "metallic": 0.90, "roughness": 0.28, "library": "metal.bronze.cast"},
            {"color": "#587e68", "metallic": 0.72, "roughness": 0.42, "library": "metal.bronze.verdigris"},
            {"color": "#a8261c", "metallic": 0.00, "roughness": 0.56, "library": "bark.bloodwood"},
        ],
        {
            "label": "BF-04 / MC-06 Turned Cast-Bronze Clan Safe-Passage Disc",
            "hand": "L", "kind": "tool", "grip": "wide",
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Gear",
        },
    ))

    # 23. qirba_waterskin — Stitched oiled goatskin canteen w/ wooden plug (`hang: [0, 0, 1]`)
    m = gnat.NativePropMesh()
    for sgn in (-1.0, 1.0):
        _add_swept_tube(
            m,
            [(0.0, 0.0, 0.0), (sgn * 0.048, 0.0, 0.055), (sgn * 0.042, 0.0, 0.115)],
            [(0.005, 0.005)] * 3, mat_slot=2, n_seg=8,
        )
    # Plump asymmetric stitched goatskin pouch hanging along +Z (`z = 0.09 .. 0.38`)
    _add_lathe_z(
        m,
        [(0.085, 0.018), (0.115, 0.058), (0.205, 0.092), (0.310, 0.078), (0.375, 0.032), (0.395, 0.006)],
        n_seg=24, mat_slot=0, scale_xy=(0.72, 1.08),
    )
    # Turned hardwood neck spout & stopper plug near top shoulder
    _add_lathe_z(m, [(0.055, 0.014), (0.072, 0.022), (0.092, 0.020)], n_seg=16, mat_slot=1, offset=(0.0, 0.036, 0.0))
    props.append(_export_prop_glb(
        "qirba_waterskin", m,
        [
            {"color": "#5c3c24", "metallic": 0.00, "roughness": 0.44, "library": "leather.cuir_bouilli"},
            {"color": "#7c5230", "metallic": 0.00, "roughness": 0.56, "library": "wood.carved"},
            {"color": "#786042", "metallic": 0.00, "roughness": 0.72, "library": "fibre.rope.twist"},
        ],
        {
            "label": "Stitched Oiled Goatskin Qirba Canteen",
            "hand": "L", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.13, 0.12, 0.42],
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Provisions",
        },
    ))

    # 24. msh_fell_lochaber_axe — Highland fellgang hook-backed poleaxe (`people: "fellgangs"`)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.66, 0.016), (-0.15, 0.017), (0.55, 0.018), (1.02, 0.019)], n_seg=16, mat_slot=0)
    # Broad convex Lochaber cleaver blade toward +Z (y = 0.72 .. 1.26) + rear climbing hook (-Z)
    axe_pts = [(0.0, 0.72, 0.03), (0.0, 0.88, 0.085), (0.0, 1.08, 0.095), (0.0, 1.26, 0.045)]
    axe_r = [(0.005, 0.032), (0.005, 0.068), (0.0045, 0.072), (0.003, 0.028)]
    _add_swept_tube(m, axe_pts, axe_r, mat_slot=1, n_seg=12)
    _add_swept_tube(m, [(0.0, 1.02, -0.01), (0.0, 1.08, -0.075), (0.0, 1.00, -0.105)], [(0.009, 0.014), (0.007, 0.010), (0.003, 0.004)], mat_slot=1, n_seg=10)
    # Copper-bronze langet straps
    m.add_box((0.0, 0.68, 0.0), (0.022, 0.14, 0.022), mat_slot=2)
    props.append(_export_prop_glb(
        "msh_fell_lochaber_axe", m,
        [
            {"color": "#4c321e", "metallic": 0.00, "roughness": 0.60, "library": "wood.timber"},
            {"color": "#646c74", "metallic": 0.88, "roughness": 0.34, "library": "metal.iron.pitted"},
            {"color": "#b87638", "metallic": 0.90, "roughness": 0.28, "library": "metal.bronze.cast"},
        ],
        {
            "label": "Fellgang Hook-Backed Lochaber Pole-Axe",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.25, 0.0, 0.0, 0.64, 0.0],
            "blade": [0.68, 1.26],
            "people": "fellgangs", "culture_label": "Fellgangs", "subset": "Blakhed Rift Arms",
        },
    ))

    # 25. msh_fell_slate_targe — Slate-and-hide brass-studded targe (`people: "fellgangs"`, `hand: "L"`)
    m = gnat.NativePropMesh()
    _add_domed_round_shield(m, radius=0.29, depth=0.044, thickness=0.015, mat_front=0, mat_rim=1, mat_boss=2, mat_back=3, n_seg=28)
    for k in range(12):
        ang = k * (math.pi / 6.0)
        m.add_box((0.21 * math.cos(ang), 0.21 * math.sin(ang), 0.052), (0.012, 0.012, 0.006), mat_slot=2)
    props.append(_export_prop_glb(
        "msh_fell_slate_targe", m,
        [
            {"color": "#384048", "metallic": 0.04, "roughness": 0.56, "library": "roof.scale.slate"},
            {"color": "#4c725e", "metallic": 0.72, "roughness": 0.42, "library": "metal.bronze.verdigris"},
            {"color": "#d4a23c", "metallic": 0.92, "roughness": 0.22, "library": "metal.brass.burnished"},
            {"color": "#4e3420", "metallic": 0.00, "roughness": 0.58, "library": "leather.cuir_bouilli"},
        ],
        {
            "label": "Fellgang Slate-and-Hide Brass-Studded Spiked Targe",
            "hand": "L", "kind": "shield", "grip": "fist",
            "shield_rot": [0.0, 0.0, 0.0],
            "people": "fellgangs", "culture_label": "Fellgangs", "subset": "Blakhed Rift Arms",
        },
    ))

    # 26. msh_fell_icecutter_war_pick — Curved steel gorge-climber war pick (`people: "fellgangs"`)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.22, 0.016), (0.0, 0.016), (0.52, 0.018), (0.68, 0.014)], n_seg=16, mat_slot=0)
    # Forward-drooping curved ice/rock pick beak (+Z) & rear hammer poll (-Z)
    _add_swept_tube(
        m,
        [(0.0, 0.56, -0.07), (0.0, 0.58, 0.0), (0.0, 0.57, 0.11), (0.0, 0.51, 0.21)],
        [(0.016, 0.018), (0.018, 0.022), (0.010, 0.015), (0.002, 0.003)],
        mat_slot=1, n_seg=12,
    )
    m.add_box((0.0, 0.58, 0.0), (0.022, 0.042, 0.028), mat_slot=2)
    _add_helical_cord(m, lambda t: (math.cos(t * 20.0) * 0.0175, -0.10 + 0.20 * t, math.sin(t * 20.0) * 0.0175), 24, 0.003, mat_slot=3, n_seg=8)
    props.append(_export_prop_glb(
        "msh_fell_icecutter_war_pick", m,
        [
            {"color": "#543620", "metallic": 0.00, "roughness": 0.58, "library": "wood.timber"},
            {"color": "#606872", "metallic": 0.90, "roughness": 0.30, "library": "metal.steel.hammered"},
            {"color": "#be823c", "metallic": 0.90, "roughness": 0.26, "library": "metal.bronze.cast"},
            {"color": "#48301e", "metallic": 0.00, "roughness": 0.62, "library": "leather.buckskin"},
        ],
        {
            "label": "Fellgang Curved Steel Gorge-Climber Icecutter War-Pick",
            "hand": "R", "kind": "axe", "grip": "fist",
            "support": [0.0, -0.15, 0.0, 0.0, 0.34, 0.0],
            "blade": [0.51, 0.68],
            "people": "fellgangs", "culture_label": "Fellgangs", "subset": "Blakhed Rift Arms",
        },
    ))

    # 27. msh_fell_blakhed_cliff_crossbow — Compact horn-prod cliff crossbow (`people: "fellgangs"`, `grip: "trigger"`, +Z)
    m = gnat.NativePropMesh()
    _add_trigger_crossbow(m, prod_half_w=0.25, tiller_len=0.42, mat_tiller=0, mat_prod=1, mat_mount=2, mat_bolt=3)
    props.append(_export_prop_glb(
        "msh_fell_blakhed_cliff_crossbow", m,
        [
            {"color": "#4e321e", "metallic": 0.00, "roughness": 0.56, "library": "wood.carved"},
            {"color": "#262220", "metallic": 0.02, "roughness": 0.34, "library": "bone.horn"},
            {"color": "#b87a38", "metallic": 0.90, "roughness": 0.26, "library": "metal.copper.mantra"},
            {"color": "#c8cfd6", "metallic": 0.92, "roughness": 0.24, "library": "metal.steel.brushed"},
        ],
        {
            "label": "Blakhed Compact Horn-Prod & Copper Cliff Crossbow",
            "hand": "R", "kind": "crossbow", "grip": "trigger",
            "support": [0.0, 0.05, 0.16, 0.0, 0.05, 0.44],
            "stock": [0.0, 0.0, -0.08, 0.0, 0.0, -0.37, 0.045, 0.02, 0.06],
            "people": "fellgangs", "culture_label": "Fellgangs", "subset": "Blakhed Rift Arms",
        },
    ))

    # 28. fg_bellseed_starberry_bannock — Oat-and-starberry bannock wedge (`people: "fellgangs"`, `Bite_0..2`)
    m = gnat.NativePropMesh()
    m.add_box((0.0, -0.010, 0.0), (0.048, 0.005, 0.052), mat_slot=0)
    bannock_stages = []
    for st_i, (st_nm, zc) in enumerate([("Bite_0", 0.032), ("Bite_1", 0.002), ("Bite_2", -0.026)]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.0, 0.012, zc), (0.040, 0.015, 0.014), mat_slot=1)
        bm.add_box((0.0, 0.028, zc), (0.028, 0.004, 0.010), mat_slot=2)
        bannock_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "fg_bellseed_starberry_bannock", m,
        [
            {"color": "#6c4828", "metallic": 0.00, "roughness": 0.62, "pattern": "fellgang/roadsign-plaid-salvage", "pat_mix": 0.65},
            {"color": "#b89054", "metallic": 0.00, "roughness": 0.72, "relief": "salamander_scute"},
            {"color": "#4c2868", "metallic": 0.02, "roughness": 0.24, "relief": "quilted_kazaghand"},
        ],
        {
            "label": "Fellgang Griddle-Baked Frostoat & Violet Starberry Bannock",
            "hand": "R", "kind": "tool", "grip": "wide",
            "point": [0.034, 0.015, 0.038],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "fellgangs", "culture_label": "Fellgangs", "subset": "Fellgang Provisions",
        },
        stage_nodes=bannock_stages,
        marker_nodes=[("Bite_Pos", (0.034, 0.015, 0.038), {"socket": "Bite_Pos"})],
    ))

    # 29. fg_wildcat_boast_aurochs_horn — Bronze-rimmed aurochs drinking horn (`people: "fellgangs"`, `Sip_0..2`)
    m = gnat.NativePropMesh()
    # Curved hollow horn body sweeping down (-Y/-Z) to tip and up (+Y/+Z) to bronze rim at (0.02, 0.118, 0.035)
    horn_spine = [
        (0.02, -0.14, -0.085),
        (0.02, -0.08, -0.035),
        (0.02, 0.00, 0.005),
        (0.02, 0.068, 0.025),
        (0.02, 0.118, 0.035),
    ]
    horn_r = [(0.006, 0.006), (0.018, 0.018), (0.030, 0.030), (0.042, 0.042), (0.050, 0.050)]
    _add_swept_tube(m, horn_spine, horn_r, mat_slot=0, n_seg=20)
    _add_ring_xz(m, (0.02, 0.116, 0.035), 0.051, 0.006, mat_slot=1, n_u=22, n_v=8, tilt_x=-0.16)
    _add_ring_xz(m, (0.02, 0.015, 0.008), 0.033, 0.005, mat_slot=1, n_u=18, n_v=6)
    horn_sips = []
    for si_k, (snm, sy_l, sz_l, sr_l) in enumerate([
        ("Sip_0", 0.106, 0.033, 0.042),
        ("Sip_1", 0.082, 0.028, 0.036),
        ("Sip_2", 0.056, 0.020, 0.030),
    ]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(sm_w, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=20, mat_slot=2)
        horn_sips.append((snm, sm_w, (0.02, sy_l, sz_l), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "fg_wildcat_boast_aurochs_horn", m,
        [
            {"color": "#2b2522", "metallic": 0.02, "roughness": 0.30, "library": "bone.horn"},
            {"color": "#c8903c", "metallic": 0.92, "roughness": 0.24, "library": "metal.bronze.cast"},
            {"color": "#7c3e98", "metallic": 0.04, "roughness": 0.12, "relief": ""},
        ],
        {
            "label": "BF-08 Wildcat Bronze-Rimmed Aurochs Boast-Horn",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.058, 0.124, 0.004],
            "point_l": [0.064, -0.126, -0.067],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "fellgangs", "culture_label": "Fellgangs", "subset": "Fellgang Provisions",
        },
        stage_nodes=horn_sips,
        marker_nodes=[("Sip_Pos", (0.058, 0.124, 0.004), {"socket": "Sip_Pos"})],
    ))

    # 30. bdt_dry_fleet_rusted_cutlass — Barnacle-pitted Dry-Fleet boarding cutlass w/ brass knuckle-bow (convex +Z!)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.12, 0.018), (-0.09, 0.015), (0.07, 0.016), (0.09, 0.022)], n_seg=16, mat_slot=0)
    # Brass half-basket knuckle-bow curving over +Z knuckles
    _add_swept_tube(
        m,
        [(0.0, -0.10, 0.012), (0.0, -0.05, 0.058), (0.0, 0.02, 0.064), (0.0, 0.088, 0.028)],
        [(0.008, 0.014), (0.012, 0.026), (0.014, 0.028), (0.010, 0.022)],
        mat_slot=1, n_seg=10,
    )
    m.add_box((0.0, 0.088, 0.005), (0.022, 0.008, 0.048), mat_slot=1)
    # Curved naval cutlass blade (convex cutting edge toward +Z, clip tip sweeping back)
    cut_pts = [
        (0.0, 0.09, 0.004),
        (0.0, 0.25, 0.016),
        (0.0, 0.44, 0.028),
        (0.0, 0.62, 0.024),
        (0.0, 0.74, -0.008),
    ]
    cut_r = [(0.0045, 0.022), (0.0045, 0.028), (0.004, 0.032), (0.0035, 0.028), (0.0015, 0.006)]
    _add_swept_tube(m, cut_pts, cut_r, mat_slot=2, n_seg=12)
    props.append(_export_prop_glb(
        "bdt_dry_fleet_rusted_cutlass", m,
        [
            {"color": "#38261a", "metallic": 0.00, "roughness": 0.56, "library": "leather.shagreen.rayskin"},
            {"color": "#c6963a", "metallic": 0.90, "roughness": 0.28, "library": "metal.brass.burnished"},
            {"color": "#6e4c3a", "metallic": 0.76, "roughness": 0.48, "library": "armor.salvage.ark_barnacle"},
        ],
        {
            "label": "BF-01 Hull-Breakers Barnacle-Pitted Boarding Cutlass",
            "hand": "R", "kind": "scimitar", "grip": "fist",
            "blade": [0.09, 0.74],
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Arms",
        },
    ))

    # 31. bdt_brass_pass_token — Stamped notched brass gorge toll-pass plaque on cord
    m = gnat.NativePropMesh()
    m.add_box((0.0, -0.065, 0.0), (0.046, 0.068, 0.006), mat_slot=0)
    for yn in (-0.11, -0.08, -0.05, -0.02):
        m.add_box((0.048, yn, 0.0), (0.006, 0.006, 0.007), mat_slot=1)
        m.add_box((-0.048, yn, 0.0), (0.006, 0.006, 0.007), mat_slot=1)
    _add_ring_xz(m, (0.0, -0.065, 0.007), 0.026, 0.0035, mat_slot=1, n_u=20, n_v=6, tilt_x=math.pi * 0.5)
    # Cord loop up into palm (0,0,0)
    _add_swept_tube(m, [(-0.022, -0.005, 0.0), (0.0, 0.022, 0.0), (0.022, -0.005, 0.0)], [(0.004, 0.004)] * 3, mat_slot=2, n_seg=8)
    props.append(_export_prop_glb(
        "bdt_brass_pass_token", m,
        [
            {"color": "#cca03e", "metallic": 0.92, "roughness": 0.24, "library": "metal.brass.burnished"},
            {"color": "#587864", "metallic": 0.75, "roughness": 0.38, "library": "metal.bronze.verdigris"},
            {"color": "#8c281c", "metallic": 0.00, "roughness": 0.58, "library": "fibre.rope.twist"},
        ],
        {
            "label": "BF-01 Boatmurder Stamped Brass Gorge & Dry-Dock Toll Token",
            "hand": "L", "kind": "tool", "grip": "fist",
            "upright": [0, 1, 0],
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Gear",
        },
    ))

    # 32. bdt_tally_firebrand_torch — Pitch-soaked debt-ledger bonfire torch w/ glowing ember crown
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.24, 0.015), (0.0, 0.017), (0.36, 0.022), (0.48, 0.046), (0.58, 0.052)], n_seg=16, mat_slot=0)
    # Scorched rolled debt-ledger parchment wraps bound with iron wire + glowing pitch-ember crown
    _add_lathe_y(m, [(0.34, 0.025), (0.46, 0.048), (0.54, 0.054)], n_seg=18, mat_slot=1, flute_amp=0.08, flute_freq=7)
    _add_helical_cord(m, lambda t: (math.cos(t * 20.0) * (0.028 + 0.024 * t), 0.35 + 0.18 * t, math.sin(t * 20.0) * (0.028 + 0.024 * t)), 24, 0.003, mat_slot=2, n_seg=6)
    _add_lathe_y(m, [(0.52, 0.044), (0.60, 0.058), (0.68, 0.036), (0.73, 0.008)], n_seg=16, mat_slot=3, flute_amp=0.12, flute_freq=6)
    props.append(_export_prop_glb(
        "bdt_tally_firebrand_torch", m,
        [
            {"color": "#382418", "metallic": 0.00, "roughness": 0.66, "library": "wood.tarred"},
            {"color": "#bfa87e", "metallic": 0.00, "roughness": 0.68, "library": "bark.paperbark"},
            {"color": "#484442", "metallic": 0.86, "roughness": 0.44, "library": "metal.iron.pitted"},
            {"color": "#ff6818", "metallic": 0.00, "roughness": 0.36, "emissive": "#ff5a10", "emissive_energy": 2.8},
        ],
        {
            "label": "BF-02 Eighty-One Fire-Brands Debt-Ledger Bonfire Torch",
            "hand": "R", "kind": "mace", "grip": "fist",
            "blade": [0.46, 0.73],
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Arms",
        },
    ))

    # 33. bdt_neck_ring_chain_flail — Ironwood haft w/ struck iron neck-ring & heavy chain links (3-node Verlet!)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.22, 0.017), (0.0, 0.017), (0.38, 0.019), (0.46, 0.024)], n_seg=16, mat_slot=0)
    _add_ring_xz(m, (0.0, 0.48, 0.0), 0.024, 0.006, mat_slot=1, n_u=16, n_v=6, tilt_x=math.pi * 0.5)
    _add_helical_cord(m, lambda t: (math.cos(t * 22.0) * 0.0185, -0.09 + 0.18 * t, math.sin(t * 22.0) * 0.0185), 24, 0.0032, mat_slot=2, n_seg=8)
    # Dynamic 3-node Verlet chain (`Tassel_0` l1=0.14m -> `Tassel_0_tip` l2=0.15m ending in filed iron slave neck-collar!)
    mt1 = gnat.NativePropMesh()
    for ci, cz in enumerate((0.035, 0.085, 0.130)):
        _add_ring_xz(mt1, (0.0, 0.0, cz), 0.022, 0.006, mat_slot=1, n_u=14, n_v=6, tilt_x=0.0 if ci % 2 == 0 else math.pi * 0.5)
    mt2 = gnat.NativePropMesh()
    _add_ring_xz(mt2, (0.0, 0.0, 0.03), 0.022, 0.006, mat_slot=1, n_u=14, n_v=6)
    # Heavy struck/filed iron maroon neck-ring collar at z = 0.105
    _add_ring_xz(mt2, (0.0, 0.0, 0.105), 0.068, 0.014, mat_slot=1, n_u=22, n_v=8, tilt_x=math.pi * 0.5)
    mt2.add_box((0.0, 0.068, 0.105), (0.020, 0.018, 0.022), mat_slot=3)
    props.append(_export_prop_glb(
        "bdt_neck_ring_chain_flail", m,
        [
            {"color": "#442818", "metallic": 0.00, "roughness": 0.58, "library": "wood.log.carved"},
            {"color": "#484c52", "metallic": 0.88, "roughness": 0.38, "library": "metal.iron.pitted"},
            {"color": "#7c5838", "metallic": 0.00, "roughness": 0.70, "library": "fibre.rope.twist"},
            {"color": "#b8c0c8", "metallic": 0.94, "roughness": 0.22, "library": "metal.steel.brushed"},
        ],
        {
            "label": "BF-03 Chain-Snappers Filed Iron Neck-Ring & Chain Flail",
            "hand": "R", "kind": "mace", "grip": "fist",
            "blade": [0.38, 0.72],
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Arms",
        },
        tassel_spec=((0.0, 0.49, 0.0), 0.14, 0.15, mt1, mt2),
    ))

    # 34. bdt_skein_cutter_sickle — Razor-concave silk-caravan cord-cutting sickle (concave inner belly +Z!)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.14, 0.018), (-0.10, 0.015), (0.08, 0.016), (0.12, 0.022)], n_seg=16, mat_slot=0)
    # Inward-hooking sickle: spine sweeps back (-Z) then hooks forward (+Z) so concave inner belly faces +Z!
    sic_pts = [
        (0.0, 0.12, 0.00),
        (0.0, 0.20, -0.042),
        (0.0, 0.31, -0.056),
        (0.0, 0.41, -0.012),
        (0.0, 0.45, 0.078),
        (0.0, 0.41, 0.138),
    ]
    sic_r = [(0.005, 0.020), (0.0045, 0.026), (0.004, 0.028), (0.0038, 0.024), (0.003, 0.016), (0.0015, 0.004)]
    _add_swept_tube(m, sic_pts, sic_r, mat_slot=1, n_seg=12)
    _add_helical_cord(m, lambda t: (math.cos(t * 20.0) * 0.017, -0.08 + 0.16 * t, math.sin(t * 20.0) * 0.017), 22, 0.003, mat_slot=2, n_seg=8)
    props.append(_export_prop_glb(
        "bdt_skein_cutter_sickle", m,
        [
            {"color": "#54321c", "metallic": 0.00, "roughness": 0.54, "library": "wood.carved.reddish"},
            {"color": "#bcc4cc", "metallic": 0.92, "roughness": 0.24, "library": "metal.steel.brushed"},
            {"color": "#b4241c", "metallic": 0.00, "roughness": 0.44, "library": "cloth.silk.golden_cable"},
        ],
        {
            "label": "BF-04 Red-Chalk Reivers Silk-Caravan Skein-Cutter Sickle",
            "hand": "R", "kind": "axe", "grip": "fist",
            "blade": [0.14, 0.46],
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Arms",
        },
    ))

    # 35. bdt_ash_lung_breaker_pick — Heavy sulfur-quarry spike maul (BF-09)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.48, 0.016), (-0.10, 0.017), (0.45, 0.018), (0.68, 0.021)], n_seg=16, mat_slot=0)
    # Heavy octagonal sledge face (-Z) + armor-piercing quarry spike (+Z)
    m.add_box((0.0, 0.62, -0.055), (0.032, 0.036, 0.055), mat_slot=1)
    _add_swept_tube(m, [(0.0, 0.62, 0.0), (0.0, 0.62, 0.11), (0.0, 0.60, 0.20)], [(0.024, 0.024), (0.014, 0.014), (0.003, 0.003)], mat_slot=1, n_seg=10)
    # Sulfur-crusted iron eye collar
    m.add_box((0.0, 0.62, 0.0), (0.028, 0.048, 0.032), mat_slot=2)
    props.append(_export_prop_glb(
        "bdt_ash_lung_breaker_pick", m,
        [
            {"color": "#38281e", "metallic": 0.00, "roughness": 0.64, "library": "wood.sulphur"},
            {"color": "#4c5056", "metallic": 0.88, "roughness": 0.36, "library": "metal.iron.pitted"},
            {"color": "#bda634", "metallic": 0.18, "roughness": 0.66, "library": "bark.brimstone"},
        ],
        {
            "label": "BF-09 Ash-Lungs Cthonos Penal Sulfur-Quarry Breaker Maul",
            "hand": "R", "kind": "mace", "grip": "fist",
            "support": [0.0, 0.15, 0.0, 0.0, 0.44, 0.0],
            "blade": [0.56, 0.68],
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Arms",
        },
    ))

    # 36. bdt_inverted_mask_obsidian_knife — Flaked black obsidian sacrificial dagger w/ inverted bone mask pommel (BF-10)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.08, 0.015), (0.06, 0.016), (0.08, 0.024)], n_seg=16, mat_slot=0)
    # Inverted bone & purple-stained Vothic mask pommel at y = -0.11
    m.add_box((0.0, -0.11, 0.0), (0.024, 0.028, 0.018), mat_slot=1)
    # Leaf-shaped pancake-flaked black volcanic obsidian blade (y = 0.08 .. 0.38)
    _add_swept_tube(
        m,
        [(0.0, 0.08, 0.0), (0.0, 0.17, 0.004), (0.0, 0.28, 0.003), (0.0, 0.38, 0.0)],
        [(0.005, 0.020), (0.0055, 0.028), (0.004, 0.020), (0.0012, 0.003)],
        mat_slot=2, n_seg=10,
    )
    props.append(_export_prop_glb(
        "bdt_inverted_mask_obsidian_knife", m,
        [
            {"color": "#582468", "metallic": 0.00, "roughness": 0.52, "library": "cloth.velvet"},
            {"color": "#e4dcc8", "metallic": 0.00, "roughness": 0.44, "library": "bone.skull"},
            {"color": "#16181e", "metallic": 0.08, "roughness": 0.12, "library": "stone.obsidian.pancake_flaked"},
        ],
        {
            "label": "BF-10 The Inverted Flaked-Obsidian Dagger & Upside-Down Mask Pommel",
            "hand": "R", "kind": "dagger", "grip": "fist",
            "blade": [0.08, 0.38],
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Arms",
        },
    ))

    # 37. bdt_warrant_signet — Forged outlaw Safe-Conduct brass signet stamp
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [
        (-0.042, 0.034), (-0.028, 0.034), (-0.016, 0.020), (0.035, 0.014),
        (0.082, 0.020), (0.108, 0.026), (0.122, 0.008),
    ], n_seg=22, mat_slot=0)
    _add_lathe_y(m, [(-0.048, 0.032), (-0.040, 0.034)], n_seg=22, mat_slot=1)
    _add_ring_xz(m, (0.0, 0.130, 0.0), 0.016, 0.0035, mat_slot=2, n_u=16, n_v=6, tilt_x=math.pi * 0.5)
    props.append(_export_prop_glb(
        "bdt_warrant_signet", m,
        [
            {"color": "#cca03e", "metallic": 0.94, "roughness": 0.22, "library": "metal.brass.burnished"},
            {"color": "#a8241a", "metallic": 0.04, "roughness": 0.28, "relief": "salamander_scute"},
            {"color": "#48301e", "metallic": 0.00, "roughness": 0.58, "library": "leather.buckskin"},
        ],
        {
            "label": "Forged Outlaw Safe-Conduct & Bounty Warrant Brass Signet Stamp",
            "hand": "R", "kind": "tool", "grip": "fist",
            "upright": [0, 1, 0],
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Gear",
        },
    ))

    # 38. Bite_BanditStolenHardtackJerky — Spiced smoked jerky & ship biscuit (`Bite_0..2`)
    m = gnat.NativePropMesh()
    m.add_box((0.0, -0.012, 0.0), (0.046, 0.005, 0.052), mat_slot=0)
    jerky_stages = []
    for st_i, (st_nm, zc) in enumerate([("Bite_0", 0.032), ("Bite_1", 0.002), ("Bite_2", -0.026)]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.0, 0.008, zc), (0.038, 0.010, 0.014), mat_slot=1)
        bm.add_box((0.0, 0.022, zc), (0.032, 0.006, 0.011), mat_slot=2)
        jerky_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_BanditStolenHardtackJerky", m,
        [
            {"color": "#8c7656", "metallic": 0.00, "roughness": 0.72, "library": "cloth.canvas"},
            {"color": "#c8aa74", "metallic": 0.00, "roughness": 0.74, "relief": "quilted_kazaghand"},
            {"color": "#6c2418", "metallic": 0.00, "roughness": 0.48, "relief": "salamander_scute"},
        ],
        {
            "label": "Plundered Caravan Ship-Biscuit & Spiced Smoked Jerky",
            "hand": "R", "kind": "tool", "grip": "wide",
            "point": [0.032, 0.013, 0.038],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Provisions",
        },
        stage_nodes=jerky_stages,
        marker_nodes=[("Bite_Pos", (0.032, 0.013, 0.038), {"socket": "Bite_Pos"})],
    ))

    # 39. Bite_BanditRansomSaltCone — Wrapped pink-halite sugar/salt loaf (`Bite_0..2`)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.065, 0.006), (-0.058, 0.042), (0.015, 0.046), (0.020, 0.042)], n_seg=20, mat_slot=0)
    _add_helical_cord(m, lambda t: (math.cos(t * 14.0) * 0.045, -0.045 + 0.055 * t, math.sin(t * 14.0) * 0.045), 18, 0.003, mat_slot=2, n_seg=6)
    cone_stages = []
    for st_i, (st_nm, yc, r0, r1) in enumerate([
        ("Bite_0", 0.095, 0.024, 0.008),
        ("Bite_1", 0.062, 0.034, 0.024),
        ("Bite_2", 0.028, 0.042, 0.034),
    ]):
        bm = gnat.NativePropMesh()
        _add_lathe_y(bm, [(-0.018, r0), (0.018, r1), (0.020, 0.002)], n_seg=18, mat_slot=1)
        cone_stages.append((st_nm, bm, (0.0, yc, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_BanditRansomSaltCone", m,
        [
            {"color": "#263c62", "metallic": 0.00, "roughness": 0.64, "library": "bark.paperbark"},
            {"color": "#f0bcc0", "metallic": 0.04, "roughness": 0.28, "library": "stone.alabaster"},
            {"color": "#785c3a", "metallic": 0.00, "roughness": 0.72, "library": "fibre.rope.twist"},
        ],
        {
            "label": "BF-05 Salt-Thirsters Blue-Paper Pink-Halite & Sugar Loaf Cone",
            "hand": "R", "kind": "tool", "grip": "fist",
            "point": [0.016, 0.096, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "bandits", "culture_label": "Bandits & Outlaws", "subset": "Outlaw Provisions",
        },
        stage_nodes=cone_stages,
        marker_nodes=[("Bite_Pos", (0.016, 0.096, 0.0), {"socket": "Bite_Pos"})],
    ))

    return props


def build_merc_props() -> List[Dict[str, Any]]:
    """Build 15 Free-Company Mercenary (`MC-01..MC-12`) 1K PBR props."""
    props: List[Dict[str, Any]] = []

    # 40. msh_caravan_packhook_partisane — Winged caravan-guard partisan w/ bale-hook
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.68, 0.015), (-0.18, 0.016), (0.56, 0.017), (0.82, 0.021)], n_seg=16, mat_slot=0)
    # Central double-edged spear blade (y = 0.82 .. 1.28) + asymmetrical wing lug & +Z bale-hook
    _add_swept_tube(
        m,
        [(0.0, 0.82, 0.0), (0.0, 0.96, 0.0), (0.0, 1.14, 0.0), (0.0, 1.28, 0.0)],
        [(0.006, 0.024), (0.005, 0.036), (0.004, 0.022), (0.0015, 0.003)],
        mat_slot=1, n_seg=10,
    )
    _add_swept_tube(m, [(0.0, 0.84, 0.0), (0.0, 0.90, 0.072), (0.0, 0.82, 0.105)], [(0.006, 0.016), (0.005, 0.012), (0.002, 0.004)], mat_slot=1, n_seg=8)
    _add_swept_tube(m, [(0.0, 0.84, 0.0), (0.0, 0.93, -0.068), (0.0, 0.99, -0.092)], [(0.006, 0.016), (0.005, 0.012), (0.002, 0.004)], mat_slot=1, n_seg=8)
    m.add_box((0.0, 0.80, 0.0), (0.022, 0.065, 0.022), mat_slot=2)
    props.append(_export_prop_glb(
        "msh_caravan_packhook_partisane", m,
        [
            {"color": "#583820", "metallic": 0.00, "roughness": 0.56, "library": "wood.timber"},
            {"color": "#b8c0c8", "metallic": 0.92, "roughness": 0.24, "library": "metal.steel.brushed"},
            {"color": "#cca03e", "metallic": 0.92, "roughness": 0.24, "library": "metal.brass.burnished"},
        ],
        {
            "label": "Free-Company Brass-Studded Caravan Packhook Partisane",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.24, 0.0, 0.0, 0.56, 0.0],
            "blade": [0.80, 1.28],
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Arms",
        },
    ))

    # 41. msh_izani_aidol_voltigeur_musket — Bronze-mounted flintlock voltigeur musket (`grip: "trigger"`, +Z)
    m = gnat.NativePropMesh()
    _add_trigger_rifle_base(m, barrel_len=0.80, stock_drop=-0.056, curved_jezail=False, mat_stock=0, mat_barrel=1, mat_mount=2)
    props.append(_export_prop_glb(
        "msh_izani_aidol_voltigeur_musket", m,
        [
            {"color": "#5e3820", "metallic": 0.00, "roughness": 0.48, "library": "wood.mahogany"},
            {"color": "#484e56", "metallic": 0.90, "roughness": 0.28, "library": "metal.steel.brushed"},
            {"color": "#c8963c", "metallic": 0.94, "roughness": 0.22, "library": "metal.bronze.cast"},
        ],
        {
            "label": "MC-02 Izani Aidol Voltigeur Bronze-Mounted Flintlock Musket",
            "hand": "R", "kind": "rifle", "grip": "trigger",
            "support": [0.0, 0.05, 0.16, 0.0, 0.05, 0.44],
            "stock": [0.0, 0.0, -0.08, 0.0, 0.0, -0.37, 0.045, 0.02, 0.06],
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Arms",
        },
    ))

    # 42. msh_dasri_jezail_musket — Mother-of-pearl inlaid Dasri jezail (`grip: "trigger"`, +Z)
    m = gnat.NativePropMesh()
    _add_trigger_rifle_base(m, barrel_len=0.86, stock_drop=-0.066, curved_jezail=True, mat_stock=0, mat_barrel=1, mat_mount=2)
    for zi in (-0.30, -0.22, -0.14):
        m.add_box((0.0, -0.042 - 0.12 * (zi + 0.14), zi), (0.019, 0.012, 0.012), mat_slot=3)
    props.append(_export_prop_glb(
        "msh_dasri_jezail_musket", m,
        [
            {"color": "#482818", "metallic": 0.00, "roughness": 0.42, "library": "wood.carved.reddish"},
            {"color": "#424850", "metallic": 0.90, "roughness": 0.26, "library": "metal.steel.hammered"},
            {"color": "#d4a642", "metallic": 0.94, "roughness": 0.20, "library": "metal.brass.braid"},
            {"color": "#eef2f0", "metallic": 0.16, "roughness": 0.16, "library": "stone.ammolite.opalshell"},
        ],
        {
            "label": "MC-08 Dasri Mother-of-Pearl Inlaid Outrider Jezail",
            "hand": "R", "kind": "rifle", "grip": "trigger",
            "support": [0.0, 0.05, 0.16, 0.0, 0.05, 0.44],
            "stock": [0.0, 0.0, -0.08, 0.0, 0.0, -0.37, 0.045, 0.02, 0.06],
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Arms",
        },
    ))

    # 43. ardent_bronze_horn — Curved cast-bronze company signal horn
    m = gnat.NativePropMesh()
    horn_pts = [
        (0.0, -0.12, -0.04),
        (0.0, -0.02, -0.01),
        (0.0, 0.09, 0.03),
        (0.0, 0.19, 0.10),
        (0.0, 0.26, 0.20),
    ]
    horn_r = [(0.012, 0.012), (0.016, 0.016), (0.024, 0.024), (0.042, 0.042), (0.068, 0.068)]
    _add_swept_tube(m, horn_pts, horn_r, mat_slot=0, n_seg=22)
    _add_ring_xz(m, (0.0, 0.26, 0.20), 0.070, 0.007, mat_slot=1, n_u=24, n_v=8, tilt_x=0.82)
    _add_helical_cord(m, lambda t: (math.cos(t * 20.0) * 0.018, -0.05 + 0.11 * t, -0.01 + 0.02 * t + math.sin(t * 20.0) * 0.018), 22, 0.003, mat_slot=2, n_seg=8)
    props.append(_export_prop_glb(
        "ardent_bronze_horn", m,
        [
            {"color": "#c0883c", "metallic": 0.92, "roughness": 0.24, "library": "metal.bronze.cast"},
            {"color": "#587e68", "metallic": 0.74, "roughness": 0.38, "library": "metal.bronze.verdigris"},
            {"color": "#9c281c", "metallic": 0.00, "roughness": 0.52, "library": "leather.cuir_bouilli"},
        ],
        {
            "label": "MC-06 Ardent Cast-Bronze Free-Company Signal Horn",
            "hand": "L", "kind": "tool", "grip": "fist",
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Gear",
        },
    ))

    # 44. msh_stalker_salvaged_hook_blade — Sleek salvaged alloy hook-sabre (convex cutting edge +Z!)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.13, 0.016), (-0.09, 0.014), (0.07, 0.015), (0.09, 0.022)], n_seg=16, mat_slot=0)
    m.add_box((0.0, 0.088, 0.010), (0.018, 0.008, 0.044), mat_slot=1)
    # Sleek salvaged white-alloy sabre blade (convex edge toward +Z) + upper back-hook
    sab_pts = [
        (0.0, 0.09, 0.004),
        (0.0, 0.26, 0.018),
        (0.0, 0.48, 0.028),
        (0.0, 0.66, 0.022),
        (0.0, 0.78, -0.004),
    ]
    sab_r = [(0.004, 0.020), (0.004, 0.026), (0.0038, 0.028), (0.0032, 0.024), (0.0012, 0.005)]
    _add_swept_tube(m, sab_pts, sab_r, mat_slot=1, n_seg=12)
    _add_swept_tube(m, [(0.0, 0.64, -0.002), (0.0, 0.68, -0.042), (0.0, 0.62, -0.056)], [(0.0035, 0.010), (0.003, 0.008), (0.0015, 0.003)], mat_slot=2, n_seg=8)
    props.append(_export_prop_glb(
        "msh_stalker_salvaged_hook_blade", m,
        [
            {"color": "#24282e", "metallic": 0.12, "roughness": 0.46, "library": "cyber.joint.rubber"},
            {"color": "#dce2e8", "metallic": 0.88, "roughness": 0.18, "library": "metal.ancient.white"},
            {"color": "#48d8e8", "metallic": 0.20, "roughness": 0.14, "emissive": "#38c8e0", "emissive_energy": 1.4},
        ],
        {
            "label": "Salvaged Stalker White-Alloy Hook-Sabre",
            "hand": "R", "kind": "scimitar", "grip": "fist",
            "blade": [0.09, 0.78],
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Arms",
        },
    ))

    # 45. merc_jernknekt_pike — Ash-hafted steel-langet Jernknekt pike (MC-01)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.78, 0.016), (-0.20, 0.017), (0.60, 0.017), (1.12, 0.018)], n_seg=16, mat_slot=0)
    # Long steel cheek langets along y = 0.84 .. 1.12 + narrow armor-piercing diamond leaf pike head
    m.add_box((0.0, 0.98, 0.0), (0.021, 0.15, 0.008), mat_slot=1)
    _add_swept_tube(
        m,
        [(0.0, 1.12, 0.0), (0.0, 1.24, 0.0), (0.0, 1.38, 0.0), (0.0, 1.48, 0.0)],
        [(0.007, 0.018), (0.006, 0.026), (0.004, 0.016), (0.0012, 0.002)],
        mat_slot=1, n_seg=8,
    )
    _add_lathe_y(m, [(-0.82, 0.005), (-0.76, 0.019), (-0.70, 0.018)], n_seg=14, mat_slot=1)
    _add_helical_cord(m, lambda t: (math.cos(t * 26.0) * 0.0185, 0.16 + 0.36 * t, math.sin(t * 26.0) * 0.0185), 32, 0.003, mat_slot=2, n_seg=8)
    props.append(_export_prop_glb(
        "merc_jernknekt_pike", m,
        [
            {"color": "#7c5c38", "metallic": 0.00, "roughness": 0.54, "library": "wood.timber"},
            {"color": "#b4bcc6", "metallic": 0.94, "roughness": 0.24, "library": "armor.republic.cuirass_steel"},
            {"color": "#9c281c", "metallic": 0.00, "roughness": 0.56, "library": "cloth.canvas.duck.army"},
        ],
        {
            "label": "MC-01 Republic Frikompanier Ash-Hafted Jernknekt Pike",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.22, 0.0, 0.0, 0.62, 0.0],
            "blade": [1.10, 1.48],
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Arms",
        },
    ))

    # 46. merc_republic_rifled_musket — Steel-breech Republic contract rifle (`grip: "trigger"`, +Z)
    m = gnat.NativePropMesh()
    _add_trigger_rifle_base(m, barrel_len=0.78, stock_drop=-0.052, curved_jezail=False, mat_stock=0, mat_barrel=1, mat_mount=2)
    m.add_box((0.0, 0.020, 0.07), (0.019, 0.026, 0.095), mat_slot=1)
    props.append(_export_prop_glb(
        "merc_republic_rifled_musket", m,
        [
            {"color": "#583c24", "metallic": 0.00, "roughness": 0.52, "library": "wood.timber"},
            {"color": "#4c545e", "metallic": 0.92, "roughness": 0.26, "library": "armor.republic.cuirass_steel"},
            {"color": "#949ca6", "metallic": 0.92, "roughness": 0.28, "library": "metal.steel.brushed"},
        ],
        {
            "label": "MC-01 Iron Republic Kontor Steel-Breech Rifled Musket",
            "hand": "R", "kind": "rifle", "grip": "trigger",
            "support": [0.0, 0.05, 0.16, 0.0, 0.05, 0.44],
            "stock": [0.0, 0.0, -0.08, 0.0, 0.0, -0.37, 0.045, 0.02, 0.06],
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Arms",
        },
    ))

    # 47. merc_watch_riot_shield — Painted iron-rimmed municipal watch riot scutum (`hand: "L"`)
    m = gnat.NativePropMesh()
    # Arched tall municipal riot scutum in XY plane facing +Z (5 curved vertical staves)
    for si in range(-2, 3):
        sx = si * 0.086
        sz = 0.036 - (si * si) * 0.006
        m.add_box((sx, 0.0, sz), (0.044, 0.42, 0.009), mat_slot=0)
    # Iron top/bottom rim channels & central numbered brass Watch badge + viewing slot grille
    for yb in (-0.41, 0.41):
        m.add_box((0.0, yb, 0.030), (0.222, 0.018, 0.016), mat_slot=1)
    for sx in (-0.215, 0.215):
        m.add_box((sx, 0.0, 0.015), (0.012, 0.42, 0.014), mat_slot=1)
    m.add_box((0.0, 0.22, 0.044), (0.095, 0.038, 0.008), mat_slot=1)
    _add_swept_tube(m, [(0.0, -0.02, 0.040), (0.0, -0.02, 0.056)], [(0.068, 0.068), (0.052, 0.052)], mat_slot=2, n_seg=20)
    # Rear grip handle at palm (0,0,0)
    m.add_box((0.0, 0.0, -0.005), (0.015, 0.078, 0.012), mat_slot=3)
    m.add_box((0.0, 0.072, 0.012), (0.018, 0.012, 0.018), mat_slot=1)
    m.add_box((0.0, -0.072, 0.012), (0.018, 0.012, 0.018), mat_slot=1)
    props.append(_export_prop_glb(
        "merc_watch_riot_shield", m,
        [
            {"color": "#203854", "metallic": 0.14, "roughness": 0.42, "library": "metal.plate.riveted.painted"},
            {"color": "#484e56", "metallic": 0.88, "roughness": 0.34, "library": "metal.iron.pitted"},
            {"color": "#d4a43c", "metallic": 0.94, "roughness": 0.22, "library": "metal.brass.burnished"},
            {"color": "#48301e", "metallic": 0.00, "roughness": 0.60, "library": "leather.cuir_bouilli"},
        ],
        {
            "label": "MC-02 Izani Watch Painted Iron-Rimmed Riot Scutum",
            "hand": "L", "kind": "shield", "grip": "fist",
            "shield_rot": [0.0, 0.0, 0.0],
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Arms",
        },
    ))

    # 48. merc_yuni_long_rifle — Copper-and-walnut Yuni contract rifle (`grip: "trigger"`, +Z)
    m = gnat.NativePropMesh()
    _add_trigger_rifle_base(m, barrel_len=0.86, stock_drop=-0.056, curved_jezail=False, mat_stock=0, mat_barrel=1, mat_mount=2)
    props.append(_export_prop_glb(
        "merc_yuni_long_rifle", m,
        [
            {"color": "#4e2e1a", "metallic": 0.00, "roughness": 0.46, "library": "wood.cedar.moorish"},
            {"color": "#3d444c", "metallic": 0.90, "roughness": 0.28, "library": "metal.steel.brushed"},
            {"color": "#c86c3a", "metallic": 0.92, "roughness": 0.22, "library": "metal.copper.mantra"},
        ],
        {
            "label": "MC-03 Yuni Rifle-Banners Copper-and-Walnut Long Rifle",
            "hand": "R", "kind": "rifle", "grip": "trigger",
            "support": [0.0, 0.05, 0.16, 0.0, 0.05, 0.44],
            "stock": [0.0, 0.0, -0.08, 0.0, 0.0, -0.37, 0.045, 0.02, 0.06],
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Arms",
        },
    ))

    # 49. merc_company_charter_scroll — Brass-capped parchment company charter w/ wax seals (`hand: "L"`)
    m = gnat.NativePropMesh()
    for sx in (-0.105, 0.105):
        _add_lathe_y(m, [(-0.135, 0.005), (-0.125, 0.015), (-0.105, 0.011), (0.105, 0.011), (0.125, 0.015), (0.135, 0.005)], n_seg=18, mat_slot=1, offset=(sx, 0.02, 0.0))
    m.add_box((0.0, 0.02, 0.004), (0.104, 0.098, 0.0025), mat_slot=0)
    # Twin crimson Kontor & Watch wax seals dangling at bottom edge
    for sx in (-0.036, 0.036):
        _add_swept_tube(m, [(sx, -0.078, 0.004), (sx, -0.118, 0.008)], [(0.004, 0.004), (0.004, 0.004)], mat_slot=3, n_seg=6)
        _add_swept_tube(m, [(sx, -0.122, 0.004), (sx, -0.122, 0.014)], [(0.018, 0.018), (0.016, 0.016)], mat_slot=2, n_seg=16)
    props.append(_export_prop_glb(
        "merc_company_charter_scroll", m,
        [
            {"color": "#e6dac0", "metallic": 0.00, "roughness": 0.64, "relief": "pleated_hakama"},
            {"color": "#cca03e", "metallic": 0.92, "roughness": 0.24, "library": "metal.brass.burnished"},
            {"color": "#a8241c", "metallic": 0.02, "roughness": 0.28, "relief": "salamander_scute"},
            {"color": "#cfa43c", "metallic": 0.20, "roughness": 0.42, "library": "cloth.silk.golden_cable"},
        ],
        {
            "label": "Bourse Sealed Parchment Free-Company Charter Scroll",
            "hand": "L", "kind": "tool", "grip": "wide",
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Chancery",
        },
    ))

    # 50. merc_paybook_ledger — Leather-bound brass-clasped muster & paybook (`hand: "L"`)
    m = gnat.NativePropMesh()
    # Thick stitched leather covers + creamy leaf block + brass corner bosses & clasps
    m.add_box((0.0, 0.02, 0.0), (0.078, 0.105, 0.018), mat_slot=1)
    m.add_box((0.0, 0.02, -0.018), (0.082, 0.110, 0.004), mat_slot=0)
    m.add_box((0.0, 0.02, 0.018), (0.082, 0.110, 0.004), mat_slot=0)
    m.add_box((-0.080, 0.02, 0.0), (0.006, 0.110, 0.021), mat_slot=0)
    for yc in (-0.045, 0.085):
        m.add_box((0.082, yc, 0.0), (0.006, 0.014, 0.022), mat_slot=2)
    m.add_box((0.0, 0.02, 0.023), (0.028, 0.028, 0.003), mat_slot=2)
    props.append(_export_prop_glb(
        "merc_paybook_ledger", m,
        [
            {"color": "#4c2c1a", "metallic": 0.00, "roughness": 0.48, "library": "leather.cuir_bouilli"},
            {"color": "#e4d8bc", "metallic": 0.00, "roughness": 0.68, "relief": "pleated_hakama"},
            {"color": "#cca03e", "metallic": 0.92, "roughness": 0.24, "library": "metal.brass.burnished"},
        ],
        {
            "label": "Quartermaster Brass-Clasped Muster & Retainer Paybook",
            "hand": "L", "kind": "tool", "grip": "wide",
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Chancery",
        },
    ))

    # 51. merc_talent_purse — Bulging stitched leather & bronze-ring paymaster purse
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [
        (-0.135, 0.006), (-0.125, 0.048), (-0.075, 0.064), (-0.025, 0.042),
        (-0.005, 0.020), (0.018, 0.028),
    ], n_seg=22, mat_slot=0, flute_amp=0.08, flute_freq=6)
    _add_ring_xz(m, (0.0, -0.010, 0.0), 0.026, 0.005, mat_slot=1, n_u=18, n_v=8)
    _add_ring_xz(m, (0.0, 0.018, 0.0), 0.022, 0.0045, mat_slot=1, n_u=18, n_v=6, tilt_x=math.pi * 0.5)
    props.append(_export_prop_glb(
        "merc_talent_purse", m,
        [
            {"color": "#5c3820", "metallic": 0.00, "roughness": 0.52, "library": "leather.buckskin"},
            {"color": "#c6923c", "metallic": 0.92, "roughness": 0.24, "library": "metal.bronze.cast"},
        ],
        {
            "label": "Paymaster Bulging Leather & Bronze-Ring Talent Purse",
            "hand": "R", "kind": "tool", "grip": "fist",
            "upright": [0, 1, 0],
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Chancery",
        },
    ))

    # 52. Bite_MercHardtackSaltPork — Ration biscuit & glazed salt pork (`Bite_0..2`)
    m = gnat.NativePropMesh()
    m.add_box((0.0, -0.012, 0.0), (0.048, 0.005, 0.054), mat_slot=0)
    pork_stages = []
    for st_i, (st_nm, zc) in enumerate([("Bite_0", 0.032), ("Bite_1", 0.002), ("Bite_2", -0.028)]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.0, 0.008, zc), (0.040, 0.009, 0.014), mat_slot=1)
        bm.add_box((0.0, 0.023, zc), (0.034, 0.008, 0.012), mat_slot=2)
        pork_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_MercHardtackSaltPork", m,
        [
            {"color": "#4c5442", "metallic": 0.00, "roughness": 0.72, "library": "cloth.canvas.duck.army"},
            {"color": "#c8ac78", "metallic": 0.00, "roughness": 0.72, "relief": "quilted_kazaghand"},
            {"color": "#b45448", "metallic": 0.00, "roughness": 0.36, "relief": "salamander_scute"},
        ],
        {
            "label": "Free-Company Marching Hardtack & Glazed Salt-Pork Ration",
            "hand": "R", "kind": "tool", "grip": "wide",
            "point": [0.028, 0.015, 0.037],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Provisions",
        },
        stage_nodes=pork_stages,
        marker_nodes=[("Bite_Pos", (0.028, 0.015, 0.037), {"socket": "Bite_Pos"})],
    ))

    # 53. Sip_MercTeaBrickCanteen — Tin-and-felt marching canteen (`Sip_0..2`, MC-03 dry-law tea)
    m = gnat.NativePropMesh()
    cx = 0.020
    _add_lathe_y(m, [
        (-0.075, 0.006), (-0.070, 0.052), (0.045, 0.056), (0.068, 0.024),
        (0.098, 0.020), (0.102, 0.016), (0.068, 0.016),
    ], n_seg=24, mat_slot=0, offset=(cx, 0.0, 0.0), scale_xz=(0.68, 1.05))
    #Tin shoulder & neck + leather sling strap
    _add_lathe_y(m, [(0.052, 0.038), (0.072, 0.024), (0.098, 0.021)], n_seg=20, mat_slot=1, offset=(cx, 0.0, 0.0))
    m.add_box((cx, -0.012, 0.0), (0.040, 0.068, 0.012), mat_slot=2)
    tea_sips = []
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.092, 0.015), ("Sip_1", 0.072, 0.014), ("Sip_2", 0.050, 0.014)]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(sm_w, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=18, mat_slot=3)
        tea_sips.append((snm, sm_w, (cx, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "Sip_MercTeaBrickCanteen", m,
        [
            {"color": "#586248", "metallic": 0.00, "roughness": 0.78, "library": "cloth.felt.boiled"},
            {"color": "#aeb6be", "metallic": 0.88, "roughness": 0.30, "library": "metal.pewter"},
            {"color": "#4e301c", "metallic": 0.00, "roughness": 0.56, "library": "leather.cuir_bouilli"},
            {"color": "#6e3214", "metallic": 0.02, "roughness": 0.10, "relief": ""},
        ],
        {
            "label": "MC-03 Yuni Rifle-Banner Tin-and-Felt Tea-Brick Canteen",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.036, 0.098, -0.013],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Provisions",
        },
        stage_nodes=tea_sips,
        marker_nodes=[("Sip_Pos", (0.036, 0.098, -0.013), {"socket": "Sip_Pos"})],
    ))

    # 54. Sip_MercSpiritsFlask — Hammered pewter & brass company spirits flask (`Sip_0..2`)
    m = gnat.NativePropMesh()
    fx = 0.018
    _add_lathe_y(m, [
        (-0.072, 0.005), (-0.068, 0.044), (0.048, 0.046), (0.068, 0.020),
        (0.096, 0.018), (0.100, 0.014), (0.068, 0.014),
    ], n_seg=24, mat_slot=0, offset=(fx, 0.0, 0.0), scale_xz=(0.56, 1.04))
    for yb, rb in ((-0.062, 0.045), (0.068, 0.021), (0.095, 0.019)):
        _add_lathe_y(m, [(yb - 0.004, rb * 0.96), (yb, rb), (yb + 0.004, rb * 0.96)], n_seg=22, mat_slot=1, offset=(fx, 0.0, 0.0), scale_xz=(0.62, 1.04))
    flask_sips = []
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.090, 0.013), ("Sip_1", 0.070, 0.012), ("Sip_2", 0.050, 0.012)]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(sm_w, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=18, mat_slot=2)
        flask_sips.append((snm, sm_w, (fx, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "Sip_MercSpiritsFlask", m,
        [
            {"color": "#9ca4ae", "metallic": 0.90, "roughness": 0.28, "library": "metal.pewter"},
            {"color": "#cca03e", "metallic": 0.94, "roughness": 0.22, "library": "metal.brass.burnished"},
            {"color": "#c88224", "metallic": 0.04, "roughness": 0.08, "relief": ""},
        ],
        {
            "label": "Free-Company Hammered Pewter & Brass Spirits Hip-Flask",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.028, 0.099, -0.008],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "mercenaries", "culture_label": "Free-Company Mercenaries", "subset": "Mercenary Provisions",
        },
        stage_nodes=flask_sips,
        marker_nodes=[("Sip_Pos", (0.028, 0.099, -0.008), {"socket": "Sip_Pos"})],
    ))

    return props


def build_all_props() -> List[Dict[str, Any]]:
    return build_screamer_props() + build_bandit_props() + build_merc_props()


def main() -> None:
    t0 = time.perf_counter()
    print(f"=== Building {len(EXPECTED_PROPS)} 1K PBR Props & Edibles (Screamers, Bandits/Fellgangs, Mercenaries) ===")
    props = build_all_props()
    built_ids = [p["id"] for p in props]
    assert built_ids == EXPECTED_PROPS, f"Mismatch: {built_ids} != {EXPECTED_PROPS}"

    total_bytes = 0
    for idx, rec in enumerate(props, 1):
        glb_path = OUT_PROPS_DIR / f"{rec['id']}.glb"
        assert glb_path.is_file() and glb_path.stat().st_size > 1024, f"Missing/empty GLB: {glb_path}"
        assert_glb_100pct_pbr(glb_path)
        sz = glb_path.stat().st_size
        total_bytes += sz
        print(f"  [{idx:2d}/{len(EXPECTED_PROPS)}] {rec['id'] + '.glb':<42} | {sz / 1024.0:6.1f} KB | 100% 1K PBR OK")

    elapsed = time.perf_counter() - t0
    manifest = {
        "compiler_version": 2,
        "culture": "bandits_screamers_mercs",
        "module": "bandits_screamers_mercs_props",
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
    with open(MANIFEST_OUT, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(json.dumps(manifest, indent=1) + "\n")
    print(f"[OK] Built {len(props)}/{len(EXPECTED_PROPS)} props ({manifest['total_glb_mb']} MB) in {elapsed:.2f}s -> {MANIFEST_OUT}")


if __name__ == "__main__":
    main()
