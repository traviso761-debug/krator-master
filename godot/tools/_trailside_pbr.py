#!/usr/bin/env python3
"""
godot/tools/_trailside_pbr.py
Shared 100%-PBR Material Baker, Beveled World-Metre UV Geometry Kernel, Lengyel Tangent
Compiler, and Automated GLB Validator for Tier 4 Open-World Trailside Setpiece Builders.

Guarantees:
  - Every material samples real hydrated `core/materials/{library,patterns}/*` maps
    (`albedo`, `normal`, `roughness` — loud assertion against Git LFS pointer stubs).
  - Every glTF material carries 512x512 JPEG Q92 `baseColorTexture` + OpenGL `normalTexture`
    + glTF `metallicRoughnessTexture` (`R=AO, G=roughness, B=metallic`) + `occlusionTexture`.
  - Tiling materials use `REPEAT` (10497) with 1:1 world-metre box/cylindrical/triplanar UVs
    and 44-triangle 3D chamfered bevels on structural blocks; carved/painted epigraphy &
    rock-art plaques use `CLAMP_TO_EDGE` (33071) with [0..1] UVs.
  - Automated post-export `assert_glb_100pct_pbr()` verifies 0 primitives lack `TEXCOORD_0`
    or `TANGENT`, and 0 materials lack `baseColorTexture`, `normalTexture`, or
    `metallicRoughnessTexture`.
"""

from __future__ import annotations

import dataclasses
import io
import json
import math
import os
import struct
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_ROOT = REPO_ROOT / "core" / "materials"
TAU = 2.0 * math.pi


@dataclasses.dataclass
class PBRMatSpec:
    name: str
    lib_id: str
    tint: Tuple[float, float, float] = (1.0, 1.0, 1.0)
    keep: float = 0.35
    rough_bias: float = 0.0
    metallic: float = 0.0
    tile_m: float = 1.0
    wrap_repeat: bool = True
    emissive_factor: Optional[List[float]] = None
    alpha_blend: bool = False
    base_alpha: float = 1.0
    double_sided: bool = True
    out_res: int = 512
    painter: Optional[Callable[[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray], None]] = None


def rot_x(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[1.0, 0.0, 0.0], [0.0, c, -s], [0.0, s, c]], dtype=np.float32)


def rot_y(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0.0, s], [0.0, 1.0, 0.0], [-s, 0.0, c]], dtype=np.float32)


def rot_z(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]], dtype=np.float32)


def basis_from_dir(axis_dir: np.ndarray) -> np.ndarray:
    y_ax = axis_dir.astype(np.float64)
    y_ax /= max(float(np.linalg.norm(y_ax)), 1e-8)
    up = np.array([0.0, 0.0, 1.0]) if abs(y_ax[1]) > 0.92 else np.array([0.0, 1.0, 0.0])
    x_ax = np.cross(up, y_ax)
    x_ax /= max(float(np.linalg.norm(x_ax)), 1e-8)
    z_ax = np.cross(x_ax, y_ax)
    return np.column_stack([x_ax, y_ax, z_ax]).astype(np.float32)


def periodic_fbm(size: int, freqs: List[int], amps: List[float], seed: int) -> np.ndarray:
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
    return (acc - mn) / (mx - mn) if mx - mn > 1e-6 else acc


def make_tileable(arr: np.ndarray, blend_px: int = 48) -> np.ndarray:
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


def height_to_normal(height: np.ndarray, strength: float = 2.5) -> np.ndarray:
    dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * 0.5 * strength
    dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * 0.5 * strength
    nx, ny = -dx, -dy
    nz = np.ones_like(height)
    inv = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz + 1e-8)
    return np.clip(np.stack([nx * inv * 0.5 + 0.5, ny * inv * 0.5 + 0.5, nz * inv * 0.5 + 0.5], axis=-1), 0.0, 1.0)


def blend_normals(n_base: np.ndarray, n_detail: np.ndarray, detail_weight: float = 0.65) -> np.ndarray:
    b = n_base * 2.0 - 1.0
    d = (n_detail * 2.0 - 1.0) * np.array([detail_weight, detail_weight, 1.0], dtype=np.float32)
    rx, ry = b[..., 0] + d[..., 0], b[..., 1] + d[..., 1]
    rz = b[..., 2] * np.maximum(0.2, d[..., 2])
    inv = 1.0 / np.sqrt(rx * rx + ry * ry + rz * rz + 1e-8)
    return np.clip(np.stack([rx * inv * 0.5 + 0.5, ry * inv * 0.5 + 0.5, rz * inv * 0.5 + 0.5], axis=-1), 0.0, 1.0)


_SOURCE_CACHE: Dict[Tuple[str, int], Tuple[np.ndarray, np.ndarray, np.ndarray]] = {}


def _resolve_map_file(folder: Path, stem: str) -> Path:
    for ext in (".jpg", ".png", ".jpeg", ".webp"):
        cand = folder / f"{stem}{ext}"
        if cand.is_file():
            sz = os.path.getsize(cand)
            assert sz > 2048, f"Git LFS stub or corrupt texture ({sz} bytes): {cand}"
            return cand
    raise FileNotFoundError(f"Missing {stem}.* in {folder}")


def load_pbr_source(lib_id: str, size: int = 768) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    ck = (lib_id, size)
    if ck in _SOURCE_CACHE:
        return _SOURCE_CACHE[ck]
    folder = (MAT_ROOT / lib_id) if lib_id.startswith("patterns/") else (MAT_ROOT / "library" / lib_id)
    assert folder.is_dir(), f"Missing material library folder: {folder}"
    p_alb = _resolve_map_file(folder, "albedo")
    p_nrm = _resolve_map_file(folder, "normal")
    p_rgh = _resolve_map_file(folder, "roughness")

    with Image.open(p_alb) as im:
        alb = make_tileable(np.asarray(im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS), np.float32) / 255.0)
    with Image.open(p_nrm) as im:
        nrm = make_tileable(np.asarray(im.convert("RGB").resize((size, size), Image.Resampling.LANCZOS), np.float32) / 255.0)
    with Image.open(p_rgh) as im:
        rgh = make_tileable(np.asarray(im.convert("L").resize((size, size), Image.Resampling.LANCZOS), np.float32) / 255.0)

    _SOURCE_CACHE[ck] = (alb, nrm, rgh)
    return alb, nrm, rgh


