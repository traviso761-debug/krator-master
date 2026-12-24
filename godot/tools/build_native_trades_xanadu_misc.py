#!/usr/bin/env python3
"""
godot/tools/build_native_trades_xanadu_misc.py -- the `trades-xanadu-misc` native pack: the Xanadu core trade closures
(KIT-RIDE-ALONG-BUILDINGS.md s3.2), three continental-scope additions of s3.5 and two Locus pieces of s3.3, built on the
kernel's trade layer (`_native_building_kit`: culture styles, `trade_io` / `trades_row` from the culture *_TRADES
tables, `trade_mine_head`) and customised per culture, every working interior laid out in process order.

  key                          culture          venue           process order (what a worker / visitor passes through)
  xa_paper_mill                xanadu           workshop        rag door -> sorting table -> retting vats -> wheel-driven
                                                                stamper battery -> pulp tub -> vat room: pulp vat and mould
                                                                -> couching table -> screw press -> stair -> louvred
                                                                drying loft -> sizing vat -> burnishing table -> reams
  xa_madrasa                   xanadu           school          four-iwan court: entrance iwan (pishtaq, guldastas) ->
                                                                court and pool -> teaching iwans, domed dars-khana, library,
                                                                teacher's room, student cells (hujra)
  xa_hospital                  xanadu           healers         bimaristan: vestibule iwan -> examination room ->
                                                                dispensary (street door, grilled counter) -> men's and
                                                                women's wards -> bath house; kitchen; the salsabil iwan
                                                                feeding the cooling rill and the court pool
  xa_bakery                    xanadu           workshop        flour store -> kneading trough -> proving rack -> two
                                                                tandoors (flue) -> cooling shelves -> sales hatch
  xa_butcher                   xanadu           workshop        back (beast) door -> hoist and blood gutter -> carcass rail
                                                                -> cutting blocks -> salting trough, hide pile, tallow pot
                                                                -> shop counter under the joint rail
  xa_brewhouse                 xanadu           workshop        grain door -> steeping cistern -> malting floor -> mash tun
                                                                on its hearth -> fermenting jars -> pot still -> casks
  xa_tannery                   xanadu           workshop        gate -> soak and lime pits -> beam house (fleshing beams)
                                                                -> tan pits -> drying racks -> currier's room
  xa_funerary_court            xanadu           funerary_court  gate -> washing house (ghassal-khana) -> prayer platform
                                                                -> graves -> octagonal turbe (cenotaph)
  xa_coop                      xanadu           workshop        feed store -> hen house (perches, nest boxes) -> egg table;
                                                                pigeon tower, duck pond
  voth_paper_mill              voth             workshop        amate works: bark door -> soak pit -> lime-ash boiling
                                                                ollas -> beating tables -> drying-board court -> sheet store
  vern_funerary_columbarium    iziz-vernacular  funerary_court  back (fuel) door -> cremation furnace -> ash and urn bench
                                                                -> niche walls of urns -> offering table -> mourners' nave
  locus_enclave_gate           locus            enclave_gate    street gate -> inspection bay (weigh beam) -> permit and
                                                                tally office (grilled counter) -> enclave gate; guard room
  ind_mine_head                locus            workshop        trade_mine_head template: lamp-room/tally hut -> headframe
                                                                -> picking table -> ore bin -> carts; winding house

Already built elsewhere (skipped): xa_lacquer_works (godot/data/kits/xanadu.glb.json, XA_TRADES smiths) and
et_lacquer_works (godot/data/kits/eternian.glb.json, ET_TRADES industrial workers).

Locus has no kernel style: like build_native_penal_cableway.py the pieces wear the Yuni frame (`style("yuni")`) with
culture "locus" and the blush banco wall; here that is done by registering a runtime "locus" material set (Yuni's, with
the blush wall) so that the kernel template trade_mine_head draws in it too. The Locus trades table
(settlements/locus/src/67-lo-trades.js) is registered at runtime for trade_io. Neither touches the kernel file.

Run:  python godot/tools/build_native_trades_xanadu_misc.py           (writes godot/data/buildings/trades-xanadu-misc.glb
                                                                       + .glb.json and merges the manifest entry)
      python godot/tools/build_native_trades_xanadu_misc.py --dry     (compile only: tris, doors, lane moves; no bake)
      python godot/tools/build_native_trades_xanadu_misc.py --plan=<dir>   (top-down plan PNGs of colliders and lanes)
"""
from __future__ import annotations

import dataclasses
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _native_building_kit import Opening, Piece, style  # noqa: E402
from _trailside_pbr import rot_x, rot_y, rot_z, TAU  # noqa: E402

PI = math.pi
PACK = "trades-xanadu-misc"
RIDE = "KIT-RIDE-ALONG-BUILDINGS.md"

# runtime registrations (this process only; the kernel file is not edited)
K.TRADES_TABLES.setdefault("locus", "settlements/locus/src/67-lo-trades.js")
_LOCUS_WALL = K._m("earth.banco", (0.90, 0.70, 0.60), 0.6, 2.4)          # the Abyss's blush limewash (as penal-cableway)
K.CULTURE_MATS.setdefault("locus", {**K.CULTURE_MATS["yuni"], "wall": _LOCUS_WALL})

# extra material roles: (lib, tint, keep, tile_m, rough_bias, metallic, res); one spec per role and culture
EXTRA = {
    "mudroof": ("earth.floor.packed", (0.80, 0.72, 0.62), 0.6, 2.4, 0.0, 0.0, 1024),
    "gilt": ("metal.gilt.leaf", (1.0, 0.88, 0.62), 0.8, 1.0, -0.1, 0.8, 512),
    "soot": ("plaster", (0.07, 0.06, 0.06), 0.3, 2.0, 0.1, 0.0, 512),
    "indigo": ("cloth.felt", (0.16, 0.30, 0.62), 0.45, 1.2, 0.0, 0.0, 512),
    "jade": ("cloth.felt", (0.18, 0.48, 0.29), 0.45, 1.2, 0.0, 0.0, 512),
    "saffron": ("cloth.felt", (0.90, 0.70, 0.18), 0.45, 1.2, 0.0, 0.0, 512),
    "linen": ("cloth.linen.sea", (0.96, 0.94, 0.89), 0.5, 1.2, 0.0, 0.0, 512),
    "paper": ("paper.parchment", (0.97, 0.95, 0.90), 0.6, 1.0, 0.0, 0.0, 512),
    "tile": ("tile.kashi.teal_relief", (1.0, 1.0, 1.0), 0.85, 1.0, 0.0, 0.0, 512),
    "rill": ("ceramic.glaze", (0.30, 0.50, 0.54), 0.5, 1.2, -0.45, 0.0, 512),
    "clay": ("ceramic.terracotta", (0.86, 0.62, 0.46), 0.6, 1.2, 0.0, 0.0, 512),
    "bark": ("bark.paperbark", (0.80, 0.70, 0.56), 0.7, 1.2, 0.0, 0.0, 512),
    "lime": ("ground.travertine.white", (0.92, 0.92, 0.88), 0.5, 1.6, -0.3, 0.0, 512),
    "grain": ("straw.reed.plaited", (0.86, 0.76, 0.52), 0.6, 1.0, 0.0, 0.0, 512),
    "urn": ("ceramic.celadon.glazed", (1.0, 1.0, 1.0), 0.8, 0.8, -0.1, 0.0, 512),
    "fret": ("stucco.voth.fret", (0.92, 0.88, 0.80), 0.8, 1.2, 0.0, 0.0, 512),
    "mat": ("weave.matting.palm", (0.86, 0.76, 0.56), 0.7, 1.0, 0.0, 0.0, 512),
    "rust": ("metal.rust.heavy", (0.78, 0.60, 0.48), 0.7, 1.6, 0.0, 0.45, 512),
    "steel": ("metal.steel.hammered", (0.60, 0.60, 0.62), 0.7, 1.2, -0.05, 0.8, 512),
    "ore": ("rock.gossan", (0.90, 0.84, 0.78), 0.75, 1.6, 0.0, 0.0, 512),
    "spoil": ("ground.tailings.ore", (0.80, 0.76, 0.70), 0.75, 2.4, 0.05, 0.0, 512),
}
EXTRA_CUL = {
    ("voth", "paper"): ("paper.parchment", (0.80, 0.66, 0.48), 0.6, 1.0, 0.0, 0.0, 512),     # amate (fig-bark) sheets
}
FLAG_ROLES = ("indigo", "linen", "fabric", "jade", "saffron")      # the five prayer-flag colours, in their order


def xm(p: Piece, *roles: str, as_role: str | None = None) -> None:
    """Add EXTRA roles to a piece (named '<culture>.<role>'); as_role binds one under another role name."""
    for r in roles:
        lib, tint, keep, tile, rb, met, res = EXTRA_CUL.get((p.culture, r)) or EXTRA[r]
        p.add_mat(as_role or r, K._spec_from(p.culture, r, K._m(lib, tint, keep, tile, rb, met, res)))


def io_custom(culture: str, trade: str, ruling: str, inputs, outputs, station: str, table_culture: str | None = None,
              **extra) -> dict:
    io = {"ruling": ruling, "trade": trade, "inputs": list(inputs), "outputs": list(outputs), "station": station}
    row = K.trades_row(table_culture or culture, trade)
    if row:
        io["tradesTable"] = row["table"]
        io["tradesKeys"] = row["keys"]
        if row["note"]:
            io["tradesNote"] = row["note"]
        if row.get("gap"):
            io["tradesGap"] = row["gap"]
        if row.get("na"):
            io["tradesNa"] = row["na"]
    io.update(extra)
    return io


def trade_io(culture: str, form: str, **extra) -> dict:
    io = K.trade_io(culture, form)
    io.update(extra)
    return io


# ----------------------------------------------------------------------------------------------------------------------
# geometry helpers (builder-local)
# ----------------------------------------------------------------------------------------------------------------------
def walls(p: Piece, ox0, oz0, ox1, oz1, h, sides=None, skip=(), y0=None, t=None, probe=True, batter=None):
    """rect_walls on the OUTER rectangle; returns the inner faces. Opening u per side from the rectangle's middle:
    front u = x - cx, back u = cx - x, right u = cz - z, left u = z - cz."""
    t = p.style.wall_t if t is None else t
    p.rect_walls(ox0 + t / 2, oz0 + t / 2, ox1 - t / 2, oz1 - t / 2, h, t=t, sides=sides or {}, skip=skip, y0=y0,
                 probe=probe, batter=batter)
    return ox0 + t, oz0 + t, ox1 - t, oz1 - t


def part_x(p: Piece, z, xa, xb, h, doors=(), y0=None, t=0.2, role="wall_in"):
    """Partition along +x at z from xa to xb; doors [(x, Opening kwargs)]; its `out` side is +z."""
    mid = (xa + xb) / 2
    p.wall((xa, z), (xb, z), h, t=t, y0=y0, openings=[Opening(x - mid, **kw) for x, kw in doors], role=role, probe=False)


def part_z(p: Piece, x, za, zb, h, doors=(), y0=None, t=0.2, role="wall_in"):
    """Partition along +z at x from za to zb; doors [(z, Opening kwargs)]; its `out` side is -x."""
    mid = (za + zb) / 2
    p.wall((x, za), (x, zb), h, t=t, y0=y0, openings=[Opening(z - mid, **kw) for z, kw in doors], role=role, probe=False)


def side_line(rect, side):
    """The outer face line of a rectangle side: (mid (x, z), d (dx, dz), n (nx, nz)), u as in walls()."""
    ox0, oz0, ox1, oz1 = rect
    cx, cz = (ox0 + ox1) / 2, (oz0 + oz1) / 2
    return {"front": ((cx, oz1), (1.0, 0.0), (0.0, 1.0)), "back": ((cx, oz0), (-1.0, 0.0), (0.0, -1.0)),
            "right": ((ox1, cz), (0.0, -1.0), (1.0, 0.0)), "left": ((ox0, cz), (0.0, 1.0), (-1.0, 0.0))}[side]


def bband(p: Piece, rect, y, h=0.32, role="band", sides=("front", "back", "left", "right"), batter=None, base=0.0,
          proj=0.02, bury=0.05):
    """An ornament band on a (possibly battered) wall: its outer face `proj` proud of the face at the band's foot, its
    back buried `bury` in the wall (no gap on a battered face, no coplanar corners)."""
    b = p.style.batter if batter is None else batter
    ins = b * max(0.0, y - base)
    ox0, oz0, ox1, oz1 = rect
    x0, z0, x1, z1 = ox0 + ins, oz0 + ins, ox1 - ins, oz1 - ins
    dd = proj + bury
    off = (proj - bury) / 2
    if "front" in sides:
        p.box(role, ((x0 + x1) / 2, y + h / 2, z1 + off), (x1 - x0 + 2 * proj, h, dd), collide=False)
    if "back" in sides:
        p.box(role, ((x0 + x1) / 2, y + h / 2, z0 - off), (x1 - x0 + 2 * proj, h, dd), collide=False)
    zl0 = z0 + (bury if "back" in sides else -proj)
    zl1 = z1 - (bury if "front" in sides else -proj)
    if "left" in sides:
        p.box(role, (x0 - off, y + h / 2, (zl0 + zl1) / 2), (dd, h, zl1 - zl0), collide=False)
    if "right" in sides:
        p.box(role, (x1 + off, y + h / 2, (zl0 + zl1) / 2), (dd, h, zl1 - zl0), collide=False)


def tib_window(p: Piece, rect, side, op: Opening, batter=None, base=0.0, fl=None):
    """The Himalayan black trapezoid window surround (wider at the foot) painted round a window, on a battered face."""
    st = p.style
    b = st.batter if batter is None else batter
    w = op.w or st.window[0]
    h = op.h or st.window[1]
    fl = p.y0 if fl is None else fl
    yb = fl + (op.sill or st.window[2])
    yt = yb + h
    ylo, yhi = yb - 0.14, yt + 0.16
    wb, wt = w / 2 + 0.26, w / 2 + 0.12

    def outer(y):
        return wb + (wt - wb) * (y - ylo) / (yhi - ylo)
    (mx, mz), (dx, dz), (nx, nz) = side_line(rect, side)
    face = -b * (yhi - base) - 0.012
    org = (mx + nx * face + dx * op.u, 0.0, mz + nz * face + dz * op.u)
    hw = w / 2
    polys = [[(-outer(ylo), ylo), (outer(ylo), ylo), (outer(yb), yb), (-outer(yb), yb)],
             [(-outer(yt), yt), (outer(yt), yt), (outer(yhi), yhi), (-outer(yhi), yhi)],
             [(-outer(yb), yb), (-hw, yb), (-hw, yt), (-outer(yt), yt)],
             [(hw, yb), (outer(yb), yb), (outer(yt), yt), (hw, yt)]]
    for poly in polys:
        p.prism("soot", poly, org, (dx, 0.0, dz), (0.0, 1.0, 0.0), 0.075)


def frames_for(p: Piece, rect, sides, batter=None, fl=None):
    for side, ops in sides.items():
        for o in ops:
            if o.kind == "window":
                tib_window(p, rect, side, o, batter=batter, fl=fl)


def finial(p: Piece, x, y, z, s=1.0):
    """A gilt roof finial (the gyaltsen knob): a stem, a bell, a ball and a spike."""
    p.cyl("gilt", x, y, z, 0.05 * s, 0.32 * s, n=8, collide=False)
    p.lathe("gilt", [(0.0, 0.0), (0.13 * s, 0.02 * s), (0.15 * s, 0.14 * s), (0.08 * s, 0.24 * s), (0.0, 0.26 * s)],
            x, y + 0.3 * s, z, n=10)
    p.sphere("gilt", (x, y + 0.66 * s, z), 0.08 * s, n=8)
    p.cyl("gilt", x, y + 0.72 * s, z, 0.03 * s, 0.22 * s, r_top=0.004, n=6, collide=False)


def corner_finials(p: Piece, rect, top, parapet, pt=0.3, s=1.0):
    ox0, oz0, ox1, oz1 = rect
    yb = top + 0.25 + parapet + 0.1
    for (x, z) in ((ox0 + pt / 2, oz0 + pt / 2), (ox1 - pt / 2, oz0 + pt / 2), (ox0 + pt / 2, oz1 - pt / 2),
                   (ox1 - pt / 2, oz1 - pt / 2)):
        finial(p, x, yb, z, s)


