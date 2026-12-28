#!/usr/bin/env python3
"""
godot/tools/build_seers_amber_stations_and_setpieces.py
Deterministic 100%-1K-PBR Procedural Builder for:
  A. 6 Multi-Node Animated Hero Stations (`godot/data/stations/seers_amber/*.glb`):
     - Visionary Order of the Needle / Seers (5, STRICT 0% FERROUS IRON / STEEL):
       1. seer_nonferrous_alloy_flux_hearth_rig.glb
       2. seer_future_flux_receiver_array_rig.glb
       3. seer_bismuth_anomaly_pendulum_shrine_rig.glb
       4. seer_harbour_flux_calibration_pillar_rig.glb
       5. seer_probability_punch_tape_console_rig.glb (80-99% p(doom) dial needle,
          superconductor busbars, slow punch-tape feed)
     - Court of the Amber Seal (1):
       6. as_amber_seal_tally_vault_rig.glb (multi-party bond press & paktong vault door)

  B. 4 Grounded Trailside Setpieces (`godot/data/props/world/seers_amber_trailside_kit.glb`):
     - Visionary Order of the Needle / Seers (3, STRICT 0% FERROUS IRON / STEEL):
       1. Seer_ExtraplanarAnomalyMonolith
       2. Seer_CompassHillsFluxCairn
       3. Seer_WayfinderPlumbBench
     - Court of the Amber Seal (1):
       4. AmberSeal_CustomsLienPlaque

HARD CANON & TECHNICAL INVARIANTS:
  - Seers = 0% FERROUS IRON / STEEL (bronze, copper, bismuth, nephrite jade, quartz,
    dielectric indigo/gold silk, dark basalt, firebrick).
  - Grounded `min_y == 0.0000`, `Op_0` + `Anchor_Operator_0` + `Anchor_Player` markers,
    `*-convcolonly` colliders, 16-phase kinematic clearance (`min_clr >= 3.0 cm`),
    and `assert_glb_100pct_pbr()` on every exported `.glb`.
"""
from __future__ import annotations

import math
import os
import sys
from pathlib import Path
from typing import Dict, List, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageDraw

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

STATION_OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "seers_amber"
SETPIECE_OUT_GLB = REPO_ROOT / "godot" / "data" / "props" / "world" / "seers_amber_trailside_kit.glb"


