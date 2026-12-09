#!/usr/bin/env python3
"""
godot/tools/trade_goods_t7.py: batch T7 of the trade goods' cargo props: the Sultanate's gold, from the mill's sealed
concentrate to the bullion road (settlements/xanadu/GOLD-PROPS-SCOPE.md section 8, as the owner's answers of 2026-12-07
amend it: no mercury, so no quicksilver flask and no retort-sponge box; the sim's `goldore` is the mill's concentrate;
gold leaf and gold thread are props only, not goods).

Assembled and exported by build_trade_goods_wave.py (`python tools/build_trade_goods_wave.py --only T7`), on T5's and
T6's contract: each prop at its own natural size, centred, standing on y = 0, +Z the front, the three packaging sockets;
no lettering (the seals carry the eight-spoked wheel in relief, not a word).

The goods (core/region/data/xan-tune.js T.goods; the map is godot/krator/item_catalog.gd CANONICAL_TRADE_GOOD_MAP):
  gold     xau_bullion_bar_stack: the assay court's 1 kg bars (solid gold, 19,300 kg/m3: a cast bar of 116 x 52 mm at its
           top, 106 x 42 mm at its foot, 9.9 mm thick, the court's round stamp on its face) laid in three crossed courses
           of twelve on a felt-lined walnut tray with rope handles; the full tray is corded and sealed. Stack mode: a bar
           is the piece. (The table's `gold` was drawn as placer dust in a pouch; placer_gold_pouch stays for placer gold:
           Skywatch's `placer_gold` item draws it, and its rule names `gold` so it is reachable by its own id.)
  goldore  xau_concentrate_sack_sealed: the stamp mill's sorted concentrate (the owner's answer 1: the miners break and
           mill thousands of tonnes at Kold-Lod; what goes down `mine.gold` to Strongwall is this small, heavy, guarded
           load), in a hide-lined double sack, the neck bound and the knot under the mill's red wax seal, a wooden tally
           tag on the cord. Parcels: 50 kg (heavy sulphide and black-sand concentrate packs at about 2,800 kg/m3).

TWINS (cargo props that carry a good another prop draws; each is drawn by its own id with instantiate_cargo):
  xau_bullion_chest_sealed  the bullion road's iron-banded walnut chest, felt-lined, its hasp and both lid straps under
                            the assay court's seals: rated 40 bars (40 kg, what a mule takes two of with its saddle)
  (gold_ore_sack, T5's sack of raw quartz ore, is T5's twin of goldore now: the ore at the adit's tally house)

PROPS (drawn, but not cargo: no good, no amount rule; the owner's answer 3). The goldbeaters' and the weavers' props;
the gold they hold is already counted in the chains that take gold (the brocade's thread, the prayer wheels' gilt).
instantiate_cargo refuses them (nothing says what they hold, and nothing should): place them with instantiate_item_prop.
  xau_gold_leaf_packet_crate  a cedar case, its lid open, of leaf books (25 leaves between tissue in parchment, tied with
                              silk), the top book opened on a leaf
  xau_gold_thread_spool_case  a cedar case, its lid open, of twelve turned spools wound with gilt thread on pegs over felt

Not built (section 8's "only if no existing cargo fits"): the charcoal comes up in `charcoal_bundle` (a split-reed cradle
a mule takes a pair of), and the assay's bone ash is a white powder in `flour_sack`'s plain cotton sack.
"""

from __future__ import annotations

import math

import numpy as np

import build_trade_goods_wave as W

B = W.B
PI = math.pi
TAU = 2.0 * PI
PMB = W.PropMeshBuilder

GOODS = {
    "gold": "xau_bullion_bar_stack",
    "goldore": "xau_concentrate_sack_sealed",
}

TWINS = {
    "xau_bullion_chest_sealed": "gold",
}

# drawn props that hold no sim stock (no good, no rule in cargo_amounts.json)
PROPS = ["xau_gold_leaf_packet_crate", "xau_gold_thread_spool_case"]

