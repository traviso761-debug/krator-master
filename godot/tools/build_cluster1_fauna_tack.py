#!/usr/bin/env python3
"""
godot/tools/build_cluster1_fauna_tack.py
Deterministic Idempotent 100%-PBR Rigged Fauna Tack Builder for Cluster 1B/1C.

Extends `godot/data/vehicles/fauna_rigged.glb` cleanly (preserving 100% of all 14 existing
rigged species, skeletons, inverseBindMatrices, sockets, animations, and existing `Slot_Tack_*`
meshes, and idempotently replacing its own outputs on re-run) with 3 new skinned cultural tack variants:

  1. `Slot_Tack_YuniGuild` on `bactrian-camel` (`bactrian-camel_Skeleton`):
     - Quilted Yuni Tiebele & eucalyptus-opal bazin two-hump saddle-cloth, crossed hardwood
       saddle arches between the humps, slung Locus riveted olive naphtha drums & Siphon
       `machine-wax` pannier crates, and a copper-and-porcelain Yuni Guild arc-lantern standard.

  2. `Slot_Tack_CompassBronze` on `mule_rigged` (`mule_rigged_Skeleton` — STRICT `0.00` IRON!):
     - Dedicated `CompassZeroIronTackPBR` material sampling ONLY `metal.bronze.cast`,
       `metal.copper.mantra`, `stone.nephrite`, `ceramic.celadon.crackle`, `bark.cork`,
       `straw.plaited` (`fluxgrass`), and dielectric `rock.magnetite` (`0.00` ferrous iron/steel!).
     - Plaited `fluxgrass` & cork-oak non-magnetic saddle pad, cast tin-bronze arches inlaid with
       green nephrite jade cabochons & celadon porcelain insulator rings, twin cushioned lodestone
       & copper-tube survey panniers, and a cast tin-bronze trail chime bell.

  3. `Slot_Tack_QiblaiTithe` on `pack-glyptodont` (`pack-glyptodont_Skeleton`):
     - Monastic maroon & saffron-gold Qiblai kora brocade carapace caparison, stepped Tibetan
       whitewash-and-gilt tithe shrine-cradle atop the dome, gilt 8-spoked Tocharian Sound-Grid
       Decree prayer-wheel cylinder, and twin sealed gilt-copper Ālph honey-milk tithe urns.
"""

from __future__ import annotations

import io
import json
import math
import os
import struct
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw

REPO_ROOT = Path(__file__).resolve().parents[2]
FAUNA_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "fauna_rigged.glb"
MAT_ROOT = REPO_ROOT / "core" / "materials"

TAU = 2.0 * math.pi
CLUSTER1_TACK_NAMES = {"Slot_Tack_YuniGuild", "Slot_Tack_CompassBronze", "Slot_Tack_QiblaiTithe"}
CLUSTER1_MAT_NAMES = {"Cluster1YuniQiblaiTackPBR", "CompassZeroIronTackPBR"}

CT_DTYPE = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
TYPE_NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


# ==============================================================================
# 1. MATH, SKINNED GEOMETRY KERNEL & LENGYEL VEC4 TANGENTS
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


def _basis_from_y(d: np.ndarray) -> np.ndarray:
    y_ax = d.astype(np.float64)
    y_ax /= max(float(np.linalg.norm(y_ax)), 1e-8)
    up = np.array([0.0, 0.0, 1.0]) if abs(y_ax[1]) > 0.92 else np.array([0.0, 1.0, 0.0])
    x_ax = np.cross(up, y_ax)
    x_ax /= max(float(np.linalg.norm(x_ax)), 1e-8)
    z_ax = np.cross(x_ax, y_ax)
    return np.column_stack([x_ax, y_ax, z_ax]).astype(np.float32)


def _lengyel_tangents(pos: np.ndarray, nrm: np.ndarray, uv: np.ndarray, idx: np.ndarray) -> np.ndarray:
    tan1 = np.zeros_like(pos, dtype=np.float64)
    tan2 = np.zeros_like(pos, dtype=np.float64)
    tris = idx.reshape(-1, 3)
    i0, i1, i2 = tris[:, 0], tris[:, 1], tris[:, 2]
    e1 = pos[i1].astype(np.float64) - pos[i0].astype(np.float64)
    e2 = pos[i2].astype(np.float64) - pos[i0].astype(np.float64)
    duv1 = uv[i1].astype(np.float64) - uv[i0].astype(np.float64)
    duv2 = uv[i2].astype(np.float64) - uv[i0].astype(np.float64)
    denom = duv1[:, 0] * duv2[:, 1] - duv2[:, 0] * duv1[:, 1]
    valid = np.abs(denom) > 1e-8
    r = np.where(valid, 1.0 / np.where(valid, denom, 1.0), 0.0)[:, None]
    sdir = (duv2[:, 1:2] * e1 - duv1[:, 1:2] * e2) * r
    tdir = (duv1[:, 0:1] * e2 - duv2[:, 0:1] * e1) * r
    for ii in (i0, i1, i2):
        np.add.at(tan1, ii, sdir)
        np.add.at(tan2, ii, tdir)
    n64 = nrm.astype(np.float64)
    t_ortho = tan1 - n64 * np.einsum("ij,ij->i", n64, tan1)[:, None]
    t_len = np.linalg.norm(t_ortho, axis=-1)
    fb = np.cross(n64, np.where(np.abs(n64[:, 1:2]) < 0.9, [0.0, 1.0, 0.0], [1.0, 0.0, 0.0]))
    fb /= np.maximum(np.linalg.norm(fb, axis=-1, keepdims=True), 1e-8)
    t_unit = np.where((t_len > 1e-5)[:, None], t_ortho / np.maximum(t_len, 1e-5)[:, None], fb)
    handed = np.where(np.einsum("ij,ij->i", np.cross(n64, t_unit), tan2) < 0.0, -1.0, 1.0)
    out = np.column_stack([t_unit, handed]).astype(np.float32)
    assert np.all(np.isfinite(out)), "NaN in fauna tack tangents!"
    return out


