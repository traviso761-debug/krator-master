"""Reusable Sculpted Hero Garment Primitives (`sculpted_hero_kit.py`).

Replaces generic legacy cylinder skirts and pointy onion turbans with genuinely
sculpted, silhouette-distinct 3D garments:
  - `draped_turban(...)`: Lush, low, wide multi-fold diagonally wrapped turban
    with overlapping rounded cloth coils, soft pleated crown dome, and recessed
    central brooch (replaces legacy pointy `turban()`).
  - `open_split_coat(...)`: Genuine V-front open parted coat (distinct left/right
    flared coat-tails + back skirt with a real open front gap revealing under-robes
    or trousers — eliminates barrel-cylinder sameness).
  - `pointed_tasset_apron(...)`: Sculpted tapered/pointed central quilted or armored
    front tasset flanked by separate hip lappets.
  - `sweeping_bell_gown(...)`: Dramatic wide-flared A-line floor-length court gown
    with deep vertical drape pleats.
  - `layered_lamellar_tassets(...)`: Distinct overlapping front/side armored tasset
    slabs for generals & martial court armor.
"""
from __future__ import annotations

import math
from typing import Any, List, Sequence

import numpy as np

import arms_wardrobe_lib as lib
from garments import core
from garments.core import Part, J, L, R, spine_at, head_frame
from garments.types.accoutrements import rosette