def _paint_seer_pdoom_dial(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Graduated non-ferrous Seer probability-horizon dial face (80-99% crimson-amber redline zone)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    bg = (26, 36, 56)
    bronze = (196, 148, 68)
    ivory = (232, 224, 198)
    redline = (212, 64, 36)
    teal = (76, 208, 196)

    dc.rectangle([12, 12, S - 12, S - 12], fill=bg, outline=bronze, width=22)
    dh.rectangle([12, 12, S - 12, S - 12], outline=232, width=22)
    cx, cy = S // 2, int(S * 0.62)
    r_out = int(S * 0.38)
    dc.arc([cx - r_out, cy - r_out, cx + r_out, cy + r_out], start=190, end=350, fill=ivory, width=16)
    # 80-99% high-risk crimson-amber redline sector on the right arc
    dc.arc([cx - r_out, cy - r_out, cx + r_out, cy + r_out], start=318, end=350, fill=redline, width=28)
    for k in range(11):
        ang = math.radians(190 + k * 16)
        col = redline if k >= 8 else (teal if k <= 3 else ivory)
        x0, y0 = cx + math.cos(ang) * (r_out - 44), cy + math.sin(ang) * (r_out - 44)
        x1, y1 = cx + math.cos(ang) * (r_out + 10), cy + math.sin(ang) * (r_out + 10)
        dc.line([(x0, y0), (x1, y1)], fill=col, width=10)
        dh.line([(x0, y0), (x1, y1)], fill=230, width=10)
    dc.ellipse([cx - 28, cy - 28, cx + 28, cy + 28], fill=bronze)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def _paint_seer_declination_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Seer Visionary Order of the Needle concentric declination rings & needle motif (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    indigo = (28, 44, 82)
    gold = (224, 178, 66)
    jade = (48, 128, 92)
    teal = (94, 218, 206)

    dc.rectangle([16, 16, S - 16, S - 16], fill=indigo, outline=gold, width=22)
    dh.rectangle([16, 16, S - 16, S - 16], outline=232, width=22)
    cx, cy = S // 2, S // 2
    for rr, col, w in ((270, gold, 14), (195, jade, 14), (115, teal, 10)):
        dc.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=col, width=w)
        dh.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=230, width=w)
    # Central vertical Needle diamond
    dc.polygon([(cx, cy - 310), (cx + 42, cy), (cx, cy + 310), (cx - 42, cy)], fill=gold, outline=teal)
    dh.polygon([(cx, cy - 310), (cx + 42, cy), (cx, cy + 310), (cx - 42, cy)], fill=236)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def _paint_amber_seal_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Court of the Amber Seal interlocking escrow balance & hexagonal honey-amber seal (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    jade = (32, 78, 58)
    paktong = (206, 214, 222)
    amber = (224, 142, 28)
    gold = (232, 186, 62)

    dc.rectangle([16, 16, S - 16, S - 16], fill=jade, outline=paktong, width=22)
    dh.rectangle([16, 16, S - 16, S - 16], outline=232, width=22)
    cx, cy = S // 2, S // 2
    hex_pts = [(cx + math.cos(k * TAU / 6.0) * 235, cy + math.sin(k * TAU / 6.0) * 235) for k in range(6)]
    dc.polygon(hex_pts, fill=amber, outline=gold)
    dh.polygon(hex_pts, fill=236)
    dc.ellipse([cx - 125, cy - 125, cx + 125, cy + 125], outline=paktong, width=18)
    dc.line([(cx - 180, cy), (cx + 180, cy)], fill=paktong, width=16)
    dc.line([(cx, cy - 180), (cx, cy + 180)], fill=paktong, width=16)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def build_materials() -> Dict[str, PBRMatSpec]:
    return {
        # Strictly non-ferrous metals (100% Seer-legal + Amber Seal paktong)
        "bronze_cast": PBRMatSpec("bronze_cast", "metal.bronze.cast", tint=(0.74, 0.54, 0.26), keep=0.55, rough_bias=-0.06, metallic=0.92, tile_m=0.55, out_res=1024),
        "copper_coil": PBRMatSpec("copper_coil", "metal.copper.mantra", tint=(0.82, 0.44, 0.24), keep=0.52, rough_bias=-0.10, metallic=0.94, tile_m=0.45, out_res=1024),
        "bismuth_irid": PBRMatSpec("bismuth_irid", "metal.bronze", tint=(0.56, 0.52, 0.76), keep=0.42, rough_bias=-0.26, metallic=0.90, tile_m=0.40, out_res=1024),
        "paktong_brushed": PBRMatSpec("paktong_brushed", "metal.paktong.brushed", tint=(0.80, 0.84, 0.87), keep=0.52, rough_bias=-0.10, metallic=0.95, tile_m=0.50, out_res=1024),
        "gold_trim": PBRMatSpec("gold_trim", "metal.gold", tint=(0.94, 0.76, 0.26), keep=0.48, rough_bias=-0.16, metallic=0.96, tile_m=0.40, out_res=1024),
        # Stone, nephrite, firebrick, dielectric silk, ivory punch-tape
        "nephrite_jade": PBRMatSpec("nephrite_jade", "stone.basalt.polished", tint=(0.18, 0.46, 0.34), keep=0.45, rough_bias=-0.18, metallic=0.05, tile_m=0.60, out_res=1024),
        "basalt_dark": PBRMatSpec("basalt_dark", "stone.basalt.polished", tint=(0.22, 0.24, 0.28), keep=0.58, rough_bias=0.04, metallic=0.00, tile_m=0.80, out_res=1024),
        "slate_hills": PBRMatSpec("slate_hills", "rock.granite.tor", tint=(0.38, 0.41, 0.45), keep=0.60, rough_bias=0.08, metallic=0.00, tile_m=0.75, out_res=1024),
        "firebrick": PBRMatSpec("firebrick", "ceramic.terracotta.sooty", tint=(0.64, 0.34, 0.24), keep=0.60, rough_bias=0.10, metallic=0.00, tile_m=0.60, out_res=1024),
        "silk_indigo": PBRMatSpec("silk_indigo", "cloth.canvas.sail", tint=(0.14, 0.22, 0.42), keep=0.55, rough_bias=0.05, metallic=0.00, tile_m=0.50, out_res=1024),
        "punch_tape": PBRMatSpec("punch_tape", "cloth.canvas", tint=(0.90, 0.86, 0.74), keep=0.50, rough_bias=0.12, metallic=0.00, tile_m=0.35, out_res=1024),
        "wood_cedar": PBRMatSpec("wood_cedar", "wood.carved.reddish", tint=(0.44, 0.29, 0.18), keep=0.58, rough_bias=0.06, metallic=0.00, tile_m=0.65, out_res=1024),
        # Luminous emissive cores (quartz flux, hearth ember, honey amber)
        "flux_cyan_glow": PBRMatSpec("flux_cyan_glow", "ground.mushroom.glow", tint=(0.48, 0.94, 0.90), keep=0.35, rough_bias=-0.28, metallic=0.05, emissive_factor=[0.42, 1.45, 1.38], tile_m=0.40, out_res=1024),
        "hearth_ember": PBRMatSpec("hearth_ember", "ground.mushroom.glow", tint=(0.95, 0.48, 0.14), keep=0.35, rough_bias=-0.12, metallic=0.00, emissive_factor=[1.65, 0.56, 0.14], tile_m=0.40, out_res=1024),
        "amber_seal_glow": PBRMatSpec("amber_seal_glow", "ground.mushroom.glow", tint=(0.88, 0.56, 0.12), keep=0.38, rough_bias=-0.26, metallic=0.04, emissive_factor=[1.15, 0.62, 0.10], tile_m=0.40, out_res=1024),
        # Plaques & dials
        "plaque_pdoom": PBRMatSpec("plaque_pdoom", "metal.bronze.cast", tint=(0.8, 0.8, 0.8), keep=0.22, rough_bias=-0.05, metallic=0.25, wrap_repeat=False, out_res=1024, painter=_paint_seer_pdoom_dial),
        "plaque_seer": PBRMatSpec("plaque_seer", "metal.bronze.cast", tint=(0.8, 0.8, 0.8), keep=0.22, rough_bias=-0.05, metallic=0.25, wrap_repeat=False, out_res=1024, painter=_paint_seer_declination_plaque),
        "plaque_amber": PBRMatSpec("plaque_amber", "metal.paktong.brushed", tint=(0.8, 0.8, 0.8), keep=0.22, rough_bias=-0.05, metallic=0.30, wrap_repeat=False, out_res=1024, painter=_paint_amber_seal_plaque),
    }


def _op_children(sid: str, op_pos: Tuple[float, float, float], col_size: Tuple[float, float, float]) -> List[SceneNodeSpec]:
    col = build_convex_box_collider(col_size, 0.0)
    return [
        SceneNodeSpec(name=f"{sid}-convcolonly", collider=col),
        SceneNodeSpec(name="Op_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Operator_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Player", translation=(op_pos[0], op_pos[1], op_pos[2] + 0.35)),
    ]


def build_all_6_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, str, SceneNodeSpec]]:
    out: List[Tuple[str, str, SceneNodeSpec]] = []

    # 1. seer_nonferrous_alloy_flux_hearth_rig (0% iron)
    sid = "seer_nonferrous_alloy_flux_hearth_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_dark", (2.60, 0.22, 1.90), (0.0, 0.11, 0.0))
    st.add_cylinder("firebrick", 0.68, 0.58, 0.92, n_seg=16, center=(-0.42, 0.68, -0.10))
    st.add_sphere("hearth_ember", 0.28, center=(-0.42, 0.96, -0.10), scale_xyz=(1.0, 0.55, 1.0))
    st.add_annulus("copper_coil", 0.58, 0.68, -0.06, 0.06, n_seg=22, axis="y", offset=(-0.42, 1.12, -0.10))
    # Bronze quench trough on right
    st.add_box("nephrite_jade", (0.72, 0.64, 0.64), (0.76, 0.54, -0.08))
    st.add_box("bronze_cast", (0.64, 0.06, 0.56), (0.76, 0.87, -0.08))
    st.add_quad_panel("plaque_seer", 0.44, 0.36, (0.0, 0.68, 0.58))
    # Non-ferrous bronze bellows stanchions at (-1.05, 1.38, 0.15) & crucible crane mast at (-0.42, 1.92, -0.10)
    for sx_b in (-1.33, -0.77):
        st.add_box("bronze_cast", (0.08, 1.18, 0.12), (sx_b, 0.81, 0.15))
    st.add_cylinder("bronze_cast", 0.055, 0.048, 1.76, n_seg=12, center=(-0.42, 1.10, -0.76))
    st.add_box("bronze_cast", (0.10, 0.09, 0.76), (-0.42, 1.94, -0.42))
    # Twin copper bellows pivot on left
    pv_bellows = MultiMatMeshBuilder("Mesh_BellowsBeam", mats)
    pv_bellows.add_cylinder("bronze_cast", 0.032, 0.032, 0.60, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_bellows.add_box("copper_coil", (0.40, 0.10, 0.34), (0.0, 0.10, 0.16))
    pv_bellows.add_box("bronze_cast", (0.10, 0.06, 0.46), (0.0, 0.18, 0.24))
    # Suspended bismuth flux crucible hoisted above hearth (braided silk cord engages crane jib through +-14 cm hoist)
    pv_cruc = MultiMatMeshBuilder("Mesh_Crucible", mats)
    pv_cruc.add_tube_between("silk_indigo", (0.0, 0.50, 0.0), (0.0, 0.12, 0.0), 0.012, 0.012, n_seg=6)
    pv_cruc.add_cylinder("bismuth_irid", 0.18, 0.14, 0.26, n_seg=12, center=(0.0, 0.0, 0.0))
    pv_cruc.add_annulus("copper_coil", 0.19, 0.23, -0.03, 0.03, n_seg=16, axis="y", offset=(0.0, 0.06, 0.0))
    out.append(("seers", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BellowsBeam", translation=(-1.05, 1.38, 0.15), visual=pv_bellows),
            SceneNodeSpec(name="Pivot_BucketRope", translation=(-0.42, 1.56, -0.10), visual=pv_cruc),
            SceneNodeSpec(name="Socket_HearthGlow", translation=(-0.42, 1.24, -0.10)),
        ] + _op_children(sid, (0.18, 0.0, 1.42), (2.60, 1.95, 1.90))
    )))

    # 2. seer_future_flux_receiver_array_rig (0% iron)
    sid = "seer_future_flux_receiver_array_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("basalt_dark", 1.35, 1.24, 0.24, n_seg=8, smooth=False, center=(0.0, 0.12, 0.0))
    st.add_cylinder("nephrite_jade", 0.92, 0.84, 0.22, n_seg=8, smooth=False, center=(0.0, 0.35, 0.0))
    st.add_cylinder("bronze_cast", 0.34, 0.28, 0.88, n_seg=16, center=(0.0, 0.90, -0.10))
    # Central stationary non-ferrous bronze trunnion spindle rising to dish pivot at (0.0, 2.28, -0.10)
    st.add_cylinder("bronze_cast", 0.052, 0.045, 1.00, n_seg=14, center=(0.0, 1.80, -0.10))
    st.add_quad_panel("plaque_seer", 0.46, 0.38, (0.0, 0.82, 0.28))
    pv_yaw = MultiMatMeshBuilder("Mesh_TurretYaw", mats)
    pv_yaw.add_annulus("bronze_cast", 0.085, 0.24, -0.04, 0.04, n_seg=18, axis="y", offset=(0.0, 0.0, 0.0))
    for sx in (-1.0, 1.0):
        pv_yaw.add_polyline_tube("copper_coil", [(sx * 0.22, 0.04, 0.0), (sx * 0.62, 0.36, 0.0), (sx * 0.72, 0.72, 0.0)], 0.034, n_seg=10)
    pv_dish = MultiMatMeshBuilder("Mesh_ReceiverDish", mats)
    pv_dish.add_cylinder("bronze_cast", 0.036, 0.036, 0.16, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    pv_dish.add_lathe("copper_coil", [(0.02, 0.0), (0.34, 0.08), (0.58, 0.24), (0.64, 0.30)], n_seg=24, offset=(0.0, 0.06, 0.08), rot=rot_x(math.pi * 0.35))
    pv_dish.add_crystal_prism("flux_cyan_glow", (0.0, 0.18, 0.30), (0.0, 0.4, 0.9), 0.09, 0.28, n_sides=6)
    out.append(("seers", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_TurretYaw", translation=(0.0, 1.40, -0.10), visual=pv_yaw),
            SceneNodeSpec(name="Pivot_ElevationTrunnion", translation=(0.0, 2.28, -0.10), visual=pv_dish),
            SceneNodeSpec(name="Socket_FluxCoreGlow", translation=(0.0, 2.38, 0.18)),
        ] + _op_children(sid, (0.0, 0.0, 1.52), (2.70, 2.95, 2.70))
    )))

    # 3. seer_bismuth_anomaly_pendulum_shrine_rig (0% iron)
    sid = "seer_bismuth_anomaly_pendulum_shrine_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("basalt_dark", 1.28, 1.18, 0.20, n_seg=8, smooth=False, center=(0.0, 0.10, 0.0))
    st.add_cylinder("nephrite_jade", 0.96, 0.90, 0.18, n_seg=16, center=(0.0, 0.29, 0.0))
    # Twin bronze shrine arch pillars
    for sx in (-0.82, 0.82):
        st.add_cylinder("bronze_cast", 0.11, 0.09, 2.32, n_seg=12, center=(sx, 1.54, 0.0))
        st.add_annulus("copper_coil", 0.10, 0.15, -0.04, 0.04, n_seg=14, axis="y", offset=(sx, 2.55, 0.0))
    st.add_box("bronze_cast", (1.92, 0.16, 0.24), (0.0, 2.78, 0.0))
    st.add_box("nephrite_jade", (1.42, 0.12, 0.30), (0.0, 2.92, 0.0))
    st.add_cylinder("bronze_cast", 0.06, 0.06, 0.08, n_seg=12, center=(0.0, 2.68, 0.0))
    st.add_cylinder("bronze_cast", 0.08, 0.08, 0.06, n_seg=14, center=(0.0, 0.40, 0.0))
    # Swinging stepped bismuth pendulum suspended from arch crown
    pv_pend = MultiMatMeshBuilder("Mesh_Pendulum", mats)
    pv_pend.add_tube_between("silk_indigo", (0.0, 0.0, 0.0), (0.0, -1.52, 0.0), 0.014, 0.014, n_seg=8)
    for dy, rr in ((-1.46, 0.16), (-1.58, 0.20), (-1.70, 0.14), (-1.80, 0.08)):
        pv_pend.add_box("bismuth_irid", (rr * 2.0, 0.10, rr * 2.0), (0.0, dy, 0.0))
    # Rotating vernier compass dial on shrine plinth
    pv_dial = MultiMatMeshBuilder("Mesh_VernierDial", mats)
    pv_dial.add_cylinder("bronze_cast", 0.56, 0.56, 0.05, n_seg=24, center=(0.0, 0.02, 0.0))
    pv_dial.add_annulus("gold_trim", 0.42, 0.52, -0.03, 0.03, n_seg=24, axis="y", offset=(0.0, 0.05, 0.0))
    out.append(("seers", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BalanceBeam", translation=(0.0, 2.66, 0.0), visual=pv_pend),
            SceneNodeSpec(name="Pivot_CrownGear", translation=(0.0, 0.44, 0.0), visual=pv_dial),
            SceneNodeSpec(name="Socket_ShrineGlow", translation=(0.0, 0.92, 0.0)),
        ] + _op_children(sid, (0.0, 0.0, 1.48), (2.56, 3.05, 2.56))
    )))

    # 4. seer_harbour_flux_calibration_pillar_rig (0% iron)
    sid = "seer_harbour_flux_calibration_pillar_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("basalt_dark", 1.15, 1.02, 0.28, n_seg=8, smooth=False, center=(0.0, 0.14, 0.0))
    st.add_cylinder("nephrite_jade", 0.44, 0.30, 1.66, n_seg=8, smooth=False, center=(0.0, 1.11, 0.0))
    # Central slender bronze spindle above y=1.94 so both diamagnetic rings engage Base via bronze hubs & radial spokes!
    st.add_cylinder("bronze_cast", 0.055, 0.048, 0.80, n_seg=14, center=(0.0, 2.30, 0.0))
    st.add_annulus("bronze_cast", 0.42, 0.52, -0.06, 0.06, n_seg=20, axis="y", offset=(0.0, 0.46, 0.0))
    st.add_quad_panel("plaque_seer", 0.44, 0.44, (0.0, 1.12, 0.44))
    # Counter-rotating diamagnetic alignment rings around upper spindle
    pv_ring1 = MultiMatMeshBuilder("Mesh_RingOuter", mats)
    pv_ring1.add_cylinder("bronze_cast", 0.08, 0.08, 0.08, n_seg=14, center=(0.0, 0.0, 0.0))
    for k in range(4):
        ang = k * TAU / 4.0
        pv_ring1.add_tube_between("copper_coil", (math.cos(ang) * 0.08, 0.0, math.sin(ang) * 0.08), (math.cos(ang) * 0.58, 0.0, math.sin(ang) * 0.58), 0.020, 0.018, n_seg=8)
    pv_ring1.add_annulus("bronze_cast", 0.58, 0.68, -0.05, 0.05, n_seg=28, axis="y", offset=(0.0, 0.0, 0.0))
    pv_ring2 = MultiMatMeshBuilder("Mesh_RingInner", mats)
    pv_ring2.add_cylinder("bismuth_irid", 0.075, 0.075, 0.08, n_seg=14, center=(0.0, 0.0, 0.0))
    for k in range(4):
        ang = k * TAU / 4.0 + math.pi * 0.25
        pv_ring2.add_tube_between("bismuth_irid", (math.cos(ang) * 0.075, 0.0, math.sin(ang) * 0.075), (math.cos(ang) * 0.46, 0.0, math.sin(ang) * 0.46), 0.018, 0.016, n_seg=8)
    pv_ring2.add_annulus("bismuth_irid", 0.46, 0.54, -0.04, 0.04, n_seg=24, axis="y", offset=(0.0, 0.0, 0.0))
    pv_ring2.add_crystal_prism("flux_cyan_glow", (0.0, 0.08, 0.0), (0.0, 1.0, 0.0), 0.12, 0.44, n_sides=6)
    out.append(("seers", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_CrownGear", translation=(0.0, 2.06, 0.0), visual=pv_ring1),
            SceneNodeSpec(name="Pivot_GlobeRing", translation=(0.0, 2.66, 0.0), visual=pv_ring2),
            SceneNodeSpec(name="Socket_BeaconGlow", translation=(0.0, 3.12, 0.0)),
        ] + _op_children(sid, (0.0, 0.0, 1.46), (2.30, 3.40, 2.30))
    )))

    # 5. seer_probability_punch_tape_console_rig (0% iron! 80-99% p(doom) dial needle,
    #    superconductor copper busbars, slow punch-tape feed reel)
    sid = "seer_probability_punch_tape_console_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_dark", (2.30, 0.16, 1.42), (0.0, 0.08, 0.0))
    # Main non-ferrous bronze-and-nephrite console cabinet
    st.add_box("nephrite_jade", (1.76, 1.02, 0.76), (0.0, 0.67, -0.08))
    st.add_box("bronze_cast", (1.84, 0.08, 0.84), (0.0, 1.22, -0.08))
    # Raised angled p(doom) instrument hood on top-center + dial spindle boss + right reel stanchion
    st.add_box("bronze_cast", (0.78, 0.62, 0.42), (0.0, 1.56, -0.20))
    st.add_cylinder("bronze_cast", 0.045, 0.045, 0.08, n_seg=12, axis="z", center=(0.0, 1.50, 0.04))
    st.add_box("bronze_cast", (0.10, 0.34, 0.10), (0.66, 1.39, -0.02))
    st.add_cylinder("bronze_cast", 0.042, 0.042, 0.10, n_seg=12, axis="z", center=(0.66, 1.52, 0.04))
    st.add_quad_panel("plaque_pdoom", 0.66, 0.52, (0.0, 1.56, 0.03))
    # Twin heavy copper superconductor busbars arcing across top & sides
    for sx in (-0.64, 0.64):
        st.add_polyline_tube("copper_coil", [(sx, 1.24, -0.28), (sx, 1.78, -0.28), (sx * 0.65, 1.98, -0.20)], 0.038, n_seg=12)
        st.add_annulus("bismuth_irid", 0.045, 0.078, -0.025, 0.025, n_seg=14, axis="y", offset=(sx, 1.54, -0.28))
    # Perforated ivory punch-tape bridge across console deck
    st.add_box("punch_tape", (0.86, 0.015, 0.16), (0.0, 1.27, 0.14))
    # Hovering 80-99% p(doom) dial needle (driven by `pdoom_needle_z` mode!)
    pv_needle = MultiMatMeshBuilder("Mesh_PdoomNeedle", mats)
    pv_needle.add_cylinder("gold_trim", 0.035, 0.035, 0.06, n_seg=14, axis="z", center=(0.0, 0.0, -0.01))
    pv_needle.add_box("hearth_ember", (0.022, 0.22, 0.016), (0.0, 0.11, 0.03))
    # Slow punch-tape feed spool drum on right side of console
    pv_drum = MultiMatMeshBuilder("Mesh_TapeFeedDrum", mats)
    pv_drum.add_cylinder("bronze_cast", 0.032, 0.032, 0.14, n_seg=12, axis="z", center=(0.0, 0.0, -0.06))
    pv_drum.add_cylinder("copper_coil", 0.18, 0.18, 0.12, n_seg=20, axis="z", center=(0.0, 0.0, 0.04))
    pv_drum.add_annulus("bronze_cast", 0.17, 0.22, -0.02, 0.10, n_seg=20, axis="z", offset=(0.0, 0.0, 0.0))
    out.append(("seers", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_PdoomNeedle", translation=(0.0, 1.50, 0.09), visual=pv_needle),
            SceneNodeSpec(name="Pivot_MainDrum", translation=(0.66, 1.52, 0.16), visual=pv_drum),
            SceneNodeSpec(name="Socket_ConsoleGlow", translation=(0.0, 1.88, 0.06)),
        ] + _op_children(sid, (0.0, 0.0, 1.28), (2.30, 2.08, 1.42))
    )))

    # 6. as_amber_seal_tally_vault_rig — Multi-party bond press & brushed paktong vault door
    sid = "as_amber_seal_tally_vault_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_dark", (2.80, 0.20, 1.80), (0.0, 0.10, 0.0))
    # Left side: Recessed brushed paktong escrow vault chamber (open front mouth so door_osc_y swings freely!)
    st.add_box("paktong_brushed", (1.16, 1.72, 0.56), (-0.64, 1.06, -0.37))
    st.add_box("paktong_brushed", (0.12, 1.72, 0.48), (-1.16, 1.06, 0.15))
    st.add_box("paktong_brushed", (0.12, 1.72, 0.48), (-0.12, 1.06, 0.15))
    st.add_box("paktong_brushed", (0.92, 0.08, 0.48), (-0.64, 0.24, 0.15))
    st.add_box("paktong_brushed", (0.92, 0.36, 0.48), (-0.64, 1.74, 0.15))
    st.add_cylinder("paktong_brushed", 0.036, 0.036, 1.32, n_seg=12, center=(-1.12, 0.90, 0.42))
    st.add_box("nephrite_jade", (1.24, 0.12, 1.10), (-0.64, 1.98, -0.14))
    st.add_quad_panel("plaque_amber", 0.42, 0.32, (-0.64, 1.74, 0.41))
    # Right side: Multi-party bond press twin uprights & crosshead (decoupled platen & lever!)
    for sx in (0.28, 1.18):
        st.add_box("paktong_brushed", (0.14, 1.66, 0.22), (sx, 1.03, -0.06))
    st.add_box("paktong_brushed", (1.06, 0.18, 0.28), (0.73, 1.88, -0.06))
    st.add_cylinder("paktong_brushed", 0.10, 0.10, 0.08, n_seg=14, center=(0.73, 2.00, -0.06))
    st.add_box("nephrite_jade", (0.64, 0.58, 0.56), (0.73, 0.49, -0.06))
    # Decoupled vertical bond-press platen block (`Pivot_PlatenBlock` -> `platen_drop_y`, central screw engages crosshead!)
    pv_platen = MultiMatMeshBuilder("Mesh_PlatenBlock", mats)
    pv_platen.add_cylinder("paktong_brushed", 0.038, 0.038, 0.72, n_seg=12, center=(0.0, 0.34, 0.0))
    pv_platen.add_box("gold_trim", (0.48, 0.16, 0.40), (0.0, 0.0, 0.0))
    pv_platen.add_cylinder("amber_seal_glow", 0.12, 0.12, 0.06, n_seg=18, center=(0.0, -0.11, 0.0))
    # Decoupled front-arc press lever bar (`Pivot_PullBar` -> `press_bar_y`) seated on crosshead boss
    pv_bar = MultiMatMeshBuilder("Mesh_PullBar", mats)
    pv_bar.add_cylinder("paktong_brushed", 0.075, 0.075, 0.08, n_seg=14, center=(0.0, 0.0, 0.0))
    pv_bar.add_tube_between("paktong_brushed", (0.0, 0.0, 0.0), (0.0, 0.0, 0.56), 0.026, 0.026, n_seg=10)
    pv_bar.add_sphere("amber_seal_glow", 0.055, center=(0.0, 0.0, 0.58))
    # Hinged paktong vault door on left cabinet (`Pivot_FireboxDoor` -> `door_osc_y`)
    pv_door = MultiMatMeshBuilder("Mesh_VaultDoor", mats)
    pv_door.add_cylinder("paktong_brushed", 0.026, 0.026, 1.18, n_seg=10, center=(0.0, 0.0, 0.0))
    pv_door.add_box("paktong_brushed", (0.76, 1.14, 0.05), (0.44, 0.0, 0.02))
    pv_door.add_cylinder("amber_seal_glow", 0.15, 0.15, 0.04, n_seg=20, axis="z", center=(0.44, 0.0, 0.055))
    out.append(("amber_seal", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_PlatenBlock", translation=(0.73, 1.24, -0.06), visual=pv_platen),
            SceneNodeSpec(name="Pivot_PullBar", translation=(0.73, 2.07, -0.06), visual=pv_bar),
            SceneNodeSpec(name="Pivot_FireboxDoor", translation=(-1.10, 0.90, 0.43), visual=pv_door),
            SceneNodeSpec(name="Socket_SealGlow", translation=(-0.64, 1.56, 0.52)),
        ] + _op_children(sid, (0.28, 0.0, 1.46), (2.80, 2.15, 1.80))
    )))

    return out


