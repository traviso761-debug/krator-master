#!/usr/bin/env python3
"""
godot/tools/build_native_trades_screamers_port.py -- the `trades-screamers-port` native building pack: the everyday trade
and rite buildings the Screamers' village (settlements/screamers) and the Ancient Port kit (kits/port) lack
(Godot-native, 1K PBR, enterable).

Source: KIT-RIDE-ALONG-BUILDINGS.md s5 Wave 3 no. 3 (settlements/screamers: 14 pieces) and no. 5 (kits/port: six of its
seven; pk_quarantine_lock is already built, in civic-trade). Every piece carries `io` from its culture's *_TRADES row
(SCREAM_TRADES in settlements/screamers/src/96s-screamers-trades.js, PORT_TRADES in kits/port/src/89x-port-trades.js).
None of the 20 had a piece before: no scr_* / pk_* key (or the same trade for the culture) in godot/data/kits (the
screamers and port kits' GLB prototypes), and the two tables map these trades to `keys: []` gaps (or na).

Screamers (LORE s6.7; the village's vocabulary, settlements/screamers/src/71-village.js: "Amazonian post-apocalyptic:
lashed hardwood posts, palm thatch, and flattened sheet salvaged off the arcology"; hexagonal plans, steep thatch
pyramids, the skull and painted dots; bloodwood-red paint; ochre rag, black and bone; the millipede ranch):
  scr_hypertree_rite_altar  temple: stepped rubble platform at the foot of a hypertree, its maw, the binding posts and
                            altar stone, skull strings from the pollarded limbs; the keepers' hex hut (LORE s6.7)
  scr_skull_shrine          shrine: hex hut lined with skull racks, painted dots, offering stone, totem and skull cairn
  scr_talk_good_lodge       school: the elders' lodge where captives are taught to Talk Good (dais of elders' seats,
                            tethered captives' rows, fire, mask rack)
  scr_warriors_lodge        barracks: great hex lodge (sleeping platforms, spear and blade racks, war drum, trophy skulls)
                            with a lashed lookout platform
  scr_bone_ground           funerary court: palisaded bone ground (excarnation platforms, ossuary cribs, skull cairns,
                            painted stones) and the bone-keeper's hut
  scr_raider_barge_slip     boatyard (Ruling #11, the coastal raider-barge village): a crude barge on the slip under a
                            thatched shed, scrap-plated, ram and skull figurehead; scrap heaps; store
  scr_cookhouse_oven        bakers: cookhouse with the bake ovens and an open scrap-roofed roasting kitchen
  scr_slaughter_smoke       butchers: slaughter shop, millipede gallows and blood trough, and a smoke house
  scr_dye_rag_shed          weavers and dyers: rag and dye yard (ochre, black and bone rags), loom in the stock room
  scr_brew_shed             brewers: jungle-fruit brew shed (mash trough, fermenting tuns, brew gourds, log mortar)
  scr_tannery               tanners: beam house and pit yard for the ranch's hides and chitin
  scr_healer_hut            healers: hex healer's hut (mats, herb bundles, gourd shelves, mortar, hearth, bone chimes)
  scr_fish_platform         fishers: platform on a jungle stream (gutting shed, wicker traps, a dugout, spear rack)
  scr_barter_mill           market: the barter ground (open thatched pavilion, mats of goods), a millipede-turned edge
                            mill, the mill hut and a stilted granary
Port (the Ancient port reclaimed by Hook: board-formed concrete, shipping-container steel, corrugated iron, rust):
  pk_hostel        hostel: travellers' hostel by the passenger terminal (common room, keeper's desk, stove; dormitory)
  pk_quay_watch    watch_house: quay watch house (duty room, holding cell, arms rack; lookout room, signal mast)
  pk_chandlery     shop: chandlery (rope, chain, anchors, oilskins, lanterns; store above) and a container store
  pk_seamens_mess  tavern: seamen's mess under a corrugated barrel vault (long tables, serving counter, galley range)
  pk_substation    power_house: port substation (transformer hall, control room, fenced insulator gantry yard)
  pk_ferry_landing ferry_stage: ferry landing (deck, fare booth, waiting shelter, pontoon stage, fenders, bell)

Run:  python godot/tools/build_native_trades_screamers_port.py          (writes the pack + merges the manifest entry)
      python godot/tools/build_native_trades_screamers_port.py --dry    (compile only: sizes, tris, doors, lane moves)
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
TAU = 2 * PI
C30 = math.cos(PI / 6)
SCR, PORT = "screamers", "port"
KRA = "KIT-RIDE-ALONG-BUILDINGS.md"
SRC = {SCR: f"{KRA} s5 Wave 3 no. 3 (settlements/screamers", PORT: f"{KRA} s5 Wave 3 no. 5 (kits/port"}
PACK = "trades-screamers-port"

# extra material roles (one texture set per culture, shared by its pieces): (lib, tint, keep, tile_m, metallic, res)
EXTRA = {
    SCR: {"skull": ("bone.skull", (0.90, 0.86, 0.76), 0.7, 0.5, 0.0, 512),
          "bone": ("organic.bone", (0.90, 0.86, 0.78), 0.7, 1.0, 0.0, 512),
          "paint": ("plaster.limewash.red", K._hex("9E2A1C"), 0.35, 1.0, 0.0, 512),
          "soot": ("ash.hearth", (0.16, 0.14, 0.13), 0.6, 1.2, 0.0, 512),
          "scrap": ("metal.corrugated.rusty", (0.62, 0.50, 0.42), 0.75, 1.6, 0.3, 512),
          "rope": ("fibre.rope", (0.72, 0.62, 0.44), 0.7, 0.8, 0.0, 512),
          "chitin": ("chitin.millipede", (0.70, 0.52, 0.36), 0.75, 1.0, 0.0, 512),
          "bark": ("bark.strangler", (0.40, 0.31, 0.25), 0.75, 2.4, 0.0, 1024),
          "rag": ("cloth.weave.burlap", K._hex("C8862E"), 0.5, 1.2, 0.0, 512),
          "rag_dark": ("cloth.weave.burlap", (0.17, 0.15, 0.13), 0.5, 1.2, 0.0, 512),
          "gourd": ("organic.gourd", (0.86, 0.70, 0.42), 0.7, 0.8, 0.0, 512),
          "wicker": ("fibre.rope", (0.70, 0.58, 0.38), 0.75, 0.5, 0.0, 512),
          "totem": ("wood.totem.adzed", (0.62, 0.48, 0.36), 0.75, 1.6, 0.0, 512)},
    PORT: {"rust": ("metal.rust.plate", (0.70, 0.50, 0.38), 0.7, 1.6, 0.4, 512),
           "hazard": ("cyber.stripe.hazard", (1.0, 1.0, 1.0), 0.85, 1.0, 0.0, 512),
           "rope": ("fibre.rope", (0.76, 0.68, 0.50), 0.7, 0.8, 0.0, 512),
           "rubber": ("rubber.tyre", (0.30, 0.30, 0.30), 0.7, 0.8, 0.0, 512),
           "painted": ("metal.steel.brushed", K._hex("3E6E78"), 0.45, 1.6, 0.4, 512),
           "oilskin": ("cloth.oilskin.tarred_seams", K._hex("C9A23A"), 0.6, 1.2, 0.0, 512),
           "glaze": ("ceramic.glaze", (0.46, 0.30, 0.22), 0.6, 1.0, 0.0, 512),
           "streak": ("concrete.rust.streaked.sea", (0.80, 0.78, 0.74), 0.7, 2.4, 0.0, 1024)},
}
NON_STRUCT = {SCR: {"rag", "rag_dark", "rope"}, PORT: {"rope", "oilskin"}}


def add_mats(p: Piece) -> None:
    for role, (lib, tint, keep, tile, met, res) in EXTRA[p.culture].items():
        if role in p.mats and p.mats[role].name == f"{p.culture}.{role}" and getattr(p, "_xmats", False):
            continue
        assert K.lib_ok(lib), lib
        p.add_mat(role, K._spec_from(p.culture, role, K._m(lib, tint, keep, tile, met=met, res=res)))
    p._xmats = True
    p.non_structural |= NON_STRUCT[p.culture]


def src(culture: str, key: str, extra: str = "") -> str:
    return f"{SRC[culture]}: {key})" + (f"; {extra}" if extra else "")


def io(culture: str, trade: str, form=None, ruling=None, inputs=None, outputs=None, station=None, also=(), **extra) -> dict:
    """The trade's io: the kernel's TRADE_IO default for `form` (when given) overridden by the arguments, plus the
    culture's own *_TRADES row for the census trade (keys, note, gap or na), and rows of further trades it also covers."""
    base = K.TRADE_IO[form][1] if form in K.TRADE_IO else {}
    d = {"ruling": ruling or "tools/trades_census.json (44-trade Voth census)", "trade": trade,
         "inputs": list(inputs or base.get("inputs", [])), "outputs": list(outputs or base.get("outputs", [])),
         "station": station or base.get("station", "")}
    row = K.trades_row(culture, trade)
    assert row, (culture, trade)
    d["tradesTable"], d["tradesKeys"] = row["table"], row["keys"]
    for k, f in (("note", "tradesNote"), ("gap", "tradesGap"), ("na", "tradesNa")):
        if row.get(k):
            d[f] = row[k]
    for t2 in also:
        r2 = K.trades_row(culture, t2)
        assert r2, (culture, t2)
        d.setdefault("tradesAlso", []).append({k: v for k, v in (("trade", t2), ("keys", r2["keys"]), ("note", r2["note"]),
                                                                 ("gap", r2.get("gap")), ("na", r2.get("na"))) if v})
    d.update(extra)
    return d


def capture(fn, *a, **kw):
    """Call a kernel trade template and also return the Shells its build_shell calls made (the template's own
    coordinates, for dressing it)."""
    shells = []
    orig = K.build_shell

    def wrap(*aa, **kk):
        s = orig(*aa, **kk)
        shells.append(s)
        return s
    K.build_shell = wrap
    try:
        p = fn(*a, **kw)
    finally:
        K.build_shell = orig
    return p, shells


# ----------------------------------------------------------------------------------------------------------------------
# shared helpers
# ----------------------------------------------------------------------------------------------------------------------
def at_fn(x, y, z, ry):
    R = K.rot_y(ry)

    def at(lx, ly, lz):
        q = R @ np.array([lx, ly, lz])
        return (x + float(q[0]), y + float(q[1]), z + float(q[2]))
    return at


def near_opening(p: Piece, x: float, z: float, pad: float) -> bool:
    for q in p.portals:
        if math.hypot(q["pos"][0] - x, q["pos"][2] - z) < q.get("w", 1.0) / 2 + pad:
            return True
    return False


def lean_to(p: Piece, x0, z0, x1, z1, y_lo, y_hi, high="back", role="roof", post_role="timber", t=0.1, oh=0.3,
            posts=((0, 0), (1, 0), (0, 1), (1, 1)), post_s=0.16):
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
        hh = under(x, z) - 0.02
        p.box(post_role, (x, hh / 2, z), (post_s, hh, post_s))


# -- screamer dressing ---------------------------------------------------------------------------------------------------
def lash(p: Piece, x, z, r, y):
    p.cyl("rope", x, y - 0.06, z, r + 0.018, 0.12, n=8, collide=False)


def lpost(p: Piece, x, z, h, r=0.14, y0=0.0, bands=True, role="timber", n=7):
    """A lashed hardwood post (rope bands near foot and head)."""
    p.cyl(role, x, y0, z, r, h, r_top=r * 0.9, n=n)
    if bands:
        for yy in (y0 + 0.45, y0 + h - 0.35):
            if y0 + 0.2 < yy < y0 + h - 0.1:
                lash(p, x, z, r * 0.95, yy)


def skull(p: Piece, x, y, z, yaw=0.0, s=0.11):
    """A skull resting on y: cranium, face, jaw, dark eye sockets and nose; the face toward yaw (0 = +z)."""
    at = at_fn(x, y, z, yaw)
    R = K.rot_y(yaw)
    p.mb.add_sphere("skull", s, center=at(0.0, s * 0.95, -s * 0.12), n_seg=8, n_rings=5, scale_xyz=(0.82, 0.86, 1.0), rot=R)
    p.box("skull", at(0.0, s * 0.48, s * 0.42), (s * 1.05, s * 0.55, s * 0.55), ry=yaw, chamfer=True, collide=False)
    p.box("skull", at(0.0, s * 0.12, s * 0.38), (s * 0.92, s * 0.22, s * 0.62), ry=yaw, chamfer=True, collide=False)
    for sx in (-1, 1):
        p.mb.add_sphere("soot", s * 0.21, center=at(sx * s * 0.3, s * 0.74, s * 0.7), n_seg=6, n_rings=4,
                        scale_xyz=(1.0, 0.9, 0.5), rot=R)
    p.mb.add_sphere("soot", s * 0.1, center=at(0.0, s * 0.5, s * 0.7), n_seg=5, n_rings=3, scale_xyz=(0.8, 1.2, 0.6), rot=R)


def skull_pole(p: Piece, x, z, h=2.6, y=0.0, yaw=0.0, rags=True):
    """A skull on a pole: a crossbar hung with skull-pod strings and a rag streamer."""
    with p.fitting("skull pole"):
        p.cyl("timber", x, y, z, 0.06, h, r_top=0.045, n=6)
        skull(p, x, y + h - 0.01, z, yaw, s=0.12)
        cx, cz = math.cos(yaw), -math.sin(yaw)
        yb = y + h - 0.42
        p.tube("timber", (x - cx * 0.4, yb, z - cz * 0.4), (x + cx * 0.4, yb, z + cz * 0.4), 0.025, n=5)
        lash(p, x, z, 0.05, yb)
        for sgn in (-1, 1):
            ex, ez = x + sgn * cx * 0.36, z + sgn * cz * 0.36
            p.tube("rope", (ex, yb, ez), (ex, yb - 0.5, ez), 0.008, n=4)
            for k in range(3):
                p.sphere("gourd", (ex, yb - 0.18 - k * 0.15, ez), 0.05, scale=(0.8, 1.2, 0.8), n=6)
        if rags:
            ex, ez = x - cx * 0.3, z - cz * 0.3
            p.quad("rag", [(ex, yb - 0.02, ez), (ex - cx * 0.12, yb - 0.02, ez - cz * 0.12),
                           (ex - cx * 0.18, yb - 0.85, ez - cz * 0.18), (ex - cx * 0.06, yb - 0.8, ez - cz * 0.06)])


def dots(p: Piece, a, b, y, nrm, rows=2, gap=0.3, r=0.055, role="paint", pad=0.5):
    """Painted dots (the Screamer culture mark) in rows along the wall face a->b (points on the outer face, nrm its
    outward normal), skipping openings."""
    ax, az = a
    bx, bz = b
    L = math.hypot(bx - ax, bz - az)
    n = max(1, int(L / gap))
    R = K.rot_y(math.atan2(nrm[0], nrm[1])) @ K.rot_x(PI / 2)
    for j in range(rows):
        for i in range(n):
            f = (i + 0.5 + 0.5 * (j % 2)) / n
            if f >= 1.0:
                continue
            x = ax + (bx - ax) * f + nrm[0] * 0.008
            z = az + (bz - az) * f + nrm[1] * 0.008
            if near_opening(p, x, z, pad):
                continue
            p.mb.add_cylinder(role, r, r, 0.012, n_seg=8, center=(x, y + j * 0.17, z), rot=R)


def hexagon(cx, cz, Rc, rot=0.0):
    """Hex corners (flat side facing +z when rot = 0); edge e (mid angle rot + e*60 deg, 0 = +z) joins corners e-1, e."""
    return [(cx + Rc * math.sin(rot + PI / 6 + k * PI / 3), cz + Rc * math.cos(rot + PI / 6 + k * PI / 3)) for k in range(6)]


def edge_pt(cx, cz, A, e, rot=0.0, along=0.0):
    m = rot + e * PI / 3
    return (cx + A * math.sin(m) + along * math.cos(m), cz + A * math.cos(m) - along * math.sin(m)), m


