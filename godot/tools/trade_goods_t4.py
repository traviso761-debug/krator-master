#!/usr/bin/env python3
"""
godot/tools/trade_goods_t4.py: batch T4 of the trade goods' cargo props (salvage, high-tech, ordnance, Dalab biotech).

Assembled and exported by build_trade_goods_wave.py (`python tools/build_trade_goods_wave.py --only T4`). Every prop is
built at its own natural size (no envelope scaling), centred, standing on y = 0, +Z the front. No lettering anywhere:
the relic crate's lot is told by studs and notches, the gauge on the genecraft chest is a bare needle.
"""

from __future__ import annotations

import math

import numpy as np

import build_trade_goods_wave as W

B = W.B
PI = math.pi

GOODS = {
    "firearms": "roketstad_rifled_musket_chest",
    "scrapgoods": "arcology_recycled_hardware_bin",
    "relics": "ancient_relic_numbered_crate",
    "ancient-alloys": "ancient_memory_alloy_bar_case",
    "servomotors": "rebuilt_high_torque_servo_crate",
    "power-relays": "hv_power_relay_switch_rack",
    "circuits": "etched_logic_circuit_board_case",
    "ancient-biogel": "cryo_vault_ancient_biogel_crate",
    "photonic-opals": "photonic_bandgap_opal_case",
    "mech-parts": "forgemaster_mech_joint_pallet",
    "ancient-sensors": "ancient_lidar_sensor_head_case",
    "microchips": "ancient_ic_wafer_cassette_box",
    "rockets": "roketstad_spin_rocket_crate",
    "inferior-biogel": "dalab_vat_biogel_carboy_crate",
    "processor-cores": "assembled_processor_core_case",
    "genecraft": "dalab_genecraft_coldchain_chest",
}

# the memory-alloy bar: a nickel-titanium shape-memory alloy (nitinol, 6450 kg/m3)
SOLIDS = {"memory_alloy": 6450.0}

HOLDS = {
    # prop: (holds_m3, holds_kg), measured off each prop's own inside
    "roketstad_rifled_musket_chest": (0.091, 45.0),      # 1.56 x 0.46 x 0.13 m under the baize: five muskets drawn
    "ancient_relic_numbered_crate": (0.042, 40.0),       # 0.50 x 0.38 x 0.22 m, the foam cradle's well
    "rebuilt_high_torque_servo_crate": (0.035, 60.0),    # 0.48 x 0.36 x 0.20 m on the wood-wool: four 12 kg servos
    "hv_power_relay_switch_rack": (0.040, 40.0),         # the rack's bay: 0.46 x 0.22 x 0.40 m in front of the panel
    "etched_logic_circuit_board_case": (0.022, 10.0),    # 0.40 x 0.26 x 0.21 m between the slot rails
    "cryo_vault_ancient_biogel_crate": (0.0072, 8.0),    # three canisters, bore 0.054 m x 0.26 m deep each
    "photonic_bandgap_opal_case": (0.0064, 12.0),        # the velvet tray: 0.40 x 0.27 x 0.06 m
    "forgemaster_mech_joint_pallet": (0.070, 120.0),     # the skid's load: 0.58 x 0.40 x 0.30 m
    "ancient_lidar_sensor_head_case": (0.020, 15.0),     # the foam well: 0.42 x 0.30 x 0.16 m
    "ancient_ic_wafer_cassette_box": (0.013, 5.0),       # 0.36 x 0.26 x 0.14 m inside the lead
    "roketstad_spin_rocket_crate": (0.055, 70.0),        # 0.66 x 0.42 x 0.20 m: three bays, a rocket in each
    "dalab_vat_biogel_carboy_crate": (0.020, 25.0),      # a 20 L carboy
    "assembled_processor_core_case": (0.014, 8.0),       # 0.40 x 0.30 x 0.12 m
    "dalab_genecraft_coldchain_chest": (0.021, 10.0),    # 0.46 x 0.30 x 0.15 m inside the quilting
}

LONG = {
    # a rifled musket is about 1.5 m: its chest is 1.62 m, and the lid stands open (0.70 m) to show the arms
    "roketstad_rifled_musket_chest": (1.64, 0.72),
    # a Republic spin-rocket is 0.65 m nose to fins: its divided crate is 0.70 m long
    "roketstad_spin_rocket_crate": (0.72, 0.30),
}


# ---------------------------------------------------------------- surfaces
def tiles(surf, noise):
    grain = noise["grain"]
    surf("t4_baize", "#2E5A34", 0.90, "cloth.felt", tint=0.75)
    surf("t4_walnut", "#5A3A22", 0.55, "wood.mahogany", h=grain, tint=0.70)
    surf("t4_gunmetal", "#3A3D42", 0.36, "metal.damascus.forged", metal=True, met=0.90, tint=0.50)
    surf("t4_brass", "#B8913F", 0.32, "metal.bronze.clockwork", metal=True, met=0.93, tint=0.45)
    surf("t4_chest_oak", "#6E4F33", 0.68, "wood.oak.coopered", h=grain, tint=0.58)
    surf("t4_bin_steel", "#6B6F68", 0.55, "metal.steel.hammered", metal=True, met=0.75, tint=0.60)  # (metal.tin.patchwork read as dry-stone walling)
    surf("t4_scrap_rust", "#7A4A2E", 0.78, "metal.rust.fine", metal=True, met=0.45, tint=0.50)
    surf("t4_scrap_steel", "#8A8E92", 0.44, "metal.damascus.forged", metal=True, met=0.86, tint=0.42)
    surf("t4_foam", "#9EA2A3", 0.92, "plastic.moulded", tint=0.80, nrm=1.2)
    surf("t4_ancient_white", "#E4E6E2", 0.32, "metal.ancient.white", metal=True, met=0.35, tint=0.55)
    surf("t4_ancient_dark", "#2C3036", 0.38, "metal.ancient", metal=True, met=0.80, tint=0.55)
    surf("t4_relic_wood", "#8C7A5C", 0.76, "wood.oak.coopered", tint=0.55)
    surf("t4_alloy_bright", "#A8B2BC", 0.30, "metal.titanium", metal=True, met=0.95, tint=0.50)
    surf("t4_alloy_tint", "#7F7AA8", 0.32, "metal.titanium", metal=True, met=0.95, tint=0.70)
    surf("t4_porcelain", "#DCE6DD", 0.22, "ceramic.celadon.glazed", tint=0.55, nrm=0.9)
    surf("t4_copper_coil", "#B5632F", 0.40, "metal.copper.mantra", metal=True, met=0.90, tint=0.55)
    surf("t4_alu", "#C3C7CB", 0.36, "metal.steel.brushed", metal=True, met=0.90, tint=0.45)
    surf("t4_hardwood", "#5B3B24", 0.60, "wood.mahogany", h=grain, tint=0.70)
    surf("t4_slate", "#3A3F44", 0.62, "stone.soapstone", tint=0.70)
    surf("t4_pcb", "#2F6B3A", 0.48, "plastic.moulded", tint=0.85, nrm=0.8)
    surf("t4_gold", "#D4AF4A", 0.28, "metal.gold", metal=True, met=0.95, tint=0.55)
    surf("t4_chip_black", "#1E1F22", 0.40, "plastic.moulded", tint=0.85, nrm=0.6)
    # the cryo sight-glass: a pale cold blue, bright but well under the AgX shoulder (no emission in this exporter)
    surf("t4_cryo_glass", "#8CCFE6", 0.12, "glass.frosted", tint=0.85, nrm=0.6)
    surf("t4_frost", "#E8F0F4", 0.70, "ground.rime.crust", tint=0.60)
    surf("t4_velvet", "#5A1E3A", 0.95, "cloth.velvet", tint=0.75)
    surf("t4_opal", "#CFE3E8", 0.18, "inlay.opal", tint=0.25, nrm=1.0)
    surf("t4_opal_matrix", "#6E5A44", 0.60, "rock.opal.matrix", tint=0.30)
    surf("t4_rosewood", "#4A2418", 0.45, "wood.mahogany", h=grain, tint=0.75)
    surf("t4_hexweave", "#4A4F55", 0.45, "armor.ancient.hex_weave", metal=True, met=0.80, tint=0.40)
    surf("t4_hydraulic", "#9AA0A6", 0.30, "cyber.hydraulic", metal=True, met=0.90, tint=0.45)
    surf("t4_case_black", "#24262A", 0.55, "plastic.moulded", tint=0.85, nrm=1.0)
    surf("t4_dome_glass", "#1A2230", 0.08, "glass.clear", tint=0.85, nrm=0.4)
    surf("t4_wafer", "#7F86B0", 0.14, "shell.nacre.b", metal=True, met=0.85, tint=0.45, nrm=0.6)
    surf("t4_lead", "#5E6266", 0.55, "metal.pewter", metal=True, met=0.70, tint=0.65)  # (metal.lead.sheet read as stone blocks)
    surf("t4_rocket_iron", "#4C4A46", 0.55, "metal.iron.pitted", metal=True, met=0.80, tint=0.55)
    surf("t4_rocket_red", "#7A2A22", 0.62, "metal.painted.chipped", tint=0.75)
    surf("t4_amber_glass", "#C48A2C", 0.12, "glass.bottle", tint=0.80, nrm=0.8)
    surf("t4_wicker", "#A98552", 0.80, "fibre.wicker", tint=0.78, nrm=2.6)
    surf("t4_lacquer", "#3A2A22", 0.30, "wood.lacquer", tint=0.70)
    surf("t4_quilt", "#B8B4A8", 0.90, "cloth.quilted.diamond", tint=0.65)
    surf("t4_vial_green", "#5FB88A", 0.10, "glass.clear", tint=0.85, nrm=0.4)
    surf("t4_vial_rose", "#C77FA8", 0.10, "glass.clear", tint=0.85, nrm=0.4)
    surf("t4_cork", "#A07850", 0.85, "bark.cork", tint=0.60)


