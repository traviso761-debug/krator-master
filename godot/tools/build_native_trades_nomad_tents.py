#!/usr/bin/env python3
"""
godot/tools/build_native_trades_nomad_tents.py -- the `trades-nomad-tents` native pack: the everyday trade tents
KIT-RIDE-ALONG-BUILDINGS.md s5 (Wave 3 no. 1, the nomad tent trio) owes the Scyvoi and the Ash Nomads, built
Godot-native on the kernel (`_native_building_kit.py`: its shelters and culture styles) and customised per culture.

Scyvoi (Baer-San of the Red Rock): white felt gers on the kernel's `shelter_yurt`, with what the kernel leaves thin
added here (`ger_detail`): the khana lattice wall (two diagonal lath sets in two segments, kept out of the door), the
wall-top band, ~50 crimson-lacquered uni roof poles under the felt cone to a toono crown ring with bent spokes, a
brown felt skirt, the blue applique band with gold diamonds, three girth ropes round the wall and eight roof ropes, the
felt door roll over the crimson door frame. Interiors laid sunwise from the door (left -> back -> right) in process order:
  sy_butcher_tent  slaughter post and blood trough outside -> gambrel frame with the carcasses -> offal tub -> block and
                   cutting table -> salting trough -> borts drying rack -> hide stack; a borts drying line outside
  sy_brew_tent     milk pails in -> the hide churning bag on its frame -> fermenting jars -> the arkhi still (cauldron,
                   stave cylinder, cold bowl, spout) on its fire ring -> filled skins on a rack -> sealed jars and casks
  sy_guest_tent    saddle rack at the door -> guest beds round the wall (the honoured bed at the back) -> chests, low
                   table and cushions by the stove -> water jar; outside, the salamander tether line and trough
  sy_healer_tent   waiting bench -> bonesetting cot and splint rack -> herb drying rack (bundles hung from the poles) ->
                   simples shelves and chests -> preparing table with mortar -> recovery cot
  sy_dairy_tent    milking pen with stools and pails outside -> pails in -> churns -> curd cauldron on its fire ring ->
                   curd press -> curd drying boards -> cheese rack
  sy_mess_tent     a great ger (r 5 m, two bagana posts to the crown): stores -> cutting table -> cook's bench -> the
                   great cauldron on its fire ring and the firewood -> serving board -> low tables and benches for the
                   band -> wash trough at the door
  sy_quarry        the quarry and mason's yard for the Baelu's fitted stone: a stepped red-rock face cut into its bank
                   (a block split off with wooden wedges, fallen spalls) -> shear-legs hoist with a block in the sling -> log track, rollers and sledge ->
                   pillowed polygonal andesite blocks being dressed on bankers -> dressed blocks laid out; the mason's
                   ger (tool rack, wedge and hammerstone baskets, water jars) is the walk-in
Ash Nomads: their black-to-grey ash-cloth ridge tent with sagging slopes (the kit's akRidge), drawn here (`ash_tent`)
because the kernel's `shelter_ridge_tent` stands its front pole in the middle of its own doorway: shear legs crossing
over the front ridge (clear of the door), a high back mast with the bone and gold spire finial and a pennant, eave poles,
guy ropes and stakes, the slate-blue fret band with red edges and yellow key-frets, spirals and beetle figures on walls
and gables, a red/yellow sawtooth along the eaves, a felt lining under the roof, the door flap rolled over the doorway:
  an_butcher_tent  slaughter post outside -> gambrel with runner carcasses -> offal tub -> block and cutting table ->
                   salting trough -> meat drying rack -> hides; a drying line outside
  an_weaver_tent   fleece sacks -> spinning stool and distaff -> dye pots on the fire -> hank drying rack -> floor loom
                   -> bolts of Nazca-pattern cloth
  an_brew_tent     grain sacks and milk skins -> fermenting jars -> the still on its fire ring -> casks -> skins on a
                   rack -> sealed jars
  an_guest_tent    saddle rack -> bedrolls along both walls, the honoured cot at the back -> hearth, low table,
                   cushions -> water jars; the beetle picket line and trough outside
  an_healer_tent   waiting bench -> bonesetting cot and splint rack -> herb bundles over the simples shelves ->
                   mortar table -> recovery cots
  an_dairy_tent    milking pen (millipedes, runners) outside -> pails -> churns -> curd cauldron -> curd press ->
                   drying boards -> cheese rack
  an_warband_tent  a long tent with a mid mast: arms racks (javelins, glaives, chitin shields), war-beetle saddle racks
                   and chitin armour stands at the front -> the riders' bedrolls and chests -> the captain's place at
                   the back; the banner pole (red banner, yellow disc) and a war-beetle skull over the door

Skipped, already pieces: all seven desert-nomads tents (GLB prototypes in godot/data/kits/desert-nomads.glb.json, DN_TRADES
keys): dn_tent_butcher, dn_tent_weaver_sadu, dn_tent_brewer, dn_tent_guest_camel_line, dn_tent_healer,
dn_pen_dairy_cheese, dn_tent_warband; the Scyvoi weaver/dyer tent is sy_felt_dye_tent (trade-samples pack). kits/tents
(TN_TRADES) has only generic forms (tn-ridge-*, tn-yurt-*) with smith/hide/seer/weaver/gold roles: no culture's trade
tent. The kernel's `tent_trade` fittings are not used: its butcher rail floats without posts, its hearth/still/trough
take the culture's `trim` (crimson lacquer for the Scyvoi, chitin for the Ash Nomads) for brick and stone.

io = the culture's *_TRADES row (SY_TRADES kits/scyvoi/src/60-sy-trades.js, AN_TRADES kits/ash-nomads/src/60-an-trades.js)
via trades_row, with the tent's inputs/outputs/station and its process order.

Run:  python godot/tools/build_native_trades_nomad_tents.py [--dry]
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _native_building_kit import Opening, Piece, style  # noqa: E402

PACK = "trades-nomad-tents"
PI = math.pi
TAU = 2 * PI
RIDE = "KIT-RIDE-ALONG-BUILDINGS.md s5 Wave 3 no. 1 (nomad tent trio)"
SY, AN = "scyvoi", "ash-nomads"

# extra material roles: (library folder, tint, keep, tile m, rough bias, metallic, culture-specific?)
XMATS = {
    "rope": ("fibre.rope", (0.74, 0.64, 0.48), 0.7, 0.4, 0.0, 0.0, False),
    "lattice": ("wood.beam", (0.86, 0.66, 0.44), 0.6, 1.2, 0.0, 0.0, False),
    "bone": ("organic.bone", (0.92, 0.88, 0.80), 0.7, 0.5, 0.0, 0.0, False),
    "jar": ("ceramic.terracotta", (0.86, 0.62, 0.46), 0.7, 0.7, 0.0, 0.0, False),
    "gold": ("metal.gold.sheet.beaten", (1.0, 1.0, 1.0), 0.8, 0.5, -0.05, 0.85, False),
    "meat": ("hide.gut", (0.66, 0.24, 0.18), 0.6, 0.5, -0.1, 0.0, False),
    "fleece": ("wool.fleece", (0.92, 0.88, 0.80), 0.75, 0.6, 0.0, 0.0, False),
    "milk": ("cloth.felt", (0.96, 0.94, 0.88), 0.5, 0.6, -0.35, 0.0, False),
    "stone": ("stone.cut", (0.50, 0.48, 0.45), 0.7, 0.8, 0.0, 0.0, False),
    "ash": ("ash.hearth", (1.0, 1.0, 1.0), 0.8, 1.0, 0.0, 0.0, False),
    "ashfloor": ("ground.ash.soil", (0.82, 0.80, 0.76), 0.7, 2.0, 0.0, 0.0, False),
    "andesite": ("stone.cut", (0.60, 0.59, 0.56), 0.7, 1.4, 0.0, 0.0, False),
    "redrock": ("rock.sandstone.red", (0.86, 0.62, 0.52), 0.75, 3.0, 0.0, 0.0, False),
    "spoil": ("ground.ash.gravel", (0.74, 0.56, 0.48), 0.7, 1.6, 0.0, 0.0, False),
    "feltb": ("cloth.felt", (0.42, 0.31, 0.24), 0.6, 1.2, 0.0, 0.0, False),
    # culture colours (named "<culture>.<role>")
    "yellow": {SY: ("cloth.felt", (0.78, 0.59, 0.23)), AN: ("cloth.felt", (0.88, 0.69, 0.16))},
    "red": {SY: ("cloth.felt", (0.62, 0.14, 0.12)), AN: ("cloth.felt", (0.66, 0.16, 0.11))},
}
NON_STRUCT = ("rope", "red", "yellow", "milk")


def use(p: Piece, *roles: str) -> None:
    for r in roles:
        spec = XMATS[r]
        if isinstance(spec, dict):
            lib, tint = spec[p.culture]
            p.add_mat(r, K.PBRMatSpec(name=f"{p.culture}.{r}", lib_id=lib, tint=tint, keep=0.5, tile_m=1.0,
                                      wrap_repeat=True, double_sided=True, out_res=512))
        else:
            lib, tint, keep, tile, rb, met, _ = spec
            p.add_mat(r, K.PBRMatSpec(name=f"nomad.{r}", lib_id=lib, tint=tint, keep=keep, rough_bias=rb, metallic=met,
                                      tile_m=tile, wrap_repeat=True, double_sided=True, out_res=512))


def setup(p: Piece) -> None:
    use(p, "rope", "bone", "jar", "gold", "meat", "fleece", "milk", "stone", "ash", "yellow", "red")
    if p.culture == SY:
        use(p, "lattice", "feltb")
    else:
        use(p, "ashfloor")
    for r in NON_STRUCT:
        p.non_structural.add(r)


CENSUS = {"butcher": "butchers", "weaver": "weavers and dyers", "brew": "brewers", "guest": "innkeepers and grooms",
          "healer": "healers and nurses", "dairy": "dairymen", "warband": "soldiers", "quarry": "quarrymen and masons",
          "mess": "innkeepers and servers"}
TABLE = {SY: "SY_TRADES", AN: "AN_TRADES"}


def io_for(culture, trade, inputs, outputs, station, process):
    census = CENSUS[trade]
    io = {"ruling": f"{K.TRADES_TABLES[culture]} {TABLE[culture]} '{census}'", "trade": census,
          "inputs": list(inputs), "outputs": list(outputs), "station": station, "process": list(process)}
    row = K.trades_row(culture, census)
    if row:
        io["tradesTable"] = row["table"]
        io["tradesKeys"] = row["keys"]
        if row["note"]:
            io["tradesNote"] = row["note"]
        if row.get("gap"):
            io["tradesGap"] = row["gap"]
    return io


def source(key, culture, trade):
    return f"{RIDE}: {key}; {K.TRADES_TABLES[culture]} {TABLE[culture]} '{CENSUS[trade]}' gap"


def polar(rad, deg, cx=0.0, cz=0.0):
    a = math.radians(deg)
    return (cx + rad * math.sin(a), cz + rad * math.cos(a))


def quad1(p, role, pts, want):
    P = np.asarray(pts, np.float64)
    n = np.cross(P[1] - P[0], P[2] - P[0])
    if float(np.dot(n, want)) < 0:
        pts = list(pts)[::-1]
    p.quad(role, pts, two_sided=False)


def polyline(p, role, pts, r, n=4):
    for a, b in zip(pts, pts[1:]):
        p.tube(role, a, b, r, n=n)


def _at(x, y, z, ry):
    R = K.rot_y(ry)

    def at(lx, ly, lz):
        v = R @ np.array([lx, ly, lz], np.float64)
        return (x + float(v[0]), y + float(v[1]), z + float(v[2]))
    return at


# ----------------------------------------------------------------------------------------------------------------------
# small fittings (each one fitting, grounded on y)
# ----------------------------------------------------------------------------------------------------------------------
def jar(p, x, z, h=0.75, r=0.26, y=None, lid=True, top=None):
    y = p.y0 if y is None else y
    with p.fitting("jar"):
        prof = [(0.0, 0.0), (r * 0.6, 0.0), (r * 0.95, h * 0.3), (r, h * 0.5), (r * 0.8, h * 0.8), (r * 0.45, h * 0.9),
                (r * 0.5, h), (r * 0.42, h), (r * 0.36, h * 0.94), (0.0, h * 0.94)]
        p.lathe("jar", prof, x, y, z, n=12)
        if top:
            p.cyl(top, x, y + h * 0.93, z, r * 0.37, 0.02, n=10, collide=False)
        elif lid:
            p.cyl("hide", x, y + h - 0.01, z, r * 0.52, 0.04, n=10, collide=False)
        p._collide_box((x, y + h / 2, z), (2 * r, h, 2 * r), None)


def pail(p, x, z, y=None, r=0.17, h=0.32, milk=True):
    y = p.y0 if y is None else y
    with p.fitting("pail"):
        p.lathe("plank", [(0.0, 0.0), (r * 0.85, 0.0), (r, h), (r - 0.02, h), (r * 0.83, 0.03), (0.0, 0.03)], x, y, z, n=10)
        p.lathe("metal", [(r * 0.95 + 0.01, h * 0.7 - 0.02), (r * 0.95 + 0.01, h * 0.7 + 0.02)], x, y, z, n=10)
        if milk:
            p.cyl("milk", x, y + h * 0.8, z, r * 0.9, 0.01, n=10, collide=False)
        p._collide_box((x, y + h / 2, z), (2 * r, h, 2 * r), None)


def stool(p, x, z, y=None, h=0.32):
    y = p.y0 if y is None else y
    with p.fitting("stool"):
        p.cyl("plank", x, y + h - 0.05, z, 0.17, 0.05, n=10)
        for k in range(3):
            a = k * TAU / 3
            p.tube("timber", (x + 0.12 * math.cos(a), y + h - 0.05, z + 0.12 * math.sin(a)),
                   (x + 0.17 * math.cos(a), y, z + 0.17 * math.sin(a)), 0.02, n=4)


def skin_bag(p, x, y, z, s=1.0):
    p.sphere("hide", (x, y, z), 0.2 * s, scale=(1.0, 1.35, 0.8), n=8)
    p.cyl("hide", x, y + 0.22 * s, z, 0.045 * s, 0.12 * s, n=6, collide=False)


def frame2(p, a, b, h, y=None, role="timber", r=0.055, name="frame"):
    """Two posts and a crossbar; returns the bar ends (x, y, z)."""
    y = p.y0 if y is None else y
    with p.fitting(name):
        for (x, z) in (a, b):
            p.cyl(role, x, y, z, r, h, n=6)
        p.tube(role, (a[0], y + h - 0.07, a[1]), (b[0], y + h - 0.07, b[1]), r * 0.8, n=6)
    return (a[0], y + h - 0.07, a[1]), (b[0], y + h - 0.07, b[1])


def strips(p, a, b, n, role="meat", L=0.5, w=0.09, drop=0.04):
    a, b = np.array(a, np.float64), np.array(b, np.float64)
    yaw = K._yaw_of(b[0] - a[0], b[2] - a[2])
    for i in range(n):
        q = a + (b - a) * (i + 0.5) / n
        Li = L * (0.75 + 0.25 * ((i * 7) % 4) / 3)
        p.box(role, (q[0], q[1] - drop - Li / 2, q[2]), (w, Li, 0.015), ry=yaw, collide=False)


def herb_bundles(p, a, b, n, L=0.32):
    a, b = np.array(a, np.float64), np.array(b, np.float64)
    for i in range(n):
        q = a + (b - a) * (i + 0.5) / n
        Li = L * (0.8 + 0.2 * ((i * 5) % 3) / 2)
        p.tube("rope", tuple(q), (q[0], q[1] - 0.1, q[2]), 0.006, n=3)
        p.cyl("reed", q[0], q[1] - 0.1 - Li, q[2], 0.018, Li, r_top=0.07, n=6, collide=False)


def fire_ring(p, x, z, r=0.42, y=None, fixture=True):
    y = p.y0 if y is None else y
    with p.fitting("fire ring"):
        n = max(7, int(TAU * r / 0.2))
        for k in range(n):
            a = k * TAU / n + 0.2
            p.sphere("stone", (x + r * math.sin(a), y + 0.07, z + r * math.cos(a)), 0.1, scale=(1.2, 0.8, 1.0), n=6)
        p.cyl("ash", x, y, z, r - 0.05, 0.04, n=12, collide=False)
        for k in range(3):
            a = k * TAU / 3 + 0.5
            p.tube("timber", (x + 0.25 * math.sin(a), y + 0.06, z + 0.25 * math.cos(a)),
                   (x - 0.05 * math.sin(a), y + 0.1, z - 0.05 * math.cos(a)), 0.035, n=5)
        p._collide_box((x, y + 0.08, z), (2 * r + 0.2, 0.16, 2 * r + 0.2), None)
    if fixture:
        p.fixture((x, y + 0.6, z), kind="hearth", floor_y=y, ceil_y=y + 2.6, rng=5.0, amp=0.8)


def cauldron(p, x, z, r=0.36, y=None, tripod=True, liquid="milk"):
    """An iron cauldron on a tripod over a fire ring."""
    y = p.y0 if y is None else y
    fire_ring(p, x, z, r + 0.12, y)
    with p.fitting("cauldron"):
        yb = y + 0.34
        p.lathe("metal", [(0.0, 0.0), (r * 0.6, 0.02), (r, r * 0.55), (r * 1.02, r * 0.9), (r * 0.97, r * 0.9),
                          (r * 0.92, r * 0.55), (r * 0.55, 0.06), (0.0, 0.06)], x, yb, z, n=14)
        if liquid:
            p.cyl(liquid, x, yb + r * 0.7, z, r * 0.92, 0.01, n=14, collide=False)
        if tripod:
            top = (x, yb + r + 0.75, z)
            for k in range(3):
                a = k * TAU / 3
                p.tube("metal", (x + (r + 0.3) * math.sin(a), y, z + (r + 0.3) * math.cos(a)), top, 0.022, n=4)
            p.tube("metal", top, (x, yb + r * 0.95, z), 0.01, n=3)
        p._collide_box((x, y + 0.5, z), (2 * r + 0.2, 1.0, 2 * r + 0.2), None)


def trough(p, x, z, w=1.4, ry=0.0, y=None, liquid=True, role="plank"):
    """A hollowed log trough on two chocks."""
    y = p.y0 if y is None else y
    at = _at(x, y, z, ry)
    with p.fitting("trough"):
        for s in (-1, 1):
            p.box(role, at(0, 0.22, s * 0.2), (w, 0.36, 0.06), ry=ry)
            p.box(role, at(s * (w / 2 - 0.03), 0.22, 0), (0.06, 0.36, 0.34), ry=ry, collide=False)
        p.box(role, at(0, 0.06, 0), (w, 0.06, 0.46), ry=ry, collide=False)
        for s in (-1, 1):
            p.box("timber", at(s * (w / 2 - 0.2), 0.03, 0), (0.12, 0.06, 0.6), ry=ry, collide=False)
        if liquid:
            p.box("liquid", at(0, 0.3, 0), (w - 0.12, 0.01, 0.34), ry=ry, collide=False)


def bedroll(p, x, z, ry=0.0, y=None, L=2.0):
    y = p.y0 if y is None else y
    at = _at(x, y, z, ry)
    with p.fitting("bedroll"):
        p.box("fabric", at(0, 0.008, 0), (0.95, 0.016, L), ry=ry, collide=False)
        p.box("felt", at(0, 0.07, 0.15), (0.8, 0.11, L - 0.5), ry=ry, chamfer=True)
        p.tube("felt", at(-0.38, 0.13, -L / 2 + 0.2), at(0.38, 0.13, -L / 2 + 0.2), 0.12, n=8)


def cushion(p, x, z, ry=0.0, y=None):
    y = p.y0 if y is None else y
    with p.fitting("cushion"):
        p.box("fabric", (x, y + 0.07, z), (0.5, 0.14, 0.5), ry=ry, chamfer=True)


def saddle_rack(p, x, z, ry=0.0, y=None, war=False):
    y = p.y0 if y is None else y
    at = _at(x, y, z, ry)
    with p.fitting("saddle rack"):
        for s in (-1, 1):
            p.tube("timber", at(s * 0.45, 0.0, -0.25), at(s * 0.45, 0.85, 0), 0.03, n=5)
            p.tube("timber", at(s * 0.45, 0.0, 0.25), at(s * 0.45, 0.85, 0), 0.03, n=5)
        p.tube("timber", at(-0.55, 0.85, 0), at(0.55, 0.85, 0), 0.04, n=6)
        for k, lx in enumerate((-0.22, 0.22)):
            p.box("hide", at(lx, 0.97, 0), (0.36, 0.2, 0.62), ry=ry, chamfer=True, collide=False)
            p.box("trim" if war else "hide", at(lx, 1.12, -0.2), (0.3, 0.16 if war else 0.1, 0.08), ry=ry, chamfer=True,
                  collide=False)
            p.box("fabric", at(lx, 0.78, 0.0), (0.4, 0.3, 0.66), ry=ry, collide=False)
        p._collide_box(at(0, 0.55, 0), (1.15, 1.1, 0.66), K.rot_y(ry))


def weapon_rack(p, x, z, w=1.6, ry=0.0, y=None, n=6, shields=2, h=1.7):
    """Arms rack: two posts and rails, javelins and glaives leaning, chitin/hide shields at its foot."""
    y = p.y0 if y is None else y
    at = _at(x, y, z, ry)
    with p.fitting("weapon rack"):
        for s in (-1, 1):
            p.box("timber", at(s * w / 2, h / 2, 0), (0.08, h, 0.08), ry=ry)
            p.box("timber", at(s * w / 2, 0.04, 0), (0.12, 0.08, 0.5), ry=ry, collide=False)
        for yy in (0.35, h - 0.25):
            p.tube("timber", at(-w / 2, yy, 0.0), at(w / 2, yy, 0.0), 0.025, n=5)
        for i in range(n):
            lx = -w / 2 + 0.15 + (w - 0.3) * i / max(1, n - 1)
            b, t = at(lx, 0.02, -0.18), at(lx, h + 0.05, 0.04)
            p.tube("timber", b, t, 0.018, n=4)
            tip = np.array(t) + (np.array(t) - np.array(b)) / np.linalg.norm(np.array(t) - np.array(b)) * 0.22
            p.tube("metal" if i % 2 else "trim", t, tuple(tip), 0.03 if i % 2 == 0 else 0.015, n=4)
        for k in range(shields):
            lx = -w / 2 + 0.45 + k * 0.7
            c = at(lx, 0.38, 0.22)
            p.mb.add_cylinder("trim", 0.33, 0.33, 0.05, n_seg=14, center=c, rot=K.rot_y(ry) @ K.rot_x(PI / 2 - 0.25))
            p.sphere("bone", at(lx, 0.38, 0.27), 0.06, n=6)
        p._collide_box(at(0, h / 2, 0), (w + 0.1, h, 0.5), K.rot_y(ry))


def armour_stand(p, x, z, ry=0.0, y=None):
    y = p.y0 if y is None else y
    at = _at(x, y, z, ry)
    with p.fitting("armour stand"):
        p.cyl("timber", x, y, z, 0.05, 1.45, n=6)
        p.box("timber", at(0, 0.03, 0), (0.5, 0.06, 0.5), ry=ry, collide=False)
        p.tube("timber", at(-0.3, 1.35, 0), at(0.3, 1.35, 0), 0.03, n=5)
        p.box("trim", at(0, 1.1, 0), (0.48, 0.5, 0.3), ry=ry, chamfer=True, collide=False)
        for s in (-1, 1):
            p.box("trim", at(s * 0.3, 1.26, 0), (0.18, 0.12, 0.3), ry=ry + s * 0.2, chamfer=True, collide=False)
        p.box("hide", at(0, 0.78, 0), (0.44, 0.16, 0.28), ry=ry, chamfer=True, collide=False)
        p.sphere("trim", at(0, 1.6, 0), 0.14, scale=(1.0, 1.1, 1.1), n=8)


def press(p, x, z, ry=0.0, y=None):
    """Curd press: a board on trestles, cloth-wrapped curd under a top board weighted with stones."""
    y = p.y0 if y is None else y
    at = _at(x, y, z, ry)
    with p.fitting("curd press"):
        p.table(x, z, 1.2, 0.6, 0.55, ry, y)
        p.box("milk", at(0, 0.6, 0), (0.8, 0.1, 0.4), ry=ry, chamfer=True, collide=False)
        p.box("plank", at(0, 0.68, 0), (0.95, 0.05, 0.5), ry=ry, collide=False)
        for k, lx in enumerate((-0.25, 0.05, 0.3)):
            p.sphere("stone", at(lx, 0.8, 0.02 * k), 0.13, scale=(1.2, 0.8, 1.0), n=7)
        pail(p, *at(0.75, 0, 0)[::2], y=y, r=0.14, h=0.26)


def curd_boards(p, x, z, w=1.4, ry=0.0, y=None, tiers=3):
    """Drying boards (wicker trays on a frame) spread with curd lumps (aaruul)."""
    y = p.y0 if y is None else y
    at = _at(x, y, z, ry)
    with p.fitting("curd boards"):
        for s in (-1, 1):
            for sz in (-1, 1):
                p.box("timber", at(s * w / 2, 0.65, sz * 0.25), (0.05, 1.3, 0.05), ry=ry, collide=False)
        for t in range(tiers):
            yy = 0.4 + t * 0.4
            p.box("reed", at(0, yy, 0), (w, 0.03, 0.55), ry=ry, collide=False)
            for i in range(int(w / 0.16)):
                for j in range(3):
                    p.box("milk", at(-w / 2 + 0.1 + i * 0.16, yy + 0.035, -0.17 + j * 0.17), (0.07, 0.04, 0.05),
                          ry=ry + 0.3 * ((i + j) % 3), collide=False)
        p._collide_box(at(0, 0.65, 0), (w + 0.05, 1.3, 0.6), K.rot_y(ry))


def mortar_table(p, x, z, ry=0.0, y=None, w=1.2):
    y = p.y0 if y is None else y
    at = _at(x, y, z, ry)
    with p.fitting("mortar table"):
        p.table(x, z, w, 0.65, 0.78, ry, y)
        m = at(-0.3, 0.78, 0)
        p.lathe("stone", [(0.0, 0.0), (0.13, 0.0), (0.15, 0.16), (0.11, 0.16), (0.09, 0.05), (0.0, 0.05)], m[0], m[1], m[2], n=10)
        p.tube("timber", at(-0.3, 0.84, 0), at(-0.22, 1.05, 0.06), 0.025, n=4)
        for k in range(3):
            q = at(0.1 + k * 0.15, 0.78, -0.1 + 0.08 * k)
            p.cyl("jar", q[0], q[1], q[2], 0.05, 0.14, r_top=0.035, n=8, collide=False)
        q = at(0.3, 0.78, 0.15)
        p.box("fabric", q, (0.3, 0.03, 0.22), ry=ry, collide=False)


def splint_rack(p, x, z, ry=0.0, y=None):
    y = p.y0 if y is None else y
    at = _at(x, y, z, ry)
    with p.fitting("splint rack"):
        p.rack(x, z, 0.9, 1.3, ry, y)
        for i in range(5):
            p.box("plank", at(-0.3 + i * 0.15, 0.55, 0.06), (0.06, 0.7, 0.015), ry=ry + 0.05 * (i - 2), collide=False)
        p.box("fabric", at(0.0, 0.95, 0.05), (0.7, 0.35, 0.01), ry=ry, collide=False)


def spinning(p, x, z, ry=0.0, y=None):
    """A spinner's stool with a distaff of fleece and drop spindles, a basket of rovings."""
    y = p.y0 if y is None else y
    at = _at(x, y, z, ry)
    stool(p, x, z, y)
    with p.fitting("distaff"):
        b, t = at(0.35, 0.0, -0.15), at(0.35, 1.45, -0.05)
        p.tube("timber", b, t, 0.02, n=4)
        p.box("timber", at(0.35, 0.03, -0.15), (0.3, 0.06, 0.3), ry=ry, collide=False)
        p.sphere("fleece", at(0.35, 1.3, -0.06), 0.13, scale=(1.0, 1.5, 1.0), n=8)
        for k in range(2):
            q = at(-0.35 + k * 0.2, 0.0, 0.25)
            p.cyl("timber", q[0], q[1] + 0.02, q[2], 0.008, 0.3, n=4, collide=False)
            p.cyl("yellow" if k else "red", q[0], q[1] + 0.12, q[2], 0.05, 0.08, n=8, collide=False)
        q = at(-0.45, 0, -0.2)
        p.lathe("reed", [(0.0, 0.0), (0.18, 0.0), (0.22, 0.25), (0.2, 0.25), (0.16, 0.03), (0.0, 0.03)], q[0], q[1], q[2], n=10)
        p.sphere("fleece", (q[0], q[1] + 0.2, q[2]), 0.15, scale=(1.0, 0.5, 1.0), n=8)
        p._collide_box(at(0.0, 0.4, 0.0), (1.0, 0.8, 0.7), K.rot_y(ry))