class SkinnedTackBuilder:
    """Builds a 4-bone skinned glTF mesh mapped onto a 2x4 or 3x3 PBR tile atlas."""

    def __init__(self, tile_uvs: Dict[str, Tuple[float, float, float, float]], spine_z_stops: Tuple[float, float, float]) -> None:
        self.tile_uvs = tile_uvs
        # Spine weight blending along Z across joint 0 (Pelvis), joint 1 (Spine), joint 2 (Chest), joint 3 (Neck1)
        self.z_pelvis, self.z_spine, self.z_chest = spine_z_stops
        self._pos: List[np.ndarray] = []
        self._nrm: List[np.ndarray] = []
        self._uv: List[np.ndarray] = []
        self._idx: List[np.ndarray] = []
        self._vc = 0

    def _map_uv(self, tile: str, uv01: np.ndarray) -> np.ndarray:
        u0, v0, u1, v1 = self.tile_uvs[tile]
        pad_u = (u1 - u0) * 0.04
        pad_v = (v1 - v0) * 0.04
        au0, au1 = u0 + pad_u, u1 - pad_u
        av0, av1 = v0 + pad_v, v1 - pad_v
        u = au0 + np.clip(uv01[:, 0], 0.0, 1.0) * (au1 - au0)
        v = av0 + np.clip(uv01[:, 1], 0.0, 1.0) * (av1 - av0)
        return np.column_stack([u, v]).astype(np.float32)

    def add_raw(
        self, tile: str, pos: np.ndarray, nrm: np.ndarray, uv01: np.ndarray, idx: np.ndarray,
        rot: Optional[np.ndarray] = None, offset: Optional[Tuple[float, float, float]] = None,
    ) -> None:
        p = pos.astype(np.float32, copy=True)
        n = nrm.astype(np.float32, copy=True)
        if rot is not None:
            p = p @ rot.T
            n = n @ rot.T
        if offset is not None:
            p = p + np.asarray(offset, dtype=np.float32)
        nl = np.linalg.norm(n, axis=-1, keepdims=True)
        n = np.where(nl > 1e-8, n / np.maximum(nl, 1e-8), np.array([0.0, 1.0, 0.0], np.float32))
        tris = idx.reshape(-1, 3).astype(np.uint32, copy=True)
        v0, v1, v2 = p[tris[:, 0]], p[tris[:, 1]], p[tris[:, 2]]
        fn = np.cross(v1 - v0, v2 - v0)
        avg_n = n[tris[:, 0]] + n[tris[:, 1]] + n[tris[:, 2]]
        flip = np.einsum("ij,ij->i", fn, avg_n) < 0.0
        if np.any(flip):
            tris[flip, 1], tris[flip, 2] = tris[flip, 2].copy(), tris[flip, 1].copy()

        self._pos.append(p)
        self._nrm.append(n)
        self._uv.append(self._map_uv(tile, uv01))
        self._idx.append(tris.reshape(-1) + self._vc)
        self._vc += len(p)

    def add_box(
        self, tile: str, size: Tuple[float, float, float],
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), rot: Optional[np.ndarray] = None,
    ) -> None:
        hx, hy, hz = 0.5 * size[0], 0.5 * size[1], 0.5 * size[2]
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
        self.add_raw(tile, pos, nrm, uv, idx, rot=rot, offset=center)

    def add_lathe(
        self, tile: str, profile_ra: List[Tuple[float, float]], n_seg: int = 14, axis: str = "y",
        theta0: float = 0.0, theta1: float = TAU, rot: Optional[np.ndarray] = None,
        offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    ) -> None:
        prof = np.asarray(profile_ra, dtype=np.float32)
        ds = np.sqrt(np.diff(prof[:, 0]) ** 2 + np.diff(prof[:, 1]) ** 2)
        sc = np.concatenate([[0.0], np.cumsum(ds)])
        tot = max(float(sc[-1]), 1e-5)
        cols = n_seg + 1
        ang = theta0 + (theta1 - theta0) * (np.arange(cols, dtype=np.float32) / n_seg)
        ca, sa = np.cos(ang), np.sin(ang)
        u_vals = np.linspace(0.0, 1.0, cols, dtype=np.float32)
        for i in range(len(prof) - 1):
            r0, a0 = float(prof[i, 0]), float(prof[i, 1])
            r1, a1 = float(prof[i + 1, 0]), float(prof[i + 1, 1])
            if r0 < 1e-6 and r1 < 1e-6:
                continue
            sl = math.hypot(r1 - r0, a1 - a0)
            if sl < 1e-7:
                continue
            nr, na = (a1 - a0) / sl, -(r1 - r0) / sl

            def _ring(rv: float, av: float) -> Tuple[np.ndarray, np.ndarray]:
                if axis == "y":
                    return (np.column_stack([rv * sa, np.full(cols, av, np.float32), rv * ca]),
                            np.column_stack([nr * sa, np.full(cols, na, np.float32), nr * ca]))
                if axis == "x":
                    return (np.column_stack([np.full(cols, av, np.float32), rv * ca, rv * sa]),
                            np.column_stack([np.full(cols, na, np.float32), nr * ca, nr * sa]))
                return (np.column_stack([rv * ca, rv * sa, np.full(cols, av, np.float32)]),
                        np.column_stack([nr * ca, nr * sa, np.full(cols, na, np.float32)]))

            p0, n0 = _ring(r0, a0)
            p1, n1 = _ring(r1, a1)
            v0, v1 = float(sc[i] / tot), float(sc[i + 1] / tot)
            uv = np.vstack([np.column_stack([u_vals, np.full(cols, v0, np.float32)]),
                            np.column_stack([u_vals, np.full(cols, v1, np.float32)])])
            k = np.arange(cols - 1, dtype=np.uint32)
            tris = np.column_stack([k, k + 1, k + cols + 1, k, k + cols + 1, k + cols]).reshape(-1)
            self.add_raw(tile, np.vstack([p0, p1]), np.vstack([n0, n1]), uv, tris, rot=rot, offset=offset)

    def add_cylinder(
        self, tile: str, r_bot: float, r_top: float, h: float, n_seg: int = 12, axis: str = "y",
        center: Tuple[float, float, float] = (0.0, 0.0, 0.0), rot: Optional[np.ndarray] = None,
    ) -> None:
        prof = [(0.0, -0.5 * h), (r_bot, -0.5 * h), (r_top, +0.5 * h), (0.0, +0.5 * h)]
        self.add_lathe(tile, prof, n_seg=n_seg, axis=axis, rot=rot, offset=center)

    def add_tube(
        self, tile: str, p0: Tuple[float, float, float], p1: Tuple[float, float, float],
        r0: float, r1: Optional[float] = None, n_seg: int = 8,
    ) -> None:
        a, b = np.asarray(p0, np.float32), np.asarray(p1, np.float32)
        d = b - a
        ln = float(np.linalg.norm(d))
        if ln < 1e-5:
            return
        self.add_cylinder(tile, r0, r0 if r1 is None else r1, ln, n_seg=n_seg, center=tuple(0.5 * (a + b)), rot=_basis_from_y(d))

    def add_torus(
        self, tile: str, r_maj: float, r_min: float, n_maj: int = 14, n_min: int = 6,
        axis: str = "y", arc0: float = 0.0, arc1: float = TAU,
        offset: Tuple[float, float, float] = (0.0, 0.0, 0.0), rot: Optional[np.ndarray] = None,
    ) -> None:
        phi = np.linspace(0.0, TAU, n_min + 1, dtype=np.float32)
        prof = [(r_maj + r_min * float(math.cos(p)), r_min * float(math.sin(p))) for p in phi]
        self.add_lathe(tile, prof, n_seg=n_maj, axis=axis, theta0=arc0, theta1=arc1, rot=rot, offset=offset)

    def add_saddle_sheet(
        self, tile: str, z_range: Tuple[float, float], y_top_fn, half_w_fn, drop_h: float,
        thickness: float = 0.018, nz: int = 9, nu: int = 9,
    ) -> None:
        """Draped double-sided saddle blanket conforming smoothly over dorsal contour `y_top_fn(z)` & flanks `half_w_fn(z)`."""
        zs = np.linspace(z_range[0], z_range[1], nz, dtype=np.float32)
        us = np.linspace(-1.0, 1.0, nu, dtype=np.float32)
        for sign_layer, off_n in ((+1.0, +0.5 * thickness), (-1.0, -0.5 * thickness)):
            verts, nrms, uvs = [], [], []
            for iz, zv in enumerate(zs):
                yt = float(y_top_fn(float(zv)))
                hw = float(half_w_fn(float(zv)))
                for iu, uv_s in enumerate(us):
                    ang = uv_s * 0.48 * math.pi
                    px = (hw + off_n) * math.sin(ang)
                    py = yt - drop_h * (1.0 - math.cos(ang)) + off_n * math.cos(ang)
                    verts.append((px, py, float(zv)))
                    nrms.append((sign_layer * math.sin(ang), sign_layer * math.cos(ang), 0.0))
                    uvs.append(((iu / (nu - 1)), (iz / (nz - 1))))
            tris = []
            for iz in range(nz - 1):
                for iu in range(nu - 1):
                    a = iz * nu + iu
                    if sign_layer > 0:
                        tris.extend([a, a + 1, a + nu + 1, a, a + nu + 1, a + nu])
                    else:
                        tris.extend([a, a + nu + 1, a + 1, a, a + nu, a + nu + 1])
            self.add_raw(tile, np.asarray(verts, np.float32), np.asarray(nrms, np.float32), np.asarray(uvs, np.float32), np.asarray(tris, np.uint32))

    def compile_skinned(self) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
        pos = np.vstack(self._pos).astype(np.float32)
        nrm = np.vstack(self._nrm).astype(np.float32)
        uv = np.vstack(self._uv).astype(np.float32)
        idx = np.concatenate(self._idx).astype(np.uint16)
        tan = _lengyel_tangents(pos, nrm, uv, idx)

        # Smooth 2-bone dorsal skinning across Pelvis(0), Spine(1), Chest(2), Neck1(3)
        n_v = len(pos)
        jt = np.zeros((n_v, 4), dtype=np.uint8)
        wt = np.zeros((n_v, 4), dtype=np.float32)
        zp, zs, zc = self.z_pelvis, self.z_spine, self.z_chest
        for i in range(n_v):
            z = float(pos[i, 2])
            if z <= zp:
                jt[i, 0], wt[i, 0] = 0, 1.0
            elif z <= zs:
                u = (z - zp) / max(zs - zp, 1e-4)
                u = u * u * (3.0 - 2.0 * u)
                jt[i, 0], jt[i, 1] = 0, 1
                wt[i, 0], wt[i, 1] = 1.0 - u, u
            elif z <= zc:
                u = (z - zs) / max(zc - zs, 1e-4)
                u = u * u * (3.0 - 2.0 * u)
                jt[i, 1], jt[i, 2] = 1, 2
                wt[i, 0], wt[i, 1] = 1.0 - u, u
            else:
                u = min(1.0, (z - zc) / 0.35)
                u = u * u * (3.0 - 2.0 * u)
                jt[i, 0], jt[i, 1] = 2, 3
                wt[i, 0], wt[i, 1] = 1.0 - u, u
        # Quantize normalized uint8 weights summing strictly to 255
        w_u8 = np.round(wt * 255.0).astype(np.int32)
        diff = 255 - w_u8.sum(axis=1)
        w_u8[:, 0] = np.clip(w_u8[:, 0] + diff, 0, 255)
        return pos, nrm, tan, uv, jt, w_u8.astype(np.uint8), idx


