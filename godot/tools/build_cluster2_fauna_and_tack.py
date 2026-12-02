#!/usr/bin/env python3
"""
godot/tools/build_cluster2_fauna_and_tack.py
Deterministic Idempotent 100%-PBR Builder for Wave W5 (Cluster 2 Rigged Fauna, Remeshes & Caravan Tack):

1. Builds `godot/data/vehicles/abyss_outlands_fauna_rigged.glb` (9 continuous-skinned 1K PBR species):
   - `abyss_riding_lizard`      (2.90 x 1.15 m, `Socket_Rider`, `Slot_Tack_GeomancerSurvey`, `Slot_Tack_TabistiLancer`, `Slot_Tack_AbyssNomad`)
   - `abyss_pack_lizard`        (3.40 x 1.05 m, `HitchSocket`, `Slot_Tack_SaltRiceBales`, `Slot_Tack_NaphthaDrums`)
   - `abyss_marsh_emu`          (1.95 m H, `Socket_Rider`, `Slot_Tack_TabistiScout`)
   - `outlands_pack_ostrich`    (2.25 m H, `Socket_Rider`, `Slot_Tack_SunriseSaffronPack`, `Slot_Tack_SunsetPurplePack`, `Slot_Tack_HowlRelaySaddle`, `couch_fold_legs` & `rise` clips; STRICTLY 0 golden feathers!)
   - `outlands_runnerbird`      (1.15 m L sacred Trickster roadrunner, 0 tack)
   - `outlands_goldbird_phoenix`(2.60 m wingspan taboo cliff-ledge golden bird, 0 tack)
   - `wild_desert_coyote`       (1.15 x 0.58 m, `walk`, `trot`, `howl_sit`, `stalk_crouch`, `bite_lunge`)
   - `abyss_flamingo`           (pink hyper-saline marsh bird, `idle_wade`, `walk`, `flap`)
   - `abyss_frilled_lizard`     (scarp ambient agamid lizard, `idle_alert`, `scurry`, `frill_display`)

2. Idempotently patches `godot/data/vehicles/fauna_rigged.glb` (preserving 100% of all 18 species, skeletons, clips, sockets & Cluster 1 tack):
   - High-detail remesh of `bactrian-camel_Mesh` (~12k tris: sculpted twin humps, shaggy winter throat/hump mane & foreleg breeches, articulated legs/neck, weighted to `bactrian-camel_Skeleton`) + `Slot_Tack_XanaduCaravan` (alongside `Slot_Tack_YuniGuild`).
   - `yak`: adds `Slot_Tack_XanaduSilkTea` + `Slot_Tack_TwoHorns` (alongside `Slot_Tack_Oidong`).
   - `pack-glyptodont`: adds `Slot_Tack_XanaduHeavyVault` (alongside `Slot_Tack_TwoHorns`, `Slot_Tack_Howdah`, `Slot_Tack_WildcatSalvage`, `Slot_Tack_QiblaiTithe`).
   - `water-buffalo`: adds `Slot_Tack_ReedLakeChakanaPack` (alongside `Slot_Tack_Dairy`, `Slot_Tack_Plough`).

3. Idempotently patches `godot/data/vehicles/frontier_endemic_fauna_rigged.glb` (preserving 100% of all 14 species, skeletons, clips & sockets):
   - High-detail remesh of `strongbow_basalt_mule_Mesh` (~10.5k tris: sculpted muscular pass-mule w/ laced alkali leather hoof-boots, weighted to `strongbow_basalt_mule_Skeleton`) + `Slot_Tack_LavaTubePack` (< 1.35 m Choke-Gauge safe + cantilevered forward shutter-lantern + porcelain/opal coffers) + `Slot_Tack_TwoHornsSupply`.
"""

from __future__ import annotations

import io
import json
import math
import os
import struct
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Tuple

import numpy as np
from PIL import Image, ImageDraw

REPO_ROOT = Path(__file__).resolve().parents[2]
MAT_LIB_DIR = REPO_ROOT / "core" / "materials" / "library"
MAT_PAT_DIR = REPO_ROOT / "core" / "materials" / "patterns"

ABYSS_OUTLANDS_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "abyss_outlands_fauna_rigged.glb"
FAUNA_CORE_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "fauna_rigged.glb"
FAUNA_FRONTIER_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "frontier_endemic_fauna_rigged.glb"

TAU = 2.0 * math.pi

CLUSTER2_CORE_TACK_NAMES = {
    "Slot_Tack_XanaduCaravan",
    "Slot_Tack_XanaduSilkTea",
    "Slot_Tack_TwoHorns_Yak_TMP",  # unused alias guard
    "Slot_Tack_XanaduHeavyVault",
    "Slot_Tack_ReedLakeChakanaPack",
}
CLUSTER2_FRONTIER_TACK_NAMES = {
    "Slot_Tack_LavaTubePack",
    "Slot_Tack_TwoHornsSupply",
}
CLUSTER2_MAT_NAMES = {
    "AbyssOutlandsFaunaPBR",
    "Cluster2CaravanRemeshPBR",
    "Cluster2FrontierMulePBR",
}

CT_DTYPE = {
    5120: np.int8,
    5121: np.uint8,
    5122: np.int16,
    5123: np.uint16,
    5125: np.uint32,
    5126: np.float32,
}
TYPE_NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


# ==============================================================================
# 1. SHARED MATH, QUATERNIONS, SPLINES & LENGYEL VEC4 TANGENTS
# ==============================================================================

def normalize(v) -> np.ndarray:
    arr = np.asarray(v, dtype=np.float64)
    n = float(np.linalg.norm(arr))
    return arr / n if n > 1e-12 else arr


def rot_x(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[1.0, 0.0, 0.0], [0.0, c, -s], [0.0, s, c]], dtype=np.float64)


def rot_y(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0.0, s], [0.0, 1.0, 0.0], [-s, 0.0, c]], dtype=np.float64)


def rot_z(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]], dtype=np.float64)


def smoothstep(edge0: float, edge1: float, x):
    t = np.clip((x - edge0) / max(edge1 - edge0, 1e-9), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def mat_quat(m: np.ndarray) -> np.ndarray:
    t = float(np.trace(m))
    if t > 0.0:
        s = math.sqrt(t + 1.0) * 2.0
        q = np.array([(m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s, 0.25 * s])
    else:
        i = int(np.argmax(np.diag(m)))
        if i == 0:
            s = math.sqrt(max(1e-12, 1.0 + m[0, 0] - m[1, 1] - m[2, 2])) * 2.0
            q = np.array([0.25 * s, (m[0, 1] + m[1, 0]) / s, (m[0, 2] + m[2, 0]) / s, (m[2, 1] - m[1, 2]) / s])
        elif i == 1:
            s = math.sqrt(max(1e-12, 1.0 + m[1, 1] - m[0, 0] - m[2, 2])) * 2.0
            q = np.array([(m[0, 1] + m[1, 0]) / s, 0.25 * s, (m[1, 2] + m[2, 1]) / s, (m[0, 2] - m[2, 0]) / s])
        else:
            s = math.sqrt(max(1e-12, 1.0 + m[2, 2] - m[0, 0] - m[1, 1])) * 2.0
            q = np.array([(m[0, 2] + m[2, 0]) / s, (m[1, 2] + m[2, 1]) / s, 0.25 * s, (m[1, 0] - m[0, 1]) / s])
    return q / max(1e-12, float(np.linalg.norm(q)))


def catmull_rom(pts, n_samples: int) -> np.ndarray:
    pts = np.asarray(pts, dtype=np.float64)
    m = len(pts) - 1
    ts = np.linspace(0.0, float(m), n_samples)
    out = np.zeros((n_samples, pts.shape[1]), dtype=np.float64)
    for idx, f in enumerate(ts):
        k = min(m - 1, max(0, int(math.floor(f))))
        u = f - k
        p0, p1, p2, p3 = pts[max(0, k - 1)], pts[k], pts[k + 1], pts[min(m, k + 2)]
        u2, u3 = u * u, u * u * u
        out[idx] = 0.5 * (
            2.0 * p1 + (-p0 + p2) * u
            + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2
            + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3
        )
    return out


def chain_w(t: float, bones: List[str]) -> Dict[str, float]:
    n = len(bones)
    if n == 1:
        return {bones[0]: 1.0}
    pos = float(np.clip(t, 0.0, 1.0)) * (n - 1)
    k = min(n - 2, int(math.floor(pos)))
    u = float(smoothstep(0.0, 1.0, pos - k))
    return {bones[k]: 1.0 - u, bones[k + 1]: u}


def compute_lengyel_tangents(P: np.ndarray, N: np.ndarray, UV: np.ndarray, TRI: np.ndarray) -> np.ndarray:
    tan1 = np.zeros_like(P, dtype=np.float64)
    tan2 = np.zeros_like(P, dtype=np.float64)
    tris = TRI.reshape(-1, 3)
    i0, i1, i2 = tris[:, 0], tris[:, 1], tris[:, 2]
    e1 = P[i1].astype(np.float64) - P[i0].astype(np.float64)
    e2 = P[i2].astype(np.float64) - P[i0].astype(np.float64)
    duv1 = UV[i1].astype(np.float64) - UV[i0].astype(np.float64)
    duv2 = UV[i2].astype(np.float64) - UV[i0].astype(np.float64)
    denom = duv1[:, 0] * duv2[:, 1] - duv2[:, 0] * duv1[:, 1]
    valid = np.abs(denom) > 1e-8
    r = np.where(valid, 1.0 / np.where(valid, denom, 1.0), 0.0)[:, None]
    sdir = (duv2[:, 1:2] * e1 - duv1[:, 1:2] * e2) * r
    tdir = (duv1[:, 0:1] * e2 - duv2[:, 0:1] * e1) * r
    np.add.at(tan1, i0, sdir); np.add.at(tan1, i1, sdir); np.add.at(tan1, i2, sdir)
    np.add.at(tan2, i0, tdir); np.add.at(tan2, i1, tdir); np.add.at(tan2, i2, tdir)
    n64 = N.astype(np.float64)
    t_ortho = tan1 - n64 * np.einsum("ij,ij->i", n64, tan1)[:, None]
    t_len = np.linalg.norm(t_ortho, axis=-1)
    fb_ref = np.where(np.abs(n64[:, 1:2]) < 0.9, [0.0, 1.0, 0.0], [1.0, 0.0, 0.0])
    fallback = np.cross(n64, fb_ref)
    fallback /= np.maximum(np.linalg.norm(fallback, axis=-1, keepdims=True), 1e-8)
    t_unit = np.where((t_len > 1e-5)[:, None], t_ortho / np.maximum(t_len, 1e-5)[:, None], fallback)
    handed = np.where(np.einsum("ij,ij->i", np.cross(n64, t_unit), tan2) < 0.0, -1.0, 1.0)
    T = np.column_stack([t_unit, handed]).astype(np.float32)
    assert np.all(np.isfinite(T)), "Non-finite Lengyel tangent!"
    return T


# ==============================================================================
# 2. CONTINUOUS SKINNED MESH KERNEL (`Cluster2SkinnedBuilder`)
# ==============================================================================

class Cluster2SkinnedBuilder:
    """High-detail multi-bone skinned glTF mesh builder mapped onto a 1024x1024 4x4 PBR tile atlas."""

    def __init__(self, bone_names: List[str], tile_map: Dict[str, Tuple[float, float, float, float]]):
        self.bidx = {nm: i for i, nm in enumerate(bone_names)}
        self.tile_map = tile_map
        self.pos: List[np.ndarray] = []
        self.nrm: List[np.ndarray] = []
        self.uv: List[np.ndarray] = []
        self.jt: List[np.ndarray] = []
        self.wt: List[np.ndarray] = []
        self.tri: List[np.ndarray] = []
        self.v_count = 0

    def map_uv(self, tile: str, u, v, sub_v: Tuple[float, float] = (0.0, 1.0)) -> np.ndarray:
        u0, v0, u1, v1 = self.tile_map[tile]
        pu, pv = 0.008, 0.008
        au0, au1 = u0 + pu, u1 - pu
        av0, av1 = v0 + pv, v1 - pv
        sv0 = av0 + (av1 - av0) * sub_v[0]
        sv1 = av0 + (av1 - av0) * sub_v[1]
        uu = au0 + np.clip(u, 0.0, 1.0) * (au1 - au0)
        vv = sv0 + np.clip(v, 0.0, 1.0) * (sv1 - sv0)
        return np.stack([uu, vv], axis=-1)

    def _pack_w(self, wspec) -> Tuple[np.ndarray, np.ndarray]:
        wdict = {wspec: 1.0} if isinstance(wspec, str) else wspec
        items: List[Tuple[int, float]] = []
        acc_by_i: Dict[int, float] = {}
        for k, v in wdict.items():
            fv = float(v)
            if fv > 1e-5:
                bi = self.bidx[k]
                acc_by_i[bi] = acc_by_i.get(bi, 0.0) + fv
        items = sorted(acc_by_i.items(), key=lambda x: -x[1])[:4]
        if not items:
            items = [(0, 1.0)]
        tot = sum(w for _, w in items)
        ws = [w / tot for _, w in items]
        while len(items) < 4:
            items.append((0, 0.0))
            ws.append(0.0)
        j4 = np.array([bi for bi, _ in items], dtype=np.uint8)
        q4 = np.round(np.array(ws) * 255.0).astype(np.int32)
        q4[0] = int(np.clip(q4[0] + (255 - int(q4.sum())), 0, 255))
        return j4, q4.astype(np.uint8)

    def add_grid(self, P: np.ndarray, UV: np.ndarray, weights_grid, closed_u: bool = False, flip: bool = False) -> None:
        nr, nc, _ = P.shape
        base = self.v_count
        self.v_count += nr * nc
        dP_dr = np.zeros_like(P)
        dP_dc = np.zeros_like(P)
        dP_dr[1:-1] = P[2:] - P[:-2]
        dP_dr[0] = P[1] - P[0]
        dP_dr[-1] = P[-1] - P[-2]
        if closed_u:
            ring = P[:, :-1, :]
            d_ring = np.roll(ring, -1, axis=1) - np.roll(ring, 1, axis=1)
            dP_dc[:, :-1, :] = d_ring
            dP_dc[:, -1, :] = d_ring[:, 0, :]
            dP_dr[:, -1, :] = dP_dr[:, 0, :]
        else:
            dP_dc[:, 1:-1] = P[:, 2:] - P[:, :-2]
            dP_dc[:, 0] = P[:, 1] - P[:, 0]
            dP_dc[:, -1] = P[:, -1] - P[:, -2]

        N = np.cross(dP_dc, dP_dr)
        if flip:
            N = -N
        nlen = np.linalg.norm(N, axis=-1, keepdims=True)
        pole_mask = nlen[..., 0] < 1e-9
        if np.any(pole_mask):
            for r in range(nr):
                if np.all(pole_mask[r]):
                    axis_dir = normalize(P[min(nr - 1, r + 1), 0] - P[max(0, r - 1), 0])
                    if float(np.linalg.norm(axis_dir)) < 1e-6:
                        axis_dir = np.array([0.0, 1.0, 0.0])
                    if r == 0:
                        axis_dir = -axis_dir
                    N[r, :] = axis_dir if not flip else -axis_dir
                elif np.any(pole_mask[r]):
                    N[r, pole_mask[r]] = np.array([0.0, 1.0, 0.0])
            nlen = np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-9)
        N = N / np.maximum(nlen, 1e-9)

        self.pos.append(P.reshape(-1, 3))
        self.nrm.append(N.reshape(-1, 3))
        self.uv.append(UV.reshape(-1, 2))

        j_arr = np.zeros((nr * nc, 4), dtype=np.uint8)
        w_arr = np.zeros((nr * nc, 4), dtype=np.uint8)
        if isinstance(weights_grid, (str, dict)):
            j4, w4 = self._pack_w(weights_grid)
            j_arr[:] = j4
            w_arr[:] = w4
        else:
            idx = 0
            for r in range(nr):
                for c in range(nc):
                    wspec = weights_grid[r][c] if isinstance(weights_grid[r], list) else weights_grid[r]
                    j_arr[idx], w_arr[idx] = self._pack_w(wspec)
                    idx += 1
        self.jt.append(j_arr)
        self.wt.append(w_arr)

        tris = []
        for r in range(nr - 1):
            for c in range(nc - 1):
                i00, i01 = base + r * nc + c, base + r * nc + (c + 1)
                i10, i11 = base + (r + 1) * nc + c, base + (r + 1) * nc + (c + 1)
                p00, p01, p10, p11 = P[r, c], P[r, c + 1], P[r + 1, c], P[r + 1, c + 1]
                if np.linalg.norm(np.cross(p01 - p00, p11 - p00)) > 1e-9:
                    tris.append((i00, i11, i01) if flip else (i00, i01, i11))
                if np.linalg.norm(np.cross(p11 - p00, p10 - p00)) > 1e-9:
                    tris.append((i00, i10, i11) if flip else (i00, i11, i10))
        if tris:
            self.tri.append(np.array(tris, dtype=np.uint32))

    def add_tube(
        self, centers, radii_xy, weight_fn, tile: str, sub_v=(0.0, 1.0), n_seg: int = 14,
        cap_start: bool = True, cap_end: bool = True, profile_fn=None, v_fn=None, up_hint=(0.0, 1.0, 0.0),
    ) -> None:
        centers = np.asarray(centers, dtype=np.float64)
        radii_xy = np.asarray(radii_xy, dtype=np.float64)
        if radii_xy.ndim == 1:
            radii_xy = np.stack([radii_xy, radii_xy], axis=-1)
        m = len(centers)
        tangents = np.zeros_like(centers)
        if m == 2:
            tangents[0] = tangents[1] = normalize(centers[1] - centers[0])
        else:
            tangents[1:-1] = centers[2:] - centers[:-2]
            tangents[0] = centers[1] - centers[0]
            tangents[-1] = centers[-1] - centers[-2]
            for i in range(m):
                tangents[i] = normalize(tangents[i])

        normals = np.zeros_like(centers)
        binormals = np.zeros_like(centers)
        up0 = normalize(up_hint)
        if abs(float(np.dot(tangents[0], up0))) > 0.94:
            up0 = np.array([0.0, 0.0, 1.0]) if abs(tangents[0][2]) < 0.8 else np.array([1.0, 0.0, 0.0])
        b0 = normalize(np.cross(up0, tangents[0]))
        n0 = normalize(np.cross(tangents[0], b0))
        normals[0], binormals[0] = n0, b0
        for i in range(1, m):
            tp, tc = tangents[i - 1], tangents[i]
            ax = np.cross(tp, tc)
            al = float(np.linalg.norm(ax))
            if al > 1e-7:
                ang = math.acos(float(np.clip(np.dot(tp, tc), -1.0, 1.0)))
                k = ax / al
                ca, sa = math.cos(ang), math.sin(ang)
                np_v = normals[i - 1]
                nc_v = np_v * ca + np.cross(k, np_v) * sa + k * np.dot(k, np_v) * (1.0 - ca)
            else:
                nc_v = normals[i - 1]
            if abs(tc[0]) < 1e-4 and abs(up_hint[0]) < 1e-4:
                b_sym = np.array([1.0 if b0[0] >= 0 else -1.0, 0.0, 0.0])
                nc_v = normalize(np.cross(tc, b_sym))
            normals[i] = normalize(nc_v)
            binormals[i] = normalize(np.cross(normals[i], tc))

        rows_c, rows_r, rows_n, rows_b, rows_u = [], [], [], [], []
        if cap_start:
            d0 = 0.36 * float(np.mean(radii_xy[0]))
            rows_c.append(centers[0] - tangents[0] * d0); rows_r.append(radii_xy[0] * 0.01)
            rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
            rows_c.append(centers[0] - tangents[0] * (0.42 * d0)); rows_r.append(radii_xy[0] * 0.72)
            rows_n.append(normals[0]); rows_b.append(binormals[0]); rows_u.append(0.0)
        for i in range(m):
            rows_c.append(centers[i]); rows_r.append(radii_xy[i])
            rows_n.append(normals[i]); rows_b.append(binormals[i])
            rows_u.append(i / max(1.0, float(m - 1)))
        if cap_end:
            d1 = 0.36 * float(np.mean(radii_xy[-1]))
            rows_c.append(centers[-1] + tangents[-1] * (0.42 * d1)); rows_r.append(radii_xy[-1] * 0.72)
            rows_n.append(normals[-1]); rows_b.append(binormals[-1]); rows_u.append(1.0)
            rows_c.append(centers[-1] + tangents[-1] * d1); rows_r.append(radii_xy[-1] * 0.01)
            rows_n.append(normals[-1]); rows_b.append(binormals[-1]); rows_u.append(1.0)

        nr, nc = len(rows_c), n_seg + 1
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        W_grid = []
        angs = np.linspace(0.0, TAU, nc); angs[-1] = 0.0
        for r in range(nr):
            s = rows_u[r]
            rx, ry = rows_r[r]
            ctr, nn, bb = rows_c[r], rows_n[r], rows_b[r]
            pt_fn_mode = False
            if isinstance(weight_fn, str):
                w_row = {weight_fn: 1.0}
            elif isinstance(weight_fn, dict):
                w_row = weight_fn
            else:
                try:
                    w_row = weight_fn(s)
                except TypeError:
                    pt_fn_mode = True
                    w_row = None
            row_w = []
            for c_i, a in enumerate(angs):
                dx, dy = rx * math.sin(a), ry * math.cos(a)
                if profile_fn is not None:
                    dx, dy = profile_fn(s, a, dx, dy)
                pt = ctr + bb * dx + nn * dy
                P[r, c_i] = pt
                vv = v_fn(s, a, pt) if v_fn is not None else s
                UV[r, c_i] = self.map_uv(tile, c_i / float(n_seg), vv, sub_v=sub_v)
                if pt_fn_mode:
                    row_w.append(weight_fn(pt))
                else:
                    row_w.append(w_row(a, pt) if callable(w_row) else w_row)
            W_grid.append(row_w)
        self.add_grid(P, UV, W_grid, closed_u=True, flip=True)

    def add_ellipsoid(
        self, center, radii, bone_w, tile: str, sub_v=(0.0, 1.0),
        n_lat: int = 8, n_lon: int = 12, rot3: Optional[np.ndarray] = None,
    ) -> None:
        ctr = np.asarray(center, dtype=np.float64)
        rx, ry, rz = radii
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        thetas = np.linspace(0.0, math.pi, n_lat + 1)
        phis = np.linspace(0.0, TAU, n_lon + 1); phis[-1] = 0.0
        P = np.zeros((n_lat + 1, n_lon + 1, 3), dtype=np.float64)
        UV = np.zeros((n_lat + 1, n_lon + 1, 2), dtype=np.float64)
        Wg = []
        for i, th in enumerate(thetas):
            st, ct = math.sin(th), math.cos(th)
            row_w = []
            for j, ph in enumerate(phis):
                pt = ctr + R @ np.array([rx * st * math.sin(ph), ry * ct, rz * st * math.cos(ph)])
                P[i, j] = pt
                UV[i, j] = self.map_uv(tile, j / float(n_lon), i / float(n_lat), sub_v=sub_v)
                row_w.append(bone_w(pt) if callable(bone_w) else bone_w)
            Wg.append(row_w)
        self.add_grid(P, UV, Wg, closed_u=True, flip=False)

    def add_box(
        self, center, half_xyz, bone_w, tile: str, sub_v=(0.0, 1.0),
        rot3: Optional[np.ndarray] = None, bevel: float = 0.12,
    ) -> None:
        ctr = np.asarray(center, dtype=np.float64)
        hx, hy, hz = half_xyz
        R = np.eye(3) if rot3 is None else np.asarray(rot3, dtype=np.float64)
        b = min(bevel, 0.42)
        c_pts = [
            (-1 + b, 1), (1 - b, 1), (1, 1 - b), (1, -1 + b),
            (1 - b, -1), (-1 + b, -1), (-1, -1 + b), (-1, 1 - b), (-1 + b, 1),
        ]
        rows_y = [(-1.0, 0.002), (-0.96, 0.90), (-1.0 + b * 0.7, 1.0), (1.0 - b * 0.7, 1.0), (0.96, 0.90), (1.0, 0.002)]
        P = np.zeros((len(rows_y), len(c_pts), 3), dtype=np.float64)
        UV = np.zeros((len(rows_y), len(c_pts), 2), dtype=np.float64)
        Wg = []
        for r_i, (yf, sf) in enumerate(rows_y):
            row_w = []
            for c_i, (xf, zf) in enumerate(c_pts):
                wp = ctr + R @ np.array([xf * hx * sf, yf * hy, zf * hz * sf])
                P[r_i, c_i] = wp
                UV[r_i, c_i] = self.map_uv(tile, c_i / float(len(c_pts) - 1), (yf + 1.0) * 0.5, sub_v=sub_v)
                row_w.append(bone_w(wp) if callable(bone_w) else bone_w)
            Wg.append(row_w)
        self.add_grid(P, UV, Wg, closed_u=True, flip=False)

    def add_lathe(
        self, center, axis_vec, profile_ra: List[Tuple[float, float]], bone_w,
        tile: str, sub_v=(0.0, 1.0), n_seg: int = 14, arc0: float = 0.0, arc1: float = TAU,
    ) -> None:
        ctr = np.asarray(center, dtype=np.float64)
        y_ax = normalize(axis_vec)
        ref = np.array([0.0, 0.0, 1.0]) if abs(y_ax[2]) < 0.9 else np.array([1.0, 0.0, 0.0])
        x_ax = normalize(np.cross(ref, y_ax))
        z_ax = normalize(np.cross(y_ax, x_ax))
        closed = abs((arc1 - arc0) - TAU) < 1e-4
        nc = n_seg + 1
        angs = np.linspace(arc0, arc1, nc)
        if closed:
            angs[-1] = arc0
        nr = len(profile_ra)
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        Wg = []
        for r_i, (rad, ax_h) in enumerate(profile_ra):
            vv = r_i / max(1.0, float(nr - 1))
            row_w = []
            for c_i, a in enumerate(angs):
                wp = ctr + y_ax * ax_h + (x_ax * math.sin(a) + z_ax * math.cos(a)) * rad
                P[r_i, c_i] = wp
                UV[r_i, c_i] = self.map_uv(tile, c_i / float(n_seg), vv, sub_v=sub_v)
                row_w.append(bone_w(wp) if callable(bone_w) else bone_w)
            Wg.append(row_w)
        self.add_grid(P, UV, Wg, closed_u=closed, flip=True)

    def add_torus(
        self, center, normal_axis, major_r: float, minor_r: float, bone_w,
        tile: str, sub_v=(0.0, 1.0), n_maj: int = 14, n_min: int = 6, arc0: float = 0.0, arc1: float = TAU,
    ) -> None:
        ctr = np.asarray(center, dtype=np.float64)
        n_ax = normalize(normal_axis)
        ref = np.array([0.0, 1.0, 0.0]) if abs(n_ax[1]) < 0.9 else np.array([1.0, 0.0, 0.0])
        u_ax = normalize(np.cross(ref, n_ax))
        v_ax = normalize(np.cross(n_ax, u_ax))
        closed = abs((arc1 - arc0) - TAU) < 1e-4
        nr, nc = n_maj + 1, n_min + 1
        P = np.zeros((nr, nc, 3), dtype=np.float64)
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        Wg = []
        a_maj = np.linspace(arc0, arc1, nr)
        if closed:
            a_maj[-1] = arc0
        a_min = np.linspace(0.0, TAU, nc); a_min[-1] = 0.0
        for i, th in enumerate(a_maj):
            radial = math.cos(th) * u_ax + math.sin(th) * v_ax
            rc = ctr + major_r * radial
            row_w = []
            for j, ph in enumerate(a_min):
                wp = rc + minor_r * (math.cos(ph) * radial + math.sin(ph) * n_ax)
                P[i, j] = wp
                UV[i, j] = self.map_uv(tile, j / float(n_min), i / float(n_maj), sub_v=sub_v)
                row_w.append(bone_w(wp) if callable(bone_w) else bone_w)
            Wg.append(row_w)
        self.add_grid(P, UV, Wg, closed_u=closed, flip=True)

    def add_saddle_blanket(
        self, z_range: Tuple[float, float], y_top_fn: Callable[[float], float],
        half_w_fn: Callable[[float], float], drop_h: float, bone_w,
        tile: str, sub_v=(0.02, 0.98), thickness: float = 0.018, nz: int = 11, nu: int = 11,
    ) -> None:
        zs = np.linspace(z_range[0], z_range[1], nz)
        us = np.linspace(-1.0, 1.0, nu)
        for is_inner in (False, True):
            off = -0.5 * thickness if is_inner else 0.5 * thickness
            P = np.zeros((nz, nu, 3), dtype=np.float64)
            UV = np.zeros((nz, nu, 2), dtype=np.float64)
            Wg = []
            for iz, zv in enumerate(zs):
                yt = float(y_top_fn(float(zv)))
                hw = float(half_w_fn(float(zv)))
                row_w = []
                for iu, uv_s in enumerate(us):
                    ang = uv_s * 0.49 * math.pi
                    px = (hw + off) * math.sin(ang)
                    py = yt - drop_h * (1.0 - math.cos(ang)) + off * math.cos(ang)
                    wp = np.array([px, py, float(zv)])
                    P[iz, iu] = wp
                    UV[iz, iu] = self.map_uv(tile, iu / float(nu - 1), iz / float(nz - 1), sub_v=sub_v)
                    row_w.append(bone_w(wp) if callable(bone_w) else bone_w)
                Wg.append(row_w)
            self.add_grid(P, UV, Wg, closed_u=False, flip=(not is_inner))

    def add_double_sheet(self, P_front: np.ndarray, weights_grid, tile: str, sub_v=(0.02, 0.98), thick: float = 0.012) -> None:
        nr, nc, _ = P_front.shape
        UV = np.zeros((nr, nc, 2), dtype=np.float64)
        for r in range(nr):
            for c in range(nc):
                UV[r, c] = self.map_uv(tile, c / max(1.0, float(nc - 1)), r / max(1.0, float(nr - 1)), sub_v=sub_v)
        self.add_grid(P_front, UV, weights_grid, closed_u=False, flip=False)
        d1 = np.zeros_like(P_front); d2 = np.zeros_like(P_front)
        d1[1:-1] = P_front[2:] - P_front[:-2]; d1[0] = P_front[1] - P_front[0]; d1[-1] = P_front[-1] - P_front[-2]
        d2[:, 1:-1] = P_front[:, 2:] - P_front[:, :-2]; d2[:, 0] = P_front[:, 1] - P_front[:, 0]; d2[:, -1] = P_front[:, -1] - P_front[:, -2]
        N = np.cross(d2, d1)
        N /= np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-9)
        self.add_grid(P_front - N * thick, UV, weights_grid, closed_u=False, flip=True)

    def finalize(self, ground_snap: bool = False, use_u32_if_needed: bool = True):
        P = np.concatenate(self.pos, axis=0).astype(np.float32)
        if ground_snap:
            P[:, 1] -= float(P[:, 1].min())
        N = np.concatenate(self.nrm, axis=0).astype(np.float32)
        UV = np.concatenate(self.uv, axis=0).astype(np.float32)
        JT = np.concatenate(self.jt, axis=0).astype(np.uint8)
        WT = np.concatenate(self.wt, axis=0).astype(np.uint8)
        TRI_32 = np.concatenate(self.tri, axis=0).astype(np.uint32)
        TAN = compute_lengyel_tangents(P, N, UV, TRI_32)
        assert np.all(WT.astype(np.int32).sum(axis=1) == 255), "Skin weights must sum to 255!"
        idx_out = TRI_32.reshape(-1) if (use_u32_if_needed and len(P) > 65535) else TRI_32.reshape(-1).astype(np.uint16)
        return P, N, TAN, UV, JT, WT, idx_out


