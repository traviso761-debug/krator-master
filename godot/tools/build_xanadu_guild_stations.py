#!/usr/bin/env python3
"""
godot/tools/build_xanadu_guild_stations.py
Deterministic 1K-PBR builder for the guild and Order stations of `settlements/xanadu/GUILDS-FITS-PROPS-SCOPE.md`
(2026-12-07), written on the pattern of `build_xanadu_frontier_assets.py`. Output: `godot/data/stations/xanadu_guilds/<sid>.glb`.

  Section 4 (guilds and crafts):
     1. xg_goldsmith_bench_rig           goldsmith's bench: pump drill over the bench pin (Pivot_SpindleDrill), charcoal hearth
                                         and leather bellows worked by a beam on a forked post (Pivot_BalanceBeam).
     2. xg_spice_quern_rig               spicer's rotary quern on a sandstone drum (Pivot_WheelShaft) and a muslin sieve sliding
                                         on its table rails (Pivot_Recoil), sacks of saffron, turmeric, chili and cumin.
     3. xg_drawloom_rig                  silk drawloom: overslung batten swinging on the top rails (Pivot_BeamTilt), the draw
                                         cords of the figure harness hanging from the side arm (Pivot_PullRope).
     4. xg_dye_vat_rig                   indigo vat with a slewing skein boom (Pivot_Jib) and a madder cauldron with a dipping
                                         basket on the gallows (Pivot_BucketRope).
     5. xg_prayer_wheel_lathe_rig        Qiblai wheel works: treadle (Pivot_Treadle) and flywheel (Pivot_Flywheel) under a bed lathe
                                         turning a copper mantra drum on its mandrel (Pivot_DrumMandrel).
     6. xg_cacao_press_rig               Phēr's two-post screw press: capstan bar and screw (Pivot_PullBar) over a decoupled sibling
                                         platen (Pivot_PlatenBlock) on bags of cacao paste.
     7. xg_strongwall_assay_furnace_rig  Strongwall's muffle furnace: hinged muffle door (Pivot_FireboxDoor) and the counterpoised
                                         cupel-tong beam on its post (Pivot_BalanceBeam).
  Section 8 (the Prismatic Orders):
     8. viridian_tea_brick_screw_press   spun capstan wheel and screw (Pivot_PressScrew, spin_y) over a decoupled platen
                                         (Pivot_PlatenBlock), brick moulds, a steamer and leaf-wrapped bricks.
     9. tempest_archery_butts_and_target_wheel   turf-capped earth butts, a straw target wheel turning on its post
                                         (Pivot_TargetWheel, spin_z) and a wicker ball swinging from a gallows (Pivot_BasketSway).
    10. lily_opium_cake_press            White Lily latex-house table press: lever and screw (Pivot_PressLever, press_bar_y) over
                                         a decoupled plunger platen (Pivot_PlatenBlock) and a brass cake mould.

Invariants: every primitive textured from core/materials/library (assert_glb_100pct_pbr), min_y == 0, every station
passes audit_station_16_phases_connected, no lettering of any kind on the pieces.
Usage: python3 godot/tools/build_xanadu_guild_stations.py [sid ...]
"""
from __future__ import annotations

import math
import os
import sys
from pathlib import Path
from typing import Dict, List, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np

TOOLS_DIR = Path(__file__).resolve().parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from _trailside_pbr import (
    TAU,
    MultiMatMeshBuilder,
    PBRMatSpec,
    REPO_ROOT,
    SceneNodeSpec,
    assert_glb_100pct_pbr,
    build_convex_box_collider,
    export_pbr_setpieces_glb,
    rot_x,
    rot_y,
    rot_z,
)
from _station_joint_audit import audit_station_16_phases_connected

STATION_OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "xanadu_guilds"
SCRIPT = "build_xanadu_guild_stations.py"


def build_materials() -> Dict[str, PBRMatSpec]:
    M = PBRMatSpec
    return {
        "oak": M("oak", "wood.medieval_wood", tint=(0.58, 0.44, 0.30), keep=0.58, rough_bias=0.06, tile_m=0.75, out_res=1024),
        "timber": M("timber", "wood.timber", tint=(0.70, 0.56, 0.38), keep=0.58, rough_bias=0.08, tile_m=0.85, out_res=1024),
        "carved": M("carved", "wood.carved", tint=(0.62, 0.42, 0.26), keep=0.55, rough_bias=0.02, tile_m=0.55, out_res=1024),
        "cedar": M("cedar", "wood.timber", tint=(0.72, 0.46, 0.30), keep=0.58, rough_bias=0.04, tile_m=0.55, out_res=1024),
        "tarred": M("tarred", "wood.tarred", tint=(0.28, 0.22, 0.18), keep=0.56, rough_bias=0.04, tile_m=0.80, out_res=1024),
        "lacquer": M("lacquer", "wood.lacquer.crimson", tint=(0.62, 0.16, 0.12), keep=0.55, rough_bias=-0.10, tile_m=0.60, out_res=1024),
        # the library has no violet lacquer: wood.lacquer is red (#8a2f2a), and keeping half of it turned the Violet Storm's
        # violet into magenta, so only its grain is kept and the colour is the tint's
        "lacquer_violet": M("lacquer_violet", "wood.lacquer", tint=(0.26, 0.11, 0.40), keep=0.04, rough_bias=-0.10, tile_m=0.60, out_res=1024),
        "bamboo": M("bamboo", "wood.bamboo001c", tint=(0.80, 0.70, 0.46), keep=0.58, rough_bias=0.02, tile_m=0.60, out_res=1024),
        "iron": M("iron", "metal.iron", tint=(0.30, 0.31, 0.33), keep=0.55, rough_bias=0.02, metallic=0.88, tile_m=0.55, out_res=1024),
        "steel": M("steel", "metal.steel.hammered", tint=(0.62, 0.65, 0.68), keep=0.52, rough_bias=-0.06, metallic=0.92, tile_m=0.45, out_res=1024),
        "bronze": M("bronze", "metal.bronze.cast", tint=(0.72, 0.52, 0.26), keep=0.55, rough_bias=-0.06, metallic=0.92, tile_m=0.55, out_res=1024),
        "brass": M("brass", "metal.brass.burnished", tint=(0.86, 0.68, 0.30), keep=0.50, rough_bias=-0.12, metallic=0.95, tile_m=0.45, out_res=1024),
        "copper": M("copper", "metal.copper.mantra", tint=(0.80, 0.45, 0.25), keep=0.54, rough_bias=-0.08, metallic=0.93, tile_m=0.50, out_res=1024),
        "gold": M("gold", "metal.gold", tint=(0.95, 0.76, 0.34), keep=0.50, rough_bias=-0.14, metallic=0.97, tile_m=0.25, out_res=1024),
        "gilt": M("gilt", "metal.gilt.leaf", tint=(0.96, 0.80, 0.40), keep=0.55, rough_bias=-0.10, metallic=0.95, tile_m=0.35, out_res=1024),
        "silver": M("silver", "metal.paktong.brushed", tint=(0.86, 0.87, 0.88), keep=0.50, rough_bias=-0.12, metallic=0.95, tile_m=0.25, out_res=1024),
        "basalt": M("basalt", "rock.basalt.polygonal", tint=(0.36, 0.36, 0.37), keep=0.62, rough_bias=0.08, tile_m=1.10, out_res=1024),
        "basalt_flag": M("basalt_flag", "stone.flag.basalt", tint=(0.42, 0.41, 0.40), keep=0.60, rough_bias=0.06, tile_m=1.00, out_res=1024),
        "slate": M("slate", "stone.fortress.block", tint=(0.44, 0.45, 0.47), keep=0.60, rough_bias=0.08, tile_m=0.90, out_res=1024),
        "brick": M("brick", "brick.buff", tint=(0.78, 0.60, 0.44), keep=0.60, rough_bias=0.08, tile_m=1.00, out_res=1024),
        "ashlar": M("ashlar", "stone.sandstone.ashlar", tint=(0.82, 0.72, 0.56), keep=0.60, rough_bias=0.06, tile_m=1.20, out_res=1024),
        "alabaster": M("alabaster", "stone.alabaster", tint=(0.94, 0.91, 0.84), keep=0.56, rough_bias=-0.02, tile_m=1.10, out_res=1024),
        # moonglass is a milky glass that holds light: unlit and opaque, a pane in shade (the assay balance case's) read dark
        # grey, so it glows faintly in its own colour (the albedo is the emissive map)
        "moonglass": M("moonglass", "glass.moonglass", tint=(0.84, 0.90, 0.98), keep=0.60, rough_bias=-0.12, metallic=0.0, tile_m=0.60,
                       emissive_factor=[0.26, 0.27, 0.29], out_res=1024),
        "soapstone": M("soapstone", "stone.soapstone", tint=(0.56, 0.60, 0.56), keep=0.60, rough_bias=0.00, tile_m=0.60, out_res=1024),
        "grind": M("grind", "rock.sandstone", tint=(0.66, 0.62, 0.55), keep=0.58, rough_bias=0.10, tile_m=0.45, out_res=1024),
        "terracotta": M("terracotta", "ceramic.terracotta", tint=(0.78, 0.48, 0.32), keep=0.58, rough_bias=0.04, tile_m=0.50, out_res=1024),
        "earth": M("earth", "earth.rammed", tint=(0.62, 0.50, 0.38), keep=0.62, rough_bias=0.10, tile_m=1.40, out_res=1024),
        "turf": M("turf", "roof.turf", tint=(0.56, 0.62, 0.40), keep=0.60, rough_bias=0.08, tile_m=1.20, out_res=1024),
        "clay": M("clay", "earth.clay.raw", tint=(0.70, 0.58, 0.46), keep=0.60, rough_bias=0.08, tile_m=0.80, out_res=1024),
        "silk": M("silk", "cloth.silk", tint=(0.90, 0.86, 0.74), keep=0.50, rough_bias=0.02, tile_m=0.80, out_res=1024),
        "silk_saffron": M("silk_saffron", "cloth.silk", tint=(0.92, 0.58, 0.14), keep=0.50, rough_bias=0.02, tile_m=0.80, out_res=1024),
        "silk_indigo": M("silk_indigo", "cloth.silk.slub", tint=(0.14, 0.20, 0.52), keep=0.50, rough_bias=0.02, tile_m=0.60, out_res=1024),
        "silk_madder": M("silk_madder", "cloth.silk.slub", tint=(0.70, 0.14, 0.12), keep=0.50, rough_bias=0.02, tile_m=0.60, out_res=1024),
        "silk_violet": M("silk_violet", "cloth.silk", tint=(0.42, 0.20, 0.62), keep=0.50, rough_bias=0.02, tile_m=0.80, out_res=1024),
        "silk_white": M("silk_white", "cloth.silk", tint=(0.94, 0.93, 0.90), keep=0.50, rough_bias=0.02, tile_m=0.80, out_res=1024),
        "silk_poppy": M("silk_poppy", "cloth.silk", tint=(0.82, 0.18, 0.16), keep=0.50, rough_bias=0.02, tile_m=0.40, out_res=1024),
        "brocade": M("brocade", "cloth.brocade.damask", tint=(0.66, 0.20, 0.18), keep=0.55, rough_bias=-0.02, tile_m=0.40, out_res=1024),
        "muslin": M("muslin", "cloth.cotton.coarse", tint=(0.90, 0.86, 0.76), keep=0.55, rough_bias=0.06, tile_m=0.40, out_res=1024),
        "felt": M("felt", "cloth.felt", tint=(0.60, 0.20, 0.16), keep=0.58, rough_bias=0.08, tile_m=0.80, out_res=1024),
        "burlap": M("burlap", "cloth.weave.burlap", tint=(0.70, 0.58, 0.40), keep=0.58, rough_bias=0.10, tile_m=0.50, out_res=1024),
        "canvas": M("canvas", "cloth.canvas.sail", tint=(0.82, 0.76, 0.64), keep=0.55, rough_bias=0.10, tile_m=0.60, out_res=1024),
        "straw": M("straw", "straw.plaited", tint=(0.86, 0.72, 0.44), keep=0.58, rough_bias=0.08, tile_m=0.50, out_res=1024),
        "leafwrap": M("leafwrap", "straw.plaited", tint=(0.50, 0.56, 0.30), keep=0.55, rough_bias=0.06, tile_m=0.30, out_res=1024),
        "tea": M("tea", "foliage.tea.clipped", tint=(0.42, 0.46, 0.26), keep=0.58, rough_bias=0.04, tile_m=0.40, out_res=1024),
        "reed": M("reed", "reed.bundle", tint=(0.78, 0.66, 0.44), keep=0.58, rough_bias=0.08, tile_m=0.50, out_res=1024),
        "rope": M("rope", "bark.cord.braided", tint=(0.72, 0.61, 0.40), keep=0.58, rough_bias=0.12, tile_m=0.30, out_res=1024),
        "wicker": M("wicker", "reed.mat.woven", tint=(0.70, 0.56, 0.34), keep=0.60, rough_bias=0.10, tile_m=0.50, out_res=1024),
        "leather": M("leather", "leather.cuir_bouilli", tint=(0.46, 0.31, 0.20), keep=0.55, rough_bias=-0.04, tile_m=0.40, out_res=1024),
        "horn": M("horn", "bone.horn", tint=(0.52, 0.40, 0.28), keep=0.55, rough_bias=-0.10, tile_m=0.30, out_res=1024),
        "indigo_liquor": M("indigo_liquor", "ground.dyeworks", tint=(0.10, 0.12, 0.30), keep=0.30, rough_bias=-0.40, tile_m=0.60, out_res=1024),
        "madder_liquor": M("madder_liquor", "ground.dyeworks", tint=(0.42, 0.07, 0.06), keep=0.30, rough_bias=-0.40, tile_m=0.60, out_res=1024),
        "spice_saffron": M("spice_saffron", "earth.clay.raw", tint=(0.92, 0.42, 0.08), keep=0.45, rough_bias=0.10, tile_m=0.25, out_res=1024),
        "spice_turmeric": M("spice_turmeric", "earth.clay.raw", tint=(0.92, 0.70, 0.12), keep=0.45, rough_bias=0.10, tile_m=0.25, out_res=1024),
        "spice_chili": M("spice_chili", "earth.clay.raw", tint=(0.66, 0.10, 0.06), keep=0.45, rough_bias=0.10, tile_m=0.25, out_res=1024),
        "spice_cumin": M("spice_cumin", "ground.brown_mud_02", tint=(0.52, 0.38, 0.22), keep=0.50, rough_bias=0.10, tile_m=0.25, out_res=1024),
        "cacao": M("cacao", "ground.brown_mud_02", tint=(0.30, 0.17, 0.10), keep=0.50, rough_bias=-0.06, tile_m=0.30, out_res=1024),
        "cacao_pod": M("cacao_pod", "ground.brown_mud_02", tint=(0.72, 0.40, 0.16), keep=0.45, rough_bias=-0.10, tile_m=0.30, out_res=1024),
        "latex": M("latex", "ground.brown_mud_02", tint=(0.22, 0.13, 0.08), keep=0.45, rough_bias=-0.20, tile_m=0.20, out_res=1024),
        "ember": M("ember", "ground.mushroom.glow", tint=(0.96, 0.48, 0.14), keep=0.35, rough_bias=-0.10,
                   emissive_factor=[1.75, 0.62, 0.16], tile_m=0.40, out_res=1024),
        "damascus": M("damascus", "metal.damascus.forged", tint=(0.82, 0.85, 0.90), keep=0.74, rough_bias=-0.04, metallic=0.96, tile_m=0.32, out_res=1024),
        "clock_bronze": M("clock_bronze", "metal.bronze.clockwork", tint=(0.88, 0.70, 0.36), keep=0.74, rough_bias=-0.06, metallic=0.94, tile_m=0.35, out_res=1024),
        "coopered_oak": M("coopered_oak", "wood.oak.coopered", tint=(0.68, 0.52, 0.36), keep=0.72, rough_bias=0.02, tile_m=0.48, out_res=1024),
        "wear_decal": M("wear_decal", "decal.workshop.wear", tint=(1.0, 1.0, 1.0), keep=0.96, wrap_repeat=False, alpha_blend=True, base_alpha=0.92, tile_m=1.20, out_res=512),
    }


