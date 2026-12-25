#!/usr/bin/env python3
"""Godot-Native 1K PBR Hand Props & Progressive Edibles Builder for Wave #4:
  - Hykkousoi (`hykkousoi` — League of Amphitriton: Ys, Tethis, Trigon, Pontus, Nereus, Ybera, Nephtos)
    * ZERO electrical tech (grown giant-oyster nacre, abalone, barnacle-pod shell, olive-wood, karst marble,
      cast bronze, salvaged Tethis arcology rib-steel, `aril-blue` & `bay-purple` murex dyes, karst
      `stone-orchid`, fumarolic `sulfur`).
    * Epigraphy: Hykkousik Script — Ancient gene-lab Greek biological characters (`Σ, Δ, Ω, ψ, λ, κ, α` +
      wind-over-wave full stop). 0% English!
  - Scyvoi (`scyvoi` — Indigenous Borunsa, Baelu Septs & Fort Ebon)
    * Dense-air kopje fire-pastoralists: black goat-hair cloth, dyed appliqué felt (`scyvoi/borunsa-tamga-felt`,
      `scyvoi/kilim-cold-flame`, `scyvoi/medallion-salamander`), Fort Ebon salvaged Ancient lamellar steel,
      `ashmillet`, `kiln carob`, `myrrh` resin, bison horn.
    * Epigraphy: Boruntun ("Brands, not letters") — STRICT 0% phonetic alphabet; stamped geometric
      livestock/salamander *tamga* brands only!

Deliverables (38 1K PBR `.glb`s in `godot/data/characters/pieces/props/`):
  - 3 Missing Arsenal GLB Completions (already in `godot_native_props.json`; `.glb` written & audited,
    omitted from `hykkousoi_scyvoi_props_manifest.json` `props` list):
      `msh_hykkousoi_boarding_drepane`, `msh_hykkousoi_pelta_shield`, `msh_hykkousoi_toxotes_horn_bow`
  - 35 Manifest Props & Progressive Edibles (written to `out/hykkousoi_scyvoi_props_manifest.json`):
      * 3 Ported Scyvoi Core Props: `msh_scyvoi_fire_lance_hook`, `msh_scyvoi_round_shield`, `scyvoi_kumis_horn_flask`
      * 13 Net-New Hykkousoi Props (`hyk_*`)
      * 13 Net-New Scyvoi / Borunsa Props (`scv_*`)
      * 6 Net-New Progressive Edibles (`Bite_*` / `Sip_*` w/ `Bite_0..2` or `Sip_0..2`)

Strict Isolation:
  - Writes ONLY `godot/tools/godot_native_garments/out/hykkousoi_scyvoi_props_manifest.json`
    and the 38 owned `.glb` files in `godot/data/characters/pieces/props/`.
  - Touches ZERO shared registries.
"""
from __future__ import annotations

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
MANIFEST_OUT = HERE / "out" / "hykkousoi_scyvoi_props_manifest.json"

PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
LIBRARY_ROOT = REPO_ROOT / "core" / "materials" / "library"

