#!/usr/bin/env python3
"""
godot/tools/build_ancient_ruins_props.py
Godot-native, 1K-PBR props, furniture, trap and guardian dressing for the Ancient ruins round Greater Xanadu
(the five guarded ruins of `openworld/xanadu-sphere/PLAN-GUARDED-RUINS.md` and the two extraplanar sites of
`PLAN-EXTRAPLANAR-SITES.md`). The pieces are the ones `core/delve/22-core-delve-dress.js` (`KDELVE.DRESS`) lays in each
site's cells, one GLB root per (key, variant), named `<key>__v<n>`, so a Godot site reads the same dress records.

Writes:
  godot/data/props/ruins/<set>.glb          one kit per site set (roots `<key>__v<n>`, each with a `-convcolonly` box)
  godot/data/props/ruins/ruin_props.json    the manifest: key, variant, root, glb, dims, anchor, lights, sets

Run: python3 godot/tools/build_ancient_ruins_props.py [--set gun_prow]
Every root rests at min_y = 0, fits its catalog footprint (w x d x h from the dress records, 6% slack), and every
material is 3-map PBR (`assert_glb_100pct_pbr`). Signage is pre-Cataclysm stencil codes on Ancient plates only.
"""

from __future__ import annotations

import argparse
import json
import math
import os
import sys
from pathlib import Path
from typing import Callable, Dict, List, Optional, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")

import numpy as np

TOOLS_DIR = Path(__file__).resolve().parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from _trailside_pbr import (  # noqa: E402
    TAU,
    MultiMatMeshBuilder,
    REPO_ROOT,
    SceneNodeSpec,
    assert_glb_100pct_pbr,
    build_convex_box_collider,
    export_pbr_setpieces_glb,
    rot_x,
    rot_y,
    rot_z,
)
from _ruin_props_more import MORE_PIECES, more_materials, remains_variant  # noqa: E402
from _ruin_props_kit import (  # noqa: E402
    FACE_MODULES,
    bolt_heads,
    bounds,
    build_materials,
    cable,
    circle_pts,
    cyl_along,
    d_handle,
    ground,
    lathe_along,
    louvre,
    mark,
    panel_decal,
    ribbon,
    profile_x,
    profile_z,
    rbox,
    xform_since,
)

OUT_DIR = REPO_ROOT / "godot" / "data" / "props" / "ruins"
MANIFEST = OUT_DIR / "ruin_props.json"
PI = math.pi

Built = Tuple[MultiMatMeshBuilder, List[SceneNodeSpec], List[Dict]]   # visual, articulated children, lights


# ==============================================================================
# Shared sub-assemblies
# ==============================================================================
def _shell(mb: MultiMatMeshBuilder, p: Tuple[float, float, float], d: Tuple[float, float, float], spent: bool = False,
           L: float = 0.80) -> None:
    """An 88 mm fixed round: rimmed brass case with its extractor groove and shoulder, a copper driving band, the olive
    projectile with its yellow band, and the fuse. `spent`: the case alone, open at the mouth, a dented primer."""
    cr = 0.054   # case radius
    cl = 0.52 * L
    case = [(0.0, 0.0), (0.060, 0.0), (0.060, 0.010), (0.050, 0.014), (0.050, 0.020), (cr, 0.024),
            (cr * 0.985, cl * 0.80), (0.046, cl * 0.88), (0.046, cl)]
    if spent:
        case = case + [(0.042, cl), (0.042, cl * 0.88), (0.044, 0.05)]
        lathe_along(mb, "brass", case, p, d, n=20)
        dv = np.asarray(d, np.float32) / np.linalg.norm(d)
        lathe_along(mb, "brass_tarnish", [(0.0, -0.001), (0.013, -0.001), (0.013, 0.004), (0.0, 0.004)], tuple(np.asarray(p) - dv * 0.001), d, n=10)
        return
    lathe_along(mb, "brass", case, p, d, n=20)
    dv = np.asarray(d, np.float32) / np.linalg.norm(d)
    q = np.asarray(p, np.float32) + dv * cl
    lathe_along(mb, "copper", [(0.0, 0.0), (0.046, 0.0), (0.0465, 0.022), (0.044, 0.026), (0.0, 0.026)], tuple(q), d, n=20)
    q2 = q + dv * 0.026
    pl = L - cl - 0.026 - 0.07
    proj = [(0.0, 0.0), (0.044, 0.0), (0.044, pl * 0.45), (0.040, pl * 0.70), (0.030, pl * 0.88), (0.020, pl)]
    lathe_along(mb, "shell_body", proj, tuple(q2), d, n=20)
    q3 = q2 + dv * pl
    lathe_along(mb, "steel", [(0.020, 0.0), (0.018, 0.035), (0.011, 0.060), (0.004, 0.07), (0.0, 0.07)], tuple(q3), d, n=14)
    lathe_along(mb, "brass_tarnish", [(0.0, -0.001), (0.013, -0.001), (0.013, 0.004), (0.0, 0.004)], tuple(np.asarray(p) - dv * 0.001), d, n=10)


def _lamp(mb: MultiMatMeshBuilder, p, d, r: float, lit: Optional[str], off: str = "lens_red") -> None:
    """An indicator lamp: a bezel ring and a domed lens (lit material when `lit`)."""
    lathe_along(mb, "steel", [(r * 0.0, 0.0), (r * 1.45, 0.0), (r * 1.45, 0.006), (r * 1.1, 0.009), (r * 1.1, 0.004), (0, 0.004)], p, d, n=14)
    dv = np.asarray(d, np.float32) / np.linalg.norm(d)
    lathe_along(mb, lit or off, [(0.0, 0.0), (r, 0.0), (r * 0.9, r * 0.5), (r * 0.5, r * 0.85), (0.0, r * 0.95)], tuple(np.asarray(p) + dv * 0.004), d, n=14)


def _foot_pad(mb, reg, x, z, r=0.035):
    mb.add_cylinder(reg, r, r * 0.9, 0.02, n_seg=12, center=(x, 0.01, z))


# ==============================================================================
# GUN PROW
# ==============================================================================
def b_console_bank(mats, v: int) -> Built:
    """The fire-control console: a plinth on a rubber toe-kick, louvred and door-panelled cabinet, a sloping desk of three
    faceplate modules with real toggles, knobs, a meter and guarded keys, a hooded tier of four tube screens.
    v0 dead, v1 one screen lit (the search radar), v2 smashed (cracked tubes, a burst screen, glass on the desk)."""
    mb = MultiMatMeshBuilder("anr_console_bank", mats)
    W, D = 2.4, 0.9
    zb = -D / 2
    # toe-kick and plinth
    mb.add_box("rubber", (W - 0.06, 0.08, 0.60), (0, 0.04, zb + 0.34))
    mb.add_box("dark_steel", (W, 0.025, 0.70), (0, 0.0925, zb + 0.35))
    # cabinet body
    mb.add_box("panel_grey", (W - 0.10, 0.60, 0.66), (0, 0.405, zb + 0.34))
    # cheeks: a moulded side profile at each end, white alloy, rounded
    prof = [(zb, 0.08), (zb + 0.71, 0.08), (zb + 0.71, 0.70), (zb + 0.74, 0.76), (zb + 0.36, 0.98),
            (zb + 0.36, 1.62), (zb + 0.30, 1.70), (zb, 1.70)]
    for sx in (-1, 1):
        x0 = sx * (W / 2) - (0.05 if sx > 0 else 0.0)
        profile_x(mb, "alloy_white", prof, x0, x0 + 0.05, round_r=0.018)
        bolt_heads(mb, "steel", [(sx * (W / 2 + 0.0005), y, z) for y, z in ((0.3, zb + 0.15), (0.3, zb + 0.6), (1.3, zb + 0.12))],
                   (sx, 0, 0), r=0.010, h=0.006)
    # cabinet front: four doors; outer two louvred, inner two plain with a key lock
    zf = zb + 0.67
    for i in range(4):
        x = -0.85 + i * 0.567
        mb.add_box("panel_grey", (0.53, 0.52, 0.018), (x, 0.42, zf + 0.009))
        if i in (0, 3):
            louvre(mb, "dark_steel", "panel_grey", 0.36, 0.22, (x, 0.32, zf + 0.022), n=7)
        else:
            mb.add_cylinder("steel", 0.016, 0.016, 0.012, n_seg=12, axis="z", center=(x + 0.19, 0.55, zf + 0.024))
            mb.add_box("dark_steel", (0.004, 0.012, 0.004), (x + 0.19, 0.55, zf + 0.031))
        d_handle(mb, "steel", (x + 0.20, 0.42, zf + 0.018), span=0.10, stand=0.03, r=0.006, axis="y")
        for hy in (0.24, 0.60):
            mb.add_cylinder("dark_steel", 0.010, 0.010, 0.05, n_seg=8, center=(x - 0.27, hy, zf + 0.012))
    # the desk: a slab sloped toward the operator
    a = math.radians(18.0)
    L = 0.42
    yf, zfront = 0.76, zf + 0.04
    S = np.array([0.0, math.sin(a), -math.cos(a)], np.float32)
    N = np.array([0.0, math.cos(a), math.sin(a)], np.float32)
    o = np.array([0.0, yf, zfront], np.float32)

    def dp(u: float, t: float, n: float = 0.0):
        return tuple(o + S * (t * L) + N * n + np.array([u, 0, 0], np.float32))

    slab_c = dp(0.0, 0.5, -0.025)
    mb.add_box("panel_grey", (W - 0.10, 0.05, L), slab_c, rot=rot_x(a))
    # the operator's padded rail along the front edge
    mb.add_tube_between("rubber", dp(-1.12, -0.02, -0.01), dp(1.12, -0.02, -0.01), 0.032, 0.032, n_seg=14)
    for sx in (-1.13, 1.13):
        mb.add_sphere("rubber", 0.032, center=dp(sx, -0.02, -0.01), n_seg=12, n_rings=6)
    # three faceplate modules, each 0.46 x 0.42, with their 3D controls at the painted spots
    mods = [("toggles", -0.72), ("fire", 0.0), ("knobs", 0.72)] if v != 2 else [("toggles", -0.72), ("fire", 0.0), ("knobs", 0.72)]
    Rface = rot_x(a) @ rot_x(-PI / 2)
    for mod, ux in mods:
        mb.add_quad_panel("face_" + mod, 0.46, 0.42, dp(ux, 0.5, 0.0015), rot=Rface)
        # module frame
        for t0 in (0.0, 1.0):
            mb.add_box("dark_steel", (0.48, 0.008, 0.014), dp(ux, t0, 0.003), rot=rot_x(a))
        for kind, u, t, _lab in FACE_MODULES[mod]:
            x = ux - 0.23 + u * 0.46
            p = dp(x, t, 0.0)
            if kind == "toggle":
                lathe_along(mb, "steel", [(0, 0), (0.011, 0), (0.011, 0.006), (0.007, 0.008), (0.006, 0.014), (0, 0.014)], p, tuple(N), n=6, smooth=False)
                tip = np.asarray(p) + N * 0.045 + S * (0.012 if (int(x * 100) % 2 or v == 1) else -0.012)
                mb.add_tube_between("steel", tuple(np.asarray(p) + N * 0.012), tuple(tip), 0.0028, 0.0022, n_seg=8)
                mb.add_sphere("steel", 0.0042, center=tuple(tip), n_seg=8, n_rings=4)
            elif kind == "knob":
                lathe_along(mb, "plastic_dark", [(0, 0), (0.026, 0), (0.026, 0.004), (0.024, 0.022), (0.018, 0.028), (0, 0.029)], p, tuple(N), n=18, smooth=False)
                mb.add_box("alloy_white", (0.004, 0.003, 0.022), tuple(np.asarray(p) + N * 0.0295 + S * 0.009), rot=rot_x(a))
            elif kind == "lamp":
                lit = None
                if v == 1:
                    lit = "glow_green" if t < 0.75 else ("glow_amber" if int(round(x * 50)) % 3 == 0 else None)
                _lamp(mb, p, tuple(N), 0.009, lit, off="lens_amber" if mod == "fire" else "lens_green")
            elif kind == "guard":
                # a recessed red key under a hinged clear-ish guard (raised on the lit console, shut on the others)
                lathe_along(mb, "steel", [(0, 0), (0.026, 0), (0.026, 0.006), (0, 0.006)], p, tuple(N), n=16)
                lathe_along(mb, "lens_red", [(0, 0), (0.017, 0), (0.016, 0.014), (0.0, 0.016)], tuple(np.asarray(p) + N * 0.006), tuple(N), n=16)
                hinge = np.asarray(p) + S * 0.032 + N * 0.03
                ang = -1.2 if v == 1 else 0.0
                Rg = rot_x(a + ang)
                mb.add_box("lens_amber", (0.07, 0.004, 0.066), tuple(hinge + (Rg @ np.array([0, 0, 0.033], np.float32))), rot=Rg)
                mb.add_tube_between("steel", tuple(hinge - np.array([0.03, 0, 0])), tuple(hinge + np.array([0.03, 0, 0])), 0.004, 0.004, n_seg=8)
            elif kind == "key":
                mb.add_box("plastic_dark", (0.024, 0.012, 0.024), tuple(np.asarray(p) + N * 0.006), rot=rot_x(a))
            elif kind == "meter":
                mb.add_box("dark_steel", (0.13, 0.01, 0.075), tuple(np.asarray(p) + N * 0.004), rot=rot_x(a))
                mb.add_box("glass_dark", (0.11, 0.004, 0.058), tuple(np.asarray(p) + N * 0.010), rot=rot_x(a))
                # the needle, resting at zero on a dead console
                n0 = np.asarray(p) + N * 0.011 - S * 0.022
                ang_n = -0.9 if v != 1 else 0.25
                tip = n0 + np.array([math.sin(ang_n) * 0.045, 0, 0]) + S * (math.cos(ang_n) * 0.045)
                mb.add_tube_between("alloy_white", tuple(n0), tuple(tip), 0.0012, 0.0008, n_seg=5)
    # the screen tier: a hooded back panel tilted 8 deg toward the desk
    b = math.radians(8.0)
    ty0, tz = 0.98, zb + 0.20
    tier_h = 0.66
    Rt = rot_x(b)
    mb.add_box("panel_grey", (W - 0.10, tier_h, 0.30), (0, ty0 + tier_h / 2, zb + 0.15))
    fz = zb + 0.30
    # screen bezels and tubes
    screens = ["scr_dead", "scr_dead_b", "scr_dead", "scr_dead_b"]
    if v == 1:
        screens[2] = "scr_radar"
    if v == 2:
        screens = ["scr_crack", "scr_dead", "scr_crack_b", "scr_crack"]
    for i in range(4):
        x = -0.855 + i * 0.57
        cy = ty0 + 0.30
        # bezel: a white alloy frame with a deep rounded opening
        hole = [(-0.235, -0.205), (0.235, -0.205), (0.235, 0.205), (-0.235, 0.205)]
        profile_z(mb, "alloy_white", [(-0.27, -0.245), (0.27, -0.245), (0.27, 0.245), (-0.27, 0.245)], fz, fz + 0.035,
                  round_r=0.012, holes=[hole], offset=(x, cy, 0.0))
        burst = v == 2 and i == 1
        if burst:
            # a burst tube: the throat painted back to the gun, jagged glass teeth standing round the rim, the gun's neck
            mb.add_quad_panel("scr_burst", 0.47, 0.41, (x, cy, fz + 0.004))
            for k in range(16):
                ang0 = TAU * k / 16.0
                rx, ry = 0.225 * math.cos(ang0), 0.195 * math.sin(ang0)
                L2 = 0.025 + 0.05 * ((k * 7) % 5) / 5.0
                tip = (x + rx * (1 - L2 * 2.2), cy + ry * (1 - L2 * 2.4), fz + 0.012)
                mb.add_raw("glass_dark", np.array([(x + rx - 0.02 * math.sin(ang0), cy + ry + 0.02 * math.cos(ang0), fz + 0.008),
                                                   (x + rx + 0.02 * math.sin(ang0), cy + ry - 0.02 * math.cos(ang0), fz + 0.008), tip], np.float32),
                           np.tile(np.array([[0, 0, 1]], np.float32), (3, 1)), np.array([[0, 0], [1, 0], [0.5, 1]], np.float32),
                           np.array([0, 1, 2], np.uint32))
            lathe_along(mb, "dark_steel", [(0.0, 0.0), (0.03, 0.0), (0.022, 0.03), (0.012, 0.04), (0.0, 0.045)], (x, cy, fz + 0.004), (0, 0, 1), n=12)
        else:
            mb.add_quad_panel(screens[i], 0.47, 0.41, (x, cy, fz + 0.004))
        # below each screen: a small stencil-free switch strip
        for k in range(3):
            mb.add_cylinder("plastic_dark", 0.010, 0.010, 0.014, n_seg=10, axis="z", center=(x - 0.12 + k * 0.05, ty0 + 0.04, fz + 0.007))
        _lamp(mb, (x + 0.17, ty0 + 0.04, fz), (0, 0, 1), 0.008, "glow_green" if (v == 1 and i == 2) else None, off="lens_green")
    # the hood over the screens and its lamp row
    profile_x(mb, "alloy_white", [(zb, 1.62), (zb + 0.42, 1.60), (zb + 0.42, 1.645), (zb, 1.70)], -W / 2 + 0.05, W / 2 - 0.05, round_r=0.008)
    for k in range(8):
        x = -1.0 + k * 0.285
        _lamp(mb, (x, 1.61, zb + 0.40), (0, -0.4, 1), 0.010, ("glow_amber" if k == 5 else None) if v == 1 else None, off="lens_amber")
    panel_decal(mb, "st_fc2", 0.24, 0.06, (0.0, 1.562, fz + 0.002))
    # under the hood: a strip light (dead) and two vent grilles on the tier's upper corners
    mb.add_box("glass_dark", (W - 0.3, 0.02, 0.03), (0, 1.585, zb + 0.36))
    # back cabling: two fat conduits out of the plinth to the floor and up the wall behind
    cable(mb, "cable_bundle", [(-0.80, 0.03, zb + 0.03), (-0.92, 0.03, zb + 0.10), (-1.08, 0.03, zb + 0.07), (-1.12, 0.3, zb + 0.035), (-1.12, 0.9, zb + 0.03)], 0.028, n=10)
    cable(mb, "rubber", [(0.80, 0.02, zb + 0.02), (0.95, 0.018, zb + 0.08), (1.10, 0.018, zb + 0.04), (1.12, 0.6, zb + 0.025)], 0.018, n=8)
    if v == 2:
        # glass and a fallen bezel shard on the desk and floor
        rng = np.random.default_rng(41)
        for k in range(22):
            x = rng.uniform(-1.0, 1.0)
            t = rng.uniform(0.05, 0.9)
            s = rng.uniform(0.01, 0.035)
            mb.add_box("glass_dark", (s, 0.003, s * rng.uniform(0.5, 1.4)), dp(x, t, 0.004), rot=rot_x(a) @ rot_y(rng.uniform(0, PI)))
        for k in range(16):
            x, z = rng.uniform(-1.1, 0.4), rng.uniform(zf + 0.08, D / 2 - 0.01)
            s = rng.uniform(0.01, 0.04)
            mb.add_box("glass_dark", (s, 0.003, s * rng.uniform(0.5, 1.4)), (x, 0.0015, z), rot=rot_y(rng.uniform(0, PI)))
    return mb, [], ([{"pos": [0.285, 1.28, -0.10], "color": [0.5, 1.0, 0.7], "energy": 0.35, "range": 2.2}] if v == 1 else [])


