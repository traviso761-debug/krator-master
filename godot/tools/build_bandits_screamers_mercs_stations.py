#!/usr/bin/env python3
"""
godot/tools/build_bandits_screamers_mercs_stations.py
Deterministic 100%-1K-PBR Procedural Builder for Wave #1 — Bandits, Screamers & Mercenaries:

  A. 14 Multi-Node Animated Hero Stations (`godot/data/stations/bandits_screamers_mercs/<sid>.glb`):
     - Screamers (5 — STRICT 0% script/glyphs, skull + bloodwood-red painted dots,
       bamboo/liana/rusted Fort Kalor rebar/bright salvaged plastic mosaic):
         1. scr_captive_pen_shaduf_cage_rig.glb
         2. scr_howl_culm_wind_organ_rig.glb
         3. scr_millipede_ranch_feed_gate_rig.glb
         4. scr_watcher_bark_mask_bow_lathe_rig.glb
         5. scr_raider_barge_net_boom_rig.glb
     - Bandits (`BF-01..BF-10`, 5):
         6. bdt_dry_dock_toll_davit_rig.glb
         7. bdt_ledger_bonfire_tally_press_rig.glb
         8. bdt_outlaw_hq_cage_winch_and_cache_rig.glb
         9. bdt_glass_eater_naphtha_retort_rig.glb
        10. bdt_lookout_mirror_tripwire_rig.glb
     - Mercenaries (`MC-01..MC-12`, 4):
        11. merc_bourse_contract_board_rig.glb
        12. merc_paymaster_talent_strongbox_rig.glb
        13. merc_company_forge_wain_rig.glb
        14. merc_spin_rocket_battery_rig.glb

  B. 2 Grounded 1K-PBR Trade Cargo `.glb`s (`godot/data/props/trade/`):
     1. scr_deaddrop_bloodwood_ghostpipe_bundle.glb (`0.50 x 0.38 x 0.36 m`, `min_y == 0.0000`)
     2. bdt_ol_cache_plunder_sack_and_ransom_crate.glb (`0.52 x 0.42 x 0.40 m`, `min_y == 0.0000`)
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

STATION_OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "bandits_screamers_mercs"
TRADE_OUT_DIR = REPO_ROOT / "godot" / "data" / "props" / "trade"


def _paint_screamer_skull_dots(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Screamer skull + bloodwood-red painted dots + bright salvaged plastic border (STRICT 0% script!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    bark = (58, 42, 30)
    bone = (232, 222, 198)
    blood = (192, 34, 28)
    plastic_cyan = (36, 178, 212)
    plastic_yel = (232, 184, 34)

    dc.rectangle([10, 10, S - 10, S - 10], fill=bark, outline=plastic_cyan, width=18)
    dh.rectangle([10, 10, S - 10, S - 10], outline=228, width=18)
    for cx0, cy0, col_p in ((18, 18, plastic_yel), (S - 98, 18, plastic_cyan), (18, S - 98, plastic_cyan), (S - 98, S - 98, plastic_yel)):
        dc.rectangle([cx0, cy0, cx0 + 80, cy0 + 80], fill=col_p)
        dh.rectangle([cx0, cy0, cx0 + 80, cy0 + 80], fill=210)
    cx, cy = S // 2, int(S * 0.46)
    dc.ellipse([cx - 145, cy - 135, cx + 145, cy + 95], fill=bone)
    dc.rectangle([cx - 82, cy + 55, cx + 82, cy + 155], fill=bone)
    dh.ellipse([cx - 145, cy - 135, cx + 145, cy + 95], fill=215)
    for sx in (-56, 56):
        dc.ellipse([cx + sx - 34, cy - 28, cx + sx + 34, cy + 32], fill=bark)
        dh.ellipse([cx + sx - 34, cy - 28, cx + sx + 34, cy + 32], fill=72)
    dc.polygon([(cx, cy + 22), (cx - 22, cy + 66), (cx + 22, cy + 66)], fill=bark)
    for k in range(12):
        a = k * TAU / 12.0
        dx, dy = cx + math.cos(a) * 235, int(S * 0.50) + math.sin(a) * 235
        dc.ellipse([dx - 22, dy - 22, dx + 22, dy + 22], fill=blood)
        dh.ellipse([dx - 22, dy - 22, dx + 22, dy + 22], fill=195)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def _paint_merc_charter_crest(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Free-Company Mercenary crossed-pikes, balance scales & wax-seal bourse crest (0% English!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    slate = (38, 44, 54)
    brass = (208, 164, 62)
    crimson = (162, 36, 30)
    steel = (188, 196, 204)

    dc.rectangle([14, 14, S - 14, S - 14], fill=slate, outline=brass, width=22)
    dh.rectangle([14, 14, S - 14, S - 14], outline=232, width=22)
    cx, cy = S // 2, S // 2
    dc.line([(120, S - 120), (S - 120, 120)], fill=steel, width=18)
    dc.line([(120, 120), (S - 120, S - 120)], fill=steel, width=18)
    dc.ellipse([cx - 125, cy - 125, cx + 125, cy + 125], fill=crimson, outline=brass, width=14)
    dh.ellipse([cx - 125, cy - 125, cx + 125, cy + 125], fill=224, outline=240, width=14)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def build_materials() -> Dict[str, PBRMatSpec]:
    return {
        "bamboo_culm": PBRMatSpec("bamboo_culm", "wood.bamboo001c", tint=(0.68, 0.62, 0.36), keep=0.58, rough_bias=0.05, metallic=0.0, tile_m=0.55, out_res=1024),
        "bloodwood": PBRMatSpec("bloodwood", "bark.bloodwood", tint=(0.62, 0.20, 0.16), keep=0.56, rough_bias=0.06, metallic=0.0, tile_m=0.65, out_res=1024),
        "watcher_bark": PBRMatSpec("watcher_bark", "bark.watcher", tint=(0.48, 0.36, 0.26), keep=0.60, rough_bias=0.08, metallic=0.0, tile_m=0.65, out_res=1024),
        "liana_cord": PBRMatSpec("liana_cord", "bark.cord.braided", tint=(0.56, 0.52, 0.32), keep=0.58, rough_bias=0.12, metallic=0.0, tile_m=0.35, out_res=1024),
        "chitin_plate": PBRMatSpec("chitin_plate", "leather.chitin.carapace", tint=(0.34, 0.24, 0.20), keep=0.52, rough_bias=-0.10, metallic=0.08, tile_m=0.45, out_res=1024),
        "bone_skull": PBRMatSpec("bone_skull", "bone.skull", tint=(0.88, 0.84, 0.74), keep=0.52, rough_bias=0.04, metallic=0.0, tile_m=0.45, out_res=1024),
        "kalor_rust": PBRMatSpec("kalor_rust", "metal.rust.heavy", tint=(0.64, 0.34, 0.20), keep=0.60, rough_bias=0.10, metallic=0.55, tile_m=0.55, out_res=1024),
        "plastic_treasure": PBRMatSpec("plastic_treasure", "plastic.moulded", tint=(0.18, 0.72, 0.86), keep=0.45, rough_bias=-0.14, metallic=0.0, tile_m=0.40, out_res=1024),
        "gourd_shell": PBRMatSpec("gourd_shell", "organic.gourd", tint=(0.76, 0.56, 0.28), keep=0.56, rough_bias=0.02, metallic=0.0, tile_m=0.45, out_res=1024),
        "oak_timber": PBRMatSpec("oak_timber", "wood.medieval_wood", tint=(0.54, 0.40, 0.27), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.75, out_res=1024),
        "tarred_hull": PBRMatSpec("tarred_hull", "wood.tarred", tint=(0.30, 0.25, 0.21), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.80, out_res=1024),
        "burlap_sack": PBRMatSpec("burlap_sack", "cloth.canvas", tint=(0.72, 0.62, 0.46), keep=0.58, rough_bias=0.14, metallic=0.0, tile_m=0.45, out_res=1024),
        "crimson_wax": PBRMatSpec("crimson_wax", "wax.candle", tint=(0.74, 0.18, 0.16), keep=0.48, rough_bias=-0.06, metallic=0.0, tile_m=0.35, out_res=1024),
        "iron_bandit": PBRMatSpec("iron_bandit", "metal.iron.pitted", tint=(0.32, 0.34, 0.37), keep=0.56, rough_bias=0.04, metallic=0.86, tile_m=0.55, out_res=1024),
        "steel_merc": PBRMatSpec("steel_merc", "metal.steel.brushed", tint=(0.68, 0.72, 0.76), keep=0.52, rough_bias=-0.08, metallic=0.93, tile_m=0.50, out_res=1024),
        "brass_merc": PBRMatSpec("brass_merc", "metal.brass.burnished", tint=(0.86, 0.68, 0.28), keep=0.50, rough_bias=-0.12, metallic=0.95, tile_m=0.45, out_res=1024),
        "copper_still": PBRMatSpec("copper_still", "metal.copper.mantra", tint=(0.82, 0.45, 0.25), keep=0.54, rough_bias=-0.08, metallic=0.93, tile_m=0.50, out_res=1024),
        "stone_plinth": PBRMatSpec("stone_plinth", "rock.granite.tor", tint=(0.46, 0.45, 0.43), keep=0.60, rough_bias=0.08, metallic=0.0, tile_m=0.80, out_res=1024),
        "firebrick": PBRMatSpec("firebrick", "ceramic.terracotta.sooty", tint=(0.60, 0.34, 0.24), keep=0.60, rough_bias=0.10, metallic=0.0, tile_m=0.60, out_res=1024),
        "ember_glow": PBRMatSpec("ember_glow", "ground.mushroom.glow", tint=(0.96, 0.46, 0.14), keep=0.35, rough_bias=-0.10, metallic=0.0, emissive_factor=[1.70, 0.56, 0.14], tile_m=0.40, out_res=1024),
        "plaque_screamer": PBRMatSpec("plaque_screamer", "bark.watcher", tint=(0.85, 0.85, 0.85), keep=0.22, rough_bias=0.04, metallic=0.0, wrap_repeat=False, out_res=1024, painter=_paint_screamer_skull_dots),
        "plaque_merc": PBRMatSpec("plaque_merc", "metal.brass.burnished", tint=(0.85, 0.85, 0.85), keep=0.22, rough_bias=-0.04, metallic=0.35, wrap_repeat=False, out_res=1024, painter=_paint_merc_charter_crest),
    }


def _spoked_wagon_wheel_x(
    mb: MultiMatMeshBuilder, rim_mat: str, tire_mat: str, hub_mat: str,
    radius: float, width: float, cx: float, cy: float, cz: float, n_spokes: int = 8
) -> None:
    mb.add_annulus(tire_mat, radius - 0.032, radius, cx - width * 0.5, cx + width * 0.5, n_seg=18, axis="x", offset=(0.0, cy, cz))
    mb.add_annulus(rim_mat, radius - 0.075, radius - 0.032, cx - width * 0.45, cx + width * 0.45, n_seg=18, axis="x", offset=(0.0, cy, cz))
    mb.add_cylinder(hub_mat, 0.072, 0.072, width * 1.5, n_seg=12, axis="x", center=(cx, cy, cz))
    for k in range(n_spokes):
        a = k * TAU / n_spokes
        mb.add_tube_between(
            rim_mat, (cx, cy, cz),
            (cx, cy + math.cos(a) * (radius - 0.05), cz + math.sin(a) * (radius - 0.05)),
            0.020, 0.016, n_seg=6
        )


def _op_children(sid: str, op_pos: Tuple[float, float, float], col_size: Tuple[float, float, float]) -> List[SceneNodeSpec]:
    col = build_convex_box_collider(col_size, 0.0)
    return [
        SceneNodeSpec(name=f"{sid}-convcolonly", collider=col),
        SceneNodeSpec(name="Op_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Operator_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Player", translation=(op_pos[0], op_pos[1], op_pos[2] + 0.35)),
    ]


def build_all_14_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, str, SceneNodeSpec]]:
    out: List[Tuple[str, str, SceneNodeSpec]] = []

    # 1. scr_captive_pen_shaduf_cage_rig (0% script!)
    sid = "scr_captive_pen_shaduf_cage_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("stone_plinth", (3.10, 0.14, 2.10), (0.0, 0.07, 0.0))
    st.add_cylinder("watcher_bark", 0.12, 0.10, 2.38, n_seg=10, center=(-0.98, 1.33, 0.0))
    # Forked Y-clevis cheeks & iron fulcrum pin at (-0.98, 2.52, 0.0) + overhead cage gallows arm to x=+0.88
    for sz in (-0.11, 0.11):
        st.add_box("watcher_bark", (0.14, 0.24, 0.05), (-0.98, 2.54, sz))
    st.add_cylinder("kalor_rust", 0.028, 0.028, 0.30, n_seg=8, axis="z", center=(-0.98, 2.54, 0.0))
    st.add_tube_between("bamboo_culm", (-0.98, 2.38, -0.18), (0.88, 2.86, -0.18), 0.05, 0.04, n_seg=8)
    st.add_tube_between("bamboo_culm", (0.88, 2.86, -0.18), (0.88, 2.86, 0.0), 0.045, 0.045, n_seg=8)
    st.add_torus("kalor_rust", 0.07, 0.018, n_maj=12, n_min=6, axis="z", offset=(0.88, 2.80, 0.0))
    st.add_quad_panel("plaque_screamer", 0.46, 0.46, (-0.98, 1.42, 0.15))
    st.add_annulus("bamboo_culm", 0.56, 0.68, 0.0, 0.42, n_seg=14, axis="y", offset=(0.88, 0.14, 0.0))

    pv_beam = MultiMatMeshBuilder("Mesh_ShadufBeam", mats)
    pv_beam.add_tube_between("bamboo_culm", (-0.64, 0.0, 0.0), (1.42, 0.0, 0.0), 0.052, 0.040, n_seg=10)
    pv_beam.add_torus("liana_cord", 0.068, 0.018, n_maj=12, n_min=6, axis="x", offset=(0.0, 0.0, 0.0))
    pv_beam.add_sphere("stone_plinth", 0.18, center=(-0.64, -0.06, 0.0))

    pv_cage = MultiMatMeshBuilder("Mesh_CaptiveCage", mats)
    pv_cage.add_annulus("kalor_rust", 0.36, 0.42, -0.34, -0.28, n_seg=14, axis="y")
    pv_cage.add_annulus("plastic_treasure", 0.36, 0.42, 0.28, 0.34, n_seg=14, axis="y")
    for k in range(6):
        a = k * TAU / 6.0
        cx_k, cz_k = math.cos(a) * 0.38, math.sin(a) * 0.38
        pv_cage.add_cylinder("bamboo_culm", 0.028, 0.028, 0.68, n_seg=8, center=(cx_k, 0.0, cz_k))
        if k % 2 == 0:
            pv_cage.add_tube_between("liana_cord", (cx_k, 0.34, cz_k), (0.0, 0.56, 0.0), 0.014, 0.012, n_seg=6)
    pv_cage.add_tube_between("liana_cord", (0.0, 0.54, 0.0), (0.0, 1.38, 0.0), 0.020, 0.020, n_seg=8)

    out.append(("screamers", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BalanceBeam", translation=(-0.98, 2.54, 0.0), visual=pv_beam),
            SceneNodeSpec(name="Pivot_DiverCage", translation=(0.88, 1.48, 0.0), visual=pv_cage),
        ] + _op_children(sid, (0.0, 0.0, 1.44), (3.10, 2.96, 2.10))
    )))

    # 2. scr_howl_culm_wind_organ_rig (0% script!)
    sid = "scr_howl_culm_wind_organ_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("stone_plinth", 1.32, 1.22, 0.20, n_seg=12, smooth=False, center=(0.0, 0.10, 0.0))
    st.add_cylinder("watcher_bark", 0.64, 0.56, 0.68, n_seg=14, center=(0.0, 0.54, 0.0))
    st.add_annulus("kalor_rust", 0.38, 0.48, 0.86, 0.90, n_seg=16, axis="y")
    st.add_quad_panel("plaque_screamer", 0.44, 0.44, (0.0, 0.54, 0.62))
    st.add_cylinder("bamboo_culm", 0.06, 0.05, 1.44, n_seg=10, center=(1.02, 0.92, 0.28))
    st.add_cylinder("kalor_rust", 0.068, 0.068, 0.08, n_seg=12, center=(1.02, 1.62, 0.28))

    pv_organ = MultiMatMeshBuilder("Mesh_CulmOrgan", mats)
    pv_organ.add_cylinder("plastic_treasure", 0.42, 0.42, 0.08, n_seg=16, center=(0.0, 0.04, 0.0))
    pv_organ.add_cylinder("liana_cord", 0.08, 0.08, 0.06, n_seg=12, center=(0.0, -0.01, 0.0))
    for k in range(7):
        a = k * TAU / 7.0
        rx, rz = (0.0, 0.0) if k == 6 else (math.cos(a) * 0.24, math.sin(a) * 0.24)
        ph = 0.72 + (k % 4) * 0.24
        pv_organ.add_cylinder("bamboo_culm", 0.055, 0.050, ph, n_seg=10, center=(rx, 0.08 + ph * 0.5, rz))
        pv_organ.add_sphere("bone_skull", 0.065, center=(rx, 0.10 + ph, rz))

    pv_vane = MultiMatMeshBuilder("Mesh_WindVane", mats)
    pv_vane.add_cylinder("liana_cord", 0.072, 0.072, 0.10, n_seg=10, center=(0.0, 0.02, 0.0))
    pv_vane.add_box("bamboo_culm", (0.48, 0.36, 0.04), (0.0, 0.22, 0.0))
    pv_vane.add_box("plastic_treasure", (0.50, 0.05, 0.05), (0.0, 0.40, 0.0))

    out.append(("screamers", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_TurretYaw", translation=(0.0, 0.90, 0.0), visual=pv_organ),
            SceneNodeSpec(name="Pivot_DraftShutter", translation=(1.02, 1.64, 0.28), visual=pv_vane),
        ] + _op_children(sid, (0.0, 0.0, 1.48), (2.64, 2.75, 2.64))
    )))

    # 3. scr_millipede_ranch_feed_gate_rig (0% script!)
    sid = "scr_millipede_ranch_feed_gate_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("stone_plinth", (3.00, 0.14, 1.96), (0.0, 0.07, 0.0))
    for sx in (-0.78, 0.28):
        st.add_cylinder("watcher_bark", 0.085, 0.08, 2.12, n_seg=10, center=(sx, 1.20, -0.24))
    st.add_box("watcher_bark", (1.26, 0.12, 0.18), (-0.25, 2.26, -0.24))
    st.add_box("chitin_plate", (1.16, 0.42, 0.56), (-0.25, 0.35, 0.26))
    st.add_cylinder("watcher_bark", 0.28, 0.24, 0.90, n_seg=12, center=(1.08, 0.59, 0.12))
    st.add_quad_panel("plaque_screamer", 0.40, 0.40, (1.08, 0.62, 0.42))

    pv_gate = MultiMatMeshBuilder("Mesh_ChitinGate", mats)
    pv_gate.add_box("chitin_plate", (0.76, 0.56, 0.06), (0.0, 0.0, 0.0))
    pv_gate.add_box("plastic_treasure", (0.78, 0.06, 0.08), (0.0, 0.26, 0.0))
    pv_gate.add_tube_between("liana_cord", (0.0, 0.28, 0.0), (0.0, 0.98, 0.0), 0.020, 0.020, n_seg=8)

    pv_feed = MultiMatMeshBuilder("Mesh_FeedWheel", mats)
    pv_feed.add_cylinder("kalor_rust", 0.045, 0.045, 0.14, n_seg=10, center=(0.0, 0.02, 0.0))
    pv_feed.add_cylinder("bamboo_culm", 0.24, 0.24, 0.10, n_seg=14, center=(0.0, 0.07, 0.0))
    pv_feed.add_box("kalor_rust", (0.54, 0.04, 0.05), (0.0, 0.14, 0.0))

    out.append(("screamers", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_CounterweightBlock", translation=(-0.25, 1.32, -0.24), visual=pv_gate),
            SceneNodeSpec(name="Pivot_WheelShaft", translation=(1.08, 1.04, 0.12), visual=pv_feed),
        ] + _op_children(sid, (0.0, 0.0, 1.42), (3.00, 2.36, 1.96))
    )))

    # 4. scr_watcher_bark_mask_bow_lathe_rig (0% script!)
    sid = "scr_watcher_bark_mask_bow_lathe_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("watcher_bark", (2.60, 0.14, 1.72), (0.0, 0.07, 0.0))
    for sx in (-0.98, 0.98):
        for sz in (-0.48, 0.48):
            st.add_cylinder("bamboo_culm", 0.07, 0.065, 0.76, n_seg=10, center=(sx, 0.52, sz))
    st.add_box("watcher_bark", (2.18, 0.09, 1.12), (0.0, 0.92, 0.0))
    # Lathe poppet uprights cradling both ends of the mask mandrel at (-0.36, 1.24, 0.0)
    for lx in (-0.68, -0.04):
        st.add_box("watcher_bark", (0.10, 0.36, 0.18), (lx, 1.14, 0.0))
    st.add_cylinder("bamboo_culm", 0.055, 0.050, 0.64, n_seg=10, center=(0.78, 1.28, -0.24))
    st.add_torus("liana_cord", 0.062, 0.016, n_maj=12, n_min=6, offset=(0.78, 1.58, -0.24))
    st.add_quad_panel("plaque_screamer", 0.42, 0.42, (-0.32, 0.54, 0.56))

    pv_mandrel = MultiMatMeshBuilder("Mesh_MaskMandrel", mats)
    pv_mandrel.add_cylinder("kalor_rust", 0.028, 0.028, 0.66, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_mandrel.add_cylinder("bloodwood", 0.16, 0.14, 0.44, n_seg=14, axis="x", center=(0.0, 0.0, 0.0))
    pv_mandrel.add_annulus("plastic_treasure", 0.14, 0.20, -0.22, -0.16, n_seg=14, axis="x")

    pv_bow = MultiMatMeshBuilder("Mesh_BowSpindle", mats)
    pv_bow.add_cylinder("kalor_rust", 0.026, 0.016, 0.42, n_seg=10, center=(0.0, 0.16, 0.0))
    pv_bow.add_cylinder("bone_skull", 0.12, 0.12, 0.05, n_seg=14, center=(0.0, 0.32, 0.0))

    out.append(("screamers", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Flywheel", translation=(-0.36, 1.24, 0.0), visual=pv_mandrel),
            SceneNodeSpec(name="Pivot_Spindle", translation=(0.78, 1.58, -0.24), visual=pv_bow),
        ] + _op_children(sid, (0.0, 0.0, 1.36), (2.60, 2.18, 1.72))
    )))

    # 5. scr_raider_barge_net_boom_rig (0% script!)
    sid = "scr_raider_barge_net_boom_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("bamboo_culm", (2.90, 0.20, 2.20), (0.0, 0.10, 0.0))
    st.add_cylinder("watcher_bark", 0.11, 0.09, 2.28, n_seg=10, center=(-0.86, 1.34, -0.26))
    st.add_torus("liana_cord", 0.11, 0.024, n_maj=14, n_min=6, offset=(-0.86, 2.46, -0.26))
    st.add_box("kalor_rust", (0.56, 0.68, 0.56), (0.82, 0.54, 0.22))
    for sz in (0.02, 0.42):
        st.add_box("watcher_bark", (0.14, 0.38, 0.08), (0.82, 1.04, sz))
    st.add_quad_panel("plaque_screamer", 0.44, 0.44, (0.82, 0.56, 0.51))

    pv_boom = MultiMatMeshBuilder("Mesh_NetBoom", mats)
    pv_boom.add_cylinder("liana_cord", 0.105, 0.105, 0.12, n_seg=12, center=(0.0, 0.0, 0.0))
    pv_boom.add_tube_between("bamboo_culm", (0.0, 0.02, 0.0), (0.82, 0.22, 0.62), 0.055, 0.040, n_seg=10)
    pv_boom.add_tube_between("liana_cord", (0.82, 0.20, 0.62), (0.82, -0.14, 0.62), 0.018, 0.016, n_seg=8)
    pv_boom.add_torus("liana_cord", 0.28, 0.024, n_maj=16, n_min=6, offset=(0.82, -0.14, 0.62))

    pv_reel = MultiMatMeshBuilder("Mesh_LianaReel", mats)
    pv_reel.add_cylinder("kalor_rust", 0.032, 0.032, 0.56, n_seg=10, axis="z", center=(0.0, 0.0, 0.04))
    pv_reel.add_cylinder("liana_cord", 0.16, 0.16, 0.26, n_seg=14, axis="z", center=(0.0, 0.0, 0.0))
    pv_reel.add_box("plastic_treasure", (0.46, 0.045, 0.035), (0.0, 0.0, 0.30))

    out.append(("screamers", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Jib", translation=(-0.86, 2.46, -0.26), visual=pv_boom),
            SceneNodeSpec(name="Pivot_WindlassCrank", translation=(0.82, 1.15, 0.22), visual=pv_reel),
        ] + _op_children(sid, (0.0, 0.0, 1.48), (2.90, 2.86, 2.20))
    )))

    # 6. bdt_dry_dock_toll_davit_rig
    sid = "bdt_dry_dock_toll_davit_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("tarred_hull", (2.90, 0.22, 2.10), (0.0, 0.11, 0.0))
    st.add_cylinder("kalor_rust", 0.13, 0.10, 2.34, n_seg=12, center=(-0.88, 1.39, -0.20))
    st.add_cylinder("iron_bandit", 0.12, 0.12, 0.10, n_seg=12, center=(-0.88, 2.54, -0.20))
    st.add_box("oak_timber", (0.62, 0.66, 0.56), (0.78, 0.55, 0.24))
    for sz in (0.02, 0.46):
        st.add_box("iron_bandit", (0.14, 0.38, 0.08), (0.78, 1.04, sz))

    pv_davit = MultiMatMeshBuilder("Mesh_TollDavit", mats)
    pv_davit.add_cylinder("iron_bandit", 0.115, 0.115, 0.12, n_seg=12, center=(0.0, 0.0, 0.0))
    pv_davit.add_tube_between("kalor_rust", (0.0, 0.02, 0.0), (0.86, 0.22, 0.48), 0.065, 0.048, n_seg=10)
    pv_davit.add_tube_between("iron_bandit", (0.86, 0.20, 0.48), (0.86, -0.10, 0.48), 0.020, 0.020, n_seg=8)
    pv_davit.add_cylinder("iron_bandit", 0.14, 0.14, 0.28, n_seg=12, center=(0.86, -0.24, 0.48))

    pv_drum = MultiMatMeshBuilder("Mesh_ChainDrum", mats)
    pv_drum.add_cylinder("iron_bandit", 0.036, 0.036, 0.58, n_seg=10, axis="z", center=(0.0, 0.0, 0.04))
    pv_drum.add_cylinder("iron_bandit", 0.16, 0.16, 0.28, n_seg=14, axis="z", center=(0.0, 0.0, 0.0))
    pv_drum.add_box("brass_merc", (0.48, 0.045, 0.035), (0.0, 0.0, 0.31))

    out.append(("bandits", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Jib", translation=(-0.88, 2.56, -0.20), visual=pv_davit),
            SceneNodeSpec(name="Pivot_MainDrum", translation=(0.78, 1.15, 0.24), visual=pv_drum),
        ] + _op_children(sid, (0.0, 0.0, 1.46), (2.90, 2.94, 2.10))
    )))

    # 7. bdt_ledger_bonfire_tally_press_rig (decoupled sibling PlatenBlock + PullBar!)
    sid = "bdt_ledger_bonfire_tally_press_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("stone_plinth", (2.90, 0.18, 1.90), (0.0, 0.09, 0.0))
    st.add_cylinder("iron_bandit", 0.42, 0.34, 0.72, n_seg=14, center=(-0.78, 0.54, 0.0))
    st.add_sphere("ember_glow", 0.28, center=(-0.78, 0.92, 0.0), scale_xyz=(1.0, 0.5, 1.0))
    for sx in (0.24, 1.16):
        st.add_box("oak_timber", (0.14, 1.72, 0.20), (sx, 1.04, 0.0))
    st.add_box("oak_timber", (1.10, 0.16, 0.26), (0.70, 1.96, 0.0))
    st.add_cylinder("iron_bandit", 0.075, 0.075, 0.20, n_seg=14, center=(0.70, 1.98, 0.0))
    st.add_box("stone_plinth", (0.58, 0.56, 0.54), (0.70, 0.46, 0.0))

    pv_platen = MultiMatMeshBuilder("Mesh_BreakerPlaten", mats)
    pv_platen.add_box("iron_bandit", (0.46, 0.16, 0.38), (0.0, 0.0, 0.0))
    pv_platen.add_cylinder("steel_merc", 0.036, 0.036, 0.62, n_seg=12, center=(0.0, 0.35, 0.0))

    pv_bar = MultiMatMeshBuilder("Mesh_PressBar", mats)
    pv_bar.add_cylinder("brass_merc", 0.075, 0.075, 0.09, n_seg=12, center=(0.0, 0.0, 0.0))
    pv_bar.add_tube_between("oak_timber", (-0.42, 0.02, 0.0), (0.42, 0.02, 0.0), 0.030, 0.030, n_seg=10)
    pv_bar.add_sphere("brass_merc", 0.055, center=(0.44, 0.02, 0.0))

    out.append(("bandits", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_PlatenBlock", translation=(0.70, 1.30, 0.0), visual=pv_platen),
            SceneNodeSpec(name="Pivot_PullBar", translation=(0.70, 2.12, 0.0), visual=pv_bar),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(-0.78, 1.04, 0.0)),
        ] + _op_children(sid, (0.0, 0.0, 1.42), (2.90, 2.30, 1.90))
    )))

    # 8. bdt_outlaw_hq_cage_winch_and_cache_rig (CONNECTED GALLOWS SHEAVES, CAGE CHAIN BRIDLE & WINCH HAUL CABLE!)
    sid = "bdt_outlaw_hq_cage_winch_and_cache_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("oak_timber", (3.10, 0.20, 2.20), (0.0, 0.10, 0.0))
    st.add_box("oak_timber", (0.22, 2.98, 0.22), (-0.98, 1.69, -0.22))
    st.add_box("oak_timber", (1.42, 0.18, 0.22), (-0.40, 3.22, -0.22))
    st.add_tube_between("oak_timber", (-0.96, 2.36, -0.22), (-0.32, 3.16, -0.22), 0.075, 0.075, n_seg=8)
    st.add_box("iron_bandit", (0.18, 0.22, 0.18), (-0.06, 3.08, -0.22))
    st.add_cylinder("brass_merc", 0.10, 0.10, 0.06, n_seg=14, axis="z", center=(-0.06, 3.04, -0.22))
    st.add_box("tarred_hull", (0.72, 0.48, 0.52), (0.86, 0.44, -0.32))
    for wx in (0.64, 1.08):
        st.add_box("oak_timber", (0.12, 0.96, 0.24), (wx, 0.68, 0.38))
        st.add_box("iron_bandit", (0.14, 0.10, 0.26), (wx, 1.16, 0.38))
    st.add_cylinder("brass_merc", 0.085, 0.085, 0.06, n_seg=12, axis="z", center=(-0.86, 0.38, -0.10))
    st.add_cylinder("iron_bandit", 0.032, 0.032, 0.52, n_seg=10, axis="x", center=(0.86, 0.88, 0.24))
    st.add_tube_between("steel_merc", (0.86, 0.88, 0.24), (-0.86, 0.42, -0.10), 0.016, 0.016, n_seg=8)
    st.add_tube_between("steel_merc", (-0.86, 0.42, -0.10), (-0.86, 3.16, -0.22), 0.016, 0.016, n_seg=8)
    st.add_tube_between("steel_merc", (-0.86, 3.16, -0.22), (-0.06, 3.14, -0.22), 0.016, 0.016, n_seg=8)

    pv_gibbet = MultiMatMeshBuilder("Mesh_GibbetCage", mats)
    pv_gibbet.add_annulus("iron_bandit", 0.30, 0.35, -0.38, -0.32, n_seg=14, axis="y")
    pv_gibbet.add_annulus("iron_bandit", 0.30, 0.35, 0.32, 0.38, n_seg=14, axis="y")
    for k in range(6):
        a = k * TAU / 6.0
        cx_k, cz_k = math.cos(a) * 0.32, math.sin(a) * 0.32
        pv_gibbet.add_cylinder("iron_bandit", 0.022, 0.022, 0.72, n_seg=8, center=(cx_k, 0.0, cz_k))
        if k % 2 == 0:
            pv_gibbet.add_tube_between("iron_bandit", (cx_k, 0.36, cz_k), (0.0, 0.58, 0.0), 0.016, 0.014, n_seg=6)
    pv_gibbet.add_torus("iron_bandit", 0.055, 0.016, n_maj=12, n_min=6, axis="z", offset=(0.0, 0.60, 0.0))
    pv_gibbet.add_tube_between("iron_bandit", (0.0, 0.60, 0.0), (0.0, 1.44, 0.0), 0.022, 0.022, n_seg=8)
    for cy_link in (0.74, 0.92, 1.10, 1.28):
        pv_gibbet.add_torus("steel_merc", 0.036, 0.012, n_maj=10, n_min=5, axis="z", offset=(0.0, cy_link, 0.0))

    pv_cap = MultiMatMeshBuilder("Mesh_OutlawWinch", mats)
    pv_cap.add_cylinder("iron_bandit", 0.038, 0.038, 0.68, n_seg=10, axis="x", center=(0.04, 0.0, 0.0))
    pv_cap.add_cylinder("iron_bandit", 0.15, 0.15, 0.26, n_seg=14, axis="x", center=(0.0, 0.0, 0.0))
    pv_cap.add_cylinder("liana_cord", 0.17, 0.17, 0.20, n_seg=14, axis="x", center=(0.0, 0.0, 0.0))
    pv_cap.add_box("oak_timber", (0.045, 0.48, 0.045), (0.34, 0.0, 0.0))

    out.append(("bandits", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_DiverCage", translation=(-0.06, 1.76, -0.22), visual=pv_gibbet),
            SceneNodeSpec(name="Pivot_Flywheel", translation=(0.86, 1.15, 0.38), visual=pv_cap),
        ] + _op_children(sid, (0.0, 0.0, 1.50), (3.10, 3.36, 2.20))
    )))

    # 9. bdt_glass_eater_naphtha_retort_rig
    sid = "bdt_glass_eater_naphtha_retort_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("stone_plinth", (2.90, 0.16, 2.00), (0.0, 0.08, 0.0))
    st.add_cylinder("firebrick", 0.58, 0.52, 0.84, n_seg=16, center=(-0.68, 0.58, -0.10))
    st.add_box("iron_bandit", (0.06, 0.46, 0.24), (-0.91, 0.54, 0.55))
    st.add_box("iron_bandit", (0.06, 0.46, 0.16), (-0.43, 0.54, 0.51))
    st.add_box("iron_bandit", (0.54, 0.05, 0.20), (-0.67, 0.755, 0.53))
    st.add_box("iron_bandit", (0.54, 0.05, 0.20), (-0.67, 0.325, 0.53))
    st.add_sphere("ember_glow", 0.16, center=(-0.68, 0.52, 0.46), scale_xyz=(1.0, 0.8, 0.45))
    st.add_lathe("copper_still", [(0.0, 0.0), (0.46, 0.06), (0.48, 0.34), (0.18, 0.68)], n_seg=18, offset=(-0.68, 1.00, -0.10))
    st.add_polyline_taper("copper_still", [(-0.68, 1.66, -0.10), (0.05, 1.84, -0.10), (0.76, 1.28, -0.10)], 0.08, 0.045, n_seg=10)
    st.add_cylinder("tarred_hull", 0.48, 0.44, 1.04, n_seg=16, center=(0.76, 0.68, -0.10))
    st.add_cylinder("brass_merc", 0.055, 0.045, 0.22, n_seg=12, axis="z", center=(0.76, 1.02, 0.38))

    pv_door = MultiMatMeshBuilder("Mesh_FurnaceDoor", mats)
    pv_door.add_cylinder("iron_bandit", 0.025, 0.025, 0.24, n_seg=8, center=(0.0, 0.0, 0.0))
    pv_door.add_box("iron_bandit", (0.36, 0.32, 0.035), (0.20, 0.0, 0.022))

    pv_valve = MultiMatMeshBuilder("Mesh_CondenserValve", mats)
    pv_valve.add_cylinder("brass_merc", 0.045, 0.045, 0.08, n_seg=10, axis="z", center=(0.0, 0.0, -0.02))
    pv_valve.add_annulus("brass_merc", 0.14, 0.19, 0.0, 0.04, n_seg=16, axis="z")
    pv_valve.add_box("brass_merc", (0.36, 0.035, 0.035), (0.0, 0.0, 0.02))

    out.append(("bandits", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_FireboxDoor", translation=(-0.89, 0.54, 0.66), visual=pv_door),
            SceneNodeSpec(name="Pivot_BleedValve", translation=(0.76, 1.02, 0.48), visual=pv_valve),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(-0.68, 0.54, 0.52)),
        ] + _op_children(sid, (0.0, 0.0, 1.44), (2.90, 2.02, 2.00))
    )))

    # 10. bdt_lookout_mirror_tripwire_rig
    sid = "bdt_lookout_mirror_tripwire_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("stone_plinth", 1.38, 1.26, 0.20, n_seg=12, smooth=False, center=(0.0, 0.10, 0.0))
    for k in range(3):
        a = k * TAU / 3.0
        st.add_tube_between("oak_timber", (-0.64 + math.cos(a) * 0.38, 0.20, math.sin(a) * 0.38), (-0.64, 1.22, 0.0), 0.042, 0.032, n_seg=8)
    # Square brass gimbal U-fork cradling heliograph mirror at (-0.64, 1.56, 0.0) with > 4 cm rim clearance!
    st.add_box("brass_merc", (0.68, 0.045, 0.06), (-0.64, 1.24, 0.0))
    for sx_y in (-0.96, -0.32):
        st.add_box("brass_merc", (0.045, 0.36, 0.06), (sx_y, 1.40, 0.0))
    st.add_box("oak_timber", (0.14, 1.96, 0.14), (0.74, 1.18, -0.22))
    st.add_box("oak_timber", (0.14, 0.12, 0.56), (0.74, 2.12, 0.02))
    st.add_box("iron_bandit", (0.08, 0.10, 0.08), (0.74, 2.04, 0.22))

    pv_mir = MultiMatMeshBuilder("Mesh_Heliograph", mats)
    pv_mir.add_cylinder("brass_merc", 0.022, 0.022, 0.68, n_seg=8, axis="x", center=(0.0, 0.0, 0.0))
    pv_mir.add_cylinder("brass_merc", 0.25, 0.25, 0.05, n_seg=20, axis="z", center=(0.0, 0.0, 0.0))
    pv_mir.add_annulus("steel_merc", 0.02, 0.21, 0.025, 0.04, n_seg=20, axis="z")

    pv_bell = MultiMatMeshBuilder("Mesh_TripwireBell", mats)
    pv_bell.add_cylinder("iron_bandit", 0.022, 0.022, 0.14, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_bell.add_box("iron_bandit", (0.14, 0.05, 0.06), (0.0, -0.04, 0.0))
    pv_bell.add_lathe("brass_merc", [(0.04, 0.0), (0.14, -0.10), (0.18, -0.26)], n_seg=16, offset=(0.0, -0.08, 0.0))

    out.append(("bandits", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_SpeculumMirror", translation=(-0.64, 1.56, 0.0), visual=pv_mir),
            SceneNodeSpec(name="Pivot_BellYoke", translation=(0.74, 2.00, 0.22), visual=pv_bell),
        ] + _op_children(sid, (0.0, 0.0, 1.42), (2.76, 2.34, 2.76))
    )))

    # 11. merc_bourse_contract_board_rig
    sid = "merc_bourse_contract_board_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("stone_plinth", (2.90, 0.18, 1.96), (0.0, 0.09, 0.0))
    st.add_box("oak_timber", (0.86, 0.88, 0.62), (-0.66, 0.62, 0.0))
    st.add_cylinder("brass_merc", 0.11, 0.13, 0.06, n_seg=14, center=(-0.66, 1.09, 0.0))
    st.add_quad_panel("plaque_merc", 0.56, 0.46, (-0.66, 0.66, 0.33))
    for sx in (0.38, 1.14):
        st.add_cylinder("oak_timber", 0.075, 0.065, 2.10, n_seg=10, center=(sx, 1.23, -0.18))
    st.add_box("oak_timber", (0.98, 0.14, 0.18), (0.76, 2.34, -0.18))
    st.add_tube_between("iron_bandit", (1.14, 2.08, -0.18), (0.98, 2.08, 0.18), 0.025, 0.022, n_seg=8)
    for gx_c in (0.58, 0.94):
        st.add_tube_between("liana_cord", (gx_c, 2.28, -0.18), (gx_c, 1.94, -0.18), 0.012, 0.012, n_seg=6)
    st.add_cylinder("brass_merc", 0.30, 0.30, 0.05, n_seg=20, axis="z", center=(0.76, 1.72, -0.18))

    pv_car = MultiMatMeshBuilder("Mesh_CharterCarousel", mats)
    pv_car.add_cylinder("brass_merc", 0.048, 0.048, 0.46, n_seg=12, center=(0.0, 0.21, 0.0))
    for k in range(4):
        a = k * TAU / 4.0
        pv_car.add_box("brass_merc", (0.24, 0.025, 0.025), (math.cos(a) * 0.12, 0.26, math.sin(a) * 0.12), rot=rot_y(-a))
        pv_car.add_box("crimson_wax", (0.18, 0.24, 0.03), (math.cos(a) * 0.24, 0.26, math.sin(a) * 0.24), rot=rot_y(-a))

    pv_str = MultiMatMeshBuilder("Mesh_GongStriker", mats)
    pv_str.add_tube_between("liana_cord", (0.0, 0.0, 0.0), (0.0, -0.24, 0.0), 0.012, 0.012, n_seg=6)
    pv_str.add_tube_between("oak_timber", (0.0, -0.24, 0.0), (-0.18, -0.34, -0.12), 0.022, 0.022, n_seg=8)
    pv_str.add_sphere("crimson_wax", 0.055, center=(-0.20, -0.35, -0.14))

    out.append(("mercenaries", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_CrownGear", translation=(-0.66, 1.11, 0.0), visual=pv_car),
            SceneNodeSpec(name="Pivot_GongStriker", translation=(0.98, 2.06, 0.18), visual=pv_str),
        ] + _op_children(sid, (0.0, 0.0, 1.44), (2.90, 2.48, 1.96))
    )))

    # 12. merc_paymaster_talent_strongbox_rig
    sid = "merc_paymaster_talent_strongbox_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("stone_plinth", (2.80, 0.16, 1.86), (0.0, 0.08, 0.0))
    st.add_box("oak_timber", (1.06, 0.72, 0.74), (-0.58, 0.52, 0.0))
    st.add_cylinder("brass_merc", 0.052, 0.042, 0.80, n_seg=12, center=(-0.58, 1.28, -0.22))
    st.add_tube_between("brass_merc", (-0.58, 1.66, -0.22), (-0.58, 1.72, 0.0), 0.026, 0.022, n_seg=8)
    st.add_box("steel_merc", (0.86, 0.52, 0.62), (0.72, 0.42, 0.0))
    st.add_quad_panel("plaque_merc", 0.42, 0.34, (0.72, 0.44, 0.33))

    pv_scale = MultiMatMeshBuilder("Mesh_TalentScale", mats)
    pv_scale.add_box("brass_merc", (0.06, 0.08, 0.06), (0.0, 0.02, 0.0))
    pv_scale.add_box("brass_merc", (0.68, 0.04, 0.04), (0.0, 0.0, 0.0))
    for sx in (-0.30, 0.30):
        for ca_p in (-0.06, 0.06):
            pv_scale.add_tube_between("brass_merc", (sx, 0.0, 0.0), (sx + ca_p, -0.22, 0.0), 0.007, 0.007, n_seg=6)
        pv_scale.add_cylinder("brass_merc", 0.10, 0.08, 0.03, n_seg=14, center=(sx, -0.23, 0.0))

    pv_lid = MultiMatMeshBuilder("Mesh_CofferLid", mats)
    pv_lid.add_cylinder("iron_bandit", 0.026, 0.026, 0.58, n_seg=10, axis="z", center=(0.0, 0.0, 0.0))
    pv_lid.add_box("steel_merc", (0.84, 0.07, 0.60), (0.42, 0.04, 0.0))
    pv_lid.add_box("brass_merc", (0.86, 0.03, 0.08), (0.42, 0.085, 0.0))

    out.append(("mercenaries", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BalanceBeam", translation=(-0.58, 1.70, 0.0), visual=pv_scale),
            SceneNodeSpec(name="Pivot_FireboxDoor", translation=(0.30, 0.69, 0.0), visual=pv_lid),
        ] + _op_children(sid, (0.0, 0.0, 1.40), (2.80, 2.02, 1.86))
    )))

    # 13. merc_company_forge_wain_rig (SPOKED WHEELS + AXLE-TREES + CONNECTED BELLOWS & GRINDSTONE TROUGH!)
    sid = "merc_company_forge_wain_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("stone_plinth", (3.00, 0.14, 2.10), (0.0, 0.07, 0.0))
    for sz in (-0.58, 0.52):
        st.add_box("oak_timber", (1.72, 0.12, 0.14), (0.0, 0.52, sz))
        st.add_box("oak_timber", (1.28, 0.18, 0.14), (0.0, 0.66, sz))
        for sx in (-0.84, 0.84):
            _spoked_wagon_wheel_x(st, "oak_timber", "iron_bandit", "brass_merc", 0.38, 0.09, sx, 0.52, sz, n_spokes=8)
    st.add_box("oak_timber", (1.58, 0.16, 1.78), (0.0, 0.80, -0.02))
    st.add_box("firebrick", (0.72, 0.34, 0.72), (-0.34, 1.05, 0.08))
    st.add_sphere("ember_glow", 0.22, center=(-0.34, 1.24, 0.08), scale_xyz=(1.0, 0.45, 1.0))
    st.add_box("tarred_hull", (0.46, 0.24, 0.42), (-0.34, 1.00, -0.54))
    st.add_tube_between("iron_bandit", (-0.34, 1.02, -0.34), (-0.34, 1.06, -0.24), 0.035, 0.028, n_seg=8)
    st.add_box("oak_timber", (0.12, 0.76, 0.12), (-0.66, 1.24, -0.72))
    for sz_c in (-0.79, -0.65):
        st.add_box("iron_bandit", (0.10, 0.14, 0.03), (-0.66, 1.62, sz_c))
    # Mounted oak grindstone water-trough (`y_top = 1.02`) & twin axle uprights (`gx_u = 0.38, 0.74`)
    st.add_box("tarred_hull", (0.40, 0.14, 0.66), (0.56, 0.95, -0.44))
    for gx_u in (0.38, 0.74):
        st.add_box("oak_timber", (0.06, 0.48, 0.12), (gx_u, 1.12, -0.44))

    pv_bel = MultiMatMeshBuilder("Mesh_MercBellows", mats)
    pv_bel.add_cylinder("iron_bandit", 0.024, 0.024, 0.18, n_seg=8, axis="z", center=(0.0, 0.0, 0.0))
    pv_bel.add_box("oak_timber", (0.86, 0.065, 0.065), (0.30, 0.0, 0.0))
    pv_bel.add_tube_between("iron_bandit", (0.32, -0.02, 0.14), (0.32, -0.44, 0.18), 0.016, 0.016, n_seg=8)
    pv_bel.add_sphere("brass_merc", 0.042, center=(0.74, 0.0, 0.0))

    pv_whl = MultiMatMeshBuilder("Mesh_MercGrindstone", mats)
    pv_whl.add_cylinder("iron_bandit", 0.028, 0.028, 0.48, n_seg=10, axis="x", center=(0.02, 0.0, 0.0))
    pv_whl.add_cylinder("stone_plinth", 0.22, 0.22, 0.08, n_seg=20, axis="x", center=(0.0, 0.0, 0.0))
    pv_whl.add_box("iron_bandit", (0.03, 0.16, 0.03), (0.25, -0.06, 0.0))

    out.append(("mercenaries", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BalanceBeam", translation=(-0.66, 1.62, -0.72), visual=pv_bel),
            SceneNodeSpec(name="Pivot_Flywheel", translation=(0.56, 1.29, -0.44), visual=pv_whl),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(-0.34, 1.32, 0.08)),
        ] + _op_children(sid, (0.18, 0.0, 1.46), (3.00, 1.92, 2.10))
    )))

    # 14. merc_spin_rocket_battery_rig (SPOKED ARTILLERY WHEELS + AXLE + TRUNNION CRADLE FORK!)
    sid = "merc_spin_rocket_battery_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("stone_plinth", (2.70, 0.14, 2.40), (0.0, 0.07, 0.0))
    st.add_box("oak_timber", (1.58, 0.14, 0.16), (0.0, 0.58, 0.12))
    for sx in (-0.74, 0.74):
        _spoked_wagon_wheel_x(st, "oak_timber", "iron_bandit", "brass_merc", 0.44, 0.10, sx, 0.58, 0.12, n_spokes=10)
    #Inclined artillery trail beams resting on rear ground chock + oak carriage bed
    for sx_t in (-0.36, 0.36):
        st.add_tube_between("oak_timber", (sx_t, 0.72, -0.10), (sx_t * 0.8, 0.18, -1.02), 0.075, 0.065, n_seg=8)
    st.add_box("oak_timber", (1.34, 0.18, 1.38), (0.0, 0.74, -0.06))
    st.add_cylinder("brass_merc", 0.36, 0.40, 0.14, n_seg=18, center=(0.0, 0.90, 0.0))
    # Elevation handwheel stanchion mounted directly on rear-right corner of oak carriage bed!
    st.add_cylinder("oak_timber", 0.07, 0.06, 0.48, n_seg=10, center=(0.54, 1.06, -0.52))
    st.add_cylinder("brass_merc", 0.075, 0.075, 0.08, n_seg=12, axis="x", center=(0.56, 1.28, -0.52))
    st.add_quad_panel("plaque_merc", 0.40, 0.34, (-0.36, 0.74, 0.64))

    pv_rack = MultiMatMeshBuilder("Mesh_RocketTubes", mats)
    # Integral cast-brass azimuth swivel plate + twin side trunnion cheeks supporting the 6-tube rocket rack!
    pv_rack.add_cylinder("brass_merc", 0.30, 0.32, 0.06, n_seg=18, center=(0.0, 0.03, 0.0))
    for sx_c in (-0.36, 0.36):
        pv_rack.add_box("brass_merc", (0.07, 0.34, 0.24), (sx_c, 0.20, 0.0))
    pv_rack.add_box("brass_merc", (0.76, 0.07, 0.52), (0.0, 0.22, 0.0), rot=rot_x(-0.22))
    for rx in (-0.22, 0.0, 0.22):
        for ry in (0.31, 0.45):
            pv_rack.add_cylinder("steel_merc", 0.055, 0.055, 1.04, n_seg=12, axis="z", center=(rx, ry, 0.04), rot=rot_x(-0.22))

    pv_quad = MultiMatMeshBuilder("Mesh_ElevationWheel", mats)
    pv_quad.add_cylinder("iron_bandit", 0.032, 0.032, 0.14, n_seg=10, axis="x", center=(-0.05, 0.0, 0.0))
    pv_quad.add_annulus("brass_merc", 0.14, 0.19, 0.0, 0.04, n_seg=16, axis="x")
    pv_quad.add_box("brass_merc", (0.03, 0.34, 0.03), (0.02, 0.0, 0.0))
    pv_quad.add_box("brass_merc", (0.03, 0.03, 0.34), (0.02, 0.0, 0.0))

    out.append(("mercenaries", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_TurretYaw", translation=(0.0, 0.97, 0.0), visual=pv_rack),
            SceneNodeSpec(name="Pivot_ElevationTrunnion", translation=(0.64, 1.28, -0.52), visual=pv_quad),
        ] + _op_children(sid, (0.0, 0.0, -1.48), (2.70, 1.72, 2.40))
    )))

    return out


def _cargo_socket_children(
    front: Tuple[float, float, float],
    top: Tuple[float, float, float],
    tie: Tuple[float, float, float],
) -> List[SceneNodeSpec]:
    return [
        SceneNodeSpec(name="Socket_Emblem_Front", translation=front),
        SceneNodeSpec(name="Socket_ShippingTag", translation=front),
        SceneNodeSpec(name="Socket_Seal_Top", translation=top),
        SceneNodeSpec(name="Socket_CultureSeal", translation=top),
        SceneNodeSpec(name="Socket_Flourish_Tie", translation=tie),
        SceneNodeSpec(name="Socket_TrimCloth", translation=tie),
    ]


def build_2_trade_cargo_glbs(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, Path, SceneNodeSpec]]:
    out: List[Tuple[str, Path, SceneNodeSpec]] = []

    cid = "scr_deaddrop_bloodwood_ghostpipe_bundle"
    m = MultiMatMeshBuilder(cid, mats)
    m.add_box("bamboo_culm", (0.48, 0.036, 0.36), (0.0, 0.018, 0.0))
    for bz in (-0.095, 0.0, 0.095):
        m.add_cylinder("bloodwood", 0.052, 0.048, 0.46, n_seg=12, axis="x", center=(0.0, 0.092, bz))
    for gx in (-0.11, 0.11):
        m.add_lathe("gourd_shell", [(0.0, 0.0), (0.075, 0.04), (0.082, 0.11), (0.038, 0.17), (0.044, 0.21)], n_seg=16, offset=(gx, 0.135, 0.0))
        m.add_cylinder("plastic_treasure", 0.032, 0.028, 0.024, n_seg=12, center=(gx, 0.352, 0.0))
    for sx in (-0.16, 0.16):
        m.add_torus("liana_cord", 0.165, 0.012, n_maj=16, n_min=5, axis="x", offset=(sx, 0.188, 0.0))
    m.add_quad_panel("plaque_screamer", 0.13, 0.10, (0.0, 0.14, 0.185))
    out.append((cid, TRADE_OUT_DIR / f"{cid}.glb", SceneNodeSpec(
        name=cid, visual=m, children=_cargo_socket_children((0.0, 0.14, 0.19), (0.0, 366e-3, 0.0), (0.16, 0.28, 0.16))
    )))

    cid = "bdt_ol_cache_plunder_sack_and_ransom_crate"
    m = MultiMatMeshBuilder(cid, mats)
    m.add_box("oak_timber", (0.50, 0.24, 0.40), (0.0, 0.12, 0.0))
    for sx in (-0.23, 0.23):
        m.add_box("iron_bandit", (0.032, 0.248, 0.408), (sx, 0.124, 0.0))
    m.add_sphere("burlap_sack", 0.14, center=(-0.10, 0.31, 0.0), scale_xyz=(1.15, 0.78, 0.95))
    m.add_torus("liana_cord", 0.065, 0.012, n_maj=14, n_min=5, offset=(-0.10, 0.39, 0.0))
    m.add_box("tarred_hull", (0.19, 0.12, 0.24), (0.13, 0.30, 0.0))
    m.add_cylinder("crimson_wax", 0.032, 0.032, 0.014, n_seg=14, center=(0.13, 0.365, 0.0))
    out.append((cid, TRADE_OUT_DIR / f"{cid}.glb", SceneNodeSpec(
        name=cid, visual=m, children=_cargo_socket_children((0.0, 0.13, 0.206), (0.13, 0.375, 0.0), (-0.10, 0.39, 0.08))
    )))

    return out


def main() -> None:
    print("=== Building 14 Wave-1 Hero Stations (Screamers, Bandits, Mercs) + 2 Trade Cargo GLBs ===")
    STATION_OUT_DIR.mkdir(parents=True, exist_ok=True)
    TRADE_OUT_DIR.mkdir(parents=True, exist_ok=True)
    mats = build_materials()

    stations = build_all_14_stations(mats)
    assert len(stations) == 14
    for idx, (cult, sid, root_spec) in enumerate(stations, 1):
        joint_gap, min_clr = audit_station_16_phases_connected(sid, root_spec)
        out_p = STATION_OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, sid, [root_spec], mats, "build_bandits_screamers_mercs_stations.py"
        )
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]} != 0"
        assert_glb_100pct_pbr(out_p)
        print(
            f"  [Station {idx:2d}/14] {sid + '.glb':<48} | {tris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | joint_gap={joint_gap * 100.0:4.1f} cm | "
            f"sweep_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:6.1f} KB"
        )

    cargos = build_2_trade_cargo_glbs(mats)
    assert len(cargos) == 2
    for idx, (cid, out_p, c_spec) in enumerate(cargos, 1):
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, cid, [c_spec], mats, "build_bandits_screamers_mercs_stations.py"
        )
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{cid}: min_y={bmin[1]} != 0"
        assert_glb_100pct_pbr(out_p)
        print(
            f"  [Cargo {idx}/2]    {cid + '.glb':<48} | {tris:5d} tris | "
            f"{span[0]:.3f}x{span[2]:.3f}x{span[1]:.3f} m | min_y={bmin[1]:+.5f} | {nbytes / 1024.0:6.1f} KB"
        )
    print("[OK] Exported 14 Wave-1 Hero Stations + 2 Trade Cargo GLBs — 100% 1K PBR & 16-phase kinematic pass!")


if __name__ == "__main__":
    main()