SOLIDS = {
    "t7_gold": 19300.0,   # fine gold, cast
}

HOLDS = {
    # prop: (holds_m3, holds_kg), measured off each prop's own inside
    "xau_concentrate_sack_sealed": (0.018, 50.0),   # the inner hide sack, about 0.30 m across and 0.26 m to the bound neck
    "xau_bullion_chest_sealed": (0.003, 40.0),      # the felt well under the lid's cushion, 0.30 x 0.20 x 0.05 m: 40 bars
}

# low or small in life: (longest side, height) limits instead of the cart-bed grid
LONG = {
    "xau_bullion_bar_stack": (0.51, 0.08),   # 36 kg of gold is a tray three bars deep, not a crate
}

# the bar: a cast bar wider at its face (the mould's mouth) than at its foot
BAR_TOP = (0.116, 0.052)
BAR_FOOT = (0.106, 0.042)
BAR_H = 0.0099
STAMP_R, STAMP_H = 0.012, 0.0004


# ---------------------------------------------------------------- surfaces
def tiles(surf, noise) -> None:
    grain = noise["grain"]
    surf("t7_gold", "#E8B83C", 0.30, "metal.gold", metal=True, met=0.80, tint=0.85, nrm=0.8)
    surf("t7_gold_stamp", "#D8A436", 0.42, "metal.gold.sheet.beaten", metal=True, met=0.78, tint=0.85, nrm=1.6)
    surf("t7_walnut", "#4E3322", 0.62, "wood.timber", h=grain, tint=0.75)
    surf("t7_cedar", "#94603C", 0.64, "wood.timber", h=grain, tint=0.70)
    surf("t7_felt_crimson", "#7A1E1C", 0.90, "cloth.felt", tint=0.70, nrm=1.6)
    surf("t7_iron", "#3E4246", 0.50, "metal.iron.pitted", metal=True, met=0.85, tint=0.45, nrm=2.0)
    surf("t7_wax_red", "#9C1E16", 0.36, "wax.candle", tint=0.80, nrm=0.8)
    surf("t7_cord_silk", "#B23A26", 0.55, "cloth.silk", tint=0.75, nrm=1.0)
    surf("t7_rope", "#B49A66", 0.84, "fibre.rope.twist", tint=0.55, nrm=2.6)
    surf("t7_hide", "#7A5638", 0.72, "hide.leather033c", tint=0.55, nrm=2.0)
    surf("t7_sack_hide", "#5E4029", 0.70, "hide.leather033c", tint=0.70, nrm=2.2)
    surf("t7_burlap", "#7E6A48", 0.88, "cloth.weave.burlap", tint=0.75, nrm=2.4)
    surf("t7_tag_wood", "#B08A5C", 0.70, "wood.timber", h=grain, tint=0.65)
    surf("t7_parchment", "#D9C79E", 0.78, "paper.parchment", tint=0.55, nrm=1.0)
    surf("t7_tissue", "#E8DCC2", 0.80, "paper.parchment", tint=0.75, nrm=0.6)
    surf("t7_leaf", "#F0C24C", 0.26, "metal.gilt.leaf", metal=True, met=0.78, tint=0.88, nrm=0.6)
    surf("t7_gold_thread", "#E2B448", 0.34, "cloth.silk.golden_cable", metal=True, met=0.72, tint=0.85, nrm=1.8)
    surf("t7_spool_wood", "#A87A4C", 0.60, "wood.timber", h=grain, tint=0.65)
    surf("t7_brass", "#B08A3E", 0.36, "metal.brass.burnished", metal=True, met=0.90, tint=0.50)


# ---------------------------------------------------------------- helpers
def _rot(axis: str, a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    if axis == "x":
        return np.array([[1, 0, 0], [0, c, -s], [0, s, c]], np.float32)
    if axis == "y":
        return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]], np.float32)
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]], np.float32)


