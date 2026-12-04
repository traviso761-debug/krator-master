#!/usr/bin/env python3
"""
godot/tools/build_trade_goods_wave.py: the trade goods that had no cargo prop, by batch
(the scope: MASTER-SCOPE-INDEX.md, "Unimplemented Trade Goods (64 / 118)").

  python godot/tools/build_trade_goods_wave.py            # every batch built so far
  python godot/tools/build_trade_goods_wave.py --list     # the props and the goods they carry, nothing written

Built on build_modular_trade_cargo_props.py (its PropMeshBuilder, sockets, tile library and 1K export), so a prop here
follows the same contract as the 93 before it: 1 unit = 1 m, +Y up, +Z the front, min_y = 0 at the footprint's middle,
the span exactly the target [W, D, H], Socket_Emblem/Seal/Flourish (+ the _Front/_Top/_Tie names) ray-snapped onto the
surface, 1K albedo and 512 normal + ORM sampled from core/materials/library, TEXCOORD_0/1 and tangents.

Batches written so far:
  OIL  cookingoil: food oil (sesame, nut and seed oil) in glazed stoneware jars, crated. Kept apart from petroleum (the
       Geomancers' crude and naphtha, `petroleum_naphtha_drum`, a riveted metal drum): the simulation split `oil` into
       `cookingoil` (a food) and `petroleum` (a fuel) on claude/sim-master-1203 (7ac2954e4), and the continental table's
       `oil` (openworld/trade-gemini.json: "crude oil & petrol", class fuel) is the petroleum.
  T1   bulk, fuels, metals and industrial minerals (13): ship-timber, coal, fireclay, alkali, timber, peat, copper, zinc,
       gunpowder, silica-sand, clay, brick, tin.
"""

from __future__ import annotations

import math
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_modular_trade_cargo_props as B  # noqa: E402

PropMeshBuilder = B.PropMeshBuilder
TAU = B.TAU

# good id (openworld/trade-gemini.json, or the sim's own id) -> the prop that carries it. item_catalog.gd's
# CANONICAL_TRADE_GOOD_MAP reads the same names: keep the two in step (godot/tests/trade_goods_map_test.gd checks it).
GOODS: Dict[str, str] = {
    "cookingoil": "cookingoil_jar_crate",
    "ship-timber": "naval_spar_ship_timber_cradle",
    "coal": "coal_hopper_barge_basket",
    "fireclay": "refractory_fireclay_crucible_crate",
    "alkali": "catch_alkali_natron_keg",
    "timber": "joinery_timber_plank_stack",
    "peat": "footfall_malting_peat_bale",
    "copper": "copper_ingot_oxhide_stack",
    "zinc": "zinc_brass_spelter_bar_crate",
    "gunpowder": "corned_gunpowder_hazard_keg",
    "silica-sand": "washed_silica_cullet_sack",
    "clay": "potters_clay_pug_bale",
    "brick": "jimjam_silt_brick_pallet",
    "tin": "stamped_tin_pig_bundle",
}


