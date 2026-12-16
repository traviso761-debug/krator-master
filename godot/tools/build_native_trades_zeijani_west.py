#!/usr/bin/env python3
"""
godot/tools/build_native_trades_zeijani_west.py -- the `trades-zeijani-west` native building pack: the everyday trade
buildings the Zeijani (Dhelv), Pylon, Talia and Dilihan kits lack (Godot-native, 1K PBR, enterable, placeable through
KratorMultikitCity like any kit piece; not placed in towns yet).

Source: KIT-RIDE-ALONG-BUILDINGS.md Wave 2 no. 2 (zeijani, ZT_TRADES: 11 pieces) and Wave 2 no. 3 (pylon: folio vault,
clockwork bench, nonferrous foundry; talia: powder mill, hydro-sawmill; dilihan: salt-pan works, skarn foundry, optical
relay). The gaols, chapterhouses and the Talian transfer serai are in other packs (civic-law, civic-orders,
industry-transport). Every Zeijani and Dilihan piece carries `io` from its culture's *_TRADES row (ZT_TRADES,
DL_TRADES); Pylon and Talia have no *_TRADES table (trd=0 in the plan's health matrix), so their io comes from the
ruling text (settlements/ALL-BUILDS-REBUILD-PLAN.md "Workshop I/O" rows, Rulings #100/#113, #29/#81/#55/#110).

Zeijani (Dhelv's constructed tuff style: hewn tuff ashlar on a basalt plinth, polished white tuff jambs and stepped
lintels, a glazed frieze, flat roof terraces behind parapets crowned with stepped white merlons, plastered drum-domes
with copper finials, alecap-purple felt awnings on log poles):
  zj_bakery         bakehouse (flour store, kneading trough, proving shelves, two ovens, bread shelves, counter) and
                    an oven yard with the great communal oven and the wood stack
  zj_butcher        shop (counter, blocks, hooks) and cold room (dressing, salting trough, brine vats, carcass rail),
                    slaughter yard with a holding pen, the hoist gallows and the blood channel
  zj_tannery        beam house (fleshing beams, bark mill, bark and leather store) over a walled pit yard (lime pits,
                    tan pits, drying racks) in process order
  zj_school         clay-tablet scribe school: schoolroom (master's dais and lectern, tablet benches, tablet archive)
                    under a drum-dome, tablet workshop (clay trough, moulding bench, drying shelves), clay yard (pit,
                    racks, tablet kiln)
  zj_customs_house  inspection hall (great beam balance, inspection tables) under a dome, tally office with its own
                    street door (grilled duty counter, pigeonholes, strongbox), bonded store (locked); release gate
  zj_healers        house of healing: dispensary (counter, drying trays, mortar table, jar shelves), fungus cellar
                    (dark alecap beds), domed ward (six beds, lustral basin, brazier)
  zj_mine           mine: adit cut in the tuff face with its timber sets, rails and an ore cart, cobbing shed and ore
                    bin, shaft headframe, winding house (windlass drum, lamp shelves, tally desk)
  zj_mill           round domed beetle-mill (no river in the tubes): millstones on a round hurst turned by a sweep the
                    staghorn beetle draws, hopper, bolting chest, meal bin; grain store
  zj_beetle_pen     staghorn-beetle stable: three stalls with mangers and bedding, a grub-nursery stall of rotting
                    logs, the aisle, tack room (chitin saddles on stands, harness rack), exercise pen
  zj_dairy_coop     dairy (churn room, cheese room with press and racks) with the milking byre and a duck-and-hen
                    yard (pond, coops)
  zj_orchard        orchard terrace (walled, fig and pomegranate trees, irrigation channel, cistern jar) and the
                    packing shed (sorting table, press, racks), its roof a fruit-drying terrace
Pylon (neo-Ancient concrete, orange slab canopies and bands, segmental barrel vaults, tombstone openings, hex grilles):
  pyl_folio_vault   Blueprint Folio Vault (Rulings #100/#113, the #2 blueprint heist target): registry hall (grilled
                    wicket counters, registry desk, pigeonholes, guard bench) and the vault behind a locked strong
                    door (plan chests, folio racks, the copy table, strongboxes)
  pyl_clockwork_bench  clockwork-and-optics bench: ground floor in process order (brass stock, wheel-cutting engine,
                    treadle lathe, assembly benches, clock shelves, counter), optics room above (grinding laps,
                    collimation tube, lens racks)
  pyl_nonferrous_foundry  nonferrous foundry (tin outpost and Iziz clay): crucible furnace with flue to the stacks,
                    overhead travelling crane, moulding-sand beds and flasks, fettling bench, castings rack, tally
                    office; scrap and ingot yard
Talia (whitewash and orange bands, round-arched openings, clay-tile roofs, barrel vaults):
  tal_powder_mill   nitre works and gunpowder mill: nitre beds and leaching vats, refinery (boiling coppers,
                    crystallising troughs), corning and drying room, incorporating mill (edge runners, mule sweep)
                    behind a blast wall, vaulted magazine (locked); walled compound
  tal_hydro_sawmill hydro-sawmill on a race: log deck -> log carriage on rails -> sash saw driven by crank from the
                    waterwheel -> plank stacks -> plank yard; saw-filing bench
Dilihan (orange banded brick, marble quoins and stringcourses, basalt monsoon plinths, terracotta roofs with raised
monitor (jack) roofs, jali breeze-screens):
  dil_salt_pan_works  Cut Salt Lake potash/halite works (Ruling #55) with its penal camp (Ruling #110): brine sump
                    and lift, concentrating and crystallising pans with raked salt, boiling house (pans over
                    furnaces, monitor roof), salt store and Amber-Seal tally office, convict barrack, watch platform
  dil_skarn_foundry skarn bronze foundry: ore yard (skarn heaps, roasting bed), shaft furnace with its stack,
                    crucible furnace, casting floor (bell-mould pit, sand beds), fettling bench, bronze store
  dil_optical_relay Cut signal-lantern optical relay tower (Ruling #81): store, code room, watch room, lantern room
                    (signal lantern with shutters, telescope, heliograph mirrors) with its gallery; keeper's lodge

Run:  python godot/tools/build_native_trades_zeijani_west.py          (writes the pack + merges the manifest entry)
      python godot/tools/build_native_trades_zeijani_west.py --dry    (compile only: sizes, tris, doors, lane moves)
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
ZJ, PY, TA, DL = "zeijani", "pylon", "talia", "dilihan"
KRA = "KIT-RIDE-ALONG-BUILDINGS.md"
PLAN = "settlements/ALL-BUILDS-REBUILD-PLAN.md"
SRC = {ZJ: f"{KRA} Wave 2 no. 2 (zeijani, ZT_TRADES)",
       PY: f"{KRA} Wave 2 no. 3 (pylon); {PLAN} Pylon 'Workshop I/O'",
       TA: f"{KRA} Wave 2 no. 3 (talia); {PLAN} Talia 'Workshop I/O'",
       DL: f"{KRA} Wave 2 no. 3 (dilihan); {PLAN} Dilihan 'Workshop I/O'"}

# styles: flat-faced walls (battered faces drop arched heads and tilt the lintels away from their dress), storeys
# tall enough for each culture's lintel/frieze dress over a door
STY = {
    ZJ: dict(batter=0.0, storey_h=3.6, ornament=""),
    PY: dict(batter=0.0),
    TA: dict(batter=0.0, roof="hip", storey_h=4.2),
    DL: dict(batter=0.0, pitch_deg=30.0, overhang=0.5, storey_h=4.0),
}

# extra material roles (one texture set per culture, shared by all its pieces): (lib, tint, keep, tile, metal, res)
EXTRA = {
    ZJ: {"roof": ("stone.tuff.hewn", (0.70, 0.64, 0.54), 0.7, 2.4, 0.0, 1024),     # flat roof slabs (not thatch)
         "pol": ("stone.tuff.polished", (0.97, 0.95, 0.90), 0.7, 2.0, 0.0, 512),   # white jambs, lintels, merlons
         "dome": ("plaster", (0.90, 0.86, 0.78), 0.5, 2.0, 0.0, 512),               # plastered domes
         "paint": ("plaster", (0.25, 0.56, 0.53), 0.35, 1.6, 0.0, 512),             # turquoise painted bands
         "felt": ("cloth.felt", (0.40, 0.24, 0.46), 0.6, 1.5, 0.0, 512),            # alecap-purple awnings
         "chitin": ("organic.chitin", (0.30, 0.22, 0.16), 0.7, 1.0, 0.0, 512),      # beetle saddles, elytra
         "straw": ("straw.bedding", (0.80, 0.70, 0.48), 0.7, 1.2, 0.0, 512),
         "leaf": ("leaf.forest_leaves_04", (0.42, 0.56, 0.28), 0.7, 1.2, 0.0, 512),
         "cap": ("organic.cap.violet", (0.55, 0.36, 0.62), 0.7, 0.6, 0.0, 512),     # alecap fungus
         "log": ("bark.bark_brown_01", (0.55, 0.45, 0.36), 0.7, 1.2, 0.0, 512)},
    PY: {"gun": ("metal.steel.brushed", (0.36, 0.38, 0.40), 0.6, 1.0, 0.7, 512),
         "rust": ("metal.rust.plate", (0.62, 0.40, 0.28), 0.7, 1.6, 0.3, 512),
         "corr": ("metal.corrugated", (0.62, 0.62, 0.60), 0.6, 1.2, 0.5, 512),
         "brass": ("metal.bronze.clockwork", (0.86, 0.68, 0.36), 0.7, 0.6, 0.85, 512),
         "copper": ("metal.copper.weathered.streaked", (0.78, 0.48, 0.32), 0.7, 1.0, 0.8, 512),
         "panelw": ("metal.ancient.white", (0.92, 0.92, 0.90), 0.7, 2.0, 0.2, 512),
         "sand": ("ground.park_sand", (0.42, 0.34, 0.26), 0.6, 1.6, 0.0, 512)},
    TA: {"wall": ("plaster.white_stucco_02", (0.96, 0.95, 0.92), 0.5, 2.0, 0.0, 1024),   # whitewash (middle works)
         "nitre": ("ground.efflorescence", (0.88, 0.86, 0.80), 0.7, 1.6, 0.0, 512),
         "copper": ("metal.copper.weathered.streaked", (0.78, 0.48, 0.32), 0.7, 1.0, 0.8, 512),
         "log": ("bark.bark_brown_01", (0.55, 0.45, 0.36), 0.7, 1.2, 0.0, 512),
         "sawn": ("wood.timber", (0.78, 0.62, 0.44), 0.6, 1.6, 0.0, 512)},
    DL: {"plinth": ("stone.flag.basalt", (0.46, 0.46, 0.48), 0.75, 2.0, 0.0, 1024),     # basalt monsoon plinths
         "salt": ("rock.halite.cut", (0.95, 0.93, 0.92), 0.7, 1.2, 0.0, 512),
         "brine": ("ground.salt", (0.86, 0.82, 0.80), 0.7, 2.0, 0.0, 512),
         "skarn": ("rock.skarn.banded", (0.70, 0.62, 0.55), 0.75, 1.6, 0.0, 512),
         "louvre": ("wood.painted", (0.18, 0.58, 0.61), 0.45, 1.2, 0.0, 512),
         "speculum": ("metal.steel.brushed", (0.85, 0.86, 0.88), 0.7, 0.8, 0.95, 512)},
}


def add_mats(p: Piece) -> None:
    for role, (lib, tint, keep, tile, met, res) in EXTRA[p.culture].items():
        assert K.lib_ok(lib), lib
        rb = -0.3 if role == "speculum" else 0.0
        p.add_mat(role, K._spec_from(p.culture, role, K._m(lib, tint, keep, tile, rb=rb, met=met, res=res)))


TABLE = {ZJ: "kits/zeijani/src/55-zj-trades.js", DL: "kits/dilihan/src/73d-dil-trades.js"}


def io(culture: str, trade: str, inputs, outputs, station, ruling=None, also=None, **extra) -> dict:
    """io for a workshop: the culture's *_TRADES row for the census trade (ZT_TRADES / DL_TRADES), or for Pylon and
    Talia (no table) the ruling text; `also` = a second census row the piece also carries."""
    d = {"ruling": ruling or "tools/trades_census.json (44-trade Voth census)", "trade": trade,
         "inputs": list(inputs), "outputs": list(outputs), "station": station}
    if culture in TABLE:
        row = K.trades_row(culture, trade)
        assert row, (culture, trade)
        d["tradesTable"], d["tradesKeys"] = row["table"], row["keys"]
        for k, f in (("note", "tradesNote"), ("gap", "tradesGap"), ("na", "tradesNa")):
            if row.get(k):
                d[f] = row[k]
        if also:
            r2 = K.trades_row(culture, also)
            assert r2, (culture, also)
            d["tradesAlso"] = {"trade": also, "keys": r2["keys"], "note": r2["note"], "gap": r2.get("gap")}
    else:
        d["tradesTable"] = None
        d["tradesNote"] = f"{culture} has no *_TRADES table (KIT-RIDE-ALONG-BUILDINGS.md s2: trd=0); io from the ruling"
    d.update(extra)
    return d


def new(key: str, culture: str, name: str, venue: str = "workshop", family=None, types=None, note: str = "",
        wealth: float = 0.5) -> Piece:
    st = style(culture, **STY[culture])
    p = Piece(key, st, venue, f"{SRC[culture]}: {key}{(' -- ' + note) if note else ''}", name=name,
              family=family or venue, types=types or [venue], wealth=wealth)
    add_mats(p)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# helpers (builder-local; the kernel is not edited)
# ----------------------------------------------------------------------------------------------------------------------
def walls(p: Piece, ox0, oz0, ox1, oz1, h, sides=None, skip=(), y0=None, t=None, probe=True, role="wall"):
    """rect_walls from the OUTER rectangle (flat faces); returns the inner rectangle."""
    t = p.style.wall_t if t is None else t
    p.rect_walls(ox0 + t / 2, oz0 + t / 2, ox1 - t / 2, oz1 - t / 2, h, t=t, sides=sides or {}, skip=skip, y0=y0,
                 probe=probe, batter=0.0, role=role)
    return ox0 + t, oz0 + t, ox1 - t, oz1 - t


def part_x(p: Piece, z, xa, xb, h, doors=(), t=0.2, y0=None, role="wall_in"):
    """A partition along x at z (xa < xb); doors (x, Opening kwargs); its n is +z (the +z side is `out`)."""
    mid = (xa + xb) / 2
    p.wall((xa, z), (xb, z), h, t=t, y0=y0, openings=[Opening(x - mid, **kw) for x, kw in doors], role=role,
           probe=False, batter=0.0)


def part_z(p: Piece, x, za, zb, h, doors=(), t=0.2, y0=None, role="wall_in"):
    """A partition along z at x (za < zb); doors (z, Opening kwargs); its n is -x (the -x side is `out`)."""
    mid = (za + zb) / 2
    p.wall((x, za), (x, zb), h, t=t, y0=y0, openings=[Opening(z - mid, **kw) for z, kw in doors], role=role,
           probe=False, batter=0.0)


def lean_to(p: Piece, x0, z0, x1, z1, y_lo, y_hi, high="back", role="roof", post_role="timber", t=0.12, oh=0.3,
            posts=((0, 0), (1, 0), (0, 1), (1, 1)), y_base=0.0):
    """An open lean-to roof slab on posts over x0..x1, z0..z1 (high edge on `high`)."""
    along_z = high in ("back", "front")
    span = (z1 - z0) if along_z else (x1 - x0)
    a = math.atan2(y_hi - y_lo, span)
    L = span / math.cos(a) + 2 * oh
    c = ((x0 + x1) / 2, (y_lo + y_hi) / 2 + t / 2 / math.cos(a), (z0 + z1) / 2)
    if high == "back":
        p.box(role, c, (x1 - x0 + 2 * oh, t, L), rot=K.rot_x(a))
    elif high == "front":
        p.box(role, c, (x1 - x0 + 2 * oh, t, L), rot=K.rot_x(-a))
    elif high == "left":
        p.box(role, c, (L, t, z1 - z0 + 2 * oh), rot=K.rot_z(-a))
    else:
        p.box(role, c, (L, t, z1 - z0 + 2 * oh), rot=K.rot_z(a))

    def under(x, z):
        f = {"back": (z1 - z) / span, "front": (z - z0) / span, "left": (x1 - x) / span, "right": (x - x0) / span}[high]
        return y_lo + (y_hi - y_lo) * f
    for (i, j) in posts:
        x = x0 + 0.12 if i == 0 else x1 - 0.12
        z = z0 + 0.12 if j == 0 else z1 - 0.12
        hh = under(x, z) - 0.02 - y_base
        p.box(post_role, (x, y_base + hh / 2, z), (0.18, hh, 0.18))


def local(x, z, ry):
    R = K.rot_y(ry)

    def at(lx, ly, lz):
        q = R @ np.array([lx, ly, lz])
        return (x + q[0], ly, z + q[2])
    return at


def seg_vault(p: Piece, x0, z0, x1, z1, y, rise, axis="z", t=0.3, role="roof", inner="wall_in", fill="wall",
              end_t=None, n=16):
    """A segmental barrel vault over the walls' OUTER rectangle (springing at y on the long walls' outer edges),
    `axis` along z (span x) or x (span z), with tympana closing both ends. Returns the crown height."""
    et = p.style.wall_t if end_t is None else end_t
    if axis == "z":
        span, a0, a1, c = (x1 - x0), z0, z1, (x0 + x1) / 2
    else:
        span, a0, a1, c = (z1 - z0), x0, x1, (z0 + z1) / 2
    a = span / 2
    R = (a * a + rise * rise) / (2 * rise)
    phi = math.asin(a / R)
    yc = y + rise - R
    ro, ri = R, R - t
    if axis == "z":
        th0, th1, off, ax = PI / 2 - phi, PI / 2 + phi, (c, yc, 0.0), "z"
    else:
        th0, th1, off, ax = -phi, phi, (0.0, yc, c), "x"
    p.mb.add_lathe(role, [(ro, a0), (ro, a1), (ri, a1), (ri, a0), (ro, a0)], n_seg=n, axis=ax, smooth_radial=True,
                   theta0=th0, theta1=th1, offset=off)
    _ = inner

    def pt(r, th, av):
        if axis == "z":
            return (c + r * math.cos(th), yc + r * math.sin(th), av)
        return (av, yc + r * math.cos(th), c + r * math.sin(th))
    for th in (th0, th1):
        p.quad(role, [pt(ri, th, a0), pt(ro, th, a0), pt(ro, th, a1), pt(ri, th, a1)])
    # tympana at both ends (inside the vault, end-wall thick)
    u0 = math.sqrt(max(0.0, ri * ri - (y - yc) ** 2))
    k = 12
    poly = [(-u0 + 0.005, 0.0)]
    for i in range(1, k):
        u = -u0 + 2 * u0 * i / k
        poly.append((u, yc + math.sqrt(max(0.0, ri * ri - u * u)) - y - 0.005))
    poly.append((u0 - 0.005, 0.0))
    for end in (a0 + et / 2, a1 - et / 2):
        if axis == "z":
            p.prism(fill, poly, (c, y, end - et / 2), (1, 0, 0), (0, 1, 0), et, collide=True)
        else:
            p.prism(fill, poly, (end - et / 2, y, c), (0, 0, 1), (0, 1, 0), -et, collide=True)
    # colliders: slices of the shell
    m = 6
    for i in range(m):
        ta = th0 + (th1 - th0) * i / m
        tb = th0 + (th1 - th0) * (i + 1) / m
        tm = 0.5 * (ta + tb)
        chord = 2 * (R - t / 2) * math.sin((tb - ta) / 2)
        cc = pt(R - t / 2, tm, (a0 + a1) / 2)
        if axis == "z":
            p._collide_box(cc, (chord, t, a1 - a0), K.rot_z(tm - PI / 2))
        else:
            p._collide_box(cc, (a1 - a0, t, chord), K.rot_x(tm))
    return y + rise


# -- Zeijani dress ------------------------------------------------------------------------------------------------------
def zj_merlons(p: Piece, ox0, oz0, ox1, oz1, y, pt=0.3, step=1.1):
    """Stepped white merlons (two tiers) along the parapet's centre line, on its coping top at y."""
    runs = [((ox0 + pt / 2, oz1 - pt / 2), (ox1 - pt / 2, oz1 - pt / 2)), ((ox0 + pt / 2, oz0 + pt / 2), (ox1 - pt / 2, oz0 + pt / 2)),
            ((ox0 + pt / 2, oz0 + pt / 2 + 0.6), (ox0 + pt / 2, oz1 - pt / 2 - 0.6)),
            ((ox1 - pt / 2, oz0 + pt / 2 + 0.6), (ox1 - pt / 2, oz1 - pt / 2 - 0.6))]
    for (a, b) in runs:
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        n = max(2, int(L / step) + 1)
        along_x = abs(b[0] - a[0]) > abs(b[1] - a[1])
        for i in range(n):
            f = i / (n - 1)
            x, z = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
            s1 = (0.5, 0.22, 0.4) if along_x else (0.4, 0.22, 0.5)
            s2 = (0.26, 0.18, 0.4) if along_x else (0.4, 0.18, 0.26)
            p.box("pol", (x, y + 0.11, z), s1, collide=False)
            p.box("pol", (x, y + 0.31, z), s2, collide=False)


