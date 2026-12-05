#!/usr/bin/env python3
"""
godot/tools/trade_goods_t2.py: batch T2 of the trade goods wave (crops, staples, spirits and consumables, 18 goods).

Assembled and exported by build_trade_goods_wave.py (`--only T2` builds this batch alone). Every prop is built at its
own natural size (no envelope scaling), in its real small package: a firkin, a puncheon, a komodaru, a case of bottles,
a wicker carboy, a crate a man lifts. Sugarloaves, rubber sheets and eggs are stacks (pieces laid at slots in fill
order, each piece's mass its volume x its solid's density); the rest are parcels, their holds measured off the inside.

The four liquor casks are told apart at a glance:
  whiskey  a tall narrow firkin stood on end: dark toasted staves, charred heads, six black iron hoops, a belly bung
  rum      a squat wide puncheon: pitch-tarred head, four broad flat iron hoops, rope beckets
  sake     a straw-wrapped komodaru: straight sides in komo matting under a rope lattice, cedar lid, two tokkuri on it
  beer     a firkin lying on two chocks with wedges: pale oak, withy (cane) hoops, pitched chimes, a brass tap in front
"""

from __future__ import annotations

import math

import numpy as np

import build_trade_goods_wave as W

B = W.B
PMB = W.PropMeshBuilder
TAU = math.tau

GOODS = {
    "sugar": "cane_sugarloaf_manna_crate",
    "whiskey": "charred_oak_whiskey_cask",
    "coffee": "roasted_coffee_burlap_sack",
    "rum": "naval_molasses_rum_puncheon",
    "wool": "highland_wool_fleece_bale",
    "tobacco": "cured_tobacco_leaf_hogshead",
    "scotch": "footfall_peat_scotch_case",
    "hashish": "dalab_pressed_hashish_box",
    "beer": "hopped_ale_pitched_tun",
    "tequila": "blue_agave_tequila_garrafon",
    "fruit": "orchard_citrus_fruit_crate",
    "sake": "abyssal_saltrice_sake_cask",
    "cigars": "lacquered_cigar_humidor_chest",
    "rubber": "east_abyss_rubber_crepe_bale",
    "mezcal": "dasri_desert_mezcal_rack",
    "eggs": "marsh_bird_egg_straw_crate",
    "milk": "sealed_dairy_milk_churns",
    "medicine": "apothecary_antiscurvy_chest",
}

# the stack pieces' solids (kg/m3): loaf sugar (pressed, a little porous), natural rubber sheet, whole egg
SOLIDS = {"sugarloaf": 1300.0, "rubber": 930.0, "egg": 1050.0}

HOLDS = {
    # prop: (holds_m3, holds_kg), measured off each prop's own inside
    "charred_oak_whiskey_cask": (0.031, 45.0),        # the firkin's bore: 0.31/0.26 m across, 0.46 m inside
    "roasted_coffee_burlap_sack": (0.036, 60.0),      # the sack to the rolled mouth
    "naval_molasses_rum_puncheon": (0.076, 95.0),     # the puncheon's bore: 0.50/0.44 m across, 0.42 m inside
    "highland_wool_fleece_bale": (0.078, 80.0),       # the pressed bale's core, 0.54 x 0.36 x 0.40
    "cured_tobacco_leaf_hogshead": (0.038, 50.0),     # the open-stave cask's bore: 0.35 m across, 0.40 m deep
    "footfall_peat_scotch_case": (0.009, 20.0),       # twelve bottles of 0.75 L
    "dalab_pressed_hashish_box": (0.017, 25.0),       # the box's inside: 0.37 x 0.25 x 0.185
    "hopped_ale_pitched_tun": (0.036, 50.0),          # the firkin's bore: 0.34/0.29 m across, 0.44 m inside
    "blue_agave_tequila_garrafon": (0.020, 30.0),     # the carboy: 20 L
    "orchard_citrus_fruit_crate": (0.031, 30.0),      # the crate floor 0.45 x 0.31, 0.22 deep
    "abyssal_saltrice_sake_cask": (0.021, 30.0),      # the komodaru's bore 0.30 m across, 0.30 m deep (18 L, one to)
    "lacquered_cigar_humidor_chest": (0.015, 15.0),   # the chest's inside 0.42 x 0.26 x 0.14
    "dasri_desert_mezcal_rack": (0.006, 15.0),        # four flasks of 1.5 L
    "sealed_dairy_milk_churns": (0.021, 30.0),        # two churns of 10.5 L
    "apothecary_antiscurvy_chest": (0.016, 20.0),     # the compartments and the two drawers
}

LONG: dict = {}


