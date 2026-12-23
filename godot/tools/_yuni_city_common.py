#!/usr/bin/env python3
"""
godot/tools/_yuni_city_common.py -- shared kit for the Yuni city rebuild's native building packs
(openworld/PLAN-YUNI-CITY.md, the owner's ask of 2026-12-23: "build the assets").

Every pack builder (`build_yuni_vault.py`, `build_yuni_campus.py`, `build_yuni_rangers_works.py`,
`build_yuni_flamboyant.py`, `build_yuni_archies.py`) makes Pieces through `cp()` here, so the city's extra material
roles (Ancient concrete and white metal, blast doors, brass, trencadis colour sets...) are the same specs under the same
names ("yuni.<role>") in every pack and share one texture family in godot/data/buildings/tex.

The Yuni banco helpers (walls, partitions, the battered block and its dress, jars, lanterns) are the trades pack's
(`build_native_trades_yuni_yeti.py`), imported, not copied.

Frame: metres, y up, y = 0 the ground, the main front faces +Z (the kernel's rules, `_native_building_kit.py`).
"""
from __future__ import annotations

import math
import sys
from pathlib import Path
from typing import Dict, List, Optional, Sequence, Tuple

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _native_building_kit import Opening, Piece, rot_x, rot_y, rot_z  # noqa: E402,F401
from _trailside_pbr import PBRMatSpec  # noqa: E402
import build_native_trades_yuni_yeti as YY  # noqa: E402
from build_native_trades_yuni_yeti import (  # noqa: E402,F401
    walls, part_x, part_z, yu_block, yu_dress, lantern, jars, jar, frustum, cone_pinnacle, palm_shade, loc, mound,
)

PI = math.pi
PLAN = "openworld/PLAN-YUNI-CITY.md"

