#!/usr/bin/env python3
"""
godot/tools/build_rift_war_stations.py
Deterministic 1K-PBR builder for the Xanadu stations of `settlements/marches/RIFT-WAR-PROPS-SCOPE.md` section 3.3
(2026-12-07), written on the pattern of `build_xanadu_guild_stations.py`. Output: `godot/data/stations/rift_war/<sid>.glb`.

  1. xw_bronze_field_gun_carriage   a bronze field gun bought in the north (Strongwall's plan: three guns, two on the gorge
                                    wall's gun platform and one over the Qiblai Gate; the Marches' watch forts one each on the
                                    gate tower). The barrel is cast bronze turned on a lathe profile: cascabel and button, breech
                                    dome, base ring, first and second reinforce with their rings, chase, astragal, neck and muzzle
                                    swell, the bore; trunnions with rimbases, two dolphins, the vent, and the Sultanate's
                                    eight-spoked wheel cast in relief on the first reinforce (no lettering). It lies in the
                                    trunnion beds of a cheeked carriage of crimson-lacquered timber under iron capsquares
                                    (Pivot_BarrelElevation, the lay: a small tilt on the trunnions). Two spoked wheels with iron
                                    tyres on naves and an iron axle arm through the axle-tree, transoms, the stool bed and its
                                    elevating quoin, drawn in and out under the breech (Pivot_Recoil, a slide along the
                                    carriage: the gunner knocks it home after each shot), the bracket trail with its iron shoe,
                                    handspike rings and the lunette (Socket_Limber, where `xw_gun_limber`'s pintle takes it),
                                    and the rammer-and-sponge staff hung on its hooks on the near cheek (Pivot_Rammer).

Invariants: every primitive textured from core/materials/library (assert_glb_100pct_pbr), min_y == 0, every station
passes audit_station_16_phases_connected, no lettering of any kind on the pieces.
Usage: python3 godot/tools/build_rift_war_stations.py [sid ...]
"""
from __future__ import annotations

import math
import os
import sys
from pathlib import Path
from typing import Dict, List, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np

TOOLS_DIR = Path(__file__).resolve().parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from _trailside_pbr import (
    TAU,
    MultiMatMeshBuilder,
    PBRMatSpec,
    REPO_ROOT,
    SceneNodeSpec,
    assert_glb_100pct_pbr,
    build_convex_box_collider,
    export_pbr_setpieces_glb,
)
from _station_joint_audit import audit_station_16_phases_connected

STATION_OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "rift_war"
SCRIPT = "build_rift_war_stations.py"


def build_materials() -> Dict[str, PBRMatSpec]:
    M = PBRMatSpec
    return {
        "oak": M("oak", "wood.medieval_wood", tint=(0.58, 0.44, 0.30), keep=0.58, rough_bias=0.06, tile_m=0.75, out_res=1024),
        "timber": M("timber", "wood.timber", tint=(0.66, 0.52, 0.36), keep=0.58, rough_bias=0.08, tile_m=0.85, out_res=1024),
        "lacquer": M("lacquer", "wood.lacquer.crimson", tint=(0.60, 0.16, 0.12), keep=0.55, rough_bias=-0.06, tile_m=0.60, out_res=1024),
        "iron": M("iron", "metal.iron", tint=(0.28, 0.29, 0.31), keep=0.55, rough_bias=0.04, metallic=0.88, tile_m=0.55, out_res=1024),
        "iron_dark": M("iron_dark", "metal.iron.pitted", tint=(0.12, 0.11, 0.11), keep=0.50, rough_bias=0.10, metallic=0.70, tile_m=0.40, out_res=1024),
        "bronze": M("bronze", "metal.bronze.cast", tint=(0.72, 0.52, 0.27), keep=0.42, rough_bias=-0.02, metallic=0.92, tile_m=1.20, out_res=1024),
        "gilt": M("gilt", "metal.gilt.leaf", tint=(0.96, 0.80, 0.40), keep=0.55, rough_bias=-0.10, metallic=0.95, tile_m=0.35, out_res=1024),
        "fleece": M("fleece", "fur.astrakhan", tint=(0.82, 0.76, 0.64), keep=0.55, rough_bias=0.10, tile_m=0.25, out_res=1024),
        "rope": M("rope", "bark.cord.braided", tint=(0.72, 0.61, 0.40), keep=0.58, rough_bias=0.12, tile_m=0.30, out_res=1024),
    }