def _sk(m, top=None, fy=0.45, tie=None):
    lo, hi = W._bounds(m)
    H = float(hi[1] - lo[1])
    tx, tz = top if top else (0.0, 0.0)
    tie = tie or (0.3 * float(hi[0]), float(lo[1]) + 0.3 * H, float(hi[2]))

    def fn(_wdh):
        return W._socks((0.0, float(lo[1]) + fy * H, float(hi[2])), (tx, float(hi[1]), tz), tie)
    return fn


def _parcel(props, name, m, fn):
    wdh, sk, _ = W._natural(m, fn)
    props.append((name, wdh, m, sk))


def _wheel(m, tile, cx, cy, cz, r, axis="y", t=0.003):
    """the eight-spoked wheel in relief: rim, hub and spokes, facing up (axis y) or forward (axis z)"""
    if axis == "y":
        m.add_torus(tile, r, t * 0.8, n_maj=16, n_min=3, offset=(cx, cy, cz))
        m.add_cylinder(tile, r * 0.22, r * 0.22, t, n_seg=8, center=(cx, cy, cz))
        for k in range(8):
            a = k * TAU / 8.0
            m.add_box(tile, (r * 0.9, t, t * 1.2), center=(cx + 0.5 * r * math.cos(a), cy, cz + 0.5 * r * math.sin(a)), rot=_rot("y", -a))
    else:
        m.add_torus(tile, r, t * 0.8, n_maj=16, n_min=3, axis="z", offset=(cx, cy, cz))
        m.add_cylinder(tile, r * 0.22, r * 0.22, t, n_seg=8, axis="z", center=(cx, cy, cz))
        for k in range(8):
            a = k * TAU / 8.0
            m.add_box(tile, (r * 0.9, t * 1.2, t), center=(cx + 0.5 * r * math.cos(a), cy + 0.5 * r * math.sin(a), cz), rot=_rot("z", a))


def _seal(m, x, y, z, r=0.016, axis="y"):
    """a blob of red sealing wax with the wheel pressed in it"""
    if axis == "y":
        m.add_cylinder("t7_wax_red", r, r * 0.92, 0.006, n_seg=12, center=(x, y + 0.003, z))
        _wheel(m, "t7_wax_red", x, y + 0.0065, z, r * 0.62, t=0.0016)
    else:
        m.add_cylinder("t7_wax_red", r, r * 0.92, 0.006, n_seg=12, axis="z", center=(x, y, z + 0.003))
        _wheel(m, "t7_wax_red", x, y, z + 0.0065, r * 0.62, axis="z", t=0.0016)


def bar_kg() -> float:
    """one bar's mass (its mesh's volume x fine gold): the stack writes the same from the piece it builds"""
    p = PMB("bar")
    _bar(p)
    return W._volume(p) * SOLIDS["t7_gold"]


def _bar(p) -> None:
    p.add_trapezoid_prism("t7_gold", BAR_FOOT, BAR_TOP, BAR_H, center=(0.0, BAR_H * 0.5, 0.0))
    p.add_cylinder("t7_gold_stamp", STAMP_R, STAMP_R, STAMP_H, n_seg=8, center=(0.0, BAR_H + STAMP_H * 0.5 - 1e-5, 0.0))