# ---------------------------------------------------------------- tiles
def tiles(surf, noise) -> None:
    S = noise["S"]
    yy = noise["yy"]
    fa, ff = noise["fbm_a"], noise["fbm_f"]
    grain = noise["grain"]
    ribs = np.broadcast_to(0.5 + 0.40 * np.sin(TAU * yy * 22.0) + 0.10 * ff, (S, S))
    speck = 0.62 - 0.45 * (ff > 0.60).astype(np.float32) + 0.12 * fa
    weave = 0.5 + 0.3 * np.sin(TAU * yy * 30.0) + 0.2 * fa
    # sugar: white loaf sugar, blue sugar-paper
    surf("t2_sugar_white", "#F3EFE6", 0.78, "ground.salt", tint=0.85, nrm=1.4)
    surf("t2_sugar_paper", "#2C4C8A", 0.80, "paper.parchment", tint=0.86, nrm=1.2)
    # the casks
    surf("t2_whiskey_oak", "#4A2E1C", 0.66, "wood.carved.reddish", h=grain, tint=0.78)
    surf("t2_rum_stave", "#7A5232", 0.70, "wood.timber", h=grain)
    surf("t2_tar_head", "#17110D", 0.42, "wood.tarred", tint=0.70, nrm=1.8)
    surf("t2_beer_oak", "#A87C4E", 0.70, "wood.timber", h=grain)
    surf("t2_withy", "#7C6038", 0.78, "fibre.cane", tint=0.62)
    surf("t2_sake_straw", "#CDB676", 0.86, "straw.reed.plaited", tint=0.62, nrm=2.8)
    surf("t2_sake_lid", "#C79E70", 0.72, "wood.softwood", h=grain)
    surf("t2_rope_white", "#E4DAC2", 0.84, "fibre.rope", tint=0.75, nrm=2.6)
    surf("t2_glaze_white", "#E8E2D4", 0.30, "ceramic.glaze", tint=0.88, nrm=1.0)
    surf("t2_glaze_cobalt", "#22407A", 0.30, "ceramic.glaze", tint=0.88, nrm=1.0)
    # coffee, wool, tobacco
    surf("t2_coffee_burlap", "#B29A70", 0.88, "cloth.weave.burlap", h=weave, tint=0.70, nrm=2.8)
    surf("t2_coffee_bean", "#3A2416", 0.46, "fruit.seeds", tint=0.82, nrm=2.6)
    # wool: wool.fleece.soft (Meshy, 2026-12-05), the low-contrast fleece; not wool.fleece, whose dark veins keep their
    # contrast at any tint (surf scales the colour by the set's own luminance) and read as marble on a bale
    surf("t2_wool_cream", "#E6DDC6", 0.92, "wool.fleece.soft", tint=0.60, nrm=2.6)
    surf("t2_wool_brown", "#6A5040", 0.92, "wool.fleece.soft", tint=0.60, nrm=2.6)
    surf("t2_tobacco_leaf", "#8E5C2A", 0.74, "leaf.scatteredleaves008", tint=0.80, nrm=2.4)
    # scotch, hashish, cigars, medicine
    surf("t2_pine", "#C7A26A", 0.70, "wood.softwood", h=grain)
    surf("t2_amber_glass", "#7A3E0E", 0.20, "glass.bottle", tint=0.80, nrm=0.8)
    surf("t2_wax_red", "#8C1A18", 0.40, "wax.candle", tint=0.85, nrm=1.2)
    surf("t2_hash_resin", "#33251A", 0.56, "wax.machine", tint=0.82, nrm=1.8)
    surf("t2_lacquer", "#5A1712", 0.32, "wood.kundal.abysslac", tint=0.55, nrm=1.2)
    surf("t2_cigar_leaf", "#6A4126", 0.70, "leaf.scatteredleaves008", tint=0.84, nrm=2.0)
    surf("t2_cigar_band", "#D2A436", 0.40, "paper.parchment", tint=0.80, nrm=1.0)
    surf("t2_apoth_wood", "#5B4330", 0.62, "wood.medieval_wood", h=grain)
    surf("t2_phial_green", "#5E9C74", 0.18, "glass.clear", tint=0.75, nrm=0.6)
    surf("t2_phial_amber", "#C07A22", 0.18, "glass.clear", tint=0.75, nrm=0.6)
    surf("t2_ginseng", "#D8B888", 0.80, "organic.husk.dry", tint=0.70)
    # tequila, mezcal, fruit
    surf("t2_agave_glass", "#7FB0B8", 0.16, "glass.bottle", tint=0.70, nrm=0.6)
    surf("t2_terracotta", "#B4623A", 0.80, "ceramic.terracotta", tint=0.80)
    surf("t2_glaze_green", "#3E6A3A", 0.32, "ceramic.celadon.crackle", tint=0.82, nrm=1.2)
    surf("t2_crate_light", "#BC976A", 0.74, "wood.softwood", h=grain)
    surf("t2_apple", "#A8261E", 0.42, "fruit.skin.amber", tint=0.82, nrm=1.0)
    surf("t2_citrus", "#E48A1C", 0.50, "fruit.skin.orange", tint=0.72, nrm=1.6)
    surf("t2_pomegranate", "#7A1C26", 0.48, "fruit.husk", tint=0.80, nrm=1.4)
    # rubber, eggs, milk
    surf("t2_rubber_smoked", "#5A3418", 0.58, "rubber.tyre", h=ribs, tint=0.85, nrm=2.2)
    surf("t2_rubber_crepe", "#A8763A", 0.62, "rubber.tyre", h=ribs, tint=0.85, nrm=2.6)
    surf("t2_egg_hen", "#D9BE98", 0.56, "ceramic.mask.porcelain", tint=0.85, nrm=0.8)
    surf("t2_egg_emu", "#2E5A4C", 0.48, "ceramic.celadon.crackle", h=speck, tint=0.85, nrm=1.6)
    surf("t2_churn_tin", "#B8BDC1", 0.36, "metal.tin.patchwork", metal=True, met=0.85, tint=0.55)


# ---------------------------------------------------------------- helpers
def _fin(props, m: PMB, front_y: float, tie=(0.3, 0.3)) -> None:
    """the prop at its own size (centred, min_y 0) with its three sockets: emblem on the front, seal on top, tie aside"""
    def socks(w):
        return W._socks((0.0, front_y * w[2], w[1] / 2), (0.0, w[2], 0.0), (tie[0] * w[0], tie[1] * w[2], w[1] / 2))
    wdh, sk, _ = W._natural(m, socks)
    props.append((m.name, wdh, m, sk))


def _stack_socks(front_y: float, tie=(0.3, 0.3)):
    return lambda w: W._socks((0.0, front_y * w[2], w[1] / 2), (0.0, w[2], 0.0), (tie[0] * w[0], tie[1] * w[2], w[1] / 2))


def _cask_prof(rm: float, re: float, L: float):
    """a coopered cask's staves as a lathe profile along its axis (0..L), the chimes standing past the heads"""
    prof = [(re * 0.9, 0.014), (re * 0.9, 0.0), (re, 0.0)]
    for k in range(1, 8):
        t = k / 8.0
        prof.append((re + (rm - re) * math.sin(math.pi * t), L * t))
    prof += [(re, L), (re * 0.9, L), (re * 0.9, L - 0.014)]
    return prof


def _grip(m: PMB, tile: str, r: float, minor: float, side: float, at) -> None:
    """a level half-loop (a rope grip or becket) standing out from an end face, on the +x side (side 1) or -x (side -1)"""
    a0 = 0.0 if side > 0 else math.pi
    m.add_torus(tile, r, minor, n_maj=10, n_min=4, axis="y", arc0=a0, arc1=a0 + math.pi, offset=at)


def _vloop(m: PMB, tile: str, r: float, minor: float, side: float, at) -> None:
    """an upright half-loop (a handle) standing out sideways on the +x side (side 1) or -x (side -1)"""
    a0 = -0.5 * math.pi if side > 0 else 0.5 * math.pi
    m.add_torus(tile, r, minor, n_maj=10, n_min=4, axis="z", arc0=a0, arc1=a0 + math.pi, offset=at)


def _r_at(rm: float, re: float, L: float, a: float) -> float:
    return re + (rm - re) * math.sin(math.pi * min(max(a / L, 0.0), 1.0))


# ---------------------------------------------------------------- the props
def build(props, stacks, storages) -> None:
    _sugar(stacks)
    _whiskey(props)
    _coffee(props)
    _rum(props)
    _wool(props)
    _tobacco(props)
    _scotch(props)
    _hashish(props)
    _beer(props)
    _tequila(props)
    _fruit(props)
    _sake(props)
    _cigars(props)
    _rubber(stacks)
    _mezcal(props)
    _eggs(stacks)
    _milk(props)
    _medicine(props)


def _sugar(stacks) -> None:
    # cane_sugarloaf_manna_crate: conical sugarloaves in blue sugar-paper, the white tips bare, stood in a low straw-bedded
    # tray. stack: the tray the base, a loaf the piece (3.4 kg: 0.30 m tall, 0.16 m across), six loaves, back row first
    st = W.Stack("cane_sugarloaf_manna_crate", solid="sugarloaf")
    Wd, Dd, h = 0.54, 0.38, 0.07
    st.base.add_box("timber_stave", (Wd, 0.02, Dd), center=(0.0, 0.01, 0.0))
    for sz in (-1.0, 1.0):
        st.base.add_box("timber_stave", (Wd, h, 0.016), center=(0.0, h * 0.5, sz * (Dd * 0.5 - 0.008)))
    for sx in (-1.0, 1.0):
        st.base.add_box("timber_stave", (0.016, h, Dd - 0.032), center=(sx * (Wd * 0.5 - 0.008), h * 0.5, 0.0))
    st.base.add_box("straw_nest", (Wd - 0.04, 0.02, Dd - 0.04), center=(0.0, 0.03, 0.0))
    for sx in (-1.0, 1.0):
        _grip(st.base, "hemp_rope", 0.035, 0.007, sx, (sx * (Wd * 0.5 - 0.004), h * 0.6, 0.0))
    paper = [(0.0, 0.0), (0.080, 0.0), (0.079, 0.05), (0.068, 0.12), (0.052, 0.20), (0.0, 0.20)]
    tip = [(0.0, 0.20), (0.052, 0.20), (0.036, 0.255), (0.016, 0.288), (0.0, 0.30)]
    pc = st.pieces[0]
    pc.add_lathe("t2_sugar_paper", paper, n_seg=14)
    pc.add_lathe("t2_sugar_white", tip, n_seg=14)
    for row, z in enumerate((-0.085, 0.085)):
        for x in (-0.17, 0.0, 0.17):
            st.slot(x, 0.04, z, 0.4 * row + x)
    stacks.append((st, _stack_socks(0.10, (0.3, 0.12))))