def _colliders(sid: str, boxes: List[Tuple[Tuple[float, float, float], Tuple[float, float]]]) -> List[SceneNodeSpec]:
    """Volumetric box colliders: [((sx, sy, sz), (cx, cz))]."""
    out = []
    for i, (size, (cx, cz)) in enumerate(boxes):
        nm = f"{sid}-convcolonly" if i == 0 else f"{sid}_{i}-convcolonly"
        out.append(SceneNodeSpec(name=nm, collider=build_convex_box_collider(size, 0.0, cx, cz)))
    return out


def _ops(op_pos: Tuple[float, float, float]) -> List[SceneNodeSpec]:
    return [
        SceneNodeSpec(name="Op_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Operator_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Player", translation=(op_pos[0], op_pos[1], op_pos[2] + 0.35)),
    ]


def _table(mb: MultiMatMeshBuilder, mat: str, cx: float, cz: float, w: float, d: float, top_y: float,
           floor_y: float, leg: float = 0.07, top_t: float = 0.05) -> None:
    """A four-legged table: top surface at top_y, legs standing on floor_y."""
    mb.add_box(mat, (w, top_t, d), (cx, top_y - top_t * 0.5, cz))
    lh = top_y - top_t - floor_y
    for sx in (-1, 1):
        for sz in (-1, 1):
            mb.add_box(mat, (leg, lh, leg), (cx + sx * (w * 0.5 - leg), floor_y + lh * 0.5, cz + sz * (d * 0.5 - leg)))
    mb.add_box(mat, (w - 2 * leg, 0.05, 0.04), (cx, floor_y + 0.16, cz + d * 0.5 - leg))
    mb.add_box(mat, (w - 2 * leg, 0.05, 0.04), (cx, floor_y + 0.16, cz - d * 0.5 + leg))


def _sack(mb: MultiMatMeshBuilder, fill: str, x: float, z: float, y0: float, r: float = 0.20, h: float = 0.46) -> None:
    """A rolled-neck burlap sack standing open, its spice heaped in the mouth."""
    mb.add_lathe("burlap", [(0.0, y0), (r * 0.86, y0), (r, y0 + h * 0.18), (r * 1.02, y0 + h * 0.62), (r * 0.94, y0 + h * 0.90),
                            (r * 1.02, y0 + h * 0.96), (r * 0.90, y0 + h)], n_seg=16, offset=(x, 0.0, z))
    mb.add_lathe(fill, [(0.0, y0 + h * 1.08), (r * 0.55, y0 + h * 1.02), (r * 0.88, y0 + h * 0.93)], n_seg=16, offset=(x, 0.0, z))


def _basket(mb: MultiMatMeshBuilder, x: float, z: float, y0: float, r: float, h: float, fill: str = "") -> None:
    mb.add_lathe("wicker", [(0.0, y0), (r * 0.80, y0), (r, y0 + h * 0.5), (r * 1.04, y0 + h)], n_seg=16, offset=(x, 0.0, z))
    mb.add_torus("wicker", r * 1.04, 0.012, n_maj=18, n_min=5, axis="y", offset=(x, y0 + h, z))
    if fill:
        mb.add_lathe(fill, [(0.0, y0 + h * 1.02), (r * 0.98, y0 + h * 0.88)], n_seg=16, offset=(x, 0.0, z))


# ==============================================================================
# SECTION 4: GUILD AND CRAFT STATIONS
# ==============================================================================