def hex_hut(p: Piece, cx, cz, A, h, openings=None, rot=0.0, t=None, room="hut", k=0.95, oh=0.6, fixtures=1,
            finial=True, wall_role="wall", probe_edge=3, posts=True, roof_role="roof"):
    """A Screamer hex hut/lodge on wall centre-line apothem A: rubble-rimmed packed-earth plinth, lashed walls with the
    given openings per edge (0 = front, +z), lashed corner posts, a palm-thatch hex pyramid (rise k per metre) with a
    rafter lining and eave fills, a skull finial."""
    st = p.style
    t = st.wall_t if t is None else t
    ph = st.plinth_h
    assert p.y0 in (0.0, ph), f"{p.key}: hex hut on a piece whose y0 is {p.y0}"
    p.y0 = ph
    Ao, Ai = A + t / 2, A - t / 2
    th0 = rot + PI / 6
    Rp = (Ao + 0.28) / C30
    p.lathe("plinth", [(0.0, 0.0), (Rp, 0.0), (Rp, ph - 0.02), (0.0, ph - 0.02)], cx, 0.0, cz, n=6, theta0=th0,
            theta1=th0 + TAU, smooth=False)
    p.lathe("floor", [(Ai / C30 + 0.02, ph - 0.02), (Ai / C30 + 0.02, ph), (0.0, ph)], cx, 0.0, cz, n=6, theta0=th0,
            theta1=th0 + TAU, smooth=False)
    p._collide_box((cx, ph / 2, cz), (2 * Ao, ph, 2 * Ao), K.rot_y(rot))
    Rc = A / C30
    cs = hexagon(cx, cz, Rc, rot)
    for e in range(6):
        p.wall(cs[(e - 1) % 6], cs[e], h, t=t, openings=(openings or {}).get(e, ()), role=wall_role, ext=t * 0.29,
               probe=(e == probe_edge))
    yt = ph + h
    if posts:
        for (x, z) in cs:
            lpost(p, x, z, yt, r=max(0.15, t * 0.85))
    apex = yt + k * Ao
    Re = (Ao + oh) / C30
    ye = yt - k * oh
    # a walker (and the native test's walk-in) is stopped by an eave lower than ~2.4 m at the door: keep it above 2.42 (2.43 passes, 2.38 fails)
    assert ye >= 2.42, f"{p.key}: hex hut eave at {ye:.2f} m is too low for the door's walk-in"
    p.lathe(roof_role, [(Re, ye), (Re, ye + 0.2), (0.0, apex + 0.22)], cx, 0.0, cz, n=6, theta0=th0, theta1=th0 + TAU,
            smooth=False)
    Rin, Ro = Ai / C30, Ao / C30
    # rafter lining under the thatch inside the walls; outside them the eave's underside is thatch (the roof role: a
    # thatch family stays out of the walk boxes, so a low eave does not stop a walker at the door)
    def yl(r):
        return apex - 0.03 - (apex - ye - 0.04) * r / Re
    p.lathe("timber", [(0.0, yl(0.0)), (Rin, yl(Rin))], cx, 0.0, cz, n=6, theta0=th0, theta1=th0 + TAU, smooth=False)
    p.lathe(roof_role, [(Rin, yl(Rin) - 0.005), (Re - 0.01, yl(Re - 0.01))], cx, 0.0, cz, n=6, theta0=th0,
            theta1=th0 + TAU, smooth=False)
    ytop = yt + k * t - 0.045
    for e in range(6):
        a_, b_ = th0 + (e - 1) * PI / 3, th0 + e * PI / 3
        oa = (cx + Ro * math.sin(a_), cz + Ro * math.cos(a_))
        ob = (cx + Ro * math.sin(b_), cz + Ro * math.cos(b_))
        ia = (cx + Rin * math.sin(a_), cz + Rin * math.cos(a_))
        ib = (cx + Rin * math.sin(b_), cz + Rin * math.cos(b_))
        verts = [(oa[0], yt, oa[1]), (ob[0], yt, ob[1]), (ib[0], yt, ib[1]), (ia[0], yt, ia[1]), (ib[0], ytop, ib[1]),
                 (ia[0], ytop, ia[1])]
        p.solid(wall_role, verts, [(0, 1, 2, 3), (3, 2, 4, 5), (0, 1, 4, 5), (0, 3, 5), (1, 2, 4)])
    p._collide_box((cx, (yt + apex) / 2, cz), (Ao * 1.4, apex - yt, Ao * 1.4), None)
    if finial:
        p.tube("timber", (cx, apex + 0.1, cz), (cx, apex + 0.95, cz), 0.05, n=6)
        skull(p, cx, apex + 0.93, cz, yaw=rot, s=0.13)
    q = Ai * 0.72
    p.room(room, cx - q, cz - q, cx + q, cz + q, ph, yt + 0.3, fixtures=fixtures)
    return {"cx": cx, "cz": cz, "A": A, "Ai": Ai, "Ao": Ao, "yt": yt, "apex": apex, "corners": cs, "rot": rot, "t": t}


def hex_dots(p: Piece, hut, edges=range(6), y=None, rows=2):
    y = hut["yt"] - 0.55 if y is None else y
    Ro = hut["Ao"] / C30
    th0 = hut["rot"] + PI / 6
    for e in edges:
        a_, b_ = th0 + (e - 1) * PI / 3, th0 + e * PI / 3
        m = hut["rot"] + e * PI / 3
        oa = (hut["cx"] + Ro * math.sin(a_), hut["cz"] + Ro * math.cos(a_))
        ob = (hut["cx"] + Ro * math.sin(b_), hut["cz"] + Ro * math.cos(b_))
        sh = 0.22
        oa2 = (oa[0] + (ob[0] - oa[0]) * sh, oa[1] + (ob[1] - oa[1]) * sh)
        ob2 = (ob[0] + (oa[0] - ob[0]) * sh, ob[1] + (oa[1] - ob[1]) * sh)
        dots(p, oa2, ob2, y, (math.sin(m), math.cos(m)), rows=rows, gap=0.26)


def skull_rack(p: Piece, x, z, ry, w=1.6, levels=3, y=None, s=0.1, h=1.9):
    """A rack of skulls: two posts, `levels` boards, skulls facing local +z."""
    y = p.y0 if y is None else y
    at = at_fn(x, y, z, ry)
    with p.fitting("skull rack"):
        for sx in (-1, 1):
            p.box("timber", at(sx * (w / 2 - 0.04), h / 2, 0.0), (0.08, h, 0.08), ry=ry, collide=False)
        n = max(2, int((w - 0.2) / (2.7 * s)))
        for j in range(levels):
            yy = 0.42 + j * (h - 0.6) / max(1, levels - 1)
            p.box("plank", at(0, yy, 0), (w, 0.04, 0.3), ry=ry, collide=False)
            for i in range(n):
                lx = -w / 2 + 0.12 + (w - 0.24) * (i + 0.5) / n
                q = at(lx, yy + 0.02, 0.02)
                skull(p, q[0], q[1], q[2], yaw=ry + 0.18 * (((i * 7 + j * 3) % 3) - 1), s=s)
        p._collide_box(at(0, h / 2, 0), (w, h, 0.32), K.rot_y(ry))


def skull_cairn(p: Piece, x, z, y=0.0, rows=(4, 3, 2, 1), s=0.11):
    with p.fitting("skull cairn"):
        for j, n in enumerate(rows):
            r = 0.16 * n + 0.02
            for i in range(n * 2 if n > 1 else 1):
                a = TAU * i / max(1, n * 2) + j * 0.4
                rr = r * (0.7 if n > 1 else 0.0)
                skull(p, x + rr * math.sin(a), y + j * s * 1.5, z + rr * math.cos(a), yaw=a, s=s)
        p._collide_box((x, y + len(rows) * s * 0.8, z), (0.16 * rows[0] * 2, len(rows) * s * 1.6, 0.16 * rows[0] * 2), None)


def millipede(p: Piece, pts, r=0.28, legs=True):
    """A ranch millipede: chitin body segments along `pts` (a polyline), paired legs, a head with antennae at pts[0]."""
    P = [np.array(q, float) for q in pts]
    segs = []
    for a, b in zip(P[:-1], P[1:]):
        L = float(np.linalg.norm(b - a))
        n = max(1, int(L / (r * 1.25)))
        for i in range(n):
            segs.append((a + (b - a) * (i + 0.5) / n, (b - a) / L))
    for i, (c, dv) in enumerate(segs):
        yaw = math.atan2(dv[0], dv[2])
        pitch = math.asin(max(-1.0, min(1.0, dv[1])))
        R = K.rot_y(yaw) @ K.rot_x(-pitch)
        rr = r * (0.75 if i == 0 else 1.0)
        p.mb.add_sphere("chitin", rr, center=tuple(c), n_seg=8, n_rings=5, scale_xyz=(1.0, 0.7, 0.62), rot=R)
        if legs and i > 0:
            side = R @ np.array([1.0, 0.0, 0.0])
            for sgn in (-1, 1):
                e0 = c + side * sgn * rr * 0.8
                e1 = c + side * sgn * rr * 1.7 + np.array([0.0, -rr * 0.9, 0.0])
                if e1[1] < 0.03:
                    e1[1] = 0.03
                p.tube("chitin", tuple(e0), tuple(e1), 0.025, n=4)
    c0, d0 = segs[0]
    side = np.cross(d0, [0.0, 1.0, 0.0])
    for sgn in (-1, 1):
        p.tube("chitin", tuple(c0 + d0 * r * 0.5), tuple(c0 + d0 * r * 1.6 + side * sgn * r * 0.7 + np.array([0, r * 0.6, 0])),
               0.015, n=4)


def scr_dress(p: Piece, s: K.Shell, axis="x", skulls=True, dot_faces=("front",), scrap_faces=("left", "right", "back"),
              pitch=None, post_gap=2.2, roof_t=0.16):
    """Dress a rectangular Screamer shell: lashed posts along the faces and at the corners, salvaged sheet patches on the
    lower walls, painted dot rows, an oversailing ridge pole and skulls on the gable apexes."""
    st = p.style
    top = s.top
    pitch = math.radians(st.pitch_deg if pitch is None else pitch)
    faces = {"front": ((s.ox0, s.oz1), (s.ox1, s.oz1), (0.0, 1.0)), "back": ((s.ox1, s.oz0), (s.ox0, s.oz0), (0.0, -1.0)),
             "left": ((s.ox0, s.oz0), (s.ox0, s.oz1), (-1.0, 0.0)), "right": ((s.ox1, s.oz1), (s.ox1, s.oz0), (1.0, 0.0))}
    for (x, z) in ((s.ox0, s.oz0), (s.ox1, s.oz0), (s.ox0, s.oz1), (s.ox1, s.oz1)):
        lpost(p, x, z, top - 0.18, r=0.17)
    for name, (a, b, nv) in faces.items():
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        n = max(2, int(round(L / post_gap)))
        for i in range(1, n):
            f = i / n
            fx, fz = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
            if near_opening(p, fx, fz, 0.42):
                continue
            lpost(p, fx + nv[0] * 0.11, fz + nv[1] * 0.11, top - 0.24, r=0.12)
        if name in scrap_faces:
            yaw = K._yaw_of((b[0] - a[0]) / L, (b[1] - a[1]) / L)
            m = max(1, int(L / 1.9))
            for i in range(m):
                f = (i + 0.5) / m
                fx, fz = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
                if near_opening(p, fx, fz, 1.05) or (i * 5 + len(name)) % 3 == 0:
                    continue
                hh = 0.9 + 0.25 * ((i * 3) % 2)
                p.box("scrap", (fx + nv[0] * 0.016, p.y0 + 0.25 + hh / 2, fz + nv[1] * 0.016), (1.25, hh, 0.02),
                      rot=K.rot_y(yaw) @ K.rot_z(0.04 * ((i % 3) - 1)), collide=False)
        if name in dot_faces:
            dots(p, (a[0] + nv[0] * 0.0, a[1] + nv[1] * 0.0), b, top - 0.5, nv, rows=2)
    if axis == "x":
        half = (s.oz1 - s.oz0) / 2
        yr = top + half * math.tan(pitch)
        cz = (s.oz0 + s.oz1) / 2
        oh = st.overhang
        yp = yr + roof_t / math.cos(pitch) + 0.11
        p.tube("timber", (s.ox0 - oh - 0.5, yp, cz), (s.ox1 + oh + 0.5, yp, cz), 0.1, n=7)
        if skulls:
            for sgn, xx in ((-1, s.ox0), (1, s.ox1)):
                p.box("timber", (xx + sgn * 0.09, yr - 0.62, cz), (0.18, 0.06, 0.3), collide=False)
                skull(p, xx + sgn * 0.12, yr - 0.59, cz, yaw=sgn * PI / 2, s=0.12)
    else:
        half = (s.ox1 - s.ox0) / 2
        yr = top + half * math.tan(pitch)
        cx = (s.ox0 + s.ox1) / 2
        oh = st.overhang
        yp = yr + roof_t / math.cos(pitch) + 0.11
        p.tube("timber", (cx, yp, s.oz0 - oh - 0.5), (cx, yp, s.oz1 + oh + 0.5), 0.1, n=7)
        if skulls:
            for sgn, zz in ((-1, s.oz0), (1, s.oz1)):
                p.box("timber", (cx, yr - 0.62, zz + sgn * 0.09), (0.3, 0.06, 0.18), collide=False)
                skull(p, cx, yr - 0.59, zz + sgn * 0.12, yaw=0.0 if sgn > 0 else PI, s=0.12)
    return yr


def gourd(p: Piece, x, z, y=0.0, h=0.5, role="gourd"):
    r = h * 0.36
    p.lathe(role, [(0.0, 0.0), (r * 0.6, 0.01), (r, h * 0.3), (r * 0.62, h * 0.62), (r * 0.42, h * 0.75), (r * 0.5, h * 0.9),
                   (r * 0.2, h), (0.0, h)], x, y, z, n=10)


def basket(p: Piece, x, z, y=0.0, r=0.32, h=0.4, fill="gourd"):
    with p.fitting("basket"):
        p.lathe("wicker", [(r * 0.75, 0.0), (r, h), (r - 0.03, h), (r * 0.72, 0.04), (0.0, 0.04)], x, y, z, n=12)
        for i in range(4):
            a = TAU * i / 4
            p.sphere(fill, (x + r * 0.4 * math.sin(a), y + h * 0.85, z + r * 0.4 * math.cos(a)), r * 0.32, n=6)
        p._collide_box((x, y + h / 2, z), (2 * r, h, 2 * r), None)


