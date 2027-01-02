#!/usr/bin/env python3
"""Convert Meshy's pneumatic gate-gun GLB into a 5-node articulated, animated glTF 2.0 GLB.

Node hierarchy (canonical Krator frame: +Y up, +Z forward muzzle/harpoon, pedestal at (0,y,0)):
  Base_Pedestal                origin (0, 0, 0)
    └── Pivot_Yaw              translation (0, y_swivel, 0)         [yaw around +Y]
          └── Pivot_Pitch      translation (0, y_trunnion-y_swivel, 0) [pitch around +X; -rot_x = muzzle UP]
                └── Pivot_RecoilBarrel   translation (0, 0, 0)      [recoils along -Z]
                      └── Pivot_Harpoon  translation (0, 0, 0)      [launches along +Z]

Embedded glTF 2.0 animations:
  - idle_loop  (2.40 s): subtle pneumatic standby breathing & pressure settle
  - aim_sweep  (4.00 s): smooth yaw traverse (-28..+28 deg) + pitch sweep (-16..+28 deg)
  - fire_shot  (1.65 s): breech tremor -> snap harpoon launch (+1.82 m) + barrel recoil (-0.14 m)
                         + muzzle climb (+5.0 deg) -> hydraulic recovery -> smooth harpoon winch reload

Preserves all original 1K Meshy PBR textures (baseColor, metallicRoughness, normal) verbatim and adds
watertight dark-iron / brass / forged-steel mechanical caps, trunnion axle bosses, recoil slide collar,
dark muzzle bore liner, and extended steel harpoon shaft so zero open seams appear at any pose.

Usage:
  python3 tools/articulate_pneumatic_gategun.py --src /tmp/gategun_orig.glb \
      --out godot/data/props/xanadu_landmarks/meshy_ranger_pneumatic_gategun.glb
"""
from __future__ import annotations

import argparse
import json
import math
import os
import sys
from typing import Any

import numpy as np
from scipy.spatial import cKDTree

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(REPO_ROOT, "core", "charactermodels", "tools"))
import glbio  # noqa: E402


# ---------------------------------------------------------------------------
# Exact triangle-mesh plane slicer (preserves POSITION, NORMAL, TEXCOORD_0)
# ---------------------------------------------------------------------------

