#!/usr/bin/env python3
"""
godot/tools/build_yuni_campus.py -- the `yuni-campus` native building pack: the Aggonmekki Campus, Yuni's inner city
(openworld/PLAN-YUNI-CITY.md section 3): the Ancients' agricultural and mechanical college ("Ag and Mech"), rebuilt in
patches over a thousand years.

Every Ancient building carries a REBUILD STATE (meta 'rebuildState'), the patchwork with few pieces:
  kept      the Ancient skin as it stood: poured concrete, strip windows, white-metal fins, a thin roof canopy
  patched   the Ancient concrete frame kept, Yuni mud-brick infill where the glass went, shutters, timber floors
  wrapped   a Gaudi shell built round a gutted Ancient core: parabolic arcade, trencadis crown, an egg dome
  replaced  only the Ancient footing left (a broken concrete plinth); a Yuni banco building on it

Precincts and pieces:
  The Engineering quad (the Geomancers' compound and headquarters; LORE 6.9: in Yuni they hold the Cloisters)
    ag_chapterhouse      kept      the Chapterhouse: rock relief-map table, drill cores, the brass gnomon, tiered benches
    ag_drawing_office    patched   drawing office and assay lab: drafting tables, plan chests, assay furnace, balances
    ag_machine_hall      kept      the heavy workshop in the old machine hall: gantry crane, lathes, forge, drill strings
    ag_motor_bay         patched   the motor bay: three roll-door bays, an inspection pit, the parts bench
    ag_geo_barracks      replaced  the barracks of the lizard-rider sixes: bunks, mess, tack racks
    ag_lizard_stable     replaced  the great lizards' stable: sand stalls, troughs, the heat hearth
  The Admo (the Emmo's government)
    ag_chancery          kept      the Emmo's chancery in the rebuilt Ancient office block (three storeys)
    ag_council_hall      wrapped   the council hall where the families choose the Emmo: tiered ring, banners, the seat
    ag_treasury          patched   the treasury vault: grilled counter, strongboxes, counting tables
    ag_records_office    kept      the records office: shelf rows, pigeonholes, clerks' desks
    ag_guard_house       replaced  the guard house: racks, bunks, the gate gun's crew room
  The Libbo (the Great Library)
    ag_reading_room      wrapped   the domed main reading room round the Ancient library's core: radial desks
    ag_stack_tower       kept      a stack tower: three floors of shelves and a stair
    ag_scriptorium       patched   the Order's scriptorium: copying desks and lecterns
    ag_map_room          wrapped   the map room: map tables, chests, the crater globe
    ag_media_cage        kept      the restricted cage of Ancient media nobody can read
  The old departments' houses (the elite)
    ag_house_agronomy    kept      the Agronomy house: the glasshouse frame turned winter garden
    ag_house_veterinary  patched   the Veterinary house
    ag_house_chemistry   wrapped   the Chemistry house (the dyers' and apothecaries' family)
    ag_house_mechanics   replaced  the Mechanics house
  The quads and grounds
    ag_campus_gate       kept      the Ancient gate with UNIV. in stencil capitals (Yuni's own letters: LORE 6.11)
    ag_clock_tower       wrapped   the clock tower
    ag_bell_court        replaced  the bell court
    ag_amphitheatre      kept      the amphitheatre and its stage house
    ag_campus_wall       replaced  a run of the newer Yuni campus wall with a postern

Run:  python godot/tools/build_yuni_campus.py [--dry]
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _yuni_city_common import (  # noqa: E402
    CITY_MATS, PI, Opening, cp, disc_z, io_rec, jars, lantern, part_x, part_z, relief_text, rot_x, rot_y, rot_z, sconce,
    yst, yu_dress, walls, _spec,
)

PACK = "yuni-campus"
SRC = "section 3 (the Aggonmekki Campus)"
STATE_ROLES = {
    "kept": {"wall": "concrete", "wall_in": "concrete_b", "plinth": "slab", "roof": "slab", "trim": "awhite", "floor": "terrazzo"},
    "patched": {"wall": "mudbrick", "wall_in": "render", "plinth": "slab", "roof": "slab", "trim": "concrete", "floor": "boards"},
    "wrapped": {"wall": "fwall", "wall_in": "limewhite", "plinth": "ashlar", "roof": "slab", "trim": "cut", "floor": "mosaicfloor"},
    "replaced": {},
}
ANCIENT_STYLE = dict(window=(2.2, 1.5, 0.9, False), storey_h=3.8, upper_h=3.4, batter=0.0, wall_t=0.35, parapet_h=0.5,
                     cornice=False, ornament="")


def campus_piece(key, name, venue, state, colour="sea", family=None, types=None, wealth=0.85, io=None, src=SRC):
    st = yst(**ANCIENT_STYLE) if state != "replaced" else yst()
    p = cp(key, venue, name, family or venue, types or [venue], wealth, src, io=io, roles=("*",), colour=colour, st=st)
    for role, src in STATE_ROLES[state].items():
        if src in CITY_MATS:
            lib, tint, tile, met, keep = CITY_MATS[src]
            p.add_mat(role, _spec(src, lib, tint, tile, met, keep))
        else:
            p.add_mat(role, p.mats[src])
    p.meta["rebuildState"] = state
    p.meta["precinct"] = None
    return p


def shell(p, w, d, storeys=1, front=None, back=(), left=(), right=(), stair=None, roof="flat", windows=True,
          room="hall", storey_h=None):
    sh = K.build_shell(p, w, d, storeys=storeys, roof=roof, front=front, back=back, left=left, right=right, stair=stair,
                       windows=windows, room_name=room, storey_h=storey_h)
    fr = list(front) if front is not None else [Opening(0.0, kind="door")]
    dress_state(p, sh, front=[o.u for o in fr if o.kind != "window"], back=[o.u for o in back if o.kind != "window"],
                left=[o.u for o in left if o.kind != "window"], right=[o.u for o in right if o.kind != "window"])
    return sh


def _clear(u, us, gap=1.6):
    return all(abs(u - v) > gap and abs(u + v) > gap for v in us)


def dress_state(p, sh, front=(), back=(), left=(), right=()):
    """The rebuild state's outside dress on a shell."""
    state = p.meta["rebuildState"]
    ox0, oz0, ox1, oz1, top = sh.ox0, sh.oz0, sh.ox1, sh.oz1, sh.top
    y0 = sh.floors[0]
    if state == "kept":
        # white-metal fins down the long faces, a band at every floor line and the thin projecting roof canopy
        n = max(2, int((ox1 - ox0) / 2.6))
        for k in range(n + 1):
            x = ox0 + 0.3 + k * (ox1 - ox0 - 0.6) / n
            for z, s, us in ((oz1, 1, front), (oz0, -1, back)):
                if not _clear(x, us):
                    continue
                p.box("awhite", (x, (y0 + top) / 2, z + s * 0.2), (0.14, top - y0, 0.4), collide=False)
        for fy in sh.floors[1:]:
            p.band(ox0, oz0, ox1, oz1, fy - 0.15, 0.3, proj=0.06)
        p.box("awhite", ((ox0 + ox1) / 2, top + 0.35, (oz0 + oz1) / 2), (ox1 - ox0 + 1.4, 0.18, oz1 - oz0 + 1.4), collide=False)
        for (x, z) in ((ox0 - 0.5, oz0 - 0.5), (ox1 + 0.5, oz0 - 0.5), (ox0 - 0.5, oz1 + 0.5), (ox1 + 0.5, oz1 + 0.5)):
            p.box("awhite", (x, (top + 0.35) / 2, z), (0.16, top + 0.35, 0.16), collide=False)
    elif state == "patched":
        # the Ancient frame: concrete piers and floor beams standing proud of the mud infill
        n = max(2, int((ox1 - ox0) / 4.0))
        for k in range(n + 1):
            x = ox0 + k * (ox1 - ox0) / n
            for z, s, us in ((oz1, 1, front), (oz0, -1, back)):
                if not _clear(x, us):
                    continue
                p.box("concrete", (x, (y0 + top) / 2, z + s * 0.12), (0.5, top - y0, 0.3), collide=False)
        m = max(1, int((oz1 - oz0) / 4.0))
        for k in range(m + 1):
            z = oz0 + k * (oz1 - oz0) / m
            for x, s, us in ((ox1, 1, right), (ox0, -1, left)):
                if not _clear(z, us):
                    continue
                p.box("concrete", (x + s * 0.12, (y0 + top) / 2, z), (0.3, top - y0, 0.5), collide=False)
        for fy in sh.floors[1:] + [top]:
            p.band(ox0, oz0, ox1, oz1, fy - 0.25, 0.4, proj=0.14)
        # a timber pergola of drying poles on the roof, jars
        for k in range(3):
            p.box("oak", (ox0 + 1.0 + k * 0.6, top + 1.6, (oz0 + oz1) / 2), (0.1, 0.1, oz1 - oz0 - 1.0), collide=False)
    elif state == "wrapped":
        # trencadis crown band, ceramic-tile parapet cap, parabolic pinnacles at the corners and an egg dome on the roof
        p.band(ox0, oz0, ox1, oz1, top - 0.9, 0.6, proj=0.08)
        for (x, z) in ((ox0, oz0), (ox1, oz0), (ox0, oz1), (ox1, oz1)):
            p.cyl("tile", x, 0.0, z, 0.55, top + 1.2, r_top=0.3, n=12)
            p.lathe("tile2", [(0.0, 0.0), (0.32, 0.0), (0.4, 0.5), (0.3, 1.1), (0.12, 1.5), (0.0, 1.7)], x, top + 1.2, z, n=12)
        r = min(ox1 - ox0, oz1 - oz0) * 0.22
        p.lathe("tile", [(0.0, 0.0), (r, 0.0), (r * 1.05, r * 0.6), (r * 0.8, r * 1.3), (r * 0.35, r * 1.75), (0.0, r * 1.85)],
                (ox0 + ox1) / 2, top + p.style.parapet_h * 0 + 0.25, (oz0 + oz1) / 2, n=20)
        # trencadis panels between the front windows
        n = max(2, int((ox1 - ox0) / 3.2))
        for k in range(n):
            x = ox0 + (k + 0.5) * (ox1 - ox0) / n
            if not _clear(x, front, 1.3):
                continue
            p.box("tile2", (x, y0 + 0.5, oz1 + 0.03), (1.2, 0.6, 0.06), collide=False)
    elif state == "replaced":
        # the broken Ancient footing standing out round the banco house
        pad = 1.4
        p.box("slab", ((ox0 + ox1) / 2, 0.15, oz0 - pad / 2 - 0.1), (ox1 - ox0 + 2 * pad, 0.3, pad))
        p.box("slab", ((ox0 + ox1) / 2 - 0.8, 0.15, oz1 + pad / 2 + 0.1), (ox1 - ox0 + pad, 0.3, pad))
        for k in range(5):
            bh = 0.5 + 0.3 * (k % 3)
            if not _clear(ox0 - pad + 0.3 + k * (ox1 - ox0 + 2 * pad) / 5, back, 1.4):
                continue
            p.box("concrete", (ox0 - pad + 0.3 + k * (ox1 - ox0 + 2 * pad) / 5, bh / 2, oz0 - pad + 0.25),
                  (0.6, bh, 0.4), ry=0.2 * k, collide=False)
        yu_dress(p, ox0, oz0, ox1, oz1, top, toron=True, corners=True, band=True, base=y0, corner_r=0.5)