# -- port dressing -------------------------------------------------------------------------------------------------------
def port_dress(p: Piece, s: K.Shell, streak_faces=("front", "back", "left", "right"), pipes=((1, 1),), vents=2, tank=None):
    """Dress an Ancient-port concrete shell: rust streaks under the parapet scuppers, downpipes at corners, roof vent
    cowls and (optionally) a roof water tank on legs at `tank` (x, z)."""
    top = s.top
    st = p.style
    faces = {"front": ((s.ox0, s.oz1), (s.ox1, s.oz1), (0.0, 1.0)), "back": ((s.ox1, s.oz0), (s.ox0, s.oz0), (0.0, -1.0)),
             "left": ((s.ox0, s.oz0), (s.ox0, s.oz1), (-1.0, 0.0)), "right": ((s.ox1, s.oz1), (s.ox1, s.oz0), (1.0, 0.0))}
    for name in streak_faces:
        a, b, nv = faces[name]
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        yaw = K._yaw_of((b[0] - a[0]) / L, (b[1] - a[1]) / L)
        m = max(1, int(L / 2.6))
        for i in range(m):
            f = (i + 0.37) / m
            fx, fz = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
            if near_opening(p, fx, fz, 0.6):
                continue
            hh = 1.2 + 0.5 * ((i * 7) % 3) / 2
            p.box("streak", (fx + nv[0] * 0.008, top - hh / 2 - 0.02, fz + nv[1] * 0.008), (0.5, hh, 0.012), ry=yaw, collide=False)
            p.box("metal", (fx + nv[0] * 0.12, top + 0.08, fz + nv[1] * 0.12), (0.12, 0.08, 0.24), ry=yaw, collide=False)
    for (sx, sz) in pipes:
        x = s.ox1 + 0.1 if sx > 0 else s.ox0 - 0.1
        z = s.oz1 - 0.35 if sz > 0 else s.oz0 + 0.35
        p.tube("metal", (x, 0.05, z), (x, top + 0.1, z), 0.06, n=8)
        p.box("metal", (x, top + 0.1, z), (0.26, 0.22, 0.3), collide=False)
        p.box("metal", ((x + (s.ox1 if sx > 0 else s.ox0)) / 2, top + 0.15, z), (0.2, 0.06, 0.1), collide=False)
    yr = top + 0.25
    for i in range(vents):
        x = s.ox0 + (s.ox1 - s.ox0) * (i + 1) / (vents + 1)
        z = (s.oz0 + s.oz1) / 2 + 0.8
        p.cyl("metal", x, yr, z, 0.18, 0.9, n=10)
        p.lathe("metal", [(0.0, 0.0), (0.32, 0.0), (0.2, 0.22), (0.0, 0.26)], x, yr + 0.95, z, n=10)
        for k in range(3):
            a = TAU * k / 3
            p.tube("metal", (x + 0.15 * math.sin(a), yr + 0.88, z + 0.15 * math.cos(a)),
                   (x + 0.24 * math.sin(a), yr + 0.97, z + 0.24 * math.cos(a)), 0.015, n=4)
    if tank:
        tx, tz = tank
        for (dx, dz) in ((-0.6, -0.6), (0.6, -0.6), (-0.6, 0.6), (0.6, 0.6)):
            p.box("metal", (tx + dx, yr + 0.6, tz + dz), (0.1, 1.2, 0.1))
        p.box("metal", (tx, yr + 1.2, tz), (1.5, 0.1, 1.5), collide=False)
        p.cyl("rust", tx, yr + 1.25, tz, 0.8, 1.3, n=16)
        p.cyl("metal", tx, yr + 2.55, tz, 0.82, 0.05, n=16, collide=False)
    _ = st


def bollard(p: Piece, x, z, y=0.0):
    p.lathe("metal", [(0.0, 0.0), (0.2, 0.0), (0.16, 0.08), (0.14, 0.45), (0.2, 0.55), (0.18, 0.62), (0.0, 0.62)], x, y, z, n=12)
    p._collide_box((x, y + 0.31, z), (0.4, 0.62, 0.4), None)


def rope_coil(p: Piece, x, z, y=0.0, r=0.35, n=4):
    for k in range(n):
        p.mb.add_torus("rope", r - 0.015 * k, 0.04, n_maj=16, n_min=6, axis="y", offset=(x, y + 0.04 + k * 0.075, z))
    p._collide_box((x, y + n * 0.04, z), (2 * r, n * 0.08, 2 * r), None)


def anchor(p: Piece, x, z, y=0.0, ry=0.0, s=1.0):
    """A stocked anchor leaning upright (shank, ring, curved arms with flukes, stock)."""
    at = at_fn(x, y, z, ry)
    with p.fitting("anchor"):
        p.tube("metal", at(0.0, 0.12 * s, 0.0), at(0.0, 1.7 * s, -0.12 * s), 0.05 * s, n=8)
        p.mb.add_torus("metal", 0.11 * s, 0.025 * s, n_maj=12, n_min=5, axis="x", offset=at(0.0, 1.84 * s, -0.13 * s))
        arm = [at(-0.62 * s, 0.5 * s, 0.0), at(-0.42 * s, 0.22 * s, 0.0), at(0.0, 0.12 * s, 0.0), at(0.42 * s, 0.22 * s, 0.0),
               at(0.62 * s, 0.5 * s, 0.0)]
        p.mb.add_polyline_tube("metal", arm, 0.045 * s, n_seg=8)
        for sx in (-1, 1):
            p.box("metal", at(sx * 0.58 * s, 0.5 * s, 0.0), (0.22 * s, 0.26 * s, 0.03 * s), ry=ry + sx * 0.7, collide=False)
        p.tube("timber", at(0.0, 1.5 * s, -0.55 * s), at(0.0, 1.5 * s, 0.35 * s), 0.05 * s, n=6)
        p._collide_box(at(0.0, 0.9 * s, 0.0), (1.3 * s, 1.8 * s, 0.4 * s), K.rot_y(ry))


def stove(p: Piece, x, z, ry=0.0, y=None, flue_top=None, w=1.0):
    """A cast-iron range: firebox body on legs, hob, oven and fire doors, a flue pipe up to flue_top (a y)."""
    y = p.y0 if y is None else y
    at = at_fn(x, y, z, ry)
    with p.fitting("stove"):
        p.box("metal", at(0.0, 0.5, 0.0), (w, 0.7, 0.68), ry=ry)
        p.box("metal", at(0.0, 0.875, 0.0), (w + 0.08, 0.05, 0.76), ry=ry, collide=False)
        for sx in (-1, 1):
            for sz in (-1, 1):
                p.box("metal", at(sx * (w / 2 - 0.06), 0.075, sz * 0.27), (0.06, 0.15, 0.06), ry=ry, collide=False)
        p.box("bronze", at(-w * 0.22, 0.5, 0.345), (w * 0.38, 0.4, 0.02), ry=ry, collide=False)
        p.box("rust", at(w * 0.24, 0.42, 0.345), (w * 0.3, 0.26, 0.02), ry=ry, collide=False)
        for i in range(2):
            q = at(-w * 0.25 + i * w * 0.5, 0.9, 0.05)
            p.cyl("metal", q[0], q[1], q[2], 0.13, 0.14, n=10, collide=False)
        p.fixture(at(0.0, 0.7, 0.9), kind="hearth", floor_y=y, ceil_y=y + 3.0, rng=5.5, amp=0.8)
    if flue_top:
        q = at(w * 0.3, 0.9, -0.2)
        p.tube("metal", q, (q[0], flue_top, q[2]), 0.075, n=8)
        p.lathe("metal", [(0.0, 0.0), (0.2, 0.0), (0.14, 0.16), (0.0, 0.2)], q[0], flue_top + 0.08, q[2], n=8)


# ======================================================================================================================
# SCREAMERS
# ======================================================================================================================
def scr_piece(key, name, venue, extra, types=None, family=None, wealth=0.3) -> Piece:
    p = Piece(key, style(SCR), venue, src(SCR, key, extra), name=name, family=family or venue, types=types or [venue],
              wealth=wealth)
    add_mats(p)
    return p


def scr_hypertree_rite_altar() -> Piece:
    p = scr_piece("scr_hypertree_rite_altar", "Hypertree rite altar", "temple",
                  "LORE.md s6.7 (the captives are fed to a hypertree that warps them into more Screamers); "
                  "SCREAM_TRADES temple priests and servants gap", types=["temple", "rite_altar"], family="rite_altar")
    p.io = io(SCR, "temple priests and servants", ruling="LORE.md s6.7 (captives fed to a hypertree)",
              inputs=["captives", "bloodwood_red", "skull_pods", "firewood"], outputs=["rites", "new_screamers"],
              station="rite_altar")
    # -- the keepers' hut (the main door leads into it): rite gear, masks, gourds of bloodwood red --
    hut = hex_hut(p, 6.4, 4.8, 2.3, 2.95, openings={0: [Opening(0.0, kind="door")], 2: [Opening(0.0, kind="window")]},
                  room="keepers_hut")
    p.chest(6.4, 3.05)
    (x, z), m = edge_pt(6.4, 4.8, hut["Ai"] - 0.22, 4)
    p.shelves(x, z, 1.5, 0.36, 1.7, ry=m + PI, goods="jars", n=4)
    (x, z), m = edge_pt(6.4, 4.8, hut["Ai"] - 0.14, 5)
    p.rack(x, z, 1.3, 1.7, ry=m + PI / 2, hangs="rag_dark", n=2)
    p.rug(7.3, 4.4, 1.2, 1.8, ry=0.2)
    hex_dots(p, hut, edges=(0, 1, 5))
    # -- the rite platform: two tiers of Ancient rubble, a tread along the front --
    x0, x1 = -6.5, 3.6
    p.box("plinth", ((x0 + x1) / 2, 0.18, -2.5), (x1 - x0, 0.36, 10.0))
    p.box("plinth", ((x0 + x1) / 2, 0.09, 2.68), (x1 - x0, 0.18, 0.36))
    p.box("plinth", (-1.45, 0.54, -4.6), (8.4, 0.36, 5.8))
    p.box("floor", (-1.45, 0.725, -4.6), (8.36, 0.01, 5.76), collide=False)
    p.box("plinth", (-1.45, 0.45, -1.55), (8.4, 0.18, 0.3))
    yt = 0.72
    # -- the hypertree: a flared bole, buttress roots, the maw, pollarded limbs hung with skull strings --
    tx, tz = -1.45, -5.0
    prof = [(0.0, 0.0), (2.75, 0.0), (2.75, 0.74), (2.25, 1.2), (1.85, 2.4), (1.55, 4.5), (1.4, 7.0), (1.32, 9.0),
            (1.0, 10.3), (0.0, 10.55)]
    p.lathe("bark", prof, tx, 0.0, tz, n=20)
    p._collide_box((tx, 5.0, tz), (3.4, 10.0, 3.4), None)
    for k in range(7):
        a = PI * (0.62 + 0.76 * k / 6) + PI          # around the back and sides (the front is the maw)
        sa, ca = math.sin(a), math.cos(a)
        pts = [(tx + 1.5 * sa, 3.2, tz + 1.5 * ca), (tx + 2.4 * sa, 2.1, tz + 2.4 * ca), (tx + 3.2 * sa, 1.2, tz + 3.2 * ca),
               (tx + 4.0 * sa, yt + 0.15, tz + 4.0 * ca)]
        if tz + 4.0 * ca < -7.5:
            pts[-1] = (tx + 3.7 * sa, yt + 0.12, -7.3)
        p.mb.add_polyline_taper("bark", pts, 0.55, 0.16, n_seg=8)
    # the two arching roots that frame the altar
    for sgn in (-1, 1):
        pts = [(tx + sgn * 1.2, 4.6, tz + 1.0), (tx + sgn * 2.3, 4.8, tz + 2.4), (tx + sgn * 2.9, 3.6, tz + 3.4),
               (tx + sgn * 3.2, 1.8, tz + 3.9), (tx + sgn * 3.3, yt + 0.1, tz + 4.1)]
        p.mb.add_polyline_taper("bark", pts, 0.5, 0.22, n_seg=8)
        p._collide_box((tx + sgn * 3.25, 1.4, tz + 4.0), (0.6, 2.6, 0.6), None)
    # the maw: a dark cleft in the bole, its torn lips
    p.mb.add_sphere("soot", 1.0, center=(tx, 2.25, tz + 1.73), n_seg=12, n_rings=8, scale_xyz=(0.62, 1.25, 0.16))
    for sgn in (-1, 1):
        p.mb.add_polyline_taper("bark", [(tx + sgn * 0.62, 1.05, tz + 1.95), (tx + sgn * 0.75, 2.2, tz + 1.86),
                                         (tx + sgn * 0.5, 3.4, tz + 1.62)], 0.16, 0.06, n_seg=6)
    # pollarded limbs with skull strings and rags
    for k in range(5):
        a = TAU * k / 5 + 0.4
        sa, ca = math.sin(a), math.cos(a)
        y_a = 8.4 + 0.4 * (k % 2)
        tip = (tx + 3.6 * sa, y_a + 1.9, tz + 3.6 * ca)
        p.mb.add_polyline_taper("bark", [(tx + 0.9 * sa, y_a, tz + 0.9 * ca), (tx + 2.2 * sa, y_a + 0.9, tz + 2.2 * ca), tip],
                                0.42, 0.2, n_seg=8)
        p.cyl("bark", tip[0], tip[1] - 0.05, tip[2], 0.21, 0.12, n=8, collide=False)
        mx, my, mz = tx + 2.6 * sa, y_a + 1.15, tz + 2.6 * ca
        L = 1.4 + 0.5 * (k % 3)
        p.tube("rope", (mx, my, mz), (mx, my - L, mz), 0.01, n=4)
        for j in range(3):
            skull(p, mx, my - L + j * 0.42 - 0.1, mz, yaw=a + PI, s=0.09)
        if k % 2 == 0:
            p.quad("rag", [(mx + 0.05, my - 0.1, mz), (mx + 0.25, my - 0.1, mz), (mx + 0.3, my - 1.4, mz), (mx + 0.12, my - 1.3, mz)])
    # -- the altar stone, the binding posts, fire bowls, skull poles --
    with p.fitting("altar stone"):
        p.box("plinth", (tx, yt + 0.45, -1.95), (2.2, 0.9, 1.0))
        p.box("paint", (tx, yt + 0.905, -1.95), (1.4, 0.01, 0.6), collide=False)
    dots(p, (tx - 1.0, -1.44), (tx + 1.0, -1.44), yt + 0.35, (0.0, 1.0), rows=2, gap=0.24)
    for sgn in (-1, 1):
        lpost(p, tx + sgn * 1.75, -2.0, 2.3, r=0.13, y0=yt)
        for yy in (yt + 0.9, yt + 1.6):
            lash(p, tx + sgn * 1.75, -2.0, 0.16, yy)
    for (fx, fz) in ((-5.3, -2.4), (2.4, -2.4)):
        with p.fitting("fire bowl"):
            for k in range(3):
                a = TAU * k / 3
                p.tube("metal", (fx + 0.32 * math.sin(a), yt, fz + 0.32 * math.cos(a)), (fx + 0.22 * math.sin(a), yt + 0.65, fz + 0.22 * math.cos(a)), 0.03, n=4)
            p.lathe("scrap", [(0.0, 0.0), (0.25, 0.02), (0.5, 0.28), (0.46, 0.3), (0.22, 0.06), (0.0, 0.06)], fx, yt + 0.6, fz, n=12)
            p.cyl("soot", fx, yt + 0.7, fz, 0.4, 0.06, n=10, collide=False)
            p._collide_box((fx, yt + 0.45, fz), (1.0, 0.9, 1.0), None)
            p.fixture((fx, yt + 1.2, fz), kind="hearth", floor_y=yt, ceil_y=yt + 4.0, rng=7.0, amp=1.0, interior=False)
    for (sx, sz, yy) in ((-6.0, 2.0, 0.36), (-3.4, 2.1, 0.36), (0.6, 2.1, 0.36), (3.1, 2.0, 0.36), (-6.0, -6.5, 0.36),
                         (3.1, -6.5, 0.36)):
        skull_pole(p, sx, sz, 2.6, y=yy, yaw=0.0 if sz > 0 else PI)
    p.room("rite_ground", x0, -7.5, x1, 2.5, 0.36, 6.0, enclosed=False, fixtures=1)
    return p


