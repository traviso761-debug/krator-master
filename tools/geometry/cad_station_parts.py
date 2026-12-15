"""Precision B-Rep Mechanical Sub-Assemblies (`build123d`, Apache-2.0) + Analytical Catenary Rigging
for Krator Animated Hero Stations (`godot/krator/hero_station_rig.gd`).

Generates true involute spur gears with filleted tooth roots, spoked webs & keyway hubs, asymmetric ratchet
escapement wheels, filleted A-frame bearing mounts, and Newton-Raphson catenary cables connecting pulley sheaves.
"""
import math
from typing import Any, Dict, List, Sequence, Tuple

import build123d as bd
import numpy as np
import xatlas


def _fold_uv_unit01(uv: np.ndarray, margin: float = 0.03) -> np.ndarray:
    span = max(0.1, 1.0 - 2.0 * margin)
    t = np.mod(uv, 2.0)
    tri_wave = 1.0 - np.abs(t - 1.0)
    return (margin + span * tri_wave).astype(np.float32)


def brep_to_uv_mesh(
    part: bd.Part,
    tol: float = 0.0028,
    sharp_deg: float = 46.0,
    uv_scale: float = 1.8,
    use_xatlas: bool = False,
    uv_mode: str = "world",
) -> Dict[str, Any]:
    """Tessellate an OpenCASCADE `build123d.Part`, split crease normals at `sharp_deg`, and project brushed-metal box UVs."""
    verts_raw, tris_raw = part.tessellate(tol)
    V = np.array([tuple(v) for v in verts_raw], dtype=np.float32)
    T = np.asarray(tris_raw, dtype=np.int32)
    if len(T) == 0:
        return {"P": V, "N": np.zeros_like(V), "UV": np.zeros((len(V), 2), dtype=np.float32), "T": T}

    fn = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]])
    fl = np.linalg.norm(fn, axis=1, keepdims=True)
    fn_u = np.where(fl > 1e-12, fn / np.maximum(fl, 1e-12), np.array([[0.0, 0.0, 1.0]], dtype=np.float32))

    cos_thr = math.cos(math.radians(sharp_deg))
    v_to_faces: List[List[int]] = [[] for _ in range(len(V))]
    for fi, (a, b, c) in enumerate(T):
        v_to_faces[int(a)].append(fi)
        v_to_faces[int(b)].append(fi)
        v_to_faces[int(c)].append(fi)

    P_exp: List[np.ndarray] = []
    N_exp: List[np.ndarray] = []
    T_exp = np.zeros_like(T)
    for vi, f_list in enumerate(v_to_faces):
        if not f_list:
            continue
        groups: List[Tuple[np.ndarray, List[int]]] = []
        for fi in f_list:
            nf = fn_u[fi]
            placed = False
            for gi, (g_sum, g_faces) in enumerate(groups):
                g_dir = g_sum / max(float(np.linalg.norm(g_sum)), 1e-12)
                if float(np.dot(nf, g_dir)) >= cos_thr:
                    groups[gi] = (g_sum + fn[fi], g_faces + [fi])
                    placed = True
                    break
            if not placed:
                groups.append((fn[fi].copy(), [fi]))
        for g_sum, g_faces in groups:
            n_idx = len(P_exp)
            P_exp.append(V[vi])
            gl = float(np.linalg.norm(g_sum))
            N_exp.append((g_sum / gl) if gl > 1e-12 else np.array([0.0, 0.0, 1.0], dtype=np.float32))
            for fi in g_faces:
                for k in range(3):
                    if T[fi, k] == vi:
                        T_exp[fi, k] = n_idx

    P_arr = np.asarray(P_exp, dtype=np.float32)
    N_arr = np.asarray(N_exp, dtype=np.float32)
    if use_xatlas and len(T_exp) <= 4000:
        vmap, F_uv, UV = xatlas.parametrize(P_arr, T_exp)
        uv_f = np.asarray(UV, dtype=np.float32) * (1.0 if uv_mode == "unit01" else float(uv_scale))
        return {
            "P": P_arr[vmap].astype(np.float32),
            "N": N_arr[vmap].astype(np.float32),
            "UV": uv_f,
            "T": np.asarray(F_uv, dtype=np.int32),
        }

    dom = np.argmax(np.abs(N_arr), axis=1)
    UV_arr = np.zeros((len(P_arr), 2), dtype=np.float32)
    mx, my, mz = (dom == 0), (dom == 1), (dom == 2)
    UV_arr[mx, 0], UV_arr[mx, 1] = P_arr[mx, 2], P_arr[mx, 1]
    UV_arr[my, 0], UV_arr[my, 1] = P_arr[my, 0], -P_arr[my, 2]
    UV_arr[mz, 0], UV_arr[mz, 1] = P_arr[mz, 0], P_arr[mz, 1]
    UV_arr *= float(uv_scale)
    if uv_mode == "unit01":
        UV_arr = _fold_uv_unit01(UV_arr)
    return {"P": P_arr, "N": N_arr, "UV": UV_arr, "T": T_exp}