def build_goldsmith_bench(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xg_goldsmith_bench_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("felt", (3.20, 0.03, 1.60), (-0.30, 0.015, 0.0))                      # the shop's felt floor cloth
    fy = 0.03
    # cedar bench, top 0.805, with the bench pin jutting at the front (+z)
    _table(st, "cedar", 0.15, 0.0, 1.30, 0.60, 0.805, fy)
    st.add_box("cedar", (0.18, 0.025, 0.24), (0.35, 0.8175, 0.40))                  # bench pin, top 0.83
    st.add_cylinder("gold", 0.032, 0.032, 0.005, n_seg=18, center=(0.35, 0.8325, 0.40))   # blank being pierced, top 0.835
    st.add_box("leather", (0.62, 0.012, 0.36), (0.35, 0.50, 0.40))                  # sheepskin catching the filings
    for sx in (0.06, 0.64):
        st.add_tube_between("leather", (sx, 0.50, 0.24), (sx, 0.78, 0.24), 0.006, 0.006, n_seg=5)
    # tools and stock on the bench
    st.add_cylinder("steel", 0.05, 0.06, 0.10, n_seg=14, center=(-0.25, 0.855, -0.05))     # anvil stake
    st.add_box("steel", (0.16, 0.035, 0.06), (-0.25, 0.92, -0.05))
    for k in range(3):                                                                # gold and silver ingots
        st.add_box("gold" if k < 2 else "silver", (0.09, 0.022, 0.035), (-0.40 + 0.10 * k, 0.816, 0.16))
    st.add_torus("silver", 0.05, 0.006, n_maj=16, n_min=5, axis="y", offset=(0.02, 0.812, 0.18))   # wire coil
    st.add_box("leather", (0.14, 0.025, 0.10), (-0.05, 0.8175, -0.18))              # gold-leaf book
    st.add_box("gold", (0.12, 0.002, 0.08), (-0.05, 0.831, -0.18))
    # tool rack along the back edge
    st.add_box("cedar", (1.10, 0.20, 0.03), (0.15, 0.905, -0.28))
    for k in range(9):
        x = -0.32 + 0.11 * k
        st.add_tube_between("steel" if k % 2 else "brass", (x, 0.83, -0.255), (x, 1.02, -0.255), 0.006, 0.005, n_seg=6)
    st.add_cylinder("oak", 0.17, 0.15, 0.42, n_seg=14, center=(0.35, fy + 0.21, 0.85))     # stool
    # charcoal hearth and leather bellows on the left
    hx, hz = -1.00, -0.25
    st.add_box("brick", (0.50, 0.50, 0.50), (hx, fy + 0.25, hz))                     # top 0.53
    st.add_box("ember", (0.30, 0.03, 0.30), (hx, 0.545, hz))
    st.add_lathe("terracotta", [(0.0, 0.56), (0.05, 0.56), (0.075, 0.62), (0.07, 0.68), (0.0, 0.68)], n_seg=14,
                 offset=(hx + 0.04, 0.0, hz))                                         # crucible
    st.add_box("iron", (0.34, 0.02, 0.02), (hx, 0.57, hz + 0.18))
    bx = -1.53
    st.add_box("oak", (0.46, 0.03, 0.28), (bx, fy + 0.015, hz))                      # bellows bottom board
    st.add_box("leather", (0.42, 0.22, 0.24), (bx, fy + 0.14, hz))                   # the leather body
    st.add_box("oak", (0.46, 0.03, 0.28), (bx, fy + 0.265, hz))                      # top board, top 0.31
    st.add_torus("iron", 0.03, 0.007, n_maj=10, n_min=4, axis="z", arc0=0.0, arc1=math.pi, offset=(bx - 0.03, 0.31, hz))
    st.add_tube_between("brass", (bx + 0.22, fy + 0.12, hz), (hx - 0.22, fy + 0.12, hz), 0.025, 0.015, n_seg=10)   # tuyere
    # forked fulcrum post for the bellows beam
    px = -1.80
    st.add_box("oak", (0.09, 0.88, 0.09), (px, fy + 0.44, hz))                       # top 0.91
    for sz in (-1, 1):
        st.add_box("iron", (0.11, 0.15, 0.018), (px, 0.955, hz + sz * 0.042))         # cheeks round the trunnion
    st.add_box("oak", (0.24, 0.04, 0.24), (px, fy + 0.02, hz))

    drill = MultiMatMeshBuilder("Mesh_PumpDrill", mats)
    drill.add_cylinder("steel", 0.003, 0.002, 0.08, n_seg=6, center=(0.0, 0.04, 0.0))
    drill.add_cylinder("brass", 0.012, 0.012, 0.02, n_seg=10, center=(0.0, 0.09, 0.0))
    drill.add_cylinder("oak", 0.010, 0.010, 0.42, n_seg=8, center=(0.0, 0.31, 0.0))
    drill.add_cylinder("bronze", 0.075, 0.075, 0.025, n_seg=20, center=(0.0, 0.16, 0.0))   # flywheel disc
    drill.add_box("oak", (0.36, 0.022, 0.03), (0.0, 0.36, 0.0))                       # crossbar
    for s in (-1, 1):
        drill.add_tube_between("rope", (s * 0.17, 0.37, 0.0), (0.0, 0.51, 0.0), 0.0025, 0.0025, n_seg=4)
    drill.add_sphere("oak", 0.016, center=(0.0, 0.525, 0.0), n_seg=8, n_rings=5)

    beam = MultiMatMeshBuilder("Mesh_BellowsBeam", mats)
    beam.add_cylinder("iron", 0.015, 0.015, 0.12, n_seg=8, axis="z", center=(0.0, 0.0, 0.0))
    beam.add_box("oak", (0.95, 0.045, 0.04), (0.225, 0.0, 0.0))                      # x -0.25 .. 0.70
    beam.add_tube_between("iron", (0.27, -0.02, 0.0), (0.27, -0.50, 0.0), 0.008, 0.008, n_seg=5)   # drop rod to the bellows
    beam.add_torus("iron", 0.025, 0.006, n_maj=10, n_min=4, axis="z", offset=(0.27, -0.525, 0.0))
    beam.add_box("leather", (0.10, 0.05, 0.05), (-0.21, 0.0, 0.0))                   # hand grip

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_SpindleDrill", translation=(0.35, 0.845, 0.40), visual=drill),
        SceneNodeSpec(name="Pivot_BalanceBeam", translation=(px, 0.955, hz), visual=beam),
        SceneNodeSpec(name="Socket_EmberGlow", translation=(hx, 0.70, hz)),
    ] + _colliders(sid, [((1.40, 0.85, 0.70), (0.15, 0.05)), ((1.20, 0.60, 0.50), (-1.30, hz))]) + _ops((0.35, 0.0, 0.95)))
    return sid, root


def build_spice_quern(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xg_spice_quern_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("cedar", (2.40, 0.12, 1.60), (0.0, 0.06, 0.0))                         # the stall's dais
    fy = 0.12
    qx = -0.45
    st.add_cylinder("ashlar", 0.36, 0.34, 0.45, n_seg=24, center=(qx, fy + 0.225, 0.0))      # drum, top 0.57
    st.add_cylinder("grind", 0.26, 0.26, 0.10, n_seg=24, center=(qx, 0.62, 0.0))        # bed stone, top 0.67
    st.add_cylinder("iron", 0.012, 0.012, 0.14, n_seg=8, center=(qx, 0.73, 0.0))        # rynd spindle
    st.add_box("ashlar", (0.12, 0.05, 0.14), (qx, 0.595, 0.32))                         # spout lip
    st.add_box("spice_saffron", (0.09, 0.01, 0.10), (qx, 0.625, 0.32))
    _basket(st, qx, 0.52, fy, 0.13, 0.12, "spice_saffron")                              # catch basket under the spout
    # sieve table with its rails
    tx = 0.55
    _table(st, "cedar", tx, 0.0, 0.80, 0.60, 0.62, fy)
    for sx in (-1, 1):
        st.add_box("oak", (0.03, 0.03, 0.60), (tx + sx * 0.20, 0.635, 0.0))             # rails, top 0.65
    st.add_box("muslin", (0.40, 0.004, 0.10), (tx, 0.622, 0.24))                        # sifted spice on the cloth
    st.add_box("spice_turmeric", (0.30, 0.008, 0.06), (tx, 0.628, 0.24))
    # sacks along the back and a brass balance pan
    for k, (fill, x) in enumerate((("spice_saffron", -0.95), ("spice_turmeric", -0.50), ("spice_chili", 0.0), ("spice_cumin", 0.50), ("spice_chili", 0.92))):
        _sack(st, fill, x, -0.55 + 0.04 * (k % 2), fy, r=0.17, h=0.40)
    st.add_lathe("brass", [(0.0, fy), (0.09, fy), (0.12, fy + 0.05)], n_seg=16, offset=(0.95, 0.0, 0.45))
    st.add_lathe("spice_cumin", [(0.0, fy + 0.055), (0.10, fy + 0.04)], n_seg=16, offset=(0.95, 0.0, 0.45))
    st.add_lathe("soapstone", [(0.0, fy), (0.11, fy), (0.13, fy + 0.14), (0.10, fy + 0.15), (0.0, fy + 0.07)], n_seg=16,
                 offset=(-1.00, 0.0, 0.45))                                             # mortar
    st.add_tube_between("soapstone", (-1.00, fy + 0.08, 0.45), (-0.94, fy + 0.30, 0.40), 0.025, 0.02, n_seg=8)

    stone = MultiMatMeshBuilder("Mesh_RunnerStone", mats)
    stone.add_lathe("grind", [(0.05, 0.003), (0.25, 0.003), (0.25, 0.133), (0.07, 0.133), (0.05, 0.003)], n_seg=28)
    stone.add_lathe("spice_saffron", [(0.0, 0.10), (0.05, 0.11), (0.07, 0.134)], n_seg=14)   # spice in the eye
    stone.add_box("iron", (0.11, 0.02, 0.02), (0.0, 0.015, 0.0))                         # rynd bar across the eye
    stone.add_cylinder("oak", 0.022, 0.020, 0.27, n_seg=10, center=(0.19, 0.27, 0.0))   # handle peg
    stone.add_torus("iron", 0.032, 0.008, n_maj=12, n_min=4, axis="y", offset=(0.19, 0.14, 0.0))

    sieve = MultiMatMeshBuilder("Mesh_Sieve", mats)
    for sx in (-1, 1):
        sieve.add_box("oak", (0.02, 0.07, 0.36), (sx * 0.21, 0.035, 0.0))
        sieve.add_box("oak", (0.44, 0.07, 0.02), (0.0, 0.035, sx * 0.17))
    sieve.add_box("muslin", (0.40, 0.004, 0.32), (0.0, 0.018, 0.0))
    sieve.add_box("spice_chili", (0.30, 0.012, 0.22), (0.0, 0.026, 0.0))
    sieve.add_box("oak", (0.10, 0.03, 0.04), (0.0, 0.05, 0.20))                          # pull grip

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_WheelShaft", translation=(qx, 0.672, 0.0), visual=stone),
        SceneNodeSpec(name="Pivot_Recoil", translation=(tx, 0.652, 0.0), visual=sieve),
    ] + _colliders(sid, [((2.40, 0.80, 1.60), (0.0, 0.0))]) + _ops((qx, fy, 0.75)))
    return sid, root


