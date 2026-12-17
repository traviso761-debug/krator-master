#!/usr/bin/env python3
"""
godot/tools/build_native_civic_orders.py -- the `civic-orders` native building pack: the Order's radio rooms, the Voth
lab that hunts the Order's lost radio, the Geomancers' two seats and Ys's missing legations.

Pieces (one placeable prototype each, built on godot/tools/_native_building_kit.py):
  * voth_artificer_vault      (voth)      Tzintzun's reverse-engineering lab in the Voth Sun-Precinct: the artificers'
        workshop, the Ordinators' guard room, and the vault where the captured Voth chapter radio sits caged on its test
        bench under a test-chirp mast (Ruling #89; MONASTERY-NETWORK-SCOPE s3.2 HM-19; ESPIONAGE-DIPLOMACY-SCOPE s2.1).
  * ord_whisper_cell          (order)     the sealed inner cipher cell: windowless, one door, the ~180 kg console
        transceiver, the cipher desk and the energy cells (Ruling #89; KEEPWELL-SCOPE s3; core/hall the whisper cell).
        A room-piece for inside a chapterhouse: meta `fitsIn` gives its lot in port_order_chapterhouse and
        dalab_chapterhouse (the reading hall's back corner; both chapterhouses share the plan).
  * tal_keepwell_chapterhouse (talia)     HM-10 Keepwell in little, in its three registers: the Talei gate range and
        loggia, the Order's drum scriptorium under its terracotta cone and lantern, the Oidong switchboard tower (the whisper
        cell at its foot, the cipher watch room above, one stair, one door, a chorten finial hiding the aerial).
  * dil_library_chapterhouse  (dilihan)   HM-13 Dilihan: the two-storey library and reading room on a courtyard, the Cut
        relay tower with its whisper cell.
  * geo_locus_master_dome     (locus)     GH-01 the Geomancer Technate's primary seat: the master dome over the master
        cracking stills and the caged Starfish drill-string vault, the fireclay retort wing (GEOMANCER-SCOPE s1.1).
  * geo_shell_northern_hq     (locus)     GH-10 the secondary northern seat at Shell: a walled compound with the HQ, the
        bit-redressing shop, the cracking-still house, a crude tank and a derrick (GEOMANCER-SCOPE s1.1, Ruling #82).
  * ys_legation_dilihan       (dilihan)   Ys Foreign Quarter: the Dilihan legation (ALL-BUILDS-REBUILD-PLAN Ys; Ruling #111)
  * ys_legation_hetanini      (islanders) Ys Foreign Quarter: the exiled Hetanini king's legation, a western rumah on piles
        under a horned saddle roof (LORE s6.12; Ruling #111)
  * ys_protecting_power_chancery (hykkousoi) Ys: the League's neutral Protecting-Power chancery (Ruling #111 Tier C)
The four Ys legations already laid in godot/ys/ys_town.gd (Voth, Iziz, Iron Republic, Kautoa) are not rebuilt.

Run:  python godot/tools/build_native_civic_orders.py [--dry]
"""
from __future__ import annotations

import dataclasses
import json
import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _native_building_kit import Opening, Piece, style  # noqa: E402

PI = math.pi
TAU = 2 * PI
PACK = "civic-orders"


# ----------------------------------------------------------------------------------------------------------------------
# materials (custom roles go through the kernel's preset spec so they bake like the culture sets)
# ----------------------------------------------------------------------------------------------------------------------
def mat_set(p: Piece, roles: dict) -> None:
    for role, (lib, tint, keep, tile, res) in roles.items():
        p.add_mat(role, K._spec_from(p.style.culture, role, K._m(lib, tint, keep, tile, res=res)))


ORDER_MATS = {
    "wall": ("earth.banco", (0.78, 0.60, 0.40), 0.6, 2.4, 1024),
    "wall_in": ("plaster", (0.88, 0.84, 0.76), 0.45, 2.0, 1024),
    "band": ("paving.marble_mosaic_tiles", (0.62, 0.74, 1.0), 0.7, 1.2, 512),
    "floor": ("paving.flagstone", (0.62, 0.58, 0.52), 0.7, 2.0, 1024),
    "plinth": ("earth.banco.eroded", (0.52, 0.40, 0.30), 0.6, 2.4, 512),
}
TALIA_EXTRA = {
    "oid_wall": ("plaster.white_stucco_02", (0.96, 0.95, 0.92), 0.55, 2.0, 1024),
    "oid_band": ("band.xanadu.twig", (1.0, 1.0, 1.0), 0.9, 1.0, 512),
    "order_wall": ("earth.banco", (0.72, 0.42, 0.26), 0.6, 2.4, 1024),
    "order_band": ("paving.marble_mosaic_tiles", (0.62, 0.74, 1.0), 0.7, 1.2, 512),
    "granite": ("rock.granite.tor", (0.70, 0.70, 0.70), 0.8, 2.4, 512),
    "oid_frame": ("wood.lacquer", (0.16, 0.12, 0.10), 0.6, 1.2, 512),
}
LOCUS_MATS = {
    "wall": ("earth.banco", (0.56, 0.41, 0.29), 0.6, 2.4, 1024),
    "wall_in": ("earth.banco.eroded.b", (0.66, 0.52, 0.38), 0.6, 2.4, 1024),
    "plinth": ("rock.laterite", (0.70, 0.46, 0.34), 0.75, 2.4, 1024),
    "trim": ("earth.adobe", (0.80, 0.62, 0.40), 0.6, 2.0, 512),
    "band": ("plaster.ochre", (0.84, 0.62, 0.34), 0.4, 1.6, 512),
    "roof": ("earth.banco", (0.66, 0.34, 0.20), 0.6, 2.4, 1024),
    "timber": ("wood.toron", (0.42, 0.30, 0.20), 0.65, 1.6, 512),
    "floor": ("earth.floor.packed", (0.64, 0.50, 0.38), 0.7, 2.0, 1024),
    "paving": ("paving.flagstone", (0.66, 0.58, 0.48), 0.75, 2.0, 1024),
}
ISLANDER_MATS = {
    "wall": ("wood.tarred", (0.42, 0.36, 0.30), 0.7, 1.6, 1024),
    "wall_in": ("wood.weathered_brown_planks", (0.56, 0.44, 0.32), 0.7, 1.6, 1024),
    "plinth": ("rock.island.wet", (0.56, 0.54, 0.50), 0.8, 2.0, 512),
    "trim": ("wood.painted", (0.86, 0.84, 0.78), 0.55, 1.2, 512),
    "band": ("wood.painted", (0.62, 0.12, 0.10), 0.55, 1.2, 512),
    "roof": ("roof.thatch", (0.17, 0.15, 0.13), 0.3, 2.0, 1024),
    "timber": ("wood.carved.reddish", (0.56, 0.22, 0.16), 0.6, 1.2, 512),
    "plank": ("wood.tarred.b", (0.50, 0.42, 0.34), 0.7, 1.6, 512),
    "floor": ("weave.matting.palm", (0.78, 0.68, 0.48), 0.7, 1.4, 1024),
    "fabric": ("cloth.rug.wool", (0.60, 0.14, 0.12), 0.75, 1.2, 512),
}
FLAG_DIL = {"flag": ("cloth.canvas", (0.88, 0.46, 0.16), 0.6, 1.5, 512)}
FLAG_HYK = {"flag": ("cloth.canvas", (0.24, 0.62, 0.60), 0.6, 1.5, 512)}
VOTH_EXTRA = {"fret": ("stucco.voth.fret", (0.86, 0.80, 0.70), 0.85, 1.2, 512)}


def locus_style(**over) -> K.CultureStyle:
    st = dataclasses.replace(K.STYLES["yuni"], culture="locus", palette=("#8A6448", "#A8522E", "#D4A66E"),
                             ornament="laterite pinnacles, toron rows, ochre bands")
    return dataclasses.replace(st, **over)


# ----------------------------------------------------------------------------------------------------------------------
# shared fittings
# ----------------------------------------------------------------------------------------------------------------------
def _at(p: Piece, x: float, y: float, z: float, ry: float):
    R = K.rot_y(ry)

    def at(lx, ly, lz):
        q = R @ np.array([lx, ly, lz])
        return (x + float(q[0]), y + ly, z + float(q[2]))
    return at, R


def radio_console(p: Piece, x: float, z: float, ry: float = 0.0, y=None, w: float = 2.4) -> None:
    """The Order's salvaged pre-Cataclysm console transceiver (~180 kg, Ruling #89): a steel cabinet against the wall
    (back = local -z), three bronze faceplates with knobs and dial glasses, the valve shelf, the operator's ledge, the
    morse key and the log. (x, z): the middle of its 1.15 m deep footprint."""
    y = p._y(y)
    at, R = _at(p, x, y, z, ry)
    with p.fitting("radio_console"):
        zc = -0.575 + 0.3                                       # cabinet centre (0.6 deep against the wall)
        p.box("metal", at(0, 0.05, zc), (w, 0.1, 0.62), ry=ry)
        p.box("metal", at(0, 1.05, zc), (w - 0.06, 1.9, 0.6), ry=ry)
        p.box("bronze", at(0, 2.04, zc), (w, 0.08, 0.64), ry=ry, chamfer=True, collide=False)
        zf = zc + 0.3
        for k in (-1, 0, 1):
            lx = k * w * 0.31
            p.box("bronze", at(lx, 1.2, zf + 0.01), (0.66, 0.6, 0.02), ry=ry, collide=False)
            p.box("glaze", at(lx, 1.38, zf + 0.025), (0.42, 0.12, 0.012), ry=ry, collide=False)
            for dx in (-0.18, 0.0, 0.18):
                p.tube("metal", at(lx + dx, 1.1, zf + 0.02), at(lx + dx, 1.1, zf + 0.075), 0.04, n=8)
        p.box("bronze", at(0, 1.62, zf + 0.07), (w - 0.2, 0.04, 0.14), ry=ry, collide=False)
        for k in range(5):
            q = at(-0.84 + 0.42 * k, 1.64, zf + 0.07)
            p.cyl("glaze", q[0], q[1], q[2], 0.045, 0.22, n=8, collide=False)
        p.box("plank", at(0, 0.765, zf + 0.275), (w - 0.04, 0.05, 0.55), ry=ry, chamfer=True)
        for s in (-1, 0, 1):
            p.box("plank", at(s * (w / 2 - 0.06), 0.37, zf + 0.275), (0.06, 0.74, 0.5), ry=ry, collide=False)
        p.box("bronze", at(-0.35, 0.81, zf + 0.3), (0.2, 0.04, 0.12), ry=ry, chamfer=True, collide=False)
        p.box("fabric", at(0.45, 0.80, zf + 0.3), (0.34, 0.03, 0.24), ry=ry, collide=False)