# ---------------------------------------------------------------- shared parts
def _open_box(m, tile, w, d, h, t, lining=None, y0=0.0):
    """Watertight 1-piece manifold3d CSG open-top crate/coffer carcass with chamfered edges & rabbeted rim; optional floor lining."""
    holds_m3 = m.add_hollow_box_csg(
        tile, (w, h, d), wall_t=t, open_face="+y", bevel=min(0.005, 0.22 * t), rabbet_lip=True,
        center=(0.0, y0 + h * 0.5, 0.0),
    )
    if lining:
        m.add_box(lining, (w - 2 * t - 0.002, 0.004, d - 2 * t - 0.002), center=(0.0, y0 + t + 0.002, 0.0))
    return holds_m3


def _lid_up(m, tile, w, d, t, y_hinge, lining=None):
    """a lid hinged at the back and stood open upright, its inside facing the front"""
    m.add_box(tile, (w, d, t), center=(0.0, y_hinge + d * 0.5, -(d - t) * 0.5))
    if lining:
        m.add_box(lining, (w - 0.04, d - 0.04, 0.004), center=(0.0, y_hinge + d * 0.5, -d * 0.5 + t + 0.002))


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


def _handle(m, tile, x, y, z=0.0, side_axis="x"):
    """a drop handle on an end wall (an arc of iron or rope)"""
    m.add_torus(tile, 0.04, 0.006, n_maj=8, n_min=4, axis=side_axis, arc0=PI, arc1=TAU, offset=(x, y, z))


# ---------------------------------------------------------------- the props
def _musket():
    """a rifled musket laid on its side, 1.51 m: butt at -x, the barrel along its top edge (-z), lowest point y 0"""
    g = W.PropMeshBuilder("musket")
    butt = [(-0.755, -0.058), (-0.42, -0.020), (-0.42, 0.024), (-0.755, 0.060)]
    g.add_polygon_extrusion("t4_walnut", butt, 0.0, 0.038, bevel=0.004, rot=B._rot_x(-PI * 0.5))
    g.add_box("t4_walnut", (0.86, 0.030, 0.040), center=(0.01, 0.017, 0.0))
    g.add_box("t4_brass", (0.006, 0.036, 0.118), center=(-0.757, 0.019, 0.0))
    g.add_cylinder("t4_gunmetal", 0.011, 0.0095, 1.17, n_seg=8, axis="x", center=(0.165, 0.021, -0.026))
    g.add_cylinder("t4_gunmetal", 0.004, 0.004, 0.98, n_seg=5, axis="x", center=(0.23, 0.012, 0.024))
    g.add_box("t4_gunmetal", (0.12, 0.006, 0.030), center=(-0.36, 0.035, -0.010))
    g.add_box("t4_gunmetal", (0.030, 0.014, 0.012), center=(-0.32, 0.043, -0.028))
    g.add_box("t4_brass", (0.080, 0.010, 0.012), center=(-0.36, 0.015, 0.028))
    for x in (-0.10, 0.15, 0.40):
        g.add_box("t4_brass", (0.012, 0.040, 0.058), center=(x, 0.020, -0.006))
    return g


def _musket_chest(props):
    m = W.PropMeshBuilder("roketstad_rifled_musket_chest")
    w, d, h, t = 1.62, 0.50, 0.22, 0.022
    _open_box(m, "t4_chest_oak", w, d, h, t, lining="t4_baize")
    _lid_up(m, "t4_chest_oak", w, d, t, h, lining="t4_baize")
    # five muskets head to tail on the baize
    mk = _musket()
    y0 = t + 0.004
    for k in range(5):
        flip = k % 2 == 1
        W._copy_into(m, mk, rot=B._rot_y(PI) if flip else None, offset=(0.0, y0, -0.16 + 0.08 * k))
    # iron corner straps, hinges, end handles
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("t4_gunmetal", (0.06, h - 0.02, 0.004), center=(sx * (w * 0.5 - 0.04), h * 0.5, sz * (d * 0.5 + 0.002)))
        _handle(m, "t4_gunmetal", sx * (w * 0.5 + 0.004), 0.17, side_axis="x")
    for x in (-0.55, 0.55):
        m.add_cylinder("t4_gunmetal", 0.008, 0.008, 0.10, n_seg=6, axis="x", center=(x, h + 0.004, -d * 0.5 + 0.004))
    # on the lid's baize: a brace of pistols and two powder flasks under leather straps
    zl = -d * 0.5 + t + 0.004
    for k, x in enumerate((-0.52, -0.20)):
        s = -1.0 if k else 1.0
        m.add_box("t4_walnut", (0.22, 0.030, 0.022), center=(x, 0.47, zl + 0.011))
        m.add_box("t4_walnut", (0.040, 0.10, 0.024), center=(x - s * 0.10, 0.43, zl + 0.012), rot=B._rot_z(s * 0.35))
        m.add_cylinder("t4_gunmetal", 0.008, 0.007, 0.20, n_seg=6, axis="x", center=(x + s * 0.10, 0.487, zl + 0.012))
        m.add_box("hemp_rope", (0.010, 0.10, 0.006), center=(x, 0.47, zl + 0.025))
    for k, x in enumerate((0.25, 0.52)):
        m.add_ellipsoid("t4_walnut" if k else "t4_brass", (0.065, 0.09, 0.022), center=(x, 0.46, zl + 0.022), n_seg=10, n_rings=5)
        m.add_cylinder("t4_brass", 0.007, 0.005, 0.05, n_seg=6, center=(x, 0.575, zl + 0.022))
        m.add_box("rawhide_lash", (0.15, 0.012, 0.006), center=(x, 0.44, zl + 0.045))
    _parcel(props, m.name, m, _sk(m, top=(0.0, -d * 0.5 + t * 0.5), fy=0.25, tie=(0.62, 0.08, d * 0.5)))