def fixtures_lamps(p, sh, n=2, kind="electric"):
    """Wall lights along the back wall of the ground room."""
    for k in range(n):
        x = sh.x0 + (k + 0.5) * (sh.x1 - sh.x0) / n
        sconce(p, x, sh.floors[0] + 2.6, sh.z0, "+z", kind=kind)


# ----------------------------------------------------------------------------------------------------------------------
# The Engineering quad
# ----------------------------------------------------------------------------------------------------------------------
def relief_map_table(p, x, z, w=4.0, d=2.6):
    """The Geomancers' rock relief-map table: a heavy timber table carrying a carved stone relief of the crater."""
    y = p.y0
    with p.fitting("relief map table"):
        p.box("mahogany", (x, y + 0.42, z), (w, 0.84, d))
        p.box("ashlar", (x, y + 0.92, z), (w - 0.2, 0.16, d - 0.2))
        # the relief: a ring wall (the crater rim), the rift, the butte, peaks as stepped lumps
        for k in range(28):
            a = k / 28 * 2 * PI
            p.box("rock", (x + math.cos(a) * (w / 2 - 0.4), y + 1.06, z + math.sin(a) * (d / 2 - 0.35)),
                  (0.32, 0.14 + 0.08 * ((k * 7) % 3), 0.22), ry=a, collide=False)
        for k in range(9):
            p.box("basalt", (x - w / 4 + k * 0.22, y + 1.02, z + 0.2 - (k % 2) * 0.15), (0.2, 0.06, 0.5), collide=False)
        p.cyl("rock", x + w * 0.22, y + 1.0, z - d * 0.18, 0.09, 0.22, r_top=0.07, n=8, collide=False)
        p.sphere("glaze", (x - w * 0.15, y + 1.0, z - d * 0.1), 0.35, scale=(1.4, 0.04, 1.0), n=10)


def drill_core_rack(p, x, z, ry=0.0):
    y = p.y0
    with p.fitting("drill cores"):
        p.box("oak", (x, y + 0.9, z), (2.2, 1.8, 0.6), ry=ry)
        c, s = math.cos(ry), math.sin(ry)
        for r in range(4):
            for k in range(6):
                u = -0.9 + k * 0.36
                p.mb.add_cylinder("rock" if (r + k) % 3 else "basalt", 0.05, 0.05, 0.5, n_seg=8,
                                  center=(x + c * u + s * 0.0, y + 0.3 + r * 0.42, z - s * u), rot=rot_y(ry) @ rot_x(PI / 2))


