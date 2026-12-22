#!/usr/bin/env python3
"""
godot/tools/build_xanadu_gold_stations.py
Deterministic 1K-PBR builder for the gold set's stations (`settlements/xanadu/GOLD-PROPS-SCOPE.md` sections 2.2, 3.1, 4.1,
5.1, 6.1 and 7.1, 2026-12-07; no mercury: the amalgamation table and the retort furnace are dropped by the owner's answers).
Written on the pattern of `build_xanadu_guild_stations.py` and `build_rift_war_stations.py`.
Output: `godot/data/stations/xanadu_gold/<sid>.glb`.

  The mine (Kold-Lod's adit camp, 2.2):
     xau_horse_whim_hoist          a yak whim: the 3 m rope drum on its upright spindle (Pivot_WhimDrum, spin_y) under the
                                   three-legged frame, the 7 m sweep, the head frame over the shaft collar with its sheave
                                   (Pivot_HeadSheave) and the yak-hide kibble on the rope (Pivot_Kibble, hoist_y)
     xau_adit_ventilation_bellows  two tall leather bellows at the adit mouth worked by a rocking beam (Pivot_BalanceBeam)
                                   on a forked post, their boards (Pivot_BellowsBoard_L/_R), the plank duct into the drift
     xau_rag_and_chain_pump        the drainage pump over a cribbed sump: the spiked chain wheel and its two cranks
                                   (Pivot_CrankWheel) and the falling strand of rag balls (Pivot_Chain)
  The mill (Kold-Lod's mill camp, 3.1):
     xau_stamp_battery_rig         THE HERO: five iron-shod wooden stamps (Pivot_Stamp_0..4, cam_stamp, out of phase) lifted
                                   by the two-armed cams of the cam shaft (Pivot_CamShaft) through their tappets, the iron
                                   mortar on its block with the dies, the screen in front and the feed chute from the ore bin
                                   behind; an overshot water wheel (Pivot_WaterWheel, spin_z) whose cog wheel drives the
                                   lantern pinion on the cam shaft at right angles, fed by its flume
     xau_arrastra                  the stone-paved pit, its centre post and four arms (Pivot_Sweep, spin_y) dragging the
                                   chained drag stones round over the ore, the mule's long sweep
  The placer (the Golden Tears' camp, 4.1):
     xau_rocker_cradle             the rocker on its sills (Pivot_Rocker) with the punched-iron hopper riding it
                                   (Pivot_Hopper; both rock_z, one phase), apron, riffles, the launder spout above
     xau_long_tom                  the long trough fed from a wadi launder, its head gate (Pivot_HeadGate) and the riddle at
                                   its foot (Pivot_RiddleShaker, slide_z) over the riffle box
  Strongwall's assay court (5.1):
     xau_crucible_tilting_furnace  the brick wind furnace (Pivot_FireboxDoor) and the crucible in its tilting cradle
                                   (Pivot_CrucibleCradle) over the row of ingot moulds
     xau_parting_still             stoneware cucurbit and glass head over the sand-bath furnace (Pivot_FireboxDoor), the
                                   receiver, the fume hood and its flue damper (Pivot_HoodDamper)
     xau_cementation_kiln          the low kiln of cementation pots (Pivot_KilnDoor) and its stoke hole (Pivot_FireboxDoor)
     xau_sultans_assay_balance_case  the precision balance in its glazed, gilt case (Pivot_BalanceBeam), the glass door
                                   (Pivot_CaseDoor), the weights in a velvet tray
  The Mint at Gihon (6.1):
     xau_mint_rolling_mill         the roll pair (Pivot_Roller_Top/_Bottom) worked by the crank wheel (Pivot_CrankWheel)
     xau_mint_blank_cutter         a fly press: the weighted fly lever on the screw (Pivot_PressLever) and the punch in its
                                   guide (Pivot_Punch) over the bolster and the strip
     xau_mint_annealing_furnace    the muffle with the blank tray on its runners (Pivot_Tray) over the fire door
                                   (Pivot_FurnaceDoor)
     xau_mint_blanching_vats       the pickle and rinse vats under a gallows, a dipping basket over each
                                   (Pivot_DipBasket_A/_B)
  Goldwork and gilding (7.1):
     xau_goldbeaters_block         the marble block in its timber frame, the packet of skins, two helve hammers striking it
                                   in turn (Pivot_Hammer, Pivot_Hammer_B), the beaters' stools
     xau_wire_draw_bench           the draw bench: draw plate in its post, the tongs on their strap (Pivot_DrawTongs) and the
                                   crank windlass (Pivot_Windlass)
     xau_gilders_roof_scaffold     a light pole scaffold for a roof finial: platform, ladder, the hoist wheel
                                   (Pivot_HoistPulley) and the size-pot bucket on its rope (Pivot_Hoist)

Invariants: every primitive textured from core/materials/library (assert_glb_100pct_pbr), min_y == 0, every station
passes audit_station_16_phases_connected, no lettering of any kind; marks are the Sultanate's eight-spoked wheel.
Usage: python3 godot/tools/build_xanadu_gold_stations.py [sid ...]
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
    periodic_fbm,
    rot_x,
    rot_y,
    rot_z,
)
from _station_joint_audit import audit_station_16_phases_connected

STATION_OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "xanadu_gold"
SCRIPT = "build_xanadu_gold_stations.py"
V3 = Tuple[float, float, float]


def build_materials() -> Dict[str, PBRMatSpec]:
    M = PBRMatSpec
    return {
        "oak": M("oak", "wood.medieval_wood", tint=(0.56, 0.43, 0.30), keep=0.58, rough_bias=0.06, tile_m=0.75, out_res=1024),
        "timber": M("timber", "wood.timber", tint=(0.66, 0.53, 0.37), keep=0.58, rough_bias=0.08, tile_m=0.85, out_res=1024),
        "beam": M("beam", "wood.beam", tint=(0.50, 0.40, 0.30), keep=0.60, rough_bias=0.08, tile_m=1.10, out_res=1024),
        "plank": M("plank", "wood.weathered_brown_planks", tint=(0.52, 0.44, 0.36), keep=0.62, rough_bias=0.08, tile_m=1.00, out_res=1024),
        "tarred": M("tarred", "wood.tarred", tint=(0.26, 0.21, 0.17), keep=0.56, rough_bias=0.04, tile_m=0.80, out_res=1024),
        "carved": M("carved", "wood.carved", tint=(0.60, 0.40, 0.25), keep=0.55, rough_bias=0.02, tile_m=0.55, out_res=1024),
        "lacquer": M("lacquer", "wood.lacquer.crimson", tint=(0.60, 0.15, 0.11), keep=0.55, rough_bias=-0.08, tile_m=0.60, out_res=1024),
        "pole": M("pole", "wood.bamboo001c", tint=(0.72, 0.62, 0.42), keep=0.58, rough_bias=0.04, tile_m=0.60, out_res=1024),
        "iron": M("iron", "metal.iron", tint=(0.29, 0.30, 0.32), keep=0.55, rough_bias=0.04, metallic=0.88, tile_m=0.55, out_res=1024),
        "iron_dark": M("iron_dark", "metal.iron.pitted", tint=(0.13, 0.12, 0.12), keep=0.50, rough_bias=0.10, metallic=0.72, tile_m=0.40, out_res=1024),
        "rust": M("rust", "metal.rust.fine", tint=(0.42, 0.24, 0.14), keep=0.60, rough_bias=0.10, metallic=0.40, tile_m=0.45, out_res=1024),
        "steel": M("steel", "metal.steel.hammered", tint=(0.60, 0.63, 0.66), keep=0.52, rough_bias=-0.06, metallic=0.92, tile_m=0.40, out_res=1024),
        "bronze": M("bronze", "metal.bronze.cast", tint=(0.70, 0.50, 0.26), keep=0.50, rough_bias=-0.04, metallic=0.92, tile_m=0.55, out_res=1024),
        "brass": M("brass", "metal.brass.burnished", tint=(0.86, 0.68, 0.30), keep=0.50, rough_bias=-0.12, metallic=0.95, tile_m=0.40, out_res=1024),
        "copper": M("copper", "metal.copper.mantra", tint=(0.78, 0.44, 0.25), keep=0.54, rough_bias=-0.06, metallic=0.93, tile_m=0.50, out_res=1024),
        "gilt": M("gilt", "metal.gilt.leaf", tint=(0.96, 0.80, 0.40), keep=0.55, rough_bias=-0.10, metallic=0.95, tile_m=0.30, out_res=1024),
        "gold": M("gold", "metal.gold", tint=(0.96, 0.77, 0.34), keep=0.50, rough_bias=-0.16, metallic=0.97, tile_m=0.20, out_res=1024),
        "goldleaf": M("goldleaf", "metal.gold.sheet.beaten", tint=(0.98, 0.82, 0.42), keep=0.55, rough_bias=-0.14, metallic=0.97, tile_m=0.25, out_res=1024),
        "lead": M("lead", "metal.lead.sheet", tint=(0.44, 0.45, 0.47), keep=0.55, rough_bias=0.02, metallic=0.70, tile_m=0.50, out_res=1024),
        "leather": M("leather", "leather.cuir_bouilli", tint=(0.42, 0.29, 0.19), keep=0.55, rough_bias=-0.02, tile_m=0.40, out_res=1024),
        "hide": M("hide", "hide.leather009", tint=(0.36, 0.26, 0.18), keep=0.58, rough_bias=0.06, tile_m=0.50, out_res=1024),
        "yak": M("yak", "fur.yak", tint=(0.30, 0.24, 0.20), keep=0.58, rough_bias=0.10, tile_m=0.40, out_res=1024),
        "felt": M("felt", "cloth.felt", tint=(0.56, 0.20, 0.15), keep=0.58, rough_bias=0.08, tile_m=0.70, out_res=1024),
        "rope": M("rope", "bark.cord.braided", tint=(0.70, 0.60, 0.40), keep=0.58, rough_bias=0.12, tile_m=0.30, out_res=1024),
        "canvas": M("canvas", "cloth.canvas", tint=(0.78, 0.72, 0.60), keep=0.55, rough_bias=0.10, tile_m=0.60, out_res=1024),
        "fleece": M("fleece", "fur.astrakhan", tint=(0.80, 0.74, 0.60), keep=0.55, rough_bias=0.10, tile_m=0.25, out_res=1024),
        "velvet": M("velvet", "cloth.velvet", tint=(0.46, 0.10, 0.12), keep=0.50, rough_bias=0.04, tile_m=0.40, out_res=1024),
        "rag": M("rag", "cloth.weave.burlap", tint=(0.56, 0.46, 0.34), keep=0.58, rough_bias=0.10, tile_m=0.40, out_res=1024),
        "stone": M("stone", "stone.fortress.block", tint=(0.48, 0.48, 0.49), keep=0.60, rough_bias=0.08, tile_m=1.00, out_res=1024),
        "fieldstone": M("fieldstone", "rock.old_stone_wall", tint=(0.52, 0.50, 0.47), keep=0.62, rough_bias=0.08, tile_m=1.20, out_res=1024),
        "granite": M("granite", "rock.granite.tor", tint=(0.56, 0.54, 0.52), keep=0.60, rough_bias=0.06, tile_m=0.90, out_res=1024),
        "flag": M("flag", "stone.flag.basalt", tint=(0.42, 0.41, 0.40), keep=0.60, rough_bias=0.06, tile_m=1.00, out_res=1024),
        "marble": M("marble", "stone.marble.ashlar", tint=(0.90, 0.88, 0.84), keep=0.58, rough_bias=-0.06, tile_m=0.90, out_res=1024),
        "brick": M("brick", "brick.buff", tint=(0.76, 0.58, 0.42), keep=0.60, rough_bias=0.08, tile_m=1.00, out_res=1024),
        "firebrick": M("firebrick", "brick.dark", tint=(0.40, 0.28, 0.22), keep=0.60, rough_bias=0.08, tile_m=0.90, out_res=1024),
        "clay": M("clay", "earth.clay.raw", tint=(0.68, 0.56, 0.44), keep=0.60, rough_bias=0.08, tile_m=0.80, out_res=1024),
        "terracotta": M("terracotta", "ceramic.terracotta.sooty", tint=(0.66, 0.40, 0.28), keep=0.58, rough_bias=0.04, tile_m=0.50, out_res=1024),
        "stoneware": M("stoneware", "ceramic.glaze", tint=(0.48, 0.38, 0.28), keep=0.55, rough_bias=-0.10, tile_m=0.40, out_res=1024),
        "glass": M("glass", "glass.clear", tint=(0.84, 0.90, 0.88), keep=0.50, rough_bias=-0.30, tile_m=0.60, out_res=1024,
                   alpha_blend=True, base_alpha=0.34),
        "ore": M("ore", "rock.quartz.vein", tint=(0.74, 0.70, 0.62), keep=0.62, rough_bias=0.04, tile_m=0.40, out_res=1024),
        "pulp": M("pulp", "ground.tailings.ore", tint=(0.52, 0.48, 0.42), keep=0.62, rough_bias=-0.06, tile_m=0.60, out_res=1024),
        "gravel": M("gravel", "ground.wadi.cobble", tint=(0.62, 0.56, 0.48), keep=0.62, rough_bias=0.04, tile_m=0.80, out_res=1024),
        "water": M("water", "ice.clear", tint=(0.20, 0.48, 0.58), keep=0.45, rough_bias=-0.42, metallic=0.06, tile_m=0.65, out_res=1024,
                   painter=lambda alb, rgh, met, ao, h: _paint_flowing_water(alb, rgh, met, ao, h)),
        "dark": M("dark", "rock.wet.dark", tint=(0.10, 0.10, 0.10), keep=0.50, rough_bias=0.0, tile_m=0.80, out_res=1024),
        "ember": M("ember", "ground.mushroom.glow", tint=(0.96, 0.48, 0.14), keep=0.35, rough_bias=-0.10,
                   emissive_factor=[1.75, 0.62, 0.16], tile_m=0.40, out_res=1024),
        "ash": M("ash", "ash.hearth", tint=(0.42, 0.40, 0.38), keep=0.60, rough_bias=0.08, tile_m=0.60, out_res=1024),
        "sand": M("sand", "ground.park_sand", tint=(0.78, 0.70, 0.54), keep=0.60, rough_bias=0.06, tile_m=0.50, out_res=1024),
        "skin": M("skin", "hide.gut", tint=(0.86, 0.78, 0.62), keep=0.55, rough_bias=-0.04, tile_m=0.30, out_res=1024),
        "pickle": M("pickle", "ground.dyeworks", tint=(0.36, 0.44, 0.34), keep=0.30, rough_bias=-0.40, tile_m=0.60, out_res=1024),
        "earth": M("earth", "earth.rammed", tint=(0.58, 0.48, 0.38), keep=0.62, rough_bias=0.10, tile_m=1.40, out_res=1024),
        "damascus": M("damascus", "metal.damascus.forged", tint=(0.82, 0.85, 0.90), keep=0.74, rough_bias=-0.04, metallic=0.96, tile_m=0.32, out_res=1024),
        "clock_bronze": M("clock_bronze", "metal.bronze.clockwork", tint=(0.88, 0.70, 0.36), keep=0.74, rough_bias=-0.06, metallic=0.94, tile_m=0.35, out_res=1024),
        "coopered_oak": M("coopered_oak", "wood.oak.coopered", tint=(0.68, 0.52, 0.36), keep=0.72, rough_bias=0.02, tile_m=0.48, out_res=1024),
        "wear_decal": M("wear_decal", "decal.workshop.wear", tint=(1.0, 1.0, 1.0), keep=0.96, wrap_repeat=False, alpha_blend=True, base_alpha=0.92, tile_m=1.20, out_res=512),
    }


# ==============================================================================
# helpers
# ==============================================================================

def _paint_flowing_water(alb: np.ndarray, rgh: np.ndarray, _met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Tileable downstream-aligned (`+U`) alpine flume current with aerated whitewater streaks and wave crests."""
    n = alb.shape[0]
    v = np.arange(n, dtype=np.float32)[:, None] / float(n)
    u = np.arange(n, dtype=np.float32)[None, :] / float(n)
    turb = periodic_fbm(n, [2, 4, 8], [0.55, 0.30, 0.15], seed=409)
    fine = periodic_fbm(n, [5, 10, 16], [0.50, 0.32, 0.18], seed=713)
    # Periodic downstream chevrons & longitudinal aerated foam ribbons (seamlessly tileable in both U and V)
    chevron = 0.5 + 0.5 * np.cos(TAU * (3.0 * u - 0.38 * np.cos(TAU * v) + 0.22 * (turb - 0.5)))
    ripples = 0.5 + 0.5 * np.cos(TAU * (7.0 * u + 2.0 * v + 0.30 * (fine - 0.5)))
    streaks = 0.5 + 0.5 * np.cos(TAU * (5.0 * v + 1.0 * u + 0.55 * (turb - 0.5)))
    edge_foam = np.power(np.cos(math.pi * (v - 0.5) * 0.0 + TAU * v), 2.0) * 0.35
    foam = np.clip((streaks ** 3.2) * (0.45 + 0.55 * fine) + 0.42 * (chevron ** 4.0) + edge_foam * fine, 0.0, 1.0)
    deep_col = np.array([0.11, 0.33, 0.43], dtype=np.float32)
    mid_col = np.array([0.24, 0.55, 0.66], dtype=np.float32)
    foam_col = np.array([0.88, 0.95, 0.99], dtype=np.float32)
    body = deep_col[None, None, :] * (1.0 - chevron[..., None]) + mid_col[None, None, :] * chevron[..., None]
    alb[:] = np.clip((0.30 * alb + 0.70 * body) * (1.0 - 0.78 * foam[..., None]) + foam_col[None, None, :] * (0.78 * foam[..., None]), 0.0, 1.0)
    rgh[:] = np.clip(0.08 + 0.28 * foam, 0.06, 0.48)
    ao[:] = np.clip(0.86 + 0.14 * foam, 0.78, 1.0)
    h[:] = (0.55 * chevron + 0.30 * ripples + 0.25 * streaks - 0.55) * 0.85


def _water_ribbon(
    mb: MultiMatMeshBuilder,
    mat: str,
    stations_xywt: List[Tuple[float, float, float, float]],
    z_c: float,
    tile_m: float = 0.65,
) -> None:
    """Build a closed 3D flowing-water ribbon along `(x, y, width_z, thick_y)` stations at `z_c`.
    `UV.x` increases monotonically downstream by arc-length `s / tile_m` so negative `uv_offset.x` scrolls downstream."""
    n = len(stations_xywt)
    assert n >= 2
    xy = np.array([(s[0], s[1]) for s in stations_xywt], dtype=np.float64)
    wz = np.array([s[2] for s in stations_xywt], dtype=np.float64)
    ty = np.array([s[3] for s in stations_xywt], dtype=np.float64)

    ds = np.linalg.norm(np.diff(xy, axis=0), axis=1)
    arc = np.concatenate([[0.0], np.cumsum(ds)])
    tang = np.zeros_like(xy)
    tang[0] = xy[1] - xy[0]
    tang[-1] = xy[-1] - xy[-2]
    if n > 2:
        tang[1:-1] = xy[2:] - xy[:-2]
    tlen = np.maximum(np.linalg.norm(tang, axis=1, keepdims=True), 1e-8)
    tang /= tlen
    # For flow toward -X (`tang.x < 0`), `(-tang.y, tang.x)` points downward; flip so `nrm2` always points outward/upward!
    nrm2 = np.column_stack([-tang[:, 1], tang[:, 0]])
    if float(nrm2[0, 1]) < 0.0:
        nrm2 = -nrm2

    pos, nrm, uv, idx = [], [], [], []
    # 4 longitudinal faces around the rectangular cross-section: top, +z bank, bottom, -z bank
    face_defs = [
        # (s0_z, s0_n, s1_z, s1_n, normal_mode, v0, v1)
        (-0.5, +0.5, +0.5, +0.5, "up", 0.0, 1.0),
        (+0.5, +0.5, +0.5, -0.5, "pz", 0.0, 0.2),
        (+0.5, -0.5, -0.5, -0.5, "dn", 1.0, 0.0),
        (-0.5, -0.5, -0.5, +0.5, "nz", 0.2, 0.0),
    ]
    for sz0, sn0, sz1, sn1, nmode, v0, v1 in face_defs:
        base = len(pos)
        for i in range(n):
            u_i = float(arc[i] / tile_m)
            cx, cy = float(xy[i, 0]), float(xy[i, 1])
            nx_i, ny_i = float(nrm2[i, 0]), float(nrm2[i, 1])
            if nmode == "up":
                fn = (nx_i, ny_i, 0.0)
            elif nmode == "dn":
                fn = (-nx_i, -ny_i, 0.0)
            elif nmode == "pz":
                fn = (0.0, 0.0, 1.0)
            else:
                fn = (0.0, 0.0, -1.0)
            p_a = (cx + sn0 * ty[i] * nx_i, cy + sn0 * ty[i] * ny_i, z_c + sz0 * wz[i])
            p_b = (cx + sn1 * ty[i] * nx_i, cy + sn1 * ty[i] * ny_i, z_c + sz1 * wz[i])
            pos.extend([p_a, p_b])
            nrm.extend([fn, fn])
            uv.extend([(u_i, v0), (u_i, v1)])
        for i in range(n - 1):
            r0 = base + 2 * i
            r1 = r0 + 2
            idx.extend([r0, r1, r1 + 1, r0, r1 + 1, r0 + 1])

    # Upstream and downstream end-caps
    for end_i, flip in ((0, -1.0), (n - 1, 1.0)):
        base = len(pos)
        cx, cy = float(xy[end_i, 0]), float(xy[end_i, 1])
        nx_i, ny_i = float(nrm2[end_i, 0]), float(nrm2[end_i, 1])
        fn = ( float(tang[end_i, 0]) * flip, float(tang[end_i, 1]) * flip, 0.0 )
        u_e = float(arc[end_i] / tile_m)
        corners = [
            (cx + 0.5 * ty[end_i] * nx_i, cy + 0.5 * ty[end_i] * ny_i, z_c - 0.5 * wz[end_i], (u_e, 0.0)),
            (cx + 0.5 * ty[end_i] * nx_i, cy + 0.5 * ty[end_i] * ny_i, z_c + 0.5 * wz[end_i], (u_e, 1.0)),
            (cx - 0.5 * ty[end_i] * nx_i, cy - 0.5 * ty[end_i] * ny_i, z_c + 0.5 * wz[end_i], (u_e + 0.05, 1.0)),
            (cx - 0.5 * ty[end_i] * nx_i, cy - 0.5 * ty[end_i] * ny_i, z_c - 0.5 * wz[end_i], (u_e + 0.05, 0.0)),
        ]
        for px, py, pz, puv in corners:
            pos.append((px, py, pz))
            nrm.append(fn)
            uv.append(puv)
        if flip < 0.0:
            idx.extend([base, base + 1, base + 2, base, base + 2, base + 3])
        else:
            idx.extend([base, base + 2, base + 1, base, base + 3, base + 2])

    mb.add_raw(
        mat,
        np.asarray(pos, dtype=np.float32),
        np.asarray(nrm, dtype=np.float32),
        np.asarray(uv, dtype=np.float32),
        np.asarray(idx, dtype=np.uint32),
    )