def _encode_jpg(arr: np.ndarray, out_res: int = 512, quality: int = 92, subsampling: int = 1) -> bytes:
    u8 = np.clip(np.round(arr * 255.0), 0.0, 255.0).astype(np.uint8)
    im = Image.fromarray(u8, mode="RGB")
    if im.width != out_res or im.height != out_res:
        im = im.resize((out_res, out_res), Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    im.save(buf, format="JPEG", quality=quality, optimize=True, subsampling=subsampling)
    return buf.getvalue()


def _encode_png_rgba(arr: np.ndarray, out_res: int = 512) -> bytes:
    u8 = np.clip(np.round(arr * 255.0), 0.0, 255.0).astype(np.uint8)
    im = Image.fromarray(u8, mode="RGBA")
    if im.width != out_res or im.height != out_res:
        im = im.resize((out_res, out_res), Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    im.save(buf, format="PNG", optimize=True)
    return buf.getvalue()


def bake_pbr_textures(spec: PBRMatSpec, work_res: int = 768) -> Tuple[bytes, bytes, bytes]:
    """Returns (baseColor_bytes, orm_jpg, normal_jpg) at spec.out_res (JPEG Q92, or RGBA PNG for cutout decals)."""
    lib_alb, lib_nrm, lib_rgh = load_pbr_source(spec.lib_id, work_res)
    lum = 0.2126 * lib_alb[..., 0] + 0.7152 * lib_alb[..., 1] + 0.0722 * lib_alb[..., 2]
    mean_lum = max(float(lum.mean()), 0.08)
    grain_ratio = np.clip(lum / mean_lum, 0.42, 1.65)[..., None]

    tint_arr = np.asarray(spec.tint, dtype=np.float32)[None, None, :]
    tinted = np.clip(tint_arr * grain_ratio, 0.0, 1.0)
    alb = np.clip(spec.keep * lib_alb + (1.0 - spec.keep) * tinted, 0.0, 1.0).copy()
    rgh = np.clip(lib_rgh + spec.rough_bias, 0.06, 0.98).copy()
    met = np.full((work_res, work_res), float(spec.metallic), dtype=np.float32)
    ao = np.clip(0.96 - 0.24 * np.maximum(0.0, 1.0 - grain_ratio[..., 0]), 0.52, 1.0).copy()
    h = np.zeros((work_res, work_res), dtype=np.float32)

    if spec.painter is not None:
        spec.painter(alb, rgh, met, ao, h)

    if np.any(np.abs(h) > 1e-5):
        nrm = blend_normals(height_to_normal(h, 2.6), lib_nrm, 0.62)
    else:
        nrm = lib_nrm

    orm = np.stack([np.clip(ao, 0.0, 1.0), np.clip(rgh, 0.0, 1.0), np.clip(met, 0.0, 1.0)], axis=-1)
    folder = (MAT_ROOT / spec.lib_id) if spec.lib_id.startswith("patterns/") else (MAT_ROOT / "library" / spec.lib_id)
    p_alb = _resolve_map_file(folder, "albedo")
    if spec.alpha_blend and not spec.wrap_repeat and p_alb.suffix.lower() == ".png":
        with Image.open(p_alb) as im_rgba:
            if "A" in im_rgba.getbands():
                a_ch = np.asarray(im_rgba.convert("RGBA").resize((work_res, work_res), Image.Resampling.LANCZOS), np.float32)[..., 3:4] / 255.0
                alb_bytes = _encode_png_rgba(np.concatenate([alb, a_ch * float(spec.base_alpha)], axis=-1), out_res=spec.out_res)
            else:
                alb_bytes = _encode_jpg(alb, out_res=spec.out_res, quality=92, subsampling=1)
    else:
        alb_bytes = _encode_jpg(alb, out_res=spec.out_res, quality=92, subsampling=1)
    orm_jpg = _encode_jpg(orm, out_res=min(spec.out_res, 256), quality=86, subsampling=2)
    nrm_jpg = _encode_jpg(nrm, out_res=spec.out_res, quality=86, subsampling=2)
    return alb_bytes, orm_jpg, nrm_jpg


def _compute_lengyel_tangents(pos: np.ndarray, nrm: np.ndarray, uv: np.ndarray, idx: np.ndarray) -> np.ndarray:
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
    for ii in (i0, i1, i2):
        np.add.at(tan1, ii, sdir)
        np.add.at(tan2, ii, tdir)
    t_ortho = tan1 - nrm * np.einsum("ij,ij->i", nrm, tan1)[:, None]
    t_len = np.linalg.norm(t_ortho, axis=-1)
    fallback = np.cross(nrm, np.where(np.abs(nrm[:, 1:2]) < 0.9, [0.0, 1.0, 0.0], [1.0, 0.0, 0.0]).astype(np.float32))
    fallback /= np.maximum(np.linalg.norm(fallback, axis=-1, keepdims=True), 1e-6)
    t_unit = np.where((t_len > 1e-5)[:, None], t_ortho / np.maximum(t_len, 1e-5)[:, None], fallback)
    handed = np.where(np.einsum("ij,ij->i", np.cross(nrm, t_unit), tan2) < 0.0, -1.0, 1.0).astype(np.float32)
    tangent = np.column_stack([t_unit, handed]).astype(np.float32)
    assert not np.isnan(tangent).any(), "NaN in computed Lengyel tangents"
    return tangent


def _chamfer_box_mesh(w: float, h: float, d: float, tile_m: float, bv: float) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """24-vertex, 44-triangle chamfered box (6 faces + 12 edge bevels + 8 corner tris) with 1:1 metre UVs."""
    hx, hy, hz = 0.5 * w, 0.5 * h, 0.5 * d
    faces = [
        # +X: u along -Z, v along +Y
        ([(+hx, -hy + bv, +hz - bv), (+hx, -hy + bv, -hz + bv), (+hx, +hy - bv, -hz + bv), (+hx, +hy - bv, +hz - bv)], (1.0, 0.0, 0.0), d, h),
        # -X: u along +Z, v along +Y
        ([(-hx, -hy + bv, -hz + bv), (-hx, -hy + bv, +hz - bv), (-hx, +hy - bv, +hz - bv), (-hx, +hy - bv, -hz + bv)], (-1.0, 0.0, 0.0), d, h),
        # +Y: u along +X, v along -Z
        ([(-hx + bv, +hy, +hz - bv), (+hx - bv, +hy, +hz - bv), (+hx - bv, +hy, -hz + bv), (-hx + bv, +hy, -hz + bv)], (0.0, 1.0, 0.0), w, d),
        # -Y: u along +X, v along +Z
        ([(-hx + bv, -hy, -hz + bv), (+hx - bv, -hy, -hz + bv), (+hx - bv, -hy, +hz - bv), (-hx + bv, -hy, +hz - bv)], (0.0, -1.0, 0.0), w, d),
        # +Z: u along +X, v along +Y
        ([(-hx + bv, -hy + bv, +hz), (+hx - bv, -hy + bv, +hz), (+hx - bv, +hy - bv, +hz), (-hx + bv, +hy - bv, +hz)], (0.0, 0.0, 1.0), w, h),
        # -Z: u along -X, v along +Y
        ([(+hx - bv, -hy + bv, -hz), (-hx + bv, -hy + bv, -hz), (-hx + bv, +hy - bv, -hz), (+hx - bv, +hy - bv, -hz)], (0.0, 0.0, -1.0), w, h),
    ]
    pos = np.array([v for f, _, _, _ in faces for v in f], dtype=np.float32)
    nrm = np.array([n for _, n, _, _ in faces for _ in range(4)], dtype=np.float32)
    uv_list = []
    inv_t = 1.0 / max(tile_m, 0.05)
    for _, _, su, sv in faces:
        u1, v1 = su * inv_t, sv * inv_t
        uv_list.extend([(0.0, v1), (u1, v1), (u1, 0.0), (0.0, 0.0)])
    uv = np.array(uv_list, dtype=np.float32)

    idx_list: List[int] = []
    for fi in range(6):
        k = fi * 4
        idx_list.extend([k, k + 1, k + 2, k, k + 2, k + 3])

    if bv > 1e-5:
        corner = np.sign(pos).astype(np.int32)
        def _at(sx: int, sy: int, sz: int, axis: int) -> int:
            for vi in range(24):
                if corner[vi, 0] == sx and corner[vi, 1] == sy and corner[vi, 2] == sz and abs(nrm[vi, axis]) > 0.5:
                    return vi
            return 0

        def _push_tri(a: int, b: int, c: int, ox: float, oy: float, oz: float) -> None:
            ux, uy, uz = pos[b] - pos[a]
            vx, vy, vz = pos[c] - pos[a]
            cx_n = uy * vz - uz * vy
            cy_n = uz * vx - ux * vz
            cz_n = ux * vy - uy * vx
            if cx_n * ox + cy_n * oy + cz_n * oz >= 0.0:
                idx_list.extend([a, b, c])
            else:
                idx_list.extend([a, c, b])

        for ax in range(3):
            b1, b2 = (ax + 1) % 3, (ax + 2) % 3
            for s1 in (-1, 1):
                for s2 in (-1, 1):
                    def _sg(t: int) -> Tuple[int, int, int]:
                        q = [0, 0, 0]
                        q[ax], q[b1], q[b2] = t, s1, s2
                        return q[0], q[1], q[2]
                    a0 = _at(*_sg(-1), b1)
                    a1 = _at(*_sg(+1), b1)
                    c0 = _at(*_sg(-1), b2)
                    c1 = _at(*_sg(+1), b2)
                    o = [0.0, 0.0, 0.0]
                    o[b1], o[b2] = float(s1), float(s2)
                    _push_tri(a0, a1, c1, o[0], o[1], o[2])
                    _push_tri(a0, c1, c0, o[0], o[1], o[2])
        for sx in (-1, 1):
            for sy in (-1, 1):
                for sz in (-1, 1):
                    _push_tri(_at(sx, sy, sz, 0), _at(sx, sy, sz, 1), _at(sx, sy, sz, 2), float(sx), float(sy), float(sz))

    return pos, nrm, uv, np.asarray(idx_list, dtype=np.uint32)


class MultiMatMeshBuilder:
    def __init__(self, name: str, mat_specs: Dict[str, PBRMatSpec]) -> None:
        self.name = name
        self.mat_specs = mat_specs
        self._pos: Dict[str, List[np.ndarray]] = {}
        self._nrm: Dict[str, List[np.ndarray]] = {}
        self._uv: Dict[str, List[np.ndarray]] = {}
        self._idx: Dict[str, List[np.ndarray]] = {}
        self._vcount: Dict[str, int] = {}

    def _spec(self, region: str) -> PBRMatSpec:
        assert region in self.mat_specs, f"Unknown trailside PBR material region: {region!r}"
        return self.mat_specs[region]

    def add_raw(
        self, region: str, pos: np.ndarray, nrm: np.ndarray, uv: np.ndarray, idx: np.ndarray,
        rot: Optional[np.ndarray] = None, offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        if len(idx) == 0:
            return
        spec = self._spec(region)
        mat = f"mat_{spec.name}"
        p = pos.astype(np.float32, copy=True)
        n = nrm.astype(np.float32, copy=True)
        if rot is not None:
            p = p @ rot.T
            n = n @ rot.T
        if offset is not None:
            p = p + np.asarray(offset, dtype=np.float32)
        n_len = np.linalg.norm(n, axis=-1, keepdims=True)
        n = np.where(n_len > 1e-8, n / np.maximum(n_len, 1e-8), np.array([0.0, 1.0, 0.0], np.float32))
        uv_f = uv.astype(np.float32, copy=True)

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
        self._uv.setdefault(mat, []).append(uv_f)
        self._idx.setdefault(mat, []).append(tris.reshape(-1) + base)
        self._vcount[mat] = base + len(p)

    def add_box(
        self, region: str, size: Tuple[float, float, float],
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), rot: Optional[np.ndarray] = None,
    ) -> None:
        spec = self._spec(region)
        w, h, d = float(size[0]), float(size[1]), float(size[2])
        if spec.wrap_repeat:
            mn = min(w, h, d)
            bv = min(0.015, 0.13 * mn) if mn >= 0.06 else 0.0
            pos, nrm, uv, idx = _chamfer_box_mesh(w, h, d, spec.tile_m, bv)
            self.add_raw(region, pos, nrm, uv, idx, rot=rot, offset=center)
            return

        hx, hy, hz = w * 0.5, h * 0.5, d * 0.5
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
        uv = np.tile(np.array([[0.0, 1.0], [1.0, 1.0], [1.0, 0.0], [0.0, 0.0]], dtype=np.float32), (6, 1))
        k = np.arange(6, dtype=np.uint32) * 4
        idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
        self.add_raw(region, pos, nrm, uv, idx, rot=rot, offset=center)

    def add_quad_panel(
        self, region: str, w: float, h: float,
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), rot: Optional[np.ndarray] = None,
        double_sided: bool = False,
    ) -> None:
        spec = self._spec(region)
        hw, hh = 0.5 * w, 0.5 * h
        pos = np.array([(-hw, -hh, 0.0), (+hw, -hh, 0.0), (+hw, +hh, 0.0), (-hw, +hh, 0.0)], dtype=np.float32)
        nrm = np.tile(np.array([[0.0, 0.0, 1.0]], dtype=np.float32), (4, 1))
        u1 = (w / max(spec.tile_m, 0.05)) if spec.wrap_repeat else 1.0
        v1 = (h / max(spec.tile_m, 0.05)) if spec.wrap_repeat else 1.0
        uv = np.array([[0.0, v1], [u1, v1], [u1, 0.0], [0.0, 0.0]], dtype=np.float32)
        idx = np.array([0, 1, 2, 0, 2, 3], dtype=np.uint32)
        self.add_raw(region, pos, nrm, uv, idx, rot=rot, offset=center)
        if double_sided:
            self.add_raw(region, pos, -nrm, uv, np.array([0, 2, 1, 0, 3, 2], dtype=np.uint32), rot=rot, offset=center)

    def add_lathe(
        self, region: str, profile_ra: List[Tuple[float, float]], n_seg: int = 18, axis: str = "y",
        u_panels: int = 1, v_panels: int = 1, smooth_radial: bool = True, smooth_profile: bool = False,
        theta0: float = 0.0, theta1: float = TAU, rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        spec = self._spec(region)
        prof = np.asarray(profile_ra, dtype=np.float32)
        n_pts = len(prof)
        if n_pts < 2:
            return
        ds = np.sqrt(np.diff(prof[:, 0]) ** 2 + np.diff(prof[:, 1]) ** 2)
        s_cum = np.concatenate([[0.0], np.cumsum(ds)])
        total_s = max(float(s_cum[-1]), 1e-5)
        max_r = max(float(prof[:, 0].max()), 0.04)
        arc_span = abs(theta1 - theta0) * max_r
        u_scale = max(0.25, arc_span / max(spec.tile_m, 0.05)) if spec.wrap_repeat else 1.0
        v_scale = max(0.25, total_s / max(spec.tile_m, 0.05)) if spec.wrap_repeat else 1.0

        cols = n_seg + 1
        ang = theta0 + (theta1 - theta0) * (np.arange(cols, dtype=np.float32) / n_seg)
        u_vals = np.linspace(0.0, u_scale, cols, dtype=np.float32)
        ca, sa = np.cos(ang), np.sin(ang)

        for i in range(n_pts - 1):
            r0, a0 = float(prof[i, 0]), float(prof[i, 1])
            r1, a1 = float(prof[i + 1, 0]), float(prof[i + 1, 1])
            if r0 < 1e-6 and r1 < 1e-6:
                continue
            v0 = v_scale * (1.0 - float(s_cum[i] / total_s))
            v1 = v_scale * (1.0 - float(s_cum[i + 1] / total_s))
            dr_s, da_s = r1 - r0, a1 - a0
            sl = math.hypot(dr_s, da_s)
            if sl < 1e-7:
                continue
            nr, na = da_s / sl, -dr_s / sl

            def _ring3(rv: float, av: float) -> Tuple[np.ndarray, np.ndarray]:
                if axis == "y":
                    return (np.column_stack([rv * sa, np.full(cols, av, np.float32), rv * ca]),
                            np.column_stack([nr * sa, np.full(cols, na, np.float32), nr * ca]))
                if axis == "x":
                    return (np.column_stack([np.full(cols, av, np.float32), rv * ca, rv * sa]),
                            np.column_stack([np.full(cols, na, np.float32), nr * ca, nr * sa]))
                return (np.column_stack([rv * ca, rv * sa, np.full(cols, av, np.float32)]),
                        np.column_stack([nr * ca, nr * sa, np.full(cols, na, np.float32)]))

            p_r0, n_r0 = _ring3(r0, a0)
            p_r1, n_r1 = _ring3(r1, a1)

            if smooth_radial:
                pos = np.vstack([p_r0, p_r1])
                nrm = np.vstack([n_r0, n_r1])
                uv = np.vstack([np.column_stack([u_vals, np.full(cols, v0, np.float32)]),
                                np.column_stack([u_vals, np.full(cols, v1, np.float32)])])
                k = np.arange(cols - 1, dtype=np.uint32)
                tris = np.column_stack([k, k + 1, k + cols + 1, k, k + cols + 1, k + cols]).reshape(-1)
                self.add_raw(region, pos, nrm, uv, tris, rot=rot, offset=offset)
            else:
                q = cols - 1
                v_a, v_b, v_c, v_d = p_r0[:-1], p_r0[1:], p_r1[1:], p_r1[:-1]
                fn = np.cross(v_b - v_a, v_d - v_a)
                low_fn = np.linalg.norm(fn, axis=-1) < 1e-9
                if np.any(low_fn):
                    fn[low_fn] = np.cross(v_c[low_fn] - v_b[low_fn], v_d[low_fn] - v_b[low_fn])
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
                bk = np.arange(q, dtype=np.uint32) * 4
                tris = np.column_stack([bk, bk + 1, bk + 2, bk, bk + 2, bk + 3]).reshape(-1)
                self.add_raw(region, pos, nrm, uv, tris, rot=rot, offset=offset)

    def add_cylinder(
        self, region: str, r_bot: float, r_top: float, h: float, n_seg: int = 16, axis: str = "y",
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), cap_bot: bool = True, cap_top: bool = True,
        smooth: bool = True, rot: Optional[np.ndarray] = None,
    ) -> None:
        prof: List[Tuple[float, float]] = []
        if cap_bot and r_bot > 1e-5:
            prof.append((0.0, -0.5 * h))
        prof.append((r_bot, -0.5 * h))
        prof.append((r_top, +0.5 * h))
        if cap_top and r_top > 1e-5:
            prof.append((0.0, +0.5 * h))
        self.add_lathe(region, prof, n_seg=n_seg, axis=axis, smooth_radial=smooth, rot=rot, offset=center)

    def add_tube_between(
        self, region: str, p0: Tuple[float, float, float] | np.ndarray, p1: Tuple[float, float, float] | np.ndarray,
        r0: float, r1: Optional[float] = None, n_seg: int = 10, caps: bool = True,
    ) -> None:
        a = np.asarray(p0, dtype=np.float32)
        b = np.asarray(p1, dtype=np.float32)
        d = b - a
        ln = float(np.linalg.norm(d))
        if ln < 1e-5:
            return
        self.add_cylinder(region, r0, r0 if r1 is None else r1, ln, n_seg=n_seg, center=tuple(0.5 * (a + b)),
                          cap_bot=caps, cap_top=caps, rot=basis_from_dir(d))

    def add_polyline_tube(self, region: str, pts: List[Tuple[float, float, float]], radius: float, n_seg: int = 8) -> None:
        for i in range(len(pts) - 1):
            self.add_tube_between(region, pts[i], pts[i + 1], r0=radius, r1=radius, n_seg=n_seg, caps=(i == 0 or i == len(pts) - 2))

    def add_polyline_taper(
        self, region: str, pts: List[Tuple[float, float, float]], r_start: float, r_end: float, n_seg: int = 10,
    ) -> None:
        n = len(pts) - 1
        for i in range(n):
            ra = r_start + (r_end - r_start) * (i / n)
            rb = r_start + (r_end - r_start) * ((i + 1) / n)
            self.add_tube_between(region, pts[i], pts[i + 1], ra, rb, n_seg=n_seg, caps=(i == 0 or i == n - 1))

    def add_crystal_prism(
        self, region: str, p_base: Tuple[float, float, float], axis_dir: Tuple[float, float, float],
        radius: float, length: float, n_sides: int = 6,
    ) -> None:
        rot = basis_from_dir(np.asarray(axis_dir, dtype=np.float32))
        self.add_lathe(region, [(0.0, 0.0), (radius, 0.0), (radius * 0.92, 0.72 * length), (0.0, length)],
                       n_seg=n_sides, smooth_radial=False, rot=rot, offset=p_base)

    def add_annulus(
        self, region: str, r_in: float, r_out: float, a0: float, a1: float, n_seg: int = 16,
        axis: str = "y", smooth: bool = True, rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        self.add_lathe(region, [(r_in, a0), (r_out, a0), (r_out, a1), (r_in, a1), (r_in, a0)],
                       n_seg=n_seg, axis=axis, smooth_radial=smooth, rot=rot, offset=offset)

    def add_torus(
        self, region: str, r_major: float, r_minor: float, n_maj: int = 16, n_min: int = 8,
        axis: str = "y", arc0: float = 0.0, arc1: float = TAU, rot: Optional[np.ndarray] = None,
        offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> None:
        phi = np.linspace(0.0, TAU, n_min + 1, dtype=np.float32)
        prof = [(r_major + r_minor * float(math.cos(p)), r_minor * float(math.sin(p))) for p in phi]
        self.add_lathe(region, prof, n_seg=n_maj, axis=axis, theta0=arc0, theta1=arc1, rot=rot, offset=offset)

    def add_sphere(
        self, region: str, radius: float, center: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        n_seg: int = 16, n_rings: int = 8, scale_xyz: Tuple[float, float, float] = (1.0, 1.0, 1.0),
        rot: Optional[np.ndarray] = None,
    ) -> None:
        spec = self._spec(region)
        phis = np.linspace(-0.5 * math.pi, +0.5 * math.pi, n_rings + 1, dtype=np.float32)
        thetas = np.linspace(0.0, TAU, n_seg + 1, dtype=np.float32)
        sx, sy, sz = scale_xyz
        u_sc = max(0.3, (TAU * radius * 0.5 * (sx + sz)) / max(spec.tile_m, 0.05)) if spec.wrap_repeat else 1.0
        v_sc = max(0.3, (math.pi * radius * sy) / max(spec.tile_m, 0.05)) if spec.wrap_repeat else 1.0
        verts, nrms, uvs = [], [], []
        for ip, ph in enumerate(phis):
            cp, sp = math.cos(float(ph)), math.sin(float(ph))
            for it, th in enumerate(thetas):
                ct, st = math.cos(float(th)), math.sin(float(th))
                ux, uy, uz = cp * st, sp, cp * ct
                verts.append((radius * sx * ux, radius * sy * uy, radius * sz * uz))
                nrms.append((ux / max(sx, 1e-4), uy / max(sy, 1e-4), uz / max(sz, 1e-4)))
                uvs.append((u_sc * (it / n_seg), v_sc * (1.0 - ip / n_rings)))
        tris = []
        stride = n_seg + 1
        for ip in range(n_rings):
            for it in range(n_seg):
                a = ip * stride + it
                tris.extend([a, a + 1, a + stride + 1, a, a + stride + 1, a + stride])
        self.add_raw(region, np.asarray(verts, np.float32), np.asarray(nrms, np.float32),
                     np.asarray(uvs, np.float32), np.asarray(tris, np.uint32), rot=rot, offset=center)

    def add_rock_boulder(
        self, region: str, radii: Tuple[float, float, float], base_y: float,
        cx: float = 0.0, cz: float = 0.0, seed: int = 1, n_seg: int = 12, n_rings: int = 8,
        rot: Optional[np.ndarray] = None, base: float = 0.0,
    ) -> None:
        """base (0..1): how far the lower rings flare out toward the full radius (0: the original narrow foot, about
        0.16 of the radius at the ground; 1: a boulder that sits broad on its base, as a settled stone does)."""
        spec = self._spec(region)
        rng = np.random.default_rng(seed)
        phis = np.linspace(-0.45 * math.pi, +0.5 * math.pi, n_rings + 1, dtype=np.float32)
        thetas = np.linspace(0.0, TAU, n_seg + 1, dtype=np.float32)
        rx, ry, rz = radii
        u_sc = max(0.35, (TAU * 0.5 * (rx + rz)) / max(spec.tile_m, 0.05)) if spec.wrap_repeat else 1.0
        v_sc = max(0.35, (2.2 * ry) / max(spec.tile_m, 0.05)) if spec.wrap_repeat else 1.0
        k1 = rng.uniform(0.0, TAU, 3)
        verts = np.zeros(((n_rings + 1) * (n_seg + 1), 3), dtype=np.float32)
        uvs = np.zeros(((n_rings + 1) * (n_seg + 1), 2), dtype=np.float32)
        idx_v = 0
        for ip, ph in enumerate(phis):
            cp, sp = math.cos(float(ph)), math.sin(float(ph))
            t_h = (sp - math.sin(-0.45 * math.pi)) / (1.0 - math.sin(-0.45 * math.pi))
            if base > 0.0 and sp < 0.0:
                cp = cp + base * (1.0 - cp) * (1.0 - t_h) ** 2
            taper = 1.0 - 0.22 * (t_h ** 1.6)
            for it, th in enumerate(thetas):
                th_w = 0.0 if it == n_seg else float(th)
                ct, st = math.cos(th_w), math.sin(th_w)
                wob = 1.0 + 0.11 * math.cos(2.0 * th_w + float(k1[0])) * cp + 0.07 * math.sin(3.0 * th_w - 2.0 * float(ph) + float(k1[1]))
                px = rx * wob * cp * st * taper
                pz = rz * wob * cp * ct * taper
                py = 0.0 if ip == 0 else 2.0 * ry * t_h
                verts[idx_v] = (px, py, pz)
                uvs[idx_v] = (u_sc * (it / n_seg), v_sc * (1.0 - ip / n_rings))
                idx_v += 1
        if rot is not None:
            verts = verts @ rot.T
            verts[:, 1] -= float(verts[:, 1].min())
        verts += np.array([cx, base_y, cz], dtype=np.float32)

        stride = n_seg + 1
        f_pos, f_nrm, f_uv, f_idx = [], [], [], []
        vc = 0
        for ip in range(n_rings):
            for it in range(n_seg):
                i0 = ip * stride + it
                va, vb, vc_p, vd = verts[i0], verts[i0 + 1], verts[i0 + stride + 1], verts[i0 + stride]
                fn = np.cross(vb - va, vd - va)
                if np.linalg.norm(fn) < 1e-8:
                    fn = np.cross(vc_p - vb, vd - vb)
                if np.linalg.norm(fn) < 1e-8:
                    continue
                fn /= np.linalg.norm(fn)
                mid = 0.25 * (va + vb + vc_p + vd) - np.array([cx, base_y + 0.7 * ry, cz], np.float32)
                if float(np.dot(fn, mid)) < 0.0:
                    fn = -fn
                f_pos.extend([va, vb, vc_p, vd])
                f_nrm.extend([fn, fn, fn, fn])
                f_uv.extend([uvs[i0], uvs[i0 + 1], uvs[i0 + stride + 1], uvs[i0 + stride]])
                f_idx.extend([vc, vc + 1, vc + 2, vc, vc + 2, vc + 3])
                vc += 4
        bc = np.array([cx, base_y, cz], dtype=np.float32)
        for it in range(n_seg):
            va, vb = verts[it + 1], verts[it]
            fn = np.array([0.0, -1.0, 0.0], dtype=np.float32)
            f_pos.extend([bc, va, vb])
            f_nrm.extend([fn, fn, fn])
            f_uv.extend([(0.5 * u_sc, 0.5 * v_sc), (u_sc, 0.0), (0.0, 0.0)])
            f_idx.extend([vc, vc + 1, vc + 2])
            vc += 3
        self.add_raw(region, np.asarray(f_pos, np.float32), np.asarray(f_nrm, np.float32),
                     np.asarray(f_uv, np.float32), np.asarray(f_idx, np.uint32))

    # ------------------------------------------------------------------
    # Watertight CSG (`tools/geometry/manifold_csg.py`) & B-Rep CAD (`tools/geometry/cad_station_parts.py`)
    # ------------------------------------------------------------------
    @staticmethod
    def _geom_modules():
        import sys
        geom_dir = str(REPO_ROOT / "tools" / "geometry")
        if geom_dir not in sys.path:
            sys.path.insert(0, geom_dir)
        import manifold_csg as mcsg
        import cad_station_parts as ccad
        return mcsg, ccad

    @staticmethod
    def _axis_rot(axis: str, rot: Optional[np.ndarray]) -> Optional[np.ndarray]:
        r_ax = None
        if axis == "x":
            r_ax = rot_y(0.5 * math.pi)
        elif axis == "y":
            r_ax = rot_x(-0.5 * math.pi)
        if r_ax is None:
            return rot
        return r_ax if rot is None else (rot @ r_ax)

    def add_manifold(
        self, region: str, solid: Any, sharp_angle: float = 48.0,
        rot: Optional[np.ndarray] = None, offset: Optional[Tuple[float, float, float] | np.ndarray] = None,
    ) -> Dict[str, Any]:
        spec = self._spec(region)
        mcsg, _ = self._geom_modules()
        uv_mode = "world" if spec.wrap_repeat else "unit01"
        uv_sc = 1.0 / max(spec.tile_m, 0.05)
        m = mcsg.manifold_to_uv_mesh(solid, sharp_angle=sharp_angle, uv_scale=uv_sc, uv_mode=uv_mode)
        self.add_raw(region, m["P"], m["N"], m["UV"], m["T"].reshape(-1), rot=rot, offset=offset)
        return m

    def add_hollow_box_csg(
        self, region: str, size: Tuple[float, float, float], wall_t: float = 0.024,
        open_face: str = "+y", bevel: float = 0.006, rabbet_lip: bool = True, keyhole_front: bool = False,
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), rot: Optional[np.ndarray] = None,
    ) -> float:
        mcsg, _ = self._geom_modules()
        solid, holds_m3 = mcsg.build_hollow_box_csg(
            float(size[0]), float(size[1]), float(size[2]),
            wall_t=wall_t, open_face=open_face, bevel=bevel, rabbet_lip=rabbet_lip, keyhole_front=keyhole_front,
        )
        self.add_manifold(region, solid, sharp_angle=48.0, rot=rot, offset=center)
        return holds_m3

    def add_pierced_jali_screen(
        self, region: str, width: float, height: float, thickness: float = 0.036,
        frame_border: float = 0.055, hex_pitch: float = 0.10,
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), rot: Optional[np.ndarray] = None,
    ) -> int:
        mcsg, _ = self._geom_modules()
        solid, n_cuts = mcsg.build_pierced_jali_screen(
            width=width, height=height, thickness=thickness, frame_border=frame_border, hex_pitch=hex_pitch,
        )
        self.add_manifold(region, solid, sharp_angle=48.0, rot=rot, offset=center)
        return n_cuts

    def add_tufted_cushion(
        self, region: str, width: float, depth: float, thickness: float = 0.09,
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), tufts_x: int = 4, tufts_z: int = 2,
        include_bolsters: bool = False, rot: Optional[np.ndarray] = None,
    ) -> None:
        spec = self._spec(region)
        mcsg, _ = self._geom_modules()
        uv_mode = "world" if spec.wrap_repeat else "unit01"
        m = mcsg.build_inflated_tufted_cushion(
            width=width, depth=depth, thickness=thickness, center=(0.0, 0.0, 0.0),
            tufts_x=tufts_x, tufts_z=tufts_z, include_bolsters=include_bolsters,
            tile_m=max(spec.tile_m, 0.05), uv_mode=uv_mode,
        )
        self.add_raw(region, m["P"], m["N"], m["UV"], m["T"].reshape(-1), rot=rot, offset=center)

    def add_involute_gear(
        self, region: str, n_teeth: int = 18, module_m: float = 0.012, thickness: float = 0.030,
        bore_r: float = 0.020, spokes: int = 5, axis: str = "z",
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), rot: Optional[np.ndarray] = None,
    ) -> None:
        spec = self._spec(region)
        _, ccad = self._geom_modules()
        part = ccad.build_involute_spur_gear(
            n_teeth=n_teeth, module_m=module_m, thickness=thickness, bore_r=bore_r, spokes=spokes,
        )
        uv_mode = "world" if spec.wrap_repeat else "unit01"
        m = ccad.brep_to_uv_mesh(part, tol=0.0018, uv_scale=1.0 / max(spec.tile_m, 0.05), uv_mode=uv_mode)
        self.add_raw(region, m["P"], m["N"], m["UV"], m["T"].reshape(-1), rot=self._axis_rot(axis, rot), offset=center)

    def add_ratchet_wheel(
        self, region: str, n_teeth: int = 12, outer_r: float = 0.092, inner_r: float = 0.072,
        thickness: float = 0.024, bore_r: float = 0.018, axis: str = "z",
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), rot: Optional[np.ndarray] = None,
    ) -> None:
        spec = self._spec(region)
        _, ccad = self._geom_modules()
        wheel, _ = ccad.build_ratchet_wheel_and_pawl(
            n_teeth=n_teeth, outer_r=outer_r, inner_r=inner_r, thickness=thickness, bore_r=bore_r,
        )
        uv_mode = "world" if spec.wrap_repeat else "unit01"
        m = ccad.brep_to_uv_mesh(wheel, tol=0.0018, uv_scale=1.0 / max(spec.tile_m, 0.05), uv_mode=uv_mode)
        self.add_raw(region, m["P"], m["N"], m["UV"], m["T"].reshape(-1), rot=self._axis_rot(axis, rot), offset=center)

    def add_bearing_pillow_block(
        self, region: str, bore_r: float = 0.022, width: float = 0.13, center_h: float = 0.068,
        thickness: float = 0.036, axis: str = "z",
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), rot: Optional[np.ndarray] = None,
    ) -> None:
        spec = self._spec(region)
        _, ccad = self._geom_modules()
        block = ccad.build_bearing_pillow_block(bore_r=bore_r, width=width, center_h=center_h, thickness=thickness)
        uv_mode = "world" if spec.wrap_repeat else "unit01"
        m = ccad.brep_to_uv_mesh(block, tol=0.0020, uv_scale=1.0 / max(spec.tile_m, 0.05), uv_mode=uv_mode)
        self.add_raw(region, m["P"], m["N"], m["UV"], m["T"].reshape(-1), rot=self._axis_rot(axis, rot), offset=center)

    def add_catenary_cable(
        self, region: str, p0: Tuple[float, float, float], p1: Tuple[float, float, float],
        radius: float = 0.011, slack_ratio: float = 1.06, strands: int = 3,
    ) -> float:
        spec = self._spec(region)
        _, ccad = self._geom_modules()
        uv_mode = "world" if spec.wrap_repeat else "unit01"
        m = ccad.solve_catenary_3d_cable(
            p0, p1, radius=radius, slack_ratio=slack_ratio, strands=strands, uv_mode=uv_mode,
        )
        self.add_raw(region, m["P"], m["N"], m["UV"], m["T"].reshape(-1))
        return float(m["arc_length_m"])

    def add_wear_decal(
        self, region: str, width: float, depth: float,
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), yaw: float = 0.0, hover_m: float = 0.0018,
    ) -> None:
        """Project a horizontal (+Y normal) RGBA workshop wear decal `hover_m` proud of a plinth or floor (zero Z-fighting)."""
        hw, hd = 0.5 * float(width), 0.5 * float(depth)
        pos = np.array([(-hw, 0.0, +hd), (+hw, 0.0, +hd), (+hw, 0.0, -hd), (-hw, 0.0, -hd)], dtype=np.float32)
        nrm = np.tile(np.array([[0.0, 1.0, 0.0]], dtype=np.float32), (4, 1))
        uv = np.array([[0.0, 1.0], [1.0, 1.0], [1.0, 0.0], [0.0, 0.0]], dtype=np.float32)
        idx = np.array([0, 1, 2, 0, 2, 3], dtype=np.uint32)
        off = (float(center[0]), float(center[1]) + float(hover_m), float(center[2]))
        r = rot_y(yaw) if abs(yaw) > 1e-6 else None
        self.add_raw(region, pos, nrm, uv, idx, rot=r, offset=off)

    def fit_envelope(self, target_w: float, target_d: float, target_h: float) -> None:
        all_p = np.vstack([np.vstack(v) for v in self._pos.values()])
        bmin, bmax = all_p.min(axis=0), all_p.max(axis=0)
        cx, cz = 0.5 * (bmin[0] + bmax[0]), 0.5 * (bmin[2] + bmax[2])
        sx = target_w / max(float(bmax[0] - bmin[0]), 1e-4)
        sy = target_h / max(float(bmax[1] - bmin[1]), 1e-4)
        sz = target_d / max(float(bmax[2] - bmin[2]), 1e-4)
        scale = np.array([sx, sy, sz], dtype=np.float32)
        inv_s = np.array([1.0 / sx, 1.0 / sy, 1.0 / sz], dtype=np.float32)
        for mat in self._pos:
            for i in range(len(self._pos[mat])):
                p = self._pos[mat][i]
                p[:, 0] = (p[:, 0] - cx) * scale[0]
                p[:, 1] = (p[:, 1] - bmin[1]) * scale[1]
                p[:, 2] = (p[:, 2] - cz) * scale[2]
                n = self._nrm[mat][i] * inv_s
                nl = np.linalg.norm(n, axis=-1, keepdims=True)
                self._nrm[mat][i] = np.where(nl > 1e-8, n / np.maximum(nl, 1e-8), n)

    def compile_primitives(self) -> List[Dict[str, Any]]:
        out: List[Dict[str, Any]] = []
        for mat in sorted(self._pos.keys()):
            pos = np.vstack(self._pos[mat]).astype(np.float32)
            nrm = np.vstack(self._nrm[mat]).astype(np.float32)
            uv = np.vstack(self._uv[mat]).astype(np.float32)
            idx = np.concatenate(self._idx[mat]).astype(np.uint32)

            key = np.hstack([np.round(pos * 10000.0).astype(np.int32), np.round(nrm * 1000.0).astype(np.int32), np.round(uv * 8192.0).astype(np.int32)])
            _, first_idx, inv_map = np.unique(key, axis=0, return_index=True, return_inverse=True)
            pos, nrm, uv = pos[first_idx], nrm[first_idx], uv[first_idx]
            idx = inv_map[idx].astype(np.uint32)
            tangent = _compute_lengyel_tangents(pos, nrm, uv, idx)
            out.append({"material": mat, "pos": pos, "nrm": nrm, "tan": tangent, "uv": uv, "idx": idx})
        return out


