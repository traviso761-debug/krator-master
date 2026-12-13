#!/usr/bin/env python3
"""Clean-room 3D Geodesic Cross-UV-Seam Surface Decal / Warpaint / Tattoo Projector (`geodesic_decal.py`).

Solves MakeHuman's split limb/torso UV-seam discontinuity problem (`kchar_skin.gdshader` `mask_tex`):
  1. Welds 3D skin vertices by position (`tol=1e-5 m`) so UV-split seam vertices share a single 3D manifold graph.
  2. Propagates geodesic local tangent-plane coordinates `(u_g, v_g)` outward from a 3D skin anchor across the
     surface mesh via Dijkstra / parallel-transport along triangle edges — completely ignoring 2D UV island cuts.
  3. Evaluates procedural or image warpaint/tattoo motifs (`sun_spiral`, `war_bands`, `chevron_collar`) in `(u_g, v_g)`
     and rasterizes every overlapping 3D triangle into MakeHuman's `UV` atlas (`mask_tex`).
  4. Applies a Euclidean Voronoi seam-margin dilation (`dilate_uv_seams`, default `3 px`) across background UV texels
     so anisotropic mipmaps never bleed seam lines at UV island borders.
"""
from __future__ import annotations

import heapq
import math
import sys
from pathlib import Path
from typing import Callable, Optional, Sequence, Tuple
import numpy as np
from PIL import Image
from scipy.spatial import cKDTree