def _colliders(sid: str, boxes: List[Tuple[Tuple[float, float, float], float, Tuple[float, float]]]) -> List[SceneNodeSpec]:
    """Volumetric box colliders: [((sx, sy, sz), y0, (cx, cz))]."""
    out = []
    for i, (size, y0, (cx, cz)) in enumerate(boxes):
        nm = f"{sid}-convcolonly" if i == 0 else f"{sid}_{i}-convcolonly"
        out.append(SceneNodeSpec(name=nm, collider=build_convex_box_collider(size, y0, cx, cz)))
    return out


def _beam(mb: MultiMatMeshBuilder, mat: str, p0: Tuple[float, float, float], p1: Tuple[float, float, float],
          w: float, h: float) -> None:
    """A squared timber from p0 to p1, w across (nearest world x) and h deep (nearest world up)."""
    a = np.asarray(p0, np.float64)
    b = np.asarray(p1, np.float64)
    d = b - a
    ln = float(np.linalg.norm(d))
    d /= ln
    right = np.cross(np.array([0.0, 1.0, 0.0]), d)
    right /= float(np.linalg.norm(right))
    up = np.cross(d, right)
    rot = np.column_stack([right, up, d]).astype(np.float32)
    mb.add_box(mat, (w, h, ln), tuple(0.5 * (a + b)), rot=rot)


# ==============================================================================
# 1. THE BRONZE FIELD GUN ON ITS CARRIAGE
# ==============================================================================

# The barrel, along +z from the trunnion axis (radius, z). A six-pounder's proportions, 1.95 m over the button.
BARREL_PROFILE = [
    (0.0, -0.800), (0.030, -0.796), (0.045, -0.772), (0.042, -0.748), (0.027, -0.728),          # button
    (0.029, -0.705), (0.058, -0.692), (0.108, -0.668), (0.140, -0.642), (0.155, -0.627),          # neck, breech dome
    (0.155, -0.585), (0.146, -0.577),                                                              # base ring
    (0.145, -0.125), (0.152, -0.118), (0.152, -0.086), (0.137, -0.080),                            # first reinforce, its ring
    (0.134, 0.318), (0.142, 0.324), (0.142, 0.350), (0.124, 0.356),                                # second reinforce, its ring
    (0.105, 0.918), (0.112, 0.924), (0.112, 0.942), (0.098, 0.950),                                # chase, astragal
    (0.095, 0.990), (0.112, 1.040), (0.123, 1.090), (0.124, 1.115), (0.117, 1.132), (0.116, 1.150),  # neck, muzzle swell
    (0.050, 1.150),                                                                                # muzzle face
]
TRUNNION_Y = 1.10          # trunnion axis height over the ground
TRUNNION_Z = 0.10          # forward of the axle, so the breech is a little heavy on the quoin
CHEEK_X = 0.225            # cheek centre line at the trunnions (inner faces at +-0.185, 8 cm thick)
CHEEK_T = 0.08
WHEEL_X = 0.80
WHEEL_R = 0.70             # over the iron tyre; the axle at WHEEL_R


def _barrel_r(z: float) -> float:
    for (r0, z0), (r1, z1) in zip(BARREL_PROFILE, BARREL_PROFILE[1:]):
        if z0 <= z <= z1 and z1 > z0:
            return r0 + (r1 - r0) * (z - z0) / (z1 - z0)
    return 0.0


