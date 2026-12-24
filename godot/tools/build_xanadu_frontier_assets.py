#!/usr/bin/env python3
"""
godot/tools/build_xanadu_frontier_assets.py
Deterministic 1K-PBR builder for `godot/data/ASSETS-NEEDED.md` sections A and B (2026-12-07):

  A. Hero setpieces as animated multi-node stations (`godot/data/stations/xanadu_frontier/<sid>.glb`):
     1. strongbow_nock_balloon_rig        Strongbow Z5 Nock pad: moored saffron/azure silk signal balloon, wicker basket,
                                           brass oil-burner (Pivot_BurnerFlame), boarding ladder & ballast (Pivot_BasketSway).
     2. qiblai_oilfield_pump_and_still     Qiblai West Gate oilfield: timber samson-post walking-beam pump (Pivot_WalkBeamTilt),
                                           brick-and-slate bitumen still with copper condenser coil (Pivot_FireboxDoor).
     3. lightwall_moonglass_kiln           Lightwall glassworks: alabaster & basalt annealing oven, glowing mouth
                                           (Pivot_KilnFireboxDoor, Slot_GlowBatch), blowpipe rack, moonglass annealing bed,
                                           door counterweight (Pivot_AnnealingCounterweightBlock).
     4. frontier_barricade_toll_gate       East Rift frontier: basalt-and-log pillars, raised split portcullis
                                           (Pivot_PortcullisPullRope, 4.2 m clear), customs boom (Pivot_GateBeamTilt),
                                           hanging cresset (Pivot_Brazier), chevaux-de-frise wings, Dalab customs table.
     5. gihon_opal_barge_wharf_crane       Gihon quays: oak treadwheel (Pivot_TreadWheel) and slewing mast & jib
                                           (Pivot_MastTurretYaw, Slot_CargoSling under the hook).
  B. Props:
     6. lightwall_lapidary_wheel           (station) treadle lapidary table: Pivot_Flywheel, Pivot_Treadle,
                                           Pivot_LapWheelShaft, drip gourd, opal specimen trays.
     7. Gihon_MintQudCountingTrays         (world kit root) stacked cedar counting trays of square & hex qud + ingot barrow.
     8. Marches_MatchlockArmoryRack        (world kit root) slotted oak rack, 6 matchlocks, forked rests, powder flasks.
     (The glyptodont clip pack is `godot/tools/fauna_clips.py pack-glyptodont`.)

Invariants: every primitive textured from core/materials/library (assert_glb_100pct_pbr), min_y == 0, every station
passes audit_station_16_phases_connected, zero script of any kind on the pieces.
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

STATION_OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "xanadu_frontier"
KIT_OUT_GLB = REPO_ROOT / "godot" / "data" / "props" / "world" / "xanadu_frontier_props_kit.glb"
SCRIPT = "build_xanadu_frontier_assets.py"


def build_materials() -> Dict[str, PBRMatSpec]:
    M = PBRMatSpec
    return {
        "oak": M("oak", "wood.medieval_wood", tint=(0.58, 0.44, 0.30), keep=0.58, rough_bias=0.06, tile_m=0.75, out_res=1024),
        "timber": M("timber", "wood.timber", tint=(0.70, 0.56, 0.38), keep=0.58, rough_bias=0.08, tile_m=0.85, out_res=1024),
        "carved": M("carved", "wood.carved", tint=(0.62, 0.42, 0.26), keep=0.55, rough_bias=0.02, tile_m=0.55, out_res=1024),
        "cedar": M("cedar", "wood.cedar.moorish", tint=(0.74, 0.50, 0.34), keep=0.58, rough_bias=0.04, tile_m=0.55, out_res=1024),
        "tarred": M("tarred", "wood.tarred", tint=(0.28, 0.22, 0.18), keep=0.56, rough_bias=0.04, tile_m=0.80, out_res=1024),
        "pitch": M("pitch", "wood.tarred", tint=(0.08, 0.07, 0.06), keep=0.40, rough_bias=-0.22, tile_m=0.60, out_res=1024),
        "iron": M("iron", "metal.iron", tint=(0.30, 0.31, 0.33), keep=0.55, rough_bias=0.02, metallic=0.88, tile_m=0.55, out_res=1024),
        "steel": M("steel", "metal.steel.hammered", tint=(0.62, 0.65, 0.68), keep=0.52, rough_bias=-0.06, metallic=0.92, tile_m=0.45, out_res=1024),
        "bronze": M("bronze", "metal.bronze.cast", tint=(0.72, 0.52, 0.26), keep=0.55, rough_bias=-0.06, metallic=0.92, tile_m=0.55, out_res=1024),
        "brass": M("brass", "metal.brass.burnished", tint=(0.86, 0.68, 0.30), keep=0.50, rough_bias=-0.12, metallic=0.95, tile_m=0.45, out_res=1024),
        "copper": M("copper", "metal.copper.mantra", tint=(0.80, 0.45, 0.25), keep=0.54, rough_bias=-0.08, metallic=0.93, tile_m=0.50, out_res=1024),
        "gold": M("gold", "metal.gold", tint=(0.95, 0.76, 0.34), keep=0.50, rough_bias=-0.14, metallic=0.97, tile_m=0.25, out_res=1024),
        "silver": M("silver", "metal.paktong.brushed", tint=(0.86, 0.87, 0.88), keep=0.50, rough_bias=-0.12, metallic=0.95, tile_m=0.25, out_res=1024),
        "basalt": M("basalt", "rock.basalt.polygonal", tint=(0.36, 0.36, 0.37), keep=0.62, rough_bias=0.08, tile_m=1.10, out_res=1024),
        "basalt_flag": M("basalt_flag", "stone.flag.basalt", tint=(0.42, 0.41, 0.40), keep=0.60, rough_bias=0.06, tile_m=1.00, out_res=1024),
        "slate": M("slate", "stone.fortress.block", tint=(0.44, 0.45, 0.47), keep=0.60, rough_bias=0.08, tile_m=0.90, out_res=1024),
        "brick": M("brick", "brick.buff", tint=(0.78, 0.60, 0.44), keep=0.60, rough_bias=0.08, tile_m=1.00, out_res=1024),
        "ashlar": M("ashlar", "stone.sandstone.ashlar", tint=(0.82, 0.72, 0.56), keep=0.60, rough_bias=0.06, tile_m=1.20, out_res=1024),
        "alabaster": M("alabaster", "stone.alabaster", tint=(0.94, 0.91, 0.84), keep=0.56, rough_bias=-0.02, tile_m=1.10, out_res=1024),
        "grind": M("grind", "rock.sandstone", tint=(0.66, 0.62, 0.55), keep=0.58, rough_bias=0.10, tile_m=0.45, out_res=1024),
        "opal": M("opal", "rock.opal.matrix", tint=(0.90, 0.92, 0.96), keep=0.70, rough_bias=-0.18, tile_m=0.18, out_res=1024),
        "moonglass": M("moonglass", "glass.moonglass", tint=(0.84, 0.90, 0.98), keep=0.60, rough_bias=-0.20, metallic=0.05, tile_m=0.60, out_res=1024),
        "silk_saffron": M("silk_saffron", "cloth.silk", tint=(0.92, 0.58, 0.14), keep=0.50, rough_bias=0.02, tile_m=1.40, out_res=1024),
        "silk_azure": M("silk_azure", "cloth.silk", tint=(0.16, 0.38, 0.72), keep=0.50, rough_bias=0.02, tile_m=1.40, out_res=1024),
        "canvas": M("canvas", "cloth.canvas.sail", tint=(0.82, 0.76, 0.64), keep=0.55, rough_bias=0.10, tile_m=0.60, out_res=1024),
        "rope": M("rope", "bark.cord.braided", tint=(0.72, 0.61, 0.40), keep=0.58, rough_bias=0.12, tile_m=0.30, out_res=1024),
        "wicker": M("wicker", "reed.mat.woven", tint=(0.70, 0.56, 0.34), keep=0.60, rough_bias=0.10, tile_m=0.50, out_res=1024),
        "leather": M("leather", "leather.cuir_bouilli", tint=(0.46, 0.31, 0.20), keep=0.55, rough_bias=-0.04, tile_m=0.40, out_res=1024),
        "ember": M("ember", "ground.mushroom.glow", tint=(0.96, 0.48, 0.14), keep=0.35, rough_bias=-0.10,
                   emissive_factor=[1.75, 0.62, 0.16], tile_m=0.40, out_res=1024),
        "flame": M("flame", "ground.mushroom.glow", tint=(1.00, 0.70, 0.30), keep=0.25, rough_bias=-0.10,
                   emissive_factor=[2.20, 1.10, 0.30], tile_m=0.40, out_res=1024),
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


def _spoked_wheel_x(mb: MultiMatMeshBuilder, rim: str, hub: str, radius: float, width: float,
                    cx: float, cy: float, cz: float, n_spokes: int = 8) -> None:
    """A wheel in the YZ plane (axis X), its rims at cx +- width/2."""
    for sx in (-0.5, 0.5):
        mb.add_torus(rim, radius - 0.04, 0.04, n_maj=24, n_min=6, axis="x", offset=(cx + sx * width, cy, cz))
        for k in range(n_spokes):
            a = k * TAU / n_spokes
            mb.add_tube_between(rim, (cx + sx * width, cy, cz),
                                (cx + sx * width, cy + math.cos(a) * (radius - 0.06), cz + math.sin(a) * (radius - 0.06)),
                                0.03, 0.024, n_seg=6)
    mb.add_cylinder(hub, 0.09, 0.09, width + 0.12, n_seg=12, axis="x", center=(cx, cy, cz))


# ==============================================================================
# A. HERO SETPIECES
# ==============================================================================

def build_balloon(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "strongbow_nock_balloon_rig"
    # Base: the parts that hold the moored balloon to the pad (cleats, guy ropes, burner frame, nozzle, ladder davit)
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    cleats = [(sx * 1.9, sz * 1.9) for sx in (-1, 1) for sz in (-1, 1)]
    for cx, cz in cleats:
        st.add_cylinder("bronze", 0.11, 0.08, 0.42, n_seg=12, center=(cx, 0.21, cz))
        st.add_box("bronze", (0.34, 0.06, 0.07), (cx, 0.36, cz))
    basket_top = 1.24
    # four brass burner-frame uprights from the basket rim corners to the burner ring
    for cx, cz in [(sx * 0.68, sz * 0.68) for sx in (-1, 1) for sz in (-1, 1)]:
        st.add_tube_between("brass", (cx, basket_top, cz), (cx * 0.42, 2.55, cz * 0.42), 0.026, 0.022, n_seg=8)
    st.add_torus("brass", 0.40, 0.03, n_maj=20, n_min=6, axis="y", offset=(0.0, 2.55, 0.0))
    for k in range(4):
        a = k * TAU / 4 + TAU / 8
        st.add_tube_between("brass", (math.cos(a) * 0.38, 2.55, math.sin(a) * 0.38), (0.0, 2.58, 0.0), 0.02, 0.02, n_seg=6)
    st.add_cylinder("copper", 0.16, 0.18, 0.30, n_seg=16, center=(0.0, 2.72, 0.0))          # burner coil housing
    st.add_torus("copper", 0.12, 0.02, n_maj=14, n_min=5, axis="y", offset=(0.0, 2.80, 0.0))
    st.add_cylinder("brass", 0.07, 0.09, 0.08, n_seg=12, center=(0.0, 2.91, 0.0))           # nozzle, top at 2.95
    # davit for the boarding ladder on the basket's front (+Z) rim
    st.add_box("oak", (0.08, 0.30, 0.08), (0.0, basket_top + 0.15, 0.82))
    st.add_box("oak", (0.08, 0.07, 0.40), (0.0, basket_top + 0.27, 0.98))
    st.add_box("iron", (0.10, 0.05, 0.06), (0.0, basket_top + 0.215, 1.16))                 # hook plate, underside 1.43
    # guy ropes: cleat horns to the basket's lower corner rings (5 cm short of the ring)
    for cx, cz in cleats:
        ring = np.array([np.sign(cx) * 0.78, 0.30, np.sign(cz) * 0.78])
        a = np.array([cx, 0.36, cz])
        d = ring - a
        st.add_tube_between("rope", tuple(a), tuple(a + d * (1.0 - 0.05 / float(np.linalg.norm(d)))), 0.014, 0.014, n_seg=6)

    pad = MultiMatMeshBuilder("Mesh_MooringPad", mats)
    pad.add_box("basalt_flag", (4.6, 0.12, 4.6), (0.0, 0.06, 0.0))
    for sx in (-1, 1):
        pad.add_box("brass", (4.6, 0.04, 0.10), (0.0, 0.10, sx * 2.25))
        pad.add_box("brass", (0.10, 0.04, 4.6), (sx * 2.25, 0.10, 0.0))

    basket = MultiMatMeshBuilder("Mesh_Basket", mats)
    basket.add_box("oak", (1.56, 0.08, 1.56), (0.0, 0.16, 0.0))                              # floor on the pad
    for s in (-1, 1):
        basket.add_box("wicker", (1.56, 1.04, 0.07), (0.0, 0.70, s * 0.745))
        basket.add_box("wicker", (0.07, 1.04, 1.42), (s * 0.745, 0.70, 0.0))
    basket.add_box("leather", (1.62, 0.06, 0.10), (0.0, basket_top - 0.01, 0.75))
    basket.add_box("leather", (1.62, 0.06, 0.10), (0.0, basket_top - 0.01, -0.75))
    basket.add_box("leather", (0.10, 0.06, 1.42), (0.75, basket_top - 0.01, 0.0))
    basket.add_box("leather", (0.10, 0.06, 1.42), (-0.75, basket_top - 0.01, 0.0))
    for cx, cz in [(sx * 0.78, sz * 0.78) for sx in (-1, 1) for sz in (-1, 1)]:
        basket.add_torus("iron", 0.05, 0.012, n_maj=10, n_min=5, axis="x", offset=(cx, 0.30, cz))
    for k, cx in enumerate((-0.35, 0.35)):
        basket.add_cylinder("copper", 0.15, 0.15, 0.62, n_seg=14, center=(cx, 0.51, -0.42))      # oil tanks
        basket.add_tube_between("copper", (cx, 0.82, -0.42), (cx * 0.2, basket_top, -0.30), 0.012, 0.012, n_seg=6)

    env = MultiMatMeshBuilder("Mesh_Envelope", mats)
    profile = [(1.20, 3.45), (1.55, 4.20), (2.55, 5.20), (3.35, 6.30), (3.72, 7.50), (3.60, 8.60),
               (3.00, 9.70), (2.00, 10.60), (0.95, 11.15), (0.0, 11.30)]
    n_gores = 12
    for g in range(n_gores):
        mat = "silk_saffron" if g % 2 == 0 else "silk_azure"
        env.add_lathe(mat, profile, n_seg=4, theta0=g * TAU / n_gores, theta1=(g + 1) * TAU / n_gores)
    env.add_torus("leather", 1.22, 0.035, n_maj=28, n_min=6, axis="y", offset=(0.0, 3.43, 0.0))  # load ring
    for k in range(8):
        a = k * TAU / 8
        env.add_tube_between("rope", (math.cos(a) * 1.2, 3.43, math.sin(a) * 1.2),
                             (math.cos(a) * 0.72, basket_top + 0.02, math.sin(a) * 0.72), 0.012, 0.012, n_seg=6)
    # mooring guy lines from the envelope's equator band to the cleat horns
    for cx, cz in cleats:
        u = np.array([cx, 0.0, cz]) / math.hypot(cx, cz)
        env.add_tube_between("rope", (u[0] * 3.70, 7.30, u[2] * 3.70), (cx * 1.02, 0.40, cz * 1.02), 0.012, 0.012, n_seg=6)
    env.add_torus("brass", 3.70, 0.035, n_maj=40, n_min=6, axis="y", offset=(0.0, 7.40, 0.0))

    flame = MultiMatMeshBuilder("Mesh_BurnerFlame", mats)
    flame.add_lathe("flame", [(0.0, 0.006), (0.05, 0.006), (0.052, 0.07), (0.13, 0.26), (0.11, 0.55),
                               (0.045, 0.86), (0.0, 0.95)], n_seg=14)

    ladder = MultiMatMeshBuilder("Mesh_BoardingLadder", mats)
    ladder.add_box("iron", (0.40, 0.05, 0.05), (0.0, -0.03, 0.0))
    for sx in (-0.18, 0.18):
        ladder.add_tube_between("rope", (sx, -0.05, 0.0), (sx, -1.05, 0.0), 0.014, 0.014, n_seg=6)
    for k in range(6):
        ladder.add_cylinder("oak", 0.018, 0.018, 0.40, n_seg=8, axis="x", center=(0.0, -0.20 - k * 0.17, 0.0))
    for sx in (-0.13, 0.13):
        ladder.add_sphere("canvas", 0.08, center=(sx, -1.06, 0.03), scale_xyz=(1.0, 1.25, 0.9))   # ballast sandbags

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Mesh_MooringPad", visual=pad),
        SceneNodeSpec(name="Mesh_Basket", visual=basket),
        SceneNodeSpec(name="Mesh_Envelope", visual=env),
        SceneNodeSpec(name="Pivot_BurnerFlame", translation=(0.0, 2.955, 0.0), visual=flame),
        SceneNodeSpec(name="Pivot_BasketSway", translation=(0.0, basket_top + 0.19, 1.16), visual=ladder),
        SceneNodeSpec(name="Socket_BurnerGlow", translation=(0.0, 3.2, 0.0)),
    ] + _colliders(sid, [((1.8, 1.3, 1.8), (0.0, 0.0))]) + _ops((0.0, 0.0, 2.35)))
    return sid, root


def build_oil_pump_still(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "qiblai_oilfield_pump_and_still"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    px = -1.0   # samson post / beam fulcrum x
    for sx in (-1, 1):
        for sz in (-1, 1):
            st.add_tube_between("timber", (px + sx * 0.95, 0.06, sz * 0.80), (px + sx * 0.30, 3.93, sz * 0.30), 0.085, 0.07, n_seg=8)
    for y_b in (1.3, 2.6):
        t = y_b / 3.93
        w = 0.95 + (0.30 - 0.95) * t
        d = 0.80 + (0.30 - 0.80) * t
        st.add_box("timber", (2 * w + 0.10, 0.10, 0.10), (px, y_b, d))
        st.add_box("timber", (2 * w + 0.10, 0.10, 0.10), (px, y_b, -d))
    st.add_box("timber", (0.86, 0.14, 0.86), (px, 3.97, 0.0))          # cap block, top 4.04
    for sz in (-1, 1):
        st.add_box("bronze", (0.22, 0.23, 0.04), (px, 4.155, sz * 0.16))  # trunnion cheeks, top 4.27
    # wellhead under the horsehead
    wx = px - 2.25
    st.add_cylinder("iron", 0.16, 0.16, 0.10, n_seg=14, center=(wx, 0.05, 0.0))
    st.add_cylinder("iron", 0.12, 0.12, 0.62, n_seg=14, center=(wx, 0.41, 0.0))
    st.add_cylinder("bronze", 0.09, 0.10, 0.10, n_seg=12, center=(wx, 0.77, 0.0))     # stuffing box, top 0.82
    st.add_tube_between("iron", (wx + 0.12, 0.45, 0.0), (wx + 0.62, 0.45, 0.62), 0.04, 0.04, n_seg=8)  # flow line
    # bitumen still: brick firebox, copper vat, dome, gooseneck, condenser coil and receiver
    fx = 2.05
    st.add_box("brick", (1.60, 1.00, 1.40), (fx, 0.50, 0.0))           # front face z = 0.70
    st.add_box("slate", (1.70, 0.08, 1.50), (fx, 1.04, 0.0))
    st.add_box("iron", (0.62, 0.05, 0.04), (fx - 0.05, 0.80, 0.71))      # door lintel strap
    st.add_box("ember", (0.50, 0.07, 0.02), (fx - 0.05, 0.245, 0.715))   # ember glow under the door
    st.add_lathe("copper", [(0.0, 1.08), (0.52, 1.10), (0.62, 1.40), (0.60, 1.80), (0.50, 1.96), (0.0, 1.98)], n_seg=24,
                 offset=(fx, 0.0, 0.0))
    st.add_lathe("copper", [(0.50, 1.96), (0.40, 2.12), (0.18, 2.28), (0.0, 2.30)], n_seg=20, offset=(fx, 0.0, 0.0))
    coil_c = (fx + 0.55, -1.30)
    neck = [(fx + 0.05, 2.26, -0.05), (fx + 0.30, 2.34, -0.55), (coil_c[0], 2.05, coil_c[1] + 0.32)]
    st.add_polyline_tube("copper", neck, 0.035, n_seg=8)
    st.add_cylinder("timber", 0.06, 0.06, 1.90, n_seg=8, center=(coil_c[0], 0.95, coil_c[1]))      # coil post
    helix = [(coil_c[0] + 0.32 * math.cos(t), 2.05 - 1.45 * t / (TAU * 4.0), coil_c[1] + 0.32 * math.sin(t))
             for t in np.linspace(TAU * 0.25, TAU * 4.25, 64)]
    st.add_polyline_tube("copper", helix, 0.025, n_seg=6)
    for k in range(3):
        a = k * TAU / 3
        st.add_tube_between("timber", (coil_c[0], 0.5 + 0.6 * k, coil_c[1]),
                            (coil_c[0] + 0.30 * math.cos(a), 0.5 + 0.6 * k, coil_c[1] + 0.30 * math.sin(a)), 0.02, 0.02, n_seg=6)
    st.add_lathe("tarred", [(0.0, 0.0), (0.30, 0.02), (0.34, 0.30), (0.30, 0.52), (0.0, 0.54)], n_seg=16,
                 offset=(coil_c[0] - 0.75, 0.0, coil_c[1]))                                     # pitch receiver jar
    st.add_cylinder("pitch", 0.26, 0.26, 0.02, n_seg=16, center=(coil_c[0] - 0.75, 0.53, coil_c[1]))
    for k in range(3):                                                                           # pitch cakes stacked
        st.add_box("pitch", (0.34, 0.12, 0.24), (fx + 0.30 - k * 0.40, 0.06, 1.25 + 0.04 * k))

    slab = MultiMatMeshBuilder("Mesh_Slab", mats)
    slab.add_box("slate", (6.2, 0.10, 3.4), (0.0, 0.05, 0.0))

    beam = MultiMatMeshBuilder("Mesh_WalkingBeam", mats)
    beam.add_cylinder("iron", 0.05, 0.05, 0.40, n_seg=12, axis="z", center=(0.0, 0.0, 0.0))     # trunnion axle
    beam.add_box("iron", (0.14, 0.10, 0.16), (0.0, 0.10, 0.0))                                   # saddle strap
    beam.add_box("timber", (4.10, 0.24, 0.20), (-0.15, 0.27, 0.0))                              # beam x -2.2 .. 1.9
    for xb in (-1.6, -0.6, 0.6, 1.4):
        beam.add_box("iron", (0.05, 0.28, 0.22), (xb, 0.27, 0.0))
    beam.add_torus("timber", 0.62, 0.07, n_maj=12, n_min=6, axis="z", arc0=math.pi * 0.72, arc1=math.pi * 1.28,
                   offset=(-1.62, 0.27, 0.0))                                                     # horsehead arc
    beam.add_box("timber", (0.10, 0.80, 0.18), (-2.25, 0.05, 0.0))
    beam.add_tube_between("iron", (-2.25, -0.35, 0.0), (-2.25, -2.62, 0.0), 0.018, 0.018, n_seg=6)  # bridle & polished rod
    beam.add_box("iron", (0.12, 0.08, 0.10), (-2.25, -2.62, 0.0))
    beam.add_box("iron", (0.44, 0.52, 0.30), (1.70, -0.02, 0.0))                                # counterweight

    door = MultiMatMeshBuilder("Mesh_FireboxDoor", mats)
    door.add_cylinder("iron", 0.025, 0.025, 0.42, n_seg=8, center=(0.0, 0.0, 0.0))
    door.add_box("iron", (0.50, 0.42, 0.035), (-0.25, 0.0, -0.005))
    door.add_box("bronze", (0.06, 0.06, 0.05), (-0.42, 0.0, 0.035))

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Mesh_Slab", visual=slab),
        SceneNodeSpec(name="Pivot_WalkBeamTilt", translation=(px, 4.22, 0.0), visual=beam),
        SceneNodeSpec(name="Pivot_FireboxDoor", translation=(fx + 0.20, 0.52, 0.745), visual=door),
        SceneNodeSpec(name="Socket_EmberGlow", translation=(fx - 0.05, 0.40, 0.45)),
        SceneNodeSpec(name="PitchStillVat", translation=(fx, 1.5, 0.0)),
    ] + _colliders(sid, [((2.1, 2.4, 1.8), (px, 0.0)), ((1.8, 2.3, 1.6), (fx, 0.0)), ((1.0, 2.0, 1.0), (coil_c[0], coil_c[1]))])
      + _ops((0.4, 0.0, 1.75)))
    return sid, root


def build_moonglass_kiln(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "lightwall_moonglass_kiln"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    zc = -0.20
    st.add_box("basalt", (3.20, 0.60, 2.60), (0.0, 0.30, zc))            # basalt course y 0 .. 0.60 (footing in the plinth)
    st.add_box("alabaster", (3.00, 1.30, 2.40), (0.0, 1.25, zc))          # walls y 0.60 .. 1.90, front z = 1.00
    st.add_cylinder("alabaster", 1.30, 1.30, 2.40, n_seg=24, axis="z", center=(0.0, 1.90, zc))
    for s in (-1, 1):                                                     # basalt quoins
        st.add_box("basalt", (0.22, 1.30, 0.22), (s * 1.42, 1.25, 0.92))
    # arched furnace mouth: basalt voussoir ring, iron frame, glowing amber batch
    st.add_torus("basalt", 0.56, 0.06, n_maj=16, n_min=6, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, 1.30, 1.02))
    st.add_box("iron", (1.10, 0.05, 0.04), (0.0, 0.66, 1.02))
    st.add_quad_panel("ember", 0.90, 0.72, (0.0, 1.05, 1.004))
    # door hinge plates (2 cm off the knuckle) and a latch keeper on the far side
    st.add_box("iron", (0.05, 0.08, 0.02), (0.52, 0.80, 1.01))
    st.add_box("iron", (0.05, 0.08, 0.02), (0.52, 1.30, 1.01))
    st.add_box("iron", (0.05, 0.10, 0.04), (-0.58, 1.05, 1.02))
    # flue stub
    st.add_cylinder("alabaster", 0.26, 0.22, 0.40, n_seg=14, center=(-0.70, 2.98, zc))
    st.add_torus("bronze", 0.23, 0.02, n_maj=14, n_min=5, axis="y", offset=(-0.70, 3.18, zc))
    # counterweight sheave bracket on the right wall
    st.add_box("iron", (0.30, 0.05, 0.05), (1.62, 2.66, 0.20))
    st.add_box("iron", (0.04, 0.16, 0.10), (1.75, 2.62, 0.14))
    st.add_box("iron", (0.04, 0.16, 0.10), (1.75, 2.62, 0.26))
    st.add_cylinder("bronze", 0.06, 0.06, 0.08, n_seg=12, axis="z", center=(1.75, 2.62, 0.20))
    # blowpipe rack on the left wall
    st.add_box("oak", (0.10, 0.08, 1.60), (-1.62, 1.55, zc))
    st.add_box("oak", (0.10, 0.08, 1.60), (-1.62, 0.70, zc))
    for k in range(5):
        z = zc - 0.64 + k * 0.32
        st.add_tube_between("iron", (-1.70, 0.62, z), (-1.70, 1.95, z + 0.06), 0.014, 0.012, n_seg=6)
        st.add_cylinder("brass", 0.022, 0.03, 0.10, n_seg=8, center=(-1.70, 1.98, z + 0.06))
    # moonglass annealing bed in front-left
    bx, bz = -1.15, 1.45
    st.add_box("brick", (1.00, 0.56, 0.60), (bx, 0.58, bz))
    st.add_box("basalt_flag", (1.06, 0.05, 0.66), (bx, 0.885, bz))
    for k in range(4):
        st.add_box("moonglass", (0.62, 0.012, 0.42), (bx - 0.05 + 0.04 * k, 0.92 + k * 0.016, bz + 0.02 * k))

    plinth = MultiMatMeshBuilder("Mesh_Plinth", mats)
    plinth.add_box("basalt_flag", (4.20, 0.30, 3.00), (0.0, 0.15, 0.10))

    door = MultiMatMeshBuilder("Mesh_KilnDoor", mats)
    door.add_cylinder("iron", 0.025, 0.025, 0.74, n_seg=8, center=(0.0, 0.0, 0.0))
    door.add_box("iron", (1.04, 0.78, 0.035), (-0.54, 0.0, -0.002))
    door.add_box("basalt", (0.80, 0.56, 0.04), (-0.54, 0.0, 0.034))      # refractory facing
    door.add_box("bronze", (0.10, 0.06, 0.06), (-0.98, 0.0, 0.07))

    cw = MultiMatMeshBuilder("Mesh_DoorCounterweight", mats)
    cw.add_tube_between("rope", (0.0, 0.0, 0.0), (0.0, -0.80, 0.0), 0.012, 0.012, n_seg=6)
    cw.add_box("iron", (0.20, 0.34, 0.20), (0.0, -0.97, 0.0))

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Mesh_Plinth", visual=plinth),
        SceneNodeSpec(name="Pivot_KilnFireboxDoor", translation=(0.52, 1.05, 1.052), visual=door),
        SceneNodeSpec(name="Pivot_AnnealingCounterweightBlock", translation=(1.75, 2.555, 0.20), visual=cw),
        SceneNodeSpec(name="Slot_GlowBatch", translation=(0.0, 1.05, 0.70)),
        SceneNodeSpec(name="Socket_EmberGlow", translation=(0.0, 1.10, 1.30)),
    ] + _colliders(sid, [((4.0, 3.0, 2.8), (0.0, -0.10))]) + _ops((0.2, 0.0, 2.15)))
    return sid, root


def build_toll_gate(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "frontier_barricade_toll_gate"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    mas = MultiMatMeshBuilder("Mesh_PillarsAndLintel", mats)
    for s in (-1, 1):
        mas.add_box("basalt", (1.40, 5.60, 2.00), (s * 2.80, 2.80, 0.0))                # inner faces x = +-2.1
        for yb in (0.9, 2.4, 3.9):                                                        # log cribbing bands
            for sz in (-1.06, 1.06):
                mas.add_cylinder("timber", 0.12, 0.12, 1.66, n_seg=10, axis="x", center=(s * 2.80, yb, sz))
            for sx in (2.06, 3.54):
                mas.add_cylinder("timber", 0.12, 0.12, 2.30, n_seg=10, axis="z", center=(s * sx, yb + 0.25, 0.0))
    for zl in (-0.42, 0.42):                                                              # log lintel, underside 5.55
        mas.add_cylinder("tarred", 0.30, 0.30, 7.40, n_seg=14, axis="x", center=(0.0, 5.85, zl))
    mas.add_box("timber", (7.40, 0.14, 1.30), (0.0, 6.25, 0.0))
    for k in range(9):
        mas.add_cylinder("timber", 0.07, 0.03, 0.28, n_seg=6, center=(-3.4 + k * 0.85, 6.46, 0.0))   # spiked crest, top ~6.6
    st.add_box("iron", (0.24, 0.16, 0.24), (0.0, 5.56, 0.0))                              # chain sheave block, underside 5.48
    for s in (-1, 1):                                                                     # portcullis guide channels
        st.add_box("iron", (0.10, 5.50, 0.06), (s * 2.055, 2.75, 0.065))
        st.add_box("iron", (0.10, 5.50, 0.06), (s * 2.055, 2.75, -0.065))
    # customs boom post with fork cheeks
    bpx, bpz, bpy = 2.45, 1.60, 1.15
    st.add_cylinder("timber", 0.11, 0.12, 1.02, n_seg=10, center=(bpx, 0.51, bpz))
    for sz in (-1, 1):
        st.add_box("iron", (0.18, 0.30, 0.04), (bpx, 1.05, bpz + sz * 0.12))
    # Y-fork crutch under the boom tip
    cx = bpx - 4.15
    st.add_cylinder("timber", 0.06, 0.07, 0.40, n_seg=8, center=(cx, 0.20, bpz))
    for sz in (-1, 1):
        st.add_tube_between("timber", (cx, 0.38, bpz), (cx, 0.47, bpz + sz * 0.10), 0.03, 0.025, n_seg=6)
    # gallows bracket for the cresset on the left pillar
    st.add_box("iron", (0.06, 0.06, 0.50), (-2.80, 3.42, 1.25))
    st.add_tube_between("iron", (-2.80, 3.05, 1.02), (-2.80, 3.40, 1.40), 0.022, 0.022, n_seg=6)
    st.add_box("iron", (0.06, 0.07, 0.04), (-2.80, 3.37, 1.48))                           # hook eye, underside 3.335
    # chevaux-de-frise wings
    for s in (-1, 1):
        for k in range(3):
            x0 = s * (3.70 + k * 0.80)
            mas.add_cylinder("timber", 0.10, 0.10, 0.80, n_seg=8, axis="x", center=(x0 + s * 0.40, 0.62, 0.0))
            for j in range(4):
                a = j * math.pi / 4.0 + 0.3
                dy, dz = math.cos(a) * 0.62, math.sin(a) * 0.62
                mas.add_tube_between("timber", (x0 + s * 0.40, 0.62 - dy, -dz), (x0 + s * 0.40, 0.62 + dy, dz), 0.045, 0.03, n_seg=6)
        mas.add_cylinder("iron", 0.02, 0.02, 2.40, n_seg=6, axis="x", center=(s * 4.90, 0.62, 0.0))
    # Dalab customs table, ledger box and stool beside the boom post
    tx, tz = 4.35, 2.00
    for sx in (-1, 1):
        for sz in (-1, 1):
            st.add_box("oak", (0.07, 0.74, 0.07), (tx + sx * 0.52, 0.37, tz + sz * 0.30))
    st.add_box("oak", (1.20, 0.06, 0.72), (tx, 0.77, tz))
    st.add_box("leather", (0.36, 0.10, 0.26), (tx - 0.25, 0.85, tz - 0.05))
    st.add_box("brass", (0.20, 0.04, 0.14), (tx + 0.25, 0.82, tz + 0.05))
    st.add_lathe("bronze", [(0.0, 0.80), (0.08, 0.80), (0.10, 0.88), (0.06, 0.94), (0.0, 0.94)], n_seg=12, offset=(tx + 0.42, 0.0, tz - 0.18))
    st.add_cylinder("oak", 0.18, 0.16, 0.45, n_seg=10, center=(tx, 0.225, tz + 0.75))

    ground = MultiMatMeshBuilder("Mesh_Footings", mats)
    for s in (-1, 1):
        ground.add_box("basalt_flag", (1.80, 0.10, 2.40), (s * 2.80, 0.05, 0.0))

    gate = MultiMatMeshBuilder("Mesh_SplitPortcullis", mats)
    gate.add_tube_between("iron", (0.0, 0.07, 0.0), (0.0, -0.25, 0.0), 0.02, 0.02, n_seg=6)
    gate.add_box("iron", (0.30, 0.06, 0.06), (0.0, -0.26, 0.0))
    for k in range(13):
        x = -1.92 + k * 0.32
        gate.add_box("tarred", (0.09, 0.96, 0.09), (x, -0.78, 0.0))
        gate.add_cylinder("iron", 0.04, 0.0, 0.12, n_seg=6, center=(x, -1.32, 0.0))   # spike tips, lowest 1.38 below origin
    for yy in (-0.36, -0.78, -1.18):
        gate.add_box("tarred", (3.92, 0.08, 0.10), (0.0, yy, 0.04))
    gate.add_box("iron", (0.05, 0.96, 0.12), (0.0, -0.78, 0.0))                       # the split's centre post
    for sx in (-1.95, 1.95):
        gate.add_box("tarred", (0.06, 0.96, 0.08), (sx, -0.78, 0.0))

    boom = MultiMatMeshBuilder("Mesh_CustomsBoom", mats)
    boom.add_cylinder("iron", 0.04, 0.04, 0.30, n_seg=10, axis="z", center=(0.0, 0.0, 0.0))
    boom.add_tube_between("timber", (0.0, 0.0, 0.0), (-4.15, 0.0, 0.0), 0.075, 0.055, n_seg=10)
    boom.add_tube_between("timber", (0.0, 0.0, 0.0), (0.52, 0.0, 0.0), 0.075, 0.075, n_seg=10)
    for k in range(5):
        boom.add_cylinder("canvas" if k % 2 else "leather", 0.078, 0.078, 0.30, n_seg=10, axis="x", center=(-0.6 - k * 0.7, 0.0, 0.0))
    boom.add_box("basalt", (0.30, 0.28, 0.28), (0.55, -0.02, 0.0))

    cresset = MultiMatMeshBuilder("Mesh_Cresset", mats)
    cresset.add_torus("iron", 0.035, 0.010, n_maj=10, n_min=5, axis="x", offset=(0.0, -0.035, 0.0))
    for k in range(3):
        a = k * TAU / 3
        cresset.add_tube_between("iron", (0.0, -0.06, 0.0), (math.cos(a) * 0.18, -0.42, math.sin(a) * 0.18), 0.008, 0.008, n_seg=5)
    cresset.add_lathe("iron", [(0.06, -0.66), (0.16, -0.62), (0.21, -0.50), (0.21, -0.42)], n_seg=14)
    cresset.add_sphere("ember", 0.17, center=(0.0, -0.46, 0.0), scale_xyz=(1.0, 0.45, 1.0))

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Mesh_Footings", visual=ground),
        SceneNodeSpec(name="Mesh_PillarsAndLintel", visual=mas),
        SceneNodeSpec(name="Pivot_PortcullisPullRope", translation=(0.0, 5.48, 0.0), visual=gate),
        SceneNodeSpec(name="Pivot_GateBeamTilt", translation=(bpx, bpy, bpz), visual=boom),
        SceneNodeSpec(name="Pivot_Brazier", translation=(-2.80, 3.335, 1.48), visual=cresset),
        SceneNodeSpec(name="Socket_EmberGlow", translation=(-2.80, 2.95, 1.48)),
    ] + _colliders(sid, [((1.4, 6.6, 2.0), (2.8, 0.0)), ((1.4, 6.6, 2.0), (-2.8, 0.0)),
                         ((2.5, 1.25, 1.3), (4.9, 0.0)), ((2.5, 1.25, 1.3), (-4.9, 0.0)), ((1.2, 0.9, 0.8), (tx, tz))])
      + _ops((bpx + 0.55, 0.0, bpz + 0.75)))
    return sid, root


def build_wharf_crane(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "gihon_opal_barge_wharf_crane"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    mx, mz = 0.80, -0.40
    wx, wy, wz = -1.20, 1.95, -0.40
    st.add_box("ashlar", (0.90, 0.80, 0.90), (mx, 0.60, mz))                # mast pier y 0.2 .. 1.0
    st.add_torus("bronze", 0.30, 0.03, n_maj=20, n_min=6, axis="y", offset=(mx, 1.0, mz))
    for xs in (wx - 0.66, wx + 0.66):                                        # treadwheel A-frames
        for sz in (-1, 1):
            st.add_tube_between("oak", (xs, 0.07, wz + sz * 1.15), (xs, wy - 0.05, wz), 0.07, 0.06, n_seg=8)
        st.add_box("oak", (0.12, 0.10, 2.30), (xs, 0.25, wz))
        st.add_box("bronze", (0.16, 0.18, 0.22), (xs, wy, wz))               # axle journals
    st.add_box("oak", (1.44, 0.10, 0.12), (wx, 0.25, wz + 1.15))
    st.add_box("oak", (1.44, 0.10, 0.12), (wx, 0.25, wz - 1.15))
    # bollards and a fairlead on the quay edge
    for bx in (-1.6, 1.6):
        st.add_lathe("iron", [(0.0, 0.0), (0.13, 0.0), (0.11, 0.30), (0.15, 0.36), (0.0, 0.40)], n_seg=12, offset=(bx, 0.0, 2.1))
    st.add_box("bronze", (0.24, 0.18, 0.16), (mx, 0.09, 1.45))

    deck = MultiMatMeshBuilder("Mesh_QuayDeck", mats)
    deck.add_box("ashlar", (4.40, 0.10, 4.80), (0.0, 0.05, 0.0))
    for k in range(6):
        deck.add_box("oak", (4.40, 0.03, 0.30), (0.0, 0.115, -2.0 + k * 0.62))

    wheel = MultiMatMeshBuilder("Mesh_TreadWheel", mats)
    _spoked_wheel_x(wheel, "oak", "bronze", 1.60, 0.84, 0.0, 0.0, 0.0, n_spokes=8)
    wheel.add_cylinder("iron", 0.05, 0.05, 1.50, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    for k in range(28):
        a = k * TAU / 28
        wheel.add_box("timber", (0.84, 0.04, 0.26), (0.0, math.cos(a) * 1.54, math.sin(a) * 1.54),
                      rot=rot_x(-a))
    wheel.add_cylinder("rope", 0.20, 0.20, 0.30, n_seg=14, axis="x", center=(0.62, 0.0, 0.0))     # winding drum

    mast = MultiMatMeshBuilder("Mesh_MastAndJib", mats)
    mast.add_cylinder("bronze", 0.30, 0.30, 0.05, n_seg=18, center=(0.0, 0.025, 0.0))
    mast.add_cylinder("oak", 0.16, 0.14, 6.20, n_seg=12, center=(0.0, 3.10, 0.0))
    mast.add_cylinder("bronze", 0.17, 0.17, 0.10, n_seg=12, center=(0.0, 6.20, 0.0))
    jib_root, jib_tip = (0.0, 4.10, 0.12), (0.0, 6.35, 3.00)
    mast.add_tube_between("oak", jib_root, jib_tip, 0.12, 0.09, n_seg=10)
    mast.add_tube_between("oak", (0.0, 2.30, 0.14), (0.0, 5.10, 1.42), 0.07, 0.06, n_seg=8)
    mast.add_tube_between("iron", (0.0, 6.24, 0.10), jib_tip, 0.02, 0.02, n_seg=6)                # topping stay
    mast.add_cylinder("bronze", 0.12, 0.12, 0.10, n_seg=12, axis="x", center=(0.0, 6.35, 3.00))   # head sheave
    mast.add_tube_between("rope", (0.0, 6.23, 3.02), (0.0, 3.08, 3.02), 0.016, 0.016, n_seg=6)
    mast.add_torus("iron", 0.07, 0.016, n_maj=10, n_min=5, axis="x", offset=(0.0, 3.0, 3.02))
    mast.add_box("cedar", (0.56, 0.40, 0.46), (0.0, 2.45, 3.02))                                   # opal crate in the sling
    for sx in (-0.2, 0.2):
        mast.add_tube_between("rope", (0.0, 2.95, 3.02), (sx, 2.66, 3.02 + sx * 0.5), 0.010, 0.010, n_seg=5)

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Mesh_QuayDeck", visual=deck),
        SceneNodeSpec(name="Pivot_TreadWheel", translation=(wx, wy, wz), visual=wheel),
        SceneNodeSpec(name="Pivot_MastTurretYaw", translation=(mx, 1.0, mz), visual=mast, children=[
            SceneNodeSpec(name="Slot_CargoSling", translation=(0.0, 2.24, 3.02)),
        ]),
    ] + _colliders(sid, [((4.2, 2.6, 4.2), (0.0, -0.40))]) + _ops((-0.10, 0.0, 2.05)))
    return sid, root


def build_lapidary(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "lightwall_lapidary_wheel"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    for sx in (-0.60, 0.60):
        for sz in (-0.42, 0.42):
            st.add_box("carved", (0.07, 0.74, 0.07), (sx, 0.37, sz))
    for sz in (-0.42, 0.42):
        st.add_box("carved", (1.20, 0.06, 0.05), (0.0, 0.16, sz))
    # top boards around the lap's square hole (x 0.0 .. 0.5, z -0.25 .. 0.25)
    st.add_box("carved", (0.66, 0.04, 0.94), (-0.33, 0.76, 0.0))
    st.add_box("carved", (0.16, 0.04, 0.94), (0.58, 0.76, 0.0))
    st.add_box("carved", (0.50, 0.04, 0.22), (0.25, 0.76, 0.36))
    st.add_box("carved", (0.50, 0.04, 0.22), (0.25, 0.76, -0.36))
    st.add_box("carved", (0.50, 0.05, 0.08), (0.25, 0.45, 0.0))          # spindle step bearing bar, top 0.475
    st.add_cylinder("bronze", 0.04, 0.04, 0.03, n_seg=10, center=(0.25, 0.49, 0.0))
    for sz in (-0.42, 0.42):
        st.add_box("carved", (0.50, 0.05, 0.05), (0.25, 0.45, sz * 0.62))
    # flywheel cheeks (axis x at y 0.38) and treadle hinge block
    for xs in (-0.49, -0.21):
        st.add_box("carved", (0.04, 0.46, 0.10), (xs, 0.23, 0.0))
    st.add_box("carved", (0.42, 0.036, 0.10), (-0.35, 0.018, 0.0))
    st.add_box("carved", (0.24, 0.10, 0.08), (0.10, 0.09, -0.11))        # treadle hinge block, top 0.14
    # drip gourd on an arm over the lap
    st.add_box("carved", (0.05, 0.50, 0.05), (0.60, 1.03, -0.42))
    st.add_box("carved", (0.40, 0.04, 0.04), (0.42, 1.26, -0.42))
    st.add_box("carved", (0.04, 0.04, 0.32), (0.25, 1.26, -0.28))
    st.add_tube_between("rope", (0.25, 1.24, -0.14), (0.25, 1.15, -0.14), 0.006, 0.006, n_seg=5)
    st.add_lathe("tarred", [(0.0, 0.94), (0.05, 0.95), (0.08, 1.02), (0.05, 1.10), (0.025, 1.15), (0.0, 1.16)], n_seg=12, offset=(0.25, 0.0, -0.14))
    # opal specimen trays on the left of the top
    for k, (tx, tz) in enumerate(((-0.42, -0.22), (-0.42, 0.18), (-0.14, -0.22))):
        st.add_box("cedar", (0.22, 0.04, 0.26), (tx, 0.80, tz))
        for j in range(4):
            st.add_sphere("opal", 0.025 + 0.004 * ((j + k) % 3), center=(tx - 0.06 + 0.04 * j, 0.835, tz + (0.05 if j % 2 else -0.05)),
                          n_seg=8, n_rings=5, scale_xyz=(1.3, 0.7, 1.0))
    st.add_cylinder("oak", 0.17, 0.15, 0.48, n_seg=12, center=(0.10, 0.24, 0.62))   # operator's stool

    lap = MultiMatMeshBuilder("Mesh_LapWheel", mats)
    lap.add_cylinder("bronze", 0.02, 0.02, 0.32, n_seg=8, center=(0.0, -0.16, 0.0))
    lap.add_cylinder("grind", 0.20, 0.20, 0.03, n_seg=24, center=(0.0, 0.015, 0.0))
    lap.add_cylinder("bronze", 0.035, 0.035, 0.03, n_seg=10, center=(0.0, 0.045, 0.0))

    fly = MultiMatMeshBuilder("Mesh_Flywheel", mats)
    fly.add_cylinder("iron", 0.02, 0.02, 0.32, n_seg=8, axis="x", center=(0.0, 0.0, 0.0))
    fly.add_cylinder("oak", 0.30, 0.30, 0.08, n_seg=24, axis="x", center=(0.0, 0.0, 0.0))
    fly.add_torus("iron", 0.30, 0.012, n_maj=24, n_min=5, axis="x", offset=(0.0, 0.0, 0.0))
    fly.add_box("bronze", (0.04, 0.045, 0.045), (0.05, 0.20, 0.0))         # crank pin boss

    tread = MultiMatMeshBuilder("Mesh_Treadle", mats)
    tread.add_cylinder("iron", 0.02, 0.02, 0.26, n_seg=8, axis="x", center=(0.0, 0.0, 0.0))
    tread.add_box("oak", (0.20, 0.03, 0.42), (0.0, 0.0, 0.23))

    root = SceneNodeSpec(name=sid, visual=st, children=[
        SceneNodeSpec(name="Pivot_LapWheelShaft", translation=(0.25, 0.80, 0.0), visual=lap),
        SceneNodeSpec(name="Pivot_Flywheel", translation=(-0.35, 0.38, 0.0), visual=fly),
        SceneNodeSpec(name="Pivot_Treadle", translation=(0.10, 0.16, -0.11), visual=tread),
    ] + _colliders(sid, [((1.30, 0.80, 0.94), (0.0, 0.0))]) + _ops((0.10, 0.0, 0.75)))
    return sid, root


# ==============================================================================
# B. WORLD PROPS (static kit roots)
# ==============================================================================

def build_mint_trays(mats) -> SceneNodeSpec:
    rname = "Gihon_MintQudCountingTrays"
    m = MultiMatMeshBuilder(rname, mats)
    # cedar trestle stand (x -0.80 .. 0.30)
    for sx in (-0.72, 0.22):
        for sz in (-0.24, 0.24):
            m.add_box("cedar", (0.06, 0.40, 0.06), (sx, 0.20, sz))
    m.add_box("cedar", (1.04, 0.04, 0.58), (-0.25, 0.42, 0.0))
    # three stacked counting trays, each a cedar frame with a grid of coin stacks
    for t in range(3):
        y0 = 0.44 + t * 0.085
        ox = -0.25 + (t - 1) * 0.04
        m.add_box("cedar", (0.92, 0.015, 0.50), (ox, y0 + 0.0075, 0.0))
        for s in (-1, 1):
            m.add_box("cedar", (0.92, 0.05, 0.02), (ox, y0 + 0.025, s * 0.24))
            m.add_box("cedar", (0.02, 0.05, 0.50), (ox + s * 0.45, y0 + 0.025, 0.0))
        if t == 2:
            for i in range(8):
                for j in range(4):
                    hexes = (i + j + t) % 2 == 0
                    mat = "silver" if (i * 3 + j) % 4 else "gold"
                    h = 0.012 + 0.006 * ((i + 2 * j) % 4)
                    cx, cz = ox - 0.385 + i * 0.11, -0.165 + j * 0.11
                    if hexes:
                        m.add_cylinder(mat, 0.038, 0.038, h, n_seg=6, smooth=False, center=(cx, y0 + 0.015 + h * 0.5, cz))
                    else:
                        m.add_box(mat, (0.066, h, 0.066), (cx, y0 + 0.015 + h * 0.5, cz))
        else:
            for i in range(3):   # lower trays seen at their open ends: a row of coin stacks each
                m.add_cylinder("silver", 0.036, 0.036, 0.03, n_seg=6, smooth=False, center=(ox - 0.33 + i * 0.12, y0 + 0.03, 0.18))
    m.add_box("brass", (0.12, 0.02, 0.06), (-0.25, 0.72, 0.30))            # tally weight
    # ingot barrow (x 0.40 .. 0.80)
    bx = 0.58
    m.add_box("oak", (0.44, 0.04, 0.60), (bx, 0.38, 0.30))
    for s in (-1, 1):
        m.add_box("oak", (0.44, 0.14, 0.03), (bx, 0.47, 0.30 + s * 0.29))
        m.add_box("oak", (0.03, 0.14, 0.60), (bx + s * 0.21, 0.47, 0.30))
        m.add_tube_between("oak", (bx + s * 0.18, 0.38, 0.0), (bx + s * 0.16, 0.56, -0.52), 0.022, 0.020, n_seg=6)
        m.add_box("oak", (0.04, 0.38, 0.04), (bx + s * 0.18, 0.19, 0.10))
    m.add_torus("iron", 0.17, 0.025, n_maj=16, n_min=5, axis="x", offset=(bx, 0.196, 0.66))
    m.add_cylinder("oak", 0.15, 0.15, 0.05, n_seg=14, axis="x", center=(bx, 0.196, 0.66))
    for k in range(6):
        lay = k // 3
        m.add_box("silver" if k % 2 else "gold", (0.10, 0.045, 0.20), (bx - 0.12 + (k % 3) * 0.12, 0.42 + lay * 0.045, 0.30))
    m.add_box("iron", (0.03, 0.10, 0.03), (bx, 0.33, 0.66))                # wheel fork
    col = build_convex_box_collider((1.60, 0.90, 1.20), 0.0, -0.05, 0.10)
    return SceneNodeSpec(name=rname, visual=m, children=[SceneNodeSpec(name=f"{rname}-convcolonly", collider=col)])


def build_matchlock_rack(mats) -> SceneNodeSpec:
    rname = "Marches_MatchlockArmoryRack"
    m = MultiMatMeshBuilder(rname, mats)
    m.add_box("oak", (2.10, 0.12, 0.46), (0.0, 0.06, 0.0))                   # notched sill
    m.add_box("oak", (2.10, 0.10, 0.12), (0.0, 1.22, -0.18))                 # slotted top rail
    for s in (-1, 1):
        m.add_box("oak", (0.10, 1.40, 0.10), (s * 1.02, 0.70, -0.20))
        m.add_tube_between("oak", (s * 1.02, 0.10, 0.18), (s * 1.02, 0.90, -0.15), 0.035, 0.03, n_seg=6)
    for k in range(6):
        x = -0.75 + k * 0.30
        m.add_box("iron", (0.02, 0.10, 0.14), (x - 0.045, 1.22, -0.12))     # slot cheeks
        m.add_box("iron", (0.02, 0.10, 0.14), (x + 0.045, 1.22, -0.12))
        # matchlock: butt in the sill notch, leaning back to the rail
        lean = rot_x(-0.18)
        def P(px, py, pz):
            v = lean @ np.array([px, py, pz], dtype=np.float32)
            return (x + float(v[0]), 0.135 + float(v[1]), 0.10 + float(v[2]))
        m.add_box("carved", (0.05, 0.36, 0.11), P(0.0, 0.18, 0.0), rot=lean)            # butt stock
        m.add_box("carved", (0.04, 0.50, 0.06), P(0.0, 0.60, 0.0), rot=lean)            # fore stock
        m.add_tube_between("iron", P(0.0, 0.40, 0.035), P(0.0, 1.38, 0.035), 0.012, 0.011, n_seg=8)   # barrel
        m.add_cylinder("brass", 0.016, 0.016, 0.03, n_seg=8, center=P(0.0, 1.37, 0.035))
        m.add_tube_between("brass", P(0.03, 0.44, 0.0), P(0.03, 0.50, 0.05), 0.006, 0.006, n_seg=5)  # serpentine
        m.add_torus("rope", 0.035, 0.008, n_maj=10, n_min=4, axis="x", offset=P(0.035, 0.30, 0.0))   # coiled slow-match
    # Y-forked firing rests leaning at the ends
    for s in (-1, 1):
        base = (s * 1.12, 0.02, 0.10)
        top = (s * 1.18, 1.42, -0.12)
        m.add_tube_between("oak", base, top, 0.016, 0.014, n_seg=6)
        for d in (-1, 1):
            m.add_tube_between("iron", top, (top[0] + d * 0.06, top[1] + 0.09, top[2]), 0.008, 0.007, n_seg=5)
        m.add_cylinder("iron", 0.016, 0.004, 0.06, n_seg=6, center=(base[0], 0.03, base[2]))
    # powder flasks on pegs along the top rail's front
    for k, x in enumerate((-0.6, 0.0, 0.6)):
        m.add_cylinder("oak", 0.012, 0.012, 0.08, n_seg=6, axis="z", center=(x + 0.15, 1.14, -0.09))
        m.add_tube_between("leather", (x + 0.15, 1.14, -0.05), (x + 0.15, 1.02, -0.04), 0.005, 0.005, n_seg=4)
        m.add_lathe("leather", [(0.0, 0.84), (0.05, 0.86), (0.07, 0.92), (0.05, 0.99), (0.012, 1.02), (0.0, 1.02)], n_seg=10,
                    offset=(x + 0.15, 0.0, -0.04))
        m.add_cylinder("brass", 0.012, 0.012, 0.02, n_seg=8, center=(x + 0.15, 1.025, -0.04))
    col = build_convex_box_collider((2.20, 1.50, 0.70), 0.0, 0.0, 0.0)
    return SceneNodeSpec(name=rname, visual=m, children=[SceneNodeSpec(name=f"{rname}-convcolonly", collider=col)])


def main() -> None:
    only = set(sys.argv[1:])
    print("=== Building ASSETS-NEEDED A+B: 6 Xanadu/Frontier stations + 2 world props (1K PBR) ===")
    STATION_OUT_DIR.mkdir(parents=True, exist_ok=True)
    KIT_OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    mats = build_materials()
    builders = [build_balloon, build_oil_pump_still, build_moonglass_kiln, build_toll_gate, build_wharf_crane, build_lapidary]
    for idx, fn in enumerate(builders, 1):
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
        print(f"  [Station {idx}/{len(builders)}] {sid + '.glb':<42} | {tris:6d} tris | "
              f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | joint_gap={joint_gap * 100.0:4.1f} cm | "
              f"sweep_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:7.1f} KB")
    if only and "kit" not in only:
        return
    roots = [build_mint_trays(mats), build_matchlock_rack(mats)]
    sp_tris, sp_bytes, sp_stats = export_pbr_setpieces_glb(KIT_OUT_GLB, "xanadu_frontier_props_kit", roots, mats, SCRIPT)
    assert_glb_100pct_pbr(KIT_OUT_GLB)
    for rname, rtris, bmin, bmax in sp_stats:
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]} != 0"
        print(f"  [Prop] {rname:<36} | {rtris:6d} tris | {span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m")
    print(f"[OK] stations + {len(roots)} props ({sp_bytes / 1024.0:.0f} KB kit), 100% 1K PBR")


if __name__ == "__main__":
    main()