def energy_cells(p: Piece, x: float, z: float, ry: float = 0.0, y=None, w: float = 1.4, d: float = 0.5, n: int = 3) -> None:
    """A rack of Ancient energy cells (the console's upkeep, 1 lot a year): back against the wall (local -z)."""
    y = p._y(y)
    at, R = _at(p, x, y, z, ry)
    with p.fitting("energy_cells"):
        for s in (-1, 1):
            p.box("timber", at(s * (w / 2 - 0.03), 0.75, 0), (0.06, 1.5, d), ry=ry, collide=False)
        m = int((w - 0.2) / 0.22)
        for k in range(n):
            yy = 0.08 + k * 0.5
            p.box("plank", at(0, yy, 0), (w, 0.04, d), ry=ry, collide=False)
            for i in range(m):
                lx = -w / 2 + 0.2 + i * 0.22
                p.box("metal", at(lx, yy + 0.14, 0), (0.17, 0.24, 0.3), ry=ry, collide=False)
                p.box("bronze", at(lx, yy + 0.275, 0.06), (0.04, 0.03, 0.04), ry=ry, collide=False)
        p._collide_box(at(0, 0.75, 0), (w, 1.5, d), R)


def cipher_desk(p: Piece, x: float, z: float, ry: float = 0.0, y=None) -> None:
    """The cipher brothers' desk with the codebook pigeonholes behind it (back = local -z)."""
    y = p._y(y)
    at, _ = _at(p, x, y, z, ry)
    p.desk(x, z, 1.4, 0.7, ry=ry, y=y)
    q = at(0, 0, -0.2)
    with p.fitting("codebooks"):
        p.box("plank", at(0, 1.35, -0.28), (1.3, 0.9, 0.12), ry=ry, collide=False)
        for i in range(5):
            p.box("hide", at(-0.5 + 0.25 * i, 1.12, -0.25), (0.06, 0.26, 0.16), ry=ry + 0.05 * i, collide=False)
    _ = q


def drill_rack(p: Piece, x: float, z: float, ry: float = 0.0, y=None, L: float = 4.0, rows: int = 3) -> None:
    """Starfish rotary drill-strings racked on trestles (lengths along local x), carbide bits at their ends."""
    y = p._y(y)
    at, R = _at(p, x, y, z, ry)
    with p.fitting("drill_rack"):
        for s in (-1, 1):
            p.box("timber", at(s * (L / 2 - 0.3), 0.55, 0), (0.12, 1.1, 0.7), ry=ry, collide=False)
        for k in range(rows):
            yy = 0.3 + 0.36 * k
            p.box("timber", at(0, yy - 0.06, 0), (L - 0.4, 0.05, 0.08), ry=ry, collide=False)
            for j in range(4):
                lz = -0.24 + 0.16 * j
                p.tube("metal", at(-L / 2, yy, lz), at(L / 2, yy, lz), 0.045, n=8)
                b = at(L / 2 + 0.06, yy, lz)
                p.sphere("bronze", b, 0.07, n=6)
        p._collide_box(at(0, 0.6, 0), (L, 1.2, 0.8), R)


def starfish_bit(p: Piece, x: float, z: float, y=None) -> None:
    """The Starfish carbide bit on its stand: five bronze cutting arms round a steel hub."""
    y = p._y(y)
    with p.fitting("starfish_bit"):
        p.cyl("trim", x, y, z, 0.35, 0.8, n=10)
        p.cyl("metal", x, y + 0.8, z, 0.16, 0.35, n=10, collide=False)
        for k in range(5):
            a = k / 5 * TAU
            p.box("bronze", (x + 0.3 * math.sin(a), y + 0.98, z + 0.3 * math.cos(a)), (0.08, 0.1, 0.42), ry=a,
                  chamfer=True, collide=False)


def aerial_mast(p: Piece, x: float, z: float, y: float, h: float) -> None:
    """A slim steel mast (dressed as a lightning rod) with two crossarms and a bronze ball."""
    p.cyl("metal", x, y, z, 0.07, h, r_top=0.035, n=8, collide=False)
    for f, a in ((0.62, 0.0), (0.82, PI / 2)):
        dx, dz = math.cos(a) * 0.7, math.sin(a) * 0.7
        p.tube("metal", (x - dx, y + h * f, z - dz), (x + dx, y + h * f, z + dz), 0.022, n=6)
    p.sphere("bronze", (x, y + h + 0.06, z), 0.1, n=8)


def chorten(p: Piece, x: float, z: float, y: float, s: float = 1.0, role: str = "oid_wall") -> None:
    """A chorten finial (the Order's disguise for the aerial, Ruling #89): stepped base, dome, harmika, ringed spire;
    the aerial rod is its tip."""
    p.box(role, (x, y + 0.3 * s, z), (1.6 * s, 0.6 * s, 1.6 * s))
    p.box(role, (x, y + 0.75 * s, z), (1.2 * s, 0.3 * s, 1.2 * s))
    p.sphere(role, (x, y + 1.25 * s, z), 0.6 * s, scale=(1.0, 0.85, 1.0), n=12)
    p.box("bronze", (x, y + 1.85 * s, z), (0.5 * s, 0.22 * s, 0.5 * s), chamfer=True)
    for k in range(5):
        p.cyl("bronze", x, y + 1.96 * s + k * 0.24 * s, z, (0.26 - 0.035 * k) * s, 0.12 * s, n=10, collide=False)
    p.cyl("bronze", x, y + 3.16 * s, z, 0.07 * s, 0.4 * s, r_top=0.03 * s, n=8, collide=False)
    p.cyl("metal", x, y + 3.5 * s, z, 0.025, 1.4, n=6, collide=False)
    p.sphere("bronze", (x, y + 3.5 * s + 1.45, z), 0.06, n=6)


def pool(p: Piece, x: float, z: float, w: float, d: float, y=None, role: str = "trim", h: float = 0.4) -> None:
    """A still pool in a stone kerb."""
    p.pit(x, z, w, d, h=h, y=y, liquid=True, role=role)


def flagpole(p: Piece, x: float, z: float, y: float, h: float, flag_w: float = 1.6, flag_h: float = 1.0) -> None:
    p.cyl("timber", x, y, z, 0.07, h, r_top=0.05, n=8, collide=False)
    p.sphere("bronze", (x, y + h + 0.05, z), 0.09, n=6)
    yt = y + h - 0.15
    p.quad("flag", [(x + 0.06, yt - flag_h, z), (x + 0.06 + flag_w, yt - flag_h + 0.08, z),
                    (x + 0.06 + flag_w, yt + 0.04, z), (x + 0.06, yt, z)])


def room_box(p: Piece, name: str, first: bool = False, **edge) -> None:
    """Narrow a recorded room's box (x0/y0/z0/x1/y1/z1), e.g. a build_shell hall that partitions divide; first=True puts
    it first in the room list (the room the inspection shots look into)."""
    idx = {"x0": 0, "y0": 1, "z0": 2, "x1": 3, "y1": 4, "z1": 5}
    r = next(r for r in p.rooms if r["name"] == name)
    for k, v in edge.items():
        r["box"][idx[k]] = round(v, 4)
    if first:
        p.rooms.remove(r)
        p.rooms.insert(0, r)


def outer_walls(p: Piece, ox0, oz0, ox1, oz1, h, sides=None, t=None, **kw):
    """rect_walls from the OUTER rectangle; returns the inner rectangle."""
    t = p.style.wall_t if t is None else t
    p.rect_walls(ox0 + t / 2, oz0 + t / 2, ox1 - t / 2, oz1 - t / 2, h, t=t, sides=sides or {}, **kw)
    return (ox0 + t, oz0 + t, ox1 - t, oz1 - t)


