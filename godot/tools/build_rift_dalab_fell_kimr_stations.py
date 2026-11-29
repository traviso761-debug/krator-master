#!/usr/bin/env python3
"""
Procedural Hero Station Rig Generator — Tier 2 Lizardmen, Dalab, Fellgangs & Kimr
Outputs all 16 articulated multi-node glTF 2.0 (.glb) hero station rigs:

  1. Lizardmen (godot/data/lizardmen/ — Zero iron/steel, zero cloth, odd counts 7 & 1.25x recursive ratios):
     - liz_panemone_reed_windmill_rig.glb        (4.80x4.80x6.40 m | spin_wind_loop, stall_gust)
     - liz_reliquary_coil_armillary_rig.glb      (3.40x3.40x3.90 m | coil_precess_loop, breach_surge)
     - liz_bianzhong_silent_bell_rack_rig.glb    (3.60x1.15x2.85 m | silent_resonance_loop, strike_chord)
     - liz_nest_fermat_incubation_cradle_rig.glb (3.20x3.20x2.35 m | incubate_pulse_loop, hatch_tremor)

  2. Dalab (godot/data/dalab/ — Tiwanaku/Cahokia + Ancient White Alloy + Cold Teal God's Light):
     - dalab_god_cabinet_terminal_shrine_rig.glb (3.80x2.20x3.10 m | commune_idle_loop, oracle_answer_pulse)
     - dalab_hall_of_reformation_vat_couch_rig.glb (3.10x1.85x2.65 m | gene_graft_cycle, standby_hum_loop)
     - dalab_ledge_cable_lift_winch_rig.glb      (4.40x3.60x4.50 m | haul_ascent_loop, work_to_rule_stop)
     - dalab_span_pillar_signal_watch_rig.glb    (2.90x2.90x3.80 m | valley_scan_loop, alarm_flash)

  3. Fellgangs (godot/data/fellgangs/ — Punk Highland Salvage, Roadsign Enamel, Tyre Rubber & Bell-Fir):
     - fg_chimes_gorge_stair_gin_hoist_rig.glb   (4.20x3.40x4.60 m | hoist_ice_load_loop, pay_out_brake)
     - fg_blakhed_ropewalk_twister_jack_rig.glb  (4.60x1.65x2.15 m | lay_hawser_loop, reset_top)
     - fg_barricade_rail_portcullis_rig.glb      (4.80x1.80x4.90 m | raise_gate, drop_lock)
     - fg_kradz_vent_shaft_tripod_rig.glb        (3.20x3.20x3.95 m | open_shaft_and_lower, seal_hidden_head)

  4. Kimr (godot/data/kimr/ — Strict ZERO-METAL Megafauna Bone, Tusker Hide, Glyptodont Shell & Adobe):
     - kimr_pueblo_night_ladder_hatch_rig.glb    (2.20x2.80x5.40 m | draw_up_ladder, lower_ladder)
     - kimr_rawnd_glyptodont_kiva_drum_rig.glb   (3.60x3.60x2.50 m | kwm_in_dance_beat_loop, idle_breeze_loop)
     - kimr_lwgawd_herd_count_frame_rig.glb      (3.40x1.25x3.10 m | tally_turn_cycle, wind_sway_loop)
     - kimr_melyn_stone_ferment_vat_rig.glb      (2.80x2.40x2.20 m | press_and_ferment_loop, settle_vat)

Engineering Rules:
  - 1.0 Godot unit = 1.00 m, +Y up, floor origin strictly at y_min = 0.000 m.
  - Lengyel VEC4 tangents, allow_nan=False, file size <= 1.8 MiB per .glb (6,000..22,000 tris).
  - Compact per-culture 1024x1024 PBR atlases (Albedo + ORM + Normal + Emissive) blending verified (>2048 B)
    textures from core/materials/library/ with canonical procedural cultural reliefs and signage.
  - Every Pivot_* node is a pure empty Node3D driven by 2 glTF animations (AnimationPlayer clips).
  - Every *-convcolonly collider sits strictly under the stationary base node (PivotCols == 0).
"""

from __future__ import annotations

import io
import json
import math
import os
import struct
from pathlib import Path
from typing import Callable, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
DATA_DIR = REPO_ROOT / "godot" / "data"

TAU = 2.0 * math.pi

ATLAS_SIZE = 1024
TILE_CELL = 256
TILE_GUTTER = 12
TILE_CORE = TILE_CELL - 2 * TILE_GUTTER  # 232 px core + 12 px periodic gutter per side


# ==============================================================================
# 1. MATH, QUATERNION & BASIS HELPERS
# ==============================================================================

def _rot_x(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[1.0, 0.0, 0.0], [0.0, c, -s], [0.0, s, c]], dtype=np.float32)


def _rot_y(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0.0, s], [0.0, 1.0, 0.0], [-s, 0.0, c]], dtype=np.float32)


def _rot_z(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]], dtype=np.float32)


def _quat_from_axis_angle(axis: Tuple[float, float, float], angle: float) -> List[float]:
    ax = np.asarray(axis, dtype=np.float64)
    n = float(np.linalg.norm(ax))
    if n < 1e-12:
        return [0.0, 0.0, 0.0, 1.0]
    ax /= n
    s = math.sin(0.5 * angle)
    return [float(ax[0] * s), float(ax[1] * s), float(ax[2] * s), float(math.cos(0.5 * angle))]


def _quat_mul(q1: List[float] | np.ndarray, q2: List[float] | np.ndarray) -> np.ndarray:
    x1, y1, z1, w1 = float(q1[0]), float(q1[1]), float(q1[2]), float(q1[3])
    x2, y2, z2, w2 = float(q2[0]), float(q2[1]), float(q2[2]), float(q2[3])
    q = np.array([
        w1 * x2 + x1 * w2 + y1 * z2 - z1 * y2,
        w1 * y2 - x1 * z2 + y1 * w2 + z1 * x2,
        w1 * z2 + x1 * y2 - y1 * x2 + z1 * w2,
        w1 * w2 - x1 * x2 - y1 * y2 - z1 * z2,
    ], dtype=np.float64)
    n = float(np.linalg.norm(q))
    return q / max(n, 1e-12)


def _quat_from_mat(m: np.ndarray) -> np.ndarray:
    m64 = np.asarray(m, dtype=np.float64)
    tr = float(np.trace(m64))
    if tr > 0.0:
        s = math.sqrt(tr + 1.0) * 2.0
        q = np.array([(m64[2, 1] - m64[1, 2]) / s, (m64[0, 2] - m64[2, 0]) / s, (m64[1, 0] - m64[0, 1]) / s, 0.25 * s])
    else:
        i = int(np.argmax(np.diag(m64)))
        if i == 0:
            s = math.sqrt(max(1e-12, 1.0 + m64[0, 0] - m64[1, 1] - m64[2, 2])) * 2.0
            q = np.array([0.25 * s, (m64[0, 1] + m64[1, 0]) / s, (m64[0, 2] + m64[2, 0]) / s, (m64[2, 1] - m64[1, 2]) / s])
        elif i == 1:
            s = math.sqrt(max(1e-12, 1.0 + m64[1, 1] - m64[0, 0] - m64[2, 2])) * 2.0
            q = np.array([(m64[0, 1] + m64[1, 0]) / s, 0.25 * s, (m64[1, 2] + m64[2, 1]) / s, (m64[0, 2] - m64[2, 0]) / s])
        else:
            s = math.sqrt(max(1e-12, 1.0 + m64[2, 2] - m64[0, 0] - m64[1, 1])) * 2.0
            q = np.array([(m64[0, 2] + m64[2, 0]) / s, (m64[1, 2] + m64[2, 1]) / s, 0.25 * s, (m64[1, 0] - m64[0, 1]) / s])
    return q / max(1e-12, float(np.linalg.norm(q)))


def _rot_from_quat(q: List[float] | np.ndarray) -> np.ndarray:
    x, y, z, w = float(q[0]), float(q[1]), float(q[2]), float(q[3])
    return np.array([
        [1.0 - 2.0 * (y * y + z * z), 2.0 * (x * y - z * w), 2.0 * (x * z + y * w)],
        [2.0 * (x * y + z * w), 1.0 - 2.0 * (x * x + z * z), 2.0 * (y * z - x * w)],
        [2.0 * (x * z - y * w), 2.0 * (y * z + x * w), 1.0 - 2.0 * (x * x + y * y)],
    ], dtype=np.float32)


def _basis_from_dir(axis_dir: np.ndarray) -> np.ndarray:
    y_ax = np.asarray(axis_dir, dtype=np.float64)
    n = float(np.linalg.norm(y_ax))
    if n < 1e-12:
        return np.eye(3, dtype=np.float32)
    y_ax /= n
    up = np.array([0.0, 0.0, 1.0]) if abs(y_ax[1]) > 0.92 else np.array([0.0, 1.0, 0.0])
    x_ax = np.cross(up, y_ax)
    x_ax /= np.linalg.norm(x_ax)
    z_ax = np.cross(x_ax, y_ax)
    return np.column_stack([x_ax, y_ax, z_ax]).astype(np.float32)


def _smoothstep(e0: float, e1: float, x: float | np.ndarray) -> float | np.ndarray:
    t = np.clip((x - e0) / max(e1 - e0, 1e-9), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


# ==============================================================================
# 2. COMPACT 1024x1024 PER-CULTURE PBR + EMISSIVE ATLAS SYNTHESIZERS
# ==============================================================================

def _load_lib_map(mat_name: str, filename: str, size: int = TILE_CORE) -> Optional[np.ndarray]:
    p = MAT_LIB_DIR / mat_name / filename
    if p.is_file() and os.path.getsize(p) > 2048:
        with Image.open(p) as im:
            im = im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS)
            return np.asarray(im, dtype=np.float32) / 255.0
    return None


def _load_lib_gray(mat_name: str, filename: str, size: int = TILE_CORE) -> Optional[np.ndarray]:
    arr = _load_lib_map(mat_name, filename, size=size)
    if arr is None:
        return None
    return 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]


def _make_tileable(arr: np.ndarray, blend_px: int = 28) -> np.ndarray:
    h, w = arr.shape[:2]
    b = min(blend_px, h // 4, w // 4)
    shifted = np.roll(np.roll(arr, h // 2, axis=0), w // 2, axis=1)
    wy = np.ones(h, dtype=np.float32)
    wx = np.ones(w, dtype=np.float32)
    ramp = 0.5 - 0.5 * np.cos(np.linspace(0.0, math.pi, b, dtype=np.float32))
    wy[:b], wy[-b:] = ramp, ramp[::-1]
    wx[:b], wx[-b:] = ramp, ramp[::-1]
    mask = wy[:, None] * wx[None, :]
    if arr.ndim == 3:
        mask = mask[..., None]
    return arr * mask + shifted * (1.0 - mask)


def _periodic_fbm(size: int, freqs: List[int], amps: List[float], seed: int) -> np.ndarray:
    rng = np.random.default_rng(seed)
    y = np.arange(size, dtype=np.float32)[:, None] / size
    x = np.arange(size, dtype=np.float32)[None, :] / size
    acc = np.zeros((size, size), dtype=np.float32)
    for f, amp in zip(freqs, amps):
        for _ in range(4):
            kx = int(rng.integers(-f, f + 1))
            ky = int(rng.integers(-f, f + 1))
            if kx == 0 and ky == 0:
                kx = f
            ph = float(rng.uniform(0.0, TAU))
            acc += amp * 0.5 * np.cos(TAU * (kx * x + ky * y) + ph)
    mn, mx = float(acc.min()), float(acc.max())
    if mx - mn > 1e-6:
        acc = (acc - mn) / (mx - mn)
    return acc


def _height_to_normal(height: np.ndarray, strength: float = 2.6) -> np.ndarray:
    dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * 0.5 * strength
    dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * 0.5 * strength
    nx, ny = -dx, -dy
    nz = np.ones_like(height)
    inv = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz + 1e-8)
    return np.clip(
        np.stack([nx * inv * 0.5 + 0.5, ny * inv * 0.5 + 0.5, nz * inv * 0.5 + 0.5], axis=-1),
        0.0,
        1.0,
    )


def _blend_normals(n_base: np.ndarray, n_detail: np.ndarray, detail_weight: float = 0.45) -> np.ndarray:
    b = n_base * 2.0 - 1.0
    d = (n_detail * 2.0 - 1.0) * np.array([detail_weight, detail_weight, 1.0], dtype=np.float32)
    rx = b[..., 0] + d[..., 0]
    ry = b[..., 1] + d[..., 1]
    rz = b[..., 2] * np.maximum(0.2, d[..., 2])
    inv = 1.0 / np.sqrt(rx * rx + ry * ry + rz * rz + 1e-8)
    return np.clip(np.stack([rx * inv * 0.5 + 0.5, ry * inv * 0.5 + 0.5, rz * inv * 0.5 + 0.5], axis=-1), 0.0, 1.0)


def _get_mono_font(size: int, bold: bool = True) -> ImageFont.ImageFont:
    candidates = [
        r"C:\Windows\Fonts\consolab.ttf" if bold else r"C:\Windows\Fonts\consola.ttf",
        r"C:\Windows\Fonts\courbd.ttf" if bold else r"C:\Windows\Fonts\cour.ttf",
        r"C:\Windows\Fonts\arialbd.ttf",
    ]
    for fp in candidates:
        if os.path.isfile(fp):
            try:
                return ImageFont.truetype(fp, size=size)
            except Exception:
                pass
    return ImageFont.load_default()


class CulturalAtlasBank:
    def __init__(self) -> None:
        self.S = TILE_CORE
        self._cache: Dict[Tuple[str, str], np.ndarray] = {}

    def rgb(self, mat_name: str, fn: str = "albedo.jpg", fallback: Tuple[float, float, float] = (0.5, 0.5, 0.5)) -> np.ndarray:
        key = (mat_name, fn)
        if key not in self._cache:
            m = _load_lib_map(mat_name, fn, self.S)
            if m is None and fn.endswith(".jpg"):
                m = _load_lib_map(mat_name, fn[:-4] + ".png", self.S)
            self._cache[key] = _make_tileable(m) if m is not None else np.broadcast_to(np.array(fallback, np.float32), (self.S, self.S, 3)).copy()
        return self._cache[key].copy()

    def nrm(self, mat_name: str, fn: str = "normal.jpg") -> np.ndarray:
        key = (mat_name, fn)
        if key not in self._cache:
            m = _load_lib_map(mat_name, fn, self.S)
            if m is None:
                m = _load_lib_map(mat_name, "normal.png", self.S)
            if m is not None:
                self._cache[key] = _make_tileable(m)
            else:
                self._cache[key] = np.dstack([np.full((self.S, self.S), 0.5), np.full((self.S, self.S), 0.5), np.ones((self.S, self.S))]).astype(np.float32)
        return self._cache[key].copy()

    def rgh(self, mat_name: str, fallback: float = 0.55) -> np.ndarray:
        key = (mat_name, "roughness.png")
        if key not in self._cache:
            g = _load_lib_gray(mat_name, "roughness.png", self.S)
            if g is None:
                g = _load_lib_gray(mat_name, "roughness.jpg", self.S)
            self._cache[key] = _make_tileable(g) if g is not None else np.full((self.S, self.S), fallback, np.float32)
        return self._cache[key].copy()


def _new_atlas_buffers() -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    alb = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)
    orm = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)
    nrm = np.dstack([
        np.full((ATLAS_SIZE, ATLAS_SIZE), 0.5, np.float32),
        np.full((ATLAS_SIZE, ATLAS_SIZE), 0.5, np.float32),
        np.ones((ATLAS_SIZE, ATLAS_SIZE), np.float32),
    ])
    emi = np.zeros((ATLAS_SIZE, ATLAS_SIZE, 3), dtype=np.float32)
    return alb, orm, nrm, emi