def _scrap_bin(storages):
    W_, D_, H_ = 0.58, 0.44, 0.30
    sto = W.Storage("arcology_recycled_hardware_bin", floor=0.012, room=(0.56, 0.42, 0.27), holds_kg=80.0)
    b = sto.bin
    _open_box(b, "t4_bin_steel", W_, D_, H_, 0.008)
    # a rolled rim, angle-iron corners and rivet rows down them
    for sz in (-1.0, 1.0):
        b.add_cylinder("t4_bin_steel", 0.010, 0.010, W_ + 0.01, n_seg=6, axis="x", center=(0.0, H_, sz * D_ * 0.5))
    for sx in (-1.0, 1.0):
        b.add_cylinder("t4_bin_steel", 0.010, 0.010, D_, n_seg=6, axis="z", center=(sx * W_ * 0.5, H_, 0.0))
        for sz in (-1.0, 1.0):
            b.add_box("t4_scrap_rust", (0.035, H_ - 0.01, 0.035), center=(sx * (W_ * 0.5 - 0.012), (H_ - 0.01) * 0.5, sz * (D_ * 0.5 - 0.012)))
            for k in range(4):
                b.add_box("oiled_iron", (0.010, 0.010, 0.006), center=(sx * (W_ * 0.5 - 0.022), 0.05 + 0.065 * k, sz * (D_ * 0.5 + 0.007)))
        _handle(b, "oiled_iron", sx * (W_ * 0.5 + 0.004), 0.22, side_axis="x")
    # a seam strap round the middle
    for sz in (-1.0, 1.0):
        b.add_box("t4_scrap_rust", (W_ - 0.07, 0.03, 0.004), center=(0.0, 0.15, sz * (D_ * 0.5 + 0.002)))
    # the heap: reworked valves, hinges, gears and sheet-metal tools on a bed of mixed hardware
    hp = sto.heap
    hp.add_box("t4_scrap_rust", (W_ - 0.03, H_ - 0.07, D_ - 0.03), center=(0.0, 0.012 + (H_ - 0.07) * 0.5, 0.0))
    rng = np.random.default_rng(4101)
    for k in range(6):
        x, z = float(rng.uniform(-0.19, 0.19)), float(rng.uniform(-0.13, 0.13))
        hp.add_ellipsoid("t4_scrap_steel", (0.09, 0.035, 0.07), center=(x, H_ - 0.06, z), n_seg=8, n_rings=4,
                         wobble_seed=4110 + k, wobble_amp=0.30)
    yt = H_ - 0.03
    hp.add_gear_wheel("t4_scrap_steel", 0.052, 0.066, 0.016, n_teeth=8, center=(-0.15, yt + 0.02, -0.06), rot=B._rot_x(PI * 0.5 - 0.25))
    hp.add_gear_wheel("t4_scrap_rust", 0.034, 0.045, 0.014, n_teeth=8, center=(0.05, yt + 0.03, 0.10), rot=B._rot_x(PI * 0.5 + 0.30))
    hp.add_gear_wheel("t4_brass", 0.026, 0.035, 0.012, n_teeth=8, center=(0.18, yt + 0.025, -0.08), rot=B._rot_x(PI * 0.5 + 0.15))
    # two valve hand-wheels with their stems
    for k, (x, z) in enumerate(((-0.02, -0.08), (0.17, 0.09))):
        hp.add_torus("t4_scrap_steel" if k else "t4_rocket_red", 0.045, 0.007, n_maj=10, n_min=4, offset=(x, yt + 0.04, z), rot=B._rot_z(0.25))
        hp.add_box("t4_scrap_steel", (0.09, 0.008, 0.010), center=(x, yt + 0.04, z), rot=B._rot_z(0.25))
        hp.add_cylinder("t4_brass", 0.012, 0.012, 0.07, n_seg=6, center=(x, yt + 0.01, z), rot=B._rot_z(0.25))
    # a strap hinge, open
    hp.add_box("t4_scrap_steel", (0.12, 0.004, 0.035), center=(-0.10, yt + 0.035, 0.11), rot=B._rot_z(0.20))
    hp.add_box("t4_scrap_steel", (0.10, 0.004, 0.030), center=(-0.02, yt + 0.045, 0.12), rot=B._rot_z(-0.35))
    hp.add_cylinder("t4_scrap_steel", 0.005, 0.005, 0.04, n_seg=5, axis="z", center=(-0.045, yt + 0.045, 0.115))
    # a spanner and a pipe elbow
    hp.add_box("t4_scrap_steel", (0.20, 0.008, 0.020), center=(0.06, yt + 0.05, -0.02), rot=B._rot_y(0.6))
    hp.add_torus("t4_scrap_steel", 0.018, 0.006, n_maj=8, n_min=4, arc0=0.6, arc1=TAU - 0.6, offset=(0.14, yt + 0.05, -0.07))
    hp.add_torus("t4_scrap_rust", 0.05, 0.016, n_maj=6, n_min=6, axis="z", arc0=0.0, arc1=PI * 0.5, offset=(-0.20, yt, 0.07))
    storages.append((sto, lambda w: W._socks((0.0, 0.12, w[1] / 2), (0.0, w[2], 0.0), (0.24, 0.08, w[1] / 2))))


