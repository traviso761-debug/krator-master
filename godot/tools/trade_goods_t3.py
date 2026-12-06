#!/usr/bin/env python3
"""
godot/tools/trade_goods_t3.py: batch T3 of the trade goods wave (craft, textiles, arms, luxuries and regional
specialties, 17 goods).

Assembled and exported by build_trade_goods_wave.py (`--only T3` builds this batch alone). Every prop is built at its
own natural size (no envelope scaling), in its real package. Almanac folios, cheese wheels, glass panes and bottles,
plaid bolts and tusks and horns are stacks (pieces laid at slots in fill order, each piece's mass its volume x its
solid's density); the rest are parcels, their holds measured off the inside.

Long goods are built at their real length (LONG), never shrunk into the cart-bed grid: the knocked-down furniture's
panels, the sword blades, the tusks and the hull ribs and keel scarf. ship-hulls is not cargo (a hull moves afloat and
the catalog refuses it as cargo): its prop is dock dressing at real length and has no HOLDS entry.

The chests are told apart at a glance:
  almanacs   a low mahogany chest, brass-strapped, lid open on a brass eclipse dial, folios in two piles
  goldwork   a crimson Xanadu lacquer chest, gilt corner plates, lid open on red velvet, prayer wheels and filigree
  wormwick   a small black lacquer caddy, lid open, bundles of dried caterpillar fungus, a silver steelyard on it
  opium      a mango-wood chest with a two-leaf lid folded back, red poppy bosses, foil-wrapped resin balls
  oversea    a sea-blue lacquer strongbox, shut, iron-banded, nacre inlay, cords and state wax seals across the lid
  clothes    a waxed-canvas trunk, leather straps, lid back, folded silk robes and a rolled yellow oilskin
"""

from __future__ import annotations

import math

import numpy as np

import build_trade_goods_wave as W

B = W.B
PMB = W.PropMeshBuilder
TAU = math.tau

GOODS = {
    "almanacs": "jimjam_long_count_almanac_chest",
    "fine-ceramics": "jimjam_painted_kilnware_crate",
    "cheese": "waxed_highland_cheese_rack",
    "wormwick": "wormwick_fungus_lacquer_caddy",
    "goldwork": "xanadu_goldwork_prayer_chest",
    "furniture": "knockdown_lacquered_joinery_crate",
    "glass": "crown_glass_pane_and_bottle_crate",
    "plaid": "talovolci_checked_plaid_bale",
    "weapons": "forged_arms_rack_crate",
    "clothes": "tailored_garment_wardrobe_trunk",
    "opium": "xanadu_skypoppy_opium_chest",
    "armor": "cuirass_and_helm_armory_crate",
    "cushion-wool": "tiguantin_cushion_wool_bale",
    "ivory": "kimr_mammoth_ivory_horn_cradle",
    "abyss-lac": "east_abyss_lac_amber_crate",
    "ship-hulls": "shipyard_hull_rib_keel_bundle",
    "oversea-luxuries": "farport_pelagic_monopoly_strongbox",
}

# the stack pieces' solids (kg/m3): a bound folio (paper and boards, 750), cheese (1100), soda-lime glass (2500, the
# bottle drawn hollow so its volume is its glass), woollen cloth folded in a bolt (450), ivory (1850; the horns drawn
# as hollow sheaths 6 mm thick, so their mass is a horn's)
SOLIDS = {"t3_folio": 750.0, "t3_cheese": 1100.0, "t3_glass": 2500.0, "t3_plaid": 450.0, "t3_ivory": 1850.0}

HOLDS = {
    # prop: (holds_m3, holds_kg), measured off each prop's own inside
    "jimjam_painted_kilnware_crate": (0.040, 30.0),        # the crate's inside 0.46 x 0.34 x 0.26 in straw
    "wormwick_fungus_lacquer_caddy": (0.011, 10.0),        # the caddy's inside 0.34 x 0.22 x 0.15
    "xanadu_goldwork_prayer_chest": (0.0171, 40.0),        # the velvet well 0.46 x 0.26 x 0.14
    "knockdown_lacquered_joinery_crate": (0.352, 60.0),    # the panel crate's inside 1.24 x 0.40 x 0.71
    "forged_arms_rack_crate": (0.064, 50.0),               # the slotted crate's inside 1.18 x 0.38 x 0.22 less the racks
    "tailored_garment_wardrobe_trunk": (0.024, 30.0),      # the trunk's inside 0.51 x 0.25 x 0.19
    "xanadu_skypoppy_opium_chest": (0.0185, 40.0),         # the chest's inside 0.44 x 0.28 x 0.15 (two tiers of balls)
    "cuirass_and_helm_armory_crate": (0.089, 60.0),        # the padded crate's inside 0.56 x 0.42 x 0.38
    "tiguantin_cushion_wool_bale": (0.045, 25.0),          # the awayo bundle's fleece, about 0.50 x 0.38 x 0.36 rounded
    "east_abyss_lac_amber_crate": (0.029, 35.0),           # four 6 L jars of lac and the amber tray
    "farport_pelagic_monopoly_strongbox": (0.024, 30.0),   # the strongbox's inside 0.42 x 0.26 x 0.22
}

LONG = {
    # a knocked-down cabinet's sides and lacquered screen leaves are 1.2 m tall: they stand on edge in a 1.3 m crate
    "knockdown_lacquered_joinery_crate": (1.32, 0.78),
    # an arming-sword blade with its tang is 0.95 m: the slotted transit crate is 1.22 m with the halberd heads' bay,
    # 1.31 m over its rope end-grips
    "forged_arms_rack_crate": (1.32, 0.30),
    # a cow mammoth's tusk runs 1.8 m along its curve: the cradle is 1.7 m
    "kimr_mammoth_ivory_horn_cradle": (1.76, 0.50),
    # a hull's steamed futtocks and keel scarf run 1.5-2.7 m: dock dressing at real length (not cargo)
    "shipyard_hull_rib_keel_bundle": (2.80, 0.62),
}