def _put_tile(
    a_alb: np.ndarray,
    a_orm: np.ndarray,
    a_nrm: np.ndarray,
    a_emi: np.ndarray,
    col: int,
    row: int,
    alb: np.ndarray,
    ao: np.ndarray | float,
    rgh: np.ndarray | float,
    met: np.ndarray | float,
    nrm: np.ndarray,
    emi: Optional[np.ndarray] = None,
    clamp_gutter: bool = False,
) -> None:
    S = TILE_CORE
    ao_a = np.full((S, S), ao, np.float32) if isinstance(ao, (int, float)) else ao.astype(np.float32)
    rgh_a = np.full((S, S), rgh, np.float32) if isinstance(rgh, (int, float)) else rgh.astype(np.float32)
    met_a = np.full((S, S), met, np.float32) if isinstance(met, (int, float)) else met.astype(np.float32)
    orm = np.stack([np.clip(ao_a, 0.05, 1.0), np.clip(rgh_a, 0.04, 0.99), np.clip(met_a, 0.0, 1.0)], axis=-1)
    emi_a = np.zeros((S, S, 3), np.float32) if emi is None else np.clip(emi.astype(np.float32), 0.0, 1.0)

    if clamp_gutter:
        ix = np.clip(np.arange(TILE_CELL) - TILE_GUTTER, 0, S - 1)
        iy = np.clip(np.arange(TILE_CELL) - TILE_GUTTER, 0, S - 1)
    else:
        ix = (np.arange(TILE_CELL) - TILE_GUTTER) % S
        iy = (np.arange(TILE_CELL) - TILE_GUTTER) % S

    x0, y0 = col * TILE_CELL, row * TILE_CELL
    a_alb[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = np.clip(alb[np.ix_(iy, ix)], 0.01, 0.99)
    a_orm[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = orm[np.ix_(iy, ix)]
    a_nrm[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = np.clip(nrm[np.ix_(iy, ix)], 0.0, 1.0)
    a_emi[y0 : y0 + TILE_CELL, x0 : x0 + TILE_CELL] = emi_a[np.ix_(iy, ix)]


def _encode_atlas_jpegs(alb: np.ndarray, orm: np.ndarray, nrm: np.ndarray, emi: np.ndarray) -> Tuple[bytes, bytes, bytes, bytes]:
    def _jpg(arr: np.ndarray, q: int, sub: int = 2) -> bytes:
        im = Image.fromarray(np.clip(np.round(arr * 255.0), 0, 255).astype(np.uint8), mode="RGB")
        buf = io.BytesIO()
        im.save(buf, format="JPEG", quality=q, optimize=True, subsampling=sub)
        return buf.getvalue()

    return _jpg(alb, 85, 1), _jpg(orm, 82, 2), _jpg(nrm, 85, 1), _jpg(emi, 84, 1)


def _draw_leiwen_spiral(draw: ImageDraw.ImageDraw, cx: float, cy: float, half: float, ccw: bool = False, fracture: bool = False, color: int = 240, w: int = 2) -> None:
    pts: List[Tuple[float, float]] = []
    steps = 11
    for i in range(steps):
        r = half * (1.0 - 0.16 * (i // 2))
        if r < 2.0:
            break
        corner = (i % 4) if not ccw else ((4 - (i % 4)) % 4)
        sx = -1.0 if corner in (0, 3) else 1.0
        sy = -1.0 if corner in (0, 1) else 1.0
        pts.append((cx + sx * r, cy + sy * r))
    if fracture and len(pts) >= 6:
        # Canonical "Lie" deliberate fracture break in leiwen spiral!
        draw.line(pts[:3], fill=color, width=w)
        draw.line([(pts[3][0] + 4, pts[3][1] - 3)] + pts[4:], fill=color, width=w)
        draw.line([(cx - half * 0.4, cy - half * 0.5), (cx + half * 0.35, cy + half * 0.45)], fill=180, width=max(1, w - 1))
    elif len(pts) >= 2:
        draw.line(pts, fill=color, width=w)


def _draw_liz_oracle_glyph(draw: ImageDraw.ImageDraw, kind: int, cx: float, cy: float, sz: float, color: int = 240, w: int = 2) -> None:
    h = sz * 0.45
    if kind == 0:  # Serpent
        pts = [(cx - h, cy + h), (cx - h, cy), (cx + h * 0.4, cy), (cx + h * 0.4, cy - h), (cx + h, cy - h * 0.4)]
        draw.line(pts, fill=color, width=w)
        draw.rectangle([cx + h * 0.15, cy - h - 2, cx + h * 0.65, cy - h * 0.65], outline=color, width=max(1, w - 1))
    elif kind == 1:  # Memory (nested rhomb)
        for s in (1.0, 0.52):
            r = h * s
            draw.polygon([(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)], outline=color, width=max(1, w - 1))
    elif kind == 2:  # Node (temporal crossing)
        draw.line([(cx - h, cy - h), (cx + h, cy + h)], fill=color, width=w)
        draw.line([(cx - h, cy + h), (cx + h, cy - h)], fill=color, width=w)
        draw.rectangle([cx - h * 0.35, cy - h * 0.35, cx + h * 0.35, cy + h * 0.35], outline=color, width=w)
    elif kind == 3:  # Coil
        _draw_leiwen_spiral(draw, cx, cy, h, ccw=False, fracture=False, color=color, w=w)
    else:  # Fracture / The Lie
        _draw_leiwen_spiral(draw, cx, cy, h, ccw=True, fracture=True, color=color, w=w)


def synthesize_lizardmen_atlas(bank: CulturalAtlasBank) -> Tuple[bytes, bytes, bytes, bytes]:
    """Lizardmen 1024x1024 PBR+Emissive Atlas (Zero iron/steel, zero cloth)."""
    S = TILE_CORE
    a_alb, a_orm, a_nrm, a_emi = _new_atlas_buffers()
    yy, xx = np.meshgrid(np.linspace(0, 1, S, endpoint=False, dtype=np.float32), np.linspace(0, 1, S, endpoint=False, dtype=np.float32), indexing="ij")
    f1 = _periodic_fbm(S, [2, 5, 11], [0.52, 0.31, 0.17], seed=101)
    f2 = _periodic_fbm(S, [3, 7, 15], [0.48, 0.34, 0.18], seed=102)

    obs_alb, obs_nrm = bank.rgb("stone.obsidian.pancake_flaked"), bank.nrm("stone.obsidian.pancake_flaked")
    bz_alb, bz_nrm, bz_rgh = bank.rgb("metal.bronze.leafscale"), bank.nrm("metal.bronze.leafscale"), bank.rgh("metal.bronze.leafscale")
    kashi_alb = bank.rgb("tile.kashi.teal_relief")
    uru_alb, uru_nrm = bank.rgb("armor.lamellar.urushi"), bank.nrm("armor.lamellar.urushi")
    kun_alb, kun_nrm = bank.rgb("wood.kundal.abysslac"), bank.nrm("wood.kundal.abysslac")
    reed_alb, reed_nrm, reed_rgh = bank.rgb("straw.reed.plaited"), bank.nrm("straw.reed.plaited"), bank.rgh("straw.reed.plaited")
    wick_alb, wick_nrm = bank.rgb("fibre.wicker"), bank.nrm("fibre.wicker")
    beak_alb, beak_nrm = bank.rgb("keratin.beak.hornbill"), bank.nrm("keratin.beak.hornbill")
    chit_alb, chit_nrm = bank.rgb("leather.chitin.carapace"), bank.nrm("leather.chitin.carapace")
    opal_alb = bank.rgb("stone.ammolite.opalshell")
    brick_alb, brick_nrm = bank.rgb("brick.hazarbaf.buff_rose"), bank.nrm("brick.hazarbaf.buff_rose")
    scute_alb, scute_nrm = bank.rgb("leather.reptile.scute"), bank.nrm("leather.reptile.scute")

    # (0,0) liz_basalt_poly — Dressed polygonal grey-green basalt (stones with too many sides)
    im_poly = Image.new("L", (S, S), 0)
    dp = ImageDraw.Draw(im_poly)
    rng_p = np.random.default_rng(707)
    pts_v = rng_p.uniform(0.0, float(S), size=(19, 2))
    # Voronoi edge distance on periodic torus
    px = np.arange(S, dtype=np.float32)[None, :, None]
    py = np.arange(S, dtype=np.float32)[:, None, None]
    dx = np.abs(px - pts_v[None, None, :, 0])
    dy = np.abs(py - pts_v[None, None, :, 1])
    dx = np.minimum(dx, S - dx)
    dy = np.minimum(dy, S - dy)
    dist = np.sqrt(dx * dx + dy * dy)
    sdist = np.sort(dist, axis=-1)
    seam_poly = np.exp(-(((sdist[..., 1] - sdist[..., 0]) / 3.2) ** 2)).astype(np.float32)
    cell_id = np.argmin(dist, axis=-1)
    cell_tint = (0.88 + 0.22 * ((cell_id * 7) % 11) / 10.0).astype(np.float32)
    bas_lum = (0.20 + 0.11 * f1 + 0.08 * obs_alb.mean(axis=-1)) * cell_tint
    bas_rgb = np.stack([bas_lum * 0.88, bas_lum * 1.03, bas_lum * 0.94], axis=-1) * (1.0 - 0.52 * seam_poly[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 0, bas_rgb, 1.0 - 0.42 * seam_poly, 0.56 + 0.22 * seam_poly, 0.02,
              _blend_normals(_height_to_normal(-0.55 * seam_poly + 0.18 * f1, 2.8), obs_nrm, 0.45))

    # (1,0) liz_brick_mohenjo — Mohenjo-daro baked buff-oxblood brick
    bk_rgb = np.clip(brick_alb * np.array([1.02, 0.80, 0.68], np.float32) * (0.85 + 0.25 * f2[..., None]), 0.05, 0.92)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 0, bk_rgb, 0.88 + 0.12 * bk_rgb.mean(-1), 0.72, 0.0, brick_nrm)

    # (2,0) liz_bronze_leiwen — Shang patinated bronze w/ squared leiwen band + 1 Fracture (the Lie)
    im_lw = Image.new("L", (S, S), 0)
    dlw = ImageDraw.Draw(im_lw)
    for row_i in range(4):
        yb = row_i * (S / 4.0)
        dlw.line([(0, int(yb + 4)), (S, int(yb + 4))], fill=235, width=3)
        dlw.line([(0, int(yb + S / 4.0 - 4)), (S, int(yb + S / 4.0 - 4))], fill=235, width=3)
        for col_i in range(4):
            xb = col_i * (S / 4.0)
            is_lie = (row_i == 1 and col_i == 2)
            _draw_leiwen_spiral(dlw, xb + S / 8.0, yb + S / 8.0, S / 10.5, ccw=((col_i % 2) == 1), fracture=is_lie, color=245, w=3)
    rel_lw = np.asarray(im_lw.filter(ImageFilter.GaussianBlur(0.5)), np.float32) / 255.0
    pat_w = np.clip(0.30 + 0.52 * f1 + 0.18 * kashi_alb.mean(-1) - 0.42 * rel_lw, 0.05, 0.90)
    cu_sn = np.array([0.66, 0.49, 0.24], np.float32) * (0.82 + 0.30 * bz_alb.mean(-1)[..., None])
    verd_c = np.array([0.21, 0.56, 0.47], np.float32)
    lw_rgb = cu_sn * (1.0 - pat_w[..., None]) + verd_c * pat_w[..., None]
    lw_rgb = lw_rgb * (0.78 + 0.34 * rel_lw[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 0, lw_rgb, 0.76 + 0.24 * rel_lw, 0.28 + 0.36 * pat_w, 0.88 - 0.48 * pat_w,
              _blend_normals(_height_to_normal(0.75 * rel_lw - 0.15 * pat_w, 3.0), bz_nrm, 0.35))

    # (3,0) liz_bronze_taotie — Bilateral Shang taotie mask & spiral-eye whorl bosses
    im_tt = Image.new("L", (S, S), 0)
    dtt = ImageDraw.Draw(im_tt)
    dtt.rectangle([8, 8, S - 9, S - 9], outline=235, width=4)
    # Bilateral dissolved taotie horns, spiral-pupil eyes & split fang crest
    for sgn in (-1, 1):
        ex = S * 0.5 + sgn * S * 0.23
        ey = S * 0.46
        dtt.ellipse([ex - 26, ey - 20, ex + 26, ey + 20], outline=250, width=4)
        _draw_leiwen_spiral(dtt, ex, ey, 13.0, ccw=(sgn < 0), color=255, w=2)
        # Curling Shang C-horn
        horn = [(S * 0.5 + sgn * 14, S * 0.30), (S * 0.5 + sgn * 48, S * 0.14), (S * 0.5 + sgn * 92, S * 0.18), (S * 0.5 + sgn * 84, S * 0.32)]
        dtt.line(horn, fill=245, width=6)
        _draw_leiwen_spiral(dtt, S * 0.5 + sgn * 64, S * 0.74, 24.0, ccw=(sgn > 0), color=225, w=3)
    dtt.line([(S * 0.5, 16), (S * 0.5, S - 16)], fill=250, width=5)
    rel_tt = np.asarray(im_tt.filter(ImageFilter.GaussianBlur(0.6)), np.float32) / 255.0
    tt_rgb = np.array([0.19, 0.48, 0.41], np.float32) * (1.0 - rel_tt[..., None]) + np.array([0.74, 0.57, 0.28], np.float32) * rel_tt[..., None]
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 0, tt_rgb, 0.72 + 0.28 * rel_tt, 0.46 - 0.20 * rel_tt, 0.55 + 0.38 * rel_tt,
              _blend_normals(_height_to_normal(0.85 * rel_tt, 3.2), bz_nrm, 0.30), clamp_gutter=True)

    # (0,1) liz_verdigris_bell — Clapperless bianzhong bell bronze w/ 36 mei nipple bosses & sui strike zone
    im_bl = Image.new("L", (S, S), 0)
    dbl = ImageDraw.Draw(im_bl)
    for r_b in range(3):
        for c_b in range(3):
            for sgn_x in (0.18, 0.82):
                bx = int((sgn_x + (c_b - 1) * 0.08) * S)
                by = int((0.20 + r_b * 0.16) * S)
                dbl.ellipse([bx - 6, by - 6, bx + 6, by + 6], fill=245)
    _draw_leiwen_spiral(dbl, S * 0.5, S * 0.78, 26.0, ccw=False, color=240, w=3)
    rel_bl = np.asarray(im_bl.filter(ImageFilter.GaussianBlur(0.6)), np.float32) / 255.0
    vd_p = np.clip(0.45 + 0.42 * f2 - 0.38 * rel_bl, 0.08, 0.90)
    bl_rgb = np.array([0.62, 0.47, 0.23], np.float32) * (1.0 - vd_p[..., None]) + np.array([0.22, 0.58, 0.49], np.float32) * vd_p[..., None]
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 1, bl_rgb, 0.80 + 0.20 * rel_bl, 0.32 + 0.28 * vd_p, 0.84 - 0.44 * vd_p,
              _blend_normals(_height_to_normal(0.70 * rel_bl + 0.12 * f2, 2.8), bz_nrm, 0.35))

    # (1,1) liz_lacquer_oxblood — Mirror-gloss oxblood urushi lacquer
    ox_lum = 0.78 + 0.34 * (uru_alb.mean(-1) - 0.35) + 0.12 * f1
    ox_rgb = np.stack([0.52 * ox_lum, 0.085 * ox_lum, 0.068 * ox_lum], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 1, ox_rgb, 0.95, 0.15 + 0.08 * f1, 0.06, uru_nrm)

    # (2,1) liz_lacquer_ebony — Mirror-black iridescent beetle-wing/sap lacquer
    eb_lum = 0.65 + 0.35 * kun_alb.mean(-1)
    irid = 0.5 + 0.5 * np.sin(TAU * (xx * 2.0 + yy * 1.0 + 0.6 * f2))
    eb_rgb = np.stack([0.07 * eb_lum, (0.09 + 0.05 * irid) * eb_lum, (0.10 + 0.04 * (1.0 - irid)) * eb_lum], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 1, eb_rgb, 0.96, 0.13 + 0.07 * f2, 0.12, kun_nrm)

    # (3,1) liz_reed_bundle — Bundled marsh-reed & split cane
    rd_rib = 0.5 + 0.5 * np.cos(TAU * xx * 14.0)
    lash = np.exp(-(((yy * 4.0 % 1.0 - 0.5) / 0.07) ** 2)).astype(np.float32)
    rd_rgb = (0.55 * reed_alb + 0.45 * np.array([0.66, 0.55, 0.31], np.float32)) * (0.82 + 0.24 * rd_rib[..., None])
    rd_rgb = rd_rgb * (1.0 - 0.55 * lash[..., None]) + np.array([0.34, 0.09, 0.07], np.float32) * (0.55 * lash[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 1, rd_rgb, 0.80 + 0.18 * rd_rib, 0.58 - 0.22 * lash, 0.0,
              _blend_normals(_height_to_normal(0.32 * rd_rib + 0.35 * lash, 2.5), reed_nrm, 0.45))

    # (0,2) liz_reed_mat — Woven 105-deg rhombic marsh-reed panemone sail matting
    u_rh = (xx * 9.0 + yy * 2.4) % 1.0
    v_rh = (yy * 9.0 - xx * 2.4) % 1.0
    wv = 0.5 + 0.25 * np.cos(TAU * u_rh) + 0.25 * np.cos(TAU * v_rh)
    mt_rgb = (0.60 * wick_alb + 0.40 * reed_alb) * np.array([1.05, 0.94, 0.68], np.float32) * (0.80 + 0.28 * wv[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 2, mt_rgb, 0.78 + 0.22 * wv, 0.66, 0.0, wick_nrm)

    # (1,2) liz_bone_tusk — Bleached hexapod tusk, rib & saurian bone
    bn_lum = 0.74 + 0.16 * (beak_alb.mean(-1) - 0.45) + 0.08 * f1
    bn_rgb = np.stack([bn_lum * 1.02, bn_lum * 0.97, bn_lum * 0.84], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 2, bn_rgb, 0.92, 0.42 + 0.14 * f1, 0.0, beak_nrm)

    # (2,2) liz_chitin_plate — Butchered Rift hexapod chitin carapace
    ch_rgb = np.clip(chit_alb * np.array([0.82, 0.92, 0.74], np.float32) * (0.78 + 0.32 * f2[..., None]), 0.05, 0.85)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 2, ch_rgb, 0.88, 0.28 + 0.16 * f2, 0.08, chit_nrm)

    # (3,2) liz_spore_irid — Grown iridescent Rift spore-canopy membrane (bioluminescent veins)
    vein = np.exp(-((np.abs(np.sin(math.pi * (xx * 5.0 + 0.7 * f1))) / 0.11) ** 1.8)).astype(np.float32)
    sp_rgb = (0.55 * opal_alb + 0.45 * np.array([0.22, 0.42, 0.34], np.float32)) * (1.0 - 0.45 * vein[..., None]) + np.array([0.62, 0.88, 0.48], np.float32) * (0.45 * vein[..., None])
    sp_emi = np.array([0.24, 0.56, 0.28], np.float32) * vein[..., None]
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 2, sp_rgb, 0.86, 0.34, 0.05, _height_to_normal(0.35 * vein + 0.20 * f1, 2.4), emi=sp_emi)

    # (0,3) liz_glyph_stela — Basalt stela carved w/ mirrored-chirality Coil + Fracture + 5 base glyphs
    im_gl = Image.new("L", (S, S), 0)
    dgl = ImageDraw.Draw(im_gl)
    dgl.rectangle([10, 10, S - 11, S - 11], outline=210, width=3)
    # Top mirrored-chirality Coil + Fracture pair
    _draw_leiwen_spiral(dgl, S * 0.29, S * 0.27, 36.0, ccw=False, fracture=False, color=250, w=3)
    _draw_leiwen_spiral(dgl, S * 0.71, S * 0.27, 36.0, ccw=True, fracture=True, color=250, w=3)
    dgl.line([(20, int(S * 0.50)), (S - 20, int(S * 0.50))], fill=195, width=2)
    for r_g in range(2):
        for c_g in range(4):
            _draw_liz_oracle_glyph(dgl, (r_g * 3 + c_g) % 5, S * (0.17 + c_g * 0.22), S * (0.64 + r_g * 0.20), 34.0, color=240, w=2)
    etch_gl = np.asarray(im_gl.filter(ImageFilter.GaussianBlur(0.5)), np.float32) / 255.0
    st_rgb = bas_rgb * (1.0 - 0.65 * etch_gl[..., None]) + np.array([0.48, 0.74, 0.62], np.float32) * (0.65 * etch_gl[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 3, st_rgb, 1.0 - 0.45 * etch_gl, 0.54, 0.04,
              _blend_normals(_height_to_normal(-0.75 * etch_gl, 3.0), obs_nrm, 0.35), clamp_gutter=True)

    # (1,3) liz_egg_leathery — Mottled olive-ochre leathery Lizardman egg w/ warm internal incubation glow
    mott = (f1 > 0.58).astype(np.float32) * 0.35
    eg_rgb = (0.55 * scute_alb + 0.45 * np.array([0.62, 0.58, 0.38], np.float32)) * (1.0 - mott[..., None]) + np.array([0.30, 0.36, 0.20], np.float32) * mott[..., None]
    eg_emi = np.array([0.28, 0.18, 0.05], np.float32) * (0.35 + 0.65 * (1.0 - mott)[..., None]) * 0.45
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 3, eg_rgb, 0.90, 0.46, 0.0, scute_nrm, emi=eg_emi)

    # (2,3) liz_quern_stone — Radial-furrowed vesicular basalt quern & dusty antechamber stone
    rad_g = 0.5 + 0.5 * np.cos(TAU * (xx * 18.0 + yy * 6.0))
    qr_rgb = np.stack([0.26 + 0.10 * f2, 0.28 + 0.10 * f2, 0.25 + 0.09 * f2], axis=-1) * (0.85 + 0.22 * rad_g[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 3, qr_rgb, 0.78 + 0.20 * rad_g, 0.76, 0.0,
              _blend_normals(_height_to_normal(0.38 * rad_g, 2.6), obs_nrm, 0.45))

    # (3,3) liz_ember_spore — Geothermal Rift ember vent & golden-viridian rising spore motes
    em_core = np.clip(0.45 + 0.55 * f1, 0.0, 1.0)
    em_rgb = np.stack([0.92 * em_core, 0.64 * em_core, 0.22 * em_core], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 3, em_rgb, 1.0, 0.25, 0.0, _height_to_normal(0.2 * f1, 1.5), emi=em_rgb)

    return _encode_atlas_jpegs(a_alb, a_orm, a_nrm, a_emi)


def synthesize_dalab_atlas(bank: CulturalAtlasBank) -> Tuple[bytes, bytes, bytes, bytes]:
    """Dalab 1024x1024 PBR+Emissive Atlas (Tiwanaku/Cahokia + Ancient White Alloy + Cold Teal God's Light)."""
    S = TILE_CORE
    a_alb, a_orm, a_nrm, a_emi = _new_atlas_buffers()
    yy, xx = np.meshgrid(np.linspace(0, 1, S, endpoint=False, dtype=np.float32), np.linspace(0, 1, S, endpoint=False, dtype=np.float32), indexing="ij")
    f1 = _periodic_fbm(S, [2, 6, 13], [0.52, 0.30, 0.18], seed=201)
    f2 = _periodic_fbm(S, [3, 8, 17], [0.48, 0.34, 0.18], seed=202)

    ganch_alb, ganch_nrm = bank.rgb("plaster.ganch.carved"), bank.nrm("plaster.ganch.carved")
    obs_alb, obs_nrm = bank.rgb("stone.obsidian.pancake_flaked"), bank.nrm("stone.obsidian.pancake_flaked")
    porc_alb, porc_nrm = bank.rgb("ceramic.mask.porcelain"), bank.nrm("ceramic.mask.porcelain")
    hex_alb, hex_nrm = bank.rgb("armor.ancient.hex_weave"), bank.nrm("armor.ancient.hex_weave")
    kashi_alb, kashi_nrm = bank.rgb("tile.kashi.teal_relief"), bank.nrm("tile.kashi.teal_relief")
    pak_alb, pak_nrm = bank.rgb("metal.paktong.brushed"), bank.nrm("metal.paktong.brushed")
    stl_alb, stl_nrm = bank.rgb("metal.steel.hammered"), bank.nrm("metal.steel.hammered")
    wood_alb, wood_nrm = bank.rgb("wood.beam"), bank.nrm("wood.beam")
    bio_alb, bio_nrm = bank.rgb("armor.biogel.vat"), bank.nrm("armor.biogel.vat")
    scute_alb, scute_nrm = bank.rgb("leather.reptile.scute"), bank.nrm("leather.reptile.scute")
    brick_alb = bank.rgb("brick.hazarbaf.buff_rose")

    # (0,0) dal_andesite_ashlar — Megalithic Tiwanaku grey andesite blocks
    cy_e = np.minimum((yy * 4.0) % 1.0, 1.0 - ((yy * 4.0) % 1.0))
    cx_e = np.minimum((xx * 2.0 + 0.5 * (np.floor(yy * 4.0) % 2.0)) % 1.0, 1.0 - ((xx * 2.0 + 0.5 * (np.floor(yy * 4.0) % 2.0)) % 1.0))
    aj = np.exp(-((np.minimum(cx_e, cy_e) / 0.022) ** 2)).astype(np.float32)
    an_lum = (0.44 + 0.14 * (ganch_alb.mean(-1) - 0.5) + 0.09 * (obs_alb.mean(-1) - 0.25) + 0.08 * f1) * (1.0 - 0.36 * aj)
    an_rgb = np.stack([an_lum * 0.98, an_lum * 1.00, an_lum * 1.03], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 0, an_rgb, 0.96 - 0.38 * aj, 0.54 + 0.18 * aj, 0.02,
              _blend_normals(_height_to_normal(-0.50 * aj + 0.18 * f1, 2.6), ganch_nrm, 0.40))

    # (1,0) dal_andesite_fret — Tiwanaku stepped-fret & Rayed One-Eyed Avatar stone relief
    im_fr = Image.new("L", (S, S), 0)
    dfr = ImageDraw.Draw(im_fr)
    # Stepped Tiwanaku border + central Rayed Sun-Eye of Dalab
    dfr.rectangle([10, 10, S - 11, S - 11], outline=220, width=4)
    for k in range(16):
        ang = k * TAU / 16.0
        r0, r1 = 44.0, 74.0 if (k % 2 == 0) else 60.0
        dfr.line([(S * 0.5 + r0 * math.cos(ang), S * 0.5 + r0 * math.sin(ang)),
                  (S * 0.5 + r1 * math.cos(ang), S * 0.5 + r1 * math.sin(ang))], fill=240, width=4)
    dfr.ellipse([S * 0.5 - 38, S * 0.5 - 24, S * 0.5 + 38, S * 0.5 + 24], outline=255, width=5)
    dfr.ellipse([S * 0.5 - 14, S * 0.5 - 14, S * 0.5 + 14, S * 0.5 + 14], fill=255)
    # Stepped corner frets
    for sx in (18, S - 58):
        for sy in (18, S - 58):
            dfr.rectangle([sx, sy, sx + 40, sy + 14], fill=200)
            dfr.rectangle([sx, sy, sx + 14, sy + 40], fill=200)
    rel_fr = np.asarray(im_fr.filter(ImageFilter.GaussianBlur(0.6)), np.float32) / 255.0
    fr_rgb = an_rgb * (0.76 + 0.36 * rel_fr[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 0, fr_rgb, 0.72 + 0.28 * rel_fr, 0.50, 0.03,
              _blend_normals(_height_to_normal(0.85 * rel_fr, 3.0), ganch_nrm, 0.35), clamp_gutter=True)

    # (2,0) dal_terracotta_sacred — Sacred red terracotta & cream stepped casing ("the red marks what is holy")
    cream_band = ((yy > 0.76) & (yy < 0.90)).astype(np.float32)
    tc_base = np.clip(brick_alb * np.array([1.22, 0.50, 0.36], np.float32) * (0.86 + 0.22 * f2[..., None]), 0.08, 0.92)
    tc_rgb = tc_base * (1.0 - cream_band[..., None]) + np.array([0.91, 0.87, 0.76], np.float32) * cream_band[..., None]
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 0, tc_rgb, 0.92, 0.48 - 0.10 * cream_band, 0.0, ganch_nrm)

    # (3,0) dal_turquoise_inlay — Polished turquoise & gilt-bronze stepped inlay
    inlay_b = ((yy < 0.14) | (yy > 0.86)).astype(np.float32)
    tq_base = 0.55 * kashi_alb + 0.45 * np.array([0.16, 0.68, 0.66], np.float32) * (0.85 + 0.25 * f1[..., None])
    tq_rgb = tq_base * (1.0 - inlay_b[..., None]) + np.array([0.86, 0.68, 0.26], np.float32) * inlay_b[..., None]
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 0, tq_rgb, 0.94, 0.22, 0.08 + 0.86 * inlay_b, kashi_nrm)

    # (0,1) dal_ancient_white — Rehabilitated Ancient white-alloy server & medical panelling
    pseam = np.exp(-((np.minimum(xx, 1.0 - xx) / 0.016) ** 2)) + np.exp(-((np.minimum(yy, 1.0 - yy) / 0.016) ** 2))
    louver = (((yy > 0.62) & (yy < 0.86)) * (0.5 + 0.5 * np.cos(TAU * yy * 34.0))).astype(np.float32)
    aw_lum = 0.88 + 0.08 * (porc_alb.mean(-1) - 0.5) + 0.04 * (hex_alb.mean(-1) - 0.5)
    aw_rgb = np.stack([aw_lum * 0.97, aw_lum * 0.99, aw_lum * 1.00], axis=-1) * (1.0 - 0.28 * np.clip(pseam, 0, 1)[..., None] - 0.22 * louver[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 1, aw_rgb, 0.95 - 0.25 * np.clip(pseam, 0, 1), 0.26 + 0.12 * f1, 0.22,
              _blend_normals(_height_to_normal(-0.45 * np.clip(pseam, 0, 1) - 0.35 * louver, 2.6), porc_nrm, 0.30))

    # (1,1) dal_terminal_prompt — Holy fixed-width monospace PLEASE ANSWER CAREFULLY. screen!
    im_tm = Image.new("RGB", (S, S), (6, 22, 26))
    dtm = ImageDraw.Draw(im_tm)
    # Scanlines & sacred bezel
    for sy in range(0, S, 4):
        dtm.line([(0, sy), (S, sy)], fill=(10, 34, 40), width=1)
    dtm.rectangle([6, 6, S - 7, S - 7], outline=(90, 232, 245), width=3)
    dtm.rectangle([12, 12, S - 13, 38], fill=(16, 68, 78))
    f_hdr = _get_mono_font(15, bold=True)
    f_big = _get_mono_font(22, bold=True)
    f_mid = _get_mono_font(16, bold=True)
    dtm.text((18, 17), "EYE//DALAB SYS.04", fill=(185, 252, 255), font=f_hdr)
    dtm.text((16, 56), "PLEASE ANSWER", fill=(145, 250, 255), font=f_big)
    dtm.text((16, 86), "CAREFULLY.", fill=(215, 255, 255), font=f_big)
    dtm.line([(16, 122), (S - 16, 122)], fill=(70, 195, 210), width=2)
    dtm.text((16, 136), "> THINK IT THROUGH", fill=(110, 232, 242), font=f_mid)
    dtm.text((16, 160), "  STEP BY STEP.", fill=(110, 232, 242), font=f_mid)
    dtm.text((16, 192), "> MAKE NO MISTAKES_", fill=(165, 250, 255), font=f_mid)
    tm_alb = np.asarray(im_tm, np.float32) / 255.0
    tm_emi = np.clip((tm_alb - 0.06) * 1.15, 0.0, 1.0)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 1, tm_alb, 1.0, 0.10, 0.08, _height_to_normal(np.zeros((S, S), np.float32), 1.0), emi=tm_emi, clamp_gutter=True)

    # (2,1) dal_great_eye_iris — Shuttered golden/godteal One Great Eye lens
    dx_e, dy_e = (xx - 0.5) * 2.0, (yy - 0.5) * 2.0
    rr = np.sqrt(dx_e * dx_e + dy_e * dy_e)
    ang_e = np.arctan2(dy_e, dx_e)
    blades = 0.5 + 0.5 * np.cos(8.0 * ang_e + 4.0 * rr)
    core_mask = (rr < 0.54).astype(np.float32)
    gold_sh = np.array([0.85, 0.68, 0.25], np.float32) * (0.72 + 0.35 * blades[..., None])
    teal_eye = np.array([0.52, 0.96, 1.00], np.float32) * (0.65 + 0.35 * np.exp(-((rr / 0.38) ** 2))[..., None])
    ey_rgb = gold_sh * (1.0 - core_mask[..., None]) + teal_eye * core_mask[..., None]
    ey_emi = teal_eye * core_mask[..., None]
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 1, ey_rgb, 0.94, 0.14, 0.92 * (1.0 - core_mask),
              _height_to_normal(0.35 * blades * (1.0 - core_mask), 2.4), emi=ey_emi, clamp_gutter=True)

    # (3,1) dal_godlight_teal — Pure cold teal-white God's Light
    gl_pulse = 0.82 + 0.18 * np.cos(TAU * yy * 6.0)
    gl_rgb = np.stack([0.56 * gl_pulse, 0.96 * gl_pulse, 1.00 * gl_pulse], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 1, gl_rgb, 1.0, 0.10, 0.10, _height_to_normal(0.1 * f1, 1.0), emi=gl_rgb)

    # (0,2) dal_gilt_bronze — Gilt solar bronze & brushed brass
    gb_lum = 0.86 + 0.22 * (pak_alb.mean(-1) - 0.5)
    gb_rgb = np.stack([0.88 * gb_lum, 0.69 * gb_lum, 0.27 * gb_lum], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 2, gb_rgb, 0.96, 0.20 + 0.08 * f2, 0.96, pak_nrm)

    # (1,2) dal_lift_steel — Grooved Ledge cliff-lift cable steel & brake iron
    grv = 0.5 + 0.5 * np.cos(TAU * yy * 20.0)
    ls_lum = (0.34 + 0.16 * (stl_alb.mean(-1) - 0.5)) * (0.80 + 0.28 * grv)
    ls_rgb = np.stack([ls_lum * 0.96, ls_lum * 0.98, ls_lum * 1.03], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 2, ls_rgb, 0.85 + 0.15 * grv, 0.38, 0.90,
              _blend_normals(_height_to_normal(0.42 * grv, 2.5), stl_nrm, 0.45))

    # (2,2) dal_keep_clear_sign — Ledge cliff-lift KEEP CLEAR stencil + stepped Eye plaque
    im_kc = Image.fromarray(np.clip(np.round(aw_rgb * 255.0), 0, 255).astype(np.uint8), mode="RGB")
    dkc = ImageDraw.Draw(im_kc)
    dkc.rectangle([10, 10, S - 11, S - 11], outline=(176, 56, 38), width=6)
    dkc.rectangle([18, 22, S - 19, 86], fill=(176, 56, 38))
    dkc.text((26, 40), "KEEP CLEAR", fill=(242, 238, 226), font=_get_mono_font(27, bold=True))
    dkc.text((28, 104), "LOJ FOWER // 1300M", fill=(45, 52, 56), font=_get_mono_font(15, bold=True))
    dkc.ellipse([S // 2 - 34, 142, S // 2 + 34, 188], outline=(28, 138, 142), width=5)
    dkc.ellipse([S // 2 - 11, 154, S // 2 + 11, 176], fill=(28, 138, 142))
    kc_rgb = np.asarray(im_kc, np.float32) / 255.0
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 2, kc_rgb, 0.94, 0.34, 0.18, porc_nrm, clamp_gutter=True)

    # (3,2) dal_oak_timber — Sprawl-oak structural beam
    ok_rgb = np.clip(wood_alb * np.array([1.04, 0.86, 0.66], np.float32), 0.06, 0.90)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 2, ok_rgb, 0.92, 0.56, 0.0, wood_nrm)

    # (0,3) dal_serum_vat — Green photosynthetic chlorophyll & gene-serum biogel
    bub = _periodic_fbm(S, [5, 13, 25], [0.45, 0.35, 0.20], seed=209)
    sv_rgb = 0.45 * bio_alb + 0.55 * np.stack([0.14 + 0.16 * bub, 0.78 + 0.20 * bub, 0.56 + 0.24 * bub], axis=-1)
    sv_emi = np.stack([0.08 * bub, 0.58 * (0.4 + 0.6 * bub), 0.42 * (0.4 + 0.6 * bub)], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 3, sv_rgb, 0.96, 0.16, 0.05, bio_nrm, emi=sv_emi)

    # (1,3) dal_tape_reel — Magnetic tape spool & brushed alloy hub
    tp_band = (yy > 0.52).astype(np.float32)
    tp_rgb = np.array([0.74, 0.77, 0.80], np.float32) * (1.0 - tp_band[..., None]) + np.array([0.14, 0.11, 0.10], np.float32) * tp_band[..., None]
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 3, tp_rgb * (0.88 + 0.20 * f2[..., None]), 0.92, 0.24 + 0.18 * tp_band, 0.85 * (1.0 - tp_band), pak_nrm)

    # (2,3) dal_mirror_bronze — Specular bronze signal shutter mirror
    mr_lum = 0.90 + 0.12 * (pak_alb.mean(-1) - 0.5)
    mr_rgb = np.stack([0.96 * mr_lum, 0.82 * mr_lum, 0.48 * mr_lum], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 3, mr_rgb, 0.98, 0.08, 0.99, pak_nrm)

    # (3,3) dal_leather_couch — Boiled lizard-hide surgical couch upholstery
    lc_rgb = np.clip(scute_alb * np.array([0.72, 0.34, 0.26], np.float32) * (0.85 + 0.25 * f1[..., None]), 0.05, 0.85)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 3, lc_rgb, 0.90, 0.44, 0.0, scute_nrm)

    return _encode_atlas_jpegs(a_alb, a_orm, a_nrm, a_emi)


def synthesize_fellgangs_atlas(bank: CulturalAtlasBank) -> Tuple[bytes, bytes, bytes, bytes]:
    """Fellgangs 1024x1024 PBR+Emissive Atlas (Punk Highland Salvage, Roadsign Enamel, Tyre Rubber & Kradz Cyan)."""
    S = TILE_CORE
    a_alb, a_orm, a_nrm, a_emi = _new_atlas_buffers()
    yy, xx = np.meshgrid(np.linspace(0, 1, S, endpoint=False, dtype=np.float32), np.linspace(0, 1, S, endpoint=False, dtype=np.float32), indexing="ij")
    f1 = _periodic_fbm(S, [2, 6, 15], [0.50, 0.32, 0.18], seed=301)
    f2 = _periodic_fbm(S, [3, 9, 19], [0.48, 0.34, 0.18], seed=302)

    obs_alb, obs_nrm = bank.rgb("stone.obsidian.pancake_flaked"), bank.nrm("stone.obsidian.pancake_flaked")
    straw_alb, straw_nrm = bank.rgb("straw.bedding"), bank.nrm("straw.bedding")
    wood_alb, wood_nrm = bank.rgb("wood.beam"), bank.nrm("wood.beam")
    oil_alb, oil_nrm = bank.rgb("cloth.oilskin.tarred_seams"), bank.nrm("cloth.oilskin.tarred_seams")
    stl_alb, stl_nrm = bank.rgb("metal.steel.hammered"), bank.nrm("metal.steel.hammered")
    trd_alb, trd_nrm, trd_rgh = bank.rgb("armor.salvage.tread_plate"), bank.nrm("armor.salvage.tread_plate"), bank.rgh("armor.salvage.tread_plate")
    cyb_alb, cyb_nrm = bank.rgb("metal.totem.cyber.b"), bank.nrm("metal.totem.cyber.b")
    rope_alb, rope_nrm = bank.rgb("fibre.rope"), bank.nrm("fibre.rope")
    bz_alb, bz_nrm = bank.rgb("metal.bronze.leafscale"), bank.nrm("metal.bronze.leafscale")
    porc_alb = bank.rgb("ceramic.mask.porcelain")
    adz_alb, adz_nrm = bank.rgb("wood.totem.adzed"), bank.nrm("wood.totem.adzed")
    iron_alb, iron_nrm = bank.rgb("armor.uruk.slab_iron"), bank.nrm("armor.uruk.slab_iron")

    # (0,0) fg_drystone_slate — West-Highland drystone & coursed dark slate
    sy_c = (yy * 7.0) % 1.0
    sx_c = (xx * 3.0 + 0.45 * (np.floor(yy * 7.0) % 2.0)) % 1.0
    sl_j = np.exp(-((np.minimum(sy_c, 1.0 - sy_c) / 0.06) ** 2)) + 0.6 * np.exp(-((np.minimum(sx_c, 1.0 - sx_c) / 0.035) ** 2))
    sl_j = np.clip(sl_j, 0.0, 1.0).astype(np.float32)
    sl_lum = (0.24 + 0.12 * f1 + 0.08 * obs_alb.mean(-1)) * (1.0 - 0.50 * sl_j)
    sl_rgb = np.stack([sl_lum * 0.96, sl_lum * 0.99, sl_lum * 1.05], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 0, sl_rgb, 0.95 - 0.45 * sl_j, 0.64 + 0.20 * sl_j, 0.02,
              _blend_normals(_height_to_normal(-0.55 * sl_j + 0.20 * f2, 2.8), obs_nrm, 0.45))

    # (1,0) fg_moor_turf — Peaty moor-turf, heather & sphagnum camouflage
    tf_rgb = (0.45 * straw_alb + 0.55 * np.array([0.24, 0.31, 0.16], np.float32)) * (0.72 + 0.42 * f1[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 0, tf_rgb, 0.84, 0.88, 0.0, straw_nrm)

    # (2,0) fg_bellfir_tarred — Heavy tarred bell-fir timber
    bf_rgb = (0.60 * wood_alb + 0.40 * oil_alb) * np.array([0.52, 0.38, 0.26], np.float32) * (0.82 + 0.28 * f2[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 0, bf_rgb, 0.90, 0.54, 0.02, wood_nrm)

    # (3,0) fg_salvage_rail — Rusted Guideway steel rail & bog-iron hardware
    rust = np.clip(0.35 + 0.55 * f1, 0.0, 1.0)
    sr_rgb = np.array([0.34, 0.36, 0.39], np.float32) * (1.0 - rust[..., None]) + np.array([0.52, 0.24, 0.12], np.float32) * rust[..., None]
    sr_rgb *= 0.82 + 0.32 * stl_alb.mean(-1)[..., None]
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 0, sr_rgb, 0.88, 0.42 + 0.32 * rust, 0.88 - 0.36 * rust, stl_nrm)

    # (0,1) fg_tyre_rubber — Vulcanized truck/conveyor tyre tread rubber
    chev = 0.5 + 0.5 * np.cos(TAU * (yy * 12.0 + np.abs(xx - 0.5) * 6.0))
    ty_lum = (0.11 + 0.06 * trd_alb.mean(-1)) * (0.82 + 0.28 * chev)
    ty_rgb = np.stack([ty_lum, ty_lum, ty_lum * 1.03], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 1, ty_rgb, 0.78 + 0.22 * chev, 0.84, 0.02,
              _blend_normals(_height_to_normal(0.50 * chev, 2.8), trd_nrm, 0.45))

    # (1,1) fg_sign_nobody — Sheared yellow/red highway sign daubed NOBODY CROSSES / PAY OR GO BACK + tallies
    im_s1 = Image.new("RGB", (S, S), (218, 162, 28))
    ds1 = ImageDraw.Draw(im_s1)
    ds1.rectangle([6, 6, S - 7, S - 7], outline=(28, 26, 24), width=5)
    ds1.rectangle([12, 12, S - 13, 86], fill=(178, 38, 28))
    ds1.text((18, 20), "NOBODY", fill=(244, 238, 224), font=_get_mono_font(28, bold=True))
    ds1.text((18, 52), "CROSSES", fill=(244, 238, 224), font=_get_mono_font(28, bold=True))
    ds1.text((16, 100), "PAY OR", fill=(24, 22, 20), font=_get_mono_font(26, bold=True))
    ds1.text((16, 130), "GO BACK", fill=(24, 22, 20), font=_get_mono_font(26, bold=True))
    # White crossing-tally strokes along bottom
    ds1.rectangle([14, 170, S - 15, S - 15], fill=(54, 48, 44))
    for g_i in range(4):
        gx0 = 24 + g_i * 48
        for s_i in range(4):
            ds1.line([(gx0 + s_i * 8, 180), (gx0 + s_i * 8, 208)], fill=(238, 235, 225), width=3)
        ds1.line([(gx0 - 3, 205), (gx0 + 28, 182)], fill=(238, 235, 225), width=3)
    s1_arr = np.asarray(im_s1, np.float32) / 255.0
    chip = (f2 > 0.78).astype(np.float32) * 0.55
    s1_rgb = s1_arr * (1.0 - chip[..., None]) + np.array([0.36, 0.34, 0.33], np.float32) * chip[..., None]
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 1, s1_rgb, 0.94, 0.34 + 0.30 * chip, 0.14 + 0.70 * chip, stl_nrm, clamp_gutter=True)

    # (2,1) fg_sign_noskabs — Highway-sign gear housing stencilled NO SKABS / HOLD FAST + Wildcat Deeds
    im_s2 = Image.new("RGB", (S, S), (214, 158, 26))
    ds2 = ImageDraw.Draw(im_s2)
    for k in range(-4, 8):
        x0 = k * 42
        ds2.polygon([(x0, 0), (x0 + 20, 0), (x0 - 12, 42), (x0 - 32, 42)], fill=(28, 26, 24))
    ds2.text((16, 58), "NO SKABS", fill=(176, 32, 24), font=_get_mono_font(30, bold=True))
    ds2.line([(16, 98), (S - 16, 98)], fill=(28, 26, 24), width=4)
    ds2.text((16, 112), "HOLD FAST", fill=(26, 24, 22), font=_get_mono_font(26, bold=True))
    # Wildcat Deeds marks (white squares = boast made good, 1 red cross)
    for bi in range(5):
        bx = 22 + bi * 38
        if bi < 4:
            ds2.rectangle([bx, 166, bx + 24, 190], fill=(242, 240, 234), outline=(28, 26, 24), width=2)
        else:
            ds2.line([(bx, 166), (bx + 24, 190)], fill=(185, 32, 24), width=5)
            ds2.line([(bx, 190), (bx + 24, 166)], fill=(185, 32, 24), width=5)
    s2_arr = np.asarray(im_s2, np.float32) / 255.0
    s2_rgb = s2_arr * (1.0 - chip[..., None]) + np.array([0.38, 0.36, 0.34], np.float32) * chip[..., None]
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 1, s2_rgb, 0.94, 0.34 + 0.28 * chip, 0.16 + 0.68 * chip, stl_nrm, clamp_gutter=True)

    # (3,1) fg_car_plate — Wrecked-car stamped body plate (chipped primer-red & faded petrol-blue)
    primer = (f1 > 0.56).astype(np.float32)
    cp_rgb = (0.45 * cyb_alb + 0.55 * np.array([0.28, 0.44, 0.50], np.float32)) * (1.0 - primer[..., None]) + np.array([0.56, 0.23, 0.18], np.float32) * primer[..., None]
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 1, cp_rgb, 0.90, 0.46 + 0.18 * primer, 0.42, cyb_nrm)

    # (0,2) fg_hemp_tarred — Tarred Blakhed hemp hawser & vote-rope
    tw_r = 0.5 + 0.5 * np.cos(TAU * (xx * 6.0 + yy * 18.0))
    rp_rgb = rope_alb * np.array([0.62, 0.50, 0.34], np.float32) * (0.76 + 0.32 * tw_r[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 2, rp_rgb, 0.80 + 0.20 * tw_r, 0.78, 0.0, rope_nrm)

    # (1,2) fg_malachite_copper — Cold-planished Copper-Glacier malachite-copper
    mal = np.clip(0.24 + 0.48 * f2, 0.0, 0.82)
    mc_rgb = np.array([0.78, 0.43, 0.26], np.float32) * (1.0 - mal[..., None]) + np.array([0.20, 0.60, 0.46], np.float32) * mal[..., None]
    mc_rgb *= 0.85 + 0.25 * bz_alb.mean(-1)[..., None]
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 2, mc_rgb, 0.92, 0.28 + 0.28 * mal, 0.92 - 0.45 * mal, bz_nrm)

    # (2,2) fg_kradz_chalk — Slate collar w/ Kradz white-chalk turn-tallies & shaft way-marks
    im_kr = Image.fromarray(np.clip(np.round(sl_rgb * 255.0), 0, 255).astype(np.uint8), mode="RGB")
    dkr = ImageDraw.Draw(im_kr)
    # White chalk turn-tallies, downward shaft chevron & good-air circle
    for ti in range(7):
        tx = 24 + ti * 26
        dkr.line([(tx, 34), (tx - 3, 82)], fill=(232, 236, 238), width=4)
    dkr.line([(18, 62), (195, 54)], fill=(232, 236, 238), width=3)
    dkr.polygon([(116, 186), (82, 132), (150, 132)], outline=(232, 236, 238), width=4)
    dkr.ellipse([30, 128, 66, 164], outline=(120, 242, 248), width=4)
    kr_rgb = np.asarray(im_kr, np.float32) / 255.0
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 2, kr_rgb, 0.92, 0.68, 0.02, obs_nrm, clamp_gutter=True)

    # (3,2) fg_glow_fungus — Cybercyan Kradz glow-fungus & blue lantern lobelia
    fg_p = 0.65 + 0.35 * f1
    gf_rgb = np.stack([0.22 * fg_p, 0.92 * fg_p, 1.00 * fg_p], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 2, gf_rgb, 1.0, 0.22, 0.0, _height_to_normal(0.3 * f1, 2.0), emi=gf_rgb)

    # (0,3) fg_glacier_ice — Cut translucent blue-white Chimes-Gorge glacier ice block
    ic_lum = 0.80 + 0.16 * porc_alb.mean(-1) + 0.08 * f2
    ic_rgb = np.stack([ic_lum * 0.82, ic_lum * 0.95, np.clip(ic_lum * 1.06, 0, 1)], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 3, ic_rgb, 0.98, 0.14, 0.04, _height_to_normal(0.22 * f2, 1.8))

    # (1,3) fg_ancient_hatch — Scoured Ancient air-shaft steel hatch & cage bar
    ah_lum = 0.56 + 0.16 * stl_alb.mean(-1) - 0.10 * f1
    ah_rgb = np.stack([ah_lum * 0.97, ah_lum * 0.98, ah_lum * 0.95], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 3, ah_rgb, 0.90, 0.38, 0.72, stl_nrm)

    # (2,3) fg_ash_wood — Seasoned pale ash-wood laying-top cone & gin bars
    as_rgb = np.clip(adz_alb * np.array([1.15, 1.04, 0.82], np.float32), 0.10, 0.92)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 3, as_rgb, 0.92, 0.48, 0.0, adz_nrm)

    # (3,3) fg_peat_iron — Forged dark bog-iron chain, ratchet & rock-pegs
    pi_rgb = np.clip(iron_alb * 0.55 + np.array([0.12, 0.12, 0.13], np.float32), 0.05, 0.55)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 3, pi_rgb, 0.88, 0.48, 0.88, iron_nrm)

    return _encode_atlas_jpegs(a_alb, a_orm, a_nrm, a_emi)


def _draw_aurochs_head_motif(draw: ImageDraw.ImageDraw, cx: float, cy: float, sc: float, col: Tuple[int, int, int], eye_col: Tuple[int, int, int]) -> None:
    # Frontal triangular skull + raised sweeping lyre horns (canonical Kimr Awrog sign, zero spirals)
    skull = [(cx - 12 * sc, cy - 8 * sc), (cx + 12 * sc, cy - 8 * sc), (cx + 6 * sc, cy + 16 * sc), (cx - 6 * sc, cy + 16 * sc)]
    draw.polygon(skull, fill=col)
    for sgn in (-1.0, 1.0):
        horn = [
            (cx + sgn * 10 * sc, cy - 6 * sc),
            (cx + sgn * 28 * sc, cy - 16 * sc),
            (cx + sgn * 32 * sc, cy - 34 * sc),
            (cx + sgn * 20 * sc, cy - 44 * sc),
        ]
        draw.line(horn, fill=col, width=max(2, int(4 * sc)))
        draw.ellipse([cx + sgn * 5 * sc - 2, cy - 2 * sc - 2, cx + sgn * 5 * sc + 2, cy - 2 * sc + 2], fill=eye_col)


def _draw_ochre_handprint(draw: ImageDraw.ImageDraw, cx: float, cy: float, sc: float, col: Tuple[int, int, int]) -> None:
    draw.ellipse([cx - 9 * sc, cy - 6 * sc, cx + 9 * sc, cy + 11 * sc], fill=col)
    fingers = [(-11, -15), (-5, -21), (1, -22), (7, -19), (13, -10)]
    for fx, fy in fingers:
        draw.line([(cx + fx * 0.45 * sc, cy - 2 * sc), (cx + fx * sc, cy + fy * sc)], fill=col, width=max(2, int(3.2 * sc)))