# ---------------------------------------------------------------- tiles: the library's maps, tinted
def register_wave_tiles(tile_lib: Dict[str, B.TileData]) -> None:
    S = B.TILE_CORE
    fbm_a = B._periodic_fbm(S, [2, 4, 8, 16], [0.44, 0.28, 0.18, 0.10], seed=1201)
    fbm_f = B._periodic_fbm(S, [8, 16, 32, 48], [0.38, 0.28, 0.20, 0.14], seed=1207)
    fbm_r = B._periodic_fbm(S, [3, 6, 12, 24], [0.40, 0.30, 0.20, 0.10], seed=1213)
    yy = np.arange(S, dtype=np.float32)[:, None] / S

    def surf(name: str, hex_col: str, rough: float, lib: Optional[str], metal: bool = False, met: float = 0.0,
             h: Optional[np.ndarray] = None, tint: float = 0.70, nrm: float = 2.4) -> None:
        target = B._hex_rgb(hex_col)
        base = B._load_lib_rgb(lib, "albedo.jpg", S) if lib else None
        base = B._make_tileable(base) if base is not None else None
        hh = np.broadcast_to(np.asarray(h if h is not None else 0.55 * fbm_a + 0.45 * fbm_f, np.float32), (S, S)).copy()
        if base is not None:
            lum = base.mean(axis=-1, keepdims=True)
            rel = np.clip(lum / max(float(lum.mean()), 0.12), 0.55, 1.45)
            alb = target[None, None, :] * rel * tint + base * (1.0 - tint)
            hh = 0.6 * hh + 0.4 * lum[..., 0]
        else:
            alb = target[None, None, :] * (0.86 + 0.28 * (0.6 * fbm_a + 0.4 * hh))[..., None]
        ao = np.clip(0.94 - 0.22 * (1.0 - hh), 0.58, 1.0)
        rgh = np.clip(rough + 0.10 * (fbm_r - 0.5), 0.30, 0.92)
        mt = np.full((S, S), met if metal else 0.0, np.float32)
        tile_lib[name] = B.TileData(name, metal, np.clip(alb, 0.0, 1.0).astype(np.float32),
                                    np.stack([ao, rgh, mt], axis=-1).astype(np.float32), B._height_to_normal(hh, nrm))

    grain = 0.5 + 0.35 * np.sin(TAU * (yy * 3.0 + 0.6 * fbm_a)) + 0.15 * fbm_f
    # cooking oil: an olive-brown stoneware glaze, the pressed oil's amber where it has run, a cloth tie
    surf("oil_jar_glaze", "#57391F", 0.34, "ceramic.glaze", tint=0.88, nrm=1.6)
    surf("pressed_oil", "#C2912A", 0.30, None, h=0.5 + 0.2 * fbm_a, nrm=0.8)
    surf("jar_tie_linen", "#D8CBAE", 0.84, "cloth.linen.sea")
    # T1
    surf("spar_wood", "#C8A276", 0.70, "wood.timber", h=grain, nrm=2.6)
    surf("spar_endgrain", "#B48A5E", 0.76, "wood.endgrain")
    surf("plank_oak", "#9E7148", 0.68, "wood.timber", h=grain)
    surf("coal_lump", "#1C1C20", 0.52, "rock.coal", tint=0.55, nrm=3.0)
    surf("fireclay_cream", "#E2D2B2", 0.84, "ceramic.terracotta", tint=0.80)
    surf("straw_nest", "#D2B977", 0.86, "ground.withered_grass", tint=0.62, nrm=3.0)
    surf("natron_crust", "#EEEAE0", 0.80, "ground.soda.crust", tint=0.55)
    surf("peat_turf", "#3B2B1F", 0.90, "ground.peat.black", tint=0.50, nrm=3.0)
    surf("copper_cast", "#B9683A", 0.42, "metal.copper.mantra", metal=True, met=0.90, tint=0.55)
    surf("sphalerite_ore", "#5E6266", 0.58, "rock.sphalerite", tint=0.45, nrm=2.8)
    surf("zinc_spelter", "#9EA9B5", 0.40, "metal.pewter", metal=True, met=0.88, tint=0.55)
    surf("hazard_red", "#A3271F", 0.62, "wood.painted", tint=0.78)
    surf("sack_linen", "#CDBE9C", 0.86, "cloth.linen.sea", tint=0.70)
    surf("silica_sand", "#EAE2D0", 0.88, "ground.sand.dune", tint=0.55)
    surf("cullet_glass", "#9DC9B4", 0.30, "glass.bottle", tint=0.60, nrm=1.4)
    surf("potter_clay", "#8E7C6B", 0.74, "earth.clay.raw", tint=0.62)
    surf("damp_cloth", "#B5AA94", 0.80, "cloth.linen.sea", tint=0.66)
    surf("brick_red", "#A4523A", 0.84, "ceramic.terracotta", tint=0.80, nrm=2.2)
    surf("brick_yellow", "#CFAE76", 0.84, "ceramic.terracotta", tint=0.85, nrm=2.2)
    surf("tin_pig", "#D9D6CC", 0.30, "metal.pewter", metal=True, met=0.92, tint=0.85, nrm=0.8)


# ---------------------------------------------------------------- shared parts
def _crate(m: PropMeshBuilder, tile: str, w: float, d: float, h: float, slats: int = 3, post: float = 0.035) -> None:
    """an open slatted crate: a floor, four corner posts, slats along each side with gaps (the contents show)"""
    m.add_box(tile, (w, 0.02, d), center=(0.0, 0.01, 0.0))
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            m.add_box(tile, (post, h, post), center=(sx * (w - post) * 0.5, h * 0.5, sz * (d - post) * 0.5))
    gap = h / slats
    for k in range(slats):
        y = 0.04 + gap * k + gap * 0.32
        sh = gap * 0.5
        for sz in (-1.0, 1.0):
            m.add_box(tile, (w - 2 * post, sh, 0.014), center=(0.0, y, sz * (d * 0.5 - 0.009)))
        for sx in (-1.0, 1.0):
            m.add_box(tile, (0.014, sh, d - 2 * post), center=(sx * (w * 0.5 - 0.009), y, 0.0))


