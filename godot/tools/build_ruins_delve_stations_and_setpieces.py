#!/usr/bin/env python3
"""
godot/tools/build_ruins_delve_stations_and_setpieces.py
Deterministic 100%-1K-PBR Procedural Builder for Wave #6 — Ruins & Dungeon Exploration:

  A. 5 Multi-Node Animated Hero Stations (`godot/data/stations/ruins_delve/<sid>.glb`):
     1. dlv_historian_shaft_winch_rig.glb
     2. dlv_wreck_bilge_siphon_pump_rig.glb
     3. dlv_counterweight_shaft_cage_rig.glb
     4. dlv_ancient_cell_door_socket_rig.glb
     5. dlv_expedition_camp_map_brazier_rig.glb

  B. 6 Grounded Ruin Door, Trap & Megalith Setpieces (`godot/data/props/world/ruins_delve_setpieces_kit.glb`):
     1. Ruin_AncientDoorSealed
     2. Ruin_AncientDoorJammed
     3. Ruin_AncientDoorPoweredCyan
     4. Ruin_TrapPressurePlateDartWall
     5. Ruin_TrapDormantAutoTurret
     6. Ruin_TiguantinHalfBuriedMegalith

LOCKED CANON & TECHNICAL INVARIANTS:
  - Order of Historians Field/Delve/Vault Palette (`A2`):
      Saffron cloth/lacquer (`#e09224` / `#d8841c`), dull grey lead (`#585e66`, `metal.lead.sheet`),
      and burnished brass (`#c89b3c`, `metal.brass.burnished`) trim.
  - Pre-Cataclysm Ancient Script Rule:
      Salvaged pre-Cataclysm Ancient bulkheads & spec plates (`Ruin_AncientDoor*`,
      `dlv_ancient_cell_door_socket_rig`, `dlv_counterweight_shaft_cage_rig`) legitimately bear
      crisp pre-Cataclysm stenciled markings (`SEC-04`, `AUX-7`, hazard chevrons) paired with
      saffron Order wax seals; Order-made boards & blueprints use 0% English (three-dot
      seen/said/inferred margin glyphs & geometric containment seals only).
  - Strict File Isolation: writes ONLY `godot/data/stations/ruins_delve/*.glb` and
    `godot/data/props/world/ruins_delve_setpieces_kit.glb` (touches ZERO shared GDScript/JSON files).
  - Every station passes `audit_station_16_phases(sid, root_spec)` (`min_clr >= 0.030 m`,
    `min_y == 0.0000`, `>= 2` animated `Pivot_*` nodes) and `assert_glb_100pct_pbr(out_p)`.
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

STATION_OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "ruins_delve"
SETPIECE_OUT_GLB = REPO_ROOT / "godot" / "data" / "props" / "world" / "ruins_delve_setpieces_kit.glb"

EXPECTED_5_STATIONS: List[str] = [
    "dlv_historian_shaft_winch_rig",
    "dlv_wreck_bilge_siphon_pump_rig",
    "dlv_counterweight_shaft_cage_rig",
    "dlv_ancient_cell_door_socket_rig",
    "dlv_expedition_camp_map_brazier_rig",
]

EXPECTED_6_SETPIECES: List[str] = [
    "Ruin_AncientDoorSealed",
    "Ruin_AncientDoorJammed",
    "Ruin_AncientDoorPoweredCyan",
    "Ruin_TrapPressurePlateDartWall",
    "Ruin_TrapDormantAutoTurret",
    "Ruin_TiguantinHalfBuriedMegalith",
]


# ==============================================================================
# 1. 1K EMBOSSED ANCIENT STENCIL & ORDER EPIGRAPHY PAINTERS
# ==============================================================================

_STENCIL_GLYPHS: Dict[str, List[Tuple[float, float, float, float]]] = {
    "S": [(0.88, 0.14, 0.16, 0.14), (0.14, 0.18, 0.14, 0.46), (0.18, 0.50, 0.82, 0.50), (0.86, 0.54, 0.86, 0.82), (0.84, 0.86, 0.12, 0.86)],
    "E": [(0.16, 0.12, 0.16, 0.88), (0.24, 0.14, 0.86, 0.14), (0.24, 0.50, 0.74, 0.50), (0.24, 0.86, 0.86, 0.86)],
    "C": [(0.86, 0.20, 0.24, 0.14), (0.16, 0.20, 0.16, 0.80), (0.24, 0.86, 0.86, 0.80)],
    "-": [(0.20, 0.50, 0.80, 0.50)],
    "0": [(0.20, 0.16, 0.80, 0.16), (0.20, 0.84, 0.80, 0.84), (0.16, 0.22, 0.16, 0.78), (0.84, 0.22, 0.84, 0.78), (0.26, 0.74, 0.74, 0.26)],
    "4": [(0.72, 0.12, 0.14, 0.58), (0.14, 0.62, 0.88, 0.62), (0.72, 0.18, 0.72, 0.88)],
    "A": [(0.50, 0.12, 0.14, 0.88), (0.50, 0.12, 0.86, 0.88), (0.26, 0.60, 0.74, 0.60)],
    "U": [(0.16, 0.12, 0.16, 0.76), (0.84, 0.12, 0.84, 0.76), (0.22, 0.86, 0.78, 0.86)],
    "X": [(0.14, 0.14, 0.44, 0.44), (0.56, 0.56, 0.86, 0.86), (0.86, 0.14, 0.56, 0.44), (0.44, 0.56, 0.14, 0.86)],
    "7": [(0.14, 0.14, 0.86, 0.14), (0.84, 0.20, 0.34, 0.88)],
}


def _draw_stencil_code(
    dc: ImageDraw.ImageDraw,
    dh: ImageDraw.ImageDraw,
    code: str,
    x0: int,
    y0: int,
    char_w: int,
    char_h: int,
    gap: int,
    stroke_w: int,
    col: Tuple[int, int, int],
    h_val: int = 96,
) -> None:
    cx = x0
    for ch in code:
        for ux0, uy0, ux1, uy1 in _STENCIL_GLYPHS.get(ch, []):
            p0 = (int(cx + ux0 * char_w), int(y0 + uy0 * char_h))
            p1 = (int(cx + ux1 * char_w), int(y0 + uy1 * char_h))
            dc.line([p0, p1], fill=col, width=stroke_w)
            dh.line([p0, p1], fill=h_val, width=stroke_w)
        cx += char_w + gap


def _make_ancient_stencil_painter(code: str):
    def _paint(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        S = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        hm = Image.new("L", (S, S), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

        # Riveted pre-Cataclysm bulkhead plate frame
        dc.rectangle([18, 18, S - 18, S - 18], fill=(208, 214, 222), outline=(88, 96, 108), width=16)
        dh.rectangle([18, 18, S - 18, S - 18], outline=216, width=16)
        for rx in (52, S - 52):
            for ry in (52, S // 2, S - 52):
                dc.ellipse([rx - 14, ry - 14, rx + 14, ry + 14], fill=(116, 124, 134), outline=(58, 64, 72), width=3)
                dh.ellipse([rx - 14, ry - 14, rx + 14, ry + 14], fill=236)

        # Top & bottom hazard chevron bands
        for y0, y1 in ((86, 196), (S - 196, S - 86)):
            dc.rectangle([84, y0, S - 84, y1], fill=(218, 154, 34))
            step = 76
            for xk in range(-S, S * 2, step):
                poly = [(xk, y1), (xk + step // 2, y1), (xk + step, y0), (xk + step // 2, y0)]
                dc.polygon(poly, fill=(36, 40, 46))
            dc.rectangle([84, y0, S - 84, y1], outline=(62, 68, 76), width=5)
            dh.rectangle([84, y0, S - 84, y1], outline=186, width=5)

        # Crisp pre-Cataclysm designation stencil (SEC-04 / AUX-7)
        n_c = len(code)
        cw = int((S - 240) / max(n_c, 1) * 0.80)
        gap = int((S - 240) / max(n_c, 1) * 0.20)
        ch = int(S * 0.28)
        total_w = n_c * cw + (n_c - 1) * gap
        sx = (S - total_w) // 2
        sy = (S - ch) // 2 - 12
        _draw_stencil_code(dc, dh, code, sx, sy, cw, ch, gap, max(12, cw // 5), (38, 44, 52), 88)

        # Corner saffron Order wax inspection seal (0% English)
        wx, wy = S - 156, S - 260
        dc.ellipse([wx - 44, wy - 44, wx + 44, wy + 44], fill=(224, 146, 36), outline=(156, 88, 16), width=6)
        dh.ellipse([wx - 44, wy - 44, wx + 44, wy + 44], fill=242)
        for rk in (26, 12):
            dc.ellipse([wx - rk, wy - rk, wx + rk, wy + rk], outline=(112, 56, 12), width=4)

        alb[:] = np.asarray(im, np.float32) / 255.0
        h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.86

    return _paint


def _paint_historian_containment_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Order of Historians saffron-lead-brass containment seal plaque (0% English:
    three-dot seen/said/inferred margin glyphs & Procrastinator geometric seal)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    saffron = (216, 132, 28)
    brass = (200, 155, 60)
    lead = (88, 94, 102)
    ink = (36, 30, 26)

    dc.rectangle([16, 16, S - 16, S - 16], fill=saffron, outline=brass, width=24)
    dh.rectangle([16, 16, S - 16, S - 16], outline=232, width=24)
    dc.rectangle([52, 52, S - 52, S - 52], outline=lead, width=12)
    dh.rectangle([52, 52, S - 52, S - 52], outline=212, width=12)

    cx, cy = S // 2, S // 2
    for rad, col, w in ((270, brass, 18), (205, lead, 14), (130, ink, 10)):
        dc.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], outline=col, width=w)
        dh.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], outline=234, width=w)

    # Inscribed octagon containment ward
    oct_pts = [(cx + int(198 * math.cos(k * TAU / 8.0)), cy + int(198 * math.sin(k * TAU / 8.0))) for k in range(8)]
    dc.line(oct_pts + [oct_pts[0]], fill=brass, width=12)
    dh.line(oct_pts + [oct_pts[0]], fill=236, width=12)

    # Three-dot epistemic glyphs (seen ∴, said ∵, inferred ⋮) in the four corner spandrels
    spandrels = [
        ((130, 130), [(0, -22), (-20, 14), (20, 14)]),
        ((S - 130, 130), [(-20, -14), (20, -14), (0, 22)]),
        ((130, S - 130), [(-22, 18), (0, 0), (22, -18)]),
        ((S - 130, S - 130), [(0, -22), (-20, 14), (20, 14)]),
    ]
    for ( bx, by ), offsets in spandrels:
        for dx, dy in offsets:
            dc.ellipse([bx + dx - 11, by + dy - 11, bx + dx + 11, by + dy + 11], fill=lead, outline=brass, width=3)
            dh.ellipse([bx + dx - 11, by + dy - 11, bx + dx + 11, by + dy + 11], fill=238)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def _paint_camp_ruin_blueprint(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Delver camp ruin-shaft & cavern elevation chart on mulberry parchment (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    parch = (232, 220, 192)
    saffron = (212, 130, 28)
    ink = (44, 38, 34)
    cyan_ink = (36, 138, 152)

    dc.rectangle([14, 14, S - 14, S - 14], fill=parch, outline=saffron, width=18)
    dc.rectangle([42, 42, S - 42, S - 42], outline=ink, width=5)

    # Coordinate grid lines
    for g in range(128, S - 64, 128):
        dc.line([(48, g), (S - 48, g)], fill=(206, 194, 168), width=2)
        dc.line([(g, 48), (g, S - 48)], fill=(206, 194, 168), width=2)

    # Skylight vertical shaft throat + braided lava-tube gallery + buried vault chamber section
    dc.rectangle([S // 2 - 48, 90, S // 2 + 48, 490], fill=(198, 184, 156), outline=ink, width=6)
    dh.rectangle([S // 2 - 48, 90, S // 2 + 48, 490], outline=96, width=6)
    tube_pts = [(110, 560), (310, 510), (512, 520), (720, 610), (890, 585)]
    dc.line(tube_pts, fill=ink, width=42)
    dc.line(tube_pts, fill=(214, 202, 176), width=30)
    # Vault chamber & glowing cyan target marker
    dc.rectangle([680, 680, 880, 840], outline=saffron, width=8)
    dc.ellipse([756, 736, 804, 784], fill=cyan_ink, outline=ink, width=4)

    # Compass rose & three-dot seen/said/inferred margin legend on top-left
    rx, ry = 180, 200
    dc.ellipse([rx - 68, ry - 68, rx + 68, ry + 68], outline=ink, width=5)
    for k in range(8):
        a = k * TAU / 8.0
        r_l = 64 if k % 2 == 0 else 40
        dc.line([(rx, ry), (rx + int(math.cos(a) * r_l), ry + int(math.sin(a) * r_l))], fill=saffron if k == 0 else ink, width=5)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.55


# ==============================================================================
# 2. SHARED 1024x1024 (1K) PBR MATERIAL PALETTE
# ==============================================================================

def build_materials() -> Dict[str, PBRMatSpec]:
    return {
        # --- Order of Historians Saffron / Lead / Burnished Brass Palette (`A2`) ---
        "saffron_cloth": PBRMatSpec("saffron_cloth", "cloth.canvas", tint=(0.88, 0.57, 0.14), keep=0.40, rough_bias=0.06, metallic=0.0, tile_m=0.55, out_res=1024),
        "saffron_lacquer": PBRMatSpec("saffron_lacquer", "wood.lacquer", tint=(0.85, 0.52, 0.11), keep=0.36, rough_bias=-0.22, metallic=0.02, tile_m=0.55, out_res=1024),
        "saffron_wax": PBRMatSpec("saffron_wax", "wax.candle", tint=(0.88, 0.56, 0.14), keep=0.38, rough_bias=-0.10, metallic=0.0, tile_m=0.35, out_res=1024),
        "lead_sheet": PBRMatSpec("lead_sheet", "metal.lead.sheet", tint=(0.35, 0.37, 0.40), keep=0.55, rough_bias=0.04, metallic=0.82, tile_m=0.60, out_res=1024),
        "brass_burnished": PBRMatSpec("brass_burnished", "metal.brass.burnished", tint=(0.78, 0.61, 0.24), keep=0.50, rough_bias=-0.12, metallic=0.94, tile_m=0.50, out_res=1024),

        # --- Pre-Cataclysm Ancient Alloys, Copper, Bronze & Salvage Steel ---
        "ancient_white": PBRMatSpec("ancient_white", "metal.ancient.white", tint=(0.86, 0.89, 0.92), keep=0.52, rough_bias=-0.06, metallic=0.84, tile_m=0.75, out_res=1024),
        "blast_door_alloy": PBRMatSpec("blast_door_alloy", "metal.door.blast", tint=(0.78, 0.81, 0.85), keep=0.58, rough_bias=-0.02, metallic=0.86, tile_m=0.85, out_res=1024),
        "dark_titanium": PBRMatSpec("dark_titanium", "metal.titanium", tint=(0.22, 0.25, 0.30), keep=0.56, rough_bias=-0.04, metallic=0.88, tile_m=0.65, out_res=1024),
        "scorched_titanium": PBRMatSpec("scorched_titanium", "metal.scorched", tint=(0.16, 0.17, 0.20), keep=0.58, rough_bias=0.08, metallic=0.78, tile_m=0.65, out_res=1024),
        "copper_ancient": PBRMatSpec("copper_ancient", "metal.copper.mantra", tint=(0.78, 0.42, 0.24), keep=0.52, rough_bias=-0.08, metallic=0.92, tile_m=0.55, out_res=1024),
        "bronze_cast": PBRMatSpec("bronze_cast", "metal.bronze.cast", tint=(0.72, 0.50, 0.25), keep=0.55, rough_bias=-0.04, metallic=0.90, tile_m=0.55, out_res=1024),
        "steel_jack": PBRMatSpec("steel_jack", "metal.steel.brushed", tint=(0.48, 0.51, 0.55), keep=0.56, rough_bias=0.02, metallic=0.90, tile_m=0.55, out_res=1024),
        "rust_salvage": PBRMatSpec("rust_salvage", "metal.rust.plate", tint=(0.46, 0.29, 0.20), keep=0.60, rough_bias=0.10, metallic=0.64, tile_m=0.65, out_res=1024),

        # --- Ruin Stone, Concrete, Andesite Megaliths, Mossy Scree, Timber & Rope ---
        "concrete_ancient": PBRMatSpec("concrete_ancient", "stone.fortress.block", tint=(0.62, 0.63, 0.61), keep=0.58, rough_bias=0.08, metallic=0.0, tile_m=0.90, out_res=1024),
        "andesite_megalith": PBRMatSpec("andesite_megalith", "stone.chiselled", tint=(0.48, 0.46, 0.44), keep=0.60, rough_bias=0.06, metallic=0.0, tile_m=0.85, out_res=1024),
        "ruin_flagstone": PBRMatSpec("ruin_flagstone", "paving.flagstone", tint=(0.52, 0.50, 0.46), keep=0.60, rough_bias=0.06, metallic=0.0, tile_m=0.80, out_res=1024),
        "basalt_cavern": PBRMatSpec("basalt_cavern", "rock.basalt.titanium", tint=(0.24, 0.25, 0.28), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.85, out_res=1024),
        "mossy_scree": PBRMatSpec("mossy_scree", "rock.lichen.ledges", tint=(0.38, 0.46, 0.30), keep=0.62, rough_bias=0.08, metallic=0.0, tile_m=0.75, out_res=1024),
        "obsidian_void": PBRMatSpec("obsidian_void", "stone.basalt.polished", tint=(0.07, 0.08, 0.10), keep=0.35, rough_bias=0.12, metallic=0.0, tile_m=0.60, out_res=1024),
        "timber_delve": PBRMatSpec("timber_delve", "wood.reclaimed", tint=(0.46, 0.33, 0.21), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.75, out_res=1024),
        "tarred_deck": PBRMatSpec("tarred_deck", "wood.tarred", tint=(0.22, 0.18, 0.14), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.80, out_res=1024),
        "hemp_cable": PBRMatSpec("hemp_cable", "fibre.rope.twist", tint=(0.68, 0.56, 0.36), keep=0.62, rough_bias=0.06, metallic=0.0, tile_m=0.30, out_res=1024),
        "ochre_mark": PBRMatSpec("ochre_mark", "ground.warmsoil", tint=(0.74, 0.28, 0.16), keep=0.45, rough_bias=0.10, metallic=0.0, tile_m=0.45, out_res=1024),

        # --- Emissives (RC-1 / Strip Cyan, Camp Ember, Cracked Amber Sensor) ---
        "cyan_strip_glow": PBRMatSpec("cyan_strip_glow", "glass.moonglass", tint=(0.32, 0.94, 0.98), keep=0.30, rough_bias=-0.22, metallic=0.04, tile_m=0.45, out_res=1024, emissive_factor=[0.36, 1.68, 1.82]),
        "ember_glow": PBRMatSpec("ember_glow", "ground.mushroom.glow", tint=(0.98, 0.46, 0.14), keep=0.36, rough_bias=0.04, metallic=0.0, tile_m=0.45, out_res=1024, emissive_factor=[1.72, 0.58, 0.14]),
        "amber_sensor_glow": PBRMatSpec("amber_sensor_glow", "glass.moonglass", tint=(0.96, 0.62, 0.16), keep=0.34, rough_bias=-0.18, metallic=0.06, tile_m=0.40, out_res=1024, emissive_factor=[1.45, 0.78, 0.14]),

        # --- Dedicated 1K Non-Repeating Plaques & Blueprints (`wrap_repeat=False`) ---
        "plaque_ancient_sec04": PBRMatSpec("plaque_ancient_sec04", "metal.ancient.white", tint=(0.84, 0.87, 0.90), keep=0.22, rough_bias=-0.02, metallic=0.65, wrap_repeat=False, out_res=1024, painter=_make_ancient_stencil_painter("SEC-04")),
        "plaque_ancient_aux7": PBRMatSpec("plaque_ancient_aux7", "metal.ancient.white", tint=(0.82, 0.85, 0.88), keep=0.22, rough_bias=-0.02, metallic=0.65, wrap_repeat=False, out_res=1024, painter=_make_ancient_stencil_painter("AUX-7")),
        "plaque_historian_seal": PBRMatSpec("plaque_historian_seal", "wood.lacquer", tint=(0.85, 0.52, 0.11), keep=0.20, rough_bias=-0.08, metallic=0.18, wrap_repeat=False, out_res=1024, painter=_paint_historian_containment_plaque),
        "plaque_camp_blueprint": PBRMatSpec("plaque_camp_blueprint", "paper.parchment", tint=(0.91, 0.86, 0.75), keep=0.22, rough_bias=0.06, metallic=0.0, wrap_repeat=False, out_res=1024, painter=_paint_camp_ruin_blueprint),
    }


def _spoked_wheel(
    mb: MultiMatMeshBuilder, rim_mat: str, spoke_mat: str, hub_mat: str,
    radius: float, rim_thick: float, axial_w: float, n_spokes: int = 6, axis: str = "z",
) -> None:
    mb.add_annulus(rim_mat, radius - rim_thick, radius, -0.5 * axial_w, +0.5 * axial_w, n_seg=22, axis=axis)
    mb.add_cylinder(hub_mat, min(0.10, radius * 0.25), min(0.10, radius * 0.25), axial_w * 1.35, n_seg=14, axis=axis)
    for k in range(n_spokes):
        a = k * TAU / n_spokes
        ca, sa = math.cos(a), math.sin(a)
        r_end = radius - rim_thick * 0.5
        if axis == "z":
            p0, p1 = (ca * 0.05, sa * 0.05, 0.0), (ca * r_end, sa * r_end, 0.0)
        elif axis == "y":
            p0, p1 = (ca * 0.05, 0.0, sa * 0.05), (ca * r_end, 0.0, sa * r_end)
        else:
            p0, p1 = (0.0, ca * 0.05, sa * 0.05), (0.0, ca * r_end, sa * r_end)
        mb.add_tube_between(spoke_mat, p0, p1, 0.018, 0.016, n_seg=8)


def _op_children(sid: str, op_pos: Tuple[float, float, float], col_size: Tuple[float, float, float]) -> List[SceneNodeSpec]:
    cx, cy, cz = col_size
    return [
        SceneNodeSpec(name="Op_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Operator_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Player", translation=(op_pos[0], op_pos[1], op_pos[2] + 0.45)),
        SceneNodeSpec(
            name=f"{sid}-convcolonly",
            collider=build_convex_box_collider((cx, cy, cz), y0=0.0, cx=0.0, cz=0.0),
        ),
    ]


# ==============================================================================
# 3. 5 ANIMATED RUINS & DELVE HERO STATIONS (`godot/data/stations/ruins_delve/`)
# ==============================================================================

def build_all_5_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec]]:
    out: List[Tuple[str, SceneNodeSpec]] = []

    # --------------------------------------------------------------------------
    # 1. dlv_historian_shaft_winch_rig
    #    Saffron-canopied timber & brass skylight tripod winch over stone shaft
    #    collar; `Pivot_MainDrum` on full bronze axle + `Pivot_DiverCage` hung from apex sheave!
    # --------------------------------------------------------------------------
    sid = "dlv_historian_shaft_winch_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_annulus("ruin_flagstone", 0.88, 1.82, 0.0, 0.16, n_seg=12, axis="y", smooth=False)
    st.add_cylinder("obsidian_void", 0.90, 0.90, 0.06, n_seg=16, center=(0.0, 0.03, 0.0))
    st.add_annulus("andesite_megalith", 0.86, 1.18, 0.16, 0.42, n_seg=12, axis="y", smooth=False)
    st.add_annulus("brass_burnished", 0.86, 0.94, 0.42, 0.46, n_seg=24, axis="y")
    for k in range(3):
        ang = k * TAU / 3.0 + math.pi / 6.0
        bx, bz = math.cos(ang) * 1.48, math.sin(ang) * 1.48
        st.add_cylinder("brass_burnished", 0.11, 0.09, 0.18, n_seg=12, center=(bx, 0.25, bz))
        st.add_tube_between("timber_delve", (bx, 0.26, bz), (math.cos(ang) * 0.18, 3.64, math.sin(ang) * 0.18), 0.082, 0.064, n_seg=10)
    st.add_cylinder("lead_sheet", 0.26, 0.22, 0.24, n_seg=16, center=(0.0, 3.72, 0.0))
    # Suspended brass apex sheave block under tripod crown `(0.0, 3.50, 0.0)` + fairlead haul rope from winch!
    st.add_box("brass_burnished", (0.18, 0.24, 0.16), (0.0, 3.52, 0.0))
    st.add_cylinder("bronze_cast", 0.12, 0.12, 0.06, n_seg=16, axis="z", center=(0.0, 3.48, 0.0))
    st.add_cylinder("brass_burnished", 0.036, 0.036, 1.12, n_seg=12, axis="z", center=(1.04, 1.54, 0.0))
    st.add_tube_between("hemp_cable", (1.04, 1.54, 0.0), (0.0, 3.52, 0.0), 0.018, 0.018, n_seg=8)
    # Pitched saffron canvas skylight canopy w/ burnished-brass finial & Order plaque
    st.add_lathe("saffron_cloth", [(1.46, 3.38), (1.38, 3.50), (0.58, 3.88), (0.08, 4.08), (0.0, 4.10)], n_seg=12, smooth_radial=False)
    st.add_cylinder("brass_burnished", 0.09, 0.02, 0.24, n_seg=12, center=(0.0, 4.20, 0.0))
    # Side winch cheek-posts at x = +1.18, z = +-0.54 w/ bronze journal caps & fairlead ears
    for sz in (-0.54, 0.54):
        st.add_box("timber_delve", (0.28, 1.42, 0.16), (1.14, 0.87, sz))
        st.add_box("brass_burnished", (0.22, 0.14, 0.18), (1.18, 1.18, sz))
    st.add_quad_panel("plaque_historian_seal", 0.44, 0.44, (1.14, 0.72, 0.63))

    pv_drum = MultiMatMeshBuilder("Mesh_MainDrum", mats)
    pv_drum.add_cylinder("bronze_cast", 0.044, 0.044, 1.16, n_seg=14, axis="z", center=(0.0, 0.0, 0.0))
    pv_drum.add_cylinder("hemp_cable", 0.18, 0.18, 0.56, n_seg=18, axis="z")
    for sz in (-0.30, 0.30):
        pv_drum.add_annulus("brass_burnished", 0.16, 0.30, sz - 0.025, sz + 0.025, n_seg=20, axis="z")
    _spoked_wheel(pv_drum, "brass_burnished", "bronze_cast", "lead_sheet", 0.34, 0.04, 0.05, n_spokes=6, axis="z")

    pv_cage = MultiMatMeshBuilder("Mesh_DiverCage", mats)
    pv_cage.add_cylinder("lead_sheet", 0.40, 0.42, 0.10, n_seg=18, center=(0.0, -0.52, 0.0))
    pv_cage.add_annulus("saffron_cloth", 0.38, 0.42, -0.46, -0.10, n_seg=18, axis="y")
    pv_cage.add_torus("brass_burnished", 0.41, 0.022, n_maj=20, n_min=8, offset=(0.0, 0.12, 0.0))
    for i in range(4):
        a = i * TAU / 4.0 + math.pi / 4.0
        cx_s, cz_s = math.cos(a) * 0.39, math.sin(a) * 0.39
        pv_cage.add_tube_between("brass_burnished", (cx_s, -0.48, cz_s), (cx_s * 0.35, 0.68, cz_s * 0.35), 0.018, 0.016, n_seg=8)
    pv_cage.add_torus("brass_burnished", 0.15, 0.022, n_maj=16, n_min=8, offset=(0.0, 0.70, 0.0))
    pv_cage.add_tube_between("hemp_cable", (0.0, 0.72, 0.0), (0.0, 1.96, 0.0), 0.020, 0.020, n_seg=8)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_MainDrum", translation=(1.18, 1.16, 0.0), visual=pv_drum),
            SceneNodeSpec(name="Pivot_DiverCage", translation=(0.0, 1.56, 0.0), visual=pv_cage),
            SceneNodeSpec(name="Socket_Uplight", translation=(0.0, 3.35, 0.0)),
        ] + _op_children(sid, (1.18, 0.0, 1.48), (3.64, 4.30, 3.64))
    )))

    # --------------------------------------------------------------------------
    # 2. dlv_wreck_bilge_siphon_pump_rig
    #    `Pivot_BalanceBeam` rocking in twin brass fulcrum clevis cheeks +
    #    `Pivot_Flywheel` mounted on cast-bronze side bearing pedestal!
    # --------------------------------------------------------------------------
    sid = "dlv_wreck_bilge_siphon_pump_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("tarred_deck", (3.20, 0.18, 2.10), (0.0, 0.09, 0.0))
    st.add_box("ancient_white", (2.60, 0.08, 1.56), (0.0, 0.22, -0.06))
    for sx in (-0.52, 0.52):
        st.add_cylinder("bronze_cast", 0.22, 0.22, 0.86, n_seg=18, center=(sx, 0.69, -0.22))
        st.add_annulus("brass_burnished", 0.20, 0.27, -0.03, 0.03, n_seg=20, axis="y", offset=(sx, 1.10, -0.22))
        st.add_tube_between("copper_ancient", (sx, 0.42, -0.22), (0.0, 0.46, -0.52), 0.055, 0.055, n_seg=10)
    st.add_lathe("copper_ancient", [(0.0, 0.0), (0.28, 0.04), (0.34, 0.48), (0.30, 0.96), (0.14, 1.26), (0.0, 1.32)], n_seg=22, offset=(0.0, 0.26, -0.56))
    st.add_annulus("brass_burnished", 0.28, 0.36, -0.03, 0.03, n_seg=22, axis="y", offset=(0.0, 0.88, -0.56))
    st.add_sphere("cyan_strip_glow", 0.09, center=(0.0, 1.12, -0.26), scale_xyz=(0.8, 1.2, 0.4))
    st.add_polyline_taper("lead_sheet", [(-0.52, 0.36, -0.02), (-1.02, 0.32, 0.28), (-1.38, 0.20, 0.56)], 0.085, 0.075, n_seg=12)
    st.add_polyline_taper("bronze_cast", [(0.52, 0.84, -0.22), (0.74, 0.96, -0.52), (0.98, 0.72, -0.68)], 0.065, 0.055, n_seg=10)
    # Central fulcrum post (`z = +0.28`) w/ twin brass clevis cheeks (`z = 0.16, 0.40`) engaging `Pivot_BalanceBeam` at `y = 1.62`!
    st.add_box("brass_burnished", (0.26, 1.24, 0.24), (0.0, 0.88, 0.28))
    for sz_c in (0.17, 0.39):
        st.add_box("brass_burnished", (0.16, 0.22, 0.04), (0.0, 1.58, sz_c))
    st.add_quad_panel("plaque_historian_seal", 0.36, 0.36, (0.0, 0.74, 0.41))
    # Right-side cast-bronze bearing pedestal & pipe boss supporting `Pivot_Flywheel` at `(1.08, 0.92, -0.18)`!
    st.add_box("bronze_cast", (0.14, 0.72, 0.20), (0.96, 0.62, -0.18))
    st.add_cylinder("bronze_cast", 0.068, 0.068, 0.32, n_seg=14, axis="x", center=(0.82, 0.92, -0.18))

    pv_beam = MultiMatMeshBuilder("Mesh_PumpBrakeBeam", mats)
    pv_beam.add_cylinder("brass_burnished", 0.036, 0.036, 0.28, n_seg=12, axis="z", center=(0.0, 0.0, 0.0))
    pv_beam.add_box("bronze_cast", (1.96, 0.10, 0.10), (0.0, 0.0, 0.0))
    pv_beam.add_box("brass_burnished", (0.20, 0.14, 0.12), (0.0, 0.01, 0.0))
    for sx in (-1.04, 1.04):
        pv_beam.add_cylinder("saffron_lacquer", 0.032, 0.032, 0.48, n_seg=12, axis="z", center=(sx, 0.0, 0.0))

    pv_fly = MultiMatMeshBuilder("Mesh_PressureFlywheel", mats)
    pv_fly.add_cylinder("bronze_cast", 0.040, 0.040, 0.24, n_seg=12, axis="x", center=(-0.08, 0.0, 0.0))
    _spoked_wheel(pv_fly, "brass_burnished", "copper_ancient", "lead_sheet", 0.32, 0.042, 0.06, n_spokes=6, axis="x")

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BalanceBeam", translation=(0.0, 1.62, 0.28), visual=pv_beam),
            SceneNodeSpec(name="Pivot_Flywheel", translation=(1.08, 0.92, -0.18), visual=pv_fly),
            SceneNodeSpec(name="Socket_CyanGlow", translation=(0.0, 1.12, -0.18)),
        ] + _op_children(sid, (0.0, 0.0, 1.36), (3.20, 1.92, 2.10))
    )))

    # --------------------------------------------------------------------------
    # 3. dlv_counterweight_shaft_cage_rig (CONNECTED HEADFRAME SHEAVE CLEVISES &
    #    CONTINUOUS OVERHEAD HOIST + COUNTERWEIGHT CABLES!)
    # --------------------------------------------------------------------------
    sid = "dlv_counterweight_shaft_cage_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("concrete_ancient", (3.50, 0.22, 2.20), (0.0, 0.11, 0.0))
    st.add_box("obsidian_void", (1.56, 0.06, 1.24), (-0.36, 0.23, 0.0))
    # Three vertical Ancient white-alloy & dark-titanium guide-rail columns (x = -1.28, +0.56, +1.52)
    for gx in (-1.28, 0.56, 1.52):
        st.add_box("ancient_white", (0.20, 3.64, 0.28), (gx, 2.04, 0.0))
        st.add_box("dark_titanium", (0.08, 3.64, 0.34), (gx, 2.04, 0.0))
    # Reclaimed overhead alloy & burnished-brass headframe box-girder at y = 4.02 (`y_bot = 3.86`)
    st.add_box("ancient_white", (3.16, 0.24, 0.68), (0.12, 4.02, 0.10))
    st.add_box("brass_burnished", (3.20, 0.06, 0.72), (0.12, 3.89, 0.10))
    # Twin guide sheaves directly over Cage `(-0.36, 3.60, 0.0)` & Counterweight `(1.04, 3.60, 0.0)`
    for gx_s in (-0.36, 1.04):
        st.add_box("dark_titanium", (0.18, 0.30, 0.20), (gx_s, 3.72, 0.0))
        st.add_cylinder("brass_burnished", 0.14, 0.14, 0.06, n_seg=18, axis="z", center=(gx_s, 3.60, 0.0))
    # Center drive-sheave hanger clevis bolted to front soffit `(0.34, 3.56, 0.28)` clear of `gx = 0.56` guide rail!
    for sz_h in (0.16, 0.40):
        st.add_box("dark_titanium", (0.12, 0.38, 0.04), (0.34, 3.69, sz_h))
    # Continuous hemp/steel cable loop over the headframe sheaves (`> 3 cm` clear of spinning rim)!
    st.add_tube_between("hemp_cable", (-0.36, 3.76, 0.0), (0.34, 3.865, 0.28), 0.018, 0.018, n_seg=8)
    st.add_tube_between("hemp_cable", (0.34, 3.865, 0.28), (1.04, 3.76, 0.0), 0.018, 0.018, n_seg=8)
    st.add_quad_panel("plaque_ancient_sec04", 0.44, 0.44, (-1.28, 1.68, 0.18))
    st.add_box("saffron_cloth", (0.40, 0.76, 0.03), (-1.28, 2.86, 0.18))

    pv_lift = MultiMatMeshBuilder("Mesh_ShaftCage", mats)
    pv_lift.add_box("lead_sheet", (1.06, 0.10, 1.00), (0.0, -0.68, 0.0))
    pv_lift.add_box("saffron_cloth", (1.04, 0.36, 0.04), (0.0, -0.44, -0.46))
    for sx in (-0.48, 0.48):
        for sz in (-0.44, 0.44):
            pv_lift.add_cylinder("brass_burnished", 0.022, 0.022, 1.36, n_seg=10, center=(sx, 0.04, sz))
    pv_lift.add_box("brass_burnished", (1.06, 0.05, 1.00), (0.0, 0.72, 0.0))
    pv_lift.add_tube_between("hemp_cable", (0.0, 0.74, 0.0), (0.0, 2.04, 0.0), 0.022, 0.022, n_seg=8)

    pv_cwt = MultiMatMeshBuilder("Mesh_LeadCounterweight", mats)
    for ky in (-0.28, 0.0, 0.28):
        pv_cwt.add_box("lead_sheet", (0.42, 0.22, 0.40), (0.0, ky, 0.0))
    pv_cwt.add_box("brass_burnished", (0.44, 0.78, 0.10), (0.0, 0.0, 0.0))
    pv_cwt.add_box("saffron_lacquer", (0.43, 0.10, 0.42), (0.0, 0.0, 0.0))
    pv_cwt.add_tube_between("hemp_cable", (0.0, 0.40, 0.0), (0.0, 1.42, 0.0), 0.020, 0.020, n_seg=8)

    pv_sheave = MultiMatMeshBuilder("Mesh_BrassHeadSheave", mats)
    pv_sheave.add_cylinder("bronze_cast", 0.038, 0.038, 0.26, n_seg=12, axis="z", center=(0.0, 0.0, 0.0))
    _spoked_wheel(pv_sheave, "brass_burnished", "copper_ancient", "lead_sheet", 0.26, 0.04, 0.06, n_spokes=6, axis="z")

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_DiverCage", translation=(-0.36, 1.56, 0.0), visual=pv_lift),
            SceneNodeSpec(name="Pivot_CounterweightBlock", translation=(1.04, 2.18, 0.0), visual=pv_cwt),
            SceneNodeSpec(name="Pivot_SheavePulley", translation=(0.34, 3.56, 0.28), visual=pv_sheave),
        ] + _op_children(sid, (-0.36, 0.0, 1.44), (3.50, 4.10, 2.20))
    )))

    # --------------------------------------------------------------------------
    # 4. dlv_ancient_cell_door_socket_rig
    #    `Pivot_WheelShaft` seated flush on override pedestal +
    #    `Pivot_CounterweightSlide` riding inside bolted bulkhead guide rails!
    # --------------------------------------------------------------------------
    sid = "dlv_ancient_cell_door_socket_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("concrete_ancient", (3.20, 0.20, 1.90), (0.0, 0.10, 0.0))
    st.add_box("ancient_white", (2.68, 2.76, 0.56), (0.0, 1.58, -0.36))
    st.add_box("dark_titanium", (2.82, 0.22, 0.64), (0.0, 2.98, -0.36))
    st.add_quad_panel("plaque_ancient_aux7", 0.52, 0.52, (0.72, 2.28, -0.07))
    # Bolted lower & upper titanium slide-bolt guide rails on bulkhead face (`z = -0.08..+0.08`)
    st.add_box("dark_titanium", (1.16, 0.06, 0.16), (0.14, 1.44, 0.0))
    st.add_box("dark_titanium", (1.16, 0.06, 0.14), (0.14, 1.84, -0.01))
    # Left recessed copper-and-alloy RC-1 voltaic cell receptacle w/ glowing cyan cell & strips
    st.add_cylinder("copper_ancient", 0.24, 0.24, 0.18, n_seg=6, axis="z", center=(-0.78, 1.46, -0.06))
    st.add_cylinder("cyan_strip_glow", 0.14, 0.14, 0.22, n_seg=6, axis="z", center=(-0.78, 1.46, -0.01))
    st.add_box("cyan_strip_glow", (0.06, 0.96, 0.04), (-0.78, 2.18, -0.07))
    st.add_sphere("saffron_wax", 0.06, center=(-0.44, 1.24, -0.07), scale_xyz=(1.0, 1.0, 0.4))
    # Right-front freestanding override handwheel pedestal at `(0.88, y=0.20..1.04, 0.48)`
    st.add_cylinder("dark_titanium", 0.20, 0.15, 0.84, n_seg=14, center=(0.88, 0.62, 0.48))
    st.add_cylinder("brass_burnished", 0.16, 0.16, 0.05, n_seg=18, center=(0.88, 1.03, 0.48))

    pv_wheel = MultiMatMeshBuilder("Mesh_OverrideHandwheel", mats)
    pv_wheel.add_cylinder("brass_burnished", 0.042, 0.042, 0.18, n_seg=12, center=(0.0, 0.07, 0.0))
    pv_wheel.add_annulus("brass_burnished", 0.30, 0.34, 0.12, 0.17, n_seg=22, axis="y")
    pv_wheel.add_cylinder("copper_ancient", 0.08, 0.08, 0.06, n_seg=14, center=(0.0, 0.145, 0.0))
    for k in range(6):
        a = k * TAU / 6.0
        pv_wheel.add_tube_between("dark_titanium", (math.cos(a) * 0.06, 0.145, math.sin(a) * 0.06), (math.cos(a) * 0.31, 0.145, math.sin(a) * 0.31), 0.018, 0.016, n_seg=8)

    pv_bolt = MultiMatMeshBuilder("Mesh_SlidingLockBolt", mats)
    pv_bolt.add_box("brass_burnished", (0.74, 0.05, 0.14), (0.0, 0.025, 0.0))
    pv_bolt.add_box("blast_door_alloy", (0.74, 0.20, 0.14), (0.0, 0.15, 0.06))
    pv_bolt.add_box("brass_burnished", (0.14, 0.24, 0.16), (-0.22, 0.15, 0.06))
    pv_bolt.add_box("cyan_strip_glow", (0.28, 0.06, 0.04), (0.12, 0.15, 0.13))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_WheelShaft", translation=(0.88, 1.05, 0.48), visual=pv_wheel),
            SceneNodeSpec(name="Pivot_CounterweightSlide", translation=(0.14, 1.47, 0.02), visual=pv_bolt),
            SceneNodeSpec(name="Socket_CyanGlow", translation=(-0.78, 1.46, 0.12)),
        ] + _op_children(sid, (0.36, 0.0, 1.32), (3.20, 3.12, 1.90))
    )))

    # --------------------------------------------------------------------------
    # 5. dlv_expedition_camp_map_brazier_rig
    #    `Pivot_TurretYaw` seated on brass sighting pillar +
    #    `Pivot_DraftShutter` hinged directly on front brazier rim bracket!
    # --------------------------------------------------------------------------
    sid = "dlv_expedition_camp_map_brazier_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("ruin_flagstone", (3.40, 0.16, 2.20), (0.0, 0.08, 0.0))
    for sx in (-1.28, 0.04):
        for sz in (-0.38, 0.38):
            st.add_cylinder("timber_delve", 0.055, 0.048, 0.74, n_seg=10, center=(sx, 0.53, sz))
    st.add_box("timber_delve", (1.52, 0.08, 0.96), (-0.62, 0.92, 0.0))
    st.add_box("saffron_cloth", (1.56, 0.03, 0.34), (-0.62, 0.965, 0.0))
    st.add_quad_panel("plaque_camp_blueprint", 1.12, 0.72, (-0.62, 0.985, 0.04), rot=rot_x(-math.pi * 0.5))
    for wx, wz in ((-1.12, 0.30), (-0.14, 0.30)):
        st.add_cylinder("lead_sheet", 0.05, 0.045, 0.04, n_seg=8, center=(wx, 0.99, wz))
    st.add_cylinder("brass_burnished", 0.075, 0.055, 0.24, n_seg=14, center=(-0.62, 1.08, -0.18))
    # Right: Forged bronze-and-lead tripod expedition brazier at `(0.96, y, -0.12)` + front hinge bracket at `(0.96, 1.14, 0.26)`!
    for i in range(3):
        a = i * TAU / 3.0 + math.pi / 2.0
        st.add_tube_between("bronze_cast", (0.96 + math.cos(a) * 0.42, 0.16, -0.12 + math.sin(a) * 0.42), (0.96 + math.cos(a) * 0.26, 0.96, -0.12 + math.sin(a) * 0.26), 0.032, 0.028, n_seg=8)
    st.add_lathe("lead_sheet", [(0.0, 0.0), (0.34, 0.06), (0.40, 0.24), (0.36, 0.28), (0.0, 0.16)], n_seg=18, offset=(0.96, 0.88, -0.12))
    st.add_box("bronze_cast", (0.38, 0.05, 0.08), (0.96, 1.14, 0.26))
    st.add_sphere("ember_glow", 0.28, center=(0.96, 1.12, -0.12), scale_xyz=(1.0, 0.42, 1.0))
    for wa in (-2.35, -1.57, -0.78):
        px, pz = 0.96 + math.cos(wa) * 0.68, -0.12 + math.sin(wa) * 0.68
        st.add_cylinder("timber_delve", 0.032, 0.028, 1.72, n_seg=10, center=(px, 1.02, pz))
        st.add_sphere("brass_burnished", 0.042, center=(px, 1.90, pz))
    st.add_lathe("saffron_cloth", [(0.66, 0.36), (0.66, 1.78)], n_seg=14, axis="y", theta0=math.pi * 0.72, theta1=math.pi * 1.28, offset=(0.96, 0.0, -0.12))

    pv_alidade = MultiMatMeshBuilder("Mesh_SightingAlidade", mats)
    pv_alidade.add_cylinder("brass_burnished", 0.052, 0.048, 0.08, n_seg=12, center=(0.0, 0.02, 0.0))
    pv_alidade.add_box("brass_burnished", (0.64, 0.028, 0.045), (0.0, 0.08, 0.0))
    for sx in (-0.28, 0.28):
        pv_alidade.add_box("brass_burnished", (0.02, 0.11, 0.04), (sx, 0.14, 0.0))
    pv_alidade.add_cylinder("lead_sheet", 0.024, 0.008, 0.07, n_seg=10, center=(0.24, 0.03, 0.0))

    pv_damper = MultiMatMeshBuilder("Mesh_BrazierDamper", mats)
    pv_damper.add_cylinder("bronze_cast", 0.022, 0.022, 0.38, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_damper.add_box("brass_burnished", (0.36, 0.22, 0.035), (0.0, -0.11, 0.02))
    pv_damper.add_box("lead_sheet", (0.26, 0.12, 0.042), (0.0, -0.11, 0.02))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_TurretYaw", translation=(-0.62, 1.20, -0.18), visual=pv_alidade),
            SceneNodeSpec(name="Pivot_DraftShutter", translation=(0.96, 1.14, 0.31), visual=pv_damper),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(0.96, 1.22, -0.12)),
        ] + _op_children(sid, (-0.42, 0.0, 1.36), (3.40, 1.98, 2.20))
    )))

    return out


# ==============================================================================
# 4. 6 GROUNDED RUIN DOOR, TRAP & MEGALITH SETPIECES
# ==============================================================================

def _setpiece_node(name: str, mb: MultiMatMeshBuilder, col_size: Tuple[float, float, float]) -> SceneNodeSpec:
    pts = np.vstack([np.vstack(v) for v in mb._pos.values()])
    min_y = float(pts[:, 1].min())
    assert abs(min_y) <= 1e-4, f"{name}: min_y={min_y:.5f} != 0"
    cx, cy, cz = col_size
    return SceneNodeSpec(
        name=name,
        visual=mb,
        children=[
            SceneNodeSpec(
                name=f"{name}-convcolonly",
                collider=build_convex_box_collider((cx, cy, cz), y0=0.0, cx=0.0, cz=0.0),
            )
        ],
    )


def _add_bulkhead_frame(mb: MultiMatMeshBuilder) -> None:
    """Shared cyclopean Ancient white-alloy & concrete blast-door portal frame (`min_y == 0.0000`)."""
    mb.add_box("concrete_ancient", (3.80, 0.22, 1.16), (0.0, 0.11, 0.0))
    for sx in (-1.48, 1.48):
        mb.add_box("concrete_ancient", (0.72, 3.04, 0.96), (sx, 1.74, 0.0))
        mb.add_box("ancient_white", (0.48, 2.96, 1.04), (sx, 1.70, 0.0))
        mb.add_box("copper_ancient", (0.52, 0.14, 1.08), (sx, 2.68, 0.0))
    mb.add_box("concrete_ancient", (3.84, 0.44, 1.06), (0.0, 3.32, 0.0))
    mb.add_box("dark_titanium", (2.96, 0.24, 1.12), (0.0, 3.12, 0.0))


def build_all_6_setpieces(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    out: List[SceneNodeSpec] = []

    # 1. Ruin_AncientDoorSealed
    nm = "Ruin_AncientDoorSealed"
    mb = MultiMatMeshBuilder(nm, mats)
    _add_bulkhead_frame(mb)
    # Tightly interlocked twin white-alloy blast leaves + central titanium dogging wheel
    for sx in (-0.56, 0.56):
        mb.add_box("blast_door_alloy", (1.10, 2.78, 0.42), (sx, 1.61, 0.0))
        mb.add_box("ancient_white", (0.92, 2.46, 0.48), (sx, 1.61, 0.0))
    mb.add_box("dark_titanium", (0.14, 2.78, 0.52), (0.0, 1.61, 0.0))
    mb.add_annulus("dark_titanium", 0.28, 0.36, 0.26, 0.34, n_seg=22, axis="z", offset=(0.0, 1.62, 0.0))
    mb.add_cylinder("copper_ancient", 0.10, 0.10, 0.14, n_seg=14, axis="z", center=(0.0, 1.62, 0.28))
    for k in range(6):
        ang_w = k * TAU / 6.0
        mb.add_tube_between("ancient_white", (math.cos(ang_w) * 0.08, 1.62 + math.sin(ang_w) * 0.08, 0.30), (math.cos(ang_w) * 0.31, 1.62 + math.sin(ang_w) * 0.31, 0.30), 0.018, 0.016, n_seg=8)
    # Pre-Cataclysm SEC-04 stencil plate + crossed saffron Order quarantine ribbons & 3 lead seals
    mb.add_quad_panel("plaque_ancient_sec04", 0.68, 0.68, (-0.62, 2.22, 0.25))
    mb.add_quad_panel("plaque_historian_seal", 0.48, 0.48, (0.62, 2.22, 0.25))
    mb.add_tube_between("saffron_cloth", (-1.12, 0.76, 0.27), (1.12, 2.42, 0.27), 0.042, 0.042, n_seg=8)
    mb.add_tube_between("saffron_cloth", (-1.12, 2.42, 0.28), (1.12, 0.76, 0.28), 0.042, 0.042, n_seg=8)
    for lx, ly in ((0.0, 1.59), (-0.88, 0.94), (0.88, 0.94)):
        mb.add_cylinder("lead_sheet", 0.11, 0.10, 0.05, n_seg=16, axis="z", center=(lx, ly, 0.31))
        mb.add_sphere("saffron_wax", 0.065, center=(lx, ly, 0.33), scale_xyz=(1.0, 1.0, 0.4))
    out.append(_setpiece_node(nm, mb, (3.84, 3.54, 1.16)))

    # 2. Ruin_AncientDoorJammed
    nm = "Ruin_AncientDoorJammed"
    mb = MultiMatMeshBuilder(nm, mats)
    _add_bulkhead_frame(mb)
    # Deep pitch-dark ruin recess behind the parted blast leaves
    mb.add_box("obsidian_void", (2.24, 2.78, 0.36), (0.0, 1.61, -0.32))
    # Left & right blast leaves pried apart leaving a ~0.68 m jagged delve gap
    mb.add_box("blast_door_alloy", (0.88, 2.76, 0.42), (-0.78, 1.60, 0.02))
    mb.add_box("blast_door_alloy", (0.88, 2.74, 0.42), (0.78, 1.60, -0.02), rot=rot_z(0.03))
    mb.add_quad_panel("plaque_ancient_aux7", 0.60, 0.60, (-0.78, 2.20, 0.24))
    # Buckled steel screw-jack wedged horizontally across the lower doorway gap
    mb.add_tube_between("steel_jack", (-0.36, 0.64, 0.12), (0.36, 0.72, 0.10), 0.058, 0.058, n_seg=12)
    mb.add_cylinder("brass_burnished", 0.095, 0.095, 0.22, n_seg=12, axis="x", center=(0.0, 0.68, 0.11))
    # Heavy brass-shod timber shore braced diagonally from front floor threshold into right leaf jamb
    mb.add_box("concrete_ancient", (0.48, 0.18, 0.48), (0.18, 0.09, 0.68))
    mb.add_tube_between("timber_delve", (0.18, 0.18, 0.66), (0.34, 1.98, 0.08), 0.085, 0.075, n_seg=10)
    mb.add_cylinder("rust_salvage", 0.095, 0.095, 0.14, n_seg=10, center=(0.34, 1.98, 0.08))
    out.append(_setpiece_node(nm, mb, (3.84, 3.54, 1.84)))

    # 3. Ruin_AncientDoorPoweredCyan
    nm = "Ruin_AncientDoorPoweredCyan"
    mb = MultiMatMeshBuilder(nm, mats)
    _add_bulkhead_frame(mb)
    for sx in (-0.56, 0.56):
        mb.add_box("blast_door_alloy", (1.10, 2.78, 0.42), (sx, 1.61, 0.0))
        mb.add_box("ancient_white", (0.92, 2.46, 0.48), (sx, 1.61, 0.0))
        # Active vertical glowing cyan status strips on pilasters & door leaves
        mb.add_box("cyan_strip_glow", (0.06, 2.38, 0.05), (sx * 2.48, 1.64, 0.52))
        mb.add_box("cyan_strip_glow", (0.34, 0.07, 0.05), (sx * 0.72, 1.64, 0.25))
    # Lintel glowing cyan header bar & active side-wall RC-1 cell socket at x = +1.48
    mb.add_box("cyan_strip_glow", (2.36, 0.08, 0.06), (0.0, 3.12, 0.56))
    mb.add_box("dark_titanium", (0.42, 0.58, 0.26), (1.48, 1.38, 0.58))
    mb.add_cylinder("copper_ancient", 0.14, 0.14, 0.16, n_seg=6, axis="z", center=(1.48, 1.38, 0.70))
    mb.add_cylinder("cyan_strip_glow", 0.095, 0.095, 0.20, n_seg=6, axis="z", center=(1.48, 1.38, 0.74))
    mb.add_polyline_tube("copper_ancient", [(1.48, 1.68, 0.62), (1.48, 2.68, 0.56), (1.18, 3.12, 0.54)], 0.028, n_seg=8)
    mb.add_quad_panel("plaque_ancient_sec04", 0.58, 0.58, (-0.58, 2.28, 0.25))
    out.append(_setpiece_node(nm, mb, (3.84, 3.54, 1.68)))

    # 4. Ruin_TrapPressurePlateDartWall
    nm = "Ruin_TrapPressurePlateDartWall"
    mb = MultiMatMeshBuilder(nm, mats)
    # Corridor stone floor bed (min_y == 0.0000) + sunken dark-channel kerb + raised bronze-rimmed pressure flagstone
    mb.add_box("ruin_flagstone", (3.20, 0.14, 2.40), (0.0, 0.07, 0.0))
    mb.add_box("obsidian_void", (1.26, 0.04, 1.26), (0.0, 0.15, 0.26))
    mb.add_box("andesite_megalith", (1.10, 0.08, 1.10), (0.0, 0.18, 0.26))
    mb.add_box("bronze_cast", (1.14, 0.04, 1.14), (0.0, 0.17, 0.26))
    # Subtle red-ochre delver warning slash on adjacent flagstone corner
    mb.add_box("ochre_mark", (0.28, 0.015, 0.08), (-0.86, 0.145, 0.78), rot=rot_y(0.45))
    # Rear stepped carved stone dart-slit corridor wall module at z = -0.86
    mb.add_box("andesite_megalith", (3.00, 2.24, 0.56), (0.0, 1.26, -0.86))
    mb.add_box("concrete_ancient", (3.12, 0.22, 0.66), (0.0, 2.42, -0.86))
    # Two rows of 5 recessed dark firing slits w/ glinting bronze blow-dart tips
    for ry in (0.86, 1.54):
        for sx in (-1.04, -0.52, 0.0, 0.52, 1.04):
            mb.add_box("obsidian_void", (0.12, 0.22, 0.12), (sx, ry, -0.56))
            mb.add_cylinder("bronze_cast", 0.024, 0.004, 0.12, n_seg=8, axis="z", center=(sx, ry, -0.54))
    out.append(_setpiece_node(nm, mb, (3.20, 2.54, 2.40)))

    # 5. Ruin_TrapDormantAutoTurret
    nm = "Ruin_TrapDormantAutoTurret"
    mb = MultiMatMeshBuilder(nm, mats)
    # Octagonal anchored concrete & dark-titanium deck plinth (min_y == 0.0000)
    mb.add_cylinder("concrete_ancient", 1.06, 0.96, 0.20, n_seg=8, smooth=False, center=(0.0, 0.10, 0.0))
    mb.add_annulus("dark_titanium", 0.68, 0.88, 0.20, 0.34, n_seg=16, axis="y")
    mb.add_cylinder("scorched_titanium", 0.58, 0.52, 0.36, n_seg=18, center=(0.0, 0.52, 0.0))
    # Low-profile sloped pre-Cataclysm white-alloy rotary sentry casemate canted slightly downward in standby
    tilt = rot_x(0.14)
    mb.add_box("ancient_white", (0.98, 0.52, 1.08), (0.0, 0.98, -0.04), rot=tilt)
    mb.add_box("scorched_titanium", (1.04, 0.14, 0.86), (0.0, 1.24, -0.08), rot=tilt)
    mb.add_quad_panel("plaque_ancient_aux7", 0.38, 0.38, (-0.50, 0.98, -0.04), rot=rot_y(-math.pi * 0.5))
    # Twin rotary titanium cannon barrels + copper heat-sinks protruding +Z
    for sx in (-0.24, 0.24):
        mb.add_tube_between("dark_titanium", (sx, 0.94, 0.42), (sx, 0.84, 1.06), 0.055, 0.048, n_seg=12)
        mb.add_annulus("copper_ancient", 0.052, 0.078, 0.52, 0.68, n_seg=14, axis="z", offset=(sx, 0.91, 0.0))
    # Cracked amber optical sensor eye w/ dark fracture bars across lens
    mb.add_annulus("dark_titanium", 0.14, 0.20, 0.46, 0.54, n_seg=18, axis="z", offset=(0.0, 1.06, 0.0))
    mb.add_sphere("amber_sensor_glow", 0.14, center=(0.0, 1.06, 0.49), scale_xyz=(1.0, 1.0, 0.45))
    mb.add_tube_between("scorched_titanium", (-0.11, 1.14, 0.55), (0.09, 0.97, 0.55), 0.012, 0.010, n_seg=6)
    mb.add_tube_between("scorched_titanium", (-0.04, 1.03, 0.55), (0.12, 1.11, 0.55), 0.010, 0.008, n_seg=6)
    out.append(_setpiece_node(nm, mb, (2.16, 1.48, 2.24)))

    # 6. Ruin_TiguantinHalfBuriedMegalith
    nm = "Ruin_TiguantinHalfBuriedMegalith"
    mb = MultiMatMeshBuilder(nm, mats)
    # Grounded basalt & mossy lava-tube scree mound (min_y == 0.0000)
    mb.add_cylinder("basalt_cavern", 1.92, 1.76, 0.20, n_seg=14, smooth=False, center=(0.0, 0.10, 0.0))
    for rx_b, ry_b, rz_b, cx_b, cz_b, sd in (
        (1.38, 0.46, 0.96, -0.36, -0.18, 11),
        (1.18, 0.42, 0.88, 0.52, 0.14, 23),
        (0.84, 0.34, 0.72, -0.78, 0.48, 37),
        (0.76, 0.32, 0.68, 0.86, -0.44, 53),
    ):
        mb.add_rock_boulder("mossy_scree", (rx_b, ry_b, rz_b), 0.18, cx=cx_b, cz=cz_b, seed=sd)
    # Half-buried canted cyclopean stepped andesite Tiguantin trilithon lintel (0% English)
    cant = rot_z(0.16) @ rot_x(-0.06)
    for sx in (-0.88, 0.88):
        mb.add_box("andesite_megalith", (0.58, 1.96, 0.62), (sx, 1.18, -0.08), rot=cant)
    mb.add_box("andesite_megalith", (2.86, 0.48, 0.76), (0.04, 2.24, -0.10), rot=cant)
    mb.add_box("andesite_megalith", (2.28, 0.28, 0.62), (0.08, 2.58, -0.12), rot=cant)
    # Carved geometric spiral/step boss on lintel face (purely sculptural, 0% English)
    mb.add_annulus("brass_burnished", 0.16, 0.26, -0.02, 0.02, n_seg=8, axis="z", smooth=False, offset=(0.04, 2.24, 0.30), rot=cant)
    # Four Historian brass-capped ash survey stakes w/ taut saffron datum cord & lead plumb-bob
    stakes = [(-1.42, 0.92), (1.38, 0.88), (1.44, -0.86), (-1.38, -0.88)]
    for kx, kz in stakes:
        mb.add_cylinder("timber_delve", 0.036, 0.028, 0.96, n_seg=10, center=(kx, 0.64, kz))
        mb.add_cylinder("brass_burnished", 0.040, 0.040, 0.08, n_seg=12, center=(kx, 1.12, kz))
        mb.add_box("saffron_cloth", (0.18, 0.08, 0.02), (kx + 0.09, 1.02, kz))
    for i in range(4):
        x0, z0 = stakes[i]
        x1, z1 = stakes[(i + 1) % 4]
        mb.add_tube_between("saffron_cloth", (x0, 1.06, z0), (x1, 1.06, z1), 0.010, 0.010, n_seg=6)
    mb.add_tube_between("hemp_cable", (0.12, 2.02, 0.24), (0.12, 0.96, 0.24), 0.009, 0.009, n_seg=6)
    mb.add_cylinder("lead_sheet", 0.048, 0.010, 0.12, n_seg=10, center=(0.12, 0.90, 0.24))
    out.append(_setpiece_node(nm, mb, (3.84, 2.86, 2.80)))

    return out


# ==============================================================================
# 5. KINEMATIC 16-PHASE SELF-CLIPPING AUDIT (`hero_station_rig.gd` PARITY)
# ==============================================================================

def _classify_mode_py(nm: str) -> str:
    low = nm.lower()
    if low.startswith("pivot_stamp_"):
        return "cam_stamp"
    if low == "pivot_platenblock":
        return "platen_drop_y"
    if "flybar" in low:
        return "whip_bar_y"
    if "pullbar" in low or "capstanbar" in low:
        return "press_bar_y"
    if any(k in low for k in ("wheelshaft", "globe", "drawbarsweep", "crowngear", "brakedwheel", "caskshell", "corebarrel")):
        return "spin_y"
    if any(k in low for k in ("vernier", "escapementwheel", "escapementwaterwheel", "waterwheel", "cabledrum", "maindrum", "sheavepulley", "windlasscrank", "bleedvalve", "lynevalve")):
        return "spin_z"
    if "screwbarrel" in low:
        return "spin_y_local"
    if "spindle" in low or "platenscrew" in low:
        return "screw_press_y"
    if any(k in low for k in ("wheel", "camshaft", "flywheel", "drum", "pulley", "crank", "shutterwinch")):
        return "spin_x"
    if "chimestriker" in low:
        return "striker_z"
    if "striker" in low or "clapper" in low:
        return "striker_x"
    if "bellyoke" in low:
        return "bell_yoke_x"
    if "beamtilt" in low or "balancebeam" in low:
        return "lever_osc_z"
    if any(k in low for k in ("divercage", "bosunchair", "bucketrope", "counterweightblock", "pullrope")):
        return "hoist_y"
    if "panpivot" in low:
        return "scale_pan_y"
    if "recoil" in low:
        return "slide_z"
    if "counterweightslide" in low or "hourjack" in low or "riflingcarriage" in low:
        return "slide_x"
    if "fireboxdoor" in low or "peatfiredoor" in low:
        return "door_osc_y"
    if "draftshutter" in low:
        return "door_flap_out_x"
    if "azimuth" in low or "turretyaw" in low or "jib" in low:
        return "yaw_osc_y"
    if any(k in low for k in ("elevationtrunnion", "speculummirror", "sweepbeam", "cradlepitch")):
        return "lever_osc_x_tiny"
    return "lever_osc_x"


def audit_station_16_phases(sid: str, root: SceneNodeSpec) -> float:
    assert root.visual is not None
    static_pts = np.vstack([np.vstack(v) for v in root.visual._pos.values()])
    assert abs(float(static_pts[:, 1].min())) <= 1e-4, f"{sid}: static min_y={static_pts[:, 1].min():.5f} != 0"

    pivots = []
    for ch in root.children:
        if ch.name.startswith("Pivot_") and ch.visual is not None:
            pts = np.vstack([np.vstack(v) for v in ch.visual._pos.values()])
            pivots.append((ch.name, _classify_mode_py(ch.name), len(pivots), np.asarray(ch.translation, np.float32), pts))

    assert len(pivots) >= 2, f"{sid}: expected >= 2 animated Pivot_* nodes, got {len(pivots)}"

    def _sub(pts: np.ndarray, cap: int = 450) -> np.ndarray:
        return pts if len(pts) <= cap else pts[:: max(1, len(pts) // cap)]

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
            elif mode == "platen_drop_y":
                pos[1] -= (0.5 - 0.5 * math.cos(clock_sec * 2.4)) * 0.08
            elif mode == "press_bar_y":
                rmat = rot_y(math.sin(clock_sec * 2.4) * 0.48)
            elif mode == "screw_press_y":
                cyc = math.sin(clock_sec * 2.4)
                rmat = rot_y(cyc * 1.6)
                pos[1] -= max(0.0, cyc) * 0.07
            elif mode == "bell_yoke_x":
                rmat = rot_x(math.sin(clock_sec * 2.6) * 0.14)
            elif mode == "hoist_y":
                pos[1] += math.sin(clock_sec * 1.4 + idx * 0.5) * 0.14
            elif mode == "scale_pan_y":
                sgn = 1.0 if (idx % 2) == 0 else -1.0
                pos[1] += sgn * math.sin(clock_sec * 1.9) * 0.045
            elif mode == "slide_z":
                pos[2] += math.sin(ph * 1.5) * 0.09
            elif mode == "slide_x":
                pos[0] += math.sin(ph * 1.1) * 0.10
            elif mode == "door_flap_out_x":
                rmat = rot_x(-(0.5 - 0.5 * math.cos(ph)) * 0.06)
            elif mode == "yaw_osc_y":
                rmat = rot_y(math.sin(ph * 0.65) * 0.34)
            elif mode == "lever_osc_z":
                rmat = rot_z(math.sin(ph) * 0.14)
            elif mode == "lever_osc_x_tiny":
                rmat = rot_x(math.sin(ph) * 0.05)
            else:
                rmat = rot_x(math.sin(ph) * 0.20)

            wpts = (lpts @ rmat.T) + pos
            assert float(wpts[:, 1].min()) >= 0.02, f"{sid}/{nm}: dips near/below ground ({wpts[:, 1].min():.3f} m)"
            wsub = _sub(wpts, 350)
            clr_st = float(np.linalg.norm(wsub[:, None, :] - st_sub[None, :, :], axis=-1).min())
            if clr_st < 0.030:
                raise AssertionError(f"{sid}: {nm} clips static Base at phase {step_i} (min_dist={clr_st:.4f} m < 0.030 m)")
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
    print("=== Building Wave #6: 5 Ruins/Delve 1K-PBR Hero Stations + 6 Ruin Door/Trap/Megalith Setpieces ===")
    STATION_OUT_DIR.mkdir(parents=True, exist_ok=True)
    SETPIECE_OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    mats = build_materials()

    stations = build_all_5_stations(mats)
    assert [s[0] for s in stations] == EXPECTED_5_STATIONS
    for idx, (sid, root_spec) in enumerate(stations, 1):
        joint_gap, min_clr = audit_station_16_phases_connected(sid, root_spec)
        out_p = STATION_OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, sid, [root_spec], mats, "build_ruins_delve_stations_and_setpieces.py"
        )
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]} != 0"
        assert_glb_100pct_pbr(out_p)
        print(
            f"  [Station {idx}/5] {sid + '.glb':<46} | {tris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | gap={joint_gap*100:4.1f}cm | "
            f"min_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:6.1f} KB"
        )

    setpieces = build_all_6_setpieces(mats)
    assert [sp.name for sp in setpieces] == EXPECTED_6_SETPIECES
    sp_tris, sp_bytes, sp_stats = export_pbr_setpieces_glb(
        SETPIECE_OUT_GLB,
        "ruins_delve_setpieces_kit",
        setpieces,
        mats,
        "build_ruins_delve_stations_and_setpieces.py",
    )
    assert_glb_100pct_pbr(SETPIECE_OUT_GLB)
    for idx, (rname, rtris, bmin, bmax) in enumerate(sp_stats, 1):
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]} != 0"
        print(
            f"  [Setpiece {idx}/6] {rname:<40} | {rtris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f}"
        )
    print(
        f"[OK] Exported {SETPIECE_OUT_GLB.name}: 6 roots, {sp_tris} tris, {sp_bytes / (1024.0 * 1024.0):.2f} MB (100% 1K PBR)!"
    )


if __name__ == "__main__":
    main()