def zj_lintel(p: Piece, x, z, ry, dw, dh, y0=None, steps=2):
    """The polished white jambs and stepped lintel round a doorway on a wall's outer face: (x, z) the door centre on
    that face, ry turns local +z to the outward normal."""
    y0 = p.y0 if y0 is None else y0
    at = local(x, z, ry)
    for s in (-1, 1):
        p.box("pol", at(s * (dw / 2 + 0.24), y0 + dh / 2, 0.06), (0.26, dh, 0.14), ry=ry, collide=False)
    yb = y0 + dh + 0.1
    for k in range(steps):
        w = dw + 0.78 - k * 0.42
        p.box("pol", at(0, yb + 0.09 + k * 0.17, 0.07 + 0.02 * (steps - k)), (w, 0.17, 0.14 + 0.04 * (steps - k)), ry=ry,
              collide=False)


def zj_finish(p: Piece, s: K.Shell, doors=(), dome=None, band_role="band", merl=True):
    """Dress a Zeijani shell (build_shell, flat roof): the frieze under the cornice, the stepped merlons on the parapet,
    the doors' white jambs and stepped lintels, a drum-dome on the roof terrace. doors: (x, z, ry, w)."""
    top = s.top
    p.band(s.ox0, s.oz0, s.ox1, s.oz1, top - 0.6, 0.3, role=band_role)
    if merl:
        zj_merlons(p, s.ox0, s.oz0, s.ox1, s.oz1, top + 0.25 + p.style.parapet_h + 0.1)
    for (x, z, ry, w) in doors:
        zj_lintel(p, x, z, ry, w, p.style.door_h)
    if dome:
        cx, cz, r = dome
        p.roof_dome(cx, cz, r, top + 0.25, rise=r * 0.85, drum_h=0.55, role="dome", drum_role="wall")
        p.lathe("pol", [(r + 0.02, top + 0.25 + 0.55), (r + 0.1, top + 0.25 + 0.55), (r + 0.1, top + 0.25 + 0.68),
                        (r + 0.02, top + 0.25 + 0.68)], cx, 0.0, cz, n=24)


def zj_awning(p: Piece, x0, x1, z_face, depth, y_hi, drop=0.45):
    """An alecap-purple felt awning on two log poles, its high edge on the wall face at z_face (front, +z)."""
    p.quad("felt", [(x0, y_hi, z_face + 0.02), (x1, y_hi, z_face + 0.02), (x1, y_hi - drop, z_face + depth),
                    (x0, y_hi - drop, z_face + depth)])
    for xx in (x0 + 0.08, x1 - 0.08):
        p.cyl("log", xx, 0.0, z_face + depth - 0.06, 0.07, y_hi - drop + 0.12, n=7)


def olla(p: Piece, x, z, y=0.0, h=0.9, role="earth"):
    """A water jar (olla / zeer)."""
    r = h * 0.36
    with p.fitting("jar"):
        p.lathe(role, [(0.0, 0.0), (r * 0.55, 0.0), (r, h * 0.42), (r * 0.82, h * 0.78), (r * 0.45, h * 0.9),
                       (r * 0.52, h), (r * 0.38, h)], x, y, z, n=12)
        p._collide_box((x, y + h / 2, z), (2 * r * 0.9, h, 2 * r * 0.9), None)