def b_operator_seat(mats, v: int) -> Built:
    """A swivel seat on a five-star base: castors, a gas column with its gaiter, a moulded pan with a padded cushion, a
    curved back on a steel spine, padded arms. v1 toppled on its side where the room was left in a hurry."""
    mb = MultiMatMeshBuilder("anr_operator_seat", mats)
    for k in range(5):
        a = TAU * k / 5.0 + 0.3
        tip = (0.27 * math.sin(a), 0.07, 0.27 * math.cos(a))
        mb.add_tube_between("dark_steel", (0.0, 0.10, 0.0), tip, 0.026, 0.018, n_seg=10)
        mb.add_sphere("dark_steel", 0.018, center=tip, n_seg=10, n_rings=5)
        # castor fork and wheel
        mb.add_box("plastic_dark", (0.03, 0.04, 0.03), (tip[0], 0.055, tip[2]))
        mb.add_cylinder("rubber", 0.028, 0.028, 0.022, n_seg=14, axis="x", center=(tip[0], 0.028, tip[2]),
                        rot=rot_y(a))
    lathe_along(mb, "dark_steel", [(0.0, 0.06), (0.06, 0.06), (0.05, 0.13), (0.03, 0.15), (0.0, 0.15)], (0, 0, 0), (0, 1, 0), n=16)
    # gaiter (bellows) and column
    prof = [(0.03, 0.15)]
    for i in range(7):
        y = 0.16 + i * 0.03
        prof += [(0.038, y), (0.030, y + 0.015)]
    prof += [(0.03, 0.37)]
    mb.add_lathe("rubber", prof, n_seg=16)
    mb.add_cylinder("steel", 0.018, 0.018, 0.08, n_seg=12, center=(0, 0.41, 0))
    # seat pan: moulded shell and cushion
    rbox(mb, "plastic_dark", (0.50, 0.05, 0.48), 0.02, center=(0, 0.465, 0.0))
    mb.add_tufted_cushion("leather", 0.48, 0.46, thickness=0.07, center=(0, 0.52, 0.0), tufts_x=3, tufts_z=3)
    # the lever under the pan
    mb.add_tube_between("steel", (0.05, 0.445, 0.05), (0.22, 0.43, 0.10), 0.006, 0.006, n_seg=6)
    mb.add_sphere("plastic_dark", 0.014, center=(0.22, 0.43, 0.10), n_seg=10, n_rings=5)
    # spine and back
    cable(mb, "dark_steel", [(0, 0.46, -0.20), (0, 0.46, -0.27), (0, 0.55, -0.29), (0, 0.66, -0.27)], 0.018, n=10)
    rbox(mb, "plastic_dark", (0.46, 0.38, 0.05), 0.03, center=(0, 0.80, -0.25), rot=rot_x(-0.12))
    rbox(mb, "leather", (0.42, 0.34, 0.05), 0.025, center=(0, 0.80, -0.215), rot=rot_x(-0.12))
    for k in range(3):
        mb.add_box("leather", (0.40, 0.006, 0.012), (0, 0.70 + k * 0.10, -0.19 + k * 0.012), rot=rot_x(-0.12))
    # arms
    for sx in (-1, 1):
        cable(mb, "dark_steel", [(sx * 0.20, 0.47, -0.05), (sx * 0.27, 0.50, -0.05), (sx * 0.27, 0.64, -0.02)], 0.014, n=8)
        rbox(mb, "leather", (0.06, 0.035, 0.28), 0.015, center=(sx * 0.27, 0.66, 0.02))
    if v == 1:
        mk = mark(mb)
        xform_since(mb, {}, rot_z(PI / 2) @ rot_y(0.12), (0.0, 0.0, 0.0))
        ground(mb)
        lo, hi = bounds(mb)
        xform_since(mb, {}, None, (-(lo[0] + hi[0]) / 2, 0.0, -(lo[2] + hi[2]) / 2))
    return mb, [], []


def b_plot_table(mats, v: int) -> Built:
    """The plotting table: a light-table on two louvred pedestals and a footrail; a framed plate printed with the spur's
    chart and the last tracks in grease pencil (v0), or the frame empty over its tube grid (v1); a brass plotting arm."""
    mb = MultiMatMeshBuilder("anr_plot_table", mats)
    W, D, H = 2.2, 1.4, 0.95
    for sx in (-1, 1):
        x = sx * 0.78
        mb.add_box("rubber", (0.52, 0.06, 1.10), (x, 0.03, 0))
        mb.add_box("panel_grey", (0.56, 0.72, 1.18), (x, 0.42, 0))
        for sz in (-1, 1):
            louvre(mb, "dark_steel", "panel_grey", 0.40, 0.20, (x, 0.30, sz * 0.595), n=6) if sz > 0 else None
        d_handle(mb, "steel", (x, 0.62, 0.592), span=0.14, stand=0.03, r=0.006)
    # footrail and stretcher
    mb.add_tube_between("steel", (-0.50, 0.16, 0.42), (0.50, 0.16, 0.42), 0.02, 0.02, n_seg=12)
    mb.add_box("dark_steel", (1.0, 0.10, 0.06), (0, 0.55, -0.40))
    # the table top: a white frame round the plate, rounded corners
    hole = [(-0.98, -0.58), (0.98, -0.58), (0.98, 0.58), (-0.98, 0.58)]
    Rtop = rot_x(-PI / 2)
    profile_z(mb, "alloy_white", [(-1.1, -0.7), (1.1, -0.7), (1.1, 0.7), (-1.1, 0.7)], 0.0, 0.08, round_r=0.05, holes=[hole],
              rot=Rtop, offset=(0, 0.79, 0))
    # the light box under the plate
    mb.add_box("dark_steel", (1.98, 0.14, 1.18), (0, 0.72, 0))
    panel_decal(mb, "lamp_grid", 1.96, 1.16, (0, 0.792, 0), "+y")
    if v == 0:
        mb.add_box("glass_dark", (1.98, 0.012, 1.18), (0, 0.85, 0))
        panel_decal(mb, "chart_plot", 1.96, 1.16, (0.0, 0.856, 0.0), "+y")
        # the grease pencils and a wiper left on the plate's edge
        for k, col in enumerate(("lens_red", "plastic_dark", "lens_red")):
            mb.add_tube_between(col, (0.4 + k * 0.05, 0.877, 0.62), (0.52 + k * 0.05, 0.877, 0.64), 0.006, 0.006, n_seg=8)
    # rim: a raised lip and a pencil trough on the operator side
    mb.add_box("dark_steel", (2.0, 0.03, 0.06), (0, 0.885, 0.66))
    # the plotting arm: a pantograph pivoted at the far left corner, brass on steel
    piv = np.array([-1.02, 0.89, -0.62], np.float32)
    lathe_along(mb, "steel", [(0, 0), (0.04, 0), (0.04, 0.03), (0.025, 0.05), (0, 0.05)], tuple(piv - np.array([0, 0.03, 0])), (0, 1, 0), n=16)
    e1 = piv + np.array([0.62, 0.035, 0.38], np.float32)
    e2 = e1 + np.array([0.48, 0.0, -0.18], np.float32)
    mb.add_box("brass", (0.72, 0.012, 0.03), tuple((piv + e1) / 2 + np.array([0, 0.035, 0])), rot=rot_y(-math.atan2(0.38, 0.62)))
    mb.add_box("brass", (0.52, 0.012, 0.03), tuple((e1 + e2) / 2 + np.array([0, 0.012, 0])), rot=rot_y(-math.atan2(-0.18, 0.48)))
    mb.add_cylinder("steel", 0.022, 0.022, 0.03, n_seg=14, center=tuple(e1 + np.array([0, 0.02, 0])))
    lathe_along(mb, "lens_red", [(0, 0), (0.02, 0.0), (0.012, 0.03), (0, 0.035)], tuple(e2 + np.array([0, 0.01, 0])), (0, -1, 0), n=12)
    mb.add_cylinder("steel", 0.016, 0.016, 0.05, n_seg=12, center=tuple(e2 + np.array([0, 0.03, 0])))
    return mb, [], ([{"pos": [0.0, 1.05, 0.0], "color": [0.55, 0.9, 1.0], "energy": 0.25, "range": 2.4}] if v == 0 else [])


