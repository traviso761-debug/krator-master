#!/usr/bin/env python3
"""
godot/tools/build_rift_war_carts.py
The Rift war's two draught vehicles (`settlements/marches/RIFT-WAR-PROPS-SCOPE.md` sections 3.5 and 2.3), written to
`godot/data/vehicles/rift_war_carts.glb` and listed in `vehicles-manifest.json` as the collection `rift_war_carts`
(a sibling of `carts-sleds`, whose pack is built from the JS kits by `tools/vehicles_pack.py`; this one is
Godot-native, articulated, and read by `KratorCaravanSpawner` like the frontier and Fellgang trailer packs).

  `xw_gun_limber`   the Sultanate's two-wheeled limber for the bronze field gun. Twelve-spoked oak wheels with steel
                    tyres and gilt hubcaps bearing the eight-spoked wheel, a steel-shod axle-tree, an oak frame, a
                    crimson-lacquered ammunition chest with bronze corners and a hinged lid (`Pivot_ChestLid`) with a
                    felt seat for two gunners (`Socket_Seat_L`, `Socket_Seat_R`), and a pintle hook behind
                    (`Socket_GunPintle`: the field-gun station's trail eye couples there; the gun is a later build).
                    Drawn by a pair: `Slot_Draught_Pole` (default) holds the pole, neck yoke, splinter bar and two
                    swingletrees, with `Socket_DraughtPair_L` / `_R` where each horse's root stands and
                    `HitchSocket_PoleTip`. `Slot_Draught_Shafts` is the single wheel-horse rig (`HitchSocket_Shafts`),
                    which is what `KratorCaravanSpawner`'s one-beast rigs can draw.
  `lzw_war_sledge`  the Lizardmen's war sledge: runners of a great hexapod's ribs shod with cast bronze, five
                    bone stanchions a side (one cap cast wrong: the Lie), a black-lacquered deck, side panels in the
                    Shang leiwen lacquer, a reed-mat floor, and a cradle of two bronze-shod bone arches lashed with
                    rawhide for a relic (`Socket_RelicMount`: the relic rotor station is a later build). The drawbar
                    swings on `Pivot_SledgeDrawbar` and couples at its tip (`HitchSocket`) to the draught hexapod's
                    spreader ring (`HitchSocket_SledgeTrace`, `build_rift_war_fauna_tack.py`). No iron, no cloth,
                    no banner.

Every vehicle rests at min_y = 0. +Z is forward.

    python3 godot/tools/build_rift_war_carts.py
"""
from __future__ import annotations

import json
import math
import sys
from dataclasses import dataclass, field
from pathlib import Path
from typing import Dict, List, Optional, Sequence, Tuple

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _rift_war_glb import (REPO_ROOT, TAU, GlbWriter, LibMat, Part, box, emit_materials, emit_part,  # noqa: E402
                           frame_from, lathe, rot_x, rot_y, rot_z, sweep_tube, torus, write_glb)

OUT_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "rift_war_carts.glb"
MANIFEST = REPO_ROOT / "godot" / "data" / "vehicles" / "vehicles-manifest.json"
COLLECTION = "rift_war_carts"
GEN = "godot/tools/build_rift_war_carts.py"


def mats() -> List[LibMat]:
    return [
        LibMat("RiftCart_Oak", "wood.timber", tint=(0.42, 0.30, 0.19)),
        LibMat("RiftCart_Crimson", "wood.lacquer.crimson", scale=(0.8, 0.8)),
        LibMat("RiftCart_Steel", "metal.steel.hammered", tint=(0.46, 0.47, 0.50), scale=(0.4, 0.4)),
        LibMat("RiftCart_Bronze", "metal.bronze.cast", tint=(0.66, 0.45, 0.22), scale=(0.5, 0.5)),
        LibMat("RiftCart_Gilt", "metal.gold.sheet.beaten", scale=(0.35, 0.35)),
        LibMat("RiftCart_Felt", "cloth.felt", tint=(0.40, 0.17, 0.12)),
        LibMat("RiftCart_Leather", "leather.polished", tint=(0.30, 0.16, 0.09)),
        LibMat("RiftCart_BlackLacquer", "wood.lacquer.black", tint=(0.05, 0.045, 0.04), recolour=True, scale=(0.8, 0.8)),
        LibMat("RiftCart_Oxblood", "wood.lacquer", tint=(0.30, 0.05, 0.04), recolour=True, scale=(0.8, 0.8)),
        LibMat("RiftCart_Bone", "bone.ivory", scale=(0.6, 0.6)),
        LibMat("RiftCart_Rawhide", "leather.buckskin", tint=(0.74, 0.62, 0.44), rough_bias=-0.10),
        LibMat("RiftCart_ReedMat", "reed.mat.woven", tint=(0.62, 0.52, 0.32)),
        LibMat("RiftCart_Leiwen", "patterns/lizardmen/shang-leiwen-lamellar", scale=(0.42, 0.42)),
    ]