def gnomon(p, x, z):
    y = p.y0
    with p.fitting("brass gnomon"):
        p.cyl("ashlar", x, y, z, 0.6, 0.9, n=12)
        p.cyl("brass", x, y + 0.9, z, 0.55, 0.06, n=20)
        p.box("brass", (x, y + 1.25, z), (0.04, 0.6, 0.5), rot=rot_x(-0.6))
        for k in range(12):
            a = k / 12 * 2 * PI
            p.box("iron", (x + math.cos(a) * 0.45, y + 0.965, z + math.sin(a) * 0.45), (0.12, 0.01, 0.02), ry=-a,
                  collide=False)


def ag_chapterhouse():
    p = campus_piece("ag_chapterhouse", "Geomancers' Chapterhouse (Engineering quad)", "guild_hall", "kept",
                     family="geomancer_hq", types=["guild_hall", "geomancer"])
    sh = shell(p, 24.0, 16.0, storeys=1, front=[Opening(0.0, kind="door", w=2.4, h=3.0, style="banded")],
               back=[Opening(-8.0, kind="door")], storey_h=6.0, room="chapterhouse")
    y0 = sh.floors[0]
    relief_map_table(p, 0.0, -0.5, 5.0, 3.2)
    for k in range(3):
        p.bench(-6.0 - k * 0.0, -3.6 + k * 1.5, 0.45, 0.45) if False else None
    # tiered benches on three sides of the table
    for tier in range(2):
        hy = y0 + tier * 0.45
        p.box("boards", (0.0, hy + 0.22, sh.z0 + 1.0 + tier * 0.9), (14.0, 0.45, 0.9))
        for s in (-1, 1):
            p.box("boards", (s * (8.0 + tier * 0.9), hy + 0.22, -1.5), (0.9, 0.45, 6.0))
    drill_core_rack(p, sh.x1 - 0.5, 3.6, ry=-PI / 2)
    drill_core_rack(p, sh.x0 + 0.5, 3.6, ry=PI / 2)
    gnomon(p, -6.0, 4.5)
    p.shelves(6.0, sh.z1 - 0.3, 3.0, 0.4, 2.2, ry=PI, goods="scrolls")
    # the Geomancers' banner: a hanging cloth with the brass sign of the guild
    p.quad("oilskin", [(-1.0, y0 + 5.6, sh.z0 + 0.1), (1.0, y0 + 5.6, sh.z0 + 0.1), (1.0, y0 + 2.8, sh.z0 + 0.1),
                       (-1.0, y0 + 2.8, sh.z0 + 0.1)])
    p.cyl("brass", 0.0, y0 + 3.8, sh.z0 + 0.14, 0.35, 0.04, n=16, collide=False)
    fixtures_lamps(p, sh, 3)
    return p


def ag_drawing_office():
    p = campus_piece("ag_drawing_office", "Geomancers' drawing office and assay lab", "workshop", "patched",
                     family="geomancer_hq", types=["workshop", "geomancer"],
                     io=io_rec("Geomancer surveyors and assayers", ["ore_samples", "drill_cores", "paper"],
                               ["survey_plans", "assays"], "drafting_tables"))
    sh = shell(p, 18.0, 11.0, storeys=1, front=[Opening(-4.0, kind="door", style="banded")], room="drawing_office")
    y0 = sh.floors[0]
    part_z(p, 2.0, sh.z0, sh.z1, sh.top - y0, doors=[(-1.0, dict(kind="door", w=1.0))])
    for k in range(3):
        x = -6.5 + k * 2.6
        with p.fitting("drafting table"):
            p.box("oak", (x, y0 + 0.9, -1.5), (1.6, 0.06, 1.1), rot=rot_x(-0.3))
            for sx in (-0.7, 0.7):
                p.box("oak", (x + sx, y0 + 0.45, -1.5), (0.08, 0.9, 0.8))
    p.shelves(-5.0, sh.z0 + 0.3, 4.0, 0.6, 1.0, goods="ledgers")
    # the assay lab: furnace, balance bench, jars of reagents
    p.furnace(sh.x1 - 1.2, sh.z0 + 1.2, w=1.4, d=1.2, h=1.7)
    p.counter(5.0, sh.z1 - 0.8, 3.0, 0.7)
    jars(p, 4.0, sh.z1 - 0.8, n=4, y=y0 + 1.0, s=0.5, lid=True)
    p.table(5.0, -0.8, 1.8, 0.8)
    with p.fitting("balance"):
        p.box("brass", (5.0, y0 + 0.95, -0.8), (0.04, 0.4, 0.04))
        p.box("brass", (5.0, y0 + 1.15, -0.8), (0.5, 0.02, 0.02))
    fixtures_lamps(p, sh, 2, kind="brass")
    p.room("assay_lab", 2.1, sh.z0, sh.x1, sh.z1, y0, sh.top - 0.02, fixtures=1)
    return p


def lathe_machine(p, x, z, ry=0.0):
    y = p.y0
    with p.fitting("lathe"):
        p.box("painted", (x, y + 0.45, z), (2.6, 0.9, 0.7), ry=ry)
        c, s = math.cos(ry), math.sin(ry)
        p.box("painted", (x - c * 1.0, y + 1.15, z + s * 1.0), (0.6, 0.5, 0.6), ry=ry)
        p.mb.add_cylinder("steel", 0.08, 0.08, 1.6, n_seg=10, center=(x + c * 0.1, y + 1.15, z - s * 0.1),
                          rot=rot_y(ry) @ rot_z(PI / 2))
        p.box("painted", (x + c * 1.0, y + 1.1, z - s * 1.0), (0.4, 0.4, 0.4), ry=ry)


def ag_machine_hall():
    p = campus_piece("ag_machine_hall", "Geomancers' heavy workshop (the old machine hall)", "workshop", "kept",
                     family="geomancer_hq", types=["workshop", "geomancer"],
                     io=io_rec("Geomancer mechanics and smiths", ["iron", "salvage", "coal"],
                               ["drill_bits", "pump_parts", "engine_repairs"], "lathes"))
    sh = shell(p, 30.0, 18.0, storeys=1, front=[Opening(-6.0, kind="gate", w=4.0, h=4.6, style="banded"),
                                                  Opening(8.0, kind="door")], storey_h=9.0, room="machine_hall")
    y0 = sh.floors[0]
    # the gantry crane on runway beams along the long walls
    with p.fitting("gantry"):
        for z in (sh.z0 + 0.4, sh.z1 - 0.4):
            p.box("painted", (0.0, y0 + 7.4, z), (sh.x1 - sh.x0, 0.4, 0.3), collide=False)
        p.box("hazard", (4.0, y0 + 7.8, 0.0), (0.6, 0.5, sh.z1 - sh.z0 - 0.8), collide=False)
        p.box("dsteel", (4.0, y0 + 7.4, 1.5), (1.0, 0.5, 1.0), collide=False)
        p.tube("iron", (4.0, y0 + 7.2, 1.5), (4.0, y0 + 3.0, 1.5), 0.02)
    for k in range(3):
        lathe_machine(p, -9.0 + k * 4.0, sh.z0 + 1.6)
    p.forge(sh.x1 - 2.0, sh.z0 + 2.0)
    p.anvil(sh.x1 - 3.6, sh.z0 + 3.2)
    # drill strings racked against the right wall
    with p.fitting("drill strings"):
        for k in range(10):
            p.tube("steel", (sh.x1 - 0.4, y0 + 0.1, -4.0 + k * 0.4), (sh.x1 - 0.9, y0 + 6.0, -4.0 + k * 0.4), 0.07)
        p.box("oak", (sh.x1 - 0.3, y0 + 0.2, -2.0), (0.4, 0.4, 4.4))
    p.crates(-10.0, 5.0, n=6)
    p.table(2.0, 4.0, 3.0, 1.0)
    p.barrel(9.0, 6.0)
    p.barrel(9.7, 6.2)
    fixtures_lamps(p, sh, 4)
    return p


