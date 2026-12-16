#!/usr/bin/env python3
"""
godot/tools/build_native_trades_yuni_yeti.py -- the `trades-yuni-yeti` native building pack: the everyday trade and civic
buildings the Yuni and Yeti kits still lack (Godot-native, 1K PBR, enterable, a working interior in process order).

Pieces (key, culture, venue; plan key): KIT-RIDE-ALONG-BUILDINGS.md s3.3 (yuni, YU_TRADES gaps) and s4 Wave 2 no. 6
(kits/yeti, YT_TRADES gaps). civic_customs_gate (built elsewhere as yu_customs_gate), trade_date_press (industry-transport
pack) and yt_prohibition_gate (built elsewhere) are not in this pack.
  yu_prayer_hall        yuni  temple          civic_prayer_hall: hypostyle Sahel-organic prayer hall; banco piers under
      palm joists, qibla wall with the mihrab tower and its niche, minbar, prayer mats, three front doors and two side doors,
      ablution basins outside, buttress pinnacles and toron rows
  yu_wayside_shrine     yuni  shrine          civic_wayside_shrine: round banco shrine under a trencadis egg dome; altar,
      offering pots, water jar; a palm shade and bench for wayfarers
  yu_funerary_court     yuni  funerary_court  civic_funerary_court: mortuary chapel (bier) behind a walled court; the
      washing slab with its jars under a palm shade, grave mounds with pot markers, shroud rack
  yu_power_substation   yuni  power_house     civic_power_substation: the Vault geothermal transformer hall: cable trench
      in from the Vault -> three oil transformers -> overhead copper busbars -> the switchboard -> wall bushings -> the
      outdoor line gantry; the engineer's office
  yu_barracks           yuni  barracks        civic_barracks: the wall garrison's dormitory, armoury rack, mess and hearth;
      war drum and sentry shade
  yu_bakery             yuni  workshop        trade_bakery: flour door -> sacks and bin -> kneading trough -> proving shelves
      -> two beehive ovens (flues through the roof) -> cooling table -> the shop counter at the sale hatch
  yu_butcher            yuni  workshop        trade_butcher: livestock gate -> pen -> gambrel and drain slab -> hooks ->
      blocks -> salting trough -> counter at the shuttered window; shop in front of the walled slaughter yard
  yu_tannery            yuni  workshop        trade_tannery: soaking pits -> lime pits -> fleshing beams (beam house) ->
      tan (acacia pod) pits -> drying racks -> the leather stack and the yard gate
  yu_warehouse          yuni  warehouse       trade_warehouse: cart gate -> weigh gantry -> bays (sacks, granary jars,
      crates) -> loft; tally desk
  yu_mill               yuni  workshop        trade_mill: flume -> waterwheel -> hopper and millstones -> meal sacks
  yu_dairy              yuni  workshop        trade_dairy: milking pen and byre shade -> churn room (goatskin churn on its
      tripod, churns, cooling trough) -> cheese room
  yu_orchard            yuni  workshop        trade_orchard: grove crates -> sorting table -> date drying trays under the
      palm pergola / olive crushing basin -> press -> oil jars (the packing shed and the press room)
  yu_mine_head          yuni  workshop        trade_mine_head: headframe and shaft -> ore bin -> sorting table -> baskets;
      winding house
  yu_quarry             yuni  workshop        trade_quarry: stepped face -> derrick -> banker shade (voussoirs for the
      viaducts) -> sledge on rollers; tool shed
  yt_trading_dome       yeti  shop            yt_trading_dome: a catenary pycrete dome on the covered street: cold-porch
      entry, the trade counter, the loot platform (celadon, bronze, lacquer chests, furs, goldroot), the mass heater
  yt_ice_fishing_shelter yeti workshop        yt_ice_fishing_shelter: a small snow-block dome on the lake ice: entry
      passage, fishing holes, jigging stools, nets; the fish rack and windbreak outside
  yt_winter_market_stall yeti market_stall    yt_winter_market_stall: a larch-and-hide stall on the covered street: furs,
      antler hooks, soapstone lamps, a brazier
  yt_roofed_mine        yeti  workshop        yt_roofed_mine: a half-buried slab barrel vault over the shaft collar
      (windlass, ore sledges, ore heap) with the lamp room behind

Run:  python godot/tools/build_native_trades_yuni_yeti.py          (writes godot/data/buildings/trades-yuni-yeti.glb +
                                                                    .glb.json and merges the kits-manifest.json entry)
      python godot/tools/build_native_trades_yuni_yeti.py --dry    (compile only: sizes, tris, doors, lane moves)
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _native_building_kit import Opening, Piece, style, rot_y, rot_x, rot_z  # noqa: E402
from _trailside_pbr import PBRMatSpec  # noqa: E402

PI = math.pi
KRA = "KIT-RIDE-ALONG-BUILDINGS.md"
YU_SRC = f"{KRA} s3.3 (kits/yuni, YU_TRADES gaps; settlements/yuni/src/67-yu-trades.js); kits/yuni/src/56-mid.js forms"
YT_SRC = (f"{KRA} s4 Wave 2 no. 6 (kits/yeti, YT_TRADES gaps; kits/yeti/src/68-yt-trades.js); kits/yeti/src/40-yt-kit.js "
          "catenary shells and vaulted entries")
# the yeti trades table is not in the kernel's TRADES_TABLES yet: registered here (runtime only, the kernel is not edited)
K.TRADES_TABLES.setdefault("yeti", "kits/yeti/src/68-yt-trades.js")

# yuni: battered banco kept; the kernel's cornice/band boxes stand on the unbattered outer rectangle, so they are off
# and the builder draws its own (inset to the battered face)
YS = dict(cornice=False, ornament="")


def yst():
    return style("yuni", **YS)


# ----------------------------------------------------------------------------------------------------------------------
# materials: every piece of a culture gets the same extra roles (write_pack: one spec per material name). They are
# added when the Piece is made (a runtime wrap of K.culture_mats; the kernel file is not edited), so template pieces
# draw their world-metre UVs with these roles' tile sizes too.
# ----------------------------------------------------------------------------------------------------------------------
EXTRA_MATS = {
    "yuni": {
        "white": ("plaster.white_stucco_02", (0.95, 0.93, 0.88), 2.0),
        "mosaic": ("mosaic.trencadis", (1.0, 1.0, 1.0), 1.2),
        "thatch": ("leaf.palm.thatch", (0.80, 0.70, 0.50), 1.8),
        "mat": ("weave.matting.palm", (0.86, 0.76, 0.56), 1.2),
        "palm": ("bark.palm", (0.62, 0.52, 0.40), 1.6),
        "pot": ("ceramic.terracotta", (0.86, 0.58, 0.42), 1.0),
        "rock": ("rock.sandstone_cracks", (0.80, 0.66, 0.50), 3.0),
    },
    "yeti": {
        "wall": ("bark.larch", (0.70, 0.60, 0.50), 1.6),
        "larch": ("bark.larch", (0.66, 0.56, 0.46), 1.6),
        "roof": ("hide.panels.sewn", (0.80, 0.72, 0.60), 1.6),
        "cloth": ("hide.panels.sewn", (0.86, 0.80, 0.70), 1.4),
        "pycrete": ("ice.pycrete", (0.94, 0.95, 0.97), 2.4),
        "slab": ("stone.corbel.slab", (0.78, 0.78, 0.80), 2.0),
        "snow": ("ground.snow.drift", (0.97, 0.98, 1.0), 3.0),
        "hidein": ("hide.panels.sewn", (0.74, 0.62, 0.48), 1.6),
        "fur": ("fur.muskox", (0.70, 0.60, 0.50), 1.0),
        "soap": ("stone.soapstone", (0.72, 0.74, 0.70), 1.0),
        "frost": ("ice.lake.saltrim", (0.84, 0.90, 0.96), 2.0),
        "antler": ("bone.antler", (0.92, 0.88, 0.80), 0.8),
    },
}
_ORIG_CULTURE_MATS = K.culture_mats


def _culture_mats(culture: str):
    m = dict(_ORIG_CULTURE_MATS(culture))
    for role, (lib, tint, tile) in EXTRA_MATS.get(culture, {}).items():
        m[role] = PBRMatSpec(name=f"{culture}.{role}", lib_id=lib, tint=tint, keep=0.6, rough_bias=0.0, metallic=0.0,
                             tile_m=tile, out_res=512)
    return m


K.culture_mats = _culture_mats


def dress_mats(p: Piece) -> None:
    for role in EXTRA_MATS.get(p.culture, {}):
        assert role in p.mats, f"{p.key}: extra role {role} missing"


def io_for(culture: str, trade: str, inputs, outputs, station: str, **extra) -> dict:
    """io record from the culture's *_TRADES row (the census trade name the row uses)."""
    io = {"ruling": "tools/trades_census.json (44-trade Voth census)", "trade": trade, "inputs": list(inputs),
          "outputs": list(outputs), "station": station}
    row = K.trades_row(culture, trade)
    assert row, f"no {culture} trades row for {trade!r}"
    io["tradesTable"] = row["table"]
    io["tradesKeys"] = row["keys"]
    if row["note"]:
        io["tradesNote"] = row["note"]
    if row.get("gap"):
        io["tradesGap"] = row["gap"]
    io.update(extra)
    return io


def piece(key, culture, venue, plan, name, family, types, wealth, src, io) -> Piece:
    p = Piece(key, yst() if culture == "yuni" else style(culture), venue, src, name=name, family=family, types=types,
              wealth=wealth)
    p.meta["planKey"] = plan
    p.io = io
    dress_mats(p)
    return p


def from_template(fn, key, culture, plan, io, name, **kw) -> Piece:
    st = yst() if culture == "yuni" else style(culture)
    p = fn(key, culture, style=st, name=name, source=(YU_SRC if culture == "yuni" else YT_SRC) + f"; plan {plan}", **kw)
    p.meta["planKey"] = plan
    p.io = io
    dress_mats(p)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# helpers (builder-local; the kernel is not edited)
# ----------------------------------------------------------------------------------------------------------------------
def walls(p: Piece, ox0, oz0, ox1, oz1, h, sides=None, skip=(), y0=None, t=None, probe=True, batter=None, role="wall"):
    """rect_walls on the OUTER rectangle; returns the inner faces. Opening u per side from the rectangle centre:
    front u = x - cx, back u = cx - x, right u = cz - z, left u = z - cz."""
    t = p.style.wall_t if t is None else t
    p.rect_walls(ox0 + t / 2, oz0 + t / 2, ox1 - t / 2, oz1 - t / 2, h, t=t, sides=sides or {}, skip=skip, y0=y0,
                 probe=probe, batter=batter, role=role)
    return ox0 + t, oz0 + t, ox1 - t, oz1 - t


def part_x(p: Piece, z, xa, xb, h, doors=(), y0=None, t=0.2, role="wall_in"):
    """Partition along +x at z from xa to xb. doors: [(x, dict(Opening kwargs))]; its n (the `out` side) is +z."""
    mid = (xa + xb) / 2
    p.wall((xa, z), (xb, z), h, t=t, y0=y0, openings=[Opening(x - mid, **kw) for x, kw in doors], role=role, probe=False)


def part_z(p: Piece, x, za, zb, h, doors=(), y0=None, t=0.2, role="wall_in"):
    """Partition along +z at x from za to zb. doors: [(z, dict(Opening kwargs))]; its n (the `out` side) is -x."""
    mid = (za + zb) / 2
    p.wall((x, za), (x, zb), h, t=t, y0=y0, openings=[Opening(z - mid, **kw) for z, kw in doors], role=role, probe=False)


def loc(x, z, ry, lx, lz):
    c, s = math.cos(ry), math.sin(ry)
    return x + lx * c + lz * s, z - lx * s + lz * c