def _colliders(sid: str, boxes: List[Tuple[V3, float, Tuple[float, float]]]) -> List[SceneNodeSpec]:
    """Volumetric box colliders: [((sx, sy, sz), y0, (cx, cz))]."""
    out = []
    for i, (size, y0, (cx, cz)) in enumerate(boxes):
        nm = f"{sid}-convcolonly" if i == 0 else f"{sid}_{i}-convcolonly"
        out.append(SceneNodeSpec(name=nm, collider=build_convex_box_collider(size, y0, cx, cz)))
    return out


def _ops(points: List[V3], player: V3) -> List[SceneNodeSpec]:
    out = []
    for i, p in enumerate(points):
        out.append(SceneNodeSpec(name=f"Op_{i}", translation=p))
        out.append(SceneNodeSpec(name=f"Anchor_Operator_{i}", translation=p))
    out.append(SceneNodeSpec(name="Anchor_Player", translation=player))
    return out


def _beam(mb: MultiMatMeshBuilder, mat: str, p0: V3, p1: V3, w: float, h: float) -> None:
    """A squared timber from p0 to p1, w across (nearest world x) and h deep (nearest world up)."""
    a = np.asarray(p0, np.float64)
    b = np.asarray(p1, np.float64)
    d = b - a
    ln = float(np.linalg.norm(d))
    d /= ln
    ref = np.array([0.0, 1.0, 0.0]) if abs(d[1]) < 0.95 else np.array([1.0, 0.0, 0.0])
    right = np.cross(ref, d)
    right /= float(np.linalg.norm(right))
    up = np.cross(d, right)
    rot = np.column_stack([right, up, d]).astype(np.float32)
    mb.add_box(mat, (w, h, ln), tuple(0.5 * (a + b)), rot=rot)


def _wheel_mark(mb: MultiMatMeshBuilder, mat: str, c: V3, r: float, axis: str = "z", t: float = 0.004) -> None:
    """The Sultanate's eight-spoked wheel in relief on a flat face, facing +axis."""
    cx, cy, cz = c

    def P(u: float, v: float) -> V3:
        if axis == "z":
            return (cx + u, cy + v, cz)
        if axis == "x":
            return (cx, cy + v, cz + u)
        return (cx + u, cy, cz + v)

    ring = [P(r * math.cos(a), r * math.sin(a)) for a in np.linspace(0.0, TAU, 25)]
    mb.add_polyline_tube(mat, ring, t, n_seg=5)
    for k in range(8):
        a = k * TAU / 8
        mb.add_tube_between(mat, P(0.18 * r * math.cos(a), 0.18 * r * math.sin(a)), P(0.92 * r * math.cos(a), 0.92 * r * math.sin(a)),
                            t * 0.8, t * 0.8, n_seg=5)
    hub = P(0.0, 0.0)
    mb.add_sphere(mat, t * 2.4, center=hub, n_seg=8, n_rings=5)


def _crib(mb: MultiMatMeshBuilder, mat: str, cx: float, cz: float, w: float, d: float, h: float, log: float = 0.14) -> None:
    """A log crib (log-cabin square) w x d, h tall, logs of diameter `log` crossing at the corners."""
    y = log * 0.5
    k = 0
    while y < h:
        if k % 2 == 0:
            for sz in (-1, 1):
                mb.add_cylinder(mat, log * 0.5, log * 0.5, w + log, n_seg=10, axis="x", center=(cx, y, cz + sz * d * 0.5))
        else:
            for sx in (-1, 1):
                mb.add_cylinder(mat, log * 0.5, log * 0.5, d + log, n_seg=10, axis="z", center=(cx + sx * w * 0.5, y, cz))
        y += log * 0.5
        k += 1


def _bearing(mb: MultiMatMeshBuilder, c: V3, axis: str, r_shaft: float, length: float = 0.06, mat: str = "bronze") -> None:
    """A bearing bush hugging a journal (8 mm off it): dense rings so the joint audit samples the contact."""
    o = np.asarray(c, np.float32)
    for k in (-1, 1):
        mb.add_annulus(mat, r_shaft + 0.008, r_shaft + 0.040, -length * 0.5, length * 0.5, n_seg=40, axis=axis,
                       offset=tuple(o))
        break


def _prism(mb: MultiMatMeshBuilder, mat: str, poly: List[Tuple[float, float]], y0: float, y1: float) -> None:
    """A flat convex prism: polygon `poly` in (x, z), from y0 to y1."""
    P = np.asarray(poly, np.float32)
    n = len(P)
    cen = P.mean(axis=0)
    pos, nrm, uv, idx = [], [], [], []
    for y, ny in ((y1, 1.0), (y0, -1.0)):
        base = len(pos)
        pos.append((cen[0], y, cen[1]))
        nrm.append((0.0, ny, 0.0))
        uv.append((cen[0], cen[1]))
        for p in P:
            pos.append((p[0], y, p[1]))
            nrm.append((0.0, ny, 0.0))
            uv.append((p[0], p[1]))
        for i in range(n):
            idx += [base, base + 1 + i, base + 1 + (i + 1) % n]
    for i in range(n):
        a, b = P[i], P[(i + 1) % n]
        e = b - a
        out = np.array([e[1], -e[0]], np.float32)
        out /= float(np.linalg.norm(out))
        if float(np.dot(out, (a + b) * 0.5 - cen)) < 0.0:
            out = -out
        base = len(pos)
        L = float(np.linalg.norm(e))
        for (p, u) in ((a, 0.0), (b, L)):
            for (y, v) in ((y0, 0.0), (y1, y1 - y0)):
                pos.append((p[0], y, p[1]))
                nrm.append((out[0], 0.0, out[1]))
                uv.append((u, v))
        idx += [base, base + 1, base + 3, base, base + 3, base + 2]
    mb.add_raw(mat, np.asarray(pos, np.float32), np.asarray(nrm, np.float32), np.asarray(uv, np.float32),
               np.asarray(idx, np.uint32))


def _export(fn, mats) -> None:
    sid, root_spec = fn(mats)
    joint_gap, min_clr = audit_station_16_phases_connected(sid, root_spec)
    out_p = STATION_OUT_DIR / f"{sid}.glb"
    tris, nbytes, stats = export_pbr_setpieces_glb(out_p, sid, [root_spec], mats, SCRIPT)
    _, _, bmin, bmax = stats[0]
    span = bmax - bmin
    assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]} != 0"
    assert_glb_100pct_pbr(out_p)
    print(f"  {sid + '.glb':<40} | {tris:6d} tris | {span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | "
          f"joint_gap={joint_gap * 100.0:4.1f} cm | sweep_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:7.1f} KB")


# ==============================================================================
# 1. THE FIVE-STAMP BATTERY (the hero)
# ==============================================================================

STEM_X = [-0.60, -0.30, 0.0, 0.30, 0.60]
# the drop order 1-3-5-2-4: the rig spaces Pivot_Stamp_<n> round the cycle by n, so the stamp at each position carries the
# number of its turn (positions left to right hold turns 0, 3, 1, 4, 2)
STAMP_TURN = [0, 3, 1, 4, 2]
SHOE_Y = 0.80             # shoe face at rest over the dies (die tops 0.775)
CAM_Y, CAM_Z = 2.60, -0.34
CAM_R = 0.240             # outermost reach of a wiper cam arm (stays 5.0 cm clear of z=0 vertical stem)
TAPPET_Y = CAM_Y + 0.212  # tappet wearing shoe underside at rest over the 0.165 cam hub
WW_X = 2.60               # water wheel / pinion station on the cam shaft's +x end
WW_Z = -1.20
WW_R = 1.50
COG_R = 0.58
PIN_R = 0.20
WW_Y = CAM_Y - PIN_R - 0.02 - 0.044 - 0.022 - COG_R      # the cog wheel's cogs pass 4.4 cm under the pinion's staves


def _stamp(mats, turn: int) -> MultiMatMeshBuilder:
    mb = MultiMatMeshBuilder(f"Mesh_Stamp_{turn}", mats)
    mb.add_lathe("damascus", [(0.0, 0.0), (0.104, 0.0), (0.110, 0.012), (0.110, 0.19), (0.104, 0.20), (0.0, 0.20)], n_seg=22)  # hardened shoe
    mb.add_lathe("iron", [(0.0, 0.20), (0.108, 0.20), (0.110, 0.215), (0.110, 0.50), (0.090, 0.53), (0.058, 0.56), (0.0, 0.56)],
                 n_seg=22)                                                                         # boss, its taper socket
    mb.add_cylinder("oak", 0.05, 0.05, 3.75, n_seg=12, center=(0.0, 0.55 + 3.75 * 0.5, 0.0))     # the wooden stem
    for y in (0.62, 1.30, 3.00, 3.62, 4.22):
        mb.add_cylinder("iron", 0.058, 0.058, 0.05, n_seg=12, center=(0.0, y, 0.0))                # stem bands
    ty = TAPPET_Y - SHOE_Y
    mb.add_cylinder("iron", 0.064, 0.064, 0.22, n_seg=14, center=(0.0, ty + 0.10, 0.0))           # tappet collar, keyed
    mb.add_box("oak", (0.08, 0.08, 0.36), (0.0, ty + 0.12, -0.23))                                 # raised tappet neck over cam sweep
    mb.add_box("oak", (0.08, 0.08, 0.18), (0.0, ty + 0.046, -0.31))                                # rear tappet drop lug over CAM_Z
    mb.add_box("damascus", (0.084, 0.014, 0.18), (0.0, ty + 0.007, -0.31))                         # hardened Damascus wearing shoe
    mb.add_box("iron", (0.086, 0.15, 0.028), (0.0, ty + 0.08, -0.405))                             # end strap
    for z in (-0.13, -0.31):
        mb.add_cylinder("iron_dark", 0.011, 0.011, 0.10, n_seg=6, axis="x", center=(0.0, ty + 0.12, z))
    return mb


def _cam(mb: MultiMatMeshBuilder, x: float, a0: float) -> None:
    """A two-armed curved wiper cam on the cam shaft (local: the shaft along x at the origin)."""
    mb.add_cylinder("iron", 0.165, 0.165, 0.11, n_seg=18, axis="x", center=(x, 0.0, 0.0))         # cam hub
    for arm in (0, 1):
        base = a0 + arm * math.pi
        for dx in (-0.024, 0.024):
            pts = []
            for k in range(10):
                t = k / 9.0
                r = 0.140 + 0.076 * math.sin(t * math.pi * 0.5)
                a = base + 1.15 * t
                pts.append((x + dx, r * math.cos(a), r * math.sin(a)))
            mb.add_polyline_tube("iron_dark", pts, 0.022, n_seg=7)
        tip_a = base + 1.15
        mb.add_sphere("iron_dark", 0.024, center=(x, 0.216 * math.cos(tip_a), 0.216 * math.sin(tip_a)), n_seg=8, n_rings=5,
                      scale_xyz=(2.0, 1.0, 1.0))


def build_stamp_battery(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_stamp_battery_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)

    # --- the mortar block (oak baulks on a stone footing) and the battery sills
    st.add_box("fieldstone", (2.40, 0.16, 1.10), (0.0, 0.08, 0.0))
    st.add_wear_decal("wear_decal", 1.95, 0.92, center=(0.0, 0.16, 0.0))
    for z in (-0.32, 0.0, 0.32):
        st.add_box("beam", (2.10, 0.40, 0.30), (0.0, 0.36, z))                                    # block baulks, top 0.56
    for sx in (-1, 1):
        st.add_box("beam", (0.30, 0.16, 1.70), (sx * 1.05, 0.08 + 0.16, 0.0))                     # post sills
    # --- watertight manifold3d CSG cast-iron mortar box (0.56 .. 1.35: 1.60 x 0.40 well + front screen window)
    import manifold3d as m3d
    mortar_outer = m3d.Manifold.cube([1.82, 0.79, 0.66], True).translate([0.0, 0.955, 0.0])
    mortar_well = m3d.Manifold.cube([1.60, 0.70, 0.40], True).translate([0.0, 1.05, 0.0])
    screen_win = m3d.Manifold.cube([1.54, 0.30, 0.22], True).translate([0.0, 1.10, 0.26])
    st.add_manifold("iron", mortar_outer - mortar_well - screen_win, sharp_angle=48.0)
    for xx in (-0.40, 0.0, 0.40):
        st.add_box("iron", (0.045, 0.30, 0.06), (xx, 1.10, 0.24))                                  # screen frame mullions
    st.add_pierced_jali_screen("rust", width=1.54, height=0.30, thickness=0.022, frame_border=0.028, hex_pitch=0.086,
                               center=(0.0, 1.10, 0.295))                                          # true CSG pierced pulp screen
    for sx in (-1, 1):
        for sz in (-1, 1):
            st.add_cylinder("iron_dark", 0.024, 0.024, 0.08, n_seg=8, center=(sx * 0.85, 1.37, sz * 0.27))   # hold-down bolts
    for x in STEM_X:
        st.add_cylinder("damascus", 0.11, 0.11, 0.075, n_seg=20, center=(x, 0.7375, 0.0))          # hardened Damascus dies, tops 0.775
    st.add_box("pulp", (1.58, 0.05, 0.38), (0.0, 0.725, 0.0))                                     # ore and pulp round the dies
    # mortar cover planks either side of the stem slot (heads pass through |z| < 0.135)
    for sz in (-1, 1):
        st.add_box("plank", (1.82, 0.05, 0.20), (0.0, 1.375, sz * 0.235))
    # discharge apron: the pulp leaves the screen over a sloping lip
    _beam(st, "plank", (0.0, 0.94, 0.36), (0.0, 0.70, 0.86), 1.60, 0.04)
    for sx in (-1, 1):
        _beam(st, "plank", (sx * 0.81, 1.00, 0.36), (sx * 0.81, 0.76, 0.86), 0.04, 0.10)
        st.add_box("timber", (0.10, 0.62, 0.10), (sx * 0.78, 0.31, 0.84))
    st.add_box("pulp", (1.52, 0.012, 0.50), (0.0, 0.84, 0.61), rot=rot_x(math.atan2(0.24, 0.50)))

    # --- the battery frame: four posts, the cap beams, the guides
    for sx in (-1, 1):
        for z in (CAM_Z, 0.34):
            st.add_box("beam", (0.24, 5.10, 0.24), (sx * 1.05, 0.32 + 2.55, z))
        st.add_box("beam", (0.24, 0.24, 1.10), (sx * 1.05, 5.30, 0.0))                            # tie over each pair
        _beam(st, "timber", (sx * 1.05, 0.40, 0.75), (sx * 1.05, 2.10, 0.40), 0.14, 0.14)          # front struts
    for z in (CAM_Z, 0.34):
        st.add_box("beam", (2.34, 0.22, 0.24), (0.0, 5.30, z))                                    # cap beams
    for (y0, y1) in ((1.75, 1.95), (4.30, 4.50)):
        yc = 0.5 * (y0 + y1)
        for sz in (-1, 1):
            st.add_box("oak", (1.86, y1 - y0, 0.135), (0.0, yc, sz * (0.065 + 0.0675)))          # guide girts, 1.5 cm off the stems
        for i in range(len(STEM_X) + 1):
            xa = -0.93 if i == 0 else STEM_X[i - 1] + 0.065
            xb = 0.93 if i == len(STEM_X) else STEM_X[i] - 0.065
            st.add_box("oak", (xb - xa, y1 - y0, 0.13), (0.5 * (xa + xb), yc, 0.0))             # guide blocks between the stems
        for x in (-0.93, 0.93):
            for sz in (-1, 1):
                st.add_cylinder("iron_dark", 0.016, 0.016, 0.30, n_seg=6, axis="z", center=(x - 0.03 * np.sign(x), yc, 0.0))
    # cam shaft bearings: iron caps on the back posts' outer faces, OpenCASCADE B-Rep plummer block on the outer pedestal
    for sx in (-1, 1):
        st.add_box("iron", (0.04, 0.22, 0.22), (sx * 1.19, CAM_Y, CAM_Z))
        _bearing(st, (sx * 1.235, CAM_Y, CAM_Z), "x", 0.06, 0.05)
    st.add_bearing_pillow_block("clock_bronze", bore_r=0.061, width=0.24, center_h=0.09, thickness=0.12, axis="x",
                                center=(3.35, CAM_Y, CAM_Z))
    _bearing(st, (3.35, CAM_Y, CAM_Z), "x", 0.06, 0.16, mat="clock_bronze")
    st.add_box("beam", (0.20, CAM_Y - 0.09, 0.24), (3.35, 0.5 * (CAM_Y - 0.09), CAM_Z))
    st.add_box("fieldstone", (0.50, 0.14, 0.50), (3.35, 0.07, CAM_Z))

    # --- the ore bin behind and its feed chute to the mortar's lip
    bz = -1.25
    for sx in (-1, 1):
        for sz in (-1, 1):
            st.add_box("timber", (0.14, 2.50, 0.14), (sx * 0.62, 1.25, bz + sz * 0.38))
    st.add_box("plank", (1.38, 0.05, 0.90), (0.0, 1.62, bz))                                      # bin floor
    for sx in (-1, 1):
        st.add_box("plank", (0.05, 0.80, 0.90), (sx * 0.665, 2.04, bz))
    st.add_box("plank", (1.38, 0.80, 0.05), (0.0, 2.04, bz - 0.47))
    st.add_box("plank", (1.38, 0.40, 0.05), (0.0, 1.84, bz + 0.47))
    st.add_rock_boulder("ore", (0.55, 0.22, 0.36), 1.65, cx=0.0, cz=bz - 0.05, seed=11)
    for i, (dx, dz) in enumerate(((-0.40, -0.25), (0.35, 0.18), (0.10, -0.32), (-0.20, 0.22))):
        st.add_rock_boulder("ore", (0.10, 0.06, 0.09), 1.92, cx=dx, cz=bz + dz, seed=20 + i)
    # the chute: a plank trough falling from the bin's gate to the mortar's back lip
    c0, c1 = (0.0, 1.70, bz + 0.47), (0.0, 1.40, -0.36)
    _beam(st, "plank", c0, c1, 0.50, 0.04)
    for sx in (-1, 1):
        _beam(st, "plank", (sx * 0.25, c0[1] + 0.08, c0[2]), (sx * 0.25, c1[1] + 0.08, c1[2]), 0.03, 0.16)
    st.add_box("pulp", (0.44, 0.03, 0.35), (0.0, 1.50, -0.62), rot=rot_x(-math.atan2(0.30, 0.42)))
    st.add_box("iron", (0.52, 0.18, 0.03), (0.0, 1.78, bz + 0.50))                                 # the bin's sliding gate

    # --- the water wheel's pedestals (with B-Rep journal pillow blocks + bronze bush liners), the flume and the tail race
    for z in (WW_Z - 0.45, -0.15):
        st.add_box("beam", (0.24, WW_Y - 0.11, 0.16), (WW_X, 0.5 * (WW_Y - 0.11), z))
        st.add_bearing_pillow_block("iron", bore_r=0.076, width=0.26, center_h=0.11, thickness=0.14, axis="z",
                                    center=(WW_X, WW_Y, z))
        _bearing(st, (WW_X, WW_Y, z), "z", 0.075, 0.18, mat="clock_bronze")
        st.add_box("fieldstone", (0.44, 0.12, 0.40), (WW_X, 0.06, z))
    fy = WW_Y + WW_R + 0.10                                                                       # flume bottom over the crown
    fx0, fx1 = WW_X + 0.18, 5.20
    st.add_box("plank", (fx1 - fx0, 0.05, 0.52), (0.5 * (fx0 + fx1), fy + 0.025, WW_Z))
    for sz in (-1, 1):
        st.add_box("plank", (fx1 - fx0, 0.30, 0.05), (0.5 * (fx0 + fx1), fy + 0.15, WW_Z + sz * 0.285))
    flume_stations: List[Tuple[float, float, float, float]] = []
    for k in range(8):
        u_f = k / 7.0
        xf = (fx1 - 0.02) * (1.0 - u_f) + fx0 * u_f
        yf = fy + 0.172 - 0.016 * u_f
        flume_stations.append((xf, yf, 0.49, 0.026))
    # Continuous overshot cascade pitching over the lip into the upper-left buckets (>= 6.4 cm clear of WW_R sweep)
    ang0 = math.atan2((fy + 0.156) - WW_Y, fx0 - WW_X)
    r0_jet = math.hypot(fx0 - WW_X, (fy + 0.156) - WW_Y)
    ang1 = math.radians(128.0)
    r1_jet = WW_R + 0.075
    for k in range(1, 9):
        t_j = k / 8.0
        ang = ang0 + (ang1 - ang0) * t_j
        r_j = r0_jet * (1.0 - t_j) ** 1.35 + r1_jet * (1.0 - (1.0 - t_j) ** 1.35)
        flume_stations.append((WW_X + r_j * math.cos(ang), WW_Y + r_j * math.sin(ang), 0.48 - 0.04 * t_j, 0.024 - 0.005 * t_j))
    _water_ribbon(st, "water", flume_stations, WW_Z)
    for tx in (3.95, 4.95):
        for sz in (-1, 1):
            st.add_box("timber", (0.12, fy, 0.12), (tx, fy * 0.5, WW_Z + sz * 0.55))
        st.add_box("timber", (0.14, 0.12, 1.24), (tx, fy - 0.06, WW_Z))
        for sz in (-1, 1):
            _beam(st, "timber", (tx + 0.45, 0.06, WW_Z + sz * 0.55), (tx + 0.04, fy - 0.45, WW_Z + sz * 0.55), 0.08, 0.08)
    rx0, rx1 = 1.05, 4.20
    st.add_box("plank", (rx1 - rx0, 0.04, 0.80), (0.5 * (rx0 + rx1), 0.02, WW_Z))
    for sz in (-1, 1):
        st.add_box("plank", (rx1 - rx0, 0.18, 0.05), (0.5 * (rx0 + rx1), 0.09, WW_Z + sz * 0.42))
    tail_stations: List[Tuple[float, float, float, float]] = []
    for k in range(10):
        u_t = k / 9.0
        xt = (rx1 - 0.02) * (1.0 - u_t) + (rx0 + 0.02) * u_t
        swell = 0.008 * math.exp(-(((xt - (WW_X - 0.45)) / 0.55) ** 2))
        tail_stations.append((xt, 0.068 - 0.008 * u_t + swell, 0.76, 0.018))
    _water_ribbon(st, "water", tail_stations, WW_Z)

    # --- the cam shaft (Pivot_CamShaft, spin_x, at the shaft's axis)
    cam = MultiMatMeshBuilder("Mesh_CamShaft", mats)
    cam.add_cylinder("oak", 0.13, 0.13, 1.80, n_seg=20, axis="x", center=(0.0, 0.0, 0.0))
    for x in (-0.86, -0.45, -0.15, 0.15, 0.45, 0.86):
        cam.add_cylinder("iron", 0.137, 0.137, 0.035, n_seg=20, axis="x", center=(x, 0.0, 0.0))
    cam.add_cylinder("iron", 0.06, 0.06, 0.40, n_seg=12, axis="x", center=(-1.10, 0.0, 0.0))     # journals
    cam.add_cylinder("iron", 0.06, 0.06, 2.55, n_seg=12, axis="x", center=(0.90 + 1.275, 0.0, 0.0))
    for pos, x in enumerate(STEM_X):
        _cam(cam, x, 0.404 - STAMP_TURN[pos] * TAU / 10.0)
    # the lantern pinion over the cog wheel: two flanges and ten staves
    for x in (WW_X - 0.13, WW_X + 0.13):
        cam.add_cylinder("oak", 0.245, 0.245, 0.045, n_seg=24, axis="x", center=(x, 0.0, 0.0))
        cam.add_torus("iron", 0.245, 0.010, n_maj=24, n_min=5, axis="x", offset=(x, 0.0, 0.0))
    for k in range(10):
        a = k * TAU / 10
        cam.add_cylinder("oak", 0.02, 0.02, 0.26, n_seg=8, axis="x", center=(WW_X, PIN_R * math.cos(a), PIN_R * math.sin(a)))

    # --- the water wheel (Pivot_WaterWheel, spin_z at its axle), its shaft and the B-Rep backed cog wheel at the shaft's front end
    ww = MultiMatMeshBuilder("Mesh_WaterWheel", mats)
    ww.add_cylinder("iron", 0.075, 0.075, 1.40, n_seg=14, axis="z", center=(0.0, 0.0, 0.30))    # shaft, -0.40 .. 1.00 local
    ww.add_cylinder("oak", 0.20, 0.20, 0.56, n_seg=16, axis="z", center=(0.0, 0.0, 0.0))        # nave
    for sz in (-1, 1):
        ww.add_annulus("oak", WW_R - 0.20, WW_R, sz * 0.25 - 0.022, sz * 0.25 + 0.022, n_seg=40, axis="z")   # shrouds
        ww.add_torus("iron", WW_R - 0.10, 0.012, n_maj=40, n_min=4, axis="z", offset=(0.0, 0.0, sz * 0.274))
        for k in range(8):
            a = k * TAU / 8 + sz * 0.1
            ww.add_box("oak", (0.10, WW_R - 0.20, 0.07),
                       (0.5 * (WW_R - 0.04) * math.cos(a), 0.5 * (WW_R - 0.04) * math.sin(a), sz * 0.20),
                       rot=rot_z(a - math.pi * 0.5))                                              # arms
    ww.add_annulus("plank", WW_R - 0.22, WW_R - 0.18, -0.23, 0.23, n_seg=40, axis="z")           # the sole
    for k in range(28):                                                                          # buckets
        a = k * TAU / 28
        r0 = WW_R - 0.19
        p0 = (r0 * math.cos(a), r0 * math.sin(a))
        p1 = ((WW_R - 0.02) * math.cos(a + 0.10), (WW_R - 0.02) * math.sin(a + 0.10))
        cx, cy = 0.5 * (p0[0] + p1[0]), 0.5 * (p0[1] + p1[1])
        ang = math.atan2(p1[1] - p0[1], p1[0] - p0[0])
        ww.add_box("plank", (math.hypot(p1[0] - p0[0], p1[1] - p0[1]), 0.025, 0.46), (cx, cy, 0.0), rot=rot_z(ang))
    cgz = (-0.15 - 0.10) - WW_Z - 0.17                                                          # the cog wheel's face, local z
    ww.add_involute_gear("clock_bronze", n_teeth=28, module_m=0.038, thickness=0.052, bore_r=0.076, spokes=6, axis="z",
                         center=(0.0, 0.0, cgz - 0.035))
    ww.add_annulus("oak", 0.46, 0.62, cgz - 0.07, cgz, n_seg=36, axis="z")
    for k in range(30):
        a = k * TAU / 30
        ww.add_cylinder("oak", 0.022, 0.018, 0.15, n_seg=8, axis="z",
                        center=(COG_R * math.cos(a), COG_R * math.sin(a), cgz + 0.075))          # the cogs, toward the pinion

    # --- the stamps
    pivots = [SceneNodeSpec(name="Pivot_CamShaft", translation=(0.0, CAM_Y, CAM_Z), visual=cam)]
    for pos, x in enumerate(STEM_X):
        turn = STAMP_TURN[pos]
        pivots.append(SceneNodeSpec(name=f"Pivot_Stamp_{turn}", translation=(x, SHOE_Y, 0.0), visual=_stamp(mats, turn)))
    pivots.append(SceneNodeSpec(name="Pivot_WaterWheel", translation=(WW_X, WW_Y, WW_Z), visual=ww))

    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + [SceneNodeSpec(name="Socket_OreFeed", translation=(0.0, 1.70, bz + 0.47)),
                            SceneNodeSpec(name="Socket_PulpOut", translation=(0.0, 0.72, 0.86))]
                         + _colliders(sid, [((2.40, 5.45, 1.10), 0.0, (0.0, 0.0)), ((1.50, 2.50, 1.00), 0.0, (0.0, bz)),
                                            ((3.30, fy + 0.3, 0.60), 0.0, (WW_X + 0.1, WW_Z)), ((2.0, 0.4, 1.3), fy - 0.12, (4.2, WW_Z)),
                                            ((0.3, CAM_Y + 0.15, 0.3), 0.0, (3.35, CAM_Z))])
                         + _ops([(0.0, 0.0, 1.30), (-0.95, 0.0, -1.15)], (0.6, 0.0, 1.45)))
    return sid, root