def build_drawloom(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xg_drawloom_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("oak", (3.30, 0.04, 2.60), (0.0, 0.02, 0.10))                            # boarded floor
    fy = 0.04
    fx0, fx1 = 0.80, -1.10                                                              # front (breast beam) and back posts
    for x in (fx0, fx1):
        for sz in (-1, 1):
            st.add_box("cedar", (0.10, 2.10, 0.10), (x, fy + 1.05, sz * 0.80))           # posts, top 2.14
        st.add_box("cedar", (0.10, 0.10, 1.70), (x, 2.09, 0.0))
    for sz in (-1, 1):
        st.add_box("cedar", (2.00, 0.10, 0.10), (-0.15, 2.09, sz * 0.80))                # top side rails
        st.add_box("cedar", (2.00, 0.08, 0.08), (-0.15, 0.30, sz * 0.80))                # low side rails
        for sx in (-1, 1):                                                               # cradle blocks for the batten axle
            st.add_box("iron", (0.03, 0.04, 0.10), (0.35 + sx * 0.042, 2.16, sz * 0.80))
    st.add_cylinder("oak", 0.06, 0.06, 1.70, n_seg=14, axis="z", center=(fx0, 0.85, 0.0))      # breast beam, top 0.91
    st.add_cylinder("oak", 0.07, 0.07, 1.70, n_seg=14, axis="z", center=(fx0 - 0.08, 0.45, 0.0))  # cloth beam
    st.add_cylinder("brocade", 0.10, 0.10, 1.24, n_seg=18, axis="z", center=(fx0 - 0.08, 0.45, 0.0))
    st.add_cylinder("oak", 0.08, 0.08, 1.70, n_seg=14, axis="z", center=(fx1, 0.82, 0.0))      # warp beam
    st.add_cylinder("silk", 0.11, 0.11, 1.24, n_seg=18, axis="z", center=(fx1, 0.82, 0.0))
    st.add_box("silk", (1.55, 0.004, 1.20), (-0.475, 0.906, 0.0))                       # warp sheet x -1.25 .. 0.30
    st.add_box("brocade", (0.52, 0.008, 1.20), (0.56, 0.908, 0.0))                     # the woven brocade x 0.30 .. 0.82
    st.add_box("brocade", (0.012, 0.30, 1.20), (fx0 + 0.055, 0.76, 0.0))               # cloth down over the breast beam
    # heddle shafts on cords from a top cross rail
    st.add_box("cedar", (0.08, 0.08, 1.70), (-0.32, 2.09, 0.0))
    for hx in (-0.24, -0.40):
        st.add_box("oak", (0.03, 0.03, 1.26), (hx, 1.06, 0.0))
        st.add_box("oak", (0.03, 0.03, 1.26), (hx, 0.75, 0.0))
        st.add_box("silk", (0.01, 0.28, 1.20), (hx, 0.905, 0.0))
        for sz in (-0.5, 0.5):
            st.add_tube_between("rope", (hx, 1.075, sz), (-0.32, 2.05, sz), 0.005, 0.005, n_seg=4)
    # treadles under the warp
    for k in range(4):
        z = -0.30 + 0.20 * k
        st.add_box("oak", (1.10, 0.03, 0.07), (0.15, fy + 0.10, z), rot=rot_z(-0.06))
        st.add_tube_between("rope", (-0.32, fy + 0.14, z), (-0.32, 0.74, z * 0.6), 0.005, 0.005, n_seg=4)
    st.add_box("oak", (0.08, 0.06, 0.90), (-0.42, fy + 0.07, 0.0))
    # comber board and the figure harness
    st.add_box("cedar", (0.36, 0.03, 1.26), (-0.65, 1.60, 0.0))
    for sz in (-1, 1):
        st.add_tube_between("cedar", (-0.65, 1.62, sz * 0.62), (-0.65, 2.04, sz * 0.78), 0.02, 0.02, n_seg=6)
    for k in range(9):
        z = -0.56 + 0.14 * k
        st.add_tube_between("silk", (-0.65, 1.585, z), (-0.65, 0.912, z), 0.003, 0.003, n_seg=4)
        st.add_tube_between("silk", (-0.65, 1.615, z), (-0.62, 2.13, 0.80), 0.003, 0.003, n_seg=4)
    # the draw arm cantilevered off the near top rail, with its pulley box
    ax, az = -0.62, 1.18
    st.add_box("cedar", (0.10, 0.08, 0.50), (ax, 2.18, 1.00))
    st.add_box("oak", (0.14, 0.10, 0.12), (ax, 2.09, az))                               # pulley box, underside 2.04
    st.add_cylinder("bronze", 0.04, 0.04, 0.16, n_seg=12, axis="x", center=(ax, 2.09, az))
    st.add_tube_between("cedar", (ax, 1.72, 0.84), (ax, 2.14, 1.06), 0.025, 0.025, n_seg=6)   # brace
    # weaver's bench and silk on pegs
    for sz in (-1, 1):
        st.add_box("oak", (0.30, 0.50, 0.06), (1.25, fy + 0.25, sz * 0.40))
    st.add_box("oak", (0.36, 0.05, 1.00), (1.25, fy + 0.525, 0.0))
    st.add_box("cedar", (0.05, 0.08, 1.40), (fx1 - 0.08, 1.50, 0.0))
    for k, m in enumerate(("silk_saffron", "silk_indigo", "silk_madder", "silk_saffron", "silk_indigo")):
        st.add_cylinder("oak", 0.012, 0.012, 0.12, n_seg=6, axis="x", center=(fx1 - 0.16, 1.50, -0.50 + 0.25 * k))
        st.add_torus(m, 0.08, 0.02, n_maj=14, n_min=5, axis="z", offset=(fx1 - 0.20, 1.43, -0.50 + 0.25 * k))

    batten = MultiMatMeshBuilder("Mesh_Batten", mats)
    batten.add_cylinder("iron", 0.02, 0.02, 1.80, n_seg=10, axis="z", center=(0.0, 0.0, 0.0))
    for sz in (-1, 1):
        batten.add_box("oak", (0.05, 1.20, 0.04), (0.0, -0.62, sz * 0.68))              # swords
        batten.add_box("oak", (0.08, 0.06, 0.06), (0.0, -0.02, sz * 0.68))
    batten.add_box("oak", (0.07, 0.05, 1.40), (0.0, -1.20, 0.0))                       # shuttle race, underside 0.94
    batten.add_box("oak", (0.05, 0.04, 1.40), (0.0, -1.03, 0.0))
    for k in range(27):
        batten.add_box("bamboo", (0.03, 0.13, 0.004), (0.0, -1.115, -0.65 + 0.05 * k))   # reed dents
    batten.add_box("oak", (0.06, 0.04, 1.40), (0.03, -0.60, 0.0))                      # hand rail

    cords = MultiMatMeshBuilder("Mesh_DrawCords", mats)
    for k in range(5):
        a = k * TAU / 5
        cx, cz = math.cos(a) * 0.022, math.sin(a) * 0.022
        cords.add_tube_between("silk", (cx, 0.0, cz), (cx, -1.04, cz), 0.0035, 0.0035, n_seg=4)
        cords.add_cylinder("iron", 0.008, 0.008, 0.06, n_seg=6, center=(cx, -1.07, cz))   # lingoes
    cords.add_box("oak", (0.30, 0.03, 0.035), (0.0, -0.78, 0.0))                       # pull handle
    cords.add_torus("rope", 0.04, 0.008, n_maj=10, n_min=4, axis="z", offset=(0.0, -0.78, 0.0))

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_BeamTilt", translation=(0.35, 2.165, 0.0), visual=batten),
        SceneNodeSpec(name="Pivot_PullRope", translation=(ax, 2.035, az), visual=cords),
    ] + _colliders(sid, [((2.10, 2.20, 1.80), (-0.15, 0.0)), ((0.40, 0.60, 1.00), (1.25, 0.0))]) + _ops((1.25, fy, 0.0)))
    return sid, root


def build_dye_vats(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xg_dye_vat_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_flag", (3.80, 0.10, 2.60), (0.0, 0.05, 0.0))
    fy = 0.10
    # indigo vat: brick walls round the liquor
    vx = -0.85
    for sz in (-1, 1):
        st.add_box("brick", (1.10, 0.80, 0.12), (vx, fy + 0.40, sz * 0.49))
        st.add_box("brick", (0.12, 0.80, 0.86), (vx + sz * 0.49, fy + 0.40, 0.0))
    for sz in (-1, 1):
        st.add_box("ashlar", (1.16, 0.04, 0.16), (vx, 0.92, sz * 0.49))
        st.add_box("ashlar", (0.16, 0.04, 0.82), (vx + sz * 0.49, 0.92, 0.0))
    st.add_box("indigo_liquor", (0.86, 0.02, 0.86), (vx, 0.82, 0.0))
    st.add_box("brick", (0.86, 0.70, 0.86), (vx, fy + 0.35, 0.0))                       # the vat's fill below the liquor
    # slewing post for the skein boom
    jx = -1.60
    st.add_box("basalt", (0.30, 0.12, 0.30), (jx, fy + 0.06, 0.0))
    st.add_cylinder("timber", 0.07, 0.07, 2.20, n_seg=14, center=(jx, fy + 1.10, 0.0))  # top 2.30
    st.add_torus("iron", 0.085, 0.02, n_maj=16, n_min=6, axis="y", offset=(jx, 1.95, 0.0))   # collar the sleeve rides on
    st.add_cylinder("iron", 0.08, 0.08, 0.04, n_seg=14, center=(jx, 2.29, 0.0))
    # madder cauldron on its brick stove
    cx = 0.85
    st.add_cylinder("brick", 0.58, 0.58, 0.55, n_seg=24, center=(cx, fy + 0.275, 0.0))   # top 0.65
    st.add_box("ember", (0.30, 0.16, 0.02), (cx, fy + 0.16, 0.585))
    st.add_torus("brick", 0.20, 0.05, n_maj=12, n_min=6, axis="z", arc0=0.0, arc1=math.pi, offset=(cx, fy + 0.24, 0.585))
    st.add_lathe("copper", [(0.0, 0.62), (0.30, 0.64), (0.44, 0.76), (0.48, 0.92), (0.50, 1.00), (0.47, 1.00)], n_seg=28,
                 offset=(cx, 0.0, 0.0))
    st.add_torus("copper", 0.49, 0.018, n_maj=28, n_min=6, axis="y", offset=(cx, 1.00, 0.0))
    st.add_cylinder("madder_liquor", 0.465, 0.465, 0.02, n_seg=28, center=(cx, 0.92, 0.0))
    # gallows over the cauldron
    for sz in (-1, 1):
        st.add_cylinder("timber", 0.06, 0.06, 2.20, n_seg=12, center=(cx, fy + 1.10, sz * 0.75))
    st.add_box("timber", (0.12, 0.12, 1.66), (cx, 2.24, 0.0))
    st.add_box("oak", (0.14, 0.10, 0.14), (cx, 2.13, 0.0))                              # pulley block, underside 2.08
    st.add_cylinder("bronze", 0.04, 0.04, 0.16, n_seg=12, axis="x", center=(cx, 2.13, 0.0))
    st.add_box("iron", (0.05, 0.10, 0.03), (cx, 1.40, 0.79))                            # cleat for the fall
    st.add_tube_between("rope", (cx, 2.10, 0.06), (cx, 1.42, 0.79), 0.007, 0.007, n_seg=5)
    # drying rack of dyed skeins at the back
    for sx in (-1, 1):
        st.add_box("timber", (0.07, 1.80, 0.07), (sx * 0.95 + 0.0, fy + 0.90, -1.05))
    st.add_cylinder("timber", 0.03, 0.03, 2.00, n_seg=8, axis="x", center=(0.0, 1.85, -1.05))
    for k in range(8):
        m = ("silk_indigo", "silk_madder", "silk_saffron", "silk_indigo")[k % 4]
        x = -0.80 + 0.23 * k
        st.add_torus(m, 0.05, 0.016, n_maj=12, n_min=4, axis="z", offset=(x, 1.85, -1.05))
        st.add_cylinder(m, 0.035, 0.03, 0.44, n_seg=8, center=(x, 1.60, -1.05))
    # mordant jars and stirring poles
    for k, x in enumerate((-0.10, 0.12)):
        st.add_lathe("terracotta", [(0.0, fy), (0.12, fy), (0.17, fy + 0.20), (0.12, fy + 0.40), (0.08, fy + 0.44)], n_seg=16,
                     offset=(x, 0.0, 0.85))
    st.add_tube_between("oak", (1.60, fy + 0.02, -0.40), (1.52, 1.60, -0.55), 0.02, 0.018, n_seg=6)
    st.add_tube_between("oak", (1.66, fy + 0.02, -0.30), (1.62, 1.55, -0.62), 0.02, 0.018, n_seg=6)

    jib = MultiMatMeshBuilder("Mesh_SkeinBoom", mats)
    jib.add_lathe("iron", [(0.10, -0.12), (0.10, 0.12)], n_seg=16)                     # sleeve round the post
    jib.add_torus("iron", 0.10, 0.012, n_maj=16, n_min=4, axis="y", offset=(0.0, -0.12, 0.0))
    jib.add_torus("iron", 0.10, 0.012, n_maj=16, n_min=4, axis="y", offset=(0.0, 0.12, 0.0))
    jib.add_box("timber", (1.22, 0.08, 0.08), (0.70, 0.0, 0.0))                         # arm, x 0.09 .. 1.31
    jib.add_tube_between("timber", (0.10, -0.12, 0.0), (0.62, -0.03, 0.0), 0.025, 0.025, n_seg=6)
    for sz in (-1, 1):
        jib.add_tube_between("rope", (0.75, -0.04, sz * 0.02), (0.75, -0.72, sz * 0.22), 0.006, 0.006, n_seg=4)
    jib.add_cylinder("oak", 0.018, 0.018, 0.56, n_seg=8, axis="z", center=(0.75, -0.73, 0.0))   # skein stick
    for k in range(5):
        z = -0.20 + 0.10 * k
        m = "silk_indigo" if k % 2 == 0 else "silk_white"
        jib.add_torus(m, 0.03, 0.012, n_maj=10, n_min=4, axis="z", offset=(0.75, -0.73, z))
        jib.add_cylinder(m, 0.03, 0.025, 0.28, n_seg=8, center=(0.75, -0.89, z))           # lowest 1.07 over the rim

    bucket = MultiMatMeshBuilder("Mesh_DipBasket", mats)
    bucket.add_tube_between("rope", (0.0, 0.16, 0.0), (0.0, -0.55, 0.0), 0.008, 0.008, n_seg=5)
    bucket.add_torus("iron", 0.03, 0.007, n_maj=10, n_min=4, axis="x", offset=(0.0, -0.57, 0.0))
    for k in range(3):
        a = k * TAU / 3
        bucket.add_tube_between("rope", (0.0, -0.59, 0.0), (math.cos(a) * 0.19, -0.80, math.sin(a) * 0.19), 0.005, 0.005, n_seg=4)
    bucket.add_lathe("wicker", [(0.0, -0.95), (0.16, -0.95), (0.20, -0.80)], n_seg=16)    # bottom 1.125, lowest 0.985 over the liquor
    bucket.add_torus("wicker", 0.20, 0.012, n_maj=16, n_min=4, axis="y", offset=(0.0, -0.80, 0.0))
    for k in range(4):
        a = k * TAU / 4 + 0.4
        bucket.add_torus("silk_madder", 0.06, 0.02, n_maj=10, n_min=4, axis="y", offset=(math.cos(a) * 0.08, -0.90, math.sin(a) * 0.08))

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_Jib", translation=(jx, 2.10, 0.0), visual=jib),
        SceneNodeSpec(name="Pivot_BucketRope", translation=(cx, 2.075, 0.0), visual=bucket),
        SceneNodeSpec(name="Socket_EmberGlow", translation=(cx, fy + 0.20, 0.75)),
    ] + _colliders(sid, [((1.20, 0.95, 1.20), (vx, 0.0)), ((1.20, 1.00, 1.20), (cx, 0.0)), ((2.00, 1.90, 0.20), (0.0, -1.05))])
      + _ops((0.0, fy, 1.10)))
    return sid, root