# role -> (library set, tint, tile metres, metallic, keep)
CITY_MATS: Dict[str, Tuple[str, Tuple[float, float, float], float, float, float]] = {
    # the Ancients' fabric
    "concrete": ("concrete.ancient", (0.80, 0.80, 0.78), 3.0, 0.0, 0.7),
    "concrete_b": ("concrete.ancient.b", (0.72, 0.72, 0.70), 3.0, 0.0, 0.7),
    "lining": ("concrete.lining.segment.bolted", (0.70, 0.70, 0.68), 2.4, 0.0, 0.75),
    "spalled": ("concrete.lining.spalled", (0.66, 0.65, 0.62), 2.4, 0.0, 0.75),
    "slab": ("concrete.slab", (0.70, 0.69, 0.66), 2.4, 0.0, 0.7),
    "awhite": ("metal.ancient.white", (0.88, 0.89, 0.86), 1.6, 0.25, 0.7),
    "ametal": ("metal.ancient", (0.62, 0.64, 0.64), 1.6, 0.5, 0.6),
    "blast": ("metal.door.blast", (0.60, 0.61, 0.60), 3.0, 0.55, 0.7),
    "deck": ("metal.deck.hangar", (0.48, 0.48, 0.47), 2.0, 0.5, 0.7),
    "painted": ("metal.painted.chipped", (0.52, 0.55, 0.52), 1.4, 0.2, 0.4),
    "steel": ("metal.steel.brushed", (0.56, 0.57, 0.58), 1.0, 0.85, 0.35),
    "dsteel": ("metal.titanium", (0.24, 0.25, 0.27), 1.0, 0.8, 0.55),
    "rust": ("metal.rust.plate", (0.46, 0.30, 0.20), 1.2, 0.45, 0.75),
    "iron": ("metal.iron", (0.20, 0.20, 0.21), 0.8, 0.75, 0.6),
    "brass": ("metal.brass.burnished", (0.80, 0.62, 0.32), 0.8, 0.9, 0.3),
    "copper": ("metal.copper.weathered.streaked", (0.66, 0.42, 0.28), 0.8, 0.85, 0.6),
    "corrugated": ("metal.corrugated.rusty", (0.56, 0.44, 0.34), 1.6, 0.4, 0.7),
    "enamel": ("metal.enamel.scoured", (0.86, 0.86, 0.82), 1.2, 0.1, 0.6),
    "tin": ("metal.tin.patchwork", (0.70, 0.70, 0.70), 1.2, 0.6, 0.7),
    "grate": ("metal.stylized.grate.mesh", (0.40, 0.40, 0.40), 1.0, 0.7, 0.7),
    "gilt": ("metal.gilt.leaf", (0.92, 0.74, 0.34), 0.8, 0.9, 0.5),
    "hazard": ("cyber.stripe.hazard", (1.0, 1.0, 1.0), 0.8, 0.05, 1.0),
    "cable": ("cyber.cable.bundle", (0.14, 0.14, 0.15), 0.4, 0.05, 0.85),
    "ceramicw": ("cyber.ceramic.surgical", (0.88, 0.88, 0.85), 1.0, 0.0, 0.75),
    "rubber": ("rubber.tyre", (0.08, 0.08, 0.085), 0.6, 0.0, 0.4),
    "plastic": ("plastic.moulded", (0.14, 0.15, 0.16), 0.6, 0.0, 0.4),
    # the Yuni rebuild: stone, render, tile, wood, cloth
    "ashlar": ("stone.sandstone.ashlar", (0.86, 0.76, 0.62), 2.4, 0.0, 0.75),
    "cut": ("stone.cut", (0.88, 0.84, 0.76), 2.0, 0.0, 0.7),
    "marble": ("stone.marble.ashlar", (0.92, 0.90, 0.86), 2.0, 0.0, 0.7),
    "render": ("stone.rendered", (0.92, 0.86, 0.74), 2.4, 0.0, 0.6),
    "ochre": ("plaster.ochre", (0.92, 0.70, 0.40), 2.4, 0.0, 0.6),
    "redwash": ("plaster.limewash.red", (0.80, 0.42, 0.30), 2.4, 0.0, 0.6),
    "limewhite": ("plaster.white_stucco_02", (0.96, 0.94, 0.90), 2.0, 0.0, 0.55),
    "mudbrick": ("brick.mud.coursed", (0.78, 0.60, 0.42), 2.0, 0.0, 0.7),
    "rock": ("rock.sandstone", (0.74, 0.62, 0.50), 4.0, 0.0, 0.8),
    "basalt": ("rock.basalt.vesicular", (0.40, 0.40, 0.42), 3.0, 0.0, 0.8),
    "cobble": ("paving.cobblestone_01", (0.74, 0.70, 0.64), 2.4, 0.0, 0.75),
    "flag": ("paving.flagstone", (0.70, 0.66, 0.60), 2.4, 0.0, 0.75),
    "mosaicfloor": ("paving.old_mosaic_floor", (0.90, 0.86, 0.80), 2.0, 0.0, 0.75),
    "terrazzo": ("paving.marble_mosaic_tiles", (0.90, 0.88, 0.84), 1.6, 0.0, 0.7),
    "glaze": ("ceramic.glaze", (0.90, 0.88, 0.84), 1.0, 0.0, 0.6),
    "hextile": ("tile.hex.ceramic", (0.86, 0.84, 0.80), 1.0, 0.0, 0.6),
    "terracotta": ("ceramic.terracotta", (0.86, 0.56, 0.40), 1.2, 0.0, 0.7),
    "oak": ("wood.timber", (0.56, 0.42, 0.28), 1.6, 0.0, 0.65),
    "boards": ("wood.old_wooden_floor_02", (0.62, 0.48, 0.34), 2.0, 0.0, 0.7),
    "mahogany": ("wood.mahogany", (0.46, 0.24, 0.16), 1.2, 0.0, 0.6),
    "paintwood": ("wood.painted", (0.60, 0.64, 0.58), 1.4, 0.0, 0.6),
    "cask": ("wood.oak.coopered", (0.54, 0.38, 0.24), 0.8, 0.0, 0.7),
    "baize": ("cloth.felt", (0.12, 0.40, 0.20), 0.8, 0.0, 0.5),
    "canvas": ("cloth.canvas", (0.78, 0.70, 0.54), 1.2, 0.0, 0.5),
    "oilskin": ("cloth.canvas.oiled", (0.62, 0.42, 0.20), 1.2, 0.0, 0.6),
    "stripe": ("cloth.canvas.striped", (1.0, 1.0, 1.0), 1.4, 0.0, 0.8),
    "burlap": ("cloth.weave.burlap", (0.62, 0.52, 0.38), 0.8, 0.0, 0.7),
    "leather": ("leather.polished", (0.36, 0.20, 0.12), 0.6, 0.0, 0.5),
    "bone": ("organic.bone", (0.86, 0.80, 0.66), 0.6, 0.0, 0.5),
    "rope": ("fibre.rope.twist", (0.66, 0.56, 0.40), 0.3, 0.0, 0.75),
    "fur": ("hide.fur.brown", (0.50, 0.40, 0.30), 0.6, 0.0, 0.6),
    "dirt": ("ground.dirt", (0.52, 0.44, 0.34), 3.0, 0.0, 0.8),
    "gravel": ("ground.gravel042", (0.66, 0.62, 0.56), 2.4, 0.0, 0.8),
    # the trencadis: one broken-tile set, tinted per colour set (the Flamboyant set's five)
    "tren": ("mosaic.trencadis", (1.0, 1.0, 1.0), 1.0, 0.0, 0.9),
}