def _whiskey(props) -> None:
    # charred_oak_whiskey_cask: a firkin stood on end, tall and narrow; dark toasted staves, charred heads, six black iron
    # hoops, a wooden bung in the belly
    m = PMB("charred_oak_whiskey_cask")
    rm, re, L = 0.175, 0.150, 0.50
    m.add_lathe("t2_whiskey_oak", _cask_prof(rm, re, L), n_seg=20)
    for a in (0.008, L - 0.008):
        m.add_cylinder("charred_oak", re * 0.9, re * 0.9, 0.006, n_seg=20, center=(0.0, a, 0.0))
    for y in (0.025, 0.075, 0.16, L - 0.16, L - 0.075, L - 0.025):
        m.add_torus("oiled_iron", _r_at(rm, re, L, y) + 0.003, 0.006, n_maj=20, n_min=4, offset=(0.0, y, 0.0))
    m.add_cylinder("timber_stave", 0.024, 0.020, 0.024, n_seg=10, axis="z", center=(0.0, L * 0.5, rm + 0.008))
    m.add_cylinder("charred_oak", 0.032, 0.032, 0.004, n_seg=10, axis="z", center=(0.0, L * 0.5, rm - 0.001))
    # a spile in the top head, and a scorch ring burnt into it
    m.add_cylinder("timber_stave", 0.010, 0.012, 0.022, n_seg=8, center=(0.06, L, 0.03))
    m.add_torus("charred_oak", 0.09, 0.006, n_maj=18, n_min=3, offset=(0.0, L - 0.010, 0.0))
    _fin(props, m, 0.5, (0.25, 0.32))


def _coffee(props) -> None:
    # roasted_coffee_burlap_sack: a plump stitched burlap sack, its mouth rolled down and parted on a heap of dark beans
    m = PMB("roasted_coffee_burlap_sack")
    sack = [(0.0, 0.0), (0.15, 0.0), (0.19, 0.035), (0.205, 0.15), (0.200, 0.28), (0.186, 0.35), (0.176, 0.37), (0.0, 0.37)]
    m.add_lathe("t2_coffee_burlap", sack, n_seg=20, scale_xz=(1.0, 0.80),
                lobe_fn=lambda a, y: 1.0 + 0.05 * math.sin(3.0 * a + 0.7) * min(y / 0.12, 1.0))
    m.add_torus("t2_coffee_burlap", 0.178, 0.026, n_maj=20, n_min=5, scale_xz=(1.0, 0.80), offset=(0.0, 0.372, 0.0))
    m.add_ellipsoid("t2_coffee_bean", (0.155, 0.05, 0.12), center=(0.0, 0.378, 0.0), n_seg=12, n_rings=4)
    rng = np.random.default_rng(2101)
    for k in range(16):
        a = float(rng.uniform(0, TAU))
        r = float(rng.uniform(0.0, 0.12))
        y = 0.378 + 0.05 * math.sqrt(max(0.0, 1.0 - (r / 0.155) ** 2)) - 0.004
        m.add_ellipsoid("t2_coffee_bean", (0.011, 0.006, 0.008), center=(r * math.cos(a), y, 0.78 * r * math.sin(a)),
                        n_seg=5, n_rings=3, rot=B._rot_y(float(rng.uniform(0, TAU))))
    # the stitched side seam: a row of stitches up the sack's flank
    for k in range(7):
        y = 0.04 + 0.045 * k
        x = 0.203 if 0.10 < y < 0.30 else 0.19
        m.add_tube("hemp_rope", (x, y, -0.012), (x + 0.004, y + 0.012, 0.012), 0.003, n_seg=4)
    _fin(props, m, 0.45, (0.25, 0.35))


def _rum(props) -> None:
    # naval_molasses_rum_puncheon: a squat wide puncheon stood on end, its head pitch-tarred, four broad flat iron hoops,
    # rope beckets to lift it by
    m = PMB("naval_molasses_rum_puncheon")
    rm, re, L = 0.262, 0.238, 0.46
    m.add_lathe("t2_rum_stave", _cask_prof(rm, re, L), n_seg=22)
    m.add_cylinder("t2_tar_head", re * 0.9, re * 0.9, 0.008, n_seg=22, center=(0.0, L - 0.010, 0.0))
    m.add_cylinder("timber_stave", re * 0.9, re * 0.9, 0.006, n_seg=22, center=(0.0, 0.008, 0.0))
    for y0, y1 in ((0.012, 0.050), (0.115, 0.150), (L - 0.150, L - 0.115), (L - 0.050, L - 0.012)):
        m.add_cylinder("oiled_iron", _r_at(rm, re, L, y0) + 0.004, _r_at(rm, re, L, y1) + 0.004, y1 - y0, n_seg=22,
                       center=(0.0, 0.5 * (y0 + y1), 0.0), cap_bot=False, cap_top=False)
    # tar run over the chime, a tarred bung in the head
    m.add_torus("t2_tar_head", re * 0.95, 0.010, n_maj=22, n_min=4, offset=(0.0, L - 0.004, 0.0))
    m.add_cylinder("t2_tar_head", 0.028, 0.030, 0.018, n_seg=10, center=(0.10, L, -0.06))
    for sx in (-1.0, 1.0):
        _grip(m, "hemp_rope", 0.042, 0.009, sx, (sx * (_r_at(rm, re, L, 0.33) - 0.012), 0.33, 0.0))
    _fin(props, m, 0.5, (0.25, 0.30))