def _on_barrel(x: float, z: float, lift: float = 0.004) -> Tuple[float, float, float]:
    """A point of the barrel's top skin at (x, z), lifted by `lift` (relief stands proud of the casting)."""
    r = _barrel_r(z)
    return (x, math.sqrt(max(r * r - x * x, 0.0)) + lift, z)


def _wheel(st: MultiMatMeshBuilder, sx: float) -> None:
    """A spoked field wheel at x = sx * WHEEL_X: nave on the axle arm, twelve spokes, six felloes, the iron tyre."""
    cx = sx * WHEEL_X
    cy = WHEEL_R
    st.add_lathe("oak", [(0.0, -0.15), (0.075, -0.15), (0.095, -0.10), (0.112, -0.03), (0.112, 0.03), (0.095, 0.10),
                         (0.075, 0.15), (0.0, 0.15)], n_seg=18, axis="x", offset=(cx, cy, 0.0))          # nave
    for dx in (-0.115, 0.115):
        st.add_torus("iron", 0.088, 0.011, n_maj=18, n_min=5, axis="x", offset=(cx + dx, cy, 0.0))     # nave hoops
    for dx in (-0.035, 0.035):
        st.add_torus("iron", 0.113, 0.009, n_maj=18, n_min=5, axis="x", offset=(cx + dx, cy, 0.0))
    for k in range(12):
        a = k * TAU / 12 + TAU / 24
        ca, sa = math.cos(a), math.sin(a)
        st.add_tube_between("oak", (cx, cy + ca * 0.10, sa * 0.10), (cx, cy + ca * 0.60, sa * 0.60), 0.024, 0.018, n_seg=8)
    st.add_annulus("oak", 0.575, 0.662, -0.042, 0.042, n_seg=36, axis="x", offset=(cx, cy, 0.0))     # felloes
    for k in range(6):                                                                                  # felloe joints
        a = k * TAU / 6
        st.add_box("iron", (0.096, 0.03, 0.006), (cx, cy + math.cos(a) * 0.615, math.sin(a) * 0.615))
    st.add_annulus("iron", 0.662, WHEEL_R, -0.046, 0.046, n_seg=36, axis="x", offset=(cx, cy, 0.0))    # iron tyre
    for k in range(18):                                                                                 # tyre nails
        a = k * TAU / 18 + 0.09
        st.add_cylinder("iron_dark", 0.009, 0.009, 0.006, n_seg=6, axis="x",
                        center=(cx + sx * 0.047, cy + math.cos(a) * 0.681, math.sin(a) * 0.681))
    st.add_cylinder("iron", 0.042, 0.042, 0.03, n_seg=12, axis="x", center=(cx + sx * 0.165, cy, 0.0))  # washer
    st.add_tube_between("iron", (cx + sx * 0.19, cy + 0.07, 0.0), (cx + sx * 0.19, cy - 0.07, 0.0), 0.008, 0.008, n_seg=6)  # linchpin