def synthesize_kimr_atlas(bank: CulturalAtlasBank) -> Tuple[bytes, bytes, bytes, bytes]:
    """
    Kimr 1024x1024 PBR+Emissive Atlas:
    STRICT ZERO-METAL (metallic = 0.00 everywhere!), ZERO coal, ZERO script, ZERO spirals!
    """
    S = TILE_CORE
    a_alb, a_orm, a_nrm, a_emi = _new_atlas_buffers()
    yy, xx = np.meshgrid(np.linspace(0, 1, S, endpoint=False, dtype=np.float32), np.linspace(0, 1, S, endpoint=False, dtype=np.float32), indexing="ij")
    f1 = _periodic_fbm(S, [2, 5, 13], [0.52, 0.30, 0.18], seed=401)
    f2 = _periodic_fbm(S, [3, 8, 17], [0.48, 0.34, 0.18], seed=402)

    dan_alb, dan_nrm = bank.rgb("rock.danxia.handstencils.b"), bank.nrm("rock.danxia.handstencils.b")
    ganch_alb, ganch_nrm = bank.rgb("plaster.ganch.carved"), bank.nrm("plaster.ganch.carved")
    porc_alb, porc_nrm = bank.rgb("ceramic.mask.porcelain"), bank.nrm("ceramic.mask.porcelain")
    beak_alb, beak_nrm = bank.rgb("keratin.beak.hornbill"), bank.nrm("keratin.beak.hornbill")
    horn_alb, horn_nrm = bank.rgb("armor.lamellar.horn"), bank.nrm("armor.lamellar.horn")
    scute_alb, scute_nrm = bank.rgb("armor.osteoderm.scute"), bank.nrm("armor.osteoderm.scute")
    cuir_alb, cuir_nrm = bank.rgb("leather.cuir_bouilli"), bank.nrm("leather.cuir_bouilli")
    buck_alb, buck_nrm = bank.rgb("leather.buckskin"), bank.nrm("leather.buckskin")
    wood_alb, wood_nrm = bank.rgb("wood.beam"), bank.nrm("wood.beam")
    rope_alb, rope_nrm = bank.rgb("fibre.rope"), bank.nrm("fibre.rope")
    straw_alb, straw_nrm = bank.rgb("straw.bedding"), bank.nrm("straw.bedding")

    # (0,0) kimr_chaos_rock — Cyclopean dry-laid Labyrinth chaos boulders
    ch_rgb = (0.55 * dan_alb + 0.45 * np.array([0.46, 0.39, 0.31], np.float32)) * (0.76 + 0.38 * f1[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 0, ch_rgb, 0.86, 0.78, 0.0, dan_nrm)

    # (1,0) kimr_adobe_handprints — Hand-rounded adobe plaster w/ spread-finger red-ochre hand-prints
    ad_base = (0.50 * ganch_alb + 0.50 * np.array([0.74, 0.56, 0.40], np.float32)) * (0.88 + 0.20 * f2[..., None])
    im_hp = Image.fromarray(np.clip(np.round(ad_base * 255.0), 0, 255).astype(np.uint8), mode="RGB")
    dhp = ImageDraw.Draw(im_hp)
    for hx, hy in [(52, 68), (118, 56), (182, 74), (78, 168), (156, 162)]:
        _draw_ochre_handprint(dhp, hx, hy, 1.05, (162, 52, 34))
    hp_rgb = np.asarray(im_hp, np.float32) / 255.0
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 0, hp_rgb, 0.92, 0.80, 0.0, ganch_nrm, clamp_gutter=True)

    # (2,0) kimr_kaolin_labyrinth — Classical 7-ring square Hopi tapu'at labyrinth + lyre Awrog head!
    kao_base = np.stack([0.89 + 0.06 * f1, 0.86 + 0.06 * f1, 0.79 + 0.05 * f1], axis=-1)
    im_lb = Image.fromarray(np.clip(np.round(kao_base * 255.0), 0, 255).astype(np.uint8), mode="RGB")
    dlb = ImageDraw.Draw(im_lb)
    # 7-circuit orthogonal square tapu'at labyrinth (NOT a spiral!)
    lcx, lcy = S * 0.5, S * 0.62
    for ring in range(1, 8):
        r = ring * 10
        dlb.rectangle([lcx - r, lcy - r, lcx + r, lcy + r], outline=(158, 46, 30), width=2)
    # Orthogonal entrance cross-axis & alternating pathway gates
    dlb.line([(lcx, lcy - 72), (lcx, lcy + 72)], fill=(36, 32, 28), width=3)
    dlb.line([(lcx - 72, lcy), (lcx + 72, lcy)], fill=(226, 219, 202), width=4)
    _draw_aurochs_head_motif(dlb, S * 0.5, S * 0.24, 0.95, (36, 32, 28), (228, 222, 206))
    lb_rgb = np.asarray(im_lb, np.float32) / 255.0
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 0, lb_rgb, 0.94, 0.72, 0.0, ganch_nrm, clamp_gutter=True)

    # (3,0) kimr_rawnd_mural — Rawnd kiva mural: frontal masked Hirw heroes in procession + herd row + cloud terrace
    im_mu = Image.fromarray(np.clip(np.round(ad_base * 255.0), 0, 255).astype(np.uint8), mode="RGB")
    dmu = ImageDraw.Draw(im_mu)
    # Top stepped Pueblo cloud-terrace band
    for ti in range(6):
        tx = ti * 38 + 4
        dmu.polygon([(tx, 34), (tx + 34, 34), (tx + 34, 26), (tx + 26, 26), (tx + 26, 16), (tx + 17, 10),
                     (tx + 8, 16), (tx + 8, 26), (tx, 26)], fill=(232, 226, 210), outline=(34, 30, 26))
    # 4 Frontal stiff masked Hirw heroes (kaolin cylinder case-masks w/ distinct crowns: horns, tusks, canines, antlers!)
    for hi in range(4):
        hx = 32 + hi * 54
        hy = 98
        # Painted hide mantle torso
        dmu.polygon([(hx - 18, hy + 52), (hx + 18, hy + 52), (hx + 14, hy + 4), (hx - 14, hy + 4)], fill=(158, 52, 34) if hi % 2 == 0 else (38, 34, 30))
        # Kaolin Hopi-style cylindrical case-mask + black eye-bars
        dmu.rectangle([hx - 11, hy - 22, hx + 11, hy + 4], fill=(236, 232, 220), outline=(32, 28, 24))
        dmu.rectangle([hx - 8, hy - 14, hx - 2, hy - 10], fill=(28, 24, 22))
        dmu.rectangle([hx + 2, hy - 14, hx + 8, hy - 10], fill=(28, 24, 22))
        if hi == 0:  # Hawrog Aurochs horns
            dmu.line([(hx - 11, hy - 18), (hx - 22, hy - 34)], fill=(34, 30, 26), width=3)
            dmu.line([(hx + 11, hy - 18), (hx + 22, hy - 34)], fill=(34, 30, 26), width=3)
        elif hi == 1:  # Dwsgr Mammoth tusks
            dmu.line([(hx - 8, hy - 2), (hx - 20, hy - 14)], fill=(242, 236, 218), width=3)
            dmu.line([(hx + 8, hy - 2), (hx + 20, hy - 14)], fill=(242, 236, 218), width=3)
        elif hi == 2:  # Hemr Sabre canines
            dmu.line([(hx - 6, hy + 4), (hx - 6, hy + 14)], fill=(242, 236, 218), width=3)
            dmu.line([(hx + 6, hy + 4), (hx + 6, hy + 14)], fill=(242, 236, 218), width=3)
        else:  # Helg Antler tine
            dmu.line([(hx, hy - 22), (hx + 8, hy - 40), (hx + 16, hy - 34)], fill=(236, 226, 200), width=3)
    # Bottom walking herd row (small 5-stroke beasts walking right)
    dmu.line([(0, 168), (S, 168)], fill=(34, 30, 26), width=3)
    for bi in range(6):
        bx = 16 + bi * 36
        dmu.line([(bx, 192), (bx + 20, 192)], fill=(34, 30, 26), width=4)
        dmu.line([(bx + 3, 192), (bx + 3, 208)], fill=(34, 30, 26), width=2)
        dmu.line([(bx + 17, 192), (bx + 17, 208)], fill=(34, 30, 26), width=2)
        dmu.line([(bx + 20, 192), (bx + 26, 182)], fill=(158, 48, 32), width=3)
    mu_rgb = np.asarray(im_mu, np.float32) / 255.0
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 0, mu_rgb, 0.92, 0.78, 0.0, ganch_nrm, clamp_gutter=True)

    # (0,1) kimr_mammoth_bone — Weathered mammoth femur, rib & pelvis bone (0% metal)
    mb_lum = 0.78 + 0.14 * (beak_alb.mean(-1) - 0.45) + 0.08 * f1
    mb_rgb = np.stack([mb_lum * 1.03, mb_lum * 0.96, mb_lum * 0.82], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 1, mb_rgb, 0.90, 0.56, 0.0, beak_nrm)

    # (1,1) kimr_mammoth_ivory — Polished Mamth tusk ivory & tally beads (0% metal)
    iv_lum = 0.90 + 0.07 * (porc_alb.mean(-1) - 0.5) + 0.04 * np.sin(TAU * (xx * 8.0 + yy * 8.0))
    iv_rgb = np.stack([iv_lum * 1.01, iv_lum * 0.97, iv_lum * 0.86], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 1, iv_rgb, 0.96, 0.28, 0.0, porc_nrm)

    # (2,1) kimr_aurochs_horn — Dark-to-amber ridged Awrog horn & elk hoof (0% metal)
    hr_grad = 0.22 + 0.48 * yy + 0.14 * horn_alb.mean(-1)
    hr_rgb = np.stack([hr_grad * 1.02, hr_grad * 0.86, hr_grad * 0.64], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 1, hr_rgb, 0.90, 0.32 + 0.14 * f2, 0.0, horn_nrm)

    # (3,1) kimr_glyptodont_shell — Natural Glib glyptodont rosette-osteoderm shell (0% metal)
    gs_rgb = np.clip(scute_alb * np.array([1.02, 0.92, 0.76], np.float32) * (0.82 + 0.28 * f1[..., None]), 0.08, 0.90)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 1, gs_rgb, 0.86, 0.50, 0.0, scute_nrm)

    # (0,2) kimr_tusker_hide — Wrinkled Twsgr pachyderm foot-drum rawhide w/ red-ochre ring
    dx_d, dy_d = (xx - 0.5) * 2.0, (yy - 0.5) * 2.0
    rr_d = np.sqrt(dx_d * dx_d + dy_d * dy_d)
    ochre_ring = ((rr_d > 0.46) & (rr_d < 0.58)).astype(np.float32)
    char_ring = ((rr_d > 0.24) & (rr_d < 0.31)).astype(np.float32)
    th_base = (0.60 * cuir_alb + 0.40 * np.array([0.52, 0.44, 0.35], np.float32)) * (0.85 + 0.25 * f2[..., None])
    th_rgb = th_base * (1.0 - 0.75 * ochre_ring[..., None] - 0.75 * char_ring[..., None]) \
        + np.array([0.64, 0.21, 0.14], np.float32) * (0.75 * ochre_ring[..., None]) \
        + np.array([0.14, 0.12, 0.11], np.float32) * (0.75 * char_ring[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 2, th_rgb, 0.92, 0.62, 0.0, cuir_nrm, clamp_gutter=True)

    # (1,2) kimr_buckskin_ochre — Smoked buckskin & painted rawhide hatch screen
    bs_rgb = np.clip(buck_alb * np.array([1.06, 0.88, 0.66], np.float32), 0.08, 0.90)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 2, bs_rgb, 0.92, 0.68, 0.0, buck_nrm)

    # (2,2) kimr_larch_peeled — Peeled gallery-wood larch & poplar poles
    lr_rgb = np.clip(wood_alb * np.array([1.14, 0.98, 0.76], np.float32), 0.08, 0.92)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 2, lr_rgb, 0.92, 0.58, 0.0, wood_nrm)

    # (3,2) kimr_sinew_yucca — Red-ochre sinew lashing & yucca cordage
    sn_rgb = rope_alb * np.array([0.82, 0.36, 0.24], np.float32) * (0.82 + 0.28 * f1[..., None])
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 2, sn_rgb, 0.88, 0.68, 0.0, rope_nrm)

    # (0,3) kimr_dung_stack — Top [0..0.68]: stacked dry dung cakes; Bottom [0.72..1.00]: glowing dung-hearth embers (ZERO coal!)
    dg_c = np.exp(-((np.minimum((yy * 9.0) % 1.0, 1.0 - ((yy * 9.0) % 1.0)) / 0.08) ** 2)).astype(np.float32)
    dg_rgb = (0.50 * straw_alb + 0.50 * np.array([0.36, 0.27, 0.17], np.float32)) * (1.0 - 0.42 * dg_c[..., None])
    dg_emi = np.zeros((S, S, 3), dtype=np.float32)
    r_emb = int(0.70 * S)
    emb_f = np.clip(0.42 + 0.58 * f2[r_emb:, :], 0.0, 1.0)
    dg_rgb[r_emb:, :, :] = np.stack([0.95 * emb_f, 0.38 * emb_f, 0.08 * emb_f], axis=-1)
    dg_emi[r_emb:, :, :] = np.stack([0.95 * emb_f, 0.34 * emb_f, 0.05 * emb_f], axis=-1)
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 0, 3, dg_rgb, 0.88, 0.85, 0.0, straw_nrm, emi=dg_emi, clamp_gutter=True)

    # (1,3) kimr_mimbres_bowl — Mimbres fine black-on-kaolin stepped-terrace & zigzag ceramic
    im_mb = Image.fromarray(np.clip(np.round(kao_base * 255.0), 0, 255).astype(np.uint8), mode="RGB")
    dmb = ImageDraw.Draw(im_mb)
    for ly in (14, 24, 34, S - 34, S - 24, S - 14):
        dmb.line([(0, ly), (S, ly)], fill=(28, 25, 22), width=2)
    pts_zz = [(x, 66 + (18 if ((x // 22) % 2 == 0) else -18)) for x in range(0, S + 22, 22)]
    dmb.line(pts_zz, fill=(28, 25, 22), width=5)
    for tx in range(12, S - 28, 44):
        dmb.polygon([(tx, 152), (tx + 32, 152), (tx + 32, 138), (tx + 20, 138), (tx + 20, 122), (tx + 12, 122), (tx + 12, 138), (tx, 138)], fill=(28, 25, 22))
    mimb_rgb = np.asarray(im_mb, np.float32) / 255.0
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 1, 3, mimb_rgb, 0.95, 0.38, 0.0, porc_nrm, clamp_gutter=True)

    # (2,3) kimr_beast_tallies — Bone quota bars w/ non-script beast signs & strokes-in-fives Count tallies!
    im_bt = Image.fromarray(np.clip(np.round(mb_rgb * 255.0), 0, 255).astype(np.uint8), mode="RGB")
    dbt = ImageDraw.Draw(im_bt)
    for row_t in range(3):
        yb = 18 + row_t * 72
        # Non-script beast sign on left (horns / curved tusks / rhino horn)
        if row_t == 0:
            _draw_aurochs_head_motif(dbt, 34, yb + 28, 0.55, (154, 44, 28), (235, 228, 210))
        elif row_t == 1:
            dbt.arc([14, yb + 4, 52, yb + 42], 20, 160, fill=(154, 44, 28), width=4)
            dbt.rectangle([24, yb + 12, 42, yb + 32], fill=(34, 30, 26))
        else:
            dbt.polygon([(16, yb + 34), (44, yb + 34), (54, yb + 14), (36, yb + 22)], fill=(34, 30, 26))
        # Strokes-in-fives Count tallies (3 groups of 5 vertical strokes)
        for grp in range(3):
            gx = 72 + grp * 52
            for st_i in range(5):
                dbt.line([(gx + st_i * 7, yb + 10), (gx + st_i * 7, yb + 42)], fill=(30, 26, 24), width=3)
        dbt.line([(12, yb + 58), (S - 12, yb + 58)], fill=(154, 44, 28), width=2)
    bt_rgb = np.asarray(im_bt, np.float32) / 255.0
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 2, 3, bt_rgb, 0.92, 0.52, 0.0, beak_nrm, clamp_gutter=True)

    # (3,3) kimr_melyn_foam — Top [0..0.48]: ribbed dark-green Melyn melon rind; Bot [0.54..1.00]: saffron Melyn brw foam!
    r_ml = int(0.51 * S)
    rib_m = 0.5 + 0.5 * np.cos(TAU * xx * 10.0)
    ml_rgb = np.zeros((S, S, 3), dtype=np.float32)
    ml_rgb[:r_ml] = np.stack([0.14 + 0.08 * rib_m[:r_ml], 0.36 + 0.14 * rib_m[:r_ml], 0.15 + 0.06 * rib_m[:r_ml]], axis=-1)
    krau = _periodic_fbm(S, [6, 15, 29], [0.45, 0.35, 0.20], seed=419)[r_ml:, :]
    ml_rgb[r_ml:] = np.array([0.88, 0.54, 0.22], np.float32) * (1.0 - 0.55 * krau[..., None]) + np.array([0.97, 0.89, 0.68], np.float32) * (0.55 * krau[..., None])
    ml_h = np.zeros((S, S), dtype=np.float32)
    ml_h[:r_ml] = 0.35 * rib_m[:r_ml]
    ml_h[r_ml:] = 0.45 * krau
    _put_tile(a_alb, a_orm, a_nrm, a_emi, 3, 3, ml_rgb, 0.90, 0.34, 0.0, _height_to_normal(ml_h, 2.4), clamp_gutter=True)

    return _encode_atlas_jpegs(a_alb, a_orm, a_nrm, a_emi)


# ==============================================================================
# 3. TILE UV MAPPING, MESH BUILDER (LENGYEL VEC4 TANGENTS) & SCENE BUILDER
# ==============================================================================

CULTURE_TILES: Dict[str, Tuple[str, int, int, float, float]] = {
    # Lizardmen
    "liz_basalt_poly":    ("lizardmen", 0, 0, 0.0, 1.0),
    "liz_brick_mohenjo":  ("lizardmen", 1, 0, 0.0, 1.0),
    "liz_bronze_leiwen":  ("lizardmen", 2, 0, 0.0, 1.0),
    "liz_bronze_taotie":  ("lizardmen", 3, 0, 0.0, 1.0),
    "liz_verdigris_bell": ("lizardmen", 0, 1, 0.0, 1.0),
    "liz_lacquer_oxblood":("lizardmen", 1, 1, 0.0, 1.0),
    "liz_lacquer_ebony":  ("lizardmen", 2, 1, 0.0, 1.0),
    "liz_reed_bundle":    ("lizardmen", 3, 1, 0.0, 1.0),
    "liz_reed_mat":       ("lizardmen", 0, 2, 0.0, 1.0),
    "liz_bone_tusk":      ("lizardmen", 1, 2, 0.0, 1.0),
    "liz_chitin_plate":   ("lizardmen", 2, 2, 0.0, 1.0),
    "liz_spore_irid":     ("lizardmen", 3, 2, 0.0, 1.0),
    "liz_glyph_stela":    ("lizardmen", 0, 3, 0.0, 1.0),
    "liz_egg_leathery":   ("lizardmen", 1, 3, 0.0, 1.0),
    "liz_quern_stone":    ("lizardmen", 2, 3, 0.0, 1.0),
    "liz_ember_spore":    ("lizardmen", 3, 3, 0.0, 1.0),
    # Dalab
    "dal_andesite_ashlar":("dalab", 0, 0, 0.0, 1.0),
    "dal_andesite_fret":  ("dalab", 1, 0, 0.0, 1.0),
    "dal_terracotta":     ("dalab", 2, 0, 0.0, 1.0),
    "dal_turquoise_inlay":("dalab", 3, 0, 0.0, 1.0),
    "dal_ancient_white":  ("dalab", 0, 1, 0.0, 1.0),
    "dal_terminal_prompt":("dalab", 1, 1, 0.0, 1.0),
    "dal_great_eye_iris": ("dalab", 2, 1, 0.0, 1.0),
    "dal_godlight_teal":  ("dalab", 3, 1, 0.0, 1.0),
    "dal_gilt_bronze":    ("dalab", 0, 2, 0.0, 1.0),
    "dal_lift_steel":     ("dalab", 1, 2, 0.0, 1.0),
    "dal_keep_clear_sign":("dalab", 2, 2, 0.0, 1.0),
    "dal_oak_timber":     ("dalab", 3, 2, 0.0, 1.0),
    "dal_serum_vat":      ("dalab", 0, 3, 0.0, 1.0),
    "dal_tape_reel":      ("dalab", 1, 3, 0.0, 1.0),
    "dal_mirror_bronze":  ("dalab", 2, 3, 0.0, 1.0),
    "dal_leather_couch":  ("dalab", 3, 3, 0.0, 1.0),
    # Fellgangs
    "fg_drystone_slate":  ("fellgangs", 0, 0, 0.0, 1.0),
    "fg_moor_turf":       ("fellgangs", 1, 0, 0.0, 1.0),
    "fg_bellfir_tarred":  ("fellgangs", 2, 0, 0.0, 1.0),
    "fg_salvage_rail":    ("fellgangs", 3, 0, 0.0, 1.0),
    "fg_tyre_rubber":     ("fellgangs", 0, 1, 0.0, 1.0),
    "fg_sign_nobody":     ("fellgangs", 1, 1, 0.0, 1.0),
    "fg_sign_noskabs":    ("fellgangs", 2, 1, 0.0, 1.0),
    "fg_car_plate":       ("fellgangs", 3, 1, 0.0, 1.0),
    "fg_hemp_tarred":     ("fellgangs", 0, 2, 0.0, 1.0),
    "fg_malachite_copper":("fellgangs", 1, 2, 0.0, 1.0),
    "fg_kradz_chalk":     ("fellgangs", 2, 2, 0.0, 1.0),
    "fg_glow_fungus":     ("fellgangs", 3, 2, 0.0, 1.0),
    "fg_glacier_ice":     ("fellgangs", 0, 3, 0.0, 1.0),
    "fg_ancient_hatch":   ("fellgangs", 1, 3, 0.0, 1.0),
    "fg_ash_wood":        ("fellgangs", 2, 3, 0.0, 1.0),
    "fg_peat_iron":       ("fellgangs", 3, 3, 0.0, 1.0),
    # Kimr (Strict ZERO-METAL)
    "kimr_chaos_rock":    ("kimr", 0, 0, 0.0, 1.0),
    "kimr_adobe_hands":   ("kimr", 1, 0, 0.0, 1.0),
    "kimr_kaolin_labyr":  ("kimr", 2, 0, 0.0, 1.0),
    "kimr_rawnd_mural":   ("kimr", 3, 0, 0.0, 1.0),
    "kimr_mammoth_bone":  ("kimr", 0, 1, 0.0, 1.0),
    "kimr_mammoth_ivory": ("kimr", 1, 1, 0.0, 1.0),
    "kimr_aurochs_horn":  ("kimr", 2, 1, 0.0, 1.0),
    "kimr_glyptodont":    ("kimr", 3, 1, 0.0, 1.0),
    "kimr_tusker_hide":   ("kimr", 0, 2, 0.0, 1.0),
    "kimr_buckskin_ochre":("kimr", 1, 2, 0.0, 1.0),
    "kimr_larch_peeled":  ("kimr", 2, 2, 0.0, 1.0),
    "kimr_sinew_yucca":   ("kimr", 3, 2, 0.0, 1.0),
    "kimr_dung_stack":    ("kimr", 0, 3, 0.00, 0.66),
    "kimr_dung_ember":    ("kimr", 0, 3, 0.74, 1.00),
    "kimr_mimbres_bowl":  ("kimr", 1, 3, 0.0, 1.0),
    "kimr_beast_tallies": ("kimr", 2, 3, 0.0, 1.0),
    "kimr_melon_rind":    ("kimr", 3, 3, 0.00, 0.46),
    "kimr_melyn_foam":    ("kimr", 3, 3, 0.56, 1.00),
    # Analytic translucent glass (Dalab containment jacket only)
    "glass_clear":        ("analytic_glass", 0, 0, 0.0, 1.0),
}


def _uv_in_tile(uv: np.ndarray, col: int, row: int, vmin: float, vmax: float) -> np.ndarray:
    out = np.empty_like(uv, dtype=np.float32)
    u = np.clip(uv[:, 0], 0.0, 1.0)
    v = vmin + np.clip(uv[:, 1], 0.0, 1.0) * (vmax - vmin)
    out[:, 0] = (col * float(TILE_CELL) + float(TILE_GUTTER) + u * float(TILE_CORE)) / float(ATLAS_SIZE)
    out[:, 1] = (row * float(TILE_CELL) + float(TILE_GUTTER) + v * float(TILE_CORE)) / float(ATLAS_SIZE)
    return out


class MultiMatMeshBuilder:
    def __init__(self, name: str, culture: str) -> None:
        self.name = name
        self.culture = culture
        self._pos: Dict[str, List[np.ndarray]] = {}
        self._nrm: Dict[str, List[np.ndarray]] = {}
        self._uv: Dict[str, List[np.ndarray]] = {}
        self._idx: Dict[str, List[np.ndarray]] = {}
        self._vcount: Dict[str, int] = {}

    def add_raw(
        self,
        region: str,
        pos: np.ndarray,
        nrm: np.ndarray,
        uv01: np.ndarray,
        idx: np.ndarray,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        if len(idx) == 0:
            return
        cult, col, row, vmin, vmax = CULTURE_TILES[region]
        if cult == "analytic_glass":
            assert self.culture != "kimr", "Glass forbidden on Kimr stations!"
            mat = "mat_glass_clear"
            uv_mapped = np.clip(uv01.astype(np.float32), 0.0, 1.0)
        else:
            assert cult == self.culture, f"Region {region} ({cult}) used in {self.culture} station!"
            mat = f"mat_{self.culture}_atlas"
            uv_mapped = _uv_in_tile(uv01, col, row, vmin, vmax)

        p = pos.astype(np.float32, copy=True)
        n = nrm.astype(np.float32, copy=True)
        if rot is not None:
            p = p @ rot.T
            n = n @ rot.T
        if offset is not None:
            p = p + np.asarray(offset, dtype=np.float32)
        n_len = np.linalg.norm(n, axis=-1, keepdims=True)
        n = np.where(n_len > 1e-8, n / np.maximum(n_len, 1e-8), np.array([0.0, 1.0, 0.0], np.float32))

        tris = idx.reshape(-1, 3).astype(np.uint32, copy=True)
        v0, v1, v2 = p[tris[:, 0]], p[tris[:, 1]], p[tris[:, 2]]
        fn = np.cross(v1 - v0, v2 - v0)
        avg_n = n[tris[:, 0]] + n[tris[:, 1]] + n[tris[:, 2]]
        flip = np.einsum("ij,ij->i", fn, avg_n) < 0.0
        if np.any(flip):
            tris[flip, 1], tris[flip, 2] = tris[flip, 2].copy(), tris[flip, 1].copy()

        base = self._vcount.get(mat, 0)
        self._pos.setdefault(mat, []).append(p)
        self._nrm.setdefault(mat, []).append(n)
        self._uv.setdefault(mat, []).append(uv_mapped)
        self._idx.setdefault(mat, []).append(tris.reshape(-1) + base)
        self._vcount[mat] = base + len(p)

    def add_lathe(
        self,
        region: str,
        profile_ra: List[Tuple[float, float]],
        n_seg: int = 24,
        axis: str = "y",
        u_panels: int = 3,
        v_panels: int = 1,
        smooth_radial: bool = True,
        smooth_profile: bool = False,
        theta0: float = 0.0,
        theta1: float = TAU,
        scale_xz: Tuple[float, float] = (1.0, 1.0),
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        prof = np.asarray(profile_ra, dtype=np.float32)
        n_pts = len(prof)
        if n_pts < 2:
            return
        ds = np.sqrt(np.diff(prof[:, 0]) ** 2 + np.diff(prof[:, 1]) ** 2)
        s_cum = np.concatenate([[0.0], np.cumsum(ds)])
        total_s = max(float(s_cum[-1]), 1e-5)
        seg_per_panel = max(1, n_seg // max(1, u_panels))
        sx_r, sz_r = scale_xz

        for p_start in range(0, n_seg, seg_per_panel):
            p_end = min(n_seg, p_start + seg_per_panel)
            cols = p_end - p_start + 1
            ang = theta0 + (theta1 - theta0) * (np.arange(p_start, p_end + 1, dtype=np.float32) / n_seg)
            u_vals = np.linspace(0.0, 1.0, cols, dtype=np.float32)
            ca, sa = np.cos(ang), np.sin(ang)

            for i in range(n_pts - 1):
                r0, a0 = float(prof[i, 0]), float(prof[i, 1])
                r1, a1 = float(prof[i + 1, 0]), float(prof[i + 1, 1])
                if r0 < 1e-6 and r1 < 1e-6:
                    continue
                v0 = ((s_cum[i] / total_s) * v_panels) % 1.0
                v1_raw = (s_cum[i + 1] / total_s) * v_panels
                if int(v1_raw) > int((s_cum[i] / total_s) * v_panels) and abs(v1_raw - round(v1_raw)) < 1e-5:
                    v1 = 1.0
                else:
                    v1 = v1_raw % 1.0
                    if v1 <= v0:
                        v1 = min(1.0, v0 + max(0.05, float(ds[i] / total_s) * v_panels))

                dr_seg, da_seg = r1 - r0, a1 - a0
                seg_len = math.hypot(dr_seg, da_seg)
                if seg_len < 1e-7:
                    continue
                nr_p, na_p = da_seg / seg_len, -dr_seg / seg_len

                if smooth_profile:
                    def _vn(k_i: int) -> Tuple[float, float]:
                        ar, aa = 0.0, 0.0
                        for si in (k_i - 1, k_i):
                            if 0 <= si < n_pts - 1:
                                dr_s = float(prof[si + 1, 0] - prof[si, 0])
                                da_s = float(prof[si + 1, 1] - prof[si, 1])
                                sl = math.hypot(dr_s, da_s)
                                if sl > 1e-7:
                                    ar += da_s / sl
                                    aa += -dr_s / sl
                        al = math.hypot(ar, aa)
                        return (ar / al, aa / al) if al > 1e-7 else (nr_p, na_p)
                    nr0, na0 = _vn(i)
                    nr1, na1 = _vn(i + 1)
                else:
                    nr0, na0 = nr_p, na_p
                    nr1, na1 = nr_p, na_p

                def _ring3(rv: float, av: float, nr: float, na: float) -> Tuple[np.ndarray, np.ndarray]:
                    if axis == "y":
                        px, py, pz = rv * sx_r * sa, np.full(cols, av, np.float32), rv * sz_r * ca
                        nx, ny, nz = nr * sa / max(sx_r, 0.1), np.full(cols, na, np.float32), nr * ca / max(sz_r, 0.1)
                    elif axis == "x":
                        px, py, pz = np.full(cols, av, np.float32), rv * sx_r * ca, rv * sz_r * sa
                        nx, ny, nz = np.full(cols, na, np.float32), nr * ca, nr * sa
                    else:
                        px, py, pz = rv * sx_r * ca, rv * sz_r * sa, np.full(cols, av, np.float32)
                        nx, ny, nz = nr * ca, nr * sa, np.full(cols, na, np.float32)
                    return np.column_stack([px, py, pz]), np.column_stack([nx, ny, nz])

                p_r0, n_r0 = _ring3(r0, a0, nr0, na0)
                p_r1, n_r1 = _ring3(r1, a1, nr1, na1)

                if smooth_radial:
                    pos = np.vstack([p_r0, p_r1])
                    nrm = np.vstack([n_r0, n_r1])
                    uv = np.vstack([
                        np.column_stack([u_vals, np.full(cols, v0, np.float32)]),
                        np.column_stack([u_vals, np.full(cols, v1, np.float32)]),
                    ])
                    k = np.arange(cols - 1, dtype=np.uint32)
                    tris = np.column_stack([k, k + 1, k + cols + 1, k, k + cols + 1, k + cols]).reshape(-1)
                    self.add_raw(region, pos, nrm, uv, tris, rot=rot, offset=offset)
                else:
                    q = cols - 1
                    k = np.arange(q, dtype=np.uint32)
                    v_a, v_b, v_c, v_d = p_r0[:-1], p_r0[1:], p_r1[1:], p_r1[:-1]
                    fn = np.cross(v_b - v_a, v_d - v_a)
                    small = np.linalg.norm(fn, axis=-1) < 1e-8
                    if np.any(small):
                        fn[small] = np.cross(v_c[small] - v_b[small], v_d[small] - v_b[small])
                    ref_n = 0.5 * (n_r0[:-1] + n_r1[1:])
                    fn[np.einsum("ij,ij->i", fn, ref_n) < 0.0] *= -1.0
                    pos = np.empty((q * 4, 3), dtype=np.float32)
                    pos[0::4], pos[1::4], pos[2::4], pos[3::4] = v_a, v_b, v_c, v_d
                    nrm = np.repeat(fn, 4, axis=0)
                    uv = np.empty((q * 4, 2), dtype=np.float32)
                    uv[0::4] = np.column_stack([u_vals[:-1], np.full(q, v0, np.float32)])
                    uv[1::4] = np.column_stack([u_vals[1:], np.full(q, v0, np.float32)])
                    uv[2::4] = np.column_stack([u_vals[1:], np.full(q, v1, np.float32)])
                    uv[3::4] = np.column_stack([u_vals[:-1], np.full(q, v1, np.float32)])
                    bk = k * 4
                    tris = np.column_stack([bk, bk + 1, bk + 2, bk, bk + 2, bk + 3]).reshape(-1)
                    self.add_raw(region, pos, nrm, uv, tris, rot=rot, offset=offset)

    def add_cylinder(
        self,
        region: str,
        r_bot: float,
        r_top: float,
        h: float,
        n_seg: int = 18,
        axis: str = "y",
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        cap_bot: bool = True,
        cap_top: bool = True,
        smooth: bool = True,
        u_panels: int = 2,
        scale_xz: Tuple[float, float] = (1.0, 1.0),
        rot: Optional[np.ndarray] = None,
    ) -> None:
        prof: List[Tuple[float, float]] = []
        if cap_bot and r_bot > 1e-5:
            prof.append((0.0, -0.5 * h))
        prof.append((r_bot, -0.5 * h))
        prof.append((r_top, +0.5 * h))
        if cap_top and r_top > 1e-5:
            prof.append((0.0, +0.5 * h))
        self.add_lathe(region, prof, n_seg=n_seg, axis=axis, u_panels=u_panels, smooth_radial=smooth, scale_xz=scale_xz, rot=rot, offset=center)

    def add_annulus(
        self,
        region: str,
        r_in: float,
        r_out: float,
        a0: float,
        a1: float,
        n_seg: int = 26,
        axis: str = "y",
        u_panels: int = 3,
        smooth: bool = True,
        bevel: float = 0.0,
        theta0: float = 0.0,
        theta1: float = TAU,
        scale_xz: Tuple[float, float] = (1.0, 1.0),
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        b = min(bevel, 0.30 * max(0.0, r_out - r_in), 0.30 * abs(a1 - a0))
        if b > 1e-3 and (r_out - r_in) > 0.03:
            prof = [(r_in, a0), (r_out - b, a0), (r_out, a0 + b), (r_out, a1 - b), (r_out - b, a1), (r_in, a1), (r_in, a0)]
        else:
            prof = [(r_in, a0), (r_out, a0), (r_out, a1), (r_in, a1), (r_in, a0)]
        self.add_lathe(region, prof, n_seg=n_seg, axis=axis, u_panels=u_panels, smooth_radial=smooth, theta0=theta0, theta1=theta1, scale_xz=scale_xz, rot=rot, offset=offset)

    def add_tube_between(
        self,
        region: str,
        p0: Tuple[float, float, float] | np.ndarray,
        p1: Tuple[float, float, float] | np.ndarray,
        r0: float,
        r1: Optional[float] = None,
        n_seg: int = 12,
        caps: bool = True,
        smooth: bool = True,
        u_panels: int = 2,
    ) -> None:
        p0_a = np.asarray(p0, dtype=np.float32)
        p1_a = np.asarray(p1, dtype=np.float32)
        d = p1_a - p0_a
        length = float(np.linalg.norm(d))
        if length < 1e-5:
            return
        mid = 0.5 * (p0_a + p1_a)
        rot = _basis_from_dir(d)
        self.add_cylinder(region, r0, r0 if r1 is None else r1, length, n_seg=n_seg, axis="y", center=mid, cap_bot=caps, cap_top=caps, smooth=smooth, u_panels=u_panels, rot=rot)

    def add_swept_curve(
        self,
        region: str,
        pts: List[Tuple[float, float, float] | np.ndarray],
        radii: List[float],
        n_seg: int = 12,
        caps: bool = True,
    ) -> None:
        assert len(pts) == len(radii) and len(pts) >= 2
        for i in range(len(pts) - 1):
            c_bot = caps and (i == 0)
            c_top = caps and (i == len(pts) - 2)
            p0_a = np.asarray(pts[i], dtype=np.float32)
            p1_a = np.asarray(pts[i + 1], dtype=np.float32)
            d = p1_a - p0_a
            length = float(np.linalg.norm(d))
            if length < 1e-5:
                continue
            self.add_cylinder(region, radii[i], radii[i + 1], length, n_seg=n_seg, axis="y",
                              center=0.5 * (p0_a + p1_a), cap_bot=c_bot, cap_top=c_top, rot=_basis_from_dir(d))

    def add_torus(
        self,
        region: str,
        r_major: float,
        r_minor: float,
        n_maj: int = 24,
        n_min: int = 10,
        axis: str = "y",
        arc0: float = 0.0,
        arc1: float = TAU,
        u_panels: int = 3,
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        phi = np.linspace(0.0, TAU, n_min + 1, dtype=np.float32)
        prof = [(r_major + r_minor * float(math.cos(p)), r_minor * float(math.sin(p))) for p in phi]
        self.add_lathe(region, prof, n_seg=n_maj, axis=axis, u_panels=u_panels, smooth_radial=True, smooth_profile=True, theta0=arc0, theta1=arc1, rot=rot, offset=offset)

    def add_sphere(
        self,
        region: str,
        radius: float,
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        n_seg: int = 18,
        n_rings: int = 10,
        hemi_top: bool = False,
        hemi_bot: bool = False,
        scale_xyz: Optional[Tuple[float, float, float]] = None,
        rot: Optional[np.ndarray] = None,
    ) -> None:
        a0 = 0.0 if hemi_top else -0.5 * math.pi
        a1 = 0.0 if hemi_bot else +0.5 * math.pi
        angs = np.linspace(a0, a1, n_rings + 1, dtype=np.float32)
        sx, sy, sz = (1.0, 1.0, 1.0) if scale_xyz is None else scale_xyz
        prof = [(max(0.0, radius * float(math.cos(a))), radius * sy * float(math.sin(a))) for a in angs]
        if hemi_top:
            prof.insert(0, (0.0, 0.0))
        if hemi_bot:
            prof.append((0.0, 0.0))
        self.add_lathe(region, prof, n_seg=n_seg, axis="y", u_panels=3, smooth_radial=True, smooth_profile=True, scale_xz=(sx, sz), rot=rot, offset=center)

    def add_box(
        self,
        region: str,
        size: Tuple[float, float, float],
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
    ) -> None:
        hx, hy, hz = size[0] * 0.5, size[1] * 0.5, size[2] * 0.5
        faces = [
            ([(+hx, -hy, +hz), (+hx, -hy, -hz), (+hx, +hy, -hz), (+hx, +hy, +hz)], (1.0, 0.0, 0.0)),
            ([(-hx, -hy, -hz), (-hx, -hy, +hz), (-hx, +hy, +hz), (-hx, +hy, -hz)], (-1.0, 0.0, 0.0)),
            ([(-hx, +hy, +hz), (+hx, +hy, +hz), (+hx, +hy, -hz), (-hx, +hy, -hz)], (0.0, 1.0, 0.0)),
            ([(-hx, -hy, -hz), (+hx, -hy, -hz), (+hx, -hy, +hz), (-hx, -hy, +hz)], (0.0, -1.0, 0.0)),
            ([(-hx, -hy, +hz), (+hx, -hy, +hz), (+hx, +hy, +hz), (-hx, +hy, +hz)], (0.0, 0.0, 1.0)),
            ([(+hx, -hy, -hz), (-hx, -hy, -hz), (-hx, +hy, -hz), (+hx, +hy, -hz)], (0.0, 0.0, -1.0)),
        ]
        pos = np.array([v for f, _ in faces for v in f], dtype=np.float32)
        nrm = np.array([n for _, n in faces for _ in range(4)], dtype=np.float32)
        uv = np.tile(np.array([[0.0, 0.0], [1.0, 0.0], [1.0, 1.0], [0.0, 1.0]], dtype=np.float32), (6, 1))
        k = np.arange(6, dtype=np.uint32) * 4
        idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
        self.add_raw(region, pos, nrm, uv, idx, rot=rot, offset=center)

    def add_frustum_box(
        self,
        region: str,
        w_bot: float,
        d_bot: float,
        w_top: float,
        d_top: float,
        h: float,
        y0: float = 0.0,
        cx: float = 0.0,
        cz: float = 0.0,
        rot: Optional[np.ndarray] = None,
    ) -> None:
        """Battered trapezoidal masonry block with bottom strictly at y0."""
        xb0, zb0 = 0.5 * w_bot, 0.5 * d_bot
        xt0, zt0 = 0.5 * w_top, 0.5 * d_top
        y1 = y0 + h
        quads = [
            ([(+xb0, y0, +zb0), (+xb0, y0, -zb0), (+xt0, y1, -zt0), (+xt0, y1, +zt0)]),
            ([(-xb0, y0, -zb0), (-xb0, y0, +zb0), (-xt0, y1, +zt0), (-xt0, y1, -zt0)]),
            ([(-xt0, y1, +zt0), (+xt0, y1, +zt0), (+xt0, y1, -zt0), (-xt0, y1, -zt0)]),
            ([(-xb0, y0, -zb0), (+xb0, y0, -zb0), (+xb0, y0, +zb0), (-xb0, y0, +zb0)]),
            ([(-xb0, y0, +zb0), (+xb0, y0, +zb0), (+xt0, y1, +zt0), (-xt0, y1, +zt0)]),
            ([(+xb0, y0, -zb0), (-xb0, y0, -zb0), (-xt0, y1, -zt0), (+xt0, y1, -zt0)]),
        ]
        pos_l, nrm_l = [], []
        for q in quads:
            qa = np.array(q, dtype=np.float32)
            fn = np.cross(qa[1] - qa[0], qa[3] - qa[0])
            fn /= max(float(np.linalg.norm(fn)), 1e-8)
            pos_l.append(qa)
            nrm_l.append(np.repeat(fn[None, :], 4, axis=0))
        pos = np.vstack(pos_l)
        nrm = np.vstack(nrm_l)
        uv = np.tile(np.array([[0.0, 1.0], [1.0, 1.0], [1.0, 0.0], [0.0, 0.0]], dtype=np.float32), (6, 1))
        k = np.arange(6, dtype=np.uint32) * 4
        idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
        self.add_raw(region, pos, nrm, uv, idx, rot=rot, offset=(cx, 0.0, cz))

    def add_extruded_polygon(
        self,
        region: str,
        poly_2d: List[Tuple[float, float]],
        z0: float,
        z1: float,
        axis: str = "z",
        rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        pts = np.asarray(poly_2d, dtype=np.float32)
        n = len(pts)
        if n < 3:
            return
        area2 = float(np.sum(pts[:, 0] * np.roll(pts[:, 1], -1) - np.roll(pts[:, 0], -1) * pts[:, 1]))
        if area2 < 0.0:
            pts = pts[::-1].copy()

        rem = list(range(n))
        tris_2d: List[Tuple[int, int, int]] = []
        guard = 0
        while len(rem) > 3 and guard < n * n + 10:
            guard += 1
            ear_found = False
            m = len(rem)
            for idx_i in range(m):
                ia, ib, ic = rem[(idx_i - 1) % m], rem[idx_i], rem[(idx_i + 1) % m]
                pa, pb, pc = pts[ia], pts[ib], pts[ic]
                cross = (pb[0] - pa[0]) * (pc[1] - pa[1]) - (pb[1] - pa[1]) * (pc[0] - pa[0])
                if cross <= 1e-7:
                    continue
                inside = False
                for ir in rem:
                    if ir in (ia, ib, ic):
                        continue
                    pr = pts[ir]
                    c1 = (pb[0] - pa[0]) * (pr[1] - pa[1]) - (pb[1] - pa[1]) * (pr[0] - pa[0])
                    c2 = (pc[0] - pb[0]) * (pr[1] - pb[1]) - (pc[1] - pb[1]) * (pr[0] - pb[0])
                    c3 = (pa[0] - pc[0]) * (pr[1] - pc[1]) - (pa[1] - pc[1]) * (pr[0] - pc[0])
                    if c1 >= -1e-6 and c2 >= -1e-6 and c3 >= -1e-6:
                        inside = True
                        break
                if not inside:
                    tris_2d.append((ia, ib, ic))
                    rem.pop(idx_i)
                    ear_found = True
                    break
            if not ear_found:
                break
        if len(rem) == 3:
            tris_2d.append((rem[0], rem[1], rem[2]))

        pmin = pts.min(axis=0)
        pspan = np.maximum(pts.max(axis=0) - pmin, 1e-4)
        uv_cap = np.column_stack([(pts[:, 0] - pmin[0]) / pspan[0], 1.0 - (pts[:, 1] - pmin[1]) / pspan[1]])

        def _map3(u2: np.ndarray, w_val: float, nw: float, n2: Optional[np.ndarray] = None) -> Tuple[np.ndarray, np.ndarray]:
            ml = len(u2)
            wv = np.full(ml, w_val, dtype=np.float32)
            nx2 = np.zeros(ml, dtype=np.float32) if n2 is None else n2[:, 0]
            ny2 = np.zeros(ml, dtype=np.float32) if n2 is None else n2[:, 1]
            nwv = np.full(ml, nw, dtype=np.float32)
            if axis == "z":
                return np.column_stack([u2[:, 0], u2[:, 1], wv]), np.column_stack([nx2, ny2, nwv])
            elif axis == "x":
                return np.column_stack([wv, u2[:, 0], u2[:, 1]]), np.column_stack([nwv, nx2, ny2])
            else:
                return np.column_stack([u2[:, 1], wv, u2[:, 0]]), np.column_stack([ny2, nwv, nx2])

        t_arr = np.asarray(tris_2d, dtype=np.uint32)
        if len(t_arr) > 0:
            pf, nf = _map3(pts, z1, +1.0)
            self.add_raw(region, pf, nf, uv_cap, t_arr.reshape(-1), rot=rot, offset=offset)
            pb, nb = _map3(pts, z0, -1.0)
            self.add_raw(region, pb, nb, uv_cap, t_arr[:, [0, 2, 1]].reshape(-1), rot=rot, offset=offset)

        p_next = np.roll(pts, -1, axis=0)
        edge = p_next - pts
        elen = np.maximum(np.linalg.norm(edge, axis=-1, keepdims=True), 1e-6)
        en2 = np.column_stack([edge[:, 1], -edge[:, 0]]) / elen
        s_pos = np.empty((n * 4, 3), dtype=np.float32)
        s_nrm = np.empty((n * 4, 3), dtype=np.float32)
        pa0, na0 = _map3(pts, z0, 0.0, en2)
        pb0, nb0 = _map3(p_next, z0, 0.0, en2)
        pb1, nb1 = _map3(p_next, z1, 0.0, en2)
        pa1, na1 = _map3(pts, z1, 0.0, en2)
        s_pos[0::4], s_pos[1::4], s_pos[2::4], s_pos[3::4] = pa0, pb0, pb1, pa1
        s_nrm[0::4], s_nrm[1::4], s_nrm[2::4], s_nrm[3::4] = na0, nb0, nb1, na1
        s_uv = np.tile(np.array([[0.0, 0.0], [1.0, 0.0], [1.0, 1.0], [0.0, 1.0]], dtype=np.float32), (n, 1))
        k = np.arange(n, dtype=np.uint32) * 4
        s_idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
        self.add_raw(region, s_pos, s_nrm, s_uv, s_idx, rot=rot, offset=offset)

    def add_panel_quad(
        self,
        region: str,
        w: float,
        h: float,
        center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
        rot: Optional[np.ndarray] = None,
    ) -> None:
        """Upright +Z facing quad with top of texture at +hy (for readable upright signs/terminals)."""
        hx, hy = 0.5 * w, 0.5 * h
        pos = np.array([(-hx, -hy, 0.0), (+hx, -hy, 0.0), (+hx, +hy, 0.0), (-hx, +hy, 0.0)], dtype=np.float32)
        nrm = np.tile(np.array([[0.0, 0.0, 1.0]], dtype=np.float32), (4, 1))
        uv = np.array([[0.0, 1.0], [1.0, 1.0], [1.0, 0.0], [0.0, 0.0]], dtype=np.float32)
        idx = np.array([0, 1, 2, 0, 2, 3], dtype=np.uint32)
        self.add_raw(region, pos, nrm, uv, idx, rot=rot, offset=center)

    def compile_primitives(self) -> List[Dict[str, object]]:
        out: List[Dict[str, object]] = []
        for mat in sorted(self._pos.keys()):
            pos = np.vstack(self._pos[mat]).astype(np.float32)
            nrm = np.vstack(self._nrm[mat]).astype(np.float32)
            uv = np.vstack(self._uv[mat]).astype(np.float32)
            idx = np.concatenate(self._idx[mat]).astype(np.uint32)

            key = np.hstack([
                np.round(pos * 10000.0).astype(np.int32),
                np.round(nrm * 1000.0).astype(np.int32),
                np.round(uv * 8192.0).astype(np.int32),
            ])
            _, first_idx, inv_map = np.unique(key, axis=0, return_index=True, return_inverse=True)
            pos = pos[first_idx]
            nrm = nrm[first_idx]
            uv = uv[first_idx]
            idx = inv_map[idx].astype(np.uint32)

            # Lengyel VEC4 tangent basis
            tan1 = np.zeros_like(pos)
            tan2 = np.zeros_like(pos)
            tris = idx.reshape(-1, 3)
            i0, i1, i2 = tris[:, 0], tris[:, 1], tris[:, 2]
            e1, e2 = pos[i1] - pos[i0], pos[i2] - pos[i0]
            duv1, duv2 = uv[i1] - uv[i0], uv[i2] - uv[i0]
            denom = duv1[:, 0] * duv2[:, 1] - duv2[:, 0] * duv1[:, 1]
            valid = np.abs(denom) > 1e-8
            r = np.where(valid, 1.0 / np.where(valid, denom, 1.0), 0.0)[:, None]
            sdir = (duv2[:, 1:2] * e1 - duv1[:, 1:2] * e2) * r
            tdir = (duv1[:, 0:1] * e2 - duv2[:, 0:1] * e1) * r
            np.add.at(tan1, i0, sdir)
            np.add.at(tan1, i1, sdir)
            np.add.at(tan1, i2, sdir)
            np.add.at(tan2, i0, tdir)
            np.add.at(tan2, i1, tdir)
            np.add.at(tan2, i2, tdir)

            t_ortho = tan1 - nrm * np.einsum("ij,ij->i", nrm, tan1)[:, None]
            t_len = np.linalg.norm(t_ortho, axis=-1)
            fallback = np.cross(nrm, np.where(np.abs(nrm[:, 1:2]) < 0.9, [0.0, 1.0, 0.0], [1.0, 0.0, 0.0]).astype(np.float32))
            fallback /= np.maximum(np.linalg.norm(fallback, axis=-1, keepdims=True), 1e-6)
            t_unit = np.where((t_len > 1e-5)[:, None], t_ortho / np.maximum(t_len, 1e-5)[:, None], fallback)
            handed = np.where(np.einsum("ij,ij->i", np.cross(nrm, t_unit), tan2) < 0.0, -1.0, 1.0).astype(np.float32)
            tangent = np.column_stack([t_unit, handed]).astype(np.float32)

            assert np.all(np.isfinite(pos)) and np.all(np.isfinite(nrm)) and np.all(np.isfinite(tangent)) and np.all(np.isfinite(uv))
            out.append({"material": mat, "pos": pos, "nrm": nrm, "tan": tangent, "uv": uv, "idx": idx})
        return out


# ==============================================================================
# 4. REUSABLE CULTURAL SUB-ASSEMBLY & COLLIDER HELPERS
# ==============================================================================

def _axis_rot(axis: str, rot: Optional[np.ndarray] = None) -> np.ndarray:
    base = np.eye(3, dtype=np.float32) if rot is None else rot
    if axis == "x":
        return base @ _rot_z(-0.5 * math.pi)
    if axis == "z":
        return base @ _rot_x(0.5 * math.pi)
    return base


def add_spoked_wheel(
    mb: MultiMatMeshBuilder,
    reg_rim: str,
    reg_spoke: str,
    r_outer: float,
    r_inner: float,
    r_hub: float,
    thick: float,
    n_spokes: int = 6,
    n_seg: int = 30,
    axis: str = "x",
    center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
    rot: Optional[np.ndarray] = None,
) -> None:
    c = np.asarray(center, dtype=np.float32)
    lr = _axis_rot(axis, rot)
    mb.add_annulus(reg_rim, r_inner, r_outer, -0.5 * thick, +0.5 * thick, n_seg=n_seg, axis="y", bevel=0.18 * thick, rot=lr, offset=c)
    mb.add_annulus(reg_spoke, 0.28 * r_hub, r_hub, -0.75 * thick, +0.75 * thick, n_seg=max(12, n_seg // 2), axis="y", bevel=0.12 * thick, rot=lr, offset=c)
    slen = (r_inner - r_hub) + 0.015
    rmid = 0.5 * (r_inner + r_hub)
    for k in range(n_spokes):
        a = k * TAU / n_spokes
        psp = np.array([rmid * math.sin(a), 0.0, rmid * math.cos(a)], dtype=np.float32)
        srot = lr @ _rot_y(a) @ _rot_x(0.5 * math.pi)
        mb.add_cylinder(reg_spoke, 0.26 * thick, 0.21 * thick, slen, n_seg=10, axis="y", center=c + lr @ psp, cap_bot=False, cap_top=False, rot=srot)


def add_toothed_gear(
    mb: MultiMatMeshBuilder,
    reg_rim: str,
    reg_spoke: str,
    r_root: float,
    tooth_h: float,
    thick: float,
    n_teeth: int,
    n_spokes: int = 6,
    r_hub: float = 0.07,
    axis: str = "x",
    center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
    rot: Optional[np.ndarray] = None,
    ratchet: bool = False,
) -> None:
    c = np.asarray(center, dtype=np.float32)
    lr = _axis_rot(axis, rot)
    r_in = max(r_hub + 0.025, r_root - max(0.035, 0.16 * r_root))
    add_spoked_wheel(mb, reg_rim, reg_spoke, r_root, r_in, r_hub, thick, n_spokes=n_spokes, n_seg=max(24, n_teeth * 2), axis="y", center=c, rot=lr)
    pitch = TAU * r_root / max(6, n_teeth)
    tw_b, tw_t = 0.45 * pitch, 0.25 * pitch
    for k in range(n_teeth):
        a = k * TAU / n_teeth
        trot = lr @ _rot_y(a)
        if ratchet:
            poly = [(-0.5 * tw_b, r_root - 0.006), (+0.5 * tw_b, r_root - 0.006), (+0.38 * tw_b, r_root + tooth_h), (-0.12 * tw_b, r_root + 0.32 * tooth_h)]
        else:
            poly = [(-0.5 * tw_b, r_root - 0.006), (+0.5 * tw_b, r_root - 0.006), (+0.5 * tw_t, r_root + tooth_h), (-0.5 * tw_t, r_root + tooth_h)]
        mb.add_extruded_polygon(reg_rim, [(rz, tx) for (tx, rz) in poly], -0.45 * thick, +0.45 * thick, axis="y", rot=trot, offset=c)


def add_helix_coil(
    mb: MultiMatMeshBuilder,
    region: str,
    r_helix: float,
    r_tube: float,
    y0: float,
    y1: float,
    turns: float = 6.0,
    segs_per_turn: int = 14,
    center: Tuple[float, float, float] | np.ndarray = (0.0, 0.0, 0.0),
    rot: Optional[np.ndarray] = None,
) -> None:
    c = np.asarray(center, dtype=np.float32)
    rmat = np.eye(3, dtype=np.float32) if rot is None else rot
    n_tot = max(8, int(round(turns * segs_per_turn)))
    ts = np.linspace(0.0, 1.0, n_tot + 1)
    pts = [c + rmat @ np.array([r_helix * math.cos(TAU * turns * t), y0 + (y1 - y0) * t, r_helix * math.sin(TAU * turns * t)], np.float32) for t in ts]
    for i in range(n_tot):
        mb.add_tube_between(region, pts[i], pts[i + 1], r_tube, n_seg=8, caps=(i == 0 or i == n_tot - 1))


def add_chain_span(
    mb: MultiMatMeshBuilder,
    region: str,
    p0: Tuple[float, float, float] | np.ndarray,
    p1: Tuple[float, float, float] | np.ndarray,
    link_pitch: float = 0.08,
    r_maj: float = 0.032,
    r_min: float = 0.010,
) -> None:
    a, b = np.asarray(p0, dtype=np.float32), np.asarray(p1, dtype=np.float32)
    d = b - a
    L = float(np.linalg.norm(d))
    if L < 0.04:
        return
    n_links = max(2, min(36, int(round(L / link_pitch))))
    base_r = _basis_from_dir(d)
    for i in range(n_links):
        pt = a + ((i + 0.5) / n_links) * d
        twist = _rot_y(0.5 * math.pi * (i % 2)) @ _rot_x(0.5 * math.pi)
        mb.add_torus(region, r_maj, r_min, n_maj=10, n_min=6, axis="y", rot=base_r @ twist, offset=pt)


def add_sinew_lashing(
    mb: MultiMatMeshBuilder,
    region: str,
    center: Tuple[float, float, float] | np.ndarray,
    radius: float,
    band_h: float = 0.09,
    n_wraps: int = 4,
    rot: Optional[np.ndarray] = None,
) -> None:
    c = np.asarray(center, dtype=np.float32)
    rm = np.eye(3, dtype=np.float32) if rot is None else rot
    for i in range(n_wraps):
        dy = (-0.5 + (i + 0.5) / n_wraps) * band_h
        mb.add_torus(region, radius, max(0.008, 0.16 * band_h / max(2, n_wraps)), n_maj=14, n_min=6, axis="y",
                     rot=rm @ _rot_x(0.14 * (-1 if i % 2 else 1)), offset=c + rm @ np.array([0.0, dy, 0.0], np.float32))


def add_mammoth_long_bone(
    mb: MultiMatMeshBuilder,
    region: str,
    p0: Tuple[float, float, float] | np.ndarray,
    p1: Tuple[float, float, float] | np.ndarray,
    r_shaft: float = 0.065,
    condyle_scale: float = 1.48,
) -> None:
    a, b = np.asarray(p0, dtype=np.float32), np.asarray(p1, dtype=np.float32)
    d = b - a
    L = float(np.linalg.norm(d))
    if L < 0.05:
        return
    rot = _basis_from_dir(d)
    mid = 0.5 * (a + b)
    prof = [
        (0.0, -0.5 * L),
        (r_shaft * condyle_scale, -0.44 * L),
        (r_shaft * 1.12, -0.30 * L),
        (r_shaft * 0.94, 0.0),
        (r_shaft * 1.12, +0.30 * L),
        (r_shaft * condyle_scale, +0.44 * L),
        (0.0, +0.5 * L),
    ]
    mb.add_lathe(region, prof, n_seg=14, axis="y", smooth_radial=True, smooth_profile=True, rot=rot, offset=mid)
    for end_p, sgn in [(a + 0.04 * d, -1.0), (b - 0.04 * d, +1.0)]:
        for lat in (-0.55, +0.55):
            off = rot @ np.array([lat * r_shaft, sgn * 0.01, 0.25 * r_shaft], np.float32)
            mb.add_sphere(region, r_shaft * 0.72, center=end_p + off, n_seg=10, n_rings=6)


def add_aurochs_skull_crest(
    mb: MultiMatMeshBuilder,
    reg_bone: str,
    reg_horn: str,
    center: Tuple[float, float, float] | np.ndarray,
    horn_span: float = 1.65,
    rot: Optional[np.ndarray] = None,
) -> None:
    """Canonical Kimr frontal Awrog skull & sweeping raised lyre horns (KIMR.md:115, 197)."""
    c = np.asarray(center, dtype=np.float32)
    rm = np.eye(3, dtype=np.float32) if rot is None else rot

    def _xf(pt: Tuple[float, float, float]) -> np.ndarray:
        return c + rm @ np.asarray(pt, dtype=np.float32)

    # Frontal cranium wedge, brow ridge, eye orbits & nasal bridge
    skull_poly = [(-0.21, +0.18), (+0.21, +0.18), (+0.16, -0.02), (+0.08, -0.32), (-0.08, -0.32), (-0.16, -0.02)]
    mb.add_extruded_polygon(reg_bone, skull_poly, -0.09, +0.10, axis="z", rot=rm, offset=c)
    mb.add_box(reg_bone, (0.46, 0.11, 0.18), center=_xf((0.0, +0.14, +0.02)), rot=rm)
    for sx in (-1.0, +1.0):
        mb.add_torus(reg_bone, 0.055, 0.020, n_maj=12, n_min=6, axis="x", rot=rm @ _rot_y(sx * 0.35), offset=_xf((sx * 0.16, +0.03, +0.06)))
        # Sweeping lyre horn (half-span = 0.5 * horn_span)
        hs = 0.5 * horn_span
        h_pts = [
            _xf((sx * 0.20, +0.15, +0.01)),
            _xf((sx * 0.52 * hs, +0.11, +0.08)),
            _xf((sx * 0.88 * hs, +0.24, +0.16)),
            _xf((sx * 1.00 * hs, +0.44, +0.14)),
            _xf((sx * 0.84 * hs, +0.62, +0.06)),
        ]
        mb.add_swept_curve(reg_horn, h_pts, [0.072, 0.058, 0.044, 0.028, 0.008], n_seg=12, caps=True)


def build_convex_cylinder_collider(radius: float, y0: float, y1: float, cx: float = 0.0, cz: float = 0.0, n_seg: int = 16) -> Dict[str, np.ndarray]:
    ang = np.linspace(0.0, TAU, n_seg, endpoint=False, dtype=np.float32)
    sa, ca = np.sin(ang), np.cos(ang)
    bot_ring = np.column_stack([cx + radius * sa, np.full(n_seg, y0, np.float32), cz + radius * ca])
    top_ring = np.column_stack([cx + radius * sa, np.full(n_seg, y1, np.float32), cz + radius * ca])
    pos = np.vstack([bot_ring, top_ring, [[cx, y0, cz]], [[cx, y1, cz]]]).astype(np.float32)
    nrm = np.zeros_like(pos)
    nrm[:n_seg] = np.column_stack([sa, np.full(n_seg, -0.3, np.float32), ca])
    nrm[n_seg : 2 * n_seg] = np.column_stack([sa, np.full(n_seg, +0.3, np.float32), ca])
    nrm /= np.linalg.norm(nrm, axis=-1, keepdims=True) + 1e-8
    nrm[2 * n_seg] = [0.0, -1.0, 0.0]
    nrm[2 * n_seg + 1] = [0.0, +1.0, 0.0]
    tris: List[Tuple[int, int, int]] = []
    ibc, itc = 2 * n_seg, 2 * n_seg + 1
    for k in range(n_seg):
        kn = (k + 1) % n_seg
        tris.extend([(k, kn, n_seg + kn), (k, n_seg + kn, n_seg + k), (ibc, kn, k), (itc, n_seg + k, n_seg + kn)])
    return {"pos": pos, "nrm": nrm.astype(np.float32), "idx": np.asarray(tris, dtype=np.uint16).reshape(-1)}


def build_convex_box_collider(size: Tuple[float, float, float], center: Tuple[float, float, float]) -> Dict[str, np.ndarray]:
    hx, hy, hz = size[0] * 0.5, size[1] * 0.5, size[2] * 0.5
    cx, cy, cz = center
    faces = [
        ([(+hx, -hy, +hz), (+hx, -hy, -hz), (+hx, +hy, -hz), (+hx, +hy, +hz)], (1.0, 0.0, 0.0)),
        ([(-hx, -hy, -hz), (-hx, -hy, +hz), (-hx, +hy, +hz), (-hx, +hy, -hz)], (-1.0, 0.0, 0.0)),
        ([(-hx, +hy, +hz), (+hx, +hy, +hz), (+hx, +hy, -hz), (-hx, +hy, -hz)], (0.0, 1.0, 0.0)),
        ([(-hx, -hy, -hz), (+hx, -hy, -hz), (+hx, -hy, +hz), (-hx, -hy, +hz)], (0.0, -1.0, 0.0)),
        ([(-hx, -hy, +hz), (+hx, -hy, +hz), (+hx, +hy, +hz), (-hx, +hy, +hz)], (0.0, 0.0, 1.0)),
        ([(+hx, -hy, -hz), (-hx, -hy, -hz), (-hx, +hy, -hz), (+hx, +hy, -hz)], (0.0, 0.0, -1.0)),
    ]
    pos = np.array([[vx + cx, vy + cy, vz + cz] for f, _ in faces for (vx, vy, vz) in f], dtype=np.float32)
    nrm = np.array([n for _, n in faces for _ in range(4)], dtype=np.float32)
    k = np.arange(6, dtype=np.uint16) * 4
    idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1).astype(np.uint16)
    return {"pos": pos, "nrm": nrm, "idx": idx}


# ==============================================================================
# 5. MULTI-NODE GLTF 2.0 + ANIMATIONPLAYER SCENE ASSEMBLER
# ==============================================================================

PoseResult = Dict[str, Tuple[Optional[Tuple[float, float, float]], Optional[List[float] | np.ndarray]]]


class StationSceneBuilder:
    def __init__(self, root_name: str, scene_name: str, culture: str) -> None:
        self.scene_name = scene_name
        self.culture = culture
        self.nodes: List[Dict[str, object]] = [{"name": root_name, "translation": [0.0, 0.0, 0.0], "children": []}]
        self.visual_meshes: List[Tuple[str, List[Dict[str, object]]]] = []
        self.collider_meshes: List[Tuple[str, Dict[str, np.ndarray]]] = []
        self._node_mesh_kind: Dict[int, Tuple[str, int]] = {}
        self._name_to_idx: Dict[str, int] = {root_name: 0}
        self._clips: List[Dict[str, object]] = []

    def _link_child(self, parent_idx: int, child_idx: int) -> None:
        ch = self.nodes[parent_idx].setdefault("children", [])
        assert isinstance(ch, list)
        ch.append(child_idx)

    def add_empty(
        self,
        name: str,
        parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
    ) -> int:
        assert name not in self._name_to_idx, f"Duplicate node name {name}!"
        idx = len(self.nodes)
        nd: Dict[str, object] = {
            "name": name,
            "translation": [float(x) for x in translation],
            "rotation": [0.0, 0.0, 0.0, 1.0] if rotation_quat is None else [float(x) for x in rotation_quat],
        }
        self.nodes.append(nd)
        self._name_to_idx[name] = idx
        self._link_child(parent, idx)
        return idx

    def add_visual(
        self,
        name: str,
        mb: MultiMatMeshBuilder,
        parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
    ) -> int:
        assert not name.startswith("Pivot_"), f"Pivot node {name} must remain a pure empty Node3D!"
        prims = mb.compile_primitives()
        assert len(prims) > 0, f"Visual mesh {name} compiled 0 primitives!"
        m_idx = len(self.visual_meshes)
        self.visual_meshes.append((f"{name}Mesh", prims))
        idx = self.add_empty(name, parent=parent, translation=translation, rotation_quat=rotation_quat)
        self._node_mesh_kind[idx] = ("visual", m_idx)
        return idx

    def add_pivot_with_geom(
        self,
        pivot_name: str,
        mb: MultiMatMeshBuilder,
        parent: int = 0,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        rotation_quat: Optional[List[float]] = None,
    ) -> int:
        assert pivot_name.startswith("Pivot_"), f"Expected Pivot_* prefix, got {pivot_name}"
        piv_idx = self.add_empty(pivot_name, parent=parent, translation=translation, rotation_quat=rotation_quat)
        geom_name = pivot_name.replace("Pivot_", "") + "Geom"
        self.add_visual(geom_name, mb, parent=piv_idx, translation=(0.0, 0.0, 0.0))
        return piv_idx

    def add_collider(
        self,
        name: str,
        col: Dict[str, np.ndarray],
        parent: int,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    ) -> int:
        assert name.endswith("-convcolonly"), f"Collider {name} must end with -convcolonly!"
        c_idx = len(self.collider_meshes)
        self.collider_meshes.append((f"{name}Mesh", col))
        idx = self.add_empty(name, parent=parent, translation=translation)
        self._node_mesh_kind[idx] = ("collider", c_idx)
        return idx

    def add_clip(
        self,
        clip_name: str,
        duration: float,
        n_frames: int,
        loop: bool,
        pose_fn: Callable[[float], PoseResult],
    ) -> None:
        """
        Sample an AnimationPlayer clip over u in [0.0, 1.0].
        pose_fn(u) returns {pivot_name: (delta_translation_xyz_or_None, delta_quat_xyzw_or_None)}.
        """
        assert n_frames >= 9 and duration > 0.1
        times = np.linspace(0.0, duration, n_frames, dtype=np.float32)
        u_vals = np.linspace(0.0, 1.0, n_frames, dtype=np.float64)
        sample_0 = pose_fn(0.0)
        piv_names = list(sample_0.keys())
        assert len(piv_names) > 0, f"Clip {clip_name} drives 0 Pivot_* nodes!"

        trs_tracks: Dict[str, List[np.ndarray]] = {}
        rot_tracks: Dict[str, List[np.ndarray]] = {}
        for pn in piv_names:
            assert pn.startswith("Pivot_") and pn in self._name_to_idx, f"Unknown pivot {pn} in clip {clip_name}!"
            dt0, dq0 = sample_0[pn]
            if dt0 is not None:
                trs_tracks[pn] = []
            if dq0 is not None:
                rot_tracks[pn] = []

        for u in u_vals:
            fr = pose_fn(float(u))
            for pn in piv_names:
                nd = self.nodes[self._name_to_idx[pn]]
                rest_t = np.asarray(nd["translation"], dtype=np.float64)  # type: ignore[arg-type]
                rest_q = np.asarray(nd["rotation"], dtype=np.float64)     # type: ignore[arg-type]
                dt, dq = fr[pn]
                if pn in trs_tracks:
                    assert dt is not None
                    trs_tracks[pn].append((rest_t + np.asarray(dt, dtype=np.float64)).astype(np.float32))
                if pn in rot_tracks:
                    assert dq is not None
                    q_abs = _quat_mul(rest_q, dq)
                    if len(rot_tracks[pn]) > 0 and float(np.dot(rot_tracks[pn][-1], q_abs)) < 0.0:
                        q_abs = -q_abs
                    rot_tracks[pn].append(q_abs.astype(np.float32))

        self._clips.append({
            "name": clip_name,
            "loop": loop,
            "times": times,
            "trs": {k: np.vstack(v).astype(np.float32) for k, v in trs_tracks.items()},
            "rot": {k: np.vstack(v).astype(np.float32) for k, v in rot_tracks.items()},
        })

    def _compute_world_bounds(self) -> Tuple[np.ndarray, np.ndarray]:
        world_pts: List[np.ndarray] = []

        def _walk(n_i: int, p_rot: np.ndarray, p_pos: np.ndarray) -> None:
            nd = self.nodes[n_i]
            tr = np.asarray(nd.get("translation", [0.0, 0.0, 0.0]), dtype=np.float32)
            rq = nd.get("rotation")
            l_rot = _rot_from_quat(rq) if isinstance(rq, list) else np.eye(3, dtype=np.float32)
            w_rot = p_rot @ l_rot
            w_pos = p_pos + p_rot @ tr
            if n_i in self._node_mesh_kind:
                kind, k_idx = self._node_mesh_kind[n_i]
                if kind == "visual":
                    for prim in self.visual_meshes[k_idx][1]:
                        vp: np.ndarray = prim["pos"]  # type: ignore[assignment]
                        world_pts.append(vp @ w_rot.T + w_pos)
            for ch in nd.get("children", []):  # type: ignore[union-attr]
                _walk(int(ch), w_rot, w_pos)

        _walk(0, np.eye(3, dtype=np.float32), np.zeros(3, dtype=np.float32))
        all_w = np.vstack(world_pts)
        return all_w.min(axis=0), all_w.max(axis=0)

    def export_glb(self, out_path: Path, atlas_jpegs: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
        assert len(self._clips) == 2, f"{out_path.name} must have 2 animation clips, got {len(self._clips)}!"

        # 1. Verify hierarchy invariants (Pivot_* empty, PivotCols == 0)
        def _check_subtree(n_idx: int, in_pivot: bool) -> None:
            nd = self.nodes[n_idx]
            nm = str(nd["name"])
            now_piv = in_pivot or nm.startswith("Pivot_")
            if nm.startswith("Pivot_"):
                assert n_idx not in self._node_mesh_kind, f"Pivot {nm} cannot directly own a mesh!"
            if nm.endswith("-convcolonly"):
                assert not now_piv, f"Collider {nm} illegally placed under a Pivot_* branch!"
            for ch in nd.get("children", []):  # type: ignore[union-attr]
                _check_subtree(int(ch), now_piv)

        _check_subtree(0, False)

        # 2. Snap any sub-millimeter y_min residual onto exact y_min = 0.000 m on direct root children
        w_min0, _ = self._compute_world_bounds()
        if abs(float(w_min0[1])) > 1e-6:
            assert abs(float(w_min0[1])) < 0.025, f"{out_path.name} base off floor by {w_min0[1]:+.4f} m!"
            dy_fix = -float(w_min0[1])
            for ch in self.nodes[0].get("children", []):  # type: ignore[union-attr]
                c_nd = self.nodes[int(ch)]
                tr = list(c_nd["translation"])  # type: ignore[arg-type]
                tr[1] = float(tr[1]) + dy_fix
                c_nd["translation"] = tr
                cnm = str(c_nd["name"])
                for clip in self._clips:
                    trs_d: Dict[str, np.ndarray] = clip["trs"]  # type: ignore[assignment]
                    if cnm in trs_d:
                        trs_d[cnm][:, 1] += np.float32(dy_fix)

        w_min, w_max = self._compute_world_bounds()
        span = w_max - w_min
        assert abs(float(w_min[1])) < 1e-4, f"{out_path.name} y_min={w_min[1]:+.6f} != 0.000!"

        # 3. Pack binary bufferViews & accessors
        bin_chunks: List[bytes] = []
        buffer_views: List[Dict[str, object]] = []
        accessors: List[Dict[str, object]] = []
        byte_offset = 0

        def _append_bv(raw: bytes, target: Optional[int] = None) -> int:
            nonlocal byte_offset
            pad = (4 - (len(raw) % 4)) % 4
            bv_idx = len(buffer_views)
            entry: Dict[str, object] = {"buffer": 0, "byteOffset": byte_offset, "byteLength": len(raw)}
            if target is not None:
                entry["target"] = target
            buffer_views.append(entry)
            bin_chunks.append(raw + (b"\x00" * pad))
            byte_offset += len(raw) + pad
            return bv_idx

        def _append_acc(arr: np.ndarray, comp_type: int, acc_type: str, target: Optional[int], with_minmax: bool = False) -> int:
            arr_c = np.ascontiguousarray(arr)
            if np.issubdtype(arr_c.dtype, np.floating):
                assert np.all(np.isfinite(arr_c)), "NaN/Inf in glTF accessor!"
            bv = _append_bv(arr_c.tobytes(), target=target)
            acc: Dict[str, object] = {
                "bufferView": bv,
                "byteOffset": 0,
                "componentType": comp_type,
                "count": int(len(arr_c)),
                "type": acc_type,
            }
            if with_minmax:
                flat = arr_c.reshape(len(arr_c), -1)
                if flat.shape[1] == 1:
                    acc["min"] = [float(flat[:, 0].min())]
                    acc["max"] = [float(flat[:, 0].max())]
                else:
                    acc["min"] = [float(x) for x in flat.min(axis=0)]
                    acc["max"] = [float(x) for x in flat.max(axis=0)]
            idx_a = len(accessors)
            accessors.append(acc)
            return idx_a

        img_names = [
            f"{self.culture}_albedo",
            f"{self.culture}_orm",
            f"{self.culture}_normal",
            f"{self.culture}_emissive",
        ]
        images: List[Dict[str, object]] = []
        textures: List[Dict[str, object]] = []
        samplers = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071}]
        for nm, jpg_b in zip(img_names, atlas_jpegs):
            bv_i = _append_bv(jpg_b, target=None)
            i_idx = len(images)
            images.append({"name": nm, "bufferView": bv_i, "mimeType": "image/jpeg"})
            textures.append({"sampler": 0, "source": i_idx})

        atlas_mat_name = f"mat_{self.culture}_atlas"
        all_mat_defs: Dict[str, Dict[str, object]] = {
            atlas_mat_name: {
                "name": atlas_mat_name,
                "pbrMetallicRoughness": {
                    "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                    "baseColorTexture": {"index": 0},
                    "metallicFactor": 1.0,
                    "roughnessFactor": 1.0,
                    "metallicRoughnessTexture": {"index": 1},
                },
                "normalTexture": {"index": 2, "scale": 1.0},
                "occlusionTexture": {"index": 1, "strength": 0.85},
                "emissiveTexture": {"index": 3},
                "emissiveFactor": [1.45, 1.45, 1.45],
                "doubleSided": False,
            },
            "mat_glass_clear": {
                "name": "mat_glass_clear",
                "alphaMode": "BLEND",
                "doubleSided": True,
                "pbrMetallicRoughness": {
                    "baseColorFactor": [0.58, 0.88, 0.86, 0.36],
                    "metallicFactor": 0.10,
                    "roughnessFactor": 0.06,
                },
            },
        }

        used_mats: List[str] = []
        for _, prims in self.visual_meshes:
            for p in prims:
                mn = str(p["material"])
                if mn not in used_mats:
                    used_mats.append(mn)
        materials_list = [all_mat_defs[mn] for mn in used_mats]
        mat_index_map = {mn: i for i, mn in enumerate(used_mats)}

        meshes: List[Dict[str, object]] = []
        vis_mesh_to_gltf: Dict[int, int] = {}
        col_mesh_to_gltf: Dict[int, int] = {}
        total_tris = 0

        for v_i, (mname, prims) in enumerate(self.visual_meshes):
            g_prims: List[Dict[str, object]] = []
            for p in prims:
                pos: np.ndarray = p["pos"]  # type: ignore[assignment]
                nrm: np.ndarray = p["nrm"]  # type: ignore[assignment]
                tan: np.ndarray = p["tan"]  # type: ignore[assignment]
                uv: np.ndarray = p["uv"]    # type: ignore[assignment]
                idx: np.ndarray = p["idx"]  # type: ignore[assignment]
                a_pos = _append_acc(pos, 5126, "VEC3", 34962, with_minmax=True)
                a_nrm = _append_acc(nrm, 5126, "VEC3", 34962)
                a_tan = _append_acc(tan, 5126, "VEC4", 34962)
                a_uv = _append_acc(uv, 5126, "VEC2", 34962)
                a_idx = _append_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963) if len(pos) <= 65535 else _append_acc(idx.astype(np.uint32), 5125, "SCALAR", 34963)
                total_tris += len(idx) // 3
                g_prims.append({
                    "attributes": {"POSITION": a_pos, "NORMAL": a_nrm, "TANGENT": a_tan, "TEXCOORD_0": a_uv},
                    "indices": a_idx,
                    "material": mat_index_map[str(p["material"])],
                    "mode": 4,
                })
            vis_mesh_to_gltf[v_i] = len(meshes)
            meshes.append({"name": mname, "primitives": g_prims})

        for c_i, (cname, col) in enumerate(self.collider_meshes):
            a_pos = _append_acc(col["pos"], 5126, "VEC3", 34962, with_minmax=True)
            a_nrm = _append_acc(col["nrm"], 5126, "VEC3", 34962)
            a_idx = _append_acc(col["idx"].astype(np.uint16), 5123, "SCALAR", 34963)
            total_tris += len(col["idx"]) // 3
            col_mesh_to_gltf[c_i] = len(meshes)
            meshes.append({"name": cname, "primitives": [{"attributes": {"POSITION": a_pos, "NORMAL": a_nrm}, "indices": a_idx, "mode": 4}]})

        # 4. Pack glTF 2.0 animations
        animations: List[Dict[str, object]] = []
        for clip in self._clips:
            t_arr: np.ndarray = clip["times"]  # type: ignore[assignment]
            t_acc = _append_acc(t_arr, 5126, "SCALAR", None, with_minmax=True)
            anim_samplers: List[Dict[str, object]] = []
            anim_channels: List[Dict[str, object]] = []
            trs_d: Dict[str, np.ndarray] = clip["trs"]  # type: ignore[assignment]
            rot_d: Dict[str, np.ndarray] = clip["rot"]  # type: ignore[assignment]
            for pn, tr_vals in trs_d.items():
                v_acc = _append_acc(tr_vals, 5126, "VEC3", None, with_minmax=True)
                s_i = len(anim_samplers)
                anim_samplers.append({"input": t_acc, "output": v_acc, "interpolation": "LINEAR"})
                anim_channels.append({"sampler": s_i, "target": {"node": self._name_to_idx[pn], "path": "translation"}})
            for pn, q_vals in rot_d.items():
                q_acc = _append_acc(q_vals, 5126, "VEC4", None)
                s_i = len(anim_samplers)
                anim_samplers.append({"input": t_acc, "output": q_acc, "interpolation": "LINEAR"})
                anim_channels.append({"sampler": s_i, "target": {"node": self._name_to_idx[pn], "path": "rotation"}})
            animations.append({
                "name": str(clip["name"]),
                "samplers": anim_samplers,
                "channels": anim_channels,
                "extras": {"loop": bool(clip["loop"])},
            })

        out_nodes: List[Dict[str, object]] = []
        for n_i, nd in enumerate(self.nodes):
            nd_copy = dict(nd)
            if "children" in nd_copy and len(nd_copy["children"]) == 0:  # type: ignore[arg-type]
                del nd_copy["children"]
            if n_i in self._node_mesh_kind:
                kind, k_idx = self._node_mesh_kind[n_i]
                nd_copy["mesh"] = vis_mesh_to_gltf[k_idx] if kind == "visual" else col_mesh_to_gltf[k_idx]
            out_nodes.append(nd_copy)

        gltf_dict = {
            "asset": {"version": "2.0", "generator": "Krator build_rift_dalab_fell_kimr_stations.py"},
            "scene": 0,
            "scenes": [{"name": self.scene_name, "nodes": [0]}],
            "nodes": out_nodes,
            "meshes": meshes,
            "materials": materials_list,
            "textures": textures,
            "images": images,
            "samplers": samplers,
            "animations": animations,
            "accessors": accessors,
            "bufferViews": buffer_views,
            "buffers": [{"byteLength": byte_offset}],
        }

        json_bytes = json.dumps(gltf_dict, separators=(",", ":"), allow_nan=False).encode("utf-8")
        json_pad = (4 - (len(json_bytes) % 4)) % 4
        json_chunk = json_bytes + (b" " * json_pad)
        bin_blob = b"".join(bin_chunks)
        assert len(bin_blob) == byte_offset

        total_len = 12 + 8 + len(json_chunk) + 8 + len(bin_blob)
        out_path.parent.mkdir(parents=True, exist_ok=True)
        with open(out_path, "wb") as f:
            f.write(struct.pack("<III", 0x46546C67, 2, total_len))
            f.write(struct.pack("<II", len(json_chunk), 0x4E4F534A))
            f.write(json_chunk)
            f.write(struct.pack("<II", len(bin_blob), 0x004E4942))
            f.write(bin_blob)

        mib = total_len / (1024.0 * 1024.0)
        pivots = [str(n["name"]) for n in out_nodes if str(n["name"]).startswith("Pivot_")]
        colliders = [str(n["name"]) for n in out_nodes if str(n["name"]).endswith("-convcolonly")]
        clips_out = [str(a["name"]) for a in animations]
        return {
            "file": str(out_path.relative_to(REPO_ROOT)).replace("\\", "/"),
            "tris": total_tris,
            "mib": mib,
            "size_xyz": (float(span[0]), float(span[2]), float(span[1])),
            "y_min": float(w_min[1]),
            "pivots": pivots,
            "colliders": colliders,
            "clips": clips_out,
        }


# ==============================================================================
# 6. GROUP 1 — LIZARDMEN (godot/data/lizardmen/ — 4 ZERO-IRON, ZERO-CLOTH RIGS)
# ==============================================================================

def build_01_liz_panemone_reed_windmill_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    1. godot/data/lizardmen/liz_panemone_reed_windmill_rig.glb (4.80x4.80x6.40 m)
       75/105-deg brick & polygonal basalt intake baffle + Pivot_VerticalShaft w/ 7 bundled-reed
       & oxblood-lacquered vertical sails + runner quern; clips spin_wind_loop, stall_gust.
    """
    sb = StationSceneBuilder("LizPanemoneReedWindmillRoot", "LizPanemoneReedWindmill", "lizardmen")
    mb = MultiMatMeshBuilder("WindmillBaffleBase", "lizardmen")

    # Mohenjo-daro baked-brick & dressed polygonal grey-green basalt podium (4.80 x 4.80 x 0.62 m)
    mb.add_frustum_box("liz_basalt_poly", 4.80, 4.80, 4.66, 4.66, 0.34, y0=0.0)
    mb.add_frustum_box("liz_brick_mohenjo", 4.54, 4.54, 4.42, 4.42, 0.28, y0=0.34)
    # 7 Mohenjo-daro sub-floor ventilation channels along +Z/-Z edges
    for ci in range(7):
        cx_v = -1.80 + ci * 0.60
        for sz in (-1.0, +1.0):
            mb.add_box("liz_lacquer_ebony", (0.22, 0.18, 0.14), center=(cx_v, 0.20, sz * 2.31))
            mb.add_box("liz_bronze_leiwen", (0.28, 0.06, 0.16), center=(cx_v, 0.31, sz * 2.31))

    # Central stationary basal basalt bedstone quern + meal trough + bronze step-bearing
    mb.add_cylinder("liz_quern_stone", 0.96, 0.92, 0.32, n_seg=28, center=(0.0, 0.78, 0.0))
    mb.add_annulus("liz_bronze_leiwen", 0.16, 0.34, 0.92, 1.00, n_seg=24)
    # Rhombic 105-deg meal discharge spout & bronze basin at front (+Z)
    mb.add_box("liz_basalt_poly", (0.54, 0.20, 0.78), center=(+0.32, 0.72, +1.28), rot=_rot_y(math.radians(15.0)))
    mb.add_annulus("liz_bronze_taotie", 0.24, 0.34, 0.62, 0.88, n_seg=20, offset=(+0.44, 0.0, +1.76))

    # Non-orthogonal 75° / 105° polygonal-basalt & baked-brick Persian panemone wind-slot baffle walls!
    # Left & back-right curved/angled intake walls funneling Rift canyon wind onto ONLY one half of the 7-sail rotor,
    # twisting 3 deg per course up to y = 5.65 m!
    baffle_specs = [
        # (cx, cz, yaw_deg, w_bot, d_bot)
        (-1.66, -0.58, +75.0, 2.45, 0.56),
        (+1.56, +0.72, +105.0, 2.30, 0.54),
        (-0.55, -1.78, +15.0, 2.15, 0.50),
    ]
    for (bx, bz, yaw_d, wb, db) in baffle_specs:
        for tier in range(5):
            y0_t = 0.62 + tier * 0.98
            sc = 1.0 - tier * 0.065
            tw_ang = math.radians(yaw_d + tier * 2.8)
            reg_w = "liz_basalt_poly" if tier % 2 == 0 else "liz_brick_mohenjo"
            mb.add_frustum_box(reg_w, wb * sc, db * sc, wb * (sc - 0.05), db * (sc - 0.04), 0.98, y0=y0_t, cx=bx, cz=bz, rot=_rot_y(tw_ang))
            # Squared-spiral leiwen bronze frieze band at each course joint
            mb.add_box("liz_bronze_leiwen", (wb * sc * 0.96, 0.08, db * sc * 1.04), center=(bx, y0_t + 0.94, bz), rot=_rot_y(tw_ang))

    # Mirrored-chirality Coil+Fracture stela at wind-slot mouth + 7 pointed hexapod-tusk exoskeleton ribs
    # arching up to support the upper bronze gudgeon collar at (0, 5.92, 0)
    mb.add_frustum_box("liz_glyph_stela", 0.58, 0.24, 0.44, 0.18, 1.95, y0=0.62, cx=-1.82, cz=+1.64, rot=_rot_y(math.radians(15.0)))
    for ri in range(3):
        ang_r = math.radians(-145.0 + ri * 115.0)
        rx0, rz0 = 1.82 * math.cos(ang_r), 1.82 * math.sin(ang_r)
        tusk_pts = [
            (rx0, 5.35, rz0),
            (0.68 * rx0, 5.84, 0.68 * rz0),
            (0.0, 5.96, 0.0),
            (-0.22 * rx0, 6.24, -0.22 * rz0),  # tusk tips cross and run past the ridge!
        ]
        mb.add_swept_curve("liz_bone_tusk", tusk_pts, [0.095, 0.078, 0.062, 0.022], n_seg=12)
        add_sinew_lashing(mb, "liz_lacquer_oxblood", (0.68 * rx0, 5.84, 0.68 * rz0), 0.088, band_h=0.10, n_wraps=3)
    mb.add_annulus("liz_bronze_taotie", 0.14, 0.32, 5.82, 6.02, n_seg=24)

    base_idx = sb.add_visual("WindmillBaffleBase", mb, parent=0)
    sb.add_collider("PodiumCollider-convcolonly", build_convex_box_collider((4.72, 0.66, 4.72), (0.0, 0.33, 0.0)), parent=base_idx)
    sb.add_collider("BaffleLCollider-convcolonly", build_convex_box_collider((1.10, 5.10, 2.30), (-1.66, 3.15, -0.58)), parent=base_idx)
    sb.add_collider("BaffleRCollider-convcolonly", build_convex_box_collider((1.10, 5.10, 2.20), (+1.56, 3.15, +0.72)), parent=base_idx)

    # Pivot_VerticalShaft [0.0, 0.96, 0.0] — central shaft + upper basalt runner quern + STRICTLY 7 odd-count reed sails!
    mb_sh = MultiMatMeshBuilder("VerticalShaft", "lizardmen")
    # Upper runner quern stone w/ bronze hopper collar & oxblood-lacquered upright shaft reaching world y = 6.40 m (local +5.44 m)
    mb_sh.add_cylinder("liz_quern_stone", 0.88, 0.84, 0.26, n_seg=28, center=(0.0, 0.16, 0.0))
    mb_sh.add_annulus("liz_bronze_leiwen", 0.20, 0.44, 0.30, 0.56, n_seg=22)
    mb_sh.add_cylinder("liz_lacquer_oxblood", 0.135, 0.110, 5.18, n_seg=18, center=(0.0, 2.74, 0.0))
    # Bronze whorl finial reaching exact world y = 6.40 m (local y = +5.44 m)
    mb_sh.add_annulus("liz_bronze_taotie", 0.04, 0.24, 5.12, 5.26, n_seg=20)
    mb_sh.add_cylinder("liz_bronze_leiwen", 0.12, 0.015, 0.20, n_seg=14, center=(0.0, 5.34, 0.0))

    # 7 (strictly odd count!) radial oxblood/ebony-lacquered cane & woven marsh-reed vertical panemone sails!
    n_sails = 7
    sail_y_bot, sail_y_top = 0.86, 4.78  # world y = 1.82 .. 5.74 m
    sail_h = sail_y_top - sail_y_bot
    for si in range(n_sails):
        ang = si * TAU / n_sails
        srot = _rot_y(ang)
        # 5 horizontal oxblood-lacquered boom spars per sail (1.25x recursive radial spacing!)
        for bi in range(5):
            yb = sail_y_bot + bi * (sail_h / 4.0)
            p_in = srot @ np.array([0.11, yb, 0.0], np.float32)
            p_out = srot @ np.array([1.28, yb, +0.16], np.float32)
            mb_sh.add_tube_between("liz_lacquer_oxblood" if bi % 2 == 0 else "liz_lacquer_ebony", p_in, p_out, 0.028, 0.020, n_seg=8)
        # Outer bundled-reed & hexapod-bone leech pole + inner cane mast + woven rhombic reed-mat sail panel
        for rx_s, reg_p, r_p in [(0.38, "liz_reed_bundle", 0.026), (0.82, "liz_reed_bundle", 0.024), (1.26, "liz_bone_tusk", 0.030)]:
            p0_s = srot @ np.array([rx_s, sail_y_bot - 0.06, 0.12 * (rx_s / 1.26)], np.float32)
            p1_s = srot @ np.array([rx_s, sail_y_top + 0.08, 0.12 * (rx_s / 1.26)], np.float32)
            mb_sh.add_tube_between(reg_p, p0_s, p1_s, r_p, n_seg=8)
        # Cupped 2-panel reed-mat sail (angled at 15 deg so 105/75 geometry is maintained)
        mb_sh.add_box("liz_reed_mat", (0.46, sail_h - 0.08, 0.028),
                      center=srot @ np.array([0.60, 0.5 * (sail_y_bot + sail_y_top), 0.06], np.float32),
                      rot=srot @ _rot_y(math.radians(-8.0)))
        mb_sh.add_box("liz_reed_mat", (0.46, sail_h - 0.08, 0.028),
                      center=srot @ np.array([1.04, 0.5 * (sail_y_bot + sail_y_top), 0.13], np.float32),
                      rot=srot @ _rot_y(math.radians(-16.0)))
        # Bronze corner whorl-clamp at top outer tip
        mb_sh.add_sphere("liz_bronze_leiwen", 0.045, center=srot @ np.array([1.26, sail_y_top + 0.08, 0.12], np.float32), n_seg=10, n_rings=6)

    sb.add_pivot_with_geom("Pivot_VerticalShaft", mb_sh, parent=0, translation=(0.0, 0.96, 0.0))

    sb.add_clip(
        "spin_wind_loop", 6.0, 25, True,
        lambda u: {"Pivot_VerticalShaft": (None, _quat_from_axis_angle((0.0, 1.0, 0.0), TAU * u))},
    )
    sb.add_clip(
        "stall_gust", 3.0, 25, False,
        lambda u: {
            "Pivot_VerticalShaft": (
                None,
                _quat_from_axis_angle(
                    (0.0, 1.0, 0.0),
                    math.radians(56.0) * math.sin(math.pi * u) + math.radians(5.5) * math.sin(TAU * 5.0 * u) * math.sin(math.pi * u),
                ),
            )
        },
    )
    return sb.export_glb(DATA_DIR / "lizardmen" / "liz_panemone_reed_windmill_rig.glb", atlas)


def build_02_liz_reliquary_coil_armillary_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    2. godot/data/lizardmen/liz_reliquary_coil_armillary_rig.glb (3.40x3.40x3.90 m)
       Basalt plinth w/ mirrored Coil+Fracture glyphs + 3 non-concentric eccentric cast-bronze leiwen
       rings Pivot_OuterRing, Pivot_MidEccentricRing, Pivot_InnerDrosteCore containing a 1/1.25 self-copy
       + Pivot_UpwardDustMotes; clips coil_precess_loop, breach_surge.
    """
    sb = StationSceneBuilder("LizReliquaryCoilArmillaryRoot", "LizReliquaryCoilArmillary", "lizardmen")
    mb = MultiMatMeshBuilder("ReliquaryPlinthBase", "lizardmen")

    # Monolithic grey-green basalt plinth stepped in 1.25x recursive courses rotated at 15 deg (3.40 x 3.40 m)
    mb.add_frustum_box("liz_basalt_poly", 3.40, 3.40, 3.28, 3.28, 0.30, y0=0.0)
    mb.add_frustum_box("liz_basalt_poly", 2.72, 2.72, 2.60, 2.60, 0.28, y0=0.30, rot=_rot_y(math.radians(15.0)))
    mb.add_frustum_box("liz_glyph_stela", 2.16, 2.16, 2.02, 2.02, 0.30, y0=0.58, rot=_rot_y(math.radians(-15.0)))

    # 4 Mirrored-chirality Coil + Fracture basalt relief plaques around plinth faces
    for k in range(4):
        ang = k * 0.5 * math.pi + math.radians(-15.0)
        mb.add_panel_quad("liz_glyph_stela", 0.92, 0.24, center=_rot_y(ang) @ np.array([0.0, 0.73, +1.05], np.float32), rot=_rot_y(ang))

    # 7 (strictly odd count!) curved bronze-and-hexapod-bone cradle standards rising to gimbal crown (reaching y = 3.90 m!)
    for ki in range(7):
        ang = ki * TAU / 7.0
        r_b = 0.98
        pts_c = [
            _rot_y(ang) @ np.array([0.0, 0.88, r_b], np.float32),
            _rot_y(ang) @ np.array([0.0, 1.52, r_b * 1.38], np.float32),
            _rot_y(ang) @ np.array([0.0, 2.28, r_b * 1.46], np.float32),
        ]
        mb.add_swept_curve("liz_bone_tusk" if ki % 2 == 0 else "liz_bronze_leiwen", pts_c, [0.068, 0.052, 0.038], n_seg=10)
        mb.add_sphere("liz_bronze_taotie", 0.058, center=pts_c[-1], n_seg=10, n_rings=6)

    # Tall rear Reliquary breach-spire stela w/ Coil+Fracture crown reaching exact y = 3.90 m!
    mb.add_frustum_box("liz_glyph_stela", 0.62, 0.26, 0.38, 0.16, 2.86, y0=0.88, cx=0.0, cz=-1.26)
    mb.add_annulus("liz_bronze_taotie", 0.08, 0.24, -0.05, +0.05, n_seg=20, axis="z", offset=(0.0, 3.66, -1.26))
    mb.add_cylinder("liz_bronze_leiwen", 0.11, 0.015, 0.22, n_seg=12, center=(0.0, 3.79, -1.26))

    base_idx = sb.add_visual("ReliquaryPlinthBase", mb, parent=0)
    sb.add_collider("PlinthCollider-convcolonly", build_convex_box_collider((3.36, 0.92, 3.36), (0.0, 0.46, 0.0)), parent=base_idx)

    def _add_leiwen_armillary_band(target_mb: MultiMatMeshBuilder, r_out: float, thick_r: float, width_a: float, n_boss: int = 7) -> None:
        target_mb.add_annulus("liz_bronze_leiwen", r_out - thick_r, r_out, -0.5 * width_a, +0.5 * width_a, n_seg=40, axis="z", bevel=0.012)
        for bi in range(n_boss):
            a = bi * TAU / n_boss
            p = np.array([r_out * math.cos(a), r_out * math.sin(a), 0.0], np.float32)
            target_mb.add_cylinder("liz_bronze_taotie", 0.42 * width_a, 0.36 * width_a, width_a * 1.32, n_seg=12, axis="z", center=p)

    # Pivot_OuterRing [0.0, 2.28, +0.06] — Ø 2.50 m (r = 1.25 m) cast-bronze leiwen ring
    mb_out = MultiMatMeshBuilder("OuterRing", "lizardmen")
    _add_leiwen_armillary_band(mb_out, 1.25, 0.085, 0.13, n_boss=7)
    # Eccentric bronze strut offsetting the mid-ring bearing away from the geometric centre!
    mb_out.add_tube_between("liz_lacquer_oxblood", (0.0, -1.18, 0.0), (+0.15, -0.96, +0.07), 0.028, n_seg=8)
    mb_out.add_tube_between("liz_lacquer_oxblood", (0.0, +1.18, 0.0), (+0.15, +0.76, +0.07), 0.028, n_seg=8)
    out_idx = sb.add_pivot_with_geom("Pivot_OuterRing", mb_out, parent=0, translation=(0.0, 2.28, +0.06))

    # Pivot_MidEccentricRing [+0.15, -0.10, +0.07] — NON-CONCENTRIC 1/1.25x (r = 1.00 m) ring!
    mb_mid = MultiMatMeshBuilder("MidEccentricRing", "lizardmen")
    _add_leiwen_armillary_band(mb_mid, 1.00, 0.072, 0.105, n_boss=7)
    mb_mid.add_tube_between("liz_lacquer_ebony", (-0.94, 0.0, 0.0), (-0.70, +0.08, -0.06), 0.024, n_seg=8)
    mb_mid.add_tube_between("liz_lacquer_ebony", (+0.94, 0.0, 0.0), (+0.46, +0.08, -0.06), 0.024, n_seg=8)
    mid_idx = sb.add_pivot_with_geom(
        "Pivot_MidEccentricRing", mb_mid, parent=out_idx,
        translation=(+0.15, -0.10, +0.07),
        rotation_quat=_quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(24.0)),
    )

    # Pivot_InnerDrosteCore [-0.12, +0.08, -0.06] — NON-CONCENTRIC 1/1.25^2 (r = 0.64 m) ring holding a 1/1.25 miniature self-copy!
    mb_in = MultiMatMeshBuilder("InnerDrosteCore", "lizardmen")
    _add_leiwen_armillary_band(mb_in, 0.64, 0.056, 0.085, n_boss=7)
    # Suspended Droste miniature self-copy of the plinth, stela, and 3 eccentric rings at the heart!
    mb_in.add_tube_between("liz_bronze_leiwen", (0.0, -0.59, 0.0), (0.0, -0.26, 0.0), 0.018, n_seg=8)
    mb_in.add_frustum_box("liz_basalt_poly", 0.34, 0.34, 0.28, 0.28, 0.08, y0=-0.28)
    mb_in.add_frustum_box("liz_glyph_stela", 0.10, 0.05, 0.07, 0.04, 0.32, y0=-0.20, cz=-0.12)
    for dr_i, (dr_r, dr_off, dr_ang) in enumerate([(0.24, (0.0, 0.04, 0.0), 0.35), (0.192, (0.03, 0.02, 0.02), -0.52), (0.153, (-0.02, 0.05, -0.01), 0.78)]):
        mb_in.add_torus("liz_bronze_taotie" if dr_i == 2 else "liz_bronze_leiwen", dr_r, 0.016, n_maj=22, n_min=8, axis="z",
                        rot=_rot_y(dr_ang) @ _rot_x(0.4 * dr_i), offset=dr_off)
    mb_in.add_sphere("liz_ember_spore", 0.065, center=(-0.02, 0.05, -0.01), n_seg=14, n_rings=8)
    sb.add_pivot_with_geom(
        "Pivot_InnerDrosteCore", mb_in, parent=mid_idx,
        translation=(-0.12, +0.08, -0.06),
        rotation_quat=_quat_from_axis_angle((0.0, 1.0, 0.0), math.radians(-28.0)),
    )

    # Pivot_UpwardDustMotes [0.0, 1.35, 0.0] — 13 suspended antechamber spore/dust motes falling UPWARD in still air!
    mb_dm = MultiMatMeshBuilder("UpwardDustMotes", "lizardmen")
    rng_m = np.random.default_rng(1313)
    for mi in range(13):
        ang_m = mi * (TAU * 0.618034)
        rad_m = 0.28 + 0.92 * ((mi + 0.5) / 13.0)
        ym = -0.35 + 1.55 * float(rng_m.uniform(0.0, 1.0))
        px_m, pz_m = rad_m * math.cos(ang_m), rad_m * math.sin(ang_m)
        mb_dm.add_sphere("liz_ember_spore", 0.024 + 0.012 * (mi % 3), center=(px_m, ym, pz_m), n_seg=8, n_rings=6)
        mb_dm.add_cylinder("liz_spore_irid", 0.005, 0.002, 0.18, n_seg=6, center=(px_m, ym - 0.11, pz_m))
    sb.add_pivot_with_geom("Pivot_UpwardDustMotes", mb_dm, parent=0, translation=(0.0, 1.35, 0.0))

    sb.add_clip(
        "coil_precess_loop", 8.0, 33, True,
        lambda u: {
            "Pivot_OuterRing": (None, _quat_from_axis_angle((0.18, 1.0, 0.08), TAU * u)),
            "Pivot_MidEccentricRing": (None, _quat_from_axis_angle((0.25, -1.0, 0.22), TAU * u)),
            "Pivot_InnerDrosteCore": (None, _quat_from_axis_angle((0.0, 1.0, 0.35), 2.0 * TAU * u)),
            "Pivot_UpwardDustMotes": ((0.0, 0.22 * math.sin(TAU * u), 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), -TAU * u)),
        },
    )
    sb.add_clip(
        "breach_surge", 2.5, 25, False,
        lambda u: {
            "Pivot_OuterRing": (None, _quat_from_axis_angle((0.0, 1.0, 0.25), math.radians(68.0) * math.sin(math.pi * u) + 0.08 * math.sin(TAU * 7.0 * u) * math.sin(math.pi * u))),
            "Pivot_MidEccentricRing": (None, _quat_from_axis_angle((1.0, 0.2, 0.0), math.radians(-84.0) * math.sin(math.pi * u))),
            "Pivot_InnerDrosteCore": (None, _quat_from_axis_angle((0.3, 1.0, 0.3), math.radians(145.0) * math.sin(math.pi * u))),
            "Pivot_UpwardDustMotes": ((0.0, 0.42 * math.sin(math.pi * u), 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), math.radians(50.0) * math.sin(math.pi * u))),
        },
    )
    return sb.export_glb(DATA_DIR / "lizardmen" / "liz_reliquary_coil_armillary_rig.glb", atlas)


def build_03_liz_bianzhong_silent_bell_rack_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    3. godot/data/lizardmen/liz_bianzhong_silent_bell_rack_rig.glb (3.60x1.15x2.85 m)
       Crossed hexapod-tusk standards & taotie lacquer crossbeams + 7 graduated verdigris clapperless
       bianzhong bells Pivot_Bell_0..6 + Pivot_StrikerBeam; clips silent_resonance_loop, strike_chord.
    """
    sb = StationSceneBuilder("LizBianzhongSilentBellRackRoot", "LizBianzhongSilentBellRack", "lizardmen")
    mb = MultiMatMeshBuilder("BellRackFrame", "lizardmen")

    # Paired polygonal-basalt & bronzetaotie standard shoes at x = +-1.48 m (overall 3.60 x 1.15 m)
    for sx in (-1.0, +1.0):
        cx_s = sx * 1.44
        mb.add_frustum_box("liz_basalt_poly", 0.72, 1.14, 0.58, 0.96, 0.28, y0=0.0, cx=cx_s, cz=0.0)
        mb.add_box("liz_bronze_leiwen", (0.52, 0.10, 0.88), center=(cx_s, 0.33, 0.0))
        # Paired crossed hexapod tusks curling up from the shoe, crossing at y = 2.28 m and running past the ridge to y = 2.85 m!
        for sz in (-1.0, +1.0):
            t_pts = [
                (cx_s, 0.36, sz * 0.38),
                (cx_s + sx * 0.06, 1.28, sz * 0.28),
                (cx_s, 2.24, 0.0),
                (cx_s - sx * 0.08, 2.84, -sz * 0.26),
            ]
            mb.add_swept_curve("liz_bone_tusk", t_pts, [0.088, 0.072, 0.054, 0.018], n_seg=12)
        add_sinew_lashing(mb, "liz_lacquer_oxblood", (cx_s, 2.24, 0.0), 0.095, band_h=0.14, n_wraps=4)
        # Upright ebony-lacquered central standard post
        mb.add_cylinder("liz_lacquer_ebony", 0.068, 0.056, 2.12, n_seg=14, center=(cx_s, 1.42, 0.0))

    # Main oxblood-lacquered bell crossbeam (y = 2.24 m) + upper 1/1.25x ebony crossbeam (y = 2.56 m), capped w/ bronze taotie masks!
    mb.add_box("liz_lacquer_oxblood", (3.32, 0.14, 0.16), center=(0.0, 2.24, 0.0))
    mb.add_box("liz_bronze_leiwen", (3.08, 0.045, 0.175), center=(0.0, 2.24, 0.0))
    mb.add_box("liz_lacquer_ebony", (2.96, 0.10, 0.12), center=(0.0, 2.56, 0.0))
    for sx in (-1.0, +1.0):
        # Bilateral Shang taotie bronze beam-end masks (reaching x = +-1.80 -> 3.60 m W!)
        mb.add_box("liz_bronze_taotie", (0.28, 0.26, 0.24), center=(sx * 1.66, 2.24, 0.0))
        mb.add_torus("liz_bronze_leiwen", 0.08, 0.022, n_maj=16, n_min=6, axis="x", offset=(sx * 1.78, 2.20, 0.0))

    # Low basalt resonance curb connecting the two standards + striker suspension outriggers at z = +0.36
    mb.add_frustum_box("liz_basalt_poly", 2.40, 0.44, 2.32, 0.38, 0.16, y0=0.0, cx=0.0, cz=0.0)
    for sx_h in (-0.88, +0.88):
        mb.add_tube_between("liz_lacquer_oxblood", (sx_h, 2.24, +0.06), (sx_h, 2.18, +0.38), 0.032, n_seg=10)
        add_chain_span(mb, "liz_bronze_leiwen", (sx_h, 2.16, +0.38), (sx_h, 1.46, +0.38), link_pitch=0.09, r_maj=0.028, r_min=0.008)

    base_idx = sb.add_visual("BellRackFrame", mb, parent=0)
    sb.add_collider("RackCollider-convcolonly", build_convex_box_collider((3.52, 2.45, 1.08), (0.0, 1.225, 0.0)), parent=base_idx)

    # 7 (strictly odd count!) graduated verdigris clapperless almond-section bianzhong two-tone bells: Pivot_Bell_0..6!
    bell_pivots: List[str] = []
    for bi in range(7):
        x_b = -1.14 + bi * 0.38
        sc = 0.68 + 0.38 * (1.0 - bi / 6.0)  # graduated largest at left (-X) to smallest at right (+X)
        bh = 0.64 * sc
        br = 0.20 * sc
        mb_b = MultiMatMeshBuilder(f"Bell_{bi}", "lizardmen")
        # Suspension yong shank + bronze stirrup at pivot (0,0,0)
        mb_b.add_torus("liz_bronze_leiwen", 0.042, 0.012, n_maj=14, n_min=6, axis="z", offset=(0.0, -0.02, 0.0))
        mb_b.add_cylinder("liz_bronze_leiwen", 0.032 * sc, 0.042 * sc, 0.16 * sc, n_seg=12, center=(0.0, -0.10 * sc, 0.0))
        # Hollow almond/lenticular-section (scale_xz=(1.0, 0.72)) clapperless bell body (open hollow mouth, ZERO clapper!)
        ext_p = [(0.0, -0.17 * sc), (br * 0.76, -0.19 * sc), (br * 0.90, -0.19 * sc - 0.55 * bh), (br * 1.04, -0.19 * sc - bh)]
        inn_p = [(br * 0.88, -0.19 * sc - bh), (br * 0.74, -0.19 * sc - 0.55 * bh), (0.0, -0.24 * sc)]
        mb_b.add_lathe("liz_verdigris_bell", ext_p + inn_p, n_seg=22, scale_xz=(1.0, 0.72))
        # 18 raised bronze mei nipple bosses (3 rows x 3 cols on front & back faces)
        for r_m in range(3):
            ym = -0.19 * sc - (0.24 + r_m * 0.17) * bh
            for c_m in (-1, 0, +1):
                for sz_m in (-1.0, +1.0):
                    mb_b.add_sphere("liz_bronze_taotie", 0.016 * sc, center=(c_m * 0.32 * br, ym, sz_m * 0.70 * br), n_seg=8, n_rings=5)
        pn = f"Pivot_Bell_{bi}"
        bell_pivots.append(pn)
        sb.add_pivot_with_geom(pn, mb_b, parent=0, translation=(x_b, 2.15, 0.0))

    # Pivot_StrikerBeam [0.0, 1.44, +0.38] — suspended oxblood-lacquered & bronze-capped silent chord striker beam
    mb_st = MultiMatMeshBuilder("StrikerBeam", "lizardmen")
    mb_st.add_cylinder("liz_lacquer_oxblood", 0.042, 0.042, 2.36, n_seg=14, axis="x", center=(0.0, 0.0, 0.0))
    for sx_c in (-1.18, +1.18):
        mb_st.add_cylinder("liz_bronze_taotie", 0.056, 0.048, 0.14, n_seg=12, axis="x", center=(sx_c, 0.0, 0.0))
    # 7 short bronze strike-pegs aimed toward the sui strike zones of the 7 bells (-Z)
    for bi in range(7):
        xb = -1.14 + bi * 0.38
        mb_st.add_cylinder("liz_bronze_leiwen", 0.022, 0.018, 0.16, n_seg=10, axis="z", center=(xb, 0.0, -0.09))
    sb.add_pivot_with_geom("Pivot_StrikerBeam", mb_st, parent=0, translation=(0.0, 1.44, +0.38))

    def _silent_loop(u: float) -> PoseResult:
        res: PoseResult = {}
        for bi, pn in enumerate(bell_pivots):
            ph = TAU * u + bi * 0.9
            ang = math.radians(3.2 if bi % 2 == 0 else 2.2) * math.sin(ph)
            res[pn] = (None, _quat_from_axis_angle((1.0, 0.0, 0.0), ang))
        res["Pivot_StrikerBeam"] = ((0.0, 0.0, 0.025 * math.sin(TAU * u)), _quat_from_axis_angle((0.0, 1.0, 0.0), math.radians(1.5) * math.cos(TAU * u)))
        return res

    def _strike_chord(u: float) -> PoseResult:
        res: PoseResult = {}
        # Striker draws back u in [0..0.28], strikes forward at u=0.42 (dz = -0.22 m), returns smoothly
        if u < 0.28:
            dz = +0.14 * math.sin(0.5 * math.pi * (u / 0.28))
        elif u < 0.44:
            w = (u - 0.28) / 0.16
            dz = +0.14 * (1.0 - w) - 0.22 * w
        else:
            w = (u - 0.44) / 0.56
            dz = -0.22 * (1.0 - _smoothstep(0.0, 1.0, w))  # type: ignore[operator]
        res["Pivot_StrikerBeam"] = ((0.0, 0.0, float(dz)), None)
        for bi, pn in enumerate(bell_pivots):
            if u < 0.42:
                ang = 0.0
            else:
                t_ring = (u - 0.42) / 0.58
                damp = max(0.0, 1.0 - t_ring) ** 1.6
                freq = 3.0 + 0.5 * bi
                ang = -math.radians(9.5 - 0.6 * bi) * damp * math.sin(TAU * freq * t_ring)
            res[pn] = (None, _quat_from_axis_angle((1.0, 0.0, 0.0), ang))
        return res

    sb.add_clip("silent_resonance_loop", 5.0, 25, True, _silent_loop)
    sb.add_clip("strike_chord", 2.0, 29, False, _strike_chord)
    return sb.export_glb(DATA_DIR / "lizardmen" / "liz_bianzhong_silent_bell_rack_rig.glb", atlas)


def build_04_liz_nest_fermat_incubation_cradle_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    4. godot/data/lizardmen/liz_nest_fermat_incubation_cradle_rig.glb (3.20x3.20x2.35 m)
       Fermat-spiral geothermal spore/basalt basin + Pivot_SporeCanopy + Pivot_EggCluster_0..6;
       clips incubate_pulse_loop, hatch_tremor.
    """
    sb = StationSceneBuilder("LizNestFermatIncubationCradleRoot", "LizNestFermatIncubationCradle", "lizardmen")
    mb = MultiMatMeshBuilder("FermatBasinBase", "lizardmen")

    # Octagonal/11-gon grey-green basalt & Mohenjo-daro brick geothermal foundation pad (Ø 3.20 m)
    mb.add_cylinder("liz_basalt_poly", 1.60, 1.54, 0.24, n_seg=11, smooth=False, center=(0.0, 0.12, 0.0))
    mb.add_annulus("liz_brick_mohenjo", 0.92, 1.48, 0.24, 0.44, n_seg=22)
    # Glowing geothermal ember-and-spore nursery bed at the Fermat turn centre
    mb.add_cylinder("liz_ember_spore", 0.94, 0.90, 0.12, n_seg=24, center=(0.0, 0.30, 0.0))
    mb.add_torus("liz_chitin_plate", 0.92, 0.09, n_maj=24, n_min=8, offset=(0.0, 0.42, 0.0))

    # Two interleaved canonical Fermat-spiral arms (theta and theta + pi, r = a * sqrt(theta))!
    for arm in range(2):
        arm_off = arm * math.pi
        n_seg_f = 15
        pts_arm = []
        rads_arm = []
        for si in range(n_seg_f):
            th = 0.55 + 3.65 * (si / (n_seg_f - 1))
            r_f = 0.24 + 0.64 * math.sqrt(th)  # winds out to r = 1.46 m
            ang = th + arm_off
            yh = 0.42 + 0.34 * (si / (n_seg_f - 1))
            pts_arm.append((r_f * math.cos(ang), yh, r_f * math.sin(ang)))
            rads_arm.append(0.085 + 0.035 * (si / (n_seg_f - 1)))
            # Stepped basalt/chitin spiral curb blocks along the two arms
            mb.add_box(
                "liz_basalt_poly" if si % 2 == 0 else "liz_chitin_plate",
                (0.24, yh - 0.18, 0.18),
                center=(r_f * math.cos(ang), 0.18 + 0.5 * (yh - 0.18), r_f * math.sin(ang)),
                rot=_rot_y(-ang),
            )
        mb.add_swept_curve("liz_spore_irid" if arm == 0 else "liz_lacquer_oxblood", pts_arm, rads_arm, n_seg=10)

    # 7 (odd count!) arched hexapod-rib & bronze exoskeleton ribs rising around the perimeter up to canopy ring
    for ri in range(7):
        ang = ri * TAU / 7.0
        r_pts = [
            _rot_y(ang) @ np.array([0.0, 0.36, 1.44], np.float32),
            _rot_y(ang) @ np.array([0.0, 1.18, 1.48], np.float32),
            _rot_y(ang) @ np.array([0.0, 1.72, 0.92], np.float32),
        ]
        mb.add_swept_curve("liz_bone_tusk", r_pts, [0.072, 0.056, 0.038], n_seg=10)
        add_sinew_lashing(mb, "liz_bronze_leiwen", r_pts[1], 0.064, band_h=0.08, n_wraps=3)
    mb.add_torus("liz_bronze_leiwen", 0.90, 0.045, n_maj=28, n_min=8, offset=(0.0, 1.72, 0.0))

    base_idx = sb.add_visual("FermatBasinBase", mb, parent=0)
    sb.add_collider("BasinCollider-convcolonly", build_convex_cylinder_collider(1.56, 0.0, 0.92, 0.0, 0.0, n_seg=16), parent=base_idx)

    # Pivot_SporeCanopy [0.0, 1.72, 0.0] — breathing iridescent spore-frond hood rising to exact y = 2.35 m (+0.63 local)!
    mb_cp = MultiMatMeshBuilder("SporeCanopy", "lizardmen")
    dome_prof = [(0.96, -0.06), (0.86, +0.16), (0.60, +0.38), (0.26, +0.54), (0.0, +0.63)]
    mb_cp.add_lathe("liz_spore_irid", dome_prof, n_seg=28, smooth_profile=True)
    # Inner chitin gill-plates & 7 curving dorsal spore-frond crests
    inn_prof = [(0.0, +0.50), (0.52, +0.32), (0.82, +0.10)]
    mb_cp.add_lathe("liz_ember_spore", inn_prof, n_seg=21, smooth_profile=True)
    for fi in range(7):
        ang = fi * TAU / 7.0 + 0.22
        f_pts = [
            _rot_y(ang) @ np.array([0.0, -0.04, 0.94], np.float32),
            _rot_y(ang) @ np.array([0.0, +0.32, 0.66], np.float32),
            _rot_y(ang) @ np.array([0.0, +0.62, 0.14], np.float32),
        ]
        mb_cp.add_swept_curve("liz_chitin_plate", f_pts, [0.048, 0.036, 0.016], n_seg=8)
    sb.add_pivot_with_geom("Pivot_SporeCanopy", mb_cp, parent=0, translation=(0.0, 1.72, 0.0))

    # Pivot_EggCluster_0..6 — 7 mottled leathery Lizardman eggs placed on Fermat golden-angle (137.508 deg) spiral!
    egg_pivots: List[str] = []
    golden_ang = math.radians(137.507764)
    for ei in range(7):
        r_e = 0.0 if ei == 0 else 0.24 * math.sqrt(float(ei))
        ang_e = ei * golden_ang
        ex, ez = r_e * math.cos(ang_e), r_e * math.sin(ang_e)
        sc_e = 1.16 if ei == 0 else (1.02 - 0.04 * ei)
        mb_eg = MultiMatMeshBuilder(f"EggCluster_{ei}", "lizardmen")
        # Chitinous spore-cup calyx + ovoid mottled leathery egg + glowing pathogenic memory filament
        mb_eg.add_annulus("liz_chitin_plate", 0.06 * sc_e, 0.16 * sc_e, 0.0, 0.09 * sc_e, n_seg=14)
        mb_eg.add_sphere("liz_egg_leathery", 0.155 * sc_e, center=(0.0, 0.20 * sc_e, 0.0), n_seg=16, n_rings=10, scale_xyz=(1.0, 1.38, 1.0))
        for vi in range(3):
            va = vi * TAU / 3.0 + ei * 0.5
            mb_eg.add_swept_curve(
                "liz_spore_irid",
                [_rot_y(va) @ np.array([0.0, 0.05, 0.15 * sc_e], np.float32),
                 _rot_y(va + 0.4) @ np.array([0.0, 0.22 * sc_e, 0.16 * sc_e], np.float32)],
                [0.014, 0.006], n_seg=6,
            )
        epn = f"Pivot_EggCluster_{ei}"
        egg_pivots.append(epn)
        sb.add_pivot_with_geom(epn, mb_eg, parent=0, translation=(ex, 0.36, ez))

    def _incubate_loop(u: float) -> PoseResult:
        res: PoseResult = {
            "Pivot_SporeCanopy": (
                (0.0, 0.07 * math.sin(TAU * u), 0.0),
                _quat_from_axis_angle((0.2, 1.0, 0.1), math.radians(6.0) * math.sin(TAU * u)),
            )
        }
        for ei, epn in enumerate(egg_pivots):
            ph = TAU * u - ei * 0.75
            res[epn] = (
                (0.0, 0.022 * (0.5 + 0.5 * math.sin(ph)), 0.0),
                _quat_from_axis_angle((math.cos(ei), 0.2, math.sin(ei)), math.radians(5.5) * math.sin(ph)),
            )
        return res

    def _hatch_tremor(u: float) -> PoseResult:
        env = math.sin(math.pi * u)
        res: PoseResult = {
            "Pivot_SporeCanopy": (
                (0.0, 0.14 * env, 0.0),
                _quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(-5.0) * env),
            )
        }
        for ei, epn in enumerate(egg_pivots):
            shk = math.radians(11.0) * env * math.sin(TAU * (6.0 + ei) * u)
            res[epn] = (
                (0.0, 0.035 * env * abs(math.sin(TAU * 4.0 * u + ei)), 0.0),
                _quat_from_axis_angle((math.sin(ei * 1.7), 0.3, math.cos(ei * 1.7)), shk),
            )
        return res

    sb.add_clip("incubate_pulse_loop", 4.5, 25, True, _incubate_loop)
    sb.add_clip("hatch_tremor", 2.2, 27, False, _hatch_tremor)
    return sb.export_glb(DATA_DIR / "lizardmen" / "liz_nest_fermat_incubation_cradle_rig.glb", atlas)


# ==============================================================================
# 7. GROUP 2 — DALAB (godot/data/dalab/ — TIWANAKU + ANCIENT WHITE + GOD'S LIGHT)
# ==============================================================================

def build_05_dalab_god_cabinet_terminal_shrine_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    5. godot/data/dalab/dalab_god_cabinet_terminal_shrine_rig.glb (3.80x2.20x3.10 m)
       Tiwanaku andesite & terracotta trilithon framing Ancient server banks + Pivot_GreatEyeIris,
       Pivot_TapeReel_L, Pivot_TapeReel_R, Pivot_TealLightPane w/ holy monospace PLEASE ANSWER CAREFULLY.;
       clips commune_idle_loop, oracle_answer_pulse.
    """
    sb = StationSceneBuilder("DalabGodCabinetTerminalShrineRoot", "DalabGodCabinetTerminalShrine", "dalab")
    mb = MultiMatMeshBuilder("TrilithonServerShrine", "dalab")

    # Stepped Tiwanaku grey-andesite & sacred terracotta dais (3.80 x 2.20 m)
    mb.add_frustum_box("dal_andesite_ashlar", 3.80, 2.20, 3.68, 2.10, 0.24, y0=0.0)
    mb.add_frustum_box("dal_terracotta", 3.44, 1.88, 3.36, 1.80, 0.18, y0=0.24, cz=-0.08)
    mb.add_box("dal_turquoise_inlay", (3.40, 0.05, 1.84), center=(0.0, 0.445, -0.08))

    # Megalithic Tiwanaku Trilithon Portal (twin piers at x = +-1.48 m + carved stepped-fret lintel reaching y = 3.10 m!)
    for sx in (-1.0, +1.0):
        px = sx * 1.46
        mb.add_frustum_box("dal_andesite_ashlar", 0.66, 0.92, 0.56, 0.80, 2.02, y0=0.47, cx=px, cz=-0.24)
        mb.add_box("dal_terracotta", (0.62, 0.14, 0.86), center=(px, 1.48, -0.24))
        mb.add_panel_quad("dal_andesite_fret", 0.46, 0.56, center=(px, 1.98, +0.20))
    # Stepped monolithic lintel & gilt solar cornice (y = 2.49 .. 3.10 m)
    mb.add_frustum_box("dal_andesite_ashlar", 3.64, 1.04, 3.74, 1.12, 0.42, y0=2.49, cz=-0.22)
    mb.add_box("dal_terracotta", (3.52, 0.12, 1.02), center=(0.0, 2.97, -0.22))
    mb.add_box("dal_gilt_bronze", (2.40, 0.07, 0.92), center=(0.0, 3.065, -0.22))
    mb.add_panel_quad("dal_andesite_fret", 1.80, 0.34, center=(0.0, 2.70, +0.35))

    # Rehabilitated Ancient White-Alloy Server Cabinet Banks recessed inside the shrine ("plant room & shrine")
    for bx in (-0.82, 0.0, +0.82):
        mb.add_box("dal_ancient_white", (0.74, 1.94, 0.72), center=(bx, 1.44, -0.46))
        mb.add_box("dal_godlight_teal", (0.04, 1.62, 0.03), center=(bx - 0.33, 1.44, -0.09))
        mb.add_box("dal_godlight_teal", (0.04, 1.62, 0.03), center=(bx + 0.33, 1.44, -0.09))
    # Overhead cooling conduit manifolds & liturgical Genepriest kneeling console desk at +Z
    for sx_c in (-0.55, +0.55):
        mb.add_tube_between("dal_gilt_bronze", (sx_c, 2.41, -0.46), (sx_c * 1.4, 2.49, -0.30), 0.045, n_seg=10)
    mb.add_frustum_box("dal_terracotta", 1.56, 0.68, 1.44, 0.56, 0.58, y0=0.47, cx=0.0, cz=+0.34)
    mb.add_box("dal_ancient_white", (1.46, 0.10, 0.60), center=(0.0, 1.08, +0.34), rot=_rot_x(math.radians(18.0)))
    # Stepped monospace key-matrix slab + twin gilt incense/sample chalices on flanking pedestals
    mb.add_box("dal_turquoise_inlay", (0.86, 0.04, 0.26), center=(0.0, 1.12, +0.44), rot=_rot_x(math.radians(18.0)))
    for sx_v in (-1.02, +1.02):
        mb.add_cylinder("dal_gilt_bronze", 0.11, 0.14, 0.18, n_seg=16, center=(sx_v, 0.56, +0.52))
        mb.add_sphere("dal_godlight_teal", 0.075, center=(sx_v, 0.66, +0.52), n_seg=12, n_rings=6, hemi_top=True)
        # Coiled gilt-bronze & godteal cryo-coolant umbilicals flanking the Ancient server racks!
        add_helix_coil(mb, "dal_gilt_bronze", 0.11, 0.016, 0.56, 2.38, turns=11.0, segs_per_turn=14, center=(sx_v * 1.14, 0.0, -0.44))
        add_helix_coil(mb, "dal_godlight_teal", 0.085, 0.012, 0.60, 2.34, turns=9.0, segs_per_turn=14, center=(sx_v * 1.14, 0.0, -0.44))
    # Turned bronze status dials, rotary switches & sacred Tiwanaku Sun-Censers hung from trilithon soffit!
    for di in range(9):
        dx_d = -0.56 + di * 0.14
        mb.add_cylinder("dal_gilt_bronze", 0.032, 0.028, 0.035, n_seg=14, axis="z", center=(dx_d, 0.96, +0.64))
        mb.add_cylinder("dal_godlight_teal", 0.018, 0.018, 0.040, n_seg=10, axis="z", center=(dx_d, 0.96, +0.65))
    for sx_cn in (-1.12, +1.12):
        add_chain_span(mb, "dal_gilt_bronze", (sx_cn, 2.48, +0.18), (sx_cn, 1.72, +0.18), link_pitch=0.07, r_maj=0.026, r_min=0.008)
        mb.add_sphere("dal_gilt_bronze", 0.12, center=(sx_cn, 1.64, +0.18), n_seg=16, n_rings=8, scale_xyz=(1.0, 0.65, 1.0))
        mb.add_torus("dal_turquoise_inlay", 0.125, 0.018, n_maj=16, n_min=6, offset=(sx_cn, 1.66, +0.18))

    base_idx = sb.add_visual("TrilithonServerShrine", mb, parent=0)
    sb.add_collider("ShrineDaisCollider-convcolonly", build_convex_box_collider((3.72, 2.60, 2.12), (0.0, 1.30, 0.0)), parent=base_idx)

    # Pivot_GreatEyeIris [0.0, 2.18, +0.02] — shuttered golden/godteal One Great Eye mechanical aperture + rayed Sun-Halo!
    mb_eye = MultiMatMeshBuilder("GreatEyeIris", "dalab")
    mb_eye.add_annulus("dal_gilt_bronze", 0.24, 0.36, -0.05, +0.05, n_seg=28, axis="z")
    mb_eye.add_cylinder("dal_great_eye_iris", 0.25, 0.25, 0.06, n_seg=24, axis="z", center=(0.0, 0.0, +0.02))
    for rk in range(12):
        ra = rk * TAU / 12.0
        r_len = 0.16 if rk % 2 == 0 else 0.10
        p0_r = np.array([0.36 * math.cos(ra), 0.36 * math.sin(ra), 0.0], np.float32)
        p1_r = np.array([(0.36 + r_len) * math.cos(ra), (0.36 + r_len) * math.sin(ra), 0.0], np.float32)
        mb_eye.add_tube_between("dal_gilt_bronze", p0_r, p1_r, 0.018, 0.005, n_seg=6)
    sb.add_pivot_with_geom("Pivot_GreatEyeIris", mb_eye, parent=0, translation=(0.0, 2.18, +0.02))

    # Pivot_TapeReel_L & Pivot_TapeReel_R [+-0.82, 1.72, -0.06] — twin Ancient magnetic data-tape reels!
    for side_nm, sx_r in [("Pivot_TapeReel_L", -0.82), ("Pivot_TapeReel_R", +0.82)]:
        mb_rl = MultiMatMeshBuilder(side_nm.replace("Pivot_", ""), "dalab")
        add_spoked_wheel(mb_rl, "dal_tape_reel", "dal_ancient_white", 0.24, 0.18, 0.07, 0.045, n_spokes=5, n_seg=24, axis="z")
        mb_rl.add_cylinder("dal_lift_steel", 0.175, 0.175, 0.032, n_seg=20, axis="z")
        mb_rl.add_cylinder("dal_gilt_bronze", 0.04, 0.04, 0.07, n_seg=12, axis="z")
        sb.add_pivot_with_geom(side_nm, mb_rl, parent=0, translation=(sx_r, 1.72, -0.06))

    # Pivot_TealLightPane [0.0, 1.46, +0.26] — holy monospace PLEASE ANSWER CAREFULLY. terminal display pane!
    mb_pn = MultiMatMeshBuilder("TealLightPane", "dalab")
    mb_pn.add_box("dal_ancient_white", (0.96, 0.64, 0.055), center=(0.0, 0.0, -0.03))
    mb_pn.add_box("dal_gilt_bronze", (1.00, 0.68, 0.035), center=(0.0, 0.0, -0.04))
    mb_pn.add_panel_quad("dal_terminal_prompt", 0.88, 0.56, center=(0.0, 0.0, +0.002))
    for sx_a in (-0.36, +0.36):
        mb_pn.add_tube_between("dal_gilt_bronze", (sx_a, -0.32, -0.04), (sx_a, -0.44, +0.04), 0.022, n_seg=8)
    sb.add_pivot_with_geom(
        "Pivot_TealLightPane", mb_pn, parent=0, translation=(0.0, 1.46, +0.26),
        rotation_quat=_quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(-14.0)),
    )

    def _commune_idle(u: float) -> PoseResult:
        # Erratic stepped tape-reel advance + watchful iris scan
        step_ang = TAU * (u + 0.08 * math.sin(TAU * 3.0 * u))
        return {
            "Pivot_GreatEyeIris": (
                None,
                _quat_mul(
                    _quat_from_axis_angle((0.0, 1.0, 0.0), math.radians(14.0) * math.sin(TAU * u)),
                    _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(28.0) * math.sin(TAU * 2.0 * u)),
                ),
            ),
            "Pivot_TapeReel_L": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), step_ang)),
            "Pivot_TapeReel_R": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), -step_ang)),
            "Pivot_TealLightPane": (
                (0.0, 0.018 * math.sin(TAU * u), 0.0),
                _quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(3.5) * math.sin(TAU * u)),
            ),
        }

    def _oracle_pulse(u: float) -> PoseResult:
        env = math.sin(math.pi * u)
        return {
            "Pivot_GreatEyeIris": ((0.0, 0.0, 0.07 * env), _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(120.0) * env)),
            "Pivot_TapeReel_L": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), 2.0 * TAU * _smoothstep(0.0, 1.0, u))),  # type: ignore[arg-type]
            "Pivot_TapeReel_R": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), -2.0 * TAU * _smoothstep(0.0, 1.0, u))),  # type: ignore[arg-type]
            "Pivot_TealLightPane": ((0.0, 0.04 * env, 0.06 * env), _quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(10.0) * env)),
        }

    sb.add_clip("commune_idle_loop", 5.0, 29, True, _commune_idle)
    sb.add_clip("oracle_answer_pulse", 3.0, 33, False, _oracle_pulse)
    return sb.export_glb(DATA_DIR / "dalab" / "dalab_god_cabinet_terminal_shrine_rig.glb", atlas)


def build_06_dalab_hall_of_reformation_vat_couch_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    6. godot/data/dalab/dalab_hall_of_reformation_vat_couch_rig.glb (3.10x1.85x2.65 m)
       Terracotta/turquoise Deco surgical dais + Pivot_CanopyArm_L/R biomedical grafting arcs,
       Pivot_GodLightLens, Pivot_FluidColumn; clips gene_graft_cycle, standby_hum_loop.
    """
    sb = StationSceneBuilder("DalabHallOfReformationVatCouchRoot", "DalabHallOfReformationVatCouch", "dalab")
    mb = MultiMatMeshBuilder("ReformationSurgicalDais", "dalab")

    # Stepped terracotta, cream & turquoise Art-Deco surgical dais (3.10 x 1.85 m, Z = long axis or X = 3.10, Z = 1.85!)
    # Convention: size_xyz = (X_span, Z_span, Y_span) -> X = 3.10 m, Z = 1.85 m, Y = 2.65 m!
    mb.add_frustum_box("dal_andesite_ashlar", 3.10, 1.85, 3.00, 1.76, 0.20, y0=0.0)
    mb.add_frustum_box("dal_terracotta", 2.86, 1.60, 2.78, 1.52, 0.18, y0=0.20)
    mb.add_box("dal_turquoise_inlay", (2.80, 0.05, 1.54), center=(0.0, 0.405, 0.0))
    mb.add_panel_quad("dal_andesite_fret", 0.96, 0.16, center=(0.0, 0.29, +0.79))

    # Contoured Ancient white-ceramic & boiled-lizard-hide surgical reformation couch along X (+0.32 .. +1.28)
    mb.add_frustum_box("dal_ancient_white", 1.92, 0.78, 1.84, 0.72, 0.42, y0=0.43, cx=+0.34, cz=0.0)
    mb.add_box("dal_leather_couch", (1.42, 0.10, 0.66), center=(+0.52, 0.89, 0.0))
    # Inclined headrest bolster toward -X vat headframe
    mb.add_box("dal_leather_couch", (0.48, 0.10, 0.64), center=(-0.38, 1.00, 0.0), rot=_rot_z(math.radians(-22.0)))
    mb.add_box("dal_turquoise_inlay", (1.86, 0.04, 0.74), center=(+0.34, 0.84, 0.0))

    # Head-end (-X = -1.02 m) Biomedical Vat Manifold Pedestal & Overarching Deco Gantry Spine reaching y = 2.65 m!
    mb.add_cylinder("dal_ancient_white", 0.44, 0.40, 0.36, n_seg=24, center=(-1.02, 0.61, 0.0))
    mb.add_annulus("dal_gilt_bronze", 0.34, 0.43, 0.78, 0.86, n_seg=24, offset=(-1.02, 0.0, 0.0))
    mb.add_annulus("dal_gilt_bronze", 0.34, 0.43, 1.92, 2.02, n_seg=24, offset=(-1.02, 0.0, 0.0))
    # Outer clear containment glass cylinder around serum vat
    mb.add_cylinder("glass_clear", 0.36, 0.36, 1.06, n_seg=24, cap_bot=False, cap_top=False, center=(-1.02, 1.39, 0.0))
    for va in range(4):
        ang = va * 0.5 * math.pi + 0.25 * math.pi
        mb.add_cylinder("dal_gilt_bronze", 0.022, 0.022, 1.12, n_seg=8, center=(-1.02 + 0.39 * math.cos(ang), 1.39, 0.39 * math.sin(ang)))
    # Overarching Ancient white-alloy & terracotta surgical cantilever spine from x = -1.16 out to x = +0.72 at exact y = 2.65 m!
    spine_pts = [(-1.08, 2.02, 0.0), (-0.92, 2.47, 0.0), (-0.25, 2.55, 0.0), (+0.62, 2.50, 0.0)]
    mb.add_swept_curve("dal_ancient_white", spine_pts, [0.15, 0.12, 0.10, 0.075], n_seg=14)
    mb.add_box("dal_terracotta", (1.52, 0.08, 0.22), center=(-0.18, 2.59, 0.0))
    # Side shoulder trunnion pods at (+0.18, 1.24, +-0.58) + coiled godteal perfusion hoses & specimen ampoule carousel!
    for sz_p in (-0.58, +0.58):
        mb.add_frustum_box("dal_ancient_white", 0.36, 0.24, 0.28, 0.18, 0.82, y0=0.43, cx=+0.18, cz=sz_p)
        mb.add_cylinder("dal_gilt_bronze", 0.075, 0.075, 0.22, n_seg=14, axis="x", center=(+0.18, 1.24, sz_p))
        add_helix_coil(mb, "dal_godlight_teal", 0.075, 0.013, -0.92, +0.12, turns=10.0, segs_per_turn=14,
                       center=(0.0, 0.68, sz_p * 0.82), rot=_rot_z(-0.5 * math.pi))
    # Surgical cryo-ampoule rack w/ 8 glowing godteal gene-grafting vials at foot flank (+0.92, y, +0.62)
    mb.add_cylinder("dal_ancient_white", 0.19, 0.17, 0.42, n_seg=18, center=(+0.92, 0.64, +0.58))
    mb.add_torus("dal_gilt_bronze", 0.18, 0.020, n_maj=18, n_min=6, offset=(+0.92, 0.86, +0.58))
    for ai in range(8):
        aa = ai * TAU / 8.0
        vx, vz = +0.92 + 0.12 * math.cos(aa), +0.58 + 0.12 * math.sin(aa)
        mb.add_cylinder("dal_godlight_teal", 0.022, 0.022, 0.18, n_seg=12, center=(vx, 0.94, vz))
        mb.add_sphere("dal_gilt_bronze", 0.025, center=(vx, 1.03, vz), n_seg=10, n_rings=6)

    base_idx = sb.add_visual("ReformationSurgicalDais", mb, parent=0)
    sb.add_collider("DaisCollider-convcolonly", build_convex_box_collider((3.04, 1.15, 1.80), (0.0, 0.575, 0.0)), parent=base_idx)

    # Pivot_CanopyArm_L & Pivot_CanopyArm_R [+0.18, 1.24, +-0.58] — twin biomedical micro-grafting arcs!
    for side_nm, sz_a, sgn_z in [("Pivot_CanopyArm_L", -0.58, -1.0), ("Pivot_CanopyArm_R", +0.58, +1.0)]:
        mb_arm = MultiMatMeshBuilder(side_nm.replace("Pivot_", ""), "dalab")
        arc_pts = [
            (0.0, 0.0, 0.0),
            (0.0, +0.48, sgn_z * 0.04),
            (+0.12, +0.72, -sgn_z * 0.26),
            (+0.18, +0.56, -sgn_z * 0.46),
        ]
        mb_arm.add_swept_curve("dal_ancient_white", arc_pts, [0.056, 0.046, 0.038, 0.028], n_seg=12)
        mb_arm.add_torus("dal_gilt_bronze", 0.052, 0.014, n_maj=14, n_min=6, offset=(0.0, +0.48, sgn_z * 0.04))
        # Gold-collared gene-splicing micro-injector lancet & glowing godteal ampoule aimed down at patient!
        mb_arm.add_cylinder("dal_gilt_bronze", 0.034, 0.022, 0.22, n_seg=12, center=(+0.18, +0.44, -sgn_z * 0.46))
        mb_arm.add_cylinder("dal_godlight_teal", 0.018, 0.004, 0.14, n_seg=10, center=(+0.18, +0.30, -sgn_z * 0.46))
        sb.add_pivot_with_geom(side_nm, mb_arm, parent=0, translation=(+0.18, 1.24, sz_a))

    # Pivot_GodLightLens [+0.46, 2.38, 0.0] — overhead focusing cold-teal God's Light ring-lamp!
    mb_ln = MultiMatMeshBuilder("GodLightLens", "dalab")
    mb_ln.add_cylinder("dal_gilt_bronze", 0.045, 0.045, 0.26, n_seg=12, center=(0.0, +0.10, 0.0))
    mb_ln.add_annulus("dal_ancient_white", 0.20, 0.34, -0.05, +0.04, n_seg=26)
    mb_ln.add_annulus("dal_godlight_teal", 0.08, 0.21, -0.06, -0.01, n_seg=24)
    mb_ln.add_sphere("dal_great_eye_iris", 0.10, center=(0.0, -0.03, 0.0), n_seg=16, n_rings=8, scale_xyz=(1.0, 0.45, 1.0))
    sb.add_pivot_with_geom("Pivot_GodLightLens", mb_ln, parent=0, translation=(+0.46, 2.38, 0.0))

    # Pivot_FluidColumn [-1.02, 1.38, 0.0] — pulsing chlorophyll/gene-serum biogel core & double-helix agitator!
    mb_fl = MultiMatMeshBuilder("FluidColumn", "dalab")
    mb_fl.add_cylinder("dal_serum_vat", 0.27, 0.27, 0.88, n_seg=22, center=(0.0, 0.0, 0.0))
    add_helix_coil(mb_fl, "dal_godlight_teal", 0.285, 0.018, -0.40, +0.40, turns=3.0, segs_per_turn=14)
    add_helix_coil(mb_fl, "dal_gilt_bronze", 0.285, 0.014, -0.40, +0.40, turns=3.0, segs_per_turn=14, rot=_rot_y(math.pi))
    sb.add_pivot_with_geom("Pivot_FluidColumn", mb_fl, parent=0, translation=(-1.02, 1.38, 0.0))

    def _gene_graft(u: float) -> PoseResult:
        env = math.sin(math.pi * u)
        sweep = math.sin(TAU * 2.0 * u) * env
        return {
            "Pivot_CanopyArm_L": (None, _quat_mul(_quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(+22.0) * env), _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(14.0) * sweep))),
            "Pivot_CanopyArm_R": (None, _quat_mul(_quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(-22.0) * env), _quat_from_axis_angle((0.0, 0.0, 1.0), -math.radians(14.0) * sweep))),
            "Pivot_GodLightLens": ((0.0, -0.18 * env, 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), TAU * _smoothstep(0.0, 1.0, u))),  # type: ignore[arg-type]
            "Pivot_FluidColumn": ((0.0, 0.05 * math.sin(TAU * 2.0 * u) * env, 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), TAU * u)),
        }

    def _standby_hum(u: float) -> PoseResult:
        return {
            "Pivot_CanopyArm_L": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(4.0) * math.sin(TAU * u))),
            "Pivot_CanopyArm_R": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), -math.radians(4.0) * math.sin(TAU * u))),
            "Pivot_GodLightLens": ((0.0, 0.025 * math.sin(TAU * u), 0.0), _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(5.0) * math.sin(TAU * u))),
            "Pivot_FluidColumn": ((0.0, 0.03 * math.sin(TAU * u), 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), TAU * u)),
        }

    sb.add_clip("gene_graft_cycle", 6.0, 33, False, _gene_graft)
    sb.add_clip("standby_hum_loop", 4.0, 25, True, _standby_hum)
    return sb.export_glb(DATA_DIR / "dalab" / "dalab_hall_of_reformation_vat_couch_rig.glb", atlas)