def _relic_crate(props):
    m = W.PropMeshBuilder("ancient_relic_numbered_crate")
    w, d, h, t = 0.54, 0.42, 0.30, 0.02
    _open_box(m, "t4_relic_wood", w, d, h, t)
    for sx in (-1.0, 1.0):
        m.add_box("t4_relic_wood", (0.04, h, 0.04), center=(sx * (w * 0.5 - 0.02), h * 0.5, d * 0.5 - 0.02))
        m.add_box("t4_relic_wood", (0.04, h, 0.04), center=(sx * (w * 0.5 - 0.02), h * 0.5, -d * 0.5 + 0.02))
        m.add_catenary_cable("hemp_rope", (sx * (w * 0.5 + 0.007), 0.23, -0.055), (sx * (w * 0.5 + 0.007), 0.23, +0.055),
                             radius=0.007, slack_ratio=1.22, strands=3, n_pts=10, n_sides=6)
    # the foam cradle and its three Ancient pieces, sunk in their cut-outs
    m.add_box("t4_foam", (w - 2 * t - 0.002, 0.17, d - 2 * t - 0.002), center=(0.0, t + 0.085, 0.0))
    yf = t + 0.17
    m.add_ellipsoid("t4_ancient_white", (0.075, 0.055, 0.10), center=(-0.13, yf + 0.01, 0.02), n_seg=14, n_rings=7)
    m.add_torus("t4_ancient_dark", 0.075, 0.018, n_maj=14, n_min=5, axis="z", arc0=0.0, arc1=PI, offset=(0.10, yf - 0.02, -0.06))
    m.add_box("t4_ancient_dark", (0.16, 0.022, 0.11), center=(0.10, yf + 0.006, 0.09), rot=B._rot_y(0.15))
    for k in range(3):
        m.add_box("t4_ancient_white", (0.12, 0.003, 0.008), center=(0.10, yf + 0.018, 0.06 + 0.025 * k), rot=B._rot_y(0.15))
    # the lot's tally on the front: studs in a row of four and a pair, and three notches cut in the top rail
    for k, x in enumerate((-0.16, -0.12, -0.08, -0.04, 0.04, 0.08)):
        m.add_cylinder("oiled_iron", 0.009, 0.008, 0.008, n_seg=6, axis="z", center=(x, 0.10, d * 0.5 + 0.004))
    for x in (0.12, 0.15, 0.18):
        m.add_box("t4_ancient_dark", (0.010, 0.030, 0.004), center=(x, h - 0.02, d * 0.5 + 0.001))
    m.add_box("oiled_iron", (w - 0.08, 0.02, 0.004), center=(0.0, 0.04, d * 0.5 + 0.002))
    _parcel(props, m.name, m, _sk(m, top=(w * 0.5 - 0.02, d * 0.5 - 0.02), fy=0.55, tie=(0.20, 0.06, d * 0.5)))


def _alloy_case(stacks):
    st = W.Stack("ancient_memory_alloy_bar_case", n_variants=2, solid="memory_alloy")
    w, d, h, t = 0.48, 0.36, 0.11, 0.016
    _open_box(st.base, "t4_alu", w, d, h, t, lining="t4_foam")
    _lid_up(st.base, "t4_alu", w, d, t, h, lining="t4_foam")
    for sx in (-1.0, 1.0):
        st.base.add_box("t4_case_black", (0.03, h + 0.004, d + 0.004), center=(sx * (w * 0.5 - 0.015), h * 0.5, 0.0))
    # foam rails the bars lie in
    for x in (-0.13, 0.13):
        st.base.add_box("t4_foam", (0.04, 0.012, d - 2 * t - 0.004), center=(x, t + 0.010, 0.0))
    # the bar: a cast trapezoid ingot, plain and heat-tinted
    bar_b, bar_t, bh = (0.38, 0.050), (0.36, 0.042), 0.034
    st.pieces[0].add_trapezoid_prism("t4_alloy_bright", bar_b, bar_t, bh, center=(0.0, bh * 0.5, 0.0))
    st.pieces[1].add_trapezoid_prism("t4_alloy_tint", bar_b, bar_t, bh, center=(0.0, bh * 0.5, 0.0))
    y = t + 0.016
    for course in range(2):
        for k in range(5):
            st.slot(0.0, y, -0.12 + 0.06 * k, 0.0, (k + course) % 2)
        y += bh + 0.002
    # the shock clamps across the bars, with their thumbscrews
    for x in (-0.13, 0.13):
        st.extras.add_box("t4_case_black", (0.03, 0.012, d - 2 * t), center=(x, y + 0.006, 0.0))
        for z in (-0.13, 0.13):
            st.extras.add_cylinder("t4_alu", 0.009, 0.009, 0.016, n_seg=6, center=(x, y + 0.018, z))
    stacks.append((st, lambda w_: W._socks((0.0, 0.06, w_[1] / 2), (0.0, w_[2], -w_[1] / 2 + 0.008), (0.16, 0.05, w_[1] / 2))))


def _servo_crate(props):
    m = W.PropMeshBuilder("rebuilt_high_torque_servo_crate")
    w, d, h, t = 0.52, 0.40, 0.22, 0.02
    _open_box(m, "t4_hardwood", w, d, h, t)
    m.add_box("straw_nest", (w - 2 * t - 0.004, 0.025, d - 2 * t - 0.004), center=(0.0, t + 0.0125, 0.0))
    for sx in (-1.0, 1.0):
        _handle(m, "oiled_iron", sx * (w * 0.5 + 0.004), 0.16)
    for sz in (-1.0, 1.0):
        m.add_box("oiled_iron", (w + 0.004, 0.025, 0.004), center=(0.0, 0.05, sz * (d * 0.5 + 0.002)))
    yb = t + 0.025
    r = 0.058
    for k, (x, z) in enumerate(((-0.10, -0.085), (0.10, -0.085), (-0.10, 0.085), (0.10, 0.085))):
        s = 1.0 if k % 2 == 0 else -1.0
        cy = yb + r
        # the machined can, a band of copper winding showing through the rebuilt casing, the gear head and its shaft
        m.add_cylinder("t4_alu", r, r, 0.15, n_seg=12, axis="x", center=(x - s * 0.02, cy, z))
        m.add_cylinder("t4_copper_coil", r + 0.002, r + 0.002, 0.05, n_seg=12, axis="x", center=(x - s * 0.02, cy, z), cap_bot=False, cap_top=False)
        m.add_box("t4_gunmetal", (0.05, 2 * r + 0.006, 2 * r + 0.006), center=(x + s * 0.075, cy, z))
        m.add_cylinder("t4_alu", 0.012, 0.012, 0.03, n_seg=6, axis="x", center=(x + s * 0.115, cy + 0.02, z))
        m.add_gear_wheel("t4_brass", 0.022, 0.030, 0.010, n_teeth=6, center=(x + s * 0.128, cy + 0.02, z), rot=B._rot_y(PI * 0.5))
        m.add_box("t4_gunmetal", (0.03, 0.012, 2 * r + 0.03), center=(x - s * 0.08, yb + 0.006, z))
    _parcel(props, m.name, m, _sk(m, top=(w * 0.5 - t * 0.5, 0.0), fy=0.55, tie=(0.18, 0.05, d * 0.5)))


def _insulator(m, x, y, z, n=3, axis="y"):
    """a porcelain post insulator: stacked sheds on a core"""
    prof = [(0.0, 0.0), (0.014, 0.0)]
    for k in range(n):
        y0 = 0.012 + 0.022 * k
        prof += [(0.014, y0), (0.026, y0 + 0.006), (0.014, y0 + 0.014)]
    yt = 0.012 + 0.022 * n
    prof += [(0.012, yt), (0.0, yt)]
    rot = None if axis == "y" else B._rot_x(PI * 0.5)
    m.add_lathe("t4_porcelain", prof, n_seg=8, rot=rot, offset=(x, y, z))
    return yt


