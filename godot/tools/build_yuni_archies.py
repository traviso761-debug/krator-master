#!/usr/bin/env python3
"""
godot/tools/build_yuni_archies.py -- `yuni-archies`: Archie's, the Yuni city's hero tavern (openworld/PLAN-YUNI-CITY.md
section 8), run by Archie, a retired Geomancer, with the memorabilia of his travels on the walls and the pool table.

  ar_archies        the tavern: the bar room (a long zinc-topped bar, the back bar of jars and casks, tables, the hearth),
                    the pool room behind a parabolic arch (the eight-ball table, the cue rack, the scoring slate, the
                    benches round the walls), the kitchen; upstairs Archie's quarters (his desk, his maps, his survey
                    staff) and two rooms to let; the roof terrace's stair. The memorabilia: a great lizard's skull over
                    the bar, a dead Stalker's sensor head on a plaque, a Kautoan paddle, a Xanadui silk banner, Iziz pots,
                    a Dasri lance, a drill core case, the brass gnomon of his chapter, a meteorite on a plinth, his old
                    lizard-rider's saddle, framed painted views of the places he surveyed, a cracked Ancient helmet.
  ar_archies_yard   the beer yard beside it: a striped awning on bone posts, trestle tables, the cask store.

The pool table's playing surface is recorded in the piece's meta ('poolTable': position, yaw, felt height, playing
size) so `krator/games/kpool_table.gd` (KPoolTable) lays the balls and the cue on it and runs the game
(`krator/games/keightball.gd`, KEightBall).

Run:  python godot/tools/build_yuni_archies.py [--dry]
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _yuni_city_common import PI, Opening, cp, jars, part_x, part_z, rot_x, rot_y, rot_z, sconce, yst  # noqa: E402
from build_yuni_flamboyant import pier_knuckle, surround_oval  # noqa: E402

PACK = "yuni-archies"
SRC = "section 8 (Archie's)"
# the playing surface (a Yuni-made table, about the size of a nine-foot table): inside the cushions
POOL_W, POOL_D = 2.54, 1.27
FELT_H = 0.80


def piece(key, name, venue, types, wealth=0.7):
    p = cp(key, venue, name, "archies", types, wealth, SRC, roles=("*",), colour="fire", st=yst())
    p.meta["flamboyant"] = {"frame": "bone", "colour": "fire", "parts": []}
    return p


def pool_table(p, x, z, ry=0.0):
    """The eight-ball table: a heavy mahogany frame on six turned legs, the baize bed, cushions, six leather pockets."""
    y = p.y0
    W, D = POOL_W, POOL_D
    rail = 0.16
    with p.fitting("pool table"):
        c, s = math.cos(ry), math.sin(ry)

        def P(u, v):
            return (x + c * u + s * v, z - s * u + c * v)
        for (u, v) in ((-W / 2 + 0.15, -D / 2 + 0.1), (0.0, -D / 2 + 0.1), (W / 2 - 0.15, -D / 2 + 0.1),
                       (-W / 2 + 0.15, D / 2 - 0.1), (0.0, D / 2 - 0.1), (W / 2 - 0.15, D / 2 - 0.1)):
            px, pz = P(u, v)
            p.lathe("mahogany", [(0.0, 0.0), (0.09, 0.0), (0.07, 0.1), (0.1, 0.25), (0.06, 0.45), (0.08, FELT_H - 0.18),
                                 (0.0, FELT_H - 0.18)], px, y, pz, n=10)
        p.box("mahogany", (x, y + FELT_H - 0.12, z), (W + 2 * rail, 0.16, D + 2 * rail), ry=ry)
        p.box("baize", (x, y + FELT_H - 0.02, z), (W, 0.04, D), ry=ry)
        for (u, v, L, horiz) in ((0.0, -D / 2 - rail / 2, W, True), (0.0, D / 2 + rail / 2, W, True),
                                 (-W / 2 - rail / 2, 0.0, D, False), (W / 2 + rail / 2, 0.0, D, False)):
            px, pz = P(u, v)
            p.box("mahogany", (px, y + FELT_H + 0.02, pz), ((L if horiz else rail), 0.08, (rail if horiz else L)), ry=ry)
            cu, cv = (u, v - math.copysign(rail / 2 + 0.02, v)) if horiz else (u - math.copysign(rail / 2 + 0.02, u), v)
            px, pz = P(cu, cv)
            p.box("baize", (px, y + FELT_H + 0.015, pz), ((L - 0.24 if horiz else 0.05), 0.05, (0.05 if horiz else L - 0.24)),
                  ry=ry, collide=False)
        for (u, v) in ((-W / 2, -D / 2), (0.0, -D / 2 - 0.03), (W / 2, -D / 2), (-W / 2, D / 2), (0.0, D / 2 + 0.03), (W / 2, D / 2)):
            px, pz = P(u, v)
            p.cyl("leather", px, y + FELT_H - 0.24, pz, 0.075, 0.22, r_top=0.065, n=10, collide=False)
            p.cyl("brass", px, y + FELT_H + 0.055, pz, 0.08, 0.012, n=12, collide=False)
        # the inlaid diamonds on the rails
        for k in range(1, 8):
            u = -W / 2 + k * W / 8
            for v in (-D / 2 - rail / 2, D / 2 + rail / 2):
                if k == 4:
                    continue
                px, pz = P(u, v)
                p.box("ceramicw", (px, y + FELT_H + 0.062, pz), (0.03, 0.005, 0.03), ry=ry + PI / 4, collide=False)
    p.meta["poolTable"] = {"pos": [round(x, 4), round(y + FELT_H, 4), round(z, 4)], "yaw": round(ry, 6),
                           "w": POOL_W, "d": POOL_D, "ball_r": 0.028575, "pockets": 6}


def cue_rack(p, x, z, face="+z"):
    y = p.y0
    nx, nz = {"+z": (0, 1), "-z": (0, -1), "+x": (1, 0), "-x": (-1, 0)}[face]
    tx, tz = -nz, nx
    with p.fitting("cue rack"):
        p.box("mahogany", (x + nx * 0.04, y + 1.5, z + nz * 0.04), (1.0 if nz else 0.06, 1.6, 0.06 if nz else 1.0))
        for k in range(6):
            u = -0.4 + k * 0.16
            p.tube("oak", (x + tx * u + nx * 0.1, y + 0.1, z + tz * u + nz * 0.1),
                   (x + tx * u + nx * 0.12, y + 1.55, z + tz * u + nz * 0.12), 0.012, n=6)
        p.box("ceramicw", (x + nx * 0.1, y + 2.0, z + nz * 0.1), (0.5 if nz else 0.06, 0.35, 0.06 if nz else 0.5))


def slate(p, x, y, z, face="+z"):
    nx, nz = {"+z": (0, 1), "-z": (0, -1), "+x": (1, 0), "-x": (-1, 0)}[face]
    p.box("basalt", (x + nx * 0.03, y, z + nz * 0.03), (0.9 if nz else 0.05, 0.6, 0.05 if nz else 0.9), collide=False)
    p.box("mahogany", (x + nx * 0.02, y, z + nz * 0.02), (1.0 if nz else 0.04, 0.7, 0.04 if nz else 1.0), collide=False)


# -- memorabilia ---------------------------------------------------------------------------------------------------------
def _wall_frame(face):
    nx, nz = {"+z": (0, 1), "-z": (0, -1), "+x": (1, 0), "-x": (-1, 0)}[face]
    return nx, nz, -nz, nx, math.atan2(nx, nz)


def lizard_skull(p, x, y, z, face="+z", s=1.0):
    nx, nz, tx, tz, yaw = _wall_frame(face)
    with p.fitting("great lizard's skull"):
        p.box("oak", (x + nx * 0.04, y, z + nz * 0.04), (0.9 * s if nz else 0.08, 0.6 * s, 0.08 if nz else 0.9 * s), collide=False)
        p.sphere("bone", (x + nx * 0.3 * s, y, z + nz * 0.3 * s), 0.3 * s, scale=(1.0, 0.7, 1.3) if nz else (1.3, 0.7, 1.0), n=12)
        p.sphere("bone", (x + nx * 0.75 * s, y - 0.06 * s, z + nz * 0.75 * s), 0.2 * s, scale=(0.8, 0.5, 1.6) if nz else (1.6, 0.5, 0.8), n=10)
        for k in range(7):
            u = -0.12 + k * 0.04
            p.cyl("bone", x + nx * (0.6 + 0.05 * k) * s + tx * 0.1 * s, y - 0.2 * s, z + nz * (0.6 + 0.05 * k) * s + tz * 0.1 * s,
                  0.012 * s, 0.07 * s, r_top=0.002, n=5, collide=False)
        for sd in (-1, 1):
            p.tube("bone", (x + nx * 0.25 * s + tx * sd * 0.2 * s, y + 0.15 * s, z + nz * 0.25 * s + tz * sd * 0.2 * s),
                   (x + nx * 0.05 * s + tx * sd * 0.55 * s, y + 0.45 * s, z + nz * 0.05 * s + tz * sd * 0.55 * s), 0.035 * s, n=6)


def stalker_head(p, x, y, z, face="+z"):
    """A dead Stalker's sensor head on a plaque: the white Ancient shell, the cracked lens."""
    nx, nz, tx, tz, yaw = _wall_frame(face)
    with p.fitting("stalker head"):
        p.box("mahogany", (x + nx * 0.03, y, z + nz * 0.03), (0.6 if nz else 0.06, 0.7, 0.06 if nz else 0.6), collide=False)
        p.sphere("awhite", (x + nx * 0.22, y, z + nz * 0.22), 0.2, scale=(1.0, 0.8, 1.2) if nz else (1.2, 0.8, 1.0), n=14)
        p.sphere("glaze", (x + nx * 0.42, y + 0.02, z + nz * 0.42), 0.07, n=10)
        p.box("ametal", (x + nx * 0.2, y - 0.2, z + nz * 0.2), (0.12, 0.14, 0.12), collide=False)
        p.tube("cable", (x + nx * 0.15, y - 0.25, z + nz * 0.15), (x + nx * 0.25 + tx * 0.12, y - 0.33, z + nz * 0.25 + tz * 0.12), 0.012)