def radio_tower(p: Piece, ox0, oz0, ox1, oz1, h0, h1, t, wall_role="wall", door_off=1.6, parapet=0.7,
                band_role="band", crown="mast", merl=False, cell_name="whisper_cell", upper_name="cipher_watch_room",
                batter=0.0, cope_role="trim", frame_role=None, sill_role=None):
    """The switchboard / relay tower: ground storey the sealed whisper cell (one door on its +z front, windowless) with
    the console, the cipher desk, the energy cells and the one stair rising along the right wall toward -z; upper storey
    the cipher watch room (windows, bunks, the brothers' table); flat roof with the aerial crown. Returns the roof y.
    batter > 0 leans the outer faces in all the way up (the upper storey's walls start where the lower ones' faces end);
    cope_role dresses the parapet copings; frame_role / sill_role (both given) draw the watch-room windows' frames and
    sills on the battered face instead of the kernel's (which would stand proud of a leaning face)."""
    y0 = p.y0
    cx = (ox0 + ox1) / 2
    ix0, iz0, ix1, iz1 = ox0 + t, oz0 + t, ox1 - t, oz1 - t
    door_x = ix0 + door_off
    y1 = y0 + h0
    top = y1 + h1
    b = batter
    ins = b * y1                                        # the outer face's inset where the upper storey starts
    ins_top = b * top                                   # ... and at the roof
    ux0, uz0, ux1, uz1 = ox0 + ins, oz0 + ins, ox1 - ins, oz1 - ins      # the upper storey's outer rectangle at its foot
    uix0, uiz0, uix1, uiz1 = ux0 + t, uz0 + t, ux1 - t, uz1 - t
    # the whisper cell storey (no windows); its door the only way in
    outer_walls(p, ox0, oz0, ox1, oz1, h0, t=t, role=wall_role, batter=b,
                sides={"front": [Opening(door_x - cx, kind="door", w=1.1, h=2.3, arch="flat", style="iron",
                                         approach=2.4, inside=1.6)]})
    # the cipher watch room storey
    own = bool(frame_role and sill_role)
    win = Opening(0.0, kind="window", w=0.8, h=1.1, sill=1.0, arch="flat", shutters=not own, frame=not own)
    outer_walls(p, ux0, uz0, ux1, uz1, h1, t=t, role=wall_role, y0=y1, probe=False, batter=b,
                sides={"front": [dataclasses.replace(win)], "left": [dataclasses.replace(win)],
                       "back": [dataclasses.replace(win)]})
    if own:
        # frame (jambs, lintel) and sill on each window, each member from 3 cm inside the inner face to 3 cm proud of
        # the leaning outer face at its own height
        wv, ys, yt = 0.8, y1 + 1.0, y1 + 2.1
        ucx, ucz = (ux0 + ux1) / 2, (uz0 + uz1) / 2
        for (nx, nz, along) in ((0, 1, (1, 0)), (-1, 0, (0, 1)), (0, -1, (1, 0))):
            # the wall's centre line on this side, the window at its middle
            cxw = ucx + nx * ((ux1 - ux0) / 2 - t / 2)
            czw = ucz + nz * ((uz1 - uz0) / 2 - t / 2)
            ry = 0.0 if along == (1, 0) else PI / 2

            def member(role, u, y, w_, h_, extra=0.03):
                face = t / 2 - b * (y - y1)                 # the outer face's offset from the centre line at y
                d0, d1 = -t / 2 - 0.03, face + extra
                c = (cxw + along[0] * u + nx * (d0 + d1) / 2, y, czw + along[1] * u + nz * (d0 + d1) / 2)
                p.box(role, c, (w_, h_, d1 - d0), ry=ry, collide=False)
            for su in (-1, 1):
                member(frame_role, su * (wv / 2 + 0.06), (ys + yt) / 2, 0.12, yt - ys)
            member(frame_role, 0.0, yt + 0.07, wv + 0.24, 0.14)
            member(sill_role, 0.0, ys - 0.05, wv + 0.2, 0.1, extra=0.07)
    sw = 0.9
    sx = ix1 - ins - sw / 2 - 0.03                      # clear of the upper storey's (inset) right wall
    # the foot 1.0 m in from the front wall (the walker, r 0.36, comes at it from 0.6 m out); 0.2 m risers on 0.25 m
    # treads so the steeper tower flight still lands inside the tower
    res = p.stairs(sx, iz1 - 1.0, "-z", sw, y0, y1, tread=0.25, max_rise=0.2)
    hx0, hz0, hx1, hz1 = res["hole"]
    assert hz0 >= iz0 + ins - 0.02, f"{p.key}: the tower stair ({res['run']:.2f} m) leaves the tower"
    p.floor(ix0, iz0, ix1, iz1, y1, holes=[res["hole"]])
    p.balustrade((hx0, hz0), (hx0, hz1), y1)
    p.balustrade((hx0, hz1), (hx1, hz1), y1)
    # the whisper cell: console on the back wall, energy cells beside it, the cipher desk on the left wall
    radio_console(p, ix0 + 2.0, iz0 + 0.6, 0.0, y0)
    energy_cells(p, ix0 + 4.0, iz0 + 0.28, 0.0, y0, w=1.2)
    cipher_desk(p, ix0 + 0.4, (iz0 + iz1) / 2 + 0.2, PI / 2, y0)
    # the aerial lead: from the console up through both floors to the roof (inside the upper storey's back wall too)
    lx, lz = ix0 + ins + 0.9, iz0 + ins + 0.1
    p.cyl("metal", lx, y0 + 2.08, lz, 0.03, top - y0 - 2.08 + 0.3, n=6, collide=False)
    p.room(cell_name, ix0, iz0, ix1, iz1, y0, y1 - 0.2, fixtures=1)
    # the watch room
    p.bunk(uix0 + 1.05, uiz0 + 1.2, ry=PI / 2, y=y1)       # 2 m along x: its foot clear of the left wall
    p.table(uix0 + 2.4, (uiz0 + uiz1) / 2 + 0.6, 1.4, 0.8, y=y1)
    p.bench(uix0 + 2.4, (uiz0 + uiz1) / 2 + 1.35, 1.3, y=y1, ry=PI)
    p.shelves(uix0 + 2.4, uiz1 - 0.25, 1.8, 0.35, 1.9, ry=PI, y=y1, goods="ledgers", n=4)
    p.room(upper_name, uix0, uiz0, uix1, uiz1, y1, top - 0.05, fixtures=1)
    rx0, rz0, rx1, rz1 = ox0 + ins_top, oz0 + ins_top, ox1 - ins_top, oz1 - ins_top     # the walls' outer tops
    p.roof_flat(rx0, rz0, rx1, rz1, top, parapet=parapet, coping=cope_role == "trim")
    if parapet > 0.05 and cope_role != "trim":
        # the kernel's coping course (trim) in the tower's own stone
        pt = min(0.3, p.style.wall_t * 0.8)
        yc = top + 0.25 + parapet + 0.05
        mx, mz = (rx0 + rx1) / 2, (rz0 + rz1) / 2
        for zz in (rz1 - pt / 2, rz0 + pt / 2):
            p.box(cope_role, (mx, yc, zz), (rx1 - rx0 + 0.08, 0.1, pt + 0.08), collide=False)
        for xx in (rx0 + pt / 2, rx1 - pt / 2):
            p.box(cope_role, (xx, yc, mz), (pt + 0.08, 0.1, rz1 - rz0 - 2 * pt - 0.08), collide=False)
    if band_role:
        bh, by = 0.45, top - 0.6
        bi = b * (by + bh)                              # set back to the face at the band's top, proud of it there
        p.band(ox0 + bi, oz0 + bi, ox1 - bi, oz1 - bi, by, bh, proj=0.025 + b * bh, role=band_role)
    yr = top + 0.25
    if merl:
        p.merlons(rx0, rz0, rx1, rz1, yr + parapet + 0.1, t=min(0.3, t * 0.8))
    if crown == "chorten":
        chorten(p, (ox0 + ox1) / 2, (oz0 + oz1) / 2, yr, s=0.9)
    else:
        aerial_mast(p, (ox0 + ox1) / 2, (oz0 + oz1) / 2, yr, 5.0)
    return yr


# ----------------------------------------------------------------------------------------------------------------------
# A. the whisper cell (room-piece)
# ----------------------------------------------------------------------------------------------------------------------
IO_RADIO = {"ruling": "Ruling #89 (CONTINENTAL-SCOPE); MONASTERY-NETWORK-SCOPE s3.1, s4.1",
            "inputs": ["energy-cells", "quartz", "cipher_codebooks"],
            "outputs": ["price_alerts", "storm_barometry", "treaty_breach", "relic_sighting", "operative_orders"],
            "station": "radio_console"}


def whisper_cell() -> Piece:
    st = style("order", wall_t=0.45, roof="flat", parapet_h=0.0, plinth_h=0.08, door_w=1.0, cornice=False,
               window=(0.0, 0.0, 0.0, False), palette=("#B4683E", "#2E5A8A"), ornament="the Order's blue band")
    p = Piece("ord_whisper_cell", st, "whisper_cell",
              "core/region/CONTINENTAL-SCOPE.md Ruling #89; core/region/MONASTERY-NETWORK-SCOPE.md s3.1 (the Whisper Cell); "
              "core/region/KEEPWELL-SCOPE.md s3 (the switchboard) and s8 K4; core/hall/60-core-hall-chapter.js (whisper)",
              name="Whisper cell (the Order's sealed cipher cell)", family="whisper_cell",
              types=["whisper_cell", "chapterhouse", "order_chapterhouse"], wealth=0.7)
    mat_set(p, ORDER_MATS)
    p.io = dict(IO_RADIO)
    W, D = 5.6, 4.6
    t = st.wall_t
    y0 = p.ground_slab(-W / 2, -D / 2, W / 2, D / 2, h=0.08)
    H = 3.2
    ix0, iz0, ix1, iz1 = outer_walls(p, -W / 2, -D / 2, W / 2, D / 2, H, sides={
        "front": [Opening(0.0, kind="door", w=1.0, h=2.25, arch="flat", style="iron", approach=2.4, inside=1.4)]})
    top = y0 + H
    p.roof_flat(-W / 2, -D / 2, W / 2, D / 2, top, t=0.3, parapet=0.0)
    p.band(-W / 2, -D / 2, W / 2, D / 2, top - 0.55, 0.3)
    radio_console(p, 0.45, iz0 + 0.6, 0.0)
    cipher_desk(p, ix0 + 0.4, iz0 + 1.1, PI / 2)
    energy_cells(p, ix1 - 0.28, 0.55, -PI / 2, w=1.2)
    p.bench(-0.2, iz0 + 1.75, 0.6, 0.4, 0.46)
    p.lamp(0.0, top, 0.2)
    # the aerial lead runs up from the console through the roof to a junction box (the house's own aerial carries on)
    p.cyl("metal", -0.4, y0 + 2.08, iz0 + 0.1, 0.035, top + 0.3 + 0.25 - (y0 + 2.08), n=6, collide=False)
    p.box("metal", (-0.4, top + 0.3 + 0.32, iz0 + 0.1), (0.3, 0.2, 0.2), chamfer=True, collide=False)
    p.room("whisper_cell", ix0, iz0, ix1, iz1, y0, top - 0.02, fixtures=1)
    p.meta["consoleMassKg"] = 180
    p.meta["sealed"] = True
    p.meta["oneKey"] = True            # one door, one key (Ruling #89); not `locked`, so the walk test can enter it
    # where it stands inside the two chapterhouses (both are the same plan, settlements/*/src/76-port-chapterhouse.js):
    # the reading hall's back-right corner, its back 0.3 m off the battered back wall, door toward the hall (+z)
    p.meta["roomPiece"] = True
    p.meta["fitsIn"] = {
        "port_order_chapterhouse#0": {"kit": "iziz-capital", "x": 7.0, "y": 0.45, "z": -10.75, "ry": 0.0,
                                      "room": "reading hall (22 x 11 m, floor y 0.45, inner x -10.5..10.5, z -13.5..-3.5)"},
        "dalab_chapterhouse#0": {"kit": "dalab", "x": 7.0, "y": 0.45, "z": -10.75, "ry": 0.0,
                                 "room": "reading hall (22 x 11 m, floor y 0.45, inner x -10.5..10.5, z -13.5..-3.5)"},
    }
    return p