def log_pile(p: Piece, x, z, n=7, L=1.6, r=0.11, ry=0.0, y=0.0, role="log"):
    """A stack of firewood/logs lying along local x."""
    at = local(x, z, ry)
    with p.fitting("log pile"):
        rows = [n - n // 2, n // 2]
        for lev, cnt in enumerate(rows):
            for i in range(cnt):
                lz = (i - (cnt - 1) / 2) * 2.05 * r
                c = at(0.0, y + r + lev * 1.8 * r, lz)
                p.mb.add_cylinder(role, r, r, L, n_seg=7, center=c, rot=K.rot_y(ry) @ K.rot_z(PI / 2))
        p._collide_box(at(0.0, y + 0.3 * r * 3, 0.0), (L, 2.8 * r, max(cnt for cnt in rows) * 2.05 * r), K.rot_y(ry))


def tree(p: Piece, x, z, h=3.2, r=1.3, y=0.0, fruit="band", seed=0):
    """A fruit tree: a leaning trunk, three branches, a crown of leaf spheres, a few fruit."""
    rng = np.random.default_rng(1000 + seed)
    lean = rng.uniform(-0.25, 0.25, 2)
    top = (x + lean[0], y + h * 0.55, z + lean[1])
    p.tube("timber", (x, y, z), top, 0.1, n=7)
    for k in range(3):
        a = k * 2.1 + rng.uniform(0, 0.6)
        tip = (top[0] + math.cos(a) * r * 0.55, y + h * 0.78, top[2] + math.sin(a) * r * 0.55)
        p.tube("timber", top, tip, 0.05, n=5)
        p.sphere("leaf", (tip[0], tip[1] + 0.25, tip[2]), r * 0.62, scale=(1.0, 0.75, 1.0), n=8)
        for j in range(2):
            b = a + 0.8 * j
            p.sphere(fruit, (tip[0] + math.cos(b) * r * 0.5, tip[1] - 0.05, tip[2] + math.sin(b) * r * 0.5), 0.07, n=5)
    p.sphere("leaf", (top[0], y + h * 0.88, top[2]), r * 0.7, scale=(1.0, 0.7, 1.0), n=8)
    p._collide_box((x, y + 0.6, z), (0.3, 1.2, 0.3), None)


def kneading_trough(p: Piece, x, z, w=2.0, ry=0.0, y=None):
    y = p.y0 if y is None else y
    at = local(x, z, ry)
    with p.fitting("kneading trough"):
        for s in (-1, 1):
            p.box("timber", at(s * (w / 2 - 0.15), y + 0.3, 0), (0.12, 0.6, 0.5), ry=ry, collide=False)
        p.box("plank", at(0, y + 0.72, 0), (w, 0.26, 0.62), ry=ry, chamfer=True)
        p.box("earth", at(0, y + 0.86, 0), (w - 0.2, 0.04, 0.46), ry=ry, collide=False)


def beam_balance(p: Piece, x, z, ry=0.0, y=None, span=2.4, h=2.6):
    """The great beam balance: two posts and a crossbar, the beam hung from it, two pans on chains, weights."""
    y = p.y0 if y is None else y
    at = local(x, z, ry)
    with p.fitting("beam balance"):
        for s in (-1, 1):
            p.box("timber", at(s * 0.5, y + h / 2, 0), (0.16, h, 0.16), ry=ry)
            p.box("trim", at(s * 0.5, y + 0.1, 0), (0.4, 0.2, 0.4), ry=ry, collide=False)
        p.box("timber", at(0, y + h - 0.08, 0), (1.3, 0.16, 0.18), ry=ry, collide=False)
        p.tube("metal", at(0, y + h - 0.16, 0), at(0, y + h - 0.5, 0), 0.02, n=4)
        p.box("bronze", at(0, y + h - 0.55, 0), (span, 0.08, 0.08), ry=ry, collide=False)
        for s in (-1, 1):
            p.tube("metal", at(s * span / 2, y + h - 0.58, 0), at(s * span / 2, y + 0.95, 0), 0.008, n=4)
            pc = at(s * span / 2, y + 0.9, 0)
            p.cyl("bronze", pc[0], pc[1], pc[2], 0.34, 0.05, n=12, collide=False)
        for i in range(3):
            q = at(-0.2 + i * 0.22, y, 0.55)
            p.cyl("metal", q[0], q[1], q[2], 0.08 + 0.02 * i, 0.12 + 0.05 * i, n=8, collide=False)


def saddle_stand(p: Piece, x, z, ry=0.0, y=None):
    """A sawhorse stand with a staghorn-beetle saddle: a chitin shell seat with a high horn and hide flaps."""
    y = p.y0 if y is None else y
    at = local(x, z, ry)
    with p.fitting("saddle stand"):
        for s in (-1, 1):
            p.tube("timber", at(s * 0.45, y, -0.25), at(s * 0.45, y + 0.9, 0.0), 0.035, n=5)
            p.tube("timber", at(s * 0.45, y, 0.25), at(s * 0.45, y + 0.9, 0.0), 0.035, n=5)
        p.box("timber", at(0, y + 0.92, 0), (1.1, 0.07, 0.08), ry=ry, collide=False)
        p.sphere("chitin", at(0, y + 1.0, 0), 0.45, scale=(1.2, 0.35, 0.8), n=10)
        p.box("chitin", at(-0.45, y + 1.22, 0), (0.1, 0.42, 0.22), ry=ry, chamfer=True, collide=False)
        for s in (-1, 1):
            p.box("hide", at(0.05, y + 0.78, s * 0.36), (0.6, 0.4, 0.02), ry=ry, collide=False)
        p._collide_box(at(0, y + 0.6, 0), (1.1, 1.2, 0.7), K.rot_y(ry))


def lever_press(p: Piece, x, z, ry=0.0, y=None, basket_role="reed"):
    """A lever (beam) press: stone bed with run-off lip, a basket of fruit, two uprights, the beam and its weight."""
    y = p.y0 if y is None else y
    at = local(x, z, ry)
    with p.fitting("lever press"):
        p.box("trim", at(0.0, y + 0.25, 0.0), (1.3, 0.5, 1.3), ry=ry)
        p.box("liquid", at(0.0, y + 0.505, 0.0), (1.1, 0.01, 1.1), ry=ry, collide=False)
        b = at(0.0, y + 0.5, 0.0)
        p.cyl(basket_role, b[0], b[1], b[2], 0.4, 0.5, n=12)
        for s in (-1, 1):
            p.box("timber", at(-0.95, y + 1.15, s * 0.28), (0.18, 2.3, 0.18), ry=ry)
        p.box("timber", at(0.35, y + 1.3, 0.0), (3.0, 0.2, 0.22), ry=ry)
        p.tube("metal", at(1.75, y + 1.25, 0.0), at(1.75, y + 0.62, 0.0), 0.015, n=4)
        w = at(1.75, y, 0.0)
        p.cyl("plinth", w[0], w[1], w[2], 0.3, 0.58, n=10)


def drying_trays(p: Piece, x, z, ry=0.0, y=None, w=1.8, d=0.8, goods="earth"):
    """A trestle of drying trays (fruit, fungus, tablets): two levels of slatted trays with their goods."""
    y = p.y0 if y is None else y
    at = local(x, z, ry)
    with p.fitting("drying trays"):
        for sx in (-1, 1):
            for sz in (-1, 1):
                p.box("timber", at(sx * (w / 2 - 0.05), y + 0.45, sz * (d / 2 - 0.05)), (0.06, 0.9, 0.06), ry=ry,
                      collide=False)
        for lev in (0.4, 0.85):
            p.box("plank", at(0, y + lev, 0), (w, 0.04, d), ry=ry, collide=False)
            for i in range(5):
                q = at(-w / 2 + 0.2 + i * (w - 0.4) / 4, y + lev + 0.05, 0.0)
                p.box(goods, q, (0.22, 0.06, d * 0.7), ry=ry, collide=False)
        p._collide_box(at(0, y + 0.45, 0), (w, 0.9, d), K.rot_y(ry))


# ----------------------------------------------------------------------------------------------------------------------
# ZEIJANI
# ----------------------------------------------------------------------------------------------------------------------
def zj_bakery() -> Piece:
    p = new("zj_bakery", ZJ, "Zeijani bakehouse and oven yard", note="ZT_TRADES bakers gap 'a bakehouse'")
    p.io = io(ZJ, "bakers", ["yam_flour", "grain_flour", "water", "salt", "firewood"], ["bread", "flatbread", "yam_cakes"],
              "oven")
    cx, w, d = -2.5, 10.0, 8.0
    s = K.build_shell(p, w, d, cx=cx, roof="flat", room_name="bakehouse", fixtures=2,
                      front=[Opening(-2.5, kind="door"), Opening(2.5, kind="window", w=1.6, h=1.3, sill=0.9, shutters=True)],
                      right=[Opening(-0.6, kind="door", approach=2.0, inside=1.5)])
    y = p.y0
    # process order: flour store -> kneading trough -> table -> proving shelves -> ovens -> bread shelves -> counter
    p.sacks(s.x0 + 0.35, s.z0 + 0.3, 5)
    kneading_trough(p, s.x0 + 2.9, s.z0 + 0.5, 2.0)
    p.table(-4.6, -0.6, 2.0, 0.9)
    p.shelves(s.x0 + 0.25, 1.0, 1.8, 0.4, 1.9, ry=PI / 2, goods="none", n=5)
    p.oven_beehive(0.65, s.z0 + 1.3, r=1.0)
    p.oven_beehive(-1.85, s.z0 + 1.2, r=0.85)
    p.shelves(s.x1 - 0.25, 1.9, 1.5, 0.4, 1.8, ry=-PI / 2, goods="sacks", n=4)
    p.counter(-0.3, s.z1 - 0.9, 2.2, 0.6, 1.0)
    # the oven yard (+x): walled, its gate on the street, the great communal oven and the wood stack
    t = 0.36
    p.compound_wall(s.ox1 + t / 2, -d / 2 + t / 2, s.ox1 + 5.0 - t / 2, d / 2 - t / 2, 2.4, t=t,
                    gates={"front": [Opening(0.6, kind="gate", w=1.8)]}, skip=("left",))
    p.oven_beehive(s.ox1 + 2.4, -d / 2 + t + 1.45, r=1.2, y=0.0)
    log_pile(p, s.ox1 + 4.1, 1.6, n=9, L=1.5, ry=PI / 2)
    olla(p, s.ox1 + 0.8, 3.0)
    p.room("oven_yard", s.ox1 + t, -d / 2 + t, s.ox1 + 5.0 - t, d / 2 - t, 0.0, 3.0, enclosed=False, fixtures=0)
    zj_finish(p, s, doors=[(cx - 2.5, s.oz1, 0.0, p.style.door_w)], dome=(-0.6, -1.9, 1.3))
    zj_awning(p, cx + 2.5 - 1.3, cx + 2.5 + 1.3, s.oz1, 1.4, y + 2.9)
    return p


def zj_butcher() -> Piece:
    p = new("zj_butcher", ZJ, "Zeijani butcher's and slaughter yard", note="ZT_TRADES butchers gap")
    p.io = io(ZJ, "butchers", ["cattle", "salt"], ["beef", "salt_beef", "hides", "tallow", "bone", "horn"], "butcher_block")
    cx, w, d = 2.0, 9.0, 7.5
    s = K.build_shell(p, w, d, cx=cx, roof="flat", room_name="shop", fixtures=1,
                      front=[Opening(-1.0, kind="door"), Opening(2.4, kind="window", w=1.8, h=1.3, sill=0.9, shutters=True)],
                      left=[Opening(-1.9, kind="door", approach=2.0, inside=1.4)])
    y = p.y0
    hgt = s.top - y - 0.02
    # the cold room behind (z < 0): dressing table, salting trough, brine vats, the carcass rail; door to the shop
    part_x(p, 0.0, s.x0, s.x1, hgt, doors=[(4.6, dict(kind="door", w=1.0, approach=1.2, inside=1.2))])
    p.rooms = [r for r in p.rooms if r["name"] != "shop"]
    p.room("cold_room", s.x0, s.z0, s.x1, -0.1, y, s.top - 0.02, fixtures=1)
    p.room("shop", s.x0, 0.1, s.x1, s.z1, y, s.top - 0.02, fixtures=1)
    p.table(1.2, -1.6, 1.8, 0.8)
    p.trough(0.2, s.z0 + 0.45, 2.0)
    p.vat(2.7, s.z0 + 0.65, 0.45, 0.8)
    p.vat(3.8, s.z0 + 0.65, 0.45, 0.8)
    p.hooks_rail((s.x1 - 0.25, y + 2.5, s.z0 + 0.3), (s.x1 - 0.25, y + 2.5, -0.6), n=6, carcass=4)
    for zz in (s.z0 + 0.3, -0.6):
        p.box("metal", (s.x1 - 0.12, y + 2.5, zz), (0.24, 0.05, 0.05), collide=False)
    # the shop: blocks, counter behind the window, the hooks over it, salt-meat jars on the left wall
    p.block(2.2, 1.4)
    p.counter(4.4, s.z1 - 0.9, 2.4, 0.65, 0.95)
    p.hooks_rail((3.2, y + 2.3, s.z1 - 0.25), (5.6, y + 2.3, s.z1 - 0.25), n=6, carcass=2)
    p.shelves(s.x0 + 0.25, 1.9, 1.6, 0.4, 1.8, ry=PI / 2, goods="jars", n=4)
    # the slaughter yard (-x): holding pen -> gallows -> blood channel; gate on the street
    t = 0.36
    yx0, yx1 = s.ox0 - 5.0, s.ox0
    p.compound_wall(yx0 + t / 2, -d / 2 + t / 2, yx1 - t / 2, d / 2 - t / 2, 2.4, t=t,
                    gates={"front": [Opening(1.0, kind="gate", w=1.8)]}, skip=("right",))
    p.pen(yx0 + t + 0.1, 0.6, yx0 + t + 2.3, d / 2 - t - 0.1, y=0.0, gate_side="right", gate_w=1.0)
    gx = yx0 + 1.3
    with p.fitting("hoist gallows"):
        for zz in (-2.9, -1.1):
            p.box("timber", (gx, 1.4, zz), (0.2, 2.8, 0.2))
        p.box("timber", (gx, 2.85, -2.0), (0.22, 0.22, 2.3))
        p.tube("metal", (gx, 2.75, -2.0), (gx, 1.9, -2.0), 0.012, n=4)
        p.box("hide", (gx, 1.45, -2.0), (0.4, 0.8, 0.32), chamfer=True, collide=False)
    p.box("trim", (gx, 0.04, -2.0), (0.5, 0.08, 2.6), collide=False)
    p.box("liquid", (gx, 0.085, -2.0), (0.3, 0.01, 2.4), collide=False)
    p.box("hide", (yx0 + 3.6, 0.15, -d / 2 + t + 0.6), (1.1, 0.3, 0.9), chamfer=True)
    p.room("slaughter_yard", yx0 + t, -d / 2 + t, yx1 - t, d / 2 - t, 0.0, 3.0, enclosed=False, fixtures=0)
    zj_finish(p, s, doors=[(cx - 1.0, s.oz1, 0.0, p.style.door_w), (s.ox0, -1.9, -PI / 2, p.style.door_w)])
    zj_awning(p, cx + 2.4 - 1.4, cx + 2.4 + 1.4, s.oz1, 1.4, y + 2.9)
    return p


def zj_tannery() -> Piece:
    p = new("zj_tannery", ZJ, "Zeijani tannery", note="ZT_TRADES tanners gap 'a tannery'")
    p.io = io(ZJ, "tanners", ["hides", "lime", "oak_bark", "alecap_tannin", "water"], ["leather", "rawhide"], "tan_pit")
    W, D, hd = 15.0, 12.0, 5.0
    p.ground_slab(-W / 2, -D / 2, W / 2, D / 2, h=0.08, role="paving", top_role=None)
    s = K.build_shell(p, W, hd, cx=0.0, cz=-D / 2 + hd / 2, plinth=False, roof="flat", room_name="beam_house", fixtures=2,
                      front=[Opening(-4.5, kind="door"), Opening(1.2, kind="door", approach=2.0)])
    y = p.y0
    # beam house: (in from the lime pits) fleshing beams -> scraping table; bark mill and bark store; leather shelves
    for xx in (-6.0, -2.8):
        with p.fitting("fleshing beam"):
            p.tube("log", (xx, y + 0.02, s.z0 + 0.4), (xx, y + 1.0, s.z0 + 1.9), 0.17, n=8)
            for sx in (-0.3, 0.3):
                p.box("timber", (xx + sx, y + 0.35, s.z0 + 0.6), (0.08, 0.7, 0.08), collide=False)
            p.box("hide", (xx, y + 0.9, s.z0 + 1.5), (0.5, 0.02, 0.8), rot=K.rot_x(-0.6), collide=False)
    p.table(-0.8, s.z0 + 0.8, 1.6, 0.8, 0.95)
    with p.fitting("bark mill"):
        bx, bz = 3.4, s.z0 + 1.6
        p.cyl("trim", bx, y, bz, 1.05, 0.45, n=18)
        p.cyl("earth", bx, y + 0.45, bz, 0.85, 0.02, n=18, collide=False)
        p.cyl("timber", bx, y, bz, 0.1, 1.9, n=8)
        p.mb.add_cylinder("plinth", 0.48, 0.48, 0.24, n_seg=16, center=(bx + 0.5, y + 0.93, bz), rot=K.rot_z(PI / 2))
        p.tube("timber", (bx, y + 0.93, bz), (bx + 1.7, y + 0.93, bz), 0.05, n=6)
    p.sacks(5.6, s.z0 + 0.3, 6)
    p.shelves(s.x1 - 0.25, s.z0 + 1.8, 1.6, 0.4, 1.8, ry=-PI / 2, goods="bolts", n=4)
    # the pit yard: lime pits (left, beside the hides' door) -> beam house -> tan pits (right) -> drying racks
    t = 0.36
    z0y = -D / 2 + hd
    p.compound_wall(-W / 2 + t / 2, z0y, W / 2 - t / 2, D / 2 - t / 2, 2.4, t=t,
                    gates={"front": [Opening(0.0, kind="gate", w=1.9)]}, skip=("back",))
    for xx in (-5.7, -3.5):
        p.pit(xx, 3.9, 1.8, 1.5, 0.65, y=0.08, role="trim")
    for xx in (2.7, 4.9):
        for zz in (1.4, 3.7):
            p.pit(xx, zz, 1.8, 1.5, 0.65, y=0.08, role="trim")
    p.rack(4.6, 5.25, 1.6, 2.0, y=0.08, hangs="hide")
    p.rack(-6.5, 1.6, 1.6, 2.0, ry=PI / 2, y=0.08, hangs="hide")
    p.box("hide", (-1.9, 0.08 + 0.16, 4.6), (1.0, 0.32, 0.8), chamfer=True)
    p.room("yard", -W / 2 + t, z0y, W / 2 - t, D / 2 - t, 0.08, 3.0, enclosed=False, fixtures=0)
    zj_finish(p, s, doors=[(-4.5, s.oz1, 0.0, p.style.door_w), (1.2, s.oz1, 0.0, p.style.door_w)])
    return p


def zj_school() -> Piece:
    p = new("zj_school", ZJ, "Zeijani clay-tablet scribe school", venue="school", types=["school", "scriptorium"],
            note="ZT_TRADES teachers and scholars gap 'a school'")
    p.io = io(ZJ, "teachers and scholars", ["clay", "water", "styluses", "firewood"],
              ["schooling", "fired_tablets", "tablet_archive"], "lectern")
    cx, w, d = -2.25, 11.0, 9.0
    s = K.build_shell(p, w, d, cx=cx, roof="flat", room_name="schoolroom", fixtures=2,
                      front=[Opening(-1.75, kind="door")], right=[Opening(1.5, kind="door", approach=2.0, inside=1.5)])
    y = p.y0
    hgt = s.top - y - 0.02
    px = -0.6
    part_z(p, px, s.z0, s.z1, hgt, doors=[(3.0, dict(kind="door", w=1.0, approach=1.2, inside=1.2))])
    p.rooms = [r for r in p.rooms if r["name"] != "schoolroom"]
    p.room("schoolroom", s.x0, s.z0, px - 0.1, s.z1, y, s.top - 0.02, fixtures=2)
    p.room("tablet_workshop", px + 0.1, s.z0, s.x1, s.z1, y, s.top - 0.02, fixtures=1)
    # schoolroom: the master's dais and lectern at the back, tablet benches either side of the aisle, the archive
    ax = -4.0
    p.dais(ax, s.z0 + 0.8, 2.6, 1.3, 0.3, steps=True)
    with p.fitting("lectern"):
        p.box("timber", (ax, y + 0.3 + 0.55, s.z0 + 0.6), (0.12, 1.1, 0.12))
        p.box("plank", (ax, y + 0.3 + 1.12, s.z0 + 0.6), (0.6, 0.04, 0.45), rot=K.rot_x(0.35), collide=False)
    for r in range(3):
        zz = -1.6 + r * 1.35
        for tx in (-5.95, -2.05):
            with p.fitting("tablet bench"):
                p.table(tx, zz, 2.2, 0.5, 0.62)
                for i in range(4):
                    p.box("earth", (tx - 0.8 + i * 0.53, y + 0.63, zz), (0.16, 0.03, 0.22), collide=False)
            p.bench(tx, zz + 0.55, 2.2, 0.32, 0.38)
    p.pigeonholes(-6.3, s.z0 + 0.25, 1.5, 1.4)
    p.pigeonholes(-1.7, s.z0 + 0.25, 1.5, 1.4)
    # tablet workshop: clay trough -> moulding bench -> drying shelves (the yard door to the clay pit and kiln)
    kneading_trough(p, 1.15, s.z0 + 0.5, 2.0)
    p.table(-0.0, -0.9, 1.6, 0.8, ry=PI / 2)
    drying_trays(p, 1.95, s.z1 - 0.6, ry=0.0, w=1.6, d=0.7)
    # the clay yard (+x): clay pit, tablet racks, tablet kiln; gate on the street
    t = 0.36
    yx0 = s.ox1
    p.compound_wall(yx0 + t / 2, -d / 2 + t / 2, yx0 + 5.0 - t / 2, d / 2 - t / 2, 2.4, t=t,
                    gates={"front": [Opening(0.3, kind="gate", w=1.6)]}, skip=("left",))
    p.pit(yx0 + 3.2, -d / 2 + t + 0.9, 2.0, 1.4, 0.5, y=0.0, role="trim", liquid=False)
    p.box("earth", (yx0 + 3.2, 0.42, -d / 2 + t + 0.9), (1.64, 0.02, 1.04), collide=False)
    drying_trays(p, yx0 + 1.3, 0.4, ry=0.0, w=1.6, d=0.7, y=0.0)
    drying_trays(p, yx0 + 1.3, 2.4, ry=0.0, w=1.6, d=0.7, y=0.0)
    p.kiln(yx0 + 3.55, 1.0, r=0.95, h=2.2, y=0.0, ry=-PI / 2)
    p.room("clay_yard", yx0 + t, -d / 2 + t, yx0 + 5.0 - t, d / 2 - t, 0.0, 3.0, enclosed=False, fixtures=0)
    zj_finish(p, s, doors=[(cx - 1.75, s.oz1, 0.0, p.style.door_w)], dome=(-4.0, -0.4, 2.2))
    return p


def zj_customs_house() -> Piece:
    p = new("zj_customs_house", ZJ, "Zeijani customs house", venue="customs_house",
            types=["customs_house", "bonded_store"], note="ZT_TRADES customs officers and clerks gap 'a customs house'",
            wealth=0.6)
    p.io = io(ZJ, "customs officers and clerks", ["caravan_goods", "duty_coin"], ["duty_receipts", "released_goods", "bonded_goods"],
              "beam_balance")
    W, D = 14.0, 10.0
    s = K.build_shell(p, W, D, roof="flat", room_name="inspection_hall", fixtures=2,
                      front=[Opening(0.0, kind="door", w=1.8, pair=True, style="banded"), Opening(-4.6, kind="door", inside=1.5)],
                      back=[Opening(0.0, kind="gate", w=2.2, approach=2.4, inside=1.8)])
    y = p.y0
    hgt = s.top - y - 0.02
    # partitions: tally office (left) opens on the hall; the bonded store (right) behind a locked door
    part_z(p, -2.7, s.z0, s.z1, hgt, doors=[(-1.0, dict(kind="door", w=1.0, approach=1.2, inside=1.2, out=-1))])
    part_z(p, 2.7, s.z0, s.z1, hgt, doors=[(1.5, dict(kind="door", w=1.1, approach=1.3, inside=1.5, out=1,
                                                         style="iron"))])
    p.rooms = [r for r in p.rooms if r["name"] != "inspection_hall"]
    p.room("inspection_hall", -2.6, s.z0, 2.6, s.z1, y, s.top - 0.02, fixtures=2)
    p.room("tally_office", s.x0, s.z0, -2.8, s.z1, y, s.top - 0.02, fixtures=1)
    p.room("bonded_store", 2.8, s.z0, s.x1, s.z1, y, s.top - 0.02, fixtures=1)
    # hall: unloading by the door -> inspection tables -> the beam balance -> duty at the office -> out the back gate
    p.crates(-1.6, 3.4, 3, s=0.5)
    p.table(-1.4, 1.2, 1.6, 0.8, ry=PI / 2)
    beam_balance(p, 1.05, -1.4)
    p.sacks(1.6, 2.6, 2)
    # tally office: the grilled duty counter, the clerk's desk, pigeonholes, the strongbox
    p.counter(-5.85, 1.6, 1.3, 0.6, 1.05, grille=True, grille_h=0.95)
    p.desk(-4.6, s.z0 + 1.0, 1.3, 0.65, ry=PI)
    p.pigeonholes(-5.7, s.z0 + 0.25, 1.4, 1.3)
    p.strongbox(-3.4, s.z0 + 0.6, s=0.6)
    p.shelves(s.x0 + 0.25, -1.3, 1.6, 0.4, 2.0, ry=PI / 2, goods="ledgers", n=5)
    # bonded store: sealed crates, sacks, jars
    p.crates(4.6, s.z0 + 0.6, 6, s=0.6)
    p.sacks(5.0, -0.8, 4)
    for i in range(3):
        olla(p, 3.4 + i * 0.75, s.z1 - 0.6, y=y, h=1.0)
    p.shelves(s.x1 - 0.25, 2.4, 1.6, 0.4, 2.0, ry=-PI / 2, goods="jars", n=4)
    zj_finish(p, s, doors=[(0.0, s.oz1, 0.0, 1.8), (-4.6, s.oz1, 0.0, p.style.door_w), (0.0, s.oz0, PI, 2.2)],
              dome=(0.0, -0.3, 2.1))
    zj_awning(p, -2.1, 2.1, s.oz1, 1.6, y + 2.95)
    p.io["keptLocked"] = "the bonded store's iron door: kept locked by the sim (a walkable portal here; the walk-in test keeps locked leaves shut)"
    return p


def zj_healers() -> Piece:
    p = new("zj_healers", ZJ, "Zeijani house of healing", venue="healers", types=["healers", "apothecary"],
            note="ZT_TRADES healers and nurses gap 'a house of healing with beds'")
    p.io = io(ZJ, "healers and nurses", ["alecap", "cave_fungi", "herbs", "linen", "water"], ["care", "fungus_medicine"],
              "cot")
    W, D = 13.0, 10.0
    s = K.build_shell(p, W, D, roof="flat", room_name="ward", fixtures=2,
                      front=[Opening(-3.8, kind="door"), Opening(1.2, kind="door")])
    y = p.y0
    hgt = s.top - y - 0.02
    px, pz = -1.5, 0.1
    part_z(p, px, s.z0, s.z1, hgt, doors=[(2.7, dict(kind="door", w=1.0, approach=1.2, inside=1.2, out=-1))])
    part_x(p, pz, s.x0, px - 0.1, hgt, doors=[(-3.8, dict(kind="door", w=1.0, approach=1.3, inside=1.3))])
    p.rooms = [r for r in p.rooms if r["name"] != "ward"]
    p.room("dispensary", s.x0, pz + 0.1, px - 0.1, s.z1, y, s.top - 0.02, fixtures=1)
    p.room("fungus_cellar", s.x0, s.z0, px - 0.1, pz - 0.1, y, s.top - 0.02, fixtures=1)
    p.room("ward", px + 0.1, s.z0, s.x1, s.z1, y, s.top - 0.02, fixtures=2)
    # fungus cellar: dark raised beds of alecap and the cave fungi
    for zz in (-4.0, -2.6):
        with p.fitting("fungus bed"):
            p.box("trim", (-4.9, y + 0.25, zz), (1.9, 0.5, 0.9))
            p.box("earth", (-4.9, y + 0.51, zz), (1.7, 0.02, 0.7), collide=False)
            for i in range(6):
                for j in range(2):
                    fx, fz = -5.6 + i * 0.28, zz - 0.18 + j * 0.36
                    p.cyl("dome", fx, y + 0.52, fz, 0.025, 0.12, n=5, collide=False)
                    p.sphere("cap", (fx, y + 0.66, fz), 0.09, scale=(1.0, 0.45, 1.0), n=6)
    p.shelves(-2.0, s.z0 + 0.25, 0.9, 0.4, 1.8, goods="jars", n=4)
    # dispensary: drying trays -> mortar table -> jar shelves -> counter
    drying_trays(p, -5.4, 1.9, ry=PI / 2, w=1.6, d=0.7, goods="cap")
    with p.fitting("mortar table"):
        p.table(-2.2, 0.95, 1.4, 0.6, ry=PI / 2)
        p.lathe("trim", [(0.0, 0.0), (0.16, 0.0), (0.2, 0.18), (0.16, 0.2), (0.0, 0.1)], -2.2, y + 0.76, 0.7, n=10)
        p.tube("timber", (-2.2, y + 0.85, 0.7), (-2.1, y + 1.15, 0.75), 0.025, n=5)
    p.shelves(s.x0 + 0.25, 3.5, 1.4, 0.4, 2.0, ry=PI / 2, goods="jars", n=5)
    p.counter(-2.2, 4.1, 0.8, 0.5, 1.0, ry=PI / 2)
    # ward: six beds, the lustral basin, a brazier
    for xx in (0.4, 2.4, 4.4):
        p.bed(xx, s.z0 + 1.1, ry=0.0)
    for zz in (-0.6, 1.4):
        p.bed(s.x1 - 1.1, zz, ry=PI / 2)
    p.bed(4.4, 2.7, ry=PI / 2)
    with p.fitting("lustral basin"):
        p.cyl("pol", -0.4, y, -0.9, 0.5, 0.75, r_top=0.55, n=14)
        p.cyl("liquid", -0.4, y + 0.7, -0.9, 0.44, 0.02, n=14, collide=False)
    with p.fitting("brazier"):
        p.cyl("bronze", 2.3, y + 0.65, 0.6, 0.32, 0.18, r_top=0.4, n=12)
        for k in range(3):
            a = k * TAU3
            p.tube("bronze", (2.3 + 0.3 * math.cos(a), y, 0.6 + 0.3 * math.sin(a)), (2.3 + 0.22 * math.cos(a), y + 0.66, 0.6 + 0.22 * math.sin(a)), 0.02, n=4)
        p.cyl("earth", 2.3, y + 0.8, 0.6, 0.3, 0.04, n=10, collide=False)
    zj_finish(p, s, doors=[(-3.8, s.oz1, 0.0, p.style.door_w), (1.2, s.oz1, 0.0, p.style.door_w)], dome=(2.4, -0.6, 2.3),
              band_role="paint")
    return p


TAU3 = 2 * PI / 3


def zj_mine() -> Piece:
    p = new("zj_mine", ZJ, "Zeijani mine", note="ZT_TRADES miners gap 'a mine'")
    p.io = io(ZJ, "miners", ["tools", "timber", "lamp_oil", "rope"], ["copper_ore", "sulphur", "obsidian"], "shaft")
    # the winding house first (the main door): windlass drum, lamp shelves, tally desk
    s = K.build_shell(p, 6.0, 5.0, cx=4.5, cz=-4.3, roof="flat", room_name="winding_house", fixtures=1,
                      front=[Opening(0.0, kind="door")])
    y = p.y0
    with p.fitting("windlass drum"):
        p.mb.add_cylinder("timber", 0.45, 0.45, 2.2, n_seg=14, center=(3.9, y + 1.0, s.z0 + 1.4), rot=K.rot_z(PI / 2))
        for sx in (-1.2, 1.2):
            p.box("timber", (3.9 + sx, y + 0.5, s.z0 + 1.4), (0.2, 1.0, 0.8))
        p.mb.add_torus("metal", 0.47, 0.03, n_maj=16, n_min=4, axis="x", offset=(3.9, y + 1.0, s.z0 + 1.4))
        p.tube("timber", (2.7, y + 1.0, s.z0 + 1.4), (2.7, y + 1.0, s.z0 + 1.4 + 0.01), 0.04)
    p.shelves(s.x1 - 0.25, s.z0 + 1.3, 1.6, 0.35, 1.8, ry=-PI / 2, goods="jars", n=4)
    p.desk(s.x0 + 0.9, s.z1 - 0.8, 1.1, 0.6, ry=PI / 2)
    p.rack(s.x0 + 0.35, s.z0 + 1.2, 1.4, 1.8, ry=PI / 2)
    zj_finish(p, s, doors=[(4.5, s.oz1, 0.0, p.style.door_w)])
    # the shaft and its headframe; the rope runs to the winding house
    p.headframe(3.0, 3.2, h=6.8, y=0.0, shaft=1.8)
    # the adit: a tuff face cut back in steps, the portal with its timber set and white stepped lintel
    fx0, fx1, fz0, fz1 = -8.0, -1.2, -7.0, -4.2
    for k, (hh, inset) in enumerate(((2.6, 0.0), (1.4, 0.7), (1.0, 1.3))):
        yb = sum(q[0] for q in ((2.6, 0.0), (1.4, 0.7), (1.0, 1.3))[:k])
        zf = fz1 - inset
        p.box("plinth", ((fx0 + fx1) / 2, yb + hh / 2, (fz0 + zf) / 2), (fx1 - fx0 - inset, hh, zf - fz0), chamfer=False)
    ax_ = -4.6
    for (hx, hz, r) in ((-7.0, fz1 + 0.9, 1.1), (-1.9, fz1 + 0.7, 0.8)):
        p.lathe("plinth", [(0.0, 0.0), (r, 0.0), (r * 0.55, r * 0.5), (0.0, r * 0.7)], hx, 0.0, hz, n=9)
        p._collide_box((hx, r * 0.3, hz), (r * 1.3, r * 0.6, r * 1.3), None)
    p.box("liquid", (ax_, 1.15, fz1 + 0.005), (1.7, 2.3, 0.02), collide=False)
    for sx in (-1, 1):
        p.box("timber", (ax_ + sx * 0.95, 1.2, fz1 + 0.12), (0.2, 2.4, 0.2))
    p.box("timber", (ax_, 2.5, fz1 + 0.12), (2.3, 0.22, 0.24))
    zj_lintel(p, ax_, fz1 + 0.1, 0.0, 2.3, 2.4, y0=0.0, steps=2)
    # rails from the adit to the cobbing shed, an ore cart on them
    for sx in (-0.38, 0.38):
        p.box("metal", (ax_ + sx, 0.08, -0.6), (0.06, 0.06, 7.2), collide=False)
    for i in range(14):
        p.box("timber", (ax_, 0.03, fz1 + 0.3 + i * 0.52), (1.1, 0.06, 0.16), collide=False)
    with p.fitting("ore cart"):
        p.box("plank", (ax_, 0.65, -2.0), (0.9, 0.6, 1.3), chamfer=True)
        p.box("skarn" if False else "plinth", (ax_, 0.96, -2.0), (0.7, 0.06, 1.1), collide=False)
        for sx in (-0.38, 0.38):
            for sz in (-0.4, 0.4):
                p.mb.add_cylinder("metal", 0.17, 0.17, 0.06, n_seg=10, center=(ax_ + sx, 0.2, -2.0 + sz), rot=K.rot_z(PI / 2))
    # the cobbing shed (open lean-to): cobbing table, ore bins; the ore bin outside
    lean_to(p, -7.6, 1.0, -1.6, 5.0, 2.6, 3.2, high="back", role="plank")
    p.table(-5.6, 3.6, 2.2, 0.9, 0.9)
    p.pit(-2.8, 3.8, 1.6, 1.2, 0.8, y=0.0, liquid=False, role="timber")
    p.box("plinth", (-2.8, 0.7, 3.8), (1.24, 0.12, 0.84), collide=False)
    p.pit(0.6, 5.4, 2.6, 1.8, 1.0, y=0.0, liquid=False, role="timber")
    p.box("plinth", (0.6, 0.85, 5.4), (2.24, 0.2, 1.44), collide=False)
    p.room("cobbing_shed", -7.6, 1.0, -1.6, 5.0, 0.0, 2.6, enclosed=False, fixtures=1)
    p.room("adit_mouth", fx0, fz1, fx1, fz1 + 3.0, 0.0, 3.0, enclosed=False, fixtures=0)
    # the winding rope from the drum (through the front wall) to the headframe sheave
    p.tube("metal", (3.9, y + 1.45, s.oz1 + 0.05), (3.0, 7.8, 3.2 + 0.9), 0.012, n=4)
    return p


def zj_mill() -> Piece:
    p = new("zj_mill", ZJ, "Zeijani beetle mill", note="ZT_TRADES granary keepers and millers gap 'a mill'; no river in "
            "the tubes, so a sweep mill drawn by the staghorn beetle")
    p.io = io(ZJ, "granary keepers and millers", ["grain", "yams_dried"], ["flour", "meal", "bran"], "millstones",
              power="staghorn_beetle_sweep")
    cx, cz, r, t = -2.0, 0.0, 5.8, p.style.wall_t
    pl = 0.3
    p.cyl("plinth", cx, 0.0, cz, r + t / 2 + 0.35, pl, n=32)
    p.cyl("floor", cx, pl - 0.02, cz, r - t / 2, 0.02, n=32, collide=False)
    p.y0 = pl
    wh = 4.2
    p.ring_wall(cx, cz, r, wh, t=t, n=32, y0=pl,
                gaps=[(0.0, 2.4, Opening(0.0, kind="door", w=2.4, h=2.8, pair=True, style="banded")),
                      (PI / 2 + 0.25, 1.0, Opening(0.0, kind="window", w=0.8, h=1.0, sill=1.5)),
                      (-PI / 2 - 0.25, 1.0, Opening(0.0, kind="window", w=0.8, h=1.0, sill=1.5)),
                      (PI, 1.0, Opening(0.0, kind="window", w=0.8, h=1.0, sill=1.5))])
    ytop = pl + wh
    ro = r + t / 2
    p.lathe("trim", [(ro, ytop - 0.3), (ro + 0.1, ytop - 0.3), (ro + 0.1, ytop), (ro, ytop)], cx, 0.0, cz, n=32)
    p.lathe("band", [(ro + 0.02, ytop - 0.75), (ro + 0.03, ytop - 0.75), (ro + 0.03, ytop - 0.42), (ro + 0.02, ytop - 0.42)],
            cx, 0.0, cz, n=32)
    crown = p.roof_dome(cx, cz, ro, ytop, rise=3.4, t=0.3, role="roof", n=32)
    p.lathe("pol", [(0.0, crown - 0.02), (0.55, crown - 0.4), (0.62, crown - 0.4)], cx, 0.0, cz, n=16)
    p.room("mill_floor", cx - 3.9, cz - 3.9, cx + 3.9, cz + 3.9, pl, ytop - 0.05, fixtures=2)
    # the sweep mill: round hurst, the stones, the upright shaft to a beam across the hall, the sweep and its yoke
    y = pl
    with p.fitting("sweep mill"):
        p.cyl("trim", cx, y, cz - 0.6, 1.5, 0.55, n=20)
        p.cyl("plinth", cx, y + 0.55, cz - 0.6, 1.05, 0.22, n=20, collide=False)
        p.cyl("plinth", cx, y + 0.77, cz - 0.6, 1.0, 0.24, n=20, collide=False)
        p.cyl("timber", cx, y + 1.0, cz - 0.6, 0.14, ytop - y - 1.0 - 0.05, n=10, collide=False)
        p.lathe("plank", [(0.1, 0.0), (0.45, 0.55), (0.42, 0.55), (0.08, 0.02)], cx + 0.5, y + 1.6, cz - 0.6, n=4, smooth=False)
        for sx in (-0.4, 0.4):
            p.box("timber", (cx + 0.5 + sx, y + 1.45, cz - 0.6), (0.06, 1.0, 0.06), collide=False)
        p.tube("timber", (cx, y + 1.55, cz - 0.6), (cx + 3.7, y + 1.3, cz - 0.6), 0.09, n=8)
        p.tube("timber", (cx + 3.5, y + 1.3, cz - 1.0), (cx + 3.5, y + 1.3, cz - 0.2), 0.07, n=6)
        p.tube("plank", (cx - 0.2, y + 0.75, cz + 0.95), (cx - 0.2, y + 0.45, cz + 1.35), 0.08, n=5)
    p.box("timber", (cx, ytop - 0.2, cz - 0.6), (2 * r - t - 0.1, 0.3, 0.32), collide=False)
    p.cyl("earth", cx, y, cz - 0.6, 3.95, 0.015, r_top=3.95, n=28, collide=False)
    # around the wall: grain sacks by the door (in), the bolting chest, the meal bin, flour sacks (out)
    p.sacks(cx - 3.6, cz + 1.6, 6)
    with p.fitting("bolting chest"):
        p.box("plank", (cx - 3.9, y + 0.55, cz - 1.8), (0.8, 1.1, 1.6), chamfer=True)
        p.box("cloth", (cx - 3.9, y + 1.12, cz - 1.8), (0.7, 0.02, 1.4), collide=False)
    p.pit(cx + 1.2, cz - 4.0, 1.4, 1.0, 0.8, liquid=False, role="plank")
    p.box("cloth", (cx + 1.2, y + 0.7, cz - 4.0), (1.04, 0.02, 0.64), collide=False)
    p.sacks(cx + 3.2, cz + 1.9, 4)
    # the grain store (+x): a small tuff block, door on the street
    s = K.build_shell(p, 4.6, 5.0, cx=7.2, cz=0.0, roof="flat", room_name="grain_store", fixtures=1,
                      front=[Opening(0.0, kind="door")], windows=False)
    p.sacks(s.x0 + 0.3, s.z0 + 0.3, 8)
    p.sacks(s.x1 - 1.0, s.z0 + 0.3, 6)
    olla(p, s.x1 - 0.5, s.z1 - 0.9, y=p.y0, h=1.0)
    zj_finish(p, s, doors=[(7.2, s.oz1, 0.0, p.style.door_w)])
    zj_lintel(p, cx, cz + ro + 0.02, 0.0, 2.4, 2.8, y0=pl, steps=2)
    return p


def zj_beetle_pen() -> Piece:
    p = new("zj_beetle_pen", ZJ, "Zeijani staghorn-beetle pen", family="stable", types=["workshop", "stable", "beetle_pen"],
            note="ZT_TRADES beetle herders gap 'a beetle pen' (PLAN.md: the herders' and scouts' rideable staghorn beetle; "
            "kits/fauna staghorn-beetle 2.6 x 1.5 m)")
    p.io = io(ZJ, "beetle herders", ["fodder_leaf", "rotten_wood", "dung", "water"], ["riding_beetles", "chitin", "beetle_grubs"],
              "stall", beast="staghorn-beetle")
    W, D, cz = 17.0, 9.0, -1.5
    s = K.build_shell(p, W, D, cz=cz, roof="flat", room_name="stalls", fixtures=3,
                      front=[Opening(1.5, kind="door", w=2.6, h=2.8, pair=True, style="banded"), Opening(-6.3, kind="door")])
    y = p.y0
    hgt = s.top - y - 0.02
    tx = -4.5
    part_z(p, tx, s.z0, s.z1, hgt, doors=[(0.5, dict(kind="door", w=1.0, approach=1.2, inside=1.2, out=-1))])
    p.rooms = [r for r in p.rooms if r["name"] != "stalls"]
    p.room("stalls", tx + 0.1, s.z0, s.x1, s.z1, y, s.top - 0.02, fixtures=3)
    p.room("tack_room", s.x0, s.z0, tx - 0.1, s.z1, y, s.top - 0.02, fixtures=1)
    # stalls along the back wall: three beetle stalls and the grub nursery, low partitions, mangers, bedding
    sx0, sx1 = tx + 0.1, s.x1
    bw = (sx1 - sx0) / 4
    zd = s.z0 + 4.0
    for k in range(4):
        a = sx0 + k * bw
        b = a + bw
        if k > 0:
            p.wall((a, s.z0), (a, zd), 1.7, t=0.2, role="wall_in", probe=False, batter=0.0)
            p.box("chitin", (a, y + 1.72, (s.z0 + zd) / 2), (0.26, 0.06, zd - s.z0), collide=False)
        mx = (a + b) / 2
        if k < 3:
            p.trough(mx, s.z0 + 0.45, 1.6, liquid=False)
            p.box("leaf", (mx, y + 0.48, s.z0 + 0.45), (1.2, 0.08, 0.16), collide=False)
            p.box("straw", (mx, y + 0.03, (s.z0 + 1.0 + zd) / 2), (bw - 0.35, 0.05, zd - s.z0 - 1.1), collide=False)
        else:
            # the grub nursery: rotting logs half sunk in dung and leaf litter
            p.box("earth", (mx, y + 0.06, (s.z0 + zd) / 2), (bw - 0.3, 0.1, zd - s.z0 - 0.3), collide=False)
            for i in range(4):
                log_pile(p, mx - 0.6 + (i % 2) * 1.0, s.z0 + 0.9 + i * 0.75, n=2, L=1.4, r=0.16, ry=0.2 * (i - 1.5), y=y)
    # aisle: forage sacks and leaf bundles by the door, a water trough
    p.sacks(6.0, s.z1 - 1.0, 4)
    p.trough(3.8, s.z1 - 0.5, 1.4)
    # tack room: saddle stands, the harness rack, a chest of chitin plates, a bench
    for zz in (s.z0 + 0.9, s.z0 + 2.4):
        saddle_stand(p, -7.2, zz, ry=0.0)
    p.rack(s.x0 + 0.3, 0.6, 1.6, 1.9, ry=PI / 2, hangs="hide")
    p.chest(-5.3, s.z0 + 0.6)
    p.box("chitin", (-5.3, y + 0.74, s.z0 + 0.6), (0.7, 0.05, 0.4), chamfer=True, collide=False)
    # the exercise pen (+x, in front)
    p.pen(3.2, s.oz1 + 0.6, 8.4, s.oz1 + 4.6, y=0.0, gate_side="left", gate_w=1.6)
    p.room("exercise_pen", 3.2, s.oz1 + 0.6, 8.4, s.oz1 + 4.6, 0.0, 2.5, enclosed=False, fixtures=0)
    zj_finish(p, s, doors=[(1.5, s.oz1, 0.0, 2.6), (-6.3, s.oz1, 0.0, p.style.door_w)])
    zj_awning(p, -0.3, 3.3, s.oz1, 1.5, y + 3.15)
    return p


def zj_dairy_coop() -> Piece:
    p = new("zj_dairy_coop", ZJ, "Zeijani dairy, byre and duck yard", note="ZT_TRADES dairymen gap 'a dairy'; swineherds "
            "and duck keepers gap 'a pigsty or duck yard'")
    p.io = io(ZJ, "dairymen", ["milk", "salt", "rennet", "fodder"], ["butter", "cheese", "curds", "eggs", "ducks"], "churn",
              also="swineherds and duck keepers")
    W, D = 9.0, 8.0
    s = K.build_shell(p, W, D, roof="flat", room_name="churn_room", fixtures=1,
                      front=[Opening(-1.5, kind="door")], left=[Opening(1.6, kind="door", approach=2.0, inside=1.4)])
    y = p.y0
    hgt = s.top - y - 0.02
    mz = -0.6
    part_x(p, mz, s.x0, s.x1, hgt, doors=[(1.8, dict(kind="door", w=1.0, approach=1.2, inside=1.2))])
    p.rooms = [r for r in p.rooms if r["name"] != "churn_room"]
    p.room("churn_room", s.x0, mz + 0.1, s.x1, s.z1, y, s.top - 0.02, fixtures=1)
    p.room("cheese_room", s.x0, s.z0, s.x1, mz - 0.1, y, s.top - 0.02, fixtures=1)
    # churn room: milk in from the byre door -> setting pans on the table -> churns -> cooling trough
    with p.fitting("setting table"):
        p.table(1.6, 2.2, 1.8, 0.8)
        for i in range(3):
            p.cyl("earth", 1.0 + i * 0.6, y + 0.76, 2.2, 0.22, 0.1, r_top=0.26, n=10, collide=False)
    for i in range(3):
        p.churn(-3.2 + i * 0.75, 0.2)
    p.trough(s.x1 - 0.45, 0.9, 1.4, ry=PI / 2)
    # cheese room: the press, salting table, ripening racks
    with p.fitting("cheese press"):
        p.box("timber", (-2.6, y + 0.4, -2.6), (0.9, 0.8, 0.7))
        p.cyl("plank", -2.6, y + 0.8, -2.6, 0.25, 0.25, n=10, collide=False)
        for sx in (-0.38, 0.38):
            p.box("timber", (-2.6 + sx, y + 1.3, -2.6), (0.08, 1.0, 0.08), collide=False)
        p.box("timber", (-2.6, y + 1.82, -2.6), (0.9, 0.1, 0.12), collide=False)
        p.tube("metal", (-2.6, y + 1.82, -2.6), (-2.6, y + 1.05, -2.6), 0.03, n=5)
    p.cheese_rack(0.4, s.z0 + 0.35, 2.4)
    p.cheese_rack(3.0, s.z0 + 0.35, 1.8)
    # the byre (-x): an open lean-to on posts, stanchions, mangers, milking stools and pails
    bx0, bx1 = s.ox0 - 5.0, s.ox0 - 0.05
    lean_to(p, bx0, -D / 2, bx1, D / 2, 2.6, 3.2, high="right", role="plank", posts=((0, 0), (0, 1)))
    for k in range(3):
        zz = -2.8 + k * 2.0
        with p.fitting("stanchion"):
            for dz in (-0.2, 0.2):
                p.box("timber", (bx0 + 0.9, 0.7, zz + dz), (0.1, 1.4, 0.1))
            p.box("timber", (bx0 + 0.9, 1.35, zz), (0.12, 0.1, 0.6), collide=False)
        p.trough(bx0 + 0.45, zz, 1.2, ry=PI / 2, y=0.0, liquid=False)
        p.box("leaf", (bx0 + 0.45, 0.48, zz), (0.16, 0.06, 0.9), collide=False)
    p.box("straw", ((bx0 + bx1) / 2 - 0.6, 0.03, 0.0), (3.0, 0.05, D - 1.0), collide=False)
    for i in range(2):
        p.cyl("plank", bx0 + 2.0, 0.0, -2.3 + i * 2.0, 0.16, 0.35, n=8)
        p.cyl("bronze", bx0 + 2.4, 0.0, -2.0 + i * 2.0, 0.16, 0.32, r_top=0.18, n=10)
    p.room("byre", bx0, -D / 2, bx1, D / 2, 0.0, 2.6, enclosed=False, fixtures=1)
    # the duck-and-hen yard (+x): a railed yard with the pond and the coops
    yx0, yx1 = s.ox1 + 0.4, s.ox1 + 5.2
    p.pen(yx0, -D / 2 + 0.2, yx1, D / 2 - 0.2, y=0.0, gate_side="front", gate_w=1.2)
    p.pit(yx0 + 2.6, -2.2, 2.6, 2.0, 0.3, y=0.0, role="trim")
    p.coop(yx0 + 1.0, 1.4, ry=PI / 2)
    p.coop(yx0 + 3.6, 2.0, ry=-PI / 2)
    p.trough(yx0 + 2.4, 0.2, 1.2, y=0.0, liquid=False)
    p.room("duck_yard", yx0, -D / 2 + 0.2, yx1, D / 2 - 0.2, 0.0, 2.0, enclosed=False, fixtures=0)
    zj_finish(p, s, doors=[(-1.5, s.oz1, 0.0, p.style.door_w), (s.ox0, 1.6, -PI / 2, p.style.door_w)])
    return p


def zj_orchard() -> Piece:
    p = new("zj_orchard", ZJ, "Zeijani orchard terrace and packing shed", note="ZT_TRADES orchardmen gap 'an orchard'")
    p.io = io(ZJ, "orchardmen", ["water", "manure"], ["figs", "pomegranates", "dried_figs", "fruit_must"], "drying_rack")
    W, D, cz = 10.0, 6.0, -4.0
    s = K.build_shell(p, W, D, cz=cz, roof="flat", room_name="packing_shed", fixtures=2,
                      front=[Opening(-2.6, kind="door"), Opening(1.8, kind="arch", w=2.4, h=2.5, arch="flat", inside=1.4)])
    y = p.y0
    # packing shed: crates in by the arch -> sorting table -> press -> racks -> jars and crates out
    p.crates(2.6, s.z0 + 0.5, 4, s=0.5)
    p.table(-0.4, s.z0 + 1.0, 2.0, 0.8, 0.85)
    lever_press(p, -3.0, s.z0 + 1.0, ry=0.0, basket_role="plank")
    drying_trays(p, s.x1 - 0.6, -3.6, ry=PI / 2, w=1.6, d=0.7, goods="cap")
    for i in range(3):
        olla(p, s.x0 + 0.5, cz + 0.4 + i * 0.75, y=y, h=0.95)
    # the roof as a drying terrace, a ladder up the side wall
    rt = s.top + 0.25
    for xx in (-2.4, 1.6):
        drying_trays(p, xx, cz, ry=0.0, w=2.2, d=0.8, y=rt, goods="cap")
    p.ladder(s.ox1 + 0.35, cz + 1.0, 0.0, rt + 1.0, ry=PI / 2, w=0.5)
    # the terrace: low tuff walls (an entrance gap on the street), six fruit trees, the channel from the cistern jar
    ox0, ox1, oz0, oz1 = -7.0, 7.0, s.oz1 + 0.2, 8.0
    wt = 0.4
    for (a, b) in (((ox0, oz1), (-1.0, oz1)), ((1.0, oz1), (ox1, oz1))):
        p.box("wall", ((a[0] + b[0]) / 2, 0.45, oz1 - wt / 2), (b[0] - a[0], 0.9, wt))
        p.box("pol", ((a[0] + b[0]) / 2, 0.95, oz1 - wt / 2), (b[0] - a[0] + 0.06, 0.1, wt + 0.06), collide=False)
    for xx in (ox0 + wt / 2, ox1 - wt / 2):
        p.box("wall", (xx, 0.45, (oz0 + oz1 - wt) / 2), (wt, 0.9, oz1 - wt - oz0))
        p.box("pol", (xx, 0.95, (oz0 + oz1 - wt) / 2), (wt + 0.06, 0.1, oz1 - wt - oz0), collide=False)
    k = 0
    for zz in (oz0 + 1.6, oz0 + 4.6):
        for xx in (-4.6, 0.0, 4.6):
            if xx == 0.0 and zz > oz0 + 3:
                continue
            tree(p, xx, zz, h=3.4, r=1.25, fruit="band" if k % 2 else "pol", seed=k)
            p.cyl("earth", xx, 0.0, zz, 0.9, 0.08, n=12, collide=False)
            k += 1
    tree(p, 2.6, oz0 + 4.8, h=3.0, r=1.1, fruit="band", seed=9)
    olla(p, ox0 + 1.0, oz0 + 0.7, h=1.3)
    p.box("trim", (-2.3, 0.05, oz0 + 0.7), (8.6, 0.1, 0.3), collide=False)
    p.box("liquid", (-2.3, 0.105, oz0 + 0.7), (8.6, 0.01, 0.16), collide=False)
    p.ladder(-4.0, oz0 + 2.3, 0.0, 2.8, ry=0.3)
    p.room("orchard", ox0 + wt, oz0, ox1 - wt, oz1 - wt, 0.0, 3.5, enclosed=False, fixtures=0)
    zj_finish(p, s, doors=[(-2.6, s.oz1, 0.0, p.style.door_w)])
    return p


# ----------------------------------------------------------------------------------------------------------------------
# PYLON
# ----------------------------------------------------------------------------------------------------------------------
def py_canopy(p: Piece, x0, x1, z_face, depth, y, t=0.28):
    """The orange cantilevered slab canopy over a pylon front, with its two gunmetal stays."""
    p.box("trim", ((x0 + x1) / 2, y + t / 2, z_face + depth / 2), (x1 - x0, t, depth))
    for xx in (x0 + 0.4, x1 - 0.4):
        p.tube("gun", (xx, y + 1.2, z_face + 0.05), (xx, y + t, z_face + depth - 0.15), 0.03, n=5)


def plan_chest(p: Piece, x, z, ry=0.0, w=1.6, d=1.1, y=None):
    """A flat-file plan chest: a low cabinet of wide shallow drawers with brass pulls."""
    y = p.y0 if y is None else y
    at = local(x, z, ry)
    with p.fitting("plan chest"):
        p.box("gun", at(0, y + 0.5, 0), (w, 1.0, d), ry=ry, chamfer=True)
        for k in range(5):
            yy = y + 0.14 + k * 0.18
            p.box("gun", at(0, yy, d / 2 + 0.006), (w - 0.1, 0.02, 0.012), ry=ry, collide=False)
            p.box("brass", at(0, yy + 0.08, d / 2 + 0.02), (0.22, 0.03, 0.03), ry=ry, collide=False)
        p.box("panelw", at(0, y + 1.01, 0), (w + 0.04, 0.02, d + 0.04), ry=ry, collide=False)


def gear(p: Piece, c, r, axis="z", th=0.03, teeth=12, role="brass"):
    """A brass gear wheel (disc, hub and teeth) facing along `axis`."""
    R = K.rot_x(PI / 2) if axis == "z" else (K.rot_z(PI / 2) if axis == "x" else np.eye(3))
    p.mb.add_cylinder(role, r, r, th, n_seg=max(10, teeth), center=c, rot=R)
    for k in range(teeth):
        a = TAU * k / teeth
        if axis == "z":
            off = (math.cos(a) * (r + 0.012), math.sin(a) * (r + 0.012), 0)
            p.box(role, (c[0] + off[0], c[1] + off[1], c[2]), (0.025, 0.025, th), rot=K.rot_z(a), collide=False)
        else:
            off = (0, math.sin(a) * (r + 0.012), math.cos(a) * (r + 0.012))
            p.box(role, (c[0], c[1] + off[1], c[2] + off[2]), (th, 0.025, 0.025), rot=K.rot_x(-a), collide=False)


TAU = 2 * PI


def pyl_folio_vault() -> Piece:
    p = Piece("pyl_folio_vault", style(PY, batter=0.0, wall_t=0.6), "folio_vault",
              f"{SRC[PY]}: pyl_folio_vault -- {PLAN} 'Salvagers' Guild Hall & Blueprint Folio Vault (Rulings #100 & #113 "
              "permanent pylon ferrocrete schematics: the #2 blueprint heist target)'",
              name="Pylon Blueprint Folio Vault", family="folio_vault", types=["folio_vault", "archive", "heist_target"],
              wealth=0.75)
    add_mats(p)
    p.io = io(PY, "guild officers and clerks", ["blueprint_folios", "copy_fees", "licence_seals"],
              ["licensed_copies", "folio_loans", "registry_entries"], "copy_table",
              ruling="Rulings #100 (architectural folio purchase gate) & #113 (blueprint burglary, Quiet-Copy seizure); "
                     f"{PLAN} Pylon 'Blueprint Folio Vault'", heistTarget="#2")
    W, D, t, H = 13.0, 15.0, 0.6, 5.2
    ox0, ox1, oz0, oz1 = -W / 2, W / 2, -D / 2, D / 2
    p.ground_slab(ox0 - 0.2, oz0 - 0.2, ox1 + 0.2, oz1 + 0.2, h=0.25)
    y = p.y0
    win = dict(kind="window", w=0.55, h=1.5, sill=2.3, arch="round", grille=True)
    ix0, iz0, ix1, iz1 = walls(p, ox0, oz0, ox1, oz1, H, t=t,
                               sides={"front": [Opening(0.0, kind="door", w=1.6, h=2.6, arch="round", style="iron", pair=False),
                                                Opening(-3.6, **win), Opening(3.6, **win)],
                                      "left": [Opening(5.6, **win), Opening(3.8, **win)],
                                      "right": [Opening(-5.6, **win), Opening(-3.8, **win)]})
    ytop = y + H
    crown = seg_vault(p, ox0, oz0, ox1, oz1, ytop, 2.2, axis="z", t=0.3)
    p.band(ox0, oz0, ox1, oz1, ytop - 0.55, 0.32)
    # strong wall between registry and vault, the locked strong door
    zp = 2.4
    part_x(p, zp, ix0, ix1, H - 0.02, t=0.6, role="wall",
           doors=[(0.0, dict(kind="door", w=1.2, h=2.4, approach=1.3, inside=1.8, style="iron", arch="round"))])
    p.room("registry_hall", ix0, zp + 0.3, ix1, iz1, y, ytop - 0.05, fixtures=2)
    p.room("vault", ix0, iz0, ix1, zp - 0.3, y, ytop - 0.05, fixtures=2)
    # registry: the clerks' wicket counters (grilled) either side of the gangway, desk, pigeonholes, guard bench
    for sx in (-1, 1):
        p.counter(sx * 3.4, 4.4, 4.0, 0.6, 1.05, grille=True, grille_h=1.0)
    p.desk(-3.6, 3.3, 1.4, 0.7)
    p.pigeonholes(-4.4, zp + 0.55, 1.6, 1.4)
    p.bench(3.6, 3.2, 1.8, 0.42, 0.45, back=True)
    p.strongbox(5.3, zp + 0.7, s=0.6)
    # vault: plan chests in two rows either side of the aisle, folio racks on the walls, the copy table
    for zz in (-0.9, -3.3):
        for sx in (-1, 1):
            plan_chest(p, sx * 2.7, zz, ry=0.0, w=2.2, d=1.1)
    for zz in (-5.0, -1.6):
        p.shelves(ix0 + 0.25, zz, 2.6, 0.4, 2.4, ry=PI / 2, goods="ledgers", n=6)
        p.shelves(ix1 - 0.25, zz, 2.6, 0.4, 2.4, ry=-PI / 2, goods="ledgers", n=6)
    with p.fitting("copy table"):
        p.table(0.0, iz0 + 1.4, 2.4, 1.1, 0.9)
        p.box("paper" if False else "panelw", (0.0, y + 0.91, iz0 + 1.4), (1.6, 0.01, 0.8), collide=False)
        p.cyl("brass", 0.9, y + 0.9, iz0 + 1.2, 0.12, 0.35, r_top=0.06, n=8, collide=False)
    p.bench(0.0, iz0 + 0.55, 1.6, 0.36, 0.5)
    for sx in (-1, 1):
        p.strongbox(sx * 5.2, iz0 + 0.7, s=0.7)
    # neo-Ancient dress: the orange slab canopy over the door, orange pilaster strips, a hex-grille lunette
    py_canopy(p, -2.2, 2.2, oz1, 1.8, y + 3.75)
    for sx in (-1, 1):
        p.box("trim", (sx * 1.35, y + 1.6, oz1 + 0.03), (0.22, 3.2, 0.06), collide=False)
        for xx in (sx * (W / 2 - 0.25),):
            p.box("trim", (xx, y + (H - 0.6) / 2, oz1 + 0.03), (0.3, H - 0.6, 0.06), collide=False)
    p.lathe("gun", [(0.6, 0.0), (0.62, 0.0)], 0.0, 0.0, 0.0, n=4) if False else None
    _ = crown
    p.io["keptLocked"] = "the vault's iron strong door (registry hall -> vault): kept locked by the sim (a walkable portal here; the walk-in test keeps locked leaves shut)"
    return p


def pyl_clockwork_bench() -> Piece:
    p = new("pyl_clockwork_bench", PY, "Pylon clockwork and optics bench",
            note=f"{PLAN} Pylon 'Workshop I/O: clockwork-and-optics-bench'")
    p.io = io(PY, "smiths and craftsmen", ["brass_sheet", "steel_wire", "salvaged_gears", "glass_blanks", "abrasive"],
              ["clockwork", "regulators", "lenses", "optical_instruments"], "clockwork_bench",
              ruling=f"{PLAN} Pylon 'Workshop I/O: clockwork-and-optics-bench'")
    W, D = 12.0, 9.0
    t = p.style.wall_t
    ix0, iz0 = -W / 2 + t, -D / 2 + t
    s = K.build_shell(p, W, D, storeys=2, roof="flat", room_name="clock_shop", fixtures=2,
                      front=[Opening(-2.6, kind="door", style="iron"),
                             Opening(1.8, kind="window", w=3.0, h=1.6, sill=0.9, arch="flat")],
                      stair={"x": ix0 + 0.55, "z": iz0 + 0.05, "dir": "+z", "w": 1.0})
    y = p.y0
    f1 = s.floors[1]
    for r in p.rooms:
        if r["name"] == "clock_shop_1":
            r["name"] = "optics_room"
    # ground floor, in process order: brass stock -> wheel-cutting engine -> treadle lathe -> assembly benches ->
    # finished clocks -> the counter at the display window
    p.rack(s.x1 - 0.3, s.z0 + 1.3, 1.6, 1.9, ry=-PI / 2, hangs=None, n=4)
    for i in range(4):
        p.box("brass", (s.x1 - 0.3, y + 0.95 + i * 0.25, s.z0 + 1.3), (0.06, 0.02, 1.4), collide=False)
    with p.fitting("wheel-cutting engine"):
        p.table(2.8, s.z0 + 0.6, 1.4, 0.7, 0.9)
        gear(p, (2.6, y + 1.25, s.z0 + 0.6), 0.32, axis="z", teeth=16)
        p.box("gun", (3.2, y + 1.05, s.z0 + 0.6), (0.3, 0.3, 0.3), collide=False)
    with p.fitting("treadle lathe"):
        p.box("gun", (0.2, y + 0.9, s.z0 + 0.55), (1.8, 0.14, 0.3), chamfer=True)
        for sx in (-0.8, 0.8):
            p.box("gun", (0.2 + sx, y + 0.45, s.z0 + 0.55), (0.1, 0.9, 0.3), collide=False)
        p.mb.add_torus("gun", 0.32, 0.04, n_maj=16, n_min=5, axis="x", offset=(-0.4, y + 0.42, s.z0 + 0.55))
        p.box("plank", (-0.2, y + 0.1, s.z0 + 0.95), (0.6, 0.04, 0.3), collide=False)
        p.box("brass", (0.6, y + 1.05, s.z0 + 0.55), (0.2, 0.16, 0.16), collide=False)
    for zz in (-0.8, 1.0):
        with p.fitting("assembly bench"):
            p.table(1.9, zz, 2.4, 0.75, 0.9)
            p.box("gun", (1.0, y + 0.98, zz - 0.25), (0.14, 0.14, 0.18), collide=False)
            for k in range(3):
                gear(p, (1.8 + k * 0.4, y + 0.92, zz + 0.1), 0.06 + 0.03 * k, axis="y", th=0.02, teeth=8)
    p.pigeonholes(s.x1 - 0.3, 0.6, 1.4, 1.2, ry=-PI / 2)
    p.shelves(-0.6, s.z1 - 0.25, 1.6, 0.4, 1.8, ry=PI, goods="jars", n=4)
    with p.fitting("tall case clock"):
        p.box("plank", (-1.8, y + 1.0, s.z0 + 0.3), (0.5, 2.0, 0.35), chamfer=True)
        p.cyl("panelw", -1.8, y + 1.75, s.z0 + 0.48, 0.17, 0.01, n=14, collide=False)
    p.counter(2.6, s.z1 - 1.1, 2.6, 0.6, 1.0)
    # optics room above: grinding laps, polishing bench, the collimation tube at the front window, lens racks
    for xx in (0.2, 2.6):
        with p.fitting("grinding lap"):
            p.table(xx, s.z0 + 0.6, 1.6, 0.8, 0.9, y=f1)
            p.cyl("gun", xx, f1 + 0.9, s.z0 + 0.6, 0.05, 0.25, n=6, collide=False)
            p.cyl("brass", xx, f1 + 1.15, s.z0 + 0.6, 0.28, 0.04, n=18, collide=False)
    with p.fitting("collimation tube"):
        for sx in (-0.4, 0.4):
            p.tube("gun", (2.0 + sx, f1, 1.3), (2.0, f1 + 1.2, 1.3), 0.025, n=4)
        p.mb.add_cylinder("brass", 0.12, 0.09, 2.4, n_seg=12, center=(2.0, f1 + 1.3, 2.0), rot=K.rot_x(PI / 2 - 0.08))
    p.shelves(s.x1 - 0.25, 0.6, 2.0, 0.35, 1.8, ry=-PI / 2, goods="jars", n=5, y=f1)
    p.desk(-1.6, s.z1 - 1.0, 1.3, 0.65, ry=PI, y=f1)
    # neo-Ancient dress: the orange slab canopy over the shop front, a brass clock face, a roof tank on legs
    py_canopy(p, -4.6, 4.6, s.oz1, 2.2, y + s.floors[1] - y - 0.42)
    cf = (-0.4, y + s.floors[1] - y + 1.3, s.oz1 + 0.04)
    p.mb.add_cylinder("brass", 0.42, 0.42, 0.06, n_seg=20, center=cf, rot=K.rot_x(PI / 2))
    p.mb.add_cylinder("panelw", 0.36, 0.36, 0.08, n_seg=20, center=cf, rot=K.rot_x(PI / 2))
    p.box("gun", (cf[0], cf[1] + 0.12, cf[2] + 0.05), (0.03, 0.26, 0.02), collide=False)
    p.box("gun", (cf[0] + 0.1, cf[1] - 0.04, cf[2] + 0.05), (0.2, 0.03, 0.02), rot=K.rot_z(-0.5), collide=False)
    rt = s.top + 0.25
    for sx in (-0.6, 0.6):
        for sz in (-0.6, 0.6):
            p.box("gun", (3.6 + sx, rt + 0.5, -2.2 + sz), (0.1, 1.0, 0.1), collide=False)
    p.cyl("rust", 3.6, rt + 1.0, -2.2, 0.85, 1.6, n=14)
    p.lathe("rust", [(0.86, 0.0), (0.4, 0.35), (0.0, 0.42)], 3.6, rt + 2.6, -2.2, n=14)
    return p


def pyl_nonferrous_foundry() -> Piece:
    p = new("pyl_nonferrous_foundry", PY, "Pylon nonferrous foundry",
            note=f"{PLAN} Pylon 'Workshop I/O: nonferrous-foundry (fed by 875,1015 tin outpost; imports clay/bricks from Iziz)'")
    p.io = io(PY, "smiths and craftsmen", ["copper_scrap", "tin_ingots", "zinc", "fireclay_crucibles", "moulding_sand",
                                         "coal"], ["bronze_castings", "brass_fittings", "bells", "pipe"], "crucible_furnace",
              ruling=f"{PLAN} Pylon 'Workshop I/O: nonferrous-foundry (fed by 875,1015 tin outpost; imports clay/bricks "
                     "from Iziz)'")
    W, D, cz, H = 16.0, 11.0, -2.0, 6.0
    ox0, ox1, oz0, oz1 = -W / 2, W / 2, cz - D / 2, cz + D / 2
    p.ground_slab(ox0 - 0.15, oz0 - 0.15, ox1 + 0.15, oz1 + 0.15)
    y = p.y0
    t = p.style.wall_t
    win = dict(kind="window", w=0.9, h=1.4, sill=3.2, grille=True)
    ix0, iz0, ix1, iz1 = walls(p, ox0, oz0, ox1, oz1, H,
                               sides={"front": [Opening(-2.0, kind="gate", w=3.6, h=3.6, arch="round", style="iron"),
                                                Opening(-6.1, kind="door", style="iron", approach=2.4, inside=1.4),
                                                Opening(2.2, **win), Opening(5.6, **win)],
                                      "back": [Opening(-4.0, **win), Opening(0.0, **win), Opening(4.0, **win)],
                                      "left": [Opening(0.0, **win)], "right": [Opening(0.0, **win)]})
    ytop = y + H
    seg_vault(p, ox0, oz0, ox1, oz1, ytop, 2.4, axis="x", t=0.3)
    p.band(ox0, oz0, ox1, oz1, ytop - 0.5, 0.32)
    p.room("casting_floor", ix0, iz0, ix1, iz1, y, ytop - 0.05, fixtures=3)
    # the tally office (front left, its own street door): partitions and its own ceiling slab
    ofx, ofz = -4.2, cz + 1.6
    oh = 3.0
    part_x(p, ofz, ix0, ofx, oh, doors=[(-5.0, dict(kind="door", w=1.0, approach=1.3, inside=1.2, out=-1))])
    part_z(p, ofx, ofz, iz1, oh)
    p.box("roof", ((ofx + ix0) / 2, y + oh + 0.1, (ofz + iz1) / 2), (ofx - ix0 + 0.2, 0.2, iz1 - ofz + 0.2))
    p.room("tally_office", ix0, ofz + 0.1, ofx - 0.1, iz1, y, y + oh - 0.02, fixtures=1)
    p.desk(ix0 + 0.6, ofz + 0.8, 1.2, 0.6, ry=PI / 2)
    with p.fitting("assay scales"):
        p.table(ix0 + 0.4, 2.4, 1.2, 0.6, ry=PI / 2)
        p.box("brass", (ix0 + 0.4, y + 0.82, 2.4), (0.2, 0.12, 0.6), collide=False)
    p.shelves(ofx - 0.35, 2.6, 0.8, 0.4, 1.8, ry=-PI / 2, goods="ledgers", n=4)
    # process order: ingots and scrap by the gate -> crucible furnace (its flue to the stacks) -> crucible pit ->
    # moulding-sand beds under the crane -> fettling bench and grinding wheel -> castings rack
    for i in range(4):
        p.box("copper", (6.6, y + 0.1 + i * 0.14, iz1 - 1.0), (1.2, 0.12, 0.5), ry=0.06 * (i % 2), collide=(i == 0))
    p.crates(6.4, iz1 - 2.2, 2, s=0.55)
    p.furnace(-5.4, iz0 + 1.0, w=2.0, d=1.5, h=1.6, role="trim", flue=False)      # its rust stack below
    p.box("rust", (-5.4, y + 2.8, iz0 + 0.3), (0.6, 0.6, 0.6), collide=False)
    p.box("rust", (-5.4, y + 2.8, oz0 - 0.2), (0.5, 0.5, t + 0.8), collide=False)
    with p.fitting("crucible pit"):
        p.cyl("trim", -3.0, y, iz0 + 0.95, 0.75, 0.55, n=14)
        p.cyl("earth", -3.0, y + 0.55, iz0 + 0.95, 0.42, 0.3, r_top=0.36, n=12, collide=False)
        p.tube("gun", (-3.5, y + 0.8, iz0 + 0.95), (-2.5, y + 0.8, iz0 + 0.95), 0.03, n=5)
    for (bx, bz) in ((-0.8, cz - 1.2), (1.6, cz - 1.2), (-0.8, cz - 3.4)):
        with p.fitting("moulding bed"):
            p.box("trim", (bx, y + 0.2, bz), (2.0, 0.4, 1.6))
            p.box("sand", (bx, y + 0.405, bz), (1.8, 0.01, 1.4), collide=False)
            for k in range(2):
                p.box("gun", (bx - 0.45 + k * 0.9, y + 0.52, bz), (0.7, 0.22, 0.9), chamfer=True, collide=False)
    p.table(5.6, iz0 + 0.6, 2.0, 0.8, 0.9)
    with p.fitting("grinding wheel"):
        p.box("gun", (3.4, y + 0.45, iz0 + 0.6), (0.5, 0.9, 0.4))
        p.mb.add_cylinder("trim", 0.36, 0.36, 0.1, n_seg=16, center=(3.4, y + 1.1, iz0 + 0.6), rot=K.rot_z(PI / 2))
    with p.fitting("castings rack"):
        p.rack(ix1 - 0.5, cz - 1.9, 2.4, 2.0, ry=PI / 2, n=3)
        p.lathe("bronze", [(0.0, 0.0), (0.34, 0.0), (0.3, 0.12), (0.22, 0.45), (0.12, 0.55), (0.0, 0.58)], ix1 - 1.3,
                y, cz - 2.6, n=14)
        for k in range(3):
            p.mb.add_cylinder("copper", 0.08, 0.08, 1.6, n_seg=10, center=(ix1 - 1.4, y + 0.1 + k * 0.17, cz - 1.3),
                              rot=K.rot_x(PI / 2))
    # the travelling crane: runway beams on corbels along the long walls, the bridge, the trolley and the hook
    ry_ = y + 4.4
    for zz in (iz0 + 0.25, iz1 - 0.25):
        p.box("gun", (0.0, ry_, zz), (ix1 - ix0 - 0.1, 0.36, 0.24), collide=False)
        for xx in (-6.0, -2.0, 2.0, 6.0):
            p.box("trim", (xx, ry_ - 0.4, zz + (0.12 if zz < cz else -0.12)), (0.4, 0.5, 0.5), collide=False)
    bxr = -2.4
    p.box("rust", (bxr, ry_ + 0.32, cz), (0.4, 0.3, iz1 - iz0 - 0.2), collide=False)
    p.box("gun", (bxr, ry_ + 0.1, cz - 1.6), (0.7, 0.3, 0.7), collide=False)
    p.tube("metal", (bxr, ry_ - 0.05, cz - 1.6), (bxr, y + 2.6, cz - 1.6), 0.015, n=4)
    p.mb.add_torus("metal", 0.12, 0.025, n_maj=10, n_min=4, axis="z", offset=(bxr, y + 2.5, cz - 1.6))
    # the stacks behind (rusted tubes, the pylon smelter's), the scrap-and-ingot yard in front
    for (xx, hh) in ((-5.4, 13.0), (-2.6, 10.5)):
        p.cyl("rust", xx, 0.0, oz0 - 1.0, 0.65, hh, n=14)
        for yy in (hh * 0.5, hh * 0.8):
            p.cyl("gun", xx, yy, oz0 - 1.0, 0.72, 0.22, n=14, collide=False)
        p.box("gun", (xx, 6.0, oz0 - 0.5), (0.2, 0.2, 1.1), collide=False)
    p.box("rust", (-4.0, 2.8, oz0 - 0.95), (2.8, 0.5, 0.5), collide=False)
    for (hx, hz, n) in ((-6.2, oz1 + 1.6, 7), (-4.2, oz1 + 2.6, 6)):
        with p.fitting("scrap heap"):
            for k in range(n):
                a = k * 2.4
                p.box("copper" if k % 2 else "rust", (hx + 0.5 * math.cos(a), 0.12 + 0.12 * (k % 3), hz + 0.45 * math.sin(a)),
                      (0.9, 0.1, 0.5), ry=a, chamfer=True, collide=(k == 0))
    for i in range(3):
        p.box("brass", (5.6, 0.07 + i * 0.12, oz1 + 1.8), (1.0, 0.1, 0.45), ry=0.1 * i, collide=(i == 0))
    p.room("ingot_yard", ox0, oz1, ox1, oz1 + 4.0, 0.0, 3.0, enclosed=False, fixtures=0)
    py_canopy(p, -7.6, -4.6, oz1, 1.4, y + 2.95)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# TALIA
# ----------------------------------------------------------------------------------------------------------------------
def tal_powder_mill() -> Piece:
    p = new("tal_powder_mill", TA, "Talian nitre works and gunpowder mill",
            note=f"{PLAN} Talia 'Workshop I/O: nitre-works & gunpowder-mill'")
    p.io = io(TA, "industrial workers", ["nitre_earth", "wood_ash", "sulphur", "charcoal", "firewood", "water"],
              ["saltpetre", "gunpowder"], "incorporating_mill",
              ruling=f"{PLAN} Talia 'Workshop I/O: nitre-works & gunpowder-mill, hydro-sawmill/stampmill on pass gorges'")
    st = p.style
    # the refinery block (main door first): refinery and the corning-and-drying room
    s = K.build_shell(p, 10.0, 7.0, cx=-6.0, cz=-4.4, roof="hip", room_name="refinery", fixtures=2,
                      front=[Opening(-2.0, kind="door"), Opening(3.0, kind="door")])
    y = p.y0
    hgt = s.top - y - 0.02
    part_z(p, -5.0, s.z0, s.z1, hgt, doors=[(-3.4, dict(kind="door", w=1.0, approach=1.2, inside=1.2, out=-1))])
    p.rooms = [r for r in p.rooms if r["name"] != "refinery"]
    p.room("refinery", s.x0, s.z0, -5.1, s.z1, y, s.top - 0.02, fixtures=2)
    p.room("corning_room", -4.9, s.z0, s.x1, s.z1, y, s.top - 0.02, fixtures=1)
    # refinery: leached liquor -> boiling coppers over their furnace bench -> crystallising troughs -> saltpetre sacks
    with p.fitting("copper bench"):
        p.box("trim", (-8.0, y + 0.45, s.z0 + 0.75), (4.2, 0.9, 1.3))
        for xx in (-9.1, -6.9):
            p.cyl("copper", xx, y + 0.9, s.z0 + 0.75, 0.5, 0.45, r_top=0.56, n=14, collide=False)
            p.cyl("liquid", xx, y + 1.3, s.z0 + 0.75, 0.48, 0.02, n=14, collide=False)
            p.box("liquid", (xx, y + 0.4, s.z0 + 1.41), (0.45, 0.35, 0.02), collide=False)
        p.box("trim", (-8.0, y + 2.0, s.z0 + 0.35), (0.5, 4.0, 0.5), collide=False)
    p.box("trim", (-8.0, s.top + 1.2, s.z0 + 0.35), (0.5, 3.2, 0.5))
    for zz in (-4.9, -3.7):
        p.pit(-9.3, zz, 2.0, 0.9, 0.55, role="plank")
    p.sacks(-6.6, s.z1 - 1.2, 4)
    # corning room: the corning sieve frame -> drying stove -> powder kegs
    with p.fitting("corning frame"):
        p.table(-3.2, s.z0 + 0.8, 2.0, 1.0, 0.85)
        for i in range(3):
            p.cyl("plank", -3.8 + i * 0.6, y + 0.85, s.z0 + 0.8, 0.24, 0.08, n=12, collide=False)
    p.hearth(-1.8, -3.0, 1.0, 0.8, ry=-PI / 2, hood=False)
    for i in range(4):
        p.barrel(-4.55 + (i % 2) * 0.58, s.z1 - 0.5 - (i // 2) * 0.6, r=0.26, h=0.6)
    # the nitre beds (open shed behind, right): long heaps crusted white, the leaching vats
    lean_to(p, 0.8, -8.0, 11.2, -5.0, 2.6, 3.3, high="back", role="roof")
    for xx in (2.6, 5.6):
        with p.fitting("nitre bed"):
            p.lathe("earth", [(0.0, 0.0), (1.1, 0.0), (0.7, 0.6), (0.0, 0.75)], xx, 0.0, -6.6, n=10)
            p.lathe("nitre", [(0.7, 0.6), (0.4, 0.72), (0.0, 0.76)], xx, 0.0, -6.6, n=10)
    for xx in (8.2, 9.6):
        p.vat(xx, -6.5, 0.5, 0.9, y=0.0)
    p.room("nitre_beds", 0.8, -8.0, 11.2, -5.0, 0.0, 2.6, enclosed=False, fixtures=1)
    # the incorporating mill: an open tile-roofed shed on piers, edge runners turned by a mule sweep, the blast wall
    mx, mz = 4.6, 0.6
    for (px_, pz_) in ((mx - 3.0, mz - 3.0), (mx + 3.0, mz - 3.0), (mx - 3.0, mz + 3.0), (mx + 3.0, mz + 3.0)):
        p.pillar(px_, pz_, 3.2, r=0.22, y0=0.0, role="trim", square=True)
    for (a, b) in (((mx - 3.2, mz - 3.0), (mx + 3.2, mz - 3.0)), ((mx - 3.2, mz + 3.0), (mx + 3.2, mz + 3.0))):
        p.box("timber", ((a[0] + b[0]) / 2, 3.32, a[1]), (6.6, 0.24, 0.3))
    for xx in (mx - 3.0, mx + 3.0):
        p.box("timber", (xx, 3.32, mz), (0.3, 0.24, 5.7))
    p.roof_gable(mx - 3.25, mz - 3.25, mx + 3.25, mz + 3.25, 3.44, axis="x", overhang=0.4, fill=(False, False),
                 ceiling_role=None, wall_t=0.06)
    with p.fitting("edge runners"):
        p.cyl("trim", mx, 0.0, mz, 1.5, 0.45, n=20)
        p.cyl("nitre", mx, 0.45, mz, 1.25, 0.02, n=20, collide=False)
        p.cyl("timber", mx, 0.45, mz, 0.12, 2.6, n=8, collide=False)
        for s_ in (-1, 1):
            p.mb.add_cylinder("plinth", 0.62, 0.62, 0.3, n_seg=18, center=(mx + s_ * 0.6, 1.08, mz), rot=K.rot_z(PI / 2))
        p.tube("timber", (mx - 0.9, 1.08, mz), (mx + 0.9, 1.08, mz), 0.06, n=6)
        p.tube("timber", (mx, 1.4, mz), (mx, 1.25, mz + 3.2), 0.08, n=6)
    p.room("incorporating_mill", mx - 3.0, mz - 3.0, mx + 3.0, mz + 3.0, 0.0, 3.2, enclosed=False, fixtures=1)
    p.box("wall", (0.6, 1.4, mz), (0.6, 2.8, 6.4))
    p.box("trim", (0.6, 2.86, mz), (0.7, 0.12, 6.5), collide=False)
    # the magazine: a vaulted bunker, its locked iron door facing the mill
    mgx0, mgx1, mgz0, mgz1 = 8.2, 11.8, 4.4, 8.6
    p.ground_slab(mgx0 - 0.1, mgz0 - 0.1, mgx1 + 0.1, mgz1 + 0.1, h=0.25)
    ix0, iz0, ix1, iz1 = walls(p, mgx0, mgz0, mgx1, mgz1, 2.8, t=0.5,
                               sides={"left": [Opening(0.0, kind="door", w=1.1, style="iron", approach=2.0,
                                                       inside=1.2)]})
    p.roof_vault(mgx0, mgz0, mgx1, mgz1, 0.25 + 2.8, axis="z", t=0.3)
    for i in range(6):
        p.barrel(ix1 - 0.4 - (i % 3) * 0.62, iz0 + 0.45 + (i // 3) * 2.4, r=0.26, h=0.6, y=0.25)
    p.room("magazine", ix0, iz0, ix1, iz1, 0.25, 2.8, fixtures=1)
    # the compound wall (whitewash, orange coping) with the gate on the road
    p.compound_wall(-11.6, -8.6, 12.2, 9.2, 2.6, t=0.4, gates={"front": [Opening(-6.0, kind="gate", w=2.4)]})
    _ = st
    p.io["keptLocked"] = "the magazine's iron door: kept locked by the sim (a walkable portal here; the walk-in test keeps locked leaves shut)"
    return p


def tal_hydro_sawmill() -> Piece:
    p = new("tal_hydro_sawmill", TA, "Talian hydro-sawmill",
            note=f"{PLAN} Talia 'Workshop I/O: hydro-sawmill/stampmill on pass gorges'")
    p.io = io(TA, "industrial workers", ["logs"], ["sawn_planks", "beams", "sawdust"], "sash_saw", power="waterwheel",
              ruling=f"{PLAN} Talia 'Workshop I/O: hydro-sawmill/stampmill on pass gorges'")
    W, D = 17.0, 8.0
    s = K.build_shell(p, W, D, roof="gable", roof_axis="x", room_name="saw_hall", fixtures=3, storey_h=5.2,
                      front=[Opening(-3.0, kind="door")],
                      left=[Opening(0.0, kind="gate", w=2.6, h=3.0, approach=2.4, inside=1.8)],
                      right=[Opening(0.0, kind="gate", w=2.6, h=3.0, approach=2.4, inside=1.8)])
    y = p.y0
    # log carriage on rails along x (z = 0): logs in by the left gate -> carriage -> the sash saw -> planks out right
    for zz in (-0.45, 0.45):
        p.box("metal", (-1.0, y + 0.06, zz), (12.0, 0.1, 0.08), collide=False)
    for i in range(16):
        p.box("timber", (-6.8 + i * 0.78, y + 0.02, 0.0), (0.18, 0.04, 1.3), collide=False)
    with p.fitting("log carriage"):
        p.box("timber", (-1.6, y + 0.3, 0.0), (3.2, 0.2, 1.1))
        for xx in (-2.9, -0.3):
            p.box("timber", (xx, y + 0.55, 0.0), (0.16, 0.3, 1.1), collide=False)
        p.mb.add_cylinder("log", 0.32, 0.32, 4.4, n_seg=12, center=(-1.2, y + 0.75, 0.0), rot=K.rot_z(PI / 2))
    sx_ = 1.2
    with p.fitting("sash saw"):
        for zz in (-0.95, 0.95):
            p.box("timber", (sx_, y + 1.9, zz), (0.3, 3.8, 0.3))
        p.box("timber", (sx_, y + 3.85, 0.0), (0.36, 0.3, 2.3), collide=False)
        p.box("timber", (sx_, y + 0.2, 0.0), (0.4, 0.4, 2.3), collide=False)
        for yy in (1.2, 2.7):
            p.box("plank", (sx_, y + yy, 0.0), (0.14, 0.12, 1.5), collide=False)
        for zz in (-0.68, 0.68):
            p.box("plank", (sx_, y + 1.95, zz), (0.12, 1.6, 0.1), collide=False)
        p.box("metal", (sx_, y + 1.95, 0.0), (0.9, 1.5, 0.008), collide=False)
    # the crank on the wheel shaft (through the back wall from the wheel) and the pitman to the sash
    wx, wz, wr = sx_, s.oz0 - 1.3, 2.3
    ay = wr + 0.1
    p.mb.add_cylinder("timber", 0.14, 0.14, (s.oz0 - wz) + 3.0, n_seg=10, center=(wx, ay, (wz + s.oz0 + 3.0) / 2 - 0.0),
                      rot=K.rot_x(PI / 2))
    p.mb.add_cylinder("metal", 0.4, 0.4, 0.08, n_seg=16, center=(wx, ay, s.oz0 + 3.05), rot=K.rot_x(PI / 2))
    p.tube("metal", (wx + 0.3, ay, s.oz0 + 3.1), (sx_, y + 1.2, -0.4), 0.04, n=6)
    p.waterwheel(wx, wz, r=wr, w=1.2, axis="z", y=0.0)
    # the race: a stone-lined channel past the wheel, the head flume on trestles
    for zz in (wz - 1.0, wz + 1.0):
        p.box("trim", (0.0, 0.35, zz), (W + 4.0, 0.7, 0.3))
    p.box("liquid", (0.0, 0.32, wz), (W + 4.0, 0.02, 1.7), collide=False)
    p.box("plinth", (0.0, 0.15, wz), (W + 4.0, 0.3, 1.7), collide=False)
    # planks stacked to the right, the saw-filing bench on the front wall
    for zz in (-2.4, 2.3):
        with p.fitting("plank stack"):
            for k in range(6):
                p.box("sawn", (6.0, y + 0.1 + k * 0.08, zz), (2.4, 0.06, 1.1), collide=(k == 0))
            for k in range(3):
                p.box("timber", (6.0 - 1.0 + k * 1.0, y + 0.04, zz), (0.08, 0.08, 1.1), collide=False)
    with p.fitting("filing bench"):
        p.table(1.6, s.z1 - 0.6, 2.2, 0.7, 0.9)
        p.box("metal", (1.0, y + 0.98, s.z1 - 0.6), (0.2, 0.16, 0.14), collide=False)
        p.box("metal", (2.0, y + 0.92, s.z1 - 0.55), (1.1, 0.01, 0.12), collide=False)
    p.rack(-4.6, s.z0 + 0.4, 1.8, 1.9, hangs=None)
    # outside: the log deck on skids (left) and the plank yard (right)
    for zz in (-2.0, 2.0):
        p.box("timber", (s.ox0 - 2.4, 0.12, zz), (3.4, 0.24, 0.24))
    for k in range(5):
        lz = -2.6 + k * 0.62 if k < 3 else 1.0 + (k - 3) * 0.62
        p.mb.add_cylinder("log", 0.28, 0.28, 3.0, n_seg=10, center=(s.ox0 - 2.4, 0.52, lz + (0.0 if k < 3 else 0.6)),
                          rot=K.rot_z(PI / 2))
    for zz in (-2.2, 2.2):
        for k in range(5):
            p.box("sawn", (s.ox1 + 2.2, 0.1 + k * 0.08, zz), (2.4, 0.06, 1.0), collide=(k == 0))
    p.room("log_deck", s.ox0 - 4.2, -3.0, s.ox0, 3.0, 0.0, 2.5, enclosed=False, fixtures=0)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# DILIHAN
# ----------------------------------------------------------------------------------------------------------------------
def dl_monitor(p: Piece, xa, xb, zc, y_ridge, pitch, t=0.16, w=1.8, h=1.0):
    """The raised monitor (jack) roof along the ridge: louvred cheeks on posts and its own small gable roof."""
    y_s = y_ridge + t / math.cos(math.radians(pitch))
    y_low = y_s - (w / 2) * math.tan(math.radians(pitch))
    for xx in np.linspace(xa + 0.2, xb - 0.2, max(2, int((xb - xa) / 2.0) + 1)):
        for zz in (zc - w / 2, zc + w / 2):
            p.box("timber", (xx, (y_low + y_s + h) / 2, zz), (0.14, y_s + h - y_low, 0.14), collide=False)
    for zz in (zc - w / 2, zc + w / 2):
        for k in range(4):
            yy = y_s + 0.15 + k * (h - 0.25) / 3
            p.box("louvre", ((xa + xb) / 2, yy, zz), (xb - xa - 0.3, 0.04, 0.2), rot=K.rot_x(0.6 if zz > zc else -0.6),
                  collide=False)
    p.roof_gable(xa, zc - w / 2 - 0.08, xb, zc + w / 2 + 0.08, y_s + h, pitch=pitch, axis="x", overhang=0.3,
                 ceiling_role=None, wall_t=0.06, gable_t=0.12)


def dl_quoins(p: Piece, ox0, oz0, ox1, oz1, y0, y1):
    """Marble quoins at the four corners, long and short blocks alternating."""
    k = 0
    yy = y0
    while yy + 0.3 < y1:
        lng = 0.55 if k % 2 == 0 else 0.32
        for (cx_, cz_, sx, sz) in ((ox0, oz0, 1, 1), (ox1, oz0, -1, 1), (ox0, oz1, 1, -1), (ox1, oz1, -1, -1)):
            p.box("trim", (cx_ + sx * (lng / 2 - 0.02), yy + 0.15, cz_ - sz * 0.012), (lng, 0.28, 0.03), collide=False)
            p.box("trim", (cx_ - sx * 0.012, yy + 0.15, cz_ + sz * (lng / 2 - 0.02)), (0.03, 0.27, lng), collide=False)
        yy += 0.32
        k += 1


def dl_jali(p: Piece, x, y, z, w, h, ry=0.0):
    """A perforated brick breeze-screen panel set 2 cm proud of a wall face."""
    at = local(x, z, ry)
    p.box("wall_in", at(0, y + h / 2, 0.0), (w, h, 0.02), ry=ry, collide=False)
    nx, ny = max(2, int(w / 0.16)), max(2, int(h / 0.16))
    for i in range(nx + 1):
        p.box("trim", at(-w / 2 + w * i / nx, y + h / 2, 0.04), (0.035, h, 0.05), ry=ry, collide=False)
    for j in range(ny + 1):
        p.box("trim", at(0, y + h * j / ny, 0.04), (w, 0.035, 0.05), ry=ry, collide=False)
    p.box("trim", at(0, y - 0.04, 0.04), (w + 0.16, 0.08, 0.1), ry=ry, collide=False)
    p.box("trim", at(0, y + h + 0.04, 0.04), (w + 0.16, 0.08, 0.1), ry=ry, collide=False)


def dil_salt_pan_works() -> Piece:
    p = new("dil_salt_pan_works", DL, "Dilihan Cut Salt Lake pan works and penal camp", family="salt_works",
            types=["workshop", "salt_works", "penal_labor_site"],
            note="Cut Salt Lake (-1,608 m) potash/halite pans + penal camp (Rulings #55, #110); AS-05 Amber-Seal Salt-Pan "
                 "Bond Countinghouse")
    p.io = io(DL, "industrial workers", ["brine", "firewood", "convict_labour"], ["halite", "potash", "salt_cakes"],
              "salt_pan", ruling=f"Ruling #55 (Cut Salt Lake potash/halite); Ruling #110 (penal labour); {PLAN} Dilihan "
              "'Workshop I/O: potash/halite salt-pan works'", penal=True, bond="AS-05 Amber-Seal Salt-Pan Bond Countinghouse")
    st = p.style
    # the boiling house (main door first): pans over furnaces in a row, flues through the monitor roof
    s = K.build_shell(p, 12.0, 7.0, cx=-7.0, cz=-7.2, roof="gable", roof_axis="x", room_name="boiling_house", fixtures=2,
                      front=[Opening(0.0, kind="door")])
    y = p.y0
    for i, xx in enumerate((-10.6, -7.6, -4.6)):
        with p.fitting("boiling pan"):
            p.box("wall", (xx, y + 0.45, s.z0 + 0.9), (2.3, 0.9, 1.5))
            p.box("metal", (xx, y + 0.98, s.z0 + 0.9), (2.1, 0.16, 1.3))
            p.box("brine", (xx, y + 1.05, s.z0 + 0.9), (1.9, 0.02, 1.1), collide=False)
            p.box("liquid", (xx, y + 0.35, s.z0 + 1.66), (0.5, 0.4, 0.02), collide=False)
        p.box("wall", (xx, s.top + 1.0, s.z0 + 0.3), (0.5, 4.0, 0.5))
    p.pit(-10.6, -5.2, 1.8, 1.2, 0.7, role="trim")
    p.pit(-3.6, -5.2, 1.8, 1.2, 0.7, role="trim")
    p.sacks(-2.6, -7.4, 4)
    ry_ = p.roof_gable(s.ox0, s.oz0, s.ox1, s.oz1, s.top, axis="x") if False else None
    pitch = st.pitch_deg if st.pitch_deg > 5 else 33
    yr = s.top + (s.oz1 - s.oz0) / 2 * math.tan(math.radians(pitch))
    dl_monitor(p, s.ox0 + 1.4, s.ox1 - 1.4, (s.oz0 + s.oz1) / 2, yr, pitch)
    dl_quoins(p, s.ox0, s.oz0, s.ox1, s.oz1, y, s.top)
    _ = ry_
    # the salt store and the Amber-Seal tally office
    s2 = K.build_shell(p, 8.0, 7.0, cx=7.5, cz=-7.2, roof="flat", room_name="salt_store", fixtures=1,
                       front=[Opening(-2.0, kind="gate", w=2.0, h=2.6, arch="flat"), Opening(2.4, kind="door")])
    hgt = s2.top - p.y0 - 0.02
    part_z(p, 8.8, s2.z0, s2.z1, hgt)
    p.rooms = [r for r in p.rooms if r["name"] != "salt_store"]
    p.room("salt_store", s2.x0, s2.z0, 8.7, s2.z1, y, s2.top - 0.02, fixtures=1)
    p.room("tally_office", 8.9, s2.z0, s2.x1, s2.z1, y, s2.top - 0.02, fixtures=1)
    for i in range(3):
        for j in range(2):
            with p.fitting("salt cakes"):
                for k in range(3):
                    p.box("salt", (4.5 + i * 1.2, y + 0.18 + k * 0.32, -9.8 + j * 1.1), (0.9, 0.3, 0.8), ry=0.05 * k,
                          chamfer=True, collide=(k == 0))
    p.sacks(4.3, -5.6, 6)
    p.desk(10.6, -9.9, 1.2, 0.6)
    p.strongbox(10.9, -5.4, s=0.55)
    with p.fitting("salt scales"):
        p.table(10.0, -7.2, 1.0, 0.6, ry=PI / 2)
        p.box("bronze", (10.0, y + 0.82, -7.2), (0.2, 0.1, 0.5), collide=False)
    dl_jali(p, 6.0, y + 2.1, s2.oz1, 2.0, 0.7)
    dl_jali(p, 6.0, y + 2.1, s2.oz0, 2.0, 0.7, ry=PI)
    p.merlons(s2.ox0, s2.oz0, s2.ox1, s2.oz1, s2.top + 0.25 + st.parapet_h + 0.1, h=0.4, w=0.4, gap=0.45, t=0.24, role="wall")
    dl_quoins(p, s2.ox0, s2.oz0, s2.ox1, s2.oz1, y, s2.top)
    # the convict barrack (penal camp): barred windows, an iron door, bunks
    s3 = K.build_shell(p, 8.0, 5.0, cx=-8.0, cz=7.0, roof="flat", room_name="convict_barrack", fixtures=1, windows=False,
                       front=[Opening(0.0, kind="door", style="iron")],
                       left=[Opening(0.0, kind="window", w=0.6, h=0.5, sill=1.9, grille=True, arch="flat")],
                       right=[Opening(0.0, kind="window", w=0.6, h=0.5, sill=1.9, grille=True, arch="flat")],
                       back=[Opening(-2.0, kind="window", w=0.6, h=0.5, sill=1.9, grille=True, arch="flat"),
                             Opening(2.0, kind="window", w=0.6, h=0.5, sill=1.9, grille=True, arch="flat")])
    for xx in (-10.9, -9.8, -6.2, -5.1):
        p.bunk(xx, s3.z0 + 1.1)
    p.barrel(-8.0, s3.z0 + 0.5)
    # the watch platform over the pans and the barrack door
    wx, wz = -2.4, 7.4
    p.deck(wx - 1.2, wz - 1.2, wx + 1.2, wz + 1.2, 3.0, piles=True)
    for (a, b) in (((wx - 1.15, wz + 1.15), (wx + 1.15, wz + 1.15)), ((wx - 1.15, wz - 1.15), (wx + 1.15, wz - 1.15)),
                   ((wx + 1.15, wz - 1.15), (wx + 1.15, wz + 1.15))):
        p.balustrade(a, b, 3.0, h=1.0)
    p.ladder(wx - 1.45, wz, 0.0, 3.6, ry=PI / 2, w=0.5)
    lean_to(p, wx - 1.25, wz - 1.25, wx + 1.25, wz + 1.25, 5.2, 5.5, high="back", role="roof", y_base=3.0)
    p.room("watch_platform", wx - 1.2, wz - 1.2, wx + 1.2, wz + 1.2, 3.0, 5.2, enclosed=False, fixtures=0)
    # the pans: brine sump and lift -> concentrating pans (brine) -> crystallising pans (crust, raked heaps)
    with p.fitting("brine lift"):
        p.pit(-0.2, 1.0, 1.6, 1.6, 0.6, y=0.0, role="plinth")
        p.box("timber", (-1.3, 1.3, 1.0), (0.2, 2.6, 0.2))
        p.tube("timber", (-2.6, 1.6, 1.0), (0.2, 3.0, 1.0), 0.07, n=6)
        p.tube("metal", (0.2, 3.0, 1.0), (0.2, 1.2, 1.0), 0.01, n=4)
        p.cyl("bronze", 0.2, 0.9, 1.0, 0.2, 0.3, n=10, collide=False)
        p.cyl("plinth", -2.6, 1.15, 1.0, 0.28, 0.45, n=8, collide=False)
    p.box("trim", (5.2, 0.06, 1.0), (10.6, 0.12, 0.35), collide=False)
    p.box("brine", (5.2, 0.125, 1.0), (10.6, 0.01, 0.2), collide=False)
    for i in range(3):
        for j in range(2):
            px_, pz_ = 2.4 + i * 4.2, 3.4 + j * 3.6
            with p.fitting("salt pan"):
                for sz_ in (-1, 1):
                    p.box("wall", (px_, 0.13, pz_ + sz_ * 1.5), (3.9, 0.26, 0.2))
                    p.box("wall", (px_ + sz_ * 1.85, 0.13, pz_), (0.2, 0.26, 2.8))
                p.box("liquid" if j == 0 else "brine", (px_, 0.16, pz_), (3.5, 0.02, 2.8), collide=False)
            if j == 1:
                for k in range(3):
                    p.lathe("salt", [(0.0, 0.0), (0.42, 0.0), (0.0, 0.5)], px_ - 1.0 + k * 1.0, 0.17, pz_ + 0.3, n=10)
    p.tube("timber", (11.0, 0.02, 8.7), (12.6, 1.8, 9.2), 0.025, n=5)
    p.room("salt_pans", 0.3, 1.8, 13.0, 8.8, 0.0, 2.0, enclosed=False, fixtures=0)
    p.io["keptLocked"] = "the convict barrack's iron door: kept locked by the sim (a walkable portal here; the walk-in test keeps locked leaves shut)"
    return p


def dil_skarn_foundry() -> Piece:
    p = new("dil_skarn_foundry", DL, "Dilihan skarn bronze foundry",
            note=f"{PLAN} Dilihan 'Workshop I/O: nonferrous-foundry (skarn tin=200 + iron=255 bronze)'; NE skarn adits")
    p.io = io(DL, "smiths and craftsmen", ["skarn_tin_ore", "copper_ore", "charcoal", "fireclay", "moulding_sand"],
              ["bronze_ingots", "bells", "bronze_ware"], "shaft_furnace",
              ruling=f"{PLAN} Dilihan 'Workshop I/O: nonferrous-foundry (skarn tin=200 + iron=255 bronze)'")
    st = p.style
    W, D = 15.0, 10.0
    s = K.build_shell(p, W, D, roof="gable", roof_axis="x", room_name="casting_hall", fixtures=3, storey_h=4.8,
                      front=[Opening(-2.0, kind="door", w=1.4), Opening(2.6, kind="arch", w=2.4, h=2.7, arch="round",
                                                                         inside=1.6)],
                      right=[Opening(-0.5, kind="door", approach=2.4, inside=1.6)])
    y = p.y0
    hgt = s.top - y - 0.02
    bxp = -4.0
    part_z(p, bxp, s.z0, s.z1, hgt, doors=[(-2.0, dict(kind="door", w=1.0, approach=1.2, inside=1.2, out=-1))])
    p.rooms = [r for r in p.rooms if r["name"] != "casting_hall"]
    p.room("bronze_store", s.x0, s.z0, bxp - 0.1, s.z1, y, s.top - 0.02, fixtures=1)
    p.room("casting_hall", bxp + 0.1, s.z0, s.x1, s.z1, y, s.top - 0.02, fixtures=3)
    # process (right to left): ore in by the yard door -> shaft furnace and bellows -> crucible furnace ->
    # bell-mould pit and sand beds -> fettling -> the bronze store
    with p.fitting("shaft furnace"):
        p.box("wall", (5.6, y + 1.3, s.z0 + 1.0), (1.8, 2.6, 1.6))
        p.box("liquid", (5.6, y + 0.45, s.z0 + 1.81), (0.5, 0.5, 0.02), collide=False)
        for k in range(2):
            p.box("hide", (4.2, y + 0.55 + k * 0.05, s.z0 + 1.0), (0.9, 0.18, 0.7), rot=K.rot_z(0.15 * (k * 2 - 1)),
                  chamfer=True, collide=False)
        p.box("timber", (4.2, y + 0.25, s.z0 + 1.0), (1.0, 0.5, 0.8), collide=False)
    p.box("wall", (5.6, (y + s.top) / 2 + 1.5, s.z0 + 0.6), (0.9, s.top - y + 3.0, 0.9))
    p.furnace(2.2, s.z0 + 0.9, w=1.6, d=1.3, h=1.3, role="wall", flue=False)      # its stack below
    p.box("wall", (2.2, s.top + 1.0, s.z0 + 0.5), (0.5, 4.0, 0.5))
    with p.fitting("bell pit"):
        p.cyl("trim", 0.0, y, 0.4, 1.2, 0.3, n=18)
        p.lathe("earth", [(0.0, 0.0), (0.75, 0.0), (0.62, 0.4), (0.38, 1.1), (0.2, 1.3), (0.0, 1.33)], 0.0, y + 0.3, 0.4,
                n=16)
    for bx in (2.8, 5.2):
        with p.fitting("sand bed"):
            p.box("trim", (bx, y + 0.18, 1.9), (1.8, 0.36, 1.4))
            p.box("earth", (bx, y + 0.365, 1.9), (1.6, 0.01, 1.2), collide=False)
    p.table(-2.4, s.z0 + 0.7, 2.0, 0.8, 0.9)
    p.box("bronze", (-2.6, y + 0.95, s.z0 + 0.7), (0.5, 0.18, 0.3), chamfer=True, collide=False)
    # bronze store: ingot stacks, finished bells, ware shelves
    for i in range(2):
        with p.fitting("ingot stack"):
            for k in range(4):
                p.box("bronze", (-6.2 + i * 1.3, y + 0.06 + k * 0.12, -3.2), (0.9, 0.1, 0.45), ry=0.4 * (k % 2),
                      collide=(k == 0))
    for zz in (-0.6, 1.0):
        p.lathe("bronze", [(0.0, 0.0), (0.38, 0.0), (0.33, 0.14), (0.24, 0.5), (0.13, 0.62), (0.0, 0.65)], -6.6, y, zz, n=14)
    p.shelves(bxp - 0.35, 2.4, 1.6, 0.4, 2.0, ry=-PI / 2, goods="jars", n=4)
    # the ore yard (+x): skarn heaps, the roasting bed
    yx0 = s.ox1 + 0.3
    for (hx, hz, r) in ((yx0 + 1.6, -2.8, 1.1), (yx0 + 1.2, 2.6, 0.9)):
        p.lathe("skarn", [(0.0, 0.0), (r, 0.0), (r * 0.55, r * 0.55), (0.0, r * 0.75)], hx, 0.0, hz, n=12)
        p._collide_box((hx, r * 0.35, hz), (r * 1.4, r * 0.7, r * 1.4), None)
    with p.fitting("roasting bed"):
        p.box("wall", (yx0 + 2.3, 0.2, 1.0 - 1.9 + 0.2), (2.4, 0.4, 1.2))
        p.box("skarn", (yx0 + 2.3, 0.42, 1.0 - 1.9 + 0.2), (2.0, 0.06, 0.9), collide=False)
    p.room("ore_yard", yx0, -D / 2, yx0 + 3.6, D / 2, 0.0, 2.5, enclosed=False, fixtures=0)
    pitch = st.pitch_deg if st.pitch_deg > 5 else 33
    yr = s.top + (s.oz1 - s.oz0) / 2 * math.tan(math.radians(pitch))
    dl_monitor(p, s.ox0 + 2.0, s.ox1 - 2.0, 0.0, yr, pitch)
    dl_quoins(p, s.ox0, s.oz0, s.ox1, s.oz1, y, s.top)
    for xx in (s.ox0, s.ox1):
        dl_jali(p, xx, s.top + 0.7, 0.0, 1.6, 0.8, ry=(-PI / 2 if xx < 0 else PI / 2))
    return p


def dil_optical_relay() -> Piece:
    p = new("dil_optical_relay", DL, "Dilihan Cut optical relay tower", venue="signal_relay", family="signal_relay",
            types=["signal_relay", "workshop"], note="Cut Signal-Lantern Optical Relay Tower (Ruling #81)")
    p.io = io(DL, "industrial workers", ["lamp_oil", "wicks", "code_books"], ["relayed_messages", "price_news"],
              "signal_lantern", ruling="Ruling #81 (courier-speed information arbitrage); "
              f"{PLAN} Dilihan 'Cut Signal-Lantern Optical Relay Tower (Ruling #81)'")
    st = p.style
    t = st.wall_t
    # the tower: four levels (store, code room, watch room, lantern room), stairs alternating sides
    cx, cz, w = -3.2, 0.0, 6.4
    ox0, ox1, oz0, oz1 = cx - w / 2, cx + w / 2, cz - w / 2, cz + w / 2
    p.ground_slab(ox0 - 0.2, oz0 - 0.2, ox1 + 0.2, oz1 + 0.2)
    y0 = p.y0
    lev = [y0, y0 + 3.6, y0 + 6.8, y0 + 10.0, y0 + 13.0]
    nw = dict(kind="window", w=0.7, h=1.2, sill=1.1)
    ix0, iz0, ix1, iz1 = ox0 + t, oz0 + t, ox1 - t, oz1 - t
    walls(p, ox0, oz0, ox1, oz1, lev[1] - y0, sides={"front": [Opening(0.0, kind="door", style="banded")],
                                                     "left": [Opening(0.0, **nw)], "right": [Opening(0.0, **nw)]})
    for k in (1, 2):
        walls(p, ox0, oz0, ox1, oz1, lev[k + 1] - lev[k], y0=lev[k], probe=False,
              sides={sd: [Opening(0.0, **nw)] for sd in ("front", "back", "left", "right")})
    big = dict(kind="window", w=1.6, h=1.5, sill=0.9)
    walls(p, ox0, oz0, ox1, oz1, lev[4] - lev[3], y0=lev[3], probe=False,
          sides={"front": [Opening(-1.2, kind="hole", w=1.0, h=2.3, arch="flat"), Opening(1.3, **big)],
                 "back": [Opening(0.0, **big)], "left": [Opening(0.0, **big)], "right": [Opening(0.0, **big)]})
    holes = {}
    flights = [(1, ix0 + 0.55, iz0 + 0.05, "+z"), (2, ix1 - 0.55, iz1 - 0.05, "-z"), (3, ix0 + 0.55, iz0 + 0.05, "+z")]
    for (k, fx, fz, dr) in flights:
        res = p.stairs(fx, fz, dr, 0.9, lev[k - 1], lev[k], tread=0.27, max_rise=0.2)
        holes[k] = [res["hole"]]
    for k in (1, 2, 3):
        p.floor(ix0, iz0, ix1, iz1, lev[k], holes=holes[k])
        hx0, hz0, hx1, hz1 = holes[k][0]
        bx = hx1 + 0.03 if hx0 < cx else hx0 - 0.03
        p.balustrade((bx, hz0 + 0.3), (bx, hz1 - 0.05) if hz0 < cz - 1 else (bx, hz1 - 0.3), lev[k], h=0.95)
    p.roof_hip(ox0, oz0, ox1, oz1, lev[4], pitch=30, overhang=0.5)
    names = ["relay_store", "code_room", "watch_room", "lantern_room"]
    for k in range(4):
        p.room(names[k], ix0, iz0, ix1, iz1, lev[k], lev[k + 1] - 0.2, fixtures=1)
    # stringcourses at the floors, quoins, a jali band under the lantern room
    for k in (1, 2, 3):
        p.band(ox0, oz0, ox1, oz1, lev[k] - 0.15, 0.24)
    dl_quoins(p, ox0, oz0, ox1, oz1, y0, lev[4])
    # store: oil jars, spare shutters; code room: desk, code-book shelves, pigeonholes; watch room: bunks
    for i in range(3):
        olla(p, ix1 - 0.45, iz0 + 0.5 + i * 0.75, y=y0, h=1.0)
    p.crates(-1.6, iz1 - 1.0, 2, s=0.5)
    p.desk(-1.6, cz - 1.6, 1.2, 0.6, y=lev[1], ry=PI / 2)
    p.shelves(-3.2, iz1 - 0.25, 1.4, 0.4, 2.0, ry=PI, goods="ledgers", n=5, y=lev[1])
    p.pigeonholes(ix1 - 0.3, iz0 + 0.45, 0.85, 1.1, ry=-PI / 2, y=lev[1])     # past the head of the flight that rises along this wall
    p.bunk(-3.0, iz0 + 1.1, y=lev[2])
    p.chest(-2.0, iz1 - 0.6, y=lev[2])
    # lantern room: the signal lantern (louvre-shuttered box on a pedestal), the telescope, a heliograph mirror
    yl = lev[3]
    with p.fitting("signal lantern"):
        p.box("bronze", (-3.2, yl + 0.5, -0.6), (0.6, 1.0, 0.6))
        p.box("metal", (-3.2, yl + 1.45, -0.6), (1.0, 0.9, 1.0))
        for k in range(5):
            p.box("louvre", (-3.2, yl + 1.08 + k * 0.17, -0.08), (0.9, 0.04, 0.14), rot=K.rot_x(0.5), collide=False)
        p.cyl("bronze", -3.2, yl + 1.9, -0.6, 0.18, 0.4, r_top=0.08, n=10, collide=False)
        p.tube("timber", (-2.5, yl + 1.6, -0.6), (-2.0, yl + 1.6, -0.6), 0.025, n=5)
    with p.fitting("telescope"):
        for a in (0.0, 2.1, 4.2):
            p.tube("timber", (-1.2 + 0.4 * math.cos(a), yl, 0.9 + 0.4 * math.sin(a)), (-1.2, yl + 1.25, 0.9), 0.02, n=4)
        p.mb.add_cylinder("bronze", 0.07, 0.05, 1.4, n_seg=10, center=(-1.2, yl + 1.35, 1.2), rot=K.rot_x(PI / 2 - 0.12))
    # the gallery round the front of the lantern room, with the heliograph mirror on its gimbal
    p.gallery((ox0 + 0.2, oz1), (ox1 - 0.2, oz1), yl, depth=1.1)
    with p.fitting("heliograph"):
        hx, hz = cx + 1.6, oz1 + 0.55
        p.tube("bronze", (hx, yl, hz), (hx, yl + 1.2, hz), 0.035, n=6)
        p.mb.add_torus("bronze", 0.42, 0.025, n_maj=16, n_min=4, axis="x", offset=(hx, yl + 1.55, hz))
        p.mb.add_cylinder("speculum", 0.38, 0.38, 0.03, n_seg=18, center=(hx, yl + 1.55, hz), rot=K.rot_x(PI / 2 - 0.4))
    # the keeper's lodge (+x): hearth, bed, table, the zeer jars; jali screens; merlons on the parapet
    s = K.build_shell(p, 7.0, 5.0, cx=4.2, cz=0.6, roof="flat", room_name="keeper_lodge", fixtures=1,
                      front=[Opening(-1.2, kind="door")])
    p.hearth(s.x1 - 0.7, s.z0 + 0.9, 1.0, 0.8, ry=-PI / 2, hood=True, flue_to=s.top + 1.2)
    p.bed(s.x0 + 0.7, s.z0 + 1.2, ry=0.0)
    p.table(2.6, 0.2, 1.4, 0.8)
    for i in range(2):
        olla(p, s.x1 - 0.5, s.z1 - 0.6 - i * 0.7, y=p.y0, h=0.95)
    dl_jali(p, 5.6, p.y0 + 2.2, s.oz1, 1.6, 0.7)
    p.merlons(s.ox0, s.oz0, s.ox1, s.oz1, s.top + 0.25 + st.parapet_h + 0.1, h=0.4, w=0.4, gap=0.45, t=0.24, role="wall")
    dl_quoins(p, s.ox0, s.oz0, s.ox1, s.oz1, p.y0, s.top)
    return p


# ----------------------------------------------------------------------------------------------------------------------
def build() -> list:
    return [zj_bakery(), zj_butcher(), zj_tannery(), zj_school(), zj_customs_house(), zj_healers(), zj_mine(), zj_mill(),
            zj_beetle_pen(), zj_dairy_coop(), zj_orchard(),
            pyl_folio_vault(), pyl_clockwork_bench(), pyl_nonferrous_foundry(),
            tal_powder_mill(), tal_hydro_sawmill(),
            dil_salt_pan_works(), dil_skarn_foundry(), dil_optical_relay()]


NEED_ROOMS = {
    "zj_bakery": ("bakehouse", "oven_yard"), "zj_butcher": ("shop", "cold_room", "slaughter_yard"),
    "zj_tannery": ("beam_house", "yard"), "zj_school": ("schoolroom", "tablet_workshop", "clay_yard"),
    "zj_customs_house": ("inspection_hall", "tally_office", "bonded_store"),
    "zj_healers": ("dispensary", "fungus_cellar", "ward"), "zj_mine": ("winding_house", "cobbing_shed", "adit_mouth"),
    "zj_mill": ("mill_floor", "grain_store"), "zj_beetle_pen": ("stalls", "tack_room", "exercise_pen"),
    "zj_dairy_coop": ("churn_room", "cheese_room", "byre", "duck_yard"), "zj_orchard": ("packing_shed", "orchard"),
    "pyl_folio_vault": ("registry_hall", "vault"), "pyl_clockwork_bench": ("clock_shop", "optics_room"),
    "pyl_nonferrous_foundry": ("casting_floor", "tally_office", "ingot_yard"),
    "tal_powder_mill": ("refinery", "corning_room", "nitre_beds", "incorporating_mill", "magazine"),
    "tal_hydro_sawmill": ("saw_hall", "log_deck"),
    "dil_salt_pan_works": ("boiling_house", "salt_store", "tally_office", "convict_barrack", "salt_pans", "watch_platform"),
    "dil_skarn_foundry": ("casting_hall", "bronze_store", "ore_yard"),
    "dil_optical_relay": ("relay_store", "code_room", "watch_room", "lantern_room", "keeper_lodge"),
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
            assert need in names, f"{p.key}: no {need} room"
        io_ = pm.get("io", {})
        assert pm["native"] and pm["culture"] == p.culture and pm["venue"] == p.venue and pm["source"], p.key
        assert io_.get("inputs") and io_.get("outputs") and io_.get("station") and io_.get("ruling"), p.key
        if p.culture in TABLE:
            assert io_.get("tradesTable"), f"{p.key}: io lacks its *_TRADES table"
        assert not pm.get("laneDropped"), f"{p.key}: fittings dropped from door lanes {pm.get('laneDropped')}"
        print(f"  ok {p.key} ({pm['culture']}, {pm['venue']}): {pm['w']}x{pm['d']}x{pm['h']} m, {pm['tris']} tris, "
              f"{len(doors)} doors, {len(names)} rooms, lane moves {len(pm.get('laneMoved', []))}")


if __name__ == "__main__":
    only = [a.split("=", 1)[1] for a in sys.argv if a.startswith("--only=")]
    ps = build()
    if only:
        ps = [p for p in ps if p.key in only[0].split(",")]
    if "--dry" in sys.argv:
        tot = 0
        for p in ps:
            c = p.compile()
            m = c["meta"]
            tr = sum(len(x['idx']) // 3 for x in c['prims'])
            tot += tr
            print(f"  {p.key}: {m['w']}x{m['d']}x{m['h']} m, {tr} tris, "
                  f"{len([q for q in p.portals if q['kind'] == 'door'])} doors, {len(p.rooms)} rooms, "
                  f"bounds {[round(v, 2) for v in m['lighting']['bounds']]}, "
                  f"moved {m.get('laneMoved', [])} dropped {m.get('laneDropped', [])}")
        print(f"  total {tot} tris")
        sys.exit(0)
    glb, meta = K.write_pack("trades-zeijani-west", ps, title="Trades: Zeijani, Pylon, Talia, Dilihan (Wave 2 nos. 2-3)",
                             culture="mixed")
    check(ps, meta)
    print("trades-zeijani-west OK")