def hide_stack(p, x, z, ry=0.0, y=None, n=5):
    y = p.y0 if y is None else y
    with p.fitting("hide stack"):
        for i in range(n):
            p.box("hide", (x + 0.03 * ((i * 3) % 4 - 1.5), y + 0.03 + i * 0.05, z + 0.02 * ((i * 5) % 3 - 1)),
                  (1.0 - 0.04 * i, 0.045, 0.75 - 0.03 * i), ry=ry + 0.12 * ((i * 7) % 5 - 2), chamfer=True,
                  collide=(i == 0))
        p._collide_box((x, y + n * 0.025, z), (1.0, n * 0.05 + 0.02, 0.8), K.rot_y(ry))


def block_post(p, x, z, y=None, h=1.5):
    """A slaughter post: a stout post with an iron tether ring, a flat stone at its foot."""
    y = p.y0 if y is None else y
    with p.fitting("slaughter post"):
        p.cyl("timber", x, y, z, 0.13, h, n=8)
        p.cyl("metal", x, y + h * 0.7, z + 0.13, 0.008, 0.002, n=4, collide=False)
        p.mb.add_torus("metal", 0.07, 0.012, n_maj=10, n_min=4, axis="x", offset=(x, y + h * 0.7, z + 0.15))
        p.box("stone", (x + 0.6, y + 0.06, z), (0.9, 0.12, 0.7), ry=0.3)
        p.box("meat", (x + 0.6, y + 0.121, z), (0.6, 0.004, 0.4), ry=0.5, collide=False)