def build_prayer_wheel_lathe(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xg_prayer_wheel_lathe_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_flag", (2.60, 0.06, 1.60), (0.0, 0.03, -0.05))
    st.add_wear_decal("wear_decal", 1.75, 1.15, center=(-0.05, 0.06, 0.05))
    fy = 0.06
    for sz in (-1, 1):
        st.add_box("oak", (1.60, 0.10, 0.08), (-0.05, 0.85, sz * 0.08))                 # bed ways, top 0.90
    for x in (-0.75, 0.65):
        st.add_box("oak", (0.10, 0.74, 0.12), (x, fy + 0.37, 0.0))
        st.add_box("oak", (0.12, 0.06, 0.56), (x, fy + 0.03, 0.0))
        for sz in (-1, 1):
            st.add_tube_between("oak", (x, fy + 0.05, sz * 0.25), (x, 0.70, sz * 0.05), 0.025, 0.025, n_seg=6)
    st.add_box("oak", (1.40, 0.06, 0.06), (-0.05, fy + 0.25, -0.38))                    # stretcher behind the flywheel
    st.add_box("oak", (0.16, 0.20, 0.24), (-0.55, 1.00, 0.0))                          # headstock base
    st.add_box("oak", (0.14, 0.20, 0.20), (0.25, 1.00, 0.0))                           # tailstock base
    for x in (-0.55, 0.25):
        st.add_box("iron", (0.18, 0.03, 0.26), (x, 0.915, 0.0))
    # OpenCASCADE B-Rep bronze journal pillow blocks on headstock & tailstock
    st.add_bearing_pillow_block("clock_bronze", bore_r=0.016, width=0.12, center_h=0.045, thickness=0.055, axis="x",
                                center=(-0.50, 1.10, 0.0))
    st.add_bearing_pillow_block("clock_bronze", bore_r=0.016, width=0.11, center_h=0.045, thickness=0.050, axis="x",
                                center=(0.20, 1.10, 0.0))
    st.add_box("iron", (0.30, 0.03, 0.04), (-0.15, 1.035, 0.20))                       # tool rest, 7 cm off the drum
    st.add_box("iron", (0.04, 0.14, 0.04), (-0.15, 0.96, 0.20))
    st.add_box("oak", (0.06, 0.04, 0.10), (-0.15, 0.91, 0.20))
    st.add_tube_between("damascus", (-0.18, 1.058, 0.215), (-0.15, 1.06, 0.48), 0.008, 0.008, n_seg=6)   # Damascus gouge on rest
    # flywheel cheeks (with B-Rep bearing blocks), right drive-pulley cheek, and bolted treadle hinge pillow blocks
    for xs in (-0.28, -0.02, 0.13):
        st.add_box("oak", (0.04, 0.34, 0.10), (xs, fy + 0.17, 0.0))
        st.add_bearing_pillow_block("iron", bore_r=0.021, width=0.09, center_h=0.04, thickness=0.036, axis="x",
                                    center=(xs, 0.40, 0.0))
    st.add_box("oak", (0.30, 0.18, 0.10), (0.27, fy + 0.09, -0.15))                     # treadle hinge block, top 0.24
    for xh in (0.17, 0.37):
        st.add_bearing_pillow_block("iron", bore_r=0.021, width=0.085, center_h=0.036, thickness=0.036, axis="x",
                                    center=(xh, 0.24, -0.15))
    # Twin analytical 3-strand catenary drive cords linking outboard lower pulley (x=-0.43, y=0.40) to mandrel pulley (x=-0.43, y=1.10)
    for sz_b in (-0.058, +0.058):
        st.add_catenary_cable("rope", (-0.43, 0.45, sz_b), (-0.43, 1.05, sz_b), radius=0.0065, slack_ratio=1.003, strands=3)
    # Wraparound 3-strand catenary treadle-drive cord: rear run links treadle cross-arm eye (x=+0.06, z=-0.055) up to flywheel pulley -Z tangent; front return run anchors to floor sill eye (z=+0.055)
    st.add_catenary_cable("rope", (0.06, 0.250, -0.055), (0.06, 0.402, -0.055), radius=0.0065, slack_ratio=1.002, strands=3)
    st.add_catenary_cable("rope", (0.06, 0.085, +0.055), (0.06, 0.402, +0.055), radius=0.0065, slack_ratio=1.002, strands=3)
    st.add_cylinder("clock_bronze", 0.016, 0.016, 0.05, n_seg=10, center=(0.06, 0.075, +0.055))
    # finished and blank mantra drums on a rack at the back
    st.add_box("cedar", (1.40, 0.04, 0.30), (-0.05, 0.40, -0.55))
    for x in (-0.70, 0.60):
        st.add_box("cedar", (0.05, 0.34, 0.28), (x, fy + 0.17, -0.55))
    for k in range(4):
        x = -0.48 + 0.32 * k
        st.add_cylinder("gilt" if k % 2 == 0 else "copper", 0.11, 0.11, 0.26, n_seg=20, center=(x, 0.55, -0.55))
        st.add_torus("gilt", 0.112, 0.012, n_maj=20, n_min=4, axis="y", offset=(x, 0.47, -0.55))
        st.add_torus("gilt", 0.112, 0.012, n_maj=20, n_min=4, axis="y", offset=(x, 0.63, -0.55))
    st.add_box("copper", (0.50, 0.01, 0.36), (0.95, 0.065, 0.35))                       # sheet copper on the floor

    drum = MultiMatMeshBuilder("Mesh_MantraDrum", mats)
    drum.add_cylinder("damascus", 0.015, 0.015, 0.76, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))   # mandrel into both stocks
    drum.add_cylinder("copper", 0.13, 0.13, 0.36, n_seg=28, axis="x", center=(0.0, 0.0, 0.0))
    for x in (-0.17, -0.06, 0.06, 0.17):
        drum.add_torus("gilt", 0.132, 0.008, n_maj=28, n_min=4, axis="x", offset=(x, 0.0, 0.0))
    drum.add_cylinder("oak", 0.07, 0.07, 0.05, n_seg=14, axis="x", center=(-0.205, 0.0, 0.0))
    drum.add_cylinder("oak", 0.07, 0.07, 0.05, n_seg=14, axis="x", center=(0.205, 0.0, 0.0))
    drum.add_cylinder("bronze", 0.058, 0.058, 0.036, n_seg=16, axis="x", center=(-0.28, 0.0, 0.0))  # grooved belt pulley
    drum.add_involute_gear("clock_bronze", n_teeth=18, module_m=0.0068, thickness=0.024, bore_r=0.015, spokes=5, axis="x",
                           center=(-0.325, 0.0, 0.0))                                               # B-Rep headstock index gear

    fly = MultiMatMeshBuilder("Mesh_Flywheel", mats)
    fly.add_cylinder("iron", 0.02, 0.02, 0.76, n_seg=10, axis="x", center=(-0.06, 0.0, 0.0))         # spans x_world = -0.59 .. +0.17
    fly.add_cylinder("coopered_oak", 0.30, 0.30, 0.08, n_seg=28, axis="x", center=(0.0, 0.0, 0.0))
    fly.add_torus("iron", 0.30, 0.012, n_maj=28, n_min=5, axis="x", offset=(0.0, 0.0, 0.0))
    fly.add_involute_gear("clock_bronze", n_teeth=24, module_m=0.0068, thickness=0.024, bore_r=0.020, spokes=6, axis="x",
                          center=(-0.21, 0.0, 0.0))
    fly.add_cylinder("bronze", 0.058, 0.058, 0.036, n_seg=16, axis="x", center=(-0.28, 0.0, 0.0))   # left mandrel-belt pulley
    fly.add_cylinder("clock_bronze", 0.055, 0.055, 0.038, n_seg=16, axis="x", center=(0.21, 0.0, 0.0))  # right treadle-drive pulley (x_world = +0.06)

    tread = MultiMatMeshBuilder("Mesh_Treadle", mats)
    tread.add_cylinder("iron", 0.02, 0.02, 0.28, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    for x_col in (-0.135, 0.135):
        tread.add_cylinder("clock_bronze", 0.026, 0.026, 0.016, n_seg=10, axis="x", center=(x_col, 0.0, 0.0))
    tread.add_box("oak", (0.20, 0.03, 0.44), (0.0, 0.0, 0.22))
    # Bolted iron hinge straps & cranked cross-arm at z_local=+0.095 (z_world=-0.055) linking leftward to the drive-cord journal eye under the flywheel pulley
    for xs_h in (-0.07, 0.07):
        tread.add_box("iron", (0.028, 0.038, 0.11), (xs_h, 0.004, 0.045))
    tread.add_box("oak", (0.24, 0.030, 0.042), (-0.11, 0.0, 0.088))
    tread.add_cylinder("clock_bronze", 0.018, 0.018, 0.045, n_seg=10, axis="x", center=(-0.21, 0.010, 0.095))

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_DrumMandrel", translation=(-0.15, 1.10, 0.0), visual=drum),
        SceneNodeSpec(name="Pivot_Flywheel", translation=(-0.15, 0.40, 0.0), visual=fly),
        SceneNodeSpec(name="Pivot_Treadle", translation=(0.27, 0.24, -0.15), visual=tread),
    ] + _colliders(sid, [((1.60, 1.20, 0.60), (-0.05, 0.0)), ((1.50, 0.75, 0.35), (-0.05, -0.55))]) + _ops((-0.15, fy, 0.80)))
    return sid, root