def _wool(props) -> None:
    # highland_wool_fleece_bale: raw fleeces, cream and brown, pressed into a bale and corded three ways
    m = PMB("highland_wool_fleece_bale")
    Wb, Hb, Db = 0.54, 0.38, 0.36
    # the pressed core: soft, its long edges rounded off and its faces bellied a little (a box read as a carved block)
    prof = []
    rc = 0.075
    for cx, cy, a0 in ((Wb * 0.5 - rc, rc, -math.pi * 0.5), (Wb * 0.5 - rc, Hb - rc, 0.0), (-Wb * 0.5 + rc, Hb - rc, math.pi * 0.5),
                       (-Wb * 0.5 + rc, rc, math.pi)):
        for s in range(5):
            a = a0 + s * math.pi * 0.5 / 4.0
            prof.append((cx + rc * math.cos(a), cy + rc * math.sin(a)))
    # the extrusion bevels only its +z face: the body to the front face bevelled, and a thin slab turned round for the back
    m.add_polygon_extrusion("t2_wool_cream", prof, -Db * 0.5 + 0.015, Db * 0.5, bevel=0.015)
    m.add_polygon_extrusion("t2_wool_cream", prof, Db * 0.5 - 0.015, Db * 0.5, bevel=0.015, rot=B._rot_y(math.pi))
    rng = np.random.default_rng(2105)
    k = 0
    for face in range(5):
        for j in range(4 if face < 2 else 2):
            tile = "t2_wool_brown" if (k % 3 == 1) else "t2_wool_cream"
            r = float(rng.uniform(0.07, 0.11))
            if face == 0 or face == 1:      # front, back
                c = (float(rng.uniform(-0.19, 0.19)), float(rng.uniform(0.09, 0.29)), (1 if face == 0 else -1) * (Db * 0.5 - 0.02))
                rad = (r, r * 0.8, 0.04)
            elif face == 4:                 # top
                c = (float(rng.uniform(-0.18, 0.18)), Hb - 0.02, float(rng.uniform(-0.10, 0.10)))
                rad = (r, 0.04, r * 0.8)
            else:                           # ends
                c = ((1 if face == 2 else -1) * (Wb * 0.5 - 0.02), float(rng.uniform(0.10, 0.28)), float(rng.uniform(-0.10, 0.10)))
                rad = (0.04, r * 0.8, r)
            m.add_ellipsoid(tile, rad, center=c, n_seg=8, n_rings=4, wobble_seed=2200 + k, wobble_amp=0.25)
            k += 1
    # the bale's sagging top: a brown fleece flap
    m.add_ellipsoid("t2_wool_brown", (0.16, 0.03, 0.13), center=(0.10, Hb - 0.005, 0.04), n_seg=10, n_rings=4,
                    wobble_seed=2290, wobble_amp=0.3)
    # the cords, drawn tight round the core's outside (three ways round over the top and under, one round the middle);
    # each pulls into the fleece a little, so it rides just proud of the faces
    rr, o = 0.008, 0.006
    for sx in (-0.17, 0.0, 0.17):
        # over the top in the y-z plane (all three lie inside the core's rounded ends, where its top is flat)
        yt = Hb + o
        z0 = Db * 0.5 + o
        m.add_polyline_tube("hemp_rope", [(sx, -o, -z0), (sx, -o, z0), (sx, yt - 0.02, z0), (sx, yt, z0 - 0.02), (sx, yt, -z0 + 0.02),
                                          (sx, yt - 0.02, -z0), (sx, -o, -z0)], rr, n_seg=5)
    ym = Hb * 0.5
    xw, zd = Wb * 0.5 + o, Db * 0.5 + o
    m.add_polyline_tube("hemp_rope", [(-xw, ym, -zd + 0.02), (-xw, ym, zd - 0.02), (-xw + 0.02, ym, zd), (xw - 0.02, ym, zd),
                                      (xw, ym, zd - 0.02), (xw, ym, -zd + 0.02), (xw - 0.02, ym, -zd), (-xw + 0.02, ym, -zd),
                                      (-xw, ym, -zd + 0.02)], rr, n_seg=5)
    _fin(props, m, 0.5, (0.32, 0.5))


def _tobacco(props) -> None:
    # cured_tobacco_leaf_hogshead: an open-stave cask (the staves stand apart, the leaf shows between), iron-hooped, the
    # cured leaf prized in: hands of leaf laid in a ring on top, their tied butts outward
    m = PMB("cured_tobacco_leaf_hogshead")
    R, H, n = 0.19, 0.44, 16
    m.add_cylinder("timber_stave", R, R, 0.02, n_seg=16, center=(0.0, 0.01, 0.0))
    for k in range(n):
        a = TAU * k / n
        m.add_box("timber_stave", (0.058, H, 0.018), center=(R * math.sin(a), H * 0.5, R * math.cos(a)), rot=B._rot_y(a))
    for y in (0.05, 0.22, H - 0.05):
        m.add_torus("oiled_iron", R + 0.012, 0.006, n_maj=20, n_min=4, offset=(0.0, y, 0.0))
    m.add_cylinder("t2_tobacco_leaf", R - 0.012, R - 0.012, H - 0.04, n_seg=16, center=(0.0, 0.02 + (H - 0.04) * 0.5, 0.0))
    for k in range(9):
        a = TAU * k / 9 + 0.2
        rr = 0.105 if k else 0.0
        cx, cz = rr * math.sin(a), rr * math.cos(a)
        rot = B._rot_y(a)
        y = H - 0.005 + (0.012 if k == 0 else 0.0)
        m.add_ellipsoid("t2_tobacco_leaf", (0.040, 0.016, 0.095), center=(cx * 0.7, y, cz * 0.7), n_seg=8, n_rings=4,
                        wobble_seed=2300 + k, wobble_amp=0.18, rot=rot)
        bx, bz = (rr + 0.06) * math.sin(a), (rr + 0.06) * math.cos(a)
        if k:
            # the hand's butt, wrapped and tied, at its outer end
            m.add_cylinder("t2_tobacco_leaf", 0.016, 0.012, 0.05, n_seg=6, axis="z", center=(bx, y + 0.004, bz), rot=rot)
            m.add_cylinder("hemp_rope", 0.0175, 0.0175, 0.008, n_seg=6, axis="z", center=(bx, y + 0.004, bz), rot=rot,
                           cap_bot=False, cap_top=False)
    _fin(props, m, 0.5, (0.25, 0.22))


def _scotch(props) -> None:
    # footfall_peat_scotch_case: an open pine case of twelve amber single-malt bottles, wax-capped, in a divided case with
    # rope end-grips and a little straw
    m = PMB("footfall_peat_scotch_case")
    Wc, Dc, Hc, t = 0.42, 0.32, 0.25, 0.014
    m.add_box("t2_pine", (Wc, 0.016, Dc), center=(0.0, 0.008, 0.0))
    for sz in (-1.0, 1.0):
        m.add_box("t2_pine", (Wc, Hc, t), center=(0.0, Hc * 0.5, sz * (Dc - t) * 0.5))
    for sx in (-1.0, 1.0):
        m.add_box("t2_pine", (t, Hc, Dc - 2 * t), center=(sx * (Wc - t) * 0.5, Hc * 0.5, 0.0))
        _grip(m, "hemp_rope", 0.04, 0.008, sx, (sx * (Wc * 0.5 - 0.004), Hc - 0.07, 0.0))
    for x in (-0.098, 0.0, 0.098):
        m.add_box("t2_pine", (0.006, Hc - 0.07, Dc - 2 * t), center=(x, 0.016 + (Hc - 0.07) * 0.5, 0.0))
    for z in (-0.0487, 0.0487):
        m.add_box("t2_pine", (Wc - 2 * t, Hc - 0.07, 0.006), center=(0.0, 0.016 + (Hc - 0.07) * 0.5, z))
    bottle = [(0.0, 0.0), (0.036, 0.0), (0.036, 0.19), (0.021, 0.228), (0.013, 0.248), (0.013, 0.285), (0.0, 0.285)]
    for i, x in enumerate((-0.147, -0.049, 0.049, 0.147)):
        for j, z in enumerate((-0.097, 0.0, 0.097)):
            m.add_lathe("t2_amber_glass", bottle, n_seg=8, offset=(x, 0.016, z))
            m.add_cylinder("t2_wax_red", 0.0155, 0.016, 0.03, n_seg=6, center=(x, 0.016 + 0.278, z))
    for k in range(5):
        m.add_ellipsoid("straw_nest", (0.05, 0.012, 0.025), center=(-0.16 + 0.08 * k, Hc - 0.004, 0.13 if k % 2 else -0.13),
                        n_seg=6, n_rings=3, wobble_seed=2400 + k, wobble_amp=0.3)
    _fin(props, m, 0.45, (0.3, 0.3))