# ----------------------------------------------------------------------------------------------------------------------
# B. Tzintzun's artificer vault (voth)
# ----------------------------------------------------------------------------------------------------------------------
def artificer_vault() -> Piece:
    st = style("voth")
    p = Piece("voth_artificer_vault", st, "workshop",
              "core/region/CONTINENTAL-SCOPE.md Ruling #89 (Tzintzun's reverse-engineering labs); "
              "core/region/MONASTERY-NETWORK-SCOPE.md s3.2 and HM-19; core/region/ESPIONAGE-DIPLOMACY-SCOPE.md s2.1 "
              "(Royal Ordinator Inquisition guards the vault), s3 sabotage_core",
              name="Tzintzun's artificer vault (reverse-engineering lab)", family="artificer_vault",
              types=["workshop", "artificer_vault", "reverse_engineering_lab"], wealth=0.85)
    mat_set(p, VOTH_EXTRA)
    p.io = {"ruling": "Ruling #89; MONASTERY-NETWORK-SCOPE s3.2 (quest:voth_lost_radio)",
            "inputs": ["captured_voth_chapter_radio", "quartz", "rare-earth", "energy-cells", "copper"],
            "outputs": ["rf_burst_bearings", "schematic:ordinator_command_radio"],
            "station": "artificer_test_bench",
            "playerOps": ["sabotage_core", "crystal_swap", "recover_radio"]}
    t = st.wall_t
    y0 = p.ground_slab(-11.6, -10.0, 11.6, 10.1)
    hA, hB = 5.0, 6.6
    yA, yB = y0 + hA, y0 + hB
    tp = 0.3
    # ---- block A, the artificers' hall (outer x -11..11, z 0..9.5); its back wall is B's front between x -8..8 ----
    win = dict(kind="window", grille=True)
    p.wall((-11.0, 9.25), (11.0, 9.25), hA, t, openings=[
        Opening(0.0, kind="door", w=2.0, pair=True, style="banded", approach=2.4, inside=2.0),
        Opening(-8.0, **win), Opening(-4.0, **win), Opening(4.0, **win), Opening(8.0, **win)])
    p.wall((-10.75, 0.5), (-10.75, 9.0), hA, t, openings=[Opening(0.0, **win)])
    p.wall((10.75, 9.0), (10.75, 0.5), hA, t, openings=[
        Opening(0.0, kind="door", w=1.2, approach=2.4, inside=1.6), Opening(-2.6, **win), Opening(2.6, **win)])
    for (a, b) in (((11.0, 0.25), (8.0, 0.25)), ((-8.0, 0.25), (-11.0, 0.25))):
        p.wall(a, b, hA, t, probe=False)
    # ---- block B, the vault (outer x -8..8, z -9.5..0.5) ----
    ix0, iz0, ix1, iz1 = outer_walls(p, -8.0, -9.5, 8.0, 0.5, hB, sides={
        "front": [Opening(0.0, kind="door", w=1.3, h=2.5, arch="flat", style="iron", approach=2.4, inside=1.8)],
        "left": [Opening(-2.5, kind="window", w=0.5, h=0.45, sill=4.9, arch="flat", grille=True)],
        "right": [Opening(2.5, kind="window", w=0.5, h=0.45, sill=4.9, arch="flat", grille=True)]})
    # ---- the Ordinators' guard room (left of the hall), its door off the hall ----
    gx = -5.5
    p.wall((gx, 0.5), (gx, 9.0), hA, tp, role="wall_in", probe=False,
           openings=[Opening(6.5 - 4.75, kind="door", w=1.1, out=-1, approach=1.3, inside=1.4)])
    # ---- roofs ----
    p.roof_flat(-11.0, 0.5, 11.0, 9.5, yA, parapet_sides=("front", "left", "right"))
    for sx in (-1, 1):
        p.box("wall", (sx * 9.5, yA + 0.25 + st.parapet_h / 2, 0.25), (3.0, st.parapet_h, 0.5))
        p.box("wall", (sx * 9.5, yA + 0.125, 0.25), (3.0, 0.25, 0.5))
    p.roof_flat(-8.0, -9.5, 8.0, 0.5, yB)
    p.band(-11.0, 0.5, 11.0, 9.5, yA - 0.75, 0.4, role="fret", sides=("front", "left", "right"))
    p.band(-8.0, -9.5, 8.0, 0.5, yB - 0.75, 0.4, role="fret")
    p.band(-11.0, 0.5, 11.0, 9.5, yA - 1.05, 0.14, sides=("front", "left", "right"))
    # the stepped crown over the vault (the Sun-Precinct's terraces in little) and the test-chirp mast
    yr = yB + 0.25
    p.box("wall", (0.0, yr + 0.7, -4.5), (10.0, 1.4, 6.0))
    p.box("fret", (0.0, yr + 1.2, -4.5), (10.06, 0.3, 6.06), collide=False)
    p.box("wall", (0.0, yr + 1.4 + 0.55, -4.5), (5.6, 1.1, 3.4))
    p.box("trim", (0.0, yr + 2.5 + 0.06, -4.5), (5.8, 0.12, 3.6), collide=False)
    aerial_mast(p, 0.0, -4.5, yr + 2.62, 6.0)
    # entrance pylons either side of the main door (battered stubs with jade caps)
    for sx in (-1, 1):
        p.box("trim", (sx * 1.75, 1.6, 10.2), (0.9, 3.2, 0.9))
        p.box("band", (sx * 1.75, 3.27, 10.2), (1.0, 0.14, 1.0), collide=False)
    # ---- hall fittings: benches either side of the central aisle (x = 0 kept clear for the two door lanes) ----
    p.table(4.2, 6.8, 3.0, 1.0)
    p.table(4.2, 3.3, 3.0, 1.0)
    for (bx, bz) in ((3.4, 6.8), (5.0, 6.8), (3.6, 3.3)):
        p.crates(bx, bz, 1, y=y0 + 0.76, s=0.3)
    p.furnace(9.4, 1.6, 1.4, 1.2, 1.6, ry=0.0)
    p.shelves(10.25, 7.4, 2.2, 0.4, 2.2, ry=-PI / 2, goods="jars")
    p.anvil(7.6, 7.6)
    p.table(-2.6, 5.0, 1.8, 0.9)
    p.rack(-2.6, 1.2, 1.6, 1.8, ry=0.0)
    p.crates(-4.4, 8.2, 3)
    p.sacks(2.2, 8.4, 3)
    p.room("artificers_hall", gx + tp / 2, 0.5, 10.5, 9.0, y0, yA - 0.05, fixtures=3)
    # ---- the guard room ----
    p.bunk(-10.0, 2.0, ry=PI / 2)
    p.bunk(-10.0, 4.6, ry=PI / 2)
    p.table(-7.8, 7.6, 1.4, 0.8)
    p.bench(-7.8, 8.4, 1.2, ry=PI)
    p.rack(-7.6, 0.85, 1.6, 1.8, ry=0.0)
    p.room("ordinator_guard_room", -10.5, 0.5, gx - tp / 2, 9.0, y0, yA - 0.05, fixtures=1)
    # ---- the vault: the captured chapter radio caged on its test bench, the artificers' test benches outside ----
    zc = -5.6
    p.cell_front((ix0, zc), (ix1, zc), 3.2, gate_u=0.0, gate_w=1.2, cell="radio_cage")
    radio_console(p, 0.0, iz0 + 0.6, 0.0)
    energy_cells(p, 3.2, iz0 + 0.28, 0.0, w=1.4)
    p.table(-3.6, iz0 + 1.2, 2.2, 0.9)                         # the crystal bench: quartz blanks and oscillator stages
    for k in range(4):
        p.cyl("glaze", -4.4 + 0.5 * k, y0 + 0.79, iz0 + 1.2, 0.06, 0.18, n=8, collide=False)
    p.cyl("metal", 0.6, y0 + 2.08, iz0 + 0.12, 0.04, yB - y0 - 2.08 + 0.3, n=6, collide=False)   # lead to the mast
    p.room("radio_cage", ix0, iz0, ix1, zc - 0.06, y0, yB - 0.05, fixtures=1)
    p.table(-4.2, -3.0, 2.4, 1.0)
    p.table(4.2, -3.0, 2.4, 1.0)
    p.strongbox(-6.8, -1.0, s=0.7)
    p.shelves(-7.25, -3.2, 2.0, 0.4, 2.2, ry=PI / 2, goods="ledgers")
    p.shelves(7.25, -3.2, 2.0, 0.4, 2.2, ry=-PI / 2, goods="jars")
    p.room("artificer_vault", ix0, zc + 0.06, ix1, iz1, y0, yB - 0.05, fixtures=2)
    room_box(p, "radio_cage", first=True)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# C. Keepwell chapterhouse (talia + the Order + Oidong)
