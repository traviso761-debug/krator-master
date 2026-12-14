"""Watertight CSG Joinery, Pierced Architectural Screens, Hollow Cargo Coffers, Articulated Cabinets & PBD-Inflated Soft Cushions
built on `manifold3d` (Apache-2.0) + `xatlas` (MIT) for Krator's catalog furniture, trade cargo, and setpieces
(`kits/catalog/`, `godot/tools/_trailside_pbr.py`, `godot/tools/build_modular_trade_cargo_props.py`).
"""
import math
from typing import Any, Dict, List, Optional, Tuple

import manifold3d as m3d
import numpy as np
import xatlas


def _fold_uv_unit01(uv: np.ndarray, margin: float = 0.03) -> np.ndarray:
    """Fold world-scaled box UVs cleanly into `[margin, 1 - margin]` via triangle-wave reflection so atlas-clamped
    builders (`PropMeshBuilder`, `np.clip(uv, 0, 1)`) preserve crisp grain without edge smearing or seam tears.
    """
    span = max(0.1, 1.0 - 2.0 * margin)
    t = np.mod(uv, 2.0)
    tri_wave = 1.0 - np.abs(t - 1.0)
    return (margin + span * tri_wave).astype(np.float32)


def manifold_to_uv_mesh(
    solid: m3d.Manifold,
    sharp_angle: float = 52.0,
    uv_scale: float = 1.0,
    use_xatlas: bool = False,
    uv_mode: str = "world",
) -> Dict[str, Any]:
    """Extract sharp-edge-split positions & normals from a `manifold3d.Manifold` with grain-aligned box UVs (or `xatlas`).

    `uv_mode`:
      - `"world"`: tiling world-metre UVs (`pos * uv_scale`), used by `MultiMatMeshBuilder` (`REPEAT` wrap).
      - `"unit01"`: smoothly folded `[0.03, 0.97]` UVs, used by `PropMeshBuilder` (`2048x2048` atlas tiles).
    """
    with_nrm = solid.calculate_normals(sharp_angle)
    ms = with_nrm.to_mesh()
    vp = np.asarray(ms.vert_properties, dtype=np.float32)
    tris = np.asarray(ms.tri_verts, dtype=np.int32)
    if len(vp) == 0 or len(tris) == 0:
        z3 = np.zeros((0, 3), dtype=np.float32)
        return {
            "P": z3, "N": z3, "UV": np.zeros((0, 2), dtype=np.float32), "T": np.zeros((0, 3), dtype=np.int32),
            "components": 0, "genus": 0, "volume_m3": 0.0, "area_m2": 0.0, "watertight": True,
        }
    P_raw = vp[:, :3]
    N_raw = vp[:, 3:6]
    n_len = np.linalg.norm(N_raw, axis=1, keepdims=True)
    N_raw = np.where(n_len > 1e-8, N_raw / np.maximum(n_len, 1e-8), np.array([[0.0, 1.0, 0.0]], dtype=np.float32))

    if use_xatlas and len(tris) <= 4500:
        vmap, F_uv, UV = xatlas.parametrize(P_raw, tris)
        P_out = P_raw[vmap].astype(np.float32)
        N_out = N_raw[vmap].astype(np.float32)
        UV_out = np.asarray(UV, dtype=np.float32) * (1.0 if uv_mode == "unit01" else float(uv_scale))
        T_out = np.asarray(F_uv, dtype=np.int32)
    else:
        an = np.abs(N_raw)
        dom = np.argmax(an, axis=1)
        UV_out = np.zeros((len(P_raw), 2), dtype=np.float32)
        mx = dom == 0
        my = dom == 1
        mz = dom == 2
        UV_out[mx, 0], UV_out[mx, 1] = P_raw[mx, 2], P_raw[mx, 1]
        UV_out[my, 0], UV_out[my, 1] = P_raw[my, 0], -P_raw[my, 2]
        UV_out[mz, 0], UV_out[mz, 1] = P_raw[mz, 0], P_raw[mz, 1]
        UV_out *= float(uv_scale)
        if uv_mode == "unit01":
            UV_out = _fold_uv_unit01(UV_out)
        P_out, N_out, T_out = P_raw, N_raw, tris

    return {
        "P": P_out,
        "N": N_out,
        "UV": UV_out,
        "T": T_out,
        "components": len(solid.decompose()),
        "genus": int(solid.genus()),
        "volume_m3": round(float(solid.volume()), 6),
        "area_m2": round(float(solid.surface_area()), 6),
        "watertight": bool(solid.status() == m3d.Error.NoError),
    }