def _relay_rack(props):
    m = W.PropMeshBuilder("hv_power_relay_switch_rack")
    w, d = 0.52, 0.32
    m.add_box("t4_hardwood", (w, 0.04, d), center=(0.0, 0.02, 0.0))
    # the slate panel standing at the back, framed by two posts and a capping rail
    pz = -d * 0.5 + 0.035
    m.add_box("t4_slate", (w - 0.06, 0.36, 0.025), center=(0.0, 0.22, pz))
    for sx in (-1.0, 1.0):
        m.add_box("t4_hardwood", (0.03, 0.40, 0.05), center=(sx * (w * 0.5 - 0.015), 0.20 + 0.02, pz))
        m.add_box("t4_hardwood", (0.03, 0.03, d - 0.03), center=(sx * (w * 0.5 - 0.015), 0.055, 0.0))
    m.add_box("t4_hardwood", (w, 0.03, 0.06), center=(0.0, 0.415, pz))
    fz = pz + 0.0125
    # three knife switches: two insulator posts each, the hinge and jaw clips, the blade thrown open, a porcelain grip
    for k, x in enumerate((-0.15, 0.0, 0.15)):
        for y in (0.14, 0.30):
            ln = _insulator(m, x, y, fz, n=2, axis="z")
            m.add_box("t4_copper_coil", (0.03, 0.02, 0.03), center=(x, y, fz + ln + 0.01))
        a = 0.6 + 0.25 * k
        bl = 0.15
        p0 = np.array([x, 0.14, fz + 0.07])
        p1 = p0 + bl * np.array([0.0, math.cos(a), math.sin(a)])
        m.add_box("t4_copper_coil", (0.012, bl, 0.004), center=tuple(0.5 * (p0 + p1)), rot=B._rot_x(a))
        m.add_cylinder("t4_porcelain", 0.010, 0.010, 0.05, n_seg=6, axis="x", center=tuple(p1))
    # two relay coils on the panel's foot, copper wound on dark cores, and the bus bar between the switches
    for x in (-0.12, 0.12):
        m.add_cylinder("t4_copper_coil", 0.032, 0.032, 0.07, n_seg=10, center=(x, 0.04 + 0.035, 0.06))
        m.add_cylinder("t4_gunmetal", 0.012, 0.012, 0.085, n_seg=6, center=(x, 0.04 + 0.0425, 0.06))
        m.add_box("t4_slate", (0.09, 0.015, 0.09), center=(x, 0.0475, 0.06))
    m.add_box("t4_copper_coil", (0.36, 0.012, 0.006), center=(0.0, 0.385, fz + 0.003))
    for x in (-0.18, 0.18):
        _insulator(m, x, 0.43, pz, n=3)
    _parcel(props, m.name, m, _sk(m, top=(0.0, pz), fy=0.12, tie=(0.20, 0.03, d * 0.5)))


def _circuit_case(props):
    m = W.PropMeshBuilder("etched_logic_circuit_board_case")
    w, d, h, t = 0.44, 0.30, 0.20, 0.018
    _open_box(m, "t4_chest_oak", w, d, h, t)
    for sx in (-1.0, 1.0):
        _handle(m, "t4_brass", sx * (w * 0.5 + 0.004), 0.15)
        # the slot rails on the end walls: ribs the boards run in
        for k in range(13):
            m.add_box("t4_hardwood", (0.010, h - t - 0.02, 0.004), center=(sx * (w * 0.5 - t - 0.005), t + (h - t) * 0.5, -0.12 + 0.02 * k))
    for k in range(12):
        z = -0.11 + 0.02 * k
        lift = 0.035 if k in (3, 8) else 0.0
        bh = 0.205
        yc = t + bh * 0.5 + lift
        m.add_box("t4_pcb", (0.38, bh, 0.003), center=(0.0, yc, z))
        # the gold traces and edge contacts on the face, and two black packages
        m.add_box("t4_gold", (0.30, 0.006, 0.0036), center=(0.01, yc + bh * 0.5 - 0.022, z + 0.0002))
        m.add_box("t4_gold", (0.20, 0.004, 0.0036), center=(-0.03, yc + bh * 0.5 - 0.040, z + 0.0002))
        m.add_box("t4_chip_black", (0.05, 0.035, 0.004), center=(-0.10 + 0.012 * (k % 3), yc + bh * 0.5 - 0.06, z + 0.0035))
        m.add_box("t4_chip_black", (0.03, 0.03, 0.004), center=(0.09, yc + bh * 0.5 - 0.065, z + 0.0035))
    _parcel(props, m.name, m, _sk(m, top=(w * 0.5 - t * 0.5, 0.0), fy=0.45, tie=(0.15, 0.05, d * 0.5)))


def _cryo_crate(props):
    m = W.PropMeshBuilder("cryo_vault_ancient_biogel_crate")
    w, d = 0.50, 0.30
    # the Ancient plinth with three cups, a frame of white posts and a carrying bar
    m.add_box("t4_ancient_white", (w, 0.05, d), center=(0.0, 0.025, 0.0))
    m.add_box("t4_ancient_dark", (w - 0.02, 0.008, d - 0.02), center=(0.0, 0.054, 0.0))
    for sx in (-1.0, 1.0):
        m.add_box("t4_ancient_white", (0.025, 0.40, 0.04), center=(sx * (w * 0.5 - 0.0125), 0.05 + 0.20, 0.0))
    m.add_box("t4_ancient_white", (w, 0.03, 0.05), center=(0.0, 0.465, 0.0))
    m.add_box("t4_ancient_dark", (0.16, 0.026, 0.026), center=(0.0, 0.493, 0.0))
    can = [(0.0, 0.0), (0.066, 0.0), (0.070, 0.02), (0.070, 0.30), (0.060, 0.325), (0.034, 0.335), (0.034, 0.35), (0.0, 0.35)]
    for k, x in enumerate((-0.15, 0.0, 0.15)):
        y0 = 0.058
        m.add_lathe("t4_ancient_white", can, n_seg=14, offset=(x, y0, 0.0))
        # the vacuum jacket's dark bands and the cap
        for y in (0.04, 0.27):
            m.add_cylinder("t4_ancient_dark", 0.0715, 0.0715, 0.018, n_seg=14, center=(x, y0 + y, 0.0), cap_bot=False, cap_top=False)
        m.add_cylinder("t4_ancient_dark", 0.040, 0.040, 0.03, n_seg=10, center=(x, y0 + 0.36, 0.0))
        # the sight-glass down the front: the gel's cold blue
        m.add_box("t4_cryo_glass", (0.028, 0.19, 0.012), center=(x, y0 + 0.155, 0.066))
        m.add_box("t4_ancient_dark", (0.040, 0.205, 0.008), center=(x, y0 + 0.155, 0.062))
        # rime on the cap
        m.add_ellipsoid("t4_frost", (0.03, 0.008, 0.026), center=(x + 0.008, y0 + 0.376, 0.004), n_seg=8, n_rings=3,
                        wobble_seed=4400 + k, wobble_amp=0.25)
    _parcel(props, m.name, m, _sk(m, top=(0.0, 0.0), fy=0.06, tie=(0.20, 0.03, d * 0.5)))