# ----------------------------------------------------------------------------------------------------------------------
def keepwell() -> Piece:
    st = style("talia")
    p = Piece("tal_keepwell_chapterhouse", st, "chapterhouse",
              "core/region/KEEPWELL-SCOPE.md s1, s3 (the Command: the switchboard, the whisper cell, one stair, one door), "
              "s4 (the three registers); core/region/MONASTERY-NETWORK-SCOPE.md HM-10; CONTINENTAL-SCOPE Ruling #89",
              name="Keepwell chapterhouse (HM-10, operative command and radio switchboard)", family="chapterhouse",
              types=["chapterhouse", "order_chapterhouse", "radio_switchboard"], wealth=0.85)
    mat_set(p, TALIA_EXTRA)
    p.io = {"ruling": "Ruling #89; KEEPWELL-SCOPE s1 (the northern radio switchboard), MONASTERY-NETWORK-SCOPE HM-10, s4",
            "inputs": ["energy-cells", "quartz", "cipher_codebooks", "books", "paper"],
            "outputs": ["operative_orders", "price_alerts", "storm_barometry", "almanacs"],
            "station": "radio_console"}
    t = st.wall_t
    y0 = p.ground_slab(-12.3, -13.3, 12.3, 14.6)
    # ---- the Talei gate range (outer x -12..12, z 4.5..11.5) ----
    H = st.storey_h
    win = dict(kind="window")
    ix0, iz0, ix1, iz1 = outer_walls(p, -12.0, 4.5, 12.0, 11.5, H, sides={
        "front": [Opening(0.0, kind="door", w=1.8, pair=True, style="banded", approach=2.4, inside=2.0),
                  Opening(-9.0, **win), Opening(-5.5, **win), Opening(5.5, **win), Opening(9.0, **win)],
        "back": [Opening(0.0, kind="door", w=1.3, approach=2.4, inside=1.8),
                 Opening(-8.0, **win), Opening(8.0, **win)],
        "left": [Opening(0.0, **win)], "right": [Opening(0.0, **win)]})
    tp = 0.25
    for xs, sgn in ((-3.0, -1), (3.0, 1)):
        a, b = ((xs, iz0), (xs, iz1)) if sgn < 0 else ((xs, iz1), (xs, iz0))
        p.wall(a, b, H, tp, role="wall_in", probe=False,
               openings=[Opening(-1.0 if sgn < 0 else 1.0, kind="door", w=1.1, out=-1, approach=1.3, inside=1.3)])
    top = y0 + H
    p.roof_flat(-12.0, 4.5, 12.0, 11.5, top)
    p.cornice(-12.0, 4.5, 12.0, 11.5, top - 0.25)
    p.band(-12.0, 4.5, 12.0, 11.5, top - 0.8, 0.32)
    p.merlons(-12.0, 4.5, 12.0, 11.5, top + 0.25 + st.parapet_h + 0.1, w=0.5, gap=0.55)
    # the arcaded loggia on the street front
    hl = 3.4
    p.arcade((-11.8, 14.25), (11.8, 14.25), 5, hl, t=0.5)
    p.roof_flat(-12.05, 11.5, 12.05, 14.5, y0 + hl, t=0.3, parapet=0.5, parapet_sides=("front", "left", "right"))
    p.room("loggia", -11.8, 11.5, 11.8, 14.0, y0, y0 + hl, enclosed=False, fixtures=0)
    # gate hall, reading room, porter's lodge
    p.room("gate_hall", -3.0 + tp / 2, iz0, 3.0 - tp / 2, iz1, y0, top - 0.05, fixtures=2)
    p.shelves(ix0 + 0.25, 8.0, 3.0, 0.4, 2.4, ry=PI / 2, goods="ledgers")
    p.shelves(-7.5, iz1 - 0.25, 3.0, 0.4, 2.4, ry=PI, goods="ledgers")
    for zz in (8.6, 6.2):
        p.table(-7.6, zz, 2.2, 0.9)
        p.bench(-7.6, zz - 0.75, 2.0)
    p.room("public_reading_room", ix0, iz0, -3.0 - tp / 2, iz1, y0, top - 0.05, fixtures=2)
    p.counter(7.0, 8.2, 2.4, 0.6, 1.05)
    p.bench(ix1 - 0.35, 6.2, 1.6, ry=-PI / 2)
    p.chest(9.8, iz1 - 0.5, ry=PI)
    p.room("porters_lodge", 3.0 + tp / 2, iz0, ix1, iz1, y0, top - 0.05, fixtures=1)
    # ---- the court (walled, open), its blue pool and the stele of the vow ----
    tc = 0.28
    p.compound_wall(-12.0 + tc / 2, -13.0 + tc / 2, 12.0 - tc / 2, 4.5 + tc / 2, 3.6, t=tc, skip=("front",))
    pool(p, 4.6, 1.2, 3.2, 1.8, role="granite")
    p.stele(8.6, 1.4, 2.2, role="granite")
    p.room("chapter_court", -11.7, -12.7, 11.7, 4.5, y0, y0 + 3.0, enclosed=False, fixtures=0)
    # ---- the Order's drum scriptorium under its terracotta cone and eight-post lantern ----
    dcx, dcz, R, tD, hD = -5.0, -4.5, 5.0, 0.5, 6.0
    gap_w = 1.5
    p.ring_wall(dcx, dcz, R, hD, t=tD, n=28, role="order_wall", y0=y0,
                gaps=[(0.0, gap_w, Opening(kind="door", w=1.2, arch="flat", approach=2.2, inside=2.0))])
    ro = R + tD / 2
    half = (gap_w / 2 + 0.25) / R
    p.lathe("order_band", [(ro + 0.03, y0 + 4.5), (ro + 0.03, y0 + 5.1)], dcx, 0.0, dcz, n=24, theta0=half,
            theta1=TAU - half)
    yc = y0 + hD
    cone_h = 3.6
    p.roof_cone(dcx, dcz, ro, yc, cone_h, overhang=0.6, role="roof", inner_role="timber", finial=False)
    r_l = 0.9
    yl = yc + cone_h * (1.0 - r_l / ro) + 0.05
    for k in range(8):
        a = k / 8 * TAU
        p.cyl("timber", dcx + r_l * math.sin(a), yl, dcz + r_l * math.cos(a), 0.09, 1.2, n=6, collide=False)
    p.cyl("glaze", dcx, yl, dcz, 0.62, 1.2, n=12, collide=False)
    p.roof_cone(dcx, dcz, 1.15, yl + 1.2, 1.0, overhang=0.15, role="roof", inner_role="timber", finial=False)
    p.sphere("bronze", (dcx, yl + 2.45, dcz), 0.16, n=8)
    for a_deg in (70, 125, 180, 235, 290):
        a = math.radians(a_deg)
        p.desk(dcx + 3.4 * math.sin(a), dcz + 3.4 * math.cos(a), 1.3, 0.65, ry=a + PI)
    p.table(dcx, dcz - 0.3, 1.2, 0.8)
    p.room("drum_scriptorium", dcx - 3.4, dcz - 3.4, dcx + 3.4, dcz + 3.4, y0, yc - 0.05, fixtures=2)
    # ---- the Command's switchboard tower (Oidong): granite plinth course, white walls, maroon twig band, chorten ----
    tox0, toz0, tox1, toz1 = 4.5, -12.0, 11.5, -5.0
    # Oidong walls lean in (batter 0.05, the earlier report's owed fix); the copings, sills and plinth course are the
    # tower's own granite, not Talia's orange render trim; the window frames dark lacquer
    ob = 0.05
    p.band(tox0, toz0, tox1, toz1, 0.0, y0 + 0.6, proj=0.06 + ob * (y0 + 0.6), role="granite")
    radio_tower(p, tox0, toz0, tox1, toz1, 3.2, 3.0, 0.5, wall_role="oid_wall", band_role="oid_band", crown="chorten",
                batter=ob, cope_role="granite", frame_role="oid_frame", sill_role="granite")
    room_box(p, "whisper_cell", first=True)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# D. Dilihan library chapterhouse (HM-13)
# ----------------------------------------------------------------------------------------------------------------------
def dilihan_library() -> Piece:
    st = style("dilihan")
    p = Piece("dil_library_chapterhouse", st, "chapterhouse",
              "core/region/MONASTERY-NETWORK-SCOPE.md HM-13 (Jimjam & Dilihan Chapter, the Cut relay; kits/dilihan "
              "dil_library_courtyard); CONTINENTAL-SCOPE Rulings #83, #89",
              name="Dilihan library chapterhouse (HM-13, the Cut relay)", family="chapterhouse",
              types=["chapterhouse", "order_chapterhouse", "library"], wealth=0.75)
    p.io = {"ruling": "Rulings #83 & #89; MONASTERY-NETWORK-SCOPE HM-13 (the Cut and Northern Pass relay), s4.2",
            "inputs": ["energy-cells", "books", "paper", "cipher_codebooks"],
            "outputs": ["almanacs", "relay_dispatches", "books"],
            "station": "radio_console"}
    y0 = p.ground_slab(-12.4, -12.0, 12.4, 11.3)
    S = K.build_shell(p, 24.0, 10.0, storeys=2, cx=0.0, cz=6.0, plinth=False, room_name="library", fixtures=3,
           front=[Opening(0.0, kind="door", w=1.6, pair=True, style="banded", approach=2.4, inside=2.0)],
           back=[Opening(0.0, kind="door", w=1.2, approach=2.4, inside=1.8)],
           stair={"x": 10.6, "z": 9.8, "dir": "-z", "w": 1.0})
    p.merlons(S.ox0, S.oz0, S.ox1, S.oz1, S.top + 0.25 + st.parapet_h + 0.1, t=0.26)
    # the stacks: back-to-back shelf rows across the library, the aisle at x = 0 kept for the two doors
    for X in (-4.2, 4.2):
        p.shelves(X - 0.19, 6.0, 3.6, 0.36, 2.4, ry=-PI / 2, goods="ledgers")
        p.shelves(X + 0.19, 6.0, 3.6, 0.36, 2.4, ry=PI / 2, goods="ledgers")
    p.shelves(S.x0 + 0.2, 6.0, 3.6, 0.36, 2.4, ry=PI / 2, goods="ledgers")
    for zz in (8.6, 3.6):
        p.table(-8.0, zz, 2.0, 0.9)
        p.bench(-8.0, zz - 0.75, 1.8)
    # the reading room above: desks under the front windows, lecterns
    yu = S.floors[1]
    for X in (-9.0, -5.5, -2.0, 2.0, 5.5):
        p.desk(X, S.z1 - 0.6, 1.4, 0.7, ry=PI, y=yu)
    p.table(-4.0, 3.0, 2.4, 1.0, y=yu)
    p.table(3.0, 3.0, 2.4, 1.0, y=yu)
    p.shelves(-6.0, S.z0 + 0.25, 4.0, 0.4, 2.2, y=yu, goods="ledgers")
    # ---- the courtyard: pool, the Long Count gnomon ----
    tc = 0.26
    p.compound_wall(-12.0 + tc / 2, -11.5 + tc / 2, 12.0 - tc / 2, 1.0 + tc / 2, 3.4, t=tc, skip=("front",))
    pool(p, 3.0, -4.5, 4.0, 2.4, role="trim")
    p.stele(8.0, -8.0, 2.6)
    p.room("courtyard", -11.74, -11.24, 11.74, 1.0, y0, y0 + 3.0, enclosed=False, fixtures=0)
    # ---- the Cut relay tower: the whisper cell, the relay watch room, the mast ----
    radio_tower(p, -11.74, -11.24, -4.74, -4.24, 3.2, 3.0, 0.5, crown="mast", merl=True,
                upper_name="relay_watch_room")
    room_box(p, "library", first=True)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# E. Locus master dome (GH-01)