def spine_blend_4(z: float, stops: Tuple[float, float, float], bnames: Tuple[str, str, str, str] = ("Pelvis", "Spine", "Chest", "Neck1")) -> Dict[str, float]:
    zp, zs, zc = stops
    b0, b1, b2, b3 = bnames
    if z <= zp:
        return {b0: 1.0}
    if z <= zs:
        u = float(smoothstep(zp, zs, z))
        return {b0: 1.0 - u, b1: u}
    if z <= zc:
        u = float(smoothstep(zs, zc, z))
        return {b1: 1.0 - u, b2: u}
    u = float(smoothstep(zc, zc + 0.36, z))
    return {b2: 1.0 - u, b3: u}


# ==============================================================================
# 3. 1K PBR ATLAS SYNTHESIZERS (SAMPLED FROM `core/materials/{library,patterns}/`)
# ==============================================================================

ABYSS_TILES: Dict[str, Tuple[float, float, float, float]] = {
    # Row 0: Reptiles & Marsh Emu
    "riding_lizard_hide":  (0.00, 0.00, 0.25, 0.25),
    "pack_lizard_hide":    (0.25, 0.00, 0.50, 0.25),
    "frilled_lizard_hide": (0.50, 0.00, 0.75, 0.25),  # Top: ochre scarp scales; Bot: coral/turquoise ocellated frill fan
    "marsh_emu_plumage":   (0.75, 0.00, 1.00, 0.25),  # Top: shaggy umber-olive ratite feathers; Bot: slate-blue bare neck skin
    # Row 1: Outlands Avifauna & Wild Desert Coyote
    "ostrich_bw_plumage":  (0.00, 0.25, 0.25, 0.50),  # STRICTLY 0 GOLD: jet-black body + snow-white wing plumes + pink-tan neck/legs
    "runnerbird_plumage":  (0.25, 0.25, 0.50, 0.50),  # Bronze-umber & cream streaked Trickster roadrunner + crest accent
    "goldbird_plumage":    (0.50, 0.25, 0.75, 0.50),  # EXCLUSIVE TO `outlands_goldbird_phoenix` (0 tack; NEVER used on ostrich/coyote!)
    "coyote_pelage":       (0.75, 0.25, 1.00, 0.50),  # Grizzled tawny-ochre & desert-ash wild coyote pelage + cream belly
    # Row 2: Flamingo & Cultural Tack Textiles (Coyote Kilims + Tabisti/Abyss Weaves)
    "flamingo_plumage":    (0.00, 0.50, 0.25, 0.75),  # Coral-pink body + vermilion/black wing primaries & pink stilt legs
    "coyote_saffron_kilim":(0.25, 0.50, 0.50, 0.75),  # Top: Sunrise Saffron kilim; Bot: ivory ostrich-egg flask & terracotta
    "coyote_purple_turq":  (0.50, 0.50, 0.75, 0.75),  # Top: Sunset Purple royal wool; Bot: turquoise/emerald ore mosaic
    "tabisti_abyss_weave": (0.75, 0.50, 1.00, 0.75),  # Top: Tabisti chakana-tocapu crimson/cobalt/gold; Bot: saltrice reed & sailcloth
    # Row 3: Geomancer/Tabisti/Abyss Hardware, Lacquer, Leather & Eyes
    "geo_naphtha_canvas":  (0.00, 0.75, 0.25, 1.00),  # Top: Locus olive riveted naphtha drum; Bot: oiled Geomancer canvas
    "wood_lacquer_gourd":  (0.25, 0.75, 0.50, 1.00),  # Top: Kundal crimson lacquer & seasoned wood; Bot: calabash gourd & basalt Ham tube
    "bronze_tinmirror_lth":(0.50, 0.75, 0.75, 1.00),  # Top: bronze/brass safety-lamp; Mid: tizerzai tin-mirror; Bot: buckskin/leather
    "keratin_beak_eyes":   (0.75, 0.75, 1.00, 1.00),  # Top: dark keratin claws/beaks; Bot: golden-slit reptile & dark avian/canid eye
}

CARAVAN_TILES: Dict[str, Tuple[float, float, float, float]] = {
    # Row 0: Remeshed Bactrian Camel & Strongbow Basalt Pass-Mule Anatomy
    "bactrian_coat":       (0.00, 0.00, 0.25, 0.25),  # Top: toasted camel-tan fleece; Bot: shaggy dark-umber throat/hump mane
    "camel_pads_hooves":   (0.25, 0.00, 0.50, 0.25),  # Top: callous sternal/knee pads; Bot: cloven foot-pads, muzzle & glossy eye
    "basalt_mule_coat":    (0.50, 0.00, 0.75, 0.25),  # Top: muscular slate-dun pass-mule coat; Bot: coarse black mane & tail
    "alkali_hoof_boot":    (0.75, 0.00, 1.00, 0.25),  # Top: laced greased cuir-bouilli alkali hoof-boot; Bot: iron-studded sole rim
    # Row 1: Xanadu Caravan Tack (Khorjin Carpet, Red Lacquer, Rattan Tea Chest, Brass Samovar/Bell/Tug)
    "xanadu_khorjin_carpet":(0.00, 0.25, 0.25, 0.50), # Khalat wheel-brocade & mosaic pile carpet
    "xanadu_red_lacquer":  (0.25, 0.25, 0.50, 0.50),  # Top: cinnabar-red lacquer arch; Bot: waxed oilcloth silk-bolt cylinder
    "rattan_tea_chest":    (0.50, 0.25, 0.75, 0.50),  # Rattan-bound Longsong brick-tea chest w/ pewter seam
    "brass_samovar_bell":  (0.75, 0.25, 1.00, 0.50),  # Top: gilt-brass bell-crest & copper samovar; Bot: snowy/crimson yak-tail tug
    # Row 2: Two-Horns Pass & Lava-Tube Tack + Heavy Vault
    "twohorns_tarred_felt":(0.00, 0.50, 0.25, 0.75),  # Tarred slate-charcoal pass canvas/felt w/ sulfur-yellow whiteout band
    "juniper_keg_horn":    (0.25, 0.50, 0.50, 0.75),  # Top: coopered juniper water-keg; Bot: annulated ibex split-horn medallion
    "iron_vault_crampon":  (0.50, 0.50, 0.75, 0.75),  # Forged wrought-iron Qud bullion vault, choke-gauge frame & 4-point crampons
    "opal_porcelain_lamp": (0.75, 0.50, 1.00, 0.75),  # Top: celadon porcelain coffer & warm horn shutter-lantern; Bot: Qud raw-opal matrix
    # Row 3: Reed-Lake Chakana Buffalo Tack & Shared Harness/Bullion
    "reedlake_chakana":    (0.00, 0.75, 0.25, 1.00),  # Reed-Lake stepped-chakana crimson/terracotta/ecru awayo weave
    "totora_reed_weave":   (0.25, 0.75, 0.50, 1.00),  # Bundled golden totora reeds & plaited saltrice/fish creels
    "harness_leather_rope":(0.50, 0.75, 0.75, 1.00),  # Top: oiled brown harness leather; Bot: braided hemp/reed lashing rope
    "copper_fish_bullion": (0.75, 0.75, 1.00, 1.00),  # Top: hammered copper/shell Fish emblem; Bot: Qud gold/silver bullion bars
}


def _fbm(h: int, w: int, freqs: List[Tuple[int, int, float]], seed: int) -> np.ndarray:
    rng = np.random.default_rng(seed)
    acc = np.zeros((h, w), dtype=np.float64)
    tot = 0.0
    yy = np.linspace(0.0, 1.0, h, endpoint=False)[:, None]
    xx = np.linspace(0.0, 1.0, w, endpoint=False)[None, :]
    for fy, fx, amp in freqs:
        gh, gw = max(2, int(fy)), max(2, int(fx))
        grid = rng.random((gh, gw))
        yi, xi = yy * gh, xx * gw
        y0, x0 = np.floor(yi).astype(int) % gh, np.floor(xi).astype(int) % gw
        y1, x1 = (y0 + 1) % gh, (x0 + 1) % gw
        wy, wx = smoothstep(0.0, 1.0, yi - np.floor(yi)), smoothstep(0.0, 1.0, xi - np.floor(xi))
        val = (
            grid[y0, x0] * (1.0 - wy) * (1.0 - wx)
            + grid[y0, x1] * (1.0 - wy) * wx
            + grid[y1, x0] * wy * (1.0 - wx)
            + grid[y1, x1] * wy * wx
        )
        acc += amp * val
        tot += amp
    return acc / max(tot, 1e-9)


def _load_verified_rgb(rel_id: str, tw: int = 256, th: int = 256) -> Optional[np.ndarray]:
    cand = (MAT_PAT_DIR / rel_id.replace("patterns/", "", 1)) if rel_id.startswith("patterns/") else (MAT_LIB_DIR / rel_id)
    if not cand.is_dir():
        cand = MAT_PAT_DIR / rel_id
    if cand.is_dir():
        for fn in ("albedo.jpg", "albedo.png", "color.jpg", "color.png", "basecolor.jpg", "basecolor.png"):
            fp = cand / fn
            if fp.is_file() and fp.stat().st_size > 2048:
                with Image.open(fp) as im:
                    return np.asarray(im.convert("RGB").resize((tw, th), Image.Resampling.LANCZOS), dtype=np.float64) / 255.0
    return None


def _blend_lib(proc_rgb: np.ndarray, rel_id: str, keep_lib: float = 0.38) -> np.ndarray:
    th, tw, _ = proc_rgb.shape
    lib = _load_verified_rgb(rel_id, tw, th)
    if lib is None:
        return proc_rgb
    lum = 0.2126 * lib[..., 0] + 0.7152 * lib[..., 1] + 0.0722 * lib[..., 2]
    grain = np.clip(lum / max(float(lum.mean()), 0.08), 0.50, 1.55)[..., None]
    return np.clip((1.0 - keep_lib) * (proc_rgb * (0.75 + 0.25 * grain)) + keep_lib * lib, 0.01, 0.99)


def _encode_jpg_bytes(arr_01: np.ndarray, quality: int = 92) -> bytes:
    u8 = np.round(np.clip(arr_01, 0.0, 1.0) * 255.0).astype(np.uint8)
    buf = io.BytesIO()
    Image.fromarray(u8, mode="RGB").save(buf, format="JPEG", quality=quality, subsampling=1, optimize=True)
    return buf.getvalue()


def _height_to_normal_and_orm(
    height: np.ndarray, rough: np.ndarray, metal: np.ndarray, ao: Optional[np.ndarray] = None, strength: float = 2.6,
) -> Tuple[np.ndarray, np.ndarray]:
    dh_dx = np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)
    dh_dy = np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)
    nx, ny = -dh_dx * strength, -dh_dy * strength
    nz = np.ones_like(nx)
    nlen = np.sqrt(nx * nx + ny * ny + nz * nz)
    nrm_rgb = np.stack([(nx / nlen) * 0.5 + 0.5, (ny / nlen) * 0.5 + 0.5, (nz / nlen) * 0.5 + 0.5], axis=-1)
    ao_ch = np.clip(0.84 + 0.16 * height if ao is None else ao, 0.25, 1.0)
    orm_rgb = np.stack([ao_ch, np.clip(rough, 0.05, 0.98), np.clip(metal, 0.0, 1.0)], axis=-1)
    return nrm_rgb, orm_rgb


def bake_abyss_outlands_atlas() -> Tuple[bytes, bytes, bytes]:
    """Synthesize 1024x1024 PBR maps for `abyss_outlands_fauna_rigged.glb`."""
    S, tw, th = 1024, 256, 256
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.72, dtype=np.float64)
    metal = np.zeros((S, S), dtype=np.float64)

    yy = np.broadcast_to(np.linspace(0.0, 1.0, th)[:, None], (th, tw))
    xx = np.broadcast_to(np.linspace(0.0, 1.0, tw)[None, :], (th, tw))

    def put(col: int, row: int, alb, hgt, rgh, met=0.0):
        y0, x0 = row * th, col * tw
        albedo[y0:y0 + th, x0:x0 + tw] = np.clip(alb, 0.01, 0.99)
        height[y0:y0 + th, x0:x0 + tw] = hgt
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh, 0.05, 0.98)
        metal[y0:y0 + th, x0:x0 + tw] = np.clip(met, 0.0, 1.0)

    f_fur = _fbm(th, tw, [(12, 48, 0.55), (26, 92, 0.35), (6, 14, 0.20)], 9101)
    f_gen = _fbm(th, tw, [(14, 14, 0.55), (34, 34, 0.45)], 9102)
    scales = 0.5 + 0.5 * np.cos(xx * TAU * 22.0) * np.cos(yy * TAU * 22.0)
    barbs = 0.5 + 0.5 * np.sin((xx * 30.0 + yy * 14.0) * TAU + 1.8 * f_fur)
    strands = 0.5 + 0.5 * np.sin(xx * TAU * 24.0 + 2.5 * f_fur)
    weave = 0.5 + 0.25 * np.sin(xx * TAU * 38.0) + 0.25 * np.sin(yy * TAU * 48.0)

    # (0,0) riding_lizard_hide: East Abyss agile banded teal-slate & ochre-sand varanid scales + cream belly
    bands = 0.5 + 0.5 * np.cos(yy * TAU * 6.0 + 1.4 * f_gen)
    w_bel = smoothstep(0.76, 0.86, xx)
    rl_c = np.array([0.16, 0.36, 0.35])[None, None, :] * (1.0 - 0.52 * bands[:, :, None]) + np.array([0.74, 0.58, 0.28])[None, None, :] * (0.52 * bands[:, :, None])
    rl_c = _blend_lib(rl_c, "skin.reptile.scales", 0.36)
    rl_c = rl_c * (1.0 - w_bel[:, :, None]) + np.array([0.82, 0.78, 0.64])[None, None, :] * w_bel[:, :, None]
    put(0, 0, rl_c * (0.86 + 0.24 * scales[:, :, None]), 0.68 * scales + 0.32 * f_gen, 0.42 + 0.16 * w_bel)

    # (1,0) pack_lizard_hide: Heavy olive-basalt & rust-scuted East Abyss burden monitor osteoderms
    scutes = 0.5 + 0.5 * np.cos(xx * TAU * 14.0) * np.cos(yy * TAU * 12.0)
    pl_c = np.array([0.23, 0.29, 0.21])[None, None, :] * (0.80 + 0.35 * f_gen[:, :, None]) + np.array([0.48, 0.28, 0.16])[None, None, :] * (0.28 * scutes[:, :, None])
    pl_c = _blend_lib(pl_c, "skin.reptile.scutes", 0.40)
    put(1, 0, pl_c, 0.72 * scutes + 0.28 * f_gen, 0.46)

    # (2,0) frilled_lizard_hide: Top (0..0.52) sandstone-ochre scarp scales; Bot (0.52..1.0) vivid coral-amber & turquoise ocellated frill fan
    w_fr = smoothstep(0.49, 0.55, yy)
    fl_sc = _blend_lib(np.array([0.68, 0.48, 0.26])[None, None, :] * (0.82 + 0.30 * scales[:, :, None]), "skin.reptile.plates", 0.34)
    rays = 0.5 + 0.5 * np.cos(xx * TAU * 10.0)
    oc_d = np.sqrt(((xx - 0.50) * 2.0) ** 2 + ((yy - 0.76) * 3.8) ** 2)
    oc = np.exp(-(((oc_d - 0.38) / 0.10) ** 2))
    fl_fan = np.array([0.88, 0.30, 0.16])[None, None, :] * (0.82 + 0.26 * rays[:, :, None]) + np.array([0.14, 0.76, 0.74])[None, None, :] * (0.75 * oc[:, :, None])
    put(2, 0, fl_sc * (1.0 - w_fr)[:, :, None] + fl_fan * w_fr[:, :, None],
        0.65 * scales * (1.0 - w_fr) + 0.72 * rays * w_fr, 0.48 * (1.0 - w_fr) + 0.38 * w_fr)

    # (3,0) marsh_emu_plumage: Top (0..0.64) shaggy dark umber-olive marsh plumage; Bot (0.64..1.0) slate-blue bare neck & leg skin
    w_ems = smoothstep(0.62, 0.68, yy)
    emu_f = _blend_lib(np.array([0.24, 0.21, 0.16])[None, None, :] * (0.76 + 0.42 * strands[:, :, None]), "feather.plumage", 0.35)
    emu_s = np.array([0.28, 0.42, 0.52])[None, None, :] * (0.82 + 0.28 * f_gen[:, :, None])
    put(3, 0, emu_f * (1.0 - w_ems)[:, :, None] + emu_s * w_ems[:, :, None],
        0.74 * strands * (1.0 - w_ems) + 0.40 * scales * w_ems, 0.84 * (1.0 - w_ems) + 0.56 * w_ems)

    # (0,1) ostrich_bw_plumage: STRICTLY 0 GOLDEN FEATHERS! Jet-black body (0..0.48), snow-white wing plumes (0.48..0.76), rose-tan bare neck/legs (0.76..1.0)
    w_ow = smoothstep(0.46, 0.52, yy) * (1.0 - smoothstep(0.74, 0.80, yy))
    w_os = smoothstep(0.75, 0.81, yy)
    w_ob = np.clip(1.0 - w_ow - w_os, 0.0, 1.0)
    ost_blk = _blend_lib(np.array([0.075, 0.075, 0.085])[None, None, :] * (0.78 + 0.38 * barbs[:, :, None]), "feather.plumage", 0.25)
    ost_wht = _blend_lib(np.array([0.94, 0.93, 0.90])[None, None, :] * (0.86 + 0.20 * barbs[:, :, None]), "card.feather.ostrich", 0.25)
    ost_skn = np.array([0.78, 0.58, 0.50])[None, None, :] * (0.84 + 0.24 * f_gen[:, :, None])
    put(0, 1, ost_blk * w_ob[:, :, None] + ost_wht * w_ow[:, :, None] + ost_skn * w_os[:, :, None],
        0.70 * barbs * (1.0 - w_os) + 0.38 * scales * w_os, 0.78 * (1.0 - w_os) + 0.58 * w_os, 0.0)

    # (1,1) runnerbird_plumage: Iridescent bronze-umber & cream-streaked Trickster roadrunner + slate-cobalt post-ocular crest
    w_rb = smoothstep(0.68, 0.74, yy)
    streak = smoothstep(0.55, 0.82, np.sin(xx * TAU * 16.0 + 1.5 * f_fur))
    rb_top = np.array([0.24, 0.19, 0.14])[None, None, :] * (1.0 - 0.65 * streak[:, :, None]) + np.array([0.86, 0.82, 0.72])[None, None, :] * (0.65 * streak[:, :, None])
    rb_top = _blend_lib(rb_top, "feather.flight", 0.30)
    rb_bot = np.array([0.84, 0.80, 0.70])[None, None, :] * (0.85 + 0.20 * strands[:, :, None])
    put(1, 1, rb_top * (1.0 - w_rb)[:, :, None] + rb_bot * w_rb[:, :, None], 0.68 * barbs, 0.52)

    # (2,1) goldbird_plumage: EXCLUSIVE TO `outlands_goldbird_phoenix` (0 tack!) — radiant solar-gold, amber & cinnabar tips
    w_gtip = smoothstep(0.70, 0.82, yy)
    gb_gold = _blend_lib(np.array([0.94, 0.72, 0.18])[None, None, :] * (0.84 + 0.26 * barbs[:, :, None]), "feather.quetzal", 0.25)
    gb_cin = np.array([0.88, 0.26, 0.12])[None, None, :] * (0.84 + 0.24 * barbs[:, :, None])
    put(2, 1, gb_gold * (1.0 - w_gtip)[:, :, None] + gb_cin * w_gtip[:, :, None], 0.74 * barbs, 0.32, met=0.22)

    # (3,1) coyote_pelage: Wild desert coyote grizzled tawny-ochre & ash coat (top) + warm cream belly & black tail-tip (bot)
    w_cb = smoothstep(0.62, 0.70, yy)
    coy_top = _blend_lib(np.array([0.62, 0.48, 0.31])[None, None, :] * (0.78 + 0.38 * (0.6 * f_fur + 0.4 * strands)[:, :, None]), "fur.wolf", 0.38)
    coy_bot = np.array([0.86, 0.81, 0.70])[None, None, :] * (0.84 + 0.22 * strands[:, :, None])
    put(3, 1, coy_top * (1.0 - w_cb)[:, :, None] + coy_bot * w_cb[:, :, None], 0.66 * strands, 0.82)

    # (0,2) flamingo_plumage: Coral-pink body (0..0.48), crimson-vermilion coverts (0.48..0.76), black primary tips (0.76..1.0)
    w_fc = smoothstep(0.46, 0.52, yy) * (1.0 - smoothstep(0.74, 0.80, yy))
    w_fb = smoothstep(0.75, 0.81, yy)
    w_fp = np.clip(1.0 - w_fc - w_fb, 0.0, 1.0)
    fl_pnk = _blend_lib(np.array([0.95, 0.58, 0.64])[None, None, :] * (0.86 + 0.20 * barbs[:, :, None]), "feather.plumage.b", 0.25)
    fl_crm = np.array([0.92, 0.24, 0.30])[None, None, :] * (0.84 + 0.22 * barbs[:, :, None])
    fl_blk = np.array([0.08, 0.08, 0.09])[None, None, :] * (0.80 + 0.30 * barbs[:, :, None])
    put(0, 2, fl_pnk * w_fp[:, :, None] + fl_crm * w_fc[:, :, None] + fl_blk * w_fb[:, :, None], 0.65 * barbs, 0.66)

    # (1,2) coyote_saffron_kilim: Top (0..0.58) Sunrise Saffron kilim; Bot (0.58..1.0) ivory ostrich-egg flask
    w_egg = smoothstep(0.56, 0.62, yy)
    saf_k = _blend_lib(np.array([0.90, 0.62, 0.14])[None, None, :] * (0.84 + 0.24 * weave[:, :, None]), "patterns/coyote/kilim", 0.52)
    egg_c = _blend_lib(np.array([0.93, 0.90, 0.82])[None, None, :] * (0.90 + 0.12 * f_gen[:, :, None]), "stone.alabaster", 0.30)
    put(1, 2, saf_k * (1.0 - w_egg)[:, :, None] + egg_c * w_egg[:, :, None],
        0.68 * weave * (1.0 - w_egg) + 0.25 * f_gen * w_egg, 0.82 * (1.0 - w_egg) + 0.36 * w_egg)

    # (2,2) coyote_purple_turq: Top (0..0.56) Sunset Purple royal wool; Bot (0.56..1.0) turquoise & emerald mosaic
    w_trq = smoothstep(0.54, 0.60, yy)
    pur_k = _blend_lib(np.array([0.44, 0.16, 0.48])[None, None, :] * (0.82 + 0.28 * weave[:, :, None]), "patterns/coyote/frieze", 0.45)
    trq_c = _blend_lib(np.array([0.16, 0.68, 0.62])[None, None, :] * (0.84 + 0.24 * f_gen[:, :, None]), "patterns/coyote/turquoise-mosaic", 0.55)
    put(2, 2, pur_k * (1.0 - w_trq)[:, :, None] + trq_c * w_trq[:, :, None],
        0.68 * weave * (1.0 - w_trq) + 0.55 * f_gen * w_trq, 0.82 * (1.0 - w_trq) + 0.28 * w_trq)

    # (3,2) tabisti_abyss_weave: Top (0..0.54) Tabisti chakana-tocapu crimson/cobalt/gold; Bot (0.54..1.0) saltrice reed & sailcloth
    w_rd = smoothstep(0.52, 0.58, yy)
    tab_w = _blend_lib(np.array([0.68, 0.18, 0.22])[None, None, :] * (0.84 + 0.24 * weave[:, :, None]), "patterns/tabisti/chakana-tocapu-uncu", 0.62)
    reed_w = _blend_lib(np.array([0.78, 0.68, 0.44])[None, None, :] * (0.82 + 0.28 * weave[:, :, None]), "straw.reed.plaited", 0.52)
    put(3, 2, tab_w * (1.0 - w_rd)[:, :, None] + reed_w * w_rd[:, :, None], 0.70 * weave, 0.80)

    # (0,3) geo_naphtha_canvas: Top (0..0.54) Locus riveted olive naphtha drum; Bot (0.54..1.0) oiled Geomancer canvas
    w_cv = smoothstep(0.52, 0.58, yy)
    drm_c = _blend_lib(np.array([0.25, 0.32, 0.23])[None, None, :] * (0.82 + 0.28 * f_gen[:, :, None]), "metal.iron.pitted", 0.40)
    cnv_c = _blend_lib(np.array([0.56, 0.50, 0.36])[None, None, :] * (0.84 + 0.24 * weave[:, :, None]), "cloth.canvas.oiled", 0.45)
    put(0, 3, drm_c * (1.0 - w_cv)[:, :, None] + cnv_c * w_cv[:, :, None],
        0.48 * f_gen * (1.0 - w_cv) + 0.62 * weave * w_cv,
        0.40 * (1.0 - w_cv) + 0.68 * w_cv, met=0.80 * (1.0 - w_cv))

    # (1,3) wood_lacquer_gourd: Top (0..0.54) Kundal crimson-gold lacquer & hardwood; Bot (0.54..1.0) calabash gourd & basalt Ham cylinder
    w_gd = smoothstep(0.52, 0.58, yy)
    lac_c = _blend_lib(np.array([0.54, 0.18, 0.14])[None, None, :] * (0.84 + 0.24 * f_gen[:, :, None]), "wood.kundal.abysslac", 0.52)
    grd_c = _blend_lib(np.array([0.76, 0.56, 0.26])[None, None, :] * (0.84 + 0.22 * f_gen[:, :, None]), "wood.beam", 0.35)
    put(1, 3, lac_c * (1.0 - w_gd)[:, :, None] + grd_c * w_gd[:, :, None], 0.45 * f_gen, 0.34 * (1.0 - w_gd) + 0.46 * w_gd)

    # (2,3) bronze_tinmirror_lth: Top (0..0.36) cast bronze/brass; Mid (0.36..0.66) tizerzai tin-mirror; Bot (0.66..1.0) oiled leather
    w_tm = smoothstep(0.34, 0.40, yy) * (1.0 - smoothstep(0.64, 0.70, yy))
    w_lt = smoothstep(0.65, 0.71, yy)
    w_bz = np.clip(1.0 - w_tm - w_lt, 0.0, 1.0)
    brz_c = _blend_lib(np.array([0.82, 0.58, 0.28])[None, None, :] * (0.86 + 0.20 * f_gen[:, :, None]), "metal.bronze.cast", 0.48)
    tin_c = _blend_lib(np.array([0.88, 0.90, 0.92])[None, None, :] * (0.90 + 0.14 * f_gen[:, :, None]), "metal.ancient.white", 0.40)
    lth_c = _blend_lib(np.array([0.36, 0.22, 0.13])[None, None, :] * (0.82 + 0.28 * f_gen[:, :, None]), "hide.leather008", 0.48)
    put(2, 3, brz_c * w_bz[:, :, None] + tin_c * w_tm[:, :, None] + lth_c * w_lt[:, :, None],
        0.42 * f_gen, 0.28 * w_bz + 0.14 * w_tm + 0.58 * w_lt, met=0.90 * w_bz + 0.92 * w_tm)

    # (3,3) keratin_beak_eyes: Top (0..0.52) dark keratin claws/beak; Bot (0.52..1.0) glossy reptile/avian/canid eye
    w_ey = smoothstep(0.50, 0.56, yy)
    ker_c = _blend_lib(np.array([0.16, 0.14, 0.13])[None, None, :] * (0.82 + 0.26 * strands[:, :, None]), "bone.horn", 0.35)
    pup = np.exp(-(((xx - 0.50) / 0.14) ** 2 + ((yy - 0.76) / 0.12) ** 2))
    eye_c = np.array([0.78, 0.54, 0.14])[None, None, :] * (1.0 - 0.90 * pup[:, :, None])
    put(3, 3, ker_c * (1.0 - w_ey)[:, :, None] + eye_c * w_ey[:, :, None],
        0.45 * strands * (1.0 - w_ey), 0.42 * (1.0 - w_ey) + 0.08 * w_ey)

    nrm_rgb, orm_rgb = _height_to_normal_and_orm(height, rough, metal, strength=2.6)
    return _encode_jpg_bytes(albedo, 92), _encode_jpg_bytes(nrm_rgb, 89), _encode_jpg_bytes(orm_rgb, 89)