def ag_motor_bay():
    p = campus_piece("ag_motor_bay", "Geomancers' motor bay", "workshop", "patched", family="geomancer_hq",
                     types=["workshop", "geomancer", "vehicle"],
                     io=io_rec("Geomancer motor fitters", ["petrol", "salvage", "rubber"], ["running_vehicles"], "pit"))
    sh = shell(p, 20.0, 12.0, storeys=1, front=[Opening(-6.0, kind="gate", w=3.6, h=3.6, style="banded"),
                                                  Opening(0.0, kind="gate", w=3.6, h=3.6, style="banded"),
                                                  Opening(6.0, kind="gate", w=3.6, h=3.6, style="banded")],
               back=[Opening(7.5, kind="door")], storey_h=4.8, room="motor_bay", windows=False)
    y0 = sh.floors[0]
    # the inspection pit (a rimmed slot with steps at one end), a parts bench, tyres, a fuel drum
    with p.fitting("inspection pit"):
        for s in (-1, 1):
            p.box("hazard", (0.0 + s * 0.7, y0 + 0.03, -1.0), (0.12, 0.06, 6.0), collide=False)
        p.box("dsteel", (0.0, y0 + 0.005, -1.0), (1.3, 0.01, 6.0), collide=False)
    p.counter(-6.0, sh.z0 + 0.6, 4.0, 0.7)
    p.rack(6.0, sh.z0 + 0.5, w=3.0)
    for k in range(4):
        p.cyl("rubber", 8.6, y0 + k * 0.26, -2.0, 0.42, 0.24, n=14)
    p.barrel(8.6, 1.0)
    fixtures_lamps(p, sh, 3, kind="brass")
    return p


def ag_geo_barracks():
    p = campus_piece("ag_geo_barracks", "Barracks of the Geomancers' lizard-rider sixes", "barracks", "replaced",
                     family="geomancer_hq", types=["barracks", "geomancer"])
    sh = shell(p, 16.0, 9.0, storeys=1, front=[Opening(-5.0, kind="door", style="banded")], room="barracks")
    for k in range(6):
        p.bunk(sh.x0 + 0.6 + k * 1.3 + 3.0, sh.z0 + 1.1, ry=0.0) if k < 6 else None
    p.table(-4.0, 0.8, 2.4, 0.9)
    p.bench(-4.0, 1.6, 2.4)
    p.bench(-4.0, 0.0, 2.4)
    p.rack(sh.x1 - 0.5, 2.0, w=2.0, ry=-PI / 2)
    p.hearth(sh.x0 + 1.0, 2.6)
    return p


def ag_lizard_stable():
    p = campus_piece("ag_lizard_stable", "Stable of the Geomancers' great lizards", "stable", "replaced",
                     family="geomancer_hq", types=["stable", "geomancer"])
    sh = shell(p, 20.0, 11.0, storeys=1, front=[Opening(0.0, kind="gate", w=3.2, h=3.2, style="banded")],
               storey_h=4.4, room="stable", windows=True)
    y0 = sh.floors[0]
    p.box("dirt", (0.0, y0 + 0.01, 0.0), (sh.x1 - sh.x0 - 0.2, 0.02, sh.z1 - sh.z0 - 0.2), collide=False)
    for k in range(4):
        x = sh.x0 + 2.2 + k * 4.4
        p.pen(x - 2.0, sh.z0 + 0.2, x + 2.0, sh.z0 + 4.2, h=1.4, gate_side="front")
        p.trough(x, sh.z0 + 0.7, w=1.6)
    p.hearth(sh.x1 - 1.2, 2.8, w=1.6)
    p.sacks(sh.x0 + 1.2, 3.0, n=4)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# The Admo
# ----------------------------------------------------------------------------------------------------------------------
def ag_chancery():
    p = campus_piece("ag_chancery", "The Emmo's chancery (the Admo)", "office", "kept", family="admo",
                     types=["office", "government"], wealth=0.95)
    sh = shell(p, 22.0, 14.0, storeys=3, front=[Opening(0.0, kind="door", w=2.4, h=3.0, style="banded")],
               stair={"x": 8.0, "z": -4.8, "dir": "+z", "w": 1.3}, room="reception")
    y0, y1, y2 = sh.floors
    # reception: the clerks' counter, benches for petitioners
    p.counter(0.0, -2.0, 6.0, 0.8, grille=False)
    p.bench(-6.0, 3.5, 3.0)
    p.bench(-6.0, 1.5, 3.0)
    with p.level(y1):
        for k in range(3):
            p.desk(-7.0 + k * 3.5, -2.0, 1.4, 0.7)
        p.shelves(-6.0, sh.z0 + 0.3, 4.0, 0.4, 2.0, goods="ledgers")
    with p.level(y2):
        # the Emmo's office: a great desk, the families' chairs
        p.desk(-3.0, -1.0, 2.4, 1.0)
        p.rug(-3.0, 1.0, 4.0, 3.0)
        p.bench(-3.0, 3.0, 3.0, back=True)
        p.strongbox(-8.0, sh.z0 + 0.6)
    fixtures_lamps(p, sh, 3)
    return p


