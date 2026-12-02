#!/usr/bin/env python3
"""
godot/tools/build_andaru_dzagh_kulanewa_stations.py
Deterministic 100%-1K-PBR Procedural Builder for 9 Family B (`Pivot_*`) Hero Stations
for Ash Nomads / Andarū, Dzagh-Vardzi, and The Kulanewa Free-Towns:

  Ash Nomads / Andarū (3):
    1. ashnomad_grub_wine_chitin_still_rig.glb
    2. andaru_rheolith_fume_condenser_rig.glb
    3. andaru_obsidian_knapping_trip_rig.glb
  Dzagh-Vardzi (3 — 0 white quartz, 0 gunpowder!):
    4. dv_chasm_wind_pipe_organ_rig.glb
    5. dv_nephrite_pendulum_wire_saw_rig.glb
    6. dv_golden_fleece_sluice_hammer_rig.glb
  Kulanewa Free-Towns (3 — 0 royal crowns!):
    7. kl_ikki_sampo_valgevask_forge_rig.glb
    8. kl_karum_kiyomizu_wharf_crane_rig.glb
    9. kl_suudme_kellakoda_clearing_bell_rig.glb

Outputs to: `godot/data/stations/andaru_dzagh_kulanewa/*.glb`
"""

from __future__ import annotations

import math
import os
import sys
from pathlib import Path
from typing import Any, Dict, List, Tuple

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

OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "andaru_dzagh_kulanewa"


# ==============================================================================
# 1. CANONICAL IN-WORLD EPIGRAPHY & CULTURAL RELIEF PAINTERS (1024x1024, 0 ENGLISH!)
# ==============================================================================