def b_shell_rack(mats, v: int) -> Built:
    """The ready-round rack: three tiers of rubber-lined saddles on a bolted angle frame, each tier strapped and buckled,
    seven 88 mm rounds a tier, nose out. v0 full, v1 half taken (the gaps where the loaders pulled them)."""
    mb = MultiMatMeshBuilder("anr_shell_rack", mats)
    W, D, H = 2.0, 0.8, 1.6
    zb = -D / 2
    # uprights: L-angles at four corners, foot plates
    for sx in (-1, 1):
        for zz in (zb + 0.04, zb + 0.74):
            x = sx * (W / 2 - 0.04)
            profile_z(mb, "olive_paint", [(0, 0), (0.06, 0), (0.06, 0.008), (0.008, 0.008), (0.008, 0.06), (0, 0.06)], 0, H - 0.02,
                      rot=rot_x(-PI / 2), offset=(x - 0.03, 0.0, zz + 0.03))
            mb.add_box("dark_steel", (0.10, 0.01, 0.10), (x, 0.005, zz))
            bolt_heads(mb, "steel", [(x - 0.03, 0.01, zz - 0.03), (x + 0.03, 0.01, zz + 0.03)], (0, 1, 0), r=0.009)
        # end gussets with lightening holes
        profile_x(mb, "olive_paint", [(zb, 0.0), (zb + 0.78, 0.0), (zb + 0.78, 0.06), (zb, 0.06)], sx * (W / 2) - 0.012 - (0 if sx < 0 else 0), sx * (W / 2) - 0.004 + 0.008)
    tiers = [0.24, 0.68, 1.12]
    n_per = 7
    pitch = (W - 0.24) / n_per
    rng = np.random.default_rng(17)
    taken = set()
    if v == 1:
        taken = {(2, 0), (2, 1), (2, 2), (2, 4), (2, 5), (2, 6), (1, 2), (1, 3), (1, 6), (0, 5), (2, 3)}
    for ti, ty in enumerate(tiers):
        # two cross rails a tier, saddles on them
        for zz in (zb + 0.14, zb + 0.60):
            mb.add_box("olive_paint", (W - 0.08, 0.05, 0.05), (0, ty - 0.03, zz))
            for k in range(n_per):
                x = -W / 2 + 0.12 + (k + 0.5) * pitch
                # saddle: a block with a V cut lined in rubber
                profile_x(mb, "rubber", [(zz - 0.03, ty - 0.005), (zz + 0.03, ty - 0.005), (zz + 0.03, ty + 0.01), (zz - 0.03, ty + 0.01)],
                          x - 0.065, x + 0.065)
                for sx in (-1, 1):
                    mb.add_box("rubber", (0.03, 0.05, 0.06), (x + sx * 0.055, ty + 0.02, zz), rot=rot_z(sx * 0.6))
        for k in range(n_per):
            if (ti, k) in taken:
                continue
            x = -W / 2 + 0.12 + (k + 0.5) * pitch
            _shell(mb, (x, ty + 0.062, zb + 0.02), (0, 0, 1), L=0.76)
        # the tier's strap over the noses' bases, with its buckle
        y_s = ty + 0.13
        mb.add_box("canvas", (W - 0.12, 0.004, 0.05), (0, y_s, zb + 0.30))
        mb.add_box("steel", (0.05, 0.012, 0.06), (W / 2 - 0.20, y_s + 0.004, zb + 0.30))
        for sx in (-1, 1):
            mb.add_box("canvas", (0.004, 0.13, 0.05), (sx * (W / 2 - 0.06), ty + 0.065, zb + 0.30))
    panel_decal(mb, "st_rack", 0.36, 0.12, (0, 1.48, zb + 0.765))
    mb.add_box("olive_paint", (W - 0.08, 0.14, 0.012), (0, 1.48, zb + 0.755))
    return mb, [], []


def b_ammo_hoist(mats, v: int) -> Built:
    """The ammunition hoist's trunk: a steel channel tower to the deckhead, an endless chain of flight trays running on
    top and bottom sprockets (two trays loaded), the motor and gearbox at its foot, a grilled guard, a call box."""
    mb = MultiMatMeshBuilder("anr_ammo_hoist", mats)
    W, D, H = 1.1, 0.7, 3.0
    zb = -D / 2
    # back plate and side channels
    mb.add_box("olive_paint", (0.80, H - 0.06, 0.03), (0, H / 2, zb + 0.015))
    for sx in (-1, 1):
        x = sx * 0.40
        profile_z(mb, "olive_paint", [(-0.03, 0), (0.03, 0), (0.03, 0.5), (0.02, 0.5), (0.02, 0.012), (-0.02, 0.012), (-0.02, 0.5), (-0.03, 0.5)],
                  0, H - 0.04, rot=rot_x(-PI / 2), offset=(x, 0.0, zb + 0.53))
        bolt_heads(mb, "steel", [(x, 0.4 + 0.5 * k, zb + 0.53) for k in range(5)], (0, 0, 1), r=0.010)
    # head and foot frames
    mb.add_box("olive_paint", (0.86, 0.22, 0.52), (0, H - 0.11, zb + 0.29))
    mb.add_box("concrete", (1.08, 0.10, 0.68), (0, 0.05, zb + 0.34))
    # sprockets
    for yy in (0.62, H - 0.34):
        mb.add_involute_gear("steel", n_teeth=16, module_m=0.018, thickness=0.04, bore_r=0.03, spokes=5, axis="x", center=(0.0, yy, zb + 0.30))
        mb.add_cylinder("dark_steel", 0.035, 0.035, 0.80, n_seg=14, axis="x", center=(0.0, yy, zb + 0.30))
        for sx in (-1, 1):
            mb.add_bearing_pillow_block("dark_steel", bore_r=0.035, width=0.13, center_h=0.06, thickness=0.05, axis="x",
                                        center=(sx * 0.33, yy - 0.06, zb + 0.30), rot=rot_z(0))
    # the chain: two strands up the front and back of the sprockets, links as small boxes
    r_s = 0.16
    for zoff in (-r_s, r_s):
        for k in range(int((H - 0.96) / 0.05)):
            y = 0.62 + k * 0.05
            mb.add_box("dark_steel", (0.05, 0.04, 0.012), (0.0, y + 0.02, zb + 0.30 + zoff))
            mb.add_cylinder("steel", 0.006, 0.006, 0.06, n_seg=6, axis="x", center=(0.0, y, zb + 0.30 + zoff))
    # flight trays on the front strand, two loaded
    for k, y in enumerate((0.95, 1.55, 2.15)):
        zt = zb + 0.30 + r_s + 0.02
        mb.add_box("steel", (0.62, 0.012, 0.16), (0, y, zt + 0.08))
        for sx in (-1, 1):
            mb.add_box("steel", (0.012, 0.08, 0.16), (sx * 0.31, y + 0.04, zt + 0.08))
        mb.add_box("dark_steel", (0.06, 0.08, 0.04), (0, y - 0.02, zt))
        if k < 2:
            _shell(mb, (-0.30, y + 0.06, zt + 0.08), (1, 0, 0), L=0.6)
    # the guard: a grille of bars across the front, open at the loading window
    zg = zb + 0.56
    for yy in (0.15, 0.80, 1.20, 2.40, H - 0.25):
        mb.add_box("olive_paint", (0.86, 0.04, 0.03), (0, yy, zg))
    for k in range(9):
        x = -0.40 + k * 0.10
        mb.add_tube_between("steel", (x, 0.15, zg + 0.005), (x, 0.80, zg + 0.005), 0.006, 0.006, n_seg=6)
        mb.add_tube_between("steel", (x, 2.40, zg + 0.005), (x, H - 0.25, zg + 0.005), 0.006, 0.006, n_seg=6)
    # loading window lip in hazard stripes
    mb.add_box("hazard", (0.86, 0.06, 0.03), (0, 0.80 + 0.05, zg + 0.002))
    mb.add_box("hazard", (0.86, 0.06, 0.03), (0, 2.40 - 0.05, zg + 0.002))
    # motor: a finned drum on its cradle, gearbox and coupling to the lower sprocket shaft
    mx = 0.0
    my = 0.30
    fins = [(0.0, 0.0), (0.12, 0.0)]
    for i in range(10):
        fins += [(0.12, 0.02 + i * 0.03), (0.135, 0.025 + i * 0.03), (0.135, 0.035 + i * 0.03), (0.12, 0.04 + i * 0.03)]
    fins += [(0.12, 0.33), (0.0, 0.33)]
    lathe_along(mb, "olive_paint", fins, (-0.52 + 0.0, my, zb + 0.30), (1, 0, 0), n=20, smooth=False) if False else None
    lathe_along(mb, "olive_paint", fins, (-0.50, my, zb + 0.34), (1, 0, 0), n=20)
    mb.add_box("dark_steel", (0.30, 0.10, 0.24), (-0.34, 0.15, zb + 0.34))
    rbox(mb, "olive_paint", (0.18, 0.22, 0.20), 0.02, center=(0.0 - 0.06, 0.30, zb + 0.34))
    mb.add_cylinder("steel", 0.03, 0.03, 0.20, n_seg=12, axis="y", center=(0.0, 0.48, zb + 0.32))
    # the call box with a lever and two lamps, and the stencil plate
    rbox(mb, "olive_paint", (0.20, 0.30, 0.10), 0.01, center=(0.47, 1.35, zb + 0.10))
    mb.add_tube_between("steel", (0.47, 1.30, zb + 0.15), (0.47, 1.42, zb + 0.24), 0.008, 0.008, n_seg=8)
    mb.add_sphere("lens_red", 0.02, center=(0.47, 1.42, zb + 0.24), n_seg=10, n_rings=5)
    _lamp(mb, (0.43, 1.46, zb + 0.15), (0, 0, 1), 0.012, None, off="lens_green")
    _lamp(mb, (0.51, 1.46, zb + 0.15), (0, 0, 1), 0.012, None, off="lens_red")
    cable(mb, "rubber", [(0.47, 1.20, zb + 0.08), (0.50, 0.9, zb + 0.04), (0.42, 0.3, zb + 0.04), (0.2, 0.2, zb + 0.20)], 0.012)
    panel_decal(mb, "st_mag", 0.40, 0.20, (0, 2.62, zg + 0.016))
    mb.add_box("alloy_white", (0.42, 0.22, 0.01), (0, 2.62, zg + 0.01))
    return mb, [], []


def b_hazard_placard(mats, v: int) -> Built:
    """An enamelled placard on a folded-edge plate, four bolts, hung on its wall: 0 warning, 1 lightning, 2 fall,
    3 beam, 4 bad air (5 mines, for the Gun Prow's neck)."""
    mb = MultiMatMeshBuilder("anr_hazard_placard", mats)
    kind = ["pl_warning", "pl_lightning", "pl_fall", "pl_beam", "pl_air", "pl_mines"][v]
    zb = -0.02
    mb.add_box("steel", (0.58, 0.58, 0.004), (0, 0.30, zb + 0.008))
    for sx in (-1, 1):
        mb.add_box("steel", (0.012, 0.58, 0.02), (sx * 0.29, 0.30, zb + 0.012))
        mb.add_box("steel", (0.58, 0.012, 0.02), (0, 0.30 + sx * 0.29, zb + 0.012))
    panel_decal(mb, kind, 0.57, 0.57, (0, 0.30, zb + 0.010))
    bolt_heads(mb, "steel", [(sx * 0.245, 0.30 + sy * 0.245, zb + 0.0115) for sx in (-1, 1) for sy in (-1, 1)], (0, 0, 1), r=0.011, h=0.006)
    return mb, [], []