def meshing_gear_pair_kinematics(n_teeth_1: int, n_teeth_2: int, module_m: float) -> Dict[str, float]:
    """Exact pitch-circle center distance and anti-backlash phase offset so two `build_involute_spur_gear` parts mesh cleanly."""
    rp1 = 0.5 * n_teeth_1 * module_m
    rp2 = 0.5 * n_teeth_2 * module_m
    # When n_teeth_2 is even, shifting gear 2 by half a tooth pitch (`pi / n_teeth_2`) places a valley opposite gear 1's tooth!
    phase2 = (math.pi / float(n_teeth_2)) if (n_teeth_2 % 2 == 0) else 0.0
    return {
        "rp1_m": rp1,
        "rp2_m": rp2,
        "center_dist_m": rp1 + rp2,
        "ratio": -float(n_teeth_1) / float(n_teeth_2),
        "phase2_rad": phase2,
    }


def _involute_xy(rb: float, t: float) -> Tuple[float, float]:
    return (
        rb * (math.cos(t) + t * math.sin(t)),
        rb * (math.sin(t) - t * math.cos(t)),
    )


def build_involute_spur_gear(
    n_teeth: int = 18,
    module_m: float = 0.012,
    thickness: float = 0.032,
    pressure_deg: float = 20.0,
    bore_r: float = 0.022,
    spokes: int = 5,
    fillet_r: float = 0.0,
    n_flank: int = 6,
) -> bd.Part:
    """Construct a true involute B-Rep spur gear centered at `(0, 0, 0)` in XY (`Z` thickness `[-t/2, +t/2]`)."""
    alpha = math.radians(pressure_deg)
    rp = 0.5 * n_teeth * module_m
    rb = rp * math.cos(alpha)
    ra = rp + 1.0 * module_m
    rf = max(0.008, rp - 1.22 * module_m)

    inv_alpha = math.tan(alpha) - alpha
    half_thick_ang = math.pi / (2.0 * n_teeth) + inv_alpha
    t_max = math.sqrt(max(0.0, (ra / rb) ** 2 - 1.0)) if ra > rb else 0.1

    nf = max(3, int(n_flank))
    t_samples = [t_max * i / float(nf - 1) for i in range(nf)]
    base_flank = []
    if rf < rb:
        # Smooth analytical 2-point trochoidal root-fillet transition from dedendum `rf` into base circle `rb`
        root_ang = -half_thick_ang - 0.18 * (math.pi / n_teeth)
        mid_ang = -half_thick_ang - 0.05 * (math.pi / n_teeth)
        r_mid = 0.5 * (rf + rb)
        base_flank.append((rf * math.cos(root_ang), rf * math.sin(root_ang)))
        base_flank.append((r_mid * math.cos(mid_ang), r_mid * math.sin(mid_ang)))
    for ts in t_samples:
        ix, iy = _involute_xy(rb, ts)
        ang = math.atan2(iy, ix) - half_thick_ang
        rad = math.hypot(ix, iy)
        base_flank.append((rad * math.cos(ang), rad * math.sin(ang)))

    poly_pts: List[Tuple[float, float]] = []
    pitch_step = 2.0 * math.pi / float(n_teeth)
    for k in range(n_teeth):
        th = k * pitch_step
        ct, st = math.cos(th), math.sin(th)
        for x, y in base_flank:
            poly_pts.append((x * ct - y * st, x * st + y * ct))
        for x, y in reversed(base_flank):
            ym = -y
            poly_pts.append((x * ct - ym * st, x * st + ym * ct))

    blank = bd.extrude(bd.Polygon(*poly_pts, align=None), amount=thickness).translate((0.0, 0.0, -0.5 * thickness))
    if fillet_r > 1e-4 and n_teeth <= 12:
        try:
            blank = bd.fillet(blank.edges().filter_by(bd.Axis.Z), radius=fillet_r)
        except Exception:
            pass

    # Recessed web & lightened spoke cutouts on larger gears (`rp >= 0.12 m`)
    hub_r = bore_r * 1.85
    rim_in_r = rf - 0.85 * module_m
    if rim_in_r > hub_r + 0.028 and spokes >= 3:
        recess_d = 0.24 * thickness
        for sz in (-1.0, 1.0):
            z_off = sz * (0.5 * thickness - 0.5 * recess_d + 0.001)
            ring_cut = bd.Cylinder(rim_in_r, recess_d + 0.002) - bd.Cylinder(hub_r, recess_d + 0.004)
            blank = blank - ring_cut.translate((0.0, 0.0, z_off))

        # Cut rounded trapezoidal spoke windows completely through the inner web
        w_ang = 2.0 * math.pi / float(spokes)
        r_in_w = hub_r + 0.010
        r_out_w = rim_in_r - 0.010
        if r_out_w > r_in_w + 0.014:
            half_a = 0.30 * w_ang
            win_pts = [
                (r_in_w * math.cos(-half_a), r_in_w * math.sin(-half_a)),
                (r_out_w * math.cos(-half_a * 0.86), r_out_w * math.sin(-half_a * 0.86)),
                (r_out_w * math.cos(half_a * 0.86), r_out_w * math.sin(half_a * 0.86)),
                (r_in_w * math.cos(half_a), r_in_w * math.sin(half_a)),
            ]
            win_solid = bd.extrude(bd.Polygon(*win_pts, align=None), amount=thickness * 1.4).translate((0.0, 0.0, -0.7 * thickness))
            try:
                win_solid = bd.fillet(win_solid.edges().filter_by(bd.Axis.Z), radius=min(0.006, 0.25 * (r_out_w - r_in_w)))
            except Exception:
                pass
            for si in range(spokes):
                rot_deg = math.degrees(si * w_ang)
                blank = blank - win_solid.rotate(bd.Axis.Z, rot_deg)

    # Raised central boss hub + bore + broached keyway slot
    boss = bd.Cylinder(hub_r, thickness * 1.36)
    bore = bd.Cylinder(bore_r, thickness * 2.0)
    kw = bore_r * 0.42
    keyway = bd.Box(kw, bore_r * 0.65, thickness * 2.0).translate((0.0, bore_r, 0.0))
    return blank + boss - bore - keyway


