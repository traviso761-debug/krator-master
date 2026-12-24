#!/usr/bin/env python3
"""
godot/tools/build_native_trades_dalab_highlands.py -- the `trades-dalab-highlands` native pack: the everyday trade
buildings KIT-RIDE-ALONG-BUILDINGS.md s3.1 (Dalab core trade closures) and s3.4 (highlands-republican) owe, built
Godot-native on the kernel (`_native_building_kit.py`) and its trade layer.

Built here (highlands-republican, Iron Republic cantonal stone-and-timber idiom: cream ashlar ground storeys on a rubble
plinth, steep 50-degree slate roofs with crow-stepped gables, a green painted frieze, lime-rendered half-timber upper
storeys with carved nalichnik window surrounds and pierced bargeboards, wrought-iron hanging trade emblems, water
power on the cantonal streams):
  hl_rep_bakery              two storeys: flour loft (sack hoist in the gable) -> chute -> kneading trough -> proving
                             rack -> twin vaulted ovens under one hood and stack -> cooling rack -> shop sill counter
  hl_rep_butcher             shambles: livestock pen -> killing room (hoist and gambrel, blood gutter, scald copper on
                             its hearth, cooling rail) -> cutting shop (blocks, salting trough) -> shutter counter;
                             hams smoked in the roof
  hl_rep_tannery             beam house (soak, lime, fleshing beams, bating vat, currying table) and walled pit yard
                             (lime and soak pits, bark mill, four tan pits, hide racks); two beam-house doors on the yard
  hl_rep_clockwork_optics    Urverkstad atelier: tempering forge -> water-driven line shaft and lens-grinding laps ->
                             clockmakers' benches upstairs -> a transit instrument under the copper transit dome
                             (a skylight through the roof terrace); overshot wheel and flume on the race
  hl_rep_glassworks          batch room (sand, potash, lime, fireclay pots) -> furnace hall (pot furnace with glory holes,
                             pot arch, marver, gaffer's bench) -> annealing lehr and cutting room -> dispatch
  hl_rep_fulling_mill        overshot wheel -> cam shaft and two pairs of falling stocks; scouring vat, rinse trough ->
                             tenter yard -> drying loft (racks, screw press, bales)

Skipped, already pieces (GLB prototypes in godot/data/kits/dalab.glb.json and keys in godot/data/kits/
kits-manifest.json; DALAB_TRADES in kits/dalab/src/77-dalab-trades.js maps every one): dalab_bakery -> dalab_bakehouse
(also trade-samples), dalab_butcher, dalab_brewhouse, dalab_tannery, dalab_boatyard, dalab_fish_dock -> dalab_fishdock,
dalab_dairy, dalab_sty_coop -> dalab_fowl_yard, dalab_guild_hall -> dalab_guildhall, dalab_mine -> dalab_minehead,
dalab_quarry, dalab_funerary_court. hl_rep_smithy is in trade-samples. The Republican bakers/butchers/tanners rows of
HL_TRADES point at stand-ins (hl_rep_shops shop row, hl_rep_market_hall, hl_rep_workshop_a wheelwright's) with no oven,
shambles or pits, which is why s3.4 lists them as missing; they are built here.

The trade layer's stock templates (trade_bakery, trade_butcher, trade_tannery) put fittings in their own door lanes and
give the shell no back or yard doors, so each piece is built on the same layer (`_new` for io/source, `build_shell` or
walls by hand) with its openings and its interior laid out in process order. io = the culture's HL_TRADES row via
trade_io / trades_row, plus CONTINENTAL-SCOPE.md s2.1B for the glassworks and the clockwork-and-optics bench.

Run:  python godot/tools/build_native_trades_dalab_highlands.py [--dry]
"""
from __future__ import annotations

import dataclasses
import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _native_building_kit as K  # noqa: E402
from _native_building_kit import Opening, Piece, style  # noqa: E402

PACK = "trades-dalab-highlands"
CUL = "highlands-republican"
PI = math.pi
RIDE = "KIT-RIDE-ALONG-BUILDINGS.md s3.4"
HLT = "kits/highlands/src/89-hl-trades.js HL_TRADES"
CS = "core/region/CONTINENTAL-SCOPE.md"

# stone buildings with crow-stepped gables keep their slates tight to the gable (no verge overhang to hide)
ST_CROW = style(CUL, overhang=0.14)
ST_TIMBER = style(CUL)                        # half-timbered upper storeys, bargeboarded verges (0.45 m)

# extra material roles (library folder, tint, keep, tile m, rough bias, metallic); named "hlr.<role>"
XMATS = {
    "render": ("plaster", (0.93, 0.91, 0.86), 0.45, 2.0, 0.0, 0.0),            # lime render between the timbers
    "carved": ("wood.carved", (0.30, 0.52, 0.42), 0.55, 1.0, 0.0, 0.0),         # green-painted carved trim
    "brass": ("metal.brass.burnished", (1.0, 1.0, 1.0), 0.8, 0.8, -0.05, 0.85),
    "copper": ("metal.copper.weathered.streaked", (1.0, 1.0, 1.0), 0.8, 1.2, 0.0, 0.7),
    "lens": ("glass.clear", (0.86, 0.92, 0.95), 0.8, 0.6, -0.3, 0.0),
    "vessel": ("glass.bottle", (1.0, 1.0, 1.0), 0.85, 0.6, -0.2, 0.0),
    "pane": ("glass.frosted", (0.90, 0.94, 0.95), 0.8, 0.8, -0.2, 0.0),
    "kbrick": ("brick.red", (0.80, 0.52, 0.40), 0.75, 1.6, 0.0, 0.0),
    "fireclay": ("earth.clay.raw", (0.88, 0.80, 0.66), 0.55, 1.4, 0.0, 0.0),
    "sand": ("ground.park_sand", (0.92, 0.86, 0.74), 0.7, 1.2, 0.0, 0.0),
    "coal": ("rock.coal", (1.0, 1.0, 1.0), 0.85, 1.0, 0.0, 0.0),
    "loden": ("cloth.wool.fulled", (0.42, 0.50, 0.38), 0.7, 1.0, 0.0, 0.0),
    "fleece": ("wool.fleece", (0.95, 0.80, 0.42), 0.8, 0.8, 0.0, 0.0),
    "bark": ("bark.ironbark", (0.62, 0.44, 0.30), 0.8, 1.2, 0.0, 0.0),
    "lime": ("rock.limestone.karst", (0.95, 0.94, 0.90), 0.6, 1.2, 0.0, 0.0),
}


def use(p: Piece, *roles: str) -> None:
    for r in roles:
        lib, tint, keep, tile, rb, met = XMATS[r]
        p.add_mat(r, K.PBRMatSpec(name=f"hlr.{r}", lib_id=lib, tint=tint, keep=keep, rough_bias=rb, metallic=met,
                                  tile_m=tile, wrap_repeat=True, double_sided=True, out_res=512))


def src(key: str, size: str, trade: str, extra: str = "") -> str:
    return f"{RIDE} ({key}, {size}); {HLT} '{trade}'" + (f"; {extra}" if extra else "")


def io_for(form: str | None, trade: str, ruling: str, inputs=None, outputs=None, station=None, process=None) -> dict:
    """The io record: the kernel's trade_io for a stock form (TRADE_IO + the HL_TRADES row), or the HL_TRADES row for
    the census trade with the works' own inputs/outputs (CONTINENTAL-SCOPE s2.1B)."""
    if form in K.TRADE_IO:
        io = K.trade_io(CUL, form, ruling)
    else:
        io = {"ruling": ruling, "trade": trade}
        row = K.trades_row(CUL, trade)
        if row:
            io["tradesTable"] = row["table"]
            io["tradesKeys"] = row["keys"]
            if row["note"]:
                io["tradesNote"] = row["note"]
    if inputs is not None:
        io["inputs"] = list(inputs)
    if outputs is not None:
        io["outputs"] = list(outputs)
    if station is not None:
        io["station"] = station
    if process:
        io["process"] = list(process)
    return io


def new(key: str, st, name: str, source: str, family: str, wealth: float = 0.5) -> Piece:
    return Piece(key, st, "workshop", source, name=name, family=family, types=["workshop", family], wealth=wealth)


def _at(x, y, z, ry):
    R = K.rot_y(ry)

    def at(lx, ly, lz):
        v = R @ np.array([lx, ly, lz], np.float64)
        return (x + float(v[0]), y + float(v[1]), z + float(v[2]))
    return at


# ----------------------------------------------------------------------------------------------------------------------
# walls by OUTER rectangle, openings at absolute positions (x on front/back, z on left/right)
# ----------------------------------------------------------------------------------------------------------------------
def walls(p: Piece, ox0, oz0, ox1, oz1, h, t=None, front=(), back=(), left=(), right=(), skip=(), role="wall",
          y0=None, probe=True):
    st = p.style
    t = st.wall_t if t is None else t
    cz1, cz0, cx0, cx1 = oz1 - t / 2, oz0 + t / 2, ox0 + t / 2, ox1 - t / 2
    mx = (ox0 + ox1) / 2

    def conv(lst, mid, sign):
        return [dataclasses.replace(o, u=sign * (a - mid)) for a, o in lst]
    if "front" not in skip:
        p.wall((ox0, cz1), (ox1, cz1), h, t, y0, conv(front, mx, 1), role, 0.0, probe)
    if "back" not in skip:
        p.wall((ox1, cz0), (ox0, cz0), h, t, y0, conv(back, mx, -1), role, 0.0, probe)
    za = oz0 + (t if "back" not in skip else 0.0)
    zb = oz1 - (t if "front" not in skip else 0.0)
    mz = (za + zb) / 2
    if "right" not in skip:
        p.wall((cx1, zb), (cx1, za), h, t, y0, conv(right, mz, -1), role, 0.0, probe)
    if "left" not in skip:
        p.wall((cx0, za), (cx0, zb), h, t, y0, conv(left, mz, 1), role, 0.0, probe)
    return (ox0 + t, oz0 + t, ox1 - t, oz1 - t)


def xpart(p: Piece, x, iz0, iz1, h, doors=(), t=0.24, role="wall_in"):
    """A partition along z at x (n = -x); doors (z, Opening): out=+1 walks from -x into +x."""
    mid = (iz0 + iz1) / 2
    p.wall((x, iz0), (x, iz1), h, t, None, [dataclasses.replace(o, u=z - mid) for z, o in doors], role, 0.0, probe=False)


def zpart(p: Piece, z, ix0, ix1, h, doors=(), t=0.24, role="wall_in"):
    """A partition along x at z (n = +z); doors (x, Opening): out=+1 walks from +z into -z."""
    mid = (ix0 + ix1) / 2
    p.wall((ix0, z), (ix1, z), h, t, None, [dataclasses.replace(o, u=x - mid) for x, o in doors], role, 0.0, probe=False)


def door(w=None, h=None, out=1, style=None, approach=2.4, inside=1.8, pair=None):
    return Opening(0.0, w=w, h=h, kind="door", out=out, style=style, approach=approach, inside=inside, pair=pair)


def win(sill=None, w=None, h=None, grille=False, shutters=False, arch=None):
    return Opening(0.0, w=w, h=h, sill=sill or 0.0, kind="window", grille=grille, shutters=shutters, arch=arch)