# ----------------------------------------------------------------------------------------------------------------------
def locus_master_dome() -> Piece:
    st = locus_style(door_h=3.2, wall_t=0.9, parapet_h=0.7)
    p = Piece("geo_locus_master_dome", st, "workshop",
              "core/region/GEOMANCER-SCOPE.md s1.1 Dual-HQ (primary seat: Locus Master Dome, the Starfish drill-string "
              "vault, the master fractional cracking stills, the fireclay retort works), s1.2; Rulings #44, #82; "
              "kits/locus/src/64-locus-chapterhouse.js (the Geomancers' earth palette)",
              name="Locus Master Dome (Geomancer Technate primary HQ, GH-01)", family="geomancer_hq",
              types=["workshop", "geomancer_hq", "refinery"], wealth=0.9, culture="locus")
    mat_set(p, LOCUS_MATS)
    p.io = {"ruling": "Rulings #44, #82 (GEOMANCER-SCOPE s1.1, s1.2 drilling and refining chain)",
            "inputs": ["crude_oil", "fireclay", "sulfur"],
            "outputs": ["kerosene", "naphtha", "bitumen", "lubricant", "starfish_drill_strings"],
            "split": {"kerosene": 0.45, "naphtha": 0.25, "bitumen": 0.20, "lubricant": 0.10},
            "station": "master_still"}
    y0 = p.ground_slab(-10.6, -12.2, 19.8, 11.4)
    cx, cz, R, tD, hD = 0.0, -1.5, 9.0, 0.9, 7.0
    gap = 2.8
    p.ring_wall(cx, cz, R, hD, t=tD, n=40, y0=y0, gaps=[
        (0.0, gap, Opening(kind="door", w=2.2, h=3.2, pair=True, arch="pointed", style="banded", approach=2.6, inside=2.2))])
    ro = R + tD / 2
    yd = y0 + hD
    crown = p.roof_dome(cx, cz, ro, yd, rise=8.5, t=0.4, finial=False)
    p.lathe("band", [(ro + 0.04, yd - 1.3), (ro + 0.04, yd - 0.6)], cx, 0.0, cz, n=40, theta0=0.24, theta1=TAU - 0.24)
    # pilaster-buttresses with laterite pinnacles, toron rows
    for i in range(14):
        a = (i + 0.5) / 14 * TAU
        if abs(((a + PI) % TAU) - PI) < 0.45:
            continue
        px, pz = cx + (ro + 0.25) * math.sin(a), cz + (ro + 0.25) * math.cos(a)
        p.box("wall", (px, (hD + 1.0) / 2 + y0 / 2, pz), (1.1, hD + 1.0 + y0, 1.1), ry=a)
        p.cyl("plinth", px, y0 + hD + 1.0, pz, 0.42, 1.4, r_top=0.0, n=8, collide=False)
    for yy in (2.8, 5.4):
        for i in range(30):
            a = (i + 0.5) / 30 * TAU
            if abs(((a + PI) % TAU) - PI) < 0.42:
                continue
            p.tube("timber", (cx + (ro - 0.2) * math.sin(a), y0 + yy, cz + (ro - 0.2) * math.cos(a)),
                   (cx + (ro + 0.75) * math.sin(a), y0 + yy - 0.05, cz + (ro + 0.75) * math.cos(a)), 0.08, n=6)
    # the lantern over the crown
    p.cyl("wall", cx, crown - 0.45, cz, 1.6, 0.6, n=16)
    for k in range(8):
        a = k / 8 * TAU
        p.cyl("timber", cx + 1.25 * math.sin(a), crown + 0.15, cz + 1.25 * math.cos(a), 0.13, 1.7, n=6, collide=False)
    p.cyl("glaze", cx, crown + 0.15, cz, 0.9, 1.7, n=12, collide=False)
    p.roof_cone(cx, cz, 1.6, crown + 1.85, 1.6, overhang=0.3, role="roof", inner_role="timber", finial=False)
    p.sphere("bronze", (cx, crown + 3.75, cz), 0.32, n=10)
    # the porch: two blunt towers either side of the parabolic door, a frieze between them
    zt = cz + ro + 1.0
    for sx in (-1, 1):
        p.box("wall", (sx * 2.9, (9.6 + y0) / 2, zt), (2.4, 9.6 + y0, 2.6))
        p.box("band", (sx * 2.9, y0 + 8.2, zt), (2.46, 0.5, 2.66), collide=False)
        p.cyl("plinth", sx * 2.9, 9.6 + y0, zt, 0.9, 1.6, r_top=0.0, n=8, collide=False)
    p.box("trim", (0.0, y0 + 5.0, zt + 0.6), (3.4, 0.6, 1.4), collide=False)
    p.box("band", (0.0, y0 + 5.6, zt + 0.6), (3.4, 0.5, 1.2), collide=False)
    # ---- inside: the master stills, vats, the survey table; the caged Starfish vault at the back ----
    ri = R - tD / 2
    zv = cz - 4.7
    hw = math.sqrt(ri * ri - 4.7 * 4.7) + 0.05
    p.cell_front((-hw, zv), (hw, zv), 3.0, gate_u=0.0, gate_w=1.2, cell="starfish_vault")
    drill_rack(p, -2.4, zv - 1.1, 0.0, L=3.6)
    drill_rack(p, 2.4, zv - 1.1, 0.0, L=3.6)
    starfish_bit(p, 0.0, zv - 2.4)
    p.strongbox(-2.2, zv - 2.6, s=0.7)
    p.room("starfish_vault", -4.0, cz - ri + 1.2, 4.0, zv - 0.06, y0, yd - 0.05, fixtures=1)
    p.still(-6.8, 0.2, ry=0.0, scale=1.3)
    p.still(4.0, 0.2, ry=0.0, scale=1.3)
    p.vat(-5.4, 3.4, 0.8, 1.2)
    p.vat(5.4, 3.4, 0.8, 1.2)
    p.table(0.0, -2.6, 2.6, 1.4)
    p.room("master_hall", -5.6, zv + 0.06, 5.6, 5.3, y0, yd - 0.05, fixtures=3)
    # ---- the fireclay retort works (detached wing to the east) ----
    stw = p.style
    wt = 0.5
    p.style = dataclasses.replace(stw, wall_t=wt)
    rx0, rz0, rx1, rz1 = 11.6, -7.0, 19.6, 2.2
    hR = 4.8
    ix0, iz0, ix1, iz1 = outer_walls(p, rx0, rz0, rx1, rz1, hR, sides={
        "front": [Opening(0.0, kind="door", w=1.6, approach=2.4, inside=1.8)],
        "left": [Opening(0.0, kind="window")], "right": [Opening(-1.5, kind="window"), Opening(1.5, kind="window")]})
    p.roof_flat(rx0, rz0, rx1, rz1, y0 + hR)
    p.band(rx0, rz0, rx1, rz1, y0 + hR - 0.8, 0.3)
    p.kiln(ix0 + 1.3, iz0 + 1.3, r=1.0, h=2.2, role="trim")
    p.kiln(ix1 - 1.3, iz0 + 1.3, r=1.0, h=2.2, role="trim")
    p.furnace(ix0 + 0.9, iz1 - 2.4, 1.2, 1.0, 1.5, ry=PI / 2)
    for k in range(4):
        p.vat(ix1 - 0.45, iz0 + 3.2 + 0.7 * k, 0.26, 0.6)
    p.crates(ix1 - 0.6, iz1 - 0.8, 2)
    p.room("retort_works", ix0, iz0, ix1, iz1, y0, y0 + hR - 0.05, fixtures=2)
    p.style = stw
    p.stele(6.8, 9.6, 2.8)                    # the gnomon of the Geomancers in the forecourt
    room_box(p, "master_hall", first=True)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# F. Shell northern HQ (GH-10)
# ----------------------------------------------------------------------------------------------------------------------
def shell_northern_hq() -> Piece:
    st = locus_style(door_h=2.5, parapet_h=0.8)
    p = Piece("geo_shell_northern_hq", st, "workshop",
              "core/region/GEOMANCER-SCOPE.md s1.1 Dual-HQ (secondary northern HQ at Shell: ~320 engineers, drillers and "
              "guards, rotary bit-redressing shops, cracking stills, coastal tank-wharves), Rulings #44, #82",
              name="Shell Northern HQ (Geomancer Technate secondary seat, GH-10)", family="geomancer_hq",
              types=["workshop", "geomancer_hq", "refinery", "fortified_compound"], wealth=0.8, culture="locus")
    mat_set(p, LOCUS_MATS)
    p.io = {"ruling": "Ruling #82 (GEOMANCER-SCOPE s1.1 lode:shell-oil, oil 188), Ruling #44 (deep drilling)",
            "inputs": ["crude_oil", "coal", "clay", "sulfur", "starfish_drill_strings"],
            "outputs": ["kerosene", "naphtha", "bitumen", "lubricant", "redressed_drill_bits"],
            "split": {"kerosene": 0.45, "naphtha": 0.25, "bitumen": 0.20, "lubricant": 0.10},
            "station": "cracking_still"}
    y0 = p.ground_slab(-15.2, -14.2, 15.2, 14.2, h=0.25, top_role="paving")
    # the HQ first, so its door is the piece's main door
    S = K.build_shell(p, 18.0, 8.5, storeys=2, cx=0.0, cz=-8.25, plinth=False, room_name="hq_hall", fixtures=2,
                      front=[Opening(0.0, kind="door", w=1.6, pair=True, style="banded", approach=2.4, inside=2.0)],
                      stair={"x": -7.9, "z": -5.35, "dir": "-z", "w": 1.0})     # foot 1.05 m off the front wall
    p.merlons(S.ox0, S.oz0, S.ox1, S.oz1, S.top + 0.25 + st.parapet_h + 0.1, t=0.32)
    p.table(0.0, -9.0, 3.0, 1.6)                       # the concession map
    p.desk(-4.0, S.z0 + 0.6, ry=0.0)
    p.desk(4.0, S.z0 + 0.6, ry=0.0)
    p.strongbox(7.6, S.z0 + 0.6, s=0.7)
    p.shelves(S.x1 - 0.25, -7.6, 2.6, 0.4, 2.0, ry=-PI / 2, goods="ledgers")
    yu = S.floors[1]
    for k in range(4):
        p.bunk(-3.0 + 2.2 * k, S.z0 + 1.2, ry=0.0, y=yu)
    p.table(2.0, -6.2, 1.8, 0.9, y=yu)
    # the bit-redressing shop (west) and the cracking-still house (east), doors on the yard
    A = K.build_shell(p, 8.0, 9.0, cx=-10.0, cz=4.5, plinth=False, room_name="bit_redressing_shop", fixtures=2,
                      front=[], right=[Opening(0.0, kind="door", w=2.0, pair=True, approach=2.4, inside=2.0)])
    p.forge(A.x0 + 1.6, A.z1 - 0.9, ry=PI)
    drill_rack(p, A.x0 + 0.6, A.z0 + 2.6, PI / 2, L=3.4)
    p.anvil(A.x0 + 3.4, A.z0 + 1.0)
    p.crates(A.x1 - 0.8, A.z0 + 0.7, 2)
    B = K.build_shell(p, 8.0, 9.0, cx=10.0, cz=4.5, plinth=False, room_name="cracking_still_house", fixtures=2,
                      front=[], left=[Opening(0.0, kind="door", w=2.0, pair=True, approach=2.4, inside=2.0)])
    p.still(B.x0 + 2.2, B.z1 - 1.2, ry=0.0, scale=1.2)
    p.still(B.x0 + 2.2, B.z0 + 1.2, ry=0.0, scale=1.2)
    p.vat(B.x0 + 0.8, B.z1 - 0.8, 0.5, 1.0)
    # the yard: a crude tank on its plinth, a derrick for the strings
    p.cyl("trim", 6.2, 0.25, -1.6, 2.0, 0.4, n=16)
    p.cyl("metal", 6.2, 0.65, -1.6, 1.75, 3.6, n=16)
    p.cyl("metal", 6.2, 4.25, -1.6, 1.8, 0.5, r_top=0.4, n=16, collide=False)
    p.derrick(-6.2, -1.6, h=7.0)
    # the compound wall, its gate and two corner towers
    tc = 0.4
    p.compound_wall(-15.0 + tc / 2, -14.0 + tc / 2, 15.0 - tc / 2, 14.0 - tc / 2, 3.6, t=tc,
                    gates={"front": [Opening(0.0, kind="gate", w=3.2, approach=2.4, inside=2.0)]})
    for sx in (-1, 1):
        x = sx * 13.4
        p.box("wall", (x, 3.25, 12.4), (3.2, 6.5, 3.2))
        p.box("band", (x, 6.1, 12.4), (3.26, 0.4, 3.26), collide=False)
        p.merlons(x - 1.6, 10.8, x + 1.6, 14.0, 6.5, w=0.5, gap=0.5, t=0.3)
    p.room("yard", -14.8, -3.9, 14.8, 13.8, y0, y0 + 3.0, enclosed=False, fixtures=0)
    room_box(p, "hq_hall", first=True)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# G-I. Ys legations
