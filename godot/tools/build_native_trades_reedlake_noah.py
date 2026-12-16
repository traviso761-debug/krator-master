#!/usr/bin/env python3
"""
godot/tools/build_native_trades_reedlake_noah.py -- the `trades-reedlake-noah` native building pack: the everyday trade
buildings the Reed Lake (settlements/reedlake) and Noah's Regret (settlements/noahs-regret) kits lack (Godot-native, 1K
PBR, enterable, placeable through KratorMultikitCity like any kit piece).

Source: KIT-RIDE-ALONG-BUILDINGS.md s5 Wave 3 no. 4 (reedlake: 13 pieces) and no. 5 (noahs-regret: 12 pieces; the port
half of no. 5 is another pack's). Every piece carries `io` from its culture's *_TRADES row (RL_TRADES in
settlements/reedlake/src/82-rl-trades.js, NR_TRADES in settlements/noahs-regret/src/63-nr-trades.js): the row's keys, note
and gap ride along as io.tradesKeys / tradesNote / tradesGap. None of the 25 existed before this pack (no kit key, no
*_TRADES mapping to a drawn piece, no native pack).

Reed Lake (Uros-style floating reed islands: every piece stands on its own pad of piled reed with a bundled edge and
eucalyptus anchor poles; reed-layer walls with bundle corner posts and rails, steep totora thatch gables (52 degrees) with
ridge bundles, tied topknot finials and an eave fringe, mat awnings on bundle poles over the doors; fire only on clay
platforms; no stone but the traded quern):
  rl_bake_hut       flour store, mortar, kneading table -> clay ovens and griddle under an open oven shelter -> counter
  rl_smoke_butcher  catch baskets, gutting/plucking table, salt trough -> clay-daubed smoke room (fire pit, fish racks,
                    fowl rail) -> sale counter at the shuttered window
  rl_brew_hut       maize sacks, malting mats, mortar -> boiling pots on a clay platform -> cooling trough -> fermenting
                    urns -> serving board; the red chicha flag on its pole at the door
  rl_tannery_isle   a hide island away from the houses: soak pits -> beam house (fleshing beams) -> bark tan pits ->
                    stretching frames; reed screens
  rl_boatyard_isle  reed sheaves in stooks -> binding trestle -> totora boat on the stocks under an open shed -> the
                    finished boat at the landing; tool and rope store
  rl_shop_isle      shop hut: counter behind the shuttered window, basket/jar shelves, mat rolls, back store
  rl_market_raft    a floating raft of totora bundles: stall canopy with counter, sellers' mats, baskets, punt pole
  rl_lore_school    a mudhif (reed-arch hall): the lore keeper's dais, benches, knotted-cord racks, story mats, a clay
                    model of the lake
  rl_healer_hut     herb room (drying racks, gourd shelves, mortar table, decoction fire) -> ward of reed cots
  rl_dairy_shed     pen -> milking byre (mangers, stools) -> dairy hut (cooling trough, setting pans, churns, cheese)
  rl_ferry_stage    the kernel's ferry stage on eucalyptus piles, a reed fare booth, a totora ferry boat alongside
  rl_dye_yard       stock hut (dyestuffs, mordant jars) -> mordant and dye pots on a clay platform -> rinse trough ->
                    drying racks -> bales
  rl_mill           grain sacks -> quern millstones turned by a sweep pole on a hurst -> rocker stone -> sieves -> meal
Noah's Regret (pirate-built on the beach under the grounded Ancient arcology: walls of salvaged white Ancient panels,
tarred timber corner posts, rusted corrugated lean-to roofs, rust-plate patches, old sails as awnings, oil drums, Bloody
Ruephus's blood-red jack on a pole):
  nr_rum_still      ranjrum (CONTINENTAL-SCOPE #20): cane yard -> three-roller cane mill on a capstan sweep -> copper
                    boiling bench (flue) -> fermenting tuns -> pot still (flue) -> cask store; bagasse heap
  nr_slipway_yard   the kernel's boatyard: slipway and hull on the stocks under a corrugated shed, capstan, steam box,
                    pitch kettle, loft store
  nr_forge          scrap Ancient steel pile -> cutting bench and vice -> forge (flue) -> grindstone -> cutlass rack
  nr_bakery_galley  ship's biscuit: flour store -> dough trough -> biscuit brake -> docking table -> two steel ovens
                    (flues) -> cooling rack -> biscuit casks -> sale hatch
  nr_smokehouse     butchery (block, brine barrels, joints rail) -> smoke chamber (fire pit, ham and fish rails, cowl)
  nr_tannery        the kernel's tannery: beam house with fleshing beams, pits in salvaged tanks, drum soaks, bark heap
  nr_watch_house    duty room, lock-up cell, stair to the bunk room; bell gallows at the door
  nr_beacon_room    keeper's room and oil store, stair to the lamp room, ladder and hatch to the beacon lantern on the
                    railed roof
  nr_fish_dock      the kernel's fish dock: gutting shed, fish racks, net reel, davit, salt barrels
  nr_granary_mill   mill floor (a salvaged ship's capstan drives the millstones through a lay shaft) -> meal sacks ->
                    sifting table; stair to the granary loft (grain bins, hoist)
  nr_ferry_stage    the kernel's ferry stage floated on oil drums: fare booth, ferry bell, a rowing punt alongside
  nr_reading_room   reading tables, book presses, the master's dais and lectern, a binnacle and wheel for teaching
                    navigation; chart room (chart table, chart pigeonholes, globe)

Run:  python godot/tools/build_native_trades_reedlake_noah.py          (writes the pack + merges the manifest entry)
      python godot/tools/build_native_trades_reedlake_noah.py --dry    (compile only: sizes, tris, doors, lane moves)
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _native_building_kit import Opening, Piece, style  # noqa: E402

PI = math.pi
RL, NR = "reedlake", "noahs-regret"
K.OWN_LAMP_CULTURES.add(RL)      # lamps(p) hangs Reed Lake's clay lamps over the room fixtures itself
KRA = "KIT-RIDE-ALONG-BUILDINGS.md"
SRC = {RL: f"{KRA} s5 Wave 3 no. 4 (settlements/reedlake, RL_TRADES gaps)",
       NR: f"{KRA} s5 Wave 3 no. 5 (settlements/noahs-regret, NR_TRADES gaps)"}

# extra material roles, one texture set per culture shared by all its pieces: (lib, tint, keep, tile, rough_bias, metal, res)
EXTRA = {
    RL: {"mat": ("reed.mat.woven", (0.86, 0.76, 0.52), 0.7, 1.2, 0.0, 0.0, 512),
         "rope": ("fibre.rope.twist", (0.74, 0.64, 0.46), 0.7, 0.6, 0.0, 0.0, 512),
         "pot": ("ceramic.terracotta", (0.74, 0.48, 0.34), 0.7, 1.0, 0.0, 0.0, 512),
         "lattice": ("fibre.bamboo.lattice", (0.84, 0.74, 0.50), 0.7, 1.2, 0.0, 0.0, 512),
         "stone": ("rock.basalt.vesicular", (0.52, 0.52, 0.54), 0.8, 1.2, 0.0, 0.0, 512)},
    NR: {"roof": ("metal.corrugated.rusty", (0.82, 0.76, 0.70), 0.7, 1.6, 0.0, 0.35, 1024),
         "rust": ("metal.rust.plate", (0.72, 0.54, 0.42), 0.7, 1.2, 0.0, 0.4, 512),
         "sail": ("cloth.canvas.sail", K._hex("D8CCB0"), 0.7, 2.0, 0.0, 0.0, 512),
         "sailR": ("cloth.canvas.sail", K._hex("9A2A22"), 0.45, 2.0, 0.0, 0.0, 512),
         "rope": ("fibre.rope", (0.70, 0.60, 0.44), 0.7, 0.6, 0.0, 0.0, 512),
         "stone": ("stone.cut.b", (0.70, 0.68, 0.64), 0.75, 1.2, 0.0, 0.0, 512)},
}


def add_mats(p: Piece) -> None:
    for role, (lib, tint, keep, tile, rb, met, res) in EXTRA[p.culture].items():
        assert K.lib_ok(lib), lib
        p.add_mat(role, K._spec_from(p.culture, role, K._m(lib, tint, keep, tile, rb=rb, met=met, res=res)))


def io(culture: str, form: str, trade: str, ruling=None, **extra) -> dict:
    """The kernel's TRADE_IO default for the form, with the culture's own *_TRADES row for the census trade (looked up
    here by the table's own trade name: the kernel's census names for dairy / mill / market differ from these rows)."""
    if form in K.TRADE_IO:
        d = K.trade_io(culture, form, ruling)
    else:                               # a form the kernel has no default for (the beacon): io comes all from extra
        d = {"ruling": ruling, "inputs": [], "outputs": [], "station": ""}
    for k in ("tradesTable", "tradesKeys", "tradesNote", "tradesGap"):
        d.pop(k, None)
    d["trade"] = trade
    row = K.trades_row(culture, trade)
    assert row, (culture, trade)
    d["tradesTable"], d["tradesKeys"] = row["table"], row["keys"]
    for k, f in (("note", "tradesNote"), ("gap", "tradesGap"), ("na", "tradesNa")):
        if row.get(k):
            d[f] = row[k]
    if not ruling:
        tbl = "RL_TRADES" if culture == RL else "NR_TRADES"
        d["ruling"] = f"{KRA} Wave 3 no. {4 if culture == RL else 5}; {tbl} '{trade}' gap"
    d.update(extra)
    return d


def st_rl(**kw):
    return style(RL, pitch_deg=52.0, overhang=0.6, **kw)


def st_nr(**kw):
    base = dict(roof="shed", pitch_deg=20.0, overhang=0.45, parapet_h=0.0, cornice=False, ornament="",
                window=(1.0, 1.0, 1.1, False))
    base.update(kw)
    return style(NR, **base)


def new(key, culture, venue, name, form, trade, st=None, **io_kw) -> Piece:
    st = st or (st_rl() if culture == RL else st_nr())
    p = Piece(key, st, venue, f"{SRC[culture]}; trade '{trade}'", name=name, family=form, types=[venue, form])
    add_mats(p)
    p.io = io(culture, form, trade, **io_kw)
    return p


def tpl(fn, key, culture, venue_name, form, trade, **kw) -> Piece:
    """A kernel trade template in the culture's style, its io replaced by the culture's own row."""
    io_kw = kw.pop("io_kw", {})
    st = kw.pop("style", None) or (st_rl() if culture == RL else st_nr())
    p = fn(key, culture, style=st, name=venue_name, source=f"{SRC[culture]}; trade '{trade}'", **kw)
    add_mats(p)
    p.io = io(culture, form, trade, **io_kw)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# shared small pieces
# ----------------------------------------------------------------------------------------------------------------------
def at_rot(x, y, z, ry):
    R = K.rot_y(ry)

    def f(lx, ly, lz):
        q = R @ np.array([lx, ly, lz])
        return (x + q[0], y + q[1], z + q[2])
    return f


def jar(p: Piece, x, z, r=0.32, h=0.85, y=None, role="pot", liquid="liquid", lid=None):
    """A big bellied clay jar/urn, open at the top with its liquor (or a mat lid)."""
    y = p._y(y)
    with p.fitting("jar"):
        p.lathe(role, [(0.0, 0.0), (r * 0.55, 0.0), (r * 0.92, h * 0.28), (r, h * 0.52), (r * 0.8, h * 0.82),
                       (r * 0.48, h * 0.93), (r * 0.52, h), (r * 0.44, h)], x, y, z, n=14)
        if lid:
            p.cyl(lid, x, y + h - 0.01, z, r * 0.56, 0.04, n=12, collide=False)
        elif liquid:
            p.cyl(liquid, x, y + h * 0.86, z, r * 0.5, 0.02, n=12, collide=False)
        p._collide_box((x, y + h / 2, z), (2 * r, h, 2 * r), None)


def basket(p: Piece, x, z, r=0.28, h=0.3, y=None, fill="earth", role="mat"):
    y = p._y(y)
    with p.fitting("basket"):
        p.lathe(role, [(0.0, 0.0), (r * 0.75, 0.0), (r, h), (r * 0.96, h)], x, y, z, n=12)
        if fill:
            p.cyl(fill, x, y + h * 0.7, z, r * 0.9, 0.03, n=12, collide=False)
        p._collide_box((x, y + h / 2, z), (2 * r, h, 2 * r), None)


def mortar(p: Piece, x, z, y=None, role="timber"):
    y = p._y(y)
    with p.fitting("mortar"):
        p.lathe(role, [(0.0, 0.0), (0.2, 0.0), (0.24, 0.35), (0.2, 0.62), (0.16, 0.62), (0.15, 0.45), (0.0, 0.45)], x, y, z, n=12)
        p.tube(role, (x + 0.05, y + 0.45, z), (x + 0.22, y + 1.35, z + 0.08), 0.04, n=6)
        p._collide_box((x, y + 0.31, z), (0.48, 0.62, 0.48), None)


def log_trough(p: Piece, x, z, w=1.6, ry=0.0, y=None, role="timber"):
    """A hollowed log / plank trough with water (for cultures without masonry)."""
    y = p._y(y)
    f = at_rot(x, y, z, ry)
    with p.fitting("trough"):
        p.box(role, f(0, 0.08, 0), (w, 0.16, 0.56), ry=ry)
        for s in (-1, 1):
            p.box(role, f(0, 0.3, s * 0.24), (w, 0.44, 0.08), ry=ry, collide=False)
            p.box(role, f(s * (w / 2 - 0.04), 0.3, 0), (0.08, 0.44, 0.4), ry=ry, collide=False)
        p.box("liquid", f(0, 0.42, 0), (w - 0.16, 0.02, 0.4), ry=ry, collide=False)
        p._collide_box(f(0, 0.26, 0), (w, 0.52, 0.56) if abs(math.sin(ry)) < 0.5 else (0.56, 0.52, w), None)


def quern_mill(p: Piece, x, z, r=0.62, y=None, sweep=1.9, hurst_role="timber"):
    """Millstones on a timber hurst (the kernel's millstones draw the stones in 'trim'; these use the 'stone' role),
    hopper and spout, and a sweep pole through the runner stone's rynd for people to push round."""
    y = p._y(y)
    with p.fitting("millstones"):
        p.box(hurst_role, (x, y + 0.4, z), (2 * r + 0.5, 0.8, 2 * r + 0.5))
        p.cyl("stone", x, y + 0.8, z, r, 0.18, n=18, collide=False)
        p.cyl("stone", x, y + 0.98, z, r, 0.2, n=18, collide=False)
        p.cyl("plank", x, y + 1.18, z, r + 0.05, 0.05, n=18, collide=False)
        p.lathe("plank", [(0.07, 0.0), (0.34, 0.42), (0.32, 0.42), (0.05, 0.02)], x, y + 1.3, z, n=4, smooth=False)
        for s in (-1, 1):
            p.box("timber", (x + s * 0.36, y + 1.42, z), (0.06, 0.5, 0.06), collide=False)
        p.tube("plank", (x, y + 0.76, z + r + 0.2), (x, y + 0.45, z + r + 0.55), 0.06, n=4)
        if sweep:
            p.tube("timber", (x - sweep, y + 1.1, z), (x + sweep, y + 1.1, z), 0.05, n=6)
            for s in (-1, 1):
                p.tube("timber", (x + s * sweep, y + 0.95, z), (x + s * sweep, y + 1.25, z), 0.045, n=6)
        p._collide_box((x, y + 0.6, z), (2 * r + 0.5, 1.2, 2 * r + 0.5), None)


def heap(p: Piece, x, z, rr, role, y=0.0):
    with p.fitting("heap"):
        p.lathe(role, [(rr, 0.0), (rr * 0.92, rr * 0.22), (rr * 0.66, rr * 0.44), (rr * 0.3, rr * 0.56), (0.0, rr * 0.6)],
                x, y, z, n=12)
        p._collide_box((x, y + rr * 0.27, z), (rr * 1.6, rr * 0.55, rr * 1.6), None)


# ----------------------------------------------------------------------------------------------------------------------
# REED LAKE helpers
# ----------------------------------------------------------------------------------------------------------------------
def rl_island(p: Piece, rx, rz, cx=0.0, cz=0.0, h=0.2, n=32, anchors=(1.25 * PI, -0.25 * PI)):
    """The piece's own reed pad: an elliptical mat of piled reed (y 0..h) with a bundled edge roll and eucalyptus
    anchor poles leaning off its edge (hnRLPad's look); colliders as strips."""
    poly = [(cx + rx * math.cos(TAUk), -(cz + rz * math.sin(TAUk))) for TAUk in np.linspace(0.0, 2 * PI, n, endpoint=False)]
    p.prism("plinth", poly, (0.0, 0.0, 0.0), (1, 0, 0), (0, 0, -1), h)
    pts = [(cx + (rx + 0.04) * math.cos(a), h - 0.05, cz + (rz + 0.04) * math.sin(a)) for a in np.linspace(0.0, 2 * PI, n + 1)]
    for a_, b_ in zip(pts[:-1], pts[1:]):
        p.mb.add_tube_between("trim", a_, b_, 0.1, 0.1, n_seg=6, caps=False)
    for k in range(5):
        z0_ = -rz + 2 * rz * k / 5
        z1_ = -rz + 2 * rz * (k + 1) / 5
        zm = max(abs(z0_), abs(z1_))
        hw = rx * math.sqrt(max(0.0, 1 - (zm / rz) ** 2)) if zm < rz else 0.0
        hw = max(hw, rx * 0.3)
        p._collide_box((cx, h / 2, cz + (z0_ + z1_) / 2), (2 * hw, h, z1_ - z0_), None)
    for a in anchors:
        ex, ez = cx + (rx + 0.7) * math.cos(a), cz + (rz + 0.7) * math.sin(a)
        p.tube("timber", (ex, 0.0, ez), (ex + 0.5 * math.cos(a), 3.0, ez + 0.5 * math.sin(a)), 0.07, n=6)
        sx, sz = cx + (rx - 1.0) * math.cos(a), cz + (rz - 1.0) * math.sin(a)
        p.cyl("timber", sx, h, sz, 0.05, 0.45, n=6, collide=False)
        p.tube("rope", (ex + 0.38 * math.cos(a), 2.3, ez + 0.38 * math.sin(a)), (sx, h + 0.42, sz), 0.02, n=4)


def rl_fringe(p: Piece, a, b, y):
    """A fringe of loose reed ends hanging under an eave edge from a to b ((x, z) at the eave line)."""
    dx, dz = b[0] - a[0], b[1] - a[1]
    L = math.hypot(dx, dz)
    nx_, nz_ = dz / L, -dx / L          # outward guess; flipped below so it leans away from the piece centre
    mx, mz = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
    if nx_ * mx + nz_ * mz < 0:
        nx_, nz_ = -nx_, -nz_
    o = 0.1
    p.quad("thatch", [(a[0], y + 0.04, a[1]), (b[0], y + 0.04, b[1]),
                      (b[0] + nx_ * o, y - 0.4, b[1] + nz_ * o), (a[0] + nx_ * o, y - 0.4, a[1] + nz_ * o)])


def rl_roof(p: Piece, x0, z0, x1, z1, top, axis="z", pitch=52.0, oh=0.6, fill=(True, True), wall_t=None, fringe=True,
            gable_role="wall"):
    """A steep totora thatch gable (role thatch: no walk boxes) with a ridge bundle, tied topknot finials at the ridge
    ends and a fringe along both eaves. Returns the ridge height."""
    yr = p.roof_gable(x0, z0, x1, z1, top, pitch=pitch, axis=axis, overhang=oh, t=0.22, role="thatch", ridge_role="trim",
                      gable_role=gable_role, fill=fill, wall_t=wall_t)
    pr = math.radians(pitch)
    yb = yr + 0.22 / math.cos(pr) + 0.1
    ye = top - oh * math.tan(pr)
    if axis == "z":
        cx = (x0 + x1) / 2
        ends = [(cx, z0 - oh - 0.25), (cx, z1 + oh + 0.25)]
        p.tube("trim", (cx, yb, ends[0][1]), (cx, yb, ends[1][1]), 0.11, n=8)
        eaves = [((x0 - oh, z0 - oh), (x0 - oh, z1 + oh)), ((x1 + oh, z0 - oh), (x1 + oh, z1 + oh))]
        dirs = [(0, -1), (0, 1)]
    else:
        cz = (z0 + z1) / 2
        ends = [(x0 - oh - 0.25, cz), (x1 + oh + 0.25, cz)]
        p.tube("trim", (ends[0][0], yb, cz), (ends[1][0], yb, cz), 0.11, n=8)
        eaves = [((x0 - oh, z0 - oh), (x1 + oh, z0 - oh)), ((x0 - oh, z1 + oh), (x1 + oh, z1 + oh))]
        dirs = [(-1, 0), (1, 0)]
    for (ex, ez), (dx, dz) in zip(ends, dirs):
        for k in range(6):
            a = k / 6 * 2 * PI
            p.tube("trim", (ex, yb - 0.05, ez), (ex + 0.3 * math.cos(a) + dx * 0.15, yb + 0.6, ez + 0.3 * math.sin(a) + dz * 0.15),
                   0.035, n=4)
        p.cyl("rope", ex, yb - 0.12, ez, 0.13, 0.12, n=8, collide=False)
    if fringe:
        for a, b in eaves:
            rl_fringe(p, a, b, ye)
    return yr


def rl_hut(p: Piece, x0, z0, x1, z1, h, sides=None, axis="z", y0=None, pitch=52.0, oh=0.6, room=None, fixtures=1,
           slab=True, skip=()):
    """A reed hut on the walls' OUTER rectangle: a floor slab of reed (mat floor), reed-layer walls with the openings,
    bundle corner posts and rails (no lower rail across a doorway), the thatch roof. Returns (ix0, iz0, ix1, iz1, top,
    ridge)."""
    t = p.style.wall_t
    if slab:
        p.ground_slab(x0 - 0.1, z0 - 0.1, x1 + 0.1, z1 + 0.1)
    base = p.y0 if y0 is None else y0
    sides = sides or {}
    p.rect_walls(x0 + t / 2, z0 + t / 2, x1 - t / 2, z1 - t / 2, h, sides=sides, batter=0.0, y0=y0, skip=skip)
    top = base + h
    for (x, z) in ((x0, z0), (x1, z0), (x0, z1), (x1, z1)):
        p.cyl("trim", x, 0.0, z, 0.1, top + 0.12, n=8, collide=False)
    oo = 0.07
    runs = {"front": ((x0, z1 + oo), (x1, z1 + oo)), "back": ((x0, z0 - oo), (x1, z0 - oo)),
            "left": ((x0 - oo, z0), (x0 - oo, z1)), "right": ((x1 + oo, z0), (x1 + oo, z1))}
    for side, (a, b) in runs.items():
        if side in skip:
            continue
        ys = [top - 0.16]
        if not any(o.kind in ("door", "gate", "arch", "hole") for o in sides.get(side, ())):
            ys.append(base + 0.18)
        for yy in ys:
            p.tube("trim", (a[0], yy, a[1]), (b[0], yy, b[1]), 0.06, n=6)
    yr = rl_roof(p, x0, z0, x1, z1, top, axis=axis, pitch=pitch, oh=oh)
    if room:
        p.room(room, x0 + t, z0 + t, x1 - t, z1 - t, base, top - 0.02, fixtures=fixtures)
    return (x0 + t, z0 + t, x1 - t, z1 - t, top, yr)


def rl_awning(p: Piece, x, z_face, y, w=1.7, depth=1.05, side=1):
    """A reed mat awning over a door on two bundle poles (side=+1: a +z face, -1: a -z face)."""
    zo = z_face + side * 0.05
    zf = z_face + side * depth
    p.quad("mat", [(x - w / 2, y, zo), (x + w / 2, y, zo), (x + w / 2, y - 0.38, zf), (x - w / 2, y - 0.38, zf)])
    for s in (-1, 1):
        p.tube("trim", (x + s * (w / 2 - 0.04), 0.0, zf), (x + s * (w / 2 - 0.04), y - 0.36, zf), 0.045, n=6)


def rl_awning_x(p: Piece, x_face, z, y, w=1.7, depth=1.05, side=1):
    """The same on a +x (side=1) or -x face."""
    xo = x_face + side * 0.05
    xf = x_face + side * depth
    p.quad("mat", [(xo, y, z - w / 2), (xo, y, z + w / 2), (xf, y - 0.38, z + w / 2), (xf, y - 0.38, z - w / 2)])
    for s in (-1, 1):
        p.tube("trim", (xf, 0.0, z + s * (w / 2 - 0.04)), (xf, y - 0.36, z + s * (w / 2 - 0.04)), 0.045, n=6)


def rl_shelter(p: Piece, x0, z0, x1, z1, h, axis="x", y=0.0, nx=2, nz=2, pitch=45.0, room=None):
    """An open thatch shelter on bundle posts with bundle wall-plates (the reed weaver's shed)."""
    for i in range(nx + 1):
        for j in range(nz + 1):
            if 0 < i < nx and 0 < j < nz:
                continue
            x = x0 + (x1 - x0) * i / nx
            z = z0 + (z1 - z0) * j / nz
            p.cyl("trim", x, y, z, 0.13, h + 0.05, n=8)
    for zz in (z0, z1):
        p.tube("trim", (x0 - 0.15, y + h - 0.05, zz), (x1 + 0.15, y + h - 0.05, zz), 0.12, n=6)
    for xx in (x0, x1):
        p.tube("trim", (xx, y + h - 0.05, z0 - 0.15), (xx, y + h - 0.05, z1 + 0.15), 0.12, n=6)
    yr = rl_roof(p, x0 - 0.12, z0 - 0.12, x1 + 0.12, z1 + 0.12, y + h, axis=axis, pitch=pitch, fill=(False, False),
                 wall_t=0.24, gable_role="trim")
    if room:
        p.room(room, x0, z0, x1, z1, y, y + h, enclosed=False, fixtures=1)
    return yr


def clay_fire(p: Piece, x, z, w=1.0, d=0.8, y=None, ry=0.0):
    """A fire on a raised clay platform (fire is never laid straight on the reed): clay slab, fire-dogs, embers,
    split eucalyptus."""
    y = p._y(y)
    f = at_rot(x, y, z, ry)
    with p.fitting("clay hearth"):
        p.box("earth", f(0, 0.14, 0), (w, 0.28, d), ry=ry, chamfer=True)
        for s in (-1, 1):
            p.box("earth", f(s * w * 0.3, 0.38, 0), (0.18, 0.2, d * 0.7), ry=ry, chamfer=True, collide=False)
        p.box("liquid", f(0, 0.29, 0), (w * 0.4, 0.02, d * 0.5), ry=ry, collide=False)
        for k in range(3):
            p.tube("timber", f(-w * 0.25, 0.31, -d * 0.2 + k * d * 0.2), f(w * 0.25, 0.35, -d * 0.15 + k * d * 0.15), 0.035, n=5)
    p.fixture((x, y + 0.6, z), kind="hearth", floor_y=y, ceil_y=y + 2.5, rng=4.0, amp=0.6)


def clay_oven(p: Piece, x, z, r=0.85, y=None, ry=0.0):
    """A domed clay bread oven on a clay base, mouth facing local +z."""
    y = p._y(y)
    f = at_rot(x, y, z, ry)
    with p.fitting("clay oven"):
        p.cyl("earth", x, y, z, r + 0.12, 0.42, n=16)
        p.lathe("earth", [(r, 0.0), (r * 0.97, r * 0.35), (r * 0.82, r * 0.68), (r * 0.55, r * 0.9), (r * 0.22, r * 1.0),
                          (r * 0.12, r * 1.03), (0.0, r * 1.03)], x, y + 0.42, z, n=18)
        p.box("liquid", f(0, 0.42 + 0.22, r * 0.9), (0.46, 0.4, 0.14), ry=ry, collide=False)
        p.box("earth", f(0, 0.4, r + 0.18), (0.6, 0.06, 0.3), ry=ry, collide=False)
        p.cyl("earth", x, y + 0.42 + r * 1.0, z, 0.09, 0.14, n=8, collide=False)
        p._collide_box((x, y + (0.42 + r) / 2, z), (2 * r + 0.24, 0.42 + r, 2 * r + 0.24), None)
    p.fixture(f(0, 0.7, r + 0.4), kind="hearth", floor_y=y, ceil_y=y + 2.6, rng=4.0, amp=0.6)


def reed_stack(p: Piece, x, z, L=2.4, n=3, ry=0.0, y=None, r=0.11):
    """Cut reed bundles lying stacked (a pyramid of n courses)."""
    y = p._y(y)
    f = at_rot(x, y, z, ry)
    with p.fitting("reed stack"):
        for c in range(n):
            m = n - c
            for i in range(m):
                lz = (i - (m - 1) / 2) * 2 * r
                p.tube("trim", f(-L / 2, r + c * r * 1.7, lz), f(L / 2, r + c * r * 1.7, lz), r, n=6)
        p._collide_box(f(0, n * r, 0), (L, 2 * n * r, 2 * n * r) if abs(math.sin(ry)) < 0.5 else (2 * n * r, 2 * n * r, L), None)


def stook(p: Piece, x, z, y=None, h=1.9, r=0.55):
    """Reed sheaves stood up to dry in a cone."""
    y = p._y(y)
    with p.fitting("stook"):
        for k in range(9):
            a = k / 9 * 2 * PI
            p.tube("trim", (x + r * math.cos(a), y + 0.02, z + r * math.sin(a)), (x + 0.08 * math.cos(a), y + h, z + 0.08 * math.sin(a)), 0.09, n=5)
        p.cyl("rope", x, y + h * 0.72, z, 0.2, 0.08, n=8, collide=False)
        p._collide_box((x, y + h / 2, z), (1.3 * r, h, 1.3 * r), None)


def totora_boat(p: Piece, x, z, L=5.0, W=1.3, ry=0.0, y=0.0, heads=True):
    """A totora reed boat: two side bundles and a keel bundle swept up into points at both ends, lashed (rope rings),
    a carved head at the bow (+z local)."""
    f = at_rot(x, y, z, ry)
    D = W * 0.5
    rise = L * 0.17

    def wf(s):
        return W / 2 * math.sqrt(max(0.0, 1 - abs(s) ** 3.2))

    def yc(s):
        return D * 0.42 + 0.03 + rise * abs(s) ** 3

    with p.fitting("reed boat"):
        for off, rmid in ((-0.5, D * 0.42), (0.5, D * 0.42), (0.0, D * 0.36)):
            for sgn in (-1, 1):
                ss = [sgn * k / 8 for k in range(9)]
                pts = [f(off * wf(s) * 1.05, yc(s) + (0.0 if off else -0.05 * D), s * L / 2) for s in ss]
                p.mb.add_polyline_taper("trim", pts, rmid, 0.05, n_seg=7)
        for s in (-0.6, -0.3, 0.0, 0.3, 0.6):
            ea, eb = 0.525 * wf(s) + D * 0.42 + 0.02, D * 0.4
            ring = [f(ea * math.cos(q), yc(s) + eb * math.sin(q), s * L / 2) for q in np.linspace(0.0, 2 * PI, 13)]
            p.mb.add_polyline_tube("rope", ring, 0.025, n_seg=4)
        if heads:
            tip = f(0, yc(1.0) + 0.12, L / 2 + 0.02)
            p.sphere("pot", tip, 0.12, scale=(0.8, 1.2, 1.4), n=8)
        lo = f(0, D * 0.42, 0)
        p._collide_box(lo, (W, D * 0.84, L) if abs(math.sin(ry)) < 0.5 else (L, D * 0.84, W), None)


def reed_fence(p: Piece, a, b, h=1.8):
    """A screen of reed matting on bundle posts (no doorway; probe off)."""
    p.wall(a, b, h, t=0.08, y0=0.0, role="mat", probe=False)
    L = math.hypot(b[0] - a[0], b[1] - a[1])
    n = max(1, int(L / 2.0))
    for i in range(n + 1):
        x = a[0] + (b[0] - a[0]) * i / n
        z = a[1] + (b[1] - a[1]) * i / n
        p.cyl("trim", x, 0.0, z, 0.09, h + 0.2, n=6, collide=False)


# ----------------------------------------------------------------------------------------------------------------------
# REED LAKE pieces
# ----------------------------------------------------------------------------------------------------------------------
def rl_bake_hut() -> Piece:
    p = new("rl_bake_hut", RL, "workshop", "Reed Lake bake hut", "bakery", "bakers",
            inputs=["totora_root_flour", "quinoa_flour", "water", "reed_fuel"], outputs=["flatbread"], station="clay_oven")
    rl_island(p, 7.6, 5.2, cx=1.0, cz=0.2)
    hx0, hx1, hz0, hz1 = -4.5, 1.5, -3.0, 3.0
    ix0, iz0, ix1, iz1, top, _ = rl_hut(
        p, hx0, hz0, hx1, hz1, 2.7, axis="z", room="bakehouse",
        sides={"front": [Opening(0.0, kind="door", approach=2.4, inside=1.8), Opening(1.75, kind="window", w=1.1, h=0.8, sill=1.0, shutters=True)],
               "right": [Opening(1.0, kind="door", approach=1.1, inside=1.6)],
               "left": [Opening(0.0, kind="window")]})
    y = p.y0
    rl_awning(p, -1.5, hz1, y + 2.55)
    # inside, in process order: flour sacks and the mortar (back left), water jars, the kneading table, out by the
    # side door to the ovens; the bread comes back to the counter at the front window
    p.sacks(ix0 + 0.5, iz0 + 0.5, 4)
    mortar(p, ix0 + 1.7, iz0 + 0.45)
    jar(p, ix0 + 0.4, iz0 + 2.2, r=0.3, h=0.8)
    jar(p, ix0 + 0.4, iz0 + 2.9, r=0.26, h=0.7)
    with p.fitting("kneading table"):
        p.table(-2.2, -0.5, 1.7, 0.85, 0.8)
        for k in range(4):
            p.cyl("earth", -2.75 + k * 0.38, y + 0.81, -0.5, 0.15, 0.03, n=10, collide=False)
    p.shelves(ix1 - 0.22, iz0 + 0.65, 1.1, 0.36, 1.6, ry=-PI / 2, n=3, goods="jars")
    with p.fitting("counter"):
        p.counter(0.1, iz1 - 0.35, 1.5, 0.5, 0.95)
        for k in range(3):
            basket(p, -0.35 + k * 0.45, iz1 - 0.35, r=0.18, h=0.12, y=y + 0.96, fill="earth")
    # the oven shelter: two clay ovens and a griddle hearth on a clay platform, fuel bundles, a cooling rack
    sx0, sx1, sz0, sz1 = 3.0, 7.0, -2.4, 2.2
    rl_shelter(p, sx0, sz0, sx1, sz1, 2.6, axis="x", y=0.2, room="oven_shelter")
    with p.fitting("oven platform"):
        p.box("earth", ((sx0 + sx1) / 2 + 0.1, 0.2 + 0.15, -1.25), (3.7, 0.3, 1.9), chamfer=True)
    clay_oven(p, 4.15, -1.3, r=0.8, y=0.5)
    clay_oven(p, 5.95, -1.3, r=0.72, y=0.5)
    clay_fire(p, 4.0, 1.0, 1.1, 0.8, y=0.2)
    with p.fitting("griddle"):
        p.cyl("metal", 4.0, 0.2 + 0.52, 1.0, 0.36, 0.025, n=14, collide=False)
    reed_stack(p, 6.3, 1.2, L=1.4, n=3, ry=PI / 2, y=0.2)
    p.rack(5.3, 1.75, 1.3, 1.5, y=0.2)
    return p


def rl_smoke_butcher() -> Piece:
    p = new("rl_smoke_butcher", RL, "workshop", "Reed Lake fish and fowl smokehouse", "butcher", "butchers",
            inputs=["fish", "waterfowl", "salt", "reed_fuel"], outputs=["smoked_fish", "smoked_fowl", "feathers"],
            station="smoke_rack")
    rl_island(p, 5.6, 6.6)
    x0, x1, z0, z1 = -3.25, 3.25, -4.5, 4.5
    ix0, iz0, ix1, iz1, top, yr = rl_hut(
        p, x0, z0, x1, z1, 2.7, axis="z",
        sides={"front": [Opening(-1.2, kind="door"), Opening(1.55, kind="window", w=1.2, h=0.8, sill=1.0, shutters=True)],
               "left": [Opening(2.0, kind="window")], "right": [Opening(-2.0, kind="window")]})
    y = p.y0
    rl_awning(p, -1.2, z1, y + 2.55)
    zp = -1.0
    p.wall((ix0, zp), (ix1, zp), top - y - 0.02, t=0.1, y0=y,
           openings=[Opening(-1.2, kind="door", w=1.0, out=1, approach=1.2, inside=1.2)], role="wall_in", probe=False)
    # front room: the catch comes in at the door -> gutting/plucking table and block -> salt trough
    basket(p, ix0 + 0.5, iz1 - 0.6, r=0.32, h=0.38, fill="hide")
    basket(p, ix0 + 0.5, iz1 - 1.35, r=0.3, h=0.34, fill="hide")
    with p.fitting("gutting table"):
        p.table(0.9, 1.4, 1.8, 0.8, 0.9)
        for k in range(3):
            p.sphere("hide", (0.4 + k * 0.45, y + 0.95, 1.4), 0.06, scale=(0.8, 0.6, 3.2), n=6)
    p.block(0.9, 0.2)
    log_trough(p, ix1 - 0.4, 0.6, 1.6, ry=PI / 2)
    p.hooks_rail((ix0 + 0.25, y + 2.3, 2.6), (ix0 + 0.25, y + 2.3, 0.0), n=5, carcass=2)
    p.counter(1.55, iz1 - 0.35, 1.5, 0.5, 0.95)
    p.shelves(ix1 - 0.22, 2.6, 1.2, 0.36, 1.6, ry=-PI / 2, n=3, goods="jars")
    p.room("butchery", ix0, zp + 0.05, ix1, iz1, y, top - 0.02, fixtures=1)
    # smoke room: clay-daubed, a fire pit under racks of fish, fowl on a rail
    for (c, s) in (((0.0, y + 1.1, iz0 + 0.025), (ix1 - ix0 - 0.04, 2.2, 0.02)),
                   ((ix0 + 0.025, y + 1.1, (iz0 + zp) / 2), (0.02, 2.2, zp - iz0 - 0.12)),
                   ((ix1 - 0.025, y + 1.1, (iz0 + zp) / 2), (0.02, 2.2, zp - iz0 - 0.12))):
        p.box("earth", c, s, collide=False)
    p.pit(0.9, -2.75, 1.4, 1.1, 0.32, role="earth", liquid=False)
    p.box("liquid", (0.9, y + 0.3, -2.75), (0.9, 0.02, 0.6), collide=False)
    p.rack(0.9, -1.75, 1.9, 1.9, hangs="hide", n=3)
    p.rack(0.9, -3.75, 1.9, 1.9, hangs="hide", n=3)
    p.hooks_rail((ix0 + 0.4, y + 2.25, -2.75), (ix1 - 0.3, y + 2.25, -2.75), n=6, carcass=3)
    p.fixture((0.9, y + 0.6, -2.75), kind="hearth", floor_y=y, ceil_y=top, rng=4.0, amp=0.5)
    p.room("smoke_room", ix0, iz0, ix1, zp - 0.05, y, top - 0.02, fixtures=1)
    # the smoke vent on the ridge over the smoke room
    with p.fitting("smoke vent"):
        for sx in (-0.45, 0.45):
            for sz in (-3.3, -2.2):
                p.cyl("trim", sx, yr + 0.1, sz, 0.04, 0.5, n=5, collide=False)
        p.box("thatch", (0.0, yr + 0.62, -2.75), (1.4, 0.14, 1.6), collide=False)
    return p


def rl_brew_hut() -> Piece:
    p = new("rl_brew_hut", RL, "workshop", "Reed Lake brew hut (chicha and reed beer)", "brewhouse", "brewers",
            inputs=["maize", "quinoa", "water", "reed_fuel"], outputs=["chicha", "reed_beer"], station="boiling_pot")
    rl_island(p, 5.8, 6.0, cz=0.6)
    x0, x1, z0, z1 = -3.5, 3.5, -3.5, 3.5
    ix0, iz0, ix1, iz1, top, yr = rl_hut(
        p, x0, z0, x1, z1, 2.7, axis="z", room="brewhouse",
        sides={"front": [Opening(-1.4, kind="door")], "left": [Opening(0.6, kind="window")], "right": [Opening(-0.6, kind="window")]})
    y = p.y0
    rl_awning(p, -1.4, z1, y + 2.55)
    # maize sacks -> malting mats -> mortar -> boiling pots on the clay platform -> cooling trough -> fermenting urns ->
    # the serving board by the door
    p.sacks(ix0 + 0.5, iz1 - 0.7, 3)
    with p.fitting("malting mats"):
        p.box("mat", (ix0 + 0.95, y + 0.01, -0.6), (1.6, 0.02, 2.0), collide=False)
        p.box("earth", (ix0 + 0.95, y + 0.035, -0.6), (1.3, 0.03, 1.7), collide=False)
    mortar(p, ix0 + 0.5, iz0 + 0.5)
    with p.fitting("boiling platform"):
        p.box("earth", (0.9, y + 0.17, iz0 + 0.7), (3.0, 0.34, 1.2), chamfer=True)
        p.box("liquid", (0.9, y + 0.35, iz0 + 0.75), (2.4, 0.02, 0.5), collide=False)
    jar(p, 0.15, iz0 + 0.7, r=0.46, h=0.62, y=y + 0.36)
    jar(p, 1.65, iz0 + 0.7, r=0.46, h=0.62, y=y + 0.36)
    p.fixture((0.9, y + 0.8, iz0 + 1.3), kind="hearth", floor_y=y, ceil_y=top, rng=4.5, amp=0.6)
    log_trough(p, ix1 - 0.4, -1.0, 1.5, ry=PI / 2)
    for k in range(4):
        jar(p, ix1 - 0.45, 0.55 + k * 0.72, r=0.32, h=1.05, lid="mat")
    with p.fitting("serving board"):
        p.counter(0.9, iz1 - 0.4, 1.4, 0.5, 0.9)
        for k in range(3):
            p.lathe("pot", [(0.0, 0.0), (0.08, 0.0), (0.1, 0.1), (0.09, 0.1)], 0.45 + k * 0.4, y + 0.91, iz1 - 0.4, n=8)
    # outside: drinkers' bench under the awning and the red chicha flag on its pole
    p.bench(1.3, z1 + 1.0, 2.0, y=0.2)
    p.tube("timber", (2.7, 0.2, z1 + 1.4), (2.7, 4.0, z1 + 1.4), 0.04, n=6)
    p.quad("fabric", [(2.7, 3.95, z1 + 1.4), (3.4, 3.8, z1 + 1.42), (3.4, 3.3, z1 + 1.42), (2.7, 3.45, z1 + 1.4)])
    # the smoke vent over the pots
    for sx in (-0.4, 0.4):
        p.cyl("trim", sx, yr + 0.1, -1.8, 0.04, 0.45, n=5, collide=False)
    p.box("thatch", (0.0, yr + 0.57, -1.8), (1.2, 0.14, 1.2), collide=False)
    return p


def rl_tannery_isle() -> Piece:
    p = new("rl_tannery_isle", RL, "workshop", "Reed Lake tannery island", "tannery", "tanners",
            inputs=["hides", "eucalyptus_bark", "lake_water"], outputs=["leather"], station="tan_pit")
    rl_island(p, 9.5, 7.0)
    # the beam house (left), door on the yard
    hx0, hx1, hz0, hz1 = -7.5, -2.5, -3.0, 1.5
    ix0, iz0, ix1, iz1, top, _ = rl_hut(
        p, hx0, hz0, hx1, hz1, 2.7, axis="z", room="beam_house",
        sides={"front": [Opening(0.4, kind="door")], "left": [Opening(0.0, kind="window")]})
    y = p.y0
    rl_awning(p, -4.6, hz1, y + 2.55)
    for xx in (ix0 + 0.9, ix0 + 2.2):
        with p.fitting("fleshing beam"):
            p.tube("timber", (xx, y + 0.25, iz0 + 0.6), (xx, y + 1.0, iz0 + 1.9), 0.13, n=8)
            p.tube("timber", (xx - 0.25, y, iz0 + 0.65), (xx, y + 0.3, iz0 + 0.65), 0.04, n=5)
            p.tube("timber", (xx + 0.25, y, iz0 + 0.65), (xx, y + 0.3, iz0 + 0.65), 0.04, n=5)
            p.tube("timber", (xx, y, iz0 + 1.75), (xx, y + 0.95, iz0 + 1.75), 0.05, n=5)
            p.box("hide", (xx, y + 0.72, iz0 + 1.35), (0.5, 0.03, 0.9), rot=K.rot_x(-0.52), collide=False)
    p.shelves(ix1 - 0.22, iz0 + 0.8, 1.4, 0.4, 1.7, ry=-PI / 2, n=3, goods="none")
    with p.fitting("leather stack"):
        for k in range(4):
            p.box("hide", (ix1 - 0.6, y + 0.05 + k * 0.05, iz1 - 0.6), (0.8, 0.04, 0.6), ry=k * 0.2, collide=False)
        p._collide_box((ix1 - 0.6, y + 0.12, iz1 - 0.6), (0.9, 0.24, 0.9), None)
    # the yard: hides land at the front right -> soak pits -> (beam house) -> bark tan pits -> stretching frames
    for (x, z) in ((1.2, 3.8), (3.3, 3.8)):
        p.pit(x, z, 1.6, 1.2, 0.48, y=0.2, role="earth")
    for (x, z) in ((0.6, 0.6), (2.7, 0.6), (4.8, 0.6)):
        p.pit(x, z, 1.6, 1.2, 0.48, y=0.2, role="earth")
    p.sacks(6.6, 1.8, 3, y=0.2)
    heap(p, 6.6, 3.6, 0.7, "timber", y=0.2)
    for (x, z, ry) in ((-0.2, -3.6, 0.0), (2.4, -3.8, 0.0), (5.6, -2.6, 0.5)):
        p.rack(x, z, 2.0, 2.0, ry=ry, y=0.2, hangs="hide", n=2)
    reed_fence(p, (-1.8, -5.6), (6.8, -5.6), 1.8)
    p.room("yard", -2.0, -5.4, 8.0, 5.0, 0.2, 2.6, enclosed=False, fixtures=0)
    return p


def rl_boatyard_isle() -> Piece:
    p = new("rl_boatyard_isle", RL, "workshop", "Reed Lake boat-builder's island", "boatyard", "shipwrights and boatbuilders",
            inputs=["totora_reed", "rope", "eucalyptus_poles"], outputs=["reed_boat", "reed_canoe"], station="boat_stocks")
    rl_island(p, 9.6, 7.6)
    # the open boat shed over the stocks (ridge along z, open to the water at the front)
    yr = rl_shelter(p, -4.0, -5.0, 2.0, 4.0, 3.0, axis="z", y=0.2, nx=1, nz=3, pitch=45.0, room="boat_shed")
    _ = yr
    for zz in (-3.0, 0.0, 3.0):
        with p.fitting("trestle"):
            p.box("timber", (-1.0, 0.2 + 0.35, zz), (1.4, 0.12, 0.2))
            for s in (-1, 1):
                p.box("timber", (-1.0 + s * 0.55, 0.2 + 0.15, zz), (0.12, 0.3, 0.16), collide=False)
    totora_boat(p, -1.0, 0.0, L=7.2, W=1.7, y=0.61)
    # sheaves drying -> the binding trestle -> (the boat) -> a finished canoe at the landing
    stook(p, 6.2, -3.4, y=0.2)
    stook(p, 7.3, -1.6, y=0.2)
    stook(p, 5.0, -4.8, y=0.2, h=1.7)
    with p.fitting("binding trestle"):
        p.table(5.3, 1.2, 3.0, 0.8, 0.8, y=0.2)
        for k in range(3):
            p.tube("trim", (4.0, 0.2 + 0.9 + k * 0.02, 1.0 + k * 0.2), (6.6, 0.2 + 0.9 + k * 0.02, 1.0 + k * 0.2), 0.08, n=6)
        p.mb.add_torus("rope", 0.22, 0.05, n_maj=12, n_min=5, axis="y", offset=(6.3, 0.2 + 0.86, 1.5))
    reed_stack(p, 5.2, 3.0, L=2.6, n=3, y=0.2)
    totora_boat(p, 2.0, 6.0, L=4.4, W=1.1, ry=PI / 2 - 0.2, y=0.2)
    # the tool and rope store
    sx0, sx1, sz0, sz1 = -8.6, -5.4, -2.0, 1.6
    ix0, iz0, ix1, iz1, top, _ = rl_hut(p, sx0, sz0, sx1, sz1, 2.7, axis="z", room="tool_store",
                                        sides={"front": [Opening(0.0, kind="door", inside=1.5)]})
    y = p.y0
    rl_awning(p, -7.0, sz1, y + 2.55)
    with p.fitting("rope coils"):
        for k in range(3):
            p.mb.add_torus("rope", 0.28, 0.06, n_maj=12, n_min=5, axis="y", offset=(ix0 + 0.45, y + 0.06 + k * 0.12, iz0 + 0.5))
        p._collide_box((ix0 + 0.45, y + 0.2, iz0 + 0.5), (0.7, 0.4, 0.7), None)
    p.rack(ix1 - 0.3, iz0 + 1.2, 1.6, 1.8, ry=PI / 2)
    p.chest(ix0 + 0.5, iz0 + 1.6, ry=PI / 2)
    return p


def rl_shop_isle() -> Piece:
    p = new("rl_shop_isle", RL, "shop", "Reed Lake shop hut", "shop", "shopkeepers and assistants",
            inputs=["goods", "mats", "baskets", "dried_fish"], outputs=["sales"], station="shop_counter")
    rl_island(p, 5.8, 6.2, cz=0.4)
    x0, x1, z0, z1 = -3.25, 3.25, -3.5, 3.5
    ix0, iz0, ix1, iz1, top, _ = rl_hut(
        p, x0, z0, x1, z1, 2.7, axis="z",
        sides={"front": [Opening(-1.6, kind="door"), Opening(1.3, kind="window", w=1.6, h=1.0, sill=0.9, shutters=True)],
               "left": [Opening(1.0, kind="window")]})
    y = p.y0
    rl_awning(p, 1.3, z1, y + 2.45, w=2.3, depth=1.2)
    zp = -1.4
    p.wall((ix0, zp), (ix1, zp), top - y - 0.02, t=0.1, y0=y,
           openings=[Opening(1.6, kind="door", w=0.95, out=1, approach=1.2, inside=1.0)], role="wall_in", probe=False)
    p.counter(1.3, iz1 - 0.45, 2.0, 0.5, 0.95)
    for k in range(3):
        basket(p, 0.7 + k * 0.55, iz1 - 0.45, r=0.18, h=0.16, y=y + 0.96, fill="hide" if k == 1 else "earth")
    p.shelves(ix1 - 0.22, 0.3, 2.0, 0.38, 1.9, ry=-PI / 2, n=4, goods="jars")
    p.shelves(ix0 + 0.22, -0.3, 1.6, 0.38, 1.9, ry=PI / 2, n=4, goods="bolts")
    with p.fitting("mat rolls"):
        for k in range(3):
            p.mb.add_cylinder("mat", 0.16, 0.16, 1.5, n_seg=10, center=(-1.2 + k * 0.34, y + 0.16, -0.7), rot=K.rot_x(PI / 2))
        p._collide_box((-0.86, y + 0.16, -0.7), (1.0, 0.32, 1.5), None)
    with p.fitting("hanging gourds"):
        for k in range(4):
            gx = -0.2 + k * 0.45
            p.tube("rope", (gx, top - 0.05, 1.0), (gx, top - 0.6, 1.0), 0.008, n=4)
            p.sphere("pot", (gx, top - 0.75, 1.0), 0.15, scale=(1.0, 1.25, 1.0), n=8)
    p.room("shop", ix0, zp + 0.05, ix1, iz1, y, top - 0.02, fixtures=1)
    p.chest(ix0 + 0.6, iz0 + 0.4)
    p.sacks(-0.2, iz0 + 0.45, 3)
    jar(p, ix1 - 0.4, iz0 + 0.4, r=0.28, h=0.8, lid="mat")
    p.room("back_store", ix0, iz0, ix1, zp - 0.05, y, top - 0.02, fixtures=1)
    return p


def rl_market_raft() -> Piece:
    p = new("rl_market_raft", RL, "market_stall", "Reed Lake floating market raft", "market_raft", "market traders",
            inputs=["goods", "fish", "totora_roots", "baskets"], outputs=["sales"], station="raft_counter")
    W, D = 7.0, 6.4
    # the raft: two courses of totora bundles (along z, then across) under a reed mat deck
    n1 = int(W / 0.36)
    for i in range(n1):
        x = -W / 2 + 0.18 + i * (W - 0.36) / (n1 - 1)
        p.mb.add_cylinder("trim", 0.18, 0.18, D, n_seg=8, center=(x, 0.18, 0.0), rot=K.rot_x(PI / 2))
    n2 = int(D / 0.34)
    for j in range(n2):
        z = -D / 2 + 0.17 + j * (D - 0.34) / (n2 - 1)
        p.mb.add_cylinder("trim", 0.13, 0.13, W - 0.3, n_seg=8, center=(0.0, 0.42, z), rot=K.rot_z(PI / 2))
    p._collide_box((0.0, 0.27, 0.0), (W, 0.54, D), None)
    p.box("mat", (0.0, 0.56, 0.0), (W - 0.5, 0.04, D - 0.4))
    for x in (-W / 2 - 0.05, W / 2 + 0.05):
        p.mb.add_polyline_taper("trim", [(x, 0.3, -D / 2 - 0.6), (x, 0.25, -D / 2), (x, 0.25, D / 2), (x, 0.3, D / 2 + 0.6)],
                                0.22, 0.12, n_seg=6)
    p.y0 = 0.58
    # the stall canopy: reed walls back and sides, open front arch, thatch gable
    sx0, sx1, sz0, sz1 = -2.3, 2.3, -2.9, 0.6
    ix0, iz0, ix1, iz1, top, _ = rl_hut(
        p, sx0, sz0, sx1, sz1, 2.7, axis="x", y0=0.58, slab=False, pitch=48.0, oh=0.5,
        sides={"front": [Opening(0.0, kind="arch", w=3.0, h=2.25, arch="flat", approach=1.7, inside=1.4)],
               "left": [Opening(0.0, kind="window")], "right": [Opening(0.0, kind="window")]})
    y = p.y0
    p.counter(ix0 + 0.3, (iz0 + iz1) / 2 - 0.3, 1.6, 0.45, 0.9, ry=PI / 2)
    p.shelves(0.6, iz0 + 0.22, 2.2, 0.36, 1.6, n=3, goods="jars")
    for k in range(3):
        basket(p, ix1 - 0.4, iz0 + 0.5 + k * 0.62, r=0.24, h=0.3, fill="hide" if k else "earth")
    p.room("raft_stall", ix0, iz0, ix1, iz1, y, top - 0.02, fixtures=1)
    # the open front deck: sellers' mats with baskets of fish and roots, a line of dried fish, a punt pole, a mooring post
    for (x, z) in ((-2.0, 2.1), (2.0, 2.1)):
        with p.fitting("seller's mat"):
            p.box("mat", (x, y + 0.01, z), (1.6, 0.02, 1.2), collide=False)
        basket(p, x - 0.4, z - 0.2, r=0.25, h=0.26, fill="hide")
        basket(p, x + 0.4, z + 0.2, r=0.22, h=0.24, fill="earth")
    with p.fitting("fish line"):
        p.tube("timber", (W / 2 - 0.35, y, D / 2 - 0.4), (W / 2 - 0.35, y + 2.1, D / 2 - 0.4), 0.04, n=5)
        p.tube("rope", (W / 2 - 0.35, y + 1.95, D / 2 - 0.4), (sx1 + 0.3, y + 1.95, sz1 + 0.3), 0.01, n=4)
        for k in range(5):
            f = (k + 0.5) / 5
            fx = (W / 2 - 0.35) + (sx1 + 0.3 - (W / 2 - 0.35)) * f
            fz = (D / 2 - 0.4) + (sz1 + 0.3 - (D / 2 - 0.4)) * f
            p.sphere("hide", (fx, y + 1.7, fz), 0.07, scale=(0.6, 3.0, 1.2), n=6)
    p.tube("timber", (-W / 2 + 0.2, 0.6, D / 2 - 0.25), (-W / 2 + 0.5, 4.6, D / 2 - 0.05), 0.04, n=6)
    p.room("raft_deck", -W / 2, sz1, W / 2, D / 2, y, y + 2.5, enclosed=False, fixtures=0)
    return p


def rl_lore_school() -> Piece:
    p = new("rl_lore_school", RL, "school", "Reed Lake lore keeper's school (a mudhif)", "school", "teachers and scholars",
            inputs=["reed_mats", "knotted_cords", "clay"], outputs=["schooling", "lore"], station="lore_dais")
    L, S, H, pw = 11.0, 6.8, 5.2, 2.4
    rl_island(p, 6.4, 8.2)
    p.ground_slab(-S / 2 + 0.05, -L / 2, S / 2 - 0.05, L / 2)
    y0 = p.y0

    def Y(t):
        return H * max(0.0, 1 - abs(t) ** pw) ** (1 / pw)

    def X_at(yy):                      # the arch's half-width at height yy
        return S / 2 * max(0.0, 1 - (yy / H) ** pw) ** (1 / pw)

    nt = 24
    ts = [-1 + 2 * k / nt for k in range(nt + 1)]
    nl = int(round(L / 1.25))
    zs = [-L / 2 + L * i / nl for i in range(nl + 1)]
    # the mat skin (two-sided quads), ribs of bundle arches over it, purlin bundles along it
    for i in range(nl):
        for k in range(nt):
            a, b = ts[k], ts[k + 1]
            p.quad("mat", [(S / 2 * a, Y(a), zs[i]), (S / 2 * b, Y(b), zs[i]), (S / 2 * b, Y(b), zs[i + 1]), (S / 2 * a, Y(a), zs[i + 1])])
    for z in zs:
        pts = [(S / 2 * t * 1.025, Y(t) * 1.025 + 0.05, z) for t in ts[::2]]
        p.mb.add_polyline_tube("trim", pts, 0.14, n_seg=8)
    for t in (-0.9, -0.66, -0.4, -0.15, 0.15, 0.4, 0.66, 0.9):
        p.tube("trim", (S / 2 * t * 1.04, Y(t) * 1.04 + 0.1, -L / 2 - 0.2), (S / 2 * t * 1.04, Y(t) * 1.04 + 0.1, L / 2 + 0.2), 0.07, n=6)
    # the ends: a mat wall to hl with the doorway (front) and small openings (back), lattice above, wedge infills to the
    # arch, free-standing bundle columns with tied tops, the pointed head of the doorway
    hl = 2.85
    yt = y0 + hl
    xa = X_at(yt) - 0.03
    for s in (1, -1):
        ze = s * (L / 2 - 0.2)
        a, b = ((-xa, ze), (xa, ze)) if s > 0 else ((xa, ze), (-xa, ze))
        ops = [Opening(0.0, kind="door", w=1.3, h=2.3, arch="flat")] if s > 0 else \
              [Opening(-1.4, kind="window", w=0.7, h=0.7, sill=1.2), Opening(1.4, kind="window", w=0.7, h=0.7, sill=1.2)]
        p.wall(a, b, hl, t=0.14, openings=ops, role="wall")
        for sx in (1, -1):
            curve = [(X_at(yy) - 0.02, yy) for yy in np.linspace(0.0, yt, 7)]
            poly = [(xa, 0.0)] + curve + [(xa, yt)]
            poly = [(sx * u, v) for (u, v) in poly]
            if sx < 0:
                poly = poly[::-1]
            p.prism("wall", poly, (0.0, 0.0, ze - 0.07), (1, 0, 0), (0, 1, 0), 0.14, collide=True)
        upper = [(-xa, yt)] + [(X_at(yy) * (1 if k % 2 else 1), yy) for k, yy in enumerate([])]
        top_curve = [(S / 2 * t, Y(t) - 0.03) for t in np.linspace(-1, 1, 25) if Y(t) - 0.03 > yt]
        poly_u = [(-xa, yt), (xa, yt)] + sorted([q for q in top_curve if q[0] > 0], key=lambda q: -q[0]) + \
                 [(0.0, H - 0.03)] + sorted([q for q in top_curve if q[0] < 0], key=lambda q: -q[0])
        _ = upper
        p.prism("lattice", poly_u, (0.0, 0.0, ze - 0.03), (1, 0, 0), (0, 1, 0), 0.06)
        p.tube("trim", (-xa - 0.1, yt + 0.02, ze + s * 0.12), (xa + 0.1, yt + 0.02, ze + s * 0.12), 0.09, n=6)
        zc = s * (L / 2 + 0.08)
        cols = (-0.86, -0.43, 0.43, 0.86)
        for t in cols:
            hc = Y(t) + 0.45
            p.cyl("trim", S / 2 * t, 0.0, zc, 0.22, hc, n=10)
            p.cyl("rope", S / 2 * t, hc - 0.3, zc, 0.24, 0.1, n=10, collide=False)
            for k in range(5):
                a_ = k / 5 * 2 * PI
                p.tube("trim", (S / 2 * t, hc - 0.05, zc), (S / 2 * t + 0.25 * math.cos(a_), hc + 0.45, zc + 0.25 * math.sin(a_)), 0.04, n=4)
        if s > 0:
            for q in (-1, 1):
                p.cyl("trim", q * 0.82, 0.0, zc + 0.05, 0.11, y0 + 2.3, n=8, collide=False)
                p.tube("trim", (q * 0.82, y0 + 2.25, zc + 0.08), (0.0, y0 + 3.2, zc + 0.08), 0.1, n=6)
            p.box("mat", (0.0, y0 + 0.012, zc + 0.8), (2.0, 0.025, 1.0), collide=False)
    room_x = X_at(y0 + 2.2) - 0.25
    # inside: the lore keeper's dais at the back, benches either side of the aisle, knotted-cord racks, story mats on
    # frames, a clay model of the lake, a clay brazier
    zb = -L / 2 + 0.2
    p.dais(0.0, zb + 1.1, 2.6, 1.3, 0.3, role="mat", step_role="mat")
    p.bench(0.0, zb + 0.75, 1.6, 0.5, 0.45, y=y0 + 0.3, back=True)
    for r in range(4):
        zz = -1.9 + r * 1.35
        for sx in (-1, 1):
            p.bench(sx * 1.65, zz, 1.9, 0.42, 0.42)
    for sx in (-1, 1):
        with p.fitting("knotted cords"):
            xr = sx * 2.0
            zr = zb + 1.0
            for q in (-0.6, 0.6):
                p.box("timber", (xr + q, y0 + 0.9, zr), (0.07, 1.8, 0.07))
            p.tube("timber", (xr - 0.65, y0 + 1.75, zr), (xr + 0.65, y0 + 1.75, zr), 0.03, n=5)
            for k in range(14):
                cx = xr - 0.52 + k * 0.08
                p.tube("rope", (cx, y0 + 1.74, zr), (cx, y0 + 1.0 + 0.25 * ((k * 7) % 3), zr), 0.008, n=3)
                p.sphere("rope", (cx, y0 + 1.3 + 0.1 * (k % 2), zr), 0.02, n=4)
    for sx in (-1, 1):
        for zz in (-1.3, 1.4):
            with p.fitting("story mat"):
                xm = sx * (room_x - 0.05)
                p.box("timber", (xm, y0 + 1.0, zz - 0.7), (0.06, 2.0, 0.06))
                p.box("timber", (xm, y0 + 1.0, zz + 0.7), (0.06, 2.0, 0.06))
                p.box("band", (xm, y0 + 1.25, zz), (0.02, 1.3, 1.3), collide=False)
                p.box("fabric", (xm, y0 + 1.25, zz), (0.025, 0.18, 1.32), collide=False)
    with p.fitting("lake model"):
        p.table(0.0, -3.0, 1.6, 0.9, 0.7)
        p.box("liquid", (0.0, y0 + 0.715, -3.0), (1.4, 0.02, 0.7), collide=False)
        for (mx, mz) in ((-0.4, -3.15), (0.3, -2.85), (0.45, -3.2)):
            p.cyl("earth", mx, y0 + 0.72, mz, 0.12, 0.05, n=8, collide=False)
    with p.fitting("brazier"):
        p.lathe("earth", [(0.0, 0.0), (0.2, 0.0), (0.32, 0.5), (0.28, 0.52), (0.0, 0.42)], 0.0, y0, -1.4, n=12)
        p.box("liquid", (0.0, y0 + 0.47, -1.4), (0.3, 0.02, 0.3), collide=False)
    p.fixture((0.0, y0 + 0.7, -1.4), kind="hearth", floor_y=y0, ceil_y=y0 + 4.0, rng=4.0, amp=0.5)
    p.room("schoolroom", -room_x, -L / 2 + 0.3, room_x, L / 2 - 0.3, y0, y0 + hl, fixtures=2)
    return p


def rl_healer_hut() -> Piece:
    p = new("rl_healer_hut", RL, "healers", "Reed Lake house of healing", "healers", "healers and nurses",
            inputs=["herbs", "lake_water", "reed_mats", "reed_fuel"], outputs=["care", "remedies"], station="cot")
    rl_island(p, 5.8, 6.8)
    x0, x1, z0, z1 = -3.5, 3.5, -4.5, 4.5
    ix0, iz0, ix1, iz1, top, _ = rl_hut(
        p, x0, z0, x1, z1, 2.7, axis="z",
        sides={"front": [Opening(-1.2, kind="door")], "left": [Opening(2.2, kind="window"), Opening(-2.4, kind="window")],
               "right": [Opening(-2.2, kind="window"), Opening(2.4, kind="window")]})
    y = p.y0
    rl_awning(p, -1.2, z1, y + 2.55)
    zp = 0.0
    p.wall((ix0, zp), (ix1, zp), top - y - 0.02, t=0.1, y0=y,
           openings=[Opening(-1.2, kind="door", w=1.0, out=1, approach=1.2, inside=1.3)], role="wall_in", probe=False)
    # herb room: herbs dry on the racks -> the mortar table -> decoctions on the clay fire -> gourd and jar shelves
    p.rack(1.3, 3.3, 1.8, 1.9, hangs="band", n=3)
    p.rack(1.3, 2.0, 1.8, 1.9, hangs="band", n=2)
    with p.fitting("mortar table"):
        p.table(1.6, 0.75, 1.4, 0.7, 0.8)
        p.lathe("pot", [(0.0, 0.0), (0.13, 0.0), (0.15, 0.14), (0.12, 0.14), (0.0, 0.06)], 1.3, y + 0.81, 0.75, n=10)
    clay_fire(p, ix0 + 0.55, 2.5, 0.8, 0.8)
    jar(p, ix0 + 0.55, 2.5, r=0.22, h=0.4, y=y + 0.3)
    p.shelves(ix1 - 0.22, 1.1, 1.2, 0.36, 1.7, ry=-PI / 2, n=3, goods="jars")
    p.room("herb_room", ix0, zp + 0.05, ix1, iz1, y, top - 0.02, fixtures=1)
    # the ward: reed cots, a water jar, a basin
    for x in (-2.2, 0.0, 2.2):
        p.bed(x, iz0 + 1.15, w=0.9, l=1.9)
    jar(p, ix1 - 0.4, -0.6, r=0.28, h=0.75)
    with p.fitting("basin"):
        p.lathe("pot", [(0.0, 0.0), (0.2, 0.0), (0.36, 0.2), (0.33, 0.2), (0.0, 0.05)], ix0 + 0.5, y + 0.45, -0.6, n=12)
        p.cyl("timber", ix0 + 0.5, y, -0.6, 0.12, 0.45, n=8)
    p.room("ward", ix0, iz0, ix1, zp - 0.05, y, top - 0.02, fixtures=1)
    return p


def rl_dairy_shed() -> Piece:
    p = new("rl_dairy_shed", RL, "workshop", "Reed Lake dairy shed", "dairy", "dairymen",
            inputs=["milk", "salt"], outputs=["butter", "cheese"], station="churn")
    rl_island(p, 8.6, 6.4)
    # pen (front left) -> the milking byre (left) -> the dairy hut (right)
    rl_shelter(p, -6.4, -3.6, -0.6, 0.8, 2.7, axis="x", y=0.2, nx=2, nz=1, pitch=48.0, room="byre")
    for k in range(3):
        log_trough(p, -5.5 + k * 1.9, -3.2, 1.5, y=0.2)
        p.post(-5.5 + k * 1.9, -1.9, 1.2, 0.12, y0=0.2)
    for (x, z) in ((-4.6, -1.2), (-2.7, -1.2)):
        p.cyl("timber", x, 0.2, z, 0.16, 0.35, n=8, collide=False)
        p.vat(x + 0.4, z + 0.1, 0.16, 0.3, y=0.2, liquid=True)
    p.pen(-6.4, 1.2, -0.6, 4.6, h=1.15, y=0.2, gate_side="right")
    hx0, hx1, hz0, hz1 = 1.0, 6.0, -3.5, 1.2
    ix0, iz0, ix1, iz1, top, _ = rl_hut(p, hx0, hz0, hx1, hz1, 2.7, axis="z", room="dairy",
                                        sides={"front": [Opening(0.0, kind="door")], "right": [Opening(0.0, kind="window")]})
    y = p.y0
    rl_awning(p, 3.5, hz1, y + 2.55)
    log_trough(p, ix0 + 0.4, -1.6, 1.4, ry=PI / 2)
    with p.fitting("setting pans"):
        p.table(3.4, iz0 + 0.55, 1.8, 0.7, 0.8)
        for k in range(3):
            p.lathe("pot", [(0.0, 0.0), (0.16, 0.0), (0.24, 0.1), (0.22, 0.1)], 2.85 + k * 0.55, y + 0.81, iz0 + 0.55, n=12)
            p.cyl("felt", 2.85 + k * 0.55, y + 0.86, iz0 + 0.55, 0.2, 0.02, n=12, collide=False)
    p.churn(ix1 - 0.45, iz0 + 0.5)
    p.churn(ix1 - 0.45, iz0 + 1.2)
    p.cheese_rack(ix1 - 0.3, iz1 - 1.1, 1.2, ry=-PI / 2)
    return p


def rl_ferry_stage() -> Piece:
    p = tpl(K.trade_ferry_stage, "rl_ferry_stage", RL, "Reed Lake ferry landing", "ferry_stage", "ferrymen",
            w=5.0, d=12.0, deck_y=0.9, roof="gable",
            io_kw=dict(inputs=["fares"], outputs=["crossing"], station="ferry_landing"))
    w, d, dy = 5.0, 12.0, 0.9
    # a reed mat over the deck, bundle rails, the booth dressed in reed (corner bundles, eave fringe)
    p.box("mat", (0.0, dy + 0.012, 1.2), (w - 0.3, 0.024, d - 3.4), collide=False)
    for xx in (-w / 2 + 0.05, w / 2 - 0.05):
        p.tube("trim", (xx, dy + 0.9, -d / 2 + 4.0), (xx, dy + 0.9, d / 2 - 0.8), 0.07, n=6)
        for zz in np.linspace(-d / 2 + 4.0, d / 2 - 0.8, 5):
            p.cyl("timber", xx, dy, zz, 0.05, 0.9, n=6, collide=False)
    bx0, bx1, bz0, bz1 = -w / 2 + 0.1, -w / 2 + 3.5, -d / 2 + 0.2, -d / 2 + 3.2
    for (x, z) in ((bx0, bz0), (bx1, bz0), (bx0, bz1), (bx1, bz1)):
        p.cyl("trim", x, dy, z, 0.1, 2.7 + 0.1, n=8, collide=False)
    # the ferry boat alongside, a bench under a mat awning, the signal pole with a fish-head pennant
    totora_boat(p, w / 2 + 1.1, 1.6, L=6.4, W=1.6, y=0.0)
    p.tube("rope", (w / 2 - 0.05, dy + 0.5, 3.6), (w / 2 + 0.9, 0.75, 3.8), 0.015, n=4)
    p.bench(-w / 2 + 0.45, 1.0, 2.2, 0.42, 0.45, ry=PI / 2)
    p.quad("mat", [(-w / 2 + 0.05, dy + 2.4, -0.3), (-w / 2 + 0.05, dy + 2.4, 2.3), (-w / 2 + 1.25, dy + 2.0, 2.3), (-w / 2 + 1.25, dy + 2.0, -0.3)])
    for zz in (-0.25, 2.25):
        p.tube("trim", (-w / 2 + 1.2, dy, zz), (-w / 2 + 1.2, dy + 2.02, zz), 0.04, n=5)
    p.tube("timber", (w / 2 - 0.3, dy, d / 2 - 0.3), (w / 2 - 0.3, dy + 4.2, d / 2 - 0.3), 0.05, n=6)
    p.quad("band", [(w / 2 - 0.3, dy + 4.1, d / 2 - 0.3), (w / 2 + 0.5, dy + 3.9, d / 2 - 0.3), (w / 2 - 0.3, dy + 3.6, d / 2 - 0.3)])
    p.room("landing_deck", -w / 2, -d / 2 + 3.4, w / 2, d / 2, dy, dy + 2.5, enclosed=False, fixtures=0)
    return p


def rl_dye_yard() -> Piece:
    p = new("rl_dye_yard", RL, "workshop", "Reed Lake dye yard", "dye_yard", "weavers and dyers",
            inputs=["cloth", "reed", "dyestuff", "mordant", "lake_water", "reed_fuel"], outputs=["dyed_cloth", "dyed_reed"],
            station="dye_pot")
    rl_island(p, 9.2, 7.2)
    hx0, hx1, hz0, hz1 = -7.6, -3.0, -3.6, 1.0
    ix0, iz0, ix1, iz1, top, _ = rl_hut(p, hx0, hz0, hx1, hz1, 2.7, axis="z", room="stock_hut",
                                        sides={"front": [Opening(0.0, kind="door")], "left": [Opening(0.0, kind="window")]})
    y = p.y0
    rl_awning(p, -5.3, hz1, y + 2.55)
    p.sacks(ix0 + 0.5, iz0 + 0.5, 4)
    p.shelves(ix1 - 0.22, iz0 + 1.0, 1.6, 0.36, 1.7, ry=-PI / 2, n=3, goods="jars")
    jar(p, ix0 + 0.45, iz1 - 0.9, r=0.26, h=0.7, lid="mat")
    # stock -> the mordant pot and two dye pots over fires on a clay platform -> rinse trough -> drying racks -> bales
    with p.fitting("dye platform"):
        p.box("earth", (1.0, 0.2 + 0.17, -3.4), (5.0, 0.34, 1.6), chamfer=True)
        p.box("liquid", (1.0, 0.2 + 0.35, -3.0), (4.2, 0.02, 0.5), collide=False)
    for (x, liq) in ((-0.6, "liquid"), (1.0, "fabric"), (2.6, "band")):
        jar(p, x, -3.4, r=0.5, h=0.62, y=0.54, liquid=liq)
    p.fixture((1.0, 1.2, -2.6), kind="hearth", floor_y=0.2, ceil_y=3.0, rng=5.0, amp=0.6, interior=False)
    log_trough(p, 5.2, -1.6, 1.8, ry=PI / 2, y=0.2)
    for (x, z, hang) in ((-0.6, 2.4, "fabric"), (1.8, 2.8, "band"), (4.2, 2.4, "mat")):
        p.rack(x, z, 2.0, 2.1, y=0.2, hangs=hang, n=3)
    with p.fitting("bales"):
        for k in range(3):
            p.box("fabric" if k % 2 else "band", (-2.0, 0.2 + 0.18 + k * 0.34, 4.6), (1.0, 0.32, 0.7), ry=0.1 * k, chamfer=True)
        p._collide_box((-2.0, 0.2 + 0.5, 4.6), (1.1, 1.0, 0.9), None)
    reed_stack(p, 6.4, 1.8, L=2.0, n=3, ry=PI / 2, y=0.2)
    reed_fence(p, (-2.2, -5.4), (7.0, -5.4), 1.9)
    reed_fence(p, (7.6, -4.8), (7.6, 0.4), 1.9)
    p.room("yard", -2.4, -5.2, 7.4, 5.4, 0.2, 2.6, enclosed=False, fixtures=0)
    return p


def rl_mill() -> Piece:
    p = new("rl_mill", RL, "workshop", "Reed Lake quern mill", "mill", "granary keepers and millers",
            inputs=["grain", "quinoa"], outputs=["flour", "meal"], station="millstones")
    rl_island(p, 6.6, 6.0)
    x0, x1, z0, z1 = -3.75, 3.75, -4.0, 4.0
    ix0, iz0, ix1, iz1, top, _ = rl_hut(
        p, x0, z0, x1, z1, 2.9, axis="z", pitch=45.0, room="mill_floor", fixtures=2,
        sides={"front": [Opening(-1.8, kind="door")], "left": [Opening(0.0, kind="window")], "right": [Opening(0.6, kind="window")]})
    y = p.y0
    rl_awning(p, -1.8, z1, y + 2.6)
    # grain from the granary (sacks at the door) -> the quern on its hurst, pushed round by the sweep -> the rocker
    # stone -> sieving -> meal baskets and sacks
    p.sacks(ix0 + 0.5, iz1 - 0.9, 4)
    quern_mill(p, 0.7, -0.8, r=0.62, sweep=1.85)
    with p.fitting("rocker stone"):
        p.box("stone", (2.6, y + 0.08, 2.3), (1.0, 0.16, 0.8), chamfer=True)
        p.lathe("stone", [(0.0, 0.0), (0.3, 0.02), (0.34, 0.14), (0.3, 0.24), (0.0, 0.26)], 2.6, y + 0.16, 2.3, n=12)
    with p.fitting("sieving table"):
        p.table(2.4, iz0 + 0.6, 1.6, 0.8, 0.8)
        for k in range(2):
            p.cyl("mat", 2.05 + k * 0.7, y + 0.81, iz0 + 0.6, 0.28, 0.08, n=12, collide=False)
    for k in range(3):
        basket(p, ix0 + 0.45, iz0 + 0.5 + k * 0.7, r=0.28, h=0.4, fill="cloth")
    p.sacks(ix0 + 1.4, iz0 + 0.45, 3)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# NOAH'S REGRET helpers
# ----------------------------------------------------------------------------------------------------------------------
def nr_posts(p: Piece, ox0, oz0, ox1, oz1, top, back_top=None):
    """Tarred timber corner posts at the shell's outer corners (back posts to the higher back eave of a lean-to)."""
    bt = top if back_top is None else back_top
    for (x, z, hh) in ((ox0, oz1, top), (ox1, oz1, top), (ox0, oz0, bt), (ox1, oz0, bt)):
        p.box("timber", (x, hh / 2, z), (0.24, hh, 0.24))


def patch(p: Piece, x, y, z, w, h, face="front"):
    """A rust-plate patch 2 cm proud of a wall's outer face, with rivet strips."""
    if face in ("front", "back"):
        p.box("rust", (x, y, z), (w, h, 0.02), collide=False)
    else:
        p.box("rust", (x, y, z), (0.02, h, w), collide=False)


def sail_awning(p: Piece, x0, x1, z_face, y_hi, depth=1.4, drop=0.45, red=False, side=1):
    """An old sail stretched from a wall (+z face when side=1) out over the ground on two tarred poles."""
    zo = z_face + side * 0.04
    zf = z_face + side * depth
    yl = y_hi - drop
    pts = [(x0, y_hi, zo), (x1, y_hi, zo), (x1, yl, zf), (x0, yl, zf)]
    p.quad("sailR" if red else "sail", pts)
    for xx in (x0 + 0.06, x1 - 0.06):
        p.box("timber", (xx, yl / 2, zf), (0.1, yl, 0.1))
        p.tube("rope", (xx, yl, zf), (xx + (0.4 if xx > (x0 + x1) / 2 else -0.4), 0.0, zf + side * 0.9), 0.012, n=4)


def jack(p: Piece, x, y, z, h=3.2):
    """Bloody Ruephus's blood-red jack on a tarred pole."""
    p.tube("timber", (x, y, z), (x, y + h, z), 0.045, n=6)
    p.quad("sailR", [(x, y + h - 0.05, z), (x + 1.2, y + h - 0.12, z + 0.04), (x + 1.2, y + h - 0.88, z + 0.04), (x, y + h - 0.8, z)])


def drum(p: Piece, x, z, y=0.0, r=0.3, h=0.88, lying=False, ry=0.0):
    with p.fitting("oil drum"):
        if lying:
            R = K.rot_y(ry) @ K.rot_z(PI / 2)
            p.mb.add_cylinder("rust", r, r, h, n_seg=12, center=(x, y + r, z), rot=R)
            for s in (-0.3, 0.3):
                d = K.rot_y(ry) @ np.array([s * h, 0.0, 0.0])
                p.mb.add_cylinder("rust", r + 0.012, r + 0.012, 0.035, n_seg=12, center=(x + d[0], y + r, z + d[2]), rot=R)
            p._collide_box((x, y + r, z), (h, 2 * r, 2 * r), K.rot_y(ry))
        else:
            p.cyl("rust", x, y, z, r, h, n=12)
            for s in (0.3, 0.7):
                p.cyl("rust", x, y + h * s, z, r + 0.012, 0.035, n=12, collide=False)


def flue(p: Piece, x, z, y0, y1, r=0.16):
    """A steel stove-pipe flue with a cowl."""
    p.cyl("metal", x, y0, z, r, y1 - y0, n=10, collide=False)
    p.cyl("rust", x, y1, z, r + 0.14, 0.05, n=10, collide=False)
    p.cyl("rust", x, y1 + 0.25, z, r + 0.2, 0.1, r_top=0.03, n=10, collide=False)
    for k in range(3):
        a = k / 3 * 2 * PI
        p.tube("metal", (x + r * math.cos(a), y1 + 0.03, z + r * math.sin(a)), (x + r * math.cos(a), y1 + 0.26, z + r * math.sin(a)), 0.012, n=3)


def drop_room(p: Piece, name: str) -> None:
    """Forget the whole-shell room build_shell recorded (built with fixtures=0) where partitions make their own."""
    for i, r in enumerate(p.rooms):
        if r["name"] == name:
            del p.rooms[i]
            return
    raise AssertionError(name)


def shed_top(st, d, top):
    """The high (back) eave of build_shell's lean-to over depth d."""
    return top + d * math.tan(math.radians(st.pitch_deg * 0.6))


# ----------------------------------------------------------------------------------------------------------------------
# NOAH'S REGRET pieces
# ----------------------------------------------------------------------------------------------------------------------
def nr_rum_still() -> Piece:
    p = new("nr_rum_still", NR, "workshop", "Ranjrum still-house", "brewhouse", "brewers",
            ruling="core/region/CONTINENTAL-SCOPE.md #20 (Port Mira / Hookfleet distil ranjrum and fence Noah's Regret's "
                   "prizes); s.'sugar-mill & spirit-still' (ranj + lime + fuel, copper alembic, casks)",
            inputs=["ranj_cane", "lime", "firewood", "water"], outputs=["ranjrum", "molasses", "bagasse"], station="pot_still")
    st = p.style
    w, d = 14.0, 9.0
    s = K.build_shell(p, w, d, front=[Opening(-3.5, kind="gate", w=2.6, h=2.8), Opening(2.4, kind="window")],
                      right=[Opening(0.0, kind="door")], room_name="still_house", fixtures=3)
    y = p.y0
    bt = shed_top(st, d, s.top)
    # the cane yard under an old sail (front left), cane stacked by the gate
    sail_awning(p, -7.0, -0.4, s.oz1, s.top - 0.3, depth=3.0, drop=0.6)
    with p.fitting("cane stack"):
        for c in range(3):
            for i in range(4 - c):
                zz = 6.1 + (i - (3 - c) / 2) * 0.24
                p.tube("reed", (-6.6, 0.12 + c * 0.21, zz), (-4.4, 0.12 + c * 0.21, zz), 0.12, n=6)
        p._collide_box((-5.5, 0.4, 6.1), (2.2, 0.8, 1.0), None)
    # the three-roller cane mill turned by a capstan sweep (left) -> the juice gutter -> the copper boiling bench
    with p.fitting("roller mill"):
        p.box("timber", (-5.3, y + 0.35, 0.9), (1.6, 0.7, 1.0))
        for k in range(3):
            p.cyl("metal", -5.8 + k * 0.5, y + 0.7, 0.9, 0.2, 0.85, n=12, collide=False)
        p.box("timber", (-5.3, y + 1.62, 0.9), (1.8, 0.14, 0.5), collide=False)
        p.cyl("timber", -5.3, y + 1.69, 0.9, 0.12, 0.9, n=8, collide=False)
        p.tube("timber", (-5.3, y + 2.4, 0.9), (-3.6, y + 2.15, 0.9), 0.06, n=6)
        p.box("plank", (-4.3, y + 0.6, -0.6), (0.24, 0.1, 2.6), rot=K.rot_x(0.12), collide=False)
    with p.fitting("boiling bench"):
        p.box("stone", (-2.2, y + 0.42, s.z0 + 0.65), (3.4, 0.84, 1.2))
        for k in range(2):
            p.box("liquid", (-3.0 + k * 1.6, y + 0.3, s.z0 + 1.26), (0.5, 0.36, 0.03), collide=False)
            p.vat(-3.0 + k * 1.6, s.z0 + 0.65, 0.48, 0.5, y=y + 0.84, role="bronze", hoops=False)
    flue(p, -2.2, s.z0 + 0.35, y + 0.84, bt + 1.0, r=0.18)
    # fermenting tuns -> the pot still -> the cask store along the right wall
    for (x, z) in ((0.4, s.z0 + 1.0), (2.2, s.z0 + 1.0), (0.4, s.z0 + 2.9)):
        p.tun(x, z, 0.78, 1.5)
    p.still(4.3, s.z0 + 1.0, ry=0.0, flue=False)                 # flue() below
    flue(p, 4.3, s.z0 + 0.55, y + 0.7, bt + 0.9, r=0.13)
    for z in (-2.6, -1.8, 1.0, 1.8, 2.6):
        p.barrel(s.x1 - 0.42, z, r=0.3, h=0.85)
    p.barrel(s.x1 - 1.1, 2.6, r=0.3, h=0.85)
    p.sacks(-0.6, -0.9, 3)
    # outside: the bagasse heap, drums by the side door, the jack, rust patches, tarred corner posts
    heap(p, 9.0, -2.4, 1.2, "reed")
    drum(p, 7.9, 1.6)
    drum(p, 8.3, 2.3)
    nr_posts(p, s.ox0, s.oz0, s.ox1, s.oz1, s.top, bt)
    patch(p, 0.6, y + 1.3, s.oz1 + 0.012, 1.2, 0.9)
    patch(p, 5.4, y + 0.8, s.oz1 + 0.012, 1.0, 0.7)
    patch(p, s.ox0 - 0.012, y + 1.5, -1.0, 1.4, 1.0, face="left")
    jack(p, s.ox1 - 0.5, s.top + 0.2, s.oz1 - 0.6)
    p.room("cane_yard", -7.0, s.oz1, -0.4, s.oz1 + 3.0, 0.0, 2.6, enclosed=False, fixtures=0)
    return p


def nr_slipway_yard() -> Piece:
    p = tpl(K.trade_boatyard, "nr_slipway_yard", NR, "Pirates' slipway yard", "boatyard", "shipwrights and boatbuilders",
            w=16.0, d=20.0, io_kw=dict(inputs=["timber", "salvaged_steel", "pitch", "rope", "sailcloth"],
                                        outputs=["boat", "refit"], station="slipway"))
    w, d = 16.0, 20.0
    y = p.y0
    sx0, sx1 = -w / 2 + 1.0, w / 2 - 5.0
    # the capstan that hauls hulls up the slip (at its head), the steam box for bending planks, the pitch kettle
    with p.fitting("capstan"):
        cx, cz = (sx0 + sx1) / 2, -d / 2 + 0.55
        p.cyl("metal", cx, y, cz, 0.32, 0.9, n=12)
        p.cyl("bronze", cx, y + 0.9, cz, 0.4, 0.12, n=12, collide=False)
        for k in range(4):
            a = k / 4 * 2 * PI
            p.tube("timber", (cx, y + 0.95, cz), (cx + 1.3 * math.cos(a), y + 0.95, cz + 1.3 * math.sin(a) * 0.4), 0.035, n=5)
        p.tube("rope", (cx, y + 0.5, cz + 0.3), (cx, y + 1.2, cz + 3.5), 0.02, n=4)
    with p.fitting("steam box"):
        p.box("rust", (5.6, y + 0.95, 1.2), (0.6, 0.6, 3.6))
        for zz in (-0.2, 2.6):
            for sxx in (-1, 1):
                p.box("timber", (5.6 + sxx * 0.25, y + 0.33, zz), (0.1, 0.66, 0.1), collide=False)
        drum(p, 5.6, 3.6, y=y, r=0.3, h=0.7)
        p.tube("metal", (5.6, y + 0.7, 3.6), (5.6, y + 0.95, 3.0), 0.05, n=6)
        p._collide_box((5.6, y + 0.6, 1.4), (0.7, 1.25, 4.1), None)
    with p.fitting("pitch kettle"):
        p.cyl("stone", 7.1, y, 0.0, 0.5, 0.3, n=12)
        p.lathe("metal", [(0.0, 0.0), (0.28, 0.02), (0.4, 0.3), (0.38, 0.55), (0.34, 0.55)], 7.1, y + 0.3, 0.0, n=12)
        p.cyl("liquid", 7.1, y + 0.78, 0.0, 0.32, 0.02, n=12, collide=False)
    drum(p, 7.2, 1.5, y=y)
    drum(p, 7.2, 2.4, y=y, lying=True)
    sail_awning(p, 4.9, 7.6, -1.0, 2.9, depth=5.4, drop=0.4, red=True)
    jack(p, sx1, y + 4.8, d / 2 - 0.5)
    p.room("steam_bay", 4.8, -1.0, 7.6, 4.4, y, y + 2.4, enclosed=False, fixtures=0)
    return p


def nr_forge() -> Piece:
    p = tpl(K.trade_smithy, "nr_forge", NR, "Pirates' forge", "smithy", "smiths and craftsmen", w=10.0, d=8.0,
            io_kw=dict(inputs=["salvaged_steel", "scrap_iron", "charcoal"], outputs=["cutlasses", "boat_hooks", "fittings", "tools"],
                       station="forge"))
    w, d, t = 10.0, 8.0, p.style.wall_t
    ix0, iz0, ix1, iz1 = -w / 2 + t, -d / 2 + t, w / 2 - t, d / 2 - t
    y = p.y0
    top = y + max(p.style.storey_h, p.style.door_h + 0.45, 2.6 + 0.4)
    bt = shed_top(p.style, d, top)
    # scrap Ancient steel outside the gate (the stock) -> the cutting bench and vice -> (the template's forge) ->
    # the grindstone -> the finished blades on the rack
    with p.fitting("scrap pile"):
        for k in range(6):
            p.box("rust", (-3.4 + (k % 3) * 0.5, 0.06 + k * 0.07, 5.3 + (k % 2) * 0.3), (1.3, 0.05, 0.9), ry=0.4 * k, collide=False)
        p.box("metal.ancient" if False else "wall_in", (-2.6, 0.3, 6.0), (1.4, 0.6, 0.05), rot=K.rot_x(-0.9), collide=False)
        p._collide_box((-3.0, 0.3, 5.5), (2.0, 0.6, 1.4), None)
    with p.fitting("cutting bench"):
        p.table(ix0 + 0.5, 1.2, 0.7, 1.8, 0.9, ry=0.0)
        p.box("metal", (ix0 + 0.6, y + 1.0, 0.6), (0.2, 0.14, 0.18), collide=False)
        p.box("metal", (ix0 + 0.6, y + 1.08, 0.6), (0.06, 0.05, 0.3), collide=False)
    with p.fitting("grindstone"):
        p.box("timber", (1.8, y + 0.35, iz0 + 0.6), (0.9, 0.1, 0.5))
        for s in (-1, 1):
            p.box("timber", (1.8 + s * 0.38, y + 0.2, iz0 + 0.6), (0.08, 0.4, 0.4), collide=False)
            p.box("timber", (1.8 + s * 0.12, y + 0.65, iz0 + 0.6), (0.05, 0.5, 0.06), collide=False)
        p.mb.add_cylinder("stone", 0.38, 0.38, 0.14, n_seg=16, center=(1.8, y + 0.85, iz0 + 0.6), rot=K.rot_z(PI / 2))
        p.tube("metal", (1.6, y + 0.85, iz0 + 0.6), (2.2, y + 0.85, iz0 + 0.6), 0.02, n=4)
    with p.fitting("cutlass rack"):
        p.box("timber", (ix1 - 0.08, y + 1.5, -1.8), (0.06, 1.0, 1.6))
        for k in range(6):
            zz = -2.45 + k * 0.26
            p.box("metal", (ix1 - 0.16, y + 1.35, zz), (0.02, 0.85, 0.05), rot=K.rot_z(0.06), collide=False)
            p.box("timber", (ix1 - 0.16, y + 1.82, zz), (0.04, 0.14, 0.05), collide=False)
        p._collide_box((ix1 - 0.12, y + 1.3, -1.8), (0.2, 1.3, 1.6), None)
    drum(p, ix1 - 0.4, iz0 + 0.5, y=y, r=0.28, h=0.8)
    nr_posts(p, -w / 2, -d / 2, w / 2, d / 2, top, bt)
    patch(p, 3.2, y + 1.6, d / 2 + 0.012, 1.4, 1.0)
    patch(p, -w / 2 - 0.012, y + 1.0, 1.4, 1.2, 0.8, face="left")
    sail_awning(p, -1.6, 1.6, d / 2, top - 0.35, depth=1.6, drop=0.35)
    jack(p, w / 2 - 0.5, top + 0.15, d / 2 - 0.6)
    return p


def nr_bakery_galley() -> Piece:
    p = new("nr_bakery_galley", NR, "workshop", "Biscuit bakery (the galley ovens)", "bakery", "bakers",
            inputs=["flour", "water", "salt", "firewood"], outputs=["ship_biscuit", "bread"], station="oven")
    st = p.style
    w, d = 11.0, 8.0
    s = K.build_shell(p, w, d, front=[Opening(-3.0, kind="door"), Opening(2.6, kind="window", w=1.4, h=1.0, sill=1.0, shutters=True)],
                      room_name="bakehouse", fixtures=2)
    y = p.y0
    bt = shed_top(st, d, s.top)
    # flour barrels and sacks, the water cask -> the dough trough -> the biscuit brake -> the docking table -> two steel
    # ship's ovens -> the cooling rack -> biscuit casks -> the sale hatch
    for (x, z) in ((s.x0 + 0.45, s.z0 + 0.45), (s.x0 + 1.15, s.z0 + 0.45), (s.x0 + 0.45, s.z0 + 1.15)):
        p.barrel(x, z, r=0.3, h=0.85)
    p.sacks(s.x0 + 0.6, s.z0 + 2.2, 3)
    with p.fitting("water cask"):
        p.tun(s.x0 + 0.55, s.z0 + 3.4, 0.4, 1.1, ry=PI / 2, lying=True)
    with p.fitting("dough trough"):
        p.box("plank", (-2.6, y + 0.4, -1.4), (2.0, 0.8, 0.7))
        p.box("cloth", (-2.6, y + 0.81, -1.4), (1.9, 0.02, 0.6), collide=False)
    with p.fitting("biscuit brake"):
        p.table(-0.4, -1.4, 1.8, 0.8, 0.85)
        p.tube("timber", (-1.3, y + 0.95, -1.4), (0.6, y + 1.1, -1.4), 0.07, n=6)
        p.box("timber", (-1.3, y + 1.0, -1.4), (0.12, 0.3, 0.12), collide=False)
    with p.fitting("docking table"):
        p.table(0.8, 0.6, 1.8, 0.9, 0.85)
        for i in range(4):
            for j in range(2):
                p.box("earth", (0.2 + i * 0.4, y + 0.865, 0.4 + j * 0.4), (0.3, 0.02, 0.3), collide=False)
    for ox in (1.4, 3.6):
        with p.fitting("steel oven"):
            p.box("stone", (ox, y + 0.3, s.z0 + 0.7), (1.8, 0.6, 1.3))
            p.box("rust", (ox, y + 1.15, s.z0 + 0.7), (1.6, 1.1, 1.2))
            p.box("liquid", (ox, y + 1.05, s.z0 + 1.31), (0.7, 0.45, 0.02), collide=False)
            p.box("metal", (ox, y + 1.35, s.z0 + 1.33), (0.8, 0.05, 0.04), collide=False)
        flue(p, ox, s.z0 + 0.5, y + 1.7, bt + 0.8, r=0.14)
        p.fixture((ox, y + 1.1, s.z0 + 1.6), kind="hearth", floor_y=y, ceil_y=s.top, rng=4.0, amp=0.6)
    p.rack(s.x1 - 0.5, 0.0, 1.8, 1.8, ry=PI / 2, n=4)
    for (x, z) in ((3.4, 2.9), (4.1, 2.9), (4.7, 2.2)):
        p.barrel(x, z, r=0.28, h=0.75)
    p.counter(2.0, s.z1 - 0.35, 1.6, 0.5, 1.0)
    nr_posts(p, s.ox0, s.oz0, s.ox1, s.oz1, s.top, bt)
    patch(p, -0.6, y + 1.5, s.oz1 + 0.012, 1.2, 0.8)
    patch(p, s.ox1 + 0.012, y + 1.2, 1.4, 1.4, 1.0, face="right")
    sail_awning(p, 1.4, 3.8, s.oz1, s.top - 0.3, depth=1.4, drop=0.4)
    drum(p, s.ox1 + 0.6, 2.4)
    return p


def nr_smokehouse() -> Piece:
    p = new("nr_smokehouse", NR, "workshop", "Pirates' smokehouse and butchery", "butcher", "butchers",
            inputs=["livestock", "fish", "salt", "firewood"], outputs=["salt_pork", "smoked_fish", "hams", "hides"],
            station="smoke_chamber")
    st = p.style
    w, d = 9.0, 8.0
    s = K.build_shell(p, w, d, front=[Opening(-2.0, kind="door"), Opening(2.0, kind="window", w=1.3, h=1.0, sill=1.0, shutters=True)],
                      room_name="smokehouse", fixtures=0)
    drop_room(p, "smokehouse")
    y = p.y0
    bt = shed_top(st, d, s.top)
    zp = -0.8
    p.wall((s.x0, zp), (s.x1, zp), s.top - y - 0.02, t=0.15, y0=y,
           openings=[Opening(-2.0, kind="door", w=1.0, out=1, approach=1.2, inside=1.2, style="banded")], role="wall_in", probe=False)
    # butchery: the block and the dressing table -> brine barrels -> the joints rail -> sale at the hatch
    p.block(0.6, 0.9)
    p.table(2.4, 0.5, 1.4, 0.8, 0.9)
    for z in (0.2, 0.9, 1.6, 2.3):
        p.barrel(s.x0 + 0.42, z, r=0.3, h=0.85)
    p.sacks(s.x0 + 0.5, 3.1, 2)
    p.hooks_rail((s.x1 - 0.3, y + 2.4, 2.6), (s.x1 - 0.3, y + 2.4, -0.2), n=5, carcass=2)
    p.counter(2.0, s.z1 - 0.35, 1.4, 0.5, 1.0)
    p.room("butchery", s.x0, zp + 0.08, s.x1, s.z1, y, s.top - 0.02, fixtures=1)
    # the smoke chamber: fire pit, two rails of hams and fish, a cowl through the roof
    p.pit(0.6, -2.3, 1.4, 1.1, 0.3, role="stone", liquid=False)
    p.box("liquid", (0.6, y + 0.28, -2.3), (0.9, 0.02, 0.6), collide=False)
    p.hooks_rail((-1.2, y + 2.35, -1.6), (s.x1 - 0.4, y + 2.35, -1.6), n=5, carcass=3)
    p.hooks_rail((s.x0 + 0.4, y + 2.35, -3.1), (s.x1 - 0.4, y + 2.35, -3.1), n=7, carcass=4)
    p.rack(-3.55, -2.6, 1.6, 1.9, ry=PI / 2, hangs="hide", n=3)
    p.fixture((0.6, y + 0.6, -2.3), kind="hearth", floor_y=y, ceil_y=s.top, rng=4.0, amp=0.5)
    p.room("smoke_chamber", s.x0, s.z0, s.x1, zp - 0.08, y, s.top - 0.02, fixtures=1)
    flue(p, 0.6, -2.3, bt - 0.2, bt + 1.1, r=0.24)
    # outside: tarred planks clad the smoke chamber's back, a hide pile, a drum, the corner posts
    for k in range(7):
        p.box("timber", (s.ox0 + 0.6 + k * 1.3, y + 1.4, s.oz0 - 0.03), (1.2, 2.8, 0.04), collide=False)
    with p.fitting("hide pile"):
        p.box("hide", (s.ox1 + 0.9, 0.18, -1.6), (1.0, 0.36, 1.2), chamfer=True)
    drum(p, s.ox1 + 0.7, 1.0)
    nr_posts(p, s.ox0, s.oz0, s.ox1, s.oz1, s.top, bt)
    patch(p, -0.4, y + 1.6, s.oz1 + 0.012, 1.0, 0.8)
    sail_awning(p, 1.0, 3.0, s.oz1, s.top - 0.3, depth=1.3, drop=0.35, red=True)
    return p


def nr_tannery() -> Piece:
    p = tpl(K.trade_tannery, "nr_tannery", NR, "Pirates' tannery", "tannery", "tanners", w=14.0, d=11.0,
            io_kw=dict(inputs=["hides", "bark", "lime", "salt_water"], outputs=["leather", "sealskin"], station="tan_pit"))
    w, d = 14.0, 11.0
    y = p.y0
    # the beam house: fleshing beams; drums of lime soak and a bark heap in the yard; finished leather stacked
    for xx in (0.0, 1.8):
        with p.fitting("fleshing beam"):
            p.tube("timber", (xx, y + 0.25, -4.6), (xx, y + 1.0, -3.3), 0.13, n=8)
            for sx in (-0.25, 0.25):
                p.tube("timber", (xx + sx, y, -4.55), (xx, y + 0.3, -4.55), 0.04, n=5)
            p.tube("timber", (xx, y, -3.45), (xx, y + 0.95, -3.45), 0.05, n=5)
            p.box("hide", (xx, y + 0.72, -3.85), (0.5, 0.03, 0.9), rot=K.rot_x(-0.52), collide=False)
    with p.fitting("leather stack"):
        for k in range(5):
            p.box("hide", (3.6, y + 0.05 + k * 0.05, -1.4), (0.9, 0.04, 0.7), ry=0.15 * k, collide=False)
        p._collide_box((3.6, y + 0.14, -1.4), (1.0, 0.28, 0.9), None)
    for (x, z) in ((2.6, 1.1), (3.4, 1.1), (2.6, 1.8)):
        drum(p, x, z, y=0.0, r=0.32, h=0.9)
    heap(p, 5.5, 1.3, 0.8, "timber")
    sail_awning(p, -6.4, -2.0, -0.5, 2.7, depth=4.2, drop=0.6)
    nr_posts(p, -w / 2, -d / 2, w / 2, -d / 2 + 5.0, y + p.style.storey_h, shed_top(p.style, 5.0, y + p.style.storey_h))
    jack(p, w / 2 - 0.4, 0.0, d / 2 - 0.4, h=4.2)
    return p


def nr_watch_house() -> Piece:
    p = new("nr_watch_house", NR, "watch_house", "Pirates' watch house", "barracks", "town guard",
            inputs=["food", "arms", "lamp_oil"], outputs=["watch", "arrests"], station="watch_desk")
    st = p.style
    w, d = 9.0, 7.0
    t = st.wall_t
    ix0, iz0 = -w / 2 + t, -d / 2 + t
    s = K.build_shell(p, w, d, storeys=2, front=[Opening(1.8, kind="door", style="banded")], room_name="duty_room", fixtures=2,
                      stair={"x": ix0 + 0.6, "z": iz0 + 0.05, "dir": "+z", "w": 1.0})
    y = p.y0
    fl1 = s.floors[1]
    bt = shed_top(st, d, s.top)
    # duty room: the desk facing the door, the arms rack, a bench; the lock-up behind bars at the back right
    p.desk(0.2, 0.9, 1.4, 0.7, ry=PI)
    p.bench(-1.1, s.z1 - 0.35, 1.4)
    with p.fitting("arms rack"):
        p.rack(s.x1 - 0.3, 1.2, 1.6, 2.0, ry=PI / 2)
        for k in range(5):
            p.tube("timber", (s.x1 - 0.22, y + 0.05, 0.6 + k * 0.3), (s.x1 - 0.26, y + 2.3, 0.6 + k * 0.3), 0.02, n=4)
            p.cyl("metal", s.x1 - 0.26, y + 2.3, 0.6 + k * 0.3, 0.03, 0.22, r_top=0.0, n=4, collide=False)
    xc, zc = 0.9, -1.1
    p.wall((xc, s.z0), (xc, zc), s.floors[1] - y - 0.02, t=0.15, y0=y, role="wall_in", probe=False)
    p.cell_front((xc + 0.08, zc), (s.x1, zc), min(s.floors[1] - y - 0.25, 2.6), gate_u=-0.6, gate_w=0.95, cell="lockup")
    p.bench((xc + s.x1) / 2, s.z0 + 0.35, 2.2, 0.5, 0.45)
    drum(p, s.x1 - 0.35, zc - 0.5, y=y, r=0.2, h=0.45)
    p.room("lockup", xc + 0.08, s.z0, s.x1, zc - 0.06, y, fl1 - 0.2, fixtures=1)
    # upstairs: the bunk room
    p.bunk(1.0, s.z0 + 1.2, y=fl1)
    p.bunk(2.6, s.z0 + 1.2, y=fl1)
    p.chest(3.6, s.z1 - 0.5, y=fl1)
    p.table(0.6, s.z1 - 1.2, 1.4, 0.8, y=fl1)
    # outside: the bell gallows, the jack, patches, posts
    with p.fitting("bell gallows"):
        bx, bz = 3.9, s.oz1 + 1.2
        p.box("timber", (bx, 1.6, bz), (0.18, 3.2, 0.18))
        p.box("timber", (bx - 0.45, 3.1, bz), (1.0, 0.14, 0.14), collide=False)
        p.lathe("bronze", [(0.0, 0.0), (0.24, 0.0), (0.2, 0.15), (0.13, 0.42), (0.0, 0.46)], bx - 0.75, 2.5, bz, n=12)
        p.tube("rope", (bx - 0.75, 2.5, bz), (bx - 0.75, 1.1, bz + 0.1), 0.012, n=4)
    nr_posts(p, s.ox0, s.oz0, s.ox1, s.oz1, s.top, bt)
    patch(p, -2.0, y + 1.6, s.oz1 + 0.012, 1.2, 0.9)
    patch(p, -2.4, fl1 + 1.4, s.oz1 + 0.012, 1.0, 0.7)
    jack(p, s.ox0 + 0.5, s.top + 0.2, s.oz1 - 0.6, h=3.6)
    return p


def nr_beacon_room() -> Piece:
    p = new("nr_beacon_room", NR, "beacon_room", "Harbour-mouth beacon keeper's tower", "beacon", "lighthouse keepers",
            ruling=f"{KRA} Wave 3 no. 5; NR_TRADES 'lighthouse keepers' gap (the beacons drawn in 40-nr-hull.js are unmanned)",
            inputs=["lamp_oil", "wicks", "firewood"], outputs=["harbour_light", "signals"], station="beacon_lantern")
    w = 6.5
    t = p.style.wall_t
    ix0, iz0 = -w / 2 + t, -w / 2 + t
    s = K.build_shell(p, w, w, storeys=2, roof="flat", front=[Opening(1.4, kind="door", style="iron")], room_name="keeper_room",
                      fixtures=1, stair={"x": ix0 + 0.55, "z": iz0 + 0.05, "dir": "+z", "w": 0.9})
    y = p.y0
    fl1 = s.floors[1]
    top = s.top
    # ground: the oil store by the door, the keeper's bunk, table and log desk
    for z in (0.5, 1.2):
        p.barrel(s.x1 - 0.36, z, r=0.3, h=0.85)
    p.bed(s.x1 - 0.55, s.z0 + 1.1, w=0.9, l=1.9)
    p.table(0.4, -0.9, 1.2, 0.7)
    p.desk(0.2, s.z0 + 0.45, 1.2, 0.6)
    # upstairs: the lamp room (oil cans, wick chest, the trimmer's bench), the ladder to the roof hatch
    p.shelves(s.x1 - 0.22, 0.6, 1.6, 0.36, 1.8, ry=-PI / 2, n=4, goods="jars", y=fl1)
    p.chest(0.4, s.z1 - 0.45, y=fl1)
    p.table(0.8, -1.0, 1.2, 0.6, 0.85, y=fl1)
    hx, hz = s.x1 - 0.7, s.z0 + 0.7
    p.ladder(hx, hz, fl1, top + 0.25, ry=0.0)
    p.box("timber", (hx, top + 0.27, hz), (0.9, 0.04, 0.9), collide=False)
    # roof: a railing round the leads and the beacon lantern (six posts, a cowl, the fire basket and reflector)
    yr = top + 0.25
    m = 0.18
    for a, b in (((s.ox0 + m, s.oz1 - m), (s.ox1 - m, s.oz1 - m)), ((s.ox1 - m, s.oz0 + m), (s.ox0 + m, s.oz0 + m)),
                 ((s.ox0 + m, s.oz0 + m), (s.ox0 + m, s.oz1 - m)), ((s.ox1 - m, s.oz1 - m), (s.ox1 - m, s.oz0 + m))):
        p.balustrade(a, b, yr, h=1.0, role="metal", spacing=0.3)
    with p.fitting("beacon lantern"):
        p.cyl("stone", 0.0, yr, 0.0, 0.9, 0.3, n=12)
        for k in range(6):
            a = k / 6 * 2 * PI
            p.tube("metal", (0.85 * math.cos(a), yr + 0.3, 0.85 * math.sin(a)), (0.85 * math.cos(a), yr + 2.2, 0.85 * math.sin(a)), 0.04, n=5)
        p.cyl("rust", 0.0, yr + 2.2, 0.0, 1.15, 0.5, r_top=0.15, n=12, collide=False)
        p.cyl("metal", 0.0, yr + 2.7, 0.0, 0.1, 0.5, n=8, collide=False)
        p.lathe("metal", [(0.0, 0.0), (0.12, 0.0), (0.5, 0.42), (0.46, 0.44), (0.0, 0.1)], 0.0, yr + 0.9, 0.0, n=14)
        p.cyl("earth", 0.0, yr + 1.2, 0.0, 0.4, 0.06, n=12, collide=False)
        p.lathe("bronze", [(0.0, 0.0), (0.4, 0.08), (0.62, 0.5), (0.58, 0.52), (0.0, 0.04)], 0.0, yr + 0.85, -0.55, n=14,
                theta0=0.6 * PI, theta1=1.4 * PI)
        p.tube("metal", (0.0, yr + 0.3, 0.0), (0.0, yr + 0.9, 0.0), 0.05, n=6)
    p.fixture((0.0, yr + 1.4, 0.0), kind="hearth", floor_y=yr, ceil_y=yr + 2.6, rng=8.0, amp=1.0, interior=False)
    p.room("lantern_deck", s.ox0, s.oz0, s.ox1, s.oz1, yr, yr + 2.4, enclosed=False, fixtures=0)
    nr_posts(p, s.ox0, s.oz0, s.ox1, s.oz1, top)
    patch(p, -1.2, y + 1.5, s.oz1 + 0.012, 1.2, 0.8)
    patch(p, s.ox0 - 0.012, fl1 + 1.3, 0.8, 1.0, 0.8, face="left")
    jack(p, s.ox0 + 0.35, yr, s.oz1 - 0.35, h=3.0)
    drum(p, s.ox1 + 0.6, 1.8)
    return p


def nr_fish_dock() -> Piece:
    p = tpl(K.trade_fish_dock, "nr_fish_dock", NR, "Pirates' fish dock", "fish_dock", "fishers", w=10.0, d=14.0, deck_y=1.2,
            io_kw=dict(inputs=["salt", "nets", "barrels"], outputs=["fish", "salt_fish", "dried_fish"], station="gutting_table"))
    w, d, dy = 10.0, 14.0, 1.2
    # more fish racks, a net reel, a davit at the deck's end, salt barrels and drums
    for x in (-4.0, 4.0):
        with p.fitting("fish rack"):
            p.rack(x, 2.2, 1.6, 1.9, ry=PI / 2, y=dy, n=3)
            for k in range(6):
                p.sphere("hide", (x, dy + 1.3, 1.6 + k * 0.24), 0.06, scale=(0.5, 3.2, 1.1), n=6)
    with p.fitting("net reel"):
        for s in (-1, 1):
            p.box("timber", (-2.2 + s * 0.8, dy + 0.5, 5.6), (0.1, 1.0, 0.5), collide=False)
        p.mb.add_cylinder("rope", 0.35, 0.35, 1.4, n_seg=14, center=(-2.2, dy + 0.75, 5.6), rot=K.rot_z(PI / 2))
        p.mb.add_cylinder("timber", 0.05, 0.05, 1.8, n_seg=6, center=(-2.2, dy + 0.75, 5.6), rot=K.rot_z(PI / 2))
        p._collide_box((-2.2, dy + 0.55, 5.6), (1.8, 1.1, 0.8), None)
    with p.fitting("davit"):
        p.tube("timber", (w / 2 - 0.4, dy, d / 2 - 0.6), (w / 2 - 0.4, dy + 3.6, d / 2 - 0.6), 0.1, n=8)
        p.tube("timber", (w / 2 - 0.4, dy + 3.4, d / 2 - 0.6), (w / 2 + 1.2, dy + 3.1, d / 2 - 0.6), 0.07, n=6)
        p.tube("rope", (w / 2 + 1.15, dy + 3.1, d / 2 - 0.6), (w / 2 + 1.15, dy + 0.6, d / 2 - 0.6), 0.015, n=4)
        p.lathe("metal", [(0.0, 0.0), (0.1, 0.0), (0.1, 0.12), (0.0, 0.12)], w / 2 + 1.15, dy + 3.0, d / 2 - 0.6, n=8)
    for (x, z) in ((3.6, -3.0), (4.2, -3.6)):
        p.barrel(x, z, y=dy, r=0.3, h=0.85)
    drum(p, -3.8, -0.9, y=dy)
    drum(p, -3.2, -0.6, y=dy, lying=True, ry=0.3)
    sail_awning(p, -2.5, 2.5, -d / 2 + 6.4, dy + 2.9, depth=1.3, drop=0.35)
    jack(p, -w / 2 + 0.3, dy, d / 2 - 0.3, h=3.4)
    return p


def nr_granary_mill() -> Piece:
    p = new("nr_granary_mill", NR, "workshop", "Granary and capstan mill", "mill", "granary keepers and millers",
            inputs=["grain"], outputs=["flour", "meal", "stored_grain"], station="millstones")
    st = p.style
    w, d = 10.0, 8.0
    t = st.wall_t
    ix1, iz0 = w / 2 - t, -d / 2 + t
    s = K.build_shell(p, w, d, storeys=2, storey_h=3.4, front=[Opening(-2.4, kind="gate", w=2.2, h=2.6)],
                      room_name="mill_floor", fixtures=2, stair={"x": ix1 - 0.6, "z": iz0 + 0.05, "dir": "+z", "w": 1.0})
    y = p.y0
    fl1 = s.floors[1]
    bt = shed_top(st, d, s.top)
    # ground: grain comes down the chute -> the millstones, turned by a salvaged ship's capstan through a lay shaft ->
    # the meal spout and sacks -> the sifting table
    quern_mill(p, 0.4, -1.6, r=0.7, sweep=0.0)
    with p.fitting("capstan"):
        cx, cz = -2.7, -1.6
        p.cyl("metal", cx, y, cz, 0.34, 1.0, n=12)
        p.cyl("bronze", cx, y + 1.0, cz, 0.44, 0.14, n=12, collide=False)
        for k in range(4):
            a = k / 4 * 2 * PI + PI / 4
            p.tube("timber", (cx, y + 1.05, cz), (cx + 1.25 * math.cos(a), y + 1.05, cz + 1.25 * math.sin(a)), 0.04, n=5)
        p.tube("metal", (cx, y + 1.25, cz), (0.4, y + 1.25, cz), 0.05, n=6)
        p.cyl("timber", 0.4, y + 1.18, cz, 0.3, 0.14, n=12, collide=False)
        p.box("timber", (0.4, y + 1.8, cz), (0.14, 1.2, 0.14), collide=False)
    p.sacks(1.6, -0.6, 4)
    with p.fitting("grain chute"):
        p.box("plank", (-0.4, fl1 - 0.6, -2.9), (0.35, 0.12, 1.6), rot=K.rot_x(0.9), collide=False)
    with p.fitting("sifting table"):
        p.table(2.4, 1.6, 1.6, 0.8, 0.85)
        for k in range(2):
            p.cyl("mat" if False else "cloth", 2.05 + k * 0.7, y + 0.86, 1.6, 0.28, 0.07, n=12, collide=False)
    # upstairs: the granary bins along the back and left walls, a hoist door in the front wall with its beam outside
    for k in range(3):
        with p.fitting("grain bin"):
            bx = s.x0 + 0.85 + k * 1.75
            p.box("plank", (bx, fl1 + 0.6, s.z0 + 0.8), (1.6, 1.2, 1.5))
            p.box("earth", (bx, fl1 + 1.21, s.z0 + 0.8), (1.45, 0.02, 1.35), collide=False)
    p.sacks(s.x0 + 0.6, 1.2, 4, y=fl1)
    p.crates(-1.2, 1.4, 3, y=fl1)
    with p.fitting("hoist"):
        hz = s.oz1 + 1.0
        p.box("timber", (2.4, fl1 + 2.2, s.oz1 + 0.45), (0.18, 0.18, 1.3), collide=False)
        p.cyl("metal", 2.4, fl1 + 2.0, hz - 0.05, 0.08, 0.12, n=8, collide=False)
        p.tube("rope", (2.4, fl1 + 2.0, hz), (2.4, 0.9, hz), 0.015, n=4)
        p.sacks(2.4, hz, 1, y=0.6)
    nr_posts(p, s.ox0, s.oz0, s.ox1, s.oz1, s.top, bt)
    patch(p, 2.4, y + 1.6, s.oz1 + 0.012, 1.4, 1.0)
    patch(p, -0.4, fl1 + 1.2, s.oz1 + 0.012, 1.2, 0.8)
    jack(p, s.ox1 - 0.5, s.top + 0.15, s.oz1 - 0.6)
    return p


def nr_ferry_stage() -> Piece:
    p = tpl(K.trade_ferry_stage, "nr_ferry_stage", NR, "Pirates' ferry stage (on drums)", "ferry_stage", "ferrymen",
            w=6.0, d=12.0, deck_y=1.0, io_kw=dict(inputs=["fares"], outputs=["crossing"], station="ferry_landing"))
    w, d, dy = 6.0, 12.0, 1.0
    # floated on oil drums lashed under the deck between the piles
    for k in range(6):
        z = -d / 2 + 1.0 + k * 2.0
        for x in (-1.6, 1.6):
            with p.fitting("float drums"):
                R = K.rot_z(PI / 2)
                p.mb.add_cylinder("rust", 0.32, 0.32, 1.5, n_seg=12, center=(x, 0.345, z), rot=R)
                p.mb.add_cylinder("rust", 0.335, 0.335, 0.04, n_seg=12, center=(x - 0.45, 0.345, z), rot=R)
                p.mb.add_cylinder("rust", 0.335, 0.335, 0.04, n_seg=12, center=(x + 0.45, 0.345, z), rot=R)
                p._collide_box((x, 0.345, z), (1.5, 0.67, 0.67), None)
    # the ferry bell on its post, the waiting bench under a sail, a rowing punt alongside
    with p.fitting("ferry bell"):
        bx, bz = w / 2 - 0.4, -d / 2 + 4.0
        p.box("timber", (bx, dy + 1.3, bz), (0.14, 2.6, 0.14))
        p.box("timber", (bx - 0.3, dy + 2.5, bz), (0.6, 0.1, 0.1), collide=False)
        p.lathe("bronze", [(0.0, 0.0), (0.18, 0.0), (0.15, 0.1), (0.1, 0.3), (0.0, 0.33)], bx - 0.5, dy + 2.0, bz, n=10)
    p.bench(-w / 2 + 0.5, 1.4, 2.2, 0.42, 0.45, ry=PI / 2)
    sail_awning(p, -w / 2 + 0.05, -w / 2 + 1.5, 0.2, dy + 2.4, depth=0.0, drop=0.0) if False else None
    p.quad("sail", [(-w / 2 + 0.05, dy + 2.5, 0.2), (-w / 2 + 0.05, dy + 2.5, 2.6), (-w / 2 + 1.4, dy + 2.1, 2.6), (-w / 2 + 1.4, dy + 2.1, 0.2)])
    for zz in (0.25, 2.55):
        p.box("timber", (-w / 2 + 1.35, dy + 1.05, zz), (0.08, 2.1, 0.08))
    with p.fitting("punt"):
        px, pz = w / 2 + 1.2, 2.0
        p.box("plank", (px, 0.12, pz), (1.3, 0.12, 5.0))
        for sx in (-1, 1):
            p.box("plank", (px + sx * 0.62, 0.34, pz), (0.06, 0.44, 5.0))
        for sz in (-1, 1):
            p.box("plank", (px, 0.34, pz + sz * 2.47), (1.3, 0.44, 0.06))
        p.box("plank", (px, 0.42, pz + 0.6), (1.2, 0.05, 0.3), collide=False)
        p.tube("timber", (px - 0.2, 0.45, pz - 1.5), (px + 0.3, 0.5, pz + 1.8), 0.03, n=5)
        p.tube("rope", (w / 2 - 0.1, dy + 0.4, 3.0), (px - 0.6, 0.55, pz + 1.0), 0.015, n=4)
    jack(p, -w / 2 + 0.3, dy, d / 2 - 0.3)
    p.room("landing_deck", -w / 2, -d / 2 + 3.2, w / 2, d / 2, dy, dy + 2.5, enclosed=False, fixtures=0)
    return p


def nr_reading_room() -> Piece:
    p = new("nr_reading_room", NR, "school", "Reading room and navigation school", "school", "teachers and scholars",
            inputs=["books", "charts", "paper", "ink", "lamp_oil"], outputs=["schooling", "navigators"], station="lectern")
    st = p.style
    w, d = 11.0, 8.0
    s = K.build_shell(p, w, d, front=[Opening(-3.4, kind="door")], room_name="school", fixtures=0)
    drop_room(p, "school")
    y = p.y0
    bt = shed_top(st, d, s.top)
    xp = 2.6
    p.wall((xp, s.z1), (xp, s.z0), s.top - y - 0.02, t=0.15, y0=y,
           openings=[Opening(-1.0, kind="door", w=1.0, out=-1, approach=1.3, inside=1.3)], role="wall_in", probe=False)
    # the reading room: book presses, two reading tables with benches, the master's dais and lectern, a binnacle and
    # a ship's wheel to teach the helm
    p.shelves(-2.4, s.z0 + 0.22, 3.2, 0.4, 2.2, n=5, goods="ledgers")
    p.shelves(s.x0 + 0.22, -0.4, 2.4, 0.4, 2.2, ry=PI / 2, n=5, goods="ledgers")
    for zz in (-1.8, 0.8):
        p.table(-1.3, zz, 2.6, 0.8, 0.76)
        p.bench(-1.3, zz - 0.62, 2.6, 0.36)
        p.bench(-1.3, zz + 0.62, 2.6, 0.36)
    p.dais(1.4, 2.75, 1.6, 1.3, 0.25)
    p.desk(1.4, 2.85, 1.0, 0.6, ry=PI, y=y + 0.25)
    with p.fitting("helm and binnacle"):
        bx, bz = 1.5, -2.4
        p.box("timber", (bx, y + 0.6, bz), (0.16, 1.2, 0.16))
        p.mb.add_torus("timber", 0.46, 0.035, n_maj=20, n_min=5, axis="z", offset=(bx, y + 1.25, bz + 0.12))
        for k in range(8):
            a = k / 8 * 2 * PI
            p.tube("timber", (bx, y + 1.25, bz + 0.12), (bx + 0.62 * math.cos(a), y + 1.25 + 0.62 * math.sin(a), bz + 0.12), 0.02, n=4)
        p.cyl("bronze", bx - 0.6, y, bz + 0.9, 0.18, 1.0, r_top=0.14, n=10)
        p.sphere("bronze", (bx - 0.6, y + 1.08, bz + 0.9), 0.18, scale=(1.0, 0.7, 1.0), n=10)
        p._collide_box((bx, y + 0.6, bz), (0.5, 1.2, 0.5), None)
    p.room("reading_room", s.x0, s.z0, xp - 0.08, s.z1, y, s.top - 0.02, fixtures=2)
    # the chart room: chart table, pigeonholes of rolled charts, a globe, a sea chest
    with p.fitting("chart table"):
        p.table(3.95, -1.4, 1.2, 2.0, 0.9)
        p.box("cloth", (3.95, y + 0.91, -1.4), (1.0, 0.01, 1.5), collide=False)
        p.mb.add_cylinder("cloth", 0.05, 0.05, 0.8, n_seg=8, center=(3.6, y + 0.96, -0.3), rot=K.rot_z(PI / 2))
    p.pigeonholes(3.9, s.z0 + 0.22, 2.0, 1.4)
    with p.fitting("globe"):
        p.cyl("timber", 4.5, y, 2.6, 0.06, 0.8, n=8)
        p.sphere("band", (4.5, y + 1.15, 2.6), 0.32, n=14)
        p.mb.add_torus("bronze", 0.36, 0.015, n_maj=18, n_min=4, axis="x", offset=(4.5, y + 1.15, 2.6))
    p.chest(3.4, s.z1 - 0.45)
    p.room("chart_room", xp + 0.08, s.z0, s.x1, s.z1, y, s.top - 0.02, fixtures=1)
    nr_posts(p, s.ox0, s.oz0, s.ox1, s.oz1, s.top, bt)
    patch(p, 0.2, y + 1.0, s.oz1 + 0.012, 1.0, 0.7)
    sail_awning(p, -4.6, -2.2, s.oz1, s.top - 0.3, depth=1.4, drop=0.4)
    jack(p, s.ox1 - 0.5, s.top + 0.15, s.oz1 - 0.6)
    return p


# ----------------------------------------------------------------------------------------------------------------------
def lamps(p: Piece) -> None:
    """Draw the room lights as the culture's own lamps instead of the runtime's default pendant: Reed Lake hangs a clay
    oil lamp on a cord from a pole tied across the room at wall-top height; Noah's Regret hangs a ship's lantern on a
    chain from the ceiling. Every fire fixture here has its fire drawn (ovens, pits, platforms, the still's firebox), so
    hearth fixtures are marked as meshed too (no extra runtime brazier)."""
    for fx in p.fixtures:
        if fx["kind"] == "hearth":
            fx["hasMesh"] = True
            continue
        if fx["kind"] != "ceiling" or fx["hasMesh"]:
            continue
        x, y, z = fx["pos"]
        top = fx["ceilY"]
        if p.culture == RL:
            room = next((r for r in p.rooms if r["box"][0] - 0.01 <= x <= r["box"][3] + 0.01
                         and r["box"][2] - 0.01 <= z <= r["box"][5] + 0.01 and abs(r["box"][4] - top) < 0.05), None)
            if room is not None:
                p.tube("trim", (room["box"][0] - 0.1, top + 0.05, z), (room["box"][3] + 0.1, top + 0.05, z), 0.06, n=6)
            p.tube("rope", (x, top + 0.02, z), (x, y + 0.05, z), 0.008, n=4)
            for k in range(3):
                a = k / 3 * 2 * PI
                p.tube("rope", (x, y + 0.05, z), (x + 0.1 * math.cos(a), y - 0.12, z + 0.1 * math.sin(a)), 0.006, n=3)
            p.lathe("pot", [(0.0, -0.2), (0.1, -0.18), (0.13, -0.12), (0.11, -0.1), (0.0, -0.13)], x, y, z, n=10)
        else:
            p.tube("metal", (x, top, z), (x, y + 0.08, z), 0.01, n=4)
            p.mb.add_torus("metal", 0.04, 0.008, n_maj=8, n_min=3, axis="x", offset=(x, y + 0.08, z))
            p.cyl("rust", x, y + 0.0, z, 0.1, 0.06, r_top=0.03, n=8, collide=False)
            p.cyl("rust", x, y - 0.32, z, 0.1, 0.03, n=8, collide=False)
            p.cyl("liquid", x, y - 0.29, z, 0.07, 0.28, n=8, collide=False)
            for k in range(4):
                a = k / 4 * 2 * PI + PI / 4
                p.tube("metal", (x + 0.09 * math.cos(a), y - 0.3, z + 0.09 * math.sin(a)),
                       (x + 0.09 * math.cos(a), y, z + 0.09 * math.sin(a)), 0.008, n=3)
        fx["hasMesh"] = True


def build() -> list:
    ps = [rl_bake_hut(), rl_smoke_butcher(), rl_brew_hut(), rl_tannery_isle(), rl_boatyard_isle(), rl_shop_isle(),
          rl_market_raft(), rl_lore_school(), rl_healer_hut(), rl_dairy_shed(), rl_ferry_stage(), rl_dye_yard(), rl_mill(),
          nr_rum_still(), nr_slipway_yard(), nr_forge(), nr_bakery_galley(), nr_smokehouse(), nr_tannery(),
          nr_watch_house(), nr_beacon_room(), nr_fish_dock(), nr_granary_mill(), nr_ferry_stage(), nr_reading_room()]
    for p in ps:
        add_mats(p)
        lamps(p)
    return ps


NEED_ROOMS = {
    "rl_bake_hut": ("bakehouse", "oven_shelter"), "rl_smoke_butcher": ("butchery", "smoke_room"), "rl_brew_hut": ("brewhouse",),
    "rl_tannery_isle": ("beam_house", "yard"), "rl_boatyard_isle": ("boat_shed", "tool_store"),
    "rl_shop_isle": ("shop", "back_store"), "rl_market_raft": ("raft_stall", "raft_deck"), "rl_lore_school": ("schoolroom",),
    "rl_healer_hut": ("herb_room", "ward"), "rl_dairy_shed": ("byre", "dairy"), "rl_ferry_stage": ("booth", "landing_deck"),
    "rl_dye_yard": ("stock_hut", "yard"), "rl_mill": ("mill_floor",),
    "nr_rum_still": ("still_house", "cane_yard"), "nr_slipway_yard": ("shed", "loft_store", "steam_bay"),
    "nr_forge": ("smithy",), "nr_bakery_galley": ("bakehouse",), "nr_smokehouse": ("butchery", "smoke_chamber"),
    "nr_tannery": ("beam_house", "yard"), "nr_watch_house": ("duty_room", "duty_room_1", "lockup"),
    "nr_beacon_room": ("keeper_room", "keeper_room_1", "lantern_deck"), "nr_fish_dock": ("gutting_shed",),
    "nr_granary_mill": ("mill_floor", "mill_floor_1"), "nr_ferry_stage": ("booth", "landing_deck"),
    "nr_reading_room": ("reading_room", "chart_room"),
}


def check(pieces, meta_path: Path) -> None:
    doc = json.loads(meta_path.read_text(encoding="utf-8"))
    K.check_pack_meta(doc)
    for p in pieces:
        pm = doc["prototypes"][f"{p.key}#0"]
        doors = [x for x in pm["lighting"]["portals"] if x["kind"] == "door"]
        assert doors, f"{p.key}: no door"
        for d_ in doors:
            assert d_["h"] >= 2.2 - 1e-3, f"{p.key}: door {d_['id']} only {d_['h']} m"
            assert d_["w"] >= 0.9, f"{p.key}: door {d_['id']} only {d_['w']} m wide"
        assert pm["tris"] <= 40000, f"{p.key}: {pm['tris']} tris"
        assert abs(pm["lighting"]["bounds"][1]) < 0.005
        names = {r["name"] for r in pm["rooms"]}
        for need in NEED_ROOMS[p.key]:
            assert need in names, f"{p.key}: no {need} room ({sorted(names)})"
        io_ = pm.get("io", {})
        assert pm["native"] and pm["culture"] == p.culture and pm["venue"] == p.venue and pm["source"], p.key
        assert io_.get("inputs") and io_.get("outputs") and io_.get("station") and io_.get("ruling"), p.key
        assert io_.get("tradesTable") and io_.get("trade"), f"{p.key}: io lacks its *_TRADES row"
        assert not pm.get("laneDropped"), f"{p.key}: fittings dropped from door lanes {pm.get('laneDropped')}"
        print(f"  ok {p.key} ({pm['culture']}, {pm['venue']}, {io_['trade']}): {pm['w']}x{pm['d']}x{pm['h']} m, "
              f"{pm['tris']} tris, {len(doors)} doors, {len(names)} rooms, lane moves {len(pm.get('laneMoved', []))}")


if __name__ == "__main__":
    ps = build()
    if "--dry" in sys.argv:
        for p in ps:
            c = p.compile()
            m = c["meta"]
            print(f"  {p.key}: {m['w']}x{m['d']}x{m['h']} m, {sum(len(x['idx']) // 3 for x in c['prims'])} tris, "
                  f"{len([q for q in p.portals if q['kind'] == 'door'])} doors, {len(p.rooms)} rooms "
                  f"{[r['name'] for r in p.rooms]}, moved {m.get('laneMoved', [])} dropped {m.get('laneDropped', [])}")
        sys.exit(0)
    glb, meta = K.write_pack("trades-reedlake-noah", ps, title="Trades: Reed Lake and Noah's Regret", culture="mixed")
    check(ps, meta)
    print("trades-reedlake-noah OK")