# The Flamboyant set's colour sets (PLAN-YUNI-CITY.md section 10): role -> tint for tile, glass (here a glazed tile
# standing in for coloured glass: the native kernel draws no glass), iron paint, accent.
COLOUR_SETS: Dict[str, Dict[str, Tuple[float, float, float]]] = {
    # each set follows one of Gaudi's own houses: a quiet wall, one strong glaze, a pale partner and a small accent
    # sea: Casa Batllo (sand-grey render, cobalt and teal scales, ochre)
    "sea": {"tile": (0.14, 0.34, 0.68), "tile2": (0.16, 0.50, 0.48), "glass": (0.10, 0.46, 0.56), "iron": (0.10, 0.14, 0.14),
            "accent": (0.84, 0.62, 0.30), "wall": (0.84, 0.81, 0.74)},
    # fire: Park Guell (ochre stone, terracotta and cream broken tile, a little cobalt)
    "fire": {"tile": (0.80, 0.40, 0.18), "tile2": (0.94, 0.90, 0.80), "glass": (0.86, 0.56, 0.18), "iron": (0.14, 0.10, 0.08),
             "accent": (0.16, 0.30, 0.64), "wall": (0.90, 0.78, 0.56)},
    # orchard: Casa Vicens (terracotta brick, emerald and cream tile, marigold)
    "orchard": {"tile": (0.12, 0.44, 0.28), "tile2": (0.94, 0.90, 0.78), "glass": (0.16, 0.42, 0.30), "iron": (0.10, 0.16, 0.12),
                "accent": (0.86, 0.64, 0.20), "wall": (0.72, 0.42, 0.28)},
    # night: Palau Guell (blue-grey stone, cobalt and white, gold)
    "night": {"tile": (0.12, 0.20, 0.56), "tile2": (0.92, 0.92, 0.90), "glass": (0.20, 0.22, 0.60), "iron": (0.08, 0.08, 0.10),
              "accent": (0.82, 0.64, 0.26), "wall": (0.68, 0.70, 0.74)},
    # sugar: El Capricho (rose brick, sunflower yellow and leaf green tile, cream)
    "sugar": {"tile": (0.92, 0.72, 0.18), "tile2": (0.24, 0.50, 0.30), "glass": (0.86, 0.66, 0.20), "iron": (0.12, 0.16, 0.12),
              "accent": (0.96, 0.92, 0.82), "wall": (0.86, 0.62, 0.50)},
}
# how much of the library albedo each colour role keeps (the rest is the set's tint): low, so the sets read as colour
COLOUR_KEEP = {"tile": 0.3, "glassy": 0.25, "iron": 0.45, "accent": 0.3, "wall": 0.35}


def _spec(role: str, lib: str, tint, tile: float, met: float, keep: float) -> PBRMatSpec:
    return PBRMatSpec(name=f"yuni.{role}", lib_id=lib, tint=tint, keep=keep, rough_bias=0.0, metallic=met, tile_m=tile,
                      out_res=512)