def _hashish(props) -> None:
    # dalab_pressed_hashish_box: a cedar box of dark pressed resin bricks, each pressed with a round seal-boss; the lid slid
    # back, the red wax seals across its front edge broken
    m = PMB("dalab_pressed_hashish_box")
    Wb, Db, Hb, t = 0.40, 0.28, 0.21, 0.015
    m.add_box("cedar_warm", (Wb, t, Db), center=(0.0, t * 0.5, 0.0))
    for sz in (-1.0, 1.0):
        m.add_box("cedar_warm", (Wb, Hb, t), center=(0.0, Hb * 0.5, sz * (Db - t) * 0.5))
    for sx in (-1.0, 1.0):
        m.add_box("cedar_warm", (t, Hb, Db - 2 * t), center=(sx * (Wb - t) * 0.5, Hb * 0.5, 0.0))
    m.add_box("t2_hash_resin", (Wb - 2 * t, 0.16, Db - 2 * t), center=(0.0, t + 0.08, 0.0))
    for i, x in enumerate((-0.12, 0.0, 0.12)):
        for j, z in enumerate((-0.083, 0.0, 0.083)):
            y = t + 0.16 + 0.0125
            m.add_box("t2_hash_resin", (0.115, 0.025, 0.078), center=(x, y, z), rot=B._rot_y(0.02 * (i - j)))
            m.add_cylinder("t2_hash_resin", 0.018, 0.016, 0.004, n_seg=8, center=(x, y + 0.0145, z))
    # the lid, slid back two-thirds over the bricks, its front edge sealed to the walls with wax (broken)
    m.add_box("cedar_warm", (Wb, 0.014, Db), center=(0.0, Hb + 0.007, -0.15))
    for x in (-0.12, 0.12):
        m.add_ellipsoid("t2_wax_red", (0.022, 0.008, 0.020), center=(x, Hb + 0.016, -0.15 + Db * 0.5 - 0.012), n_seg=8, n_rings=3,
                        wobble_seed=2500 + int(x * 100), wobble_amp=0.15)
        m.add_ellipsoid("t2_wax_red", (0.018, 0.016, 0.007), center=(x, Hb - 0.02, Db * 0.5 + 0.002), n_seg=8, n_rings=3,
                        wobble_seed=2510 + int(x * 100), wobble_amp=0.15)
    for sx in (-1.0, 1.0):
        _grip(m, "hemp_rope", 0.03, 0.006, sx, (sx * (Wb * 0.5 - 0.004), Hb * 0.6, 0.0))
    _fin(props, m, 0.4, (0.3, 0.45))


def _beer(props) -> None:
    # hopped_ale_pitched_tun: a pale oak firkin lying on two chocks with wedges, withy-hooped, its chimes pitched black, a
    # brass tap driven into the front head, a bung in the belly
    m = PMB("hopped_ale_pitched_tun")
    rm, re, L = 0.190, 0.165, 0.48
    cy = rm + 0.03
    m.add_lathe("t2_beer_oak", _cask_prof(rm, re, L), n_seg=20, axis="z", offset=(0.0, cy, -L * 0.5))
    for a in (0.008, L - 0.008):
        m.add_cylinder("t2_beer_oak", re * 0.9, re * 0.9, 0.006, n_seg=20, axis="z", center=(0.0, cy, a - L * 0.5))
    for a in (0.0, L):
        m.add_torus("t2_tar_head", re * 0.96, 0.008, n_maj=20, n_min=4, axis="z", offset=(0.0, cy, a - L * 0.5))
    for a in (0.04, 0.06, 0.08, L - 0.08, L - 0.06, L - 0.04):
        m.add_torus("t2_withy", _r_at(rm, re, L, a) + 0.004, 0.007, n_maj=18, n_min=4, axis="z", offset=(0.0, cy, a - L * 0.5))
    # the chocks and their wedges
    for z in (-0.15, 0.15):
        m.add_box("timber_stave", (0.36, 0.05, 0.07), center=(0.0, 0.025, z))
        for sx in (-1.0, 1.0):
            m.add_trapezoid_prism("timber_stave", (0.05, 0.06), (0.012, 0.06), 0.045,
                                  center=(sx * 0.15, 0.05 + 0.0225, z), rot=B._rot_y(0.0 if sx > 0 else math.pi))
    # the brass tap in the front head: the barrel of it, the spout down, the key on top
    zf = L * 0.5 - 0.005
    ty = cy - 0.09
    m.add_cylinder("brass_machined", 0.016, 0.016, 0.02, n_seg=10, axis="z", center=(0.0, ty, zf + 0.01))
    m.add_cylinder("brass_machined", 0.011, 0.010, 0.07, n_seg=8, axis="z", center=(0.0, ty, zf + 0.05))
    m.add_cylinder("brass_machined", 0.008, 0.007, 0.04, n_seg=8, center=(0.0, ty - 0.02, zf + 0.078))
    m.add_box("brass_machined", (0.05, 0.010, 0.010), center=(0.0, ty + 0.022, zf + 0.06))
    m.add_cylinder("brass_machined", 0.004, 0.004, 0.012, n_seg=6, center=(0.0, ty + 0.012, zf + 0.06))
    m.add_cylinder("timber_stave", 0.022, 0.019, 0.022, n_seg=10, center=(0.0, cy + rm + 0.006, 0.0))
    _fin(props, m, 0.55, (0.25, 0.5))


def _tequila(props) -> None:
    # blue_agave_tequila_garrafon: a blown-glass carboy of pale blue-green glass in a wicker jacket woven to its shoulder,
    # wicker ribs, two side handles, a corked neck under a cloth tie
    m = PMB("blue_agave_tequila_garrafon")
    glass = [(0.0, 0.0), (0.13, 0.0), (0.150, 0.03), (0.155, 0.20), (0.145, 0.30), (0.10, 0.37), (0.045, 0.405),
             (0.032, 0.42), (0.030, 0.455), (0.036, 0.462), (0.0, 0.462)]
    m.add_lathe("t2_agave_glass", glass, n_seg=18)
    jacket = [(0.0, -0.002), (0.135, -0.002), (0.160, 0.03), (0.165, 0.20), (0.157, 0.29), (0.150, 0.30), (0.0, 0.30)]
    m.add_lathe("willow_wicker", jacket, n_seg=18)
    m.add_torus("willow_wicker", 0.154, 0.012, n_maj=18, n_min=4, offset=(0.0, 0.30, 0.0))
    m.add_torus("willow_wicker", 0.150, 0.012, n_maj=18, n_min=4, offset=(0.0, 0.01, 0.0))
    for k in range(8):
        a = TAU * k / 8
        pts = [(0.162 * math.sin(a), 0.03, 0.162 * math.cos(a)), (0.170 * math.sin(a), 0.18, 0.170 * math.cos(a)),
               (0.158 * math.sin(a), 0.30, 0.158 * math.cos(a)), (0.11 * math.sin(a), 0.36, 0.11 * math.cos(a))]
        m.add_polyline_tube("willow_wicker", pts, 0.008, n_seg=4)
    for sx in (-1.0, 1.0):
        _vloop(m, "willow_wicker", 0.05, 0.010, sx, (sx * 0.15, 0.27, 0.0))
    m.add_cylinder("resin_bung", 0.028, 0.032, 0.03, n_seg=10, center=(0.0, 0.47, 0.0))
    m.add_ellipsoid("jar_tie_linen", (0.045, 0.02, 0.045), center=(0.0, 0.482, 0.0), n_seg=10, n_rings=4, wobble_seed=2600,
                    wobble_amp=0.12)
    m.add_torus("hemp_rope", 0.036, 0.005, n_maj=12, n_min=4, offset=(0.0, 0.452, 0.0))
    _fin(props, m, 0.35, (0.2, 0.2))