# ---------------------------------------------------------------- tiles
def tiles(surf, noise) -> None:
    S = noise["S"]
    yy = noise["yy"]
    fa, ff = noise["fbm_a"], noise["fbm_f"]
    grain = noise["grain"]
    xx = yy.reshape(1, -1)
    checks = 0.5 + 0.22 * (((np.sin(TAU * yy * 6.0) > 0) ^ (np.sin(TAU * xx * 6.0) > 0)).astype(np.float32) - 0.5) \
        + 0.12 * np.sin(TAU * xx * 48.0) * np.sin(TAU * yy * 48.0) + 0.08 * ff
    stripes = np.broadcast_to(0.5 + 0.3 * np.sin(TAU * yy * 14.0) + 0.1 * fa, (S, S))
    # almanacs
    surf("t3_folio_leather", "#5C2F1D", 0.62, "hide.leather009", tint=0.78)
    surf("t3_folio_page", "#E4D6B2", 0.80, "paper.parchment", tint=0.70, nrm=1.2)
    surf("t3_mahogany", "#4E2C1C", 0.50, "wood.mahogany", h=grain, tint=0.70)
    # kilnware
    surf("t3_kiln_blue", "#2D5C8E", 0.28, "ceramic.glaze", tint=0.86, nrm=1.0)
    surf("t3_kiln_ochre", "#C88A2C", 0.30, "ceramic.glaze", tint=0.86, nrm=1.0)
    surf("t3_kiln_white", "#ECE4D2", 0.26, "ceramic.mask.porcelain", h=stripes, tint=0.86, nrm=1.4)
    surf("t3_kiln_tile", "#B66A3E", 0.34, "tile.kashi.teal_relief", tint=0.45, nrm=2.0)
    # cheese
    surf("t3_cheese_wax", "#A3261E", 0.36, "wax.candle", tint=0.86, nrm=1.0)
    surf("t3_cheese_smoked", "#8A5626", 0.62, "food.crust", tint=0.78, nrm=2.0)
    surf("t3_rack_wood", "#9C7A52", 0.74, "wood.old_wooden_floor_02", h=grain, tint=0.62)
    # wormwick
    surf("t3_wormwick_body", "#C48C3E", 0.66, "organic.husk.dry", tint=0.80, nrm=2.6)
    surf("t3_wormwick_stroma", "#3C2C20", 0.70, "organic.fungus.stalk", tint=0.80, nrm=2.0)
    surf("t3_lacquer_black", "#1B1513", 0.22, "wood.lacquer", tint=0.80, nrm=0.8)
    surf("t3_thread_red", "#B02420", 0.70, "fibre.rope", tint=0.82)
    # goldwork
    surf("t3_velvet_red", "#701222", 0.88, "cloth.velvet", tint=0.80)
    surf("t3_gilt", "#D6AA3E", 0.30, "metal.gilt.leaf", metal=True, met=0.95, tint=0.55)
    surf("t3_lacquer_crimson", "#7C2416", 0.28, "wood.lacquer.crimson", tint=0.65, nrm=1.0)
    # furniture
    surf("t3_kauri", "#C99C60", 0.56, "wood.timber", h=grain, tint=0.70)
    surf("t3_nacre_inlay", "#DCD8CE", 0.24, "shell.nacre", tint=0.45, nrm=1.0)
    surf("t3_felt_strap", "#5E5446", 0.92, "cloth.felt", tint=0.75)
    surf("t3_pine", "#C4A272", 0.72, "wood.softwood", h=grain)
    # glass
    surf("t3_crown_glass", "#CFE4DA", 0.10, "glass.clear", tint=0.60, nrm=0.6)
    surf("t3_bottle_green", "#2C6436", 0.14, "glass.bottle", tint=0.70, nrm=0.6)
    # plaid: a three-dye check (the weave and the sett in the relief), with the cross-stripe bands as cloth too
    surf("t3_plaid_red", "#8C1E22", 0.90, "cloth.wool", h=checks, tint=0.78, nrm=2.8)
    surf("t3_plaid_green", "#21523A", 0.90, "cloth.wool", h=checks, tint=0.78, nrm=2.8)
    surf("t3_plaid_blue", "#28396A", 0.90, "cloth.wool", h=checks, tint=0.78, nrm=2.8)
    surf("t3_plaid_yellow", "#C6A03A", 0.88, "cloth.wool", tint=0.80)
    # arms
    surf("t3_blade_steel", "#A9AEB3", 0.30, "metal.steel.hammered", metal=True, met=0.90, tint=0.55)
    surf("t3_oiled_crate", "#6E5034", 0.62, "wood.timber", h=grain, tint=0.75)
    # clothes
    surf("t3_waxed_canvas", "#6C6244", 0.62, "cloth.canvas.oiled", tint=0.75)
    surf("t3_strap_leather", "#4A2C1A", 0.58, "hide.leather033c", tint=0.75)
    surf("t3_silk_jade", "#3C8A78", 0.38, "cloth.silk", tint=0.80, nrm=1.0)
    surf("t3_silk_saffron", "#D29A2A", 0.38, "cloth.silk", tint=0.80, nrm=1.0)
    surf("t3_silk_plum", "#5C2A4C", 0.38, "cloth.silk.shot", tint=0.80, nrm=1.0)
    surf("t3_oilskin_yellow", "#C9A436", 0.44, "cloth.oilskin.tarred_seams", tint=0.72)
    # opium
    surf("t3_mango_wood", "#8A6440", 0.66, "wood.medieval_wood", h=grain, tint=0.70)
    surf("t3_foil", "#BAB6AA", 0.28, "metal.foil002", metal=True, met=0.85, tint=0.55, nrm=2.6)
    surf("t3_poppy_red", "#B2281E", 0.50, "wood.painted", tint=0.85)
    surf("t3_resin_dark", "#2E1E14", 0.50, "wax.machine", tint=0.82)
    # armour
    surf("t3_cuirass_steel", "#B2B6BA", 0.26, "armor.republic.cuirass_steel", metal=True, met=0.92, tint=0.50)
    surf("t3_padding", "#B7A684", 0.90, "cloth.quilted", tint=0.70)
    # cushion-wool: the awayo's stripes, the puna fleece
    surf("t3_cushion_fleece", "#F0E9DC", 0.94, "surface.fleece", tint=0.60, nrm=3.0)
    surf("t3_awayo_red", "#A6243A", 0.86, "cloth.weave.plain", h=stripes, tint=0.80)
    surf("t3_awayo_ochre", "#D69A30", 0.86, "cloth.weave.plain", tint=0.80)
    surf("t3_awayo_teal", "#2A7A76", 0.86, "cloth.weave.plain", tint=0.80)
    surf("t3_awayo_black", "#2A2220", 0.86, "cloth.weave.plain", tint=0.80)
    # ivory
    surf("t3_ivory", "#E2D2AE", 0.40, "bone.ivory", tint=0.60, nrm=1.4)
    surf("t3_horn", "#3E3428", 0.38, "bone.horn", tint=0.62, nrm=1.6)
    # abyss-lac
    surf("t3_stoneware_dark", "#4A4440", 0.40, "ceramic.glaze", tint=0.82, nrm=1.4)
    surf("t3_lac_crimson", "#8C1A1E", 0.30, "wood.kundal.abysslac", tint=0.60, nrm=1.0)
    surf("t3_amber", "#C27A1C", 0.18, "rock.amber.blueearth", tint=0.55, nrm=1.0)
    surf("t3_sawdust", "#C8A878", 0.92, "organic.husk.dry", tint=0.60, nrm=2.6)
    # ship-hulls
    surf("t3_steamed_oak", "#8C6C46", 0.70, "wood.timber", h=grain)
    surf("t3_keel_oak", "#5E4430", 0.72, "wood.beam", h=grain, tint=0.68)
    surf("t3_bronze", "#9A6A34", 0.40, "metal.bronze.cast", metal=True, met=0.90, tint=0.55)
    surf("t3_tar", "#18120E", 0.46, "wood.tarred", tint=0.70)
    # oversea-luxuries
    surf("t3_sea_lacquer", "#1C3A4A", 0.24, "wood.lacquer", tint=0.80, nrm=0.8)
    surf("t3_nacre", "#DDE2DE", 0.20, "shell.nacre.b", tint=0.40, nrm=1.0)
    surf("t3_seal_wax", "#7A1418", 0.40, "wax.candle", tint=0.86, nrm=1.2)


# ---------------------------------------------------------------- helpers
def _fin(props, m: PMB, front_y: float, tie=(0.3, 0.3)) -> None:
    """the prop at its own size (centred, min_y 0) with its three sockets: emblem on the front, seal on top, tie aside"""
    def socks(w):
        return W._socks((0.0, front_y * w[2], w[1] / 2), (0.0, w[2], 0.0), (tie[0] * w[0], tie[1] * w[2], w[1] / 2))
    wdh, sk, _ = W._natural(m, socks)
    props.append((m.name, wdh, m, sk))


def _stack_socks(front_y: float, tie=(0.3, 0.3)):
    return lambda w: W._socks((0.0, front_y * w[2], w[1] / 2), (0.0, w[2], 0.0), (tie[0] * w[0], tie[1] * w[2], w[1] / 2))


def _grip(m: PMB, tile: str, r: float, minor: float, side: float, at) -> None:
    """a level half-loop (a rope grip) standing out from an end face, on the +x side (side 1) or -x (side -1)"""
    a0 = 0.0 if side > 0 else math.pi
    m.add_torus(tile, r, minor, n_maj=10, n_min=4, axis="y", arc0=a0, arc1=a0 + math.pi, offset=at)


def _vloop(m: PMB, tile: str, r: float, minor: float, side: float, at) -> None:
    """an upright half-loop (a handle) standing out sideways on the +x side (side 1) or -x (side -1)"""
    a0 = -0.5 * math.pi if side > 0 else 0.5 * math.pi
    m.add_torus(tile, r, minor, n_maj=10, n_min=4, axis="z", arc0=a0, arc1=a0 + math.pi, offset=at)


def _open_box(m: PMB, tile: str, w: float, d: float, h: float, t: float, y0: float = 0.0) -> None:
    """a box with no lid: floor and four walls (the end walls trimmed between the long ones)"""
    m.add_box(tile, (w, t, d), center=(0.0, y0 + t * 0.5, 0.0))
    for sz in (-1.0, 1.0):
        m.add_box(tile, (w, h, t), center=(0.0, y0 + h * 0.5, sz * (d - t) * 0.5))
    for sx in (-1.0, 1.0):
        m.add_box(tile, (t, h, d - 2 * t), center=(sx * (w - t) * 0.5, y0 + h * 0.5, 0.0))


def _lid(m: PMB, tile: str, w: float, d: float, t: float, hinge_y: float, hinge_z: float, deg: float, lining=None):
    """a flat lid hinged along its back edge at (hinge_y, hinge_z), opened `deg` degrees; returns its rotation and hinge"""
    R = B._rot_x(-math.radians(deg))
    hinge = np.array([0.0, hinge_y, hinge_z], np.float32)
    m.add_box(tile, (w, t, d), center=tuple(hinge + R @ np.array([0.0, t * 0.5, d * 0.5], np.float32)), rot=R)
    if lining:
        m.add_box(lining, (w - 0.04, 0.004, d - 0.04), center=tuple(hinge + R @ np.array([0.0, -0.002, d * 0.5], np.float32)), rot=R)
    return R, hinge


def _frame(T0: np.ndarray) -> np.ndarray:
    up = np.array([0.0, 1.0, 0.0])
    if abs(float(np.dot(T0, up))) > 0.9:
        up = np.array([1.0, 0.0, 0.0])
    n1 = np.cross(T0, up)
    return n1 / np.linalg.norm(n1)


def _sweep(m: PMB, tile: str, pts, radii, n_seg: int = 10, cap0: bool = True, cap1: bool = True, inward: bool = False,
           ring_off: float = 0.0, sq: tuple = (1.0, 1.0)) -> None:
    """a tube swept along a polyline (parallel-transport frame), closed at its ends unless told not to; `inward` turns its
    normals in (the inner wall of a hollow horn); `sq` stretches the section along the frame's two axes"""
    P = np.asarray(pts, np.float64)
    N = len(P)
    T = np.empty_like(P)
    for i in range(N):
        d = P[min(i + 1, N - 1)] - P[max(i - 1, 0)]
        T[i] = d / np.linalg.norm(d)
    n1 = _frame(T[0])
    pos, nrm, uv = [], [], []
    rings = []
    for i in range(N):
        n1 = n1 - np.dot(n1, T[i]) * T[i]
        n1 /= np.linalg.norm(n1)
        n2 = np.cross(T[i], n1)
        rings.append((n1.copy(), n2.copy()))
        for j in range(n_seg + 1):
            a = TAU * j / n_seg + ring_off
            dd = math.cos(a) * n1 * sq[0] + math.sin(a) * n2 * sq[1]
            nn = math.cos(a) * n1 / sq[0] + math.sin(a) * n2 / sq[1]
            pos.append(P[i] + radii[i] * dd)
            nrm.append(-nn if inward else nn)
            uv.append((j / n_seg, i / max(N - 1, 1)))
    idx = []
    s = n_seg + 1
    for i in range(N - 1):
        for j in range(n_seg):
            a = i * s + j
            idx += [a, a + 1, a + s + 1, a, a + s + 1, a + s]
    for end, on in ((0, cap0), (N - 1, cap1)):
        if not on:
            continue
        sgn = -1.0 if end == 0 else 1.0
        if inward:
            sgn = -sgn
        c = len(pos)
        pos.append(P[end])
        nrm.append(sgn * T[end])
        uv.append((0.5, 0.5))
        for j in range(n_seg + 1):
            pos.append(pos[end * s + j])
            nrm.append(sgn * T[end])
            uv.append((0.5 + 0.5 * math.cos(TAU * j / n_seg), 0.5 + 0.5 * math.sin(TAU * j / n_seg)))
        for j in range(n_seg):
            idx += [c, c + 1 + j, c + 2 + j]
    m.add_raw(tile, np.asarray(pos, np.float32), np.asarray(nrm, np.float32), np.asarray(uv, np.float32),
              np.asarray(idx, np.uint32))
    return rings