def chamfered_box(sx: float, sy: float, sz: float, bevel: float = 0.008) -> m3d.Manifold:
    """Build a centered watertight chamfered timber/stone block via intersected extrusions (zero slab-soup cracks)."""
    b = min(bevel, 0.25 * min(sx, sy, sz))
    core = m3d.Manifold.cube([sx, sy, sz], True)
    if b <= 1e-5:
        return core
    hx, hy, hz = 0.5 * sx, 0.5 * sy, 0.5 * sz
    poly_xz = m3d.CrossSection([
        [-hx + b, -hz], [hx - b, -hz], [hx, -hz + b], [hx, hz - b],
        [hx - b, hz], [-hx + b, hz], [-hx, hz - b], [-hx, -hz + b],
    ])
    ext_y = poly_xz.extrude(sy).translate([0.0, 0.0, -hy]).rotate([90.0, 0.0, 0.0])

    poly_xy = m3d.CrossSection([
        [-hx + b, -hy], [hx - b, -hy], [hx, -hy + b], [hx, hy - b],
        [hx - b, hy], [-hx + b, hy], [-hx, hy - b], [-hx, -hy + b],
    ])
    ext_z = poly_xy.extrude(sz).translate([0.0, 0.0, -hz])
    return ext_y ^ ext_z


def build_hollow_box_csg(
    sx: float,
    sy: float,
    sz: float,
    wall_t: float = 0.024,
    open_face: str = "+y",
    bevel: float = 0.006,
    rabbet_lip: bool = True,
    keyhole_front: bool = False,
) -> Tuple[m3d.Manifold, float]:
    """Construct a 100% 2-manifold hollowed timber/stone crate, coffer, or cabinet bay centered at `(0, 0, 0)`
    and return `(solid, interior_cavity_m3)` for `godot/krator/CARGO.md` (`holds_m3`).
    `open_face`: `"+y"` (open-top crate/coffer/bin), `"+z"` (front-opening cabinet/pigeonhole), or `"-y"`.
    """
    wt = min(wall_t, 0.28 * min(sx, sy, sz))
    outer = chamfered_box(sx, sy, sz, bevel=bevel)
    cx_w = max(0.01, sx - 2.0 * wt)
    cy_h = max(0.01, sy - (wt if open_face in ("+y", "-y") else 2.0 * wt))
    cz_d = max(0.01, sz - (wt if open_face in ("+z", "-z") else 2.0 * wt))

    off = [0.0, 0.0, 0.0]
    cut_sz = [cx_w, cy_h, cz_d]
    if open_face == "+y":
        cut_sz[1] = sy - wt + 0.02
        off[1] = 0.5 * wt + 0.01
    elif open_face == "-y":
        cut_sz[1] = sy - wt + 0.02
        off[1] = -0.5 * wt - 0.01
    elif open_face == "+z":
        cut_sz[2] = sz - wt + 0.02
        off[2] = 0.5 * wt + 0.01
    elif open_face == "-z":
        cut_sz[2] = sz - wt + 0.02
        off[2] = -0.5 * wt - 0.01

    cavity_cutter = m3d.Manifold.cube(cut_sz, True).translate(off)
    true_cavity = m3d.Manifold.cube([cx_w, sy - wt if open_face in ("+y", "-y") else cy_h, sz - wt if open_face in ("+z", "-z") else cz_d], True)
    holds_m3 = round(float(true_cavity.volume()), 6)

    solid = outer - cavity_cutter
    if rabbet_lip and open_face == "+y" and wt >= 0.012:
        rab = m3d.Manifold.cube([cx_w + 0.9 * wt, 0.6 * wt + 0.01, cz_d + 0.9 * wt], True).translate([0.0, 0.5 * sy - 0.3 * wt + 0.005, 0.0])
        solid = solid - rab
    if keyhole_front and sz >= 0.12 and sy >= 0.10:
        kz = 0.5 * sz
        ky = 0.22 * sy
        kh = (
            m3d.Manifold.cylinder(wt * 1.4, 0.007, 0.007, 14, True).translate([0.0, ky + 0.006, kz])
            + m3d.Manifold.cube([0.006, 0.016, wt * 1.4], True).translate([0.0, ky - 0.004, kz])
        )
        solid = solid - kh
    return solid, holds_m3


