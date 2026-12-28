#!/usr/bin/env python3
"""Godot-Native 1K PBR Hand Props, Relics & Vault Containment Builder for Wave #6:
  - Delve & Rope Gear (10)
  - Relic Classes RC-1..RC-6 & Pre-Cataclysm Salvage (8)
  - Order of Historians Saffron-Lead-Brass Containment Set & Rations (6)
(`godot/tools/godot_native_garments/ruins_delve_props_native.py`)

Locked Design & Script Rules:
  - Order of Historians Field/Delve/Vault Palette (`A2`):
      Saffron cloth/lacquer (`#e09224` / `#d8841c`), dull grey lead (`#585e66`,
      `metal.lead.sheet`), and burnished brass (`#c89b3c`, `metal.brass.burnished`) trim.
  - Pre-Cataclysm Ancient Script Exception:
      Salvaged pre-Cataclysm Ancient chassis & data slates (`rel_rc2_etched_data_slate`,
      `rel_rc4_ancient_chassis_spec_plate`) bear crisp pre-Cataclysm stenciled markings
      (`AUX-7`, `SEC-04`, hazard chevrons) paired with saffron Order wax seals / non-Latin
      tags; Order-made boards & satchels (`hist_scp_containment_register_board`, etc.)
      use 0% English (three-dot seen/said/inferred margin glyphs & geometric seals only).

Strict Isolation:
  - Writes ONLY `godot/tools/godot_native_garments/out/ruins_delve_props_manifest.json`
    and `godot/data/characters/pieces/props/<id>.glb` for the 24 owned Wave #6 props.
  - Touches ZERO shared files (`godot_native_props.json`, `activities.json`, etc.).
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
MANIFEST_OUT = HERE / "out" / "ruins_delve_props_manifest.json"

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

EXPECTED_24_PROPS: List[str] = [
    # Delve & Rope Gear (10)
    "dlv_belay_rope_coil",
    "dlv_bronze_piton_hammer_set",
    "dlv_knotted_abseil_line",
    "dlv_folding_rope_ladder_bundle",
    "dlv_brass_carbide_brow_lamp",
    "dlv_ochre_chalk_waymark_kit",
    "dlv_ruin_floor_sounding_probe",
    "dlv_tungang_code_shutter_lamp",
    "dlv_ancient_override_crank_key",
    "dlv_diver_lead_sole_weight_belt",
    # Relic Classes RC-1..RC-6 (8)
    "rel_rc1_voltaic_energy_cell",
    "rel_rc2_etched_data_slate",
    "rel_rc3_flickering_cyan_strip_shard",
    "rel_rc4_ancient_chassis_spec_plate",
    "rel_rc5_cryo_biogel_ampoule_cradle",
    "rel_rc6_tainted_subcore_resonator",
    "rel_salvaged_servo_actuator",
    "rel_procrastinator_chrono_coil",
    # Order of Historians Saffron-Lead-Brass Containment Set & Rations (6)
    "hist_saffron_keepwell_satchel",
    "hist_scp_containment_register_board",
    "hist_saffron_lead_seal_stamp",
    "hist_lead_lined_rc6_casket",
    "Bite_DelverHardtackPemmicanBar",
    "Sip_HistorianSaffronThermosFlask",
]


# ==============================================================================
# 1. VECTOR STENCIL & ORDER EPIGRAPHY BAND PAINTERS
# ==============================================================================

_STENCIL_GLYPHS: Dict[str, List[Tuple[float, float, float, float]]] = {
    "S": [(0.88, 0.14, 0.16, 0.14), (0.14, 0.18, 0.14, 0.46), (0.18, 0.50, 0.82, 0.50), (0.86, 0.54, 0.86, 0.82), (0.84, 0.86, 0.12, 0.86)],
    "E": [(0.16, 0.12, 0.16, 0.88), (0.24, 0.14, 0.86, 0.14), (0.24, 0.50, 0.74, 0.50), (0.24, 0.86, 0.86, 0.86)],
    "C": [(0.86, 0.20, 0.24, 0.14), (0.16, 0.20, 0.16, 0.80), (0.24, 0.86, 0.86, 0.80)],
    "-": [(0.20, 0.50, 0.80, 0.50)],
    "0": [(0.20, 0.16, 0.80, 0.16), (0.20, 0.84, 0.80, 0.84), (0.16, 0.22, 0.16, 0.78), (0.84, 0.22, 0.84, 0.78), (0.26, 0.74, 0.74, 0.26)],
    "4": [(0.72, 0.12, 0.14, 0.58), (0.14, 0.62, 0.88, 0.62), (0.72, 0.18, 0.72, 0.88)],
    "A": [(0.50, 0.12, 0.14, 0.88), (0.50, 0.12, 0.86, 0.88), (0.26, 0.60, 0.74, 0.60)],
    "U": [(0.16, 0.12, 0.16, 0.76), (0.84, 0.12, 0.84, 0.76), (0.22, 0.86, 0.78, 0.86)],
    "X": [(0.14, 0.14, 0.44, 0.44), (0.56, 0.56, 0.86, 0.86), (0.86, 0.14, 0.56, 0.44), (0.44, 0.56, 0.14, 0.86)],
    "7": [(0.14, 0.14, 0.86, 0.14), (0.84, 0.20, 0.34, 0.88)],
}


def _draw_stencil_code(
    dc: ImageDraw.ImageDraw,
    dh: Optional[ImageDraw.ImageDraw],
    code: str,
    x0: int,
    y0: int,
    char_w: int,
    char_h: int,
    gap: int,
    stroke_w: int,
    col: Tuple[int, int, int],
    h_val: int = 104,
) -> None:
    cx = x0
    for ch in code:
        segs = _STENCIL_GLYPHS.get(ch, [])
        for ux0, uy0, ux1, uy1 in segs:
            p0 = (int(cx + ux0 * char_w), int(y0 + uy0 * char_h))
            p1 = (int(cx + ux1 * char_w), int(y0 + uy1 * char_h))
            dc.line([p0, p1], fill=col, width=stroke_w)
            if dh is not None:
                dh.line([p0, p1], fill=h_val, width=stroke_w)
        cx += char_w + gap


def _paint_rc2_data_slate_band(
    alb_srgb: np.ndarray,
    hgt: np.ndarray,
    rgh: np.ndarray,
    met: np.ndarray,
    em_lin: np.ndarray,
) -> None:
    """Dark glass-ceramic Ancient tablet face w/ glowing cyan micro-circuit traces & AUX-7 stencil."""
    sh, sw = alb_srgb.shape[:2]
    im = Image.fromarray(np.clip(alb_srgb * 255.0, 0, 255).astype(np.uint8), "RGB")
    hm = Image.fromarray(np.clip(hgt * 255.0, 0, 255).astype(np.uint8), "L")
    em = Image.new("RGB", (sw, sh), (0, 0, 0))
    dc, dh, de = ImageDraw.Draw(im), ImageDraw.Draw(hm), ImageDraw.Draw(em)

    # Recessed dark obsidian-ceramic screen field
    dc.rectangle([28, 12, sw - 28, sh - 12], fill=(16, 23, 30), outline=(58, 186, 204), width=4)
    dh.rectangle([28, 12, sw - 28, sh - 12], outline=196, width=4)

    # Pre-Cataclysm header bar w/ crisp AUX-7 stencil (legitimate Ancient exception)
    bar_h = max(22, int(sh * 0.22))
    dc.rectangle([42, 18, sw - 42, 18 + bar_h], fill=(24, 36, 46), outline=(44, 152, 168), width=2)
    cw = max(18, int(bar_h * 0.62))
    ch = max(16, int(bar_h * 0.72))
    _draw_stencil_code(dc, dh, "AUX-7", 64, 18 + (bar_h - ch) // 2, cw, ch, 10, max(3, ch // 6), (118, 242, 252), 180)
    _draw_stencil_code(de, None, "AUX-7", 64, 18 + (bar_h - ch) // 2, cw, ch, 10, max(3, ch // 6), (92, 236, 248), 180)

    # Glowing cyan micro-circuit bus traces, logic gates & IC pads
    cyan_dim = (38, 164, 182)
    cyan_hot = (86, 246, 255)
    y_base = 26 + bar_h
    n_tracks = 7
    for ti in range(n_tracks):
        yt = y_base + int((sh - y_base - 22) * (ti + 0.5) / n_tracks)
        x_turn = 180 + ((ti * 113) % (sw - 380))
        pts = [(68, yt), (x_turn, yt), (x_turn + 34, yt + (10 if ti % 2 == 0 else -10)), (sw - 86, yt + (10 if ti % 2 == 0 else -10))]
        dc.line(pts, fill=cyan_hot if ti % 2 == 0 else cyan_dim, width=3)
        de.line(pts, fill=cyan_hot if ti % 2 == 0 else (34, 148, 168), width=3)
        dh.line(pts, fill=192, width=3)
        for px, py in (pts[0], pts[-1]):
            dc.ellipse([px - 5, py - 5, px + 5, py + 5], fill=cyan_hot)
            de.ellipse([px - 5, py - 5, px + 5, py + 5], fill=cyan_hot)

    # Central logic die block
    cx, cy = int(sw * 0.62), int(y_base + (sh - y_base - 18) * 0.5)
    rx, ry = 58, max(16, int((sh - y_base) * 0.24))
    dc.rectangle([cx - rx, cy - ry, cx + rx, cy + ry], fill=(12, 32, 40), outline=cyan_hot, width=3)
    de.rectangle([cx - rx, cy - ry, cx + rx, cy + ry], outline=cyan_hot, width=3)
    dc.ellipse([cx - 14, cy - 14, cx + 14, cy + 14], outline=cyan_hot, width=3)
    de.ellipse([cx - 14, cy - 14, cx + 14, cy + 14], outline=cyan_hot, width=3)

    alb_srgb[:] = np.asarray(im, np.float32) / 255.0
    hgt[:] = np.asarray(hm, np.float32) / 255.0
    rgh[:] = 0.11
    met[:] = 0.08
    em_srgb = np.asarray(em, np.float32) / 255.0
    em_lin[:] = np.power(np.clip(em_srgb, 0.0, 1.0), 2.2) * 2.5


def _paint_rc4_chassis_plate_band(
    alb_srgb: np.ndarray,
    hgt: np.ndarray,
    rgh: np.ndarray,
    met: np.ndarray,
    em_lin: np.ndarray,
) -> None:
    """Salvaged white-alloy Ancient chassis plate w/ SEC-04 stencil & black/amber hazard chevrons."""
    sh, sw = alb_srgb.shape[:2]
    im = Image.fromarray(np.clip(alb_srgb * 255.0, 0, 255).astype(np.uint8), "RGB")
    hm = Image.fromarray(np.clip(hgt * 255.0, 0, 255).astype(np.uint8), "L")
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    # Brushed white-alloy plate border seam
    dc.rectangle([18, 10, sw - 18, sh - 10], outline=(112, 120, 130), width=5)
    dh.rectangle([18, 10, sw - 18, sh - 10], outline=82, width=5)

    # Top hazard chevron stripe band (amber & charcoal)
    hz_y0, hz_y1 = 18, max(38, int(sh * 0.24))
    dc.rectangle([30, hz_y0, sw - 30, hz_y1], fill=(214, 152, 34))
    step = 48
    for xk in range(-sh, sw + sh, step):
        poly = [(xk, hz_y1), (xk + step // 2, hz_y1), (xk + step, hz_y0), (xk + step // 2, hz_y0)]
        dc.polygon(poly, fill=(34, 36, 40))
    dc.rectangle([30, hz_y0, sw - 30, hz_y1], outline=(52, 56, 62), width=3)

    # Crisp pre-Cataclysm SEC-04 bulkhead stencil in dark slate ink
    ch = max(26, int(sh * 0.34))
    cw = max(24, int(ch * 0.72))
    sy = hz_y1 + max(10, int(sh * 0.10))
    _draw_stencil_code(dc, dh, "SEC-04", 72, sy, cw, ch, 14, max(5, ch // 5), (38, 44, 52), 96)

    # Lower specification data bars (pure geometric bars & calibration ticks, 0% extra prose)
    by = min(sh - 22, sy + ch + 14)
    dc.line([(72, by), (sw - 220, by)], fill=(78, 86, 96), width=4)
    for tx in range(72, sw - 220, 36):
        dc.line([(tx, by - 6), (tx, by + 6)], fill=(78, 86, 96), width=2)

    alb_srgb[:] = np.asarray(im, np.float32) / 255.0
    hgt[:] = np.asarray(hm, np.float32) / 255.0
    em_lin[:] = 0.0


def _paint_historian_register_folio_band(
    alb_srgb: np.ndarray,
    hgt: np.ndarray,
    rgh: np.ndarray,
    met: np.ndarray,
    em_lin: np.ndarray,
) -> None:
    """Order of Historians SCP-style containment folio (STRICT 0% ENGLISH:
    three-dot seen/said/inferred margin glyphs, rounded non-Latin strokes & geometric seal)."""
    sh, sw = alb_srgb.shape[:2]
    im = Image.fromarray(np.clip(alb_srgb * 255.0, 0, 255).astype(np.uint8), "RGB")
    hm = Image.fromarray(np.clip(hgt * 255.0, 0, 255).astype(np.uint8), "L")
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    saffron = (218, 134, 28)
    ink = (42, 34, 28)
    lead_ink = (88, 94, 102)
    vermilion = (172, 58, 34)

    # Saffron-ruled containment border & left margin column for seen/said/inferred marks
    dc.rectangle([24, 10, sw - 24, sh - 10], outline=saffron, width=6)
    dh.rectangle([24, 10, sw - 24, sh - 10], outline=164, width=6)
    margin_x = 156
    dc.line([(margin_x, 14), (margin_x, sh - 14)], fill=saffron, width=4)

    # Top-right geometric Order containment seal (concentric rings + inscribed hexagon, 0% English)
    scx, scy = sw - 126, max(36, int(sh * 0.25))
    sr = max(20, int(sh * 0.16))
    dc.ellipse([scx - sr, scy - sr, scx + sr, scy + sr], outline=saffron, width=4)
    dc.ellipse([scx - int(sr * 0.65), scy - int(sr * 0.65), scx + int(sr * 0.65), scy + int(sr * 0.65)], outline=vermilion, width=3)
    hex_pts = [(scx + int(sr * 0.65 * math.cos(k * math.pi / 3.0)), scy + int(sr * 0.65 * math.sin(k * math.pi / 3.0))) for k in range(6)]
    dc.polygon(hex_pts, outline=ink)

    # Three rows of three-dot epistemic margin glyphs:
    #   Row 0 (Seen): upright triangle of 3 dots (∴)
    #   Row 1 (Said): inverted triangle of 3 dots (∵)
    #   Row 2 (Inferred): diagonal/linear triad of 3 ringed dots
    n_rows = 4
    for ri in range(n_rows):
        ry = int(sh * (0.20 + 0.19 * ri))
        dc.line([(margin_x + 16, ry + 10), (sw - 48, ry + 10)], fill=(196, 182, 154), width=2)
        mx = 90
        r_dot = 5
        if ri % 3 == 0:
            dots = [(mx, ry - 8), (mx - 10, ry + 6), (mx + 10, ry + 6)]
        elif ri % 3 == 1:
            dots = [(mx - 10, ry - 6), (mx + 10, ry - 6), (mx, ry + 8)]
        else:
            dots = [(mx - 12, ry + 6), (mx, ry), (mx + 12, ry - 6)]
        for dx, dy in dots:
            dc.ellipse([dx - r_dot, dy - r_dot, dx + r_dot, dy + r_dot], fill=vermilion if ri == 0 else lead_ink)
            dh.ellipse([dx - r_dot, dy - r_dot, dx + r_dot, dy + r_dot], fill=190)

        # Non-Latin rounded book-hand calligraphic wave/arc strokes across line
        end_x = (sw - 210) if ri < 2 else (sw - 68)
        gx = margin_x + 28
        seg_i = 0
        while gx < end_x - 28:
            gw = 18 + ((ri * 13 + seg_i * 17) % 24)
            dc.arc([gx, ry - 8, gx + gw, ry + 6], 15, 205, fill=ink, width=3)
            if (seg_i + ri) % 2 == 0:
                dc.line([(gx + gw // 2, ry - 9), (gx + gw // 2, ry + 7)], fill=ink, width=2)
            gx += gw + 10
            seg_i += 1

    alb_srgb[:] = np.asarray(im, np.float32) / 255.0
    hgt[:] = np.asarray(hm, np.float32) / 255.0
    rgh[:] = 0.68
    met[:] = 0.0
    em_lin[:] = 0.0


# ==============================================================================
# 2. 1K PBR PROP EXPORTER & GEOMETRY HELPERS
# ==============================================================================

def _export_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: List[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    stage_nodes: Optional[List[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[List[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    assert prop_id in EXPECTED_24_PROPS, f"Unexpected prop_id: {prop_id}"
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
        met_arr = np.full((sh, W), met, dtype=np.float32)
        nrm_s = gnat._sobel_height_to_normal(hgt_s, float(sm.get("relief_strength", 2.6)))

        # Blend real `core/materials/library/*` grain & normal detail when `lib_id` is specified
        lib_id = sm.get("lib_id")
        if lib_id:
            lib_alb_srgb, lib_nrm, lib_rgh = load_pbr_source(str(lib_id), 512)
            reps_y = max(1, (sh + 511) // 512)
            la = np.tile(lib_alb_srgb, (reps_y, 2, 1))[:sh, :W]
            ln = np.tile(lib_nrm, (reps_y, 2, 1))[:sh, :W] * 2.0 - 1.0
            lr = np.tile(lib_rgh, (reps_y, 2))[:sh, :W]
            lum = 0.2126 * la[..., 0] + 0.7152 * la[..., 1] + 0.0722 * la[..., 2]
            grain = np.clip(lum / max(float(lum.mean()), 0.08), 0.58, 1.42)[..., None]
            alb_s = np.clip(alb_s * (0.35 + 0.65 * grain), 0.0, 1.0)
            rgh_arr = np.clip(0.55 * rgh_arr + 0.45 * (lr + (rgh - 0.5)), 0.06, 0.98)
            nx = nrm_s[..., 0] * 0.55 + ln[..., 0] * 0.65
            ny = nrm_s[..., 1] * 0.55 + ln[..., 1] * 0.65
            nz = np.maximum(0.2, nrm_s[..., 2] * ln[..., 2])
            inv = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz + 1e-8)
            nrm_s = np.dstack([nx * inv, ny * inv, nz * inv])

        em_band = np.zeros((sh, W, 3), dtype=np.float32)
        if sm.get("emissive") is not None:
            ec = np.asarray(
                gnat.srgb_hex_to_lin(sm["emissive"]) if isinstance(sm["emissive"], str) else sm["emissive"],
                dtype=np.float32,
            )
            e_en = float(sm.get("emissive_energy", 2.0))
            em_band = ec[None, None, :] * e_en * (0.78 + 0.22 * hgt_s[..., None])

        painter: Optional[Callable[..., None]] = sm.get("painter")
        if painter is not None:
            alb_band_srgb = np.power(np.clip(alb_s, 0.0, 1.0), 1.0 / 2.2)
            h_paint = hgt_s.copy()
            painter(alb_band_srgb, h_paint, rgh_arr, met_arr, em_band)
            alb_s = np.power(np.clip(alb_band_srgb, 0.0, 1.0), 2.2)
            nrm_s = gnat._sobel_height_to_normal(h_paint, float(sm.get("relief_strength", 2.8)))

        if float(em_band.max()) > 1e-5:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            em_full[y0:y1] = em_band
            em_max = max(em_max, float(em_band.max()))

        alb[y0:y1] = np.clip(alb_s, 0.0, 1.0)
        ao_1k[y0:y1] = ao_s
        rgh_1k[y0:y1] = rgh_arr
        met_1k[y0:y1] = met_arr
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
        "asset": {"version": "2.0", "generator": "Krator Ruins/Delve/Historians 1K Prop Compiler v2"},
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
    scale_xz: Tuple[float, float] = (1.0, 1.0),
) -> None:
    cx, cy, cz = center
    ca_x, sa_x = math.cos(tilt_x), math.sin(tilt_x)
    ca_z, sa_z = math.cos(tilt_z), math.sin(tilt_z)
    sx, sz = scale_xz
    pts: List[Tuple[float, float, float]] = []
    rads: List[Tuple[float, float]] = []
    for i in range(n_u + 1):
        ang = (2.0 * math.pi * i) / n_u
        lx = major_r * sx * math.cos(ang)
        ly = 0.0
        lz = major_r * sz * math.sin(ang)
        y1 = ly * ca_x - lz * sa_x
        z1 = ly * sa_x + lz * ca_x
        x2 = lx * ca_z - y1 * sa_z
        y2 = lx * sa_z + y1 * ca_z
        pts.append((cx + x2, cy + y2, cz + z1))
        rads.append((minor_r, minor_r))
    _add_swept_tube(mesh, pts, rads, mat_slot=mat_slot, n_seg=n_v, cap_ends=False)


def _add_front_panel_z(
    mesh: gnat.NativePropMesh,
    center: Tuple[float, float, float],
    half_w: float,
    half_h: float,
    mat_slot: int,
) -> None:
    """Upright +Z quad panel mapping image top-left `(u=0, v=0)` to `(-half_w, +half_h)`."""
    cx, cy, cz = center
    pts = np.array([
        [(cx - half_w, cy - half_h, cz), (cx + half_w, cy - half_h, cz)],
        [(cx - half_w, cy + half_h, cz), (cx + half_w, cy + half_h, cz)],
    ], dtype=np.float32)
    uvs = np.array([
        [(0.02, 0.98), (0.98, 0.98)],
        [(0.02, 0.02), (0.98, 0.02)],
    ], dtype=np.float32)
    uv2s = np.array([[(-1.0, -1.0), (1.0, -1.0)], [(-1.0, 1.0), (1.0, 1.0)]], dtype=np.float32)
    mesh._append_grid(pts, uvs, mat_slot, flip=True, uv2s=uv2s)


# ==============================================================================
# 3. CANONICAL SHARED SLOT MATERIALS (SAFFRON #e09224/#d8841c, LEAD #585e66, BRASS #c89b3c)
# ==============================================================================

MAT_SAFFRON_CLOTH = {"color": "#e09224", "metallic": 0.00, "roughness": 0.72, "relief": "quilted_kazaghand", "lib_id": "cloth.canvas"}
MAT_SAFFRON_LACQUER = {"color": "#d8841c", "metallic": 0.02, "roughness": 0.20, "relief": "salamander_scute", "lib_id": "wood.lacquer"}
MAT_SAFFRON_WAX = {"color": "#e09224", "metallic": 0.00, "roughness": 0.28, "relief": "salamander_scute", "lib_id": "wax.candle"}
MAT_LEAD_SHEET = {"color": "#585e66", "metallic": 0.82, "roughness": 0.54, "relief": "salamander_scute", "lib_id": "metal.lead.sheet"}
MAT_BRASS_BURNISHED = {"color": "#c89b3c", "metallic": 0.94, "roughness": 0.22, "relief": "watered_fluted", "lib_id": "metal.brass.burnished"}
MAT_BRONZE_PHOSPHOR = {"color": "#b87a38", "metallic": 0.92, "roughness": 0.26, "relief": "watered_fluted", "lib_id": "metal.bronze.cast"}
MAT_COPPER_ANCIENT = {"color": "#c86c3a", "metallic": 0.93, "roughness": 0.22, "relief": "watered_fluted", "lib_id": "metal.copper.mantra"}
MAT_WHITE_ALLOY = {"color": "#dce2e8", "metallic": 0.86, "roughness": 0.26, "relief": "watered_fluted", "lib_id": "metal.ancient.white"}
MAT_DARK_TITANIUM = {"color": "#2c313a", "metallic": 0.88, "roughness": 0.34, "relief": "watered_fluted", "lib_id": "metal.titanium"}
MAT_HEMP_ROPE = {"color": "#b49664", "metallic": 0.00, "roughness": 0.82, "relief": "pleated_hakama", "lib_id": "fibre.rope.twist"}
MAT_ASH_WOOD = {"color": "#8e6c48", "metallic": 0.00, "roughness": 0.64, "relief": "pleated_hakama", "lib_id": "wood.reclaimed"}
MAT_TARRED_CANVAS = {"color": "#262422", "metallic": 0.00, "roughness": 0.46, "relief": "pleated_hakama", "lib_id": "cloth.canvas.oiled"}


# ==============================================================================
# 4. BUILD ALL 24 WAVE #6 RUINS, DELVE & VAULT PROPS
# ==============================================================================

def build_all_24_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # -------------------------------------------------------------------------
    # A. DELVE & ROPE GEAR (10)
    # -------------------------------------------------------------------------

    # 1. dlv_belay_rope_coil (`hand: "L"`)
    m = gnat.NativePropMesh()
    # Saffron-whipped palm grip collar at (0, 0, 0) + twin brass cinch rings
    _add_swept_tube(m, [(-0.048, 0.0, 0.0), (0.048, 0.0, 0.0)], [(0.022, 0.024), (0.022, 0.024)], mat_slot=1, n_seg=16)
    for sx in (-0.036, 0.036):
        _add_ring_xz(m, (sx, 0.0, 0.0), 0.024, 0.004, mat_slot=3, n_u=18, n_v=8, tilt_z=math.pi * 0.5)
    # Four concentric oval hemp climbing-rope coils hanging below palm (y = -0.26 .. +0.01)
    for ci, dz in enumerate((-0.022, -0.007, 0.007, 0.022)):
        rx = 0.095 + (ci % 2) * 0.008
        ry = 0.132 + (ci % 2) * 0.010
        pts_c = [(rx * math.sin(2.0 * math.pi * k / 28), -0.130 + ry * math.cos(2.0 * math.pi * k / 28), dz) for k in range(29)]
        _add_swept_tube(m, pts_c, [(0.0095, 0.0095)] * 29, mat_slot=0, n_seg=10, cap_ends=False, flute_amp=0.14, flute_freq=3, twist_rad=18.0)
    # Saffron whipping bands at lower 4 o'clock & 8 o'clock positions
    for ang_w in (2.25, 4.03):
        wx, wy = 0.096 * math.sin(ang_w), -0.130 + 0.134 * math.cos(ang_w)
        _add_swept_tube(m, [(wx, wy, -0.030), (wx, wy, 0.030)], [(0.014, 0.014), (0.014, 0.014)], mat_slot=1, n_seg=12)
    # Twin cast phosphor-bronze oval carabiner rings clipped near top front
    for cx_r, cy_r, tz in ((-0.024, -0.042, 0.25), (0.028, -0.048, -0.22)):
        _add_ring_xz(m, (cx_r, cy_r, 0.036), 0.032, 0.0055, mat_slot=2, n_u=20, n_v=8, tilt_x=math.pi * 0.46, tilt_z=tz, scale_xz=(0.72, 1.18))
    props.append(_export_prop_glb(
        "dlv_belay_rope_coil",
        m,
        [dict(MAT_HEMP_ROPE), dict(MAT_SAFFRON_CLOTH), dict(MAT_BRONZE_PHOSPHOR), dict(MAT_BRASS_BURNISHED)],
        {
            "label": "Historian Delver's Saffron-Whipped Belay Rope Coil & Bronze Carabiners",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Delve & Rope Gear",
        },
    ))

    # 2. dlv_bronze_piton_hammer_set (`hand: "R"`)
    m = gnat.NativePropMesh()
    # Turned ash haft (y = -0.15 .. +0.26) with saffron cord grip & brass bolster/pommel ferrules
    _add_lathe_y(m, [
        (-0.155, 0.006), (-0.145, 0.020), (-0.115, 0.015), (0.085, 0.016),
        (0.205, 0.017), (0.255, 0.019), (0.272, 0.012),
    ], n_seg=20, mat_slot=1)
    _add_helical_cord(m, lambda t: (math.cos(t * 28.0) * 0.0175, -0.095 + 0.175 * t, math.sin(t * 28.0) * 0.0175), 34, 0.0030, mat_slot=2, n_seg=8)
    for yf in (-0.135, 0.215):
        _add_lathe_y(m, [(yf - 0.012, 0.018), (yf, 0.020), (yf + 0.012, 0.018)], n_seg=20, mat_slot=3)
    # Non-sparking phosphor-bronze hammer head: octagonal striking face (+Z) & curved rock-pick beak (-Z)
    head_pts = [
        (0.0, 0.228, -0.115),
        (0.0, 0.242, -0.062),
        (0.0, 0.245, 0.000),
        (0.0, 0.245, 0.058),
        (0.0, 0.245, 0.082),
    ]
    head_r = [(0.004, 0.006), (0.011, 0.016), (0.022, 0.024), (0.020, 0.020), (0.023, 0.023)]
    _add_swept_tube(m, head_pts, head_r, mat_slot=0, n_seg=8)
    # Bronze pommel keeper ring + 3 fanned ringed phosphor-bronze rock pitons
    _add_ring_xz(m, (0.0, -0.172, 0.0), 0.022, 0.0045, mat_slot=3, n_u=18, n_v=8, tilt_x=math.pi * 0.5)
    for pi_k, ang_p in enumerate((-0.36, 0.0, 0.36)):
        px = math.sin(ang_p) * 0.024
        pz = (pi_k - 1) * 0.012
        _add_ring_xz(m, (px, -0.196, pz), 0.013, 0.0032, mat_slot=0, n_u=14, n_v=6, tilt_x=math.pi * 0.5)
        _add_swept_tube(m, [(px, -0.206, pz), (px * 1.6, -0.295, pz)], [(0.0075, 0.0035), (0.0025, 0.0018)], mat_slot=0, n_seg=6)
    props.append(_export_prop_glb(
        "dlv_bronze_piton_hammer_set",
        m,
        [dict(MAT_BRONZE_PHOSPHOR), dict(MAT_ASH_WOOD), dict(MAT_SAFFRON_CLOTH), dict(MAT_BRASS_BURNISHED)],
        {
            "label": "Non-Sparking Phosphor-Bronze Delver Piton Hammer & 3 Rock Pitons",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Delve & Rope Gear",
        },
    ))

    # 3. dlv_knotted_abseil_line (`hand: "L"`)
    m = gnat.NativePropMesh()
    # Saffron leather palm friction sleeve at (0, 0, 0)
    _add_swept_tube(m, [(0.0, -0.045, 0.0), (0.0, 0.045, 0.0)], [(0.018, 0.022), (0.018, 0.022)], mat_slot=2, n_seg=14)
    # Cast phosphor-bronze figure-eight descender with curved belay horns above palm (y = 0.05 .. 0.16)
    _add_ring_xz(m, (0.0, 0.072, 0.008), 0.024, 0.006, mat_slot=0, n_u=20, n_v=8, tilt_x=math.pi * 0.5)
    _add_ring_xz(m, (0.0, 0.132, 0.008), 0.036, 0.007, mat_slot=0, n_u=22, n_v=8, tilt_x=math.pi * 0.5)
    for sgn in (-1.0, 1.0):
        _add_swept_tube(m, [(sgn * 0.032, 0.128, 0.008), (sgn * 0.056, 0.148, 0.016), (sgn * 0.064, 0.172, 0.024)], [(0.006, 0.006), (0.005, 0.005), (0.0035, 0.0035)], mat_slot=0, n_seg=8)
    # Hanked abseil rope loops below palm (y = -0.29 .. -0.03) + 4 barrel stopper knots
    for hz in (-0.014, 0.0, 0.014):
        hank = [(0.044 * math.sin(2.0 * math.pi * k / 24), -0.155 + 0.115 * math.cos(2.0 * math.pi * k / 24), hz) for k in range(25)]
        _add_swept_tube(m, hank, [(0.0085, 0.0085)] * 25, mat_slot=1, n_seg=8, cap_ends=False, flute_amp=0.14, flute_freq=3, twist_rad=16.0)
    for ky, kx in ((-0.085, 0.038), (-0.155, -0.042), (-0.225, 0.036), (-0.272, 0.0)):
        _add_lathe_y(m, [(ky - 0.018, 0.009), (ky, 0.017), (ky + 0.018, 0.009)], n_seg=14, mat_slot=1, offset=(kx, 0.0, 0.0), flute_amp=0.12, flute_freq=6)
    _add_lathe_y(m, [(-0.285, 0.012), (-0.265, 0.013)], n_seg=14, mat_slot=3)
    props.append(_export_prop_glb(
        "dlv_knotted_abseil_line",
        m,
        [dict(MAT_BRONZE_PHOSPHOR), dict(MAT_HEMP_ROPE), dict(MAT_SAFFRON_CLOTH), dict(MAT_BRASS_BURNISHED)],
        {
            "label": "Bronze Figure-Eight Descender Horn & Knotted Abseil Line Hank",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Delve & Rope Gear",
        },
    ))

    # 4. dlv_folding_rope_ladder_bundle (`hand: "L"`)
    m = gnat.NativePropMesh()
    # Top leather/saffron carry strap centered at (0, 0, 0) + twin bronze shaft hooks
    _add_swept_tube(m, [(-0.058, -0.025, 0.0), (-0.042, 0.014, 0.0), (0.0, 0.022, 0.0), (0.042, 0.014, 0.0), (0.058, -0.025, 0.0)], [(0.008, 0.006)] * 5, mat_slot=2, n_seg=10)
    for sx in (-0.072, 0.072):
        _add_swept_tube(m, [(sx, -0.02, 0.022), (sx, 0.038, 0.028), (sx, 0.055, 0.004), (sx, 0.036, -0.016)], [(0.0055, 0.0055)] * 4, mat_slot=3, n_seg=8)
    # Bundle of 6 turned seasoned-ash ladder rungs stacked compactly (y = -0.19 .. -0.03)
    rung_coords = [(-0.045, -0.020), (-0.045, 0.020), (-0.095, -0.022), (-0.095, 0.022), (-0.145, -0.020), (-0.145, 0.020)]
    for ry, rz in rung_coords:
        _add_swept_tube(m, [(-0.115, ry, rz), (-0.095, ry, rz), (0.095, ry, rz), (0.115, ry, rz)], [(0.010, 0.010), (0.014, 0.014), (0.014, 0.014), (0.010, 0.010)], mat_slot=0, n_seg=12)
        for sx in (-0.092, 0.092):
            _add_ring_xz(m, (sx, ry, rz), 0.0155, 0.0038, mat_slot=1, n_u=14, n_v=6, tilt_z=math.pi * 0.5)
    # Twin saffron canvas cinch straps & burnished-brass buckles wrapping the bundle
    for sx in (-0.058, 0.058):
        m.add_box((sx, -0.095, 0.0), (0.014, 0.076, 0.042), mat_slot=2)
        m.add_box((sx, -0.095, 0.044), (0.017, 0.022, 0.005), mat_slot=3)
    props.append(_export_prop_glb(
        "dlv_folding_rope_ladder_bundle",
        m,
        [dict(MAT_ASH_WOOD), dict(MAT_HEMP_ROPE), dict(MAT_SAFFRON_CLOTH), dict(MAT_BRASS_BURNISHED)],
        {
            "label": "Compact Ash-Rung & Braided-Cord Shaft Rope-Ladder Bundle",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Delve & Rope Gear",
        },
    ))

    # 5. dlv_brass_carbide_brow_lamp (`hand: "R"`)
    m = gnat.NativePropMesh()
    # Rear brass bail/hook handle centered at palm (0, 0, 0) so lamp generator sits forward at z = +0.052
    _add_swept_tube(m, [(0.0, -0.055, 0.032), (0.0, -0.048, -0.004), (0.0, 0.0, -0.008), (0.0, 0.048, -0.004), (0.0, 0.055, 0.032)], [(0.007, 0.009)] * 5, mat_slot=0, n_seg=10)
    _add_helical_cord(m, lambda t: (math.cos(t * 16.0) * 0.009, -0.036 + 0.072 * t, -0.007 + math.sin(t * 16.0) * 0.009), 20, 0.0024, mat_slot=2, n_seg=6)
    # Two-tier burnished-brass carbide generator cylinder (lower carbide cup + knurled waist + water tank)
    _add_lathe_y(m, [
        (-0.105, 0.004), (-0.102, 0.038), (-0.022, 0.038), (-0.012, 0.043),
        (0.004, 0.043), (0.012, 0.036), (0.075, 0.036), (0.088, 0.022), (0.094, 0.006),
    ], n_seg=26, mat_slot=0, offset=(0.0, 0.0, 0.052))
    # Top water-dripper T-spindle needle valve + lead base gasket
    _add_lathe_y(m, [(0.090, 0.005), (0.118, 0.005)], n_seg=12, mat_slot=0, offset=(0.0, 0.0, 0.052))
    _add_swept_tube(m, [(-0.022, 0.118, 0.052), (0.022, 0.118, 0.052)], [(0.004, 0.004), (0.004, 0.004)], mat_slot=1, n_seg=8)
    _add_lathe_y(m, [(-0.020, 0.044), (-0.008, 0.044)], n_seg=24, mat_slot=1, offset=(0.0, 0.0, 0.052))
    # Parabolic burnished-brass reflector dish projecting along +Z (z = 0.082 .. 0.135) + warm flame lens
    _add_lathe_z(m, [(0.082, 0.014), (0.094, 0.028), (0.115, 0.048), (0.132, 0.062), (0.136, 0.064), (0.122, 0.054), (0.096, 0.020)], n_seg=28, mat_slot=0, offset=(0.0, 0.038, 0.0))
    _add_lathe_z(m, [(0.094, 0.002), (0.112, 0.018), (0.124, 0.004)], n_seg=18, mat_slot=3, offset=(0.0, 0.038, 0.0))
    props.append(_export_prop_glb(
        "dlv_brass_carbide_brow_lamp",
        m,
        [
            dict(MAT_BRASS_BURNISHED),
            dict(MAT_LEAD_SHEET),
            dict(MAT_SAFFRON_CLOTH),
            {"color": "#ffdf9e", "metallic": 0.00, "roughness": 0.08, "emissive": "#ffb43b", "emissive_energy": 2.7},
        ],
        {
            "label": "Parabolic Burnished-Brass Acetylene Delve Lamp & Dripper Tank",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Delve & Rope Gear",
        },
    ))

    # 6. dlv_ochre_chalk_waymark_kit (`hand: "L"`)
    m = gnat.NativePropMesh()
    # Quilted saffron-dyed leather pouch w/ rolled sheet-lead moisture rim & brass clasp
    m.add_box((0.0, -0.038, 0.006), (0.062, 0.058, 0.028), mat_slot=0)
    m.add_box((0.0, 0.018, 0.006), (0.065, 0.010, 0.031), mat_slot=1)
    m.add_box((0.0, -0.028, 0.036), (0.016, 0.022, 0.005), mat_slot=2)
    # Three protruding ruin-waymark crayons: red-ochre (left), white-chalk (center), charcoal (right)
    for cx_k, tilt_k, m_slot in ((-0.032, -0.10, 3), (0.0, 0.0, 4), (0.032, 0.10, 5)):
        p_bot = (cx_k * 0.85, 0.012, 0.006)
        p_mid = (cx_k + tilt_k * 0.04, 0.068, 0.008)
        p_tip = (cx_k + tilt_k * 0.075, 0.108, 0.010)
        _add_swept_tube(m, [p_bot, p_mid], [(0.0105, 0.0105), (0.0105, 0.0105)], mat_slot=0, n_seg=8)
        _add_swept_tube(m, [p_mid, p_tip], [(0.0095, 0.0095), (0.0038, 0.0038)], mat_slot=m_slot, n_seg=6)
    props.append(_export_prop_glb(
        "dlv_ochre_chalk_waymark_kit",
        m,
        [
            dict(MAT_SAFFRON_CLOTH),
            dict(MAT_LEAD_SHEET),
            dict(MAT_BRASS_BURNISHED),
            {"color": "#b43822", "metallic": 0.00, "roughness": 0.78, "relief": "salamander_scute"},
            {"color": "#ebe8de", "metallic": 0.00, "roughness": 0.84, "relief": "salamander_scute"},
            {"color": "#202226", "metallic": 0.00, "roughness": 0.86, "relief": "salamander_scute"},
        ],
        {
            "label": "Saffron Leather Waymark Kit (Red-Ochre, White-Chalk & Charcoal Crayons)",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Delve & Rope Gear",
        },
    ))

    # 7. dlv_ruin_floor_sounding_probe (`hand: "R"`)
    m = gnat.NativePropMesh()
    # Seasoned ash & brass-ferruled ruin-floor trap sounding rod (y = -0.68 .. +0.76)
    _add_lathe_y(m, [
        (-0.62, 0.012), (-0.28, 0.0135), (0.0, 0.015), (0.36, 0.014), (0.68, 0.0125),
    ], n_seg=18, mat_slot=0)
    # Saffron cord palm grip wrap around (0, 0, 0)
    _add_helical_cord(m, lambda t: (math.cos(t * 30.0) * 0.0165, -0.12 + 0.24 * t, math.sin(t * 30.0) * 0.0165), 36, 0.0028, mat_slot=3, n_seg=8)
    # Graduated burnished-brass depth-ring ferrules every 0.14 m
    for yg in (-0.54, -0.40, -0.26, 0.20, 0.34, 0.48, 0.62):
        _add_lathe_y(m, [(yg - 0.008, 0.0145), (yg, 0.0168), (yg + 0.008, 0.0145)], n_seg=18, mat_slot=1)
    # Bulbous non-sparking phosphor-bronze acoustic sounding tips on lower & upper ends
    _add_lathe_y(m, [(-0.70, 0.003), (-0.675, 0.024), (-0.645, 0.026), (-0.615, 0.014)], n_seg=22, mat_slot=2)
    _add_lathe_y(m, [(0.675, 0.014), (0.715, 0.024), (0.748, 0.021), (0.772, 0.004)], n_seg=22, mat_slot=2)
    props.append(_export_prop_glb(
        "dlv_ruin_floor_sounding_probe",
        m,
        [dict(MAT_ASH_WOOD), dict(MAT_BRASS_BURNISHED), dict(MAT_BRONZE_PHOSPHOR), dict(MAT_SAFFRON_CLOTH)],
        {
            "label": "Graduated Brass-and-Ash Ruin-Floor Trap & Void Sounding Probe",
            "hand": "R",
            "kind": "staff",
            "grip": "fist",
            "blade": [0.48, 0.77],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Delve & Rope Gear",
        },
    ))

    # 8. dlv_tungang_code_shutter_lamp (`hand: "R"`)
    m = gnat.NativePropMesh()
    # Rear brass D-handle at palm (0, 0, 0) + spring-loaded telegraph shutter thumb-key on top-rear
    _add_swept_tube(m, [(0.0, -0.058, 0.036), (0.0, -0.050, -0.004), (0.0, 0.0, -0.008), (0.0, 0.050, -0.004), (0.0, 0.058, 0.036)], [(0.0075, 0.0085)] * 5, mat_slot=0, n_seg=10)
    _add_swept_tube(m, [(0.0, 0.072, 0.042), (0.0, 0.088, 0.006), (0.0, 0.078, -0.022)], [(0.005, 0.004)] * 3, mat_slot=0, n_seg=8)
    m.add_box((0.0, 0.078, -0.024), (0.012, 0.005, 0.012), mat_slot=2)
    # Cylindrical brass & dull-lead acoustic/optical lantern housing at z = +0.072
    _add_lathe_y(m, [
        (-0.115, 0.006), (-0.110, 0.048), (-0.085, 0.046), (0.075, 0.046),
        (0.095, 0.052), (0.118, 0.034), (0.142, 0.038), (0.156, 0.014), (0.160, 0.004),
    ], n_seg=24, mat_slot=1, offset=(0.0, 0.0, 0.072))
    for yb in (-0.095, 0.082):
        _add_lathe_y(m, [(yb - 0.009, 0.049), (yb, 0.052), (yb + 0.009, 0.049)], n_seg=24, mat_slot=0, offset=(0.0, 0.0, 0.072))
    # Front shutter bezel (+Z = 0.122) with 4 angled brass louvers over warm signaling lens
    _add_ring_xz(m, (0.0, 0.0, 0.120), 0.042, 0.006, mat_slot=0, n_u=22, n_v=8, tilt_x=math.pi * 0.5)
    _add_lathe_z(m, [(0.112, 0.002), (0.118, 0.038)], n_seg=20, mat_slot=3, offset=(0.0, 0.0, 0.0))
    for ly in (-0.024, -0.008, 0.008, 0.024):
        m.add_box((0.0, ly, 0.125), (0.034, 0.0035, 0.006), mat_slot=0)
    props.append(_export_prop_glb(
        "dlv_tungang_code_shutter_lamp",
        m,
        [
            dict(MAT_BRASS_BURNISHED),
            dict(MAT_LEAD_SHEET),
            dict(MAT_SAFFRON_LACQUER),
            {"color": "#ffd27d", "metallic": 0.00, "roughness": 0.08, "emissive": "#ff9e2c", "emissive_energy": 2.5},
        ],
        {
            "label": "Tungang-Code Shuttered Brass & Lead Shaft-Signaling Lantern",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Delve & Rope Gear",
        },
    ))

    # 9. dlv_ancient_override_crank_key (`hand: "R"`)
    m = gnat.NativePropMesh()
    # Salvaged dark-titanium & white-alloy manual bulkhead override T-crank (y = -0.08 .. +0.36)
    _add_lathe_y(m, [
        (-0.075, 0.008), (-0.065, 0.018), (0.085, 0.017), (0.265, 0.019),
        (0.295, 0.034), (0.365, 0.034), (0.372, 0.022),
    ], n_seg=6, mat_slot=0)
    # Saffron palm grip wrap + burnished-brass torque-index collar
    _add_helical_cord(m, lambda t: (math.cos(t * 24.0) * 0.0185, -0.055 + 0.13 * t, math.sin(t * 24.0) * 0.0185), 28, 0.0028, mat_slot=3, n_seg=8)
    _add_lathe_y(m, [(0.115, 0.022), (0.135, 0.024), (0.155, 0.022)], n_seg=20, mat_slot=2)
    # Knurled dark-titanium T-crossbar handle at y = -0.062 with brass end-knobs
    _add_swept_tube(m, [(-0.145, -0.062, 0.0), (0.145, -0.062, 0.0)], [(0.012, 0.012), (0.012, 0.012)], mat_slot=1, n_seg=12)
    for sx in (-0.148, 0.148):
        _add_swept_tube(m, [(sx - 0.008, -0.062, 0.0), (sx + 0.008, -0.062, 0.0)], [(0.016, 0.016), (0.016, 0.016)], mat_slot=2, n_seg=14)
    # Recessed dark hex socket bore at top (+0.365)
    _add_lathe_y(m, [(0.352, 0.002), (0.373, 0.021)], n_seg=6, mat_slot=1)
    props.append(_export_prop_glb(
        "dlv_ancient_override_crank_key",
        m,
        [dict(MAT_WHITE_ALLOY), dict(MAT_DARK_TITANIUM), dict(MAT_BRASS_BURNISHED), dict(MAT_SAFFRON_CLOTH)],
        {
            "label": "Salvaged Titanium-and-Brass Hex-Socket Bulkhead Override T-Crank",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Delve & Rope Gear",
        },
    ))

    # 10. dlv_diver_lead_sole_weight_belt (`hand: "L"`)
    m = gnat.NativePropMesh()
    # Hinged burnished-brass quick-release cam buckle at palm (0, 0, 0) + saffron pull-toggle
    m.add_box((0.0, 0.0, 0.0), (0.032, 0.024, 0.014), mat_slot=2)
    _add_swept_tube(m, [(0.0, 0.008, 0.016), (0.038, 0.026, 0.034)], [(0.005, 0.005), (0.008, 0.008)], mat_slot=3, n_seg=8)
    # Heavy oval tarred-canvas belt loop hanging below palm (y = -0.26 .. 0.0)
    belt_pts = [(0.088 * math.sin(2.0 * math.pi * k / 32), -0.130 + 0.130 * math.cos(2.0 * math.pi * k / 32), 0.0) for k in range(33)]
    _add_swept_tube(m, belt_pts, [(0.007, 0.026)] * 33, mat_slot=1, n_seg=10, cap_ends=False)
    # Six chamfered cast-lead diver ballast blocks riveted around the belt loop
    for ang_b in (0.75, 1.45, 2.25, 4.03, 4.83, 5.53):
        bx = 0.092 * math.sin(ang_b)
        by = -0.130 + 0.132 * math.cos(ang_b)
        m.add_box((bx, by, 0.0), (0.018, 0.026, 0.030), mat_slot=0)
        m.add_box((bx * 1.12, by, 0.0), (0.005, 0.008, 0.008), mat_slot=2)
    props.append(_export_prop_glb(
        "dlv_diver_lead_sole_weight_belt",
        m,
        [dict(MAT_LEAD_SHEET), dict(MAT_TARRED_CANVAS), dict(MAT_BRASS_BURNISHED), dict(MAT_SAFFRON_CLOTH)],
        {
            "label": "Tarred-Canvas & Cast-Lead Wreck-Diver Weight Belt w/ Brass Quick-Release",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Delve & Rope Gear",
        },
    ))

    # -------------------------------------------------------------------------
    # B. RELIC CLASSES RC-1..RC-6 & PRE-CATACLYSM SALVAGE (8)
    # -------------------------------------------------------------------------

    # 11. rel_rc1_voltaic_energy_cell (`hand: "R"`)
    m = gnat.NativePropMesh()
    # Hexagonal white-alloy pre-Cataclysm power canister (y = -0.12 .. +0.13)
    _add_lathe_y(m, [
        (-0.122, 0.006), (-0.118, 0.048), (-0.092, 0.044), (0.092, 0.044),
        (0.118, 0.048), (0.124, 0.006),
    ], n_seg=6, mat_slot=0, offset=(0.022, 0.0, 0.0))
    # Spun-copper anode/cathode end-caps & cooling fins + fold-out brass carry bail
    for yc in (-0.105, 0.105):
        _add_lathe_y(m, [(yc - 0.014, 0.050), (yc, 0.052), (yc + 0.014, 0.050)], n_seg=18, mat_slot=1, offset=(0.022, 0.0, 0.0))
    _add_ring_xz(m, (0.022, 0.138, 0.0), 0.032, 0.005, mat_slot=2, n_u=18, n_v=8, tilt_x=math.pi * 0.5)
    # Four glowing cyan charge-state indicator bars along front/side facets + saffron wax inventory dot
    for cy_b in (-0.054, -0.018, 0.018, 0.054):
        m.add_box((0.022, cy_b, 0.041), (0.020, 0.008, 0.005), mat_slot=3)
    _add_swept_tube(m, [(0.022, -0.075, -0.042), (0.022, -0.075, -0.050)], [(0.012, 0.012), (0.010, 0.010)], mat_slot=4, n_seg=14)
    props.append(_export_prop_glb(
        "rel_rc1_voltaic_energy_cell",
        m,
        [
            dict(MAT_WHITE_ALLOY),
            dict(MAT_COPPER_ANCIENT),
            dict(MAT_BRASS_BURNISHED),
            {"color": "#64f4ff", "metallic": 0.05, "roughness": 0.08, "emissive": "#2ae8ff", "emissive_energy": 2.8},
            dict(MAT_SAFFRON_WAX),
        ],
        {
            "label": "RC-1 Pre-Cataclysm Hexagonal Voltaic Energy Cell (Glowing Cyan Charge)",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Relic Classes RC-1..RC-6",
        },
    ))

    # 12. rel_rc2_etched_data_slate (`hand: "L"`)
    m = gnat.NativePropMesh()
    # Chamfered white-alloy & copper Ancient tablet chassis cradled in left palm
    m.add_box((0.0, 0.045, 0.008), (0.092, 0.125, 0.009), mat_slot=0)
    for sy in (-0.074, 0.164):
        m.add_box((0.0, sy, 0.008), (0.095, 0.010, 0.012), mat_slot=1)
    # Dark glass-ceramic screen panel (+Z = 0.0188) w/ glowing cyan micro-circuits & AUX-7 stencil
    _add_front_panel_z(m, (0.0, 0.045, 0.0188), 0.082, 0.106, mat_slot=2)
    # Corner burnished-brass clip & saffron Order wax catalog seal
    m.add_box((0.072, -0.056, 0.014), (0.022, 0.018, 0.008), mat_slot=3)
    _add_swept_tube(m, [(0.072, -0.056, 0.020), (0.072, -0.056, 0.026)], [(0.013, 0.013), (0.011, 0.011)], mat_slot=4, n_seg=16)
    props.append(_export_prop_glb(
        "rel_rc2_etched_data_slate",
        m,
        [
            dict(MAT_WHITE_ALLOY),
            dict(MAT_COPPER_ANCIENT),
            {"color": "#10171f", "metallic": 0.08, "roughness": 0.10, "painter": _paint_rc2_data_slate_band},
            dict(MAT_BRASS_BURNISHED),
            dict(MAT_SAFFRON_WAX),
        ],
        {
            "label": "RC-2 Etched Glass-Ceramic Ancient Data Slate (AUX-7 & Cyan Micro-Circuits)",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Relic Classes RC-1..RC-6",
        },
    ))

    # 13. rel_rc3_flickering_cyan_strip_shard (`hand: "R"`)
    m = gnat.NativePropMesh()
    # Sheared conduit grip wrapped in saffron cloth & lead tape (y = -0.14 .. +0.06)
    _add_lathe_y(m, [(-0.145, 0.008), (-0.135, 0.017), (0.055, 0.018), (0.072, 0.024)], n_seg=16, mat_slot=1)
    _add_helical_cord(m, lambda t: (math.cos(t * 22.0) * 0.019, -0.095 + 0.145 * t, math.sin(t * 22.0) * 0.019), 26, 0.0030, mat_slot=3, n_seg=8)
    # Extruded Ancient white-alloy luminary channel housing (y = 0.06 .. 0.44) + copper bus caps
    m.add_box((0.0, 0.255, -0.006), (0.026, 0.188, 0.014), mat_slot=0)
    for yb in (0.072, 0.255, 0.435):
        m.add_box((0.0, yb, 0.0), (0.030, 0.010, 0.020), mat_slot=2)
    # Warm-cyan glowing prism diffuser bar seated along +Z face
    m.add_box((0.0, 0.255, 0.012), (0.016, 0.170, 0.009), mat_slot=4)
    props.append(_export_prop_glb(
        "rel_rc3_flickering_cyan_strip_shard",
        m,
        [
            dict(MAT_WHITE_ALLOY),
            dict(MAT_LEAD_SHEET),
            dict(MAT_COPPER_ANCIENT),
            dict(MAT_SAFFRON_CLOTH),
            {"color": "#74f8f0", "metallic": 0.04, "roughness": 0.08, "emissive": "#3eece2", "emissive_energy": 2.6},
        ],
        {
            "label": "RC-3 Salvaged Ancient Luminary Strip Shard (Warm-Cyan Glow)",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Relic Classes RC-1..RC-6",
        },
    ))

    # 14. rel_rc4_ancient_chassis_spec_plate (`hand: "L"`)
    m = gnat.NativePropMesh()
    # Heavy sheared white-alloy bulkhead hull plate w/ dark-titanium backing & hex rivets
    m.add_box((0.0, 0.042, 0.006), (0.105, 0.118, 0.008), mat_slot=0)
    _add_front_panel_z(m, (0.0, 0.042, 0.0158), 0.096, 0.108, mat_slot=1)
    for rx in (-0.090, 0.090):
        for ry in (-0.060, -0.010, 0.042, 0.094, 0.144):
            _add_swept_tube(m, [(rx, ry, 0.014), (rx, ry, 0.021)], [(0.006, 0.006), (0.005, 0.005)], mat_slot=2, n_seg=6)
    # Burnished-brass Historian catalog tag + sculpted 3D saffron Order wax seal on lead wire
    m.add_box((0.058, -0.042, 0.019), (0.032, 0.018, 0.004), mat_slot=3)
    _add_swept_tube(m, [(-0.056, -0.042, 0.016), (-0.056, -0.042, 0.025)], [(0.019, 0.019), (0.016, 0.016)], mat_slot=4, n_seg=18)
    props.append(_export_prop_glb(
        "rel_rc4_ancient_chassis_spec_plate",
        m,
        [
            dict(MAT_WHITE_ALLOY),
            {"color": "#d8dfe6", "metallic": 0.78, "roughness": 0.30, "lib_id": "metal.ancient.white", "painter": _paint_rc4_chassis_plate_band},
            dict(MAT_DARK_TITANIUM),
            dict(MAT_BRASS_BURNISHED),
            dict(MAT_SAFFRON_WAX),
        ],
        {
            "label": "RC-4 Riveted Ancient Chassis Spec Plate (SEC-04 Stencil & Saffron Seal)",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Relic Classes RC-1..RC-6",
        },
    ))

    # 15. rel_rc5_cryo_biogel_ampoule_cradle (`hand: "R"`)
    m = gnat.NativePropMesh()
    # Rear saffron-wrapped brass side grip at palm (0, 0, 0), ampoule cradle centered at z = +0.056
    _add_swept_tube(m, [(0.0, -0.068, 0.036), (0.0, -0.055, -0.002), (0.0, 0.0, -0.006), (0.0, 0.055, -0.002), (0.0, 0.068, 0.036)], [(0.008, 0.009)] * 5, mat_slot=0, n_seg=10)
    _add_helical_cord(m, lambda t: (math.cos(t * 18.0) * 0.0095, -0.040 + 0.080 * t, -0.005 + math.sin(t * 18.0) * 0.0095), 22, 0.0024, mat_slot=2, n_seg=6)
    # Top & bottom lead-lined burnished-brass pressure caps + 4 protective brass cage ribs
    for yc in (-0.115, 0.115):
        _add_lathe_y(m, [(yc - 0.018, 0.036), (yc, 0.042), (yc + 0.018, 0.036)], n_seg=22, mat_slot=0, offset=(0.0, 0.0, 0.056))
        _add_lathe_y(m, [(yc - 0.008, 0.043), (yc + 0.008, 0.043)], n_seg=22, mat_slot=1, offset=(0.0, 0.0, 0.056))
    for i_r in range(4):
        ang_r = (0.25 + i_r * 0.5) * math.pi
        rx, rz = 0.040 * math.cos(ang_r), 0.056 + 0.040 * math.sin(ang_r)
        _add_swept_tube(m, [(rx, -0.105, rz), (rx, 0.105, rz)], [(0.0048, 0.0048), (0.0048, 0.0048)], mat_slot=0, n_seg=8)
    # Frosted quartz cryo-ampoule glowing bioluminescent emerald-cyan
    _add_lathe_y(m, [(-0.098, 0.006), (-0.092, 0.030), (0.092, 0.030), (0.098, 0.006)], n_seg=24, mat_slot=3, offset=(0.0, 0.0, 0.056))
    props.append(_export_prop_glb(
        "rel_rc5_cryo_biogel_ampoule_cradle",
        m,
        [
            dict(MAT_BRASS_BURNISHED),
            dict(MAT_LEAD_SHEET),
            dict(MAT_SAFFRON_CLOTH),
            {"color": "#58f6cf", "metallic": 0.05, "roughness": 0.12, "emissive": "#24e8b5", "emissive_energy": 2.7},
        ],
        {
            "label": "RC-5 Brass-Caged Frosted Cryo-Biogel Ampoule Cradle (Emerald-Cyan Glow)",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Relic Classes RC-1..RC-6",
        },
    ))

    # 16. rel_rc6_tainted_subcore_resonator (`hand: "R"`)
    m = gnat.NativePropMesh()
    # Insulated brass-and-saffron quarantine bail handle at palm (0, 0, 0) suspending RC-6 core below
    _add_swept_tube(m, [(-0.055, -0.048, 0.0), (-0.052, 0.016, 0.0), (0.0, 0.026, 0.0), (0.052, 0.016, 0.0), (0.055, -0.048, 0.0)], [(0.0075, 0.0075)] * 5, mat_slot=2, n_seg=10)
    _add_lathe_y(m, [(-0.068, 0.058), (-0.048, 0.060), (-0.042, 0.028)], n_seg=12, mat_slot=1)
    # Scorched dark-titanium faceted dodecahedral/polyhedral anomaly core at (0, -0.145, 0)
    _add_lathe_y(m, [
        (-0.215, 0.004), (-0.195, 0.052), (-0.145, 0.068), (-0.095, 0.052), (-0.075, 0.004),
    ], n_seg=5, mat_slot=0)
    # Eerie violet-magenta emissive taint fissures bursting through core seams
    _add_ring_xz(m, (0.0, -0.145, 0.0), 0.065, 0.0065, mat_slot=4, n_u=15, n_v=6, tilt_x=0.42, tilt_z=-0.35)
    _add_ring_xz(m, (0.0, -0.145, 0.0), 0.064, 0.0060, mat_slot=4, n_u=15, n_v=6, tilt_x=-0.58, tilt_z=0.48)
    # Three intersecting dull-grey lead-wire quarantine cage rings + saffron Order wax seal
    for tx, tz in ((0.0, 0.0), (math.pi * 0.5, 0.0), (math.pi * 0.5, math.pi * 0.5)):
        _add_ring_xz(m, (0.0, -0.145, 0.0), 0.082, 0.0055, mat_slot=1, n_u=22, n_v=8, tilt_x=tx, tilt_z=tz)
    _add_swept_tube(m, [(0.0, -0.145, 0.078), (0.0, -0.145, 0.090)], [(0.018, 0.018), (0.015, 0.015)], mat_slot=3, n_seg=16)
    props.append(_export_prop_glb(
        "rel_rc6_tainted_subcore_resonator",
        m,
        [
            {"color": "#23262e", "metallic": 0.85, "roughness": 0.42, "relief": "salamander_scute", "lib_id": "metal.scorched"},
            dict(MAT_LEAD_SHEET),
            dict(MAT_BRASS_BURNISHED),
            dict(MAT_SAFFRON_WAX),
            {"color": "#ee48ff", "metallic": 0.06, "roughness": 0.08, "emissive": "#d826f2", "emissive_energy": 2.9},
        ],
        {
            "label": "RC-6 Tainted Subcore Resonator in Lead-Wire Quarantine Cage (Violet-Magenta Fissures)",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Relic Classes RC-1..RC-6",
        },
    ))

    # 17. rel_salvaged_servo_actuator (`hand: "R"`)
    m = gnat.NativePropMesh()
    # Precision pre-Cataclysm harmonic-drive alloy joint housing (y = -0.14 .. +0.08)
    _add_lathe_y(m, [
        (-0.145, 0.008), (-0.138, 0.036), (-0.095, 0.042), (-0.025, 0.038),
        (0.045, 0.038), (0.075, 0.044), (0.088, 0.024),
    ], n_seg=24, mat_slot=0)
    # Copper stator collar & brass indexing flange
    _add_lathe_y(m, [(-0.082, 0.044), (-0.045, 0.044)], n_seg=24, mat_slot=2)
    _add_lathe_y(m, [(0.065, 0.046), (0.080, 0.046)], n_seg=24, mat_slot=3)
    # Extending precision dark-titanium ball-screw spindle (y = 0.08 .. 0.25) + rod-end spherical eye
    _add_lathe_y(m, [(0.082, 0.014), (0.245, 0.014), (0.255, 0.010)], n_seg=18, mat_slot=1)
    _add_helical_cord(m, lambda t: (math.cos(t * 42.0) * 0.0155, 0.092 + 0.145 * t, math.sin(t * 42.0) * 0.0155), 48, 0.0022, mat_slot=0, n_seg=6)
    _add_ring_xz(m, (0.0, 0.275, 0.0), 0.022, 0.007, mat_slot=0, n_u=20, n_v=8, tilt_x=math.pi * 0.5)
    # Saffron Historian inventory ribbon tied below clevis
    _add_lathe_y(m, [(-0.015, 0.040), (0.015, 0.040)], n_seg=20, mat_slot=4)
    props.append(_export_prop_glb(
        "rel_salvaged_servo_actuator",
        m,
        [dict(MAT_WHITE_ALLOY), dict(MAT_DARK_TITANIUM), dict(MAT_COPPER_ANCIENT), dict(MAT_BRASS_BURNISHED), dict(MAT_SAFFRON_CLOTH)],
        {
            "label": "Salvaged Pre-Cataclysm Harmonic-Drive Servo Actuator & Ball-Screw",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Relic Classes RC-1..RC-6",
        },
    ))

    # 18. rel_procrastinator_chrono_coil (`hand: "R"`)
    m = gnat.NativePropMesh()
    # Lead-shielded & saffron-wrapped burnished-brass stem handle (y = -0.12 .. +0.04)
    _add_lathe_y(m, [(-0.125, 0.006), (-0.115, 0.018), (0.025, 0.017), (0.042, 0.028), (0.052, 0.016)], n_seg=20, mat_slot=1)
    _add_helical_cord(m, lambda t: (math.cos(t * 24.0) * 0.0185, -0.085 + 0.105 * t, math.sin(t * 24.0) * 0.0185), 26, 0.0028, mat_slot=3, n_seg=8)
    _add_lathe_y(m, [(-0.115, 0.020), (-0.095, 0.020)], n_seg=20, mat_slot=2)
    # Nested copper & brass toroidal Procrastinator chrono-coils at y = 0.135
    _add_ring_xz(m, (0.0, 0.135, 0.0), 0.072, 0.011, mat_slot=0, n_u=28, n_v=10, tilt_x=math.pi * 0.5)
    _add_helical_cord(
        m,
        lambda t: (
            (0.072 + 0.0125 * math.cos(t * 24.0 * 2.0 * math.pi)) * math.cos(t * 2.0 * math.pi),
            0.135 + (0.072 + 0.0125 * math.cos(t * 24.0 * 2.0 * math.pi)) * math.sin(t * 2.0 * math.pi),
            0.0125 * math.sin(t * 24.0 * 2.0 * math.pi),
        ),
        96,
        0.0022,
        mat_slot=1,
        n_seg=6,
    )
    _add_ring_xz(m, (0.0, 0.135, 0.0), 0.046, 0.0065, mat_slot=1, n_u=24, n_v=8, tilt_x=0.65, tilt_z=0.52)
    # Central suspended luminous quartz stasis octahedron
    _add_lathe_y(m, [(0.105, 0.002), (0.135, 0.022), (0.165, 0.002)], n_seg=6, mat_slot=4)
    props.append(_export_prop_glb(
        "rel_procrastinator_chrono_coil",
        m,
        [
            dict(MAT_COPPER_ANCIENT),
            dict(MAT_BRASS_BURNISHED),
            dict(MAT_LEAD_SHEET),
            dict(MAT_SAFFRON_CLOTH),
            {"color": "#9ef8ff", "metallic": 0.10, "roughness": 0.08, "emissive": "#62e2f8", "emissive_energy": 2.3},
        ],
        {
            "label": "Procrastinator Vault Nested Copper-and-Quartz Stasis Chrono-Coil",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Relic Classes RC-1..RC-6",
        },
    ))

    # -------------------------------------------------------------------------
    # C. ORDER OF HISTORIANS SAFFRON-LEAD-BRASS CONTAINMENT SET & RATIONS (6)
    # -------------------------------------------------------------------------

    # 19. hist_saffron_keepwell_satchel (`hand: "L"`)
    m = gnat.NativePropMesh()
    # Top saffron/brass grab bail at palm (0, 0, 0)
    _add_swept_tube(m, [(-0.062, -0.024, 0.0), (-0.056, 0.016, 0.0), (0.0, 0.024, 0.0), (0.056, 0.016, 0.0), (0.062, -0.024, 0.0)], [(0.0085, 0.0065)] * 5, mat_slot=0, n_seg=10)
    # Quilted saffron canvas satchel body (y = -0.22 .. -0.025) + dull sheet-lead radiation collar
    m.add_box((0.0, -0.125, 0.0), (0.118, 0.092, 0.052), mat_slot=0)
    m.add_box((0.0, -0.042, 0.0), (0.122, 0.016, 0.056), mat_slot=1)
    m.add_box((0.0, -0.072, 0.008), (0.120, 0.042, 0.054), mat_slot=0)
    # Twin burnished-brass strap clasps & central embossed Order geometric seal medallion (0% English)
    for sx in (-0.064, 0.064):
        m.add_box((sx, -0.112, 0.055), (0.014, 0.068, 0.006), mat_slot=2)
        m.add_box((sx, -0.148, 0.059), (0.018, 0.016, 0.006), mat_slot=2)
    _add_swept_tube(m, [(0.0, -0.095, 0.055), (0.0, -0.095, 0.065)], [(0.024, 0.024), (0.020, 0.020)], mat_slot=2, n_seg=18)
    _add_swept_tube(m, [(0.0, -0.095, 0.064), (0.0, -0.095, 0.069)], [(0.012, 0.012), (0.010, 0.010)], mat_slot=1, n_seg=6)
    props.append(_export_prop_glb(
        "hist_saffron_keepwell_satchel",
        m,
        [dict(MAT_SAFFRON_CLOTH), dict(MAT_LEAD_SHEET), dict(MAT_BRASS_BURNISHED)],
        {
            "label": "Order of Historians Saffron Keepwell Satchel w/ Sheet-Lead Collar & Brass Clasps",
            "hand": "L",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Order Containment & Provisions",
        },
    ))

    # 20. hist_scp_containment_register_board (`hand: "L"`)
    m = gnat.NativePropMesh()
    # Saffron-lacquered vault manifest board w/ 4 burnished-brass corners & top spring clamp
    m.add_box((0.0, 0.048, 0.006), (0.105, 0.142, 0.007), mat_slot=0)
    for cx_c in (-0.092, 0.092):
        for cy_c in (-0.082, 0.178):
            m.add_box((cx_c, cy_c, 0.006), (0.016, 0.016, 0.0095), mat_slot=1)
    m.add_box((0.0, 0.180, 0.014), (0.056, 0.014, 0.010), mat_slot=1)
    # 0%-English containment folio w/ three-dot seen/said/inferred margin glyphs (+Z = 0.0145)
    _add_front_panel_z(m, (0.0, 0.042, 0.0145), 0.088, 0.118, mat_slot=3)
    # Sculpted 3D 3-tier brass/lead seen/said/inferred margin studs along left edge + bottom lead seal
    for tier_y in (0.115, 0.045, -0.025):
        for dy_s in (-0.010, 0.0, 0.010):
            _add_swept_tube(m, [(-0.096, tier_y + dy_s, 0.012), (-0.096, tier_y + dy_s, 0.019)], [(0.004, 0.004), (0.003, 0.003)], mat_slot=1, n_seg=8)
    _add_swept_tube(m, [(0.055, -0.094, 0.008), (0.055, -0.126, 0.012)], [(0.003, 0.003), (0.003, 0.003)], mat_slot=0, n_seg=6)
    _add_swept_tube(m, [(0.055, -0.128, 0.008), (0.055, -0.128, 0.018)], [(0.018, 0.018), (0.016, 0.016)], mat_slot=2, n_seg=16)
    props.append(_export_prop_glb(
        "hist_scp_containment_register_board",
        m,
        [
            dict(MAT_SAFFRON_LACQUER),
            dict(MAT_BRASS_BURNISHED),
            dict(MAT_LEAD_SHEET),
            {"color": "#ede3c8", "metallic": 0.00, "roughness": 0.68, "lib_id": "paper.parchment", "painter": _paint_historian_register_folio_band},
        ],
        {
            "label": "Order of Historians Saffron-Lacquered Containment Register Board (Seen/Said/Inferred Studs)",
            "hand": "L",
            "kind": "tool",
            "grip": "wide",
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Order Containment & Provisions",
        },
    ))

    # 21. hist_saffron_lead_seal_stamp (`hand: "R"`)
    m = gnat.NativePropMesh()
    # Baluster-turned saffron-lacquered & burnished-brass handle (y = -0.015 .. +0.140)
    _add_lathe_y(m, [
        (-0.012, 0.028), (0.004, 0.022), (0.042, 0.015), (0.088, 0.019),
        (0.118, 0.026), (0.136, 0.018), (0.144, 0.005),
    ], n_seg=24, mat_slot=0)
    for yb, rb in ((0.002, 0.029), (0.095, 0.021), (0.134, 0.020)):
        _add_lathe_y(m, [(yb - 0.006, rb * 0.96), (yb, rb), (yb + 0.006, rb * 0.96)], n_seg=24, mat_slot=1)
    # Heavy cast-lead & brass quarantine matrix die plinth at bottom (y = -0.052 .. -0.012)
    _add_lathe_y(m, [(-0.038, 0.038), (-0.014, 0.038), (-0.010, 0.032)], n_seg=24, mat_slot=1)
    _add_lathe_y(m, [(-0.052, 0.035), (-0.038, 0.037)], n_seg=6, mat_slot=2)
    # Braided saffron silk wrist-cord loop at pommel
    _add_ring_xz(m, (0.0, 0.158, 0.0), 0.020, 0.0038, mat_slot=3, n_u=20, n_v=8, tilt_x=math.pi * 0.5)
    props.append(_export_prop_glb(
        "hist_saffron_lead_seal_stamp",
        m,
        [dict(MAT_SAFFRON_LACQUER), dict(MAT_BRASS_BURNISHED), dict(MAT_LEAD_SHEET), dict(MAT_SAFFRON_CLOTH)],
        {
            "label": "Turned Brass-and-Lead Quarantine Seal Stamp w/ Saffron Wrist-Cord",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Order Containment & Provisions",
        },
    ))

    # 22. hist_lead_lined_rc6_casket (`hand: "R"`)
    m = gnat.NativePropMesh()
    # Heavy arched burnished-brass carry bail centered at palm (0, 0, 0)
    _add_swept_tube(m, [(-0.068, -0.020, 0.0), (-0.064, 0.018, 0.0), (0.0, 0.028, 0.0), (0.064, 0.018, 0.0), (0.068, -0.020, 0.0)], [(0.0085, 0.0085)] * 5, mat_slot=1, n_seg=12)
    # Thick dull-grey cast-lead RC-6 containment casket & stepped radiation-baffle lid (y = -0.195 .. -0.020)
    m.add_box((0.0, -0.118, 0.0), (0.122, 0.074, 0.084), mat_slot=0)
    m.add_box((0.0, -0.034, 0.0), (0.126, 0.016, 0.088), mat_slot=0)
    # Burnished-brass rib straps & double padlock hasps
    for sx in (-0.088, 0.088):
        m.add_box((sx, -0.110, 0.0), (0.013, 0.086, 0.091), mat_slot=1)
        m.add_box((sx, -0.056, 0.092), (0.014, 0.032, 0.006), mat_slot=1)
    # Wide central saffron quarantine band & embossed saffron wax seal
    m.add_box((0.0, -0.110, 0.0), (0.032, 0.088, 0.090), mat_slot=2)
    _add_swept_tube(m, [(0.0, -0.105, 0.089), (0.0, -0.105, 0.099)], [(0.024, 0.024), (0.020, 0.020)], mat_slot=3, n_seg=18)
    props.append(_export_prop_glb(
        "hist_lead_lined_rc6_casket",
        m,
        [dict(MAT_LEAD_SHEET), dict(MAT_BRASS_BURNISHED), dict(MAT_SAFFRON_CLOTH), dict(MAT_SAFFRON_WAX)],
        {
            "label": "Thick Cast-Lead & Brass-Hasped RC-6 Containment Casket w/ Saffron Band",
            "hand": "R",
            "kind": "tool",
            "grip": "fist",
            "upright": [0, 1, 0],
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Order Containment & Provisions",
        },
    ))

    # 23. Bite_DelverHardtackPemmicanBar (`hand: "R"`, `Bite_0..2`)
    m = gnat.NativePropMesh()
    # Peeled-back saffron-dyed waxed parchment wrapper & brass foil crimp base held in palm
    m.add_box((0.0, -0.010, -0.012), (0.038, 0.006, 0.046), mat_slot=0)
    m.add_box((-0.038, 0.006, -0.014), (0.004, 0.016, 0.044), mat_slot=0)
    m.add_box((0.038, 0.006, -0.014), (0.004, 0.016, 0.044), mat_slot=0)
    m.add_box((0.0, 0.006, -0.056), (0.040, 0.016, 0.006), mat_slot=1)

    bite_stages = []
    for st_i, (st_nm, zc) in enumerate([
        ("Bite_0", 0.038),
        ("Bite_1", 0.006),
        ("Bite_2", -0.026),
    ]):
        bm = gnat.NativePropMesh()
        bm.add_box((0.0, 0.010, zc), (0.032, 0.015, 0.0145), mat_slot=2)
        bm.add_box((0.0, 0.026, zc), (0.029, 0.0035, 0.013), mat_slot=3)
        bite_stages.append((st_nm, bm, (0.0, 0.0, 0.0), {"stage": st_i, "edible": "food"}))

    props.append(_export_prop_glb(
        "Bite_DelverHardtackPemmicanBar",
        m,
        [
            {"color": "#e2a238", "metallic": 0.00, "roughness": 0.42, "relief": "pleated_hakama", "lib_id": "paper.parchment"},
            dict(MAT_BRASS_BURNISHED),
            {"color": "#522318", "metallic": 0.00, "roughness": 0.72, "relief": "salamander_scute"},
            {"color": "#d6a44c", "metallic": 0.00, "roughness": 0.56, "relief": "salamander_scute"},
        ],
        {
            "label": "Waxed-Paper Delver's Pressed Pemmican & Honey-Oat Hardtack Bar",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "point": [0.026, 0.012, 0.044],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Order Containment & Provisions",
        },
        stage_nodes=bite_stages,
        marker_nodes=[("Bite_Pos", (0.026, 0.012, 0.044), {"socket": "Bite_Pos"})],
    ))

    # 24. Sip_HistorianSaffronThermosFlask (`hand: "R"`, `Sip_0..2`)
    m = gnat.NativePropMesh()
    fx = 0.022
    # Double-walled saffron-lacquered vacuum expedition flask (y = -0.105 .. +0.118)
    _add_lathe_y(m, [
        (-0.105, 0.004), (-0.100, 0.038), (-0.075, 0.039), (0.052, 0.039),
        (0.078, 0.026), (0.114, 0.023), (0.118, 0.020), (0.080, 0.019), (0.048, 0.022),
    ], n_seg=28, mat_slot=0, offset=(fx, 0.0, 0.0))
    # Burnished-brass bumper cup, mid strap collar & threaded lip + dull-lead vacuum shoulder ring
    for yb, rb in ((-0.092, 0.0405), (0.0, 0.0405), (0.110, 0.0245)):
        _add_lathe_y(m, [(yb - 0.008, rb * 0.98), (yb, rb), (yb + 0.008, rb * 0.98)], n_seg=26, mat_slot=1, offset=(fx, 0.0, 0.0))
    _add_lathe_y(m, [(0.056, 0.036), (0.074, 0.029)], n_seg=26, mat_slot=2, offset=(fx, 0.0, 0.0))
    _add_helical_cord(m, lambda t: (fx + math.cos(t * 16.0) * 0.041, -0.045 + 0.085 * t, math.sin(t * 16.0) * 0.041), 22, 0.0026, mat_slot=0, n_seg=6)

    sip_stages = []
    for si_k, (snm, sy_l, sr_l) in enumerate([
        ("Sip_0", 0.104, 0.0190),
        ("Sip_1", 0.078, 0.0185),
        ("Sip_2", 0.052, 0.0180),
    ]):
        sm_w = gnat.NativePropMesh()
        _add_lathe_y(sm_w, [(-0.002, 0.002), (0.0, sr_l), (0.002, 0.002)], n_seg=22, mat_slot=3)
        sip_stages.append((snm, sm_w, (fx, sy_l, 0.0), {"stage": si_k, "edible": "drink"}))

    props.append(_export_prop_glb(
        "Sip_HistorianSaffronThermosFlask",
        m,
        [
            dict(MAT_SAFFRON_LACQUER),
            dict(MAT_BRASS_BURNISHED),
            dict(MAT_LEAD_SHEET),
            {"color": "#c87a22", "metallic": 0.04, "roughness": 0.08, "relief": ""},
        ],
        {
            "label": "Saffron-Lacquered & Brass-Banded Double-Walled Expedition Thermos Flask",
            "hand": "R",
            "kind": "tool",
            "grip": "wide",
            "upright": [0, 1, 0],
            "point": [0.041, 0.118, -0.015],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "historians",
            "culture_label": "Order of Historians",
            "subset": "Order Containment & Provisions",
        },
        stage_nodes=sip_stages,
        marker_nodes=[("Sip_Pos", (0.041, 0.118, -0.015), {"socket": "Sip_Pos"})],
    ))

    return props


def main() -> None:
    t0 = time.perf_counter()
    print("=== Building 24 Wave #6 1K PBR Props, Relics & Vault Gear (Order of Historians / Ruins & Delve) ===")
    props = build_all_24_props()
    built_ids = [p["id"] for p in props]
    assert built_ids == EXPECTED_24_PROPS, f"Mismatch: {built_ids} != {EXPECTED_24_PROPS}"

    total_bytes = 0
    for idx, rec in enumerate(props, 1):
        glb_path = OUT_PROPS_DIR / f"{rec['id']}.glb"
        assert glb_path.is_file() and glb_path.stat().st_size > 1024, f"Missing/empty GLB: {glb_path}"
        assert_glb_100pct_pbr(glb_path)
        sz = glb_path.stat().st_size
        total_bytes += sz
        print(f"  [{idx:2d}/24] {rec['id'] + '.glb':<44} | {sz / 1024.0:6.1f} KB | 100% 1K PBR OK")

    elapsed = time.perf_counter() - t0
    manifest = {
        "compiler_version": 2,
        "culture": "historians",
        "module": "ruins_delve_props",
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
    print(f"[OK] Built 24/24 props ({manifest['total_glb_mb']} MB) in {elapsed:.2f}s -> {MANIFEST_OUT}")


if __name__ == "__main__":
    main()