# ==============================================================================
# 2. THE YAK WHIM OVER THE SHAFT
# ==============================================================================

def build_horse_whim(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_horse_whim_hoist"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    foot_y = 0.30                       # spindle foot in its step stone
    top_y = 5.55                        # the frame's head over the spindle
    drum_y0, drum_y1, drum_r = 2.00, 3.00, 1.50
    arm_y = 1.25                        # the sweep, under the legs everywhere inside 3.8 m
    leg_r = 6.0
    # the step stone and its bush, the ring the yak treads
    st.add_rock_boulder("granite", (0.42, 0.16, 0.42), 0.0, seed=5)
    st.add_cylinder("granite", 0.30, 0.32, 0.26, n_seg=16, center=(0.0, 0.13, 0.0))
    _bearing(st, (0.0, 0.27, 0.0), "y", 0.09, 0.05, mat="iron")
    st.add_annulus("earth", 3.05, 4.05, 0.0, 0.012, n_seg=48)                                    # the beaten ring
    # three raking legs to the head, and the head's bearing block
    for k, a in enumerate((math.pi * 0.5, math.pi * 7 / 6, math.pi * 11 / 6)):
        gx, gz = leg_r * math.cos(a), leg_r * math.sin(a)
        _beam(st, "beam", (gx, 0.08, gz), (0.16 * math.cos(a), top_y - 0.10, 0.16 * math.sin(a)), 0.20, 0.20)
        st.add_box("fieldstone", (0.50, 0.16, 0.50), (gx, 0.08, gz))
        # a tie half-way, hoop to hoop
        b = a + TAU / 3
        ty_ = 3.40
        tr = (0.16 + (leg_r - 0.16) * (top_y - 0.10 - ty_) / (top_y - 0.18))                  # the leg's radius at the tie
        _beam(st, "timber", (tr * math.cos(a), ty_, tr * math.sin(a)), (tr * math.cos(b), ty_, tr * math.sin(b)), 0.10, 0.10)
    st.add_cylinder("beam", 0.30, 0.30, 0.40, n_seg=12, center=(0.0, top_y, 0.0))
    st.add_cylinder("iron", 0.31, 0.31, 0.05, n_seg=16, center=(0.0, top_y - 0.16, 0.0))
    st.add_cylinder("iron", 0.31, 0.31, 0.05, n_seg=16, center=(0.0, top_y + 0.16, 0.0))
    _bearing(st, (0.0, top_y - 0.22, 0.0), "y", 0.09, 0.06, mat="iron")

    # the head frame over the shaft, 6.4 m toward -z
    zh = -6.4
    sh_y = 5.00
    sh_r = 0.61                         # its groove is 5 cm in, so the rope leaves it straight over the shaft
    zs = zh - 0.58                      # the rope's fall, the shaft's axis
    _crib(st, "beam", 0.0, zs, 1.40, 1.40, 0.56, log=0.14)
    st.add_box("dark", (1.20, 0.01, 1.20), (0.0, 0.005, zs))                                     # the shaft's mouth, dark
    for sx in (-1, 1):
        for z in (zh + 0.10, zs - 0.48):
            st.add_box("beam", (0.18, sh_y + 0.06, 0.18), (sx * 0.42, (sh_y + 0.06) * 0.5, z))
        st.add_box("beam", (0.18, 0.18, (zh + 0.10) - (zs - 0.48) + 0.18), (sx * 0.42, 4.30, 0.5 * (zh + 0.10 + zs - 0.48)))
        _beam(st, "timber", (sx * 0.42, 0.06, zh + 2.6), (sx * 0.42, sh_y - 0.30, zh + 0.18), 0.16, 0.16)   # back stays
        st.add_box("fieldstone", (0.36, 0.12, 0.36), (sx * 0.42, 0.06, zh + 2.6))
        st.add_box("iron", (0.20, 0.10, 0.24), (sx * 0.42, sh_y - 0.09, zh + 0.05))              # pedestal cap
        st.add_bearing_pillow_block("clock_bronze", bore_r=0.041, width=0.20, center_h=0.075, thickness=0.08, axis="x",
                                    center=(sx * 0.38, sh_y, zh))
    st.add_box("beam", (1.02, 0.16, 0.16), (0.0, 4.30, zs - 0.48))
    st.add_box("beam", (1.02, 0.16, 0.16), (0.0, 4.27, zh + 0.10))
    st.add_box("timber", (1.02, 0.10, 0.12), (0.0, 4.30, zs))                                    # fairlead bar
    _bearing(st, (0.0, 4.30, zs), "y", 0.02, 0.12, mat="iron")
    st.add_box("plank", (1.10, 0.05, 0.32), (0.0, 0.585, zs + 0.53))                             # the banksman's landing, clear of the kibble
    st.add_wear_decal("wear_decal", 0.96, 0.28, center=(0.0, 0.61, zs + 0.53))
    st.add_rock_boulder("ore", (0.42, 0.20, 0.36), 0.0, cx=1.35, cz=zs + 0.30, seed=31)
    st.add_rock_boulder("ore", (0.30, 0.14, 0.28), 0.0, cx=1.10, cz=zs - 0.40, seed=32)
    st.add_box("timber", (0.10, 1.30, 0.10), (-1.10, 0.65, zs + 0.70))                           # the tally post
    for i in range(6):
        st.add_box("oak", (0.02, 0.012, 0.11), (-1.04, 0.95 + i * 0.05, zs + 0.70))

    # the drum's rope, drum to sheave: a 3-strand catenary that meets the groove at its tangent, then lies in the groove over the
    # crown to where the kibble's rope falls. Its own node, so the audit lets it touch the sheave.
    rd = MultiMatMeshBuilder("Mesh_DrumRope", mats)
    p0 = np.array([0.0, 2.55, -drum_r - 0.05])
    g_r = sh_r - 0.05 + 0.021                                                                    # the rope's centre in the groove
    dy, dz = float(p0[1]) - sh_y, float(p0[2]) - zh
    a_t = math.atan2(dy, dz) + math.acos(g_r / math.hypot(dy, dz))                               # the tangent on the crown's side
    arc = [(0.0, sh_y + g_r * math.sin(a), zh + g_r * math.cos(a)) for a in np.linspace(a_t, math.pi, 15)]
    rd.add_catenary_cable("rope", tuple(p0), arc[0], radius=0.020, slack_ratio=1.0008, strands=3)
    for q0, q1 in zip(arc, arc[1:]):
        rd.add_tube_between("rope", q0, q1, 0.020, 0.020, n_seg=8)

    # --- the drum and its sweep (Pivot_WhimDrum, spin_y at the spindle's foot)
    dr = MultiMatMeshBuilder("Mesh_WhimDrum", mats)
    dr.add_cylinder("oak", 0.09, 0.09, top_y - 0.20 - foot_y + 0.05, n_seg=12,
                    center=(0.0, 0.5 * (top_y - 0.20 - foot_y) - 0.025, 0.0))
    for y in (drum_y0 - foot_y, drum_y1 - foot_y):
        dr.add_annulus("oak", drum_r - 0.14, drum_r + 0.10, y - 0.05, y + 0.05, n_seg=40, axis="y")     # flange rings
        for k in range(8):
            a = k * TAU / 8
            dr.add_box("beam", (0.12, 0.12, drum_r - 0.16), (0.5 * (drum_r - 0.06) * math.cos(a), y, 0.5 * (drum_r - 0.06) * math.sin(a)),
                       rot=rot_y(math.pi * 0.5 - a))
    for k in range(24):                                                                          # staves
        a = k * TAU / 24
        dr.add_box("coopered_oak", (0.20, drum_y1 - drum_y0 - 0.10, 0.04),
                   (drum_r * 0.97 * math.cos(a), 0.5 * (drum_y0 + drum_y1) - foot_y, drum_r * 0.97 * math.sin(a)), rot=rot_y(math.pi * 0.5 - a))
    for i in range(5):                                                                           # the rope wound on
        dr.add_torus("rope", drum_r + 0.02, 0.020, n_maj=48, n_min=6, offset=(0.0, 2.30 + i * 0.045 - foot_y, 0.0))
    for y in (drum_y0 - foot_y + 0.12, drum_y1 - foot_y - 0.12):
        dr.add_torus("iron", drum_r + 0.005, 0.010, n_maj=48, n_min=4, offset=(0.0, y, 0.0))
    ay = arm_y - foot_y
    for sgn in (-1, 1):
        L = 3.80 if sgn > 0 else 1.60
        dr.add_box("beam", (0.18, 0.18, L), (0.0, ay, sgn * L * 0.5))                             # the sweep and its counter-arm
        _beam(dr, "timber", (0.0, ay + 0.06, sgn * (L - 0.3 if sgn > 0 else L - 0.1)), (0.0, drum_y0 - foot_y - 0.05, sgn * (drum_r - 0.30)),
              0.10, 0.10)                                                                         # brace up to the drum
    dr.add_box("iron", (0.22, 0.22, 0.24), (0.0, ay, 0.0))                                       # arm's iron socket on the spindle
    dr.add_ratchet_wheel("clock_bronze", n_teeth=16, outer_r=0.23, inner_r=0.185, thickness=0.034, bore_r=0.09, axis="y",
                         center=(0.0, ay + 0.22, 0.0))
    # the yak's yoke at the sweep's end, its pad of yak hide
    dr.add_box("oak", (0.90, 0.10, 0.12), (0.0, ay - 0.08, 3.70))
    dr.add_box("yak", (0.40, 0.05, 0.14), (0.0, ay - 0.15, 3.70))
    for sx in (-1, 1):
        dr.add_tube_between("rope", (sx * 0.42, ay - 0.10, 3.70), (sx * 0.38, ay - 0.45, 3.85), 0.012, 0.012, n_seg=6)

    # --- the head sheave (spin_x) and the kibble (hoist_y)
    shv = MultiMatMeshBuilder("Mesh_HeadSheave", mats)
    shv.add_cylinder("iron", 0.04, 0.04, 0.80, n_seg=10, axis="x")
    shv.add_lathe("oak", [(0.0, -0.07), (sh_r, -0.07), (sh_r, -0.045), (sh_r - 0.05, -0.02), (sh_r - 0.05, 0.02), (sh_r, 0.045),
                          (sh_r, 0.07), (0.0, 0.07)], n_seg=36, axis="x")
    for sx in (-1, 1):
        shv.add_torus("iron", sh_r - 0.005, 0.008, n_maj=36, n_min=4, axis="x", offset=(sx * 0.07, 0.0, 0.0))
    for k in range(6):
        a = k * TAU / 6
        shv.add_cylinder("iron_dark", 0.012, 0.012, 0.15, n_seg=6, axis="x", center=(0.0, 0.32 * math.cos(a), 0.32 * math.sin(a)))
    kb = MultiMatMeshBuilder("Mesh_Kibble", mats)
    k_bot = 0.92
    kb.add_lathe("hide", [(0.0, 0.0), (0.24, 0.0), (0.29, 0.10), (0.31, 0.45), (0.30, 0.62), (0.27, 0.62), (0.27, 0.06), (0.0, 0.06)],
                 n_seg=20)
    for y in (0.12, 0.35, 0.58):
        kb.add_torus("iron", 0.30 + (0.005 if y > 0.2 else -0.01), 0.010, n_maj=24, n_min=4, offset=(0.0, y, 0.0))
    kb.add_rock_boulder("ore", (0.24, 0.10, 0.24), 0.48, seed=33)
    kb.add_torus("iron", 0.30, 0.012, n_maj=20, n_min=4, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, 0.62, 0.0))    # the bail
    kb.add_tube_between("iron", (0.0, 0.92, 0.0), (0.0, 0.99, 0.0), 0.016, 0.016, n_seg=6)
    kb.add_torus("iron", 0.03, 0.008, n_maj=10, n_min=4, axis="z", offset=(0.0, 1.02, 0.0))
    # the rope's fall is its own node, hung from the sheave: the rig pays it out as the kibble goes down the shaft (LONG_HOISTS)
    rp = MultiMatMeshBuilder("Mesh_KibbleRope", mats)
    rp.add_tube_between("rope", (0.0, 0.0, 0.0), (0.0, k_bot + 1.05 - sh_y, 0.0), 0.020, 0.020, n_seg=8)

    pivots = [SceneNodeSpec(name="Pivot_WhimDrum", translation=(0.0, foot_y, 0.0), visual=dr),
              SceneNodeSpec(name="Pivot_HeadSheave", translation=(0.0, sh_y, zh), visual=shv),
              SceneNodeSpec(name="Pivot_Kibble", translation=(0.0, k_bot, zs), visual=kb),
              SceneNodeSpec(name="Rope_Kibble", translation=(0.0, sh_y, zs), visual=rp),
              SceneNodeSpec(name="Rope_Drum", visual=rd)]
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + [SceneNodeSpec(name="Socket_Draught", translation=(0.0, 0.0, 3.70))]
                         + _colliders(sid, [((0.9, top_y + 0.2, 0.9), 0.0, (0.0, 0.0)), ((3.2, 1.2, 3.2), drum_y0 - 0.05, (0.0, 0.0)),
                                            ((1.6, 0.6, 1.6), 0.0, (0.0, zs)), ((1.1, sh_y + 0.4, 0.3), 0.0, (0.0, zh + 0.10)),
                                            ((1.1, 4.4, 0.3), 0.0, (0.0, zs - 0.48))])
                         + _ops([(0.0, 0.0, 4.30), (0.95, 0.0, zs + 0.95)], (1.6, 0.0, zs + 1.4)))
    return sid, root


# ==============================================================================
# 3. THE ADIT BELLOWS
# ==============================================================================