def ag_council_hall():
    p = campus_piece("ag_council_hall", "The council hall where the families choose the Emmo", "temple", "wrapped",
                     colour="night", family="admo", types=["council_hall", "government"], wealth=0.95)
    R, H = 13.0, 8.0
    p.ground_slab(-R - 0.6, -R - 0.6, R + 0.6, R + 0.6, h=0.4, role="plinth")
    y0 = p.y0
    p.ring_wall(0.0, 0.0, R, H, t=0.6, n=40, role="fwall", y0=y0, gaps=[
        (0.0, 3.0, Opening(0.0, kind="door", w=2.4, h=3.2, style="banded")),
        (PI * 0.5, 2.0, Opening(0.0, kind="window", w=1.6, h=2.6, sill=2.0)),
        (PI * 1.5, 2.0, Opening(0.0, kind="window", w=1.6, h=2.6, sill=2.0)),
        (PI * 0.75, 2.0, Opening(0.0, kind="window", w=1.6, h=2.6, sill=2.0)),
        (PI * 1.25, 2.0, Opening(0.0, kind="window", w=1.6, h=2.6, sill=2.0))])
    crown = p.roof_dome(0.0, 0.0, R + 0.4, y0 + H, rise=7.0, t=0.3, role="tile", n=40, drum_h=0.0, inner_role="limewhite")
    # the tiered ring of the families' benches (three tiers), open toward the door
    for tier in range(3):
        rr = 5.5 + tier * 1.3
        for k in range(16):
            a = PI * 0.25 + k / 16 * PI * 1.5
            p.box("mahogany", (rr * math.sin(a), y0 + 0.25 + tier * 0.45, rr * math.cos(a)), (2.0, 0.5 + tier * 0.9, 1.1),
                  ry=a, collide=True)
    # the Emmo's seat on a dais at the back, the families' banners on the drum
    p.dais(0.0, -R + 2.4, 3.0, 1.6, h=0.6)
    with p.fitting("seat"):
        p.box("gilt", (0.0, y0 + 1.1, -R + 2.0), (1.0, 1.0, 0.8))
        p.box("gilt", (0.0, y0 + 1.9, -R + 1.7), (1.0, 1.6, 0.15))
    for k in range(10):
        a = PI * 0.2 + k / 9 * PI * 1.6
        x, z = (R - 0.4) * math.sin(a), (R - 0.4) * math.cos(a)
        tx, tz = math.cos(a), -math.sin(a)
        col = ("tile", "tile2", "stripe", "oilskin", "accent")[k % 5]
        p.quad(col, [(x - tx * 0.6, y0 + 6.6, z - tz * 0.6), (x + tx * 0.6, y0 + 6.6, z + tz * 0.6),
                     (x + tx * 0.6, y0 + 3.8, z + tz * 0.6), (x - tx * 0.6, y0 + 3.8, z - tz * 0.6)])
    # the parabolic porch on the front, trencadis on its arch
    for s in (-1, 1):
        p.cyl("tile2", s * 2.0, y0, R + 1.8, 0.4, 4.2, r_top=0.3, n=12)
    p.box("tile", (0.0, y0 + 4.4, R + 1.8), (4.8, 0.5, 1.0), collide=False)
    p.box("slab", (0.0, y0 + 4.75, R + 1.3), (5.0, 0.2, 2.2), collide=False)
    p.fixture((0.0, crown - 2.0, 0.0), kind="ceiling", ceil_y=crown - 0.5, rng=18.0, amp=1.2, lamp_kind="ring")
    p.room("council_hall", -R + 0.6, -R + 0.6, R - 0.6, R - 0.6, y0, y0 + H - 0.02, fixtures=1)
    return p


def ag_treasury():
    p = campus_piece("ag_treasury", "The Emmo's treasury", "treasury", "patched", family="admo",
                     types=["treasury", "government"], wealth=0.95)
    sh = shell(p, 12.0, 10.0, storeys=1, front=[Opening(0.0, kind="door", style="banded", locked=False)],
               room="treasury", windows=False)
    y0 = sh.floors[0]
    p.counter(0.0, 1.8, 6.0, 0.7, grille=True)
    for k in range(5):
        p.strongbox(-4.0 + k * 2.0, sh.z0 + 0.6)
    p.table(-2.0, -1.0, 2.0, 1.0)
    p.table(2.4, -1.0, 2.0, 1.0)
    p.chest(sh.x1 - 0.8, -1.0, ry=-PI / 2)
    fixtures_lamps(p, sh, 2, kind="brass")
    return p


def ag_records_office():
    p = campus_piece("ag_records_office", "The Admo's records office", "office", "kept", family="admo",
                     types=["office", "records", "government"])
    sh = shell(p, 18.0, 12.0, storeys=1, front=[Opening(-6.0, kind="door")], room="records")
    for k in range(4):
        p.shelves(-5.0 + k * 3.4, -1.6, 2.6, 0.5, 2.4, goods="ledgers" if k % 2 else "scrolls")
    p.pigeonholes(sh.x1 - 0.3, 2.6, w=2.4, h=1.6, ry=-PI / 2)
    for k in range(3):
        p.desk(-4.0 + k * 3.0, 3.6, 1.4, 0.7, ry=PI)
    fixtures_lamps(p, sh, 3)
    return p


def ag_guard_house():
    p = campus_piece("ag_guard_house", "The Admo's guard house", "barracks", "replaced", family="admo",
                     types=["barracks", "guard", "government"])
    sh = shell(p, 10.0, 8.0, storeys=1, front=[Opening(-2.0, kind="door", style="banded")], room="guard_room")
    p.rack(sh.x0 + 0.5, 0.0, w=2.0, ry=PI / 2)
    p.bunk(sh.x1 - 1.0, sh.z0 + 1.2, ry=PI / 2)
    p.bunk(sh.x1 - 2.2, sh.z0 + 1.2, ry=PI / 2)
    p.table(0.0, -0.8, 1.6, 0.8)
    p.hearth(sh.x0 + 1.0, sh.z0 + 0.8)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# The Libbo, the Great Library
# ----------------------------------------------------------------------------------------------------------------------
def ag_reading_room():
    p = campus_piece("ag_reading_room", "The Great Library's domed reading room", "library", "wrapped", colour="sea",
                     family="libbo", types=["library"], wealth=0.9)
    R, H = 14.0, 9.0
    p.ground_slab(-R - 0.6, -R - 0.6, R + 0.6, R + 0.6, h=0.5, role="plinth")
    y0 = p.y0
    gaps = [(0.0, 3.2, Opening(0.0, kind="door", w=2.6, h=3.4, style="banded"))]
    for k in range(1, 8):
        gaps.append((k * PI / 4, 2.0, Opening(0.0, kind="window", w=1.4, h=3.0, sill=3.2)))
    p.ring_wall(0.0, 0.0, R, H, t=0.7, n=48, role="fwall", y0=y0, gaps=gaps)
    crown = p.roof_dome(0.0, 0.0, R + 0.5, y0 + H, rise=9.0, t=0.35, role="tile", n=48, drum_h=1.2, inner_role="limewhite")
    # the Ancient core: the library's white concrete drum in the middle (the old catalogue hall) with its issue desk
    p.ring_wall(0.0, 0.0, 3.2, 3.6, t=0.4, n=24, role="concrete", y0=y0, gaps=[
        (0.0, 1.6, Opening(0.0, kind="door", w=1.0, h=2.3))])
    p.roof_flat(-3.4, -3.4, 3.4, 3.4, y0 + 3.6, t=0.2, parapet=0.4) if False else None
    p.lathe("concrete", [(0.0, 0.0), (3.6, 0.0), (3.6, 0.25), (0.0, 0.25)], 0.0, y0 + 3.6, 0.0, n=24)
    # radial reading desks between the core and the shelves; shelves round the drum wall
    for k in range(12):
        a = (k + 0.5) / 12 * 2 * PI
        if abs(((a + PI) % (2 * PI)) - PI) < 0.35:
            continue
        x, z = 7.0 * math.sin(a), 7.0 * math.cos(a)
        p.table(x, z, 2.6, 0.9, ry=a + PI / 2)
    for k in range(16):
        a = (k + 0.5) / 16 * 2 * PI
        if abs(((a + PI) % (2 * PI)) - PI) < 0.3:
            continue
        x, z = (R - 0.7) * math.sin(a), (R - 0.7) * math.cos(a)
        p.shelves(x, z, 3.6, 0.45, 2.6, ry=a + PI, goods="scrolls" if k % 3 else "ledgers")
    # a gallery ring at 4 m reached by a stair
    p.fixture((0.0, crown - 3.0, 0.0), kind="ceiling", ceil_y=crown - 0.8, rng=20.0, amp=1.4, lamp_kind="ring")
    p.room("reading_room", -R + 0.7, -R + 0.7, R - 0.7, R - 0.7, y0, y0 + H - 0.02, fixtures=2)
    return p