def _paint_ashnomad_nazca_chitin(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Black-red-yellow Nazca-Dunmer step-fret & Gas-Giant three-arm triskele carapace plaque (0 English!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    red_c = (182, 46, 32)
    yel_c = (232, 184, 48)
    blk_c = (32, 28, 25)
    c = S * 0.5
    dc.rectangle([20, 20, S - 20, S - 20], outline=yel_c, width=16)
    dc.rectangle([44, 44, S - 44, S - 44], outline=red_c, width=10)
    dh.rectangle([20, 20, S - 20, S - 20], outline=215, width=16)
    # Top & bottom Dunmer/Nazca step-fret borders
    step_w = S // 8
    for i in range(8):
        x0 = 48 + i * (S - 96) // 8
        for by in (82, S - 118):
            pts = [(x0, by + 32), (x0, by), (x0 + step_w * 0.65, by), (x0 + step_w * 0.65, by + 20), (x0 + step_w * 0.35, by + 20)]
            dc.line(pts, fill=yel_c if i % 2 == 0 else red_c, width=8)
            dh.line(pts, fill=205, width=8)
    # Central Gas-Giant 3-spiral triskele medallion
    rm = S * 0.24
    dc.ellipse([c - rm, c - rm, c + rm, c + rm], fill=blk_c, outline=red_c, width=12)
    for k in range(3):
        a0 = k * TAU / 3.0 - math.pi * 0.5
        pts = []
        for s in range(28):
            t = s / 27.0
            a = a0 + t * 2.55
            rr = rm * (0.10 + 0.78 * t)
            pts.append((c + math.cos(a) * rr, c + math.sin(a) * rr))
        dc.line(pts, fill=yel_c if k < 2 else red_c, width=14)
        dh.line(pts, fill=225, width=14)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def _paint_dv_nephrite_khachkar(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Sawn emerald-nephrite Bolnisi cross-medallion & pomegranate vine interlace (0 white quartz, 0 English!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    jade_hi = (98, 188, 146)
    brz_c = (212, 168, 78)
    jade_dk = (24, 78, 56)
    c = S * 0.5
    dc.rectangle([24, 24, S - 24, S - 24], outline=brz_c, width=14)
    dh.rectangle([24, 24, S - 24, S - 24], outline=215, width=14)
    rr = S * 0.34
    dc.ellipse([c - rr, c - rr, c + rr, c + rr], fill=jade_dk, outline=jade_hi, width=12)
    # 4 flaring Bolnisi cross arms
    for k in range(4):
        a = k * math.pi * 0.5
        ca, sa = math.cos(a), math.sin(a)
        px, py = -sa, ca
        pts = [
            (c + ca * rr * 0.14 + px * rr * 0.10, c + sa * rr * 0.14 + py * rr * 0.10),
            (c + ca * rr * 0.84 + px * rr * 0.30, c + sa * rr * 0.84 + py * rr * 0.30),
            (c + ca * rr * 0.72, c + sa * rr * 0.72),
            (c + ca * rr * 0.84 - px * rr * 0.30, c + sa * rr * 0.84 - py * rr * 0.30),
            (c + ca * rr * 0.14 - px * rr * 0.10, c + sa * rr * 0.14 - py * rr * 0.10),
        ]
        dc.polygon(pts, fill=jade_hi, outline=brz_c)
        dh.polygon(pts, fill=218)
    dc.ellipse([c - rr * 0.15, c - rr * 0.15, c + rr * 0.15, c + rr * 0.15], fill=brz_c)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.90


def _paint_kl_ampala_seal_dial(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Kulanewa 64-sign ampala-kiri wedge-seal grid & Babylonian lapis/amber tide-ring (0 crowns, 0 English!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    lapis = (32, 66, 126)
    turq = (44, 144, 142)
    amber = (238, 174, 52)
    vask = (218, 224, 220)
    c = S * 0.5
    dc.rectangle([16, 16, S - 16, S - 16], fill=lapis, outline=amber, width=16)
    dc.rectangle([42, 42, S - 42, S - 42], outline=turq, width=10)
    # 16 tide-hour graduations + inner 8x8 = 64 ampala-kiri wedge signs
    rr = S * 0.41
    dc.ellipse([c - rr, c - rr, c + rr, c + rr], outline=vask, width=10)
    for k in range(16):
        a = k * TAU / 16.0
        r0 = rr * (0.84 if k % 2 == 0 else 0.90)
        dc.line([(c + math.cos(a) * r0, c + math.sin(a) * r0), (c + math.cos(a) * rr, c + math.sin(a) * rr)],
                fill=amber if k % 2 == 0 else vask, width=8 if k % 2 == 0 else 5)
    g0, g1 = int(S * 0.24), int(S * 0.76)
    cell = (g1 - g0) / 8.0
    for r in range(8):
        for col in range(8):
            mx = g0 + (col + 0.5) * cell
            my = g0 + (r + 0.5) * cell
            ws = cell * 0.28
            tri = [(mx - ws, my - ws * 0.55), (mx + ws, my), (mx - ws, my + ws * 0.55)]
            dc.polygon(tri, fill=amber if (r + col) % 3 == 0 else vask)
            dh.polygon(tri, fill=215)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


# ==============================================================================
# 2. 1024x1024 (1K) CULTURAL PBR MATERIAL PALETTES
# ==============================================================================

def build_station_materials() -> Dict[str, PBRMatSpec]:
    return {
        # Ash Nomads & Andarū
        "an_chitin_dark": PBRMatSpec("an_chitin_dark", "leather.chitin.carapace", tint=(0.30, 0.23, 0.17), keep=0.55, rough_bias=-0.12, metallic=0.0, tile_m=0.55, out_res=1024),
        "an_chitin_amber": PBRMatSpec("an_chitin_amber", "chitin.millipede", tint=(0.64, 0.40, 0.18), keep=0.58, rough_bias=-0.14, metallic=0.0, tile_m=0.50, out_res=1024),
        "an_nazca_plaque": PBRMatSpec("an_nazca_plaque", "leather.chitin.carapace", tint=(0.24, 0.20, 0.18), keep=0.35, rough_bias=-0.06, metallic=0.0, wrap_repeat=False, out_res=1024, painter=_paint_ashnomad_nazca_chitin),
        "an_basalt_throne": PBRMatSpec("an_basalt_throne", "stone.basalt.polished", tint=(0.24, 0.24, 0.27), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.95, out_res=1024),
        "an_obsidian_core": PBRMatSpec("an_obsidian_core", "stone.obsidian.pancake_flaked", tint=(0.13, 0.14, 0.17), keep=0.65, rough_bias=-0.24, metallic=0.0, tile_m=0.38, out_res=1024),
        "an_copper_still": PBRMatSpec("an_copper_still", "metal.bronze.cast", tint=(0.82, 0.44, 0.26), keep=0.50, rough_bias=-0.08, metallic=0.90, tile_m=0.60, out_res=1024),
        "an_electrum": PBRMatSpec("an_electrum", "metal.brass.braid", tint=(0.90, 0.78, 0.42), keep=0.52, rough_bias=-0.12, metallic=0.92, tile_m=0.50, out_res=1024),
        "an_sulfur_cryst": PBRMatSpec("an_sulfur_cryst", "ground.salt.ochre", tint=(0.94, 0.84, 0.20), keep=0.45, rough_bias=-0.06, metallic=0.0, tile_m=0.45, out_res=1024, emissive_factor=[0.22, 0.18, 0.03]),
        "an_ash_timber": PBRMatSpec("an_ash_timber", "wood.weathered_brown_planks", tint=(0.44, 0.36, 0.28), keep=0.60, rough_bias=0.04, metallic=0.0, tile_m=0.80, out_res=1024),
        "an_ember_bed": PBRMatSpec("an_ember_bed", "ground.mushroom.glow", tint=(0.98, 0.42, 0.14), keep=0.42, rough_bias=0.05, metallic=0.0, tile_m=0.45, out_res=1024, emissive_factor=[1.55, 0.52, 0.12]),
        "an_clay_carboy": PBRMatSpec("an_clay_carboy", "ceramic.terracotta", tint=(0.72, 0.36, 0.24), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.50, out_res=1024),
        "an_hemp_cord": PBRMatSpec("an_hemp_cord", "fibre.rope.twist", tint=(0.70, 0.58, 0.40), keep=0.62, rough_bias=0.06, metallic=0.0, tile_m=0.32, out_res=1024),

        # Dzagh-Vardzi (0 white quartz, 0 gunpowder!)
        "dv_tuff_apricot": PBRMatSpec("dv_tuff_apricot", "rock.sandstone.bedded.red", tint=(0.85, 0.52, 0.36), keep=0.55, rough_bias=0.06, metallic=0.0, tile_m=0.95, out_res=1024),
        "dv_tuff_crimson": PBRMatSpec("dv_tuff_crimson", "rock.sandstone.bedded.red", tint=(0.64, 0.23, 0.18), keep=0.52, rough_bias=0.06, metallic=0.0, tile_m=0.90, out_res=1024),
        "dv_basalt_ablaq": PBRMatSpec("dv_basalt_ablaq", "rock.basalt.vesicular", tint=(0.22, 0.22, 0.25), keep=0.58, rough_bias=0.08, metallic=0.0, tile_m=0.90, out_res=1024),
        "dv_nephrite_jade": PBRMatSpec("dv_nephrite_jade", "rock.malachite", tint=(0.18, 0.58, 0.40), keep=0.55, rough_bias=-0.16, metallic=0.0, tile_m=0.50, out_res=1024),
        "dv_khachkar_relief": PBRMatSpec("dv_khachkar_relief", "rock.malachite", tint=(0.20, 0.56, 0.40), keep=0.35, rough_bias=-0.10, metallic=0.0, wrap_repeat=False, out_res=1024, painter=_paint_dv_nephrite_khachkar),
        "dv_cypress_red": PBRMatSpec("dv_cypress_red", "wood.carved.reddish", tint=(0.56, 0.30, 0.19), keep=0.62, rough_bias=0.02, metallic=0.0, tile_m=0.80, out_res=1024),
        "dv_verdigris_cop": PBRMatSpec("dv_verdigris_cop", "metal.bronze.verdigris", tint=(0.28, 0.62, 0.52), keep=0.62, rough_bias=-0.04, metallic=0.82, tile_m=0.55, out_res=1024),
        "dv_tin_bronze": PBRMatSpec("dv_tin_bronze", "metal.bronze.cast", tint=(0.76, 0.56, 0.26), keep=0.56, rough_bias=-0.06, metallic=0.88, tile_m=0.50, out_res=1024),
        "dv_wicker_basket": PBRMatSpec("dv_wicker_basket", "fibre.wicker", tint=(0.74, 0.58, 0.38), keep=0.64, rough_bias=0.06, metallic=0.0, tile_m=0.42, out_res=1024),
        "dv_golden_fleece": PBRMatSpec("dv_golden_fleece", "fur.wolf", tint=(0.90, 0.78, 0.46), keep=0.52, rough_bias=0.08, metallic=0.12, tile_m=0.45, out_res=1024),

        # Kulanewa Free-Towns (0 royal crowns!)
        "kl_bog_oak": PBRMatSpec("kl_bog_oak", "wood.mahogany", tint=(0.30, 0.21, 0.15), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.85, out_res=1024),
        "kl_pine_tarred": PBRMatSpec("kl_pine_tarred", "wood.weathered_brown_planks", tint=(0.54, 0.40, 0.26), keep=0.62, rough_bias=0.04, metallic=0.0, tile_m=0.80, out_res=1024),
        "kl_valgevask": PBRMatSpec("kl_valgevask", "metal.bronze.cast", tint=(0.86, 0.89, 0.87), keep=0.42, rough_bias=-0.12, metallic=0.92, tile_m=0.55, out_res=1024),
        "kl_paktong": PBRMatSpec("kl_paktong", "metal.brass.braid", tint=(0.78, 0.81, 0.77), keep=0.45, rough_bias=-0.10, metallic=0.90, tile_m=0.50, out_res=1024),
        "kl_amber_gold": PBRMatSpec("kl_amber_gold", "rock.halite.cut", tint=(0.92, 0.60, 0.14), keep=0.48, rough_bias=-0.18, metallic=0.0, tile_m=0.38, out_res=1024, emissive_factor=[0.18, 0.09, 0.01]),
        "kl_lapis_glaze": PBRMatSpec("kl_lapis_glaze", "paving.red_brick", tint=(0.14, 0.30, 0.62), keep=0.42, rough_bias=-0.22, metallic=0.0, tile_m=0.55, out_res=1024),
        "kl_turq_glaze": PBRMatSpec("kl_turq_glaze", "paving.red_brick", tint=(0.18, 0.58, 0.58), keep=0.42, rough_bias=-0.20, metallic=0.0, tile_m=0.55, out_res=1024),
        "kl_limestone": PBRMatSpec("kl_limestone", "stone.travertine", tint=(0.74, 0.71, 0.65), keep=0.60, rough_bias=0.04, metallic=0.0, tile_m=0.95, out_res=1024),
        "kl_flax_bale": PBRMatSpec("kl_flax_bale", "cloth.wool.fulled", tint=(0.84, 0.78, 0.66), keep=0.58, rough_bias=0.08, metallic=0.0, tile_m=0.48, out_res=1024),
        "kl_ampala_dial": PBRMatSpec("kl_ampala_dial", "stone.travertine", tint=(0.22, 0.36, 0.64), keep=0.25, rough_bias=-0.14, metallic=0.0, wrap_repeat=False, out_res=1024, painter=_paint_kl_ampala_seal_dial),
    }


def _build_spoked_wheel(
    mb: MultiMatMeshBuilder, rim_mat: str, spoke_mat: str, hub_mat: str,
    radius: float, rim_thick: float, axial_w: float, n_spokes: int = 8,
    paddles: int = 0, axis: str = "z",
) -> None:
    """Builds a 3D spoked wheel / waterwheel centered at (0,0,0) around `axis` ('z' for XY plane, 'y' for XZ plane)."""
    mb.add_annulus(rim_mat, radius - rim_thick, radius, -0.5 * axial_w, +0.5 * axial_w, n_seg=24, axis=axis)
    mb.add_cylinder(hub_mat, min(0.11, radius * 0.24), min(0.11, radius * 0.24), axial_w * 1.35, n_seg=14, axis=axis)
    for k in range(n_spokes):
        a = k * TAU / n_spokes
        ca, sa = math.cos(a), math.sin(a)
        if axis == "z":
            p0 = (ca * 0.06, sa * 0.06, 0.0)
            p1 = (ca * (radius - rim_thick * 0.5), sa * (radius - rim_thick * 0.5), 0.0)
        else:
            p0 = (ca * 0.06, 0.0, sa * 0.06)
            p1 = (ca * (radius - rim_thick * 0.5), 0.0, sa * (radius - rim_thick * 0.5))
        mb.add_tube_between(spoke_mat, p0, p1, 0.022, 0.018, n_seg=8)
    for k in range(paddles):
        a = k * TAU / paddles
        ca, sa = math.cos(a), math.sin(a)
        if axis == "z":
            mb.add_box(spoke_mat, (0.024, rim_thick * 1.15, axial_w * 0.92),
                       center=(ca * (radius + rim_thick * 0.35), sa * (radius + rim_thick * 0.35), 0.0),
                       rot=rot_z(a - math.pi * 0.5))


# ==============================================================================
# 3. NINE ARTICULATED FAMILY B HERO STATIONS
# ==============================================================================

def build_all_9_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec, Tuple[float, float, float]]]:
    stations: List[Tuple[str, SceneNodeSpec, Tuple[float, float, float]]] = []

    # --------------------------------------------------------------------------
    # 1. ashnomad_grub_wine_chitin_still_rig (Ash Nomads)
    # --------------------------------------------------------------------------
    base = MultiMatMeshBuilder("part", mats)
    base.add_box("an_basalt_throne", (2.56, 0.14, 1.96), center=(0.0, 0.07, 0.0))
    # Firebox hearth on left (-x) + glowing coal bed + Nazca carapace plaque
    base.add_box("an_basalt_throne", (1.04, 0.66, 1.04), center=(-0.64, 0.47, -0.06))
    base.add_box("an_ember_bed", (0.48, 0.22, 0.14), center=(-0.64, 0.34, 0.44))
    base.add_box("an_nazca_plaque", (0.58, 0.32, 0.04), center=(-0.64, 0.62, 0.48))
    # Chitin-plated copper alembic pot & ribbed dome
    base.add_lathe("an_copper_still", [
        (0.0, 0.0), (0.42, 0.0), (0.48, 0.28), (0.44, 0.58), (0.28, 0.86), (0.14, 1.04), (0.0, 1.06)
    ], n_seg=20, offset=(-0.64, 0.80, -0.06))
    for k in range(6):
        a = k * TAU / 6.0
        cx, cz = -0.64 + math.cos(a) * 0.44, -0.06 + math.sin(a) * 0.44
        base.add_box("an_chitin_amber", (0.12, 0.52, 0.04), center=(cx, 1.18, cz), rot=rot_y(-a))
    # Swan-neck copper lyne arm arching over to chitin-banded cooling worm-tub (+x)
    base.add_polyline_taper("an_copper_still", [
        (-0.64, 1.78, -0.06), (-0.32, 2.08, -0.06), (0.24, 1.96, -0.04), (0.62, 1.32, -0.02)
    ], 0.075, 0.042, n_seg=12)
    base.add_cylinder("an_ash_timber", 0.46, 0.42, 1.08, n_seg=18, center=(0.62, 0.68, -0.02))
    for hy in (0.34, 0.68, 1.02):
        base.add_torus("an_chitin_dark", 0.45, 0.024, n_maj=20, n_min=6, offset=(0.62, hy, -0.02))
    # Distillate spigot & terracotta grub-wine carboy on front pedestal
    base.add_tube_between("an_copper_still", (0.62, 0.36, 0.40), (0.62, 0.32, 0.62), 0.022, 0.018, n_seg=8)
    base.add_lathe("an_clay_carboy", [(0.0, 0.0), (0.15, 0.0), (0.20, 0.18), (0.12, 0.38), (0.07, 0.46), (0.0, 0.46)],
                   n_seg=16, offset=(0.62, 0.14, 0.66))
    # Front/back axle-cradle bearing stanchions for rotary cooling worm-wheel (at z = -0.86 & -0.54, flanking wheel z = -0.70!)
    for sz in (-0.88, -0.52):
        base.add_box("an_ash_timber", (0.10, 1.46, 0.08), center=(0.62, 0.87, sz))

    pv_wheel = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv_wheel, "an_chitin_amber", "an_ash_timber", "an_copper_still", 0.38, 0.055, 0.10, n_spokes=6, paddles=10, axis="z")

    pv_stir = MultiMatMeshBuilder("part", mats)
    pv_stir.add_cylinder("an_copper_still", 0.026, 0.026, 0.44, n_seg=10, center=(0.0, 0.24, 0.0))
    pv_stir.add_cylinder("an_chitin_dark", 0.22, 0.22, 0.045, n_seg=14, center=(0.0, 0.42, 0.0))
    for k in range(4):
        a = k * TAU / 4.0
        pv_stir.add_box("an_chitin_amber", (0.42, 0.036, 0.05), center=(0.0, 0.30, 0.0), rot=rot_y(a))

    root1 = SceneNodeSpec("ashnomad_grub_wine_chitin_still_rig", visual=base, children=[
        SceneNodeSpec("Pivot_WaterWheel", visual=pv_wheel, translation=(0.62, 1.52, -0.70)),
        SceneNodeSpec("Pivot_WheelShaft", visual=pv_stir, translation=(-0.64, 1.94, -0.06)),
        SceneNodeSpec("Socket_EmberGlow", translation=(-0.64, 0.36, 0.52)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.0, 0.0, 1.25)),
        SceneNodeSpec("Anchor_Player", translation=(0.55, 0.0, 1.30)),
        SceneNodeSpec("ashnomad_still-convcolonly", collider=build_convex_box_collider((2.48, 1.95, 1.88), y0=0.0)),
    ])
    stations.append(("ashnomad_grub_wine_chitin_still_rig", root1, (2.60, 2.00, 2.50)))

    # --------------------------------------------------------------------------
    # 2. andaru_rheolith_fume_condenser_rig (Andarū)
    # --------------------------------------------------------------------------
    base2 = MultiMatMeshBuilder("part", mats)
    base2.add_box("an_basalt_throne", (2.68, 0.16, 2.16), center=(0.0, 0.08, 0.0))
    # Hexagonal columnar-basalt & electrum volcanic fume condenser tower (-x)
    base2.add_cylinder("an_basalt_throne", 0.56, 0.38, 2.86, n_seg=6, smooth=False, center=(-0.56, 1.59, -0.18))
    for ey, er in ((0.68, 0.53), (1.42, 0.48), (2.16, 0.43), (2.88, 0.39)):
        base2.add_torus("an_electrum", er, 0.028, n_maj=6, n_min=6, offset=(-0.56, ey, -0.18))
    base2.add_lathe("an_electrum", [(0.0, 0.0), (0.38, 0.0), (0.20, 0.28), (0.12, 0.42), (0.0, 0.44)],
                    n_seg=12, offset=(-0.56, 3.02, -0.18))
    base2.add_box("an_ember_bed", (0.36, 0.24, 0.12), center=(-0.56, 0.44, 0.34))
    base2.add_box("an_nazca_plaque", (0.48, 0.48, 0.04), center=(-0.56, 1.06, 0.34))
    # Serpentine electrum cooling coil & basalt bellows chest (+x, +z)
    base2.add_polyline_tube("an_electrum", [
        (-0.20, 2.48, -0.18), (0.18, 2.48, -0.48), (0.58, 2.26, -0.48)
    ], 0.038, n_seg=10)
    base2.add_box("an_basalt_throne", (0.82, 0.68, 0.78), center=(0.64, 0.50, 0.34))
    base2.add_box("an_chitin_dark", (0.72, 0.10, 0.68), center=(0.64, 0.88, 0.34))
    # Wide stanchions for sulfur-crystal sublimator drum (z = -0.82 and z = -0.14, drum at z = -0.48)
    for sz in (-0.82, -0.14):
        base2.add_box("an_basalt_throne", (0.14, 1.72, 0.12), center=(0.58, 1.02, sz))

    pv_bellows = MultiMatMeshBuilder("part", mats)
    pv_bellows.add_cylinder("an_electrum", 0.055, 0.055, 0.10, n_seg=12, center=(0.0, 0.06, 0.0))
    pv_bellows.add_tube_between("an_ash_timber", (0.0, 0.07, 0.0), (0.0, 0.09, 0.68), 0.032, 0.026, n_seg=10)
    pv_bellows.add_sphere("an_electrum", 0.048, center=(0.0, 0.09, 0.70))

    pv_drum = MultiMatMeshBuilder("part", mats)
    pv_drum.add_cylinder("an_chitin_dark", 0.32, 0.32, 0.38, n_seg=16, axis="z", center=(0.0, 0.0, 0.0))
    for k in range(8):
        a = k * TAU / 8.0
        pv_drum.add_crystal_prism("an_sulfur_cryst", (math.cos(a) * 0.29, math.sin(a) * 0.29, 0.0),
                                  (math.cos(a), math.sin(a), 0.0), 0.048, 0.12, n_sides=6)

    root2 = SceneNodeSpec("andaru_rheolith_fume_condenser_rig", visual=base2, children=[
        SceneNodeSpec("Pivot_PullBar", visual=pv_bellows, translation=(0.64, 1.08, 0.34)),
        SceneNodeSpec("Pivot_MainDrum", visual=pv_drum, translation=(0.58, 1.68, -0.48)),
        SceneNodeSpec("Socket_EmberGlow", translation=(-0.56, 0.44, 0.44)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.64, 0.0, 1.32)),
        SceneNodeSpec("Anchor_Player", translation=(-0.10, 0.0, 1.36)),
        SceneNodeSpec("andaru_condenser-convcolonly", collider=build_convex_box_collider((2.60, 2.80, 2.08), y0=0.0)),
    ])
    stations.append(("andaru_rheolith_fume_condenser_rig", root2, (2.70, 2.20, 3.46)))

    # --------------------------------------------------------------------------
    # 3. andaru_obsidian_knapping_trip_rig (Andarū)
    # --------------------------------------------------------------------------
    base3 = MultiMatMeshBuilder("part", mats)
    base3.add_box("an_basalt_throne", (2.24, 0.14, 1.76), center=(0.0, 0.07, 0.0))
    for sx in (-0.92, 0.92):
        for sz in (-0.64, 0.64):
            base3.add_box("an_ash_timber", (0.12, 0.68, 0.12), center=(sx, 0.48, sz))
    base3.add_box("an_ash_timber", (2.12, 0.10, 1.52), center=(0.0, 0.85, 0.0))
    # Obsidian flake-core clamped on left (-0.52, y = 0.90..1.14) + rear drill gallows (z = -0.48, top arm y = 2.18)
    base3.add_rock_boulder("an_obsidian_core", (0.20, 0.12, 0.18), base_y=0.90, cx=-0.52, cz=0.0, seed=17)
    base3.add_box("an_ash_timber", (0.11, 1.34, 0.11), center=(-0.52, 1.56, -0.48))
    base3.add_box("an_chitin_dark", (0.14, 0.10, 0.62), center=(-0.52, 2.18, -0.22))
    # Water drip gourd & Nazca front apron
    base3.add_box("an_nazca_plaque", (0.76, 0.28, 0.035), center=(0.0, 0.62, 0.77))

    pv_lap = MultiMatMeshBuilder("part", mats)
    pv_lap.add_cylinder("an_basalt_throne", 0.36, 0.36, 0.09, n_seg=24, center=(0.0, 0.08, 0.0))
    pv_lap.add_cylinder("an_obsidian_core", 0.24, 0.24, 0.03, n_seg=20, center=(0.0, 0.135, 0.0))
    pv_lap.add_cylinder("an_electrum", 0.055, 0.055, 0.18, n_seg=12, center=(0.0, 0.10, 0.0))

    pv_spindle = MultiMatMeshBuilder("part", mats)
    pv_spindle.add_cylinder("an_ash_timber", 0.022, 0.016, 0.56, n_seg=10, center=(0.0, 0.04, 0.0))
    pv_spindle.add_cylinder("an_chitin_amber", 0.16, 0.16, 0.055, n_seg=16, center=(0.0, 0.10, 0.0))
    pv_spindle.add_box("an_hemp_cord", (0.38, 0.028, 0.028), center=(0.0, 0.22, 0.0))

    root3 = SceneNodeSpec("andaru_obsidian_knapping_trip_rig", visual=base3, children=[
        SceneNodeSpec("Pivot_WheelShaft", visual=pv_lap, translation=(0.52, 1.02, 0.0)),
        SceneNodeSpec("Pivot_Spindle", visual=pv_spindle, translation=(-0.52, 1.58, 0.0)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.0, 0.0, 1.18)),
        SceneNodeSpec("Anchor_Player", translation=(0.52, 0.0, 1.22)),
        SceneNodeSpec("andaru_knapping-convcolonly", collider=build_convex_box_collider((2.18, 1.35, 1.68), y0=0.0)),
    ])
    stations.append(("andaru_obsidian_knapping_trip_rig", root3, (2.25, 1.80, 2.25)))

    # --------------------------------------------------------------------------
    # 4. dv_chasm_wind_pipe_organ_rig (Dzagh-Vardzi — 0 white quartz, 0 gunpowder!)
    # --------------------------------------------------------------------------
    base4 = MultiMatMeshBuilder("part", mats)
    # Polychrome ablaq cliff-prow plinth (alternating apricot tuff & charcoal basalt)
    base4.add_box("dv_basalt_ablaq", (3.00, 0.22, 2.40), center=(0.0, 0.11, -0.10))
    base4.add_box("dv_tuff_apricot", (2.86, 0.22, 2.26), center=(0.0, 0.33, -0.10))
    base4.add_box("dv_basalt_ablaq", (2.74, 0.20, 2.14), center=(0.0, 0.54, -0.10))
    base4.add_box("dv_tuff_crimson", (2.80, 0.10, 2.20), center=(0.0, 0.69, -0.10))
    base4.add_box("dv_khachkar_relief", (0.58, 0.52, 0.05), center=(-0.62, 0.42, 1.02))
    # Wind-organ chest & 9 graduated verdigris-copper / red-cypress chasm pipes (-x)
    base4.add_box("dv_cypress_red", (1.36, 0.54, 0.62), center=(-0.62, 1.01, -0.44))
    for i in range(9):
        px = -1.16 + i * 0.135
        ph = 1.92 - abs(i - 4) * 0.22
        mat_p = "dv_verdigris_cop" if i % 2 == 0 else "dv_tin_bronze"
        base4.add_cylinder(mat_p, 0.048, 0.054, ph, n_seg=12, center=(px, 1.28 + 0.5 * ph, -0.44))
    # Cantilevered red-cypress gondola davit A-frame (+x)
    for sx in (0.42, 1.02):
        base4.add_tube_between("dv_cypress_red", (sx, 0.74, -0.58), (0.72, 3.12, 0.56), 0.065, 0.052, n_seg=8)
        base4.add_box("dv_cypress_red", (0.11, 1.12, 0.11), center=(sx, 1.30, -0.58))
    base4.add_tube_between("dv_cypress_red", (0.72, 2.86, -0.40), (0.72, 3.12, 0.72), 0.06, 0.05, n_seg=8)

    pv_anem = MultiMatMeshBuilder("part", mats)
    pv_anem.add_cylinder("dv_tin_bronze", 0.032, 0.026, 0.26, n_seg=10, center=(0.0, 0.13, 0.0))
    for k in range(4):
        a = k * TAU / 4.0
        ca, sa = math.cos(a), math.sin(a)
        pv_anem.add_tube_between("dv_tin_bronze", (0.0, 0.20, 0.0), (ca * 0.30, 0.20, sa * 0.30), 0.012, 0.012, n_seg=6)
        pv_anem.add_sphere("dv_verdigris_cop", 0.062, center=(ca * 0.32, 0.20, sa * 0.32), scale_xyz=(1.0, 1.0, 0.65))

    pv_crank = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv_crank, "dv_tin_bronze", "dv_cypress_red", "dv_tin_bronze", 0.28, 0.04, 0.07, n_spokes=6, axis="z")
    pv_crank.add_cylinder("dv_cypress_red", 0.020, 0.020, 0.16, n_seg=8, axis="z", center=(0.22, 0.0, -0.10))

    pv_sheave = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv_sheave, "dv_tin_bronze", "dv_tin_bronze", "dv_verdigris_cop", 0.20, 0.038, 0.06, n_spokes=6, axis="z")

    pv_gondola = MultiMatMeshBuilder("part", mats)
    pv_gondola.add_cylinder("dv_wicker_basket", 0.26, 0.32, 0.48, n_seg=14, center=(0.0, -0.18, 0.0))
    pv_gondola.add_torus("dv_cypress_red", 0.32, 0.026, n_maj=16, n_min=6, offset=(0.0, 0.06, 0.0))
    for k in range(4):
        a = k * TAU / 4.0 + 0.4
        pv_gondola.add_tube_between("an_hemp_cord", (math.cos(a) * 0.30, 0.06, math.sin(a) * 0.30), (0.0, 0.56, 0.0), 0.012, 0.012, n_seg=6)

    root4 = SceneNodeSpec("dv_chasm_wind_pipe_organ_rig", visual=base4, children=[
        SceneNodeSpec("Pivot_WheelShaft", visual=pv_anem, translation=(-0.62, 3.42, -0.44)),
        SceneNodeSpec("Pivot_WindlassCrank", visual=pv_crank, translation=(0.72, 1.38, -0.84)),
        SceneNodeSpec("Pivot_SheavePulley", visual=pv_sheave, translation=(0.72, 3.12, 1.04)),
        SceneNodeSpec("Pivot_BosunChair", visual=pv_gondola, translation=(0.72, 1.58, 1.04)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.72, 0.0, -1.48)),
        SceneNodeSpec("Anchor_Player", translation=(-0.45, 0.0, 1.45)),
        SceneNodeSpec("dv_wind_organ-convcolonly", collider=build_convex_box_collider((2.92, 2.40, 2.28), y0=0.0, cz=-0.10)),
    ])
    stations.append(("dv_chasm_wind_pipe_organ_rig", root4, (3.10, 2.75, 3.70)))

    # --------------------------------------------------------------------------
    # 5. dv_nephrite_pendulum_wire_saw_rig (Dzagh-Vardzi — 0 white quartz!)
    # --------------------------------------------------------------------------
    base5 = MultiMatMeshBuilder("part", mats)
    base5.add_box("dv_basalt_ablaq", (3.24, 0.18, 2.20), center=(0.0, 0.09, 0.0))
    base5.add_box("dv_tuff_apricot", (2.06, 0.34, 1.84), center=(0.48, 0.35, 0.0))
    # Split emerald-nephrite boulder with an open 18 cm sawn kerf along z = 0 (cheek halves at z = -0.27 & +0.27!)
    for sz, sd in ((-0.27, 21), (0.27, 29)):
        base5.add_box("dv_nephrite_jade", (0.76, 0.56, 0.34), center=(0.48, 0.80, sz))
    base5.add_box("dv_khachkar_relief", (0.48, 0.36, 0.04), center=(0.48, 0.80, 0.45))
    # Overhead red-cypress saw gantry (posts at x = -0.34 & +1.30, z = -0.68 & +0.68) + garnet-sand slurry hopper
    for sx in (-0.34, 1.30):
        for sz in (-0.68, 0.68):
            base5.add_box("dv_cypress_red", (0.12, 2.16, 0.12), center=(sx, 1.60, sz))
        base5.add_box("dv_cypress_red", (0.12, 0.12, 1.48), center=(sx, 2.72, 0.0))
    for sz in (-0.68, 0.68):
        base5.add_box("dv_cypress_red", (1.78, 0.12, 0.12), center=(0.48, 2.84, sz))
    base5.add_lathe("dv_cypress_red", [(0.0, 0.0), (0.08, 0.0), (0.24, 0.34), (0.24, 0.40), (0.0, 0.40)],
                    n_seg=4, smooth_radial=False, offset=(0.48, 2.32, -0.68))

    pv_ww5 = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv_ww5, "dv_cypress_red", "dv_cypress_red", "dv_tin_bronze", 0.72, 0.08, 0.24, n_spokes=8, paddles=14, axis="z")

    # Bounded horizontal-sliding wire-saw bow frame (`Pivot_CounterweightSlide` -> `slide_x` ±0.10 m)
    # Wire passes cleanly at z = 0.00, y_local = -0.78 -> world y = 0.94 m right down the open 18 cm kerf!
    pv_saw = MultiMatMeshBuilder("part", mats)
    pv_saw.add_box("dv_cypress_red", (1.04, 0.08, 0.08), center=(0.0, 0.34, 0.0))
    for sx in (-0.48, 0.48):
        pv_saw.add_box("dv_cypress_red", (0.07, 1.14, 0.07), center=(sx, -0.22, 0.0))
    pv_saw.add_tube_between("dv_tin_bronze", (-0.48, -0.76, 0.0), (0.48, -0.76, 0.0), 0.009, 0.009, n_seg=8)

    root5 = SceneNodeSpec("dv_nephrite_pendulum_wire_saw_rig", visual=base5, children=[
        SceneNodeSpec("Pivot_WaterWheel", visual=pv_ww5, translation=(-1.24, 1.18, -0.68)),
        SceneNodeSpec("Pivot_CounterweightSlide", visual=pv_saw, translation=(0.48, 1.72, 0.0)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.48, 0.0, 1.32)),
        SceneNodeSpec("Anchor_Player", translation=(-0.35, 0.0, 1.32)),
        SceneNodeSpec("dv_wire_saw-convcolonly", collider=build_convex_box_collider((3.16, 2.20, 2.08), y0=0.0)),
    ])
    stations.append(("dv_nephrite_pendulum_wire_saw_rig", root5, (3.40, 2.25, 2.92)))

    # --------------------------------------------------------------------------
    # 6. dv_golden_fleece_sluice_hammer_rig (Dzagh-Vardzi — 0 white quartz, 0 gunpowder!)
    # --------------------------------------------------------------------------
    base6 = MultiMatMeshBuilder("part", mats)
    base6.add_box("dv_basalt_ablaq", (3.24, 0.18, 2.26), center=(0.0, 0.09, 0.0))
    base6.add_box("dv_tuff_apricot", (2.10, 0.30, 1.92), center=(0.44, 0.33, 0.0))
    # Inclined Colchian Golden-Fleece placer-gold sluice trough (+x = +0.72)
    for sx in (0.40, 1.04):
        base6.add_box("dv_cypress_red", (0.08, 0.78, 0.10), center=(sx, 0.86, -0.68))
        base6.add_box("dv_cypress_red", (0.08, 0.38, 0.10), center=(sx, 0.66, 0.68))
    sluice_rot = rot_x(0.26)
    base6.add_box("dv_cypress_red", (0.68, 0.10, 1.56), center=(0.72, 0.98, 0.0), rot=sluice_rot)
    base6.add_box("dv_golden_fleece", (0.56, 0.055, 1.38), center=(0.72, 1.05, 0.0), rot=sluice_rot)
    # Basalt anvil & guide frame for tin-bronze scale trip-hammer (x = -0.28, z = +0.42)
    base6.add_cylinder("dv_basalt_ablaq", 0.26, 0.22, 0.48, n_seg=12, center=(-0.28, 0.72, 0.42))
    for sx in (-0.62, 0.06):
        base6.add_box("dv_cypress_red", (0.10, 1.88, 0.10), center=(sx, 1.42, 0.42))
    base6.add_box("dv_cypress_red", (0.82, 0.12, 0.14), center=(-0.28, 2.38, 0.42))

    pv_ww6 = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv_ww6, "dv_cypress_red", "dv_cypress_red", "dv_tin_bronze", 0.70, 0.075, 0.22, n_spokes=8, paddles=12, axis="z")

    pv_cam6 = MultiMatMeshBuilder("part", mats)
    pv_cam6.add_cylinder("dv_cypress_red", 0.08, 0.08, 0.56, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    for k in range(4):
        a = k * TAU / 4.0
        pv_cam6.add_box("dv_tin_bronze", (0.08, 0.16, 0.05), center=(-0.15 + k * 0.10, math.cos(a) * 0.11, math.sin(a) * 0.11), rot=rot_x(a))

    pv_tup6 = MultiMatMeshBuilder("part", mats)
    pv_tup6.add_box("dv_cypress_red", (0.11, 0.92, 0.11), center=(0.0, 0.16, 0.0))
    pv_tup6.add_box("dv_tin_bronze", (0.26, 0.22, 0.24), center=(0.0, -0.34, 0.0))

    root6 = SceneNodeSpec("dv_golden_fleece_sluice_hammer_rig", visual=base6, children=[
        SceneNodeSpec("Pivot_WaterWheel", visual=pv_ww6, translation=(-1.22, 1.14, -0.64)),
        SceneNodeSpec("Pivot_Camshaft", visual=pv_cam6, translation=(-0.28, 1.38, -0.16)),
        SceneNodeSpec("Pivot_Stamp_0", visual=pv_tup6, translation=(-0.28, 1.56, 0.42)),
        SceneNodeSpec("Anchor_Operator_0", translation=(-0.28, 0.0, 1.34)),
        SceneNodeSpec("Anchor_Player", translation=(0.72, 0.0, 1.38)),
        SceneNodeSpec("dv_fleece_sluice-convcolonly", collider=build_convex_box_collider((3.16, 2.15, 2.16), y0=0.0)),
    ])
    stations.append(("dv_golden_fleece_sluice_hammer_rig", root6, (3.36, 2.30, 2.50)))

    # --------------------------------------------------------------------------
    # 7. kl_ikki_sampo_valgevask_forge_rig (Kulanewa — 0 crowns!)
    # --------------------------------------------------------------------------
    base7 = MultiMatMeshBuilder("part", mats)
    base7.add_box("kl_limestone", (3.36, 0.18, 2.36), center=(0.0, 0.09, 0.0))
    # Central Sampo furnace shaft banded with white-copper valge-vask hoops & ampala-kiri plaque
    base7.add_cylinder("kl_limestone", 0.54, 0.40, 2.42, n_seg=8, smooth=False, center=(0.0, 1.39, -0.38))
    for hy, hr in ((0.64, 0.52), (1.32, 0.47), (2.02, 0.43), (2.56, 0.40)):
        base7.add_torus("kl_valgevask", hr, 0.028, n_maj=8, n_min=6, offset=(0.0, hy, -0.38))
    base7.add_box("an_ember_bed", (0.38, 0.26, 0.14), center=(0.0, 0.58, 0.12))
    base7.add_box("kl_ampala_dial", (0.44, 0.44, 0.04), center=(0.0, 1.36, 0.14))
    # Bellows chest (-x, +z) & valge-vask anvil block (+x, +z)
    base7.add_box("kl_bog_oak", (0.76, 0.64, 0.72), center=(-0.74, 0.50, 0.44))
    base7.add_cylinder("kl_bog_oak", 0.28, 0.26, 0.52, n_seg=12, center=(0.74, 0.44, 0.46))
    base7.add_box("kl_valgevask", (0.42, 0.20, 0.24), center=(0.74, 0.80, 0.46))
    for sz in (0.28, 0.64):
        base7.add_box("kl_bog_oak", (0.14, 1.36, 0.10), center=(1.18, 0.86, sz))

    # Dual Sampo waterwheels on shared Z shaft (`Pivot_WaterWheel`)
    pv_sampo_ww = MultiMatMeshBuilder("part", mats)
    for wz in (-0.22, 0.22):
        w_tmp = MultiMatMeshBuilder("part", mats)
        _build_spoked_wheel(w_tmp, "kl_valgevask", "kl_bog_oak", "kl_paktong", 0.68, 0.07, 0.14, n_spokes=8, paddles=12, axis="z")
        for m_k in w_tmp._pos:
            for arr in w_tmp._pos[m_k]:
                arr[:, 2] += wz
            pv_sampo_ww._pos.setdefault(m_k, []).extend(w_tmp._pos[m_k])
            pv_sampo_ww._nrm.setdefault(m_k, []).extend(w_tmp._nrm[m_k])
            pv_sampo_ww._uv.setdefault(m_k, []).extend(w_tmp._uv[m_k])
            pv_sampo_ww._idx.setdefault(m_k, []).extend(w_tmp._idx[m_k])

    pv_bellows7 = MultiMatMeshBuilder("part", mats)
    pv_bellows7.add_cylinder("kl_paktong", 0.055, 0.055, 0.10, n_seg=12, center=(0.0, 0.06, 0.0))
    pv_bellows7.add_tube_between("kl_bog_oak", (0.0, 0.07, 0.0), (0.0, 0.09, 0.64), 0.032, 0.026, n_seg=8)
    pv_bellows7.add_sphere("kl_amber_gold", 0.045, center=(0.0, 0.09, 0.66))

    # Uncrowned Bell tilt-hammer (`Pivot_BeamTilt` -> `lever_osc_z`)
    pv_tilt7 = MultiMatMeshBuilder("part", mats)
    pv_tilt7.add_box("kl_bog_oak", (0.76, 0.10, 0.10), center=(-0.22, 0.0, 0.0))
    # Crownless flat-topped valge-vask bell-shaped hammer head at x_local = -0.44
    pv_tilt7.add_lathe("kl_valgevask", [(0.14, -0.32), (0.11, -0.10), (0.09, 0.0), (0.0, 0.0)], n_seg=14, offset=(-0.44, -0.04, 0.0))

    root7 = SceneNodeSpec("kl_ikki_sampo_valgevask_forge_rig", visual=base7, children=[
        SceneNodeSpec("Pivot_WaterWheel", visual=pv_sampo_ww, translation=(-1.38, 1.12, -0.38)),
        SceneNodeSpec("Pivot_PullBar", visual=pv_bellows7, translation=(-0.74, 1.04, 0.44)),
        SceneNodeSpec("Pivot_BeamTilt", visual=pv_tilt7, translation=(1.18, 1.56, 0.46)),
        SceneNodeSpec("Socket_EmberGlow", translation=(0.0, 0.58, 0.24)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.74, 0.0, 1.30)),
        SceneNodeSpec("Anchor_Player", translation=(-0.74, 0.0, 1.36)),
        SceneNodeSpec("kl_sampo_forge-convcolonly", collider=build_convex_box_collider((3.24, 2.30, 2.24), y0=0.0)),
    ])
    stations.append(("kl_ikki_sampo_valgevask_forge_rig", root7, (3.55, 2.40, 2.75)))

    # --------------------------------------------------------------------------
    # 8. kl_karum_kiyomizu_wharf_crane_rig (Kulanewa)
    # --------------------------------------------------------------------------
    base8 = MultiMatMeshBuilder("part", mats)
    base8.add_box("kl_limestone", (2.60, 0.18, 2.80), center=(0.0, 0.09, -0.10))
    # Braced Kiyomizu bog-oak & paktong crane tower (`x in [-0.72,+0.72], z in [-0.98,+0.30], y = 0.18..2.54`)
    for sx in (-0.64, 0.64):
        for sz in (-0.90, 0.22):
            base8.add_box("kl_bog_oak", (0.14, 2.34, 0.14), center=(sx, 1.35, sz))
        base8.add_tube_between("kl_pine_tarred", (sx, 0.32, -0.90), (sx, 2.40, 0.22), 0.045, 0.045, n_seg=8)
    for y_tie in (1.28, 2.48):
        base8.add_box("kl_bog_oak", (1.44, 0.12, 1.28), center=(0.0, y_tie, -0.34))
    base8.add_cylinder("kl_paktong", 0.24, 0.22, 0.14, n_seg=16, center=(0.0, 2.60, -0.34))
    base8.add_box("kl_ampala_dial", (0.56, 0.56, 0.04), center=(0.0, 1.82, 0.29))

    # Rear cantilevered treadwheel (`Pivot_MainDrum` -> `spin_z` at z = -1.30, 24 cm behind rear post z = -0.90!)
    pv_tread8 = MultiMatMeshBuilder("part", mats)
    for wz in (-0.16, 0.16):
        w8 = MultiMatMeshBuilder("part", mats)
        _build_spoked_wheel(w8, "kl_bog_oak", "kl_pine_tarred", "kl_paktong", 0.86, 0.085, 0.08, n_spokes=8, axis="z")
        for m_k in w8._pos:
            for arr in w8._pos[m_k]:
                arr[:, 2] += wz
            pv_tread8._pos.setdefault(m_k, []).extend(w8._pos[m_k])
            pv_tread8._nrm.setdefault(m_k, []).extend(w8._nrm[m_k])
            pv_tread8._uv.setdefault(m_k, []).extend(w8._uv[m_k])
            pv_tread8._idx.setdefault(m_k, []).extend(w8._idx[m_k])
    for k in range(12):
        a = k * TAU / 12.0
        pv_tread8.add_cylinder("kl_pine_tarred", 0.022, 0.022, 0.34, n_seg=8, axis="z",
                               center=(math.cos(a) * 0.81, math.sin(a) * 0.81, 0.0))

    # 360-degree slewing cantilevered jib cap (`Pivot_DrawbarSweep` -> `spin_y` at y = 2.78, strictly above tower y = 2.67!)
    pv_jib8 = MultiMatMeshBuilder("part", mats)
    pv_jib8.add_cylinder("kl_bog_oak", 0.28, 0.24, 0.56, n_seg=14, center=(0.0, 0.30, 0.0))
    pv_jib8.add_tube_between("kl_bog_oak", (0.0, 0.24, 0.0), (0.0, 1.18, 1.46), 0.075, 0.058, n_seg=10)
    pv_jib8.add_tube_between("kl_paktong", (0.0, 0.56, -0.18), (0.0, 1.14, 1.38), 0.024, 0.024, n_seg=8)
    pv_jib8.add_box("kl_limestone", (0.44, 0.34, 0.44), center=(0.0, 0.32, -0.58))

    # Hoisted Baltic flax-and-amber bale (`Pivot_BucketRope` -> `hoist_y` at z = +1.12, 75 cm forward of tower!)
    pv_bale8 = MultiMatMeshBuilder("part", mats)
    pv_bale8.add_box("kl_flax_bale", (0.56, 0.46, 0.48), center=(0.0, 0.0, 0.0))
    for rx in (-0.18, 0.18):
        pv_bale8.add_box("an_hemp_cord", (0.036, 0.48, 0.50), center=(rx, 0.0, 0.0))
    pv_bale8.add_box("kl_ampala_dial", (0.24, 0.22, 0.03), center=(0.0, 0.02, 0.255))
    pv_bale8.add_cylinder("an_hemp_cord", 0.016, 0.016, 0.52, n_seg=8, center=(0.0, 0.48, 0.0))

    root8 = SceneNodeSpec("kl_karum_kiyomizu_wharf_crane_rig", visual=base8, children=[
        SceneNodeSpec("Pivot_MainDrum", visual=pv_tread8, translation=(0.0, 1.38, -1.32)),
        SceneNodeSpec("Pivot_DrawbarSweep", visual=pv_jib8, translation=(0.0, 2.78, -0.34)),
        SceneNodeSpec("Pivot_BucketRope", visual=pv_bale8, translation=(0.0, 1.28, 1.12)),
        SceneNodeSpec("Anchor_Operator_0", translation=(1.15, 0.0, -0.34)),
        SceneNodeSpec("Anchor_Player", translation=(0.95, 0.0, 1.12)),
        SceneNodeSpec("kl_wharf_crane-convcolonly", collider=build_convex_box_collider((2.40, 2.65, 2.60), y0=0.0, cz=-0.10)),
    ])
    stations.append(("kl_karum_kiyomizu_wharf_crane_rig", root8, (2.65, 3.10, 4.02)))

    # --------------------------------------------------------------------------
    # 9. kl_suudme_kellakoda_clearing_bell_rig (Kulanewa — 0 crowns!)
    # --------------------------------------------------------------------------
    base9 = MultiMatMeshBuilder("part", mats)
    # Octagonal Babylonian cobalt-lapis-glazed brick & Reval-limestone plinth
    base9.add_cylinder("kl_limestone", 1.16, 1.08, 0.26, n_seg=8, smooth=False, center=(0.0, 0.13, 0.0))
    base9.add_cylinder("kl_lapis_glaze", 1.04, 0.96, 0.68, n_seg=8, smooth=False, center=(0.0, 0.60, 0.0))
    base9.add_cylinder("kl_turq_glaze", 1.02, 1.00, 0.14, n_seg=8, smooth=False, center=(0.0, 1.01, 0.0))
    # 8 slender paktong lantern columns around r = 0.88 m (leaving clear central chamber + front dial face!)
    for k in range(8):
        a = (k + 0.5) * TAU / 8.0
        cx, cz = math.cos(a) * 0.88, math.sin(a) * 0.88
        base9.add_cylinder("kl_paktong", 0.052, 0.046, 2.12, n_seg=10, center=(cx, 2.14, cz))
    # Stepped octagonal paktong & lapis-glazed Kellakoda spire roof (y = 3.20..4.08)
    base9.add_cylinder("kl_paktong", 1.06, 0.94, 0.14, n_seg=8, smooth=False, center=(0.0, 3.27, 0.0))
    base9.add_lathe("kl_lapis_glaze", [(0.94, 0.0), (0.58, 0.34), (0.24, 0.62), (0.0, 0.72)],
                    n_seg=8, smooth_radial=False, offset=(0.0, 3.34, 0.0))
    base9.add_sphere("kl_amber_gold", 0.09, center=(0.0, 4.10, 0.0))

    pv_esc9 = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv_esc9, "kl_valgevask", "kl_paktong", "kl_amber_gold", 0.42, 0.05, 0.07, n_spokes=8, paddles=16, axis="z")

    pv_dial9 = MultiMatMeshBuilder("part", mats)
    pv_dial9.add_cylinder("kl_paktong", 0.34, 0.34, 0.04, n_seg=24, axis="z", center=(0.0, 0.0, 0.0))
    pv_dial9.add_box("kl_ampala_dial", (0.48, 0.48, 0.025), center=(0.0, 0.0, 0.025))
    pv_dial9.add_box("kl_amber_gold", (0.04, 0.28, 0.03), center=(0.0, 0.10, 0.048))

    # Flat-topped crownless valge-vask Uncrowned Clearing Bell (`Pivot_BellYoke` -> `bell_yoke_x`)
    pv_bell9 = MultiMatMeshBuilder("part", mats)
    pv_bell9.add_box("kl_bog_oak", (0.56, 0.10, 0.12), center=(0.0, 0.02, 0.0))
    pv_bell9.add_lathe("kl_valgevask", [
        (0.32, -0.52), (0.28, -0.44), (0.20, -0.22), (0.17, -0.02), (0.0, -0.02)
    ], n_seg=20, offset=(0.0, 0.0, 0.0))
    pv_bell9.add_sphere("kl_amber_gold", 0.055, center=(0.0, -0.50, 0.0))

    pv_strike9 = MultiMatMeshBuilder("part", mats)
    pv_strike9.add_tube_between("kl_paktong", (0.0, 0.18, 0.0), (-0.08, -0.14, 0.0), 0.018, 0.018, n_seg=8)
    pv_strike9.add_cylinder("kl_valgevask", 0.042, 0.042, 0.10, n_seg=10, axis="x", center=(-0.10, -0.15, 0.0))

    root9 = SceneNodeSpec("kl_suudme_kellakoda_clearing_bell_rig", visual=base9, children=[
        SceneNodeSpec("Pivot_EscapementWheel", visual=pv_esc9, translation=(0.0, 1.72, 0.0)),
        SceneNodeSpec("Pivot_VernierDial", visual=pv_dial9, translation=(0.0, 1.72, 0.98)),
        SceneNodeSpec("Pivot_BellYoke", visual=pv_bell9, translation=(0.0, 2.94, 0.0)),
        SceneNodeSpec("Pivot_ChimeStriker", visual=pv_strike9, translation=(0.56, 2.60, 0.0)),
        SceneNodeSpec("Socket_WarmUplight", translation=(0.0, 1.32, 0.0)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.0, 0.0, 1.52)),
        SceneNodeSpec("Anchor_Player", translation=(0.82, 0.0, 1.48)),
        SceneNodeSpec("kl_kellakoda_bell-convcolonly", collider=build_convex_box_collider((2.24, 3.20, 2.24), y0=0.0)),
    ])
    stations.append(("kl_suudme_kellakoda_clearing_bell_rig", root9, (2.40, 2.40, 4.18)))

    return stations