def build_all_4_setpieces(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec]]:
    out: List[Tuple[str, SceneNodeSpec]] = []

    # 1. Seer_ExtraplanarAnomalyMonolith (0% iron)
    m = MultiMatMeshBuilder("Seer_ExtraplanarAnomalyMonolith", mats)
    m.add_cylinder("basalt_dark", 1.10, 0.92, 0.24, n_seg=8, smooth=False, center=(0.0, 0.12, 0.0))
    m.add_box("basalt_dark", (0.58, 2.45, 0.36), (0.0, 1.40, 0.0), rot=rot_z(0.08))
    m.add_annulus("nephrite_jade", 0.42, 0.54, -0.06, 0.06, n_seg=18, axis="y", offset=(0.0, 0.92, 0.0))
    m.add_annulus("bismuth_irid", 0.50, 0.60, -0.05, 0.05, n_seg=20, axis="y", offset=(0.0, 1.78, 0.0), rot=rot_x(0.24))
    m.add_crystal_prism("flux_cyan_glow", (0.0, 2.48, 0.0), (0.0, 1.0, 0.0), 0.16, 0.52, n_sides=6)
    col = build_convex_box_collider((1.60, 2.95, 1.40), 0.0)
    out.append(("seers", SceneNodeSpec(name="Seer_ExtraplanarAnomalyMonolith", visual=m, children=[SceneNodeSpec(name="Seer_ExtraplanarAnomalyMonolith-convcolonly", collider=col)])))

    # 2. Seer_CompassHillsFluxCairn (0% iron)
    m = MultiMatMeshBuilder("Seer_CompassHillsFluxCairn", mats)
    for yi, ri, hi in ((0.16, 0.78, 0.32), (0.48, 0.62, 0.32), (0.78, 0.46, 0.28), (1.04, 0.32, 0.24)):
        m.add_cylinder("slate_hills", ri, ri * 0.88, hi, n_seg=7, smooth=False, center=(0.0, yi, 0.0))
    m.add_cylinder("bronze_cast", 0.22, 0.16, 0.18, n_seg=14, center=(0.0, 1.25, 0.0))
    m.add_crystal_prism("nephrite_jade", (0.0, 1.34, 0.0), (0.0, 1.0, 0.0), 0.10, 0.48, n_sides=4)
    m.add_annulus("copper_coil", 0.28, 0.34, -0.03, 0.03, n_seg=18, axis="y", offset=(0.0, 1.42, 0.0))
    col = build_convex_box_collider((1.56, 1.82, 1.56), 0.0)
    out.append(("seers", SceneNodeSpec(name="Seer_CompassHillsFluxCairn", visual=m, children=[SceneNodeSpec(name="Seer_CompassHillsFluxCairn-convcolonly", collider=col)])))

    # 3. Seer_WayfinderPlumbBench (0% iron)
    m = MultiMatMeshBuilder("Seer_WayfinderPlumbBench", mats)
    m.add_box("basalt_dark", (1.72, 0.14, 0.76), (0.0, 0.07, 0.0))
    for sx in (-0.64, 0.64):
        m.add_box("basalt_dark", (0.22, 0.44, 0.56), (sx, 0.36, 0.0))
    m.add_box("nephrite_jade", (1.62, 0.10, 0.58), (0.0, 0.63, 0.0))
    # Bronze plumb arch rising behind bench
    for sx in (-0.42, 0.42):
        m.add_cylinder("bronze_cast", 0.045, 0.040, 1.22, n_seg=10, center=(sx, 1.24, -0.20))
    m.add_box("bronze_cast", (0.94, 0.08, 0.10), (0.0, 1.85, -0.20))
    m.add_tube_between("silk_indigo", (0.0, 1.81, -0.20), (0.0, 1.18, -0.20), 0.008, 0.008, n_seg=6)
    m.add_box("bismuth_irid", (0.14, 0.14, 0.14), (0.0, 1.12, -0.20))
    m.add_quad_panel("plaque_seer", 0.42, 0.32, (0.0, 1.52, -0.14))
    col = build_convex_box_collider((1.76, 1.90, 0.80), 0.0)
    out.append(("seers", SceneNodeSpec(name="Seer_WayfinderPlumbBench", visual=m, children=[SceneNodeSpec(name="Seer_WayfinderPlumbBench-convcolonly", collider=col)])))

    # 4. AmberSeal_CustomsLienPlaque
    m = MultiMatMeshBuilder("AmberSeal_CustomsLienPlaque", mats)
    m.add_box("basalt_dark", (1.10, 0.20, 0.90), (0.0, 0.10, 0.0))
    m.add_cylinder("paktong_brushed", 0.22, 0.18, 1.72, n_seg=12, center=(0.0, 1.06, 0.0))
    m.add_box("nephrite_jade", (0.86, 0.72, 0.14), (0.0, 1.48, 0.16))
    m.add_quad_panel("plaque_amber", 0.72, 0.58, (0.0, 1.48, 0.24))
    m.add_sphere("amber_seal_glow", 0.14, center=(0.0, 2.02, 0.0))
    col = build_convex_box_collider((1.12, 2.16, 0.92), 0.0)
    out.append(("amber_seal", SceneNodeSpec(name="AmberSeal_CustomsLienPlaque", visual=m, children=[SceneNodeSpec(name="AmberSeal_CustomsLienPlaque-convcolonly", collider=col)])))

    return out