def _keg(m: PropMeshBuilder, tile: str, r_mid: float, r_end: float, h: float, n: int = 18) -> None:
    prof = [(0.0, 0.0), (r_end, 0.0)]
    for k in range(1, 8):
        t = k / 8.0
        prof.append((r_end + (r_mid - r_end) * math.sin(math.pi * t), h * t))
    prof += [(r_end, h), (r_end * 0.93, h), (r_end * 0.93, h - 0.012), (0.0, h - 0.012)]
    m.add_lathe(tile, prof, n_seg=n)


def _keg_r(r_mid: float, r_end: float, h: float, y: float) -> float:
    return r_end + (r_mid - r_end) * math.sin(math.pi * min(max(y / h, 0.0), 1.0))


def _socks(front, top, tie, front_nrm=(0.0, 0.0, 1.0)):
    return B._std_sockets(front_xyz=front, top_xyz=top, tie_xyz=tie, front_nrm=front_nrm, include_short_aliases=True)


# ---------------------------------------------------------------- the props
def build_props() -> List[Tuple[str, Tuple[float, float, float], PropMeshBuilder, list]]:
    props = []

    # cookingoil_jar_crate: four glazed stoneware oil jars, stoppered with a cloth cap tied at the neck, oil run down one
    # shoulder, in a low slatted crate on a straw bed. Ceramic and wood, a food vessel: nothing like the naphtha drum.
    m = PropMeshBuilder("cookingoil_jar_crate")
    W, D = 0.50, 0.42
    _crate(m, "timber_stave", W, D, 0.16, slats=2)
    m.add_box("straw_nest", (W - 0.06, 0.03, D - 0.06), center=(0.0, 0.035, 0.0))
    jar = [(0.0, 0.0), (0.055, 0.0), (0.075, 0.03), (0.092, 0.10), (0.090, 0.17), (0.070, 0.23), (0.040, 0.262),
           (0.030, 0.275), (0.030, 0.300), (0.036, 0.306), (0.036, 0.316), (0.0, 0.316)]
    for k, (jx, jz) in enumerate(((-0.11, -0.095), (0.11, -0.095), (-0.11, 0.095), (0.11, 0.095))):
        off = (jx, 0.04, jz)
        m.add_lathe("oil_jar_glaze", jar, n_seg=16, offset=off)
        # the cloth cap over the mouth, tied round the neck with cord
        m.add_ellipsoid("jar_tie_linen", (0.046, 0.022, 0.046), center=(jx, 0.04 + 0.318, jz), n_seg=10, n_rings=4,
                        wobble_seed=40 + k, wobble_amp=0.10)
        m.add_torus("hemp_rope", 0.034, 0.005, n_maj=12, n_min=4, offset=(jx, 0.04 + 0.290, jz))
        # oil run from the lip down the shoulder: a thin amber tongue on the glaze, front-facing jars only
        if jz > 0:
            a = 0.35 if jx > 0 else -0.35
            pts = [(jx + 0.036 * math.sin(a), 0.04 + 0.300, jz + 0.036 * math.cos(a)),
                   (jx + 0.060 * math.sin(a), 0.04 + 0.245, jz + 0.060 * math.cos(a)),
                   (jx + 0.087 * math.sin(a), 0.04 + 0.180, jz + 0.087 * math.cos(a)),
                   (jx + 0.091 * math.sin(a), 0.04 + 0.130, jz + 0.091 * math.cos(a))]
            for p0, p1, r0 in zip(pts[:-1], pts[1:], (0.007, 0.006, 0.005)):
                m.add_tube("pressed_oil", p0, p1, r0, r0 * 0.85, n_seg=6)
    sk = m.normalize_to_envelope((0.50, 0.42, 0.36), _socks((0.0, 0.11, 0.212), (0.11, 0.36, 0.095), (0.0, 0.09, 0.21)))
    props.append(("cookingoil_jar_crate", (0.50, 0.42, 0.36), m, sk))

    # naval_spar_ship_timber_cradle: three debarked spar logs on two notched chocks, chained down
    m = PropMeshBuilder("naval_spar_ship_timber_cradle")
    L = 0.62
    for sx in (-0.21, 0.21):
        m.add_box("timber_stave", (0.07, 0.07, 0.44), center=(sx, 0.035, 0.0))
    logs = ((-0.105, 0.07 + 0.075, 0.075), (0.105, 0.07 + 0.075, 0.075), (0.0, 0.07 + 0.075 + 0.128, 0.072))
    for k, (z, y, r) in enumerate(logs):
        m.add_cylinder("spar_wood", r * 0.96, r, L, n_seg=14, axis="x", center=(0.0, y, z), cap_bot=False, cap_top=False)
        for sx in (-1.0, 1.0):
            m.add_cylinder("spar_endgrain", r * (0.96 if sx < 0 else 1.0), r * (0.96 if sx < 0 else 1.0), 0.006, n_seg=14,
                           axis="x", center=(sx * L * 0.5, y, z))
    for sx in (-0.21, 0.21):
        m.add_torus("oiled_iron", 0.205, 0.009, n_maj=22, n_min=5, axis="x", scale_xz=(1.0, 0.62), offset=(sx, 0.20, 0.0))
    sk = m.normalize_to_envelope((0.62, 0.44, 0.36), _socks((0.0, 0.145, 0.22), (0.0, 0.36, 0.0), (0.21, 0.30, 0.10)))
    props.append(("naval_spar_ship_timber_cradle", (0.62, 0.44, 0.36), m, sk))

    # coal_hopper_barge_basket: an iron-banded timber crib heaped with glossy coal (anthracite, not charcoal sticks)
    m = PropMeshBuilder("coal_hopper_barge_basket")
    W, D, H = 0.56, 0.44, 0.24
    _crate(m, "oak_keg", W, D, H, slats=3, post=0.04)
    for y in (0.06, H - 0.03):
        m.add_box("oiled_iron", (W + 0.004, 0.016, 0.006), center=(0.0, y, D * 0.5 + 0.002))
        m.add_box("oiled_iron", (W + 0.004, 0.016, 0.006), center=(0.0, y, -D * 0.5 - 0.002))
    m.add_box("coal_lump", (W - 0.05, H - 0.06, D - 0.05), center=(0.0, 0.03 + (H - 0.06) * 0.5, 0.0))
    rng = np.random.default_rng(311)
    for k in range(26):
        x = float(rng.uniform(-0.22, 0.22))
        z = float(rng.uniform(-0.16, 0.16))
        crown = 1.0 - (x / 0.26) ** 2 - (z / 0.20) ** 2
        y = H - 0.02 + 0.09 * max(crown, 0.0)
        rr = float(rng.uniform(0.026, 0.046))
        m.add_ellipsoid("coal_lump", (rr, rr * 0.75, rr * 0.9), center=(x, y, z), n_seg=6, n_rings=3, wobble_seed=500 + k,
                        wobble_amp=0.28)
    sk = m.normalize_to_envelope((0.56, 0.44, 0.36), _socks((0.0, 0.12, 0.222), (0.0, 0.33, 0.0), (0.26, 0.20, 0.20)))
    props.append(("coal_hopper_barge_basket", (0.56, 0.44, 0.36), m, sk))

    # refractory_fireclay_crucible_crate: straw-nested cream crucibles and two tuyere pipes
    m = PropMeshBuilder("refractory_fireclay_crucible_crate")
    W, D = 0.52, 0.42
    _crate(m, "timber_stave", W, D, 0.18, slats=2)
    m.add_box("straw_nest", (W - 0.06, 0.05, D - 0.06), center=(0.0, 0.045, 0.0))
    cru = [(0.0, 0.0), (0.050, 0.0), (0.062, 0.02), (0.074, 0.16), (0.078, 0.18), (0.064, 0.18), (0.060, 0.03), (0.0, 0.03)]
    for jx, jz in ((-0.13, -0.08), (0.0, -0.08), (0.13, -0.08)):
        m.add_lathe("fireclay_cream", cru, n_seg=14, offset=(jx, 0.06, jz))
    for k, jz in enumerate((0.07, 0.12)):
        m.add_cylinder("fireclay_cream", 0.03, 0.026, 0.40, n_seg=10, axis="x", center=(0.0, 0.09 + 0.02 * k, jz))
        m.add_cylinder("ivanchai_brick", 0.014, 0.012, 0.402, n_seg=8, axis="x", center=(0.0, 0.09 + 0.02 * k, jz))
    for k in range(7):
        m.add_ellipsoid("straw_nest", (0.05, 0.016, 0.03), center=(-0.18 + 0.06 * k, 0.07, 0.0 if k % 2 else -0.15),
                        n_seg=6, n_rings=3, wobble_seed=700 + k, wobble_amp=0.3)
    sk = m.normalize_to_envelope((0.52, 0.42, 0.30), _socks((0.0, 0.10, 0.212), (0.0, 0.30, -0.08), (0.24, 0.14, 0.20)))
    props.append(("refractory_fireclay_crucible_crate", (0.52, 0.42, 0.30), m, sk))

    # catch_alkali_natron_keg: a coopered keg, wax-sealed lid, a heap of white soda crust on the lid and a tally slate
    m = PropMeshBuilder("catch_alkali_natron_keg")
    rm, re_, h = 0.19, 0.165, 0.40
    _keg(m, "oak_keg", rm, re_, h)
    for y in (0.035, 0.12, h - 0.12, h - 0.035):
        m.add_torus("oiled_iron", _keg_r(rm, re_, h, y) + 0.003, 0.007, n_maj=20, n_min=4, offset=(0.0, y, 0.0))
    m.add_cylinder("resin_bung", 0.15, 0.15, 0.012, n_seg=18, center=(0.0, h - 0.006, 0.0))
    for k in range(9):
        a = k * 2.4
        rr = 0.03 + 0.012 * (k % 3)
        m.add_ellipsoid("natron_crust", (rr, rr * 0.55, rr * 0.8), center=(0.06 * math.cos(a), h + 0.012, 0.06 * math.sin(a)),
                        n_seg=7, n_rings=3, wobble_seed=900 + k, wobble_amp=0.25)
    m.add_box("slate_pan", (0.10, 0.07, 0.008), center=(0.0, 0.22, rm + 0.004))
    sk = m.normalize_to_envelope((0.40, 0.40, 0.46), _socks((0.0, 0.22, 0.20), (0.06, 0.44, 0.0), (0.12, 0.32, 0.15)))
    props.append(("catch_alkali_natron_keg", (0.40, 0.40, 0.46), m, sk))

    # joinery_timber_plank_stack: sawn planks in three courses on stickers, two rope ties
    m = PropMeshBuilder("joinery_timber_plank_stack")
    L = 0.62
    y = 0.0
    for course in range(3):
        m.add_box("timber_stave", (0.04, 0.025, 0.40), center=(-0.22, y + 0.0125, 0.0))
        m.add_box("timber_stave", (0.04, 0.025, 0.40), center=(0.22, y + 0.0125, 0.0))
        y += 0.025
        for k in range(4):
            tile = "plank_oak" if (k + course) % 3 else "hardwood_dark"
            m.add_box(tile, (L - 0.012 * ((k + course) % 2), 0.055, 0.088), center=(0.0, y + 0.0275, -0.15 + 0.1 * k))
        y += 0.055
    for sx in (-0.14, 0.14):
        m.add_torus("hemp_rope", 0.225, 0.008, n_maj=20, n_min=4, axis="x", scale_xz=(1.0, 0.72), offset=(sx, y * 0.5, 0.0))
    sk = m.normalize_to_envelope((0.62, 0.42, 0.28), _socks((0.0, 0.14, 0.21), (0.0, 0.28, 0.0), (0.14, 0.22, 0.20)))
    props.append(("joinery_timber_plank_stack", (0.62, 0.42, 0.28), m, sk))

    # footfall_malting_peat_bale: a corded brick-stack of cut turves, fibrous and dark
    m = PropMeshBuilder("footfall_malting_peat_bale")
    rng = np.random.default_rng(613)
    for course in range(4):
        along_x = course % 2 == 0
        for k in range(3):
            jitter = float(rng.uniform(-0.008, 0.008))
            if along_x:
                m.add_box("peat_turf", (0.50, 0.075, 0.115), center=(jitter, 0.0375 + 0.08 * course, -0.125 + 0.125 * k))
            else:
                m.add_box("peat_turf", (0.155, 0.075, 0.37), center=(-0.17 + 0.17 * k, 0.0375 + 0.08 * course, jitter))
    for sx in (-0.12, 0.12):
        m.add_torus("hemp_rope", 0.21, 0.007, n_maj=20, n_min=4, axis="x", scale_xz=(0.8, 1.0), offset=(sx, 0.16, 0.0))
    sk = m.normalize_to_envelope((0.52, 0.40, 0.34), _socks((0.0, 0.16, 0.20), (0.0, 0.34, 0.0), (0.12, 0.24, 0.19)))
    props.append(("footfall_malting_peat_bale", (0.52, 0.40, 0.34), m, sk))

    # copper_ingot_oxhide_stack: oxhide ingots (the four-handled pillow shape) crossed on a timber pallet
    m = PropMeshBuilder("copper_ingot_oxhide_stack")
    for sz in (-0.15, 0.0, 0.15):
        m.add_box("timber_stave", (0.54, 0.03, 0.06), center=(0.0, 0.015, sz))
    m.add_box("timber_stave", (0.54, 0.018, 0.40), center=(0.0, 0.039, 0.0))
    # the oxhide outline: a slab whose four sides bow inward, its corners drawn out into the four carrying lugs
    hx, hz, sag, lug = 0.21, 0.135, 0.03, 0.022
    hide = []
    for t in np.linspace(-1.0, 1.0, 7)[:-1]:
        hide.append((hx - sag * math.cos(0.5 * math.pi * t), hz * t))
    hide.append((hx + lug, hz + lug * 0.8))
    for t in np.linspace(1.0, -1.0, 9)[1:-1]:
        hide.append((hx * t, hz - sag * math.cos(0.5 * math.pi * t)))
    hide.append((-hx - lug, hz + lug * 0.8))
    for t in np.linspace(1.0, -1.0, 7)[1:-1]:
        hide.append((-hx + sag * math.cos(0.5 * math.pi * t), hz * t))
    hide.append((-hx - lug, -hz - lug * 0.8))
    for t in np.linspace(-1.0, 1.0, 9)[1:-1]:
        hide.append((hx * t, -hz + sag * math.cos(0.5 * math.pi * t)))
    hide.append((hx + lug, -hz - lug * 0.8))
    y = 0.048
    for course in range(5):
        rot = B._rot_y(0.10 * (course % 2) - 0.05)
        m.add_polygon_extrusion("copper_cast", hide, 0.0, 0.028, bevel=0.004,
                                rot=rot @ B._rot_x(-math.pi * 0.5), offset=(0.004 * (course % 2), y, 0.0))
        y += 0.030
    sk = m.normalize_to_envelope((0.56, 0.42, 0.22), _socks((0.0, 0.10, 0.21), (0.0, 0.22, 0.0), (0.24, 0.05, 0.19)))
    props.append(("copper_ingot_oxhide_stack", (0.56, 0.42, 0.22), m, sk))

    # zinc_brass_spelter_bar_crate: a low heavy crate of blue-grey spelter bars, a few sphalerite lumps in the corner
    m = PropMeshBuilder("zinc_brass_spelter_bar_crate")
    W, D, H = 0.52, 0.40, 0.18
    _crate(m, "hardwood_dark", W, D, H, slats=2, post=0.04)
    for course in range(2):
        for k in range(5):
            m.add_trapezoid_prism("zinc_spelter", (0.40, 0.058), (0.37, 0.040), 0.040,
                                  center=(-0.03, 0.022 + 0.043 * course, -0.13 + 0.064 * k))
    for k in range(5):
        m.add_ellipsoid("sphalerite_ore", (0.032, 0.026, 0.03), center=(0.20, 0.06 + 0.02 * (k % 2), -0.12 + 0.06 * k),
                        n_seg=6, n_rings=3, wobble_seed=1300 + k, wobble_amp=0.32)
    for x in (-0.12, 0.12):
        m.add_box("oiled_iron", (0.03, 0.006, D + 0.004), center=(x, H + 0.003, 0.0))
    sk = m.normalize_to_envelope((0.52, 0.40, 0.22), _socks((0.0, 0.10, 0.20), (0.0, 0.22, 0.0), (0.24, 0.14, 0.19)))
    props.append(("zinc_brass_spelter_bar_crate", (0.52, 0.40, 0.22), m, sk))

    # corned_gunpowder_hazard_keg: oak keg with COPPER hoops (no iron: no spark), a red hazard band, a wooden bung
    m = PropMeshBuilder("corned_gunpowder_hazard_keg")
    rm, re_, h = 0.17, 0.148, 0.40
    _keg(m, "oak_keg", rm, re_, h)
    for y in (0.03, 0.10, h - 0.10, h - 0.03):
        m.add_torus("copper_hammered", _keg_r(rm, re_, h, y) + 0.003, 0.007, n_maj=20, n_min=4, offset=(0.0, y, 0.0))
    m.add_cylinder("hazard_red", rm + 0.003, rm + 0.003, 0.06, n_seg=20, center=(0.0, h * 0.5, 0.0), cap_bot=False, cap_top=False)
    m.add_cylinder("timber_stave", 0.022, 0.026, 0.022, n_seg=10, center=(0.0, h + 0.006, 0.0))
    m.add_cylinder("timber_stave", 0.016, 0.018, 0.016, n_seg=8, axis="z", center=(0.0, h * 0.5, rm + 0.008))
    sk = m.normalize_to_envelope((0.36, 0.36, 0.42), _socks((0.0, 0.29, 0.17), (0.07, 0.42, 0.0), (0.10, 0.10, 0.14)))
    props.append(("corned_gunpowder_hazard_keg", (0.36, 0.36, 0.42), m, sk))

    # washed_silica_cullet_sack: a heavy linen sack rolled down at the mouth on pale quartz sand and green cullet
    m = PropMeshBuilder("washed_silica_cullet_sack")
    sack = [(0.0, 0.0), (0.15, 0.0), (0.19, 0.03), (0.205, 0.12), (0.200, 0.22), (0.185, 0.27), (0.180, 0.28), (0.0, 0.28)]
    m.add_lathe("sack_linen", sack, n_seg=18, scale_xz=(1.0, 0.82),
                lobe_fn=lambda a, y: 1.0 + 0.04 * math.sin(3.0 * a + 1.0) * min(y / 0.1, 1.0))
    m.add_torus("sack_linen", 0.182, 0.022, n_maj=18, n_min=5, scale_xz=(1.0, 0.82), offset=(0.0, 0.285, 0.0))
    m.add_ellipsoid("silica_sand", (0.17, 0.05, 0.14), center=(0.0, 0.29, 0.0), n_seg=12, n_rings=4)
    rng = np.random.default_rng(1409)
    for k in range(8):
        a = float(rng.uniform(0, TAU))
        r = float(rng.uniform(0.0, 0.11))
        m.add_ellipsoid("cullet_glass", (0.022, 0.012, 0.016), center=(r * math.cos(a), 0.322, r * 0.8 * math.sin(a)),
                        n_seg=5, n_rings=3, wobble_seed=1400 + k, wobble_amp=0.35)
    sk = m.normalize_to_envelope((0.44, 0.36, 0.36), _socks((0.0, 0.14, 0.18), (0.0, 0.36, 0.0), (0.13, 0.30, 0.13)))
    props.append(("washed_silica_cullet_sack", (0.44, 0.36, 0.36), m, sk))

    # potters_clay_pug_bale: pug blocks of grey and terracotta clay under damp cloth, on slats
    m = PropMeshBuilder("potters_clay_pug_bale")
    for sz in (-0.14, 0.0, 0.14):
        m.add_box("timber_stave", (0.48, 0.025, 0.07), center=(0.0, 0.0125, sz))
    # pugs: wedged loaves with rounded ends (a lathe along x, squared a little), two courses of three
    pug = [(0.0, -0.17), (0.035, -0.168), (0.048, -0.155), (0.052, -0.12), (0.052, 0.12), (0.048, 0.155), (0.035, 0.168),
           (0.0, 0.17)]
    for course in range(2):
        for k in range(3):
            tile = "potter_clay" if (k + course) % 2 else "fireclay_cream"
            m.add_lathe(tile, pug, n_seg=12, axis="y", scale_xz=(1.45, 1.0),
                        lobe_fn=lambda a, y: 1.0 + 0.10 * math.cos(4.0 * a) ** 2,
                        rot=B._rot_x(math.pi * 0.5), offset=(-0.155 + 0.155 * k, 0.025 + 0.05 + 0.10 * course, 0.0))
    # the damp cloth laid over the top and down the back
    m.add_box("damp_cloth", (0.47, 0.008, 0.36), center=(0.0, 0.025 + 0.204 + 0.004, -0.01))
    m.add_box("damp_cloth", (0.47, 0.14, 0.008), center=(0.0, 0.025 + 0.204 - 0.07, -0.175))
    m.add_box("damp_cloth", (0.15, 0.06, 0.008), center=(-0.16, 0.025 + 0.204 - 0.03, 0.172))
    # the cord that ties it down, and the potter's cutting wire laid on top with its two wooden toggles
    for sx in (-0.10, 0.10):
        m.add_torus("hemp_rope", 0.20, 0.006, n_maj=20, n_min=4, axis="x", scale_xz=(0.6, 0.94), offset=(sx, 0.13, -0.005))
    y_top = 0.025 + 0.204 + 0.010
    m.add_tube("tin_pewter", (-0.12, y_top, 0.06), (0.12, y_top, 0.09), 0.0018, n_seg=5)
    for p in ((-0.13, y_top + 0.006, 0.058), (0.13, y_top + 0.006, 0.092)):
        m.add_cylinder("timber_stave", 0.009, 0.009, 0.05, n_seg=8, axis="z", center=p)
    sk = m.normalize_to_envelope((0.48, 0.38, 0.26), _socks((0.06, 0.12, 0.19), (0.0, 0.26, 0.0), (-0.16, 0.20, 0.19)))
    props.append(("potters_clay_pug_bale", (0.48, 0.38, 0.26), m, sk))

    # jimjam_silt_brick_pallet: red and yellow flood-silt bricks cross-stacked on skids, one strap
    m = PropMeshBuilder("jimjam_silt_brick_pallet")
    # a square cube of bricks (two long by four wide), each course turned a quarter on the one below, so the stack locks
    for sz in (-0.17, 0.17):
        m.add_box("timber_stave", (0.48, 0.035, 0.06), center=(0.0, 0.0175, sz))
    m.add_box("timber_stave", (0.48, 0.015, 0.46), center=(0.0, 0.0425, 0.0))
    y = 0.05
    bl, bw, bh, gap = 0.22, 0.105, 0.062, 0.004
    pitch_l, pitch_w = bl + gap, bw + gap
    rng = np.random.default_rng(2207)
    for course in range(4):
        for i in range(2):
            for j in range(4):
                tile = "brick_yellow" if rng.uniform() < 0.22 else "brick_red"
                a = (i - 0.5) * pitch_l
                b = (j - 1.5) * pitch_w
                if course % 2 == 0:
                    m.add_box(tile, (bl, bh, bw), center=(a, y + bh * 0.5, b))
                else:
                    m.add_box(tile, (bw, bh, bl), center=(b, y + bh * 0.5, a))
        y += bh + gap
    for sx in (-0.12, 0.12):
        m.add_torus("rawhide_lash", 0.17, 0.006, n_maj=22, n_min=4, axis="x", scale_xz=(0.81, 1.34),
                    offset=(sx, 0.05 + 2.0 * (bh + gap), 0.0))
    sk = m.normalize_to_envelope((0.48, 0.48, 0.34), _socks((0.0, 0.18, 0.24), (0.0, 0.34, 0.0), (0.12, 0.10, 0.24)))
    props.append(("jimjam_silt_brick_pallet", (0.48, 0.48, 0.34), m, sk))

    # stamped_tin_pig_bundle: bright cast tin pigs, wire-bound in a stack, a rawhide carry loop
    m = PropMeshBuilder("stamped_tin_pig_bundle")
    for course in range(3):
        n = 4 - (course % 2)
        for k in range(n):
            z = (-0.12 + 0.08 * k) + (0.04 if n == 3 else 0.0)
            m.add_trapezoid_prism("tin_pig", (0.42, 0.072), (0.38, 0.052), 0.05, center=(0.0, 0.025 + 0.052 * course, z))
    for x in (-0.13, 0.13):
        m.add_torus("tin_pewter", 0.17, 0.004, n_maj=20, n_min=4, axis="x", scale_xz=(0.55, 1.0), offset=(x, 0.08, 0.0))
    m.add_torus("rawhide_lash", 0.07, 0.008, n_maj=14, n_min=4, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, 0.156, 0.0))
    sk = m.normalize_to_envelope((0.44, 0.34, 0.24), _socks((0.0, 0.08, 0.17), (0.0, 0.17, 0.0), (0.13, 0.12, 0.17)))
    props.append(("stamped_tin_pig_bundle", (0.44, 0.34, 0.24), m, sk))

    return props