def yst(**over):
    d = dict(YY.YS)
    d.update(over)
    return K.style("yuni", **d)


def cp(key: str, venue: str, name: str, family: str, types: Sequence[str], wealth: float, src: str,
       io: Optional[dict] = None, roles: Sequence[str] = (), colour: Optional[str] = None, st=None) -> Piece:
    """A Yuni city piece: the yuni style and culture materials, plus the CITY_MATS roles it names (`roles`; '*' = all),
    plus a Flamboyant colour set's tile roles (tile, tile2, glassy, ironp, accent, fwall) when `colour` is given."""
    p = Piece(key, st or yst(), venue, f"{PLAN}; {src}", name=name, family=family, types=list(types), wealth=wealth)
    want = list(CITY_MATS) if "*" in roles else list(roles)
    for r in want:
        lib, tint, tile, met, keep = CITY_MATS[r]
        p.add_mat(r, _spec(r, lib, tint, tile, met, keep))
    if colour:
        add_colour_set(p, colour)
    YY.dress_mats(p)
    p.meta["planKey"] = key
    if io is not None:
        p.io = io
    return p


def add_colour_set(p: Piece, colour: str) -> None:
    cs = COLOUR_SETS[colour]
    lib, _t, tile, met, _keep = CITY_MATS["tren"]
    k = COLOUR_KEEP
    p.add_mat("tile", _spec(f"tren_{colour}", lib, cs["tile"], tile, met, k["tile"]))
    p.add_mat("tile2", _spec(f"tren2_{colour}", lib, cs["tile2"], tile, met, k["tile"]))
    p.add_mat("glassy", _spec(f"glazed_{colour}", "ceramic.glaze", cs["glass"], 0.8, 0.0, k["glassy"]))
    p.add_mat("ironp", _spec(f"iron_{colour}", "metal.iron", cs["iron"], 0.8, 0.6, k["iron"]))
    p.add_mat("accent", _spec(f"accent_{colour}", "ceramic.glaze", cs["accent"], 1.0, 0.0, k["accent"]))
    p.add_mat("fwall", _spec(f"render_{colour}", "stone.rendered", cs["wall"], 2.4, 0.0, k["wall"]))


def io_rec(trade: str, inputs, outputs, station: str, **extra) -> dict:
    """An io record for a works or workshop (the city's own trades; no census row needed)."""
    io = {"ruling": PLAN, "trade": trade, "inputs": list(inputs), "outputs": list(outputs), "station": station}
    io.update(extra)
    return io


# ----------------------------------------------------------------------------------------------------------------------
# relief lettering (no Label3D, no English text in a scene: letters are raised strokes, Yuni's stencil capitals)
# ----------------------------------------------------------------------------------------------------------------------
_GL = {
    "A": "0,6 0,2 2,0 4,2 4,6|0,3.6 4,3.6", "B": "0,0 0,6 3,6 4,5 4,4 3,3 0,3|0,0 3,0 4,1 4,2 3,3",
    "C": "4,0 0,0 0,6 4,6", "D": "0,0 0,6 3,6 4,4.5 4,1.5 3,0 0,0", "E": "4,0 0,0 0,6 4,6|0,3 3,3", "F": "4,0 0,0 0,6|0,3 3,3",
    "G": "4,0 0,0 0,6 4,6 4,3.4 2,3.4", "H": "0,0 0,6|4,0 4,6|0,3 4,3", "I": "1,0 3,0|2,0 2,6|1,6 3,6", "K": "0,0 0,6|4,0 0,3.6|1.3,2.8 4,6",
    "L": "0,0 0,6 4,6", "M": "0,6 0,0 2,3 4,0 4,6", "N": "0,6 0,0 4,6 4,0", "O": "0,0 4,0 4,6 0,6 0,0", "P": "0,6 0,0 4,0 4,3 0,3",
    "R": "0,6 0,0 4,0 4,3 0,3|2,3 4,6", "S": "4,0 0,0 0,3 4,3 4,6 0,6", "T": "0,0 4,0|2,0 2,6", "U": "0,0 0,6 4,6 4,0",
    "V": "0,0 2,6 4,0", "W": "0,0 1,6 2,3 3,6 4,0", "Y": "0,0 2,3 4,0|2,3 2,6", "&": "4,6 0,1.5 1,0 2,0 3,1.5 0,4.5 1,6 3,6 4,4.5",
    ".": "1.6,5.4 2.4,5.4 2.4,6 1.6,6 1.6,5.4", "0": "0,0 4,0 4,6 0,6 0,0|4,0 0,6", "1": "1,1 2,0 2,6|1,6 3,6",
    "2": "0,0 4,0 4,3 0,3 0,6 4,6", "3": "0,0 4,0 4,6 0,6|1,3 4,3", "4": "0,0 0,3 4,3|4,0 4,6", "5": "4,0 0,0 0,3 4,3 4,6 0,6",
    "6": "4,0 0,0 0,6 4,6 4,3 0,3", "7": "0,0 4,0 1.5,6", "8": "0,0 4,0 4,6 0,6 0,0|0,3 4,3", "9": "4,3 0,3 0,0 4,0 4,6 0,6",
    "-": "0.6,3 3.4,3",
}