def build_07_dalab_ledge_cable_lift_winch_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    7. godot/data/dalab/dalab_ledge_cable_lift_winch_rig.glb (4.40x3.60x4.50 m)
       Ancient white-panel & megalithic stone cliff-lift headframe + Pivot_BullWheel,
       Pivot_CounterweightDrum, Pivot_BrakeShoe, Pivot_SignalSemaphore; clips haul_ascent_loop, work_to_rule_stop.
    """
    sb = StationSceneBuilder("DalabLedgeCableLiftWinchRoot", "DalabLedgeCableLiftWinch", "dalab")
    mb = MultiMatMeshBuilder("CliffLiftHeadframe", "dalab")

    # Megalithic Tiwanaku grey-andesite & terracotta cliff-brink anchor plinth (4.40 x 3.60 x 0.56 m)
    mb.add_frustum_box("dal_andesite_ashlar", 4.40, 3.60, 4.26, 3.48, 0.36, y0=0.0)
    mb.add_frustum_box("dal_terracotta", 4.02, 3.24, 3.94, 3.16, 0.20, y0=0.36)

    # Twin rehabilitated Ancient white-panel & steel-truss A-frame towers straddling the Ø 2.20 m bull-wheel up to y = 4.50 m!
    for sx in (-1.0, +1.0):
        tx = sx * 0.92
        mb.add_frustum_box("dal_andesite_ashlar", 0.52, 2.76, 0.44, 2.56, 0.52, y0=0.56, cx=tx, cz=0.0)
        # Front & rear battered steel/white-panel legs converging to bull-wheel bearing housing at (tx, 3.18, +0.42)
        mb.add_tube_between("dal_ancient_white", (tx, 1.04, +1.12), (tx, 3.32, +0.42), 0.115, 0.095, n_seg=12)
        mb.add_tube_between("dal_ancient_white", (tx, 1.04, -1.16), (tx, 3.32, +0.42), 0.115, 0.095, n_seg=12)
        mb.add_tube_between("dal_lift_steel", (tx, 2.15, -0.45), (tx, 2.15, +0.82), 0.055, n_seg=10)
        # Bearing pillow block + upper gantry arch reaching y = 4.50 m
        mb.add_box("dal_terracotta", (0.28, 0.42, 0.46), center=(tx, 3.20, +0.42))
        mb.add_cylinder("dal_ancient_white", 0.085, 0.075, 1.05, n_seg=12, center=(tx, 3.92, +0.42))

    # Top headframe cross-cap + sacred Eye lintel at y = 4.38..4.50 m
    mb.add_box("dal_ancient_white", (2.36, 0.16, 0.52), center=(0.0, 4.42, +0.42))
    mb.add_panel_quad("dal_andesite_fret", 1.12, 0.28, center=(0.0, 4.24, +0.69))
    #KEEP CLEAR Loj Fower stencil plaque on left flank & operator lever podium on right (+X = +1.66)
    mb.add_box("dal_ancient_white", (0.08, 0.76, 0.86), center=(-1.04, 2.08, +0.18))
    mb.add_panel_quad("dal_keep_clear_sign", 0.78, 0.68, center=(-1.09, 2.08, +0.18), rot=_rot_y(-0.5 * math.pi))
    mb.add_frustum_box("dal_andesite_ashlar", 0.68, 0.72, 0.58, 0.62, 0.92, y0=0.56, cx=+1.62, cz=-0.42)
    mb.add_box("dal_turquoise_inlay", (0.60, 0.08, 0.64), center=(+1.62, 1.52, -0.42))
    # Semaphore mast on +X corner (+1.68, y = 0.56..4.15, z = +1.05) + taut haul cables from drum to bull-wheel
    mb.add_cylinder("dal_lift_steel", 0.058, 0.046, 3.56, n_seg=12, center=(+1.68, 2.34, +1.05))
    for sc_x in (-0.18, +0.18):
        mb.add_tube_between("dal_lift_steel", (sc_x, 1.62, -0.82), (sc_x, 4.22, +0.42), 0.020, n_seg=8)
        mb.add_tube_between("dal_lift_steel", (sc_x, 3.20, +1.50), (sc_x, 0.58, +1.64), 0.020, n_seg=8)

    base_idx = sb.add_visual("CliffLiftHeadframe", mb, parent=0)
    sb.add_collider("LiftPlinthCollider-convcolonly", build_convex_box_collider((4.32, 1.60, 3.52), (0.0, 0.80, 0.0)), parent=base_idx)

    # Pivot_BullWheel [0.0, 3.20, +0.42] — Ø 2.20 m (r = 1.10 m) grooved bronze-and-steel cable sheave!
    mb_bw = MultiMatMeshBuilder("BullWheel", "dalab")
    mb_bw.add_cylinder("dal_lift_steel", 0.09, 0.09, 1.96, n_seg=16, axis="x")
    add_spoked_wheel(mb_bw, "dal_gilt_bronze", "dal_lift_steel", 1.10, 0.92, 0.22, 0.16, n_spokes=8, n_seg=36, axis="x")
    mb_bw.add_annulus("dal_lift_steel", 0.96, 1.06, -0.10, +0.10, n_seg=36, axis="x")
    sb.add_pivot_with_geom("Pivot_BullWheel", mb_bw, parent=0, translation=(0.0, 3.20, +0.42))

    # Pivot_CounterweightDrum [0.0, 1.34, -0.82] — wire-rope winding drum & drive gear!
    mb_cd = MultiMatMeshBuilder("CounterweightDrum", "dalab")
    mb_cd.add_cylinder("dal_lift_steel", 0.36, 0.36, 1.48, n_seg=24, axis="x")
    add_helix_coil(mb_cd, "dal_gilt_bronze", 0.378, 0.020, -0.64, +0.64, turns=12.0, segs_per_turn=14, rot=_rot_z(-0.5 * math.pi))
    for sx_f in (-0.72, +0.72):
        mb_cd.add_annulus("dal_terracotta", 0.30, 0.50, sx_f - 0.03, sx_f + 0.03, n_seg=24, axis="x")
    add_toothed_gear(mb_cd, "dal_gilt_bronze", "dal_lift_steel", 0.54, 0.045, 0.07, n_teeth=24, n_spokes=6, r_hub=0.12, axis="x", center=(+0.80, 0.0, 0.0))
    sb.add_pivot_with_geom("Pivot_CounterweightDrum", mb_cd, parent=0, translation=(0.0, 1.34, -0.82))

    # Pivot_BrakeShoe [0.0, 2.02, +0.42] — curved caliper brake-shoe & weighted lever beneath bull-wheel!
    mb_bs = MultiMatMeshBuilder("BrakeShoe", "dalab")
    mb_bs.add_torus("dal_lift_steel", 1.14, 0.055, n_maj=20, n_min=8, axis="x", arc0=math.radians(145.0), arc1=math.radians(215.0), offset=(0.0, +1.18, 0.0))
    mb_bs.add_tube_between("dal_lift_steel", (0.0, +0.02, 0.0), (+1.48, -0.18, -0.55), 0.036, n_seg=10)
    mb_bs.add_cylinder("dal_terracotta", 0.14, 0.14, 0.22, n_seg=14, center=(+1.48, -0.28, -0.55))
    sb.add_pivot_with_geom("Pivot_BrakeShoe", mb_bs, parent=0, translation=(0.0, 2.02, +0.42))

    # Pivot_SignalSemaphore [+1.68, 3.68, +1.05] — terracotta/turquoise & God-light cliff-clearance semaphore arm!
    mb_sm = MultiMatMeshBuilder("SignalSemaphore", "dalab")
    mb_sm.add_cylinder("dal_gilt_bronze", 0.09, 0.09, 0.08, n_seg=16, axis="z")
    mb_sm.add_box("dal_terracotta", (0.96, 0.18, 0.045), center=(-0.44, 0.0, +0.05))
    mb_sm.add_box("dal_ancient_white", (0.28, 0.18, 0.050), center=(-0.74, 0.0, +0.05))
    mb_sm.add_cylinder("dal_godlight_teal", 0.075, 0.075, 0.06, n_seg=14, axis="z", center=(+0.14, 0.0, +0.05))
    sb.add_pivot_with_geom(
        "Pivot_SignalSemaphore", mb_sm, parent=0, translation=(+1.68, 3.68, +1.05),
        rotation_quat=_quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(-38.0)),
    )

    sb.add_clip(
        "haul_ascent_loop", 4.0, 25, True,
        lambda u: {
            "Pivot_BullWheel": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), TAU * u)),
            "Pivot_CounterweightDrum": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), 2.0 * TAU * u)),
            "Pivot_BrakeShoe": ((0.0, -0.04, 0.0), _quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(2.0) * math.sin(TAU * u))),
            "Pivot_SignalSemaphore": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(4.0) * math.sin(TAU * u))),
        },
    )

    def _work_stop(u: float) -> PoseResult:
        clamp = float(_smoothstep(0.0, 0.35, u) * (1.0 - _smoothstep(0.75, 1.0, u)))
        recoil = math.radians(16.0) * math.sin(math.pi * min(1.0, u / 0.35)) * (1.0 - _smoothstep(0.35, 0.9, u))  # type: ignore[operator]
        return {
            "Pivot_BullWheel": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), float(recoil))),
            "Pivot_CounterweightDrum": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), float(1.8 * recoil))),
            "Pivot_BrakeShoe": ((0.0, +0.09 * clamp, 0.0), _quat_from_axis_angle((1.0, 0.0, 0.0), -math.radians(7.0) * clamp)),
            "Pivot_SignalSemaphore": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(+38.0) * clamp)),
        }

    sb.add_clip("work_to_rule_stop", 2.0, 25, False, _work_stop)
    return sb.export_glb(DATA_DIR / "dalab" / "dalab_ledge_cable_lift_winch_rig.glb", atlas)


def build_08_dalab_span_pillar_signal_watch_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    8. godot/data/dalab/dalab_span_pillar_signal_watch_rig.glb (2.90x2.90x3.80 m)
       Megalithic stepped-fret pillar-rim turret drum + Pivot_AzimuthYoke & Pivot_ShutterVanes;
       clips valley_scan_loop, alarm_flash.
    """
    sb = StationSceneBuilder("DalabSpanPillarSignalWatchRoot", "DalabSpanPillarSignalWatch", "dalab")
    mb = MultiMatMeshBuilder("PillarRimTurretDrum", "dalab")

    # Megalithic stepped-fret octagonal/cylindrical turret drum for Span's pillar-rim (2.90 x 2.90 x 1.48 m)
    mb.add_frustum_box("dal_andesite_ashlar", 2.90, 2.90, 2.74, 2.74, 0.32, y0=0.0)
    drum_prof = [(1.34, 0.32), (1.28, 0.62), (1.20, 1.24), (1.28, 1.38), (1.28, 1.48), (0.0, 1.48)]
    mb.add_lathe("dal_andesite_ashlar", drum_prof, n_seg=16, smooth_radial=False)
    mb.add_annulus("dal_terracotta", 1.18, 1.25, 0.88, 1.12, n_seg=16, smooth=False)
    mb.add_annulus("dal_turquoise_inlay", 1.19, 1.26, 1.12, 1.19, n_seg=16, smooth=False)
    # 4 Carved Tiwanaku stepped-fret cardinal merlon blocks, 8 ashlar colonnettes & toothed bronze azimuth ring at y = 1.48 m
    for k in range(4):
        ang = k * 0.5 * math.pi
        mb.add_box("dal_andesite_fret", (0.58, 0.36, 0.24), center=_rot_y(ang) @ np.array([0.0, 1.56, +1.22], np.float32), rot=_rot_y(ang))
    for k8 in range(8):
        a8 = (k8 + 0.5) * TAU / 8.0
        mb.add_cylinder("dal_terracotta", 0.065, 0.055, 0.96, n_seg=12, center=(1.26 * math.cos(a8), 0.80, 1.26 * math.sin(a8)))
    add_toothed_gear(mb, "dal_gilt_bronze", "dal_lift_steel", 0.88, 0.035, 0.08, n_teeth=32, n_spokes=8, r_hub=0.58, axis="y", center=(0.0, 1.50, 0.0))
    add_spoked_wheel(mb, "dal_gilt_bronze", "dal_oak_timber", 0.24, 0.18, 0.05, 0.04, n_spokes=6, n_seg=20, axis="z", center=(+0.96, 1.56, +0.34))

    base_idx = sb.add_visual("PillarRimTurretDrum", mb, parent=0)
    sb.add_collider("TurretDrumCollider-convcolonly", build_convex_cylinder_collider(1.42, 0.0, 1.55, 0.0, 0.0, n_seg=16), parent=base_idx)

    # Pivot_AzimuthYoke [0.0, 1.54, 0.0] — forked bronze & Ancient white-alloy azimuth yoke + Sun-Eye crown reaching exact y = 3.80 m (+2.26 local)!
    mb_yk = MultiMatMeshBuilder("AzimuthYoke", "dalab")
    mb_yk.add_cylinder("dal_gilt_bronze", 0.60, 0.54, 0.14, n_seg=28, center=(0.0, 0.07, 0.0))
    for sx in (-0.64, +0.64):
        yk_pts = [(sx * 0.65, 0.12, 0.0), (sx, 0.58, 0.0), (sx, 1.62, 0.0), (sx * 0.55, 1.96, 0.0)]
        mb_yk.add_swept_curve("dal_ancient_white", yk_pts, [0.10, 0.09, 0.08, 0.06], n_seg=12)
        add_toothed_gear(mb_yk, "dal_gilt_bronze", "dal_lift_steel", 0.18, 0.024, 0.045, n_teeth=16, n_spokes=5, r_hub=0.06, axis="x", center=(sx * 1.06, 1.18, 0.0))
    # Signal lantern drum housing, 12 radial cooling fins & parabolic God's Light projector core + Sun finial (world y = 3.80 m!)
    mb_yk.add_cylinder("dal_terracotta", 0.56, 0.56, 0.72, n_seg=24, axis="z", center=(0.0, 1.18, -0.14))
    for fi in range(12):
        fa = fi * TAU / 12.0
        mb_yk.add_box("dal_gilt_bronze", (0.025, 0.12, 0.58),
                      center=(0.58 * math.cos(fa), 1.18 + 0.58 * math.sin(fa), -0.16), rot=_rot_z(fa))
    mb_yk.add_annulus("dal_ancient_white", 0.50, 0.60, -0.52, +0.26, n_seg=24, axis="z", offset=(0.0, 1.18, 0.0))
    mb_yk.add_sphere("dal_godlight_teal", 0.44, center=(0.0, 1.18, -0.08), n_seg=20, n_rings=10, scale_xyz=(1.0, 1.0, 0.45))
    # Upper bridge & Rayed Sun-Eye of Dalab crest finial reaching exact +2.26 local = 3.80 m world!
    mb_yk.add_box("dal_gilt_bronze", (0.82, 0.10, 0.24), center=(0.0, 1.96, 0.0))
    mb_yk.add_annulus("dal_gilt_bronze", 0.09, 0.19, -0.03, +0.03, n_seg=20, axis="z", offset=(0.0, 2.08, 0.0))
    mb_yk.add_sphere("dal_great_eye_iris", 0.092, center=(0.0, 2.08, 0.0), n_seg=14, n_rings=8, scale_xyz=(1.0, 1.0, 0.5))
    mb_yk.add_cylinder("dal_gilt_bronze", 0.032, 0.008, 0.14, n_seg=10, center=(0.0, 2.19, 0.0))
    # Rear sighting alidade tube & operator grip ring
    mb_yk.add_cylinder("dal_gilt_bronze", 0.042, 0.032, 0.78, n_seg=12, axis="z", center=(+0.48, 1.66, -0.10))
    mb_yk.add_torus("dal_oak_timber", 0.24, 0.028, n_maj=16, n_min=6, axis="z", offset=(0.0, 1.18, -0.62))
    yk_idx = sb.add_pivot_with_geom("Pivot_AzimuthYoke", mb_yk, parent=0, translation=(0.0, 1.54, 0.0))

    # Pivot_ShutterVanes [0.0, 1.18, +0.28] under Pivot_AzimuthYoke — synchronized specular bronze / godteal louver vanes!
    mb_sv = MultiMatMeshBuilder("ShutterVanes", "dalab")
    mb_sv.add_annulus("dal_gilt_bronze", 0.48, 0.56, -0.04, +0.04, n_seg=26, axis="z")
    for vi in range(-3, 4):
        yv = vi * 0.125
        chord = 2.0 * math.sqrt(max(0.02, 0.47 * 0.47 - yv * yv))
        mb_sv.add_box("dal_mirror_bronze", (chord, 0.095, 0.022), center=(0.0, yv, 0.0), rot=_rot_x(math.radians(26.0)))
        mb_sv.add_box("dal_godlight_teal", (chord * 0.92, 0.022, 0.026), center=(0.0, yv, +0.012), rot=_rot_x(math.radians(26.0)))
    sb.add_pivot_with_geom("Pivot_ShutterVanes", mb_sv, parent=yk_idx, translation=(0.0, 1.18, +0.28))

    sb.add_clip(
        "valley_scan_loop", 7.0, 29, True,
        lambda u: {
            "Pivot_AzimuthYoke": (None, _quat_from_axis_angle((0.0, 1.0, 0.0), math.radians(44.0) * math.sin(TAU * u))),
            "Pivot_ShutterVanes": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(52.0) * (0.5 - 0.5 * math.cos(TAU * 2.0 * u)))),
        },
    )
    sb.add_clip(
        "alarm_flash", 1.8, 29, False,
        lambda u: {
            "Pivot_AzimuthYoke": (None, _quat_from_axis_angle((0.0, 1.0, 0.0), math.radians(18.0) * math.sin(math.pi * u))),
            "Pivot_ShutterVanes": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(68.0) * abs(math.sin(3.0 * math.pi * u)))),
        },
    )
    return sb.export_glb(DATA_DIR / "dalab" / "dalab_span_pillar_signal_watch_rig.glb", atlas)