def bake_caravan_remesh_atlas() -> Tuple[bytes, bytes, bytes]:
    """Synthesize 1024x1024 PBR maps for remeshed `bactrian-camel`, `strongbow_basalt_mule`, and Xanadu/Two-Horns/Reed-Lake tack."""
    S, tw, th = 1024, 256, 256
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.74, dtype=np.float64)
    metal = np.zeros((S, S), dtype=np.float64)

    yy = np.broadcast_to(np.linspace(0.0, 1.0, th)[:, None], (th, tw))
    xx = np.broadcast_to(np.linspace(0.0, 1.0, tw)[None, :], (th, tw))

    def put(col: int, row: int, alb, hgt, rgh, met=0.0):
        y0, x0 = row * th, col * tw
        albedo[y0:y0 + th, x0:x0 + tw] = np.clip(alb, 0.01, 0.99)
        height[y0:y0 + th, x0:x0 + tw] = hgt
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh, 0.05, 0.98)
        metal[y0:y0 + th, x0:x0 + tw] = np.clip(met, 0.0, 1.0)

    f_fur = _fbm(th, tw, [(12, 52, 0.55), (28, 96, 0.35), (6, 14, 0.20)], 9201)
    f_gen = _fbm(th, tw, [(14, 14, 0.55), (36, 36, 0.45)], 9202)
    curls = 0.5 + 0.5 * np.sin(xx * 28.0 + 3.4 * f_gen) * np.cos(yy * 28.0 - 3.2 * f_fur)
    strands = 0.5 + 0.5 * np.sin(xx * TAU * 24.0 + 2.6 * f_fur)
    weave = 0.5 + 0.25 * np.sin(xx * TAU * 40.0) + 0.25 * np.sin(yy * TAU * 50.0)

    # (0,0) bactrian_coat: Top (0..0.56) warm toasted camel-tan & cinnamon winter coat; Bot (0.56..1.0) shaggy dark-umber mane/beard
    w_mn = smoothstep(0.53, 0.60, yy)
    cam_tan = _blend_lib(np.array([0.66, 0.46, 0.27])[None, None, :] * (0.82 + 0.32 * (0.55 * curls + 0.45 * strands)[:, :, None]), "wool.fleece", 0.32)
    cam_mane = _blend_lib(np.array([0.24, 0.15, 0.10])[None, None, :] * (0.76 + 0.44 * strands[:, :, None]), "fur.yak", 0.38)
    put(0, 0, cam_tan * (1.0 - w_mn)[:, :, None] + cam_mane * w_mn[:, :, None],
        0.65 * curls * (1.0 - w_mn) + 0.85 * strands * w_mn, 0.84 * (1.0 - w_mn) + 0.90 * w_mn)

    # (1,0) camel_pads_hooves: Top (0..0.52) calloused sternal/knee pad; Bot (0.52..1.0) dark cloven foot-pad & glossy dark eye
    w_eye = smoothstep(0.76, 0.82, yy)
    w_pad = smoothstep(0.48, 0.54, yy) * (1.0 - w_eye)
    w_cal = np.clip(1.0 - w_pad - w_eye, 0.0, 1.0)
    cal_c = _blend_lib(np.array([0.34, 0.27, 0.22])[None, None, :] * (0.82 + 0.28 * f_gen[:, :, None]), "hide.pachyderm", 0.40)
    pad_c = np.array([0.16, 0.14, 0.13])[None, None, :] * (0.82 + 0.24 * f_gen[:, :, None])
    eye_c = np.array([0.10, 0.07, 0.05])[None, None, :] * (0.70 + 0.30 * np.exp(-(((xx - 0.45) / 0.10) ** 2 + ((yy - 0.88) / 0.06) ** 2))[:, :, None])
    put(1, 0, cal_c * w_cal[:, :, None] + pad_c * w_pad[:, :, None] + eye_c * w_eye[:, :, None],
        0.55 * f_gen * (1.0 - w_eye), 0.72 * w_cal + 0.56 * w_pad + 0.08 * w_eye)

    # (2,0) basalt_mule_coat: Top (0..0.64) muscular slate-dun & basalt-grey pass-mule coat + pale muzzle; Bot (0.64..1.0) coarse black mane/tail
    w_mm = smoothstep(0.62, 0.68, yy)
    mul_c = _blend_lib(np.array([0.38, 0.34, 0.30])[None, None, :] * (0.82 + 0.30 * f_fur[:, :, None]), "fur.short", 0.38)
    mmn_c = np.array([0.09, 0.085, 0.085])[None, None, :] * (0.75 + 0.42 * strands[:, :, None])
    put(2, 0, mul_c * (1.0 - w_mm)[:, :, None] + mmn_c * w_mm[:, :, None],
        0.48 * f_fur * (1.0 - w_mm) + 0.82 * strands * w_mm, 0.68 * (1.0 - w_mm) + 0.84 * w_mm)

    # (3,0) alkali_hoof_boot: Top (0..0.66) greased cuir-bouilli alkali leather boot w/ rawhide cross-lacing; Bot (0.66..1.0) iron-shod basalt sole
    w_sl = smoothstep(0.64, 0.70, yy)
    laces = np.exp(-(((np.sin((xx * 6.0 + yy * 8.0) * math.pi)) / 0.12) ** 2)) * (np.abs(xx - 0.5) < 0.22).astype(np.float64)
    bt_c = _blend_lib(np.array([0.28, 0.18, 0.12])[None, None, :] * (0.84 + 0.24 * f_gen[:, :, None]), "leather.cuir_bouilli", 0.45)
    bt_c = bt_c * (1.0 - 0.55 * laces[:, :, None]) + np.array([0.68, 0.56, 0.38])[None, None, :] * (0.55 * laces[:, :, None])
    sl_c = _blend_lib(np.array([0.18, 0.18, 0.20])[None, None, :] * (0.82 + 0.28 * f_gen[:, :, None]), "metal.iron.pitted", 0.45)
    put(3, 0, bt_c * (1.0 - w_sl)[:, :, None] + sl_c * w_sl[:, :, None],
        0.55 * f_gen + 0.35 * laces * (1.0 - w_sl), 0.46 * (1.0 - w_sl) + 0.38 * w_sl, met=0.72 * w_sl)

    # (0,1) xanadu_khorjin_carpet: Rich crimson, saffron-gold & lapis Xanadu khalat wheel-brocade khorjin carpet
    xk_c = _blend_lib(np.array([0.72, 0.20, 0.18])[None, None, :] * (0.86 + 0.24 * weave[:, :, None]), "patterns/xanadu/khalat-wheel-brocade", 0.68)
    put(0, 1, xk_c, 0.72 * weave, 0.80, met=0.10)

    # (1,1) xanadu_red_lacquer: Top (0..0.52) cinnabar-red imperial lacquer arch; Bot (0.52..1.0) waxed amber oilcloth silk cylinder
    w_oc = smoothstep(0.50, 0.56, yy)
    xl_c = _blend_lib(np.array([0.68, 0.11, 0.10])[None, None, :] * (0.88 + 0.18 * f_gen[:, :, None]), "wood.lacquer.crimson", 0.52)
    oc_c = _blend_lib(np.array([0.74, 0.58, 0.30])[None, None, :] * (0.84 + 0.24 * weave[:, :, None]), "cloth.canvas.oiled", 0.48)
    put(1, 1, xl_c * (1.0 - w_oc)[:, :, None] + oc_c * w_oc[:, :, None],
        0.30 * f_gen * (1.0 - w_oc) + 0.62 * weave * w_oc, 0.22 * (1.0 - w_oc) + 0.52 * w_oc)

    # (2,1) rattan_tea_chest: Woven rattan-bound Longsong brick-tea chest w/ pewter corner seam
    seam = (np.abs(xx - 0.50) < 0.06).astype(np.float64)
    rt_c = _blend_lib(np.array([0.68, 0.52, 0.28])[None, None, :] * (0.82 + 0.28 * weave[:, :, None]), "straw.plaited", 0.55)
    pw_c = _blend_lib(np.array([0.62, 0.64, 0.66])[None, None, :], "metal.pewter", 0.50)
    put(2, 1, rt_c * (1.0 - seam[:, :, None]) + pw_c * seam[:, :, None], 0.72 * weave, 0.72 * (1.0 - seam) + 0.32 * seam, met=0.82 * seam)

    # (3,1) brass_samovar_bell: Top (0..0.58) burnished gilt-brass bell-crest & copper samovar; Bot (0.58..1.0) yak-tail tug plume
    w_tg = smoothstep(0.56, 0.62, yy)
    br_c = _blend_lib(np.array([0.90, 0.68, 0.26])[None, None, :] * (0.86 + 0.20 * f_gen[:, :, None]), "metal.gold.sheet.beaten", 0.50)
    tg_c = _blend_lib(np.array([0.88, 0.85, 0.78])[None, None, :] * (0.82 + 0.30 * strands[:, :, None]), "wool.fleece", 0.35)
    put(3, 1, br_c * (1.0 - w_tg)[:, :, None] + tg_c * w_tg[:, :, None],
        0.38 * f_gen * (1.0 - w_tg) + 0.82 * strands * w_tg, 0.22 * (1.0 - w_tg) + 0.88 * w_tg, met=0.92 * (1.0 - w_tg))

    # (0,2) twohorns_tarred_felt: Tarred slate-charcoal pass felt/canvas w/ sulfur-yellow whiteout stripe
    stripe_y = ((yy > 0.72) & (yy < 0.84)).astype(np.float64)
    tf_c = _blend_lib(np.array([0.19, 0.21, 0.23])[None, None, :] * (0.84 + 0.24 * weave[:, :, None]), "cloth.oilskin.tarred_seams", 0.48)
    sy_c = np.array([0.88, 0.76, 0.16])[None, None, :] * (0.86 + 0.20 * weave[:, :, None])
    put(0, 2, tf_c * (1.0 - stripe_y[:, :, None]) + sy_c * stripe_y[:, :, None], 0.62 * weave, 0.58)

    # (1,2) juniper_keg_horn: Top (0..0.54) coopered mountain juniper water-keg staves; Bot (0.54..1.0) annulated ibex split-horn
    w_hn = smoothstep(0.52, 0.58, yy)
    kg_c = _blend_lib(np.array([0.48, 0.32, 0.19])[None, None, :] * (0.84 + 0.24 * strands[:, :, None]), "wood.beam", 0.50)
    rings_h = 0.5 + 0.5 * np.sin(yy * TAU * 28.0)
    hn_c = _blend_lib(np.array([0.74, 0.68, 0.54])[None, None, :] * (0.80 + 0.30 * rings_h[:, :, None]), "bone.horn", 0.42)
    put(1, 2, kg_c * (1.0 - w_hn)[:, :, None] + hn_c * w_hn[:, :, None],
        0.55 * strands * (1.0 - w_hn) + 0.75 * rings_h * w_hn, 0.62 * (1.0 - w_hn) + 0.42 * w_hn)

    # (2,2) iron_vault_crampon: Forged wrought-iron Qud bullion vault chest, choke-frame & ice crampons
    ir_c = _blend_lib(np.array([0.24, 0.25, 0.27])[None, None, :] * (0.80 + 0.32 * f_gen[:, :, None]), "armor.uruk.slab_iron", 0.50)
    put(2, 2, ir_c, 0.58 * f_gen, 0.36, met=0.88)

    # (3,2) opal_porcelain_lamp: Top (0..0.38) celadon porcelain coffer; Mid (0.38..0.68) warm horn-pane shutter lantern; Bot (0.68..1.0) Qud opal
    w_ln = smoothstep(0.36, 0.42, yy) * (1.0 - smoothstep(0.66, 0.72, yy))
    w_op = smoothstep(0.68, 0.74, yy)
    w_pc = np.clip(1.0 - w_ln - w_op, 0.0, 1.0)
    pc_c = _blend_lib(np.array([0.80, 0.88, 0.82])[None, None, :], "ceramic.celadon.crackle", 0.55)
    ln_c = np.array([0.96, 0.78, 0.36])[None, None, :] * (0.88 + 0.16 * f_gen[:, :, None])
    op_c = _blend_lib(np.array([0.28, 0.74, 0.78])[None, None, :] * (0.82 + 0.30 * curls[:, :, None]), "rock.opal.matrix", 0.52)
    put(3, 2, pc_c * w_pc[:, :, None] + ln_c * w_ln[:, :, None] + op_c * w_op[:, :, None],
        0.35 * f_gen, 0.18 * w_pc + 0.24 * w_ln + 0.22 * w_op)

    # (0,3) reedlake_chakana: Reed Lake stepped-chakana crimson/terracotta/ecru awayo weave
    rl_k = _blend_lib(np.array([0.74, 0.22, 0.18])[None, None, :] * (0.86 + 0.22 * weave[:, :, None]), "patterns/reedlake/chakana-textile-red", 0.68)
    put(0, 3, rl_k, 0.70 * weave, 0.82)

    # (1,3) totora_reed_weave: Golden bundled totora reeds & plaited saltrice/fish creels
    tr_w = _blend_lib(np.array([0.80, 0.68, 0.38])[None, None, :] * (0.84 + 0.26 * weave[:, :, None]), "patterns/reedlake/reed-lattice", 0.58)
    put(1, 3, tr_w, 0.74 * weave, 0.78)

    # (2,3) harness_leather_rope: Top (0..0.54) oiled brown saddle leather; Bot (0.54..1.0) twisted hemp/reed rope
    w_rp = smoothstep(0.52, 0.58, yy)
    hl_c = _blend_lib(np.array([0.34, 0.20, 0.12])[None, None, :] * (0.84 + 0.24 * f_gen[:, :, None]), "hide.leather008", 0.50)
    rp_c = _blend_lib(np.array([0.68, 0.58, 0.40])[None, None, :] * (0.82 + 0.28 * strands[:, :, None]), "fibre.rope.twist", 0.45)
    put(2, 3, hl_c * (1.0 - w_rp)[:, :, None] + rp_c * w_rp[:, :, None],
        0.45 * f_gen * (1.0 - w_rp) + 0.72 * strands * w_rp, 0.54 * (1.0 - w_rp) + 0.82 * w_rp)

    # (3,3) copper_fish_bullion: Top (0..0.52) hammered copper Fish emblem; Bot (0.52..1.0) Qud stamped gold bullion
    w_bl = smoothstep(0.50, 0.56, yy)
    cp_c = _blend_lib(np.array([0.84, 0.46, 0.26])[None, None, :] * (0.86 + 0.20 * f_gen[:, :, None]), "metal.copper.mantra", 0.52)
    gd_c = _blend_lib(np.array([0.94, 0.78, 0.28])[None, None, :] * (0.88 + 0.18 * f_gen[:, :, None]), "metal.gold", 0.48)
    put(3, 3, cp_c * (1.0 - w_bl)[:, :, None] + gd_c * w_bl[:, :, None], 0.35 * f_gen, 0.24, met=0.92)

    nrm_rgb, orm_rgb = _height_to_normal_and_orm(height, rough, metal, strength=2.6)
    return _encode_jpg_bytes(albedo, 92), _encode_jpg_bytes(nrm_rgb, 89), _encode_jpg_bytes(orm_rgb, 89)


# ==============================================================================
# 4. DELIVERABLE 1: 9 RIGGED SPECIES FOR `abyss_outlands_fauna_rigged.glb`
# ==============================================================================

def _add_saurian_limb(
    acc: Cluster2SkinnedBuilder, joints_3, radii_3, parent_bone: str, limb_bones: List[str],
    hide_tile: str, claw_len: float = 0.055, n_toes: int = 4,
) -> None:
    p0, p1, p2 = [np.asarray(p, dtype=np.float64) for p in joints_3]
    r0, r1, r2 = radii_3
    pts = [
        p0,
        0.65 * p0 + 0.35 * p1 + np.array([0.0, 0.01, 0.0]),
        p1,
        0.50 * p1 + 0.50 * p2,
        np.array([p2[0], max(0.025, p2[1]), p2[2]]),
    ]
    rs = [r0, [r0[0] * 1.10, r0[1] * 1.12], r1, [0.5 * (r1[0] + r2[0]), 0.5 * (r1[1] + r2[1])], r2]
    w_chain = [
        {parent_bone: 0.45, limb_bones[0]: 0.55},
        {limb_bones[0]: 1.0},
        {limb_bones[0]: 0.35, limb_bones[1]: 0.65},
        {limb_bones[1]: 0.80, limb_bones[2]: 0.20},
        {limb_bones[1]: 0.20, limb_bones[2]: 0.80},
    ]

    def w_fn(s: float):
        pos = float(np.clip(s, 0.0, 1.0)) * (len(w_chain) - 1)
        k = min(len(w_chain) - 2, int(math.floor(pos)))
        u = float(smoothstep(0.0, 1.0, pos - k))
        out: Dict[str, float] = {}
        for bk, bv in w_chain[k].items():
            out[bk] = out.get(bk, 0.0) + bv * (1.0 - u)
        for bk, bv in w_chain[k + 1].items():
            out[bk] = out.get(bk, 0.0) + bv * u
        return out

    acc.add_tube(pts, rs, w_fn, hide_tile, sub_v=(0.04, 0.72), n_seg=10)
    # Plantigrade saurian foot sole & splayed keratin claws resting on y = 0.000 m
    s_sign = 1.0 if p2[0] >= 0.0 else -1.0
    acc.add_box([p2[0], 0.018, p2[2] + 0.025], [r2[0] * 1.15, 0.018, r2[1] * 1.35], limb_bones[2], hide_tile, sub_v=(0.10, 0.65), bevel=0.30)
    angs = np.linspace(-0.42, 0.48, n_toes) * s_sign
    for a_t in angs:
        d_toe = np.array([math.sin(a_t) * claw_len, 0.0, math.cos(a_t) * claw_len * 1.25])
        t0 = np.array([p2[0], 0.016, p2[2] + 0.03])
        t1 = np.array([p2[0] + d_toe[0] * 0.7, 0.011, p2[2] + 0.03 + d_toe[2] * 0.7])
        t2 = np.array([p2[0] + d_toe[0] * 1.1, 0.002, p2[2] + 0.03 + d_toe[2] * 1.15])
        acc.add_tube([t0, t1, t2], [[0.015, 0.013], [0.010, 0.009], [0.003, 0.003]], limb_bones[2], "keratin_beak_eyes", sub_v=(0.04, 0.46), n_seg=6)


def build_abyss_riding_lizard() -> Dict[str, Any]:
    """1. `abyss_riding_lizard` (2.90 x 1.15 m, `Socket_Rider`, GeomancerSurvey / TabistiLancer / AbyssNomad)."""
    bones = [
        ("Pelvis",          None,           ( 0.000, 0.760, -0.380)),
        ("Spine",           "Pelvis",       ( 0.000, 0.840,  0.040)),
        ("Socket_Rider",    "Spine",        ( 0.000, 1.070,  0.020)),
        ("Chest",           "Spine",        ( 0.000, 0.850,  0.460)),
        ("Neck1",           "Chest",        ( 0.000, 0.920,  0.740)),
        ("Neck2",           "Neck1",        ( 0.000, 1.010,  0.980)),
        ("Head",            "Neck2",        ( 0.000, 1.060,  1.160)),
        ("Jaw",             "Head",         ( 0.000, 1.000,  1.220)),
        ("Socket_LeadRope", "Head",         ( 0.000, 0.965,  1.340)),
        ("Tail1",           "Pelvis",       ( 0.000, 0.720, -0.680)),
        ("Tail2",           "Tail1",        ( 0.000, 0.580, -1.000)),
        ("Tail3",           "Tail2",        ( 0.000, 0.420, -1.260)),
        ("Tail4",           "Tail3",        ( 0.000, 0.280, -1.460)),
        ("FrontL_Upper",    "Chest",        ( 0.230, 0.720,  0.460)),
        ("FrontL_Lower",    "FrontL_Upper", ( 0.360, 0.380,  0.500)),
        ("FrontL_Foot",     "FrontL_Lower", ( 0.350, 0.080,  0.560)),
        ("FrontR_Upper",    "Chest",        (-0.230, 0.720,  0.460)),
        ("FrontR_Lower",    "FrontR_Upper", (-0.360, 0.380,  0.500)),
        ("FrontR_Foot",     "FrontR_Lower", (-0.350, 0.080,  0.560)),
        ("BackL_Upper",     "Pelvis",       ( 0.240, 0.700, -0.380)),
        ("BackL_Lower",     "BackL_Upper",  ( 0.380, 0.360, -0.460)),
        ("BackL_Foot",      "BackL_Lower",  ( 0.360, 0.080, -0.380)),
        ("BackR_Upper",     "Pelvis",       (-0.240, 0.700, -0.380)),
        ("BackR_Lower",     "BackR_Upper",  (-0.380, 0.360, -0.460)),
        ("BackR_Foot",      "BackR_Lower",  (-0.360, 0.080, -0.380)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)

    # Agile cursorial monitor body (`z = -1.49 .. +1.41` -> 2.90 m L, head crest ~1.15 m H!)
    knots = [
        [0.0, 0.25, -1.48, 0.022, 0.028],
        [0.0, 0.42, -1.26, 0.058, 0.074],
        [0.0, 0.58, -0.98, 0.110, 0.130],
        [0.0, 0.73, -0.66, 0.175, 0.195],
        [0.0, 0.81, -0.30, 0.245, 0.235],
        [0.0, 0.85,  0.10, 0.260, 0.245],
        [0.0, 0.86,  0.46, 0.235, 0.235],
        [0.0, 0.94,  0.76, 0.155, 0.165],
        [0.0, 1.03,  1.00, 0.128, 0.132],
        [0.0, 1.07,  1.18, 0.118, 0.082],  # Apex 1.07+0.082 = 1.152 m!
        [0.0, 1.04,  1.32, 0.082, 0.062],
        [0.0, 1.01,  1.395, 0.048, 0.042],
    ]
    sp = catmull_rom(knots, 30)
    sp_chain = ["Tail4", "Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "Head"]
    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_w(s, sp_chain), "riding_lizard_hide", n_seg=16)
    acc.add_tube([[0.0, 0.99, 1.16], [0.0, 0.96, 1.29], [0.0, 0.95, 1.38]],
                 [[0.092, 0.042], [0.068, 0.032], [0.038, 0.020]], "Jaw", "riding_lizard_hide", sub_v=(0.15, 0.85), n_seg=10)
    # Dorsal ridge spines & slit eyes + throat dewlap
    for sz in np.linspace(-1.05, 0.92, 14):
        yv = 0.62 + 0.48 * float(smoothstep(-1.10, 0.20, sz))
        acc.add_box([0.0, yv, float(sz)], [0.012, 0.030, 0.038], chain_w((sz + 1.2) / 2.3, ["Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Neck2"]),
                    "frilled_lizard_hide", sub_v=(0.55, 0.95), rot3=rot_x(-0.24), bevel=0.25)
    for sx in (-1.0, 1.0):
        acc.add_ellipsoid([sx * 0.104, 1.075, 1.22], [0.016, 0.022, 0.026], "Head", "keratin_beak_eyes", sub_v=(0.56, 0.96), n_lat=6, n_lon=8)
    for pre, pb in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        _add_saurian_limb(acc, [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
                          [[0.105, 0.115], [0.072, 0.078], [0.056, 0.064]], pb, [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], "riding_lizard_hide")

    w_sp = lambda p: spine_blend_4(float(p[2]), (-0.34, 0.06, 0.44))

    # Tack 1: `Slot_Tack_GeomancerSurvey` (Locus 6-rider outrider saddle + damped 2.1-atm brass safety lamp + drill-core tubes)
    t_geo = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)
    t_geo.add_saddle_blanket((-0.34, 0.42), lambda z: 1.085 - 0.05 * (z - 0.08) ** 2, lambda z: 0.275 - 0.03 * abs(z), 0.28, w_sp, "geo_naphtha_canvas", sub_v=(0.56, 0.96))
    for za in (-0.22, 0.28):
        t_geo.add_torus([0.0, 1.02, za], [0.0, 0.0, 1.0], 0.24, 0.022, w_sp, "bronze_tinmirror_lth", sub_v=(0.68, 0.96), arc0=0.05 * math.pi, arc1=0.95 * math.pi)
    # Damped 2.1-atm Davy-gauze brass safety shroud-lamp on front pommel + copper drill-core tubes & strata scroll case
    t_geo.add_lathe([0.14, 1.18, 0.34], [0.0, 1.0, 0.0], [(0.002, 0.0), (0.048, 0.01), (0.046, 0.11), (0.034, 0.16), (0.002, 0.18)], w_sp, "bronze_tinmirror_lth", sub_v=(0.04, 0.32), n_seg=10)
    for sx in (-1.0, 1.0):
        for dz in (-0.12, 0.08):
            t_geo.add_lathe([sx * 0.30, 0.94, dz], [0.0, 0.15, 1.0], [(0.002, -0.22), (0.034, -0.22), (0.034, 0.22), (0.002, 0.22)], w_sp, "bronze_tinmirror_lth", sub_v=(0.04, 0.32), n_seg=10)
        t_geo.add_box([sx * 0.29, 0.82, -0.02], [0.045, 0.09, 0.22], w_sp, "geo_naphtha_canvas", sub_v=(0.04, 0.48), rot3=rot_z(-sx * 0.16))

    # Tack 2: `Slot_Tack_TabistiLancer` (Zero-salvage chakana-tocapu weave + kundal lacquer saddle + tizerzai tin-mirror bosses + lance bucket)
    t_tab = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)
    t_tab.add_saddle_blanket((-0.36, 0.44), lambda z: 1.09 - 0.05 * (z - 0.06) ** 2, lambda z: 0.28 - 0.02 * abs(z), 0.32, w_sp, "tabisti_abyss_weave", sub_v=(0.04, 0.48))
    for za, h_a in ((-0.24, 0.13), (0.28, 0.15)):
        t_tab.add_box([0.0, 1.12, za], [0.16, h_a * 0.5, 0.028], w_sp, "wood_lacquer_gourd", sub_v=(0.04, 0.48), bevel=0.25)
    for sx in (-1.0, 1.0):
        for bz in (-0.22, 0.04, 0.28):
            t_tab.add_lathe([sx * 0.27, 0.92, bz], [sx, 0.15, 0.0], [(0.002, 0.0), (0.044, 0.005), (0.022, 0.024), (0.002, 0.028)], w_sp, "bronze_tinmirror_lth", sub_v=(0.38, 0.62), n_seg=10)
    # Right-side leather lance-butt bucket & Zsolnay flask
    t_tab.add_lathe([0.30, 0.72, 0.28], [0.1, 0.95, 0.2], [(0.002, -0.10), (0.042, -0.10), (0.052, 0.10), (0.038, 0.10), (0.002, -0.08)], w_sp, "bronze_tinmirror_lth", sub_v=(0.68, 0.96), n_seg=10)
    t_tab.add_ellipsoid([-0.30, 0.88, -0.12], [0.055, 0.095, 0.085], w_sp, "coyote_purple_turq", sub_v=(0.58, 0.96), n_lat=8, n_lon=10)

    # Tack 3: `Slot_Tack_AbyssNomad` (Alkali sailcloth/reed pad + twin calabash canteens + coiled waraka sling cordage)
    t_nom = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)
    t_nom.add_saddle_blanket((-0.34, 0.40), lambda z: 1.085 - 0.05 * (z - 0.05) ** 2, lambda z: 0.275 - 0.02 * abs(z), 0.28, w_sp, "tabisti_abyss_weave", sub_v=(0.56, 0.96))
    for sx in (-1.0, 1.0):
        t_nom.add_lathe([sx * 0.30, 0.88, -0.10], [0.0, 1.0, 0.0], [(0.002, -0.10), (0.082, -0.05), (0.055, 0.03), (0.068, 0.08), (0.025, 0.13), (0.002, 0.14)], w_sp, "wood_lacquer_gourd", sub_v=(0.56, 0.96), n_seg=12)
        t_nom.add_torus([sx * 0.29, 0.92, 0.18], [sx, 0.2, 0.0], 0.085, 0.022, w_sp, "tabisti_abyss_weave", sub_v=(0.56, 0.96), n_maj=12, n_min=6)

    return {
        "name": "abyss_riding_lizard",
        "kind": "lizard_quad",
        "bones": bones,
        "sockets": ["Socket_Rider", "Socket_LeadRope"],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {
            "Slot_Tack_GeomancerSurvey": t_geo.finalize(),
            "Slot_Tack_TabistiLancer": t_tab.finalize(),
            "Slot_Tack_AbyssNomad": t_nom.finalize(),
        },
        "hitch": None,
        "walk_speed": 1.85,
    }


def build_abyss_pack_lizard() -> Dict[str, Any]:
    """2. `abyss_pack_lizard` (3.40 x 1.05 m, `HitchSocket`, `Slot_Tack_SaltRiceBales`, `Slot_Tack_NaphthaDrums`)."""
    bones = [
        ("Pelvis",       None,           ( 0.000, 0.680, -0.520)),
        ("Spine",        "Pelvis",       ( 0.000, 0.740,  0.020)),
        ("Chest",        "Spine",        ( 0.000, 0.740,  0.560)),
        ("Neck1",        "Chest",        ( 0.000, 0.760,  0.880)),
        ("Neck2",        "Neck1",        ( 0.000, 0.790,  1.140)),
        ("Head",         "Neck2",        ( 0.000, 0.810,  1.340)),
        ("Jaw",          "Head",         ( 0.000, 0.740,  1.400)),
        ("Tail1",        "Pelvis",       ( 0.000, 0.640, -0.880)),
        ("Tail2",        "Tail1",        ( 0.000, 0.500, -1.240)),
        ("Tail3",        "Tail2",        ( 0.000, 0.340, -1.540)),
        ("Tail4",        "Tail3",        ( 0.000, 0.200, -1.780)),
        ("FrontL_Upper", "Chest",        ( 0.290, 0.620,  0.540)),
        ("FrontL_Lower", "FrontL_Upper", ( 0.430, 0.320,  0.580)),
        ("FrontL_Foot",  "FrontL_Lower", ( 0.420, 0.075,  0.640)),
        ("FrontR_Upper", "Chest",        (-0.290, 0.620,  0.540)),
        ("FrontR_Lower", "FrontR_Upper", (-0.430, 0.320,  0.580)),
        ("FrontR_Foot",  "FrontR_Lower", (-0.420, 0.075,  0.640)),
        ("BackL_Upper",  "Pelvis",       ( 0.300, 0.600, -0.500)),
        ("BackL_Lower",  "BackL_Upper",  ( 0.450, 0.310, -0.580)),
        ("BackL_Foot",   "BackL_Lower",  ( 0.430, 0.075, -0.500)),
        ("BackR_Upper",  "Pelvis",       (-0.300, 0.600, -0.500)),
        ("BackR_Lower",  "BackR_Upper",  (-0.450, 0.310, -0.580)),
        ("BackR_Foot",   "BackR_Lower",  (-0.430, 0.075, -0.500)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)

    # Heavy broad-bellied East Abyss burden monitor (`z = -1.80 .. +1.60` -> 3.40 m L, dorsal scute apex ~1.05 m H)
    knots = [
        [0.0, 0.18, -1.79, 0.026, 0.032],
        [0.0, 0.34, -1.54, 0.072, 0.086],
        [0.0, 0.50, -1.22, 0.135, 0.155],
        [0.0, 0.65, -0.86, 0.220, 0.225],
        [0.0, 0.73, -0.44, 0.325, 0.285],
        [0.0, 0.75,  0.04, 0.355, 0.298],  # Dorsal crown: 0.75 + 0.298 = 1.048 m!
        [0.0, 0.75,  0.54, 0.315, 0.285],
        [0.0, 0.78,  0.90, 0.215, 0.205],
        [0.0, 0.81,  1.18, 0.175, 0.155],
        [0.0, 0.82,  1.38, 0.145, 0.115],
        [0.0, 0.79,  1.52, 0.102, 0.082],
        [0.0, 0.76,  1.59, 0.058, 0.048],
    ]
    sp = catmull_rom(knots, 32)
    sp_chain = ["Tail4", "Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "Head"]
    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_w(s, sp_chain), "pack_lizard_hide", n_seg=18)
    acc.add_tube([[0.0, 0.73, 1.34], [0.0, 0.70, 1.48], [0.0, 0.70, 1.57]],
                 [[0.115, 0.046], [0.085, 0.036], [0.046, 0.022]], "Jaw", "pack_lizard_hide", sub_v=(0.15, 0.85), n_seg=10)
    for sx in (-1.0, 1.0):
        acc.add_ellipsoid([sx * 0.132, 0.84, 1.41], [0.018, 0.022, 0.026], "Head", "keratin_beak_eyes", sub_v=(0.56, 0.96), n_lat=6, n_lon=8)
    for pre, pb in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        _add_saurian_limb(acc, [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
                          [[0.128, 0.135], [0.090, 0.095], [0.068, 0.075]], pb, [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], "pack_lizard_hide", claw_len=0.065)

    w_sp = lambda p: spine_blend_4(float(p[2]), (-0.48, 0.04, 0.54))

    # Tack 1: `Slot_Tack_SaltRiceBales` (Plaited reed dorsal cushion + timber cross-cradle + 4 corded saltrice reed sacks)
    t_sr = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)
    t_sr.add_saddle_blanket((-0.52, 0.54), lambda z: 1.055 - 0.04 * z * z, lambda z: 0.365 - 0.03 * abs(z), 0.30, w_sp, "tabisti_abyss_weave", sub_v=(0.56, 0.96))
    for sx in (-1.0, 1.0):
        t_sr.add_box([sx * 0.34, 1.02, 0.01], [0.03, 0.035, 0.96], w_sp, "wood_lacquer_gourd", sub_v=(0.56, 0.96))
        for dz in (-0.24, 0.24):
            t_sr.add_ellipsoid([sx * 0.43, 0.90, dz], [0.13, 0.16, 0.20], w_sp, "tabisti_abyss_weave", sub_v=(0.56, 0.96), n_lat=8, n_lon=12, rot3=rot_z(-sx * 0.20))
            t_sr.add_torus([sx * 0.43, 0.90, dz], [0.0, 0.0, 1.0], 0.145, 0.014, w_sp, "bronze_tinmirror_lth", sub_v=(0.68, 0.96), n_maj=12, n_min=5)
    t_sr.add_ellipsoid([0.0, 1.18, 0.02], [0.24, 0.12, 0.38], w_sp, "tabisti_abyss_weave", sub_v=(0.04, 0.48), n_lat=8, n_lon=12)

    # Tack 2: `Slot_Tack_NaphthaDrums` (Oiled canvas pad + iron/brass cradle + 4 Locus olive riveted naphtha drums)
    t_nd = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)
    t_nd.add_saddle_blanket((-0.52, 0.54), lambda z: 1.055 - 0.04 * z * z, lambda z: 0.365 - 0.03 * abs(z), 0.28, w_sp, "geo_naphtha_canvas", sub_v=(0.56, 0.96))
    for sx in (-1.0, 1.0):
        for dz in (-0.24, 0.24):
            ctr_d = [sx * 0.44, 0.92, dz]
            t_nd.add_lathe(ctr_d, [0.0, math.cos(0.22), 0.0], [(0.002, -0.18), (0.135, -0.18), (0.135, 0.18), (0.002, 0.18)], w_sp, "geo_naphtha_canvas", sub_v=(0.04, 0.48), n_seg=14)
            t_nd.add_torus(ctr_d, [0.0, 1.0, 0.0], 0.138, 0.011, w_sp, "bronze_tinmirror_lth", sub_v=(0.04, 0.32), n_maj=14, n_min=5)
    t_nd.add_box([0.0, 1.14, 0.02], [0.22, 0.08, 0.48], w_sp, "wood_lacquer_gourd", sub_v=(0.56, 0.96))

    return {
        "name": "abyss_pack_lizard",
        "kind": "lizard_quad",
        "bones": bones,
        "sockets": [],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {
            "Slot_Tack_SaltRiceBales": t_sr.finalize(),
            "Slot_Tack_NaphthaDrums": t_nd.finalize(),
        },
        "hitch": [0.0, 0.82, 0.62],
        "walk_speed": 1.30,
    }