def draped_turban(
    prefix: str,
    p_main: Any,
    p_accent: Any,
    p_gold: Any,
    p_gem: Any | None = None,
    width_scale: float = 1.06,
    height_scale: float = 1.12,
) -> List[Part]:
    """Build a plush, voluminous, rounded Mughal/Persian draped turban (NOT flat & NOT pointy!).

    Constructs:
      1. Tall, lush rounded-bulbous pleated crown dome (`z_h = 0.62..1.38 * h_sp`).
      2. 8 thick overlapping diagonal-crossing cloth-fold coils climbing gracefully
         from the brow and temples up to the rounded crown, meeting in a front V-tuck.
      3. Gold brocade accent band & central jeweled brow brooch nested into the front V.
    """
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    parts: List[Part] = []

    # 1. Lush, tall, softly rounded bulbous crown dome
    n_rows, n_cols = 14, 38
    Q_dome = np.zeros((n_rows, n_cols, 3), dtype=np.float64)
    for ri in range(n_rows):
        t = ri / float(n_rows - 1)  # 0 = brow, 1 = rounded crown apex
        ang_el = t * (0.50 * math.pi)
        # Bulbous outward swell in lower/mid half, smooth rounded dome over top
        swell = 0.036 * math.sin(math.pi * (t ** 0.72))
        r_lat = (0.118 * math.cos(ang_el * 0.96) + swell) * width_scale
        r_fb = (0.126 * math.cos(ang_el * 0.96) + swell * 0.92) * width_scale
        z_h = (0.62 + 0.72 * math.sin(ang_el) * height_scale) * h_sp
        for ci in range(n_cols):
            phi = 2.0 * math.pi * (ci / float(n_cols))
            pleat = 1.0 + 0.028 * math.sin(7.0 * phi + 1.8 * t)
            Q_dome[ri, ci] = (
                a_mid
                + up * z_h
                + left * (math.cos(phi) * r_lat * pleat)
                + fwd * (math.sin(phi) * r_fb * pleat - 0.008)
            )
    pt_dome = Part(f"{prefix}_crown", Q_dome, True, ["body"] * n_rows, p_main, rigid_joint="Head", role="band")
    pt_dome.no_conform = True
    parts.append(pt_dome)

    # 2. Eight thick overlapping diagonal cloth-fold coils climbing from brow to rounded crown
    coil_specs = [
        # (z_base_frac, tilt_sign, tilt_amp, rad_coil, r_lat_m, r_fb_m, paint)
        (0.68,  1.0, 0.17, 0.030, 0.122, 0.130, p_main),
        (0.70, -1.0, 0.17, 0.030, 0.124, 0.132, p_accent),
        (0.84,  1.0, 0.18, 0.034, 0.134, 0.140, p_accent),
        (0.86, -1.0, 0.18, 0.034, 0.132, 0.138, p_main),
        (1.02,  1.0, 0.15, 0.033, 0.126, 0.132, p_main),
        (1.04, -1.0, 0.15, 0.033, 0.124, 0.130, p_accent),
        (1.18,  1.0, 0.10, 0.028, 0.104, 0.110, p_accent),
        (1.20, -1.0, 0.10, 0.028, 0.100, 0.106, p_main),
    ]
    for idx, (zf, tsgn, tamp, r_tube, r_lat_m, r_fb_m, p_c) in enumerate(coil_specs):
        pts = []
        n_seg = 28
        for k in range(n_seg + 1):
            phi = -math.pi + 2.0 * math.pi * (k / float(n_seg))
            z_off = (zf * height_scale + tsgn * tamp * math.cos(phi - 0.35 * tsgn)) * h_sp
            # Gentle front V-tuck at phi = pi/2 (fwd)
            tuck = 1.0 - 0.06 * max(0.0, math.sin(phi))
            pt = (
                a_mid
                + up * z_off
                + left * (math.cos(phi) * r_lat_m * width_scale)
                + fwd * (math.sin(phi) * r_fb_m * width_scale * tuck - 0.008)
            )
            pts.append(pt)
        coil = lib.capped_tube(f"{prefix}_fold_{idx}", pts, r_tube, r_tube, p_c, n=10, rigid_joint="Head")
        coil.no_conform = True
        parts.append(coil)

    # 3. Diagonal gold brocade ribbon wrapping up the front-left & front-right V-folds
    for sgn, tag in ((-1.0, "L"), (1.0, "R")):
        b_pts = []
        for k in range(13):
            u = k / 12.0
            phi = 0.5 * math.pi + sgn * (0.04 + 0.58 * u) * math.pi
            z_off = (0.76 + 0.42 * u) * height_scale * h_sp
            r_lat_b = (0.142 - 0.026 * u) * width_scale
            r_fb_b = (0.148 - 0.026 * u) * width_scale
            b_pts.append(a_mid + up * z_off + left * (math.cos(phi) * r_lat_b) + fwd * (math.sin(phi) * r_fb_b - 0.006))
        braid = lib.capped_tube(f"{prefix}_gold_braid_{tag}", b_pts, 0.009, 0.008, p_gold, n=8, rigid_joint="Head")
        braid.no_conform = True
        parts.append(braid)

    # 4. Central jeweled brow brooch nested into the front V-fold
    brooch_c = a_mid + up * (0.86 * height_scale * h_sp) + fwd * (0.146 * width_scale)
    parts.append(rosette(f"{prefix}_brooch_gold", brooch_c, fwd, left, 0.027, p_gold, n=14, thick=0.014, rigid_joint="Head"))
    if p_gem is not None:
        parts.append(rosette(f"{prefix}_brooch_gem", brooch_c + fwd * 0.008, fwd, left, 0.016, p_gem, n=12, thick=0.010, rigid_joint="Head"))
    return parts