def build_convex_box_collider(size: Tuple[float, float, float], y0: float = 0.0, cx: float = 0.0, cz: float = 0.0) -> Dict[str, np.ndarray]:
    hx, hy, hz = 0.5 * size[0], 0.5 * size[1], 0.5 * size[2]
    cy = y0 + hy
    faces = [
        ([(+hx, -hy, +hz), (+hx, -hy, -hz), (+hx, +hy, -hz), (+hx, +hy, +hz)], (1.0, 0.0, 0.0)),
        ([(-hx, -hy, -hz), (-hx, -hy, +hz), (-hx, +hy, +hz), (-hx, +hy, -hz)], (-1.0, 0.0, 0.0)),
        ([(-hx, +hy, +hz), (+hx, +hy, +hz), (+hx, +hy, -hz), (-hx, +hy, -hz)], (0.0, 1.0, 0.0)),
        ([(-hx, -hy, -hz), (+hx, -hy, -hz), (+hx, -hy, +hz), (-hx, -hy, +hz)], (0.0, -1.0, 0.0)),
        ([(-hx, -hy, +hz), (+hx, -hy, +hz), (+hx, +hy, +hz), (-hx, +hy, +hz)], (0.0, 0.0, 1.0)),
        ([(+hx, -hy, -hz), (-hx, -hy, -hz), (-hx, +hy, -hz), (+hx, +hy, -hz)], (0.0, 0.0, -1.0)),
    ]
    pos = np.array([v for f, _ in faces for v in f], dtype=np.float32) + np.array([cx, cy, cz], dtype=np.float32)
    nrm = np.array([n for _, n in faces for _ in range(4)], dtype=np.float32)
    uv = np.tile(np.array([[0.0, 1.0], [1.0, 1.0], [1.0, 0.0], [0.0, 0.0]], dtype=np.float32), (6, 1))
    k = np.arange(6, dtype=np.uint32) * 4
    idx = np.column_stack([k, k + 1, k + 2, k, k + 2, k + 3]).reshape(-1)
    tan = _compute_lengyel_tangents(pos, nrm, uv, idx)
    return {"pos": pos, "nrm": nrm, "tan": tan, "uv": uv, "idx": idx.astype(np.uint16)}