def relief_text(p: Piece, role: str, text: str, origin: Tuple[float, float, float], ch: float = 0.4, depth: float = 0.03,
                stroke: float = 0.12, face: str = "+z") -> float:
    """Raised stencil capitals on a wall plane; origin = the text's left end at the baseline-centre height, on the
    face plane. face '+z' reads along +x; '-z' along -x; '+x' along -z; '-x' along +z. Returns the text's width."""
    u = ch / 6.0
    adv = 5.0 * u
    sw = stroke * ch
    ux, uz = {"+z": (1, 0), "-z": (-1, 0), "+x": (0, -1), "-x": (0, 1)}[face]
    nx, nz = {"+z": (0, 1), "-z": (0, -1), "+x": (1, 0), "-x": (-1, 0)}[face]
    ox, oy, oz = origin
    x = 0.0
    for c in text.upper():
        g = _GL.get(c)
        if g:
            for line in g.split("|"):
                pts = [tuple(float(v) for v in q.split(",")) for q in line.split()]
                for (ax, ay), (bx, by) in zip(pts, pts[1:]):
                    mx, my = (ax + bx) / 2 * u + x, (ay + by) / 2 * u
                    L = math.hypot((bx - ax) * u, (by - ay) * u) + sw
                    ang = math.atan2(-(by - ay), bx - ax)
                    cx = ox + ux * mx + nx * depth / 2
                    cz = oz + uz * mx + nz * depth / 2
                    cy = oy + ch / 2 - my
                    yaw = math.atan2(-uz, ux) if face in ("+z", "-z") else math.atan2(-uz, ux)
                    R = rot_y(yaw) @ rot_z(ang)
                    p.box(role, (cx, cy, cz), (L, sw, depth), rot=R, collide=False)
        x += adv
    return x - u


# ----------------------------------------------------------------------------------------------------------------------
# shells and big pieces
# ----------------------------------------------------------------------------------------------------------------------
def chamber(p: Piece, x0, z0, x1, z1, h, sides=None, wall="lining", floor="slab", roof="concrete", t=0.6, skip=(),
            y0=None, probe=True):
    """An underground room: a floor slab, thick lined walls on the OUTER rectangle and a flat ceiling slab (no parapet).
    Returns the inner faces (ix0, iz0, ix1, iz1) and the ceiling height."""
    if y0 is None:
        p.ground_slab(x0, z0, x1, z1, h=0.3, role=floor)
        y0 = p.y0
    ix0, iz0, ix1, iz1 = walls(p, x0, z0, x1, z1, h, sides=sides, skip=skip, t=t, probe=probe, role=wall)
    p.roof_flat(x0, z0, x1, z1, y0 + h, t=0.4, parapet=0)
    return ix0, iz0, ix1, iz1, y0 + h


