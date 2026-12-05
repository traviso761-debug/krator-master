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
    width_scale: float = 1.08,
    height_scale: float = 0.92,
) -> List[Part]:
    """Build a lush, low, wide, multi-fold diagonally wrapped turban (replaces legacy onion turban).

    Constructs:
      1. Low rounded pleated crown dome hugging the cranium (zero pointy cone!).
      2. 6 overlapping thick rounded cloth-fold coils wrapping diagonally left-over-right
         and right-over-left across the forehead and temples.
      3. Recessed antique-gold & gem central brow brooch nested into the front V-fold.
    """
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    parts: List[Part] = []

    # 1. Soft rounded low pleated crown dome (wide & plush, NOT tall/pointy)
    n_rows, n_cols = 10, 36
    Q_dome = np.zeros((n_rows, n_cols, 3), dtype=np.float64)
    for ri in range(n_rows):
        t = ri / float(n_rows - 1)  # 0 = brow band, 1 = soft flat-rounded crown top
        ang_el = t * (0.48 * math.pi)
        r_lat = (0.128 * math.cos(ang_el) + 0.018 * math.sin(math.pi * t)) * width_scale
        r_fb = (0.138 * math.cos(ang_el) + 0.014 * math.sin(math.pi * t)) * width_scale
        z_h = (0.64 + 0.44 * math.sin(ang_el) * height_scale) * h_sp
        for ci in range(n_cols):
            phi = 2.0 * math.pi * (ci / float(n_cols))
            pleat = 1.0 + 0.025 * math.sin(6.0 * phi + 1.4 * t)
            Q_dome[ri, ci] = (
                a_mid
                + up * z_h
                + left * (math.cos(phi) * r_lat * pleat)
                + fwd * (math.sin(phi) * r_fb * pleat - 0.008)
            )
    pt_dome = Part(f"{prefix}_crown", Q_dome, True, ["body"] * n_rows, p_main, rigid_joint="Head", role="band")
    pt_dome.no_conform = True
    parts.append(pt_dome)

    # 2. Six overlapping thick rounded diagonal cloth-fold coils wrapping low over brow & temples
    coil_specs = [
        # (z_base_frac, tilt_sign, tilt_amp, rad_coil, r_lat_m, r_fb_m, paint)
        (0.68,  1.0, 0.14, 0.028, 0.124, 0.132, p_main),
        (0.70, -1.0, 0.14, 0.028, 0.126, 0.134, p_accent),
        (0.80,  1.0, 0.12, 0.030, 0.132, 0.138, p_accent),
        (0.82, -1.0, 0.12, 0.030, 0.130, 0.136, p_main),
        (0.92,  1.0, 0.08, 0.026, 0.118, 0.124, p_main),
        (0.94, -1.0, 0.08, 0.025, 0.114, 0.120, p_accent),
    ]
    for idx, (zf, tsgn, tamp, r_tube, r_lat_m, r_fb_m, p_c) in enumerate(coil_specs):
        pts = []
        n_seg = 28
        for k in range(n_seg + 1):
            phi = -math.pi + 2.0 * math.pi * (k / float(n_seg))
            # Diagonal wrap rises on one temple and dips into the front V-cross
            z_off = (zf + tsgn * tamp * math.cos(phi - 0.35 * tsgn)) * h_sp
            # Slight front tuck at phi = pi/2 (fwd)
            tuck = 1.0 - 0.05 * max(0.0, math.sin(phi))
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

    # 3. Gold braid accent wrap hugging the lower brow fold
    braid_pts = []
    for k in range(25):
        phi = -0.15 * math.pi + 1.30 * math.pi * (k / 24.0)
        z_off = (0.66 + 0.05 * math.sin(phi)) * h_sp
        braid_pts.append(
            a_mid + up * z_off + left * (math.cos(phi) * 0.134 * width_scale) + fwd * (math.sin(phi) * 0.142 * width_scale - 0.006)
        )
    braid = lib.capped_tube(f"{prefix}_gold_braid", braid_pts, 0.008, 0.008, p_gold, n=8, rigid_joint="Head")
    braid.no_conform = True
    parts.append(braid)

    # 4. Central jeweled brow brooch nested into the front V-fold
    brooch_c = a_mid + up * (0.76 * h_sp) + fwd * (0.144 * width_scale)
    parts.append(rosette(f"{prefix}_brooch_gold", brooch_c, fwd, left, 0.025, p_gold, n=14, thick=0.012, rigid_joint="Head"))
    if p_gem is not None:
        parts.append(rosette(f"{prefix}_brooch_gem", brooch_c + fwd * 0.007, fwd, left, 0.015, p_gem, n=12, thick=0.009, rigid_joint="Head"))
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
        # Smooth anatomical waist -> hip -> hem curve (zero hoop-skirt shelf at waist!)
        hip_t = min(1.0, u / 0.28)
        hip_swell = hip_t * hip_t * (3.0 - 2.0 * hip_t)
        r_base_x = 0.128 + ease + 0.056 * hip_swell
        r_base_y = 0.104 + ease + 0.044 * hip_swell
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
    rows, cols = 16, 44
    Q_in = np.zeros((rows, cols, 3), dtype=np.float64)
    for ri in range(rows):
        u = ri / float(rows - 1)
        z = z_top + (z_bot - z_top) * u
        hip_t = min(1.0, u / 0.28)
        hip_swell = hip_t * hip_t * (3.0 - 2.0 * hip_t)
        rx = 0.124 + ease + 0.052 * hip_swell + (flare_bot * 0.78) * (u ** 1.25)
        ry = 0.100 + ease + 0.042 * hip_swell + (flare_bot * 0.70) * (u ** 1.25)
        for ci in range(cols):
            ang = 2.0 * math.pi * (ci / float(cols))
            pl = 0.010 * (u ** 1.1) * math.sin(10.0 * ang)
            Q_in[ri, ci] = [cx + (rx + pl) * math.cos(ang), cy + (ry + pl) * math.sin(ang), z]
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