# ----------------------------------------------------------------------------------------------------------------------
# Republican ornament
# ----------------------------------------------------------------------------------------------------------------------
def crow_gables(p: Piece, ox0, oz0, ox1, oz1, y, axis, ends=(-1, 1), roof_t=0.16, sw=0.62, proud=0.2):
    """Crow-stepped stone gable parapets over the gable ends of a roof_gable (outer rectangle, eave y, ridge along
    `axis`). Each end is a stack of ashlar courses, each course narrower by one step a side and standing 0.3 m above
    the slates at its inner edge, with a coping slab on every tread and a ball finial; the courses sit 3 cm inside the
    wall's inner face (nothing shows indoors) and stand `proud` outside it, covering the slab ends (overhang <= proud).
    The bottom course starts 0.3 m under the eave as a corbelled skewputt."""
    st = p.style
    gt = st.wall_t
    pa = math.radians(st.pitch_deg)
    tn, cs = math.tan(pa), math.cos(pa)
    oh = st.overhang
    assert oh < proud - 0.02, f"{p.key}: crow gables need the verge overhang ({oh}) under proud ({proud})"
    if axis == "x":
        half, c_span = (oz1 - oz0) / 2, (oz0 + oz1) / 2
    else:
        half, c_span = (ox1 - ox0) / 2, (ox0 + ox1) / 2
    yr = y + half * tn
    S0 = half + oh + 0.06
    layers = []
    k, yb = 0, y - 0.3
    while True:
        s_out = S0 - k * sw
        s_in = s_out - sw
        if s_in <= sw * 0.45:
            top = yr + roof_t / cs + 0.02 + 0.14 + 0.32
            layers.append((s_out, yb, top))
            break
        top = yr - s_in * tn + roof_t / cs + 0.3
        layers.append((s_out, yb, top))
        yb = top
        k += 1
    for end in ends:
        face = (ox1 if end > 0 else ox0) if axis == "x" else (oz1 if end > 0 else oz0)
        a = face - end * (gt - 0.03)
        b = face + end * proud
        lo, hi = min(a, b), max(a, b)
        tb, cen = hi - lo, (lo + hi) / 2

        def bx(role, s_c, s_w, y_a, y_b, thick, collide=True):
            if axis == "x":
                p.box(role, (cen, (y_a + y_b) / 2, c_span + s_c), (thick, y_b - y_a, s_w), collide=collide)
            else:
                p.box(role, (c_span + s_c, (y_a + y_b) / 2, cen), (s_w, y_b - y_a, thick), collide=collide)
        for i, (s_out, y_b, y_t) in enumerate(layers):
            bx("wall", 0.0, 2 * s_out, y_b, y_t, tb)
            last = i == len(layers) - 1
            if last:
                bx("trim", 0.0, 2 * s_out + 0.06, y_t, y_t + 0.08, tb + 0.06, collide=False)
            else:
                for sg in (-1, 1):
                    bx("trim", sg * (s_out - sw / 2), sw + 0.04, y_t, y_t + 0.07, tb + 0.06, collide=False)
        # skewputt scroll and apex ball
        y_top = layers[-1][2] + 0.08
        if axis == "x":
            p.cyl("trim", cen, y_top, c_span, 0.09, 0.12, n=8, collide=False)
            p.sphere("trim", (cen, y_top + 0.28, c_span), 0.17, n=10)
        else:
            p.cyl("trim", c_span, y_top, cen, 0.09, 0.12, n=8, collide=False)
            p.sphere("trim", (c_span, y_top + 0.28, cen), 0.17, n=10)


def bargeboards(p: Piece, ox0, oz0, ox1, oz1, y, axis, ends=(-1, 1), roof_t=0.16):
    """Pierced (prichelina) bargeboards under the verges of a roof_gable with the style's overhang, a hanging
    polotentse board at the apex and a carved ridge finial, both ends."""
    st = p.style
    pa = math.radians(st.pitch_deg)
    tn, cs, sn = math.tan(pa), math.cos(pa), math.sin(pa)
    oh = st.overhang
    if axis == "x":
        half, c_span = (oz1 - oz0) / 2, (oz0 + oz1) / 2
    else:
        half, c_span = (ox1 - ox0) / 2, (ox0 + ox1) / 2
    yr = y + half * tn
    Ls = (half + oh) / cs
    um = (half + oh) / 2
    for end in ends:
        e = ((ox1 + oh) if end > 0 else (ox0 - oh)) if axis == "x" else ((oz1 + oh) if end > 0 else (oz0 - oh))
        e -= end * 0.04
        for s in (-1, 1):
            us = c_span + s * um
            uy = yr - um * tn
            cs_ = us - s * sn * 0.17
            cy = uy - cs * 0.17
            if axis == "x":
                R = K.rot_x(s * pa)
                p.box("carved", (e, cy, cs_), (0.05, 0.3, Ls - 0.1), rot=R, collide=False)
                # scalloped teeth under the board
                for k in range(int(Ls / 0.32)):
                    f = (k + 0.5) / int(Ls / 0.32)
                    zz = c_span + s * (half + oh) * (1 - f)
                    yy = yr - (half + oh) * (1 - f) * tn - 0.36 / cs
                    p.box("carved", (e, yy, zz - s * sn * 0.0), (0.04, 0.12, 0.12), rot=R @ K.rot_x(PI / 4), collide=False)
            else:
                R = K.rot_z(-s * pa)
                p.box("carved", (cs_, cy, e), (Ls - 0.1, 0.3, 0.05), rot=R, collide=False)
                for k in range(int(Ls / 0.32)):
                    f = (k + 0.5) / int(Ls / 0.32)
                    xx = c_span + s * (half + oh) * (1 - f)
                    yy = yr - (half + oh) * (1 - f) * tn - 0.36 / cs
                    p.box("carved", (xx, yy, e), (0.12, 0.12, 0.04), rot=R @ K.rot_z(PI / 4), collide=False)
        # polotentse (the hanging towel board) and the ridge finial
        if axis == "x":
            p.box("carved", (e, yr - 0.95, c_span), (0.05, 1.2, 0.34), collide=False)
            p.box("carved", (e, yr - 1.62, c_span), (0.05, 0.16, 0.5), collide=False)
            p.box("timber", (e + end * 0.1, yr + roof_t / cs + 0.32, c_span), (0.42, 0.34, 0.1), collide=False)
            p.sphere("carved", (e + end * 0.3, yr + roof_t / cs + 0.5, c_span), 0.13, scale=(1.4, 1.0, 0.6), n=8)
        else:
            p.box("carved", (c_span, yr - 0.95, e), (0.34, 1.2, 0.05), collide=False)
            p.box("carved", (c_span, yr - 1.62, e), (0.5, 0.16, 0.05), collide=False)
            p.box("timber", (c_span, yr + roof_t / cs + 0.32, e + end * 0.1), (0.1, 0.34, 0.42), collide=False)
            p.sphere("carved", (c_span, yr + roof_t / cs + 0.5, e + end * 0.3), 0.13, scale=(0.6, 1.0, 1.4), n=8)


_FACES = {
    "front": (np.array([1.0, 0, 0]), np.array([0, 0, 1.0])),
    "back": (np.array([-1.0, 0, 0]), np.array([0, 0, -1.0])),
    "left": (np.array([0, 0, 1.0]), np.array([-1.0, 0, 0])),
    "right": (np.array([0, 0, -1.0]), np.array([1.0, 0, 0])),
}


def _face_R(face):
    u, n = _FACES[face]
    return np.column_stack([u, np.array([0, 1.0, 0]), n]).astype(np.float32)


def half_timber(p: Piece, ox0, oz0, ox1, oz1, y_lo, y_hi, sides=("front", "back", "left", "right")):
    """A timber frame over a rendered storey's outer faces (2-5 cm proud): sill and head plates, corner posts, posts
    beside every window of the storey, a rail under each window, and a brace in every panel with no window."""
    t = p.style.wall_t
    for face in sides:
        u_ax, n_ax = _FACES[face]
        R = _face_R(face)
        if face in ("front", "back"):
            fixed = oz1 if face == "front" else oz0
            lo, hi = ox0, ox1
        else:
            fixed = ox0 if face == "left" else ox1
            lo, hi = oz0, oz1

        def P(c, y, off=0.025):       # world point at along-coordinate c (x or z), height y, off out of the face
            if face in ("front", "back"):
                return (c, y, fixed + n_ax[2] * off)
            return (fixed + n_ax[0] * off, y, c)

        def bar(c0, c1, y0_, y1_):
            cc, ww = (c0 + c1) / 2, abs(c1 - c0)
            sz = (ww, y1_ - y0_, 0.06) if face in ("front", "back") else (0.06, y1_ - y0_, ww)
            p.box("timber", P(cc, (y0_ + y1_) / 2), sz, collide=False)
        wins = []
        for q in p.portals:
            if q.get("kind") != "window":
                continue
            px, py, pz = q["pos"]
            if not (y_lo - 0.01 <= py <= y_hi):
                continue
            on = abs(pz - (fixed - n_ax[2] * t / 2)) < 0.05 if face in ("front", "back") else abs(px - (fixed - n_ax[0] * t / 2)) < 0.05
            if not on:
                continue
            c = px if face in ("front", "back") else pz
            wins.append((c, q["w"] / 2 + 0.36, py, q["h"]))
        wins.sort()
        bar(lo, hi, y_lo, y_lo + 0.18)
        bar(lo, hi, y_hi - 0.2, y_hi)
        posts = [lo + 0.09, hi - 0.09]
        for (c, hw, py, hh) in wins:
            posts += [c - hw, c + hw]
            bar(c - hw, c + hw, py - 0.2, py - 0.06)                      # rail under the sill
        posts = sorted(posts)
        for c in posts:
            bar(c - 0.09, c + 0.09, y_lo + 0.18, y_hi - 0.2)
        # braces in window-free panels
        for k, (a, b) in enumerate(zip(posts[:-1], posts[1:])):
            if b - a < 0.7 or any(a - 0.01 <= c <= b + 0.01 for (c, _, _, _) in wins):
                continue
            ya, yb = y_lo + 0.18, y_hi - 0.2
            dw, dh = (b - a) - 0.18, yb - ya
            L = math.hypot(dw, dh)
            ang = math.atan2(dh, dw) * (1 if k % 2 == 0 else -1)
            c = (a + b) / 2
            sgn = 1.0 if face in ("front", "right") else -1.0       # u axis along +c or -c
            p.box("timber", P(c, (ya + yb) / 2, 0.02), (L, 0.16, 0.05), rot=R @ K.rot_z(ang * sgn), collide=False)


def nalichniki(p: Piece, y_lo, y_hi):
    """Carved, painted window surrounds (side boards, a kokoshnik pediment, a sill apron) on every window whose sill
    lies in [y_lo, y_hi)."""
    t = p.style.wall_t
    for q in list(p.portals):
        if q.get("kind") != "window" or not (y_lo <= q["pos"][1] < y_hi):
            continue
        yaw = q["yaw"]
        out = np.array([math.sin(yaw), 0.0, math.cos(yaw)])
        along = np.array([math.cos(yaw), 0.0, -math.sin(yaw)])
        base = np.array(q["pos"], np.float64) + out * (t / 2)
        w, h, yb = q["w"], q["h"], q["pos"][1]
        R = K.rot_y(yaw)
        for s in (-1, 1):
            c = base + along * s * (w / 2 + 0.17) + out * 0.035
            p.box("carved", (c[0], yb + h / 2 + 0.04, c[2]), (0.13, h + 0.34, 0.05), rot=R, collide=False)
        o = base + out * 0.012 - along * (w / 2 + 0.3)
        p.prism("carved", [(0.0, 0.0), (w + 0.6, 0.0), ((w + 0.6) / 2, 0.38)], (o[0], yb + h + 0.13, o[2]),
                tuple(along), (0, 1, 0), 0.05)
        c = base + out * 0.035
        p.box("carved", (c[0], yb + h + 0.16, c[2]), (w + 0.62, 0.06, 0.06), rot=R, collide=False)
        p.box("carved", (c[0], yb - 0.2, c[2]), (w + 0.3, 0.22, 0.05), rot=R, collide=False)
        p.box("carved", (c[0], yb - 0.38, c[2]), (0.16, 0.16, 0.05), rot=R @ K.rot_z(PI / 4), collide=False)