@dataclass
class VNode:
    name: str
    t: Tuple[float, float, float] = (0.0, 0.0, 0.0)
    part: Optional[Part] = None
    collider: Optional[Tuple[Tuple[float, float, float], Tuple[float, float, float]]] = None  # (half, centre)
    extras: Dict = field(default_factory=dict)
    children: List["VNode"] = field(default_factory=list)


def add(part: Part, mat: str, geo) -> None:
    P, N, UVm, TRI = geo[:4]
    part.add(mat, P, N, part.mats[mat].uv(UVm[:, 0], UVm[:, 1]), TRI)


def tube(part: Part, mat: str, pts, r, n_seg: int = 10, caps: bool = True, up=(0.0, 1.0, 0.0)) -> None:
    pts = np.asarray(pts, np.float64)
    R = np.asarray(r, np.float64)
    if R.ndim == 0:
        R = np.full(len(pts), float(R))
    add(part, mat, sweep_tube(pts, R, n_seg=n_seg, caps=caps, up_hint=up)[:4])


def bx(part: Part, mat: str, c, half, rot=None) -> None:
    add(part, mat, box(c, half, rot))


def spoked_wheel(part: Part, r: float, width: float, n_spokes: int) -> None:
    """A wheel at the origin turning about X: oak felloe, steel tyre, oak spokes, a bronze nave, a gilt hubcap with the
    eight-spoked wheel raised on it."""
    ring = np.array([[0.0, math.sin(a), math.cos(a)] for a in np.linspace(0, TAU, 49)])
    tube(part, "RiftCart_Steel", ring * (r - 0.013), np.column_stack([np.full(49, 0.013), np.full(49, width * 0.55)]),
         n_seg=8, caps=False, up=(1, 0, 0))
    tube(part, "RiftCart_Oak", ring * (r - 0.055), np.column_stack([np.full(49, 0.035), np.full(49, width * 0.48)]),
         n_seg=8, caps=False, up=(1, 0, 0))
    for k in range(n_spokes):
        a = TAU * (k + 0.5) / n_spokes
        d = np.array([0.0, math.sin(a), math.cos(a)])
        tube(part, "RiftCart_Oak", [d * 0.10, d * (r - 0.08)], [0.024, 0.018], n_seg=7)
    nave = lathe([(0.0, -0.17), (0.05, -0.17), (0.085, -0.12), (0.095, -0.02), (0.095, 0.02), (0.085, 0.12),
                  (0.05, 0.17), (0.0, 0.17)], 18, rot=rot_z(-math.pi / 2))
    add(part, "RiftCart_Bronze", nave)
    for sx in (1.0, -1.0):
        cap_c = np.array([sx * 0.172, 0.0, 0.0])
        fr = rot_z(-sx * math.pi / 2)
        add(part, "RiftCart_Gilt", lathe([(0.0, 0.025), (0.040, 0.020), (0.062, 0.006), (0.066, 0.0)], 20,
                                         center=cap_c, rot=fr))
        add(part, "RiftCart_Gilt", torus(0.052, 0.005, 20, 5, center=cap_c + np.array([sx * 0.018, 0, 0]),
                                         rot=rot_z(math.pi / 2)))
        for k in range(8):
            a = TAU * k / 8
            d = np.array([0.0, math.sin(a), math.cos(a)])
            tube(part, "RiftCart_Gilt", [cap_c + d * 0.012 + np.array([sx * 0.024, 0, 0]),
                                         cap_c + d * 0.050 + np.array([sx * 0.018, 0, 0])], 0.0045, n_seg=5)


# ==============================================================================
# xw_gun_limber
# ==============================================================================

WHEEL_R = 0.62
TRACK = 1.52