def main() -> None:
    if "--list" in sys.argv:
        for g, p in GOODS.items():
            print(f"{g:<14} -> {p}.glb")
        return
    B.OUT_TRADE_DIR.mkdir(parents=True, exist_ok=True)
    tile_lib = B.synthesize_tile_library()
    register_wave_tiles(tile_lib)
    specs = build_props()
    names = [s[0] for s in specs]
    assert sorted(names) == sorted(GOODS.values()), f"the props and GOODS differ: {sorted(set(names) ^ set(GOODS.values()))}"
    fails = []
    for idx, (pname, wdh, mb, sockets) in enumerate(specs, 1):
        tris, nbytes, bmin, bmax = B.export_ringsea_throne_cargo_glb_1k(B.OUT_TRADE_DIR / f"{pname}.glb", pname, mb, sockets, tile_lib, {})
        span = bmax - bmin
        cx, cz = 0.5 * (bmin[0] + bmax[0]), 0.5 * (bmin[2] + bmax[2])
        print(f"  [{idx:>2}/{len(specs)}] {pname + '.glb':<42} {tris:>5} tris  {span[0]:.3f} x {span[2]:.3f} x {span[1]:.3f} m"
              f"  min_y {bmin[1]:+.5f}  {nbytes / 1024.0:6.1f} KB")
        if not (160 <= tris <= 2400):
            fails.append(f"{pname}: {tris} tris")
        if abs(float(bmin[1])) > 5e-4:
            fails.append(f"{pname}: min_y {bmin[1]:.5f}")
        if abs(cx) > 0.002 or abs(cz) > 0.002:
            fails.append(f"{pname}: centre ({cx:.4f}, {cz:.4f})")
        if max(abs(span[0] - wdh[0]), abs(span[2] - wdh[1]), abs(span[1] - wdh[2])) > 0.003:
            fails.append(f"{pname}: span {span} != {wdh}")
        if not (0.32 - 1e-3 <= max(wdh[0], wdh[1]) <= 0.62 + 1e-3 and 0.22 - 1e-3 <= wdh[2] <= 0.52 + 1e-3):
            fails.append(f"{pname}: {wdh} outside the cart-bed grid (0.32-0.62 x 0.22-0.52 m)")
        if pname == "corned_gunpowder_hazard_keg":
            # a powder keg is hooped in copper: nothing ferrous may touch it (sparks)
            bad = [t for t in mb._pos if any(s in t for s in ("iron", "steel"))]
            if bad:
                fails.append(f"{pname}: ferrous tiles {bad}")
    if fails:
        raise SystemExit("build_trade_goods_wave: FAILED\n  " + "\n  ".join(fails))
    print(f"build_trade_goods_wave: {len(specs)} props written to {B.OUT_TRADE_DIR}")


if __name__ == "__main__":
    main()