def build_cacao_press(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xg_cacao_press_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("brick", (2.60, 0.08, 1.80), (0.0, 0.04, 0.0))
    st.add_wear_decal("wear_decal", 1.55, 1.20, center=(0.0, 0.08, 0.20))
    fy = 0.08
    st.add_box("timber", (0.90, 0.30, 0.70), (0.0, fy + 0.15, 0.0))                    # bed block, top 0.38
    # Watertight 1-piece manifold3d CSG coopered press vat (0.38 .. 0.50) + pierced bronze cacao-butter strainer plate
    st.add_hollow_box_csg("coopered_oak", (0.82, 0.12, 0.60), wall_t=0.036, bevel=0.005, rabbet_lip=True,
                          center=(0.0, 0.44, 0.0))
    st.add_pierced_jali_screen("clock_bronze", width=0.72, height=0.50, thickness=0.016, frame_border=0.028, hex_pitch=0.075,
                               center=(0.0, 0.422, 0.0), rot=rot_x(0.5 * math.pi))
    for k in range(3):                                                                 # cloth bags of cacao paste
        st.add_sphere("burlap", 0.17, center=(-0.22 + 0.22 * k, 0.48, 0.0), n_seg=14, n_rings=7, scale_xyz=(0.62, 0.40, 1.30))
    st.add_box("copper", (0.06, 0.03, 0.16), (0.0, 0.40, 0.39))                         # spout
    st.add_lathe("terracotta", [(0.0, fy), (0.10, fy), (0.13, fy + 0.14), (0.09, fy + 0.24)], n_seg=16, offset=(0.0, 0.0, 0.52))
    st.add_cylinder("cacao", 0.09, 0.09, 0.01, n_seg=16, center=(0.0, fy + 0.20, 0.52))
    for sx in (-1, 1):
        st.add_box("timber", (0.18, 1.80, 0.22), (sx * 0.60, fy + 0.90, 0.0))           # posts, inner faces +-0.51
        st.add_box("timber", (0.36, 0.08, 0.40), (sx * 0.60, fy + 0.04, 0.0))
    st.add_box("timber", (1.50, 0.26, 0.26), (0.0, 2.01, 0.0))                         # head beam 1.88 .. 2.14
    st.add_cylinder("clock_bronze", 0.10, 0.10, 0.03, n_seg=16, center=(0.0, 2.155, 0.0))   # nut collar, top 2.17
    for sx in (-1, 1):
        st.add_box("iron", (0.04, 0.32, 0.24), (sx * 0.60, 2.01, 0.0))
    # beans, pods and cakes round the press
    _basket(st, -0.95, 0.50, fy, 0.24, 0.26, "")
    for k in range(6):
        a = k * TAU / 6
        st.add_sphere("cacao_pod", 0.07, center=(-0.95 + math.cos(a) * 0.11, fy + 0.27, 0.50 + math.sin(a) * 0.11),
                      n_seg=10, n_rings=6, scale_xyz=(0.70, 0.70, 1.40), rot=rot_y(a))
    _sack(st, "cacao", 0.98, 0.45, fy, r=0.20, h=0.48)
    _sack(st, "cacao", 1.02, -0.30, fy, r=0.18, h=0.44)
    st.add_box("cedar", (0.50, 0.04, 0.40), (-0.95, fy + 0.30, -0.45))
    st.add_box("cedar", (0.06, 0.28, 0.36), (-1.17, fy + 0.14, -0.45))
    st.add_box("cedar", (0.06, 0.28, 0.36), (-0.73, fy + 0.14, -0.45))
    for k in range(3):
        for j in range(2):
            st.add_cylinder("cacao", 0.06, 0.06, 0.03, n_seg=14, center=(-1.07 + 0.12 * k, fy + 0.335 + 0.032 * j, -0.45))

    platen = MultiMatMeshBuilder("Mesh_Platen", mats)
    platen.add_box("coopered_oak", (0.97, 0.12, 0.48), (0.0, 0.0, 0.0))
    platen.add_box("iron", (0.99, 0.03, 0.06), (0.0, 0.0, 0.21))
    platen.add_box("iron", (0.99, 0.03, 0.06), (0.0, 0.0, -0.21))
    platen.add_cylinder("clock_bronze", 0.064, 0.064, 0.08, n_seg=16, center=(0.0, 0.09, 0.0))  # thrust socket collar, 0.81 .. 0.89

    bar = MultiMatMeshBuilder("Mesh_ScrewAndBar", mats)
    bar.add_cylinder("oak", 0.12, 0.12, 0.16, n_seg=18, center=(0.0, 0.0, 0.0))        # capstan head 2.19 .. 2.35
    bar.add_ratchet_wheel("clock_bronze", n_teeth=14, outer_r=0.142, inner_r=0.118, thickness=0.024, bore_r=0.05, axis="y",
                          center=(0.0, -0.055, 0.0))
    bar.add_torus("iron", 0.122, 0.012, n_maj=18, n_min=4, axis="y", offset=(0.0, 0.06, 0.0))
    bar.add_box("oak", (1.30, 0.06, 0.06), (0.0, 0.0, 0.0))                             # the capstan bar
    for s in (-1, 1):
        bar.add_cylinder("iron", 0.034, 0.034, 0.05, n_seg=10, axis="x", center=(s * 0.64, 0.0, 0.0))
    bar.add_cylinder("oak", 0.05, 0.05, 1.34, n_seg=14, center=(0.0, -0.74, 0.0))       # screw to 0.86, seated into thrust collar
    bar.add_cylinder("clock_bronze", 0.045, 0.045, 0.13, n_seg=14, center=(0.0, -1.46, 0.0))  # swivel thrust journal to 0.745
    thread = [(0.052 * math.cos(t), -0.10 - 1.29 * t / (TAU * 9.5), 0.052 * math.sin(t)) for t in np.linspace(0.0, TAU * 9.5, 126)]
    bar.add_polyline_tube("oak", thread, 0.008, n_seg=4)

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_PullBar", translation=(0.0, 2.27, 0.0), visual=bar),
        SceneNodeSpec(name="Pivot_PlatenBlock", translation=(0.0, 0.76, 0.0), visual=platen),
    ] + _colliders(sid, [((1.50, 2.20, 0.70), (0.0, 0.0)), ((0.60, 0.50, 0.60), (-0.95, 0.20)), ((0.50, 0.55, 1.10), (1.0, 0.05))])
      + _ops((0.0, fy, 1.10)))
    return sid, root