def _rim(m: PMB, tile: str, p0, t0, frame, r_in: float, r_out: float, n_seg: int) -> None:
    """the flat ring closing a hollow sweep's open end (facing back along -t0)"""
    n1, n2 = frame
    pos, nrm, uv, idx = [], [], [], []
    for j in range(n_seg + 1):
        a = TAU * j / n_seg
        d = math.cos(a) * n1 + math.sin(a) * n2
        pos += [np.asarray(p0) + r_out * d, np.asarray(p0) + r_in * d]
        nrm += [-np.asarray(t0), -np.asarray(t0)]
        uv += [(j / n_seg, 0.0), (j / n_seg, 1.0)]
    for j in range(n_seg):
        a = 2 * j
        idx += [a, a + 2, a + 3, a, a + 3, a + 1]
    m.add_raw(tile, np.asarray(pos, np.float32), np.asarray(nrm, np.float32), np.asarray(uv, np.float32),
              np.asarray(idx, np.uint32))


def _stadium(depth: float, h: float, n: int = 5):
    """a folded bolt's section (x = depth, y = height): square at the selvedge (-x), rounded at the fold (+x)"""
    r = h * 0.5
    pts = [(-depth * 0.5, 0.0), (depth * 0.5 - r, 0.0)]
    for k in range(1, n):
        a = -0.5 * math.pi + math.pi * k / n
        pts.append((depth * 0.5 - r + r * math.cos(a), r + r * math.sin(a)))
    pts += [(depth * 0.5 - r, h), (-depth * 0.5, h)]
    return pts


# ---------------------------------------------------------------- the props
def build(props, stacks, storages) -> None:
    _almanacs(stacks)
    _kilnware(props)
    _cheese(stacks)
    _wormwick(props)
    _goldwork(props)
    _furniture(props)
    _glass(stacks)
    _plaid(stacks)
    _weapons(props)
    _clothes(props)
    _opium(props)
    _armor(props)
    _cushion_wool(props)
    _ivory(stacks)
    _abyss_lac(props)
    _ship_hulls(props)
    _oversea(props)


def _almanacs(stacks) -> None:
    # jimjam_long_count_almanac_chest: a low mahogany chest bound in brass straps and corners, its lid open past upright
    # on a brass eclipse dial (rings and pointer, no figures); inside, leather-bound folios of eclipse tables and Long
    # Count contract calendars in two piles. stack: the chest the base, a folio the piece (0.22 x 0.27 x 0.024 m, 1.07 kg)
    st = W.Stack("jimjam_long_count_almanac_chest", n_variants=2, solid="t3_folio")
    Wc, Dc, Hc, t = 0.50, 0.32, 0.17, 0.016
    b = st.base
    _open_box(b, "t3_mahogany", Wc, Dc, Hc, t)
    for x in (-0.17, 0.17):
        b.add_box("brass_machined", (0.03, Hc + 0.004, 0.004), center=(x, Hc * 0.5, Dc * 0.5 + 0.002))
        b.add_box("brass_machined", (0.03, Hc + 0.004, 0.004), center=(x, Hc * 0.5, -Dc * 0.5 - 0.002))
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            b.add_box("brass_machined", (0.034, 0.034, 0.034), center=(sx * (Wc * 0.5 - 0.015), 0.017, sz * (Dc * 0.5 - 0.015)))
        _vloop(b, "brass_machined", 0.03, 0.005, sx, (sx * (Wc * 0.5 + 0.002), Hc * 0.62, 0.0))
    b.add_box("brass_machined", (0.05, 0.04, 0.006), center=(0.0, Hc - 0.025, Dc * 0.5 + 0.003))
    R, hinge = _lid(b, "t3_mahogany", Wc, Dc, 0.02, Hc, -Dc * 0.5, 98.0)
    # the eclipse dial set in the lid's inside: two rings, a disc, a pointer
    c = hinge + R @ np.array([0.0, -0.002, Dc * 0.5], np.float32)
    nrm_in = R @ np.array([0.0, -1.0, 0.0], np.float32)
    c = c + 0.004 * nrm_in
    b.add_cylinder("brass_machined", 0.11, 0.11, 0.004, n_seg=20, center=tuple(c), rot=R)
    b.add_torus("t3_mahogany", 0.075, 0.004, n_maj=20, n_min=3, rot=R, offset=tuple(c + 0.002 * nrm_in))
    b.add_torus("t3_mahogany", 0.045, 0.003, n_maj=16, n_min=3, rot=R, offset=tuple(c + 0.002 * nrm_in))
    b.add_box("t3_mahogany", (0.004, 0.003, 0.10), center=tuple(c + 0.003 * nrm_in + R @ np.array([0.0, 0.0, 0.03], np.float32)),
              rot=R @ B._rot_y(0.6))
    for x in (-0.17, 0.17):
        b.add_box("brass_machined", (0.03, 0.004, Dc), center=tuple(hinge + R @ np.array([x, 0.022, Dc * 0.5], np.float32)), rot=R)
    # the folio: boards in leather, the page block showing on three sides; variant 1 the darker calendar folio
    for v in range(2):
        pc = st.pieces[v]
        tile = "t3_folio_leather" if v == 0 else "t3_mahogany"
        pc.add_box(tile, (0.22, 0.004, 0.27), center=(0.0, 0.002, 0.0))
        pc.add_box("t3_folio_page", (0.212, 0.016, 0.262), center=(-0.002, 0.012, 0.0))
        pc.add_box(tile, (0.22, 0.004, 0.27), center=(0.0, 0.022, 0.0))
        pc.add_box(tile, (0.008, 0.024, 0.27), center=(-0.106, 0.012, 0.0))
    for k in range(5):
        for x in (-0.115, 0.115):
            st.slot(0.983 * x + 0.003 * (k % 2), t + 0.024 * k, 0.0, 0.03 * ((k + int(x > 0)) % 3 - 1) + (0.0 if x < 0 else math.pi),
                    1 if (k + int(x > 0)) % 3 == 2 else 0)
    stacks.append((st, _stack_socks(0.25, (0.3, 0.2))))


def _kilnware(props) -> None:
    # jimjam_painted_kilnware_crate: a slatted crate in straw; nested glazed bowls (cobalt and ochre), painted tiles stood
    # on edge, two pilgrim flasks lying in the straw
    m = PMB("jimjam_painted_kilnware_crate")
    Wc, Dc, Hc = 0.50, 0.38, 0.26
    W._crate(m, "t3_pine", Wc, Dc, Hc, slats=3, post=0.035)
    m.add_box("straw_nest", (Wc - 0.05, 0.10, Dc - 0.05), center=(0.0, 0.07, 0.0))
    bowl = [(0.0, 0.0), (0.045, 0.0), (0.050, 0.008), (0.095, 0.060), (0.100, 0.066), (0.092, 0.066), (0.044, 0.016),
            (0.0, 0.014)]
    for k, tile in enumerate(("t3_kiln_blue", "t3_kiln_white", "t3_kiln_ochre", "t3_kiln_blue")):
        m.add_lathe(tile, bowl, n_seg=16, offset=(-0.12, 0.12 + 0.018 * k, -0.085))
    # painted tiles on edge in a row
    for k in range(6):
        m.add_box("t3_kiln_tile" if k % 2 == 0 else "t3_kiln_white", (0.012, 0.15, 0.15),
                  center=(0.06 + 0.026 * k, 0.12 + 0.075, -0.07), rot=B._rot_z(0.06 * (k - 2.5)))
    # two pilgrim flasks, lying in the straw at the front
    for k, x in enumerate((-0.11, 0.11)):
        tile = "t3_kiln_white" if k == 0 else "t3_kiln_ochre"
        m.add_ellipsoid(tile, (0.07, 0.032, 0.07), center=(x, 0.15, 0.10), n_seg=12, n_rings=5)
        side = -1.0 if k == 0 else 1.0
        m.add_cylinder(tile, 0.016, 0.014, 0.04, n_seg=8, axis="x", center=(x + side * 0.085, 0.15, 0.10))
        m.add_cylinder("resin_bung", 0.012, 0.012, 0.016, n_seg=6, axis="x", center=(x + side * 0.11, 0.15, 0.10))
    for k in range(8):
        m.add_ellipsoid("straw_nest", (0.05, 0.014, 0.03), center=(-0.19 + 0.055 * k, 0.13, 0.02 if k % 2 else 0.16),
                        n_seg=6, n_rings=3, wobble_seed=3100 + k, wobble_amp=0.3)
    _fin(props, m, 0.35, (0.3, 0.3))