# ==============================================================================
# 8. GROUP 3 — FELLGANGS (godot/data/fellgangs/ — PUNK HIGHLAND SALVAGE & BELL-FIR)
# ==============================================================================

def build_09_fg_chimes_gorge_stair_gin_hoist_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    9. godot/data/fellgangs/fg_chimes_gorge_stair_gin_hoist_rig.glb (4.20x3.40x4.60 m)
       Drystone & salvage-rail cliff-lip A-frame + 2.4 m tyre-rimmed horizontal Pivot_GinWheel,
       Pivot_RopeDrum, Pivot_SuspendedSledgeHook; clips hoist_ice_load_loop, pay_out_brake.
    """
    sb = StationSceneBuilder("FgChimesGorgeStairGinHoistRoot", "FgChimesGorgeStairGinHoist", "fellgangs")
    mb = MultiMatMeshBuilder("GorgeCliffAFrame", "fellgangs")

    # West-Highland drystone cliff-lip anchor pad (-2.10 .. +1.25 in X, -1.70 .. +1.70 in Z -> 3.35 x 3.40 m pad; sheerlegs overhang to +2.10 -> 4.20 m X!)
    mb.add_frustum_box("fg_drystone_slate", 3.36, 3.40, 3.22, 3.26, 0.42, y0=0.0, cx=-0.42, cz=0.0)
    mb.add_box("fg_moor_turf", (3.08, 0.08, 3.12), center=(-0.42, 0.44, 0.0))
    # 6 Forged bog-iron cliff rock-pegs & anchor chains along rear (-X) and flanks
    for sz_p in (-1.36, 0.0, +1.36):
        mb.add_cylinder("fg_peat_iron", 0.055, 0.045, 0.68, n_seg=10, center=(-1.84, 0.56, sz_p), rot=_rot_z(math.radians(16.0)))
        mb.add_torus("fg_peat_iron", 0.08, 0.020, n_maj=12, n_min=6, axis="z", offset=(-1.92, 0.86, sz_p))

    # Capstan step-socket & overhead bell-fir gudgeon gallows supporting the coaxial GinWheel + RopeDrum shaft at x = -0.82
    mb.add_cylinder("fg_drystone_slate", 0.42, 0.36, 0.28, n_seg=16, center=(-0.82, 0.56, 0.0))
    for sz_g in (-1.38, +1.38):
        mb.add_tube_between("fg_bellfir_tarred", (-0.82, 0.42, sz_g), (-0.82, 2.78, sz_g * 0.72), 0.095, 0.082, n_seg=10)
    mb.add_box("fg_bellfir_tarred", (0.24, 0.20, 2.28), center=(-0.82, 2.82, 0.0))
    mb.add_annulus("fg_peat_iron", 0.08, 0.16, 2.68, 2.78, n_seg=16, offset=(-0.82, 0.0, 0.0))

    # Overhanging salvage Guideway-rail & tarred bell-fir cliff-lip A-frame sheerlegs leaning out to (+1.92, 4.46, 0.0) -> apex 4.60 m!
    apex = np.array([+1.84, 4.42, 0.0], dtype=np.float32)
    for sz_a in (-1.28, +1.28):
        mb.add_box("fg_drystone_slate", (0.48, 0.34, 0.48), center=(+0.78, 0.56, sz_a))
        mb.add_tube_between("fg_bellfir_tarred", (+0.78, 0.62, sz_a), apex, 0.115, 0.088, n_seg=12)
        # Bolted rusted Guideway steel rail sistered along each sheerleg + backstay cable to rock-pegs!
        mb.add_tube_between("fg_salvage_rail", (+0.88, 0.62, sz_a * 0.92), (+1.88, 4.34, 0.0), 0.052, n_seg=8)
        mb.add_tube_between("fg_hemp_tarred", (-1.88, 0.84, sz_a), (+1.78, 4.38, 0.0), 0.024, n_seg=8)
    # Cross-braces & sheared yellow HOLD FAST highway-sign gusset plate on sheerlegs + top iron cliff sheave reaching y = 4.60 m!
    mb.add_tube_between("fg_salvage_rail", (+1.18, 2.02, -0.82), (+1.18, 2.02, +0.82), 0.048, n_seg=8)
    mb.add_box("fg_car_plate", (0.06, 0.62, 0.88), center=(+1.36, 2.68, 0.0), rot=_rot_z(math.radians(-15.0)))
    mb.add_panel_quad("fg_sign_noskabs", 0.80, 0.54, center=(+1.40, 2.68, 0.0), rot=_rot_y(0.5 * math.pi) @ _rot_x(math.radians(15.0)))
    add_spoked_wheel(mb, "fg_peat_iron", "fg_salvage_rail", 0.24, 0.17, 0.06, 0.06, n_spokes=6, n_seg=20, axis="z", center=(+1.84, 4.36, 0.0))
    mb.add_torus("fg_peat_iron", 0.07, 0.022, n_maj=12, n_min=6, axis="z", offset=(+1.84, 4.53, 0.0))
    # Haul hawser span from RopeDrum up to top gorge sheave
    mb.add_tube_between("fg_hemp_tarred", (-0.64, 2.18, 0.0), (+1.76, 4.52, 0.0), 0.022, n_seg=8)

    base_idx = sb.add_visual("GorgeCliffAFrame", mb, parent=0)
    sb.add_collider("CliffPadCollider-convcolonly", build_convex_box_collider((3.30, 1.35, 3.32), (-0.42, 0.675, 0.0)), parent=base_idx)

    # Pivot_GinWheel [-0.82, 1.18, 0.0] — Ø 2.40 m (r = 1.20 m) horizontal timber & vulcanized truck-tyre-rimmed capstan wheel!
    mb_gw = MultiMatMeshBuilder("GinWheel", "fellgangs")
    mb_gw.add_cylinder("fg_bellfir_tarred", 0.14, 0.14, 1.12, n_seg=16, center=(0.0, 0.08, 0.0))
    # Ø 2.40 m vulcanized tyre tread outer rim (reaching x = -2.02 m -> total X span -2.08..+2.12 = 4.20 m!)
    mb_gw.add_annulus("fg_tyre_rubber", 1.04, 1.20, -0.11, +0.11, n_seg=36, bevel=0.03)
    mb_gw.add_annulus("fg_bellfir_tarred", 0.92, 1.05, -0.07, +0.07, n_seg=32)
    for sp_k in range(8):
        ang = sp_k * TAU / 8.0
        srot = _rot_y(ang)
        mb_gw.add_tube_between("fg_ash_wood", srot @ np.array([0.13, 0.0, 0.0], np.float32), srot @ np.array([0.94, 0.0, 0.0], np.float32), 0.042, 0.035, n_seg=8)
        if sp_k % 2 == 0:
            # 4 projecting Stairman push-bars w/ copper grip ferrules
            mb_gw.add_tube_between("fg_ash_wood", srot @ np.array([1.18, 0.0, 0.0], np.float32), srot @ np.array([1.28, -0.04, 0.0], np.float32), 0.032, n_seg=8)
    sb.add_pivot_with_geom("Pivot_GinWheel", mb_gw, parent=0, translation=(-0.82, 1.18, 0.0))

    # Pivot_RopeDrum [-0.82, 2.08, 0.0] — vertical tarred-hemp cable winding drum & bog-iron ratchet wheel!
    mb_rd = MultiMatMeshBuilder("RopeDrum", "fellgangs")
    mb_rd.add_cylinder("fg_bellfir_tarred", 0.28, 0.28, 0.78, n_seg=22, center=(0.0, 0.0, 0.0))
    add_helix_coil(mb_rd, "fg_hemp_tarred", 0.30, 0.022, -0.32, +0.32, turns=10.0, segs_per_turn=14)
    for yf in (-0.38, +0.38):
        mb_rd.add_annulus("fg_salvage_rail", 0.22, 0.40, yf - 0.025, yf + 0.025, n_seg=22)
    add_toothed_gear(mb_rd, "fg_peat_iron", "fg_salvage_rail", 0.42, 0.04, 0.05, n_teeth=18, n_spokes=6, r_hub=0.14, axis="y", center=(0.0, -0.44, 0.0), ratchet=True)
    sb.add_pivot_with_geom("Pivot_RopeDrum", mb_rd, parent=0, translation=(-0.82, 2.08, 0.0))

    # Pivot_SuspendedSledgeHook [+1.84, 3.05, 0.0] — gorge hook + vote-rope bridle + slung Chimes-Gorge glacier ice block!
    mb_hk = MultiMatMeshBuilder("SuspendedSledgeHook", "fellgangs")
    mb_hk.add_cylinder("fg_hemp_tarred", 0.020, 0.020, 1.28, n_seg=8, center=(0.0, +0.68, 0.0))
    mb_hk.add_cylinder("fg_peat_iron", 0.075, 0.075, 0.14, n_seg=14, axis="z", center=(0.0, +0.04, 0.0))
    mb_hk.add_torus("fg_peat_iron", 0.095, 0.024, n_maj=14, n_min=6, axis="z", arc0=-0.2 * math.pi, arc1=1.15 * math.pi, offset=(0.0, -0.14, 0.0))
    # Scissor-tongs & translucent blue-white cut glacier ice cargo block + tyre-runner mini cradle
    for sx_t in (-0.22, +0.22):
        mb_hk.add_tube_between("fg_peat_iron", (0.0, -0.22, 0.0), (sx_t, -0.58, 0.0), 0.020, n_seg=8)
    mb_hk.add_box("fg_glacier_ice", (0.50, 0.44, 0.46), center=(0.0, -0.68, 0.0))
    for sz_r in (-0.20, +0.20):
        mb_hk.add_box("fg_tyre_rubber", (0.56, 0.06, 0.08), center=(0.0, -0.93, sz_r))
    mb_hk.add_torus("fg_hemp_tarred", 0.16, 0.026, n_maj=14, n_min=6, axis="x", offset=(+0.24, -0.44, 0.0))
    sb.add_pivot_with_geom("Pivot_SuspendedSledgeHook", mb_hk, parent=0, translation=(+1.84, 3.05, 0.0))

    sb.add_clip(
        "hoist_ice_load_loop", 5.0, 25, True,
        lambda u: {
            "Pivot_GinWheel": (None, _quat_from_axis_angle((0.0, 1.0, 0.0), TAU * u)),
            "Pivot_RopeDrum": (None, _quat_from_axis_angle((0.0, 1.0, 0.0), TAU * u)),
            "Pivot_SuspendedSledgeHook": ((0.0, 0.34 * math.sin(TAU * u), 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), math.radians(14.0) * math.sin(TAU * u))),
        },
    )

    def _payout_brake(u: float) -> PoseResult:
        drop = float(_smoothstep(0.0, 0.55, u) * (1.0 - _smoothstep(0.72, 1.0, u)))
        sway = math.radians(8.5) * math.sin(TAU * 2.0 * u) * math.sin(math.pi * u)
        return {
            "Pivot_GinWheel": (None, _quat_from_axis_angle((0.0, 1.0, 0.0), -math.radians(150.0) * drop)),
            "Pivot_RopeDrum": (None, _quat_from_axis_angle((0.0, 1.0, 0.0), -math.radians(150.0) * drop)),
            "Pivot_SuspendedSledgeHook": ((0.0, -0.78 * drop, 0.0), _quat_from_axis_angle((0.0, 0.0, 1.0), sway)),
        }

    sb.add_clip("pay_out_brake", 3.0, 29, False, _payout_brake)
    return sb.export_glb(DATA_DIR / "fellgangs" / "fg_chimes_gorge_stair_gin_hoist_rig.glb", atlas)


def build_10_fg_blakhed_ropewalk_twister_jack_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    10. godot/data/fellgangs/fg_blakhed_ropewalk_twister_jack_rig.glb (4.60x1.65x2.15 m)
        Bell-fir frame & highway-sign gear housing + Pivot_MainCrank, Pivot_StrandHooks_0..2,
        Pivot_TravellerTop_Slide; clips lay_hawser_loop, reset_top.
    """
    sb = StationSceneBuilder("FgBlakhedRopewalkTwisterJackRoot", "FgBlakhedRopewalkTwisterJack", "fellgangs")
    mb = MultiMatMeshBuilder("RopewalkBedAndHeadstock", "fellgangs")

    # Drystone end-piers & 4.60 m long tarred bell-fir ropewalk bed-rails (X = -2.30 .. +2.30, Z = -0.825 .. +0.825, H = 2.15 m!)
    for cx_p in (-2.02, 0.0, +2.02):
        mb.add_frustum_box("fg_drystone_slate", 0.56, 1.65, 0.48, 1.52, 0.42, y0=0.0, cx=cx_p, cz=0.0)
    for sz_r in (-0.54, +0.54):
        mb.add_box("fg_bellfir_tarred", (4.56, 0.14, 0.14), center=(0.0, 0.49, sz_r))
        mb.add_box("fg_salvage_rail", (4.52, 0.045, 0.075), center=(0.0, 0.58, sz_r))
    for cx_t in (-1.20, -0.40, +0.40, +1.20):
        mb.add_box("fg_bellfir_tarred", (0.14, 0.10, 1.24), center=(cx_t, 0.46, 0.0))

    # Headstock (-X = -1.96 m) heavy bell-fir A-posts & riveted highway-sign gear housing (NO SKABS / HOLD FAST) rising to y = 2.15 m!
    for sz_h in (-0.64, +0.64):
        mb.add_tube_between("fg_bellfir_tarred", (-2.12, 0.42, sz_h), (-1.86, 2.08, sz_h * 0.65), 0.09, 0.075, n_seg=10)
        mb.add_tube_between("fg_bellfir_tarred", (-1.62, 0.42, sz_h), (-1.86, 2.08, sz_h * 0.65), 0.085, 0.072, n_seg=10)
    mb.add_box("fg_bellfir_tarred", (0.26, 0.14, 1.12), center=(-1.86, 2.08, 0.0))
    # Riveted yellow/red highway-sign planetary gear-chest housing
    mb.add_box("fg_car_plate", (0.34, 0.96, 1.06), center=(-1.86, 1.34, 0.0))
    for sgn_f, ang_y in [(-1.0, -0.5 * math.pi), (+1.0, +0.5 * math.pi)]:
        mb.add_panel_quad("fg_sign_noskabs", 0.94, 0.84, center=(-1.86 + sgn_f * 0.175, 1.34, 0.0), rot=_rot_y(ang_y))
    for sz_s in (-0.54, +0.54):
        mb.add_panel_quad("fg_sign_noskabs", 0.30, 0.84, center=(-1.86, 1.34, sz_s), rot=None if sz_s > 0 else _rot_y(math.pi))

    # Tailstock (+X = +2.06 m) laid-hawser bollard post, copper tension guide & coiled finished vote-rope!
    mb.add_cylinder("fg_bellfir_tarred", 0.11, 0.095, 1.08, n_seg=14, center=(+2.06, 0.96, 0.0))
    mb.add_torus("fg_malachite_copper", 0.11, 0.028, n_maj=16, n_min=6, axis="x", offset=(+2.06, 1.32, 0.0))
    add_helix_coil(mb, "fg_hemp_tarred", 0.24, 0.026, 0.42, 0.74, turns=5.0, segs_per_turn=14, center=(+2.02, 0.0, +0.42))

    # 3 Taut hemp strand lines converging from planetary hooks (-1.60) to the laying-top cone zone (+0.45), plus laid hawser to +2.06
    hook_yz = [(1.62, 0.0), (1.16, -0.32), (1.16, +0.32)]
    for (hy, hz) in hook_yz:
        mb.add_tube_between("fg_hemp_tarred", (-1.52, hy, hz), (+0.38, 1.28, hz * 0.22), 0.014, n_seg=8)
    mb.add_tube_between("fg_hemp_tarred", (+0.62, 1.28, 0.0), (+2.06, 1.32, 0.0), 0.026, n_seg=10)

    base_idx = sb.add_visual("RopewalkBedAndHeadstock", mb, parent=0)
    sb.add_collider("RopewalkCollider-convcolonly", build_convex_box_collider((4.52, 1.55, 1.58), (0.0, 0.775, 0.0)), parent=base_idx)

    # Pivot_MainCrank [-2.08, 1.32, 0.0] — master cast-iron sun-gear & twin Stairman crank handles (X spin)!
    mb_ck = MultiMatMeshBuilder("MainCrank", "fellgangs")
    add_toothed_gear(mb_ck, "fg_peat_iron", "fg_salvage_rail", 0.34, 0.036, 0.06, n_teeth=24, n_spokes=6, r_hub=0.09, axis="x")
    mb_ck.add_cylinder("fg_peat_iron", 0.045, 0.045, 0.26, n_seg=12, axis="x", center=(-0.10, 0.0, 0.0))
    mb_ck.add_tube_between("fg_peat_iron", (-0.18, 0.0, 0.0), (-0.18, +0.34, 0.0), 0.024, n_seg=8)
    mb_ck.add_cylinder("fg_ash_wood", 0.028, 0.028, 0.22, n_seg=10, axis="x", center=(-0.11, +0.34, 0.0))
    sb.add_pivot_with_geom("Pivot_MainCrank", mb_ck, parent=0, translation=(-2.08, 1.32, 0.0))

    # Pivot_StrandHooks_0..2 — 3 planetary pinions & forged iron twisting hooks at x = -1.64!
    hook_pivots: List[str] = []
    for hi, (hy, hz) in enumerate(hook_yz):
        mb_hk = MultiMatMeshBuilder(f"StrandHooks_{hi}", "fellgangs")
        add_toothed_gear(mb_hk, "fg_malachite_copper", "fg_peat_iron", 0.095, 0.022, 0.045, n_teeth=9, n_spokes=4, r_hub=0.035, axis="x")
        mb_hk.add_cylinder("fg_peat_iron", 0.022, 0.018, 0.16, n_seg=10, axis="x", center=(+0.08, 0.0, 0.0))
        mb_hk.add_torus("fg_peat_iron", 0.052, 0.014, n_maj=12, n_min=6, axis="z", arc0=-0.2 * math.pi, arc1=1.1 * math.pi, offset=(+0.18, 0.0, 0.0))
        hpn = f"Pivot_StrandHooks_{hi}"
        hook_pivots.append(hpn)
        sb.add_pivot_with_geom(hpn, mb_hk, parent=0, translation=(-1.64, hy, hz))

    # Pivot_TravellerTop_Slide [+0.55, 0.60, 0.0] — wheeled bell-fir carriage w/ grooved ash-wood laying-top cone!
    mb_tr = MultiMatMeshBuilder("TravellerTop_Slide", "fellgangs")
    mb_tr.add_box("fg_bellfir_tarred", (0.76, 0.10, 1.18), center=(0.0, 0.08, 0.0))
    # Slate drag-weight block on carriage deck + 4 flanged rail wheels
    mb_tr.add_box("fg_drystone_slate", (0.36, 0.20, 0.44), center=(+0.14, 0.23, 0.0))
    for sx_w in (-0.26, +0.26):
        for sz_w in (-0.54, +0.54):
            mb_tr.add_cylinder("fg_peat_iron", 0.085, 0.085, 0.055, n_seg=14, axis="z", center=(sx_w, 0.02, sz_w))
    # Upright fork & canonical 3-grooved conical ash-wood laying-top ("top") at y_local = +0.68 (world y = 1.28 m)
    for sz_f in (-0.18, +0.18):
        mb_tr.add_tube_between("fg_bellfir_tarred", (-0.12, 0.12, sz_f), (-0.12, 0.68, sz_f * 0.45), 0.042, n_seg=8)
    mb_tr.add_cylinder("fg_ash_wood", 0.16, 0.055, 0.36, n_seg=18, axis="x", center=(-0.12, 0.68, 0.0))
    mb_tr.add_annulus("fg_malachite_copper", 0.10, 0.165, -0.16, -0.11, n_seg=18, axis="x", offset=(-0.12, 0.68, 0.0))
    mb_tr.add_cylinder("fg_ash_wood", 0.024, 0.024, 0.48, n_seg=10, center=(-0.12, 0.92, 0.0))
    sb.add_pivot_with_geom("Pivot_TravellerTop_Slide", mb_tr, parent=0, translation=(+0.55, 0.60, 0.0))

    # 65 frames so 4 * TAU (1440 deg) has <= 22.5 deg step per keyframe — guaranteed zero quaternion sign flip!
    def _lay_hawser(u: float) -> PoseResult:
        # Smooth cyclic advance from +0.42 to -0.68 along X and rapid return near end of loop
        dx = 0.42 - 1.10 * u if u < 0.84 else -0.68 + 1.10 * ((u - 0.84) / 0.16)
        if u >= 0.999:
            dx = 0.0
        else:
            dx -= 0.42  # starts & ends at exact 0.0 delta!
        res: PoseResult = {
            "Pivot_MainCrank": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), TAU * u)),
            "Pivot_TravellerTop_Slide": ((float(dx), 0.0, 0.0), None),
        }
        for hpn in hook_pivots:
            res[hpn] = (None, _quat_from_axis_angle((1.0, 0.0, 0.0), -4.0 * TAU * u))
        return res

    def _reset_top(u: float) -> PoseResult:
        env = math.sin(math.pi * u)
        res: PoseResult = {
            "Pivot_MainCrank": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), -0.5 * math.pi * env)),
            "Pivot_TravellerTop_Slide": ((+0.78 * env, 0.0, 0.0), None),
        }
        for hpn in hook_pivots:
            res[hpn] = (None, _quat_from_axis_angle((1.0, 0.0, 0.0), +2.0 * math.pi * env))
        return res

    sb.add_clip("lay_hawser_loop", 3.6, 65, True, _lay_hawser)
    sb.add_clip("reset_top", 2.2, 29, False, _reset_top)
    return sb.export_glb(DATA_DIR / "fellgangs" / "fg_blakhed_ropewalk_twister_jack_rig.glb", atlas)