def b_cable_tray(mats, v: int) -> Built:
    """Two ladder trays on wall brackets carrying bundled cables; one rung run broken where the bundle sags out and
    hangs, a junction box with its conduit drops."""
    mb = MultiMatMeshBuilder("anr_cable_tray", mats)
    W, D, H = 3.0, 0.4, 2.4
    zb = -D / 2
    for ti, ty in enumerate((1.55, 2.15)):
        # brackets
        for x in (-1.3, 0.0, 1.3):
            mb.add_box("dark_steel", (0.05, 0.06, 0.012), (x, ty + 0.30 - 0.3, zb + 0.006))
            profile_x(mb, "dark_steel", [(zb, ty - 0.02), (zb + 0.36, ty - 0.02), (zb + 0.36, ty), (zb + 0.04, ty), (zb + 0.04, ty - 0.18), (zb, ty - 0.20)], x - 0.006, x + 0.006)
        # ladder rails and rungs
        for zz in (zb + 0.05, zb + 0.34):
            profile_x(mb, "steel", [(zz - 0.01, ty), (zz + 0.01, ty), (zz + 0.01, ty + 0.09), (zz - 0.01, ty + 0.09)], -1.48, 1.48)
        for k in range(30):
            x = -1.45 + k * 0.10
            if ti == 0 and 0.15 < x < 0.62:
                continue
            mb.add_box("steel", (0.02, 0.008, 0.29), (x, ty + 0.004, zb + 0.195))
        # the cables: six to a tray, laid with a little wander
        for c in range(6):
            zc = zb + 0.08 + c * 0.045
            r = 0.016 + (c % 3) * 0.004
            reg = "cable_bundle" if c % 2 == 0 else "rubber"
            if ti == 0 and c >= 2:
                pts = [(-1.5, ty + 0.02 + r, zc), (0.1, ty + 0.02 + r, zc), (0.30, ty - 0.28 - 0.05 * c, zc + 0.02),
                       (0.48, ty - 0.36 - 0.05 * c, zc + 0.03), (0.66, ty + 0.02 + r, zc), (1.5, ty + 0.02 + r, zc)]
            else:
                pts = [(-1.5, ty + 0.02 + r, zc), (-0.5, ty + 0.02 + r, zc + 0.004 * (c % 2)), (0.5, ty + 0.02 + r, zc), (1.5, ty + 0.02 + r, zc)]
            cable(mb, reg, pts, r, sub=5, n=8)
        # broken rungs dangling
        if ti == 0:
            mb.add_box("steel", (0.02, 0.008, 0.29), (0.30, ty - 0.45, zb + 0.20), rot=rot_x(1.2) @ rot_z(0.3))
    # junction box with its door, conduits down and up
    rbox(mb, "panel_grey", (0.42, 0.52, 0.18), 0.015, center=(-0.9, 0.95, zb + 0.09))
    mb.add_box("panel_grey", (0.38, 0.48, 0.012), (-0.9, 0.95, zb + 0.186))
    mb.add_cylinder("steel", 0.012, 0.012, 0.015, n_seg=10, axis="z", center=(-0.74, 0.95, zb + 0.195))
    panel_decal(mb, "pl_lightning", 0.16, 0.16, (-0.9, 1.08, zb + 0.193))
    for x in (-1.0, -0.8):
        mb.add_cylinder("steel", 0.022, 0.022, 0.38, n_seg=12, center=(x, 1.40, zb + 0.07))
        mb.add_cylinder("steel", 0.022, 0.022, 0.62, n_seg=12, center=(x, 0.38, zb + 0.07))
        for yy in (1.30, 0.40):
            mb.add_box("dark_steel", (0.07, 0.02, 0.02), (x, yy, zb + 0.08))
    return mb, [], []


def b_wasp_cradle(mats, v: int) -> Built:
    """A wasp's charging cradle: a ribbed backplate, two cantilever arms with sprung jaws, the charging cups, a coiled
    umbilical with its plug, a drip tray, a status column. v0 charging (contacts lit), v1 dead."""
    mb = MultiMatMeshBuilder("anr_wasp_cradle", mats)
    W, D, H = 1.4, 0.9, 2.2
    zb = -D / 2
    rbox(mb, "alloy_white", (1.10, 2.10, 0.06), 0.03, center=(0, 1.08, zb + 0.03))
    for k in range(5):
        mb.add_box("ceramic_white", (1.0, 0.03, 0.02), (0, 0.35 + k * 0.40, zb + 0.07))
    # arms
    for sx in (-1, 1):
        x = sx * 0.34
        profile_x(mb, "alloy_white", [(zb + 0.06, 1.10), (zb + 0.78, 1.32), (zb + 0.80, 1.40), (zb + 0.72, 1.44), (zb + 0.06, 1.56)],
                  x - 0.035, x + 0.035, round_r=0.015)
        # jaws: a cup lined in rubber, the contact pad inside
        lathe_along(mb, "dark_steel", [(0.0, 0.0), (0.09, 0.0), (0.10, 0.05), (0.08, 0.05), (0.07, 0.01), (0.0, 0.01)],
                    (x, 1.43, zb + 0.66), (0, 1, 0), n=20)
        lathe_along(mb, "glow_cyan" if v == 0 else "lens_green", [(0.0, 0.0), (0.05, 0.0), (0.05, 0.006), (0.0, 0.006)], (x, 1.44, zb + 0.66), (0, 1, 0), n=16)
        mb.add_cylinder("rubber", 0.03, 0.03, 0.10, n_seg=12, axis="x", center=(x, 1.40, zb + 0.30))
    # the yoke the wasp's thorax sits in: a half ring between the arm tips, padded
    mb.add_torus("alloy_white", 0.34, 0.03, n_maj=24, n_min=8, axis="y", arc0=PI * 0.5, arc1=PI * 1.5,
                 offset=(0.0, 1.43, zb + 0.48), rot=rot_y(PI * 0.5))
    mb.add_torus("rubber", 0.31, 0.02, n_maj=24, n_min=6, axis="y", arc0=PI * 0.5, arc1=PI * 1.5,
                 offset=(0.0, 1.45, zb + 0.48), rot=rot_y(PI * 0.5))
    # the umbilical: a coiled lead from the backplate, its plug hanging
    pts = []
    for i in range(36):
        t = i / 35.0
        a = t * TAU * 5
        pts.append((0.0 + 0.05 * math.cos(a), 1.00 - 0.55 * t, zb + 0.20 + 0.05 * math.sin(a)))
    cable(mb, "rubber", [(0, 1.20, zb + 0.07), (0.0, 1.10, zb + 0.16)] + pts[::2], 0.008, sub=2, n=6)
    lathe_along(mb, "dark_steel", [(0.0, 0.0), (0.022, 0.0), (0.022, 0.06), (0.018, 0.08), (0.0, 0.08)], (0.0, 0.45, zb + 0.20), (0, -1, 0), n=12)
    # drip tray
    mb.add_hollow_box_csg("dark_steel", (0.9, 0.06, 0.6), wall_t=0.012, open_face="+y", center=(0, 0.03, zb + 0.42))
    # status column: a lamp stack on the right
    for k, col in enumerate(("glow_green" if v == 0 else "lens_green", "lens_amber", "lens_red")):
        mb.add_cylinder(col, 0.03, 0.03, 0.06, n_seg=14, center=(0.62, 1.70 + k * 0.065, zb + 0.07))
    mb.add_cylinder("dark_steel", 0.032, 0.032, 0.02, n_seg=14, center=(0.62, 1.66, zb + 0.07))
    mb.add_cylinder("dark_steel", 0.012, 0.012, 0.25, n_seg=8, center=(0.62, 1.52, zb + 0.07))
    panel_decal(mb, "st_wasp", 0.30, 0.15, (0, 1.92, zb + 0.062))
    lights = [{"pos": [0.0, 1.5, zb + 0.66], "color": [0.45, 0.95, 1.0], "energy": 0.3, "range": 2.0}] if v == 0 else []
    return mb, [], lights


def b_tool_bench(mats, v: int) -> Built:
    """The menders' bench: a steel top on a drawer pedestal and a leg frame, a vise, a tool board with spanners, drivers
    and a hammer hung on hooks, a shelf of parts bins, a tube lamp under the shelf."""
    mb = MultiMatMeshBuilder("anr_tool_bench", mats)
    W, D, H = 2.2, 0.85, 2.1
    zb = -D / 2
    top_y = 0.90
    mb.add_box("steel", (W - 0.04, 0.05, 0.78), (0, top_y - 0.025, zb + 0.40))
    mb.add_box("dark_steel", (W - 0.04, 0.03, 0.04), (0, top_y - 0.065, zb + 0.78))
    # drawer pedestal (right) with five drawers
    px = 0.72
    mb.add_box("panel_grey", (0.62, top_y - 0.07, 0.72), (px, (top_y - 0.07) / 2, zb + 0.40))
    for k in range(5):
        y = 0.08 + k * 0.155
        mb.add_box("panel_grey", (0.58, 0.14, 0.015), (px, y + 0.07, zb + 0.765))
        d_handle(mb, "steel", (px, y + 0.11, zb + 0.772), span=0.22, stand=0.025, r=0.005)
        mb.add_box("alloy_white", (0.08, 0.03, 0.003), (px - 0.20, y + 0.11, zb + 0.774))
    # leg frame (left)
    for x in (-1.06, -0.20):
        for z in (zb + 0.06, zb + 0.74):
            mb.add_box("dark_steel", (0.05, top_y - 0.07, 0.05), (x, (top_y - 0.07) / 2, z))
        mb.add_box("dark_steel", (0.05, 0.05, 0.68), (x, 0.15, zb + 0.40))
    mb.add_box("dark_steel", (0.86, 0.02, 0.66), (-0.63, 0.17, zb + 0.40))
    # a bin of offcuts on the lower shelf
    mb.add_hollow_box_csg("st_bin" if False else "rust", (0.36, 0.18, 0.28), wall_t=0.012, open_face="+y", center=(-0.6, 0.27, zb + 0.40))
    # vise
    vx = -0.85
    mb.add_box("olive_paint", (0.18, 0.06, 0.22), (vx, top_y + 0.03, zb + 0.70))
    mb.add_box("olive_paint", (0.16, 0.10, 0.05), (vx, top_y + 0.11, zb + 0.66))
    mb.add_box("olive_paint", (0.16, 0.10, 0.05), (vx, top_y + 0.11, zb + 0.78))
    mb.add_tube_between("steel", (vx, top_y + 0.09, zb + 0.66), (vx, top_y + 0.09, zb + 0.89), 0.012, 0.012, n_seg=10)
    mb.add_tube_between("steel", (vx - 0.09, top_y + 0.09, zb + 0.87), (vx + 0.09, top_y + 0.09, zb + 0.87), 0.006, 0.006, n_seg=8)
    for sx in (-1, 1):
        mb.add_sphere("steel", 0.012, center=(vx + sx * 0.09, top_y + 0.09, zb + 0.87), n_seg=8, n_rings=4)
    # the tool board
    by0, by1 = 1.0, 1.70
    mb.add_box("panel_grey", (W - 0.10, by1 - by0, 0.02), (0, (by0 + by1) / 2, zb + 0.01))
    for i in range(20):
        for j in range(7):
            mb.add_box("plastic_dark", (0.008, 0.008, 0.002), (-1.0 + i * 0.105, by0 + 0.05 + j * 0.10, zb + 0.0205))
    # spanners: extruded outlines, graded
    for k in range(6):
        L = 0.16 + k * 0.03
        x = -0.95 + k * 0.09
        jaw = circle_pts(0.0, L / 2, 0.022 + k * 0.002, 14)
        handle = [(-0.008, -L / 2), (0.008, -L / 2), (0.008, L / 2 - 0.01), (-0.008, L / 2 - 0.01)]
        import manifold3d as m3d
        cs = m3d.CrossSection([jaw]) + m3d.CrossSection([handle]) + m3d.CrossSection([circle_pts(0.0, -L / 2, 0.016 + k * 0.0015, 14)])
        cs = cs - m3d.CrossSection([[(-0.008 - k * 0.0008, L / 2), (0.008 + k * 0.0008, L / 2), (0.008 + k * 0.0008, L / 2 + 0.05), (-0.008 - k * 0.0008, L / 2 + 0.05)]])
        cs = cs - m3d.CrossSection([circle_pts(0.0, -L / 2, 0.009 + k * 0.001, 12)])
        mb.add_manifold("steel", cs.extrude(0.006), rot=None, offset=(x, by0 + 0.38, zb + 0.03))
        mb.add_cylinder("steel", 0.003, 0.003, 0.03, n_seg=6, axis="z", center=(x, by0 + 0.38 + L / 2 - 0.03, zb + 0.03))
    # screwdrivers
    for k in range(5):
        x = -0.30 + k * 0.06
        lathe_along(mb, ["lens_red", "lens_amber", "plastic_dark", "lens_red", "lens_green"][k],
                    [(0.0, 0.0), (0.014, 0.0), (0.016, 0.04), (0.014, 0.10), (0.008, 0.11), (0.0, 0.11)], (x, by0 + 0.62, zb + 0.06), (0, -1, 0), n=10)
        mb.add_tube_between("steel", (x, by0 + 0.51, zb + 0.06), (x, by0 + 0.36, zb + 0.06), 0.003, 0.003, n_seg=6)
    mb.add_box("dark_steel", (0.36, 0.02, 0.06), (-0.18, by0 + 0.53, zb + 0.05))
    # hammer
    mb.add_tube_between("wood", (0.18, by0 + 0.12, zb + 0.05), (0.18, by0 + 0.48, zb + 0.05), 0.012, 0.014, n_seg=8)
    mb.add_box("dark_steel", (0.12, 0.035, 0.035), (0.18, by0 + 0.50, zb + 0.05))
    # a coil of wire on a hook, and calipers drawn as two crossed bars
    mb.add_torus("copper", 0.07, 0.008, n_maj=20, n_min=6, axis="z", offset=(0.45, by0 + 0.40, zb + 0.04))
    mb.add_torus("copper", 0.065, 0.008, n_maj=20, n_min=6, axis="z", offset=(0.45, by0 + 0.39, zb + 0.05))
    mb.add_box("steel", (0.012, 0.28, 0.004), (0.70, by0 + 0.40, zb + 0.03), rot=rot_z(0.15))
    mb.add_box("steel", (0.012, 0.28, 0.004), (0.70, by0 + 0.40, zb + 0.035), rot=rot_z(-0.15))
    # shelf with bins, the lamp under it
    sy = 1.86
    mb.add_box("dark_steel", (W - 0.08, 0.025, 0.30), (0, sy, zb + 0.16))
    for x in (-1.0, 1.0):
        profile_x(mb, "dark_steel", [(zb, sy - 0.2), (zb + 0.03, sy - 0.2), (zb + 0.30, sy - 0.0125), (zb, sy - 0.0125)], x - 0.006, x + 0.006)
    for k in range(6):
        x = -0.85 + k * 0.34
        mb.add_hollow_box_csg("plastic_dark" if k % 2 else "olive_paint", (0.28, 0.14, 0.24), wall_t=0.008, open_face="+y",
                              center=(x, sy + 0.08, zb + 0.15))
    mb.add_box("dark_steel", (1.6, 0.04, 0.08), (0, sy - 0.04, zb + 0.24))
    mb.add_box("glass_dark", (1.5, 0.02, 0.05), (0, sy - 0.065, zb + 0.24))
    # on the top: a box of parts and a drive cartridge half stripped
    rbox(mb, "alloy_white", (0.30, 0.12, 0.20), 0.02, center=(0.05, top_y + 0.06, zb + 0.45))
    mb.add_involute_gear("brass", n_teeth=20, module_m=0.006, thickness=0.012, bore_r=0.012, spokes=4, axis="y", center=(0.32, top_y + 0.006, zb + 0.58))
    mb.add_involute_gear("steel", n_teeth=12, module_m=0.006, thickness=0.012, bore_r=0.008, spokes=0, axis="y", center=(0.42, top_y + 0.006, zb + 0.52))
    return mb, [], []


