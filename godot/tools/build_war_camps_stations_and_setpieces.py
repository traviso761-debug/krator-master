#!/usr/bin/env python3
"""
godot/tools/build_war_camps_stations_and_setpieces.py
Deterministic 100%-1K-PBR Procedural Builder for Wave #8 — War & War Camps:

  A. 6 Multi-Node Animated Hero Stations (`godot/data/stations/war_camps/<sid>.glb`):
     1. war_camp_mobile_forge_wain_rig.glb
     2. war_siege_ballista_windlass_rig.glb
     3. war_camp_kazan_field_kitchen_rig.glb
     4. war_chirurgeon_triage_tent_table_rig.glb
     5. war_principia_command_map_table_rig.glb
     6. war_legion_cornu_muster_post_rig.glb

  B. 6 Grounded War-Camp Fortification & Siege Setpieces (`godot/data/props/world/war_camps_fortification_kit.glb`):
     1. WarCamp_CastraPalisadeAndGate
     2. WarCamp_GabionArtilleryRedoubt
     3. WarCamp_ChevauxAndMantletLine
     4. WarCamp_WheeledFieldBattery
     5. WarCamp_RoofedBatteringRam
     6. WarCamp_CounterweightTrebuchet

HARD CANON & TECHNICAL INVARIANTS:
  - 0% English text on tactical maps, standards, or shields (pure geometric contours,
    flanking arrows, sunbursts, crossed spears, and laurel wreaths).
  - Grounded `min_y == 0.0000`, `Op_0` + `Anchor_Operator_0` + `Anchor_Player` markers,
    `*-convcolonly` colliders, 16-phase kinematic clearance (`min_clr >= 0.030 m`),
    and `assert_glb_100pct_pbr()` on every exported `.glb`.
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

STATION_OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "war_camps"
SETPIECE_OUT_GLB = REPO_ROOT / "godot" / "data" / "props" / "world" / "war_camps_fortification_kit.glb"


def _paint_tactical_relief_map(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Sand-and-parchment theater relief map w/ river course, contour rings & flanking chevrons (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    parch = (212, 194, 156)
    brass = (186, 142, 58)
    river = (48, 96, 128)
    crimson = (164, 42, 34)
    sepia = (106, 78, 48)

    dc.rectangle([10, 10, S - 10, S - 10], fill=parch, outline=brass, width=20)
    dh.rectangle([10, 10, S - 10, S - 10], outline=232, width=20)
    # Topographic hill contour ovals
    for rx, ry, cx, cy in ((180, 120, int(S * 0.34), int(S * 0.38)), (150, 110, int(S * 0.70), int(S * 0.64))):
        for k in range(3):
            s = 1.0 - 0.26 * k
            dc.ellipse([cx - rx * s, cy - ry * s, cx + rx * s, cy + ry * s], outline=sepia, width=6)
            dh.ellipse([cx - rx * s, cy - ry * s, cx + rx * s, cy + ry * s], outline=180 + k * 20, width=6)
    # Winding river channel
    riv_pts = [(int(S * 0.12), int(S * 0.76)), (int(S * 0.38), int(S * 0.58)), (int(S * 0.60), int(S * 0.46)), (int(S * 0.88), int(S * 0.22))]
    dc.line(riv_pts, fill=river, width=28)
    dh.line(riv_pts, fill=86, width=28)
    # Tactical unit block rectangles & crimson pincer chevrons
    for bx, by in ((int(S * 0.28), int(S * 0.72)), (int(S * 0.48), int(S * 0.76))):
        dc.rectangle([bx - 34, by - 18, bx + 34, by + 18], fill=crimson, outline=brass, width=4)
        dh.rectangle([bx - 34, by - 18, bx + 34, by + 18], fill=215)
    dc.polygon([(int(S * 0.66), int(S * 0.30)), (int(S * 0.74), int(S * 0.38)), (int(S * 0.62), int(S * 0.40))], fill=crimson)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def _paint_cohort_vexillum(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Crimson-and-gold cohort vexillum cloth w/ sunburst & laurel wreath motif (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    crimson = (148, 30, 26)
    gold = (224, 178, 62)
    ivory = (238, 228, 204)

    dc.rectangle([12, 12, S - 12, S - 12], fill=crimson, outline=gold, width=24)
    dh.rectangle([12, 12, S - 12, S - 12], outline=230, width=24)
    cx, cy = S // 2, S // 2
    dc.ellipse([cx - 210, cy - 210, cx + 210, cy + 210], outline=gold, width=18)
    dh.ellipse([cx - 210, cy - 210, cx + 210, cy + 210], outline=228, width=18)
    for k in range(12):
        a = k * TAU / 12.0
        r_tip = 165 if (k % 2 == 0) else 115
        p0 = (cx + math.cos(a - 0.14) * 52, cy + math.sin(a - 0.14) * 52)
        p1 = (cx + math.cos(a) * r_tip, cy + math.sin(a) * r_tip)
        p2 = (cx + math.cos(a + 0.14) * 52, cy + math.sin(a + 0.14) * 52)
        dc.polygon([p0, p1, p2], fill=gold)
        dh.polygon([p0, p1, p2], fill=232)
    dc.ellipse([cx - 56, cy - 56, cx + 56, cy + 56], fill=ivory, outline=gold, width=10)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.80


def build_materials() -> Dict[str, PBRMatSpec]:
    return {
        "oak_heavy": PBRMatSpec("oak_heavy", "wood.medieval_wood", tint=(0.56, 0.42, 0.28), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.75, out_res=1024),
        "pine_timber": PBRMatSpec("pine_timber", "wood.timber", tint=(0.70, 0.55, 0.36), keep=0.58, rough_bias=0.08, metallic=0.0, tile_m=0.80, out_res=1024),
        "tarred_wood": PBRMatSpec("tarred_wood", "wood.tarred", tint=(0.30, 0.24, 0.20), keep=0.56, rough_bias=0.05, metallic=0.0, tile_m=0.80, out_res=1024),
        "wicker_gabion": PBRMatSpec("wicker_gabion", "reed.mat.woven", tint=(0.66, 0.52, 0.32), keep=0.60, rough_bias=0.10, metallic=0.0, tile_m=0.55, out_res=1024),
        "earth_berm": PBRMatSpec("earth_berm", "wall.barricade.earth_timber", tint=(0.48, 0.39, 0.29), keep=0.62, rough_bias=0.14, metallic=0.0, tile_m=0.90, out_res=1024),
        "wet_hide": PBRMatSpec("wet_hide", "leather.cuir_bouilli", tint=(0.44, 0.31, 0.22), keep=0.55, rough_bias=-0.04, metallic=0.0, tile_m=0.65, out_res=1024),
        "canvas_tent": PBRMatSpec("canvas_tent", "cloth.canvas.sail", tint=(0.82, 0.77, 0.66), keep=0.55, rough_bias=0.10, metallic=0.0, tile_m=0.60, out_res=1024),
        "linen_clean": PBRMatSpec("linen_clean", "cloth.canvas", tint=(0.90, 0.88, 0.82), keep=0.50, rough_bias=0.08, metallic=0.0, tile_m=0.50, out_res=1024),
        "crimson_cloth": PBRMatSpec("crimson_cloth", "cloth.canvas.sail", tint=(0.64, 0.16, 0.14), keep=0.52, rough_bias=0.06, metallic=0.0, tile_m=0.55, out_res=1024),
        "rope_hemp": PBRMatSpec("rope_hemp", "bark.cord.braided", tint=(0.72, 0.61, 0.40), keep=0.58, rough_bias=0.12, metallic=0.0, tile_m=0.35, out_res=1024),
        "iron_forged": PBRMatSpec("iron_forged", "metal.iron", tint=(0.30, 0.32, 0.35), keep=0.55, rough_bias=0.02, metallic=0.88, tile_m=0.55, out_res=1024),
        "steel_bright": PBRMatSpec("steel_bright", "metal.steel.hammered", tint=(0.66, 0.70, 0.74), keep=0.52, rough_bias=-0.08, metallic=0.93, tile_m=0.50, out_res=1024),
        "bronze_gun": PBRMatSpec("bronze_gun", "metal.bronze.cast", tint=(0.72, 0.54, 0.26), keep=0.55, rough_bias=-0.06, metallic=0.92, tile_m=0.55, out_res=1024),
        "brass_trim": PBRMatSpec("brass_trim", "metal.brass.burnished", tint=(0.86, 0.68, 0.28), keep=0.50, rough_bias=-0.12, metallic=0.95, tile_m=0.45, out_res=1024),
        "copper_kazan": PBRMatSpec("copper_kazan", "metal.copper.mantra", tint=(0.80, 0.44, 0.24), keep=0.54, rough_bias=-0.08, metallic=0.93, tile_m=0.50, out_res=1024),
        "stone_base": PBRMatSpec("stone_base", "stone.fortress.block", tint=(0.48, 0.47, 0.45), keep=0.60, rough_bias=0.08, metallic=0.0, tile_m=0.85, out_res=1024),
        "grind_stone": PBRMatSpec("grind_stone", "rock.sandstone", tint=(0.68, 0.64, 0.56), keep=0.58, rough_bias=0.12, metallic=0.0, tile_m=0.55, out_res=1024),
        "ember_glow": PBRMatSpec("ember_glow", "ground.mushroom.glow", tint=(0.96, 0.46, 0.14), keep=0.35, rough_bias=-0.10, metallic=0.0, emissive_factor=[1.75, 0.58, 0.14], tile_m=0.40, out_res=1024),
        "plaque_map": PBRMatSpec("plaque_map", "paper.parchment", tint=(0.90, 0.86, 0.78), keep=0.25, rough_bias=0.04, metallic=0.0, wrap_repeat=False, out_res=1024, painter=_paint_tactical_relief_map),
        "plaque_vexillum": PBRMatSpec("plaque_vexillum", "cloth.canvas.sail", tint=(0.85, 0.85, 0.85), keep=0.22, rough_bias=0.04, metallic=0.10, wrap_repeat=False, out_res=1024, painter=_paint_cohort_vexillum),
    }


def _op_children(sid: str, op_pos: Tuple[float, float, float], col_size: Tuple[float, float, float]) -> List[SceneNodeSpec]:
    col = build_convex_box_collider(col_size, 0.0)
    return [
        SceneNodeSpec(name=f"{sid}-convcolonly", collider=col),
        SceneNodeSpec(name="Op_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Operator_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Player", translation=(op_pos[0], op_pos[1], op_pos[2] + 0.35)),
    ]


def _spoked_wheel(mb: MultiMatMeshBuilder, rim_mat: str, tire_mat: str, hub_mat: str, radius: float, width: float, cx: float, cy: float, cz: float, n_spokes: int = 8) -> None:
    mb.add_annulus(tire_mat, radius - 0.035, radius, cx - width * 0.5, cx + width * 0.5, n_seg=18, axis="x", offset=(0.0, cy, cz))
    mb.add_annulus(rim_mat, radius - 0.085, radius - 0.035, cx - width * 0.45, cx + width * 0.45, n_seg=18, axis="x", offset=(0.0, cy, cz))
    mb.add_cylinder(hub_mat, 0.075, 0.075, width * 1.4, n_seg=12, axis="x", center=(cx, cy, cz))
    for k in range(n_spokes):
        a = k * TAU / n_spokes
        mb.add_tube_between(rim_mat, (cx, cy, cz), (cx, cy + math.cos(a) * (radius - 0.06), cz + math.sin(a) * (radius - 0.06)), 0.020, 0.016, n_seg=6)


def build_all_6_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec]]:
    out: List[Tuple[str, SceneNodeSpec]] = []

    # 1. war_camp_mobile_forge_wain_rig (CONNECTED AXLE-TREES, BELLOWS CLEVIS & GRINDSTONE TROUGH!)
    sid = "war_camp_mobile_forge_wain_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("stone_base", (3.20, 0.14, 2.20), (0.0, 0.07, 0.0))
    for sz in (-0.64, 0.56):
        st.add_box("oak_heavy", (1.76, 0.12, 0.14), (0.0, 0.56, sz))
        st.add_box("oak_heavy", (1.34, 0.16, 0.14), (0.0, 0.68, sz))
        for sx in (-0.86, 0.86):
            _spoked_wheel(st, "oak_heavy", "iron_forged", "brass_trim", 0.42, 0.09, sx, 0.56, sz, n_spokes=8)
    st.add_box("oak_heavy", (1.62, 0.16, 1.86), (0.0, 0.82, -0.04))
    st.add_box("stone_base", (0.78, 0.36, 0.78), (-0.32, 1.08, 0.10))
    st.add_sphere("ember_glow", 0.24, center=(-0.32, 1.28, 0.10), scale_xyz=(1.0, 0.45, 1.0))
    st.add_cylinder("oak_heavy", 0.24, 0.22, 0.58, n_seg=12, center=(0.98, 0.43, 0.38))
    st.add_box("iron_forged", (0.48, 0.22, 0.18), (0.98, 0.83, 0.38))
    # Bellows frame post w/ iron clevis at (-0.64, 1.62, -0.78) + leather bellows bag & iron tuyere
    st.add_box("oak_heavy", (0.12, 0.76, 0.12), (-0.64, 1.26, -0.78))
    for sz_c in (-0.85, -0.71):
        st.add_box("iron_forged", (0.10, 0.14, 0.03), (-0.64, 1.64, sz_c))
    st.add_box("wet_hide", (0.50, 0.24, 0.44), (-0.32, 1.02, -0.58))
    st.add_tube_between("iron_forged", (-0.32, 1.04, -0.36), (-0.32, 1.08, -0.26), 0.035, 0.028, n_seg=8)
    # Mounted oak grindstone water-trough & twin axle uprights on right side of bed (x=0.38..0.74, z=-0.52)
    st.add_box("tarred_wood", (0.40, 0.14, 0.66), (0.56, 0.97, -0.52))
    for gx_u in (0.38, 0.74):
        st.add_box("oak_heavy", (0.06, 0.50, 0.12), (gx_u, 1.15, -0.52))

    pv_bellows = MultiMatMeshBuilder("Mesh_BellowsBeam", mats)
    pv_bellows.add_cylinder("iron_forged", 0.024, 0.024, 0.18, n_seg=8, axis="z", center=(0.0, 0.0, 0.0))
    pv_bellows.add_box("oak_heavy", (0.86, 0.07, 0.07), (0.28, 0.0, 0.0))
    pv_bellows.add_tube_between("iron_forged", (0.32, -0.02, 0.16), (0.32, -0.48, 0.20), 0.016, 0.016, n_seg=8)
    pv_bellows.add_sphere("brass_trim", 0.045, center=(0.72, 0.0, 0.0))

    pv_grind = MultiMatMeshBuilder("Mesh_Grindstone", mats)
    pv_grind.add_cylinder("iron_forged", 0.028, 0.028, 0.48, n_seg=10, axis="x", center=(0.02, 0.0, 0.0))
    pv_grind.add_cylinder("grind_stone", 0.23, 0.23, 0.08, n_seg=20, axis="x", center=(0.0, 0.0, 0.0))
    pv_grind.add_box("iron_forged", (0.03, 0.16, 0.03), (0.25, -0.06, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BalanceBeam", translation=(-0.64, 1.64, -0.78), visual=pv_bellows),
            SceneNodeSpec(name="Pivot_Flywheel", translation=(0.56, 1.32, -0.52), visual=pv_grind),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(-0.32, 1.36, 0.10)),
        ] + _op_children(sid, (0.24, 0.0, 1.48), (3.20, 1.95, 2.20))
    )))

    # 2. war_siege_ballista_windlass_rig (CONNECTED STOCK SLIDER, COMPOSITE BOWSTRING & REAR WINDLASS CHEEKS!)
    sid = "war_siege_ballista_windlass_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("oak_heavy", (2.80, 0.16, 3.10), (0.0, 0.08, 0.0))
    st.add_cylinder("oak_heavy", 0.24, 0.20, 0.84, n_seg=12, center=(0.0, 0.58, -0.10))
    for sx in (-0.68, 0.68):
        st.add_tube_between("oak_heavy", (sx, 0.16, 0.56), (0.0, 0.88, -0.10), 0.085, 0.075, n_seg=8)
        st.add_tube_between("oak_heavy", (sx, 0.16, -0.82), (0.0, 0.88, -0.10), 0.085, 0.075, n_seg=8)
    st.add_box("bronze_gun", (0.38, 0.14, 0.44), (0.0, 0.94, -0.10))
    st.add_box("oak_heavy", (0.26, 0.18, 2.30), (0.0, 1.05, 0.11))
    for sx_r in (-0.11, 0.11):
        st.add_box("bronze_gun", (0.04, 0.04, 1.96), (sx_r, 1.15, 0.04))
    st.add_box("oak_heavy", (1.56, 0.58, 0.36), (0.0, 1.16, -0.78))
    st.add_box("bronze_gun", (1.60, 0.07, 0.40), (0.0, 1.46, -0.78))
    st.add_box("bronze_gun", (1.60, 0.07, 0.40), (0.0, 0.86, -0.78))
    for sx in (-0.56, 0.56):
        st.add_cylinder("rope_hemp", 0.15, 0.15, 0.56, n_seg=16, center=(sx, 1.16, -0.78))
        for cy_cap in (0.84, 1.48):
            st.add_cylinder("bronze_gun", 0.17, 0.17, 0.05, n_seg=16, center=(sx, cy_cap, -0.78))
        tip_x = sx * 1.95
        st.add_tube_between("oak_heavy", (sx, 1.18, -0.78), (tip_x, 1.18, -0.14), 0.058, 0.032, n_seg=10)
        st.add_sphere("iron_forged", 0.036, center=(tip_x, 1.18, -0.14))
        st.add_tube_between("rope_hemp", (tip_x, 1.18, -0.14), (0.0, 1.18, 0.18), 0.016, 0.016, n_seg=8)
    for sx_c in (-0.18, 0.18):
        st.add_box("oak_heavy", (0.08, 0.48, 0.36), (sx_c, 1.24, 1.10))
        st.add_box("bronze_gun", (0.10, 0.12, 0.16), (sx_c, 1.40, 1.12))
    st.add_tube_between("rope_hemp", (0.0, 1.32, 1.06), (0.0, 1.17, 0.36), 0.018, 0.018, n_seg=8)

    pv_slider = MultiMatMeshBuilder("Mesh_RecoilCarriage", mats)
    pv_slider.add_box("brass_trim", (0.30, 0.08, 0.42), (0.0, 0.04, 0.0))
    pv_slider.add_box("iron_forged", (0.10, 0.07, 0.12), (0.0, 0.09, 0.06))
    pv_slider.add_tube_between("oak_heavy", (0.0, 0.09, 0.14), (0.0, 0.09, -0.46), 0.022, 0.020, n_seg=8)
    pv_slider.add_cylinder("steel_bright", 0.032, 0.005, 0.16, n_seg=8, axis="z", center=(0.0, 0.09, -0.54))

    pv_drum = MultiMatMeshBuilder("Mesh_WindlassDrum", mats)
    pv_drum.add_cylinder("iron_forged", 0.038, 0.038, 0.72, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    pv_drum.add_cylinder("rope_hemp", 0.092, 0.092, 0.24, n_seg=14, axis="x", center=(0.0, 0.0, 0.0))
    for sx in (-0.32, 0.32):
        pv_drum.add_cylinder("bronze_gun", 0.062, 0.062, 0.05, n_seg=12, axis="x", center=(sx, 0.0, 0.0))
        pv_drum.add_box("iron_forged", (0.035, 0.42, 0.035), (sx, 0.0, 0.0))
        pv_drum.add_box("iron_forged", (0.035, 0.035, 0.42), (sx, 0.0, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Recoil", translation=(0.0, 1.14, 0.16), visual=pv_slider),
            SceneNodeSpec(name="Pivot_Flywheel", translation=(0.0, 1.40, 1.12), visual=pv_drum),
        ] + _op_children(sid, (0.0, 0.0, 1.62), (2.80, 1.96, 3.10))
    )))

    # 3. war_camp_kazan_field_kitchen_rig (CONNECTED CRANE PINTLE, BAIL CHAIN & SOUP PADDLE!)
    sid = "war_camp_kazan_field_kitchen_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("stone_base", 1.48, 1.38, 0.18, n_seg=12, smooth=False, center=(0.0, 0.09, 0.0))
    st.add_annulus("stone_base", 0.52, 0.74, 0.0, 0.28, n_seg=16, axis="y", offset=(-0.18, 0.18, -0.08))
    st.add_sphere("ember_glow", 0.42, center=(-0.18, 0.28, -0.08), scale_xyz=(1.0, 0.32, 1.0))
    st.add_lathe("copper_kazan", [(0.0, 0.0), (0.46, 0.08), (0.56, 0.36), (0.52, 0.56), (0.58, 0.60)], n_seg=22, offset=(-0.18, 0.52, -0.08))
    st.add_cylinder("ember_glow", 0.48, 0.48, 0.03, n_seg=20, center=(-0.18, 1.02, -0.08))
    st.add_torus("iron_forged", 0.54, 0.022, n_maj=20, n_min=6, axis="z", arc0=0.0, arc1=math.pi, offset=(-0.18, 1.12, -0.08))
    st.add_cylinder("iron_forged", 0.065, 0.055, 2.12, n_seg=12, center=(-1.06, 1.24, -0.08))
    st.add_cylinder("brass_trim", 0.075, 0.075, 0.08, n_seg=12, center=(-1.06, 2.26, -0.08))
    st.add_box("oak_heavy", (0.72, 0.72, 0.56), (0.78, 0.54, 0.06))
    st.add_cylinder("pine_timber", 0.20, 0.18, 0.42, n_seg=14, center=(0.78, 1.11, 0.06))

    pv_crane = MultiMatMeshBuilder("Mesh_KettleJib", mats)
    pv_crane.add_cylinder("iron_forged", 0.072, 0.072, 0.12, n_seg=12, center=(0.0, 0.0, 0.0))
    pv_crane.add_box("iron_forged", (0.94, 0.07, 0.06), (0.47, 0.02, 0.0))
    pv_crane.add_tube_between("iron_forged", (0.04, -0.34, 0.0), (0.42, 0.0, 0.0), 0.024, 0.022, n_seg=8)
    pv_crane.add_tube_between("iron_forged", (0.88, 0.0, 0.0), (0.88, -0.51, 0.0), 0.020, 0.018, n_seg=8)
    pv_crane.add_torus("iron_forged", 0.042, 0.014, n_maj=10, n_min=5, axis="z", offset=(0.88, -0.53, 0.0))

    pv_paddle = MultiMatMeshBuilder("Mesh_StirPaddle", mats)
    pv_paddle.add_cylinder("oak_heavy", 0.028, 0.028, 0.58, n_seg=10, center=(0.0, 0.24, 0.0))
    pv_paddle.add_box("brass_trim", (0.34, 0.05, 0.05), (0.0, 0.52, 0.0))
    pv_paddle.add_box("oak_heavy", (0.18, 0.14, 0.03), (0.11, 0.12, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Jib", translation=(-1.06, 2.28, -0.08), visual=pv_crane),
            SceneNodeSpec(name="Pivot_WheelShaft", translation=(-0.18, 1.02, -0.08), visual=pv_paddle),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(-0.18, 0.40, -0.08)),
        ] + _op_children(sid, (0.0, 0.0, 1.48), (2.96, 2.50, 2.76))
    )))

    # 4. war_chirurgeon_triage_tent_table_rig (CONNECTED SURGICAL LAMP MAST & STERILIZER HINGED RIM!)
    sid = "war_chirurgeon_triage_tent_table_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("oak_heavy", (2.80, 0.14, 1.96), (0.0, 0.07, 0.0))
    for sx in (-0.68, 0.68):
        for sz in (-0.34, 0.34):
            st.add_box("oak_heavy", (0.10, 0.74, 0.10), (sx, 0.51, sz))
    st.add_box("oak_heavy", (1.68, 0.08, 0.86), (0.0, 0.92, 0.0))
    st.add_box("linen_clean", (1.58, 0.05, 0.78), (0.0, 0.98, 0.0))
    st.add_cylinder("linen_clean", 0.11, 0.11, 0.68, n_seg=14, axis="z", center=(-0.62, 1.08, 0.0))
    st.add_cylinder("brass_trim", 0.18, 0.14, 0.08, n_seg=14, center=(-1.02, 0.18, -0.58))
    st.add_cylinder("brass_trim", 0.052, 0.044, 2.16, n_seg=12, center=(-1.02, 1.24, -0.58))
    st.add_cylinder("brass_trim", 0.068, 0.068, 0.09, n_seg=14, center=(-1.02, 2.29, -0.58))
    st.add_cylinder("copper_kazan", 0.28, 0.26, 0.78, n_seg=16, center=(1.16, 0.53, -0.32))
    st.add_annulus("brass_trim", 0.25, 0.30, 0.89, 0.93, n_seg=18, axis="y", offset=(1.16, 0.0, -0.32))
    st.add_box("brass_trim", (0.07, 0.22, 0.06), (1.16, 1.01, -0.03))
    st.add_sphere("ember_glow", 0.18, center=(1.16, 0.90, -0.32), scale_xyz=(1.0, 0.35, 1.0))

    pv_boom = MultiMatMeshBuilder("Mesh_LampBoom", mats)
    pv_boom.add_cylinder("brass_trim", 0.064, 0.064, 0.12, n_seg=14, center=(0.0, 0.02, 0.0))
    pv_boom.add_sphere("brass_trim", 0.055, center=(0.0, 0.06, 0.0))
    pv_boom.add_tube_between("brass_trim", (0.0, 0.06, 0.0), (0.86, -0.10, 0.42), 0.026, 0.022, n_seg=10)
    pv_boom.add_cylinder("brass_trim", 0.024, 0.024, 0.12, n_seg=10, center=(0.86, -0.14, 0.42))
    pv_boom.add_cylinder("brass_trim", 0.18, 0.05, 0.14, n_seg=16, center=(0.86, -0.23, 0.42))
    pv_boom.add_sphere("ember_glow", 0.07, center=(0.86, -0.29, 0.42))

    pv_hood = MultiMatMeshBuilder("Mesh_SterilizerHood", mats)
    pv_hood.add_cylinder("iron_forged", 0.022, 0.022, 0.12, n_seg=8, axis="x", center=(0.0, 0.0, 0.0))
    pv_hood.add_tube_between("brass_trim", (0.0, 0.0, 0.0), (0.0, 0.035, -0.07), 0.018, 0.018, n_seg=6)
    pv_hood.add_cylinder("brass_trim", 0.27, 0.12, 0.16, n_seg=18, center=(0.0, 0.095, -0.29))
    pv_hood.add_torus("brass_trim", 0.05, 0.014, n_maj=12, n_min=6, axis="x", offset=(0.0, 0.195, -0.29))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_TurretYaw", translation=(-1.02, 2.32, -0.58), visual=pv_boom),
            SceneNodeSpec(name="Pivot_DraftShutter", translation=(1.16, 1.11, -0.04), visual=pv_hood),
            SceneNodeSpec(name="Socket_Uplight", translation=(-0.16, 2.02, -0.16)),
        ] + _op_children(sid, (0.0, 0.0, 1.38), (2.80, 2.52, 1.96))
    )))

    # 5. war_principia_command_map_table_rig (SEATED ALIDADE & DIAL ON MAP + YARDARM ON VEXILLUM!)
    sid = "war_principia_command_map_table_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("stone_base", (2.90, 0.14, 2.10), (0.0, 0.07, 0.0))
    for sx in (-0.96, 0.96):
        for sz in (-0.58, 0.58):
            st.add_cylinder("oak_heavy", 0.085, 0.075, 0.82, n_seg=12, center=(sx, 0.55, sz))
    st.add_box("oak_heavy", (2.26, 0.12, 1.48), (0.0, 1.02, 0.0))
    st.add_quad_panel("plaque_map", 1.92, 1.18, (0.0, 1.085, 0.0), rot=rot_x(-math.pi * 0.5))
    st.add_cylinder("brass_trim", 0.085, 0.095, 0.03, n_seg=14, center=(-0.32, 1.095, 0.08))
    st.add_cylinder("brass_trim", 0.085, 0.095, 0.03, n_seg=14, center=(0.74, 1.095, -0.36))
    st.add_cylinder("brass_trim", 0.045, 0.040, 2.30, n_seg=12, center=(-1.18, 1.29, -0.78))
    st.add_cylinder("brass_trim", 0.024, 0.024, 0.64, n_seg=10, axis="x", center=(-1.18, 2.25, -0.75))
    st.add_quad_panel("plaque_vexillum", 0.52, 0.62, (-1.18, 1.92, -0.74), double_sided=True)

    pv_alidade = MultiMatMeshBuilder("Mesh_RangeAlidade", mats)
    pv_alidade.add_cylinder("brass_trim", 0.07, 0.07, 0.06, n_seg=16, center=(0.0, 0.03, 0.0))
    pv_alidade.add_box("brass_trim", (0.68, 0.03, 0.045), (0.26, 0.06, 0.0))
    pv_alidade.add_cylinder("crimson_cloth", 0.04, 0.05, 0.09, n_seg=12, center=(0.56, 0.11, 0.0))

    pv_dial = MultiMatMeshBuilder("Mesh_WatchDial", mats)
    pv_dial.add_cylinder("brass_trim", 0.06, 0.06, 0.05, n_seg=14, center=(0.0, 0.02, 0.0))
    pv_dial.add_annulus("brass_trim", 0.14, 0.22, 0.01, 0.05, n_seg=20, axis="y")
    pv_dial.add_box("steel_bright", (0.38, 0.03, 0.03), (0.0, 0.06, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_TurretYaw", translation=(-0.32, 1.11, 0.08), visual=pv_alidade),
            SceneNodeSpec(name="Pivot_CrownGear", translation=(0.74, 1.11, -0.36), visual=pv_dial),
        ] + _op_children(sid, (0.0, 0.0, 1.44), (2.90, 2.48, 2.10))
    )))

    # 6. war_legion_cornu_muster_post_rig (CONNECTED BELFRY HANGERS, CORNU PEGS & STRIKER BRACKET!)
    sid = "war_legion_cornu_muster_post_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("stone_base", 1.36, 1.26, 0.24, n_seg=10, smooth=False, center=(0.0, 0.12, 0.0))
    for sx in (-0.68, 0.68):
        st.add_box("oak_heavy", (0.18, 2.56, 0.18), (sx, 1.52, 0.0))
        st.add_box("oak_heavy", (0.28, 0.08, 0.34), (sx, 1.42, 0.12))
        st.add_torus("bronze_gun", 0.28, 0.038, n_maj=18, n_min=8, axis="z", offset=(sx, 1.42, 0.24))
    st.add_box("oak_heavy", (1.76, 0.20, 0.26), (0.0, 2.86, 0.0))
    for hx_b in (-0.28, 0.28):
        st.add_box("iron_forged", (0.06, 0.24, 0.14), (hx_b, 2.66, 0.0))
    st.add_tube_between("iron_forged", (0.68, 2.48, 0.0), (0.56, 2.48, 0.28), 0.026, 0.022, n_seg=8)
    st.add_cylinder("brass_trim", 0.024, 0.024, 1.18, n_seg=10, axis="x", center=(0.0, 1.58, -0.14))
    st.add_quad_panel("plaque_vexillum", 0.56, 0.68, (0.0, 1.22, -0.14), double_sided=True)

    pv_bell = MultiMatMeshBuilder("Mesh_CampBell", mats)
    pv_bell.add_cylinder("iron_forged", 0.026, 0.026, 0.64, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_bell.add_box("oak_heavy", (0.50, 0.10, 0.12), (0.0, 0.0, 0.0))
    pv_bell.add_lathe("bronze_gun", [(0.06, 0.0), (0.18, -0.10), (0.24, -0.34), (0.28, -0.42)], n_seg=20, offset=(0.0, -0.05, 0.0))

    pv_striker = MultiMatMeshBuilder("Mesh_HourStriker", mats)
    pv_striker.add_tube_between("rope_hemp", (0.0, 0.0, 0.0), (0.0, -0.22, 0.0), 0.012, 0.012, n_seg=6)
    pv_striker.add_tube_between("iron_forged", (0.0, -0.22, 0.0), (-0.16, -0.28, -0.14), 0.020, 0.020, n_seg=8)
    pv_striker.add_sphere("brass_trim", 0.048, center=(-0.18, -0.29, -0.16))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BellYoke", translation=(0.0, 2.58, 0.0), visual=pv_bell),
            SceneNodeSpec(name="Pivot_GongStriker", translation=(0.56, 2.46, 0.28), visual=pv_striker),
        ] + _op_children(sid, (0.0, 0.0, 1.48), (2.72, 3.02, 2.72))
    )))

    return out


def build_all_6_setpieces(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    out: List[SceneNodeSpec] = []

    # 1. WarCamp_CastraPalisadeAndGate (waling rails, iron hinge straps & brazier tripod!)
    rname = "WarCamp_CastraPalisadeAndGate"
    m = MultiMatMeshBuilder(rname, mats)
    m.add_box("earth_berm", (4.20, 0.56, 1.40), (0.0, 0.28, 0.0))
    for i in range(14):
        if 5 <= i <= 8:
            continue
        px = -1.95 + i * 0.30
        m.add_cylinder("pine_timber", 0.095, 0.085, 2.10, n_seg=8, center=(px, 1.42, -0.12))
        m.add_cylinder("pine_timber", 0.085, 0.015, 0.34, n_seg=8, center=(px, 2.64, -0.12))
    # Horizontal waling rails binding palisade stakes into gate posts
    for sx_w in (-1.34, 1.34):
        m.add_box("oak_heavy", (1.36, 0.10, 0.08), (sx_w, 1.88, -0.22))
        m.add_box("oak_heavy", (1.36, 0.10, 0.08), (sx_w, 1.04, -0.22))
    for sx in (-0.62, 0.62):
        m.add_box("oak_heavy", (0.22, 2.86, 0.22), (sx, 1.68, -0.12))
        ang_g = 0.32 if sx < 0 else -0.32
        gx = sx - (0.26 * (-1.0 if sx < 0 else 1.0)) * math.cos(ang_g)
        gz = -0.06 + 0.26 * abs(math.sin(ang_g))
        m.add_box("oak_heavy", (0.52, 1.96, 0.09), (gx, 1.48, gz), rot=rot_y(ang_g))
        for hy_g in (0.86, 2.08):
            m.add_box("iron_forged", (0.54, 0.06, 0.11), (gx, hy_g, gz), rot=rot_y(ang_g))
    m.add_box("oak_heavy", (1.68, 0.22, 0.32), (0.0, 3.16, -0.12))
    m.add_cylinder("iron_forged", 0.22, 0.16, 0.32, n_seg=12, center=(0.98, 0.72, 0.46))
    m.add_sphere("ember_glow", 0.16, center=(0.98, 0.88, 0.46), scale_xyz=(1.0, 0.45, 1.0))
    col = build_convex_box_collider((4.20, 3.30, 1.48), 0.0)
    out.append(SceneNodeSpec(name=rname, visual=m, children=[SceneNodeSpec(name=f"{rname}-convcolonly", collider=col)]))

    # 2. WarCamp_GabionArtilleryRedoubt
    rname = "WarCamp_GabionArtilleryRedoubt"
    m = MultiMatMeshBuilder(rname, mats)
    m.add_cylinder("earth_berm", 1.95, 1.82, 0.20, n_seg=14, smooth=False, center=(0.0, 0.10, 0.0))
    for k in range(5):
        ang = -0.32 * math.pi + k * 0.16 * math.pi
        gx, gz = math.sin(ang) * 1.28, math.cos(ang) * 1.12
        m.add_cylinder("wicker_gabion", 0.34, 0.32, 1.06, n_seg=14, center=(gx, 0.73, gz))
        m.add_cylinder("earth_berm", 0.29, 0.29, 0.08, n_seg=12, center=(gx, 1.27, gz))
    for sx in (-0.68, 0.68):
        m.add_cylinder("wicker_gabion", 0.18, 0.18, 1.24, n_seg=12, axis="x", center=(sx, 0.38, -0.58))
    m.add_cylinder("oak_heavy", 0.22, 0.20, 0.52, n_seg=14, center=(-0.48, 0.46, 0.06))
    for k in range(3):
        m.add_sphere("iron_forged", 0.095, center=(0.44 + k * 0.19, 0.29, 0.10))
    col = build_convex_box_collider((3.80, 1.42, 3.60), 0.0)
    out.append(SceneNodeSpec(name=rname, visual=m, children=[SceneNodeSpec(name=f"{rname}-convcolonly", collider=col)]))

    # 3. WarCamp_ChevauxAndMantletLine (connected mantlet axle & rear prop-struts!)
    rname = "WarCamp_ChevauxAndMantletLine"
    m = MultiMatMeshBuilder(rname, mats)
    m.add_box("earth_berm", (3.60, 0.12, 1.80), (0.0, 0.06, 0.0))
    m.add_cylinder("oak_heavy", 0.11, 0.11, 1.62, n_seg=8, axis="x", center=(-0.86, 0.68, 0.24))
    for k in range(5):
        sx = -1.48 + k * 0.31
        m.add_tube_between("pine_timber", (sx, 0.12, -0.26), (sx, 1.24, 0.74), 0.042, 0.015, n_seg=6)
        m.add_tube_between("pine_timber", (sx, 0.12, 0.74), (sx, 1.24, -0.26), 0.042, 0.015, n_seg=6)
    m.add_box("oak_heavy", (1.36, 1.64, 0.12), (0.92, 0.98, 0.18), rot=rot_x(-0.22))
    m.add_box("iron_forged", (1.38, 0.08, 0.14), (0.92, 1.38, 0.09))
    m.add_box("oak_heavy", (1.28, 0.10, 0.10), (0.92, 0.40, -0.18))
    for sx in (0.34, 1.50):
        _spoked_wheel(m, "oak_heavy", "iron_forged", "brass_trim", 0.28, 0.07, sx, 0.40, -0.18, n_spokes=6)
        m.add_tube_between("oak_heavy", (sx * 0.85 + 0.14, 0.40, -0.18), (sx * 0.85 + 0.14, 0.56, 0.24), 0.045, 0.045, n_seg=6)
        m.add_tube_between("oak_heavy", (sx * 0.85 + 0.14, 1.22, 0.10), (sx * 0.85 + 0.14, 0.12, -0.62), 0.045, 0.040, n_seg=6)
    col = build_convex_box_collider((3.60, 1.92, 1.80), 0.0)
    out.append(SceneNodeSpec(name=rname, visual=m, children=[SceneNodeSpec(name=f"{rname}-convcolonly", collider=col)]))

    # 4. WarCamp_WheeledFieldBattery (connected cross-axle, carriage cheeks & iron trunnion caps!)
    rname = "WarCamp_WheeledFieldBattery"
    m = MultiMatMeshBuilder(rname, mats)
    m.add_box("earth_berm", (2.60, 0.14, 3.20), (0.0, 0.07, 0.0))
    m.add_box("oak_heavy", (1.46, 0.14, 0.16), (0.0, 0.68, 0.26))
    for sx in (-0.68, 0.68):
        _spoked_wheel(m, "oak_heavy", "iron_forged", "brass_trim", 0.54, 0.10, sx, 0.68, 0.26, n_spokes=10)
    for sx_c in (-0.22, 0.22):
        m.add_tube_between("oak_heavy", (sx_c, 0.86, 0.46), (sx_c, 0.20, -1.28), 0.095, 0.075, n_seg=8)
        m.add_box("oak_heavy", (0.09, 0.24, 0.56), (sx_c, 0.82, 0.26))
        m.add_box("iron_forged", (0.11, 0.08, 0.22), (sx_c, 0.94, 0.26))
    m.add_box("oak_heavy", (0.52, 0.12, 0.24), (0.0, 0.66, -0.32))
    m.add_box("oak_heavy", (0.52, 0.10, 0.20), (0.0, 0.24, -1.16))
    # Bronze trunnion shaft spanning carriage cheeks + turned cast-bronze culverin barrel
    m.add_cylinder("bronze_gun", 0.055, 0.055, 0.56, n_seg=12, axis="x", center=(0.0, 0.88, 0.26))
    m.add_polyline_taper("bronze_gun", [(0.0, 0.82, -0.46), (0.0, 0.88, 0.48), (0.0, 0.94, 1.42)], 0.165, 0.105, n_seg=18)
    m.add_sphere("bronze_gun", 0.11, center=(0.0, 0.80, -0.56))
    m.add_annulus("brass_trim", 0.10, 0.145, 1.34, 1.44, n_seg=18, axis="z", offset=(0.0, 0.94, 0.0))
    col = build_convex_box_collider((2.60, 1.32, 3.20), 0.0)
    out.append(SceneNodeSpec(name=rname, visual=m, children=[SceneNodeSpec(name=f"{rname}-convcolonly", collider=col)]))

    # 5. WarCamp_RoofedBatteringRam (CONNECTED CHASSIS SILLS, AXLES, WALL-PLATES, GABLE RAFTERS, RIDGE BEAM & RAM CHAINS!)
    rname = "WarCamp_RoofedBatteringRam"
    m = MultiMatMeshBuilder(rname, mats)
    m.add_box("earth_berm", (2.80, 0.14, 3.90), (0.0, 0.07, 0.0))
    # Heavy chassis side-sills (`sx = +-0.86, y = 0.50`) + cross-axles & 4 spoked wheels
    for sx in (-0.86, 0.86):
        m.add_box("oak_heavy", (0.14, 0.14, 2.96), (sx, 0.50, 0.0))
        # Longitudinal top wall-plate (`y = 1.84`) connecting all 3 side posts directly into roof eaves!
        m.add_box("oak_heavy", (0.14, 0.14, 3.16), (sx, 1.84, 0.0))
    for sz in (-1.18, 1.18):
        m.add_box("oak_heavy", (1.98, 0.12, 0.14), (0.0, 0.50, sz))
        m.add_box("oak_heavy", (1.84, 0.12, 0.14), (0.0, 1.84, sz))
        for sx_w in (-0.98, 0.98):
            _spoked_wheel(m, "oak_heavy", "iron_forged", "iron_forged", 0.36, 0.10, sx_w, 0.50, sz, n_spokes=8)
    for sz_p in (-1.18, 0.0, 1.18):
        for sx in (-0.86, 0.86):
            m.add_box("oak_heavy", (0.14, 1.36, 0.14), (sx, 1.18, sz_p))
        # Gable A-frame rafters rising from wall-plates `(+-0.86, 1.84)` to ridge beam `(0.0, 2.52)`!
        m.add_tube_between("oak_heavy", (-0.90, 1.84, sz_p), (0.0, 2.52, sz_p), 0.065, 0.060, n_seg=8)
        m.add_tube_between("oak_heavy", (0.90, 1.84, sz_p), (0.0, 2.52, sz_p), 0.065, 0.060, n_seg=8)
    # Continuous heavy oak ridge beam (`y = 2.50, z = -1.62..+1.62`)
    m.add_box("oak_heavy", (0.16, 0.16, 3.24), (0.0, 2.50, 0.0))
    # Wet-hide pitched siege tortoise roof seated directly on rafters (`ang = +-0.66`, center `(+-0.50, 2.18, 0.0)`)
    for sx, ang in ((-0.50, 0.66), (0.50, -0.66)):
        m.add_box("wet_hide", (1.28, 0.09, 3.28), (sx, 2.18, 0.0), rot=rot_z(ang))
    # Suspended battering beam + bronze ram head + 2 pairs of forged-iron V-chains up to ridge beam!
    m.add_cylinder("oak_heavy", 0.18, 0.16, 3.40, n_seg=14, axis="z", center=(0.0, 1.16, 0.18))
    m.add_cylinder("bronze_gun", 0.22, 0.15, 0.42, n_seg=14, axis="z", center=(0.0, 1.16, 1.92))
    for sz_ch in (-0.78, 0.78):
        m.add_annulus("iron_forged", 0.165, 0.20, sz_ch - 0.04, sz_ch + 0.04, n_seg=16, axis="z", offset=(0.0, 1.16, 0.0))
        m.add_annulus("iron_forged", 0.09, 0.12, sz_ch - 0.04, sz_ch + 0.04, n_seg=12, axis="z", offset=(0.0, 2.48, 0.0))
        for sx_ch in (-0.16, 0.16):
            m.add_tube_between("iron_forged", (sx_ch, 1.24, sz_ch), (0.0, 2.46, sz_ch), 0.022, 0.020, n_seg=8)
    col = build_convex_box_collider((2.80, 2.68, 4.18), 0.0)
    out.append(SceneNodeSpec(name=rname, visual=m, children=[SceneNodeSpec(name=f"{rname}-convcolonly", collider=col)]))

    # 6. WarCamp_CounterweightTrebuchet (CONNECTED BASE SILLS, MAIN AXLE PILLOWS, SHORT-ARM PIN & HANGER FORKS!)
    rname = "WarCamp_CounterweightTrebuchet"
    m = MultiMatMeshBuilder(rname, mats)
    m.add_box("oak_heavy", (2.90, 0.20, 3.80), (0.0, 0.10, 0.0))
    # Longitudinal & transverse base sills tying both A-frame towers together
    for sx in (-0.68, 0.68):
        m.add_box("oak_heavy", (0.20, 0.18, 3.24), (sx, 0.26, 0.0))
        m.add_tube_between("oak_heavy", (sx, 0.26, -1.48), (sx, 3.18, 0.0), 0.11, 0.09, n_seg=8)
        m.add_tube_between("oak_heavy", (sx, 0.26, 1.48), (sx, 3.18, 0.0), 0.11, 0.09, n_seg=8)
        m.add_box("oak_heavy", (0.18, 2.98, 0.22), (sx, 1.72, 0.0))
        m.add_box("iron_forged", (0.22, 0.20, 0.28), (sx, 3.18, 0.0))
        # Lateral outrigger brace from base pad `(sx * 1.75, 0.20, 0.0)` up to tower `(sx, 2.10, 0.0)`
        m.add_tube_between("oak_heavy", (sx * 1.75, 0.20, 0.0), (sx, 2.10, 0.0), 0.08, 0.07, n_seg=8)
    for sz_s in (-1.48, 1.48):
        m.add_box("oak_heavy", (1.64, 0.16, 0.18), (0.0, 0.26, sz_s))
    # Main forged-iron trunnion axle at `(0.0, 3.18, 0.0)` + tapered throwing arm passing directly through `(0.0, 3.18, 0.0)`!
    # Line from `(0.0, 3.66, 0.88)` through `(0.0, 3.18, 0.0)` to `(0.0, 2.16, -1.86)` is strictly collinear!
    m.add_cylinder("iron_forged", 0.075, 0.075, 1.66, n_seg=12, axis="x", center=(0.0, 3.18, 0.0))
    m.add_box("iron_forged", (0.26, 0.24, 0.28), (0.0, 3.18, 0.0))
    m.add_tube_between("pine_timber", (0.0, 3.66, 0.88), (0.0, 2.16, -1.86), 0.115, 0.055, n_seg=10)
    # Hinged counterweight cross-pin at `(0.0, 3.64, 0.88)` + twin heavy timber-and-iron hanger straps clamping ballast box!
    m.add_cylinder("iron_forged", 0.055, 0.055, 0.96, n_seg=12, axis="x", center=(0.0, 3.64, 0.88))
    for sx_h in (-0.42, 0.42):
        m.add_box("oak_heavy", (0.09, 1.66, 0.14), (sx_h, 2.86, 0.88))
        m.add_box("iron_forged", (0.11, 0.18, 0.18), (sx_h, 3.62, 0.88))
    m.add_box("oak_heavy", (0.76, 0.96, 0.78), (0.0, 2.52, 0.88))
    m.add_box("iron_forged", (0.94, 0.10, 0.84), (0.0, 2.04, 0.88))
    # Projectile slide-trough on base deck + rope sling descending from long-arm tip `(0.0, 2.16, -1.86)`!
    m.add_box("oak_heavy", (0.42, 0.10, 2.20), (0.0, 0.24, -0.45))
    m.add_sphere("stone_base", 0.16, center=(0.0, 0.38, -0.58))
    m.add_polyline_tube("rope_hemp", [(0.0, 2.16, -1.86), (0.0, 1.05, -1.35), (0.0, 0.36, -0.58)], 0.018, n_seg=8)
    col = build_convex_box_collider((2.90, 3.78, 3.92), 0.0)
    out.append(SceneNodeSpec(name=rname, visual=m, children=[SceneNodeSpec(name=f"{rname}-convcolonly", collider=col)]))

    return out


def main() -> None:
    print("=== Building 6 War-Camps 1K-PBR Hero Stations + 6 Fortification/Siege Setpieces ===")
    STATION_OUT_DIR.mkdir(parents=True, exist_ok=True)
    SETPIECE_OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    mats = build_materials()

    stations = build_all_6_stations(mats)
    assert len(stations) == 6
    for idx, (sid, root_spec) in enumerate(stations, 1):
        joint_gap, min_clr = audit_station_16_phases_connected(sid, root_spec)
        out_p = STATION_OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, sid, [root_spec], mats, "build_war_camps_stations_and_setpieces.py"
        )
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]} != 0"
        assert_glb_100pct_pbr(out_p)
        print(
            f"  [Station {idx}/6] {sid + '.glb':<46} | {tris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | joint_gap={joint_gap * 100.0:4.1f} cm | "
            f"sweep_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:6.1f} KB"
        )

    setpieces = build_all_6_setpieces(mats)
    assert len(setpieces) == 6
    sp_tris, sp_bytes, sp_stats = export_pbr_setpieces_glb(
        SETPIECE_OUT_GLB,
        "war_camps_fortification_kit",
        setpieces,
        mats,
        "build_war_camps_stations_and_setpieces.py",
    )
    assert_glb_100pct_pbr(SETPIECE_OUT_GLB)
    for idx, (rname, rtris, bmin, bmax) in enumerate(sp_stats, 1):
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]} != 0"
        print(
            f"  [Setpiece {idx}/6] {rname:<40} | {rtris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f}"
        )
    print(f"[OK] Exported 6 War-Camps stations + 6 setpieces ({sp_bytes / (1024.0 * 1024.0):.2f} MB kit) — 100% 1K PBR!")


if __name__ == "__main__":
    main()