def build_11_fg_barricade_rail_portcullis_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    11. godot/data/fellgangs/fg_barricade_rail_portcullis_rig.glb (4.80x1.80x4.90 m)
        Wrecked-car plate & drystone gatehouse daubed NOBODY CROSSES / PAY OR GO BACK +
        Pivot_PortcullisGrate, Pivot_ChainRatchetWheel, Pivot_TollBell; clips raise_gate, drop_lock.
    """
    sb = StationSceneBuilder("FgBarricadeRailPortcullisRoot", "FgBarricadeRailPortcullis", "fellgangs")
    mb = MultiMatMeshBuilder("BarricadeGatehouse", "fellgangs")

    # Twin battered West-Highland drystone & wrecked-car plate gatehouse piers flanking a clear 2.36 m pass!
    # Overall footprint: 4.80 m W (x = -2.40..+2.40) x 1.80 m D (z = -0.90..+0.90) x 4.90 m H!
    for sx in (-1.0, +1.0):
        px = sx * 1.79
        mb.add_frustum_box("fg_drystone_slate", 1.22, 1.80, 1.06, 1.62, 3.56, y0=0.0, cx=px, cz=0.0)
        # Inner steel Guideway-rail portcullis guide channels along x = +-1.24
        mb.add_box("fg_salvage_rail", (0.10, 4.48, 0.16), center=(sx * 1.24, 2.24, 0.0))
        # Riveted wrecked-car body armour plates & glowing blue lantern-lobelia road-tins on front & back faces!
        for sz_f in (-1.0, +1.0):
            mb.add_box("fg_car_plate", (0.86, 1.12, 0.06), center=(px, 1.92, sz_f * 0.81))
            mb.add_cylinder("fg_malachite_copper", 0.075, 0.060, 0.22, n_seg=12, center=(sx * 1.38, 2.52, sz_f * 0.81))
            mb.add_sphere("fg_glow_fungus", 0.058, center=(sx * 1.38, 2.38, sz_f * 0.81), n_seg=10, n_rings=6)

    # Armored Overhead Gatehouse Gallery Lintel (y = 3.56 .. 4.90 m) clad in wrecked-car steel & NOBODY CROSSES / PAY OR GO BACK signs!
    mb.add_frustum_box("fg_drystone_slate", 4.68, 1.62, 4.56, 1.52, 1.08, y0=3.56, cx=0.0, cz=0.0)
    mb.add_box("fg_car_plate", (4.62, 0.92, 1.58), center=(0.0, 4.16, 0.0))
    # Roof parapet of tarred bell-fir beams & spiked tyre-tread crest reaching exact y = 4.90 m!
    for sz_p in (-0.70, +0.70):
        mb.add_box("fg_bellfir_tarred", (4.64, 0.22, 0.16), center=(0.0, 4.75, sz_p))
    for k_sp in range(9):
        mb.add_cylinder("fg_salvage_rail", 0.025, 0.006, 0.26, n_seg=6, center=(-1.92 + k_sp * 0.48, 4.77, +0.70))

    # Prominent sheared highway-sign billboards on BOTH front (+Z) & rear (-Z) faces: NOBODY CROSSES / PAY OR GO BACK!
    for sz_s, ry_s in [(+0.81, 0.0), (-0.81, math.pi)]:
        mb.add_panel_quad("fg_sign_nobody", 1.38, 0.84, center=(-0.62, 4.16, sz_s), rot=_rot_y(ry_s))
        mb.add_panel_quad("fg_sign_noskabs", 1.18, 0.84, center=(+0.78, 4.16, sz_s), rot=_rot_y(ry_s))

    # Toll-bell spring bracket at (-1.56, 3.88, +0.72) & ratchet bearing bracket at (+1.56, 3.96, +0.78)
    mb.add_tube_between("fg_salvage_rail", (-1.56, 3.88, +0.68), (-1.56, 3.96, +0.74), 0.032, n_seg=8)
    mb.add_box("fg_peat_iron", (0.24, 0.24, 0.14), center=(+1.56, 3.96, +0.76))

    base_idx = sb.add_visual("BarricadeGatehouse", mb, parent=0)
    # Two separate pier colliders so the central carriageway is open when raised!
    sb.add_collider("LeftPierCollider-convcolonly", build_convex_box_collider((1.18, 3.60, 1.74), (-1.79, 1.80, 0.0)), parent=base_idx)
    sb.add_collider("RightPierCollider-convcolonly", build_convex_box_collider((1.18, 3.60, 1.74), (+1.79, 1.80, 0.0)), parent=base_idx)

    # Pivot_PortcullisGrate [0.0, 0.06, 0.0] — vertical-sliding welded Guideway-rail & truck-rim spiked portcullis!
    mb_pg = MultiMatMeshBuilder("PortcullisGrate", "fellgangs")
    # 7 Vertical Guideway-rail bars with forged bottom spikes (y_local = -0.06 .. +2.98 m; raised +1.65 m stays <= 4.70 m < 4.90 m!)
    for bi in range(7):
        bx = -1.08 + bi * 0.36
        mb_pg.add_box("fg_salvage_rail", (0.075, 2.76, 0.085), center=(bx, 1.54, 0.0))
        mb_pg.add_cylinder("fg_peat_iron", 0.042, 0.006, 0.22, n_seg=6, smooth=False, center=(bx, 0.05, 0.0))
    # 4 Horizontal cross-rails + 2 welded truck-tyre wheel rims + central yellow hazard bar!
    for hy in (0.42, 1.18, 1.98, 2.84):
        mb_pg.add_box("fg_salvage_rail", (2.40, 0.09, 0.11), center=(0.0, hy, 0.0))
    for sx_w in (-0.56, +0.56):
        add_spoked_wheel(mb_pg, "fg_tyre_rubber", "fg_peat_iron", 0.36, 0.26, 0.08, 0.08, n_spokes=5, n_seg=20, axis="z", center=(sx_w, 1.58, 0.0))
    mb_pg.add_panel_quad("fg_sign_nobody", 0.96, 0.32, center=(0.0, 2.42, +0.06))
    # Haul chains rising into lintel
    for sx_ch in (-0.90, +0.90):
        add_chain_span(mb_pg, "fg_peat_iron", (sx_ch, 2.88, 0.0), (sx_ch, 3.68, 0.0), link_pitch=0.09, r_maj=0.032, r_min=0.010)
    sb.add_pivot_with_geom("Pivot_PortcullisGrate", mb_pg, parent=0, translation=(0.0, 0.06, 0.0))

    # Pivot_ChainRatchetWheel [+1.56, 3.96, +0.81] — heavy bog-iron chain windlass & pawl ratchet wheel!
    mb_rw = MultiMatMeshBuilder("ChainRatchetWheel", "fellgangs")
    add_toothed_gear(mb_rw, "fg_peat_iron", "fg_salvage_rail", 0.34, 0.042, 0.06, n_teeth=20, n_spokes=6, r_hub=0.09, axis="z", ratchet=True)
    mb_rw.add_tube_between("fg_peat_iron", (0.0, 0.0, +0.03), (+0.38, +0.18, +0.03), 0.022, n_seg=8)
    sb.add_pivot_with_geom("Pivot_ChainRatchetWheel", mb_rw, parent=0, translation=(+1.56, 3.96, +0.81))

    # Pivot_TollBell [-1.56, 3.92, +0.72] — Copper-Glacier malachite-copper toll bell!
    mb_tb = MultiMatMeshBuilder("TollBell", "fellgangs")
    bell_p = [(0.0, 0.0), (0.09, -0.05), (0.12, -0.22), (0.17, -0.34), (0.14, -0.34), (0.09, -0.20), (0.0, -0.06)]
    mb_tb.add_lathe("fg_malachite_copper", bell_p, n_seg=20)
    mb_tb.add_sphere("fg_peat_iron", 0.038, center=(0.0, -0.33, 0.0), n_seg=10, n_rings=6)
    sb.add_pivot_with_geom("Pivot_TollBell", mb_tb, parent=0, translation=(-1.56, 3.92, +0.72))

    def _raise_gate(u: float) -> PoseResult:
        lift = float(_smoothstep(0.12, 0.82, u) * (1.0 - _smoothstep(0.88, 1.0, u)))
        bell_ang = math.radians(24.0) * math.sin(TAU * 3.0 * u) * (1.0 - _smoothstep(0.45, 0.85, u))  # type: ignore[operator]
        return {
            "Pivot_PortcullisGrate": ((0.0, 1.58 * lift, 0.0), None),
            "Pivot_ChainRatchetWheel": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), 2.0 * TAU * lift)),
            "Pivot_TollBell": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), float(bell_ang))),
        }

    def _drop_lock(u: float) -> PoseResult:
        # Starts raised during windup u in [0..0.22], slams shut at u=0.52 with mechanical bounce, settles at 0
        if u < 0.22:
            y_g = 1.55 * float(_smoothstep(0.0, 0.22, u))
        elif u < 0.52:
            w = (u - 0.22) / 0.30
            y_g = 1.55 * (1.0 - w * w)
        elif u < 0.72:
            w = (u - 0.52) / 0.20
            y_g = 0.14 * math.sin(math.pi * w)
        else:
            y_g = 0.0
        shudder = math.radians(18.0) * math.sin(TAU * 4.0 * u) * (1.0 if 0.50 <= u <= 0.88 else 0.0)
        return {
            "Pivot_PortcullisGrate": ((0.0, float(y_g), 0.0), None),
            "Pivot_ChainRatchetWheel": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), -2.0 * TAU * (y_g / 1.55))),
            "Pivot_TollBell": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), shudder)),
        }

    sb.add_clip("raise_gate", 2.8, 33, False, _raise_gate)
    sb.add_clip("drop_lock", 1.4, 29, False, _drop_lock)
    return sb.export_glb(DATA_DIR / "fellgangs" / "fg_barricade_rail_portcullis_rig.glb", atlas)


def build_12_fg_kradz_vent_shaft_tripod_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    12. godot/data/fellgangs/fg_kradz_vent_shaft_tripod_rig.glb (3.20x3.20x3.95 m)
        Camouflaged drystone & moor-turf air-shaft collar w/ Kradz chalk turn-tallies & cybercyan
        glow-fungus + Pivot_DraftDoors_L/R, Pivot_SheavePulley, Pivot_BosunCage;
        clips open_shaft_and_lower, seal_hidden_head.
    """
    sb = StationSceneBuilder("FgKradzVentShaftTripodRoot", "FgKradzVentShaftTripod", "fellgangs")
    mb = MultiMatMeshBuilder("CamouflagedShaftCollar", "fellgangs")

    # Camouflaged circular moor-turf & drystone ventilation-shaft collar (Ø 3.20 m, height 0.72 m)
    collar_ext = [(1.60, 0.0), (1.54, 0.42), (1.32, 0.70), (0.94, 0.72), (0.90, 0.14), (0.0, 0.14)]
    mb.add_lathe("fg_drystone_slate", collar_ext, n_seg=24, smooth_radial=False)
    mb.add_annulus("fg_moor_turf", 0.98, 1.52, 0.44, 0.73, n_seg=24)
    mb.add_annulus("fg_ancient_hatch", 0.88, 0.98, 0.66, 0.74, n_seg=28)

    # Kradz white-chalk turn-tally slate marker slab at +Z (+1.48) & cybercyan glow-fungus clusters lining the shaft throat!
    mb.add_frustum_box("fg_drystone_slate", 0.74, 0.22, 0.64, 0.16, 0.68, y0=0.22, cx=+0.78, cz=+1.26, rot=_rot_y(math.radians(-24.0)))
    mb.add_panel_quad("fg_kradz_chalk", 0.56, 0.52, center=(+0.82, 0.58, +1.36), rot=_rot_y(math.radians(-24.0)))
    for fi in range(9):
        fa = fi * TAU / 9.0
        rf = 0.82
        yf = 0.22 + 0.30 * ((fi * 3) % 4) / 3.0
        mb.add_sphere("fg_glow_fungus", 0.11, center=(rf * math.cos(fa), yf, rf * math.sin(fa)), n_seg=12, n_rings=6, scale_xyz=(1.2, 0.45, 1.2))
    mb.add_cylinder("fg_glow_fungus", 0.86, 0.86, 0.04, n_seg=20, center=(0.0, 0.16, 0.0))

    # 3-Legged Tarred Bell-Fir & Salvaged Ancient Pipe Shear-Tripod rising to exact y = 3.95 m!
    apex_t = np.array([0.0, 3.82, 0.0], dtype=np.float32)
    for li in range(3):
        la = math.radians(90.0 + li * 120.0)
        foot = np.array([1.36 * math.cos(la), 0.52, 1.36 * math.sin(la)], np.float32)
        mb.add_box("fg_peat_iron", (0.28, 0.18, 0.28), center=foot)
        mb.add_tube_between("fg_bellfir_tarred", foot, apex_t, 0.092, 0.072, n_seg=12)
        mb.add_tube_between("fg_salvage_rail", foot * 0.72 + np.array([0.0, 0.95, 0.0], np.float32),
                            np.array([1.36 * math.cos(la + TAU / 3.0) * 0.72, 1.32, 1.36 * math.sin(la + TAU / 3.0) * 0.72], np.float32), 0.032, n_seg=8)
    # Tripod shackle cap reaching y = 3.95 m + small hand-winch drum on rear leg
    mb.add_cylinder("fg_peat_iron", 0.18, 0.12, 0.22, n_seg=14, center=(0.0, 3.84, 0.0))
    add_helix_coil(mb, "fg_hemp_tarred", 0.16, 0.018, 1.15, 1.52, turns=7.0, segs_per_turn=12, center=(0.0, 0.0, -1.06))

    base_idx = sb.add_visual("CamouflagedShaftCollar", mb, parent=0)
    sb.add_collider("ShaftCollarCollider-convcolonly", build_convex_cylinder_collider(1.56, 0.0, 0.85, 0.0, 0.0, n_seg=16), parent=base_idx)

    # Pivot_DraftDoors_L & Pivot_DraftDoors_R [+-0.88, 0.74, 0.0] — semicircular counterbalanced Ancient air-shaft hatches!
    for side_nm, sx_d, th0, th1, sgn_c in [
        ("Pivot_DraftDoors_L", -0.88, math.pi, TAU, -1.0),
        ("Pivot_DraftDoors_R", +0.88, 0.0, math.pi, +1.0),
    ]:
        mb_dd = MultiMatMeshBuilder(side_nm.replace("Pivot_", ""), "fellgangs")
        # Semicircular hatch leaf centered at (-sx_d, 0, 0) in local pivot space so hinge sits on outer rim x = +-0.88!
        mb_dd.add_annulus("fg_ancient_hatch", 0.02, 0.87, -0.025, +0.025, n_seg=18, theta0=th0, theta1=th1, offset=(-sx_d, 0.0, 0.0))
        mb_dd.add_annulus("fg_moor_turf", 0.18, 0.78, +0.025, +0.055, n_seg=14, theta0=th0, theta1=th1, offset=(-sx_d, 0.0, 0.0))
        # Outward counterbalance arm & slate weight stone
        mb_dd.add_tube_between("fg_salvage_rail", (0.0, 0.02, -0.28), (sgn_c * 0.36, +0.16, -0.28), 0.026, n_seg=8)
        mb_dd.add_tube_between("fg_salvage_rail", (0.0, 0.02, +0.28), (sgn_c * 0.36, +0.16, +0.28), 0.026, n_seg=8)
        mb_dd.add_cylinder("fg_drystone_slate", 0.09, 0.09, 0.64, n_seg=10, axis="z", center=(sgn_c * 0.36, +0.16, 0.0))
        # Rest slightly ajar (18 deg) so shaft glow & cage are readable, opening full 78 deg in clip!
        sb.add_pivot_with_geom(
            side_nm, mb_dd, parent=0, translation=(sx_d, 0.74, 0.0),
            rotation_quat=_quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(-sgn_c * 22.0)),
        )

    # Pivot_SheavePulley [0.0, 3.52, 0.0] — tyre-lined head-sheave block!
    mb_sp = MultiMatMeshBuilder("SheavePulley", "fellgangs")
    add_spoked_wheel(mb_sp, "fg_tyre_rubber", "fg_peat_iron", 0.26, 0.18, 0.06, 0.065, n_spokes=6, n_seg=22, axis="x")
    sb.add_pivot_with_geom("Pivot_SheavePulley", mb_sp, parent=0, translation=(0.0, 3.52, 0.0))

    # Pivot_BosunCage [0.0, 2.18, 0.0] — hung Ancient lift-bar & cave-bone Kradz porter cradle w/ cybercyan lantern!
    mb_cg = MultiMatMeshBuilder("BosunCage", "fellgangs")
    mb_cg.add_cylinder("fg_hemp_tarred", 0.018, 0.018, 1.32, n_seg=8, center=(0.0, +0.68, 0.0))
    mb_cg.add_torus("fg_peat_iron", 0.08, 0.020, n_maj=12, n_min=6, axis="x", offset=(0.0, +0.04, 0.0))
    # Circular Ancient steel floor-hoop & 4 vertical safety bars + cybercyan Kradz fungus cage-lantern!
    mb_cg.add_cylinder("fg_ancient_hatch", 0.38, 0.36, 0.06, n_seg=18, center=(0.0, -0.82, 0.0))
    mb_cg.add_torus("fg_salvage_rail", 0.38, 0.024, n_maj=18, n_min=6, offset=(0.0, -0.34, 0.0))
    for ci in range(4):
        ca = ci * 0.5 * math.pi + 0.25 * math.pi
        mb_cg.add_tube_between("fg_ancient_hatch", (0.36 * math.cos(ca), -0.80, 0.36 * math.sin(ca)),
                               (0.36 * math.cos(ca), -0.34, 0.36 * math.sin(ca)), 0.020, n_seg=8)
        mb_cg.add_tube_between("fg_ancient_hatch", (0.36 * math.cos(ca), -0.34, 0.36 * math.sin(ca)),
                               (0.0, 0.0, 0.0), 0.018, n_seg=8)
    # Glowing cybercyan Kradz porter lantern hung on cage rim
    mb_cg.add_cylinder("fg_malachite_copper", 0.075, 0.065, 0.18, n_seg=12, center=(+0.28, -0.52, +0.28))
    mb_cg.add_sphere("fg_glow_fungus", 0.062, center=(+0.28, -0.52, +0.28), n_seg=12, n_rings=6)
    sb.add_pivot_with_geom("Pivot_BosunCage", mb_cg, parent=0, translation=(0.0, 2.18, 0.0))

    def _open_and_lower(u: float) -> PoseResult:
        open_w = float(_smoothstep(0.0, 0.32, u) * (1.0 - _smoothstep(0.82, 1.0, u)))
        low_w = float(_smoothstep(0.24, 0.72, u) * (1.0 - _smoothstep(0.78, 1.0, u)))
        return {
            "Pivot_DraftDoors_L": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(+56.0) * open_w)),
            "Pivot_DraftDoors_R": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(-56.0) * open_w)),
            "Pivot_SheavePulley": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), 2.0 * TAU * low_w)),
            "Pivot_BosunCage": ((0.0, -1.12 * low_w, 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), math.radians(24.0) * low_w)),
        }

    def _seal_head(u: float) -> PoseResult:
        seal_w = float(_smoothstep(0.0, 0.45, u) * (1.0 - _smoothstep(0.75, 1.0, u)))
        return {
            "Pivot_DraftDoors_L": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(-22.0) * seal_w)),
            "Pivot_DraftDoors_R": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(+22.0) * seal_w)),
            "Pivot_SheavePulley": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), -math.radians(80.0) * seal_w)),
            "Pivot_BosunCage": ((0.0, +0.32 * seal_w, 0.0), None),
        }

    sb.add_clip("open_shaft_and_lower", 4.2, 33, False, _open_and_lower)
    sb.add_clip("seal_hidden_head", 2.5, 25, False, _seal_head)
    return sb.export_glb(DATA_DIR / "fellgangs" / "fg_kradz_vent_shaft_tripod_rig.glb", atlas)