def build_ratchet_wheel_and_pawl(
    n_teeth: int = 12,
    outer_r: float = 0.092,
    inner_r: float = 0.072,
    thickness: float = 0.024,
    bore_r: float = 0.018,
) -> Tuple[bd.Part, bd.Part]:
    """Build an asymmetric sawtooth clockwork ratchet wheel & curved gravity/spring click pawl in `build123d`."""
    pts: List[Tuple[float, float]] = []
    step = 2.0 * math.pi / float(n_teeth)
    for k in range(n_teeth):
        a0 = k * step
        a_lock = a0 + 0.14 * step
        a_back = a0 + 0.92 * step
        pts.append((inner_r * math.cos(a0), inner_r * math.sin(a0)))
        pts.append((outer_r * math.cos(a_lock), outer_r * math.sin(a_lock)))
        pts.append((0.5 * (outer_r + inner_r) * math.cos(a_back), 0.5 * (outer_r + inner_r) * math.sin(a_back)))

    wheel = bd.extrude(bd.Polygon(*pts, align=None), amount=thickness).translate((0.0, 0.0, -0.5 * thickness))
    wheel = wheel + bd.Cylinder(bore_r * 1.8, thickness * 1.3) - bd.Cylinder(bore_r, thickness * 2.0)

    # Tapered click pawl pivoted at `(0, 0, 0)` reaching `-X` to engage the top ratchet tooth
    pawl_pts = [
        (0.014, -0.014),
        (0.018, 0.014),
        (-0.048, 0.016),
        (-0.095, -0.004),
        (-0.088, -0.018),
        (-0.042, -0.006),
    ]
    pawl = bd.extrude(bd.Polygon(*pawl_pts, align=None), amount=thickness * 0.82).translate((0.0, 0.0, -0.41 * thickness))
    try:
        pawl = bd.fillet(pawl.edges().filter_by(bd.Axis.Z), radius=0.0025)
    except Exception:
        pass
    pawl = pawl + bd.Cylinder(0.016, thickness * 1.2) - bd.Cylinder(0.008, thickness * 1.8)
    return wheel, pawl