def open_split_coat(
    prefix: str,
    z_top: float,
    z_bot: float,
    ease: float,
    p_coat: Any,
    front_gap_rad: float = 0.52,
    flare_bot: float = 0.095,
    pleat_amp: float = 0.012,
    rows: int = 16,
    cols: int = 44,
    thick: float = 0.006,
) -> Part:
    """Build a genuine OPEN-FRONT parted coat skirt (real V-gap at -Y front showing trousers/under-robe!).

    Sweeps around the back and sides from `-pi/2 + gap` to `+3*pi/2 - gap`, doubling back
    as a thickened solid double-sided shell so both outer brocade and inner lining render cleanly
    with ZERO barrel-cylinder look!
    """
    # Reference body radii: snug at waist (ri=0), smoothly widening over hips, then flaring to hem!
    c_top = spine_at(min(max(z_top, core.CROTCH), core.TOP))
    cx, cy = float(c_top[0]), float(c_top[1])

    # Double-sided closed ring: outer arc (cols) + inner arc reversed (cols)
    half = cols
    Q = np.zeros((rows, 2 * half, 3), dtype=np.float64)
    for ri in range(rows):
        u = ri / float(rows - 1)
        z = z_top + (z_bot - z_top) * u
        # Smooth anatomical waist -> hip -> hem curve with generous front-thigh stride clearance (0 BLUE poke-through!)
        hip_t = min(1.0, u / 0.24)
        hip_swell = hip_t * hip_t * (3.0 - 2.0 * hip_t)
        r_base_x = 0.136 + ease + 0.062 * hip_swell
        r_base_y = 0.128 + ease + 0.056 * hip_swell
        # V-shaped front opening widens gracefully toward the hem
        gap_u = front_gap_rad * (0.38 + 0.88 * (u ** 0.9))
        a_start = -0.5 * math.pi + gap_u
        a_end = 1.5 * math.pi - gap_u
        fl = flare_bot * (u ** 1.25)
        rx = r_base_x + fl
        ry = r_base_y + fl * 0.88
        for ci in range(half):
            s = ci / float(half - 1)
            ang = a_start + (a_end - a_start) * s
            # Deep vertical cloth folds
            pl = pleat_amp * (u ** 1.1) * math.sin(9.0 * ang)
            px = cx + (rx + pl) * math.cos(ang)
            py = cy + (ry + pl) * math.sin(ang)
            nx = math.cos(ang)
            ny = math.sin(ang)
            Q[ri, ci] = [px + nx * (0.5 * thick), py + ny * (0.5 * thick), z]
            Q[ri, 2 * half - 1 - ci] = [px - nx * (0.5 * thick), py - ny * (0.5 * thick), z]

    pt = Part(f"{prefix}_open_coat", Q, True, ["body"] * rows, p_coat, role="band")
    pt.no_conform = True
    if float(z_bot) < core.CROTCH + 0.02:
        pt.cloth = {"start": 1, "stiff": 0.20, "layer": 1}
    return pt


def pointed_tasset_apron(
    prefix: str,
    z_top: float,
    z_bot: float,
    y_offset: float,
    width_top: float,
    width_mid: float,
    paint: Any,
    thick: float = 0.008,
) -> Part:
    """Sculpted tapered/pointed diamond-hem front tasset apron (for Enforcer #18, Voth Caravaneers, etc.)."""
    c_sp = spine_at(min(max(z_top, core.CROTCH), core.TOP))
    cx, cy = float(c_sp[0]), float(c_sp[1]) - y_offset
    rows = 8
    Q = np.zeros((rows, 6, 3), dtype=np.float64)
    for ri in range(rows):
        u = ri / float(rows - 1)
        z = z_top + (z_bot - z_top) * u
        # Swells slightly at mid-thigh, then tapers to a crisp point at the bottom
        if u < 0.72:
            w = width_top + (width_mid - width_top) * (u / 0.72)
        else:
            w = width_mid * max(0.08, 1.0 - ((u - 0.72) / 0.28) * 0.92)
        hw = 0.5 * w
        hip_t = min(1.0, u / 0.30)
        hip_s = hip_t * hip_t * (3.0 - 2.0 * hip_t)
        yf = float(c_sp[1]) - (0.125 + 0.048 * hip_s + 0.025 * (u ** 1.1))
        # Winding ordered so outward front normal faces -Y (brightly lit!)
        Q[ri, 5] = [cx - hw, yf - 0.5 * thick, z]
        Q[ri, 4] = [cx,      yf - 0.9 * thick, z]
        Q[ri, 3] = [cx + hw, yf - 0.5 * thick, z]
        Q[ri, 2] = [cx + hw, yf + 0.5 * thick, z]
        Q[ri, 1] = [cx,      yf + 0.9 * thick, z]
        Q[ri, 0] = [cx - hw, yf + 0.5 * thick, z]
    pt = Part(f"{prefix}_tasset", Q, True, ["body"] * rows, paint, role="band")
    pt.no_conform = True
    if float(z_bot) < core.CROTCH + 0.02:
        pt.cloth = {"start": 1, "stiff": 0.24, "layer": 2}
    return pt