def paddle(p, x, y, z, face="+z"):
    nx, nz, tx, tz, yaw = _wall_frame(face)
    with p.fitting("kautoan paddle"):
        p.tube("oak", (x + nx * 0.06 - tx * 0.9, y - 0.2, z + nz * 0.06 - tz * 0.9), (x + nx * 0.06 + tx * 0.5, y + 0.15, z + nz * 0.06 + tz * 0.5), 0.025)
        p.sphere("paintwood", (x + nx * 0.06 + tx * 0.75, y + 0.22, z + nz * 0.06 + tz * 0.75), 0.25, scale=(1.4, 0.5, 0.06) if nz else (0.06, 0.5, 1.4), n=10)


def silk_banner(p, x, y, z, face="+z", w=0.9, h=1.6):
    nx, nz, tx, tz, yaw = _wall_frame(face)
    o = 0.05
    p.quad("tile", [(x - tx * w / 2 + nx * o, y, z - tz * w / 2 + nz * o), (x + tx * w / 2 + nx * o, y, z + tz * w / 2 + nz * o),
                    (x + tx * w / 2 + nx * o, y - h, z + tz * w / 2 + nz * o), (x - tx * w / 2 + nx * o, y - h, z - tz * w / 2 + nz * o)])
    p.quad("tile2", [(x - tx * w * 0.3 + nx * (o + 0.005), y - 0.25, z - tz * w * 0.3 + nz * (o + 0.005)),
                     (x + tx * w * 0.3 + nx * (o + 0.005), y - 0.25, z + tz * w * 0.3 + nz * (o + 0.005)),
                     (x + nx * (o + 0.005), y - h * 0.7, z + nz * (o + 0.005)), (x + nx * (o + 0.005), y - h * 0.7, z + nz * (o + 0.005))])
    p.tube("brass", (x - tx * (w / 2 + 0.1) + nx * o, y + 0.02, z - tz * (w / 2 + 0.1) + nz * o),
           (x + tx * (w / 2 + 0.1) + nx * o, y + 0.02, z + tz * (w / 2 + 0.1) + nz * o), 0.015)