def build_limber(M: Dict[str, LibMat]) -> VNode:
    body = Part(M)
    ay = WHEEL_R
    # axle-tree: oak beam, steel-shod arms
    bx(body, "RiftCart_Oak", (0.0, ay + 0.02, 0.0), (0.62, 0.065, 0.075))
    for sx in (1.0, -1.0):
        tube(body, "RiftCart_Steel", [(sx * 0.58, ay, 0.0), (sx * (TRACK / 2 + 0.02), ay, 0.0)], 0.042, n_seg=12)
        tube(body, "RiftCart_Steel", [(sx * (TRACK / 2 + 0.17), ay, 0.0), (sx * (TRACK / 2 + 0.22), ay, 0.0)], 0.020,
             n_seg=8)   # linchpin end
    # frame: two side rails and three cross bars (oak), carried forward to the splinter bar's hounds
    for sx in (0.46, -0.46):
        tube(body, "RiftCart_Oak", [(sx, ay + 0.10, -0.62), (sx, ay + 0.10, 0.0), (sx * 0.80, ay + 0.06, 0.82)],
             np.column_stack([[0.048, 0.050, 0.046], [0.060, 0.062, 0.055]]), n_seg=8)
    for z in (-0.58, 0.32, 0.80):
        bx(body, "RiftCart_Oak", (0.0, ay + 0.10, z), (0.48, 0.045, 0.040))
    # the ammunition chest: oak carcass in crimson lacquer, bronze corner plates, gilt wheel medallion on its front
    cw, ch, cd = 0.62, 0.30, 0.30
    cy = ay + 0.16 + ch
    bx(body, "RiftCart_Crimson", (0.0, cy, -0.10), (cw, ch, cd))
    bx(body, "RiftCart_Oak", (0.0, cy - ch - 0.012, -0.10), (cw + 0.02, 0.014, cd + 0.02))
    for sx in (1.0, -1.0):
        for sz in (1.0, -1.0):
            for sy in (1.0, -1.0):
                bx(body, "RiftCart_Bronze", (sx * (cw - 0.035), cy + sy * (ch - 0.035), -0.10 + sz * (cd - 0.035)),
                   (0.040, 0.040, 0.040))
        # iron-free bronze carrying handles on the chest's ends
        hp = np.array([[sx * (cw + 0.01), cy + 0.02, -0.10 + z] for z in (-0.12, -0.12, 0.12, 0.12)])
        hp[1:3, 0] = sx * (cw + 0.06)
        tube(body, "RiftCart_Bronze", hp, 0.011, n_seg=6)
    med_c = np.array([0.0, cy, -0.10 + cd + 0.006])
    add(body, "RiftCart_Gilt", torus(0.13, 0.010, 28, 6, center=med_c, rot=rot_x(math.pi / 2)))
    add(body, "RiftCart_Gilt", lathe([(0, 0.02), (0.035, 0.015), (0.04, 0.0)], 16, center=med_c, rot=rot_x(math.pi / 2)))
    for k in range(8):
        a = TAU * k / 8
        d = np.array([math.cos(a), math.sin(a), 0.0])
        tube(body, "RiftCart_Gilt", [med_c + d * 0.035, med_c + d * 0.125], 0.008, n_seg=6)
    # footboard before the chest, and the pintle behind (a bronze post with a steel hook)
    bx(body, "RiftCart_Oak", (0.0, ay + 0.08, 0.52), (0.50, 0.02, 0.16), rot_x(-0.25))
    tube(body, "RiftCart_Bronze", [(0.0, ay + 0.10, -0.62), (0.0, ay - 0.05, -0.74)], 0.045, n_seg=10)
    hook = [(0.0, ay - 0.05, -0.74), (0.0, ay - 0.06, -0.84), (0.0, ay + 0.02, -0.88), (0.0, ay + 0.08, -0.84)]
    tube(body, "RiftCart_Steel", hook, 0.020, n_seg=8)

    lid = Part(M)
    # lid in hinge space: hinge at the chest's back top edge
    bx(lid, "RiftCart_Crimson", (0.0, 0.02, cd), (cw + 0.02, 0.022, cd + 0.02))
    bx(lid, "RiftCart_Felt", (0.0, 0.07, cd), (cw - 0.04, 0.030, cd - 0.04))
    for sx in (1.0, -1.0):
        tube(lid, "RiftCart_Bronze", [(sx * 0.45, 0.0, -0.01), (sx * 0.30, 0.0, -0.01)], 0.016, n_seg=8)  # hinges

    wl, wr = Part(M), Part(M)
    spoked_wheel(wl, WHEEL_R, 0.085, 12)
    spoked_wheel(wr, WHEEL_R, 0.085, 12)

    # the pair: a pole to a neck yoke, a splinter bar with two swingletrees
    pole = Part(M)
    sb_z, sb_y = 0.98, ay + 0.06
    bx(pole, "RiftCart_Oak", (0.0, sb_y, sb_z), (0.95, 0.040, 0.045))
    for sx in (0.62, -0.62):
        bx(pole, "RiftCart_Oak", (sx, sb_y, sb_z + 0.10), (0.36, 0.030, 0.030))
        for ex in (sx + 0.34, sx - 0.34):
            tube(pole, "RiftCart_Steel", [(ex, sb_y, sb_z + 0.10), (ex, sb_y, sb_z + 0.17)], 0.010, n_seg=6)
        tube(pole, "RiftCart_Steel", [(sx, sb_y, sb_z + 0.04), (sx, sb_y, sb_z + 0.10)], 0.014, n_seg=6)
    tip_z, tip_y = 3.05, 1.08
    tube(pole, "RiftCart_Oak", [(0.0, ay + 0.10, 0.75), (0.0, 0.96, 1.9), (0.0, tip_y, tip_z)],
         [0.060, 0.050, 0.038], n_seg=10)
    tube(pole, "RiftCart_Steel", [(0.0, tip_y, tip_z - 0.06), (0.0, tip_y, tip_z + 0.05)], 0.044, n_seg=10)
    yoke_z = tip_z - 0.12
    tube(pole, "RiftCart_Oak", [(-0.55, tip_y + 0.02, yoke_z), (0.0, tip_y - 0.02, yoke_z), (0.55, tip_y + 0.02, yoke_z)],
         0.030, n_seg=8)
    for sx in (0.55, -0.55):
        add(pole, "RiftCart_Steel", torus(0.040, 0.008, 14, 5, center=(sx, tip_y + 0.02, yoke_z), rot=rot_z(math.pi / 2)))

    shafts = Part(M)
    for sx in (0.40, -0.40):
        tube(shafts, "RiftCart_Oak", [(sx * 1.15, ay + 0.10, 0.70), (sx, 0.98, 1.8), (sx * 0.98, 1.06, 3.20),
                                      (sx * 0.94, 1.04, 3.42)], [0.048, 0.042, 0.034, 0.028], n_seg=8)
        add(shafts, "RiftCart_Steel", torus(0.045, 0.009, 14, 5, center=(sx, 1.05, 2.55), rot=rot_z(math.pi / 2)))
        add(shafts, "RiftCart_Bronze", lathe([(0, 0.0), (0.034, 0.0), (0.028, 0.06), (0.0, 0.08)], 10,
                                            center=(sx * 0.94, 1.04, 3.42), rot=rot_x(math.pi / 2)))
    bx(shafts, "RiftCart_Oak", (0.0, ay + 0.08, 0.98), (0.48, 0.035, 0.035))

    hub_y = WHEEL_R
    return VNode("xw_gun_limber", part=body, collider=((0.66, 0.42, 0.56), (0.0, ay + 0.34, -0.12)),
                 extras={"culture": "xanadu", "family": "limber", "drive": "drawn", "draught": "pair",
                         "builder": GEN},
                 children=[
                     VNode("Pivot_Wheel_L", t=(TRACK / 2 + 0.10, hub_y, 0.0), part=wl),
                     VNode("Pivot_Wheel_R", t=(-(TRACK / 2 + 0.10), hub_y, 0.0), part=wr),
                     VNode("Pivot_ChestLid", t=(0.0, cy + ch, -0.10 - cd), part=lid, extras={"hinge_axis": "x"}),
                     VNode("Slot_Draught_Pole", part=pole, extras={"slot": "draught", "beasts": 2}, children=[
                         VNode("HitchSocket_PoleTip", t=(0.0, tip_y, tip_z)),
                         VNode("Socket_DraughtPair_L", t=(0.62, 0.0, 2.42), extras={"beast_root": True}),
                         VNode("Socket_DraughtPair_R", t=(-0.62, 0.0, 2.42), extras={"beast_root": True}),
                     ]),
                     VNode("Slot_Draught_Shafts", part=shafts, extras={"slot": "draught", "beasts": 1}, children=[
                         VNode("HitchSocket_Shafts", t=(0.0, 1.05, 2.55)),
                         VNode("Socket_DraughtShafts", t=(0.0, 0.0, 2.42), extras={"beast_root": True}),
                     ]),
                     VNode("Socket_GunPintle", t=(0.0, ay + 0.02, -0.86), extras={"couples": "xw_field_gun trail eye"}),
                     VNode("Socket_Seat_L", t=(0.28, cy + ch + 0.10, -0.10)),
                     VNode("Socket_Seat_R", t=(-0.28, cy + ch + 0.10, -0.10)),
                 ])