# ---------------------------------------------------------------- the props
def _bullion_stack(stacks) -> None:
    # stack: a walnut tray (floor, felt lining, rails, end cleats with rope handles, iron corner straps) is the base; a
    # 1 kg bar is the piece; three courses of twelve, the middle one crossed, back row first in each course
    st = W.Stack("xau_bullion_bar_stack", n_variants=1, solid="t7_gold")
    IX, IZ = 0.364, 0.244       # the tray's inside
    t, fl, felt, rail = 0.016, 0.016, 0.004, 0.034
    b = st.base
    b.add_box("t7_walnut", (IX + 2 * t, fl, IZ + 2 * t), center=(0.0, fl * 0.5, 0.0))
    b.add_box("t7_felt_crimson", (IX, felt, IZ), center=(0.0, fl + felt * 0.5, 0.0))
    for s in (-1.0, 1.0):
        b.add_box("t7_walnut", (IX + 2 * t, rail, t), center=(0.0, fl + rail * 0.5, s * (IZ + t) * 0.5))
        b.add_box("t7_walnut", (t, rail, IZ), center=(s * (IX + t) * 0.5, fl + rail * 0.5, 0.0))
        # the end cleat and its rope handle
        b.add_box("t7_walnut", (0.022, 0.026, 0.14), center=(s * (IX * 0.5 + t + 0.011), 0.024, 0.0))
        ex = s * (IX * 0.5 + t + 0.022)
        b.add_polyline_tube("t7_rope", [(ex, 0.026, -0.045), (ex + s * 0.020, 0.026, -0.030), (ex + s * 0.026, 0.026, 0.0),
                                        (ex + s * 0.020, 0.026, 0.030), (ex, 0.026, 0.045)], 0.006, n_seg=6)
        for sz in (-1.0, 1.0):
            # iron corner straps over the rail ends
            b.add_box("t7_iron", (0.05, 0.020, 0.004), center=(s * (IX * 0.5 + t - 0.025), fl + rail - 0.012, sz * (IZ * 0.5 + t + 0.002)))
            b.add_box("t7_iron", (0.004, 0.020, 0.05), center=(s * (IX * 0.5 + t + 0.002), fl + rail - 0.012, sz * (IZ * 0.5 + t - 0.025)))
    _bar(st.pieces[0])
    y0 = fl + felt
    for course in range(3):
        y = y0 + course * BAR_H
        if course % 2 == 0:
            for z in (-0.09, -0.03, 0.03, 0.09):
                for x in (-0.12, 0.0, 0.12):
                    st.slot(x, y, z, 0.0, 0)
        else:
            for z in (-0.06, 0.06):
                for x in (-0.145, -0.087, -0.029, 0.029, 0.087, 0.145):
                    st.slot(x, y, z, 0.5 * PI, 0)
    # the full tray only: two silk cords over the top course, knotted under the assay court's seal
    top = y0 + 3 * BAR_H + STAMP_H + 0.002
    e = st.extras
    for z in (-0.06, 0.06):
        e.add_tube("t7_cord_silk", (-IX * 0.5 - t, top - 0.004, z), (IX * 0.5 + t, top - 0.004, z), 0.0025, n_seg=5)
    e.add_tube("t7_cord_silk", (0.0, top - 0.003, -0.06), (0.0, top - 0.003, 0.06), 0.0025, n_seg=5)
    _seal(e, 0.0, top - 0.002, 0.0, r=0.018)
    stacks.append((st, lambda w: W._socks((0.0, 0.03, w[1] / 2), (0.0, w[2], 0.0), (0.3 * w[0], 0.03, w[1] / 2))))