def _split_mesh_by_plane(
    pos: np.ndarray,
    nrm: np.ndarray,
    uv: np.ndarray,
    tri: np.ndarray,
    axis: int,
    value: float,
    subset_mask: np.ndarray | None = None,
) -> tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Slice triangles that cross `coord[axis] == value` into exact sub-triangles.

    If `subset_mask` is given (bool array of len(tri)), only triangles where subset_mask is True
    are split; other triangles are kept verbatim.

    Returns (new_pos, new_nrm, new_uv, new_tri, side_ge) where side_ge[i] is True if triangle i
    lies on the `>= value` side (by centroid).
    """
    pos_list = [pos.astype(np.float64)]
    nrm_list = [nrm.astype(np.float64)]
    uv_list = [uv.astype(np.float64)]
    next_v = len(pos)

    d = pos[:, axis] - value
    tri_d = d[tri]  # (M, 3)

    eps = 1e-6
    all_ge = (tri_d >= -eps).all(axis=1)
    all_le = (tri_d <= eps).all(axis=1)
    cross = ~(all_ge | all_le)
    if subset_mask is not None:
        cross = cross & subset_mask

    kept_tris = tri[~cross]
    kept_sides = pos[kept_tris, axis].mean(axis=1) >= value

    new_tris: list[tuple[int, int, int]] = []
    new_sides: list[bool] = []
    add_p: list[np.ndarray] = []
    add_n: list[np.ndarray] = []
    add_u: list[np.ndarray] = []

    def _interp(i0: int, i1: int, d0: float, d1: float) -> int:
        nonlocal next_v
        t = d0 / (d0 - d1)
        t = max(0.0, min(1.0, float(t)))
        p = pos[i0] * (1.0 - t) + pos[i1] * t
        p[axis] = value
        n = nrm[i0] * (1.0 - t) + nrm[i1] * t
        nl = float(np.linalg.norm(n))
        n = n / nl if nl > 1e-9 else np.array([0.0, 1.0, 0.0])
        u = uv[i0] * (1.0 - t) + uv[i1] * t
        add_p.append(p)
        add_n.append(n)
        add_u.append(u)
        idx = next_v
        next_v += 1
        return idx

    cross_indices = np.nonzero(cross)[0]
    for ti in cross_indices:
        v0, v1, v2 = int(tri[ti, 0]), int(tri[ti, 1]), int(tri[ti, 2])
        dv = [float(d[v0]), float(d[v1]), float(d[v2])]
        vs = [v0, v1, v2]
        ge_flags = [dv[0] >= 0.0, dv[1] >= 0.0, dv[2] >= 0.0]
        n_ge = sum(ge_flags)
        if n_ge == 0 or n_ge == 3:
            new_tris.append((v0, v1, v2))
            new_sides.append(n_ge == 3)
            continue

        # Rotate triangle indices cyclically so vertex 0 is the lone vertex on its side
        lone_side = (n_ge == 1)  # True if lone vertex is >= 0, False if lone vertex is < 0
        for k in range(3):
            if ge_flags[k] == lone_side:
                lone_k = k
                break
        a = vs[lone_k]
        b = vs[(lone_k + 1) % 3]
        c = vs[(lone_k + 2) % 3]
        da, db, dc = dv[lone_k], dv[(lone_k + 1) % 3], dv[(lone_k + 2) % 3]

        ab = _interp(a, b, da, db)
        ac = _interp(a, c, da, dc)
        # Preserve original winding order (a, b, c)
        new_tris.append((a, ab, ac))
        new_sides.append(lone_side)
        new_tris.append((ab, b, c))
        new_sides.append(not lone_side)
        new_tris.append((ab, c, ac))
        new_sides.append(not lone_side)

    if add_p:
        pos_list.append(np.asarray(add_p, dtype=np.float64))
        nrm_list.append(np.asarray(add_n, dtype=np.float64))
        uv_list.append(np.asarray(add_u, dtype=np.float64))

    out_pos = np.concatenate(pos_list, axis=0)
    out_nrm = np.concatenate(nrm_list, axis=0)
    out_uv = np.concatenate(uv_list, axis=0)
    if new_tris:
        out_tri = np.vstack([kept_tris, np.asarray(new_tris, dtype=np.int64)])
        out_sides = np.concatenate([kept_sides, np.asarray(new_sides, dtype=bool)])
    else:
        out_tri = kept_tris
        out_sides = kept_sides
    return out_pos, out_nrm, out_uv, out_tri, out_sides


def _extract_submesh(
    pos: np.ndarray, nrm: np.ndarray, uv: np.ndarray, tri: np.ndarray, mask: np.ndarray
) -> dict[str, np.ndarray]:
    """Extract indexed submesh for triangles where mask is True, compacting vertex buffers."""
    sub_t = tri[mask]
    uniq, inv = np.unique(sub_t.reshape(-1), return_inverse=True)
    return {
        "pos": pos[uniq].copy(),
        "nrm": nrm[uniq].copy(),
        "uv": uv[uniq].copy(),
        "tri": inv.reshape(-1, 3).astype(np.int64),
    }


# ---------------------------------------------------------------------------
# Watertight outward-wound procedural geometry builders (cylinders, rings, tubes)
# ---------------------------------------------------------------------------

class PartBuilder:
    """Accumulates watertight outward-wound triangles for a single PBR material."""

    def __init__(self) -> None:
        self.pos: list[np.ndarray] = []
        self.nrm: list[np.ndarray] = []
        self.tri: list[np.ndarray] = []
        self.base = 0

    def add_mesh(self, P: np.ndarray, N: np.ndarray, T: np.ndarray) -> None:
        self.pos.append(np.asarray(P, dtype=np.float64))
        self.nrm.append(np.asarray(N, dtype=np.float64))
        self.tri.append(np.asarray(T, dtype=np.int64) + self.base)
        self.base += len(P)

    def _frame(self, axis: str) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
        """Right-handed orthonormal basis (u, v, w) where w is cylinder axis and u x v = w."""
        if axis == "y":
            return np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), np.array([0.0, 1.0, 0.0])
        if axis == "x":
            return np.array([0.0, 1.0, 0.0]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0])
        # axis == "z"
        return np.array([1.0, 0.0, 0.0]), np.array([0.0, 1.0, 0.0]), np.array([0.0, 0.0, 1.0])

    def add_cylinder(
        self,
        center: tuple[float, float, float],
        axis: str,
        t0: float,
        t1: float,
        r0: float,
        r1: float | None = None,
        segs: int = 28,
        cap0: bool = True,
        cap1: bool = True,
    ) -> None:
        """Solid tapered cylinder along `axis` from t0 to t1 (t1 > t0), strictly outward CCW."""
        if r1 is None:
            r1 = r0
        u, v, w = self._frame(axis)
        c = np.array(center, dtype=np.float64)
        ang = np.linspace(0.0, 2.0 * math.pi, segs, endpoint=False)
        ca, sa = np.cos(ang), np.sin(ang)

        # Side wall
        dr = r0 - r1
        dt = t1 - t0
        sl = math.hypot(dt, dr)
        nr_k = dt / sl
        nw_k = dr / sl

        P_side, N_side, T_side = [], [], []
        for i in range(segs):
            rad = ca[i] * u + sa[i] * v
            n = nr_k * rad + nw_k * w
            n = n / max(float(np.linalg.norm(n)), 1e-9)
            P_side.append(c + t0 * w + r0 * rad)
            N_side.append(n)
            P_side.append(c + t1 * w + r1 * rad)
            N_side.append(n)
        for i in range(segs):
            j = (i + 1) % segs
            i0, i1 = 2 * i, 2 * i + 1
            j0, j1 = 2 * j, 2 * j + 1
            # Check outward winding: (j0 - i0) x (i1 - i0) points along +rad
            T_side.append((i0, j0, j1))
            T_side.append((i0, j1, i1))
        self.add_mesh(np.asarray(P_side), np.asarray(N_side), np.asarray(T_side))

        if cap0 and r0 > 1e-5:
            P_c = [c + t0 * w] + [c + t0 * w + r0 * (ca[i] * u + sa[i] * v) for i in range(segs)]
            N_c = [-w] * (segs + 1)
            T_c = [(0, 1 + ((i + 1) % segs), 1 + i) for i in range(segs)]
            self.add_mesh(np.asarray(P_c), np.asarray(N_c), np.asarray(T_c))

        if cap1 and r1 > 1e-5:
            P_c = [c + t1 * w] + [c + t1 * w + r1 * (ca[i] * u + sa[i] * v) for i in range(segs)]
            N_c = [w] * (segs + 1)
            T_c = [(0, 1 + i, 1 + ((i + 1) % segs)) for i in range(segs)]
            self.add_mesh(np.asarray(P_c), np.asarray(N_c), np.asarray(T_c))

    def add_hollow_tube(
        self,
        center: tuple[float, float, float],
        axis: str,
        t0: float,
        t1: float,
        r_inner: float,
        r_outer: float,
        segs: int = 28,
        cap_back_inner: bool = True,
    ) -> None:
        """Watertight annular tube (outer wall + inner bore wall + front/back annular faces + optional back plug)."""
        u, v, w = self._frame(axis)
        c = np.array(center, dtype=np.float64)
        ang = np.linspace(0.0, 2.0 * math.pi, segs, endpoint=False)
        ca, sa = np.cos(ang), np.sin(ang)

        # Outer cylinder wall (no solid caps)
        self.add_cylinder(center, axis, t0, t1, r_outer, r_outer, segs=segs, cap0=False, cap1=False)

        # Inner bore wall (inward-facing normals!)
        P_in, N_in, T_in = [], [], []
        for i in range(segs):
            rad = ca[i] * u + sa[i] * v
            P_in.append(c + t0 * w + r_inner * rad)
            N_in.append(-rad)
            P_in.append(c + t1 * w + r_inner * rad)
            N_in.append(-rad)
        for i in range(segs):
            j = (i + 1) % segs
            i0, i1 = 2 * i, 2 * i + 1
            j0, j1 = 2 * j, 2 * j + 1
            T_in.append((i0, j1, j0))
            T_in.append((i0, i1, j1))
        self.add_mesh(np.asarray(P_in), np.asarray(N_in), np.asarray(T_in))

        # Front annular face at t1 (normal +w)
        P_f, N_f, T_f = [], [], []
        for i in range(segs):
            rad = ca[i] * u + sa[i] * v
            P_f.append(c + t1 * w + r_inner * rad)
            N_f.append(w)
            P_f.append(c + t1 * w + r_outer * rad)
            N_f.append(w)
        for i in range(segs):
            j = (i + 1) % segs
            i0, i1 = 2 * i, 2 * i + 1
            j0, j1 = 2 * j, 2 * j + 1
            T_f.append((i0, i1, j1))
            T_f.append((i0, j1, j0))
        self.add_mesh(np.asarray(P_f), np.asarray(N_f), np.asarray(T_f))

        # Back solid cap at t0 (normal -w) closes both annular back and inner cavity cleanly
        if cap_back_inner:
            P_b = [c + t0 * w] + [c + t0 * w + r_outer * (ca[i] * u + sa[i] * v) for i in range(segs)]
            N_b = [-w] * (segs + 1)
            T_b = [(0, 1 + ((i + 1) % segs), 1 + i) for i in range(segs)]
            self.add_mesh(np.asarray(P_b), np.asarray(N_b), np.asarray(T_b))
            # Inner bore bottom plug facing +w
            P_p = [c + (t0 + 0.005) * w] + [
                c + (t0 + 0.005) * w + r_inner * (ca[i] * u + sa[i] * v) for i in range(segs)
            ]
            N_p = [w] * (segs + 1)
            T_p = [(0, 1 + i, 1 + ((i + 1) % segs)) for i in range(segs)]
            self.add_mesh(np.asarray(P_p), np.asarray(N_p), np.asarray(T_p))

    def add_box(
        self,
        center: tuple[float, float, float],
        size: tuple[float, float, float],
    ) -> None:
        """Watertight outward-wound axis-aligned box."""
        cx, cy, cz = center
        hx, hy, hz = size[0] * 0.5, size[1] * 0.5, size[2] * 0.5
        faces = [
            # (+X)
            ([(cx+hx, cy-hy, cz-hz), (cx+hx, cy+hy, cz-hz), (cx+hx, cy+hy, cz+hz), (cx+hx, cy-hy, cz+hz)], (1,0,0)),
            # (-X)
            ([(cx-hx, cy-hy, cz+hz), (cx-hx, cy+hy, cz+hz), (cx-hx, cy+hy, cz-hz), (cx-hx, cy-hy, cz-hz)], (-1,0,0)),
            # (+Y)
            ([(cx-hx, cy+hy, cz+hz), (cx+hx, cy+hy, cz+hz), (cx+hx, cy+hy, cz-hz), (cx-hx, cy+hy, cz-hz)], (0,1,0)),
            # (-Y)
            ([(cx-hx, cy-hy, cz-hz), (cx+hx, cy-hy, cz-hz), (cx+hx, cy-hy, cz+hz), (cx-hx, cy-hy, cz+hz)], (0,-1,0)),
            # (+Z)
            ([(cx-hx, cy-hy, cz+hz), (cx+hx, cy-hy, cz+hz), (cx+hx, cy+hy, cz+hz), (cx-hx, cy+hy, cz+hz)], (0,0,1)),
            # (-Z)
            ([(cx+hx, cy-hy, cz-hz), (cx-hx, cy-hy, cz-hz), (cx-hx, cy+hy, cz-hz), (cx+hx, cy+hy, cz-hz)], (0,0,-1)),
        ]
        P, N, T = [], [], []
        for verts, nrm in faces:
            b = len(P)
            for v in verts:
                P.append(v)
                N.append(nrm)
            # Verify winding against normal
            v0, v1, v2 = np.array(verts[0]), np.array(verts[1]), np.array(verts[2])
            if np.dot(np.cross(v1 - v0, v2 - v0), np.array(nrm)) >= 0:
                T.append((b, b + 1, b + 2))
                T.append((b, b + 2, b + 3))
            else:
                T.append((b, b + 2, b + 1))
                T.append((b, b + 3, b + 2))
        self.add_mesh(np.asarray(P), np.asarray(N), np.asarray(T))

    def build(self) -> dict[str, np.ndarray] | None:
        if not self.pos:
            return None
        P = np.concatenate(self.pos, axis=0)
        N = np.concatenate(self.nrm, axis=0)
        nl = np.linalg.norm(N, axis=1, keepdims=True)
        N = np.where(nl > 1e-9, N / np.maximum(nl, 1e-9), np.array([[0.0, 1.0, 0.0]]))
        T = np.concatenate(self.tri, axis=0)
        UV = np.zeros((len(P), 2), dtype=np.float64)
        return {"pos": P, "nrm": N, "uv": UV, "tri": T}


# ---------------------------------------------------------------------------
# Quaternion & rotation helpers
# ---------------------------------------------------------------------------

def _quat_axis_angle(axis: tuple[float, float, float], rad: float) -> list[float]:
    ax = np.array(axis, dtype=np.float64)
    ax = ax / np.linalg.norm(ax)
    s = math.sin(rad * 0.5)
    c = math.cos(rad * 0.5)
    return [float(ax[0] * s), float(ax[1] * s), float(ax[2] * s), float(c)]


def _rot_x_points(pts: np.ndarray, pivot: np.ndarray, rad: float) -> np.ndarray:
    c, s = math.cos(rad), math.sin(rad)
    dy = pts[:, 1] - pivot[1]
    dz = pts[:, 2] - pivot[2]
    out = pts.copy()
    out[:, 1] = pivot[1] + dy * c - dz * s
    out[:, 2] = pivot[2] + dy * s + dz * c
    return out


def _rot_x_normals(nrms: np.ndarray, rad: float) -> np.ndarray:
    c, s = math.cos(rad), math.sin(rad)
    out = nrms.copy()
    out[:, 1] = nrms[:, 1] * c - nrms[:, 2] * s
    out[:, 2] = nrms[:, 1] * s + nrms[:, 2] * c
    nl = np.linalg.norm(out, axis=1, keepdims=True)
    return np.where(nl > 1e-9, out / np.maximum(nl, 1e-9), np.array([[0.0, 1.0, 0.0]]))


# ---------------------------------------------------------------------------
# Main articulation pipeline
# ---------------------------------------------------------------------------

def articulate_gategun(src_path: str, out_path: str, target_h: float = 1.65) -> dict[str, Any]:
    raw_bytes = open(src_path, "rb").read()
    src_j, src_b = glbio.read_glb(raw_bytes)
    r = glbio.read_mesh(src_path)

    # 1. Rotate +90 deg around +Y so original muzzle (-X) points strictly forward along +Z,
    #    copper air tanks (+X) sit to the rear (-Z), and left/right yoke arms span +-X.
    #    det = +1 (proper right-handed rotation preserving outward CCW winding).
    P0 = r.pos.astype(np.float64)
    N0 = r.nrm.astype(np.float64)
    UV0 = r.uv.astype(np.float64)
    T0 = r.tri.astype(np.int64)

    P = np.column_stack([P0[:, 2], P0[:, 1], -P0[:, 0]])
    N = np.column_stack([N0[:, 2], N0[:, 1], -N0[:, 0]])

    # Center pedestal vertical axis on (0, y, 0) while preserving exact X symmetry of barrel & yoke
    neck = P[(P[:, 1] >= 0.40) & (P[:, 1] <= 0.56)]
    ped_cz = 0.5 * float(neck[:, 2].min() + neck[:, 2].max())
    barrel_sub = P[(P[:, 2] - ped_cz > 0.35) & (P[:, 1] > 1.15)]
    x_sym = 0.5 * float(barrel_sub[:, 0].min() + barrel_sub[:, 0].max())
    P = P - np.array([x_sym, 0.0, ped_cz], dtype=np.float64)
    P[:, 1] -= float(P[:, 1].min())  # ensure min_y == 0.0000

    # Key measured mechanical coordinates (pre-scale, pedestal centered at (0, 0, 0))
    y_swivel = 0.570
    y_saddle_yaw = 0.765  # top of U-yoke bottom cross-bridge
    y_saddle_gun = 0.858  # bottom of tilting breech belly (clean mechanical swing gap above yoke floor!)
    y_trunnion = 0.985    # exact center of both left & right trunnion bearing bosses
    z_trunnion = 0.000
    x_cheek = 0.166       # exact natural gap between left/right yoke cheeks & central gun carriage
    level_deg = 6.0       # levels the natural +6 deg sculpt cant so barrel & harpoon run true horizontal (+Z)

    # 2. Exact plane slice #1: Base_Pedestal (y <= y_swivel) vs Upper (y >= y_swivel)
    P, N, UV, T, ge_swivel = _split_mesh_by_plane(P, N, UV0, T0, axis=1, value=y_swivel)
    m_base = ~ge_swivel

    # 3. Exact plane slice #2: separate Pivot_Yaw (U-yoke) from Gun (breech + tanks + barrel + harpoon)
    #    Only slice triangles inside the yoke's central Z corridor (|z| < 0.22) so rear tanks are untouched!
    tri_c = P[T].mean(axis=1)
    yoke_z_band = (np.abs(tri_c[:, 2]) < 0.22) & (~m_base)
    P, N, UV, T, _ = _split_mesh_by_plane(P, N, UV, T, axis=1, value=y_saddle_yaw, subset_mask=yoke_z_band)

    tri_c = P[T].mean(axis=1)
    yoke_z_band2 = (np.abs(tri_c[:, 2]) < 0.22) & (tri_c[:, 1] >= y_swivel)
    P, N, UV, T, _ = _split_mesh_by_plane(P, N, UV, T, axis=1, value=y_saddle_gun, subset_mask=yoke_z_band2)

    tri_c = P[T].mean(axis=1)
    cheek_band = (np.abs(tri_c[:, 2]) < 0.22) & (tri_c[:, 1] >= y_saddle_yaw - 1e-4)
    P, N, UV, T, _ = _split_mesh_by_plane(P, N, UV, T, axis=0, value=-x_cheek, subset_mask=cheek_band)

    tri_c = P[T].mean(axis=1)
    cheek_band = (np.abs(tri_c[:, 2]) < 0.22) & (tri_c[:, 1] >= y_saddle_yaw - 1e-4)
    P, N, UV, T, _ = _split_mesh_by_plane(P, N, UV, T, axis=0, value=+x_cheek, subset_mask=cheek_band)

    tri_c = P[T].mean(axis=1)
    m_base = tri_c[:, 1] < y_swivel
    m_yaw = (~m_base) & (np.abs(tri_c[:, 2]) < 0.22) & (
        (tri_c[:, 1] < y_saddle_yaw) | (np.abs(tri_c[:, 0]) > x_cheek)
    )
    # Remove the narrow fused Meshy web between the yoke floor (y_saddle_yaw) and breech belly (y_saddle_gun)
    # inside the inner U-yoke valley (|x| <= x_cheek, |z| < 0.22) so the breech swings cleanly with real clearance!
    m_fused_web = (
        (~m_base)
        & (~m_yaw)
        & (np.abs(tri_c[:, 2]) < 0.22)
        & (np.abs(tri_c[:, 0]) <= x_cheek)
        & (tri_c[:, 1] >= y_saddle_yaw)
        & (tri_c[:, 1] < y_saddle_gun)
    )
    m_gun = (~m_base) & (~m_yaw) & (~m_fused_web)

    base_meshy = _extract_submesh(P, N, UV, T, m_base)
    yaw_meshy = _extract_submesh(P, N, UV, T, m_yaw)
    gun_full = _extract_submesh(P, N, UV, T, m_gun)

    # 4. Level the tilting gun assembly around (0, y_trunnion, z_trunnion) by +6.0 deg around +X
    #    (+rot_x tilts +Z muzzle downward to true horizontal so barrel recoil & harpoon flight are coaxial!)
    trun_pt = np.array([0.0, y_trunnion, z_trunnion], dtype=np.float64)
    level_rad = math.radians(level_deg)
    gun_P = _rot_x_points(gun_full["pos"], trun_pt, level_rad)
    gun_N = _rot_x_normals(gun_full["nrm"], level_rad)
    gun_UV = gun_full["uv"]
    gun_T = gun_full["tri"]

    # 5. Exact plane slice #3 & #4 on the leveled gun:
    #    z_recoil = +0.345 m (clean front of breech receiver collar)
    #    z_muzzle = +0.788 m (clean muzzle exit right behind harpoon shaft)
    z_recoil = 0.345
    z_muzzle = 0.788

    gun_P, gun_N, gun_UV, gun_T, ge_recoil = _split_mesh_by_plane(
        gun_P, gun_N, gun_UV, gun_T, axis=2, value=z_recoil
    )
    gun_P, gun_N, gun_UV, gun_T, ge_muzzle = _split_mesh_by_plane(
        gun_P, gun_N, gun_UV, gun_T, axis=2, value=z_muzzle
    )
    gun_tc = gun_P[gun_T].mean(axis=1)
    m_pitch = gun_tc[:, 2] < z_recoil
    m_barrel = (gun_tc[:, 2] >= z_recoil) & (gun_tc[:, 2] < z_muzzle)
    m_harpoon = gun_tc[:, 2] >= z_muzzle

    pitch_meshy = _extract_submesh(gun_P, gun_N, gun_UV, gun_T, m_pitch)
    barrel_meshy = _extract_submesh(gun_P, gun_N, gun_UV, gun_T, m_barrel)
    harpoon_meshy = _extract_submesh(gun_P, gun_N, gun_UV, gun_T, m_harpoon)

    # Measure exact leveled bore centerline (x_bore, y_bore) from the sliced harpoon base
    hp_neck = harpoon_meshy["pos"][harpoon_meshy["pos"][:, 2] < z_muzzle + 0.05]
    x_bore = 0.5 * float(hp_neck[:, 0].min() + hp_neck[:, 0].max())
    y_bore = 0.5 * float(hp_neck[:, 1].min() + hp_neck[:, 1].max())
    # Also find lower gas-tube centerline at z_recoil
    br_rear = barrel_meshy["pos"][barrel_meshy["pos"][:, 2] < z_recoil + 0.06]
    y_barrel_mid = 0.5 * float(br_rear[:, 1].min() + br_rear[:, 1].max())

    # 6. Build watertight procedural PBR mechanical caps, trunnion bosses, recoil sleeve, bore & harpoon shaft
    #    All authored in world rest space first so we can verify exact clearances & scale cleanly!
    #    Material IDs: 0 = Meshy PBR, 1 = Dark Forged Iron, 2 = Burnished Cast Brass,
    #                  3 = Gleaming Forged Steel (harpoon rod), 4 = Dark Gun-Bore Cavity
    parts_proc: dict[str, dict[int, PartBuilder]] = {
        name: {1: PartBuilder(), 2: PartBuilder(), 3: PartBuilder(), 4: PartBuilder()}
        for name in ("Base_Pedestal", "Pivot_Yaw", "Pivot_Pitch", "Pivot_RecoilBarrel", "Pivot_Harpoon")
    }

    # --- Base_Pedestal caps (recessed bearing seat at y_swivel) ---
    bp = parts_proc["Base_Pedestal"]
    bp[1].add_cylinder((0.0, 0.0, 0.0), "y", y_swivel - 0.022, y_swivel, 0.190, 0.184, segs=32)
    bp[2].add_cylinder((0.0, 0.0, 0.0), "y", y_swivel - 0.010, y_swivel + 0.004, 0.194, 0.188, segs=32)
    bp[1].add_cylinder((0.0, 0.0, 0.0), "y", y_swivel, y_swivel + 0.036, 0.088, 0.082, segs=24)

    # --- Pivot_Yaw caps (swivel underside, lower yoke bridge cap, left/right brass trunnion cheek bosses) ---
    py = parts_proc["Pivot_Yaw"]
    py[1].add_cylinder((0.0, 0.0, 0.0), "y", y_swivel + 0.002, y_swivel + 0.024, 0.182, 0.188, segs=32)
    # Lower yoke saddle cap closing cut at y_saddle_yaw (clean flat cast-iron yoke cradle floor)
    py[1].add_cylinder((0.0, 0.0, -0.045), "y", y_saddle_yaw - 0.042, y_saddle_yaw, 0.115, 0.095, segs=24)
    # Left & Right cast-brass trunnion bearing cheek bosses at x = +-x_cheek (0.166)
    for sign in (-1.0, +1.0):
        x0 = min(sign * (x_cheek - 0.006), sign * (x_cheek + 0.048))
        x1 = max(sign * (x_cheek - 0.006), sign * (x_cheek + 0.048))
        # Outer dark-iron cheek closing flange
        py[1].add_cylinder((0.0, y_trunnion, z_trunnion), "x", x0, x1, 0.116, 0.116, segs=32)
        # Inner machined cast-brass trunnion bearing collar ring (faces the tilting breech cleanly!)
        bx0 = min(sign * (x_cheek - 0.012), sign * (x_cheek + 0.014))
        bx1 = max(sign * (x_cheek - 0.012), sign * (x_cheek + 0.014))
        py[2].add_cylinder((0.0, y_trunnion, z_trunnion), "x", bx0, bx1, 0.092, 0.092, segs=32)
        # 6 brass rivet bolts around inner bearing face
        for bi in range(6):
            ba = bi * (math.pi / 3.0)
            by = y_trunnion + 0.076 * math.cos(ba)
            bz = z_trunnion + 0.076 * math.sin(ba)
            rx0 = min(sign * (x_cheek - 0.016), sign * (x_cheek - 0.008))
            rx1 = max(sign * (x_cheek - 0.016), sign * (x_cheek - 0.008))
            py[2].add_cylinder((0.0, by, bz), "x", rx0, rx1, 0.010, 0.008, segs=10)

    # --- Pivot_Pitch caps (solid brass trunnion axle through breech, breech underside cap, recoil receiver bore) ---
    pp = parts_proc["Pivot_Pitch"]
    # Solid cast-brass trunnion axle journal spanning cleanly into both yoke cheek bosses (-0.205..+0.205)
    pp[2].add_cylinder((0.0, y_trunnion, z_trunnion), "x", -0.205, +0.205, 0.064, 0.064, segs=28)
    # Dark-iron breech trunnion cheek discs capping the +-x_cheek sliced sides of the breech housing
    for sign in (-1.0, +1.0):
        cx0 = min(sign * (x_cheek - 0.036), sign * (x_cheek - 0.003))
        cx1 = max(sign * (x_cheek - 0.036), sign * (x_cheek - 0.003))
        pp[1].add_cylinder((0.0, y_trunnion + 0.015, z_trunnion), "x", cx0, cx1, 0.118, 0.118, segs=28)
    # Rounded underside breech cradle cap closing cut at y_saddle_gun (cleanly clears yoke floor across -18..+32 deg!)
    pp[1].add_cylinder((0.0, y_trunnion - 0.065, -0.015), "x", -0.135, +0.135, 0.068, 0.068, segs=24)
    # Breech front receiver face plate + recessed dark-steel recoil slide cavity at z_recoil
    pp[1].add_hollow_tube((x_bore, y_barrel_mid + 0.012, 0.0), "z", z_recoil - 0.210, z_recoil + 0.004, 0.056, 0.088, segs=28)
    pp[2].add_hollow_tube((x_bore, y_barrel_mid + 0.012, 0.0), "z", z_recoil - 0.016, z_recoil + 0.006, 0.060, 0.084, segs=28, cap_back_inner=False)
    pp[4].add_cylinder((x_bore, y_barrel_mid + 0.012, 0.0), "z", z_recoil - 0.205, z_recoil - 0.004, 0.054, 0.054, segs=24)

    # --- Pivot_RecoilBarrel caps (rear recoil slide collar + under-piston + dark recessed muzzle bore liner) ---
    pb = parts_proc["Pivot_RecoilBarrel"]
    # Rear dark-gunmetal recoil slide sleeve extending -0.20m inside receiver so -0.14m kickback never opens a gap!
    pb[1].add_cylinder((x_bore, y_bore - 0.012, 0.0), "z", z_recoil - 0.205, z_recoil + 0.025, 0.050, 0.053, segs=24)
    # Brass hydraulic buffer collar ring around rear sleeve
    pb[2].add_cylinder((x_bore, y_bore - 0.012, 0.0), "z", z_recoil - 0.022, z_recoil + 0.018, 0.062, 0.060, segs=24)
    # Under-barrel steel hydraulic return piston rod sliding into receiver
    pb[3].add_cylinder((x_bore, y_barrel_mid - 0.048, 0.0), "z", z_recoil - 0.195, z_recoil + 0.040, 0.021, 0.021, segs=18)
    # Front muzzle face ring & deep recessed dark steel bore liner at z_muzzle (zero open gap after harpoon fires!)
    pb[1].add_hollow_tube((x_bore, y_bore, 0.0), "z", z_muzzle - 0.220, z_muzzle + 0.002, 0.032, 0.066, segs=28)
    pb[2].add_hollow_tube((x_bore, y_bore, 0.0), "z", z_muzzle - 0.024, z_muzzle + 0.003, 0.034, 0.062, segs=28, cap_back_inner=False)
    pb[4].add_cylinder((x_bore, y_bore, 0.0), "z", z_muzzle - 0.215, z_muzzle - 0.195, 0.033, 0.033, segs=20)

    # --- Pivot_Harpoon extended gleaming steel shaft + brass pneumatic piston collars ---
    ph = parts_proc["Pivot_Harpoon"]
    # Forged-steel harpoon shaft tucked -0.52m inside barrel/receiver at rest (invisible at rest, gleaming in flight!)
    z_tail = z_muzzle - 0.520
    ph[3].add_cylinder((x_bore, y_bore, 0.0), "z", z_tail, z_muzzle + 0.035, 0.018, 0.024, segs=24)
    # Rear brass pneumatic pressure-cup piston rings & finned collar on harpoon tail
    ph[2].add_cylinder((x_bore, y_bore, 0.0), "z", z_tail + 0.010, z_tail + 0.045, 0.027, 0.027, segs=24)
    ph[2].add_cylinder((x_bore, y_bore, 0.0), "z", z_tail + 0.070, z_tail + 0.095, 0.026, 0.026, segs=24)
    ph[2].add_cylinder((x_bore, y_bore, 0.0), "z", z_muzzle - 0.012, z_muzzle + 0.018, 0.029, 0.026, segs=24)

    # 7. Compute exact uniform scale so full rest height == target_h (1.6500 m) with min_y == 0.0000
    all_rest_pts = [
        base_meshy["pos"], yaw_meshy["pos"], pitch_meshy["pos"], barrel_meshy["pos"], harpoon_meshy["pos"]
    ]
    for pdict in parts_proc.values():
        for pb_i in pdict.values():
            m_b = pb_i.build()
            if m_b is not None:
                all_rest_pts.append(m_b["pos"])
    all_pts = np.concatenate(all_rest_pts, axis=0)
    min_y_pre = float(all_pts[:, 1].min())
    max_y_pre = float(all_pts[:, 1].max())
    scale_s = target_h / (max_y_pre - min_y_pre)

    # Apply uniform scale & grounding around (0, 0, 0)
    def _scale_sub(m: dict[str, np.ndarray] | None) -> dict[str, np.ndarray] | None:
        if m is None:
            return None
        out = dict(m)
        p2 = m["pos"].copy()
        p2[:, 1] -= min_y_pre
        p2 *= scale_s
        out["pos"] = p2
        return out

    base_meshy = _scale_sub(base_meshy)
    yaw_meshy = _scale_sub(yaw_meshy)
    pitch_meshy = _scale_sub(pitch_meshy)
    barrel_meshy = _scale_sub(barrel_meshy)
    harpoon_meshy = _scale_sub(harpoon_meshy)

    proc_scaled: dict[str, dict[int, dict[str, np.ndarray]]] = {}
    for pname, pdict in parts_proc.items():
        proc_scaled[pname] = {}
        for mid, pb_i in pdict.items():
            built = _scale_sub(pb_i.build())
            if built is not None:
                proc_scaled[pname][mid] = built

    y_swivel_s = (y_swivel - min_y_pre) * scale_s
    y_trunnion_s = (y_trunnion - min_y_pre) * scale_s
    z_trunnion_s = z_trunnion * scale_s
    x_bore_s = x_bore * scale_s
    y_bore_s = (y_bore - min_y_pre) * scale_s
    z_muzzle_s = z_muzzle * scale_s

    # 8. Mathematical clearance audit across pitch_deg in [-18, +32] (every 2 deg)!
    base_pts_s = base_meshy["pos"]
    yaw_pts_s = yaw_meshy["pos"]
    gun_pts_s = np.concatenate([pitch_meshy["pos"], barrel_meshy["pos"], harpoon_meshy["pos"]], axis=0)
    tree_base = cKDTree(base_pts_s)
    yaw_low_s = yaw_pts_s[yaw_pts_s[:, 1] <= (y_saddle_yaw + 0.002) * scale_s]
    tree_yaw_low = cKDTree(yaw_low_s)
    tree_yaw_all = cKDTree(yaw_pts_s)
    trun_s = np.array([0.0, y_trunnion_s, z_trunnion_s], dtype=np.float64)

    min_d_base = 999.0
    min_d_ylow = 999.0
    min_d_rear = 999.0
    min_floor_y = 999.0
    for pitch_deg in range(-18, 34, 2):
        # pitch_deg > 0 means muzzle UP -> rot_x = -radians(pitch_deg)
        rx = -math.radians(float(pitch_deg))
        gp = _rot_x_points(gun_pts_s, trun_s, rx)
        d_b = float(tree_base.query(gp)[0].min())
        d_yl = float(tree_yaw_low.query(gp)[0].min())
        rear = gp[gp[:, 2] < -0.18 * scale_s]
        d_r = float(tree_yaw_all.query(rear)[0].min()) if len(rear) else 999.0
        fy = float(gp[:, 1].min())
        min_d_base = min(min_d_base, d_b)
        min_d_ylow = min(min_d_ylow, d_yl)
        min_d_rear = min(min_d_rear, d_r)
        min_floor_y = min(min_floor_y, fy)

    print(
        f"[Clearance Audit -18..+32 deg] min_d_base={min_d_base:.4f}m, "
        f"min_d_yoke_low={min_d_ylow:.4f}m, min_d_rear_yaw={min_d_rear:.4f}m, "
        f"min_floor_y={min_floor_y:.4f}m",
        flush=True,
    )
    assert min_d_base >= 0.12, f"Pedestal clearance too tight: {min_d_base}"
    assert min_d_ylow >= 0.012, f"Lower yoke clearance too tight: {min_d_ylow}"
    assert min_d_rear >= 0.020, f"Rear tank-to-yoke clearance too tight: {min_d_rear}"
    assert min_floor_y >= 0.30, f"Floor clearance too low at +32 deg: {min_floor_y}"

    # 9. Transform each node's geometry into its LOCAL node coordinate frame!
    #    Node origins in world rest space:
    #      Base_Pedestal       : (0, 0, 0)
    #      Pivot_Yaw           : (0, y_swivel_s, 0)
    #      Pivot_Pitch         : (0, y_trunnion_s, z_trunnion_s)
    #      Pivot_RecoilBarrel  : (0, y_trunnion_s, z_trunnion_s)
    #      Pivot_Harpoon       : (0, y_trunnion_s, z_trunnion_s)
    origins = {
        "Base_Pedestal": np.array([0.0, 0.0, 0.0]),
        "Pivot_Yaw": np.array([0.0, y_swivel_s, 0.0]),
        "Pivot_Pitch": np.array([0.0, y_trunnion_s, z_trunnion_s]),
        "Pivot_RecoilBarrel": np.array([0.0, y_trunnion_s, z_trunnion_s]),
        "Pivot_Harpoon": np.array([0.0, y_trunnion_s, z_trunnion_s]),
    }
    meshy_by_node = {
        "Base_Pedestal": base_meshy,
        "Pivot_Yaw": yaw_meshy,
        "Pivot_Pitch": pitch_meshy,
        "Pivot_RecoilBarrel": barrel_meshy,
        "Pivot_Harpoon": harpoon_meshy,
    }

    # 10. Assemble GLB with glbio.GlbWriter, copying original 3 PBR textures verbatim!
    w = glbio.GlbWriter()
    w.j["asset"] = {"version": "2.0", "generator": "krator/tools/articulate_pneumatic_gategun.py"}

    # Copy original images, samplers, textures, and material[0]
    w.j["samplers"] = src_j.get("samplers", [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}])
    w.j["images"] = []
    for im in src_j.get("images", []):
        bv = src_j["bufferViews"][im["bufferView"]]
        o = bv.get("byteOffset", 0)
        img_bytes = src_b[o : o + bv["byteLength"]]
        new_bv = w.view(img_bytes)
        w.j["images"].append({"bufferView": new_bv, "mimeType": im.get("mimeType", "image/jpeg")})
    w.j["textures"] = json.loads(json.dumps(src_j.get("textures", [])))

    orig_mat = json.loads(json.dumps(src_j["materials"][0]))
    orig_mat["name"] = "Mat_GateGun_MeshyPBR"
    # Strip any accidental emission
    orig_mat.pop("emissiveFactor", None)
    orig_mat.pop("emissiveTexture", None)

    w.j["materials"] = [
        orig_mat,
        {
            "name": "Mat_Forged_DarkIron",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.044, 0.039, 0.035, 1.0],
                "metallicFactor": 0.86,
                "roughnessFactor": 0.44,
            },
            "alphaMode": "OPAQUE",
            "doubleSided": False,
        },
        {
            "name": "Mat_Cast_AntiqueBrass",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.220, 0.148, 0.068, 1.0],
                "metallicFactor": 0.90,
                "roughnessFactor": 0.34,
            },
            "alphaMode": "OPAQUE",
            "doubleSided": False,
        },
        {
            "name": "Mat_Machined_HarpoonSteel",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.340, 0.325, 0.295, 1.0],
                "metallicFactor": 0.94,
                "roughnessFactor": 0.24,
            },
            "alphaMode": "OPAQUE",
            "doubleSided": False,
        },
        {
            "name": "Mat_GunBore_Dark",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.012, 0.012, 0.015, 1.0],
                "metallicFactor": 0.60,
                "roughnessFactor": 0.68,
            },
            "alphaMode": "OPAQUE",
            "doubleSided": False,
        },
    ]

    def _make_primitive(sub: dict[str, np.ndarray], origin: np.ndarray, mat_idx: int, has_uv: bool) -> dict[str, Any]:
        P_loc = (sub["pos"] - origin).astype(np.float32)
        N_loc = sub["nrm"].astype(np.float32)
        nl = np.linalg.norm(N_loc, axis=1, keepdims=True)
        N_loc = np.where(nl > 1e-6, N_loc / np.maximum(nl, 1e-6), np.array([[0.0, 1.0, 0.0]], dtype=np.float32))
        attrs: dict[str, int] = {
            "POSITION": w.acc(P_loc, "VEC3", target=34962, minmax=True),
            "NORMAL": w.acc(N_loc, "VEC3", target=34962),
        }
        if has_uv:
            attrs["TEXCOORD_0"] = w.acc(sub["uv"].astype(np.float32), "VEC2", target=34962)
        idx_flat = sub["tri"].reshape(-1)
        idx_arr = idx_flat.astype(np.uint16) if len(P_loc) < 65535 else idx_flat.astype(np.uint32)
        return {
            "attributes": attrs,
            "indices": w.acc(idx_arr, "SCALAR", target=34963),
            "material": mat_idx,
            "mode": 4,
        }

    node_order = ["Base_Pedestal", "Pivot_Yaw", "Pivot_Pitch", "Pivot_RecoilBarrel", "Pivot_Harpoon"]
    w.j["meshes"] = []
    total_tris = 0
    for pname in node_order:
        prims = []
        m_orig = meshy_by_node[pname]
        prims.append(_make_primitive(m_orig, origins[pname], mat_idx=0, has_uv=True))
        total_tris += len(m_orig["tri"])
        for mid in sorted(proc_scaled[pname].keys()):
            psub = proc_scaled[pname][mid]
            prims.append(_make_primitive(psub, origins[pname], mat_idx=mid, has_uv=False))
            total_tris += len(psub["tri"])
        w.j["meshes"].append({"name": f"Mesh_{pname}", "primitives": prims})

    # Node indices: 0=Base_Pedestal, 1=Pivot_Yaw, 2=Pivot_Pitch, 3=Pivot_RecoilBarrel, 4=Pivot_Harpoon
    # Also add a clean empty socket child Muzzle_Socket on Pivot_RecoilBarrel for runtime VFX mounting!
    muzzle_local = [
        float(x_bore_s),
        float(y_bore_s - y_trunnion_s),
        float(z_muzzle_s - z_trunnion_s),
    ]
    w.j["nodes"] = [
        {
            "name": "Base_Pedestal",
            "mesh": 0,
            "translation": [0.0, 0.0, 0.0],
            "rotation": [0.0, 0.0, 0.0, 1.0],
            "children": [1],
        },
        {
            "name": "Pivot_Yaw",
            "mesh": 1,
            "translation": [0.0, float(y_swivel_s), 0.0],
            "rotation": [0.0, 0.0, 0.0, 1.0],
            "children": [2],
        },
        {
            "name": "Pivot_Pitch",
            "mesh": 2,
            "translation": [0.0, float(y_trunnion_s - y_swivel_s), float(z_trunnion_s)],
            "rotation": [0.0, 0.0, 0.0, 1.0],
            "children": [3],
        },
        {
            "name": "Pivot_RecoilBarrel",
            "mesh": 3,
            "translation": [0.0, 0.0, 0.0],
            "rotation": [0.0, 0.0, 0.0, 1.0],
            "children": [4, 5],
        },
        {
            "name": "Pivot_Harpoon",
            "mesh": 4,
            "translation": [0.0, 0.0, 0.0],
            "rotation": [0.0, 0.0, 0.0, 1.0],
        },
        {
            "name": "Muzzle_Socket",
            "translation": muzzle_local,
            "rotation": [0.0, 0.0, 0.0, 1.0],
        },
    ]
    w.j["scenes"] = [{"name": "PneumaticGateGun", "nodes": [0]}]
    w.j["scene"] = 0

    # 11. Build 3 real glTF 2.0 animations!
    def _add_anim(name: str, tracks: list[tuple[int, str, list[float], list[list[float]]]]) -> dict[str, Any]:
        samplers = []
        channels = []
        for node_idx, path, times, vals in tracks:
            t_arr = np.asarray(times, dtype=np.float32)
            v_arr = np.asarray(vals, dtype=np.float32)
            t_acc = w.acc(t_arr, "SCALAR", minmax=True)
            kind = "VEC4" if path == "rotation" else "VEC3"
            v_acc = w.acc(v_arr, kind)
            si = len(samplers)
            samplers.append({"input": t_acc, "interpolation": "LINEAR", "output": v_acc})
            channels.append({"sampler": si, "target": {"node": node_idx, "path": path}})
        return {"name": name, "samplers": samplers, "channels": channels}

    def _q_yaw(deg: float) -> list[float]:
        return _quat_axis_angle((0.0, 1.0, 0.0), math.radians(deg))

    def _q_pitch_up(up_deg: float) -> list[float]:
        # Barrel points +Z -> pitching UP by +up_deg is rotation by -up_deg around +X!
        return _quat_axis_angle((1.0, 0.0, 0.0), -math.radians(up_deg))

    # Animation 1: idle_loop (2.40 s) — subtle pneumatic pressure breathing & standby settle
    idle_t = [0.0, 0.60, 1.20, 1.80, 2.40]
    anim_idle = _add_anim("idle_loop", [
        (1, "rotation", idle_t, [_q_yaw(0.0), _q_yaw(1.4), _q_yaw(0.0), _q_yaw(-1.4), _q_yaw(0.0)]),
        (2, "rotation", idle_t, [_q_pitch_up(0.0), _q_pitch_up(0.75), _q_pitch_up(0.0), _q_pitch_up(-0.55), _q_pitch_up(0.0)]),
        (3, "translation", idle_t, [[0.0, 0.0, 0.0], [0.0, 0.0, -0.004], [0.0, 0.0, 0.0], [0.0, 0.0, -0.003], [0.0, 0.0, 0.0]]),
        (4, "translation", idle_t, [[0.0, 0.0, 0.0]] * len(idle_t)),
    ])

    # Animation 2: aim_sweep (4.00 s) — smooth traverse (-28..+28 deg) & elevation (-16..+28 deg)
    sweep_t = [0.0, 0.50, 1.00, 1.50, 2.00, 2.50, 3.00, 3.50, 4.00]
    sweep_yaw = [0.0, 16.0, 28.0, 14.0, 0.0, -16.0, -28.0, -14.0, 0.0]
    sweep_pit = [0.0, 14.0, 28.0, 8.0, -16.0, -8.0, 18.0, 10.0, 0.0]
    anim_sweep = _add_anim("aim_sweep", [
        (1, "rotation", sweep_t, [_q_yaw(d) for d in sweep_yaw]),
        (2, "rotation", sweep_t, [_q_pitch_up(d) for d in sweep_pit]),
        (3, "translation", [0.0, 4.0], [[0.0, 0.0, 0.0], [0.0, 0.0, 0.0]]),
        (4, "translation", [0.0, 4.0], [[0.0, 0.0, 0.0], [0.0, 0.0, 0.0]]),
    ])

    # Animation 3: fire_shot (1.65 s)
    #   0.00-0.12 s: pneumatic charge tremor
    #   0.12-0.24 s: SNAP FIRE! harpoon +1.82..1.88m (net >1.70m world), barrel -0.14m recoil, pitch +5.0 deg climb!
    #   0.24-0.92 s: damped hydraulic recoil recovery back to battery
    #   0.92-1.65 s: smooth harpoon winch reload back into muzzle (mid-reload at t=1.15s)
    fire_t = [0.00, 0.04, 0.08, 0.12, 0.16, 0.20, 0.24, 0.42, 0.65, 0.92, 1.15, 1.45, 1.60, 1.65]
    fire_pitch = [0.0, 0.35, -0.35, 0.45, 3.2, 5.0, 4.8, 2.1, -0.5, 0.0, 0.0, 0.0, -0.35, 0.0]
    fire_barrel_z = [0.0, -0.004, 0.003, -0.007, -0.105, -0.142, -0.136, -0.068, -0.012, 0.0, 0.0, 0.0, -0.008, 0.0]
    # Note: Pivot_Harpoon is child of Pivot_RecoilBarrel, so local z=+1.89 at barrel z=-0.142 yields +1.748m world forward!
    fire_harpoon_z = [0.0, 0.0, 0.0, 0.0, 1.15, 1.89, 1.92, 1.84, 1.76, 1.68, 1.06, 0.26, -0.01, 0.0]
    anim_fire = _add_anim("fire_shot", [
        (2, "rotation", fire_t, [_q_pitch_up(d) for d in fire_pitch]),
        (3, "translation", fire_t, [[0.0, 0.0, z] for z in fire_barrel_z]),
        (4, "translation", fire_t, [[0.0, 0.0, z] for z in fire_harpoon_z]),
    ])

    w.j["animations"] = [anim_idle, anim_sweep, anim_fire]

    out_bytes = w.bytes()
    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
    tmp_path = out_path + ".tmp"
    with open(tmp_path, "wb") as f:
        f.write(out_bytes)
    os.replace(tmp_path, out_path)

    # Independent readback stats
    all_final = np.concatenate(
        [m["pos"] for m in meshy_by_node.values()]
        + [sub["pos"] for pd in proc_scaled.values() for sub in pd.values()],
        axis=0,
    )
    mn, mx = all_final.min(axis=0), all_final.max(axis=0)
    stats = {
        "out": out_path,
        "bytes": len(out_bytes),
        "kb": round(len(out_bytes) / 1024.0, 1),
        "tris": int(total_tris),
        "nodes": [n["name"] for n in w.j["nodes"]],
        "animations": [a["name"] for a in w.j["animations"]],
        "min": [round(float(x), 5) for x in mn],
        "max": [round(float(x), 5) for x in mx],
        "height_m": round(float(mx[1] - mn[1]), 4),
        "footprint_xz": [round(float(mx[0] - mn[0]), 3), round(float(mx[2] - mn[2]), 3)],
        "y_swivel": round(float(y_swivel_s), 4),
        "y_trunnion": round(float(y_trunnion_s), 4),
        "muzzle_local": [round(v, 4) for v in muzzle_local],
        "clearance_m": {
            "min_d_base": round(min_d_base, 4),
            "min_d_yoke_low": round(min_d_ylow, 4),
            "min_d_rear_yaw": round(min_d_rear, 4),
            "min_floor_y": round(min_floor_y, 4),
        },
    }
    print(json.dumps(stats, indent=2), flush=True)
    return stats


def main() -> int:
    ap = argparse.ArgumentParser(description="Articulate & animate Meshy pneumatic gate-gun GLB")
    ap.add_argument(
        "--src",
        default="/tmp/gategun_orig.glb",
        help="Pristine un-articulated Meshy Gate-Gun GLB source",
    )
    ap.add_argument(
        "--out",
        default=os.path.join(REPO_ROOT, "godot", "data", "props", "xanadu_landmarks", "meshy_ranger_pneumatic_gategun.glb"),
        help="Output articulated glTF 2.0 GLB path",
    )
    ap.add_argument("--height", type=float, default=1.65, help="Target rest height in meters (default 1.65)")
    args = ap.parse_args()
    if not os.path.exists(args.src):
        raise SystemExit(f"Source GLB not found: {args.src}")
    articulate_gategun(args.src, args.out, target_h=args.height)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