def _fruit(props) -> None:
    # orchard_citrus_fruit_crate: a ventilated slatted crate heaped with apples, pomegranates and citrus
    m = PMB("orchard_citrus_fruit_crate")
    Wc, Dc, Hc = 0.50, 0.36, 0.22
    W._crate(m, "t2_crate_light", Wc, Dc, Hc, slats=3, post=0.035)
    m.add_box("t2_citrus", (Wc - 0.05, Hc - 0.06, Dc - 0.05), center=(0.0, 0.02 + (Hc - 0.06) * 0.5, 0.0))
    rng = np.random.default_rng(2701)
    kinds = (("t2_apple", 0.037), ("t2_citrus", 0.039), ("t2_pomegranate", 0.043))
    placed = []
    for gx in range(5):
        for gz in range(4):
            x = -0.18 + 0.09 * gx + float(rng.uniform(-0.012, 0.012))
            z = -0.12 + 0.08 * gz + float(rng.uniform(-0.010, 0.010))
            tile, r = kinds[int(rng.integers(0, 3))]
            crown = max(0.0, 1.0 - (x / 0.26) ** 2 - (z / 0.20) ** 2)
            y = Hc - 0.045 + r + 0.035 * crown
            placed.append((tile, r, x, y, z))
    for k, (tile, r, x, y, z) in enumerate(placed):
        m.add_ellipsoid(tile, (r, r * (0.88 if tile == "t2_apple" else 0.95), r), center=(x, y, z), n_seg=8, n_rings=5,
                        wobble_seed=2710 + k, wobble_amp=0.05)
        if tile == "t2_pomegranate":
            m.add_cylinder(tile, 0.010, 0.013, 0.012, n_seg=6, center=(x, y + r * 0.95, z))
        elif tile == "t2_apple" and k % 2 == 0:
            m.add_tube("hardwood_dark", (x, y + r * 0.8, z), (x + 0.004, y + r + 0.014, z), 0.0025, n_seg=4)
    _fin(props, m, 0.35, (0.3, 0.3))


def _sake(props) -> None:
    # abyssal_saltrice_sake_cask: a komodaru: a straight-sided cask wrapped in straw komo matting, the straw turned over the
    # rim, a rope lattice round it and a carrying knot over the cedar lid, two glazed tokkuri set on the lid
    m = PMB("abyssal_saltrice_sake_cask")
    R, H = 0.172, 0.33
    straw = [(0.0, 0.0), (0.160, 0.0), (0.170, 0.012), (R, 0.06), (R + 0.004, H * 0.5), (R, H - 0.03), (0.166, H), (0.0, H)]
    m.add_lathe("t2_sake_straw", straw, n_seg=22, lobe_fn=lambda a, y: 1.0 + 0.012 * math.sin(22.0 * a))
    m.add_torus("t2_sake_straw", 0.160, 0.014, n_maj=22, n_min=4, offset=(0.0, H, 0.0))
    m.add_cylinder("t2_sake_lid", 0.148, 0.148, 0.012, n_seg=22, center=(0.0, H + 0.004, 0.0))
    for y in (0.035, H * 0.5, H - 0.035):
        m.add_torus("t2_rope_white", _r_at(R + 0.004, R, H, y) + 0.004, 0.006, n_maj=22, n_min=4, offset=(0.0, y, 0.0))
    # the lattice: ropes rising round the side in both senses, crossing between the rings
    for k in range(6):
        for sense in (-1.0, 1.0):
            a0 = TAU * k / 6
            pts = []
            for s in range(4):
                a = a0 + sense * 0.35 * s
                y = 0.035 + (H - 0.07) * s / 3.0
                rr = R + 0.008
                pts.append((rr * math.sin(a), y, rr * math.cos(a)))
            m.add_polyline_tube("t2_rope_white", pts, 0.005, n_seg=4)
    # the carrying knot over the lid
    m.add_torus("t2_rope_white", 0.05, 0.008, n_maj=12, n_min=4, axis="x", arc0=-0.5 * math.pi, arc1=0.5 * math.pi,
                offset=(0.0, H + 0.01, -0.08))
    # two tokkuri flasks on the lid
    tok = [(0.0, 0.0), (0.030, 0.0), (0.042, 0.03), (0.040, 0.06), (0.018, 0.09), (0.012, 0.11), (0.016, 0.12), (0.0, 0.12)]
    for x, z, tile in ((-0.06, 0.05, "t2_glaze_white"), (0.07, 0.03, "t2_glaze_cobalt")):
        m.add_lathe(tile, tok, n_seg=12, offset=(x, H + 0.010, z))
    _fin(props, m, 0.4, (0.25, 0.35))


def _cigars(props) -> None:
    # lacquered_cigar_humidor_chest: an Abyssal-lacquered chest, cedar-lined, brass hinges and corners, the lid open
    # past upright; inside four banded bundles of seven cigars, each cigar with its gold band
    m = PMB("lacquered_cigar_humidor_chest")
    Wc, Dc, Hc, t = 0.46, 0.30, 0.18, 0.016
    m.add_box("t2_lacquer", (Wc, t, Dc), center=(0.0, t * 0.5, 0.0))
    for sz in (-1.0, 1.0):
        m.add_box("t2_lacquer", (Wc, Hc, t), center=(0.0, Hc * 0.5, sz * (Dc - t) * 0.5))
    for sx in (-1.0, 1.0):
        m.add_box("t2_lacquer", (t, Hc, Dc - 2 * t), center=(sx * (Wc - t) * 0.5, Hc * 0.5, 0.0))
    m.add_box("cedar_warm", (Wc - 2 * t, 0.006, Dc - 2 * t), center=(0.0, t + 0.003, 0.0))
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("brass_machined", (0.03, 0.03, 0.03), center=(sx * (Wc * 0.5 - 0.013), 0.015, sz * (Dc * 0.5 - 0.013)))
    th = math.radians(105.0)
    R = B._rot_x(-th)
    hinge = np.array([0.0, Hc, -Dc * 0.5], np.float32)
    m.add_box("t2_lacquer", (Wc, 0.022, Dc), center=tuple(hinge + R @ np.array([0.0, 0.011, Dc * 0.5], np.float32)), rot=R)
    m.add_box("cedar_warm", (Wc - 0.04, 0.004, Dc - 0.04), center=tuple(hinge + R @ np.array([0.0, -0.002, Dc * 0.5], np.float32)), rot=R)
    for x in (-0.14, 0.14):
        m.add_cylinder("brass_machined", 0.008, 0.008, 0.06, n_seg=8, axis="x", center=(x, Hc + 0.004, -Dc * 0.5 - 0.004))
    m.add_box("brass_machined", (0.04, 0.03, 0.006), center=(0.0, Hc - 0.02, Dc * 0.5 + 0.003))
    L, r = 0.15, 0.0085
    for bx in (-0.10, 0.10):
        for bz in (-0.065, 0.065):
            spots = [(-0.027, 0.0), (-0.009, 0.0), (0.009, 0.0), (0.027, 0.0), (-0.018, 0.015), (0.0, 0.015), (0.018, 0.015)]
            for k, (dz, dy) in enumerate(spots):
                c = (bx, t + 0.006 + r + dy, bz + dz)
                m.add_cylinder("t2_cigar_leaf", r, r * 0.92, L, n_seg=6, axis="x", center=c)
                m.add_cylinder("t2_cigar_band", r + 0.0008, r + 0.0008, 0.012, n_seg=6, axis="x",
                               center=(bx + L * 0.5 - 0.03, c[1], c[2]), cap_bot=False, cap_top=False)
            m.add_box("t2_cigar_band", (0.022, 0.036, 0.074), center=(bx - 0.02, t + 0.006 + 0.016, bz))
    _fin(props, m, 0.25, (0.3, 0.2))