def ag_stack_tower():
    p = campus_piece("ag_stack_tower", "A stack tower of the Great Library", "library", "kept", family="libbo",
                     types=["library", "stacks"])
    sh = shell(p, 10.0, 10.0, storeys=3, front=[Opening(-2.4, kind="door")], stair={"x": 2.4, "z": -3.9, "dir": "+z", "w": 1.1},
               room="stacks", windows=True)
    for i, fy in enumerate(sh.floors):
        with p.level(fy):
            for k in range(3):
                p.shelves(-3.2 + k * 1.6, -1.0, 2.6, 0.45, 2.2 if i else 2.4, ry=PI / 2, goods="ledgers" if (i + k) % 2 else "scrolls")
    fixtures_lamps(p, sh, 1)
    return p


def ag_scriptorium():
    p = campus_piece("ag_scriptorium", "The Order's scriptorium", "library", "patched", family="libbo",
                     types=["library", "order"])
    sh = shell(p, 16.0, 10.0, storeys=1, front=[Opening(0.0, kind="door")], room="scriptorium")
    y0 = sh.floors[0]
    for r in range(2):
        for k in range(4):
            x, z = -5.4 + k * 3.6, -2.6 + r * 2.8
            with p.fitting("copy desk"):
                p.box("oak", (x, y0 + 0.85, z), (1.2, 0.06, 0.8), rot=rot_x(-0.25))
                p.box("oak", (x, y0 + 0.42, z), (1.0, 0.84, 0.5))
                p.box("oak", (x, y0 + 0.24, z + 0.75), (0.5, 0.48, 0.4))
    p.shelves(sh.x0 + 0.3, 0.0, 3.0, 0.4, 2.2, ry=PI / 2, goods="scrolls")
    p.chest(sh.x1 - 0.8, -2.0, ry=-PI / 2)
    # the Order's saffron hanging
    p.quad("oilskin", [(-1.2, y0 + 3.4, sh.z0 + 0.1), (1.2, y0 + 3.4, sh.z0 + 0.1), (1.2, y0 + 1.4, sh.z0 + 0.1),
                       (-1.2, y0 + 1.4, sh.z0 + 0.1)])
    fixtures_lamps(p, sh, 2, kind="brass")
    return p


def ag_map_room():
    p = campus_piece("ag_map_room", "The Great Library's map room", "library", "wrapped", colour="orchard",
                     family="libbo", types=["library", "maps"])
    sh = shell(p, 16.0, 12.0, storeys=1, front=[Opening(0.0, kind="door", style="banded")], room="map_room", storey_h=5.0)
    y0 = sh.floors[0]
    for x in (-4.0, 4.0):
        p.table(x, -1.0, 3.0, 1.8)
        p.box("canvas", (x, y0 + 0.79, -1.0), (2.6, 0.01, 1.4), collide=False)
    # the crater globe: a painted sphere on a brass meridian stand
    with p.fitting("globe"):
        p.cyl("mahogany", 0.0, y0, 2.6, 0.5, 0.8, r_top=0.3, n=12)
        p.sphere("glaze", (0.0, y0 + 1.5, 2.6), 0.7, n=20)
        p.mb.add_torus("brass", 0.78, 0.03, n_maj=24, n_min=6, rot=rot_x(PI / 2) @ rot_y(0.4), offset=(0.0, y0 + 1.5, 2.6))
    for k in range(3):
        p.chest(sh.x0 + 0.8, -3.0 + k * 1.4, ry=PI / 2)
    for k in range(3):
        x = -5.0 + k * 5.0
        p.quad("canvas", [(x - 1.6, y0 + 3.6, sh.z0 + 0.06), (x + 1.6, y0 + 3.6, sh.z0 + 0.06), (x + 1.6, y0 + 1.4, sh.z0 + 0.06),
                          (x - 1.6, y0 + 1.4, sh.z0 + 0.06)])
    fixtures_lamps(p, sh, 2)
    return p


def ag_media_cage():
    p = campus_piece("ag_media_cage", "The restricted cage of Ancient media", "library", "kept", family="libbo",
                     types=["library", "restricted"])
    sh = shell(p, 12.0, 9.0, storeys=1, front=[Opening(0.0, kind="door", style="banded")], room="media_cage",
               windows=False)
    y0 = sh.floors[0]
    p.cell_front((sh.x0, 0.0), (sh.x1, 0.0), 2.8, gate_u=0.0, gate_w=1.2)
    for k in range(4):
        x = -4.2 + k * 2.8
        with p.fitting("media cases"):
            p.box("awhite", (x, y0 + 1.1, sh.z0 + 0.4), (2.2, 2.2, 0.5))
            for r in range(5):
                for c in range(7):
                    p.box("plastic", (x - 0.9 + c * 0.3, y0 + 0.3 + r * 0.42, sh.z0 + 0.68), (0.2, 0.3, 0.04), collide=False)
    with p.fitting("reels"):
        for k in range(3):
            p.mb.add_cylinder("plastic", 0.25, 0.25, 0.05, n_seg=16, center=(-2.0 + k * 0.6, y0 + 0.9, -2.6),
                              rot=rot_x(PI / 2))
    p.table(-2.0, -2.6, 2.0, 0.8)
    p.desk(3.0, 2.6, 1.4, 0.7, ry=PI)
    fixtures_lamps(p, sh, 2)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# The old departments' houses
# ----------------------------------------------------------------------------------------------------------------------
def dept_house(key, name, state, colour, extra):
    p = campus_piece(key, name, "house", state, colour=colour, family="dept_house", types=["house", "residence", "elite"],
                     wealth=0.9)
    sh = shell(p, 16.0, 12.0, storeys=2, front=[Opening(-3.0, kind="door", style="banded")],
               stair={"x": 5.6, "z": -4.6, "dir": "+z", "w": 1.1}, room="hall")
    y0, y1 = sh.floors
    p.table(-2.0, -1.0, 2.6, 1.0)
    p.bench(-2.0, -2.0, 2.6)
    p.rug(-2.0, 1.8, 3.0, 2.0)
    p.hearth(sh.x0 + 1.0, -3.0)
    with p.level(y1):
        p.bed(-4.0, -3.0)
        p.bed(-1.6, -3.0)
        p.chest(-5.6, 2.0, ry=PI / 2)
        p.rug(-2.0, 1.0, 3.0, 2.0)
    extra(p, sh)
    fixtures_lamps(p, sh, 2, kind="brass" if state in ("patched", "replaced") else "electric")
    return p