def b_mender_dock(mats, v: int) -> Built:
    """A mender's dock: a pad with alignment chevrons and a centring cone, a back tower with an overhead gantry and its
    hanging manipulator, umbilicals, a status strip. v0 in use (pad lit, arm lowered), v1 dead (arm slumped)."""
    mb = MultiMatMeshBuilder("anr_mender_dock", mats)
    W, D, H = 1.6, 1.1, 2.4
    zb = -D / 2
    # pad
    lathe_along(mb, "dark_steel", [(0.0, 0.0), (0.52, 0.0), (0.55, 0.03), (0.52, 0.06), (0.0, 0.06)], (0, 0, zb + 0.56), (0, 1, 0), n=32)
    mb.add_annulus("hazard", 0.40, 0.50, 0.06, 0.064, n_seg=32, offset=(0, 0, zb + 0.56))
    lathe_along(mb, "glow_amber" if v == 0 else "lens_amber", [(0.0, 0.0), (0.09, 0.0), (0.06, 0.05), (0.0, 0.06)], (0, 0.06, zb + 0.56), (0, 1, 0), n=20)
    for k in range(4):
        a = TAU * k / 4 + PI / 4
        mb.add_box("alloy_white", (0.06, 0.012, 0.16), (0.30 * math.sin(a), 0.066, zb + 0.56 + 0.30 * math.cos(a)), rot=rot_y(a))
    # back tower
    rbox(mb, "alloy_white", (0.40, H - 0.04, 0.24), 0.04, center=(0, (H - 0.04) / 2, zb + 0.12))
    for k in range(6):
        mb.add_box("ceramic_white", (0.30, 0.02, 0.03), (0, 0.30 + k * 0.32, zb + 0.245))
    # gantry beam to the front and its carriage
    profile_x(mb, "alloy_white", [(zb + 0.10, 2.20), (zb + 0.92, 2.22), (zb + 0.92, 2.32), (zb + 0.10, 2.36)], -0.08, 0.08, round_r=0.02)
    cz = zb + 0.62
    rbox(mb, "dark_steel", (0.20, 0.10, 0.18), 0.02, center=(0, 2.15, cz))
    # manipulator: shoulder, upper arm, forearm, a three-finger head
    sh = np.array([0.0, 2.06, cz], np.float32)
    if v == 0:
        el = sh + np.array([0.18, -0.40, 0.10], np.float32)
        wr = el + np.array([-0.10, -0.42, 0.02], np.float32)
    else:
        el = sh + np.array([0.08, -0.46, -0.06], np.float32)
        wr = el + np.array([0.02, -0.55, 0.06], np.float32)
    mb.add_sphere("dark_steel", 0.05, center=tuple(sh), n_seg=14, n_rings=7)
    mb.add_tube_between("alloy_white", tuple(sh), tuple(el), 0.045, 0.038, n_seg=14)
    mb.add_sphere("dark_steel", 0.045, center=tuple(el), n_seg=14, n_rings=7)
    mb.add_tube_between("alloy_white", tuple(el), tuple(wr), 0.036, 0.030, n_seg=14)
    lathe_along(mb, "dark_steel", [(0.0, 0.0), (0.045, 0.0), (0.05, 0.04), (0.03, 0.06), (0.0, 0.06)], tuple(wr), (0, -1, 0), n=16)
    for k in range(3):
        a = TAU * k / 3
        p0 = wr + np.array([0.03 * math.cos(a), -0.05, 0.03 * math.sin(a)], np.float32)
        p1 = p0 + np.array([0.05 * math.cos(a), -0.08, 0.05 * math.sin(a)], np.float32)
        p2 = p1 + np.array([-0.02 * math.cos(a), -0.06, -0.02 * math.sin(a)], np.float32)
        cable(mb, "steel", [tuple(p0), tuple(p1), tuple(p2)], 0.01, sub=3, n=8)
    # umbilicals from the tower to the carriage and down to the pad
    cable(mb, "cable_bundle", [(0.10, 1.90, zb + 0.24), (0.16, 2.05, zb + 0.40), (0.10, 2.12, cz - 0.08)], 0.02)
    cable(mb, "rubber", [(-0.12, 0.40, zb + 0.24), (-0.30, 0.10, zb + 0.40), (-0.25, 0.04, zb + 0.70), (-0.05, 0.065, zb + 0.75)], 0.016)
    # status strip
    for k in range(5):
        lit = "glow_green" if (v == 0 and k < 3) else None
        _lamp(mb, (0.0, 1.40 + k * 0.07, zb + 0.24), (0, 0, 1), 0.012, lit, off="lens_green")
    panel_decal(mb, "st_mender", 0.30, 0.14, (0, 1.95, zb + 0.243))
    lights = [{"pos": [0.0, 0.4, zb + 0.56], "color": [1.0, 0.7, 0.3], "energy": 0.3, "range": 1.8}] if v == 0 else []
    return mb, [], lights


def b_parts_bin(mats, v: int) -> Built:
    """Stacking parts bins with hand slots and label plates, full of fittings and gears. v0 three (two and one on top),
    v1 two and a spill (the top one tipped, its parts across the floor)."""
    mb = MultiMatMeshBuilder("anr_parts_bin", mats)
    import manifold3d as m3d
    from _ruin_props_kit import rbox_solid

    def binbox(center, rot=None, content=True, seed=1):
        sx, sy, sz = 0.56, 0.30, 0.62
        outer = rbox_solid(sx, sy, sz, 0.02, 6)
        cav = m3d.Manifold.cube([sx - 0.03, sy, sz - 0.03], True).translate([0, 0.015, 0])
        slot = rbox_solid(0.14, 0.04, 0.1, 0.018, 6).translate([0, 0.07, sz / 2])
        sol = outer - cav - slot - slot.translate([0, 0, -sz])
        mb.add_manifold("olive_paint", sol, rot=rot, offset=center)
        if rot is None:
            panel_decal(mb, "st_bin", 0.18, 0.075, (center[0] - 0.14, center[1] - 0.03, center[2] + sz / 2 + 0.0005))
        if content:
            rng = np.random.default_rng(seed)
            # fill: a bed of parts at 2/3 depth (a heap the bin's walls hold)
            top = center[1] + 0.05
            for k in range(24):
                x = center[0] + rng.uniform(-0.22, 0.22)
                z = center[2] + rng.uniform(-0.25, 0.25)
                y = top + rng.uniform(-0.02, 0.02)
                kind = k % 4
                if kind == 0 and k % 8 == 0:
                    mb.add_involute_gear("brass" if k % 8 == 0 else "steel", n_teeth=int(rng.integers(10, 18)), module_m=0.005, thickness=0.01,
                                         bore_r=0.008, spokes=0, axis="y", center=(x, y, z), rot=rot_x(rng.uniform(-0.4, 0.4)))
                elif kind in (0, 1):
                    lathe_along(mb, "steel", [(0.0, 0.0), (0.012, 0.0), (0.012, 0.008), (0.006, 0.008), (0.006, 0.06), (0.0, 0.06)],
                                (x, y, z), (rng.uniform(-1, 1), 0.2, rng.uniform(-1, 1)), n=6, smooth=False)
                elif kind == 2:
                    mb.add_torus("dark_steel", 0.018, 0.005, n_maj=12, n_min=5, axis="y", offset=(x, y, z))
                else:
                    mb.add_box("alloy_white", (0.05, 0.02, 0.03), (x, y, z), rot=rot_y(rng.uniform(0, PI)))
            mb.add_box("dark_steel", (0.50, 0.012, 0.56), (center[0], top - 0.03, center[2]))

    binbox((-0.30, 0.15, 0.0), seed=3)
    if v == 0:
        binbox((0.30, 0.15, 0.0), seed=4)
        binbox((0.0, 0.45, 0.0), seed=5)
    else:
        # two stacked; the third knocked off on its side, its mouth to the room, its parts across the floor
        binbox((-0.30, 0.45, 0.0), seed=4)
        binbox((0.42, 0.28, -0.02), rot=rot_z(-PI / 2) @ rot_y(0.06), content=False)
        rng = np.random.default_rng(9)
        for k in range(30):
            x, z = rng.uniform(0.02, 0.56), rng.uniform(-0.30, 0.33)
            if x > 0.26 and abs(z) < 0.31:
                x = rng.uniform(0.02, 0.24)
            kind = k % 3
            if kind == 0 and k % 6 == 0:
                mb.add_involute_gear("steel", n_teeth=12, module_m=0.005, thickness=0.01, bore_r=0.008, spokes=0, axis="y", center=(x, 0.005, z))
            elif kind in (0, 1):
                lathe_along(mb, "steel", [(0.0, 0.0), (0.012, 0.0), (0.012, 0.008), (0.006, 0.008), (0.006, 0.06), (0.0, 0.06)],
                            (x, 0.006, z), (math.cos(k), 0.0, math.sin(k)), n=6, smooth=False)
            else:
                mb.add_torus("dark_steel", 0.018, 0.005, n_maj=12, n_min=5, axis="y", offset=(x, 0.005, z))
    ground(mb)
    return mb, [], []