def _opal_case(props):
    m = W.PropMeshBuilder("photonic_bandgap_opal_case")
    w, d, h, t = 0.44, 0.32, 0.10, 0.016
    _open_box(m, "t4_rosewood", w, d, h, t)
    _lid_up(m, "t4_rosewood", w, d, t, h, lining="t4_velvet")
    # the velvet tray and its slot ridges
    m.add_box("t4_velvet", (w - 2 * t - 0.002, 0.05, d - 2 * t - 0.002), center=(0.0, t + 0.025, 0.0))
    yv = t + 0.05
    for z in (-0.045, 0.045):
        m.add_box("t4_velvet", (w - 2 * t - 0.004, 0.012, 0.012), center=(0.0, yv + 0.006, z))
    for x in (-0.10, 0.0, 0.10):
        m.add_box("t4_velvet", (0.012, 0.012, d - 2 * t - 0.004), center=(x, yv + 0.006, 0.0))
    # brass binding: corners, the lid's edge, a hasp
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("t4_brass", (0.03, h + 0.004, 0.03), center=(sx * (w * 0.5 - 0.013), h * 0.5, sz * (d * 0.5 - 0.013)))
        m.add_box("t4_brass", (0.025, d, t + 0.004), center=(sx * (w * 0.5 - 0.0125), h + d * 0.5, -(d - t) * 0.5))
    m.add_box("t4_brass", (w, 0.025, t + 0.004), center=(0.0, h + d - 0.0125, -(d - t) * 0.5))
    m.add_box("t4_brass", (0.04, 0.05, 0.006), center=(0.0, h - 0.02, d * 0.5 + 0.003))
    # the specimens: polished opals in eight slots, two matrix pieces in the end slots
    rng = np.random.default_rng(4501)
    k = 0
    for ix, x in enumerate((-0.155, -0.05, 0.05, 0.155)):
        for iz, z in enumerate((-0.09, 0.0, 0.09)):
            if iz == 1 and ix in (1, 2):
                continue
            mat = (ix in (0, 3) and iz == 1)
            rr = float(rng.uniform(0.026, 0.034))
            m.add_ellipsoid("t4_opal_matrix" if mat else "t4_opal", (rr * 1.25, rr * 0.55, rr), center=(x, yv + rr * 0.35, z),
                            n_seg=8, n_rings=5, wobble_seed=4510 + k, wobble_amp=0.22 if mat else 0.10)
            if mat:
                m.add_ellipsoid("t4_opal", (rr * 0.6, rr * 0.3, rr * 0.5), center=(x + 0.006, yv + rr * 0.55, z), n_seg=6, n_rings=3)
            k += 1
    # the centre: one large specimen on a brass stand
    m.add_cylinder("t4_brass", 0.03, 0.035, 0.012, n_seg=10, center=(0.0, yv + 0.006, 0.0))
    m.add_ellipsoid("t4_opal", (0.05, 0.03, 0.035), center=(0.0, yv + 0.035, 0.0), n_seg=10, n_rings=6, wobble_seed=4590, wobble_amp=0.08)
    _parcel(props, m.name, m, _sk(m, top=(0.0, -d * 0.5 + t * 0.5), fy=0.12, tie=(0.16, 0.03, d * 0.5)))


def _mech_pallet(props):
    m = W.PropMeshBuilder("forgemaster_mech_joint_pallet")
    w, d = 0.60, 0.44
    for z in (-0.17, 0.0, 0.17):
        m.add_box("timber_stave", (w, 0.07, 0.07), center=(0.0, 0.035, z))
    for k in range(5):
        m.add_box("timber_stave", (0.10, 0.022, d), center=(-0.24 + 0.12 * k, 0.081, 0.0))
    # the hex-weave armour plate, laid flat
    m.add_trapezoid_prism("t4_hexweave", (0.54, 0.38), (0.50, 0.34), 0.03, center=(0.0, 0.092 + 0.015, 0.0))
    yp = 0.122
    # the knee: a joint housing (axis z), the thigh and shin links, the hydraulic ram between them
    kx, ky = 0.12, yp + 0.075
    m.add_cylinder("t4_gunmetal", 0.07, 0.07, 0.13, n_seg=14, axis="z", center=(kx, ky, 0.0))
    m.add_cylinder("t4_brass", 0.03, 0.03, 0.15, n_seg=10, axis="z", center=(kx, ky, 0.0))
    m.add_box("t4_gunmetal", (0.30, 0.05, 0.09), center=(kx - 0.14, yp + 0.03, 0.10), rot=B._rot_z(0.10))
    m.add_box("t4_gunmetal", (0.22, 0.05, 0.09), center=(kx + 0.04, yp + 0.03, -0.11), rot=B._rot_y(-0.5))
    m.add_cylinder("t4_hydraulic", 0.042, 0.042, 0.26, n_seg=12, axis="x", center=(-0.10, yp + 0.06, -0.03))
    m.add_cylinder("t4_alu", 0.018, 0.018, 0.14, n_seg=8, axis="x", center=(0.08, yp + 0.06, -0.03))
    for x in (-0.24, 0.155):
        m.add_box("t4_gunmetal", (0.04, 0.07, 0.06), center=(x, yp + 0.06, -0.03))
    # hydraulic hose looping from the ram to the housing
    m.add_polyline_tube("rawhide_lash", [(-0.18, yp + 0.10, -0.03), (-0.12, yp + 0.16, 0.02), (0.02, yp + 0.17, 0.05),
                                          (kx - 0.03, ky + 0.06, 0.05)], 0.008, n_seg=5)
    # two chain tie-downs over the load to the outer runners
    for x in (-0.18, 0.20):
        m.add_torus("oiled_iron", 0.20, 0.007, n_maj=14, n_min=4, axis="x", arc0=0.0, arc1=PI, scale_xz=(0.85, 1.0),
                    offset=(x, 0.10, 0.0))
    _parcel(props, m.name, m, _sk(m, top=(kx, 0.0), fy=0.25, tie=(0.24, 0.04, d * 0.5 - 0.17 + 0.035)))


def _sensor_case(props):
    m = W.PropMeshBuilder("ancient_lidar_sensor_head_case")
    w, d, h, t = 0.46, 0.34, 0.16, 0.016
    _open_box(m, "t4_case_black", w, d, h, t)
    _lid_up(m, "t4_case_black", w, d, t, h, lining="t4_foam")
    # the shell's moulded ribs, latches and a carry handle
    for y in (0.05, 0.11):
        m.add_box("t4_case_black", (w + 0.008, 0.012, d + 0.008), center=(0.0, y, 0.0))
    for x in (-0.15, 0.15):
        m.add_box("t4_alu", (0.04, 0.04, 0.008), center=(x, h - 0.025, d * 0.5 + 0.008))
    m.add_torus("t4_case_black", 0.05, 0.010, n_maj=8, n_min=4, axis="z", arc0=0.0, arc1=PI, offset=(0.0, h - 0.01, d * 0.5 + 0.02))
    # the foam bed and the sensor head in its cut-out: a white Ancient body, a dark glass dome
    m.add_box("t4_foam", (w - 2 * t - 0.002, 0.11, d - 2 * t - 0.002), center=(0.0, t + 0.055, 0.0))
    yf = t + 0.11
    m.add_cylinder("t4_ancient_white", 0.10, 0.095, 0.08, n_seg=16, center=(-0.04, yf + 0.01, 0.0))
    m.add_cylinder("t4_ancient_dark", 0.097, 0.097, 0.012, n_seg=16, center=(-0.04, yf + 0.054, 0.0))
    m.add_lathe("t4_dome_glass", [(0.09 * math.cos(a), 0.09 * math.sin(a)) for a in np.linspace(0.0, PI * 0.5, 6)],
                n_seg=16, offset=(-0.04, yf + 0.06, 0.0))
    # a coiled lead in the corner pocket
    m.add_torus("t4_case_black", 0.045, 0.008, n_maj=10, n_min=4, offset=(0.15, yf + 0.01, 0.06))
    m.add_box("t4_alu", (0.03, 0.02, 0.02), center=(0.15, yf + 0.016, 0.0))
    _parcel(props, m.name, m, _sk(m, top=(0.0, -d * 0.5 + t * 0.5), fy=0.15, tie=(0.20, 0.04, d * 0.5)))