class SceneNodeSpec:
    def __init__(
        self, name: str, visual: Optional[MultiMatMeshBuilder] = None,
        collider: Optional[Dict[str, np.ndarray]] = None, children: Optional[List["SceneNodeSpec"]] = None,
        translation: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    ) -> None:
        self.name = name
        self.visual = visual
        self.collider = collider
        self.children = children or []
        self.translation = translation


def assert_glb_100pct_pbr(glb_path: Path, require_tangent: bool = True) -> Dict[str, Any]:
    """Automated GLB binary + JSON verification:
       - 0 visual primitives may lack TEXCOORD_0, TANGENT (when require_tangent), or material
       - 0 materials may lack baseColorTexture + normalTexture + metallicRoughnessTexture
       - Every image bufferView has real image bytes (> 256 bytes)
    """
    raw = glb_path.read_bytes()
    assert len(raw) >= 28, f"{glb_path}: truncated GLB"
    magic, version, total_len, json_len, json_type = struct.unpack_from("<IIIII", raw, 0)
    assert magic == 0x46546C67 and version == 2 and total_len == len(raw) and json_type == 0x4E4F534A
    gjson = json.loads(raw[20:20 + json_len].decode("utf-8"))

    meshes = gjson.get("meshes", [])
    mats = gjson.get("materials", [])
    texs = gjson.get("textures", [])
    imgs = gjson.get("images", [])
    bvs = gjson.get("bufferViews", [])
    assert len(meshes) > 0 and len(mats) > 0, f"{glb_path}: empty meshes or materials"

    col_mesh_ids = {
        nd["mesh"]
        for nd in gjson.get("nodes", [])
        if "mesh" in nd and ("-convcolonly" in nd.get("name", "") or "-colonly" in nd.get("name", ""))
    }
    missing_uv = []
    missing_tan = []
    missing_mat = []
    for mi, m in enumerate(meshes):
        m_nm = str(m.get("name", mi))
        if mi in col_mesh_ids or "-convcolonly" in m_nm or "-colonly" in m_nm:
            continue
        for pi, pr in enumerate(m.get("primitives", [])):
            attrs = pr.get("attributes", {})
            if "TEXCOORD_0" not in attrs:
                missing_uv.append(f"{m_nm}[{pi}]")
            if require_tangent and "TANGENT" not in attrs:
                missing_tan.append(f"{m_nm}[{pi}]")
            if "material" not in pr or pr["material"] is None:
                missing_mat.append(f"{m_nm}[{pi}]")

    bad_mats = []
    for i, mat in enumerate(mats):
        nm = mat.get("name", f"mat_{i}")
        pbr = mat.get("pbrMetallicRoughness", {})
        if "baseColorTexture" not in pbr or "metallicRoughnessTexture" not in pbr or "normalTexture" not in mat:
            bad_mats.append(nm)
            continue
        for tkey, tref in [
            ("baseColorTexture", pbr["baseColorTexture"]),
            ("metallicRoughnessTexture", pbr["metallicRoughnessTexture"]),
            ("normalTexture", mat["normalTexture"]),
        ]:
            t_idx = tref["index"]
            src_idx = texs[t_idx]["source"]
            bv_idx = imgs[src_idx]["bufferView"]
            bv_len = bvs[bv_idx]["byteLength"]
            bv_off = 20 + json_len + 8 + bvs[bv_idx]["byteOffset"]
            is_img = (raw[bv_off:bv_off + 2] == b"\xff\xd8") or (raw[bv_off:bv_off + 4] == b"\x89PNG")
            if bv_len <= 256 or not is_img:
                bad_mats.append(f"{nm}:{tkey}_stub({bv_len})")

    assert not missing_uv, f"{glb_path}: primitives missing TEXCOORD_0: {missing_uv}"
    assert not missing_tan, f"{glb_path}: primitives missing TANGENT: {missing_tan}"
    assert not missing_mat, f"{glb_path}: primitives missing material: {missing_mat}"
    assert not bad_mats, f"{glb_path}: materials missing 3-map PBR textures: {bad_mats}"
    return gjson