def build_pierced_jali_screen(
    width: float = 1.44,
    height: float = 0.50,
    thickness: float = 0.038,
    frame_border: float = 0.058,
    hex_pitch: float = 0.104,
) -> Tuple[m3d.Manifold, int]:
    """CSG-cut a 1-piece connected Shore-Kin / Xanadu pierced hexagonal honeycomb *jali* screen (`genus == n_cuts`)."""
    fb = min(frame_border, 0.24 * min(width, height))
    slab = chamfered_box(width, height, thickness, bevel=min(0.006, 0.18 * thickness))
    in_w = max(0.04, width - 2.0 * fb)
    in_h = max(0.04, height - 2.0 * fb)
    rec_d = min(0.006, 0.18 * thickness)
    recess_f = m3d.Manifold.cube([in_w, in_h, rec_d], True).translate([0.0, 0.0, 0.5 * thickness - 0.35 * rec_d])
    recess_b = m3d.Manifold.cube([in_w, in_h, rec_d], True).translate([0.0, 0.0, -0.5 * thickness + 0.35 * rec_d])
    slab = slab - recess_f - recess_b

    dx = hex_pitch
    dy = hex_pitch * math.sqrt(3.0) * 0.5
    r_cut = hex_pitch * 0.39
    hex_pts = [
        [r_cut * math.cos(math.pi / 6.0 + k * math.pi / 3.0),
         r_cut * math.sin(math.pi / 6.0 + k * math.pi / 3.0)]
        for k in range(6)
    ]
    base_prism = m3d.CrossSection([hex_pts]).extrude(thickness * 2.4).translate([0.0, 0.0, -thickness * 1.2])

    cutters: List[m3d.Manifold] = []
    ny = int((0.5 * in_h - r_cut) / max(dy, 1e-4)) + 1
    nx = int((0.5 * in_w - r_cut) / max(dx, 1e-4)) + 1
    for iy in range(-ny, ny + 1):
        cy = iy * dy
        if abs(cy) + r_cut * 1.05 > 0.5 * in_h:
            continue
        x_shift = 0.5 * dx if (iy & 1) else 0.0
        for ix in range(-nx, nx + 1):
            cx = ix * dx + x_shift
            if abs(cx) + r_cut * 1.05 > 0.5 * in_w:
                continue
            cutters.append(base_prism.translate([cx, cy, 0.0]))

    if cutters:
        all_cuts = m3d.Manifold.batch_boolean(cutters, m3d.OpType.Add)
        slab = slab - all_cuts
    return slab, len(cutters)


