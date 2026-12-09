#!/usr/bin/env python3
"""
godot/tools/trade_goods_t6.py: batch T6 of the trade goods' cargo props: the Rift war's cargo
(settlements/marches/RIFT-WAR-PROPS-SCOPE.md sections 2.5 and 3.6).

Assembled and exported by build_trade_goods_wave.py (`python tools/build_trade_goods_wave.py --only T6`), on T5's
contract: each prop at its own natural size, centred, standing on y = 0, +Z the front, the three packaging sockets; no
lettering (the powder keg's head carries the eight-spoked wheel in relief, not a word).

The goods (the region sim's own ids, core/region/data/xan-tune.js T.goods):
  tools   plunder_iron_tools_bundle: iron and steel tools rolled in a rawhide wrap and lashed for the back or a pack
          saddle: hoe and mattock blades, a sickle, an axe head on its haft, an adze and a saw. What a Lizardmen raid
          carries off from the Marches (LORE.md 6.20: they raid for livestock, tools and valuables); also any parcel of
          tools the sim moves.
  powder  xw_powder_keg: the Sultanate's field powder keg, coopered oak in copper hoops (nothing ferrous: sparks), a
          crimson-lacquered head with the wheel in relief, the bung under a leather cap, a rope sling. The forts' powder
          (xan-tune T.diet.fort: 2 kg a head a year; the big corned_gunpowder_hazard_keg stays the trade's `gunpowder`).

TWINS (cargo props that carry a good another prop draws; each is drawn by its own id with instantiate_cargo):
  xw_round_shot_stack  round shot for the field guns: a timber shot tray and cast-iron balls in a pyramid (stack: a ball is
                       the piece, about 2.7 kg, a six-pounder's; the good is `iron`, the solid cast iron)
  xw_arrow_sheaf       a sheaf of 36 war arrows, cane shafts, iron bodkins, grey fletching with one dyed cock feather, bound
                       at two waists (parcels: about 2.5 kg, one `weapons` unit)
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
    "tools": "plunder_iron_tools_bundle",
    "powder": "xw_powder_keg",
}

TWINS = {
    "xw_round_shot_stack": "iron",
    "xw_arrow_sheaf": "weapons",
}

SOLIDS = {
    "t6_castiron": 7100.0,   # cast-iron round shot
}

HOLDS = {
    # prop: (holds_m3, holds_kg), measured off each prop's own inside
    "plunder_iron_tools_bundle": (0.010, 25.0),   # the roll's core, 0.17 m across and 0.36 m long (0.008 m3) and the tools out of its ends, tools packed in their hafts
    "xw_powder_keg": (0.021, 25.0),               # the keg's bore: 0.30 m across, 0.30 m deep (about 20 kg of corned powder)
    "xw_arrow_sheaf": (0.006, 2.5),               # 36 arrows of about 70 g: one `weapons` unit
}

# a good long in life: (longest side, height) limits instead of the cart-bed grid
LONG = {
    "xw_arrow_sheaf": (0.86, 0.14),
}


# ---------------------------------------------------------------- surfaces
def tiles(surf, noise) -> None:
    grain = noise["grain"]
    surf("t6_rawhide", "#8A6440", 0.72, "hide.leather033c", tint=0.55, nrm=2.2)
    surf("t6_rawhide_thong", "#6B4528", 0.70, "leather.cuir_bouilli", tint=0.60, nrm=1.8)
    surf("t6_tool_iron", "#4C5156", 0.46, "metal.iron.pitted", metal=True, met=0.85, tint=0.45, nrm=2.0)
    surf("t6_tool_edge", "#9AA0A4", 0.30, "metal.steel.hammered", metal=True, met=0.92, tint=0.40, nrm=1.2)
    surf("t6_haft_ash", "#A88458", 0.66, "wood.timber", h=grain, tint=0.70)
    surf("t6_keg_oak", "#6A4024", 0.62, "wood.carved.reddish", h=grain, tint=0.75)
    surf("t6_copper_hoop", "#A8613A", 0.38, "metal.copper.mantra", metal=True, met=0.90, tint=0.55)
    surf("t6_lacquer_head", "#8E1C18", 0.18, "wood.lacquer.crimson", tint=0.72, nrm=0.8)
    surf("t6_gilt", "#D2A645", 0.30, "metal.gilt.leaf", metal=True, met=0.92, tint=0.65, nrm=1.0)
    surf("t6_cap_leather", "#4E3220", 0.64, "leather.buckskin", tint=0.70)
    surf("t6_sling_rope", "#B49A66", 0.84, "fibre.rope.twist", tint=0.55, nrm=2.6)
    surf("t6_shot_iron", "#2E3033", 0.58, "metal.iron.pitted", metal=True, met=0.80, tint=0.40, nrm=2.4)
    surf("t6_tray_wood", "#7C5634", 0.70, "wood.timber", h=grain, tint=0.70)
    surf("t6_cane", "#C7AE72", 0.56, "fibre.cane", tint=0.55, nrm=1.4)
    surf("t6_fletch_grey", "#8E8A82", 0.82, "feather.flight", tint=0.45, nrm=1.4)
    surf("t6_fletch_violet", "#5B2A8C", 0.80, "feather.flight", tint=0.75, nrm=1.4)
    surf("t6_bodkin", "#5A5F64", 0.40, "metal.steel.hammered", metal=True, met=0.88, tint=0.50, nrm=1.0)
    surf("t6_tie_linen", "#D8CBAE", 0.84, "cloth.linen.sea", tint=0.65)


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


# ---------------------------------------------------------------- the props
def _tools_bundle(props) -> None:
    # a rawhide roll along x, lashed at two waists with a carrying loop over the top; the tools it holds show at the ends
    # and over its back: an axe on its haft, a mattock blade, a hoe blade, a sickle, an adze and a saw
    m = PMB("plunder_iron_tools_bundle")
    R, L, yc = 0.085, 0.36, 0.092
    m.add_cylinder("t6_rawhide", R, R * 0.96, L, n_seg=14, axis="x", center=(0.0, yc, 0.0), scale_xz=(1.0, 0.86))
    # the wrap's loose flap lying over the front, and the roll's frayed ends
    m.add_box("t6_rawhide", (L * 0.86, 0.010, 0.11), center=(0.0, yc + 0.035, R * 0.80), rot=_rot("x", 0.75))
    for sx in (-1.0, 1.0):
        m.add_torus("t6_rawhide", R * 0.96, 0.008, n_maj=14, n_min=4, axis="x", scale_xz=(1.0, 0.86), offset=(sx * L * 0.5, yc, 0.0))
    # two lashings and the loop between them
    for x in (-0.13, 0.13):
        m.add_torus("t6_rawhide_thong", R + 0.006, 0.007, n_maj=16, n_min=4, axis="x", scale_xz=(1.0, 0.86), offset=(x, yc, 0.0))
    m.add_torus("t6_rawhide_thong", 0.13, 0.008, n_maj=14, n_min=4, axis="z", arc0=0.0, arc1=PI, offset=(0.0, yc + R * 0.8, 0.0))
    # the axe: its haft out of the right end, the head beyond
    m.add_cylinder("t6_haft_ash", 0.014, 0.016, 0.16, n_seg=8, axis="x", center=(L * 0.5 + 0.02, yc + 0.02, -0.02))
    m.add_box("t6_tool_iron", (0.05, 0.11, 0.024), center=(L * 0.5 + 0.085, yc + 0.03, -0.02))
    m.add_box("t6_tool_edge", (0.012, 0.13, 0.026), center=(L * 0.5 + 0.112, yc + 0.03, -0.02))
    # the mattock blade and the hoe blade stood out of the left end
    m.add_box("t6_tool_iron", (0.13, 0.06, 0.012), center=(-L * 0.5 - 0.02, yc + 0.03, 0.03), rot=_rot("z", 0.35))
    m.add_box("t6_tool_edge", (0.014, 0.064, 0.014), center=(-L * 0.5 - 0.085, yc + 0.012, 0.03), rot=_rot("z", 0.35))
    m.add_box("t6_tool_iron", (0.012, 0.10, 0.12), center=(-L * 0.5 - 0.02, yc - 0.005, -0.04))
    # the sickle over the roll's back, the adze and the saw beside it
    m.add_torus("t6_tool_edge", 0.085, 0.006, n_maj=14, n_min=4, axis="y", arc0=0.2, arc1=PI * 1.15,
                scale_xz=(1.0, 0.7), offset=(-0.06, yc + R * 0.86 + 0.004, -0.01))
    m.add_cylinder("t6_haft_ash", 0.010, 0.012, 0.11, n_seg=6, axis="x", center=(-0.06 + 0.13, yc + R * 0.86 + 0.004, -0.06))
    m.add_cylinder("t6_haft_ash", 0.012, 0.012, 0.20, n_seg=6, axis="x", center=(0.04, yc + R * 0.80, 0.045))
    m.add_box("t6_tool_iron", (0.03, 0.022, 0.07), center=(0.15, yc + R * 0.80, 0.07))
    m.add_box("t6_tool_iron", (0.26, 0.004, 0.06), center=(0.02, yc + R * 0.86 + 0.01, -0.05), rot=_rot("x", -0.35))
    _parcel(props, "plunder_iron_tools_bundle", m, _sk(m, top=(0.0, 0.0), fy=0.45))


def _powder_keg(props) -> None:
    # a small coopered field keg on its end: oak staves, four copper hoops, the head lacquered crimson with the wheel in
    # gilt relief (eight spokes), the bung under a tied leather cap, a rope sling through two copper ears
    m = PMB("xw_powder_keg")
    rm, re_, H = 0.170, 0.150, 0.36
    W._keg(m, "t6_keg_oak", rm, re_, H, n=20)
    for y in (0.025, 0.11, H - 0.11, H - 0.025):
        r = W._keg_r(rm, re_, H, y)
        m.add_torus("t6_copper_hoop", r + 0.003, 0.006, n_maj=22, n_min=4, offset=(0.0, y, 0.0))
    m.add_cylinder("t6_lacquer_head", re_ * 0.92, re_ * 0.92, 0.006, n_seg=20, center=(0.0, H - 0.009, 0.0))
    # the wheel: hub, rim and eight spokes in gilt relief
    m.add_torus("t6_gilt", 0.075, 0.005, n_maj=20, n_min=4, offset=(0.0, H - 0.004, 0.0))
    m.add_cylinder("t6_gilt", 0.016, 0.016, 0.008, n_seg=10, center=(0.0, H - 0.002, 0.0))
    for k in range(8):
        a = k * TAU / 8.0
        m.add_box("t6_gilt", (0.060, 0.006, 0.008), center=(0.045 * math.cos(a), H - 0.003, 0.045 * math.sin(a)), rot=_rot("y", -a))
    # the bung on the belly, capped in leather and tied
    m.add_ellipsoid("t6_cap_leather", (0.032, 0.032, 0.014), center=(0.0, H * 0.5, rm + 0.004), n_seg=10, n_rings=4,
                    rot=_rot("x", PI * 0.5))
    m.add_torus("t6_sling_rope", 0.026, 0.004, n_maj=10, n_min=3, axis="z", offset=(0.0, H * 0.5, rm + 0.006))
    # the ears and the sling over the head
    for sx in (-1.0, 1.0):
        r = W._keg_r(rm, re_, H, H - 0.06)
        m.add_torus("t6_copper_hoop", 0.016, 0.004, n_maj=10, n_min=3, axis="z", offset=(sx * (r + 0.006), H - 0.06, 0.0))
    m.add_torus("t6_sling_rope", re_ + 0.012, 0.006, n_maj=18, n_min=4, axis="z", arc0=0.0, arc1=PI, scale_xz=(1.0, 0.45),
                offset=(0.0, H - 0.06, 0.0))
    _parcel(props, "xw_powder_keg", m, _sk(m, top=(0.0, 0.10), fy=0.30, tie=(0.10, 0.14, 0.17)))


def _round_shot(stacks) -> None:
    # stack: a timber shot tray (floor, four rails, a lifting cleat at each end) is the base; a cast-iron ball is the piece
    # (r 0.045 m: 0.38 L, about 2.7 kg); a pyramid of 3 x 3, 2 x 2 and 1, the bottom course first
    st = W.Stack("xw_round_shot_stack", n_variants=1, solid="t6_castiron")
    r, gap = 0.045, 0.002
    d = 2.0 * r + gap
    inner = 3.0 * d
    t, rail = 0.018, 0.03
    b = st.base
    b.add_box("t6_tray_wood", (inner + 2 * t, 0.022, inner + 2 * t), center=(0.0, 0.011, 0.0))
    for sz in (-1.0, 1.0):
        b.add_box("t6_tray_wood", (inner + 2 * t, rail, t), center=(0.0, 0.022 + rail * 0.5, sz * (inner + t) * 0.5))
        b.add_box("t6_tray_wood", (t, rail, inner), center=(sz * (inner + t) * 0.5, 0.022 + rail * 0.5, 0.0))
        b.add_box("t6_tray_wood", (0.03, 0.02, 0.10), center=(sz * (inner * 0.5 + t + 0.015), 0.04, 0.0))
    st.pieces[0].add_ellipsoid("t6_shot_iron", (r, r, r), center=(0.0, r, 0.0), n_seg=8, n_rings=5)
    y0 = 0.022
    k = 0
    for course, n in enumerate((3, 2, 1)):
        y = y0 + course * d * math.sqrt(0.5)
        off = (n - 1) * d * 0.5
        for i in range(n):
            for j in range(n):
                st.slot(i * d - off, y, j * d - off, 0.0, 0)
                k += 1
    stacks.append((st, lambda w: W._socks((0.0, 0.035, w[1] / 2), (0.0, w[2], 0.0), (0.3 * w[0], 0.035, w[1] / 2))))


def _arrow_sheaf(props) -> None:
    # 36 war arrows lying along x in a hexagonal sheaf: cane shafts, iron bodkins forward (+x), three grey feathers behind
    # with the cock feather dyed violet, bound at two waists in linen
    m = PMB("xw_arrow_sheaf")
    L, rs, sp = 0.80, 0.0045, 0.0105
    pts = [(0.0, 0.0)]
    for ring in (1, 2, 3):
        for side in range(6):
            a0, a1 = side * TAU / 6.0, (side + 1) * TAU / 6.0
            for s in range(ring):
                f = s / ring
                pts.append((ring * sp * ((1 - f) * math.cos(a0) + f * math.cos(a1)),
                            ring * sp * ((1 - f) * math.sin(a0) + f * math.sin(a1))))
    pts = pts[:36]
    ymid = 3.0 * sp + 0.006
    rng = np.random.default_rng(606)
    for k, (py, pz) in enumerate(pts):
        dx = float(rng.uniform(-0.012, 0.012))
        y, z = ymid + py, pz
        x0, x1 = -L * 0.5 + dx, L * 0.5 - 0.05 + dx
        m.add_tube("t6_cane", (x0, y, z), (x1, y, z), rs, rs, n_seg=5)
        m.add_cylinder("t6_bodkin", rs * 1.2, 0.0005, 0.05, n_seg=5, axis="x", center=(x1 + 0.025, y, z), rot=None)
        # the fletching only on the sheaf's outer ring (the inner ones are hidden by it)
        if math.hypot(py, pz) > 2.5 * sp:
            ang = math.atan2(pz, py)
            for f in range(3):
                a = ang + f * TAU / 3.0
                tile = "t6_fletch_violet" if f == 0 else "t6_fletch_grey"
                m.add_box(tile, (0.10, 0.012, 0.0012), center=(x0 + 0.07, y + 0.007 * math.cos(a), z + 0.007 * math.sin(a)),
                          rot=_rot("x", a))
    for x in (-0.16, 0.18):
        m.add_cylinder("t6_tie_linen", 3.0 * sp + 0.006, 3.0 * sp + 0.006, 0.024, n_seg=14, axis="x", center=(x, ymid, 0.0))
    _parcel(props, "xw_arrow_sheaf", m, _sk(m, top=(0.18, 0.0), fy=0.5, tie=(-0.16, 0.04, 0.04)))


def build(props, stacks, storages):
    _tools_bundle(props)
    _powder_keg(props)
    _round_shot(stacks)
    _arrow_sheaf(props)