def _bullion_chest(props) -> None:
    # a small, heavy walnut chest on two runners: three iron bands round it, iron corners, two drop handles, a hasp and
    # staple at the front, and the assay court's seals: one on a cord through the hasp, two on the lid straps
    m = PMB("xau_bullion_chest_sealed")
    W_, D_, H_ = 0.36, 0.26, 0.20
    lid = 0.05
    m.add_box("t7_walnut", (W_ - 0.02, 0.02, 0.04), center=(0.0, 0.01, -D_ * 0.32))
    m.add_box("t7_walnut", (W_ - 0.02, 0.02, 0.04), center=(0.0, 0.01, D_ * 0.32))
    y0 = 0.02
    m.add_box("t7_walnut", (W_, H_ - lid, D_), center=(0.0, y0 + (H_ - lid) * 0.5, 0.0))
    # the lid: a shallow coped lid, a hair proud of the body
    m.add_trapezoid_prism("t7_walnut", (W_ + 0.008, D_ + 0.008), (W_ - 0.02, D_ - 0.05), lid, center=(0.0, y0 + H_ - lid * 0.5 + 0.002, 0.0))
    yt = y0 + H_ + 0.002
    for x in (-0.12, 0.0, 0.12):
        # a band down the front, under the body, up the back, and over the lid
        m.add_box("t7_iron", (0.022, H_ - lid, 0.004), center=(x, y0 + (H_ - lid) * 0.5, D_ * 0.5 + 0.002))
        m.add_box("t7_iron", (0.022, H_ - lid, 0.004), center=(x, y0 + (H_ - lid) * 0.5, -D_ * 0.5 - 0.002))
        m.add_box("t7_iron", (0.022, 0.004, D_ - 0.046), center=(x, yt + 0.001, 0.0))
        for s in (-1.0, 1.0):
            m.add_box("t7_iron", (0.022, lid * 1.06, 0.004), center=(x, y0 + H_ - lid * 0.5 + 0.002, s * (D_ * 0.5 - 0.004)),
                      rot=_rot("x", -s * 0.42))
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("t7_iron", (0.006, H_ - lid, 0.04), center=(sx * (W_ * 0.5 + 0.002), y0 + (H_ - lid) * 0.5, sz * (D_ * 0.5 - 0.02)))
        # the drop handle on each end
        m.add_torus("t7_iron", 0.035, 0.005, n_maj=10, n_min=4, axis="x", arc0=PI, arc1=TAU,
                    offset=(sx * (W_ * 0.5 + 0.012), y0 + H_ - lid - 0.03, 0.0))
        m.add_cylinder("t7_iron", 0.010, 0.010, 0.012, n_seg=8, axis="x", center=(sx * (W_ * 0.5 + 0.006), y0 + H_ - lid - 0.03, 0.0))
    # the hasp and staple at the front, the cord through the staple and its seal
    zf = D_ * 0.5 + 0.004
    m.add_box("t7_iron", (0.036, 0.075, 0.006), center=(0.0, y0 + H_ - lid - 0.012, zf + 0.002))
    m.add_torus("t7_iron", 0.010, 0.003, n_maj=8, n_min=3, axis="x", offset=(0.0, y0 + H_ - lid - 0.042, zf + 0.010))
    m.add_tube("t7_cord_silk", (-0.03, y0 + H_ - lid - 0.05, zf + 0.012), (0.03, y0 + H_ - lid - 0.05, zf + 0.012), 0.0025, n_seg=5)
    _seal(m, 0.0, y0 + H_ - lid - 0.085, zf + 0.006, r=0.018, axis="z")
    m.add_tube("t7_cord_silk", (0.0, y0 + H_ - lid - 0.05, zf + 0.012), (0.0, y0 + H_ - lid - 0.075, zf + 0.010), 0.0022, n_seg=5)
    # the lid straps' two seals on the lid's top
    for x in (-0.12, 0.12):
        _seal(m, x, yt + 0.003, 0.0, r=0.014)
    _parcel(props, "xau_bullion_chest_sealed", m, _sk(m, top=(0.0, -0.06), fy=0.40, tie=(0.10, 0.08, D_ * 0.5 + 0.004)))