def build_assay_furnace(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xg_strongwall_assay_furnace_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("slate", (3.00, 0.10, 2.40), (0.0, 0.05, 0.0))
    fy = 0.10
    st.add_box("brick", (1.10, 1.10, 0.90), (0.0, fy + 0.55, -0.20))                   # furnace, front face z 0.25, top 1.20
    st.add_box("slate", (1.20, 0.06, 1.00), (0.0, 1.23, -0.20))
    st.add_cylinder("brick", 0.24, 0.20, 1.40, n_seg=18, center=(0.0, 1.96, -0.35))    # chimney to 2.66
    st.add_torus("iron", 0.22, 0.015, n_maj=18, n_min=4, axis="y", offset=(0.0, 2.40, -0.35))
    # muffle mouth: basalt arch, the muffle's glow, hinge plates and the latch keeper
    st.add_torus("basalt", 0.28, 0.045, n_maj=14, n_min=6, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, 0.80, 0.255))
    st.add_box("basalt", (0.66, 0.05, 0.05), (0.0, 0.61, 0.255))
    st.add_quad_panel("ember", 0.44, 0.34, (0.0, 0.80, 0.252))
    st.add_box("iron", (0.05, 0.08, 0.02), (0.265, 0.70, 0.26))
    st.add_box("iron", (0.05, 0.08, 0.02), (0.265, 0.90, 0.26))
    st.add_box("iron", (0.05, 0.10, 0.04), (-0.28, 0.80, 0.27))
    # firebox mouth below and the hearth ledge with cupels
    st.add_quad_panel("ember", 0.30, 0.18, (0.0, 0.30, 0.252))
    st.add_box("iron", (0.40, 0.04, 0.03), (0.0, 0.41, 0.265))
    st.add_box("slate", (1.10, 0.06, 0.26), (0.0, 0.52, 0.38))                          # ledge, top 0.55, z 0.25 .. 0.51
    for sx in (-1, 1):
        st.add_box("brick", (0.10, 0.40, 0.24), (sx * 0.48, fy + 0.20 + 0.04, 0.38))
    for k in range(4):
        st.add_lathe("alabaster", [(0.0, 0.55), (0.03, 0.55), (0.034, 0.57), (0.02, 0.575), (0.0, 0.572)], n_seg=12,
                     offset=(-0.30 + 0.12 * k, 0.0, 0.44))
        st.add_sphere("silver" if k % 2 else "gold", 0.009, center=(-0.30 + 0.12 * k, 0.578, 0.44), n_seg=8, n_rings=5)
    # beam post (cheeks round the trunnion) in front of the furnace's right corner
    px, pz = 0.95, 0.55
    st.add_box("basalt", (0.26, 0.10, 0.26), (px, fy + 0.05, pz))
    st.add_box("oak", (0.10, 1.36, 0.10), (px, fy + 0.10 + 0.68, pz))                  # top 1.54
    for sz in (-1, 1):
        st.add_box("iron", (0.11, 0.16, 0.018), (px, 1.58, pz + sz * 0.045))
    # assay table: balance case, touchstone and ingots
    _table(st, "oak", -1.00, 0.45, 0.80, 0.55, 0.82, fy)
    st.add_box("oak", (0.42, 0.04, 0.26), (-1.00, 0.84, 0.40))
    for sx in (-1, 1):
        for sz in (-1, 1):
            st.add_box("brass", (0.015, 0.34, 0.015), (-1.00 + sx * 0.20, 1.03, 0.40 + sz * 0.12))
    st.add_box("oak", (0.42, 0.03, 0.26), (-1.00, 1.215, 0.40))
    st.add_box("moonglass", (0.38, 0.30, 0.004), (-1.00, 1.03, 0.522))
    st.add_box("brass", (0.012, 0.22, 0.012), (-1.00, 0.97, 0.40))
    st.add_box("brass", (0.26, 0.008, 0.008), (-1.00, 1.08, 0.40))
    for sx in (-1, 1):
        st.add_cylinder("brass", 0.04, 0.035, 0.008, n_seg=12, center=(-1.00 + sx * 0.12, 0.90, 0.40))
        st.add_tube_between("brass", (-1.00 + sx * 0.12, 1.08, 0.40), (-1.00 + sx * 0.12, 0.904, 0.40), 0.002, 0.002, n_seg=4)
    st.add_box("basalt", (0.14, 0.02, 0.08), (-1.20, 0.83, 0.60))                       # touchstone
    for k in range(3):
        st.add_box("gold" if k == 0 else "silver", (0.10, 0.025, 0.04), (-0.82, 0.8325, 0.62 - 0.06 * k))
    # charcoal bin and ore sacks
    st.add_box("oak", (0.50, 0.36, 0.40), (-1.05, fy + 0.18, -0.55))
    st.add_box("basalt", (0.44, 0.04, 0.34), (-1.05, fy + 0.34, -0.55))
    _sack(st, "basalt", 0.90, -0.65, fy, r=0.18, h=0.44)

    door = MultiMatMeshBuilder("Mesh_MuffleDoor", mats)
    door.add_cylinder("iron", 0.02, 0.02, 0.36, n_seg=8, center=(0.0, 0.0, 0.0))
    door.add_box("iron", (0.50, 0.38, 0.03), (-0.26, 0.0, -0.002))
    door.add_box("basalt", (0.40, 0.28, 0.03), (-0.26, 0.0, 0.028))                     # refractory facing outward
    door.add_box("bronze", (0.08, 0.05, 0.05), (-0.46, 0.0, 0.065))

    beam = MultiMatMeshBuilder("Mesh_TongBeam", mats)
    beam.add_cylinder("iron", 0.015, 0.015, 0.12, n_seg=8, axis="z", center=(0.0, 0.0, 0.0))
    beam.add_box("iron", (1.15, 0.04, 0.03), (-0.275, 0.0, 0.0))                       # x -0.85 .. 0.30
    beam.add_box("iron", (0.14, 0.16, 0.10), (0.24, -0.06, 0.0))                       # counterpoise
    beam.add_tube_between("iron", (-0.82, -0.02, 0.0), (-0.82, -0.40, 0.0), 0.006, 0.006, n_seg=5)
    for s in (-1, 1):                                                                  # the cupel tongs, jaws open
        beam.add_tube_between("iron", (-0.82, -0.40, 0.0), (-0.82 + s * 0.05, -0.62, 0.0), 0.006, 0.006, n_seg=5)
        beam.add_tube_between("iron", (-0.82 + s * 0.05, -0.62, 0.0), (-0.82 + s * 0.03, -0.68, 0.0), 0.006, 0.005, n_seg=5)
    beam.add_torus("iron", 0.02, 0.006, n_maj=8, n_min=4, axis="z", offset=(-0.82, -0.40, 0.0))

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_FireboxDoor", translation=(0.265, 0.80, 0.29), visual=door),
        SceneNodeSpec(name="Pivot_BalanceBeam", translation=(px, 1.58, pz), visual=beam),
        SceneNodeSpec(name="Socket_EmberGlow", translation=(0.0, 0.80, 0.50)),
    ] + _colliders(sid, [((1.20, 2.60, 1.00), (0.0, -0.20)), ((0.85, 0.95, 0.60), (-1.00, 0.45)), ((0.30, 1.60, 0.30), (px, pz))])
      + _ops((0.30, fy, 1.15)))
    return sid, root


# ==============================================================================
# SECTION 8: THE PRISMATIC ORDERS
# ==============================================================================

def build_tea_brick_press(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "viridian_tea_brick_screw_press"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_flag", (2.60, 0.06, 1.70), (0.0, 0.03, 0.0))
    fy = 0.06
    st.add_box("timber", (0.70, 0.40, 0.56), (0.0, fy + 0.20, 0.0))                    # bed block, top 0.46
    st.add_box("cedar", (0.62, 0.04, 0.46), (0.0, 0.48, 0.0))                          # mould board, top 0.50
    for k in range(4):                                                                 # four brick moulds
        x = -0.21 + 0.14 * k
        for sx in (-1, 1):
            st.add_box("cedar", (0.015, 0.12, 0.30), (x + sx * 0.06, 0.56, 0.0))
        st.add_box("cedar", (0.12, 0.12, 0.015), (x, 0.56, 0.15))
        st.add_box("cedar", (0.12, 0.12, 0.015), (x, 0.56, -0.15))
        st.add_box("tea", (0.105, 0.08, 0.285), (x, 0.54, 0.0))                         # steamed leaf, top 0.58
    for sx in (-1, 1):
        st.add_box("bamboo", (0.14, 1.50, 0.16), (sx * 0.45, fy + 0.75, 0.0))           # posts, inner faces +-0.38
        st.add_box("timber", (0.30, 0.06, 0.36), (sx * 0.45, fy + 0.03, 0.0))
        for y in (0.35, 1.10):
            st.add_torus("rope", 0.09, 0.012, n_maj=12, n_min=4, axis="y", offset=(sx * 0.45, y, 0.0))
    st.add_box("timber", (1.10, 0.20, 0.22), (0.0, 1.66, 0.0))                         # head beam 1.56 .. 1.76
    st.add_cylinder("bronze", 0.08, 0.08, 0.02, n_seg=16, center=(0.0, 1.77, 0.0))     # nut collar, top 1.78
    # the steamer on its stove
    sx0 = -1.00
    st.add_cylinder("brick", 0.30, 0.30, 0.40, n_seg=18, center=(sx0, fy + 0.20, -0.20))   # top 0.66
    st.add_box("ember", (0.18, 0.10, 0.02), (sx0, fy + 0.10, 0.098))
    st.add_lathe("copper", [(0.0, 0.64), (0.22, 0.65), (0.26, 0.76), (0.24, 0.80)], n_seg=18, offset=(sx0, 0.0, -0.20))
    for j in range(2):
        st.add_cylinder("bamboo", 0.24, 0.24, 0.12, n_seg=18, center=(sx0, 0.86 + 0.125 * j, -0.20))
    st.add_lathe("wicker", [(0.24, 1.10), (0.16, 1.16), (0.0, 1.18)], n_seg=18, offset=(sx0, 0.0, -0.20))
    # pressed bricks in leaf wrapping, stacked to dry, and a creel of leaf
    for k in range(3):
        for j in range(3):
            st.add_box("leafwrap", (0.13, 0.06, 0.29), (0.85 + 0.14 * (k - 1), fy + 0.03 + 0.062 * j, -0.30))
    st.add_box("cedar", (0.50, 0.04, 0.36), (0.85, fy + 0.02, 0.35))
    _basket(st, 0.85, 0.35, fy + 0.04, 0.18, 0.26, "tea")
    _basket(st, -0.95, 0.45, fy, 0.15, 0.20, "tea")

    platen = MultiMatMeshBuilder("Mesh_Platen", mats)
    platen.add_box("oak", (0.71, 0.10, 0.40), (0.0, 0.0, 0.0))
    for k in range(4):                                                                 # followers, one per mould
        platen.add_box("oak", (0.10, 0.05, 0.27), (-0.21 + 0.14 * k, -0.075, 0.0))
    platen.add_cylinder("bronze", 0.06, 0.06, 0.02, n_seg=14, center=(0.0, 0.06, 0.0))  # thrust cup, top world 0.895

    screw = MultiMatMeshBuilder("Mesh_CapstanScrew", mats)
    screw.add_cylinder("oak", 0.09, 0.09, 0.12, n_seg=16, center=(0.0, -0.02, 0.0))    # hub 1.80 .. 1.92
    screw.add_torus("oak", 0.40, 0.025, n_maj=28, n_min=6, axis="y", offset=(0.0, 0.0, 0.0))
    for k in range(6):
        a = k * TAU / 6
        screw.add_tube_between("oak", (math.cos(a) * 0.08, 0.0, math.sin(a) * 0.08), (math.cos(a) * 0.39, 0.0, math.sin(a) * 0.39),
                               0.018, 0.018, n_seg=6)
        screw.add_cylinder("oak", 0.018, 0.016, 0.14, n_seg=8, center=(math.cos(a) * 0.40, 0.08, math.sin(a) * 0.40))
    screw.add_cylinder("oak", 0.04, 0.04, 0.815, n_seg=12, center=(0.0, -0.4875, 0.0))   # screw down to 0.925, 3 cm over the cup
    thread = [(0.042 * math.cos(t), -0.10 - 0.76 * t / (TAU * 7.0), 0.042 * math.sin(t)) for t in np.linspace(0.0, TAU * 7.0, 96)]
    screw.add_polyline_tube("oak", thread, 0.007, n_seg=4)

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_PressScrew", translation=(0.0, 1.82, 0.0), visual=screw),
        SceneNodeSpec(name="Pivot_PlatenBlock", translation=(0.0, 0.825, 0.0), visual=platen),
        SceneNodeSpec(name="Socket_EmberGlow", translation=(sx0, fy + 0.14, 0.20)),
    ] + _colliders(sid, [((1.10, 1.80, 0.60), (0.0, 0.0)), ((0.70, 1.20, 0.70), (sx0, -0.20)), ((0.60, 0.40, 1.00), (0.85, 0.0))])
      + _ops((0.0, fy, 1.00)))
    return sid, root