def build_bronze_field_gun(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xw_bronze_field_gun_carriage"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    ty, tz = TRUNNION_Y, TRUNNION_Z
    bed_top = ty - 0.05                                                                 # trunnion beds, 1.05

    # --- wheels, axle and axle-tree: the load path from the cheeks to the ground
    for sx in (-1, 1):
        _wheel(st, sx)
    st.add_cylinder("iron", 0.048, 0.048, 2.00, n_seg=14, axis="x", center=(0.0, WHEEL_R, 0.0))      # axle arm through both naves
    st.add_box("lacquer", (1.30, 0.15, 0.15), (0.0, WHEEL_R, 0.0))                     # axle-tree, 0.625 .. 0.775
    for sx in (-1, 1):
        st.add_box("iron", (0.05, 0.16, 0.16), (sx * 0.60, WHEEL_R, 0.0))               # axle-tree bands by the naves
        st.add_box("iron", (0.05, 0.16, 0.16), (sx * 0.38, WHEEL_R, 0.0))

    # --- the cheeks: a front block on the axle-tree with the trunnion beds, then the bracket trail sloping to the ground
    cheek_lo = WHEEL_R + 0.075                                                           # on the axle-tree, 0.775
    trail_z0, trail_z1 = -0.40, -2.35
    trail_y0 = 0.5 * (cheek_lo + bed_top)                                               # 0.9125
    trail_y1 = 0.20
    slope = (trail_y0 - trail_y1) / (trail_z0 - trail_z1)
    tail_x = 0.14
    for sx in (-1, 1):
        x0 = sx * CHEEK_X
        st.add_box("lacquer", (CHEEK_T, bed_top - cheek_lo, 0.85), (x0, 0.5 * (bed_top + cheek_lo), 0.025))   # z -0.40 .. 0.45
        _beam(st, "lacquer", (x0, trail_y0 + 0.10 * slope, trail_z0 + 0.10), (sx * tail_x, trail_y1, trail_z1), CHEEK_T, 0.26)
        # rounded nose: a quarter-round bolster at the cheek's front
        st.add_lathe("lacquer", [(0.0, -CHEEK_T * 0.5), (0.14, -CHEEK_T * 0.5), (0.14, CHEEK_T * 0.5), (0.0, CHEEK_T * 0.5)],
                     n_seg=8, axis="x", theta0=math.pi * 0.5, theta1=math.pi, offset=(x0, bed_top - 0.14, 0.45))
        # capsquare over the trunnion: a strap arch, its ends keyed to the cheek's top
        st.add_lathe("iron", [(0.051, -0.042), (0.064, -0.042), (0.064, 0.042), (0.051, 0.042), (0.051, -0.042)],
                     n_seg=12, axis="x", theta0=-math.pi * 0.5, theta1=math.pi * 0.5, offset=(x0, ty, tz))
        for dz in (-1, 1):
            st.add_box("iron", (0.088, 0.010, 0.07), (x0, bed_top + 0.005, tz + dz * 0.093))
            st.add_cylinder("iron_dark", 0.012, 0.012, 0.012, n_seg=8, center=(x0, bed_top + 0.016, tz + dz * 0.105))
        # iron straps along the cheek's top fore and aft of the bed, and the bolts through the cheek
        st.add_box("iron", (0.084, 0.008, 0.24), (x0, bed_top + 0.004, 0.31))
        st.add_box("iron", (0.084, 0.008, 0.30), (x0, bed_top + 0.004, -0.20))
        for z in (0.36, 0.22, -0.02, -0.28):
            for y in (cheek_lo + 0.06, bed_top - 0.06):
                st.add_cylinder("iron_dark", 0.016, 0.016, CHEEK_T + 0.016, n_seg=8, axis="x", center=(x0, y, z))
        # trail plates riveted along the sloping cheek's underside
        _beam(st, "iron", (x0, trail_y0 - 0.131 + 0.10 * slope, trail_z0 + 0.10),
              (sx * tail_x, trail_y1 - 0.131, trail_z1), CHEEK_T + 0.004, 0.008)
    # transoms between the cheeks: the front one over the axle, the stool bed's under the breech
    inner = CHEEK_X - CHEEK_T * 0.5
    st.add_box("lacquer", (2 * inner + 0.02, 0.10, 0.12), (0.0, 0.83, 0.36))
    st.add_box("lacquer", (2 * inner + 0.02, 0.10, 0.12), (0.0, 0.83, -0.08))
    stool_top = 0.79
    st.add_box("lacquer", (2 * inner + 0.02, 0.06, 0.12), (0.0, stool_top - 0.07, -0.56))           # stool transom
    st.add_box("oak", (2 * inner + 0.02, 0.04, 0.66), (0.0, stool_top - 0.02, -0.33))              # stool bed, top 0.79
    for dz in (-0.12, 0.12):                                                                         # quoin guides on the bed
        st.add_box("iron", (0.012, 0.012, 0.50), (dz, stool_top + 0.006, -0.33))
    # the trail: a solid block between the cheeks' ends with its iron shoe, the lunette and the handspike rings
    st.add_box("lacquer", (0.36, 0.24, 0.55), (0.0, 0.16, -2.575))                                   # z -2.30 .. -2.85
    st.add_box("iron", (0.37, 0.04, 0.50), (0.0, 0.02, -2.62))                                       # trail shoe on the ground
    st.add_box("iron", (0.37, 0.20, 0.012), (0.0, 0.14, -2.856))                                     # end plate
    st.add_box("iron", (0.08, 0.028, 0.16), (0.0, 0.16, -2.92))                                      # lunette strap
    st.add_torus("iron", 0.062, 0.016, n_maj=18, n_min=6, axis="y", offset=(0.0, 0.16, -3.04))       # the lunette
    for sx in (-1, 1):
        st.add_torus("iron", 0.045, 0.010, n_maj=14, n_min=5, axis="x", offset=(sx * 0.18, 0.20, -2.50))   # handspike rings
        st.add_box("iron", (0.012, 0.06, 0.03), (sx * 0.186, 0.20, -2.50))
    # elevating handspike stowed across the trail's top, a gun-worm and a vent apron of lead on the front transom
    st.add_tube_between("oak", (-0.26, 0.31, -2.42), (0.26, 0.31, -2.42), 0.025, 0.022, n_seg=8)
    st.add_box("iron", (0.03, 0.03, 0.05), (-0.12, 0.29, -2.42))
    st.add_box("iron", (0.03, 0.03, 0.05), (0.12, 0.29, -2.42))
    # rammer hooks on the near (-x) cheek's outer face
    rx = -0.36
    rz = -1.25
    ryc = trail_y0 + slope * (rz - trail_z0) + 0.07                                     # rammer's axis at the hooks
    cheek_out = -(CHEEK_X - (CHEEK_X - tail_x) * (trail_z0 - rz) / (trail_z0 - trail_z1)) - CHEEK_T * 0.5
    for dz in (-0.045, 0.045):
        hy = ryc - 0.022 - 0.012
        st.add_tube_between("iron", (cheek_out + 0.01, hy, rz + dz), (rx - 0.03, hy, rz + dz), 0.008, 0.008, n_seg=6)
        st.add_tube_between("iron", (rx - 0.03, hy, rz + dz), (rx - 0.03, ryc + 0.02, rz + dz), 0.008, 0.007, n_seg=6)
        st.add_box("iron", (0.012, 0.05, 0.03), (cheek_out - 0.004, hy, rz + dz))

    # --- the barrel (Pivot_BarrelElevation, at the trunnion axis)
    barrel = MultiMatMeshBuilder("Mesh_Barrel", mats)
    barrel.add_lathe("bronze", BARREL_PROFILE, n_seg=32, axis="z")
    barrel.add_lathe("iron_dark", [(0.050, 1.150), (0.046, 1.140), (0.046, 0.62), (0.0, 0.62)], n_seg=24, axis="z")   # the bore
    for sx in (-1, 1):
        barrel.add_cylinder("bronze", 0.050, 0.050, 0.17, n_seg=16, axis="x", center=(sx * 0.185, 0.0, 0.0))   # trunnions
        barrel.add_cylinder("bronze", 0.068, 0.068, 0.045, n_seg=18, axis="x", center=(sx * 0.140, 0.0, 0.0))  # rimbases
        # dolphins: the lifting handles cast over the trunnions
        barrel.add_torus("bronze", 0.070, 0.016, n_maj=12, n_min=6, axis="x", arc0=-math.pi * 0.5, arc1=math.pi * 0.5,
                         offset=(sx * 0.055, 0.128, 0.03))
        barrel.add_sphere("bronze", 0.020, center=(sx * 0.055, 0.130, 0.10), n_seg=10, n_rings=6)
    # the vent and its raised field at the breech
    vz = -0.54
    barrel.add_box("bronze", (0.07, 0.012, 0.06), _on_barrel(0.0, vz, 0.0))
    barrel.add_cylinder("iron_dark", 0.007, 0.007, 0.006, n_seg=8, center=_on_barrel(0.0, vz, 0.0063))
    # the Sultanate's eight-spoked wheel in relief on the first reinforce, conforming to the casting
    wz = -0.34
    ring = [_on_barrel(0.062 * math.sin(t), wz + 0.062 * math.cos(t)) for t in np.linspace(0.0, TAU, 33)]
    barrel.add_polyline_tube("gilt", ring, 0.0065, n_seg=6)
    ring2 = [_on_barrel(0.074 * math.sin(t), wz + 0.074 * math.cos(t)) for t in np.linspace(0.0, TAU, 37)]
    barrel.add_polyline_tube("gilt", ring2, 0.0035, n_seg=5)
    for k in range(8):
        t = k * TAU / 8
        spoke = [_on_barrel(rr * math.sin(t), wz + rr * math.cos(t)) for rr in (0.014, 0.030, 0.046, 0.058)]
        barrel.add_polyline_tube("gilt", spoke, 0.0045, n_seg=5)
        barrel.add_sphere("gilt", 0.0065, center=_on_barrel(0.074 * math.sin(t + TAU / 16), wz + 0.074 * math.cos(t + TAU / 16), 0.002),
                          n_seg=8, n_rings=5)
    barrel.add_sphere("gilt", 0.016, center=_on_barrel(0.0, wz, -0.004), n_seg=12, n_rings=6, scale_xyz=(1.0, 0.55, 1.0))
    # gilt fillets on the base ring and the muzzle lip
    barrel.add_torus("gilt", 0.156, 0.004, n_maj=32, n_min=4, axis="z", offset=(0.0, 0.0, -0.606))
    barrel.add_torus("gilt", 0.125, 0.004, n_maj=32, n_min=4, axis="z", offset=(0.0, 0.0, 1.103))

    # --- the elevating quoin on the stool bed (Pivot_Recoil, sliding fore and aft)
    quoin = MultiMatMeshBuilder("Mesh_Quoin", mats)
    qw, ql = 0.20, 0.30
    qp = np.array([(-qw / 2, 0.0, -ql / 2), (qw / 2, 0.0, -ql / 2), (qw / 2, 0.0, ql / 2), (-qw / 2, 0.0, ql / 2),
                   (-qw / 2, 0.080, -ql / 2), (qw / 2, 0.080, -ql / 2), (qw / 2, 0.030, ql / 2), (-qw / 2, 0.030, ql / 2)], np.float32)
    faces = [(0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1), (3, 2, 6, 7), (0, 3, 7, 4), (1, 5, 6, 2)]
    pos, nrm, uv, idx = [], [], [], []
    for f in faces:
        a, b, c, d = (qp[i] for i in f)
        n = np.cross(b - a, d - a)
        n = n / float(np.linalg.norm(n))
        cen = qp.mean(axis=0)
        if float(np.dot(n, (a + b + c + d) / 4.0 - cen)) < 0.0:
            n = -n
        base = len(pos)
        pos += [a, b, c, d]
        nrm += [n] * 4
        uv += [(0.0, 0.0), (0.4, 0.0), (0.4, 0.4), (0.0, 0.4)]
        idx += [base, base + 1, base + 2, base, base + 2, base + 3]
    quoin.add_raw("oak", np.array(pos, np.float32), np.array(nrm, np.float32), np.array(uv, np.float32),
                  np.array(idx, np.uint32))
    quoin.add_box("iron", (qw + 0.004, 0.012, 0.03), (0.0, 0.074, -ql / 2 + 0.02))                # iron cap on the thick end
    quoin.add_tube_between("oak", (0.0, 0.045, -ql / 2), (0.0, 0.045, -ql / 2 - 0.10), 0.016, 0.016, n_seg=8)   # handle
    quoin.add_sphere("oak", 0.026, center=(0.0, 0.045, -ql / 2 - 0.11), n_seg=10, n_rings=6)

    # --- the rammer-and-sponge staff on its hooks (Pivot_Rammer)
    rammer = MultiMatMeshBuilder("Mesh_RammerStaff", mats)
    dvec = np.array([0.0, 0.20, 1.0])                                                 # shallower than the cheek, clear of the ground
    dvec /= float(np.linalg.norm(dvec))

    def _sp(s: float) -> Tuple[float, float, float]:
        return tuple(float(v) for v in dvec * s)

    rammer.add_tube_between("oak", _sp(-0.92), _sp(0.88), 0.022, 0.022, n_seg=10)       # the staff
    rammer.add_tube_between("oak", _sp(0.86), _sp(1.02), 0.055, 0.055, n_seg=16)        # rammer head
    rammer.add_torus("iron", 0.055, 0.006, n_maj=16, n_min=4, axis="z", rot=None, offset=_sp(0.875))
    rammer.add_tube_between("oak", _sp(-0.94), _sp(-1.00), 0.045, 0.045, n_seg=14)     # sponge head
    rammer.add_tube_between("fleece", _sp(-1.00), _sp(-1.18), 0.058, 0.054, n_seg=16)   # the fleece sponge
    for s in (-0.30, 0.30):
        rammer.add_tube_between("rope", _sp(s - 0.03), _sp(s + 0.03), 0.026, 0.026, n_seg=10)   # grip whippings

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_BarrelElevation", translation=(0.0, ty, tz), visual=barrel),
        SceneNodeSpec(name="Pivot_Recoil", translation=(0.0, stool_top, -0.32), visual=quoin),
        SceneNodeSpec(name="Pivot_Rammer", translation=(rx, ryc, rz), visual=rammer),
        SceneNodeSpec(name="Socket_Limber", translation=(0.0, 0.16, -3.04)),
        SceneNodeSpec(name="Socket_Muzzle", translation=(0.0, ty, tz + 1.15)),
    ] + _colliders(sid, [((1.86, 1.42, 1.50), 0.0, (0.0, 0.0)), ((0.56, 0.50, 1.70), 0.0, (0.0, -1.95)),
                         ((0.34, 0.30, 0.55), 0.95, (0.0, 1.00))])
      + [SceneNodeSpec(name="Op_0", translation=(1.05, 0.0, -0.95)),
         SceneNodeSpec(name="Anchor_Operator_0", translation=(1.05, 0.0, -0.95)),
         SceneNodeSpec(name="Anchor_Player", translation=(1.40, 0.0, -1.10))])
    return sid, root


BUILDERS = [build_bronze_field_gun]


def main() -> None:
    only = set(sys.argv[1:])
    print(f"=== Building Rift war stations: {len(BUILDERS)} hero station(s) (1K PBR) ===")
    STATION_OUT_DIR.mkdir(parents=True, exist_ok=True)
    mats = build_materials()
    for idx, fn in enumerate(BUILDERS, 1):
        sid, root_spec = fn(mats)
        if only and sid not in only:
            continue
        joint_gap, min_clr = audit_station_16_phases_connected(sid, root_spec)
        out_p = STATION_OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(out_p, sid, [root_spec], mats, SCRIPT)
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]} != 0"
        assert_glb_100pct_pbr(out_p)
        print(f"  [Station {idx}/{len(BUILDERS)}] {sid + '.glb':<46} | {tris:6d} tris | "
              f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | joint_gap={joint_gap * 100.0:4.1f} cm | "
              f"sweep_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:7.1f} KB")
    print("[OK] Rift war stations, 100% 1K PBR")


if __name__ == "__main__":
    main()