def flags(p: Piece, a, b, n=9, sag=0.3, size=(0.22, 0.28)):
    """A line of prayer flags a -> b (sagging rope, the five colours in order)."""
    for r in FLAG_ROLES:
        p.non_structural.add(r)
    m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 - sag, (a[2] + b[2]) / 2)
    p.tube("timber", a, m, 0.008, n=4)
    p.tube("timber", m, b, 0.008, n=4)
    L = math.dist(a, b)
    dx, dz = (b[0] - a[0]) / L, (b[2] - a[2]) / L
    fw, fh = size
    for i in range(n):
        f = (i + 0.5) / n
        if f < 0.5:
            q = tuple(a[k] + (m[k] - a[k]) * f * 2 for k in range(3))
        else:
            q = tuple(m[k] + (b[k] - m[k]) * (f - 0.5) * 2 for k in range(3))
        x0, z0 = q[0] - dx * fw / 2, q[2] - dz * fw / 2
        x1, z1 = q[0] + dx * fw / 2, q[2] + dz * fw / 2
        y = q[1] - 0.01
        p.quad(FLAG_ROLES[i % 5], [(x0, y, z0), (x1, y, z1), (x1, y - fh, z1), (x0, y - fh, z0)])


def roof_mast(p: Piece, x, y, z, h=2.4):
    """A prayer-flag mast on a roof: a pole on a stone foot, a gilt top."""
    p.box("trim", (x, y + 0.15, z), (0.5, 0.3, 0.5), collide=False)
    p.cyl("timber", x, y + 0.3, z, 0.06, h, r_top=0.045, n=8, collide=False)
    p.sphere("gilt", (x, y + 0.3 + h + 0.06, z), 0.09, n=8)
    return (x, y + 0.3 + h - 0.1, z)


def flue(p: Piece, x, z, y0, y1, s=0.55, role="wall", cap=True):
    """A masonry flue stack from y0 up through the roof to y1, with a cap slab."""
    p.box(role, (x, (y0 + y1) / 2, z), (s, y1 - y0, s))
    if cap:
        p.box("trim", (x, y1 + 0.05, z), (s + 0.2, 0.1, s + 0.2), collide=False)
        for (dx, dz) in ((-1, 0), (1, 0)):
            p.box("trim", (x + dx * (s / 2 - 0.05), y1 + 0.25, z), (0.1, 0.3, s - 0.1), collide=False)
        p.box("trim", (x, y1 + 0.45, z), (s + 0.15, 0.1, s + 0.15), collide=False)


def louvres(p: Piece, cx, cz, yaw, w, yb, h, role="timber", pitch=0.14, ang=0.6):
    """Fixed louvre slats filling an opening (width w, from yb, height h) centred at (cx, cz) on a wall of yaw."""
    R0 = rot_y(yaw)
    k = max(2, int(h / pitch))
    for i in range(k):
        y = yb + (i + 0.5) * h / k
        p.box(role, (cx, y, cz), (w - 0.02, 0.025, 0.15), rot=R0 @ rot_x(ang), collide=False)
    p.box(role, (cx, yb + h / 2, cz), (0.05, h - 0.02, 0.05), ry=yaw, collide=False)
    p._collide_box((cx, yb + h / 2, cz), (w, h, 0.1), R0)


def jar(p: Piece, x, z, r=0.32, h=0.85, y=None, role="clay", lid=False):
    """A big clay storage/fermenting jar (shouldered, a rolled rim), as one fitting."""
    y = p.y0 if y is None else y
    with p.fitting("jar"):
        p.lathe(role, [(0.0, 0.0), (r * 0.55, 0.0), (r, h * 0.42), (r * 0.92, h * 0.7), (r * 0.5, h * 0.9),
                       (r * 0.46, h * 0.95), (r * 0.56, h), (r * 0.4, h), (0.0, h * 0.86)], x, y, z, n=14)
        if lid:
            p.cyl("plank", x, y + h, z, r * 0.6, 0.04, n=10, collide=False)
        p._collide_box((x, y + h / 2, z), (2 * r, h, 2 * r), None)


def tandoor(p: Piece, x, z, y=None, r=0.55, h=1.0):
    """A tandoor: a clay oven pot in a mud-brick casing, mouth on top, the fire in its belly."""
    y = p.y0 if y is None else y
    with p.fitting("tandoor"):
        p.box("trim", (x, y + h / 2 - 0.05, z), (2 * r + 0.3, h - 0.1, 2 * r + 0.3))
        p.lathe("clay", [(r + 0.02, h - 0.12), (r * 0.62, h), (r * 0.5, h + 0.04), (r * 0.44, h + 0.02),
                         (r * 0.44, h - 0.3), (0.0, h - 0.3)], x, y, z, n=14)
        p.cyl("liquid", x, y + h - 0.26, z, r * 0.42, 0.02, n=10, collide=False)
        p.box("liquid", (x, y + 0.2, z + r + 0.16), (0.3, 0.22, 0.02), collide=False)      # the draught hole
        p.fixture((x, y + h + 0.3, z), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=5.0, amp=0.8)


def rill(p: Piece, x0, z0, x1, z1, y, kerb=0.08, kw=0.12):
    """A stone-kerbed water channel on a floor at y: kerbs along the long sides, the water just under their tops."""
    along_z = (z1 - z0) >= (x1 - x0)
    if along_z:
        for xx in (x0 + kw / 2, x1 - kw / 2):
            p.box("trim", (xx, y + kerb / 2, (z0 + z1) / 2), (kw, kerb, z1 - z0), collide=False)
        p.box("rill", ((x0 + x1) / 2, y + kerb - 0.03, (z0 + z1) / 2), (x1 - x0 - 2 * kw, 0.02, z1 - z0), collide=False)
    else:
        for zz in (z0 + kw / 2, z1 - kw / 2):
            p.box("trim", ((x0 + x1) / 2, y + kerb / 2, zz), (x1 - x0, kerb, kw), collide=False)
        p.box("rill", ((x0 + x1) / 2, y + kerb - 0.03, (z0 + z1) / 2), (x1 - x0, 0.02, z1 - z0 - 2 * kw), collide=False)


def pishtaq(p: Piece, c, d, n, half, y_top, h_total, arch_half, arch_top, depth=0.45, y_base=0.0, mins=False):
    """A pishtaq: two piers proud of the face and a panel rising over the wall top (y_top) to h_total, with a kashi
    tile frame round the arch on the recessed face and a tile band on the panel. c = the face line's middle (x, z),
    d along the face, n outward."""
    yaw = K._yaw_of(d[0], d[1])

    def P(u, nn):
        return (c[0] + d[0] * u + n[0] * nn, c[1] + d[1] * u + n[1] * nn)
    nn0, nn1 = -0.1, depth
    for s in (-1, 1):
        x, z = P(s * (half - 0.3), (nn0 + nn1) / 2)
        p.box("wall", (x, (y_base + h_total) / 2, z), (0.6, h_total - y_base, nn1 - nn0), ry=yaw)
        x, z = P(s * (half - 0.3), nn1 + 0.015)
        p.box("tile", (x, (y_base + 0.6 + h_total - 0.3) / 2, z), (0.36, h_total - y_base - 0.9, 0.03), ry=yaw,
              collide=False)
    x, z = P(0.0, (nn0 + nn1) / 2)
    p.box("wall", (x, (y_top - 0.05 + h_total) / 2, z), (2 * half - 1.2, h_total - y_top + 0.05, nn1 - nn0), ry=yaw)
    x, z = P(0.0, nn1 + 0.015)
    p.box("tile", (x, h_total - 0.5, z), (2 * half - 1.4, 0.36, 0.03), ry=yaw, collide=False)
    # the tile frame round the arch, on the recessed wall face
    fy = min(arch_top + 0.3, y_top - 0.12)
    for s in (-1, 1):
        x, z = P(s * (arch_half + 0.22), 0.015)
        p.box("tile", (x, (y_base + 0.35 + fy) / 2, z), (0.22, fy - y_base - 0.35, 0.03), ry=yaw, collide=False)
    x, z = P(0.0, 0.015)
    p.box("tile", (x, fy + 0.1, z), (2 * arch_half + 0.66, 0.2, 0.03), ry=yaw, collide=False)
    # coping and the crest
    x, z = P(0.0, (nn0 + nn1) / 2)
    p.box("trim", (x, h_total + 0.06, z), (2 * half + 0.1, 0.12, nn1 - nn0 + 0.1), ry=yaw, collide=False)
    if mins:
        for s in (-1, 1):
            x, z = P(s * (half - 0.3), (nn0 + nn1) / 2)
            p.cyl("wall", x, h_total + 0.12, z, 0.24, 1.1, n=12, collide=False)
            p.cyl("tile", x, h_total + 0.75, z, 0.27, 0.16, n=12, collide=False)
            p.lathe("dome", [(0.0, 0.0), (0.3, 0.0), (0.27, 0.18), (0.16, 0.36), (0.0, 0.48)], x, h_total + 1.22, z, n=12)
            finial(p, x, h_total + 1.68, z, 0.6)


def cushions(p: Piece, x0, z0, nx, nz, dx, dz, y, roles=("fabric", "indigo")):
    with p.fitting("cushions"):
        for i in range(nx):
            for j in range(nz):
                p.box(roles[(i + j) % len(roles)], (x0 + i * dx, y + 0.06, z0 + j * dz), (0.55, 0.12, 0.55),
                      chamfer=True, collide=False)


def rahle(p: Piece, x, z, ry=0.0, y=None, book="hide"):
    """A folding book stand (rahle) with an open book."""
    y = p.y0 if y is None else y
    with p.fitting("rahle"):
        for s in (-1, 1):
            p.box("timber", (x, y + 0.2, z), (0.36, 0.4, 0.03), rot=rot_y(ry) @ rot_x(s * 0.6), collide=False)
        p.box(book, (x, y + 0.42, z), (0.34, 0.04, 0.3), ry=ry, collide=False)
        p._collide_box((x, y + 0.22, z), (0.4, 0.44, 0.4), None)


# ----------------------------------------------------------------------------------------------------------------------
# piece constructors
# ----------------------------------------------------------------------------------------------------------------------
def xa_piece(key, venue, name, src, batter=None, types=None, family=None, wealth=0.5) -> Piece:
    # battered work has the square Himalayan window (its black trapezoid surround); the upright Persian types arch theirs
    over = {"window": (0.8, 1.3, 1.1, False)} if batter is None else {"batter": batter}
    st = style("xanadu", **over)
    p = Piece(key, st, venue, src, name=name, family=family or venue, types=types or [venue], wealth=wealth)
    xm(p, "mudroof", as_role="roof")                    # flat roofs are packed earth; the turquoise tiles are the domes'
    p.add_mat("dome", K.mat("xanadu", "roof"))
    xm(p, "gilt", "soot", *FLAG_ROLES[:2], *FLAG_ROLES[3:])
    return p


def xa_shell(p: Piece, rect, h, sides, parapet=0.7, slab=True, frames=True, band=True, finials=True, y0=None,
             probe=True):
    """The battered Xanadu shell: plinth, walls, a packed-earth flat roof with parapet, the twig band under it, black
    window surrounds and gilt corner finials. Returns (inner rect, top)."""
    ox0, oz0, ox1, oz1 = rect
    if slab:
        p.ground_slab(ox0 - 0.15, oz0 - 0.15, ox1 + 0.15, oz1 + 0.15)
    inner = walls(p, ox0, oz0, ox1, oz1, h, sides, y0=y0, probe=probe)
    base = 0.0 if y0 is None else y0
    top = (p.y0 if y0 is None else y0) + h
    p.roof_flat(ox0, oz0, ox1, oz1, top, parapet=parapet)
    if band:
        bband(p, rect, top - 0.5, 0.36, base=base)
    if frames:
        frames_for(p, rect, sides, fl=None if y0 is None else y0)
    if finials and parapet > 0.1:
        corner_finials(p, rect, top, parapet)
    return inner, top


def W(u, **kw):
    return Opening(u, kind="window", **kw)