# ==============================================================================
# lzw_war_sledge
# ==============================================================================

def build_sledge(M: Dict[str, LibMat]) -> VNode:
    body = Part(M)
    L0, L1 = -1.75, 1.55          # runner z extent (the front curls up past L1)
    half = 0.68
    deck_y = 0.62
    for sx in (half, -half):
        zs = np.linspace(L0, L1, 15)
        pts = [(sx, 0.07, z) for z in zs]
        curl = [(sx, 0.14, L1 + 0.16), (sx, 0.32, L1 + 0.26), (sx, 0.52, L1 + 0.22), (sx, 0.60, L1 + 0.10)]
        rib = np.array(pts + curl)
        n = len(rib)
        tube(body, "RiftCart_Bone", rib, np.column_stack([np.linspace(0.055, 0.040, n), np.linspace(0.070, 0.045, n)]),
             n_seg=10)
        # cast-bronze shoes under each runner, five plates (odd), butted end to end
        for k in range(5):
            za = L0 + 0.02 + k * (L1 - L0 - 0.04) / 5
            zb = za + (L1 - L0 - 0.04) / 5 - 0.012
            bx(body, "RiftCart_Bronze", (sx, 0.012, 0.5 * (za + zb)), (0.050, 0.012, 0.5 * (zb - za)))
        # five stanchions a side; the third's cap is cast wrong (the Lie): smaller and askew
        for k, z in enumerate(np.linspace(L0 + 0.15, L1 - 0.15, 5)):
            tube(body, "RiftCart_Bone", [(sx, 0.10, z), (sx * 0.96, deck_y - 0.02, z)], [0.034, 0.028], n_seg=8)
            lie = (k == 2 and sx > 0)
            r = 0.030 if lie else 0.042
            rot = rot_z(0.35) if lie else None
            add(body, "RiftCart_Bronze", lathe([(0, 0), (r, 0.0), (r * 1.1, 0.03), (r * 0.7, 0.06), (0, 0.07)],
                                               8 if lie else 12, center=(sx * 0.96, deck_y - 0.06, z), rot=rot))
    # three cross bearers (odd) and the deck
    for z in np.linspace(L0 + 0.15, L1 - 0.15, 3):
        tube(body, "RiftCart_Bone", [(-half, deck_y - 0.05, z), (half, deck_y - 0.05, z)], 0.040, n_seg=8)
    bx(body, "RiftCart_BlackLacquer", (0.0, deck_y, -0.10), (half + 0.06, 0.030, 1.62))
    bx(body, "RiftCart_ReedMat", (0.0, deck_y + 0.034, -0.10), (half - 0.02, 0.006, 1.50))
    # side panels in the leiwen lacquer, framed in oxblood, seven bronze studs along each (odd)
    for sx in (1.0, -1.0):
        x = sx * (half + 0.04)
        bx(body, "RiftCart_Leiwen", (x, deck_y + 0.20, -0.10), (0.018, 0.17, 1.50))
        bx(body, "RiftCart_Oxblood", (x, deck_y + 0.39, -0.10), (0.032, 0.025, 1.56))
        bx(body, "RiftCart_Oxblood", (x, deck_y + 0.02, -0.10), (0.030, 0.020, 1.56))
        for k, z in enumerate(np.linspace(-1.45, 1.25, 7)):
            add(body, "RiftCart_Bronze", lathe([(0, 0.022), (0.022, 0.012), (0.026, 0.0)], 10,
                                               center=(x + sx * 0.018, deck_y + 0.20, z), rot=rot_z(-sx * math.pi / 2)))
    # front and rear boards (oxblood), the rear with a step for the drovers
    bx(body, "RiftCart_Oxblood", (0.0, deck_y + 0.18, 1.44), (half + 0.05, 0.16, 0.025))
    bx(body, "RiftCart_Oxblood", (0.0, deck_y + 0.12, -1.66), (half + 0.05, 0.10, 0.025))
    bx(body, "RiftCart_BlackLacquer", (0.0, 0.30, -1.86), (0.40, 0.025, 0.12))
    for sx in (0.36, -0.36):
        tube(body, "RiftCart_Bone", [(sx, deck_y - 0.04, -1.70), (sx, 0.30, -1.86)], 0.022, n_seg=6)
    # the relic cradle: two bronze-shod bone arches across the deck, bound with rawhide, on a lacquered plinth
    cy0 = deck_y + 0.04
    bx(body, "RiftCart_BlackLacquer", (0.0, cy0 + 0.09, -0.05), (0.52, 0.09, 0.70))
    for z in (-0.50, 0.40):
        th = np.linspace(-1.15, 1.15, 13)
        arch = np.array([(0.46 * math.sin(a), cy0 + 0.70 - 0.52 * math.cos(a) * 1.0, z) for a in th])
        arch[:, 1] = cy0 + 0.18 + (0.52 - 0.52 * np.cos(th)) * 0.95
        tube(body, "RiftCart_Bone", arch, np.column_stack([np.full(13, 0.040), np.full(13, 0.052)]), n_seg=10,
             up=(0, 0, 1))
        for k in (0, 12):
            add(body, "RiftCart_Bronze", lathe([(0, -0.05), (0.050, -0.04), (0.056, 0.03), (0.0, 0.05)], 12,
                                               center=arch[k], rot=frame_from(arch[k] - arch[6])))
        for k in (3, 6, 9):
            p = arch[k]
            add(body, "RiftCart_Rawhide", torus(0.062, 0.010, 14, 5, center=p,
                                                rot=frame_from(arch[min(k + 1, 12)] - arch[max(k - 1, 0)])))
    # rawhide lashing lines from the cradle's arch tops down to the deck rails (odd: three a side)
    for sx in (1.0, -1.0):
        for z in (-0.50, -0.05, 0.40):
            tube(body, "RiftCart_Rawhide", [(sx * 0.30, cy0 + 0.62, z), (sx * (half - 0.02), deck_y + 0.38, z + 0.05)],
                 0.010, n_seg=6)

    bar = Part(M)
    # drawbar in hinge space (hinge at the front board's foot): a lacquered pole forward to a bronze hook
    tip = np.array([0.0, 0.18, 1.18])
    tube(bar, "RiftCart_BlackLacquer", [(0.0, 0.0, 0.0), (0.0, 0.08, 0.6), tip], [0.050, 0.045, 0.036], n_seg=10)
    for sx in (0.12, -0.12):
        tube(bar, "RiftCart_Bone", [(sx, 0.0, 0.02), (sx * 0.2, 0.05, 0.50)], 0.025, n_seg=6)
    add(bar, "RiftCart_Bronze", lathe([(0, -0.04), (0.04, -0.03), (0.046, 0.05), (0, 0.07)], 12, center=tip,
                                      rot=rot_x(math.pi / 2)))
    tube(bar, "RiftCart_Bronze", [tip + (0, 0, 0.05), tip + (0, 0.02, 0.14), tip + (0, 0.09, 0.15),
                                  tip + (0, 0.11, 0.09)], 0.016, n_seg=8)
    add(bar, "RiftCart_Bronze", lathe([(0, -0.06), (0.05, -0.05), (0.06, 0.0), (0.05, 0.05), (0, 0.06)], 12,
                                      rot=rot_z(math.pi / 2)))      # the hinge knuckle

    hinge = (0.0, 0.34, L1 + 0.20)
    return VNode("lzw_war_sledge", part=body, collider=((0.74, 0.40, 1.80), (0.0, 0.40, -0.10)),
                 extras={"culture": "lizardmen", "family": "sledge", "drive": "drawn", "zero_iron": True,
                         "builder": GEN},
                 children=[
                     VNode("Pivot_SledgeDrawbar", t=hinge, part=bar, extras={"swing_axis": "y"}, children=[
                         VNode("HitchSocket", t=tuple(float(x) for x in tip + np.array([0.0, 0.0, 0.10])),
                               extras={"couples": "rift-pack-hexapod HitchSocket_SledgeTrace"}),
                     ]),
                     VNode("Socket_RelicMount", t=(0.0, cy0 + 0.70, -0.05),
                           extras={"for": "lz_relic_war_sledge_rig Pivot_RelicRotor"}),
                     VNode("Socket_DriverStand", t=(0.0, 0.33, -1.86)),
                 ])