# ----------------------------------------------------------------------------------------------------------------------
IO_LEGATION = {"ruling": "Ruling #111 (ESPIONAGE-DIPLOMACY-SCOPE s1.1 Tier A, s1.2 diplomatic_pouch)",
               "inputs": ["diplomatic_pouch", "envoy_credentials", "books"],
               "outputs": ["treaties", "diplomatic_pouch", "safe_conducts"],
               "station": "pouch_desk"}
SRC_YS = ("settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3 row 4 (Ys: 6-polity Diplomatic Row) and the Ys section "
          "(Foreign Quarter Embassies ... + Neutral Protecting-Power Chancery); core/region/ESPIONAGE-DIPLOMACY-SCOPE.md "
          "s1.1 Ruling #111")


def ys_legation_dilihan() -> Piece:
    st = style("dilihan")
    p = Piece("ys_legation_dilihan", st, "foreign_legation", SRC_YS + " (Dilihan)",
              name="Dilihan legation at Ys", family="legation", types=["foreign_legation", "legation"], wealth=0.75)
    mat_set(p, FLAG_DIL)
    p.io = dict(IO_LEGATION)
    p.meta["polity"] = "Dilihan"
    p.meta["placeFor"] = {"settlement": "ys", "row": "Diplomatic Row (godot/ys/ys_town.gd VENUE_LOTS)"}
    y0 = p.ground_slab(-10.4, -9.4, 10.4, 10.2)
    S = K.build_shell(p, 20.0, 11.0, storeys=2, cx=0.0, cz=-3.5, plinth=False, room_name="audience_hall", fixtures=2,
                      front=[Opening(0.0, kind="door", w=1.6, pair=True, style="banded", approach=2.4, inside=2.2)],
                      stair={"x": 9.0, "z": 0.9, "dir": "-z", "w": 1.0})
    p.merlons(S.ox0, S.oz0, S.ox1, S.oz1, S.top + 0.25 + st.parapet_h + 0.1, t=0.26)
    # the chancery (pouch room) off the audience hall
    xp, tp = -4.5, 0.22
    p.wall((xp, S.z0), (xp, S.z1), S.floors[1] - y0, tp, role="wall_in", probe=False,
           openings=[Opening(-1.0 - (S.z0 + S.z1) / 2, kind="door", w=1.0, out=-1, approach=1.3, inside=1.3)])
    p.desk(S.x0 + 1.2, S.z0 + 0.8, ry=0.0)
    p.strongbox(S.x0 + 0.5, S.z1 - 0.6, ry=PI, s=0.7)
    p.pigeonholes(-6.8, S.z0 + 0.25, 1.6, 1.2)
    p.chest(-6.0, S.z1 - 0.5, ry=PI)
    p.room("chancery_pouch_room", S.x0, S.z0, xp - tp / 2, S.z1, y0, S.floors[1] - 0.2, fixtures=1)
    # the audience hall: the envoy's dais, benches, a rug
    p.dais(0.5, S.z0 + 0.9, 3.2, 1.4)
    p.bench(0.5, S.z0 + 0.7, 1.6, 0.5, 0.48, y=y0 + 0.45, back=True)
    p.bench(-2.6, -3.6, 2.0, ry=PI / 2)
    p.bench(4.0, -3.6, 2.0, ry=-PI / 2)
    p.rug(0.6, -3.4, 3.0, 2.0)
    # upstairs: the envoy's apartments
    yu = S.floors[1]
    p.bed(-8.0, S.z0 + 1.2, ry=0.0, y=yu)
    p.bed(-5.0, S.z0 + 1.2, ry=0.0, y=yu)
    p.table(-2.0, -2.0, 1.6, 0.9, y=yu)
    p.chest(2.0, S.z0 + 0.5, y=yu)
    # the forecourt: walls, the gate, the flag
    tc = 0.26
    p.compound_wall(-10.0 + tc / 2, 2.0 - tc / 2, 10.0 - tc / 2, 10.0 - tc / 2, 2.8, t=tc, skip=("back",),
                    gates={"front": [Opening(0.0, kind="gate", w=2.6, approach=2.4, inside=2.0)]})
    flagpole(p, 5.5, 6.5, y0, 8.0)
    pool(p, -5.0, 6.0, 2.4, 1.6)
    p.room("forecourt", -9.7, 2.0, 9.7, 9.7, y0, y0 + 3.0, enclosed=False, fixtures=0)
    room_box(p, "audience_hall", first=True, x0=xp + tp / 2)
    return p


def _horn(p: Piece, x_end: float, y: float, z: float, sgn: int, L: float = 2.6, rise: float = 2.4) -> None:
    """A gonjong horn: the ridge's end sweeping out and up in four tapering segments, a bronze spike at its tip."""
    pts = []
    for k in range(5):
        f = k / 4
        pts.append((x_end + sgn * L * f, y + rise * f ** 1.8, z))
    for k in range(4):
        r = 0.22 * (1.0 - 0.18 * k)
        p.tube("roof", pts[k], pts[k + 1], r, n=8)
    p.cyl("bronze", pts[-1][0], pts[-1][1], z, 0.06, 0.6, r_top=0.0, n=6, collide=False)


def ys_legation_hetanini() -> Piece:
    st = style("islanders", wall_t=0.2, storey_h=3.2, door_h=2.3, door_w=1.2, roof="gable", pitch_deg=40, overhang=0.9,
               parapet_h=0.0, plinth_h=0.0, cornice=False, window=(0.8, 0.9, 1.0, False), arch_doors=False,
               palette=("#2A2420", "#9E2018", "#E8E2D6"), ornament="painted red-black-white boards, horned ridge")
    p = Piece("ys_legation_hetanini", st, "foreign_legation", SRC_YS + " (exiled Hetanini Rumah); LORE.md s6.12 (the "
              "Kingdom of Hetanini in exile in Ys); kits/islanders README (the West: rumah on piles, horned saddle roofs)",
              name="Legation of the exiled King of Hetanini at Ys", family="legation",
              types=["foreign_legation", "legation", "court_in_exile"], wealth=0.65)
    mat_set(p, ISLANDER_MATS)
    p.io = dict(IO_LEGATION)
    p.meta["polity"] = "Hetanini (in exile)"
    p.meta["placeFor"] = {"settlement": "ys", "row": "Diplomatic Row (godot/ys/ys_town.gd VENUE_LOTS)"}
    dy = 1.4
    p.y0 = dy
    # the floor on piles (house and veranda), the stair up to the veranda
    p.deck(-9.4, -5.4, 9.4, 7.0, dy, piles=True)
    rs = p.stairs(0.0, 7.0 + 8 * 0.28, "-z", 1.6, 0.0, dy, role="plank")
    assert abs(rs["top"][1] - 7.0) < 1e-6
    # the house walls on the deck
    H = 3.2
    t = st.wall_t
    ix0, iz0, ix1, iz1 = outer_walls(p, -9.0, -5.0, 9.0, 4.0, H, y0=dy, sides={
        "front": [Opening(0.0, kind="door", w=1.3, approach=2.4, inside=1.8),
                  Opening(-5.5, kind="window", shutters=True), Opening(5.5, kind="window", shutters=True)],
        "back": [Opening(-4.0, kind="window", shutters=True), Opening(4.0, kind="window", shutters=True)]})
    top = dy + H
    # partition: the pouch room / the king's privy chamber at the east end
    xp = 4.6
    p.wall((xp, iz1), (xp, iz0), H, 0.14, y0=dy, role="wall_in", probe=False,
           openings=[Opening(0.0 - (-1.5), kind="door", w=1.0, out=-1, approach=1.3, inside=1.2)])
    # the great saddle roof over house and veranda, carried at the front on carved posts and a beam
    pitch = math.radians(st.pitch_deg)
    yr = p.roof_gable(-9.0, -5.0, 9.0, 7.0, top, axis="x")
    # the front clerestory infill between the house's front wall top and the roof's underside
    wz0, wz1 = 3.8, 4.0
    hz0 = top + (7.0 - wz0) * math.tan(pitch) - 0.02
    hz1 = top + (7.0 - wz1) * math.tan(pitch) - 0.02
    p.prism("wall", [(wz0, top), (wz1, top), (wz1, hz1), (wz0, hz0)], (8.8, 0.0, 0.0), (0, 0, 1), (0, 1, 0), 17.6,
            collide=True)
    p.box("timber", (0.0, top - 0.15, 6.9), (18.0, 0.3, 0.2))
    for sx in (-1, 1):
        p.box("timber", (sx * 8.9, top - 0.15, 5.5), (0.2, 0.3, 3.0))
    for x in (-8.9, -5.6, -2.2, 2.2, 5.6, 8.9):
        p.box("timber", (x, (dy + top - 0.3) / 2, 6.9), (0.22, top - 0.3 - dy, 0.22))
        p.box("band", (x, dy + 1.6, 6.9), (0.26, 0.3, 0.26), collide=False)
    p.balustrade((-8.8, 6.95), (-1.0, 6.95), dy, h=0.85)
    p.balustrade((1.0, 6.95), (8.8, 6.95), dy, h=0.85)
    # painted boards: red and white bands under the eaves of the house front and back
    p.band(-9.0, -5.0, 9.0, 4.0, top - 0.55, 0.22, sides=("front", "back"))
    p.band(-9.0, -5.0, 9.0, 4.0, top - 0.3, 0.12, role="trim", sides=("front", "back"))
    # the horned ridge
    ox = 9.0 + st.overhang
    zr = 1.0
    for sgn in (-1, 1):
        _horn(p, sgn * (ox - 0.3), yr + 0.05, zr, sgn)
    # inside: the exiled king's dais and the court
    p.dais(ix0 + 1.3, -0.5, 1.6, 3.0, h=0.5, ry=PI / 2)
    p.bench(ix0 + 1.0, -0.5, 1.4, 0.5, 0.45, y=dy + 0.5, ry=PI / 2, back=True)
    p.rug(-3.0, -0.5, 3.4, 2.4)
    p.bench(-3.0, iz0 + 0.5, 3.0)
    p.bench(-3.0, iz1 - 0.6, 2.4, ry=PI)
    for x in (-6.0, 1.0):
        p.post(x, iz0 + 0.2, H - 0.1, 0.24, y0=dy, role="timber")
    p.room("audience_hall", ix0, iz0, xp - 0.07, iz1, dy, top - 0.05, fixtures=2)
    p.strongbox(ix1 - 0.6, iz0 + 0.6, s=0.65)
    p.desk(ix1 - 1.4, iz1 - 0.7, 1.2, 0.6, ry=PI)
    p.chest(ix1 - 0.5, -1.5, ry=-PI / 2)
    p.room("pouch_room", xp + 0.07, iz0, ix1, iz1, dy, top - 0.05, fixtures=1)
    p.room("veranda", -9.0, 4.0, 9.0, 7.0, dy, top, enclosed=False, fixtures=0)
    return p


