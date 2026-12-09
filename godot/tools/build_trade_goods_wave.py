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

How an amount shows (godot/krator/CARGO.md): every prop is parcels (counted whole) unless it is written here as a Stack
(base, pieces at slots in fill order: copper, tin, brick, timber, peat, ship-timber) or a Storage (bin and heap: coal).
Those are built at their natural size and also write their parts and godot/data/props/trade/cargo_amounts.json.

Batches written so far:
  OIL  cookingoil: food oil (sesame, nut and seed oil) in glazed stoneware jars, crated. Kept apart from petroleum (the
       Geomancers' crude and naphtha, `petroleum_naphtha_drum`, a riveted metal drum): the simulation split `oil` into
       `cookingoil` (a food) and `petroleum` (a fuel) on claude/sim-master-1203 (7ac2954e4), and the continental table's
       `oil` (openworld/trade-gemini.json: "crude oil & petrol", class fuel) is the petroleum.
  T1   bulk, fuels, metals and industrial minerals (13): ship-timber, coal, fireclay, alkali, timber, peat, copper, zinc,
       gunpowder, silica-sand, clay, brick, tin.
  T2-T5 in their own modules beside this one (trade_goods_t2.py, _t3, _t4, _t5), each with GOODS, SOLIDS, HOLDS, LONG,
       tiles(surf, noise) and build(props, stacks, storages); this file assembles and exports them. A module may also
       have TWINS {prop: good}: a cargo prop that carries a good another prop draws (T5's lamp-oil ewer for `oil`).
  T5   the Xanadu sphere's goods (silk, brocade, coin, saffron, opal, moonglass, cacaocake, wheels, honey, wax, latex),
       tea as pressed bricks, and the Beacon's lamp-oil ewer (a twin of `oil`).
  T6   the Rift war's cargo (tools, powder; round shot and arrow sheaves as twins).
  T7   the Sultanate's gold (settlements/xanadu/GOLD-PROPS-SCOPE.md 8): gold as 1 kg bars on a tray (a stack), goldore as
       the mill's sealed concentrate sack, the bullion road's sealed chest (a twin of `gold`), and two drawn props that hold
       no stock (PROPS: the gold leaf crate and the gold thread case).
  A module may also have PROPS [name]: props it draws and exports that are not cargo (no good, no amount rule).

Every rule written to cargo_amounts.json names the good its prop carries (`good`), so the catalog knows the density of a
prop drawn by its own id.

  python godot/tools/build_trade_goods_wave.py --only T3  # one batch's props only, and only its rules upserted
"""

from __future__ import annotations

import json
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
    "lacquersap": "lacquer_sap_tapping_cask",
    "lacquer": "refined_lacquer_jar_crate",
    "lacquerware": "lacquerware_padded_chest",
}


BATCH_MODULES = ("trade_goods_t2", "trade_goods_t3", "trade_goods_t4", "trade_goods_t5", "trade_goods_t6", "trade_goods_t7")


ONLY = ""   # --only T<N>: that batch alone is read (the others may be half-written by their builders)


def batches() -> Dict[str, object]:
    """the batch modules there are, by name (T2...), imported late: they import this file for its parts"""
    import importlib
    out: Dict[str, object] = {}
    for mn in BATCH_MODULES:
        if ONLY and mn.rsplit("_", 1)[1].upper() != ONLY:
            continue
        if (Path(__file__).resolve().parent / f"{mn}.py").exists():
            out[mn.rsplit("_", 1)[1].upper()] = importlib.import_module(mn)
    return out


def all_goods() -> Dict[str, str]:
    g = dict(GOODS)
    for mod in batches().values():
        g.update(mod.GOODS)
    return g


def all_plain() -> List[str]:
    """props a batch draws that are not cargo: no good, no amount rule (instantiate_cargo refuses them)"""
    out: List[str] = []
    for mod in batches().values():
        out += list(getattr(mod, "PROPS", []))
    return out


def all_twins() -> Dict[str, str]:
    """cargo props that are not a good's drawing, each with the good it carries: {prop: good}"""
    t: Dict[str, str] = {}
    for mod in batches().values():
        t.update(getattr(mod, "TWINS", {}))
    return t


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
    # T2-T4: each batch's own surfaces (a batch names its tiles with its own prefix: t2_, t3_, t4_)
    noise = {"fbm_a": fbm_a, "fbm_f": fbm_f, "fbm_r": fbm_r, "grain": grain, "yy": yy, "S": S}
    for mod in batches().values():
        mod.tiles(surf, noise)

    # LAC: true lacquerware chain (Xanadu & Eternians, openworld/TRADE-SCOPE.md 7.6)
    surf("lacquer_sap_raw", "#3A2110", 0.24, None, h=0.5 + 0.18 * fbm_a, nrm=0.9)
    surf("lacquer_crimson", "#961E18", 0.14, "wood.lacquer", tint=0.82, nrm=0.7)
    surf("lacquer_obsidian", "#181414", 0.12, "wood.lacquer", tint=0.90, nrm=0.6)
    surf("lacquer_gilt", "#DCAC3C", 0.26, "metal.gilt.leaf", metal=True, met=0.92, tint=0.75, nrm=0.9)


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


# ---------------------------------------------------------------- how an amount is drawn (godot/krator/CARGO.md)
# Every cargo prop shows its amount one of three ways; the game never scales a prop to mean "less":
#   parcels  (the default) the whole prop is one parcel: an amount is a count of full-size parcels (kegs, sacks, crates)
#   stack    counted pieces (ingots, planks, bricks, turves): the prop is a base and one piece laid at slots in fill
#            order, so an amount is how many slots are filled. Writes <prop>__base.glb, <prop>__piece[N].glb
#   storage  loose bulk in a bin (coal): the bin stays, the heap in it rises with the amount. Writes <prop>__bin.glb and
#            <prop>__heap.glb; the heap's height is scaled from the bin floor
# The rules go to godot/data/props/trade/cargo_amounts.json, keyed by prop; a prop not in it is parcels.
AMOUNTS_JSON = "cargo_amounts.json"


def _copy_into(dst: PropMeshBuilder, src: PropMeshBuilder, rot: Optional[np.ndarray] = None, offset=None) -> None:
    for tile in src._pos:
        dst.add_raw(tile, np.vstack(src._pos[tile]), np.vstack(src._nrm[tile]), np.vstack(src._uv[tile]),
                    np.concatenate(src._idx[tile]), rot=rot, offset=offset)


def _volume(mb: PropMeshBuilder) -> float:
    """the enclosed volume (m3) of a builder's closed parts (divergence theorem; add_raw winds them outward)"""
    v = 0.0
    for tile in mb._pos:
        p = np.vstack(mb._pos[tile]).astype(np.float64)
        t = np.concatenate(mb._idx[tile]).reshape(-1, 3)
        v += float(np.einsum("ij,ij->i", p[t[:, 0]], np.cross(p[t[:, 1]], p[t[:, 2]])).sum()) / 6.0
    return abs(v)


# what a unit of each prop holds, real: a stack's piece is the good itself (its mass = its volume x the solid's density);
# a parcel or bin holds `holds_m3` of room (the good's packed density fills it) up to `holds_kg` (what it can bear)
SOLID_KG_M3 = {"copper": 8960.0, "tin": 7300.0, "brick": 1800.0, "plank": 700.0, "spar": 520.0, "peat": 400.0}
PARCEL_HOLDS = {
    # prop: (holds_m3, holds_kg): measured off the prop's own inside (jars, keg bores, sack, crate floor x depth)
    "cookingoil_jar_crate": (0.026, 40.0),            # four jars of about 6.5 L
    "refractory_fireclay_crucible_crate": (0.014, 30.0),  # three crucibles and two tuyeres, as fired ware
    "catch_alkali_natron_keg": (0.033, 60.0),         # the keg's bore: 0.33 m across, 0.38 m deep
    "zinc_brass_spelter_bar_crate": (0.020, 110.0),   # the crate's floor x the bars' depth
    "corned_gunpowder_hazard_keg": (0.024, 40.0),     # a small powder keg (a full one is 45 kg)
    "washed_silica_cullet_sack": (0.024, 50.0),       # the sack, rolled down at the mouth
    "potters_clay_pug_bale": (0.025, 60.0),           # six pugs under the cloth
    "lacquer_sap_tapping_cask": (0.028, 40.0),        # coopered sap cask: 0.30 m bore x 0.39 m deep (~28 kg raw sap)
    "refined_lacquer_jar_crate": (0.024, 38.0),       # four 6 L stoneware lacquer jars in a slatted crate
    "lacquerware_padded_chest": (0.048, 28.0),        # padded chest of nested lacquered bowls, boxes and trays (~18 kg)
}


def _only_tile(mb: PropMeshBuilder, st=None) -> PropMeshBuilder:
    """a piece without its dunnage (the stickers under a plank are packing, not the good)"""
    out = PropMeshBuilder(mb.name + "__good")
    for tile in mb._pos:
        if tile == "timber_stave":
            continue
        out.add_raw(tile, np.vstack(mb._pos[tile]), np.vstack(mb._nrm[tile]), np.vstack(mb._uv[tile]), np.concatenate(mb._idx[tile]))
    return out


def _bounds(*mbs: PropMeshBuilder) -> Tuple[np.ndarray, np.ndarray]:
    pts = np.vstack([np.vstack(v) for mb in mbs for v in mb._pos.values()])
    return pts.min(axis=0), pts.max(axis=0)


def _edge_sockets(mb: PropMeshBuilder):
    """the three packaging sockets on a part's own faces (front middle, top middle, front right), unsnapped"""
    lo, hi = _bounds(mb)
    ym = 0.5 * (lo[1] + hi[1])
    out = B._std_sockets(front_xyz=(0.0, ym, float(hi[2])), top_xyz=(0.0, float(hi[1]), 0.0),
                         tie_xyz=(0.7 * float(hi[0]), ym, float(hi[2])), include_short_aliases=True)
    for s in out:
        s.snap_to_mesh = False
    return out


class Stack:
    """a stack-mode prop: an optional base, piece variants laid at slots (x, y, z, yaw, variant) in fill order, and
    extras (ties, bands) drawn only on the full prop. Built at its natural size (no envelope scaling), so the pieces the
    game lays one by one are the full prop's own"""

    def __init__(self, name: str, n_variants: int = 1, solid: str = "") -> None:
        self.name = name
        self.solid = solid
        self.base = PropMeshBuilder(name + "__base")
        self.pieces = [PropMeshBuilder(f"{name}__piece" + ("" if v == 0 else str(v))) for v in range(n_variants)]
        self.extras = PropMeshBuilder(name + "__extras")
        self.slots: List[Tuple[float, float, float, float, int]] = []

    def slot(self, x: float, y: float, z: float, yaw: float = 0.0, variant: int = 0) -> None:
        self.slots.append((x, y, z, yaw, variant))

    def assemble(self) -> PropMeshBuilder:
        m = PropMeshBuilder(self.name)
        _copy_into(m, self.base)
        for (x, y, z, yaw, v) in self.slots:
            _copy_into(m, self.pieces[v], rot=B._rot_y(yaw), offset=(x, y, z))
        _copy_into(m, self.extras)
        return m


class Storage:
    """a storage-mode prop: a bin and the heap of loose goods in it (the heap scaled in height from `floor`)"""

    def __init__(self, name: str, floor: float, room: Tuple[float, float, float], holds_kg: float) -> None:
        self.name = name
        self.bin = PropMeshBuilder(name + "__bin")
        self.heap = PropMeshBuilder(name + "__heap")
        self.floor = floor
        self.room = room          # the bin's inside, level full (W, D, H m): what it holds is that volume of the good
        self.holds_kg = holds_kg

    def assemble(self) -> PropMeshBuilder:
        m = PropMeshBuilder(self.name)
        _copy_into(m, self.bin)
        _copy_into(m, self.heap)
        return m


def _natural(m: PropMeshBuilder, socks_fn) -> Tuple[Tuple[float, float, float], list, np.ndarray]:
    """normalise `m` at its own size (centred, min_y 0); returns (W, D, H), the snapped sockets and the shift applied"""
    lo, hi = _bounds(m)
    span = hi - lo
    shift = np.array([0.5 * (lo[0] + hi[0]), lo[1], 0.5 * (lo[2] + hi[2])], np.float32)
    wdh = (float(span[0]), float(span[2]), float(span[1]))
    sk = m.normalize_to_envelope(wdh, socks_fn(wdh))
    return wdh, sk, shift


def _shifted(mb: PropMeshBuilder, shift: np.ndarray, name: str) -> PropMeshBuilder:
    out = PropMeshBuilder(name)
    _copy_into(out, mb, offset=-shift)
    return out


# ---------------------------------------------------------------- the props
def build_props():
    """the props: (name, (W, D, H), builder, sockets) each; the stack and storage parts as (name, builder, sockets); the
    amount rules {prop: rule} for cargo_amounts.json"""
    props = []
    stacks: List[Tuple[Stack, object]] = []
    storages: List[Tuple[Storage, object]] = []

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
    # stack: the chocks are the base, a spar the piece (two below, one in the saddle), the iron bands only when full
    st = Stack("naval_spar_ship_timber_cradle", solid="spar")
    L, r = 0.612, 0.074
    for sx in (-0.21, 0.21):
        st.base.add_box("timber_stave", (0.07, 0.07, 0.44), center=(sx, 0.035, 0.0))
    st.pieces[0].add_cylinder("spar_wood", r * 0.96, r, L, n_seg=14, axis="x", center=(0.0, r, 0.0))
    for sx in (-1.0, 1.0):
        rr = r * (0.96 if sx < 0 else 1.0)
        st.pieces[0].add_cylinder("spar_endgrain", rr, rr, 0.006, n_seg=14, axis="x", center=(sx * L * 0.5, r, 0.0))
    st.slot(0.0, 0.07, -0.105, 0.0)
    st.slot(0.0, 0.07, 0.105, 0.0)
    st.slot(0.0, 0.07 + 0.128, 0.0, math.pi)
    for sx in (-0.21, 0.21):
        st.extras.add_torus("oiled_iron", 0.18, 0.009, n_maj=22, n_min=5, axis="x", scale_xz=(0.96, 1.07), offset=(sx, 0.177, 0.0))
    stacks.append((st, lambda w: _socks((0.0, 0.145, w[1] / 2), (0.0, w[2], 0.0), (0.21, 0.30, 0.10))))

    # coal_hopper_barge_basket: an iron-banded timber crib heaped with glossy coal (anthracite, not charcoal sticks)
    # storage: the crib is the bin, the coal the heap
    sto = Storage("coal_hopper_barge_basket", floor=0.02, room=(0.51, 0.39, 0.21), holds_kg=90.0)
    W, D, H = 0.56, 0.44, 0.24
    _crate(sto.bin, "oak_keg", W, D, H, slats=3, post=0.04)
    for y in (0.06, H - 0.03):
        sto.bin.add_box("oiled_iron", (W + 0.004, 0.016, 0.006), center=(0.0, y, D * 0.5 + 0.002))
        sto.bin.add_box("oiled_iron", (W + 0.004, 0.016, 0.006), center=(0.0, y, -D * 0.5 - 0.002))
    m = sto.heap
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
    storages.append((sto, lambda w: _socks((0.0, 0.12, w[1] / 2), (0.0, w[2], 0.0), (0.26, 0.20, 0.20))))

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
    # stack: two bearers the base; a plank the piece, four to a course, three courses on stickers; the ropes when full.
    # The stickers between courses go with the course's first plank (a sticker pair as part of variant 1)
    st = Stack("joinery_timber_plank_stack", n_variants=3, solid="plank")
    L = 0.62
    for sx in (-0.22, 0.22):
        st.base.add_box("timber_stave", (0.04, 0.025, 0.40), center=(sx, 0.0125, 0.0))
    st.pieces[0].add_box("plank_oak", (L, 0.055, 0.088), center=(0.0, 0.0275, 0.0))
    st.pieces[1].add_box("hardwood_dark", (L - 0.012, 0.055, 0.088), center=(0.0, 0.0275, 0.0))
    # variant 2: an oak plank carrying the course's stickers on its underside (laid first in each upper course)
    st.pieces[2].add_box("plank_oak", (L, 0.055, 0.088), center=(0.0, 0.0275, 0.0))
    for sx in (-0.22, 0.22):
        st.pieces[2].add_box("timber_stave", (0.04, 0.025, 0.40), center=(sx, -0.0125, 0.15))
    y = 0.025
    for course in range(3):
        for k in range(4):
            v = 2 if (course > 0 and k == 0) else (0 if (k + course) % 3 else 1)
            st.slot(0.0, y, -0.15 + 0.1 * k, 0.0, v)
        y += 0.08
    for sx in (-0.14, 0.14):
        st.extras.add_torus("hemp_rope", 0.2, 0.008, n_maj=20, n_min=4, axis="x", scale_xz=(0.66, 1.07), offset=(sx, 0.132, 0.0))
    stacks.append((st, lambda w: _socks((0.0, 0.14, w[1] / 2), (0.0, w[2], 0.0), (0.14, 0.22, 0.20))))

    # footfall_malting_peat_bale: a corded brick-stack of cut turves, fibrous and dark
    # stack: a turf the piece, cross-laid in courses of four on a hurdle of two laths
    st = Stack("footfall_malting_peat_bale", solid="peat")
    for sz in (-0.13, 0.13):
        st.base.add_box("timber_stave", (0.46, 0.02, 0.05), center=(0.0, 0.01, sz))
    st.pieces[0].add_box("peat_turf", (0.42, 0.075, 0.10), center=(0.0, 0.0375, 0.0))
    rng = np.random.default_rng(613)
    for course in range(4):
        for k in range(4):
            j = float(rng.uniform(-0.008, 0.008))
            b = -0.157 + 0.105 * k
            if course % 2 == 0:
                st.slot(j, 0.02 + 0.077 * course, b, 0.0)
            else:
                st.slot(b, 0.02 + 0.077 * course, j, math.pi * 0.5)
    for sx in (-0.12, 0.12):
        st.extras.add_torus("hemp_rope", 0.21, 0.007, n_maj=20, n_min=4, axis="x", scale_xz=(0.85, 1.05), offset=(sx, 0.17, 0.0))
    stacks.append((st, lambda w: _socks((0.0, 0.16, w[1] / 2), (0.0, w[2], 0.0), (0.12, 0.24, 0.19))))

    # copper_ingot_oxhide_stack: oxhide ingots (the four-handled pillow shape) crossed on a timber pallet
    st = Stack("copper_ingot_oxhide_stack", solid="copper")
    for sz in (-0.15, 0.0, 0.15):
        st.base.add_box("timber_stave", (0.54, 0.03, 0.06), center=(0.0, 0.015, sz))
    st.base.add_box("timber_stave", (0.54, 0.018, 0.40), center=(0.0, 0.039, 0.0))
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
    # stack: an oxhide ingot the piece, six laid one on another, each turned a little on the one below
    st.pieces[0].add_polygon_extrusion("copper_cast", hide, 0.0, 0.028, bevel=0.004, rot=B._rot_x(-math.pi * 0.5))
    for course in range(6):
        st.slot(0.004 * (course % 2), 0.048 + 0.030 * course, 0.0, 0.10 * (course % 2) - 0.05)
    stacks.append((st, lambda w: _socks((0.0, 0.10, w[1] / 2), (0.0, w[2], 0.0), (0.24, 0.05, 0.19))))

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
    # stack: a square cube of bricks (two long by four wide), each course turned a quarter on the one below, so the stack
    # locks; a brick the piece (red, and the odd yellow one), the straps when full
    st = Stack("jimjam_silt_brick_pallet", n_variants=2, solid="brick")
    for sz in (-0.17, 0.17):
        st.base.add_box("timber_stave", (0.48, 0.035, 0.06), center=(0.0, 0.0175, sz))
    st.base.add_box("timber_stave", (0.48, 0.015, 0.46), center=(0.0, 0.0425, 0.0))
    bl, bw, bh, gap = 0.22, 0.105, 0.062, 0.004
    st.pieces[0].add_box("brick_red", (bl, bh, bw), center=(0.0, bh * 0.5, 0.0))
    st.pieces[1].add_box("brick_yellow", (bl, bh, bw), center=(0.0, bh * 0.5, 0.0))
    y = 0.05
    pitch_l, pitch_w = bl + gap, bw + gap
    rng = np.random.default_rng(2207)
    for course in range(4):
        for i in range(2):
            for j in range(4):
                v = 1 if rng.uniform() < 0.22 else 0
                a = (i - 0.5) * pitch_l
                b = (j - 1.5) * pitch_w
                if course % 2 == 0:
                    st.slot(a, y, b, 0.0, v)
                else:
                    st.slot(b, y, a, math.pi * 0.5, v)
        y += bh + gap
    for sx in (-0.12, 0.12):
        st.extras.add_torus("rawhide_lash", 0.17, 0.006, n_maj=22, n_min=4, axis="x", scale_xz=(0.81, 1.34),
                            offset=(sx, 0.05 + 2.0 * (bh + gap), 0.0))
    stacks.append((st, lambda w: _socks((0.0, 0.18, w[1] / 2), (0.0, w[2], 0.0), (0.12, 0.10, w[1] / 2))))

    # stamped_tin_pig_bundle: bright cast tin pigs, wire-bound in a stack, a rawhide carry loop
    # stack: a tin pig the piece, four then three then four, on two battens; the wire binding and carry loop when full
    st = Stack("stamped_tin_pig_bundle", solid="tin")
    for sx in (-0.13, 0.13):
        st.base.add_box("timber_stave", (0.05, 0.03, 0.34), center=(sx, 0.015, 0.0))
    st.pieces[0].add_trapezoid_prism("tin_pig", (0.42, 0.072), (0.38, 0.052), 0.05, center=(0.0, 0.025, 0.0))
    for course in range(3):
        n = 4 - (course % 2)
        for k in range(n):
            st.slot(0.0, 0.03 + 0.052 * course, (-0.12 + 0.08 * k) + (0.04 if n == 3 else 0.0), 0.0)
    for x in (-0.13, 0.13):
        st.extras.add_torus("tin_pewter", 0.17, 0.004, n_maj=20, n_min=4, axis="x", scale_xz=(0.62, 1.05), offset=(x, 0.11, 0.0))
    st.extras.add_torus("rawhide_lash", 0.07, 0.008, n_maj=14, n_min=4, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, 0.186, 0.0))
    stacks.append((st, lambda w: _socks((0.0, 0.08, w[1] / 2), (0.0, w[2], 0.0), (0.13, 0.12, w[1] / 2))))

    # lacquer_sap_tapping_cask: coopered dark-timber raw sap cask with iron hoops, waxed bung & dark amber sap drip
    m = PropMeshBuilder("lacquer_sap_tapping_cask")
    _keg(m, "timber_stave", 0.175, 0.145, 0.42, n=18)
    for hy, hr in ((0.06, 0.160), (0.16, 0.175), (0.26, 0.175), (0.36, 0.160)):
        m.add_torus("oiled_iron", hr, 0.006, n_maj=18, n_min=4, offset=(0.0, hy, 0.0))
    m.add_cylinder("lacquer_sap_raw", 0.028, 0.024, 0.022, n_seg=12, center=(0.0, 0.419, 0.04))
    m.add_tube("lacquer_sap_raw", (0.0, 0.408, 0.148), (0.0, 0.305, 0.174), 0.008, 0.005, n_seg=6)
    sk = m.normalize_to_envelope((0.36, 0.36, 0.44), _socks((0.0, 0.22, 0.178), (0.0, 0.43, 0.0), (0.14, 0.22, 0.10)))
    props.append(("lacquer_sap_tapping_cask", (0.36, 0.36, 0.44), m, sk))

    # refined_lacquer_jar_crate: four glazed dark stoneware refined-lacquer jars, linen-tied & wax-sealed in a slatted crate
    m = PropMeshBuilder("refined_lacquer_jar_crate")
    W, D = 0.48, 0.40
    _crate(m, "timber_stave", W, D, 0.16, slats=2)
    m.add_box("straw_nest", (W - 0.06, 0.03, D - 0.06), center=(0.0, 0.035, 0.0))
    jar_l = [(0.0, 0.0), (0.052, 0.0), (0.072, 0.03), (0.088, 0.10), (0.086, 0.17), (0.066, 0.225), (0.038, 0.258),
             (0.029, 0.272), (0.029, 0.296), (0.035, 0.302), (0.035, 0.312), (0.0, 0.312)]
    for k, (jx, jz) in enumerate(((-0.105, -0.090), (0.105, -0.090), (-0.105, 0.090), (0.105, 0.090))):
        m.add_lathe("lacquer_obsidian", jar_l, n_seg=16, offset=(jx, 0.04, jz))
        m.add_ellipsoid("jar_tie_linen", (0.044, 0.020, 0.044), center=(jx, 0.04 + 0.314, jz), n_seg=10, n_rings=4,
                        wobble_seed=80 + k, wobble_amp=0.08)
        m.add_torus("hemp_rope", 0.032, 0.005, n_maj=12, n_min=4, offset=(jx, 0.04 + 0.286, jz))
        m.add_cylinder("lacquer_crimson", 0.020, 0.020, 0.008, n_seg=10, center=(jx, 0.04 + 0.330, jz))
    sk = m.normalize_to_envelope((0.48, 0.40, 0.36), _socks((0.0, 0.11, 0.202), (0.105, 0.355, 0.090), (0.0, 0.09, 0.20)))
    props.append(("refined_lacquer_jar_crate", (0.48, 0.40, 0.36), m, sk))

    # lacquerware_padded_chest: padded cedar trade chest holding nested crimson & obsidian gilt-rimmed bowls, boxes and trays
    m = PropMeshBuilder("lacquerware_padded_chest")
    W, D, H = 0.54, 0.42, 0.26
    _crate(m, "timber_stave", W, D, H, slats=3)
    m.add_box("damp_cloth", (W - 0.06, 0.16, D - 0.06), center=(0.0, 0.10, 0.0))
    bowl_p = [(0.0, 0.0), (0.055, 0.0), (0.088, 0.028), (0.096, 0.072), (0.088, 0.078), (0.080, 0.072), (0.050, 0.018), (0.0, 0.018)]
    for bx, bz, mat in ((-0.13, -0.07, "lacquer_crimson"), (-0.13, 0.08, "lacquer_obsidian")):
        for dy in (0.0, 0.045):
            m.add_lathe(mat, bowl_p, n_seg=16, offset=(bx, 0.18 + dy, bz))
            m.add_torus("lacquer_gilt", 0.092, 0.004, n_maj=16, n_min=4, offset=(bx, 0.256 + dy, bz))
    m.add_box("lacquer_obsidian", (0.18, 0.11, 0.14), center=(0.11, 0.235, -0.06))
    m.add_box("lacquer_gilt", (0.184, 0.012, 0.144), center=(0.11, 0.265, -0.06))
    m.add_cylinder("lacquer_crimson", 0.11, 0.11, 0.018, n_seg=16, center=(0.11, 0.194, 0.09))
    m.add_torus("lacquer_gilt", 0.108, 0.005, n_maj=16, n_min=4, offset=(0.11, 0.203, 0.09))
    sk = m.normalize_to_envelope((0.54, 0.42, 0.34), _socks((0.0, 0.14, 0.212), (0.11, 0.295, -0.06), (0.24, 0.14, 0.212)))
    props.append(("lacquerware_padded_chest", (0.54, 0.42, 0.34), m, sk))

    # T2-T4
    holds = dict(PARCEL_HOLDS)
    for mod in batches().values():
        mod.build(props, stacks, storages)
        holds.update(mod.HOLDS)
        SOLID_KG_M3.update(mod.SOLIDS)

    # the stacks and stores: the full prop at its natural size, and its parts in the full prop's frame
    parts: List[Tuple[str, PropMeshBuilder, list]] = []
    rules: Dict[str, dict] = {}
    for st, socks_fn in stacks:
        full = st.assemble()
        wdh, sk, shift = _natural(full, socks_fn)
        props.append((st.name, wdh, full, sk))
        # a piece is the good itself: its mass is its volume of the solid (the stickers a plank carries are not timber sold)
        rule: dict = {"mode": "stack", "pieces": [p.name for p in st.pieces], "slots": [],
                      "piece_kg": [round(_volume(_only_tile(p, st)) * SOLID_KG_M3[st.solid], 3) for p in st.pieces]}
        if st.base._pos:
            base = _shifted(st.base, shift, st.name + "__base")
            parts.append((base.name, base, _edge_sockets(base)))
            rule["base"] = base.name
        for pc in st.pieces:
            parts.append((pc.name, pc, []))
        for (x, y, z, yaw, v) in st.slots:
            rule["slots"].append([round(x - float(shift[0]), 5), round(y - float(shift[1]), 5), round(z - float(shift[2]), 5),
                                  round(yaw, 5), v])
        rules[st.name] = rule
    for sto, socks_fn in storages:
        full = sto.assemble()
        wdh, sk, shift = _natural(full, socks_fn)
        props.append((sto.name, wdh, full, sk))
        bin_ = _shifted(sto.bin, shift, sto.name + "__bin")
        heap = _shifted(sto.heap, shift, sto.name + "__heap")
        lo, hi = _bounds(bin_)
        # the bin's sockets: the emblem on its front, the seal on a corner post's head (not over the heap), the tie aside
        bsk = B._std_sockets(front_xyz=(0.0, 0.5 * float(hi[1]), float(hi[2])), top_xyz=(0.88 * float(hi[0]), float(hi[1]), 0.88 * float(hi[2])),
                             tie_xyz=(0.7 * float(hi[0]), 0.5 * float(hi[1]), float(hi[2])), include_short_aliases=True)
        for s in bsk:
            s.snap_to_mesh = False
        parts += [(bin_.name, bin_, bsk), (heap.name, heap, [])]
        rules[sto.name] = {"mode": "storage", "bin": bin_.name, "heap": heap.name, "floor": round(sto.floor - float(shift[1]), 5),
                           "holds_m3": round(sto.room[0] * sto.room[1] * sto.room[2], 5), "holds_kg": sto.holds_kg}
    for pname, (m3, kg) in holds.items():
        rules[pname] = {"mode": "parcels", "holds_m3": m3, "holds_kg": kg}
    # each rule names the good its prop carries (a prop drawn by its own id takes that good's density)
    carried = {p: g for g, p in reversed(list(all_goods().items()))}
    carried.update(all_twins())
    for pname, rule in rules.items():
        if pname in carried:
            rule["good"] = carried[pname]
    return props, parts, rules


def main() -> None:
    global ONLY
    ONLY = sys.argv[sys.argv.index("--only") + 1].upper() if "--only" in sys.argv else ""
    goods = all_goods()
    if "--list" in sys.argv:
        for g, p in goods.items():
            print(f"{g:<18} -> {p}.glb")
        return
    only = ONLY
    B.OUT_TRADE_DIR.mkdir(parents=True, exist_ok=True)
    tile_lib = B.synthesize_tile_library()
    register_wave_tiles(tile_lib)
    specs, parts, rules = build_props()
    names = [s[0] for s in specs]
    want = set(goods.values()) | set(all_twins()) | set(all_plain())
    assert sorted(names) == sorted(want), f"the props and GOODS (and TWINS) differ: {sorted(set(names) ^ want)}"
    long_ok: Dict[str, Tuple[float, float]] = {}
    for mod in batches().values():
        long_ok.update(getattr(mod, "LONG", {}))
    if only:
        keep = set(batches()[only].GOODS.values()) | set(getattr(batches()[only], "TWINS", {})) | set(getattr(batches()[only], "PROPS", []))
        specs = [s for s in specs if s[0] in keep]
        parts = [p for p in parts if p[0].split("__")[0] in keep]
        rules = {k: v for k, v in rules.items() if k in keep}
    # tiles that hold light (a batch's EMISSIVE: tile -> emissive multiplier on its own albedo; the export doubles it)
    emissive: Dict[str, Tuple[float, float, float]] = {}
    for mod in batches().values():
        emissive.update(getattr(mod, "EMISSIVE", {}))
    fails = []
    for idx, (pname, wdh, mb, sockets) in enumerate(specs, 1):
        tris, nbytes, bmin, bmax = B.export_ringsea_throne_cargo_glb_1k(B.OUT_TRADE_DIR / f"{pname}.glb", pname, mb, sockets, tile_lib, emissive)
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
        if pname in long_ok:
            # a good that is long or tall in life (muskets, tusks, hull ribs): its own limits, said in its batch's LONG
            lw, lh = long_ok[pname]
            if max(wdh[0], wdh[1]) > lw + 1e-3 or wdh[2] > lh + 1e-3:
                fails.append(f"{pname}: {wdh} past its LONG limits ({lw}, {lh})")
        elif not (0.32 - 1e-3 <= max(wdh[0], wdh[1]) <= 0.62 + 1e-3 and 0.22 - 1e-3 <= wdh[2] <= 0.52 + 1e-3):
            fails.append(f"{pname}: {wdh} outside the cart-bed grid (0.32-0.62 x 0.22-0.52 m)")
        if pname == "corned_gunpowder_hazard_keg":
            # a powder keg is hooped in copper: nothing ferrous may touch it (sparks)
            bad = [t for t in mb._pos if any(s in t for s in ("iron", "steel"))]
            if bad:
                fails.append(f"{pname}: ferrous tiles {bad}")
    # the stack and storage parts, in their full prop's frame (pieces in their own: slot origin, bottom at y 0)
    for pname, mb, sockets in parts:
        tris, nbytes, bmin, bmax = B.export_ringsea_throne_cargo_glb_1k(B.OUT_TRADE_DIR / f"{pname}.glb", pname, mb, sockets, tile_lib, emissive)
        print(f"        {pname + '.glb':<42} {tris:>5} tris  {nbytes / 1024.0:6.1f} KB")
        if tris < 8:
            fails.append(f"{pname}: {tris} tris")
        if pname.endswith(("__base", "__bin")) and bmin[1] < -5e-4:
            fails.append(f"{pname}: below the ground ({bmin[1]:.4f})")
    for pname, rule in rules.items():
        wdh = next(s[1] for s in specs if s[0] == pname)
        for sl in rule.get("slots", []):
            if abs(sl[0]) > wdh[0] / 2 + 1e-3 or abs(sl[2]) > wdh[1] / 2 + 1e-3 or not (-1e-3 <= sl[1] <= wdh[2]):
                fails.append(f"{pname}: slot {sl} outside the prop")
    if fails:
        raise SystemExit("build_trade_goods_wave: FAILED\n  " + "\n  ".join(fails))
    # the amount rules, merged into the shared file (other builders and older props add theirs; a prop not listed is drawn
    # as parcels and must have a container spec saying what it holds): read fresh, upserted by prop, written at once.
    # With --only, that batch's rules alone
    jp = B.OUT_TRADE_DIR / AMOUNTS_JSON
    doc = json.loads(jp.read_text(encoding="utf-8")) if jp.exists() else {}
    doc.setdefault("about", "What each cargo prop holds and how it shows an amount: godot/krator/CARGO.md")
    doc.setdefault("props", {}).update(rules)
    doc["props"] = dict(sorted(doc["props"].items()))
    with open(jp, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(doc, fh, indent=1)
        fh.write("\n")
    print(f"build_trade_goods_wave{' --only ' + only if only else ''}: {len(specs)} props and {len(parts)} parts written to "
          f"{B.OUT_TRADE_DIR}; {len(rules)} amount rules upserted in {AMOUNTS_JSON}")


if __name__ == "__main__":
    main()