# ======================================================================================================================
# XANADU (s3.2)
# ======================================================================================================================
def xa_paper_mill() -> Piece:
    src = f"{RIDE} s3.2 xa_paper_mill (s2.1B: 14 x 10 x 6.0 m streamside overshot-wheel mulberry/linen paper mill with louvered drying loft)"
    p = xa_piece("xa_paper_mill", "workshop", "Paper mill (mulberry and linen, overshot wheel, louvred drying loft)", src,
                 types=["workshop", "paper_mill", "industry"], family="paper_mill", wealth=0.55)
    xm(p, "paper", "bark", "rill")
    p.io = io_custom("xanadu", "industrial workers", f"{RIDE} s3.2 xa_paper_mill (s2.1B)",
                     ["mulberry_bark", "linen_rags", "water", "lime", "glue_size", "firewood"], ["paper"], "pulp_vat",
                     process=["sorting_table", "retting_vat", "stamper_battery", "pulp_vat", "couching_table",
                              "screw_press", "drying_loft", "sizing_vat", "burnishing_table", "ream_shelves"])
    rect = (-6.0, -5.0, 6.0, 5.0)
    t, h1, h2 = 0.4, 3.0, 2.5
    sides = {"front": [Opening(-4.05, kind="door", style="banded", inside=1.6), W(-0.6),
                       Opening(2.0, kind="door", w=1.4, style="banded"), W(4.4)],
             "back": [W(4.2), W(-3.0)], "left": [W(2.6)], "right": [W(3.0, sill=1.6, w=0.7, h=0.9)]}
    p.ground_slab(-6.15, -5.15, 6.15, 5.15)
    y0 = p.y0
    ix0, iz0, ix1, iz1 = walls(p, *rect, h1, sides)
    frames_for(p, rect, sides)
    fy = y0 + h1
    part_z(p, -2.4, iz0, iz1, h1, doors=[(-3.4, dict(kind="door", approach=1.3, inside=1.3))])
    # stair to the loft (right wall, rising toward the back) and the loft floor
    sr = p.stairs(5.05, 3.4, "-z", 1.0, y0, fy)
    hole = sr["hole"]
    p.floor(ix0, iz0, ix1, iz1, fy, holes=[hole])
    p.balustrade((hole[0], hole[1] + 0.9), (hole[0], hole[3]), fy)
    p.balustrade((hole[0], hole[3]), (ix1 - 0.02, hole[3]), fy)
    bband(p, rect, fy - 0.16, 0.22, role="timber")                    # the loft's floor-beam course
    # ---- the louvred drying loft ----
    lt = 0.3
    xc0, zc0, xc1, zc1 = rect[0] + t / 2, rect[1] + t / 2, rect[2] - t / 2, rect[3] - t / 2
    lw = 1.6
    lsides = {"front": [W(u, w=lw, h=1.5, sill=0.4, arch="flat") for u in (-4.2, -1.4, 1.4, 4.2)],
              "back": [W(u, w=lw, h=1.5, sill=0.4, arch="flat") for u in (-4.2, -1.4, 1.4, 4.2)],
              "left": [W(u, w=lw, h=1.5, sill=0.4, arch="flat") for u in (-2.6, 0.0, 2.6)],
              "right": [W(u, w=lw, h=1.5, sill=0.4, arch="flat") for u in (-2.6, 0.0, 2.6)]}
    p.rect_walls(xc0, zc0, xc1, zc1, h2, t=lt, sides=lsides, y0=fy, probe=False, batter=0.0)
    for u in (-4.2, -1.4, 1.4, 4.2):
        louvres(p, u, zc1, 0.0, lw, fy + 0.4, 1.5)
        louvres(p, -u, zc0, PI, lw, fy + 0.4, 1.5)
    for u in (-2.6, 0.0, 2.6):
        louvres(p, xc0, u, -PI / 2, lw, fy + 0.4, 1.5)
        louvres(p, xc1, -u, PI / 2, lw, fy + 0.4, 1.5)
    top = fy + h2
    lrect = (xc0 - lt / 2, zc0 - lt / 2, xc1 + lt / 2, zc1 + lt / 2)
    p.roof_flat(lrect[0] - 0.12, lrect[1] - 0.12, lrect[2] + 0.12, lrect[3] + 0.12, top, parapet=0.5)
    bband(p, lrect, top - 0.42, 0.34, batter=0.0)
    corner_finials(p, (lrect[0] - 0.12, lrect[1] - 0.12, lrect[2] + 0.12, lrect[3] + 0.12), top, 0.5)
    mast = roof_mast(p, 0.0, top + 0.25, 0.0, 2.0)
    for (x, z) in ((-5.7, -4.7), (5.7, 4.7)):
        flags(p, mast, (x, top + 0.95, z), n=11)
    # ---- the wheel, its tailrace and the flume ----
    wx, wz, wr = -6.65, -0.75, 2.0
    p.waterwheel(wx, wz, r=wr, w=0.8, axis="x", y=0.0)
    for (xa, xb) in ((-7.3, -7.15), (-6.15, -6.02)):
        p.box("trim", ((xa + xb) / 2, 0.2, wz), (xb - xa, 0.4, 6.0), collide=False)
    p.box("rill", (-6.65, 0.27, wz), (1.0, 0.02, 6.0), collide=False)
    fyf = wr + 0.1 + wr + 0.28                                          # the flume bed just over the wheel's crown
    fz0, fz1 = -7.0, wz + 0.35
    p.box("plank", (wx, fyf, (fz0 + fz1) / 2), (0.9, 0.08, fz1 - fz0), collide=False)
    for s in (-1, 1):
        p.box("plank", (wx + s * 0.43, fyf + 0.2, (fz0 + fz1) / 2), (0.05, 0.4, fz1 - fz0), collide=False)
    p.box("rill", (wx, fyf + 0.2, (fz0 + fz1) / 2), (0.8, 0.02, fz1 - fz0 - 0.1), collide=False)
    for zz in (-6.6, -4.4, -3.1):
        for s in (-1, 1):
            p.box("timber", (wx + s * 0.5, (fyf - 0.04) / 2, zz), (0.16, fyf - 0.04, 0.16))
        p.box("timber", (wx, fyf - 0.1, zz), (1.2, 0.12, 0.16), collide=False)
    for zz in (-2.0, 0.2):                                              # brackets from the mill wall
        p.box("timber", (-6.25, fyf - 0.1, zz), (0.95, 0.12, 0.14), collide=False)
        p.tube("timber", (-6.06, fyf - 0.9, zz), (-6.55, fyf - 0.15, zz), 0.05, n=5)
    # ---- rag and stamper room (x -5.6..-2.5): sorting -> retting -> stampers -> pulp tub ----
    p.table(-5.0, 3.5, 1.6, 0.7, ry=PI / 2)
    p.sacks(-3.25, 3.4, 4)
    with p.fitting("rag heap"):
        for k in range(5):
            p.box(("linen", "fabric", "indigo")[k % 3], (-5.15 + 0.04 * k, y0 + 0.84 + 0.05 * k, 3.4 + 0.12 * (k % 2)),
                  (0.42, 0.06, 0.5), ry=0.3 * k, collide=False)
    p.vat(-4.9, 1.0, 0.55, 0.9)
    p.vat(-3.35, 1.0, 0.5, 0.85)
    with p.fitting("bark bundles"):
        for k in range(6):
            p.mb.add_cylinder("bark", 0.12, 0.12, 1.6, n_seg=8, center=(-5.25 + (k % 3) * 0.26, y0 + 0.12 + (k // 3) * 0.22,
                                                                         -3.5), rot=rot_x(PI / 2))
        p._collide_box((-5.0, y0 + 0.25, -3.5), (0.8, 0.5, 1.6), None)
    # the stamper battery: the wheel's shaft through the wall, cams lifting four hammers into a stone mortar
    sy, sz = wr + 0.1, wz
    p.mb.add_cylinder("timber", 0.14, 0.14, 3.0, n_seg=10, center=(-4.55, sy, sz), rot=rot_z(PI / 2))
    hz = sz - 0.42
    p.box("trim", (-4.25, y0 + 0.28, hz), (2.5, 0.56, 0.62))
    p.box("paper", (-4.25, y0 + 0.565, hz), (2.3, 0.02, 0.44), collide=False)
    for k, hx in enumerate((-5.2, -4.6, -4.0, -3.4)):
        lift = 0.12 * (k % 2)
        p.box("timber", (hx, y0 + 0.62 + lift + 1.1, hz), (0.16, 2.2, 0.16), collide=False)
        p.box("metal", (hx, y0 + 0.62 + lift + 0.08, hz), (0.2, 0.16, 0.2), collide=False)
        p.box("timber", (hx, sy - 0.32 + lift, hz + 0.22), (0.07, 0.07, 0.36), collide=False)
        p.box("timber", (hx + 0.12, sy, sz), (0.06, 0.5, 0.1), rot=rot_x(0.6 * k), collide=False)
    for xx in (-5.45, -3.05):
        p.box("timber", (xx, (y0 + 3.0) / 2 + 0.05, hz), (0.16, 2.9, 0.5))
    for yy in (y0 + 1.25, y0 + 2.6):
        for dz_ in (-0.13, 0.13):
            p.box("timber", (-4.25, yy, hz + dz_), (2.5, 0.08, 0.06), collide=False)
    p._collide_box((-4.25, y0 + 1.5, hz), (2.5, 3.0, 0.62), None)
    p.vat(-3.0, -2.25, 0.42, 0.7)
    p.room("rag_and_stamper_room", ix0, iz0, -2.5, iz1, y0, fy - 0.2, fixtures=1)
    # ---- vat room (x -2.3..5.6): pulp vat -> couching -> press ... sizing -> burnishing -> reams ----
    with p.fitting("pulp vat"):
        p.pit(0.6, -3.6, 1.9, 1.3, 0.95, liquid=False, role="trim")
        p.box("paper", (0.6, y0 + 0.83, -3.6), (1.54, 0.02, 0.94), collide=False)
        p.box("timber", (0.6, y0 + 1.0, -2.9), (0.9, 0.04, 0.62), collide=False)        # the mould and deckle
        p.box("paper", (0.6, y0 + 1.025, -2.9), (0.8, 0.01, 0.52), collide=False)
        p.box("plank", (0.6, y0 + 0.08, -2.55), (1.6, 0.16, 0.5))                         # the vatman's step
    with p.fitting("couching table"):
        p.table(2.5, -3.8, 1.4, 0.9, 0.8)
        for k in range(9):
            p.box("felt" if k % 2 == 0 else "paper", (2.5, y0 + 0.8 + 0.02 + k * 0.025, -3.8), (0.95, 0.025, 0.65),
                  collide=False)
    with p.fitting("screw press"):
        px, pz = 4.5, -3.7
        p.box("timber", (px, y0 + 0.2, pz), (1.6, 0.4, 0.9))
        for s in (-1, 1):
            p.box("timber", (px + s * 0.62, y0 + 1.3, pz), (0.22, 2.6, 0.3))
        p.box("timber", (px, y0 + 2.5, pz), (1.6, 0.3, 0.34))
        p.cyl("timber", px, y0 + 1.35, pz, 0.09, 1.0, n=10, collide=False)
        p.box("timber", (px, y0 + 1.3, pz), (0.9, 0.12, 0.6), collide=False)
        for k in range(8):
            p.box("felt" if k % 2 == 0 else "paper", (px, y0 + 0.42 + k * 0.05, pz), (0.82, 0.05, 0.55), collide=False)
        p.tube("timber", (px - 0.7, y0 + 1.9, pz), (px + 0.7, y0 + 1.9, pz + 0.2), 0.035, n=5)
    p.vat(1.4, 0.4, 0.5, 0.75)                                          # the sizing vat
    p.hearth(-0.4, 0.4, 1.0, 0.7, hood=False)                           # its glue kettle's hearth
    p.cyl("metal", -0.4, y0 + 0.26, 0.4, 0.26, 0.34, r_top=0.3, n=10, collide=False)
    p.table(-1.0, 2.9, 1.8, 0.8)                                        # the burnishing table, a stone and a sheet
    p.box("paper", (-1.0, y0 + 0.77, 2.9), (0.7, 0.01, 0.5), collide=False)
    p.box("trim", (-0.6, y0 + 0.8, 3.0), (0.14, 0.06, 0.09), chamfer=True, collide=False)
    p.shelves(-2.05, 0.9, 2.4, 0.4, 2.0, ry=PI / 2, goods="none")
    with p.fitting("ream stack"):
        for k in range(4):
            p.box("paper", (0.45 + (k % 2) * 0.62, y0 + 0.14 + (k // 2) * 0.22, 3.9), (0.58, 0.2, 0.44), chamfer=True)
        p.box("timber", (0.76, y0 + 0.03, 3.9), (1.3, 0.06, 0.5), collide=False)
    p.room("vat_room", -2.3, iz0, ix1, iz1, y0, fy - 0.2, fixtures=2)
    # ---- loft: drying lines over the whole floor (sheets hung by threes), a stack of dried paper ----
    ly = fy + 1.95
    with p.fitting("drying lines"):
        for k in range(7):
            zz = -3.6 + 1.2 * k
            x_end = 4.25 if -1.3 < zz < 3.6 else 5.35
            p.tube("timber", (-5.45, ly, zz), (x_end, ly, zz), 0.012, n=4)
            nsh = int((x_end + 5.3) / 0.56)
            for i in range(nsh):
                x = -5.2 + i * 0.56
                p.quad("paper", [(x - 0.22, ly - 0.01, zz), (x + 0.22, ly - 0.01, zz), (x + 0.22, ly - 0.62, zz),
                                 (x - 0.22, ly - 0.62, zz)])
        for k in range(2):
            p.post(4.3 if k == 0 else -5.5, -1.2, 2.05, 0.12, y0=fy)
    with p.fitting("dried paper"):
        p.table(3.4, -3.6, 1.4, 0.8, y=fy)
        for k in range(5):
            p.box("paper", (3.4, fy + 0.8 + k * 0.05, -3.6), (0.9, 0.05, 0.6), collide=False)
    p.room("drying_loft", ix0, iz0, ix1, iz1, fy, top - 0.05, fixtures=2)
    p.meta["process"] = p.io["process"]
    return p


def xa_madrasa() -> Piece:
    src = f"{RIDE} s3.2 core trade closures (XA_TRADES teachers and scholars gap: 'a school or madrasa'): xa_madrasa (four-iwan school)"
    p = xa_piece("xa_madrasa", "school", "Four-iwan madrasa", src, batter=0.0, types=["school", "madrasa"], family="school",
                 wealth=0.7)
    xm(p, "tile", "rill", "paper")
    p.io = trade_io("xanadu", "school", programme=["entrance_iwan", "court", "main_iwan", "west_iwan", "east_iwan",
                                                     "dars_khana", "library", "mudarris_room", "hujra x7"])
    y0 = p.ground_slab(-10.15, -10.15, 10.15, 10.15)
    hr, hi = 4.0, 5.4
    T, TI = y0 + hr, y0 + hi
    par = 0.7

    def range_roof(rect, sides=("front", "back", "left", "right"), band_sides=()):
        p.roof_flat(*rect, T, parapet=par)
        if band_sides:
            bband(p, rect, T - 0.5, 0.36, sides=band_sides)
    # ---- the main iwan (back, centre): the madrasa's teaching hall open on the court ----
    r_mi = (-2.8, -10.0, 2.8, -5.4)
    walls(p, *r_mi, hi, sides={"front": [Opening(0.0, kind="arch", w=3.4, h=3.4, arch="pointed", inside=2.0, approach=2.2)],
                               "back": [W(0.0, grille=True, sill=2.2)]})
    p.roof_vault(*r_mi, TI, axis="z")
    pishtaq(p, (0.0, -5.4), (1.0, 0.0), (0.0, 1.0), 3.35, TI, TI + 3.3, 1.7, y0 + 3.4 + 1.85)
    p.room("main_iwan", -2.4, -9.6, 2.4, -5.8, y0, TI - 0.05, fixtures=2)
    p.rug(0.0, -7.9, 3.6, 2.6)
    p.dais(0.0, -9.0, 2.0, 0.9, 0.25, steps=False, role="plank")
    cushions(p, -1.1, -7.6, 3, 2, 1.1, 0.9, y0)
    rahle(p, 0.0, -8.9, y=y0 + 0.25)
    # ---- library (back left) and dars-khana (back right, domed) ----
    r_bl = (-10.0, -10.0, -2.8, -5.4)
    s_bl = {"front": [Opening(2.2, kind="door", approach=2.0, inside=1.5)], "back": [W(2.0), W(-1.8)], "left": [W(0.0)]}
    walls(p, *r_bl, hr, s_bl)
    range_roof(r_bl, band_sides=("back", "left"))
    p.shelves(-6.4, -9.35, 5.2, 0.4, 2.2, goods="ledgers")
    p.shelves(-9.35, -7.7, 2.6, 0.4, 2.2, ry=PI / 2, goods="ledgers")
    p.table(-6.8, -7.4, 2.2, 0.8, 0.42)
    cushions(p, -7.6, -6.7, 3, 1, 0.8, 0.0, y0)
    rahle(p, -3.9, -9.0, y=y0)
    p.rug(-6.8, -7.4, 3.0, 1.8)
    p.room("library", -9.6, -9.6, -3.2, -5.8, y0, T - 0.05, fixtures=2)
    r_br = (2.8, -10.0, 10.0, -5.4)
    s_br = {"front": [Opening(-2.2, kind="door", approach=2.0, inside=1.5)], "back": [W(-2.0), W(1.8)], "right": [W(0.0)]}
    walls(p, *r_br, hr, s_br)
    range_roof(r_br, band_sides=("back", "right"))
    p.roof_dome(6.4, -7.7, 1.9, T + 0.25, drum_h=0.8, role="dome")
    p.dais(7.2, -9.0, 2.4, 0.9, 0.3, steps=False, role="plank")
    rahle(p, 7.2, -9.0, y=y0 + 0.3)
    p.rug(6.6, -7.3, 4.4, 2.4)
    cushions(p, 4.9, -7.6, 4, 2, 1.0, 0.9, y0)
    p.room("dars_khana", 3.2, -9.6, 9.6, -5.8, y0, T - 0.05, fixtures=2)
    # ---- the front range: entrance iwan, cells, the teacher's room ----
    r_ei = (-2.4, 5.4, 2.4, 10.0)
    walls(p, *r_ei, hi, sides={"front": [Opening(0.0, kind="door", w=2.0, h=3.0, pair=True, style="banded", arch="pointed")],
                               "back": [Opening(0.0, kind="arch", w=2.6, h=3.2, arch="pointed", inside=1.6, approach=2.2)]})
    p.roof_vault(*r_ei, TI, axis="z")
    pishtaq(p, (0.0, 10.0), (1.0, 0.0), (0.0, 1.0), 2.95, TI, TI + 3.0, 1.0, y0 + 3.0 + 1.24, mins=True)
    pishtaq(p, (0.0, 5.4), (-1.0, 0.0), (0.0, -1.0), 2.95, TI, TI + 2.7, 1.3, y0 + 3.2 + 1.6)
    p.room("entrance_iwan", -2.0, 5.8, 2.0, 9.6, y0, TI - 0.05, fixtures=1)
    p.bench(-1.65, 7.7, 2.6, 0.45, ry=PI / 2)
    p.bench(1.65, 7.7, 2.6, 0.45, ry=-PI / 2)
    r_fl = (-10.0, 5.4, -2.4, 10.0)
    s_fl = {"front": [W(-1.6), W(1.8)], "back": [Opening(-2.3, kind="door", approach=2.0, inside=1.5)], "left": [W(0.0)]}
    walls(p, *r_fl, hr, s_fl)
    range_roof(r_fl, band_sides=("front", "left"))
    part_z(p, -5.6, 5.8, 9.6, hr, doors=[(7.7, dict(kind="door", approach=1.3, inside=1.3))])
    p.desk(-8.0, 6.6, 1.3, 0.65, ry=PI)
    p.shelves(-9.35, 8.4, 1.8, 0.4, 2.1, ry=PI / 2, goods="ledgers")
    p.chest(-7.0, 9.2)
    p.rug(-7.8, 7.7, 2.0, 1.4)
    p.room("mudarris_room", -9.6, 5.8, -5.7, 9.6, y0, T - 0.05)
    r_fr = (2.4, 5.4, 10.0, 10.0)
    s_fr = {"front": [W(-1.8), W(1.6)], "back": [Opening(2.3, kind="door", approach=2.0, inside=1.5)], "right": [W(0.0)]}
    walls(p, *r_fr, hr, s_fr)
    range_roof(r_fr, band_sides=("front", "right"))
    part_z(p, 5.6, 5.8, 9.6, hr, doors=[(7.7, dict(kind="door", approach=1.3, inside=1.3))])

    def cell(x0, z0, x1, z1, bed_at, ry=0.0, chest_at=None, name="hujra"):
        p.bed(*bed_at, ry=ry)
        if chest_at:
            p.chest(*chest_at)
        p.rug((x0 + x1) / 2, (z0 + z1) / 2, 1.4, 1.0)
        p.room(name, x0, z0, x1, z1, y0, T - 0.05)
    cell(-5.5, 5.8, -2.8, 9.6, (-4.0, 9.0), PI / 2, (-5.0, 6.3), "hujra_1")
    cell(2.8, 5.8, 5.5, 9.6, (4.0, 9.0), PI / 2, (5.0, 6.3), "hujra_2")
    cell(5.7, 5.8, 9.6, 9.6, (8.3, 6.4), PI / 2, (9.1, 8.6), "hujra_3")
    # ---- the side ranges: cells either side of the west and east iwans ----
    for sgn in (-1, 1):
        xo0, xo1 = (-10.0, -5.4) if sgn < 0 else (5.4, 10.0)
        court = "right" if sgn < 0 else "left"
        street = "left" if sgn < 0 else "right"
        for (za, zb, nm) in ((1.8, 5.4, "a"), (-5.4, -1.8, "b")):
            rc = (xo0, za, xo1, zb)
            walls(p, *rc, hr, {court: [Opening(0.0, kind="door", approach=2.0, inside=1.5)], street: [W(0.0)]})
            range_roof(rc, band_sides=(street,))
            ix0, ix1 = xo0 + 0.4, xo1 - 0.4
            bx = ix0 + 1.0 if sgn < 0 else ix1 - 1.0
            cell(ix0, za + 0.4, ix1, zb - 0.4, (bx, (za + zb) / 2), PI / 2 if False else 0.0,
                 (bx, zb - 0.75 if za > 0 else za + 0.75), f"hujra_{'w' if sgn < 0 else 'e'}{nm}")
        ri = (xo0, -1.8, xo1, 1.8)
        walls(p, *ri, hi, {court: [Opening(0.0, kind="arch", w=2.4, h=3.0, arch="pointed", inside=1.6, approach=2.0)],
                           street: [W(0.0, sill=2.0)]})
        p.roof_vault(*ri, TI, axis="x")
        cxf = xo1 if sgn < 0 else xo0
        pishtaq(p, (cxf, 0.0), (0.0, -1.0) if sgn < 0 else (0.0, 1.0), (1.0, 0.0) if sgn < 0 else (-1.0, 0.0),
                2.4, TI, TI + 2.5, 1.2, y0 + 3.0 + 1.3)
        nm = "west_iwan" if sgn < 0 else "east_iwan"
        p.room(nm, xo0 + 0.4, -1.4, xo1 - 0.4, 1.4, y0, TI - 0.05)
        p.rug((xo0 + xo1) / 2 - sgn * 0.3, 0.0, 2.4, 2.0)
        rahle(p, (xo0 + 1.0) if sgn < 0 else (xo1 - 1.0), 0.0, ry=PI / 2)
    # ---- the court: paving, the pool and its jet, two stone benches ----
    p.box("paving", (0.0, y0 + 0.01, 0.0), (10.8, 0.02, 10.8), collide=False)
    with p.fitting("pool"):
        for (cx_, cz_, sx, sz) in ((0.0, 1.2, 2.6, 0.2), (0.0, -1.2, 2.6, 0.2), (-1.2, 0.0, 0.2, 2.2), (1.2, 0.0, 0.2, 2.2)):
            p.box("trim", (cx_, y0 + 0.17, cz_), (sx, 0.34, sz))
        p.box("rill", (0.0, y0 + 0.26, 0.0), (2.2, 0.02, 2.2), collide=False)
        p.cyl("trim", 0.0, y0, 0.0, 0.18, 0.5, r_top=0.12, n=10)
    p.bench(-3.6, -1.6, 1.8, 0.45, ry=PI / 2)
    p.bench(3.6, -1.6, 1.8, 0.45, ry=-PI / 2)
    p.room("court", -5.4, -5.4, 5.4, 5.4, y0, y0 + 4.0, enclosed=False, fixtures=0)
    for (a, b) in (((-9.7, 9.7), (-2.7, 9.7)), ((2.7, 9.7), (9.7, 9.7))):
        flags(p, (a[0], T + 1.05, a[1]), (b[0], T + 1.05, b[1]), n=13)
    return p


def xa_hospital() -> Piece:
    src = f"{RIDE} s3.2 core trade closures (XA_TRADES healers and nurses gap): xa_hospital (bimaristan clinic with cooling rill)"
    p = xa_piece("xa_hospital", "healers", "Bimaristan (hospital with a cooling rill)", src, batter=0.0,
                 types=["healers", "hospital", "bimaristan"], family="healers", wealth=0.65)
    xm(p, "tile", "rill", "linen", "clay")
    p.io = trade_io("xanadu", "healers", process=["vestibule", "examination_room", "dispensary", "mens_ward",
                                                   "womens_ward", "bath_house", "kitchen", "salsabil_iwan"])
    y0 = p.ground_slab(-11.15, -8.15, 11.15, 8.15)
    hr, hi = 4.0, 5.4
    T, TI = y0 + hr, y0 + hi
    # ---- wards first (the `_in` shot opens on the men's ward) ----
    for sgn in (-1, 1):
        xo0, xo1 = (-11.0, -6.6) if sgn < 0 else (6.6, 11.0)
        court = "right" if sgn < 0 else "left"
        street = "left" if sgn < 0 else "right"
        rc = (xo0, -4.4, xo1, 3.6)
        # court side u: right u = cz - z, left u = z - cz (cz = -0.4)
        uc = (lambda z: -0.4 - z) if sgn < 0 else (lambda z: z + 0.4)
        sd = {court: [Opening(uc(-0.4), kind="door", w=1.4, approach=2.0, inside=1.2), W(uc(2.2)), W(uc(-3.0))],
              street: [W(-2.6, sill=1.6, grille=True), W(0.0, sill=1.6, grille=True), W(2.6, sill=1.6, grille=True)]}
        walls(p, *rc, hr, sd)
        p.roof_flat(*rc, T, parapet=0.7)
        bband(p, rc, T - 0.5, 0.36, sides=(street,))
        bx = xo0 + 1.4 if sgn < 0 else xo1 - 1.4
        for k in range(5):
            p.bed(bx, -3.35 + 1.5 * k, ry=PI / 2)
            if k < 4:
                jar(p, bx - sgn * 0.75, -2.6 + 1.5 * k, 0.16, 0.42, role="clay")
        p.table((xo0 + xo1) / 2 + sgn * 0.6, 2.7, 1.2, 0.6)
        nm = "mens_ward" if sgn < 0 else "womens_ward"
        p.room(nm, xo0 + 0.4, -4.0, xo1 - 0.4, 3.2, y0, T - 0.05, fixtures=2)
    # ---- front range: vestibule iwan, examination room, dispensary ----
    r_v = (-2.2, 3.6, 2.2, 8.0)
    walls(p, *r_v, hi, sides={"front": [Opening(0.0, kind="door", w=2.0, h=3.0, pair=True, style="banded", arch="pointed")],
                              "back": [Opening(0.0, kind="arch", w=2.4, h=3.2, arch="pointed", inside=1.6, approach=2.4)]})
    p.roof_vault(*r_v, TI, axis="z")
    pishtaq(p, (0.0, 8.0), (1.0, 0.0), (0.0, 1.0), 2.75, TI, TI + 2.9, 1.0, y0 + 3.0 + 1.24, mins=True)
    p.room("vestibule", -1.8, 4.0, 1.8, 7.6, y0, TI - 0.05)
    p.bench(-1.45, 5.8, 2.6, 0.45, ry=PI / 2, back=True)
    r_ex = (-11.0, 3.6, -2.2, 8.0)                                       # cx -6.6
    s_ex = {"front": [W(-2.4), W(2.2)], "back": [Opening(-6.6 + 4.4, kind="door", approach=2.0, inside=1.5)], "left": [W(0.0)]}
    walls(p, *r_ex, hr, s_ex)
    p.roof_flat(*r_ex, T, parapet=0.7)
    bband(p, r_ex, T - 0.5, 0.36, sides=("front", "left"))
    p.table(-6.6, 6.6, 1.0, 2.0, 0.8)                                    # the examination couch-table
    p.box("linen", (-6.6, y0 + 0.82, 6.6), (0.9, 0.04, 1.9), collide=False)
    p.desk(-9.4, 5.4, 1.2, 0.6, ry=PI / 2)
    p.shelves(-10.35, 7.0, 1.6, 0.4, 2.0, ry=PI / 2, goods="jars")
    p.bench(-3.0, 6.0, 2.0, 0.45, ry=-PI / 2)
    p.room("examination_room", -10.6, 4.0, -2.6, 7.6, y0, T - 0.05, fixtures=2)
    r_d = (2.2, 3.6, 11.0, 8.0)                                          # cx 6.6
    s_d = {"front": [Opening(8.8 - 6.6, kind="door", inside=1.4), W(-2.2)], "back": [Opening(6.6 - 4.2, kind="door", approach=2.0, inside=1.4)],
           "right": [W(0.0)]}
    walls(p, *r_d, hr, s_d)
    p.roof_flat(*r_d, T, parapet=0.7)
    bband(p, r_d, T - 0.5, 0.36, sides=("front", "right"))
    p.counter(8.8, 5.6, 2.4, 0.6, 1.0, grille=True, grille_h=0.9)         # public counter across the street door's bay
    p.shelves(10.35, 5.6, 3.0, 0.4, 2.2, ry=-PI / 2, goods="jars")
    p.shelves(6.4, 4.25, 3.2, 0.4, 2.2, ry=0.0, goods="jars")
    p.table(5.0, 6.4, 1.4, 0.7)
    with p.fitting("mortar"):
        p.lathe("trim", [(0.0, 0.0), (0.18, 0.0), (0.16, 0.22), (0.1, 0.2), (0.0, 0.12)], 5.2, y0 + 0.76, 6.4, n=10)
    p.room("dispensary", 2.6, 4.0, 10.6, 7.6, y0, T - 0.05, fixtures=2)
    # ---- back range: bath house, salsabil iwan, kitchen ----
    r_s = (-2.6, -8.0, 2.6, -4.4)
    walls(p, *r_s, hi, sides={"front": [Opening(0.0, kind="arch", w=3.0, h=3.3, arch="pointed", inside=0.9, approach=2.4)]})
    p.roof_vault(*r_s, TI, axis="z")
    pishtaq(p, (0.0, -4.4), (1.0, 0.0), (0.0, 1.0), 3.15, TI, TI + 2.9, 1.5, y0 + 3.3 + 1.85)
    with p.fitting("salsabil"):
        # the carved chute on the back wall and its basin
        R = rot_x(-0.95)
        p.box("tile", (0.0, y0 + 1.55, -7.32), (1.0, 2.0, 0.12), rot=R, collide=False)
        p.box("rill", (0.0, y0 + 1.55, -7.25), (0.8, 1.9, 0.02), rot=R, collide=False)
        p.box("trim", (0.0, y0 + 0.2, -6.7), (1.6, 0.4, 0.9))
        p.box("rill", (0.0, y0 + 0.38, -6.7), (1.36, 0.02, 0.66), collide=False)
    rill(p, -0.22, -6.25, 0.22, -1.6, y0)
    p.room("salsabil_iwan", -2.2, -7.6, 2.2, -4.8, y0, TI - 0.05)
    r_b = (-11.0, -8.0, -2.6, -4.4)                                      # cx -6.8
    walls(p, *r_b, hr, {"front": [Opening(-4.4 + 6.8, kind="door", approach=2.0, inside=1.4)], "back": [W(1.8), W(-2.2)],
                         "left": [W(0.0, sill=1.8)]})
    p.roof_flat(*r_b, T, parapet=0.7)
    bband(p, r_b, T - 0.5, 0.36, sides=("back", "left"))
    p.hearth(-10.2, -6.2, 1.2, 0.8, ry=PI / 2, hood=True, flue_to=False)        # flue() below
    p.vat(-10.1, -7.3, 0.4, 0.7, y=y0 + 0.0, role="bronze")
    p.trough(-7.4, -7.35, 1.6)
    p.trough(-5.4, -7.35, 1.6)
    p.bench(-7.4, -5.4, 2.4, 0.45)
    p.box("trim", (-8.6, y0 + 0.05, -6.0), (1.8, 0.1, 0.8), collide=False)
    p.room("bath_house", -10.6, -7.6, -3.0, -4.8, y0, T - 0.05)
    flue(p, -10.4, -6.2, y0 + 2.3, T + 1.3)
    r_k = (2.6, -8.0, 11.0, -4.4)                                        # cx 6.8
    walls(p, *r_k, hr, {"front": [Opening(4.4 - 6.8, kind="door", approach=2.0, inside=1.4)], "back": [W(-1.8), W(2.2)],
                         "right": [W(0.0, sill=1.8)]})
    p.roof_flat(*r_k, T, parapet=0.7)
    bband(p, r_k, T - 0.5, 0.36, sides=("back", "right"))
    p.hearth(10.2, -6.4, 1.4, 0.9, ry=-PI / 2, hood=True, flue_to=False)        # flue() below
    p.vat(9.4, -7.3, 0.4, 0.6, role="bronze")
    p.table(7.2, -6.2, 2.0, 0.8)
    p.shelves(6.6, -7.35, 2.4, 0.4, 2.0, goods="jars")
    for k in range(3):
        jar(p, 3.4 + 0.75 * k, -7.3, 0.3, 0.8)
    p.room("kitchen", 3.0, -7.6, 10.6, -4.8, y0, T - 0.05)
    flue(p, 10.4, -6.4, y0 + 2.3, T + 1.3)
    # ---- the court: paving, the rill to the pool, plane-tree tubs ----
    p.box("paving", (0.0, y0 + 0.01, -0.4), (13.2, 0.02, 8.0), collide=False)
    rill(p, -0.22, -4.4, 0.22, -1.6, y0)
    with p.fitting("court pool"):
        n8 = 8
        rp = 1.25
        p.lathe("trim", [(rp, 0.0), (rp, 0.36), (rp - 0.18, 0.36), (rp - 0.18, 0.0)], 0.0, y0, -0.4, n=n8, smooth=False)
        p.cyl("rill", 0.0, y0 + 0.26, -0.4, rp - 0.17, 0.02, n=n8, collide=False)
        p.cyl("trim", 0.0, y0, -0.4, 0.2, 0.55, r_top=0.12, n=10)
        p._collide_box((0.0, y0 + 0.18, -0.4), (2 * rp, 0.36, 2 * rp), None)
    for (x, z) in ((-3.0, 1.7), (3.0, 1.7), (-3.0, -2.7), (3.0, -2.7)):
        with p.fitting("tree tub"):
            p.box("trim", (x, y0 + 0.25, z), (1.0, 0.5, 1.0))
            p.box("earth", (x, y0 + 0.49, z), (0.86, 0.02, 0.86), collide=False)
            p.cyl("timber", x, y0 + 0.5, z, 0.09, 1.6, r_top=0.06, n=7, collide=False)
            for k in range(3):
                p.sphere("jade", (x + 0.15 * math.cos(k * 2.1), y0 + 2.1 + 0.25 * k, z + 0.15 * math.sin(k * 2.1)),
                         0.55 - 0.1 * k, n=8)
    p.room("court", -6.6, -4.4, 6.6, 3.6, y0, y0 + 4.0, enclosed=False, fixtures=0)
    for x in (-8.8, 8.8):
        flags(p, (x, T + 1.05, 7.7), (x, T + 1.05, -7.7), n=17)
    return p


def xa_bakery() -> Piece:
    src = f"{RIDE} s3.2 core trade closures (XA_TRADES bakers gap: 'a bakery'): xa_bakery; kernel trade form bakery"
    p = xa_piece("xa_bakery", "workshop", "Bakery (nan tandoors, a street hatch)", src, types=["workshop", "bakery"],
                 family="bakery")
    xm(p, "clay", "grain")
    p.io = trade_io("xanadu", "bakery", station="tandoor",
                    process=["flour_store", "kneading_trough", "proving_rack", "tandoor", "cooling_shelves", "sales_hatch"])
    rect = (-5.0, -4.0, 5.0, 4.0)
    sides = {"front": [Opening(-2.6, kind="door", style="banded"), W(1.9, w=2.0, h=1.1, sill=0.9, arch="flat", shutters=True)],
             "back": [W(-2.0)], "left": [W(0.6)], "right": [W(-0.6, sill=1.6, h=0.8)]}
    (ix0, iz0, ix1, iz1), top = xa_shell(p, rect, 3.0, sides)
    y0 = p.y0
    # flour store (back left): sacks, a flour bin
    p.sacks(-4.1, -3.2, 6)
    with p.fitting("flour bin"):
        p.box("plank", (-2.6, y0 + 0.45, -3.25), (1.2, 0.9, 0.6))
        p.box("grain", (-2.6, y0 + 0.905, -3.25), (1.1, 0.01, 0.5), collide=False)
    # kneading trough and the dough table
    with p.fitting("kneading trough"):
        p.box("plank", (-1.6, y0 + 0.55, -1.2), (1.8, 0.3, 0.7))
        for s in (-1, 1):
            p.box("timber", (-1.6 + s * 0.75, y0 + 0.2, -1.2), (0.1, 0.4, 0.6), collide=False)
        p.sphere("grain", (-1.9, y0 + 0.72, -1.2), 0.22, scale=(1.2, 0.4, 1.0), n=8)
    p.rack(-4.35, 0.8, 1.8, 1.8, ry=PI / 2, hangs=None, n=4)         # the proving rack of dough boards
    with p.fitting("dough boards"):
        for k in range(3):
            p.box("plank", (-4.35, y0 + 1.05 + k * 0.33, 0.8), (0.5, 0.03, 1.7), collide=False)
            for i in range(4):
                p.sphere("grain", (-4.35, y0 + 1.1 + k * 0.33, 0.2 + i * 0.4), 0.11, scale=(1.0, 0.45, 1.0), n=6)
    # two tandoors at the back right, the firewood, the flue
    tandoor(p, 1.8, -2.9)
    tandoor(p, 3.6, -2.9)
    with p.fitting("firewood"):
        for k in range(6):
            p.mb.add_cylinder("timber", 0.07, 0.07, 1.1, n_seg=6, center=(4.3, y0 + 0.08 + (k // 3) * 0.14, -1.2 + (k % 3) * 0.15),
                              rot=rot_x(PI / 2) @ rot_z(0.05 * k))
        p._collide_box((4.3, y0 + 0.15, -1.05), (0.4, 0.3, 1.1), None)
    flue(p, 2.7, -3.25, y0 + 1.9, top + 1.1)
    with p.fitting("smoke hood"):
        p.box("wall_in", (2.7, (y0 + 2.05 + top) / 2, -3.0), (3.2, top - y0 - 2.05, 0.9), collide=False)
    # cooling shelves and the sales counter at the hatch
    p.shelves(4.35, 1.4, 1.8, 0.4, 1.8, ry=-PI / 2, goods="none", n=4)
    p.counter(1.9, 2.95, 2.6, 0.6, 1.0)
    with p.fitting("nan on the counter"):
        for i in range(5):
            p.cyl("grain", 1.0 + i * 0.45, y0 + 1.0, 2.95, 0.18, 0.03, n=10, collide=False)
    p.room("bakehouse", ix0, iz0, ix1, iz1, y0, top - 0.05, fixtures=2)
    p.awning(0.6, 4.05, 3.2, 5.1, y0 + 2.1, y0 + 2.5)
    return p


def xa_butcher() -> Piece:
    src = f"{RIDE} s3.2 core trade closures (XA_TRADES butchers gap: 'a butcher's shop'): xa_butcher; kernel trade form butcher"
    p = xa_piece("xa_butcher", "workshop", "Butcher's shop (slaughter bay at the back)", src, types=["workshop", "butcher"],
                 family="butcher")
    xm(p, "clay")
    p.io = trade_io("xanadu", "butcher", process=["beast_door", "hoist_and_gutter", "carcass_rail", "cutting_blocks",
                                                   "salting_trough", "hide_pile", "tallow_pot", "shop_counter"])
    rect = (-4.5, -3.5, 4.5, 3.5)
    sides = {"front": [Opening(-2.6, kind="door", style="banded"), W(1.4, w=2.2, h=1.2, sill=0.9, arch="flat", shutters=True)],
             "back": [Opening(1.8, kind="door", w=1.4, style="banded", inside=1.5)], "left": [W(0.0, sill=1.6, h=0.8, grille=True)]}
    (ix0, iz0, ix1, iz1), top = xa_shell(p, rect, 3.0, sides)
    y0 = p.y0
    # the slaughter bay (back left): a hoist beam with its pulley, the blood gutter to a drain jar
    with p.fitting("hoist"):
        for x in (-3.9, -2.5):
            p.box("timber", (x, y0 + 1.35, -2.4), (0.16, 2.7, 0.16))
        p.box("timber", (-3.2, y0 + 2.65, -2.4), (1.8, 0.16, 0.16), collide=False)
        p.cyl("metal", -3.2, y0 + 2.3, -2.4, 0.1, 0.12, n=10, collide=False)
        p.tube("timber", (-3.2, y0 + 2.3, -2.4), (-3.2, y0 + 1.2, -2.4), 0.01, n=4)
        p.sphere("hide", (-3.2, y0 + 0.85, -2.4), 0.3, scale=(0.8, 1.4, 0.6), n=8)
    p.box("trim", (-2.5, y0 + 0.02, -1.8), (3.0, 0.04, 0.2), collide=False)      # the gutter's stone lip
    p.box("liquid", (-2.5, y0 + 0.041, -1.8), (2.9, 0.004, 0.1), collide=False)
    jar(p, -0.8, -1.8, 0.22, 0.5, role="clay")
    # the carcass rail along the back wall, the cutting blocks, the salting trough and hide pile
    p.hooks_rail((-0.4, y0 + 2.35, -2.9), (3.8, y0 + 2.35, -2.9), n=7, carcass=4)
    p.block(-0.6, 0.3)
    p.block(0.6, -0.2)
    p.trough(-3.8, 0.9, 1.4, ry=PI / 2)
    with p.fitting("hide pile"):
        p.box("hide", (3.6, y0 + 0.15, 0.2), (0.9, 0.3, 1.1), chamfer=True)
        p.box("hide", (3.6, y0 + 0.35, 0.25), (0.8, 0.1, 0.9), ry=0.2, chamfer=True, collide=False)
    p.vat(3.6, -1.3, 0.36, 0.6, role="bronze")                          # the tallow pot
    # the shop: counter under the window, joints on a rail over it
    p.counter(1.4, 2.25, 2.6, 0.7, 0.95)
    p.hooks_rail((0.3, y0 + 2.4, 2.75), (2.6, y0 + 2.4, 2.75), n=5, carcass=3)
    p.room("shop_and_slaughter_bay", ix0, iz0, ix1, iz1, y0, top - 0.05, fixtures=2)
    p.awning(0.0, 3.55, 2.8, 4.6, y0 + 2.1, y0 + 2.45)
    return p


def xa_brewhouse() -> Piece:
    src = f"{RIDE} s3.2 core trade closures (XA_TRADES brewers gap: 'a brewhouse'): xa_brewhouse; kernel trade form brewhouse"
    p = xa_piece("xa_brewhouse", "workshop", "Brewhouse (barley beer and arak still)", src, types=["workshop", "brewhouse"],
                 family="brewhouse")
    xm(p, "clay", "grain")
    p.io = trade_io("xanadu", "brewhouse", process=["grain_store", "steeping_cistern", "malting_floor", "mash_tun",
                                                     "fermenting_jars", "pot_still", "casks"])
    rect = (-6.0, -4.5, 6.0, 4.5)
    sides = {"front": [Opening(-4.0, kind="door", w=1.4, style="banded"), W(-0.8), W(2.2)],
             "back": [Opening(-4.4, kind="door", style="banded", inside=1.5), W(0.0), W(3.6)],
             "left": [W(0.0)], "right": [W(0.0, sill=1.6, h=0.9)]}
    (ix0, iz0, ix1, iz1), top = xa_shell(p, rect, 3.4, sides)
    y0 = p.y0
    # grain store by the front door, the steeping cistern, the malting floor
    p.sacks(-5.3, 2.2, 6)
    with p.fitting("steeping cistern"):
        p.pit(-4.6, -0.4, 1.6, 1.1, 0.75, role="trim")
    with p.fitting("malting floor"):
        p.box("trim", (-2.2, y0 + 0.06, -1.6), (2.4, 0.12, 2.6))
        p.box("grain", (-2.2, y0 + 0.13, -1.6), (2.2, 0.03, 2.4), collide=False)
        p.box("plank", (-1.3, y0 + 0.2, -1.0), (0.3, 0.02, 0.2), ry=0.4, collide=False)
        p.tube("timber", (-1.3, y0 + 0.21, -1.0), (-0.9, y0 + 1.3, -0.7), 0.02, n=4)
    # the mash tun over its hearth, then the fermenting jars
    with p.fitting("mash tun"):
        p.box("trim", (0.6, y0 + 0.35, -3.2), (1.9, 0.7, 1.6))
        p.box("liquid", (0.6, y0 + 0.3, -2.39), (0.5, 0.3, 0.02), collide=False)
        p.vat(0.6, -3.2, 0.75, 1.0, y=y0 + 0.7, role="bronze")
        p.fixture((0.6, y0 + 0.5, -2.1), kind="hearth", floor_y=y0, ceil_y=top, rng=5.0, amp=0.8)
    flue(p, 0.6, -4.0, y0 + 2.1, top + 1.1)
    for k in range(4):
        jar(p, 0.0 + k * 0.85, 0.6, 0.36, 0.95, lid=True)
    for k in range(3):
        jar(p, 0.4 + k * 0.85, 1.55, 0.36, 0.95, lid=k != 1)
    # the pot still (arak) and its worm tub; casks by the window
    p.still(2.9, -3.3, ry=-PI / 2)
    for k in range(4):
        p.barrel(5.2, 3.6 - 0.75 * k)
    p.tun(3.6, 3.4, 0.45, 1.6, ry=0.0, lying=True)
    p.room("brewhouse", ix0, iz0, ix1, iz1, y0, top - 0.05, fixtures=2)
    return p


def xa_tannery() -> Piece:
    src = f"{RIDE} s3.2 core trade closures (XA_TRADES tanners gap: 'a tannery'): xa_tannery; kernel trade form tannery"
    p = xa_piece("xa_tannery", "workshop", "Tannery (lime and bark pits, beam house)", src, types=["workshop", "tannery"],
                 family="tannery")
    xm(p, "lime", "bark")
    p.io = trade_io("xanadu", "tannery", process=["soak_pits", "lime_pits", "fleshing_beams", "tan_pits", "drying_racks",
                                                   "currier_room"])
    W_, D_ = 16.0, 12.0
    # the beam house along the back (z -6..-1)
    rect = (-8.0, -6.0, 8.0, -1.0)                                       # cx 0, cz -3.5
    sides = {"front": [Opening(-5.0, kind="door", style="banded"), Opening(4.6, kind="door", style="banded"), W(-1.6), W(1.6)],
             "back": [W(-4.0, sill=1.6, h=0.9), W(0.0, sill=1.6, h=0.9), W(4.0, sill=1.6, h=0.9)],
             "left": [W(0.0)], "right": [W(0.0)]}
    p.ground_slab(-8.15, -6.15, 8.15, -1.0)
    y0 = p.y0
    ix0, iz0, ix1, iz1 = walls(p, *rect, 3.2, sides)
    frames_for(p, rect, sides)
    top = y0 + 3.2
    p.roof_flat(*rect, top, parapet=0.6)
    bband(p, rect, top - 0.5, 0.36)
    corner_finials(p, rect, top, 0.6)
    part_z(p, 2.4, iz0, iz1, 3.2, doors=[(-3.6, dict(kind="door", approach=1.3, inside=1.3))])
    # beam house: hides in, fleshing beams (inclined half-logs), the bark store
    for k in range(3):
        with p.fitting("fleshing beam"):
            bx = -6.0 + k * 2.4
            p.box("timber", (bx, y0 + 0.55, -4.2), (0.36, 0.12, 1.8), rot=rot_x(-0.45), collide=False)
            p.box("timber", (bx, y0 + 0.4, -4.85), (0.4, 0.8, 0.12))
            p.box("hide", (bx, y0 + 0.64, -4.1), (0.5, 0.03, 1.2), rot=rot_x(-0.45), collide=False)
            p._collide_box((bx, y0 + 0.5, -4.3), (0.45, 1.0, 1.8), None)
    with p.fitting("hide stack"):
        for k in range(5):
            p.box("hide", (-6.6, y0 + 0.08 + k * 0.08, -2.0), (1.2, 0.07, 1.0), ry=0.15 * k, chamfer=True)
    with p.fitting("bark store"):
        for k in range(8):
            p.mb.add_cylinder("bark", 0.13, 0.13, 1.4, n_seg=8, center=(0.4 + (k % 4) * 0.28, y0 + 0.13 + (k // 4) * 0.24, -4.9),
                              rot=rot_z(PI / 2) @ rot_x(0.0) @ rot_y(PI / 2))
        p._collide_box((0.82, y0 + 0.26, -4.9), (1.2, 0.52, 1.4), None)
    p.room("beam_house", ix0, iz0, 2.3, iz1, y0, top - 0.05, fixtures=2)
    # currier's room (right): the finishing table, sleeking stones, the leather stacks and shelves
    p.table(5.2, -4.6, 2.0, 0.9, 0.9)
    p.box("hide", (5.2, y0 + 0.92, -4.6), (1.4, 0.02, 0.7), collide=False)
    p.shelves(7.35, -3.4, 2.4, 0.45, 2.0, ry=-PI / 2, goods="none")
    with p.fitting("leather stack"):
        for k in range(4):
            p.box("hide", (3.8, y0 + 0.1 + k * 0.1, -4.9), (1.0, 0.08, 0.8), ry=0.1 * k, chamfer=True)
    p.room("currier_room", 2.5, iz0, ix1, iz1, y0, top - 0.05)
    # the walled yard (z -1..6): gate front; soak and lime pits (left), tan pits (right), racks along the front
    p.box("paving", (0.0, 0.03, 2.5), (15.5, 0.06, 6.9), collide=False)
    p.compound_wall(-7.85, -1.0, 7.85, 5.85, 2.4, t=0.3, gates={"front": [Opening(0.0, kind="gate", w=2.4)]}, skip=("back",))
    yy = 0.06
    for i, (x, z) in enumerate(((-6.4, 0.4), (-4.4, 0.4), (-6.4, 2.4), (-4.4, 2.4))):
        p.pit(x, z, 1.7, 1.4, 0.6, y=yy, role="trim")
        if i >= 2:
            p.box("lime", (x, yy + 0.52, z), (1.3, 0.02, 1.0), collide=False)
    for (x, z) in ((4.4, 0.4), (6.4, 0.4), (4.4, 2.4), (6.4, 2.4)):
        p.pit(x, z, 1.7, 1.4, 0.6, y=yy, role="trim")
    for x in (-5.4, -3.2, 3.2, 5.4):
        p.rack(x, 4.6, 1.8, 2.0, y=yy, hangs="hide", n=3)
    p.room("yard", -7.7, -0.85, 7.7, 5.7, 0.0, 3.0, enclosed=False, fixtures=0)
    return p


def xa_funerary_court() -> Piece:
    src = (f"{RIDE} s3.2 core trade closures (XA_TRADES priests and undertakers gap: 'a funerary temple or burial court'): "
           "xa_funerary_court (octagonal turbe); kernel trade form funerary_court")
    p = xa_piece("xa_funerary_court", "funerary_court", "Burial court with an octagonal turbe", src, batter=0.0,
                 types=["funerary_court", "turbe", "burial_court"], family="funerary_court", wealth=0.6)
    xm(p, "tile", "linen", "clay", "rill")
    p.io = trade_io("xanadu", "funerary_court", process=["gate", "ghassal_khana", "namazgah", "graves", "turbe"])
    # the turbe first (the `_in` shot): an octagon on a podium, door to the court (+z), a turquoise tent roof
    tz, pod = -2.0, 0.45
    ac, t_o, h_t = 2.6, 0.45, 4.6                                       # centre-line apothem, wall thickness, height
    c8 = math.cos(PI / 8)

    def rv(ap):                                                          # octagon vertex radius for an apothem
        return ap / c8
    O8 = dict(n=8, smooth=False, theta0=PI / 8, theta1=PI / 8 + TAU)   # lathe vertices on the walls' corners
    ap_p = 3.3
    p.lathe("trim", [(0.0, 0.0), (rv(ap_p), 0.0), (rv(ap_p), pod), (0.0, pod)], 0.0, 0.0, tz, **O8)
    p._collide_box((0.0, pod / 2, tz), (2 * ap_p, pod, 2 * ap_p), None)
    p._collide_box((0.0, pod / 2, tz), (2 * ap_p, pod, 2 * ap_p), rot_y(PI / 4))
    p.box("trim", (0.0, 0.15, tz + ap_p + 0.3), (2.2, 0.3, 0.6))            # steps up the podium to the door
    p.box("trim", (0.0, 0.075, tz + ap_p + 0.75), (2.2, 0.15, 0.3))
    p.y0 = pod
    ext = t_o / 2 * math.tan(PI / 8)
    for k in range(8):                                                   # eight straight faces, k = 0 the front (+z)
        a0, a1 = -PI / 8 + k * PI / 4, PI / 8 + k * PI / 4
        A = (rv(ac) * math.sin(a0), tz + rv(ac) * math.cos(a0))
        B_ = (rv(ac) * math.sin(a1), tz + rv(ac) * math.cos(a1))
        ops = [Opening(0.0, kind="door", w=1.3, h=2.6, style="banded", arch="pointed", approach=2.6, inside=1.3)] if k == 0 \
            else ([W(0.0, w=0.7, h=1.3, sill=1.2, grille=True, arch="pointed")] if k in (2, 6) else [])
        p.wall(A, B_, h_t, t=t_o, openings=ops, ext=ext)
    yt = h_t + pod
    ro = rv(ac + t_o / 2)
    p.lathe("tile", [(ro + 0.02, yt - 0.62), (ro + 0.03, yt - 0.62), (ro + 0.03, yt - 0.2), (ro + 0.02, yt - 0.2)], 0.0, 0.0,
            tz, **O8)
    p.lathe("trim", [(ro - 0.05, yt - 0.2), (ro + 0.18, yt - 0.2), (ro + 0.18, yt), (ro - 0.05, yt)], 0.0, 0.0, tz, **O8)
    p.lathe("wall_in", [(0.0, yt - 0.22), (ro - 0.04, yt - 0.22), (ro - 0.04, yt - 0.2), (0.0, yt - 0.2)], 0.0, 0.0, tz, **O8)
    re, rh = ro + 0.3, 3.3                                               # the eight-sided tent roof in turquoise tile
    p.lathe("dome", [(re, yt - 0.06), (re, yt + 0.06), (0.0, yt + rh)], 0.0, 0.0, tz, **O8)
    p.lathe("wall_in", [(0.0, yt + rh - 0.18), (re - 0.1, yt - 0.02)], 0.0, 0.0, tz, **O8)
    p._collide_box((0.0, yt + rh * 0.3, tz), (2 * ro * 0.8, rh * 0.6, 2 * ro * 0.8), None)
    finial(p, 0.0, yt + rh - 0.1, tz, 1.3)
    with p.fitting("cenotaph"):
        p.box("trim", (0.0, pod + 0.2, tz - 0.5), (1.6, 0.4, 2.4))
        p.box("trim", (0.0, pod + 0.55, tz - 0.5), (1.2, 0.3, 2.0))
        p.box("tile", (0.0, pod + 0.73, tz - 0.5), (1.0, 0.06, 1.8), collide=False)
        p.box("indigo", (0.0, pod + 0.85, tz - 0.5), (0.9, 0.18, 1.7), chamfer=True, collide=False)
    p.lamp(0.0, yt - 0.2, tz - 0.5, hang=1.3)
    p.rug(0.0, tz + 1.3, 1.6, 0.8)
    p.room("turbe", -1.65, tz - 1.65, 1.65, tz + 1.65, pod, yt - 0.25, fixtures=1)
    # the court's walls and gate (front +z), paving
    W_, D_ = 14.0, 14.0
    p.compound_wall(-6.85, -6.85, 6.85, 6.85, 2.6, t=0.3, gates={"front": [Opening(0.0, kind="gate", w=2.2, arch="pointed")]})
    for s in (-1, 1):                                                    # gate piers with tile panels
        p.box("wall", (s * 1.55, 1.9, 6.85), (0.6, 3.8, 0.6))
        p.box("tile", (s * 1.55, 2.0, 7.165), (0.4, 2.6, 0.03), collide=False)
    p.box("wall", (0.0, 3.5, 6.85), (3.7, 0.6, 0.6))
    p.box("tile", (0.0, 3.5, 7.165), (2.5, 0.3, 0.03), collide=False)
    p.box("trim", (0.0, 3.86, 6.85), (3.9, 0.12, 0.7), collide=False)
    # the washing house (ghassal-khana), back left: a washing slab, water jars, shroud shelves
    rect = (-6.7, -6.7, -3.3, -3.5)                                      # cx -5.0, cz -5.1
    walls(p, *rect, 2.9, {"right": [Opening(0.0, kind="door", approach=1.4, inside=1.2)], "back": [W(0.0, sill=1.6, h=0.8)]},
          y0=0.0, t=0.3)
    p.y0 = 0.06
    p.box("paving", (-5.0, 0.03, -5.1), (3.0, 0.06, 2.6), collide=False)
    p.roof_flat(*rect, 2.9, parapet=0.4)
    with p.fitting("washing slab"):
        p.box("trim", (-5.85, 0.06 + 0.4, -5.3), (0.8, 0.8, 2.0))
        p.box("trim", (-5.85, 0.06 + 0.83, -5.3), (0.9, 0.06, 2.1), collide=False)
        p.box("rill", (-5.85, 0.06 + 0.865, -5.3), (0.7, 0.01, 1.9), collide=False)
    jar(p, -4.0, -6.1, 0.28, 0.75, y=0.06)
    jar(p, -4.0, -4.2, 0.28, 0.75, y=0.06)
    p.shelves(-6.45, -4.1, 0.9, 0.35, 1.6, ry=PI / 2, goods="bolts", n=4, y=0.06)
    p.room("ghassal_khana", -6.4, -6.4, -3.6, -3.8, 0.06, 2.85)
    # the prayer platform (namazgah), back right: a raised stone floor with a mihrab wall and the bier
    p.box("trim", (5.0, 0.2, -5.0), (3.2, 0.4, 3.0))
    p.box("wall", (5.0, 1.5, -6.4), (3.2, 3.0, 0.3))
    p.box("tile", (5.0, 1.45, -6.235), (1.0, 1.9, 0.03), collide=False)
    p.box("soot", (5.0, 1.3, -6.215), (0.6, 1.5, 0.02), collide=False)
    p.bier(5.0, -4.8, ry=0.0, y=0.4)
    p.room("namazgah", 3.4, -6.2, 6.6, -3.5, 0.4, 3.0, enclosed=False, fixtures=0)
    # graves in rows either side of the path, headstones toward the turbe
    for row, z in enumerate((2.5, 4.4)):
        for s in (-1, 1):
            for k in range(2):
                x = s * (2.6 + k * 1.8)
                with p.fitting("grave"):
                    p.box("trim", (x, 0.12, z), (0.7, 0.24, 1.8))
                    p.box("trim", (x, 0.55, z - 0.82), (0.5, 0.9, 0.12), chamfer=True)
                    p.sphere("trim", (x, 1.02, z - 0.82), 0.14, n=8)
    p.room("court", -6.7, -6.7, 6.7, 6.7, 0.0, 3.0, enclosed=False, fixtures=0)
    mast = roof_mast(p, -5.0, 3.15, -5.1, 1.6)
    flags(p, mast, (-0.3, 3.86, 6.85), n=15, sag=0.6)
    return p


def xa_coop() -> Piece:
    src = (f"{RIDE} s3.2 core trade closures (XA_TRADES swineherds and duck keepers gap: 'a coop'): xa_coop; kernel trade "
           "form sty_coop")
    p = xa_piece("xa_coop", "workshop", "Poultry yard (hen house, pigeon tower, duck pond)", src,
                 types=["workshop", "coop", "sty_coop"], family="sty_coop")
    xm(p, "grain", "rill", "clay")
    p.io = trade_io("xanadu", "sty_coop", inputs=["fodder", "grain", "scraps", "water"], outputs=["eggs", "fowl", "squab", "manure"],
                    station="nest_boxes", process=["feed_store", "hen_house", "nest_boxes", "egg_table", "pigeon_tower", "duck_pond"])
    # the hen house and feed store along the back
    rect = (-6.0, -5.0, 2.0, -1.0)                                       # cx -2.0, cz -3.0
    sides = {"front": [Opening(-1.0, kind="door", style="banded", inside=1.4), W(1.8, sill=1.2, h=0.8),
                       Opening(-3.6, kind="hole", w=0.4, h=0.45, arch="flat")],
             "left": [W(0.0, sill=1.4, h=0.8)]}
    (ix0, iz0, ix1, iz1), top = xa_shell(p, rect, 2.75, sides, parapet=0.5)
    y0 = p.y0
    part_z(p, -1.6, iz0, iz1, 2.75, doors=[(-2.3, dict(kind="door", approach=1.2, inside=1.2))])
    # feed store (right part, x -1.5..1.6): sacks, a grain bin, the egg table
    p.sacks(1.0, -4.3, 4)
    with p.fitting("grain bin"):
        p.box("plank", (1.15, y0 + 0.45, -2.3), (0.7, 0.9, 1.2))
        p.box("grain", (1.15, y0 + 0.905, -2.3), (0.6, 0.01, 1.1), collide=False)
    with p.fitting("egg table"):
        p.table(-0.6, -4.25, 1.2, 0.6)
        for i in range(3):
            p.cyl("reed", -0.9 + i * 0.3, y0 + 0.76, -4.25, 0.13, 0.1, r_top=0.15, n=10, collide=False)
            p.sphere("linen", (-0.9 + i * 0.3, y0 + 0.84, -4.25), 0.06, n=6)
    p.room("feed_store", -1.5, iz0, ix1, iz1, y0, top - 0.05)
    # hen house (left part, x -5.6..-1.7): perches, nest boxes along the back, the pop-hole
    with p.fitting("perches"):
        for k in range(3):
            p.tube("timber", (-5.5, y0 + 0.6 + k * 0.35, -2.2 - k * 0.35), (-4.1, y0 + 0.6 + k * 0.35, -2.2 - k * 0.35), 0.03, n=5)
        for x in (-5.4, -4.2):
            p.tube("timber", (x, y0, -2.0), (x, y0 + 1.4, -3.1), 0.035, n=5)
        p._collide_box((-4.8, y0 + 0.7, -2.6), (1.6, 1.4, 1.3), None)
    with p.fitting("nest boxes"):
        for i in range(5):
            for j in range(2):
                x = -5.2 + i * 0.5
                p.box("plank", (x, y0 + 0.35 + j * 0.45, -4.35), (0.46, 0.04, 0.4), collide=False)
                p.box("plank", (x - 0.23, y0 + 0.55 + j * 0.45, -4.35), (0.03, 0.4, 0.4), collide=False)
                p.box("reed", (x, y0 + 0.39 + j * 0.45, -4.35), (0.36, 0.05, 0.3), collide=False)
        p._collide_box((-4.2, y0 + 0.6, -4.35), (2.5, 1.2, 0.42), None)
    p.box("grain", (-3.5, y0 + 0.005, -1.9), (3.6, 0.01, 1.2), collide=False)    # straw litter
    p.room("hen_house", ix0, iz0, -1.7, iz1, y0, top - 0.05)
    # the yard: low compound walls, the gate, a trough and grit tray; the pigeon tower; the duck pond
    p.compound_wall(-6.0 + 0.125, -1.0, 6.0 - 0.125, 5.0 - 0.125, 1.6, t=0.25,
                    gates={"front": [Opening(-2.0, kind="gate", w=1.6, h=2.3)]}, skip=("back",))
    p.wall((2.0, -5.0 + 0.125), (6.0 - 0.125, -5.0 + 0.125), 1.6, t=0.25, y0=0.0, probe=False)
    p.wall((6.0 - 0.125, -1.0), (6.0 - 0.125, -5.0 + 0.25), 1.6, t=0.25, y0=0.0, probe=False)
    p.box("paving", (0.0, 0.02, 2.0), (11.5, 0.04, 5.75), collide=False)
    p.trough(-4.6, 3.6, 1.4, y=0.04)
    with p.fitting("duck pond"):
        p.lathe("trim", [(1.5, 0.0), (1.5, 0.28), (1.3, 0.28), (1.3, 0.0)], -1.6, 0.0, 1.8, n=16, smooth=False)
        p.cyl("rill", -1.6, 0.0, 1.8, 1.32, 0.2, n=16, collide=False)
        p.box("plank", (-0.2, 0.16, 2.6), (0.4, 0.03, 1.0), rot=rot_z(0.3), collide=False)
        p._collide_box((-1.6, 0.14, 1.8), (3.0, 0.28, 3.0), None)
    # the pigeon tower (kabutar-khana) in the yard's right half: a round tower, its door, nest holes, a domed top
    tx, tz, tr, th = 3.6, 1.1, 1.9, 5.2
    p.ring_wall(tx, tz, tr, th, t=0.4, n=20, y0=0.0,
                gaps=[(0.0, 1.2, Opening(0.0, kind="door", w=1.0, h=2.3, style="banded", approach=1.4, inside=1.3))])
    p.cyl("paving", tx, 0.0, tz, tr - 0.19, 0.05, n=20, collide=False)
    for ring in range(4):                                                # the pigeon holes round the top
        yy = th - 2.2 + ring * 0.45
        for k in range(16):
            a = (k + 0.5 * (ring % 2)) * TAU / 16
            p.box("soot", (tx + (tr + 0.205) * math.sin(a), yy, tz + (tr + 0.205) * math.cos(a)), (0.12, 0.16, 0.02),
                  ry=a, collide=False)
    p.lathe("trim", [(tr + 0.2, th), (tr + 0.32, th), (tr + 0.32, th + 0.16), (tr + 0.2, th + 0.16)], tx, 0.0, tz, n=20,
            smooth=False)
    p.lathe("wall_in", [(0.0, th - 0.02), (tr + 0.2, th - 0.02), (tr + 0.2, th), (0.0, th)], tx, 0.0, tz, n=20, smooth=False)
    p.roof_dome(tx, tz, tr + 0.05, th + 0.16, rise=1.2, role="wall", n=20, finial=False)
    for k in range(4):                                                   # the turret flight-holes on the crown
        a = k * PI / 2
        p.cyl("wall", tx + 0.6 * math.sin(a), th + 0.9, tz + 0.6 * math.cos(a), 0.18, 0.7, n=8, collide=False)
        p.cyl("trim", tx + 0.6 * math.sin(a), th + 1.6, tz + 0.6 * math.cos(a), 0.22, 0.06, n=8, collide=False)
    finial(p, tx, th + 1.36, tz, 0.8)
    for k in range(9):                                                   # nest ledges round the wall, clear of the door
        a = 0.95 + k * (TAU - 1.9) / 8
        with p.fitting("nest ledge"):
            for j in range(3):
                p.box("plank", (tx + (tr - 0.4) * math.sin(a), 0.9 + j * 0.6, tz + (tr - 0.4) * math.cos(a)),
                      (0.55, 0.04, 0.35), ry=a, collide=False)
            p._collide_box((tx + (tr - 0.4) * math.sin(a), 1.5, tz + (tr - 0.4) * math.cos(a)), (0.55, 1.3, 0.35), rot_y(a))
    p.room("pigeon_tower", tx - 1.2, tz - 1.2, tx + 1.2, tz + 1.2, 0.0, th - 0.05)
    p.room("yard", -5.75, -0.85, 5.75, 4.75, 0.0, 2.5, enclosed=False, fixtures=0)
    mast = roof_mast(p, -2.0, top + 0.25, -3.0, 1.6)
    flags(p, mast, (tx, th + 1.5, tz), n=12, sag=0.4)
    return p


# ======================================================================================================================
# s3.5 continental-scope additions: voth_paper_mill, vern_funerary_columbarium
# ======================================================================================================================
def voth_paper_mill() -> Piece:
    src = f"{RIDE} s3.5 voth (4): voth_paper_mill (s2.1B paper)"
    st = style("voth")
    p = Piece("voth_paper_mill", st, "workshop", src, name="Amate paper works (bark beating and drying court)",
              family="paper_mill", types=["workshop", "paper_mill", "industry"], wealth=0.5)
    xm(p, "paper", "bark", "lime", "fret", "clay")
    p.io = io_custom("voth", "industrial workers", f"{RIDE} s3.5 voth_paper_mill (s2.1B)",
                     ["fig_bark", "mulberry_bark", "lime", "wood_ash", "water", "firewood"], ["amate_paper"], "beating_table",
                     table_culture="iziz-vernacular", tradesVoth="industrial lot (VERN_TRADES voth column)",
                     process=["bark_store", "soak_pit", "lime_ash_ollas", "rinse_trough", "beating_tables",
                              "drying_boards", "sheet_store"])
    b = st.batter
    # the works house (front, z 0.5..6): bark store and boiling room | beating hall
    rect = (-7.0, 0.5, 7.0, 6.0)                                         # cx 0, cz 3.25
    sides = {"front": [Opening(-4.6, kind="door", w=1.3, style="banded"), Opening(0.8, kind="door", style="banded"),
                       W(-1.8), W(3.4), W(5.6)],
             "back": [Opening(-5.6, kind="door", style="banded", inside=1.6), W(-2.6), W(2.6), W(5.0)],
             "left": [W(0.0)], "right": [W(0.0)]}
    p.ground_slab(-7.15, 0.35, 7.15, 6.15)
    y0 = p.y0
    ix0, iz0, ix1, iz1 = walls(p, *rect, 3.4, sides)
    top = y0 + 3.4
    p.roof_flat(*rect, top, parapet=0.9)
    bband(p, rect, top - 0.95, 0.55, role="fret")                     # the stucco fret frieze
    bband(p, rect, top - 0.36, 0.22, role="band")                     # the jade-inlay band over it
    part_z(p, -0.4, iz0, iz1, 3.4, doors=[(4.4, dict(kind="door", approach=1.3, inside=1.3))])
    # bark store and boiling room (left): bark bundles, the soak pit, ollas on their hearth stones, the ash/lime bins
    with p.fitting("bark bundles"):
        for k in range(8):
            p.mb.add_cylinder("bark", 0.12, 0.12, 1.5, n_seg=8, center=(-6.3 + (k % 4) * 0.26, y0 + 0.12 + (k // 4) * 0.22, 4.2),
                              rot=rot_x(PI / 2))
        p._collide_box((-5.9, y0 + 0.25, 4.2), (1.1, 0.5, 1.5), None)
    with p.fitting("soak pit"):
        p.pit(-5.6, 1.7, 1.6, 1.4, 0.7, role="trim")
    for k, x in enumerate((-3.6, -2.0)):
        with p.fitting("olla on its hearth"):
            for a in (0.0, 2.1, 4.2):
                p.box("trim", (x + 0.42 * math.sin(a), y0 + 0.16, 1.6 + 0.42 * math.cos(a)), (0.22, 0.32, 0.22), ry=a)
            p.box("earth", (x, y0 + 0.02, 1.6), (0.7, 0.04, 0.7), collide=False)
            p.lathe("clay", [(0.0, 0.0), (0.3, 0.02), (0.5, 0.32), (0.44, 0.6), (0.3, 0.72), (0.34, 0.78), (0.28, 0.78),
                             (0.0, 0.62)], x, y0 + 0.3, 1.6, n=14)
            p.cyl("liquid", x, y0 + 0.98, 1.6, 0.27, 0.02, n=10, collide=False)
            p.fixture((x, y0 + 0.4, 2.2), kind="hearth", floor_y=y0, ceil_y=top, rng=5.0, amp=0.8)
    flue(p, -2.8, 0.95, y0 + 2.2, top + 1.6, role="wall")
    with p.fitting("smoke hood"):
        p.box("wall_in", (-2.8, (y0 + 2.25 + top) / 2, 1.3), (2.6, top - y0 - 2.25, 0.9), collide=False)
    with p.fitting("lime and ash bins"):
        for k, role in enumerate(("lime", "earth")):
            p.box("plank", (-3.6 + k * 0.95, y0 + 0.35, 5.0), (0.9, 0.7, 0.8))
            p.box(role, (-3.6 + k * 0.95, y0 + 0.705, 5.0), (0.8, 0.01, 0.7), collide=False)
    p.trough(-3.4, 3.2, 1.6)
    p.room("boiling_room", ix0, iz0, -0.5, iz1, y0, top - 0.05, fixtures=2)
    # beating hall (right): beating boards on trestles, flat stone beaters, the beaters' benches
    for k in range(3):
        with p.fitting("beating table"):
            bx, bz = 1.0 + k * 1.6, 2.6
            p.box("timber", (bx, y0 + 0.62, bz), (1.2, 0.08, 0.9))
            for s in (-1, 1):
                p.box("timber", (bx + s * 0.45, y0 + 0.29, bz), (0.08, 0.58, 0.8), collide=False)
            p.box("paper", (bx, y0 + 0.665, bz), (0.9, 0.01, 0.6), collide=False)
            for (dx, dz) in ((-0.3, 0.1), (0.25, -0.15)):
                p.box("trim", (bx + dx, y0 + 0.7, bz + dz), (0.16, 0.05, 0.09), chamfer=True, collide=False)
            p._collide_box((bx, y0 + 0.35, bz), (1.2, 0.7, 0.9), None)
        p.bench(1.0 + k * 1.6, 1.72, 1.1, 0.35, 0.4)
    p.shelves(6.35, 4.5, 2.2, 0.4, 1.8, ry=-PI / 2, goods="none", n=4)
    p.room("beating_hall", -0.3, iz0, ix1, iz1, y0, top - 0.05, fixtures=2)
    # the drying court behind (z -6..0.5): walls with a side gate, drying boards on trestles, the sheet store
    p.box("paving", (0.0, 0.03, -2.75), (13.6, 0.06, 6.4), collide=False)
    p.compound_wall(-6.85, -6.0, 6.85, 0.5, 2.6, t=0.3, gates={"left": [Opening(-0.35, kind="gate", w=2.0)]}, skip=("front",))
    for row in range(2):
        for k in range(3 - row):
            with p.fitting("drying boards"):
                bx, bz = -4.4 + k * 2.4, -1.6 - row * 3.0
                for s in (-1, 1):
                    p.box("timber", (bx + s * 0.8, 0.06 + 0.35, bz), (0.08, 0.7, 1.0), collide=False)
                for i in range(3):
                    p.box("plank", (bx, 0.06 + 0.76 + i * 0.01, bz - 0.3 + i * 0.3), (1.9, 0.03, 0.26), rot=rot_x(0.12),
                          collide=False)
                    p.box("paper", (bx, 0.06 + 0.79 + i * 0.01, bz - 0.3 + i * 0.3), (0.6, 0.005, 0.2), rot=rot_x(0.12),
                          collide=False)
                p._collide_box((bx, 0.45, bz), (1.9, 0.9, 1.0), None)
    srect = (3.0, -6.0, 6.85, -2.6)                                       # the sheet store (court corner), cz -4.3
    walls(p, *srect, 3.6, {"left": [Opening(0.0, kind="door", approach=1.8, inside=1.4)],
                           "front": [W(0.0, w=0.8, h=0.8, sill=1.4)]}, y0=0.0, t=0.35)
    p.roof_flat(*srect, 3.6, parapet=0.4)
    bband(p, srect, 2.85, 0.4, role="fret", sides=("front", "left"))
    p.shelves(5.0, -5.4, 2.6, 0.45, 2.0, goods="none", y=0.06)
    with p.fitting("sheet bundles"):
        for k in range(3):
            p.box("paper", (4.6 + (k % 2) * 0.7, 0.06 + 0.1 + (k // 2) * 0.2, -3.4), (0.6, 0.18, 0.45), chamfer=True)
    p.room("sheet_store", 3.35, -5.65, 6.5, -2.95, 0.0, 3.55)
    p.room("drying_court", -6.7, -5.85, 6.7, 0.5, 0.0, 3.0, enclosed=False, fixtures=0)
    _ = b
    return p


def vern_funerary_columbarium() -> Piece:
    src = f"{RIDE} s3.5 iziz-vernacular (6): vern_funerary_columbarium; kernel trade form funerary_court"
    st = style("iziz-vernacular")
    p = Piece("vern_funerary_columbarium", st, "funerary_court", src, name="Columbarium (cremation house and urn hall)",
              family="funerary_court", types=["funerary_court", "columbarium"], wealth=0.55)
    xm(p, "urn", "linen", "clay")
    p.io = trade_io("iziz-vernacular", "funerary_court", inputs=["linen", "lamp_oil", "firewood", "urns"],
                    outputs=["cremation", "interment"], station="cremation_furnace",
                    process=["fuel_door", "cremation_furnace", "ash_bench", "urn_niches", "offering_table", "nave"])
    # one long gabled hall (z -7.5..7.5), the urn nave in front, the cremation room behind a cross wall
    rect = (-5.0, -7.5, 5.0, 6.0)                                        # cx 0, cz -0.75
    h = 4.4
    sides = {"front": [Opening(0.0, kind="door", w=1.8, pair=True, style="banded")],
             "back": [Opening(2.6, kind="door", style="banded", inside=1.4)],                       # x -2.6, the fuel door
             "left": [W(1.95, sill=2.6, h=0.9), W(4.75, sill=2.6, h=0.9), W(-4.85, sill=1.2)],      # u = z + 0.75
             "right": [W(-1.95, sill=2.6, h=0.9), W(-4.75, sill=2.6, h=0.9), W(4.25, sill=1.2)]}    # u = -0.75 - z
    p.ground_slab(-5.15, -7.65, 5.15, 6.15)
    y0 = p.y0
    ix0, iz0, ix1, iz1 = walls(p, *rect, h, sides)
    top = y0 + h
    p.roof_gable(*rect, top, axis="z")
    p.band(*rect, top - 0.5, 0.3)
    part_x(p, -3.6, ix0, ix1, h, doors=[(-3.0, dict(kind="door", w=1.2, approach=1.4, inside=1.4))])
    tp = math.tan(math.radians(st.pitch_deg))                            # the cross wall closes the roof space too
    p.prism("wall_in", [(ix0 + 0.02, top), (ix1 - 0.02, top), (0.0, top + 5.0 * tp - 0.04)], (0.0, 0.0, -3.7),
            (1.0, 0.0, 0.0), (0.0, 1.0, 0.0), 0.2)
    # the porch on the front: two posts, a small gable on the main gable's face
    for x in (-1.9, 1.9):
        p.post(x, 7.6, 3.0, 0.24, y0=0.0)
        p.box("trim", (x, 0.12, 7.6), (0.42, 0.24, 0.42), collide=False)
    p.box("plinth", (0.0, y0 / 2, 6.8), (4.4, y0, 1.6))
    p.roof_gable(-2.3, 6.0, 2.3, 8.0, 3.0, axis="z", fill=(False, True), overhang=0.2)
    p.box("timber", (0.0, 2.92, 7.6), (4.2, 0.16, 0.2), collide=False)
    # the nave (z -3.5..5.6): niche walls of urns down both sides, the mourners' benches, the offering table
    for sgn in (-1, 1):
        x = ix0 + 0.22 if sgn < 0 else ix1 - 0.22
        for k, zc in enumerate((-1.6, 1.2, 4.0)):
            with p.fitting("urn niches"):
                ry = PI / 2 if sgn < 0 else -PI / 2
                p.shelves(x, zc, 2.6, 0.44, 2.5, ry=ry, goods="none", n=6, role="trim")
                for j in range(5):
                    for i in range(5):
                        zz = zc - 1.0 + i * 0.5
                        if (i + j + k) % 7 == 3:
                            continue
                        p.lathe("urn" if (i + j) % 3 else "clay", [(0.0, 0.0), (0.08, 0.0), (0.12, 0.12), (0.09, 0.24),
                                                                   (0.06, 0.26), (0.0, 0.27)],
                                x - sgn * 0.02, y0 + 0.13 + j * (2.35 / 5), zz, n=8)
    for zz in (1.6, 3.0):
        for sx in (-1.3, 1.3):
            p.bench(sx, zz, 1.8, 0.4, back=True, ry=PI)
    with p.fitting("offering table"):
        p.box("trim", (0.0, y0 + 0.45, -2.9), (1.8, 0.9, 0.7))
        p.box("linen", (0.0, y0 + 0.91, -2.9), (1.9, 0.02, 0.8), collide=False)
        for i in range(5):
            p.cyl("linen", -0.6 + i * 0.3, y0 + 0.92, -3.05, 0.03, 0.22, n=6, collide=False)
        p.lathe("urn", [(0.0, 0.0), (0.1, 0.0), (0.16, 0.16), (0.12, 0.32), (0.0, 0.34)], 0.0, y0 + 0.92, -2.8, n=10)
    p.room("urn_nave", ix0, -3.5, ix1, iz1, y0, top - 0.05, fixtures=2)
    # the cremation room (z -7.1..-3.7): the furnace with its stack through the roof, the ash bench, the fuel stack
    p.furnace(2.4, -6.1, w=2.2, d=1.8, h=2.0, ry=0.0, role="trim", flue=False)    # flue() below
    flue(p, 2.4, -6.1 - 0.36, y0 + 2.0, top + 2.4, s=0.7, role="trim")
    p.bier(2.4, -4.45, ry=PI / 2)
    p.table(-1.5, -4.5, 1.6, 0.7, 0.9)
    with p.fitting("ash urns"):
        for i in range(3):
            p.lathe("urn", [(0.0, 0.0), (0.09, 0.0), (0.13, 0.13), (0.1, 0.26), (0.0, 0.28)], -2.0 + i * 0.5, y0 + 0.9, -4.5, n=8)
    with p.fitting("fuel stack"):
        for k in range(9):
            p.mb.add_cylinder("timber", 0.08, 0.08, 1.2, n_seg=6, center=(-4.2 + (k % 3) * 0.17, y0 + 0.09 + (k // 3) * 0.16, -6.2),
                              rot=rot_x(PI / 2))
        p._collide_box((-4.03, y0 + 0.25, -6.2), (0.6, 0.5, 1.2), None)
    p.room("cremation_room", ix0, iz0, ix1, -3.7, y0, top - 0.05, fixtures=2)
    return p


# ======================================================================================================================
# s3.3 locus: locus_enclave_gate, ind_mine_head (the Yuni frame, culture "locus")
# ======================================================================================================================
def locus_style(**over):
    return dataclasses.replace(style("yuni", **over), culture="locus")


def toron(p: Piece, rect, side, ys, us, batter=None, base=0.0):
    """Toron: the timber stubs left proud of a Sahel banco wall (scaffold for the yearly re-render)."""
    b = p.style.batter if batter is None else batter
    (mx, mz), (dx, dz), (nx, nz) = side_line(rect, side)
    for y in ys:
        face = -b * (y - base)
        for u in us:
            x, z = mx + dx * u, mz + dz * u
            p.tube("timber", (x + nx * (face - 0.15), y, z + nz * (face - 0.15)), (x + nx * (face + 0.5), y - 0.03, z + nz * (face + 0.5)),
                   0.055, n=5)


def pinnacles(p: Piece, rect, y, spacing=1.4, pt=0.3, h=0.7):
    ox0, oz0, ox1, oz1 = rect
    for (a, b_) in (((ox0, oz1 - pt / 2), (ox1, oz1 - pt / 2)), ((ox0, oz0 + pt / 2), (ox1, oz0 + pt / 2)),
                    ((ox0 + pt / 2, oz0), (ox0 + pt / 2, oz1)), ((ox1 - pt / 2, oz0), (ox1 - pt / 2, oz1))):
        L = math.dist(a, b_)
        n = max(2, int(L / spacing) + 1)
        for i in range(n):
            f = i / (n - 1)
            x, z = a[0] + (b_[0] - a[0]) * f, a[1] + (b_[1] - a[1]) * f
            p.cyl("wall", x, y, z, 0.17, h, r_top=0.05, n=6, collide=False)


def locus_enclave_gate() -> Piece:
    src = f"{RIDE} s3.3 locus (5): locus_enclave_gate (walled compound gatehouse for licensed enclaves)"
    st = locus_style()
    p = Piece("locus_enclave_gate", st, "enclave_gate", src, name="Enclave gatehouse (licensed compound gate)",
              family="gatehouse", types=["enclave_gate", "gatehouse", "customs"], wealth=0.6, culture="locus")
    xm(p, "rust", "steel")
    p.io = io_custom("locus", "town guard", f"{RIDE} s3.3 locus_enclave_gate (licensed enclaves)",
                     ["licences", "entry_fees", "manifests"], ["passes", "tally_receipts", "fees"], "permit_counter",
                     process=["street_gate", "inspection_bay", "weigh_beam", "permit_counter", "enclave_gate"],
                     also="customs officers and clerks (abyss_toll_house) collect the enclave's entry fee here")
    b = st.batter
    y0 = p.ground_slab(-6.15, -4.65, 6.15, 4.65)
    # the gate tower (centre, x -2.2..2.2): the passage with a gate at each end
    r_g = (-2.2, -4.5, 2.2, 4.5)
    hg = 6.4
    walls(p, *r_g, hg, {"front": [Opening(0.0, kind="gate", w=2.6, h=3.4, pair=True, style="iron")],
                         "back": [Opening(0.0, kind="gate", w=2.6, h=3.4, pair=True, style="iron", inside=2.4)],
                         "left": [W(1.2, w=0.9, h=1.0, sill=0.9, grille=True, arch="flat")],
                         "right": [Opening(-0.6, kind="door", approach=1.4, inside=1.4, out=-1),
                                   W(1.6, w=1.0, h=0.7, sill=1.0, grille=True, arch="flat")]})
    tg = y0 + hg
    p.roof_flat(*r_g, tg, parapet=0.9)
    pinnacles(p, r_g, tg + 0.25 + 0.9 + 0.1, spacing=1.1)
    bband(p, r_g, tg - 0.8, 0.4)
    toron(p, r_g, "front", (y0 + 4.4, y0 + 5.6), (-1.6, -0.55, 0.55, 1.6))
    toron(p, r_g, "back", (y0 + 4.4, y0 + 5.6), (-1.6, -0.55, 0.55, 1.6))
    # the inspection bay: a weigh beam over the passage, the tally post, benches along the walls
    with p.fitting("weigh beam"):
        for s in (-1, 1):
            p.box("timber", (s * 1.6, y0 + 1.6, -0.4), (0.2, 3.2, 0.2))
        p.box("timber", (0.0, y0 + 3.3, -0.4), (3.6, 0.22, 0.24), collide=False)
        p.box("steel", (-0.4, y0 + 2.95, -0.4), (1.8, 0.06, 0.06), collide=False)
        p.tube("steel", (-1.1, y0 + 2.95, -0.4), (-1.1, y0 + 2.55, -0.4), 0.012, n=4)
        p.cyl("steel", -1.1, y0 + 2.52, -0.4, 0.28, 0.04, n=12, collide=False)
    p.bench(-1.55, 2.6, 2.0, 0.4, ry=PI / 2)
    p.room("gate_passage", -1.75, -4.05, 1.75, 4.05, y0, tg - 0.05, fixtures=2)
    # the permit and tally office (right): a grilled counter to the passage window, desks, pigeonholes of licences
    r_o = (2.2, -3.8, 6.0, 3.8)                                          # cx 4.1, cz 0
    ho = 4.0
    walls(p, *r_o, ho, {"front": [Opening(0.4, kind="door", style="banded"), W(-1.1, w=0.7, h=0.8, sill=1.3)],
                         "right": [W(1.6, w=0.7, h=0.8, sill=1.3), W(-1.6, w=0.7, h=0.8, sill=1.3)],
                         "back": [W(0.0, w=0.7, h=0.8, sill=1.3)]}, skip=("left",))
    to = y0 + ho
    p.roof_flat(*r_o, to, parapet=0.7, parapet_sides=("front", "back", "right"))
    pinnacles(p, (r_o[0] + 0.3, r_o[1], r_o[2], r_o[3]), to + 0.25 + 0.7 + 0.1, spacing=1.3)
    bband(p, r_o, to - 0.7, 0.36, sides=("front", "back", "right"))
    toron(p, r_o, "right", (y0 + 3.0,), (-2.6, -1.3, 0.0, 1.3, 2.6))
    p.counter(2.45 + 0.35, -1.6, 2.2, 0.6, 1.05, ry=PI / 2, grille=True)
    p.desk(4.6, -2.6, 1.3, 0.65, ry=0.0)
    p.desk(4.6, 0.2, 1.3, 0.65, ry=0.0)
    p.pigeonholes(5.35, -1.2, 1.4, 1.2, ry=-PI / 2)
    p.strongbox(5.3, 2.8, ry=-PI / 2)
    p.room("permit_office", 2.6, -3.4, 5.6, 3.4, y0, to - 0.05, fixtures=2)
    # the guard room (left): bunks, the arms rack, a hearth
    r_w = (-6.0, -3.8, -2.2, 3.8)                                        # cx -4.1
    walls(p, *r_w, ho, {"front": [W(0.0, w=0.7, h=0.8, sill=1.3, grille=True)],
                         "left": [W(1.6, w=0.7, h=0.8, sill=1.3), W(-1.6, w=0.7, h=0.8, sill=1.3)],
                         "back": [Opening(-1.0, kind="door", style="banded", inside=1.4)]}, skip=("right",))
    p.roof_flat(*r_w, to, parapet=0.7, parapet_sides=("front", "back", "left"))
    pinnacles(p, (r_w[0], r_w[1], r_w[2] - 0.3, r_w[3]), to + 0.25 + 0.7 + 0.1, spacing=1.3)
    bband(p, r_w, to - 0.7, 0.36, sides=("front", "back", "left"))
    toron(p, r_w, "left", (y0 + 3.0,), (-2.6, -1.3, 0.0, 1.3, 2.6))
    p.bunk(-5.2, 2.3, ry=PI / 2)
    p.bunk(-5.2, 0.4, ry=PI / 2)
    p.rack(-2.75, 1.8, 1.6, 1.9, ry=PI / 2)
    p.hearth(-5.3, -2.6, 1.0, 0.7, ry=PI / 2, hood=False)
    p.table(-3.8, -1.4, 1.2, 0.7)
    p.room("guard_room", -5.6, -3.4, -2.6, 3.4, y0, to - 0.05, fixtures=1)
    # the enclave wall either side (to x +-9), with a parapet walk's merlons
    for s in (-1, 1):
        a, b_ = (s * 6.0, 0.0), (s * 9.5, 0.0)
        p.wall(a if s > 0 else b_, b_ if s > 0 else a, 4.2, t=0.6, y0=0.0, probe=False)
        x0_, x1_ = sorted((s * 6.0, s * 9.5))
        for k in range(3):
            xx = x0_ + 0.5 + k * 1.25
            p.cyl("wall", xx, 4.2, 0.0, 0.2, 0.6, r_top=0.06, n=6, collide=False)
    # the Locus licence plaque post outside the street gate (no text): a rusted iron board on a post
    p.post(-3.0, 5.6, 2.2, 0.14, y0=0.0)
    p.box("rust", (-3.0, 1.9, 5.66), (0.7, 0.5, 0.04), collide=False)
    _ = b
    return p


def ind_mine_head() -> Piece:
    st = locus_style(cornice=False, ornament="")
    src = f"{RIDE} s3.3 locus (5): ind_mine_head; kernel template trade_mine_head; LO_TRADES miners gap ('a mine head for ore')"
    p = K.trade_mine_head("ind_mine_head", "locus", w=14.0, d=12.0, style=st, name="Ore mine head (headframe, winding house)",
                          source=src)
    xm(p, "rust", "steel", "ore", "spoil")
    p.io["process"] = ["lamp_room", "shaft_collar", "headframe", "picking_table", "ore_bin", "cart_rails", "winding_house"]
    w, d = 14.0, 12.0
    b = st.batter
    # the winding house's dress (template shell: 6 x 5 at cx w/2-3.4, cz -d/2+2.9): band, toron, pinnacles
    wr = (w / 2 - 6.4, -d / 2 + 0.4, w / 2 - 0.4, -d / 2 + 5.4)
    top_w = max(r["box"][4] for r in p.rooms if r["name"] == "winding_house") + 0.05
    bband(p, wr, top_w - 0.75, 0.36, batter=b)
    toron(p, wr, "front", (p.y0 + 2.2,), (-2.2, -1.1, 1.1, 2.2), batter=b)
    pinnacles(p, wr, top_w + 0.25 + st.parapet_h + 0.1, spacing=1.2)
    # the lamp room and tally hut (back left, the miners pass it to the shaft): lamps on pegs, the tally desk, the check
    # board of brass tallies
    hr = (-6.6, -5.6, -1.6, -1.6)                                       # cx -4.1, cz -3.6
    (lx0, lz0, lx1, lz1) = walls(p, *hr, 2.9, {"front": [Opening(0.5, kind="door", style="banded", approach=1.6, inside=1.3)],
                                               "left": [W(0.0, w=0.7, h=0.8, sill=1.3)],
                                               "back": [W(1.2, w=0.7, h=0.8, sill=1.3)]}, t=0.4)
    lt = p.y0 + 2.9
    p.roof_flat(*hr, lt, parapet=0.5)
    pinnacles(p, hr, lt + 0.25 + 0.5 + 0.1, spacing=1.25)
    bband(p, hr, lt - 0.7, 0.3, batter=b)
    toron(p, hr, "left", (p.y0 + 2.2,), (-1.2, 0.0, 1.2), batter=b)
    p.desk(-5.85, -3.0, 1.2, 0.6, ry=PI / 2)
    p.pigeonholes(-3.0, -5.0, 1.4, 1.0)
    with p.fitting("lamp pegs"):
        p.box("plank", (-5.0, p.y0 + 1.6, -5.08), (2.0, 0.08, 0.1), collide=False)
        for i in range(5):
            p.cyl("bronze", -5.8 + i * 0.4, p.y0 + 1.25, -5.0, 0.06, 0.22, r_top=0.03, n=6, collide=False)
            p.tube("metal", (-5.8 + i * 0.4, p.y0 + 1.47, -5.0), (-5.8 + i * 0.4, p.y0 + 1.6, -5.06), 0.006, n=4)
        p._collide_box((-5.0, p.y0 + 1.45, -5.0), (2.0, 0.4, 0.2), None)
    p.bench(-2.15, -2.9, 1.6, 0.4, ry=-PI / 2)
    p.room("lamp_room", lx0, lz0, lx1, lz1, p.y0, lt - 0.05)
    # rails from the shaft collar to the picking table and the ore bin, two carts, the picking table, ore heaps
    hx, hz = -w / 4, d / 4 - 1.0
    for s in (-1, 1):
        p.box("steel", ((hx + 1.4 + w / 4 + 0.2) / 2, 0.16, hz + s * 0.3), (w / 4 + 0.2 - hx - 1.4, 0.05, 0.05), collide=False)
    for k in range(9):
        xx = hx + 1.6 + k * ((w / 4 + 0.2 - hx - 1.6) / 8)
        p.box("timber", (xx, 0.12, hz), (0.16, 0.06, 0.9), collide=False)
    for cx_ in (hx + 2.4, 1.6):
        with p.fitting("ore cart"):
            p.box("rust", (cx_, 0.62, hz), (0.9, 0.5, 0.62), chamfer=True)
            p.box("ore", (cx_, 0.88, hz), (0.8, 0.06, 0.52), collide=False)
            for sx in (-0.3, 0.3):
                for sz in (-0.3, 0.3):
                    p.mb.add_cylinder("steel", 0.13, 0.13, 0.05, n_seg=10, center=(cx_ + sx, 0.31, hz + sz), rot=rot_x(PI / 2))
    with p.fitting("picking table"):
        p.table(0.0, hz + 1.6, 2.6, 1.0, 0.9, y=0.1)
        for i in range(6):
            p.box("ore", (-1.0 + i * 0.4, 1.02, hz + 1.6 + 0.15 * (i % 2)), (0.2, 0.14, 0.18), ry=0.4 * i, chamfer=True,
                  collide=False)
    with p.fitting("waste heap"):
        for i, (dx, dz, s) in enumerate(((0.0, 0.0, 1.0), (0.6, 0.3, 0.7), (-0.5, 0.4, 0.6))):
            p.box("spoil", (-5.2 + dx, 0.1 + 0.25 * s, 4.6 + dz), (1.4 * s, 0.5 * s, 1.0 * s), ry=0.5 * i)
    p.room("pithead_yard", -w / 2 + 0.2, -d / 2 + 0.2, w / 2 - 0.2, d / 2 - 0.2, 0.1, 3.0, enclosed=False, fixtures=0)
    return p


# ======================================================================================================================
def build() -> list:
    return [xa_paper_mill(), xa_madrasa(), xa_hospital(), xa_bakery(), xa_butcher(), xa_brewhouse(), xa_tannery(),
            xa_funerary_court(), xa_coop(), voth_paper_mill(), vern_funerary_columbarium(), locus_enclave_gate(),
            ind_mine_head()]


SKIPPED = {
    "xa_lacquer_works": "exists: godot/data/kits/xanadu.glb.json xa_lacquer_works (XA_TRADES smiths and craftsmen)",
    "et_lacquer_works": "exists: godot/data/kits/eternian.glb.json et_lacquer_works (ET_TRADES industrial workers)",
}


def check(pieces, meta_path: Path) -> None:
    import json
    doc = json.loads(meta_path.read_text(encoding="utf-8"))
    for p in pieces:
        pm = doc["prototypes"][f"{p.key}#0"]
        doors = [x for x in pm["lighting"]["portals"] if x["kind"] == "door"]
        assert doors, f"{p.key}: no door"
        for d_ in doors:
            if d_.get("archway"):
                continue
            assert d_["h"] >= 2.2 - 1e-3, f"{p.key}: door {d_['id']} only {d_['h']} m"
            assert d_["w"] >= 0.9, f"{p.key}: door {d_['id']} only {d_['w']} m wide"
        assert pm["tris"] <= 40000, f"{p.key}: {pm['tris']} tris"
        assert abs(pm["lighting"]["bounds"][1]) < 0.005
        assert "io" in pm and pm["io"].get("inputs"), f"{p.key}: no io"
        assert not pm.get("laneDropped"), f"{p.key}: fittings dropped from door lanes {pm.get('laneDropped')}"
        names = sorted(r["name"] for r in pm["rooms"])
        print(f"  ok {p.key} ({p.culture}): {pm['w']}x{pm['d']}x{pm['h']} m, {pm['tris']} tris, {len(doors)} doors, rooms {names}")


def plan(pieces, out_dir: str) -> None:
    """Top-down plans (colliders grey, rooms blue, door lanes red) for checking a layout before baking."""
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    import numpy as np
    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    for p in pieces:
        c = p.compile()
        fig, ax = plt.subplots(figsize=(8, 8))
        for col in p.colliders:
            R = K._quat_to_mat(col[6:10])
            hx, hz = col[3] / 2, col[5] / 2
            pts = [R @ np.array([sx * hx, 0, sz * hz]) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))]
            ax.plot([col[0] + q[0] for q in pts], [col[2] + q[2] for q in pts], color=(0.4, 0.4, 0.4) if col[1] > 0.5 else
                    (0.75, 0.75, 0.75), lw=0.6)
        for r in p.rooms:
            bx = r["box"]
            ax.plot([bx[0], bx[3], bx[3], bx[0], bx[0]], [bx[2], bx[2], bx[5], bx[5], bx[2]],
                    color="b" if r["enclosed"] else "c", lw=0.8, ls="--")
            ax.text((bx[0] + bx[3]) / 2, (bx[2] + bx[5]) / 2, r["name"], fontsize=6, ha="center", color="b")
        for d in p.portals:
            if d.get("kind") == "door":
                f, t = d["walkFrom"], d["walkTo"]
                ax.plot([f[0], t[0]], [f[2], t[2]], color="r", lw=2)
                ax.plot([f[0]], [f[2]], "ro", ms=3)
        ax.set_aspect("equal")
        ax.invert_yaxis()
        ax.set_title(f"{p.key}  moved {c['meta'].get('laneMoved', [])}", fontsize=7)
        fig.savefig(out / f"{p.key}_plan.png", dpi=90)
        plt.close(fig)
        print(f"  plan {out / (p.key + '_plan.png')}")


if __name__ == "__main__":
    bad = [f"{r}: {v[0]}" for r, v in list(EXTRA.items()) + list(EXTRA_CUL.items()) if not K.lib_ok(v[0])]
    assert not bad, f"library folders the baker cannot use: {bad}"
    ps = build()
    only = [a.split("=", 1)[1] for a in sys.argv if a.startswith("--only=")]
    if only:
        ps = [p for p in ps if p.key in only[0].split(",")]
    plan_dir = [a.split("=", 1)[1] for a in sys.argv if a.startswith("--plan=")]
    if plan_dir:
        plan(ps, plan_dir[0])
        sys.exit(0)
    if "--dry" in sys.argv:
        for p in ps:
            c = p.compile()
            m = c["meta"]
            print(f"  {p.key}: {m['w']}x{m['d']}x{m['h']} m, {sum(len(x['idx']) // 3 for x in c['prims'])} tris, "
                  f"{len([q for q in p.portals if q['kind'] == 'door'])} doors, {len(p.rooms)} rooms, "
                  f"{len(c['prims'])} mats, moved {m.get('laneMoved', [])} dropped {m.get('laneDropped', [])}")
        sys.exit(0)
    glb, meta = K.write_pack(PACK, ps, title="Trades: Xanadu closures, s3.5 additions and Locus", culture="mixed")
    check(ps, meta)
    print(f"{PACK} OK")