def main() -> None:
    print("=== Building 6 Seers/Amber Seal 1K-PBR Hero Stations + 4 Trailside Setpieces ===")
    STATION_OUT_DIR.mkdir(parents=True, exist_ok=True)
    SETPIECE_OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    mats = build_materials()

    stations = build_all_6_stations(mats)
    assert len(stations) == 6
    for idx, (cult, sid, root_spec) in enumerate(stations, 1):
        audit_station_16_phases_connected(sid, root_spec)
        out_p = STATION_OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, sid, [root_spec], mats, "build_seers_amber_stations_and_setpieces.py"
        )
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]} != 0"
        assert_glb_100pct_pbr(out_p)
        print(
            f"  [Station {idx}/6] {sid + '.glb':<48} | {tris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f} | {nbytes / 1024.0:6.1f} KB"
        )

    setpieces = build_all_4_setpieces(mats)
    assert len(setpieces) == 4
    root_specs = [sp for _, sp in setpieces]
    sp_tris, sp_bytes, sp_stats = export_pbr_setpieces_glb(
        SETPIECE_OUT_GLB,
        "seers_amber_trailside_kit",
        root_specs,
        mats,
        "build_seers_amber_stations_and_setpieces.py",
    )
    assert_glb_100pct_pbr(SETPIECE_OUT_GLB)
    for idx, (rname, rtris, bmin, bmax) in enumerate(sp_stats, 1):
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]} != 0"
        print(
            f"  [Setpiece {idx}/4] {rname:<40} | {rtris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f}"
        )
    print(f"[OK] Exported 6 stations + 4 trailside setpieces ({sp_bytes / (1024.0 * 1024.0):.2f} MB kit) — 100% 1K PBR, 0% Seer iron!")


if __name__ == "__main__":
    main()