def _rubber(stacks) -> None:
    # east_abyss_rubber_crepe_bale: ribbed smoked rubber sheets (and the odd paler crepe one) laid flat on two battens,
    # strapped tight with rawhide when full. stack: a sheet the piece, 48 laid one on another, a little skewed
    st = W.Stack("east_abyss_rubber_crepe_bale", n_variants=2, solid="rubber")
    for sx in (-0.20, 0.20):
        st.base.add_box("timber_stave", (0.05, 0.03, 0.42), center=(sx, 0.015, 0.0))
    sw, sd, stk = 0.56, 0.40, 0.0045
    # a sheet's edge is cut ragged a little: a polygon outline with a soft wave
    outline = []
    for k in range(20):
        a = TAU * k / 20
        cx, cz = math.cos(a), math.sin(a)
        sx = math.copysign(min(1.0, abs(cx) * 1.6), cx) * sw * 0.5
        sz = math.copysign(min(1.0, abs(cz) * 1.6), cz) * sd * 0.5
        outline.append((sx * (1.0 + 0.01 * math.sin(5 * a)), sz))
    for v, tile in enumerate(("t2_rubber_smoked", "t2_rubber_crepe")):
        st.pieces[v].add_box(tile, (sw * (1.0 - 0.02 * v), stk, sd * (1.0 - 0.03 * v)), center=(0.0, stk * 0.5, 0.0))
    rng = np.random.default_rng(2801)
    for k in range(48):
        v = 1 if rng.uniform() < 0.2 else 0
        st.slot(float(rng.uniform(-0.006, 0.006)), 0.03 + stk * k, float(rng.uniform(-0.005, 0.005)),
                float(rng.uniform(-0.025, 0.025)), v)
    top = 0.03 + stk * 48
    for sx in (-0.15, 0.15):
        st.extras.add_torus("rawhide_lash", 0.2, 0.007, n_maj=22, n_min=4, axis="x",
                            scale_xz=(top * 0.5 / 0.2 * 1.06, sd * 0.5 / 0.2 * 1.04), offset=(sx, top * 0.5, 0.0))
    stacks.append((st, _stack_socks(0.5, (0.3, 0.5))))


def _mezcal(props) -> None:
    # dasri_desert_mezcal_rack: a wooden rack holding four round-bellied flasks upright, terracotta and green-glazed, each
    # cradled in a rope sling tied at the neck
    m = PMB("dasri_desert_mezcal_rack")
    Wr, Dr = 0.52, 0.17
    m.add_box("timber_stave", (Wr, 0.025, Dr), center=(0.0, 0.0125, 0.0))
    for sx in (-1.0, 1.0):
        m.add_box("timber_stave", (0.025, 0.30, Dr), center=(sx * (Wr - 0.025) * 0.5, 0.15, 0.0))
    for sz in (-1.0, 1.0):
        m.add_box("timber_stave", (Wr - 0.05, 0.03, 0.02), center=(0.0, 0.15, sz * (Dr * 0.5 - 0.01)))
    m.add_box("timber_stave", (Wr, 0.025, 0.04), center=(0.0, 0.2875, 0.0))
    flask = [(0.0, 0.0), (0.045, 0.0), (0.068, 0.04), (0.072, 0.09), (0.058, 0.15), (0.024, 0.19), (0.018, 0.23),
             (0.022, 0.24), (0.0, 0.24)]
    for k, x in enumerate((-0.18, -0.06, 0.06, 0.18)):
        tile = "t2_terracotta" if k % 2 == 0 else "t2_glaze_green"
        m.add_lathe(tile, flask, n_seg=10, offset=(x, 0.025, 0.0))
        m.add_torus("hemp_rope", 0.074, 0.006, n_maj=12, n_min=4, offset=(x, 0.025 + 0.085, 0.0))
        m.add_torus("hemp_rope", 0.021, 0.005, n_maj=10, n_min=3, offset=(x, 0.025 + 0.20, 0.0))
        for j in range(3):
            a = TAU * j / 3 + 0.5 * k
            m.add_polyline_tube("hemp_rope", [(x + 0.070 * math.sin(a), 0.025 + 0.06, 0.070 * math.cos(a)),
                                              (x + 0.070 * math.sin(a), 0.025 + 0.11, 0.070 * math.cos(a)),
                                              (x + 0.024 * math.sin(a), 0.025 + 0.20, 0.024 * math.cos(a))], 0.004, n_seg=4)
        m.add_cylinder("resin_bung", 0.016, 0.019, 0.025, n_seg=8, center=(x, 0.025 + 0.25, 0.0))
    _fin(props, m, 0.5, (0.35, 0.5))


def _eggs(stacks) -> None:
    # marsh_bird_egg_straw_crate: a slatted crate, straw-bedded; the giant speckled marsh-emu eggs stand in the bottom tier,
    # hens' eggs stand in a divided tray above. stack: an egg the piece (a hen's egg 61 g, a marsh-emu's 0.6 kg), the
    # bottom tier first
    st = W.Stack("marsh_bird_egg_straw_crate", n_variants=2, solid="egg")
    Wc, Dc, Hc = 0.48, 0.34, 0.22
    W._crate(st.base, "t2_crate_light", Wc, Dc, Hc, slats=3, post=0.035)
    st.base.add_box("straw_nest", (Wc - 0.05, 0.02, Dc - 0.05), center=(0.0, 0.03, 0.0))
    ty = 0.185
    st.base.add_box("t2_crate_light", (Wc - 0.05, 0.010, Dc - 0.05), center=(0.0, ty - 0.005, 0.0))
    for sx in (-1.0, 1.0):
        st.base.add_box("t2_crate_light", (0.014, 0.020, Dc - 0.08), center=(sx * (Wc * 0.5 - 0.035), ty - 0.020, 0.0))
    st.base.add_box("straw_nest", (Wc - 0.07, 0.006, Dc - 0.07), center=(0.0, ty + 0.003, 0.0))
    for i in range(1, 6):
        st.base.add_box("t2_crate_light", (0.004, 0.026, Dc - 0.07), center=(-0.195 + 0.065 * i, ty + 0.013, 0.0))
    for j in range(1, 4):
        st.base.add_box("t2_crate_light", (Wc - 0.07, 0.026, 0.004), center=(0.0, ty + 0.013, -0.135 + 0.0675 * j))
    hen, emu = st.pieces[1], st.pieces[0]
    emu.add_ellipsoid("t2_egg_emu", (0.044, 0.066, 0.044), center=(0.0, 0.066, 0.0), n_seg=8, n_rings=4)
    hen.add_ellipsoid("t2_egg_hen", (0.022, 0.029, 0.022), center=(0.0, 0.029, 0.0), n_seg=6, n_rings=4)
    for gz in range(3):
        for gx in range(4):
            st.slot(-0.15 + 0.10 * gx, 0.04, -0.095 + 0.095 * gz, 0.3 * gx + gz, 0)
    for gz in range(4):
        for gx in range(6):
            st.slot(-0.1625 + 0.065 * gx, ty + 0.006, -0.10 + 0.0675 * gz, 0.0, 1)
    stacks.append((st, _stack_socks(0.45, (0.3, 0.5))))