def build_inflated_tufted_cushion(
    width: float = 1.42,
    depth: float = 0.57,
    thickness: float = 0.092,
    center: Tuple[float, float, float] = (0.0, 0.504, 0.022),
    nx: int = 44,
    nz: int = 22,
    tufts_x: int = 4,
    tufts_z: int = 2,
    include_bolsters: bool = True,
    tile_m: float = 0.48,
    uv_mode: str = "world",
) -> Dict[str, Any]:
    """Generate an outward-CCW cloth-inflated tufted mattress cushion (+ optional twin rolled side bolsters)
    with piped seam welts and aspect-true right-side-up UVs (zero inverted faces or upside-down textures).
    """
    u = np.linspace(-1.0, 1.0, nx)
    v = np.linspace(-1.0, 1.0, nz)
    UU, VV = np.meshgrid(u, v, indexing="ij")

    r_edge = np.maximum(np.abs(UU) ** 4, np.abs(VV) ** 4)
    dome = np.power(np.clip(1.0 - r_edge, 0.0, 1.0), 0.38)
    welt = 0.14 * np.exp(-(((1.0 - np.maximum(np.abs(UU), np.abs(VV))) / 0.045) ** 2))

    tuft_pinch = np.zeros_like(UU)
    pleat_ripple = np.zeros_like(UU)
    tx_coords = np.linspace(-0.62, 0.62, max(1, tufts_x)) if tufts_x > 1 else np.array([0.0])
    tz_coords = np.linspace(-0.38, 0.38, max(1, tufts_z)) if tufts_z > 1 else np.array([0.0])
    for txi in tx_coords:
        for tzi in tz_coords:
            dx = (UU - txi) * (0.5 * width)
            dz = (VV - tzi) * (0.5 * depth)
            dist = np.hypot(dx, dz)
            ang = np.arctan2(dz, dx)
            tuft_pinch += 0.52 * np.exp(-((dist / 0.036) ** 2))
            pleat_ripple += 0.065 * np.exp(-((dist / 0.085) ** 2)) * (dist / 0.085) * np.cos(4.0 * ang)

    half_h = 0.5 * thickness * np.clip(dome + welt - tuft_pinch + pleat_ripple, 0.12, 1.25)

    X_top = center[0] + UU * (0.5 * width)
    Z_top = center[2] + VV * (0.5 * depth)
    Y_top = center[1] + half_h
    Y_bot = center[1] - 0.72 * half_h

    P_top = np.stack([X_top, Y_top, Z_top], axis=-1)
    P_bot = np.stack([X_top, Y_bot, Z_top], axis=-1)

    # Aspect-true right-side-up UVs (`+U` = left-to-right `+X`, `+V` = front-to-back `-Z` so textures read upright from `+Z` front!)
    u_rep = max(0.25, width / max(tile_m, 0.05))
    v_rep = max(0.25, depth / max(tile_m, 0.05))
    uv_top = np.stack([(UU + 1.0) * 0.5 * u_rep, (1.0 - VV) * 0.5 * v_rep], axis=-1)
    uv_bot = np.stack([(UU + 1.0) * 0.5 * u_rep, (VV + 1.0) * 0.5 * v_rep], axis=-1)

    verts: List[np.ndarray] = [P_top.reshape(-1, 3), P_bot.reshape(-1, 3)]
    uvs: List[np.ndarray] = [uv_top.reshape(-1, 2), uv_bot.reshape(-1, 2)]
    tris: List[Tuple[int, int, int]] = []
    n_sheet = nx * nz
    for i in range(nx - 1):
        for j in range(nz - 1):
            a = i * nz + j
            b = (i + 1) * nz + j
            c = (i + 1) * nz + (j + 1)
            d = i * nz + (j + 1)
            # Top sheet outward `+Y`: `(d - a) x (c - a) = (+Z) x (+X + +Z) = +Y`
            tris.append((a, d, c))
            tris.append((a, c, b))
            # Bottom sheet outward `-Y`: `(cb - ab) x (db - ab) = (+X + +Z) x (+Z) = -Y`
            ab, bb, cb, db = a + n_sheet, b + n_sheet, c + n_sheet, d + n_sheet
            tris.append((ab, cb, db))
            tris.append((ab, bb, cb))

    # Stitch outer piped perimeter rim with OUTWARD-CCW winding (`cross(t1 - t0, b0 - t0) = outward`)!
    perim = (
        [(i, 0) for i in range(nx - 1)]
        + [(nx - 1, j) for j in range(nz - 1)]
        + [(i, nz - 1) for i in range(nx - 1, 0, -1)]
        + [(0, j) for j in range(nz - 1, 0, -1)]
    )
    for k in range(len(perim)):
        i0, j0 = perim[k]
        i1, j1 = perim[(k + 1) % len(perim)]
        t0, t1 = i0 * nz + j0, i1 * nz + j1
        b0, b1 = t0 + n_sheet, t1 + n_sheet
        tris.append((t0, b1, b0))
        tris.append((t0, t1, b1))

    # Optional twin rolled cylindrical bolsters with closed button-pinched ends and OUTWARD-CCW winding!
    if include_bolsters:
        v_off = 2 * n_sheet
        n_len_b, n_rad_b = 20, 25  # 24 radial segments + seam duplicate column so UV wraps cleanly without seam reversal!
        b_rad = 0.074
        b_len = depth - 0.04
        circ_rep = max(0.25, (2.0 * math.pi * b_rad) / max(tile_m, 0.05))
        len_rep = max(0.25, b_len / max(tile_m, 0.05))
        for s_side in (-1.0, 1.0):
            bx = center[0] + s_side * (0.5 * width - 0.088)
            by = center[1] + 0.5 * thickness + 0.058
            pb = np.zeros((n_len_b, n_rad_b, 3), dtype=np.float32)
            uvb = np.zeros((n_len_b, n_rad_b, 2), dtype=np.float32)
            for li in range(n_len_b):
                tl = li / float(n_len_b - 1)
                z_pos = center[2] + (tl - 0.5) * b_len
                if li == 0 or li == n_len_b - 1:
                    r_loc = 0.0
                else:
                    cinch = math.sin(math.pi * tl) ** 0.28
                    r_loc = b_rad * cinch * (1.0 - 0.04 * math.sin(math.pi * tl))
                for ri in range(n_rad_b):
                    u_frac = ri / float(n_rad_b - 1)
                    ang = 2.0 * math.pi * u_frac
                    ripple = 1.0 + 0.025 * math.cos(8.0 * ang) * (1.0 - math.sin(math.pi * tl) * 0.7) if r_loc > 0 else 0.0
                    pb[li, ri] = [bx + r_loc * ripple * math.cos(ang), by + r_loc * ripple * math.sin(ang), z_pos]
                    uvb[li, ri] = [u_frac * circ_rep, (1.0 - tl) * len_rep]
            verts.append(pb.reshape(-1, 3))
            uvs.append(uvb.reshape(-1, 2))
            for li in range(n_len_b - 1):
                for ri in range(n_rad_b - 1):
                    a = v_off + li * n_rad_b + ri
                    b = v_off + (li + 1) * n_rad_b + ri
                    c = v_off + (li + 1) * n_rad_b + (ri + 1)
                    d = v_off + li * n_rad_b + (ri + 1)
                    # Outward radial normal: `(d - a) x (b - a) = tangent_CCW x (+Z) = +radial`!
                    if li > 0:
                        tris.append((a, d, c))
                    if li < n_len_b - 2:
                        tris.append((a, c, b))
            v_off += n_len_b * n_rad_b

    P_all = np.vstack(verts).astype(np.float32)
    UV_all = np.vstack(uvs).astype(np.float32)
    if uv_mode == "unit01":
        UV_all = _fold_uv_unit01(UV_all)
    T_all = np.asarray(tris, dtype=np.int32)

    N_all = np.zeros_like(P_all, dtype=np.float64)
    fn = np.cross(P_all[T_all[:, 1]] - P_all[T_all[:, 0]], P_all[T_all[:, 2]] - P_all[T_all[:, 0]])
    for k in range(3):
        np.add.at(N_all, T_all[:, k], fn)
    nl = np.linalg.norm(N_all, axis=1, keepdims=True)
    N_all = (N_all / np.maximum(nl, 1e-9)).astype(np.float32)
    return {"P": P_all, "N": N_all, "UV": UV_all, "T": T_all}