def build_adit_bellows(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_adit_ventilation_bellows"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    BX = 0.45                     # bellows centre lines at x = +-BX
    hz, fz = -0.70, 0.60          # hinge (back) and front of the boards
    yb = 1.00                     # board top at rest
    hw = 0.28                     # half width of a board
    beam_y, beam_z = 2.20, 0.35
    for sx in (-1, 1):
        cx = sx * BX
        # the stand: two trestles and the bottom board
        for z in (-0.45, 0.35):
            st.add_box("timber", (0.70, 0.10, 0.12), (cx, 0.40, z))
            for dx in (-0.28, 0.28):
                _beam(st, "timber", (cx + dx * 1.15, 0.045, z), (cx + dx, 0.36, z), 0.08, 0.08)
        st.add_box("oak", (2 * hw + 0.06, 0.05, fz - hz + 0.06), (cx, 0.475, 0.5 * (hz + fz)))
        # the lower leather sleeve, the inner of the two
        lw = hw - 0.040
        z0, z1 = hz + 0.12, fz - 0.062
        yl0, yl1 = 0.50, 0.80
        for ddx in (-lw, lw):
            st.add_box("hide", (0.012, yl1 - yl0, z1 - z0), (cx + ddx, 0.5 * (yl0 + yl1), 0.5 * (z0 + z1)))
        st.add_box("hide", (2 * lw, yl1 - yl0, 0.012), (cx, 0.5 * (yl0 + yl1), z1))
        st.add_box("hide", (2 * lw, yl1 - yl0, 0.012), (cx, 0.5 * (yl0 + yl1), z0))
        for y in (0.58, 0.68):
            st.add_box("leather", (2 * lw + 0.016, 0.018, 0.016), (cx, y, z1 + 0.006))
        # the nozzle block at the back and the iron nozzle into the manifold
        st.add_box("oak", (0.30, 0.50, 0.14), (cx, 0.75, hz - 0.08))
        st.add_tube_between("iron", (cx, 0.72, hz - 0.15), (cx, 0.72, -1.05), 0.05, 0.035, n_seg=12)
        # the hinge pins either side of the board's knuckles
        for ddx in (-hw - 0.03, hw + 0.03):
            st.add_cylinder("iron", 0.016, 0.016, 0.05, n_seg=8, axis="x", center=(cx + ddx, yb, hz))
            st.add_box("iron", (0.03, 0.22, 0.05), (cx + ddx, yb - 0.11, hz))
    # the manifold and the plank duct into the drift (-z), through a timber set at the adit's mouth
    st.add_box("plank", (1.20, 0.30, 0.24), (0.0, 0.72, -1.17))
    st.add_box("plank", (0.26, 0.26, 2.60), (0.0, 0.72, -2.59))
    for z in (-1.6, -2.4, -3.2):
        st.add_box("iron", (0.28, 0.28, 0.03), (0.0, 0.72, z))
    for sx in (-1, 1):
        st.add_box("beam", (0.24, 2.30, 0.24), (sx * 0.95, 1.15, -3.00))                          # the set's legs
        st.add_rock_boulder("fieldstone", (0.80, 0.50, 0.62), 0.0, cx=sx * 1.62, cz=-3.05, seed=40 + sx)
    st.add_box("beam", (2.40, 0.26, 0.28), (0.0, 2.43, -3.00))                                     # the cap
    st.add_box("dark", (1.66, 2.30, 0.02), (0.0, 1.15, -3.20))                                    # the drift's dark
    st.add_box("plank", (1.66, 0.04, 0.60), (0.0, 2.58, -3.10))                                   # lagging over the cap
    # the forked post the beam rocks on, and its stirrups' guide
    st.add_box("beam", (0.14, beam_y - 0.06, 0.14), (0.0, 0.5 * (beam_y - 0.06), beam_z))
    st.add_box("fieldstone", (0.40, 0.12, 0.40), (0.0, 0.06, beam_z))
    for sz in (-1, 1):
        st.add_box("iron", (0.14, 0.26, 0.03), (0.0, beam_y + 0.02, beam_z + sz * 0.075))       # fork cheeks
    _bearing(st, (0.0, beam_y, beam_z + 0.11), "z", 0.025, 0.04, mat="iron")
    _beam(st, "timber", (0.0, 0.10, beam_z + 0.70), (0.0, 1.30, beam_z + 0.07), 0.10, 0.10)        # a stay

    # --- the rocking beam (Pivot_BalanceBeam, lever_osc_z about its pin)
    bm = MultiMatMeshBuilder("Mesh_BalanceBeam", mats)
    bm.add_box("oak", (2.50, 0.12, 0.10), (0.0, 0.0, 0.0))
    bm.add_cylinder("iron", 0.025, 0.025, 0.30, n_seg=8, axis="z", center=(0.0, 0.0, 0.0))
    for sx in (-1, 1):
        bm.add_box("iron", (0.05, 0.13, 0.11), (sx * BX, 0.0, 0.0))
        bm.add_tube_between("iron", (sx * BX, -0.06, 0.0), (sx * BX, 1.78 - beam_y, 0.0), 0.015, 0.015, n_seg=8)   # the rods
        bm.add_sphere("iron", 0.022, center=(sx * BX, 1.78 - beam_y, 0.0), n_seg=8, n_rings=5)
        bm.add_tube_between("oak", (sx * 1.20, 0.0, -0.28), (sx * 1.20, 0.0, 0.28), 0.028, 0.028, n_seg=10)   # hand grips
        bm.add_box("iron", (0.06, 0.13, 0.11), (sx * 1.20, 0.0, 0.0))
        bm.add_sphere("lead", 0.07, center=(sx * 0.80, 0.10, 0.0), n_seg=12, n_rings=7)          # the lead weights

    pivots = [SceneNodeSpec(name="Pivot_BalanceBeam", translation=(0.0, beam_y, beam_z), visual=bm)]
    for sx, nm in ((-1, "Pivot_BellowsBoard_L"), (1, "Pivot_BellowsBoard_R")):
        bd = MultiMatMeshBuilder(f"Mesh_{nm[6:]}", mats)
        L = fz - hz
        bd.add_box("oak", (2 * hw, 0.05, L), (0.0, -0.025, L * 0.5))
        for z in (0.15, L - 0.10):
            bd.add_box("iron", (2 * hw + 0.01, 0.012, 0.04), (0.0, 0.006, z))
        bd.add_cylinder("iron", 0.02, 0.02, 2 * hw + 0.04, n_seg=8, axis="x", center=(0.0, 0.0, 0.0))    # the knuckle
        # the upper leather sleeve, the outer, telescoping over the lower
        uw = hw
        zz0, zz1 = 0.06, L
        for ddx in (-uw, uw):
            bd.add_box("hide", (0.012, 0.30, zz1 - zz0), (ddx, -0.20, 0.5 * (zz0 + zz1)))
        bd.add_box("hide", (2 * uw, 0.30, 0.012), (0.0, -0.20, zz1))
        bd.add_box("leather", (2 * uw + 0.016, 0.02, 0.016), (0.0, -0.30, zz1 + 0.006))
        # the stirrup on the board's front: a forked upright the beam's rod rides in
        hz_on = beam_z - hz
        bd.add_box("oak", (0.08, 0.60, 0.08), (0.0, 0.30, hz_on))
        bd.add_box("iron", (0.30, 0.03, 0.06), (0.0, 0.62 - 0.0, hz_on))                        # the crotch bar, 1.62
        for ddx in (-0.125, 0.125):
            bd.add_box("iron", (0.03, 0.36, 0.05), (ddx, 0.62 + 0.18 + 0.0, hz_on))             # the tines, 1.62 .. 1.98
        pivots.append(SceneNodeSpec(name=nm, translation=(sx * BX, yb, hz), visual=bd))
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + _colliders(sid, [((2.0, 1.0, 1.5), 0.0, (0.0, -0.05)), ((0.3, 1.0, 2.8), 0.22, (0.0, -2.4)),
                                            ((0.3, 2.2, 0.3), 0.0, (0.0, beam_z))])
                         + _ops([(1.55, 0.0, 0.35), (-1.55, 0.0, 0.35)], (1.9, 0.0, 1.0)))
    return sid, root


# ==============================================================================
# 4. THE RAG-AND-CHAIN PUMP
# ==============================================================================

def build_rag_chain_pump(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_rag_and_chain_pump"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    ax_y = 1.40
    wr = 0.42
    _crib(st, "beam", 0.0, 0.0, 1.20, 1.20, 0.56, log=0.14)
    st.add_box("dark", (1.06, 0.01, 1.06), (0.0, 0.005, 0.0))
    st.add_box("water", (1.04, 0.01, 1.04), (0.0, 0.30, 0.0))                                    # the sump's water
    st.add_wear_decal("wear_decal", 0.88, 0.88, center=(0.0, 0.305, 0.0))
    # the coopered bored-log pipe on the wheel's +z side and its head box, the trough to the drain
    st.add_cylinder("coopered_oak", 0.10, 0.10, 0.90, n_seg=16, center=(0.0, 0.47, wr))
    for y in (0.20, 0.55, 0.85):
        st.add_torus("iron", 0.10, 0.010, n_maj=16, n_min=4, offset=(0.0, y, wr))
    st.add_box("plank", (0.30, 0.18, 0.30), (0.0, 0.83, wr))
    st.add_box("water", (0.22, 0.01, 0.22), (0.0, 0.915, wr))
    _beam(st, "plank", (0.0, 0.86, wr + 0.15), (0.0, 0.70, 1.40), 0.20, 0.03)
    for sx in (-1, 1):
        _beam(st, "plank", (sx * 0.10, 0.90, wr + 0.15), (sx * 0.10, 0.74, 1.40), 0.02, 0.08)
    st.add_box("water", (0.16, 0.01, 0.80), (0.0, 0.81, 0.98), rot=rot_x(math.atan2(0.16, 0.98)))
    st.add_box("timber", (0.10, 0.70, 0.10), (0.0, 0.35, 1.36))
    # the frame: two posts on the crib, OpenCASCADE B-Rep journal pillow blocks, braces
    for sx in (-1, 1):
        st.add_box("beam", (0.12, ax_y - 0.06 - 0.42, 0.14), (sx * 0.36, 0.42 + 0.5 * (ax_y - 0.06 - 0.42), 0.0))
        st.add_bearing_pillow_block("clock_bronze", bore_r=0.031, width=0.14, center_h=0.06, thickness=0.08, axis="x",
                                    center=(sx * 0.36, ax_y, 0.0))
        for sz in (-1, 1):
            _beam(st, "timber", (sx * 0.36, 0.56, sz * 0.62), (sx * 0.36, 1.05, sz * 0.07), 0.08, 0.08)
    # the chain's guide roller at the falling strand's top, on a bracket
    gy, gz = 1.00, -0.44
    st.add_cylinder("oak", 0.05, 0.05, 0.14, n_seg=12, axis="x", center=(0.0, gy, gz))
    st.add_box("iron", (0.30, 0.03, 0.03), (0.0, gy, gz))
    for sx in (-1, 1):
        st.add_box("timber", (0.05, 0.05, 0.44), (sx * 0.20, gy, gz * 0.5))
        st.add_box("timber", (0.05, 0.05, 0.05), (sx * 0.12, gy, gz))
    for sx in (-1, 1):
        st.add_box("timber", (0.16, 0.05, 0.05), (sx * 0.28, gy, 0.0))
    # a mended spare rag ball and a coil of chain on the crib
    st.add_sphere("rag", 0.06, center=(0.52, 0.62, 0.62), n_seg=10, n_rings=6)
    st.add_torus("iron_dark", 0.12, 0.012, n_maj=16, n_min=4, offset=(-0.50, 0.575, 0.66))

    # --- the chain wheel, B-Rep anti-rollback ratchet wheel, and cranks (Pivot_CrankWheel, spin_x on its axle)
    wh = MultiMatMeshBuilder("Mesh_CrankWheel", mats)
    wh.add_cylinder("iron", 0.03, 0.03, 1.40, n_seg=10, axis="x")
    wh.add_cylinder("oak", 0.09, 0.09, 0.20, n_seg=14, axis="x")
    wh.add_ratchet_wheel("clock_bronze", n_teeth=14, outer_r=0.155, inner_r=0.122, thickness=0.026, bore_r=0.03, axis="x",
                         center=(0.21, 0.0, 0.0))
    wh.add_annulus("oak", wr - 0.07, wr - 0.01, -0.06, 0.06, n_seg=32, axis="x")
    for k in range(8):
        a = k * TAU / 8
        wh.add_box("oak", (0.06, wr - 0.12, 0.05), (0.0, 0.5 * (wr - 0.02) * math.cos(a), 0.5 * (wr - 0.02) * math.sin(a)),
                   rot=rot_x(-a))
    for k in range(12):                                                                          # the spikes that take the chain
        a = k * TAU / 12
        for dx in (-0.035, 0.035):
            wh.add_tube_between("iron", (dx, (wr - 0.02) * math.cos(a), (wr - 0.02) * math.sin(a)),
                                (dx, (wr + 0.05) * math.cos(a), (wr + 0.05) * math.sin(a)), 0.008, 0.004, n_seg=5)
    wh.add_torus("iron_dark", wr + 0.02, 0.008, n_maj=48, n_min=4, axis="x")                     # the chain on the wheel
    for k in range(10):
        a = k * TAU / 10 + 0.15
        wh.add_sphere("rag", 0.055, center=(0.0, (wr + 0.02) * math.cos(a), (wr + 0.02) * math.sin(a)), n_seg=10, n_rings=6)
    for sx in (-1, 1):                                                                           # the cranks, opposed
        ca = 0.0 if sx > 0 else math.pi
        hx = sx * 0.68
        wh.add_box("iron", (0.03, 0.06, 0.36), (hx, 0.0, 0.0), rot=rot_x(-ca) @ np.eye(3, dtype=np.float32))
        tip = (hx, 0.0, 0.32 * (1 if sx > 0 else -1))
        wh.add_box("iron", (0.03, 0.05, 0.05), (hx, 0.0, 0.0))
        wh.add_tube_between("oak", (hx + sx * 0.015, tip[1], tip[2]), (hx + sx * 0.24, tip[1], tip[2]), 0.022, 0.022, n_seg=10)
    # --- the falling strand of rag balls (Pivot_Chain, hoist_y), its top under the guide roller
    ch = MultiMatMeshBuilder("Mesh_Chain", mats)
    top = gy - 0.10
    ch.add_tube_between("iron_dark", (0.0, 0.20 - top, 0.0), (0.0, 0.0, 0.0), 0.008, 0.008, n_seg=6)
    for k in range(5):
        ch.add_sphere("rag", 0.052, center=(0.0, -0.08 - k * 0.15, 0.0), n_seg=10, n_rings=6)
    pivots = [SceneNodeSpec(name="Pivot_CrankWheel", translation=(0.0, ax_y, 0.0), visual=wh),
              SceneNodeSpec(name="Pivot_Chain", translation=(0.0, top, gz), visual=ch)]
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + _colliders(sid, [((1.40, 0.56, 1.40), 0.0, (0.0, 0.0)), ((0.90, 1.0, 0.3), 0.56, (0.0, 0.0)),
                                            ((0.3, 0.9, 0.9), 0.0, (0.0, 1.0))])
                         + _ops([(1.05, 0.0, 0.0), (-1.05, 0.0, 0.0)], (1.3, 0.0, 0.8)))
    return sid, root


# ==============================================================================
# 5. THE ARRASTRA
# ==============================================================================