def lance(p, x, y, z, face="+z", L=2.6):
    nx, nz, tx, tz, yaw = _wall_frame(face)
    with p.fitting("dasri lance"):
        a = (x + nx * 0.08 - tx * L / 2, y, z + nz * 0.08 - tz * L / 2)
        b = (x + nx * 0.08 + tx * L / 2, y + 0.1, z + nz * 0.08 + tz * L / 2)
        p.tube("oak", a, b, 0.02)
        p.cyl("iron", b[0], b[1] - 0.04, b[2], 0.035, 0.08, n=6, collide=False)
        for sd in (-1, 1):
            p.box("iron", (x + nx * 0.05 + tx * sd * 0.6, y - 0.05, z + nz * 0.05 + tz * sd * 0.6), (0.06, 0.12, 0.06), collide=False)


def painted_view(p, x, y, z, face="+z", w=0.8, h=0.6, role="canvas"):
    nx, nz, tx, tz, yaw = _wall_frame(face)
    p.box("mahogany", (x + nx * 0.025, y, z + nz * 0.025), (w + 0.08 if nz else 0.05, h + 0.08, 0.05 if nz else w + 0.08), collide=False)
    o = 0.052
    p.quad(role, [(x - tx * w / 2 + nx * o, y + h / 2, z - tz * w / 2 + nz * o), (x + tx * w / 2 + nx * o, y + h / 2, z + tz * w / 2 + nz * o),
                  (x + tx * w / 2 + nx * o, y - h / 2, z + tz * w / 2 + nz * o), (x - tx * w / 2 + nx * o, y - h / 2, z - tz * w / 2 + nz * o)])
    # a horizon line and a peak, painted (a landscape, no words)
    p.box("basalt", (x + nx * 0.056 - tx * w * 0.1, y - h * 0.05, z + nz * 0.056 - tz * w * 0.1),
          (w * 0.5 if nz else 0.004, h * 0.3, 0.004 if nz else w * 0.5), rot=rot_y(yaw) @ rot_z(0.5), collide=False)