for _p in (str(HERE), str(TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

from _trailside_pbr import _compute_lengyel_tangents, assert_glb_100pct_pbr  # noqa: E402

TAU = 2.0 * math.pi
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
            r_cnt, c_cnt = pts.shape[:2]
            flat_p = pts.reshape(-1, 3)
            flat_uv = uvs.reshape(-1, 2)
            flat_uv2 = uv2s.reshape(-1, 2) if uv2s is not None else np.zeros_like(flat_uv)
            tris = []
            for i in range(r_cnt - 1):
                for j in range(c_cnt - 1):
                    a = i * c_cnt + j
                    b = (i + 1) * c_cnt + j
                    c = (i + 1) * c_cnt + (j + 1)
                    d = i * c_cnt + (j + 1)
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
        v = np.broadcast_to((np.arange(h, dtype=np.float32)[:, None] + 0.5) / max(h, 1), (h, w))
        u = np.broadcast_to((np.arange(w, dtype=np.float32)[None, :] + 0.5) / max(w, 1), (h, w))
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
        if relief_kind == "shell_fluted":
            saw = 0.5 + 0.5 * np.cos(TAU * u * 18.0)
            growth = 0.12 * np.sin(TAU * v * 28.0)
            return np.clip(0.32 + 0.52 * (saw ** 0.7) + growth, 0.0, 1.0), np.clip(0.70 + 0.30 * saw, 0.58, 1.0), None
        if relief_kind == "horn_annulated":
            ann = 0.5 + 0.5 * np.sin(TAU * v * 24.0 + 0.35 * np.sin(TAU * u * 5.0))
            return np.clip(0.28 + 0.58 * ann, 0.0, 1.0), np.clip(0.68 + 0.32 * ann, 0.56, 1.0), None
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


# ===========================================================================================================
# 1. GEOMETRY PRIMITIVES & EPIGRAPHIC BAND PAINTERS
# ===========================================================================================================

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
    r_n, c_n = len(pts_c), n_seg + 1
    grid = np.zeros((r_n, c_n, 3), dtype=np.float32)
    uvs = np.zeros((r_n, c_n, 2), dtype=np.float32)
    uv2s = np.zeros((r_n, c_n, 2), dtype=np.float32)
    prev_n = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    for i in range(r_n):
        tang = (pts_c[1] - pts_c[0]) if i == 0 else ((pts_c[-1] - pts_c[-2]) if i == r_n - 1 else (pts_c[i + 1] - pts_c[i - 1]))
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
        vc = i / float(max(r_n - 1, 1))
        for j in range(c_n):
            ang = (j % n_seg) * (TAU / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang + twist_rad * vc)
            grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn * fl) + b_vec * (math.sin(ang) * rb * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _add_lathe_y(
    mesh: _GnatNamespace.NativePropMesh,
    profile_yr: Sequence[Tuple[float, float]],
    n_seg: int = 26,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale_xz: Tuple[float, float] = (1.0, 1.0),
    flute_amp: float = 0.0,
    flute_freq: int = 8,
) -> None:
    r_n, c_n = len(profile_yr), n_seg + 1
    grid = np.zeros((r_n, c_n, 3), dtype=np.float32)
    uvs = np.zeros((r_n, c_n, 2), dtype=np.float32)
    uv2s = np.zeros((r_n, c_n, 2), dtype=np.float32)
    ox, oy, oz = offset
    sx, sz = scale_xz
    for i, (yv, rv) in enumerate(profile_yr):
        vc = i / float(max(r_n - 1, 1))
        for j in range(c_n):
            ang = (j % n_seg) * (TAU / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
            grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + yv, oz + math.sin(ang) * rv * sz * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _add_lathe_x(
    mesh: _GnatNamespace.NativePropMesh,
    profile_xr: Sequence[Tuple[float, float]],
    n_seg: int = 28,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale_yz: Tuple[float, float] = (1.0, 1.0),
    theta0: float = 0.0,
    theta1: float = TAU,
) -> None:
    """Lathe about X axis (`(x, radius)` in Y-Z plane), ideal for `low_turn: 90` shields facing `-X`."""
    r_n, c_n = len(profile_xr), n_seg + 1
    grid = np.zeros((r_n, c_n, 3), dtype=np.float32)
    uvs = np.zeros((r_n, c_n, 2), dtype=np.float32)
    uv2s = np.zeros((r_n, c_n, 2), dtype=np.float32)
    ox, oy, oz = offset
    sy, sz = scale_yz
    for i, (xv, rv) in enumerate(profile_xr):
        vc = i / float(max(r_n - 1, 1))
        for j in range(c_n):
            u_f = j / float(n_seg)
            ang = theta0 + (theta1 - theta0) * u_f
            grid[i, j] = (ox + xv, oy + math.cos(ang) * rv * sy, oz + math.sin(ang) * rv * sz)
            uvs[i, j] = (u_f, vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _add_ring_xz(
    mesh: _GnatNamespace.NativePropMesh,
    center: Tuple[float, float, float],
    r_maj: float,
    r_min: float,
    mat_slot: int = 0,
    n_u: int = 20,
    n_v: int = 8,
    tilt_x: float = 0.0,
    tilt_z: float = 0.0,
) -> None:
    cx, cy, cz = center
    cx_r, sx_r = math.cos(tilt_x), math.sin(tilt_x)
    cz_r, sz_r = math.cos(tilt_z), math.sin(tilt_z)
    grid = np.zeros((n_u + 1, n_v + 1, 3), dtype=np.float32)
    uvs = np.zeros((n_u + 1, n_v + 1, 2), dtype=np.float32)
    for i in range(n_u + 1):
        a = (i % n_u) * (TAU / n_u)
        ca, sa = math.cos(a), math.sin(a)
        for j in range(n_v + 1):
            b = (j % n_v) * (TAU / n_v)
            rr = r_maj + r_min * math.cos(b)
            px, py, pz = rr * ca, r_min * math.sin(b), rr * sa
            py1, pz1 = py * cx_r - pz * sx_r, py * sx_r + pz * cx_r
            px2, py2 = px * cz_r - py1 * sz_r, px * sz_r + py1 * cz_r
            grid[i, j] = (cx + px2, cy + py2, cz + pz1)
            uvs[i, j] = (i / float(n_u), j / float(n_v))
    mesh._append_grid(grid, uvs, mat_slot)


def _add_blade_ribbon(
    mesh: _GnatNamespace.NativePropMesh,
    spine_yz: Sequence[Tuple[float, float]],
    edge_yz: Sequence[Tuple[float, float]],
    half_thick: Sequence[float],
    mat_slot: int = 0,
) -> None:
    """Sculpted diamond-section double-sided blade ribbon in Y-Z plane (sharp edge & ridged midrib)."""
    n = len(spine_yz)
    assert len(edge_yz) == n and len(half_thick) == n
    grid = np.zeros((n, 5, 3), dtype=np.float32)
    uvs = np.zeros((n, 5, 2), dtype=np.float32)
    uv2s = np.zeros((n, 5, 2), dtype=np.float32)
    for i in range(n):
        sy, sz = spine_yz[i]
        ey, ez = edge_yz[i]
        my, mz = 0.5 * (sy + ey), 0.5 * (sz + ez)
        ht = half_thick[i]
        vc = i / float(max(n - 1, 1))
        pts_row = [
            (0.0, sy, sz),
            (+ht, my, mz),
            (0.0, ey, ez),
            (-ht, my, mz),
            (0.0, sy, sz),
        ]
        for j, pt in enumerate(pts_row):
            grid[i, j] = pt
            uvs[i, j] = (j / 4.0, vc)
            uv2s[i, j] = (1.0 if j in (0, 2, 4) else -1.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _draw_hykkousik_glyph(
    dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, idx: int, cx: float, cy: float, r: float, col: Tuple[int, int, int], lw: int
) -> None:
    """Vector-drawn Ancient gene-lab Greek biological characters (`Σ, Δ, Ω, ψ, λ, κ, α` + wind-over-wave stop). 0% English!"""
    kind = idx % 8
    if kind == 0:  # Σ
        pts = [(cx + r * 0.7, cy - r * 0.8), (cx - r * 0.7, cy - r * 0.8), (cx + r * 0.1, cy), (cx - r * 0.7, cy + r * 0.8), (cx + r * 0.7, cy + r * 0.8)]
        dc.line(pts, fill=col, width=lw)
        dh.line(pts, fill=232, width=lw)
    elif kind == 1:  # Δ
        pts = [(cx, cy - r * 0.82), (cx + r * 0.78, cy + r * 0.78), (cx - r * 0.78, cy + r * 0.78), (cx, cy - r * 0.82)]
        dc.line(pts, fill=col, width=lw)
        dh.line(pts, fill=232, width=lw)
    elif kind == 2:  # Ω
        dc.arc([cx - r * 0.72, cy - r * 0.82, cx + r * 0.72, cy + r * 0.56], 150, 390, fill=col, width=lw)
        dh.arc([cx - r * 0.72, cy - r * 0.82, cx + r * 0.72, cy + r * 0.56], 150, 390, fill=232, width=lw)
        for s in (-1, 1):
            dc.line([(cx + s * r * 0.85, cy + r * 0.72), (cx + s * r * 0.34, cy + r * 0.72)], fill=col, width=lw)
            dh.line([(cx + s * r * 0.85, cy + r * 0.72), (cx + s * r * 0.34, cy + r * 0.72)], fill=232, width=lw)
    elif kind == 3:  # ψ
        dc.line([(cx, cy - r * 0.85), (cx, cy + r * 0.85)], fill=col, width=lw)
        dh.line([(cx, cy - r * 0.85), (cx, cy + r * 0.85)], fill=232, width=lw)
        dc.arc([cx - r * 0.72, cy - r * 0.72, cx + r * 0.72, cy + r * 0.25], 0, 180, fill=col, width=lw)
        dh.arc([cx - r * 0.72, cy - r * 0.72, cx + r * 0.72, cy + r * 0.25], 0, 180, fill=232, width=lw)
    elif kind == 4:  # λ
        dc.line([(cx - r * 0.55, cy - r * 0.82), (cx + r * 0.65, cy + r * 0.82)], fill=col, width=lw)
        dc.line([(cx + r * 0.05, cy), (cx - r * 0.65, cy + r * 0.82)], fill=col, width=lw)
        dh.line([(cx - r * 0.55, cy - r * 0.82), (cx + r * 0.65, cy + r * 0.82)], fill=232, width=lw)
        dh.line([(cx + r * 0.05, cy), (cx - r * 0.65, cy + r * 0.82)], fill=232, width=lw)
    elif kind == 5:  # κ
        dc.line([(cx - r * 0.55, cy - r * 0.82), (cx - r * 0.55, cy + r * 0.82)], fill=col, width=lw)
        dc.line([(cx + r * 0.62, cy - r * 0.72), (cx - r * 0.45, cy + r * 0.05), (cx + r * 0.66, cy + r * 0.80)], fill=col, width=lw)
        dh.line([(cx - r * 0.55, cy - r * 0.82), (cx - r * 0.55, cy + r * 0.82)], fill=232, width=lw)
        dh.line([(cx + r * 0.62, cy - r * 0.72), (cx - r * 0.45, cy + r * 0.05), (cx + r * 0.66, cy + r * 0.80)], fill=232, width=lw)
    elif kind == 6:  # α
        dc.ellipse([cx - r * 0.68, cy - r * 0.52, cx + r * 0.32, cy + r * 0.52], outline=col, width=lw)
        dc.line([(cx + r * 0.25, cy - r * 0.52), (cx + r * 0.72, cy + r * 0.56)], fill=col, width=lw)
        dh.ellipse([cx - r * 0.68, cy - r * 0.52, cx + r * 0.32, cy + r * 0.52], outline=232, width=lw)
    else:  # Wind-over-wave full stop
        pts_w = [(cx - r * 0.75 + k * r * 0.38, cy + (r * 0.25 if k % 2 else -r * 0.10)) for k in range(5)]
        dc.line(pts_w, fill=col, width=lw)
        dc.arc([cx - r * 0.45, cy - r * 0.75, cx + r * 0.45, cy - r * 0.15], 190, 350, fill=col, width=lw)
        dh.line(pts_w, fill=232, width=lw)


def _custom_hykkousik_slate_band(sh: int, sw: int) -> Dict[str, Any]:
    """Painted 1K karst-marble & nacre biological assay slate etched in Hykkousik Greek symbols (0% English, 0% screens)."""
    px = min(18, max(2, sw // 12))
    py = min(12, max(2, sh // 10))
    im = Image.new("RGB", (sw, sh), (232, 228, 220))
    hm = Image.new("L", (sw, sh), 132)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    if sw > 2 * px and sh > 2 * py:
        aril_blue = (34, 92, 148)
        bay_purple = (112, 34, 92)
        bronze = (168, 126, 58)
        dc.rectangle([px, py, sw - px, sh - py], outline=bronze, width=max(2, py // 2))
        dh.rectangle([px, py, sw - px, sh - py], outline=220, width=max(2, py // 2))
        n_rows = 2 if sh >= 96 else 1
        for ri in range(n_rows):
            cy = py + (ri + 0.5) * ((sh - 2 * py) / n_rows)
            rad = min(22.0, (sh - 2 * py) / (2.8 * n_rows))
            for gi in range(8):
                cx = px + (gi + 0.5) * ((sw - 2 * px) / 8.0)
                _draw_hykkousik_glyph(
                    dc, dh, gi + ri * 3, cx, cy, rad,
                    aril_blue if (gi + ri) % 2 == 0 else bay_purple,
                    max(2, int(rad * 0.22)),
                )
    srgb = np.asarray(im, dtype=np.float32) / 255.0
    hgt = np.asarray(hm, dtype=np.float32) / 255.0
    return {
        "albedo_lin": np.power(np.clip(srgb, 0.0, 1.0), 2.2),
        "height": hgt,
        "ao": np.clip(0.75 + 0.25 * hgt, 0.55, 1.0),
        "roughness": np.clip(0.32 - 0.10 * (hgt - 0.5), 0.16, 0.52),
        "metallic": np.where(hgt > 0.78, 0.35, 0.05).astype(np.float32),
        "normal_strength": 3.0,
    }


def _custom_boruntun_tamga_band(sh: int, sw: int) -> Dict[str, Any]:
    """Stamped geometric Boruntun *tamga* brand band (ram's-horn curls, salamander fork & fire-diamond — 0% letters!)."""
    px = min(18, max(2, sw // 12))
    py = min(12, max(2, sh // 10))
    im = Image.new("RGB", (sw, sh), (146, 36, 32))
    hm = Image.new("L", (sw, sh), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    if sw > 2 * px and sh > 2 * py:
        cream = (236, 226, 202)
        saffron = (226, 166, 38)
        indigo = (38, 48, 92)
        dc.rectangle([px, py, sw - px, sh - py], outline=saffron, width=max(2, py // 2))
        dh.rectangle([px, py, sw - px, sh - py], outline=228, width=max(2, py // 2))
        cy = sh * 0.5
        rad = min(34.0, (sh - 2 * py) * 0.38)
        lw = max(3, int(rad * 0.20))
        for ti in range(4):
            cx = px + (ti + 0.5) * ((sw - 2 * px) / 4.0)
            # Central fire-lozenge + twin opposing ram/salamander horn-fork tamga strokes
            d_pts = [(cx, cy - rad * 0.75), (cx + rad * 0.65, cy), (cx, cy + rad * 0.75), (cx - rad * 0.65, cy), (cx, cy - rad * 0.75)]
            dc.line(d_pts, fill=cream if ti % 2 == 0 else saffron, width=lw)
            dh.line(d_pts, fill=236, width=lw)
            for s in (-1, 1):
                h_pts = [
                    (cx, cy),
                    (cx + s * rad * 0.92, cy - rad * 0.55),
                    (cx + s * rad * 1.15, cy - rad * 0.10),
                    (cx + s * rad * 0.82, cy + rad * 0.25),
                ]
                dc.line(h_pts, fill=indigo if ti % 2 else cream, width=lw)
                dh.line(h_pts, fill=232, width=lw)
    srgb = np.asarray(im, dtype=np.float32) / 255.0
    hgt = np.asarray(hm, dtype=np.float32) / 255.0
    return {
        "albedo_lin": np.power(np.clip(srgb, 0.0, 1.0), 2.2),
        "height": hgt,
        "ao": np.clip(0.72 + 0.28 * hgt, 0.52, 1.0),
        "roughness": np.full((sh, sw), 0.74, dtype=np.float32),
        "metallic": np.zeros((sh, sw), dtype=np.float32),
        "normal_strength": 3.2,
    }


# ===========================================================================================================
# 2. CANONICAL PROP LISTS (3 MISSING ARSENAL GLBS + 35 MANIFEST PROPS = 38 GLBS)
# ===========================================================================================================

ARSENAL_3_COMPLETIONS: List[str] = [
    "msh_hykkousoi_boarding_drepane",
    "msh_hykkousoi_pelta_shield",
    "msh_hykkousoi_toxotes_horn_bow",
]

MANIFEST_35_PROPS: List[str] = [
    # 3 Ported Scyvoi Core Props
    "msh_scyvoi_fire_lance_hook",
    "msh_scyvoi_round_shield",
    "scyvoi_kumis_horn_flask",
    # 13 Net-New Hykkousoi Props
    "hyk_pearl_diver_abalone_pry",
    "hyk_nacre_grafting_scalpel",
    "hyk_gill_hydration_sponge_ampulla",
    "hyk_amphitriton_bronze_psephos_token",
    "hyk_genelab_etched_vial_slate",
    "hyk_murex_purple_skimmer_ladle",
    "hyk_aril_blue_pestle_shell",
    "hyk_tethis_arcology_rivet_chisel",
    "hyk_trigon_stone_orchid_basket",
    "hyk_pontus_sulfur_ladle",
    "hyk_nephtos_shipwright_bronze_adze",
    "hyk_nautilus_aulos_double_flute",
    "hyk_archon_nacre_trident_sceptre",
    # 13 Net-New Scyvoi / Borunsa Props
    "scv_tamga_branding_iron",
    "scv_kiln_fire_tinder_horn",
    "scv_myrrh_resin_scraping_adze",
    "scv_ebon_scrap_bloom_tongs",
    "scv_felt_fulling_beater",
    "scv_kilim_comb_shuttle",
    "scv_baelu_cistern_waterskin",
    "scv_chariot_linchpin_maul",
    "scv_salamander_nose_ring_lead",
    "scv_horsehair_kobuz_fiddle",
    "scv_firebreak_beater_flail",
    "scv_kopje_granophyre_sling",
    "scv_ashmillet_winnowing_fork",
    # 6 Net-New Progressive Edibles
    "Bite_HykkousoiPickledOysterSkewer",
    "Bite_HykkousoiOlivePomeloBarleyCake",
    "Sip_HykkousoiResinatedSeaWineKylix",
    "Sip_TrigonStoneOrchidTisaneCup",
    "Bite_ScyvoiSmokedBisonCarobFlatbread",
    "Sip_ScyvoiFermentedKumisHorn",
]

ALL_38_ALLOWED = set(ARSENAL_3_COMPLETIONS + MANIFEST_35_PROPS)


def _export_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
    stage_nodes: Optional[Sequence[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[Sequence[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    assert prop_id in ALL_38_ALLOWED, f"Unexpected prop_id outside Wave #4 ownership: {prop_id}"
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
            ao_1k[y0:y1] = np.clip(res["ao"], 0.30, 1.0)
            rgh_1k[y0:y1] = np.clip(res["roughness"], 0.06, 0.96)
            met_1k[y0:y1] = np.clip(res["metallic"], 0.0, 1.0)
            nrm_s = gnat._sobel_height_to_normal(res["height"].astype(np.float32), float(res.get("normal_strength", 3.0)))
            nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)
            continue

        col_lin = np.asarray(
            gnat.srgb_hex_to_lin(sm["color"]) if isinstance(sm["color"], str) else sm["color"],
            dtype=np.float32,
        )
        met = float(sm.get("metallic", 0.0))
        rgh = float(sm.get("roughness", 0.50))
        relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else "shell_fluted"))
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
                rgh_arr = np.clip(0.65 * rgh + 0.35 * lrgh, 0.06, 0.94)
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
    nrm_512 = 0.25 * (nrm[0::2, 0::2] + nrm[1::2, 0::2] + nrm[0::2, 1::2] + nrm[1::2, 1::2])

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
        p_all = np.concatenate(m_obj.P, axis=0).astype(np.float32)
        n_all = np.concatenate(m_obj.N, axis=0).astype(np.float32)
        uv_raw = np.concatenate(m_obj.UV, axis=0).astype(np.float32)
        uv2_all = np.concatenate(m_obj.UV2, axis=0).astype(np.float32)
        m_all = np.concatenate(m_obj.MAT_ID, axis=0)
        assert len(p_all) < 65535, f"{prop_id}:{m_name} exceeds u16 index limit ({len(p_all)})"
        t_all = np.concatenate(m_obj.T, axis=0).astype(np.uint16)

        uv_all = uv_raw.copy()
        for si in range(n_slots):
            mask = m_all == si
            v0 = (si * band_h + 2.0) / H
            v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 2.0) / H
            uv_all[mask, 1] = v0 + np.clip(uv_raw[mask, 1], 0.0, 1.0) * (v1 - v0)

        tan_all = gnat.compute_lengyel_tangents(p_all, n_all, uv_all, t_all.astype(np.int32))
        return {
            "name": m_name,
            "primitives": [{
                "attributes": {
                    "POSITION": _put_arr(p_all, 5126, "VEC3", 34962, minmax=True),
                    "NORMAL": _put_arr(n_all, 5126, "VEC3", 34962),
                    "TANGENT": _put_arr(tan_all, 5126, "VEC4", 34962),
                    "TEXCOORD_0": _put_arr(uv_all, 5126, "VEC2", 34962),
                    "TEXCOORD_1": _put_arr(uv2_all, 5126, "VEC2", 34962),
                },
                "indices": _put_arr(t_all.reshape(-1), 5123, "SCALAR", 34963),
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
    Image.fromarray(np.rint(np.clip(nrm_512, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(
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
        "asset": {"version": "2.0", "generator": "Krator Hykkousoi & Scyvoi 1K Prop Compiler v2"},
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
    js = json.dumps(gltf_j, separators=(",", ":"), allow_nan=False).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    out_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )

    rec: Dict[str, Any] = {
        "id": prop_id,
        "name": prop_meta["label"],
        "label": prop_meta["label"],
        "glb": f"pieces/props/{prop_id}.glb",
        "godot_native": True,
    }
    rec.update(prop_meta)
    return rec


# ===========================================================================================================
# 3. GROUP A — 3 MISSING ARSENAL GLB COMPLETIONS (WRITTEN TO DISK, OMITTED FROM MANIFEST)
# ===========================================================================================================

def build_arsenal_3_missing_glbs() -> List[str]:
    done: List[str] = []

    # A1. msh_hykkousoi_boarding_drepane (R, spear, support=[0,0.24,0, 0,0.54,0], blade=[0.84, 1.20])
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.68, 0.008), (-0.64, 0.022), (-0.56, 0.016)], n_seg=14, mat_slot=1)
    _add_swept_tube(m, [(0.0, -0.56, 0.0), (0.0, 0.80, 0.0)], [(0.0155, 0.0155), (0.0165, 0.0165)], mat_slot=0, n_seg=14)
    for yb in (0.0, 0.39, 0.81):
        _add_lathe_y(m, [(yb - 0.035, 0.0175), (yb, 0.0205), (yb + 0.035, 0.0175)], n_seg=16, mat_slot=2)
    # Socketed bronze drepane naval boarding sickle-bill (concave cutting hook curving forward +Z, plus dorsal spear tip)
    sp_hook, ed_hook, th_hook = [], [], []
    for k in range(15):
        u = k / 14.0
        ang = u * 1.65
        sy = 0.84 + 0.25 * math.sin(ang * 0.92) + 0.06 * u
        sz = -0.016 + 0.16 * (1.0 - math.cos(ang))
        ey = sy - 0.036 * math.sin(ang) + 0.018 * (1.0 - u)
        ez = sz + 0.056 * (1.0 - 0.65 * u)
        sp_hook.append((sy, sz))
        ed_hook.append((ey, ez))
        th_hook.append(0.009 * (1.0 - 0.72 * u) + 0.0015)
    _add_blade_ribbon(m, sp_hook, ed_hook, th_hook, mat_slot=1)
    _add_blade_ribbon(
        m,
        [(0.84, -0.018), (1.02, -0.016), (1.20, 0.0)],
        [(0.84, 0.020), (1.02, 0.018), (1.20, 0.0)],
        [0.010, 0.007, 0.0015],
        mat_slot=1,
    )
    _export_prop_glb(
        "msh_hykkousoi_boarding_drepane", m,
        [
            {"color": "#8c784c", "metallic": 0.0, "roughness": 0.56, "library": "wood.beam"},
            {"color": "#c89644", "metallic": 0.90, "roughness": 0.26, "library": "metal.bronze.leafscale"},
            {"color": "#eae6ec", "metallic": 0.30, "roughness": 0.18, "pattern": "hykkousoi/nacre-meander-inlay", "pat_mix": 0.72, "library": "shell.nacre.ys"},
        ],
        {
            "label": "Hykkousoi Bronze & Nacre Boarding Drepane",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.24, 0.0, 0.0, 0.54, 0.0], "blade": [0.84, 1.2],
        },
    )
    done.append("msh_hykkousoi_boarding_drepane")

    # A2. msh_hykkousoi_pelta_shield (L, shield, low_turn: 90 — Y-Z plane, front facing -X, crescent notch at top -Y!)
    m = gnat.NativePropMesh()
    # Pelta crescent disc in Y-Z plane (`theta` skipping the top `-Y` crescent bite around `theta = pi`!)
    # Notice in `_add_lathe_x`: `y = cos(ang) * r`, `z = sin(ang) * r`, so `ang = pi` is `-Y` (thumb/top side in LeftHand)!
    _add_lathe_x(
        m,
        [(-0.022, 0.012), (-0.044, 0.12), (-0.036, 0.24), (-0.024, 0.295), (-0.016, 0.295), (-0.018, 0.012)],
        n_seg=32, mat_slot=0, scale_yz=(0.94, 1.06), theta0=-0.72 * math.pi, theta1=0.72 * math.pi,
    )
    # Central bronze & nacre scallop boss facing -X
    _add_lathe_x(
        m,
        [(-0.072, 0.004), (-0.064, 0.046), (-0.044, 0.078), (-0.038, 0.080)],
        n_seg=20, mat_slot=1,
    )
    # Crescent horn rim tips & bronze edge binding
    pts_rim = []
    rads_rim = []
    for k in range(29):
        ang = (-0.72 + 1.44 * (k / 28.0)) * math.pi
        pts_rim.append((-0.022, math.cos(ang) * 0.295 * 0.94, math.sin(ang) * 0.295 * 1.06))
        rads_rim.append((0.009, 0.009))
    _add_swept_tube(m, pts_rim, rads_rim, mat_slot=1, n_seg=8)
    # Rear grip handle at palm (0, 0, 0) on +X side of shield backing
    _add_swept_tube(
        m,
        [(-0.016, -0.072, 0.0), (0.002, -0.052, 0.0), (0.002, 0.052, 0.0), (-0.016, 0.072, 0.0)],
        [(0.011, 0.011)] * 4, mat_slot=2, n_seg=10,
    )
    _export_prop_glb(
        "msh_hykkousoi_pelta_shield", m,
        [
            {"color": "#e4e0e8", "metallic": 0.32, "roughness": 0.20, "pattern": "hykkousoi/nacre-bronze-scale", "pat_mix": 0.76, "library": "shell.nacre.ys"},
            {"color": "#c89642", "metallic": 0.90, "roughness": 0.25, "library": "metal.bronze.cast"},
            {"color": "#6c5636", "metallic": 0.00, "roughness": 0.60, "library": "leather.cuir_bouilli"},
        ],
        {"label": "Hykkousoi Pelta Shield", "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90},
    )
    done.append("msh_hykkousoi_pelta_shield")

    # A3. msh_hykkousoi_toxotes_horn_bow (L, bow, string=[0.0, 0.593, -0.105, 0.0, -0.593, -0.105], 0 static string!)
    m = gnat.NativePropMesh()
    for sgn in (1.0, -1.0):
        pts_limb = []
        rads_limb = []
        for k in range(25):
            u = k / 24.0
            yv = sgn * (0.65 * u)
            # Double-curved Cretan/Scythian sigma profile hitting exact nock z = -0.105 at y = +-0.593 (u = 0.9123)!
            zv = 0.62 * (u ** 1.35) * ((1.0 - u) ** 1.65) - 0.1455 * (u ** 2.6)
            rv = 0.0175 * (1.0 - 0.56 * (u ** 1.3))
            pts_limb.append((0.0, yv, zv))
            rads_limb.append((rv * 0.88, rv * 1.12))
        _add_swept_tube(m, pts_limb, rads_limb, mat_slot=0, n_seg=14, flute_amp=0.06, flute_freq=6)
        # Bronze & nacre siyah nock caps at y = +-0.593, z = -0.105
        _add_lathe_y(
            m,
            [(-0.022, 0.011), (0.0, 0.014), (0.022, 0.009)],
            n_seg=12, mat_slot=1, offset=(0.0, sgn * 0.593, -0.105),
        )
    # Central nacre-meander & bronze riser grip at (0, 0, 0)
    _add_lathe_y(
        m,
        [(-0.085, 0.017), (-0.055, 0.020), (0.0, 0.019), (0.055, 0.020), (0.085, 0.017)],
        n_seg=16, mat_slot=2,
    )
    _export_prop_glb(
        "msh_hykkousoi_toxotes_horn_bow", m,
        [
            {"color": "#4e4032", "metallic": 0.0, "roughness": 0.38, "relief": "horn_annulated", "library": "organic.bone"},
            {"color": "#c89642", "metallic": 0.90, "roughness": 0.25, "library": "metal.bronze.cast"},
            {"color": "#e8e4ec", "metallic": 0.30, "roughness": 0.18, "pattern": "hykkousoi/nacre-meander-inlay", "pat_mix": 0.74, "library": "shell.nacre.ys"},
        ],
        {
            "label": "Hykkousoi Toxotes Ibex-Horn Composite Bow",
            "hand": "L", "kind": "bow", "grip": "fist",
            "arrow_arm": 1.65, "string": [0.0, 0.593, -0.105, 0.0, -0.593, -0.105], "arrow": "arrow",
        },
    )
    done.append("msh_hykkousoi_toxotes_horn_bow")
    return done


# ===========================================================================================================
# 4. GROUP B — 35 MANIFEST PROPS & PROGRESSIVE EDIBLES
# ===========================================================================================================

def build_manifest_35_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # --- 1..3: PORTED 3 SCYVOI CORE PROPS ---

    # 1. msh_scyvoi_fire_lance_hook (R, spear, blade=[1.14, 1.48], support=[0,0.26,0, 0,0.68,0])
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.72, 0.007), (-0.67, 0.021), (-0.59, 0.0155)], n_seg=12, mat_slot=1)
    _add_swept_tube(m, [(0.0, -0.59, 0.0), (0.0, 1.12, 0.0)], [(0.015, 0.015), (0.016, 0.016)], mat_slot=0, n_seg=14)
    # Carved bone & tamga-felt pennant collar below iron socket
    _add_lathe_y(m, [(1.04, 0.017), (1.09, 0.023), (1.14, 0.019)], n_seg=14, mat_slot=2)
    m.add_box((0.0, 1.01, -0.048), (0.004, 0.055, 0.042), mat_slot=3)
    # Leaf-shaped Fort Ebon black-iron lance blade (1.14..1.48) + forward fire-fruit reaping goad hook
    _add_blade_ribbon(
        m,
        [(1.14, -0.022), (1.26, -0.028), (1.38, -0.016), (1.48, 0.0)],
        [(1.14, 0.022), (1.26, 0.028), (1.38, 0.016), (1.48, 0.0)],
        [0.011, 0.009, 0.006, 0.0015],
        mat_slot=1,
    )
    _add_swept_tube(
        m,
        [(0.0, 1.17, 0.016), (0.0, 1.23, 0.078), (0.0, 1.18, 0.112), (0.0, 1.13, 0.095)],
        [(0.010, 0.008), (0.008, 0.006), (0.005, 0.004), (0.002, 0.002)],
        mat_slot=1, n_seg=10,
    )
    props.append(_export_prop_glb(
        "msh_scyvoi_fire_lance_hook", m,
        [
            {"color": "#6e4a2e", "metallic": 0.0, "roughness": 0.56, "library": "wood.timber"},
            {"color": "#383a3e", "metallic": 0.88, "roughness": 0.34, "library": "metal.iron.pitted"},
            {"color": "#e6dcc2", "metallic": 0.0, "roughness": 0.40, "library": "organic.bone"},
            {"custom_band_fn": _custom_boruntun_tamga_band},
        ],
        {
            "label": "Scyvoi Bone-and-Iron Salamander-Rider Fire-Fruit Goad-Lance",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.26, 0.0, 0.0, 0.68, 0.0],
            "blade": [1.14, 1.48],
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Arms",
        },
    ))

    # 2. msh_scyvoi_round_shield (L, shield, low_turn: 90 — Y-Z plane, front facing -X, 0% letters!)
    m = gnat.NativePropMesh()
    _add_lathe_x(
        m,
        [(-0.022, 0.010), (-0.048, 0.14), (-0.038, 0.26), (-0.022, 0.29), (-0.014, 0.29), (-0.016, 0.010)],
        n_seg=32, mat_slot=0,
    )
    # Central Fort Ebon steel umbo boss + 6 brass rim bosses facing -X
    _add_lathe_x(m, [(-0.084, 0.004), (-0.072, 0.045), (-0.048, 0.076), (-0.042, 0.078)], n_seg=20, mat_slot=2)
    _add_lathe_x(m, [(-0.028, 0.282), (-0.028, 0.296), (-0.012, 0.296), (-0.012, 0.282)], n_seg=32, mat_slot=1)
    for k in range(6):
        a = k * (TAU / 6.0)
        _add_lathe_x(
            m, [(-0.048, 0.003), (-0.040, 0.018), (-0.032, 0.020)],
            n_seg=10, mat_slot=1, offset=(0.0, math.cos(a) * 0.21, math.sin(a) * 0.21),
        )
    # Rear leather handle at palm (0,0,0)
    _add_swept_tube(
        m,
        [(-0.014, -0.074, 0.0), (0.003, -0.052, 0.0), (0.003, 0.052, 0.0), (-0.014, 0.074, 0.0)],
        [(0.012, 0.012)] * 4, mat_slot=3, n_seg=10,
    )
    props.append(_export_prop_glb(
        "msh_scyvoi_round_shield", m,
        [
            {"color": "#a8322a", "metallic": 0.0, "roughness": 0.68, "pattern": "scyvoi/medallion-salamander", "pat_mix": 0.78, "library": "cloth.felt.boiled"},
            {"color": "#c8963c", "metallic": 0.92, "roughness": 0.24, "library": "metal.brass.burnished"},
            {"color": "#464a50", "metallic": 0.90, "roughness": 0.30, "library": "metal.steel.hammered"},
            {"color": "#583820", "metallic": 0.0, "roughness": 0.58, "library": "leather.cuir_bouilli"},
        ],
        {
            "label": "Scyvoi Salamander-Hide & Tamga-Felt Round Shield",
            "hand": "L", "kind": "shield", "grip": "fist", "low_turn": 90,
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Arms",
        },
    ))

    # 3. scyvoi_kumis_horn_flask (R, tool, wide, upright=[0,1,0], point=[0.031, 0.103, 0.014], point_l=[0.031, -0.102, -0.062], Sip_0..2)
    m = gnat.NativePropMesh()
    pts_h = [
        (0.0, -0.125, -0.055),
        (0.0, -0.085, -0.025),
        (0.0, -0.030, -0.002),
        (0.0, 0.035, 0.018),
        (0.0, 0.095, 0.038),
    ]
    rads_h = [(0.006, 0.006), (0.018, 0.018), (0.028, 0.028), (0.035, 0.035), (0.040, 0.040)]
    _add_swept_tube(m, pts_h, rads_h, mat_slot=0, n_seg=20)
    # Brass chape & mouth collar + stamped tamga felt band
    _add_lathe_y(m, [(0.082, 0.040), (0.098, 0.043), (0.102, 0.039), (0.082, 0.036)], n_seg=20, mat_slot=1, offset=(0.0, 0.0, 0.038))
    _add_lathe_y(m, [(0.015, 0.033), (0.048, 0.037)], n_seg=18, mat_slot=2, offset=(0.0, 0.0, 0.014))
    sips_kh = []
    for si_k, (snm, sy_l, sr_l, sz_l) in enumerate([("Sip_0", 0.095, 0.034, 0.038), ("Sip_1", 0.076, 0.030, 0.031), ("Sip_2", 0.058, 0.026, 0.025)]):
        sm = gnat.NativePropMesh()
        _add_lathe_y(sm, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=18, mat_slot=3)
        sips_kh.append((snm, sm, (0.0, sy_l, sz_l), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "scyvoi_kumis_horn_flask", m,
        [
            {"color": "#58442e", "metallic": 0.0, "roughness": 0.36, "relief": "horn_annulated", "library": "organic.bone"},
            {"color": "#c8963c", "metallic": 0.92, "roughness": 0.24, "library": "metal.brass.burnished"},
            {"custom_band_fn": _custom_boruntun_tamga_band},
            {"color": "#f2ece0", "metallic": 0.0, "roughness": 0.14, "relief": ""},
        ],
        {
            "label": "Scyvoi Brass-Mounted Tamga-Branded Kumis Horn Flask",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.031, 0.103, 0.014],
            "point_l": [0.031, -0.102, -0.062],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Provisions",
        },
        stage_nodes=sips_kh,
        marker_nodes=[("Sip_Pos", (0.031, 0.103, 0.014), {"socket": "Sip_Pos"})],
    ))

    # --- 4..16: 13 NET-NEW HYKKOUSOI PROPS (`hyk_*`, ZERO ELECTRICAL TECH, 0% ENGLISH) ---

    # 4. hyk_pearl_diver_abalone_pry
    m = gnat.NativePropMesh()
    _add_ring_xz(m, (0.0, -0.105, 0.0), 0.022, 0.005, mat_slot=2, tilt_x=math.pi * 0.5)
    _add_lathe_y(m, [(-0.085, 0.014), (-0.055, 0.019), (0.045, 0.019), (0.075, 0.022), (0.085, 0.015)], n_seg=18, mat_slot=0, flute_amp=0.05, flute_freq=8)
    _add_blade_ribbon(
        m,
        [(0.085, -0.015), (0.19, -0.018), (0.28, -0.010), (0.33, 0.018)],
        [(0.085, 0.015), (0.19, 0.018), (0.28, 0.024), (0.33, 0.040)],
        [0.008, 0.007, 0.004, 0.0015],
        mat_slot=1,
    )
    m.add_box((0.0, 0.0, 0.019), (0.008, 0.046, 0.003), mat_slot=2)
    props.append(_export_prop_glb(
        "hyk_pearl_diver_abalone_pry", m,
        [
            {"color": "#8e7c4e", "metallic": 0.0, "roughness": 0.54, "library": "wood.beam"},
            {"color": "#b88a3e", "metallic": 0.90, "roughness": 0.26, "library": "metal.bronze.cast"},
            {"color": "#7ad0c8", "metallic": 0.35, "roughness": 0.16, "library": "shell.abalone"},
        ],
        {
            "label": "Hykkousoi Pearl-Diver Bronze & Abalone Reef-Pry",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Biotech & Sea-Trades",
        },
    ))

    # 5. hyk_nacre_grafting_scalpel
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.085, 0.004), (-0.065, 0.010), (0.0, 0.0115), (0.055, 0.0095), (0.072, 0.012)], n_seg=16, mat_slot=0, flute_amp=0.06, flute_freq=10)
    _add_lathe_y(m, [(0.072, 0.012), (0.094, 0.008)], n_seg=14, mat_slot=1)
    _add_blade_ribbon(
        m,
        [(0.094, -0.006), (0.142, -0.005), (0.182, 0.002)],
        [(0.094, 0.007), (0.142, 0.013), (0.182, 0.002)],
        [0.0035, 0.0025, 0.0008],
        mat_slot=1,
    )
    props.append(_export_prop_glb(
        "hyk_nacre_grafting_scalpel", m,
        [
            {"color": "#ece6f0", "metallic": 0.34, "roughness": 0.16, "library": "shell.nacre.ys"},
            {"color": "#c89642", "metallic": 0.92, "roughness": 0.20, "library": "metal.bronze"},
        ],
        {
            "label": "Hykkousoi Nacre-Handled Pearl-Grafting Bronze Scalpel",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Biotech & Sea-Trades",
        },
    ))

    # 6. hyk_gill_hydration_sponge_ampulla (L, tool, wide, upright=[0,1,0])
    m = gnat.NativePropMesh()
    _add_lathe_y(
        m,
        [(-0.082, 0.005), (-0.076, 0.036), (-0.030, 0.056), (0.025, 0.052), (0.058, 0.024), (0.082, 0.026)],
        n_seg=24, mat_slot=0, flute_amp=0.07, flute_freq=12,
    )
    _add_lathe_y(m, [(0.056, 0.025), (0.072, 0.029), (0.085, 0.027)], n_seg=20, mat_slot=1)
    # Plump damp sea-sponge hydration dome crowning the ampulla mouth for rib-gill misting
    _add_lathe_y(
        m,
        [(0.080, 0.024), (0.098, 0.040), (0.122, 0.036), (0.138, 0.018), (0.143, 0.003)],
        n_seg=20, mat_slot=2, flute_amp=0.09, flute_freq=9,
    )
    props.append(_export_prop_glb(
        "hyk_gill_hydration_sponge_ampulla", m,
        [
            {"color": "#f0e8dc", "metallic": 0.28, "roughness": 0.20, "library": "shell.conch"},
            {"color": "#b88a3e", "metallic": 0.90, "roughness": 0.26, "library": "metal.bronze.cast"},
            {"color": "#c89c52", "metallic": 0.0, "roughness": 0.84, "library": "organic.sponge.shoal"},
        ],
        {
            "label": "Hykkousoi Trueborn Rib-Gill Hydration Sponge Ampulla",
            "hand": "L", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Biotech & Sea-Trades",
        },
    ))

    # 7. hyk_amphitriton_bronze_psephos_token
    m = gnat.NativePropMesh()
    # Cast bronze kleroterion psephos voting disc with central axle-pin held in fingers
    _add_lathe_y(m, [(-0.045, 0.008), (0.055, 0.009)], n_seg=14, mat_slot=0)
    _add_lathe_x(
        m,
        [(-0.008, 0.004), (-0.008, 0.056), (0.008, 0.056), (0.008, 0.004)],
        n_seg=28, mat_slot=1, offset=(0.0, 0.055, 0.0),
    )
    _add_lathe_x(
        m,
        [(-0.013, 0.022), (-0.013, 0.036), (0.013, 0.036), (0.013, 0.022)],
        n_seg=22, mat_slot=2, offset=(0.0, 0.055, 0.0),
    )
    props.append(_export_prop_glb(
        "hyk_amphitriton_bronze_psephos_token", m,
        [
            {"color": "#c89642", "metallic": 0.92, "roughness": 0.24, "library": "metal.bronze.cast"},
            {"custom_band_fn": _custom_hykkousik_slate_band},
            {"color": "#e8e4ec", "metallic": 0.34, "roughness": 0.18, "pattern": "hykkousoi/nacre-meander-inlay", "pat_mix": 0.72, "library": "shell.nacre.ys"},
        ],
        {
            "label": "League of Amphitriton Bronze & Nacre Psephos Allotment Token",
            "hand": "R", "kind": "tool", "grip": "wide",
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Civic & Sacred",
        },
    ))

    # 8. hyk_genelab_etched_vial_slate (L, tool, wide — 0% electric screens, 0% English!)
    m = gnat.NativePropMesh()
    # Olive-wood & bronze frame cradling a white karst-marble Hykkousik biological slate + 3 stoppered sea-glass vials
    m.add_box((0.0, 0.025, 0.0), (0.088, 0.125, 0.011), mat_slot=0)
    m.add_box((0.0, 0.025, 0.010), (0.076, 0.110, 0.004), mat_slot=1)
    for vx in (-0.046, 0.0, 0.046):
        _add_lathe_y(
            m,
            [(-0.036, 0.003), (-0.032, 0.011), (0.028, 0.011), (0.038, 0.007), (0.046, 0.009)],
            n_seg=14, mat_slot=2, offset=(vx, 0.085, 0.022),
        )
        m.add_box((vx, 0.068, 0.016), (0.014, 0.006, 0.010), mat_slot=3)
    props.append(_export_prop_glb(
        "hyk_genelab_etched_vial_slate", m,
        [
            {"color": "#7e6c44", "metallic": 0.0, "roughness": 0.52, "library": "wood.beam"},
            {"custom_band_fn": _custom_hykkousik_slate_band},
            {"color": "#7cdcd2", "metallic": 0.10, "roughness": 0.12, "emissive": "#66e8d8", "emissive_energy": 0.65, "library": "tile.bath.lens"},
            {"color": "#b88a3e", "metallic": 0.90, "roughness": 0.26, "library": "metal.bronze.cast"},
        ],
        {
            "label": "Ys Drowned-Genelab Etched Hykkousik Assay Slate & Culture Vials",
            "hand": "L", "kind": "tool", "grip": "wide",
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Biotech & Sea-Trades",
        },
    ))

    # 9. hyk_murex_purple_skimmer_ladle
    m = gnat.NativePropMesh()
    _add_swept_tube(m, [(0.0, -0.14, 0.0), (0.0, 0.24, 0.0), (0.0, 0.28, 0.035)], [(0.012, 0.012), (0.010, 0.010), (0.009, 0.009)], mat_slot=0, n_seg=12)
    _add_lathe_y(m, [(-0.08, 0.013), (0.06, 0.014)], n_seg=14, mat_slot=1)
    # Perforated bronze skimmer bowl stained with Tyrian bay-purple murex dye crust
    _add_lathe_y(
        m,
        [(-0.028, 0.004), (-0.022, 0.048), (0.0, 0.072), (0.006, 0.074), (0.004, 0.066), (-0.016, 0.004)],
        n_seg=22, mat_slot=0, offset=(0.0, 0.29, 0.095),
    )
    _add_lathe_y(m, [(-0.008, 0.004), (-0.004, 0.060), (0.0, 0.004)], n_seg=18, mat_slot=2, offset=(0.0, 0.292, 0.095))
    props.append(_export_prop_glb(
        "hyk_murex_purple_skimmer_ladle", m,
        [
            {"color": "#b88a3e", "metallic": 0.90, "roughness": 0.28, "library": "metal.bronze.cast"},
            {"color": "#8e7c4e", "metallic": 0.0, "roughness": 0.56, "library": "wood.beam"},
            {"color": "#6e1c5e", "metallic": 0.05, "roughness": 0.34, "relief": "salamander_scute"},
        ],
        {
            "label": "Kallipolis Bay-Purple Murex Dyeworks Bronze Skimmer Ladle",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Biotech & Sea-Trades",
        },
    ))

    # 10. hyk_aril_blue_pestle_shell
    m = gnat.NativePropMesh()
    _add_lathe_y(
        m,
        [(-0.105, 0.008), (-0.095, 0.036), (-0.055, 0.034), (0.0, 0.019), (0.075, 0.021), (0.105, 0.028), (0.118, 0.005)],
        n_seg=22, mat_slot=0, flute_amp=0.05, flute_freq=10,
    )
    _add_lathe_y(m, [(-0.108, 0.006), (-0.092, 0.037), (-0.072, 0.035)], n_seg=22, mat_slot=2)
    _add_lathe_y(m, [(0.052, 0.022), (0.074, 0.024)], n_seg=18, mat_slot=1)
    props.append(_export_prop_glb(
        "hyk_aril_blue_pestle_shell", m,
        [
            {"color": "#ece8e0", "metallic": 0.12, "roughness": 0.24, "library": "rock.marble.white"},
            {"color": "#e8e4ec", "metallic": 0.34, "roughness": 0.16, "library": "shell.nacre.ys"},
            {"color": "#1e5ca8", "metallic": 0.04, "roughness": 0.44, "relief": "salamander_scute"},
        ],
        {
            "label": "Hykkousoi Marble & Nacre Aril-Blue Pigment Muller Pestle",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Biotech & Sea-Trades",
        },
    ))

    # 11. hyk_tethis_arcology_rivet_chisel
    m = gnat.NativePropMesh()
    # Heavy Tethis salvaged arcology rib-steel cold chisel w/ mushroomed striking head, bronze guard ring & rawhide grip
    _add_lathe_y(m, [(-0.115, 0.024), (-0.098, 0.019), (-0.055, 0.018)], n_seg=12, mat_slot=0)
    _add_lathe_y(m, [(-0.055, 0.021), (0.055, 0.021)], n_seg=14, mat_slot=2)
    _add_lathe_y(m, [(0.055, 0.028), (0.072, 0.024)], n_seg=14, mat_slot=1)
    _add_blade_ribbon(
        m,
        [(0.072, -0.018), (0.185, -0.021), (0.245, -0.024)],
        [(0.072, 0.018), (0.185, 0.021), (0.245, 0.024)],
        [0.014, 0.011, 0.002],
        mat_slot=0,
    )
    props.append(_export_prop_glb(
        "hyk_tethis_arcology_rivet_chisel", m,
        [
            {"color": "#747e88", "metallic": 0.92, "roughness": 0.28, "library": "metal.ancient"},
            {"color": "#b88a3e", "metallic": 0.90, "roughness": 0.26, "library": "metal.bronze.cast"},
            {"color": "#64482e", "metallic": 0.0, "roughness": 0.62, "library": "leather.cuir_bouilli"},
        ],
        {
            "label": "Tethis Salvaged Arcology-Steel & Bronze Rivet-Shear Chisel",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Biotech & Sea-Trades",
        },
    ))

    # 12. hyk_trigon_stone_orchid_basket (L, tool, fist, upright=[0,1,0])
    m = gnat.NativePropMesh()
    # Bail handle at (0,0,0) gripping top arch; woven sea-reed creel suspended below (-0.03..-0.24) heaped w/ karst stone-orchids!
    _add_swept_tube(
        m,
        [(-0.095, -0.065, 0.0), (-0.075, -0.010, 0.0), (0.0, 0.008, 0.0), (0.075, -0.010, 0.0), (0.095, -0.065, 0.0)],
        [(0.011, 0.011)] * 5, mat_slot=0, n_seg=10,
    )
    _add_lathe_y(
        m,
        [(-0.235, 0.008), (-0.225, 0.072), (-0.145, 0.098), (-0.065, 0.106), (-0.058, 0.094), (-0.120, 0.088)],
        n_seg=20, mat_slot=0, flute_amp=0.04, flute_freq=14,
    )
    # Heap of mossy karst tubers & violet-gold stone-orchid blossoms
    _add_lathe_y(m, [(-0.095, 0.086), (-0.055, 0.074), (-0.038, 0.012)], n_seg=16, mat_slot=1)
    for k in range(5):
        a = k * (TAU / 5.0) + 0.3
        ox_f, oz_f = math.cos(a) * 0.052, math.sin(a) * 0.052
        _add_lathe_y(m, [(-0.055, 0.006), (-0.038, 0.026), (-0.028, 0.016), (-0.024, 0.003)], n_seg=10, mat_slot=2, offset=(ox_f, 0.0, oz_f))
    props.append(_export_prop_glb(
        "hyk_trigon_stone_orchid_basket", m,
        [
            {"color": "#b89e68", "metallic": 0.0, "roughness": 0.72, "library": "straw.reed.plaited"},
            {"color": "#48683c", "metallic": 0.0, "roughness": 0.76, "library": "organic.moss.gnamma"},
            {"color": "#a854c8", "metallic": 0.04, "roughness": 0.34, "library": "organic.cap.violet"},
        ],
        {
            "label": "Trigon Cliff-Gatherer Sea-Reed Karst Stone-Orchid Basket",
            "hand": "L", "kind": "tool", "grip": "fist",
            "upright": [0, 1, 0],
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Biotech & Sea-Trades",
        },
    ))

    # 13. hyk_pontus_sulfur_ladle
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.12, 0.017), (0.06, 0.018)], n_seg=14, mat_slot=0)
    _add_swept_tube(m, [(0.0, 0.06, 0.0), (0.0, 0.30, 0.0), (0.0, 0.33, 0.04)], [(0.011, 0.011)] * 3, mat_slot=1, n_seg=12)
    _add_lathe_y(
        m,
        [(-0.048, 0.006), (-0.040, 0.046), (0.0, 0.062), (0.006, 0.064), (-0.010, 0.056)],
        n_seg=20, mat_slot=1, offset=(0.0, 0.33, 0.095),
    )
    # Bright crystalline yellow Pontus fumarolic sulfur charge inside ladle bowl
    _add_lathe_y(
        m,
        [(-0.014, 0.052), (0.008, 0.044), (0.022, 0.016), (0.025, 0.002)],
        n_seg=16, mat_slot=2, offset=(0.0, 0.33, 0.095), flute_amp=0.10, flute_freq=7,
    )
    props.append(_export_prop_glb(
        "hyk_pontus_sulfur_ladle", m,
        [
            {"color": "#9c968c", "metallic": 0.0, "roughness": 0.84, "library": "stone.pumice"},
            {"color": "#668c7a", "metallic": 0.78, "roughness": 0.36, "library": "metal.bronze.verdigris"},
            {"color": "#e8cf2c", "metallic": 0.04, "roughness": 0.38, "library": "wood.sulphur"},
        ],
        {
            "label": "Pontus Pumice-Hafted Verdigris Bronze Fumarole Sulfur Ladle",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Biotech & Sea-Trades",
        },
    ))

    # 14. hyk_nephtos_shipwright_bronze_adze
    m = gnat.NativePropMesh()
    _add_swept_tube(
        m,
        [(0.0, -0.18, 0.008), (0.0, 0.0, 0.0), (0.0, 0.22, -0.012), (0.0, 0.32, 0.006)],
        [(0.017, 0.020), (0.016, 0.019), (0.017, 0.020), (0.019, 0.022)],
        mat_slot=0, n_seg=14,
    )
    # Socketed bronze collar inlaid w/ nacre meander + curved transverse dubbing adze blade (+Z) & rear poll pin (-Z)
    m.add_box((0.0, 0.30, 0.006), (0.024, 0.032, 0.034), mat_slot=2)
    _add_swept_tube(
        m,
        [(0.0, 0.305, 0.032), (0.0, 0.285, 0.096), (0.0, 0.242, 0.145)],
        [(0.028, 0.010), (0.036, 0.007), (0.044, 0.002)],
        mat_slot=1, n_seg=12,
    )
    m.add_box((0.0, 0.305, -0.045), (0.015, 0.016, 0.026), mat_slot=1)
    props.append(_export_prop_glb(
        "hyk_nephtos_shipwright_bronze_adze", m,
        [
            {"color": "#8e7c4e", "metallic": 0.0, "roughness": 0.52, "library": "wood.beam"},
            {"color": "#c89642", "metallic": 0.92, "roughness": 0.24, "library": "metal.bronze.cast"},
            {"color": "#e8e4ec", "metallic": 0.32, "roughness": 0.18, "pattern": "hykkousoi/nacre-meander-inlay", "pat_mix": 0.75, "library": "shell.nacre.ys"},
        ],
        {
            "label": "Nephtos Trireme-Yard Nacre-Collared Bronze Shipwright Adze",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Biotech & Sea-Trades",
        },
    ))

    # 15. hyk_nautilus_aulos_double_flute
    m = gnat.NativePropMesh()
    # Spiraled nautilus-shell wind-bulb near grip + twin diverging bone-and-bronze aulos pipes
    _add_lathe_x(
        m,
        [(-0.022, 0.004), (-0.018, 0.048), (0.0, 0.056), (0.018, 0.048), (0.022, 0.004)],
        n_seg=22, mat_slot=0, offset=(0.0, -0.02, 0.01),
    )
    for s in (-1.0, 1.0):
        _add_swept_tube(
            m,
            [(s * 0.014, 0.01, 0.01), (s * 0.042, 0.16, 0.03), (s * 0.068, 0.31, 0.05)],
            [(0.010, 0.010), (0.011, 0.011), (0.018, 0.018)],
            mat_slot=1, n_seg=14,
        )
        for t_f in (0.35, 0.65, 0.92):
            px_p = s * (0.014 + 0.054 * t_f)
            py_p = 0.01 + 0.30 * t_f
            pz_p = 0.01 + 0.04 * t_f
            _add_ring_xz(m, (px_p, py_p, pz_p), 0.013, 0.003, mat_slot=2)
    props.append(_export_prop_glb(
        "hyk_nautilus_aulos_double_flute", m,
        [
            {"color": "#eee6ec", "metallic": 0.36, "roughness": 0.16, "library": "shell.nacre.ys"},
            {"color": "#f0e8d6", "metallic": 0.0, "roughness": 0.34, "library": "organic.bone"},
            {"color": "#c89642", "metallic": 0.92, "roughness": 0.22, "library": "metal.bronze"},
        ],
        {
            "label": "Hykkousoi Nautilus-Windchamber Bone & Bronze Double Aulos",
            "hand": "R", "kind": "tool", "grip": "wide",
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Civic & Sacred",
        },
    ))

    # 16. hyk_archon_nacre_trident_sceptre (R, spear, support=[0,0.24,0, 0,0.56,0], blade=[0.88, 1.18])
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.62, 0.006), (-0.58, 0.024), (-0.50, 0.016)], n_seg=16, mat_slot=1)
    _add_swept_tube(m, [(0.0, -0.50, 0.0), (0.0, 0.84, 0.0)], [(0.0155, 0.0155), (0.0165, 0.0165)], mat_slot=0, n_seg=16, flute_amp=0.05, flute_freq=8)
    for yb in (-0.12, 0.24, 0.56, 0.84):
        _add_lathe_y(m, [(yb - 0.028, 0.018), (yb, 0.022), (yb + 0.028, 0.018)], n_seg=18, mat_slot=2)
    # Glowing bioluminescent sea-pearl nestled inside scrolled bronze trident crossbar (0.88..1.18)
    _add_lathe_y(m, [(0.855, 0.004), (0.89, 0.034), (0.925, 0.004)], n_seg=18, mat_slot=3)
    _add_blade_ribbon(
        m,
        [(0.92, -0.014), (1.06, -0.016), (1.18, 0.0)],
        [(0.92, 0.014), (1.06, 0.016), (1.18, 0.0)],
        [0.009, 0.007, 0.0015],
        mat_slot=1,
    )
    for s in (-1.0, 1.0):
        _add_swept_tube(
            m,
            [(0.0, 0.85, 0.0), (0.0, 0.88, s * 0.085), (0.0, 1.04, s * 0.095), (0.0, 1.15, s * 0.078)],
            [(0.012, 0.012), (0.011, 0.011), (0.008, 0.008), (0.002, 0.002)],
            mat_slot=1, n_seg=12,
        )
    props.append(_export_prop_glb(
        "hyk_archon_nacre_trident_sceptre", m,
        [
            {"color": "#8e7c4e", "metallic": 0.0, "roughness": 0.48, "library": "wood.beam"},
            {"color": "#cfa046", "metallic": 0.94, "roughness": 0.22, "library": "metal.bronze"},
            {"color": "#ece6f0", "metallic": 0.36, "roughness": 0.16, "pattern": "hykkousoi/nacre-meander-inlay", "pat_mix": 0.76, "library": "shell.nacre.ys"},
            {"color": "#8ef4e4", "metallic": 0.08, "roughness": 0.12, "emissive": "#7ef0dc", "emissive_energy": 1.6, "library": "shell.nacre"},
        ],
        {
            "label": "Archon of Amphitriton Nacre, Bronze & Sea-Pearl Trident Sceptre",
            "hand": "R", "kind": "spear", "grip": "fist",
            "support": [0.0, 0.24, 0.0, 0.0, 0.56, 0.0],
            "blade": [0.88, 1.18],
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Civic & Sacred",
        },
    ))

    # --- 17..29: 13 NET-NEW SCYVOI / BORUNSA PROPS (`scv_*`, 0% PHONETIC ALPHABET — PURE TAMGA BRANDS!) ---

    # 17. scv_tamga_branding_iron
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.14, 0.018), (0.08, 0.019)], n_seg=14, mat_slot=0)
    _add_swept_tube(m, [(0.0, 0.08, 0.0), (0.0, 0.48, 0.0)], [(0.009, 0.009), (0.009, 0.009)], mat_slot=1, n_seg=10)
    # Glowing cherry-orange geometric Boruntun horned-diamond tamga stamp head facing +Y/+Z (0% phonetic letters!)
    for ang_d in (0.0, math.pi * 0.5):
        hx_b = 0.046 * math.cos(ang_d) + 0.007
        hz_b = 0.046 * math.sin(ang_d) + 0.007
        m.add_box((0.0, 0.495, 0.0), (hx_b, 0.012, hz_b), mat_slot=2)
    for sx in (-1.0, 1.0):
        _add_swept_tube(
            m,
            [(sx * 0.025, 0.495, 0.0), (sx * 0.068, 0.515, 0.024), (sx * 0.052, 0.525, 0.052)],
            [(0.007, 0.007), (0.006, 0.006), (0.004, 0.004)],
            mat_slot=2, n_seg=8,
        )
    props.append(_export_prop_glb(
        "scv_tamga_branding_iron", m,
        [
            {"color": "#26221e", "metallic": 0.0, "roughness": 0.82, "library": "cloth.felt.boiled"},
            {"color": "#383a3e", "metallic": 0.88, "roughness": 0.36, "library": "metal.iron.pitted"},
            {"color": "#e25822", "metallic": 0.45, "roughness": 0.32, "emissive": "#f05a1e", "emissive_energy": 1.9, "library": "metal.scorched"},
        ],
        {
            "label": "Borunsa Glowing Geometric Tamga Livestock & Salamander Branding Iron",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Pastoral & Craft",
        },
    ))

    # 18. scv_kiln_fire_tinder_horn (L, tool, wide, upright=[0,1,0])
    m = gnat.NativePropMesh()
    _add_swept_tube(
        m,
        [(0.0, -0.115, -0.045), (0.0, -0.055, -0.015), (0.0, 0.015, 0.005), (0.0, 0.082, 0.020)],
        [(0.007, 0.007), (0.022, 0.022), (0.032, 0.032), (0.036, 0.036)],
        mat_slot=0, n_seg=18,
    )
    # Pierced brass ember-vent cap & curved Fort Ebon steel flint-striker hung on side
    _add_lathe_y(m, [(0.075, 0.037), (0.095, 0.039), (0.112, 0.022), (0.118, 0.004)], n_seg=18, mat_slot=1, offset=(0.0, 0.0, 0.020))
    _add_lathe_y(m, [(0.086, 0.028), (0.102, 0.024)], n_seg=14, mat_slot=3, offset=(0.0, 0.0, 0.020))
    m.add_box((0.038, 0.015, 0.008), (0.005, 0.042, 0.014), mat_slot=2)
    props.append(_export_prop_glb(
        "scv_kiln_fire_tinder_horn", m,
        [
            {"color": "#4c3a26", "metallic": 0.0, "roughness": 0.40, "relief": "horn_annulated", "library": "organic.bone"},
            {"color": "#c8963c", "metallic": 0.92, "roughness": 0.24, "library": "metal.brass.burnished"},
            {"color": "#464a50", "metallic": 0.90, "roughness": 0.30, "library": "metal.steel.hammered"},
            {"color": "#e86220", "metallic": 0.0, "roughness": 0.30, "emissive": "#f06822", "emissive_energy": 1.6},
        ],
        {
            "label": "Scyvoi Kiln-Country Bison Tinder-Horn & Steel Flint-Striker",
            "hand": "L", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Pastoral & Craft",
        },
    ))

    # 19. scv_myrrh_resin_scraping_adze
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.125, 0.015), (-0.085, 0.018), (0.065, 0.017), (0.115, 0.020)], n_seg=16, mat_slot=0)
    _add_lathe_y(m, [(0.112, 0.022), (0.138, 0.022)], n_seg=16, mat_slot=1)
    # Curved steel & brass bark-tapping scraper blade encrusted w/ golden amber myrrh resin tears
    _add_swept_tube(
        m,
        [(0.0, 0.132, 0.012), (0.0, 0.146, 0.065), (0.0, 0.122, 0.105)],
        [(0.020, 0.007), (0.026, 0.005), (0.032, 0.002)],
        mat_slot=2, n_seg=12,
    )
    for ox_r, oy_r, oz_r in ((-0.010, 0.132, 0.076), (0.012, 0.126, 0.088), (0.0, 0.138, 0.056)):
        _add_lathe_y(m, [(-0.009, 0.002), (0.0, 0.011), (0.009, 0.002)], n_seg=10, mat_slot=3, offset=(ox_r, oy_r, oz_r))
    props.append(_export_prop_glb(
        "scv_myrrh_resin_scraping_adze", m,
        [
            {"color": "#583a24", "metallic": 0.0, "roughness": 0.50, "library": "wood.timber"},
            {"color": "#c8963c", "metallic": 0.92, "roughness": 0.24, "library": "metal.brass.burnished"},
            {"color": "#464c54", "metallic": 0.90, "roughness": 0.28, "library": "metal.steel.hammered"},
            {"color": "#d8861e", "metallic": 0.06, "roughness": 0.18, "library": "rock.amber.blueearth"},
        ],
        {
            "label": "Scyvoi Dryland Myrrh-Resin Tapping & Scraping Adze",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Pastoral & Craft",
        },
    ))

    # 20. scv_ebon_scrap_bloom_tongs
    m = gnat.NativePropMesh()
    for s in (-1.0, 1.0):
        _add_swept_tube(
            m,
            [(s * 0.018, -0.15, 0.0), (s * 0.016, 0.02, 0.0), (0.0, 0.18, 0.0), (-s * 0.020, 0.28, 0.0), (-s * 0.016, 0.35, 0.0)],
            [(0.009, 0.009), (0.010, 0.010), (0.012, 0.010), (0.010, 0.008), (0.009, 0.007)],
            mat_slot=0, n_seg=10,
        )
    _add_lathe_x(m, [(-0.016, 0.016), (0.016, 0.016)], n_seg=12, mat_slot=0, offset=(0.0, 0.18, 0.0))
    # Glowing forged Fort Ebon salvaged Ancient lamellar steel coupon gripped in tong jaws
    m.add_box((0.0, 0.365, 0.0), (0.014, 0.048, 0.026), mat_slot=1)
    props.append(_export_prop_glb(
        "scv_ebon_scrap_bloom_tongs", m,
        [
            {"color": "#34363a", "metallic": 0.88, "roughness": 0.36, "library": "metal.iron.pitted"},
            {"color": "#ea6422", "metallic": 0.55, "roughness": 0.28, "emissive": "#f46820", "emissive_energy": 2.0, "pattern": "scyvoi/ebon-salvage-lamellar", "pat_mix": 0.45},
        ],
        {
            "label": "Fort Ebon Bloomery Box-Jaw Tongs & Glowing Lamellar Coupon",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Fort Ebon Smithing",
        },
    ))

    # 21. scv_felt_fulling_beater
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.11, 0.022), (-0.08, 0.016), (0.06, 0.017)], n_seg=16, mat_slot=1)
    # Heavy corrugated walnut fulling beater paddle w/ brass collar
    _add_lathe_y(m, [(0.055, 0.020), (0.082, 0.022)], n_seg=16, mat_slot=2)
    m.add_box((0.0, 0.23, 0.0), (0.048, 0.148, 0.016), mat_slot=0)
    for ry_g in (0.13, 0.18, 0.23, 0.28, 0.33):
        m.add_box((0.0, ry_g, 0.0), (0.050, 0.008, 0.020), mat_slot=0)
    props.append(_export_prop_glb(
        "scv_felt_fulling_beater", m,
        [
            {"color": "#5e3e26", "metallic": 0.0, "roughness": 0.50, "library": "wood.timber"},
            {"custom_band_fn": _custom_boruntun_tamga_band},
            {"color": "#c8963c", "metallic": 0.92, "roughness": 0.24, "library": "metal.brass.burnished"},
        ],
        {
            "label": "Borunsa Grooved Walnut & Tamga-Wrapped Yurt-Felt Fulling Beater",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Pastoral & Craft",
        },
    ))

    # 22. scv_kilim_comb_shuttle
    m = gnat.NativePropMesh()
    # Carved walnut kilim weft-beating comb w/ bone teeth + wound madder/teal wool shuttle tied alongside
    _add_lathe_y(m, [(-0.095, 0.015), (0.045, 0.017)], n_seg=14, mat_slot=0)
    m.add_box((0.0, 0.075, 0.0), (0.058, 0.030, 0.014), mat_slot=0)
    for ti in range(-4, 5):
        m.add_box((ti * 0.012, 0.132, 0.0), (0.003, 0.028, 0.005), mat_slot=1)
    # Boat shuttle wound with kilim wool yarn perched on side clip
    m.add_box((0.0, 0.010, 0.024), (0.014, 0.075, 0.010), mat_slot=0)
    _add_lathe_y(m, [(-0.032, 0.008), (0.0, 0.016), (0.032, 0.008)], n_seg=14, mat_slot=2, offset=(0.0, 0.010, 0.026))
    props.append(_export_prop_glb(
        "scv_kilim_comb_shuttle", m,
        [
            {"color": "#5e3e26", "metallic": 0.0, "roughness": 0.48, "library": "wood.carved"},
            {"color": "#eae0c8", "metallic": 0.0, "roughness": 0.36, "library": "organic.bone"},
            {"color": "#b4362c", "metallic": 0.0, "roughness": 0.74, "pattern": "scyvoi/kilim-cold-flame", "pat_mix": 0.80, "library": "wool.fleece"},
        ],
        {
            "label": "Scyvoi Bone-Toothed Walnut Kilim Weft-Comb & Wound Yarn Shuttle",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Pastoral & Craft",
        },
    ))

    # 23. scv_baelu_cistern_waterskin (L, tool, wide, upright=[0,1,0])
    m = gnat.NativePropMesh()
    _add_lathe_y(
        m,
        [(-0.095, 0.006), (-0.085, 0.056), (-0.015, 0.074), (0.048, 0.052), (0.082, 0.020), (0.105, 0.022)],
        n_seg=22, mat_slot=0, scale_xz=(0.68, 1.05), flute_amp=0.06, flute_freq=6,
    )
    # Tamga-felt sling harness band & turned horn stopper plug
    m.add_box((0.0, -0.010, 0.0), (0.054, 0.026, 0.078), mat_slot=1)
    _add_lathe_y(m, [(0.100, 0.018), (0.125, 0.022), (0.134, 0.010)], n_seg=14, mat_slot=2)
    props.append(_export_prop_glb(
        "scv_baelu_cistern_waterskin", m,
        [
            {"color": "#26221f", "metallic": 0.0, "roughness": 0.56, "library": "leather.buckskin"},
            {"color": "#a8322a", "metallic": 0.0, "roughness": 0.72, "pattern": "scyvoi/borunsa-tamga-felt", "pat_mix": 0.82, "library": "cloth.felt.boiled"},
            {"color": "#685036", "metallic": 0.0, "roughness": 0.38, "library": "organic.bone"},
        ],
        {
            "label": "Baelu Fire-Redoubt Pitch-Lined Goat-Hide Cistern Waterskin",
            "hand": "L", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Pastoral & Craft",
        },
    ))

    # 24. scv_chariot_linchpin_maul (R, club, blade=[0.22, 0.44])
    m = gnat.NativePropMesh()
    _add_swept_tube(m, [(0.0, -0.14, 0.0), (0.0, 0.42, 0.0)], [(0.016, 0.018), (0.018, 0.020)], mat_slot=0, n_seg=14)
    # Heavy walnut maul barrel hooped in forged Fort Ebon iron + rear curved linchpin-puller claw + brass tamga cheeks
    _add_lathe_x(
        m,
        [(-0.075, 0.006), (-0.072, 0.046), (0.072, 0.046), (0.075, 0.006)],
        n_seg=18, mat_slot=0, offset=(0.0, 0.35, 0.02),
    )
    for hx_h in (-0.056, 0.056):
        _add_lathe_x(m, [(hx_h - 0.010, 0.048), (hx_h + 0.010, 0.048)], n_seg=18, mat_slot=1, offset=(0.0, 0.35, 0.02))
    m.add_box((0.0, 0.35, 0.02), (0.026, 0.032, 0.050), mat_slot=2)
    _add_swept_tube(
        m,
        [(0.0, 0.35, -0.02), (0.0, 0.36, -0.088), (0.0, 0.32, -0.125)],
        [(0.016, 0.012), (0.014, 0.008), (0.012, 0.003)],
        mat_slot=1, n_seg=10,
    )
    props.append(_export_prop_glb(
        "scv_chariot_linchpin_maul", m,
        [
            {"color": "#5e3e26", "metallic": 0.0, "roughness": 0.50, "library": "wood.timber"},
            {"color": "#3c4046", "metallic": 0.88, "roughness": 0.32, "library": "metal.iron.pitted"},
            {"color": "#c8963c", "metallic": 0.92, "roughness": 0.24, "library": "metal.brass.burnished"},
        ],
        {
            "label": "Scyvoi Iron-Hooped Chariot Wheelwright & Linchpin Maul",
            "hand": "R", "kind": "club", "grip": "fist",
            "blade": [0.22, 0.44],
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Pastoral & Craft",
        },
    ))

    # 25. scv_salamander_nose_ring_lead (w/ 3-node Verlet Tassel_0 -> Tassel_0_tip!)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.095, 0.015), (0.075, 0.017)], n_seg=14, mat_slot=1)
    # Heavy twisted brass salamander bull-nose ring held forward at top of lead swivel
    _add_lathe_y(m, [(0.072, 0.020), (0.105, 0.022)], n_seg=14, mat_slot=2)
    _add_ring_xz(m, (0.0, 0.168, 0.0), 0.056, 0.010, mat_slot=0, n_u=22, n_v=8, tilt_x=math.pi * 0.5)
    mt1 = gnat.NativePropMesh()
    _add_swept_tube(mt1, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.15)], [(0.010, 0.010), (0.009, 0.009)], mat_slot=1, n_seg=8, twist_rad=8.0, flute_amp=0.12, flute_freq=3)
    mt2 = gnat.NativePropMesh()
    _add_swept_tube(mt2, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.14)], [(0.012, 0.008), (0.018, 0.005)], mat_slot=3, n_seg=8)
    props.append(_export_prop_glb(
        "scv_salamander_nose_ring_lead", m,
        [
            {"color": "#d09c3e", "metallic": 0.94, "roughness": 0.22, "library": "metal.brass.braid"},
            {"color": "#5c3c22", "metallic": 0.0, "roughness": 0.58, "library": "leather.cuir_bouilli"},
            {"color": "#3e4248", "metallic": 0.88, "roughness": 0.34, "library": "metal.iron.pitted"},
            {"custom_band_fn": _custom_boruntun_tamga_band},
        ],
        {
            "label": "Borunsa Braided Brass Salamander Nose-Ring & Tamga Lead",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Pastoral & Craft",
        },
        tassel_spec=((0.0, -0.095, 0.0), 0.15, 0.14, mt1, mt2),
    ))

    # 26. scv_horsehair_kobuz_fiddle (L, tool, wide)
    m = gnat.NativePropMesh()
    # Scooped walnut ladle-bowl resonator below grip + neck & ram's-horn pegbox above + curved horsehair bow crossed
    _add_swept_tube(m, [(0.0, -0.04, 0.0), (0.0, 0.22, 0.0), (0.0, 0.29, -0.032)], [(0.016, 0.014), (0.014, 0.012), (0.018, 0.014)], mat_slot=0, n_seg=12)
    _add_lathe_y(
        m,
        [(-0.26, 0.008), (-0.23, 0.068), (-0.14, 0.082), (-0.06, 0.052), (-0.03, 0.020)],
        n_seg=20, mat_slot=0, scale_xz=(1.0, 0.56),
    )
    m.add_box((0.0, -0.145, 0.036), (0.058, 0.072, 0.004), mat_slot=1)
    # 2 horsehair strings + bridge + diagonal arched bow
    m.add_box((0.0, -0.16, 0.044), (0.020, 0.008, 0.008), mat_slot=2)
    for sx in (-0.007, 0.007):
        _add_swept_tube(m, [(sx, -0.23, 0.040), (sx, -0.16, 0.050), (sx, 0.23, 0.014)], [(0.002, 0.002)] * 3, mat_slot=2, n_seg=6)
    _add_swept_tube(
        m,
        [(-0.14, -0.05, 0.058), (0.0, 0.01, 0.088), (0.15, 0.07, 0.058)],
        [(0.005, 0.005)] * 3, mat_slot=0, n_seg=8,
    )
    _add_swept_tube(m, [(-0.135, -0.048, 0.056), (0.145, 0.068, 0.056)], [(0.0025, 0.0025)] * 2, mat_slot=2, n_seg=6)
    props.append(_export_prop_glb(
        "scv_horsehair_kobuz_fiddle", m,
        [
            {"color": "#5e3c24", "metallic": 0.0, "roughness": 0.46, "library": "wood.carved"},
            {"color": "#dfd0b2", "metallic": 0.0, "roughness": 0.62, "library": "paper.parchment"},
            {"color": "#e8e0cc", "metallic": 0.0, "roughness": 0.38, "library": "organic.bone"},
        ],
        {
            "label": "Scyvoi Carved Walnut & Hide Two-String Horsehair Kobuz Fiddle",
            "hand": "L", "kind": "tool", "grip": "wide",
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Culture & Ritual",
        },
    ))

    # 27. scv_firebreak_beater_flail (w/ dynamic Verlet salamander-hide flapper Tassel_0 -> Tassel_0_tip!)
    m = gnat.NativePropMesh()
    _add_swept_tube(m, [(0.0, -0.45, 0.0), (0.0, 0.88, 0.0)], [(0.015, 0.015), (0.016, 0.016)], mat_slot=0, n_seg=12)
    _add_lathe_y(m, [(0.84, 0.018), (0.89, 0.020)], n_seg=12, mat_slot=1)
    _add_ring_xz(m, (0.0, 0.905, 0.0), 0.020, 0.005, mat_slot=1, tilt_x=math.pi * 0.5)
    fl1 = gnat.NativePropMesh()
    fl1.add_box((0.0, 0.0, 0.085), (0.075, 0.008, 0.085), mat_slot=2)
    fl2 = gnat.NativePropMesh()
    fl2.add_box((0.0, 0.0, 0.095), (0.092, 0.007, 0.095), mat_slot=2)
    props.append(_export_prop_glb(
        "scv_firebreak_beater_flail", m,
        [
            {"color": "#7c5e3c", "metallic": 0.0, "roughness": 0.58, "library": "wood.timber"},
            {"color": "#3c4046", "metallic": 0.88, "roughness": 0.34, "library": "metal.iron.pitted"},
            {"color": "#26201e", "metallic": 0.0, "roughness": 0.44, "pattern": "scyvoi/salamander-ember", "pat_mix": 0.65, "library": "skin.reptile.scutes"},
        ],
        {
            "label": "Borunsa Salamander-Hide Grass-Firebreak Beater Flail",
            "hand": "R", "kind": "tool", "grip": "fist",
            "support": [0.0, 0.22, 0.0, 0.0, 0.52, 0.0],
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Pastoral & Craft",
        },
        tassel_spec=((0.0, 0.905, 0.015), 0.17, 0.19, fl1, fl2),
    ))

    # 28. scv_kopje_granophyre_sling
    m = gnat.NativePropMesh()
    _add_ring_xz(m, (0.0, 0.02, 0.0), 0.022, 0.006, mat_slot=0, tilt_x=math.pi * 0.5)
    for sz_c in (-0.014, 0.014):
        _add_swept_tube(
            m,
            [(0.0, 0.0, sz_c), (0.012, -0.14, sz_c * 1.4), (0.006, -0.28, sz_c * 2.0)],
            [(0.0055, 0.0055)] * 3, mat_slot=0, n_seg=8, twist_rad=10.0, flute_amp=0.14, flute_freq=3,
        )
    #Appliqué tamga felt pouch cradling a red kopje granophyre stone shot
    _add_lathe_y(m, [(-0.335, 0.008), (-0.315, 0.036), (-0.278, 0.038)], n_seg=16, mat_slot=1, scale_xz=(0.75, 1.15))
    _add_lathe_y(m, [(-0.326, 0.005), (-0.300, 0.028), (-0.274, 0.005)], n_seg=14, mat_slot=2, flute_amp=0.08, flute_freq=5)
    props.append(_export_prop_glb(
        "scv_kopje_granophyre_sling", m,
        [
            {"color": "#24201c", "metallic": 0.0, "roughness": 0.78, "library": "wool.fleece"},
            {"custom_band_fn": _custom_boruntun_tamga_band},
            {"color": "#944634", "metallic": 0.0, "roughness": 0.68, "library": "rock.granite.tor"},
        ],
        {
            "label": "Scyvoi Braided Goat-Hair & Tamga-Pouch Kopje Granophyre Sling",
            "hand": "R", "kind": "tool", "grip": "fist",
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Arms",
        },
    ))

    # 29. scv_ashmillet_winnowing_fork
    m = gnat.NativePropMesh()
    _add_swept_tube(m, [(0.0, -0.46, 0.0), (0.0, 0.76, 0.0)], [(0.015, 0.015), (0.016, 0.016)], mat_slot=0, n_seg=12)
    # Rawhide-lashed poplar yoke crossbar + 4 steamed curved winnowing tines
    m.add_box((0.0, 0.77, 0.0), (0.115, 0.016, 0.018), mat_slot=1)
    for tx in (-0.10, -0.034, 0.034, 0.10):
        _add_swept_tube(
            m,
            [(tx * 0.75, 0.77, 0.0), (tx, 0.96, 0.022), (tx * 1.04, 1.16, 0.008)],
            [(0.010, 0.010), (0.008, 0.008), (0.003, 0.003)],
            mat_slot=0, n_seg=8,
        )
    props.append(_export_prop_glb(
        "scv_ashmillet_winnowing_fork", m,
        [
            {"color": "#bfa272", "metallic": 0.0, "roughness": 0.56, "library": "wood.softwood"},
            {"color": "#5e3c22", "metallic": 0.0, "roughness": 0.62, "library": "leather.cuir_bouilli"},
        ],
        {
            "label": "Borunsa Steamed-Poplar & Rawhide Four-Tined Ashmillet Winnowing Fork",
            "hand": "R", "kind": "tool", "grip": "fist",
            "support": [0.0, 0.22, 0.0, 0.0, 0.54, 0.0],
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Pastoral & Craft",
        },
    ))

    # --- 30..35: 6 NET-NEW PROGRESSIVE EDIBLES (`Bite_0..2` / `Sip_0..2`) ---

    # 30. Bite_HykkousoiPickledOysterSkewer
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.075, 0.005), (-0.055, 0.011), (0.025, 0.010)], n_seg=12, mat_slot=0)
    _add_swept_tube(m, [(0.0, 0.025, 0.0), (0.0, 0.182, 0.0)], [(0.0035, 0.0035), (0.002, 0.002)], mat_slot=1, n_seg=8)
    oyster_stages = []
    for st_i, (st_nm, yc) in enumerate([("Bite_0", 0.152), ("Bite_1", 0.106), ("Bite_2", 0.060)]):
        bm = gnat.NativePropMesh()
        _add_lathe_y(
            bm, [(-0.018, 0.004), (-0.008, 0.024), (0.008, 0.022), (0.018, 0.004)],
            n_seg=14, mat_slot=2, offset=(0.0, yc, 0.0), scale_xz=(1.25, 0.80), flute_amp=0.08, flute_freq=5,
        )
        _add_lathe_y(bm, [(-0.005, 0.002), (0.0, 0.011), (0.005, 0.002)], n_seg=10, mat_slot=3, offset=(0.010, yc + 0.012, 0.006))
        oyster_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_HykkousoiPickledOysterSkewer", m,
        [
            {"color": "#ece4d2", "metallic": 0.0, "roughness": 0.34, "library": "organic.bone"},
            {"color": "#c89642", "metallic": 0.92, "roughness": 0.22, "library": "metal.bronze"},
            {"color": "#dfd4bc", "metallic": 0.04, "roughness": 0.24, "relief": "shell_fluted"},
            {"color": "#58823c", "metallic": 0.0, "roughness": 0.42, "relief": ""},
        ],
        {
            "label": "Hykkousoi Bronze-Pin Pickled Oyster & Sea-Fennel Skewer",
            "hand": "R", "kind": "tool", "grip": "fist",
            "point": [0.031, 0.152, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Provisions",
        },
        stage_nodes=oyster_stages,
        marker_nodes=[("Bite_Pos", (0.031, 0.152, 0.0), {"socket": "Bite_Pos"})],
    ))

    # 31. Bite_HykkousoiOlivePomeloBarleyCake
    m = gnat.NativePropMesh()
    # Scalloped iridescent nacre oyster-shell dish resting on palm
    _add_lathe_y(
        m,
        [(-0.016, 0.010), (-0.012, 0.062), (0.002, 0.072), (0.005, 0.068), (-0.008, 0.010)],
        n_seg=22, mat_slot=0, scale_xz=(0.86, 1.08), flute_amp=0.07, flute_freq=9,
    )
    cake_stages = []
    for st_i, (st_nm, zc) in enumerate([("Bite_0", 0.032), ("Bite_1", 0.0), ("Bite_2", -0.030)]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.0, 0.010, zc), (0.038, 0.012, 0.013), mat_slot=1)
        bm.add_box((-0.012, 0.023, zc), (0.009, 0.004, 0.007), mat_slot=2)
        bm.add_box((0.014, 0.023, zc), (0.007, 0.005, 0.006), mat_slot=3)
        cake_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_HykkousoiOlivePomeloBarleyCake", m,
        [
            {"color": "#ece6f0", "metallic": 0.34, "roughness": 0.16, "library": "shell.nacre.ys"},
            {"color": "#c89e5a", "metallic": 0.0, "roughness": 0.68, "relief": "quilted_kazaghand"},
            {"color": "#e8b838", "metallic": 0.0, "roughness": 0.30, "relief": ""},
            {"color": "#2c2428", "metallic": 0.0, "roughness": 0.28, "relief": ""},
        ],
        {
            "label": "Hykkousoi Nacre-Shell Olive, Candied Pomelo & Barley Maza Cake",
            "hand": "R", "kind": "tool", "grip": "wide",
            "point": [0.032, 0.013, 0.037],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Provisions",
        },
        stage_nodes=cake_stages,
        marker_nodes=[("Bite_Pos", (0.032, 0.013, 0.037), {"socket": "Bite_Pos"})],
    ))

    # 32. Sip_HykkousoiResinatedSeaWineKylix
    m = gnat.NativePropMesh()
    _add_lathe_y(
        m,
        [(-0.042, 0.036), (-0.036, 0.012), (0.032, 0.011), (0.048, 0.048), (0.088, 0.072), (0.092, 0.068), (0.052, 0.042), (0.046, 0.004)],
        n_seg=26, mat_slot=0,
    )
    _add_lathe_y(m, [(0.074, 0.065), (0.088, 0.073)], n_seg=26, mat_slot=1)
    for s in (-1.0, 1.0):
        _add_swept_tube(
            m,
            [(s * 0.062, 0.068, -0.022), (s * 0.098, 0.084, 0.0), (s * 0.062, 0.068, 0.022)],
            [(0.0055, 0.0055)] * 3, mat_slot=0, n_seg=8,
        )
    kylix_sips = []
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.082, 0.063), ("Sip_1", 0.068, 0.052), ("Sip_2", 0.054, 0.038)]):
        sm = gnat.NativePropMesh()
        _add_lathe_y(sm, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=20, mat_slot=2)
        kylix_sips.append((snm, sm, (0.0, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "Sip_HykkousoiResinatedSeaWineKylix", m,
        [
            {"color": "#c89642", "metallic": 0.92, "roughness": 0.22, "library": "metal.bronze"},
            {"color": "#eae4ee", "metallic": 0.34, "roughness": 0.16, "pattern": "hykkousoi/wind-wave-border", "pat_mix": 0.75, "library": "shell.nacre.ys"},
            {"color": "#c8861e", "metallic": 0.04, "roughness": 0.08, "relief": ""},
        ],
        {
            "label": "Hykkousoi Bronze & Wave-Nacre Resinated Sea-Wine Kylix",
            "hand": "R", "kind": "tool", "grip": "fist",
            "upright": [0, 1, 0],
            "point": [0.057, 0.088, -0.045],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Provisions",
        },
        stage_nodes=kylix_sips,
        marker_nodes=[("Sip_Pos", (0.057, 0.088, -0.045), {"socket": "Sip_Pos"})],
    ))

    # 33. Sip_TrigonStoneOrchidTisaneCup
    m = gnat.NativePropMesh()
    _add_lathe_y(
        m,
        [(-0.032, 0.028), (-0.024, 0.022), (0.025, 0.044), (0.084, 0.050), (0.088, 0.046), (0.028, 0.038), (-0.015, 0.004)],
        n_seg=22, mat_slot=0, flute_amp=0.05, flute_freq=10,
    )
    _add_lathe_y(m, [(-0.034, 0.029), (-0.022, 0.024)], n_seg=20, mat_slot=1)
    tisane_sips = []
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.078, 0.044), ("Sip_1", 0.056, 0.040), ("Sip_2", 0.034, 0.035)]):
        sm = gnat.NativePropMesh()
        _add_lathe_y(sm, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=18, mat_slot=2)
        tisane_sips.append((snm, sm, (0.0, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "Sip_TrigonStoneOrchidTisaneCup", m,
        [
            {"color": "#f0ece4", "metallic": 0.24, "roughness": 0.18, "library": "shell.conch"},
            {"color": "#c89642", "metallic": 0.92, "roughness": 0.24, "library": "metal.bronze.cast"},
            {"color": "#8e42b0", "metallic": 0.04, "roughness": 0.08, "relief": ""},
        ],
        {
            "label": "Trigon Fluted Shell-Porcelain Karst Stone-Orchid Tisane Cup",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.036, 0.088, -0.029],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "hykkousoi", "culture_label": "Hykkousoi", "subset": "Hykkousoi Provisions",
        },
        stage_nodes=tisane_sips,
        marker_nodes=[("Sip_Pos", (0.036, 0.088, -0.029), {"socket": "Sip_Pos"})],
    ))

    # 34. Bite_ScyvoiSmokedBisonCarobFlatbread
    m = gnat.NativePropMesh()
    m.add_box((0.0, -0.012, 0.0), (0.056, 0.006, 0.062), mat_slot=0)
    bison_stages = []
    for st_i, (st_nm, zc) in enumerate([("Bite_0", 0.036), ("Bite_1", 0.002), ("Bite_2", -0.032)]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.0, 0.004, zc), (0.046, 0.008, 0.015), mat_slot=1)
        bm.add_box((0.0, 0.018, zc), (0.036, 0.007, 0.011), mat_slot=2)
        bison_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_ScyvoiSmokedBisonCarobFlatbread", m,
        [
            {"color": "#5e3c24", "metallic": 0.0, "roughness": 0.52, "library": "wood.carved"},
            {"color": "#b48a54", "metallic": 0.0, "roughness": 0.72, "relief": "quilted_kazaghand"},
            {"color": "#64261c", "metallic": 0.0, "roughness": 0.38, "relief": "salamander_scute"},
        ],
        {
            "label": "Borunsa Smoked Steppe-Bison, Ashmillet & Kiln-Carob Flatbread",
            "hand": "R", "kind": "tool", "grip": "wide",
            "point": [0.030, 0.011, 0.040],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Provisions",
        },
        stage_nodes=bison_stages,
        marker_nodes=[("Bite_Pos", (0.030, 0.011, 0.040), {"socket": "Bite_Pos"})],
    ))

    # 35. Sip_ScyvoiFermentedKumisHorn
    m = gnat.NativePropMesh()
    _add_swept_tube(
        m,
        [(0.0, -0.135, -0.062), (0.0, -0.088, -0.028), (0.0, -0.025, 0.0), (0.0, 0.042, 0.018), (0.0, 0.102, 0.036)],
        [(0.006, 0.006), (0.019, 0.019), (0.030, 0.030), (0.037, 0.037), (0.043, 0.043)],
        mat_slot=0, n_seg=22,
    )
    _add_lathe_y(m, [(0.088, 0.043), (0.106, 0.046), (0.108, 0.041), (0.086, 0.038)], n_seg=22, mat_slot=1, offset=(0.0, 0.0, 0.036))
    _add_lathe_y(m, [(0.022, 0.036), (0.058, 0.040)], n_seg=20, mat_slot=2, offset=(0.0, 0.0, 0.016))
    kumis_sips = []
    for si_k, (snm, sy_l, sr_l, sz_l) in enumerate([("Sip_0", 0.100, 0.038, 0.036), ("Sip_1", 0.080, 0.033, 0.030), ("Sip_2", 0.060, 0.028, 0.024)]):
        sm = gnat.NativePropMesh()
        _add_lathe_y(sm, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=18, mat_slot=3)
        kumis_sips.append((snm, sm, (0.0, sy_l, sz_l), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "Sip_ScyvoiFermentedKumisHorn", m,
        [
            {"color": "#382c22", "metallic": 0.0, "roughness": 0.34, "relief": "horn_annulated", "library": "organic.bone"},
            {"color": "#d09e3e", "metallic": 0.94, "roughness": 0.22, "library": "metal.brass.burnished"},
            {"color": "#a8322a", "metallic": 0.0, "roughness": 0.72, "pattern": "scyvoi/borunsa-tamga-felt", "pat_mix": 0.84, "library": "cloth.felt.boiled"},
            {"color": "#f4efe4", "metallic": 0.0, "roughness": 0.12, "relief": ""},
        ],
        {
            "label": "Borunsa Ceremonial Tamga-Felt & Brass Fermented Kumis Drinking Horn",
            "hand": "R", "kind": "tool", "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.033, 0.110, 0.010],
            "point_l": [0.036, -0.106, -0.064],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "scyvoi", "culture_label": "Scyvoi (Borunsa)", "subset": "Scyvoi Provisions",
        },
        stage_nodes=kumis_sips,
        marker_nodes=[("Sip_Pos", (0.033, 0.110, 0.010), {"socket": "Sip_Pos"})],
    ))

    return props