def scr_skull_shrine() -> Piece:
    p = scr_piece("scr_skull_shrine", "Skull shrine", "shrine",
                  "LORE.md s6.7 (sign: the skull; painted dots); SCREAM_TRADES shrine keepers gap",
                  types=["shrine"], family="skull_shrine")
    p.io = io(SCR, "shrine keepers", ruling="LORE.md s6.7 (the skull and the painted dots)",
              inputs=["skulls", "bloodwood_red", "skull_pods"], outputs=["offerings", "rites"], station="skull_rack")
    hut = hex_hut(p, 0.0, -0.6, 2.6, 2.9, openings={0: [Opening(0.0, kind="door")]}, room="shrine", k=1.1)
    for e in (2, 3, 4):
        (x, z), m = edge_pt(0.0, -0.6, hut["Ai"] - 0.2, e)
        skull_rack(p, x, z, m + PI, w=1.7, levels=3)
    for e in (1, 5):
        (x, z), m = edge_pt(0.0, -0.6, hut["Ai"] - 0.2, e)
        skull_rack(p, x, z, m + PI, w=1.2, levels=2, h=1.4)
    with p.fitting("offering stone"):
        p.box("plinth", (0.0, p.y0 + 0.3, -1.05), (1.1, 0.6, 0.7))
        p.lathe("earth", [(0.0, 0.0), (0.22, 0.0), (0.3, 0.12), (0.27, 0.14), (0.0, 0.08)], 0.0, p.y0 + 0.6, -1.05, n=12)
        p.cyl("paint", 0.0, p.y0 + 0.68, -1.05, 0.24, 0.01, n=12, collide=False)
        skull(p, -0.35, p.y0 + 0.6, -1.1, yaw=0.3, s=0.1)
        skull(p, 0.36, p.y0 + 0.6, -1.0, yaw=-0.25, s=0.1)
    dots(p, (-0.55, -0.69), (0.55, -0.69), p.y0 + 0.2, (0.0, 1.0), rows=2, gap=0.2, r=0.045)
    hex_dots(p, hut, rows=3, y=1.35)
    # forecourt: a beaten-earth apron, the totem, skull poles flanking the path, a skull cairn
    p.box("floor", (0.0, 0.03, 3.2), (6.0, 0.06, 2.6))
    with p.fitting("totem"):
        p.cyl("totem", -2.3, 0.06, 3.4, 0.24, 3.4, r_top=0.2, n=10)
        for k in range(3):
            yy = 0.9 + k * 0.95
            for sx in (-1, 1):
                p.mb.add_sphere("bone", 0.09, center=(-2.3 + sx * 0.09, yy, 3.4 + 0.21), n_seg=6, n_rings=4, scale_xyz=(1.4, 0.7, 0.5))
                p.mb.add_sphere("soot", 0.04, center=(-2.3 + sx * 0.09, yy, 3.4 + 0.25), n_seg=5, n_rings=3)
            p.cyl("paint", -2.3, yy - 0.3, 3.4, 0.25, 0.06, n=10, collide=False)
        skull(p, -2.3, 3.46, 3.4, s=0.14)
    skull_pole(p, -1.1, 3.9, 2.4, y=0.06)
    skull_pole(p, 1.1, 3.9, 2.4, y=0.06)
    skull_cairn(p, 2.4, 3.2, y=0.06)
    p.room("forecourt", -3.0, 1.9, 3.0, 4.5, 0.06, 3.0, enclosed=False, fixtures=0)
    return p


def scr_talk_good_lodge() -> Piece:
    p = scr_piece("scr_talk_good_lodge", "Talk Good lodge (the elders' lodge)", "school",
                  "LORE.md s6.7 ('it's doing them a favor to bring them back to the village so the elders can make them "
                  "Talk Good'); SCREAM_TRADES teachers and scholars gap", types=["school", "elders_lodge"], family="elders_lodge")
    p.io = io(SCR, "teachers and scholars", ruling="LORE.md s6.7 (captives taught to Talk Good)",
              inputs=["captives", "food", "firewood"], outputs=["talk_good", "new_screamers"], station="elders_dais")
    s = K.build_shell(p, 14.0, 8.0, roof="gable", roof_axis="x", windows=False, room_name="lodge_hall", fixtures=3,
                      front=[Opening(0.0, kind="door", w=1.6, pair=True), Opening(-4.5, kind="window"), Opening(4.5, kind="window")],
                      back=[Opening(-5.0, kind="door")],
                      left=[Opening(0.0, kind="window")], right=[Opening(0.0, kind="window")])
    y = p.y0
    # the elders' dais at the back: a bench of elders, carved backboards crowned with skulls
    p.dais(0.0, s.z0 + 0.8, 7.0, 1.4, 0.4, steps=True, role="plank", step_role="plank")
    p.bench(0.0, s.z0 + 0.5, 5.6, 0.45, 0.45, y=y + 0.4, back=True)
    for x in (-2.2, 0.0, 2.2):
        with p.fitting("elder's backboard"):
            p.box("totem", (x, y + 0.4 + 1.0, s.z0 + 0.08), (0.7, 2.0, 0.1))
            skull(p, x, y + 2.42, s.z0 + 0.1, s=0.12)
    dots(p, (s.x0 + 0.4, s.z0 + 0.008), (s.x1 - 0.4, s.z0 + 0.008), y + 2.7, (0.0, 1.0), rows=2, gap=0.3)
    # the fire between the elders and the captives
    p.hearth(0.0, -0.4, 1.4, 1.0, hood=False)
    # the captives' rows either side of the aisle, each row with a tether post at the aisle
    for z in (0.7, 1.9):
        for sx in (-1, 1):
            p.bench(sx * 3.7, z, 4.2, 0.42, 0.42)
            with p.fitting("tether post"):
                p.cyl("timber", sx * 1.35, y, z, 0.07, 1.0, n=6)
                lash(p, sx * 1.35, z, 0.07, y + 0.6)
                p.tube("rope", (sx * 1.35, y + 0.6, z), (sx * 1.65, y + 0.48, z), 0.012, n=4)
    # mask rack (carved eye masks) on the left wall, a gourd shelf on the right
    p.rack(s.x0 + 0.3, -2.2, 2.0, 1.9, ry=PI / 2)
    with p.fitting("masks"):
        for i in range(4):
            zz = -2.95 + i * 0.5
            yy = y + 1.35 + 0.3 * (i % 2)
            p.mb.add_sphere("bone", 0.16, center=(s.x0 + 0.38, yy, zz), n_seg=8, n_rings=5, scale_xyz=(0.25, 1.3, 0.9))
            for sz in (-1, 1):
                p.mb.add_sphere("soot", 0.035, center=(s.x0 + 0.42, yy + 0.06, zz + sz * 0.06), n_seg=5, n_rings=3, scale_xyz=(0.5, 1.6, 1.0))
            p.cyl("paint", s.x0 + 0.42, yy - 0.15, zz, 0.025, 0.01, n=6, collide=False)
    p.shelves(s.x1 - 0.25, -2.0, 1.8, 0.36, 1.7, ry=-PI / 2, goods="jars", n=4)
    for x in (-5.6, 5.6):
        gourd(p, x, s.z1 - 0.4, y, 0.6)
    scr_dress(p, s, axis="x")
    # totems flanking the door
    for sx in (-1, 1):
        with p.fitting("door totem"):
            p.cyl("totem", sx * 1.7, 0.0, s.oz1 + 0.55, 0.2, 2.9, r_top=0.17, n=10)
            skull(p, sx * 1.7, 2.9, s.oz1 + 0.55, s=0.13)
            p.cyl("paint", sx * 1.7, 2.2, s.oz1 + 0.55, 0.21, 0.08, n=10, collide=False)
    return p


def scr_warriors_lodge() -> Piece:
    p = scr_piece("scr_warriors_lodge", "Warriors' lodge", "barracks",
                  "SCREAM_TRADES soldiers gap ('a warriors' lodge or armoury'); the village's hexagonal warehouses "
                  "(71-village.js)", types=["barracks", "armoury"], family="warriors_lodge", wealth=0.35)
    p.io = io(SCR, "soldiers", form="barracks", inputs=["food", "scrap_blades", "spears", "hides"],
              outputs=["raids", "captives", "watch"], station="spear_rack")
    A = 5.0
    hut = hex_hut(p, 0.0, 0.0, A, 3.0, t=0.22, k=0.85, room="lodge", fixtures=3,
                  openings={0: [Opening(0.0, kind="door", w=2.0, pair=True)], 3: [Opening(0.0, kind="door")],
                            1: [Opening(0.0, kind="window")], 2: [Opening(0.0, kind="window")],
                            4: [Opening(0.0, kind="window")], 5: [Opening(0.0, kind="window")]}, probe_edge=2)
    y = p.y0
    yt, Ao = hut["yt"], hut["Ao"]
    # inner ring of roof posts
    for k in range(6):
        a = PI / 6 + k * PI / 3
        r = 2.6
        hh = yt + 0.85 * (Ao - r * C30) - 0.06
        lpost(p, r * math.sin(a), r * math.cos(a), hh, r=0.16)
    # sleeping platforms along the back-side walls, mats and chests
    for e in (2, 4):
        (x, z), m = edge_pt(0.0, 0.0, hut["Ai"] - 0.85, e)
        with p.fitting("sleeping platform"):
            p.box("plank", (x, y + 0.225, z), (4.0, 0.45, 1.6), ry=m)
            for j in (-1, 0, 1):
                q = (x + j * 1.3 * math.cos(m), z - j * 1.3 * math.sin(m))
                p.box("felt", (q[0], y + 0.5, q[1]), (1.1, 0.08, 1.4), ry=m, chamfer=True, collide=False)
    for e in (1, 5):
        (x, z), m = edge_pt(0.0, 0.0, hut["Ai"] - 0.3, e, along=1.1)
        with p.fitting("spear rack"):
            at = at_fn(x, y, z, m + PI)
            for sx in (-1, 1):
                p.box("timber", at(sx * 0.8, 0.9, 0.0), (0.08, 1.8, 0.08), ry=m)
            p.box("timber", at(0.0, 1.5, 0.0), (1.7, 0.06, 0.08), ry=m, collide=False)
            for i in range(6):
                lx = -0.65 + i * 0.26
                p.tube("timber", at(lx, 0.05, 0.12), at(lx + 0.05, 2.4, -0.06), 0.02, n=4)
                q = at(lx + 0.05, 2.45, -0.07)
                p.cyl("scrap", q[0], q[1], q[2], 0.04, 0.3, r_top=0.0, n=4, collide=False)
            for i in range(3):
                p.box("scrap", at(-0.5 + i * 0.5, 1.15, 0.06), (0.1, 0.7, 0.01), ry=m + 0.1, collide=False)
            p._collide_box(at(0.0, 0.9, 0.0), (1.7, 1.8, 0.4), K.rot_y(m))
        (x, z), m = edge_pt(0.0, 0.0, hut["Ai"] - 0.5, e, along=-1.4)
        p.chest(x, z, ry=m)
    # the war drum and the fire
    with p.fitting("war drum"):
        p.lathe("timber", [(0.0, 0.0), (0.42, 0.0), (0.48, 0.45), (0.44, 0.85), (0.0, 0.85)], 2.6, y, -1.4, n=14)
        p.cyl("hide", 2.6, y + 0.85, -1.4, 0.46, 0.03, n=14, collide=False)
        p._collide_box((2.6, y + 0.43, -1.4), (0.95, 0.86, 0.95), None)
    p.hearth(0.0, -0.6, 1.4, 1.1, hood=False)
    # trophy skulls under the eave beside the door, painted dots, the lookout platform
    skull_rack(p, 2.6, A + 0.55, 0.0, w=1.6, levels=2, h=1.5)
    hex_dots(p, hut, edges=(0, 1, 5), y=2.55, rows=2)
    lx, lz = -8.0, -1.0
    for (dx, dz) in ((-1.0, -1.0), (1.0, -1.0), (-1.0, 1.0), (1.0, 1.0)):
        lpost(p, lx + dx, lz + dz, 5.5, r=0.14)
    p.box("plank", (lx, 3.0, lz), (2.4, 0.12, 2.4))
    for (a, b) in (((lx - 1.1, lz - 1.1), (lx + 1.1, lz - 1.1)), ((lx - 1.1, lz - 1.1), (lx - 1.1, lz + 1.1)),
                   ((lx + 1.1, lz - 1.1), (lx + 1.1, lz + 1.1))):
        p.balustrade(a, b, 3.06, h=0.9, role="timber", spacing=0.3)
    p.ladder(lx, lz + 1.35, 0.0, 3.06, ry=0.0, w=0.55)
    p.lathe("roof", [(1.9, 5.15), (1.9, 5.3), (0.0, 6.6)], lx, 0.0, lz, n=6, theta0=PI / 6, theta1=PI / 6 + TAU, smooth=False)
    p.lathe("timber", [(0.0, 6.36), (1.88, 5.16)], lx, 0.0, lz, n=6, theta0=PI / 6, theta1=PI / 6 + TAU, smooth=False)
    skull(p, lx, 6.62, lz, s=0.12)
    with p.fitting("training post"):
        p.cyl("timber", -4.2, 0.0, 6.4, 0.16, 1.9, n=8)
        for k in range(3):
            p.box("scrap", (-4.2, 0.7 + k * 0.45, 6.4), (0.5, 0.06, 0.06), ry=0.6 * k, collide=False)
    skull_pole(p, 2.3, 7.0, 2.7)
    p.room("lookout", lx - 1.1, lz - 1.1, lx + 1.1, lz + 1.1, 3.06, 5.2, enclosed=False, fixtures=0)
    return p


def scr_bone_ground() -> Piece:
    p = scr_piece("scr_bone_ground", "Bone ground", "funerary_court",
                  "SCREAM_TRADES priests and undertakers gap ('a burial or bone ground'); LORE.md s6.7",
                  types=["funerary_court", "bone_ground"], family="bone_ground")
    p.io = io(SCR, "priests and undertakers", form="funerary_court", inputs=["the_dead", "rags", "bloodwood_red"],
              outputs=["burial", "skulls", "bones"], station="excarnation_platform")
    hut = hex_hut(p, 0.0, -4.6, 2.0, 2.8, openings={0: [Opening(0.0, kind="door")]}, room="keepers_hut")
    (x, z), m = edge_pt(0.0, -4.6, hut["Ai"] - 0.2, 3)
    skull_rack(p, x, z, m + PI, w=1.4, levels=3)
    p.bed(1.15, -5.0, ry=0.0, w=0.8, l=1.8)
    hex_dots(p, hut, edges=(0, 1, 5))
    # the palisade of sharpened posts, gate to the front
    X, Z0, Z1 = 8.0, -8.0, 6.5
    r = 0.13
    p.palisade((-X, Z1), (X, Z1), h=3.0, r=r, gates=[Opening(0.0, kind="gate", w=2.4)])
    p.palisade((X, Z1 - 2 * r), (X, Z0 + 2 * r), h=3.0, r=r)
    p.palisade((X, Z0), (-X, Z0), h=3.0, r=r)
    p.palisade((-X, Z0 + 2 * r), (-X, Z1 - 2 * r), h=3.0, r=r)
    for sx in (-1.75, 1.75):
        skull(p, sx, 3.12, Z1 + 0.02, s=0.12)
    # excarnation platforms: shrouded dead on raised biers
    for (bx, bz) in ((-5.0, -1.2), (5.0, -1.2), (-5.0, -4.6)):
        with p.fitting("excarnation platform"):
            for (dx, dz) in ((-0.5, -1.0), (0.5, -1.0), (-0.5, 1.0), (0.5, 1.0)):
                lpost(p, bx + dx, bz + dz, 2.1, r=0.08, bands=False)
            p.box("plank", (bx, 2.06, bz), (1.25, 0.1, 2.3))
            p.mb.add_sphere("rag_dark", 0.3, center=(bx, 2.28, bz), n_seg=8, n_rings=5, scale_xyz=(1.0, 0.55, 2.8))
            p.tube("rope", (bx - 0.32, 2.3, bz - 0.4), (bx + 0.32, 2.3, bz - 0.4), 0.012, n=4)
            p.tube("rope", (bx - 0.32, 2.3, bz + 0.5), (bx + 0.32, 2.3, bz + 0.5), 0.012, n=4)
            p.quad("rag", [(bx + 0.62, 2.0, bz - 0.4), (bx + 0.62, 2.0, bz + 0.3), (bx + 0.64, 1.1, bz + 0.2), (bx + 0.64, 1.3, bz - 0.35)])
            p._collide_box((bx, 1.05, bz), (1.3, 2.1, 2.3), None)
    # ossuary cribs of long bones
    for (ox, oz) in ((-5.6, 3.6), (5.6, 3.6)):
        with p.fitting("ossuary crib"):
            for k in range(6):
                yy = 0.08 + k * 0.1
                if k % 2 == 0:
                    for j in range(5):
                        p.tube("bone", (ox - 0.75, yy, oz - 0.5 + j * 0.25), (ox + 0.75, yy, oz - 0.5 + j * 0.25), 0.045, n=5)
                else:
                    for j in range(6):
                        p.tube("bone", (ox - 0.62 + j * 0.25, yy, oz - 0.62), (ox - 0.62 + j * 0.25, yy, oz + 0.62), 0.045, n=5)
            for i in range(4):
                skull(p, ox - 0.45 + i * 0.3, 0.66, oz, yaw=0.0, s=0.1)
            p._collide_box((ox, 0.4, oz), (1.6, 0.8, 1.4), None)
    skull_cairn(p, -2.6, 2.4, rows=(4, 3, 2, 1))
    skull_cairn(p, 2.6, 2.4, rows=(4, 3, 2, 1))
    for (sx, sz) in ((-1.5, 0.3), (1.5, 0.3), (-1.5, 4.4), (1.5, 4.4)):
        p.stele(sx, sz, h=1.3, ry=0.0, y=0.0, role="plinth")
        dots(p, (sx - 0.24, sz + 0.155), (sx + 0.24, sz + 0.155), 0.75, (0.0, 1.0), rows=3, gap=0.16, r=0.035)
    skull_pole(p, -1.6, 8.0, 2.6)
    skull_pole(p, 1.6, 8.0, 2.6)
    p.room("court", -X, Z0, X, Z1, 0.0, 3.0, enclosed=False, fixtures=0)
    return p