def _milk(props) -> None:
    # sealed_dairy_milk_churns: two tinned dairy churns, copper-banded, lidded and knobbed, on a rimmed wooden tray with
    # hand-holds
    m = PMB("sealed_dairy_milk_churns")
    Wt, Dt = 0.50, 0.27
    m.add_box("timber_stave", (Wt, 0.022, Dt), center=(0.0, 0.011, 0.0))
    for sz in (-1.0, 1.0):
        m.add_box("timber_stave", (Wt, 0.03, 0.014), center=(0.0, 0.037, sz * (Dt * 0.5 - 0.007)))
    for sx in (-1.0, 1.0):
        m.add_box("timber_stave", (0.014, 0.05, Dt - 0.028), center=(sx * (Wt * 0.5 - 0.007), 0.047, 0.0))
    body = [(0.0, 0.0), (0.104, 0.0), (0.110, 0.008), (0.110, 0.245), (0.100, 0.265), (0.064, 0.305), (0.058, 0.325),
            (0.064, 0.33), (0.0, 0.33)]
    for x in (-0.122, 0.122):
        y0 = 0.022
        m.add_lathe("t2_churn_tin", body, n_seg=18, offset=(x, y0, 0.0))
        for y in (0.02, 0.235):
            m.add_torus("copper_hammered", 0.112, 0.006, n_maj=18, n_min=4, offset=(x, y0 + y, 0.0))
        m.add_cylinder("t2_churn_tin", 0.072, 0.070, 0.022, n_seg=16, center=(x, y0 + 0.341, 0.0))
        m.add_cylinder("t2_churn_tin", 0.015, 0.022, 0.018, n_seg=8, center=(x, y0 + 0.361, 0.0))
        for sz in (-1.0, 1.0):
            a0 = 0.0 if sz > 0 else math.pi
            m.add_torus("oiled_iron", 0.030, 0.006, n_maj=10, n_min=4, axis="x", arc0=a0, arc1=a0 + math.pi,
                        offset=(x, y0 + 0.262, sz * 0.085))
    _fin(props, m, 0.35, (0.24, 0.35))


def _medicine(props) -> None:
    # apothecary_antiscurvy_chest: a herbalist's chest, two drawers in front, the lid open past upright and lined in green
    # baize; inside a grid of twelve cells: corked phials of rimdew and gill-salve tinctures, ginseng roots, salve tins
    m = PMB("apothecary_antiscurvy_chest")
    Wc, Dc, Hc, t = 0.44, 0.30, 0.20, 0.016
    m.add_box("t2_apoth_wood", (Wc, t, Dc), center=(0.0, t * 0.5, 0.0))
    for sz in (-1.0, 1.0):
        m.add_box("t2_apoth_wood", (Wc, Hc, t), center=(0.0, Hc * 0.5, sz * (Dc - t) * 0.5))
    for sx in (-1.0, 1.0):
        m.add_box("t2_apoth_wood", (t, Hc, Dc - 2 * t), center=(sx * (Wc - t) * 0.5, Hc * 0.5, 0.0))
    fl = 0.095
    m.add_box("baize_felt", (Wc - 2 * t, 0.008, Dc - 2 * t), center=(0.0, fl, 0.0))
    # two drawer fronts and knobs, proud of the chest's front below the compartments
    for x in (-0.105, 0.105):
        m.add_box("hardwood_dark", (0.19, 0.064, 0.008), center=(x, 0.052, Dc * 0.5 + 0.004))
        m.add_cylinder("brass_machined", 0.009, 0.011, 0.014, n_seg=8, axis="z", center=(x, 0.052, Dc * 0.5 + 0.014))
    for sx in (-1.0, 1.0):
        for sy in (0.012, Hc - 0.012):
            m.add_box("brass_machined", (0.028, 0.024, 0.028), center=(sx * (Wc * 0.5 - 0.012), sy, Dc * 0.5 - 0.012))
    # the cells
    ci = (Wc - 2 * t) / 4.0
    cj = (Dc - 2 * t) / 3.0
    for i in range(1, 4):
        m.add_box("t2_apoth_wood", (0.006, Hc - fl - 0.02, Dc - 2 * t), center=(-0.204 + ci * i, fl + (Hc - fl - 0.02) * 0.5, 0.0))
    for j in range(1, 3):
        m.add_box("t2_apoth_wood", (Wc - 2 * t, Hc - fl - 0.02, 0.006), center=(0.0, fl + (Hc - fl - 0.02) * 0.5, -0.134 + cj * j))
    phial = [(0.0, 0.0), (0.013, 0.0), (0.013, 0.058), (0.006, 0.07), (0.006, 0.08), (0.0, 0.08)]
    rng = np.random.default_rng(2901)
    for i in range(4):
        for j in range(3):
            cx = -0.204 + ci * (i + 0.5)
            cz = -0.134 + cj * (j + 0.5)
            kind = (i + 2 * j) % 4
            if kind in (0, 2):
                tile = "t2_phial_amber" if kind == 0 else "t2_phial_green"
                for dx in (-0.02, 0.02):
                    m.add_lathe(tile, phial, n_seg=6, offset=(cx + dx, fl + 0.004, cz))
                    m.add_cylinder("resin_bung", 0.0065, 0.0075, 0.014, n_seg=6, center=(cx + dx, fl + 0.004 + 0.085, cz))
            elif kind == 1:
                for k in range(3):
                    a = float(rng.uniform(-0.6, 0.6))
                    m.add_ellipsoid("t2_ginseng", (0.04, 0.010, 0.012), center=(cx, fl + 0.012 + 0.012 * k, cz + 0.02 * (k - 1)),
                                    n_seg=6, n_rings=3, wobble_seed=2910 + 3 * i + j + k, wobble_amp=0.25, rot=B._rot_y(a))
            else:
                for k in range(2):
                    m.add_cylinder("tin_pewter", 0.03, 0.03, 0.016, n_seg=10, center=(cx, fl + 0.012 + 0.017 * k, cz))
    th = math.radians(100.0)
    R = B._rot_x(-th)
    hinge = np.array([0.0, Hc, -Dc * 0.5], np.float32)
    m.add_box("t2_apoth_wood", (Wc, 0.02, Dc), center=tuple(hinge + R @ np.array([0.0, 0.010, Dc * 0.5], np.float32)), rot=R)
    m.add_box("baize_felt", (Wc - 0.04, 0.004, Dc - 0.04), center=tuple(hinge + R @ np.array([0.0, -0.002, Dc * 0.5], np.float32)), rot=R)
    for sx in (-1.0, 1.0):
        _vloop(m, "brass_machined", 0.035, 0.006, sx, (sx * (Wc * 0.5 - 0.004), Hc * 0.7, 0.0))
    _fin(props, m, 0.25, (0.3, 0.25))