# ==============================================================================
# EXPORT
# ==============================================================================

def collider_mesh(half, centre):
    P, N, _, T = box(centre, half)
    return P, N, T


def export() -> Dict[str, Dict]:
    ML = mats()
    MD = {m.name: m for m in ML}
    roots = [build_limber(MD), build_sledge(MD)]
    w = GlbWriter()
    j: Dict = {"asset": {"version": "2.0", "generator": GEN}, "scene": 0, "nodes": [], "meshes": [], "materials": [],
               "textures": [], "images": [],
               "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]}
    midx = emit_materials(w, j, ML, 0)
    info: Dict[str, Dict] = {}

    def world_pts(vn: VNode, off: np.ndarray, acc: List[np.ndarray]) -> None:
        o = off + np.asarray(vn.t)
        if vn.part is not None:
            acc.append(vn.part.all_points().astype(np.float64) + o)
        for c in vn.children:
            if not c.name.startswith("Slot_Draught_Shafts"):
                world_pts(c, o, acc)

    def emit(vn: VNode, root_name: str) -> int:
        nd: Dict = {"name": vn.name}
        if any(abs(x) > 1e-9 for x in vn.t):
            nd["translation"] = [round(float(x), 5) for x in vn.t]
        if vn.extras:
            nd["extras"] = vn.extras
        if vn.part is not None:
            nd["mesh"] = emit_part(w, j, vn.part, midx, f"{root_name}_{vn.name}")
        me = len(j["nodes"])
        j["nodes"].append(nd)
        kids = []
        if vn.collider is not None:
            half, c = vn.collider
            P, N, T = collider_mesh(half, c)
            cm = len(j["meshes"])
            j["meshes"].append({"name": f"{root_name}_ChassisCollider-convcolonly", "primitives": [{
                "attributes": {"POSITION": w.acc(P, "VEC3", 34962, minmax=True), "NORMAL": w.acc(N, "VEC3", 34962)},
                "indices": w.acc(np.asarray(T, np.uint16).reshape(-1), "SCALAR", 34963), "mode": 4}]})
            kids.append(len(j["nodes"]))
            j["nodes"].append({"name": f"{root_name}_ChassisCollider-convcolonly", "mesh": cm})
        for c in vn.children:
            kids.append(emit(c, root_name))
        if kids:
            j["nodes"][me]["children"] = kids
        return me

    def view_part(vn: VNode, off: np.ndarray, out: Part) -> None:
        """Every mesh of a vehicle baked into one Part at its place (the pole draught shown), for the inspector."""
        o = off + np.asarray(vn.t)
        if vn.part is not None:
            for mat, r in vn.part.compile().items():
                out.add(mat, r["P"].astype(np.float64) + o, r["N"], r["UV"], r["I"].reshape(-1, 3))
        for c in vn.children:
            if not c.name.startswith("Slot_Draught_Shafts"):
                view_part(c, o, out)

    scene = []
    for r in roots:
        acc: List[np.ndarray] = []
        world_pts(r, np.zeros(3), acc)
        P = np.vstack(acc)
        lo, hi = P.min(axis=0), P.max(axis=0)
        assert abs(lo[1]) < 1e-3, f"{r.name} min_y {lo[1]:.4f} != 0"
        tris = sum(vn.part.tris() for vn in _walk(r) if vn.part is not None)
        info[r.name] = {"bounds": [round(float(x), 3) for x in (*lo, *hi)], "tris": int(tris)}
        scene.append(emit(r, r.name))
        # KratorVehiclesLoader (the Objects inspector) reads a prototype's direct mesh children in its own frame:
        # a baked view of the whole vehicle, its own scene root, which the spawner never instantiates
        vp = Part(MD)
        view_part(r, np.zeros(3), vp)
        vm = emit_part(w, j, vp, midx, f"{r.name}__v0_View")
        j["nodes"].append({"name": f"{r.name}__v0_View", "mesh": vm})
        j["nodes"].append({"name": f"{r.name}__v0", "children": [len(j["nodes"]) - 1],
                           "extras": {"inspector_view": True, "of": r.name}})
        scene.append(len(j["nodes"]) - 1)
        info[r.name]["node"] = f"{r.name}__v0"
        print(f"  {r.name:<16} {tris:6d} tris  W {hi[0]-lo[0]:.2f}  L {hi[2]-lo[2]:.2f}  H {hi[1]-lo[1]:.2f}  "
              f"min_y {lo[1]:+.4f}")
    j["scenes"] = [{"name": "RiftWarCarts", "nodes": scene}]
    j["bufferViews"], j["accessors"] = w.views, w.accs
    size = write_glb(OUT_GLB, j, w.blob())
    print(f"[OK] {OUT_GLB.relative_to(REPO_ROOT).as_posix()} {size / 1048576:.2f} MiB")
    return {"info": info, "bytes": size}


def _walk(vn: VNode):
    yield vn
    for c in vn.children:
        yield from _walk(c)


PIECES = {
    "xw_gun_limber": {
        "key": "xw_gun_limber", "name": "Sultanate Field-Gun Limber", "culture": "xanadu", "family": "limber",
        "role": "artillery", "drive": "drawn", "draught": "pair (Slot_Draught_Pole) or a wheel horse in shafts "
        "(Slot_Draught_Shafts)", "couples": "Socket_GunPintle: the bronze field gun's trail eye",
        "blurb": "Two-wheeled limber for the Sultanate's bronze field gun: twelve-spoked oak wheels with steel tyres "
                 "and gilt eight-spoke hubcaps, a crimson-lacquered ammunition chest with a felt gunners' seat, a "
                 "pole and splinter bar for a pair, and a pintle for the gun's trail.",
    },
    "lzw_war_sledge": {
        "key": "lzw_war_sledge", "name": "Lizardmen War Sledge", "culture": "lizardmen", "family": "sledge",
        "role": "war", "drive": "drawn", "draught": "one rift-pack-hexapod in Slot_Tack_LizWarSledgeDraught",
        "couples": "Socket_RelicMount: the relic rotor station",
        "blurb": "Hexapod-rib runners shod with cast bronze, five bone stanchions a side, leiwen-lacquer side panels "
                 "and a cradle of bronze-shod bone arches lashed in rawhide for a relic carried to war. No iron, no "
                 "cloth, no banner.",
    },
}


def write_meta(res: Dict) -> None:
    """`rift_war_carts.glb.json`: the prototype table KratorVehiclesLoader reads (one standing variant each)."""
    protos = {}
    for k, base in PIECES.items():
        b = res["info"][k]["bounds"]
        protos[f"{k}#0"] = {"node": res["info"][k]["node"], "key": k, "v": 0, "variantName": "Standing",
                            "w": round(b[3] - b[0], 3), "d": round(b[5] - b[2], 3), "h": round(b[4] - b[1], 3),
                            "airH": round(b[4] - b[1], 3), "draft": 0, "deckY": 0, "bounds": b,
                            "tris": res["info"][k]["tris"], "fixtures": [], "surfaces": []}
    meta = {"format": "krator-vehicles-glb-meta", "version": 1, "collectionId": COLLECTION, "category": "vehicle",
            "waterline": False, "texDirs": ["core/materials/library", "core/materials/patterns"],
            "glbFile": OUT_GLB.name, "bytes": int(res["bytes"]), "protoCount": len(protos),
            "totalTris": int(sum(p["tris"] for p in protos.values())), "prototypes": protos}
    out = OUT_GLB.with_name(OUT_GLB.name + ".json")
    out.write_text(json.dumps(meta, indent=2, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
    print(f"[OK] {out.relative_to(REPO_ROOT).as_posix()}")


def upsert_manifest(res: Dict) -> None:
    """Reads the manifest fresh, upserts this collection by id, writes it back in the file's own format."""
    raw = MANIFEST.read_text(encoding="utf-8")
    m = json.loads(raw)
    pieces = {}
    for k, base in PIECES.items():
        b = res["info"][k]["bounds"]
        w_, h_, d_ = b[3] - b[0], b[4] - b[1], b[5] - b[2]
        pieces[k] = dict(base, w=round(w_, 3), d=round(d_, 3), h=round(h_, 3), draft=0, deckY=0, variants=1,
                         variantNames=["Variant 1"], waterline=False, airH=round(h_, 3), tris=res["info"][k]["tris"],
                         bounds=b)
    old = m["collections"].get(COLLECTION, {})
    m["collections"][COLLECTION] = {
        "id": COLLECTION,
        "name": "Rift War Draught Vehicles (Xanadu Limber & Lizardmen War Sledge)",
        "category": "vehicle",
        "waterline": False,
        "glbFile": "rift_war_carts.glb",
        "siblingOf": "carts-sleds",
        "source": GEN,
        "texDirs": ["core/materials/library", "core/materials/patterns"],
        "blurb": "Godot-native articulated draught vehicles of the Rift war (Pivot_Wheel_*, Pivot_ChestLid, "
                 "Pivot_SledgeDrawbar, Slot_Draught_*), drawn by KratorCaravanSpawner like the frontier trailer packs.",
        "pieceCount": len(pieces),
        "protoCount": len(pieces),
        "totalTris": int(sum(p["tris"] for p in pieces.values())),
        "bytes": int(res["bytes"]),
        "cultures": sorted({p["culture"] for p in pieces.values()}),
        "order": list(pieces),
        "pieces": pieces,
    }
    new = m["collections"][COLLECTION]
    # the totals move by this collection's change only (other builders keep theirs)
    m["collectionCount"] = len(m["collections"])
    for tk, ck in (("totalPieces", "pieceCount"), ("totalPrototypes", "protoCount"), ("totalTris", "totalTris")):
        m[tk] = int(m.get(tk, 0)) + int(new.get(ck, 0)) - int(old.get(ck, 0))
    MANIFEST.write_text(json.dumps(m, indent=2, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
    print(f"[OK] upserted {COLLECTION} into {MANIFEST.relative_to(REPO_ROOT).as_posix()}")


if __name__ == "__main__":
    print("=== Rift war carts ===")
    r = export()
    write_meta(r)
    if "--no-manifest" not in sys.argv:
        upsert_manifest(r)