def scr_raider_barge_slip() -> Piece:
    p, sh = capture(K.trade_boatyard, "scr_raider_barge_slip", SCR, w=16.0, d=20.0, name="Raider-barge slip",
                    source=src(SCR, "scr_raider_barge_slip", "core/region/CONTINENTAL-SCOPE.md Ruling #11 (the Screamers' "
                                "coastal raider-barge village at (838, 720)); LORE.md s6.7"))
    add_mats(p)
    p.types = ["boatyard", "raider_barge_slip"]
    p.io = io(SCR, "shipwrights and boatbuilders", form="boatyard",
              ruling="CONTINENTAL-SCOPE Ruling #11 (hostile raider-barge interdiction out of (838, 720))",
              inputs=["timber", "salvaged_sheet", "rope", "pitch"], outputs=["raider_barge"], station="slipway",
              also=("coast guard",))
    # the template's slip: shed posts at x -7, 3; the hull on the stocks at (-2, 0.25), l 11, b 2.6 (bow +z)
    hx, hz, L, B, ky = -2.0, 0.25, 11.0, 2.6, 0.5
    y = p.y0
    nr = int(L / 0.6)
    for i in range(1, nr):
        lz = -L / 2 + L * i / nr
        if lz < -L / 2 + L * 0.4 or lz > L / 2 - 1.2:
            continue
        f = math.sin(PI * i / nr) ** 0.6
        hb = B / 2 * f
        for sgn in (-1, 1):
            p.box("scrap", (hx + sgn * hb * 0.9, y + ky + 0.6, hz + lz), (0.03, 0.75, L / nr + 0.06),
                  rot=K.rot_z(sgn * 0.18), collide=False)
    # the ram and the skull figurehead at the bow, a boarding ladder
    p.mb.add_polyline_taper("scrap", [(hx, y + ky + 0.25, hz + L / 2 - 0.2), (hx, y + ky + 0.3, hz + L / 2 + 1.1),
                                       (hx, y + ky + 0.34, hz + L / 2 + 1.8)], 0.16, 0.02, n_seg=6)
    skull(p, hx, y + ky + 1.62, hz + L / 2 + 0.62, s=0.16)
    p.ladder(hx + 1.7, hz - 1.0, y, y + 2.0, ry=0.0, w=0.45)
    dots(p, (hx + B / 2 * 0.95, hz - 1.0), (hx + B / 2 * 0.95, hz + 2.6), y + ky + 0.62, (1.0, 0.0), rows=1, gap=0.3)
    # scrap heaps, rope coils, poles, the store dressed
    with p.fitting("scrap heap"):
        for k in range(7):
            p.box("scrap", (5.6 + 0.3 * (k % 3), y + 0.05 + 0.08 * k, 5.4 + 0.25 * (k % 2)), (1.6, 0.03, 1.0),
                  rot=K.rot_y(0.5 * k) @ K.rot_z(0.06 * (k % 3 - 1)), collide=False)
        p._collide_box((5.9, y + 0.3, 5.5), (1.8, 0.6, 1.4), None)
    for k in range(2):
        rope_coil_scr(p, 6.4 - k * 1.0, 8.4, y)
    for k in range(4):
        p.tube("timber", (3.6 + k * 0.22, y, 9.5), (3.4 + k * 0.22, y + 3.2, 8.9), 0.04, n=5)
    for (sx, sz) in ((-6.0, 9.6), (2.0, 9.6)):
        skull_pole(p, sx, sz, 2.8, y=y)
    s = sh[-1]
    lpost(p, s.ox0, s.oz1, s.top - 0.15, r=0.15)
    lpost(p, s.ox1, s.oz1, s.top - 0.15, r=0.15)
    dots(p, (s.ox0 + 0.3, s.oz1), (s.ox1 - 0.3, s.oz1), s.top - 0.5, (0.0, 1.0), rows=2)
    p.room("slip_head", -7.0, 6.0, 3.0, 9.5, y, 3.0, enclosed=False, fixtures=0)
    return p


def rope_coil_scr(p: Piece, x, z, y=0.0, r=0.4, n=4):
    for k in range(n):
        p.mb.add_torus("rope", r - 0.02 * k, 0.045, n_maj=14, n_min=5, axis="y", offset=(x, y + 0.045 + k * 0.085, z))
    p._collide_box((x, y + n * 0.045, z), (2 * r, n * 0.09, 2 * r), None)


def scr_cookhouse_oven() -> Piece:
    p, sh = capture(K.trade_bakery, "scr_cookhouse_oven", SCR, w=9.0, d=7.0, name="Cookhouse with bake ovens",
                    source=src(SCR, "scr_cookhouse_oven", "SCREAM_TRADES bakers gap ('a cookhouse with a bake oven')"))
    add_mats(p)
    p.types = ["bakery", "cookhouse"]
    p.io = io(SCR, "bakers", form="bakery", inputs=["root_flour", "jungle_fruit", "millipede_meat", "water", "firewood"],
              outputs=["flatbread", "roast", "stew"], station="oven")
    s = sh[0]
    scr_dress(p, s, axis="x", scrap_faces=("left", "back"))
    # the open roasting kitchen on the right: a salvaged-sheet lean-to over a fire pit, a spit, cook pots
    x0, x1, z0, z1 = s.ox1 + 0.55, s.ox1 + 4.2, -2.6, 2.2
    lean_to(p, x0, z0, x1, z1, 2.4, 2.75, high="left", role="scrap", posts=((1, 0), (1, 1), (0, 0), (0, 1)))
    with p.fitting("fire pit"):
        p.lathe("plinth", [(0.55, 0.0), (0.62, 0.0), (0.62, 0.22), (0.5, 0.22), (0.5, 0.05), (0.0, 0.05)], 6.6, 0.0, -0.3, n=12)
        p.cyl("soot", 6.6, 0.05, -0.3, 0.5, 0.06, n=12, collide=False)
        for sz in (-1, 1):
            p.tube("timber", (6.6, 0.0, -0.3 + sz * 0.85), (6.6, 1.05, -0.3 + sz * 0.8), 0.04, n=5)
        p.tube("metal", (6.6, 1.0, -1.25), (6.6, 1.0, 0.65), 0.02, n=4)
        millipede(p, [(6.6, 0.95, -0.85), (6.6, 0.95, 0.25)], r=0.12, legs=False)
        p._collide_box((6.6, 0.4, -0.3), (1.3, 0.8, 1.9), None)
        p.fixture((6.6, 0.8, -0.3), kind="hearth", floor_y=0.0, ceil_y=2.4, rng=6.0, amp=0.9, interior=False)
    for k, (gx, gz) in enumerate(((7.6, 1.5), (7.9, 1.0), (5.6, 1.7))):
        with p.fitting("cook pot"):
            p.lathe("earth", [(0.0, 0.0), (0.2, 0.02), (0.3, 0.25), (0.24, 0.45), (0.26, 0.5), (0.0, 0.5)], gx, 0.0, gz, n=10)
            p._collide_box((gx, 0.25, gz), (0.6, 0.5, 0.6), None)
    basket(p, 7.7, -1.9)
    basket(p, 5.4, -2.1, r=0.28)
    p.table(7.6, -0.2, 1.4, 0.7, ry=PI / 2, y=0.0)
    p.room("roasting_kitchen", x0, z0, x1, z1, 0.0, 2.4, enclosed=False, fixtures=0)
    return p


def scr_slaughter_smoke() -> Piece:
    p, sh = capture(K.trade_butcher, "scr_slaughter_smoke", SCR, w=8.0, d=6.5, name="Slaughter and smoke house",
                    source=src(SCR, "scr_slaughter_smoke", "SCREAM_TRADES butchers gap ('a slaughter and smoke house for "
                                "the millipede ranch's stock')"))
    add_mats(p)
    p.types = ["butcher", "smokehouse"]
    p.io = io(SCR, "butchers", form="butcher", inputs=["millipedes", "firewood"],
              outputs=["meat", "smoked_meat", "chitin", "hides"], station="butcher_block")
    s = sh[0]
    scr_dress(p, s, axis="x", scrap_faces=("back",))
    # the smoke house (gable, its own door) on the left
    ss = K.build_shell(p, 4.4, 4.4, cx=-7.3, cz=-0.4, windows=False, room_name="smokehouse", front=[Opening(0.0, kind="door")])
    for zz in (ss.z0 + 0.45, ss.z0 + 1.35):
        p.rack(-7.3, zz, 3.0, 2.2, ry=0.0, hangs="chitin", n=3)
    p.hearth(-7.3, 0.25, 0.9, 0.9, hood=False)
    p.box("scrap", (-7.3, ss.top + 2.2 * math.tan(math.radians(40)) + 0.35, -0.4), (1.2, 0.1, 0.8), collide=False)
    scr_dress(p, ss, axis="x", scrap_faces=("left",), dot_faces=())
    # the millipede gallows and blood trough on the right
    gx = s.ox1 + 2.3
    with p.fitting("millipede gallows"):
        for zz in (-1.3, 1.3):
            lpost(p, gx, zz, 3.4, r=0.12, y0=0.0)
        p.tube("timber", (gx, 3.3, -1.5), (gx, 3.3, 1.5), 0.09, n=6)
        p.tube("rope", (gx, 3.25, 0.0), (gx, 2.95, 0.0), 0.012, n=4)
        millipede(p, [(gx, 0.72, 0.05), (gx, 1.6, 0.0), (gx, 2.9, 0.0)], r=0.2)
        p._collide_box((gx, 1.7, 0.0), (0.5, 3.4, 2.8), None)
    p.trough(gx, 1.9, 1.6, ry=PI / 2, y=0.0)
    p.pit(gx, -0.05, 1.0, 0.8, 0.2, y=0.0, role="plinth")
    p.block(gx + 1.2, -1.6, y=0.0)
    p.room("slaughter_yard", s.ox1 + 0.6, -2.0, s.ox1 + 4.0, 2.8, 0.0, 3.0, enclosed=False, fixtures=1)
    return p


def scr_dye_rag_shed() -> Piece:
    p, sh = capture(K.trade_dye_yard, "scr_dye_rag_shed", SCR, w=13.0, d=10.0, name="Rag and dye shed",
                    source=src(SCR, "scr_dye_rag_shed", "SCREAM_TRADES weavers and dyers gap ('a weaving and dye shed (the "
                                "ochre rag, black and bone of the Screamer dress)')"))
    add_mats(p)
    p.types = ["dye_yard", "weaver"]
    p.io = io(SCR, "weavers and dyers", form="dye_yard",
              inputs=["bark_cloth", "fibre", "ochre", "soot", "bone_ash", "bloodwood_red", "urine", "water"],
              outputs=["ochre_rag", "black_rag", "bone_rag"], station="dye_vat")
    s = sh[0]
    y = p.y0
    p.loom(s.x0 + 1.4, s.z0 + 1.0, ry=0.0)
    p.shelves(s.x1 - 1.4, s.z0 + 0.25, 2.2, 0.4, 1.9, goods="bolts", n=4)
    for k, role in enumerate(("rag", "rag_dark", "felt")):
        with p.fitting("rag bale"):
            p.box(role, (s.x0 + 0.5 + k * 0.7, y + 0.2, s.z1 - 0.5), (0.6, 0.4, 0.5), chamfer=True)
    # the vats' liquors: ochre, bone-white and soot-black
    for i, role in enumerate(("rag", "felt", "soot")):
        p.cyl(role, -0.2 + i * 1.8, y + 0.5 + 0.7 * 0.78 + 0.03, 1.1, 0.5, 0.01, n=14, collide=False)
    # rag lines across the yard (clear of the gate lane)
    for zz in (2.5, 3.6):
        for (xa, xb) in ((-5.8, -1.3),):
            for xx in (xa, xb):
                p.cyl("timber", xx, y, zz, 0.05, 2.1, n=6)
            p.tube("rope", (xa, y + 2.0, zz), (xb, y + 2.0, zz), 0.01, n=4)
            n = 6
            for i in range(n):
                x = xa + 0.3 + (xb - xa - 0.6) * i / (n - 1)
                role = ("rag", "rag_dark", "felt")[(i + int(zz)) % 3]
                p.quad(role, [(x - 0.25, y + 1.98, zz), (x + 0.25, y + 1.98, zz), (x + 0.22, y + 1.05 + 0.1 * (i % 2), zz),
                              (x - 0.24, y + 1.12, zz)])
    scr_dress(p, s, axis="x", scrap_faces=("left", "back"))
    skull_pole(p, 1.6, 5.6, 2.5)
    return p


def scr_brew_shed() -> Piece:
    p, sh = capture(K.trade_brewhouse, "scr_brew_shed", SCR, w=10.0, d=7.0, still=False, name="Brew shed",
                    source=src(SCR, "scr_brew_shed", "SCREAM_TRADES brewers gap ('a brewing shed (jungle fruit from the "
                                "orchard)')"))
    add_mats(p)
    p.types = ["brewhouse"]
    p.io = io(SCR, "brewers", form="brewhouse", inputs=["jungle_fruit", "water", "firewood"], outputs=["fruit_beer"],
              station="fermenting_tun")
    s = sh[0]
    y = p.y0
    # fruit mash trough, a log mortar, baskets of fruit, a rack of brew gourds
    p.trough(s.x1 - 2.6, s.z0 + 0.7, 1.8, y=y)
    with p.fitting("log mortar"):
        p.lathe("timber", [(0.0, 0.0), (0.34, 0.0), (0.34, 0.7), (0.26, 0.7), (0.26, 0.4), (0.0, 0.4)], s.x1 - 0.9, y, s.z0 + 1.9, n=12)
        p.tube("timber", (s.x1 - 0.9, y + 0.45, s.z0 + 1.9), (s.x1 - 0.82, y + 1.7, s.z0 + 1.75), 0.05, n=6)
        p._collide_box((s.x1 - 0.9, y + 0.35, s.z0 + 1.9), (0.7, 0.7, 0.7), None)
    basket(p, s.x1 - 1.6, s.z1 - 0.6)
    basket(p, s.x1 - 2.4, s.z1 - 0.55, r=0.28)
    with p.fitting("gourd rack"):
        x = -0.6
        for sx in (-1, 1):
            p.box("timber", (x + sx * 0.9, y + 0.9, s.z0 + 0.25), (0.08, 1.8, 0.08))
        for j in range(2):
            p.box("plank", (x, y + 0.5 + j * 0.7, s.z0 + 0.25), (1.9, 0.04, 0.32), collide=False)
            for i in range(5):
                gourd(p, x - 0.72 + i * 0.36, s.z0 + 0.25, y + 0.52 + j * 0.7, 0.45)
        p._collide_box((x, y + 0.9, s.z0 + 0.25), (1.9, 1.8, 0.34), None)
    scr_dress(p, s, axis="x")
    # drinking ground outside the front: a log bench and a shared gourd on a stump
    p.bench(-3.0, s.oz1 + 1.6, 2.4, 0.4, 0.42, y=0.0)
    with p.fitting("stump"):
        p.cyl("timber", -1.2, 0.0, s.oz1 + 1.6, 0.3, 0.5, n=10)
        gourd(p, -1.2, s.oz1 + 1.6, 0.5, 0.5)
    return p