def _add_ratite_leg(
    acc: Cluster2SkinnedBuilder, jmap: Dict[str, np.ndarray], pre: str, s_sign: float,
    plumage_tile: str, plum_sub, skin_sub, n_toes: int = 3,
) -> None:
    pt, pti, pta, pft = jmap[f"{pre}_Thigh"], jmap[f"{pre}_Tibia"], jmap[f"{pre}_Tarsus"], jmap[f"{pre}_Foot"]
    # Feathered drumstick thigh -> bare scaly tibiotarsus & tarsometatarsus
    acc.add_tube([pt, pti], [[0.095, 0.110], [0.052, 0.058]],
                 lambda u, b0=f"{pre}_Thigh", b1=f"{pre}_Tibia": {b0: 1.0 - u, b1: u},
                 plumage_tile, sub_v=plum_sub, n_seg=10)
    acc.add_tube([pti, pta, pft], [[0.044, 0.048], [0.030, 0.034], [0.028, 0.032]],
                 lambda u, b0=f"{pre}_Tibia", b1=f"{pre}_Tarsus", b2=f"{pre}_Foot": chain_w(u, [b0, b1, b2]),
                 plumage_tile, sub_v=skin_sub, n_seg=10)
    # Cursorial ratite toes (2 didactyl toes for ostrich, 3 toes for marsh emu)
    toe_list = [(0.02 * s_sign, 0.16, 0.026), (-0.045 * s_sign, 0.11, 0.018)] if n_toes == 2 else \
               [(0.0, 0.15, 0.022), (0.055 * s_sign, 0.12, 0.018), (-0.055 * s_sign, 0.12, 0.018)]
    for dx_t, dz_t, r_t in toe_list:
        t0 = np.array([pft[0], 0.024, pft[2]])
        t1 = np.array([pft[0] + dx_t * 0.7, 0.016, pft[2] + dz_t * 0.65])
        t2 = np.array([pft[0] + dx_t, 0.003, pft[2] + dz_t])
        acc.add_tube([t0, t1, t2], [[r_t, 0.018], [r_t * 0.75, 0.013], [0.004, 0.004]],
                     f"{pre}_Foot", "keratin_beak_eyes", sub_v=(0.04, 0.46), n_seg=8)


def build_abyss_marsh_emu() -> Dict[str, Any]:
    """3. `abyss_marsh_emu` (1.95 m H, `Socket_Rider`, `Slot_Tack_TabistiScout`)."""
    bones = [
        ("Pelvis",      None,          ( 0.000, 1.040, -0.080)),
        ("Spine",       "Pelvis",      ( 0.000, 1.120,  0.080)),
        ("Socket_Rider","Spine",       ( 0.000, 1.290,  0.040)),
        ("Chest",       "Spine",       ( 0.000, 1.100,  0.260)),
        ("Neck1",       "Chest",       ( 0.000, 1.240,  0.380)),
        ("Neck2",       "Neck1",       ( 0.000, 1.540,  0.420)),
        ("Neck3",       "Neck2",       ( 0.000, 1.780,  0.400)),
        ("Head",        "Neck3",       ( 0.000, 1.885,  0.440)),
        ("Jaw",         "Head",        ( 0.000, 1.855,  0.480)),
        ("Tail1",       "Pelvis",      ( 0.000, 0.980, -0.340)),
        ("LegL_Thigh",  "Pelvis",      ( 0.145, 0.980, -0.060)),
        ("LegL_Tibia",  "LegL_Thigh",  ( 0.150, 0.660, -0.140)),
        ("LegL_Tarsus", "LegL_Tibia",  ( 0.145, 0.340, -0.020)),
        ("LegL_Foot",   "LegL_Tarsus", ( 0.145, 0.040,  0.020)),
        ("LegR_Thigh",  "Pelvis",      (-0.145, 0.980, -0.060)),
        ("LegR_Tibia",  "LegR_Thigh",  (-0.150, 0.660, -0.140)),
        ("LegR_Tarsus", "LegR_Tibia",  (-0.145, 0.340, -0.020)),
        ("LegR_Foot",   "LegR_Tarsus", (-0.145, 0.040,  0.020)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)

    # Shaggy drooping marsh-emu teardrop body (`y = 0.84..1.28`) + slate-blue bare S-neck reaching 1.95 m H!
    body_pts = catmull_rom([
        [0.0, 0.86, -0.46, 0.085, 0.095],
        [0.0, 0.98, -0.28, 0.215, 0.210],
        [0.0, 1.07, -0.02, 0.265, 0.235],
        [0.0, 1.08,  0.22, 0.235, 0.215],
        [0.0, 1.15,  0.36, 0.125, 0.130],
    ], 18)
    acc.add_tube(body_pts[:, :3], body_pts[:, 3:5], lambda s: chain_w(s, ["Tail1", "Pelvis", "Spine", "Chest", "Neck1"]),
                 "marsh_emu_plumage", sub_v=(0.04, 0.58), n_seg=16)

    neck_pts = catmull_rom([
        [0.0, 1.18, 0.37, 0.072, 0.076],
        [0.0, 1.44, 0.42, 0.052, 0.056],
        [0.0, 1.72, 0.40, 0.046, 0.048],
        [0.0, 1.89, 0.44, 0.054, 0.060],  # Crown 1.89+0.06 = 1.950 m!
        [0.0, 1.88, 0.51, 0.036, 0.038],
    ], 16)
    acc.add_tube(neck_pts[:, :3], neck_pts[:, 3:5], lambda s: chain_w(s, ["Neck1", "Neck2", "Neck3", "Head", "Head"]),
                 "marsh_emu_plumage", sub_v=(0.66, 0.96), n_seg=12)
    # Broad flat ratite bill + eyes
    acc.add_tube([[0.0, 1.875, 0.49], [0.0, 1.862, 0.60]], [[0.030, 0.015], [0.014, 0.006]], "Head", "keratin_beak_eyes", sub_v=(0.04, 0.45), n_seg=8)
    acc.add_tube([[0.0, 1.852, 0.48], [0.0, 1.846, 0.58]], [[0.025, 0.010], [0.011, 0.004]], "Jaw", "keratin_beak_eyes", sub_v=(0.04, 0.45), n_seg=6)
    for sx in (-1.0, 1.0):
        acc.add_ellipsoid([sx * 0.048, 1.895, 0.465], [0.013, 0.015, 0.016], "Head", "keratin_beak_eyes", sub_v=(0.56, 0.96), n_lat=6, n_lon=8)
    _add_ratite_leg(acc, jmap, "LegL",  1.0, "marsh_emu_plumage", (0.04, 0.58), (0.66, 0.96), n_toes=3)
    _add_ratite_leg(acc, jmap, "LegR", -1.0, "marsh_emu_plumage", (0.04, 0.58), (0.66, 0.96), n_toes=3)

    # `Slot_Tack_TabistiScout` (Zero-salvage tocapu & reed scout saddle, knee rolls, reed dart quiver & brass spyglass)
    w_em = lambda p: spine_blend_4(float(p[2]), (-0.18, 0.06, 0.24))
    t_sc = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)
    t_sc.add_saddle_blanket((-0.24, 0.26), lambda z: 1.31 - 0.12 * z * z, lambda z: 0.275 - 0.04 * abs(z), 0.26, w_em, "tabisti_abyss_weave", sub_v=(0.04, 0.48))
    for sx in (-1.0, 1.0):
        t_sc.add_tube([[sx * 0.24, 1.24, -0.14], [sx * 0.24, 1.27, 0.18]], [[0.038, 0.045], [0.038, 0.045]], w_em, "bronze_tinmirror_lth", sub_v=(0.68, 0.96), n_seg=8)
    t_sc.add_lathe([0.28, 1.15, -0.06], [0.1, 0.85, -0.45], [(0.002, -0.20), (0.048, -0.20), (0.054, 0.20), (0.002, 0.20)], w_em, "tabisti_abyss_weave", sub_v=(0.56, 0.96), n_seg=10)
    t_sc.add_lathe([-0.28, 1.16, 0.04], [0.0, 0.2, 1.0], [(0.002, -0.16), (0.028, -0.16), (0.022, 0.16), (0.002, 0.16)], w_em, "bronze_tinmirror_lth", sub_v=(0.04, 0.32), n_seg=10)

    return {
        "name": "abyss_marsh_emu",
        "kind": "ratite",
        "bones": bones,
        "sockets": ["Socket_Rider"],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {"Slot_Tack_TabistiScout": t_sc.finalize()},
        "hitch": None,
        "walk_speed": 2.10,
    }


def build_outlands_pack_ostrich() -> Dict[str, Any]:
    """4. `outlands_pack_ostrich` (2.25 m H, `Socket_Rider`, SunriseSaffron / SunsetPurple / HowlRelaySaddle, `couch_fold_legs` & `rise`; STRICTLY 0 GOLDEN FEATHERS!)."""
    bones = [
        ("Pelvis",      None,          ( 0.000, 1.220, -0.080)),
        ("Spine",       "Pelvis",      ( 0.000, 1.300,  0.100)),
        ("Socket_Rider","Spine",       ( 0.000, 1.490,  0.050)),
        ("Chest",       "Spine",       ( 0.000, 1.280,  0.300)),
        ("Neck1",       "Chest",       ( 0.000, 1.440,  0.440)),
        ("Neck2",       "Neck1",       ( 0.000, 1.800,  0.480)),
        ("Neck3",       "Neck2",       ( 0.000, 2.060,  0.460)),
        ("Head",        "Neck3",       ( 0.000, 2.180,  0.500)),
        ("Jaw",         "Head",        ( 0.000, 2.145,  0.545)),
        ("Tail1",       "Pelvis",      ( 0.000, 1.220, -0.380)),
        ("WingL_Plume", "Chest",       ( 0.260, 1.260,  0.140)),
        ("WingR_Plume", "Chest",       (-0.260, 1.260,  0.140)),
        ("LegL_Thigh",  "Pelvis",      ( 0.165, 1.150, -0.060)),
        ("LegL_Tibia",  "LegL_Thigh",  ( 0.170, 0.780, -0.160)),
        ("LegL_Tarsus", "LegL_Tibia",  ( 0.165, 0.390, -0.020)),
        ("LegL_Foot",   "LegL_Tarsus", ( 0.165, 0.045,  0.030)),
        ("LegR_Thigh",  "Pelvis",      (-0.165, 1.150, -0.060)),
        ("LegR_Tibia",  "LegR_Thigh",  (-0.170, 0.780, -0.160)),
        ("LegR_Tarsus", "LegR_Tibia",  (-0.165, 0.390, -0.020)),
        ("LegR_Foot",   "LegR_Tarsus", (-0.165, 0.045,  0.030)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)

    # Jet-black body plumage + snow-white wing/tail plumes (`ostrich_bw_plumage` — 0.00 golden feathers!)
    body_pts = catmull_rom([
        [0.0, 1.18, -0.44, 0.110, 0.115],
        [0.0, 1.24, -0.24, 0.255, 0.240],
        [0.0, 1.30,  0.04, 0.305, 0.275],
        [0.0, 1.29,  0.28, 0.270, 0.250],
        [0.0, 1.36,  0.42, 0.140, 0.145],
    ], 18)
    acc.add_tube(body_pts[:, :3], body_pts[:, 3:5], lambda s: chain_w(s, ["Tail1", "Pelvis", "Spine", "Chest", "Neck1"]),
                 "ostrich_bw_plumage", sub_v=(0.04, 0.44), n_seg=16)
    # Fluffy snow-white tail fan & flank wing plumes (`sub_v=(0.50, 0.72)` = pure white!)
    acc.add_ellipsoid([0.0, 1.22, -0.48], [0.16, 0.13, 0.18], "Tail1", "ostrich_bw_plumage", sub_v=(0.50, 0.72), n_lat=8, n_lon=10, rot3=rot_x(-0.35))
    for sx, wb in ((1.0, "WingL_Plume"), (-1.0, "WingR_Plume")):
        acc.add_ellipsoid([sx * 0.29, 1.21, 0.04], [0.065, 0.15, 0.24], wb, "ostrich_bw_plumage", sub_v=(0.50, 0.72), n_lat=8, n_lon=12, rot3=rot_z(-sx * 0.14))

    # Tall rose-tan bare ostrich S-neck reaching exact 2.25 m crown!
    neck_pts = catmull_rom([
        [0.0, 1.40, 0.43, 0.080, 0.084],
        [0.0, 1.72, 0.48, 0.056, 0.060],
        [0.0, 2.02, 0.46, 0.050, 0.052],
        [0.0, 2.185, 0.50, 0.060, 0.065], # 2.185 + 0.065 = 2.250 m!
        [0.0, 2.175, 0.58, 0.040, 0.042],
    ], 16)
    acc.add_tube(neck_pts[:, :3], neck_pts[:, 3:5], lambda s: chain_w(s, ["Neck1", "Neck2", "Neck3", "Head", "Head"]),
                 "ostrich_bw_plumage", sub_v=(0.78, 0.96), n_seg=12)
    acc.add_tube([[0.0, 2.165, 0.56], [0.0, 2.150, 0.68]], [[0.036, 0.016], [0.020, 0.007]], "Head", "keratin_beak_eyes", sub_v=(0.04, 0.45), n_seg=8)
    acc.add_tube([[0.0, 2.140, 0.55], [0.0, 2.132, 0.66]], [[0.030, 0.011], [0.016, 0.005]], "Jaw", "keratin_beak_eyes", sub_v=(0.04, 0.45), n_seg=6)
    for sx in (-1.0, 1.0):
        acc.add_ellipsoid([sx * 0.054, 2.190, 0.53], [0.016, 0.018, 0.019], "Head", "keratin_beak_eyes", sub_v=(0.56, 0.96), n_lat=6, n_lon=8)
    _add_ratite_leg(acc, jmap, "LegL",  1.0, "ostrich_bw_plumage", (0.04, 0.44), (0.78, 0.96), n_toes=2)
    _add_ratite_leg(acc, jmap, "LegR", -1.0, "ostrich_bw_plumage", (0.04, 0.44), (0.78, 0.96), n_toes=2)

    w_os = lambda p: spine_blend_4(float(p[2]), (-0.20, 0.08, 0.28))

    # Tack 1: `Slot_Tack_SunriseSaffronPack` (Coyote lichen-saffron kilim + juniper pack-frame + turquoise ore boxes & ostrich-egg spout flasks; 0 golden feathers!)
    t_saf = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)
    t_saf.add_saddle_blanket((-0.28, 0.30), lambda z: 1.56 - 0.14 * z * z, lambda z: 0.315 - 0.03 * abs(z), 0.32, w_os, "coyote_saffron_kilim", sub_v=(0.04, 0.52))
    for za in (-0.18, 0.20):
        t_saf.add_torus([0.0, 1.48, za], [0.0, 0.0, 1.0], 0.28, 0.022, w_os, "wood_lacquer_gourd", sub_v=(0.56, 0.96), arc0=0.05 * math.pi, arc1=0.95 * math.pi)
    for sx in (-1.0, 1.0):
        t_saf.add_box([sx * 0.35, 1.34, -0.02], [0.085, 0.11, 0.20], w_os, "coyote_purple_turq", sub_v=(0.58, 0.96), rot3=rot_z(-sx * 0.15))
        t_saf.add_ellipsoid([sx * 0.34, 1.36, 0.18], [0.072, 0.095, 0.072], w_os, "coyote_saffron_kilim", sub_v=(0.62, 0.96), n_lat=8, n_lon=10)

    # Tack 2: `Slot_Tack_SunsetPurplePack` (Royal Sunset-Purple wool kilim + turquoise mosaic border + corded dye bales & bronze tally rings; 0 golden feathers!)
    t_pur = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)
    t_pur.add_saddle_blanket((-0.28, 0.30), lambda z: 1.56 - 0.14 * z * z, lambda z: 0.315 - 0.03 * abs(z), 0.34, w_os, "coyote_purple_turq", sub_v=(0.04, 0.52))
    for sx in (-1.0, 1.0):
        t_pur.add_ellipsoid([sx * 0.36, 1.35, 0.02], [0.105, 0.135, 0.22], w_os, "coyote_purple_turq", sub_v=(0.04, 0.52), n_lat=8, n_lon=12, rot3=rot_z(-sx * 0.16))
        t_pur.add_torus([sx * 0.36, 1.35, -0.08], [0.0, 0.0, 1.0], 0.115, 0.014, w_os, "bronze_tinmirror_lth", sub_v=(0.04, 0.32), n_maj=12, n_min=5)
        t_pur.add_torus([sx * 0.36, 1.35,  0.12], [0.0, 0.0, 1.0], 0.115, 0.014, w_os, "bronze_tinmirror_lth", sub_v=(0.04, 0.32), n_maj=12, n_min=5)

    # Tack 3: `Slot_Tack_HowlRelaySaddle` (Digitigrade courier saddle + turquoise-bronze pommel + carved Ham contour cylinder & bronze horn; 0 golden feathers!)
    t_hwl = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)
    t_hwl.add_saddle_blanket((-0.24, 0.28), lambda z: 1.555 - 0.14 * z * z, lambda z: 0.31 - 0.03 * abs(z), 0.26, w_os, "bronze_tinmirror_lth", sub_v=(0.68, 0.96))
    t_hwl.add_torus([0.0, 1.50, 0.22], [0.0, 0.0, 1.0], 0.26, 0.024, w_os, "bronze_tinmirror_lth", sub_v=(0.04, 0.32), arc0=0.10 * math.pi, arc1=0.90 * math.pi)
    t_hwl.add_lathe([0.32, 1.38, -0.06], [0.0, 0.25, 1.0], [(0.002, -0.18), (0.040, -0.18), (0.040, 0.18), (0.002, 0.18)], w_os, "wood_lacquer_gourd", sub_v=(0.56, 0.96), n_seg=10)
    t_hwl.add_torus([-0.32, 1.36, 0.08], [-1.0, 0.2, 0.0], 0.095, 0.022, w_os, "bronze_tinmirror_lth", sub_v=(0.04, 0.32), n_maj=12, n_min=6)

    return {
        "name": "outlands_pack_ostrich",
        "kind": "ostrich",
        "bones": bones,
        "sockets": ["Socket_Rider"],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {
            "Slot_Tack_SunriseSaffronPack": t_saf.finalize(),
            "Slot_Tack_SunsetPurplePack": t_pur.finalize(),
            "Slot_Tack_HowlRelaySaddle": t_hwl.finalize(),
        },
        "hitch": None,
        "walk_speed": 2.45,
    }