def hang_sign(p: Piece, x, y, z, ry, emblem, arm=1.0):
    """A wrought-iron bracket out of the wall (local +z of ry = outward) with the trade's emblem hung from it (no
    lettering): pretzel, ox (a board with an ox head), hide, lens, flask, fleece."""
    at = _at(x, y, z, ry)
    p.box("metal", at(0, -0.3, 0.02), (0.14, 0.8, 0.04), ry=ry, collide=False)
    p.tube("metal", at(0, 0, 0.02), at(0, 0, arm), 0.022, n=6)
    p.tube("metal", at(0, -0.6, 0.02), at(0, -0.02, arm * 0.68), 0.016, n=6)
    p.mb.add_torus("metal", 0.12, 0.012, n_maj=10, n_min=4, rot=K.rot_y(ry) @ K.rot_z(PI / 2),
                   offset=at(0, -0.16, arm * 0.4))
    hz = arm * 0.8
    for sx in (-1, 1):
        p.tube("metal", at(0, 0, hz + sx * 0.12), at(0, -0.24, hz + sx * 0.12), 0.006, n=4)
    e = at(0, -0.6, hz)
    Re = K.rot_y(ry)
    if emblem == "pretzel":
        for sx in (-1, 1):
            p.mb.add_torus("brass", 0.15, 0.04, n_maj=14, n_min=6, rot=Re @ K.rot_z(PI / 2), offset=at(0, -0.48, hz + sx * 0.13))
        p.mb.add_torus("brass", 0.3, 0.045, n_maj=18, n_min=6, rot=Re @ K.rot_z(PI / 2), offset=at(0, -0.6, hz))
        p.tube("metal", at(0, -0.24, hz), at(0, -0.3, hz), 0.01, n=4)
    elif emblem == "ox":
        p.box("carved", e, (0.05, 0.5, 0.7), ry=ry, collide=False)
        for sx in (-1, 1):
            p.sphere("hide", at(sx * 0.07, -0.62, hz), 0.15, scale=(0.5, 1.2, 0.95), n=8)
            for sz in (-1, 1):
                p.tube("brass", at(sx * 0.06, -0.48, hz + sz * 0.1), at(sx * 0.06, -0.36, hz + sz * 0.26), 0.022, n=5)
    elif emblem == "hide":
        p.mb.add_torus("timber", 0.32, 0.03, n_maj=16, n_min=5, rot=Re @ K.rot_z(PI / 2), offset=at(0, -0.6, hz))
        p.box("hide", e, (0.02, 0.5, 0.5), ry=ry, collide=False)
    elif emblem == "lens":
        p.mb.add_torus("brass", 0.26, 0.035, n_maj=18, n_min=6, rot=Re @ K.rot_z(PI / 2), offset=e)
        p.mb.add_cylinder("lens", 0.24, 0.24, 0.03, n_seg=18, center=e, rot=Re @ K.rot_z(PI / 2))
        p.tube("brass", at(0, -0.86, hz), at(0, -1.05, hz), 0.025, n=6)
    elif emblem == "flask":
        p.lathe("vessel", [(0.0, -0.95), (0.2, -0.9), (0.26, -0.72), (0.2, -0.52), (0.07, -0.42), (0.06, -0.26),
                           (0.0, -0.26)], e[0], y, e[2], n=12)
    elif emblem == "fleece":
        p.sphere("fleece", e, 0.24, scale=(0.7, 0.75, 1.5), n=10)
        p.tube("brass", at(0, -0.3, hz - 0.3), at(0, -0.3, hz + 0.3), 0.02, n=5)


def pent(p: Piece, c0, c1, face_at, y_hi, depth, face="front", pitch=24.0):
    """A slated pent roof on two raking brackets along a wall face (over a shop sill)."""
    pa = math.radians(pitch)
    y_lo = y_hi - depth * math.tan(pa)
    L = depth / math.cos(pa)
    if face == "front":
        c = ((c0 + c1) / 2, (y_hi + y_lo) / 2 + 0.04, face_at + depth / 2)
        p.box("roof", c, (c1 - c0, 0.07, L + 0.1), rot=K.rot_x(pa), collide=False)
        for xx in (c0 + 0.15, c1 - 0.15):
            p.tube("timber", (xx, y_hi - 0.75, face_at + 0.02), (xx, y_lo + 0.03, face_at + depth * 0.85), 0.05, n=6)
            p.box("timber", (xx, y_hi - 0.2, face_at + depth / 2), (0.08, 0.08, depth), collide=False)
    else:
        raise ValueError(face)


def log_pile(p: Piece, x, z, L, ry=0.0, rows=4, per=5, r=0.09, y=None, name="firewood"):
    with p.fitting(name):
        y = p.y0 if y is None else y
        R = K.rot_y(ry)
        for j in range(rows):
            n = per - (j % 2)
            for i in range(n):
                lx = (i - (n - 1) / 2) * 2 * r + (r if j % 2 else 0.0) * 0.0
                c = R @ np.array([lx, 0, 0])
                p.mb.add_cylinder("timber", r, r * 0.95, L, n_seg=7, center=(x + c[0], y + r + j * r * 1.75, z + c[2]),
                                  rot=R @ K.rot_x(PI / 2))
        p._collide_box((x, y + rows * r * 0.9, z), (per * 2 * r, rows * r * 1.8, L), R)


def bread_rack(p: Piece, x, z, w, ry, y=None, levels=4, h=1.8, d=0.5, name="bread_rack"):
    """An open slatted rack (posts and boards) with loaves on every board."""
    with p.fitting(name):
        y = p.y0 if y is None else y
        at = _at(x, y, z, ry)
        for sx in (-1, 1):
            for sz in (-1, 1):
                p.box("timber", at(sx * (w / 2 - 0.03), h / 2, sz * (d / 2 - 0.03)), (0.05, h, 0.05), ry=ry, collide=False)
        for j in range(levels):
            yy = 0.3 + j * (h - 0.4) / max(1, levels - 1)
            p.box("plank", at(0, yy, 0), (w, 0.03, d), ry=ry, collide=False)
            n = max(2, int(w / 0.3))
            for i in range(n):
                c = at(-w / 2 + w * (i + 0.5) / n, yy + 0.08, 0.04 * ((i + j) % 3 - 1))
                p.sphere("earth", c, 0.11, scale=(1.25, 0.6, 0.85), n=7)
        p._collide_box(at(0, h / 2, 0), (w, h, d), K.rot_y(ry))


def parapet(p: Piece, ox0, oz0, ox1, oz1, y, h=0.7, t=0.3):
    for (c, sz) in ((((ox0 + ox1) / 2, oz1 - t / 2), (ox1 - ox0, t)), (((ox0 + ox1) / 2, oz0 + t / 2), (ox1 - ox0, t)),
                    ((ox0 + t / 2, (oz0 + oz1) / 2), (t, oz1 - oz0 - 2 * t)), ((ox1 - t / 2, (oz0 + oz1) / 2), (t, oz1 - oz0 - 2 * t))):
        p.box("wall", (c[0], y + h / 2, c[1]), (sz[0], h, sz[1]))
        p.box("trim", (c[0], y + h + 0.05, c[1]), (sz[0] + 0.08, 0.1, sz[1] + 0.08), collide=False)


def chimney(p: Piece, x, z, y0, y1, s=0.62, role="trim"):
    p.box(role, (x, (y0 + y1) / 2, z), (s, y1 - y0, s))
    p.box(role, (x, y1 + 0.06, z), (s + 0.14, 0.12, s + 0.14), collide=False)
    p.box("kbrick" if "kbrick" in p.mats else role, (x, y1 + 0.3, z), (s * 0.5, 0.36, s * 0.5), collide=False)


def roof_top(st, half, y, s, roof_t=0.16):
    """The slates' top surface at horizontal distance s from the ridge line of a style-pitched gable (eave y)."""
    pa = math.radians(st.pitch_deg)
    return y + half * math.tan(pa) - s * math.tan(pa) + roof_t / math.cos(pa)


def rename_room(p: Piece, old, new_):
    for r in p.rooms:
        if r["name"] == old:
            r["name"] = new_