def scr_tannery() -> Piece:
    p, sh = capture(K.trade_tannery, "scr_tannery", SCR, w=14.0, d=11.0, name="Tannery",
                    source=src(SCR, "scr_tannery", "SCREAM_TRADES tanners gap ('a tannery for the ranch's hides')"))
    add_mats(p)
    p.types = ["tannery"]
    p.io = io(SCR, "tanners", form="tannery", inputs=["millipede_hides", "bark", "ash", "urine", "water"],
              outputs=["leather", "chitin_plate"], station="tan_pit")
    s = sh[0]
    y = p.y0
    # chitin-plate racks and scraping beams in the yard
    p.rack(-5.2, 3.9, 2.0, 1.9, ry=0.0, hangs="chitin", n=2)
    for (bx, bz) in ((-1.0, 4.4), (0.9, 4.4)):
        with p.fitting("scraping beam"):
            p.tube("timber", (bx, y + 0.05, bz + 0.6), (bx, y + 1.0, bz - 0.5), 0.16, n=8)
            for sz in (-1, 1):
                p.tube("timber", (bx + sz * 0.2, y, bz - 0.45), (bx, y + 0.95, bz - 0.48), 0.04, n=4)
            p.box("hide", (bx, y + 0.6, bz + 0.05), (0.42, 0.02, 0.9), rot=K.rot_x(-0.82), collide=False)
            p._collide_box((bx, y + 0.5, bz), (0.5, 1.0, 1.2), None)
    for k in range(3):
        with p.fitting("urine pot"):
            p.lathe("earth", [(0.0, 0.0), (0.2, 0.0), (0.28, 0.3), (0.2, 0.55), (0.0, 0.55)], 5.6 - k * 0.6, y, 0.4, n=10)
            p._collide_box((5.6 - k * 0.6, y + 0.28, 0.4), (0.56, 0.55, 0.56), None)
    scr_dress(p, s, axis="x", scrap_faces=("left", "back"), dot_faces=("front",))
    skull_pole(p, -1.8, 6.4, 2.6)
    return p


def scr_healer_hut() -> Piece:
    p = scr_piece("scr_healer_hut", "Healer's hut", "healers", "SCREAM_TRADES healers and nurses gap ('a healer's hut')",
                  types=["healers"], family="healer_hut")
    p.io = io(SCR, "healers and nurses", form="healers", inputs=["herbs", "bloodwood_sap", "ghostpipe", "water"],
              outputs=["care"], station="healer_mat")
    hut = hex_hut(p, 0.0, 0.0, 2.8, 2.95, openings={0: [Opening(0.0, kind="door")], 2: [Opening(0.0, kind="window")],
                                                   4: [Opening(0.0, kind="window")]}, room="sick_room", fixtures=2)
    y = p.y0
    for sx in (-1, 1):
        p.bed(sx * 1.6, -0.55, ry=0.0, w=0.85, l=1.9)
    (x, z), m = edge_pt(0.0, 0.0, hut["Ai"] - 0.2, 3)
    p.shelves(x, z, 1.7, 0.36, 1.7, ry=m + PI, goods="jars", n=4)
    with p.fitting("mortar"):
        p.lathe("plinth", [(0.0, 0.0), (0.24, 0.0), (0.27, 0.4), (0.2, 0.42), (0.17, 0.25), (0.0, 0.25)], 1.0, y, 1.3, n=12)
        p.tube("timber", (1.0, y + 0.3, 1.3), (1.08, y + 0.75, 1.22), 0.03, n=5)
        p._collide_box((1.0, y + 0.2, 1.3), (0.55, 0.42, 0.55), None)
    p.hearth(0.0, -0.6, 0.8, 0.7, hood=False)
    # herb bundles hung from a rail under the rafters
    for k, (a, b) in enumerate((((-1.6, 1.0), (-0.6, 1.0)), ((0.6, -1.7), (1.6, -1.7)))):
        p.tube("timber", (a[0], 2.55, a[1]), (b[0], 2.55, b[1]), 0.03, n=5)
        for i in range(5):
            xx = a[0] + (b[0] - a[0]) * (i + 0.5) / 5
            p.tube("rope", (xx, 2.55, a[1]), (xx, 2.35, a[1]), 0.006, n=3)
            p.cyl("reed", xx, 2.0, a[1], 0.05, 0.35, r_top=0.02, n=6, collide=False)
    hex_dots(p, hut, edges=(0, 1, 5), rows=2)
    # bone chimes at the door and a gourd water jar
    for i in range(6):
        xx = 0.85 + 0.08 * i
        p.tube("rope", (xx, 2.85, 3.3), (xx, 2.4 - 0.05 * (i % 3), 3.3), 0.005, n=3)
        p.cyl("bone", xx, 2.05 - 0.05 * (i % 3), 3.3, 0.02, 0.35, n=5, collide=False)
    p.tube("timber", (0.75, 2.85, 3.3), (1.35, 2.85, 3.3), 0.02, n=4)
    gourd(p, -1.2, 3.6, 0.0, 0.7)
    return p


def scr_fish_platform() -> Piece:
    p, sh = capture(K.trade_fish_dock, "scr_fish_platform", SCR, w=9.0, d=12.0, deck_y=1.2, name="Fishing platform",
                    source=src(SCR, "scr_fish_platform", "SCREAM_TRADES fishers gap ('a fishing platform on a jungle stream')"))
    add_mats(p)
    p.types = ["fish_dock"]
    p.io = io(SCR, "fishers", form="fish_dock", inputs=["bait", "wicker", "firewood"], outputs=["fish", "smoked_fish"],
              station="gutting_table")
    s = sh[0]
    dy = 1.2
    # wicker fish traps on the deck and over the edge
    for k, (tx, tz) in enumerate(((-3.2, 4.7), (-2.4, 5.2), (3.1, 0.6), (3.4, 1.4))):
        with p.fitting("fish trap"):
            R = K.rot_z(PI / 2) if k < 2 else K.rot_x(PI / 2)
            p.mb.add_lathe("wicker", [(0.0, -0.55), (0.24, -0.4), (0.3, 0.2), (0.25, 0.55), (0.12, 0.5)], n_seg=10,
                           rot=R, offset=(tx, dy + 0.3, tz))
            p._collide_box((tx, dy + 0.3, tz), (0.6, 0.6, 1.1), None)
    for k in range(3):
        zz = 2.0 + k * 1.6
        p.tube("rope", (4.45, dy + 0.1, zz), (4.45, 0.4, zz), 0.01, n=4)
        p.mb.add_lathe("wicker", [(0.0, -0.4), (0.18, -0.3), (0.22, 0.15), (0.18, 0.4)], n_seg=8, offset=(4.5, 0.4, zz))
    # a dugout moored beside the piles
    with p.fitting("dugout"):
        p.mb.add_sphere("timber", 1.0, center=(5.8, 0.28, 1.6), n_seg=12, n_rings=6, scale_xyz=(0.42, 0.28, 3.0))
        p.box("soot", (5.8, 0.535, 1.6), (0.5, 0.02, 4.4), collide=False)
        p.tube("timber", (5.6, 0.45, -0.4), (6.0, 0.6, 3.8), 0.03, n=4)
        p._collide_box((5.8, 0.28, 1.6), (0.84, 0.56, 6.0), None)
    p.tube("rope", (4.5, dy - 0.1, 0.4), (5.8, 0.5, 0.0), 0.012, n=4)
    # spear rack and a smoke pit on the deck end, skull pole, lashings on the shed
    with p.fitting("spear rack"):
        for sx in (-1, 1):
            p.box("timber", (-4.0, dy + 0.9, 2.3 + sx * 0.6), (0.08, 1.8, 0.08))
        p.box("timber", (-4.0, dy + 1.5, 2.3), (0.08, 0.06, 1.3), collide=False)
        for i in range(5):
            zz = 1.85 + i * 0.22
            p.tube("timber", (-3.9, dy + 0.02, zz), (-4.05, dy + 2.4, zz), 0.018, n=4)
        p._collide_box((-4.0, dy + 0.9, 2.3), (0.4, 1.8, 1.3), None)
    skull_pole(p, 3.9, 5.6, 2.4, y=dy)
    scr_dress(p, s, axis="x", scrap_faces=("left",), dot_faces=("front",))
    return p


def scr_barter_mill() -> Piece:
    p = scr_piece("scr_barter_mill", "Barter ground and mill", "market",
                  "SCREAM_TRADES market traders gap ('a barter ground on the plaza') and granary keepers and millers gap "
                  "('a granary and a mill'); no coin (LORE.md s6.7: a tribe that shares and takes)",
                  types=["market", "mill", "granary"], family="barter_mill")
    p.io = io(SCR, "market traders", ruling="LORE.md s6.7 (no shops, no coin: barter)",
              inputs=["grain", "jungle_fruit", "scrap", "hides", "chitin"], outputs=["flour", "bartered_goods"],
              station="barter_mats", also=("granary keepers and millers",))
    # the mill hut (the main door): hand querns, grain bins, sacks of meal
    s = K.build_shell(p, 6.0, 5.0, cx=-5.0, cz=-3.6, windows=False, room_name="mill_hut",
                      front=[Opening(0.0, kind="door")], left=[Opening(0.0, kind="window")])
    y = p.y0
    for (qx, qz) in ((-6.8, -5.2), (-5.4, -5.3)):
        with p.fitting("quern"):
            p.cyl("plinth", qx, y, qz, 0.36, 0.5, n=12)
            p.cyl("plinth", qx, y + 0.5, qz, 0.32, 0.14, n=12)
            p.tube("timber", (qx + 0.2, y + 0.64, qz), (qx + 0.2, y + 0.9, qz), 0.025, n=4)
            p._collide_box((qx, y + 0.32, qz), (0.72, 0.64, 0.72), None)
    for k in range(2):
        with p.fitting("grain bin"):
            p.box("plank", (-3.2, y + 0.55, -5.15 + k * 1.15), (1.0, 1.1, 1.0))
            p.box("cloth", (-3.2, y + 1.11, -5.15 + k * 1.15), (0.9, 0.02, 0.9), collide=False)
    p.sacks(-7.1, -3.2, 4)
    scr_dress(p, s, axis="x", scrap_faces=("back",))
    # the edge mill: a millipede walks the sweep round the stone bed, the runner stone rolls on it
    mx, mz = -4.6, 3.4
    with p.fitting("edge mill"):
        p.lathe("plinth", [(0.0, 0.0), (1.7, 0.0), (1.7, 0.55), (1.55, 0.6), (0.0, 0.6)], mx, 0.0, mz, n=20)
        p.cyl("cloth", mx, 0.6, mz, 1.4, 0.01, n=20, collide=False)
        p.cyl("timber", mx, 0.6, mz, 0.16, 1.5, n=8)
        p.mb.add_cylinder("plinth", 0.6, 0.6, 0.34, n_seg=16, center=(mx + 0.75, 1.2, mz), rot=K.rot_z(PI / 2))
        p.tube("timber", (mx, 1.2, mz), (mx + 1.0, 1.2, mz), 0.05, n=6)
        p.tube("timber", (mx, 1.95, mz), (mx - 3.4, 1.0, mz + 0.4), 0.07, n=6)
        p._collide_box((mx, 0.75, mz), (3.4, 1.5, 3.4), None)
    millipede(p, [(mx - 3.4, 0.5, mz + 0.9), (mx - 3.3, 0.45, mz - 0.4), (mx - 2.8, 0.42, mz - 1.6), (mx - 1.9, 0.42, mz - 2.5)],
              r=0.3)
    p.tube("rope", (mx - 3.4, 1.0, mz + 0.4), (mx - 3.4, 0.62, mz + 0.75), 0.015, n=4)
    # the stilted granary with rat guards
    gx, gz = 6.0, -4.4
    for (dx, dz) in ((-1.0, -1.0), (1.0, -1.0), (-1.0, 1.0), (1.0, 1.0)):
        lpost(p, gx + dx, gz + dz, 1.5, r=0.12, bands=False)
        p.lathe("scrap", [(0.0, 0.0), (0.4, -0.08), (0.4, -0.06), (0.0, 0.02)], gx + dx, 0.95, gz + dz, n=10)
    p.box("plank", (gx, 1.56, gz), (2.6, 0.12, 2.6))
    p.ring_wall(gx, gz, 1.1, 1.7, t=0.12, n=12, y0=1.62)
    p.roof_cone(gx, gz, 1.16, 3.32, 1.6, overhang=0.45, role="roof", t=0.18, n=12)
    p.ladder(gx, gz + 1.5, 0.0, 1.6, w=0.45)
    # the barter ground: an open thatched pavilion of lashed posts over mats of goods
    bx, bz, Rc = 3.6, 2.2, 3.6
    for (cx_, cz_) in hexagon(bx, bz, Rc):
        lpost(p, cx_, cz_, 3.1, r=0.16)
    Ao = Rc * C30
    p.lathe("roof", [((Ao + 0.5) / C30, 2.62), ((Ao + 0.5) / C30, 2.82), (0.0, 3.1 + 0.8 * Ao + 0.22)], bx, 0.0, bz, n=6,
            theta0=PI / 6, theta1=PI / 6 + TAU, smooth=False)
    p.lathe("timber", [(0.0, 3.1 + 0.8 * Ao - 0.03), ((Ao + 0.5) / C30 - 0.01, 2.63)], bx, 0.0, bz, n=6, theta0=PI / 6,
            theta1=PI / 6 + TAU, smooth=False)
    for (cx_, cz_) in hexagon(bx, bz, Rc):
        p.tube("timber", (cx_, 2.95, cz_), (bx, 3.1 + 0.8 * Ao - 0.2, bz), 0.06, n=5)
    for k, (rx, rz, rr) in enumerate(((bx - 1.4, bz - 1.0, 0.3), (bx + 1.4, bz - 1.0, -0.2), (bx - 1.4, bz + 1.3, 0.1),
                                      (bx + 1.5, bz + 1.3, -0.3))):
        p.rug(rx, rz, 1.6, 1.1, ry=rr)
    basket(p, bx - 1.7, bz - 1.2)
    basket(p, bx - 1.1, bz - 0.8, r=0.26)
    with p.fitting("scrap bundle"):
        for k in range(4):
            p.box("scrap", (bx + 1.3, 0.04 + k * 0.05, bz - 1.0), (0.9, 0.04, 0.5), ry=0.3 * k, collide=False)
        p._collide_box((bx + 1.3, 0.12, bz - 1.0), (1.0, 0.24, 0.8), None)
    with p.fitting("hide stack"):
        p.box("hide", (bx - 1.4, 0.1, bz + 1.3), (1.1, 0.18, 0.8), chamfer=True)
        p.box("chitin", (bx - 1.35, 0.25, bz + 1.3), (0.8, 0.12, 0.6), ry=0.2, chamfer=True)
    for k in range(3):
        gourd(p, bx + 1.2 + k * 0.32, bz + 1.4, 0.0, 0.45)
    skull_pole(p, bx, bz + Rc * C30 + 1.0, 2.6)
    p.room("barter_ground", bx - Ao, bz - Ao, bx + Ao, bz + Ao, 0.0, 3.0, enclosed=False, fixtures=1)
    p.room("edge_mill", mx - 3.8, mz - 2.8, mx + 1.8, mz + 1.8, 0.0, 2.5, enclosed=False, fixtures=0)
    return p


# ======================================================================================================================
# PORT
# ======================================================================================================================
def port_piece(key, name, venue, extra, types=None, family=None, wealth=0.4) -> Piece:
    p = Piece(key, style(PORT), venue, src(PORT, key, extra), name=name, family=family or venue, types=types or [venue],
              wealth=wealth)
    add_mats(p)
    return p


def rename_room(p: Piece, old: str, new: str) -> None:
    for r in p.rooms:
        if r["name"] == old:
            r["name"] = new