def meteorite(p, x, z):
    y = p.y0
    with p.fitting("meteorite"):
        p.cyl("marble", x, y, z, 0.3, 0.9, r_top=0.24, n=12)
        p.sphere("iron", (x, y + 1.08, z), 0.22, scale=(1.2, 0.85, 1.0), n=10)


def saddle_stand(p, x, z, ry=0.0):
    y = p.y0
    with p.fitting("lizard saddle"):
        p.box("oak", (x, y + 0.45, z), (0.12, 0.9, 0.9), ry=ry)
        p.box("oak", (x, y + 0.95, z), (0.9, 0.1, 0.12), ry=ry)
        p.sphere("leather", (x, y + 1.08, z), 0.4, scale=(1.2, 0.35, 0.9), n=12)
        p.box("leather", (x, y + 1.25, z - 0.25), (0.5, 0.2, 0.12), ry=ry)
        for sd in (-1, 1):
            p.tube("leather", (x + sd * 0.4, y + 1.0, z), (x + sd * 0.45, y + 0.4, z), 0.03)


def helmet(p, x, y, z):
    p.sphere("awhite", (x, y, z), 0.16, scale=(1.0, 0.9, 1.1), n=12)
    p.box("plastic", (x, y - 0.02, z + 0.14), (0.2, 0.08, 0.02), collide=False)