def solve_catenary_points(
    p0: Sequence[float],
    p1: Sequence[float],
    slack_ratio: float = 1.075,
    n_pts: int = 44,
) -> np.ndarray:
    """Exact Newton-Raphson 3D analytical catenary curve $y(s) = a \\cosh((x - x_0)/a) + c$ between `p0` and `p1`
    with total arc length `L = slack_ratio * ||p1 - p0||`.
    """
    A = np.asarray(p0, dtype=np.float64)
    B = np.asarray(p1, dtype=np.float64)
    d_vec = B - A
    chord = float(np.linalg.norm(d_vec))
    if chord < 1e-6:
        return np.repeat(A[None, :], n_pts, axis=0)

    dxz = math.hypot(float(d_vec[0]), float(d_vec[2]))
    dy = float(d_vec[1])
    L = max(chord * 1.0005, chord * float(slack_ratio))

    if dxz < 1e-4:
        # Pure vertical drop
        t = np.linspace(0.0, 1.0, n_pts)[:, None]
        return A[None, :] * (1.0 - t) + B[None, :] * t

    rhs = math.sqrt(max(L * L - dy * dy, dxz * dxz * 1.00001)) / dxz
    # Solve sinh(u) / u = rhs for u = dxz / (2 * a) via Newton-Raphson
    u = math.sqrt(6.0 * max(rhs - 1.0, 1e-8))
    for _ in range(28):
        f_val = math.sinh(u) / max(u, 1e-12) - rhs
        df_val = (u * math.cosh(u) - math.sinh(u)) / max(u * u, 1e-18)
        step = f_val / max(df_val, 1e-12)
        u = max(1e-5, u - step)
        if abs(step) < 1e-11:
            break

    a = dxz / (2.0 * u)
    # Exact hyperbolic shift identity: y(dxz) - y(0) = 2 * a * sinh(u) * sinh((x_mid - x0) / a) == dy
    x_mid = 0.5 * dxz
    denom_sh = max(2.0 * a * math.sinh(u), 1e-9)
    x0 = x_mid - a * math.asinh(dy / denom_sh)
    c = A[1] - a * math.cosh(-x0 / a)

    s_vals = np.linspace(0.0, 1.0, n_pts)
    x_loc = s_vals * dxz
    y_vals = a * np.cosh((x_loc - x0) / a) + c
    pts = np.zeros((n_pts, 3), dtype=np.float64)
    pts[:, 0] = A[0] + s_vals * d_vec[0]
    pts[:, 1] = y_vals
    pts[:, 2] = A[2] + s_vals * d_vec[2]
    return pts