def _agronomy(p, sh):
    # the winter garden: the Ancient glasshouse's white frame on the garden side, planting tubs under it
    y0 = sh.floors[0]
    with p.fitting("glasshouse frame"):
        x0, x1, z0, z1 = sh.ox0, sh.ox1, sh.oz1, sh.oz1 + 6.0
        for k in range(7):
            x = x0 + k * (x1 - x0) / 6
            p.box("awhite", (x, y0 + 2.2, z1), (0.12, 4.4, 0.12))
            p.box("awhite", (x, y0 + 4.7, (z0 + z1) / 2), (0.1, 0.1, z1 - z0), rot=rot_x(0.18), collide=False)
        p.box("awhite", ((x0 + x1) / 2, y0 + 4.4, z1), (x1 - x0, 0.14, 0.14), collide=False)
        for k in range(6):
            x = x0 + 1.4 + k * (x1 - x0 - 2.8) / 5
            p.cyl("terracotta", x, y0, z1 - 1.8, 0.5, 0.6, r_top=0.6, n=12)
            p.sphere("dirt", (x, y0 + 0.62, z1 - 1.8), 0.5, scale=(1, 0.2, 1), n=10)


def _veterinary(p, sh):
    y0 = sh.floors[0]
    p.table(3.4, 2.6, 2.0, 1.0)
    p.shelves(sh.x1 - 0.3, 2.0, 2.0, 0.35, 1.8, ry=-PI / 2, goods="jars")
    p.pen(sh.ox1 + 0.5, sh.oz0, sh.ox1 + 5.0, sh.oz0 + 5.0, h=1.2, gate_side="left")


def _chemistry(p, sh):
    p.still(3.6, 2.6)
    p.vat(1.6, 3.0, r=0.6, h=0.9)
    jars(p, sh.x1 - 0.8, 0.0, n=4, y=sh.floors[0], s=0.7, along="z")


def _mechanics(p, sh):
    p.anvil(3.4, 2.8)
    p.rack(sh.x1 - 0.5, 0.5, w=1.6, ry=-PI / 2)


# ----------------------------------------------------------------------------------------------------------------------
# The quads and grounds
# ----------------------------------------------------------------------------------------------------------------------
def ag_campus_gate():
    p = campus_piece("ag_campus_gate", "The Aggonmekki gate (UNIV.)", "gatehouse", "kept", family="campus_grounds",
                     types=["gatehouse", "gate"])
    W, D, H = 21.0, 7.0, 9.0
    p.ground_slab(-W / 2, -D / 2, W / 2, D / 2, h=0.3, role="slab")
    y0 = p.y0
    # two gate lodges joined by a deep concrete lintel carrying the stencil capitals; the gate passage between them
    for s in (-1, 1):
        cx = s * 7.0
        p.rect_walls(cx - 3.3, -D / 2 + 0.2, cx + 3.3, D / 2 - 0.2, 4.2, t=0.35, sides={
            "front": [Opening(1.4 * s, kind="door", w=1.1, h=2.3, style="banded"),
                      Opening(-1.2 * s, kind="window", w=1.4, h=1.2, sill=1.2)]})
        p.roof_flat(cx - 3.5, -D / 2, cx + 3.5, D / 2, y0 + 4.2, t=0.25, parapet=0)
        p.room(f"lodge_{'w' if s < 0 else 'e'}", cx - 3.15, -D / 2 + 0.38, cx + 3.15, D / 2 - 0.38, y0, y0 + 4.18, fixtures=1)
    for s in (-1, 1):
        p.box("concrete", (s * 3.0, y0 + H / 2, 0.0), (0.8, H, D))
    p.box("concrete", (0.0, y0 + H - 1.2, 0.0), (W - 0.6, 2.4, D))
    for s in (-1, 1):
        p.box("concrete", (s * 7.0, (y0 + 4.2 + y0 + H - 2.4) / 2, 0.0), (6.6, H - 2.4 - 4.2, D - 0.4))
    p.box("awhite", (0.0, y0 + H + 0.1, 0.0), (W + 1.0, 0.2, D + 1.0), collide=False)
    relief_text(p, "awhite", "UNIV.", (-3.6, y0 + H - 1.55, D / 2 + 0.005), ch=1.4, depth=0.05, face="+z")
    relief_text(p, "awhite", "UNIV.", (3.6, y0 + H - 1.55, -D / 2 - 0.005), ch=1.4, depth=0.05, face="-z")
    # the passage: a pair of iron gates (always open by day) and the gate gun's empty mount
    p.wall((-2.6, 0.0), (2.6, 0.0), 4.2, t=0.15, role="iron", openings=[Opening(0.0, kind="gate", w=4.4, h=3.8,
                                                                                 style="banded")])
    for s in (-1, 1):
        sconce(p, s * 2.6, y0 + 5.0, D / 2, "+z")
    return p


def ag_clock_tower():
    p = campus_piece("ag_clock_tower", "The campus clock tower", "tower", "wrapped", colour="fire", family="campus_grounds",
                     types=["tower", "clock"])
    sh = shell(p, 8.0, 8.0, storeys=4, front=[Opening(0.0, kind="door")], stair={"x": -2.8, "z": -3.55, "dir": "+z", "w": 0.9},
               room="tower_foot", windows=False)
    top = sh.top
    # four clock faces near the top, under the dome
    for (x, z, f) in ((0.0, sh.oz1, "+z"), (0.0, sh.oz0, "-z"), (sh.ox1, 0.0, "+x"), (sh.ox0, 0.0, "-x")):
        yaw = {"+z": 0.0, "-z": PI, "+x": PI / 2, "-x": -PI / 2}[f]
        R = rot_y(yaw)
        c = (x, top - 1.8, z)
        p.mb.add_cylinder("ceramicw", 1.4, 1.4, 0.15, n_seg=28, center=c, rot=R @ rot_x(PI / 2))
        p.mb.add_torus("gilt", 1.45, 0.07, n_maj=28, n_min=6, rot=R @ rot_x(PI / 2), offset=c)
        for k in range(12):
            a = k / 12 * 2 * PI
            v = R @ [math.cos(a) * 1.15, math.sin(a) * 1.15, 0.1]
            p.box("iron", (c[0] + v[0], c[1] + v[1], c[2] + v[2]), (0.08, 0.22, 0.03), rot=R @ rot_z(a + PI / 2), collide=False)
        v = R @ [0.0, 0.45, 0.12]
        p.box("iron", (c[0] + v[0], c[1] + v[1], c[2] + v[2]), (0.08, 0.9, 0.03), rot=R, collide=False)
        v = R @ [0.3, 0.0, 0.12]
        p.box("iron", (c[0] + v[0], c[1] + v[1], c[2] + v[2]), (0.6, 0.08, 0.03), rot=R, collide=False)
    fixtures_lamps(p, sh, 1)
    return p