def _cheese(stacks) -> None:
    # waxed_highland_cheese_rack: a slatted aging rack of three shelves; red-waxed alpine wheels and the odd smoked one.
    # stack: the rack the base, a wheel the piece (0.26 m across, 0.08 m thick, about 4.4 kg), the bottom shelf first
    st = W.Stack("waxed_highland_cheese_rack", n_variants=2, solid="t3_cheese")
    Wr, Dr, Hr = 0.60, 0.30, 0.46
    b = st.base
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            b.add_box("t3_rack_wood", (0.03, Hr, 0.03), center=(sx * (Wr - 0.03) * 0.5, Hr * 0.5, sz * (Dr - 0.03) * 0.5))
    shelves = (0.02, 0.165, 0.31)
    for y in shelves:
        for z in (-0.10, -0.035, 0.035, 0.10):
            b.add_box("t3_rack_wood", (Wr - 0.06, 0.016, 0.045), center=(0.0, y + 0.008, z))
        for sz in (-1.0, 1.0):
            b.add_box("t3_rack_wood", (Wr, 0.024, 0.02), center=(0.0, y - 0.004, sz * (Dr * 0.5 - 0.01)))
    b.add_box("t3_rack_wood", (Wr, 0.03, 0.02), center=(0.0, Hr - 0.015, -(Dr * 0.5 - 0.01)))
    wheel = [(0.0, 0.0), (0.118, 0.0), (0.128, 0.012), (0.132, 0.040), (0.128, 0.068), (0.118, 0.080), (0.0, 0.080)]
    st.pieces[0].add_lathe("t3_cheese_wax", wheel, n_seg=20)
    st.pieces[1].add_lathe("t3_cheese_smoked", wheel, n_seg=20)
    for si, y in enumerate(shelves):
        for x in (-0.142, 0.142):
            v = 1 if (si == 1 and x > 0) or (si == 2 and x < 0) else 0
            st.slot(x, y + 0.016, 0.0, 0.5 * si + x, v)
    stacks.append((st, _stack_socks(0.15, (0.3, 0.6))))


def _wormwick(props) -> None:
    # wormwick_fungus_lacquer_caddy: a small black lacquer caddy, its lid back; inside, on paper, bundles of dried
    # caterpillar fungus (golden bodies, dark stalks) tied with red thread; a silver steelyard and its pan laid across
    m = PMB("wormwick_fungus_lacquer_caddy")
    Wc, Dc, Hc, t = 0.38, 0.26, 0.18, 0.014
    _open_box(m, "t3_lacquer_black", Wc, Dc, Hc, t)
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("coin_silver", (0.022, Hc + 0.004, 0.022), center=(sx * (Wc * 0.5 - 0.009), Hc * 0.5, sz * (Dc * 0.5 - 0.009)))
    m.add_box("t3_folio_page", (Wc - 2 * t, 0.006, Dc - 2 * t), center=(0.0, 0.11, 0.0))
    m.add_box("t3_lacquer_black", (Wc - 2 * t, 0.10, Dc - 2 * t), center=(0.0, 0.06, 0.0))
    rng = np.random.default_rng(3301)
    for bi, (bx, bz) in enumerate(((-0.10, -0.06), (0.0, -0.06), (0.10, -0.06), (-0.06, 0.05), (0.06, 0.05))):
        for k in range(7):
            x0 = bx + float(rng.uniform(-0.012, 0.012))
            z0 = bz - 0.045
            y0 = 0.118 + 0.007 * (k % 3)
            yaw = float(rng.uniform(-0.15, 0.15))
            p0 = (x0, y0, z0)
            p1 = (x0 + 0.06 * math.sin(yaw) * 0.3, y0 + 0.003, z0 + 0.055)
            p2 = (x0 + 0.06 * math.sin(yaw), y0 + 0.006, z0 + 0.095)
            m.add_tube("t3_wormwick_body", p0, p1, 0.0045, 0.004, n_seg=5)
            m.add_tube("t3_wormwick_stroma", p1, p2, 0.0022, 0.0014, n_seg=4)
        m.add_cylinder("t3_thread_red", 0.016, 0.016, 0.008, n_seg=8, axis="z", center=(bx, 0.124, bz - 0.02),
                       cap_bot=False, cap_top=False, scale_xz=(1.0, 0.55))
    # the steelyard: a silver beam over the front wall, a hook and pan at the short end, the poise on the long arm
    yb = Hc + 0.012
    m.add_tube("coin_silver", (-0.17, yb, 0.10), (0.17, yb, 0.11), 0.004, n_seg=6)
    m.add_cylinder("coin_silver", 0.014, 0.012, 0.026, n_seg=8, center=(0.11, yb - 0.006, 0.108))
    m.add_cylinder("coin_silver", 0.05, 0.045, 0.008, n_seg=14, center=(-0.12, 0.142, 0.04))
    for k in range(3):
        a = TAU * k / 3
        m.add_tube("t3_thread_red", (-0.12 + 0.045 * math.cos(a), 0.146, 0.04 + 0.045 * math.sin(a)), (-0.15, yb, 0.10), 0.0012, n_seg=3)
    R, hinge = _lid(m, "t3_lacquer_black", Wc, Dc, 0.016, Hc, -Dc * 0.5, 100.0, lining="t3_folio_page")
    for x in (-0.12, 0.12):
        m.add_cylinder("coin_silver", 0.006, 0.006, 0.05, n_seg=6, axis="x", center=(x, Hc + 0.003, -Dc * 0.5 - 0.004))
    _fin(props, m, 0.30, (0.3, 0.3))


def _goldwork(props) -> None:
    # xanadu_goldwork_prayer_chest: a crimson Xanadu lacquer chest on a stepped plinth, gilt corner plates, its lid open
    # on red velvet; inside, gilt prayer wheels (drum, spindle, finial) and filigree roundels laid in the velvet
    m = PMB("xanadu_goldwork_prayer_chest")
    Wc, Dc, Hc, t = 0.50, 0.30, 0.19, 0.018
    m.add_box("t3_lacquer_crimson", (Wc + 0.03, 0.03, Dc + 0.03), center=(0.0, 0.015, 0.0))
    _open_box(m, "t3_lacquer_crimson", Wc, Dc, Hc - 0.03, t, y0=0.03)
    m.add_box("t3_velvet_red", (Wc - 2 * t, 0.10, Dc - 2 * t), center=(0.0, 0.03 + 0.05 + 0.01, 0.0))
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("t3_gilt", (0.05, 0.05, 0.004), center=(sx * (Wc * 0.5 - 0.025), Hc - 0.03, sz * (Dc * 0.5 + 0.002)))
            m.add_box("t3_gilt", (0.004, 0.05, 0.05), center=(sx * (Wc * 0.5 + 0.002), Hc - 0.03, sz * (Dc * 0.5 - 0.025)))
        _vloop(m, "t3_gilt", 0.03, 0.005, sx, (sx * (Wc * 0.5 + 0.004), Hc * 0.6, 0.0))
    m.add_cylinder("t3_gilt", 0.03, 0.03, 0.005, n_seg=14, axis="z", center=(0.0, Hc * 0.55, Dc * 0.5 + 0.002))
    m.add_torus("t3_gilt", 0.022, 0.004, n_maj=14, n_min=3, axis="z", offset=(0.0, Hc * 0.55, Dc * 0.5 + 0.005))
    R, hinge = _lid(m, "t3_lacquer_crimson", Wc, Dc, 0.022, Hc, -Dc * 0.5, 100.0, lining="t3_velvet_red")
    yv = 0.03 + 0.10 + 0.01
    # three prayer wheels lying in the velvet: drum, rims, spindle through, finial at the head
    for k, z in enumerate((-0.09, 0.0, 0.09)):
        x0 = -0.08 + 0.02 * k
        m.add_cylinder("t3_gilt", 0.034, 0.034, 0.12, n_seg=10, axis="x", center=(x0, yv + 0.034, z))
        for dx in (-0.062, 0.062):
            m.add_torus("t3_gilt", 0.036, 0.005, n_maj=10, n_min=3, axis="x", offset=(x0 + dx, yv + 0.034, z))
        m.add_cylinder("t3_mahogany", 0.007, 0.007, 0.30, n_seg=6, axis="x", center=(x0 + 0.03, yv + 0.034, z))
        m.add_ellipsoid("t3_gilt", (0.014, 0.012, 0.012), center=(x0 - 0.075, yv + 0.034, z), n_seg=8, n_rings=4)
    # filigree roundels: rings of fine gilt wire round a boss
    for k, (x, z) in enumerate(((0.16, -0.08), (0.16, 0.06))):
        y = yv + 0.004
        m.add_cylinder("t3_gilt", 0.012, 0.012, 0.008, n_seg=10, center=(x, y, z))
        m.add_torus("t3_gilt", 0.04, 0.003, n_maj=18, n_min=3, offset=(x, y, z))
        for j in range(6):
            a = TAU * j / 6
            m.add_torus("t3_gilt", 0.012, 0.0025, n_maj=10, n_min=3, offset=(x + 0.026 * math.cos(a), y, z + 0.026 * math.sin(a)))
    _fin(props, m, 0.4, (0.3, 0.55))