def pk_hostel() -> Piece:
    p = port_piece("pk_hostel", "Travellers' hostel", "hostel",
                   "PORT_TRADES innkeepers and grooms gap ('a travellers' hostel by the passenger terminal (tmPass)')",
                   types=["hostel", "inn"], family="hostel")
    p.io = io(PORT, "innkeepers and grooms", form="guest", inputs=["food", "linen", "lamp_oil", "coal", "water"],
              outputs=["lodging", "meals"], station="keepers_desk")
    w, d = 12.0, 9.0
    t = p.style.wall_t
    ix0, iz0 = -w / 2 + t, -d / 2 + t
    s = K.build_shell(p, w, d, storeys=2, room_name="common_room", fixtures=2,
                      front=[Opening(-2.5, kind="door", style="banded")],
                      stair={"x": ix0 + 0.6, "z": iz0 + 0.05, "dir": "+z", "w": 1.1})
    rename_room(p, "common_room_1", "dormitory")
    y, fy = s.floors[0], s.floors[1]
    # common room: keeper's desk with the key pigeonholes, tables, the stove, luggage shelves
    p.counter(-0.6, 2.5, 2.2, 0.6, 1.05)
    p.pigeonholes(-0.6, 1.45, 1.6, 0.9, ry=PI, y_base=1.0)
    for z in (0.3, -2.4):
        p.table(2.6, z, 2.4, 0.9)
        p.bench(2.6, z - 0.75, 2.4)
        p.bench(2.6, z + 0.75, 2.4)
    stove(p, s.x1 - 0.5, -0.9, ry=-PI / 2, y=y, flue_top=s.top + 1.0)
    p.shelves(-1.6, s.z0 + 0.25, 2.0, 0.45, 2.0, goods="none", n=4)
    # dormitory: bunks, lockers, a washstand
    for x in (-2.6, -1.0, 0.6, 2.2, 3.8):
        p.bunk(x, s.z0 + 1.05, y=fy)
        p.chest(x, s.z0 + 2.45, y=fy)
    for z in (0.9, 2.7):
        p.bunk(s.x1 - 1.05, z, ry=PI / 2, y=fy)
    p.trough(-1.6, s.z1 - 0.45, 1.4, y=fy)
    p.shelves(-3.6, s.z1 - 0.25, 1.4, 0.36, 1.6, ry=PI, goods="jars", y=fy, n=4)
    # porch canopy on steel posts over the door
    p.box("roof", (-2.5, y + 3.05, s.oz1 + 0.8), (3.2, 0.08, 1.7), rot=K.rot_x(0.1))
    for sx in (-1, 1):
        p.box("metal", (-2.5 + sx * 1.45, (y + 2.95) / 2, s.oz1 + 1.5), (0.1, y + 2.95, 0.1))
    port_dress(p, s, pipes=((1, -1), (-1, 1)), vents=2, tank=(2.8, -2.0))
    bollard(p, 4.8, s.oz1 + 1.2)
    p.barrel(-5.2, s.oz1 + 0.6, y=0.0)
    return p


def pk_quay_watch() -> Piece:
    p = port_piece("pk_quay_watch", "Quay watch house", "watch_house",
                   "PORT_TRADES town guard gap ('a watch house on the quays')", types=["watch_house", "guard_post"],
                   family="watch_house")
    p.io = io(PORT, "town guard", inputs=["food", "arms", "lamp_oil"], outputs=["watch", "arrests"], station="duty_desk")
    w, d = 10.0, 8.0
    t = p.style.wall_t
    ix0, iz0 = -w / 2 + t, -d / 2 + t
    s = K.build_shell(p, w, d, storeys=2, room_name="duty_room", fixtures=2,
                      front=[Opening(1.5, kind="door", style="iron")],
                      stair={"x": ix0 + 0.6, "z": iz0 + 0.05, "dir": "+z", "w": 1.1})
    rename_room(p, "duty_room_1", "lookout_room")
    y, fy = s.floors[0], s.floors[1]
    # the holding cell at the back right
    zc = -1.3
    p.wall((1.0, s.z0), (1.0, zc), s.floors[1] - y - 0.02, t=0.2, role="wall_in", probe=False)
    p.cell_front((1.1, zc), (s.x1, zc), 2.5, gate_u=0.6, gate_w=0.95, cell="holding_cell")
    p.bench(2.9, s.z0 + 0.3, 2.6, 0.5, 0.45)
    p.barrel(4.3, zc - 0.5, r=0.2, h=0.45)
    p.room("holding_cell", 1.1, s.z0, s.x1, zc - 0.06, y, fy - 0.2, fixtures=1)
    # duty room: desk, arms rack, a bench, the log presses
    p.desk(-1.2, 1.1, 1.4, 0.7, ry=PI)
    p.rack(s.x1 - 0.35, 0.0, 1.2, 1.9, ry=PI / 2)
    for i in range(5):
        p.tube("timber", (s.x1 - 0.28, y + 0.05, -0.45 + i * 0.22), (s.x1 - 0.32, y + 2.2, -0.45 + i * 0.22), 0.018, n=4)
    p.bench(-2.0, s.z1 - 0.4, 2.0, 0.42, ry=PI)
    p.shelves(-1.0, s.z0 + 0.25, 1.6, 0.4, 2.0, goods="ledgers", n=5)
    # lookout room: the watch desk under the front windows, a telescope, a bunk, the alarm bell
    p.desk(0.0, s.z1 - 0.6, 1.6, 0.7, ry=PI, y=fy)
    with p.fitting("telescope"):
        for k in range(3):
            a = TAU * k / 3
            p.tube("timber", (2.6, fy + 1.1, 2.6), (2.6 + 0.35 * math.sin(a), fy + 0.02, 2.6 + 0.35 * math.cos(a)), 0.02, n=4)
        p.mb.add_cylinder("bronze", 0.05, 0.035, 1.0, n_seg=10, center=(2.6, fy + 1.25, 2.85), rot=K.rot_x(PI / 2 - 0.15))
        p._collide_box((2.6, fy + 0.6, 2.6), (0.7, 1.2, 0.7), None)
    p.bunk(s.x1 - 1.05, s.z0 + 1.2, ry=PI / 2, y=fy)
    p.chest(-1.0, s.z0 + 0.5, y=fy)
    with p.fitting("alarm bell"):
        p.box("metal", (-2.2, fy + 1.9, s.z0 + 0.35), (0.06, 0.06, 0.4), collide=False)
        p.lathe("bronze", [(0.0, 0.0), (0.2, 0.0), (0.17, 0.08), (0.12, 0.3), (0.0, 0.34)], -2.2, fy + 1.45, s.z0 + 0.5, n=12)
    # the signal mast on the roof: yard, signal balls, lantern
    yr = s.top + 0.25
    mx, mz = 2.6, -1.8
    p.cyl("painted", mx, yr, mz, 0.08, 5.0, r_top=0.05, n=8)
    p.tube("painted", (mx - 1.1, yr + 3.8, mz), (mx + 1.1, yr + 3.8, mz), 0.04, n=6)
    for sx in (-1, 1):
        p.tube("rope", (mx + sx * 1.0, yr + 3.8, mz), (mx + sx * 1.0, yr + 3.2, mz), 0.008, n=3)
        p.sphere("painted", (mx + sx * 1.0, yr + 2.95, mz), 0.26, n=10)
    p.lathe("bronze", [(0.0, 0.0), (0.14, 0.0), (0.14, 0.3), (0.18, 0.33), (0.0, 0.5)], mx, yr + 5.0, mz, n=10)
    for (dx, dz) in ((-0.5, 0.0), (0.5, 0.0), (0.0, -0.5), (0.0, 0.5)):
        p.tube("rope", (mx, yr + 4.6, mz), (mx + dx * 2.6, yr + 0.05, mz + dz * 2.6), 0.008, n=3)
    port_dress(p, s, pipes=((-1, -1),), vents=1)
    for x in (-3.5, 4.2):
        bollard(p, x, s.oz1 + 1.4)
    return p


def pk_chandlery() -> Piece:
    p, sh = capture(K.trade_shop, "pk_chandlery", PORT, w=8.0, d=9.0, storeys=2, name="Chandlery",
                    source=src(PORT, "pk_chandlery", "PORT_TRADES shopkeepers and assistants gap ('a chandlery or harbour "
                                "shop')"))
    add_mats(p)
    p.types = ["shop", "chandlery"]
    p.family = "chandlery"
    p.io = io(PORT, "shopkeepers and assistants", form="shop",
              inputs=["rope", "chain", "canvas", "pitch", "lamp_oil", "ironmongery"], outputs=["sales", "ship_stores"],
              station="shop_counter")
    s = sh[0]
    y, fy = s.floors[0], s.floors[1]
    rename_room(p, "shop_1", "loft_store")
    # the shop floor: rope coils, chain, an anchor, oilskins on a rack, lanterns, pitch barrels
    rope_coil(p, 2.6, s.z1 - 0.7, y)
    rope_coil(p, 3.3, s.z1 - 1.5, y, r=0.3)
    with p.fitting("chain"):
        for k in range(14):
            a = k * 0.9
            p.mb.add_torus("metal", 0.06, 0.016, n_maj=8, n_min=4, axis="x" if k % 2 else "z",
                           offset=(-0.4 + 0.25 * math.cos(a) * (1 + k / 14), y + 0.04 + 0.02 * (k % 3), s.z1 - 1.2 + 0.25 * math.sin(a)))
        p._collide_box((-0.4, y + 0.08, s.z1 - 1.2), (0.9, 0.16, 0.9), None)
    anchor(p, s.x0 + 0.5, 1.6, y, ry=PI / 2)
    p.rack(s.x1 - 0.35, 0.95, 1.6, 1.9, ry=PI / 2, hangs="oilskin", n=2)     # (the x0 wall is the stair's)
    for x in (-0.6, 0.8, 2.2):
        p.lamp(x, fy - 0.2, 0.0)
    for k in range(3):
        p.barrel(s.x1 - 0.5, s.z0 + 2.2 + k * 0.7, y=y)
    # the loft store: coils, canvas bolts, crates
    rope_coil(p, 1.8, s.z1 - 1.0, fy)
    rope_coil(p, 2.6, s.z1 - 1.0, fy, r=0.3)
    for k in range(4):
        p.mb.add_cylinder("oilskin", 0.18, 0.18, 1.6, n_seg=10, center=(-0.4 + k * 0.38, fy + 0.18, -1.0), rot=K.rot_x(PI / 2))
    p.crates(2.0, -2.2, 3, y=fy, s=0.5)
    # the hoist beam over the front, with block and hook
    hx = s.ox1 - 1.6
    p.box("timber", (hx, s.top - 0.4, s.oz1 + 0.5), (0.2, 0.2, 1.4))
    p.lathe("metal", [(0.0, -0.1), (0.1, -0.08), (0.1, 0.08), (0.0, 0.1)], hx, s.top - 0.62, s.oz1 + 1.05, n=8)
    p.tube("rope", (hx, s.top - 0.7, s.oz1 + 1.05), (hx, y + 2.9, s.oz1 + 1.05), 0.012, n=4)
    p.mb.add_torus("metal", 0.07, 0.015, n_maj=8, n_min=4, axis="x", offset=(hx, y + 2.84, s.oz1 + 1.05))
    # the container store on the right (a shipping container with an end door)
    cx0, cx1, cz0, cz1 = s.ox1 + 0.35, s.ox1 + 2.79, -3.6, 2.4
    tc = 0.08
    p.box("plank", ((cx0 + cx1) / 2, y / 2, (cz0 + cz1) / 2), (cx1 - cx0, y, cz1 - cz0))
    p.rect_walls(cx0 + tc / 2, cz0 + tc / 2, cx1 - tc / 2, cz1 - tc / 2, 2.75, t=tc, role="trim",
                 sides={"front": [Opening(0.0, kind="door", w=1.2, h=2.3, style="iron", inside=1.6)]})
    p.roof_flat(cx0, cz0, cx1, cz1, y + 2.75, t=0.08, parapet=0.0, role="trim")
    for (xx, zz) in ((cx0, cz0), (cx1, cz0), (cx0, cz1), (cx1, cz1)):
        for yy in (0.1, y + 2.75):
            p.box("metal", (xx + (0.08 if xx == cx0 else -0.08), yy, zz + (0.08 if zz == cz0 else -0.08)), (0.18, 0.18, 0.18), collide=False)
    p.shelves(cx1 - 0.3, cz0 + 1.8, 2.4, 0.4, 2.0, ry=-PI / 2, goods="none", n=4)
    rope_coil(p, cx0 + 0.6, cz0 + 0.8, y, r=0.3)
    p.room("container_store", cx0 + tc, cz0 + tc, cx1 - tc, cz1 - tc, y, y + 2.7, fixtures=1)
    port_dress(p, s, pipes=((-1, -1),), vents=1)
    anchor(p, s.ox0 - 0.6, s.oz1 + 0.8, 0.0, ry=0.2, s=1.3)
    return p


def pk_seamens_mess() -> Piece:
    p = port_piece("pk_seamens_mess", "Seamen's mess", "tavern",
                   "PORT_TRADES innkeepers and servers gap ('a harbour tavern or seamen's mess')", types=["tavern", "mess"],
                   family="seamens_mess")
    p.io = io(PORT, "innkeepers and servers", form="mess", inputs=["food", "beer", "water", "coal"],
              outputs=["meals", "drink"], station="galley_range")
    W, D, H = 16.0, 9.0, 3.0
    t = p.style.wall_t
    y = p.ground_slab(-W / 2 - 0.15, -D / 2 - 0.15, W / 2 + 0.15, D / 2 + 0.15)
    p.rect_walls(-W / 2 + t / 2, -D / 2 + t / 2, W / 2 - t / 2, D / 2 - t / 2, H, sides={
        "front": [Opening(-2.0, kind="door", style="banded"), Opening(-6.0, kind="window"), Opening(1.4, kind="window"),
                  Opening(5.2, kind="window")],
        "back": [Opening(-5.5, kind="door"), Opening(2.0, kind="window"), Opening(5.4, kind="window")],
        "left": [Opening(0.0, kind="window")], "right": [Opening(2.4, kind="window")]})
    top = y + H
    crown = p.roof_vault(-W / 2, -D / 2, W / 2, D / 2, top, axis="x", t=0.22)
    ix0, iz0, ix1, iz1 = -W / 2 + t, -D / 2 + t, W / 2 - t, D / 2 - t
    p.room("mess_hall", ix0, iz0, 3.3, iz1, y, top, fixtures=3, lamps=True)
    p.room("galley", 3.6, iz0, ix1, iz1, y, top, fixtures=1)
    # long tables with benches (along z), the serving counter, the galley range, crockery, barrels
    for x in (-5.6, -3.3, 0.6):
        p.table(x, -1.0, 4.4, 0.85, ry=PI / 2)
        for sx in (-1, 1):
            p.bench(x + sx * 0.66, -1.0, 4.4, 0.36, ry=PI / 2)
    p.counter(3.3, -0.4, 4.4, 0.6, 1.05, ry=-PI / 2)
    stove(p, ix1 - 0.5, 0.6, ry=-PI / 2, y=y, w=1.6, flue_top=crown + 0.7)
    with p.fitting("stock pot"):
        p.lathe("metal", [(0.0, 0.0), (0.3, 0.0), (0.32, 0.45), (0.3, 0.46), (0.0, 0.42)], ix1 - 0.45, y + 0.9, 0.2, n=12)
    p.shelves(6.6, iz0 + 0.25, 1.4, 0.4, 1.9, goods="jars", n=5)
    p.table(5.4, 1.7, 1.6, 0.7, ry=0.0)
    for k in range(3):
        p.barrel(4.3 + k * 0.75, iz1 - 0.45, y=y)
    # outside: the anchor by the door, a lantern bracket, a bench
    anchor(p, -3.6, D / 2 + 0.7, 0.0, ry=0.15, s=1.2)
    p.bench(1.4, D / 2 + 0.6, 2.4, 0.4, y=0.0)
    p.box("metal", (-0.9, y + 2.6, D / 2 + 0.25), (0.05, 0.05, 0.5), collide=False)
    p.lathe("bronze", [(0.0, 0.0), (0.12, 0.0), (0.12, 0.25), (0.0, 0.36)], -0.9, y + 2.2, D / 2 + 0.48, n=8)
    for (sx, sz) in ((-1, 1), (1, -1)):
        x = W / 2 + 0.1 if sx > 0 else -W / 2 - 0.1
        z = D / 2 - 0.4 if sz > 0 else -D / 2 + 0.4
        p.tube("metal", (x, 0.05, z), (x, top - 0.1, z), 0.06, n=8)
    for name, x in (("left", -W / 2), ("right", W / 2)):
        p.box("streak", (x - 0.008 if x < 0 else x + 0.008, top - 0.6, 1.6), (0.012, 1.1, 0.5), collide=False)
    return p