def export_pbr_setpieces_glb(
    out_path: Path, scene_name: str, root_specs: List[SceneNodeSpec],
    mat_specs: Dict[str, PBRMatSpec], generator_name: str,
) -> Tuple[int, int, List[Tuple[str, int, np.ndarray, np.ndarray]]]:
    # Collect all compiled primitives first so we know exact used material set
    compiled_cache: Dict[int, List[Dict[str, Any]]] = {}
    used_mat_names: List[str] = []
    used_set = set()

    def _collect_mats(spec: SceneNodeSpec) -> None:
        if spec.visual is not None:
            prims = spec.visual.compile_primitives()
            compiled_cache[id(spec)] = prims
            for p in prims:
                mn = str(p["material"])
                if mn not in used_set:
                    used_set.add(mn)
                    used_mat_names.append(mn)
        for ch in spec.children:
            _collect_mats(ch)

    for r in root_specs:
        _collect_mats(r)

    assert used_mat_names, f"{out_path}: no visual materials used"
    spec_by_mat_name = {f"mat_{s.name}": s for s in mat_specs.values()}

    bin_chunks: List[bytes] = []
    buffer_views: List[Dict[str, Any]] = []
    accessors: List[Dict[str, Any]] = []
    byte_offset = 0

    def _append_bv(raw: bytes, target: Optional[int] = None) -> int:
        nonlocal byte_offset
        pad = (4 - (len(raw) % 4)) % 4
        padded = raw + (b"\x00" * pad)
        bv: Dict[str, Any] = {"buffer": 0, "byteOffset": byte_offset, "byteLength": len(raw)}
        if target is not None:
            bv["target"] = target
        idx_bv = len(buffer_views)
        buffer_views.append(bv)
        bin_chunks.append(padded)
        byte_offset += len(padded)
        return idx_bv

    def _append_acc(arr: np.ndarray, comp_type: int, acc_type: str, target: int, with_minmax: bool = False) -> int:
        bv_i = _append_bv(arr.tobytes(), target=target)
        acc: Dict[str, Any] = {"bufferView": bv_i, "byteOffset": 0, "componentType": comp_type, "count": int(arr.shape[0]), "type": acc_type}
        if with_minmax:
            acc["min"] = [float(v) for v in arr.min(axis=0)]
            acc["max"] = [float(v) for v in arr.max(axis=0)]
        idx_a = len(accessors)
        accessors.append(acc)
        return idx_a

    # Sampler 0 = REPEAT (10497), Sampler 1 = CLAMP_TO_EDGE (33071)
    samplers = [
        {"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497},
        {"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071},
    ]
    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []
    materials_list: List[Dict[str, Any]] = []
    mat_index_map: Dict[str, int] = {}
    img_dedup: Dict[bytes, int] = {}
    tex_dedup: Dict[Tuple[int, int], int] = {}

    for mname in used_mat_names:
        mspec = spec_by_mat_name[mname]
        alb_jpg, orm_jpg, nrm_jpg = bake_pbr_textures(mspec)
        samp_idx = 0 if mspec.wrap_repeat else 1
        tex_indices = []
        for suffix, img_b in (("albedo", alb_jpg), ("orm", orm_jpg), ("normal", nrm_jpg)):
            img_i = img_dedup.get(img_b)
            if img_i is None:
                bv_i = _append_bv(img_b, target=None)
                img_i = len(images)
                mime = "image/png" if img_b[:4] == b"\x89PNG" else "image/jpeg"
                images.append({"name": f"{mspec.name}_{suffix}", "bufferView": bv_i, "mimeType": mime})
                img_dedup[img_b] = img_i
            tkey = (samp_idx, img_i)
            tex_i = tex_dedup.get(tkey)
            if tex_i is None:
                tex_i = len(textures)
                textures.append({"sampler": samp_idx, "source": img_i})
                tex_dedup[tkey] = tex_i
            tex_indices.append(tex_i)

        is_rgba_png = alb_jpg[:4] == b"\x89PNG"
        mat_entry: Dict[str, Any] = {
            "name": mname,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0 if is_rgba_png else float(mspec.base_alpha)],
                "baseColorTexture": {"index": tex_indices[0]},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": tex_indices[1]},
            },
            "normalTexture": {"index": tex_indices[2], "scale": 1.0},
            "occlusionTexture": {"index": tex_indices[1], "strength": 0.85},
            "doubleSided": bool(mspec.double_sided),
        }
        if mspec.alpha_blend:
            mat_entry["alphaMode"] = "BLEND"
        if mspec.emissive_factor is not None:
            mat_entry["emissiveFactor"] = [float(x) for x in mspec.emissive_factor]
            mat_entry["emissiveTexture"] = {"index": tex_indices[0]}
        mat_index_map[mname] = len(materials_list)
        materials_list.append(mat_entry)

    meshes: List[Dict[str, Any]] = []
    nodes: List[Dict[str, Any]] = []
    total_tris = 0
    stats: List[Tuple[str, int, np.ndarray, np.ndarray]] = []

    def _emit_node(spec: SceneNodeSpec, acc_pts: List[np.ndarray], parent_pos: np.ndarray) -> Tuple[int, int]:
        nonlocal total_tris
        node_idx = len(nodes)
        w_pos = parent_pos + np.asarray(spec.translation, dtype=np.float32)
        nd: Dict[str, Any] = {"name": spec.name, "translation": [round(float(c), 5) for c in spec.translation]}
        nodes.append(nd)
        sub_tris = 0

        if id(spec) in compiled_cache:
            prims = compiled_cache[id(spec)]
            if prims:
                g_prims = []
                for p in prims:
                    pos, idx = p["pos"], p["idx"]
                    acc_pts.append(pos + w_pos)
                    a_pos = _append_acc(pos, 5126, "VEC3", 34962, with_minmax=True)
                    a_nrm = _append_acc(p["nrm"], 5126, "VEC3", 34962)
                    a_tan = _append_acc(p["tan"], 5126, "VEC4", 34962)
                    a_uv = _append_acc(p["uv"], 5126, "VEC2", 34962)
                    a_idx = _append_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963) if len(pos) <= 65535 else _append_acc(idx.astype(np.uint32), 5125, "SCALAR", 34963)
                    nt = len(idx) // 3
                    total_tris += nt
                    sub_tris += nt
                    g_prims.append({
                        "attributes": {"POSITION": a_pos, "NORMAL": a_nrm, "TANGENT": a_tan, "TEXCOORD_0": a_uv},
                        "indices": a_idx,
                        "material": mat_index_map[str(p["material"])],
                        "mode": 4,
                    })
                m_idx = len(meshes)
                meshes.append({"name": f"{spec.name}Mesh", "primitives": g_prims})
                nd["mesh"] = m_idx
        elif spec.collider is not None:
            col = spec.collider
            a_pos = _append_acc(col["pos"], 5126, "VEC3", 34962, with_minmax=True)
            a_nrm = _append_acc(col["nrm"], 5126, "VEC3", 34962)
            a_tan = _append_acc(col["tan"], 5126, "VEC4", 34962)
            a_uv = _append_acc(col["uv"], 5126, "VEC2", 34962)
            a_idx = _append_acc(col["idx"].astype(np.uint16), 5123, "SCALAR", 34963)
            nt = len(col["idx"]) // 3
            total_tris += nt
            sub_tris += nt
            m_idx = len(meshes)
            meshes.append({
                "name": f"{spec.name}Mesh",
                "primitives": [{
                    "attributes": {"POSITION": a_pos, "NORMAL": a_nrm, "TANGENT": a_tan, "TEXCOORD_0": a_uv},
                    "indices": a_idx,
                    "material": 0,
                    "mode": 4,
                }],
            })
            nd["mesh"] = m_idx

        if spec.children:
            ch_indices = []
            for ch in spec.children:
                ci, ct = _emit_node(ch, acc_pts, w_pos)
                ch_indices.append(ci)
                sub_tris += ct
            nd["children"] = ch_indices
        return node_idx, sub_tris

    root_indices = []
    for rspec in root_specs:
        pts_list: List[np.ndarray] = []
        r_idx, r_tris = _emit_node(rspec, pts_list, np.zeros(3, dtype=np.float32))
        root_indices.append(r_idx)
        all_pts = np.vstack(pts_list)
        stats.append((rspec.name, r_tris, all_pts.min(axis=0), all_pts.max(axis=0)))

    gltf_dict = {
        "asset": {"version": "2.0", "generator": generator_name},
        "scene": 0,
        "scenes": [{"name": scene_name, "nodes": root_indices}],
        "nodes": nodes,
        "meshes": meshes,
        "materials": materials_list,
        "textures": textures,
        "images": images,
        "samplers": samplers,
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

    assert_glb_100pct_pbr(out_path)
    return total_tris, total_len, stats