def _furniture(props) -> None:
    # knockdown_lacquered_joinery_crate: a tall open-slat panel crate, 1.3 m long, standing on skids; inside stand the
    # parts of a knocked-down cabinet on edge in straw, held by felt straps: inlaid kauri sides, black lacquered screen
    # leaves with nacre inlay, a bundle of rails and turned legs
    m = PMB("knockdown_lacquered_joinery_crate")
    L, Dc, Hc = 1.30, 0.46, 0.74
    for sz in (-0.16, 0.16):
        m.add_box("t3_pine", (L, 0.05, 0.07), center=(0.0, 0.025, sz))
    m.add_box("t3_pine", (L, 0.02, Dc), center=(0.0, 0.06, 0.0))
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("t3_pine", (0.05, Hc - 0.05, 0.05), center=(sx * (L - 0.05) * 0.5, 0.05 + (Hc - 0.05) * 0.5, sz * (Dc - 0.05) * 0.5))
    for y in (0.20, 0.45, Hc - 0.03):
        for sz in (-1.0, 1.0):
            m.add_box("t3_pine", (L - 0.10, 0.06, 0.018), center=(0.0, y, sz * (Dc * 0.5 - 0.009)))
    for sz in (-1.0, 1.0):
        m.add_tube("t3_pine", (-L * 0.5 + 0.05, 0.10, sz * (Dc * 0.5 - 0.009)), (L * 0.5 - 0.05, Hc - 0.06, sz * (Dc * 0.5 - 0.009)), 0.012, n_seg=4)
    for sx in (-1.0, 1.0):
        for y in (0.25, 0.55):
            m.add_box("t3_pine", (0.018, 0.06, Dc - 0.10), center=(sx * (L * 0.5 - 0.009), y, 0.0))
    m.add_box("straw_nest", (L - 0.10, 0.05, Dc - 0.08), center=(0.0, 0.095, 0.0))
    y0 = 0.07
    ph = 0.62
    # the panels on edge, front to back
    panels = (("t3_kauri", 0.12, 1.18), ("t3_lacquer_black", 0.075, 1.10), ("t3_lacquer_black", 0.045, 1.10),
              ("t3_kauri", 0.0, 1.18), ("t3_lacquer_black", -0.045, 1.10), ("t3_kauri", -0.09, 1.0))
    for k, (tile, z, pl) in enumerate(panels):
        m.add_box(tile, (pl, ph - 0.02 * (k % 2), 0.022), center=(0.0, y0 + (ph - 0.02 * (k % 2)) * 0.5, z),
                  rot=B._rot_x(0.025 * (k % 3 - 1)))
    # the inlay on the front panel: a nacre border and lozenges; on the lacquer leaf showing above, nacre cranes' roundels
    zf = 0.12 + 0.012
    for y in (y0 + 0.06, y0 + ph - 0.06):
        m.add_box("t3_nacre_inlay", (1.06, 0.012, 0.003), center=(0.0, y, zf))
    for x in (-0.53, 0.53):
        m.add_box("t3_nacre_inlay", (0.012, ph - 0.12, 0.003), center=(x, y0 + ph * 0.5, zf))
    for k in range(4):
        x = -0.36 + 0.24 * k
        m.add_box("t3_nacre_inlay", (0.07, 0.07, 0.003), center=(x, y0 + ph * 0.5, zf), rot=B._rot_z(math.pi * 0.25))
    for k in range(3):
        m.add_cylinder("t3_nacre_inlay", 0.035, 0.035, 0.003, n_seg=12, axis="z",
                       center=(-0.3 + 0.3 * k, y0 + ph - 0.03, 0.075 + 0.0125))
    # a bundle of rails and turned legs laid along the back on the straw
    for k in range(4):
        m.add_cylinder("t3_kauri", 0.022, 0.018, 0.70, n_seg=8, axis="x", center=(0.20, 0.14 + 0.04 * (k // 2), -0.14 - 0.04 * (k % 2)))
    m.add_box("t3_kauri", (0.90, 0.04, 0.05), center=(-0.10, 0.23, -0.16))
    # felt straps round the panel stack
    for x in (-0.40, 0.40):
        m.add_torus("t3_felt_strap", 0.2, 0.010, n_maj=18, n_min=4, axis="x", scale_xz=(1.6, 0.65),
                    offset=(x, y0 + 0.31, 0.015))
    _fin(props, m, 0.30, (0.4, 0.35))


def _glass(stacks) -> None:
    # crown_glass_pane_and_bottle_crate: an upright straw-wedged frame; clear crown-glass panes stood on edge in slotted
    # battens at the back (one whole crown table with its bullseye), green bottles stood in straw at the front.
    # stack: the frame the base; the pieces a pane (0.40 x 0.34 x 4 mm, 1.4 kg), a crown table and a bottle (drawn hollow:
    # its glass, about 0.6 kg)
    st = W.Stack("crown_glass_pane_and_bottle_crate", n_variants=3, solid="t3_glass")
    Wc, Dc, Hc = 0.50, 0.36, 0.42
    b = st.base
    b.add_box("t3_pine", (Wc, 0.025, Dc), center=(0.0, 0.0125, 0.0))
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            b.add_box("t3_pine", (0.035, Hc, 0.035), center=(sx * (Wc - 0.035) * 0.5, Hc * 0.5, sz * (Dc - 0.035) * 0.5))
        for y in (0.12, Hc - 0.02):
            b.add_box("t3_pine", (0.016, 0.04, Dc - 0.07), center=(sx * (Wc * 0.5 - 0.008), y, 0.0))
        b.add_tube("t3_pine", (sx * (Wc * 0.5 - 0.008), 0.03, -Dc * 0.5 + 0.03), (sx * (Wc * 0.5 - 0.008), Hc - 0.03, Dc * 0.5 - 0.03), 0.01, n_seg=4)
    for sz in (-1.0, 1.0):
        b.add_box("t3_pine", (Wc - 0.07, 0.04, 0.016), center=(0.0, Hc - 0.02, sz * (Dc * 0.5 - 0.008)))
    # the slotted battens the panes stand in, and the straw bed for the bottles
    for x in (-0.15, 0.15):
        b.add_box("t3_pine", (0.03, 0.03, 0.16), center=(x, 0.04, -0.09))
    b.add_box("straw_nest", (Wc - 0.07, 0.04, 0.17), center=(0.0, 0.045, 0.085))
    pz = [-0.155 + 0.016 * k for k in range(7)]
    for z in pz:
        b.add_box("straw_nest", (0.03, 0.05, 0.010), center=(-0.21, 0.07, z))
    st.pieces[0].add_box("t3_crown_glass", (0.40, 0.34, 0.004), center=(0.0, 0.17, 0.0))
    st.pieces[1].add_cylinder("t3_crown_glass", 0.16, 0.16, 0.004, n_seg=20, axis="z", center=(0.0, 0.16, 0.0))
    st.pieces[1].add_ellipsoid("t3_crown_glass", (0.022, 0.022, 0.008), center=(0.0, 0.16, 0.0), n_seg=10, n_rings=4)
    bottle = [(0.0, 0.0), (0.038, 0.0), (0.038, 0.18), (0.016, 0.235), (0.016, 0.29), (0.011, 0.29), (0.011, 0.235),
              (0.034, 0.18), (0.034, 0.012), (0.0, 0.014)]
    st.pieces[2].add_lathe("t3_bottle_green", bottle, n_seg=8)
    for k, z in enumerate(pz):
        st.slot(0.0, 0.055, z, 0.0, 1 if k == 0 else 0)
    for row, z in enumerate((0.04, 0.125)):
        for x in (-0.15, -0.05, 0.05, 0.15):
            st.slot(x, 0.065, z, 0.0, 2)
    stacks.append((st, _stack_socks(0.15, (0.3, 0.15))))


def _plaid(stacks) -> None:
    # talovolci_checked_plaid_bale: heavy folded bolts of three-dye checked highland wool in two piles on battens, each
    # bolt banded across in a yellow stripe; corded both ways when full. stack: a bolt the piece (0.48 x 0.28 x 0.05 m,
    # 3.0 kg), three colourways; the bottom course first
    st = W.Stack("talovolci_checked_plaid_bale", n_variants=3, solid="t3_plaid")
    for sx in (-0.17, 0.17):
        st.base.add_box("timber_stave", (0.05, 0.03, 0.56), center=(sx, 0.015, 0.0))
    sec = _stadium(0.27, 0.05)
    for v, tile in enumerate(("t3_plaid_red", "t3_plaid_green", "t3_plaid_blue")):
        pc = st.pieces[v]
        pc.add_polygon_extrusion(tile, sec, -0.24, 0.24, rot=B._rot_y(math.pi * 0.5))
        for x in (-0.12 + 0.03 * v, 0.10 - 0.02 * v):
            pc.add_box("t3_plaid_yellow", (0.012, 0.0504, 0.2702), center=(x, 0.0252, -0.0001))
    rng = np.random.default_rng(3801)
    for course in range(4):
        for z in (-0.138, 0.138):
            v = int(rng.integers(0, 3))
            yaw = 0.0 if z < 0 else math.pi
            st.slot(float(rng.uniform(-0.008, 0.008)), 0.03 + 0.05 * course, z, yaw + float(rng.uniform(-0.02, 0.02)), v)
    top = 0.03 + 0.20
    for x in (-0.13, 0.13):
        st.extras.add_torus("hemp_rope", 0.2, 0.007, n_maj=22, n_min=4, axis="x",
                            scale_xz=((top - 0.02) * 0.5 / 0.2 * 1.08, 0.285 / 0.2 * 1.0), offset=(x, 0.02 + (top - 0.02) * 0.5, 0.0))
    st.extras.add_torus("hemp_rope", 0.2, 0.007, n_maj=24, n_min=4, axis="y", scale_xz=(0.25 / 0.2 * 1.03, 0.285 / 0.2 * 1.0),
                        offset=(0.0, 0.03 + 0.12, 0.0))
    stacks.append((st, _stack_socks(0.5, (0.3, 0.5))))


def _weapons(props) -> None:
    # forged_arms_rack_crate: a long open slotted transit crate, 1.22 m; oiled sword blades (unhilted, tang bare) stand
    # on edge in two notched racks, eight to the crate; at one end a bay of three halberd heads laid in oiled cloth
    m = PMB("forged_arms_rack_crate")
    L, Dc, Hc, t = 1.22, 0.42, 0.24, 0.02
    _open_box(m, "t3_oiled_crate", L, Dc, Hc, t)
    for x in (-L * 0.5 + 0.20, L * 0.5 - 0.20):
        m.add_box("oiled_iron", (0.03, 0.006, Dc + 0.004), center=(x, Hc - 0.02, 0.0))
    for sx in (-1.0, 1.0):
        _grip(m, "hemp_rope", 0.04, 0.008, sx, (sx * (L * 0.5 - 0.004), Hc * 0.6, 0.0))
    bay = 0.24
    xd = L * 0.5 - bay
    m.add_box("t3_oiled_crate", (0.02, Hc - 0.02, Dc - 2 * t), center=(xd, (Hc - 0.02) * 0.5, 0.0))
    # the notched racks: a cross board with notches (a row of teeth) at two stations
    zs = [-0.14 + 0.04 * k for k in range(8)]
    for xr in (-0.40, 0.16):
        m.add_box("t3_oiled_crate", (0.04, 0.05, Dc - 2 * t), center=(xr, t + 0.025, 0.0))
        for z in zs[:-1]:
            m.add_box("t3_oiled_crate", (0.04, 0.05, 0.022), center=(xr, t + 0.075, z + 0.02))
    # the blades: a tapered flat bar with a fuller, a tang and a shoulder; stood on edge
    blade = [(-0.40, -0.022), (0.30, -0.016), (0.38, -0.004), (0.40, 0.0), (0.38, 0.004), (0.30, 0.016), (-0.40, 0.022)]
    for k, z in enumerate(zs):
        x0 = -0.045 + 0.005 * (k % 2)
        yc = t + 0.05 + 0.024
        m.add_polygon_extrusion("t3_blade_steel", blade, -0.003, 0.003, rot=B._rot_x(0.0), offset=(x0, yc, z))
        m.add_box("t3_blade_steel", (0.14, 0.014, 0.008), center=(x0 - 0.47, yc, z))
        m.add_box("t3_blade_steel", (0.010, 0.05, 0.010), center=(x0 - 0.40, yc, z))
    # the halberd heads in their bay on oiled cloth: an axe blade, a back fluke, the top spike and the socket
    m.add_box("oilskin_canvas", (bay - 0.04, 0.01, Dc - 0.06), center=(xd + bay * 0.5, t + 0.005, 0.0))
    axe = [(0.0, -0.09), (0.085, -0.12), (0.11, 0.0), (0.085, 0.10), (0.0, 0.06)]
    fluke = [(0.0, -0.02), (-0.07, -0.06), (0.0, 0.03)]
    spike = [(-0.016, 0.0), (0.0, 0.26), (0.016, 0.0)]
    for k in range(3):
        y = t + 0.016 + 0.024 * k
        R = B._rot_x(-math.pi * 0.5)
        off = (xd + 0.10 - 0.004 * k, y, 0.12 - 0.01 * k)
        for poly in (axe, fluke, spike):
            m.add_polygon_extrusion("t3_blade_steel", poly, -0.004, 0.004, rot=R, offset=off)
        m.add_cylinder("oiled_iron", 0.017, 0.017, 0.05, n_seg=8, axis="z", center=(off[0], y, off[2] + 0.025))
    _fin(props, m, 0.5, (0.4, 0.5))


def _clothes(props) -> None:
    # tailored_garment_wardrobe_trunk: a waxed-canvas trunk on a wooden frame, leather straps and brass corners, its lid
    # thrown back; folded silk robes in three colours stacked inside, a rolled yellow oilskin along the front, a robe's
    # sleeve hanging over the front wall
    m = PMB("tailored_garment_wardrobe_trunk")
    Wc, Dc, Hc, t = 0.54, 0.28, 0.22, 0.016
    _open_box(m, "t3_waxed_canvas", Wc, Dc, Hc, t)
    for x in (-0.18, 0.18):
        m.add_box("t3_strap_leather", (0.035, Hc + 0.004, 0.005), center=(x, Hc * 0.5, Dc * 0.5 + 0.0025))
        m.add_box("t3_strap_leather", (0.035, 0.005, Dc + 0.01), center=(x, -0.0, 0.0))
        m.add_box("brass_machined", (0.045, 0.03, 0.006), center=(x, Hc - 0.03, Dc * 0.5 + 0.006))
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("brass_machined", (0.026, Hc + 0.004, 0.026), center=(sx * (Wc * 0.5 - 0.011), Hc * 0.5, sz * (Dc * 0.5 - 0.011)))
        _vloop(m, "t3_strap_leather", 0.03, 0.007, sx, (sx * (Wc * 0.5 + 0.002), Hc * 0.65, 0.0))
    R, hinge = _lid(m, "t3_waxed_canvas", Wc, Dc, 0.02, Hc, -Dc * 0.5, 110.0, lining="t3_silk_plum")
    for x in (-0.18, 0.18):
        m.add_box("t3_strap_leather", (0.035, 0.005, Dc), center=tuple(hinge + R @ np.array([x, 0.023, Dc * 0.5], np.float32)), rot=R)
    # the robes: folded (a rounded fold at the front), three piles
    sec = _stadium(0.18, 0.035)
    tiles = ("t3_silk_jade", "t3_silk_saffron", "t3_silk_plum", "t3_silk_saffron", "t3_silk_jade")
    for pi_, x in enumerate((-0.125, 0.115)):
        for k in range(4):
            tile = tiles[(k + 2 * pi_) % 5]
            m.add_polygon_extrusion(tile, sec, -0.11, 0.11, rot=B._rot_y(-math.pi * 0.5),
                                    offset=(x + 0.004 * (k % 2), t + 0.036 * k, -0.03))
    # the rolled oilskin along the front, tied
    m.add_cylinder("t3_oilskin_yellow", 0.032, 0.032, 0.48, n_seg=12, axis="x", center=(0.0, t + 0.032, 0.085))
    for x in (-0.15, 0.15):
        m.add_torus("t3_strap_leather", 0.033, 0.004, n_maj=12, n_min=3, axis="x", offset=(x, t + 0.032, 0.085))
    # a sleeve hanging over the front wall
    m.add_box("t3_silk_jade", (0.09, 0.012, 0.06), center=(0.20, Hc + 0.006, Dc * 0.5 - 0.02))
    m.add_box("t3_silk_jade", (0.09, 0.10, 0.012), center=(0.20, Hc - 0.045, Dc * 0.5 + 0.007))
    _fin(props, m, 0.25, (0.3, 0.3))


def _opium(props) -> None:
    # xanadu_skypoppy_opium_chest: a mango-wood chest, brass-clasped and cornered, red poppy bosses on its front; its
    # two-leaf lid has the front leaf folded back over the rear, showing foil-wrapped balls of sky-poppy resin in two tiers
    m = PMB("xanadu_skypoppy_opium_chest")
    Wc, Dc, Hc, t = 0.50, 0.34, 0.26, 0.02
    _open_box(m, "t3_mango_wood", Wc, Dc, Hc, t)
    # the rear leaf, fixed; the front leaf folded back on it
    m.add_box("t3_mango_wood", (Wc, 0.02, Dc * 0.5), center=(0.0, Hc + 0.01, -Dc * 0.25))
    m.add_box("t3_mango_wood", (Wc - 0.01, 0.02, Dc * 0.5 - 0.01), center=(0.0, Hc + 0.03, -Dc * 0.25))
    for x in (-0.20, 0.20):
        m.add_cylinder("brass_machined", 0.008, 0.008, 0.04, n_seg=8, axis="x", center=(x, Hc + 0.02, 0.0))
    # the lower tier of balls under the upper, the resin dark between
    m.add_box("t3_resin_dark", (Wc - 2 * t, Hc - 0.08, Dc * 0.5 - t), center=(0.0, t + (Hc - 0.08) * 0.5, Dc * 0.25 - t * 0.5))
    for k in range(4):
        x = -0.165 + 0.11 * k
        m.add_ellipsoid("t3_foil", (0.05, 0.042, 0.05), center=(x, Hc - 0.05, 0.035), n_seg=10, n_rings=5,
                        wobble_seed=3900 + k, wobble_amp=0.08)
    for x in (-0.11, 0.0, 0.11):
        m.add_ellipsoid("t3_foil", (0.05, 0.042, 0.05), center=(x, Hc - 0.035, 0.10), n_seg=10, n_rings=5, wobble_seed=3950 + int(x * 100),
                        wobble_amp=0.08)
    # brass corners, clasps; poppy bosses on the front: a red disc, five petals, a dark seed head
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("brass_machined", (0.03, 0.03, 0.03), center=(sx * (Wc * 0.5 - 0.013), Hc - 0.013, sz * (Dc * 0.5 - 0.013)))
            m.add_box("brass_machined", (0.03, 0.03, 0.03), center=(sx * (Wc * 0.5 - 0.013), 0.015, sz * (Dc * 0.5 - 0.013)))
        _vloop(m, "brass_machined", 0.032, 0.006, sx, (sx * (Wc * 0.5 + 0.002), Hc * 0.6, 0.0))
    for x in (-0.06, 0.06):
        m.add_box("brass_machined", (0.03, 0.05, 0.006), center=(x, Hc - 0.03, Dc * 0.5 + 0.003))
    for x in (-0.16, 0.16):
        cy, cz = Hc * 0.45, Dc * 0.5 + 0.003
        for j in range(5):
            a = TAU * j / 5
            m.add_ellipsoid("t3_poppy_red", (0.018, 0.018, 0.004), center=(x + 0.018 * math.cos(a), cy + 0.018 * math.sin(a), cz),
                            n_seg=8, n_rings=3)
        m.add_cylinder("t3_resin_dark", 0.009, 0.009, 0.008, n_seg=8, axis="z", center=(x, cy, cz + 0.003))
    _fin(props, m, 0.45, (0.3, 0.3))


def _armor(props) -> None:
    # cuirass_and_helm_armory_crate: a padded open-slat crate; three steel breastplates nested face up on quilted
    # padding, two helms (bowl, brim, comb) stacked beside them
    m = PMB("cuirass_and_helm_armory_crate")
    Wc, Dc, Hc = 0.62, 0.48, 0.40
    W._crate(m, "t3_oiled_crate", Wc, Dc, Hc, slats=3, post=0.04)
    m.add_box("t3_padding", (Wc - 0.05, 0.05, Dc - 0.05), center=(0.0, 0.045, 0.0))
    for sz in (-1.0, 1.0):
        m.add_box("t3_padding", (Wc - 0.08, Hc - 0.12, 0.02), center=(0.0, 0.07 + (Hc - 0.12) * 0.5, sz * (Dc * 0.5 - 0.03)))
    # breastplates: a dome (front half of a torso) with a rolled neck edge and a medial ridge, nested
    xb = -0.10
    for k in range(3):
        y = 0.07 + 0.025 * k
        m.add_ellipsoid("t3_cuirass_steel", (0.17, 0.06, 0.20), center=(xb, y, 0.0), n_seg=14, n_rings=6, flat_bottom=True)
        m.add_torus("t3_cuirass_steel", 0.07, 0.008, n_maj=10, n_min=4, axis="y", arc0=-0.5 * math.pi, arc1=0.5 * math.pi,
                    scale_xz=(1.3, 1.0), offset=(xb, y + 0.03, -0.17))
    m.add_tube("t3_cuirass_steel", (xb, 0.07 + 0.05 + 0.058, -0.15), (xb, 0.07 + 0.05 + 0.058, 0.15), 0.006, n_seg=5)
    # the arm openings: dark leather straps and buckles at the shoulders
    for sx in (-1.0, 1.0):
        m.add_box("t3_strap_leather", (0.03, 0.006, 0.12), center=(xb + sx * 0.12, 0.07 + 0.05 + 0.04, -0.14))
    # helms: bowl, brim and comb, two stacked
    xh = 0.19
    for k in range(2):
        y = 0.07 + 0.11 * k
        m.add_ellipsoid("t3_cuirass_steel", (0.10, 0.11, 0.115), center=(xh, y + 0.02, 0.0), n_seg=14, n_rings=6, flat_bottom=True)
        m.add_torus("t3_cuirass_steel", 0.115, 0.008, n_maj=16, n_min=4, scale_xz=(0.95, 1.08), offset=(xh, y + 0.004, 0.0))
        m.add_ellipsoid("t3_cuirass_steel", (0.006, 0.03, 0.10), center=(xh, y + 0.12, 0.0), n_seg=6, n_rings=4)
    _fin(props, m, 0.35, (0.3, 0.3))


def _cushion_wool(props) -> None:
    # tiguantin_cushion_wool_bale: a soft rounded bundle of puna cushion-wool fleece wrapped in a striped awayo carrying
    # cloth, its corners knotted on top, the white fleece puffing out at the knot and the sides
    m = PMB("tiguantin_cushion_wool_bale")
    rx, ry, rz = 0.27, 0.19, 0.21
    m.add_ellipsoid("t3_awayo_red", (rx, ry, rz), center=(0.0, 0.78 * ry, 0.0), n_seg=18, n_rings=8, flat_bottom=True,
                    wobble_seed=4101, wobble_amp=0.04)
    # the awayo's woven stripes: bands round the bundle, ochre, teal and black on the red
    for k, (x, tile) in enumerate(((-0.17, "t3_awayo_ochre"), (-0.12, "t3_awayo_black"), (-0.04, "t3_awayo_teal"),
                                   (0.04, "t3_awayo_teal"), (0.12, "t3_awayo_black"), (0.17, "t3_awayo_ochre"))):
        f = math.sqrt(max(0.0, 1.0 - (x / rx) ** 2))
        m.add_torus(tile, 0.2, 0.008, n_maj=18, n_min=3, axis="x", scale_xz=(ry * f / 0.2 * 1.02, rz * f / 0.2 * 1.02),
                    offset=(x, 0.78 * ry, 0.0))
    # the knot on top: two ears and the knot, fleece showing between
    yt = 0.78 * ry + ry
    m.add_ellipsoid("t3_awayo_red", (0.05, 0.035, 0.045), center=(0.0, yt + 0.01, 0.0), n_seg=10, n_rings=5, wobble_seed=4110)
    for sx in (-1.0, 1.0):
        m.add_ellipsoid("t3_awayo_red", (0.07, 0.025, 0.035), center=(sx * 0.07, yt + 0.02, 0.01), n_seg=8, n_rings=4,
                        wobble_seed=4111 + int(sx), wobble_amp=0.15, rot=B._rot_z(sx * 0.5))
    for k in range(5):
        a = TAU * k / 5 + 0.3
        m.add_ellipsoid("t3_cushion_fleece", (0.05, 0.03, 0.045), center=(0.07 * math.cos(a), yt - 0.012, 0.06 * math.sin(a)),
                        n_seg=8, n_rings=4, wobble_seed=4120 + k, wobble_amp=0.3)
    for sx in (-1.0, 1.0):
        m.add_ellipsoid("t3_cushion_fleece", (0.03, 0.06, 0.07), center=(sx * (rx - 0.01), 0.78 * ry, 0.02), n_seg=8, n_rings=4,
                        wobble_seed=4130 + int(sx), wobble_amp=0.3)
    _fin(props, m, 0.45, (0.3, 0.4))


def _tusk_pts(n: int, L: float, bow: float, lift: float, r0: float, r1: float):
    pts, rad = [], []
    for k in range(n):
        s = k / (n - 1)
        r = r0 + (r1 - r0) * s ** 0.8
        x = -L * 0.5 + L * s
        z = bow * math.sin(math.pi * s * 0.9)
        y = r0 + lift * max(0.0, s - 0.55) ** 2 / 0.2
        pts.append((x, y, z))
        rad.append(r)
    return pts, rad


def _ivory(stacks) -> None:
    # kimr_mammoth_ivory_horn_cradle: curved mammoth tusks laid side by side in two notched timber cradles, two great
    # aurochs horns across them, rawhide lashings when full. stack: the cradles the base; a tusk (1.6 m chord, about
    # 17 kg) and a horn (a hollow sheath, about 1.5 kg) the pieces
    st = W.Stack("kimr_mammoth_ivory_horn_cradle", n_variants=2, solid="t3_ivory")
    for x in (-0.50, 0.42):
        st.base.add_box("timber_stave", (0.10, 0.06, 0.66), center=(x, 0.03, 0.0))
        for z in (-0.30, -0.10, 0.10, 0.30):
            st.base.add_trapezoid_prism("timber_stave", (0.10, 0.05), (0.10, 0.02), 0.05, center=(x, 0.085, z))
    pts, rad = _tusk_pts(14, 1.62, 0.11, 0.08, 0.062, 0.016)
    _sweep(st.pieces[0], "t3_ivory", pts, rad, n_seg=10)
    hp, hr = _tusk_pts(9, 0.66, 0.16, 0.05, 0.05, 0.008)
    frames = _sweep(st.pieces[1], "t3_horn", hp, hr, n_seg=9, cap0=False, cap1=True)
    k_in = 7
    _sweep(st.pieces[1], "t3_horn", hp[:k_in], [r - 0.006 for r in hr[:k_in]], n_seg=9, cap0=False, cap1=True, inward=True)
    t0 = np.asarray(hp[1]) - np.asarray(hp[0])
    _rim(st.pieces[1], "t3_horn", hp[0], t0 / np.linalg.norm(t0), frames[0], hr[0] - 0.006, hr[0], 9)
    for z in (-0.20, 0.0, 0.20):
        st.slot(0.0, 0.05, z - 0.04, 0.0, 0)
    for x, z, yaw in ((-0.18, -0.06, 0.1), (0.24, 0.10, math.pi - 0.1)):
        st.slot(x, 0.175, z, yaw, 1)
    for x in (-0.50, 0.42):
        st.extras.add_torus("rawhide_lash", 0.2, 0.008, n_maj=22, n_min=4, axis="x", scale_xz=(0.6, 1.7),
                            offset=(x, 0.13, 0.0))
    stacks.append((st, _stack_socks(0.3, (0.45, 0.3))))


def _abyss_lac(props) -> None:
    # east_abyss_lac_amber_crate: a close-boarded crate on a sawdust bed; four squat dark stoneware jars of crimson scale
    # shellac, their lids sealed in lac and lashed with rope (lac run down the shoulders), and a tray of cordaite swamp
    # amber lumps
    m = PMB("east_abyss_lac_amber_crate")
    Wc, Dc, Hc, t = 0.54, 0.42, 0.20, 0.018
    _open_box(m, "t3_keel_oak", Wc, Dc, Hc, t)
    for y in (0.03, Hc - 0.03):
        m.add_box("oiled_iron", (Wc + 0.004, 0.02, 0.006), center=(0.0, y, Dc * 0.5 + 0.002))
    m.add_box("t3_sawdust", (Wc - 2 * t, 0.05, Dc - 2 * t), center=(0.0, t + 0.025, 0.0))
    jar = [(0.0, 0.0), (0.060, 0.0), (0.085, 0.04), (0.092, 0.11), (0.084, 0.17), (0.062, 0.20), (0.058, 0.215),
           (0.064, 0.222), (0.0, 0.222)]
    for k, (jx, jz) in enumerate(((-0.155, -0.095), (0.0, -0.095), (0.155, -0.095), (-0.155, 0.095))):
        off = (jx, t + 0.03, jz)
        m.add_lathe("t3_stoneware_dark", jar, n_seg=12, offset=off)
        m.add_cylinder("t3_lac_crimson", 0.068, 0.064, 0.016, n_seg=12, center=(jx, t + 0.03 + 0.228, jz))
        m.add_tube("hemp_rope", (jx - 0.07, t + 0.03 + 0.205, jz), (jx + 0.07, t + 0.03 + 0.205, jz), 0.004, n_seg=4)
        m.add_torus("hemp_rope", 0.066, 0.005, n_maj=12, n_min=3, offset=(jx, t + 0.03 + 0.21, jz))
        a = 0.4 + k
        for p0, p1 in (((0.064, 0.222), (0.086, 0.16)), ((0.086, 0.16), (0.092, 0.11))):
            m.add_tube("t3_lac_crimson", (jx + p0[0] * math.sin(a), t + 0.03 + p0[1], jz + p0[0] * math.cos(a)),
                       (jx + p1[0] * math.sin(a), t + 0.03 + p1[1], jz + p1[0] * math.cos(a)), 0.007, 0.005, n_seg=5)
    # the amber tray in the front corner: a shallow box of lumps
    tx, tz = 0.10, 0.10
    m.add_box("t3_keel_oak", (0.26, 0.01, 0.17), center=(tx, t + 0.105, tz))
    for sx in (-1.0, 1.0):
        m.add_box("t3_keel_oak", (0.01, 0.04, 0.17), center=(tx + sx * 0.125, t + 0.12, tz))
    for sz in (-1.0, 1.0):
        m.add_box("t3_keel_oak", (0.24, 0.04, 0.01), center=(tx, t + 0.12, tz + sz * 0.08))
    rng = np.random.default_rng(4301)
    for k in range(12):
        rr = float(rng.uniform(0.018, 0.032))
        m.add_ellipsoid("t3_amber", (rr, rr * 0.7, rr * 0.85), center=(tx + float(rng.uniform(-0.10, 0.10)), t + 0.118 + rr * 0.5,
                                                                        tz + float(rng.uniform(-0.055, 0.055))),
                        n_seg=6, n_rings=3, wobble_seed=4310 + k, wobble_amp=0.3)
    m.add_box("t3_keel_oak", (0.026, 0.12, 0.026), center=(tx, t + 0.05, tz))
    for sx in (-1.0, 1.0):
        _grip(m, "hemp_rope", 0.035, 0.008, sx, (sx * (Wc * 0.5 - 0.004), Hc * 0.6, 0.0))
    _fin(props, m, 0.30, (0.35, 0.35))


def _ship_hulls(props) -> None:
    # shipyard_hull_rib_keel_bundle (dock dressing, not cargo): steamed oak futtocks nested in a bundle on dunnage, chained;
    # beside them a keel timber in two lengths joined by a hooked scarf, bronze bolts through it, two bronze knees on it
    m = PMB("shipyard_hull_rib_keel_bundle")
    for x in (-1.0, 0.0, 1.0):
        m.add_box("timber_stave", (0.12, 0.08, 0.95), center=(x, 0.04, 0.0))
    # the keel: two lengths, the hooked scarf between (a step and a key), along the front
    zk, hk, wk = 0.30, 0.24, 0.18
    y0 = 0.08
    m.add_box("t3_keel_oak", (1.30, hk, wk), center=(-0.70, y0 + hk * 0.5, zk))
    m.add_box("t3_keel_oak", (1.20, hk, wk), center=(0.75, y0 + hk * 0.5, zk))
    m.add_box("t3_keel_oak", (0.20, hk * 0.5, wk), center=(0.05, y0 + hk * 0.25, zk))
    m.add_box("t3_keel_oak", (0.20, hk * 0.5, wk), center=(0.05, y0 + hk * 0.75, zk))
    m.add_box("t3_tar", (0.20, 0.004, wk + 0.002), center=(0.05, y0 + hk * 0.5, zk))
    m.add_box("t3_tar", (0.004, hk, wk + 0.002), center=(-0.05, y0 + hk * 0.5, zk))
    m.add_box("t3_tar", (0.004, hk, wk + 0.002), center=(0.15, y0 + hk * 0.5, zk))
    for x in (-0.02, 0.06, 0.12):
        for y in (y0 + 0.06, y0 + 0.18):
            m.add_cylinder("t3_bronze", 0.012, 0.012, 0.008, n_seg=8, axis="z", center=(x, y, zk + wk * 0.5 + 0.004))
    # two bronze knees standing on the keel: an L of two arms and a web
    for x in (-0.7, 0.75):
        yk = y0 + hk
        m.add_box("t3_bronze", (0.30, 0.03, 0.08), center=(x, yk + 0.015, zk))
        m.add_box("t3_bronze", (0.03, 0.24, 0.08), center=(x - 0.135, yk + 0.12, zk))
        m.add_tube("t3_bronze", (x - 0.12, yk + 0.20, zk), (x + 0.10, yk + 0.03, zk), 0.014, n_seg=6)
    # the futtocks: curved ribs of square section, nested, two layers
    R0, th = 1.9, 0.85
    for layer in range(2):
        for k in range(3):
            pts = []
            for s in np.linspace(0.0, 1.0, 9):
                a = th * s
                pts.append((-1.25 + R0 * math.sin(a) + 0.04 * k, y0 + 0.055 + 0.11 * layer, -0.48 + R0 * (1.0 - math.cos(a)) * 0.55 + 0.11 * k))
            _sweep(m, "t3_steamed_oak", pts, [0.065] * len(pts), n_seg=4, ring_off=math.pi * 0.25)
    # chains round the bundle at two stations
    for x in (-0.80, 0.0):
        m.add_torus("oiled_iron", 0.2, 0.008, n_maj=20, n_min=4, axis="x", scale_xz=(0.75, 1.05),
                    offset=(x, y0 + 0.11, -0.11 if x == 0 else -0.34))
    _fin(props, m, 0.30, (0.3, 0.3))


def _oversea(props) -> None:
    # farport_pelagic_monopoly_strongbox: a sea-blue lacquer strongbox with a low-domed lid, shut: iron bands and a hasp,
    # nacre inlay panels and a row of pearl-shell discs, the Factory's cords crossed over the lid and sealed in red wax
    # where they cross and at the hasp, drop rings at the ends
    m = PMB("farport_pelagic_monopoly_strongbox")
    Wc, Dc, Hc = 0.48, 0.32, 0.22
    m.add_box("t3_sea_lacquer", (Wc, Hc, Dc), center=(0.0, Hc * 0.5, 0.0))
    m.add_cylinder("t3_sea_lacquer", 0.16, 0.16, Wc, n_seg=16, axis="x", center=(0.0, Hc, 0.0), scale_xz=(0.31, 1.0))
    for x in (-0.17, 0.0, 0.17):
        m.add_box("oiled_iron", (0.03, Hc + 0.004, Dc + 0.006), center=(x, Hc * 0.5, 0.0), omit_top=True)
        m.add_cylinder("oiled_iron", 0.163, 0.163, 0.03, n_seg=16, axis="x", center=(x, Hc, 0.0), scale_xz=(0.33, 1.02),
                       cap_bot=False, cap_top=False)
    # nacre panels between the bands on the front, a row of shell discs
    for x in (-0.085, 0.085):
        m.add_box("t3_nacre", (0.12, 0.10, 0.003), center=(x, Hc * 0.52, Dc * 0.5 + 0.0015))
        m.add_ellipsoid("t3_nacre", (0.03, 0.03, 0.006), center=(x, 0.05, Dc * 0.5 + 0.001), n_seg=10, n_rings=3)
    # the hasp and staple at the front, sealed
    m.add_box("oiled_iron", (0.05, 0.08, 0.008), center=(0.0, Hc - 0.02, Dc * 0.5 + 0.007))
    m.add_ellipsoid("t3_seal_wax", (0.024, 0.024, 0.008), center=(0.0, Hc - 0.04, Dc * 0.5 + 0.014), n_seg=10, n_rings=3,
                    wobble_seed=4401, wobble_amp=0.12)
    # the cords over the lid, crossed, the seal where they cross
    yl = Hc + 0.05
    m.add_polyline_tube("hemp_rope", [(-0.22, Hc - 0.02, Dc * 0.5 + 0.003), (-0.08, yl + 0.002, 0.0), (0.22, Hc - 0.02, -Dc * 0.5 - 0.003)], 0.004, n_seg=4)
    m.add_polyline_tube("hemp_rope", [(0.22, Hc - 0.02, Dc * 0.5 + 0.003), (0.08, yl + 0.002, 0.0), (-0.22, Hc - 0.02, -Dc * 0.5 - 0.003)], 0.004, n_seg=4)
    m.add_cylinder("t3_seal_wax", 0.032, 0.03, 0.012, n_seg=12, center=(0.0, yl + 0.004, 0.0))
    for sx in (-1.0, 1.0):
        m.add_torus("oiled_iron", 0.035, 0.006, n_maj=12, n_min=4, axis="x", offset=(sx * (Wc * 0.5 + 0.008), Hc * 0.55, 0.0))
        m.add_box("oiled_iron", (0.008, 0.03, 0.04), center=(sx * (Wc * 0.5 + 0.004), Hc * 0.7, 0.0))
    _fin(props, m, 0.5, (0.35, 0.35))