# ==============================================================================
# 4. AUTOMATED 16-PHASE KINEMATIC SELF-CLIPPING AUDITOR (MATCHES hero_station_rig.gd)
# ==============================================================================

def _classify_mode_py(nm: str) -> str:
    low = nm.lower()
    if low.startswith("pivot_stamp_"):
        return "cam_stamp"
    if "pullbar" in low or "capstanbar" in low:
        return "press_bar_y"
    if "wheelshaft" in low or "drawbarsweep" in low or "crowngear" in low:
        return "spin_y"
    if "vernier" in low or "escapementwheel" in low or "waterwheel" in low or "maindrum" in low or "sheavepulley" in low or "windlasscrank" in low:
        return "spin_z"
    if "spindle" in low:
        return "screw_press_y"
    if "camshaft" in low or "flywheel" in low:
        return "spin_x"
    if "chimestriker" in low:
        return "striker_z"
    if "bellyoke" in low:
        return "bell_yoke_x"
    if "beamtilt" in low or "balancebeam" in low:
        return "lever_osc_z"
    if "bosunchair" in low or "bucketrope" in low:
        return "hoist_y"
    if "counterweightslide" in low:
        return "slide_x"
    return "lever_osc_x"


def _gather_builder_pts(mb: MultiMatMeshBuilder) -> np.ndarray:
    return np.vstack([np.vstack(v) for v in mb._pos.values()])