def ys_protecting_power_chancery() -> Piece:
    st = style("hykkousoi")
    p = Piece("ys_protecting_power_chancery", st, "foreign_legation",
              SRC_YS + "; ESPIONAGE-DIPLOMACY-SCOPE s1.1 Tier C (Protecting-Power caretaker compounds: the League of Ys "
              "holds archives, prisoner and ransom rosters, back-channel peace feelers)",
              name="League of Ys neutral Protecting-Power chancery", family="legation",
              types=["foreign_legation", "caretaker_embassy", "protecting_power_chancery"], wealth=0.8)
    mat_set(p, FLAG_HYK)
    p.io = {"ruling": "Ruling #111 Tier C (ESPIONAGE-DIPLOMACY-SCOPE s1.1); Ruling #69 (the Iziz-Voth war)",
            "inputs": ["sealed_diplomatic_archives", "prisoner_rosters", "ransom_coin", "diplomatic_pouch"],
            "outputs": ["peace_feelers", "prisoner_exchanges", "caretaker_custody"],
            "station": "archive_strongroom"}
    p.meta["polity"] = "League of Ys (protecting power)"
    p.meta["placeFor"] = {"settlement": "ys", "row": "Diplomatic Row (godot/ys/ys_town.gd VENUE_LOTS)"}
    y0 = p.ground_slab(-9.3, -7.4, 9.3, 8.4)
    S = K.build_shell(p, 18.0, 12.0, storeys=1, cx=0.0, cz=-1.0, plinth=False, room_name="consular_hall", fixtures=3,
                      roof="dome",
                      front=[Opening(0.0, kind="door", w=1.6, pair=True, style="panel", approach=2.4, inside=2.0)],
                      back=[Opening(0.0, kind="door", w=1.2, approach=2.4, inside=1.8)])
    hH = S.top - y0
    tp = 0.22
    zm = (S.z0 + S.z1) / 2
    p.wall((-3.5, S.z0), (-3.5, S.z1), hH, tp, role="wall_in", probe=False,
           openings=[Opening(-3.0 - zm, kind="door", w=1.0, out=-1, approach=1.3, inside=1.3)])
    p.wall((3.5, S.z1), (3.5, S.z0), hH, tp, role="wall_in", probe=False,
           openings=[Opening(zm - (-3.0), kind="door", w=1.0, out=-1, approach=1.3, inside=1.3)])
    # the sealed archive (west): presses, strongboxes
    p.shelves(S.x0 + 0.25, -1.0, 3.0, 0.4, 2.4, ry=PI / 2, goods="ledgers")
    p.shelves(-6.0, S.z0 + 0.25, 3.6, 0.4, 2.4, ry=0.0, goods="ledgers")
    p.strongbox(-6.0, S.z1 - 0.6, ry=PI, s=0.7)
    p.strongbox(-7.4, S.z1 - 0.6, ry=PI, s=0.6)
    p.room("sealed_archive", S.x0, S.z0, -3.5 - tp / 2, S.z1, y0, S.top - 0.05, fixtures=1)
    # the prisoner and ransom roster office (east)
    p.desk(6.0, S.z0 + 0.7, ry=0.0)
    p.pigeonholes(S.x1 - 0.25, -1.0, 1.6, 1.2, ry=-PI / 2)
    p.bench(6.0, S.z1 - 0.5, 2.0, ry=PI)
    p.room("roster_office", 3.5 + tp / 2, S.z0, S.x1, S.z1, y0, S.top - 0.05, fixtures=1)
    # the consular hall: the back-channel table, a rug
    p.table(0.0, -3.4, 2.2, 1.0)
    p.bench(0.0, -4.2, 1.8)
    p.bench(0.0, -2.6, 1.8, ry=PI)
    p.rug(0.0, 1.4, 2.4, 1.8)
    # the loggia on the quay front: six columns, a flat roof
    hl = 3.4
    pts = [(x, 7.7) for x in (-8.0, -4.8, -1.6, 1.6, 4.8, 8.0)]
    p.colonnade(pts, hl, r=0.22)
    p.roof_flat(-8.7, 5.0, 8.7, 8.2, y0 + hl + 0.35, t=0.22, parapet=0.0)
    p.room("loggia", -8.6, 5.0, 8.6, 8.2, y0, y0 + hl, enclosed=False, fixtures=0)
    # the protecting power's pennant on the roof's front corner
    flagpole(p, 7.6, 3.8, S.top + 0.25, 5.0, 1.8, 0.7)
    room_box(p, "consular_hall", x0=-3.5 + tp / 2, x1=3.5 - tp / 2)
    return p


# ----------------------------------------------------------------------------------------------------------------------
def build() -> list:
    return [artificer_vault(), whisper_cell(), keepwell(), dilihan_library(), locus_master_dome(),
            shell_northern_hq(), ys_legation_dilihan(), ys_legation_hetanini(), ys_protecting_power_chancery()]


NEED_ROOMS = {
    "voth_artificer_vault": ("artificers_hall", "ordinator_guard_room", "artificer_vault", "radio_cage"),
    "ord_whisper_cell": ("whisper_cell",),
    "tal_keepwell_chapterhouse": ("gate_hall", "drum_scriptorium", "whisper_cell", "cipher_watch_room"),
    "dil_library_chapterhouse": ("library", "library_1", "whisper_cell", "relay_watch_room"),
    "geo_locus_master_dome": ("master_hall", "starfish_vault", "retort_works"),
    "geo_shell_northern_hq": ("hq_hall", "hq_hall_1", "bit_redressing_shop", "cracking_still_house"),
    "ys_legation_dilihan": ("audience_hall", "chancery_pouch_room"),
    "ys_legation_hetanini": ("audience_hall", "pouch_room"),
    "ys_protecting_power_chancery": ("consular_hall", "sealed_archive", "roster_office"),
}


def check(pieces, meta_path: Path) -> None:
    doc = json.loads(meta_path.read_text(encoding="utf-8"))
    for p in pieces:
        pm = doc["prototypes"][f"{p.key}#0"]
        doors = [x for x in pm["lighting"]["portals"] if x["kind"] == "door"]
        assert doors, f"{p.key}: no doors"
        for d_ in doors:
            if d_.get("archway"):
                continue
            assert d_["h"] >= 2.2 - 1e-3, f"{p.key}: door {d_['id']} only {d_['h']} m"
            assert d_["w"] >= 0.9, f"{p.key}: door {d_['id']} only {d_['w']} m wide"
        assert pm["tris"] <= 40000, f"{p.key}: {pm['tris']} tris"
        assert abs(pm["lighting"]["bounds"][1]) < 0.005
        names = {r["name"] for r in pm["rooms"]}
        for need in NEED_ROOMS[p.key]:
            assert need in names, f"{p.key}: no {need} room"
        assert pm.get("io") and pm["io"].get("inputs") and pm["io"].get("outputs"), f"{p.key}: io"
        dropped = pm.get("laneDropped") or []
        assert not dropped, f"{p.key}: fittings dropped from door lanes: {dropped}"
        print(f"  ok {p.key} ({pm['culture']}, {pm['venue']}): {pm['w']}x{pm['d']}x{pm['h']} m, {pm['tris']} tris, "
              f"{len(doors)} doors, rooms {sorted(names)}")


if __name__ == "__main__":
    ps = build()
    if "--dry" in sys.argv:
        for p in ps:
            c = p.compile()
            m = c["meta"]
            print(f"  {p.key}: {m['w']}x{m['d']}x{m['h']} m, {sum(len(x['idx']) // 3 for x in c['prims'])} tris, "
                  f"{len([q for q in p.portals if q['kind'] == 'door'])} doors, {len(p.rooms)} rooms, "
                  f"moved {m.get('laneMoved', [])} dropped {m.get('laneDropped', [])}")
        sys.exit(0)
    glb, meta = K.write_pack(PACK, ps, title="Civic orders: the Order's radio rooms, the Voth artificer vault, the "
                             "Geomancer seats and the Ys legations", culture="mixed")
    check(ps, meta)
    print(f"{PACK} OK")