def transformer(p: Piece, x, z, y):
    with p.fitting("transformer"):
        p.box("trim", (x, y + 0.1, z), (2.3, 0.2, 1.5))
        p.box("painted", (x, y + 1.3, z), (1.8, 2.2, 1.2))
        for i in range(7):
            for sgn in (-1, 1):
                p.box("metal", (x - 0.75 + i * 0.25, y + 1.25, z + sgn * 0.76), (0.04, 1.7, 0.32), collide=False)
        p.mb.add_cylinder("painted", 0.26, 0.26, 1.4, n_seg=12, center=(x, y + 2.75, z - 0.3), rot=K.rot_z(PI / 2))
        for sx in (-0.5, 0.5):
            p.box("metal", (x + sx, y + 2.5, z - 0.3), (0.08, 0.2, 0.08), collide=False)
        for i in (-0.55, 0.0, 0.55):
            p.lathe("glaze", [(0.09, 0.0), (0.17, 0.04), (0.09, 0.1), (0.16, 0.14), (0.09, 0.2), (0.15, 0.24), (0.08, 0.3),
                              (0.06, 0.48), (0.0, 0.48)], x + i, y + 2.4, z + 0.25, n=12)
            p.tube("bronze", (x + i, y + 2.86, z + 0.25), (x + i, y + 4.3, z + 0.25), 0.035, n=6)
        p.tube("bronze", (x - 0.6, y + 4.3, z + 0.25), (x + 0.6, y + 4.3, z + 0.25), 0.035, n=6)
        p._collide_box((x, y + 1.3, z), (2.3, 2.6, 1.9), None)


def sag_cable(p: Piece, role, a, b, sag, r=0.018, n=8):
    """A sagging cable a->b (a parabola dipping `sag` m at mid-span; the kernel's add_catenary_cable needs manifold3d)."""
    A, B = np.array(a, float), np.array(b, float)
    pts = []
    for i in range(n + 1):
        f = i / n
        q = A + (B - A) * f
        q[1] -= sag * 4 * f * (1 - f)
        pts.append(tuple(float(v) for v in q))
    p.mb.add_polyline_tube(role, pts, r, n_seg=6)


def pk_substation() -> Piece:
    p = port_piece("pk_substation", "Port substation", "power_house",
                   "PORT_TRADES power-house stokers and engineers gap ('a port power house or substation (the tank farm "
                   "holds fuel only)')", types=["power_house", "substation"], family="substation", wealth=0.5)
    p.io = io(PORT, "power-house stokers and engineers", inputs=["power_line", "transformer_oil", "spares"],
              outputs=["power"], station="transformer")
    t = p.style.wall_t
    y = p.ground_slab(-6.2, -4.2, 11.2, 4.2)
    Hh, Ha = 5.0, 3.4
    # the transformer hall: a cart gate to the front, the door into the control room on its right wall
    p.rect_walls(-6.0 + t / 2, -4.0 + t / 2, 6.0 - t / 2, 4.0 - t / 2, Hh, sides={
        "front": [Opening(-1.5, kind="gate", w=3.0, h=3.4, pair=True, style="iron"), Opening(3.2, kind="window"),
                  Opening(-4.6, kind="window")],
        "right": [Opening(1.5, kind="door", style="iron", out=1, approach=2.3, inside=1.8)],
        "left": [Opening(-1.5, kind="window", sill=2.6), Opening(1.5, kind="window", sill=2.6)],
        "back": [Opening(u, kind="window", sill=2.6) for u in (-3.0, 0.0, 3.0)]})
    p.roof_flat(-6.0, -4.0, 6.0, 4.0, y + Hh)
    p.room("transformer_hall", -5.7, -3.7, 5.7, 3.7, y, y + Hh - 0.05, fixtures=3)
    transformer(p, -3.2, -1.4, y)
    transformer(p, 0.9, -1.4, y)
    for x in (-3.2, 0.9):
        p.tube("bronze", (x, y + 4.3, -1.15), (x, y + 4.3, -3.6), 0.035, n=6)
        p.lathe("glaze", [(0.08, 0.0), (0.15, 0.05), (0.08, 0.12), (0.14, 0.17), (0.0, 0.2)], x, y + 4.1, -3.55, n=10)
    with p.fitting("switch panel"):
        p.box("painted", (-5.4, y + 1.1, 1.2), (0.5, 2.2, 2.6))
        for i in range(4):
            for j in range(2):
                p.mb.add_cylinder("glaze", 0.09, 0.09, 0.02, n_seg=10, center=(-5.14, y + 1.5 + j * 0.45, 0.3 + i * 0.6),
                                  rot=K.rot_z(PI / 2))
            p.tube("metal", (-5.15, y + 0.9, 0.3 + i * 0.6), (-4.9, y + 1.05, 0.3 + i * 0.6), 0.02, n=4)
    for k in range(4):
        p.box("metal", (-2.0 + k * 0.62, y + 0.012, 1.4), (0.6, 0.02, 0.5), collide=False)
    # the control room annex (shares the hall's right wall)
    xa0, xa1, za0, za1 = 6.0, 11.0, -4.0, 1.0
    p.rect_walls(5.95, za0 + t / 2, xa1 - t / 2, za1 - t / 2, Ha, skip=("left",), sides={
        "front": [Opening(0.1, kind="door", style="iron")], "right": [Opening(0.0, kind="window")],
        "back": [Opening(0.0, kind="window")]})
    p.roof_flat(xa0, za0, xa1, za1, y + Ha, parapet_sides=("front", "back", "right"))
    p.room("control_room", xa0 + 0.02, za0 + t, xa1 - t, za1 - t, y, y + Ha - 0.05, fixtures=1)
    with p.fitting("control desk"):
        p.box("painted", (9.6, y + 0.45, -3.0), (1.8, 0.9, 0.7))
        p.box("painted", (9.6, y + 1.2, -3.3), (1.8, 0.7, 0.12), rot=K.rot_x(-0.25))
        for i in range(4):
            p.mb.add_cylinder("glaze", 0.1, 0.1, 0.02, n_seg=10, center=(8.95 + i * 0.44, y + 1.25, -3.2),
                              rot=K.rot_x(PI / 2 - 0.25))
    p.bench(9.6, -2.2, 1.4, 0.4)
    p.shelves(10.45, -1.2, 1.2, 0.36, 1.8, ry=-PI / 2, goods="ledgers", n=4)
    # hazard stripes at the gate jambs and along the plinth; roof louvres
    for sx in (-1, 1):
        p.box("hazard", (-1.5 + sx * 1.62, y + 1.7, 4.007), (0.22, 3.4, 0.012), collide=False)
    for (xa, xb) in ((-6.0, -3.06), (0.06, 6.0)):      # the plinth stripe, broken at the gate
        p.box("hazard", ((xa + xb) / 2, y + 0.12, 4.01), (xb - xa, 0.24, 0.012), collide=False)
    for x in (-3.0, 1.2):
        with p.fitting("louvre"):
            p.box("metal", (x, y + Hh + 0.25 + 0.35, 0.5), (1.3, 0.7, 1.3))
            for k in range(4):
                p.box("metal", (x, y + Hh + 0.42 + k * 0.14, 1.17), (1.2, 0.03, 0.08), rot=K.rot_x(0.5), collide=False)
    # the fenced gantry yard behind: two steel masts, a cross-arm, insulator strings, lines away
    gz = -7.0
    p.box("paving", (0.0, 0.03, -6.75), (12.0, 0.06, 5.0), collide=False)
    p.pen(-6.0, -9.2, 6.0, -4.05, h=2.2, y=0.06, gate_side="right", role="metal", skip=("front",))
    for gx in (-3.5, 3.5):
        with p.fitting("gantry mast"):
            for (dx, dz) in ((-0.25, -0.25), (0.25, -0.25), (-0.25, 0.25), (0.25, 0.25)):
                p.box("metal", (gx + dx, 3.5, gz + dz), (0.08, 7.0, 0.08))
            for k in range(6):
                yy = 0.6 + k * 1.15
                p.box("metal", (gx, yy, gz - 0.25), (0.5, 0.04, 0.04), collide=False)
                p.box("metal", (gx, yy, gz + 0.25), (0.5, 0.04, 0.04), collide=False)
                p.box("metal", (gx - 0.25, yy, gz), (0.04, 0.04, 0.5), collide=False)
                p.box("metal", (gx + 0.25, yy, gz), (0.04, 0.04, 0.5), collide=False)
    p.box("metal", (0.0, 6.9, gz), (7.8, 0.25, 0.25))
    for x in (-2.0, 0.0, 2.0):
        p.lathe("glaze", [(0.0, 0.0), (0.05, 0.0)] + [(0.14 if k % 2 else 0.06, -0.08 * (k + 1)) for k in range(8)] + [(0.0, -0.7)],
                x, 6.78, gz, n=10)
        sag_cable(p, "metal", (x, 6.1, gz), (x, 4.25, -4.42), 0.25)
        p.box("metal", (x, 4.25, -4.04), (0.36, 0.36, 0.06), collide=False)
        p.mb.add_lathe("glaze", [(0.0, 0.0), (0.09, 0.0), (0.15, 0.06), (0.09, 0.12), (0.14, 0.18), (0.09, 0.24),
                                 (0.13, 0.3), (0.05, 0.38), (0.0, 0.38)], n_seg=10, rot=K.rot_x(-PI / 2),
                       offset=(x, 4.25, -4.06))
        sag_cable(p, "metal", (x, 6.1, gz), (x, 5.6, -9.4), 0.15)
    p.room("gantry_yard", -6.0, -9.2, 6.0, -4.4, 0.06, 3.0, enclosed=False, fixtures=1)
    return p


def pk_ferry_landing() -> Piece:
    p, sh = capture(K.trade_ferry_stage, "pk_ferry_landing", PORT, w=8.0, d=14.0, deck_y=1.0, name="Ferry landing",
                    source=src(PORT, "pk_ferry_landing", "PORT_TRADES ferrymen gap ('a ferry landing (hbHaven has a small "
                                "landing pontoon, tmPass the liner berth; neither runs a ferry)')"))
    add_mats(p)
    p.types = ["ferry_stage", "ferry_landing"]
    p.io = io(PORT, "ferrymen", form="ferry_stage", inputs=["fares", "coal", "rope"], outputs=["crossing"],
              station="ferry_landing")
    dy = 1.0
    # the waiting shelter on the deck: steel posts, a corrugated lean-to, benches back to back
    lean_to(p, 0.4, -5.6, 3.7, -1.6, dy + 2.6, dy + 3.0, high="back", role="roof", post_role="metal", post_s=0.1)
    for (dx, z) in ((0.0, -3.9), (0.0, -3.3)):
        p.bench(2.05, z, 2.8, 0.4, y=dy, back=True, ry=0.0 if z < -3.5 else PI)
    # the pontoon stage at the sea end, down three steps
    p.stairs(0.0, 7.0 + 4 * 0.28, "-z", 2.4, 0.42, dy)
    p.box("plank", (0.0, 0.36, 9.6), (6.0, 0.12, 3.4))
    for sx in (-1, 1):
        p.box("painted", (sx * 1.9, 0.15, 9.6), (1.6, 0.3, 3.2))
    for k in range(4):
        p.mb.add_torus("rubber", 0.3, 0.1, n_maj=12, n_min=6, axis="z", offset=(-2.4 + k * 1.6, 0.42, 11.38))
    for sx in (-1, 1):
        for zz in (8.4, 10.8):
            p.box("metal", (sx * 2.85, 0.48, zz), (0.12, 0.12, 0.4), collide=False)
    p.room("pontoon_stage", -3.0, 7.9, 3.0, 11.3, 0.42, 2.6, enclosed=False, fixtures=0)
    # tyre fenders along the deck sides, a life ring, the ferry bell, a lamp post
    for sx in (-1, 1):
        for zz in (-4.0, -0.5, 3.0, 6.0):
            p.tube("rope", (sx * 4.05, dy, zz), (sx * 4.12, dy - 0.25, zz), 0.012, n=4)
            p.mb.add_torus("rubber", 0.28, 0.1, n_maj=12, n_min=6, axis="x", offset=(sx * 4.15, dy - 0.48, zz))
    with p.fitting("life ring"):
        p.box("painted", (-3.6, dy + 0.75, 4.5), (0.1, 1.5, 0.1))
        p.mb.add_torus("oilskin", 0.3, 0.06, n_maj=16, n_min=6, axis="x", offset=(-3.53, dy + 1.1, 4.5))
    with p.fitting("ferry bell"):
        p.box("painted", (3.6, dy + 1.2, 6.2), (0.12, 2.4, 0.12))
        p.box("metal", (3.45, dy + 2.3, 6.2), (0.4, 0.06, 0.06))
        p.lathe("bronze", [(0.0, 0.0), (0.18, 0.0), (0.15, 0.07), (0.1, 0.26), (0.0, 0.3)], 3.3, dy + 1.95, 6.2, n=12)
        p.tube("rope", (3.3, dy + 1.95, 6.2), (3.3, dy + 0.9, 6.2), 0.008, n=3)
    p.cyl("metal", -3.6, dy, -1.0, 0.07, 3.4, n=8)
    p.box("metal", (-3.35, dy + 3.4, -1.0), (0.55, 0.05, 0.05), collide=False)
    p.lathe("bronze", [(0.0, 0.0), (0.12, 0.0), (0.12, 0.25), (0.0, 0.36)], -3.1, dy + 3.0, -1.0, n=8)
    s = sh[0]
    p.box("painted", ((s.ox0 + s.ox1) / 2, s.top - 0.3, s.oz1 + 0.005), (s.ox1 - s.ox0 - 0.2, 0.3, 0.012), collide=False)
    return p


# ----------------------------------------------------------------------------------------------------------------------
def build() -> list:
    return [scr_hypertree_rite_altar(), scr_skull_shrine(), scr_talk_good_lodge(), scr_warriors_lodge(), scr_bone_ground(),
            scr_raider_barge_slip(), scr_cookhouse_oven(), scr_slaughter_smoke(), scr_dye_rag_shed(), scr_brew_shed(),
            scr_tannery(), scr_healer_hut(), scr_fish_platform(), scr_barter_mill(),
            pk_hostel(), pk_quay_watch(), pk_chandlery(), pk_seamens_mess(), pk_substation(), pk_ferry_landing()]


NEED_ROOMS = {
    "scr_hypertree_rite_altar": ("keepers_hut", "rite_ground"), "scr_skull_shrine": ("shrine", "forecourt"),
    "scr_talk_good_lodge": ("lodge_hall",), "scr_warriors_lodge": ("lodge", "lookout"),
    "scr_bone_ground": ("keepers_hut", "court"), "scr_raider_barge_slip": ("shed", "loft_store", "slip_head"),
    "scr_cookhouse_oven": ("bakehouse", "roasting_kitchen"), "scr_slaughter_smoke": ("shop", "smokehouse", "slaughter_yard"),
    "scr_dye_rag_shed": ("stock_room", "yard"), "scr_brew_shed": ("brewhouse",), "scr_tannery": ("beam_house", "yard"),
    "scr_healer_hut": ("sick_room",), "scr_fish_platform": ("gutting_shed",),
    "scr_barter_mill": ("mill_hut", "barter_ground", "edge_mill"),
    "pk_hostel": ("common_room", "dormitory"), "pk_quay_watch": ("duty_room", "holding_cell", "lookout_room"),
    "pk_chandlery": ("shop", "loft_store", "container_store"), "pk_seamens_mess": ("mess_hall", "galley"),
    "pk_substation": ("transformer_hall", "control_room", "gantry_yard"), "pk_ferry_landing": ("booth", "pontoon_stage"),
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
                  f"moved {[x if isinstance(x, str) else x.get('name') for x in m.get('laneMoved', [])]} "
                  f"dropped {m.get('laneDropped', [])}")
        sys.exit(0)
    glb, meta = K.write_pack(PACK, ps, title="Trades: Screamers and the Ancient Port", culture="mixed")
    check(ps, meta)
    print(f"{PACK} OK")