# ==============================================================================
# 2. PBR ATLAS SYNTHESIZERS (HYDRATED FROM `core/materials/{library,patterns}/`)
# ==============================================================================

def _load_map_set(rel_id: str, size: int = 256) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    folder = (MAT_ROOT / rel_id) if rel_id.startswith("patterns/") else (MAT_ROOT / "library" / rel_id)
    assert folder.is_dir(), f"Missing material folder {folder}"

    def _one(stem: str, mode: str) -> np.ndarray:
        for ext in (".jpg", ".png", ".jpeg"):
            p = folder / f"{stem}{ext}"
            if p.is_file() and os.path.getsize(p) > 2048:
                with Image.open(p) as im:
                    return np.asarray(im.convert(mode).resize((size, size), Image.Resampling.LANCZOS), np.float32) / 255.0
        raise FileNotFoundError(f"Missing {stem} in {folder}")

    return _one("albedo", "RGB"), _one("normal", "RGB"), _one("roughness", "L")


def _encode_jpg(arr: np.ndarray, quality: int = 92) -> bytes:
    u8 = np.clip(np.round(arr * 255.0), 0.0, 255.0).astype(np.uint8)
    buf = io.BytesIO()
    Image.fromarray(u8, mode="RGB").save(buf, format="JPEG", quality=quality, subsampling=1, optimize=True)
    return buf.getvalue()


