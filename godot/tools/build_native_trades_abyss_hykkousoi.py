#!/usr/bin/env python3
"""
godot/tools/build_native_trades_abyss_hykkousoi.py -- the `trades-abyss-hykkousoi` native building pack: the everyday
trade buildings the eastern-abyssal (Mungo salt-marsh) and Hykkousoi (Ys) kits lack (Godot-native, 1K PBR, enterable).

Source: KIT-RIDE-ALONG-BUILDINGS.md s3.3 (eastern-abyssal, MUNGO_TRADES: 10 pieces) and Wave 2 no. 1 (hykkousoi, YS_TRADES
+ Ruling #13: 13 pieces). Every piece carries `io` from its culture's *_TRADES row (MUNGO_TRADES for eastern-abyssal, as
the plan names it; the Locus table LO_TRADES rows, which map some of these trades to Tabisti tb_* pieces, ride along as
io.tradesAlso).

Eastern-abyssal (salt-marsh vernacular: rubble lime-wash plinths, orange banco walls with the teal band, corrugated red
roofs, the swoop-and-horn thatched saddle roof with gilded horn tips, swooping canvas sails on masts, salvaged tanks):
  abyss_bakery          bakehouse with beehive ovens, and tannur ovens under a sail at the street front
  abyss_butcher         butcher's shop and slaughter yard (hoist gallows, blood trough, pen) under a corrugated lean-to
  abyss_brewhouse       brewhouse with a date-wine lever press, fermenting tuns and still; date-drying sail
  abyss_tannery         beam house and pit yard, the pits shaded by a sail, salt bins
  abyss_boatyard        reed-boat yard: building shed over the slipway, reed canoes on trestles, reed stacks, pitch pot
  abyss_healers         house of healing (ward, apothecary) under a swoop thatch roof, sail veranda
  abyss_funerary_court  walled court of lime-washed tombs and a stepped altar under a sail; mortuary chapel (swoop roof)
  abyss_mill            tower windmill: rubble lime-wash tower, thatch cap, four canvas sails; sack lean-to
  abyss_dairy           dairy (churn and cheese rooms) and an open byre with mangers and a pen
  abyss_tar_works       Mungo tar-boiling works: kettle bench and stack under an open shed, crude-tar tank, pitch store
Hykkousoi (grown shell architecture: travertine, nacre band, shell-scale domes ribbed in bone, round corner pods, conch
hoods over the doors, barnacle-cone flues, bone rails):
  hyk_bakery, hyk_butcher (with slaughter shed), hyk_brewhouse (wine lagar, beam press, amphora rack, still),
  hyk_tannery (sharkskin and ray-leather frames), hyk_customs_house (quay portico, hall, tally office, bonded store),
  hyk_healers (Asclepeion: incubation ward, apothecary, stoa with lustral basin and serpent stele), hyk_watch_house
  (duty room, cell, dormitory, bell-cote), hyk_river_quay (landing deck, quay office, crane, barge), hyk_orchard
  (packing shed, press, drying racks), hyk_dairy (with byre), hyk_sty_coop (sty, pen, duck pond), hyk_cenotaph_court
  (laying-out chapel, cenotaphs: the dead go to the sea), hyk_quarry_smelter (Sideros, Ruling #13: ore face, bloomery
  shaft furnaces under a shell lean-to, roasting hearth, clay pit, bloom forge)

Run:  python godot/tools/build_native_trades_abyss_hykkousoi.py          (writes the pack + merges the manifest entry)
      python godot/tools/build_native_trades_abyss_hykkousoi.py --dry    (compile only: sizes, tris, doors, lane moves)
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
ABY, HYK = "eastern-abyssal", "hykkousoi"
KRA = "KIT-RIDE-ALONG-BUILDINGS.md"
SRC = {ABY: f"{KRA} s3.3 (eastern-abyssal, MUNGO_TRADES gaps)", HYK: f"{KRA} Wave 2 no. 1 (hykkousoi, YS_TRADES)"}

# the plan's table for eastern-abyssal is MUNGO_TRADES; the kernel's TRADES_TABLES knows Locus only (registered here,
# in this process, under a private key -- the kernel file is not edited)
K.TRADES_TABLES.setdefault("_mungo", "settlements/mungo/src/88d-mungo-trades.js")
TABLE = {ABY: "_mungo", HYK: HYK}

# extra material roles (one texture set per culture, shared by its pieces); the abyss plinth becomes rubble lime-wash
EXTRA = {
    ABY: {"plinth": ("wall.rubble.limewash", (0.80, 0.78, 0.72), 0.75, 2.0, 0.0, 1024),
          "sail": ("cloth.canvas.sail", (0.96, 0.93, 0.86), 0.7, 2.0, 0.0, 512),
          "tar": ("wood.tarred", (0.34, 0.30, 0.26), 0.7, 1.6, 0.0, 512)},
    HYK: {"bone": ("organic.bone", (0.94, 0.90, 0.82), 0.7, 1.2, 0.0, 512),
          "barnacle": ("organic.barnacle", (0.80, 0.80, 0.78), 0.7, 1.6, 0.0, 512),
          "rayskin": ("leather.shagreen.rayskin", (0.82, 0.84, 0.80), 0.75, 0.8, 0.0, 512)},
}


def add_mats(p: Piece) -> None:
    for role, (lib, tint, keep, tile, met, res) in EXTRA[p.culture].items():
        assert K.lib_ok(lib), lib
        p.add_mat(role, K._spec_from(p.culture, role, K._m(lib, tint, keep, tile, met=met, res=res)))


def io(culture: str, form: str, trade: str, ruling=None, **extra) -> dict:
    """The kernel's TRADE_IO default for the form, with the culture's own *_TRADES row for the census trade (the
    kernel's census names for dairy / sty / orchard / mill do not match the tables' rows, so the row is looked up here)."""
    d = K.trade_io(culture, form, ruling)
    for k in ("tradesTable", "tradesKeys", "tradesNote", "tradesGap"):
        d.pop(k, None)
    d["trade"] = trade
    row = K.trades_row(TABLE[culture], trade)
    assert row, (culture, trade)
    d["tradesTable"], d["tradesKeys"] = row["table"], row["keys"]
    for k, f in (("note", "tradesNote"), ("gap", "tradesGap"), ("na", "tradesNa")):
        if row.get(k):
            d[f] = row[k]
    if culture == ABY:
        lo = K.trades_row(ABY, trade)
        if lo and lo["keys"]:
            d["tradesAlso"] = {"table": lo["table"], "keys": lo["keys"], "note": lo["note"]}
    d.update(extra)
    return d


# ----------------------------------------------------------------------------------------------------------------------
# helpers (builder-local)
# ----------------------------------------------------------------------------------------------------------------------
def walls(p: Piece, ox0, oz0, ox1, oz1, h, sides=None, skip=(), y0=None, t=None, probe=True):
    t = p.style.wall_t if t is None else t
    p.rect_walls(ox0 + t / 2, oz0 + t / 2, ox1 - t / 2, oz1 - t / 2, h, t=t, sides=sides or {}, skip=skip, y0=y0,
                 probe=probe, batter=0.0)
    return ox0 + t, oz0 + t, ox1 - t, oz1 - t


def part_x(p: Piece, z, xa, xb, h, doors=(), t=0.2):
    mid = (xa + xb) / 2
    p.wall((xa, z), (xb, z), h, t=t, openings=[Opening(x - mid, **kw) for x, kw in doors], role="wall_in", probe=False)


def part_z(p: Piece, x, za, zb, h, doors=(), t=0.2):
    mid = (za + zb) / 2
    p.wall((x, za), (x, zb), h, t=t, openings=[Opening(z - mid, **kw) for z, kw in doors], role="wall_in", probe=False)


def lean_to(p: Piece, x0, z0, x1, z1, y_lo, y_hi, high="back", role="roof", post_role="timber", t=0.1, oh=0.3,
            posts=((0, 0), (1, 0), (0, 1), (1, 1))):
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

    def under(x, z):          # f: 0 at the low edge, 1 at the high edge
        f = {"back": (z1 - z) / span, "front": (z - z0) / span, "left": (x1 - x) / span, "right": (x - x0) / span}[high]
        return y_lo + (y_hi - y_lo) * f
    for (i, j) in posts:
        x = x0 + 0.12 if i == 0 else x1 - 0.12
        z = z0 + 0.12 if j == 0 else z1 - 0.12
        hh = under(x, z) - 0.02
        p.box(post_role, (x, hh / 2, z), (0.16, hh, 0.16))


def sail(p: Piece, a, b, c, d, sag=0.35, nu=4, nv=3, border=True):
    """A swooping canvas sail on four corners (a-b one edge, d-c the opposite), sagging in the middle, with a painted
    border strip hung 3 cm under the a-b and d-c edges (the abyss sails' patterned borders)."""
    A, B, C, D = (np.array(v, float) for v in (a, b, c, d))

    def P(u, v, dy=0.0):
        q = (1 - u) * (1 - v) * A + u * (1 - v) * B + u * v * C + (1 - u) * v * D
        q[1] -= sag * 16 * u * (1 - u) * v * (1 - v) + dy
        return tuple(q)
    for i in range(nu):
        for j in range(nv):
            u0, u1, v0, v1 = i / nu, (i + 1) / nu, j / nv, (j + 1) / nv
            p.quad("sail", [P(u0, v0), P(u1, v0), P(u1, v1), P(u0, v1)])
    if border:
        bw = 0.28 / max(0.5, float(np.linalg.norm(D - A)))
        for i in range(nu):
            u0, u1 = i / nu, (i + 1) / nu
            p.quad("band", [P(u0, 0, 0.03), P(u1, 0, 0.03), P(u1, bw, 0.03), P(u0, bw, 0.03)])
            p.quad("band", [P(u0, 1 - bw, 0.03), P(u1, 1 - bw, 0.03), P(u1, 1, 0.03), P(u0, 1, 0.03)])


def mast(p: Piece, x, z, h, pennant=True):
    p.tube("timber", (x, 0.0, z), (x, h + 0.25, z), 0.075, n=8)
    p.cyl("bronze", x, h + 0.25, z, 0.09, 0.22, r_top=0.0, n=8, collide=False)
    if pennant:
        p.quad("band", [(x, h + 0.2, z), (x, h - 0.25, z), (x + 0.75, h - 0.05, z)])


def swoop_roof(p: Piece, ox0, oz0, ox1, oz1, y, axis="x", pitch=34.0, oh=0.7):
    """The abyss swoop-and-horn saddle roof: a steep thatched gable with gilded horn tips curling up at the ridge ends."""
    yr = p.roof_gable(ox0, oz0, ox1, oz1, y, pitch=pitch, axis=axis, overhang=oh, t=0.24, role="thatch", ridge_role="timber")
    yc = yr + 0.24 / math.cos(math.radians(pitch)) + 0.08
    if axis == "x":
        ends = [((ox0 - oh + 0.25, (oz0 + oz1) / 2), (-1, 0)), ((ox1 + oh - 0.25, (oz0 + oz1) / 2), (1, 0))]
    else:
        ends = [(((ox0 + ox1) / 2, oz0 - oh + 0.25), (0, -1)), (((ox0 + ox1) / 2, oz1 + oh - 0.25), (0, 1))]
    for (ex, ez), (dx, dz) in ends:
        pts = [(ex - dx * 0.35, yc - 0.05, ez - dz * 0.35), (ex + dx * 0.2, yc + 0.12, ez + dz * 0.2),
               (ex + dx * 0.5, yc + 0.5, ez + dz * 0.5), (ex + dx * 0.62, yc + 1.05, ez + dz * 0.62),
               (ex + dx * 0.52, yc + 1.45, ez + dz * 0.52)]
        p.mb.add_polyline_taper("bronze", pts, 0.13, 0.025, n_seg=8)
    return yr


def ab_shell(p: Piece, w, d, sides, roof="swoop", axis=None, cx=0.0, cz=0.0, h=None, plinth=True, band=True):
    """An abyss shell: rubble plinth, banco walls with the given openings, the teal lime band, and a swoop thatch,
    corrugated gable or corrugated lean-to roof. Returns the K.Shell."""
    st = p.style
    ox0, oz0, ox1, oz1 = cx - w / 2, cz - d / 2, cx + w / 2, cz + d / 2
    if plinth:
        p.ground_slab(ox0 - 0.15, oz0 - 0.15, ox1 + 0.15, oz1 + 0.15)
    y0 = p.y0
    h = h or st.storey_h
    ix0, iz0, ix1, iz1 = walls(p, ox0, oz0, ox1, oz1, h, sides=sides)
    top = y0 + h
    ax = axis or ("x" if w >= d else "z")
    if roof == "swoop":
        swoop_roof(p, ox0, oz0, ox1, oz1, top, ax)
    elif roof == "gable":
        p.roof_gable(ox0, oz0, ox1, oz1, top, axis=ax)
    else:
        p.roof_shed(ox0, oz0, ox1, oz1, top, high="back", overhang=0.5)
    if band:
        p.band(ox0, oz0, ox1, oz1, top - 0.42, 0.24)
    return K.Shell(ix0, iz0, ix1, iz1, [y0], top, ox0, oz0, ox1, oz1)


def tannur(p: Piece, x, z, y=0.0):
    with p.fitting("tannur"):
        p.cyl("earth", x, y, z, 0.46, 0.95, r_top=0.36, n=14)
        p.cyl("liquid", x, y + 0.95, z, 0.27, 0.02, n=12, collide=False)
        p.lathe("earth", [(0.36, 0.95), (0.4, 0.98), (0.27, 0.98)], x, y, z, n=14)


def jar(p: Piece, x, z, y=0.0, h=1.0, role="earth"):
    r = h * 0.32
    p.lathe(role, [(0.0, 0.0), (r * 0.5, 0.0), (r, h * 0.45), (r * 0.8, h * 0.8), (r * 0.42, h * 0.92), (r * 0.5, h),
                   (r * 0.36, h)], x, y, z, n=12)
    p._collide_box((x, y + h / 2, z), (2 * r * 0.9, h, 2 * r * 0.9), None)


def amphora_rack(p: Piece, x, z, n=4, ry=0.0, y=0.0):
    with p.fitting("amphora rack"):
        R = K.rot_y(ry)
        for i in range(n):
            lx = (i - (n - 1) / 2) * 0.5
            q = R @ np.array([lx, 0.0, 0.0])
            jar(p, x + q[0], z + q[2], y + 0.05, 1.05)
        p.box("timber", (x, y + 0.55, z), (n * 0.5 + 0.1, 0.06, 0.08), ry=ry, collide=False)


def lever_press(p: Piece, x, z, ry=0.0, y=0.0, basket_role="reed"):
    """A lever (beam) press: a stone bed with a run-off lip, a basket of fruit, two uprights, the long beam with its
    hanging stone weight -- the date-wine / grape / olive press."""
    with p.fitting("lever press"):
        R = K.rot_y(ry)

        def at(lx, ly, lz):
            q = R @ np.array([lx, ly, lz])
            return (x + q[0], y + q[1], z + q[2])
        p.box("trim", at(0.0, 0.25, 0.0), (1.4, 0.5, 1.4), ry=ry)
        p.box("liquid", at(0.0, 0.505, 0.0), (1.2, 0.01, 1.2), ry=ry, collide=False)
        bx, by, bz = at(0.0, 0.5, 0.0)
        p.cyl(basket_role, bx, by, bz, 0.42, 0.55, n=12)
        for s in (-1, 1):
            p.box("timber", at(-1.0, 1.2, s * 0.3), (0.2, 2.4, 0.2), ry=ry)
        p.box("timber", at(0.4, 1.35, 0.0), (3.2, 0.22, 0.24), ry=ry)
        p.tube("metal", at(1.9, 1.3, 0.0), at(1.9, 0.6, 0.0), 0.015, n=4)
        wx, wy, wz = at(1.9, 0.0, 0.0)
        p.cyl("plinth", wx, wy, wz, 0.32, 0.6, n=10)


# -- hykkousoi dressing -------------------------------------------------------------------------------------------------
def barnacle_cone(p: Piece, x, z, y, r=0.55, h=1.6, n=5):
    """A fluted barnacle-cone flue: overlapping shell bands narrowing to an open vent, a lid on three stubs."""
    prof = []
    for k in range(n):
        r0, r1 = r * (1 - 0.5 * k / n), r * (1 - 0.5 * (k + 1) / n)
        prof += [(r0 * 0.94, h * k / n), (r0 * 1.04, h * k / n + 0.05), (r1 * 0.98, h * (k + 1) / n)]
    rt = r * 0.5
    prof += [(rt * 0.7, h), (rt * 0.7, h - 0.2)]
    p.lathe("barnacle", prof, x, y, z, n=14)
    for i in range(3):
        a = TAU3 * i
        p.cyl("trim", x + rt * 0.8 * math.sin(a), y + h, z + rt * 0.8 * math.cos(a), 0.035, 0.2, n=5, collide=False)
    p.lathe("trim", [(0.0, h + 0.34), (rt * 1.25, h + 0.2), (rt * 1.25, h + 0.17), (0.0, h + 0.22)], x, y, z, n=14)


TAU3 = 2 * PI / 3


def door_hood(p: Piece, x, z, y, facing=0.0, r=0.85):
    """A conch hood over a door: a ribbed half-dome shell projecting from the wall face, with a rolled lip."""
    k = 7
    prof = [(r * math.cos(0.5 * PI * i / k), r * 0.8 * math.sin(0.5 * PI * i / k)) for i in range(k + 1)]
    p.lathe("trim", prof, x, y, z, n=10, theta0=facing - PI / 2, theta1=facing + PI / 2)
    p.lathe("trim", [(r + 0.06, -0.06), (r + 0.06, 0.04), (r - 0.06, 0.04), (r - 0.06, -0.06)], x, y, z, n=10,
            theta0=facing - PI / 2, theta1=facing + PI / 2)


def dome_ribs(p: Piece, cx, cz, r, yb, rise=None, n=8):
    rise = r if rise is None else rise
    for i in range(n):
        th = 2 * PI * i / n
        pts = [(cx + (r + 0.04) * math.cos(a) * math.sin(th), yb + (rise + 0.04) * math.sin(a),
                cz + (r + 0.04) * math.cos(a) * math.cos(th)) for a in np.linspace(0.0, 0.44 * PI, 7)]
        p.mb.add_polyline_tube("bone", pts, 0.055, n_seg=6)


def pods(p: Piece, s: K.Shell, extra=0.9, r=0.42, corners=(0, 1, 2, 3)):
    """Round grown corner pods: travertine drums at the outer corners, capped with ribbed shell domes."""
    cs = [(s.ox0, s.oz0), (s.ox1, s.oz0), (s.ox1, s.oz1), (s.ox0, s.oz1)]
    for i in corners:
        x, z = cs[i]
        hh = s.top + extra
        p.cyl("wall", x, 0.0, z, r, hh, n=14)
        p.lathe("trim", [(r + 0.05, 0.0), (r * 0.92, 0.16), (r * 0.62, 0.34), (r * 0.25, 0.46), (0.0, 0.5)], x, hh, z, n=14)
        p.lathe("band", [(r + 0.02, -0.5), (r + 0.02, -0.25)], x, hh, z, n=14)


def hyk_dress(p: Piece, s: K.Shell, chimneys=(), hoods=(), ribs=True, pod_corners=(0, 1, 2, 3), dome_r=None, dome_c=None):
    w, d = s.ox1 - s.ox0, s.oz1 - s.oz0
    cx, cz = dome_c or ((s.ox0 + s.ox1) / 2, (s.oz0 + s.oz1) / 2)
    if ribs:
        r = dome_r or min(w, d) * 0.32
        dome_ribs(p, cx, cz, r, s.top + 0.25 + 0.6)
    if pod_corners:
        pods(p, s, corners=pod_corners)
    for (x, z) in chimneys:
        barnacle_cone(p, x, z, s.top + 0.25)
    for (x, z, y, f) in hoods:
        door_hood(p, x, z, y, f)


def front_hood(p: Piece, s: K.Shell, x, door_h=2.5, door_w=1.3):
    """(x, z, y, facing) of a conch hood over a front-wall arched door at x."""
    return (x, s.oz1 + 0.02, p.y0 + door_h + door_w / 2 + 0.22, 0.0)


def bone_rail(p: Piece, a, b, y=0.0, h=1.0, gaps=()):
    """Bone posts with knob ends and a rail from a to b; gaps: (u0, u1) fractions left open."""
    ax, az = a
    bx, bz = b
    L = math.hypot(bx - ax, bz - az)
    n = max(1, int(L / 1.4))
    for i in range(n + 1):
        f = i / n
        if any(g0 <= f <= g1 for g0, g1 in gaps):
            continue
        x, z = ax + (bx - ax) * f, az + (bz - az) * f
        p.cyl("bone", x, y, z, 0.065, h, n=8)
        p.sphere("bone", (x, y + h + 0.06, z), 0.1, n=8)
    segs = [(0.0, 1.0)]
    for g0, g1 in gaps:
        segs = [s_ for seg in segs for s_ in ((seg[0], min(seg[1], g0)), (max(seg[0], g1), seg[1])) if s_[1] - s_[0] > 0.05]
    for f0, f1 in segs:
        p.tube("bone", (ax + (bx - ax) * f0, y + h * 0.8, az + (bz - az) * f0),
               (ax + (bx - ax) * f1, y + h * 0.8, az + (bz - az) * f1), 0.045, n=6)


def pool(p: Piece, x, z, r=1.1, y=0.0, rim=0.32):
    with p.fitting("basin"):
        p.lathe("trim", [(r - 0.18, 0.0), (r, 0.0), (r + 0.06, rim - 0.06), (r, rim), (r - 0.18, rim), (r - 0.18, 0.0)],
                x, y, z, n=20, smooth=False)
        p.cyl("liquid", x, y, z, r - 0.17, rim - 0.08, n=20)


# ======================================================================================================================
# EASTERN-ABYSSAL
# ======================================================================================================================
def abyss_bakery() -> Piece:
    p = K.trade_bakery("abyss_bakery", ABY, w=10.0, d=8.0, name="Marsh bakehouse (beehive and tannur ovens)",
                       source=SRC[ABY] + ": abyss_bakery; MUNGO_TRADES bakers")
    add_mats(p)
    p.io = io(ABY, "bakery", "bakers", outputs=["bread", "flatbread", "date_cakes"], station="oven")
    # the street front: two tannur ovens and a bread table under a swooping sail
    for x in (-4.6, 4.6):
        mast(p, x, 7.6, 3.4)
    sail(p, (-4.8, 2.7, 4.95), (4.8, 2.7, 4.95), (4.6, 3.35, 7.6), (-4.6, 3.35, 7.6), sag=0.3)
    tannur(p, -3.4, 5.9)
    tannur(p, -2.1, 6.6)
    p.table(2.8, 5.9, 1.8, 0.8, y=0.0)
    p.crates(3.9, 7.0, 2, s=0.45, y=0.0)
    with p.fitting("reed fuel"):
        for i in range(3):
            p.mb.add_cylinder("reed", 0.16, 0.16, 1.6, n_seg=8, center=(-4.0 + 0.0, 0.17 + 0.3 * i, 7.0 - 0.1 * i),
                              rot=K.rot_z(PI / 2))
    p.room("bread_front", -4.6, 4.3, 4.6, 7.6, 0.0, 2.6, enclosed=False, fixtures=1)
    return p


def abyss_butcher() -> Piece:
    p = K.trade_butcher("abyss_butcher", ABY, w=8.5, d=7.0, name="Marsh butcher's shop and slaughter yard",
                        source=SRC[ABY] + ": abyss_butcher; MUNGO_TRADES butchers")
    add_mats(p)
    p.io = io(ABY, "butcher", "butchers", inputs=["goats", "sheep", "camels", "salt"])
    # the slaughter yard on the right: pen, hoist gallows, blood trough, under a corrugated lean-to
    x0, x1, z0, z1 = 4.35, 10.0, -3.5, 3.5
    lean_to(p, x0 + 0.1, z0, x1 - 2.6, 0.5, 2.55, 3.05, high="left", posts=((1, 0), (1, 1)))
    p.pen(x0, z0, x1, z1, gate_side="front", skip=("left",), y=0.0)
    with p.fitting("hoist gallows"):
        for z in (-2.6, -0.4):
            p.box("timber", (6.0, 1.3, z), (0.18, 2.6, 0.18))
        p.box("timber", (6.0, 2.5, -1.5), (0.2, 0.2, 2.6))
        p.tube("metal", (6.0, 2.4, -1.5), (6.0, 1.6, -1.5), 0.012, n=4)
        p.box("hide", (6.0, 1.15, -1.5), (0.45, 0.85, 0.35), chamfer=True, collide=False)
    p.pit(6.0, -1.5, 1.4, 0.8, 0.25, y=0.0, role="plinth")
    p.trough(8.7, 2.3, 1.6, y=0.0)
    p.block(7.6, -2.6, y=0.0)
    p.room("slaughter_yard", x0, z0, x1, z1, 0.0, 2.5, enclosed=False, fixtures=1)
    return p


def abyss_brewhouse() -> Piece:
    p = K.trade_brewhouse("abyss_brewhouse", ABY, w=11.0, d=8.0, still=True, name="Date-wine press and brewhouse",
                          source=SRC[ABY] + ": abyss_brewhouse (a brewhouse or date-wine press); MUNGO_TRADES brewers")
    add_mats(p)
    p.io = io(ABY, "brewhouse", "brewers", inputs=["dates", "millet", "water", "firewood"],
              outputs=["date_wine", "millet_beer", "arak"], station="date_press")
    lever_press(p, 1.6, -0.4, ry=0.0, y=p.y0)
    p.sacks(-1.0, 1.2, 3)
    # date-drying mats on a low deck under a sail on the left side
    p.deck(-9.2, -3.0, -5.8, 3.0, 0.35)
    for z in (-1.6, 0.0, 1.6):
        p.box("reed", (-7.5, 0.365, z), (3.0, 0.03, 1.3), collide=False)
    for z in (-3.0, 3.0):
        mast(p, -9.35, z, 2.9)
    sail(p, (-9.35, 2.85, -3.0), (-9.35, 2.85, 3.0), (-5.75, 2.35, 3.0), (-5.75, 2.35, -3.0), sag=0.25)
    p.room("drying_deck", -9.2, -3.0, -5.8, 3.0, 0.35, 2.3, enclosed=False, fixtures=0)
    return p


def beam_house(p: Piece, x0, z0, x1, z1) -> None:
    """The tannery beam house in process order from the yard door (x = -w/4, front wall z1): two fleshing beams with a
    hide over each, the currying table, the stack of finished leather, and the bark bin by the back corner."""
    y = p.y0
    zc = (z0 + z1) / 2
    for x in (-1.7, -0.3):
        with p.fitting("fleshing beam"):
            lo, hi = (x, y + 0.12, z1 - 0.55), (x, y + 0.95, z1 - 2.35)
            p.tube("timber", lo, hi, 0.17, n=10)
            p.tube("hide", (x, y + 0.45, z1 - 1.27), (x, y + 0.79, z1 - 2.0), 0.19, n=10)
            for sx in (-0.22, 0.22):
                p.box("timber", (x + sx, y + 0.42, z1 - 2.15), (0.08, 0.84, 0.08))
            p._collide_box((x, y + 0.5, z1 - 1.45), (0.5, 1.0, 1.9), None)
    p.table(1.5, zc, 1.8, 0.9, 0.9)
    p.box("hide", (1.5, y + 0.912, zc), (1.2, 0.012, 0.6), collide=False)
    with p.fitting("finished leather"):
        zz = z1 - 0.75
        p.box("plank", (4.2, y + 0.06, zz), (1.4, 0.12, 1.0))
        for k in range(6):
            sgn = 1 if k % 2 else -1
            p.box("hide", (4.2 + 0.03 * sgn, y + 0.135 + 0.032 * k, zz), (1.3, 0.03, 0.9), ry=0.05 * sgn, collide=False)
        p._collide_box((4.2, y + 0.16, zz), (1.4, 0.32, 1.0), None)
    with p.fitting("bark bin"):
        bx, bz = x1 - 0.65, zc + 0.3
        p.box("plank", (bx, y + 0.4, bz), (0.9, 0.8, 1.4))
        for k in range(5):
            p.tube("timber", (bx - 0.36, y + 0.83, bz - 0.56 + 0.28 * k), (bx + 0.36, y + 0.86, bz - 0.5 + 0.28 * k), 0.05, n=6)


def abyss_tannery() -> Piece:
    p = K.trade_tannery("abyss_tannery", ABY, w=14.0, d=11.0, name="Marsh tannery (beam house and pit yard)",
                        source=SRC[ABY] + ": abyss_tannery; MUNGO_TRADES tanners")
    add_mats(p)
    p.io = io(ABY, "tannery", "tanners", inputs=["hides", "salt", "lime", "mangrove_bark", "water"])
    # the pits shaded by a sail on four masts; salt bins by the beam house
    for (x, z) in ((-6.4, 1.0), (1.4, 1.0), (1.4, 4.9), (-6.4, 4.9)):
        mast(p, x, z, 3.2, pennant=(x < 0))
    sail(p, (-6.4, 3.2, 1.0), (1.4, 3.2, 1.0), (1.4, 2.8, 4.9), (-6.4, 2.8, 4.9), sag=0.35)
    with p.fitting("salt bins"):
        for x in (3.2, 4.6):
            p.box("plank", (x, 0.43, 0.4), (1.2, 0.7, 0.8))
            p.box("earth", (x, 0.785, 0.4), (1.05, 0.01, 0.65), collide=False)
    beam_house(p, -6.6, -5.1, 6.6, -0.9)
    return p


def reed_canoe(p: Piece, x, z, L=5.2, y=0.0):
    with p.fitting("reed canoe"):
        for s in (-1, 1):
            half = L / 2
            for d in (-1, 1):
                pts = [(x + s * 0.2, y + 0.75, z), (x + s * 0.2, y + 0.78, z + d * half * 0.5),
                       (x + s * 0.14, y + 0.9, z + d * half * 0.85), (x + s * 0.05, y + 1.25, z + d * half)]
                p.mb.add_polyline_taper("reed", pts, 0.22, 0.05, n_seg=8)
        for dz in (-1.2, 1.2):
            p.box("timber", (x, 0.27 + y, z + dz), (0.9, 0.54, 0.14))
        p._collide_box((x, y + 0.45, z), (0.9, 0.9, L * 0.8), None)


def abyss_boatyard() -> Piece:
    p = K.trade_boatyard("abyss_boatyard", ABY, w=16.0, d=20.0, name="Reed-boat yard",
                         source=SRC[ABY] + ": abyss_boatyard (a small boatyard for the reed canoes and the fishing "
                                           "fleet); MUNGO_TRADES shipwrights and boatbuilders")
    add_mats(p)
    p.io = io(ABY, "boatyard", "shipwrights and boatbuilders", inputs=["reed", "timber", "pitch", "rope", "iron"],
              outputs=["reed_canoe", "fishing_boat"])
    reed_canoe(p, 5.6, 1.0, y=0.0)
    reed_canoe(p, 4.0, 6.4, L=4.4, y=0.0)
    with p.fitting("reed stack"):
        for i in range(4):
            p.mb.add_cylinder("reed", 0.2, 0.2, 3.0, n_seg=8, center=(6.7 + 0.42 * (i % 2), 0.2 + 0.36 * (i // 2), 4.2),
                              rot=K.rot_x(PI / 2))
        p._collide_box((6.9, 0.4, 4.2), (0.84, 0.8, 3.0), None)
    with p.fitting("pitch pot"):
        p.box("plinth", (7.0, 0.3, -2.8), (1.0, 0.6, 1.0))
        p.lathe("metal", [(0.0, 0.0), (0.32, 0.02), (0.42, 0.3), (0.4, 0.5)], 7.0, 0.6, -2.8, n=12)
        p.cyl("liquid", 7.0, 0.6, -2.8, 0.38, 0.42, n=12, collide=False)
        p.lathe("tar", [(0.0, 0.0), (0.27, 0.0), (0.32, 0.45), (0.27, 0.9), (0.0, 0.9)], 7.4, 0.0, -1.6, n=12)
    p.room("canoe_bench", 3.4, -1.6, 7.8, 9.5, 0.0, 2.6, enclosed=False, fixtures=1)
    return p


def abyss_healers() -> Piece:
    st = style(ABY)
    p = Piece("abyss_healers", st, "healers", SRC[ABY] + ": abyss_healers; MUNGO_TRADES healers and nurses",
              name="Marsh house of healing", family="healers", types=["healers"], wealth=0.5)
    add_mats(p)
    p.io = io(ABY, "healers", "healers and nurses", inputs=["herbs", "linen", "arak", "salt"])
    s = ab_shell(p, 11.0, 8.5, sides={
        "front": [Opening(-2.0, kind="door"), Opening(1.4, kind="window"), Opening(3.9, kind="window")],
        "back": [Opening(-3.0, kind="window"), Opening(1.0, kind="window")],
        "left": [Opening(0.0, kind="window")], "right": [Opening(-1.5, kind="window")]})
    y0, h = p.y0, s.top - p.y0
    part_z(p, 2.4, s.z0, s.z1, h, doors=[(-1.2, dict(kind="door", approach=1.4, inside=1.4))])
    # ward: wash basin by the door, cots along the back, the brazier, waiting bench
    p.trough(-4.6, 1.6, 1.3, ry=PI / 2)
    for x in (-4.3, -2.9, -1.5, -0.1):
        p.bed(x, s.z0 + 1.1)
    p.hearth(0.6, 1.2, 0.9, 0.7, hood=False)
    p.bench(-4.3, 3.45, 1.6)
    p.room("ward", s.x0, s.z0, 2.3, s.z1, y0, s.top - 0.02, fixtures=2, lamps=True)
    # apothecary: herb drying rack, mortar table, jar shelves
    p.rack(3.8, s.z0 + 0.5, 1.6, 1.8, hangs="fabric", n=3)
    p.table(3.9, 1.6, 1.3, 0.7)
    p.shelves(s.x1 - 0.22, 0.6, 2.2, 0.36, 2.0, ry=-PI / 2, goods="jars")
    p.room("apothecary", 2.5, s.z0, s.x1, s.z1, y0, s.top - 0.02, fixtures=1)
    # sail veranda with a bench
    for x in (-5.0, 5.0):
        mast(p, x, 7.5, 3.2)
    sail(p, (-5.2, 2.6, 5.05), (5.2, 2.6, 5.05), (5.0, 3.2, 7.5), (-5.0, 3.2, 7.5), sag=0.3)
    p.bench(2.4, 6.0, 2.0, y=0.0, back=True)
    p.room("veranda", -5.0, 4.4, 5.0, 7.5, 0.0, 2.5, enclosed=False, fixtures=1)
    return p


def abyss_funerary_court() -> Piece:
    st = style(ABY)
    p = Piece("abyss_funerary_court", st, "funerary_court",
              SRC[ABY] + ": abyss_funerary_court; MUNGO_TRADES priests and undertakers (a funerary court or burial ground)",
              name="Marsh funerary court", family="funerary_court", types=["funerary_court"], wealth=0.5)
    add_mats(p)
    p.io = io(ABY, "funerary_court", "priests and undertakers", inputs=["linen", "lamp_oil", "lime"],
              outputs=["burial", "rites"])
    s = ab_shell(p, 7.0, 5.0, cx=0.0, cz=-4.0, sides={"front": [Opening(0.0, kind="door", w=1.4)],
                                                      "left": [Opening(0.0, kind="window")], "right": [Opening(0.0, kind="window")]})
    y0 = p.y0
    p.bier(0.0, -4.4, ry=PI / 2)
    p.table(0.0, s.z0 + 0.35, 1.4, 0.5, 0.9)
    for x in (-2.6, 2.6):
        p.bench(x, -4.3, 1.6, ry=PI / 2)
        p.lamp(x * 0.7, s.top - 0.05, -5.2, hang=0.7)
    p.room("chapel", s.x0, s.z0, s.x1, s.z1, y0, s.top - 0.02, fixtures=1)
    # the court: compound wall, closing walls beside the chapel, tombs, the stepped altar under a sail, grave posts
    p.compound_wall(-6.8, -1.5, 6.8, 6.3, 2.4, gates={"front": [Opening(0.0, kind="gate")]}, skip=("back",))
    for (xa, xb) in ((-3.55, -6.95), (6.95, 3.55)):       # n = -z (the back) for both runs
        p.wall((xa, -1.35), (xb, -1.35), 2.6, t=0.24, y0=0.0, probe=False)
    for sx in (-1, 1):
        for i in range(3):
            for row, z in enumerate((0.9, 3.4)):
                x = sx * (3.0 + 1.2 * i)
                with p.fitting("tomb"):
                    p.box("plinth", (x, 0.3, z), (0.95, 0.6, 1.9))
                    p.box("wall", (x, 0.68, z), (0.8, 0.16, 1.75), collide=False)
                    p.box("band", (x, 0.79, z), (0.82, 0.06, 0.3), collide=False)
    with p.fitting("stepped altar"):
        for k, (w_, d_) in enumerate(((1.9, 1.5), (1.4, 1.1), (0.9, 0.7))):
            p.box("plinth", (0.0, 0.14 + k * 0.28, 2.35), (w_, 0.28, d_))
        p.cyl("bronze", 0.0, 0.84, 2.35, 0.24, 0.12, r_top=0.32, n=12, collide=False)
    for x in (-1.9, 1.9):
        mast(p, x, 1.2, 3.0, pennant=False)
        mast(p, x, 3.6, 3.0, pennant=False)
    sail(p, (-1.9, 3.05, 1.2), (1.9, 3.05, 1.2), (1.9, 2.75, 3.6), (-1.9, 2.75, 3.6), sag=0.25, nu=3, nv=2)
    for (x, z) in ((-6.2, 5.7), (6.2, 5.7), (-6.2, -0.8), (6.2, -0.8)):
        mast(p, x, z, 3.4)
    p.room("court", -6.6, -1.2, 6.6, 6.1, 0.0, 3.0, enclosed=False, fixtures=1)
    return p


def abyss_mill() -> Piece:
    st = style(ABY)
    p = Piece("abyss_mill", st, "workshop", SRC[ABY] + ": abyss_mill (a mill: the windmill lifts water only); "
                                                     "MUNGO_TRADES granary keepers and millers",
              name="Marsh tower windmill", family="mill", types=["mill"], wealth=0.5)
    add_mats(p)
    p.io = io(ABY, "mill", "granary keepers and millers", inputs=["millet", "sorghum", "barley"],
              outputs=["flour", "meal"], station="millstones")
    r, t, H = 3.2, 0.45, 6.0
    p.lathe("plinth", [(0.0, 0.3), (r + 0.4, 0.3), (r + 0.4, 0.0), (0.0, 0.0)], 0.0, 0.0, 0.0, n=24, smooth=False)
    p._collide_box((0.0, 0.15, 0.0), (2 * r, 0.3, 2 * r), None)
    p.y0 = 0.3
    p.ring_wall(0.0, 0.0, r, H + 0.3, t=t, n=24, y0=0.0, gaps=[
        (PI / 2, 1.2, Opening(0.0, kind="door", w=1.2)),
        (PI, 0.8, Opening(0.0, kind="window", w=0.7, h=0.8, sill=1.5)),
        (0.0, 0.8, Opening(0.0, kind="window", w=0.7, h=0.8, sill=3.4))])
    p.lathe("band", [(r + t / 2 + 0.02, H - 0.35), (r + t / 2 + 0.02, H - 0.1)], 0.0, 0.0, 0.0, n=24)
    ro = r + t / 2
    p.roof_cone(0.0, 0.0, ro, H + 0.3, 2.6, overhang=0.45, role="thatch", t=0.3, n=24)
    yi = p.y0
    p.millstones(-0.7, -0.5, 0.7)
    p.tube("timber", (-0.7, yi + 1.6, -0.5), (-0.7, H + 1.0, -0.5), 0.1, n=8)
    p.sacks(-1.4, 1.5, 5)
    p.room("mill_floor", -2.0, -2.0, 2.0, 2.0, yi, H + 0.2, fixtures=1, lamps=True)
    # windshaft, hub and four canvas sails on the +z face
    hy, hz = H + 1.0, ro + 0.85
    p.mb.add_cylinder("timber", 0.13, 0.13, 2.4, n_seg=10, center=(0.0, hy, hz - 1.0), rot=K.rot_x(PI / 2))
    p.mb.add_cylinder("metal", 0.3, 0.3, 0.45, n_seg=12, center=(0.0, hy, hz + 0.1), rot=K.rot_x(PI / 2))
    for k in range(4):
        a = PI / 4 + k * PI / 2
        ux, uy = math.cos(a), math.sin(a)
        vx, vy = -uy, ux
        tip = (ux * 4.5, hy + uy * 4.5, hz + 0.15)
        p.tube("timber", (0.0, hy, hz + 0.15), tip, 0.06, n=6)
        q = [(ux * r0 + vx * w0, hy + uy * r0 + vy * w0, hz + 0.22) for (r0, w0) in ((0.9, 0.05), (4.3, 0.05), (4.3, 1.05), (0.9, 0.85))]
        p.quad("sail", q)
        for r0 in (1.6, 2.7, 3.8):
            p.tube("timber", (ux * r0, hy + uy * r0, hz + 0.18), (ux * r0 + vx * 1.0, hy + uy * r0 + vy * 1.0, hz + 0.18), 0.025, n=4)
        p.tube("timber", (ux * 0.9 + vx * 1.0, hy + uy * 0.9 + vy * 1.0, hz + 0.18),
               (ux * 4.3 + vx * 1.0, hy + uy * 4.3 + vy * 1.0, hz + 0.18), 0.025, n=4)
    # the sack lean-to on the back (-x) side, corrugated
    lean_to(p, -6.6, -2.2, -3.3, 2.2, 2.35, 2.95, high="right", posts=((0, 0), (0, 1)))
    p.sacks(-5.4, -1.2, 6, y=0.006)                # sacks() sinks its bags 5 mm below y
    p.crates(-5.6, 1.0, 3, s=0.5, y=0.0)
    p.room("sack_store", -6.6, -2.2, -3.4, 2.2, 0.0, 2.3, enclosed=False, fixtures=1)
    return p


def abyss_dairy() -> Piece:
    p = K.trade_dairy("abyss_dairy", ABY, w=9.0, d=7.5, name="Marsh dairy and byre",
                      source=SRC[ABY] + ": abyss_dairy (a dairy and byre); MUNGO_TRADES dairymen")
    add_mats(p)
    p.io = io(ABY, "dairy", "dairymen", inputs=["goat_milk", "camel_milk", "salt"], outputs=["butter", "cheese", "laban"])
    # the byre: open corrugated lean-to on posts with mangers, a pen in front; milk-cooling jars under the eaves
    x0, x1 = 4.55, 10.5
    lean_to(p, x0, -3.75, x1, 0.6, 2.5, 3.0, high="left", posts=((1, 0), (1, 1), (0, 1)))
    for z in (-3.1, -1.3):
        p.trough(7.4, z, 1.6, y=0.0)
    p.pen(x0, 0.8, x1, 4.2, gate_side="front", y=0.0)
    p.room("byre", x0, -3.75, x1, 0.6, 0.0, 2.4, enclosed=False, fixtures=1)
    with p.fitting("cooling jars"):
        for x in (-3.6, -2.9):
            jar(p, x, 4.65, 0.0, 1.0)
    return p


def abyss_tar_works() -> Piece:
    st = style(ABY)
    ruling = (f"{KRA} s3.3 (the Mungo tar-boiling works); MUNGO_TRADES industrial workers gap (a works: the town has "
              "no refinery or mill)")
    p = Piece("abyss_tar_works", st, "workshop", SRC[ABY] + ": abyss_tar_works (Mungo tar-boiling works)",
              name="Mungo tar-boiling works", family="tar_works", types=["tar_works", "works"], wealth=0.4)
    add_mats(p)
    p.io = io(ABY, "smithy", "industrial workers", ruling=ruling, inputs=["crude_tar", "reed_fuel", "firewood"],
              outputs=["pitch", "boat_tar", "caulking"], station="tar_kettle", supplies=["abyss_boatyard"])
    # pitch store (enclosed, corrugated lean-to roof)
    s = ab_shell(p, 5.6, 5.0, cx=4.6, cz=-3.5, roof="shed", sides={"front": [Opening(-0.9, kind="door")],
                                                                     "right": [Opening(0.0, kind="window")]})
    y0 = p.y0
    for i in range(3):
        for j in range(2):
            p.lathe("tar", [(0.0, 0.0), (0.27, 0.0), (0.32, 0.45), (0.27, 0.9), (0.0, 0.9)], s.x0 + 0.45 + 0.7 * i,
                    y0, s.z0 + 0.45 + 0.7 * j, n=12)
    p._collide_box((s.x0 + 1.15, y0 + 0.45, s.z0 + 0.8), (2.1, 0.9, 1.4), None)
    p.shelves(s.x1 - 0.22, (s.z0 + s.z1) / 2, 2.4, 0.36, 2.0, ry=-PI / 2, goods="jars")
    p.crates(s.x0 + 0.6, s.z1 - 0.9, 2, s=0.5)
    p.room("pitch_store", s.x0, s.z0, s.x1, s.z1, y0, s.top - 0.05, fixtures=1)
    # the boiling shed on posts
    sx0, sx1, sz0, sz1 = -7.5, 0.6, -6.0, 1.0
    hp = 3.5
    for x in np.linspace(sx0, sx1, 4):
        for z in (sz0, sz1):
            p.post(float(x), z, hp, 0.22, y0=0.0)
    p.roof_gable(sx0 - 0.12, sz0 - 0.12, sx1 + 0.12, sz1 + 0.12, hp, axis="x", fill=(False, False))
    with p.fitting("kettle bench"):
        p.box("plinth", (-3.5, 0.4, -5.0), (6.0, 0.8, 1.2))
        for x in (-5.4, -3.5, -1.6):
            p.box("liquid", (x, 0.3, -4.39), (0.5, 0.36, 0.02), collide=False)
            p.lathe("metal", [(0.0, 0.0), (0.34, 0.02), (0.52, 0.28), (0.55, 0.55), (0.5, 0.55)], x, 0.8, -5.0, n=14)
            p.cyl("liquid", x, 0.8, -5.0, 0.49, 0.47, n=14, collide=False)
            p.tube("metal", (x, 2.0, -5.0), (x, 2.6, -5.3), 0.12, n=8)
        p.box("trim", (-3.5, 2.7, -5.35), (6.2, 0.16, 1.1), collide=False)
    p.box("plinth", (-3.5, 3.0, -6.2), (1.1, 6.0, 1.0))
    p.cyl("metal", -3.5, 6.0, -6.2, 0.3, 0.6, n=10, collide=False)
    p.pit(-5.0, -1.6, 2.4, 0.9, 0.5, y=0.0, role="plinth")
    with p.fitting("pitch moulds"):
        for i in range(4):
            p.box("tar", (-2.4 + 0.5 * (i % 2), 0.1 + 0.2 * (i // 2), -1.6), (0.42, 0.2, 0.7), chamfer=True)
    with p.fitting("reed fuel"):
        for i in range(5):
            p.mb.add_cylinder("reed", 0.2, 0.2, 2.6, n_seg=8,
                              center=(-5.7, 0.2 + 0.36 * (i // 3), 3.4 + 0.42 * (i % 3) + 0.2 * (i // 3)), rot=K.rot_z(PI / 2))
        p._collide_box((-5.7, 0.4, 3.85), (2.6, 0.8, 1.4), None)
    p.room("boiling_shed", sx0, sz0, sx1, sz1, 0.0, hp, enclosed=False, fixtures=2)
    # crude-tar seep pit and the salvaged tank on cradles; finished pitch barrels by the yard gate
    p.pit(1.6, 4.0, 2.2, 1.6, 0.4, y=0.0, role="plinth")
    with p.fitting("crude tank"):
        p.mb.add_cylinder("trim", 0.9, 0.9, 3.2, n_seg=16, center=(5.0, 1.15, 3.6), rot=K.rot_z(PI / 2))
        for x in (3.9, 6.1):
            p.box("timber", (x, 0.3, 3.6), (0.3, 0.6, 1.6))
        p.tube("metal", (3.4, 1.2, 3.6), (2.6, 0.5, 3.9), 0.06, n=6)
        p._collide_box((5.0, 1.15, 3.6), (3.2, 1.8, 1.8), None)
    for i in range(3):
        with p.fitting("pitch barrel"):
            p.lathe("tar", [(0.0, 0.0), (0.27, 0.0), (0.32, 0.45), (0.27, 0.9), (0.0, 0.9)], 0.6 + 0.7 * i, 0.0, 1.9, n=12)
            p._collide_box((0.6 + 0.7 * i, 0.45, 1.9), (0.6, 0.9, 0.6), None)
    p.room("yard", -7.5, 1.0, 7.4, 5.4, 0.0, 3.0, enclosed=False, fixtures=1)
    return p


# ======================================================================================================================
# HYKKOUSOI
# ======================================================================================================================
def shell_of(p: Piece, w, d, cx=0.0, cz=0.0) -> K.Shell:
    t = p.style.wall_t
    sh = max(p.style.storey_h, p.style.door_h + 0.45, p.style.window[2] + p.style.window[1] + 0.4)
    top = 0.3 + sh
    return K.Shell(cx - w / 2 + t, cz - d / 2 + t, cx + w / 2 - t, cz + d / 2 - t, [0.3], top, cx - w / 2, cz - d / 2,
                   cx + w / 2, cz + d / 2)


def hyk_bakery() -> Piece:
    w, d = 10.0, 8.5
    p = K.trade_bakery("hyk_bakery", HYK, w=w, d=d, name="Ys bakehouse",
                       source=SRC[HYK] + ": hyk_bakery; YS_TRADES bakers")
    add_mats(p)
    p.io = io(HYK, "bakery", "bakers", inputs=["flour", "water", "sea_salt", "firewood"], outputs=["bread", "barley_cakes"])
    s = shell_of(p, w, d)
    hyk_dress(p, s, chimneys=[(s.x1 - 1.4, s.z0 + 1.4), (s.x0 + 1.4, s.z0 + 1.4)], hoods=[front_hood(p, s, 0.0)])
    bone_rail(p, (-4.6, d / 2 + 1.0), (-1.6, d / 2 + 1.0))
    bone_rail(p, (1.6, d / 2 + 1.0), (4.6, d / 2 + 1.0))
    return p


def hyk_butcher() -> Piece:
    w, d = 9.0, 7.5
    p = K.trade_butcher("hyk_butcher", HYK, w=w, d=d, name="Ys butcher's and slaughter shed",
                        source=SRC[HYK] + ": hyk_butcher; YS_TRADES butchers")
    add_mats(p)
    p.io = io(HYK, "butcher", "butchers", inputs=["swine", "goats", "sea_salt"])
    s = shell_of(p, w, d)
    hyk_dress(p, s, hoods=[front_hood(p, s, -1.2)], pod_corners=(0, 3))
    x0, x1, z0, z1 = w / 2 + 0.1, w / 2 + 5.0, -d / 2, d / 2
    lean_to(p, x0, z0, x1, z1, 2.9, 3.5, high="left", posts=((1, 0), (1, 1)), post_role="bone")
    with p.fitting("hoist gallows"):
        for z in (-2.4, -0.2):
            p.cyl("bone", 6.6, 0.0, z, 0.09, 2.7, n=8)
        p.box("timber", (6.6, 2.6, -1.3), (0.2, 0.2, 2.6))
        p.tube("metal", (6.6, 2.5, -1.3), (6.6, 1.7, -1.3), 0.012, n=4)
        p.box("hide", (6.6, 1.25, -1.3), (0.45, 0.85, 0.35), chamfer=True, collide=False)
    p.pit(6.6, -1.3, 1.4, 0.8, 0.25, y=0.0, role="plinth")
    p.vat(8.3, 1.8, 0.5, 0.8, y=0.0, role="bronze")
    p.block(8.4, -2.6, y=0.0)
    bone_rail(p, (x1, z1), (x1, z0))
    p.room("slaughter_shed", x0, z0, x1, z1, 0.0, 2.8, enclosed=False, fixtures=1)
    return p


def hyk_brewhouse() -> Piece:
    w, d = 12.0, 9.0
    p = K.trade_brewhouse("hyk_brewhouse", HYK, w=w, d=d, still=True, name="Ys wine-press and still house",
                          source=SRC[HYK] + ": hyk_brewhouse (brewhouse or still; the wine-press); YS_TRADES brewers")
    add_mats(p)
    p.io = io(HYK, "brewhouse", "brewers", inputs=["grapes", "figs", "barley", "water", "firewood"],
              outputs=["wine", "fig_spirit", "barley_beer"], station="wine_press")
    s = shell_of(p, w, d)
    lever_press(p, 2.2, 0.8, ry=PI, y=p.y0, basket_role="plank")
    amphora_rack(p, -2.4, 0.6, n=4, y=p.y0)
    # the treading lagar outside the back door, under a shell lean-to
    lean_to(p, -3.6, -d / 2 - 4.0, 3.6, -d / 2 - 0.1, 2.9, 3.4, high="front", post_role="bone",
            posts=((0, 0), (1, 0)))
    with p.fitting("lagar"):
        p.box("plinth", (-2.0, 0.4, -d / 2 - 2.2), (2.6, 0.8, 2.4))
        p.box("liquid", (-2.0, 0.73, -d / 2 - 2.2), (2.2, 0.02, 2.0), collide=False)
        p.box("plinth", (-2.0, 0.15, -d / 2 - 0.75), (0.6, 0.3, 0.5))
    amphora_rack(p, 2.0, -d / 2 - 3.3, n=3, y=0.0)
    p.room("lagar_yard", -3.6, -d / 2 - 4.0, 3.6, -d / 2 - 0.1, 0.0, 2.9, enclosed=False, fixtures=1)
    hyk_dress(p, s, chimneys=[(s.x1 - 2.6, s.z0 + 1.2)], hoods=[front_hood(p, s, 0.0)])
    return p


def hyk_tannery() -> Piece:
    w, d = 14.0, 11.0
    p = K.trade_tannery("hyk_tannery", HYK, w=w, d=d, name="Ys tannery (sharkskin and ray-leather)",
                        source=SRC[HYK] + ": hyk_tannery (hides, and the sharkskin and ray-leather the sea gives); "
                                          "YS_TRADES tanners")
    add_mats(p)
    p.io = io(HYK, "tannery", "tanners", inputs=["hides", "sharkskin", "rayskin", "oak_bark", "lime", "sea_salt"],
              outputs=["leather", "shagreen", "sharkskin_leather"])
    hd = 5.0
    s = K.Shell(-w / 2 + 0.34, -d / 2 + 0.34, w / 2 - 0.34, -d / 2 + hd - 0.34, [0.08], 0.08 + 3.9, -w / 2, -d / 2, w / 2,
                -d / 2 + hd)
    hyk_dress(p, s, pod_corners=(0, 1), ribs=True, dome_r=min(w, hd) * 0.32)
    # ray-leather stretching frames (bone) and the shagreen polishing bench in the yard
    for i, x in enumerate((-5.6, -3.4)):
        with p.fitting("ray frame"):
            for sx in (-0.8, 0.8):
                p.cyl("bone", x + sx, 0.08, 4.6, 0.05, 2.0, n=6)
            p.tube("bone", (x - 0.8, 2.0, 4.6), (x + 0.8, 2.0, 4.6), 0.04, n=6)
            p.tube("bone", (x - 0.8, 0.35, 4.6), (x + 0.8, 0.35, 4.6), 0.04, n=6)
            p.box("rayskin", (x, 1.2, 4.6), (1.4, 1.4 - 0.2 * i, 0.02), collide=False)
    p.table(2.4, 4.6, 1.6, 0.7, 0.9, y=0.08)
    p.box("rayskin", (2.4, 0.08 + 0.91, 4.6), (1.0, 0.012, 0.5), collide=False)
    beam_house(p, -6.6, -5.1, 6.6, -0.9)
    return p


def hyk_customs_house() -> Piece:
    st = style(HYK)
    p = Piece("hyk_customs_house", st, "customs_house", SRC[HYK] + ": hyk_customs_house (a customs house on the main "
                                                                  "quay); YS_TRADES customs officers and clerks",
              name="Ys customs house", family="customs_house", types=["customs_house", "warehouse"], wealth=0.65)
    add_mats(p)
    p.io = io(HYK, "warehouse", "customs officers and clerks", inputs=["manifests", "landed_goods", "seals"],
              outputs=["duties", "cleared_goods", "bonded_goods"], station="customs_counter")
    y0 = p.ground_slab(-7.2, -5.2, 7.2, 8.7)
    h = 4.4
    ix0, iz0, ix1, iz1 = walls(p, -7, -5, 7, 5, h, sides={
        "front": [Opening(-2.6, kind="door", w=1.8, pair=True), Opening(3.0, kind="door"), Opening(-5.4, kind="window"),
                  Opening(0.4, kind="window")],
        "back": [Opening(-4.4, kind="door", w=1.8, pair=True), Opening(2.0, kind="window")],
        "left": [Opening(0.0, kind="window")], "right": [Opening(-2.4, kind="window", grille=True)]})
    part_z(p, 1.8, iz0, iz1, h, doors=[(1.6, dict(kind="door", approach=1.4, inside=1.4)),
                                       (-2.8, dict(kind="door", approach=1.4, inside=1.4))])
    part_x(p, 0.2, 1.9, ix1, h)
    # customs hall (process order: entry -> declaration counter -> weigh beam and inspection table -> seal desk)
    p.bench(-5.6, 3.8, 1.8, back=True, ry=PI / 2)
    p.counter(-3.4, 0.6, 4.4, 0.65, 1.05, grille=True)
    with p.fitting("weigh beam"):
        p.box("timber", (-5.6, 1.3 + y0, -2.4), (0.18, 2.6, 0.18))
        p.box("timber", (-5.6, y0 + 0.08, -2.4), (0.7, 0.16, 0.7))
        p.box("bronze", (-5.6, y0 + 2.4, -2.4), (1.6, 0.06, 0.06), collide=False)
        p.cyl("bronze", -6.3, y0 + 1.55, -2.4, 0.26, 0.05, n=12, collide=False)
        p.tube("metal", (-6.3, y0 + 2.4, -2.4), (-6.3, y0 + 1.6, -2.4), 0.012, n=4)
    p.table(-2.4, -2.6, 2.2, 1.1, 0.9)
    p.crates(-0.4, -3.8, 2, s=0.5)
    p.desk(-5.6, -4.1, 1.2, 0.6)
    p.room("customs_hall", ix0, iz0, 1.7, iz1, y0, y0 + h - 0.05, fixtures=3)
    p.desk(4.8, 3.6, 1.4, 0.7)
    p.strongbox(6.2, 1.0, s=0.6)
    p.shelves(ix1 - 0.22, 2.6, 1.8, 0.36, 2.0, ry=-PI / 2, goods="ledgers")
    p.pigeonholes(4.2, 0.55, 1.6, 1.2)
    p.room("tally_office", 1.9, 0.3, ix1, iz1, y0, y0 + h - 0.05, fixtures=1)
    p.crates(6.0, -2.6, 4, s=0.55)
    amphora_rack(p, 4.4, -0.8, n=4, y=y0)
    p.sacks(2.8, -4.2, 4)
    p.room("bonded_store", 1.9, iz0, ix1, 0.1, y0, y0 + h - 0.05, fixtures=1)
    top = y0 + h
    p.roof_flat(-7, -5, 7, 5, top, parapet=0.6)
    p.band(-7, -5, 7, 5, top - 0.75, 0.32)
    p.roof_dome(-2.6, 0.0, 3.0, top + 0.25, drum_h=0.6)
    # the quay portico (stoa) with one architrave
    ch = 3.95
    p.colonnade([(x, 8.25) for x in (-6.6, -4.4, -0.5, 1.4, 4.6, 6.6)], ch, r=0.22, beam_role=None)
    p.box("trim", (0.0, y0 + ch + 0.175, 8.25), (13.6, 0.35, 0.6))
    p.roof_flat(-7.0, 5.0, 7.0, 8.65, y0 + ch + 0.35, t=0.22, parapet=0.45, parapet_sides=("front", "left", "right"))
    p.room("quay_portico", -6.8, 5.0, 6.8, 8.5, y0, y0 + ch, enclosed=False, fixtures=1)
    s = K.Shell(ix0, iz0, ix1, iz1, [y0], top, -7, -5, 7, 5)
    hyk_dress(p, s, dome_r=3.0, dome_c=(-2.6, 0.0), pod_corners=(0, 1))
    return p


def hyk_healers() -> Piece:
    w, d = 13.0, 9.0
    p = K.trade_healers("hyk_healers", HYK, w=w, d=d, name="Ys Asclepeion (house of healing)",
                        source=SRC[HYK] + ": hyk_healers (Asclepeion); YS_TRADES healers and nurses")
    add_mats(p)
    p.io = io(HYK, "healers", "healers and nurses", inputs=["herbs", "linen", "fig_spirit", "honey"],
              outputs=["care", "incubation_cures"], station="incubation_cot")
    s = shell_of(p, w, d)
    y0 = p.y0
    # the stoa in front: columns, one architrave, flat roof; the lustral basin and the serpent-staff stele
    ch = 3.6
    zc = d / 2 + 3.0
    p.ground_slab(-w / 2 - 0.15, d / 2 + 0.15, w / 2 + 0.15, zc + 0.45)
    p.y0 = y0
    p.colonnade([(x, zc) for x in (-6.1, -3.6, -1.2, 1.2, 3.6, 6.1)], ch, r=0.22, beam_role=None, y0=y0)
    p.box("trim", (0.0, y0 + ch + 0.175, zc), (12.8, 0.35, 0.6))
    p.roof_flat(-w / 2, d / 2, w / 2, zc + 0.4, y0 + ch + 0.35, t=0.22, parapet=0.45, parapet_sides=("front", "left", "right"))
    pool(p, -4.4, d / 2 + 1.5, r=0.9, y=y0)
    with p.fitting("serpent stele"):
        p.stele(4.4, d / 2 + 1.5, h=1.9, y=y0)
        p.mb.add_polyline_tube("bronze", [(4.4 + 0.25 * math.sin(k * 1.3), y0 + 0.4 + 0.2 * k, d / 2 + 1.85)
                                          for k in range(9)], 0.035, n_seg=5)
    p.room("stoa", -w / 2 + 0.2, d / 2 + 0.1, w / 2 - 0.2, zc + 0.2, y0, y0 + ch, enclosed=False, fixtures=1)
    hyk_dress(p, s, pod_corners=(0, 1))          # the stoa roof covers the door: no conch hood
    return p


def hyk_watch_house() -> Piece:
    st = style(HYK)
    p = Piece("hyk_watch_house", st, "barracks", SRC[HYK] + ": hyk_watch_house (a watch house); YS_TRADES town guard",
              name="Ys watch house", family="barracks", types=["watch_house", "barracks"], wealth=0.5)
    add_mats(p)
    p.io = io(HYK, "barracks", "town guard", inputs=["food", "arms", "lamp_oil"], outputs=["watch", "arrests"],
              station="duty_counter")
    y0 = p.ground_slab(-6.15, -4.15, 6.15, 4.15)
    h = 3.9
    ix0, iz0, ix1, iz1 = walls(p, -6, -4, 6, 4, h, sides={
        "front": [Opening(-2.0, kind="door"), Opening(-4.6, kind="window"), Opening(3.6, kind="window", grille=True)],
        "back": [Opening(-3.0, kind="window"), Opening(3.0, kind="window")],
        "left": [Opening(0.0, kind="window")], "right": [Opening(-2.0, kind="window", grille=True)]})
    part_x(p, -0.1, ix0, ix1, h, doors=[(-0.8, dict(kind="door", approach=1.4, inside=1.4))])
    part_z(p, 1.6, 0.0, iz1, h, doors=[(1.4, dict(kind="door", approach=1.3, inside=1.3, style="iron"))])
    # duty room: waiting bench -> the duty counter -> warrant pigeonholes behind it
    p.bench(-5.3, 2.8, 1.6, ry=PI / 2, back=True)
    p.counter(-3.6, 1.0, 2.0, 0.6, 1.05)
    p.pigeonholes(-4.4, 0.25, 1.6, 1.2)
    p.room("duty_room", ix0, 0.0, 1.5, iz1, y0, y0 + h - 0.05, fixtures=2)
    # the cell
    p.bench(5.2, 2.0, 1.8, ry=-PI / 2)
    p.room("cell", 1.7, 0.0, ix1, iz1, y0, y0 + h - 0.05, fixtures=1)
    # dormitory: bunks along the back, mess table, armoury rack, hearth
    for x in (-3.6, -2.1, 0.6, 2.1):
        p.bunk(x, iz0 + 1.1)
    p.rack(ix1 - 0.5, -2.0, 1.8, 2.0, ry=PI / 2)
    for i in range(5):
        p.tube("timber", (ix1 - 0.42, y0 + 0.05, -2.7 + i * 0.3), (ix1 - 0.46, y0 + 2.4, -2.7 + i * 0.3), 0.02, n=4)
    p.hearth(ix0 + 0.6, -2.6, 0.9, 0.7, ry=PI / 2, hood=False)
    p.table(3.2, -1.2, 1.6, 0.8)
    p.room("dormitory", ix0, iz0, ix1, -0.2, y0, y0 + h - 0.05, fixtures=2)
    top = y0 + h
    p.roof_flat(-6, -4, 6, 4, top, parapet=0.6)
    p.band(-6, -4, 6, 4, top - 0.75, 0.32)
    p.roof_dome(0.0, -1.6, 2.0, top + 0.25, drum_h=0.6)
    # bell-cote on the front parapet and the signal brazier
    with p.fitting("bell-cote"):
        yb = top + 0.25
        for x in (2.6, 4.0):
            p.box("wall", (x, yb + 0.9, 3.75), (0.3, 1.8, 0.4))
        p.box("wall", (3.3, yb + 1.95, 3.75), (1.7, 0.3, 0.4))
        p.lathe("bronze", [(0.0, 0.0), (0.26, 0.0), (0.22, 0.12), (0.14, 0.42), (0.0, 0.46)], 3.3, yb + 1.25, 3.75, n=12)
    p.lathe("bronze", [(0.0, 0.0), (0.12, 0.0), (0.12, 0.9), (0.4, 1.15), (0.0, 1.0)], 4.6, top + 0.25, -2.8, n=12)
    s = K.Shell(ix0, iz0, ix1, iz1, [y0], top, -6, -4, 6, 4)
    hyk_dress(p, s, dome_r=2.0, dome_c=(0.0, -1.6), hoods=[front_hood(p, s, -2.0)], chimneys=[(ix0 + 0.6, -2.6)])
    return p


def hyk_river_quay() -> Piece:
    w, d, dy = 9.0, 16.0, 1.0
    p = K.trade_ferry_stage("hyk_river_quay", HYK, w=w, d=d, deck_y=dy, roof="dome", name="Ys river quay and barge landing",
                            source=SRC[HYK] + ": hyk_river_quay (a river quay and barge landing on the river that runs "
                                              "into the bay); YS_TRADES river bargemen and quay hands")
    add_mats(p)
    p.io = io(HYK, "ferry_stage", "river bargemen and quay hands", inputs=["barge_cargo", "bay_goods"],
              outputs=["landed_cargo", "loaded_barges"], station="quay_crane")
    p.derrick(2.6, 3.2, h=5.0, ry=-0.6, y=dy, boom=4.0)
    amphora_rack(p, -2.6, 2.0, n=4, ry=PI / 2, y=dy)
    p.crates(2.8, -2.4, 4, s=0.55, y=dy)
    p.sacks(-2.8, -1.0, 4, y=dy)
    bone_rail(p, (-w / 2 + 0.15, -d / 2 + 3.6), (-w / 2 + 0.15, d / 2 - 0.3), y=dy)
    bone_rail(p, (w / 2 - 0.15, -d / 2 + 0.6), (w / 2 - 0.15, d / 2 - 0.3), y=dy, gaps=((0.45, 0.8),))
    # the moored barge alongside (+x), on the river bed level
    with p.fitting("barge"):
        bx = w / 2 + 1.7
        p.box("plank", (bx, 0.3, 2.0), (2.4, 0.6, 7.0))
        for s_ in (-1, 1):
            p.box("timber", (bx + s_ * 1.15, 0.72, 2.0), (0.12, 0.24, 7.0), collide=False)
        p.crates(bx, 3.0, 2, s=0.55, y=0.6)
    dome_ribs(p, -w / 2 + 1.8, -d / 2 + 1.7, 3.0 * 0.32, dy + 2.95 + 0.85, n=6)     # the booth's dome (3.4 x 3.0 shell)
    p.room("landing_deck", -w / 2, -d / 2 + 3.4, w / 2, d / 2, dy, dy + 3.0, enclosed=False, fixtures=2)
    return p


def hyk_orchard() -> Piece:
    w, d = 10.0, 7.0
    p = K.trade_orchard_shed("hyk_orchard", HYK, w=w, d=d, name="Ys orchard packing shed",
                             source=SRC[HYK] + ": hyk_orchard (an orchard on the north-west bay's land); YS_TRADES orchardmen")
    add_mats(p)
    p.io = io(HYK, "orchard_shed", "orchardmen", inputs=["figs", "olives", "citrons", "pomegranates"],
              outputs=["fruit", "dried_figs", "olive_oil"])
    y0 = p.y0
    lever_press(p, 1.6, -0.4, ry=PI / 2, y=y0, basket_role="plank")
    amphora_rack(p, -2.8, 2.2, n=3, y=y0)
    # the drying yard in front: slatted fig racks, baskets, a bone rail with the arch left open
    for x in (-3.6, 3.6):
        with p.fitting("fig rack"):
            p.table(x, d / 2 + 2.2, 2.2, 1.2, 0.8, y=0.0)
            p.box("reed", (x, 0.82, d / 2 + 2.2), (2.1, 0.02, 1.1), collide=False)
    with p.fitting("baskets"):
        for i in range(3):
            p.cyl("reed", 1.6 + 0.6 * i, 0.0, d / 2 + 3.6, 0.25, 0.4, r_top=0.3, n=10)
    bone_rail(p, (-w / 2, d / 2 + 4.4), (w / 2, d / 2 + 4.4), gaps=((0.38, 0.62),))
    p.room("drying_yard", -w / 2, d / 2 + 0.4, w / 2, d / 2 + 4.3, 0.0, 2.5, enclosed=False, fixtures=1)
    s = shell_of(p, w, d)
    pods(p, s, corners=(2, 3), extra=0.4)                 # front corners (the lean-to roof rises to the back)
    return p


def hyk_dairy() -> Piece:
    w, d = 10.0, 8.0
    p = K.trade_dairy("hyk_dairy", HYK, w=w, d=d, name="Ys dairy and byre",
                      source=SRC[HYK] + ": hyk_dairy (a dairy byre behind the farmhouses); YS_TRADES dairymen")
    add_mats(p)
    p.io = io(HYK, "dairy", "dairymen", inputs=["goat_milk", "cow_milk", "sea_salt"], outputs=["butter", "cheese", "curds"])
    s = shell_of(p, w, d)
    hyk_dress(p, s, hoods=[front_hood(p, s, 0.0)], pod_corners=(0, 3))
    x0, x1 = w / 2 + 0.1, w / 2 + 6.0
    lean_to(p, x0, -d / 2, x1, 0.6, 2.7, 3.2, high="left", post_role="bone", posts=((1, 0), (1, 1)))
    for z in (-3.2, -1.4):
        p.trough(x0 + 3.0, z, 1.6, y=0.0)
    p.pen(x0, 0.8, x1, d / 2 + 0.5, gate_side="front", y=0.0)
    p.room("byre", x0, -d / 2, x1, 0.6, 0.0, 2.6, enclosed=False, fixtures=1)
    return p


def hyk_sty_coop() -> Piece:
    w, d = 11.0, 9.0
    p = K.trade_sty_coop("hyk_sty_coop", HYK, w=w, d=d, name="Ys sty and duck coop",
                         source=SRC[HYK] + ": hyk_sty_coop (a sty and duck coop beside the farmhouses); "
                                           "YS_TRADES swineherds and duck keepers")
    add_mats(p)
    p.io = io(HYK, "sty_coop", "swineherds and duck keepers", outputs=["pork", "duck", "eggs"])
    pool(p, 1.0, 1.6, r=1.05, y=0.0, rim=0.22)              # the duck pond in the pen
    s = K.Shell(-w / 2 + 0.34, -d / 2 + 0.34, w / 2 - 0.34, -d / 2 + 4.0 - 0.34, [0.3], 0.3 + 2.95, -w / 2, -d / 2, w / 2,
                -d / 2 + 4.0)
    hyk_dress(p, s, dome_r=min(w, 4.0) * 0.32, pod_corners=(0, 1))
    return p


def hyk_cenotaph_court() -> Piece:
    w, d = 15.0, 13.0
    p = K.trade_funerary_court("hyk_cenotaph_court", HYK, w=w, d=d, name="Ys cenotaph court",
                               source=SRC[HYK] + ": hyk_cenotaph_court; YS_TRADES priests and undertakers (no burial "
                                                 "ground: the most sacred sites lie on the sea bottom)")
    add_mats(p)
    p.io = io(HYK, "funerary_court", "priests and undertakers", inputs=["linen", "lamp_oil", "sinking_stones"],
              outputs=["sea_burial", "memorial_rites"], station="bier")
    cd = 5.5
    # laying-out: shrouds and sinking stones beside the bier; the court: shell cenotaphs, lustral basin, the exedra
    with p.fitting("sinking stones"):
        for i in range(4):
            p.sphere("plinth", (-3.0 + 0.45 * i, p.y0 + 0.16, -d / 2 + 1.0), 0.18, scale=(1, 0.8, 1), n=8)
    yc = 0.1                                                  # the court paving's top
    for i, x in enumerate((-5.2, -2.6, 2.6, 5.2)):
        with p.fitting("cenotaph"):
            z = 1.2 if i % 2 else 0.4
            p.box("plinth", (x, yc + 0.2, z), (1.2, 0.4, 1.0))
            p.lathe("trim", [(0.55, 0.0), (0.5, 0.25), (0.36, 0.6), (0.16, 0.85), (0.0, 0.9)], x, yc + 0.4, z, n=12)
    pool(p, 0.0, 2.9, r=1.0, y=yc)
    for sgn in (1, -1):                                       # two curved benches facing the basin
        with p.fitting("curved bench"):
            a = PI / 2 if sgn > 0 else -PI / 2
            p.lathe("trim", [(2.3, 0.0), (2.75, 0.0), (2.75, 0.45), (2.3, 0.45), (2.3, 0.0)], 0.0, yc, 2.9, n=8,
                    theta0=a - 0.5, theta1=a + 0.5, smooth=False)
            p._collide_box((sgn * 2.5, yc + 0.22, 2.9), (0.5, 0.45, 2.2), None)
    s = K.Shell(-w * 0.3 + 0.34, -d / 2 + 0.34, w * 0.3 - 0.34, -d / 2 + cd - 0.34, [yc], yc + 3.9, -w * 0.3, -d / 2,
                w * 0.3, -d / 2 + cd)
    hyk_dress(p, s, hoods=[(0.0, -d / 2 + cd + 0.02, yc + 2.5 + 0.65 + 0.22, 0.0)], pod_corners=(0, 1))
    return p


def hyk_quarry_smelter() -> Piece:
    st = style(HYK)
    ruling = ("Ruling #13 (core/region/CONTINENTAL-SCOPE.md): Sideros (744,784) Fe 180 / Coal 132 / Clay 255, ~3,000 "
              "people, ships bloomery iron, coal and potter's / amphora clay by barge to Tethis; Skopelos Isle (724,847) "
              "colliery and forge. Bloomery row: 2 iron-ore + 2 charcoal/coke + limestone flux + fireclay lining -> "
              "iron bar + slag")
    p = Piece("hyk_quarry_smelter", st, "workshop", SRC[HYK] + ": hyk_quarry_smelter (Sideros & Skopelos Isle, Ruling #13)",
              name="Sideros ore quarry and bloomery", family="quarry_smelter", types=["quarry", "smelter", "mine_head"],
              wealth=0.45)
    add_mats(p)
    p.io = io(HYK, "mine_head", "miners", ruling=ruling, inputs=["iron_ore", "charcoal", "coal", "limestone_flux", "fireclay"],
              outputs=["bloom_iron", "iron_bar", "slag", "potters_clay"], station="bloomery",
              seats=["Sideros (744,784)", "Skopelos Isle (724,847)"])
    w, d = 18.0, 14.0
    # the bloom forge (enclosed, domed) at the front right
    s = K.build_shell(p, 7.0, 5.6, cx=w / 2 - 3.8, cz=d / 2 - 3.2, front=[Opening(-1.2, kind="door")],
                      room_name="bloom_forge", fixtures=1)
    y0 = p.y0
    p.forge(s.x0 + 1.4, s.z0 + 0.9, flue_to=s.top - 0.02)  # hood flue to the ceiling, under the roof chimney
    with p.fitting("bar stock"):
        for k in range(4):
            p.box("metal", (s.x1 - 1.0, y0 + 0.05 + 0.08 * k, s.z1 - 0.7), (1.2, 0.07, 0.5), chamfer=True, collide=False)
        p._collide_box((s.x1 - 1.0, y0 + 0.2, s.z1 - 0.7), (1.2, 0.4, 0.5), None)
    hyk_dress(p, s, chimneys=[(s.x0 + 1.4, s.z0 + 0.9)], hoods=[(s.ox0 + 3.5 - 1.2, s.oz1 + 0.02, y0 + 3.37, 0.0)],
              pod_corners=(1, 2))
    # the ore face at the back: stepped benches of ironstone-red clay and stone
    for k in range(3):
        hh = (k + 1) * 0.95
        p.box("earth" if k % 2 else "plinth", (-2.0, hh / 2, -d / 2 + 0.6 + (2 - k) * 1.2), (w - 4.0 - 2 * k, hh, 1.2))
    p.derrick(3.4, -2.4, h=5.5, ry=0.5, y=0.0, boom=4.0)
    p.room("ore_face", -w / 2, -d / 2, w / 2, -d / 2 + 3.6, 0.0, 3.0, enclosed=False, fixtures=1)
    # the smelting floor under a shell-scale lean-to: two bloomery shaft furnaces with tall stacks, bellows, roasting
    # hearth, slag and charcoal heaps, ore heap
    lean_to(p, -8.4, -2.4, 1.2, 1.6, 3.4, 4.0, high="back", post_role="bone", posts=((0, 1), (1, 1), (0, 0), (1, 0)))
    for x in (-5.4, -1.6):
        with p.fitting("bloomery"):
            p.cyl("plinth", x, 0.0, -1.2, 0.95, 0.4, n=14)
            p.lathe("earth", [(0.85, 0.0), (0.78, 1.2), (0.55, 2.4), (0.4, 3.6), (0.46, 3.7), (0.32, 3.7)], x, 0.4, -1.2, n=14)
            p.box("liquid", (x, 0.75, -0.42), (0.4, 0.4, 0.06), collide=False)
            p.tube("earth", (x + 0.95, 0.95, -1.0), (x + 0.6, 0.85, -1.1), 0.08, n=6)
            p.box("hide", (x + 1.35, 0.55, -1.0), (0.5, 0.35, 0.8), chamfer=True)
            p.box("plank", (x + 1.35, 0.33, -1.0), (0.6, 0.08, 0.9), collide=False)
            p._collide_box((x, 2.0, -1.2), (1.6, 4.0, 1.6), None)
    with p.fitting("roasting hearth"):
        p.box("plinth", (-3.5, 0.25, 1.0), (2.0, 0.5, 1.0))
        p.box("earth", (-3.5, 0.51, 1.0), (1.7, 0.03, 0.7), collide=False)
    for (x, z, rr, role) in ((-7.6, 0.6, 0.8, "metal"), (0.2, 0.8, 0.7, "liquid"), (-7.4, -1.6, 0.7, "earth")):
        with p.fitting("heap"):
            p.lathe(role, [(rr, 0.0), (rr * 0.92, rr * 0.22), (rr * 0.66, rr * 0.44), (rr * 0.3, rr * 0.56), (0.0, rr * 0.6)],
                    x, 0.0, z, n=12)
            p._collide_box((x, rr * 0.27, z), (rr * 1.6, rr * 0.55, rr * 1.6), None)
    p.room("smelting_floor", -8.4, -2.4, 1.2, 1.6, 0.0, 3.3, enclosed=False, fixtures=2)
    # clay settling pit, washing trough, iron bars for the Tethis barge
    p.pit(-5.5, 4.4, 2.6, 1.6, 0.45, y=0.0, role="plinth")
    with p.fitting("clay blocks"):
        for k in range(3):
            p.box("earth", (-2.6, 0.15 + 0.3 * k, 4.4), (0.9 - 0.15 * k, 0.3, 0.7), chamfer=True)
    p.trough(-0.6, 4.4, 1.6, y=0.0)
    p.crates(-7.6, 5.6, 2, s=0.55, y=0.0)
    p.room("clay_yard", -w / 2, 2.2, 1.6, d / 2, 0.0, 2.5, enclosed=False, fixtures=1)
    return p


# ----------------------------------------------------------------------------------------------------------------------
def build() -> list:
    ps = [abyss_bakery(), abyss_butcher(), abyss_brewhouse(), abyss_tannery(), abyss_boatyard(), abyss_healers(),
          abyss_funerary_court(), abyss_mill(), abyss_dairy(), abyss_tar_works(),
          hyk_bakery(), hyk_butcher(), hyk_brewhouse(), hyk_tannery(), hyk_customs_house(), hyk_healers(),
          hyk_watch_house(), hyk_river_quay(), hyk_orchard(), hyk_dairy(), hyk_sty_coop(), hyk_cenotaph_court(),
          hyk_quarry_smelter()]
    for p in ps:
        add_mats(p)
    return ps


NEED_ROOMS = {
    "abyss_bakery": ("bakehouse", "bread_front"), "abyss_butcher": ("shop", "slaughter_yard"),
    "abyss_brewhouse": ("brewhouse", "drying_deck"), "abyss_tannery": ("beam_house", "yard"),
    "abyss_boatyard": ("shed", "loft_store", "canoe_bench"), "abyss_healers": ("ward", "apothecary", "veranda"),
    "abyss_funerary_court": ("chapel", "court"), "abyss_mill": ("mill_floor", "sack_store"),
    "abyss_dairy": ("churn_room", "cheese_room", "byre"), "abyss_tar_works": ("pitch_store", "boiling_shed", "yard"),
    "hyk_bakery": ("bakehouse",), "hyk_butcher": ("shop", "slaughter_shed"), "hyk_brewhouse": ("brewhouse", "lagar_yard"),
    "hyk_tannery": ("beam_house", "yard"), "hyk_customs_house": ("customs_hall", "tally_office", "bonded_store", "quay_portico"),
    "hyk_healers": ("ward", "stoa"), "hyk_watch_house": ("duty_room", "cell", "dormitory"),
    "hyk_river_quay": ("booth", "landing_deck"), "hyk_orchard": ("packing_shed", "drying_yard"),
    "hyk_dairy": ("churn_room", "cheese_room", "byre"), "hyk_sty_coop": ("sty_shed",),
    "hyk_cenotaph_court": ("chapel", "court"), "hyk_quarry_smelter": ("bloom_forge", "ore_face", "smelting_floor", "clay_yard"),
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
        assert io_.get("tradesTable"), f"{p.key}: io lacks its *_TRADES table"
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
    glb, meta = K.write_pack("trades-abyss-hykkousoi", ps, title="Trades: eastern-abyssal (Mungo) and Hykkousoi (Ys)",
                             culture="mixed")
    check(ps, meta)
    print("trades-abyss-hykkousoi OK")
