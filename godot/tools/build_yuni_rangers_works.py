#!/usr/bin/env python3
"""
godot/tools/build_yuni_rangers_works.py -- two native building packs for the Yuni city rebuild
(openworld/PLAN-YUNI-CITY.md sections 4 and 5):

  yuni-rangers   the Rangers' city compound and recruiting center, where the supply caravans for the mountain HQ are
                 made up: a recruiting hall on the street, the bunkhouse, the quartermaster's store, the caravan shed
                 and loading dock, the pack-beast stable, the muster gate and the infirmary.
  yuni-works     the industrial quarter: the petrol still-house and its tank farm, the rare-earth works (stamp mill and
                 leach house), the foundry and the smiths' rolling shed, the energy-cell works and its charging house,
                 the works office with the weighbridge.

Rangers' buildings are Yuni banco (the 'replaced' state of the campus builder: new Yuni work on new ground); the works
are Yuni sheds and Ancient salvage (corrugated sheet, steel, white Ancient tanks re-used). Every works carries an io
record (inputs, outputs, station) for the city's trades.

Run:  python godot/tools/build_yuni_rangers_works.py [--dry] [--pack=yuni-rangers|yuni-works]
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _yuni_city_common import PI, Opening, io_rec, jars, part_x, part_z, relief_text, rot_x, rot_y, rot_z, sconce  # noqa: E402
from build_yuni_campus import campus_piece, fixtures_lamps, shell  # noqa: E402

SRC_R = "section 4 (the Rangers' compound)"
SRC_W = "section 5 (industry)"


def ranger(key, name, venue, types=None, wealth=0.55, io=None, state="replaced"):
    return campus_piece(key, name, venue, state, family="rangers", types=types or [venue, "rangers"], wealth=wealth,
                        io=io, src=SRC_R)


def works(key, name, venue, io, types=None, state="patched", wealth=0.5):
    return campus_piece(key, name, venue, state, family="works", types=types or [venue, "works"], wealth=wealth, io=io,
                        src=SRC_W)


def ranger_banner(p, x, y, z, face="+z", w=1.2, h=2.2):
    """The Rangers' banner: a green field with the white mountain chevron (no letters)."""
    nx, nz = {"+z": (0, 1), "-z": (0, -1), "+x": (1, 0), "-x": (-1, 0)}[face]
    tx, tz = -nz, nx
    o = 0.06
    p.quad("canvas", [(x - tx * w / 2 + nx * o, y, z - tz * w / 2 + nz * o), (x + tx * w / 2 + nx * o, y, z + tz * w / 2 + nz * o),
                      (x + tx * w / 2 + nx * o, y - h, z + tz * w / 2 + nz * o), (x - tx * w / 2 + nx * o, y - h, z - tz * w / 2 + nz * o)])
    yaw = math.atan2(nx, nz)
    for s in (-1, 1):
        cx, cz = x + tx * s * w * 0.18 + nx * (o + 0.01), z + tz * s * w * 0.18 + nz * (o + 0.01)
        p.box("limewhite", (cx, y - h * 0.45, cz), (w * 0.48, 0.12, 0.01), rot=rot_y(yaw) @ rot_z(-s * 0.7), collide=False)