def sweeping_bell_gown(
    prefix: str,
    z_top: float,
    z_bot: float,
    ease: float,
    p_outer: Any,
    p_inner_panel: Any,
    flare_bot: float = 0.165,
) -> List[Part]:
    """Dramatic flared A-line floor-length court gown with deep pleats + recessed inner front gown panel."""
    # Inner full pleated gown panel (visible through wide front V-split of outer court robe)
    c_sp = spine_at(min(max(z_top, core.CROTCH), core.TOP))
    cx, cy = float(c_sp[0]), float(c_sp[1])
    # The inner gown is the panel seen in the outer robe's front gap, not a full ring: a ring 2-3 cm inside the robe
    # showed through its back wherever the walk swung the robe's chains apart (the owner's review of 2026-12-14,
    # History Monk #08 "robe seams with walk"). It spans the gap (open_split_coat's, front_gap_rad 0.48) and 0.55 rad
    # under the robe on each side, doubled back as a thin shell as the coat is
    rows, half = 16, 22
    thick_in = 0.004
    Q_in = np.zeros((rows, 2 * half, 3), dtype=np.float64)
    for ri in range(rows):
        u = ri / float(rows - 1)
        z = z_top + (z_bot - z_top) * u
        hip_t = min(1.0, u / 0.24)
        hip_swell = hip_t * hip_t * (3.0 - 2.0 * hip_t)
        rx = 0.132 + ease + 0.058 * hip_swell + (flare_bot * 0.80) * (u ** 1.20)
        ry = 0.126 + ease + 0.054 * hip_swell + (flare_bot * 0.78) * (u ** 1.20)
        span = 0.48 * (0.38 + 0.88 * (u ** 0.9)) + 0.55
        for ci in range(half):
            ang = -0.5 * math.pi - span + 2.0 * span * (ci / float(half - 1))
            pl = 0.010 * (u ** 1.1) * math.sin(10.0 * ang)
            nx, ny = math.cos(ang), math.sin(ang)
            px, py = cx + (rx + pl) * nx, cy + (ry + pl) * ny
            Q_in[ri, ci] = [px + nx * (0.5 * thick_in), py + ny * (0.5 * thick_in), z]
            Q_in[ri, 2 * half - 1 - ci] = [px - nx * (0.5 * thick_in), py - ny * (0.5 * thick_in), z]
    pt_in = Part(f"{prefix}_inner_gown", Q_in, True, ["body"] * rows, p_inner_panel, role="band")
    pt_in.no_conform = True
    if float(z_bot) < core.CROTCH + 0.02:
        pt_in.cloth = {"start": 1, "stiff": 0.18, "layer": 0}

    # Sweeping open-front outer brocade mantle-robe flaring wide over the inner gown
    pt_out = open_split_coat(
        f"{prefix}_outer_robe",
        z_top=z_top,
        z_bot=z_bot - 0.01,
        ease=ease + 0.022,
        p_coat=p_outer,
        front_gap_rad=0.48,
        flare_bot=flare_bot,
        pleat_amp=0.016,
    )
    return [pt_in, pt_out]