def frustum(p: Piece, role, cx, cz, y0, y1, hx0, hz0, hx1, hz1, collide=True):
    """A tapered square block (flat faces): half sizes hx0/hz0 at y0, hx1/hz1 at y1."""
    v = [(cx - hx0, y0, cz - hz0), (cx + hx0, y0, cz - hz0), (cx + hx0, y0, cz + hz0), (cx - hx0, y0, cz + hz0),
         (cx - hx1, y1, cz - hz1), (cx + hx1, y1, cz - hz1), (cx + hx1, y1, cz + hz1), (cx - hx1, y1, cz + hz1)]
    p.solid(role, v, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
    if collide:
        p._collide_box((cx, (y0 + y1) / 2, cz), (2 * max(hx0, hx1), y1 - y0, 2 * max(hz0, hz1)), None)


def cone_pinnacle(p: Piece, x, z, y, r=0.3, h=0.9, egg=True):
    """A Djenne pinnacle: a banco cone with an ostrich-egg (white pot) finial."""
    p.cyl("wall", x, y, z, r, h, r_top=0.05, n=8, collide=False)
    if egg:
        p.sphere("white", (x, y + h + 0.06, z), 0.09, scale=(1, 1.35, 1), n=8)


def yu_dress(p: Piece, ox0, oz0, ox1, oz1, top, parapet=None, toron=True, corners=True, band=True, base=0.0,
             toron_rows=1, pil=(), corner_r=0.5, skip_sides=()):
    """Yuni banco dress for a battered rectangular block (outer foot rectangle ox0..oz1, wall top `top`):
    toron (palm beam stubs) rows on the battered faces, round corner buttresses with cone pinnacles, the blue-wash band
    under the parapet (inset to the battered face), pilasters `pil` = [(side, along)] rising past the parapet."""
    st = p.style
    par = st.parapet_h if parapet is None else parapet
    bat = st.batter

    def face(y):     # inset of the battered outer face at height y
        return bat * max(0.0, y - base)
    if toron:
        for r in range(toron_rows):
            yb = top - 0.55 - r * 1.25
            if yb < base + 1.2:
                break
            ins = face(yb)
            nx = int((ox1 - ox0 - 1.4) / 1.0)
            for k in range(nx + 1):
                x = ox0 + 0.7 + k * (ox1 - ox0 - 1.4) / max(1, nx)
                for z, s, side in ((oz1, 1, "front"), (oz0, -1, "back")):
                    if side not in skip_sides:
                        p.box("timber", (x, yb, z - s * ins + s * 0.15), (0.12, 0.12, 0.6), collide=False)
            nz = int((oz1 - oz0 - 1.4) / 1.0)
            for k in range(nz + 1):
                z = oz0 + 0.7 + k * (oz1 - oz0 - 1.4) / max(1, nz)
                for x, s, side in ((ox1, 1, "right"), (ox0, -1, "left")):
                    if side not in skip_sides:
                        p.box("timber", (x - s * ins + s * 0.15, yb, z), (0.6, 0.12, 0.12), collide=False)
    if band:
        yb = top - 0.75
        ins = face(yb + 0.15)
        sides = [s for s in ("front", "back", "left", "right") if s not in skip_sides]
        p.band(ox0 + ins, oz0 + ins, ox1 - ins, oz1 - ins, yb, 0.3, proj=0.04, sides=sides)
    ytop = top + 0.25 + par
    if corners:
        for (x, z) in ((ox0, oz0), (ox1, oz0), (ox0, oz1), (ox1, oz1)):
            p.cyl("wall", x, 0.0, z, corner_r, ytop + 0.2, r_top=corner_r * 0.72, n=10)
            cone_pinnacle(p, x, z, ytop + 0.2, r=corner_r * 0.72, h=1.0)
    for side, a in pil:
        if side == "front":
            x, z = a, oz1 + 0.06
        elif side == "back":
            x, z = a, oz0 - 0.06
        elif side == "left":
            x, z = ox0 - 0.06, a
        else:
            x, z = ox1 + 0.06, a
        p.cyl("wall", x, 0.0, z, 0.34, ytop + 0.1, r_top=0.24, n=8)
        cone_pinnacle(p, x, z, ytop + 0.1, r=0.24, h=0.75)


def yu_block(p: Piece, ox0, oz0, ox1, oz1, h, sides, parapet=None, skip=(), probe=True, **dress):
    """A battered banco block with its flat roof (on the battered top face) and the yuni dress. Returns
    (ix0, iz0, ix1, iz1, top)."""
    ix0, iz0, ix1, iz1 = walls(p, ox0, oz0, ox1, oz1, h, sides=sides, skip=skip, probe=probe)
    top = p.y0 + h
    ins = p.style.batter * top
    p.roof_flat(ox0 + ins, oz0 + ins, ox1 - ins, oz1 - ins, top, parapet=parapet)
    yu_dress(p, ox0, oz0, ox1, oz1, top, parapet=parapet, **dress)
    return ix0, iz0, ix1, iz1, top


def palm_shade(p: Piece, x0, z0, x1, z1, h=2.6, posts=True, y=0.0):
    """A palm-frond shade (thatch on a grid of palm poles and cross-rods), flat. Fixed geometry (not a fitting: its
    roof spans door lanes overhead), so its posts are placed clear of the lanes by the caller."""
    if posts:
        for x in (x0 + 0.12, x1 - 0.12):
            for z in (z0 + 0.12, z1 - 0.12):
                p.cyl("palm", x, y, z, 0.09, h + 0.08, n=6)
    for k in range(int((x1 - x0) / 0.8) + 1):
        xx = x0 + k * (x1 - x0) / max(1, int((x1 - x0) / 0.8))
        p.tube("timber", (xx, y + h + 0.1, z0), (xx, y + h + 0.1, z1), 0.035, n=5)
    p.box("thatch", ((x0 + x1) / 2, y + h + 0.2, (z0 + z1) / 2), (x1 - x0 + 0.4, 0.1, z1 - z0 + 0.4), collide=False)


def jar(p: Piece, x, z, y=None, s=1.0, role="pot", lid=False):
    """A Yuni water/oil/grain jar (egg-shaped, short neck)."""
    y = p.y0 if y is None else y
    prof = [(0.0, 0.0), (0.16 * s, 0.0), (0.30 * s, 0.18 * s), (0.34 * s, 0.42 * s), (0.28 * s, 0.68 * s),
            (0.13 * s, 0.82 * s), (0.12 * s, 0.9 * s), (0.15 * s, 0.94 * s), (0.0, 0.94 * s)]
    p.lathe(role, prof, x, y, z, n=12)
    if lid:
        p.cyl("timber", x, y + 0.94 * s, z, 0.17 * s, 0.04, n=10, collide=False)
    p._collide_box((x, y + 0.45 * s, z), (0.6 * s, 0.9 * s, 0.6 * s), None)


def jars(p: Piece, x, z, n=3, y=None, s=0.9, along="x", lid=True, role="pot"):
    with p.fitting("jars"):
        for i in range(n):
            dx, dz = ((i * 0.66 * s, 0.0) if along == "x" else (0.0, i * 0.66 * s))
            jar(p, x + dx, z + dz, y=y, s=s * (1.0 if i % 2 == 0 else 0.86), lid=lid, role=role)


def yu_oven(p: Piece, x, z, r=1.0, ry=0.0, flue_to=None):
    """A Yuni beehive bread oven: banco base, egg dome, mouth facing local +z, the flue up through the roof."""
    y = p.y0
    R = rot_y(ry)

    def at(lx, ly, lz):
        q = R @ [lx, ly, lz]
        return (x + q[0], y + q[1], z + q[2])
    with p.fitting("beehive oven"):
        bh = 0.8
        p.box("plinth", at(0, bh / 2, 0), (2 * r + 0.3, bh, 2 * r + 0.3), ry=ry)
        k = 8
        prof = [(r * math.cos(0.5 * PI * i / k), bh + r * 1.05 * math.sin(0.5 * PI * i / k)) for i in range(k + 1)]
        p.lathe("earth", prof, x, y, z, n=16)
        p.box("liquid", at(0, bh + 0.22, r * 0.93), (0.5, 0.42, 0.2), ry=ry, collide=False)
        p.box("plinth", at(0, bh + 0.5, r * 0.98), (0.7, 0.1, 0.14), ry=ry, collide=False)
        p.box("plinth", at(0, bh - 0.04, r + 0.27), (0.8, 0.08, 0.3), ry=ry, collide=False)
        top = at(0, bh + r * 1.05, -r * 0.25)
        y1 = flue_to if flue_to is not None else top[1] + 0.5
        p.cyl("pot", top[0], top[1] - 0.15, top[2], 0.13, y1 - top[1] + 0.15, r_top=0.11, n=8, collide=False)
        p.cyl("pot", top[0], y1, top[2], 0.17, 0.12, r_top=0.12, n=8, collide=False)
        p._collide_box(at(0, (bh + r * 1.05) / 2, 0), (2 * r, bh + r * 1.05, 2 * r), R)
        p.fixture(at(0, bh + 0.3, r + 0.6), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=5.5, amp=0.8)


def lantern(p: Piece, x, y, z, s=1.0, bracket=None):
    """A pierced brass lantern (a fixture without glow geometry); bracket = the wall point its iron arm starts at."""
    p.lathe("bronze", [(0.0, 0.0), (0.09 * s, 0.0), (0.12 * s, 0.12 * s), (0.08 * s, 0.26 * s), (0.02 * s, 0.34 * s),
                       (0.0, 0.36 * s)], x, y, z, n=8)
    if bracket is not None:
        p.tube("metal", bracket, (x, y + 0.36 * s + 0.12, z), 0.018, n=4)
        p.tube("metal", (x, y + 0.36 * s + 0.12, z), (x, y + 0.36 * s, z), 0.01, n=4)


def mound(p: Piece, x, z, r, h, role="earth", y=0.0, n=14):
    """A low round mound (snow drift, ore heap, net heap) standing on y."""
    p.lathe(role, [(r, y), (r * 0.82, y + h * 0.42), (r * 0.5, y + h * 0.82), (0.0, y + h)], x, 0.0, z, n=n)
    p._collide_box((x, y + h * 0.4, z), (r * 1.3, h * 0.8, r * 1.3), None)


def loaf(p: Piece, x, z, w, l, h, role="earth", y=0.0, along="z"):
    """An elongated grave mound: a half-ellipse section extruded (w wide, l long, h high)."""
    k = 8
    poly = [(-l / 2 + l * 0.5 * (1 - math.cos(PI * i / k)), h * math.sin(PI * i / k)) for i in range(k + 1)]
    poly = [(u, max(v, 0.0)) for u, v in poly]
    if along == "z":
        p.prism(role, poly, (x - w / 2, y, z), (0, 0, 1), (0, 1, 0), -w)
    else:
        p.prism(role, poly, (x, y, z - w / 2), (1, 0, 0), (0, 1, 0), w)
    p._collide_box((x, y + h / 2, z), (w, h, l) if along == "z" else (l, h, w), None)


def mats_rows(p: Piece, x0, z0, x1, z1, rows=4, y=None):
    """Prayer mats laid in rows (palm matting strips, 1 cm proud)."""
    y = p.y0 if y is None else y
    dz = (z1 - z0) / rows
    for r in range(rows):
        p.box("mat", ((x0 + x1) / 2, y + 0.006, z0 + dz * (r + 0.5)), (x1 - x0, 0.012, dz * 0.82), collide=False)


# ----------------------------------------------------------------------------------------------------------------------
# yeti catenary toolkit (kits/yeti/src/40-yt-kit.js ytCatA / ytCatProf / ytShell / ytVault / ytEntry)
# ----------------------------------------------------------------------------------------------------------------------
def cat_a(R: float, H: float) -> float:
    """Catenary parameter a with a (cosh(R/a) - 1) = H."""
    lo, hi = R * 0.02, R * 200.0
    for _ in range(80):
        m = 0.5 * (lo + hi)
        if m * (math.cosh(R / m) - 1.0) > H:
            lo = m
        else:
            hi = m
    return 0.5 * (lo + hi)


def cat_r(a: float, H: float, y: float) -> float:
    return a * math.acosh(1.0 + max(0.0, H - y) / a)


class Dome:
    def __init__(self, R, H, t):
        self.R, self.H, self.t = R, H, t
        self.ao = cat_a(R, H)
        self.Ri, self.Hi = R - t, H - t
        self.ai = cat_a(self.Ri, self.Hi)

    def ro(self, y):
        return cat_r(self.ao, self.H, y)

    def ri(self, y):
        return cat_r(self.ai, self.Hi, y)


def ys_list(y0, y1, n, dense_top=True):
    out = []
    for k in range(n + 1):
        f = k / n
        g = math.sin(0.5 * PI * f) if dense_top else f
        out.append(y0 + (y1 - y0) * g)
    return out


def cat_dome(p: Piece, cx, cz, dm: Dome, ys: float, gaps, role="pycrete", inner="hidein", n=32, snow_from=None,
             vent=True):
    """A catenary dome shell: the lower band (0..ys) with angular gaps for the entry passages (gaps = [(angle, half)]),
    the upper shell (ys..crown) whole, hide lining inside, a snow coat over the top, a crown vent cap and colliders."""
    yl = ys_list(0.0, ys, 6, dense_top=False)
    prof = [(dm.ro(y), y) for y in yl] + [(dm.ri(y), y) for y in reversed(yl)] + [(dm.ro(0.0), 0.0)]
    spans = []
    gs = sorted(((a % (2 * PI), h) for a, h in gaps))
    if not gs:
        spans = [(0.0, 2 * PI)]
    else:
        for i, (a, h) in enumerate(gs):
            an, hn = gs[(i + 1) % len(gs)]
            s0 = a + h
            s1 = an - hn + (2 * PI if i == len(gs) - 1 else 0.0)
            if s1 > s0:
                spans.append((s0, s1))
    for s0, s1 in spans:
        k = max(2, int(math.ceil((s1 - s0) / (2 * PI / n))))
        p.lathe(role, prof, cx, 0.0, cz, n=k, theta0=s0, theta1=s1, smooth=True)
        for th in (s0, s1):
            sa, ca = math.sin(th), math.cos(th)
            for y0_, y1_ in zip(yl[:-1], yl[1:]):
                pts = [(cx + dm.ro(y0_) * sa, y0_, cz + dm.ro(y0_) * ca), (cx + dm.ro(y1_) * sa, y1_, cz + dm.ro(y1_) * ca),
                       (cx + dm.ri(y1_) * sa, y1_, cz + dm.ri(y1_) * ca), (cx + dm.ri(y0_) * sa, y0_, cz + dm.ri(y0_) * ca)]
                p.quad(role, pts)
        for i in range(k):
            a0 = s0 + (s1 - s0) * i / k
            a1 = s0 + (s1 - s0) * (i + 1) / k
            am = 0.5 * (a0 + a1)
            rm = 0.5 * (dm.ro(ys * 0.5) + dm.ri(ys * 0.5))
            chord = 2 * rm * math.sin((a1 - a0) / 2) + 0.05
            p._collide_box((cx + rm * math.sin(am), ys / 2, cz + rm * math.cos(am)), (chord, ys, dm.t), rot_y(am))
    # upper shell: outer up to the crown, inner down, the rim at ys
    yo = ys_list(ys, dm.H, 12)
    yi = ys_list(ys, dm.Hi, 12)
    up = [(dm.ro(y), y) for y in yo[:-1]] + [(0.0, dm.H)]
    up += [(0.0, dm.Hi)] + [(dm.ri(y), y) for y in reversed(yi[:-1])] + [(dm.ro(ys), ys)]
    # outer coat (pycrete) and inner lining (hide) as two surfaces: the closed profile split at the crown
    p.lathe(role, [(dm.ro(y), y) for y in yo[:-1]] + [(0.0, dm.H)], cx, 0.0, cz, n=n)
    p.lathe(inner, [(0.0, dm.Hi)] + [(dm.ri(y), y) for y in reversed(yi[:-1])], cx, 0.0, cz, n=n)
    p.lathe(role, [(dm.ri(ys), ys), (dm.ro(ys), ys)], cx, 0.0, cz, n=n)
    _ = up
    # hide lining on the lower band too (a hanging skirt 3 cm inside the inner face, gaps kept)
    for s0, s1 in spans:
        k = max(2, int(math.ceil((s1 - s0) / (2 * PI / n))))
        skirt = [(0.0, 0.0)]
        skirt = [(dm.ri(y) - 0.03, y) for y in reversed(yl[1:])] + [(dm.ri(0.12) - 0.03, 0.12)]
        p.lathe(inner, skirt, cx, 0.0, cz, n=k, theta0=s0, theta1=s1, smooth=True)
    # colliders for the upper shell: stacked rings of tilted slabs (coarse)
    for (ya, yb) in ((ys, ys + (dm.H - ys) * 0.4), (ys + (dm.H - ys) * 0.4, ys + (dm.H - ys) * 0.75)):
        rm = 0.5 * (dm.ro(0.5 * (ya + yb)) + dm.ri(0.5 * (ya + yb)))
        for i in range(12):
            am = 2 * PI * (i + 0.5) / 12
            p._collide_box((cx + rm * math.sin(am), 0.5 * (ya + yb), cz + rm * math.cos(am)),
                           (2 * rm * math.sin(PI / 12) + 0.1, yb - ya, dm.t), rot_y(am))
    yc = ys + (dm.H - ys) * 0.75
    rc = dm.ro(yc)
    p._collide_box((cx, 0.5 * (yc + dm.H), cz), (rc * 1.4, dm.H - yc, rc * 1.4), None)
    # snow coat over the top
    if snow_from is not None:
        yy = ys_list(snow_from, dm.H, 10)
        sp = [(dm.ro(snow_from) + 0.01, snow_from)] + [(dm.ro(y) + 0.09, y + 0.03) for y in yy[1:-1]] + [(0.0, dm.H + 0.1)]
        p.lathe("snow", sp, cx, 0.0, cz, n=n)
    if vent:
        p.cyl("larch" if "larch" in p.mats else "timber", cx, dm.H - 0.1, cz, 0.22, 0.55, r_top=0.18, n=10, collide=False)
        p.cyl("snow", cx, dm.H + 0.45, cz, 0.3, 0.1, r_top=0.12, n=10, collide=False)
    # floor disc (packed snow / ice / slab)
    return dm.ri(0.0)


def gap_half(dm: Dome, ys: float, hw_mid: float) -> float:
    rm = 0.5 * (dm.ro(ys * 0.5) + dm.ri(ys * 0.5))
    return math.asin(min(0.95, hw_mid / rm))


def entry(p: Piece, cx, cz, dm: Dome, sg: int, hw: float, tw: float, ys: float, out: float, door: Opening,
          room: str, snow: bool = True, role: str = "slab"):
    """An entry passage on the z axis (sg = +1 front, -1 back) from inside the dome shell out `out` m past the dome's
    foot: slab side walls to the springing ys, a semicircular barrel vault, the mouth wall with its door and tympanum,
    the passage floor; snow banks along its sides and a snow coat on its vault. Returns the mouth's outer z."""
    hwo = hw + tw
    z_in = cz + sg * (dm.ri(ys) - 0.12)
    z_m = cz + sg * (dm.R + out)
    zi_m = z_m - sg * tw                       # the mouth wall's inner face
    a0, a1 = min(z_in, z_m), max(z_in, z_m)
    fy = p.y0
    for sx in (-1, 1):
        x = sx * (hw + tw / 2)
        p.wall((x, z_in), (x, zi_m), ys - fy, t=tw, role=role, probe=False)
    mx = (hw + tw)
    a, b = ((-mx, z_m - sg * tw / 2), (mx, z_m - sg * tw / 2)) if sg > 0 else ((mx, z_m - sg * tw / 2), (-mx, z_m - sg * tw / 2))
    p.wall(a, b, ys - fy, t=tw, openings=[door], role=role, probe=False)
    # vault (open ends), axis z
    prof = [(hwo, a0), (hwo, a1), (hw, a1), (hw, a0), (hwo, a0)]
    p.mb.add_lathe(role, prof, n_seg=12, axis="z", smooth_radial=True, theta0=0.0, theta1=PI, offset=(0.0, ys, 0.0))
    for i in range(4):
        th0, th1 = PI * i / 4, PI * (i + 1) / 4
        tm = 0.5 * (th0 + th1)
        rm = 0.5 * (hw + hwo)
        p._collide_box((-rm * math.cos(tm), ys + rm * math.sin(tm), 0.5 * (a0 + a1)),
                       (2 * rm * math.sin(PI / 8) + 0.05, tw, a1 - a0), rot_z(tm - PI / 2))
    # tympanum over the mouth wall
    k = 12
    poly = [(-hw + 0.005, 0.0)] + [(-hw * math.cos(PI * i / k), hw * math.sin(PI * i / k) - 0.005) for i in range(1, k)] + \
           [(hw - 0.005, 0.0)]
    p.prism(role, poly, (0.0, ys, min(z_m, zi_m)), (1, 0, 0), (0, 1, 0), tw, collide=True)
    # floor
    p.box("slab", (0.0, fy / 2, 0.5 * (z_in + zi_m)), (2 * hw + 0.02, fy, abs(zi_m - z_in)), collide=True)
    if snow:
        zs = cz + sg * dm.ro(ys + hwo * 0.7)
        b0, b1 = min(zs, z_m), max(zs, z_m)
        p.mb.add_lathe("snow", [(hwo + 0.07, b0), (hwo + 0.07, b1), (hwo + 0.01, b1)], n_seg=10, axis="z",
                       smooth_radial=True, theta0=PI * 0.2, theta1=PI * 0.8, offset=(0.0, ys, 0.0))
        zb0 = cz + sg * (dm.R - 0.2)
        c0, c1 = min(zb0, z_m - sg * 0.3), max(zb0, z_m - sg * 0.3)
        for sx in (-1, 1):
            au = (sx, 0.0, 0.0)
            an_z = sx * 1.0           # (sx,0,0) x (0,1,0) = (0,0,sx)
            depth = (c1 - c0) if an_z > 0 else -(c1 - c0)
            p.prism("snow", [(0.0, 0.0), (1.2, 0.0), (0.0, ys * 0.8)], (sx * hwo, 0.0, c0), au, (0, 1, 0), depth)
    p.room(room, -hw, a0 if sg < 0 else z_in, hw, a1 if sg > 0 else z_in, fy, ys + hw * 0.6, fixtures=1)
    return z_m


# ----------------------------------------------------------------------------------------------------------------------
# YUNI
# ----------------------------------------------------------------------------------------------------------------------
def yu_bakery() -> Piece:
    p = piece("yu_bakery", "yuni", "workshop", "trade_bakery", "Bakery with its beehive ovens", "trade_bakery",
              ["bakery", "trade_bakery"], 0.45, YU_SRC + "; plan trade_bakery",
              io_for("yuni", "bakers", ["flour", "water", "salt", "yeast", "firewood"], ["bread", "flatbread"], "oven"))
    p.ground_slab(-6.2, -4.7, 6.2, 4.7)
    y0 = p.y0
    h = 3.6
    ix0, iz0, ix1, iz1, top = yu_block(p, -6, -4.5, 6, 4.5, h, sides={
        "front": [Opening(3.8, kind="door", style="banded"), Opening(0.9, kind="window", w=1.8, h=1.0, sill=0.95,
                                                                     shutters=True, arch="flat"),
                  Opening(-1.6, kind="window")],
        "back": [Opening(4.0, kind="door", style="banded"), Opening(-2.0, kind="window", sill=1.8)],
        "left": [Opening(-1.4, kind="window")],
        "right": [Opening(1.2, kind="window", sill=2.0)]},
        pil=[("front", 2.5), ("front", 5.0), ("front", -3.2)])
    # shop: partition with the bakehouse door, counter at the sale hatch, bread shelves, basket table
    part_x(p, 2.0, -0.6, ix1, h, doors=[(2.0, dict(kind="door", w=1.0, approach=1.3, inside=1.3))])
    part_z(p, -0.5, 2.1, iz1, h)
    p.counter(0.7, iz1 - 0.35, 1.5, 0.5, 0.95)
    p.shelves(0.4, 2.35, 1.5, 0.35, 1.9, ry=0.0, goods="none")
    with p.fitting("loaves on the shelves"):
        for b in range(3):
            for k in range(4):
                p.sphere("earth", (-0.15 + k * 0.36, y0 + 0.5 + b * 0.45, 2.4), 0.13, scale=(1.0, 0.5, 1.3), n=8)
    p.table(5.0, 3.1, 0.8, 1.6, 0.8)
    with p.fitting("bread baskets"):
        for k in range(3):
            p.cyl("mat", 5.0, y0 + 0.8, 2.5 + k * 0.55, 0.22, 0.14, r_top=0.26, n=10, collide=False)
            p.sphere("earth", (5.0, y0 + 0.94, 2.5 + k * 0.55), 0.14, scale=(1.0, 0.45, 1.0), n=8)
    # bakehouse in process order: sacks at the flour door -> bin -> kneading trough -> proving -> ovens -> cooling
    p.sacks(-5.3, -3.2, 5)
    with p.fitting("flour bin and sieve"):
        p.box("plank", (-5.0, y0 + 0.45, -1.3), (0.9, 0.9, 1.2))
        p.cyl("mat", -5.0, y0 + 0.9, -1.3, 0.3, 0.1, n=12, collide=False)
    p.table(-2.6, -0.8, 2.2, 0.9, 0.85)
    with p.fitting("kneading trough"):
        p.box("plank", (-2.6, y0 + 0.93, -0.8), (1.8, 0.16, 0.6), collide=False)
        for k in range(3):
            p.sphere("white", (-3.2 + k * 0.6, y0 + 1.03, -0.8), 0.15, scale=(1.2, 0.5, 1.0), n=8)
    p.shelves(-4.3, iz1 - 0.2, 1.8, 0.4, 1.8, ry=PI, goods="none")
    with p.fitting("proving boards"):
        for b in range(3):
            for k in range(4):
                p.sphere("white", (-4.9 + k * 0.4, y0 + 0.55 + b * 0.42, iz1 - 0.3), 0.12, scale=(1.2, 0.5, 1.0), n=8)
    yu_oven(p, 0.9, -2.75, 1.0, flue_to=top + 1.0)
    yu_oven(p, 3.7, -2.75, 1.0, flue_to=top + 1.0)
    with p.fitting("firewood stack"):
        for k in range(10):
            p.cyl("palm", 5.15 + (k % 2) * 0.2, y0 + 0.1 + (k // 2) * 0.17, -0.7 + (k % 3) * 0.08, 0.08, 0.1, n=6,
                  collide=False)
            p.tube("palm", (5.1, y0 + 0.1 + (k // 2) * 0.17, -1.6 + (k % 3) * 0.05), (5.2, y0 + 0.1 + (k // 2) * 0.17, 0.2),
                   0.07, n=6)
    p.table(2.3, -0.2, 1.8, 0.8, 0.85)
    with p.fitting("cooling loaves"):
        for k in range(8):
            p.sphere("earth", (1.6 + (k % 4) * 0.45, y0 + 0.9, -0.4 + (k // 4) * 0.4), 0.15, scale=(1.0, 0.5, 1.3), n=8)
    p.room("bakehouse", ix0, iz0, ix1, 1.9, y0, top - 0.02, fixtures=2)
    p.room("shop", -0.4, 2.1, ix1, iz1, y0, top - 0.02, fixtures=1)
    p.room("proving_alcove", ix0, 2.1, -0.6, iz1, y0, top - 0.02, fixtures=1)
    # outside: palm shade over the sale hatch, the bread bench
    palm_shade(p, -0.4, 4.75, 2.3, 6.4, 2.6)
    p.bench(0.95, 6.0, 1.6, 0.4, 0.45)
    return p


def yu_butcher() -> Piece:
    p = piece("yu_butcher", "yuni", "workshop", "trade_butcher", "Butcher's shop and slaughter yard", "trade_butcher",
              ["butcher", "trade_butcher"], 0.4, YU_SRC + "; plan trade_butcher",
              io_for("yuni", "butchers", ["goats", "sheep", "cattle", "salt"], ["meat", "hides", "tallow", "offal"],
                     "block"))
    p.ground_slab(-5.2, -0.2, 5.2, 6.2)
    y0 = p.y0
    h = 3.4
    ix0, iz0, ix1, iz1, top = yu_block(p, -5, 0, 5, 6, h, sides={
        "front": [Opening(-2.5, kind="door", style="banded"),
                  Opening(1.8, kind="window", w=1.6, h=1.1, sill=0.95, shutters=True, arch="flat")],
        "back": [Opening(-2.5, kind="door", style="banded")],
        "left": [Opening(0.0, kind="window", sill=1.8)],
        "right": [Opening(0.0, kind="window", sill=1.8)]},
        pil=[("front", 0.2), ("front", 3.8)], skip_sides=())
    part_x(p, 3.0, ix0, ix1, h, doors=[(-1.0, dict(kind="door", w=1.0, approach=1.3, inside=1.3))])
    # cutting room (from the yard door): hooks rail -> blocks -> salting trough
    p.hooks_rail((-4.4, y0 + 2.4, 0.85), (0.4, y0 + 2.4, 0.85), n=8, carcass=3)
    p.block(-3.6, 2.1)
    p.block(-2.4, 2.25)
    p.trough(4.0, 1.5, 1.4, ry=PI / 2)
    with p.fitting("salt crocks"):
        jar(p, 3.35, 0.75, s=0.6)
        jar(p, 3.35, 2.35, s=0.55)
    p.room("cutting_room", ix0, iz0, ix1, 2.9, y0, top - 0.02, fixtures=1)
    # shop: counter at the shuttered window, hanging joints over it, jars of ghee and spice
    p.counter(1.8, iz1 - 0.35, 2.0, 0.5, 0.95)
    p.hooks_rail((0.8, y0 + 2.3, 4.6), (3.0, y0 + 2.3, 4.6), n=5, carcass=2)
    p.shelves(ix0 + 0.2, 4.4, 1.6, 0.35, 1.8, ry=PI / 2, goods="jars")
    p.block(3.8, 4.0)
    p.room("shop", ix0, 3.1, ix1, iz1, y0, top - 0.02, fixtures=1)
    palm_shade(p, 0.4, 6.15, 3.3, 7.8, 2.6)
    # slaughter yard behind: gate -> pen -> gambrel and drain slab
    p.compound_wall(-5.0 + 0.17, -8.0, 5.0 - 0.17, 0.15, 2.6, gates={"back": [Opening(0.0, kind="gate", w=2.0)]},
                    skip=("front",))
    p.pen(-4.5, -7.6, -1.8, -5.0, h=1.1, y=0.0, gate_side="right", gate_w=1.0)
    with p.fitting("gambrel and drain slab"):
        p.box("plinth", (2.0, 0.06, -4.4), (2.6, 0.12, 2.0))
        p.box("liquid", (2.0, 0.125, -3.55), (2.4, 0.01, 0.12), collide=False)
        for sx in (-1, 1):
            p.cyl("palm", 2.0 + sx * 1.0, 0.0, -4.6, 0.1, 2.9, n=8)
        p.tube("timber", (0.9, 2.8, -4.6), (3.1, 2.8, -4.6), 0.06, n=6)
        for k in range(3):
            p.tube("metal", (1.5 + k * 0.5, 2.78, -4.6), (1.5 + k * 0.5, 2.45, -4.6), 0.012, n=4)
    p.cyl("palm", -1.1, 0.0, -6.4, 0.1, 1.2, n=8)            # tether post
    p.vat(3.6, -6.6, 0.55, 0.8, y=0.0, role="pot", hoops=False)
    with p.fitting("hide stack"):
        for k in range(4):
            p.box("hide", (-3.6, 0.05 + k * 0.05, -2.0), (1.4, 0.045, 1.0), ry=0.1 * k, collide=False)
        p._collide_box((-3.6, 0.12, -2.0), (1.4, 0.24, 1.0), None)
    p.room("slaughter_yard", -4.8, -7.8, 4.8, -0.1, 0.0, 2.8, enclosed=False, fixtures=0)
    for x in (-1.45, 1.45):            # gate piers with pinnacles
        p.cyl("wall", x, 0.0, -8.0, 0.32, 3.4, r_top=0.26, n=8)
        cone_pinnacle(p, x, -8.0, 3.4, r=0.26, h=0.7)
    return p


def yu_tannery() -> Piece:
    p = piece("yu_tannery", "yuni", "workshop", "trade_tannery", "Tannery yard and beam house", "trade_tannery",
              ["tannery", "trade_tannery"], 0.3, YU_SRC + "; plan trade_tannery",
              io_for("yuni", "tanners", ["raw_hides", "lime", "acacia_pods", "water", "dung"], ["leather", "tanned_hides"],
                     "tan_pit"))
    w, d = 15.0, 12.0
    p.ground_slab(-w / 2, -d / 2, w / 2, d / 2, h=0.08, role="paving", top_role=None)
    hd = 5.0
    # beam house at the back
    s0 = p.y0
    ix0, iz0, ix1, iz1, top = yu_block(p, -w / 2, -d / 2, w / 2, -d / 2 + hd, 3.4, sides={
        "front": [Opening(-3.5, kind="door", style="banded"), Opening(3.5, kind="door", style="banded"),
                  Opening(0.0, kind="window")],
        "back": [Opening(-4.0, kind="window", sill=1.8), Opening(4.0, kind="window", sill=1.8)],
        "left": [Opening(0.0, kind="window")]}, pil=[("front", -5.6), ("front", 5.6)])
    with p.fitting("fleshing beams"):
        for x in (-0.6, 1.8):
            p.tube("palm", (x, s0 + 0.05, iz0 + 0.5), (x, s0 + 1.0, iz0 + 2.3), 0.16, n=8)
            p.box("timber", (x, s0 + 0.35, iz0 + 2.15), (0.5, 0.7, 0.12))
            p.box("hide", (x, s0 + 0.86, iz0 + 1.75), (0.7, 0.04, 0.9), rot=rot_x(-0.48), collide=False)
    with p.fitting("acacia pod store"):
        p.sacks(ix1 - 1.0, iz0 + 0.7, 5)
    p.shelves(ix0 + 0.2, iz0 + 1.8, 1.8, 0.4, 1.8, ry=PI / 2, goods="jars")
    p.table(5.2, iz0 + 1.4, 1.2, 0.7, 0.9)
    p.room("beam_house", ix0, iz0, ix1, iz1, s0, top - 0.02, fixtures=2)
    # the yard: compound wall, gate at the front
    zy0 = -d / 2 + hd
    p.compound_wall(-w / 2 + 0.17, zy0 - 0.2, w / 2 - 0.17, d / 2 - 0.17, 2.4, gates={"front": [Opening(0.0, kind="gate", w=2.0)]},
                    skip=("back",))
    # pits in process order (left to right): soak -> lime -> (beam house) -> tan pits
    names = ["soak", "soak", "lime", "lime", "tan", "tan", "tan", "tan"]
    k = 0
    for i, x in enumerate((-5.8, -1.9, 1.9, 5.8)):
        for j, z in enumerate((zy0 + 1.6, zy0 + 3.6)):
            p.pit(x, z, 1.8, 1.4, 0.65, y=0.08, role="plinth")
            if names[k] == "lime":
                p.box("white", (x, 0.08 + 0.58, z), (1.5, 0.01, 1.1), collide=False)
            k += 1
    palm_shade(p, -6.9, zy0 + 0.6, -0.9, zy0 + 4.6, 2.7, y=0.08)
    palm_shade(p, 0.9, zy0 + 0.6, 6.9, zy0 + 4.6, 2.7, y=0.08)
    p.rack(5.6, d / 2 - 1.3, 2.4, 2.0, ry=0.0, y=0.08, hangs="hide")
    p.rack(2.6, d / 2 - 1.3, 2.4, 2.0, ry=0.0, y=0.08, hangs="hide")
    with p.fitting("leather stack"):
        for k2 in range(6):
            p.box("hide", (-4.8, 0.1 + k2 * 0.06, d / 2 - 1.3), (1.6, 0.05, 1.0), ry=0.08 * (k2 % 3), collide=False)
        p._collide_box((-4.8, 0.25, d / 2 - 1.3), (1.6, 0.4, 1.0), None)
    jars(p, -2.4, d / 2 - 0.8, n=3, y=0.08, s=0.8)
    p.room("yard", -w / 2, zy0, w / 2, d / 2, 0.08, 3.0, enclosed=False, fixtures=0)
    return p


def yu_warehouse() -> Piece:
    io = io_for("yuni", "porters and warehousemen", ["grain", "dates", "salt", "cloth", "fireclay_goods"],
                ["stored_goods", "cart_loads"], "weigh_gantry")
    p = from_template(K.trade_warehouse, "yu_warehouse", "yuni", "trade_warehouse", io, "Warehouse and weigh house",
                      w=16.0, d=10.0, roof="flat")
    t = p.style.wall_t
    ox0, oz0, ox1, oz1 = -8.0, -5.0, 8.0, 5.0
    top = p.y0 + p.style.storey_h + 1.4
    top = max(top, p.y0 + 5.0)          # the template's walls (its loft at 2.8 m keeps 2.2 m clear)
    yu_dress(p, ox0, oz0, ox1, oz1, top, pil=[("front", -3.0), ("front", 3.0), ("front", -5.2), ("front", 5.2)])
    for x in (-2.0, 2.0):
        cone_pinnacle(p, x, oz1 + 0.1, top + 0.95, r=0.24, h=0.7)
    # weigh gantry just inside the cart gate (steelyard over the lane, posts clear of the walker)
    y = p.y0
    z = oz1 - t - 1.6
    half = 1.7
    for s in (-1, 1):
        p.box("timber", (s * (half + 0.12), y + 1.45, z), (0.22, 2.9, 0.22))
    p.box("timber", (0.0, y + 3.0, z), (2 * half + 0.6, 0.24, 0.28))
    p.tube("metal", (-0.3, y + 2.88, z), (-0.3, y + 2.55, z), 0.02, n=4)
    p.box("bronze", (-0.1, y + 2.5, z), (1.8, 0.06, 0.06), collide=False)
    p.cyl("bronze", 0.55, y + 2.28, z, 0.07, 0.2, n=8, collide=False)
    p.cyl("bronze", -0.75, y + 2.22, z, 0.26, 0.04, n=12, collide=False)
    jars(p, 3.6, -1.9, n=3, s=1.1, along="z")
    with p.fitting("carrying poles"):
        for k in range(3):
            p.tube("palm", (ox1 - t - 0.15, y + 0.05, -3.6 + k * 0.3), (ox1 - t - 0.25, y + 2.3, -3.4 + k * 0.3), 0.03, n=5)
    p.room("weigh_bay", -half, z - 0.6, half, oz1 - t, y, top - 0.02, fixtures=0)
    return p


def yu_mill() -> Piece:
    io = io_for("yuni", "granary keepers and millers", ["grain", "sorghum", "millet"], ["flour", "meal", "bran"],
                "millstones")
    p = from_template(K.trade_mill, "yu_mill", "yuni", "trade_mill", io, "Watermill", w=10.0, d=8.0, roof="flat")
    y = p.y0
    sh = p.style.storey_h + 1.2
    top = y + max(sh, p.style.door_h + 0.45)
    ox0, oz0, ox1, oz1 = -5.0, -4.0, 5.0, 4.0
    yu_dress(p, ox0, oz0, ox1, oz1, top, pil=[("front", -1.7), ("front", 1.7)])
    zc = -0.3
    with p.fitting("hopper and shoe"):
        for s in (-1, 1):
            p.box("timber", (0.5 + s * 0.55, y + 1.3, zc), (0.1, 1.3, 0.1), collide=False)
        p.solid("plank", [(0.05, y + 1.6, zc - 0.45), (0.95, y + 1.6, zc - 0.45), (0.95, y + 1.6, zc + 0.45),
                          (0.05, y + 1.6, zc + 0.45), (0.35, y + 1.1, zc - 0.15), (0.65, y + 1.1, zc - 0.15),
                          (0.65, y + 1.1, zc + 0.15), (0.35, y + 1.1, zc + 0.15)],
                [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
    # flume (palm-trunk trough on trestles) to the wheel on the right wall
    with p.fitting("flume"):
        p.box("palm", (ox1 + 0.6, 4.6, 2.6), (0.7, 0.3, 4.6), collide=False)
        p.box("liquid", (ox1 + 0.6, 4.72, 2.6), (0.5, 0.02, 4.6), collide=False)
        for z in (2.6, 4.6):
            p.cyl("palm", ox1 + 0.25, 0.0, z, 0.08, 4.45, n=6)
            p.cyl("palm", ox1 + 0.95, 0.0, z, 0.08, 4.45, n=6)
    jars(p, 1.8, 2.9, n=3, s=0.9)
    return p


def yu_dairy() -> Piece:
    io = io_for("yuni", "dairymen", ["milk", "goats", "cattle", "salt"], ["butter", "ghee", "cheese", "soured_milk"],
                "churn")
    p = from_template(K.trade_dairy, "yu_dairy", "yuni", "trade_dairy", io, "Dairy and byre", w=10.0, d=8.0, roof="flat")
    y = p.y0
    top = y + max(p.style.storey_h, p.style.door_h + 0.45)
    ox0, oz0, ox1, oz1 = -5.0, -4.0, 5.0, 4.0
    yu_dress(p, ox0, oz0, ox1, oz1, top, pil=[("front", -1.8), ("front", 1.8)])
    # goatskin churn on its tripod (the Sahel churn) in the churn room
    with p.fitting("goatskin churn"):
        cx, cz = -2.9, 0.9
        for k in range(3):
            a = 2 * PI * k / 3
            p.tube("palm", (cx + 0.7 * math.sin(a), y, cz + 0.7 * math.cos(a)), (cx, y + 1.9, cz), 0.035, n=5)
        p.tube("hide", (cx, y + 1.9, cz), (cx, y + 1.45, cz), 0.01, n=4)
        p.sphere("hide", (cx, y + 1.25, cz), 0.32, scale=(1.4, 0.75, 0.9), n=10)
    jars(p, 3.9, 0.0, n=2, s=0.7, along="z")
    with p.fitting("calabashes"):
        for k in range(4):
            p.sphere("pot", (0.6 + k * 0.4, y + 0.89, 1.79), 0.17, scale=(1, 0.8, 1), n=8)
    # outside: milking pen and the byre shade on the left
    p.pen(ox0 - 5.2, -3.4, ox0 - 0.4, 3.0, h=1.1, y=0.0, gate_side="front", gate_w=1.2)
    palm_shade(p, ox0 - 5.0, -3.2, ox0 - 2.4, 0.6, 2.4)
    p.trough(ox0 - 1.4, -2.0, 1.4, ry=PI / 2, y=0.0)
    p.box("thatch", (ox0 - 3.6, 0.2, 2.0), (1.2, 0.4, 0.8), collide=False)
    p.room("byre", ox0 - 5.2, -3.4, ox0 - 0.4, 3.0, 0.0, 2.6, enclosed=False, fixtures=0)
    return p


def yu_orchard() -> Piece:
    p = piece("yu_orchard", "yuni", "workshop", "trade_orchard", "Olive and date-palm farmhouse: packing shed and press",
              "trade_orchard", ["orchard_shed", "olive_press", "trade_orchard"], 0.45, YU_SRC + "; plan trade_orchard",
              io_for("yuni", "orchardmen", ["olives", "dates", "firewood"], ["olive_oil", "dried_dates", "pomace"],
                     "press"))
    p.ground_slab(-6.2, -4.2, 6.2, 2.2)
    y0 = p.y0
    h = 3.6
    ix0, iz0, ix1, iz1, top = yu_block(p, -6, -4, 6, 2, h, sides={
        "front": [Opening(-2.6, kind="arch", w=3.2, h=2.6, arch="round"), Opening(3.6, kind="door", style="banded")],
        "back": [Opening(-3.5, kind="window", sill=1.8), Opening(3.5, kind="window", sill=1.8)],
        "left": [Opening(-1.0, kind="window")],
        "right": [Opening(-1.0, kind="window")]},
        pil=[("front", 0.9), ("front", -5.0)])
    part_z(p, 1.0, iz0, iz1, h, doors=[(0.6, dict(kind="door", w=1.0, approach=1.3, inside=1.3))])
    # packing shed: grove crates -> sorting table -> baskets of dates out to the drying terrace
    p.crates(-5.0, -3.1, n=5, s=0.55)
    p.table(-2.6, -2.3, 2.2, 0.9, 0.85)
    with p.fitting("sorted fruit"):
        for k in range(6):
            p.sphere("pot", (-3.4 + k * 0.32, y0 + 0.9, -2.3), 0.12, scale=(1, 0.6, 1), n=8)
        for k in range(2):
            p.cyl("mat", -0.4, y0, -3.2 + k * 0.6, 0.25, 0.32, r_top=0.3, n=10)
    p.ladder(-5.5, 0.9, y0, y0 + 2.8, ry=0.25)
    p.room("packing_shed", ix0, iz0, 0.9, iz1, y0, top - 0.02, fixtures=2)
    # press room: crushing basin with edge-runner -> beam press -> oil jars
    with p.fitting("olive crushing basin"):
        bx, bz = 2.9, -2.4
        p.lathe("plinth", [(0.0, 0.0), (1.05, 0.0), (1.05, 0.7), (0.9, 0.7), (0.9, 0.55), (0.0, 0.55)], bx, y0, bz, n=20)
        p.mb.add_cylinder("rock", 0.55, 0.55, 0.32, n_seg=16, center=(bx + 0.45, y0 + 1.1, bz), rot=rot_z(PI / 2))
        p.cyl("timber", bx, y0 + 0.55, bz, 0.08, 1.2, n=8)
        p.tube("timber", (bx, y0 + 1.1, bz), (bx + 1.6, y0 + 1.1, bz + 0.3), 0.06, n=6)
        p._collide_box((bx, y0 + 0.35, bz), (2.1, 0.7, 2.1), None)
    with p.fitting("beam press"):
        px_, pz_ = 4.8, -2.6
        p.box("plinth", (px_, y0 + 0.25, pz_), (1.2, 0.5, 1.2))
        for k in range(5):            # the stack of olive-pulp mats (scourtins)
            p.cyl("mat", px_, y0 + 0.5 + k * 0.1, pz_, 0.42, 0.09, n=12, collide=False)
        p.box("timber", (px_, y0 + 1.6, pz_ - 0.65), (0.5, 3.0, 0.24))       # the press post at the wall end
        p.box("timber", (px_, y0 + 1.25, pz_ + 0.6), (0.26, 0.24, 2.8), collide=False)
        p.tube("hide", (px_, y0 + 1.13, pz_ + 1.9), (px_, y0 + 0.62, pz_ + 1.9), 0.015, n=4)
        p.cyl("rock", px_, y0, pz_ + 1.9, 0.28, 0.6, n=10)
    jars(p, 5.1, -0.4, n=3, s=0.9, lid=True, along="z")
    p.room("press_room", 1.1, iz0, ix1, iz1, y0, top - 0.02, fixtures=2)
    # drying terrace under the palm pergola in front of the packing shed
    for k in range(3):
        with p.fitting("date drying tray"):
            x = (-5.3, -4.2, -1.3)[k]
            p.box("mat", (x, 0.6, 4.4), (1.0, 0.05, 2.2), collide=False)
            for sx in (-1, 1):
                for sz in (-1, 1):
                    p.box("palm", (x + sx * 0.42, 0.3, 4.4 + sz * 1.0), (0.06, 0.6, 0.06), collide=False)
            for j in range(10):
                p.sphere("earth", (x - 0.3 + (j % 3) * 0.3, 0.66, 3.6 + (j // 3) * 0.5), 0.05, scale=(1, 0.7, 1.6), n=6)
            p._collide_box((x, 0.32, 4.4), (1.0, 0.64, 2.2), None)
    palm_shade(p, -6.0, 3.0, -0.6, 6.0, 2.7, y=0.0)
    p.room("drying_terrace", -6.0, 3.0, -0.6, 6.0, 0.0, 2.7, enclosed=False, fixtures=0)
    return p


def yu_mine_head() -> Piece:
    io = io_for("yuni", "miners", ["timber", "lamp_oil", "rope", "tools"], ["ore", "fireclay", "spoil"], "shaft")
    p = from_template(K.trade_mine_head, "yu_mine_head", "yuni", "trade_mine_head", io, "Mine head and winding house",
                      w=14.0, d=12.0, roof="flat")
    w, d = 14.0, 12.0
    y = p.y0
    cx, cz = w / 2 - 3.4, -d / 2 + 2.9
    top = y + max(p.style.storey_h, p.style.door_h + 0.45)
    yu_dress(p, cx - 3.0, cz - 2.5, cx + 3.0, cz + 2.5, top, corner_r=0.42)
    p.table(0.6, d / 2 - 3.4, 2.0, 0.9, 0.85)
    with p.fitting("ore baskets"):
        for k in range(4):
            p.cyl("mat", -0.2 + k * 0.6, y, d / 2 - 2.3, 0.24, 0.36, r_top=0.3, n=10)
            p.sphere("rock", (-0.2 + k * 0.6, y + 0.36, d / 2 - 2.3), 0.2, scale=(1, 0.5, 1), n=8)
    palm_shade(p, -0.8, d / 2 - 4.4, 2.0, d / 2 - 1.6, 2.6, y=y)
    jars(p, -1.6, d / 2 - 0.7, n=2, s=0.8)
    p.room("sorting_floor", -0.8, d / 2 - 4.4, 2.0, d / 2 - 1.6, y, y + 2.6, enclosed=False, fixtures=0)
    return p


def yu_quarry() -> Piece:
    p = piece("yu_quarry", "yuni", "workshop", "trade_quarry", "Quarry yard (stone for the viaducts and the wall)",
              "trade_quarry", ["quarry", "trade_quarry"], 0.3, YU_SRC + "; plan trade_quarry",
              io_for("yuni", "quarrymen and masons", ["tools", "water", "timber"],
                     ["dressed_stone", "voussoirs", "rubble"], "banker"))
    w, d = 16.0, 12.0
    p.ground_slab(-w / 2, -d / 2, w / 2, d / 2, h=0.08, role="paving", top_role=None)
    y = p.y0
    for k in range(3):        # the stepped face (benches) at the back
        p.box("rock", (0.0, 0.08 + (k + 1) * 0.95 / 2, -d / 2 + 0.6 + (2 - k) * 1.2), (w - 2 * k, (k + 1) * 0.95, 1.2))
    p.derrick(-w / 4, -1.4, h=6.0, ry=0.4, y=y)
    with p.fitting("voussoirs and blocks"):
        for i in range(5):
            p.box("rock", (w / 4 - 1.2 + (i % 3) * 1.3, y + 0.35 + (i // 3) * 0.7, 0.4 + (i % 2) * 0.2), (1.1, 0.7, 0.8),
                  chamfer=True)
        for i in range(6):       # wedge voussoirs for the viaduct arches
            x = -1.4 + i * 0.55
            p.solid("rock", [(x - 0.22, y, 1.6), (x + 0.22, y, 1.6), (x + 0.22, y, 2.3), (x - 0.22, y, 2.3),
                             (x - 0.15, y + 0.6, 1.6), (x + 0.15, y + 0.6, 1.6), (x + 0.15, y + 0.6, 2.3),
                             (x - 0.15, y + 0.6, 2.3)],
                    [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
        p._collide_box((0.0, y + 0.3, 1.95), (3.4, 0.6, 0.7), None)
    with p.fitting("sledge on rollers"):
        for k in range(3):
            p.mb.add_cylinder("palm", 0.1, 0.1, 1.6, n_seg=8, center=(-5.0, y + 0.1, 2.0 + k * 0.7), rot=rot_z(PI / 2))
        p.box("timber", (-5.0, y + 0.3, 2.7), (1.4, 0.16, 2.2))
        p.box("rock", (-5.0, y + 0.73, 2.7), (1.0, 0.7, 1.4), chamfer=True)
        p._collide_box((-5.0, y + 0.5, 2.7), (1.6, 1.0, 2.2), None)
    # the masons' banker under a palm shade
    p.table(1.2, d / 2 - 2.0, 1.8, 0.9, 0.85)
    p.box("rock", (1.2, y + 1.0, d / 2 - 2.0), (0.7, 0.32, 0.5), chamfer=True, collide=False)
    palm_shade(p, -0.4, d / 2 - 3.2, 2.8, d / 2 - 0.6, 2.6, y=y)
    p.trough(-1.6, d / 2 - 1.4, 1.4, y=y)
    jars(p, -3.2, d / 2 - 1.2, n=2, s=0.8, y=y)
    p.room("quarry_floor", -w / 2, -d / 2 + 3.6, w / 2, d / 2, y, y + 3.0, enclosed=False, fixtures=0)
    # tool shed
    tx0, tz0, tx1, tz1 = w / 2 - 4.6, d / 2 - 4.2, w / 2 - 0.2, d / 2 - 0.2
    ix0, iz0, ix1, iz1, top = yu_block(p, tx0, tz0, tx1, tz1, 3.3, sides={
        "front": [Opening(0.0, kind="door", style="banded")], "left": [Opening(0.0, kind="window")]}, corner_r=0.38,
        parapet=0.5)
    p.rack((ix0 + ix1) / 2, iz0 + 0.4, 1.8, 1.6)
    with p.fitting("tool rack picks"):
        for k in range(5):
            x = (ix0 + ix1) / 2 - 0.7 + k * 0.35
            p.tube("timber", (x, y + 0.05, iz0 + 0.3), (x, y + 1.5, iz0 + 0.25), 0.025, n=4)
            p.box("metal", (x, y + 1.5, iz0 + 0.25), (0.04, 0.06, 0.45), collide=False)
    p.room("tool_shed", ix0, iz0, ix1, iz1, y, top - 0.02, fixtures=1)
    return p


def yu_barracks() -> Piece:
    io = io_for("yuni", "soldiers", ["rations", "water", "spears", "shields", "pay"], ["garrison_watch", "patrols"],
                "armoury_rack", ruling="tools/trades_census.json (44-trade Voth census); the wall's garrison")
    p = from_template(K.trade_barracks, "yu_barracks", "yuni", "civic_barracks", io, "Wall garrison barracks", w=16.0,
                      d=9.0, roof="flat")
    y = p.y0
    top = y + max(p.style.storey_h, p.style.door_h + 0.45)
    ox0, oz0, ox1, oz1 = -8.0, -4.5, 8.0, 4.5
    yu_dress(p, ox0, oz0, ox1, oz1, top, pil=[("front", -2.6), ("front", 2.6), ("back", -2.6), ("back", 2.6),
                                               ("back", 0.0)])
    with p.fitting("hide shields"):
        for k in range(4):
            p.mb.add_cylinder("hide", 0.36, 0.36, 0.05, n_seg=12,
                              center=(ox1 - p.style.wall_t - 0.05, y + 1.7, -3.6 + k * 0.85), rot=rot_z(PI / 2))
    # war drum and sentry shade by the door
    with p.fitting("war drum"):
        p.lathe("plank", [(0.0, 0.0), (0.3, 0.0), (0.42, 0.5), (0.36, 0.95), (0.0, 0.95)], -3.2, 0.0, oz1 + 1.6, n=14)
        p.cyl("hide", -3.2, 0.95, oz1 + 1.6, 0.37, 0.03, n=14, collide=False)
        p._collide_box((-3.2, 0.48, oz1 + 1.6), (0.84, 0.95, 0.84), None)
    palm_shade(p, 2.2, oz1 + 0.3, 5.4, oz1 + 2.6, 2.6)
    p.bench(3.8, oz1 + 1.8, 2.2, 0.4, 0.45)
    jars(p, 5.0, oz1 + 0.9, n=2, s=0.8, y=0.0)
    p.room("sentry_post", 2.2, oz1 + 0.3, 5.4, oz1 + 2.6, 0.0, 2.6, enclosed=False, fixtures=0)
    return p


def yu_funerary_court() -> Piece:
    io = io_for("yuni", "priests and undertakers", ["shrouds", "water", "incense", "fees"], ["burials", "funeral_rites"],
                "washing_slab")
    p = from_template(K.trade_funerary_court, "yu_funerary_court", "yuni", "civic_funerary_court", io,
                      "Funerary court and mortuary chapel", w=16.0, d=14.0, roof="flat")
    w, d = 16.0, 14.0
    y = p.y0
    cd = 5.5
    top = y + max(p.style.storey_h, p.style.door_h + 0.45)
    cx0, cz0, cx1, cz1 = -w * 0.3, -d / 2, w * 0.3, -d / 2 + cd
    yu_dress(p, cx0, cz0, cx1, cz1, top, pil=[("front", -2.2), ("front", 2.2)])
    # a low egg dome over the chapel (a saint's tomb dome) on the roof
    p.lathe("white", [(1.6 * math.cos(0.5 * PI * i / 8), top + 0.25 + 1.9 * math.sin(0.5 * PI * i / 8)) for i in range(9)],
            0.0, 0.0, (cz0 + cz1) / 2, n=20)
    cone_pinnacle(p, 0.0, (cz0 + cz1) / 2, top + 2.1, r=0.12, h=0.5)
    # washing slab under a palm shade with its jars (ghusl)
    zc = -d / 2 + cd + 2.0
    with p.fitting("washing slab"):
        p.box("plinth", (-4.6, y + 0.4, zc), (2.2, 0.8, 1.0))
        p.box("white", (-4.6, y + 0.81, zc), (2.0, 0.02, 0.8), collide=False)
        p.box("liquid", (-4.6, y + 0.02, zc + 0.62), (2.0, 0.02, 0.18), collide=False)
    palm_shade(p, -6.4, zc - 1.4, -2.8, zc + 1.6, 2.6, y=y)
    jars(p, -6.4, zc + 2.0, n=3, s=0.85, y=y)
    with p.fitting("shroud rack"):
        p.rack(-6.9, zc - 0.2, 1.4, 1.8, ry=PI / 2, y=y, hangs=None, n=2)
        p.box("white", (-6.9, y + 1.25, zc - 0.2), (0.04, 1.0, 1.2), collide=False)
    # grave mounds with pot markers
    with p.fitting("grave mounds"):
        for i, (x, z) in enumerate(((2.6, 0.4), (4.6, 0.6), (2.6, 3.0), (4.6, 3.2), (6.4, 1.8))):
            loaf(p, x, z, 0.9, 2.0, 0.32, role="earth", y=y)
            p.cyl("pot", x, y, z - 1.2, 0.14, 0.32, r_top=0.09, n=8, collide=False)
    return p


def yu_prayer_hall() -> Piece:
    p = piece("yu_prayer_hall", "yuni", "temple", "civic_prayer_hall", "Hypostyle prayer hall", "civic_prayer_hall",
              ["prayer_hall", "temple", "mosque"], 0.7, YU_SRC + "; plan civic_prayer_hall (hypostyle Sahel-organic)",
              io_for("yuni", "temple priests and servants", ["lamp_oil", "palm_mats", "water", "alms"],
                     ["prayers", "teaching", "alms_given"], "mihrab",
                     ruling="tools/trades_census.json (44-trade Voth census); the Sankore spire is a tower, not this hall"))
    W, D = 24.0, 18.0
    p.ground_slab(-W / 2 - 0.2, -D / 2 - 0.2, W / 2 + 0.2, D / 2 + 0.2)
    y0 = p.y0
    h = 5.2
    dop = dict(kind="door", w=1.4, h=2.8, style="banded")
    ix0, iz0, ix1, iz1, top = yu_block(p, -W / 2, -D / 2, W / 2, D / 2, h, sides={
        "front": [Opening(-6.0, **dop), Opening(0.0, **dop, pair=True), Opening(6.0, **dop),
                  Opening(-9.6, kind="window", sill=3.4), Opening(-3.0, kind="window", sill=3.4),
                  Opening(3.0, kind="window", sill=3.4), Opening(9.6, kind="window", sill=3.4)],
        "back": [Opening(0.0, kind="hole", w=1.7, h=3.2, arch="round"),
                 Opening(-7.0, kind="window", sill=3.4), Opening(7.0, kind="window", sill=3.4)],
        "left": [Opening(1.5, kind="door", w=1.2, h=2.6, style="banded"), Opening(-4.0, kind="window", sill=3.4)],
        "right": [Opening(-1.5, kind="door", w=1.2, h=2.6, style="banded"), Opening(4.0, kind="window", sill=3.4)]},
        parapet=1.0,
        pil=[("front", x) for x in (-10.8, -8.0, -4.2, -1.9, 1.9, 4.2, 8.0, 10.8)] +
            [("left", z) for z in (-6.0, 0.0, 6.0)] + [("right", z) for z in (-6.0, 0.0, 6.0)] +
            [("back", x) for x in (-10.0, -4.0, 4.0, 10.0)], corner_r=0.9)
    # piers (massive banco pillars) and the palm-joist ceiling
    piers = [(x, z) for x in (-9.0, -6.0, -3.0, 3.0, 6.0, 9.0) for z in (-6.0, -3.0, 0.0, 3.0)]
    piers += [(x, 6.0) for x in (-9.0, -3.0, 3.0, 9.0)]
    for (x, z) in piers:
        p.box("wall", (x, y0 + (h - 0.02) / 2, z), (0.8, h - 0.02, 0.8))
        p.box("white", (x, y0 + 0.2, z), (0.9, 0.4, 0.9), collide=False)
    for z in (-6.0, -3.0, 0.0, 3.0, 6.0):           # lintel beams over the pier rows
        p.box("timber", (0.0, top - 0.2, z), (ix1 - ix0, 0.36, 0.3), collide=False)
    nj = int((iz1 - iz0) / 0.5)
    for k in range(nj):                              # palm joists across
        z = iz0 + 0.25 + k * (iz1 - iz0 - 0.5) / max(1, nj - 1)
        p.box("palm", (0.0, top - 0.06, z), (ix1 - ix0, 0.1, 0.12), collide=False)
    # the mihrab: the niche (an apse behind the qibla wall's opening) inside the mihrab tower; the tower is built round
    # the niche (back mass, two cheeks, the lintel block over the half-dome) so the niche stays open to the hall
    zb = -D / 2
    nr = 0.85
    yt = top + 3.4
    prof = [(0.0, y0 + 2.6 + nr)] + [(nr * math.cos(0.5 * PI * i / 6), y0 + 2.6 + nr * math.sin(0.5 * PI * i / 6))
                                     for i in range(5, 0, -1)] + [(nr, y0 + 2.6), (nr, y0)]
    p.lathe("white", prof, 0.0, 0.0, zb, n=12, theta0=PI / 2, theta1=3 * PI / 2)
    p.box("white", (0.0, y0 + 0.02, zb - 0.42), (1.7, 0.04, 0.85), collide=False)
    p.box("mosaic", (0.0, y0 + 3.45, zb + 0.24), (2.4, 0.5, 0.06), collide=False)
    frustum(p, "wall", 0.0, zb - 1.65, 0.0, yt, 1.9, 0.75, 1.3, 0.6)                 # back mass
    for sx in (-1, 1):
        frustum(p, "wall", sx * 1.42, zb - 0.45, 0.0, top + 1.0, 0.5, 0.47, 0.42, 0.45)  # cheeks
    frustum(p, "wall", 0.0, zb - 0.45, y0 + 3.5, top + 1.0, 0.96, 0.47, 0.96, 0.45)     # lintel block
    for k in range(5):            # toron on the tower's back face
        yy = 2.0 + k * 1.5
        hz = 0.75 + (0.6 - 0.75) * yy / yt
        for sx in (-0.5, 0.5):
            p.box("timber", (sx, yy, zb - 1.65 - hz - 0.2), (0.12, 0.12, 0.6), collide=False)
    cone_pinnacle(p, 0.0, zb - 1.65, yt, r=0.6, h=1.4)
    for sx in (-1, 1):            # flanking qibla towers
        frustum(p, "wall", sx * 5.6, zb - 0.6, 0.0, top + 2.0, 1.0, 0.7, 0.7, 0.45)
        cone_pinnacle(p, sx * 5.6, zb - 0.6, top + 2.0, r=0.4, h=1.0)
    # minbar: a stepped pulpit beside the mihrab
    with p.fitting("minbar"):
        for k in range(6):
            p.box("timber", (1.7, y0 + 0.11 + k * 0.22, iz0 + 2.6 - k * 0.3), (0.8, 0.22, 0.3))
        p.box("timber", (1.7, y0 + 1.42, iz0 + 0.6), (0.8, 0.12, 0.8))
        for sx in (-1, 1):
            p.box("timber", (1.7 + sx * 0.42, y0 + 1.6, iz0 + 1.7), (0.06, 1.0, 2.4), collide=False)
        p.box("timber", (1.7, y0 + 2.7, iz0 + 0.6), (0.9, 0.08, 0.9), collide=False)
    mats_rows(p, ix0 + 0.4, iz0 + 3.2, ix1 - 0.4, iz1 - 3.0, rows=5)
    p.room("prayer_hall", ix0, iz0, ix1, iz1, y0, top - 0.12, fixtures=6, lamps=True)
    p.room("mihrab_niche", -0.7, zb - 0.8, 0.7, zb - 0.05, y0, y0 + 2.6, fixtures=0)
    # roof: pot vents with lids
    for (x, z) in ((-6.0, -1.5), (6.0, -1.5), (-6.0, 4.5), (6.0, 4.5), (0.0, 1.5)):
        p.cyl("pot", x, top + 0.24, z, 0.32, 0.5, r_top=0.22, n=10, collide=False)
        p.cyl("pot", x, top + 0.74, z, 0.3, 0.06, r_top=0.08, n=10, collide=False)
    # ablution basins outside, by the front corners, under palm shades
    for sx in (-1, 1):
        bx = sx * 10.0
        with p.fitting("ablution basin"):
            p.box("plinth", (bx, 0.35, 11.2), (2.4, 0.7, 0.9))
            p.box("liquid", (bx, 0.66, 11.2), (2.1, 0.02, 0.6), collide=False)
            for k in range(3):
                p.cyl("pot", bx - 0.7 + k * 0.7, 0.0, 11.95, 0.12, 0.3, r_top=0.08, n=8, collide=False)
        palm_shade(p, bx - 1.6, 10.3, bx + 1.6, 12.6, 2.6)
    for x in (-3.0, 3.0):
        fz = D / 2 - p.style.batter * (y0 + 3.6)
        lantern(p, x, y0 + 3.1, fz + 0.3, bracket=(x, y0 + 3.75, fz - 0.02))
    return p


def yu_wayside_shrine() -> Piece:
    p = piece("yu_wayside_shrine", "yuni", "shrine", "civic_wayside_shrine", "Wayside shrine", "civic_wayside_shrine",
              ["shrine", "wayside_shrine"], 0.4, YU_SRC + "; plan civic_wayside_shrine (for the farms and the Thatch)",
              io_for("yuni", "shrine keepers", ["offerings", "lamp_oil", "water"], ["blessings", "shelter_for_wayfarers"],
                     "altar"))
    r = 2.3
    p.lathe("plinth", [(3.3, 0.0), (3.3, 0.2), (0.0, 0.2)], 0.0, 0.0, 0.0, n=24)
    p._collide_box((0.0, 0.1, 0.0), (6.2, 0.2, 6.2), None)
    p.y0 = 0.2
    h = 3.0
    t = p.style.wall_t
    p.ring_wall(0.0, 0.0, r, h, t=t, gaps=[(0.0, 1.5, Opening(0.0, kind="door", w=1.1, h=2.4, style="banded"))],
                n=24, y0=0.2)
    top = h + 0.2
    gap = (1.5 / 2 + 0.25) / r
    p.roof_dome(0.0, 0.0, r + t / 2, top, rise=2.0, t=0.24, role="mosaic", inner_role="white", n=24, finial=False)
    cone_pinnacle(p, 0.0, 0.0, top + 1.95, r=0.16, h=0.6)
    p.lathe("band", [(r + t / 2 + 0.03, top - 0.45), (r + t / 2 + 0.03, top - 0.2)], 0.0, 0.0, 0.0, n=22, theta0=gap,
            theta1=2 * PI - gap)
    for k in range(6):            # buttress ribs with cone pinnacles round the drum
        a = 2 * PI * (k + 0.5) / 6
        x, z = (r + t / 2 + 0.05) * math.sin(a), (r + t / 2 + 0.05) * math.cos(a)
        p.cyl("wall", x, 0.0, z, 0.26, top + 0.45, r_top=0.2, n=8)
        cone_pinnacle(p, x, z, top + 0.45, r=0.2, h=0.6)
        if k < 5:                 # toron between the ribs (none over the door)
            tx, tz = (r + t / 2 + 0.2) * math.sin(a + 0.52), (r + t / 2 + 0.2) * math.cos(a + 0.52)
            p.box("timber", (tx, top - 1.1, tz), (0.12, 0.12, 0.5), ry=a + 0.52, collide=False)
    # sanctum: altar against the back, lamp niche, offering pots, the water jar by the door
    with p.fitting("altar"):
        p.box("white", (0.0, 0.2 + 0.45, -1.45), (1.4, 0.9, 0.6))
        p.box("mosaic", (0.0, 0.2 + 0.92, -1.45), (1.5, 0.05, 0.7), collide=False)
        for k in range(5):
            p.cyl("pot", -0.5 + k * 0.25, 1.15, -1.5, 0.07, 0.14, r_top=0.05, n=8, collide=False)
        lantern(p, 0.0, 1.15, -1.3, s=0.7)
    jars(p, 1.2, 0.9, n=1, s=0.85)
    p.rug(0.0, -0.3, 1.6, 1.0)
    p.room("sanctum", -1.4, -1.4, 1.4, 1.4, 0.2, top + 1.0, fixtures=1)
    # outside: the wayfarers' palm shade and bench
    palm_shade(p, 2.6, 1.0, 5.4, 4.0, 2.5)
    p.bench(4.0, 3.2, 2.0, 0.4, 0.45)
    jars(p, 5.0, 1.4, n=1, s=0.9, y=0.0)
    return p


def yu_power_substation() -> Piece:
    p = piece("yu_power_substation", "yuni", "power_house", "civic_power_substation",
              "Vault geothermal transformer hall", "civic_power_substation", ["power_house", "substation"], 0.65,
              YU_SRC + "; plan civic_power_substation (Vault geothermal transformer hall)",
              io_for("yuni", "power-house stokers and engineers", ["vault_current", "transformer_oil", "copper"],
                     ["town_current", "lamp_lines"], "switchboard"))
    W, D = 16.0, 11.0
    p.ground_slab(-W / 2 - 0.2, -D / 2 - 0.2, W / 2 + 0.2, D / 2 + 0.2)
    y0 = p.y0
    h = 5.6
    ix0, iz0, ix1, iz1, top = yu_block(p, -W / 2, -D / 2, W / 2, D / 2, h, sides={
        "front": [Opening(1.5, kind="gate", w=2.4, h=3.2, style="banded"), Opening(-5.4, kind="door", style="banded"),
                  Opening(5.4, kind="window", grille=True, sill=2.6)],
        "back": [Opening(3.0, kind="hole", w=0.9, h=0.7, sill=0.0, arch="flat"), Opening(-3.0, kind="window", grille=True,
                                                                                        sill=3.2)],
        "left": [Opening(-2.5, kind="window", grille=True, sill=3.2)],
        "right": [Opening(-1.0, kind="window", grille=True, sill=3.4), Opening(-3.5, kind="window", grille=True,
                                                                                    sill=3.4)]},
        toron_rows=2, pil=[("front", -2.4), ("front", 4.4), ("back", -6.0), ("back", 6.0)], corner_r=0.6)
    # office in the front-left corner
    part_x(p, 1.2, ix0, -3.6, h, doors=[(-5.4, dict(kind="door", w=1.0, approach=1.3, inside=1.3))])
    part_z(p, -3.6, 1.2, iz1, h)
    p.desk(-6.4, 3.8, 1.4, 0.7, ry=PI / 2)
    p.shelves(-3.9, 2.6, 1.6, 0.35, 2.0, ry=-PI / 2, goods="ledgers")
    # cable trench from the Vault (the duct in the back wall) along the floor, iron plates over it
    for k in range(8):
        p.box("metal", (-3.0, y0 + 0.008, iz0 + 0.35 + k * 0.62), (0.8, 0.016, 0.58), collide=False)
    p.mb.add_cylinder("metal", 0.09, 0.09, 1.0, n_seg=8, center=(-3.0, y0 + 0.35, iz0 - 0.1), rot=rot_x(PI / 2))
    p.mb.add_cylinder("hide", 0.11, 0.11, 0.5, n_seg=8, center=(-3.0, y0 + 0.35, iz0 + 0.25), rot=rot_x(PI / 2))
    # three oil transformers (tank, radiator fins, glazed bushings, conservator)
    for i, x in enumerate((-1.5, 1.2, 3.9)):
        z = -2.6
        with p.fitting("transformer"):
            p.box("metal", (x, y0 + 0.9, z), (1.5, 1.8, 1.2))
            for k in range(6):
                for sx in (-1, 1):
                    p.box("metal", (x + sx * 0.85, y0 + 0.95, z - 0.45 + k * 0.18), (0.2, 1.4, 0.04), collide=False)
            p.box("metal", (x, y0 + 1.84, z), (1.6, 0.08, 1.3), collide=False)
            for k in (-1, 0, 1):
                p.lathe("glaze", [(0.0, 0.0), (0.09, 0.0), (0.09, 0.05), (0.06, 0.08), (0.1, 0.14), (0.06, 0.2),
                                  (0.1, 0.26), (0.06, 0.32), (0.05, 0.42), (0.0, 0.44)], x + k * 0.42, y0 + 1.88, z, n=10)
            p.mb.add_cylinder("metal", 0.22, 0.22, 1.2, n_seg=12, center=(x, y0 + 2.35, z - 0.45), rot=rot_z(PI / 2))
            for sx in (-1, 1):
                p.box("metal", (x + sx * 0.45, y0 + 2.05, z - 0.45), (0.06, 0.4, 0.06), collide=False)
            p.box("plinth", (x, y0 + 0.04, z), (1.9, 0.08, 1.6), collide=False)
        # copper risers from the bushings to the busbar frame
        for k in (-1, 0, 1):
            p.tube("bronze", (x + k * 0.42, y0 + 2.32, z), (x + k * 0.42, y0 + 4.2, z), 0.025, n=5)
    # overhead busbar frame: three copper bars on insulators along x, out through the right wall bushings
    for s in (-1, 1):
        for x in (-2.6, 1.2, 5.0):
            p.box("metal", (x, y0 + 2.2, -2.6 + s * 1.0), (0.12, 4.4, 0.12))
    p.box("metal", (1.2, y0 + 4.45, -1.6), (8.0, 0.12, 0.12), collide=False)
    p.box("metal", (1.2, y0 + 4.45, -3.6), (8.0, 0.12, 0.12), collide=False)
    for k in (-1, 0, 1):
        z = -2.6 + k * 0.42
        p.tube("bronze", (-2.6, y0 + 4.2, z), (ix1 + 0.05, y0 + 4.2, z), 0.03, n=6)
        p.lathe("glaze", [(0.0, 0.0), (0.12, 0.0), (0.08, 0.06), (0.13, 0.12), (0.08, 0.18), (0.13, 0.24), (0.0, 0.3)],
                ix1 + 0.32, y0 + 4.05, z, n=10)
    # switchboard: a white marble-like panel on the left wall with knife switches and dials
    with p.fitting("switchboard"):
        p.box("white", (ix0 + 0.1, y0 + 1.6, -2.4), (0.12, 2.4, 3.6))
        for r_ in range(3):
            for c in range(5):
                zz = -3.8 + c * 0.7
                p.box("bronze", (ix0 + 0.2, y0 + 1.1 + r_ * 0.7, zz), (0.08, 0.28, 0.06), collide=False)
                if r_ == 2:
                    p.mb.add_cylinder("metal", 0.1, 0.1, 0.04, n_seg=12, center=(ix0 + 0.18, y0 + 2.55, zz), rot=rot_z(PI / 2))
        p.box("plank", (ix0 + 0.1, y0 + 0.2, -2.4), (0.3, 0.4, 3.6), collide=False)
    p.bench(ix0 + 1.3, -2.4, 1.6, 0.4, 0.45, ry=PI / 2)
    p.room("transformer_hall", ix0, iz0, ix1, iz1, y0, top - 0.02, fixtures=3)
    p.room("engineers_office", ix0, 1.3, -3.7, iz1, y0, top - 0.02, fixtures=1)
    # outdoor line gantry on the right with the town lines
    gx = W / 2 + 2.4
    with p.fitting("line gantry"):
        for z in (-4.0, -1.2):
            p.box("metal", (gx, 3.3, z), (0.24, 6.6, 0.24))
        p.box("metal", (gx, 6.4, -2.6), (0.3, 0.2, 3.6), collide=False)
        for k in (-1, 0, 1):
            z = -2.6 + k * 0.42 * 2.4
            p.lathe("glaze", [(0.0, 0.0), (0.12, 0.0), (0.08, 0.06), (0.13, 0.12), (0.08, 0.18), (0.13, 0.24), (0.0, 0.3)],
                    gx, 6.5, z, n=10)
            p.tube("bronze", (ix1 + 0.5, y0 + 4.2, -2.6 + k * 0.42), (gx, 6.75, z), 0.02, n=5)
            p.tube("bronze", (gx, 6.75, z), (gx + 3.0, 6.3, z), 0.02, n=5)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# YETI
# ----------------------------------------------------------------------------------------------------------------------
def soap_lamp(p: Piece, x, z, y=None, s=1.0):
    """A soapstone qulliq lamp: a half-moon dish on a stand."""
    y = p.y0 if y is None else y
    with p.fitting("soapstone lamp"):
        p.cyl("soap", x, y, z, 0.08 * s, 0.4 * s, n=6, collide=False)
        p.lathe("soap", [(0.0, 0.0), (0.26 * s, 0.02), (0.3 * s, 0.1 * s), (0.27 * s, 0.12 * s), (0.0, 0.06 * s)],
                x, y + 0.4 * s, z, n=10)
    p.fixture((x, y + 0.7 * s, z), kind="hearth", floor_y=p.y0, ceil_y=p.y0 + 3.0, rng=4.5, amp=0.6)


def dome_floor(p: Piece, r: float, role: str, cx=0.0, cz=0.0, y=0.06):
    p.lathe(role, [(r, 0.0), (r, y), (0.0, y)], cx, 0.0, cz, n=28)
    p._collide_box((cx, y / 2, cz), (r * 1.5, y, r * 1.5), None)
    p.y0 = y


def yt_trading_dome() -> Piece:
    p = piece("yt_trading_dome", "yeti", "shop", "yt_trading_dome", "Trading dome on the covered street",
              "yt_trading_dome", ["trading_dome", "shop"], 0.7, YT_SRC + "; plan yt_trading_dome",
              io_for("yeti", "shopkeepers and assistants", ["war_loot", "goldroot", "furs", "soapstone"],
                     ["trade_goods_sold", "tallies"], "trade_counter"))
    dm = Dome(7.0, 7.6, 0.45)
    ys, hw, tw = 3.0, 0.85, 0.42
    half = gap_half(dm, ys, hw + tw / 2)
    rin = cat_dome(p, 0.0, 0.0, dm, ys, gaps=[(0.0, half), (PI, half)], snow_from=4.2)
    dome_floor(p, rin, "frost")
    y = p.y0
    p.room("trading_floor", -rin * 0.62, -rin * 0.62, rin * 0.62, rin * 0.62, y, dm.Hi - 1.0, fixtures=2)
    entry(p, 0.0, 0.0, dm, +1, hw, tw, ys, 3.0, Opening(0.0, kind="door", w=1.3, h=2.6, inside=4.8, approach=2.4),
          "cold_porch")
    entry(p, 0.0, 0.0, dm, -1, hw, tw, ys, 1.6, Opening(0.0, kind="door", w=1.3, h=2.6, inside=3.4, approach=2.4),
          "street_passage")
    # the loot platform: a raised sleeping/display bench round the sides (two sectors, clear of both passages)
    for (t0, t1) in ((0.55, 2.35), (PI + 0.79, PI + 2.59)):
        p.lathe("slab", [(rin - 0.02, 0.0), (rin - 0.02, 0.55), (rin - 1.5, 0.55), (rin - 1.5, 0.0)], 0.0, 0.0, 0.0, n=10,
                theta0=t0, theta1=t1, smooth=True)
        p.lathe("fur", [(rin - 0.05, 0.57), (rin - 1.52, 0.57)], 0.0, 0.0, 0.0, n=10, theta0=t0, theta1=t1)
        for th in (t0, t1):
            sa, ca = math.sin(th), math.cos(th)
            p.quad("slab", [((rin - 0.02) * sa, 0.0, (rin - 0.02) * ca), ((rin - 1.5) * sa, 0.0, (rin - 1.5) * ca),
                            ((rin - 1.5) * sa, 0.55, (rin - 1.5) * ca), ((rin - 0.02) * sa, 0.55, (rin - 0.02) * ca)])
        for k in range(5):
            am = t0 + (t1 - t0) * (k + 0.5) / 5
            rm = rin - 0.76
            p._collide_box((rm * math.sin(am), 0.28, rm * math.cos(am)), (1.5, 0.56, (t1 - t0) / 5 * rm + 0.05), rot_y(am))
    # loot on the platforms: celadon jars, bronze vessels, lacquer chests, fur bales, goldroot bundles
    with p.fitting("war loot"):
        for k in range(7):
            a = 0.75 + k * 0.24
            rr = rin - 0.8
            x, z = rr * math.sin(a), rr * math.cos(a)
            if k % 3 == 0:
                p.lathe("glaze", [(0.0, 0.0), (0.16, 0.0), (0.24, 0.16), (0.2, 0.42), (0.09, 0.52), (0.11, 0.58),
                                  (0.0, 0.58)], x, 0.57, z, n=12)
            elif k % 3 == 1:
                p.lathe("bronze", [(0.0, 0.0), (0.2, 0.0), (0.26, 0.2), (0.18, 0.34), (0.22, 0.42), (0.0, 0.42)],
                        x, 0.57, z, n=12)
            else:
                p.box("band", (x, 0.57 + 0.22, z), (0.6, 0.44, 0.42), ry=a, chamfer=True)
        for k in range(6):
            a = PI + 0.95 + k * 0.27
            rr = rin - 0.8
            x, z = rr * math.sin(a), rr * math.cos(a)
            if k % 2 == 0:
                p.box("fur", (x, 0.57 + 0.2, z), (0.8, 0.4, 0.6), ry=a, chamfer=True)
            else:
                for j in range(5):
                    p.cyl("larch", x + 0.06 * (j - 2), 0.57, z, 0.035, 0.6, r_top=0.02, n=5, collide=False)
    # the trade counter facing the entry, tally bench, mass heater in the middle with its flue to the crown vent
    p.counter(-2.4, 2.4, 2.2, 0.6, 1.0, ry=PI / 4, role="slab", top_role="larch")
    p.bench(-3.2, 1.4, 1.6, 0.42, 0.45, ry=PI / 4)
    with p.fitting("mass heater"):
        p.box("slab", (0.0, y + 0.55, -0.6), (1.8, 1.1, 1.3))
        p.box("soap", (0.0, y + 1.13, -0.6), (1.9, 0.06, 1.4), collide=False)
        p.cyl("slab", 0.0, y + 1.1, -0.6, 0.2, dm.Hi - 1.2 - y, r_top=0.16, n=10)
    p.fixture((0.0, y + 1.4, 0.2), kind="hearth", floor_y=y, ceil_y=y + 3.5, rng=6.0, amp=0.7)
    soap_lamp(p, 3.2, 2.2)
    soap_lamp(p, -3.0, -3.0)
    with p.fitting("tally sticks rack"):
        p.rack(3.6, -1.0, 1.2, 1.6, ry=-PI / 2 + 0.3, hangs=None, n=3)
    p.rug(1.4, 1.6, 2.0, 1.4)
    # ice-lens windows in the upper shell
    for a in (PI / 2, -PI / 2, PI / 4, -3 * PI / 4):
        yy = 4.6
        r_o = dm.ro(yy) + 0.02
        p.mb.add_cylinder("frost", 0.32, 0.32, 0.06, n_seg=12, center=(r_o * math.sin(a), yy, r_o * math.cos(a)),
                          rot=rot_y(a) @ rot_x(PI / 2))
    return p


def yt_ice_fishing_shelter() -> Piece:
    p = piece("yt_ice_fishing_shelter", "yeti", "workshop", "yt_ice_fishing_shelter", "Ice-fishing shelter on the lake",
              "yt_ice_fishing_shelter", ["ice_fishing_shelter", "fishing_shelter"], 0.3, YT_SRC + "; plan yt_ice_fishing_shelter",
              io_for("yeti", "fishers", ["lines", "hooks", "bait", "lamp_oil"], ["char", "whitefish", "lake_trout"],
                     "fishing_hole"))
    dm = Dome(3.2, 4.1, 0.36)
    ys, hw, tw = 2.5, 0.6, 0.35
    half = gap_half(dm, ys, hw + tw / 2)
    rin = cat_dome(p, 0.0, 0.0, dm, ys, gaps=[(0.0, half)], role="snow", inner="pycrete", snow_from=None, vent=True)
    dome_floor(p, rin, "frost")
    y = p.y0
    p.room("fishing_shelter", -rin * 0.6, -rin * 0.6, rin * 0.6, rin * 0.6, y, dm.Hi - 0.5, fixtures=1)
    entry(p, 0.0, 0.0, dm, +1, hw, tw, ys, 2.2, Opening(0.0, kind="door", w=1.1, h=2.35, inside=3.6, approach=2.4),
          "entry_passage", snow=False, role="snow")
    # fishing holes in the ice with their rims, jigging sticks, stools
    for (x, z) in ((-0.9, -0.6), (0.9, -0.9)):
        with p.fitting("fishing hole"):
            p.cyl("liquid", x, y - 0.03, z, 0.3, 0.04, n=14, collide=False)
            p.lathe("frost", [(0.42, y), (0.42, y + 0.06), (0.3, y + 0.06), (0.3, y)], x, 0.0, z, n=14)
            p.tube("larch", (x + 0.5, y + 0.45, z + 0.5), (x + 0.05, y + 0.9, z + 0.05), 0.015, n=4)
            p.tube("hide", (x + 0.05, y + 0.9, z + 0.05), (x + 0.02, y + 0.02, z + 0.02), 0.004, n=3)
        with p.fitting("stool"):
            p.cyl("antler", x + 0.6, y, z + 0.6, 0.18, 0.42, r_top=0.2, n=8)
            p.cyl("fur", x + 0.6, y + 0.42, z + 0.6, 0.22, 0.05, n=8, collide=False)
    with p.fitting("catch"):
        for k in range(5):
            p.sphere("frost", (-1.6 + k * 0.22, y + 0.05, 0.9), 0.05, scale=(1.0, 0.6, 4.0), n=6)
    with p.fitting("net heap"):
        mound(p, 1.5, 0.6, 0.45, 0.16, role="hide", y=y, n=10)
    soap_lamp(p, 0.0, -1.9, s=0.9)
    # outside: fish drying rack and the snow-block windbreak, a sled
    with p.fitting("fish rack"):
        for x in (-3.6, -1.6):
            p.box("larch", (x, 1.0, 4.6), (0.12, 2.0, 0.12))
        p.tube("larch", (-3.8, 1.9, 4.6), (-1.4, 1.9, 4.6), 0.04, n=5)
        for k in range(7):
            x = -3.3 + k * 0.28
            p.box("frost", (x, 1.55, 4.6), (0.08, 0.6, 0.18), collide=False)
    with p.fitting("windbreak"):
        for k in range(6):
            a = -0.9 + k * 0.3
            x, z = 5.0 * math.sin(a + PI * 0.6), 5.0 * math.cos(a + PI * 0.6)
            for j in range(3):
                p.box("snow", (x, 0.25 + j * 0.5, z), (0.95, 0.48, 0.5), ry=a + PI * 0.6 + PI / 2)
    with p.fitting("sled"):
        p.box("larch", (3.0, 0.32, 2.6), (0.9, 0.08, 2.4))
        for sx in (-1, 1):
            p.box("antler", (3.0 + sx * 0.38, 0.12, 2.6), (0.08, 0.24, 2.6), collide=False)
    return p


def yt_winter_market_stall() -> Piece:
    io = io_for("yeti", "market traders", ["furs", "fish", "goldroot", "carvings"], ["sales", "tallies"], "stall_counter")
    p = from_template(K.trade_market_stall, "yt_winter_market_stall", "yeti", "yt_winter_market_stall", io,
                      "Winter market stall", w=4.2, d=3.4)
    y = p.y0
    w, d = 4.2, 3.4
    # furs on the counter, antler hooks with hanging goods, a brazier and snow drifts
    with p.fitting("furs on the counter"):
        for k in range(3):
            p.box("fur", (-1.0 + k * 0.9, y + 1.02, d / 2 - 0.62), (0.7, 0.06, 0.45), ry=0.05 * k, collide=False)
    with p.fitting("antler hooks"):
        for k in range(4):
            x = -1.3 + k * 0.85
            p.tube("antler", (x, y + 2.3, d / 2 + 0.25), (x + 0.1, y + 2.0, d / 2 + 0.45), 0.025, n=4)
            p.box("fur" if k % 2 else "frost", (x + 0.1, y + 1.75, d / 2 + 0.45), (0.12, 0.45, 0.1), collide=False)
    soap_lamp(p, 1.1, d / 2 - 0.55, y=y + 1.0, s=0.6)
    with p.fitting("brazier"):
        p.lathe("bronze", [(0.0, 0.55), (0.32, 0.6), (0.36, 0.85), (0.3, 0.88), (0.0, 0.7)], -1.6, 0.0, d / 2 + 2.0, n=12)
        for k in range(3):
            a = 2 * PI * k / 3
            p.tube("metal", (-1.6 + 0.3 * math.sin(a), 0.0, d / 2 + 2.0 + 0.3 * math.cos(a)), (-1.6, 0.6, d / 2 + 2.0), 0.02, n=4)
        p.sphere("liquid", (-1.6, 0.78, d / 2 + 2.0), 0.24, scale=(1, 0.3, 1), n=8)
    for (x, z, r_, h_) in ((-w / 2 - 0.5, 0.6, 0.7, 0.35), (-w / 2 - 0.4, -0.8, 0.6, 0.3), (w / 2 + 0.5, -0.3, 0.75, 0.4),
                           (1.4, -d / 2 - 0.5, 0.6, 0.3)):
        mound(p, x, z, r_, h_, role="snow", n=12)
    with p.fitting("goldroot bundles"):
        for k in range(4):
            p.cyl("larch", -1.3 + k * 0.08, y + 1.0, d / 2 - 0.9, 0.03, 0.5, r_top=0.015, n=5, collide=False)
    return p


def yt_roofed_mine() -> Piece:
    p = piece("yt_roofed_mine", "yeti", "workshop", "yt_roofed_mine", "Roofed mine over the shaft", "yt_roofed_mine",
              ["mine_head", "roofed_mine"], 0.4, YT_SRC + "; plan yt_roofed_mine (a kits/resources node, the pit roofed "
                                                          "like the tunnels)",
              io_for("yeti", "miners", ["larch_props", "lamp_oil", "rope", "tools"], ["ore", "spoil"], "shaft"))
    W, L = 7.0, 14.0
    ox0, oz0, ox1, oz1 = -W / 2, -L / 2, W / 2, L / 2
    t = 0.5
    p.box("slab", (0.0, 0.03, 0.0), (W - 0.2, 0.06, L - 0.2))
    p.y0 = 0.06
    y = p.y0
    ys = 2.4                       # snow-bank line; the vault springs at ys + 0.6 on the slab walls
    ix0, iz0, ix1, iz1 = walls(p, ox0, oz0, ox1, oz1, ys + 0.6 - y, sides={
        "front": [Opening(0.0, kind="gate", w=2.2, h=2.7)]}, t=t, role="slab", batter=0.0)
    top = p.roof_vault(ox0, oz0, ox1, oz1, ys + 0.6, axis="z", t=0.4, role="slab", fill_role="slab")
    _ = top
    # snow coat on the vault and banks along the sides (half buried)
    p.mb.add_lathe("snow", [(W / 2 + 0.08, oz0 + 0.3), (W / 2 + 0.08, oz1 - 0.2), (W / 2, oz1 - 0.2)], n_seg=12, axis="z",
                   smooth_radial=True, theta0=PI * 0.18, theta1=PI * 0.82, offset=(0.0, ys + 0.6, 0.0))
    for sx in (-1, 1):
        an_z = sx
        depth = (L - 0.6) if an_z > 0 else -(L - 0.6)
        p.prism("snow", [(0.0, 0.0), (2.0, 0.0), (0.0, ys + 0.5)], (sx * W / 2, 0.0, oz0 + 0.3), (sx, 0.0, 0.0),
                (0, 1, 0), depth)
    # partition: lamp room at the back
    zp = iz0 + 3.2
    part_x(p, zp, ix0, ix1, ys + 0.6 - y, doors=[(-1.2, dict(kind="door", w=1.1, h=2.3, approach=1.6, inside=1.6))],
           role="slab", t=0.3)
    ri = W / 2 - 0.4
    k = 12
    poly = [(-ri + 0.02, 0.0)] + [(-ri * math.cos(PI * i / k), ri * math.sin(PI * i / k) - 0.02) for i in range(1, k)] + \
           [(ri - 0.02, 0.0)]
    p.prism("slab", poly, (0.0, ys + 0.6, zp - 0.15), (1, 0, 0), (0, 1, 0), 0.3, collide=True)
    p.room("mine_hall", ix0, zp + 0.15, ix1, iz1, y, ys + 1.6, fixtures=2)
    # lamp room: lamp shelves, tool rack, oil jars
    p.shelves(ix0 + 0.2, iz0 + 1.6, 2.0, 0.35, 1.8, ry=PI / 2, goods="jars")
    p.rack(1.6, iz0 + 0.3, 1.8, 1.7, hangs=None, n=3)
    with p.fitting("picks and props"):
        for k in range(5):
            x = 0.9 + k * 0.35
            p.tube("larch", (x, y + 0.05, iz0 + 0.35), (x, y + 1.5, iz0 + 0.3), 0.03, n=4)
            p.box("metal", (x, y + 1.5, iz0 + 0.3), (0.05, 0.06, 0.5), collide=False)
    soap_lamp(p, 2.2, iz0 + 2.2, s=0.9)
    p.room("lamp_room", ix0, iz0, ix1, zp - 0.15, y, ys + 1.6, fixtures=1)
    # the shaft collar (larch-cribbed, the dark pit in it), the windlass over it
    sz = 0.0
    with p.fitting("shaft collar"):
        p.box("liquid", (0.0, y + 0.005, sz), (1.8, 0.01, 1.8), collide=False)
        for k in range(3):
            yy = y + 0.12 + k * 0.2
            p.box("larch", (0.0, yy, sz - 1.0), (2.2, 0.2, 0.2))
            p.box("larch", (0.0, yy, sz + 1.0), (2.2, 0.2, 0.2))
            p.box("larch", (-1.0, yy, sz), (0.2, 0.2, 1.8))
            p.box("larch", (1.0, yy, sz), (0.2, 0.2, 1.8))
        p.ladder(0.6, sz - 0.75, y - 0.0, y + 0.7, ry=0.0)
    with p.fitting("windlass"):
        for sx in (-1, 1):
            p.box("larch", (sx * 1.25, y + 0.75, sz), (0.2, 1.5, 0.3))
        p.mb.add_cylinder("larch", 0.18, 0.18, 2.3, n_seg=12, center=(0.0, y + 1.35, sz), rot=rot_z(PI / 2))
        p.tube("metal", (1.35, y + 1.35, sz), (1.55, y + 1.35, sz), 0.03, n=4)
        p.tube("metal", (1.55, y + 1.35, sz), (1.55, y + 1.0, sz + 0.2), 0.03, n=4)
        p.tube("hide", (0.0, y + 1.17, sz), (0.0, y + 0.3, sz), 0.015, n=4)
        p.lathe("larch", [(0.0, 0.0), (0.22, 0.0), (0.26, 0.4), (0.0, 0.4)], 0.0, y + 0.3, sz + 0.0, n=10)
    # ore sledges and the ore heap by the gate
    with p.fitting("ore sledge"):
        for k, x in enumerate((-2.0, 2.0)):
            p.box("larch", (x, y + 0.3, 3.0), (0.9, 0.1, 2.0))
            for sx in (-1, 1):
                p.box("antler", (x + sx * 0.38, y + 0.12, 3.0), (0.08, 0.24, 2.2), collide=False)
            p.sphere("rock" if "rock" in p.mats else "slab", (x, y + 0.45, 3.0), 0.35, scale=(1.0, 0.6, 2.0), n=8)
            p._collide_box((x, y + 0.35, 3.0), (0.9, 0.7, 2.2), None)
    mound(p, -2.1, 1.6, 0.8, 0.6, role="slab", y=y, n=12)
    soap_lamp(p, 2.3, 0.6)
    return p


# ----------------------------------------------------------------------------------------------------------------------
def build() -> list:
    return [yu_prayer_hall(), yu_wayside_shrine(), yu_funerary_court(), yu_power_substation(), yu_barracks(),
            yu_bakery(), yu_butcher(), yu_tannery(), yu_warehouse(), yu_mill(), yu_dairy(), yu_orchard(), yu_mine_head(),
            yu_quarry(), yt_trading_dome(), yt_ice_fishing_shelter(), yt_winter_market_stall(), yt_roofed_mine()]


NEED_ROOMS = {
    "yu_prayer_hall": ("prayer_hall", "mihrab_niche"),
    "yu_wayside_shrine": ("sanctum",),
    "yu_funerary_court": ("chapel", "court"),
    "yu_power_substation": ("transformer_hall", "engineers_office"),
    "yu_barracks": ("dormitory", "sentry_post"),
    "yu_bakery": ("bakehouse", "shop", "proving_alcove"),
    "yu_butcher": ("cutting_room", "shop", "slaughter_yard"),
    "yu_tannery": ("beam_house", "yard"),
    "yu_warehouse": ("bay", "weigh_bay"),
    "yu_mill": ("mill_floor",),
    "yu_dairy": ("churn_room", "cheese_room", "byre"),
    "yu_orchard": ("packing_shed", "press_room", "drying_terrace"),
    "yu_mine_head": ("winding_house", "sorting_floor"),
    "yu_quarry": ("quarry_floor", "tool_shed"),
    "yt_trading_dome": ("trading_floor", "cold_porch", "street_passage"),
    "yt_ice_fishing_shelter": ("fishing_shelter", "entry_passage"),
    "yt_winter_market_stall": ("stall",),
    "yt_roofed_mine": ("mine_hall", "lamp_room"),
}


def check(pieces, meta_path: Path) -> None:
    doc = json.loads(meta_path.read_text(encoding="utf-8"))
    for p in pieces:
        pm = doc["prototypes"][f"{p.key}#0"]
        doors = [x for x in pm["lighting"]["portals"] if x["kind"] == "door"]
        assert len(doors) >= 1, f"{p.key}: no door"
        for d_ in doors:
            assert d_["h"] >= 2.2 - 1e-3, f"{p.key}: door {d_['id']} only {d_['h']} m"
            assert d_["w"] >= 0.9, f"{p.key}: door {d_['id']} only {d_['w']} m wide"
        assert pm["tris"] <= 40000, f"{p.key}: {pm['tris']} tris"
        assert abs(pm["lighting"]["bounds"][1]) < 0.005
        names = {r["name"] for r in pm["rooms"]}
        for need in NEED_ROOMS[p.key]:
            assert need in names, f"{p.key}: no {need} room"
        assert pm["native"] and pm["venue"] == p.venue and pm.get("io", {}).get("inputs"), p.key
        assert not pm.get("laneDropped"), f"{p.key}: fittings dropped from door lanes {pm.get('laneDropped')}"
        print(f"  ok {p.key} ({pm['culture']}, {pm['venue']}): {pm['w']}x{pm['d']}x{pm['h']} m, {pm['tris']} tris, "
              f"{len(doors)} doors, {len(names)} rooms, lane moves {len(pm.get('laneMoved', []))}")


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
    glb, meta = K.write_pack("trades-yuni-yeti", ps, title="Trades: Yuni prayer hall, shrine, funerary court, "
                                                           "substation, barracks and trades; Yeti trading dome, "
                                                           "ice-fishing shelter, market stall, roofed mine",
                             culture="mixed")
    check(ps, meta)
    print("trades-yuni-yeti OK")
