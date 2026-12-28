#!/usr/bin/env python3
"""
godot/tools/build_yuni_city_props.py -- Godot-native PBR props for the Yuni city rebuild (openworld/PLAN-YUNI-CITY.md
sections 6, 7 and 8): the street dressing with its electric streetlights, the vehicle yard (its gear, the Yuni refit
dress for refurbished Ancient vehicles, five crude vehicles of new construction), and the tame Stalkers' retrofit
(collars, cell packs, the charging cradle, the patrol posts, the handler's wand).

Writes:
  godot/data/props/yuni/<glb>.glb        street, yard, vehicles, stalkers (one root per (key, variant): `<key>__v<n>`, each
                                         with a `-convcolonly` box; wheels are named children `Wheel_*` that turn)
  godot/data/props/yuni/yuni_props.json  the manifest: root, key, variant, glb, bbox, lights, articulated, sets
The loader is `krator/yuni/yuni_props.gd`. Every root rests at min_y = 0; every material is 3-map PBR.
No lettering: Yuni plates carry colours and bars only, the streetlights' lamp heads glow (their OmniLight3D records sit in
the manifest, so a street can switch them with the Vault's flicker: krator/yuni/ystreetlights.gd).

Run: python3 godot/tools/build_yuni_city_props.py [--glb street]
"""
from __future__ import annotations

import argparse
import json
import math
import os
import sys
from pathlib import Path
from typing import Callable, Dict, List, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
import numpy as np  # noqa: E402

TOOLS_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS_DIR))
from _trailside_pbr import (  # noqa: E402
    REPO_ROOT, MultiMatMeshBuilder, PBRMatSpec, SceneNodeSpec, assert_glb_100pct_pbr, build_convex_box_collider,
    export_pbr_setpieces_glb, rot_x, rot_y, rot_z,
)
from _ruin_props_kit import bounds, xform_since  # noqa: E402

OUT_DIR = REPO_ROOT / "godot" / "data" / "props" / "yuni"
MANIFEST = OUT_DIR / "yuni_props.json"
PI = math.pi
Vec3 = Tuple[float, float, float]


def L(name, lib_id, tint, keep=0.45, rough=0.0, metal=0.0, tile=0.6, **kw) -> PBRMatSpec:
    return PBRMatSpec(name, lib_id, tint=tint, keep=keep, rough_bias=rough, metallic=metal, tile_m=tile, out_res=512, **kw)


def build_materials() -> Dict[str, PBRMatSpec]:
    specs = [
        L("y_awhite", "metal.ancient.white", (0.86, 0.86, 0.83), keep=0.7, metal=0.2, tile=1.0),
        L("y_ametal", "metal.ancient", (0.55, 0.56, 0.56), keep=0.6, metal=0.6, tile=1.0),
        L("y_painted", "metal.painted.chipped", (0.30, 0.42, 0.40), keep=0.35, metal=0.2, tile=1.2),
        L("y_paint_red", "metal.painted.chipped", (0.62, 0.20, 0.12), keep=0.35, metal=0.2, tile=1.2),
        L("y_paint_ochre", "metal.painted.chipped", (0.72, 0.52, 0.20), keep=0.35, metal=0.2, tile=1.2),
        L("y_steel", "metal.steel.brushed", (0.52, 0.54, 0.56), keep=0.3, metal=0.9, tile=0.6),
        L("y_dsteel", "metal.titanium", (0.20, 0.21, 0.23), keep=0.55, metal=0.8, tile=0.7),
        L("y_iron", "metal.iron", (0.24, 0.23, 0.22), keep=0.6, metal=0.7, tile=0.6),
        L("y_rust", "metal.rust.plate", (0.42, 0.26, 0.17), keep=0.75, metal=0.45, tile=0.9),
        L("y_corrugated", "metal.corrugated.rusty", (0.60, 0.52, 0.44), keep=0.7, metal=0.4, tile=1.2),
        L("y_tin", "metal.tin.patchwork", (0.62, 0.62, 0.60), keep=0.6, metal=0.5, tile=1.0),
        L("y_brass", "metal.brass.burnished", (0.74, 0.56, 0.28), keep=0.18, metal=0.92, tile=0.8),
        L("y_copper", "metal.copper.weathered.streaked", (0.62, 0.38, 0.24), keep=0.65, metal=0.85, tile=0.4),
        L("y_hazard", "cyber.stripe.hazard", (1.0, 1.0, 1.0), keep=1.0, metal=0.05, tile=0.55),
        L("y_rubber", "rubber.tyre", (0.07, 0.07, 0.075), keep=0.35, tile=0.5),
        L("y_cable", "cyber.cable.bundle", (0.10, 0.10, 0.11), keep=0.85, tile=0.25),
        L("y_plastic", "plastic.moulded", (0.12, 0.12, 0.13), keep=0.35, tile=0.5),
        L("y_ceramic", "cyber.ceramic.surgical", (0.86, 0.86, 0.83), keep=0.75, tile=0.9),
        L("y_glass", "glass.clear", (0.20, 0.26, 0.28), keep=0.15, rough=-0.3, metal=0.1, tile=0.5),
        L("y_glow", "glass.moonglass", (1.0, 0.86, 0.62), keep=0.2, rough=-0.2, tile=0.3, emissive_factor=[1.5, 1.2, 0.7]),
        L("y_glow_red", "glass.moonglass", (1.0, 0.34, 0.24), keep=0.2, rough=-0.2, tile=0.3, emissive_factor=[1.4, 0.35, 0.2]),
        L("y_glow_blue", "glass.moonglass", (0.45, 0.75, 1.0), keep=0.2, rough=-0.2, tile=0.3, emissive_factor=[0.4, 0.9, 1.4]),
        L("y_oak", "wood.timber", (0.48, 0.34, 0.20), keep=0.5, tile=1.0),
        L("y_boards", "wood.old_wooden_floor_02", (0.55, 0.42, 0.28), keep=0.5, tile=1.2),
        L("y_paintwood", "wood.painted", (0.30, 0.48, 0.58), keep=0.5, tile=1.0),
        L("y_canvas", "cloth.canvas", (0.70, 0.62, 0.46), keep=0.4, tile=0.8),
        L("y_stripe", "cloth.canvas.striped", (1.0, 1.0, 1.0), keep=0.8, tile=1.2),
        L("y_leather", "leather.polished", (0.30, 0.18, 0.10), keep=0.4, tile=0.5),
        L("y_rope", "fibre.rope.twist", (0.62, 0.52, 0.36), keep=0.75, tile=0.2),
        L("y_concrete", "concrete.ancient", (0.62, 0.62, 0.60), keep=0.75, tile=1.2),
        L("y_mud", "brick.mud.coursed", (0.70, 0.56, 0.40), keep=0.7, tile=1.6),
        L("y_terracotta", "ceramic.terracotta", (0.72, 0.42, 0.28), keep=0.6, tile=0.8),
        L("y_glaze", "ceramic.glaze", (0.30, 0.55, 0.72), keep=0.5, tile=0.8),
        L("y_tren", "mosaic.trencadis", (0.95, 0.75, 0.55), keep=0.9, tile=0.6),
        L("y_tren_sea", "mosaic.trencadis", (0.40, 0.65, 0.85), keep=0.7, tile=0.6),
        L("y_dirt", "ground.dirt", (0.42, 0.34, 0.26), keep=0.8, tile=0.8),
        L("y_palm", "wood.timber", (0.36, 0.30, 0.20), keep=0.5, tile=0.6),
        L("y_frond", "cloth.canvas", (0.22, 0.40, 0.16), keep=0.3, tile=0.6),
    ]
    return {s.name: s for s in specs}