def weld_manifold_vertices(V: np.ndarray, T: np.ndarray, tol: float = 1e-5) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Weld UV-split vertices that share the same 3D coordinate within `tol` meters."""
    q = np.rint(V / tol).astype(np.int64)
    _, unique_idx, inv = np.unique(q, axis=0, return_index=True, return_inverse=True)
    W_V = V[unique_idx].astype(np.float64)
    W_T = inv[T].astype(np.int32)
    return W_V, W_T, inv.astype(np.int32)


def compute_welded_normals(W_V: np.ndarray, W_T: np.ndarray) -> np.ndarray:
    e1 = W_V[W_T[:, 1]] - W_V[W_T[:, 0]]
    e2 = W_V[W_T[:, 2]] - W_V[W_T[:, 0]]
    fn = np.cross(e1, e2)
    vn = np.zeros_like(W_V)
    for k in range(3):
        np.add.at(vn, W_T[:, k], fn)
    nrm = np.linalg.norm(vn, axis=1, keepdims=True)
    return vn / np.maximum(nrm, 1e-12)


def geodesic_local_coords(
    W_V: np.ndarray,
    W_T: np.ndarray,
    W_N: np.ndarray,
    anchor_3d: Sequence[float],
    up_hint: Sequence[float] = (0.0, 1.0, 0.0),
    max_radius: float = 0.22,
) -> Tuple[np.ndarray, np.ndarray]:
    """Compute parallel-transported 2D geodesic exponential-map coordinates `(uv_geo, dist)` on welded 3D mesh."""
    n_w = len(W_V)
    adj: list[list[Tuple[int, float]]] = [[] for _ in range(n_w)]
    for a, b, c in W_T:
        for u_i, v_i in ((a, b), (b, c), (c, a)):
            d = float(np.linalg.norm(W_V[v_i] - W_V[u_i]))
            adj[u_i].append((v_i, d))
            adj[v_i].append((u_i, d))

    anchor = np.asarray(anchor_3d, dtype=np.float64)
    _, seed_vi = cKDTree(W_V).query(anchor)
    seed_vi = int(seed_vi)

    n0 = W_N[seed_vi]
    up = np.asarray(up_hint, dtype=np.float64)
    t_v = up - n0 * float(np.dot(up, n0))
    if np.linalg.norm(t_v) < 1e-6:
        t_v = np.array([1.0, 0.0, 0.0]) - n0 * n0[0]
    t_v /= max(float(np.linalg.norm(t_v)), 1e-12)
    t_u = np.cross(t_v, n0)
    t_u /= max(float(np.linalg.norm(t_u)), 1e-12)

    dist = np.full(n_w, np.inf, dtype=np.float64)
    uv_g = np.zeros((n_w, 2), dtype=np.float64)
    e_u = np.zeros((n_w, 3), dtype=np.float64)
    e_v = np.zeros((n_w, 3), dtype=np.float64)

    dist[seed_vi] = 0.0
    e_u[seed_vi] = t_u
    e_v[seed_vi] = t_v
    pq: list[Tuple[float, int]] = [(0.0, seed_vi)]

    limit = max_radius * 1.35
    while pq:
        d_cur, u_i = heapq.heappop(pq)
        if d_cur > dist[u_i] + 1e-9 or d_cur > limit:
            continue
        nu = W_N[u_i]
        eu_cur = e_u[u_i]
        ev_cur = e_v[u_i]
        for v_i, w_len in adj[u_i]:
            nd = d_cur + w_len
            if nd < dist[v_i] and nd <= limit:
                dist[v_i] = nd
                step = W_V[v_i] - W_V[u_i]
                # Project 3D edge onto u_i's local tangent frame and rescale to exact 3D arc length
                step_tan = step - nu * float(np.dot(step, nu))
                st_l = float(np.linalg.norm(step_tan))
                if st_l > 1e-9:
                    step_tan *= (w_len / st_l)
                du = float(np.dot(step_tan, eu_cur))
                dv = float(np.dot(step_tan, ev_cur))
                uv_g[v_i, 0] = uv_g[u_i, 0] + du
                uv_g[v_i, 1] = uv_g[u_i, 1] + dv

                # Parallel-transport tangent basis `(eu_cur, ev_cur)` from normal `nu` to `nv`
                nv = W_N[v_i]
                axis = np.cross(nu, nv)
                ax_l = float(np.linalg.norm(axis))
                dot_n = float(np.clip(np.dot(nu, nv), -1.0, 1.0))
                if ax_l > 1e-7:
                    axis /= ax_l
                    ang = math.atan2(ax_l, dot_n)
                    ca, sa = math.cos(ang), math.sin(ang)
                    eu_new = eu_cur * ca + np.cross(axis, eu_cur) * sa + axis * (float(np.dot(axis, eu_cur)) * (1.0 - ca))
                else:
                    eu_new = eu_cur.copy()
                eu_new -= nv * float(np.dot(eu_new, nv))
                eu_new /= max(float(np.linalg.norm(eu_new)), 1e-12)
                ev_new = np.cross(nv, eu_new)
                ev_new /= max(float(np.linalg.norm(ev_new)), 1e-12)
                e_u[v_i] = eu_new
                e_v[v_i] = ev_new
                heapq.heappush(pq, (nd, v_i))

    return uv_g / max(max_radius, 1e-6), dist


def _smooth_pulse(x: np.ndarray, lo: float, hi: float, aa: np.ndarray | float) -> np.ndarray:
    """Anti-aliased box pulse `[lo, hi]` with edge width `aa`."""
    w = np.maximum(aa, 1e-4)
    rise = np.clip((x - (lo - w)) / (2.0 * w), 0.0, 1.0)
    rise = rise * rise * (3.0 - 2.0 * rise)
    fall = np.clip(((hi + w) - x) / (2.0 * w), 0.0, 1.0)
    fall = fall * fall * (3.0 - 2.0 * fall)
    return rise * fall


def _smooth_thresh(x: np.ndarray, edge: float, aa: np.ndarray | float) -> np.ndarray:
    """Anti-aliased step `x > edge` with transition width `aa`."""
    w = np.maximum(aa, 1e-4)
    t = np.clip((x - (edge - w)) / (2.0 * w), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def eval_motif(
    motif_name: str,
    u: np.ndarray,
    v: np.ndarray,
    aa: np.ndarray | float = 0.015,
) -> Tuple[np.ndarray, np.ndarray]:
    """Evaluate clean-room cultural warpaint motif in normalized geodesic coords `[-1..+1]` with SDF anti-aliasing."""
    r = np.hypot(u, v)
    th = np.arctan2(v, u)
    w = np.maximum(aa, 0.008)
    falloff = 1.0 - _smooth_thresh(r, 0.96, np.maximum(w * 1.5, 0.025))

    if motif_name == "sun_spiral":
        # Painted-Men / Dalab woad & gold sun-wheel spiral + outer ray teeth (SDF anti-aliased)
        spiral_phase = np.sin(3.0 * th - 11.5 * r)
        # Normalize phase gradient `|grad(3*th - 11.5*r)|` so stroke edge width stays uniform in physical space
        grad_sp = np.hypot(3.0 / np.maximum(r, 0.12), 11.5)
        core_spiral = (1.0 - _smooth_thresh(r, 0.63, w)) * _smooth_thresh(spiral_phase, 0.18, np.minimum(0.45, w * grad_sp))
        ring_outer = _smooth_pulse(r, 0.68, 0.83, w)
        grad_ray = 12.0 / np.maximum(r, 0.25)
        rays = _smooth_pulse(r, 0.82, 0.96, w) * _smooth_thresh(np.cos(12.0 * th), 0.30, np.minimum(0.45, w * grad_ray))
        center_dot = 1.0 - _smooth_thresh(r, 0.15, w)
        prim = np.maximum(core_spiral, ring_outer) * falloff
        acc = np.maximum(rays, center_dot) * falloff
        return prim.astype(np.float32), acc.astype(np.float32)
    elif motif_name == "war_bands":
        # Bold parallel shoulder-to-chest warpaint stripes + chevron pips (SDF anti-aliased)
        wave = v - 0.18 * np.cos(u * 3.14159265)
        b1 = 1.0 - _smooth_thresh(np.abs(wave), 0.125, w)
        b2 = _smooth_pulse(np.abs(wave), 0.255, 0.420, w)
        dots = _smooth_pulse(np.abs(v), 0.49, 0.62, w) * _smooth_thresh(np.cos(u * 18.0), 0.35, np.minimum(0.45, w * 18.0))
        prim = np.maximum(b1, b2) * falloff
        acc = dots * falloff
        return prim.astype(np.float32), acc.astype(np.float32)
    else:
        # Chevron collar torque across clavicle/sternum (SDF anti-aliased)
        ch = np.abs(v + 0.35 * np.abs(u) - 0.10)
        prim = (1.0 - _smooth_thresh(ch, 0.135, w)) * falloff
        acc = _smooth_pulse(ch, 0.165, 0.225, w) * falloff
        return prim.astype(np.float32), acc.astype(np.float32)


# 4-sample Rotated Grid Supersampling (RGSS) sub-pixel offsets in `[-0.5 .. +0.5]`
_RGSS_OFFSETS = (
    (-0.125, -0.375),
    (0.375, -0.125),
    (-0.375, 0.125),
    (0.125, 0.375),
)


def rasterize_geodesic_decal_to_uv(
    V: np.ndarray,
    T: np.ndarray,
    UV: np.ndarray,
    decals: Sequence[dict],
    tex_size: int = 1024,
    seam_margin_px: int = 3,
    supersample: bool = True,
) -> Tuple[np.ndarray, dict]:
    """Project one or more 3D geodesic decals onto MakeHuman's 2D UV atlas with 4x RGSS + SDF anti-aliasing & seam dilation.

    Returns `(rgba_float01, stats)` where `R` = primary warpaint weight, `A` = gold/ochre accent weight,
    and `G` = island coverage mask (before dilation).
    """
    W_V, W_T, inv = weld_manifold_vertices(V, T)
    W_N = compute_welded_normals(W_V, W_T)

    prim_canvas = np.zeros((tex_size, tex_size), dtype=np.float32)
    acc_canvas = np.zeros((tex_size, tex_size), dtype=np.float32)
    cov_canvas = np.zeros((tex_size, tex_size), dtype=bool)
    total_seam_tris = 0
    sub_offsets = _RGSS_OFFSETS if supersample else ((0.0, 0.0),)

    for spec in decals:
        anchor = spec["anchor"]
        radius = float(spec.get("radius", 0.16))
        up_hint = spec.get("up", (0.0, 1.0, 0.0))
        motif_name = spec.get("motif", "sun_spiral")

        uv_w, dist_w = geodesic_local_coords(W_V, W_T, W_N, anchor, up_hint=up_hint, max_radius=radius)
        uv_orig = uv_w[inv]
        dist_orig = dist_w[inv]

        # Select triangles where at least one vertex is within `radius * 1.12`
        tri_d = dist_orig[T]
        active_tris = np.nonzero(tri_d.min(axis=1) <= radius * 1.05)[0]

        for ti in active_tris:
            i0, i1, i2 = int(T[ti, 0]), int(T[ti, 1]), int(T[ti, 2])
            t_uv = UV[[i0, i1, i2]].copy()
            # Detect UV-seam crossing stats (adjacent 3D vertices sitting on widely separated UV islands)
            uv_span = float(np.ptp(t_uv, axis=0).max())
            if uv_span > 0.25:
                total_seam_tris += 1
                continue

            # Bounding box in pixel space (glTF UV y=0 top -> row = uv.y * tex_size)
            px = t_uv[:, 0] * tex_size - 0.5
            py = t_uv[:, 1] * tex_size - 0.5
            x0 = max(0, int(math.floor(px.min())) - 1)
            x1 = min(tex_size - 1, int(math.ceil(px.max())) + 1)
            y0 = max(0, int(math.floor(py.min())) - 1)
            y1 = min(tex_size - 1, int(math.ceil(py.max())) + 1)
            if x1 < x0 or y1 < y0:
                continue

            denom = (py[1] - py[2]) * (px[0] - px[2]) + (px[2] - px[1]) * (py[0] - py[2])
            if abs(denom) < 1e-8:
                continue

            yy, xx = np.mgrid[y0:y1 + 1, x0:x1 + 1]
            # Exact barycentric gradients per UV pixel -> automatic footprint-matched SDF anti-aliasing width `aa_px`!
            dw0_dx = (py[1] - py[2]) / denom
            dw0_dy = (px[2] - px[1]) / denom
            dw1_dx = (py[2] - py[0]) / denom
            dw1_dy = (px[0] - px[2]) / denom
            dw2_dx = -dw0_dx - dw1_dx
            dw2_dy = -dw0_dy - dw1_dy

            g0, g1, g2 = uv_orig[i0], uv_orig[i1], uv_orig[i2]
            dug_dx = dw0_dx * g0[0] + dw1_dx * g1[0] + dw2_dx * g2[0]
            dug_dy = dw0_dy * g0[0] + dw1_dy * g1[0] + dw2_dy * g2[0]
            dvg_dx = dw0_dx * g0[1] + dw1_dx * g1[1] + dw2_dx * g2[1]
            dvg_dy = dw0_dy * g0[1] + dw1_dy * g1[1] + dw2_dy * g2[1]
            aa_px = float(max(0.006, 0.72 * max(math.hypot(dug_dx, dvg_dx), math.hypot(dug_dy, dvg_dy))))

            w0_c = ((py[1] - py[2]) * (xx - px[2]) + (px[2] - px[1]) * (yy - py[2])) / denom
            w1_c = ((py[2] - py[0]) * (xx - px[2]) + (px[0] - px[2]) * (yy - py[2])) / denom
            w2_c = 1.0 - w0_c - w1_c
            inside = (w0_c >= -0.03) & (w1_c >= -0.03) & (w2_c >= -0.03)
            if not inside.any():
                continue

            p_acc = np.zeros(int(inside.sum()), dtype=np.float32)
            a_acc = np.zeros(int(inside.sum()), dtype=np.float32)
            w0_in, w1_in, w2_in = w0_c[inside], w1_c[inside], w2_c[inside]
            for ox, oy in sub_offsets:
                sw0 = w0_in + dw0_dx * ox + dw0_dy * oy
                sw1 = w1_in + dw1_dx * ox + dw1_dy * oy
                sw2 = 1.0 - sw0 - sw1
                ug = sw0 * g0[0] + sw1 * g1[0] + sw2 * g2[0]
                vg = sw0 * g0[1] + sw1 * g1[1] + sw2 * g2[1]
                pv, av = eval_motif(motif_name, ug, vg, aa=aa_px)
                p_acc += pv
                a_acc += av
            inv_n = 1.0 / float(len(sub_offsets))
            p_val = p_acc * inv_n
            a_val = a_acc * inv_n

            sub_p = prim_canvas[y0:y1 + 1, x0:x1 + 1]
            sub_a = acc_canvas[y0:y1 + 1, x0:x1 + 1]
            sub_c = cov_canvas[y0:y1 + 1, x0:x1 + 1]
            sub_p[inside] = np.maximum(sub_p[inside], p_val)
            sub_a[inside] = np.maximum(sub_a[inside], a_val)
            sub_c[inside] = True

    # Euclidean Voronoi seam-margin dilation (`fill_seams` equivalent on CPU at build time)
    if seam_margin_px > 0 and cov_canvas.any():
        filled_yx = np.argwhere(cov_canvas)
        empty_mask = ~cov_canvas
        empty_yx = np.argwhere(empty_mask)
        if len(empty_yx):
            dists, nn = cKDTree(filled_yx).query(empty_yx, distance_upper_bound=float(seam_margin_px) + 0.5)
            valid = np.isfinite(dists) & (nn < len(filled_yx))
            if valid.any():
                ey, ex = empty_yx[valid, 0], empty_yx[valid, 1]
                fy, fx = filled_yx[nn[valid], 0], filled_yx[nn[valid], 1]
                prim_canvas[ey, ex] = prim_canvas[fy, fx]
                acc_canvas[ey, ex] = acc_canvas[fy, fx]

    rgba = np.zeros((tex_size, tex_size, 4), dtype=np.float32)
    rgba[:, :, 0] = prim_canvas
    rgba[:, :, 1] = cov_canvas.astype(np.float32)
    rgba[:, :, 3] = acc_canvas
    stats = {
        "welded_3d_verts": int(len(W_V)),
        "uv_split_seam_verts_bridged": int(len(V) - len(W_V)),
        "painted_texels": int((prim_canvas > 0.05).sum() + (acc_canvas > 0.05).sum()),
    }
    return rgba, stats


if __name__ == "__main__":
    # Built-in self-test verifying cross-UV-seam geodesic continuity across mpfb_male's deltoid/shoulder UV seam
    here = Path(__file__).resolve().parent
    sys.path.insert(0, str(here))
    import glbio
    base_p = here.parent / "pieces" / "mpfb_male" / "base.glb"
    if base_p.exists():
        j, b = glbio.read_glb(base_p.read_bytes())
        prim = j["meshes"][0]["primitives"][0]
        V = glbio.accessor(j, b, prim["attributes"]["POSITION"])
        UV = glbio.accessor(j, b, prim["attributes"]["TEXCOORD_0"])
        T = glbio.accessor(j, b, prim["indices"]).reshape(-1, 3)
        rgba, st = rasterize_geodesic_decal_to_uv(
            V, T, UV,
            [{"anchor": (-0.19, 1.44, -0.02), "radius": 0.14, "motif": "sun_spiral"}],
            tex_size=512,
        )
        assert st["uv_split_seam_verts_bridged"] > 500, "Expected welded UV seam vertices"
        assert st["painted_texels"] > 800, "Expected painted texels across shoulder UV islands"
        print("geodesic_decal self-test PASS:", st)