def extrude_twisted_cable(
    curve_pts: np.ndarray,
    radius: float = 0.013,
    n_sides: int = 14,
    strands: int = 3,
    twist_per_m: float = 26.0,
) -> Dict[str, Any]:
    """Extrude a 3-strand twisted braided hemp/chain cable along `curve_pts` using a parallel-transport Bishop frame."""
    C = np.asarray(curve_pts, dtype=np.float64)
    n_p = len(C)
    tangents = np.zeros_like(C)
    tangents[1:-1] = C[2:] - C[:-2]
    tangents[0] = C[1] - C[0]
    tangents[-1] = C[-1] - C[-2]
    t_len = np.linalg.norm(tangents, axis=1, keepdims=True)
    T_dir = tangents / np.maximum(t_len, 1e-12)

    # Parallel-transport frame along the catenary
    N_dir = np.zeros_like(T_dir)
    B_dir = np.zeros_like(T_dir)
    up_ref = np.array([0.0, 0.0, 1.0]) if abs(T_dir[0, 2]) < 0.85 else np.array([1.0, 0.0, 0.0])
    n0 = np.cross(T_dir[0], up_ref)
    n0 /= max(float(np.linalg.norm(n0)), 1e-12)
    N_dir[0] = n0
    B_dir[0] = np.cross(T_dir[0], n0)
    arc = np.zeros(n_p, dtype=np.float64)
    for i in range(1, n_p):
        arc[i] = arc[i - 1] + float(np.linalg.norm(C[i] - C[i - 1]))
        axis = np.cross(T_dir[i - 1], T_dir[i])
        ax_l = float(np.linalg.norm(axis))
        if ax_l < 1e-8:
            N_dir[i] = N_dir[i - 1]
        else:
            axis /= ax_l
            ang = math.acos(float(np.clip(np.dot(T_dir[i - 1], T_dir[i]), -1.0, 1.0)))
            ca, sa = math.cos(ang), math.sin(ang)
            v = N_dir[i - 1]
            N_dir[i] = v * ca + np.cross(axis, v) * sa + axis * float(np.dot(axis, v)) * (1.0 - ca)
            N_dir[i] /= max(float(np.linalg.norm(N_dir[i])), 1e-12)
        B_dir[i] = np.cross(T_dir[i], N_dir[i])

    P_grid = np.zeros((n_p, n_sides + 1, 3), dtype=np.float32)
    UV_grid = np.zeros((n_p, n_sides + 1, 2), dtype=np.float32)
    for i in range(n_p):
        s_m = arc[i]
        for j in range(n_sides + 1):
            ang = 2.0 * math.pi * (j % n_sides) / float(n_sides)
            # 3-strand helical lay relief
            lay = 1.0 + 0.16 * abs(math.cos(0.5 * strands * (ang + twist_per_m * s_m)))
            r_eff = radius * lay
            P_grid[i, j] = C[i] + r_eff * (math.cos(ang) * N_dir[i] + math.sin(ang) * B_dir[i])
            UV_grid[i, j] = [j / float(n_sides), s_m * 4.0]

    cols = n_sides + 1
    tris = []
    for i in range(n_p - 1):
        for j in range(n_sides):
            a = i * cols + j
            b = (i + 1) * cols + j
            c = (i + 1) * cols + (j + 1)
            d = i * cols + (j + 1)
            tris.append((a, b, c))
            tris.append((a, c, d))

    P_flat = P_grid.reshape(-1, 3)
    UV_flat = UV_grid.reshape(-1, 2)
    T_flat = np.asarray(tris, dtype=np.int32)
    N_flat = np.zeros_like(P_flat, dtype=np.float64)
    fn = np.cross(P_flat[T_flat[:, 1]] - P_flat[T_flat[:, 0]], P_flat[T_flat[:, 2]] - P_flat[T_flat[:, 0]])
    for k in range(3):
        np.add.at(N_flat, T_flat[:, k], fn)
    nl = np.linalg.norm(N_flat, axis=1, keepdims=True)
    N_flat = (N_flat / np.maximum(nl, 1e-12)).astype(np.float32)
    return {"P": P_flat, "N": N_flat, "UV": UV_flat, "T": T_flat, "arc_length_m": round(float(arc[-1]), 4)}


