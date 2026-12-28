#!/usr/bin/env python3
"""
godot/tools/build_fleetborn_stations.py
Deterministic 100%-1K-PBR Procedural Builder for 8 Family B (`Pivot_*`) Animated Hero Stations
for The Fleet-Born (`!Flīt-!Bōn`), Deep-Ward Anchorage (`!Dīp-!Wād`), and Shore-Kin:

  1. fb_trench_hydrophone_tsunami_gong_rig.glb  (3.8x3.4x4.6 m — 260 Hz hydrophone cable-drum + acoustic horn + twin-striker paktong Ghost-Tsunami warning gong)
  2. fb_moonpool_nephrite_dive_winch_rig.glb    (4.2x3.8x4.4 m — moon-pool A-frame paktong davit hoisting green-nephrite dive-sled & frost-coral basket)
  3. fb_paktong_bellows_smelt_hearth_rig.glb    (4.0x3.2x3.8 m — gimbaled 89d crucible furnace + twin rocker sharkskin bellows pouring silvery paktong ingots)
  4. fb_seven_bar_nephrite_lithophone_rig.glb   (3.4x1.8x2.9 m — 7-bar suspended sawn-nephrite & phonolite syzygy lithophone on whale-rib A-frames w/ striker arms & Double-Dark lunar dial)
  5. fb_trench_chain_capstan_mooring_rig.glb    (4.4x4.4x3.2 m — cyclopean sawn-nephrite & paktong quick-haul trench escape capstan)
  6. fb_monsoon_rain_still_cistern_rig.glb      (3.8x3.0x3.6 m — butterfly catechu rain-funnel + paktong solar/brine condenser & balance-beam rationing spigot)
  7. dw_sacrificial_nickel_ash_retort_rig.glb   (4.2x3.4x3.8 m — sacrificial coal-brick & paktong-hooded rotary tealcoppice nickel-ash calcining kiln)
  8. sk_golden_byssus_carding_wheel_rig.glb     (3.2x2.2x2.6 m — twin-spindle paktong-combed golden sea-byssus washing & twisting frame)

HARD CULTURAL & TECHNICAL INVARIANTS:
  - 0% FERROUS IRON / STEEL (100% brushed paktong Cu-Ni-Zn, wave-scale paktong, bronze, sawn green nephrite, whalebone, ray/shark hide, catechu, sève-bleue, sea-byssus, frost-coral).
  - 0% ENGLISH PROSE ON PLAQUES: Knotted catechu-cord, paktong 3-ring, sea-bone & notched nephrite token boards!
  - Decoupled sibling `Pivot_PlatenBlock` (`platen_drop_y`) & bounded `Pivot_CapstanBar` (`press_bar_y`), 16-phase dynamic self-clipping audit (`min_clr >= 3.0 cm`), `min_y == 0.0000`, and `assert_glb_100pct_pbr()`.

Outputs to: `godot/data/stations/fleet_born/*.glb`
"""

from __future__ import annotations

import math
import os
import sys
from pathlib import Path
from typing import Dict, List, Sequence, Tuple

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

OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "fleet_born"


# ==============================================================================
# 1. CANONICAL KNOTTED CATECHU / PAKTONG / BONE / NEPHRITE TOKEN BOARD PAINTERS
#    (Strictly 0% English — unwritten at sea!)
# ==============================================================================