def _concentrate_sack(props) -> None:
    # a squat, heavy rawhide sack slumped under its weight (concentrate goes in hide: it would sift through cloth), the
    # seam laced up one side, the neck bound three turns and knotted, the knot under the mill's red wax seal, a wooden
    # tally tag on the cord, a burlap patch where it was mended
    m = PMB("xau_concentrate_sack_sealed")
    prof = [(0.0, 0.0), (0.13, 0.0), (0.162, 0.018), (0.172, 0.06), (0.166, 0.12), (0.14, 0.175), (0.095, 0.215),
            (0.048, 0.238), (0.036, 0.25)]
    m.add_lathe("t7_sack_hide", prof, n_seg=18, scale_xz=(1.0, 0.86),
                lobe_fn=lambda th, y: 1.0 + 0.05 * math.sin(3.0 * th + 0.7) * math.sin(PI * min(1.0, y / 0.2)))
    # the hide inner's lip turned out over the burlap, and the gathered mouth above the binding
    m.add_cylinder("t7_hide", 0.040, 0.034, 0.02, n_seg=10, center=(0.0, 0.252, 0.0))
    m.add_ellipsoid("t7_hide", (0.045, 0.030, 0.040), center=(0.0, 0.282, 0.0), n_seg=10, n_rings=5, wobble_seed=7101, wobble_amp=0.18)
    for k in range(3):
        m.add_torus("t7_rope", 0.039 - 0.001 * k, 0.0045, n_maj=12, n_min=4, offset=(0.0, 0.246 + 0.008 * k, 0.0))
    # the knot at the front of the neck and its seal; the tally tag on a cord below it
    m.add_ellipsoid("t7_rope", (0.012, 0.010, 0.010), center=(0.0, 0.254, 0.043), n_seg=8, n_rings=4)
    _seal(m, 0.0, 0.254, 0.048, r=0.016, axis="z")
    m.add_tube("t7_rope", (0.010, 0.250, 0.046), (0.03, 0.205, 0.090), 0.0025, n_seg=5)
    m.add_box("t7_tag_wood", (0.034, 0.05, 0.008), center=(0.034, 0.18, 0.098), rot=_rot("x", -0.45))
    # the laced seam down the left side, and a patch where it was mended (the sack goes up and down the valley)
    for k in range(6):
        y = 0.03 + 0.03 * k
        r = 0.168 if y < 0.13 else 0.16 - 0.4 * (y - 0.13)
        m.add_box("t7_rope", (0.006, 0.004, 0.026), center=(-r - 0.001, y, 0.0), rot=_rot("x", 0.5 if k % 2 else -0.5))
    m.add_box("t7_burlap", (0.07, 0.06, 0.006), center=(0.07, 0.08, 0.135), rot=_rot("y", 0.45))
    _parcel(props, "xau_concentrate_sack_sealed", m, _sk(m, top=(0.0, 0.0), fy=0.35, tie=(0.034, 0.18, 0.10)))


def _open_case(m, w, d, h, lid_a=1.95):
    """a cedar case with brass corners, its lid hinged at the back and stood open (lid_a from shut), the wheel inlaid in
    gilt inside the lid; returns the inside floor's height"""
    t, fl = 0.012, 0.012
    m.add_box("t7_cedar", (w, fl, d), center=(0.0, fl * 0.5, 0.0))
    for s in (-1.0, 1.0):
        m.add_box("t7_cedar", (w, h - fl, t), center=(0.0, fl + (h - fl) * 0.5, s * (d - t) * 0.5))
        m.add_box("t7_cedar", (t, h - fl, d - 2 * t), center=(s * (w - t) * 0.5, fl + (h - fl) * 0.5, 0.0))
        for sz in (-1.0, 1.0):
            m.add_box("t7_brass", (0.03, 0.02, 0.003), center=(s * (w * 0.5 - 0.015), h - 0.01, sz * (d * 0.5 + 0.0015)))
    # the lid: a board and its rim, hinged at the top of the back wall
    lid = PMB("lid")
    lt = 0.014
    lid.add_box("t7_cedar", (w, lt, d), center=(0.0, lt * 0.5, d * 0.5))
    lid.add_box("t7_cedar", (w - 0.04, 0.004, d - 0.04), center=(0.0, -0.002, d * 0.5))
    _wheel(lid, "t7_brass", 0.0, -0.0045, d * 0.5, min(w, d) * 0.22, t=0.0025)
    rot = _rot("x", -lid_a)
    W._copy_into(m, lid, rot=rot, offset=(0.0, h, -d * 0.5))
    for x in (-w * 0.3, w * 0.3):
        m.add_cylinder("t7_brass", 0.006, 0.006, 0.04, n_seg=6, axis="x", center=(x, h, -d * 0.5 - 0.002))
    return fl


def _case_sk(m, w, d, h):
    """an open case's sockets: the emblem on the front wall, the seal on the back wall's rim, the tie at the front corner"""
    zf = d * 0.5

    def fn(_wdh):
        return W._socks((0.0, h * 0.5, zf), (w * 0.28, h, -zf + 0.006), (w * 0.36, h * 0.4, zf))
    return fn