# ----------------------------------------------------------------------------------------------------------------------
# 1. hl_rep_bakery
# ----------------------------------------------------------------------------------------------------------------------
def hl_rep_bakery() -> Piece:
    W, D = 9.0, 11.0
    p = K._new("hl_rep_bakery", CUL, "bakery", style=ST_CROW, name="Republican bakery",
               source=src("hl_rep_bakery", "9 x 11 m, two storeys and loft", "bakers",
                          "the shop-row stand-in hl_rep_shops has no oven"),
               ruling=f"{RIDE} (hl_rep_bakery); {HLT} bakers")
    p.io = io_for("bakery", "bakers", f"{RIDE} (hl_rep_bakery); {HLT} bakers",
                  inputs=["flour", "rye_flour", "water", "salt", "yeast", "firewood"],
                  outputs=["bread", "rye_loaves", "pretzels"], station="oven",
                  process=["sack_hoist", "flour_loft", "flour_chute", "kneading_trough", "proving_rack", "oven",
                           "cooling_rack", "shop_counter"])
    use(p, "brass", "carved")
    st = p.style
    t = st.wall_t
    ix0, iz0, ix1, iz1 = -W / 2 + t, -D / 2 + t, W / 2 - t, D / 2 - t
    s = K.build_shell(p, W, D, storeys=2, roof="gable", roof_axis="z",
                      front=[Opening(-2.0, kind="door", style="banded"),
                             Opening(1.7, kind="window", w=2.0, h=1.4, sill=0.8, arch="flat", shutters=True)],
                      right=[Opening(1.8, kind="door", style="banded")],          # right wall u = -z: door at z = -1.8
                      stair={"x": ix0 + 0.55, "z": iz0 + 0.5, "dir": "+z", "w": 1.0}, room_name="bakehouse", fixtures=2)
    y0, y1, top = s.floors[0], s.floors[1], s.top
    rename_room(p, "bakehouse_1", "flour_loft")
    crow_gables(p, -W / 2, -D / 2, W / 2, D / 2, top, "z")
    # stair well rails on the loft (the open side and the back end; the flight leaves at +z)
    hole = (ix0, iz0 + 0.2, ix0 + 1.35, iz0 + 0.5 + 18 * 0.28 + 0.05)        # the kernel's well (0.3 m round the flight)
    p.balustrade((hole[2], hole[1]), (hole[2], hole[3] - 0.05), y1)
    p.balustrade((hole[0] + 0.05, hole[1]), (hole[2], hole[1]), y1)
    # ---- ground: process from the loft chute round to the shop sill ----
    # twin vaulted ovens on the back wall under one stone hood and stack
    p.oven_beehive(-0.9, iz0 + 1.25, r=1.0, ry=0.0)
    p.oven_beehive(2.0, iz0 + 1.25, r=1.0, ry=0.0)
    p.box("trim", (0.55, y0 + 2.75, iz0 + 0.62), (5.3, 0.55, 1.24))
    p.box("trim", (0.55, y0 + 2.43, iz0 + 1.22), (5.4, 0.1, 0.12), collide=False)
    # the hood's flue: up through the flour loft (between its two sack stacks) and out at the ridge, 0.9 m clear of it,
    # capped (the kernel's flue, built at compile through the topmost roof over it, as hearth() / furnace() take
    # theirs); clear of the crow gable, inside which the old stack stood and did not show over the roof (the gable's
    # blocks, within 1.2 m, would read as a stack of the builder's own: stack_check=False)
    p._flue_req(0.3, iz0 + 0.62, y0 + 3.02, 0.62, 0.62, 0.0, "trim", "oven", stack_check=False)
    for ox in (-0.9, 2.0):
        p.tube("earth", (ox, y0 + 2.1, iz0 + 1.05), (ox, y0 + 2.5, iz0 + 0.9), 0.1, n=8)
    # firewood stack beside the ovens, by the side door
    log_pile(p, ix1 - 0.4, iz0 + 1.1, 1.5, ry=0.0, rows=5, per=4, y=y0)
    # flour chute from the loft to the kneading trough
    with p.fitting("kneading_trough"):
        tx, tz = -1.6, -0.7
        for sx_ in (-0.8, 0.8):
            for sz_ in (-0.25, 0.25):
                p.box("timber", (tx + sx_, y0 + 0.32, tz + sz_), (0.07, 0.64, 0.07), collide=False)
        p.box("plank", (tx, y0 + 0.78, tz), (1.8, 0.3, 0.62))
        p.box("fireclay" if "fireclay" in p.mats else "earth", (tx, y0 + 0.9, tz), (1.6, 0.04, 0.5), collide=False)
        p.tube("plank", (tx + 0.6, y1 - 0.2, tz - 0.1), (tx + 0.6, y0 + 1.25, tz - 0.05), 0.13, n=6)
        p.box("plank", (tx + 0.6, y1 - 0.12, tz - 0.1), (0.5, 0.2, 0.5), collide=False)
    # proving rack, shaping table, cooling rack and the shop counter behind the sill window
    bread_rack(p, ix1 - 0.3, 1.0, 1.6, -PI / 2, y=y0, name="proving_rack")
    p.table(0.9, 0.6, 2.0, 0.9, 0.86)
    with p.fitting("loaves_on_table"):
        for i in range(6):
            p.sphere("earth", (0.2 + 0.28 * i, y0 + 0.92, 0.6 + 0.12 * (i % 2)), 0.1, scale=(1.3, 0.6, 0.85), n=7)
    bread_rack(p, ix0 + 0.3, 3.4, 1.8, PI / 2, y=y0, name="cooling_rack")
    p.counter(1.7, iz1 - 0.55, 2.2, 0.6, 0.95)
    with p.fitting("counter_goods"):
        for i in range(5):
            p.sphere("earth", (0.9 + 0.35 * i, y0 + 1.0, iz1 - 0.5), 0.1, scale=(1.3, 0.6, 0.85), n=7)
        p.mb.add_torus("earth", 0.1, 0.03, n_maj=10, n_min=5, offset=(2.5, y0 + 0.98, iz1 - 0.74))
    p.sacks(ix1 - 1.4, iz1 - 2.3, 2)
    p.room("shop", ix0, 2.4, ix1, iz1, y0, y1 - 0.2, fixtures=1)
    # ---- the flour loft: sacks, bins, the hoist door (front gable) ----
    p.sacks(-1.0, iz0 + 0.6, 6, y=y1)
    p.sacks(1.6, iz0 + 0.6, 4, y=y1)
    p.crates(2.4, 2.8, 3, y=y1, s=0.6)
    with p.fitting("flour_bin"):
        p.box("plank", (-1.0, y1 + 0.5, -0.8), (1.4, 1.0, 0.9))
        p.box("plank", (-1.0, y1 + 1.02, -0.8), (1.5, 0.05, 1.0), collide=False)
    # sack hoist: a beam out of the front gable with its wheel and rope over the loft window
    yb = top + 1.3
    p.box("timber", (0.0, yb, D / 2 + 0.1), (0.22, 0.24, 2.0), collide=False)
    p.mb.add_torus("timber", 0.25, 0.04, n_maj=14, n_min=5, axis="x", offset=(0.0, yb - 0.3, D / 2 + 0.85))
    p.tube("timber", (-0.04, yb - 0.12, D / 2 + 0.85), (0.04, yb - 0.12, D / 2 + 0.85), 0.02, n=4)
    p.tube("timber", (0.0, yb - 0.55, D / 2 + 1.1), (0.0, y1 + 0.9, D / 2 + 1.1), 0.012, n=4)
    p.mb.add_torus("metal", 0.07, 0.012, n_maj=8, n_min=4, axis="x", offset=(0.0, y1 + 0.82, D / 2 + 1.1))
    # outside: the pretzel, a bench under the sill, the wood store pent on the right
    hang_sign(p, -0.55, y0 + 3.05, D / 2, 0.0, "pretzel")
    pent(p, 0.6, 2.8, D / 2, y0 + 2.75, 0.85)
    p.bench(-3.4, D / 2 + 0.45, 1.6, 0.4, 0.45, y=0.0)
    log_pile(p, W / 2 + 0.45, 2.4, 2.6, ry=PI / 2, rows=5, per=4, y=0.0, name="woodstack")
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 2. hl_rep_butcher
# ----------------------------------------------------------------------------------------------------------------------
def hl_rep_butcher() -> Piece:
    W, D = 8.4, 12.0
    p = K._new("hl_rep_butcher", CUL, "butcher", style=ST_CROW, name="Republican butcher's shambles",
               source=src("hl_rep_butcher", "8.4 x 12 m and pen", "butchers",
                          "the market-hall stand-in hl_rep_market_hall has no shambles"))
    p.io = io_for("butcher", "butchers", f"{RIDE} (hl_rep_butcher); {HLT} butchers",
                  inputs=["livestock", "salt", "firewood", "smoke_wood"],
                  outputs=["meat", "smoked_ham", "sausage", "hides", "tallow", "bone"], station="butcher_block",
                  process=["pen", "killing_hoist", "scald_copper", "cooling_rail", "butcher_block", "salting_trough",
                           "smoke_loft", "shutter_counter"])
    use(p, "brass", "carved")
    st = p.style
    t = st.wall_t
    ix0, iz0, ix1, iz1 = -W / 2 + t, -D / 2 + t, W / 2 - t, D / 2 - t
    s = K.build_shell(p, W, D, storeys=1, roof="gable", roof_axis="z",
                      front=[Opening(-2.2, kind="door", style="banded"),
                             Opening(1.5, kind="window", w=2.4, h=1.3, sill=0.85, arch="flat", shutters=True)],
                      back=[Opening(2.0, kind="door", style="banded")],           # back wall u = -x: door at x = -2.0
                      room_name="shop", fixtures=1)
    y0, top = s.floors[0], s.top
    crow_gables(p, -W / 2, -D / 2, W / 2, D / 2, top, "z")
    # partition: killing room behind, the shop in front, a door on the aisle
    zpart(p, 0.0, ix0, ix1, top - y0 - 0.02, doors=[(-2.2, door(out=1, approach=1.4, inside=1.4))])
    p.room("killing_room", ix0, iz0, ix1, -0.12, y0, top - 0.02, fixtures=1)
    # ---- killing room ----
    with p.fitting("hoist"):
        hx, hz = 1.3, -3.4
        for xx in (0.2, 2.4):
            p.box("timber", (xx, y0 + 1.55, hz), (0.2, 3.1, 0.2))
        p.box("timber", (hx, y0 + 3.0, hz), (2.5, 0.2, 0.22), collide=False)
        p.mb.add_torus("timber", 0.16, 0.04, n_maj=12, n_min=5, axis="z", offset=(hx, y0 + 2.75, hz))
        p.tube("metal", (hx, y0 + 2.62, hz), (hx, y0 + 2.05, hz), 0.012, n=4)
        p.box("metal", (hx, y0 + 2.0, hz), (0.8, 0.05, 0.05), collide=False)          # gambrel
        p.sphere("hide", (hx, y0 + 1.35, hz), 0.34, scale=(0.9, 2.0, 0.6), n=10)
        p.box("liquid", (hx, y0 + 0.006, (hz + iz0) / 2), (0.16, 0.012, hz - iz0 + 0.3), collide=False)   # gutter
    p.hearth(ix1 - 0.55, -1.5, w=1.2, d=0.9, ry=-PI / 2, hood=True, flue_to=False)    # chimney() below
    p.vat(ix1 - 0.55, -1.5, r=0.42, h=0.55, y=y0 + 0.25, role="bronze")
    chimney(p, ix1 - 0.4, -1.5, y0 + 2.85, roof_top(st, W / 2, top, ix1 - 0.71) + 0.9, s=0.6)
    p.hooks_rail((ix1 - 0.45, y0 + 2.6, iz0 + 0.4), (ix1 - 0.45, y0 + 2.6, -2.7), n=5, carcass=3)
    p.rack(0.9, iz0 + 0.12, 1.4, 1.6, y=y0)
    p.vat(-0.5, iz0 + 0.6, r=0.38, h=0.5)
    p.barrel(ix0 + 0.4, -0.8)
    p.barrel(ix0 + 0.4, -1.6)
    # ---- the shop ----
    p.block(0.0, 2.2)
    p.block(1.7, 2.5)
    p.trough(ix1 - 0.3, 2.3, 1.6, ry=PI / 2)
    p.shelves(ix0 + 0.2, 2.5, 1.8, 0.4, 2.0, ry=PI / 2, goods="jars")
    p.counter(1.5, iz1 - 0.55, 2.4, 0.6, 0.95)
    with p.fitting("scales"):
        p.cyl("brass", 2.4, y0 + 0.95, iz1 - 0.55, 0.03, 0.45, n=6, collide=False)
        p.box("brass", (2.4, y0 + 1.4, iz1 - 0.55), (0.6, 0.03, 0.03), collide=False)
        for sx in (-1, 1):
            p.cyl("brass", 2.4 + sx * 0.28, y0 + 1.12, iz1 - 0.55, 0.12, 0.02, n=10, collide=False)
            p.tube("brass", (2.4 + sx * 0.28, y0 + 1.14, iz1 - 0.55), (2.4 + sx * 0.28, y0 + 1.4, iz1 - 0.55), 0.004, n=3)
    p.hooks_rail((0.4, y0 + 2.7, iz1 - 1.3), (2.8, y0 + 2.7, iz1 - 1.3), n=6, carcass=3)
    # the smoke loft: hams on a rail in the roof, hung from the rafters
    ys = top + 1.3
    with p.fitting("smoke_loft"):
        p.tube("metal", (-2.2, ys, 1.8), (2.2, ys, 1.8), 0.025, n=6)
        for xx in (-2.2, 2.2):
            p.tube("metal", (xx, ys, 1.8), (xx, roof_top(st, W / 2, top, abs(xx)) - 0.3, 1.8), 0.015, n=4)
        for i in range(7):
            xx = -1.9 + i * 0.63
            p.tube("metal", (xx, ys, 1.8), (xx, ys - 0.2, 1.8), 0.006, n=3)
            p.sphere("hide", (xx, ys - 0.5, 1.8), 0.15, scale=(0.9, 1.9, 0.7), n=8)
    # ---- outside: pen with its gate and trough behind, sign, pent over the counter ----
    p.box("earth", (0.0, 0.012, -D / 2 - 2.0), (W - 0.6, 0.024, 3.6), collide=False)
    p.pen(-W / 2 + 0.3, -D / 2 - 3.9, W / 2 - 0.3, -D / 2 - 0.15, h=1.2, y=0.0, gate_side="back", gate_w=1.6, skip=("front",))
    p.trough(1.9, -D / 2 - 3.2, 1.4, y=0.0)
    p.post(1.0, -D / 2 - 1.0, 1.2, 0.18, y0=0.0)
    p.mb.add_torus("metal", 0.07, 0.012, n_maj=8, n_min=4, axis="z", offset=(1.0, 1.0, -D / 2 - 0.9))
    hang_sign(p, -0.55, y0 + 3.0, D / 2, 0.0, "ox")
    pent(p, 0.15, 2.85, D / 2, y0 + 2.65, 0.9)
    p.room("pen", -W / 2 + 0.3, -D / 2 - 3.9, W / 2 - 0.3, -D / 2, 0.0, 2.5, enclosed=False, fixtures=0)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 3. hl_rep_tannery