def build_outlands_runnerbird() -> Dict[str, Any]:
    """5. `outlands_runnerbird` (1.15 m sacred cursorial Trickster roadrunner bird, 0 tack)."""
    bones = [
        ("Pelvis",      None,          ( 0.000, 0.360, -0.040)),
        ("Spine",       "Pelvis",      ( 0.000, 0.390,  0.080)),
        ("Chest",       "Spine",       ( 0.000, 0.410,  0.190)),
        ("Neck1",       "Chest",       ( 0.000, 0.470,  0.260)),
        ("Head",        "Neck1",       ( 0.000, 0.545,  0.320)),
        ("Jaw",         "Head",        ( 0.000, 0.525,  0.365)),
        ("Crest",       "Head",        ( 0.000, 0.580,  0.295)),
        ("Tail1",       "Pelvis",      ( 0.000, 0.375, -0.160)),
        ("Tail2",       "Tail1",       ( 0.000, 0.410, -0.380)),
        ("Tail3",       "Tail2",       ( 0.000, 0.445, -0.600)),
        ("WingL",       "Chest",       ( 0.095, 0.410,  0.140)),
        ("WingR",       "Chest",       (-0.095, 0.410,  0.140)),
        ("LegL_Thigh",  "Pelvis",      ( 0.068, 0.340, -0.030)),
        ("LegL_Tibia",  "LegL_Thigh",  ( 0.070, 0.220, -0.075)),
        ("LegL_Tarsus", "LegL_Tibia",  ( 0.068, 0.110, -0.010)),
        ("LegL_Foot",   "LegL_Tarsus", ( 0.068, 0.018,  0.015)),
        ("LegR_Thigh",  "Pelvis",      (-0.068, 0.340, -0.030)),
        ("LegR_Tibia",  "LegR_Thigh",  (-0.070, 0.220, -0.075)),
        ("LegR_Tarsus", "LegR_Tibia",  (-0.068, 0.110, -0.010)),
        ("LegR_Foot",   "LegR_Tarsus", (-0.068, 0.018,  0.015)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)

    # Streamlined horizontal cursorial roadrunner body + long graduated tail (`z = -0.66 .. +0.49` -> 1.15 m L!)
    body_pts = catmull_rom([
        [0.0, 0.37, -0.17, 0.055, 0.058],
        [0.0, 0.38, -0.04, 0.092, 0.095],
        [0.0, 0.40,  0.11, 0.098, 0.102],
        [0.0, 0.43,  0.22, 0.078, 0.082],
        [0.0, 0.50,  0.29, 0.048, 0.052],
        [0.0, 0.55,  0.34, 0.045, 0.046],
        [0.0, 0.54,  0.40, 0.028, 0.028],
    ], 18)
    acc.add_tube(body_pts[:, :3], body_pts[:, 3:5], lambda s: chain_w(s, ["Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Head", "Head"]),
                 "runnerbird_plumage", sub_v=(0.04, 0.68), n_seg=14)
    # Long decurved Trickster roadrunner bill + upright ragged occipital crest (`Crest`)
    acc.add_tube([[0.0, 0.542, 0.39], [0.0, 0.532, 0.45], [0.0, 0.515, 0.49]], [[0.018, 0.016], [0.011, 0.010], [0.003, 0.003]], "Head", "keratin_beak_eyes", sub_v=(0.04, 0.45), n_seg=8)
    acc.add_tube([[0.0, 0.525, 0.38], [0.0, 0.512, 0.47]], [[0.014, 0.010], [0.003, 0.003]], "Jaw", "keratin_beak_eyes", sub_v=(0.04, 0.45), n_seg=6)
    for k_c in range(4):
        ang_c = -0.35 - 0.18 * k_c
        p_c0 = np.array([0.0, 0.575, 0.315 - 0.014 * k_c])
        p_c1 = p_c0 + np.array([0.0, 0.095 * math.cos(ang_c), 0.095 * math.sin(ang_c)])
        acc.add_tube([p_c0, p_c1], [[0.012, 0.007], [0.004, 0.003]], "Crest", "runnerbird_plumage", sub_v=(0.04, 0.55), n_seg=6)
    # Long 5-feather counterbalancing roadrunner tail (`Tail1..3` out to z = -0.66 m)
    for k_t in range(-2, 3):
        p_t0 = np.array([k_t * 0.012, 0.375, -0.15])
        p_t1 = np.array([k_t * 0.022, 0.415, -0.40])
        p_t2 = np.array([k_t * 0.028, 0.455 - 0.008 * abs(k_t), -0.66 + 0.025 * abs(k_t)])
        acc.add_tube([p_t0, p_t1, p_t2], [[0.020, 0.006], [0.028, 0.005], [0.018, 0.003]],
                     lambda u: chain_w(u, ["Tail1", "Tail2", "Tail3"]), "runnerbird_plumage", sub_v=(0.04, 0.68), n_seg=6)
    for sx, wb in ((1.0, "WingL"), (-1.0, "WingR")):
        acc.add_ellipsoid([sx * 0.098, 0.395, 0.05], [0.026, 0.068, 0.155], wb, "runnerbird_plumage", sub_v=(0.04, 0.68), n_lat=7, n_lon=10, rot3=rot_x(0.12))
        acc.add_ellipsoid([sx * 0.038, 0.552, 0.355], [0.008, 0.010, 0.011], "Head", "keratin_beak_eyes", sub_v=(0.56, 0.96), n_lat=6, n_lon=8)
    for sx, pre in ((1.0, "LegL"), (-1.0, "LegR")):
        pt, pti, pta, pft = jmap[f"{pre}_Thigh"], jmap[f"{pre}_Tibia"], jmap[f"{pre}_Tarsus"], jmap[f"{pre}_Foot"]
        acc.add_tube([pt, pti, pta, pft], [[0.040, 0.045], [0.022, 0.024], [0.013, 0.014], [0.012, 0.013]],
                     lambda u, b0=f"{pre}_Thigh", b1=f"{pre}_Tibia", b2=f"{pre}_Tarsus", b3=f"{pre}_Foot": chain_w(u, [b0, b1, b2, b3]),
                     "runnerbird_plumage", sub_v=(0.72, 0.96), n_seg=8)
        for dx_f, dz_f in ((0.016 * sx, 0.065), (-0.014 * sx, 0.062), (0.014 * sx, -0.048), (-0.012 * sx, -0.045)):
            acc.add_tube([[pft[0], 0.012, pft[2]], [pft[0] + dx_f, 0.002, pft[2] + dz_f]], [[0.008, 0.007], [0.003, 0.003]], f"{pre}_Foot", "keratin_beak_eyes", sub_v=(0.04, 0.45), n_seg=6)

    return {
        "name": "outlands_runnerbird",
        "kind": "runnerbird",
        "bones": bones,
        "sockets": [],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {},
        "hitch": None,
        "walk_speed": 2.35,
    }


def build_outlands_goldbird_phoenix() -> Dict[str, Any]:
    """6. `outlands_goldbird_phoenix` (2.60 m wingspan taboo cliff-ledge golden bird, STRICTLY 0 tack)."""
    bones = [
        ("Pelvis",          None,             ( 0.000, 0.380, -0.050)),
        ("Spine",           "Pelvis",         ( 0.000, 0.450,  0.070)),
        ("Chest",           "Spine",          ( 0.000, 0.530,  0.170)),
        ("Neck1",           "Chest",          ( 0.000, 0.620,  0.230)),
        ("Neck2",           "Neck1",          ( 0.000, 0.710,  0.270)),
        ("Head",            "Neck2",          ( 0.000, 0.785,  0.310)),
        ("Jaw",             "Head",           ( 0.000, 0.755,  0.355)),
        ("Tail1",           "Pelvis",         ( 0.000, 0.355, -0.180)),
        ("Tail2",           "Tail1",          ( 0.000, 0.310, -0.460)),
        ("Tail3",           "Tail2",          ( 0.000, 0.285, -0.780)),
        ("WingL_Shoulder",  "Chest",          ( 0.130, 0.545,  0.130)),
        ("WingL_Elbow",     "WingL_Shoulder", ( 0.440, 0.560,  0.090)),
        ("WingL_Wrist",     "WingL_Elbow",    ( 0.800, 0.570,  0.120)),
        ("WingL_Primaries", "WingL_Wrist",    ( 1.040, 0.570,  0.100)),
        ("WingR_Shoulder",  "Chest",          (-0.130, 0.545,  0.130)),
        ("WingR_Elbow",     "WingR_Shoulder", (-0.440, 0.560,  0.090)),
        ("WingR_Wrist",     "WingR_Elbow",    (-0.800, 0.570,  0.120)),
        ("WingR_Primaries", "WingR_Wrist",    (-1.040, 0.570,  0.100)),
        ("LegL_Thigh",      "Pelvis",         ( 0.082, 0.340, -0.030)),
        ("LegL_Tarsus",     "LegL_Thigh",     ( 0.082, 0.170, -0.050)),
        ("LegL_Foot",       "LegL_Tarsus",    ( 0.082, 0.022,  0.000)),
        ("LegR_Thigh",      "Pelvis",         (-0.082, 0.340, -0.030)),
        ("LegR_Tarsus",     "LegR_Thigh",     (-0.082, 0.170, -0.050)),
        ("LegR_Foot",       "LegR_Tarsus",    (-0.082, 0.022,  0.000)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)

    body_pts = catmull_rom([
        [0.0, 0.35, -0.18, 0.075, 0.072],
        [0.0, 0.41, -0.04, 0.135, 0.130],
        [0.0, 0.51,  0.11, 0.155, 0.152],
        [0.0, 0.60,  0.22, 0.115, 0.118],
        [0.0, 0.70,  0.27, 0.068, 0.072],
        [0.0, 0.785, 0.31, 0.056, 0.058],
        [0.0, 0.775, 0.37, 0.036, 0.038],
    ], 18)
    acc.add_tube(body_pts[:, :3], body_pts[:, 3:5], lambda s: chain_w(s, ["Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head"]),
                 "goldbird_plumage", sub_v=(0.04, 0.68), n_seg=14)
    # Swept solar-gold phoenix crown plumes + curved eagle-beak
    for sx_p, dy_p, dz_p in ((0.0, 0.14, -0.16), (0.028, 0.12, -0.15), (-0.028, 0.12, -0.15)):
        p_c0 = np.array([sx_p * 0.4, 0.825, 0.30])
        acc.add_tube([p_c0, p_c0 + np.array([sx_p, dy_p * 0.6, dz_p * 0.5]), p_c0 + np.array([sx_p * 1.3, dy_p, dz_p])],
                     [[0.013, 0.007], [0.010, 0.005], [0.003, 0.002]], "Head", "goldbird_plumage", sub_v=(0.65, 0.96), n_seg=6)
    acc.add_tube([[0.0, 0.775, 0.36], [0.0, 0.765, 0.43], [0.0, 0.735, 0.455]], [[0.024, 0.022], [0.014, 0.015], [0.003, 0.004]], "Head", "keratin_beak_eyes", sub_v=(0.04, 0.45), n_seg=8)
    acc.add_tube([[0.0, 0.752, 0.355], [0.0, 0.742, 0.425]], [[0.016, 0.012], [0.006, 0.005]], "Jaw", "keratin_beak_eyes", sub_v=(0.04, 0.45), n_seg=6)
    for sx in (-1.0, 1.0):
        acc.add_ellipsoid([sx * 0.044, 0.790, 0.335], [0.010, 0.012, 0.013], "Head", "keratin_beak_eyes", sub_v=(0.56, 0.96), n_lat=6, n_lon=8)

    # Flowing 5-plume lyre tail-train (`Tail1..3`)
    for k_f in range(-2, 3):
        p0 = np.array([k_f * 0.020, 0.35, -0.17])
        p1 = np.array([k_f * 0.045, 0.31, -0.48])
        p2 = np.array([k_f * 0.075, 0.28 + 0.03 * abs(k_f), -0.84 + 0.05 * abs(k_f)])
        acc.add_tube([p0, p1, p2], [[0.026, 0.007], [0.036, 0.006], [0.016, 0.003]],
                     lambda u: chain_w(u, ["Tail1", "Tail2", "Tail3"]), "goldbird_plumage", sub_v=(0.15, 0.95), n_seg=6)

    # 2.60 m golden wings (`x = -1.300 .. +1.300 m` exact!)
    for s, side in ((1.0, "WingL"), (-1.0, "WingR")):
        wb = [f"{side}_Shoulder", f"{side}_Elbow", f"{side}_Wrist", f"{side}_Primaries"]
        def wing_w(x_abs: float, wb_l=wb):
            if x_abs < 0.16:
                u = float(smoothstep(0.09, 0.16, x_abs)); return {"Chest": 1.0 - u, wb_l[0]: u}
            if x_abs < 0.44:
                u = float(smoothstep(0.16, 0.44, x_abs)); return {wb_l[0]: 1.0 - u, wb_l[1]: u}
            if x_abs < 0.80:
                u = float(smoothstep(0.44, 0.80, x_abs)); return {wb_l[1]: 1.0 - u, wb_l[2]: u}
            u = float(smoothstep(0.80, 1.06, x_abs)); return {wb_l[2]: 1.0 - u, wb_l[3]: u}

        lead = catmull_rom([[s * 0.13, 0.545, 0.13], [s * 0.44, 0.565, 0.09], [s * 0.80, 0.575, 0.12], [s * 1.06, 0.575, 0.10]], 12)
        acc.add_tube(lead, [[0.040, 0.032]] * 12, lambda _: (lambda _, pt: wing_w(abs(float(pt[0])))), "goldbird_plumage", sub_v=(0.04, 0.55), n_seg=8)
        xs = np.linspace(0.13, 1.07, 14)
        cs = np.linspace(0.0, 1.0, 7)
        for is_under in (False, True):
            Pw = np.zeros((len(xs), len(cs), 3), dtype=np.float64)
            UVw = np.zeros((len(xs), len(cs), 2), dtype=np.float64)
            Wgw = []
            for ix, xv in enumerate(xs):
                ux = (xv - 0.13) / 0.94
                chord = 0.39 * (1.0 - 0.34 * (ux ** 1.4))
                Wgw.append([wing_w(float(xv))] * len(cs))
                for ic, cv in enumerate(cs):
                    camber = 0.020 * math.sin(math.pi * cv)
                    thk = (-0.010 if is_under else 0.006) * (1.0 - 0.65 * cv)
                    Pw[ix, ic] = np.array([s * xv, 0.55 + 0.025 * math.sin(2.0 * ux) + camber + thk, 0.12 - cv * chord])
                    UVw[ix, ic] = acc.map_uv("goldbird_plumage", ux, cv, sub_v=(0.04, 0.94))
            acc.add_grid(Pw, UVw, Wgw, closed_u=False, flip=((s > 0) ^ is_under))

        p_wr = np.array([s * 1.04, 0.575, 0.10])
        for dx_f, dz_f, dy_f in ((0.24, 0.06, 0.02), (0.258, 0.01, 0.028), (0.245, -0.05, 0.018), (0.22, -0.11, 0.006), (0.185, -0.17, -0.008)):
            p_tp = p_wr + np.array([s * dx_f, dy_f, dz_f])
            acc.add_tube([p_wr, 0.5 * (p_wr + p_tp) + np.array([0.0, 0.008, 0.0]), p_tp],
                         [[0.018, 0.005], [0.022, 0.004], [0.008, 0.002]], wb[3], "goldbird_plumage", sub_v=(0.55, 0.96), n_seg=6)

    for s, pre in ((1.0, "LegL"), (-1.0, "LegR")):
        pt, pta, pft = jmap[f"{pre}_Thigh"], jmap[f"{pre}_Tarsus"], jmap[f"{pre}_Foot"]
        acc.add_tube([pt, pta, pft], [[0.048, 0.054], [0.020, 0.022], [0.015, 0.016]],
                     lambda u, b0=f"{pre}_Thigh", b1=f"{pre}_Tarsus", b2=f"{pre}_Foot": chain_w(u, [b0, b1, b2]),
                     "goldbird_plumage", sub_v=(0.04, 0.65), n_seg=8)
        for tx_d, tz_d in ((0.0, 0.075), (s * 0.032, 0.068), (-s * 0.030, 0.068), (0.0, -0.050)):
            acc.add_tube([[pft[0], 0.014, pft[2]], [pft[0] + tx_d, 0.002, pft[2] + tz_d]], [[0.010, 0.009], [0.003, 0.003]], f"{pre}_Foot", "keratin_beak_eyes", sub_v=(0.04, 0.45), n_seg=6)

    return {
        "name": "outlands_goldbird_phoenix",
        "kind": "phoenix",
        "bones": bones,
        "sockets": [],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {},
        "hitch": None,
        "walk_speed": 3.40,
    }


def build_wild_desert_coyote() -> Dict[str, Any]:
    """7. `wild_desert_coyote` (1.15 x 0.58 m, `walk`, `trot`, `howl_sit`, `stalk_crouch`, `bite_lunge`)."""
    bones = [
        ("Pelvis",       None,           ( 0.000, 0.395, -0.220)),
        ("Spine",        "Pelvis",       ( 0.000, 0.405, -0.010)),
        ("Chest",        "Spine",        ( 0.000, 0.400,  0.190)),
        ("Neck1",        "Chest",        ( 0.000, 0.445,  0.275)),
        ("Head",         "Neck1",        ( 0.000, 0.495,  0.355)),
        ("Jaw",          "Head",         ( 0.000, 0.460,  0.395)),
        ("EarL",         "Head",         ( 0.046, 0.530,  0.335)),
        ("EarR",         "Head",         (-0.046, 0.530,  0.335)),
        ("Tail1",        "Pelvis",       ( 0.000, 0.395, -0.320)),
        ("Tail2",        "Tail1",        ( 0.000, 0.315, -0.470)),
        ("Tail3",        "Tail2",        ( 0.000, 0.235, -0.610)),
        ("FrontL_Upper", "Chest",        ( 0.076, 0.350,  0.200)),
        ("FrontL_Lower", "FrontL_Upper", ( 0.074, 0.180,  0.195)),
        ("FrontL_Foot",  "FrontL_Lower", ( 0.074, 0.025,  0.215)),
        ("FrontR_Upper", "Chest",        (-0.076, 0.350,  0.200)),
        ("FrontR_Lower", "FrontR_Upper", (-0.074, 0.180,  0.195)),
        ("FrontR_Foot",  "FrontR_Lower", (-0.074, 0.025,  0.215)),
        ("BackL_Upper",  "Pelvis",       ( 0.082, 0.360, -0.215)),
        ("BackL_Lower",  "BackL_Upper",  ( 0.080, 0.185, -0.265)),
        ("BackL_Foot",   "BackL_Lower",  ( 0.080, 0.025, -0.225)),
        ("BackR_Upper",  "Pelvis",       (-0.082, 0.360, -0.215)),
        ("BackR_Lower",  "BackR_Upper",  (-0.080, 0.185, -0.265)),
        ("BackR_Foot",   "BackR_Lower",  (-0.080, 0.025, -0.225)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)

    # Lean desert coyote torso, ruffed neck & narrow pointed snout (`z = -0.64 .. +0.51` -> 1.15 m L!)
    knots = [
        [0.0, 0.39, -0.32, 0.068, 0.074],
        [0.0, 0.40, -0.20, 0.095, 0.105],
        [0.0, 0.40, -0.02, 0.098, 0.112],
        [0.0, 0.40,  0.18, 0.108, 0.124],
        [0.0, 0.45,  0.28, 0.084, 0.090],
        [0.0, 0.50,  0.36, 0.068, 0.068],
        [0.0, 0.49,  0.44, 0.040, 0.042],
        [0.0, 0.48,  0.50, 0.022, 0.022],
    ]
    sp = catmull_rom(knots, 24)
    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_w(s, ["Pelvis", "Pelvis", "Spine", "Chest", "Neck1", "Head", "Head"]),
                 "coyote_pelage", sub_v=(0.04, 0.65), n_seg=14)
    # Articulated lower jaw + black nose + tall pointed coyote ears reaching exact y = 0.58 m!
    acc.add_tube([[0.0, 0.462, 0.375], [0.0, 0.456, 0.485]], [[0.032, 0.018], [0.015, 0.010]], "Jaw", "coyote_pelage", sub_v=(0.68, 0.96), n_seg=8)
    acc.add_ellipsoid([0.0, 0.485, 0.508], [0.014, 0.012, 0.012], "Head", "keratin_beak_eyes", sub_v=(0.04, 0.45), n_lat=6, n_lon=8)
    for sx, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        acc.add_ellipsoid([sx * 0.046, 0.508, 0.395], [0.010, 0.011, 0.012], "Head", "keratin_beak_eyes", sub_v=(0.56, 0.96), n_lat=6, n_lon=8)
        ep = jmap[eb]
        acc.add_tube([ep, ep + np.array([sx * 0.014, 0.032, -0.004]), ep + np.array([sx * 0.022, 0.052, -0.006])],
                     [[0.024, 0.014], [0.018, 0.010], [0.004, 0.003]], eb, "coyote_pelage", sub_v=(0.04, 0.60), n_seg=8)

    # Bushy bottle-brush desert coyote tail (`Tail1..3` out to z = -0.64 m)
    t_pts = catmull_rom([
        [0.0, 0.395, -0.32, 0.036, 0.038],
        [0.0, 0.340, -0.44, 0.056, 0.058],
        [0.0, 0.270, -0.55, 0.052, 0.054],
        [0.0, 0.215, -0.635, 0.020, 0.022],
    ], 12)
    acc.add_tube(t_pts[:, :3], t_pts[:, 3:5], lambda u: chain_w(u, ["Tail1", "Tail2", "Tail3"]), "coyote_pelage", sub_v=(0.04, 0.62), n_seg=10)

    # Slender digitigrade coyote legs & paws flush on y = 0.000 m
    for pre, pb in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        pu, pl, pf = jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]
        acc.add_tube([pu, pl, pf], [[0.046, 0.054], [0.026, 0.030], [0.018, 0.020]],
                     lambda u, b0=pb, b1=f"{pre}_Upper", b2=f"{pre}_Lower", b3=f"{pre}_Foot": chain_w(u, [b0, b1, b2, b3]),
                     "coyote_pelage", sub_v=(0.04, 0.65), n_seg=10)
        acc.add_ellipsoid([pf[0], 0.016, pf[2] + 0.020], [0.022, 0.016, 0.030], f"{pre}_Foot", "coyote_pelage", sub_v=(0.68, 0.96), n_lat=6, n_lon=8)

    return {
        "name": "wild_desert_coyote",
        "kind": "coyote",
        "bones": bones,
        "sockets": [],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {},
        "hitch": None,
        "walk_speed": 1.75,
    }


def build_abyss_flamingo() -> Dict[str, Any]:
    """8. `abyss_flamingo` (pink hyper-saline marsh bird, ~1.38 m H, `idle_wade`, `walk`, `flap`)."""
    bones = [
        ("Pelvis",         None,             ( 0.000, 0.780, -0.030)),
        ("Spine",          "Pelvis",         ( 0.000, 0.810,  0.050)),
        ("Chest",          "Spine",          ( 0.000, 0.830,  0.130)),
        ("Neck1",          "Chest",          ( 0.000, 0.920,  0.220)),
        ("Neck2",          "Neck1",          ( 0.000, 1.140,  0.170)),
        ("Neck3",          "Neck2",          ( 0.000, 1.310,  0.210)),
        ("Head",           "Neck3",          ( 0.000, 1.355,  0.265)),
        ("Jaw",            "Head",           ( 0.000, 1.325,  0.300)),
        ("Tail1",          "Pelvis",         ( 0.000, 0.760, -0.140)),
        ("WingL_Shoulder", "Chest",          ( 0.085, 0.835,  0.090)),
        ("WingL_Elbow",    "WingL_Shoulder", ( 0.280, 0.845,  0.050)),
        ("WingL_Wrist",    "WingL_Elbow",    ( 0.540, 0.850,  0.070)),
        ("WingR_Shoulder", "Chest",          (-0.085, 0.835,  0.090)),
        ("WingR_Elbow",    "WingR_Shoulder", (-0.280, 0.845,  0.050)),
        ("WingR_Wrist",    "WingR_Elbow",    (-0.540, 0.850,  0.070)),
        ("LegL_Thigh",     "Pelvis",         ( 0.058, 0.740, -0.020)),
        ("LegL_Tibia",     "LegL_Thigh",     ( 0.060, 0.440, -0.060)),
        ("LegL_Tarsus",    "LegL_Tibia",     ( 0.058, 0.180, -0.010)),
        ("LegL_Foot",      "LegL_Tarsus",    ( 0.058, 0.015,  0.015)),
        ("LegR_Thigh",     "Pelvis",         (-0.058, 0.740, -0.020)),
        ("LegR_Tibia",     "LegR_Thigh",     (-0.060, 0.440, -0.060)),
        ("LegR_Tarsus",    "LegR_Tibia",     (-0.058, 0.180, -0.010)),
        ("LegR_Foot",      "LegR_Tarsus",    (-0.058, 0.015,  0.015)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)

    # Plump oval coral-pink flamingo body + graceful S-curved neck + downward-bent filter bill
    body_pts = catmull_rom([
        [0.0, 0.75, -0.17, 0.055, 0.060],
        [0.0, 0.79, -0.04, 0.115, 0.118],
        [0.0, 0.82,  0.09, 0.122, 0.125],
        [0.0, 0.86,  0.19, 0.072, 0.076],
    ], 14)
    acc.add_tube(body_pts[:, :3], body_pts[:, 3:5], lambda s: chain_w(s, ["Tail1", "Pelvis", "Spine", "Chest"]),
                 "flamingo_plumage", sub_v=(0.04, 0.44), n_seg=14)
    neck_pts = catmull_rom([
        [0.0, 0.86, 0.19, 0.036, 0.038],
        [0.0, 0.94, 0.24, 0.025, 0.026],
        [0.0, 1.14, 0.16, 0.023, 0.024],
        [0.0, 1.31, 0.21, 0.023, 0.024],
        [0.0, 1.36, 0.265, 0.032, 0.034],
    ], 18)
    acc.add_tube(neck_pts[:, :3], neck_pts[:, 3:5], lambda s: chain_w(s, ["Chest", "Neck1", "Neck2", "Neck3", "Head"]),
                 "flamingo_plumage", sub_v=(0.04, 0.44), n_seg=10)
    # Characteristic sharply bent black-tipped flamingo filter-feeding bill
    bill_pts = catmull_rom([[0.0, 1.355, 0.285, 0.022, 0.024], [0.0, 1.345, 0.335, 0.020, 0.022], [0.0, 1.295, 0.365, 0.012, 0.014]], 8)
    acc.add_tube(bill_pts[:, :3], bill_pts[:, 3:5], "Head", "flamingo_plumage", sub_v=(0.50, 0.96), n_seg=8)
    acc.add_tube([[0.0, 1.33, 0.285], [0.0, 1.295, 0.348]], [[0.014, 0.012], [0.008, 0.008]], "Jaw", "keratin_beak_eyes", sub_v=(0.04, 0.45), n_seg=6)
    for sx in (-1.0, 1.0):
        acc.add_ellipsoid([sx * 0.028, 1.365, 0.275], [0.007, 0.008, 0.009], "Head", "keratin_beak_eyes", sub_v=(0.56, 0.96), n_lat=6, n_lon=8)

    # Articulated vermilion & black-tipped wings (folded cleanly at rest in `idle_wade`/`walk`, extended in `flap`/`fly`)
    for s, side in ((1.0, "WingL"), (-1.0, "WingR")):
        wb = [f"{side}_Shoulder", f"{side}_Elbow", f"{side}_Wrist"]
        xs = np.linspace(0.085, 0.68, 11)
        cs = np.linspace(0.0, 1.0, 6)
        for is_under in (False, True):
            Pw = np.zeros((len(xs), len(cs), 3), dtype=np.float64)
            UVw = np.zeros((len(xs), len(cs), 2), dtype=np.float64)
            Wgw = []
            for ix, xv in enumerate(xs):
                ux = (xv - 0.085) / 0.595
                chord = 0.24 * (1.0 - 0.35 * ux)
                wd = chain_w(ux, wb)
                Wgw.append([wd] * len(cs))
                for ic, cv in enumerate(cs):
                    thk = -0.007 if is_under else 0.005
                    Pw[ix, ic] = np.array([s * xv, 0.84 + 0.012 * math.sin(math.pi * cv) + thk, 0.09 - cv * chord])
                    vv = 0.86 if (cv > 0.65 or ux > 0.72) else 0.60
                    UVw[ix, ic] = acc.map_uv("flamingo_plumage", ux, vv, sub_v=(0.04, 0.96))
            acc.add_grid(Pw, UVw, Wgw, closed_u=False, flip=((s > 0) ^ is_under))

    # Ultra-slender pink wading stilt legs & webbed 3-toed brine-pan feet
    for s, pre in ((1.0, "LegL"), (-1.0, "LegR")):
        pt, pti, pta, pft = jmap[f"{pre}_Thigh"], jmap[f"{pre}_Tibia"], jmap[f"{pre}_Tarsus"], jmap[f"{pre}_Foot"]
        acc.add_tube([pt, pti, pta, pft], [[0.028, 0.030], [0.014, 0.015], [0.011, 0.012], [0.010, 0.011]],
                     lambda u, b0=f"{pre}_Thigh", b1=f"{pre}_Tibia", b2=f"{pre}_Tarsus", b3=f"{pre}_Foot": chain_w(u, [b0, b1, b2, b3]),
                     "flamingo_plumage", sub_v=(0.50, 0.72), n_seg=8)
        acc.add_box([pft[0], 0.006, pft[2] + 0.038], [0.036, 0.006, 0.046], f"{pre}_Foot", "flamingo_plumage", sub_v=(0.50, 0.72), bevel=0.35)

    return {
        "name": "abyss_flamingo",
        "kind": "flamingo",
        "bones": bones,
        "sockets": [],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {},
        "hitch": None,
        "walk_speed": 1.15,
    }


def build_abyss_frilled_lizard() -> Dict[str, Any]:
    """9. `abyss_frilled_lizard` (scarp ambient agamid lizard, ~0.88 m L, `idle_alert`, `scurry`, `frill_display`)."""
    bones = [
        ("Pelvis",       None,           ( 0.000, 0.145, -0.060)),
        ("Spine",        "Pelvis",       ( 0.000, 0.165,  0.050)),
        ("Chest",        "Spine",        ( 0.000, 0.185,  0.150)),
        ("Neck1",        "Chest",        ( 0.000, 0.225,  0.215)),
        ("Head",         "Neck1",        ( 0.000, 0.270,  0.270)),
        ("Jaw",          "Head",         ( 0.000, 0.245,  0.295)),
        ("Frill_L",      "Neck1",        ( 0.022, 0.255,  0.245)),
        ("Frill_R",      "Neck1",        (-0.022, 0.255,  0.245)),
        ("Tail1",        "Pelvis",       ( 0.000, 0.130, -0.140)),
        ("Tail2",        "Tail1",        ( 0.000, 0.095, -0.270)),
        ("Tail3",        "Tail2",        ( 0.000, 0.060, -0.400)),
        ("Tail4",        "Tail3",        ( 0.000, 0.032, -0.520)),
        ("FrontL_Upper", "Chest",        ( 0.058, 0.160,  0.150)),
        ("FrontL_Lower", "FrontL_Upper", ( 0.105, 0.085,  0.175)),
        ("FrontL_Foot",  "FrontL_Lower", ( 0.105, 0.016,  0.205)),
        ("FrontR_Upper", "Chest",        (-0.058, 0.160,  0.150)),
        ("FrontR_Lower", "FrontR_Upper", (-0.105, 0.085,  0.175)),
        ("FrontR_Foot",  "FrontR_Lower", (-0.105, 0.016,  0.205)),
        ("BackL_Upper",  "Pelvis",       ( 0.062, 0.135, -0.060)),
        ("BackL_Lower",  "BackL_Upper",  ( 0.115, 0.075, -0.090)),
        ("BackL_Foot",   "BackL_Lower",  ( 0.115, 0.016, -0.055)),
        ("BackR_Upper",  "Pelvis",       (-0.062, 0.135, -0.060)),
        ("BackR_Lower",  "BackR_Upper",  (-0.115, 0.075, -0.090)),
        ("BackR_Foot",   "BackR_Lower",  (-0.115, 0.016, -0.055)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2], dtype=np.float64) for b in bones}
    acc = Cluster2SkinnedBuilder(bnames, ABYSS_TILES)

    knots = [
        [0.0, 0.026, -0.54, 0.008, 0.010],
        [0.0, 0.058, -0.40, 0.018, 0.022],
        [0.0, 0.095, -0.26, 0.032, 0.036],
        [0.0, 0.135, -0.12, 0.052, 0.054],
        [0.0, 0.160,  0.02, 0.068, 0.062],
        [0.0, 0.185,  0.15, 0.062, 0.060],
        [0.0, 0.230,  0.22, 0.040, 0.042],
        [0.0, 0.275,  0.275, 0.042, 0.038],
        [0.0, 0.265,  0.340, 0.022, 0.020],
    ]
    sp = catmull_rom(knots, 26)
    acc.add_tube(sp[:, :3], sp[:, 3:5], lambda s: chain_w(s, ["Tail4", "Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Head"]),
                 "frilled_lizard_hide", sub_v=(0.04, 0.46), n_seg=12)
    acc.add_tube([[0.0, 0.248, 0.27], [0.0, 0.238, 0.335]], [[0.032, 0.014], [0.016, 0.008]], "Jaw", "frilled_lizard_hide", sub_v=(0.04, 0.46), n_seg=8)
    for sx in (-1.0, 1.0):
        acc.add_ellipsoid([sx * 0.036, 0.282, 0.295], [0.008, 0.010, 0.011], "Head", "keratin_beak_eyes", sub_v=(0.56, 0.96), n_lat=6, n_lon=8)

    # Pleated semi-circular neck frill halves (`Frill_L` & `Frill_R`): modeled swept slightly back so Y-rotation flares them into a full sun-disc!
    for s, fb in ((1.0, "Frill_L"), (-1.0, "Frill_R")):
        pivot = jmap[fb]
        angs_f = np.linspace(-0.72 * math.pi, 0.68 * math.pi, 11)
        rads_f = np.linspace(0.02, 0.155, 6)
        Pf = np.zeros((len(rads_f), len(angs_f), 3), dtype=np.float64)
        for ir, rv in enumerate(rads_f):
            for ia, av in enumerate(angs_f):
                pleat = 0.012 * math.sin(ia * 3.0) * (rv / 0.155)
                # Rest pose: draped backward at 62 deg along neck; `frill_display` rotates `Frill_L`/`Frill_R` outward around Y!
                local_v = rot_y(s * 1.08) @ np.array([s * rv * math.cos(av * 0.45), rv * math.sin(av * 0.65), pleat])
                Pf[ir, ia] = pivot + local_v
        acc.add_double_sheet(Pf, {fb: 0.88, "Neck1": 0.12}, "frilled_lizard_hide", sub_v=(0.54, 0.96), thick=0.005)

    for pre, pb in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        _add_saurian_limb(acc, [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
                          [[0.026, 0.028], [0.018, 0.020], [0.014, 0.016]], pb, [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"],
                          "frilled_lizard_hide", claw_len=0.024)

    return {
        "name": "abyss_frilled_lizard",
        "kind": "frilled_lizard",
        "bones": bones,
        "sockets": [],
        "mesh": acc.finalize(ground_snap=True),
        "tack_slots": {},
        "hitch": None,
        "walk_speed": 1.40,
    }


# ------------------------------------------------------------------------------
# 4B. Procedural Animation Synthesizers for All 9 Abyss & Outlands Species
# ------------------------------------------------------------------------------

def _ostrich_couch_pose(bnames: List[str], u_fold: float) -> Tuple[np.ndarray, Dict[str, np.ndarray]]:
    """Anatomical ratite backward-hock leg fold (`couch_fold_legs` u=0->1, `rise` u=1->0)."""
    u = float(np.clip(u_fold, 0.0, 1.0))
    w = float(smoothstep(0.0, 1.0, u))
    R = {nm: np.eye(3) for nm in bnames}
    # Standing Pelvis y=1.22 -> drops by -0.78 m so sternum & folded tarsometatarsi rest cleanly on ground!
    d_pos = np.array([0.0, -0.78 * w, -0.04 * w], dtype=np.float64)
    R["Pelvis"] = rot_x(0.10 * w)
    R["Spine"]  = rot_x(-0.08 * w)
    R["Neck1"]  = rot_x(0.18 * w)
    R["Neck2"]  = rot_x(-0.14 * w)
    R["Head"]   = rot_x(-0.06 * w)
    for pre in ("LegL", "LegR"):
        R[f"{pre}_Thigh"]  = rot_x(-0.92 * w)
        R[f"{pre}_Tibia"]  = rot_x(2.18 * w)
        R[f"{pre}_Tarsus"] = rot_x(-2.46 * w)
        R[f"{pre}_Foot"]   = rot_x(1.10 * w)
    return d_pos, R


def make_abyss_outlands_tracks(sp: Dict[str, Any], mode: str, dur: float, n_frames: int):
    times = np.linspace(0.0, dur, n_frames, dtype=np.float32)
    kind = sp["kind"]
    bnames = [b[0] for b in sp["bones"]]
    bset = set(bnames)
    p_rest = np.array(sp["bones"][0][2], dtype=np.float64)
    rots: Dict[str, List[np.ndarray]] = {nm: [] for nm in bnames}
    ptr: List[np.ndarray] = []
    loop = mode not in ("couch_fold_legs", "rise", "bite_lunge")

    for t in times:
        u = float(t) / max(dur, 1e-6)
        ul = u % 1.0
        a1, a2 = TAU * ul, TAU * 2.0 * ul
        R = {nm: np.eye(3) for nm in bnames}
        d_pos = np.zeros(3, dtype=np.float64)

        # --- Folded wings baseline for perched/walking winged birds (`phoenix`, `flamingo`) ---
        if kind in ("phoenix", "flamingo") and mode not in ("flap", "fly", "soar_glide"):
            for s, side in ((1.0, "WingL"), (-1.0, "WingR")):
                R[f"{side}_Shoulder"] = rot_y(s * 1.38) @ rot_z(-s * 0.48) @ rot_x(-0.14)
                R[f"{side}_Elbow"]    = rot_y(-s * 2.20) @ rot_z(s * 0.30)
                R[f"{side}_Wrist"]    = rot_y(s * 2.24) @ rot_z(-s * 0.14)

        if kind in ("lizard_quad", "frilled_lizard"):
            if mode == "frill_display" and kind == "frilled_lizard":
                env = float(smoothstep(0.08, 0.25, ul) * (1.0 - smoothstep(0.76, 0.94, ul)))
                bob = math.sin(TAU * 4.0 * ul) * env
                d_pos[1] = 0.025 * env
                R["Pelvis"]  = rot_x(-0.24 * env)
                R["Chest"]   = rot_x(-0.18 * env)
                R["Neck1"]   = rot_x(-0.12 * env + 0.08 * bob) @ rot_y(0.12 * math.sin(a2) * env)
                R["Head"]    = rot_x(0.14 * env - 0.06 * bob)
                R["Jaw"]     = rot_x(0.62 * env + 0.08 * bob)  # Wide threat gape!
                R["Frill_L"] = rot_y(-1.05 * env) @ rot_z(0.12 * bob)
                R["Frill_R"] = rot_y(+1.05 * env) @ rot_z(-0.12 * bob)
                for ti, tb in enumerate(("Tail1", "Tail2", "Tail3", "Tail4")):
                    R[tb] = rot_y(0.28 * env * math.sin(a2 - 0.5 * ti))
            elif mode in ("walk", "trot", "run", "scurry"):
                fast = mode in ("trot", "run", "scurry")
                amp = 0.46 if fast else 0.32
                lat = 0.20 if fast else 0.14
                d_pos[0] = (0.018 if kind == "lizard_quad" else 0.008) * math.sin(a1)
                d_pos[1] = (0.016 if fast else 0.008) * abs(math.sin(a1))
                R["Pelvis"] = rot_y(lat * math.sin(a1))
                R["Spine"]  = rot_y(-lat * 1.2 * math.sin(a1))
                R["Chest"]  = rot_y(lat * math.sin(a1))
                R["Neck1"]  = rot_y(-lat * 0.8 * math.sin(a1))
                R["Head"]   = rot_y(-lat * 0.4 * math.sin(a1))
                for ti, tb in enumerate(("Tail1", "Tail2", "Tail3", "Tail4")):
                    if tb in bset:
                        R[tb] = rot_y(-lat * 1.6 * math.sin(a1 - 0.55 * (ti + 1)))
                for pre, ph0 in (("FrontL", 0.0), ("BackR", 0.0), ("FrontR", 0.5), ("BackL", 0.5)):
                    ph = (ul + ph0) % 1.0
                    sw, lf = math.sin(TAU * ph), max(0.0, math.cos(TAU * ph))
                    R[f"{pre}_Upper"] = rot_y((1.0 if "L" in pre else -1.0) * amp * sw) @ rot_z((1.0 if "L" in pre else -1.0) * 0.28 * lf)
                    R[f"{pre}_Lower"] = rot_x(0.32 * lf)
                    R[f"{pre}_Foot"]  = rot_x(-0.28 * lf)
            else:
                # `idle`, `idle_graze`, `idle_alert`
                br = math.sin(a1)
                scan = math.sin(a1) if mode == "idle_alert" else (0.5 * math.sin(a1))
                R["Spine"] = rot_x(-0.012 * br)
                R["Neck1"] = rot_y(0.18 * scan) @ rot_x(-0.06 if mode == "idle_alert" else (0.14 * max(0.0, math.sin(a1))))
                R["Head"]  = rot_y(0.22 * scan) @ rot_x(-0.08 if mode == "idle_alert" else 0.04 * math.cos(a2))
                if "Jaw" in bset:
                    R["Jaw"] = rot_x(0.06 * max(0.0, math.sin(a2)))
                for ti, tb in enumerate(("Tail1", "Tail2", "Tail3", "Tail4")):
                    if tb in bset:
                        R[tb] = rot_y(0.09 * math.sin(a1 - 0.5 * ti))

        elif kind in ("ratite", "ostrich", "runnerbird"):
            if kind == "ostrich" and mode == "couch_fold_legs":
                d_pos, R = _ostrich_couch_pose(bnames, u)
            elif kind == "ostrich" and mode == "rise":
                d_pos, R = _ostrich_couch_pose(bnames, 1.0 - u)
            elif kind == "ostrich" and mode == "couched_idle":
                d_pos, R = _ostrich_couch_pose(bnames, 1.0)
                R["Head"] = R["Head"] @ rot_y(0.16 * math.sin(a1))
            elif mode in ("walk", "trot", "run"):
                fast = mode in ("trot", "run")
                sw_a = 0.62 if mode == "run" else (0.48 if fast else 0.34)
                kn_a = 0.72 if mode == "run" else (0.56 if fast else 0.40)
                bob_h = (0.045 if mode == "run" else 0.022) * (0.35 if kind == "runnerbird" else 1.0)
                d_pos[1] = bob_h * math.cos(a2)
                R["Pelvis"] = rot_z(0.04 * math.sin(a1)) @ rot_x(0.08 if fast else 0.0)
                R["Neck1"]  = rot_x(0.14 * math.sin(a2) + (0.18 if fast else 0.0))
                if "Neck2" in bset:
                    R["Neck2"] = rot_x(-0.10 * math.sin(a2))
                R["Head"]   = rot_x(-0.12 if fast else -0.04 * math.sin(a2))
                if "Tail1" in bset:
                    R["Tail1"] = rot_x(0.12 * math.sin(a2))
                if "WingL_Plume" in bset and fast:
                    R["WingL_Plume"] = rot_z(-0.28 - 0.12 * math.sin(a2))
                    R["WingR_Plume"] = rot_z(+0.28 + 0.12 * math.sin(a2))
                for pre, ph0 in (("LegL", 0.0), ("LegR", 0.5)):
                    ph = (ul + ph0) % 1.0
                    sw, lf = math.sin(TAU * ph), max(0.0, math.cos(TAU * ph))
                    R[f"{pre}_Thigh"]  = rot_x(-sw_a * 0.75 * sw)
                    R[f"{pre}_Tibia"]  = rot_x(kn_a * 0.85 * lf - sw_a * 0.25 * sw)
                    R[f"{pre}_Tarsus"] = rot_x(-kn_a * 0.90 * lf)
                    R[f"{pre}_Foot"]   = rot_x(sw_a * 0.65 * sw + kn_a * 0.25 * lf)
            else:
                # `idle` / `idle_graze`
                gw = float(smoothstep(0.15, 0.35, ul) * (1.0 - smoothstep(0.65, 0.85, ul))) if mode == "idle_graze" else 0.0
                R["Neck1"] = rot_x(0.55 * gw) @ rot_y(0.14 * math.sin(a1))
                if "Neck2" in bset:
                    R["Neck2"] = rot_x(0.42 * gw)
                if "Neck3" in bset:
                    R["Neck3"] = rot_x(0.28 * gw)
                R["Head"]  = rot_y(0.22 * math.sin(a1) * (1.0 - gw)) @ rot_x(-0.20 * gw + 0.05 * math.sin(TAU * 4.0 * ul))
                if "Crest" in bset:
                    R["Crest"] = rot_x(0.18 * math.sin(a2))

        elif kind == "coyote":
            if mode == "howl_sit":
                env = float(smoothstep(0.06, 0.22, ul) * (1.0 - smoothstep(0.80, 0.96, ul)))
                hwl = float(smoothstep(0.20, 0.34, ul) * (1.0 - smoothstep(0.72, 0.84, ul)))
                d_pos[1] = -0.145 * env
                d_pos[2] = -0.05 * env
                R["Pelvis"] = rot_x(-0.56 * env)
                R["Spine"]  = rot_x(-0.12 * env)
                R["Chest"]  = rot_x(-0.10 * env)
                R["Neck1"]  = rot_x(-0.42 * hwl)
                R["Head"]   = rot_x(-0.48 * hwl + 0.04 * math.sin(TAU * 3.0 * ul) * hwl)
                R["Jaw"]    = rot_x(0.48 * hwl + 0.06 * math.sin(TAU * 5.0 * ul) * hwl)
                R["EarL"]   = rot_x(-0.26 * hwl)
                R["EarR"]   = rot_x(-0.26 * hwl)
                R["Tail1"]  = rot_x(0.65 * env)
                for pre in ("BackL", "BackR"):
                    R[f"{pre}_Upper"] = rot_x(-0.85 * env)
                    R[f"{pre}_Lower"] = rot_x(1.75 * env)
                    R[f"{pre}_Foot"]  = rot_x(-0.34 * env)
                for pre in ("FrontL", "FrontR"):
                    R[f"{pre}_Upper"] = rot_x(0.58 * env)
                    R[f"{pre}_Foot"]  = rot_x(-0.02 * env)
            elif mode == "stalk_crouch":
                sw_s = math.sin(a1)
                d_pos[1] = -0.11 + 0.008 * math.cos(a2)
                R["Pelvis"] = rot_x(0.08)
                R["Spine"]  = rot_y(0.08 * sw_s)
                R["Neck1"]  = rot_x(0.32) @ rot_y(-0.08 * sw_s)
                R["Head"]   = rot_x(-0.26)
                R["EarL"]   = rot_x(-0.34)
                R["EarR"]   = rot_x(-0.34)
                R["Tail1"]  = rot_x(0.36) @ rot_y(0.12 * sw_s)
                for pre, ph0 in (("FrontL", 0.0), ("BackR", 0.25), ("FrontR", 0.5), ("BackL", 0.75)):
                    ph = (ul + ph0) % 1.0
                    sw, lf = math.sin(TAU * ph), max(0.0, math.cos(TAU * ph))
                    R[f"{pre}_Upper"] = rot_x(-0.42 - 0.22 * sw)
                    R[f"{pre}_Lower"] = rot_x(0.76 + 0.24 * lf)
                    R[f"{pre}_Foot"]  = rot_x(-0.34)
            elif mode == "bite_lunge":
                coil = float(smoothstep(0.0, 0.25, u) * (1.0 - smoothstep(0.25, 0.42, u)))
                leap = float(smoothstep(0.26, 0.46, u) * (1.0 - smoothstep(0.62, 0.88, u)))
                snap = math.exp(-(((u - 0.52) / 0.08) ** 2))
                d_pos[1] = -0.10 * coil + 0.16 * leap
                d_pos[2] = -0.08 * coil + 0.26 * leap
                R["Pelvis"] = rot_x(0.18 * coil - 0.28 * leap)
                R["Neck1"]  = rot_x(0.24 * coil - 0.22 * leap)
                R["Head"]   = rot_x(-0.18 * coil + 0.16 * snap)
                R["Jaw"]    = rot_x(0.62 * leap * (1.0 - 0.85 * snap))
                for pre in ("FrontL", "FrontR"):
                    R[f"{pre}_Upper"] = rot_x(-0.45 * coil - 0.65 * leap)
                    R[f"{pre}_Lower"] = rot_x(0.70 * coil + 0.25 * leap)
                for pre in ("BackL", "BackR"):
                    R[f"{pre}_Upper"] = rot_x(-0.50 * coil + 0.58 * leap)
                    R[f"{pre}_Lower"] = rot_x(0.85 * coil - 0.35 * leap)
            elif mode in ("walk", "trot", "run"):
                is_run = mode == "run"
                is_trot = mode == "trot"
                sw_a = 0.54 if is_run else (0.40 if is_trot else 0.28)
                kn_a = 0.64 if is_run else (0.48 if is_trot else 0.34)
                d_pos[1] = (0.045 if is_run else 0.016) * math.sin(a2 if not is_run else a1)
                R["Spine"] = rot_x(-0.08 * math.sin(a1) if is_run else -0.02 * math.cos(a2))
                R["Neck1"] = rot_x(0.08 * math.sin(a2))
                R["Head"]  = rot_x(-0.06 * math.sin(a2))
                R["Tail1"] = rot_y(0.18 * math.sin(a1))
                R["Tail2"] = rot_y(0.24 * math.sin(a1 - 0.6))
                phases = (("FrontL", 0.0), ("FrontR", 0.15), ("BackL", 0.52), ("BackR", 0.66)) if is_run else (
                         (("FrontL", 0.0), ("BackR", 0.0), ("FrontR", 0.5), ("BackL", 0.5)) if is_trot else
                         (("FrontL", 0.0), ("BackR", 0.25), ("FrontR", 0.5), ("BackL", 0.75)))
                for pre, ph0 in phases:
                    ph = (ul + ph0) % 1.0
                    sw, lf = math.sin(TAU * ph), max(0.0, math.cos(TAU * ph))
                    R[f"{pre}_Upper"] = rot_x(-sw_a * sw)
                    R[f"{pre}_Lower"] = rot_x(kn_a * lf)
                    R[f"{pre}_Foot"]  = rot_x(sw_a * sw - kn_a * lf)
            else:
                br = math.sin(a1)
                R["Neck1"] = rot_y(0.14 * math.sin(a1)) @ rot_x(0.22 if mode == "idle_graze" else -0.02 * br)
                R["Head"]  = rot_y(0.18 * math.sin(a1)) @ rot_x(0.18 if mode == "idle_graze" else 0.03 * math.cos(a2))
                R["EarL"]  = rot_z(0.12 * math.sin(a2))
                R["EarR"]  = rot_z(-0.12 * math.cos(a2))
                R["Tail1"] = rot_y(0.16 * math.sin(a1))

        elif kind in ("phoenix", "flamingo"):
            if mode in ("flap", "fly", "soar_glide"):
                gliding = mode == "soar_glide"
                stroke = 0.14 * math.sin(a1) if gliding else math.sin(a1)
                d_pos[1] = (0.04 if gliding else 0.10) * (-stroke) + 0.12
                R["Pelvis"] = rot_x(0.18)
                R["Neck1"]  = rot_x(0.45 if kind == "flamingo" else 0.18)
                R["Head"]   = rot_x(-0.22 if kind == "flamingo" else -0.10)
                for s, side in ((1.0, "WingL"), (-1.0, "WingR")):
                    R[f"{side}_Shoulder"] = rot_z(s * 0.68 * stroke)
                    R[f"{side}_Elbow"]    = rot_z(s * 0.34 * math.sin(a1 - 0.45))
                    R[f"{side}_Wrist"]    = rot_z(s * 0.26 * math.sin(a1 - 0.85))
                for pre in ("LegL", "LegR"):
                    R[f"{pre}_Thigh"]  = rot_x(0.75 if kind == "flamingo" else 0.42)
                    R[f"{pre}_Tarsus"] = rot_x(0.20)
            elif kind == "flamingo" and mode in ("idle_wade", "idle_graze"):
                # Upside-down brine filter-sweeping S-neck dip!
                dip = float(smoothstep(0.10, 0.28, ul) * (1.0 - smoothstep(0.72, 0.90, ul)))
                swp = math.sin(TAU * 3.0 * ul) * dip
                R["Chest"] = rot_x(0.16 * dip)
                R["Neck1"] = rot_x(0.82 * dip) @ rot_y(0.28 * swp)
                R["Neck2"] = rot_x(0.74 * dip) @ rot_y(0.24 * swp)
                R["Neck3"] = rot_x(0.52 * dip)
                R["Head"]  = rot_x(0.32 * dip) @ rot_y(0.20 * swp)
                R["Jaw"]   = rot_x(0.08 * dip * (0.5 + 0.5 * math.sin(TAU * 8.0 * ul)))
            elif mode == "walk":
                d_pos[1] = 0.015 * math.cos(a2)
                R["Neck1"] = rot_x(0.08 * math.sin(a2))
                R["Head"]  = rot_x(-0.08 * math.sin(a2))
                for pre, ph0 in (("LegL", 0.0), ("LegR", 0.5)):
                    ph = (ul + ph0) % 1.0
                    sw, lf = math.sin(TAU * ph), max(0.0, math.cos(TAU * ph))
                    R[f"{pre}_Thigh"] = rot_x(-0.30 * sw)
                    if f"{pre}_Tibia" in bset:
                        R[f"{pre}_Tibia"]  = rot_x(0.52 * lf)
                        R[f"{pre}_Tarsus"] = rot_x(-0.56 * lf)
                    else:
                        R[f"{pre}_Tarsus"] = rot_x(0.36 * lf)
                    R[f"{pre}_Foot"]  = rot_x(0.28 * sw)
            else:
                # `perch_idle` / `idle`
                R["Neck1"] = rot_y(0.16 * math.sin(a1))
                R["Neck2"] = rot_y(0.18 * math.sin(a1))
                R["Head"]  = rot_y(0.24 * math.sin(a1)) @ rot_x(0.05 * math.cos(a2))

        ptr.append(p_rest + d_pos)
        for nm in bnames:
            q = mat_quat(R[nm])
            if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                q = -q
            rots[nm].append(q)

    if loop:
        for nm in bnames:
            rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
        ptr[-1] = ptr[0].copy()
    return sp["bones"][0][0], np.array(ptr, dtype=np.float32), {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()}


class GlbWriter:
    def __init__(self, generator: str):
        self.blobs: List[bytes] = []
        self.size = 0
        self.j: Dict[str, Any] = {
            "asset": {"version": "2.0", "generator": generator},
            "bufferViews": [],
            "accessors": [],
            "buffers": [],
        }

    def view(self, data: bytes, target: Optional[int] = None) -> int:
        pad = (-self.size) % 4
        if pad:
            self.blobs.append(b"\x00" * pad)
            self.size += pad
        v: Dict[str, Any] = {"buffer": 0, "byteOffset": self.size, "byteLength": len(data)}
        if target is not None:
            v["target"] = target
        self.j["bufferViews"].append(v)
        self.blobs.append(data)
        self.size += len(data)
        return len(self.j["bufferViews"]) - 1

    def acc(self, arr: np.ndarray, kind: str, target: Optional[int] = None, normalized: bool = False, minmax: bool = False) -> int:
        arr = np.ascontiguousarray(arr)
        if np.issubdtype(arr.dtype, np.floating):
            assert np.all(np.isfinite(arr)), f"Non-finite values in {kind}!"
        ct = {np.dtype(np.float32): 5126, np.dtype(np.uint8): 5121, np.dtype(np.uint16): 5123, np.dtype(np.uint32): 5125}[arr.dtype]
        a: Dict[str, Any] = {"bufferView": self.view(arr.tobytes(), target), "componentType": ct, "count": int(len(arr)), "type": kind}
        if normalized:
            a["normalized"] = True
        if minmax and len(arr) > 0:
            fl = arr.reshape(len(arr), -1)
            a["min"] = [float(x) for x in fl.min(axis=0)]
            a["max"] = [float(x) for x in fl.max(axis=0)]
        self.j["accessors"].append(a)
        return len(self.j["accessors"]) - 1

    def to_bytes(self) -> bytes:
        bin_blob = b"".join(self.blobs)
        bin_blob += b"\x00" * ((-len(bin_blob)) % 4)
        self.j["buffers"] = [{"byteLength": len(bin_blob)}]
        js = json.dumps(self.j, separators=(",", ":"), allow_nan=False).encode("utf-8")
        js += b" " * ((-len(js)) % 4)
        total = 12 + 8 + len(js) + 8 + len(bin_blob)
        return (
            struct.pack("<III", 0x46546C67, 2, total)
            + struct.pack("<II", len(js), 0x4E4F534A) + js
            + struct.pack("<II", len(bin_blob), 0x004E4942) + bin_blob
        )


def build_abyss_outlands_pack_glb() -> None:
    print("=== [1/3] Building `abyss_outlands_fauna_rigged.glb` (9 Continuous-Skinned 1K PBR Species) ===")
    alb_b, nrm_b, orm_b = bake_abyss_outlands_atlas()
    g = GlbWriter("Krator build_cluster2_fauna_and_tack.py (AbyssOutlands)")

    g.j["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
    g.j["images"] = [
        {"name": "AbyssOutlandsFaunaPBR_albedo", "bufferView": g.view(alb_b), "mimeType": "image/jpeg"},
        {"name": "AbyssOutlandsFaunaPBR_normal", "bufferView": g.view(nrm_b), "mimeType": "image/jpeg"},
        {"name": "AbyssOutlandsFaunaPBR_orm",    "bufferView": g.view(orm_b), "mimeType": "image/jpeg"},
    ]
    g.j["textures"] = [{"sampler": 0, "source": 0}, {"sampler": 0, "source": 1}, {"sampler": 0, "source": 2}]
    g.j["materials"] = [{
        "name": "AbyssOutlandsFaunaPBR",
        "pbrMetallicRoughness": {
            "baseColorTexture": {"index": 0},
            "metallicRoughnessTexture": {"index": 2},
            "metallicFactor": 1.0,
            "roughnessFactor": 1.0,
        },
        "normalTexture": {"index": 1, "scale": 1.0},
        "occlusionTexture": {"index": 2},
        "doubleSided": False,
    }]

    species_list = [
        build_abyss_riding_lizard(),
        build_abyss_pack_lizard(),
        build_abyss_marsh_emu(),
        build_outlands_pack_ostrich(),
        build_outlands_runnerbird(),
        build_outlands_goldbird_phoenix(),
        build_wild_desert_coyote(),
        build_abyss_flamingo(),
        build_abyss_frilled_lizard(),
    ]

    nodes: List[Dict[str, Any]] = []
    meshes: List[Dict[str, Any]] = []
    skins: List[Dict[str, Any]] = []
    root_indices: List[int] = []
    bone_node_map: Dict[Tuple[str, str], int] = {}

    def emit_mesh(mname: str, mtuple) -> int:
        P, N, T, UV, JT, WT, IDX = mtuple
        mi = len(meshes)
        meshes.append({
            "name": mname,
            "primitives": [{
                "attributes": {
                    "POSITION":   g.acc(P, "VEC3", 34962, minmax=True),
                    "NORMAL":     g.acc(N, "VEC3", 34962),
                    "TANGENT":    g.acc(T, "VEC4", 34962),
                    "TEXCOORD_0": g.acc(UV, "VEC2", 34962),
                    "JOINTS_0":   g.acc(JT, "VEC4", 34962),
                    "WEIGHTS_0":  g.acc(WT, "VEC4", 34962, normalized=True),
                },
                "indices": g.acc(IDX, "SCALAR", 34963),
                "material": 0,
            }],
        })
        return mi

    for sp in species_list:
        sname = sp["name"]
        bones = sp["bones"]
        bidx = {b[0]: i for i, b in enumerate(bones)}
        jpos = [np.array(b[2], dtype=np.float64) for b in bones]

        r_idx = len(nodes)
        root_indices.append(r_idx)
        nodes.append({"name": sname, "translation": [0.0, 0.0, 0.0], "children": [], "extras": {"abyss_outlands_fauna": True}})

        j_nodes: List[int] = []
        for i, (bname, pa_nm, _) in enumerate(bones):
            rel = jpos[i] if pa_nm is None else (jpos[i] - jpos[bidx[pa_nm]])
            ni = len(nodes)
            j_nodes.append(ni)
            bone_node_map[(sname, bname)] = ni
            nodes.append({"name": bname, "translation": [round(float(x), 6) for x in rel], "rotation": [0.0, 0.0, 0.0, 1.0]})

        for i, (_, pa_nm, _) in enumerate(bones):
            if pa_nm is None:
                nodes[r_idx]["children"].append(j_nodes[i])
            else:
                nodes[j_nodes[bidx[pa_nm]]].setdefault("children", []).append(j_nodes[i])

        for sock_nm in sp.get("sockets", []):
            s_ni = j_nodes[bidx[sock_nm]]
            a_ni = len(nodes)
            nodes.append({"name": f"{sock_nm}_{sname}_Anchor", "translation": [0.0, 0.0, 0.0], "extras": {"socket_anchor": sock_nm}})
            nodes[s_ni].setdefault("children", []).append(a_ni)

        ibm = np.zeros((len(bones), 4, 4), dtype=np.float32)
        for i in range(len(bones)):
            m4 = np.eye(4, dtype=np.float32)
            m4[:3, 3] = -jpos[i].astype(np.float32)
            ibm[i] = m4.T
        sk_idx = len(skins)
        skins.append({
            "name": f"{sname}_Skeleton",
            "joints": j_nodes,
            "skeleton": j_nodes[0],
            "inverseBindMatrices": g.acc(ibm.reshape(-1, 16), "MAT4"),
        })

        mi = emit_mesh(f"{sname}_Mesh", sp["mesh"])
        mni = len(nodes)
        nodes.append({"name": f"{sname}_Mesh", "mesh": mi, "skin": sk_idx})
        nodes[r_idx]["children"].append(mni)

        t_notes = []
        for tname, ttuple in sp["tack_slots"].items():
            # Verify 0 golden feathers on ostrich/coyote!
            if "ostrich" in sname or "coyote" in sname:
                uv_t = ttuple[3]
                gb_u0, gb_v0, gb_u1, gb_v1 = ABYSS_TILES["goldbird_plumage"]
                in_gb = (uv_t[:, 0] >= gb_u0) & (uv_t[:, 0] <= gb_u1) & (uv_t[:, 1] >= gb_v0) & (uv_t[:, 1] <= gb_v1)
                assert not np.any(in_gb), f"MORTAL TABOO VIOLATION: golden feather UV on {sname}/{tname}!"
            tmi = emit_mesh(tname, ttuple)
            tni = len(nodes)
            nodes.append({"name": tname, "mesh": tmi, "skin": sk_idx, "extras": {"tack_slot": True, "species": sname}})
            nodes[r_idx]["children"].append(tni)
            t_notes.append(f"{tname}({len(ttuple[6])//3}t)")

        if sp["hitch"] is not None:
            hi = len(nodes)
            nodes.append({"name": "HitchSocket", "translation": sp["hitch"], "extras": {"hitch_socket": True, "species": sname}})
            nodes[r_idx]["children"].append(hi)

        P = sp["mesh"][0]
        bmin, bmax = P.min(axis=0), P.max(axis=0)
        assert abs(float(bmin[1])) < 1e-4, f"{sname} not grounded ({bmin[1]})!"
        print(f"  [OK] {sname:<25} | {len(sp['mesh'][6])//3:5d} tris | W={bmax[0]-bmin[0]:4.2f}m H={bmax[1]:4.2f}m L={bmax[2]-bmin[2]:4.2f}m | tack={t_notes}")

    # Emit shared + species-specific clips across all 9 species
    sp_by_name = {s["name"]: s for s in species_list}
    all_names = [s["name"] for s in species_list]
    clip_specs = [
        ("idle",            2.80, 29, True,  all_names),
        ("idle_graze",      3.60, 33, True,  all_names),
        ("walk",            1.10, 25, True,  all_names),
        ("trot",            0.72, 19, True,  ["abyss_riding_lizard", "abyss_pack_lizard", "abyss_marsh_emu", "outlands_pack_ostrich", "outlands_runnerbird", "wild_desert_coyote", "abyss_frilled_lizard"]),
        ("run",             0.56, 17, True,  ["abyss_riding_lizard", "abyss_marsh_emu", "outlands_pack_ostrich", "outlands_runnerbird", "wild_desert_coyote"]),
        ("couch_fold_legs", 2.10, 29, False, ["outlands_pack_ostrich"]),
        ("rise",            2.10, 29, False, ["outlands_pack_ostrich"]),
        ("couched_idle",    2.80, 25, True,  ["outlands_pack_ostrich"]),
        ("perch_idle",      3.00, 25, True,  ["outlands_goldbird_phoenix"]),
        ("soar_glide",      3.40, 29, True,  ["outlands_goldbird_phoenix"]),
        ("flap",            1.20, 23, True,  ["outlands_goldbird_phoenix", "abyss_flamingo"]),
        ("fly",             1.40, 23, True,  ["outlands_goldbird_phoenix", "abyss_flamingo"]),
        ("howl_sit",        3.20, 33, True,  ["wild_desert_coyote"]),
        ("stalk_crouch",    1.40, 25, True,  ["wild_desert_coyote"]),
        ("bite_lunge",      1.20, 25, False, ["wild_desert_coyote"]),
        ("idle_wade",       3.40, 31, True,  ["abyss_flamingo"]),
        ("idle_alert",      2.40, 25, True,  ["abyss_frilled_lizard"]),
        ("scurry",          0.52, 17, True,  ["abyss_frilled_lizard"]),
        ("frill_display",   2.60, 29, True,  ["abyss_frilled_lizard"]),
    ]

    animations: List[Dict[str, Any]] = []
    for cname, dur, n_fr, is_loop, target_species in clip_specs:
        t_arr = np.linspace(0.0, dur, n_fr, dtype=np.float32)
        t_acc = g.acc(t_arr, "SCALAR", minmax=True)
        samplers: List[Dict[str, Any]] = []
        channels: List[Dict[str, Any]] = []
        for sname in target_species:
            rbn, ptr_a, rots_d = make_abyss_outlands_tracks(sp_by_name[sname], cname, dur, n_fr)
            p_acc = g.acc(ptr_a, "VEC3", minmax=True)
            samplers.append({"input": t_acc, "output": p_acc, "interpolation": "LINEAR"})
            channels.append({"sampler": len(samplers) - 1, "target": {"node": bone_node_map[(sname, rbn)], "path": "translation"}})
            for bnm, qa in rots_d.items():
                q_acc = g.acc(qa, "VEC4")
                samplers.append({"input": t_acc, "output": q_acc, "interpolation": "LINEAR"})
                channels.append({"sampler": len(samplers) - 1, "target": {"node": bone_node_map[(sname, bnm)], "path": "rotation"}})
        animations.append({"name": cname, "samplers": samplers, "channels": channels, "extras": {"loop": is_loop}})

    g.j["nodes"] = nodes
    g.j["meshes"] = meshes
    g.j["skins"] = skins
    g.j["animations"] = animations
    g.j["scenes"] = [{"name": "AbyssOutlandsFaunaRigged", "nodes": root_indices}]
    g.j["scene"] = 0

    raw = g.to_bytes()
    ABYSS_OUTLANDS_GLB.parent.mkdir(parents=True, exist_ok=True)
    ABYSS_OUTLANDS_GLB.write_bytes(raw)
    print(f"[SUCCESS] Wrote {ABYSS_OUTLANDS_GLB.relative_to(REPO_ROOT).as_posix()} ({len(raw)/(1024*1024):.2f} MiB, {len(root_indices)} species, {len(animations)} clips).")


# ==============================================================================
# 5. DELIVERABLE 2: HIGH-DETAIL CAMEL & MULE REMESHES + CARAVAN TACK UPGRADES
# ==============================================================================

def build_remeshed_bactrian_camel_and_tack() -> Tuple[Any, Any]:
    """
    Sculpts a ~12,000-tri high-detail `bactrian-camel_Mesh` + `Slot_Tack_XanaduCaravan`
    weighted cleanly to the existing 23-joint `bactrian-camel_Skeleton` in `fauna_rigged.glb`.
    """
    bones_world = [
        ("Pelvis",       ( 0.000, 1.240, -0.620)),
        ("Spine",        ( 0.000, 1.280, -0.020)),
        ("Chest",        ( 0.000, 1.220,  0.460)),
        ("Neck1",        ( 0.000, 1.080,  0.560)),
        ("Neck2",        ( 0.000, 1.260,  0.940)),
        ("Head",         ( 0.000, 1.780,  1.180)),
        ("EarL",         ( 0.095, 1.880,  1.150)),
        ("EarR",         (-0.095, 1.880,  1.150)),
        ("Tail1",        ( 0.000, 1.280, -0.920)),
        ("Tail2",        ( 0.000, 1.040, -1.000)),
        ("Tail3",        ( 0.000, 0.800, -1.020)),
        ("FrontL_Upper", ( 0.200, 1.040,  0.520)),
        ("FrontL_Lower", ( 0.190, 0.540,  0.500)),
        ("FrontL_Hoof",  ( 0.190, 0.160,  0.530)),
        ("FrontR_Upper", (-0.200, 1.040,  0.520)),
        ("FrontR_Lower", (-0.190, 0.540,  0.500)),
        ("FrontR_Hoof",  (-0.190, 0.160,  0.530)),
        ("BackL_Upper",  ( 0.210, 1.080, -0.600)),
        ("BackL_Lower",  ( 0.200, 0.560, -0.700)),
        ("BackL_Hoof",   ( 0.200, 0.160, -0.640)),
        ("BackR_Upper",  (-0.210, 1.080, -0.600)),
        ("BackR_Lower",  (-0.200, 0.560, -0.700)),
        ("BackR_Hoof",   (-0.200, 0.160, -0.640)),
    ]
    bnames = [b[0] for b in bones_world]
    jmap = {b[0]: np.array(b[1], dtype=np.float64) for b in bones_world}
    acc = Cluster2SkinnedBuilder(bnames, CARAVAN_TILES)

    w_body = lambda p: spine_blend_4(float(p[2]), (-0.50, 0.00, 0.48))

    # 1. High-resolution sculpted barrel torso + twin humps (`z = -0.98 .. +0.68`, 44 rings x 32 segs)
    torso_zs = np.linspace(-0.98, 0.68, 44)
    n_seg_t = 32
    angs_t = np.linspace(0.0, TAU, n_seg_t + 1); angs_t[-1] = 0.0
    Pt = np.zeros((len(torso_zs), n_seg_t + 1, 3), dtype=np.float64)
    UVt = np.zeros((len(torso_zs), n_seg_t + 1, 2), dtype=np.float64)
    Wgt = []
    for iz, zv in enumerate(torso_zs):
        u_end = float(smoothstep(-0.98, -0.66, zv) * (1.0 - smoothstep(0.46, 0.68, zv)))
        taper = 0.12 + 0.88 * math.sqrt(max(0.0, u_end))
        if iz in (0, len(torso_zs) - 1):
            taper = 0.004
        # Twin humps at z=-0.34 and z=+0.42 with clean inter-hump saddle valley around z=+0.05!
        h_rear = math.exp(-(((zv + 0.34) / 0.155) ** 2))
        h_fore = math.exp(-(((zv - 0.42) / 0.155) ** 2))
        rx = (0.345 - 0.035 * (zv ** 2)) * taper
        yc = 1.28 - 0.06 * ((zv - 0.02) ** 2)
        ry_up = (0.355 + 0.255 * h_rear + 0.265 * h_fore) * taper
        ry_dn = (0.345 + 0.075 * math.exp(-(((zv - 0.28) / 0.28) ** 2))) * taper
        row_w = []
        for ia, a in enumerate(angs_t):
            sa, ca = math.sin(a), math.cos(a)
            # Narrower sculpted peak on upper twin humps so saddle-blankets nest cleanly around hump bases!
            hump_pinch = 1.0 - 0.42 * (h_rear + h_fore) * (max(0.0, ca) ** 2.2)
            px = rx * sa * hump_pinch
            py = yc + (ry_up * ca if ca >= 0.0 else ry_dn * ca)
            wp = np.array([px, py, float(zv)])
            Pt[iz, ia] = wp
            is_hump_mane = (ca > 0.72) and ((h_rear > 0.45) or (h_fore > 0.45))
            vv = 0.76 if is_hump_mane else (0.06 + 0.44 * ((iz / 43.0)))
            UVt[iz, ia] = acc.map_uv("bactrian_coat", ia / float(n_seg_t), vv, sub_v=(0.02, 0.98))
            row_w.append(w_body(wp))
        Wgt.append(row_w)
    acc.add_grid(Pt, UVt, Wgt, closed_u=True, flip=True)

    # Sternal pedestal callous pad under brisket (`Chest`)
    acc.add_ellipsoid([0.0, 0.89, 0.30], [0.11, 0.055, 0.18], "Chest", "camel_pads_hooves", sub_v=(0.04, 0.46), n_lat=8, n_lon=12)

    # 2. Sculpted U-curved Bactrian neck & camelid skull (`Neck1 -> Neck2 -> Head`, 30 rings x 26 segs)
    neck_knots = [
        [0.0, 1.18, 0.48, 0.205, 0.235],
        [0.0, 1.06, 0.66, 0.175, 0.205],
        [0.0, 1.16, 0.88, 0.155, 0.185],
        [0.0, 1.44, 1.05, 0.135, 0.155],
        [0.0, 1.72, 1.14, 0.128, 0.140],
        [0.0, 1.83, 1.22, 0.125, 0.122],  # Cranium & brow
        [0.0, 1.79, 1.36, 0.088, 0.092],  # Roman nasal bridge
        [0.0, 1.73, 1.49, 0.065, 0.068],  # Split camelid upper lip / muzzle
    ]
    sp_n = catmull_rom(neck_knots, 30)
    n_chain = ["Chest", "Neck1", "Neck1", "Neck2", "Neck2", "Head", "Head", "Head"]
    acc.add_tube(sp_n[:, :3], sp_n[:, 3:5], lambda s: chain_w(s, n_chain), "bactrian_coat", sub_v=(0.04, 0.52), n_seg=26)

    # Lower jaw, prominent supraorbital brow ridges, slit nostrils, glossy eyes & furry rounded ears
    acc.add_tube([[0.0, 1.71, 1.20], [0.0, 1.68, 1.35], [0.0, 1.67, 1.46]],
                 [[0.078, 0.048], [0.058, 0.038], [0.042, 0.028]], "Head", "bactrian_coat", sub_v=(0.08, 0.50), n_seg=12)
    for sx, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        acc.add_ellipsoid([sx * 0.112, 1.855, 1.245], [0.028, 0.022, 0.048], "Head", "bactrian_coat", sub_v=(0.10, 0.52), n_lat=6, n_lon=8)
        acc.add_ellipsoid([sx * 0.114, 1.830, 1.250], [0.018, 0.022, 0.024], "Head", "camel_pads_hooves", sub_v=(0.80, 0.96), n_lat=8, n_lon=10)
        acc.add_ellipsoid([sx * 0.045, 1.760, 1.465], [0.016, 0.014, 0.026], "Head", "camel_pads_hooves", sub_v=(0.52, 0.72), n_lat=6, n_lon=8)
        ep = jmap[eb]
        acc.add_tube([ep, ep + np.array([sx * 0.035, 0.045, -0.015]), ep + np.array([sx * 0.052, 0.075, -0.025])],
                     [[0.036, 0.022], [0.042, 0.024], [0.016, 0.010]],
                     lambda u, b=eb: {"Head": 1.0 - u, b: u}, "bactrian_coat", sub_v=(0.58, 0.96), n_seg=10)

    # Braided caravan head-halter & brass nose-ring (`Head`)
    acc.add_torus([0.0, 1.75, 1.39], [0.0, -0.25, 0.97], 0.086, 0.011, "Head", "harness_leather_rope", sub_v=(0.04, 0.48), n_maj=14, n_min=6)
    acc.add_torus([0.0, 1.80, 1.21], [0.0, 0.55, 0.83], 0.134, 0.011, "Head", "harness_leather_rope", sub_v=(0.04, 0.48), n_maj=14, n_min=6)
    acc.add_torus([0.088, 1.72, 1.43], [1.0, 0.0, 0.0], 0.024, 0.005, "Head", "brass_samovar_bell", sub_v=(0.04, 0.52), n_maj=10, n_min=5)

    # 3. Shaggy winter Bactrian throat beard, chest apron, twin hump-crown manes & woolly foreleg breeches!
    beard_locks = [
        ([0.0, 0.96, 0.62],  [0.0, 0.70, 0.65],  [0.145, 0.130], [0.065, 0.085], {"Chest": 0.4, "Neck1": 0.6}),
        ([0.0, 1.02, 0.78],  [0.0, 0.74, 0.82],  [0.135, 0.125], [0.058, 0.078], {"Neck1": 0.6, "Neck2": 0.4}),
        ([0.0, 1.18, 0.94],  [0.0, 0.88, 0.98],  [0.120, 0.115], [0.052, 0.070], {"Neck2": 0.8, "Head": 0.2}),
        ([0.0, 1.42, 1.07],  [0.0, 1.16, 1.12],  [0.105, 0.100], [0.045, 0.060], {"Neck2": 0.5, "Head": 0.5}),
        ([ 0.09, 1.02, 0.68],[ 0.11, 0.78, 0.70],[0.095, 0.095], [0.042, 0.055], {"Chest": 0.3, "Neck1": 0.7}),
        ([-0.09, 1.02, 0.68],[-0.11, 0.78, 0.70],[0.095, 0.095], [0.042, 0.055], {"Chest": 0.3, "Neck1": 0.7}),
        # Twin shaggy hump-crown wool crests (`z = -0.34` and `z = +0.42`)
        ([0.0, 1.84, -0.34], [0.0, 1.96, -0.36], [0.115, 0.165], [0.065, 0.115], {"Pelvis": 0.45, "Spine": 0.55}),
        ([0.0, 1.85,  0.42], [0.0, 1.97,  0.40], [0.115, 0.165], [0.065, 0.115], {"Spine": 0.25, "Chest": 0.75}),
        # Occipital poll tuft on top of skull
        ([0.0, 1.91,  1.17], [0.0, 1.99,  1.14], [0.078, 0.088], [0.045, 0.055], "Head"),
    ]
    for p0_b, p1_b, r0_b, r1_b, wb_b in beard_locks:
        pm_b = 0.5 * (np.asarray(p0_b) + np.asarray(p1_b)) + np.array([0.0, 0.0, 0.015])
        acc.add_tube([p0_b, pm_b, p1_b], [r0_b, [0.85 * r0_b[0], 0.85 * r0_b[1]], r1_b], wb_b, "bactrian_coat", sub_v=(0.58, 0.98), n_seg=14)

    # Shaggy woolly upper-foreleg "trousers" (`FrontL_Upper`, `FrontR_Upper`)
    for sx, fb in ((1.0, "FrontL_Upper"), (-1.0, "FrontR_Upper")):
        pu = jmap[fb]
        acc.add_tube([pu + np.array([0.0, 0.14, 0.0]), pu - np.array([0.0, 0.12, 0.01]), pu - np.array([0.0, 0.30, 0.02])],
                     [[0.145, 0.165], [0.135, 0.155], [0.075, 0.085]],
                     {"Chest": 0.25, fb: 0.75}, "bactrian_coat", sub_v=(0.58, 0.98), n_seg=14)

    # 4. Articulated 4 legs (`24 rings x 18 segs` each) with carpal/hock callous pads & cloven 2-toed feet at `y = 0.000 m`
    for pre, top_b in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        p_up, p_lo, p_hf = jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Hoof"]
        limb_b = [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Hoof"]
        rings_l = []
        for k in range(10):
            u = k / 9.0
            c = p_up * (1.0 - u) + p_lo * u
            sw = 1.15 if k == 9 else (1.0 + 0.16 * math.sin(math.pi * u))
            rx = (0.118 * (1 - u) + 0.068 * u) * sw
            rz = (0.132 * (1 - u) + 0.076 * u) * (1.20 if k == 9 else sw)
            wt = max(0.0, 0.38 * (1.0 - u / 0.40))
            wl = max(0.0, 0.38 * (u - 0.65) / 0.35)
            rings_l.append((c, rx, rz, {top_b: wt, limb_b[0]: 1.0 - wt - wl, limb_b[1]: wl}, 0.12 + 0.35 * u))
        for k in range(1, 10):
            u = k / 9.0
            c = p_lo * (1.0 - u) + p_hf * u
            sw = 1.08 if k == 9 else (1.0 - 0.06 * math.sin(math.pi * u))
            rx = (0.068 * (1 - u) + 0.058 * u) * sw
            rz = (0.074 * (1 - u) + 0.064 * u) * sw
            wu = max(0.0, 0.28 * (1.0 - u / 0.35))
            wh = max(0.0, 0.45 * (u - 0.65) / 0.35)
            rings_l.append((c, rx, rz, {limb_b[0]: wu, limb_b[1]: 1.0 - wu - wh, limb_b[2]: wh}, 0.20 + 0.30 * u))

        n_sl = 18
        angs_l = np.linspace(0.0, TAU, n_sl + 1); angs_l[-1] = 0.0
        Pl = np.zeros((len(rings_l), n_sl + 1, 3), dtype=np.float64)
        UVl = np.zeros((len(rings_l), n_sl + 1, 2), dtype=np.float64)
        Wgl = []
        for ir, (ctr, rx, rz, wd, vv) in enumerate(rings_l):
            Wgl.append([wd] * (n_sl + 1))
            for ia, a in enumerate(angs_l):
                Pl[ir, ia] = np.array([ctr[0] + rx * math.sin(a), ctr[1], ctr[2] + rz * math.cos(a)])
                UVl[ir, ia] = acc.map_uv("bactrian_coat", ia / float(n_sl), vv, sub_v=(0.04, 0.54))
        acc.add_grid(Pl, UVl, Wgl, closed_u=True, flip=True)
        # Sculpted knee/hock callous pad
        acc.add_ellipsoid(p_lo + np.array([0.0, 0.01, 0.045 if "Front" in pre else -0.045]), [0.058, 0.062, 0.045],
                          {limb_b[0]: 0.35, limb_b[1]: 0.65}, "camel_pads_hooves", sub_v=(0.04, 0.46), n_lat=6, n_lon=10)
        # Broad cloven 2-toed camel foot-pad resting flush on y = 0.000 m
        pz = p_hf[2] + 0.032
        pad_r = [
            (np.array([p_hf[0], p_hf[1], p_hf[2]]), 0.058, 0.064, 0.00, {limb_b[1]: 0.25, limb_b[2]: 0.75}),
            (np.array([p_hf[0], 0.055, pz]),        0.084, 0.100, 0.020, {limb_b[2]: 1.0}),
            (np.array([p_hf[0], 0.016, pz + 0.01]), 0.092, 0.110, 0.026, {limb_b[2]: 1.0}),
            (np.array([p_hf[0], 0.000, pz + 0.01]), 0.088, 0.106, 0.024, {limb_b[2]: 1.0}),
            (np.array([p_hf[0], 0.000, pz + 0.01]), 0.002, 0.002, 0.000, {limb_b[2]: 1.0}),
        ]
        Pf = np.zeros((len(pad_r), n_sl + 1, 3), dtype=np.float64)
        UVf = np.zeros((len(pad_r), n_sl + 1, 2), dtype=np.float64)
        Wgf = []
        for ir, (ctr, rx, rz, zt, wd) in enumerate(pad_r):
            Wgf.append([wd] * (n_sl + 1))
            for ia, a in enumerate(angs_l):
                sa, ca = math.sin(a), math.cos(a)
                cleft = 1.0 - (0.30 * math.exp(-((sa / 0.25) ** 2)) if (ca > 0.35 and 1 <= ir <= 3) else 0.0)
                Pf[ir, ia] = np.array([ctr[0] + rx * sa, ctr[1], ctr[2] + (rz * ca + (zt if ca > 0 else 0.0)) * cleft])
                UVf[ir, ia] = acc.map_uv("camel_pads_hooves", ia / float(n_sl), ir / 4.0, sub_v=(0.52, 0.74))
        acc.add_grid(Pf, UVf, Wgf, closed_u=True, flip=True)

    # 5. Shaggy tufted Bactrian tail (`Tail1..3`)
    t_pts = catmull_rom([jmap["Tail1"], jmap["Tail2"], jmap["Tail3"], jmap["Tail3"] + np.array([0.0, -0.10, -0.01])], 12)
    t_rs = [[0.045, 0.048]] * 6 + [[0.058, 0.064]] * 4 + [[0.022, 0.025]] * 2
    acc.add_tube(t_pts, t_rs, lambda u: chain_w(u, ["Tail1", "Tail2", "Tail3"]), "bactrian_coat", sub_v=(0.58, 0.98), n_seg=12)

    camel_mesh = acc.finalize(ground_snap=True)
    camel_tris = len(camel_mesh[6]) // 3
    assert 10800 <= camel_tris <= 13500, f"bactrian-camel_Mesh tri count {camel_tris} outside ~11k-13k target!"

    # 6. Build `Slot_Tack_XanaduCaravan` (carpeted khorjin bridge, brass cloud-scroll bell-crest between humps, oilcloth silk cylinders, slung samovar)
    tx = Cluster2SkinnedBuilder(bnames, CARAVAN_TILES)
    tx.add_saddle_blanket(
        (-0.50, 0.52),
        y_top_fn=lambda z: 1.66 + 0.08 * math.exp(-((z + 0.32) / 0.15) ** 2) + 0.08 * math.exp(-((z - 0.42) / 0.15) ** 2),
        half_w_fn=lambda z: 0.385 - 0.03 * abs(z),
        drop_h=0.48, bone_w=w_body, tile="xanadu_khorjin_carpet", nz=13, nu=11,
    )
    # Red-lacquer inter-hump bridge frame + towering gilt-brass cloud-scroll bell-crest (`z = +0.05` right between twin humps!)
    for sx in (-0.35, 0.35):
        tx.add_tube([[sx, 1.44, -0.42], [sx, 1.44, 0.44]], [[0.028, 0.028]] * 2, w_body, "xanadu_red_lacquer", sub_v=(0.04, 0.48), n_seg=8)
    tx.add_torus([0.0, 1.66, 0.05], [0.0, 0.0, 1.0], 0.28, 0.026, w_body, "xanadu_red_lacquer", sub_v=(0.04, 0.48), arc0=0.05 * math.pi, arc1=0.95 * math.pi)
    tx.add_torus([0.0, 2.02, 0.05], [0.0, 0.0, 1.0], 0.15, 0.020, w_body, "brass_samovar_bell", sub_v=(0.04, 0.54), n_maj=16, n_min=6)
    for bx in (-0.09, 0.0, 0.09):
        tx.add_lathe([bx, 1.98, 0.05], [0.0, 1.0, 0.0], [(0.002, 0.0), (0.028, -0.02), (0.042, -0.08), (0.002, -0.08)], w_body, "brass_samovar_bell", sub_v=(0.04, 0.54), n_seg=10)
    tx.add_tube([[0.0, 2.17, 0.05], [0.0, 2.00, 0.01]], [[0.035, 0.035], [0.055, 0.055]], w_body, "brass_samovar_bell", sub_v=(0.62, 0.96), n_seg=10)
    # Twin waxed-oilcloth silk-bolt cylinders on upper flanks (`x = +-0.42`)
    for sx in (-1.0, 1.0):
        tx.add_lathe([sx * 0.42, 1.48, 0.04], [0.0, 0.0, 1.0], [(0.002, -0.44), (0.082, -0.44), (0.082, 0.44), (0.002, 0.44)], w_body, "xanadu_red_lacquer", sub_v=(0.54, 0.96), n_seg=14)
        for ez in (-0.43, 0.43):
            tx.add_torus([sx * 0.42, 1.48, ez], [0.0, 0.0, 1.0], 0.084, 0.010, w_body, "brass_samovar_bell", sub_v=(0.04, 0.54), n_maj=12, n_min=5)
    # Left (-X): Slung hammered copper/brass caravan samovar (footed urn + belly + chimney flue + side handles); Right (+X): Rattan brick-tea chests!
    tx.add_lathe([-0.50, 1.24, 0.05], [0.0, 1.0, 0.0], [
        (0.002, -0.18), (0.085, -0.17), (0.052, -0.11), (0.125, -0.01), (0.110, 0.10), (0.055, 0.15), (0.068, 0.19), (0.038, 0.20), (0.038, 0.29), (0.002, 0.30),
    ], w_body, "brass_samovar_bell", sub_v=(0.04, 0.54), n_seg=16)
    for hz_s in (-0.06, 0.16):
        tx.add_torus([-0.50, 1.27, hz_s], [1.0, 0.0, 0.0], 0.042, 0.008, w_body, "brass_samovar_bell", sub_v=(0.04, 0.54), n_maj=10, n_min=5)
    for dz_c in (-0.18, 0.22):
        tx.add_box([+0.49, 1.24, dz_c], [0.11, 0.15, 0.17], w_body, "rattan_tea_chest", rot3=rot_z(-0.14), bevel=0.12)

    return camel_mesh, tx.finalize()


def build_yak_xanadu_and_twohorns_tack() -> Tuple[Any, Any]:
    """Builds `Slot_Tack_XanaduSilkTea` and `Slot_Tack_TwoHorns` on `yak_Skeleton` (23 joints)."""
    bnames = [
        "Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "EarL", "EarR",
        "Tail1", "Tail2", "Tail3",
        "FrontL_Upper", "FrontL_Lower", "FrontL_Hoof",
        "FrontR_Upper", "FrontR_Lower", "FrontR_Hoof",
        "BackL_Upper", "BackL_Lower", "BackL_Hoof",
        "BackR_Upper", "BackR_Lower", "BackR_Hoof",
    ]
    w_yk = lambda p: spine_blend_4(float(p[2]), (-0.42, 0.00, 0.44))

    # 1. `Slot_Tack_XanaduSilkTea` (red-lacquer arch, towering brass pass bell-standard w/ yak-tail tug, rattan-bound tea chests)
    t_st = Cluster2SkinnedBuilder(bnames, CARAVAN_TILES)
    t_st.add_saddle_blanket((-0.46, 0.40), lambda z: 1.36 - 0.06 * z * z, lambda z: 0.435 - 0.03 * abs(z), 0.38, w_yk, "xanadu_khorjin_carpet")
    for za in (-0.28, 0.24):
        t_st.add_torus([0.0, 1.28, za], [0.0, 0.0, 1.0], 0.36, 0.028, w_yk, "xanadu_red_lacquer", sub_v=(0.04, 0.48), arc0=0.05 * math.pi, arc1=0.95 * math.pi)
    # Towering brass pass bell-standard (`y = 1.48 .. 2.22 m`) + yak-tail *tug* + pass bell
    t_st.add_tube([[0.0, 1.46, 0.22], [0.0, 2.20, 0.24]], [[0.020, 0.020], [0.014, 0.014]], w_yk, "brass_samovar_bell", sub_v=(0.04, 0.54), n_seg=10)
    t_st.add_torus([0.0, 2.12, 0.24], [1.0, 0.0, 0.0], 0.11, 0.014, w_yk, "brass_samovar_bell", sub_v=(0.04, 0.54), n_maj=14, n_min=5)
    t_st.add_lathe([0.0, 2.10, 0.24], [0.0, 1.0, 0.0], [(0.002, 0.0), (0.032, -0.02), (0.048, -0.09), (0.002, -0.09)], w_yk, "brass_samovar_bell", sub_v=(0.04, 0.54), n_seg=10)
    t_st.add_tube([[0.0, 2.02, 0.14], [0.0, 1.74, 0.09]], [[0.032, 0.032], [0.062, 0.062]], w_yk, "brass_samovar_bell", sub_v=(0.62, 0.96), n_seg=10)
    # Twin rattan-bound brick-tea chests + waxed silk bolt on flanks
    for sx in (-1.0, 1.0):
        for dz in (-0.20, 0.16):
            t_st.add_box([sx * 0.50, 1.06, dz], [0.11, 0.14, 0.155], w_yk, "rattan_tea_chest", rot3=rot_z(-sx * 0.14), bevel=0.12)
        t_st.add_lathe([sx * 0.44, 1.28, -0.02], [0.0, 0.0, 1.0], [(0.002, -0.34), (0.068, -0.34), (0.068, 0.34), (0.002, 0.34)], w_yk, "xanadu_red_lacquer", sub_v=(0.54, 0.96), n_seg=12)

    # 2. `Slot_Tack_TwoHorns` (tarred felt, juniper water-kegs, crampon bag, split-horn brow medallion)
    t_th = Cluster2SkinnedBuilder(bnames, CARAVAN_TILES)
    t_th.add_saddle_blanket((-0.46, 0.40), lambda z: 1.36 - 0.06 * z * z, lambda z: 0.435 - 0.03 * abs(z), 0.36, w_yk, "twohorns_tarred_felt")
    for za in (-0.26, 0.22):
        for sx in (-1.0, 1.0):
            t_th.add_tube([[sx * 0.40, 1.16, za], [-sx * 0.08, 1.54, za]], [[0.026, 0.026], [0.022, 0.022]], w_yk, "juniper_keg_horn", sub_v=(0.04, 0.48), n_seg=8)
    # Coopered juniper water-kegs w/ iron hoops + leather crampon bag w/ 4-point iron crampons
    for sx in (-1.0, 1.0):
        t_th.add_lathe([sx * 0.50, 1.08, 0.10], [0.0, 0.0, 1.0], [
            (0.002, -0.20), (0.115, -0.20), (0.135, 0.0), (0.115, 0.20), (0.002, 0.20),
        ], w_yk, "juniper_keg_horn", sub_v=(0.04, 0.48), n_seg=14)
        for hz_k in (-0.12, 0.12):
            t_th.add_torus([sx * 0.50, 1.08, 0.10 + hz_k], [0.0, 0.0, 1.0], 0.128, 0.009, w_yk, "iron_vault_crampon", n_maj=14, n_min=5)
        t_th.add_box([sx * 0.48, 1.08, -0.24], [0.085, 0.12, 0.12], w_yk, "harness_leather_rope", sub_v=(0.04, 0.48), rot3=rot_z(-sx * 0.14))
        t_th.add_torus([sx * 0.56, 1.08, -0.24], [sx, 0.0, 0.0], 0.068, 0.011, w_yk, "iron_vault_crampon", n_maj=8, n_min=4)
    # Swept Two-Horns split-horn brow medallion weighted 100% to `Head` (`Head` at (0, 0.94, 1.08))!
    t_th.add_lathe([0.0, 1.04, 1.28], [0.0, 0.25, 0.97], [(0.002, 0.0), (0.065, 0.005), (0.055, 0.025), (0.002, 0.030)], "Head", "brass_samovar_bell", sub_v=(0.04, 0.54), n_seg=12)
    for sx in (-1.0, 1.0):
        h_pts = catmull_rom([[sx * 0.02, 1.06, 1.29], [sx * 0.10, 1.16, 1.32], [sx * 0.15, 1.26, 1.25]], 8)
        t_th.add_tube(h_pts, [[0.022, 0.022], [0.018, 0.018], [0.015, 0.015], [0.013, 0.013], [0.010, 0.010], [0.008, 0.008], [0.005, 0.005], [0.002, 0.002]],
                      "Head", "juniper_keg_horn", sub_v=(0.56, 0.96), n_seg=8)

    return t_st.finalize(), t_th.finalize()


def build_glyptodont_xanadu_heavy_vault_tack() -> Any:
    """Builds `Slot_Tack_XanaduHeavyVault` on `pack-glyptodont_Skeleton` (Qud bullion / raw-opal iron strongbox cradle)."""
    bnames = [
        "Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "EarL", "EarR",
        "Tail1", "Tail2", "Tail3",
        "FrontL_Upper", "FrontL_Lower", "FrontL_Hoof",
        "FrontR_Upper", "FrontR_Lower", "FrontR_Hoof",
        "BackL_Upper", "BackL_Lower", "BackL_Hoof",
        "BackR_Upper", "BackR_Lower", "BackR_Hoof",
    ]
    w_gl = lambda p: spine_blend_4(float(p[2]), (-0.52, -0.04, 0.46))
    tv = Cluster2SkinnedBuilder(bnames, CARAVAN_TILES)

    tv.add_saddle_blanket((-0.56, 0.46), lambda z: 1.665 - 0.34 * ((z + 0.08) ** 2), lambda z: 0.76 - 0.18 * ((z + 0.06) ** 2),
                          0.48, w_gl, "xanadu_khorjin_carpet", nz=11, nu=11)
    for gz in (-0.32, 0.20):
        tv.add_torus([0.0, 1.12, gz], [0.0, 0.0, 1.0], 0.77, 0.024, w_gl, "iron_vault_crampon", arc0=-0.12 * math.pi, arc1=1.12 * math.pi, n_maj=18, n_min=6)
    # Iron-strapped dorsal strongbox cradle (`y = 1.63 .. 1.78`) + twin Qud bullion iron strongboxes + central raw-opal specimen vault!
    tv.add_box([0.0, 1.70, -0.05], [0.54, 0.07, 0.44], w_gl, "xanadu_red_lacquer", sub_v=(0.04, 0.48), bevel=0.08)
    for sx in (-0.34, 0.34):
        tv.add_box([sx, 1.92, -0.05], [0.18, 0.16, 0.34], w_gl, "iron_vault_crampon", bevel=0.10)
        tv.add_box([sx + (0.185 if sx > 0 else -0.185), 1.92, -0.05], [0.015, 0.065, 0.095], w_gl, "brass_samovar_bell", sub_v=(0.04, 0.54))
    # Central iron-barred Qud raw-opal & gold bullion specimen coffer + brass house standard
    tv.add_box([0.0, 1.90, -0.05], [0.13, 0.13, 0.28], w_gl, "opal_porcelain_lamp", sub_v=(0.72, 0.96), bevel=0.16)
    tv.add_box([0.0, 2.04, -0.05], [0.14, 0.025, 0.29], w_gl, "iron_vault_crampon", bevel=0.10)
    for bz_b in (-0.22, -0.05, 0.12):
        tv.add_box([0.0, 1.92, bz_b], [0.145, 0.135, 0.016], w_gl, "iron_vault_crampon", bevel=0.10)
    tv.add_lathe([0.0, 2.06, 0.22], [0.0, 1.0, 0.0], [(0.002, 0.0), (0.024, 0.0), (0.018, 0.32), (0.055, 0.36), (0.002, 0.42)], w_gl, "copper_fish_bullion", sub_v=(0.54, 0.96), n_seg=10)
    return tv.finalize()


def build_buffalo_reedlake_chakana_tack() -> Any:
    """Builds `Slot_Tack_ReedLakeChakanaPack` on `water-buffalo_Skeleton` (0 totems/formlines; chakana awayo + totora reed creels + Fish emblem)."""
    bnames = [
        "Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head", "EarL", "EarR",
        "Tail1", "Tail2", "Tail3",
        "FrontL_Upper", "FrontL_Lower", "FrontL_Hoof",
        "FrontR_Upper", "FrontR_Lower", "FrontR_Hoof",
        "BackL_Upper", "BackL_Lower", "BackL_Hoof",
        "BackR_Upper", "BackR_Lower", "BackR_Hoof",
    ]
    w_bf = lambda p: spine_blend_4(float(p[2]), (-0.48, -0.06, 0.44))
    tr = Cluster2SkinnedBuilder(bnames, CARAVAN_TILES)

    tr.add_saddle_blanket((-0.52, 0.38), lambda z: 1.435 - 0.05 * z * z, lambda z: 0.43 - 0.03 * abs(z),
                          0.42, w_bf, "reedlake_chakana", nz=11, nu=11)
    # Bundled golden totora-reed dorsal bolsters + twin plaited reed saltrice/fish creels on flanks
    for sx in (-1.0, 1.0):
        tr.add_lathe([sx * 0.28, 1.45, -0.06], [0.0, 0.0, 1.0], [(0.002, -0.44), (0.088, -0.42), (0.095, 0.0), (0.088, 0.42), (0.002, 0.44)],
                     w_bf, "totora_reed_weave", n_seg=12)
        for rz_b in (-0.28, 0.0, 0.28):
            tr.add_torus([sx * 0.28, 1.45, -0.06 + rz_b], [0.0, 0.0, 1.0], 0.094, 0.010, w_bf, "reedlake_chakana", n_maj=10, n_min=5)
        for dz_c in (-0.24, 0.14):
            tr.add_lathe([sx * 0.49, 1.12, dz_c], [0.0, 1.0, 0.0], [
                (0.002, -0.17), (0.105, -0.17), (0.140, 0.02), (0.130, 0.16), (0.105, 0.16), (0.002, 0.12),
            ], w_bf, "totora_reed_weave", n_seg=14)
    # Coiled totora mooring line across top + canonical Reed-Lake hammered copper Fish breast-pectoral (`Chest`)!
    tr.add_torus([0.0, 1.50, -0.06], [0.0, 1.0, 0.0], 0.18, 0.034, w_bf, "harness_leather_rope", sub_v=(0.56, 0.96), n_maj=14, n_min=6)
    tr.add_ellipsoid([0.0, 0.96, 0.68], [0.095, 0.052, 0.022], "Chest", "copper_fish_bullion", sub_v=(0.04, 0.48), n_lat=6, n_lon=10)
    tr.add_box([0.105, 0.96, 0.68], [0.035, 0.042, 0.012], "Chest", "copper_fish_bullion", sub_v=(0.04, 0.48), rot3=rot_z(0.45), bevel=0.25)
    return tr.finalize()


def build_remeshed_strongbow_mule_and_tack() -> Tuple[Any, Any, Any]:
    """
    Sculpts a ~10,500-tri muscular `strongbow_basalt_mule_Mesh` w/ laced alkali leather hoof-boots,
    plus `Slot_Tack_LavaTubePack` (< 1.35 m Choke-Gauge safe + cantilevered forward shutter-lantern + porcelain/opal coffers)
    and `Slot_Tack_TwoHornsSupply`, weighted cleanly to `strongbow_basalt_mule_Skeleton` (23 joints).
    """
    bones_world = [
        ("Pelvis",      ( 0.0000, 1.1552, -0.5616)),
        ("Spine",       ( 0.0000, 1.2256,  0.0000)),
        ("Chest",       ( 0.0000, 1.2160,  0.5304)),
        ("Neck1",       ( 0.0000, 1.3400,  0.6800)),
        ("Neck2",       ( 0.0000, 1.4800,  0.8400)),
        ("Head",        ( 0.0000, 1.5600,  0.9600)),
        ("EarL",        ( 0.1580, 1.6300,  0.9300)),
        ("EarR",        (-0.1580, 1.6300,  0.9300)),
        ("Tail1",       ( 0.0000, 1.1852, -0.7488)),
        ("Tail2",       ( 0.0000, 0.9242, -0.8863)),
        ("Tail3",       ( 0.0000, 0.6877, -0.9413)),
        ("FrontL_Up",   ( 0.1904, 1.1560,  0.5148)),
        ("FrontL_Lo",   ( 0.1904, 0.5350,  0.5248)),
        ("FrontL_Foot", ( 0.1904, 0.0500,  0.5348)),
        ("FrontR_Up",   (-0.1904, 1.1560,  0.5148)),
        ("FrontR_Lo",   (-0.1904, 0.5350,  0.5248)),
        ("FrontR_Foot", (-0.1904, 0.0500,  0.5348)),
        ("BackL_Up",    ( 0.1904, 1.1052, -0.5772)),
        ("BackL_Lo",    ( 0.1904, 0.5314, -0.6172)),
        ("BackL_Foot",  ( 0.1904, 0.0500, -0.5772)),
        ("BackR_Up",    (-0.1904, 1.1052, -0.5772)),
        ("BackR_Lo",    (-0.1904, 0.5314, -0.6172)),
        ("BackR_Foot",  (-0.1904, 0.0500, -0.5772)),
    ]
    bnames = [b[0] for b in bones_world]
    jmap = {b[0]: np.array(b[1], dtype=np.float64) for b in bones_world}
    acc = Cluster2SkinnedBuilder(bnames, CARAVAN_TILES)
    w_ml = lambda p: spine_blend_4(float(p[2]), (-0.48, 0.00, 0.50))

    # 1. Sculpted muscular pass-mule torso (`z = -0.88 .. +0.72`, 42 rings x 34 segs — pure anatomical width ~0.55 m, 0 baked boxes!)
    m_zs = np.linspace(-0.88, 0.72, 42)
    n_sm = 34
    angs_m = np.linspace(0.0, TAU, n_sm + 1); angs_m[-1] = 0.0
    Pm = np.zeros((len(m_zs), n_sm + 1, 3), dtype=np.float64)
    UVm = np.zeros((len(m_zs), n_sm + 1, 2), dtype=np.float64)
    Wgm = []
    for iz, zv in enumerate(m_zs):
        u_e = float(smoothstep(-0.88, -0.58, zv) * (1.0 - smoothstep(0.50, 0.72, zv)))
        tap = 0.10 + 0.90 * math.sqrt(max(0.0, u_e))
        if iz in (0, len(m_zs) - 1):
            tap = 0.004
        withers = 0.085 * math.exp(-(((zv - 0.44) / 0.18) ** 2))
        croup = 0.055 * math.exp(-(((zv + 0.48) / 0.20) ** 2))
        rx = (0.275 - 0.025 * (zv ** 2)) * tap
        yc = 1.21
        ry_u = (0.275 + withers + croup) * tap
        ry_d = (0.285 + 0.055 * math.exp(-(((zv - 0.18) / 0.34) ** 2))) * tap
        row_w = []
        for ia, a in enumerate(angs_m):
            sa, ca = math.sin(a), math.cos(a)
            wp = np.array([rx * sa, yc + (ry_u * ca if ca >= 0.0 else ry_d * ca), float(zv)])
            Pm[iz, ia] = wp
            UVm[iz, ia] = acc.map_uv("basalt_mule_coat", ia / float(n_sm), iz / float(len(m_zs) - 1), sub_v=(0.04, 0.60))
            row_w.append(w_ml(wp))
        Wgm.append(row_w)
    acc.add_grid(Pm, UVm, Wgm, closed_u=True, flip=True)

    # 2. Muscular crest neck & Roman-nosed mule skull (`Neck1 -> Neck2 -> Head`, 30 rings x 26 segs) + jaw + nostrils + hogged mane + long ears
    m_neck = catmull_rom([
        [0.0, 1.24, 0.50, 0.185, 0.235],
        [0.0, 1.36, 0.69, 0.145, 0.205],
        [0.0, 1.50, 0.85, 0.120, 0.175],
        [0.0, 1.60, 0.96, 0.118, 0.145],
        [0.0, 1.54, 1.12, 0.092, 0.112],
        [0.0, 1.45, 1.27, 0.068, 0.082],
        [0.0, 1.39, 1.37, 0.052, 0.056],
    ], 30)
    acc.add_tube(m_neck[:, :3], m_neck[:, 3:5], lambda s: chain_w(s, ["Chest", "Neck1", "Neck2", "Head", "Head", "Head"]),
                 "basalt_mule_coat", sub_v=(0.04, 0.60), n_seg=26)

    # Sculpted lower jaw, poll forelock & flared pass-mule nostrils
    acc.add_tube([[0.0, 1.48, 1.02], [0.0, 1.41, 1.18], [0.0, 1.36, 1.33]],
                 [[0.072, 0.045], [0.054, 0.036], [0.038, 0.025]], "Head", "basalt_mule_coat", sub_v=(0.08, 0.55), n_seg=12)
    acc.add_tube([[0.0, 1.69, 0.96], [0.0, 1.65, 1.05], [0.0, 1.58, 1.10]],
                 [[0.036, 0.028], [0.028, 0.020], [0.012, 0.008]], "Head", "basalt_mule_coat", sub_v=(0.66, 0.96), n_seg=10)
    for sx_n in (-1.0, 1.0):
        acc.add_ellipsoid([sx_n * 0.038, 1.425, 1.345], [0.015, 0.018, 0.024], "Head", "camel_pads_hooves", sub_v=(0.52, 0.72), n_lat=6, n_lon=8)

    # Hogged upright mountain-mule mane crest (`Chest -> Neck1 -> Neck2 -> Head`)
    mane_pts = catmull_rom([[0.0, 1.48, 0.48], [0.0, 1.58, 0.68], [0.0, 1.68, 0.84], [0.0, 1.72, 0.97]], 16)
    acc.add_tube(mane_pts, [[0.022, 0.065]] * 16, lambda s: chain_w(s, ["Chest", "Neck1", "Neck2", "Head"]),
                 "basalt_mule_coat", sub_v=(0.66, 0.96), n_seg=12)

    # Long furry inward-tipped pass-mule ears (`EarL`, `EarR`) + glossy eyes + mountain leather halter
    for sx, eb in ((1.0, "EarL"), (-1.0, "EarR")):
        acc.add_ellipsoid([sx * 0.104, 1.585, 1.045], [0.016, 0.020, 0.022], "Head", "camel_pads_hooves", sub_v=(0.80, 0.96), n_lat=8, n_lon=10)
        ep = jmap[eb]
        e_pts = catmull_rom([
            ep - np.array([sx * 0.04, 0.02, 0.0]),
            ep + np.array([sx * 0.02, 0.10, -0.01]),
            ep + np.array([sx * 0.03, 0.21, -0.02]),
            ep + np.array([sx * 0.01, 0.27, -0.01]),
        ], 12)
        e_rs = [[0.032, 0.022], [0.040, 0.024], [0.044, 0.024], [0.042, 0.022], [0.038, 0.020], [0.034, 0.018],
                [0.028, 0.016], [0.022, 0.014], [0.016, 0.011], [0.011, 0.008], [0.007, 0.006], [0.003, 0.003]]
        acc.add_tube(e_pts, e_rs, lambda u, b=eb: {"Head": max(0.0, 1.0 - 2.0 * u), b: min(1.0, 2.0 * u)},
                     "basalt_mule_coat", sub_v=(0.04, 0.60), n_seg=12)

    acc.add_torus([0.0, 1.45, 1.26], [0.0, -0.45, 0.89], 0.076, 0.010, "Head", "harness_leather_rope", sub_v=(0.04, 0.48), n_maj=14, n_min=6)
    acc.add_torus([0.0, 1.58, 1.00], [0.0, 0.35, 0.94], 0.122, 0.010, "Head", "harness_leather_rope", sub_v=(0.04, 0.48), n_maj=14, n_min=6)

    # 3. 4 Articulated Legs (`FrontL/R_Up/Lo/Foot`, `BackL/R_Up/Lo/Foot`) shod in Laced Alkali Leather Hoof-Boots!
    for pre, top_b in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        p_up, p_lo, p_ft = jmap[f"{pre}_Up"], jmap[f"{pre}_Lo"], jmap[f"{pre}_Foot"]
        lb = [f"{pre}_Up", f"{pre}_Lo", f"{pre}_Foot"]
        rings_m = []
        for k in range(9):
            u = k / 8.0
            c = p_up * (1.0 - u) + p_lo * u
            sw = 1.08 if k == 8 else (1.0 + 0.18 * math.sin(math.pi * u))
            rx = (0.105 * (1 - u) + 0.056 * u) * sw
            rz = (0.120 * (1 - u) + 0.062 * u) * sw
            wt = max(0.0, 0.38 * (1.0 - u / 0.40))
            wl = max(0.0, 0.38 * (u - 0.65) / 0.35)
            rings_m.append((c, rx, rz, {top_b: wt, lb[0]: 1.0 - wt - wl, lb[1]: wl}))
        # Cannon bone down to boot cuff (`y ~ 0.24 m`)
        p_cuff = p_lo * 0.38 + p_ft * 0.62
        for k in range(1, 7):
            u = k / 6.0
            c = p_lo * (1.0 - u) + p_cuff * u
            rx = 0.054 * (1 - u) + 0.046 * u
            rz = 0.058 * (1 - u) + 0.050 * u
            wu = max(0.0, 0.28 * (1.0 - u / 0.40))
            rings_m.append((c, rx, rz, {lb[0]: wu, lb[1]: 1.0 - wu}))

        n_sl = 16
        angs_l = np.linspace(0.0, TAU, n_sl + 1); angs_l[-1] = 0.0
        Pl = np.zeros((len(rings_m), n_sl + 1, 3), dtype=np.float64)
        UVl = np.zeros((len(rings_m), n_sl + 1, 2), dtype=np.float64)
        Wgl = []
        for ir, (ctr, rx, rz, wd) in enumerate(rings_m):
            Wgl.append([wd] * (n_sl + 1))
            for ia, a in enumerate(angs_l):
                Pl[ir, ia] = np.array([ctr[0] + rx * math.sin(a), ctr[1], ctr[2] + rz * math.cos(a)])
                UVl[ir, ia] = acc.map_uv("basalt_mule_coat", ia / float(n_sl), ir / float(len(rings_m) - 1), sub_v=(0.04, 0.60))
        acc.add_grid(Pl, UVl, Wgl, closed_u=True, flip=True)

        # Sculpted Greased Cuir-Bouilli Alkali Leather Hoof-Boot (`y = 0.24 -> 0.000 m`, cuff strap + laced vamp + iron-studded basalt sole!)
        bz = p_ft[2] + 0.018
        boot_rings = [
            (p_cuff + np.array([0.0, 0.015, 0.0]),  0.046, 0.050, 0.000, {lb[1]: 0.75, lb[2]: 0.25}, 0.06),
            (p_cuff,                                0.058, 0.062, 0.004, {lb[1]: 0.65, lb[2]: 0.35}, 0.14),
            (np.array([p_ft[0], 0.155, p_ft[2]]),   0.056, 0.062, 0.008, {lb[1]: 0.35, lb[2]: 0.65}, 0.32),
            (np.array([p_ft[0], 0.085, bz]),        0.066, 0.074, 0.018, {lb[2]: 1.0},               0.52),
            (np.array([p_ft[0], 0.032, bz + 0.01]), 0.076, 0.088, 0.026, {lb[2]: 1.0},               0.74),
            (np.array([p_ft[0], 0.008, bz + 0.01]), 0.078, 0.090, 0.026, {lb[2]: 1.0},               0.88),
            (np.array([p_ft[0], 0.000, bz + 0.01]), 0.075, 0.086, 0.024, {lb[2]: 1.0},               0.94),
            (np.array([p_ft[0], 0.000, bz + 0.01]), 0.002, 0.002, 0.000, {lb[2]: 1.0},               0.98),
        ]
        Pb = np.zeros((len(boot_rings), n_sl + 1, 3), dtype=np.float64)
        UVb = np.zeros((len(boot_rings), n_sl + 1, 2), dtype=np.float64)
        Wgb = []
        for ir, (ctr, rx, rz, zt, wd, vv) in enumerate(boot_rings):
            Wgb.append([wd] * (n_sl + 1))
            for ia, a in enumerate(angs_l):
                sa, ca = math.sin(a), math.cos(a)
                Pb[ir, ia] = np.array([ctr[0] + rx * sa, ctr[1], ctr[2] + rz * ca + (zt if ca > 0 else 0.0)])
                UVb[ir, ia] = acc.map_uv("alkali_hoof_boot", ia / float(n_sl), vv, sub_v=(0.02, 0.98))
        acc.add_grid(Pb, UVb, Wgb, closed_u=True, flip=True)
        # Top rawhide buckle strap around boot cuff
        acc.add_torus(p_cuff - np.array([0.0, 0.015, 0.0]), [0.0, 1.0, 0.0], 0.058, 0.008, {lb[1]: 0.55, lb[2]: 0.45}, "brass_samovar_bell", sub_v=(0.04, 0.52), n_maj=12, n_min=5)

    # 4. Switched mountain-mule tail (`Tail1..3`)
    mt_pts = catmull_rom([jmap["Tail1"], jmap["Tail2"], jmap["Tail3"], jmap["Tail3"] + np.array([0.0, -0.18, -0.02])], 14)
    mt_rs = [[0.036, 0.038]] * 4 + [[0.052, 0.056]] * 6 + [[0.038, 0.042]] * 2 + [[0.014, 0.016]] * 2
    acc.add_tube(mt_pts, mt_rs, lambda u: chain_w(u, ["Tail1", "Tail2", "Tail3"]), "basalt_mule_coat", sub_v=(0.66, 0.96), n_seg=12)

    mule_mesh = acc.finalize(ground_snap=True)
    mule_tris = len(mule_mesh[6]) // 3
    assert 9600 <= mule_tris <= 11600, f"strongbow_basalt_mule_Mesh tri count {mule_tris} outside ~10k-11k target!"

    # 5. `Slot_Tack_LavaTubePack` (STRICTLY < 1.35 m width clearing the 3.5 m Choke-Gauge + cantilevered forward shutter-lantern + porcelain/opal coffers!)
    tl = Cluster2SkinnedBuilder(bnames, CARAVAN_TILES)
    tl.add_saddle_blanket((-0.44, 0.40), lambda z: 1.50 - 0.04 * z * z, lambda z: 0.285 - 0.02 * abs(z), 0.34, w_ml, "twohorns_tarred_felt", nz=11, nu=9)
    # Narrow wrought-iron-bound choke-gauge pack frame (`x` strictly inside +-0.48 m -> total W ~ 0.96 m << 1.35 m!)
    for za in (-0.30, 0.02, 0.30):
        tl.add_torus([0.0, 1.40, za], [0.0, 0.0, 1.0], 0.29, 0.018, w_ml, "iron_vault_crampon", arc0=0.0, arc1=math.pi, n_maj=14, n_min=5)
    for sx in (-1.0, 1.0):
        tl.add_box([sx * 0.29, 1.38, 0.0], [0.018, 0.024, 0.38], w_ml, "iron_vault_crampon")
        # Twin slim iron-cornered celadon porcelain & Qud raw-opal coffers tucked close against flanks (`max |x| ~ 0.47 m`)
        tl.add_box([sx * 0.37, 1.24, -0.16], [0.085, 0.135, 0.155], w_ml, "opal_porcelain_lamp", sub_v=(0.02, 0.35), rot3=rot_z(-sx * 0.08), bevel=0.10)
        tl.add_box([sx * 0.37, 1.24,  0.17], [0.085, 0.135, 0.155], w_ml, "opal_porcelain_lamp", sub_v=(0.72, 0.96), rot3=rot_z(-sx * 0.08), bevel=0.10)
        for cz in (-0.16, 0.17):
            tl.add_box([sx * 0.37, 1.24, cz], [0.090, 0.140, 0.020], w_ml, "iron_vault_crampon")

    # Cantilevered forward gooseneck iron boom + shuttered horn-pane lava-tube lantern suspended ahead of poll!
    boom_pts = catmull_rom([
        [0.0, 1.66, 0.30],
        [0.0, 1.88, 0.56],
        [0.0, 1.98, 0.88],
        [0.0, 1.96, 1.16],
        [0.0, 1.88, 1.24],
    ], 14)
    tl.add_tube(boom_pts, [[0.018, 0.018]] * 10 + [[0.014, 0.014]] * 4,
                lambda u: chain_w(u, ["Chest", "Neck1", "Neck2", "Head"]), "iron_vault_crampon", n_seg=8)
    # Shuttered bullseye lantern body hanging from boom tip (`(0.0, 1.76, 1.24)` weighted to `Head`)
    tl.add_lathe([0.0, 1.76, 1.24], [0.0, 1.0, 0.0], [
        (0.002, -0.09), (0.056, -0.09), (0.062, -0.05), (0.062, 0.05), (0.072, 0.07), (0.036, 0.11), (0.002, 0.12),
    ], "Head", "opal_porcelain_lamp", sub_v=(0.40, 0.66), n_seg=12)
    tl.add_torus([0.0, 1.76, 1.29], [0.0, 0.0, 1.0], 0.044, 0.010, "Head", "iron_vault_crampon", n_maj=12, n_min=5)

    lava_pack = tl.finalize()
    lava_w = float(lava_pack[0][:, 0].max() - lava_pack[0][:, 0].min())
    assert lava_w < 1.35, f"Slot_Tack_LavaTubePack width {lava_w:.3f}m exceeds 1.35m Choke-Gauge limit!"

    # 6. `Slot_Tack_TwoHornsSupply` (Tarred slate/sulfur blanket, coopered sinter water-kegs, split-tally bundle & coiled rescue rope)
    ts = Cluster2SkinnedBuilder(bnames, CARAVAN_TILES)
    ts.add_saddle_blanket((-0.46, 0.40), lambda z: 1.50 - 0.04 * z * z, lambda z: 0.285 - 0.02 * abs(z), 0.36, w_ml, "twohorns_tarred_felt", nz=11, nu=9)
    for za in (-0.26, 0.22):
        for sx in (-1.0, 1.0):
            ts.add_tube([[sx * 0.27, 1.34, za], [-sx * 0.06, 1.66, za]], [[0.022, 0.022], [0.018, 0.018]], w_ml, "juniper_keg_horn", sub_v=(0.04, 0.48), n_seg=8)
    for sx in (-1.0, 1.0):
        ts.add_lathe([sx * 0.39, 1.24, 0.10], [0.0, 0.0, 1.0], [(0.002, -0.18), (0.105, -0.18), (0.122, 0.0), (0.105, 0.18), (0.002, 0.18)], w_ml, "juniper_keg_horn", sub_v=(0.04, 0.48), n_seg=14)
        ts.add_box([sx * 0.38, 1.24, -0.22], [0.085, 0.12, 0.13], w_ml, "harness_leather_rope", sub_v=(0.04, 0.48), rot3=rot_z(-sx * 0.12))
    ts.add_torus([0.0, 1.56, -0.02], [0.0, 1.0, 0.0], 0.15, 0.028, w_ml, "harness_leather_rope", sub_v=(0.56, 0.96), n_maj=14, n_min=6)

    return mule_mesh, lava_pack, ts.finalize()


# ==============================================================================
# 6. IDEMPOTENT BINARY GLB PATCHER FOR `fauna_rigged.glb` & `frontier_endemic_fauna_rigged.glb`
# ==============================================================================

def _read_glb(path: Path) -> Tuple[Dict[str, Any], bytes]:
    raw = path.read_bytes()
    magic, ver, _ = struct.unpack("<III", raw[:12])
    assert magic == 0x46546C67 and ver == 2, f"Invalid GLB header in {path}"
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
    return b[off:off + int(bv["byteLength"])]


def patch_existing_fauna_glb(
    glb_path: Path,
    mat_name: str,
    atlas_maps: Tuple[bytes, bytes, bytes],
    remesh_jobs: List[Tuple[str, str, Any]],        # (species_root_name, mesh_node_name, mtuple)
    tack_jobs: List[Tuple[str, str, Any]],          # (species_root_name, tack_node_name, mtuple)
) -> None:
    src_j, src_b = _read_glb(glb_path)

    # Scope idempotent removal strictly to `(species_root_name, tack_node_name)` pairs!
    target_tack_pairs = {(sp_nm, tk_nm) for sp_nm, tk_nm, _ in tack_jobs}
    remesh_mesh_names = {m_nm for _, m_nm, _ in remesh_jobs}

    drop_node_ids: set[int] = set()
    for ri in src_j["scenes"][0]["nodes"]:
        sp_nm = src_j["nodes"][ri].get("name", "")
        for ci in src_j["nodes"][ri].get("children", []):
            cnm = src_j["nodes"][ci].get("name", "")
            if (sp_nm, cnm) in target_tack_pairs:
                drop_node_ids.add(ci)
    drop_mesh_ids = {int(src_j["nodes"][ni]["mesh"]) for ni in drop_node_ids if "mesh" in src_j["nodes"][ni]}

    # Rebuild materials (strip previous `mat_name` if re-running, keep all other materials & their referenced textures)
    keep_mat_old_to_new: Dict[int, int] = {}
    new_materials: List[Dict[str, Any]] = []
    used_tex_old: set[int] = set()
    for mi, mat in enumerate(src_j["materials"]):
        if mat.get("name") == mat_name:
            continue
        keep_mat_old_to_new[mi] = len(new_materials)
        new_materials.append(json.loads(json.dumps(mat)))

    # Only collect textures actually used by surviving non-remeshed primitives!
    surviving_mats_used: set[int] = set()
    for mi, m in enumerate(src_j["meshes"]):
        if mi in drop_mesh_ids or m.get("name") in remesh_mesh_names:
            continue
        for pr in m["primitives"]:
            old_mat_i = int(pr["material"])
            if old_mat_i in keep_mat_old_to_new:
                surviving_mats_used.add(old_mat_i)

    # Filter `new_materials` to surviving materials so no orphaned textures linger
    keep_mat_old_to_new.clear()
    new_materials.clear()
    for mi, mat in enumerate(src_j["materials"]):
        if mat.get("name") == mat_name or mi not in surviving_mats_used:
            continue
        keep_mat_old_to_new[mi] = len(new_materials)
        new_materials.append(json.loads(json.dumps(mat)))
        pbr = mat.get("pbrMetallicRoughness", {})
        for tref in (pbr.get("baseColorTexture"), pbr.get("metallicRoughnessTexture"), mat.get("normalTexture"), mat.get("occlusionTexture")):
            if tref and "index" in tref:
                used_tex_old.add(int(tref["index"]))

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
        if mc.get("name") not in remesh_mesh_names:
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

    tex_old_to_new: Dict[int, int] = {}
    img_old_to_new: Dict[int, int] = {}
    new_textures: List[Dict[str, Any]] = []
    new_images: List[Dict[str, Any]] = []
    bv_old_to_new: Dict[int, int] = {}
    new_bvs: List[Dict[str, Any]] = []
    bin_chunks: List[bytes] = []
    byte_off = 0

    def append_bv(raw: bytes, target: Optional[int] = None, stride: Optional[int] = None) -> int:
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

    def copy_bv(old_bvi: int) -> int:
        if old_bvi in bv_old_to_new:
            return bv_old_to_new[old_bvi]
        obv = src_j["bufferViews"][old_bvi]
        nbvi = append_bv(_extract_bv_bytes(src_j, src_b, old_bvi), obv.get("target"), obv.get("byteStride"))
        bv_old_to_new[old_bvi] = nbvi
        return nbvi

    for old_ti in sorted(used_tex_old):
        ot = src_j["textures"][old_ti]
        old_ii = int(ot["source"])
        if old_ii not in img_old_to_new:
            oi = src_j["images"][old_ii]
            ni_img = len(new_images)
            new_images.append({"name": oi.get("name", f"img_{ni_img}"), "bufferView": copy_bv(int(oi["bufferView"])), "mimeType": oi.get("mimeType", "image/jpeg")})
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

    def copy_acc(old_ai: int) -> int:
        if old_ai in acc_old_to_new:
            return acc_old_to_new[old_ai]
        oa = json.loads(json.dumps(src_j["accessors"][old_ai]))
        oa["bufferView"] = copy_bv(int(oa["bufferView"]))
        nai = len(new_accs)
        new_accs.append(oa)
        acc_old_to_new[old_ai] = nai
        return nai

    def _read_src_acc(ai: int) -> np.ndarray:
        a = src_j["accessors"][ai]
        bv = src_j["bufferViews"][a["bufferView"]]
        dt = CT_DTYPE[a["componentType"]]
        nc = TYPE_NC[a["type"]]
        off = int(bv.get("byteOffset", 0)) + int(a.get("byteOffset", 0))
        arr = np.frombuffer(src_b, dt, int(a["count"]) * nc, off).copy()
        return arr.reshape(int(a["count"]), nc) if nc > 1 else arr

    def add_new_acc(arr: np.ndarray, kind: str, target: Optional[int] = None, normalized: bool = False, minmax: bool = False) -> int:
        ac = np.ascontiguousarray(arr)
        ct = {np.dtype(np.float32): 5126, np.dtype(np.uint8): 5121, np.dtype(np.uint16): 5123, np.dtype(np.uint32): 5125}[ac.dtype]
        bvi = append_bv(ac.tobytes(), target=target)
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

    for m in new_meshes:
        if m.get("name") in remesh_mesh_names:
            continue
        for pr in m["primitives"]:
            old_attrs = dict(pr["attributes"])
            old_idx_i = int(pr["indices"])
            new_attrs = {k: copy_acc(int(v)) for k, v in old_attrs.items() if k != "COLOR_0"}
            if "TANGENT" not in new_attrs:
                P_s = _read_src_acc(int(old_attrs["POSITION"]))
                N_s = _read_src_acc(int(old_attrs["NORMAL"]))
                UV_s = _read_src_acc(int(old_attrs["TEXCOORD_0"]))
                IDX_s = _read_src_acc(old_idx_i).astype(np.uint32)
                new_attrs["TANGENT"] = add_new_acc(compute_lengyel_tangents(P_s, N_s, UV_s, IDX_s), "VEC4", 34962)
            pr["attributes"] = new_attrs
            pr["indices"] = copy_acc(old_idx_i)
    for sk in new_skins:
        sk["inverseBindMatrices"] = copy_acc(int(sk["inverseBindMatrices"]))
    for an in new_anims:
        for sp in an["samplers"]:
            sp["input"] = copy_acc(int(sp["input"]))
            sp["output"] = copy_acc(int(sp["output"]))

    # Register new 1K PBR material
    alb_b, nrm_b, orm_b = atlas_maps
    tb = len(new_textures)
    for sfx, jb in (("albedo", alb_b), ("normal", nrm_b), ("orm", orm_b)):
        ii = len(new_images)
        new_images.append({"name": f"{mat_name}_{sfx}", "bufferView": append_bv(jb), "mimeType": "image/jpeg"})
        new_textures.append({"sampler": 0, "source": ii})
    c2_mat_i = len(new_materials)
    new_materials.append({
        "name": mat_name,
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

    def make_prim(mtuple) -> Dict[str, Any]:
        P, N, T, UV, JT, WT, IDX = mtuple
        return {
            "attributes": {
                "POSITION":   add_new_acc(P, "VEC3", 34962, minmax=True),
                "NORMAL":     add_new_acc(N, "VEC3", 34962),
                "TANGENT":    add_new_acc(T, "VEC4", 34962),
                "TEXCOORD_0": add_new_acc(UV, "VEC2", 34962),
                "JOINTS_0":   add_new_acc(JT, "VEC4", 34962),
                "WEIGHTS_0":  add_new_acc(WT, "VEC4", 34962, normalized=True),
            },
            "indices": add_new_acc(IDX, "SCALAR", 34963),
            "material": c2_mat_i,
        }

    # 1. Apply in-place high-detail remeshes (`bactrian-camel_Mesh`, `strongbow_basalt_mule_Mesh`)
    for sp_nm, m_nm, mtuple in remesh_jobs:
        sp_root_i = next(ri for ri in new_root_indices if new_nodes[ri]["name"] == sp_nm)
        m_node_i = next(ci for ci in new_nodes[sp_root_i]["children"] if new_nodes[ci]["name"] == m_nm)
        mi_target = int(new_nodes[m_node_i]["mesh"])
        new_meshes[mi_target] = {"name": m_nm, "primitives": [make_prim(mtuple)]}
        print(f"  [REMESH] {sp_nm:<24} :: {m_nm:<28} -> {len(mtuple[6])//3:5d} tris (mat={mat_name})")

    # 2. Attach new cultural `Slot_Tack_*` skinned child nodes
    for sp_nm, tk_nm, mtuple in tack_jobs:
        sp_root_i = next(ri for ri in new_root_indices if new_nodes[ri]["name"] == sp_nm)
        sp_skin_i = next(i for i, sk in enumerate(new_skins) if sk["name"] == f"{sp_nm}_Skeleton")
        mi = len(new_meshes)
        new_meshes.append({"name": tk_nm, "primitives": [make_prim(mtuple)]})
        ni = len(new_nodes)
        new_nodes.append({"name": tk_nm, "mesh": mi, "skin": sp_skin_i, "extras": {"tack_slot": True, "species": sp_nm}})
        new_nodes[sp_root_i].setdefault("children", []).append(ni)
        print(f"  [TACK]   {sp_nm:<24} <- {tk_nm:<28} | {len(mtuple[6])//3:5d} tris (skin={new_skins[sp_skin_i]['name']})")

    bin_blob = b"".join(bin_chunks)
    bin_blob += b"\x00" * ((-len(bin_blob)) % 4)
    out_j: Dict[str, Any] = {
        "asset": {"version": "2.0", "generator": "Krator build_cluster2_fauna_and_tack.py"},
        "scene": 0,
        "scenes": [{"name": src_j["scenes"][0].get("name", "FaunaRigged"), "nodes": new_root_indices}],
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
    glb_path.write_bytes(raw_out)
    print(f"[SUCCESS] Patched {glb_path.relative_to(REPO_ROOT).as_posix()} ({total/(1024*1024):.2f} MiB, {len(new_root_indices)} species, {len(new_meshes)} meshes, {len(new_anims)} clips).")


def main() -> None:
    # 1. Build 9-species `abyss_outlands_fauna_rigged.glb`
    build_abyss_outlands_pack_glb()

    # 2. Bake shared 1K Caravan/Remesh PBR Atlas & patch `fauna_rigged.glb` + `frontier_endemic_fauna_rigged.glb`
    print("=== [2/3] Remeshing `bactrian-camel` & Adding Xanadu / Two-Horns / Reed-Lake Tack in `fauna_rigged.glb` ===")
    caravan_maps = bake_caravan_remesh_atlas()
    camel_mesh, camel_xanadu_tack = build_remeshed_bactrian_camel_and_tack()
    yak_silk_tea, yak_two_horns = build_yak_xanadu_and_twohorns_tack()
    glyp_heavy_vault = build_glyptodont_xanadu_heavy_vault_tack()
    buf_reedlake = build_buffalo_reedlake_chakana_tack()

    patch_existing_fauna_glb(
        FAUNA_CORE_GLB,
        "Cluster2CaravanRemeshPBR",
        caravan_maps,
        remesh_jobs=[("bactrian-camel", "bactrian-camel_Mesh", camel_mesh)],
        tack_jobs=[
            ("bactrian-camel",  "Slot_Tack_XanaduCaravan",       camel_xanadu_tack),
            ("yak",             "Slot_Tack_XanaduSilkTea",       yak_silk_tea),
            ("yak",             "Slot_Tack_TwoHorns",            yak_two_horns),
            ("pack-glyptodont", "Slot_Tack_XanaduHeavyVault",    glyp_heavy_vault),
            ("water-buffalo",   "Slot_Tack_ReedLakeChakanaPack", buf_reedlake),
        ],
    )

    print("=== [3/3] Remeshing `strongbow_basalt_mule` & Adding Lava-Tube / Two-Horns Tack in `frontier_endemic_fauna_rigged.glb` ===")
    mule_mesh, mule_lava_pack, mule_twohorns_supply = build_remeshed_strongbow_mule_and_tack()
    patch_existing_fauna_glb(
        FAUNA_FRONTIER_GLB,
        "Cluster2FrontierMulePBR",
        caravan_maps,
        remesh_jobs=[("strongbow_basalt_mule", "strongbow_basalt_mule_Mesh", mule_mesh)],
        tack_jobs=[
            ("strongbow_basalt_mule", "Slot_Tack_LavaTubePack",   mule_lava_pack),
            ("strongbow_basalt_mule", "Slot_Tack_TwoHornsSupply", mule_twohorns_supply),
        ],
    )


if __name__ == "__main__":
    main()