def disc_z(p: Piece, role: str, c: Tuple[float, float, float], r: float, t: float, n: int = 32, r_back=None, collide=True):
    """A disc (or frustum) facing +z, centred at c, thickness t (from c.z back to c.z - t)."""
    x, y, z = c
    p.mb.add_cylinder(role, r if r_back is None else r_back, r, t, n_seg=n, center=(x, y, z - t / 2), rot=rot_x(PI / 2))
    if collide:
        p._collide_box((x, y, z - t / 2), (2 * r * 0.9, 2 * r * 0.9, t), None)


def ring_z(p: Piece, role: str, c, r_out: float, r_in: float, t: float, n: int = 32):
    """An annulus facing +z (a door frame ring) of n box segments."""
    x, y, z = c
    rm, w = (r_out + r_in) / 2, r_out - r_in
    seg = 2 * PI * rm / n * 1.04
    for k in range(n):
        a = (k + 0.5) / n * 2 * PI
        p.box(role, (x + rm * math.cos(a), y + rm * math.sin(a), z - t / 2), (seg, w, t), rot=rot_z(a + PI / 2),
              collide=False)


def round_vault_door(p: Piece, c, r: float, sealed=True, glyphs=True, role="blast", frame="awhite"):
    """A round Ancient vault door facing +z: frame ring, the leaf with radial ribs and a hub, glyph studs."""
    x, y, z = c
    ring_z(p, frame, (x, y, z + 0.25), r + 0.9, r, 0.9, n=40)
    disc_z(p, role, (x, y, z), r, 0.6, n=40)
    for k in range(12):
        a = k / 12 * 2 * PI
        p.box("ametal", (x + 0.55 * r * math.cos(a), y + 0.55 * r * math.sin(a), z + 0.08), (0.8 * r, 0.16, 0.16),
              rot=rot_z(a), collide=False)
    disc_z(p, "awhite", (x, y, z + 0.3), r * 0.22, 0.3, n=24)
    disc_z(p, "brass" if not sealed else "ametal", (x, y, z + 0.42), r * 0.1, 0.12, n=16, collide=False)
    if glyphs:
        for k in range(24):
            a = (k + 0.5) / 24 * 2 * PI
            p.box("dsteel", (x + (r + 0.45) * math.cos(a), y + (r + 0.45) * math.sin(a), z + 0.32),
                  (0.14, 0.32 if k % 3 else 0.5, 0.06), rot=rot_z(a), collide=False)


def pipe_run(p: Piece, role: str, pts: Sequence[Tuple[float, float, float]], r: float, flanges: bool = True):
    for a, b in zip(pts, pts[1:]):
        p.tube(role, a, b, r, n=10)
    if flanges:
        for q in pts[1:-1]:
            p.sphere(role, q, r * 1.25, n=8)


def stencil_band(p: Piece, x0, x1, y, z, h=0.3):
    """A hazard band along +x at height y on a +z face."""
    p.box("hazard", ((x0 + x1) / 2, y, z + 0.01), (x1 - x0, h, 0.02), collide=False)


def sconce(p: Piece, x, y, z, face="+z", kind="electric"):
    """A wall light: an Ancient strip lamp (kind 'electric') or a Yuni brass bracket lamp; adds its fixture."""
    nx, nz = {"+z": (0, 1), "-z": (0, -1), "+x": (1, 0), "-x": (-1, 0)}[face]
    with p.fitting("sconce"):
        if kind == "electric":
            p.box("awhite", (x + nx * 0.06, y, z + nz * 0.06), (0.6 if nz else 0.12, 0.14, 0.12 if nz else 0.6), collide=False)
            p.box("ceramicw", (x + nx * 0.12, y - 0.04, z + nz * 0.12), (0.5 if nz else 0.04, 0.05, 0.04 if nz else 0.5),
                  collide=False)
        else:
            p.tube("brass", (x, y - 0.1, z), (x + nx * 0.3, y - 0.1, z + nz * 0.3), 0.02)
            p.lathe("brass", [(0, 0), (0.09, 0.0), (0.11, 0.12), (0.06, 0.2), (0.0, 0.24)], x + nx * 0.32, y - 0.12,
                    z + nz * 0.32, n=10)
    p.fixture((x + nx * 0.25, y - 0.1, z + nz * 0.25), kind="sconce", rng=6.0, amp=0.8)