def tether_line(p, a, b, y=0.0, n_posts=3, rings=5):
    """A picket/tether line: posts, a rope between them, iron rings."""
    with p.fitting("tether line"):
        pts = []
        for k in range(n_posts):
            f = k / (n_posts - 1)
            x, z = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
            p.cyl("timber", x, y, z, 0.08, 1.25, n=6)
            p.cyl("timber", x, y + 1.25, z, 0.1, 0.06, n=6, collide=False)
            pts.append((x, y + 1.1, z))
        for q0, q1 in zip(pts, pts[1:]):
            mid = ((q0[0] + q1[0]) / 2, q0[1] - 0.08, (q0[2] + q1[2]) / 2)
            polyline(p, "rope", [q0, mid, q1], 0.016, n=4)
        for i in range(rings):
            f = (i + 0.5) / rings
            q = (a[0] + (b[0] - a[0]) * f, y + 1.0, a[1] + (b[1] - a[1]) * f)
            p.mb.add_torus("metal", 0.06, 0.01, n_maj=8, n_min=4, axis="x", offset=q)


def drying_line(p, a, b, y=0.0, h=1.9, n=10, role="meat"):
    """Two forked poles and a line hung with strips (borts, meat), staked guys at the ends."""
    with p.fitting("drying line"):
        tops = []
        for (x, z) in (a, b):
            p.cyl("timber", x, y, z, 0.05, h, n=6)
            for s in (-1, 1):
                p.tube("timber", (x, y + h - 0.02, z), (x + s * 0.08, y + h + 0.16, z), 0.02, n=4)
            tops.append((x, y + h - 0.03, z))
        polyline(p, "rope", [tops[0], ((a[0] + b[0]) / 2, y + h - 0.12, (a[1] + b[1]) / 2), tops[1]], 0.012, n=4)
        strips(p, tops[0], tops[1], n, role, L=0.45)


def wood_stack(p, x, z, ry=0.0, y=None, n=9):
    y = p.y0 if y is None else y
    at = _at(x, y, z, ry)
    with p.fitting("firewood"):
        k = 0
        for row in range(3):
            for i in range(4 - row):
                if k >= n:
                    break
                c = at(-0.36 + row * 0.12 + i * 0.24, 0.09 + row * 0.17, 0)
                p.mb.add_cylinder("timber", 0.08, 0.08, 0.9, n_seg=6, center=c, rot=K.rot_y(ry) @ K.rot_x(PI / 2))
                k += 1
        p._collide_box(at(0, 0.26, 0), (1.0, 0.52, 0.9), K.rot_y(ry))


def low_table(p, x, z, w=1.2, d=0.6, ry=0.0, y=None, bowls=3):
    y = p.y0 if y is None else y
    at = _at(x, y, z, ry)
    with p.fitting("low table"):
        p.table(x, z, w, d, 0.4, ry, y)
        for k in range(bowls):
            q = at(-w / 2 + 0.25 + k * (w - 0.5) / max(1, bowls - 1), 0.4, 0.05 * ((k % 2) * 2 - 1))
            p.lathe("plank", [(0.0, 0.0), (0.05, 0.0), (0.09, 0.07), (0.08, 0.07), (0.04, 0.012), (0.0, 0.012)],
                    q[0], q[1], q[2], n=10)


# ----------------------------------------------------------------------------------------------------------------------
# the Scyvoi ger: shelter_yurt (or ger_core at an offset) plus the detail the kernel leaves thin
# ----------------------------------------------------------------------------------------------------------------------
def ger_dims(st, r):
    dh = max(2.25, st.door_h) + 0.08                  # as shelter_yurt
    wall_h = dh + 0.12
    ytop = wall_h + 0.08
    H = r * math.tan(math.radians(st.pitch_deg or 24))
    return {"r": r, "dh": dh, "wall_h": wall_h, "ytop": ytop, "H": H}


def ger_core(p, cx, cz, r, room="ger"):
    """shelter_yurt's ger drawn at (cx, cz) in an existing piece (the quarry's mason's ger)."""
    G = ger_dims(p.style, r)
    wall_h, ytop, H, dh = G["wall_h"], G["ytop"], G["H"], G["dh"]
    p.lathe("floor", [(0.0, 0.08), (r + 0.1, 0.08), (r + 0.1, 0.0), (0.0, 0.0)], cx, 0.0, cz, n=24, smooth=False)
    p._collide_box((cx, 0.04, cz), (2 * r, 0.08, 2 * r), None)
    p.ring_wall(cx, cz, r, wall_h + 0.08, t=0.12, gaps=[(0.0, 1.0, Opening(0.0, kind="door", w=1.0, h=min(dh, wall_h - 0.02),
                                                                          style="banded"))], n=24, role="felt", y0=0.0)
    p.roof_cone(cx, cz, r + 0.06, ytop, H, overhang=0.15, role="roof", t=0.08, n=24, inner_role="timber", finial=False)
    p.cyl("timber", cx, ytop + H - 0.25, cz, 0.45, 0.2, n=12, collide=False)
    p.cyl("metal", cx, 0.08, cz, 0.25, 0.6, n=10)
    p.tube("metal", (cx, 0.68, cz), (cx, ytop + H + 0.4, cz), 0.05, n=6)
    p.room(room, cx - r * 0.7, cz - r * 0.7, cx + r * 0.7, cz + r * 0.7, 0.08, ytop + 0.4, fixtures=0)
    p.fixture((cx + r * 0.35, ytop - 0.1, cz - r * 0.3), "ceiling", 0.08, ytop + 0.4, 6.0, 1.0)
    return G