def build_archery_butts(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "tempest_archery_butts_and_target_wheel"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("earth", (5.40, 0.08, 2.60), (0.30, 0.04, -0.10))
    fy = 0.08
    # the earth butt: battered faces, turf cap, timber kerb
    st.add_lathe("earth", [(1.70, fy), (1.70, fy + 0.02), (1.35, fy + 1.55), (0.0, fy + 1.58)], n_seg=4, theta0=math.pi * 0.25,
                 theta1=math.pi * 2.25, smooth_radial=False, rot=None, offset=(0.0, 0.0, -0.95))
    st.add_box("turf", (1.96, 0.10, 1.96), (0.0, fy + 1.60, -0.95))
    for k, (x, y) in enumerate(((-1.02, 0.62), (-0.86, 1.18), (-0.78, 0.86), (0.80, 1.30), (0.90, 0.70), (1.04, 1.02))):
        zf = -0.95 + 1.20 - (y - fy) * 0.245 / 1.55                                   # spent arrows in the battered face
        st.add_tube_between("bamboo", (x, y - 0.01, zf - 0.04), (x + 0.02, y + 0.04, zf + 0.30), 0.005, 0.005, n_seg=4)
        st.add_box("silk_white", (0.002, 0.03, 0.07), (x + 0.02, y + 0.04, zf + 0.26))
    # target-wheel post with its iron bearing
    st.add_box("oak", (0.18, 1.32, 0.16), (0.0, fy + 0.66, 0.40))                      # top 1.40, front face z 0.48
    st.add_box("oak", (0.50, 0.10, 0.40), (0.0, fy + 0.05, 0.40))
    st.add_cylinder("iron", 0.05, 0.05, 0.03, n_seg=12, axis="z", center=(0.0, 1.20, 0.49))
    for sx in (-1, 1):
        st.add_tube_between("oak", (sx * 0.40, fy + 0.02, 0.40), (sx * 0.06, 0.75, 0.40), 0.03, 0.03, n_seg=6)
    # gallows for the swinging wicker ball
    gx, gz = 2.20, 0.40
    for sx in (-1, 1):
        st.add_box("lacquer_violet", (0.10, 2.10, 0.10), (gx + sx * 0.36, fy + 1.05, gz))
    st.add_box("lacquer_violet", (0.94, 0.10, 0.12), (gx, 2.23, gz))                   # crossbar 2.18 .. 2.28
    st.add_box("iron", (0.06, 0.05, 0.06), (gx, 2.155, gz))                            # eye block, underside 2.13
    # arrow stand and pennant
    st.add_box("lacquer_violet", (0.50, 0.06, 0.24), (-1.95, fy + 0.70, 0.60))
    st.add_box("lacquer_violet", (0.06, 0.70, 0.06), (-1.95, fy + 0.35, 0.60))
    st.add_box("lacquer_violet", (0.40, 0.04, 0.30), (-1.95, fy + 0.02, 0.60))
    for k in range(9):
        st.add_tube_between("bamboo", (-2.13 + 0.045 * k, fy + 0.73, 0.60), (-2.13 + 0.045 * k, fy + 1.45, 0.60 + 0.02 * (k % 3)),
                            0.005, 0.005, n_seg=4)
    st.add_cylinder("lacquer_violet", 0.03, 0.025, 2.80, n_seg=10, center=(-1.55, fy + 1.40, -0.40))
    st.add_quad_panel("silk_violet", 0.70, 0.36, (-1.19, 2.55, -0.40), double_sided=True)
    st.add_cylinder("gilt", 0.04, 0.04, 0.05, n_seg=10, center=(-1.55, fy + 2.825, -0.40))

    wheel = MultiMatMeshBuilder("Mesh_TargetWheel", mats)
    wheel.add_cylinder("iron", 0.025, 0.025, 0.20, n_seg=10, axis="z", center=(0.0, 0.0, -0.06))   # axle into the post
    wheel.add_cylinder("straw", 0.58, 0.58, 0.10, n_seg=32, axis="z", center=(0.0, 0.0, 0.08))   # boss z 0.03 .. 0.13
    wheel.add_torus("oak", 0.585, 0.03, n_maj=32, n_min=6, axis="z", offset=(0.0, 0.0, 0.08))
    for k, (r, m) in enumerate(((0.46, "silk_violet"), (0.33, "silk_saffron"), (0.20, "silk_white"), (0.08, "gilt"))):
        wheel.add_cylinder(m, r, r, 0.004, n_seg=32, axis="z", center=(0.0, 0.0, 0.132 + 0.004 * k))
    for k in range(3):
        a = 0.6 + k * 2.1
        x, y = math.cos(a) * 0.25, math.sin(a) * 0.25
        wheel.add_tube_between("bamboo", (x, y, 0.10), (x * 1.1, y * 1.1, 0.62), 0.005, 0.005, n_seg=4)
        wheel.add_box("silk_white", (0.002, 0.03, 0.07), (x * 1.1, y * 1.1, 0.58))
    wheel.add_cylinder("iron", 0.05, 0.05, 0.03, n_seg=12, axis="z", center=(0.0, 0.0, 0.16))

    ball = MultiMatMeshBuilder("Mesh_WickerBall", mats)
    ball.add_torus("iron", 0.025, 0.006, n_maj=8, n_min=4, axis="x", offset=(0.0, -0.025, 0.0))
    ball.add_tube_between("rope", (0.0, -0.05, 0.0), (0.0, -0.82, 0.0), 0.007, 0.007, n_seg=5)
    ball.add_sphere("wicker", 0.18, center=(0.0, -1.00, 0.0), n_seg=16, n_rings=10)
    ball.add_torus("silk_violet", 0.182, 0.012, n_maj=18, n_min=4, axis="y", offset=(0.0, -1.00, 0.0))

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_TargetWheel", translation=(0.0, 1.20, 0.50), visual=wheel),
        SceneNodeSpec(name="Pivot_BasketSway", translation=(gx, 2.13, gz), visual=ball),
    ] + _colliders(sid, [((3.40, 1.70, 2.40), (0.0, -0.95)), ((0.50, 1.80, 0.40), (0.0, 0.45)), ((0.90, 2.30, 0.20), (gx, gz))])
      + _ops((0.0, fy, 4.50)))
    return sid, root


def build_opium_cake_press(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "lily_opium_cake_press"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("terracotta", (2.00, 0.04, 1.40), (0.0, 0.02, 0.0))
    fy = 0.04
    _table(st, "cedar", 0.0, 0.0, 1.20, 0.70, 0.805, fy)
    st.add_box("alabaster", (1.16, 0.006, 0.66), (0.0, 0.808, 0.0))                   # white stone slab on the top
    # the press frame on the table
    for sx in (-1, 1):
        st.add_box("bronze", (0.06, 0.50, 0.12), (sx * 0.20, 0.811 + 0.25, 0.0))        # cheeks 0.811 .. 1.311, inner +-0.17
    st.add_box("bronze", (0.46, 0.08, 0.14), (0.0, 1.34, 0.0))                         # crown 1.30 .. 1.38
    st.add_box("brass", (0.34, 0.03, 0.30), (0.0, 0.826, 0.0))                         # bed plate, top 0.841
    st.add_lathe("brass", [(0.062, 0.841), (0.075, 0.841), (0.075, 0.905), (0.062, 0.905), (0.062, 0.841)], n_seg=24)   # mould ring
    st.add_cylinder("latex", 0.061, 0.061, 0.004, n_seg=20, center=(0.0, 0.843, 0.0))  # the cake in the mould, top 0.845
    # drying trays, cakes in poppy petals, scored capsules
    for j in range(3):
        st.add_box("cedar", (0.36, 0.03, 0.26), (-0.36, 0.826 + 0.08 * j, 0.10))
        for sx in (-1, 1):
            st.add_box("cedar", (0.02, 0.08, 0.02), (-0.36 + sx * 0.17, 0.851 + 0.08 * j, 0.22))
            st.add_box("cedar", (0.02, 0.08, 0.02), (-0.36 + sx * 0.17, 0.851 + 0.08 * j, -0.02))
        st.add_box("latex", (0.30, 0.006, 0.20), (-0.36, 0.844 + 0.08 * j, 0.10))
    for k in range(5):
        st.add_sphere("silk_poppy", 0.04, center=(0.32 + 0.09 * (k % 3), 0.83, 0.18 - 0.09 * (k // 3)), n_seg=10, n_rings=6,
                      scale_xyz=(1.0, 0.55, 1.0))
    _basket(st, 0.42, -0.18, 0.811, 0.10, 0.08, "")
    for k in range(6):
        a = k * TAU / 6
        st.add_sphere("cacao_pod", 0.028, center=(0.42 + math.cos(a) * 0.05, 0.91, -0.18 + math.sin(a) * 0.05), n_seg=8, n_rings=5)
    st.add_box("horn", (0.12, 0.01, 0.03), (0.20, 0.816, -0.24))                      # dosing spoons
    st.add_lathe("terracotta", [(0.0, fy), (0.12, fy), (0.16, fy + 0.22), (0.10, fy + 0.40), (0.07, fy + 0.44)], n_seg=16,
                 offset=(0.80, 0.0, -0.35))
    st.add_cylinder("oak", 0.16, 0.14, 0.44, n_seg=14, center=(0.0, fy + 0.22, 0.70))   # stool

    platen = MultiMatMeshBuilder("Mesh_Plunger", mats)
    platen.add_box("brass", (0.29, 0.05, 0.12), (0.0, 0.0, 0.0))                       # follower between the cheeks
    platen.add_cylinder("brass", 0.058, 0.058, 0.06, n_seg=20, center=(0.0, -0.055, 0.0))   # plunger, bottom 0.925
    platen.add_cylinder("bronze", 0.04, 0.04, 0.02, n_seg=12, center=(0.0, 0.035, 0.0))

    lever = MultiMatMeshBuilder("Mesh_LeverAndScrew", mats)
    lever.add_cylinder("bronze", 0.05, 0.05, 0.08, n_seg=16, center=(0.0, 0.0, 0.0))  # hub 1.40 .. 1.48
    lever.add_box("bronze", (0.56, 0.04, 0.04), (0.29, 0.0, 0.0))
    lever.add_sphere("bronze", 0.045, center=(0.58, 0.0, 0.0), n_seg=14, n_rings=8)
    lever.add_box("bronze", (0.14, 0.03, 0.03), (-0.10, 0.0, 0.0))
    lever.add_cylinder("brass", 0.025, 0.025, 0.315, n_seg=12, center=(0.0, -0.1975, 0.0))   # screw down to 1.085, 3 cm over the cup
    thread = [(0.027 * math.cos(t), -0.05 - 0.28 * t / (TAU * 8.0), 0.027 * math.sin(t)) for t in np.linspace(0.0, TAU * 8.0, 96)]
    lever.add_polyline_tube("brass", thread, 0.004, n_seg=4)

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_PressLever", translation=(0.0, 1.44, 0.0), visual=lever),
        SceneNodeSpec(name="Pivot_PlatenBlock", translation=(0.0, 1.01, 0.0), visual=platen),
    ] + _colliders(sid, [((1.20, 0.85, 0.70), (0.0, 0.0))]) + _ops((0.0, fy, 0.75)))
    return sid, root


BUILDERS = [
    build_goldsmith_bench, build_spice_quern, build_drawloom, build_dye_vats, build_prayer_wheel_lathe,
    build_cacao_press, build_assay_furnace, build_tea_brick_press, build_archery_butts, build_opium_cake_press,
]


def main() -> None:
    only = set(sys.argv[1:])
    print(f"=== Building Xanadu guild and Order stations: {len(BUILDERS)} hero stations (1K PBR) ===")
    STATION_OUT_DIR.mkdir(parents=True, exist_ok=True)
    mats = build_materials()
    for idx, fn in enumerate(BUILDERS, 1):
        sid, root_spec = fn(mats)
        if only and sid not in only:
            continue
        joint_gap, min_clr = audit_station_16_phases_connected(sid, root_spec)
        out_p = STATION_OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(out_p, sid, [root_spec], mats, SCRIPT)
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]} != 0"
        assert_glb_100pct_pbr(out_p)
        print(f"  [Station {idx}/{len(BUILDERS)}] {sid + '.glb':<46} | {tris:6d} tris | "
              f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | joint_gap={joint_gap * 100.0:4.1f} cm | "
              f"sweep_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:7.1f} KB")
    print("[OK] guild and Order stations, 100% 1K PBR")


if __name__ == "__main__":
    main()