def _leaf_crate(props) -> None:
    # gold leaf books in parchment wrappers, tied with silk, in a cedar case: six piles of five, the front right pile's
    # top book opened on its leaf; a strip of tissue across the back
    m = PMB("xau_gold_leaf_packet_crate")
    w, d, h = 0.36, 0.26, 0.11
    fl = _open_case(m, w, d, h)
    bw, bt = 0.088, 0.012
    for i, x in enumerate((-0.11, 0.0, 0.11)):
        for j, z in enumerate((-0.055, 0.055)):
            n = 5 if (i, j) != (2, 1) else 4
            for k in range(n):
                y = fl + 0.002 + k * bt
                m.add_box("t7_parchment", (bw, bt * 0.92, bw), center=(x, y + bt * 0.46, z), rot=_rot("y", 0.03 * ((k * 7 + i) % 3 - 1)))
            m.add_box("t7_cord_silk", (0.006, n * bt + 0.002, bw + 0.004), center=(x, fl + 0.002 + n * bt * 0.5, z))
            if (i, j) == (2, 1):
                # the opened book: the tissue folded back and the leaf on it, square and bright
                y = fl + 0.002 + n * bt
                m.add_box("t7_tissue", (bw, 0.002, bw), center=(x, y + 0.001, z))
                m.add_box("t7_leaf", (0.080, 0.0008, 0.080), center=(x, y + 0.0024, z))
                m.add_box("t7_tissue", (bw, 0.002, bw * 0.5), center=(x, y + 0.012, z - bw * 0.40), rot=_rot("x", 0.9))
    _parcel(props, "xau_gold_leaf_packet_crate", m, _case_sk(m, w, d, h))


def _thread_case(props) -> None:
    # twelve turned spools wound with gilt thread, standing on pegs in a felt-lined cedar case; one spool lies on the
    # felt with its end unwound across the front
    m = PMB("xau_gold_thread_spool_case")
    w, d, h = 0.40, 0.28, 0.10
    fl = _open_case(m, w, d, h)
    m.add_box("t7_felt_crimson", (w - 0.03, 0.006, d - 0.03), center=(0.0, fl + 0.003, 0.0))
    spool = [(0.0, 0.0), (0.030, 0.0), (0.030, 0.008), (0.016, 0.010), (0.016, 0.066), (0.030, 0.068), (0.030, 0.076), (0.0, 0.076)]
    y = fl + 0.006
    k = 0
    for j, z in enumerate((-0.085, 0.0, 0.085)):
        for i, x in enumerate((-0.135, -0.045, 0.045, 0.135)):
            if (i, j) == (3, 2):
                continue
            m.add_lathe("t7_spool_wood", spool, n_seg=10, offset=(x, y, z))
            m.add_cylinder("t7_gold_thread", 0.025, 0.025, 0.054, n_seg=10, center=(x, y + 0.038, z))
            k += 1
    # the twelfth spool on its side at the front right, its thread run out over the case's front wall
    x, z = 0.135, 0.085
    m.add_lathe("t7_spool_wood", spool, n_seg=10, axis="x", offset=(x - 0.038, y + 0.030, z))
    m.add_cylinder("t7_gold_thread", 0.024, 0.024, 0.054, n_seg=10, axis="x", center=(x, y + 0.030, z))
    m.add_polyline_tube("t7_gold_thread", [(x - 0.01, y + 0.054, z), (0.07, y + 0.05, d * 0.5 - 0.004), (0.02, h + 0.003, d * 0.5),
                                           (-0.02, h - 0.03, d * 0.5 + 0.004)], 0.0012, n_seg=4)
    _parcel(props, "xau_gold_thread_spool_case", m, _case_sk(m, w, d, h))


def build(props, stacks, storages):
    _bullion_stack(stacks)
    _bullion_chest(props)
    _concentrate_sack(props)
    _leaf_crate(props)
    _thread_case(props)