def _make_knot_tally_plaque_painter(
    bg_rgb: Tuple[int, int, int],
    border_rgb: Tuple[int, int, int],
    cord_rgb: Tuple[int, int, int],
    ring_rgb: Tuple[int, int, int],
    accent_rgb: Tuple[int, int, int],
    byssus_rgb: Tuple[int, int, int],
    n_cords: int = 6,
    seed: int = 1,
    syzygy_moons: bool = False,
):
    """Renders a 1024x1024 1K PBR embossed knotted-cord, paktong 3-ring, and notched-stone
    token board (0 English letters!)."""
    def _paint(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        S = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        hm = Image.new("L", (S, S), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

        dc.rectangle([18, 18, S - 18, S - 18], fill=bg_rgb, outline=border_rgb, width=22)
        dc.rectangle([50, 50, S - 50, S - 50], outline=byssus_rgb, width=8)
        dh.rectangle([18, 18, S - 18, S - 18], outline=226, width=22)

        # Header: interlocked three-ring !Flīt-!Bōn / Arch covenant bar (or Double-Dark twin moons)
        bar_y = int(S * 0.20)
        dc.line([(84, bar_y), (S - 84, bar_y)], fill=byssus_rgb, width=14)
        dh.line([(84, bar_y), (S - 84, bar_y)], fill=214, width=14)

        rr = int(S * 0.068)
        for k in (-1, 0, 1):
            cx = S // 2 + int(k * rr * 1.32)
            col = accent_rgb if k == 0 else ring_rgb
            dc.ellipse([cx - rr, bar_y - rr, cx + rr, bar_y + rr], outline=col, width=14)
            dh.ellipse([cx - rr, bar_y - rr, cx + rr, bar_y + rr], outline=232, width=14)
            if syzygy_moons and k != 0:
                dc.ellipse([cx - rr // 2, bar_y - rr // 2, cx + rr // 2, bar_y + rr // 2], fill=(24, 28, 36))

        # Hanging knotted catechu & sea-byssus tally cords with paktong rings & bone/jade tokens
        x0, x1 = 104, S - 104
        slot = (x1 - x0) / max(1, n_cords)
        y_top = bar_y + rr + 16
        for i in range(n_cords):
            cx = int(x0 + (i + 0.5) * slot)
            y_end = S - 92 - ((i * 5 + seed) % 3) * 48
            c_col = byssus_rgb if (i % 3 == 1) else cord_rgb
            dc.line([(cx, y_top), (cx, y_end)], fill=c_col, width=12)
            dh.line([(cx, y_top), (cx, y_end)], fill=210, width=12)

            knots = 3 + ((i * 3 + seed) % 3)
            for j in range(1, knots + 1):
                ky = int(y_top + (y_end - y_top) * (j / (knots + 0.6)))
                kr = 20
                if (i + j + seed) % 3 == 0:
                    dc.ellipse([cx - kr, ky - kr, cx + kr, ky + kr], outline=ring_rgb, width=9)
                    dh.ellipse([cx - kr, ky - kr, cx + kr, ky + kr], outline=236, width=9)
                else:
                    t_col = accent_rgb if ((i + j) % 2 == 0) else (232, 224, 208)
                    dc.ellipse([cx - kr + 3, ky - kr + 3, cx + kr - 3, ky + kr - 3], fill=t_col, outline=border_rgb, width=4)
                    dh.ellipse([cx - kr + 3, ky - kr + 3, cx + kr - 3, ky + kr - 3], fill=228)

        alb[:] = np.asarray(im, np.float32) / 255.0
        h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.86
    return _paint


# ==============================================================================
# 2. 1024x1024 (1K) NON-FERROUS PELAGIC & SHORE-KIN PBR MATERIAL PALETTES
# ==============================================================================

def build_station_materials() -> Dict[str, PBRMatSpec]:
    return {
        # Silvery Paktong (Cu-Ni-Zn, 0% ferrous iron!) & Bronze
        "fb_paktong": PBRMatSpec("fb_paktong", "metal.paktong.brushed", tint=(0.83, 0.87, 0.89), keep=0.55, rough_bias=-0.10, metallic=0.92, tile_m=0.55, out_res=1024),
        "fb_paktong_dark": PBRMatSpec("fb_paktong_dark", "metal.paktong.brushed", tint=(0.54, 0.59, 0.62), keep=0.52, rough_bias=0.02, metallic=0.88, tile_m=0.55, out_res=1024),
        "fb_wave_scale": PBRMatSpec("fb_wave_scale", "patterns/fleet-born/paktong-wave-scale", tint=(0.80, 0.85, 0.87), keep=0.62, rough_bias=-0.06, metallic=0.88, tile_m=0.45, out_res=1024),
        "fb_bronze": PBRMatSpec("fb_bronze", "metal.bronze.cast", tint=(0.68, 0.52, 0.26), keep=0.55, rough_bias=-0.06, metallic=0.90, tile_m=0.55, out_res=1024),

        # Sawn Green Nephrite, Phonolite, Serpentinite, Laterite, Coal-Brick & Brucite
        "fb_nephrite": PBRMatSpec("fb_nephrite", "stone.nephrite", tint=(0.16, 0.48, 0.34), keep=0.56, rough_bias=-0.14, metallic=0.0, tile_m=0.55, out_res=1024),
        "fb_nephrite_pale": PBRMatSpec("fb_nephrite_pale", "stone.nephrite", tint=(0.30, 0.64, 0.48), keep=0.52, rough_bias=-0.12, metallic=0.0, tile_m=0.50, out_res=1024),
        "fb_phonolite": PBRMatSpec("fb_phonolite", "stone.basalt.polished", tint=(0.24, 0.28, 0.32), keep=0.56, rough_bias=-0.04, metallic=0.0, tile_m=0.75, out_res=1024),
        "fb_serpentinite": PBRMatSpec("fb_serpentinite", "rock.serpentinite", tint=(0.23, 0.35, 0.28), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.85, out_res=1024),
        "dw_laterite": PBRMatSpec("dw_laterite", "rock.laterite", tint=(0.62, 0.29, 0.18), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.75, out_res=1024),
        "dw_coal_brick": PBRMatSpec("dw_coal_brick", "rock.coal", tint=(0.18, 0.19, 0.21), keep=0.58, rough_bias=0.08, metallic=0.0, tile_m=0.65, out_res=1024),
        "dw_nickel_ash": PBRMatSpec("dw_nickel_ash", "stone.travertine", tint=(0.34, 0.62, 0.54), keep=0.46, rough_bias=0.14, metallic=0.0, tile_m=0.55, out_res=1024),
        "sk_brucite": PBRMatSpec("sk_brucite", "stone.travertine", tint=(0.89, 0.87, 0.81), keep=0.52, rough_bias=0.04, metallic=0.0, tile_m=0.75, out_res=1024),
        "fb_tuff": PBRMatSpec("fb_tuff", "ceramic.terracotta", tint=(0.52, 0.44, 0.38), keep=0.55, rough_bias=0.08, metallic=0.0, tile_m=0.65, out_res=1024),

        # Drift-Teak, Red Cypress, Agathis Kauri, Steamed Mangrove, Whalebone & Nacre
        "fb_drift_teak": PBRMatSpec("fb_drift_teak", "wood.reclaimed", tint=(0.46, 0.34, 0.24), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.80, out_res=1024),
        "fb_red_cypress": PBRMatSpec("fb_red_cypress", "wood.carved.reddish", tint=(0.55, 0.28, 0.20), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.75, out_res=1024),
        "sk_kauri": PBRMatSpec("sk_kauri", "wood.carved", tint=(0.66, 0.50, 0.32), keep=0.56, rough_bias=0.02, metallic=0.0, tile_m=0.75, out_res=1024),
        "sk_mangrove": PBRMatSpec("sk_mangrove", "wood.tarred", tint=(0.34, 0.24, 0.18), keep=0.56, rough_bias=0.04, metallic=0.0, tile_m=0.75, out_res=1024),
        "fb_whalebone": PBRMatSpec("fb_whalebone", "bone.ivory", tint=(0.91, 0.88, 0.82), keep=0.54, rough_bias=-0.04, metallic=0.0, tile_m=0.55, out_res=1024),
        "fb_nacre": PBRMatSpec("fb_nacre", "ceramic.mask.porcelain", tint=(0.95, 0.93, 0.90), keep=0.45, rough_bias=-0.16, metallic=0.15, tile_m=0.45, out_res=1024),

        # Fleet-Born & Shore-Kin Textiles, Sharkskin, Cordage & Emissives
        "fb_catechu": PBRMatSpec("fb_catechu", "patterns/fleet-born/catechu-three-ring-border", tint=(0.64, 0.22, 0.16), keep=0.68, rough_bias=0.04, metallic=0.0, tile_m=0.65, out_res=1024),
        "fb_seve_bleue": PBRMatSpec("fb_seve_bleue", "patterns/fleet-born/seve-bleue-batik", tint=(0.16, 0.36, 0.48), keep=0.68, rough_bias=0.04, metallic=0.0, tile_m=0.65, out_res=1024),
        "fb_signal_flag": PBRMatSpec("fb_signal_flag", "patterns/fleet-born/signal-flag-patchwork", tint=(0.84, 0.48, 0.20), keep=0.72, rough_bias=0.04, metallic=0.0, tile_m=0.70, out_res=1024),
        "fb_sea_byssus": PBRMatSpec("fb_sea_byssus", "cloth.silk.golden_cable", tint=(0.86, 0.68, 0.26), keep=0.62, rough_bias=-0.10, metallic=0.12, tile_m=0.42, out_res=1024),
        "fb_kelp_oilskin": PBRMatSpec("fb_kelp_oilskin", "cloth.kelp.oilskin", tint=(0.24, 0.31, 0.22), keep=0.58, rough_bias=-0.08, metallic=0.0, tile_m=0.55, out_res=1024),
        "fb_sharkskin": PBRMatSpec("fb_sharkskin", "leather.shagreen.rayskin", tint=(0.38, 0.40, 0.44), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.45, out_res=1024),
        "fb_coir_rope": PBRMatSpec("fb_coir_rope", "fibre.rope.twist", tint=(0.72, 0.59, 0.38), keep=0.62, rough_bias=0.06, metallic=0.0, tile_m=0.32, out_res=1024),
        "fb_frost_coral_glow": PBRMatSpec("fb_frost_coral_glow", "stone.coral", tint=(0.38, 0.94, 0.90), keep=0.32, rough_bias=-0.16, metallic=0.0, tile_m=0.42, out_res=1024, emissive_factor=[0.48, 1.55, 1.48]),
        "fb_water_glass": PBRMatSpec("fb_water_glass", "glass.moonglass", tint=(0.26, 0.68, 0.74), keep=0.35, rough_bias=-0.22, metallic=0.0, tile_m=0.60, out_res=1024),
        "fb_ember_glow": PBRMatSpec("fb_ember_glow", "ground.mushroom.glow", tint=(0.98, 0.45, 0.14), keep=0.38, rough_bias=0.04, metallic=0.0, tile_m=0.45, out_res=1024, emissive_factor=[1.65, 0.56, 0.14]),

        # Dedicated 1K Knotted-Token Epigraphy Plaques (`wrap_repeat=False`, 0% English!)
        "plaque_fb_trench": PBRMatSpec(
            "plaque_fb_trench", "stone.basalt.polished", tint=(0.24, 0.27, 0.30), keep=0.26, rough_bias=0.02, metallic=0.10, wrap_repeat=False, out_res=1024,
            painter=_make_knot_tally_plaque_painter((38, 44, 50), (212, 220, 224), (168, 56, 40), (228, 236, 240), (48, 152, 108), (218, 172, 66), n_cords=7, seed=2),
        ),
        "plaque_fb_syzygy": PBRMatSpec(
            "plaque_fb_syzygy", "stone.nephrite", tint=(0.16, 0.42, 0.30), keep=0.26, rough_bias=-0.08, metallic=0.08, wrap_repeat=False, out_res=1024,
            painter=_make_knot_tally_plaque_painter((26, 58, 44), (224, 232, 236), (174, 58, 42), (232, 240, 244), (96, 228, 218), (226, 180, 74), n_cords=7, seed=5, syzygy_moons=True),
        ),
        "plaque_sk_byssus": PBRMatSpec(
            "plaque_sk_byssus", "wood.tarred", tint=(0.28, 0.20, 0.16), keep=0.28, rough_bias=0.04, metallic=0.06, wrap_repeat=False, out_res=1024,
            painter=_make_knot_tally_plaque_painter((48, 36, 28), (214, 222, 226), (156, 54, 38), (228, 236, 240), (76, 148, 126), (228, 182, 74), n_cords=5, seed=3),
        ),
    }


def _build_spoked_wheel(
    mb: MultiMatMeshBuilder, rim_mat: str, spoke_mat: str, hub_mat: str,
    radius: float, rim_thick: float, axial_w: float, n_spokes: int = 8,
    axis: str = "z",
) -> None:
    mb.add_annulus(rim_mat, radius - rim_thick, radius, -0.5 * axial_w, +0.5 * axial_w, n_seg=24, axis=axis)
    mb.add_cylinder(hub_mat, min(0.11, radius * 0.24), min(0.11, radius * 0.24), axial_w * 1.35, n_seg=14, axis=axis)
    for k in range(n_spokes):
        a = k * TAU / n_spokes
        ca, sa = math.cos(a), math.sin(a)
        if axis == "z":
            p0 = (ca * 0.055, sa * 0.055, 0.0)
            p1 = (ca * (radius - rim_thick * 0.5), sa * (radius - rim_thick * 0.5), 0.0)
        else:
            p0 = (ca * 0.055, 0.0, sa * 0.055)
            p1 = (ca * (radius - rim_thick * 0.5), 0.0, sa * (radius - rim_thick * 0.5))
        mb.add_tube_between(spoke_mat, p0, p1, 0.020, 0.016, n_seg=8)


# ==============================================================================
# 3. EIGHT ARTICULATED FAMILY B HERO STATIONS
# ==============================================================================

def build_all_8_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec]]:
    stations: List[Tuple[str, SceneNodeSpec]] = []

    # --------------------------------------------------------------------------
    # 1. fb_trench_hydrophone_tsunami_gong_rig (3.8 x 3.4 x 4.6 m)
    #    260 Hz ceramic/nephrite hydrophone cable-drum + acoustic horn + twin-striker paktong Ghost-Tsunami gong
    # --------------------------------------------------------------------------
    b1 = MultiMatMeshBuilder("part", mats)
    b1.add_box("fb_serpentinite", (3.80, 0.22, 3.40), center=(0.0, 0.11, 0.0))
    b1.add_box("fb_drift_teak", (3.44, 0.10, 2.96), center=(0.0, 0.27, -0.04))
    # Rear 260 Hz hydrophone sounding well & flaring paktong/nephrite acoustic listening horn (z = -0.78)
    b1.add_cylinder("fb_nephrite", 0.42, 0.36, 0.84, n_seg=16, center=(-0.92, 0.74, -0.78))
    b1.add_polyline_tube("fb_paktong", [
        (-0.92, 1.16, -0.78), (-0.92, 1.92, -0.74), (-0.86, 2.34, -0.34), (-0.82, 2.46, 0.14)
    ], radius=0.085, n_seg=12)
    b1.add_lathe("fb_paktong", [
        (0.08, 0.0), (0.14, 0.14), (0.28, 0.32), (0.42, 0.46), (0.39, 0.46), (0.10, 0.04)
    ], n_seg=18, offset=(-0.82, 2.46, 0.16), rot=rot_x(math.pi * 0.42))
    # Towering curved whale-rib & paktong belfry A-frame (legs at x = -0.36 and +1.38, z = ±0.88, apex y = 4.60 m)
    for sx in (-0.36, 1.38):
        for sz in (-0.88, 0.76):
            b1.add_box("fb_nephrite", (0.28, 0.30, 0.32), center=(sx, 0.47, sz))
            b1.add_polyline_tube("fb_whalebone", [
                (sx, 0.62, sz), (sx, 2.40, sz * 0.62), (sx, 4.34, -0.06)
            ], radius=0.072, n_seg=10)
        b1.add_box("fb_paktong", (0.22, 0.24, 0.34), center=(sx, 4.42, -0.06))
    b1.add_box("fb_paktong", (2.16, 0.16, 0.24), center=(0.51, 4.52, -0.06))
    # Signal-flag-patchwork storm banner on west mast & knotted tally plaque
    b1.add_box("fb_signal_flag", (0.58, 1.18, 0.036), center=(-1.38, 3.12, -0.62))
    b1.add_cylinder("fb_paktong_dark", 0.042, 0.036, 3.80, n_seg=10, center=(-1.72, 2.22, -0.62))
    b1.add_box("plaque_fb_trench", (0.74, 0.46, 0.045), center=(0.51, 0.72, 0.92))
    # Massive hammered silvery paktong Ghost-Tsunami warning gong suspended at (0.51, 2.68, -0.06)
    for gx in (0.18, 0.84):
        b1.add_tube_between("fb_coir_rope", (gx, 4.44, -0.06), (gx, 3.18, -0.06), 0.018, 0.018, n_seg=8)
    b1.add_cylinder("fb_wave_scale", 0.62, 0.62, 0.075, n_seg=24, axis="z", center=(0.51, 2.68, -0.06))
    b1.add_sphere("fb_paktong", 0.16, center=(0.51, 2.68, -0.01), scale_xyz=(1.0, 1.0, 0.48))
    # Front-left cable-drum cheek piers at x = -1.36..-0.68, z = +0.52 + forward Z-bearing boss at (-1.02, 1.14, 0.72)
    for sx in (-1.38, -0.66):
        b1.add_box("fb_red_cypress", (0.12, 0.92, 0.34), center=(sx, 0.78, 0.52))
    b1.add_box("fb_paktong", (0.84, 0.12, 0.12), center=(-1.02, 1.14, 0.64))
    b1.add_cylinder("fb_paktong_dark", 0.052, 0.052, 0.14, n_seg=12, axis="z", center=(-1.02, 1.14, 0.74))
    # Forward striker hanger rail across A-frame at y = 3.28, z = +0.28 engaging twin gong strikers!
    for sx_h in (-0.36, 1.38):
        b1.add_tube_between("fb_paktong", (sx_h, 3.28, 0.10), (sx_h, 3.28, 0.28), 0.032, 0.030, n_seg=8)
    b1.add_cylinder("fb_paktong", 0.034, 0.034, 1.84, n_seg=10, axis="x", center=(0.51, 3.28, 0.28))

    # Spoked paktong & coir 260 Hz hydrophone cable-drum (`Pivot_CableDrum` -> `spin_z` at (-1.02, 1.14, 0.86))
    pv1_drum = MultiMatMeshBuilder("part", mats)
    pv1_drum.add_cylinder("fb_paktong_dark", 0.038, 0.038, 0.16, n_seg=12, axis="z", center=(0.0, 0.0, -0.06))
    _build_spoked_wheel(pv1_drum, "fb_paktong", "fb_red_cypress", "fb_nephrite", 0.38, 0.048, 0.12, n_spokes=8, axis="z")
    pv1_drum.add_cylinder("fb_coir_rope", 0.22, 0.22, 0.10, n_seg=16, axis="z", center=(0.0, 0.0, 0.0))

    # Twin articulated striker arms clear in front of the gong (`Pivot_GongStriker_0/1` -> `striker_x`)
    pv1_st_l = MultiMatMeshBuilder("part", mats)
    pv1_st_l.add_cylinder("fb_paktong", 0.042, 0.042, 0.08, n_seg=10, axis="x", center=(0.0, 0.01, 0.0))
    pv1_st_l.add_tube_between("fb_whalebone", (0.0, -0.02, 0.0), (0.26, -0.44, -0.04), 0.026, 0.022, n_seg=8)
    pv1_st_l.add_sphere("fb_nephrite_pale", 0.072, center=(0.28, -0.48, -0.06))

    pv1_st_r = MultiMatMeshBuilder("part", mats)
    pv1_st_r.add_cylinder("fb_paktong", 0.042, 0.042, 0.08, n_seg=10, axis="x", center=(0.0, 0.01, 0.0))
    pv1_st_r.add_tube_between("fb_whalebone", (0.0, -0.02, 0.0), (-0.26, -0.44, -0.04), 0.026, 0.022, n_seg=8)
    pv1_st_r.add_sphere("fb_nephrite_pale", 0.072, center=(-0.28, -0.48, -0.06))

    stations.append(("fb_trench_hydrophone_tsunami_gong_rig", SceneNodeSpec("fb_trench_hydrophone_tsunami_gong_rig", visual=b1, children=[
        SceneNodeSpec("Pivot_CableDrum", visual=pv1_drum, translation=(-1.02, 1.14, 0.88)),
        SceneNodeSpec("Pivot_GongStriker_0", visual=pv1_st_l, translation=(0.04, 3.26, 0.28)),
        SceneNodeSpec("Pivot_GongStriker_1", visual=pv1_st_r, translation=(0.98, 3.26, 0.28)),
        SceneNodeSpec("Socket_CyanGlow", translation=(-0.92, 1.32, -0.78)),
        SceneNodeSpec("Anchor_Operator_0", translation=(-0.82, 0.0, 1.48)),
        SceneNodeSpec("Anchor_Player", translation=(0.51, 0.0, 1.54)),
        SceneNodeSpec("fb_hydrophone_gong-convcolonly", collider=build_convex_box_collider((3.72, 4.48, 3.32), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 2. fb_moonpool_nephrite_dive_winch_rig (4.2 x 3.8 x 4.4 m)
    #    Moon-pool A-frame paktong davit hoisting green-nephrite dive-sled & frost-coral basket
    #    (Decoupled sibling `Pivot_PlatenBlock` -> `platen_drop_y` & bounded `Pivot_CapstanBar` -> `press_bar_y`!)
    # --------------------------------------------------------------------------
    b2 = MultiMatMeshBuilder("part", mats)
    # Moon-pool perimeter deck coaming (4.20 x 3.80 m) framing luminous cyan water well
    for sx in (-1.78, 1.78):
        b2.add_box("fb_drift_teak", (0.64, 0.28, 3.80), center=(sx, 0.14, 0.0))
    for sz in (-1.58, 1.58):
        b2.add_box("fb_drift_teak", (2.92, 0.28, 0.64), center=(0.0, 0.14, sz))
    b2.add_box("fb_water_glass", (2.84, 0.08, 2.48), center=(0.0, 0.08, 0.0))
    for sx in (-1.48, 1.48):
        for sz in (-1.28, 1.28):
            b2.add_box("fb_wave_scale", (0.22, 0.34, 0.22), center=(sx, 0.17, sz))
    # Towering paktong & red-cypress moon-pool A-frame davit (legs at x = ±1.62, z = ±1.32 -> apex y = 4.40 m)
    for sx in (-1.62, 1.62):
        for sz in (-1.32, 1.20):
            b2.add_polyline_tube("fb_paktong", [
                (sx, 0.28, sz), (sx * 0.78, 2.38, sz * 0.56), (sx * 0.42, 4.22, -0.06)
            ], radius=0.078, n_seg=10)
    b2.add_box("fb_paktong", (1.76, 0.20, 0.28), center=(0.0, 4.30, -0.06))
    # Overhead sheave clevis strap from crossbeam (-0.18, 4.22, -0.06) forward to (-0.18, 3.68, 0.18)
    b2.add_tube_between("fb_paktong_dark", (-0.18, 4.22, 0.02), (-0.18, 3.68, 0.18), 0.042, 0.038, n_seg=8)
    # Starboard ratchet capstan pedestal at (1.62, y = 0.28..1.12, z = 1.46) + knotted depth-board & coir tub
    b2.add_cylinder("fb_paktong_dark", 0.24, 0.20, 0.84, n_seg=14, center=(1.62, 0.70, 1.46))
    b2.add_box("plaque_fb_trench", (0.68, 0.42, 0.045), center=(-1.62, 0.68, 1.58))
    b2.add_torus("fb_coir_rope", 0.26, 0.055, n_maj=16, n_min=8, offset=(-1.62, 0.34, 0.62))

    # Decoupled vertical hoist sled (`Pivot_PlatenBlock` -> `platen_drop_y` at (-0.18, 1.56, -0.06))
    pv2_sled = MultiMatMeshBuilder("part", mats)
    pv2_sled.add_tube_between("fb_coir_rope", (0.0, 0.08, 0.0), (0.0, 2.74, 0.0), 0.020, 0.020, n_seg=8)
    # Hydrodynamic sawn green-nephrite dive-sled hydroplanes + paktong frost-coral specimen cage
    pv2_sled.add_box("fb_nephrite", (0.96, 0.09, 0.62), center=(0.0, -0.38, 0.0))
    for rx in (-0.44, 0.44):
        pv2_sled.add_box("fb_paktong", (0.08, 0.14, 0.78), center=(rx, -0.36, 0.0))
    pv2_sled.add_annulus("fb_paktong", 0.26, 0.32, -0.32, -0.02, n_seg=14, axis="y")
    for k in range(5):
        ca = k * TAU / 5.0
        pv2_sled.add_sphere("fb_frost_coral_glow", 0.085, center=(math.cos(ca) * 0.13, -0.20, math.sin(ca) * 0.13))

    # Bounded front-arc ratchet lever (`Pivot_CapstanBar` -> `press_bar_y` at (1.62, 1.18, 1.46), sweeps ±0.48 rad clear!)
    pv2_bar = MultiMatMeshBuilder("part", mats)
    pv2_bar.add_cylinder("fb_paktong", 0.11, 0.11, 0.14, n_seg=12, center=(0.0, 0.0, 0.0))
    pv2_bar.add_tube_between("fb_drift_teak", (0.0, 0.0, 0.08), (0.0, 0.0, 0.68), 0.032, 0.028, n_seg=8)
    pv2_bar.add_sphere("fb_nephrite_pale", 0.048, center=(0.0, 0.0, 0.70))

    # Overhead davit crown sheave (`Pivot_SheavePulley` -> `spin_z` at (-0.18, 3.68, 0.28))
    pv2_sheave = MultiMatMeshBuilder("part", mats)
    pv2_sheave.add_cylinder("fb_paktong_dark", 0.034, 0.034, 0.14, n_seg=10, axis="z", center=(0.0, 0.0, -0.06))
    _build_spoked_wheel(pv2_sheave, "fb_paktong", "fb_paktong_dark", "fb_nephrite", 0.34, 0.046, 0.08, n_spokes=6, axis="z")

    stations.append(("fb_moonpool_nephrite_dive_winch_rig", SceneNodeSpec("fb_moonpool_nephrite_dive_winch_rig", visual=b2, children=[
        SceneNodeSpec("Pivot_PlatenBlock", visual=pv2_sled, translation=(-0.18, 1.56, -0.06)),
        SceneNodeSpec("Pivot_CapstanBar", visual=pv2_bar, translation=(1.62, 1.18, 1.46)),
        SceneNodeSpec("Pivot_SheavePulley", visual=pv2_sheave, translation=(-0.18, 3.68, 0.28)),
        SceneNodeSpec("Socket_CyanGlow", translation=(-0.18, 1.12, -0.06)),
        SceneNodeSpec("Anchor_Operator_0", translation=(1.62, 0.0, 2.18)),
        SceneNodeSpec("Anchor_Player", translation=(0.0, 0.0, 2.08)),
        SceneNodeSpec("fb_moonpool_winch-convcolonly", collider=build_convex_box_collider((4.10, 4.30, 3.70), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 3. fb_paktong_bellows_smelt_hearth_rig (4.0 x 3.2 x 3.8 m)
    #    Gimbaled 89d tuff-and-fireclay crucible furnace + twin rocker sharkskin bellows pouring silvery paktong ingots
    # --------------------------------------------------------------------------
    b3 = MultiMatMeshBuilder("part", mats)
    b3.add_box("fb_serpentinite", (4.00, 0.22, 3.20), center=(0.0, 0.11, 0.0))
    b3.add_box("fb_tuff", (3.60, 0.12, 2.80), center=(0.0, 0.28, -0.04))
    # Rear domed paktong-hooded smelt cupola & flue stack rising to 3.80 m (center x = 0.0, z = -0.58)
    b3.add_cylinder("fb_tuff", 0.78, 0.70, 1.24, n_seg=18, center=(0.0, 0.96, -0.58))
    b3.add_lathe("fb_wave_scale", [
        (0.72, 0.0), (0.64, 0.56), (0.38, 1.18), (0.28, 2.22), (0.34, 2.22), (0.34, 2.14)
    ], n_seg=18, offset=(0.0, 1.58, -0.58))
    b3.add_sphere("fb_ember_glow", 0.30, center=(0.0, 0.74, 0.06), scale_xyz=(1.1, 0.7, 0.5))
    # Crucible trunnion stanchions at x = ±0.40, z = +0.62
    for sx_t in (-0.40, 0.40):
        b3.add_box("fb_paktong_dark", (0.08, 0.78, 0.12), center=(sx_t, 0.73, 0.62))
    # West (-x = -1.28) bellows standard, Z-axis rocker fulcrum & front valve stem; East (+x = +1.22) nephrite ingot mold bed
    b3.add_box("fb_red_cypress", (0.58, 0.88, 0.86), center=(-1.28, 0.78, -0.10))
    b3.add_cylinder("fb_sharkskin", 0.34, 0.30, 0.36, n_seg=14, center=(-1.28, 1.40, -0.10))
    b3.add_box("fb_paktong_dark", (0.12, 0.88, 0.10), center=(-1.28, 1.62, -0.28))
    b3.add_cylinder("fb_paktong", 0.042, 0.042, 0.18, n_seg=10, axis="z", center=(-1.28, 1.98, -0.20))
    b3.add_cylinder("fb_paktong", 0.036, 0.036, 0.24, n_seg=10, axis="z", center=(-1.28, 0.96, 0.44))
    b3.add_tube_between("fb_paktong", (-0.98, 0.92, -0.22), (-0.58, 0.80, -0.46), 0.048, 0.040, n_seg=10)
    b3.add_box("fb_nephrite", (0.94, 0.52, 1.12), center=(1.22, 0.60, 0.18))
    for i in range(-2, 3):
        b3.add_box("fb_paktong", (0.14, 0.08, 0.48), center=(1.22 + i * 0.16, 0.90, 0.18))
    b3.add_box("plaque_fb_trench", (0.64, 0.38, 0.045), center=(1.22, 0.58, 0.76))

    # Gimbaled pouring crucible in front of hearth (`Pivot_ElevationTrunnion` -> `lever_osc_x_tiny` at (0.0, 1.08, 0.62))
    pv3_cruc = MultiMatMeshBuilder("part", mats)
    pv3_cruc.add_cylinder("fb_paktong_dark", 0.032, 0.032, 0.84, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv3_cruc.add_torus("fb_paktong", 0.28, 0.024, n_maj=18, n_min=8, axis="y")
    pv3_cruc.add_lathe("fb_tuff", [
        (0.0, -0.22), (0.16, -0.22), (0.23, 0.04), (0.21, 0.22), (0.17, 0.22), (0.14, -0.14), (0.0, -0.14)
    ], n_seg=16)
    pv3_cruc.add_cylinder("fb_ember_glow", 0.15, 0.15, 0.04, n_seg=14, center=(0.0, 0.16, 0.0))

    # Twin-rocker sharkskin bellows walking beam (`Pivot_BalanceBeam` -> `lever_osc_z` at (-1.28, 1.98, -0.10))
    pv3_rocker = MultiMatMeshBuilder("part", mats)
    pv3_rocker.add_cylinder("fb_paktong", 0.036, 0.036, 0.16, n_seg=10, axis="z", center=(0.0, 0.0, -0.04))
    pv3_rocker.add_box("fb_red_cypress", (1.16, 0.10, 0.12), center=(0.0, 0.0, 0.02))
    for rx in (-0.48, 0.48):
        pv3_rocker.add_cylinder("fb_paktong", 0.09, 0.09, 0.18, n_seg=12, center=(rx, -0.14, 0.02))

    # Blast-air damper wheel (`Pivot_BleedValve` -> `spin_z` at (-1.28, 0.96, 0.58))
    pv3_valve = MultiMatMeshBuilder("part", mats)
    pv3_valve.add_cylinder("fb_paktong_dark", 0.030, 0.030, 0.10, n_seg=10, axis="z", center=(0.0, 0.0, -0.04))
    _build_spoked_wheel(pv3_valve, "fb_paktong", "fb_bronze", "fb_paktong_dark", 0.26, 0.036, 0.05, n_spokes=6, axis="z")

    stations.append(("fb_paktong_bellows_smelt_hearth_rig", SceneNodeSpec("fb_paktong_bellows_smelt_hearth_rig", visual=b3, children=[
        SceneNodeSpec("Pivot_ElevationTrunnion", visual=pv3_cruc, translation=(0.0, 1.08, 0.62)),
        SceneNodeSpec("Pivot_BalanceBeam", visual=pv3_rocker, translation=(-1.28, 1.98, -0.10)),
        SceneNodeSpec("Pivot_BleedValve", visual=pv3_valve, translation=(-1.28, 0.96, 0.58)),
        SceneNodeSpec("Socket_EmberGlow", translation=(0.0, 0.84, 0.22)),
        SceneNodeSpec("Anchor_Operator_0", translation=(-0.82, 0.0, 1.42)),
        SceneNodeSpec("Anchor_Player", translation=(0.54, 0.0, 1.46)),
        SceneNodeSpec("fb_paktong_smelt_hearth-convcolonly", collider=build_convex_box_collider((3.90, 3.72, 3.10), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 4. fb_seven_bar_nephrite_lithophone_rig (3.4 x 1.8 x 2.9 m)
    #    7-bar suspended sawn-nephrite & phonolite syzygy lithophone on whale-rib A-frames w/ striker arms & Double-Dark lunar dial
    # --------------------------------------------------------------------------
    b4 = MultiMatMeshBuilder("part", mats)
    b4.add_box("fb_phonolite", (3.40, 0.20, 1.80), center=(0.0, 0.10, 0.0))
    b4.add_box("fb_drift_teak", (3.08, 0.08, 1.44), center=(0.0, 0.24, 0.0))
    # Sweeping sperm-whale jawbone A-frames at x = ±1.44, z = ±0.64 -> apex y = 2.90 m
    for sx in (-1.44, 1.44):
        for sz in (-0.64, 0.64):
            b4.add_box("fb_paktong_dark", (0.22, 0.18, 0.22), center=(sx, 0.37, sz))
            b4.add_polyline_tube("fb_whalebone", [
                (sx, 0.46, sz), (sx * 0.96, 1.66, sz * 0.54), (sx * 0.90, 2.74, 0.0)
            ], radius=0.064, n_seg=10)
        b4.add_box("fb_paktong", (0.20, 0.20, 0.26), center=(sx * 0.90, 2.78, 0.0))
    # Crossbeam (y = 2.82 m) + golden sea-byssus & sève-bleue valance + 7 graduated sawn-nephrite & phonolite chime bars!
    b4.add_box("fb_paktong", (2.88, 0.14, 0.20), center=(0.0, 2.83, 0.0))
    b4.add_box("fb_sea_byssus", (2.44, 0.12, 0.05), center=(0.0, 2.68, 0.0))
    # Forward paktong striker hanger bar at y = 2.04, z = +0.34 & syzygy dial spindle bracket at (0.0, 2.46, 0.36)
    for sx_s in (-1.34, 1.34):
        b4.add_tube_between("fb_paktong_dark", (sx_s, 2.04, 0.22), (sx_s * 0.96, 2.04, 0.34), 0.028, 0.026, n_seg=8)
    b4.add_cylinder("fb_paktong", 0.028, 0.028, 2.60, n_seg=10, axis="x", center=(0.0, 2.04, 0.34))
    b4.add_tube_between("fb_paktong_dark", (0.0, 2.78, 0.08), (0.0, 2.46, 0.24), 0.032, 0.028, n_seg=8)
    b4.add_cylinder("fb_paktong", 0.032, 0.032, 0.16, n_seg=10, axis="z", center=(0.0, 2.46, 0.32))
    for i in range(7):
        bx = -1.02 + i * 0.34
        bh = 1.44 - i * 0.095
        y_top = 2.48
        b4.add_tube_between("fb_coir_rope", (bx, y_top, 0.0), (bx, 2.76, 0.0), 0.012, 0.012, n_seg=6)
        bar_mat = "fb_nephrite" if (i % 2 == 0) else ("fb_nephrite_pale" if i == 3 else "fb_phonolite")
        b4.add_box(bar_mat, (0.19, bh, 0.065), center=(bx, y_top - bh * 0.5, 0.0))
    b4.add_box("plaque_fb_syzygy", (0.68, 0.36, 0.045), center=(0.0, 0.52, 0.66))

    # Twin articulated striker arms clear in front of the 7 chime bars (`Pivot_GongStriker_0/1` -> `striker_x`)
    pv4_st_l = MultiMatMeshBuilder("part", mats)
    pv4_st_l.add_cylinder("fb_paktong", 0.036, 0.036, 0.07, n_seg=10, axis="x", center=(0.0, 0.01, 0.0))
    pv4_st_l.add_tube_between("fb_whalebone", (0.0, -0.02, 0.0), (0.28, -0.42, -0.04), 0.022, 0.018, n_seg=8)
    pv4_st_l.add_sphere("fb_nephrite_pale", 0.058, center=(0.30, -0.45, -0.06))

    pv4_st_r = MultiMatMeshBuilder("part", mats)
    pv4_st_r.add_cylinder("fb_paktong", 0.036, 0.036, 0.07, n_seg=10, axis="x", center=(0.0, 0.01, 0.0))
    pv4_st_r.add_tube_between("fb_whalebone", (0.0, -0.02, 0.0), (-0.28, -0.42, -0.04), 0.022, 0.018, n_seg=8)
    pv4_st_r.add_sphere("fb_nephrite_pale", 0.058, center=(-0.30, -0.45, -0.06))

    # Double-Dark / Double-Full lunar syzygy phase dial (`Pivot_Vernier` -> `spin_z` at (0.0, 2.46, 0.44))
    pv4_dial = MultiMatMeshBuilder("part", mats)
    pv4_dial.add_cylinder("fb_paktong_dark", 0.028, 0.028, 0.10, n_seg=10, axis="z", center=(0.0, 0.0, -0.04))
    pv4_dial.add_torus("fb_paktong", 0.28, 0.024, n_maj=22, n_min=8, axis="z")
    pv4_dial.add_sphere("fb_nephrite", 0.068, center=(0.0, 0.0, 0.0))  # Gas Giant
    for k, (ma, mr, mm) in enumerate([(0.0, 0.16, "fb_phonolite"), (math.pi, 0.22, "fb_nacre")]):
        pv4_dial.add_tube_between("fb_paktong", (0.0, 0.0, 0.0), (math.cos(ma) * mr, math.sin(ma) * mr, 0.0), 0.012, 0.012, n_seg=6)
        pv4_dial.add_sphere(mm, 0.036, center=(math.cos(ma) * mr, math.sin(ma) * mr, 0.02))

    stations.append(("fb_seven_bar_nephrite_lithophone_rig", SceneNodeSpec("fb_seven_bar_nephrite_lithophone_rig", visual=b4, children=[
        SceneNodeSpec("Pivot_GongStriker_0", visual=pv4_st_l, translation=(-0.64, 2.02, 0.34)),
        SceneNodeSpec("Pivot_GongStriker_1", visual=pv4_st_r, translation=(0.64, 2.02, 0.34)),
        SceneNodeSpec("Pivot_Vernier", visual=pv4_dial, translation=(0.0, 2.46, 0.44)),
        SceneNodeSpec("Socket_CyanGlow", translation=(0.0, 1.64, -0.22)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.0, 0.0, 1.22)),
        SceneNodeSpec("Anchor_Player", translation=(-0.78, 0.0, 1.24)),
        SceneNodeSpec("fb_nephrite_lithophone-convcolonly", collider=build_convex_box_collider((3.32, 2.86, 1.72), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 5. fb_trench_chain_capstan_mooring_rig (4.4 x 4.4 x 3.2 m)
    #    Cyclopean sawn-nephrite & paktong quick-haul trench escape capstan
    # --------------------------------------------------------------------------
    b5 = MultiMatMeshBuilder("part", mats)
    b5.add_box("fb_serpentinite", (4.40, 0.24, 4.40), center=(0.0, 0.12, 0.0))
    b5.add_cylinder("fb_nephrite", 1.88, 1.76, 0.22, n_seg=8, smooth=False, center=(0.0, 0.35, 0.0))
    # Central capstan pintle spindle on Base (r=0.058 <= 0.095, y=0.46..0.72) + aft counterweight gallows crossbeam!
    b5.add_cylinder("fb_paktong_dark", 0.058, 0.058, 0.28, n_seg=12, center=(0.0, 0.58, -0.10))
    # Four cyclopean nephrite & paktong gallows piers at x = ±1.48, z = ±1.36 -> bridge beam top y = 3.20 m
    for sx in (-1.48, 1.48):
        for sz in (-1.36, 1.36):
            b5.add_box("fb_nephrite", (0.38, 0.64, 0.38), center=(sx, 0.78, sz))
            b5.add_box("fb_red_cypress", (0.24, 1.86, 0.24), center=(sx, 2.03, sz))
        b5.add_box("fb_paktong", (0.30, 0.24, 3.04), center=(sx, 3.08, 0.0))
    b5.add_box("fb_wave_scale", (3.32, 0.22, 0.36), center=(0.0, 3.09, 0.0))
    b5.add_box("fb_paktong", (3.24, 0.18, 0.26), center=(0.0, 3.06, -1.52))
    # Forward sawn-nephrite trench-chain hawse fairlead & interlocked paktong-nephrite mooring links
    b5.add_box("fb_nephrite", (0.92, 0.56, 0.48), center=(0.0, 0.74, 1.66))
    for k in range(3):
        b5.add_torus("fb_paktong" if k % 2 == 0 else "fb_nephrite_pale", 0.16, 0.038, n_maj=14, n_min=8,
                     axis="x" if k == 1 else "y", offset=(0.0, 0.74, 1.18 + k * 0.22))
    b5.add_box("plaque_fb_trench", (0.68, 0.38, 0.045), center=(-1.48, 0.84, 1.60))

    # Central vertical paktong capstan barrel & 6 drift-teak handspike bars (`Pivot_WheelShaft` -> `spin_y` at (0.0, 1.32, -0.10))
    pv5_capstan = MultiMatMeshBuilder("part", mats)
    pv5_capstan.add_cylinder("fb_paktong_dark", 0.055, 0.055, 0.20, n_seg=12, center=(0.0, -0.68, 0.0))
    pv5_capstan.add_lathe("fb_wave_scale", [
        (0.0, -0.68), (0.36, -0.68), (0.28, -0.22), (0.26, 0.24), (0.38, 0.58), (0.34, 0.68), (0.0, 0.68)
    ], n_seg=18)
    for k in range(6):
        a = k * TAU / 6.0
        pv5_capstan.add_tube_between("fb_drift_teak",
                                     (math.cos(a) * 0.34, 0.48, math.sin(a) * 0.34),
                                     (math.cos(a) * 1.06, 0.52, math.sin(a) * 1.06), 0.036, 0.028, n_seg=8)
        pv5_capstan.add_sphere("fb_paktong", 0.044, center=(math.cos(a) * 1.08, 0.52, math.sin(a) * 1.08))

    # Aft quick-slip nephrite counterweight & pawl block (`Pivot_CounterweightBlock` -> `hoist_y` at (0.0, 1.68, -1.52))
    pv5_wt = MultiMatMeshBuilder("part", mats)
    pv5_wt.add_tube_between("fb_paktong", (0.0, 0.24, 0.0), (0.0, 1.44, 0.0), 0.022, 0.022, n_seg=8)
    pv5_wt.add_box("fb_nephrite", (0.62, 0.42, 0.36), center=(0.0, 0.0, 0.0))
    pv5_wt.add_torus("fb_paktong", 0.14, 0.028, n_maj=14, n_min=6, axis="z", offset=(0.0, 0.28, 0.0))

    stations.append(("fb_trench_chain_capstan_mooring_rig", SceneNodeSpec("fb_trench_chain_capstan_mooring_rig", visual=b5, children=[
        SceneNodeSpec("Pivot_WheelShaft", visual=pv5_capstan, translation=(0.0, 1.32, -0.10)),
        SceneNodeSpec("Pivot_CounterweightBlock", visual=pv5_wt, translation=(0.0, 1.68, -1.52)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.86, 0.0, 1.88)),
        SceneNodeSpec("Anchor_Player", translation=(-0.86, 0.0, 1.88)),
        SceneNodeSpec("fb_trench_capstan-convcolonly", collider=build_convex_box_collider((4.30, 3.16, 4.30), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 6. fb_monsoon_rain_still_cistern_rig (3.8 x 3.0 x 3.6 m)
    #    Butterfly catechu rain-funnel + paktong solar/brine condenser & balance-beam rationing spigot
    # --------------------------------------------------------------------------
    b6 = MultiMatMeshBuilder("part", mats)
    b6.add_box("fb_serpentinite", (3.80, 0.20, 3.00), center=(0.0, 0.10, 0.0))
    # Coopered red-cypress & paktong-hooped 89o freshwater cistern drum on aft bay (z = -0.36)
    b6.add_cylinder("fb_red_cypress", 0.96, 0.90, 1.56, n_seg=20, center=(-0.44, 0.98, -0.36))
    for hy in (0.48, 1.02, 1.52):
        b6.add_torus("fb_paktong", 0.96, 0.028, n_maj=20, n_min=8, axis="y", offset=(-0.44, hy, -0.36))
    # Four paktong & drift-teak awning masts supporting V-shaped butterfly catechu rain-funnel (top y = 3.60 m)
    for sx in (-1.62, 1.62):
        for sz in (-1.18, 1.06):
            b6.add_cylinder("fb_drift_teak", 0.068, 0.058, 3.12, n_seg=10, center=(sx, 1.76, sz))
    for side_s in (-1.0, 1.0):
        b6.add_box("fb_catechu", (1.76, 0.06, 2.44),
                   center=(side_s * 0.84, 3.24, -0.06), rot=rot_z(side_s * 0.34))
    b6.add_box("fb_paktong", (0.28, 0.16, 2.52), center=(0.0, 2.92, -0.06))
    # Overhead Z-fulcrum bracket from central gutter beam (0.0, 2.92, 0.50) down to (0.64, 2.38, 0.56)
    b6.add_tube_between("fb_paktong_dark", (0.0, 2.86, 0.50), (0.64, 2.38, 0.50), 0.038, 0.034, n_seg=8)
    b6.add_cylinder("fb_paktong", 0.038, 0.038, 0.16, n_seg=10, axis="z", center=(0.64, 2.38, 0.58))
    # Right-hand paktong & glass solar/brine still condenser column + valve stem + kelp-flask filling basin
    b6.add_cylinder("fb_water_glass", 0.32, 0.32, 1.18, n_seg=16, center=(1.02, 0.94, -0.22))
    b6.add_cylinder("fb_paktong", 0.38, 0.08, 0.38, n_seg=16, center=(1.02, 1.72, -0.22))
    b6.add_cylinder("fb_paktong_dark", 0.036, 0.036, 0.30, n_seg=10, axis="z", center=(1.02, 1.18, 0.22))
    b6.add_box("fb_nephrite", (0.86, 0.42, 0.64), center=(1.02, 0.41, 0.72))
    b6.add_sphere("fb_kelp_oilskin", 0.16, center=(0.82, 0.76, 0.72), scale_xyz=(0.9, 1.1, 0.9))
    b6.add_box("plaque_fb_syzygy", (0.58, 0.34, 0.042), center=(-0.44, 0.98, 0.64))

    # Overhead freshwater rationing balance-beam (`Pivot_BalanceBeam` -> `lever_osc_z` at (0.64, 2.38, 0.68))
    pv6_beam = MultiMatMeshBuilder("part", mats)
    pv6_beam.add_cylinder("fb_paktong", 0.034, 0.034, 0.14, n_seg=10, axis="z", center=(0.0, 0.0, -0.04))
    pv6_beam.add_box("fb_paktong", (1.24, 0.08, 0.10), center=(0.0, 0.0, 0.02))
    pv6_beam.add_cylinder("fb_nephrite", 0.12, 0.12, 0.20, n_seg=12, center=(-0.52, -0.16, 0.02))
    pv6_beam.add_cylinder("fb_bronze", 0.10, 0.08, 0.24, n_seg=12, center=(0.52, -0.22, 0.02))

    # Spoked paktong condenser rationing handwheel (`Pivot_LyneValve` -> `spin_z` at (1.02, 1.18, 0.42))
    pv6_valve = MultiMatMeshBuilder("part", mats)
    pv6_valve.add_cylinder("fb_paktong_dark", 0.030, 0.030, 0.10, n_seg=10, axis="z", center=(0.0, 0.0, -0.04))
    _build_spoked_wheel(pv6_valve, "fb_paktong", "fb_sea_byssus", "fb_nephrite", 0.28, 0.038, 0.055, n_spokes=6, axis="z")

    stations.append(("fb_monsoon_rain_still_cistern_rig", SceneNodeSpec("fb_monsoon_rain_still_cistern_rig", visual=b6, children=[
        SceneNodeSpec("Pivot_BalanceBeam", visual=pv6_beam, translation=(0.64, 2.38, 0.68)),
        SceneNodeSpec("Pivot_LyneValve", visual=pv6_valve, translation=(1.02, 1.18, 0.42)),
        SceneNodeSpec("Socket_WarmUplight", translation=(1.02, 1.24, -0.22)),
        SceneNodeSpec("Anchor_Operator_0", translation=(1.02, 0.0, 1.38)),
        SceneNodeSpec("Anchor_Player", translation=(-0.44, 0.0, 1.42)),
        SceneNodeSpec("fb_monsoon_cistern-convcolonly", collider=build_convex_box_collider((3.72, 3.52, 2.92), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 7. dw_sacrificial_nickel_ash_retort_rig (4.2 x 3.4 x 3.8 m)
    #    Sacrificial coal-brick & paktong-hooded rotary tealcoppice nickel-ash calcining kiln
    # --------------------------------------------------------------------------
    b7 = MultiMatMeshBuilder("part", mats)
    b7.add_box("fb_serpentinite", (4.20, 0.22, 3.40), center=(0.0, 0.11, 0.0))
    # Sacrificial SE coal-measure firebrick & red-laterite trunnion piers at x = ±1.32, z = -0.18 + west Z-crank boss
    for sx in (-1.32, 1.32):
        b7.add_box("dw_laterite", (0.48, 1.46, 1.16), center=(sx, 0.95, -0.18))
        b7.add_box("fb_paktong_dark", (0.30, 0.20, 0.34), center=(sx, 1.78, -0.18))
    b7.add_cylinder("fb_paktong_dark", 0.044, 0.044, 0.24, n_seg=10, axis="z", center=(-1.32, 1.36, 0.50))
    b7.add_box("dw_coal_brick", (2.10, 0.44, 1.24), center=(0.0, 0.44, -0.18))
    b7.add_box("fb_ember_glow", (1.76, 0.10, 0.76), center=(0.0, 0.68, -0.18))
    # Overhead paktong fume-hood & calciner stack rising to 3.80 m (clear above drum y = 2.38..3.80 m!)
    for sx in (-1.32, 1.32):
        b7.add_cylinder("fb_paktong_dark", 0.055, 0.055, 0.86, n_seg=10, center=(sx, 2.28, -0.58))
    b7.add_box("fb_wave_scale", (2.96, 0.26, 1.36), center=(0.0, 2.68, -0.18))
    b7.add_cylinder("fb_paktong", 0.86, 0.24, 0.56, n_seg=16, center=(0.0, 3.09, -0.18))
    b7.add_cylinder("fb_paktong_dark", 0.24, 0.22, 0.62, n_seg=14, center=(0.0, 3.49, -0.18))
    # Front-right blue-green tealcoppice nickel-bioash discharge trough & knotted tally plaque
    b7.add_box("dw_laterite", (1.28, 0.38, 0.78), center=(0.86, 0.41, 0.98))
    b7.add_sphere("dw_nickel_ash", 0.38, center=(0.86, 0.64, 0.98), scale_xyz=(1.35, 0.45, 0.72))
    b7.add_box("plaque_fb_trench", (0.64, 0.38, 0.045), center=(-1.32, 0.88, 0.44))

    # Horizontal rotary paktong-banded nickel-ash retort drum (`Pivot_Flywheel` -> `spin_x` at (0.0, 1.54, -0.18))
    pv7_drum = MultiMatMeshBuilder("part", mats)
    pv7_drum.add_cylinder("fb_paktong_dark", 0.058, 0.058, 2.36, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    pv7_drum.add_cylinder("dw_coal_brick", 0.44, 0.44, 1.88, n_seg=20, axis="x", center=(0.0, 0.0, 0.0))
    for rx in (-0.68, 0.0, 0.68):
        pv7_drum.add_torus("fb_paktong", 0.47, 0.032, n_maj=20, n_min=8, axis="x", offset=(rx, 0.0, 0.0))

    # Geared paktong hand-crank wheel on west pier (`Pivot_WindlassCrank` -> `spin_z` at (-1.32, 1.36, 0.68))
    pv7_crank = MultiMatMeshBuilder("part", mats)
    pv7_crank.add_cylinder("fb_paktong_dark", 0.034, 0.034, 0.12, n_seg=10, axis="z", center=(0.0, 0.0, -0.05))
    _build_spoked_wheel(pv7_crank, "fb_paktong", "sk_kauri", "fb_bronze", 0.34, 0.044, 0.065, n_spokes=8, axis="z")

    stations.append(("dw_sacrificial_nickel_ash_retort_rig", SceneNodeSpec("dw_sacrificial_nickel_ash_retort_rig", visual=b7, children=[
        SceneNodeSpec("Pivot_Flywheel", visual=pv7_drum, translation=(0.0, 1.54, -0.18)),
        SceneNodeSpec("Pivot_WindlassCrank", visual=pv7_crank, translation=(-1.32, 1.36, 0.68)),
        SceneNodeSpec("Socket_EmberGlow", translation=(0.0, 0.78, 0.16)),
        SceneNodeSpec("Anchor_Operator_0", translation=(-1.18, 0.0, 1.48)),
        SceneNodeSpec("Anchor_Player", translation=(0.64, 0.0, 1.54)),
        SceneNodeSpec("dw_nickel_ash_retort-convcolonly", collider=build_convex_box_collider((4.10, 3.74, 3.30), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 8. sk_golden_byssus_carding_wheel_rig (3.2 x 2.2 x 2.6 m)
    #    Twin-spindle paktong-combed golden sea-byssus washing & twisting frame (0 Crookshore nephrite!)
    # --------------------------------------------------------------------------
    b8 = MultiMatMeshBuilder("part", mats)
    b8.add_box("fb_serpentinite", (3.20, 0.18, 2.20), center=(0.0, 0.09, 0.0))
    b8.add_box("sk_brucite", (2.88, 0.10, 1.86), center=(0.0, 0.23, 0.0))
    # Left (-x = -0.82): Kauri & steamed-mangrove washing trough + paktong carding-comb breast + wheel Z-stanchion
    b8.add_box("sk_mangrove", (1.24, 0.62, 0.96), center=(-0.82, 0.59, -0.16))
    b8.add_box("fb_water_glass", (1.02, 0.06, 0.74), center=(-0.82, 0.88, -0.16))
    b8.add_box("sk_kauri", (1.16, 0.10, 0.24), center=(-0.82, 0.95, 0.24))
    b8.add_box("sk_mangrove", (0.14, 1.24, 0.12), center=(-0.82, 0.90, 0.40))
    b8.add_cylinder("fb_paktong", 0.044, 0.044, 0.12, n_seg=10, axis="z", center=(-0.82, 1.48, 0.47))
    for ct in range(-4, 5):
        b8.add_cylinder("fb_paktong", 0.010, 0.006, 0.12, n_seg=6, center=(-0.82 + ct * 0.09, 1.06, 0.24))
    # Right (+x = +0.74): Twin-spindle reeling table + step bearings + overhead drying skein gallows rising to 2.60 m
    b8.add_box("sk_kauri", (1.36, 0.68, 1.04), center=(0.74, 0.62, -0.12))
    for sp_bx in (0.42, 1.06):
        b8.add_cylinder("fb_paktong", 0.052, 0.052, 0.08, n_seg=12, center=(sp_bx, 0.99, -0.06))
    for sx in (-1.34, 1.38):
        b8.add_box("sk_mangrove", (0.14, 2.26, 0.16), center=(sx, 1.41, -0.58))
    b8.add_box("sk_kauri", (2.94, 0.12, 0.20), center=(0.02, 2.54, -0.58))
    for kx in (-0.96, -0.32, 0.32, 0.96):
        b8.add_box("fb_sea_byssus", (0.34, 0.72, 0.045), center=(kx, 2.08, -0.58))
    b8.add_box("plaque_sk_byssus", (0.58, 0.36, 0.042), center=(0.74, 0.62, 0.43))

    # Large spoked kauri & paktong-combed carding wheel (`Pivot_MainDrum` -> `spin_z` at (-0.82, 1.48, 0.58))
    pv8_wheel = MultiMatMeshBuilder("part", mats)
    pv8_wheel.add_cylinder("fb_paktong", 0.036, 0.036, 0.10, n_seg=10, axis="z", center=(0.0, 0.0, -0.05))
    _build_spoked_wheel(pv8_wheel, "sk_kauri", "fb_paktong", "fb_bronze", 0.42, 0.052, 0.09, n_spokes=8, axis="z")
    pv8_wheel.add_torus("fb_sea_byssus", 0.35, 0.022, n_maj=20, n_min=6, axis="z")

    # Twin vertical golden sea-byssus twisting spindles (`Pivot_WheelShaft_0/1` -> `spin_y`)
    for sp_i, sp_x in enumerate((0.42, 1.06)):
        pv_sp = MultiMatMeshBuilder("part", mats)
        pv_sp.add_cylinder("fb_paktong", 0.032, 0.028, 0.56, n_seg=10, center=(0.0, 0.28, 0.0))
        pv_sp.add_lathe("fb_sea_byssus", [
            (0.04, 0.08), (0.13, 0.18), (0.14, 0.34), (0.11, 0.46), (0.04, 0.50)
        ], n_seg=14)
        pv_sp.add_torus("fb_paktong", 0.16, 0.014, n_maj=14, n_min=6, axis="x", offset=(0.0, 0.28, 0.0))
        if sp_i == 0:
            pv8_sp0 = pv_sp
        else:
            pv8_sp1 = pv_sp

    stations.append(("sk_golden_byssus_carding_wheel_rig", SceneNodeSpec("sk_golden_byssus_carding_wheel_rig", visual=b8, children=[
        SceneNodeSpec("Pivot_MainDrum", visual=pv8_wheel, translation=(-0.82, 1.48, 0.58)),
        SceneNodeSpec("Pivot_WheelShaft_0", visual=pv8_sp0, translation=(0.42, 1.02, -0.06)),
        SceneNodeSpec("Pivot_WheelShaft_1", visual=pv8_sp1, translation=(1.06, 1.02, -0.06)),
        SceneNodeSpec("Anchor_Operator_0", translation=(-0.48, 0.0, 1.28)),
        SceneNodeSpec("Anchor_Player", translation=(0.64, 0.0, 1.28)),
        SceneNodeSpec("sk_byssus_carding_wheel-convcolonly", collider=build_convex_box_collider((3.12, 2.56, 2.12), y0=0.0)),
    ])))

    return stations


def main() -> None:
    print("=== Building 8 Family B 1K-PBR Hero Stations (Fleet-Born, Deep-Ward & Shore-Kin) ===")
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    mats = build_station_materials()
    stations = build_all_8_stations(mats)
    assert len(stations) == 8

    for idx, (sid, root_spec) in enumerate(stations, 1):
        joint_gap, min_clr = audit_station_16_phases_connected(sid, root_spec)
        out_p = OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, sid, [root_spec], mats, "build_fleetborn_stations.py"
        )
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]} != 0"
        assert_glb_100pct_pbr(out_p)
        print(
            f"  [{idx:2d}/8] {sid + '.glb':<46} | {tris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | gap={joint_gap*100:4.1f}cm | "
            f"min_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:6.1f} KB"
        )
    print("[OK] All 8 Fleet-Born, Deep-Ward & Shore-Kin 1K-PBR Hero Stations exported & 16-phase connected-verified cleanly!")


if __name__ == "__main__":
    main()