def b_cable_drum(mats, v: int) -> Built:
    """A cable drum on its axle stand: two flanges with lightening holes, the barrel wound in layers, the free end
    paid out across the floor, a crank and a pawl."""
    mb = MultiMatMeshBuilder("anr_cable_drum", mats)
    R = 0.62
    ay = 0.72
    holes = [circle_pts(0.38 * math.cos(TAU * k / 6), 0.38 * math.sin(TAU * k / 6), 0.10, 18) for k in range(6)]
    for zz in (-0.36, 0.30):
        profile_z(mb, "wood", circle_pts(0, 0, R, 40), zz, zz + 0.06, holes=holes + [circle_pts(0, 0, 0.05, 14)], offset=(0, ay, 0))
        mb.add_torus("steel", R - 0.005, 0.012, n_maj=40, n_min=6, axis="z", offset=(0, ay, zz + 0.03))
        bolt_heads(mb, "steel", [(0.22 * math.cos(TAU * k / 8), ay + 0.22 * math.sin(TAU * k / 8), zz + 0.06) for k in range(8)], (0, 0, 1), r=0.012)
    # barrel and wound cable layers
    mb.add_cylinder("wood", 0.26, 0.26, 0.60, n_seg=28, axis="z", center=(0, ay, 0.0))
    for layer in range(6):
        r = 0.28 + layer * 0.042
        n = 14
        for k in range(n):
            z = -0.30 + 0.022 + k * (0.60 - 0.044) / (n - 1)
            if layer == 5 and k > 8:
                break
            mb.add_torus("cable_bundle" if layer % 2 == 0 else "rubber", r, 0.021, n_maj=36, n_min=6, axis="z", offset=(0, ay, z))
    # stand: two A-frames and an axle
    for zz in (-0.40, 0.40):
        mb.add_tube_between("dark_steel", (-0.55, 0.02, zz), (0.0, ay, zz), 0.03, 0.03, n_seg=10)
        mb.add_tube_between("dark_steel", (0.55, 0.02, zz), (0.0, ay, zz), 0.03, 0.03, n_seg=10)
        mb.add_box("dark_steel", (1.2, 0.04, 0.08), (0, 0.02, zz))
        mb.add_cylinder("steel", 0.06, 0.06, 0.06, n_seg=16, axis="z", center=(0, ay, zz))
    mb.add_cylinder("steel", 0.045, 0.045, 0.88, n_seg=14, axis="z", center=(0, ay, 0))
    # the brake handwheel on the axle's end
    mb.add_torus("dark_steel", 0.13, 0.012, n_maj=28, n_min=6, axis="z", offset=(0, ay, 0.45))
    for k in range(4):
        a = TAU * k / 4 + 0.4
        mb.add_tube_between("dark_steel", (0, ay, 0.45), (0.13 * math.cos(a), ay + 0.13 * math.sin(a), 0.45), 0.008, 0.008, n_seg=6)
    mb.add_cylinder("steel", 0.03, 0.03, 0.04, n_seg=12, axis="z", center=(0, ay, 0.45))
    # the free end, paid out
    top = (0.0, ay + 0.49, 0.10)
    cable(mb, "cable_bundle", [(0.30, ay + 0.40, 0.10), (0.58, ay + 0.1, 0.12), (0.66, 0.30, 0.16), (0.66, 0.025, 0.26), (0.66, 0.022, 0.42)], 0.021, n=8)
    panel_decal(mb, "st_drum", 0.26, 0.10, (0.0, ay - 0.42, 0.361))
    return mb, [], []


def b_sentry_hopper(mats, v: int) -> Built:
    """The sentry gun's ammunition hopper on the roof: an armoured box on skids with a hinged lid (`Lid_Hopper`), a belt
    of rounds feeding into a linked chute that leaves through the side, grab handles, hazard edging."""
    mb = MultiMatMeshBuilder("anr_sentry_hopper", mats)
    W, D, H = 1.4, 1.0, 1.3
    # skids
    for z in (-0.32, 0.32):
        profile_x(mb, "dark_steel", [(z - 0.05, 0.0), (z + 0.05, 0.0), (z + 0.05, 0.10), (z - 0.05, 0.10)], -0.62, 0.62, round_r=0.01)
        bolt_heads(mb, "steel", [(x, 0.10, z) for x in (-0.5, 0.0, 0.5)], (0, 1, 0), r=0.014)
    # the box
    hol = mb.add_hollow_box_csg("olive_paint", (1.10, 0.86, 0.86), wall_t=0.025, open_face="+y", center=(-0.08, 0.10 + 0.43, 0))
    mb.add_box("hazard", (1.12, 0.05, 0.03), (-0.08, 0.14, 0.43))
    # inside: the belt in folds, rounds on links
    for fold in range(6):
        y = 0.20 + fold * 0.10
        for k in range(14):
            x = -0.55 + k * 0.068
            z = -0.36 + (fold % 2) * 0.04
            p = (x, y, z)
            mb.add_cylinder("brass", 0.016, 0.016, 0.70, n_seg=10, axis="z", center=(x, y + 0.02, 0.0)) if fold == 5 else None
        mb.add_box("dark_steel", (0.98, 0.012, 0.74), (-0.08, y - 0.01, 0.0))
    for k in range(14):
        x = -0.55 + k * 0.068
        lathe_along(mb, "copper", [(0.0, 0.0), (0.016, 0.0), (0.012, 0.04), (0.0, 0.05)], (x, 0.72 + 0.02, 0.35), (0, 0, 1), n=10)
    # the side chute: linked plates bending down off the right side
    pts = [(0.47, 0.78, 0.0), (0.62, 0.80, 0.0), (0.68, 0.60, 0.0), (0.69, 0.25, 0.05), (0.69, 0.05, 0.10)]
    from _ruin_props_kit import smooth_path
    sp = smooth_path(pts, 5)
    for i in range(len(sp) - 1):
        a, b = np.asarray(sp[i]), np.asarray(sp[i + 1])
        d = b - a
        L = float(np.linalg.norm(d))
        if L < 1e-4:
            continue
        ang = math.atan2(d[1], d[0])
        mb.add_box("dark_steel", (L * 0.92, 0.05, 0.16), tuple((a + b) / 2), rot=rot_z(ang))
        mb.add_cylinder("steel", 0.008, 0.008, 0.18, n_seg=6, axis="z", center=tuple(b))
    # grab handles
    for sx in (-1, 1):
        cable(mb, "steel", [(-0.08 + sx * 0.30, 0.80, 0.43), (-0.08 + sx * 0.30, 0.80, 0.49), (-0.08 + sx * 0.18, 0.80, 0.49), (-0.08 + sx * 0.18, 0.80, 0.43)], 0.012, sub=2)
    panel_decal(mb, "st_hopper", 0.42, 0.19, (-0.08, 0.50, 0.431))
    # the lid, hinged at the back edge, a little open
    lid = MultiMatMeshBuilder("Lid_Hopper", mats)
    rbox(lid, "olive_paint", (1.12, 0.04, 0.88), 0.012, center=(0.0, 0.02, 0.44))
    for k in range(3):
        lid.add_box("olive_paint", (1.0, 0.02, 0.03), (0.0, 0.05, 0.14 + k * 0.30))
    for sx in (-0.4, 0.0, 0.4):
        lid.add_cylinder("steel", 0.018, 0.018, 0.12, n_seg=10, axis="x", center=(sx, 0.0, 0.0))
    xform_since(lid, {}, rot_x(-0.35), (0, 0, 0))
    lid_node = SceneNodeSpec("Lid_Hopper", visual=lid, translation=(-0.08, 0.96, -0.44))
    return mb, [lid_node], []


def b_warning_post(mats, v: int) -> Built:
    """A pre-Cataclysm warning post: a galvanised mast in a cast footing, a placard (0 warning, 1 lightning, 2 fall,
    3 bad air) on a bracketed frame, a reflector band and a dead beacon on the cap, a chain hook."""
    mb = MultiMatMeshBuilder("anr_warning_post", mats)
    kind = ["pl_mines", "pl_lightning", "pl_fall", "pl_air"][v]
    lathe_along(mb, "concrete", [(0.0, 0.0), (0.19, 0.0), (0.19, 0.04), (0.16, 0.16), (0.08, 0.20), (0.0, 0.20)], (0, 0, 0), (0, 1, 0), n=10, smooth=False)
    mb.add_cylinder("steel", 0.04, 0.04, 2.20, n_seg=14, center=(0, 1.20, 0))
    for y in (0.55, 0.62):
        mb.add_cylinder("hazard", 0.043, 0.043, 0.05, n_seg=14, center=(0, y, 0))
    # placard frame and placard
    mb.add_box("steel", (0.64, 0.03, 0.03), (0, 2.05, 0.06))
    mb.add_box("steel", (0.64, 0.03, 0.03), (0, 1.43, 0.06))
    for sx in (-1, 1):
        mb.add_box("steel", (0.025, 0.66, 0.025), (sx * 0.31, 1.74, 0.06))
    mb.add_box("steel", (0.58, 0.58, 0.006), (0, 1.74, 0.08))
    panel_decal(mb, kind, 0.57, 0.57, (0, 1.74, 0.083))
    for y in (1.43, 2.05):
        mb.add_box("dark_steel", (0.10, 0.05, 0.08), (0, y, 0.02))
    # beacon cap
    lathe_along(mb, "dark_steel", [(0.0, 0.0), (0.06, 0.0), (0.06, 0.03), (0.0, 0.03)], (0, 2.30, 0), (0, 1, 0), n=14)
    lathe_along(mb, "lens_amber", [(0.0, 0.0), (0.05, 0.0), (0.05, 0.05), (0.03, 0.08), (0.0, 0.085)], (0, 2.33, 0), (0, 1, 0), n=14)
    for k in range(4):
        a = TAU * k / 4
        mb.add_tube_between("dark_steel", (0.052 * math.cos(a), 2.33, 0.052 * math.sin(a)), (0.03 * math.cos(a), 2.41, 0.03 * math.sin(a)), 0.004, 0.004, n_seg=5)
    # a chain hook on the downhill side, a broken link hanging
    mb.add_torus("steel", 0.03, 0.006, n_maj=12, n_min=5, axis="z", offset=(0.06, 0.92, 0.0))
    for k in range(3):
        mb.add_torus("iron_pitted", 0.022, 0.006, n_maj=12, n_min=5, axis="x" if k % 2 else "z", offset=(0.06, 0.88 - k * 0.04, 0.0))
    return mb, [], []


def b_mine_marker(mats, v: int) -> Built:
    """A prodder's marker: a split stake driven at a lean into a small cairn of stones, a rag knotted at its head, white
    where the ground was clean (v0), red on the mine (v1)."""
    mb = MultiMatMeshBuilder("dv_mine_marker", mats)
    rag = "rag_white" if v == 0 else "rag_red"
    lean = rot_z(0.08) @ rot_x(-0.05)
    mk = mark(mb)
    # stake: an eight-sided split stick, sharpened into the ground, a split at the top
    mb.add_lathe("wood", [(0.0, 0.0), (0.020, 0.0), (0.024, 0.10), (0.024, 0.85), (0.02, 0.88), (0.0, 0.88)], n_seg=7, smooth_radial=False)
    mb.add_box("wood", (0.004, 0.08, 0.05), (0.0, 0.84, 0.0))
    # the rag: a knot and two tails stirred by wind
    mb.add_torus(rag, 0.028, 0.012, n_maj=12, n_min=6, axis="y", offset=(0.0, 0.80, 0.0))
    for k, (dx, dz, L) in enumerate(((0.09, 0.03, 0.30), (0.07, -0.025, 0.22))):
        pts = []
        for i in range(10):
            t = i / 9
            pts.append((0.025 + dx * t * 1.4 + 0.015 * math.sin(t * 4 + k), 0.79 - L * t, dz * t * 1.6 + 0.02 * math.sin(t * 6 + k)))
        ribbon(mb, rag, pts, [0.06 - 0.02 * (i / 9) + 0.008 * math.sin(i * 2.1 + k) for i in range(10)], side=(0.3, 0.0, 1.0), thick=0.003)
    xform_since(mb, mk, lean, (0, 0, 0))
    # stones at the foot
    rng = np.random.default_rng(31 + v)
    for k in range(5):
        a = TAU * k / 5 + rng.uniform(-0.3, 0.3)
        r = rng.uniform(0.035, 0.05)
        mb.add_rock_boulder("dirt", (r * 1.3, r * 0.6, r), 0.0, cx=0.07 * math.cos(a), cz=0.07 * math.sin(a), seed=int(rng.integers(1000)), n_seg=8, n_rings=5)
    ground(mb)
    return mb, [], []