def _wafer_box(props):
    m = W.PropMeshBuilder("ancient_ic_wafer_cassette_box")
    w, d, h, t = 0.40, 0.30, 0.16, 0.016
    _open_box(m, "t4_lead", w, d, h, t)
    # the copper lining showing at the rim
    for sz in (-1.0, 1.0):
        m.add_box("t4_copper_coil", (w - 2 * t, h - t - 0.004, 0.003), center=(0.0, t + (h - t) * 0.5, sz * (d * 0.5 - t - 0.0015)))
    for sx in (-1.0, 1.0):
        m.add_box("t4_copper_coil", (0.003, h - t - 0.004, d - 2 * t - 0.006), center=(sx * (w * 0.5 - t - 0.0015), t + (h - t) * 0.5, 0.0))
    # the lead lid, slid back over the rear half
    m.add_box("t4_lead", (w + 0.01, 0.014, 0.17), center=(0.0, h + 0.007, -d * 0.5 + 0.075))
    m.add_box("t4_copper_coil", (w - 0.04, 0.003, 0.15), center=(0.0, h - 0.0015, -d * 0.5 + 0.075))
    # the wafer cassette standing in the front half: two side plates, bars, eight wafers, a handle
    cz = 0.065
    for x in (-0.12, 0.12):
        m.add_box("t4_case_black", (0.008, 0.17, 0.12), center=(x, t + 0.085, cz))
    for y, z in ((t + 0.01, cz - 0.05), (t + 0.01, cz + 0.05), (t + 0.08, cz + 0.058)):
        m.add_box("t4_case_black", (0.24, 0.01, 0.01), center=(0.0, y, z))
    for k in range(8):
        m.add_cylinder("t4_wafer", 0.068, 0.068, 0.002, n_seg=16, axis="x", center=(-0.0875 + 0.025 * k, t + 0.08, cz))
    m.add_box("t4_case_black", (0.24, 0.012, 0.02), center=(0.0, t + 0.175, cz))
    m.add_box("t4_case_black", (0.04, 0.035, 0.012), center=(0.0, t + 0.195, cz))
    _parcel(props, m.name, m, _sk(m, top=(0.0, -0.10), fy=0.45, tie=(0.15, 0.05, d * 0.5)))


def _rocket():
    """a finned Republic spin-rocket along x, 0.65 m nose to fins, its axis at y 0"""
    g = W.PropMeshBuilder("rocket")
    r = 0.045
    g.add_cylinder("t4_rocket_iron", r, r, 0.46, n_seg=10, axis="x", center=(-0.02, 0.0, 0.0))
    g.add_lathe("t4_rocket_red", [(r, 0.0), (0.040, 0.05), (0.026, 0.10), (0.0, 0.13)], n_seg=10, axis="x", offset=(0.21, 0.0, 0.0))
    g.add_cylinder("t4_rocket_iron", 0.034, r, 0.04, n_seg=10, axis="x", center=(-0.27, 0.0, 0.0))
    for y in (-0.15, 0.12):
        g.add_cylinder("t4_rocket_red", r + 0.002, r + 0.002, 0.02, n_seg=10, axis="x", center=(y, 0.0, 0.0), cap_bot=False, cap_top=False)
    # four fins, canted for the spin, inside the rocket's own bay (0.068 m from the axis)
    for k in range(4):
        a = PI * 0.25 + k * PI * 0.5
        rf = r + 0.010
        g.add_box("t4_rocket_iron", (0.10, 0.022, 0.004), center=(-0.24, rf * math.cos(a), rf * math.sin(a)),
                  rot=B._rot_x(a) @ B._rot_y(0.12))
    return g


def _rocket_crate(props):
    m = W.PropMeshBuilder("roketstad_spin_rocket_crate")
    w, d, h, t = 0.70, 0.46, 0.20, 0.02
    _open_box(m, "t4_chest_oak", w, d, h, t)
    # two low dividers making three bays (lower than the rockets: from above the rockets show), saddle blocks under them
    for z in (-0.072, 0.072):
        m.add_box("t4_chest_oak", (w - 2 * t, 0.08, 0.014), center=(0.0, t + 0.04, z))
    rk = _rocket()
    for k, z in enumerate((-0.145, 0.0, 0.145)):
        for x in (-0.15, 0.15):
            m.add_box("t4_hardwood", (0.04, 0.03, 0.10), center=(x, t + 0.015, z))
        W._copy_into(m, rk, rot=B._rot_x(0.4 * k), offset=(0.005, t + 0.03 + 0.045, z))
    # iron straps round the crate and the end handles
    for x in (-0.25, 0.25):
        for sz in (-1.0, 1.0):
            m.add_box("oiled_iron", (0.035, h, 0.004), center=(x, h * 0.5, sz * (d * 0.5 + 0.002)))
        m.add_box("oiled_iron", (0.035, 0.004, d + 0.008), center=(x, -0.0 + 0.002, 0.0))
    for sx in (-1.0, 1.0):
        m.add_box("oiled_iron", (0.004, 0.035, d), center=(sx * (w * 0.5 + 0.002), h - 0.03, 0.0))
        _handle(m, "hemp_rope", sx * (w * 0.5 + 0.004), 0.12)
    _parcel(props, m.name, m, _sk(m, top=(w * 0.5 - t * 0.5, 0.0), fy=0.45, tie=(0.30, 0.05, d * 0.5)))


def _carboy(props):
    m = W.PropMeshBuilder("dalab_vat_biogel_carboy_crate")
    # a low wicker foot-basket the carboy sits in, then the glass, caged in wicker ribs and hoops
    m.add_cylinder("t4_wicker", 0.205, 0.21, 0.10, n_seg=16, center=(0.0, 0.05, 0.0))
    m.add_torus("t4_wicker", 0.21, 0.014, n_maj=16, n_min=4, offset=(0.0, 0.10, 0.0))
    glass = [(0.0, 0.03), (0.17, 0.03), (0.19, 0.08), (0.195, 0.19), (0.18, 0.28), (0.12, 0.355), (0.05, 0.395), (0.042, 0.44),
             (0.048, 0.445), (0.0, 0.445)]
    m.add_lathe("t4_amber_glass", glass, n_seg=16)
    prof_r = [(0.212, 0.10), (0.205, 0.19), (0.190, 0.28), (0.130, 0.36), (0.065, 0.40)]
    for k in range(12):
        a = k * TAU / 12.0
        pts = [(rr * math.sin(a), y, rr * math.cos(a)) for rr, y in prof_r]
        m.add_polyline_tube("t4_wicker", pts, 0.008, n_seg=4)
    for rr, y in ((0.209, 0.165), (0.196, 0.255), (0.135, 0.355)):
        m.add_torus("t4_wicker", rr, 0.008, n_maj=16, n_min=3, offset=(0.0, y, 0.0))
    # two carrying loops of twisted cane at the shoulder
    for sx in (-1.0, 1.0):
        m.add_torus("t4_wicker", 0.05, 0.010, n_maj=8, n_min=4, axis="x", arc0=-PI * 0.5, arc1=PI * 0.5,
                    offset=(sx * 0.17, 0.31, 0.0), rot=B._rot_z(sx * 0.6))
    # the stopper: a cork, a cloth cap tied down
    m.add_cylinder("t4_cork", 0.040, 0.044, 0.04, n_seg=10, center=(0.0, 0.46, 0.0))
    m.add_ellipsoid("jar_tie_linen", (0.06, 0.02, 0.06), center=(0.0, 0.48, 0.0), n_seg=10, n_rings=4, wobble_seed=4801, wobble_amp=0.15)
    m.add_torus("hemp_rope", 0.047, 0.005, n_maj=10, n_min=4, offset=(0.0, 0.445, 0.0))
    _parcel(props, m.name, m, _sk(m, top=(0.0, 0.0), fy=0.45, tie=(0.10, 0.06, 0.19)))