def ger_detail(p, G, cx=0.0, cz=0.0, door_w=1.0, posts=False):
    """Lattice wall, wall-top band, uni roof poles, toono crown, skirt, applique band, girth and roof ropes, door roll."""
    r, wall_h, ytop, H = G["r"], G["wall_h"], G["ytop"], G["H"]
    g = (door_w / 2 + 0.25) / r

    def in_door(a, m=0.03):
        d = (a + PI) % TAU - PI
        return abs(d) < g + m

    def pt(rad, a, y):
        return (cx + rad * math.sin(a), y, cz + rad * math.cos(a))

    def y_in(rho):                                    # the underside of the kernel's felt cone (its timber lining)
        return ytop - 0.02 + H * (1.0 - rho / (r + 0.04))
    re = r + 0.06 + 0.15
    ye = ytop - 0.15 * H / (r + 0.06)

    def y_out(rho):
        return ye + 0.048 + (ytop + H + 0.08 - ye - 0.048) * (1.0 - rho / re)
    # the khana: two diagonal lath sets, each lath in two segments (on the cylinder at its ends and middle)
    lr = r - 0.14                                     # clear of the 24-gon felt wall's inner flats (r - 0.09)
    N = int(round(TAU * lr / 0.32))
    D = (wall_h - 0.14) / lr * 0.9
    for i in range(N):
        a = (i + 0.5) / N * TAU
        for s in (1, -1):
            b = a + s * D
            m = 0.5 * (a + b)
            if in_door(a) or in_door(b) or in_door(m):
                continue
            p0, p1, p2 = pt(lr, a, 0.12), pt(lr, m, 0.12 + (wall_h - 0.14) / 2), pt(lr, b, wall_h - 0.02)
            p.tube("lattice", p0, p1, 0.02, n=4)
            p.tube("lattice", p1, p2, 0.02, n=4)
    # the wall-top band (the lattice's head)
    p.lathe("lattice", [(r - 0.12, wall_h - 0.06), (r - 0.12, wall_h + 0.05), (r - 0.18, wall_h + 0.05),
                        (r - 0.18, wall_h - 0.06), (r - 0.12, wall_h - 0.06)], cx, 0.0, cz, n=40, theta0=g + 0.02,
            theta1=TAU - g - 0.02, smooth=True)
    # the uni: crimson lacquered roof poles from the wall head to the toono
    cR = max(0.55, r * 0.17)
    M = int(round(TAU * r / 0.42))
    for i in range(M):
        a = (i + 0.5) / M * TAU
        p.tube("trim", pt(r - 0.17, a, y_in(r - 0.17) - 0.06), pt(cR + 0.02, a, y_in(cR + 0.02) - 0.06), 0.026, n=5)
    yc = y_in(cR) - 0.11
    p.lathe("trim", [(cR + 0.07, yc - 0.06), (cR + 0.07, yc + 0.06), (cR - 0.05, yc + 0.06), (cR - 0.05, yc - 0.06),
                     (cR + 0.07, yc - 0.06)], cx, 0.0, cz, n=24, smooth=True)
    for k in range(2):                                # the bent spokes of the crown
        a = PI / 4 + k * PI / 2
        q0, q1 = pt(cR - 0.03, a, yc + 0.02), pt(cR - 0.03, a + PI, yc + 0.02)
        mid = (cx, yc + 0.2, cz)
        polyline(p, "trim", [q0, ((q0[0] + mid[0]) / 2, yc + 0.15, (q0[2] + mid[2]) / 2), mid,
                             ((q1[0] + mid[0]) / 2, yc + 0.15, (q1[2] + mid[2]) / 2), q1], 0.022, n=5)
    if posts:                                         # bagana: two posts under the crown (a great ger)
        for s in (-1, 1):
            p.cyl("trim", cx + s * cR * 0.62, 0.08, cz, 0.075, yc - 0.06 - 0.08, n=8)
            p.box("trim", (cx + s * cR * 0.62, yc - 0.1, cz), (0.24, 0.08, 0.24), collide=False)
    # outside: the brown felt skirt, the blue applique band with gold diamonds, girth ropes, roof ropes
    t0, t1 = g + 0.01, TAU - g - 0.01
    p.lathe("feltb", [(r + 0.085, 0.0), (r + 0.085, 0.32)], cx, 0.0, cz, n=40, theta0=t0, theta1=t1)
    yb0, yb1 = wall_h - 0.56, wall_h - 0.14
    p.lathe("band", [(r + 0.085, yb0), (r + 0.085, yb1)], cx, 0.0, cz, n=40, theta0=t0, theta1=t1)
    nd = int(TAU * r / 0.42)
    for i in range(nd):
        a = (i + 0.5) / nd * TAU
        if in_door(a, 0.08):
            continue
        ym, rr = (yb0 + yb1) / 2, r + 0.097
        du, dv = 0.11 / rr, 0.15
        pts = [pt(rr, a - du, ym), pt(rr, a, ym - dv), pt(rr, a + du, ym), pt(rr, a, ym + dv)]
        quad1(p, "yellow", pts, np.array([math.sin(a), 0.0, math.cos(a)]))
    for y in (0.46, wall_h * 0.58, wall_h - 0.06):
        n = 48
        pts = [pt(r + 0.12, t0 + (t1 - t0) * k / n, y) for k in range(n + 1)]
        polyline(p, "rope", pts, 0.02, n=4)
    for i in range(8):
        a = PI / 8 + i * TAU / 8
        p.tube("rope", pt(0.85, a, y_out(0.85) + 0.025), pt(re - 0.05, a, y_out(re - 0.05) + 0.025), 0.02, n=4)
    # the felt door roll over the lacquered door frame
    zr = cz + r + 0.16
    p.tube("felt", (cx - door_w / 2 - 0.18, G["dh"] + 0.3, zr), (cx + door_w / 2 + 0.18, G["dh"] + 0.3, zr), 0.1, n=8)


def sy_tent(key, name, trade, r=3.6):
    p = K.shelter_yurt(key, SY, r=r, venue="workshop", name=name, source=source(key, SY, trade))
    p.family = f"{trade}_tent"
    p.types = ["workshop", f"{trade}_tent"]
    setup(p)
    G = ger_dims(p.style, r)
    ger_detail(p, G)
    return p, G


# ----------------------------------------------------------------------------------------------------------------------
# the Ash Nomads' ridge tent (akRidge): sagging ash-cloth slopes, shear legs, a spired mast, fret bands, guys
# ----------------------------------------------------------------------------------------------------------------------
class Frame:
    def __init__(self, o, U, V, N, off):
        self.o, self.U, self.V, self.N, self.off = (np.array(o, np.float64), np.array(U, np.float64),
                                                     np.array(V, np.float64), np.array(N, np.float64), off)

    def __call__(self, u, v, extra=0.0):
        q = self.o + self.U * u + self.V * v + self.N * (self.off + extra)
        return (float(q[0]), float(q[1]), float(q[2]))


def fseg(p, role, F, a, b, t, extra=0.0):
    du, dv = b[0] - a[0], b[1] - a[1]
    L = math.hypot(du, dv) or 1.0
    nu, nv = -dv / L * t / 2, du / L * t / 2
    pts = [F(a[0] + nu, a[1] + nv, extra), F(b[0] + nu, b[1] + nv, extra), F(b[0] - nu, b[1] - nv, extra),
           F(a[0] - nu, a[1] - nv, extra)]
    quad1(p, role, pts, F.N)


def motif(p, F, kind, cu, v0, v1, hw, role):
    h = v1 - v0
    t = max(0.025, h * 0.09)

    def X(u):
        return cu + u * hw

    def Y(v):
        return v0 + v * h

    def line(pts, tt=t):
        for a, b in zip(pts, pts[1:]):
            fseg(p, role, F, a, b, tt, 0.01)
    if kind == "fret":
        line([(X(-1), Y(.1)), (X(1), Y(.1)), (X(1), Y(.9)), (X(-.6), Y(.9)), (X(-.6), Y(.4)), (X(.4), Y(.4)), (X(.4), Y(.62))])
    elif kind == "spiral":
        pts = []
        for i in range(17):
            a = i / 16 * TAU * 2.0
            rr = 0.92 * (1 - i / 19)
            pts.append((X(math.cos(a) * rr), Y(0.5 + math.sin(a) * rr * 0.45)))
        line(pts, t * 0.9)
    elif kind == "beetle":
        pts = [(X(math.cos(i / 12 * TAU) * 0.45), Y(0.45 + math.sin(i / 12 * TAU) * 0.32)) for i in range(13)]
        line(pts, t * 0.9)
        line([(X(0), Y(.13)), (X(0), Y(.77))], t * 0.6)
        for s in (-1, 1):
            line([(X(s * .15), Y(.77)), (X(s * .3), Y(.95))], t * 0.7)
            for v in (.3, .45, .6):
                line([(X(s * .42), Y(v)), (X(s * .8), Y(v - .12))], t * 0.6)
    elif kind == "diamond":
        quad1(p, role, [F(X(-1), Y(.5), 0.01), F(X(0), Y(.08), 0.01), F(X(1), Y(.5), 0.01), F(X(0), Y(.92), 0.01)], F.N)


def band_run(p, F, u0, u1, v0, v1, figs=("fret", "beetle", "fret", "spiral")):
    """A slate-blue band between red edge strips on a flat face, with yellow figures."""
    quad1(p, "band", [F(u0, v0), F(u1, v0), F(u1, v1), F(u0, v1)], F.N)
    for vv in (v0, v1 - 0.05):
        quad1(p, "red", [F(u0, vv, 0.008), F(u1, vv, 0.008), F(u1, vv + 0.05, 0.008), F(u0, vv + 0.05, 0.008)], F.N)
    h = (v1 - v0) - 0.16
    cell = h * 1.15
    n = int((u1 - u0) / cell)
    if n < 1:
        return
    pad = ((u1 - u0) - n * cell) / 2
    for i in range(n):
        cu = u0 + pad + (i + 0.5) * cell
        motif(p, F, figs[i % len(figs)], cu, v0 + 0.08, v1 - 0.08, cell * 0.4, "yellow")


def spire(p, x, y, z):
    """The bone and gold finial on a mast top (akSpire)."""
    p.sphere("bone", (x, y + 0.1, z), 0.12, scale=(1.0, 1.3, 1.0), n=8)
    p.mb.add_cylinder("gold", 0.2, 0.2, 0.03, n_seg=16, center=(x, y + 0.42, z), rot=K.rot_x(PI / 2))
    p.cyl("gold", x, y + 0.6, z, 0.035, 0.45, r_top=0.004, n=6, collide=False)


def stake(p, x, z):
    p.tube("timber", (x, 0.0, z), (x + 0.04, 0.34, z + 0.02), 0.035, n=4)