def main() -> None:
    t0 = time.perf_counter()
    print("=== Wave #4: Building 38 Hykkousoi & Scyvoi (Borunsa) 1K PBR Props & Edibles ===")
    arsenal_ids = build_arsenal_3_missing_glbs()
    assert arsenal_ids == ARSENAL_3_COMPLETIONS

    manifest_props = build_manifest_35_props()
    built_manifest_ids = [p["id"] for p in manifest_props]
    assert built_manifest_ids == MANIFEST_35_PROPS, f"Mismatch: {built_manifest_ids} != {MANIFEST_35_PROPS}"

    total_bytes = 0
    all_check_ids = ARSENAL_3_COMPLETIONS + MANIFEST_35_PROPS
    for idx, pid in enumerate(all_check_ids, 1):
        glb_path = OUT_PROPS_DIR / f"{pid}.glb"
        assert glb_path.is_file() and glb_path.stat().st_size > 1024, f"Missing/empty GLB: {glb_path}"
        assert_glb_100pct_pbr(glb_path)
        sz = glb_path.stat().st_size
        total_bytes += sz
        tag = "ARSENAL-FIX" if pid in ARSENAL_3_COMPLETIONS else "MANIFEST-35"
        print(f"  [{idx:2d}/38] [{tag}] {pid + '.glb':<44} | {sz / 1024.0:6.1f} KB | 100% 1K PBR OK")

    elapsed = time.perf_counter() - t0
    manifest = {
        "compiler_version": 2,
        "culture": "hykkousoi_scyvoi",
        "module": "hykkousoi_scyvoi_props",
        "compile_seconds": round(elapsed, 2),
        "male_count": 0,
        "female_count": 0,
        "prop_count": len(manifest_props),
        "arsenal_glb_completions": ARSENAL_3_COMPLETIONS,
        "avg_garment_kb": 0.0,
        "total_glb_mb": round(total_bytes / (1024.0 * 1024.0), 2),
        "people": None,
        "male_items": [],
        "female_items": [],
        "props": manifest_props,
    }
    MANIFEST_OUT.parent.mkdir(parents=True, exist_ok=True)
    with open(MANIFEST_OUT, "w", encoding="utf-8", newline="\n") as fh:
        fh.write(json.dumps(manifest, indent=1) + "\n")
    print(
        f"[OK] Built all 38 GLBs (3 arsenal completions + {len(manifest_props)} manifest props, "
        f"{manifest['total_glb_mb']} MB) in {elapsed:.2f}s -> {MANIFEST_OUT}"
    )


if __name__ == "__main__":
    main()