def notice_board(p, x, z, ry=0.0):
    y = p.y0
    with p.fitting("notice board"):
        c, s = math.cos(ry), math.sin(ry)
        for u in (-0.9, 0.9):
            p.box("oak", (x + c * u, y + 1.0, z - s * u), (0.1, 2.0, 0.1), ry=ry)
        p.box("boards", (x, y + 1.4, z), (2.0, 1.0, 0.06), ry=ry)
        for k in range(7):
            u, v = -0.7 + (k % 4) * 0.45, 1.65 - (k // 4) * 0.45
            p.box("canvas", (x + c * u + s * 0.04, y + v, z - s * u + c * 0.04), (0.3, 0.36, 0.01), ry=ry, collide=False)


def trophy_horns(p, x, y, z, face="+z"):
    nx, nz = {"+z": (0, 1), "-z": (0, -1), "+x": (1, 0), "-x": (-1, 0)}[face]
    tx, tz = -nz, nx
    p.box("oak", (x + nx * 0.03, y, z + nz * 0.03), (0.5 if nz else 0.06, 0.4, 0.06 if nz else 0.5), collide=False)
    for s in (-1, 1):
        p.tube("bone", (x + tx * s * 0.15 + nx * 0.1, y + 0.1, z + tz * s * 0.15 + nz * 0.1),
               (x + tx * s * 0.7 + nx * 0.25, y + 0.55, z + tz * s * 0.7 + nz * 0.25), 0.05, n=6)


# ----------------------------------------------------------------------------------------------------------------------
# yuni-rangers
# ----------------------------------------------------------------------------------------------------------------------
def yr_recruiting_hall():
    p = ranger("yr_recruiting_hall", "Rangers' recruiting hall", "guild_hall", types=["guild_hall", "rangers", "recruiting"])
    sh = shell(p, 16.0, 11.0, storeys=1, front=[Opening(0.0, kind="door", w=2.0, h=2.6, style="banded")],
               back=[Opening(5.5, kind="door")], room="recruiting_hall")
    y0 = sh.floors[0]
    p.counter(0.0, -2.6, 5.0, 0.8)
    p.desk(-5.0, -2.5, 1.4, 0.7)
    for k in range(3):
        p.bench(-4.5 + k * 4.5, 2.4, 2.4)
    notice_board(p, sh.x0 + 0.25, 0.5, ry=PI / 2)
    ranger_banner(p, 0.0, y0 + 3.6, sh.z0, "+z", w=1.6, h=2.4)
    trophy_horns(p, -3.5, y0 + 3.0, sh.z0, "+z")
    trophy_horns(p, 3.5, y0 + 3.0, sh.z0, "+z")
    p.rack(sh.x1 - 0.5, -1.0, w=2.2, ry=-PI / 2)
    ranger_banner(p, -4.0, y0 + 3.4, sh.oz1, "+z", w=1.0, h=1.8)
    ranger_banner(p, 4.0, y0 + 3.4, sh.oz1, "+z", w=1.0, h=1.8)
    fixtures_lamps(p, sh, 2, kind="brass")
    return p


def yr_bunkhouse():
    p = ranger("yr_bunkhouse", "Rangers' bunkhouse", "barracks", types=["barracks", "rangers"])
    sh = shell(p, 18.0, 9.0, storeys=2, front=[Opening(-6.0, kind="door", style="banded")],
               stair={"x": 7.0, "z": -3.6, "dir": "+z", "w": 1.0}, room="bunk_room")
    y0, y1 = sh.floors
    for lv in (y0, y1):
        with p.level(lv):
            for k in range(5):
                p.bunk(-6.4 + k * 2.4, sh.z0 + 1.1)
            p.chest(-6.4, 2.6)
            p.chest(-2.0, 2.6)
    p.table(1.0, 2.0, 2.4, 0.9)
    p.hearth(sh.x0 + 1.0, 2.6)
    fixtures_lamps(p, sh, 2, kind="brass")
    return p


def yr_quartermaster():
    p = ranger("yr_quartermaster", "Rangers' quartermaster's store", "store", types=["store", "rangers"],
               io=io_rec("Rangers' quartermaster", ["grain", "dried_meat", "rope", "lamp_oil", "cartridges", "boots"],
                         ["caravan_loads"], "counter", cargo=True))
    sh = shell(p, 16.0, 12.0, storeys=1, front=[Opening(-4.0, kind="door", style="banded"),
                                                  Opening(4.0, kind="gate", w=3.0, h=3.0, style="banded")],
               room="store", storey_h=4.6)
    p.counter(-4.0, 2.6, 4.0, 0.8)
    for k in range(4):
        p.shelves(-6.0 + k * 3.6, sh.z0 + 0.35, 3.0, 0.6, 2.4, goods="sacks" if k % 2 else "crates")
    p.sacks(4.0, -1.0, n=8)
    p.crates(1.0, -1.0, n=6)
    p.barrel(6.5, 1.0)
    p.barrel(6.5, 1.8)
    p.barrel(5.8, 1.4)
    with p.fitting("scales"):
        p.box("iron", (-6.0, p.y0 + 0.05, 3.0), (1.0, 0.1, 1.0))
        p.box("iron", (-6.0, p.y0 + 0.8, 2.5), (0.1, 1.5, 0.1))
        p.box("brass", (-6.0, p.y0 + 1.5, 2.6), (0.5, 0.3, 0.1))
    fixtures_lamps(p, sh, 2, kind="brass")
    return p


def pack_frame(p, x, z, ry=0.0):
    """A pack-beast's saddle frame on a trestle."""
    y = p.y0
    with p.fitting("pack frame"):
        c, s = math.cos(ry), math.sin(ry)
        for u in (-0.5, 0.5):
            p.box("oak", (x + c * u, y + 0.45, z - s * u), (0.08, 0.9, 0.7), ry=ry)
        p.box("oak", (x, y + 0.95, z), (1.3, 0.1, 0.12), ry=ry)
        p.box("leather", (x, y + 0.98, z), (0.9, 0.06, 0.8), ry=ry, rot=None)
        for v in (-0.35, 0.35):
            p.box("burlap", (x - s * v, y + 0.7, z - c * v), (0.7, 0.5, 0.25), ry=ry)


def yr_caravan_shed():
    p = ranger("yr_caravan_shed", "Rangers' caravan shed and loading dock", "warehouse", types=["warehouse", "rangers", "caravan"],
               io=io_rec("Rangers' caravan masters", ["caravan_loads"], ["mountain_caravan"], "loading_dock",
                         carrier="pack_train"))
    sh = shell(p, 24.0, 12.0, storeys=1, front=[Opening(-6.0, kind="gate", w=4.0, h=3.6, style="banded"),
                                                  Opening(6.0, kind="gate", w=4.0, h=3.6, style="banded")],
               back=[Opening(0.0, kind="door")], room="caravan_shed", storey_h=5.0, windows=False)
    y0 = sh.floors[0]
    # a loading dock along the back (a raised timber deck with a ramp end), loads ready in the bays
    for s_ in (-1, 1):
        p.box("boards", (s_ * 4.925, y0 + 0.45, sh.z0 + 1.5), (7.45, 0.9, 3.0))
    p.box("boards", (sh.x1 - 2.2, y0 + 0.22, sh.z0 + 1.5), (2.4, 0.45, 3.0))
    with p.level(y0 + 0.9):
        p.crates(-7.0, sh.z0 + 1.2, n=6)
        p.sacks(-3.6, sh.z0 + 1.2, n=4)
        p.crates(4.5, sh.z0 + 1.2, n=4)
    for k in range(6):
        pack_frame(p, -8.0 + k * 3.2, 1.6, ry=0.0)
    p.rack(sh.x0 + 0.5, 2.5, w=2.4, ry=PI / 2)
    notice_board(p, sh.x1 - 0.3, 3.0, ry=-PI / 2)
    # an awning over the yard side of the gates
    p.awning(sh.ox0 + 0.5, sh.oz1, sh.ox1 - 0.5, sh.oz1 + 3.5, y0 + 3.0, y0 + 4.2, role="canvas")
    fixtures_lamps(p, sh, 3)
    return p


def yr_mount_stable():
    p = ranger("yr_mount_stable", "Rangers' pack-beast stable", "stable", types=["stable", "rangers"])
    sh = shell(p, 22.0, 10.0, storeys=1, front=[Opening(0.0, kind="gate", w=3.2, h=3.2, style="banded")],
               room="stable", storey_h=4.2)
    y0 = sh.floors[0]
    p.box("dirt", (0.0, y0 + 0.01, 0.0), (sh.x1 - sh.x0 - 0.2, 0.02, sh.z1 - sh.z0 - 0.2), collide=False)
    for k in range(5):
        x = sh.x0 + 2.0 + k * 4.2
        if abs(x) < 2.4:
            continue
        p.pen(x - 1.9, sh.z0 + 0.2, x + 1.9, sh.z0 + 3.8, h=1.3, gate_side="front")
        p.trough(x, sh.z0 + 0.6, w=1.4)
    p.sacks(-1.4, sh.z0 + 1.0, n=4)
    p.rack(sh.x1 - 0.5, 0.0, w=2.4, ry=-PI / 2)
    return p


def yr_muster_gate():
    p = ranger("yr_muster_gate", "Rangers' muster gate", "gatehouse", types=["gatehouse", "rangers"])
    W, D = 16.0, 6.0
    p.ground_slab(-W / 2, -D / 2, W / 2, D / 2, h=0.2, role="plinth")
    y0 = p.y0
    for s in (-1, 1):
        cx = s * 5.0
        p.rect_walls(cx - 2.8, -D / 2 + 0.2, cx + 2.8, D / 2 - 0.2, 6.0, t=0.5, sides={
            "front": [Opening(1.0 * s, kind="door", w=1.1, h=2.3, style="banded")]})
        p.roof_flat(cx - 3.0, -D / 2, cx + 3.0, D / 2, y0 + 6.0, parapet=0.8)
        p.room(f"tower_{'w' if s < 0 else 'e'}", cx - 2.5, -D / 2 + 0.5, cx + 2.5, D / 2 - 0.5, y0, y0 + 5.98, fixtures=1)
        p.bunk(cx - 1.2 * s, -1.4)
        ranger_banner(p, cx, y0 + 5.4, D / 2 - 0.2, "+z", w=1.2, h=2.0)
    p.box("wall", (0.0, y0 + 5.0, 0.0), (4.8, 1.6, D - 0.8))
    p.wall((-2.2, 0.0), (2.2, 0.0), 4.2, t=0.18, role="oak", openings=[Opening(0.0, kind="gate", w=3.8, h=3.8,
                                                                                    style="banded")])
    for s in (-1, 1):
        sconce(p, s * 2.6, y0 + 3.8, D / 2 - 0.2, "+z", kind="brass")
    return p


def yr_infirmary():
    p = ranger("yr_infirmary", "Rangers' infirmary", "infirmary", types=["infirmary", "rangers"])
    sh = shell(p, 12.0, 9.0, storeys=1, front=[Opening(-3.0, kind="door")], room="infirmary")
    for k in range(4):
        p.bed(-4.4 + k * 2.2, sh.z0 + 1.2)
    p.table(3.0, 2.0, 1.8, 0.8)
    p.shelves(sh.x1 - 0.3, 0.0, 2.4, 0.4, 1.8, ry=-PI / 2, goods="jars")
    jars(p, 2.4, 2.0, n=3, y=p.y0 + 0.8, s=0.4, lid=True)
    fixtures_lamps(p, sh, 2, kind="brass")
    return p


# ----------------------------------------------------------------------------------------------------------------------
# yuni-works
# ----------------------------------------------------------------------------------------------------------------------
def tank(p, x, z, r=2.0, h=4.0, role="awhite", ladder=True):
    """An Ancient white tank re-used (or a riveted Yuni tank): a drum on a ring footing, a cone roof, a cage ladder."""
    y = p.y0
    with p.fitting("tank"):
        p.cyl("concrete", x, y, z, r + 0.3, 0.3, n=24)
        p.cyl(role, x, y + 0.3, z, r, h, n=24)
        p.lathe(role, [(0.0, 0.0), (r, 0.0), (r * 0.15, r * 0.3), (0.0, r * 0.32)], x, y + 0.3 + h, z, n=24)
        for k in range(3):
            p.mb.add_torus("dsteel", r + 0.02, 0.04, n_maj=28, n_min=4, rot=np.eye(3) if False else rot_x(0.0),
                           offset=(x, y + 0.3 + (k + 1) * h / 4, z))
        if ladder:
            p.tube("iron", (x + r + 0.15, y + 0.3, z - 0.2), (x + r + 0.15, y + 0.3 + h + 0.4, z - 0.2), 0.03)
            p.tube("iron", (x + r + 0.15, y + 0.3, z + 0.2), (x + r + 0.15, y + 0.3 + h + 0.4, z + 0.2), 0.03)
            for k in range(int(h / 0.4)):
                p.box("iron", (x + r + 0.15, y + 0.5 + k * 0.4, z), (0.03, 0.03, 0.4), collide=False)


def column_still(p, x, z, h=9.0, r=0.6):
    """The fractionating still: a riveted column on a firebox, side draws to coolers, the vapour line."""
    y = p.y0
    with p.fitting("column still"):
        p.box("cut", (x, y + 0.7, z), (2.2, 1.4, 2.2))
        p.box("iron", (x, y + 0.6, z + 1.11), (0.7, 0.6, 0.04), collide=False)
        p.cyl("copper", x, y + 1.4, z, r, h, n=16)
        for k in range(5):
            yy = y + 2.4 + k * (h - 2.0) / 5
            p.mb.add_torus("dsteel", r + 0.02, 0.05, n_maj=20, n_min=4, rot=rot_x(0.0), offset=(x, yy, z))
            p.tube("copper", (x + r, yy, z), (x + r + 1.6, yy - 0.5, z), 0.06)
        p.lathe("copper", [(0.0, 0.0), (r, 0.0), (r * 0.6, 0.4), (0.12, 0.7), (0.0, 0.72)], x, y + 1.4 + h, z, n=16)
        p.tube("copper", (x, y + 2.1 + h, z), (x - 2.0, y + 2.6 + h, z), 0.1)
        p.tube("copper", (x - 2.0, y + 2.6 + h, z), (x - 2.0, y + 2.6, z), 0.1)


def drums(p, x, z, n=6, role="rust"):
    y = p.y0
    with p.fitting("drums"):
        for k in range(n):
            dx, dz = (k % 3) * 0.66, (k // 3) * 0.66
            p.cyl(role if k % 2 else "painted", x + dx, y, z + dz, 0.3, 0.88, n=12)
            p.cyl("dsteel", x + dx, y + 0.88, z + dz, 0.31, 0.03, n=12, collide=False)


def yw_still_house():
    p = works("yw_still_house", "Petrol still-house", "workshop",
              io_rec("Petrol distillers", ["crude_oil", "coal"], ["petrol", "kerosene", "lamp_oil", "tar"], "column_still",
                     hazard="fire"))
    sh = shell(p, 22.0, 14.0, storeys=1, front=[Opening(-6.0, kind="gate", w=3.4, h=3.4, style="banded"),
                                                  Opening(6.0, kind="door")], room="still_house", storey_h=7.0,
               roof="flat")
    y0 = sh.floors[0]
    for k, x in enumerate((-5.0, 3.0)):
        column_still(p, x, -2.6, h=4.2 if k else 4.6, r=0.55)
    for k in range(3):
        p.vat(-8.0 + k * 2.0, 3.4, r=0.6, h=1.0)
    drums(p, 6.0, 2.6, n=6)
    p.counter(8.4, -4.5, 3.0, 0.7)
    p.rack(sh.x0 + 0.5, -3.0, w=2.0, ry=PI / 2)
    # a stencilled band over the door: the Ancient hazard stripe re-painted
    p.box("hazard", (0.0, y0 + 4.5, sh.oz1 + 0.04), (sh.ox1 - sh.ox0 - 2.0, 0.4, 0.06), collide=False)
    fixtures_lamps(p, sh, 3)
    return p


def yw_tank_farm():
    p = works("yw_tank_farm", "Petrol tank farm and pump house", "warehouse",
              io_rec("Petrol storemen", ["petrol", "kerosene"], ["petrol", "kerosene"], "pump", store=True),
              types=["warehouse", "works", "fuel"])
    W, D = 28.0, 20.0
    p.ground_slab(-W / 2, -D / 2, W / 2, D / 2, h=0.15, role="gravel")
    y0 = p.y0
    # the pump house in front
    p.rect_walls(-3.5, D / 2 - 6.0, 3.5, D / 2 - 0.4, 3.6, t=0.35, sides={
        "front": [Opening(-1.2, kind="door", style="banded"), Opening(1.6, kind="window", w=1.2, h=1.0, sill=1.2)]})
    p.roof_flat(-3.7, D / 2 - 6.2, 3.7, D / 2 - 0.2, y0 + 3.6, parapet=0.3)
    p.room("pump_house", -3.15, D / 2 - 5.65, 3.15, D / 2 - 0.75, y0, y0 + 3.58, fixtures=1)
    with p.fitting("pump"):
        p.box("painted", (1.2, y0 + 0.5, D / 2 - 3.6), (1.4, 1.0, 0.8))
        p.cyl("dsteel", 0.3, y0 + 0.5, D / 2 - 3.6, 0.3, 0.4, n=12)
    p.counter(-1.6, D / 2 - 4.8, 2.0, 0.6)
    sconce(p, -2.0, y0 + 2.6, D / 2 - 5.65, "+z")
    # four tanks behind in a bund wall, pipes to the pump house
    for k, (x, z) in enumerate(((-9.0, -5.0), (-3.0, -5.0), (3.0, -5.0), (9.0, -5.0))):
        tank(p, x, z, r=2.4, h=4.6 if k % 2 else 5.4, role="awhite" if k < 2 else "rust")
        p.tube("dsteel", (x, y0 + 0.6, z + 2.4), (x * 0.3, y0 + 0.6, D / 2 - 6.0), 0.1)
    for (a, b) in (((-W / 2 + 0.3, -D / 2 + 0.3), (W / 2 - 0.3, -D / 2 + 0.3)),
                   ((-W / 2 + 0.3, -D / 2 + 0.3), (-W / 2 + 0.3, 0.0)), ((W / 2 - 0.3, -D / 2 + 0.3), (W / 2 - 0.3, 0.0)),
                   ((-W / 2 + 0.3, 0.0), (-5.0, 0.0)), ((5.0, 0.0), (W / 2 - 0.3, 0.0))):
        p.wall(a, b, 1.2, t=0.4, role="concrete")
    drums(p, 6.0, D / 2 - 4.0, n=9)
    return p


def stamp_battery(p, x, z, n=5):
    y = p.y0
    with p.fitting("stamp battery"):
        p.box("oak", (x, y + 0.5, z), (n * 0.5 + 0.6, 1.0, 1.2))
        for s in (-1, 1):
            p.box("oak", (x + s * (n * 0.25 + 0.3), y + 2.8, z), (0.35, 5.6, 0.35))
        p.box("oak", (x, y + 5.4, z), (n * 0.5 + 1.0, 0.35, 0.35))
        p.mb.add_cylinder("dsteel", 0.12, 0.12, n * 0.5 + 1.2, n_seg=10, center=(x, y + 4.6, z + 0.4), rot=rot_z(PI / 2))
        for k in range(n):
            sx = x - n * 0.25 + 0.25 + k * 0.5
            p.tube("steel", (sx, y + 1.3 + (k % 2) * 0.25, z), (sx, y + 5.2, z), 0.06)
            p.cyl("iron", sx, y + 1.0 + (k % 2) * 0.25, z, 0.13, 0.35, n=10)
        p.mb.add_cylinder("iron", 0.9, 0.9, 0.2, n_seg=20, center=(x + n * 0.25 + 0.9, y + 4.6, z + 0.4), rot=rot_z(PI / 2))


def yw_stamp_mill():
    p = works("yw_stamp_mill", "Rare-earth works: the stamp mill", "workshop",
              io_rec("Rare-earth millers", ["monazite_ore", "water"], ["crushed_ore"], "stamp_battery"),
              types=["workshop", "works", "mill"], state="patched")
    sh = shell(p, 20.0, 14.0, storeys=1, front=[Opening(-5.0, kind="gate", w=3.2, h=3.2, style="banded")],
               back=[Opening(6.0, kind="door")], room="stamp_mill", storey_h=7.0)
    y0 = sh.floors[0]
    stamp_battery(p, -3.0, -3.0, n=5)
    stamp_battery(p, 4.0, -3.0, n=5)
    with p.fitting("ore bin"):
        p.box("boards", (-2.5, y0 + 1.4, sh.z0 + 0.9), (12.0, 2.8, 1.2))
    for k in range(3):
        p.box("rock", (-6.0 + k * 0.9, y0 + 0.25, 3.0), (0.8, 0.5, 0.7), ry=0.3 * k)
    p.sacks(5.0, 3.2, n=6)
    with p.fitting("shaking table"):
        p.box("oak", (6.5, y0 + 0.8, 0.8), (3.0, 0.1, 1.4), rot=rot_z(0.05))
        for u in (-1.3, 1.3):
            p.box("oak", (6.5 + u, y0 + 0.4, 0.8), (0.12, 0.8, 1.2))
    fixtures_lamps(p, sh, 3)
    return p


def yw_leach_house():
    p = works("yw_leach_house", "Rare-earth works: the leach house", "workshop",
              io_rec("Rare-earth leachers", ["crushed_ore", "acid", "lime"], ["rare_earth_oxide", "thorium_slag"], "leach_vats",
                     hazard="acid"), types=["workshop", "works", "chemical"], state="patched")
    sh = shell(p, 20.0, 12.0, storeys=1, front=[Opening(0.0, kind="door", w=1.6, h=2.6, style="banded")],
               room="leach_house", storey_h=5.0)
    y0 = sh.floors[0]
    for k in range(4):
        p.vat(-6.6 + k * 4.4, -2.8, r=1.2, h=1.4)
    for k in range(3):
        x = -4.4 + k * 4.4
        p.tube("ceramicw", (x - 2.0, y0 + 1.5, -2.8), (x + 2.0, y0 + 1.5, -2.8), 0.08)
    p.kiln(sh.x1 - 1.8, 2.6, r=1.0, h=2.2)
    jars(p, -6.0, 3.6, n=5, y=y0, s=0.8)
    p.counter(-1.0, 3.6, 3.0, 0.7)
    with p.fitting("acid carboys"):
        for k in range(4):
            p.sphere("glaze", (2.8 + k * 0.7, y0 + 0.35, 4.3), 0.33, n=12)
            p.box("oak", (2.8 + k * 0.7, y0 + 0.2, 4.3), (0.6, 0.4, 0.6))
    fixtures_lamps(p, sh, 3)
    return p


def cupola(p, x, z, h=7.0):
    y = p.y0
    with p.fitting("cupola furnace"):
        p.box("cut", (x, y + 0.5, z), (2.2, 1.0, 2.2))
        p.cyl("dsteel", x, y + 1.0, z, 0.8, h, r_top=0.7, n=16)
        for k in range(4):
            p.mb.add_torus("iron", 0.82, 0.05, n_maj=20, n_min=4, rot=rot_x(0.0), offset=(x, y + 1.6 + k * h / 4.5, z))
        p.box("rust", (x, y + 1.3, z + 0.95), (0.4, 0.2, 0.6), collide=False)
        p.box("rust", (x, y + 3.0, z + 0.9), (0.6, 0.6, 0.3), collide=False)


def yw_foundry():
    p = works("yw_foundry", "The foundry", "workshop",
              io_rec("Founders", ["pig_iron", "scrap", "coke", "sand"], ["castings", "pump_bodies", "stove_plates"], "cupola"),
              types=["workshop", "works", "foundry"], state="patched")
    sh = shell(p, 26.0, 16.0, storeys=1, front=[Opening(-6.0, kind="gate", w=4.0, h=4.0, style="banded"),
                                                  Opening(7.0, kind="door")], room="foundry", storey_h=8.5)
    y0 = sh.floors[0]
    cupola(p, -7.0, -4.2, h=8.0)
    p.furnace(-2.0, -5.0, w=2.0, d=1.8, h=2.0)
    # the casting floor: sand flasks in rows, a ladle on the crane
    for r in range(2):
        for k in range(5):
            x, z = 0.0 + k * 1.8, -0.5 + r * 2.2
            with p.fitting("flask"):
                p.box("dsteel", (x, y0 + 0.25, z), (1.2, 0.5, 0.9))
                p.box("dirt", (x, y0 + 0.505, z), (1.05, 0.01, 0.75), collide=False)
    with p.fitting("crane and ladle"):
        for z in (sh.z0 + 0.4, sh.z1 - 0.4):
            p.box("painted", (0.0, y0 + 7.0, z), (sh.x1 - sh.x0, 0.4, 0.3), collide=False)
        p.box("hazard", (-3.0, y0 + 7.4, 0.0), (0.6, 0.5, sh.z1 - sh.z0 - 0.8), collide=False)
        p.tube("iron", (-3.0, y0 + 7.0, -1.0), (-3.0, y0 + 3.2, -1.0), 0.03)
        p.lathe("dsteel", [(0.0, 0.0), (0.45, 0.0), (0.55, 0.7), (0.0, 0.7)], -3.0, y0 + 2.4, -1.0, n=14)
    p.anvil(9.0, -4.0)
    p.rack(sh.x1 - 0.5, 0.0, w=2.6, ry=-PI / 2)
    p.sacks(-10.0, 4.6, n=6)
    fixtures_lamps(p, sh, 4)
    return p


def rolling_mill(p, x, z):
    y = p.y0
    with p.fitting("rolling mill"):
        for s in (-1, 1):
            p.box("dsteel", (x, y + 1.0, z + s * 0.7), (1.0, 2.0, 0.3))
        for k in range(2):
            p.mb.add_cylinder("steel", 0.25, 0.25, 1.4, n_seg=16, center=(x, y + 0.9 + k * 0.52, z), rot=rot_x(PI / 2))
        p.mb.add_cylinder("iron", 0.8, 0.8, 0.15, n_seg=20, center=(x, y + 1.2, z + 1.2), rot=rot_x(PI / 2))
        p.box("oak", (x + 1.6, y + 0.45, z), (2.0, 0.9, 1.0))
        p.box("oak", (x - 1.6, y + 0.45, z), (2.0, 0.9, 1.0))


def yw_rolling_shed():
    p = works("yw_rolling_shed", "The smiths' rolling shed", "workshop",
              io_rec("Smiths and rollers", ["castings", "copper", "coal"], ["sheet", "wire", "bar", "nails"], "rolling_mill"),
              types=["workshop", "works", "smithy"], state="replaced")
    sh = shell(p, 20.0, 12.0, storeys=1, front=[Opening(-5.0, kind="gate", w=3.2, h=3.2, style="banded"),
                                                  Opening(5.0, kind="door")], room="rolling_shed", storey_h=5.0)
    rolling_mill(p, -2.0, -2.4)
    p.forge(sh.x1 - 2.0, sh.z0 + 1.6)
    p.anvil(sh.x1 - 3.6, sh.z0 + 2.6)
    with p.fitting("wire drawing bench"):
        p.box("oak", (2.5, p.y0 + 0.45, 2.8), (4.0, 0.9, 0.8))
        p.mb.add_cylinder("iron", 0.4, 0.4, 0.3, n_seg=16, center=(4.2, p.y0 + 1.2, 2.8), rot=np.eye(3) if False else rot_x(0.0))
    with p.fitting("bar stock"):
        for k in range(8):
            p.box("iron", (-7.5, p.y0 + 0.1 + k * 0.08, 2.0 + (k % 2) * 0.05), (3.0, 0.06, 0.06), collide=False)
    p.crates(-7.0, -4.0, n=4)
    fixtures_lamps(p, sh, 2, kind="brass")
    return p


def cell_bench(p, x, z, n=6):
    """An assembly bench of energy cells: ceramic cases in a row, copper straps, a box of plates."""
    y = p.y0
    with p.fitting("cell bench"):
        p.box("oak", (x, y + 0.45, z), (2.6, 0.9, 0.9))
        for k in range(n):
            cx = x - 1.05 + k * 0.42
            p.box("ceramicw", (cx, y + 1.05, z), (0.3, 0.3, 0.3))
            p.box("copper", (cx, y + 1.21, z - 0.08), (0.06, 0.02, 0.06), collide=False)
            p.box("brass", (cx, y + 1.21, z + 0.08), (0.06, 0.02, 0.06), collide=False)
        p.box("copper", (x, y + 1.24, z - 0.08), (2.3, 0.015, 0.03), collide=False)


def charging_rack(p, x, z, ry=0.0, rows=4, cols=6):
    y = p.y0
    with p.fitting("charging rack"):
        p.box("dsteel", (x, y + 1.1, z), (cols * 0.4 + 0.3, 2.2, 0.6), ry=ry)
        c, s = math.cos(ry), math.sin(ry)
        for r in range(rows):
            for k in range(cols):
                u = -cols * 0.2 + 0.2 + k * 0.4
                p.box("ceramicw" if (r + k) % 3 else "plastic", (x + c * u + s * 0.32, y + 0.35 + r * 0.5, z - s * u + c * 0.32),
                      (0.3, 0.32, 0.2), ry=ry, collide=False)
        p.box("copper", (x + s * 0.43, y + 2.05, z + c * 0.43), (cols * 0.4, 0.06, 0.04), ry=ry, collide=False)


def yw_cell_works():
    p = works("yw_cell_works", "The energy-cell works", "workshop",
              io_rec("Cell makers", ["lead", "copper", "acid", "rare_earth_oxide", "ceramic_cases"], ["energy_cells"],
                     "cell_bench", power="vault"), types=["workshop", "works", "electric"], state="kept", wealth=0.65)
    sh = shell(p, 22.0, 13.0, storeys=1, front=[Opening(-4.0, kind="door", w=1.6, h=2.6, style="banded")],
               back=[Opening(7.0, kind="door")], room="cell_works", storey_h=5.0)
    y0 = sh.floors[0]
    for r in range(2):
        for k in range(3):
            cell_bench(p, -6.0 + k * 4.4, -2.6 + r * 2.6)
    for k in range(3):
        p.vat(sh.x1 - 1.4, -4.0 + k * 2.0, r=0.6, h=1.0)
    p.shelves(sh.x0 + 0.35, 2.6, 3.0, 0.6, 2.2, ry=PI / 2, goods="crates")
    # a bus bar and cable tray along the back wall from the Vault feed
    p.box("copper", (0.0, y0 + 3.6, sh.z0 + 0.12), (sh.x1 - sh.x0 - 1.0, 0.08, 0.04), collide=False)
    p.box("grate", (0.0, y0 + 4.0, sh.z0 + 0.3), (sh.x1 - sh.x0 - 1.0, 0.05, 0.45), collide=False)
    fixtures_lamps(p, sh, 4)
    return p


def yw_charging_house():
    p = works("yw_charging_house", "The cell charging house (on the Vault's feed)", "warehouse",
              io_rec("Cell chargers", ["energy_cells", "vault_power"], ["charged_cells"], "charging_rack", power="vault"),
              types=["warehouse", "works", "electric"], state="kept", wealth=0.65)
    sh = shell(p, 16.0, 11.0, storeys=1, front=[Opening(0.0, kind="door", style="banded")], room="charging_house",
               storey_h=4.6)
    y0 = sh.floors[0]
    for k in range(3):
        charging_rack(p, -5.0 + k * 5.0, sh.z0 + 0.6)
    for k in range(2):
        charging_rack(p, -2.5 + k * 5.0, 1.8, ry=PI)
    with p.fitting("switchboard"):
        p.box("slab", (sh.x1 - 0.4, y0 + 1.2, 2.6), (0.3, 2.4, 2.0))
        for k in range(6):
            p.box("brass", (sh.x1 - 0.6, y0 + 0.8 + (k % 3) * 0.5, 2.0 + (k // 3) * 1.2), (0.12, 0.2, 0.08), collide=False)
    fixtures_lamps(p, sh, 3)
    return p


def yw_works_office():
    p = works("yw_works_office", "The works office and weighbridge", "office",
              io_rec("Works clerks", ["delivery_notes"], ["tallies"], "weighbridge"), types=["office", "works"],
              state="replaced")
    sh = shell(p, 9.0, 7.0, storeys=1, front=[Opening(-1.5, kind="door", style="banded"),
                                                Opening(2.2, kind="window", w=1.4, h=1.0, sill=1.0)], room="works_office")
    p.desk(-2.0, -1.6, 1.4, 0.7)
    p.shelves(sh.x1 - 0.3, -0.5, 2.0, 0.4, 2.0, ry=-PI / 2, goods="ledgers")
    with p.fitting("weighbeam"):
        p.box("iron", (2.0, p.y0 + 1.1, 1.8), (0.1, 2.2, 0.1))
        p.box("brass", (2.0, p.y0 + 1.9, 1.6), (1.2, 0.06, 0.06))
    # the weighbridge plate in front of the window
    p.box("dsteel", (3.0, 0.08, sh.oz1 + 3.2), (3.2, 0.16, 5.6))
    p.box("hazard", (3.0, 0.165, sh.oz1 + 0.45), (3.2, 0.01, 0.12), collide=False)
    fixtures_lamps(p, sh, 1, kind="brass")
    return p


import numpy as np  # noqa: E402  (used by the torus rotation helpers above)

PACKS = {
    "yuni-rangers": ("Yuni city: the Rangers' compound", [yr_recruiting_hall, yr_bunkhouse, yr_quartermaster, yr_caravan_shed,
                                                          yr_mount_stable, yr_muster_gate, yr_infirmary]),
    "yuni-works": ("Yuni city: the industrial quarter", [yw_still_house, yw_tank_farm, yw_stamp_mill, yw_leach_house,
                                                          yw_foundry, yw_rolling_shed, yw_cell_works, yw_charging_house,
                                                          yw_works_office]),
}


def main() -> None:
    dry = "--dry" in sys.argv
    only = [a.split("=", 1)[1] for a in sys.argv if a.startswith("--pack=")]
    for pack, (title, fns) in PACKS.items():
        if only and pack not in only:
            continue
        pieces = [fn() for fn in fns]
        if dry:
            for p in pieces:
                d = p.compile()
                tris = sum(len(pr["idx"]) // 3 for pr in d["prims"])
                print(f"  {pack:<13} {p.key:<22} {tris:>7} tris  moved={len(d['meta'].get('laneMoved', []))}")
            continue
        K.write_pack(pack, pieces, title=title, culture="yuni")


if __name__ == "__main__":
    main()