def core_case(p, x, z, ry=0.0):
    y = p.y0
    with p.fitting("drill core case"):
        p.box("mahogany", (x, y + 0.45, z), (1.2, 0.9, 0.5), ry=ry)
        c, s = math.cos(ry), math.sin(ry)
        for k in range(5):
            u = -0.45 + k * 0.22
            p.mb.add_cylinder(("rock", "basalt", "marble", "rock", "ochre")[k], 0.04, 0.04, 0.42, n_seg=8,
                              center=(x + c * u, y + 0.95, z - s * u), rot=rot_y(ry) @ rot_x(PI / 2))
        p.box("glassy", (x, y + 1.02, z), (1.18, 0.02, 0.48), ry=ry, collide=False)


def gnomon_small(p, x, y, z):
    p.cyl("brass", x, y, z, 0.18, 0.02, n=16, collide=False)
    p.box("brass", (x, y + 0.1, z), (0.01, 0.18, 0.16), rot=rot_x(-0.6), collide=False)


# -- the pieces ----------------------------------------------------------------------------------------------------------
def ar_archies():
    p = piece("ar_archies", "Archie's (the hero tavern)", "tavern", ["tavern", "hero", "inn"], wealth=0.75)
    W, D = 20.0, 14.0
    sh = K.build_shell(p, W, D, storeys=2, roof="flat",
                       front=[Opening(-4.0, kind="door", w=1.6, h=2.6, style="banded"),
                              Opening(-7.4, kind="window", w=1.3, h=1.5, sill=0.9),
                              Opening(-0.8, kind="window", w=1.3, h=1.5, sill=0.9),
                              Opening(4.0, kind="window", w=1.3, h=1.5, sill=0.9),
                              Opening(7.4, kind="window", w=1.3, h=1.5, sill=0.9)],
                       back=[Opening(7.6, kind="door")], right=[Opening(3.6, kind="door")],
                       stair={"x": -8.6, "z": -5.8, "dir": "+z", "w": 1.1}, windows=True, room_name="bar_room")
    y0, y1 = sh.floors
    for u in (-7.4, -0.8, 4.0, 7.4):
        surround_oval(p, u, y0 + 1.65, sh.oz1 + 0.04, w=1.3, h=1.5)
    # the pool room behind a parabolic arch on the right (x > 1.6), the kitchen at the back left (z < -3.4, x < -1)
    part_z(p, 1.6, sh.z0, sh.z1, y1 - y0, doors=[(0.6, dict(kind="arch", w=2.4, h=2.6, arch="pointed"))])
    part_x(p, -3.4, sh.x0 + 2.0, 1.6, y1 - y0, doors=[(-0.6, dict(kind="door", w=1.0))])
    # the bar: a long zinc-topped counter, the back bar of jars and casks, the taps
    p.counter(-4.6, -1.8, 5.0, 0.8, grille=False)
    p.box("tin", (-4.6, y0 + 1.02, -1.8), (5.0, 0.04, 0.82), collide=False)
    p.shelves(-4.6, -3.2, 5.0, 0.35, 2.2, goods="jars")
    p.barrel(-1.4, -2.6)
    for k in range(4):
        p.mb.add_cylinder("brass", 0.025, 0.025, 0.4, n_seg=6, center=(-6.2 + k * 0.6, y0 + 1.25, -1.6), rot=None)
    for (x, z) in ((-6.8, 2.6), (-3.6, 2.8), (-0.8, 1.2)):
        p.table(x, z, 1.2, 1.2)
        p.bench(x, z - 1.0, 1.2)
        p.bench(x, z + 1.0, 1.2)
    p.hearth(sh.x0 + 0.8, 1.0)
    # memorabilia over the bar and round the bar room
    lizard_skull(p, -4.6, y0 + 3.0, -3.4 + 0.2, "+z", s=1.1)
    stalker_head(p, sh.x0, y0 + 2.4, -1.0, "+x")
    paddle(p, sh.x0, y0 + 2.6, 3.4, "+x")
    lance(p, -2.0, y0 + 2.9, sh.z1, "-z", L=2.4)
    painted_view(p, -6.8, y0 + 2.2, sh.z1, "-z", role="ochre")
    painted_view(p, -0.6, y0 + 2.3, sh.z1, "-z", role="tile2")
    helmet(p, -2.6, y0 + 2.36, -3.2 + 0.25)
    gnomon_small(p, -6.6, y0 + 2.27, -3.15)
    meteorite(p, 0.9, -2.6)
    # the pool room
    pool_table(p, 6.2, 0.4, ry=0.0)
    cue_rack(p, sh.x1, -1.6, "-x")
    slate(p, sh.x1, y0 + 1.6, 2.2, "-x")
    p.bench(6.2, sh.z0 + 0.45, 3.4)
    p.bench(6.2, sh.z1 - 0.45, 3.4, ry=PI)
    silk_banner(p, 6.2, y0 + 3.3, sh.z0, "+z", w=1.0, h=1.6)
    painted_view(p, 3.6, y0 + 2.2, sh.z0, "+z", role="tile")
    painted_view(p, 8.8, y0 + 2.2, sh.z0, "+z", role="canvas")
    core_case(p, 2.6, 4.6, ry=PI)
    saddle_stand(p, 9.2, 4.6)
    with p.fitting("pool lamp"):
        p.box("brass", (6.2, y0 + 2.4, 0.4), (1.8, 0.06, 0.06), collide=False)
        for u in (-0.7, 0.0, 0.7):
            p.lathe("brass", [(0.0, 0.0), (0.2, 0.0), (0.08, 0.18), (0.0, 0.2)], 6.2 + u, y0 + 2.12, 0.4, n=12)
            p.tube("brass", (6.2 + u, y0 + 2.32, 0.4), (6.2 + u, y0 + 2.4, 0.4), 0.01)
    # the kitchen
    with p.level(y0):
        p.hearth(-1.8, sh.z0 + 0.8)
        p.table(-5.6, -5.2, 1.6, 0.8)
        jars(p, -4.0, sh.z0 + 0.5, n=4, y=y0, s=0.6)
    p.room("pool_room", 1.8, sh.z0, sh.x1, sh.z1, y0, y1 - 0.02, fixtures=1)
    p.room("kitchen", sh.x0 + 2.0, sh.z0, 1.4, -3.5, y0, y1 - 0.02, fixtures=1)
    # upstairs: Archie's quarters (front left) and two rooms to let
    with p.level(y1):
        part_z(p, 0.0, sh.z0, sh.z1, sh.top - y1, y0=y1, doors=[(-2.0, dict(kind="door", w=1.0))])
        part_z(p, 5.0, sh.z0, sh.z1, sh.top - y1, y0=y1, doors=[(-2.0, dict(kind="door", w=1.0))])
        p.desk(-5.0, 4.6, 1.6, 0.8, ry=PI)
        p.bed(-2.2, -4.6)
        p.shelves(-5.4, sh.z0 + 0.3, 2.4, 0.4, 2.0, goods="ledgers")
        p.chest(-1.0, 3.0)
        with p.fitting("survey staff"):
            p.tube("oak", (-0.4, y1 + 0.05, sh.z1 - 0.2), (-0.35, y1 + 2.0, sh.z1 - 0.25), 0.02)
            p.box("brass", (-0.35, y1 + 1.9, sh.z1 - 0.25), (0.12, 0.08, 0.12))
        painted_view(p, -4.0, y1 + 1.7, sh.z0, "+z", w=1.6, h=1.0, role="canvas")
        p.bed(2.5, -4.8)
        p.chest(4.2, -5.6)
        p.bed(7.5, -4.8)
        p.chest(9.2, -5.6)
        p.rug(-3.0, 0.0, 2.6, 1.8)
    p.room("archies_quarters", sh.x0, sh.z0, -0.1, sh.z1, y1, sh.top - 0.02, fixtures=1)
    p.room("room_a", 0.1, sh.z0, 4.9, sh.z1, y1, sh.top - 0.02, fixtures=1)
    p.room("room_b", 5.1, sh.z0, sh.x1, sh.z1, y1, sh.top - 0.02, fixtures=1)
    for x in (-4.0, 6.2):
        sconce(p, x, y0 + 2.6, sh.z1, "-z", kind="brass")
    sconce(p, -6.0, y1 + 2.2, sh.z0, "+z", kind="brass")
    # outside: a Flamboyant porch on bone posts over the door, the crown band
    p.box("slab", (-4.0, y0 + 3.0, sh.oz1 + 0.9), (3.4, 0.18, 1.8))
    p.box("tile", (-4.0, y0 + 3.2, sh.oz1 + 1.75), (3.4, 0.25, 0.12), collide=False)
    for sd in (-1, 1):
        pier_knuckle(p, -4.0 + sd * 1.5, sh.oz1 + 1.6, 0.0, y0 + 2.92, r=0.12, role="accent")
    p.band(sh.ox0, sh.oz0, sh.ox1, sh.oz1, sh.top - 0.7, 0.45, proj=0.06)
    return p