def ag_bell_court():
    p = campus_piece("ag_bell_court", "The campus bell court", "shrine", "replaced", family="campus_grounds",
                     types=["court", "bell"])
    W = 14.0
    p.ground_slab(-W / 2, -W / 2, W / 2, W / 2, h=0.25, role="flag")
    y0 = p.y0
    # a covered arcade along the back with the bell frame in its middle bay
    p.rect_walls(-5.0, -W / 2 + 0.6, 5.0, -W / 2 + 4.0, 3.4, t=0.4, sides={
        "front": [Opening(-3.0, kind="arch", w=2.0, h=2.6, arch="round"), Opening(0.0, kind="door", w=1.6, h=2.6,
                                                                                    style="banded"),
                  Opening(3.0, kind="arch", w=2.0, h=2.6, arch="round")]})
    p.roof_flat(-5.2, -W / 2 + 0.4, 5.2, -W / 2 + 4.2, y0 + 3.4, parapet=0.5)
    p.compound_wall(-W / 2, -W / 2, W / 2, W / 2, 2.8, gates={"front": [Opening(0.0, kind="gate", w=2.0, h=2.4,
                                                                                  style="banded")]})
    with p.fitting("bell frame"):
        for s in (-1, 1):
            p.box("oak", (s * 1.2, y0 + 6.2, -W / 2 + 2.3), (0.3, 5.6, 0.3))
        p.box("oak", (0.0, y0 + 9.0, -W / 2 + 2.3), (3.0, 0.35, 0.4))
        p.lathe("bronze" if "bronze" in p.mats else "brass", [(0.0, 0.0), (0.7, 0.0), (0.55, 0.3), (0.45, 0.9),
                                                              (0.3, 1.1), (0.0, 1.15)], 0.0, y0 + 7.6, -W / 2 + 2.3, n=18)
    p.room("arcade", -4.8, -W / 2 + 0.8, 4.8, -W / 2 + 3.8, y0, y0 + 3.38, fixtures=1)
    p.bench(-4.0, 3.0, 2.4)
    p.bench(4.0, 3.0, 2.4)
    return p


def ag_amphitheatre():
    p = campus_piece("ag_amphitheatre", "The campus amphitheatre", "theatre", "kept", family="campus_grounds",
                     types=["theatre"])
    R = 18.0
    p.ground_slab(-R, -R * 0.2, R, R, h=0.2, role="slab")
    y0 = p.y0
    # the stage house behind the stage (its door the piece's door)
    p.rect_walls(-7.0, -R * 0.2 + 0.2, 7.0, -R * 0.2 + 5.0, 4.6, t=0.35, sides={
        "front": [Opening(0.0, kind="door", w=2.0, h=2.6, style="banded"), Opening(-4.0, kind="door"),
                  Opening(4.0, kind="door")]})
    p.roof_flat(-7.2, -R * 0.2, 7.2, -R * 0.2 + 5.2, y0 + 4.6, parapet=0.4)
    p.room("stage_house", -6.8, -R * 0.2 + 0.4, 6.8, -R * 0.2 + 4.8, y0, y0 + 4.58, fixtures=1)
    p.box("boards", (0.0, y0 + 0.02, -R * 0.2 + 7.0), (14.0, 0.04, 4.0))
    # the cavea: seven tiers of concrete benches in a half ring facing the stage
    for tier in range(7):
        rr = 8.5 + tier * 1.2
        for k in range(14):
            a = -PI * 0.42 + k / 13 * PI * 0.84
            p.box("concrete", (rr * math.sin(a), y0 + 0.25 + tier * 0.25, -R * 0.2 + 7.0 + rr * math.cos(a)),
                  (2.6, 0.5 + tier * 0.5, 1.2), ry=a)
    for s in (-1, 1):
        sconce(p, s * 6.0, y0 + 3.6, -R * 0.2 + 5.2, "+z")
    return p


def ag_campus_wall():
    p = campus_piece("ag_campus_wall", "A run of the campus wall with a postern", "wall", "replaced",
                     family="campus_grounds", types=["wall", "gate"])
    L, D, H = 24.0, 3.0, 5.0
    p.ground_slab(-L / 2, -D / 2, L / 2, D / 2, h=0.2, role="plinth")
    y0 = p.y0
    p.rect_walls(-2.6, -D / 2 + 0.2, 2.6, D / 2 - 0.2, H + 1.2, t=0.5, sides={
        "front": [Opening(0.0, kind="door", w=1.2, h=2.4, style="banded")],
        "back": [Opening(0.0, kind="arch", w=1.2, h=2.4)]})
    p.roof_flat(-2.8, -D / 2, 2.8, D / 2, y0 + H + 1.2, parapet=0.6)
    p.room("postern", -2.35, -D / 2 + 0.45, 2.35, D / 2 - 0.45, y0, y0 + H + 1.18, fixtures=1)
    for s in (-1, 1):
        a, b = (s * 2.6, 0.0), (s * L / 2, 0.0)
        p.wall(a if s > 0 else b, b if s > 0 else a, H, t=0.9, role="wall")
        p.merlons(min(a[0], b[0]), -0.45, max(a[0], b[0]), 0.45, y0 + H) if False else None
        for k in range(6):
            x = s * (3.4 + k * 1.5)
            p.box("wall", (x, y0 + H + 0.3, 0.0), (0.8, 0.6, 0.9))
    yu_dress(p, -2.6, -D / 2 + 0.2, 2.6, D / 2 - 0.2, y0 + H + 1.2, toron=True, corners=True, band=False, base=y0)
    return p


PIECES = [ag_chapterhouse, ag_drawing_office, ag_machine_hall, ag_motor_bay, ag_geo_barracks, ag_lizard_stable,
          ag_chancery, ag_council_hall, ag_treasury, ag_records_office, ag_guard_house,
          ag_reading_room, ag_stack_tower, ag_scriptorium, ag_map_room, ag_media_cage,
          lambda: dept_house("ag_house_agronomy", "The Agronomy house (kept, the winter garden)", "kept", "orchard", _agronomy),
          lambda: dept_house("ag_house_veterinary", "The Veterinary house (patched)", "patched", "sea", _veterinary),
          lambda: dept_house("ag_house_chemistry", "The Chemistry house (wrapped)", "wrapped", "sugar", _chemistry),
          lambda: dept_house("ag_house_mechanics", "The Mechanics house (replaced)", "replaced", "fire", _mechanics),
          ag_campus_gate, ag_clock_tower, ag_bell_court, ag_amphitheatre, ag_campus_wall]
PRECINCT = {"ag_chapterhouse": "engineering", "ag_drawing_office": "engineering", "ag_machine_hall": "engineering",
            "ag_motor_bay": "engineering", "ag_geo_barracks": "engineering", "ag_lizard_stable": "engineering",
            "ag_chancery": "admo", "ag_council_hall": "admo", "ag_treasury": "admo", "ag_records_office": "admo",
            "ag_guard_house": "admo", "ag_reading_room": "libbo", "ag_stack_tower": "libbo", "ag_scriptorium": "libbo",
            "ag_map_room": "libbo", "ag_media_cage": "libbo"}


def main() -> None:
    dry = "--dry" in sys.argv
    pieces = []
    for fn in PIECES:
        p = fn()
        p.meta["precinct"] = PRECINCT.get(p.key, "houses" if p.key.startswith("ag_house") else "grounds")
        pieces.append(p)
    if dry:
        for p in pieces:
            d = p.compile()
            m = d["meta"]
            tris = sum(len(pr["idx"]) // 3 for pr in d["prims"])
            print(f"  {p.key:<22} {tris:>7} tris  {p.meta['rebuildState']:<9} moved={len(m.get('laneMoved', []))} "
                  f"dropped={len(m.get('laneDropped', []))}")
        return
    K.write_pack(PACK, pieces, title="Yuni city: the Aggonmekki Campus", culture="yuni")


if __name__ == "__main__":
    main()