def audit_station_16_phases(sid: str, root: SceneNodeSpec) -> float:
    """Simulates all 16 clock phases in `KratorHeroStationRig.step_station` and asserts >= 3.0 cm clearance!"""
    assert root.visual is not None
    static_pts = _gather_builder_pts(root.visual)
    assert float(static_pts[:, 1].min()) >= -1e-4, f"{sid}: static min_y={static_pts[:, 1].min():.5f} < 0"

    pivots = []
    for ch in root.children:
        if ch.name.startswith("Pivot_") and ch.visual is not None:
            idx = int(ch.name.split("_")[-1]) if ch.name.startswith("Pivot_Stamp_") else len(pivots)
            pivots.append((ch.name, _classify_mode_py(ch.name), idx, np.asarray(ch.translation, np.float32), _gather_builder_pts(ch.visual)))

    assert len(pivots) >= 2, f"{sid}: expected >= 2 animated Pivot_* nodes, got {len(pivots)}"
    # Subsample up to 450 points per mesh for exact pairwise distance check across 16 phases
    def _sub(pts: np.ndarray, cap: int = 450) -> np.ndarray:
        if len(pts) <= cap:
            return pts
        step = max(1, len(pts) // cap)
        return pts[::step]

    st_sub = _sub(static_pts, 600)
    worst_clr = 999.0

    for step_i in range(16):
        clock_sec = (step_i / 16.0) * TAU
        world_sets = []
        for nm, mode, idx, bpos, lpts in pivots:
            ph = clock_sec * 2.2 + float(idx) * 0.65
            rmat = np.eye(3, dtype=np.float32)
            pos = bpos.copy()
            if mode == "spin_y":
                rmat = rot_y(clock_sec * 1.35)
            elif mode == "spin_z":
                rmat = rot_z(clock_sec * 1.65)
            elif mode == "spin_x":
                rmat = rot_x(clock_sec * 1.85)
            elif mode == "cam_stamp":
                pos[1] += max(0.0, math.sin(clock_sec * 2.8 + idx * math.pi * 0.5)) * 0.16
            elif mode == "press_bar_y":
                rmat = rot_y(math.sin(clock_sec * 2.4) * 0.48)
            elif mode == "screw_press_y":
                cyc = math.sin(clock_sec * 2.4)
                rmat = rot_y(cyc * 1.6)
                pos[1] -= max(0.0, cyc) * 0.07
            elif mode == "striker_z":
                rmat = rot_z(-(max(0.0, math.sin(clock_sec * 1.35)) ** 8) * 0.18)
            elif mode == "bell_yoke_x":
                rmat = rot_x(math.sin(clock_sec * 2.6) * 0.14)
            elif mode == "hoist_y":
                pos[1] += math.sin(clock_sec * 1.4 + idx * 0.5) * 0.14
            elif mode == "slide_x":
                pos[0] += math.sin(ph * 1.1) * 0.10
            elif mode == "lever_osc_z":
                rmat = rot_z(math.sin(ph) * 0.14)
            else:
                rmat = rot_x(math.sin(ph) * 0.20)

            wpts = (lpts @ rmat.T) + pos
            assert float(wpts[:, 1].min()) >= 0.02, f"{sid}/{nm}: dips near/below ground ({wpts[:, 1].min():.3f} m)"
            wsub = _sub(wpts, 350)
            dists_st = np.linalg.norm(wsub[:, None, :] - st_sub[None, :, :], axis=-1)
            clr_st = float(dists_st.min())
            if clr_st < 0.030:
                raise AssertionError(f"{sid}: {nm} clips static frame at phase {step_i} (min_dist={clr_st:.4f} m < 0.030 m)")
            worst_clr = min(worst_clr, clr_st)
            world_sets.append((nm, wsub))

        for i in range(len(world_sets)):
            for j in range(i + 1, len(world_sets)):
                d_ij = float(np.linalg.norm(world_sets[i][1][:, None, :] - world_sets[j][1][None, :, :], axis=-1).min())
                if d_ij < 0.030:
                    raise AssertionError(f"{sid}: {world_sets[i][0]} clips {world_sets[j][0]} at phase {step_i} ({d_ij:.4f} m)")
                worst_clr = min(worst_clr, d_ij)

    return worst_clr


def main() -> None:
    print("=== Building 9 Family B 1K-PBR Hero Stations (Ash Nomads / Andaru, Dzagh-Vardzi, Kulanewa) ===")
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    mats = build_station_materials()
    stations = build_all_9_stations(mats)
    assert len(stations) == 9

    for idx, (sid, root_spec, _env) in enumerate(stations, 1):
        min_clr = audit_station_16_phases(sid, root_spec)
        out_p = OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, sid, [root_spec], mats, "build_andaru_dzagh_kulanewa_stations.py"
        )
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert float(bmin[1]) >= -1e-4, f"{sid}: min_y={bmin[1]} < 0"
        assert_glb_100pct_pbr(out_p)
        print(
            f"  [{idx}/9] {sid + '.glb':<44} | {tris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f} | "
            f"min_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:6.1f} KB"
        )
    print("[OK] All 9 Family B 1K-PBR Hero Stations exported & 16-phase clearance-verified cleanly!")


if __name__ == "__main__":
    main()