def divided_skirt(
    prefix: str,
    paint: Any,
    z_top: float | None = None,
    z_bot: float | None = None,
    ease_waist: float = 0.018,
    flare: float = 0.056,
    pleat_amp: float = 0.011,
    yoke_paint: Any | None = None,
) -> List[Part]:
    """Sculpted pleated trapezoidal `divided_skirt` (*umanori-bakama* / wide-leg pleated hakama).

    Replaces cylindrical trouser tubes with a true divided pleated skirt silhouette:
      1. High pleated waist-to-hip yoke (`z_top .. z_split`) with raised rear *koshi-ita* lumbar board.
      2. Left & right wide trapezoidal A-line divided skirt columns (`z_split + 0.026 .. z_bot`) with
         crisp longitudinal *hida* knife-pleats on front and back, flat medial *machigi* gusset planes
         clamped strictly to each leg's own half-space (`sgn * x >= 7..14 mm`) so both panels read as a
         unified pleated skirt at rest while binding 100% cleanly to their own hip/thigh/shin chain
         with zero cross-leg taffy or inner-thigh collapse.
    """
    zt = float(core.WAIST - 0.035) if z_top is None else float(z_top)
    zb = float(core.ANKLE + 0.115) if z_bot is None else float(z_bot)
    z_split = float(core.CROTCH - 0.012)
    B_body = np.column_stack([core.BP_GL[:, 0], -core.BP_GL[:, 2], core.BP_GL[:, 1]])

    parts: List[Part] = []

    # 1. Waist-to-hip pleated yoke + subtle raised rear koshi-ita board
    y_rows, y_cols = 9, 44
    Q_yoke = np.zeros((y_rows, y_cols, 3), dtype=np.float64)
    for ri in range(y_rows):
        u = ri / float(y_rows - 1)
        z_row = zt + (z_split - zt) * u
        s_hip = u * u * (3.0 - 2.0 * u)
        sl = B_body[(np.abs(B_body[:, 2] - z_row) < 0.022) & (np.abs(B_body[:, 0]) < 0.24)]
        if len(sl) >= 8:
            cx0 = 0.0
            cy0 = 0.5 * float(sl[:, 1].min() + sl[:, 1].max())
            b_rx = float(np.abs(sl[:, 0]).max())
            b_ry = 0.5 * float(sl[:, 1].max() - sl[:, 1].min())
        else:
            c_w = spine_at(min(max(z_row, core.CROTCH), core.TOP))
            cx0, cy0 = float(c_w[0]), float(c_w[1])
            b_rx, b_ry = 0.140, 0.112
        rx = max(b_rx + ease_waist, 0.148 + ease_waist + (0.056 + 0.30 * flare) * s_hip)
        ry = max(b_ry + ease_waist, 0.122 + ease_waist + (0.044 + 0.28 * flare) * s_hip)
        pl_gate = max(0.0, (u - 0.18) / 0.82)
        for ci in range(y_cols):
            ang = 2.0 * math.pi * (ci / float(y_cols))
            nx, ny = math.cos(ang), math.sin(ang)
            # Raised trapezoidal rear koshi-ita at +Y (ny > 0) near top waistband
            koshi_lift = 0.012 * (1.0 - u) * max(0.0, ny) ** 2
            z = z_row + koshi_lift
            # 5 crisp front hida pleats (-Y, ny < 0) + 2 rear pleats (+Y, ny > 0)
            front_w = max(0.0, -ny) ** 1.35
            back_w = max(0.0, ny) ** 1.60
            knife = math.sin(10.0 * ang) + 0.32 * math.sin(20.0 * ang)
            pl = pleat_amp * pl_gate * (front_w * knife + 0.65 * back_w * math.sin(6.0 * ang))
            Q_yoke[ri, ci] = [cx0 + (rx + pl) * nx, cy0 + (ry + pl * 0.92) * ny, z]

    pt_yoke = Part(f"{prefix}_yoke", Q_yoke, True, ["body"] * y_rows, yoke_paint or paint, role="trunk")
    pt_yoke.no_conform = True
    pt_yoke.pbr = {"relief": "pleated_hakama"}
    parts.append(pt_yoke)

    # 2. Left (+X) and Right (-X) wide trapezoidal divided pleated hakama skirt-legs
    z_leg_top = z_split + 0.022
    l_rows, l_cols = 15, 36
    for side_nm, sgn in ((L, 1.0), (R, -1.0)):
        hip_j = np.asarray(J(side_nm + "UpLeg"), dtype=np.float64)
        knee_j = np.asarray(J(side_nm + "Leg"), dtype=np.float64)
        foot_j = np.asarray(J(side_nm + "Foot"), dtype=np.float64)

        def _leg_center_xy(z_val: float) -> tuple[float, float]:
            if z_val >= knee_j[2]:
                t_seg = (hip_j[2] - z_val) / max(1e-6, hip_j[2] - knee_j[2])
                t_seg = min(max(t_seg, 0.0), 1.0)
                p = hip_j + (knee_j - hip_j) * t_seg
            else:
                t_seg = (knee_j[2] - z_val) / max(1e-6, knee_j[2] - foot_j[2])
                t_seg = min(max(t_seg, 0.0), 1.0)
                p = knee_j + (foot_j - knee_j) * t_seg
            return float(p[0]), float(p[1])

        Q_leg = np.zeros((l_rows, l_cols, 3), dtype=np.float64)
        for ri in range(l_rows):
            v = ri / float(l_rows - 1)
            z = z_leg_top + (zb - z_leg_top) * v
            lx, ly = _leg_center_xy(z)
            sl_l = B_body[(np.abs(B_body[:, 2] - z) < 0.020) & (sgn * B_body[:, 0] > 0.005) & (np.abs(B_body[:, 0]) < 0.24)]
            if len(sl_l) >= 6:
                ly = 0.5 * float(sl_l[:, 1].min() + sl_l[:, 1].max())
                b_lx = float(np.abs(sl_l[:, 0] - lx).max())
                b_ly = 0.5 * float(sl_l[:, 1].max() - sl_l[:, 1].min())
            else:
                b_lx, b_ly = 0.085, 0.105
            # Top rows (v < 0.14) tuck cleanly inside the hip yoke; below z_split, flare trapezoidally to wide hem
            if v < 0.14:
                t_tuck = v / 0.14
                rx = max(b_lx + ease_waist, (0.102 + ease_waist) * (1.0 - t_tuck) + (0.112 + ease_waist + 0.18 * flare) * t_tuck)
                ry = max(b_ly + ease_waist, (0.136 + ease_waist) * (1.0 - t_tuck) + (0.146 + ease_waist + 0.24 * flare) * t_tuck)
            else:
                t_fl = (v - 0.14) / 0.86
                hem_tuck = -0.004 if ri == l_rows - 1 else 0.0
                rx = max(b_lx + ease_waist, 0.112 + ease_waist + (0.18 + 0.64 * t_fl) * flare + hem_tuck)
                ry = max(b_ly + ease_waist, 0.146 + ease_waist + (0.24 + 0.80 * t_fl) * flare + hem_tuck)

            # Shift leg column center slightly toward midline so inner gusset walls meet like a divided skirt
            cx_panel = lx * (0.88 + 0.08 * v)
            med_min = 0.0070 + 0.0065 * v
            pl_scale = min(1.0, v / 0.18) * (0.45 + 0.65 * v)

            for ci in range(l_cols):
                ang = 2.0 * math.pi * (ci / float(l_cols))
                nx, ny = math.cos(ang), math.sin(ang)
                sq = 1.0 + 0.065 * math.cos(4.0 * ang)
                front_m = max(0.0, -ny) ** 1.25
                back_m = max(0.0, ny) ** 1.50
                saw_f = math.sin(6.0 * ang * sgn) + 0.36 * math.sin(12.0 * ang * sgn)
                saw_b = math.sin(4.0 * ang * sgn)
                pl = pleat_amp * pl_scale * (front_m * saw_f + 0.70 * back_m * saw_b)

                px = cx_panel + (rx * sq + pl * 0.75) * nx
                py = ly + (ry * sq + pl) * ny
                # Strict medial machigi plane: never cross x=0 and never collapse into inner thigh!
                if sgn * px < med_min:
                    t_med = min(1.0, (med_min - sgn * px) / max(rx, 1e-4))
                    px = sgn * (med_min + 0.0015 * (1.0 - abs(ny)))
                    py = ly + (ry * (1.0 + 0.04 * t_med)) * ny
                Q_leg[ri, ci] = [px, py, z]

        pt_leg = Part(f"{prefix}_leg_{side_nm[0]}", Q_leg, True, ["body"] * l_rows, paint, role="leg", side=side_nm[0])
        pt_leg.no_conform = True
        pt_leg.pbr = {"relief": "pleated_hakama"}
        parts.append(pt_leg)

    return parts