def ar_archies_yard():
    p = piece("ar_archies_yard", "Archie's beer yard", "tavern", ["tavern", "yard"], wealth=0.6)
    W, D = 14.0, 10.0
    p.ground_slab(-W / 2, -D / 2, W / 2, D / 2, h=0.12, role="flag")
    y0 = p.y0
    # the cask store at the back (its door the yard's room)
    p.rect_walls(1.0, -D / 2 + 0.4, W / 2 - 0.4, -D / 2 + 3.6, 2.8, t=0.35, sides={
        "front": [Opening(0.0, kind="door", w=1.4, h=2.3, style="banded")]})
    p.roof_flat(0.8, -D / 2 + 0.2, W / 2 - 0.2, -D / 2 + 3.8, y0 + 2.8, parapet=0.25)
    p.room("cask_store", 1.35, -D / 2 + 0.75, W / 2 - 0.75, -D / 2 + 3.25, y0, y0 + 2.78, fixtures=1)
    p.compound_wall(-W / 2, -D / 2, W / 2, D / 2, 2.2, gates={"front": [Opening(-3.0, kind="gate", w=2.0, h=2.4, style="banded")]},
                    skip=("left",))
    for k in range(3):
        p.barrel(2.2 + k * 0.8, -D / 2 + 1.3)
        p.barrel(2.6 + k * 0.8, -D / 2 + 2.1)
    # the awning on bone posts, trestle tables under it
    p.awning(-W / 2 + 0.6, -1.6, 0.4, 3.2, y0 + 2.4, y0 + 3.0, role="stripe", posts=False)
    for (x, z) in ((-W / 2 + 0.8, 3.0), (0.2, 3.0), (-W / 2 + 0.8, -1.4), (0.2, -1.4)):
        pier_knuckle(p, x, z, 0.0, y0 + (2.4 if z > 0 else 2.9), r=0.1, role="accent")
    for k in range(2):
        p.table(-4.6 + k * 3.2, 0.8, 2.0, 0.8)
        p.bench(-4.6 + k * 3.2, 0.0, 2.0)
        p.bench(-4.6 + k * 3.2, 1.6, 2.0)
    sconce(p, 3.0, y0 + 2.2, -D / 2 + 3.6, "+z", kind="brass")
    return p


PIECES = [ar_archies, ar_archies_yard]


def main() -> None:
    dry = "--dry" in sys.argv
    pieces = [fn() for fn in PIECES]
    if dry:
        for p in pieces:
            d = p.compile()
            tris = sum(len(pr["idx"]) // 3 for pr in d["prims"])
            print(f"  {p.key:<18} {tris:>7} tris  moved={len(d['meta'].get('laneMoved', []))} pool={p.meta.get('poolTable')}")
        return
    K.write_pack(PACK, pieces, title="Yuni city: Archie's", culture="yuni")


if __name__ == "__main__":
    main()