def ash_tent(key, name, trade, w=7.0, d=7.0, ye=1.6, h=3.6, sag=0.14, floor="ashfloor", mid_mast=False):
    st = style(AN)
    p = Piece(key, st, "workshop", source(key, AN, trade), name=name, family=f"{trade}_tent",
              types=["workshop", f"{trade}_tent"])
    setup(p)
    hw, hd = w / 2, d / 2
    p.box(floor, (0.0, 0.015, 0.0), (w - 0.04, 0.03, d - 0.04))
    p.y0 = 0.03
    dh = max(2.25, st.door_h)
    dw = 1.2
    yd = dh + 0.06
    nt = 6
    toh = -0.3 / hw

    def prof(t):
        tc = min(max(t, 0.0), 1.0)
        return hw * (1.0 - t), ye + (h - ye) * t - sag * math.sin(PI * tc)
    ts = [toh] + [k / nt for k in range(nt + 1)]
    P = [prof(t) for t in ts]
    oz = 0.24
    # roof slopes (two-sided ash cloth) and the felt lining under them
    for s in (-1, 1):
        nrm = np.array([s * (h - ye), hw, 0.0])
        for (x0, y0), (x1, y1) in zip(P, P[1:]):
            p.quad("roof", [(s * x0, y0, -hd - oz), (s * x0, y0, hd + oz), (s * x1, y1, hd + oz), (s * x1, y1, -hd - oz)])
        for (x0, y0), (x1, y1) in zip(P[1:], P[2:]):
            quad1(p, "wall_in", [(s * x0, y0 - 0.025, -hd + 0.01), (s * x0, y0 - 0.025, hd - 0.01),
                                 (s * x1, y1 - 0.025, hd - 0.01), (s * x1, y1 - 0.025, -hd + 0.01)], -nrm)
        p._collide_box((s * hw / 2, (ye + h) / 2, 0.0), (hw, 0.1, d), K.rot_z(-s * math.atan2(h - ye, hw)))
        # the sawtooth along the eave strip (red and yellow)
        (ax, ay), (bx, by) = P[1], P[2]
        n_ = nrm / np.linalg.norm(nrm)

        def on(f, z, off=0.014):
            q = np.array([s * (ax + (bx - ax) * f), ay + (by - ay) * f, z]) + n_ * off
            return (float(q[0]), float(q[1]), float(q[2]))
        quad1(p, "yellow", [on(0.02, -hd - oz + 0.05), on(0.02, hd + oz - 0.05), on(0.1, hd + oz - 0.05), on(0.1, -hd - oz + 0.05)], n_)
        nz = int((d + 2 * oz - 0.1) / 0.42)
        for k in range(nz):
            z0 = -hd - oz + 0.05 + k * 0.42
            quad1(p, "red" if k % 2 == 0 else "yellow", [on(0.1, z0, 0.016), on(0.1, z0 + 0.42, 0.016), on(0.7, z0 + 0.21, 0.016)], n_)
    # side walls
    for s in (-1, 1):
        p.quad("wall", [(s * hw, 0.0, -hd), (s * hw, 0.0, hd), (s * hw, ye, hd), (s * hw, ye, -hd)])
        p._collide_box((s * hw, ye / 2, 0.0), (0.06, ye, d), None)
        F = Frame((s * hw, 0.0, 0.0), (0.0, 0.0, -s), (0.0, 1.0, 0.0), (s, 0.0, 0.0), 0.015)
        band_run(p, F, -hd + 0.1, hd - 0.1, ye - 0.66, ye - 0.12)

    # gables: columns between the roof's grid x and the door jambs
    def roof_y(x):
        ax = abs(x)
        for (x0, y0), (x1, y1) in zip(P[1:], P[2:]):
            if x1 - 1e-9 <= ax <= x0 + 1e-9:
                f = (x0 - ax) / max(x0 - x1, 1e-9)
                return y0 + (y1 - y0) * f
        return P[1][1]
    xs = sorted({round(v, 5) for (x_, _) in P[1:] for v in (x_, -x_)} | {-dw / 2, dw / 2})
    for zs, front in ((hd, True), (-hd, False)):
        for xa, xb in zip(xs, xs[1:]):
            mid = (xa + xb) / 2
            yb = yd if (front and abs(mid) < dw / 2) else 0.0
            p.quad("wall", [(xa, yb, zs), (xb, yb, zs), (xb, roof_y(xb), zs), (xa, roof_y(xa), zs)])
        sg = 1.0 if front else -1.0
        F = Frame((0.0, 0.0, zs), (sg, 0.0, 0.0), (0.0, 1.0, 0.0), (0.0, 0.0, sg), 0.015)
        if front:
            p._collide_box(((-hw - dw / 2) / 2, ye / 2, zs), (hw - dw / 2, ye, 0.06), None)
            p._collide_box(((hw + dw / 2) / 2, ye / 2, zs), (hw - dw / 2, ye, 0.06), None)
            band_run(p, F, -hw + 0.15, -dw / 2 - 0.18, 0.55, 1.05, ("fret", "spiral"))
            band_run(p, F, dw / 2 + 0.18, hw - 0.15, 0.55, 1.05, ("spiral", "fret"))
        else:
            p._collide_box((0.0, h / 2, zs), (w, h, 0.06), None)
            band_run(p, F, -hw + 0.15, hw - 0.15, 0.55, 1.05, ("fret", "beetle", "fret", "spiral"))
    # the door: jamb poles, the flap rolled over the doorway, tied-back side flaps
    for s in (-1, 1):
        p.tube("timber", (s * (dw / 2 + 0.05), 0.0, hd - 0.04), (s * (dw / 2 + 0.05), yd + 0.05, hd - 0.04), 0.04, n=6)
        quad1(p, "wall_in", [(s * dw / 2, yd - 0.05, hd + 0.03), (s * (dw / 2 + 0.38), yd - 0.05, hd + 0.03),
                             (s * (dw / 2 + 0.1), 0.95, hd + 0.03)], np.array([0, 0, 1.0]))
    p.tube("timber", (-dw / 2 - 0.1, yd + 0.04, hd - 0.04), (dw / 2 + 0.1, yd + 0.04, hd - 0.04), 0.04, n=6)
    p.tube("wall", (-dw / 2 - 0.25, yd + 0.16, hd + 0.1), (dw / 2 + 0.25, yd + 0.16, hd + 0.1), 0.1, n=8)
    p.portals.append({"id": f"{key}.d0", "pos": [0.0, p.y0, hd], "yaw": 0.0, "sign": 1, "w": dw, "h": round(dh, 3), "t": 0.07,
                      "doorKind": "swing", "pair": False, "style": None, "archway": True, "explicit": True, "kind": "door",
                      "walkFrom": [0.0, p.y0, hd + 2.4], "walkTo": [0.0, p.y0, hd - 1.6]})
    # poles: ridge pole, front shear legs crossing over the ridge (clear of the doorway), the spired back mast, eave posts
    p.tube("timber", (0.0, h - 0.08, -hd - 0.08), (0.0, h - 0.08, hd + 0.08), 0.05, n=6)
    lx = hw - 0.45
    xtop = h + 0.45
    for s in (-1, 1):
        p.tube("timber", (s * lx, 0.0, hd - 0.12), (-s * 0.16, xtop, hd - 0.12), 0.05, n=6)
    mast_top = h + 1.5
    masts = [(0.0, -hd + 0.14)] + ([(0.0, 0.0)] if mid_mast else [])
    for (mx, mz) in masts:
        p.cyl("timber", mx, 0.0, mz, 0.07, mast_top, n=8)
        spire(p, mx, mast_top, mz)
        p.quad("red", [(mx + 0.05, mast_top - 0.25, mz), (mx + 1.0, mast_top - 0.42, mz + 0.05), (mx + 0.05, mast_top - 0.6, mz)])
    for s in (-1, 1):
        nposts = max(2, int(round(d / 1.7)) + 1)
        for k in range(nposts):
            z = -hd + 0.12 + (d - 0.24) * k / (nposts - 1)
            p.tube("timber", (s * (hw - 0.06), 0.0, z), (s * (hw - 0.06), ye - 0.02, z), 0.035, n=5)
            a = (s * (hw + 0.26), ye - 0.2, z)
            g = (s * (hw + 1.5), 0.3, z * 1.05)
            polyline(p, "rope", [a, ((a[0] + g[0]) / 2, (a[1] + g[1]) / 2 - 0.04, (a[2] + g[2]) / 2), g], 0.012, n=4)
            stake(p, g[0], g[2])
        # the front cross and the back mast are guyed out at the corners, clear of the door's approach
        for (q, g) in (((0.0, xtop - 0.1, hd - 0.12), (s * 2.1, 0.3, hd + 2.7)),
                       ((0.0, mast_top - 0.15, -hd + 0.14), (s * 1.8, 0.3, -hd - 2.6))):
            polyline(p, "rope", [q, ((q[0] + g[0]) / 2, (q[1] + g[1]) / 2 - 0.08, (q[2] + g[2]) / 2), g], 0.013, n=4)
            stake(p, g[0], g[2])
    p.room("tent", -hw + 0.1, -hd + 0.1, hw - 0.1, hd - 0.1, p.y0, ye + (h - ye) * 0.5, fixtures=2 if d > 7.5 else 1)
    return p, {"w": w, "d": d, "hw": hw, "hd": hd, "ye": ye, "h": h}


def beetle_skull(p, x, y, z):
    """A war beetle's skull over the door, its mandibles spread."""
    p.sphere("bone", (x, y, z), 0.26, scale=(1.3, 0.75, 1.0), n=10)
    for s in (-1, 1):
        pts = []
        for i in range(5):
            t = i / 4
            pts.append((x + s * (0.15 + t * 0.5), y + 0.04 + math.sin(t * PI) * 0.18, z + 0.1 + t * 0.25))
        polyline(p, "trim", pts, 0.04, n=5)
        p.sphere("stone", (x + s * 0.12, y + 0.05, z + 0.24), 0.05, n=6)


def banner_pole(p, x, z, h=5.2):
    """akBanner: a pole with a crossbar, a long red banner, a yellow disc."""
    with p.fitting("banner pole"):
        p.cyl("timber", x, 0.0, z, 0.07, h, n=8)
        p.tube("timber", (x - 0.45, h - 0.5, z), (x + 0.45, h - 0.5, z), 0.035, n=5)
        p.quad("red", [(x - 0.32, h - 0.55, z + 0.05), (x + 0.32, h - 0.55, z + 0.05), (x + 0.3, h - 2.9, z + 0.08),
                       (x - 0.3, h - 2.75, z + 0.08)])
        p.mb.add_cylinder("gold", 0.28, 0.28, 0.03, n_seg=16, center=(x, h - 0.15, z + 0.02), rot=K.rot_x(PI / 2))
        spire(p, x, h, z)


# ----------------------------------------------------------------------------------------------------------------------
# the Scyvoi pieces
# ----------------------------------------------------------------------------------------------------------------------
def sy_butcher():
    key = "sy_butcher_tent"
    p, G = sy_tent(key, "Butcher's ger", "butcher")
    r, y = G["r"], p.y0
    p.io = io_for(SY, "butcher", ["livestock (goats, bison, cattle)", "salt"], ["meat", "borts (dried meat)", "hides", "tallow", "bone"],
                  "butcher_block", ["slaughter post outside", "gambrel", "offal tub", "block and cutting table", "salting trough",
                                    "borts drying rack", "hide stack", "drying line outside"])
    # outside: the slaughter post and its blood stone, to the door's left; the borts drying line to its right
    block_post(p, *polar(r + 1.5, -38), y=0.0)
    trough(p, *polar(r + 1.4, -60), 1.2, ry=math.radians(-60), y=0.0)
    drying_line(p, polar(r + 1.2, 40), polar(r + 1.2, 95), y=0.0, n=12)
    # inside, sunwise from the door
    b0, b1 = frame2(p, polar(2.75, -62), polar(2.75, -118), 2.15, name="gambrel")
    p.hooks_rail(b0, b1, n=6, carcass=3)
    jar(p, *polar(2.0, -90), h=0.5, r=0.24, top="meat")
    p.block(*polar(2.35, 168))
    p.table(*polar(2.65, -150), 1.3, 0.7, ry=math.radians(-150))
    trough(p, *polar(2.6, 140), 1.3, ry=math.radians(140))
    p.sacks(*polar(2.35, 115), 2)
    b0, b1 = frame2(p, polar(2.8, 72), polar(2.8, 102), 1.85, name="borts rack")
    strips(p, b0, b1, 8, L=0.6)
    hide_stack(p, *polar(2.55, 45), ry=0.6)
    p.rug(0.0, 0.9, 1.4, 1.0)
    return p