def b_remains(mats, v: int) -> Built:
    """What is left of a prodder: a skull and jaw, a run of vertebrae, ribs, the pelvis, the long bones of the legs and
    an arm, a boot with its foot bones in it, shreds of his coat; his prod (a steel rod in a wooden grip) by his hand.
    v0 sprawled face down where the mine threw him."""
    mb = MultiMatMeshBuilder("dv_remains", mats)
    rng = np.random.default_rng(71 + v)
    y0 = 0.0
    # spine along x from the pelvis (x=0.25) to the skull (x=-0.55)
    spine = [(0.22 - k * 0.055, 0.035 + 0.008 * math.sin(k * 0.7), 0.01 * math.sin(k * 0.5)) for k in range(14)]
    for k, p in enumerate(spine):
        mb.add_cylinder("bone", 0.017, 0.017, 0.032, n_seg=10, axis="x", center=p)
        mb.add_box("bone", (0.012, 0.028, 0.012), (p[0], p[1] + 0.022, p[2]))
        mb.add_box("bone", (0.010, 0.010, 0.05), (p[0], p[1] + 0.005, p[2]))
    # ribs: arcs either side of the thoracic run, some broken
    for k in range(9):
        x = -0.10 - k * 0.04
        for sz in (-1, 1):
            if (k * 3 + (sz > 0)) % 7 == 3:
                continue
            arc = [(x, 0.04, 0.0)]
            for i in range(1, 6):
                t = i / 5
                arc.append((x + 0.02 * t, 0.04 + 0.05 * math.sin(t * PI * 0.8), sz * (0.02 + 0.13 * math.sin(t * PI * 0.55))))
            cable(mb, "bone", arc, 0.006, sub=2, n=6)
    # skull: cranium, brow, cheekbones, jaw a little apart
    sk = np.array([-0.66, 0.075, 0.02], np.float32)
    mb.add_sphere("bone", 0.085, center=tuple(sk), scale_xyz=(1.15, 0.85, 0.95), n_seg=18, n_rings=10)
    rbox(mb, "bone", (0.07, 0.085, 0.105), 0.025, center=tuple(sk + np.array([-0.075, -0.03, 0.0])))
    mb.add_box("bone", (0.03, 0.012, 0.12), tuple(sk + np.array([-0.095, 0.012, 0.0])))   # the brow
    for sz in (-1, 1):
        mb.add_sphere("plastic_dark", 0.022, center=tuple(sk + np.array([-0.104, -0.008, sz * 0.026])), scale_xyz=(0.6, 1.0, 1.0), n_seg=10, n_rings=5)
        mb.add_sphere("bone", 0.018, center=tuple(sk + np.array([-0.10, -0.04, sz * 0.05])), scale_xyz=(1.4, 0.7, 0.8), n_seg=8, n_rings=4)
    mb.add_box("plastic_dark", (0.008, 0.024, 0.014), tuple(sk + np.array([-0.111, -0.036, 0.0])))
    for k in range(6):
        mb.add_box("bone", (0.008, 0.012, 0.009), tuple(sk + np.array([-0.135, -0.06, -0.025 + k * 0.01])))
    cable(mb, "bone", [tuple(sk + np.array([-0.12, -0.06, -0.05])), tuple(sk + np.array([-0.16, -0.065, 0.0])), tuple(sk + np.array([-0.12, -0.06, 0.05]))], 0.012, sub=3)
    # pelvis
    for sz in (-1, 1):
        mb.add_sphere("bone", 0.07, center=(0.28, 0.035, sz * 0.07), scale_xyz=(0.8, 0.35, 1.0), n_seg=14, n_rings=7)
    mb.add_box("bone", (0.06, 0.04, 0.06), (0.25, 0.035, 0.0))
    # legs: femur, tibia; one bent
    for sz, bend in ((-1, 0.0), (1, 0.5)):
        hip = np.array([0.32, 0.03, sz * 0.10], np.float32)
        knee = hip + np.array([0.40, 0.0, sz * 0.03 + bend * 0.12], np.float32)
        ank = knee + np.array([0.36 - bend * 0.10, 0.0, -bend * 0.20], np.float32)
        for a, b, r in ((hip, knee, 0.018), (knee, ank, 0.016)):
            mb.add_tube_between("bone", tuple(a), tuple(b), r, r * 0.85, n_seg=10)
            mb.add_sphere("bone", r * 1.6, center=tuple(a), n_seg=10, n_rings=5)
            mb.add_sphere("bone", r * 1.4, center=tuple(b), n_seg=10, n_rings=5)
        # boot over the foot
        foot = ank + np.array([0.06, 0.0, 0.0], np.float32)
        rbox(mb, "leather", (0.26, 0.10, 0.10), 0.035, center=(foot[0] + 0.03, 0.05, foot[2]), rot=rot_y(-0.2 * sz))
        mb.add_cylinder("leather", 0.05, 0.048, 0.14, n_seg=12, axis="x", center=(foot[0] - 0.08, 0.055, foot[2]))
        rbox(mb, "rubber", (0.27, 0.02, 0.105), 0.008, center=(foot[0] + 0.03, 0.01, foot[2]), rot=rot_y(-0.2 * sz))
    # arms: one thrown forward past the skull, one under
    sh = np.array([-0.50, 0.04, -0.16], np.float32)
    el = sh + np.array([-0.18, 0.0, -0.16], np.float32)
    wr = el + np.array([-0.08, 0.0, 0.20], np.float32)
    for a, b, r in ((sh, el, 0.014), (el, wr, 0.011)):
        mb.add_tube_between("bone", tuple(a), tuple(b), r, r * 0.85, n_seg=8)
        mb.add_sphere("bone", r * 1.5, center=tuple(b), n_seg=8, n_rings=4)
    for k in range(4):
        mb.add_tube_between("bone", tuple(wr + np.array([0, 0, -0.02 + k * 0.014])), tuple(wr + np.array([-0.07, 0, -0.03 + k * 0.02])), 0.004, 0.003, n_seg=5)
    # the coat: torn strips of canvas draped over the ribs and the hips, down to the ground either side
    for k in range(6):
        x = -0.36 + k * 0.11
        pts = []
        for i in range(9):
            t = i / 8.0
            zz = -0.24 + 0.48 * t
            yy = 0.012 + 0.085 * math.sin(PI * t) ** 0.7 - 0.012 * abs(k - 2.5) / 2.5
            pts.append((x + 0.02 * math.sin(t * 5 + k), max(yy, 0.004), zz))
        if k == 4:
            pts = pts[:5]
        ribbon(mb, "canvas_faded", pts, [0.10 + 0.02 * math.sin(i * 1.7 + k) for i in range(len(pts))], side=(1.0, 0.0, 0.0), thick=0.003)
    # a drift of grit over a shin and against the ribs
    mb.add_rock_boulder("dirt", (0.22, 0.03, 0.10), 0.0, cx=0.70, cz=0.05, seed=12, n_seg=12, n_rings=5)
    mb.add_rock_boulder("dirt", (0.18, 0.025, 0.08), 0.0, cx=-0.25, cz=0.22, seed=13, n_seg=12, n_rings=5)
    # the prod
    mb.add_tube_between("steel", (-0.72, 0.012, -0.36), (-0.25, 0.012, -0.40), 0.005, 0.005, n_seg=8)
    lathe_along(mb, "wood", [(0.0, 0.0), (0.018, 0.0), (0.02, 0.05), (0.018, 0.13), (0.0, 0.14)], (-0.25, 0.02, -0.40), (1, 0, -0.07), n=10)
    remains_variant(mb, v)   # v1 crushed under a slab, v2 scorched by a strike
    xform_since(mb, {}, np.eye(3, dtype=np.float32) * 0.86)   # a slight man, and bones settle
    ground(mb)
    lo, hi = bounds(mb)
    xform_since(mb, {}, None, (-(lo[0] + hi[0]) / 2, 0.0, -(lo[2] + hi[2]) / 2))
    return mb, [], []


def b_pack(mats, v: int) -> Built:
    """A delver's pack: a canvas rucksack with a flap, side pockets, leather straps and brass buckles, a rolled blanket
    strapped on, a bundle of spare marker stakes; v1 spilled (flap open, a waterskin, a tin cup, a ration tin, a rope
    coil and a notebook across the ground)."""
    mb = MultiMatMeshBuilder("dv_pack", mats)
    import manifold3d as m3d
    from _ruin_props_kit import rbox_solid
    mk = mark(mb)
    # body lying on its back
    body = rbox_solid(0.42, 0.22, 0.56, 0.08, 8)
    mb.add_manifold("canvas", body, offset=(0, 0.11, 0))
    for sx in (-1, 1):
        mb.add_manifold("canvas", rbox_solid(0.08, 0.16, 0.26, 0.04, 6), offset=(sx * 0.24, 0.08, 0.04))
        mb.add_box("leather", (0.012, 0.012, 0.28), (sx * 0.28, 0.12, 0.04))
    # flap: a rounded slab over the top end
    if v == 0:
        mb.add_manifold("canvas", rbox_solid(0.44, 0.03, 0.26, 0.012, 6), offset=(0, 0.215, 0.18))
    else:
        mb.add_manifold("canvas", rbox_solid(0.44, 0.02, 0.28, 0.01, 6), offset=(0, 0.02, 0.44), rot=rot_x(0.15))
    # straps and buckles
    for sx in (-0.12, 0.12):
        mb.add_box("leather", (0.035, 0.008, 0.50), (sx, 0.226 if v == 0 else 0.224, 0.0))
        mb.add_box("brass", (0.045, 0.012, 0.035), (sx, 0.23, -0.02))
    # rolled blanket across the bottom end
    mb.add_cylinder("canvas_faded", 0.07, 0.07, 0.60, n_seg=16, axis="x", center=(0, 0.07, -0.34))
    for sx in (-0.2, 0.2):
        mb.add_torus("leather", 0.072, 0.008, n_maj=16, n_min=5, axis="x", offset=(sx, 0.07, -0.34))
    # bundle of marker stakes with their rags, tied to the side
    for k in range(5):
        z = -0.20 + k * 0.012
        mb.add_tube_between("wood", (-0.32, 0.03 + k * 0.02, z - 0.02), (-0.30, 0.03 + k * 0.022, z + 0.62), 0.011, 0.009, n_seg=6)
    mb.add_sphere("rag_white", 0.03, center=(-0.31, 0.09, 0.40), n_seg=8, n_rings=5)
    mb.add_sphere("rag_red", 0.025, center=(-0.30, 0.10, 0.30), n_seg=8, n_rings=5)
    mb.add_torus("rope", 0.05, 0.006, n_maj=12, n_min=4, axis="z", offset=(-0.31, 0.07, 0.10))
    xform_since(mb, mk, rot_y(-0.5 if v == 0 else -PI / 2 - 0.1), (-0.26 if v == 1 else 0.0, 0, 0))
    if v == 1:
        # the spill: a waterskin, a tin cup, a ration tin, a rope coil, a notebook
        mb.add_sphere("leather", 0.12, center=(0.30, 0.06, 0.18), scale_xyz=(1.3, 0.5, 0.9), n_seg=14, n_rings=7)
        mb.add_cylinder("brass_tarnish", 0.018, 0.016, 0.05, n_seg=10, axis="x", center=(0.45, 0.06, 0.20))
        lathe_along(mb, "steel", [(0.0, 0.0), (0.035, 0.0), (0.04, 0.07), (0.037, 0.07), (0.032, 0.004), (0.0, 0.004)], (0.52, 0.04, -0.12), (0.2, 0.0, 1.0), n=14)
        mb.add_cylinder("rust", 0.045, 0.045, 0.07, n_seg=16, center=(0.36, 0.035, -0.28))
        for k in range(4):
            mb.add_torus("rope", 0.12 - k * 0.006, 0.012, n_maj=18, n_min=6, axis="y", offset=(0.56, 0.012 + k * 0.022, 0.22))
        rbox(mb, "leather", (0.12, 0.02, 0.17), 0.004, center=(0.15, 0.01, -0.30), rot=rot_y(0.4))
        mb.add_box("canvas_faded", (0.11, 0.016, 0.16), (0.155, 0.012, -0.30), rot=rot_y(0.4))
    ground(mb)
    lo, hi = bounds(mb)
    xform_since(mb, {}, None, (-(lo[0] + hi[0]) / 2, 0.0, -(lo[2] + hi[2]) / 2))
    return mb, [], []


def b_shell_casings(mats, v: int) -> Built:
    """The gun pit's spent brass: ejected cases strewn where they fell, a drift of them against a dented ready-ammo box,
    a few of its links, sand in the corners."""
    mb = MultiMatMeshBuilder("anr_shell_casings", mats)
    rng = np.random.default_rng(55)
    # ammo box, dented, lid off beside it
    rbox(mb, "olive_paint", (0.62, 0.20, 0.32), 0.015, center=(-0.40, 0.10, -0.30), rot=rot_y(0.3))
    rbox(mb, "olive_paint", (0.64, 0.03, 0.34), 0.01, center=(-0.40, 0.015, 0.20), rot=rot_y(-0.2))
    for k in range(34):
        if k < 12:
            x, z = -0.05 + rng.uniform(-0.15, 0.25), -0.30 + rng.uniform(-0.25, 0.25)
        else:
            x, z = rng.uniform(-0.85, 0.85), rng.uniform(-0.6, 0.6)
        a = rng.uniform(0, TAU)
        d = (math.cos(a), 0.0, math.sin(a))
        L = 0.38
        cx, cz = x - d[0] * L / 2, z - d[2] * L / 2
        _shell(mb, (cx, 0.054 if k % 5 else 0.056, cz), d, spent=True, L=0.76)
    # a few links
    for k in range(6):
        mb.add_torus("dark_steel", 0.03, 0.006, n_maj=10, n_min=5, axis="y", offset=(0.4 + k * 0.05, 0.006, -0.5 + k * 0.02))
    # a drift of grit against the box
    mb.add_rock_boulder("dirt", (0.35, 0.03, 0.15), 0.0, cx=-0.38, cz=-0.08, seed=3, n_seg=12, n_rings=5)
    ground(mb)
    return mb, [], []