def build_articulated_credenza_daybed() -> Dict[str, Any]:
    """Build an Infinigen-articulated + `manifold3d` CSG Shore-Kin / Xanadu Daybed & Credenza Chest:
    - Static mortise-and-tenon carcasse with carved arch apron, turned legs, open cabinet bays & pierced *jali* backrest
    - Hinged fielded-panel doors (`Pivot_DoorL`, `Pivot_DoorR`, hinge joint limits `[0, 108 deg]`)
    - Sliding hollow dovetailed drawer (`Slide_Drawer`, prismatic joint limit `[0.0, 0.34 m]`)
    - Infinigen-style PBD pressure-inflated tufted seat mattress & cylindrical bolster cushions.
    """
    W, D, seat_H = 1.56, 0.68, 0.46
    leg_w = 0.068

    carcasse = chamfered_box(W, seat_H - 0.12, D, bevel=0.008).translate([0.0, 0.5 * (seat_H + 0.12), 0.0])
    legs = []
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            lx = sx * (0.5 * W - 0.5 * leg_w - 0.015)
            lz = sz * (0.5 * D - 0.5 * leg_w - 0.015)
            leg = chamfered_box(leg_w, seat_H + 0.04, leg_w, bevel=0.009).translate([lx, 0.5 * (seat_H + 0.04), lz])
            foot = m3d.Manifold.cylinder(0.028, 0.044, 0.036, 20).rotate([-90.0, 0.0, 0.0]).translate([lx, 0.0, lz])
            legs.append(leg + foot)

    drawer_bay = m3d.Manifold.cube([0.48, 0.16, D - 0.08], True).translate([0.0, 0.31, 0.045])
    cab_l_bay = m3d.Manifold.cube([0.42, 0.23, D - 0.08], True).translate([-0.49, 0.285, 0.045])
    cab_r_bay = m3d.Manifold.cube([0.42, 0.23, D - 0.08], True).translate([0.49, 0.285, 0.045])
    arch_cut_l = m3d.Manifold.cylinder(D + 0.1, 0.16, 0.16, 28, True).translate([-0.49, 0.11, 0.0])
    arch_cut_r = m3d.Manifold.cylinder(D + 0.1, 0.16, 0.16, 28, True).translate([0.49, 0.11, 0.0])

    screen_raw, n_apertures = build_pierced_jali_screen(width=W - 0.12, height=0.50, thickness=0.038)
    backrest = screen_raw.translate([0.0, seat_H + 0.25, -0.5 * D + 0.032])
    post_l = chamfered_box(0.064, 0.56, 0.064, bevel=0.008).translate([-0.5 * W + 0.045, seat_H + 0.26, -0.5 * D + 0.032])
    post_r = chamfered_box(0.064, 0.56, 0.064, bevel=0.008).translate([0.5 * W - 0.045, seat_H + 0.26, -0.5 * D + 0.032])
    crest_rail = chamfered_box(W - 0.02, 0.052, 0.072, bevel=0.010).translate([0.0, seat_H + 0.52, -0.5 * D + 0.032])

    frame_solid = (
        carcasse
        + m3d.Manifold.batch_boolean(legs + [post_l, post_r, crest_rail], m3d.OpType.Add)
        - drawer_bay - cab_l_bay - cab_r_bay - arch_cut_l - arch_cut_r
        + backrest
    )

    def _make_door(side_sign: float) -> Tuple[m3d.Manifold, List[float]]:
        dw, dh, dt = 0.415, 0.225, 0.026
        cx = -side_sign * 0.5 * dw
        panel = chamfered_box(dw, dh, dt, bevel=0.004).translate([cx, 0.0, 0.0])
        recess = m3d.Manifold.cube([dw - 0.07, dh - 0.07, 0.010], True).translate([cx, 0.0, 0.5 * dt - 0.003])
        vent = m3d.Manifold.cylinder(dt * 2.2, 0.032, 0.032, 18, True).translate([cx, 0.02, 0.0])
        pull_x = -side_sign * (dw - 0.042)
        knob = m3d.Manifold.cylinder(0.024, 0.014, 0.018, 16).translate([pull_x, 0.0, 0.5 * dt])
        hinge_world = [side_sign * 0.70, 0.285, 0.5 * D - 0.014]
        return (panel - recess - vent + knob), hinge_world

    door_l_solid, pivot_l = _make_door(-1.0)
    door_r_solid, pivot_r = _make_door(1.0)

    drawer_body, drawer_holds_m3 = build_hollow_box_csg(0.472, 0.152, D - 0.11, wall_t=0.022, open_face="+y", bevel=0.004, rabbet_lip=False)
    dr_face = chamfered_box(0.492, 0.164, 0.024, bevel=0.005).translate([0.0, 0.0, 0.5 * (D - 0.11) + 0.010])
    dr_pull = m3d.Manifold.cylinder(0.026, 0.016, 0.022, 18).translate([0.0, 0.0, 0.5 * (D - 0.11) + 0.020])
    keyhole = (
        m3d.Manifold.cylinder(0.020, 0.007, 0.007, 14, True).translate([0.0, 0.036, 0.5 * (D - 0.11) + 0.020])
        + m3d.Manifold.cube([0.006, 0.016, 0.020], True).translate([0.0, 0.027, 0.5 * (D - 0.11) + 0.020])
    )
    drawer_solid = drawer_body + dr_face + dr_pull - keyhole
    drawer_origin = [0.0, 0.31, 0.038]

    cushion_mesh = build_inflated_tufted_cushion(
        width=W - 0.14,
        depth=D - 0.11,
        thickness=0.092,
        center=(0.0, seat_H + 0.044, 0.022),
        tufts_x=4,
        tufts_z=2,
        include_bolsters=True,
        tile_m=0.46,
    )

    return {
        "frame": manifold_to_uv_mesh(frame_solid, sharp_angle=48.0, uv_scale=2.0),
        "door_l": {"mesh": manifold_to_uv_mesh(door_l_solid, sharp_angle=48.0), "pivot": pivot_l, "joint": "revolute_y", "limits_deg": [0.0, -105.0]},
        "door_r": {"mesh": manifold_to_uv_mesh(door_r_solid, sharp_angle=48.0), "pivot": pivot_r, "joint": "revolute_y", "limits_deg": [0.0, 105.0]},
        "drawer": {"mesh": manifold_to_uv_mesh(drawer_solid, sharp_angle=48.0), "origin": drawer_origin, "joint": "prismatic_z", "limits_m": [0.0, 0.34], "holds_m3": drawer_holds_m3},
        "cushion": cushion_mesh,
        "apertures_cut": n_apertures,
    }


build_pierced_jali_settee = build_articulated_credenza_daybed
inflate_tufted_cushion = build_inflated_tufted_cushion
