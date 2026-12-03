#!/usr/bin/env python3
"""
godot/tools/build_voth_arcologies_stations.py
Deterministic 100%-1K-PBR Procedural Builder for 8 Family B (`Pivot_*`) Hero Stations
for Voth, Shim, Almua, The Drum (Vinvolk), and The Torus (Rinkvolk):

  1. voth_solstice_sun_brazier_altar_rig.glb
  2. shim_blitrit_screw_vat_rig.glb            (decoupled Pivot_PlatenBlock + bounded Pivot_CapstanBar!)
  3. voth_silt_strider_boarding_gantry_rig.glb
  4. almua_chitin_bireme_capstan_slip_rig.glb
  5. drum_sky_gate_cable_hoist_rig.glb         (militarist Drum L01 radial-fin steel sheave & Vothic diamond plaque)
  6. drum_cauldron_arena_portcullis_rig.glb    ("The Cauldron" beast-pit portcullis & iron gong — 0 English!)
  7. torus_forest_ring_waterwheel_lift_rig.glb (distinct Rinkvolk ceramic-white, moss & amber-timber irrigation/grain lift)
  8. voth_tzintzun_artificer_conduit_rig.glb   (Artificer Vault Ancient life-transfer capacitor plinth)

Outputs to: `godot/data/stations/voth_arcologies/*.glb`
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
from _vothic_script_svg import draw_vothic_line_pil

OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "voth_arcologies"


# ==============================================================================
# 1. CANONICAL IN-WORLD VOTHIC EPIGRAPHY & CULTURAL PLAQUE PAINTERS (0 ENGLISH!)
# ==============================================================================

def _draw_voth_diamond(dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, cx: float, cy: float, r: float,
                       gold: Tuple[int, int, int], fill_c: Tuple[int, int, int]) -> None:
    outer = [(cx, cy - r), (cx + r * 0.78, cy), (cx, cy + r), (cx - r * 0.78, cy)]
    inner = [(cx, cy - r * 0.56), (cx + r * 0.44, cy), (cx, cy + r * 0.56), (cx - r * 0.44, cy)]
    dc.polygon(outer, fill=fill_c, outline=gold)
    dc.line(outer + [outer[0]], fill=gold, width=10)
    dc.polygon(inner, outline=gold)
    dc.line(inner + [inner[0]], fill=gold, width=7)
    dh.polygon(outer, outline=225)
    dh.line(outer + [outer[0]], fill=225, width=10)
    dh.line(inner + [inner[0]], fill=215, width=7)


def _make_vothic_plaque_painter(
    line_top: str, line_bot: str,
    bg_rgb: Tuple[int, int, int], border_rgb: Tuple[int, int, int],
    ink_rgb: Tuple[int, int, int], mark_rgb: Tuple[int, int, int],
    mode: str = "voth",
):
    """Returns a 1024x1024 painter rendering redrawn 33-letter Vothic calligraphy + cultural heraldry."""
    def _paint(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        S = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        hm = Image.new("L", (S, S), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
        c = S * 0.5
        dc.rectangle([18, 18, S - 18, S - 18], fill=bg_rgb, outline=border_rgb, width=16)
        dc.rectangle([42, 42, S - 42, S - 42], outline=mark_rgb, width=8)
        dh.rectangle([18, 18, S - 18, S - 18], outline=220, width=16)

        if mode == "drum":
            # Militarist Drum L01 radial-fin gear ring + Vothic diamond
            rr = S * 0.16
            cy = S * 0.48
            for k in range(12):
                a = k * TAU / 12.0
                p0 = (c + math.cos(a) * rr * 0.80, cy + math.sin(a) * rr * 0.80)
                p1 = (c + math.cos(a) * rr * 1.22, cy + math.sin(a) * rr * 1.22)
                dc.line([p0, p1], fill=border_rgb, width=12)
                dh.line([p0, p1], fill=218, width=12)
            dc.ellipse([c - rr, cy - rr, c + rr, cy + rr], fill=bg_rgb, outline=mark_rgb, width=10)
            _draw_voth_diamond(dc, dh, c, cy, rr * 0.72, mark_rgb, (94, 30, 45))
        elif mode == "torus":
            # Sunlit Rinkvolk Forest-Ring double halo + ruby fruitvine clusters
            rr = S * 0.16
            cy = S * 0.48
            dc.ellipse([c - rr * 1.15, cy - rr * 1.15, c + rr * 1.15, cy + rr * 1.15], outline=(62, 118, 68), width=14)
            dc.ellipse([c - rr * 0.72, cy - rr * 0.72, c + rr * 0.72, cy + rr * 0.72], outline=mark_rgb, width=10)
            dh.ellipse([c - rr * 1.15, cy - rr * 1.15, c + rr * 1.15, cy + rr * 1.15], outline=216, width=14)
            for k in range(8):
                a = k * TAU / 8.0
                bx, by = c + math.cos(a) * rr * 0.94, cy + math.sin(a) * rr * 0.94
                dc.ellipse([bx - 12, by - 12, bx + 12, by + 12], fill=(176, 48, 62))
                dh.ellipse([bx - 12, by - 12, bx + 12, by + 12], fill=224)
        else:
            # Imperial Vothic diamond + 8 solar rays
            rr = S * 0.15
            cy = S * 0.48
            for k in range(8):
                a = k * TAU / 8.0
                dc.line([(c + math.cos(a) * rr * 0.65, cy + math.sin(a) * rr * 0.65),
                         (c + math.cos(a) * rr * 1.25, cy + math.sin(a) * rr * 1.25)], fill=mark_rgb, width=8)
            _draw_voth_diamond(dc, dh, c, cy, rr, mark_rgb, bg_rgb)

        draw_vothic_line_pil(dc, dh, line_top, (64, 68, S - 64, 248), ink_rgb=ink_rgb, mark_rgb=mark_rgb, h_val=228)
        draw_vothic_line_pil(dc, dh, line_bot, (64, S - 248, S - 64, S - 68), ink_rgb=ink_rgb, mark_rgb=mark_rgb, h_val=228)

        alb[:] = np.asarray(im, np.float32) / 255.0
        h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88
    return _paint


# ==============================================================================
# 2. 1024x1024 (1K) CULTURAL PBR MATERIAL PALETTES
# ==============================================================================

def build_station_materials() -> Dict[str, PBRMatSpec]:
    return {
        # Voth, Shim & Almua Imperial / Maritime Palette
        "voth_obsidian": PBRMatSpec("voth_obsidian", "stone.obsidian", tint=(0.14, 0.14, 0.17), keep=0.55, rough_bias=-0.16, metallic=0.0, tile_m=0.85, out_res=1024),
        "voth_basalt": PBRMatSpec("voth_basalt", "stone.basalt.polished", tint=(0.24, 0.24, 0.26), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.95, out_res=1024),
        "voth_porphyry": PBRMatSpec("voth_porphyry", "rock.sandstone.bedded.red", tint=(0.44, 0.14, 0.20), keep=0.45, rough_bias=-0.08, metallic=0.0, tile_m=0.80, out_res=1024),
        "voth_gilt": PBRMatSpec("voth_gilt", "metal.gold.sheet.beaten", tint=(0.92, 0.74, 0.28), keep=0.55, rough_bias=-0.14, metallic=0.94, tile_m=0.55, out_res=1024),
        "voth_bronze": PBRMatSpec("voth_bronze", "metal.bronze.cast", tint=(0.74, 0.54, 0.26), keep=0.55, rough_bias=-0.06, metallic=0.90, tile_m=0.55, out_res=1024),
        "voth_walnut": PBRMatSpec("voth_walnut", "wood.mahogany", tint=(0.34, 0.23, 0.16), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.80, out_res=1024),
        "voth_chitin": PBRMatSpec("voth_chitin", "leather.chitin.carapace", tint=(0.46, 0.32, 0.20), keep=0.58, rough_bias=-0.12, metallic=0.0, tile_m=0.55, out_res=1024),
        "voth_ember": PBRMatSpec("voth_ember", "ground.mushroom.glow", tint=(0.98, 0.46, 0.14), keep=0.38, rough_bias=0.04, metallic=0.0, tile_m=0.45, out_res=1024, emissive_factor=[1.65, 0.58, 0.14]),
        "voth_aether_glow": PBRMatSpec("voth_aether_glow", "glass.moonglass", tint=(0.28, 0.88, 0.96), keep=0.35, rough_bias=-0.22, metallic=0.0, tile_m=0.45, out_res=1024, emissive_factor=[0.55, 1.55, 1.75]),
        "voth_ancient_white": PBRMatSpec("voth_ancient_white", "metal.ancient.white", tint=(0.88, 0.89, 0.91), keep=0.55, rough_bias=-0.14, metallic=0.86, tile_m=0.75, out_res=1024),
        "shim_blitrit_dye": PBRMatSpec("shim_blitrit_dye", "cloth.velvet.cut", tint=(0.44, 0.14, 0.54), keep=0.35, rough_bias=-0.08, metallic=0.0, tile_m=0.48, out_res=1024, emissive_factor=[0.10, 0.02, 0.14]),
        "shim_copper": PBRMatSpec("shim_copper", "metal.copper.mantra", tint=(0.82, 0.44, 0.26), keep=0.52, rough_bias=-0.08, metallic=0.90, tile_m=0.55, out_res=1024),
        "almua_rope": PBRMatSpec("almua_rope", "fibre.rope.twist", tint=(0.72, 0.60, 0.42), keep=0.62, rough_bias=0.06, metallic=0.0, tile_m=0.32, out_res=1024),

        # Drum / Vinvolk Militarist Steel & Boiler-Plate Palette
        "drum_riveted_steel": PBRMatSpec("drum_riveted_steel", "metal.plate.riveted.painted", tint=(0.30, 0.31, 0.33), keep=0.52, rough_bias=-0.04, metallic=0.88, tile_m=0.70, out_res=1024),
        "drum_forged_iron": PBRMatSpec("drum_forged_iron", "metal.iron.pitted", tint=(0.22, 0.22, 0.24), keep=0.56, rough_bias=0.04, metallic=0.88, tile_m=0.60, out_res=1024),
        "drum_crimson_plate": PBRMatSpec("drum_crimson_plate", "metal.painted.chipped", tint=(0.46, 0.15, 0.21), keep=0.45, rough_bias=0.02, metallic=0.45, tile_m=0.65, out_res=1024),

        # Torus / Rinkvolk Sunlit White-Ceramic, Moss & Amber-Timber Palette
        "torus_ceramic_white": PBRMatSpec("torus_ceramic_white", "ceramic.mask.porcelain", tint=(0.93, 0.91, 0.86), keep=0.52, rough_bias=-0.12, metallic=0.0, tile_m=0.75, out_res=1024),
        "torus_moss_stone": PBRMatSpec("torus_moss_stone", "paving.grassy_cobblestone", tint=(0.36, 0.54, 0.34), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.75, out_res=1024),
        "torus_amber_oak": PBRMatSpec("torus_amber_oak", "wood.carved", tint=(0.74, 0.50, 0.24), keep=0.56, rough_bias=0.0, metallic=0.0, tile_m=0.75, out_res=1024),
        "torus_terracotta": PBRMatSpec("torus_terracotta", "ceramic.terracotta", tint=(0.78, 0.42, 0.28), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.55, out_res=1024),

        # Dedicated 1K Redrawn-33 Vothic Epigraphy Plaques (wrap_repeat=False, 0 English!)
        "plaque_voth_sun": PBRMatSpec(
            "plaque_voth_sun", "stone.obsidian", tint=(0.16, 0.14, 0.18), keep=0.25, rough_bias=-0.12, metallic=0.15, wrap_repeat=False, out_res=1024,
            painter=_make_vothic_plaque_painter("shol tzhintzhun .", "khal voth dhar .", (30, 22, 32), (218, 174, 66), (236, 228, 214), (238, 186, 72), "voth"),
        ),
        "plaque_shim_dye": PBRMatSpec(
            "plaque_shim_dye", "metal.bronze.cast", tint=(0.36, 0.18, 0.38), keep=0.25, rough_bias=-0.10, metallic=0.55, wrap_repeat=False, out_res=1024,
            painter=_make_vothic_plaque_painter("shim blitrit .", "thol pur khan .", (58, 24, 68), (214, 168, 68), (238, 228, 220), (238, 186, 72), "voth"),
        ),
        "plaque_drum_hoist": PBRMatSpec(
            "plaque_drum_hoist", "metal.plate.riveted.painted", tint=(0.36, 0.16, 0.20), keep=0.25, rough_bias=-0.06, metallic=0.50, wrap_repeat=False, out_res=1024,
            painter=_make_vothic_plaque_painter("dhrum vinvolk .", "khal l o i .", (64, 24, 34), (212, 164, 62), (232, 226, 214), (228, 178, 64), "drum"),
        ),
        "plaque_drum_cauldron": PBRMatSpec(
            "plaque_drum_cauldron", "stone.basalt.polished", tint=(0.24, 0.16, 0.18), keep=0.25, rough_bias=-0.04, metallic=0.25, wrap_repeat=False, out_res=1024,
            painter=_make_vothic_plaque_painter("khaldhron .", "shang vinvolk .", (44, 22, 28), (208, 158, 58), (234, 224, 210), (226, 92, 58), "drum"),
        ),
        "plaque_torus_ring": PBRMatSpec(
            "plaque_torus_ring", "ceramic.mask.porcelain", tint=(0.90, 0.88, 0.82), keep=0.25, rough_bias=-0.12, metallic=0.0, wrap_repeat=False, out_res=1024,
            painter=_make_vothic_plaque_painter("torush rinkvolk .", "ambar shol .", (238, 234, 222), (62, 118, 68), (52, 74, 48), (212, 148, 42), "torus"),
        ),
    }


def _build_spoked_wheel(
    mb: MultiMatMeshBuilder, rim_mat: str, spoke_mat: str, hub_mat: str,
    radius: float, rim_thick: float, axial_w: float, n_spokes: int = 8,
    paddles: int = 0, axis: str = "z",
) -> None:
    mb.add_annulus(rim_mat, radius - rim_thick, radius, -0.5 * axial_w, +0.5 * axial_w, n_seg=24, axis=axis)
    mb.add_cylinder(hub_mat, min(0.12, radius * 0.24), min(0.12, radius * 0.24), axial_w * 1.35, n_seg=14, axis=axis)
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
            mb.add_box(spoke_mat, (0.026, rim_thick * 1.25, axial_w * 0.92),
                       center=(ca * (radius + rim_thick * 0.42), sa * (radius + rim_thick * 0.42), 0.0),
                       rot=rot_z(a - math.pi * 0.5))


# ==============================================================================
# 3. EIGHT ARTICULATED FAMILY B HERO STATIONS
# ==============================================================================

def build_all_8_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec]]:
    stations: List[Tuple[str, SceneNodeSpec]] = []

    # --------------------------------------------------------------------------
    # 1. voth_solstice_sun_brazier_altar_rig
    # --------------------------------------------------------------------------
    b1 = MultiMatMeshBuilder("part", mats)
    b1.add_box("voth_obsidian", (2.76, 0.18, 2.24), center=(0.0, 0.09, 0.0))
    b1.add_box("voth_porphyry", (2.28, 0.22, 1.78), center=(0.0, 0.29, -0.06))
    # Twin battered Velothi corner sun-pylons at rear (x = ±0.98, z = -0.58)
    for sx in (-0.98, 0.98):
        b1.add_cylinder("voth_obsidian", 0.20, 0.13, 2.24, n_seg=4, smooth=False, center=(sx, 1.52, -0.58))
        b1.add_cylinder("voth_gilt", 0.16, 0.02, 0.34, n_seg=4, smooth=False, center=(sx, 2.81, -0.58))
    # Central fluted porphyry brazier altar & roaring ember bed + Vothic Sun plaque
    b1.add_lathe("voth_porphyry", [
        (0.0, 0.0), (0.54, 0.0), (0.42, 0.22), (0.36, 0.62), (0.62, 0.86), (0.66, 1.02), (0.52, 1.02), (0.46, 0.86), (0.0, 0.84)
    ], n_seg=16, offset=(0.0, 0.40, -0.16))
    b1.add_sphere("voth_ember", 0.42, center=(0.0, 1.28, -0.16), scale_xyz=(1.0, 0.32, 1.0))
    b1.add_box("plaque_voth_sun", (0.76, 0.38, 0.045), center=(0.0, 0.72, 0.56))
    b1.add_box("voth_obsidian", (0.86, 0.52, 0.24), center=(0.0, 0.66, 0.44))
    # Right-hand incense draft chest (x = +0.82, z = +0.36, top y = 0.88)
    b1.add_box("voth_obsidian", (0.48, 0.48, 0.48), center=(0.82, 0.64, 0.36))

    pv1_sun = MultiMatMeshBuilder("part", mats)
    pv1_sun.add_torus("voth_gilt", 0.46, 0.032, n_maj=24, n_min=8, offset=(0.0, 0.0, 0.0))
    pv1_sun.add_torus("voth_bronze", 0.28, 0.022, n_maj=20, n_min=6, rot=rot_x(0.45), offset=(0.0, 0.0, 0.0))
    pv1_sun.add_sphere("voth_gilt", 0.11, center=(0.0, 0.0, 0.0))
    for k in range(12):
        a = k * TAU / 12.0
        pv1_sun.add_tube_between("voth_gilt", (math.cos(a) * 0.46, 0.0, math.sin(a) * 0.46),
                                 (math.cos(a) * 0.62, 0.04 if k % 2 == 0 else -0.04, math.sin(a) * 0.62), 0.020, 0.006, n_seg=6)

    pv1_bar = MultiMatMeshBuilder("part", mats)
    pv1_bar.add_cylinder("voth_gilt", 0.052, 0.052, 0.10, n_seg=12, center=(0.0, 0.05, 0.0))
    pv1_bar.add_tube_between("voth_walnut", (0.0, 0.06, 0.0), (0.0, 0.08, 0.58), 0.026, 0.022, n_seg=8)
    pv1_bar.add_sphere("voth_gilt", 0.042, center=(0.0, 0.08, 0.60))

    stations.append(("voth_solstice_sun_brazier_altar_rig", SceneNodeSpec("voth_solstice_sun_brazier_altar_rig", visual=b1, children=[
        SceneNodeSpec("Pivot_WheelShaft", visual=pv1_sun, translation=(0.0, 2.08, -0.16)),
        SceneNodeSpec("Pivot_PullBar", visual=pv1_bar, translation=(0.82, 1.02, 0.36)),
        SceneNodeSpec("Socket_EmberGlow", translation=(0.0, 1.46, -0.16)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.52, 0.0, 1.38)),
        SceneNodeSpec("Anchor_Player", translation=(-0.38, 0.0, 1.42)),
        SceneNodeSpec("voth_sun_altar-convcolonly", collider=build_convex_box_collider((2.68, 2.40, 2.16), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 2. shim_blitrit_screw_vat_rig (Decoupled Pivot_PlatenBlock + Pivot_CapstanBar!)
    # --------------------------------------------------------------------------
    b2 = MultiMatMeshBuilder("part", mats)
    b2.add_box("voth_basalt", (2.44, 0.16, 2.04), center=(0.0, 0.08, 0.0))
    # Bunded stone & hammered-copper Blitrit purple dye vat (top rim y = 0.78, inner bath y = 0.60)
    b2.add_lathe("voth_basalt", [
        (0.0, 0.0), (0.68, 0.0), (0.70, 0.58), (0.72, 0.64), (0.58, 0.64), (0.56, 0.46), (0.0, 0.46)
    ], n_seg=20, offset=(0.0, 0.16, -0.08))
    b2.add_torus("shim_copper", 0.66, 0.036, n_maj=20, n_min=8, offset=(0.0, 0.80, -0.08))
    b2.add_cylinder("shim_blitrit_dye", 0.56, 0.56, 0.04, n_seg=18, center=(0.0, 0.62, -0.08))
    # Twin mortised walnut cheek posts at x = ±0.84, z = -0.08 + headbeam at y = 2.18..2.36
    for sx in (-0.84, 0.84):
        b2.add_box("voth_walnut", (0.16, 2.12, 0.22), center=(sx, 1.22, -0.08))
        b2.add_box("shim_copper", (0.19, 0.10, 0.25), center=(sx, 1.96, -0.08))
    b2.add_box("voth_walnut", (1.96, 0.20, 0.30), center=(0.0, 2.28, -0.08))
    b2.add_box("plaque_shim_dye", (0.78, 0.26, 0.04), center=(0.0, 2.28, 0.09))
    # Front copper drain spout & dye catch-amphora on +x side (x = 0.76, z = 0.68)
    b2.add_tube_between("shim_copper", (0.48, 0.44, 0.42), (0.68, 0.38, 0.64), 0.026, 0.022, n_seg=8)
    b2.add_lathe("shim_copper", [(0.0, 0.0), (0.14, 0.0), (0.20, 0.18), (0.12, 0.36), (0.0, 0.36)], n_seg=14, offset=(0.74, 0.16, 0.68))

    # DECOUPLED square/octagonal pressing platen (`Pivot_PlatenBlock` -> pure vertical `platen_drop_y`, zero rotation!)
    pv2_platen = MultiMatMeshBuilder("part", mats)
    pv2_platen.add_box("voth_walnut", (0.72, 0.11, 0.62), center=(0.0, 0.0, 0.0))
    pv2_platen.add_cylinder("shim_blitrit_dye", 0.32, 0.34, 0.12, n_seg=14, center=(0.0, -0.115, 0.0))
    pv2_platen.add_cylinder("shim_copper", 0.08, 0.08, 0.12, n_seg=12, center=(0.0, 0.115, 0.0))

    # Bounded front-arc lever (`Pivot_CapstanBar` -> `press_bar_y` ±0.48 rad, clears x = ±0.84 posts by >36 cm!)
    pv2_bar = MultiMatMeshBuilder("part", mats)
    pv2_bar.add_cylinder("shim_copper", 0.095, 0.095, 0.12, n_seg=14, center=(0.0, 0.0, 0.0))
    pv2_bar.add_tube_between("voth_walnut", (0.0, 0.0, 0.08), (0.0, 0.0, 0.84), 0.032, 0.026, n_seg=10)
    pv2_bar.add_sphere("voth_gilt", 0.048, center=(0.0, 0.0, 0.86))

    # Upper screw thread above headbeam (`Pivot_Spindle` -> `screw_press_y`)
    pv2_screw = MultiMatMeshBuilder("part", mats)
    pv2_screw.add_cylinder("voth_walnut", 0.068, 0.068, 0.48, n_seg=14, center=(0.0, 0.24, 0.0))
    for ty in (0.10, 0.22, 0.34):
        pv2_screw.add_torus("shim_copper", 0.072, 0.014, n_maj=14, n_min=6, offset=(0.0, ty, 0.0))
    pv2_screw.add_sphere("voth_gilt", 0.075, center=(0.0, 0.50, 0.0))

    stations.append(("shim_blitrit_screw_vat_rig", SceneNodeSpec("shim_blitrit_screw_vat_rig", visual=b2, children=[
        SceneNodeSpec("Pivot_PlatenBlock", visual=pv2_platen, translation=(0.0, 1.16, -0.08)),
        SceneNodeSpec("Pivot_CapstanBar", visual=pv2_bar, translation=(0.0, 1.54, -0.08)),
        SceneNodeSpec("Pivot_Spindle", visual=pv2_screw, translation=(0.0, 2.50, -0.08)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.0, 0.0, 1.32)),
        SceneNodeSpec("Anchor_Player", translation=(-0.62, 0.0, 1.28)),
        SceneNodeSpec("shim_blitrit_vat-convcolonly", collider=build_convex_box_collider((2.36, 2.40, 1.96), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 3. voth_silt_strider_boarding_gantry_rig
    # --------------------------------------------------------------------------
    b3 = MultiMatMeshBuilder("part", mats)
    b3.add_box("voth_basalt", (3.04, 0.18, 2.24), center=(0.0, 0.09, 0.0))
    # Stepped basalt & walnut boarding tower on -x (x = -0.76) + curved chitin weather-shell canopy
    b3.add_box("voth_basalt", (1.28, 1.62, 1.68), center=(-0.76, 0.99, -0.08))
    for st in range(4):
        b3.add_box("voth_porphyry", (0.52, 0.22, 0.34), center=(-0.76, 0.29 + st * 0.34, 0.92 - st * 0.22))
    b3.add_box("voth_walnut", (1.44, 0.14, 1.80), center=(-0.72, 1.87, -0.08))
    b3.add_box("plaque_voth_sun", (0.64, 0.36, 0.04), center=(-0.76, 1.16, 0.78))
    # Curved Silt-Strider carapace rain-hood high overhead (-0.72, y = 3.12) on 2 walnut posts
    for sz in (-0.82, 0.66):
        b3.add_box("voth_walnut", (0.11, 1.24, 0.11), center=(-1.28, 2.56, sz))
    b3.add_sphere("voth_chitin", 0.88, center=(-0.72, 3.18, -0.08), scale_xyz=(0.95, 0.28, 1.05))
    # Rear windlass stanchion at (0.48, z = -0.78)
    b3.add_box("voth_basalt", (0.36, 1.48, 0.26), center=(0.48, 0.92, -0.78))

    # Tilting Silt-Strider gangplank brow (`Pivot_BeamTilt` -> `lever_osc_z` ±0.14 rad) cantilevered along +x at (0.58, 1.96, 0.04)
    pv3_brow = MultiMatMeshBuilder("part", mats)
    pv3_brow.add_box("voth_walnut", (1.36, 0.10, 0.78), center=(0.36, 0.0, 0.0))
    for sz in (-0.34, 0.34):
        pv3_brow.add_box("voth_chitin", (1.32, 0.28, 0.05), center=(0.36, 0.22, sz))
    pv3_brow.add_box("voth_bronze", (0.28, 0.24, 0.66), center=(-0.24, -0.16, 0.0))

    pv3_crank = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv3_crank, "voth_bronze", "voth_walnut", "voth_gilt", 0.34, 0.048, 0.08, n_spokes=6, axis="z")

    stations.append(("voth_silt_strider_boarding_gantry_rig", SceneNodeSpec("voth_silt_strider_boarding_gantry_rig", visual=b3, children=[
        SceneNodeSpec("Pivot_BeamTilt", visual=pv3_brow, translation=(0.46, 2.02, 0.04)),
        SceneNodeSpec("Pivot_WindlassCrank", visual=pv3_crank, translation=(0.48, 1.38, -1.04)),
        SceneNodeSpec("Socket_WarmUplight", translation=(-0.72, 2.86, 0.56)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.48, 0.0, -1.52)),
        SceneNodeSpec("Anchor_Player", translation=(-0.76, 0.0, 1.44)),
        SceneNodeSpec("voth_strider_gantry-convcolonly", collider=build_convex_box_collider((2.92, 2.55, 2.16), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 4. almua_chitin_bireme_capstan_slip_rig
    # --------------------------------------------------------------------------
    b4 = MultiMatMeshBuilder("part", mats)
    b4.add_box("voth_basalt", (2.88, 0.18, 2.28), center=(0.0, 0.09, 0.0))
    # Inclined greased walnut slipway skids & bronze-rammed chitin bireme stem-post cradle on -x (-0.72)
    for sz in (-0.56, 0.56):
        b4.add_box("voth_walnut", (1.28, 0.14, 0.18), center=(-0.68, 0.26, sz), rot=rot_z(0.08))
    b4.add_lathe("voth_chitin", [(0.0, 0.0), (0.42, 0.0), (0.48, 0.34), (0.28, 0.78), (0.08, 1.08), (0.0, 1.12)],
                 n_seg=8, smooth_radial=False, rot=rot_z(-0.35), offset=(-0.82, 0.36, 0.0))
    b4.add_cylinder("voth_bronze", 0.14, 0.02, 0.44, n_seg=6, smooth=False, axis="x", center=(-1.16, 0.58, 0.0))
    b4.add_box("plaque_voth_sun", (0.62, 0.30, 0.04), center=(-0.72, 0.48, 0.82))
    # Capstan pawl ring plinth on +x (+0.62, z = +0.16, top y = 0.42) & rear hawser bollard cheeks (+0.62, z = -0.82 & -0.42)
    b4.add_cylinder("voth_porphyry", 0.52, 0.46, 0.24, n_seg=16, center=(0.62, 0.30, 0.16))
    for sz in (-0.86, -0.38):
        b4.add_box("voth_walnut", (0.16, 1.18, 0.12), center=(-0.68, 0.77, sz))

    pv4_cap = MultiMatMeshBuilder("part", mats)
    pv4_cap.add_lathe("voth_walnut", [
        (0.0, 0.0), (0.24, 0.0), (0.18, 0.36), (0.26, 0.72), (0.28, 0.84), (0.0, 0.84)
    ], n_seg=16, offset=(0.0, 0.0, 0.0))
    pv4_cap.add_torus("voth_bronze", 0.26, 0.024, n_maj=16, n_min=6, offset=(0.0, 0.76, 0.0))
    pv4_cap.add_torus("almua_rope", 0.21, 0.032, n_maj=16, n_min=6, offset=(0.0, 0.32, 0.0))
    pv4_cap.add_torus("almua_rope", 0.21, 0.032, n_maj=16, n_min=6, offset=(0.0, 0.40, 0.0))
    for k in range(4):
        a = k * TAU / 4.0
        pv4_cap.add_tube_between("voth_walnut", (math.cos(a) * 0.18, 0.74, math.sin(a) * 0.18),
                                 (math.cos(a) * 0.62, 0.74, math.sin(a) * 0.62), 0.026, 0.022, n_seg=8)
        pv4_cap.add_sphere("voth_bronze", 0.034, center=(math.cos(a) * 0.64, 0.74, math.sin(a) * 0.64))

    pv4_sheave = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv4_sheave, "voth_bronze", "voth_chitin", "voth_gilt", 0.30, 0.048, 0.09, n_spokes=6, axis="z")

    stations.append(("almua_chitin_bireme_capstan_slip_rig", SceneNodeSpec("almua_chitin_bireme_capstan_slip_rig", visual=b4, children=[
        SceneNodeSpec("Pivot_WheelShaft", visual=pv4_cap, translation=(0.62, 0.50, 0.16)),
        SceneNodeSpec("Pivot_SheavePulley", visual=pv4_sheave, translation=(-0.68, 1.12, -0.62)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.62, 0.0, 1.38)),
        SceneNodeSpec("Anchor_Player", translation=(-0.35, 0.0, 1.42)),
        SceneNodeSpec("almua_capstan-convcolonly", collider=build_convex_box_collider((2.76, 1.65, 2.18), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 5. drum_sky_gate_cable_hoist_rig (Militarist Drum L01 radial-fin steel sheave & Vothic diamond plaque)
    # --------------------------------------------------------------------------
    b5 = MultiMatMeshBuilder("part", mats)
    b5.add_box("voth_basalt", (2.96, 0.20, 2.36), center=(0.0, 0.10, 0.0))
    # Heavy riveted steel A-frame Sky-Gate headframe legs (z = -0.66 & z = +0.14 -> 80 cm axial gap around z = -0.26!)
    for sz in (-0.66, 0.14):
        b5.add_tube_between("drum_riveted_steel", (-1.12, 0.20, sz), (-0.18, 2.68, sz), 0.085, 0.075, n_seg=8)
        b5.add_tube_between("drum_riveted_steel", (1.12, 0.20, sz), (0.18, 2.68, sz), 0.085, 0.075, n_seg=8)
        b5.add_box("drum_crimson_plate", (0.56, 0.22, 0.14), center=(0.0, 2.66, sz))
    # Porphyry-crimson & Vothic diamond plaque on front plinth + brake console at (+0.96, z = +0.62)
    b5.add_box("drum_crimson_plate", (1.12, 0.62, 0.28), center=(0.0, 0.51, -0.82))
    b5.add_box("plaque_drum_hoist", (0.86, 0.44, 0.045), center=(0.0, 0.54, -0.65))
    b5.add_box("drum_riveted_steel", (0.46, 0.66, 0.46), center=(0.96, 0.53, 0.62))

    # Militarist Drum L01 radial-fin steel sheave wheel (`Pivot_SheavePulley` -> `spin_z`) at (0.0, 2.42, -0.26)
    pv5_sheave = MultiMatMeshBuilder("part", mats)
    pv5_sheave.add_annulus("drum_forged_iron", 0.50, 0.62, -0.07, +0.07, n_seg=28, axis="z")
    pv5_sheave.add_cylinder("voth_bronze", 0.14, 0.14, 0.18, n_seg=16, axis="z", center=(0.0, 0.0, 0.0))
    for k in range(12):
        a = k * TAU / 12.0
        ca, sa = math.cos(a), math.sin(a)
        pv5_sheave.add_box("drum_crimson_plate", (0.032, 0.44, 0.11),
                           center=(ca * 0.32, sa * 0.32, 0.0), rot=rot_z(a - math.pi * 0.5))

    # Suspended Vinvolk shaft cargo cage (`Pivot_BosunChair` -> `hoist_y` ±0.14 m) at (-0.18, 1.08, 0.66)
    pv5_cage = MultiMatMeshBuilder("part", mats)
    pv5_cage.add_box("drum_forged_iron", (0.58, 0.08, 0.58), center=(0.0, -0.26, 0.0))
    for sx in (-0.25, 0.25):
        for sz in (-0.25, 0.25):
            pv5_cage.add_tube_between("drum_forged_iron", (sx, -0.22, sz), (0.0, 0.42, 0.0), 0.016, 0.014, n_seg=6)
    pv5_cage.add_sphere("voth_bronze", 0.055, center=(0.0, 0.44, 0.0))

    pv5_brake = MultiMatMeshBuilder("part", mats)
    pv5_brake.add_cylinder("voth_bronze", 0.05, 0.05, 0.10, n_seg=12, center=(0.0, 0.05, 0.0))
    pv5_brake.add_tube_between("drum_forged_iron", (0.0, 0.06, 0.0), (0.0, 0.12, 0.56), 0.024, 0.020, n_seg=8)
    pv5_brake.add_sphere("drum_crimson_plate", 0.044, center=(0.0, 0.12, 0.58))

    stations.append(("drum_sky_gate_cable_hoist_rig", SceneNodeSpec("drum_sky_gate_cable_hoist_rig", visual=b5, children=[
        SceneNodeSpec("Pivot_SheavePulley", visual=pv5_sheave, translation=(0.0, 2.38, -0.26)),
        SceneNodeSpec("Pivot_BosunChair", visual=pv5_cage, translation=(-0.18, 1.06, 0.68)),
        SceneNodeSpec("Pivot_PullBar", visual=pv5_brake, translation=(0.96, 0.98, 0.62)),
        SceneNodeSpec("Socket_WarmUplight", translation=(0.0, 2.84, 0.28)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.96, 0.0, 1.48)),
        SceneNodeSpec("Anchor_Player", translation=(-0.22, 0.0, 1.52)),
        SceneNodeSpec("drum_hoist-convcolonly", collider=build_convex_box_collider((2.86, 2.75, 2.26), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 6. drum_cauldron_arena_portcullis_rig ("The Cauldron" beast-pit portcullis & iron gong — 0 English!)
    # --------------------------------------------------------------------------
    b6 = MultiMatMeshBuilder("part", mats)
    b6.add_box("voth_basalt", (3.24, 0.18, 1.96), center=(0.0, 0.09, 0.0))
    # Twin battered basalt & riveted boiler-plate Cauldron gate piers (x = ±1.04, inner faces at x = ±0.78!)
    for sx in (-1.04, 1.04):
        b6.add_box("voth_basalt", (0.52, 2.86, 0.78), center=(sx, 1.61, -0.08))
        b6.add_box("drum_crimson_plate", (0.56, 0.24, 0.82), center=(sx, 2.94, -0.08))
        b6.add_lathe("drum_forged_iron", [(0.0, 0.0), (0.16, 0.0), (0.24, 0.16), (0.0, 0.14)], n_seg=12, offset=(sx, 3.06, -0.08))
        b6.add_sphere("voth_ember", 0.14, center=(sx, 3.22, -0.08), scale_xyz=(1.0, 0.5, 1.0))
    # Heavy lintel architrave (y = 3.04..3.36) + Vothic Cauldron plaque (0 English!)
    b6.add_box("drum_riveted_steel", (2.76, 0.32, 0.86), center=(0.0, 3.20, -0.08))
    b6.add_box("plaque_drum_cauldron", (1.16, 0.28, 0.045), center=(0.0, 3.20, 0.37))
    # Outrigger gong bracket on +x (+1.46, y = 2.48, z = +0.42)
    b6.add_box("drum_forged_iron", (0.36, 0.10, 0.12), center=(1.44, 2.48, 0.42))

    # Spiked iron beast-pit portcullis (`Pivot_BasaltSlab` -> `hoist_down_y` -0.16 m) centered at (0.0, 1.68, -0.08)
    # Spans x = [-0.62, +0.62] (16 cm clear of piers at ±0.78!) and y_world = [0.68..2.68] (drops to 0.52, >34 cm clear of base & lintel!)
    pv6_gate = MultiMatMeshBuilder("part", mats)
    for gy in (-0.72, 0.0, 0.72):
        pv6_gate.add_box("drum_forged_iron", (1.24, 0.08, 0.08), center=(0.0, gy, 0.0))
    for gx in (-0.54, -0.27, 0.0, 0.27, 0.54):
        pv6_gate.add_cylinder("drum_forged_iron", 0.024, 0.024, 1.64, n_seg=8, center=(gx, 0.06, 0.0))
        pv6_gate.add_cylinder("voth_bronze", 0.032, 0.004, 0.18, n_seg=6, center=(gx, -0.85, 0.0))

    # Iron Cauldron arena gong (`Pivot_BellYoke` -> `bell_yoke_x` ±0.14 rad) at (1.54, 2.28, 0.42)
    pv6_gong = MultiMatMeshBuilder("part", mats)
    pv6_gong.add_cylinder("drum_forged_iron", 0.024, 0.024, 0.16, n_seg=8, axis="x", center=(0.0, 0.0, 0.0))
    for sz in (-0.14, 0.14):
        pv6_gong.add_tube_between("almua_rope", (0.0, 0.0, sz * 0.5), (0.0, -0.26, sz), 0.012, 0.012, n_seg=6)
    pv6_gong.add_cylinder("voth_bronze", 0.30, 0.30, 0.05, n_seg=20, axis="x", center=(0.0, -0.48, 0.0))
    pv6_gong.add_sphere("drum_crimson_plate", 0.09, center=(0.03, -0.48, 0.0), scale_xyz=(0.5, 1.0, 1.0))

    # Portcullis chain windlass wheel on -x pier (`Pivot_WindlassCrank` -> `spin_z`) at (-1.04, 1.36, 0.56)
    pv6_crank = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv6_crank, "drum_forged_iron", "drum_crimson_plate", "voth_bronze", 0.32, 0.048, 0.08, n_spokes=6, axis="z")

    stations.append(("drum_cauldron_arena_portcullis_rig", SceneNodeSpec("drum_cauldron_arena_portcullis_rig", visual=b6, children=[
        SceneNodeSpec("Pivot_BasaltSlab", visual=pv6_gate, translation=(0.0, 1.68, -0.08)),
        SceneNodeSpec("Pivot_BellYoke", visual=pv6_gong, translation=(1.54, 2.28, 0.42)),
        SceneNodeSpec("Pivot_WindlassCrank", visual=pv6_crank, translation=(-1.04, 1.36, 0.56)),
        SceneNodeSpec("Socket_EmberGlow", translation=(0.0, 3.36, 0.12)),
        SceneNodeSpec("Anchor_Operator_0", translation=(-1.04, 0.0, 1.28)),
        SceneNodeSpec("Anchor_Player", translation=(0.85, 0.0, 1.32)),
        SceneNodeSpec("drum_portcullis-convcolonly", collider=build_convex_box_collider((3.16, 3.25, 1.88), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 7. torus_forest_ring_waterwheel_lift_rig (Distinct Rinkvolk ceramic-white, moss & amber-timber!)
    # --------------------------------------------------------------------------
    b7 = MultiMatMeshBuilder("part", mats)
    b7.add_box("torus_moss_stone", (3.08, 0.18, 2.24), center=(0.0, 0.09, 0.0))
    # Sunlit white Ancient ceramic-alloy aqueduct piers & moss-rimmed flume trough (-x, z = -0.56)
    for sz in (-0.92, -0.20):
        b7.add_box("torus_ceramic_white", (0.22, 1.68, 0.16), center=(-0.48, 1.02, sz))
    b7.add_box("torus_moss_stone", (1.64, 0.28, 0.52), center=(-0.48, 0.32, -0.56))
    # Right-hand white-ceramic & amber-oak grain-and-water silo tower (+0.78, z = -0.18, top y = 2.18) + Rinkvolk plaque
    b7.add_cylinder("torus_ceramic_white", 0.52, 0.48, 2.00, n_seg=16, center=(0.78, 1.18, -0.18))
    b7.add_torus("torus_amber_oak", 0.51, 0.032, n_maj=16, n_min=6, offset=(0.78, 1.18, -0.18))
    b7.add_torus("torus_amber_oak", 0.49, 0.032, n_maj=16, n_min=6, offset=(0.78, 2.14, -0.18))
    b7.add_box("plaque_torus_ring", (0.58, 0.48, 0.04), center=(0.78, 1.24, 0.34))
    # Cantilevered amber-oak grain hoist beam extending to +z (0.78, y = 2.08, z = +0.68)
    b7.add_box("torus_amber_oak", (0.14, 0.14, 0.64), center=(0.78, 2.04, 0.54))

    # Rinkvolk white-ceramic & amber-oak irrigation bucket-wheel (`Pivot_WaterWheel` -> `spin_z`) at (-0.48, 1.56, -0.56)
    pv7_wheel = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv7_wheel, "torus_ceramic_white", "torus_amber_oak", "voth_gilt", 0.68, 0.075, 0.22, n_spokes=8, paddles=12, axis="z")

    # Terracotta & orchard-oak grain-sack lift cradle (`Pivot_BucketRope` -> `hoist_y` ±0.14 m) at (0.78, 1.06, 0.78)
    pv7_lift = MultiMatMeshBuilder("part", mats)
    pv7_lift.add_box("torus_amber_oak", (0.44, 0.06, 0.44), center=(0.0, -0.22, 0.0))
    pv7_lift.add_lathe("torus_terracotta", [(0.0, 0.0), (0.14, 0.0), (0.18, 0.18), (0.12, 0.34), (0.0, 0.34)], n_seg=14, offset=(0.0, -0.19, 0.0))
    for sx in (-0.18, 0.18):
        pv7_lift.add_tube_between("almua_rope", (sx, -0.19, 0.0), (0.0, 0.46, 0.0), 0.012, 0.012, n_seg=6)

    # Top white-ceramic & brass crown-gear governor (`Pivot_WheelShaft` -> `spin_y`) at (0.78, 2.38, -0.18)
    pv7_gov = MultiMatMeshBuilder("part", mats)
    pv7_gov.add_cylinder("voth_gilt", 0.045, 0.045, 0.24, n_seg=12, center=(0.0, 0.12, 0.0))
    pv7_gov.add_torus("torus_ceramic_white", 0.28, 0.028, n_maj=18, n_min=6, offset=(0.0, 0.18, 0.0))
    for k in range(4):
        a = k * TAU / 4.0
        pv7_gov.add_tube_between("torus_amber_oak", (0.0, 0.18, 0.0), (math.cos(a) * 0.28, 0.18, math.sin(a) * 0.28), 0.018, 0.018, n_seg=6)
        pv7_gov.add_sphere("torus_terracotta", 0.048, center=(math.cos(a) * 0.30, 0.18, math.sin(a) * 0.30))

    stations.append(("torus_forest_ring_waterwheel_lift_rig", SceneNodeSpec("torus_forest_ring_waterwheel_lift_rig", visual=b7, children=[
        SceneNodeSpec("Pivot_WaterWheel", visual=pv7_wheel, translation=(-0.48, 1.56, -0.56)),
        SceneNodeSpec("Pivot_BucketRope", visual=pv7_lift, translation=(0.78, 1.06, 0.78)),
        SceneNodeSpec("Pivot_WheelShaft", visual=pv7_gov, translation=(0.78, 2.38, -0.18)),
        SceneNodeSpec("Anchor_Operator_0", translation=(0.15, 0.0, 1.42)),
        SceneNodeSpec("Anchor_Player", translation=(0.78, 0.0, 1.46)),
        SceneNodeSpec("torus_waterwheel-convcolonly", collider=build_convex_box_collider((2.98, 2.50, 2.16), y0=0.0)),
    ])))

    # --------------------------------------------------------------------------
    # 8. voth_tzintzun_artificer_conduit_rig (Artificer Vault Ancient life-transfer capacitor plinth)
    # --------------------------------------------------------------------------
    b8 = MultiMatMeshBuilder("part", mats)
    b8.add_cylinder("voth_obsidian", 1.36, 1.24, 0.22, n_seg=8, smooth=False, center=(0.0, 0.11, 0.0))
    b8.add_cylinder("voth_porphyry", 1.04, 0.94, 0.24, n_seg=8, smooth=False, center=(0.0, 0.34, 0.0))
    # Central Ancient white-metal & luminous cyan-aether Tzintzun life-capacitor column (r <= 0.28, y = 0.46..2.22)
    b8.add_cylinder("voth_ancient_white", 0.30, 0.26, 0.42, n_seg=12, center=(0.0, 0.67, -0.14))
    b8.add_cylinder("voth_aether_glow", 0.20, 0.20, 1.18, n_seg=16, center=(0.0, 1.47, -0.14))
    b8.add_cylinder("voth_ancient_white", 0.26, 0.28, 0.22, n_seg=12, center=(0.0, 2.17, -0.14))
    # Twin outer obsidian & gilt busbar pylons at x = ±0.96, z = -0.14 (well outside r = 0.56 gimbal!)
    for sx in (-0.96, 0.96):
        b8.add_box("voth_obsidian", (0.24, 1.76, 0.28), center=(sx, 1.34, -0.14))
        b8.add_sphere("voth_aether_glow", 0.09, center=(sx, 2.32, -0.14))
    # Front-left Artificer control pedestal (-0.54, z = +0.58) & Vothic Tzintzun seal plaque
    b8.add_box("voth_obsidian", (0.52, 0.68, 0.36), center=(-0.54, 0.80, 0.58))
    b8.add_box("plaque_voth_sun", (0.66, 0.30, 0.04), center=(0.36, 0.66, 0.68))

    # Spinning Ancient induction gimbal ring (`Pivot_WheelShaft` -> `spin_y`) at (0.0, 1.48, -0.14)
    # Inner radius 0.44 (>24 cm clear of r=0.20 core!), outer radius 0.56 (>28 cm clear of x=±0.96 pylons!)
    pv8_ring = MultiMatMeshBuilder("part", mats)
    pv8_ring.add_torus("voth_ancient_white", 0.50, 0.036, n_maj=24, n_min=8, offset=(0.0, 0.0, 0.0))
    pv8_ring.add_torus("voth_gilt", 0.50, 0.024, n_maj=24, n_min=6, rot=rot_x(0.52), offset=(0.0, 0.0, 0.0))
    for k in range(4):
        a = k * TAU / 4.0
        pv8_ring.add_sphere("voth_gilt", 0.052, center=(math.cos(a) * 0.52, 0.0, math.sin(a) * 0.52))

    # Pulsing upper Ancient capacitor bell-shroud (`Pivot_PressureBell` -> `hoist_up_y` +0.04 m) at (0.0, 2.46, -0.14)
    pv8_bell = MultiMatMeshBuilder("part", mats)
    pv8_bell.add_lathe("voth_ancient_white", [(0.0, 0.34), (0.12, 0.32), (0.34, 0.14), (0.36, 0.0), (0.28, 0.0), (0.0, 0.24)],
                       n_seg=16, offset=(0.0, 0.0, 0.0))
    pv8_bell.add_sphere("voth_gilt", 0.065, center=(0.0, 0.38, 0.0))

    # Harmonic vernier tuning wheel (`Pivot_Vernier` -> `spin_z`) at (-0.54, 1.24, 0.84)
    pv8_dial = MultiMatMeshBuilder("part", mats)
    _build_spoked_wheel(pv8_dial, "voth_gilt", "voth_ancient_white", "voth_bronze", 0.22, 0.036, 0.06, n_spokes=6, axis="z")

    stations.append(("voth_tzintzun_artificer_conduit_rig", SceneNodeSpec("voth_tzintzun_artificer_conduit_rig", visual=b8, children=[
        SceneNodeSpec("Pivot_WheelShaft", visual=pv8_ring, translation=(0.0, 1.48, -0.14)),
        SceneNodeSpec("Pivot_PressureBell", visual=pv8_bell, translation=(0.0, 2.46, -0.14)),
        SceneNodeSpec("Pivot_Vernier", visual=pv8_dial, translation=(-0.54, 1.24, 0.86)),
        SceneNodeSpec("Socket_CyanGlow", translation=(0.0, 1.48, 0.14)),
        SceneNodeSpec("Anchor_Operator_0", translation=(-0.54, 0.0, 1.46)),
        SceneNodeSpec("Anchor_Player", translation=(0.36, 0.0, 1.48)),
        SceneNodeSpec("voth_tzintzun-convcolonly", collider=build_convex_box_collider((2.56, 2.75, 2.36), y0=0.0)),
    ])))

    return stations


# ==============================================================================
# 4. AUTOMATED 16-PHASE KINEMATIC SELF-CLIPPING AUDITOR (MATCHES hero_station_rig.gd)
# ==============================================================================

def _classify_mode_py(nm: str) -> str:
    low = nm.lower()
    if low.startswith("pivot_stamp_"):
        return "cam_stamp"
    if low == "pivot_platenblock":
        return "platen_drop_y"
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
    if "pressurebell" in low:
        return "hoist_up_y"
    if "basaltslab" in low:
        return "hoist_down_y"
    if "bosunchair" in low or "bucketrope" in low:
        return "hoist_y"
    if "counterweightslide" in low:
        return "slide_x"
    return "lever_osc_x"


def _gather_builder_pts(mb: MultiMatMeshBuilder) -> np.ndarray:
    return np.vstack([np.vstack(v) for v in mb._pos.values()])


def audit_station_16_phases(sid: str, root: SceneNodeSpec) -> float:
    assert root.visual is not None
    static_pts = _gather_builder_pts(root.visual)
    assert float(static_pts[:, 1].min()) >= -1e-4, f"{sid}: static min_y={static_pts[:, 1].min():.5f} < 0"

    pivots = []
    for ch in root.children:
        if ch.name.startswith("Pivot_") and ch.visual is not None:
            idx = int(ch.name.split("_")[-1]) if ch.name.startswith("Pivot_Stamp_") else len(pivots)
            pivots.append((ch.name, _classify_mode_py(ch.name), idx, np.asarray(ch.translation, np.float32), _gather_builder_pts(ch.visual)))

    assert len(pivots) >= 2, f"{sid}: expected >= 2 animated Pivot_* nodes, got {len(pivots)}"

    def _sub(pts: np.ndarray, cap: int = 450) -> np.ndarray:
        if len(pts) <= cap:
            return pts
        step = max(1, len(pts) // cap)
        return pts[::step]

    st_sub = _sub(static_pts, 650)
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
            elif mode == "platen_drop_y":
                pos[1] -= (0.5 - 0.5 * math.cos(clock_sec * 2.4)) * 0.08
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
            elif mode == "hoist_up_y":
                pos[1] += (0.5 - 0.5 * math.cos(clock_sec * 1.4)) * 0.04
            elif mode == "hoist_down_y":
                pos[1] -= (0.5 - 0.5 * math.cos(clock_sec * 1.4)) * 0.16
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
    print("=== Building 8 Family B 1K-PBR Hero Stations (Voth, Shim, Almua, Drum, Torus) ===")
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    mats = build_station_materials()
    stations = build_all_8_stations(mats)
    assert len(stations) == 8

    for idx, (sid, root_spec) in enumerate(stations, 1):
        min_clr = audit_station_16_phases(sid, root_spec)
        out_p = OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, sid, [root_spec], mats, "build_voth_arcologies_stations.py"
        )
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert float(bmin[1]) >= -1e-4, f"{sid}: min_y={bmin[1]} < 0"
        assert_glb_100pct_pbr(out_p)
        print(
            f"  [{idx}/8] {sid + '.glb':<46} | {tris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f} | "
            f"min_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:6.1f} KB"
        )
    print("[OK] All 8 Family B 1K-PBR Hero Stations exported & 16-phase clearance-verified cleanly!")


if __name__ == "__main__":
    main()