def _bake_2x4_atlas(
    specs: List[Tuple[str, str, Tuple[float, float, float], float, float, float]],
) -> Tuple[bytes, bytes, bytes, Dict[str, Tuple[float, float, float, float]]]:
    """Packs 8 PBR tiles (4 cols x 2 rows, 256x256 each -> 1024x512 JPEG Q92) from `core/materials/`."""
    tw = th = 256
    W, H = 4 * tw, 2 * th
    alb_a = np.zeros((H, W, 3), dtype=np.float32)
    nrm_a = np.zeros((H, W, 3), dtype=np.float32)
    orm_a = np.zeros((H, W, 3), dtype=np.float32)
    uv_dict: Dict[str, Tuple[float, float, float, float]] = {}

    for i, (tname, lib_id, tint, keep, r_bias, met_v) in enumerate(specs):
        col, row = i % 4, i // 4
        la, ln, lr = _load_map_set(lib_id, tw)
        lum = 0.2126 * la[..., 0] + 0.7152 * la[..., 1] + 0.0722 * la[..., 2]
        gr = np.clip(lum / max(float(lum.mean()), 0.08), 0.45, 1.60)[..., None]
        ta = np.clip(keep * la + (1.0 - keep) * (np.asarray(tint, np.float32)[None, None, :] * gr), 0.02, 0.98)
        tr = np.clip(lr + r_bias, 0.12, 0.95)
        ao = np.clip(0.96 - 0.22 * np.maximum(0.0, 1.0 - gr[..., 0]), 0.55, 1.0)
        tm = np.full((th, tw), float(met_v), dtype=np.float32)

        x0, y0 = col * tw, row * th
        alb_a[y0:y0 + th, x0:x0 + tw] = ta
        nrm_a[y0:y0 + th, x0:x0 + tw] = ln
        orm_a[y0:y0 + th, x0:x0 + tw] = np.stack([ao, tr, tm], axis=-1)
        uv_dict[tname] = (x0 / W, y0 / H, (x0 + tw) / W, (y0 + th) / H)

    return _encode_jpg(alb_a, 92), _encode_jpg(nrm_a, 88), _encode_jpg(orm_a, 88), uv_dict


# ==============================================================================
# 3. THREE CULTURAL TACK ASSEMBLIES
# ==============================================================================

def build_yuni_guild_camel_tack(uv_map: Dict[str, Tuple[float, float, float, float]]):
    """`Slot_Tack_YuniGuild` on `bactrian-camel`: inter-hump Tiebele/bazin saddle, naphtha & wax panniers, arc-lamp standard."""
    b = SkinnedTackBuilder(uv_map, spine_z_stops=(-0.48, -0.02, +0.44))
    # Saddle blanket contoured into inter-hump valley (`z = -0.52..+0.54`, humps at -0.30 & +0.45)
    b.add_saddle_sheet(
        "yuni_tiebele", (-0.52, +0.54),
        y_top_fn=lambda z: 1.67 + 0.09 * math.exp(-((z + 0.30) / 0.16) ** 2) + 0.08 * math.exp(-((z - 0.44) / 0.16) ** 2),
        half_w_fn=lambda z: 0.39 - 0.03 * abs(z),
        drop_h=0.46, nz=11, nu=9,
    )
    # Eucalyptus-opal bazin valance border + chest breast-band
    for sx in (-1.0, 1.0):
        b.add_box("yuni_bazin", (0.025, 0.14, 0.96), center=(sx * 0.40, 1.24, 0.02), rot=_rot_z(-sx * 0.12))
        b.add_tube("hemp_cord", (sx * 0.36, 1.32, 0.46), (0.0, 1.18, 0.74), 0.024, n_seg=7)
    # Crossed hardwood *hawiya*-style saddle arches seated in inter-hump valley (`z = -0.10` & `z = +0.18`)
    for za in (-0.10, +0.18):
        for sx in (-1.0, 1.0):
            b.add_tube("hardwood", (sx * 0.38, 1.38, za), (-sx * 0.08, 1.88, za), 0.028, 0.022, n_seg=8)
    for sx in (-0.36, +0.36):
        b.add_tube("hardwood", (sx, 1.44, -0.44), (sx, 1.44, +0.46), 0.026, n_seg=8)
    # Left (-X): Twin riveted Locus olive naphtha drums; Right (+X): Slatted Siphon `machine-wax` ingot crate!
    for dz in (-0.18, +0.20):
        b.add_cylinder("olive_drum", 0.145, 0.145, 0.36, n_seg=14, center=(-0.48, 1.34, dz), rot=_rot_z(0.18))
        b.add_torus("gilt_brass", 0.148, 0.011, n_maj=14, n_min=5, offset=(-0.48, 1.38, dz), rot=_rot_z(0.18))
    b.add_box("hardwood", (0.24, 0.28, 0.62), center=(+0.48, 1.34, 0.02), rot=_rot_z(-0.16))
    for wz in (-0.18, 0.02, +0.22):
        b.add_box("machine_wax", (0.18, 0.09, 0.15), center=(+0.50, 1.48, wz), rot=_rot_z(-0.16))
    # Copper & white-porcelain Yuni Guild caravan arc-lantern mast rising behind front arch
    b.add_tube("copper_gilt", (0.18, 1.52, +0.18), (0.22, 2.08, +0.20), 0.018, 0.014, n_seg=8)
    b.add_cylinder("porcelain_cyan", 0.055, 0.045, 0.14, n_seg=10, center=(0.22, 2.12, +0.20))
    b.add_torus("gilt_brass", 0.062, 0.009, n_maj=10, n_min=4, offset=(0.22, 2.18, +0.20))
    return b.compile_skinned()


