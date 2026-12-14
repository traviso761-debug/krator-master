#!/usr/bin/env python3
"""
godot/tools/trade_goods_t5.py: batch T5 of the trade goods' cargo props: the goods the Xanadu sphere's sim trades
(core/region/data/xan-tune.js, T.goods) that CANONICAL_TRADE_GOOD_MAP did not draw, and two cargo props of the Prismatic
Orders (settlements/xanadu/GUILDS-FITS-PROPS-SCOPE.md sections 5 and 8).

Assembled and exported by build_trade_goods_wave.py (`python tools/build_trade_goods_wave.py --only T5`). Every prop is
built at its own natural size (no envelope scaling), centred, standing on y = 0, +Z the front, with the three packaging
sockets (Socket_Emblem/Seal/Flourish and their _Front/_Top/_Tie names): these are clean pan-cultural containers, and a
culture's emblem, seal and flourish go on at spawn (KratorItemCatalog.instantiate_good(good, culture)). No lettering
anywhere: the prayer wheels carry raised bands and bosses, not the syllabary.

The goods (their ids are xan-tune's): silk (bolts rolled on a board: silk was drawn as a Beast Riders' spider-silk hawser
reel until now), brocade (folded bolts), coin (the qud: a strong chest of coin bags), saffron (a tin-lined casket), opal
(rough nodules in wadding), moonglass (potch cut to lamp panes, on edge in straw), cacaocake (pressed cakes in a tray),
wheels (prayer-wheel drums crated), honey (sealed jars in a rattan carrier), wax (beeswax
cakes), latex (the sky-poppy's raw latex in sealed pots); and tea as pressed bricks in bamboo leaf (the Order of Viridian
Thought's brick, a stack by the brick's own mass).

TWINS are cargo props that carry a good another prop already draws: the Order of the Beacon's lamp-oil ewer is a parcel of
`oil` (about 18 L) beside the naphtha drum, drawn by its own id (instantiate_cargo("ord_beacon_oil_ewer", kg)); its rule in
cargo_amounts.json names the good, so the catalog knows its density. gold_ore_sack (a sack of raw quartz ore) is a twin
of `goldore` since 2026-12-07: the good is the mill's sealed concentrate (trade_goods_t7.py, xau_concentrate_sack_sealed;
the owner's answer 1 in settlements/xanadu/GOLD-PROPS-SCOPE.md), and the ore sack stays for the ore at the adit.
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
    "silk": "silk_bolt_stack",
    "brocade": "brocade_bolt_stack",
    "coin": "coin_bag_strongchest",
    "saffron": "saffron_thread_casket",
    "opal": "rough_opal_padded_crate",
    "moonglass": "moonglass_pane_crate",
    "cacaocake": "cacao_cake_stack",
    "wheels": "prayer_wheel_crate",
    "honey": "honey_jar_crate",
    "wax": "beeswax_cake_stack",
    "latex": "poppy_latex_pot_crate",
    "tea": "ord_viridian_tea_brick_stack",
}

# prop -> the good it carries, for cargo props that are not a good's drawing (the map draws `oil` as the naphtha drum)
TWINS = {
    "ord_beacon_oil_ewer": "oil",
    "gold_ore_sack": "goldore",
}

# the stacks' solids, kg/m3: a piece's mass is its mesh volume x this
SOLIDS = {
    "t5_silk": 600.0,       # a bolt of silk rolled tight on its board (fibre 1340, the roll about half fibre)
    "t5_brocade": 750.0,    # folded brocade, heavier with its gilt thread
    "t5_cacao": 1150.0,     # pressed cacao paste
    "t5_wax": 960.0,        # beeswax
    "t5_teabrick": 850.0,   # pressed dark tea, the leaf wrap counted with it
}

HOLDS = {
    # prop: (holds_m3, holds_kg), measured off each prop's own inside
    "coin_bag_strongchest": (0.018, 40.0),      # 0.38 x 0.26 x 0.18 m inside the strapped chest; two men carry 40 kg of qud
    "saffron_thread_casket": (0.0077, 3.0),     # 0.31 x 0.21 x 0.12 m inside the tin lining (about 1.5 kg of threads)
    "rough_opal_padded_crate": (0.027, 30.0),   # 0.42 x 0.32 x 0.20 m: nodules in layers of wadding
    "moonglass_pane_crate": (0.031, 40.0),      # 0.46 x 0.28 x 0.24 m: two rows of panes on edge in straw
    "prayer_wheel_crate": (0.042, 30.0),        # 0.58 x 0.36 x 0.20 m: three drums of about 6 kg on their sides
    "gold_ore_sack": (0.034, 50.0),             # the sack's body, about 0.38 m across and 0.30 m to the roll of its mouth
    "honey_jar_crate": (0.014, 24.0),           # four jars of about 3.5 L
    "poppy_latex_pot_crate": (0.0066, 12.0),    # six pots of about 1.1 L
    "ord_beacon_oil_ewer": (0.018, 20.0),       # the ewer's belly: about 18 L of lamp oil
}

LONG: dict = {}


# Tiles that hold light (build_trade_goods_wave reads EMISSIVE: tile -> multiplier on its own albedo, which the export
# doubles). Moonglass is milky and translucent and holds light ("the softest light a Tungang can bear"): drawn opaque and
# unlit, panes packed on edge shade each other to a dark grey, so its tile glows faintly in its own colour.
EMISSIVE = {"t5_moonglass": (0.30, 0.30, 0.32)}


# ---------------------------------------------------------------- surfaces
def tiles(surf, noise) -> None:
    grain = noise["grain"]
    fa = noise["fbm_a"]
    surf("t5_silk_crimson", "#7A0F1E", 0.40, "cloth.silk", tint=0.90, nrm=1.0)
    surf("t5_silk_saffron", "#B86E12", 0.38, "cloth.silk.shot", tint=0.90, nrm=1.0)
    surf("t5_silk_indigo", "#1A2A60", 0.40, "cloth.silk", tint=0.90, nrm=1.0)
    surf("t5_bolt_board", "#C9B48A", 0.72, "wood.timber", h=grain)
    surf("t5_brocade_crimson", "#7E1A22", 0.48, "cloth.brocade.damask", tint=0.50, nrm=1.6)
    surf("t5_brocade_blue", "#1F3566", 0.48, "cloth.brocade.damask", tint=0.50, nrm=1.6)
    surf("t5_gold_thread", "#D2A645", 0.34, "metal.gilt.leaf", metal=True, met=0.90, tint=0.60, nrm=1.2)
    surf("t5_wrap_cotton", "#E4DCC6", 0.86, "cloth.cotton.coarse", tint=0.60)
    surf("t5_lacquer_tray", "#5A1712", 0.22, "wood.lacquer.crimson", tint=0.70, nrm=0.8)
    surf("t5_chest_wood", "#5C3B22", 0.62, "wood.oak.coopered", h=grain, tint=0.60)
    surf("t5_iron_strap", "#3A3734", 0.44, "metal.damascus.forged", metal=True, met=0.84, tint=0.55)
    surf("t5_coin_gold", "#D8B04A", 0.26, "metal.gold", metal=True, met=0.95, tint=0.55, nrm=1.0)
    surf("t5_coin_bag", "#7A5332", 0.76, "leather.buckskin", tint=0.65)
    surf("t5_casket_lacquer", "#2A1A14", 0.20, "wood.lacquer", tint=0.85, nrm=0.7)
    surf("t5_tin_lining", "#BFC0BA", 0.36, "metal.pewter", metal=True, met=0.85, tint=0.70, nrm=0.8)
    surf("t5_saffron", "#B8361A", 0.80, "ground.withered_grass", tint=0.82, nrm=2.6)
    surf("t5_paper", "#E8DDC2", 0.84, "paper.parchment", tint=0.55)
    surf("t5_opal_rough", "#7A6A55", 0.62, "rock.opal.matrix", tint=0.30, nrm=2.6)
    surf("t5_opal_fire", "#D6E6EA", 0.14, "inlay.opal", tint=0.15, nrm=0.8)
    surf("t5_wadding", "#EEE8DA", 0.92, "cloth.cotton.coarse", tint=0.55, nrm=2.0)
    surf("t5_moonglass", "#E6E4DC", 0.30, "glass.moonglass", tint=0.78, nrm=0.6)
    surf("t5_cacao_cake", "#4A2A1A", 0.58, "food.crust", tint=0.75, nrm=1.6)
    surf("t5_cacao_leaf", "#8E7A4A", 0.80, "leaf.palm.thatch", tint=0.55, nrm=2.2)
    surf("t5_basket", "#8E6A3C", 0.80, "fibre.wicker", tint=0.90, nrm=2.6)
    surf("t5_wheel_copper", "#B0683A", 0.40, "metal.copper.mantra", metal=True, met=0.90, tint=0.55)
    surf("t5_wheel_gilt", "#D4A847", 0.30, "metal.gilt.leaf", metal=True, met=0.92, tint=0.65)
    surf("t5_ore_quartz", "#D8D2C4", 0.56, "rock.quartz.vein", tint=0.25, nrm=2.6)
    surf("t5_ore_gold", "#E0B040", 0.30, "metal.gold", metal=True, met=0.95, tint=0.60)
    surf("t5_ore_sack", "#8A6844", 0.84, "cloth.weave.burlap", tint=0.60, nrm=2.6)
    surf("t5_honey_jar", "#768D7A", 0.24, "ceramic.celadon.glazed", tint=0.45, nrm=1.2)
    surf("t5_honey", "#C88A1E", 0.18, None, h=0.5 + 0.2 * fa, nrm=0.6)
    surf("t5_beeswax", "#D9A93A", 0.46, "wax.candle", tint=0.72, nrm=1.0)
    surf("t5_beeswax_pale", "#E8D7A0", 0.46, "wax.candle", tint=0.72, nrm=1.0)
    surf("t5_rattan", "#B08A55", 0.74, "fibre.rattan", tint=0.62, nrm=2.6)
    surf("t5_latex_pot", "#9A6448", 0.86, "ceramic.terracotta", tint=0.70, nrm=2.0)
    surf("t5_latex", "#3A2214", 0.30, None, h=0.5 + 0.2 * fa, nrm=0.8)
    surf("t5_leaf_wrap", "#B39A62", 0.78, "leaf.palm.thatch", tint=0.58, nrm=2.4)
    surf("t5_bamboo", "#C2A867", 0.58, "wood.bamboo001c", tint=0.60, nrm=1.8)
    surf("t5_red_paper", "#A8231C", 0.70, "paper.parchment", tint=0.85, nrm=1.0)
    surf("t5_brass", "#C09A48", 0.28, "metal.bronze.clockwork", metal=True, met=0.93, tint=0.45)
    surf("t5_brass_dark", "#7E6230", 0.40, "metal.bronze.clockwork", metal=True, met=0.88, tint=0.68)
    surf("t5_lamp_oil", "#B78A2A", 0.20, None, h=0.5 + 0.2 * fa, nrm=0.6)


# ---------------------------------------------------------------- shared parts
def _open_box(m, tile, w, d, h, t, y0=0.0):
    """Watertight 1-piece manifold3d CSG open-top crate/chest carcass with chamfered edges & rabbeted rim."""
    return m.add_hollow_box_csg(
        tile, (w, h, d), wall_t=t, open_face="+y", bevel=min(0.005, 0.22 * t), rabbet_lip=True,
        center=(0.0, y0 + h * 0.5, 0.0),
    )


def _lid_up(m, tile, w, d, t, y_hinge, lining=None):
    """a lid hinged at the back and stood open upright, its inside to the front"""
    m.add_box(tile, (w, d, t), center=(0.0, y_hinge + d * 0.5, -(d - t) * 0.5))
    if lining:
        m.add_box(lining, (w - 0.03, d - 0.03, 0.004), center=(0.0, y_hinge + d * 0.5, -d * 0.5 + t + 0.002))


def _sk(m, top=None, fy=0.45, tie=None):
    """the three packaging sockets: emblem on the front, seal on top (at `top` = (x, z)), tie low on the front right"""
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


def _stack_socks(front_y: float, tie=(0.3, 0.3)):
    return lambda w: W._socks((0.0, front_y * w[2], w[1] / 2), (0.0, w[2], 0.0), (tie[0] * w[0], tie[1] * w[2], w[1] / 2))


# ---------------------------------------------------------------- the props
def _silk(stacks) -> None:
    # silk_bolt_stack: bolts of silk rolled on flat boards (the board's ends show), each tied with two cords, laid in a
    # pyramid on a notched two-runner cradle. stack: the cradle the base, a bolt the piece (0.54 m, 0.10 m across, about
    # 2.5 kg), three colours; the bottom course first
    st = W.Stack("silk_bolt_stack", n_variants=3, solid="t5_silk")
    b = st.base
    for sx in (-0.20, 0.20):
        b.add_box("t5_bolt_board", (0.06, 0.04, 0.44), center=(sx, 0.02, 0.0))
        for z in (-0.15, -0.05, 0.05, 0.15):
            b.add_box("t5_bolt_board", (0.062, 0.012, 0.02), center=(sx, 0.046, z + 0.05 if z < 0.15 else z - 0.05))
    r, L = 0.05, 0.54
    for v, tile in enumerate(("t5_silk_crimson", "t5_silk_saffron", "t5_silk_indigo")):
        p = st.pieces[v]
        p.add_cylinder(tile, r, r, L, n_seg=12, axis="x", center=(0.0, r, 0.0))
        p.add_box("t5_bolt_board", (L + 0.03, 0.07, 0.010), center=(0.0, r, 0.0))
        for x in (-0.17, 0.17):
            p.add_torus("t5_gold_thread", r + 0.002, 0.0035, n_maj=10, n_min=3, axis="x", offset=(x, r, 0.0))
    y, k = 0.04, 0
    for course, zs in enumerate(((-0.15, -0.05, 0.05, 0.15), (-0.10, 0.0, 0.10), (-0.05, 0.05), (0.0,))):
        for z in zs:
            st.slot(0.0, y + course * r * math.sqrt(3.0), z, 0.0, k % 3)
            k += 1
    stacks.append((st, _stack_socks(0.20, (0.3, 0.15))))


def _brocade(stacks) -> None:
    # brocade_bolt_stack: folded bolts of gold-shot brocade (crimson and blue), each with its gilt selvedge to the front,
    # stacked on a low lacquered tray and bound with two cotton tapes. stack: the tray the base, a folded bolt the piece
    # (0.46 x 0.30 x 0.045 m, about 4.7 kg), the bottom one first
    st = W.Stack("brocade_bolt_stack", n_variants=2, solid="t5_brocade")
    _open_box(st.base, "t5_lacquer_tray", 0.54, 0.38, 0.05, 0.016)
    for sx in (-1.0, 1.0):
        st.base.add_box("t5_lacquer_tray", (0.05, 0.02, 0.36), center=(sx * 0.20, -0.0, 0.0))
    for v, tile in enumerate(("t5_brocade_crimson", "t5_brocade_blue")):
        p = st.pieces[v]
        p.add_box(tile, (0.46, 0.044, 0.30), center=(0.0, 0.022, 0.0))
        p.add_box("t5_gold_thread", (0.462, 0.008, 0.012), center=(0.0, 0.034, 0.146))
        p.add_box("t5_gold_thread", (0.462, 0.008, 0.012), center=(0.0, 0.010, 0.146))
    for k in range(6):
        st.slot(0.006 * ((k % 3) - 1), 0.016 + 0.045 * k, 0.004 * ((k % 2) * 2 - 1), 0.025 * ((k % 3) - 1), k % 2)
    ytop = 0.016 + 0.045 * 6
    for x in (-0.15, 0.15):
        st.extras.add_box("t5_wrap_cotton", (0.032, 0.004, 0.31), center=(x, ytop + 0.002, 0.0))
        for sz in (-1.0, 1.0):
            st.extras.add_box("t5_wrap_cotton", (0.032, ytop - 0.016, 0.004), center=(x, 0.016 + (ytop - 0.016) * 0.5, sz * 0.153))
    stacks.append((st, _stack_socks(0.35, (0.3, 0.3))))


def _coin(props) -> None:
    # coin_bag_strongchest: an iron-strapped hardwood chest, its lid stood open; tied leather coin bags inside, two paper
    # rolls of coin and a few loose gold coins on top. Parcels: 40 kg of coin (10,000 qud at 4 g)
    m = PMB("coin_bag_strongchest")
    w, d, h, t = 0.42, 0.30, 0.20, 0.02
    _open_box(m, "t5_chest_wood", w, d, h, t)
    _lid_up(m, "t5_chest_wood", w, d, t, h, lining="t5_coin_bag")
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("t5_iron_strap", (0.036, h + 0.004, 0.036), center=(sx * (w * 0.5 - 0.016), h * 0.5, sz * (d * 0.5 - 0.016)))
        m.add_torus("t5_iron_strap", 0.035, 0.006, n_maj=8, n_min=4, axis="x", arc0=PI, arc1=TAU, offset=(sx * (w * 0.5 + 0.004), 0.15, 0.0))
    for sz in (-1.0, 1.0):
        m.add_box("t5_iron_strap", (w + 0.004, 0.024, 0.004), center=(0.0, 0.05, sz * (d * 0.5 + 0.002)))
        m.add_box("t5_iron_strap", (w + 0.004, 0.024, 0.004), center=(0.0, h - 0.03, sz * (d * 0.5 + 0.002)))
    m.add_box("t5_iron_strap", (0.05, 0.07, 0.008), center=(0.0, h - 0.04, d * 0.5 + 0.004))
    m.add_box("t5_iron_strap", (w + 0.004, 0.03, 0.004), center=(0.0, h + 0.15, -d * 0.5 + 0.002))
    # packed lower liner bed + five plump tied leather coin bags
    bed_top = t + 0.072
    m.add_box("t5_coin_bag", (w - 2 * t - 0.006, 0.072, d - 2 * t - 0.006), center=(0.0, t + 0.036, 0.0))
    bag_xy = ((-0.11, -0.06), (0.0, -0.065), (0.11, -0.055), (-0.06, 0.052), (0.07, 0.052))
    yb = t + 0.075
    yc_bag = yb - 0.01
    for k, (bx, bz) in enumerate(bag_xy):
        m.add_ellipsoid("t5_coin_bag", (0.072, 0.055, 0.062), center=(bx, yc_bag, bz), n_seg=10, n_rings=5, wobble_seed=5100 + k, wobble_amp=0.08)
        m.add_cylinder("t5_coin_bag", 0.026, 0.020, 0.022, n_seg=8, center=(bx, yb + 0.050, bz))
        m.add_ellipsoid("t5_coin_bag", (0.03, 0.012, 0.03), center=(bx, yb + 0.064, bz), n_seg=8, n_rings=3, wobble_seed=5120 + k, wobble_amp=0.25)
        m.add_torus("hemp_rope", 0.024, 0.004, n_maj=8, n_min=3, offset=(bx, yb + 0.045, bz))
    # paper rolls of coin resting directly on the front liner bed, their coin ends showing
    roll_y = bed_top + 0.0145
    for k, x in enumerate((-0.10, 0.10)):
        m.add_cylinder("t5_paper", 0.016, 0.016, 0.12, n_seg=10, axis="x", center=(x, roll_y, 0.112))
        for sx in (-1.0, 1.0):
            m.add_cylinder("t5_coin_gold", 0.0155, 0.0155, 0.004, n_seg=10, axis="x", center=(x + sx * 0.061, roll_y, 0.112))
    # loose gold coins resting directly on the packed bed (zero floating coins!)
    coin_spots = (
        (-0.155, 0.020), (-0.142, 0.055), (-0.010, 0.098), (0.012, 0.105),
        (0.148, 0.025), (0.135, 0.062), (-0.004, 0.002), (-0.162, -0.015), (0.158, -0.010),
    )
    for k, (cx_c, cz_c) in enumerate(coin_spots):
        y_surf = bed_top
        for bx, bz in bag_xy:
            q = ((cx_c - bx) / 0.064) ** 2 + ((cz_c - bz) / 0.054) ** 2
            if q < 0.82:
                y_surf = max(y_surf, yc_bag + 0.049 * math.sqrt(max(0.0, 1.0 - q)))
        m.add_cylinder("t5_coin_gold", 0.012, 0.012, 0.003, n_seg=10, center=(cx_c, y_surf + 0.0008, cz_c))
    _parcel(props, m.name, m, _sk(m, top=(0.0, -d * 0.5 + t * 0.5), fy=0.25, tie=(0.17, 0.08, d * 0.5)))


def _saffron(props) -> None:
    # saffron_thread_casket: a black-lacquered casket lined with tin, its lid up; a heap of crimson threads in the larger
    # bay, three folded paper packets in the smaller, brass corner mounts. Parcels: about 1.5 kg of saffron
    m = PMB("saffron_thread_casket")
    w, d, h, t = 0.34, 0.24, 0.13, 0.014
    _open_box(m, "t5_casket_lacquer", w, d, h, t)
    _lid_up(m, "t5_casket_lacquer", w, d, t, h, lining="t5_tin_lining")
    m.add_box("t5_tin_lining", (w - 2 * t - 0.002, 0.004, d - 2 * t - 0.002), center=(0.0, t + 0.002, 0.0))
    m.add_box("t5_tin_lining", (0.006, h - t - 0.01, d - 2 * t), center=(0.06, t + (h - t - 0.01) * 0.5, 0.0))
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("t5_brass", (0.026, h + 0.004, 0.026), center=(sx * (w * 0.5 - 0.010), h * 0.5, sz * (d * 0.5 - 0.010)))
    m.add_box("t5_brass", (0.04, 0.05, 0.006), center=(0.0, h - 0.03, d * 0.5 + 0.003))
    # the heap of threads: a low mound with tufts
    m.add_ellipsoid("t5_saffron", (0.085, 0.05, 0.075), center=(-0.05, t + 0.06, 0.0), n_seg=12, n_rings=5, wobble_seed=5201, wobble_amp=0.22)
    for k in range(6):
        a = k * TAU / 6.0
        m.add_ellipsoid("t5_saffron", (0.025, 0.014, 0.02), center=(-0.05 + 0.06 * math.cos(a), t + 0.085, 0.05 * math.sin(a)),
                        n_seg=6, n_rings=3, wobble_seed=5210 + k, wobble_amp=0.35)
    # three paper packets, folded
    for k, z in enumerate((-0.065, 0.0, 0.065)):
        m.add_box("t5_paper", (0.08, 0.022, 0.05), center=(0.11, t + 0.012 + 0.004 * k, z), rot=B._rot_y(0.08 * (k - 1)))
        m.add_box("t5_saffron", (0.05, 0.004, 0.012), center=(0.11, t + 0.025 + 0.004 * k, z), rot=B._rot_y(0.08 * (k - 1)))
    _parcel(props, m.name, m, _sk(m, top=(0.0, -d * 0.5 + t * 0.5), fy=0.30, tie=(0.13, 0.05, d * 0.5)))


def _opal(props) -> None:
    # rough_opal_padded_crate: a rope-handled hardwood crate, cotton wadding, rough opal nodules (matrix outside, a few
    # split to show their fire) in the top layer. Parcels: about 19 kg of rough in its layers
    m = PMB("rough_opal_padded_crate")
    w, d, h, t = 0.46, 0.36, 0.22, 0.02
    _open_box(m, "t5_chest_wood", w, d, h, t)
    for sx in (-1.0, 1.0):
        m.add_torus("hemp_rope", 0.04, 0.008, n_maj=8, n_min=4, axis="x", arc0=PI, arc1=TAU, offset=(sx * (w * 0.5 + 0.006), 0.15, 0.0))
    for sz in (-1.0, 1.0):
        m.add_box("t5_iron_strap", (w + 0.004, 0.02, 0.004), center=(0.0, h - 0.025, sz * (d * 0.5 + 0.002)))
    m.add_box("t5_wadding", (w - 2 * t, 0.16, d - 2 * t), center=(0.0, t + 0.08, 0.0))
    m.add_ellipsoid("t5_wadding", (0.20, 0.03, 0.15), center=(0.0, t + 0.16, 0.0), n_seg=10, n_rings=4, wobble_seed=5301, wobble_amp=0.15)
    rng = np.random.default_rng(5310)
    spots = ((-0.15, -0.09), (-0.05, -0.10), (0.06, -0.09), (0.16, -0.08), (-0.14, 0.02), (-0.02, 0.01), (0.12, 0.03),
             (-0.08, 0.11), (0.05, 0.11))
    for k, (x, z) in enumerate(spots):
        rx, ry, rz = float(rng.uniform(0.04, 0.055)), float(rng.uniform(0.030, 0.042)), float(rng.uniform(0.035, 0.05))
        y = t + 0.17 + ry * 0.4
        m.add_ellipsoid("t5_opal_rough", (rx, ry, rz), center=(x, y, z), n_seg=8, n_rings=4, wobble_seed=5320 + k, wobble_amp=0.25)
        if k % 3 == 1:
            # split: the cut face shows the fire
            m.add_ellipsoid("t5_opal_fire", (rx * 0.86, 0.006, rz * 0.86), center=(x, y + ry * 0.62, z), n_seg=10, n_rings=3,
                            wobble_seed=5340 + k, wobble_amp=0.10)
    _parcel(props, m.name, m, _sk(m, fy=0.35, tie=(0.17, 0.06, d * 0.5)))


def _moonglass(props) -> None:
    # moonglass_pane_crate: a slatted crate, straw bed; lamp panes of cut potch (milky moonglass) on edge in two rows,
    # straw between. Parcels: about 15 kg of panes
    m = PMB("moonglass_pane_crate")
    w, d = 0.50, 0.32
    W._crate(m, "timber_stave", w, d, 0.24, slats=3)
    m.add_box("straw_nest", (w - 0.06, 0.03, d - 0.06), center=(0.0, 0.035, 0.0))
    rng = np.random.default_rng(5401)
    for row, z in enumerate((-0.07, 0.07)):
        for k in range(17):
            x = -0.20 + 0.025 * k
            hh = 0.20 if (k + row) % 3 else 0.17
            m.add_box("t5_moonglass", (0.007, hh, 0.125), center=(x, 0.05 + hh * 0.5, z), rot=B._rot_z(float(rng.uniform(-0.05, 0.05))))
    for k in range(5):
        m.add_ellipsoid("straw_nest", (0.21, 0.016, 0.02), center=(0.0, 0.06 + 0.035 * k, 0.0), n_seg=6, n_rings=3,
                        wobble_seed=5410 + k, wobble_amp=0.3)
    _parcel(props, m.name, m, _sk(m, fy=0.30, tie=(0.23, 0.10, d * 0.5)))


def _cacao(stacks) -> None:
    # cacao_cake_stack: cakes of pressed cacao paste (some wrapped in dry leaf) in columns in a shallow wicker tray.
    # stack: the tray the base, a cake the piece (0.13 m across, 0.032 m thick, about 0.49 kg), seven courses, course by course
    st = W.Stack("cacao_cake_stack", n_variants=2, solid="t5_cacao")
    _open_box(st.base, "t5_basket", 0.46, 0.34, 0.05, 0.012)
    r, hc = 0.065, 0.032
    st.pieces[0].add_cylinder("t5_cacao_cake", r, r * 0.97, hc, n_seg=10, center=(0.0, hc * 0.5, 0.0))
    st.pieces[1].add_cylinder("t5_cacao_leaf", r, r, hc, n_seg=10, center=(0.0, hc * 0.5, 0.0))
    for course in range(7):
        for ix, x in enumerate((-0.142, 0.0, 0.142)):
            for iz, z in enumerate((-0.074, 0.074)):
                v = 1 if (course + ix + iz) % 4 == 0 else 0
                st.slot(x, 0.012 + hc * course, z, 0.4 * course + ix, v)
    stacks.append((st, _stack_socks(0.12, (0.3, 0.15))))


def _drum(m, cx, cy, cz):
    """a prayer-wheel drum on its side, its axis along z: copper body, gilt rims and bands, bosses, an iron spindle"""
    r, L = 0.085, 0.28
    m.add_cylinder("t5_wheel_copper", r, r, L, n_seg=14, axis="z", center=(cx, cy, cz))
    for zz in (-L * 0.5, L * 0.5):
        m.add_torus("t5_wheel_gilt", r, 0.008, n_maj=14, n_min=4, axis="z", offset=(cx, cy, cz + zz))
        m.add_ellipsoid("t5_wheel_gilt", (r * 0.75, r * 0.75, 0.02), center=(cx, cy, cz + zz), n_seg=10, n_rings=3)
    for zz in (-0.06, 0.06):
        m.add_torus("t5_wheel_gilt", r + 0.002, 0.005, n_maj=14, n_min=3, axis="z", offset=(cx, cy, cz + zz))
    for k in range(8):
        a = k * TAU / 8.0
        m.add_ellipsoid("t5_wheel_gilt", (0.012, 0.012, 0.012), center=(cx + (r + 0.002) * math.cos(a), cy + (r + 0.002) * math.sin(a), cz),
                        n_seg=5, n_rings=2)
    m.add_cylinder("oiled_iron", 0.009, 0.009, L + 0.10, n_seg=6, axis="z", center=(cx, cy, cz))


def _wheels(props) -> None:
    # prayer_wheel_crate: three prayer-wheel drums (copper, gilt bands and bosses, the spindle through) on their sides in
    # straw in a slatted crate. Parcels: three wheels of about 6 kg
    m = PMB("prayer_wheel_crate")
    w, d = 0.62, 0.40
    W._crate(m, "timber_stave", w, d, 0.22, slats=2)
    m.add_box("straw_nest", (w - 0.06, 0.04, d - 0.06), center=(0.0, 0.04, 0.0))
    for x in (-0.19, 0.0, 0.19):
        _drum(m, x, 0.04 + 0.087, 0.0)
    for k in range(6):
        m.add_ellipsoid("straw_nest", (0.05, 0.02, 0.16), center=(-0.25 + 0.10 * k, 0.07, 0.0), n_seg=6, n_rings=3,
                        wobble_seed=5501 + k, wobble_amp=0.3)
    _parcel(props, m.name, m, _sk(m, fy=0.30, tie=(0.27, 0.10, d * 0.5)))


def _goldore(props) -> None:
    # gold_ore_sack: a stout burlap sack standing, its mouth rolled down over a heap of quartz ore lumps flecked with gold,
    # a rope tied round its waist. Parcels: 50 kg of ore
    m = PMB("gold_ore_sack")
    prof = [(0.0, 0.0), (0.15, 0.0), (0.185, 0.03), (0.195, 0.12), (0.19, 0.22), (0.175, 0.29), (0.165, 0.31)]
    m.add_lathe("t5_ore_sack", prof, n_seg=16)
    m.add_torus("t5_ore_sack", 0.168, 0.022, n_maj=16, n_min=5, offset=(0.0, 0.312, 0.0))
    m.add_cylinder("t5_ore_quartz", 0.16, 0.16, 0.02, n_seg=12, center=(0.0, 0.30, 0.0))
    m.add_torus("hemp_rope", 0.196, 0.008, n_maj=16, n_min=4, offset=(0.0, 0.14, 0.0))
    rng = np.random.default_rng(5601)
    for k in range(11):
        a = float(rng.uniform(0.0, TAU))
        rr = 0.11 * math.sqrt(float(rng.uniform(0.0, 1.0)))
        x, z = rr * math.cos(a), rr * math.sin(a)
        s = float(rng.uniform(0.035, 0.05))
        y = 0.31 + 0.05 * (1.0 - rr / 0.11) + s * 0.4
        m.add_ellipsoid("t5_ore_quartz", (s, s * 0.75, s * 0.9), center=(x, y, z), n_seg=7, n_rings=3, wobble_seed=5610 + k, wobble_amp=0.3)
        if k % 2 == 0:
            m.add_ellipsoid("t5_ore_gold", (s * 0.35, s * 0.12, s * 0.28), center=(x, y + s * 0.62, z), n_seg=6, n_rings=2,
                            wobble_seed=5640 + k, wobble_amp=0.4)
    _parcel(props, m.name, m, _sk(m, fy=0.40, tie=(0.10, 0.14, 0.19)))


def _honey(props) -> None:
    # honey_jar_crate: four squat glazed honey jars, wooden lids sealed with beeswax (wax run down the necks), honey run on
    # one shoulder, in a timber-rimmed rattan-walled carrier on a plank floor. Parcels: about 20 kg of honey
    m = PMB("honey_jar_crate")
    w, d, hw = 0.46, 0.38, 0.14
    m.add_box("timber_stave", (w, 0.02, d), center=(0.0, 0.01, 0.0))
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("timber_stave", (0.03, hw + 0.03, 0.03), center=(sx * (w * 0.5 - 0.015), (hw + 0.03) * 0.5, sz * (d * 0.5 - 0.015)))
        m.add_box("t5_rattan", (0.012, hw - 0.01, d - 0.03), center=(sx * (w * 0.5 - 0.010), 0.02 + (hw - 0.01) * 0.5, 0.0))
        m.add_box("timber_stave", (0.024, 0.020, d - 0.02), center=(sx * (w * 0.5 - 0.012), 0.02 + hw, 0.0))
    for sz in (-1.0, 1.0):
        m.add_box("t5_rattan", (w - 0.03, hw - 0.01, 0.012), center=(0.0, 0.02 + (hw - 0.01) * 0.5, sz * (d * 0.5 - 0.010)))
        m.add_box("timber_stave", (w - 0.02, 0.020, 0.024), center=(0.0, 0.02 + hw, sz * (d * 0.5 - 0.012)))
    m.add_box("straw_nest", (w - 0.04, 0.025, d - 0.04), center=(0.0, 0.032, 0.0))
    jar = [(0.0, 0.0), (0.060, 0.0), (0.082, 0.04), (0.088, 0.11), (0.082, 0.17), (0.063, 0.205), (0.054, 0.215),
           (0.054, 0.235), (0.0, 0.235)]
    for k, (jx, jz) in enumerate(((-0.104, -0.082), (0.104, -0.082), (-0.104, 0.082), (0.104, 0.082))):
        y0 = 0.04
        m.add_lathe("t5_honey_jar", jar, n_seg=14, offset=(jx, y0, jz))
        m.add_cylinder("t5_bolt_board", 0.058, 0.058, 0.014, n_seg=12, center=(jx, y0 + 0.242, jz))
        m.add_torus("t5_beeswax", 0.055, 0.008, n_maj=12, n_min=4, offset=(jx, y0 + 0.236, jz))
        a = 0.5 + k
        ca, sa = math.cos(a), math.sin(a)
        m.add_polyline_tube(
            "t5_beeswax",
            [(jx + 0.053 * ca, y0 + 0.234, jz + 0.053 * sa), (jx + 0.054 * ca, y0 + 0.216, jz + 0.054 * sa), (jx + 0.062 * ca, y0 + 0.205, jz + 0.062 * sa)],
            radius=0.0045, n_seg=5, taper_end=0.65,
        )
        if k == 3:
            ah = 0.52
            ch_a, sh_a = math.cos(ah), math.sin(ah)
            pts = [
                (jx + 0.053 * ch_a, y0 + 0.234, jz + 0.053 * sh_a),
                (jx + 0.054 * ch_a, y0 + 0.215, jz + 0.054 * sh_a),
                (jx + 0.063 * ch_a, y0 + 0.204, jz + 0.063 * sh_a),
                (jx + 0.082 * ch_a, y0 + 0.170, jz + 0.082 * sh_a),
                (jx + 0.087 * ch_a, y0 + 0.130, jz + 0.087 * sh_a),
            ]
            m.add_polyline_tube("t5_honey", pts, radius=0.0055, n_seg=6, taper_end=0.55)
    _parcel(props, m.name, m, _sk(m, top=(0.104, 0.082), fy=0.30, tie=(0.18, 0.08, d * 0.5)))


def _wax(stacks) -> None:
    # beeswax_cake_stack: cast cakes of beeswax (golden, the odd bleached one) four courses high on a two-batten pallet.
    # stack: the pallet the base, a cake the piece (0.20 x 0.13 x 0.065 m, about 1.5 kg), the bottom course first
    st = W.Stack("beeswax_cake_stack", n_variants=2, solid="t5_wax")
    for sx in (-0.15, 0.15):
        st.base.add_box("timber_stave", (0.05, 0.025, 0.34), center=(sx, 0.0125, 0.0))
    for z in (-0.12, 0.0, 0.12):
        st.base.add_box("timber_stave", (0.46, 0.018, 0.10), center=(0.0, 0.034, z))
    for v, tile in enumerate(("t5_beeswax", "t5_beeswax_pale")):
        st.pieces[v].add_trapezoid_prism(tile, (0.20, 0.13), (0.185, 0.115), 0.065, center=(0.0, 0.0325, 0.0))
    for course in range(4):
        for ix, x in enumerate((-0.105, 0.105)):
            for iz, z in enumerate((-0.07, 0.07)):
                v = 1 if (course * 4 + ix * 2 + iz) % 7 == 3 else 0
                st.slot(x, 0.043 + 0.065 * course, z, 0.04 * ((course + ix + iz) % 3 - 1), v)
    stacks.append((st, _stack_socks(0.25, (0.3, 0.2))))


def _latex(props) -> None:
    # poppy_latex_pot_crate: six small unglazed pots of the sky-poppy's raw latex in straw in a low slatted crate; their
    # mouths capped with leaf tied down, one open on its dark, glossy latex. Parcels: about 8 kg of raw latex
    m = PMB("poppy_latex_pot_crate")
    w, d = 0.44, 0.32
    W._crate(m, "timber_stave", w, d, 0.13, slats=2)
    m.add_box("straw_nest", (w - 0.06, 0.035, d - 0.06), center=(0.0, 0.04, 0.0))
    pot = [(0.0, 0.0), (0.040, 0.0), (0.054, 0.035), (0.058, 0.08), (0.050, 0.125), (0.032, 0.150), (0.030, 0.165),
           (0.036, 0.172), (0.034, 0.180), (0.0, 0.180)]
    for k, (px, pz) in enumerate(((-0.13, -0.07), (0.0, -0.07), (0.13, -0.07), (-0.13, 0.07), (0.0, 0.07), (0.13, 0.07))):
        y0 = 0.045
        m.add_lathe("t5_latex_pot", pot, n_seg=12, offset=(px, y0, pz))
        if k == 4:
            m.add_cylinder("t5_latex", 0.030, 0.030, 0.006, n_seg=10, center=(px, y0 + 0.178, pz))
            m.add_tube("t5_latex", (px, y0 + 0.176, pz + 0.032), (px, y0 + 0.15, pz + 0.040), 0.005, 0.004, n_seg=5)
        else:
            m.add_ellipsoid("t5_cacao_leaf", (0.045, 0.014, 0.045), center=(px, y0 + 0.182, pz), n_seg=8, n_rings=3,
                            wobble_seed=5701 + k, wobble_amp=0.15)
            m.add_torus("hemp_rope", 0.033, 0.004, n_maj=10, n_min=3, offset=(px, y0 + 0.167, pz))
    _parcel(props, m.name, m, _sk(m, top=(-0.13, -0.07), fy=0.30, tie=(0.16, 0.06, d * 0.5)))


def _tea_bricks(stacks) -> None:
    # ord_viridian_tea_brick_stack: pressed bricks of dark tea, each wrapped in bamboo leaf and tied with a bamboo strip
    # (the finer grade under a red paper band), five courses on a porter's bamboo frame, the load bound with two bamboo
    # hoops: the Order of Viridian Thought's bricks for the five-day road to Qiblai.
    # stack: the frame the base, a brick the piece (0.25 x 0.055 x 0.15 m, about 1.75 kg), the bottom course first
    st = W.Stack("ord_viridian_tea_brick_stack", n_variants=2, solid="t5_teabrick")
    b = st.base
    for z in (-0.14, 0.14):
        b.add_cylinder("t5_bamboo", 0.018, 0.018, 0.58, n_seg=8, axis="x", center=(0.0, 0.018, z))
        for x in (-0.20, 0.0, 0.20):
            b.add_torus("t5_bamboo", 0.019, 0.003, n_maj=8, n_min=3, axis="x", offset=(x, 0.018, z))
    for x in (-0.22, -0.11, 0.0, 0.11, 0.22):
        b.add_box("t5_bamboo", (0.035, 0.008, 0.33), center=(x, 0.038, 0.0))
    bw, bh, bd = 0.25, 0.055, 0.15
    for v in range(2):
        p = st.pieces[v]
        p.add_box("t5_leaf_wrap", (bw, bh, bd), center=(0.0, bh * 0.5, 0.0))
        band = "t5_bamboo" if v == 0 else "t5_red_paper"
        bwid = 0.014 if v == 0 else 0.06
        p.add_box(band, (bwid, 0.003, bd + 0.003), center=(0.0, bh + 0.0015, 0.0))
        for sz in (-1.0, 1.0):
            p.add_box(band, (bwid, bh, 0.003), center=(0.0, bh * 0.5, sz * (bd * 0.5 + 0.0015)))
    for course in range(5):
        for ix, x in enumerate((-0.128, 0.128)):
            for iz, z in enumerate((-0.078, 0.078)):
                v = 1 if (course + ix + 2 * iz) % 5 == 2 else 0
                st.slot(x, 0.042 + (bh + 0.001) * course, z, 0.015 * ((course + ix + iz) % 3 - 1), v)
    ytop = 0.042 + (bh + 0.001) * 5
    for x in (-0.21, 0.21):
        st.extras.add_box("t5_bamboo", (0.022, 0.006, 0.33), center=(x, ytop + 0.003, 0.0))
        for sz in (-1.0, 1.0):
            st.extras.add_box("t5_bamboo", (0.022, ytop - 0.03, 0.006), center=(x, 0.03 + (ytop - 0.03) * 0.5, sz * 0.1605))
    stacks.append((st, _stack_socks(0.30, (0.3, 0.25))))


def _oil_ewer(props) -> None:
    # ord_beacon_oil_ewer: a long-spouted brass ewer for the Beacon's lamp reservoir: a bellied body on a foot ring, an
    # engraved band, a hinged domed lid with a finial, a strap handle, a long swan spout with a drop of oil at its lip.
    # Parcels (a twin of `oil`): about 18 L
    m = PMB("ord_beacon_oil_ewer")
    body = [(0.0, 0.0), (0.095, 0.0), (0.100, 0.012), (0.085, 0.030), (0.120, 0.060), (0.160, 0.120), (0.172, 0.180),
            (0.160, 0.250), (0.120, 0.310), (0.065, 0.350), (0.050, 0.380), (0.052, 0.430), (0.066, 0.448), (0.060, 0.452),
            (0.0, 0.452)]
    m.add_lathe("t5_brass", body, n_seg=18)
    for y, rr in ((0.15, 0.168), (0.21, 0.170), (0.36, 0.060)):
        m.add_torus("t5_brass_dark", rr, 0.0045, n_maj=18, n_min=3, offset=(0.0, y, 0.0))
    m.add_ellipsoid("t5_brass", (0.064, 0.030, 0.064), center=(0.0, 0.455, 0.0), n_seg=12, n_rings=4)
    m.add_cylinder("t5_brass_dark", 0.008, 0.006, 0.03, n_seg=6, center=(0.0, 0.488, 0.0))
    m.add_ellipsoid("t5_brass", (0.013, 0.012, 0.013), center=(0.0, 0.505, 0.0), n_seg=8, n_rings=3)
    # the spout: from low on the belly, sweeping up and out
    sp = [(0.140, 0.120, 0.0), (0.200, 0.170, 0.0), (0.245, 0.250, 0.0), (0.275, 0.340, 0.0), (0.300, 0.400, 0.0), (0.322, 0.428, 0.0)]
    m.add_polyline_tube("t5_brass", sp, radius=0.020, n_seg=8, taper_end=0.45)
    m.add_ellipsoid("t5_lamp_oil", (0.007, 0.010, 0.007), center=(0.325, 0.418, 0.0), n_seg=6, n_rings=3)
    # the handle: from the neck out and down to the back of the belly
    hd = [(-0.050, 0.420, 0.0), (-0.130, 0.430, 0.0), (-0.190, 0.390, 0.0), (-0.205, 0.300, 0.0), (-0.185, 0.210, 0.0), (-0.160, 0.170, 0.0)]
    m.add_polyline_tube("t5_brass_dark", hd, radius=0.012, n_seg=6)
    _parcel(props, m.name, m, _sk(m, top=(0.0, 0.0), fy=0.40, tie=(0.0, 0.21, 0.172)))


def build(props, stacks, storages):
    _silk(stacks)
    _brocade(stacks)
    _coin(props)
    _saffron(props)
    _opal(props)
    _moonglass(props)
    _cacao(stacks)
    _wheels(props)
    _goldore(props)
    _honey(props)
    _wax(stacks)
    _latex(props)
    _tea_bricks(stacks)
    _oil_ewer(props)