def sy_brew():
    key = "sy_brew_tent"
    p, G = sy_tent(key, "Brewer's ger (airag and arkhi)", "brew")
    p.io = io_for(SY, "brew", ["milk (mares', bison)", "grain", "firewood"], ["airag (fermented milk)", "arkhi (milk spirit)"],
                  "still", ["milk pails in", "hide churning bag", "fermenting jars", "arkhi still on its fire",
                            "filled skins on a rack", "sealed jars and casks out"])
    for k in range(3):
        pail(p, *polar(2.75, -36 - k * 9))
    # the churning bag (khukhuur) hung in its frame with the plunger
    b0, b1 = frame2(p, polar(2.75, -66), polar(2.75, -92), 1.9, name="churn frame")
    with p.fitting("churning bag"):
        c = polar(2.75, -79)
        p.tube("rope", (c[0], 1.83, c[1]), (c[0], 1.55, c[1]), 0.01, n=3)
        p.sphere("hide", (c[0], 1.05, c[1]), 0.42, scale=(0.9, 1.25, 0.8), n=12)
        p.tube("timber", (c[0], 1.45, c[1]), (c[0] + 0.1, 2.1, c[1] + 0.05), 0.025, n=4)
    for k, a in enumerate((-112, -128, -144, -160)):
        jar(p, *polar(2.85, a), h=0.85, r=0.28)
    # the still: cauldron of fermented milk, the stave cylinder, the cold-water bowl, the spout to a jar
    sx, sz = polar(1.9, 180)
    cauldron(p, sx, sz, 0.38, tripod=False)
    with p.fitting("still"):
        yb = p.y0 + 0.34 + 0.34
        p.lathe("plank", [(0.36, 0.0), (0.33, 0.75), (0.29, 0.75), (0.31, 0.02)], sx, yb, sz, n=14)
        for hh in (0.12, 0.62):
            p.lathe("metal", [(0.36 - 0.04 * hh + 0.012, hh - 0.025), (0.36 - 0.04 * hh + 0.012, hh + 0.025)], sx, yb, sz, n=14)
        p.lathe("metal", [(0.0, 0.0), (0.2, 0.0), (0.38, 0.16), (0.36, 0.16), (0.19, 0.02), (0.0, 0.02)], sx, yb + 0.75, sz, n=14)
        p.cyl("liquid", sx, yb + 0.88, sz, 0.34, 0.01, n=14, collide=False)
        p.tube("bronze", (sx + 0.3, yb + 0.4, sz), (sx + 0.8, yb - 0.1, sz + 0.15), 0.025, n=5)
    jar(p, sx + 0.9, sz + 0.2, h=0.55, r=0.2)
    wood_stack(p, *polar(2.8, 146), ry=math.radians(146))
    # filled skins on a rack, sealed jars and a cask by the door
    b0, b1 = frame2(p, polar(2.75, 118), polar(2.75, 92), 1.75, name="skins rack")
    with p.fitting("skins"):
        for k in range(4):
            f = (k + 0.5) / 4
            q = (b0[0] + (b1[0] - b0[0]) * f, b0[1], b0[2] + (b1[2] - b0[2]) * f)
            p.tube("rope", q, (q[0], q[1] - 0.15, q[2]), 0.008, n=3)
            skin_bag(p, q[0], q[1] - 0.5, q[2], 1.0)
    for k, a in enumerate((68, 56)):
        jar(p, *polar(2.85, a), h=0.7, r=0.24)
    p.barrel(*polar(2.55, 42), r=0.28, h=0.75)
    return p


def sy_guest():
    key = "sy_guest_tent"
    p, G = sy_tent(key, "Guest ger and salamander tether line", "guest")
    r = G["r"]
    p.io = io_for(SY, "guest", ["food", "fodder", "firewood"], ["lodging", "stabling (salamander line)"], "hearth",
                  ["tether line and trough outside", "saddle rack at the door", "guest beds round the wall",
                   "low table and cushions by the stove"])
    p.bed(*polar(2.55, 180), ry=PI / 2, w=0.95, l=2.0)
    p.bed(*polar(2.55, -90), ry=0.0)
    p.bed(*polar(2.55, 90), ry=0.0)
    p.chest(*polar(2.8, -140), ry=math.radians(-140))
    p.chest(*polar(2.8, 140), ry=math.radians(140))
    low_table(p, 0.0, -1.2, 1.0, 0.55)
    for a in (-60, 60, 150, -150):
        cushion(p, *polar(1.15, a), ry=math.radians(a))
    saddle_rack(p, *polar(2.55, -42), ry=math.radians(-42 + 90))
    jar(p, *polar(2.75, 42), h=0.8, r=0.26)
    pail(p, *polar(2.45, 52), milk=False)
    # outside: the salamander tether line and its trough (for visiting riders)
    tether_line(p, polar(r + 1.6, 62), polar(r + 1.6, 118), y=0.0, n_posts=3)
    trough(p, *polar(r + 2.5, 90), 1.6, ry=PI / 2, y=0.0)
    return p


def sy_healer():
    key = "sy_healer_tent"
    p, G = sy_tent(key, "Healer's ger (bonesetter and herbalist)", "healer")
    p.io = io_for(SY, "healer", ["herbs", "linen", "spirits", "splints"], ["care", "simples"], "cot",
                  ["waiting bench", "bonesetting cot and splint rack", "herb drying rack", "simples shelves and chests",
                   "preparing table with mortar", "recovery cot"])
    p.bench(*polar(2.75, -48), 1.3, ry=math.radians(-48))
    p.bed(*polar(2.55, -100), ry=0.0)
    splint_rack(p, *polar(2.85, -140), ry=math.radians(-140))
    b0, b1 = frame2(p, polar(2.75, 160), polar(2.75, -165), 1.95, name="herb rack")
    herb_bundles(p, b0, b1, 7)
    # bundles hung from the roof poles over the back of the ger
    G_ = G
    for a in (-25, 0, 25):
        q = polar(2.2, 180 + a)
        yb = G_["ytop"] - 0.02 + G_["H"] * (1.0 - 2.2 / (G_["r"] + 0.04)) - 0.07
        herb_bundles(p, (q[0] - 0.2, yb, q[1]), (q[0] + 0.2, yb, q[1]), 2, L=0.28)
    p.shelves(*polar(2.95, 130), 1.3, 0.35, 1.5, ry=math.radians(130) + PI, goods="jars", n=4)
    p.chest(*polar(2.75, 108), ry=math.radians(108))
    mortar_table(p, *polar(2.35, 82), ry=math.radians(82))
    p.bed(*polar(2.55, 52), ry=0.0)
    return p


def sy_dairy():
    key = "sy_dairy_tent"
    p, G = sy_tent(key, "Milking pen and cheese ger", "dairy")
    r = G["r"]
    p.io = io_for(SY, "dairy", ["milk (goats, bison, cattle)", "salt", "firewood"], ["butter", "curd", "aaruul (dried curd)", "cheese"],
                  "churn", ["milking pen outside", "pails in", "churns", "curd cauldron", "curd press", "drying boards",
                            "cheese rack"])
    # outside, to the ger's left: the milking pen with stools and pails (its gate toward the door side)
    x0, x1 = -r - 4.6, -r - 0.7
    p.pen(x0, -2.0, x1, 2.0, h=1.1, y=0.0, gate_side="front")
    for k in range(2):
        stool(p, x0 + 1.2 + k * 1.5, 0.4 - k * 0.7, y=0.0)
        pail(p, x0 + 1.55 + k * 1.5, 0.45 - k * 0.7, y=0.0)
    trough(p, x0 + 1.9, -1.45, 1.6, y=0.0, liquid=True)
    # inside, sunwise
    for k in range(2):
        pail(p, *polar(2.75, -38 - k * 9))
    jar(p, *polar(2.8, -58), h=0.7, r=0.24, top="milk")
    p.churn(*polar(2.75, -80))
    p.churn(*polar(2.75, -94))
    cauldron(p, *polar(1.95, -150), 0.34)
    press(p, *polar(2.6, 160), ry=math.radians(160))
    curd_boards(p, *polar(2.75, 122), 1.3, ry=math.radians(122))
    p.cheese_rack(*polar(2.95, 80), 1.3, ry=math.radians(80) + PI)
    p.sacks(*polar(2.5, 52), 2)
    return p


def sy_mess():
    key = "sy_mess_tent"
    r = 5.0
    p = K.shelter_yurt(key, SY, r=r, venue="tavern", name="Mess ger", source=source(key, SY, "mess"))
    p.family, p.types = "mess_tent", ["tavern", "mess_tent"]
    setup(p)
    G = ger_dims(p.style, r)
    ger_detail(p, G, posts=True)
    p.io = io_for(SY, "mess", ["food (meat, grain, milk)", "water", "firewood"], ["meals"], "cauldron",
                  ["stores", "cutting table", "cook's bench", "great cauldron", "serving board", "low tables and benches",
                   "wash trough at the door"])
    p.fixture((-2.0, G["ytop"] - 0.1, 1.2), "ceiling", p.y0, G["ytop"] + 0.4, 6.5, 1.0)
    # stores: grain sacks, skins of milk, hung meat
    p.sacks(*polar(4.15, -38), 4)
    jar(p, *polar(4.35, -52), h=0.85, r=0.28)
    jar(p, *polar(4.35, -60), h=0.85, r=0.28)
    b0, b1 = frame2(p, polar(4.2, -68), polar(4.2, -84), 2.0, name="meat frame")
    strips(p, b0, b1, 5, L=0.6, w=0.16)
    p.block(*polar(3.5, -98))
    p.table(*polar(4.1, -110), 1.6, 0.75, ry=math.radians(-110))
    p.table(*polar(4.1, -140), 1.6, 0.75, ry=math.radians(-140))
    cauldron(p, *polar(3.6, 180), 0.55)
    wood_stack(p, *polar(4.35, 160), ry=math.radians(160))
    p.counter(*polar(4.0, 135), 1.8, 0.55, 0.9, ry=math.radians(135))
    with p.fitting("bowls"):
        c = polar(4.0, 135)
        for k in range(4):
            q = (c[0] + 0.25 * (k - 1.5) * math.cos(math.radians(135)), c[1] - 0.25 * (k - 1.5) * math.sin(math.radians(135)))
            p.lathe("plank", [(0.0, 0.0), (0.06, 0.0), (0.11, 0.08), (0.1, 0.08), (0.05, 0.012), (0.0, 0.012)],
                    q[0], p.y0 + 0.9, q[1], n=10)
    # the band's low tables, benches and cushions
    for a in (95, 58):
        tx, tz = polar(3.3, a)
        low_table(p, tx, tz, 1.6, 0.6, ry=math.radians(a))
        for s in (-1, 1):
            q = polar(3.3 + s * 0.7, a)
            p.bench(q[0], q[1], 1.6, 0.36, 0.38, ry=math.radians(a))
    low_table(p, -1.6, 1.4, 1.4, 0.6, ry=math.radians(-50))
    for a in (-62, -38, -20):
        cushion(p, *polar(2.6 if a != -62 else 2.4, a))
    trough(p, *polar(4.2, 24), 1.4, ry=math.radians(24 + 90))
    return p


def pillow_block(p, cx, cz, w, h, dep, ry, seed, y=0.0, role="andesite"):
    """A pillowed polygonal block (the Baelu's fitted masonry): an irregular convex polygon face extruded, its face
    bulging in a second, inset layer."""
    rng = np.random.default_rng(seed)
    n = int(rng.integers(5, 8))
    angs = np.sort(rng.uniform(0, TAU, n))
    angs = angs + (TAU / n * np.arange(n) - angs) * 0.6
    poly = [(w / 2 * math.cos(a) * float(rng.uniform(0.85, 1.0)), h / 2 + h / 2 * math.sin(a) * float(rng.uniform(0.85, 1.0)))
            for a in angs]
    miny = min(v for _, v in poly)
    poly = [(u, v - miny) for (u, v) in poly]
    R = K.rot_y(ry)
    o = np.array([cx, y, cz]) + R @ np.array([0.0, 0.0, -dep / 2])
    au, av = R @ np.array([1.0, 0, 0]), np.array([0.0, 1.0, 0.0])
    p.prism(role, poly, tuple(o), tuple(au), tuple(av), dep, collide=True)
    c = np.mean(np.array(poly), axis=0)
    inner = [(c[0] + (u - c[0]) * 0.82, c[1] + (v - c[1]) * 0.82) for (u, v) in poly]
    p.prism(role, inner, tuple(o + R @ np.array([0, 0, dep])), tuple(au), tuple(av), 0.06)
    p.prism(role, inner, tuple(o), tuple(au), tuple(av), -0.06)


def rock_block(p, role, c, s, rng, ry=0.0, jit=0.1):
    hx, hy, hz = s[0] / 2, s[1] / 2, s[2] / 2
    V = []
    for sy_ in (-1, 1):
        for sz in (-1, 1):
            for sx in (-1, 1):
                j = rng.uniform(-jit, jit, 3) if sy_ > 0 else np.array([rng.uniform(-jit, jit), 0.0, rng.uniform(-jit, jit)])
                V.append(np.array([sx * hx, sy_ * hy, sz * hz]) + j)
    R = K.rot_y(ry)
    V = [tuple(np.array(c) + R @ v) for v in V]
    faces = [(0, 1, 3, 2), (4, 5, 7, 6), (0, 1, 5, 4), (2, 3, 7, 6), (0, 2, 6, 4), (1, 3, 7, 5)]
    p.solid(role, V, faces)
    p._collide_box(tuple(c), tuple(s), R)