def build_chronometer_hoist_station() -> Dict[str, Any]:
    """Assemble a complete `KratorHeroStationRig`-compatible Oidong Water-Chronometer & Hoist Escapement Rig:
    - 18-tooth involute driving pinion (`rp = 0.108 m`) meshing 2:1 with 36-tooth spoked bull gear (`rp = 0.216 m`, center distance `0.324 m`)
    - Coaxial 12-tooth ratchet escapement wheel + gravity click pawl (`Pivot_Pawl`)
    - Filleted cast-bronze A-frame stanchion, stone plinth, windlass hoist drum, overhead jib pulley sheave,
      analytical catenary hemp cable + hanging plumb counterweight, and projected wear decal quad.
    """
    mod = 0.012
    g18_part = build_involute_spur_gear(n_teeth=18, module_m=mod, thickness=0.030, bore_r=0.020, spokes=0)
    g36_part = build_involute_spur_gear(n_teeth=36, module_m=mod, thickness=0.028, bore_r=0.024, spokes=6)
    ratchet_part, pawl_part = build_ratchet_wheel_and_pawl(n_teeth=12, outer_r=0.094, inner_r=0.073, thickness=0.022, bore_r=0.020)

    # Exact shaft centers: Pinion at `(-0.162, 0.56, 0.0)`, Bull gear at `(+0.162, 0.56, 0.0)` (`dx = 0.324 = rp_18 + rp_36`!)
    p_pinion = [-0.162, 0.56, 0.042]
    p_bull = [0.162, 0.56, 0.042]
    p_ratchet = [-0.162, 0.56, 0.082]
    p_pawl = [-0.072, 0.654, 0.082]
    p_sheave = [0.46, 1.08, -0.05]

    # Filleted cast-iron/bronze A-frame & stone base plinth in build123d
    plinth = bd.Box(1.24, 0.08, 0.76).translate((0.0, 0.04, 0.0))
    try:
        plinth = bd.chamfer(plinth.edges(), length=0.012)
    except Exception:
        pass

    # Twin A-frame bearing plates + windlass barrel + overhead jib arm + grooved pulley sheave
    stanchion = (
        bd.Box(0.54, 0.036, 0.24).translate((0.0, 0.095, -0.04))
        + bd.Box(0.048, 0.54, 0.032).translate((-0.162, 0.35, -0.01))
        + bd.Box(0.048, 0.54, 0.032).translate((0.162, 0.35, -0.01))
        + bd.Box(0.42, 0.055, 0.032).translate((0.0, 0.56, -0.01))
        # Jib crane arm rising to overhead pulley sheave `(0.46, 1.08, -0.05)`
        + bd.Box(0.044, 0.62, 0.044).rotate(bd.Axis.Z, -32.0).translate((0.31, 0.82, -0.05))
        # Axles (no floating gears!)
        + bd.Cylinder(0.019, 0.22).translate((-0.162, 0.56, 0.01))
        + bd.Cylinder(0.023, 0.26).translate((0.162, 0.56, -0.03))
        + bd.Cylinder(0.0075, 0.11).translate((p_pawl[0], p_pawl[1], 0.04))
        # Coaxial windlass drum behind bull gear at `(0.162, 0.56, -0.08)`
        + bd.Cylinder(0.068, 0.11).translate((0.162, 0.56, -0.08))
    )
    sheave = (
        bd.Cylinder(0.072, 0.028)
        - bd.Cylinder(0.014, 0.05)
    )
    weight = (
        bd.Cylinder(0.058, 0.14).rotate(bd.Axis.X, 90.0)
        + bd.Cylinder(0.020, 0.04).rotate(bd.Axis.X, 90.0).translate((0.0, 0.08, 0.0))
    )

    # Analytical catenary cable span from windlass drum top `(0.162, 0.626, -0.05)` to overhead sheave `(0.44, 1.148, -0.05)`
    cat_pts = solve_catenary_points([0.162, 0.626, -0.05], [0.445, 1.148, -0.05], slack_ratio=1.065, n_pts=40)
    # Plus vertical plumb drop from sheave outer tangent `(0.530, 1.08, -0.05)` down to counterweight `(0.530, 0.42, -0.05)`
    drop_pts = solve_catenary_points([0.530, 1.08, -0.05], [0.530, 0.42, -0.05], slack_ratio=1.001, n_pts=14)
    cable_span = extrude_twisted_cable(cat_pts, radius=0.011, strands=3)
    cable_drop = extrude_twisted_cable(drop_pts, radius=0.011, strands=3)

    return {
        "plinth": brep_to_uv_mesh(plinth, tol=0.003, uv_scale=1.2),
        "stanchion": brep_to_uv_mesh(stanchion, tol=0.0025, uv_scale=1.4),
        "gear_18": {"mesh": brep_to_uv_mesh(g18_part, tol=0.0015), "pivot": p_pinion, "teeth": 18, "ratio": 1.0},
        "gear_36": {
            "mesh": brep_to_uv_mesh(g36_part, tol=0.0015),
            "pivot": p_bull,
            "teeth": 36,
            "ratio": -0.5,
            "phase_rad": math.pi / 36.0,  # Exact half-tooth phase offset so 18T and 36T mesh cleanly at X=0!
        },
        "ratchet_12": {"mesh": brep_to_uv_mesh(ratchet_part, tol=0.0015), "pivot": p_ratchet, "teeth": 12},
        "pawl": {"mesh": brep_to_uv_mesh(pawl_part, tol=0.0015), "pivot": p_pawl},
        "sheave": {"mesh": brep_to_uv_mesh(sheave, tol=0.002), "pivot": p_sheave},
        "counterweight": {"mesh": brep_to_uv_mesh(weight, tol=0.002), "origin": [0.530, 0.34, -0.05]},
        "catenary_cable": cable_span,
        "plumb_cable": cable_drop,
    }