# ==============================================================================
# The registry and the sets
# ==============================================================================
# key: (builder, variants, (w, d, h) from the dress records, anchor)
PIECES: Dict[str, Tuple[Callable, int, object, str]] = {   # dims: (w, d, h), or {variant: (w, d, h)}
    "anr_console_bank": (b_console_bank, 3, (2.4, 0.9, 1.7), "wall"),
    "anr_operator_seat": (b_operator_seat, 2, {0: (0.62, 0.62, 1.0), 1: (1.0, 0.62, 0.62)}, "floor"),
    "anr_plot_table": (b_plot_table, 2, (2.2, 1.4, 0.95), "floor"),
    "anr_shell_rack": (b_shell_rack, 2, (2.0, 0.8, 1.6), "wall"),
    "anr_ammo_hoist": (b_ammo_hoist, 1, (1.1, 0.7, 3.0), "wall"),
    "anr_hazard_placard": (b_hazard_placard, 6, (0.6, 0.04, 0.6), "wall"),
    "anr_cable_tray": (b_cable_tray, 1, (3.0, 0.4, 2.4), "wall"),
    "anr_wasp_cradle": (b_wasp_cradle, 2, (1.4, 0.9, 2.2), "wall"),
    "anr_tool_bench": (b_tool_bench, 1, (2.2, 0.85, 2.1), "wall"),
    "anr_mender_dock": (b_mender_dock, 2, (1.6, 1.1, 2.4), "wall"),
    "anr_parts_bin": (b_parts_bin, 2, (1.2, 0.7, 0.9), "floor"),
    "anr_cable_drum": (b_cable_drum, 1, (1.4, 0.9, 1.45), "floor"),
    "anr_sentry_hopper": (b_sentry_hopper, 1, (1.4, 1.0, 1.3), "floor"),
    "anr_warning_post": (b_warning_post, 4, (0.7, 0.4, 2.4), "floor"),
    "dv_mine_marker": (b_mine_marker, 2, (0.3, 0.3, 1.0), "floor"),
    "dv_remains": (b_remains, 3, (1.9, 0.9, 0.3), "floor"),
    "dv_pack": (b_pack, 2, (1.6, 0.9, 0.5), "floor"),
    "anr_shell_casings": (b_shell_casings, 1, (1.8, 1.4, 0.25), "floor"),
}

PIECES.update(MORE_PIECES)

# Which file each piece is packed in: pieces more than one ruin dresses go in the common file, a site's own in its file.
GLBS: Dict[str, List[str]] = {
    "ruins_common": ["anr_console_bank", "anr_operator_seat", "anr_hazard_placard", "anr_cable_tray", "anr_tool_bench",
                     "anr_mender_dock", "anr_parts_bin", "anr_cable_drum", "anr_warning_post", "dv_mine_marker", "dv_remains",
                     "dv_pack", "dv_brazier", "dv_bedroll"],
    "gun_prow": ["anr_plot_table", "anr_shell_rack", "anr_ammo_hoist", "anr_wasp_cradle", "anr_sentry_hopper", "anr_shell_casings"],
    "stack": ["anr_fan_panel", "anr_pump_set", "anr_valve_manifold"],
    "kennels": ["dv_wreck_cart", "dv_beast_bones"],
    "bowl": ["anr_tracking_desk", "anr_ceiling_fall", "dv_cordon_seal", "dv_cordon_rope", "dv_lectern", "dv_watch_shelter"],
    "nowt": ["anr_air_shower", "anr_gowning_bench", "anr_grow_tank", "anr_cutting_bench", "anr_prism_stand"],
    "tether": ["anr_rocket_rack", "anr_capacitor_bank"],
    "longminute": ["anr_clock_rack", "anr_hand_winch"],
}

# The site views: which pieces dress each ruin (a stage room set, a test's set); the pieces may sit in several files.
SETS: Dict[str, Dict] = {
    "gun_prow": {"site": "gr-gunprow", "title": "The Gun Prow",
                 "keys": ["anr_console_bank", "anr_operator_seat", "anr_plot_table", "anr_shell_rack", "anr_ammo_hoist",
                          "anr_hazard_placard", "anr_cable_tray", "anr_wasp_cradle", "anr_tool_bench", "anr_mender_dock",
                          "anr_parts_bin", "anr_cable_drum", "anr_sentry_hopper", "anr_warning_post", "dv_mine_marker",
                          "dv_remains", "dv_pack", "anr_shell_casings"],
                 "setpieces": {"gp-lane": ["anr_warning_post__v0", "dv_mine_marker__v0", "dv_mine_marker__v1", "dv_remains__v0", "dv_pack__v1"]}},
    "stack": {"site": "gr-stack", "title": "The Sighing Stack",
              "keys": ["anr_fan_panel", "anr_pump_set", "anr_valve_manifold", "anr_console_bank", "anr_cable_tray",
                       "anr_hazard_placard", "anr_tool_bench", "anr_parts_bin", "dv_remains", "dv_pack", "dv_brazier", "dv_bedroll"],
              "setpieces": {"st-sump": ["anr_pump_set__v0", "anr_valve_manifold__v0", "anr_hazard_placard__v4"],
                            "st-camp": ["dv_brazier__v1", "dv_bedroll__v0", "dv_pack__v0", "dv_remains__v0"]}},
    "kennels": {"site": "gr-kennels", "title": "The Kennels",
                "keys": ["dv_wreck_cart", "dv_beast_bones", "anr_mender_dock", "anr_parts_bin", "anr_cable_drum",
                         "anr_cable_tray", "anr_hazard_placard", "anr_warning_post", "dv_remains", "dv_pack"],
                "setpieces": {"kn-raid": ["dv_wreck_cart__v0", "dv_beast_bones__v0", "dv_remains__v0", "dv_remains__v1", "dv_pack__v1"]}},
    "bowl": {"site": "gr-bowl", "title": "The Begging Bowl",
             "keys": ["anr_tracking_desk", "anr_ceiling_fall", "anr_console_bank", "anr_operator_seat", "anr_hazard_placard",
                      "dv_cordon_seal", "dv_cordon_rope", "dv_lectern", "dv_watch_shelter", "dv_brazier", "dv_bedroll", "dv_pack"],
             "setpieces": {"bw-cordon": ["dv_cordon_seal__v0", "dv_cordon_rope__v0", "dv_lectern__v0", "dv_watch_shelter__v0", "dv_brazier__v0", "dv_bedroll__v0"],
                           "bw-track": ["anr_tracking_desk__v0", "anr_operator_seat__v0", "anr_ceiling_fall__v0"]}},
    "nowt": {"site": "gr-nowt", "title": "Nowt",
             "keys": ["anr_air_shower", "anr_gowning_bench", "anr_grow_tank", "anr_cutting_bench", "anr_prism_stand",
                      "anr_hazard_placard", "anr_parts_bin", "anr_tool_bench", "dv_remains", "dv_pack"],
             "setpieces": {"nw-clean": ["anr_air_shower__v0", "anr_gowning_bench__v0"],
                           "nw-beam": ["anr_prism_stand__v0", "anr_hazard_placard__v3", "dv_remains__v2"]}},
    "tether": {"site": "xp-tether", "title": "The Tethered Storm",
               "keys": ["anr_rocket_rack", "anr_capacitor_bank", "anr_console_bank", "anr_cable_tray", "anr_cable_drum",
                        "anr_hazard_placard", "dv_remains", "dv_pack", "dv_brazier"],
               "setpieces": {"ts-vault": ["anr_capacitor_bank__v1", "anr_hazard_placard__v1", "dv_remains__v2"]}},
    "longminute": {"site": "xp-longminute", "title": "The Long Minute",
                   "keys": ["anr_clock_rack", "anr_hand_winch", "anr_console_bank", "anr_operator_seat", "dv_cordon_seal",
                            "dv_cordon_rope", "dv_lectern", "dv_brazier", "dv_bedroll", "dv_remains"],
                   "setpieces": {"lm-wheel": ["anr_hand_winch__v0", "dv_cordon_seal__v0", "dv_lectern__v0"]}},
}
assert sorted(k for ks in GLBS.values() for k in ks) == sorted(PIECES), "every piece is packed in exactly one file"


def glb_of(key: str) -> str:
    return next(g for g, ks in GLBS.items() if key in ks)


SLACK = 1.06


def build_root(mats, key: str, v: int) -> Tuple[SceneNodeSpec, Dict]:
    fn, _nv, dims, anchor = PIECES[key]
    w, d, h = dims[v] if isinstance(dims, dict) else dims
    mb, kids, lights = fn(mats, v)
    name = f"{key}__v{v}"
    mb.name = name
    lo, hi = bounds(mb)
    for k in kids:
        if k.visual is not None:
            klo, khi = bounds(k.visual)
            t = np.asarray(k.translation, np.float32)
            lo, hi = np.minimum(lo, klo + t), np.maximum(hi, khi + t)
    assert float(lo[1]) >= -2e-3, f"{name}: min_y={lo[1]:.4f} (geometry under the floor)"
    if abs(float(lo[1])) > 1e-5:
        xform_since(mb, {}, None, (0.0, -float(lo[1]), 0.0))
        hi = hi - np.array([0, lo[1], 0], np.float32)
        lo = lo - np.array([0, lo[1], 0], np.float32)
    span = hi - lo
    assert span[0] <= w * SLACK + 1e-3 and span[2] <= d * SLACK + 1e-3 and span[1] <= h * SLACK + 1e-3, \
        f"{name}: {span[0]:.2f} x {span[2]:.2f} x {span[1]:.2f} exceeds {w} x {d} x {h}"
    if anchor == "wall":
        assert float(lo[2]) >= -d / 2 - 0.02, f"{name}: geometry behind the wall plane ({lo[2]:.3f} < {-d / 2})"
    cx, cz = float(lo[0] + hi[0]) / 2, float(lo[2] + hi[2]) / 2
    col = SceneNodeSpec(f"{name}-convcolonly", collider=build_convex_box_collider((float(span[0]), float(span[1]), float(span[2])), y0=0.0, cx=cx, cz=cz))
    root = SceneNodeSpec(name, visual=mb, children=list(kids) + [col])
    rec = {"root": name, "key": key, "variant": v, "anchor": anchor, "dims": [w, d, h],
           "bbox": [round(float(c), 3) for c in list(lo) + list(hi)], "lights": lights,
           "articulated": [k.name for k in kids]}
    return root, rec


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--glb", default="all", help="a file of GLBS, or all")
    args = ap.parse_args()
    mats = build_materials()
    mats.update(more_materials())
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    manifest = {"pieces": {}, "sets": {}}
    if MANIFEST.is_file():
        manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    names = list(GLBS) if args.glb == "all" else [args.glb]
    for gname in names:
        roots, recs = [], []
        for key in GLBS[gname]:
            for v in range(PIECES[key][1]):
                r, rec = build_root(mats, key, v)
                roots.append(r)
                recs.append(rec)
        out = OUT_DIR / f"{gname}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(out, gname, roots, mats, "build_ancient_ruins_props.py")
        assert_glb_100pct_pbr(out)
        for rec, (rname, rt, lo, hi) in zip(recs, stats):
            rec["tris"] = int(rt)
            rec["glb"] = f"res://data/props/ruins/{gname}.glb"
            manifest["pieces"][rec["root"]] = rec
            print(f"  {rname:<30} {rt:6d} tris  {hi[0]-lo[0]:.2f} x {hi[2]-lo[2]:.2f} x {hi[1]-lo[1]:.2f} m")
        print(f"[OK] {out.relative_to(REPO_ROOT)}: {len(roots)} roots, {tris} tris, {nbytes / 1048576.0:.2f} MB")
    manifest["sets"] = {}
    for sname, sdef in SETS.items():
        roots = [f"{k}__v{v}" for k in sdef["keys"] for v in range(PIECES[k][1])]
        glbs = sorted({f"res://data/props/ruins/{glb_of(k)}.glb" for k in sdef["keys"]})
        for sp in sdef.get("setpieces", {}).values():
            assert all(r in roots for r in sp), f"{sname}: a setpiece names a root outside the set"
        manifest["sets"][sname] = {"site": sdef["site"], "title": sdef["title"], "glbs": glbs, "roots": roots,
                                   "setpieces": sdef.get("setpieces", {})}
    with open(MANIFEST, "w", encoding="utf-8", newline="\n") as f:
        json.dump(manifest, f, indent=1, sort_keys=True)
        f.write("\n")


if __name__ == "__main__":
    main()