# ----------------------------------------------------------------------------------------------------------------------
def hl_rep_tannery() -> Piece:
    W, D, HD = 15.0, 13.5, 5.5
    p = K._new("hl_rep_tannery", CUL, "tannery", style=ST_CROW, name="Republican tannery",
               source=src("hl_rep_tannery", "15 x 13.5 m: beam house and pit yard", "tanners",
                          "the craft-yard stand-in hl_rep_workshop_a (wheelwright's) has no pits"))
    p.io = io_for("tannery", "tanners", f"{RIDE} (hl_rep_tannery); {HLT} tanners",
                  inputs=["hides", "oak_bark", "spruce_bark", "lime", "water", "tallow"],
                  outputs=["leather", "harness_leather", "hair"], station="tan_pit",
                  process=["yard_gate", "soak_pit", "lime_pit", "beam_house_fleshing", "bating_vat", "bark_mill",
                           "tan_pits", "hide_racks", "currying_table"])
    use(p, "bark", "lime", "carved")
    st = p.style
    t = st.wall_t
    oz_bh0, oz_bh1 = -D / 2, -D / 2 + HD
    p.ground_slab(-W / 2, -D / 2, W / 2, D / 2, h=0.08, role="paving", top_role=None)
    s = K.build_shell(p, W, HD, cx=0.0, cz=(oz_bh0 + oz_bh1) / 2, plinth=False, roof="gable", roof_axis="x",
                      front=[Opening(-4.2, kind="door", style="banded"), Opening(4.2, kind="door", style="banded")],
                      room_name="beam_house", fixtures=2)
    y0, top = p.y0, s.top
    crow_gables(p, -W / 2, oz_bh0, W / 2, oz_bh1, top, "x")
    tc = st.wall_t * 0.8
    p.compound_wall(-W / 2 + tc / 2, oz_bh1, W / 2 - tc / 2, D / 2 - tc / 2, 2.4,
                    gates={"front": [Opening(0.0, kind="gate", w=2.4)]}, skip=("back",))
    # ---- beam house: bating vat, fleshing beams, currying table, leather store ----
    p.vat(s.x0 + 0.9, s.z0 + 1.1, r=0.65, h=0.9)
    for i, xx in enumerate((-2.2, -0.4, 1.4)):
        with p.fitting(f"fleshing_beam_{i}"):
            # the beam's low end rests on the floor by the wall, the high end on splayed legs at the worker's side
            p.mb.add_cylinder("timber", 0.17, 0.17, 1.9, n_seg=10, center=(xx, y0 + 0.62, s.z0 + 1.2),
                              rot=K.rot_x(PI / 2 - 0.45))
            ztop = s.z0 + 1.85
            ybeam = y0 + 0.62 + (ztop - (s.z0 + 1.2)) * math.tan(0.45) - 0.15
            for sx in (-0.2, 0.2):
                p.tube("timber", (xx + sx * 0.4, ybeam, ztop), (xx + sx, y0, ztop + 0.12), 0.04, n=5)
            p.box("hide", (xx, y0 + 0.85, s.z0 + 1.15), (0.5, 0.03, 1.2), rot=K.rot_x(-0.45), collide=False)
            p._collide_box((xx, y0 + 0.5, s.z0 + 1.2), (0.45, 1.0, 1.7), None)
    p.table(2.6, s.z0 + 1.0, 1.8, 0.8, 0.9)
    with p.fitting("leather_rolls"):
        for i in range(5):
            p.mb.add_cylinder("hide", 0.16, 0.16, 1.1, n_seg=10, center=(s.x1 - 0.9, y0 + 0.16 + 0.3 * (i // 3), s.z0 + 0.4 + 0.33 * (i % 3) + 0.15 * (i // 3)),
                              rot=K.rot_z(PI / 2))
        p._collide_box((s.x1 - 0.9, y0 + 0.35, s.z0 + 0.8), (1.1, 0.7, 1.1), None)
    p.shelves(s.x1 - 0.2, s.z0 + 2.6, 1.4, 0.4, 2.0, ry=-PI / 2, goods="jars")
    p.sacks(s.x0 + 0.5, s.z1 - 1.2, 2)
    # hides drying in the roof void over the beams
    with p.fitting("loft_hides"):
        for k, zz in enumerate((s.z0 + 0.9, s.z0 + 2.5)):
            yy = top + 0.6
            p.tube("timber", (-5.0, yy, zz), (5.0, yy, zz), 0.04, n=6)
            for i in range(6):
                p.box("hide", (-4.2 + i * 1.65, yy - 0.36, zz + 0.03), (0.95, 0.66, 0.02), collide=False)
                p.box("hide", (-4.2 + i * 1.65, yy - 0.02, zz + 0.03), (0.95, 0.04, 0.1), collide=False)
    # ---- the yard (gate at the front, beam-house doors on the yard at x = +-4.2) ----
    yz0, yz1 = oz_bh1 + 0.1, D / 2 - tc
    p.pit(-W / 2 + 1.5, yz0 + 1.5, 1.8, 1.4, 0.65, y=0.08)                        # soak pit (water)
    p.pit(-W / 2 + 1.5, yz0 + 3.6, 1.8, 1.4, 0.65, y=0.08, liquid=False)          # lime pit
    p.box("lime", (-W / 2 + 1.5, 0.08 + 0.56, yz0 + 3.6), (1.44, 0.02, 1.04), collide=False)
    p.box("lime", (-W / 2 + 1.5, 0.08 + 0.27, yz0 + 3.6), (1.44, 0.54, 1.04), collide=False)
    with p.fitting("bark_mill"):
        bx, bz = -2.3, yz0 + 2.7
        p.lathe("trim", [(1.05, 0.0), (1.05, 0.45), (0.95, 0.45), (0.95, 0.12), (0.35, 0.12), (0.35, 0.45), (0.25, 0.45),
                         (0.25, 0.0)], bx, 0.08, bz, n=18, smooth=False)
        p.box("bark", (bx, 0.08 + 0.15, bz), (1.0, 0.06, 1.0), ry=0.3, collide=False)
        p.cyl("timber", bx, 0.08, bz, 0.12, 1.6, n=8, collide=False)
        p.mb.add_cylinder("trim", 0.5, 0.5, 0.3, n_seg=14, center=(bx + 0.62, 0.08 + 0.6, bz), rot=K.rot_x(PI / 2))
        p.tube("timber", (bx, 0.08 + 0.6, bz), (bx + 0.85, 0.08 + 0.6, bz), 0.05, n=6)
        p.tube("timber", (bx, 0.08 + 1.4, bz), (bx + 1.9, 0.08 + 1.05, bz), 0.06, n=6)      # the sweep
        p._collide_box((bx, 0.08 + 0.3, bz), (2.1, 0.6, 2.1), None)
    with p.fitting("bark_stack"):
        for k in range(4):
            p.box("bark", (W / 2 - 1.4, 0.08 + 0.15 + k * 0.28, oz_bh1 + 0.8), (1.6, 0.26, 1.0), ry=0.08 * (k % 2), chamfer=True)
    for i, xx in enumerate((2.3, 4.7)):                  # four tan pits, clear of the beam-house door lanes
        for j, zz in enumerate((yz0 + 3.55, yz0 + 5.45)):
            p.pit(xx, zz, 1.9, 1.4, 0.65, y=0.08)
    p.rack(-3.4, yz1 - 0.55, 1.9, 2.0, y=0.08, hangs="hide")
    p.rack(-5.6, yz1 - 0.55, 1.9, 2.0, y=0.08, hangs="hide")
    p.room("yard", -W / 2, oz_bh1, W / 2, D / 2, 0.08, 3.0, enclosed=False, fixtures=0)
    hang_sign(p, 1.9, 2.25, D / 2, 0.0, "hide", arm=0.8)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 4. hl_rep_clockwork_optics
# ----------------------------------------------------------------------------------------------------------------------
def hl_rep_clockwork_optics() -> Piece:
    W, D = 12.0, 9.0
    st = style(CUL, upper_h=3.2)
    p = new("hl_rep_clockwork_optics", st, "Urverkstad clockwork and optics atelier",
            src("hl_rep_clockwork_optics", "12 x 9 x 7.5 m, transit dome", "smiths and craftsmen",
                f"{CS} s2.1B works table (clockwork-and-optics-bench: Iron Republic Urverkstad, Roketstad)"),
            "clockwork_optics", wealth=0.7)
    p.io = io_for(None, "smiths and craftsmen", f"{CS} s2.1B works table (clockwork-and-optics-bench); {RIDE} (hl_rep_clockwork_optics)",
                  inputs=["spring_steel", "brass", "optical_glass", "quartz", "ruby_bearings", "jade_bearings", "machine_wax", "water_power"],
                  outputs=["precision_tools", "clocks", "theodolites", "lenses", "firearm_locks"], station="lens_grinding_lap",
                  process=["tempering_hearth", "line_shaft", "lens_grinding_laps", "polishing_table", "clock_benches",
                           "transit_instrument"])
    use(p, "render", "carved", "brass", "copper", "lens", "kbrick")
    t = st.wall_t
    ox0, oz0, ox1, oz1 = -W / 2, -D / 2, W / 2, D / 2
    y0 = p.ground_slab(ox0 - 0.15, oz0 - 0.15, ox1 + 0.15, oz1 + 0.15)
    H1, H2 = 3.6, 3.2
    y1, top = y0 + H1, y0 + H1 + H2
    ix0, iz0, ix1, iz1 = ox0 + t, oz0 + t, ox1 - t, oz1 - t
    big = dict(w=1.3, h=1.9, sill=0.8)
    walls(p, ox0, oz0, ox1, oz1, H1,
          front=[(-3.6, door(style="banded")), (-5.1, win(w=0.6, h=1.2, sill=1.1)), (0.2, win(**big)), (2.4, win(**big)),
                 (4.6, win(**big))],
          back=[(-4.0, win()), (0.6, win(w=1.0, h=1.5, sill=1.25)), (2.4, win(w=1.0, h=1.5, sill=1.25)),
                (4.2, win(w=1.0, h=1.5, sill=1.25))],
          left=[(-3.1, win())], right=[(1.4, win()), (3.2, win(w=0.6, h=1.0, sill=1.4))])
    up = dict(w=0.9, h=1.4, sill=0.85, arch="flat", shutters=True)
    walls(p, ox0, oz0, ox1, oz1, H2, y0=y1, role="render", probe=False,
          front=[(x, win(**up)) for x in (-3.6, -1.2, 1.2, 3.6)],
          back=[(x, win(**up)) for x in (-3.6, 0.0, 3.6)],
          left=[(z, win(**up)) for z in (-2.0, 2.0)], right=[(z, win(**up)) for z in (-2.0, 2.0)])
    # stair (tempering room, along the left wall) and floors
    sr = p.stairs(ix0 + 0.55, -2.0, "+z", 1.0, y0, y1)
    hole = sr["hole"]
    p.floor(ix0, iz0, ix1, iz1, y1, holes=[hole])
    p.balustrade((hole[2], hole[1]), (hole[2], hole[3] - 1.3), y1)
    p.balustrade((hole[0] + 0.05, hole[1]), (hole[2], hole[1]), y1)
    # the roof terrace (with the transit hole), parapet, frieze, cornice and the copper transit dome
    dcx, dcz, dr = 2.4, -0.4, 1.75
    p.floor(ox0, oz0, ox1, oz1, top + 0.25, t=0.25, holes=[(dcx - 1.0, dcz - 1.0, dcx + 1.0, dcz + 1.0)], role="paving",
            under_role="wall_in")
    parapet(p, ox0, oz0, ox1, oz1, top + 0.25, h=0.65)
    p.cornice(ox0, oz0, ox1, oz1, top - 0.05, h=0.26, proj=0.14)
    p.band(ox0, oz0, ox1, oz1, top - 0.5, 0.4)
    p.band(ox0, oz0, ox1, oz1, y1 - 0.38, 0.28)
    crown = p.roof_dome(dcx, dcz, dr, top + 0.25, rise=1.6, drum_h=0.9, role="copper", drum_role="wall")
    # the observing slit: two brass shutter rails over the dome toward the south (+z) and the shutter
    yb = top + 0.25 + 0.9
    for sx in (-0.22, 0.22):
        pts = []
        for k in range(9):
            a = 0.5 * PI * k / 8
            pts.append((dcx + sx, yb + 1.6 * math.sin(a) + 0.03, dcz + dr * math.cos(a) + 0.03 * math.cos(a)))
        p.mb.add_polyline_tube("brass", pts, 0.035, n_seg=5)
    _ = crown
    half_timber(p, ox0, oz0, ox1, oz1, y1, top - 0.5)
    nalichniki(p, y1 - 0.01, top)
    # ---- tempering room (left): hearth, anvil, quench, spring-coiling bench, bar stock ----
    xpart(p, -1.6, iz0, iz1, H1 - 0.2, doors=[(1.4, door(out=1, approach=1.3, inside=1.3))])
    p.hearth(-4.4, iz0 + 0.45, w=1.2, d=0.8, ry=0.0, hood=True, flue_to=False)       # chimney() below
    chimney(p, -4.4, iz0 + 0.32, y0 + 2.5, top + 1.4, s=0.55, role="trim")
    p.anvil(-3.2, iz0 + 1.6)
    p.trough(-2.5, iz0 + 0.4, 1.0)
    p.table(-3.7, -0.5, 1.3, 0.6, 0.9)
    with p.fitting("vice"):
        p.box("metal", (-3.2, y0 + 1.0, -0.5), (0.16, 0.2, 0.22), collide=False)
        p.mb.add_torus("metal", 0.12, 0.012, n_maj=10, n_min=4, axis="y", offset=(-3.9, y0 + 0.92, -0.5))
    p.rack(-2.4, iz1 - 0.35, 1.2, 1.6, hangs=None)
    p.room("tempering_room", ix0, iz0, -1.72, iz1, y0, y1 - 0.2, fixtures=1)
    # ---- grinding room (right): wheel axle -> belt -> line shaft -> laps on the back bench ----
    zb = iz0 + 0.45
    p.table(2.2, zb, 5.0, 0.8, 0.9)
    with p.fitting("laps"):
        for xx in (0.6, 2.2, 3.8):
            p.cyl("metal", xx, y0 + 0.9, zb, 0.25, 0.07, n=16, collide=False)
            p.cyl("lens", xx, y0 + 0.97, zb, 0.09, 0.025, n=12, collide=False)
            p.tube("metal", (xx, y0 + 0.97, zb), (xx, y0 + 1.55, zb), 0.025, n=6)
            p.cyl("brass", xx, y0 + 1.5, zb, 0.12, 0.07, n=12, collide=False)
            p.box("hide", (xx + 0.1, (y0 + 1.53 + y0 + 3.15) / 2, zb), (0.03, 3.15 - 1.53, 0.08), collide=False)
    ysh = y0 + 3.2
    with p.fitting("line_shaft"):
        p.mb.add_cylinder("metal", 0.04, 0.04, 6.6, n_seg=8, center=(2.25, ysh, zb), rot=K.rot_z(PI / 2))
        for xx in (-0.9, 1.4, 3.0, 5.1):
            p.tube("metal", (xx, y1 - 0.18, zb), (xx, ysh, zb), 0.02, n=4)
        for xx in (0.7, 2.3, 3.9, 5.3):
            p.mb.add_cylinder("timber", 0.22 if xx < 5 else 0.34, 0.22 if xx < 5 else 0.34, 0.1, n_seg=14, center=(xx, ysh, zb),
                              rot=K.rot_z(PI / 2))
        wy = 2.1                                    # the waterwheel's axle (r 2.0 + 0.1) through the right wall
        p.mb.add_cylinder("metal", 0.1, 0.1, 1.7, n_seg=10, center=(ox1 - 0.05, wy, zb), rot=K.rot_z(PI / 2))
        p.mb.add_cylinder("timber", 0.5, 0.5, 0.12, n_seg=16, center=(5.3, wy, zb), rot=K.rot_z(PI / 2))
        p.box("hide", (5.25, (wy + 0.45 + ysh) / 2, zb + 0.05), (0.08, ysh - wy - 0.35, 0.03), collide=False)
    p.table(1.6, -0.5, 1.8, 0.9, 0.86)
    with p.fitting("pitch_laps"):
        for xx in (1.1, 1.7, 2.3):
            p.cyl("coal" if "coal" in p.mats else "metal", xx, y0 + 0.86, -0.5, 0.17, 0.06, n=12, collide=False)
        p.cyl("earth", 1.6, y0 + 0.86, -0.15, 0.06, 0.08, n=8, collide=False)
    p.vat(4.6, -1.6, r=0.35, h=0.7)
    p.shelves(ix1 - 0.22, 1.6, 1.8, 0.4, 2.0, ry=-PI / 2, goods="jars")
    with p.fitting("brass_lathe"):
        p.table(2.6, iz1 - 0.75, 2.2, 0.6, 0.9)
        p.box("metal", (1.8, y0 + 1.1, iz1 - 0.75), (0.35, 0.35, 0.35), collide=False)
        p.box("metal", (3.4, y0 + 1.05, iz1 - 0.75), (0.25, 0.28, 0.25), collide=False)
        p.tube("metal", (1.97, y0 + 1.12, iz1 - 0.75), (3.3, y0 + 1.12, iz1 - 0.75), 0.02, n=5)
    p.room("grinding_room", -1.48, iz0, ix1, iz1, y0, y1 - 0.2, fixtures=2)
    # ---- bench room upstairs: clockmakers' benches, a long-case clock, the transit instrument under the dome ----
    for xx in (-1.6, 0.6, 2.8):
        p.table(xx, iz1 - 0.5, 1.8, 0.7, 0.95, y=y1)
        with p.fitting(f"movement_{xx}"):
            p.box("metal", (xx - 0.6, y1 + 1.05, iz1 - 0.35), (0.14, 0.16, 0.18), collide=False)
            for k, (gx, gr) in enumerate(((0.0, 0.16), (0.28, 0.1), (0.46, 0.07))):
                p.cyl("brass", xx + gx, y1 + 0.95, iz1 - 0.55, gr, 0.015, n=14, collide=False)
            p.cyl("lens", xx + 0.3, y1 + 0.95, iz1 - 0.3, 0.05, 0.08, n=8, collide=False)
    with p.fitting("longcase_clock"):
        cx_, cz_ = ix1 - 0.3, -3.0
        p.box("plank", (cx_, y1 + 1.1, cz_), (0.42, 2.2, 0.55))
        p.mb.add_cylinder("brass", 0.2, 0.2, 0.02, n_seg=18, center=(cx_ - 0.22, y1 + 1.85, cz_), rot=K.rot_z(PI / 2))
        p.tube("brass", (cx_ - 0.23, y1 + 1.4, cz_), (cx_ - 0.23, y1 + 0.75, cz_), 0.008, n=4)
        p.cyl("brass", cx_ - 0.23, y1 + 0.66, cz_, 0.08, 0.02, n=10, collide=False)
    with p.fitting("treadle_lathe"):
        p.table(-2.6, iz0 + 0.5, 1.6, 0.6, 0.95, y=y1)
        p.mb.add_torus("metal", 0.32, 0.03, n_maj=16, n_min=5, axis="x", offset=(-3.25, y1 + 0.4, iz0 + 0.5))
        p.box("plank", (-2.6, y1 + 0.08, iz0 + 0.8), (0.5, 0.04, 0.25), collide=False)
    with p.fitting("transit_instrument"):
        p.box("trim", (dcx, y1 + 0.52, dcz), (0.6, 1.04, 0.6))
        for sz in (-0.22, 0.22):
            p.box("brass", (dcx, y1 + 1.2, dcz + sz), (0.08, 0.32, 0.05), collide=False)
        p.tube("brass", (dcx, y1 + 1.36, dcz - 0.22), (dcx, y1 + 1.36, dcz + 0.22), 0.025, n=6)
        p.tube("brass", (dcx, y1 + 0.95, dcz - 0.75), (dcx, y1 + 1.78, dcz + 0.7), 0.075, n=10)
        p.cyl("lens", dcx, y1 + 1.74, dcz + 0.66, 0.06, 0.02, n=8, collide=False)
    with p.fitting("theodolite"):
        tx, tz = 4.4, 2.2
        for k in range(3):
            a = k * 2 * PI / 3
            p.tube("timber", (tx, y1 + 1.2, tz), (tx + 0.45 * math.cos(a), y1 + 0.02, tz + 0.45 * math.sin(a)), 0.02, n=4)
        p.cyl("brass", tx, y1 + 1.2, tz, 0.12, 0.08, n=12, collide=False)
        p.box("brass", (tx, y1 + 1.4, tz), (0.08, 0.3, 0.2), collide=False)
        p.tube("brass", (tx, y1 + 1.5, tz - 0.22), (tx, y1 + 1.58, tz + 0.22), 0.035, n=8)
        p._collide_box((tx, y1 + 0.7, tz), (0.9, 1.4, 0.9), None)
    p.shelves(-0.6, iz0 + 0.22, 2.2, 0.4, 2.0, y=y1, goods="ledgers")
    p.room("bench_room", ix0, iz0, ix1, iz1, y1, top - 0.02, fixtures=2)
    # ---- the race: overshot wheel on the back of the right wall, flume, pit ----
    wz = zb
    p.waterwheel(ox1 + 0.65, wz, r=2.0, w=0.7, axis="x", y=0.0)
    p.box("plinth", (ox1 + 1.3, 0.35, wz - 0.5), (0.35, 0.7, 4.8))
    p.box("liquid", (ox1 + 0.6, 0.025, wz - 0.5), (1.1, 0.03, 4.8), collide=False)
    with p.fitting("flume"):
        fy = 4.35
        z_a, z_b = wz - 0.3, oz0 - 4.0
        L = z_a - z_b
        p.box("plank", (ox1 + 0.65, fy, (z_a + z_b) / 2), (0.8, 0.06, L))
        for sx in (-1, 1):
            p.box("plank", (ox1 + 0.65 + sx * 0.38, fy + 0.2, (z_a + z_b) / 2), (0.05, 0.4, L), collide=False)
        p.box("liquid", (ox1 + 0.65, fy + 0.12, (z_a + z_b) / 2), (0.7, 0.02, L - 0.1), collide=False)
        for zz in (oz0 - 1.4, oz0 - 3.6):
            for sx in (-1, 1):
                p.box("timber", (ox1 + 0.65 + sx * 0.45, (fy - 0.03) / 2, zz), (0.14, fy - 0.03, 0.14))
            p.box("timber", (ox1 + 0.65, fy - 0.1, zz), (1.1, 0.12, 0.14), collide=False)
    hang_sign(p, -2.3, y0 + 3.0, oz1, 0.0, "lens")
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 5. hl_rep_glassworks
# ----------------------------------------------------------------------------------------------------------------------
def pot_furnace(p: Piece, x, z, r, stack_to, y=None):
    """A round beehive pot furnace: masonry body over a sunk firebox (stoke arch at the back), three glory holes on the
    working side (+z), each showing its fireclay pot's lip, iron bands, and a square stack from the crown."""
    with p.fitting("pot_furnace"):
        y = p.y0 if y is None else y
        bh = 2.0
        prof = [(r, 0.0), (r, bh * 0.55), (r * 0.96, bh * 0.8), (r * 0.82, bh), (r * 0.55, bh + 0.55), (r * 0.3, bh + 0.8),
                (0.0, bh + 0.85)]
        p.lathe("kbrick", prof, x, y, z, n=20)
        for hh in (0.35, bh * 0.55):
            p.lathe("metal", [(r + 0.02, hh - 0.05), (r + 0.02, hh + 0.05)], x, y, z, n=20)
        for a in (-0.85, 0.0, 0.85):
            ax_, az_ = math.sin(a), math.cos(a)
            p.box("liquid", (x + r * ax_, y + 1.15, z + r * az_), (0.34, 0.3, 0.12), ry=a, collide=False)
            p.box("trim", (x + (r + 0.03) * ax_, y + 1.36, z + (r + 0.03) * az_), (0.5, 0.08, 0.12), ry=a, collide=False)
            p.box("trim", (x + (r + 0.12) * ax_, y + 0.95, z + (r + 0.12) * az_), (0.6, 0.06, 0.3), ry=a, collide=False)
            p.cyl("fireclay", x + (r - 0.2) * ax_, y + 1.0, z + (r - 0.2) * az_, 0.2, 0.18, n=10, collide=False)
        p.box("liquid", (x, y + 0.35, z - r - 0.005), (0.6, 0.5, 0.04), collide=False)
        p.box("trim", (x, (bh + 0.7 + stack_to) / 2 + y / 2 - y / 2, z), (0.9, stack_to - (y + bh + 0.7), 0.9))
        p.box("trim", (x, stack_to + 0.06, z), (1.04, 0.12, 1.04), collide=False)
        p._collide_box((x, y + bh / 2, z), (2 * r * 0.75, bh, 2 * r * 0.75), None)
        p.fixture((x, y + 1.1, z + r + 0.7), kind="hearth", floor_y=y, ceil_y=y + 3.5, rng=7.0, amp=1.1)


def hl_rep_glassworks() -> Piece:
    st = ST_CROW
    p = new("hl_rep_glassworks", st, "Republican optical and window glassworks",
            src("hl_rep_glassworks", "15 x 10 m, furnace hall 9.2 m", "industrial workers",
                f"{CS} s2.1B works table (glassworks: silica + alkali + lime + fuel + fireclay glass-pots)"),
            "glassworks", wealth=0.6)
    p.io = io_for(None, "industrial workers", f"{CS} s2.1B works table (glassworks & moonglass-furnace); {RIDE} (hl_rep_glassworks)",
                  inputs=["silica", "potash", "lime", "fuel", "fireclay_pots"],
                  outputs=["window_glass", "glassware", "phials", "lens_blanks"], station="pot_furnace",
                  process=["batch_mixing", "pot_arch", "pot_furnace", "marver_and_bench", "annealing_lehr",
                           "cutting_table", "packing_dispatch"])
    use(p, "kbrick", "fireclay", "sand", "coal", "vessel", "pane", "lime", "carved", "brass")
    t = st.wall_t
    W, D = 15.0, 10.0
    ox0, oz0, ox1, oz1 = -W / 2, -D / 2, W / 2, D / 2
    hx0, hx1 = -3.0, 3.6
    y0 = p.ground_slab(ox0 - 0.15, oz0 - 0.15, ox1 + 0.15, oz1 + 0.15)
    Hh, Hs = 5.0, 3.4
    yh, ys = y0 + Hh, y0 + Hs
    hc = (hx0 + hx1) / 2
    # furnace hall (main door first: the walk into the interior box)
    walls(p, hx0, oz0, hx1, oz1, Hh,
          front=[(hc, door(w=2.0, h=2.9, style="banded", pair=True)), (hc - 2.1, win(w=0.8, h=1.6, sill=2.4)),
                 (hc + 2.1, win(w=0.8, h=1.6, sill=2.4))],
          back=[(hc - 1.9, win(sill=2.2)), (hc + 1.9, win(sill=2.2))],
          left=[(2.6, door(out=1, inside=1.6))], right=[(2.6, door(out=-1, inside=1.6))])
    walls(p, ox0, oz0, hx0, oz1, Hs, front=[(-5.2, door(style="banded"))], back=[(-5.2, win())],
          left=[(-1.0, win())], skip=("right",))
    walls(p, hx1, oz0, ox1, oz1, Hs, front=[(5.6, door(style="banded"))], back=[(5.4, win(sill=1.3))],
          right=[(-0.5, win())], skip=("left",))
    p.roof_gable(hx0, oz0, hx1, oz1, yh, axis="z")
    crow_gables(p, hx0, oz0, hx1, oz1, yh, "z")
    p.roof_shed(ox0, oz0, hx0, oz1, ys, pitch=15.0, high="right", high_fill=False, oh_high=0.0)
    p.roof_shed(hx1, oz0, ox1, oz1, ys, pitch=15.0, high="left", high_fill=False, oh_high=0.0)
    p.band(hx0, oz0, hx1, oz1, yh - 0.45, 0.3, sides=("front", "back"))
    p.band(ox0, oz0, hx0, oz1, ys - 0.5, 0.28, sides=("front", "back", "left"))
    p.band(hx1, oz0, ox1, oz1, ys - 0.5, 0.28, sides=("front", "back", "right"))
    # ---- batch room (left): sand bin, potash and lime, mixing trough, fireclay pots drying ----
    bi = (ox0 + t, oz0 + t, hx0, oz1 - t)
    with p.fitting("sand_bin"):
        p.pit(-6.0, bi[1] + 0.75, 1.8, 1.3, 0.7, liquid=False)
        p.box("sand", (-6.0, y0 + 0.4, bi[1] + 0.75), (1.44, 0.8, 0.94), collide=False)
    p.sacks(-4.3, bi[1] + 0.35, 4)
    with p.fitting("lime_bin"):
        p.pit(-6.3, -1.4, 1.2, 1.0, 0.7, liquid=False)
        p.box("lime", (-6.3, y0 + 0.4, -1.4), (0.84, 0.8, 0.64), collide=False)
    p.table(-4.3, -1.2, 1.6, 0.8, 0.85)
    with p.fitting("batch_on_table"):
        p.box("sand", (-4.5, y0 + 0.9, -1.2), (0.9, 0.08, 0.5), collide=False)
        p.cyl("brass", -3.8, y0 + 0.85, -1.2, 0.14, 0.12, n=10, collide=False)
    with p.fitting("pot_shelf"):
        p.shelves(bi[0] + 0.22, 0.8, 1.8, 0.5, 1.6, ry=PI / 2, n=3, goods="none")
    p.room("batch_room", bi[0], bi[1], bi[2], bi[3], y0, ys - 0.05, fixtures=1)
    # ---- furnace hall ----
    hi = (hx0 + t, oz0 + t, hx1 - t, oz1 - t)
    rh = (hx1 - hx0) / 2
    stack_to = yh + rh * math.tan(math.radians(st.pitch_deg)) + 1.4
    pot_furnace(p, hc, -2.1, 1.65, stack_to)
    with p.fitting("pot_arch"):
        p.box("kbrick", (hi[0] + 0.7, y0 + 0.6, 0.6), (1.2, 1.2, 1.2))
        p.box("liquid", (hi[0] + 1.31, y0 + 0.45, 0.6), (0.02, 0.5, 0.6), collide=False)
        p.box("kbrick", (hi[0] + 0.5, y0 + 1.6, 0.5), (0.4, 0.8, 0.4))
    with p.fitting("marver"):
        p.table(hi[2] - 0.75, 1.05, 1.2, 0.6, 0.85, role="trim")
        p.box("metal", (hi[2] - 0.75, y0 + 0.86, 1.05), (1.1, 0.03, 0.5), collide=False)
    with p.fitting("gaffers_bench"):
        p.bench(hc + 0.6, 0.35, 1.6, 0.42, 0.5)
        for sx in (-1, 1):
            p.box("timber", (hc + 0.6 + sx * 0.75, y0 + 0.72, 0.35), (0.08, 0.06, 0.9), collide=False)
    with p.fitting("blowpipe_rack"):
        p.box("timber", (hi[2] - 0.12, y0 + 1.6, -2.6), (0.08, 0.1, 1.6), collide=False)
        for k in range(7):
            zz = -3.3 + k * 0.23
            p.tube("metal", (hi[2] - 0.2, y0 + 0.05, zz), (hi[2] - 0.1, y0 + 1.75, zz), 0.012, n=4)
        p._collide_box((hi[2] - 0.15, y0 + 0.9, -2.6), (0.3, 1.8, 1.6), None)
    with p.fitting("cullet_bin"):
        p.pit(hi[0] + 0.7, hi[1] + 0.55, 1.1, 0.8, 0.55, liquid=False)
        for k in range(8):
            p.box("vessel", (hi[0] + 0.45 + 0.07 * k, y0 + 0.3, hi[1] + 0.45 + 0.03 * (k % 3)), (0.12, 0.05, 0.1), ry=0.6 * k,
                  collide=False)
    p.vat(hi[2] - 0.6, hi[1] + 0.6, r=0.38, h=0.6)
    p.room("furnace_hall", hi[0], hi[1], hi[2], hi[3], y0, yh - 0.05, fixtures=2)
    # ---- annealing and cutting room (right) ----
    ai = (hx1, oz0 + t, ox1 - t, oz1 - t)
    with p.fitting("lehr"):
        L = ai[2] - ai[0] - 0.5
        lx = (ai[0] + ai[2]) / 2
        p.box("kbrick", (lx, y0 + 0.35, ai[1] + 0.55), (L, 0.7, 1.0))
        p.mb.add_lathe("kbrick", [(0.0, lx - L / 2), (0.5, lx - L / 2), (0.5, lx + L / 2), (0.0, lx + L / 2)], n_seg=8,
                       axis="x", smooth_radial=True, theta0=-PI / 2, theta1=PI / 2, offset=(0.0, y0 + 0.7, ai[1] + 0.55))
        p.box("metal", (lx - L / 2 - 0.02, y0 + 0.6, ai[1] + 0.55), (0.04, 0.6, 0.6), collide=False)
        p._collide_box((lx, y0 + 0.6, ai[1] + 0.55), (L, 1.2, 1.0), None)
    p.table(5.6, -1.3, 1.8, 1.0, 0.86)
    with p.fitting("window_glass"):
        for k in range(4):
            p.box("pane", (5.6, y0 + 0.88 + 0.012 * k, -1.3), (1.2 - 0.05 * k, 0.008, 0.8), ry=0.05 * k, collide=False)
        p.box("metal", (5.1, y0 + 0.9, -0.95), (0.5, 0.01, 0.02), collide=False)
    with p.fitting("crown_rack"):
        p.box("timber", (ai[2] - 0.25, y0 + 0.45, 1.2), (0.4, 0.9, 1.6))
        for k in range(6):
            p.mb.add_cylinder("pane", 0.42, 0.42, 0.01, n_seg=16, center=(ai[2] - 0.25, y0 + 1.33, 0.6 + 0.24 * k),
                              rot=K.rot_x(PI / 2) @ K.rot_z(0.15))
    with p.fitting("vessel_shelf"):
        sxz = (ai[0] + 0.25, -1.3)
        p.box("plank", (sxz[0], y0 + 0.9, sxz[1]), (0.4, 1.8, 1.8))
        for j in range(3):
            for i in range(5):
                zz = sxz[1] - 0.7 + 0.35 * i
                p.lathe("vessel", [(0.0, 0.0), (0.08, 0.0), (0.09, 0.12), (0.04, 0.22), (0.03, 0.3), (0.0, 0.3)],
                        sxz[0] + 0.22, y0 + 0.5 + j * 0.5, zz, n=8)
    with p.fitting("packed_crates"):
        for i, (cx_, cz_) in enumerate(((ai[2] - 0.35, 3.0), (ai[2] - 0.35, 3.62), (ai[2] - 0.35, 3.3))):
            p.box("plank", (cx_, y0 + 0.25 + (0.5 if i == 2 else 0.0), cz_), (0.5, 0.5, 0.55), chamfer=True)
    p.room("annealing_room", ai[0], ai[1], ai[2], ai[3], y0, ys - 0.05, fixtures=1)
    hang_sign(p, hc + 2.1, y0 + 2.0, oz1, 0.0, "flask", arm=0.9)
    return p


# ----------------------------------------------------------------------------------------------------------------------
# 6. hl_rep_fulling_mill
# ----------------------------------------------------------------------------------------------------------------------
def stock_pair(p: Piece, xs, z_tr, z_piv, y_piv, axle_y, axle_z, y=None):
    """A pair of falling fulling stocks: the timber stock (trough) with cloth in it, a post-and-beam frame, two hammer
    arms on the pivot beam whose stepped heads rest in the trough, and two tappets on the cam shaft under the arms."""
    with p.fitting(f"stocks_{xs:.1f}"):
        y = p.y0 if y is None else y
        p.pit(xs, z_tr, 1.5, 1.0, 0.85, y=y, liquid=False, role="timber")
        p.box("loden", (xs, y + 0.55, z_tr), (1.1, 0.25, 0.6), chamfer=True, collide=False)
        for sx in (-0.85, 0.85):
            p.box("timber", (xs + sx, y + y_piv / 2 + 0.1, z_piv), (0.22, y_piv + 0.2, 0.22))
        p.box("timber", (xs, y + y_piv, z_piv), (1.95, 0.2, 0.2), collide=False)
        for sx in (-0.32, 0.32):
            hx = xs + sx
            head = (hx, y + 0.95, z_tr + 0.05)
            p.tube("timber", (hx, y + y_piv, z_piv), head, 0.07, n=6)
            dz, dy = head[2] - z_piv, head[1] - (y + y_piv)
            ang = math.atan2(-dy, -dz)
            p.box("timber", head, (0.36, 0.5, 0.62), rot=K.rot_x(ang - PI / 2), collide=False)
            for k in range(3):
                p.box("timber", (hx, head[1] - 0.28, head[2] - 0.2 + 0.2 * k), (0.34, 0.08, 0.08), collide=False)
            p.box("metal", (hx, axle_y + 0.16, axle_z), (0.1, 0.2, 0.12), collide=False)       # tappet
        p._collide_box((xs, y + 0.45, (z_tr + z_piv) / 2), (1.95, 0.9, abs(z_piv - z_tr) + 1.0), None)


def hl_rep_fulling_mill() -> Piece:
    st = ST_TIMBER
    W, D = 12.0, 8.0
    p = new("hl_rep_fulling_mill", st, "Republican fulling mill",
            src("hl_rep_fulling_mill", "12 x 8 m, two storeys, wheel and tenter yard", "weavers and dyers",
                "water-powered wool fulling; the grist-and-fulling hl_rep_hydro_gristmill only dries wool"),
            "fulling_mill", wealth=0.55)
    p.io = io_for(None, "weavers and dyers", f"{RIDE} (hl_rep_fulling_mill: water-powered wool fulling); {HLT} weavers and dyers",
                  inputs=["woollen_cloth", "fullers_earth", "soap", "water", "water_power"],
                  outputs=["fulled_cloth", "loden"], station="fulling_stocks",
                  process=["scouring_vat", "fulling_stocks", "rinse_trough", "tenter_frames", "drying_loft",
                           "cloth_press", "bales"])
    use(p, "render", "carved", "loden", "fleece", "brass", "lime")
    t = st.wall_t
    ox0, oz0, ox1, oz1 = -W / 2, -D / 2, W / 2, D / 2
    y0 = p.ground_slab(ox0 - 0.15, oz0 - 0.15, ox1 + 0.15, oz1 + 0.15)
    H1, H2 = 3.4, 3.0
    y1, top = y0 + H1, y0 + H1 + H2
    ix0, iz0, ix1, iz1 = ox0 + t, oz0 + t, ox1 - t, oz1 - t
    walls(p, ox0, oz0, ox1, oz1, H1,
          front=[(-3.0, door(style="banded")), (0.4, win()), (3.6, win())],
          back=[(-1.0, door(style="banded")), (2.4, win(sill=1.3))],
          left=[(-2.4, win())], right=[(2.0, win())])
    up = dict(w=0.8, h=1.3, sill=0.8, arch="flat", shutters=True)
    walls(p, ox0, oz0, ox1, oz1, H2, y0=y1, role="render", probe=False,
          front=[(x, win(**up)) for x in (-4.0, -1.3, 1.3, 4.0)], back=[(x, win(**up)) for x in (-4.0, -1.3, 1.3, 4.0)],
          left=[(z, win(**up)) for z in (-1.6, 1.6)], right=[(z, win(**up)) for z in (-1.6, 1.6)])
    sr = p.stairs(ix0 + 0.55, iz1 - 0.1, "-z", 1.0, y0, y1)
    hole = sr["hole"]
    p.floor(ix0, iz0, ix1, iz1, y1, holes=[hole])
    p.balustrade((hole[2], hole[3]), (hole[2], hole[1] + 0.05), y1)
    p.balustrade((hole[0] + 0.05, hole[3]), (hole[2], hole[3]), y1)
    p.roof_gable(ox0, oz0, ox1, oz1, top, axis="x", gable_role="render")
    bargeboards(p, ox0, oz0, ox1, oz1, top, "x")
    half_timber(p, ox0, oz0, ox1, oz1, y1, top - 0.02)
    nalichniki(p, y1 - 0.01, top)
    p.band(ox0, oz0, ox1, oz1, y1 - 0.38, 0.28)
    # ---- ground: scouring -> stocks -> rinse; the wheel's cam shaft along the back ----
    axle_y, axle_z = 1.9, -1.9                       # = the waterwheel's axle (r 1.8 + 0.1) through the right wall
    p.vat(-4.0, iz0 + 0.75, r=0.6, h=0.9)
    p.sacks(-2.4, iz0 + 0.3, 2)
    with p.fitting("cam_shaft"):
        xa, xb = 0.1, ox1 + 0.75
        p.mb.add_cylinder("timber", 0.2, 0.2, xb - xa, n_seg=12, center=((xa + xb) / 2, axle_y, axle_z), rot=K.rot_z(PI / 2))
        p.box("timber", (xa + 0.05, (axle_y - 0.2 + y0) / 2, axle_z), (0.3, axle_y - 0.2 - y0, 0.3))
        for xx in (0.3, 5.6):
            p.mb.add_torus("metal", 0.21, 0.02, n_maj=12, n_min=4, axis="x", offset=(xx, axle_y, axle_z))
    stock_pair(p, 1.2, iz0 + 0.7, -0.75, 3.05, axle_y, axle_z)
    stock_pair(p, 3.7, iz0 + 0.7, -0.75, 3.05, axle_y, axle_z)
    p.trough(-2.6, iz0 + 0.35, 1.4)
    p.table(2.2, iz1 - 0.9, 2.2, 0.8, 0.86)
    with p.fitting("wet_cloth"):
        for k in range(3):
            p.box("loden", (2.2, y0 + 0.9 + 0.08 * k, iz1 - 0.9), (1.6 - 0.15 * k, 0.08, 0.6), ry=0.04 * k, chamfer=True, collide=False)
    p.room("fulling_room", ix0, iz0, ix1, iz1, y0, y1 - 0.2, fixtures=2)
    # ---- the drying loft ----
    for k, xx in enumerate((-2.3, 0.2, 2.7)):
        p.rack(xx, -0.2, 1.9, 1.9, ry=PI / 2, y=y1, hangs="loden", n=3)
    with p.fitting("cloth_press"):
        px, pz = 4.3, iz0 + 0.6
        for sx in (-0.45, 0.45):
            p.box("timber", (px + sx, y1 + 1.0, pz), (0.16, 2.0, 0.2))
        p.box("timber", (px, y1 + 1.95, pz), (1.1, 0.22, 0.24), collide=False)
        p.box("plank", (px, y1 + 0.45, pz), (0.8, 0.1, 0.5), collide=False)
        p.box("loden", (px, y1 + 0.62, pz), (0.7, 0.24, 0.45), collide=False)
        p.box("plank", (px, y1 + 0.82, pz), (0.8, 0.1, 0.5), collide=False)
        p.tube("brass", (px, y1 + 0.87, pz), (px, y1 + 1.85, pz), 0.04, n=8)
        p.tube("timber", (px - 0.45, y1 + 1.6, pz), (px + 0.45, y1 + 1.6, pz), 0.025, n=5)
    with p.fitting("bales"):
        for i in range(5):
            p.mb.add_cylinder("loden", 0.24, 0.24, 1.3, n_seg=12,
                              center=(ix1 - 0.8, y1 + 0.24 + 0.44 * (i // 3), iz1 - 0.4 - 0.5 * (i % 3) - 0.25 * (i // 3)),
                              rot=K.rot_z(PI / 2))
        p._collide_box((ix1 - 0.8, y1 + 0.45, iz1 - 0.9), (1.3, 0.9, 1.6), None)
    p.table(-1.0, iz1 - 0.7, 2.0, 0.8, 0.86, y=y1)
    p.room("drying_loft", ix0, iz0, ix1, iz1, y1, top - 0.02, fixtures=2)
    # ---- outside: the overshot wheel and its flume, the tail race, the tenter yard behind ----
    p.waterwheel(ox1 + 0.65, axle_z, r=1.8, w=0.8, axis="x", y=0.0)
    p.box("plinth", (ox1 + 1.35, 0.35, axle_z), (0.35, 0.7, 4.4))
    p.box("liquid", (ox1 + 0.65, 0.025, axle_z), (1.2, 0.03, 4.4), collide=False)
    with p.fitting("flume"):
        fy = 3.95
        z_a, z_b = axle_z - 0.3, oz0 - 6.5
        L = z_a - z_b
        p.box("plank", (ox1 + 0.65, fy, (z_a + z_b) / 2), (0.8, 0.06, L))
        for sx in (-1, 1):
            p.box("plank", (ox1 + 0.65 + sx * 0.38, fy + 0.2, (z_a + z_b) / 2), (0.05, 0.4, L), collide=False)
        p.box("liquid", (ox1 + 0.65, fy + 0.12, (z_a + z_b) / 2), (0.7, 0.02, L - 0.1), collide=False)
        for zz in (oz0 - 1.0, oz0 - 3.6, oz0 - 6.0):
            for sx in (-1, 1):
                p.box("timber", (ox1 + 0.65 + sx * 0.45, (fy - 0.03) / 2, zz), (0.14, fy - 0.03, 0.14))
            p.box("timber", (ox1 + 0.65, fy - 0.1, zz), (1.1, 0.12, 0.14), collide=False)
    for (xa, xb, zz) in ((-5.6, -2.0, oz0 - 2.4), (0.0, 5.0, oz0 - 2.4), (-5.6, 5.0, oz0 - 4.2)):
        with p.fitting(f"tenter_{xa:.0f}_{zz:.0f}"):
            n = max(2, int((xb - xa) / 1.8) + 1)
            for i in range(n):
                xx = xa + (xb - xa) * i / (n - 1)
                p.box("timber", (xx, 0.85, zz), (0.12, 1.7, 0.12))
            for yy in (0.45, 1.55):
                p.box("timber", ((xa + xb) / 2, yy, zz), (xb - xa, 0.08, 0.1), collide=False)
            p.box("loden", ((xa + xb) / 2, 1.0, zz + 0.04), (xb - xa - 0.3, 1.0, 0.015), collide=False)
    p.room("tenter_yard", ox0, oz0 - 5.0, ox1, oz0, 0.0, 2.5, enclosed=False, fixtures=0)
    hang_sign(p, -1.2, y0 + 2.9, oz1, 0.0, "fleece")
    return p


# ----------------------------------------------------------------------------------------------------------------------
def build() -> list:
    return [hl_rep_bakery(), hl_rep_butcher(), hl_rep_tannery(), hl_rep_clockwork_optics(), hl_rep_glassworks(),
            hl_rep_fulling_mill()]


REQ_ROOMS = {
    "hl_rep_bakery": ("bakehouse", "flour_loft", "shop"),
    "hl_rep_butcher": ("shop", "killing_room", "pen"),
    "hl_rep_tannery": ("beam_house", "yard"),
    "hl_rep_clockwork_optics": ("tempering_room", "grinding_room", "bench_room"),
    "hl_rep_glassworks": ("batch_room", "furnace_hall", "annealing_room"),
    "hl_rep_fulling_mill": ("fulling_room", "drying_loft", "tenter_yard"),
}


def check(pieces, meta_path: Path) -> None:
    import json
    doc = json.loads(meta_path.read_text(encoding="utf-8"))
    for p in pieces:
        pm = doc["prototypes"][f"{p.key}#0"]
        doors = [x for x in pm["lighting"]["portals"] if x["kind"] == "door"]
        assert len(doors) >= 2, f"{p.key}: {len(doors)} doors"
        for d_ in doors:
            assert d_["h"] >= 2.2 - 1e-3, f"{p.key}: door {d_['id']} only {d_['h']} m"
            assert d_["w"] >= 0.9, f"{p.key}: door {d_['id']} only {d_['w']} m wide"
        assert pm["tris"] <= 40000, f"{p.key}: {pm['tris']} tris"
        assert abs(pm["lighting"]["bounds"][1]) < 0.005
        names = {r["name"] for r in pm["rooms"]}
        for need in REQ_ROOMS[p.key]:
            assert need in names, f"{p.key}: no {need} room"
        io = pm.get("io") or {}
        assert pm["venue"] == "workshop" and io.get("inputs") and io.get("outputs") and io.get("station") and io.get("ruling")
        assert io.get("tradesKeys") is not None, f"{p.key}: io has no HL_TRADES row"
        assert not pm.get("laneDropped"), f"{p.key}: fittings dropped from door lanes: {pm.get('laneDropped')}"
        print(f"  ok {p.key}: {pm['w']}x{pm['d']}x{pm['h']} m, {pm['tris']} tris, {len(doors)} doors, "
              f"rooms {[r['name'] for r in pm['rooms']]}, moved {pm.get('laneMoved', [])}")


if __name__ == "__main__":
    ps = build()
    if "--dry" in sys.argv:
        bad = sorted({f"{sp.name}:{sp.lib_id}" for p in ps for sp in p.mats.values() if not K.lib_ok(sp.lib_id)})
        print("unusable library folders:", bad)
        for p in ps:
            c = p.compile()
            m = c["meta"]
            print(f"  {p.key}: {m['w']}x{m['d']}x{m['h']} m, {sum(len(x['idx']) // 3 for x in c['prims'])} tris, "
                  f"{len([q for q in p.portals if q['kind'] == 'door'])} doors, {len(p.rooms)} rooms, "
                  f"moved {m.get('laneMoved', [])} dropped {m.get('laneDropped', [])}")
            for q in p.portals:
                if q["kind"] == "door":
                    print(f"      door {q['id']} pos {q['pos']} w {q['w']} h {q['h']} from {q['walkFrom']} to {q['walkTo']}")
        sys.exit(0)
    glb, meta = K.write_pack(PACK, ps, title="Trades: Highlands-Republican bakery, shambles, tannery, clockwork and optics, "
                                            "glassworks, fulling mill (Dalab closures already kit pieces)", culture=CUL)
    check(ps, meta)
    print(f"{PACK} OK")