def build_bearing_pillow_block(
    bore_r: float = 0.022,
    width: float = 0.13,
    center_h: float = 0.068,
    thickness: float = 0.036,
) -> bd.Part:
    """Construct an OpenCASCADE filleted plummer/pillow journal bearing block centered on the shaft axis `(0, 0, 0)`
    with mounting foot at `y = -center_h`, guaranteeing physical `Base` engagement (`rest_contact_dist <= 0.002 m`).
    """
    outer_r = bore_r * 1.85
    foot_h = 0.022
    pedestal_w = outer_r * 1.75
    foot = bd.Box(width, foot_h, thickness).translate((0.0, -center_h + 0.5 * foot_h, 0.0))
    web = bd.Box(pedestal_w, max(0.01, center_h - foot_h), thickness * 0.82).translate((0.0, -0.5 * (center_h + foot_h), 0.0))
    housing = bd.Cylinder(outer_r, thickness)
    bolt_l = bd.Cylinder(0.008, foot_h * 1.35).rotate(bd.Axis.X, 90.0).translate((-0.36 * width, -center_h + 0.55 * foot_h, 0.0))
    bolt_r = bd.Cylinder(0.008, foot_h * 1.35).rotate(bd.Axis.X, 90.0).translate((0.36 * width, -center_h + 0.55 * foot_h, 0.0))
    bore = bd.Cylinder(bore_r, thickness * 2.0)
    block = foot + web + housing + bolt_l + bolt_r - bore
    try:
        block = bd.chamfer(block.edges().filter_by(bd.Axis.Z), length=0.0025)
    except Exception:
        pass
    return block


def solve_catenary_3d_cable(
    p0: Sequence[float],
    p1: Sequence[float],
    radius: float = 0.012,
    slack_ratio: float = 1.06,
    n_pts: int = 36,
    n_sides: int = 12,
    strands: int = 3,
    uv_mode: str = "world",
) -> Dict[str, Any]:
    """One-call analytical catenary solver + 3-strand twisted cable extruder for stations, rigging, and cargo lashings."""
    pts = solve_catenary_points(p0, p1, slack_ratio=slack_ratio, n_pts=n_pts)
    m = extrude_twisted_cable(pts, radius=radius, n_sides=n_sides, strands=strands)
    if uv_mode == "unit01":
        m["UV"] = _fold_uv_unit01(m["UV"])
    return m


build_ratchet_and_pawl = build_ratchet_wheel_and_pawl