def build_compass_bronze_mule_tack(uv_map: Dict[str, Tuple[float, float, float, float]]):
    """`Slot_Tack_CompassBronze` on `mule_rigged`: STRICT 0.00 FERROUS IRON/STEEL!"""
    b = SkinnedTackBuilder(uv_map, spine_z_stops=(-0.46, -0.04, +0.36))
    # Plaited golden `fluxgrass` & cork-oak non-magnetic saddle blanket (`z = -0.44..+0.34`, spine `y ~ 1.41`)
    b.add_saddle_sheet(
        "ch_fluxgrass", (-0.44, +0.34),
        y_top_fn=lambda z: 1.425 + 0.02 * (z + 0.05) ** 2,
        half_w_fn=lambda z: 0.255 - 0.02 * abs(z),
        drop_h=0.34, nz=9, nu=9,
    )
    # Cast tin-bronze fore & aft saddle arches (`z = -0.30` & `z = +0.22`) inlaid w/ green nephrite jade cabochons!
    for za in (-0.30, +0.22):
        b.add_torus("ch_tin_bronze", 0.24, 0.022, n_maj=14, n_min=6, axis="z", arc0=0.05 * math.pi, arc1=0.95 * math.pi, offset=(0.0, 1.34, za))
        b.add_cylinder("ch_nephrite", 0.036, 0.030, 0.022, n_seg=10, axis="z", center=(0.0, 1.58, za))
    # Cork-oak side bars + braided fluxgrass breast-band & girth
    for sx in (-1.0, 1.0):
        b.add_box("ch_cork_oak", (0.035, 0.055, 0.68), center=(sx * 0.23, 1.38, -0.04))
        b.add_tube("ch_fluxgrass", (sx * 0.24, 1.24, 0.28), (0.0, 1.14, 0.54), 0.020, n_seg=7)
        # Twin cushioned `fluxgrass` & cork-oak pannier baskets holding dielectric lodestone cores & copper survey tubes!
        px = sx * 0.33
        b.add_cylinder("ch_fluxgrass", 0.125, 0.145, 0.30, n_seg=14, center=(px, 1.16, -0.06), rot=_rot_z(-sx * 0.15))
        b.add_torus("ch_cork_oak", 0.145, 0.020, n_maj=14, n_min=5, offset=(px, 1.30, -0.06), rot=_rot_z(-sx * 0.15))
        b.add_cylinder("ch_lodestone", 0.078, 0.068, 0.12, n_seg=10, center=(px, 1.33, -0.09), rot=_rot_z(-sx * 0.15))
        b.add_cylinder("ch_celadon", 0.032, 0.032, 0.38, n_seg=10, axis="z", center=(px, 1.36, -0.04))
        b.add_cylinder("ch_copper", 0.028, 0.028, 0.44, n_seg=10, axis="z", center=(px * 0.92, 1.42, -0.04))
    # Non-sparking cast tin-bronze trail bell suspended on +Z arch
    b.add_lathe("ch_tin_bronze", [(0.0, 1.54), (0.035, 1.50), (0.052, 1.44), (0.0, 1.44)], n_seg=10, offset=(0.14, 0.0, 0.25))
    return b.compile_skinned()


def build_qiblai_tithe_glyptodont_tack(uv_map: Dict[str, Tuple[float, float, float, float]]):
    """`Slot_Tack_QiblaiTithe` on `pack-glyptodont`: maroon/gilt carapace caparison, Sound-Grid prayer wheel & honey-milk urns."""
    b = SkinnedTackBuilder(uv_map, spine_z_stops=(-0.54, -0.04, +0.48))
    # Domed monastic maroon & saffron brocade carapace caparison (`z = -0.58..+0.48`, dome crown `y ~ 1.66`, `hw ~ 0.76`)
    b.add_saddle_sheet(
        "qiblai_brocade", (-0.58, +0.48),
        y_top_fn=lambda z: 1.665 - 0.34 * ((z + 0.10) ** 2),
        half_w_fn=lambda z: 0.76 - 0.18 * ((z + 0.08) ** 2),
        drop_h=0.52, nz=11, nu=11,
    )
    # Gilt-studded girth straps hugging carapace flanks
    for gz in (-0.34, +0.20):
        b.add_torus("hemp_cord", 0.77, 0.022, n_maj=18, n_min=5, axis="z", arc0=-0.15 * math.pi, arc1=1.15 * math.pi, offset=(0.0, 1.12, gz))
    # Stepped Tibetan whitewash-and-maroon timber tithe shrine-cradle atop carapace (`y = 1.62..1.86`)
    b.add_box("hardwood", (1.06, 0.14, 0.82), center=(0.0, 1.69, -0.06))
    b.add_box("qiblai_maroon", (0.88, 0.14, 0.66), center=(0.0, 1.82, -0.06))
    # Central gilt 8-spoked Decree prayer-wheel cylinder + 4 pavilion posts + gilt eave crown (`y = 1.88..2.42`)
    b.add_cylinder("gilt_brass", 0.22, 0.22, 0.38, n_seg=18, center=(0.0, 2.08, -0.06))
    for sx_p in (-0.28, +0.28):
        for sz_p in (-0.28, +0.16):
            b.add_cylinder("qiblai_maroon", 0.028, 0.025, 0.44, n_seg=8, center=(sx_p, 2.08, sz_p))
    b.add_lathe("gilt_brass", [(0.42, 2.28), (0.22, 2.39), (0.0, 2.44)], n_seg=4, rot=_rot_y(math.pi / 4.0), offset=(0.0, 0.0, -0.06))
    # Twin sealed gilt-copper & porcelain Ālph honey-milk tithe urns on left & right cradle decks (`x = ±0.46`)
    for sx_u in (-0.46, +0.46):
        b.add_lathe("copper_gilt", [
            (0.0, 1.75), (0.12, 1.76), (0.16, 1.90), (0.13, 2.04), (0.08, 2.10), (0.10, 2.14), (0.0, 2.15),
        ], n_seg=14, offset=(sx_u, 0.0, -0.06))
        b.add_torus("gilt_brass", 0.155, 0.012, n_maj=14, n_min=5, offset=(sx_u, 1.94, -0.06))
    return b.compile_skinned()