def sy_quarry():
    key = "sy_quarry"
    st = style(SY)
    p = Piece(key, st, "workshop", source(key, SY, "quarry"), name="Quarry and mason's yard (the Baelu's stone)",
              family="quarry", types=["workshop", "quarry"])
    setup(p)
    use(p, "andesite", "redrock", "spoil")
    p.io = io_for(SY, "quarry", ["tools (bronze and stone)", "timber", "rope"], ["stone", "fitted stone (Baelu masonry)"],
                  "banker", ["red-rock face (a block split off with wedges)", "shear-legs hoist", "log track and sledge",
                             "pillowed blocks dressed on bankers", "dressed blocks laid out", "mason's ger (tools)"])
    W, D = 18.0, 15.0
    rng = np.random.default_rng(4711)
    p.box("spoil", (0.0, 0.01, 0.0), (W, 0.02, D), collide=False)
    # the stepped rock face at the back: three benches of red rock blocks
    zb = -D / 2
    # the outcrop's back: a bank of red rock falling away behind the face (it is cut into a hill, not a wall)
    p.solid("redrock", [(-W / 2, 0.0, zb - 3.2), (W / 2, 0.0, zb - 3.2), (W / 2, 0.0, zb + 0.3), (-W / 2, 0.0, zb + 0.3),
                        (-W / 2 + 0.6, 3.3, zb + 0.3), (W / 2 - 0.6, 3.3, zb + 0.3), (W / 2 - 0.6, 3.0, zb - 0.6),
                        (-W / 2 + 0.6, 3.0, zb - 0.6)],
            [(0, 1, 2, 3), (3, 2, 5, 4), (7, 6, 5, 4), (0, 1, 6, 7), (0, 3, 4, 7), (1, 2, 5, 6)])
    p._collide_box((0.0, 1.5, zb - 1.4), (W, 3.0, 3.4), None)
    # three benches of irregular blocks, staggered, of uneven width, height, depth and lean
    for k, (depth, top) in enumerate(((3.6, 3.5), (2.6, 2.35), (1.6, 1.25))):
        x = -W / 2 - float(rng.uniform(0.0, 0.8))
        while x < W / 2 - 0.3:
            bw = float(rng.uniform(1.4, 3.6))
            bw = min(bw, W / 2 + 0.2 - x)
            hh = top + float(rng.uniform(-0.45, 0.4))
            dd = depth + float(rng.uniform(-0.45, 0.35))
            rock_block(p, "redrock", (x + bw / 2, hh / 2, zb + 0.3 + dd / 2 - 0.3), (bw + 0.15, hh, dd), rng,
                       ry=float(rng.uniform(-0.12, 0.12)), jit=0.28)
            x += bw
    for i in range(9):                                 # fallen spalls at the foot of the face
        sx_ = float(rng.uniform(-8.3, -1.6)) if i < 6 else float(rng.uniform(4.4, 8.3))
        rock_block(p, "redrock", (sx_, 0.18, zb + 3.9 + float(rng.uniform(0, 1.2))),
                   (float(rng.uniform(0.4, 0.9)), 0.36, float(rng.uniform(0.3, 0.7))), rng, ry=float(rng.uniform(0, PI)), jit=0.08)
    # a block being split off the foot of the face, wooden wedges driven into its top
    rock_block(p, "redrock", (-2.3, 0.45, zb + 2.3), (1.6, 0.9, 1.0), rng, ry=0.15, jit=0.05)
    for i in range(4):
        p.box("timber", (-2.85 + i * 0.36, 0.95, zb + 2.3 + 0.05 * i), (0.07, 0.2, 0.12), ry=0.15, collide=False)
    # the shear-legs hoist over the bench lip, a block slung from it
    hx, hz = 2.5, zb + 2.6
    apex = (hx, 5.4, hz + 0.7)
    for s in (-1, 1):
        p.tube("timber", (hx + s * 1.3, 0.0, hz + 1.6), apex, 0.11, n=8)
    p.mb.add_cylinder("plank", 0.14, 0.14, 0.12, n_seg=12, center=(apex[0], apex[1] - 0.25, apex[2]), rot=K.rot_z(PI / 2))
    polyline(p, "rope", [apex, (hx, 5.0, hz - 1.4), (hx, 1.8, zb + 0.6)], 0.02, n=4)    # the back stay to the bench
    p.tube("rope", (apex[0], apex[1] - 0.3, apex[2]), (hx, 1.45, hz + 0.7), 0.018, n=4)
    for s in (-1, 1):
        p.tube("rope", (hx, 1.45, hz + 0.7), (hx + s * 0.35, 1.05, hz + 0.7), 0.014, n=4)
    pillow_block(p, hx, hz + 0.7, 0.9, 0.62, 0.6, 0.3, 11, y=0.45)
    p.tube("rope", (hx + 1.5, 0.0, hz + 2.5), (hx + 0.3, 1.2, hz + 0.9), 0.016, n=4)       # the hauling line, staked
    stake(p, hx + 1.5, hz + 2.5)
    # the log track toward the yard, rollers, the sledge with a block
    for k in range(7):
        z = hz + 1.4 + k * 0.75
        p.mb.add_cylinder("timber", 0.1, 0.1, 1.9, n_seg=8, center=(0.0 + 0.1 * (k % 2), 0.1, z), rot=K.rot_z(PI / 2))
    p._collide_box((0.05, 0.1, hz + 1.4 + 3 * 0.75), (1.9, 0.2, 7 * 0.75), None)
    with p.fitting("sledge"):
        for s in (-1, 1):
            p.box("timber", (s * 0.5, 0.3, hz + 3.6), (0.16, 0.14, 2.2), chamfer=True)
        for k in range(3):
            p.box("plank", (0.0, 0.4, hz + 2.8 + k * 0.8), (1.2, 0.06, 0.22), collide=False)
        pillow_block(p, 0.0, hz + 3.6, 1.0, 0.75, 0.8, 0.05, 23, y=0.43)
    # the mason's yard: bankers with blocks being dressed, hammerstones, dressed blocks laid out
    for i, (bx, bz, ry, sd) in enumerate(((-6.5, 0.4, 0.2, 31), (-3.8, 1.2, -0.25, 37))):
        with p.fitting("banker"):
            p.box("andesite", (bx, 0.3, bz), (1.4, 0.6, 1.0), ry=ry)
            pillow_block(p, bx, bz, 1.0, 0.6, 0.7, ry, sd, y=0.6)
            for k in range(3):
                p.sphere("stone", (bx + 0.85 * math.cos(ry) + 0.1 * k, 0.1, bz - 0.85 * math.sin(ry) + 0.25 * k - 0.25), 0.1,
                         scale=(1.0, 0.8, 1.0), n=6)
    for i, (bx, bz, ry, sd) in enumerate(((-7.0, 3.6, 0.1, 41), (-5.6, 4.5, -0.3, 43), (-3.6, 4.0, 0.25, 47),
                                          (-2.2, 5.6, 0.0, 53))):
        with p.fitting("dressed block"):
            pillow_block(p, bx, bz, 1.1, 0.8, 0.75, ry, sd, y=0.0)
    for k in range(10):
        p.sphere("andesite", (-5.0 + float(rng.uniform(-2, 2)), 0.062, 2.4 + float(rng.uniform(-0.8, 0.8))), 0.09,
                 scale=(1.3, 0.6, 1.0), n=5)
    jar(p, -1.6, 2.3, h=0.8, r=0.27, y=0.0)
    jar(p, -1.1, 2.6, h=0.7, r=0.24, y=0.0)
    # the mason's ger: tool store and shelter (the walk-in)
    gx, gz, gr = 5.2, 3.3, 2.7
    G = ger_core(p, gx, gz, gr, room="masons_ger")
    ger_detail(p, G, cx=gx, cz=gz)
    yg = 0.08
    p.rack(*polar(2.15, -95, gx, gz), 1.3, 1.6, ry=math.radians(-95), y=yg, hangs="hide", n=2)
    with p.fitting("tools"):
        c = polar(2.2, -95, gx, gz)
        for k in range(4):
            q = (c[0] + 0.02 * k, c[1] - 0.45 + 0.3 * k)
            p.tube("timber", (q[0] + 0.15, yg, q[1]), (q[0] - 0.05, yg + 1.2, q[1]), 0.02, n=4)
            p.box("metal", (q[0] - 0.05, yg + 1.24, q[1]), (0.08, 0.1, 0.18), collide=False)
    with p.fitting("hammerstone basket"):
        c = polar(2.0, -140, gx, gz)
        p.lathe("reed", [(0.0, 0.0), (0.24, 0.0), (0.3, 0.38), (0.28, 0.38), (0.22, 0.03), (0.0, 0.03)], c[0], yg, c[1], n=10)
        for k in range(5):
            p.sphere("stone", (c[0] + 0.12 * math.cos(k * 1.3), yg + 0.32, c[1] + 0.12 * math.sin(k * 1.3)), 0.08, n=6)
    p.chest(*polar(2.0, 165, gx, gz), ry=math.radians(165), y=yg)
    p.bed(*polar(1.85, 95, gx, gz), ry=0.0, y=yg)
    jar(p, *polar(2.05, 50, gx, gz), h=0.7, r=0.22, y=yg)
    p.room("yard", -W / 2, -D / 2, W / 2, D / 2, 0.0, 3.0, enclosed=False, fixtures=0)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# the Ash Nomads' pieces
# ----------------------------------------------------------------------------------------------------------------------
def an_butcher():
    key = "an_butcher_tent"
    p, T = ash_tent(key, "Butcher's tent", "butcher", w=7.0, d=7.0)
    hw, hd, y = T["hw"], T["hd"], p.y0
    p.io = io_for(AN, "butcher", ["livestock (runners, millipedes)", "salt"], ["meat", "dried meat", "hides", "tallow", "chitin", "bone"],
                  "butcher_block", ["slaughter post outside", "gambrel", "offal tub", "block and cutting table",
                                    "salting trough", "meat drying rack", "hides", "drying line outside"])
    block_post(p, -2.6, hd + 1.7, y=0.0)
    drying_line(p, (hw + 0.6, hd + 0.9), (hw + 0.6, -hd + 1.0), y=0.0, n=14)
    b0, b1 = frame2(p, (-hw + 1.0, 1.6), (-hw + 1.0, -1.3), 1.85, name="gambrel")
    p.hooks_rail(b0, b1, n=6, carcass=3)
    jar(p, -hw + 1.0, -2.2, h=0.5, r=0.24, top="meat")
    p.block(-0.75, -hd + 0.75)
    p.table(1.0, -hd + 0.7, 1.4, 0.7)
    trough(p, hw - 0.75, -1.5, 1.3, ry=PI / 2)
    p.sacks(hw - 1.4, -hd + 0.5, 2)
    b0, b1 = frame2(p, (hw - 1.0, 0.0), (hw - 1.0, 1.5), 1.75, name="meat rack")
    strips(p, b0, b1, 7, L=0.55)
    hide_stack(p, hw - 1.1, hd - 0.9, ry=0.3)
    return p