def _processor_case(props):
    m = W.PropMeshBuilder("assembled_processor_core_case")
    w, d, h, t = 0.44, 0.34, 0.14, 0.018
    _open_box(m, "t4_porcelain", w, d, h, t, lining="t4_foam")
    # brass shielding: the frame's edges and a mesh lid stood open
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box("t4_brass", (0.02, h + 0.004, 0.02), center=(sx * (w * 0.5 - 0.008), h * 0.5, sz * (d * 0.5 - 0.008)))
    for sz in (-1.0, 1.0):
        m.add_box("t4_brass", (w, 0.016, 0.02), center=(0.0, h - 0.006, sz * (d * 0.5 - 0.008)))
    yz = -d * 0.5 + 0.01
    for sx in (-1.0, 1.0):
        m.add_box("t4_brass", (0.02, d, 0.012), center=(sx * (w * 0.5 - 0.01), h + d * 0.5, yz))
    for y in (h + 0.01, h + d - 0.01):
        m.add_box("t4_brass", (w, 0.02, 0.012), center=(0.0, y, yz))
    for k in range(7):
        m.add_box("t4_brass", (0.006, d - 0.02, 0.004), center=(-0.18 + 0.06 * k, h + d * 0.5, yz))
    for k in range(4):
        m.add_box("t4_brass", (w - 0.02, 0.006, 0.004), center=(0.0, h + 0.07 + 0.065 * k, yz))
    # twelve cores: a ceramic package each, its brass heat-sink fins on top
    yb = t + 0.004
    for i in range(4):
        for j in range(3):
            x, z = -0.135 + 0.09 * i, -0.085 + 0.085 * j
            m.add_box("t4_porcelain", (0.07, 0.022, 0.07), center=(x, yb + 0.011, z))
            for f in (-0.02, 0.0, 0.02):
                m.add_box("t4_brass", (0.06, 0.024, 0.004), center=(x, yb + 0.034, z + f))
    _parcel(props, m.name, m, _sk(m, top=(0.0, yz), fy=0.45, tie=(0.16, 0.04, d * 0.5)))


def _genecraft_chest(props):
    m = W.PropMeshBuilder("dalab_genecraft_coldchain_chest")
    w, d, h, t = 0.52, 0.36, 0.20, 0.022
    _open_box(m, "t4_lacquer", w, d, h, t)
    # quilted insulation inside, a rack of ampoules standing in it
    m.add_box("t4_quilt", (w - 2 * t - 0.002, 0.07, d - 2 * t - 0.002), center=(0.0, t + 0.035, 0.0))
    for sz in (-1.0, 1.0):
        m.add_box("t4_quilt", (w - 2 * t - 0.004, h - t - 0.004, 0.012), center=(0.0, t + (h - t) * 0.5, sz * (d * 0.5 - t - 0.006)))
    yq = t + 0.07
    for row, z in enumerate((-0.05, 0.03)):
        for k in range(6):
            x = -0.175 + 0.07 * k
            vial = "t4_vial_green" if (k + row) % 2 == 0 else "t4_vial_rose"
            m.add_cylinder(vial, 0.013, 0.013, 0.10, n_seg=6, center=(x, yq + 0.02, z))
            m.add_cylinder("t4_brass", 0.010, 0.014, 0.016, n_seg=6, center=(x, yq + 0.078, z))
    # the lid propped open at 35 degrees, quilted underneath
    a = math.radians(35.0)
    hz = -d * 0.5
    rot = B._rot_x(-a)
    for size, off, tile in (((w, 0.03, d), (0.0, 0.015, d * 0.5), "t4_lacquer"), ((w - 0.05, 0.006, d - 0.05), (0.0, -0.003, d * 0.5), "t4_quilt")):
        c = np.array([0.0, h, hz]) + rot @ np.array(off)
        m.add_box(tile, size, center=tuple(c), rot=rot)
    # brass bands, and the pressure fittings on the front: two valve wheels, a pipe loop and a bare gauge
    for x in (-0.20, 0.20):
        m.add_box("t4_brass", (0.03, h + 0.004, d + 0.006), center=(x, h * 0.5, 0.0), )
    fz = d * 0.5
    for x in (-0.15, 0.15):
        m.add_cylinder("t4_brass", 0.010, 0.010, 0.03, n_seg=6, axis="z", center=(x, 0.11, fz + 0.015))
        m.add_torus("t4_brass", 0.032, 0.006, n_maj=10, n_min=4, axis="z", offset=(x, 0.11, fz + 0.032))
        m.add_box("t4_brass", (0.064, 0.008, 0.006), center=(x, 0.11, fz + 0.032))
    m.add_polyline_tube("t4_brass", [(-0.15, 0.06, fz + 0.012), (-0.08, 0.04, fz + 0.02), (0.0, 0.05, fz + 0.02),
                                     (0.08, 0.04, fz + 0.02), (0.15, 0.06, fz + 0.012)], 0.007, n_seg=6)
    m.add_cylinder("t4_brass", 0.040, 0.040, 0.02, n_seg=12, axis="z", center=(0.0, 0.12, fz + 0.01))
    m.add_cylinder("t4_porcelain", 0.033, 0.033, 0.004, n_seg=12, axis="z", center=(0.0, 0.12, fz + 0.021))
    m.add_box("t4_chip_black", (0.004, 0.028, 0.003), center=(0.006, 0.128, fz + 0.024), rot=B._rot_z(-0.6))
    # rime where the cold leaks at the lid's lip
    m.add_ellipsoid("t4_frost", (0.10, 0.006, 0.012), center=(0.05, h, d * 0.5 - 0.012), n_seg=8, n_rings=3, wobble_seed=4901)
    _parcel(props, m.name, m, _sk(m, top=(0.0, -0.02), fy=0.30, tie=(0.22, 0.05, d * 0.5)))


def build(props, stacks, storages):
    _musket_chest(props)
    _scrap_bin(storages)
    _relic_crate(props)
    _alloy_case(stacks)
    _servo_crate(props)
    _relay_rack(props)
    _circuit_case(props)
    _cryo_crate(props)
    _opal_case(props)
    _mech_pallet(props)
    _sensor_case(props)
    _wafer_box(props)
    _rocket_crate(props)
    _carboy(props)
    _processor_case(props)
    _genecraft_chest(props)


TAU = 2.0 * PI
