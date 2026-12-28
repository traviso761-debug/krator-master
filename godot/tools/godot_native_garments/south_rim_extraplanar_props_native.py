#!/usr/bin/env python3
"""Godot-Native 1K PBR Hand Props & Edibles Builder for Subagent 4:
  - Warden Tribe (`warden`, South Rim Cliff-Bridging Cities — 8 props + 3 progressive edibles)
  - Kraghoul Raider Pueblo (`kraghoul`, SW Labyrinth Saddle — 6 props incl. 1.65x Giant maul + 1 edible)
  - Extraplanar & Ancient's Valley Anomalies (`extraplanar` — 2 core weapons + 10 anomaly delve props)
(`godot/tools/godot_native_garments/south_rim_extraplanar_props_native.py`)

Strict Isolation:
  - Writes ONLY `godot/tools/godot_native_garments/out/south_rim_extraplanar_props_manifest.json`
    and `godot/data/characters/pieces/props/<id>.glb` for the 30 owned props.
  - Touches ZERO shared files (`godot_native_props.json`, `activities.json`, `merge_native_overlay.py`, etc.).
  - 0% phonetic writing on Warden, Kraghoul, and Extraplanar works!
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
MANIFEST_OUT = HERE / "out" / "south_rim_extraplanar_props_manifest.json"
LIBRARY_ROOT = REPO_ROOT / "core" / "materials" / "library"

for _p in (str(HERE), str(TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

from _trailside_pbr import _compute_lengyel_tangents, assert_glb_100pct_pbr  # noqa: E402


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
    def _sobel_height_to_normal(hgt: np.ndarray, strength: float = 3.2) -> np.ndarray:
        hl, hr = np.roll(hgt, 1, axis=1), np.roll(hgt, -1, axis=1)
        hu, hd = np.roll(hgt, 1, axis=0), np.roll(hgt, -1, axis=0)
        dx = ((np.roll(hr, 1, axis=0) + 2.0 * hr + np.roll(hr, -1, axis=0)) - (np.roll(hl, 1, axis=0) + 2.0 * hl + np.roll(hl, -1, axis=0))) * (0.125 * strength)
        dy = ((np.roll(hd, 1, axis=1) + 2.0 * hd + np.roll(hd, -1, axis=1)) - (np.roll(hu, 1, axis=1) + 2.0 * hu + np.roll(hu, -1, axis=1))) * (0.125 * strength)
        n = np.dstack([-dx, -dy, np.ones_like(dx)])
        return n / np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-6)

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


gnat = _GnatNamespace()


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


def _add_ribbon_banner_z(
    mesh: _GnatNamespace.NativePropMesh,
    z0: float,
    z1: float,
    half_widths: Sequence[float],
    thick: float = 0.0045,
    mat_slot: int = 0,
    wave_x: float = 0.0,
) -> None:
    Rn, Cn = len(half_widths), 7
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    for i in range(Rn):
        t = i / float(max(Rn - 1, 1))
        zv = z0 + (z1 - z0) * t
        hw = float(half_widths[i])
        wx = wave_x * math.sin(t * math.pi * 1.5)
        ht = 0.5 * thick
        ring = [(wx - ht, -hw, zv), (wx + ht, -0.5 * hw, zv), (wx + ht, 0.5 * hw, zv), (wx - ht, hw, zv),
                (wx - ht, 0.5 * hw, zv), (wx - ht, -0.5 * hw, zv), (wx - ht, -hw, zv)]
        for j in range(Cn):
            grid[i, j] = ring[j]
            uvs[i, j] = (j / float(Cn - 1), t)
            uv2s[i, j] = (0.0, 2.0 * t - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)

_LIB_CACHE: Dict[str, Optional[Dict[str, Any]]] = {}

EXPECTED_30_PROPS: List[str] = [
    # 8 Net-New Warden Cliff People Props
    "wdn_wallhemp_belay_sheave_hook",
    "wdn_draco_alarm_conch_horn",
    "wdn_mist_tea_bamboo_whisk_pot",
    "wdn_chaitya_cedar_incense_burner",
    "wdn_spring_seep_sounding_chisel",
    "wdn_willow_hoist_tally_board",
    "wdn_hero_bier_tapuat_shroud_staff",
    "wdn_birch_tar_shingle_mallet",
    # 6 Net-New Kraghoul Raider Pueblo Props
    "krg_obsidian_tooth_macana_cleaver",
    "krg_glyptodont_scrap_pavise_shield",
    "krg_giant_gatebreaker_forge_maul",
    "krg_labyrinth_obsidian_core_knapper",
    "krg_dalab_refugee_broken_collar_flail",
    "krg_sunstep_drover_horn_sling",
    # 4 South Rim & Kraghoul Progressive Edibles
    "Sip_WardenCliffMistTeaCup",
    "Bite_WardenSaffronFigBarleyCake",
    "Bite_WardenRoastedMoonCapSkewer",
    "Sip_KraghoulMelinbruMelonBeerGourd",
    # 2 Ported Extraplanar Core Weapons
    "msh_extraplanar_astral_chord_bow",
    "msh_extraplanar_eclipse_corona_glaive",
    # 10 Net-New Extraplanar & Anomaly Delve Props
    "ext_ophanim_eyed_thurible",
    "ext_noh_porcelain_chorus_mask_bell",
    "ext_obsidian_tesseract_focus_orb",
    "ext_vesper_sonic_tuning_fork",
    "ext_prism_rose_refraction_lantern",
    "ext_chained_wormhole_shackle_key",
    "anom_navidson_drift_measuring_tape",
    "anom_stilled_ground_chrono_pendulum",
    "anom_press_3g_plumb_clinometer",
    "anom_dorado_portal_anchor_spike",
]


def _load_lib_detail(lib_id: str, size: int = 256) -> Optional[Dict[str, Any]]:
    key = f"{lib_id}@{size}"
    if key in _LIB_CACHE:
        return _LIB_CACHE[key]
    ldir = LIBRARY_ROOT / lib_id
    if not ldir.is_dir():
        _LIB_CACHE[key] = None
        return None
    n_xyz = None
    for nfn in ("normal.jpg", "normal.png", "normal.webp"):
        np_p = ldir / nfn
        if np_p.is_file() and np_p.stat().st_size > 1024:
            with Image.open(np_p) as im:
                n_raw = np.asarray(im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
            n_xyz = n_raw * 2.0 - 1.0
            n_xyz /= np.maximum(np.linalg.norm(n_xyz, axis=-1, keepdims=True), 1e-6)
            break
    rgh = None
    for rfn in ("roughness.png", "roughness.jpg", "roughness.webp"):
        rp_p = ldir / rfn
        if rp_p.is_file() and rp_p.stat().st_size > 1024:
            with Image.open(rp_p) as im:
                rgh = np.asarray(im.convert("L").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
            break
    alb_lin = None
    for afn in ("albedo.jpg", "albedo.png", "albedo.webp"):
        ap_p = ldir / afn
        if ap_p.is_file() and ap_p.stat().st_size > 1024:
            with Image.open(ap_p) as im:
                a_srgb = np.asarray(im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
            alb_lin = np.power(np.clip(a_srgb, 0.0, 1.0), 2.2)
            break
    res = {"normal_xyz": n_xyz, "roughness": rgh, "albedo_lin": alb_lin}
    _LIB_CACHE[key] = res
    return res


def _tile_2d(arr: np.ndarray, out_h: int, out_w: int, rep_u: float = 2.0, rep_v: float = 1.5) -> np.ndarray:
    sh, sw = arr.shape[:2]
    u = ((np.arange(out_w, dtype=np.float32) + 0.5) / max(out_w, 1) * max(rep_u, 0.25)) % 1.0
    v = ((np.arange(out_h, dtype=np.float32) + 0.5) / max(out_h, 1) * max(rep_v, 0.25)) % 1.0
    x0 = np.floor(u * sw).astype(np.int32) % sw
    y0 = np.floor(v * sh).astype(np.int32) % sh
    return arr[np.ix_(y0, x0)]


def _blend_rnm(n1: np.ndarray, n2: np.ndarray, weight: float = 0.60) -> np.ndarray:
    d = n2 * np.array([weight, weight, 1.0], dtype=np.float32)
    rx, ry = n1[..., 0] + d[..., 0], n1[..., 1] + d[..., 1]
    rz = n1[..., 2] * np.maximum(0.2, d[..., 2])
    inv = 1.0 / np.sqrt(rx * rx + ry * ry + rz * rz + 1e-8)
    return np.stack([rx * inv, ry * inv, rz * inv], axis=-1)


def _export_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
    stage_nodes: Optional[Sequence[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[Sequence[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    assert prop_id in EXPECTED_30_PROPS, f"Unexpected prop_id: {prop_id}"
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
        nrm_s = gnat._sobel_height_to_normal(hgt_s, float(sm.get("relief_strength", 2.6)))
        alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)
        rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

        lib_id = sm.get("library")
        if lib_id:
            lp = _load_lib_detail(str(lib_id), size=256)
            if lp is not None:
                if lp.get("albedo_lin") is not None:
                    la = _tile_2d(lp["albedo_lin"], sh, W, 3.0, 1.5)
                    lum = 0.2126 * la[..., 0] + 0.7152 * la[..., 1] + 0.0722 * la[..., 2]
                    ml = max(float(lum.mean()), 0.06)
                    grain = np.clip(lum / ml, 0.55, 1.48)[..., None]
                    alb_s = np.clip(alb_s * (0.68 + 0.32 * grain), 0.0, 1.0)
                if lp.get("normal_xyz") is not None:
                    lnrm = _tile_2d(lp["normal_xyz"], sh, W, 3.0, 1.5)
                    nrm_s = _blend_rnm(nrm_s, lnrm, 0.62)
                if lp.get("roughness") is not None:
                    lrgh = _tile_2d(lp["roughness"], sh, W, 3.0, 1.5)
                    rgh_arr = np.clip(0.62 * rgh + 0.38 * lrgh, 0.06, 0.95)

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
        "asset": {"version": "2.0", "generator": "Krator SouthRim/Kraghoul/Extraplanar 1K Prop Compiler v2"},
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
    n_u: int = 26,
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
        lx = major_r * math.cos(ang)
        lz = major_r * math.sin(ang)
        y1 = -lz * sa_x
        z1 = lz * ca_x
        x2 = lx * ca_z - y1 * sa_z
        y2 = lx * sa_z + y1 * ca_z
        pts.append((cx + x2, cy + y2, cz + z1))
        rads.append((minor_r, minor_r))
    _add_swept_tube(mesh, pts, rads, mat_slot=mat_slot, n_seg=n_v, cap_ends=False)


# Shared canonical material presets backed by hydrated core/materials/library/*
M_WDN_CEDAR = {"color": "#8e3422", "metallic": 0.00, "roughness": 0.44, "library": "wood.warden.lacquer_cedar_eave"}
M_WDN_OCHRE_TILE = {"color": "#d4982c", "metallic": 0.04, "roughness": 0.24, "library": "roof.warden.ochre_glazed_tile"}
M_WDN_SANDSTONE = {"color": "#c89662", "metallic": 0.00, "roughness": 0.78, "library": "wall.warden.carved_chaitya_sandstone"}
M_WDN_VERDIGRIS = {"color": "#4ca68c", "metallic": 0.68, "roughness": 0.42, "library": "metal.bronze.verdigris"}
M_WDN_BRONZE = {"color": "#bd883c", "metallic": 0.90, "roughness": 0.28, "library": "metal.bronze.cast"}
M_WDN_ROPE = {"color": "#b49866", "metallic": 0.00, "roughness": 0.82, "library": "bark.cord.braided"}
M_WDN_BAMBOO = {"color": "#8ca25c", "metallic": 0.00, "roughness": 0.38, "library": "wood.bamboo001c"}
M_WDN_TAR = {"color": "#26201c", "metallic": 0.02, "roughness": 0.36, "library": "wood.tarred"}
M_WDN_CONCH = {"color": "#eae0cc", "metallic": 0.05, "roughness": 0.26, "library": "shell.conch"}

M_KRG_OBSIDIAN = {"color": "#181a20", "metallic": 0.08, "roughness": 0.12, "library": "stone.obsidian.pancake_flaked"}
M_KRG_CARAPACE = {"color": "#8c7a5c", "metallic": 0.00, "roughness": 0.56, "library": "shell.glyptodont"}
M_KRG_IVORY = {"color": "#e6dac0", "metallic": 0.00, "roughness": 0.36, "library": "bone.ivory"}
M_KRG_SALVAGE = {"color": "#585e64", "metallic": 0.86, "roughness": 0.44, "library": "armor.salvage.tread_plate"}
M_KRG_RUST = {"color": "#6e3c28", "metallic": 0.62, "roughness": 0.72, "library": "metal.rust.plate"}
M_KRG_LARCH = {"color": "#7c5838", "metallic": 0.00, "roughness": 0.68, "library": "wood.totem.adzed"}
M_KRG_RAWHIDE = {"color": "#8e6a46", "metallic": 0.00, "roughness": 0.64, "library": "leather.buckskin"}
M_KRG_HORN = {"color": "#4c3826", "metallic": 0.00, "roughness": 0.42, "library": "bone.horn"}

M_EXT_BRASS = {"color": "#d6a844", "metallic": 0.94, "roughness": 0.20, "library": "metal.brass.burnished"}
M_EXT_GOLD = {"color": "#f0c64e", "metallic": 0.97, "roughness": 0.15, "library": "metal.gold"}
M_EXT_PORCELAIN = {"color": "#f2efe8", "metallic": 0.04, "roughness": 0.14, "library": "metal.chrome.porcelain"}
M_EXT_ALABASTER = {"color": "#e6e0d4", "metallic": 0.00, "roughness": 0.32, "library": "stone.alabaster"}
M_EXT_OBSIDIAN = {"color": "#14161c", "metallic": 0.38, "roughness": 0.10, "library": "stone.obsidian"}
M_EXT_LEAD = {"color": "#50565e", "metallic": 0.84, "roughness": 0.46, "library": "metal.lead.sheet"}
M_EXT_CHERENKOV = {"color": "#5ef2ff", "metallic": 0.06, "roughness": 0.08, "emissive": "#44e8ff", "emissive_energy": 2.4}
M_EXT_CORONA = {"color": "#ffb638", "metallic": 0.12, "roughness": 0.10, "emissive": "#ff9a22", "emissive_energy": 2.1}
M_EXT_STAINED_ROSE = {"color": "#c82c58", "metallic": 0.08, "roughness": 0.12, "emissive": "#d63868", "emissive_energy": 1.5}


def build_all_30_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # =========================================================================
    # A. 8 NET-NEW WARDEN CLIFF PEOPLE PROPS (`warden` — 0% phonetic script)
    # =========================================================================

    # 1. wdn_wallhemp_belay_sheave_hook
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.14, 0.006), (-0.12, 0.020), (0.0, 0.018), (0.11, 0.021), (0.13, 0.015)], n_seg=20, mat_slot=0)
    _add_helical_cord(m, lambda t: (math.cos(t * 22.0) * 0.0195, -0.08 + 0.16 * t, math.sin(t * 22.0) * 0.0195), 26, 0.0032, mat_slot=2, n_seg=8)
    # Twin cave-madder cedar pulley cheeks housing grooved Pile-traded bronze sheave
    for sx in (-0.024, 0.024):
        m.add_box((sx, 0.195, 0.0), (0.006, 0.078, 0.048), mat_slot=0)
    _add_swept_tube(m, [(-0.032, 0.195, 0.0), (0.032, 0.195, 0.0)], [(0.010, 0.010), (0.010, 0.010)], mat_slot=1, n_seg=12)
    _add_ring_xz(m, (0.0, 0.195, 0.0), 0.038, 0.012, mat_slot=1, n_u=22, n_v=8, tilt_z=math.pi * 0.5)
    # Forged bronze cliff-rigger's belay hook curving forward (+Z) above cheek block
    hook_pts = [(0.0, 0.265, 0.0), (0.0, 0.325, 0.012), (0.0, 0.368, 0.052), (0.0, 0.342, 0.088), (0.0, 0.304, 0.072)]
    hook_r = [(0.014, 0.014), (0.013, 0.013), (0.011, 0.011), (0.008, 0.008), (0.004, 0.004)]
    _add_swept_tube(m, hook_pts, hook_r, mat_slot=3, n_seg=14)
    # Coiled wallhemp rope hank slung at base
    _add_ring_xz(m, (0.0, -0.155, 0.0), 0.042, 0.009, mat_slot=2, n_u=22, n_v=8, tilt_x=math.pi * 0.5)
    props.append(_export_prop_glb(
        "wdn_wallhemp_belay_sheave_hook", m,
        [M_WDN_CEDAR, M_WDN_BRONZE, M_WDN_ROPE, M_WDN_VERDIGRIS],
        {"label": "Warden Wallhemp Cliff-Belay Sheave & Bronze Hook", "hand": "R", "kind": "tool", "grip": "fist",
         "people": "warden", "culture_label": "Warden Tribe", "subset": "South Rim Cliff Gear"},
    ))

    # 2. wdn_draco_alarm_conch_horn
    m = gnat.NativePropMesh()
    # Spiraled conch shell body rising along +Y with flared lip toward +Z
    conch_pts = [(0.0, -0.10, -0.015), (0.0, -0.02, -0.005), (0.0, 0.07, 0.008), (0.0, 0.16, 0.024), (0.0, 0.24, 0.048), (0.0, 0.29, 0.068)]
    conch_r = [(0.012, 0.012), (0.024, 0.022), (0.042, 0.038), (0.058, 0.052), (0.068, 0.058), (0.078, 0.064)]
    _add_swept_tube(m, conch_pts, conch_r, mat_slot=0, n_seg=22, flute_amp=0.07, flute_freq=9, twist_rad=5.5)
    # Verdigris copper-bronze embouchure mouthpiece & flared bell rim collar
    _add_lathe_y(m, [(-0.145, 0.014), (-0.125, 0.010), (-0.095, 0.015)], n_seg=18, mat_slot=1, offset=(0.0, 0.0, -0.016))
    _add_ring_xz(m, (0.0, 0.285, 0.064), 0.074, 0.007, mat_slot=1, n_u=24, n_v=8, tilt_x=0.38)
    _add_helical_cord(m, lambda t: (math.cos(t * 16.0) * 0.034, -0.03 + 0.08 * t, math.sin(t * 16.0) * 0.034), 20, 0.0035, mat_slot=2, n_seg=7)
    props.append(_export_prop_glb(
        "wdn_draco_alarm_conch_horn", m,
        [M_WDN_CONCH, M_WDN_VERDIGRIS, M_WDN_ROPE],
        {"label": "Warden Draco-Wall Lizardman Raid Alarm Conch Horn", "hand": "R", "kind": "tool", "grip": "fist",
         "upright": [0, 1, 0], "people": "warden", "culture_label": "Warden Tribe", "subset": "South Rim Cliff Gear"},
    ))

    # 3. wdn_mist_tea_bamboo_whisk_pot
    m = gnat.NativePropMesh()
    px_o = 0.026
    # Woven willow coaster pad & octagonal ochre-glazed mist-tea pot
    _add_lathe_y(m, [(-0.052, 0.004), (-0.050, 0.056), (-0.040, 0.058), (-0.038, 0.048)], n_seg=16, mat_slot=3, offset=(px_o, 0.0, 0.0))
    _add_lathe_y(m, [(-0.038, 0.044), (-0.005, 0.064), (0.045, 0.060), (0.074, 0.042), (0.084, 0.046), (0.086, 0.036)],
                 n_seg=8, mat_slot=0, offset=(px_o, 0.0, 0.0))
    # Side bamboo grip handle at origin (0,0,0) & curved spout (+Z)
    _add_swept_tube(m, [(px_o - 0.048, 0.048, 0.0), (-0.006, 0.032, 0.0), (-0.008, -0.028, 0.0), (px_o - 0.044, -0.022, 0.0)],
                    [(0.009, 0.009)] * 4, mat_slot=1, n_seg=10)
    _add_swept_tube(m, [(px_o, 0.032, 0.056), (px_o, 0.062, 0.088), (px_o, 0.082, 0.102)],
                    [(0.013, 0.013), (0.010, 0.010), (0.008, 0.008)], mat_slot=0, n_seg=12)
    # Split jade-bamboo tea whisk (chasen) resting in top opening with verdigris collar
    _add_lathe_y(m, [(0.068, 0.028), (0.108, 0.032), (0.128, 0.014), (0.168, 0.012), (0.174, 0.004)],
                 n_seg=18, mat_slot=1, offset=(px_o, 0.0, 0.0), flute_amp=0.08, flute_freq=12)
    _add_lathe_y(m, [(0.124, 0.0155), (0.132, 0.0155)], n_seg=18, mat_slot=2, offset=(px_o, 0.0, 0.0))
    props.append(_export_prop_glb(
        "wdn_mist_tea_bamboo_whisk_pot", m,
        [M_WDN_OCHRE_TILE, M_WDN_BAMBOO, M_WDN_VERDIGRIS, M_WDN_ROPE],
        {"label": "Warden Ochre-Glazed Mist-Tea Pot & Jade-Bamboo Whisk", "hand": "R", "kind": "tool", "grip": "wide",
         "upright": [0, 1, 0], "people": "warden", "culture_label": "Warden Tribe", "subset": "South Rim Cliff Gear"},
    ))

    # 4. wdn_chaitya_cedar_incense_burner (3-node Verlet Tassel_0 -> Tassel_0_tip!)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.12, 0.006), (-0.10, 0.016), (0.0, 0.015), (0.12, 0.016), (0.15, 0.022)], n_seg=18, mat_slot=0)
    _add_swept_tube(m, [(0.0, 0.15, 0.0), (0.0, 0.20, 0.045), (0.0, 0.19, 0.115)], [(0.011, 0.011), (0.009, 0.009), (0.008, 0.008)], mat_slot=1, n_seg=10)
    mt1 = gnat.NativePropMesh()
    _add_swept_tube(mt1, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.11)], [(0.005, 0.005), (0.005, 0.005)], mat_slot=2, n_seg=8)
    mt2 = gnat.NativePropMesh()
    # Octagonal pierced verdigris bronze censer + kalasha finial + glowing cedar-incense core along +Z
    _add_lathe_z(mt2, [(0.0, 0.008), (0.022, 0.032), (0.055, 0.056), (0.095, 0.052), (0.125, 0.024), (0.145, 0.005)], n_seg=8, mat_slot=1)
    _add_lathe_z(mt2, [(0.050, 0.042), (0.090, 0.040)], n_seg=12, mat_slot=3)
    props.append(_export_prop_glb(
        "wdn_chaitya_cedar_incense_burner", m,
        [M_WDN_CEDAR, M_WDN_VERDIGRIS, M_WDN_BRONZE,
         {"color": "#ff8c2c", "metallic": 0.0, "roughness": 0.25, "emissive": "#ff6e1a", "emissive_energy": 2.0}],
        {"label": "Warden Chaitya Octagonal Verdigris Cedar-Incense Burner", "hand": "R", "kind": "tool", "grip": "fist",
         "people": "warden", "culture_label": "Warden Tribe", "subset": "South Rim Cliff Gear"},
        tassel_spec=((0.0, 0.19, 0.115), 0.11, 0.145, mt1, mt2),
    ))

    # 5. wdn_spring_seep_sounding_chisel
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.14, 0.024), (-0.11, 0.026), (-0.08, 0.017), (0.05, 0.016), (0.08, 0.022)], n_seg=18, mat_slot=0)
    # Bronze striking cap & long faceted bronze bedding-plane sounding chisel blade
    _add_lathe_y(m, [(-0.152, 0.018), (-0.140, 0.025)], n_seg=18, mat_slot=1)
    m.add_box((0.0, 0.185, 0.0), (0.014, 0.105, 0.008), mat_slot=1)
    m.add_box((0.0, 0.305, 0.0), (0.022, 0.026, 0.004), mat_slot=1)
    # Step-cloud geometric sandstone/verdigris collar ring
    _add_lathe_y(m, [(0.072, 0.023), (0.092, 0.023)], n_seg=8, mat_slot=2)
    props.append(_export_prop_glb(
        "wdn_spring_seep_sounding_chisel", m,
        [M_WDN_CEDAR, M_WDN_BRONZE, M_WDN_VERDIGRIS],
        {"label": "Warden Cistern-Engineer's Spring-Seep Sounding Chisel", "hand": "R", "kind": "tool", "grip": "fist",
         "people": "warden", "culture_label": "Warden Tribe", "subset": "South Rim Cliff Gear"},
    ))

    # 6. wdn_willow_hoist_tally_board (0% phonetic letters — carved hoist notches & tapuat meander!)
    m = gnat.NativePropMesh()
    # Framed cave-madder cedar & pale peeled-willow tally tablet
    m.add_box((0.0, 0.055, 0.0), (0.082, 0.148, 0.009), mat_slot=1)
    for sx in (-0.078, 0.078):
        m.add_box((sx, 0.055, 0.0), (0.010, 0.154, 0.013), mat_slot=0)
    for sy in (-0.092, 0.202):
        m.add_box((0.0, sy, 0.0), (0.088, 0.011, 0.013), mat_slot=0)
    # Geometric basket-hoist notch bars (3 vertical columns of tactile count notches, 0% letters)
    for col_x in (-0.044, 0.0, 0.044):
        for r_i in range(5):
            ny = -0.055 + r_i * 0.042
            m.add_box((col_x, ny, 0.010), (0.014, 0.005, 0.003), mat_slot=2)
    # Upper tapuat concentric square meander emblem in verdigris bronze
    _add_ring_xz(m, (0.0, 0.155, 0.011), 0.028, 0.0035, mat_slot=2, n_u=4, n_v=6, tilt_x=math.pi * 0.5)
    _add_ring_xz(m, (0.0, 0.155, 0.011), 0.014, 0.0030, mat_slot=3, n_u=4, n_v=6, tilt_x=math.pi * 0.5)
    props.append(_export_prop_glb(
        "wdn_willow_hoist_tally_board", m,
        [M_WDN_CEDAR, M_WDN_BAMBOO, M_WDN_VERDIGRIS, M_WDN_OCHRE_TILE],
        {"label": "Warden Notched Willow Cliff-Hoist Load Tally Board", "hand": "L", "kind": "tool", "grip": "wide",
         "people": "warden", "culture_label": "Warden Tribe", "subset": "South Rim Cliff Gear"},
    ))

    # 7. wdn_hero_bier_tapuat_shroud_staff
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.78, 0.008), (-0.74, 0.018), (-0.20, 0.016), (0.45, 0.017), (0.68, 0.024)], n_seg=18, mat_slot=0)
    # Miniature 8-sided ochre-glazed civic pavilion lantern & verdigris kalasha finial at head
    _add_lathe_y(m, [(0.68, 0.036), (0.74, 0.034), (0.76, 0.078), (0.81, 0.022)], n_seg=8, mat_slot=1)
    _add_lathe_y(m, [(0.81, 0.020), (0.845, 0.030), (0.885, 0.010), (0.915, 0.003)], n_seg=16, mat_slot=2)
    # Tapuat square labyrinth bronze crest below lantern
    _add_ring_xz(m, (0.0, 0.61, 0.0), 0.052, 0.006, mat_slot=3, n_u=4, n_v=8, tilt_x=math.pi * 0.5)
    mt1 = gnat.NativePropMesh()
    _add_ribbon_banner_z(mt1, 0.0, 0.18, [0.018, 0.028, 0.032, 0.028], thick=0.004, mat_slot=1, wave_x=0.008)
    mt2 = gnat.NativePropMesh()
    _add_ribbon_banner_z(mt2, 0.0, 0.16, [0.028, 0.024, 0.016, 0.006], thick=0.004, mat_slot=0, wave_x=-0.010)
    props.append(_export_prop_glb(
        "wdn_hero_bier_tapuat_shroud_staff", m,
        [M_WDN_CEDAR, M_WDN_OCHRE_TILE, M_WDN_VERDIGRIS, M_WDN_BRONZE],
        {"label": "Warden Hall-of-Heroes Civic Bier Tapuat Shroud Staff", "hand": "R", "kind": "spear", "grip": "fist",
         "support": [0.0, 0.24, 0.0, 0.0, 0.52, 0.0], "people": "warden",
         "culture_label": "Warden Tribe", "subset": "South Rim Cliff Gear"},
        tassel_spec=((0.0, 0.66, 0.032), 0.18, 0.16, mt1, mt2),
    ))

    # 8. wdn_birch_tar_shingle_mallet
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.15, 0.012), (-0.13, 0.020), (0.0, 0.017), (0.24, 0.019), (0.38, 0.016)], n_seg=18, mat_slot=0)
    # Heavy barrel-turned birch-tarred cedar mallet head along Z with bronze удар collars
    _add_lathe_z(m, [(-0.095, 0.038), (-0.065, 0.048), (0.0, 0.054), (0.065, 0.048), (0.095, 0.038)], n_seg=20, mat_slot=1, offset=(0.0, 0.31, 0.0))
    for sz in (-0.078, 0.078):
        _add_lathe_z(m, [(sz - 0.008, 0.049), (sz + 0.008, 0.049)], n_seg=20, mat_slot=2, offset=(0.0, 0.31, 0.0))
    _add_helical_cord(m, lambda t: (math.cos(t * 18.0) * 0.0185, -0.07 + 0.14 * t, math.sin(t * 18.0) * 0.0185), 22, 0.003, mat_slot=3, n_seg=7)
    props.append(_export_prop_glb(
        "wdn_birch_tar_shingle_mallet", m,
        [M_WDN_CEDAR, M_WDN_TAR, M_WDN_BRONZE, M_WDN_ROPE],
        {"label": "Warden Birch-Tarred Ochre-Shingle Roofer's Mallet", "hand": "R", "kind": "club", "grip": "fist",
         "blade": [0.24, 0.38], "people": "warden", "culture_label": "Warden Tribe", "subset": "South Rim Cliff Gear"},
    ))

    # =========================================================================
    # B. 6 NET-NEW KRAGHOUL RAIDER PUEBLO PROPS (`kraghoul` — 0% phonetic script)
    # =========================================================================

    # 9. krg_obsidian_tooth_macana_cleaver
    m = gnat.NativePropMesh()
    # Rawhide-wrapped larch & mammoth-rib war-paddle with salvaged Fellgang plate pommel
    _add_lathe_y(m, [(-0.16, 0.024), (-0.13, 0.018), (0.0, 0.017), (0.12, 0.020)], n_seg=16, mat_slot=2)
    m.add_box((0.0, -0.165, 0.0), (0.024, 0.018, 0.028), mat_slot=3)
    m.add_box((0.0, 0.44, 0.0), (0.015, 0.33, 0.048), mat_slot=1)
    # Mammoth-ivory median spine rib + 6 pairs of razor SW Labyrinth obsidian prismatic teeth along +Z and -Z
    m.add_box((0.0, 0.44, 0.0), (0.019, 0.29, 0.014), mat_slot=4)
    for ti in range(6):
        ty = 0.17 + ti * 0.098
        for sz in (-1.0, 1.0):
            m.add_box((0.0, ty, sz * 0.062), (0.0055, 0.038, 0.024), mat_slot=0)
    props.append(_export_prop_glb(
        "krg_obsidian_tooth_macana_cleaver", m,
        [M_KRG_OBSIDIAN, M_KRG_LARCH, M_KRG_RAWHIDE, M_KRG_SALVAGE, M_KRG_IVORY],
        {"label": "Kraghoul SW-Labyrinth Obsidian-Tooth Macana Cleaver", "hand": "R", "kind": "sword", "grip": "fist",
         "blade": [0.12, 0.78], "people": "kraghoul", "culture_label": "Kraghoul Pueblo", "subset": "Kraghoul Raider Arms"},
    ))

    # 10. krg_glyptodont_scrap_pavise_shield
    m = gnat.NativePropMesh()
    # Sculpted oval Doedicurus glyptodont carapace dome facing +Z with salvaged Ancient steel rim & brow band
    rings, n_seg = 7, 28
    for side in (0, 1):
        pts_g = np.zeros((rings + 1, n_seg + 1, 3), dtype=np.float32)
        uvs_g = np.zeros((rings + 1, n_seg + 1, 2), dtype=np.float32)
        uv2s_g = np.zeros((rings + 1, n_seg + 1, 2), dtype=np.float32)
        z_off = 0.024 if side == 0 else 0.008
        for ri in range(rings + 1):
            t = ri / rings
            rx = max(0.004, t * 0.27)
            ry = max(0.004, t * 0.38)
            zz = z_off + 0.062 * (1.0 - t * t)
            for si in range(n_seg + 1):
                ang = 2.0 * math.pi * si / n_seg
                pts_g[ri, si] = (rx * math.cos(ang), ry * math.sin(ang), zz)
                uvs_g[ri, si] = (0.5 + 0.48 * t * math.cos(ang), 0.5 + 0.48 * t * math.sin(ang))
                uv2s_g[ri, si] = (0.0, 2.0 * t - 1.0)
        m._append_grid(pts_g, uvs_g, 0 if side == 0 else 2, flip=(side == 1), uv2s=uv2s_g)
    # Salvaged Fellgang Ancient tread-plate cross-brow & obsidian boss spikes
    m.add_box((0.0, 0.06, 0.082), (0.21, 0.042, 0.009), mat_slot=1)
    m.add_box((0.0, -0.10, 0.076), (0.18, 0.036, 0.008), mat_slot=1)
    _add_swept_tube(m, [(0.0, 0.06, 0.086), (0.0, 0.06, 0.128)], [(0.044, 0.044), (0.008, 0.008)], mat_slot=3, n_seg=14)
    # Rear tusker-rawhide grip bar at origin (0,0,0)
    m.add_box((0.0, 0.0, -0.006), (0.016, 0.082, 0.014), mat_slot=2)
    for sy in (-0.074, 0.074):
        m.add_box((0.0, sy, 0.010), (0.020, 0.014, 0.018), mat_slot=1)
    props.append(_export_prop_glb(
        "krg_glyptodont_scrap_pavise_shield", m,
        [M_KRG_CARAPACE, M_KRG_SALVAGE, M_KRG_RAWHIDE, M_KRG_OBSIDIAN],
        {"label": "Kraghoul Glyptodont-Carapace & Salvage-Plate Pavise", "hand": "L", "kind": "shield", "grip": "fist",
         "shield_rot": [0.0, 0.0, 0.0], "people": "kraghoul", "culture_label": "Kraghoul Pueblo", "subset": "Kraghoul Raider Arms"},
    ))

    # 11. krg_giant_gatebreaker_forge_maul (1.65x Giant-scaled salvage maul for Dalab mpfb_giant refugees!)
    m = gnat.NativePropMesh()
    # Heavy 1.65x-proportioned iron-strapped larch beam shaft (y = -0.60 .. +1.24)
    _add_lathe_y(m, [(-0.60, 0.036), (-0.55, 0.028), (-0.10, 0.026), (0.40, 0.028), (0.94, 0.032), (1.24, 0.026)], n_seg=18, mat_slot=2)
    _add_helical_cord(m, lambda t: (math.cos(t * 26.0) * 0.029, -0.14 + 0.78 * t, math.sin(t * 26.0) * 0.029), 38, 0.0045, mat_slot=3, n_seg=8)
    # Colossal riveted salvaged Ancient bulkhead block head (z = -0.21 .. +0.21, y = 0.94 .. 1.22)
    m.add_box((0.0, 1.08, 0.0), (0.105, 0.125, 0.205), mat_slot=0)
    for sy in (0.98, 1.18):
        m.add_box((0.0, sy, 0.0), (0.114, 0.022, 0.175), mat_slot=1)
    # Forward battering ram face (+Z) + rear mammoth-ivory & obsidian armor-splitting beak (-Z)
    _add_lathe_z(m, [(0.195, 0.092), (0.235, 0.084), (0.248, 0.068)], n_seg=8, mat_slot=0, offset=(0.0, 1.08, 0.0))
    _add_swept_tube(m, [(0.0, 1.08, -0.195), (0.0, 1.06, -0.29), (0.0, 1.02, -0.36)],
                    [(0.056, 0.056), (0.032, 0.032), (0.008, 0.008)], mat_slot=4, n_seg=12)
    props.append(_export_prop_glb(
        "krg_giant_gatebreaker_forge_maul", m,
        [M_KRG_SALVAGE, M_KRG_RUST, M_KRG_LARCH, M_KRG_RAWHIDE, M_KRG_IVORY],
        {"label": "Kraghoul Giant-Refugee 1.65x Gatebreaker & Forge Salvage Maul", "hand": "R", "kind": "axe", "grip": "fist",
         "scale_tag": 1.65, "support": [0.0, 0.28, 0.0, 0.0, 0.64, 0.0], "blade": [0.92, 1.25],
         "people": "kraghoul", "culture_label": "Kraghoul Pueblo", "subset": "Kraghoul Raider Arms"},
    ))

    # 12. krg_labyrinth_obsidian_core_knapper
    m = gnat.NativePropMesh()
    # Curved mammoth-ivory / antler pressure-flaking billet at grip + fluted obsidian core nestled at top
    billet_pts = [(0.0, -0.11, -0.018), (0.0, -0.03, -0.004), (0.0, 0.06, 0.006), (0.0, 0.15, 0.022), (0.0, 0.21, 0.042)]
    billet_r = [(0.012, 0.012), (0.019, 0.018), (0.018, 0.017), (0.013, 0.013), (0.005, 0.005)]
    _add_swept_tube(m, billet_pts, billet_r, mat_slot=1, n_seg=16)
    _add_helical_cord(m, lambda t: (math.cos(t * 18.0) * 0.0195, -0.05 + 0.11 * t, math.sin(t * 18.0) * 0.0195), 22, 0.003, mat_slot=2, n_seg=7)
    # Faceted prismatic black obsidian core lashed in buckskin pad on side
    _add_lathe_y(m, [(0.055, 0.036), (0.115, 0.032), (0.165, 0.018), (0.180, 0.004)], n_seg=7, mat_slot=0, offset=(0.028, 0.0, 0.018))
    props.append(_export_prop_glb(
        "krg_labyrinth_obsidian_core_knapper", m,
        [M_KRG_OBSIDIAN, M_KRG_IVORY, M_KRG_RAWHIDE],
        {"label": "Kraghoul Mammoth-Ivory Billet & Fluted Obsidian Core Knapper", "hand": "R", "kind": "tool", "grip": "fist",
         "people": "kraghoul", "culture_label": "Kraghoul Pueblo", "subset": "Kraghoul Raider Arms"},
    ))

    # 13. krg_dalab_refugee_broken_collar_flail (3-node Verlet Tassel_0 -> Tassel_0_tip!)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.18, 0.022), (-0.15, 0.017), (0.0, 0.017), (0.34, 0.020), (0.42, 0.024)], n_seg=16, mat_slot=2)
    m.add_box((0.0, 0.43, 0.0), (0.024, 0.026, 0.026), mat_slot=0)
    mt1 = gnat.NativePropMesh()
    # Heavy salvage chain links extending [0..+0.15] along +Z
    _add_swept_tube(mt1, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.15)], [(0.010, 0.007)] * 2, mat_slot=1, n_seg=10, flute_amp=0.22, flute_freq=4, twist_rad=14.0)
    mt2 = gnat.NativePropMesh()
    # Shattered Dalab servitor iron neck-collar half-ring studded with obsidian & salvage lugs [0..+0.15]
    collar_pts = [(-0.048, 0.022, 0.03), (-0.062, 0.0, 0.085), (0.0, -0.024, 0.135), (0.062, 0.0, 0.085), (0.048, 0.022, 0.03)]
    _add_swept_tube(mt2, collar_pts, [(0.016, 0.012)] * len(collar_pts), mat_slot=0, n_seg=10)
    for sp_p in [(-0.068, 0.0, 0.085), (0.0, -0.036, 0.145), (0.068, 0.0, 0.085)]:
        mt2.add_box(sp_p, (0.014, 0.014, 0.020), mat_slot=3)
    props.append(_export_prop_glb(
        "krg_dalab_refugee_broken_collar_flail", m,
        [M_KRG_SALVAGE, M_KRG_RUST, M_KRG_LARCH, M_KRG_OBSIDIAN],
        {"label": "Kraghoul Dalab-Refugee Shattered Servitor-Collar War Flail", "hand": "R", "kind": "club", "grip": "fist",
         "blade": [0.22, 0.58], "people": "kraghoul", "culture_label": "Kraghoul Pueblo", "subset": "Kraghoul Raider Arms"},
        tassel_spec=((0.0, 0.44, 0.018), 0.15, 0.15, mt1, mt2),
    ))

    # 14. krg_sunstep_drover_horn_sling
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.32, 0.005), (-0.26, 0.015), (0.0, 0.016), (0.42, 0.017), (0.50, 0.020)], n_seg=16, mat_slot=2)
    # Obsidian butt spike & curved aurochs-horn sling-fork at top + braided rawhide pouch loop
    _add_lathe_y(m, [(-0.38, 0.003), (-0.32, 0.014)], n_seg=7, mat_slot=3)
    for sx in (-1.0, 1.0):
        _add_swept_tube(m, [(0.0, 0.49, 0.0), (sx * 0.042, 0.56, 0.008), (sx * 0.056, 0.63, 0.018)],
                        [(0.014, 0.014), (0.011, 0.011), (0.006, 0.006)], mat_slot=0, n_seg=12)
    sling_pts = [(-0.054, 0.62, 0.018), (-0.036, 0.48, 0.062), (0.0, 0.43, 0.078), (0.036, 0.48, 0.062), (0.054, 0.62, 0.018)]
    _add_swept_tube(m, sling_pts, [(0.005, 0.005), (0.012, 0.006), (0.024, 0.008), (0.012, 0.006), (0.005, 0.005)], mat_slot=1, n_seg=10)
    props.append(_export_prop_glb(
        "krg_sunstep_drover_horn_sling", m,
        [M_KRG_HORN, M_KRG_RAWHIDE, M_KRG_LARCH, M_KRG_OBSIDIAN],
        {"label": "Kraghoul Sunstep-Bench Aurochs-Horn & Rawhide Drover Sling", "hand": "R", "kind": "tool", "grip": "fist",
         "people": "kraghoul", "culture_label": "Kraghoul Pueblo", "subset": "Kraghoul Raider Arms"},
    ))

    # =========================================================================
    # C. 4 SOUTH RIM & KRAGHOUL PROGRESSIVE EDIBLES (`Sip_0..2` / `Bite_0..2`)
    # =========================================================================

    # 15. Sip_WardenCliffMistTeaCup
    m = gnat.NativePropMesh()
    cx_t = 0.018
    _add_lathe_y(m, [(-0.048, 0.004), (-0.045, 0.026), (-0.020, 0.042), (0.036, 0.046), (0.052, 0.048),
                     (0.050, 0.042), (0.005, 0.036), (-0.028, 0.020)], n_seg=8, mat_slot=0, offset=(cx_t, 0.0, 0.0))
    _add_lathe_y(m, [(0.028, 0.0468), (0.038, 0.0475)], n_seg=8, mat_slot=1, offset=(cx_t, 0.0, 0.0))
    sip_tea = []
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.040, 0.040), ("Sip_1", 0.022, 0.036), ("Sip_2", 0.004, 0.030)]):
        sm_t = gnat.NativePropMesh()
        _add_lathe_y(sm_t, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=16, mat_slot=2)
        sip_tea.append((snm, sm_t, (cx_t, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "Sip_WardenCliffMistTeaCup", m,
        [M_WDN_OCHRE_TILE, M_WDN_VERDIGRIS, {"color": "#88b864", "metallic": 0.04, "roughness": 0.08, "relief": ""}],
        {"label": "Warden Octagonal Ochre-Glazed Cliff Mist-Tea Cup", "hand": "R", "kind": "tool", "grip": "wide",
         "upright": [0, 1, 0], "point": [0.054, 0.052, -0.028],
         "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
         "people": "warden", "culture_label": "Warden Tribe", "subset": "South Rim Provisions"},
        stage_nodes=sip_tea,
        marker_nodes=[("Sip_Pos", (0.054, 0.052, -0.028), {"socket": "Sip_Pos"})],
    ))

    # 16. Bite_WardenSaffronFigBarleyCake
    m = gnat.NativePropMesh()
    m.add_box((0.0, -0.010, 0.0), (0.048, 0.005, 0.058), mat_slot=0)
    for sx in (-0.046, 0.046):
        m.add_box((sx, -0.002, 0.0), (0.004, 0.008, 0.056), mat_slot=0)
    bite_cakes = []
    for st_i, (st_nm, zc) in enumerate([("Bite_0", 0.034), ("Bite_1", 0.000), ("Bite_2", -0.034)]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.0, 0.010, zc), (0.036, 0.015, 0.014), mat_slot=1)
        bm.add_box((0.0, 0.026, zc), (0.024, 0.005, 0.010), mat_slot=2)
        bite_cakes.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_WardenSaffronFigBarleyCake", m,
        [M_WDN_BAMBOO,
         {"color": "#df9a2c", "metallic": 0.00, "roughness": 0.62, "relief": "salamander_scute"},
         {"color": "#582246", "metallic": 0.02, "roughness": 0.36, "relief": "salamander_scute"}],
        {"label": "Warden Saffron-Glazed Emmer Barley & Bench-Fig Cake", "hand": "R", "kind": "tool", "grip": "wide",
         "point": [0.030, 0.013, 0.040],
         "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
         "people": "warden", "culture_label": "Warden Tribe", "subset": "South Rim Provisions"},
        stage_nodes=bite_cakes,
        marker_nodes=[("Bite_Pos", (0.030, 0.013, 0.040), {"socket": "Bite_Pos"})],
    ))

    # 17. Bite_WardenRoastedMoonCapSkewer
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.09, 0.004), (0.0, 0.0045), (0.20, 0.0035), (0.23, 0.001)], n_seg=10, mat_slot=0)
    bite_caps = []
    for st_i, (st_nm, yc) in enumerate([("Bite_0", 0.175), ("Bite_1", 0.120), ("Bite_2", 0.065)]):
        bm = gnat.NativePropMesh()
        _add_lathe_y(bm, [(-0.012, 0.010), (0.0, 0.032), (0.016, 0.026), (0.024, 0.006)], n_seg=16, mat_slot=1)
        _add_lathe_y(bm, [(-0.003, 0.030), (0.003, 0.033)], n_seg=16, mat_slot=2)
        bite_caps.append((st_nm, bm, (0.0, yc, 0.0), {"stage": st_i, "edible": "food"}))
    props.append(_export_prop_glb(
        "Bite_WardenRoastedMoonCapSkewer", m,
        [M_WDN_BAMBOO,
         {"color": "#94785c", "metallic": 0.00, "roughness": 0.48, "library": "organic.fungus.cap"},
         {"color": "#8ee6d8", "metallic": 0.02, "roughness": 0.22, "emissive": "#5ad8c8", "emissive_energy": 0.85}],
        {"label": "Warden Olive-Glazed Roasted Cave Moon-Cap Skewer", "hand": "R", "kind": "tool", "grip": "fist",
         "point": [0.030, 0.181, 0.0],
         "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
         "people": "warden", "culture_label": "Warden Tribe", "subset": "South Rim Provisions"},
        stage_nodes=bite_caps,
        marker_nodes=[("Bite_Pos", (0.030, 0.181, 0.0), {"socket": "Bite_Pos"})],
    ))

    # 18. Sip_KraghoulMelinbruMelonBeerGourd
    m = gnat.NativePropMesh()
    gx = 0.022
    _add_lathe_y(m, [(-0.088, 0.006), (-0.082, 0.042), (-0.038, 0.062), (0.018, 0.054), (0.056, 0.032),
                     (0.092, 0.036), (0.094, 0.030), (0.054, 0.026)], n_seg=22, mat_slot=0, offset=(gx, 0.0, 0.0), flute_amp=0.04, flute_freq=10)
    # Mammoth-ivory drinking lip & tusker-rawhide sling wrap
    _add_lathe_y(m, [(0.084, 0.037), (0.095, 0.037)], n_seg=22, mat_slot=1, offset=(gx, 0.0, 0.0))
    _add_helical_cord(m, lambda t: (gx + math.cos(t * 16.0) * 0.056, -0.035 + 0.065 * t, math.sin(t * 16.0) * 0.056), 22, 0.0035, mat_slot=2, n_seg=7)
    sip_mel = []
    for si_k, (snm, sy_l, sr_l) in enumerate([("Sip_0", 0.082, 0.028), ("Sip_1", 0.058, 0.025), ("Sip_2", 0.032, 0.024)]):
        sm_m = gnat.NativePropMesh()
        _add_lathe_y(sm_m, [(-0.003, 0.003), (0.0, sr_l), (0.004, sr_l * 0.65)], n_seg=18, mat_slot=3)
        sip_mel.append((snm, sm_m, (gx, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))
    props.append(_export_prop_glb(
        "Sip_KraghoulMelinbruMelonBeerGourd", m,
        [{"color": "#486836", "metallic": 0.00, "roughness": 0.42, "library": "surface.melon.rind"},
         M_KRG_IVORY, M_KRG_RAWHIDE,
         {"color": "#e69428", "metallic": 0.02, "roughness": 0.14, "relief": ""}],
        {"label": "Kraghoul Sunstep Melinbru Fermented Melon-Beer Gourd", "hand": "R", "kind": "tool", "grip": "wide",
         "upright": [0, 1, 0], "point": [0.051, 0.095, -0.023],
         "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
         "people": "kraghoul", "culture_label": "Kraghoul Pueblo", "subset": "Kraghoul Raider Provisions"},
        stage_nodes=sip_mel,
        marker_nodes=[("Sip_Pos", (0.051, 0.095, -0.023), {"socket": "Sip_Pos"})],
    ))

    # =========================================================================
    # D. 2 PORTED EXTRAPLANAR CORE WEAPONS (exact match to props.json!)
    # =========================================================================

    # 19. msh_extraplanar_astral_chord_bow (ZERO static molded bowstring; tips at [0, ±0.705, -0.112]!)
    m = gnat.NativePropMesh()
    # Central Noh-porcelain & celestial-gold astrolabe riser at (0,0,0) + double-reflexed void-obsidian limbs
    _add_ring_xz(m, (0.0, 0.0, 0.028), 0.068, 0.007, mat_slot=1, n_u=24, n_v=8, tilt_z=math.pi * 0.5)
    _add_lathe_y(m, [(-0.085, 0.022), (0.0, 0.019), (0.085, 0.022)], n_seg=18, mat_slot=2)
    for sy in (-1.0, 1.0):
        limb_pts = [
            (0.0, sy * 0.075, 0.004),
            (0.0, sy * 0.220, 0.048),
            (0.0, sy * 0.410, 0.062),
            (0.0, sy * 0.585, -0.018),
            (0.0, sy * 0.705, -0.112),
        ]
        limb_r = [(0.018, 0.024), (0.016, 0.026), (0.014, 0.022), (0.011, 0.016), (0.007, 0.009)]
        _add_swept_tube(m, limb_pts, limb_r, mat_slot=0, n_seg=14)
        # Molten celestial-gold kintsugi spine & Cherenkov nock finial
        _add_swept_tube(m, limb_pts[:-1], [(0.006, 0.008)] * 4, mat_slot=1, n_seg=10)
        _add_lathe_y(m, [(sy * 0.685, 0.012), (sy * 0.705, 0.016), (sy * 0.722, 0.006)], n_seg=12, mat_slot=3, offset=(0.0, 0.0, -0.112))
    props.append(_export_prop_glb(
        "msh_extraplanar_astral_chord_bow", m,
        [M_EXT_OBSIDIAN, M_EXT_GOLD, M_EXT_PORCELAIN, M_EXT_CORONA],
        {"label": "Extraplanar Obsidian & Molten-Gold Singularity Bow", "hand": "L", "kind": "bow", "grip": "fist",
         "people": "extraplanar", "culture_label": "Extraplanar Entities", "subset": "Extraplanar Relics",
         "arrow_arm": 1.65, "string": [0.0, 0.705, -0.112, 0.0, -0.705, -0.112], "arrow": "arrow"},
    ))

    # 20. msh_extraplanar_eclipse_corona_glaive (support [0,0.25,0, 0,0.58,0], blade [0.82, 1.32]!)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.68, 0.008), (-0.62, 0.022), (-0.20, 0.017), (0.35, 0.018), (0.78, 0.021), (0.84, 0.028)], n_seg=18, mat_slot=0)
    # Kintsugi-gold helical inlay & Noh-porcelain grip sleeves
    for yc in (0.0, 0.41):
        _add_lathe_y(m, [(yc - 0.09, 0.0195), (yc + 0.09, 0.0195)], n_seg=18, mat_slot=2)
    # Eclipse-corona sunburst astrolabe halo guard at y = 0.84
    _add_ring_xz(m, (0.0, 0.84, 0.0), 0.088, 0.009, mat_slot=1, n_u=28, n_v=8, tilt_z=math.pi * 0.5)
    _add_lathe_z(m, [(-0.014, 0.048), (0.0, 0.052), (0.014, 0.048)], n_seg=20, mat_slot=0, offset=(0.0, 0.84, 0.0))
    # Sweeping void-obsidian & molten-corona glaive blade (y = 0.82 .. +1.32, edge +Z)
    gl_pts = [(0.0, 0.82, 0.006), (0.0, 0.94, 0.028), (0.0, 1.08, 0.046), (0.0, 1.21, 0.032), (0.0, 1.32, -0.012)]
    gl_r = [(0.007, 0.032), (0.006, 0.058), (0.0055, 0.066), (0.0045, 0.046), (0.0025, 0.008)]
    _add_swept_tube(m, gl_pts, gl_r, mat_slot=0, n_seg=16)
    _add_swept_tube(m, [(p[0], p[1], p[2] + 0.032) for p in gl_pts[:-1]], [(0.0035, 0.014)] * 4, mat_slot=3, n_seg=10)
    props.append(_export_prop_glb(
        "msh_extraplanar_eclipse_corona_glaive", m,
        [M_EXT_OBSIDIAN, M_EXT_GOLD, M_EXT_PORCELAIN, M_EXT_CORONA],
        {"label": "Extraplanar Void-Obsidian Eclipse Corona Glaive", "hand": "R", "kind": "spear", "grip": "fist",
         "people": "extraplanar", "culture_label": "Extraplanar Entities", "subset": "Extraplanar Arms",
         "support": [0.0, 0.25, 0.0, 0.0, 0.58, 0.0], "blade": [0.82, 1.32]},
    ))

    # =========================================================================
    # E. 10 NET-NEW EXTRAPLANAR & ANOMALY DELVE PROPS (0% human alphabets!)
    # =========================================================================

    # 21. ext_ophanim_eyed_thurible (3-node Verlet Tassel_0 -> Tassel_0_tip!)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.14, 0.016), (0.0, 0.015), (0.14, 0.018), (0.18, 0.024)], n_seg=18, mat_slot=0)
    _add_ring_xz(m, (0.0, 0.19, 0.055), 0.045, 0.006, mat_slot=1, n_u=22, n_v=8, tilt_x=0.35)
    _add_swept_tube(m, [(0.0, 0.16, 0.0), (0.0, 0.20, 0.105)], [(0.009, 0.009), (0.007, 0.007)], mat_slot=0, n_seg=10)
    mt1 = gnat.NativePropMesh()
    _add_swept_tube(mt1, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.12)], [(0.005, 0.005), (0.005, 0.005)], mat_slot=1, n_seg=8)
    mt2 = gnat.NativePropMesh()
    # Three intersecting Ophanim celestial-brass eyed rings around a Cherenkov crystal core
    _add_ring_xz(mt2, (0.0, 0.0, 0.085), 0.068, 0.008, mat_slot=0, n_u=24, n_v=8, tilt_x=0.0)
    _add_ring_xz(mt2, (0.0, 0.0, 0.085), 0.062, 0.007, mat_slot=1, n_u=24, n_v=8, tilt_x=1.05, tilt_z=0.55)
    _add_ring_xz(mt2, (0.0, 0.0, 0.085), 0.056, 0.007, mat_slot=2, n_u=24, n_v=8, tilt_x=-1.05, tilt_z=-0.55)
    _add_lathe_z(mt2, [(0.058, 0.006), (0.085, 0.032), (0.112, 0.006)], n_seg=14, mat_slot=3)
    props.append(_export_prop_glb(
        "ext_ophanim_eyed_thurible", m,
        [M_EXT_BRASS, M_EXT_GOLD, M_EXT_PORCELAIN, M_EXT_CHERENKOV],
        {"label": "Extraplanar Ophanim Eyed Celestial-Brass Thurible", "hand": "R", "kind": "tool", "grip": "fist",
         "people": "extraplanar", "culture_label": "Extraplanar Entities", "subset": "Extraplanar Relics"},
        tassel_spec=((0.0, 0.20, 0.105), 0.12, 0.15, mt1, mt2),
    ))

    # 22. ext_noh_porcelain_chorus_mask_bell
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.02, 0.018), (0.04, 0.015), (0.12, 0.020), (0.15, 0.008)], n_seg=18, mat_slot=1)
    _add_ring_xz(m, (0.0, 0.165, 0.0), 0.026, 0.005, mat_slot=1, n_u=20, n_v=7, tilt_z=math.pi * 0.5)
    # Flared white Noh-porcelain bell skirt below grip (-0.16 .. -0.02) with 3 sculpted mask brow ridges & kintsugi seams
    _add_lathe_y(m, [(-0.165, 0.074), (-0.158, 0.078), (-0.105, 0.062), (-0.045, 0.042), (-0.018, 0.020)], n_seg=24, mat_slot=0)
    for k in range(3):
        ang = k * 2.0 * math.pi / 3.0
        mx, mz = math.sin(ang) * 0.058, math.cos(ang) * 0.058
        m.add_box((mx, -0.095, mz), (0.020, 0.032, 0.012), mat_slot=0)
        m.add_box((mx, -0.088, mz * 1.08), (0.016, 0.004, 0.006), mat_slot=2)
    _add_lathe_y(m, [(-0.182, 0.014), (-0.155, 0.018), (-0.04, 0.006)], n_seg=12, mat_slot=3)
    props.append(_export_prop_glb(
        "ext_noh_porcelain_chorus_mask_bell", m,
        [M_EXT_PORCELAIN, M_EXT_BRASS, M_EXT_GOLD, M_EXT_CHERENKOV],
        {"label": "Extraplanar Noh-Porcelain Kintsugi Chorus Mask Bell", "hand": "R", "kind": "tool", "grip": "fist",
         "upright": [0, 1, 0], "people": "extraplanar", "culture_label": "Extraplanar Entities", "subset": "Extraplanar Relics"},
    ))

    # 23. ext_obsidian_tesseract_focus_orb
    m = gnat.NativePropMesh()
    # Noh-porcelain & brass lotus palm cradle at y = -0.02 .. +0.02 + 4D Schlegel hypercube cage above
    _add_lathe_y(m, [(-0.032, 0.024), (-0.010, 0.052), (0.012, 0.058), (0.016, 0.044)], n_seg=16, mat_slot=2)
    cy_t = 0.095
    s_out, s_in = 0.058, 0.028
    # Outer obsidian-chrome cube struts, inner Cherenkov cube, & 8 diagonal 4D projection struts!
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            m.add_box((sx * s_out, cy_t + sy * s_out, 0.0), (0.005, 0.005, s_out), mat_slot=0)
            m.add_box((sx * s_out, cy_t, sy * s_out), (0.005, s_out, 0.005), mat_slot=0)
            m.add_box((0.0, cy_t + sx * s_out, sy * s_out), (s_out, 0.005, 0.005), mat_slot=0)
            for sz in (-1.0, 1.0):
                p_out = (sx * s_out, cy_t + sy * s_out, sz * s_out)
                p_in = (sx * s_in, cy_t + sy * s_in, sz * s_in)
                _add_swept_tube(m, [p_out, p_in], [(0.004, 0.004), (0.003, 0.003)], mat_slot=1, n_seg=6)
    m.add_box((0.0, cy_t, 0.0), (s_in, s_in, s_in), mat_slot=3)
    props.append(_export_prop_glb(
        "ext_obsidian_tesseract_focus_orb", m,
        [M_EXT_OBSIDIAN, M_EXT_GOLD, M_EXT_PORCELAIN, M_EXT_CHERENKOV],
        {"label": "Extraplanar 4D Obsidian-Chrome Tesseract Focus Orb", "hand": "L", "kind": "tool", "grip": "wide",
         "upright": [0, 1, 0], "people": "extraplanar", "culture_label": "Extraplanar Entities", "subset": "Extraplanar Relics"},
    ))

    # 24. ext_vesper_sonic_tuning_fork
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.15, 0.018), (-0.12, 0.014), (0.0, 0.015), (0.09, 0.018)], n_seg=18, mat_slot=0)
    # U-shoulder & twin celestial-brass / obsidian-chrome resonance tines + concentric wave rings
    for sx in (-1.0, 1.0):
        tine_pts = [(0.0, 0.085, 0.0), (sx * 0.038, 0.125, 0.0), (sx * 0.042, 0.385, 0.0)]
        _add_swept_tube(m, tine_pts, [(0.012, 0.010), (0.010, 0.009), (0.008, 0.008)], mat_slot=1, n_seg=12)
    for yr, rr in ((0.22, 0.056), (0.31, 0.064)):
        _add_ring_xz(m, (0.0, yr, 0.0), rr, 0.0035, mat_slot=2, n_u=24, n_v=6)
    _add_lathe_y(m, [(0.24, 0.012), (0.28, 0.016), (0.32, 0.012)], n_seg=12, mat_slot=3)
    props.append(_export_prop_glb(
        "ext_vesper_sonic_tuning_fork", m,
        [M_EXT_OBSIDIAN, M_EXT_BRASS, M_EXT_GOLD, M_EXT_CHERENKOV],
        {"label": "Extraplanar Vesper Wave-Interference Sonic Tuning Fork", "hand": "R", "kind": "tool", "grip": "fist",
         "people": "extraplanar", "culture_label": "Extraplanar Entities", "subset": "Extraplanar Relics"},
    ))

    # 25. ext_prism_rose_refraction_lantern
    m = gnat.NativePropMesh()
    # Top grip bail at (0,0,0) & hexagonal leaded polychrome rose-window lantern suspended below (-0.28 .. -0.03)
    _add_ring_xz(m, (0.0, -0.008, 0.0), 0.034, 0.006, mat_slot=0, n_u=20, n_v=8, tilt_z=math.pi * 0.5)
    _add_lathe_y(m, [(-0.075, 0.072), (-0.045, 0.036), (-0.028, 0.016)], n_seg=6, mat_slot=0)
    _add_lathe_y(m, [(-0.225, 0.064), (-0.075, 0.068)], n_seg=6, mat_slot=2)
    for k in range(6):
        ang = k * math.pi / 3.0
        _add_swept_tube(m, [(math.cos(ang) * 0.065, -0.225, math.sin(ang) * 0.065),
                            (math.cos(ang) * 0.069, -0.075, math.sin(ang) * 0.069)], [(0.006, 0.006)] * 2, mat_slot=1, n_seg=6)
    _add_lathe_y(m, [(-0.275, 0.010), (-0.245, 0.048), (-0.225, 0.068)], n_seg=6, mat_slot=0)
    _add_lathe_y(m, [(-0.18, 0.026), (-0.12, 0.026)], n_seg=12, mat_slot=3)
    props.append(_export_prop_glb(
        "ext_prism_rose_refraction_lantern", m,
        [M_EXT_BRASS, M_EXT_LEAD, M_EXT_STAINED_ROSE, M_EXT_CORONA],
        {"label": "Extraplanar Leaded Rose-Window Prism Refraction Lantern", "hand": "L", "kind": "tool", "grip": "fist",
         "upright": [0, 1, 0], "people": "extraplanar", "culture_label": "Extraplanar Entities", "subset": "Extraplanar Relics"},
    ))

    # 26. ext_chained_wormhole_shackle_key (3-node Verlet Tassel_0 -> Tassel_0_tip!)
    m = gnat.NativePropMesh()
    # Astrolabe bow at -Y, fluted celestial-brass shaft through (0,0,0), geometric 4D hypercube bit at +Y
    _add_ring_xz(m, (0.0, -0.115, 0.0), 0.046, 0.007, mat_slot=0, n_u=24, n_v=8, tilt_x=math.pi * 0.5)
    _add_ring_xz(m, (0.0, -0.115, 0.0), 0.026, 0.005, mat_slot=1, n_u=20, n_v=6)
    _add_lathe_y(m, [(-0.070, 0.014), (0.0, 0.015), (0.24, 0.013), (0.28, 0.010)], n_seg=16, mat_slot=0)
    # Stepped non-Euclidean key wards along +Z
    m.add_box((0.0, 0.215, 0.032), (0.008, 0.045, 0.028), mat_slot=2)
    m.add_box((0.0, 0.235, 0.052), (0.014, 0.018, 0.012), mat_slot=3)
    mt1 = gnat.NativePropMesh()
    _add_swept_tube(mt1, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.11)], [(0.006, 0.006)] * 2, mat_slot=0, n_seg=8)
    mt2 = gnat.NativePropMesh()
    _add_ring_xz(mt2, (0.0, 0.0, 0.055), 0.042, 0.009, mat_slot=2, n_u=18, n_v=8, tilt_x=math.pi * 0.5)
    props.append(_export_prop_glb(
        "ext_chained_wormhole_shackle_key", m,
        [M_EXT_BRASS, M_EXT_GOLD, M_EXT_OBSIDIAN, M_EXT_CHERENKOV],
        {"label": "Extraplanar Astrolabe-Bitted Chained Wormhole Shackle Key", "hand": "R", "kind": "tool", "grip": "fist",
         "people": "extraplanar", "culture_label": "Extraplanar Entities", "subset": "Extraplanar Relics"},
        tassel_spec=((0.0, -0.16, 0.0), 0.11, 0.10, mt1, mt2),
    ))

    # 27. anom_navidson_drift_measuring_tape (The House / Babel non-Euclidean drift reel — 0% letters!)
    m = gnat.NativePropMesh()
    # Heavy lead-and-brass drum casing held in palm + extended yellow/brass geometric-graduated measuring ribbon
    _add_lathe_z(m, [(-0.024, 0.068), (0.024, 0.068)], n_seg=24, mat_slot=1, offset=(0.0, 0.02, 0.0))
    _add_ring_xz(m, (0.0, 0.02, 0.026), 0.052, 0.005, mat_slot=0, n_u=22, n_v=7, tilt_x=math.pi * 0.5)
    # Crank arm + taut rigid survey tape blade extending +0.26 m along +Y with geometric tick bars
    m.add_box((0.0, 0.02, 0.036), (0.036, 0.008, 0.006), mat_slot=0)
    m.add_box((0.038, 0.155, 0.0), (0.0025, 0.135, 0.014), mat_slot=2)
    for ty in (0.06, 0.10, 0.14, 0.18, 0.22, 0.26):
        m.add_box((0.041, ty, 0.0), (0.002, 0.003, 0.012), mat_slot=3)
    m.add_box((0.038, 0.292, 0.0), (0.008, 0.008, 0.018), mat_slot=0)
    props.append(_export_prop_glb(
        "anom_navidson_drift_measuring_tape", m,
        [M_EXT_BRASS, M_EXT_LEAD, {"color": "#e2b234", "metallic": 0.45, "roughness": 0.28}, M_EXT_OBSIDIAN],
        {"label": "Babel-House Spatial-Drift Brass & Lead Survey Tape", "hand": "L", "kind": "tool", "grip": "wide",
         "people": "extraplanar", "culture_label": "Valley Anomaly Delvers", "subset": "Anomaly Survey Gear"},
    ))

    # 28. anom_stilled_ground_chrono_pendulum (3-node Verlet Tassel_0 -> Tassel_0_tip!)
    m = gnat.NativePropMesh()
    _add_lathe_y(m, [(-0.11, 0.016), (0.0, 0.015), (0.12, 0.018)], n_seg=18, mat_slot=0)
    # Arched alabaster & brass gallows bracket extending to +Z socket
    _add_swept_tube(m, [(0.0, 0.12, 0.0), (0.0, 0.19, 0.045), (0.0, 0.18, 0.115)], [(0.012, 0.012), (0.010, 0.010), (0.008, 0.008)], mat_slot=1, n_seg=10)
    _add_ring_xz(m, (0.0, 0.15, 0.055), 0.038, 0.004, mat_slot=0, n_u=20, n_v=6, tilt_z=math.pi * 0.5)
    mt1 = gnat.NativePropMesh()
    _add_swept_tube(mt1, [(0.0, 0.0, 0.0), (0.0, 0.0, 0.12)], [(0.0035, 0.0035)] * 2, mat_slot=0, n_seg=6)
    mt2 = gnat.NativePropMesh()
    _add_lathe_z(mt2, [(0.0, 0.006), (0.035, 0.034), (0.075, 0.018), (0.105, 0.003)], n_seg=16, mat_slot=2)
    _add_ring_xz(mt2, (0.0, 0.0, 0.038), 0.038, 0.004, mat_slot=0, n_u=20, n_v=6, tilt_x=math.pi * 0.5)
    props.append(_export_prop_glb(
        "anom_stilled_ground_chrono_pendulum", m,
        [M_EXT_BRASS, M_EXT_ALABASTER, M_EXT_CHERENKOV],
        {"label": "Stilled-Ground Time-Gradient Alabaster & Brass Chrono-Pendulum", "hand": "R", "kind": "tool", "grip": "fist",
         "people": "extraplanar", "culture_label": "Valley Anomaly Delvers", "subset": "Anomaly Survey Gear"},
        tassel_spec=((0.0, 0.18, 0.115), 0.12, 0.105, mt1, mt2),
    ))

    # 29. anom_press_3g_plumb_clinometer
    m = gnat.NativePropMesh()
    # Heavy lead-and-brass 3g high-gravity A-frame clinometer held upright
    for sx in (-1.0, 1.0):
        _add_swept_tube(m, [(0.0, 0.14, 0.0), (sx * 0.095, -0.10, 0.0)], [(0.011, 0.011), (0.013, 0.013)], mat_slot=0, n_seg=10)
    m.add_box((0.0, -0.05, 0.0), (0.088, 0.010, 0.012), mat_slot=1)
    # Graduated brass arc & heavy compressed 3g obsidian/lead plumb weight on central rod
    _add_ring_xz(m, (0.0, 0.14, 0.0), 0.145, 0.006, mat_slot=0, n_u=24, n_v=7, tilt_x=math.pi * 0.5)
    _add_lathe_y(m, [(-0.085, 0.006), (-0.065, 0.028), (-0.035, 0.024), (0.135, 0.004)], n_seg=14, mat_slot=2)
    props.append(_export_prop_glb(
        "anom_press_3g_plumb_clinometer", m,
        [M_EXT_BRASS, M_EXT_LEAD, M_EXT_OBSIDIAN],
        {"label": "The-Press 3g High-Gravity Lead & Brass Plumb Clinometer", "hand": "L", "kind": "tool", "grip": "wide",
         "upright": [0, 1, 0], "people": "extraplanar", "culture_label": "Valley Anomaly Delvers", "subset": "Anomaly Survey Gear"},
    ))

    # 30. anom_dorado_portal_anchor_spike
    m = gnat.NativePropMesh()
    # Fluted obsidian-chrome & brass reality-grounding spike (-0.28 .. +0.36) with 4 unfolded astrolabe fins & Cherenkov core
    _add_lathe_y(m, [(-0.28, 0.004), (-0.18, 0.022), (-0.06, 0.020), (0.08, 0.020), (0.22, 0.032), (0.34, 0.014)], n_seg=8, mat_slot=0)
    _add_lathe_y(m, [(0.10, 0.024), (0.20, 0.028)], n_seg=16, mat_slot=3)
    for k in range(4):
        ang = k * math.pi * 0.5
        fx, fz = math.cos(ang) * 0.056, math.sin(ang) * 0.056
        m.add_box((fx, 0.20, fz), (0.028 if k % 2 == 0 else 0.006, 0.075, 0.006 if k % 2 == 0 else 0.028), mat_slot=1)
    _add_ring_xz(m, (0.0, 0.24, 0.0), 0.068, 0.006, mat_slot=2, n_u=24, n_v=7)
    props.append(_export_prop_glb(
        "anom_dorado_portal_anchor_spike", m,
        [M_EXT_OBSIDIAN, M_EXT_BRASS, M_EXT_GOLD, M_EXT_CHERENKOV],
        {"label": "Dorado Portal Phase-Grounding Obsidian & Brass Anchor Spike", "hand": "R", "kind": "tool", "grip": "fist",
         "people": "extraplanar", "culture_label": "Valley Anomaly Delvers", "subset": "Anomaly Survey Gear"},
    ))

    return props


def main() -> None:
    t0 = time.perf_counter()
    print("=== Building 30 1K PBR Props & Edibles (Warden, Kraghoul, Extraplanar & Anomalies) ===")
    props = build_all_30_props()
    built_ids = [p["id"] for p in props]
    assert built_ids == EXPECTED_30_PROPS, f"Mismatch: {built_ids} != {EXPECTED_30_PROPS}"

    total_bytes = 0
    for idx, rec in enumerate(props, 1):
        glb_path = OUT_PROPS_DIR / f"{rec['id']}.glb"
        assert glb_path.is_file() and glb_path.stat().st_size > 1024, f"Missing/empty GLB: {glb_path}"
        assert_glb_100pct_pbr(glb_path)
        sz = glb_path.stat().st_size
        total_bytes += sz
        print(f"  [{idx:2d}/30] {rec['id'] + '.glb':<42} | {sz / 1024.0:6.1f} KB | 100% 1K PBR OK")

    elapsed = time.perf_counter() - t0
    manifest = {
        "compiler_version": 2,
        "culture": "south_rim_extraplanar",
        "module": "south_rim_extraplanar_props",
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
    MANIFEST_OUT.write_text(json.dumps(manifest, indent=1) + "\n", encoding="utf-8", newline="\n")
    print(f"[OK] Built 30/30 props ({manifest['total_glb_mb']} MB) in {elapsed:.2f}s -> {MANIFEST_OUT}")


if __name__ == "__main__":
    main()