def an_weaver():
    key = "an_weaver_tent"
    p, T = ash_tent(key, "Weaver's tent (Nazca-pattern cloth)", "weaver", w=7.2, d=7.6)
    hw, hd = T["hw"], T["hd"]
    p.io = io_for(AN, "weaver", ["wool (fleece)", "yarn", "dyestuff", "mordant"], ["cloth (Nazca-pattern)", "dyed yarn"], "loom",
                  ["fleece sacks", "spinning stool and distaff", "dye pots on the fire", "hank drying rack", "floor loom",
                   "bolts of cloth"])
    with p.fitting("fleece sacks"):
        for k in range(3):
            p.sphere("fleece", (-hw + 0.75 + 0.45 * (k % 2), p.y0 + 0.3, hd - 1.0 - 0.5 * k), 0.32, scale=(0.9, 0.9, 0.8), n=8)
    spinning(p, -hw + 1.2, 0.2, ry=PI / 2)
    fire_ring(p, -1.6, -hd + 1.3, 0.55)
    with p.fitting("dye pots"):
        for k, (dx, dz, col) in enumerate(((-0.22, 0.0, "red"), (0.24, 0.12, "yellow"), (0.0, -0.3, "band"))):
            jar(p, -1.6 + dx, -hd + 1.3 + dz, h=0.42, r=0.2, y=p.y0 + 0.1, lid=False, top=col)
    jar(p, -2.7, -hd + 0.6, h=0.6, r=0.22)
    p.rack(0.9, -hd + 0.8, 1.6, 1.9, hangs="red", n=2)
    p.rack(1.9, -hd + 1.45, 1.2, 1.8, ry=0.4, hangs="yellow", n=2)
    p.loom(hw - 1.35, 0.6, ry=-PI / 2)
    p.shelves(hw - 0.55, hd - 1.15, 1.2, 0.4, 1.3, ry=-PI / 2, goods="bolts", n=4)
    p.rug(0.0, 0.4, 1.6, 2.2)
    return p


def an_brew():
    key = "an_brew_tent"
    p, T = ash_tent(key, "Brewer's tent", "brew", w=7.0, d=7.0)
    hw, hd = T["hw"], T["hd"]
    p.io = io_for(AN, "brew", ["grain", "milk", "firewood"], ["fermented drink in skins and jars", "spirits"], "still",
                  ["grain sacks and milk skins in", "fermenting jars", "still on its fire ring", "casks", "skins on a rack",
                   "sealed jars out"])
    p.sacks(-hw + 0.5, hd - 1.4, 4)
    for k in range(4):
        jar(p, -hw + 0.6, 0.6 - k * 0.68, h=0.85, r=0.27)
    sx, sz = -0.9, -hd + 1.0
    cauldron(p, sx, sz, 0.38, tripod=False)
    with p.fitting("still"):
        yb = p.y0 + 0.68
        p.lathe("plank", [(0.36, 0.0), (0.33, 0.75), (0.29, 0.75), (0.31, 0.02)], sx, yb, sz, n=14)
        p.lathe("metal", [(0.0, 0.0), (0.2, 0.0), (0.38, 0.16), (0.36, 0.16), (0.19, 0.02), (0.0, 0.02)], sx, yb + 0.75, sz, n=14)
        p.cyl("liquid", sx, yb + 0.88, sz, 0.34, 0.01, n=14, collide=False)
        p.tube("bronze", (sx + 0.3, yb + 0.4, sz), (sx + 0.85, yb - 0.15, sz + 0.1), 0.025, n=5)
    jar(p, sx + 0.95, sz + 0.15, h=0.5, r=0.2)
    wood_stack(p, -2.6, -hd + 0.65)
    p.barrel(hw - 0.8, -1.9, r=0.3, h=0.8)
    p.barrel(hw - 0.8, -1.2, r=0.3, h=0.8)
    b0, b1 = frame2(p, (hw - 1.0, -0.4), (hw - 1.0, 1.2), 1.8, name="skins rack")
    with p.fitting("skins"):
        for k in range(4):
            f = (k + 0.5) / 4
            q = (b0[0], b0[1], b0[2] + (b1[2] - b0[2]) * f)
            p.tube("rope", q, (q[0], q[1] - 0.15, q[2]), 0.008, n=3)
            skin_bag(p, q[0], q[1] - 0.5, q[2])
    for k in range(2):
        jar(p, hw - 0.7 - 0.55 * k, hd - 0.8, h=0.7, r=0.24)
    return p


def an_guest():
    key = "an_guest_tent"
    p, T = ash_tent(key, "Guest tent and beetle line", "guest", w=7.4, d=7.6, floor="floor")
    hw, hd = T["hw"], T["hd"]
    p.io = io_for(AN, "guest", ["food", "fodder", "firewood"], ["lodging", "stabling (beetle line)"], "hearth",
                  ["beetle line and trough outside", "saddle rack", "bedrolls along both walls", "honoured cot at the back",
                   "hearth, low table and cushions"])
    saddle_rack(p, -hw + 1.0, hd - 1.0, ry=PI / 2)
    for s in (-1, 1):
        for k in range(2):
            bedroll(p, s * (hw - 0.75), 0.6 - k * 2.1, ry=0.0)
    p.bed(0.0, -hd + 0.75, ry=PI / 2)
    p.chest(-1.75, -hd + 0.6)
    fire_ring(p, 0.0, -1.0, 0.4)
    low_table(p, 0.0, 0.4, 1.1, 0.5)
    for (cx_, cz_) in ((-0.95, 0.45), (0.95, 0.45), (-0.9, -1.0), (0.9, -1.0)):
        cushion(p, cx_, cz_)
    jar(p, hw - 0.75, hd - 0.7, h=0.8, r=0.26)
    jar(p, hw - 1.35, hd - 0.6, h=0.6, r=0.22)
    # the beetle picket line and its trough, to the right of the tent
    tether_line(p, (hw + 2.4, hd - 0.4), (hw + 2.4, -hd + 0.4), y=0.0, n_posts=3)
    trough(p, hw + 3.4, 0.0, 1.8, ry=PI / 2, y=0.0)
    p.sacks(hw + 3.4, -2.2, 2, y=0.012)                # (the kernel's sacks sink 5 mm under their y)
    return p


def an_healer():
    key = "an_healer_tent"
    p, T = ash_tent(key, "Healer's tent (bonesetter and herbalist)", "healer", w=7.0, d=7.0, floor="floor")
    hw, hd, ye, h = T["hw"], T["hd"], T["ye"], T["h"]
    p.io = io_for(AN, "healer", ["herbs", "linen", "spirits", "splints"], ["care", "simples"], "cot",
                  ["waiting bench", "bonesetting cot and splint rack", "herb bundles", "simples shelves", "mortar table",
                   "recovery cots"])
    p.bench(-hw + 0.55, hd - 1.2, 1.4, ry=PI / 2)
    p.bed(-hw + 0.75, -0.6, ry=0.0)
    splint_rack(p, -1.7, -hd + 0.6)
    p.shelves(0.4, -hd + 0.4, 1.5, 0.35, 1.5, goods="jars", n=4)
    yb = 2.45                                          # under the ridge, clear of the slopes
    with p.fitting("herb line"):
        polyline(p, "rope", [(-1.0, yb, -hd + 0.9), (1.0, yb, -hd + 0.9)], 0.01, n=3)
        herb_bundles(p, (-1.0, yb, -hd + 0.9), (1.0, yb, -hd + 0.9), 7)
    mortar_table(p, hw - 0.85, -1.6, ry=PI / 2)
    p.chest(hw - 0.7, -hd + 0.55)
    p.bed(hw - 0.75, 0.5, ry=0.0)
    jar(p, hw - 0.7, hd - 0.75, h=0.7, r=0.22)
    return p


def an_dairy():
    key = "an_dairy_tent"
    p, T = ash_tent(key, "Milking pen and cheese tent", "dairy", w=7.0, d=7.0)
    hw, hd = T["hw"], T["hd"]
    p.io = io_for(AN, "dairy", ["milk (millipedes, runners)", "salt", "firewood"], ["butter", "curd", "dried curd", "cheese"],
                  "churn", ["milking pen outside", "pails in", "churns", "curd cauldron", "curd press", "drying boards",
                            "cheese rack"])
    x0, x1 = -hw - 5.2, -hw - 1.9
    p.pen(x0, -2.2, x1, 2.2, h=1.1, y=0.0, gate_side="front")
    stool(p, x0 + 1.2, 0.3, y=0.0)
    pail(p, x0 + 1.6, 0.35, y=0.0)
    trough(p, x0 + 1.6, -1.6, 1.6, y=0.0)
    for k in range(2):
        pail(p, -hw + 0.6 + 0.42 * k, hd - 0.85)
    p.churn(-hw + 0.7, 0.8)
    p.churn(-hw + 0.7, 0.1)
    cauldron(p, -1.5, -hd + 1.25, 0.34)
    press(p, 1.1, -hd + 0.7)
    curd_boards(p, hw - 0.8, -0.9, 1.3, ry=PI / 2)
    p.cheese_rack(hw - 0.75, 1.4, 1.3, ry=-PI / 2)
    p.sacks(hw - 1.3, hd - 0.6, 2)
    return p


def an_warband():
    key = "an_warband_tent"
    p, T = ash_tent(key, "War band's tent (arms and the war-beetle riders' quarters)", "warband", w=8.0, d=10.0, h=3.8,
                    floor="floor", mid_mast=True)
    hw, hd = T["hw"], T["hd"]
    p.venue = "barracks"
    p.types = ["barracks", "warband_tent"]
    p.io = io_for(AN, "warband", ["food", "arms", "saddlery"], ["escort", "watch"], "armoury_rack",
                  ["arms racks", "war-beetle saddle racks", "chitin armour stands", "riders' bedrolls and chests",
                   "the captain's place"])
    beetle_skull(p, 0.0, 2.95, hd + 0.18)
    banner_pole(p, -2.3, hd + 1.4)
    for s in (-1, 1):
        # arms at the front: the racks' javelins lean inward, away from the low eaves
        weapon_rack(p, s * (hw - 0.95), hd - 1.6, 1.8, ry=-s * PI / 2, h=1.5)
        saddle_rack(p, s * (hw - 1.0), hd - 3.4, ry=PI / 2, war=True)
        armour_stand(p, s * (hw - 2.0), hd - 1.0, ry=-s * PI / 2)
        # the riders' quarters: bedrolls side by side, heads to the wall, chests between every other pair
        for k in range(5):
            z = 0.55 - k * 1.05
            bedroll(p, s * (hw - 1.15), z, ry=-s * PI / 2, L=1.95)
        for k in range(2):
            p.chest(s * (hw - 2.6), 0.0 - k * 2.1, ry=PI / 2)
    p.rug(0.0, -hd + 1.6, 2.4, 1.6)
    low_table(p, 0.0, -hd + 1.6, 1.2, 0.55, bowls=2)
    p.chest(-0.9, -hd + 0.55)
    p.chest(0.9, -hd + 0.55)
    for (cx_, cz_) in ((-0.9, -hd + 2.3), (0.9, -hd + 2.3)):
        cushion(p, cx_, cz_)
    return p


def build():
    return [sy_butcher(), sy_brew(), sy_guest(), sy_healer(), sy_dairy(), sy_mess(), sy_quarry(),
            an_butcher(), an_weaver(), an_brew(), an_guest(), an_healer(), an_dairy(), an_warband()]


def check(ps, meta_path=None):
    for p in ps:
        assert any(q.get("kind") == "door" for q in p.portals), f"{p.key}: no door"
        assert p.io and p.io.get("tradesTable"), f"{p.key}: io without its *_TRADES row"
    if meta_path:
        import json
        m = json.loads(Path(meta_path).read_text(encoding="utf-8"))
        for k, v in m["prototypes"].items():
            assert v["tris"] <= 40000, f"{k}: {v['tris']} tris"
            assert not v.get("laneDropped"), f"{k}: fittings dropped {v.get('laneDropped')}"
        print(f"  {len(m['prototypes'])} prototypes, {m['totalTris']} tris, {m['bytes'] / 1e6:.1f} MB")


if __name__ == "__main__":
    ps = build()
    check(ps)
    if "--dry" in sys.argv:
        bad = sorted({f"{sp.name}:{sp.lib_id}" for p in ps for sp in p.mats.values() if not K.lib_ok(sp.lib_id)})
        print("unusable library folders:", bad)
        for p in ps:
            c = p.compile()
            m = c["meta"]
            print(f"  {p.key}: {m['w']}x{m['d']}x{m['h']} m, {sum(len(x['idx']) // 3 for x in c['prims'])} tris, "
                  f"{len([q for q in p.portals if q['kind'] == 'door'])} doors, {len(p.rooms)} rooms, "
                  f"moved {m.get('laneMoved', [])} dropped {m.get('laneDropped', [])}")
        sys.exit(0)
    glb, meta = K.write_pack(PACK, ps, title="Trades: nomad tents (Scyvoi gers and quarry, Ash Nomads ridge tents)",
                             culture="mixed")
    check(ps, meta)
    print(f"{PACK} OK")