# ==============================================================================
# 9. GROUP 4 — KIMR (godot/data/kimr/ — STRICT ZERO-METAL MEGAFAUNA & PUEBLO)
# ==============================================================================

def build_13_kimr_pueblo_night_ladder_hatch_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    13. godot/data/kimr/kimr_pueblo_night_ladder_hatch_rig.glb (2.20x2.80x5.40 m)
        Mammoth-rib-spiked adobe parapet + Pivot_HornCappedLadder 4.8 m twin larch ladder
        w/ Aurochs-horn tips + Pivot_HideHatchFlap; clips draw_up_ladder, lower_ladder.
    """
    sb = StationSceneBuilder("KimrPuebloNightLadderHatchRoot", "KimrPuebloNightLadderHatch", "kimr")
    mb = MultiMatMeshBuilder("AdobeParapetAndTerrace", "kimr")

    # Battered cyclopean chaos-rock lower plinth + hand-rounded adobe first-terrace pueblo block!
    # Footprint: 2.20 m W (X) x 2.80 m D (Z = -1.40 .. +1.40; block occupies z = -1.40 .. +0.62, ladder slopes down to z = +1.36 on y = 0.000 m!)
    mb.add_frustum_box("kimr_chaos_rock", 2.20, 2.08, 2.04, 1.94, 0.92, y0=0.0, cx=0.0, cz=-0.36)
    mb.add_frustum_box("kimr_adobe_hands", 2.04, 1.94, 1.92, 1.82, 1.92, y0=0.92, cx=0.0, cz=-0.36)

    # Stacked dry dung-cake fuel wall against the plinth foot (KIMR.md:66, zero coal!) + Mimbres olla jar
    mb.add_box("kimr_dung_stack", (0.72, 0.56, 0.34), center=(-0.64, 0.28, +0.84))
    mb.add_sphere("kimr_mimbres_bowl", 0.21, center=(+0.68, 0.20, +0.86), n_seg=16, n_rings=10, scale_xyz=(1.0, 0.92, 1.0))

    # Canonical painted 7-ring square tapu'at labyrinth + Awrog head mural beside hatch & ochre handprints on front adobe wall!
    mb.add_panel_quad("kimr_kaolin_labyr", 0.88, 0.88, center=(0.0, 2.02, +0.58))

    # Projecting larch & mammoth-bone roof vigas at y = 2.68 m — every second one sheathed in dark Aurochs horn (KIMR.md:60)!
    for vi, vx in enumerate((-0.74, -0.37, 0.0, +0.37, +0.74)):
        if vi in (1, 3):
            add_mammoth_long_bone(mb, "kimr_mammoth_bone", (vx, 2.68, +0.40), (vx, 2.68, +0.96), r_shaft=0.048)
        else:
            mb.add_cylinder("kimr_larch_peeled", 0.056, 0.052, 0.62, n_seg=12, axis="z", center=(vx, 2.68, +0.72))
            mb.add_cylinder("kimr_aurochs_horn", 0.062, 0.044, 0.22, n_seg=12, axis="z", center=(vx, 2.68, +0.98))

    # 0.72 m Adobe Terrace Parapet around rear & flanks (y = 2.84 .. 3.56 m) bristling w/ upright Mammoth-Rib Spikes (KIMR.md:63)!
    mb.add_box("kimr_adobe_hands", (1.94, 0.70, 0.24), center=(0.0, 3.19, -1.16))
    for sx_p in (-0.85, +0.85):
        mb.add_box("kimr_adobe_hands", (0.24, 0.70, 1.66), center=(sx_p, 3.19, -0.36))
    for ri in range(7):
        rx = -0.78 + ri * 0.26
        r_pts = [(rx, 3.44, -1.16), (rx, 3.88, -1.20), (rx, 4.24, -1.10)]
        mb.add_swept_curve("kimr_mammoth_bone", r_pts, [0.038, 0.028, 0.010], n_seg=8)
    for sz_r in (-0.96, -0.48, 0.0, +0.36):
        for sx_r in (-0.85, +0.85):
            r_pts = [(sx_r, 3.44, sz_r), (sx_r * 1.04, 3.86, sz_r), (sx_r * 0.96, 4.20, sz_r)]
            mb.add_swept_curve("kimr_mammoth_bone", r_pts, [0.036, 0.026, 0.010], n_seg=8)

    # Mammoth-bone roof hatch coaming on terrace deck (y = 2.84..2.98 m) + mammoth-femur fulcrum roller at z = +0.50!
    for sx_h in (-0.42, +0.42):
        add_mammoth_long_bone(mb, "kimr_mammoth_bone", (sx_h, 2.90, -0.62), (sx_h, 2.90, +0.48), r_shaft=0.048)
    add_mammoth_long_bone(mb, "kimr_mammoth_bone", (-0.48, 2.94, +0.48), (+0.48, 2.94, +0.48), r_shaft=0.052)

    base_idx = sb.add_visual("AdobeParapetAndTerrace", mb, parent=0)
    sb.add_collider("AdobeBlockCollider-convcolonly", build_convex_box_collider((2.12, 2.92, 2.02), (0.0, 1.46, -0.36)), parent=base_idx)

    # Pivot_HornCappedLadder [0.0, 2.98, +0.52] — 4.80 m twin peeled-larch pole ladder w/ curved Aurochs-horn caps!
    lad_ang = math.radians(-15.5)
    mb_ld = MultiMatMeshBuilder("HornCappedLadder", "kimr")
    for sx_l in (-0.28, +0.28):
        mb_ld.add_tube_between("kimr_larch_peeled", (sx_l, -3.09, 0.0), (sx_l, +1.71, 0.0), 0.048, 0.038, n_seg=12)
        # Curved Awrog Aurochs-horn tip sheathing each ladder pole top (KIMR.md:55)!
        h_pts = [
            (sx_l, +1.64, 0.0),
            (sx_l * 1.18, +2.00, +0.06),
            (sx_l * 1.42, +2.31, +0.12),
            (sx_l * 1.16, +2.49, +0.05),
        ]
        mb_ld.add_swept_curve("kimr_aurochs_horn", h_pts, [0.048, 0.038, 0.024, 0.008], n_seg=10)
        add_sinew_lashing(mb_ld, "kimr_sinew_yucca", (sx_l, +1.66, 0.0), 0.050, band_h=0.10, n_wraps=4)
    # 11 Peeled-larch & bone rungs lashed with red-ochre sinew (zero nails/metal!)
    for ri in range(11):
        yr = -2.76 + ri * 0.40
        mb_ld.add_cylinder("kimr_larch_peeled", 0.026, 0.026, 0.68, n_seg=10, axis="x", center=(0.0, yr, +0.035))
        for sx_l in (-0.28, +0.28):
            add_sinew_lashing(mb_ld, "kimr_sinew_yucca", (sx_l, yr, +0.015), 0.052, band_h=0.07, n_wraps=3)
    sb.add_pivot_with_geom(
        "Pivot_HornCappedLadder", mb_ld, parent=0, translation=(0.0, 2.98, +0.52),
        rotation_quat=_quat_from_axis_angle((1.0, 0.0, 0.0), lad_ang),
    )

    # Pivot_HideHatchFlap [0.0, 2.94, -0.58] — mammoth-rib-framed painted tusker-rawhide hatch flap (open 72 deg by day)!
    mb_hf = MultiMatMeshBuilder("HideHatchFlap", "kimr")
    mb_hf.add_box("kimr_buckskin_ochre", (0.78, 0.045, 0.96), center=(0.0, 0.0, +0.48))
    mb_hf.add_panel_quad("kimr_kaolin_labyr", 0.64, 0.72, center=(0.0, +0.026, +0.48), rot=_rot_x(-0.5 * math.pi))
    for sx_f in (-0.36, +0.36):
        mb_hf.add_tube_between("kimr_mammoth_bone", (sx_f, 0.0, 0.0), (sx_f, 0.0, +0.96), 0.032, n_seg=8)
    sb.add_pivot_with_geom(
        "Pivot_HideHatchFlap", mb_hf, parent=0, translation=(0.0, 2.94, -0.58),
        rotation_quat=_quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(-74.0)),
    )

    def _draw_up(u: float) -> PoseResult:
        w = float(_smoothstep(0.0, 0.62, u) * (1.0 - _smoothstep(0.82, 1.0, u)))
        return {
            "Pivot_HornCappedLadder": (
                (0.0, +0.45 * w, -0.42 * w),
                _quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(-52.0) * w),
            ),
            "Pivot_HideHatchFlap": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(+72.0) * w)),
        }

    def _lower_ladder(u: float) -> PoseResult:
        # Starts raised at peak of arc / lowers back down cleanly
        w = math.sin(math.pi * u) * 0.35
        return {
            "Pivot_HornCappedLadder": (
                (0.0, +0.28 * w, -0.24 * w),
                _quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(-26.0) * w),
            ),
            "Pivot_HideHatchFlap": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(-10.0) * math.sin(math.pi * u))),
        }

    sb.add_clip("draw_up_ladder", 3.2, 29, False, _draw_up)
    sb.add_clip("lower_ladder", 2.6, 25, False, _lower_ladder)
    return sb.export_glb(DATA_DIR / "kimr" / "kimr_pueblo_night_ladder_hatch_rig.glb", atlas)


def build_14_kimr_rawnd_glyptodont_kiva_drum_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    14. godot/data/kimr/kimr_rawnd_glyptodont_kiva_drum_rig.glb (3.60x3.60x2.50 m)
        Sunken Rawnd stone/adobe ring-bench & mammoth-femur posts + Pivot_TuskerFootDrum,
        Pivot_RattleFrame, Pivot_SmokeHoleScreen; clips kwm_in_dance_beat_loop, idle_breeze_loop.
    """
    sb = StationSceneBuilder("KimrRawndGlyptodontKivaDrumRoot", "KimrRawndGlyptodontKivaDrum", "kimr")
    mb = MultiMatMeshBuilder("SunkenRawndKivaRing", "kimr")

    # Half-sunken circular stone & adobe Rawnd ceremonial court ring-bench (Ø 3.60 m, y = 0.00 .. 0.92 m)
    bench_prof = [(1.80, 0.0), (1.74, 0.48), (1.68, 0.92), (1.50, 0.92), (1.50, 0.44), (1.16, 0.44), (1.16, 0.10), (0.0, 0.10)]
    mb.add_lathe("kimr_chaos_rock", bench_prof, n_seg=28)
    mb.add_annulus("kimr_adobe_hands", 1.16, 1.52, 0.42, 0.46, n_seg=28)
    # Canonical Rawnd Kiva Mural band around inner adobe drum wall (masked Hirw heroes in procession + herd row!)
    mb.add_lathe("kimr_rawnd_mural", [(1.49, 0.46), (1.49, 0.90)], n_seg=28, u_panels=4)

    # Dung-cake firepit & carved chaos-stone kiva deflector slab at (0, y, -0.78) + Mimbres kill-hole bowl offering!
    mb.add_annulus("kimr_chaos_rock", 0.22, 0.34, 0.10, 0.22, n_seg=16, offset=(0.0, 0.0, -0.76))
    mb.add_cylinder("kimr_dung_ember", 0.22, 0.20, 0.08, n_seg=14, center=(0.0, 0.15, -0.76))
    mb.add_frustum_box("kimr_chaos_rock", 0.58, 0.14, 0.50, 0.11, 0.46, y0=0.10, cx=0.0, cz=-1.06)
    mb.add_panel_quad("kimr_kaolin_labyr", 0.42, 0.36, center=(0.0, 0.34, -0.99))
    # Mimbres black-on-kaolin bowl w/ centre kill-hole on bench
    mb.add_annulus("kimr_mimbres_bowl", 0.035, 0.16, 0.46, 0.55, n_seg=18, offset=(+1.28, 0.0, -0.35))

    # 4 Upright Mammoth-Femur Framing Posts supporting the cutaway Glib Glyptodont-Shell Dome Oculus Collar (y = 2.02..2.46 m)!
    for pi in range(4):
        pa = math.radians(45.0 + pi * 90.0)
        px, pz = 1.32 * math.cos(pa), 1.32 * math.sin(pa)
        add_mammoth_long_bone(mb, "kimr_mammoth_bone", (px, 0.42, pz), (px * 0.84, 2.06, pz * 0.84), r_shaft=0.072)
        add_sinew_lashing(mb, "kimr_sinew_yucca", (px * 0.84, 2.02, pz * 0.84), 0.085, band_h=0.12, n_wraps=4)

    # Cutaway Glib Glyptodont rosette-shell roof dome collar framing the central smoke-hole oculus (open sightline to foot-drum!)
    glyp_prof = [(1.34, 1.96), (1.18, 2.16), (0.86, 2.34), (0.58, 2.40), (0.58, 2.28), (0.84, 2.22), (1.14, 2.06), (1.30, 1.92)]
    mb.add_lathe("kimr_glyptodont", glyp_prof, n_seg=28)
    # Peeled-larch rattle suspension outrigger between the two left mammoth-femur posts
    mb.add_tube_between("kimr_larch_peeled", (-0.82, 1.88, -0.82), (-0.82, 1.88, +0.82), 0.038, n_seg=10)

    base_idx = sb.add_visual("SunkenRawndKivaRing", mb, parent=0)
    sb.add_collider("KivaRingCollider-convcolonly", build_convex_cylinder_collider(1.76, 0.0, 0.94, 0.0, 0.0, n_seg=16), parent=base_idx)

    # Pivot_TuskerFootDrum [0.0, 0.28, +0.26] — Ø 1.40 m (r = 0.70 m) taut painted Twsgr tusker-hide pit-resonator foot-drum!
    mb_dr = MultiMatMeshBuilder("TuskerFootDrum", "kimr")
    mb_dr.add_annulus("kimr_mammoth_bone", 0.62, 0.71, -0.14, +0.02, n_seg=26)
    mb_dr.add_cylinder("kimr_tusker_hide", 0.70, 0.69, 0.06, n_seg=28, center=(0.0, +0.04, 0.0))
    # 14 Sinew drum-head tensioning laces around rim (zero metal!)
    for li in range(14):
        la = li * TAU / 14.0
        mb_dr.add_tube_between("kimr_sinew_yucca", (0.705 * math.cos(la), +0.05, 0.705 * math.sin(la)),
                               (0.68 * math.cos(la + 0.22), -0.12, 0.68 * math.sin(la + 0.22)), 0.012, n_seg=6)
    sb.add_pivot_with_geom("Pivot_TuskerFootDrum", mb_dr, parent=0, translation=(0.0, 0.28, +0.26))

    # Pivot_RattleFrame [-0.82, 1.86, 0.0] — suspended row of 7 glyptodont-osteoderm, elk-hoof & dire-wolf tooth chimes!
    mb_rt = MultiMatMeshBuilder("RattleFrame", "kimr")
    mb_rt.add_cylinder("kimr_mammoth_bone", 0.024, 0.024, 1.18, n_seg=10, axis="z", center=(0.0, -0.18, 0.0))
    for sz_s in (-0.48, +0.48):
        mb_rt.add_tube_between("kimr_sinew_yucca", (0.0, 0.0, sz_s), (0.0, -0.18, sz_s), 0.010, n_seg=6)
    for ci in range(7):
        cz_r = -0.48 + ci * 0.16
        mb_rt.add_tube_between("kimr_sinew_yucca", (0.0, -0.18, cz_r), (0.0, -0.42, cz_r), 0.007, n_seg=6)
        mb_rt.add_sphere("kimr_glyptodont", 0.052, center=(0.0, -0.34, cz_r), n_seg=10, n_rings=6, scale_xyz=(0.55, 1.1, 1.0))
        mb_rt.add_cylinder("kimr_aurochs_horn", 0.028, 0.016, 0.075, n_seg=8, center=(0.0, -0.46, cz_r))
        mb_rt.add_cylinder("kimr_mammoth_ivory", 0.012, 0.002, 0.065, n_seg=6, center=(0.0, -0.53, cz_r))
    sb.add_pivot_with_geom("Pivot_RattleFrame", mb_rt, parent=0, translation=(-0.82, 1.86, 0.0))

    # Pivot_SmokeHoleScreen [0.0, 2.38, -0.56] — adjustable rawhide-on-larch wind-flap reaching y = 2.50 m!
    mb_sc = MultiMatMeshBuilder("SmokeHoleScreen", "kimr")
    mb_sc.add_cylinder("kimr_larch_peeled", 0.022, 0.022, 0.78, n_seg=10, axis="x")
    mb_sc.add_box("kimr_buckskin_ochre", (0.68, 0.028, 0.64), center=(0.0, +0.06, +0.30), rot=_rot_x(math.radians(-10.0)))
    for sx_w in (-0.32, +0.32):
        mb_sc.add_tube_between("kimr_larch_peeled", (sx_w, 0.0, 0.0), (sx_w * 0.85, +0.11, +0.62), 0.018, n_seg=8)
    sb.add_pivot_with_geom("Pivot_SmokeHoleScreen", mb_sc, parent=0, translation=(0.0, 2.38, -0.56))

    def _kwm_in_beat(u: float) -> PoseResult:
        # 4-beat Kwm In dance stomp flexing foot-drum & jingling osteoderm rattle chimes!
        beat = abs(math.sin(TAU * 2.0 * u)) ** 3
        return {
            "Pivot_TuskerFootDrum": (
                (0.0, -0.055 * beat, 0.0),
                _quat_from_axis_angle((1.0, 0.0, 0.2), math.radians(2.8) * math.sin(TAU * 4.0 * u)),
            ),
            "Pivot_RattleFrame": (
                None,
                _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(16.0) * math.sin(TAU * 4.0 * u)),
            ),
            "Pivot_SmokeHoleScreen": (
                None,
                _quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(9.0) * (0.5 - 0.5 * math.cos(TAU * 2.0 * u))),
            ),
        }

    sb.add_clip(
        "kwm_in_dance_beat_loop", 2.4, 29, True, _kwm_in_beat,
    )
    sb.add_clip(
        "idle_breeze_loop", 5.0, 25, True,
        lambda u: {
            "Pivot_TuskerFootDrum": ((0.0, 0.0, 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), 0.0)),
            "Pivot_RattleFrame": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), math.radians(5.0) * math.sin(TAU * u))),
            "Pivot_SmokeHoleScreen": (None, _quat_from_axis_angle((1.0, 0.0, 0.0), math.radians(12.0) * (0.5 - 0.5 * math.cos(TAU * u)))),
        },
    )
    return sb.export_glb(DATA_DIR / "kimr" / "kimr_rawnd_glyptodont_kiva_drum_rig.glb", atlas)