def build_arrastra(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_arrastra"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    R = 2.0
    arm_y = 1.00
    st.add_cylinder("flag", R, R, 0.10, n_seg=40, center=(0.0, 0.05, 0.0))                       # the paved floor
    for k in range(14):                                                                          # paving joints
        a = k * TAU / 14
        st.add_box("dark", (0.012, 0.004, R - 0.35), (0.5 * (R + 0.35) * math.cos(a), 0.101, 0.5 * (R + 0.35) * math.sin(a)),
                   rot=rot_y(math.pi * 0.5 - a))
    st.add_annulus("pulp", 0.36, R - 0.04, 0.10, 0.14, n_seg=40)                                 # the ore being ground
    for k in range(28):                                                                          # the dry-stone wall round the pit
        a = k * TAU / 28
        st.add_box("fieldstone", (0.38, 0.50 - 0.04 * (k % 3), 0.48), ((R + 0.20) * math.cos(a), 0.25, (R + 0.20) * math.sin(a)),
                   rot=rot_y(math.pi * 0.5 - a))
    st.add_cylinder("granite", 0.30, 0.32, 0.18, n_seg=16, center=(0.0, 0.09, 0.0))             # the footstep stone
    _bearing(st, (0.0, 0.20, 0.0), "y", 0.09, 0.05, mat="iron")
    for i, (a, r) in enumerate(((0.3, 1.78), (1.7, 1.82), (2.9, 1.75), (4.4, 1.80), (5.6, 0.62), (2.2, 0.55))):
        st.add_rock_boulder("ore", (0.10, 0.05, 0.08), 0.13, cx=r * math.cos(a), cz=r * math.sin(a), seed=50 + i)
    for i, (x, z) in enumerate(((2.9, 1.0), (3.1, 1.5), (2.7, 1.4))):                             # ore waiting by the wall
        st.add_rock_boulder("ore", (0.32, 0.18, 0.28), 0.0, cx=x, cz=z, seed=60 + i)
    st.add_annulus("earth", 3.10, 3.90, 0.0, 0.012, n_seg=48)                                    # the mule's ring

    sw = MultiMatMeshBuilder("Mesh_Sweep", mats)
    sw.add_cylinder("oak", 0.09, 0.09, 1.80, n_seg=12, center=(0.0, 0.05, 0.0))                  # the post, 0.15 .. 1.95
    sw.add_box("iron", (0.22, 0.20, 0.22), (0.0, 0.0, 0.0))
    for k in range(4):                                                                           # four arms over the pit
        a = k * TAU / 4
        L = 1.70 if k else 3.60
        sw.add_box("beam", (0.14, 0.14, L), (0.5 * L * math.cos(a), 0.0, 0.5 * L * math.sin(a)), rot=rot_y(math.pi * 0.5 - a))
        _beam(sw, "timber", (0.0, 0.85, 0.0), (0.95 * math.cos(a), 0.07, 0.95 * math.sin(a)), 0.06, 0.06)   # head ties
        # the drag stone hung under each arm on two chains
        rr = 1.20
        sx_, sz_ = rr * math.cos(a), rr * math.sin(a)
        sw.add_rock_boulder("granite", (0.26, 0.15, 0.20), 0.165 - arm_y, cx=sx_, cz=sz_, seed=70 + k,
                            rot=rot_y(math.pi * 0.5 - a))
        for dd in (-0.16, 0.16):
            px, pz = (rr + dd) * math.cos(a), (rr + dd) * math.sin(a)
            sw.add_tube_between("iron_dark", (px, 0.43 - arm_y, pz), (px, -0.07, pz), 0.010, 0.010, n_seg=5)
            sw.add_torus("iron", 0.03, 0.008, n_maj=10, n_min=4, axis="x", offset=(px, 0.44 - arm_y, pz), rot=rot_y(math.pi * 0.5 - a))
    sw.add_box("oak", (0.90, 0.10, 0.12), (0.0, -0.10, 3.45))                                     # the mule's swingletree
    for sx in (-1, 1):
        sw.add_tube_between("rope", (sx * 0.42, -0.12, 3.45), (sx * 0.35, -0.40, 3.70), 0.012, 0.012, n_seg=6)
    # the water launder over the wall, its head gate sliding in the gate box (the pit is kept just wet)
    lx, lz = -(R + 0.10), -0.9
    _beam(st, "plank", (lx - 1.4, 0.92, lz), (lx + 0.55, 0.74, lz), 0.22, 0.03)
    for sz in (-1, 1):
        _beam(st, "plank", (lx - 1.4, 0.97, lz + sz * 0.11), (lx + 0.55, 0.79, lz + sz * 0.11), 0.10, 0.02)
    st.add_box("water", (1.9, 0.01, 0.18), (lx - 0.42, 0.85, lz), rot=rot_z(math.atan2(0.18, 1.95)))
    for x in (lx - 1.2, lx - 0.30):
        st.add_box("timber", (0.10, 0.80, 0.10), (x, 0.40, lz + 0.18))
    gx = lx - 0.70
    gy0 = 0.90 - 0.07 * 0.70 / 1.95 * 1.0 + 0.0
    for sz in (-1, 1):
        st.add_box("timber", (0.10, 0.50, 0.05), (gx, gy0 + 0.20, lz + sz * 0.165))              # the gate's grooved posts
    st.add_box("timber", (0.10, 0.06, 0.38), (gx, gy0 + 0.48, lz))
    gt = MultiMatMeshBuilder("Mesh_HeadGate", mats)
    gt.add_box("plank", (0.04, 0.26, 0.22), (0.0, 0.13, 0.0))
    gt.add_tube_between("oak", (0.0, 0.26, 0.0), (0.0, 0.40, 0.0), 0.016, 0.016, n_seg=8)
    gt.add_tube_between("oak", (0.0, 0.40, -0.06), (0.0, 0.40, 0.06), 0.018, 0.018, n_seg=8)
    root = SceneNodeSpec(name=sid, visual=st, children=[SceneNodeSpec(name="Pivot_Sweep", translation=(0.0, arm_y, 0.0), visual=sw),
                                                         SceneNodeSpec(name="Pivot_HeadGate", translation=(gx, gy0 + 0.035, lz), visual=gt),
                                                         SceneNodeSpec(name="Socket_Draught", translation=(0.0, 0.0, 3.50))]
                         + _colliders(sid, [((4.9, 0.55, 4.9), 0.0, (0.0, 0.0))])
                         + _ops([(0.0, 0.0, 3.30)], (1.0, 0.0, 4.2)))
    return sid, root


# ==============================================================================
# 6. THE ROCKER (the Golden Tears' placer camp)
# ==============================================================================

def build_rocker_cradle(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_rocker_cradle"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    yc = 0.50                     # the rocking axis (along z)
    rr = yc - 0.10 - 0.025 - 0.035   # rockers' centre radius: their underside 2.5 cm over the sills
    for z in (-0.33, 0.33):
        st.add_box("beam", (0.80, 0.10, 0.12), (0.0, 0.05, z))                                    # the sills, levelled on stones
        for sx in (-1, 1):
            st.add_rock_boulder("gravel", (0.08, 0.04, 0.07), 0.0, cx=sx * 0.44, cz=z, seed=80 + int(sx > 0))
    st.add_box("gravel", (1.40, 0.03, 1.60), (0.0, 0.015, 0.10))                                 # the washed gravel bed
    st.add_rock_boulder("gravel", (0.45, 0.14, 0.35), 0.0, cx=-0.80, cz=-0.55, seed=83)          # the pay gravel heap
    st.add_rock_boulder("gravel", (0.30, 0.07, 0.40), 0.0, cx=0.10, cz=1.00, seed=84)             # the tailings at the foot
    # the launder spout at the hopper's back: a trough on posts from the ditch behind, its lip 2.5 cm behind the hopper's
    # back wall (the rocking never moves the hopper along z) and just over its rim, so the water falls in
    sp_y = 0.765
    hz0 = -0.46                   # the hopper's back wall (z)
    se = -0.485                   # the spout's end
    _beam(st, "plank", (0.0, sp_y + 0.10, -1.80), (0.0, sp_y + 0.0125, se), 0.14, 0.025)
    for sx in (-1, 1):
        _beam(st, "plank", (sx * 0.07, sp_y + 0.14, -1.80), (sx * 0.07, sp_y + 0.0525, se), 0.015, 0.07)
    st.add_box("water", (0.11, 0.008, 1.28), (0.0, sp_y + 0.06, -1.15), rot=rot_x(math.atan2(0.09, 1.3)))
    st.add_cylinder("iron", 0.010, 0.010, 0.14, n_seg=48, axis="x", center=(0.0, sp_y + 0.01, se - 0.010))   # the spout's iron lip
    st.add_box("timber", (0.10, sp_y - 0.02, 0.10), (0.0, 0.5 * (sp_y - 0.02), -0.95))
    st.add_box("timber", (0.10, sp_y + 0.08, 0.10), (0.0, 0.5 * (sp_y + 0.08), -1.75))
    # a dipper and the clean-up pan by the rocker
    st.add_lathe("iron", [(0.0, 0.0), (0.12, 0.0), (0.20, 0.07), (0.19, 0.075), (0.11, 0.008), (0.0, 0.008)], n_seg=20,
                 offset=(0.62, 0.0, 0.55))
    st.add_cylinder("hide", 0.10, 0.12, 0.20, n_seg=14, center=(-0.60, 0.10, 0.45))

    rk = MultiMatMeshBuilder("Mesh_Rocker", mats)
    by0 = 0.27 - yc               # the box's floor at the back, local
    # the box: sides, the tail open at +z, sloping floor
    L, hw = 1.00, 0.25
    rk.add_box("plank", (2 * hw, 0.025, L), (0.0, by0 - 0.05, 0.0), rot=rot_x(-0.06))
    for sx in (-1, 1):
        _prism(rk, "plank", [(sx * hw - 0.012, -0.5 * L), (sx * hw + 0.012, -0.5 * L), (sx * hw + 0.012, 0.5 * L), (sx * hw - 0.012, 0.5 * L)],
               by0 - 0.10, 0.25)
        rk.add_box("iron", (0.03, 0.03, L + 0.02), (sx * (hw + 0.012), 0.24, 0.0))
    rk.add_box("plank", (2 * hw + 0.024, 0.30, 0.025), (0.0, 0.05, -0.5 * L))                   # the head, low under the spout
    for z in (0.05, 0.22, 0.38):                                                                 # riffles
        rk.add_box("oak", (2 * hw - 0.01, 0.035, 0.03), (0.0, by0 - 0.02 - z * 0.06, z))
    rk.add_box("pulp", (2 * hw - 0.02, 0.012, 0.42), (0.0, by0 - 0.045, 0.24), rot=rot_x(-0.06))
    # the canvas apron under the hopper
    rk.add_box("canvas", (2 * hw - 0.02, 0.01, 0.48), (0.0, by0 + 0.10, -0.24), rot=rot_x(0.18))
    for sx in (-1, 1):
        rk.add_box("oak", (0.02, 0.03, 0.48), (sx * (hw - 0.02), by0 + 0.10, -0.24), rot=rot_x(0.18))
    # the rockers, arcs about the axis
    for z in (-0.33, 0.33):
        pts = [(rr * math.sin(t), -rr * math.cos(t), z) for t in np.linspace(-0.62, 0.62, 13)]
        rk.add_polyline_tube("beam", pts, 0.035, n_seg=8)
        rk.add_box("beam", (2 * rr * math.sin(0.62), 0.06, 0.07), (0.0, -rr * math.cos(0.62) + 0.03, z))
    # the handle: an upright on the +x side with its grip
    rk.add_box("oak", (0.05, 0.55, 0.06), (hw + 0.04, 0.45, -0.10))
    rk.add_tube_between("oak", (hw + 0.04, 0.72, -0.24), (hw + 0.04, 0.72, 0.04), 0.022, 0.022, n_seg=10)

    hp = MultiMatMeshBuilder("Mesh_Hopper", mats)
    hw2 = 0.20
    hzc = hz0 + 0.24
    hp.add_box("rust", (2 * hw2, 0.012, 0.46), (0.0, -0.02, hzc))                                # the punched iron bottom
    for i in range(6):
        for j in range(6):
            hp.add_cylinder("dark", 0.008, 0.008, 0.003, n_seg=6, center=(-0.15 + i * 0.06, -0.0125, hzc - 0.15 + j * 0.06))
    for sx in (-1, 1):
        hp.add_box("plank", (0.02, 0.27, 0.48), (sx * hw2, 0.115, hzc))
    for zz in (hz0 + 0.01, hz0 + 0.47):
        hp.add_box("plank", (2 * hw2 + 0.02, 0.27, 0.02), (0.0, 0.115, zz))
    hp.add_rock_boulder("gravel", (0.17, 0.06, 0.18), -0.01, cx=0.0, cz=hzc, seed=85)
    for sx in (-1, 1):
        hp.add_box("iron", (0.03, 0.03, 0.50), (sx * hw2, 0.24, hzc))
    pivots = [SceneNodeSpec(name="Pivot_Rocker", translation=(0.0, yc, 0.0), visual=rk),
              SceneNodeSpec(name="Pivot_Hopper", translation=(0.0, yc, 0.0), visual=hp)]
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + _colliders(sid, [((0.70, 0.80, 1.10), 0.0, (0.0, 0.0)), ((0.2, 0.9, 1.3), 0.0, (0.0, -1.2))])
                         + _ops([(0.85, 0.0, -0.10)], (1.2, 0.0, 0.5)))
    return sid, root


# ==============================================================================
# 7. THE LONG TOM
# ==============================================================================

def build_long_tom(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_long_tom"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    z0, z1 = -1.80, 1.50          # head and foot of the tom
    y0, y1 = 0.78, 0.52           # its floor at the head and the foot
    hw = 0.24

    def fy(z: float) -> float:
        return y0 + (y1 - y0) * (z - z0) / (z1 - z0)

    _beam(st, "plank", (0.0, y0, z0), (0.0, y1, z1), 2 * hw, 0.03)
    for sx in (-1, 1):
        _beam(st, "plank", (sx * (hw + 0.012), y0 + 0.13, z0), (sx * (hw + 0.012), y1 + 0.13, z1), 0.025, 0.28)
    st.add_box("plank", (2 * hw + 0.05, 0.30, 0.03), (0.0, y0 + 0.13, z0 - 0.015))
    st.add_box("gravel", (2 * hw - 0.02, 0.012, 1.0), (0.0, fy(-1.2) + 0.03, -1.2), rot=rot_x(math.atan2(y0 - y1, z1 - z0)))
    st.add_box("water", (2 * hw - 0.02, 0.008, z1 - z0 - 0.1), (0.0, fy(0.5 * (z0 + z1)) + 0.05, 0.5 * (z0 + z1)),
               rot=rot_x(math.atan2(y0 - y1, z1 - z0)))
    for z in (-1.4, -0.2, 1.0):                                                                   # trestles
        for sx in (-1, 1):
            _beam(st, "timber", (sx * 0.42, 0.04, z), (sx * (hw + 0.04), fy(z) - 0.03, z), 0.07, 0.07)
        st.add_box("timber", (0.70, 0.06, 0.08), (0.0, fy(z) - 0.05, z))
        for sx in (-1, 1):
            st.add_box("iron", (0.012, 0.18, 0.06), (sx * (hw + 0.03), fy(z) + 0.05, z))
    # the riffle box under the foot and the riddle's runners
    rz = z1 + 0.30
    ry = y1 - 0.10                # the riddle's seat
    st.add_box("plank", (0.70, 0.03, 0.80), (0.0, 0.18, rz + 0.25))
    for sx in (-1, 1):
        st.add_box("plank", (0.03, 0.16, 0.80), (sx * 0.35, 0.25, rz + 0.25))
    st.add_box("plank", (0.70, 0.16, 0.03), (0.0, 0.25, rz + 0.65))
    for i in range(5):
        st.add_box("oak", (0.66, 0.03, 0.03), (0.0, 0.21, rz - 0.05 + i * 0.15))
    st.add_box("pulp", (0.64, 0.01, 0.74), (0.0, 0.20, rz + 0.25))
    for sx in (-1, 1):
        st.add_box("iron", (0.03, 0.03, 0.80), (sx * 0.30, ry - 0.015, rz + 0.05))                 # runners
        st.add_box("timber", (0.05, ry - 0.03, 0.05), (sx * 0.30, 0.5 * (ry - 0.03), rz - 0.30))
        st.add_box("timber", (0.05, ry - 0.03, 0.05), (sx * 0.30, 0.5 * (ry - 0.03), rz + 0.42))
    # the launder from the wadi ditch, its gate box, the gravel heap and a shovel
    lz = z0 - 0.10
    _beam(st, "plank", (0.0, y0 + 0.40, lz - 2.0), (0.0, y0 + 0.24, lz), 0.22, 0.025)
    for sx in (-1, 1):
        _beam(st, "plank", (sx * 0.12, y0 + 0.45, lz - 2.0), (sx * 0.12, y0 + 0.29, lz), 0.02, 0.10)
    st.add_box("water", (0.20, 0.008, 1.95), (0.0, y0 + 0.36, lz - 1.0), rot=rot_x(math.atan2(0.16, 2.0)))
    for z in (lz - 1.6, lz - 0.6):
        st.add_box("timber", (0.08, y0 + 0.30, 0.08), (0.18, 0.5 * (y0 + 0.30), z))
    gz = lz - 0.40
    gfy = y0 + 0.24 + 0.16 * 0.40 / 2.0 + 0.0125
    for sx in (-1, 1):
        st.add_box("timber", (0.05, 0.42, 0.10), (sx * 0.165, gfy + 0.17, gz))
    st.add_box("timber", (0.38, 0.05, 0.10), (0.0, gfy + 0.40, gz))
    st.add_rock_boulder("gravel", (0.50, 0.22, 0.45), 0.0, cx=-0.85, cz=-1.30, seed=90)
    st.add_tube_between("oak", (-0.62, 0.20, -1.10), (-0.40, 1.15, -0.95), 0.018, 0.018, n_seg=8)
    st.add_box("iron", (0.20, 0.012, 0.24), (-0.64, 0.14, -1.11), rot=rot_x(0.4))

    gt = MultiMatMeshBuilder("Mesh_HeadGate", mats)
    gt.add_box("plank", (0.17, 0.24, 0.03), (0.0, 0.12, 0.0))
    gt.add_tube_between("oak", (0.0, 0.24, 0.0), (0.0, 0.42, 0.0), 0.016, 0.016, n_seg=8)
    gt.add_tube_between("oak", (-0.07, 0.42, 0.0), (0.07, 0.42, 0.0), 0.018, 0.018, n_seg=8)
    rd = MultiMatMeshBuilder("Mesh_Riddle", mats)
    rd.add_box("rust", (0.58, 0.010, 0.56), (0.0, 0.005, 0.0))
    for i in range(8):
        for j in range(8):
            rd.add_cylinder("dark", 0.011, 0.011, 0.003, n_seg=6, center=(-0.245 + i * 0.07, 0.011, -0.245 + j * 0.07))
    for sx in (-1, 1):
        rd.add_box("iron", (0.02, 0.06, 0.58), (sx * 0.29, 0.03, 0.0))
    rd.add_box("iron", (0.60, 0.06, 0.02), (0.0, 0.03, 0.29))
    rd.add_tube_between("iron", (0.30, 0.04, 0.10), (0.55, 0.06, 0.10), 0.012, 0.012, n_seg=6)    # the shaking handle
    rd.add_tube_between("oak", (0.55, 0.06, 0.10), (0.72, 0.07, 0.10), 0.02, 0.02, n_seg=8)
    rd.add_rock_boulder("gravel", (0.14, 0.035, 0.12), 0.01, cx=-0.08, cz=-0.10, seed=91)
    pivots = [SceneNodeSpec(name="Pivot_HeadGate", translation=(0.0, gfy + 0.05, gz), visual=gt),
              SceneNodeSpec(name="Pivot_RiddleShaker", translation=(0.0, ry, rz + 0.05), visual=rd)]
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + _colliders(sid, [((0.60, 0.95, z1 - z0), 0.0, (0.0, 0.5 * (z0 + z1))), ((0.75, 0.5, 0.9), 0.0, (0.0, rz + 0.25)),
                                            ((0.3, 1.2, 2.0), 0.0, (0.0, lz - 1.0))])
                         + _ops([(0.0, 0.0, rz + 0.95), (-0.75, 0.0, -0.85)], (0.9, 0.0, rz + 0.9)))
    return sid, root


# ==============================================================================
# shared: a brick furnace body with a stoke hole, and a hinged fire door (door_osc_y)
# ==============================================================================

def _brick_block_with_hole(st: MultiMatMeshBuilder, cx: float, cz: float, w: float, d: float, h: float,
                           hole: Tuple[float, float, float, float], mat: str = "brick", depth: float = 0.30) -> None:
    """A brick block w x d x h on the ground at (cx, cz) with a hole in its front (+z) face:
    hole = (x0, x1, y0, y1) in world x and y; the hole's back is a sooty recess `depth` deep with embers."""
    x0, x1, y0, y1 = hole
    fz = cz + d * 0.5
    st.add_box(mat, (w, h, d - depth), (cx, h * 0.5, cz - depth * 0.5))                         # the body behind the recess
    st.add_box(mat, (x0 - (cx - w * 0.5), h, depth), (0.5 * (cx - w * 0.5 + x0), h * 0.5, fz - depth * 0.5))
    st.add_box(mat, ((cx + w * 0.5) - x1, h, depth), (0.5 * (x1 + cx + w * 0.5), h * 0.5, fz - depth * 0.5))
    st.add_box(mat, (x1 - x0, y0, depth), (0.5 * (x0 + x1), y0 * 0.5, fz - depth * 0.5))
    st.add_box(mat, (x1 - x0, h - y1, depth), (0.5 * (x0 + x1), 0.5 * (y1 + h), fz - depth * 0.5))
    st.add_box("ash", (x1 - x0, y1 - y0, 0.02), (0.5 * (x0 + x1), 0.5 * (y0 + y1), fz - depth + 0.01))


def _fire_door(mats, name: str, w: float, h: float, mat: str = "iron") -> MultiMatMeshBuilder:
    """A door hung on its +x edge (the pivot at the hinge line), the leaf toward -x, swinging out to +z."""
    dm = MultiMatMeshBuilder(name, mats)
    dm.add_box(mat, (w, h, 0.025), (-w * 0.5 - 0.02, 0.0, 0.0))
    for y in (-h * 0.32, h * 0.32):
        dm.add_box("iron_dark", (w + 0.02, 0.035, 0.012), (-w * 0.5 - 0.01, y, 0.018))          # the straps
        dm.add_cylinder("iron_dark", 0.016, 0.016, 0.06, n_seg=10, center=(0.0, y, 0.0))         # the knuckles
    dm.add_box("iron_dark", (0.04, 0.10, 0.025), (-w + 0.02, 0.0, 0.03))
    dm.add_tube_between("iron", (-w + 0.02, -0.04, 0.05), (-w + 0.02, 0.04, 0.05), 0.010, 0.010, n_seg=6)   # the handle
    for i in range(3):
        dm.add_sphere("iron_dark", 0.009, center=(-w * 0.5 - 0.02 + (i - 1) * w * 0.3, -h * 0.32, 0.026), n_seg=6, n_rings=4)
    return dm


def _door_pins(st: MultiMatMeshBuilder, x: float, z: float, ys: List[float]) -> None:
    for y in ys:
        st.add_cylinder("iron", 0.010, 0.010, 0.13, n_seg=24, center=(x, y, z))
        st.add_box("iron", (0.06, 0.03, 0.02), (x + 0.03, y + 0.05, z - 0.02))


# ==============================================================================
# 8. STRONGWALL: THE TILTING CRUCIBLE FURNACE
# ==============================================================================

def build_crucible_furnace(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_crucible_tilting_furnace"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("flag", (2.60, 0.04, 1.80), (0.0, 0.02, 0.0))
    # the wind furnace at -x: brick, the fire hole on top under its lid, the stoke hole at the front, the flue behind
    fx, fw, fd, fh = -0.70, 0.90, 0.90, 1.00
    hole = (fx - 0.16, fx + 0.16, 0.14, 0.42)
    _brick_block_with_hole(st, fx, 0.0, fw, fd, fh, hole, mat="brick")
    st.add_box("firebrick", (fw + 0.04, 0.06, fd + 0.04), (fx, fh + 0.03, 0.0))
    st.add_cylinder("ember", 0.17, 0.17, 0.02, n_seg=20, center=(fx, fh + 0.065, 0.05))            # the fire hole's glow
    st.add_box("iron", (0.42, 0.03, 0.42), (fx + 0.05, fh + 0.08, -0.18), rot=rot_x(-0.25))       # the lid, pushed back
    st.add_box("brick", (0.40, 1.60, 0.40), (fx, fh + 0.80 + 0.06, -0.30))                       # the flue
    st.add_box("firebrick", (0.46, 0.08, 0.46), (fx, fh + 1.70, -0.30))
    st.add_sphere("ember", 0.10, center=(fx, 0.22, 0.20), n_seg=10, n_rings=6, scale_xyz=(1.4, 0.6, 1.0))
    # the pouring cradle at +x: two posts with trunnion bearings, the mould table under the lip
    ax_y, cx = 0.98, 0.55
    for sx in (-1, 1):
        st.add_box("oak", (0.12, ax_y + 0.08, 0.14), (cx + sx * 0.32, 0.5 * (ax_y + 0.08), 0.0))
        st.add_box("iron", (0.13, 0.03, 0.16), (cx + sx * 0.32, ax_y + 0.09, 0.0))
        _bearing(st, (cx + sx * 0.30, ax_y, 0.0), "x", 0.025, 0.07, mat="iron")
        st.add_box("iron", (0.05, 0.05, 0.40), (cx + sx * 0.32, 0.06, 0.0))
    st.add_box("iron", (0.80, 0.04, 0.36), (cx, 0.52, 0.42))                                    # the mould table's iron top
    for sx in (-1, 1):
        for sz in (-1, 1):
            st.add_box("iron", (0.04, 0.50, 0.04), (cx + sx * 0.36, 0.25, 0.42 + sz * 0.15))
    for i in range(5):                                                                           # the ingot moulds, one filled
        mx = cx - 0.28 + i * 0.14
        st.add_box("iron_dark", (0.10, 0.045, 0.22), (mx, 0.5625, 0.42))
        st.add_box("dark", (0.07, 0.006, 0.17), (mx, 0.585, 0.42))
        if i == 0:
            st.add_box("gold", (0.065, 0.012, 0.165), (mx, 0.587, 0.42))
            _wheel_mark(st, "gold", (mx, 0.594, 0.42), 0.022, axis="y", t=0.0018)
    # tongs and the ash rake by the furnace, a charcoal basket
    st.add_tube_between("iron", (fx + 0.55, 0.05, 0.58), (fx + 0.45, 0.95, 0.47), 0.010, 0.010, n_seg=6)
    st.add_tube_between("iron", (fx + 0.60, 0.05, 0.58), (fx + 0.47, 0.95, 0.47), 0.010, 0.010, n_seg=6)
    st.add_lathe("rag", [(0.0, 0.0), (0.18, 0.0), (0.22, 0.30), (0.0, 0.30)], n_seg=14, offset=(-1.40, 0.04, 0.55))
    st.add_rock_boulder("dark", (0.18, 0.06, 0.18), 0.30, cx=-1.40, cz=0.55, seed=100)

    cr = MultiMatMeshBuilder("Mesh_CrucibleCradle", mats)
    cr.add_cylinder("iron", 0.025, 0.025, 0.66, n_seg=10, axis="x")                              # the trunnion bar
    cr.add_torus("iron", 0.135, 0.014, n_maj=20, n_min=5, offset=(0.0, 0.0, 0.0))                # the ring
    for sx in (-1, 1):
        cr.add_box("iron", (0.13, 0.03, 0.03), (sx * 0.20, 0.0, 0.0))
        cr.add_tube_between("iron", (sx * 0.13, -0.01, 0.0), (sx * 0.02, -0.17, 0.0), 0.012, 0.012, n_seg=6)   # the cradle's bails
    cr.add_lathe("terracotta", [(0.0, -0.18), (0.07, -0.18), (0.10, -0.14), (0.12, -0.02), (0.125, 0.08), (0.11, 0.09),
                                (0.10, 0.07), (0.0, 0.07)], n_seg=20, offset=(0.0, 0.0, 0.0))     # the clay crucible
    cr.add_box("terracotta", (0.04, 0.02, 0.05), (0.0, 0.085, 0.12))                              # its pouring lip
    cr.add_cylinder("gold", 0.098, 0.098, 0.012, n_seg=20, center=(0.0, 0.06, 0.0))              # the melt
    cr.add_tube_between("iron", (0.0, 0.0, -0.15), (0.0, 0.05, -0.95), 0.016, 0.014, n_seg=8)    # the shank
    cr.add_tube_between("oak", (0.0, 0.05, -0.85), (0.0, 0.06, -1.10), 0.026, 0.026, n_seg=10)

    door = _fire_door(mats, "Mesh_FireboxDoor", 0.36, 0.32)
    _door_pins(st, hole[1] + 0.03, 0.45 + 0.03, [0.28 - 0.10, 0.28 + 0.10])
    pivots = [SceneNodeSpec(name="Pivot_CrucibleCradle", translation=(cx, ax_y, 0.0), visual=cr),
              SceneNodeSpec(name="Pivot_FireboxDoor", translation=(hole[1] + 0.03, 0.28, 0.45 + 0.03), visual=door)]
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + [SceneNodeSpec(name="Socket_EmberGlow", translation=(fx, fh + 0.25, 0.05))]
                         + _colliders(sid, [((fw, fh + 0.1, fd), 0.0, (fx, 0.0)), ((0.4, 1.8, 0.4), fh, (fx, -0.30)),
                                            ((0.80, 0.56, 0.36), 0.0, (cx, 0.42)), ((0.76, ax_y + 0.1, 0.16), 0.0, (cx, 0.0))])
                         + _ops([(0.55, 0.0, -1.10), (-0.70, 0.0, 1.05)], (0.9, 0.0, 1.2)))
    return sid, root


# ==============================================================================
# 9. STRONGWALL: THE PARTING STILL
# ==============================================================================

def build_parting_still(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_parting_still"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("flag", (2.40, 0.04, 1.60), (0.0, 0.02, 0.0))
    # the sand-bath furnace and its fire door
    w, d, h = 0.80, 0.70, 0.80
    hole = (-0.15, 0.15, 0.12, 0.36)
    _brick_block_with_hole(st, 0.0, 0.0, w, d, h, hole, mat="brick")
    st.add_sphere("ember", 0.09, center=(0.0, 0.18, 0.12), n_seg=10, n_rings=6, scale_xyz=(1.4, 0.6, 1.0))
    st.add_box("iron", (0.62, 0.10, 0.56), (0.0, h + 0.05, 0.0))                                 # the iron sand pan
    st.add_box("sand", (0.56, 0.012, 0.50), (0.0, h + 0.095, 0.0))
    # the stoneware cucurbit bedded in the sand, its glass head and beak, the receiver on its stand
    cy0 = h + 0.04
    st.add_lathe("stoneware", [(0.0, 0.0), (0.12, 0.0), (0.16, 0.08), (0.165, 0.20), (0.12, 0.32), (0.06, 0.38), (0.055, 0.44),
                               (0.0, 0.44)], n_seg=24, offset=(0.0, cy0, -0.02))
    st.add_lathe("glass", [(0.0, 0.0), (0.07, 0.0), (0.12, 0.06), (0.13, 0.12), (0.10, 0.19), (0.03, 0.22), (0.0, 0.22)], n_seg=24,
                 offset=(0.0, cy0 + 0.43, -0.02))
    st.add_tube_between("glass", (0.10, cy0 + 0.52, -0.02), (0.62, cy0 + 0.20, 0.10), 0.022, 0.010, n_seg=10)   # the beak
    st.add_box("oak", (0.30, 0.70, 0.30), (0.66, 0.35, 0.10))
    st.add_lathe("glass", [(0.0, 0.0), (0.06, 0.0), (0.12, 0.06), (0.125, 0.14), (0.06, 0.22), (0.022, 0.26), (0.022, 0.32),
                           (0.0, 0.32)], n_seg=24, offset=(0.66, 0.70, 0.10))
    st.add_cylinder("pickle", 0.115, 0.115, 0.01, n_seg=20, center=(0.66, 0.76, 0.10))
    st.add_box("lead", (0.36, 0.01, 0.36), (0.66, 0.705, 0.10))
    # stoneware jars of acid on a shelf, a lead-lined drip tray
    st.add_box("oak", (0.50, 0.04, 0.30), (-0.85, 0.70, -0.30))
    for sx in (-1, 1):
        st.add_box("oak", (0.04, 0.70, 0.28), (-0.85 + sx * 0.23, 0.35, -0.30))
    for i in range(3):
        st.add_lathe("stoneware", [(0.0, 0.0), (0.06, 0.0), (0.075, 0.08), (0.06, 0.18), (0.03, 0.20), (0.03, 0.23), (0.0, 0.23)],
                     n_seg=16, offset=(-1.00 + i * 0.15, 0.72, -0.30))
        st.add_cylinder("leather", 0.035, 0.035, 0.02, n_seg=10, center=(-1.00 + i * 0.15, 0.95, -0.30))
    # the fume hood on its posts and its flue, the damper's flue box
    hy0, hy1 = 1.75, 2.20
    for sx in (-1, 1):
        for sz in (-1, 1):
            st.add_box("timber", (0.10, hy0, 0.10), (sx * 0.62, hy0 * 0.5, -0.35 if sz < 0 else 0.30))
    for sx in (-1, 1):
        st.add_box("timber", (0.10, 0.10, 0.75), (sx * 0.62, hy0 + 0.05, -0.025))
    hood = [(-0.70, -0.42), (0.70, -0.42), (0.70, 0.40), (-0.70, 0.40)]
    for (a, b) in zip(hood, hood[1:] + hood[:1]):
        top_a = (a[0] * 0.25, a[1] * 0.25 - 0.02)
        top_b = (b[0] * 0.25, b[1] * 0.25 - 0.02)
        quad = np.array([(a[0], hy0, a[1]), (b[0], hy0, b[1]), (top_b[0], hy1, top_b[1]), (top_a[0], hy1, top_a[1])], np.float32)
        n = np.cross(quad[1] - quad[0], quad[3] - quad[0])
        n /= float(np.linalg.norm(n))
        if float(np.dot(n, quad.mean(axis=0) - np.array([0.0, hy0, 0.0]))) < 0:
            n = -n
        uv = np.array([(0, 0), (1, 0), (1, 1), (0, 1)], np.float32)
        st.add_raw("copper", quad, np.tile(n, (4, 1)), uv, np.array([0, 1, 2, 0, 2, 3], np.uint32))
        st.add_raw("copper", quad, np.tile(-n, (4, 1)), uv, np.array([0, 2, 1, 0, 3, 2], np.uint32))
    fl = 0.17                                                                                    # the flue box's half width
    fy0, fy1 = hy1, 3.10
    for sx in (-1, 1):
        st.add_box("copper", (0.02, fy1 - fy0, 2 * fl + 0.04), (sx * (fl + 0.01), 0.5 * (fy0 + fy1), -0.02))
        st.add_box("copper", (2 * fl, fy1 - fy0, 0.02), (0.0, 0.5 * (fy0 + fy1), -0.02 + sx * (fl + 0.01)))
    for y in (fy0 + 0.05, fy1 - 0.05):
        st.add_box("iron", (2 * fl + 0.06, 0.03, 2 * fl + 0.06), (0.0, y, -0.02))
    dy = 2.62
    for sx in (-1, 1):
        _bearing(st, (sx * (fl + 0.03), dy, -0.02), "x", 0.010, 0.03, mat="iron")

    dm = MultiMatMeshBuilder("Mesh_HoodDamper", mats)
    dm.add_cylinder("iron", 0.010, 0.010, 2 * fl + 0.16, n_seg=8, axis="x")
    dm.add_box("iron", (2 * fl - 0.05, 0.010, 2 * fl - 0.05), (0.0, 0.0, 0.0))
    dm.add_box("iron", (0.03, 0.22, 0.03), (fl + 0.09, -0.10, 0.0))                              # the damper's lever
    dm.add_sphere("lead", 0.03, center=(fl + 0.09, -0.22, 0.0), n_seg=8, n_rings=5)
    door = _fire_door(mats, "Mesh_FireboxDoor", 0.34, 0.28)
    _door_pins(st, hole[1] + 0.03, d * 0.5 + 0.03, [0.24 - 0.09, 0.24 + 0.09])
    pivots = [SceneNodeSpec(name="Pivot_HoodDamper", translation=(0.0, dy, -0.02), visual=dm),
              SceneNodeSpec(name="Pivot_FireboxDoor", translation=(hole[1] + 0.03, 0.24, d * 0.5 + 0.03), visual=door)]
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + [SceneNodeSpec(name="Socket_EmberGlow", translation=(0.0, 0.25, 0.20))]
                         + _colliders(sid, [((w, h + 0.1, d), 0.0, (0.0, 0.0)), ((0.32, 0.72, 0.32), 0.0, (0.66, 0.10)),
                                            ((0.52, 0.74, 0.32), 0.0, (-0.85, -0.30))])
                         + _ops([(0.0, 0.0, 1.05)], (0.6, 0.0, 1.2)))
    return sid, root


# ==============================================================================
# 10. STRONGWALL: THE CEMENTATION KILN
# ==============================================================================

def build_cementation_kiln(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_cementation_kiln"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("flag", (2.60, 0.04, 2.00), (0.0, 0.02, 0.0))
    w, d, h = 1.60, 1.20, 1.10
    fz = d * 0.5
    # the kiln: a brick body with the chamber's door hole (upper) and the stoke hole (lower), vaulted top, a short stack
    kx0, kx1, ky0, ky1 = -0.30, 0.30, 0.52, 0.96
    sx0, sx1, sy0, sy1 = -0.16, 0.16, 0.10, 0.36
    depth = 0.46
    st.add_box("brick", (w, h, d - depth), (0.0, h * 0.5, -depth * 0.5))
    zc = fz - depth * 0.5
    st.add_box("brick", (kx0 + w * 0.5, h, depth), (0.5 * (-w * 0.5 + kx0), h * 0.5, zc))
    st.add_box("brick", (w * 0.5 - kx1, h, depth), (0.5 * (kx1 + w * 0.5), h * 0.5, zc))
    st.add_box("brick", (kx1 - kx0, h - ky1, depth), (0.0, 0.5 * (ky1 + h), zc))
    st.add_box("brick", (kx1 - kx0, ky0 - sy1, depth), (0.0, 0.5 * (sy1 + ky0), zc))
    st.add_box("brick", (sx0 - kx0, sy1, depth), (0.5 * (kx0 + sx0), sy1 * 0.5, zc))
    st.add_box("brick", (kx1 - sx1, sy1, depth), (0.5 * (sx1 + kx1), sy1 * 0.5, zc))
    st.add_box("brick", (sx1 - sx0, sy0, depth), (0.0, sy0 * 0.5, zc))
    st.add_box("ash", (kx1 - kx0, ky1 - ky0, 0.02), (0.0, 0.5 * (ky0 + ky1), fz - depth + 0.01))
    st.add_box("ash", (sx1 - sx0, sy1 - sy0, 0.02), (0.0, 0.5 * (sy0 + sy1), fz - depth + 0.01))
    st.add_sphere("ember", 0.09, center=(0.0, 0.16, fz - depth + 0.08), n_seg=10, n_rings=6, scale_xyz=(1.4, 0.6, 1.0))
    for i in range(3):                                                                           # the pots seen in the chamber
        st.add_lathe("terracotta", [(0.0, 0.0), (0.08, 0.0), (0.10, 0.10), (0.09, 0.18), (0.0, 0.18)], n_seg=14,
                     offset=(-0.17 + i * 0.17, ky0, fz - depth + 0.11))
    st.add_lathe("brick", [(0.0, -d * 0.5), (0.55, -d * 0.5), (0.55, d * 0.5), (0.0, d * 0.5)], n_seg=16, axis="z",
                 theta0=0.0, theta1=math.pi, offset=(0.0, h, 0.0))                                # the vault
    st.add_box("brick", (0.36, 0.90, 0.36), (0.0, h + 0.45 + 0.40, -0.30))                       # the stack
    st.add_box("firebrick", (0.42, 0.06, 0.42), (0.0, h + 1.33, -0.30))
    for sx in (-1, 1):                                                                           # iron tie bars and plates
        st.add_box("iron", (0.03, h - 0.1, 0.06), (sx * (w * 0.5 + 0.015), h * 0.5, fz - 0.10))
        st.add_box("iron", (0.03, h - 0.1, 0.06), (sx * (w * 0.5 + 0.015), h * 0.5, -fz + 0.10))
    st.add_box("iron", (w + 0.06, 0.05, 0.03), (0.0, h - 0.10, fz + 0.015))
    # cementation pots and their lids stacked by the kiln, the cement trough (brick dust and salt), foil packets
    for i, (x, z, y) in enumerate(((1.05, 0.45, 0.04), (1.05, 0.10, 0.04), (1.05, 0.28, 0.22))):
        st.add_lathe("terracotta", [(0.0, 0.0), (0.08, 0.0), (0.10, 0.10), (0.09, 0.18), (0.07, 0.18), (0.07, 0.03), (0.0, 0.03)],
                     n_seg=14, offset=(x, y, z))
    st.add_box("oak", (0.50, 0.16, 0.36), (-1.05, 0.12, 0.45))
    st.add_box("clay", (0.44, 0.02, 0.30), (-1.05, 0.19, 0.45))
    st.add_box("sand", (0.20, 0.02, 0.28), (-0.95, 0.201, 0.45))
    for i in range(4):
        st.add_box("goldleaf", (0.06, 0.002, 0.06), (1.25, 0.05 + i * 0.003, -0.30 + i * 0.004), rot=rot_y(i * 0.3))
    # the chamber door (top-hinged, its pins in the lintel)
    hinge_y = ky1 - 0.02
    hinge_z = fz + 0.02
    for sx in (-1, 1):
        st.add_cylinder("iron", 0.012, 0.012, 0.06, n_seg=24, axis="x", center=(sx * 0.27, hinge_y, hinge_z))
        st.add_box("iron", (0.04, 0.06, 0.03), (sx * 0.27, hinge_y + 0.04, fz + 0.012))
    kd = MultiMatMeshBuilder("Mesh_KilnDoor", mats)
    dw, dh = (kx1 - kx0) - 0.06, (ky1 - ky0) - 0.05
    kd.add_box("iron", (dw, dh, 0.03), (0.0, -dh * 0.5 - 0.01, -0.02))
    kd.add_box("firebrick", (dw - 0.06, dh - 0.06, 0.04), (0.0, -dh * 0.5 - 0.01, -0.055))
    kd.add_cylinder("iron_dark", 0.014, 0.014, dw - 0.10, n_seg=10, axis="x")                     # the knuckle
    for y in (-0.10, -dh + 0.06):
        kd.add_box("iron_dark", (dw + 0.01, 0.03, 0.012), (0.0, y, -0.002))
    kd.add_tube_between("iron", (-0.06, -dh + 0.05, 0.0), (0.06, -dh + 0.05, 0.0), 0.010, 0.010, n_seg=6)
    kd.add_box("iron", (0.03, 0.03, 0.05), (-0.06, -dh + 0.05, -0.02))
    kd.add_box("iron", (0.03, 0.03, 0.05), (0.06, -dh + 0.05, -0.02))
    door = _fire_door(mats, "Mesh_FireboxDoor", (sx1 - sx0) + 0.04, (sy1 - sy0) + 0.04)
    _door_pins(st, sx1 + 0.05, fz + 0.03, [0.5 * (sy0 + sy1) - 0.08, 0.5 * (sy0 + sy1) + 0.08])
    pivots = [SceneNodeSpec(name="Pivot_KilnDoor", translation=(0.0, hinge_y, hinge_z), visual=kd),
              SceneNodeSpec(name="Pivot_FireboxDoor", translation=(sx1 + 0.05, 0.5 * (sy0 + sy1), fz + 0.03), visual=door)]
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + [SceneNodeSpec(name="Socket_EmberGlow", translation=(0.0, 0.35, fz + 0.2))]
                         + _colliders(sid, [((w, h + 0.5, d), 0.0, (0.0, 0.0)), ((0.4, 1.4, 0.4), h, (0.0, -0.30))])
                         + _ops([(0.0, 0.0, 1.30)], (0.7, 0.0, 1.4)))
    return sid, root


# ==============================================================================
# 11. STRONGWALL: THE SULTAN'S ASSAY BALANCE IN ITS CASE
# ==============================================================================

def build_assay_balance_case(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_sultans_assay_balance_case"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    # the table: carved legs, a marble top (the balance must not shake)
    tw, td, th = 1.10, 0.62, 0.78
    st.add_box("marble", (tw, 0.05, td), (0.0, th - 0.025, 0.0))
    st.add_box("carved", (tw - 0.06, 0.10, td - 0.06), (0.0, th - 0.10, 0.0))
    for sx in (-1, 1):
        for sz in (-1, 1):
            st.add_lathe("carved", [(0.0, 0.0), (0.035, 0.0), (0.04, 0.05), (0.028, 0.12), (0.036, 0.40), (0.03, 0.55), (0.04, 0.62),
                                    (0.04, th - 0.15), (0.0, th - 0.15)], n_seg=12, offset=(sx * (tw * 0.5 - 0.06), 0.0, sz * (td * 0.5 - 0.06)))
    st.add_box("carved", (tw - 0.14, 0.03, 0.03), (0.0, 0.14, 0.0))
    # the case: gilt frame, glass panes; its floor a velvet pad
    cw, cd, ch = 0.92, 0.48, 0.74
    y0 = th
    st.add_box("lacquer", (cw + 0.04, 0.05, cd + 0.04), (0.0, y0 + 0.025, 0.0))
    st.add_box("velvet", (cw - 0.04, 0.006, cd - 0.04), (0.0, y0 + 0.053, 0.0))
    yt = y0 + 0.05 + ch
    st.add_box("lacquer", (cw + 0.04, 0.06, cd + 0.04), (0.0, yt + 0.03, 0.0))
    for sx in (-1, 1):
        for sz in (-1, 1):
            st.add_box("gilt", (0.03, ch, 0.03), (sx * cw * 0.5, y0 + 0.05 + ch * 0.5, sz * cd * 0.5))
    for y in (y0 + 0.05, yt):
        for sz in (-1, 1):
            st.add_box("gilt", (cw, 0.02, 0.02), (0.0, y, sz * cd * 0.5))
        for sx in (-1, 1):
            st.add_box("gilt", (0.02, 0.02, cd), (sx * cw * 0.5, y, 0.0))
    for sx in (-1, 1):
        st.add_box("glass", (0.006, ch - 0.02, cd - 0.03), (sx * cw * 0.5, y0 + 0.05 + ch * 0.5, 0.0))
    st.add_box("glass", (cw - 0.03, ch - 0.02, 0.006), (0.0, y0 + 0.05 + ch * 0.5, -cd * 0.5))
    st.add_box("glass", (cw - 0.03, 0.006, cd - 0.03), (0.0, yt - 0.004, 0.0))
    _wheel_mark(st, "gilt", (0.0, yt + 0.062, 0.0), 0.10, axis="y", t=0.005)
    for sx in (-1, 1):
        st.add_sphere("gilt", 0.03, center=(sx * cw * 0.5, yt + 0.09, cd * 0.5), n_seg=10, n_rings=6)
        st.add_sphere("gilt", 0.03, center=(sx * cw * 0.5, yt + 0.09, -cd * 0.5), n_seg=10, n_rings=6)
    # the pillar and its saddle
    by = y0 + 0.62
    st.add_lathe("brass", [(0.0, 0.0), (0.09, 0.0), (0.09, 0.02), (0.05, 0.04), (0.022, 0.08), (0.018, by - y0 - 0.12),
                           (0.03, by - y0 - 0.10), (0.0, by - y0 - 0.10)], n_seg=20, offset=(0.0, y0 + 0.056, 0.0))
    for sz in (-1, 1):
        st.add_box("brass", (0.05, 0.08, 0.012), (0.0, by - 0.02, sz * 0.03))                     # the saddle cheeks
    _bearing(st, (0.0, by, 0.042), "z", 0.006, 0.02, mat="brass")
    st.add_box("brass", (0.012, 0.12, 0.012), (0.0, by + 0.09, -0.05))                            # the pointer's scale arc
    # pan arrests under the pans, a tray of weights inside, the velvet tray of the Sultan's weights outside in front
    for sx in (-1, 1):
        st.add_cylinder("brass", 0.02, 0.025, 0.05, n_seg=14, center=(sx * 0.24, y0 + 0.081, 0.0))
    st.add_box("carved", (0.40, 0.03, 0.24), (0.0, th + 0.015, 0.45))
    st.add_box("velvet", (0.37, 0.006, 0.21), (0.0, th + 0.033, 0.45))
    for i, r in enumerate((0.022, 0.018, 0.015, 0.012, 0.010, 0.008)):
        x = -0.14 + i * 0.055
        st.add_lathe("brass", [(0.0, 0.0), (r, 0.0), (r, r * 1.4), (r * 0.5, r * 1.5), (r * 0.4, r * 2.0), (r * 0.6, r * 2.4), (0.0, r * 2.4)],
                     n_seg=14, offset=(x, th + 0.036, 0.42))
    st.add_box("leather", (0.20, 0.03, 0.14), (0.32, th + 0.015, 0.40))                         # the ledger, shut
    st.add_box("gold", (0.012, 0.012, 0.03), (0.32, th + 0.035, 0.40))

    bm = MultiMatMeshBuilder("Mesh_BalanceBeam", mats)
    bm.add_box("brass", (0.52, 0.02, 0.012), (0.0, 0.0, 0.0))
    bm.add_lathe("brass", [(0.0, -0.03), (0.022, -0.03), (0.016, 0.0), (0.022, 0.03), (0.0, 0.03)], n_seg=12, axis="x")
    bm.add_box("steel", (0.012, 0.016, 0.07), (0.0, -0.005, 0.0))                                 # the knife edge
    bm.add_box("brass", (0.006, 0.12, 0.006), (0.0, 0.07, 0.0))                                   # the pointer
    for sx in (-1, 1):
        ex = sx * 0.24
        bm.add_sphere("brass", 0.012, center=(ex, 0.0, 0.0), n_seg=8, n_rings=5)
        for k in range(3):                                                                       # three cords to the pan
            a = k * TAU / 3
            bm.add_tube_between("rope", (ex, -0.01, 0.0),
                                (ex + 0.07 * math.cos(a), -0.31, 0.07 * math.sin(a)), 0.0025, 0.0025, n_seg=4)
        bm.add_lathe("brass", [(0.0, -0.335), (0.06, -0.335), (0.08, -0.315), (0.078, -0.31), (0.058, -0.328), (0.0, -0.328)],
                     n_seg=24, offset=(ex, 0.0, 0.0))
    bm.add_sphere("gold", 0.008, center=(-0.24, -0.322, 0.0), n_seg=8, n_rings=5)                  # the button on its pan
    cd_ = MultiMatMeshBuilder("Mesh_CaseDoor", mats)
    cd_.add_box("glass", (cw - 0.05, ch - 0.04, 0.006), (-(cw - 0.05) * 0.5 - 0.015, 0.0, 0.0))
    for y in (-(ch - 0.04) * 0.5, (ch - 0.04) * 0.5):
        cd_.add_box("gilt", (cw - 0.04, 0.016, 0.016), (-(cw - 0.04) * 0.5 - 0.01, y, 0.0))
    cd_.add_box("gilt", (0.016, ch - 0.04, 0.016), (-cw + 0.03, 0.0, 0.0))
    cd_.add_box("gilt", (0.016, ch - 0.04, 0.016), (-0.012, 0.0, 0.0))
    for y in (-0.22, 0.22):
        cd_.add_cylinder("gilt", 0.009, 0.009, 0.05, n_seg=24, center=(0.0, y, 0.0))
    cd_.add_sphere("gilt", 0.014, center=(-cw + 0.06, 0.0, 0.02), n_seg=8, n_rings=5)
    pivots = [SceneNodeSpec(name="Pivot_BalanceBeam", translation=(0.0, by, 0.0), visual=bm),
              SceneNodeSpec(name="Pivot_CaseDoor", translation=(cw * 0.5 - 0.005, y0 + 0.05 + ch * 0.5, cd * 0.5 + 0.024), visual=cd_)]
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + _colliders(sid, [((tw, th + 0.88, td), 0.0, (0.0, 0.0))])
                         + _ops([(0.0, 0.0, 0.85)], (0.5, 0.0, 1.1)))
    return sid, root


# ==============================================================================
# 12. THE MINT: ROLLING MILL
# ==============================================================================

def build_mint_rolling_mill(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_mint_rolling_mill"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    rr = 0.11
    yb = 0.86                       # bottom roll's axis
    yt = yb + 2 * rr + 0.032        # top roll's axis: a 3.2 cm bite
    # the oak bed and the two cast-iron standards with their bearing windows and screw-downs
    st.add_box("beam", (1.20, 0.50, 0.70), (0.0, 0.25, 0.0))
    st.add_box("iron", (0.80, 0.05, 0.42), (0.0, 0.525, 0.0))
    st.add_wear_decal("wear_decal", 0.72, 0.36, center=(0.0, 0.55, 0.0))
    for sx in (-1, 1):
        x = sx * 0.215
        st.add_box("iron", (0.07, 0.62, 0.10), (x, 0.55 + 0.31, -0.10))
        st.add_box("iron", (0.07, 0.62, 0.10), (x, 0.55 + 0.31, 0.10))
        st.add_box("iron", (0.07, 0.08, 0.30), (x, 1.21, 0.0))
        st.add_box("iron", (0.07, 0.06, 0.30), (x, 0.58, 0.0))
        for y in (yb, yt):
            _bearing(st, (x, y, 0.0), "x", 0.045, 0.07, mat="clock_bronze")
        st.add_cylinder("iron", 0.025, 0.025, 0.20, n_seg=10, center=(x, 1.25 + 0.06, 0.0))      # the screw-downs
        st.add_box("iron", (0.18, 0.02, 0.02), (x, 1.42, 0.0))
        for sz in (-1, 1):
            st.add_cylinder("iron_dark", 0.022, 0.022, 0.02, n_seg=6, center=(x, 0.56, sz * 0.16))
    # the feed table (+z) and the delivery table (-z), level with the bite, the strips
    for sz in (-1, 1):
        z0, z1 = sz * 0.20, sz * 0.62
        st.add_box("oak", (0.36, 0.04, abs(z1 - z0)), (0.0, yb + rr - 0.02, 0.5 * (z0 + z1)))
        for sx in (-1, 1):
            st.add_box("oak", (0.04, yb + rr - 0.54, 0.04), (sx * 0.15, 0.5 * (yb + rr - 0.04 + 0.50), z1 - sz * 0.03))
    st.add_box("gold", (0.03, 0.005, 0.40), (0.0, yb + rr + 0.0025, 0.42))
    st.add_box("gold", (0.03, 0.003, 0.36), (0.06, yb + rr + 0.0015, 0.44))
    st.add_box("gold", (0.03, 0.002, 0.38), (0.0, yb + rr + 0.001, -0.43))
    # the gauge plate and a cast bar mould on the bed's end
    st.add_box("damascus", (0.10, 0.01, 0.06), (-0.40, 0.555, 0.22))
    st.add_box("iron_dark", (0.24, 0.05, 0.08), (0.40, 0.575, 0.24))

    def _roll(nm: str, gear_r: float) -> MultiMatMeshBuilder:
        m = MultiMatMeshBuilder(nm, mats)
        m.add_cylinder("damascus", rr, rr, 0.30, n_seg=32, axis="x")                              # hardened pattern-welded roll barrel
        m.add_cylinder("iron", 0.04, 0.04, 0.765, n_seg=12, axis="x", center=(0.0675, 0.0, 0.0))  # the necks, -0.315 .. 0.45
        m.add_cylinder("iron", 0.06, 0.06, 0.02, n_seg=16, axis="x", center=(-0.16, 0.0, 0.0))
        m.add_cylinder("iron", 0.06, 0.06, 0.02, n_seg=16, axis="x", center=(0.16, 0.0, 0.0))
        # OpenCASCADE B-Rep involute spur gear outside the +x standard (r_tip = 0.108 m -> 3.6 cm sibling clearance across 16 phases)
        m.add_involute_gear("clock_bronze", n_teeth=18, module_m=0.0108, thickness=0.048, bore_r=0.04, spokes=5, axis="x",
                            center=(0.34, 0.0, 0.0))
        return m

    top = _roll("Mesh_Roller_Top", 0.11)
    bot = _roll("Mesh_Roller_Bottom", 0.11)
    # the crank wheel on its own stub outside the bed, coupled to the bottom roll's neck inside a B-Rep pillow block at x -0.33
    st.add_box("iron", (0.07, yb - 0.075 - 0.55, 0.12), (-0.33, 0.55 + 0.5 * (yb - 0.075 - 0.55), 0.0))
    st.add_bearing_pillow_block("clock_bronze", bore_r=0.041, width=0.14, center_h=0.075, thickness=0.09, axis="x",
                                center=(-0.33, yb, 0.0))
    ck = MultiMatMeshBuilder("Mesh_CrankWheel", mats)
    xw = -0.68
    ck.add_cylinder("iron", 0.04, 0.04, 0.38, n_seg=12, axis="x", center=(-0.54, 0.0, 0.0))     # the stub, -0.73 .. -0.35
    ck.add_annulus("iron", 0.40, 0.44, -0.03, 0.03, n_seg=40, axis="x", offset=(xw, 0.0, 0.0))
    ck.add_cylinder("iron", 0.07, 0.07, 0.10, n_seg=14, axis="x", center=(xw, 0.0, 0.0))
    for k in range(6):
        a = k * TAU / 6
        ck.add_box("iron", (0.03, 0.36, 0.03), (xw, 0.235 * math.cos(a), 0.235 * math.sin(a)), rot=rot_x(a))
    ck.add_tube_between("iron", (xw, 0.42, 0.0), (xw - 0.16, 0.42, 0.0), 0.014, 0.014, n_seg=8)
    ck.add_tube_between("oak", (xw - 0.16, 0.42, 0.0), (xw - 0.36, 0.42, 0.0), 0.026, 0.026, n_seg=10)
    pivots = [SceneNodeSpec(name="Pivot_Roller_Top", translation=(0.0, yt, 0.0), visual=top),
              SceneNodeSpec(name="Pivot_Roller_Bottom", translation=(0.0, yb, 0.0), visual=bot),
              SceneNodeSpec(name="Pivot_CrankWheel", translation=(0.0, yb, 0.0), visual=ck)]
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + _colliders(sid, [((1.20, 0.55, 0.70), 0.0, (0.0, 0.0)), ((0.55, 0.95, 0.30), 0.50, (0.0, 0.0)),
                                            ((0.40, 0.45, 1.30), 0.50, (0.0, 0.0))])
                         + _ops([(-0.70, 0.0, 0.75), (0.0, 0.0, 1.05)], (-0.4, 0.0, 1.3)))
    return sid, root


# ==============================================================================
# 13. THE MINT: BLANK CUTTER (a fly press)
# ==============================================================================

def build_mint_blank_cutter(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_mint_blank_cutter"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    by = 0.86                       # the bolster's top
    st.add_box("beam", (0.70, 0.66, 0.60), (0.0, 0.33, 0.0))
    st.add_box("iron", (0.56, 0.10, 0.46), (0.0, 0.71, 0.0))
    st.add_wear_decal("wear_decal", 0.50, 0.40, center=(0.0, 0.76, 0.0))
    st.add_box("iron", (0.30, by - 0.76, 0.26), (0.0, 0.5 * (0.76 + by), 0.0))                   # the bolster
    st.add_cylinder("damascus", 0.035, 0.035, 0.012, n_seg=16, center=(0.0, by + 0.006, 0.0))     # hardened Damascus die ring
    st.add_cylinder("dark", 0.010, 0.010, 0.002, n_seg=12, center=(0.0, by + 0.0125, 0.0))
    # the arch frame: two columns, the crosshead with the nut, the ram's guide bar
    for sx in (-1, 1):
        st.add_lathe("iron", [(0.0, 0.0), (0.05, 0.0), (0.04, 0.04), (0.034, 0.60), (0.045, 0.64), (0.0, 0.64)], n_seg=14,
                     offset=(sx * 0.20, 0.76, 0.0))
    st.add_box("iron", (0.52, 0.10, 0.14), (0.0, 1.45, 0.0))
    st.add_cylinder("clock_bronze", 0.06, 0.06, 0.12, n_seg=18, center=(0.0, 1.45, 0.0))
    _bearing(st, (0.0, 1.45, 0.0), "y", 0.03, 0.13, mat="clock_bronze")
    gy = 1.07
    st.add_box("iron", (0.13, 0.05, 0.10), (-0.13, gy, 0.0))
    st.add_box("iron", (0.13, 0.05, 0.10), (0.13, gy, 0.0))
    _bearing(st, (0.0, gy, 0.0), "y", 0.062, 0.05, mat="clock_bronze")
    # the gold strip on the bolster, cut through; the blanks in a watertight CSG coopered catch tray; the scrap
    st.add_box("gold", (0.03, 0.002, 0.30), (0.0, by + 0.013, 0.12))
    for i in range(4):
        st.add_cylinder("dark", 0.0095, 0.0095, 0.0022, n_seg=12, center=(0.0, by + 0.0135, 0.04 + i * 0.03))
    st.add_hollow_box_csg("coopered_oak", (0.24, 0.042, 0.16), wall_t=0.014, bevel=0.003, rabbet_lip=False,
                          center=(0.20, 0.781, 0.30))
    for i in range(14):
        a = i * 2.4
        st.add_cylinder("gold", 0.009, 0.009, 0.0016, n_seg=12, center=(0.20 + 0.06 * math.cos(a) * (i % 3) / 2, 0.777 + 0.002 * (i % 2),
                                                                        0.30 + 0.04 * math.sin(a) * (i % 4) / 3))
    st.add_box("gold", (0.03, 0.002, 0.22), (-0.22, 0.762, 0.26), rot=rot_y(0.4))

    fl = MultiMatMeshBuilder("Mesh_PressLever", mats)
    fy = 1.70
    fl.add_cylinder("damascus", 0.03, 0.03, fy - 1.21 + 0.04, n_seg=12, center=(0.0, 0.5 * (1.21 - fy) + 0.02, 0.0))   # the screw, down to 1.21
    fl.add_cylinder("damascus", 0.027, 0.027, 0.14, n_seg=12, center=(0.0, 1.15 - fy, 0.0))     # swivel journal seated to 1.08 inside ram
    for k in range(9):
        fl.add_torus("damascus", 0.032, 0.006, n_maj=12, n_min=4, offset=(0.0, 1.265 - fy + k * 0.045, 0.0))
    fl.add_cylinder("iron", 0.06, 0.06, 0.08, n_seg=14)
    fl.add_tube_between("iron", (-0.60, 0.0, 0.0), (0.60, 0.0, 0.0), 0.022, 0.022, n_seg=10)       # the fly
    for sx in (-1, 1):
        fl.add_sphere("lead", 0.075, center=(sx * 0.62, 0.0, 0.0), n_seg=14, n_rings=8)
    fl.add_tube_between("iron", (0.62, -0.06, 0.0), (0.62, -0.20, 0.0), 0.012, 0.012, n_seg=6)    # the handle
    fl.add_tube_between("oak", (0.62, -0.20, 0.0), (0.62, -0.32, 0.0), 0.02, 0.02, n_seg=8)
    pu = MultiMatMeshBuilder("Mesh_Punch", mats)
    ry0, ry1 = 1.00, 1.23
    pu.add_lathe("iron", [(0.0, 0.0), (0.062, 0.0), (0.062, ry1 - ry0), (0.031, ry1 - ry0), (0.031, ry1 - ry0 - 0.12),
                          (0.0, ry1 - ry0 - 0.12)], n_seg=18)                                    # the ram, fitted closely to the screw journal
    pu.add_cylinder("clock_bronze", 0.044, 0.044, 0.028, n_seg=16, center=(0.0, ry1 - ry0 + 0.014, 0.0))  # top thrust gland collar
    pu.add_cylinder("damascus", 0.0095, 0.0095, 0.08, n_seg=12, center=(0.0, -0.04, 0.0))         # hardened Damascus punch
    pu.add_cylinder("iron", 0.03, 0.03, 0.02, n_seg=12, center=(0.0, -0.01, 0.0))
    pivots = [SceneNodeSpec(name="Pivot_PressLever", translation=(0.0, fy, 0.0), visual=fl),
              SceneNodeSpec(name="Pivot_Punch", translation=(0.0, ry0, 0.0), visual=pu)]
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + _colliders(sid, [((0.70, 0.86, 0.60), 0.0, (0.0, 0.0)), ((0.52, 0.75, 0.16), 0.76, (0.0, 0.0))])
                         + _ops([(0.0, 0.0, 0.90)], (0.6, 0.0, 1.1)))
    return sid, root


# ==============================================================================
# 14. THE MINT: ANNEALING FURNACE
# ==============================================================================

def build_mint_annealing_furnace(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_mint_annealing_furnace"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    w, d, h = 1.10, 1.00, 1.30
    fz = d * 0.5
    # Watertight 1-piece manifold3d CSG brickwork furnace body with upper muffle chamber & lower firebox chamber subtracted
    mx0, mx1, my0, my1 = -0.27, 0.27, 0.76, 0.98
    fx0, fx1, fy0, fy1 = -0.17, 0.17, 0.16, 0.46
    depth = 0.50
    import manifold3d as m3d
    furn_outer = m3d.Manifold.cube([w, h, d], True).translate([0.0, h * 0.5, 0.0])
    muffle_cut = m3d.Manifold.cube([mx1 - mx0, my1 - my0, depth + 0.04], True).translate([0.0, 0.5 * (my0 + my1), fz - depth * 0.5 + 0.02])
    fire_cut = m3d.Manifold.cube([fx1 - fx0, fy1 - fy0, depth + 0.04], True).translate([0.0, 0.5 * (fy0 + fy1), fz - depth * 0.5 + 0.02])
    st.add_manifold("brick", furn_outer - muffle_cut - fire_cut, sharp_angle=48.0)
    # Hearth apron stone + projected RGBA soot/ember wear decal in front of firebox
    st.add_box("flag", (1.20, 0.03, 0.56), (0.0, 0.015, fz + 0.28))
    st.add_wear_decal("wear_decal", 1.05, 0.48, center=(0.0, 0.03, fz + 0.28))
    st.add_box("ember", (mx1 - mx0, my1 - my0, 0.02), (0.0, 0.5 * (my0 + my1), fz - depth + 0.01))
    st.add_box("ash", (fx1 - fx0, fy1 - fy0, 0.02), (0.0, 0.5 * (fy0 + fy1), fz - depth + 0.01))
    st.add_sphere("ember", 0.11, center=(0.0, 0.22, fz - depth + 0.10), n_seg=10, n_rings=6, scale_xyz=(1.4, 0.6, 1.0))
    st.add_box("firebrick", (w + 0.04, 0.07, d + 0.04), (0.0, h + 0.035, 0.0))
    st.add_box("brick", (0.40, 1.40, 0.40), (0.0, h + 0.77, -0.25))
    st.add_box("firebrick", (0.46, 0.07, 0.46), (0.0, h + 1.50, -0.25))
    st.add_box("iron", (w + 0.03, 0.05, 0.03), (0.0, my1 + 0.06, fz + 0.015))
    # the tray's runners from inside the muffle out over the front
    ry = my0 + 0.01
    for sx in (-1, 1):
        st.add_box("iron", (0.03, 0.02, depth + 0.40), (sx * 0.20, ry - 0.01, fz - depth * 0.5 + 0.20))
    for sx in (-1, 1):
        st.add_box("iron", (0.03, ry - 0.02, 0.03), (sx * 0.20, 0.5 * (ry - 0.02), fz + 0.37))
    # a coopered oak quench tub with forged iron hoops and a rack of trays by the furnace
    st.add_lathe("coopered_oak", [(0.0, 0.0), (0.20, 0.0), (0.22, 0.36), (0.20, 0.36), (0.18, 0.04), (0.0, 0.04)], n_seg=22,
                 offset=(0.85, 0.0, 0.45))
    for hy in (0.10, 0.28):
        st.add_torus("iron", 0.212, 0.008, n_maj=22, n_min=4, offset=(0.85, hy, 0.45))
    st.add_cylinder("water", 0.19, 0.19, 0.005, n_seg=20, center=(0.85, 0.30, 0.45))
    for i in range(3):
        st.add_box("iron_dark", (0.36, 0.02, 0.30), (-0.85, 0.20 + i * 0.22, 0.30))
    for sx in (-1, 1):
        st.add_box("timber", (0.04, 0.70, 0.04), (-0.85 + sx * 0.20, 0.35, 0.30 - 0.17))
        st.add_box("timber", (0.04, 0.70, 0.04), (-0.85 + sx * 0.20, 0.35, 0.30 + 0.17))

    tr = MultiMatMeshBuilder("Mesh_Tray", mats)
    tr.add_box("iron_dark", (0.38, 0.012, 0.40), (0.0, 0.006, 0.0))
    for sx in (-1, 1):
        tr.add_box("iron_dark", (0.012, 0.035, 0.40), (sx * 0.19, 0.03, 0.0))
    for sz in (-1, 1):
        tr.add_box("iron_dark", (0.38, 0.035, 0.012), (0.0, 0.03, sz * 0.20))
    for i in range(24):                                                                          # the blanks, darkened by the fire
        st_ = "gold" if i % 3 else "copper"
        tr.add_cylinder(st_, 0.009, 0.009, 0.0016, n_seg=10, center=(-0.14 + (i % 6) * 0.056, 0.014, -0.15 + (i // 6) * 0.10))
    tr.add_tube_between("iron", (0.0, 0.03, 0.20), (0.0, 0.05, 0.62), 0.010, 0.010, n_seg=6)
    tr.add_torus("iron", 0.035, 0.008, n_maj=12, n_min=4, axis="y", offset=(0.0, 0.05, 0.66))
    door = _fire_door(mats, "Mesh_FurnaceDoor", (fx1 - fx0) + 0.04, (fy1 - fy0) + 0.04)
    _door_pins(st, fx1 + 0.05, fz + 0.03, [0.5 * (fy0 + fy1) - 0.09, 0.5 * (fy0 + fy1) + 0.09])
    pivots = [SceneNodeSpec(name="Pivot_Tray", translation=(0.0, ry, fz - 0.05), visual=tr),
              SceneNodeSpec(name="Pivot_FurnaceDoor", translation=(fx1 + 0.05, 0.5 * (fy0 + fy1), fz + 0.03), visual=door)]
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + [SceneNodeSpec(name="Socket_EmberGlow", translation=(0.0, 0.9, fz + 0.15))]
                         + _colliders(sid, [((w, h + 0.1, d), 0.0, (0.0, 0.0)), ((0.4, 1.5, 0.4), h, (0.0, -0.25))])
                         + _ops([(0.0, 0.0, 1.25)], (0.6, 0.0, 1.4)))
    return sid, root


# ==============================================================================
# 15. THE MINT: BLANCHING VATS
# ==============================================================================

def build_mint_blanching_vats(mats) -> Tuple[str, SceneNodeSpec]:
    sid = "xau_mint_blanching_vats"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    vr, vh = 0.40, 0.66
    by = 2.10                      # the gallows beam
    liq = 0.50                     # the liquor's surface
    st.add_box("flag", (2.80, 0.03, 1.40), (0.0, 0.015, 0.0))
    for i, (vx, mat) in enumerate(((-0.55, "pickle"), (0.55, "water"))):
        st.add_lathe("oak", [(0.0, 0.03), (vr - 0.03, 0.03), (vr, 0.03), (vr + 0.03, 0.33), (vr, vh), (vr - 0.03, vh), (vr - 0.03, 0.08),
                             (0.0, 0.08)], n_seg=28, offset=(vx, 0.0, 0.0))                       # the coopered vat
        for y in (0.12, 0.36, 0.60):
            st.add_torus("iron", vr + 0.012 + (0.02 if y == 0.36 else 0.0), 0.010, n_maj=28, n_min=4, offset=(vx, y, 0.0))
        st.add_annulus(mat, 0.25, vr - 0.03, liq - 0.005, liq, n_seg=28, offset=(vx, 0.0, 0.0))  # the liquor round the basket
        st.add_cylinder(mat, vr - 0.03, vr - 0.03, 0.01, n_seg=28, center=(vx, 0.29, 0.0))        # and under it
        # the pulley block on the beam and the fairlead the rope runs through
        st.add_cylinder("oak", 0.07, 0.07, 0.04, n_seg=16, axis="x", center=(vx, by - 0.14, 0.0))
        for sx in (-1, 1):
            st.add_box("iron", (0.012, 0.20, 0.05), (vx + sx * 0.03, by - 0.08, 0.0))
        st.add_box("iron", (0.10, 0.02, 0.06), (vx, by - 0.30, 0.0))
        _bearing(st, (vx, by - 0.30, 0.0), "y", 0.012, 0.02, mat="iron")
        st.add_tube_between("rope", (vx, by - 0.14, -0.075), (vx + (-0.25 if vx < 0 else 0.25) * 0, 0.95, -0.075), 0.010, 0.010,
                            n_seg=6)                                                              # the rope's fall
        st.add_box("iron", (0.03, 0.04, 0.10), (vx, 0.95, -0.075))
    # the gallows: two posts and the beam; the fall's cleats; the drain board and the tray of blanks
    for sx in (-1, 1):
        st.add_box("beam", (0.14, by + 0.08, 0.14), (sx * 1.20, 0.5 * (by + 0.08), 0.0))
        _beam(st, "timber", (sx * 1.20, 1.55, 0.0), (sx * 0.85, by - 0.05, 0.0), 0.08, 0.08)
        st.add_box("fieldstone", (0.36, 0.10, 0.36), (sx * 1.20, 0.05, 0.0))
    st.add_box("beam", (2.60, 0.16, 0.14), (0.0, by + 0.08, 0.0))
    for vx in (-0.55, 0.55):
        st.add_box("timber", (0.10, 0.95, 0.06), (vx, 0.475, -0.48))
        st.add_box("timber", (0.10, 0.03, 0.12), (vx, 0.95, -0.44))
    st.add_box("oak", (0.50, 0.04, 0.36), (0.0, 0.55, 0.55), rot=rot_x(0.06))
    for sx in (-1, 1):
        st.add_box("oak", (0.04, 0.54, 0.04), (sx * 0.22, 0.27, 0.55))
    for i in range(18):
        st.add_cylinder("gold", 0.009, 0.009, 0.0016, n_seg=10, center=(-0.18 + (i % 6) * 0.07, 0.575, 0.45 + (i // 6) * 0.08))

    pivots = []
    for i, vx in enumerate((-0.55, 0.55)):
        bk = MultiMatMeshBuilder(f"Mesh_DipBasket_{'AB'[i]}", mats)
        bk.add_lathe("copper", [(0.0, 0.0), (0.20, 0.0), (0.22, 0.02), (0.22, 0.18), (0.205, 0.18), (0.205, 0.02), (0.0, 0.02)],
                     n_seg=24)
        for k in range(12):
            a = k * TAU / 12
            bk.add_box("dark", (0.03, 0.13, 0.004), (0.222 * math.cos(a), 0.09, 0.222 * math.sin(a)), rot=rot_y(math.pi * 0.5 - a))
        bk.add_torus("copper", 0.22, 0.008, n_maj=24, n_min=4, offset=(0.0, 0.18, 0.0))
        bk.add_torus("iron", 0.22, 0.008, n_maj=20, n_min=4, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, 0.18, 0.0))   # the bail
        for j in range(10):
            bk.add_cylinder("gold", 0.009, 0.009, 0.0016, n_seg=10, center=(-0.08 + (j % 5) * 0.04, 0.023, -0.04 + (j // 5) * 0.08))
        b_bot = liq - 0.03
        bk.add_tube_between("rope", (0.0, 0.40, 0.0), (0.0, by - 0.20 - b_bot, 0.0), 0.010, 0.010, n_seg=6)
        pivots.append(SceneNodeSpec(name=f"Pivot_DipBasket_{'AB'[i]}", translation=(vx, b_bot, 0.0), visual=bk))
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + _colliders(sid, [((2.0, vh, 0.90), 0.0, (0.0, 0.0)), ((2.6, 0.2, 0.2), by, (0.0, 0.0))])
                         + _ops([(0.0, 0.0, 1.00)], (0.6, 0.0, 1.3)))
    return sid, root


# ==============================================================================
# 16. GOLDWORK: THE GOLDBEATER'S BLOCK
# ==============================================================================

def build_goldbeaters_block(mats) -> Tuple[str, SceneNodeSpec]:
    """A marble block set in the floor, the packet of skins on it, two hammers (the heavy cutch hammer and the lighter
    finishing hammer) whose helves pivot in iron cheeks on a post behind the block, so the beater on his stool swings them
    by their grips and lets their weight fall on the packet."""
    sid = "xau_goldbeaters_block"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    bt = 0.80                       # the block's top
    pt = bt + 0.035                 # the packet's top
    hy = 0.99                       # the helves' line and their hinge pins
    hz = -0.85                      # the post's hinge line
    hxs = (-0.075, 0.075)
    heads = ((0.055, 0.13), (0.045, 0.11))       # (radius, height): the heavy hammer, the finishing hammer
    st.add_box("flag", (1.70, 0.03, 1.90), (0.0, 0.015, -0.10))
    st.add_box("marble", (0.44, bt - 0.03, 0.44), (0.0, 0.03 + 0.5 * (bt - 0.03), 0.0))
    st.add_box("oak", (0.56, 0.05, 0.56), (0.0, 0.055, 0.0))                                   # the sill it is set in
    for sx in (-1, 1):                                                                         # the leather apron's frame
        st.add_box("oak", (0.03, 0.05, 0.52), (sx * 0.245, bt - 0.06, 0.0))
    st.add_box("oak", (0.52, 0.05, 0.03), (0.0, bt - 0.06, 0.245))
    st.add_box("leather", (0.50, 0.012, 0.30), (0.0, bt - 0.04, 0.38), rot=rot_x(0.55))         # the apron catching the scraps
    _wheel_mark(st, "gilt", (0.0, 0.42, 0.221), 0.09, axis="z")
    # the packet: the skins in their parchment, two bands round it
    st.add_box("skin", (0.20, pt - bt, 0.20), (0.0, 0.5 * (bt + pt), 0.0))
    for k in range(5):
        st.add_box("goldleaf", (0.198, 0.0012, 0.198), (0.0, bt + 0.006 + k * 0.006, 0.0))
    for sz in (-1, 1):
        st.add_box("leather", (0.21, pt - bt + 0.006, 0.02), (0.0, 0.5 * (bt + pt), sz * 0.055))
    # the post behind the block and the iron cheeks the helves' pins turn in
    st.add_box("beam", (0.32, hy - 0.06, 0.14), (0.0, 0.5 * (hy - 0.06), hz))
    st.add_box("fieldstone", (0.42, 0.06, 0.24), (0.0, 0.06, hz))
    _beam(st, "timber", (0.0, 0.40, hz + 0.07), (0.0, 0.08, hz + 0.40), 0.08, 0.06)                # the post's spur toward the block
    for hx in hxs:
        for cx in (hx - 0.035, hx + 0.035):
            st.add_box("iron", (0.010, 0.12, 0.10), (cx, hy - 0.0, hz))
        _bearing(st, (hx, hy, hz), "x", 0.012, 0.012, mat="iron")
    # the beater's stool; a low table with the leaf books, the cutting cushion, a second packet and the hand hammer
    st.add_lathe("oak", [(0.0, 0.44), (0.17, 0.44), (0.17, 0.48), (0.0, 0.48)], n_seg=20, offset=(0.0, 0.0, 0.72))
    for k in range(3):
        a = k * TAU / 3 + 0.3
        st.add_tube_between("oak", (0.13 * math.cos(a), 0.44, 0.72 + 0.13 * math.sin(a)),
                            (0.20 * math.cos(a), 0.03, 0.72 + 0.20 * math.sin(a)), 0.018, 0.022, n_seg=8)
    tx, tz = 0.62, 0.05
    st.add_box("oak", (0.46, 0.04, 0.40), (tx, 0.50, tz))
    for sx in (-1, 1):
        for sz in (-1, 1):
            st.add_box("oak", (0.04, 0.48, 0.04), (tx + sx * 0.19, 0.24, tz + sz * 0.16))
    st.add_box("leather", (0.20, 0.03, 0.14), (tx - 0.08, 0.535, tz - 0.08))                     # the cushion
    st.add_box("canvas", (0.20, 0.06, 0.004), (tx - 0.08, 0.58, tz - 0.152))                     # its parchment screen
    for k in range(4):
        st.add_box("canvas" if k % 2 else "plank", (0.10, 0.012, 0.10), (tx + 0.12, 0.526 + k * 0.012, tz - 0.08))   # the books
    st.add_box("skin", (0.12, 0.03, 0.12), (tx + 0.10, 0.535, tz + 0.10))
    st.add_cylinder("iron", 0.03, 0.03, 0.10, n_seg=12, axis="x", center=(tx - 0.10, 0.55, tz + 0.10))
    st.add_tube_between("oak", (tx - 0.05, 0.55, tz + 0.10), (tx + 0.02, 0.55, tz + 0.12), 0.012, 0.012, n_seg=6)

    pivots = []
    for i, (hx, (hr, hh)) in enumerate(zip(hxs, heads)):
        hm = MultiMatMeshBuilder(f"Mesh_Hammer{'' if i == 0 else '_B'}", mats)
        hm.add_cylinder("iron", 0.012, 0.012, 0.10, n_seg=10, axis="x")                           # the pin
        hm.add_box("oak", (0.04, 0.05, 0.70 + 0.30), (0.0, 0.0, 0.5 + 0.30 * 0.5 - 0.05))          # the helve, to its grip
        hm.add_cylinder("leather", 0.026, 0.026, 0.14, n_seg=10, axis="z", center=(0.0, 0.0, 0.85 + 0.23))
        hc = (0.0, pt + 0.07 + hh * 0.5 - hy, -hz)
        hm.add_lathe("steel", [(0.0, -hh * 0.5), (hr * 0.94, -hh * 0.5), (hr, -hh * 0.5 + 0.012), (hr, hh * 0.5 - 0.01),
                               (hr * 0.9, hh * 0.5), (0.0, hh * 0.5)], n_seg=20, offset=hc)
        hm.add_box("iron", (0.05, 0.016, 0.07), (0.0, 0.0, -hz))                                    # the wedge strap over the eye
        pivots.append(SceneNodeSpec(name=f"Pivot_Hammer{'' if i == 0 else '_B'}", translation=(hx, hy, hz), visual=hm))
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + _colliders(sid, [((0.44, bt, 0.44), 0.0, (0.0, 0.0)), ((0.32, hy + 0.05, 0.14), 0.0, (0.0, hz)),
                                            ((0.46, 0.54, 0.40), 0.0, (tx, tz))])
                         + _ops([(0.0, 0.0, 0.72)], (-0.7, 0.0, 0.9)))
    return sid, root


# ==============================================================================
# 17. GOLDWORK: THE WIRE-DRAWING BENCH
# ==============================================================================

def build_wire_draw_bench(mats) -> Tuple[str, SceneNodeSpec]:
    """A long bench: at its head a steel draw plate held in an oak block, at its foot a windlass with two cranks winding a
    strap that pulls the tongs, the tongs gripping the gold rod's tag as it comes through the plate."""
    sid = "xau_wire_draw_bench"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    bt = 0.80
    L = 2.60
    wz = -1.00                      # the windlass's axle line
    wy = 1.00
    dr = 0.08                       # the drum
    pz = 0.95                       # the draw plate's face
    st.add_box("oak", (0.36, 0.06, L), (0.0, bt - 0.03, 0.0))
    for sz in (-1, 1):
        for sx in (-1, 1):
            st.add_box("beam", (0.07, bt - 0.06, 0.07), (sx * 0.14, 0.5 * (bt - 0.06), sz * (L * 0.5 - 0.12)))
        st.add_box("timber", (0.30, 0.06, 0.05), (0.0, 0.20, sz * (L * 0.5 - 0.12)))
    st.add_box("timber", (0.05, 0.06, L - 0.30), (0.0, 0.20, 0.0))
    # the windlass's uprights beside the bench, its axle's bushes
    for sx in (-1, 1):
        st.add_box("beam", (0.05, wy + 0.06, 0.09), (sx * 0.215, 0.5 * (wy + 0.06), wz))
        st.add_box("fieldstone", (0.12, 0.05, 0.20), (sx * 0.215, 0.025, wz))
        _beam(st, "timber", (sx * 0.215, 0.62, wz + 0.05), (sx * 0.19, 0.30, wz + 0.30), 0.04, 0.04)
        _bearing(st, (sx * 0.215, wy, wz), "x", 0.025, 0.06, mat="bronze")
    # the plate's block and the plate, its holes running down in size; the coil of rod behind it on its reel
    st.add_box("oak", (0.22, 0.16, 0.16), (0.0, bt + 0.08, pz + 0.0925))
    st.add_box("steel", (0.24, 0.14, 0.025), (0.0, bt + 0.08, pz + 0.0025))
    for k in range(10):
        r = 0.0055 - k * 0.0004
        st.add_cylinder("dark", r, r, 0.004, n_seg=8, axis="z", center=(-0.095 + k * 0.021, bt + 0.11 - (k % 2) * 0.05, pz - 0.0105))
    _wheel_mark(st, "gilt", (0.0, bt + 0.08, pz + 0.171), 0.05, axis="z")
    st.add_box("iron", (0.30, 0.02, 0.04), (0.0, bt + 0.17, pz + 0.04))
    for sx in (-1, 1):
        st.add_box("iron", (0.02, 0.17, 0.03), (sx * 0.14, bt + 0.085, pz + 0.04))
    st.add_cylinder("oak", 0.12, 0.12, 0.10, n_seg=18, axis="x", center=(0.0, bt + 0.16, pz + 0.34))
    st.add_torus("gold", 0.10, 0.012, n_maj=24, n_min=5, axis="x", offset=(0.0, bt + 0.16, pz + 0.34))
    for sx in (-1, 1):
        st.add_box("oak", (0.02, 0.20, 0.06), (sx * 0.06, bt + 0.10, pz + 0.34))
    st.add_tube_between("gold", (0.0, bt + 0.06, pz + 0.30), (0.0, bt + 0.11, pz + 0.18), 0.004, 0.004, n_seg=6)
    # the drawn wire from the plate's face to the tongs, and the strap from the drum to the tongs' ring
    tz = 0.62
    st.add_tube_between("gold", (0.0, bt + 0.035, pz - 0.012), (0.0, bt + 0.035, tz + 0.115), 0.0025, 0.0025, n_seg=6)
    st.add_box("leather", (0.05, 0.006, 0.02), (0.0, wy + dr + 0.003, wz))
    p0 = np.array([0.0, wy + dr + 0.003, wz + 0.01])
    p1 = np.array([0.0, bt + 0.04, tz - 0.115])
    _beam(st, "leather", tuple(p0), tuple(p1), 0.05, 0.006)
    # a brazier for annealing the rod, a bucket of tallow
    st.add_lathe("iron", [(0.0, 0.0), (0.05, 0.0), (0.05, 0.40), (0.18, 0.46), (0.19, 0.56), (0.15, 0.56), (0.12, 0.50), (0.0, 0.50)],
                 n_seg=18, offset=(0.62, 0.0, 0.55))
    st.add_sphere("ember", 0.12, center=(0.62, 0.53, 0.55), n_seg=10, n_rings=5, scale_xyz=(1.0, 0.35, 1.0))
    st.add_lathe("oak", [(0.0, 0.0), (0.11, 0.0), (0.12, 0.22), (0.10, 0.22), (0.095, 0.02), (0.0, 0.02)], n_seg=16,
                 offset=(-0.55, 0.0, 0.30))
    st.add_cylinder("canvas", 0.095, 0.095, 0.01, n_seg=16, center=(-0.55, 0.17, 0.30))

    wl = MultiMatMeshBuilder("Mesh_Windlass", mats)
    wl.add_cylinder("iron", 0.025, 0.025, 0.86, n_seg=12, axis="x")
    wl.add_cylinder("oak", dr, dr, 0.26, n_seg=20, axis="x")
    for sx in (-1, 1):
        wl.add_cylinder("oak", 0.11, 0.11, 0.025, n_seg=20, axis="x", center=(sx * 0.14, 0.0, 0.0))
    wl.add_annulus("leather", dr, dr + 0.012, -0.03, 0.03, n_seg=20, axis="x")                   # the strap's wraps
    for sx, a in ((-1, 0.0), (1, math.pi)):
        e = (sx * 0.30, 0.25 * math.cos(a), 0.25 * math.sin(a))
        wl.add_box("iron", (0.03, 0.29, 0.05), (sx * 0.30, 0.125 * math.cos(a), 0.0), rot=None)
        wl.add_tube_between("oak", (e[0], e[1], e[2]), (sx * 0.44, e[1], e[2]), 0.02, 0.02, n_seg=8)
    tg = MultiMatMeshBuilder("Mesh_DrawTongs", mats)
    tg.add_box("iron_dark", (0.10, 0.03, 0.16), (0.0, 0.017, 0.0))                                # the sledge
    for sx in (-1, 1):
        tg.add_tube_between("iron", (sx * 0.035, 0.04, 0.06), (sx * 0.006, 0.037, 0.115), 0.008, 0.006, n_seg=6)
        tg.add_tube_between("iron", (sx * 0.035, 0.04, -0.07), (sx * 0.035, 0.07, -0.03), 0.007, 0.007, n_seg=6)
    tg.add_torus("iron", 0.03, 0.006, n_maj=12, n_min=4, axis="x", offset=(0.0, 0.035, -0.11))
    tg.add_box("iron", (0.08, 0.012, 0.02), (0.0, 0.075, -0.03))
    pivots = [SceneNodeSpec(name="Pivot_Windlass", translation=(0.0, wy, wz), visual=wl),
              SceneNodeSpec(name="Pivot_DrawTongs", translation=(0.0, bt + 0.002, tz), visual=tg)]
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + _colliders(sid, [((0.40, bt, L), 0.0, (0.0, 0.0)), ((0.48, wy + 0.06, 0.12), 0.0, (0.0, wz))])
                         + _ops([(0.0, 0.0, -1.55)], (0.75, 0.0, -1.2)))
    return sid, root


# ==============================================================================
# 18. GOLDWORK: THE GILDER'S ROOF SCAFFOLD
# ==============================================================================

SCAF_PLAT = 8.00              # the platform's top: level with the Hall of Decree's roof (Qiblai, qb_city.gd: h 6.8 + 0.79 + 0.45)


def build_gilders_roof_scaffold(mats) -> Tuple[str, SceneNodeSpec]:
    """A gilder's light pole scaffold standing against a roof's eaves, its platform level with the roof's top (-z faces
    the building), lashed poles, ledgers and braces, a ladder on its +x face, and a davit at its top carrying the bucket
    hoist's sheave: the bucket brings up the size, the leaf books and the burnishers."""
    sid = "xau_gilders_roof_scaffold"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    P = SCAF_PLAT
    sx_, sz_ = 1.15, 0.72           # the standards
    top = P + 1.30
    for sx in (-1, 1):
        for sz in (-1, 1):
            st.add_cylinder("pole", 0.045, 0.040, top, n_seg=10, center=(sx * sx_, top * 0.5, sz * sz_))
            st.add_box("plank", (0.24, 0.04, 0.24), (sx * sx_, 0.02, sz * sz_))                    # the sole boards
    # ledgers (along x) and transoms (along z) every two metres, lashed
    for y in (2.0, 4.0, 6.0, P - 0.10):
        for sz in (-1, 1):
            st.add_cylinder("pole", 0.035, 0.035, 2 * sx_ + 0.30, n_seg=8, axis="x", center=(0.0, y, sz * (sz_ + 0.075)))
        for sx in (-1, 1):
            st.add_cylinder("pole", 0.035, 0.035, 2 * sz_ + 0.40, n_seg=8, axis="z", center=(sx * (sx_ + 0.075), y + 0.07, 0.0))
        for sx in (-1, 1):
            for sz in (-1, 1):
                st.add_torus("rope", 0.058, 0.010, n_maj=10, n_min=4, offset=(sx * sx_, y + 0.035, sz * sz_))
    # braces on the long faces and the ends
    for sz in (-1, 1):
        for (y0, y1, d) in ((0.2, 4.0, 1), (4.0, P - 0.1, -1)):
            st.add_tube_between("pole", (-d * sx_, y0, sz * (sz_ + 0.12)), (d * sx_, y1, sz * (sz_ + 0.12)), 0.03, 0.03, n_seg=8)
    for sx in (-1, 1):
        st.add_tube_between("pole", (sx * (sx_ + 0.12), 2.0, -sz_), (sx * (sx_ + 0.12), 6.0, sz_), 0.03, 0.03, n_seg=8)
    # the platform: putlogs and planks; a guard rail on three sides, open to the roof (-z)
    for x in (-0.80, -0.27, 0.27, 0.80):
        st.add_box("timber", (0.08, 0.08, 2 * sz_ + 0.30), (x, P - 0.10, 0.0))
    for k in range(7):
        st.add_box("plank", (2 * sx_ + 0.20, 0.05, 0.22), (0.0, P - 0.025, -0.66 + k * 0.22))
    st.add_box("plank", (2 * sx_ + 0.20, 0.16, 0.03), (0.0, P + 0.08, sz_ + 0.11))                    # the toe board
    for y in (P + 0.55, P + 1.05):
        st.add_cylinder("pole", 0.03, 0.03, 2 * sx_ + 0.20, n_seg=8, axis="x", center=(0.0, y, sz_ + 0.075))
        st.add_cylinder("pole", 0.03, 0.03, 2 * sz_ + 0.20, n_seg=8, axis="z", center=(-(sx_ + 0.075), y, 0.0))
    # the ladder up the +x end, its head over the rail's gap
    lx = sx_ + 0.30
    for sz in (-1, 1):
        st.add_tube_between("pole", (lx + 0.18, 0.002, sz * 0.22), (lx, P + 1.0, sz * 0.22), 0.035, 0.032, n_seg=8)
    n_r = int((P + 0.8) / 0.30)
    for k in range(1, n_r + 1):
        y = k * 0.30
        x = lx + 0.18 * (1.0 - y / (P + 1.0))
        st.add_cylinder("pole", 0.018, 0.018, 0.44, n_seg=6, axis="z", center=(x, y, 0.0))
    # the gilder's things on the platform: the leaf books, the size pot, the cushion
    st.add_box("leather", (0.22, 0.04, 0.16), (-0.6, P + 0.02, -0.40))
    st.add_lathe("terracotta", [(0.0, 0.0), (0.06, 0.0), (0.075, 0.08), (0.05, 0.12), (0.0, 0.12)], n_seg=14, offset=(-0.2, P, -0.45))
    for k in range(3):
        st.add_box("canvas", (0.10, 0.012, 0.10), (0.25, P + 0.006 + k * 0.012, -0.45))
    # the davit over the +z face: a pole along z resting on the top ledger, its strut, its cheeks and the fairlead
    dx, dz, dy = 0.60, 1.50, top - 0.30           # the sheave's axle
    sr = 0.12
    st.add_cylinder("pole", 0.04, 0.04, 2.40, n_seg=8, axis="x", center=(0.0, top - 0.10, sz_ + 0.075))   # the top ledger
    _beam(st, "beam", (dx, top - 0.04 + 0.03, -0.10), (dx, top - 0.04 + 0.03, dz + 0.12), 0.10, 0.10)
    st.add_cylinder("pole", 0.04, 0.04, 2.40, n_seg=8, axis="x", center=(0.0, top - 0.10, -sz_ - 0.075))
    _beam(st, "timber", (dx, P + 0.60, sz_ + 0.06), (dx, top - 0.04, dz - 0.25), 0.06, 0.06)
    for cx in (dx - 0.05, dx + 0.05):
        st.add_box("iron", (0.010, 0.26, 0.10), (cx, dy + 0.13, dz))
    _bearing(st, (dx, dy, dz), "x", 0.012, 0.010, mat="iron")
    rz = dz + sr + 0.012                                                                           # the bucket's fall
    fy = dy - 0.42                                                                                 # the fairlead ring
    st.add_box("iron", (0.012, 0.012, rz - dz + 0.02), (dx + 0.06, fy, 0.5 * (dz + rz)))
    st.add_box("iron", (0.012, dy + 0.13 - fy, 0.012), (dx + 0.06, 0.5 * (fy + dy + 0.13), dz))
    st.add_torus("iron", 0.030, 0.006, n_maj=14, n_min=4, offset=(dx, fy, rz))
    st.add_box("iron", (0.035, 0.012, 0.012), (dx + 0.045, fy, rz))
    st.add_tube_between("rope", (dx, fy + 0.03, rz), (dx, dy - 0.07, rz), 0.010, 0.010, n_seg=6)  # the fall up to the sheave
    hz_ = dz - sr - 0.012                                                                          # the hauling fall
    st.add_tube_between("rope", (dx, dy - 0.07, hz_), (dx, 1.05, hz_), 0.010, 0.010, n_seg=6)
    st.add_box("timber", (0.06, 0.04, 0.10), (sx_ + 0.0, 1.10, sz_ + 0.06))                          # the cleat on the standard
    st.add_tube_between("rope", (dx, 1.05, hz_), (sx_ - 0.03, 1.10, sz_ + 0.10), 0.010, 0.010, n_seg=6)
    for k in range(4):
        st.add_torus("rope", 0.16 - k * 0.012, 0.012, n_maj=14, n_min=4, offset=(dx + 0.55, 0.012 + k * 0.022, dz - 0.2))

    sh = MultiMatMeshBuilder("Mesh_HoistPulley", mats)
    sh.add_cylinder("iron", 0.012, 0.012, 0.10, n_seg=8, axis="x")
    sh.add_lathe("oak", [(0.02, -0.025), (sr, -0.025), (sr - 0.012, 0.0), (sr, 0.025), (0.02, 0.025)], n_seg=24, axis="x")
    for k in range(6):
        a = k * TAU / 6
        sh.add_box("iron", (0.052, 0.008, 0.008), (0.0, 0.07 * math.cos(a), 0.07 * math.sin(a)))
    bk = MultiMatMeshBuilder("Mesh_Hoist", mats)
    b_bot = 0.34
    bk.add_lathe("oak", [(0.0, 0.0), (0.13, 0.0), (0.15, 0.24), (0.135, 0.24), (0.118, 0.02), (0.0, 0.02)], n_seg=20,
                 offset=(0.0, -0.40, 0.0))
    for y in (0.05, 0.19):
        bk.add_torus("iron", 0.135 + y * 0.07, 0.006, n_maj=20, n_min=4, offset=(0.0, -0.40 + y, 0.0))
    bk.add_torus("iron", 0.145, 0.007, n_maj=20, n_min=4, axis="x", arc0=0.0, arc1=math.pi, offset=(0.0, -0.16, 0.0))
    bk.add_lathe("terracotta", [(0.0, 0.0), (0.05, 0.0), (0.06, 0.07), (0.04, 0.10), (0.0, 0.10)], n_seg=12, offset=(0.04, -0.38, 0.0))
    bk.add_box("canvas", (0.08, 0.04, 0.08), (-0.05, -0.36, 0.02))
    bk.add_tube_between("rope", (0.0, -0.02, 0.0), (0.0, fy - 0.035 - (b_bot + 0.40), 0.0), 0.010, 0.010, n_seg=6)
    pivots = [SceneNodeSpec(name="Pivot_HoistPulley", translation=(dx, dy, dz), visual=sh),
              SceneNodeSpec(name="Pivot_Hoist", translation=(dx, b_bot + 0.40, rz), visual=bk)]
    root = SceneNodeSpec(name=sid, visual=st, children=pivots
                         + [SceneNodeSpec(name="Anchor_Platform", translation=(0.0, P, 0.0))]
                         + _colliders(sid, [((0.10, top, 0.10), 0.0, (-sx_, -sz_)), ((0.10, top, 0.10), 0.0, (sx_, -sz_)),
                                            ((0.10, top, 0.10), 0.0, (-sx_, sz_)), ((0.10, top, 0.10), 0.0, (sx_, sz_)),
                                            ((2 * sx_ + 0.20, 0.10, 2 * sz_ + 0.30), P - 0.10, (0.0, 0.0))])
                         + _ops([(dx - 0.55, 0.0, hz_ + 0.03), (-0.3, P, -0.30)], (dx + 0.9, 0.0, 2.0)))
    return sid, root


BUILDERS = [build_stamp_battery, build_horse_whim, build_adit_bellows, build_rag_chain_pump, build_arrastra,
            build_rocker_cradle, build_long_tom,
            build_crucible_furnace, build_parting_still, build_cementation_kiln, build_assay_balance_case,
            build_mint_rolling_mill, build_mint_blank_cutter, build_mint_annealing_furnace, build_mint_blanching_vats,
            build_goldbeaters_block, build_wire_draw_bench, build_gilders_roof_scaffold]


def main() -> None:
    only = set(sys.argv[1:])
    STATION_OUT_DIR.mkdir(parents=True, exist_ok=True)
    mats = build_materials()
    print(f"=== Building the gold stations: {len(only) or len(BUILDERS)} of {len(BUILDERS)} (1K PBR) ===")
    for fn in BUILDERS:
        if only:
            sid, _ = fn(mats)
            if sid not in only:
                continue
        _export(fn, mats)
    print("[OK] gold stations, 100% 1K PBR")


if __name__ == "__main__":
    main()