# ==============================================================================
# 4. IDEMPOTENT BINARY GLTF 2.0 PATCHER FOR `fauna_rigged.glb`
# ==============================================================================

def _read_glb(path: Path) -> Tuple[Dict[str, Any], bytes]:
    raw = path.read_bytes()
    magic, ver, _ = struct.unpack("<III", raw[:12])
    assert magic == 0x46546C67 and ver == 2, f"Bad GLB header in {path}"
    jlen, jtype = struct.unpack("<II", raw[12:20])
    assert jtype == 0x4E4F534A
    j = json.loads(raw[20:20 + jlen].decode("utf-8"))
    boff = 20 + jlen
    blen, btype = struct.unpack("<II", raw[boff:boff + 8])
    assert btype == 0x004E4942
    return j, raw[boff + 8:boff + 8 + blen]


def _extract_bv_bytes(j: Dict[str, Any], b: bytes, bv_i: int) -> bytes:
    bv = j["bufferViews"][bv_i]
    off = int(bv.get("byteOffset", 0))
    ln = int(bv["byteLength"])
    return b[off:off + ln]


def build_and_patch_cluster1_tack() -> None:
    print("=== Building Cluster 1B/1C Rigged Fauna Tack (`Slot_Tack_YuniGuild`, `Slot_Tack_CompassBronze`, `Slot_Tack_QiblaiTithe`) ===")
    src_j, src_b = _read_glb(FAUNA_GLB)

    # 1. Strip any previous Cluster 1 tack nodes/meshes/materials if re-running so rebuilds are 100% idempotent!
    keep_mat_old_to_new: Dict[int, int] = {}
    new_materials: List[Dict[str, Any]] = []
    used_tex_old: set[int] = set()
    for mi, mat in enumerate(src_j["materials"]):
        if mat.get("name") in CLUSTER1_MAT_NAMES:
            continue
        keep_mat_old_to_new[mi] = len(new_materials)
        new_materials.append(json.loads(json.dumps(mat)))
        pbr = mat.get("pbrMetallicRoughness", {})
        for tref in (pbr.get("baseColorTexture"), pbr.get("metallicRoughnessTexture"), mat.get("normalTexture"), mat.get("occlusionTexture")):
            if tref and "index" in tref:
                used_tex_old.add(int(tref["index"]))

    drop_node_ids = {ni for ni, nd in enumerate(src_j["nodes"]) if nd.get("name") in CLUSTER1_TACK_NAMES}
    drop_mesh_ids = {int(src_j["nodes"][ni]["mesh"]) for ni in drop_node_ids if "mesh" in src_j["nodes"][ni]}

    node_old_to_new: Dict[int, int] = {}
    new_nodes: List[Dict[str, Any]] = []
    for ni, nd in enumerate(src_j["nodes"]):
        if ni in drop_node_ids:
            continue
        node_old_to_new[ni] = len(new_nodes)
        new_nodes.append(json.loads(json.dumps(nd)))

    mesh_old_to_new: Dict[int, int] = {}
    new_meshes: List[Dict[str, Any]] = []
    for mi, m in enumerate(src_j["meshes"]):
        if mi in drop_mesh_ids:
            continue
        mesh_old_to_new[mi] = len(new_meshes)
        mc = json.loads(json.dumps(m))
        for pr in mc["primitives"]:
            pr["material"] = keep_mat_old_to_new[int(pr["material"])]
        new_meshes.append(mc)

    for nd in new_nodes:
        if "children" in nd:
            ch2 = [node_old_to_new[c] for c in nd["children"] if c not in drop_node_ids]
            if ch2:
                nd["children"] = ch2
            else:
                nd.pop("children", None)
        if "mesh" in nd:
            nd["mesh"] = mesh_old_to_new[int(nd["mesh"])]

    new_root_indices = [node_old_to_new[r] for r in src_j["scenes"][0]["nodes"] if r not in drop_node_ids]
    new_skins = json.loads(json.dumps(src_j["skins"]))
    for sk in new_skins:
        sk["joints"] = [node_old_to_new[j] for j in sk["joints"]]
        if "skeleton" in sk:
            sk["skeleton"] = node_old_to_new[int(sk["skeleton"])]

    new_anims = json.loads(json.dumps(src_j.get("animations", [])))
    for an in new_anims:
        for ch in an["channels"]:
            if "node" in ch["target"]:
                ch["target"]["node"] = node_old_to_new[int(ch["target"]["node"])]

    # Repack surviving bufferViews & accessors cleanly
    tex_old_to_new: Dict[int, int] = {}
    img_old_to_new: Dict[int, int] = {}
    new_textures: List[Dict[str, Any]] = []
    new_images: List[Dict[str, Any]] = []
    bv_old_to_new: Dict[int, int] = {}
    new_bvs: List[Dict[str, Any]] = []
    bin_chunks: List[bytes] = []
    byte_off = 0

    def _append_bv(raw: bytes, target: Optional[int] = None, stride: Optional[int] = None) -> int:
        nonlocal byte_off
        pad = (-byte_off) % 4
        if pad:
            bin_chunks.append(b"\x00" * pad)
            byte_off += pad
        e: Dict[str, Any] = {"buffer": 0, "byteOffset": byte_off, "byteLength": len(raw)}
        if target is not None:
            e["target"] = int(target)
        if stride is not None:
            e["byteStride"] = int(stride)
        idx = len(new_bvs)
        new_bvs.append(e)
        bin_chunks.append(raw)
        byte_off += len(raw)
        return idx

    def _copy_bv(old_bvi: int) -> int:
        if old_bvi in bv_old_to_new:
            return bv_old_to_new[old_bvi]
        obv = src_j["bufferViews"][old_bvi]
        nbvi = _append_bv(_extract_bv_bytes(src_j, src_b, old_bvi), obv.get("target"), obv.get("byteStride"))
        bv_old_to_new[old_bvi] = nbvi
        return nbvi

    for old_ti in sorted(used_tex_old):
        ot = src_j["textures"][old_ti]
        old_ii = int(ot["source"])
        if old_ii not in img_old_to_new:
            oi = src_j["images"][old_ii]
            ni_img = len(new_images)
            new_images.append({"name": oi.get("name", f"img_{ni_img}"), "bufferView": _copy_bv(int(oi["bufferView"])), "mimeType": oi.get("mimeType", "image/jpeg")})
            img_old_to_new[old_ii] = ni_img
        tex_old_to_new[old_ti] = len(new_textures)
        new_textures.append({"sampler": int(ot.get("sampler", 0)), "source": img_old_to_new[old_ii]})

    for mat in new_materials:
        pbr = mat.get("pbrMetallicRoughness", {})
        for tref in (pbr.get("baseColorTexture"), pbr.get("metallicRoughnessTexture"), mat.get("normalTexture"), mat.get("occlusionTexture")):
            if tref and "index" in tref:
                tref["index"] = tex_old_to_new[int(tref["index"])]

    acc_old_to_new: Dict[int, int] = {}
    new_accs: List[Dict[str, Any]] = []

    def _copy_acc(old_ai: int) -> int:
        if old_ai in acc_old_to_new:
            return acc_old_to_new[old_ai]
        oa = json.loads(json.dumps(src_j["accessors"][old_ai]))
        oa["bufferView"] = _copy_bv(int(oa["bufferView"]))
        nai = len(new_accs)
        new_accs.append(oa)
        acc_old_to_new[old_ai] = nai
        return nai

    for m in new_meshes:
        for pr in m["primitives"]:
            pr["attributes"] = {k: _copy_acc(int(v)) for k, v in pr["attributes"].items()}
            pr["indices"] = _copy_acc(int(pr["indices"]))
    for sk in new_skins:
        sk["inverseBindMatrices"] = _copy_acc(int(sk["inverseBindMatrices"]))
    for an in new_anims:
        for sp in an["samplers"]:
            sp["input"] = _copy_acc(int(sp["input"]))
            sp["output"] = _copy_acc(int(sp["output"]))

    def _add_new_acc(arr: np.ndarray, kind: str, target: Optional[int] = None, normalized: bool = False, minmax: bool = False) -> int:
        ac = np.ascontiguousarray(arr)
        ct = {np.dtype(np.float32): 5126, np.dtype(np.uint8): 5121, np.dtype(np.uint16): 5123, np.dtype(np.uint32): 5125}[ac.dtype]
        bvi = _append_bv(ac.tobytes(), target=target)
        e: Dict[str, Any] = {"bufferView": bvi, "componentType": ct, "count": int(len(ac)), "type": kind}
        if normalized:
            e["normalized"] = True
        if minmax and len(ac) > 0:
            fl = ac.reshape(len(ac), -1)
            e["min"] = [float(x) for x in fl.min(axis=0)]
            e["max"] = [float(x) for x in fl.max(axis=0)]
        nai = len(new_accs)
        new_accs.append(e)
        return nai

    def _register_pbr_mat(mname: str, alb_b: bytes, nrm_b: bytes, orm_b: bytes) -> int:
        tb = len(new_textures)
        for sfx, jb in (("albedo", alb_b), ("normal", nrm_b), ("orm", orm_b)):
            ii = len(new_images)
            new_images.append({"name": f"{mname}_{sfx}", "bufferView": _append_bv(jb, None), "mimeType": "image/jpeg"})
            new_textures.append({"sampler": 0, "source": ii})
        mi = len(new_materials)
        new_materials.append({
            "name": mname,
            "pbrMetallicRoughness": {
                "baseColorTexture": {"index": tb + 0},
                "metallicRoughnessTexture": {"index": tb + 2},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
            },
            "normalTexture": {"index": tb + 1, "scale": 1.0},
            "occlusionTexture": {"index": tb + 2},
            "doubleSided": False,
        })
        return mi

    # 2. Bake dedicated Cluster 1 PBR Atlases (General Yuni/Qiblai + Zero-Iron Compass Hills!)
    yq_alb, yq_nrm, yq_orm, yq_uv = _bake_2x4_atlas([
        ("yuni_tiebele",   "patterns/yuni/paintcol",              (0.96, 0.92, 0.84), 0.85,  0.02, 0.00),
        ("yuni_bazin",     "patterns/yuni/eucalyptus-opal-bazin", (0.24, 0.68, 0.64), 0.72,  0.00, 0.00),
        ("olive_drum",     "metal.iron.pitted",                   (0.24, 0.31, 0.23), 0.35,  0.02, 0.82),
        ("machine_wax",    "wax.machine",                         (0.90, 0.68, 0.24), 0.58, -0.08, 0.00),
        ("qiblai_brocade", "patterns/xanadu/two-horns-brocade",   (0.94, 0.84, 0.66), 0.84,  0.02, 0.12),
        ("qiblai_maroon",  "ceramic.terracotta",                  (0.48, 0.13, 0.15), 0.38,  0.06, 0.00),
        ("gilt_brass",     "metal.gold.sheet.beaten",             (0.92, 0.74, 0.26), 0.58, -0.08, 0.92),
        ("copper_gilt",    "metal.copper.mantra",                 (0.84, 0.45, 0.25), 0.52, -0.06, 0.90),
    ])
    # Map shared wood/cord/porcelain onto close warm/cool dielectric cells in yq_uv
    yq_uv["hardwood"] = yq_uv["qiblai_maroon"]
    yq_uv["hemp_cord"] = yq_uv["machine_wax"]
    yq_uv["porcelain_cyan"] = yq_uv["yuni_bazin"]
    mat_yq = _register_pbr_mat("Cluster1YuniQiblaiTackPBR", yq_alb, yq_nrm, yq_orm)

    # STRICT 0.00 FERROUS IRON/STEEL Compass Hills Tack Atlas!
    ch_alb, ch_nrm, ch_orm, ch_uv = _bake_2x4_atlas([
        ("ch_tin_bronze", "metal.bronze.cast",       (0.80, 0.56, 0.28), 0.52, -0.06, 0.90),
        ("ch_copper",     "metal.copper.mantra",     (0.84, 0.45, 0.25), 0.52, -0.06, 0.91),
        ("ch_nephrite",   "stone.nephrite",          (0.25, 0.56, 0.40), 0.62, -0.14, 0.00),
        ("ch_celadon",    "ceramic.celadon.crackle", (0.82, 0.90, 0.84), 0.68, -0.14, 0.00),
        ("ch_cork_oak",   "bark.cork",               (0.68, 0.50, 0.33), 0.65,  0.06, 0.00),
        ("ch_fluxgrass",  "straw.plaited",           (0.82, 0.72, 0.42), 0.60,  0.04, 0.00),
        ("ch_lodestone",  "rock.magnetite",          (0.22, 0.24, 0.27), 0.55, -0.04, 0.00),
        ("ch_porcelain",  "ceramic.mask.porcelain",  (0.95, 0.95, 0.92), 0.65, -0.16, 0.00),
    ])
    mat_ch = _register_pbr_mat("CompassZeroIronTackPBR", ch_alb, ch_nrm, ch_orm)

    # 3. Build & attach the 3 skinned `Slot_Tack_*` nodes to their respective species roots!
    tack_jobs = [
        ("bactrian-camel", "Slot_Tack_YuniGuild",     build_yuni_guild_camel_tack(yq_uv),       mat_yq),
        ("mule_rigged",    "Slot_Tack_CompassBronze", build_compass_bronze_mule_tack(ch_uv),    mat_ch),
        ("pack-glyptodont","Slot_Tack_QiblaiTithe",   build_qiblai_tithe_glyptodont_tack(yq_uv), mat_yq),
    ]

    for species_nm, tack_nm, mtuple, mat_i in tack_jobs:
        sp_root_i = next(ri for ri in new_root_indices if new_nodes[ri]["name"] == species_nm)
        sp_skin_i = next(i for i, sk in enumerate(new_skins) if sk["name"] == f"{species_nm}_Skeleton")
        P, N, T, UV, JT, WT, IDX = mtuple
        mi = len(new_meshes)
        new_meshes.append({
            "name": tack_nm,
            "primitives": [{
                "attributes": {
                    "POSITION":   _add_new_acc(P, "VEC3", 34962, minmax=True),
                    "NORMAL":     _add_new_acc(N, "VEC3", 34962),
                    "TANGENT":    _add_new_acc(T, "VEC4", 34962),
                    "TEXCOORD_0": _add_new_acc(UV, "VEC2", 34962),
                    "JOINTS_0":   _add_new_acc(JT, "VEC4", 34962),
                    "WEIGHTS_0":  _add_new_acc(WT, "VEC4", 34962, normalized=True),
                },
                "indices": _add_new_acc(IDX.reshape(-1), "SCALAR", 34963),
                "material": mat_i,
            }],
        })
        ni = len(new_nodes)
        new_nodes.append({
            "name": tack_nm,
            "mesh": mi,
            "skin": sp_skin_i,
            "extras": {"tack_slot": True, "species": species_nm, "zero_iron": (tack_nm == "Slot_Tack_CompassBronze")},
        })
        new_nodes[sp_root_i].setdefault("children", []).append(ni)
        tris = len(IDX) // 3
        print(f"  [OK] {species_nm:<18} <- {tack_nm:<25} | {tris:4d} tris | skin={new_skins[sp_skin_i]['name']} | mat={new_materials[mat_i]['name']}")

    # 4. Assemble & write binary GLB + run full PBR & node audit
    bin_blob = b"".join(bin_chunks)
    bin_blob += b"\x00" * ((-len(bin_blob)) % 4)
    out_j: Dict[str, Any] = {
        "asset": {"version": "2.0", "generator": "Krator build_cluster1_fauna_tack.py"},
        "scene": 0,
        "scenes": [{"name": "FaunaRigged", "nodes": new_root_indices}],
        "nodes": new_nodes,
        "meshes": new_meshes,
        "skins": new_skins,
        "animations": new_anims,
        "materials": new_materials,
        "textures": new_textures,
        "images": new_images,
        "samplers": src_j.get("samplers", [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]),
        "accessors": new_accs,
        "bufferViews": new_bvs,
        "buffers": [{"byteLength": len(bin_blob)}],
    }
    for m in out_j["meshes"]:
        for pr in m["primitives"]:
            attrs = pr["attributes"]
            assert "TEXCOORD_0" in attrs and "TANGENT" in attrs and "COLOR_0" not in attrs, f"Bad PBR attrs on {m['name']}"
            mat = out_j["materials"][pr["material"]]
            assert "baseColorTexture" in mat["pbrMetallicRoughness"] and "normalTexture" in mat and "metallicRoughnessTexture" in mat["pbrMetallicRoughness"]

    jb = json.dumps(out_j, separators=(",", ":"), allow_nan=False).encode("utf-8")
    jb += b" " * ((-len(jb)) % 4)
    total = 12 + 8 + len(jb) + 8 + len(bin_blob)
    raw_out = (
        struct.pack("<III", 0x46546C67, 2, total)
        + struct.pack("<II", len(jb), 0x4E4F534A) + jb
        + struct.pack("<II", len(bin_blob), 0x004E4942) + bin_blob
    )
    FAUNA_GLB.write_bytes(raw_out)
    print(f"[SUCCESS] Patched {FAUNA_GLB.relative_to(REPO_ROOT).as_posix()} ({total / (1024.0 * 1024.0):.2f} MiB, {len(new_root_indices)} species, {len(new_meshes)} meshes).")


if __name__ == "__main__":
    build_and_patch_cluster1_tack()