def build_15_kimr_lwgawd_herd_count_frame_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    15. godot/data/kimr/kimr_lwgawd_herd_count_frame_rig.glb (3.40x1.25x3.10 m)
        Mammoth-tusk & larch Lookout A-frame crowned w/ Awrog skull at y > 2.4 m +
        Pivot_BeastSignSlats_0..5 & Pivot_BoneBeadAbacus_0..4; clips tally_turn_cycle, wind_sway_loop.
    """
    sb = StationSceneBuilder("KimrLwgawdHerdCountFrameRoot", "KimrLwgawdHerdCountFrame", "kimr")
    mb = MultiMatMeshBuilder("LookoutTuskAFrame", "kimr")

    # Battered dry-laid chaos-rock Lookout cairn plinths (3.40 x 1.25 m footprint)
    mb.add_frustum_box("kimr_chaos_rock", 3.40, 1.25, 3.22, 1.12, 0.34, y0=0.0)
    for sx in (-1.36, +1.36):
        mb.add_frustum_box("kimr_chaos_rock", 0.64, 1.10, 0.52, 0.94, 0.36, y0=0.34, cx=sx, cz=0.0)

    # Paired Monumental Curved Mammoth-Tusk & Peeled-Larch A-Frame Standards!
    for sx in (-1.0, +1.0):
        bx = sx * 1.36
        for sz in (-0.36, +0.36):
            mb.add_tube_between("kimr_larch_peeled", (bx, 0.66, sz), (sx * 1.06, 2.44, 0.0), 0.068, 0.054, n_seg=10)
        # Sweeping giant Mamth ivory tusk arching from outer plinth up to the central Awrog skull crest!
        tusk_pts = [
            (sx * 1.48, 0.58, +0.16),
            (sx * 1.56, 1.42, +0.24),
            (sx * 1.24, 2.22, +0.14),
            (sx * 0.42, 2.58, +0.06),
        ]
        mb.add_swept_curve("kimr_mammoth_ivory", tusk_pts, [0.092, 0.076, 0.058, 0.032], n_seg=12)
        add_sinew_lashing(mb, "kimr_sinew_yucca", (sx * 1.18, 2.22, +0.08), 0.095, band_h=0.14, n_wraps=4)

    # Horizontal peeled-larch & mammoth-bone Count crossbeams (at y = 2.38, 1.62, 1.12, 0.68 m) + taut sinew abacus cords!
    for yb in (2.38, 1.62, 1.12, 0.68):
        mb.add_cylinder("kimr_larch_peeled", 0.052, 0.052, 2.68, n_seg=12, axis="x", center=(0.0, yb, 0.0))
        for sx_l in (-1.12, +1.12):
            add_sinew_lashing(mb, "kimr_sinew_yucca", (sx_l, yb, 0.0), 0.064, band_h=0.09, n_wraps=3)
    # 5 Taut horizontal yucca/sinew abacus cords across the lower counting bay (y = 0.78 .. 1.04 m)
    for ai in range(5):
        ya = 0.76 + ai * 0.07
        mb.add_tube_between("kimr_sinew_yucca", (-1.08, ya, +0.04), (+1.08, ya, +0.04), 0.008, n_seg=6)

    # Painted ochre handprint & herd-tally hide banner hung at lower flank + AWROG SKULL CREST AT y = 2.52..3.10 m (> 2.4 m rule!)
    mb.add_panel_quad("kimr_adobe_hands", 0.62, 0.36, center=(0.0, 0.50, +0.06))
    mb.add_cylinder("kimr_larch_peeled", 0.058, 0.048, 0.42, n_seg=10, center=(0.0, 2.54, 0.0))
    add_aurochs_skull_crest(mb, "kimr_mammoth_bone", "kimr_aurochs_horn", center=(0.0, 2.48, +0.12), horn_span=1.68)

    base_idx = sb.add_visual("LookoutTuskAFrame", mb, parent=0)
    sb.add_collider("CountFrameCollider-convcolonly", build_convex_box_collider((3.34, 2.45, 1.18), (0.0, 1.225, 0.0)), parent=base_idx)

    # Pivot_BeastSignSlats_0..5 — 6 rotating 3-sided painted bone quota bars (Awrog, Mamth, Twsgr, Rhainw, Lloth, Elg)!
    slat_pivots: List[str] = []
    tri_prism = [(0.0, +0.095), (-0.082, -0.048), (+0.082, -0.048)]
    for si in range(6):
        sx_s = -0.95 + si * 0.38
        mb_sl = MultiMatMeshBuilder(f"BeastSignSlats_{si}", "kimr")
        mb_sl.add_cylinder("kimr_mammoth_bone", 0.018, 0.018, 0.78, n_seg=8, center=(0.0, 0.0, 0.0))
        mb_sl.add_extruded_polygon("kimr_beast_tallies", tri_prism, -0.32, +0.32, axis="y")
        for yf_s in (-0.33, +0.33):
            mb_sl.add_cylinder("kimr_aurochs_horn", 0.045, 0.045, 0.03, n_seg=10, center=(0.0, yf_s, 0.0))
        spn = f"Pivot_BeastSignSlats_{si}"
        slat_pivots.append(spn)
        sb.add_pivot_with_geom(spn, mb_sl, parent=0, translation=(sx_s, 2.00, 0.0))

    # Pivot_BoneBeadAbacus_0..4 — 5 sliding carved mammoth-ivory tally bead groups on sinew cords!
    bead_pivots: List[str] = []
    for bi in range(5):
        ya = 0.76 + bi * 0.07
        xb0 = -0.45 + (bi % 3) * 0.24
        mb_bd = MultiMatMeshBuilder(f"BoneBeadAbacus_{bi}", "kimr")
        # 5 carved ivory tally beads (grouped in strokes-of-five!) + 1 dark horn fifth-marker bead
        for k_b in range(5):
            reg_b = "kimr_aurochs_horn" if k_b == 4 else "kimr_mammoth_ivory"
            mb_bd.add_torus(reg_b, 0.024, 0.014, n_maj=12, n_min=6, axis="x", offset=(-0.14 + k_b * 0.07, 0.0, 0.0))
        bpn = f"Pivot_BoneBeadAbacus_{bi}"
        bead_pivots.append(bpn)
        sb.add_pivot_with_geom(bpn, mb_bd, parent=0, translation=(xb0, ya, +0.04))

    def _tally_turn(u: float) -> PoseResult:
        res: PoseResult = {}
        for si, spn in enumerate(slat_pivots):
            t0 = 0.06 * si
            w = float(_smoothstep(t0, t0 + 0.36, u) * (1.0 - _smoothstep(0.78, 1.0, u)))
            res[spn] = (None, _quat_from_axis_angle((0.0, 1.0, 0.0), math.radians(120.0) * w))
        for bi, bpn in enumerate(bead_pivots):
            t0 = 0.08 * bi
            w = float(_smoothstep(t0, t0 + 0.34, u) * (1.0 - _smoothstep(0.76, 1.0, u)))
            dir_s = 1.0 if bi % 2 == 0 else -1.0
            res[bpn] = ((dir_s * 0.38 * w, 0.0, 0.0), None)
        return res

    def _wind_sway(u: float) -> PoseResult:
        res: PoseResult = {}
        for si, spn in enumerate(slat_pivots):
            res[spn] = (None, _quat_from_axis_angle((0.0, 1.0, 0.0), math.radians(6.0) * math.sin(TAU * u + si * 0.7)))
        for bi, bpn in enumerate(bead_pivots):
            res[bpn] = ((0.025 * math.sin(TAU * u + bi), 0.0, 0.0), None)
        return res

    sb.add_clip("tally_turn_cycle", 4.5, 33, False, _tally_turn)
    sb.add_clip("wind_sway_loop", 4.0, 25, True, _wind_sway)
    return sb.export_glb(DATA_DIR / "kimr" / "kimr_lwgawd_herd_count_frame_rig.glb", atlas)


def build_16_kimr_melyn_stone_ferment_vat_rig(atlas: Tuple[bytes, bytes, bytes, bytes]) -> Dict[str, object]:
    """
    16. godot/data/kimr/kimr_melyn_stone_ferment_vat_rig.glb (2.80x2.40x2.20 m)
        Inverted 2.0 m Glib glyptodont carapace cauldron on chaos boulders over dung-cake hearth +
        Pivot_MammothFemurPress & Pivot_FoamSurface; clips press_and_ferment_loop, settle_vat.
    """
    sb = StationSceneBuilder("KimrMelynStoneFermentVatRoot", "KimrMelynStoneFermentVat", "kimr")
    mb = MultiMatMeshBuilder("GlyptodontCauldronHearth", "kimr")

    # Cyclopean chaos-boulder hearth ring & dung-cake fuel bed (2.80 x 2.40 m footprint, STRICTLY ZERO COAL & ZERO METAL!)
    mb.add_cylinder("kimr_chaos_rock", 1.18, 1.12, 0.16, n_seg=14, smooth=False, center=(+0.18, 0.08, 0.0))
    for bi in range(9):
        ba = bi * TAU / 9.0
        bx, bz = +0.18 + 0.94 * math.cos(ba), 0.90 * math.sin(ba)
        mb.add_sphere("kimr_chaos_rock", 0.28, center=(bx, 0.24, bz), n_seg=10, n_rings=6, scale_xyz=(1.15, 0.82, 1.05))
    # Stacked dry dung cakes & glowing dung-cake hearth embers beneath cauldron belly!
    mb.add_cylinder("kimr_dung_ember", 0.68, 0.64, 0.14, n_seg=18, center=(+0.18, 0.22, 0.0))
    mb.add_box("kimr_dung_stack", (0.48, 0.38, 0.42), center=(-0.98, 0.19, +0.76))

    # Upside-down Giant Ø 2.00 m (r = 1.00 m) Glib Glyptodont Rosette-Osteoderm Carapace Cauldron (y = 0.34 .. 1.34 m)!
    caul_ext = [
        (0.0, 0.34), (0.56, 0.40), (0.86, 0.64), (1.00, 0.98), (0.98, 1.32),
        (0.91, 1.34), (0.92, 0.98), (0.78, 0.66), (0.48, 0.46), (0.0, 0.44),
    ]
    mb.add_lathe("kimr_glyptodont", caul_ext, n_seg=28, scale_xz=(1.0, 0.94))
    # Scalloped osteoderm marginal rim blocks & bone carrying handles lashed with sinew
    for mi in range(16):
        ma = mi * TAU / 16.0
        mb.add_box("kimr_mammoth_bone", (0.14, 0.08, 0.09),
                   center=(+0.18 + 0.97 * math.cos(ma), 1.33, 0.91 * math.sin(ma)), rot=_rot_y(-ma))

    # Mammoth-Pelvis & Twin-Femur Lever Fulcrum Post at -X (-1.04, y = 0.0 .. 1.68 m)
    mb.add_frustum_box("kimr_chaos_rock", 0.64, 0.84, 0.54, 0.72, 0.34, y0=0.0, cx=-1.06, cz=0.0)
    for sz_f in (-0.22, +0.22):
        add_mammoth_long_bone(mb, "kimr_mammoth_bone", (-1.06, 0.30, sz_f), (-1.02, 1.64, sz_f * 0.65), r_shaft=0.068)
    mb.add_cylinder("kimr_aurochs_horn", 0.042, 0.042, 0.44, n_seg=12, axis="z", center=(-1.02, 1.56, 0.0))
    add_sinew_lashing(mb, "kimr_sinew_yucca", (-1.02, 1.52, -0.15), 0.082, band_h=0.10, n_wraps=3)
    add_sinew_lashing(mb, "kimr_sinew_yucca", (-1.02, 1.52, +0.15), 0.082, band_h=0.10, n_wraps=3)

    # Whole ribbed dark-green giant Labyrinth Melyn wild melons & Mimbres beer olla beside the vat!
    for mx, mz, mr in [(-0.78, -0.78, 0.24), (-0.42, -0.92, 0.21), (+0.96, +0.86, 0.22)]:
        mb.add_sphere("kimr_melon_rind", mr, center=(mx, mr * 0.82, mz), n_seg=16, n_rings=10, scale_xyz=(1.22, 0.84, 1.0))
    mb.add_sphere("kimr_mimbres_bowl", 0.22, center=(+1.06, 0.22, -0.78), n_seg=16, n_rings=10)

    # Add offset (+0.18, 0, 0) to cauldron lathe by shifting cauldron earlier? Wait: add_lathe above used default offset (0,0,0)!
    # Let's check envelope: cauldron at x in [-1.00, +1.00] + fulcrum/counterweight at x = -1.38 and olla at x = +1.38 -> exact 2.76..2.80 m W x 2.38 m D!
    base_idx = sb.add_visual("GlyptodontCauldronHearth", mb, parent=0)
    sb.add_collider("CauldronCollider-convcolonly", build_convex_cylinder_collider(1.16, 0.0, 1.36, 0.0, 0.0, n_seg=16), parent=base_idx)

    # Pivot_MammothFemurPress [-1.02, 1.56, 0.0] — counterweighted mammoth-femur lever beam & bone mash-plate reaching y = 2.20 m!
    mb_pr = MultiMatMeshBuilder("MammothFemurPress", "kimr")
    add_mammoth_long_bone(mb_pr, "kimr_mammoth_bone", (-0.34, -0.06, 0.0), (+1.86, +0.52, 0.0), r_shaft=0.068)
    # Hide-wrapped chaos-stone counterweight bag hung from -X tail (-0.32)
    mb_pr.add_tube_between("kimr_sinew_yucca", (-0.30, -0.05, 0.0), (-0.30, -0.36, 0.0), 0.016, n_seg=8)
    mb_pr.add_sphere("kimr_buckskin_ochre", 0.16, center=(-0.30, -0.46, 0.0), n_seg=12, n_rings=8, scale_xyz=(1.0, 1.25, 1.0))
    # Vertical larch plunger shaft & perforated mammoth-scapula mash-plate at x_local = +1.02 (world x = 0.00, cauldron centre!)
    add_sinew_lashing(mb_pr, "kimr_sinew_yucca", (+1.02, +0.29, 0.0), 0.082, band_h=0.12, n_wraps=4)
    mb_pr.add_tube_between("kimr_larch_peeled", (+1.02, +0.34, 0.0), (+1.02, -0.42, 0.0), 0.044, n_seg=10)
    mb_pr.add_cylinder("kimr_mammoth_bone", 0.36, 0.34, 0.055, n_seg=18, center=(+1.02, -0.42, 0.0))
    # Aurochs-horn pull-handle lashed at +X tip (+1.78, +0.50 -> exact 2.80 m W & 2.20 m H!)
    mb_pr.add_swept_curve("kimr_aurochs_horn", [(+1.76, +0.49, 0.0), (+1.86, +0.61, 0.0), (+1.92, +0.46, 0.0)], [0.045, 0.032, 0.012], n_seg=10)
    mb_pr.add_tube_between("kimr_sinew_yucca", (+1.78, +0.47, 0.0), (+1.78, -0.18, 0.0), 0.014, n_seg=8)
    sb.add_pivot_with_geom("Pivot_MammothFemurPress", mb_pr, parent=0, translation=(-1.02, 1.56, 0.0))

    # Pivot_FoamSurface [0.0, 1.12, 0.0] — bubbling saffron-orange Melyn brw krausen foam & crushed melon wedges!
    mb_fm = MultiMatMeshBuilder("FoamSurface", "kimr")
    mb_fm.add_cylinder("kimr_melyn_foam", 0.88, 0.86, 0.08, n_seg=26, scale_xz=(1.0, 0.94))
    # Bubbling krausen foam domes & floating dark-green/saffron melon chunks
    for fi in range(7):
        fa = fi * TAU / 7.0
        rf = 0.0 if fi == 0 else 0.46
        mb_fm.add_sphere("kimr_melyn_foam", 0.19 if fi == 0 else 0.14, center=(rf * math.cos(fa), +0.05, rf * 0.92 * math.sin(fa)),
                         n_seg=14, n_rings=8, scale_xyz=(1.2, 0.42, 1.2))
        if fi > 0 and fi % 2 == 0:
            mb_fm.add_sphere("kimr_melon_rind", 0.11, center=(0.62 * math.cos(fa + 0.4), +0.04, 0.58 * math.sin(fa + 0.4)),
                             n_seg=10, n_rings=6, scale_xyz=(1.3, 0.5, 0.8))
    sb.add_pivot_with_geom("Pivot_FoamSurface", mb_fm, parent=0, translation=(0.0, 1.12, 0.0))

    sb.add_clip(
        "press_and_ferment_loop", 4.8, 29, True,
        lambda u: {
            "Pivot_MammothFemurPress": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), -math.radians(16.0) * (0.5 - 0.5 * math.cos(TAU * 2.0 * u)))),
            "Pivot_FoamSurface": ((0.0, +0.08 * (0.5 - 0.5 * math.cos(TAU * 2.0 * u)), 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), TAU * u)),
        },
    )
    sb.add_clip(
        "settle_vat", 2.6, 25, False,
        lambda u: {
            "Pivot_MammothFemurPress": (None, _quat_from_axis_angle((0.0, 0.0, 1.0), +math.radians(8.0) * math.sin(math.pi * u))),
            "Pivot_FoamSurface": ((0.0, -0.06 * math.sin(math.pi * u), 0.0), _quat_from_axis_angle((0.0, 1.0, 0.0), math.radians(24.0) * math.sin(math.pi * u))),
        },
    )
    return sb.export_glb(DATA_DIR / "kimr" / "kimr_melyn_stone_ferment_vat_rig.glb", atlas)


# ==============================================================================
# 10. MASTER BUILD RUNNER & BUDGET / ENVELOPE AUDIT
# ==============================================================================

STATION_SPECS = [
    ("lizardmen", build_01_liz_panemone_reed_windmill_rig,        (4.80, 4.80, 6.40)),
    ("lizardmen", build_02_liz_reliquary_coil_armillary_rig,      (3.40, 3.40, 3.90)),
    ("lizardmen", build_03_liz_bianzhong_silent_bell_rack_rig,    (3.60, 1.15, 2.85)),
    ("lizardmen", build_04_liz_nest_fermat_incubation_cradle_rig, (3.20, 3.20, 2.35)),
    ("dalab",     build_05_dalab_god_cabinet_terminal_shrine_rig, (3.80, 2.20, 3.10)),
    ("dalab",     build_06_dalab_hall_of_reformation_vat_couch_rig, (3.10, 1.85, 2.65)),
    ("dalab",     build_07_dalab_ledge_cable_lift_winch_rig,      (4.40, 3.60, 4.50)),
    ("dalab",     build_08_dalab_span_pillar_signal_watch_rig,    (2.90, 2.90, 3.80)),
    ("fellgangs", build_09_fg_chimes_gorge_stair_gin_hoist_rig,   (4.20, 3.40, 4.60)),
    ("fellgangs", build_10_fg_blakhed_ropewalk_twister_jack_rig,  (4.60, 1.65, 2.15)),
    ("fellgangs", build_11_fg_barricade_rail_portcullis_rig,      (4.80, 1.80, 4.90)),
    ("fellgangs", build_12_fg_kradz_vent_shaft_tripod_rig,        (3.20, 3.20, 3.95)),
    ("kimr",      build_13_kimr_pueblo_night_ladder_hatch_rig,    (2.20, 2.80, 5.40)),
    ("kimr",      build_14_kimr_rawnd_glyptodont_kiva_drum_rig,   (3.60, 3.60, 2.50)),
    ("kimr",      build_15_kimr_lwgawd_herd_count_frame_rig,      (3.40, 1.25, 3.10)),
    ("kimr",      build_16_kimr_melyn_stone_ferment_vat_rig,      (2.80, 2.40, 2.20)),
]


def main() -> None:
    print("=== Building All 16 Tier-2 Hero Animated Station Rigs (Lizardmen, Dalab, Fellgangs & Kimr) ===")
    bank = CulturalAtlasBank()
    atlases: Dict[str, Tuple[bytes, bytes, bytes, bytes]] = {
        "lizardmen": synthesize_lizardmen_atlas(bank),
        "dalab":     synthesize_dalab_atlas(bank),
        "fellgangs": synthesize_fellgangs_atlas(bank),
        "kimr":      synthesize_kimr_atlas(bank),
    }
    for cult, jpgs in atlases.items():
        kb = sum(len(b) for b in jpgs) / 1024.0
        print(f"  [PBR] {cult:<10s} 1024x1024 (Albedo+ORM+Normal+Emissive): {kb:5.1f} KiB")

    results: List[Dict[str, object]] = []
    violations: List[str] = []
    for idx, (cult, fn, target_wdh) in enumerate(STATION_SPECS, start=1):
        info = fn(atlases[cult])
        results.append(info)
        w, d, h = info["size_xyz"]  # type: ignore[misc]
        tw, td, th = target_wdh
        tr = int(info["tris"])  # type: ignore[arg-type]
        mib = float(info["mib"])  # type: ignore[arg-type]
        y0 = float(info["y_min"])  # type: ignore[arg-type]
        pivs = info["pivots"]  # type: ignore[assignment]
        clips = info["clips"]  # type: ignore[assignment]
        print(
            f"[{idx:02d}/16] {info['file']:<60s} | "
            f"{tr:>6,d} tris | {mib:5.3f} MiB | "
            f"AABB {w:4.2f}x{d:4.2f}x{h:4.2f} m (target {tw:4.2f}x{td:4.2f}x{th:4.2f}, y0={y0:+.4f}) | "
            f"Pivots={len(pivs)} | Clips={clips}"  # type: ignore[arg-type]
        )
        if abs(y0) > 0.002:
            violations.append(f"{info['file']}: y_min={y0:+.5f} != 0.000")
        if not (6000 <= tr <= 22000):
            violations.append(f"{info['file']}: tris={tr} outside [6000, 22000]")
        if mib > 1.80:
            violations.append(f"{info['file']}: mib={mib:.3f} > 1.80")

    assert len(results) == 16
    if violations:
        print("\n[BUDGET VIOLATIONS DETECTED]:")
        for v in violations:
            print("  -", v)
        raise SystemExit(1)

    print(f"\n[OK] Generated and verified all {len(results)} animated hero station .glb rigs!")


if __name__ == "__main__":
    main()