# ----------------------------------------------------------------------------------------------------------------------
# small geometry helpers on a MultiMatMeshBuilder
# ----------------------------------------------------------------------------------------------------------------------
class G:
    def __init__(self, mats, name="piece"):
        self.mb = MultiMatMeshBuilder(name, mats)
        self.mats = mats
        self.kids: List[SceneNodeSpec] = []
        self.lights: List[Dict] = []

    def box(self, reg, c: Vec3, s: Vec3, ry=0.0, rot=None):
        R = rot if rot is not None else (rot_y(ry) if ry else None)
        self.mb.add_box(reg, s, center=c, rot=R)

    def cyl(self, reg, x, y, z, r, h, r_top=None, n=16, rot=None):
        if rot is None:
            self.mb.add_cylinder(reg, r, r if r_top is None else r_top, h, n_seg=n, center=(x, y + h / 2, z))
        else:
            self.mb.add_cylinder(reg, r, r if r_top is None else r_top, h, n_seg=n, center=(x, y, z), rot=rot)

    def tube(self, reg, a: Vec3, b: Vec3, r, n=10):
        self.mb.add_tube_between(reg, a, b, r, n_seg=n)

    def sph(self, reg, c: Vec3, r, scale=(1, 1, 1), n=14):
        self.mb.add_sphere(reg, r, center=c, n_seg=n, n_rings=max(4, n // 2), scale_xyz=scale)

    def lathe(self, reg, prof, x, y, z, n=16):
        self.mb.add_lathe(reg, prof, n_seg=n, offset=(x, y, z))

    def torus(self, reg, R, r, c: Vec3, rot=None, n=20):
        self.mb.add_torus(reg, R, r, n_maj=n, n_min=8, rot=rot, offset=c)

    def light(self, pos: Vec3, color=(1.0, 0.86, 0.62), energy=1.2, rng=9.0, kind="street"):
        self.lights.append({"pos": [round(v, 3) for v in pos], "color": list(color), "energy": energy, "range": rng, "kind": kind})

    def wheel(self, name, hub: Vec3, r=0.4, w=0.25, spokes=6, axis_x=True, rim="y_dsteel"):
        """A wheel as its own child node (turnable): tyre torus-ish lathe, rim disc, spokes."""
        k = G(self.mats, name)
        R = rot_z(PI / 2) if axis_x else rot_x(PI / 2)
        k.mb.add_cylinder("y_rubber", r, r, w, n_seg=20, center=(0, 0, 0), rot=R)
        k.mb.add_cylinder(rim, r * 0.62, r * 0.62, w + 0.02, n_seg=16, center=(0, 0, 0), rot=R)
        k.mb.add_cylinder("y_iron", r * 0.18, r * 0.18, w + 0.06, n_seg=10, center=(0, 0, 0), rot=R)
        self.kids.append(SceneNodeSpec(name, visual=k.mb, translation=hub))


def plate(g: G, c: Vec3, w, h, face="+z", colours=("y_paint_red", "y_paint_ochre", "y_painted")):
    """A Yuni ownership plate: three painted bars (no letters)."""
    nx, nz = {"+z": (0, 1), "-z": (0, -1), "+x": (1, 0), "-x": (-1, 0)}[face]
    for i, reg in enumerate(colours):
        y = c[1] + h / 2 - (i + 0.5) * h / 3
        g.box(reg, (c[0] + nx * 0.006, y, c[2] + nz * 0.006), (w if nz else 0.012, h / 3 - 0.004, 0.012 if nz else w))


# ======================================================================================================================
# street dressing
# ======================================================================================================================
def streetlight(mats, v):
    """v0 the Ancient lamp standard, refurbished (white alloy pole, curved arm, a new Yuni lamp head on the old fitting);
    v1 a Yuni wrought-iron standard with a glass globe; v2 the Flamboyant twisted pole on a trencadis base."""
    g = G(mats)
    if v == 0:
        g.box("y_concrete", (0, 0.15, 0), (0.6, 0.3, 0.6))
        g.cyl("y_awhite", 0, 0.3, 0, 0.11, 6.4, r_top=0.07, n=14)
        pts = [(0.0, 6.7), (0.3, 7.05), (0.8, 7.2), (1.4, 7.15)]
        for a, b in zip(pts, pts[1:]):
            g.tube("y_awhite", (a[0], a[1], 0), (b[0], b[1], 0), 0.05)
        g.box("y_ametal", (1.55, 7.05, 0), (0.6, 0.14, 0.3))
        g.box("y_glow", (1.55, 6.96, 0), (0.5, 0.04, 0.22))
        g.box("y_brass", (1.2, 7.12, 0), (0.12, 0.12, 0.2))
        g.box("y_painted", (0.0, 1.4, 0.13), (0.22, 0.4, 0.1))
        g.tube("y_cable", (0.0, 1.2, 0.16), (0.0, 0.3, 0.2), 0.018)
        plate(g, (0.0, 2.4, 0.08), 0.18, 0.24)
        g.light((1.55, 6.8, 0.0), energy=1.3, rng=11.0)
    elif v == 1:
        g.lathe("y_iron", [(0.0, 0.0), (0.24, 0.0), (0.2, 0.25), (0.09, 0.45), (0.07, 0.6), (0.0, 0.6)], 0, 0, 0)
        g.cyl("y_iron", 0, 0.6, 0, 0.06, 3.4, r_top=0.045, n=10)
        for k in range(4):
            g.torus("y_iron", 0.07, 0.015, (0, 1.2 + k * 0.7, 0), n=12)
        for s in (-1, 1):
            g.tube("y_iron", (0, 3.6, 0), (s * 0.5, 3.9, 0), 0.025)
            g.tube("y_iron", (s * 0.5, 3.9, 0), (s * 0.55, 3.75, 0), 0.02)
            g.sph("y_glow", (s * 0.55, 3.6, 0), 0.15, n=12)
            g.lathe("y_brass", [(0.0, 0.0), (0.12, 0.0), (0.05, 0.08), (0.0, 0.1)], s * 0.55, 3.72, 0, n=10)
            g.light((s * 0.55, 3.55, 0.0), energy=0.8, rng=7.0)
        g.sph("y_brass", (0, 4.05, 0), 0.08, n=10)
    else:
        g.cyl("y_tren", 0, 0, 0, 0.45, 0.6, r_top=0.35, n=16)
        g.sph("y_tren_sea", (0, 0.6, 0), 0.36, scale=(1, 0.5, 1), n=14)
        for k in range(24):
            a = k * 0.55
            g.box("y_paint_ochre", (math.cos(a) * 0.06, 0.8 + k * 0.17, math.sin(a) * 0.06), (0.07, 0.19, 0.07), ry=-a)
        g.cyl("y_painted", 0, 0.7, 0, 0.06, 4.2, n=10)
        g.tube("y_painted", (0, 4.9, 0), (0.6, 5.3, 0), 0.04)
        g.tube("y_painted", (0.6, 5.3, 0), (0.9, 5.1, 0), 0.035)
        g.lathe("y_tren", [(0.0, 0.0), (0.28, 0.0), (0.2, 0.18), (0.0, 0.3)], 0.95, 4.92, 0, n=14)
        g.sph("y_glow", (0.95, 4.86, 0), 0.17, scale=(1, 0.8, 1), n=12)
        g.light((0.95, 4.75, 0.0), energy=1.0, rng=9.0)
    return g


def cable_pole(mats, v):
    g = G(mats)
    g.cyl("y_oak", 0, 0, 0, 0.13, 7.5, r_top=0.1, n=10)
    g.box("y_oak", (0, 6.9, 0), (1.6, 0.12, 0.12))
    for x in (-0.65, -0.2, 0.2, 0.65):
        g.cyl("y_ceramic", x, 6.96, 0, 0.04, 0.14, r_top=0.03, n=8)
        g.tube("y_cable", (x, 7.1, -0.4), (x, 7.08, 0.4), 0.01, n=6)
    g.tube("y_iron", (0, 6.0, 0), (0.7, 6.88, 0), 0.02)
    g.tube("y_iron", (0, 6.0, 0), (-0.7, 6.88, 0), 0.02)
    if v == 1:
        g.box("y_painted", (0, 3.0, 0.15), (0.4, 0.5, 0.18))
        g.tube("y_cable", (0, 3.25, 0.15), (0, 6.9, 0.05), 0.02)
    return g


def junction_box(mats, v):
    g = G(mats)
    g.box("y_concrete", (0, 0.1, 0), (0.9, 0.2, 0.5))
    g.box("y_painted" if v == 0 else "y_ametal", (0, 0.8, 0), (0.8, 1.2, 0.4))
    g.box("y_dsteel", (0, 1.43, 0), (0.86, 0.06, 0.46))
    g.box("y_hazard", (0, 0.35, 0.205), (0.8, 0.12, 0.01))
    g.box("y_brass", (0.3, 0.9, 0.21), (0.04, 0.1, 0.02))
    plate(g, (-0.2, 1.1, 0.2), 0.2, 0.18)
    g.tube("y_cable", (0.0, 0.2, -0.15), (0.0, 0.0, -0.35), 0.03)
    return g


def tile_bench(mats, v):
    g = G(mats)
    n = 10
    for k in range(n):
        t0, t1 = k / n, (k + 1) / n
        xa, xb = -1.2 + 2.4 * t0, -1.2 + 2.4 * t1
        za, zb = 0.25 * math.sin(t0 * PI * 2), 0.25 * math.sin(t1 * PI * 2)
        ry = math.atan2(-(zb - za), xb - xa)
        reg = "y_tren" if (k + v) % 2 else "y_tren_sea"
        g.box(reg, ((xa + xb) / 2, 0.22, (za + zb) / 2), (math.hypot(xb - xa, zb - za) + 0.03, 0.44, 0.45), ry=ry)
        g.box(reg, ((xa + xb) / 2, 0.62, (za + zb) / 2 - 0.25), (math.hypot(xb - xa, zb - za) + 0.03, 0.45, 0.12), ry=ry)
    return g


def water_jar(mats, v):
    g = G(mats)
    g.box("y_oak", (0, 0.2, 0), (0.7, 0.4, 0.7))
    g.lathe("y_terracotta", [(0.0, 0.0), (0.2, 0.0), (0.36, 0.25), (0.4, 0.55), (0.28, 0.9), (0.18, 1.0), (0.2, 1.06),
                              (0.0, 1.06)], 0, 0.4, 0, n=18)
    g.cyl("y_oak", 0, 1.46, 0, 0.22, 0.04, n=14)
    g.tube("y_brass", (0.2, 1.3, 0), (0.45, 1.0, 0.1), 0.015)
    g.cyl("y_brass", 0.45, 0.94, 0.1, 0.06, 0.08, n=10)
    return g


def market_stall(mats, v):
    g = G(mats)
    g.box("y_boards", (0, 0.85, 0), (2.4, 0.08, 1.0))
    for x in (-1.1, 1.1):
        for z in (-0.45, 0.45):
            g.box("y_oak", (x, 0.42, z), (0.08, 0.84, 0.08))
        g.box("y_oak", (x, 1.25, -0.6), (0.08, 2.5, 0.08))
        g.box("y_oak", (x, 1.0, 0.7), (0.08, 2.0, 0.08))
    g.mb.add_box("y_stripe", (2.6, 0.03, 1.5), center=(0, 2.25, 0.05), rot=rot_x(-0.32))
    for k in range(5):
        g.lathe("y_terracotta", [(0.0, 0.0), (0.12, 0.0), (0.14, 0.12), (0.08, 0.24), (0.0, 0.24)], -0.9 + k * 0.45, 0.89, 0.1, n=12)
    g.box("y_canvas", (0.4, 0.95, -0.2), (0.7, 0.12, 0.4))
    return g


def palm_planter(mats, v):
    g = G(mats)
    g.cyl("y_tren" if v == 0 else "y_tren_sea", 0, 0, 0, 0.75, 0.7, r_top=0.9, n=18)
    g.sph("y_dirt", (0, 0.7, 0), 0.85, scale=(1, 0.12, 1), n=14)
    h = 4.4 + v * 0.8
    prev = (0.0, 0.7, 0.0)
    for k in range(8):
        t = (k + 1) / 8
        cur = (0.25 * math.sin(t * 1.4), 0.7 + h * t, 0.0)
        g.tube("y_palm", prev, cur, 0.16 - 0.06 * t, n=10)
        prev = cur
    top = prev
    for k in range(9):
        a = k / 9 * 2 * PI
        tip = (top[0] + math.cos(a) * 1.8, top[1] - 0.6, top[2] + math.sin(a) * 1.8)
        mid = (top[0] + math.cos(a) * 0.9, top[1] + 0.25, top[2] + math.sin(a) * 0.9)
        g.tube("y_palm", top, mid, 0.03, n=6)
        g.tube("y_palm", mid, tip, 0.02, n=6)
        for s, (pa, pb) in enumerate(((top, mid), (mid, tip))):
            cx, cy, cz = (pa[0] + pb[0]) / 2, (pa[1] + pb[1]) / 2, (pa[2] + pb[2]) / 2
            ln = math.dist(pa, pb)
            pitch = math.atan2(pb[1] - pa[1], math.hypot(pb[0] - pa[0], pb[2] - pa[2]))
            g.box("y_frond", (cx, cy, cz), (ln, 0.02, 0.55 - 0.2 * s), rot=rot_y(-a) @ rot_z(pitch))
    return g


def bollard(mats, v):
    g = G(mats)
    if v == 0:
        g.cyl("y_awhite", 0, 0, 0, 0.12, 0.9, n=14)
        g.box("y_hazard", (0, 0.75, 0), (0.26, 0.08, 0.26))
        g.sph("y_awhite", (0, 0.9, 0), 0.12, scale=(1, 0.4, 1), n=12)
    else:
        g.lathe("y_iron", [(0.0, 0.0), (0.16, 0.0), (0.12, 0.3), (0.1, 0.7), (0.14, 0.85), (0.0, 0.95)], 0, 0, 0, n=14)
    return g


def handcart(mats, v):
    g = G(mats)
    g.box("y_boards", (0, 0.65, 0), (1.4, 0.06, 0.9))
    for z in (-0.45, 0.45):
        g.box("y_boards", (0, 0.85, z), (1.4, 0.35, 0.04))
    g.box("y_boards", (-0.7, 0.85, 0), (0.04, 0.35, 0.9))
    for s in (-1, 1):
        g.tube("y_oak", (0.7, 0.66, s * 0.35), (1.6, 0.9, s * 0.35), 0.025)
    g.box("y_oak", (-0.5, 0.35, 0), (0.06, 0.6, 0.06))
    g.wheel("Wheel_L", (0.15, 0.45, -0.52), r=0.45, w=0.06, axis_x=False, rim="y_oak")
    g.wheel("Wheel_R", (0.15, 0.45, 0.52), r=0.45, w=0.06, axis_x=False, rim="y_oak")
    if v == 1:
        for k in range(3):
            g.cyl("y_rust", -0.35 + k * 0.4, 0.68, 0, 0.17, 0.5, n=12)
    return g


def notice_post(mats, v):
    g = G(mats)
    g.cyl("y_oak", 0, 0, 0, 0.09, 2.4, n=10)
    g.box("y_boards", (0, 1.7, 0.07), (0.9, 0.7, 0.04))
    for k in range(5):
        g.box("y_canvas", (-0.3 + (k % 3) * 0.3, 1.85 - (k // 3) * 0.3, 0.1), (0.22, 0.26, 0.005))
    g.lathe("y_tin", [(0.0, 0.0), (0.55, 0.0), (0.0, 0.25)], 0, 2.1, 0.05, n=4)
    return g


# ======================================================================================================================
# the vehicle yard
# ======================================================================================================================
def lift_ramp(mats, v):
    g = G(mats)
    g.box("y_concrete", (0, 0.05, 0), (4.4, 0.1, 2.6))
    for x in (-1.9, 1.9):
        g.box("y_painted", (x, 1.6, 0), (0.3, 3.2, 0.3))
        g.box("y_dsteel", (x, 0.9, 0.35), (0.12, 0.12, 0.8))
        g.box("y_dsteel", (x, 0.9, -0.35), (0.12, 0.12, 0.8))
    g.box("y_painted", (0, 3.3, 0), (4.1, 0.25, 0.3))
    g.box("y_hazard", (0, 3.3, 0.16), (4.1, 0.2, 0.01))
    g.tube("y_cable", (-1.9, 3.2, 0.1), (1.9, 3.2, 0.1), 0.02)
    g.box("y_painted", (2.3, 0.6, 0), (0.4, 0.8, 0.4))
    return g


def tyre_stack(mats, v):
    g = G(mats)
    n = 4 + v
    for k in range(n):
        g.cyl("y_rubber", 0.03 * (k % 2), k * 0.26, 0.02 * ((k + 1) % 2), 0.42, 0.25, n=18)
        g.cyl("y_dirt", 0.03 * (k % 2), k * 0.26 + 0.251, 0.02 * ((k + 1) % 2), 0.24, 0.002, n=14)
    return g


def fuel_pump(mats, v):
    """A hand-cranked fuel pump on a drum stand."""
    g = G(mats)
    g.box("y_concrete", (0, 0.08, 0), (0.9, 0.16, 0.9))
    g.cyl("y_paint_red", 0, 0.16, 0, 0.22, 1.3, n=14)
    g.lathe("y_paint_red", [(0.0, 0.0), (0.22, 0.0), (0.18, 0.15), (0.0, 0.2)], 0, 1.46, 0, n=14)
    g.sph("y_glass", (0, 1.25, 0.2), 0.09, n=10)
    g.mb.add_cylinder("y_iron", 0.18, 0.18, 0.04, n_seg=14, center=(0.26, 1.0, 0), rot=rot_z(PI / 2))
    g.tube("y_iron", (0.28, 1.0, 0), (0.28, 0.82, 0.15), 0.02)
    g.tube("y_rubber", (0, 1.1, -0.22), (-0.35, 0.6, -0.4), 0.025)
    g.tube("y_rubber", (-0.35, 0.6, -0.4), (-0.3, 0.9, -0.2), 0.025)
    for k in range(2):
        g.cyl("y_rust", -0.6 + k * 0.62, 0.0, -0.75, 0.29, 0.88, n=14)
    return g


def parts_rack(mats, v):
    g = G(mats)
    for x in (-1.2, 1.2):
        g.box("y_dsteel", (x, 1.1, 0), (0.06, 2.2, 0.6))
    for k in range(4):
        y = 0.2 + k * 0.6
        g.box("y_boards", (0, y, 0), (2.4, 0.04, 0.6))
        for j in range(5):
            reg = ("y_rust", "y_ametal", "y_iron", "y_rubber", "y_awhite")[(j + k + v) % 5]
            g.box(reg, (-0.95 + j * 0.47, y + 0.1 + 0.04 * (j % 2), 0.0), (0.32, 0.16 + 0.06 * (j % 3), 0.38))
    return g


def engine_stand(mats, v):
    g = G(mats)
    g.box("y_painted", (0, 0.25, 0), (1.0, 0.08, 0.7))
    for x in (-0.4, 0.4):
        for z in (-0.3, 0.3):
            g.cyl("y_iron", x, 0, z, 0.06, 0.06, n=10)
    g.box("y_painted", (-0.35, 0.65, 0), (0.1, 0.8, 0.1))
    g.box("y_ametal" if v == 0 else "y_rust", (0.1, 0.95, 0), (0.7, 0.5, 0.55))
    for k in range(4):
        g.cyl("y_dsteel", -0.15 + k * 0.17, 1.2, 0, 0.06, 0.12, n=10)
    g.mb.add_cylinder("y_dsteel", 0.18, 0.18, 0.08, n_seg=16, center=(-0.3, 0.95, 0), rot=rot_z(PI / 2))
    g.tube("y_copper", (0.45, 1.1, 0.2), (0.6, 0.8, 0.3), 0.025)
    return g


def wreck_saloon(mats, v):
    """A stripped Ancient saloon's body shell on blocks, waiting its turn on the ramp."""
    g = G(mats)
    for x in (-1.3, 1.3):
        for z in (-0.7, 0.7):
            g.box("y_oak", (x, 0.15, z), (0.3, 0.3, 0.3))
    g.box("y_awhite", (0, 0.65, 0), (4.2, 0.6, 1.7))
    g.sph("y_awhite", (0.1, 0.95, 0), 1.0, scale=(1.6, 0.5, 0.8), n=16)
    g.box("y_glass", (0.9, 1.15, 0), (0.05, 0.35, 1.3), rot=rot_z(0.6))
    g.box("y_rust", (-1.6, 0.98, 0), (0.9, 0.08, 1.5))
    for x in (-1.3, 1.3):
        for z in (-0.86, 0.86):
            g.cyl("y_dsteel", x, 0.4, z, 0.3, 0.05, n=14, rot=rot_x(PI / 2))
    plate(g, (2.11, 0.7, 0.0), 0.3, 0.18, face="+x")
    return g


def refit_dress(mats, v):
    """Yuni refit dress for a refurbished Ancient vehicle: v0 roof rack with jerrycans and a spare, v1 bull bar and
    lamps, v2 the cell pack the Vault charges (bolted where the Ancient battery was)."""
    g = G(mats)
    if v == 0:
        for z in (-0.6, 0.6):
            g.tube("y_iron", (-0.9, 0.0, z), (0.9, 0.0, z), 0.02)
            for x in (-0.9, 0.9):
                g.tube("y_iron", (x, 0.0, z), (x, 0.25, z), 0.02)
        for x in (-0.9, 0.9):
            g.tube("y_iron", (x, 0.25, -0.6), (x, 0.25, 0.6), 0.02)
        for k in range(3):
            g.box("y_paint_ochre", (-0.6 + k * 0.35, 0.18, -0.25), (0.3, 0.34, 0.16))
        g.cyl("y_rubber", 0.45, 0.04, 0.2, 0.36, 0.2, n=16)
        g.box("y_canvas", (0.4, 0.18, -0.3), (0.5, 0.3, 0.45))
    elif v == 1:
        for z in (-0.6, 0.0, 0.6):
            g.tube("y_iron", (0.0, 0.0, z), (0.0, 0.7, z), 0.035)
        g.tube("y_iron", (0.0, 0.7, -0.7), (0.0, 0.7, 0.7), 0.035)
        g.tube("y_iron", (0.0, 0.35, -0.7), (0.0, 0.35, 0.7), 0.035)
        for z in (-0.5, 0.5):
            g.cyl("y_brass", 0.06, 0.78, z, 0.1, 0.1, n=12)
            g.sph("y_glow", (0.12, 0.83, z), 0.07, n=10)
    else:
        g.box("y_dsteel", (0, 0.03, 0), (0.8, 0.06, 0.5))
        for k in range(6):
            g.box("y_ceramic", (-0.3 + (k % 3) * 0.3, 0.2, -0.12 + (k // 3) * 0.24), (0.26, 0.28, 0.2))
        g.tube("y_copper", (-0.35, 0.36, 0.0), (0.35, 0.36, 0.0), 0.015)
        g.tube("y_cable", (0.35, 0.36, 0.0), (0.5, 0.1, 0.2), 0.02)
    return g


def canopy_frame(mats, v):
    g = G(mats)
    for x in (-3.0, 0.0, 3.0):
        for z in (-2.0, 2.0):
            g.box("y_dsteel", (x, 1.8, z), (0.14, 3.6, 0.14))
    for z in (-2.0, 2.0):
        g.box("y_dsteel", (0, 3.65, z), (6.2, 0.14, 0.14))
    g.mb.add_box("y_corrugated", (6.6, 0.04, 4.8), center=(0, 3.85, 0), rot=rot_x(0.06))
    return g


# -- five crude vehicles of new construction ------------------------------------------------------------------------------
def crude_buggy(mats, v):
    g = G(mats)
    # a tube frame, the engine behind, two seats, a roll hoop
    for z in (-0.55, 0.55):
        g.tube("y_painted", (-1.4, 0.5, z), (1.3, 0.5, z), 0.035)
        g.tube("y_painted", (-0.4, 0.5, z), (-0.2, 1.4, z * 0.9), 0.03)
        g.tube("y_painted", (0.7, 0.5, z), (1.3, 0.85, z * 0.7), 0.03)
    for x in (-1.4, -0.4, 0.6, 1.3):
        g.tube("y_painted", (x, 0.5, -0.55), (x, 0.5, 0.55), 0.03)
    g.tube("y_painted", (-0.2, 1.4, -0.5), (-0.2, 1.4, 0.5), 0.03)
    g.box("y_boards", (-0.2, 0.55, 0), (2.0, 0.04, 1.0))
    for z in (-0.25, 0.25):
        g.box("y_leather", (-0.3, 0.75, z), (0.45, 0.12, 0.42))
        g.box("y_leather", (-0.55, 1.0, z), (0.1, 0.5, 0.42))
    g.box("y_ametal", (-1.05, 0.8, 0), (0.6, 0.45, 0.6))
    g.tube("y_rust", (-1.3, 0.9, 0.2), (-1.7, 1.1, 0.3), 0.04)
    g.tube("y_iron", (0.3, 0.6, 0.0), (0.05, 1.0, 0.0), 0.02)
    g.torus("y_rubber", 0.17, 0.02, (0.02, 1.02, 0.0), rot=rot_z(0.9) @ rot_x(PI / 2) if False else rot_z(-0.9), n=16)
    for (x, z) in ((-1.1, -0.75), (-1.1, 0.75), (1.0, -0.72), (1.0, 0.72)):
        g.wheel(f"Wheel_{'R' if x < 0 else 'F'}{'L' if z < 0 else 'R'}", (x, 0.42, z), r=0.42, w=0.28, axis_x=False)
    plate(g, (1.32, 0.75, 0.0), 0.24, 0.15, face="+x")
    return g


def ore_hauler(mats, v):
    g = G(mats)
    # chassis rails, a corrugated cab, a timber bed with ore
    for z in (-0.45, 0.45):
        g.box("y_dsteel", (0, 0.75, z), (5.6, 0.2, 0.14))
    g.box("y_corrugated", (2.0, 1.6, 0), (1.4, 1.5, 2.0))
    g.box("y_glass", (2.72, 1.85, 0), (0.04, 0.6, 1.6))
    g.box("y_iron", (2.85, 0.95, 0), (0.3, 0.6, 1.4))
    g.box("y_boards", (-0.8, 1.0, 0), (3.6, 0.1, 2.1))
    for z in (-1.05, 1.05):
        g.box("y_boards", (-0.8, 1.45, z), (3.6, 0.8, 0.06))
    g.box("y_boards", (-2.6, 1.45, 0), (0.06, 0.8, 2.1))
    for k in range(9):
        g.sph("y_dirt" if k % 2 else "y_rust", (-2.2 + (k % 3) * 0.8, 1.3, -0.6 + (k // 3) * 0.6), 0.35, scale=(1, 0.6, 1), n=8)
    g.tube("y_rust", (1.4, 1.0, 0.85), (1.4, 2.8, 0.85), 0.06)
    for (x, z) in ((2.0, -0.95), (2.0, 0.95), (-1.0, -0.95), (-1.0, 0.95), (-2.0, -0.95), (-2.0, 0.95)):
        g.wheel(f"Wheel_{int((x + 3) * 10)}{'L' if z < 0 else 'R'}", (x, 0.55, z), r=0.55, w=0.34, axis_x=False)
    plate(g, (3.0, 1.35, 0.0), 0.3, 0.2, face="+x")
    return g


def fuel_tanker(mats, v):
    g = G(mats)
    for z in (-0.45, 0.45):
        g.box("y_dsteel", (0, 0.7, z), (5.0, 0.2, 0.14))
    g.box("y_tin", (1.9, 1.5, 0), (1.2, 1.4, 1.9))
    g.box("y_glass", (2.52, 1.75, 0), (0.04, 0.5, 1.5))
    g.mb.add_cylinder("y_paint_red", 0.8, 0.8, 3.4, n_seg=20, center=(-0.6, 1.65, 0), rot=rot_z(PI / 2))
    for x in (-2.25, 1.05):
        g.mb.add_cylinder("y_dsteel", 0.82, 0.82, 0.08, n_seg=20, center=(x, 1.65, 0), rot=rot_z(PI / 2))
    g.cyl("y_brass", -0.6, 2.4, 0, 0.18, 0.15, n=12)
    g.box("y_hazard", (-0.6, 1.65, 0.81), (3.0, 0.2, 0.01))
    g.tube("y_rubber", (-2.3, 1.1, 0.5), (-2.5, 0.9, 0.7), 0.05)
    for (x, z) in ((1.8, -0.95), (1.8, 0.95), (-1.5, -0.95), (-1.5, 0.95)):
        g.wheel(f"Wheel_{'F' if x > 0 else 'R'}{'L' if z < 0 else 'R'}", (x, 0.5, z), r=0.5, w=0.3, axis_x=False)
    return g


def cargo_trike(mats, v):
    g = G(mats)
    g.tube("y_painted", (0.9, 0.6, 0), (0.0, 0.55, 0), 0.035)
    g.tube("y_painted", (0.9, 0.6, 0), (1.05, 1.05, 0), 0.03)
    g.tube("y_iron", (1.05, 1.05, -0.3), (1.05, 1.05, 0.3), 0.02)
    g.box("y_leather", (0.25, 0.85, 0), (0.6, 0.12, 0.3))
    g.box("y_ametal", (0.4, 0.55, 0), (0.45, 0.3, 0.3))
    g.box("y_boards", (-0.7, 0.75, 0), (1.2, 0.05, 1.1))
    for z in (-0.55, 0.55):
        g.box("y_boards", (-0.7, 0.95, z), (1.2, 0.4, 0.04))
    g.box("y_boards", (-1.3, 0.95, 0), (0.04, 0.4, 1.1))
    g.box("y_canvas", (-0.6, 0.95, 0), (0.8, 0.3, 0.8))
    g.wheel("Wheel_F", (1.0, 0.36, 0), r=0.36, w=0.12, axis_x=False)
    g.wheel("Wheel_RL", (-0.7, 0.36, -0.62), r=0.36, w=0.14, axis_x=False)
    g.wheel("Wheel_RR", (-0.7, 0.36, 0.62), r=0.36, w=0.14, axis_x=False)
    return g


def crawler_tractor(mats, v):
    g = G(mats)
    for z in (-0.75, 0.75):
        g.box("y_rubber", (0, 0.4, z), (2.6, 0.7, 0.42))
        for k in range(4):
            g.mb.add_cylinder("y_dsteel", 0.25, 0.25, 0.44, n_seg=14, center=(-0.95 + k * 0.63, 0.35, z), rot=rot_x(PI / 2))
    g.box("y_paint_ochre", (0.2, 1.1, 0), (1.8, 0.7, 1.0))
    g.box("y_paint_ochre", (-0.8, 1.6, 0), (0.8, 0.12, 1.1))
    g.box("y_leather", (-0.8, 1.25, 0), (0.45, 0.12, 0.45))
    g.tube("y_rust", (0.9, 1.4, 0.3), (0.9, 2.3, 0.3), 0.06)
    g.box("y_iron", (1.6, 0.4, 0), (0.12, 0.6, 1.9))
    g.tube("y_iron", (1.0, 0.9, -0.5), (1.55, 0.5, -0.8), 0.05)
    g.tube("y_iron", (1.0, 0.9, 0.5), (1.55, 0.5, 0.8), 0.05)
    plate(g, (0.2, 1.1, 0.51), 0.3, 0.2)
    return g


# ======================================================================================================================
# the tame Stalkers' retrofit
# ======================================================================================================================
def sk_collar(mats, v):
    """The control collar the Yuni rivet round a captured Stalker's neck: an iron band, the governor box, a whip antenna,
    cables down to the cell pack. v1 the Vault pair's collar (a red tally lamp: armed)."""
    g = G(mats)
    g.torus("y_iron", 0.22, 0.035, (0, 0.2, 0), n=20)
    for k in range(8):
        a = k / 8 * 2 * PI
        g.sph("y_brass", (math.cos(a) * 0.255, 0.2, math.sin(a) * 0.255), 0.018, n=6)
    g.box("y_painted", (0, 0.24, -0.28), (0.2, 0.16, 0.1))
    g.box("y_brass", (0.05, 0.26, -0.335), (0.04, 0.06, 0.01))
    g.tube("y_steel", (-0.06, 0.32, -0.28), (-0.1, 0.62, -0.3), 0.006, n=6)
    g.tube("y_cable", (0.05, 0.16, -0.3), (0.08, 0.0, -0.38), 0.012)
    g.sph("y_glow_red" if v == 1 else "y_glow_blue", (-0.05, 0.33, -0.28), 0.022, n=8)
    return g


def sk_cell_pack(mats, v):
    g = G(mats)
    g.box("y_dsteel", (0, 0.12, 0), (0.5, 0.24, 0.34))
    for k in range(4):
        g.box("y_ceramic", (-0.18 + k * 0.12, 0.3, 0), (0.1, 0.14, 0.28))
    g.tube("y_copper", (-0.2, 0.38, 0.0), (0.2, 0.38, 0.0), 0.01)
    for s in (-1, 1):
        g.tube("y_leather", (s * 0.24, 0.1, -0.17), (s * 0.24, 0.1, 0.17), 0.015)
    plate(g, (0.0, 0.12, 0.172), 0.16, 0.12)
    return g


def sk_cradle(mats, v):
    """The charging cradle a tame Stalker folds into between patrols: an A-frame on a concrete pad, the Vault's feed cable,
    a cell rack, the handler's bench."""
    g = G(mats)
    g.box("y_concrete", (0, 0.1, 0), (3.2, 0.2, 2.4))
    g.box("y_hazard", (0, 0.205, 1.1), (3.0, 0.01, 0.12))
    for x in (-1.3, 1.3):
        g.tube("y_painted", (x, 0.2, -0.9), (x * 0.3, 2.6, 0.0), 0.06)
        g.tube("y_painted", (x, 0.2, 0.9), (x * 0.3, 2.6, 0.0), 0.06)
    g.tube("y_painted", (-0.4, 2.6, 0.0), (0.4, 2.6, 0.0), 0.06)
    g.tube("y_cable", (0.0, 2.55, 0.0), (0.0, 1.3, 0.2), 0.025)
    g.box("y_brass", (0.0, 1.25, 0.2), (0.12, 0.12, 0.12))
    g.box("y_dsteel", (1.6 if v == 0 else -1.6, 0.8, -0.7), (0.5, 1.2, 0.6))
    for k in range(3):
        g.box("y_ceramic", (1.6 if v == 0 else -1.6, 0.4 + k * 0.38, -0.39), (0.4, 0.28, 0.04))
    g.sph("y_glow_blue", (1.6 if v == 0 else -1.6, 1.45, -0.7), 0.05, n=8)
    g.tube("y_cable", (1.6 if v == 0 else -1.6, 0.2, -0.7), (0.0, 0.2, -1.2), 0.03)
    g.light((0.0, 2.3, 0.0), color=(0.6, 0.8, 1.0), energy=0.4, rng=4.0, kind="cradle")
    return g


def sk_patrol_post(mats, v):
    """The patrol post a tame Stalker walks to: a striped post with a brass reflector it homes on."""
    g = G(mats)
    g.box("y_concrete", (0, 0.1, 0), (0.6, 0.2, 0.6))
    g.cyl("y_awhite", 0, 0.2, 0, 0.07, 1.8, n=12)
    for k in range(4):
        g.cyl("y_paint_red" if k % 2 else "y_awhite", 0, 0.4 + k * 0.35, 0, 0.075, 0.18, n=12)
    g.lathe("y_brass", [(0.0, 0.0), (0.14, 0.04), (0.18, 0.14), (0.0, 0.16)], 0, 2.0, 0, n=14)
    g.sph("y_glow_blue" if v == 0 else "y_glow_red", (0, 2.08, 0), 0.06, n=8)
    return g


def sk_wand(mats, v):
    """The handler's wand: a brass rod, a grip, the transmitter bulb."""
    g = G(mats)
    g.cyl("y_leather", 0, 0, 0, 0.018, 0.14, n=10)
    g.cyl("y_brass", 0, 0.14, 0, 0.01, 0.42, r_top=0.008, n=8)
    g.sph("y_glow_blue", (0, 0.58, 0), 0.025, n=8)
    g.torus("y_brass", 0.022, 0.004, (0, 0.14, 0), n=10)
    return g


# ======================================================================================================================
PIECES: Dict[str, Tuple[Callable, int]] = {
    "st_streetlight": (streetlight, 3), "st_cable_pole": (cable_pole, 2), "st_junction_box": (junction_box, 2),
    "st_tile_bench": (tile_bench, 2), "st_water_jar": (water_jar, 1), "st_market_stall": (market_stall, 1),
    "st_palm_planter": (palm_planter, 2), "st_bollard": (bollard, 2), "st_handcart": (handcart, 2),
    "st_notice_post": (notice_post, 1),
    "vy_lift_ramp": (lift_ramp, 1), "vy_tyre_stack": (tyre_stack, 2), "vy_fuel_pump": (fuel_pump, 1),
    "vy_parts_rack": (parts_rack, 2), "vy_engine_stand": (engine_stand, 2), "vy_wreck_saloon": (wreck_saloon, 1),
    "vy_refit": (refit_dress, 3), "vy_canopy_frame": (canopy_frame, 1),
    "vc_buggy": (crude_buggy, 1), "vc_ore_hauler": (ore_hauler, 1), "vc_fuel_tanker": (fuel_tanker, 1),
    "vc_cargo_trike": (cargo_trike, 1), "vc_crawler": (crawler_tractor, 1),
    "sk_collar": (sk_collar, 2), "sk_cell_pack": (sk_cell_pack, 1), "sk_cradle": (sk_cradle, 2),
    "sk_patrol_post": (sk_patrol_post, 2), "sk_wand": (sk_wand, 1),
}
GLBS = {
    "yuni_street": [k for k in PIECES if k.startswith("st_")],
    "yuni_yard": [k for k in PIECES if k.startswith("vy_")],
    "yuni_vehicles": [k for k in PIECES if k.startswith("vc_")],
    "yuni_stalkers": [k for k in PIECES if k.startswith("sk_")],
}
SETS = {"street": ["yuni_street"], "vehicle_yard": ["yuni_yard", "yuni_vehicles"], "stalkers": ["yuni_stalkers"]}


def build_root(mats, key: str, v: int):
    fn, _n = PIECES[key]
    g = fn(mats, v)
    name = f"{key}__v{v}"
    g.mb.name = name
    lo, hi = bounds(g.mb)
    for k in g.kids:
        klo, khi = bounds(k.visual)
        t = np.asarray(k.translation, np.float32)
        lo, hi = np.minimum(lo, klo + t), np.maximum(hi, khi + t)
    assert float(lo[1]) >= -0.15, f"{name}: min_y={lo[1]:.4f} far under the floor"
    if abs(float(lo[1])) > 1e-5:
        dy = -float(lo[1])
        xform_since(g.mb, {}, None, (0.0, dy, 0.0))
        for k in g.kids:
            k.translation = (k.translation[0], k.translation[1] + dy, k.translation[2])
        for L_ in g.lights:
            L_["pos"][1] = round(L_["pos"][1] + dy, 3)
        hi = hi + np.array([0, dy, 0], np.float32)
        lo = lo + np.array([0, dy, 0], np.float32)
    span = hi - lo
    cx, cz = float(lo[0] + hi[0]) / 2, float(lo[2] + hi[2]) / 2
    col = SceneNodeSpec(f"{name}-convcolonly", collider=build_convex_box_collider((float(span[0]), float(span[1]), float(span[2])), y0=0.0, cx=cx, cz=cz))
    root = SceneNodeSpec(name, visual=g.mb, children=list(g.kids) + [col])
    rec = {"root": name, "key": key, "variant": v, "bbox": [round(float(c), 3) for c in list(lo) + list(hi)],
           "lights": g.lights, "articulated": [k.name for k in g.kids]}
    return root, rec


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--glb", default="all")
    args = ap.parse_args()
    mats = build_materials()
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    manifest = {"format": "krator-yuni-props", "pieces": {}, "sets": {}}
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
        tris, nbytes, stats = export_pbr_setpieces_glb(out, gname, roots, mats, "build_yuni_city_props.py")
        assert_glb_100pct_pbr(out)
        for rec, (rname, rt, lo, hi) in zip(recs, stats):
            rec["tris"] = int(rt)
            rec["glb"] = f"res://data/props/yuni/{gname}.glb"
            manifest["pieces"][rec["root"]] = rec
            print(f"  {rname:<24} {rt:6d} tris  {hi[0]-lo[0]:.2f} x {hi[2]-lo[2]:.2f} x {hi[1]-lo[1]:.2f} m")
        print(f"[OK] {out.relative_to(REPO_ROOT)}: {len(roots)} roots, {tris} tris, {nbytes / 1048576.0:.2f} MB")
    manifest["sets"] = {s: {"glbs": [f"res://data/props/yuni/{g}.glb" for g in gl],
                            "roots": [f"{k}__v{v}" for g in gl for k in GLBS[g] for v in range(PIECES[k][1])]}
                        for s, gl in SETS.items()}
    with open(MANIFEST, "w", encoding="utf-8", newline="\n") as f:
        json.dump(manifest, f, indent=1, sort_keys=True)
        f.write("\n")


if __name__ == "__main__":
    main()
