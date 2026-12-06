#!/usr/bin/env python3
"""
godot/tools/build_pilgrimage_diplomacy_stations_and_setpieces.py
Deterministic 100%-1K-PBR Procedural Builder for Wave #7 — Pilgrimages & Diplomacy:

  A. 8 Multi-Node Animated Hero Stations (`godot/data/stations/pilgrimage_diplomacy/<sid>.glb`):
     1. dip_audience_petition_throne_dais_rig.glb
     2. dip_chancery_seal_press_brazier_rig.glb
     3. dip_witnessed_treaty_table_rig.glb
     4. dip_embassy_protecting_power_mast_rig.glb
     5. pil_tiered_votive_lamp_rack_rig.glb
     6. pil_passport_stamp_kiosk_rig.glb
     7. pil_reliquary_procession_litter_rig.glb
     8. pil_ys_amphitriton_truce_altar_rig.glb

  B. 6 Grounded Trailside Setpieces (`godot/data/props/world/pilgrimage_diplomacy_trailside_kit.glb`):
     1. Pilgrim_WaysideCisternRestShelter
     2. Pilgrim_XanaduCircuitChortenPillar
     3. Pilgrim_SafeConductTollPost
     4. Pilgrim_FestivalBannerPavilion
     5. Diplomacy_TierB_FondacoLimitStele
     6. Diplomacy_EnvoyParleyCampRing

HARD CANON & TECHNICAL INVARIANTS:
  - Strict file isolation: writes ONLY `godot/data/stations/pilgrimage_diplomacy/*.glb` and
    `godot/data/props/world/pilgrimage_diplomacy_trailside_kit.glb` (0 shared files touched).
  - 0% English prose anywhere on plaques, banners, passports, treaties, or steles (pure iconography,
    wax/amber/lead seals, and non-Latin script strokes only).
  - Grounded `min_y == 0.0000`, `Op_0` + `Anchor_Operator_0` + `Anchor_Player` markers,
    `<Root>-convcolonly` colliders, `>= 2` animated `Pivot_*` nodes per station, sibling decoupled
    `Pivot_PlatenBlock` vs `Pivot_PullBar`, 16-phase kinematic clearance (`min_clr >= 0.030 m`),
    and `assert_glb_100pct_pbr()` on every exported `.glb`.
"""
from __future__ import annotations

import math
import os
import sys
import time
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

from _trailside_pbr import (  # noqa: E402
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

from _station_joint_audit import audit_station_16_phases_connected  # noqa: E402

STATION_OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "pilgrimage_diplomacy"
SETPIECE_OUT_GLB = REPO_ROOT / "godot" / "data" / "props" / "world" / "pilgrimage_diplomacy_trailside_kit.glb"
CARRYABLE_LITTER_OUT_GLB = REPO_ROOT / "godot" / "data" / "characters" / "pieces" / "props" / "pil_reliquary_procession_litter.glb"

EXPECTED_8_STATIONS: List[str] = [
    "dip_audience_petition_throne_dais_rig",
    "dip_chancery_seal_press_brazier_rig",
    "dip_witnessed_treaty_table_rig",
    "dip_embassy_protecting_power_mast_rig",
    "pil_tiered_votive_lamp_rack_rig",
    "pil_passport_stamp_kiosk_rig",
    "pil_reliquary_procession_litter_rig",
    "pil_ys_amphitriton_truce_altar_rig",
]

EXPECTED_6_SETPIECES: List[str] = [
    "Pilgrim_WaysideCisternRestShelter",
    "Pilgrim_XanaduCircuitChortenPillar",
    "Pilgrim_SafeConductTollPost",
    "Pilgrim_FestivalBannerPavilion",
    "Diplomacy_TierB_FondacoLimitStele",
    "Diplomacy_EnvoyParleyCampRing",
]


# ==============================================================================
# 1. CANONICAL 1K EMBOSSED PLAQUE & BANNER PAINTERS (0% ENGLISH PROSE)
# ==============================================================================

def _paint_broken_wheel_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Xanadu Crimson-Lacquer & Gilt-Bronze 8-Spoke Broken Wheel shrine relief (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    lacquer = (146, 30, 26)
    gilt = (232, 186, 62)
    saffron = (224, 134, 32)
    ivory = (242, 236, 220)

    dc.rectangle([18, 18, S - 18, S - 18], fill=lacquer, outline=gilt, width=22)
    dh.rectangle([18, 18, S - 18, S - 18], outline=232, width=22)
    dc.rectangle([52, 52, S - 52, S - 52], outline=saffron, width=8)

    cx, cy = S // 2, S // 2
    # Outer lotus ring + 7/8ths Broken-Wheel rim (gap in upper-right sector)
    dc.arc([cx - 245, cy - 245, cx + 245, cy + 245], 38, 352, fill=gilt, width=28)
    dh.arc([cx - 245, cy - 245, cx + 245, cy + 245], 38, 352, fill=240, width=28)
    dc.arc([cx - 195, cy - 195, cx + 195, cy + 195], 42, 348, fill=ivory, width=10)

    for k in range(8):
        ang = math.radians(20.0 + k * 45.0)
        r_len = 112.0 if k == 0 else 238.0  # Broken 8th spoke!
        p1 = (cx + math.cos(ang) * 44.0, cy + math.sin(ang) * 44.0)
        p2 = (cx + math.cos(ang) * r_len, cy + math.sin(ang) * r_len)
        dc.line([p1, p2], fill=gilt, width=18)
        dh.line([p1, p2], fill=236, width=18)

    dc.ellipse([cx - 56, cy - 56, cx + 56, cy + 56], fill=gilt, outline=ivory, width=8)
    dh.ellipse([cx - 56, cy - 56, cx + 56, cy + 56], fill=244)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88
    met[:] = np.where(np.asarray(hm, np.float32) > 200.0, 0.88, met)
    rgh[:] = np.where(np.asarray(hm, np.float32) > 200.0, 0.22, 0.26)


def _paint_treaty_amber_seal_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Order-Witnessed / Amber-Seal Diplomatic Chancery Cartouche (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    indigo = (28, 44, 86)
    vellum = (238, 228, 204)
    gold = (226, 180, 62)
    wax_red = (182, 38, 30)
    amber = (224, 138, 28)
    ink = (42, 34, 30)

    dc.rectangle([16, 16, S - 16, S - 16], fill=indigo, outline=gold, width=22)
    dh.rectangle([16, 16, S - 16, S - 16], outline=232, width=22)
    dc.rectangle([76, 76, S - 76, S - 190], fill=vellum, outline=gold, width=10)
    dh.rectangle([76, 76, S - 76, S - 190], outline=212, width=10)

    # Two non-Latin chancery script columns with vertical/hooked reed-pen strokes
    for col_x0, col_x1 in ((116, S // 2 - 28), (S // 2 + 28, S - 116)):
        for row in range(8):
            yy = 122 + row * 56
            col_s = wax_red if row == 0 else ink
            dc.line([(col_x0, yy), (col_x1, yy)], fill=col_s, width=6)
            for xx in range(col_x0 + 14, col_x1 - 12, 34):
                dy = 14 if ((xx + row) % 2 == 0) else -14
                dc.line([(xx, yy), (xx + 10, yy + dy)], fill=col_s, width=5)
                dh.line([(xx, yy), (xx + 10, yy + dy)], fill=102, width=5)

    # Twin embossed Chancery Wax & Amber-Seal bulls at bottom
    for sx, col_b in ((S // 2 - 135, wax_red), (S // 2 + 135, amber)):
        sy = S - 108
        dc.line([(sx, S - 190), (sx, sy)], fill=gold, width=12)
        dc.ellipse([sx - 58, sy - 58, sx + 58, sy + 58], fill=col_b, outline=gold, width=10)
        dh.ellipse([sx - 58, sy - 58, sx + 58, sy + 58], fill=236)
        dc.ellipse([sx - 24, sy - 24, sx + 24, sy + 24], outline=vellum, width=6)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def _paint_truce_split_banner(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Split Saffron-and-White Protecting-Power Sanctuary Banner with Gold Truce Ring (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    saffron = (232, 148, 30)
    white = (244, 240, 230)
    gold = (224, 180, 58)
    indigo = (34, 52, 96)

    dc.rectangle([0, 0, S, S // 2], fill=saffron)
    dc.rectangle([0, S // 2, S, S], fill=white)
    dc.rectangle([18, 18, S - 18, S - 18], outline=gold, width=20)
    dh.rectangle([18, 18, S - 18, S - 18], outline=224, width=20)

    cx, cy = S // 2, S // 2
    dc.ellipse([cx - 190, cy - 190, cx + 190, cy + 190], outline=gold, width=24)
    dh.ellipse([cx - 190, cy - 190, cx + 190, cy + 190], outline=238, width=24)
    dc.ellipse([cx - 140, cy - 140, cx + 140, cy + 140], outline=indigo, width=10)
    # 8 symmetrical olive/lotus sanctuary leaves around center
    for i in range(8):
        a = i * TAU / 8.0
        px = cx + math.cos(a) * 96
        py = cy + math.sin(a) * 96
        dc.ellipse([px - 22, py - 22, px + 22, py + 22], fill=gold, outline=indigo, width=4)
        dh.ellipse([px - 22, py - 22, px + 22, py + 22], fill=232)
    dc.ellipse([cx - 38, cy - 38, cx + 38, cy + 38], fill=indigo, outline=gold, width=8)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.75


def _paint_five_faith_shield_board(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Carved Cedar & Brass Safe-Conduct Checkpoint 5-Faith Icon Shield Board (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    cedar = (98, 50, 30)
    brass = (224, 180, 64)
    crimson = (168, 38, 32)
    alabaster = (240, 236, 224)
    emerald = (38, 152, 98)
    obsidian = (30, 30, 36)
    saffron = (228, 146, 30)

    dc.rectangle([16, 16, S - 16, S - 16], fill=cedar, outline=brass, width=22)
    dh.rectangle([16, 16, S - 16, S - 16], outline=232, width=22)

    # 5 recessed brass roundels (3 upper + 2 lower) with pure geometric faith icons:
    # Broken Wheel, Double-Dark Eclipse, Singing Gjar Twin-Pipes, Dalab Solar Eye, Voth Ash-Sun
    centers = [
        (int(S * 0.24), int(S * 0.34), crimson, "wheel"),
        (int(S * 0.50), int(S * 0.28), obsidian, "eclipse"),
        (int(S * 0.76), int(S * 0.34), saffron, "pipes"),
        (int(S * 0.35), int(S * 0.70), emerald, "eye"),
        (int(S * 0.65), int(S * 0.70), obsidian, "sun"),
    ]
    for cx, cy, bg_c, kind in centers:
        dc.ellipse([cx - 102, cy - 102, cx + 102, cy + 102], fill=bg_c, outline=brass, width=14)
        dh.ellipse([cx - 102, cy - 102, cx + 102, cy + 102], outline=236, width=14)
        if kind == "wheel":
            dc.arc([cx - 64, cy - 64, cx + 64, cy + 64], 45, 350, fill=brass, width=10)
            for k in range(7):
                a = math.radians(55 + k * 45)
                dc.line([(cx, cy), (cx + math.cos(a) * 62, cy + math.sin(a) * 62)], fill=brass, width=7)
        elif kind == "eclipse":
            dc.ellipse([cx - 56, cy - 56, cx + 44, cy + 44], fill=alabaster)
            dc.ellipse([cx - 34, cy - 46, cx + 58, cy + 48], fill=obsidian, outline=brass, width=6)
        elif kind == "pipes":
            dc.rectangle([cx - 34, cy - 58, cx - 8, cy + 58], fill=brass)
            dc.rectangle([cx + 8, cy - 44, cx + 34, cy + 48], fill=brass)
        elif kind == "eye":
            dc.arc([cx - 68, cy - 42, cx + 68, cy + 42], 0, 360, fill=brass, width=8)
            dc.ellipse([cx - 24, cy - 28, cx + 24, cy + 28], fill=alabaster, outline=brass, width=6)
        elif kind == "sun":
            for k in range(8):
                a = k * TAU / 8.0
                dc.line([(cx, cy), (cx + math.cos(a) * 72, cy + math.sin(a) * 72)], fill=brass, width=8)
            dc.ellipse([cx - 32, cy - 32, cx + 32, cy + 32], fill=crimson, outline=brass, width=6)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.86
    met[:] = np.where(np.asarray(hm, np.float32) > 205.0, 0.85, met)


def _paint_fondaco_bilingual_stele(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Tier-B Merchant Fondaco Limit Stele: Bilingual Non-Latin Registers & Limit Glyph (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    basalt = (38, 42, 48)
    gilt = (224, 178, 62)
    chalk = (218, 214, 202)
    vermilion = (186, 48, 38)

    dc.rectangle([18, 18, S - 18, S - 18], fill=basalt, outline=gilt, width=20)
    dh.rectangle([18, 18, S - 18, S - 18], outline=228, width=20)

    # Top "no-go beyond fondaco quarter" barred-arch boundary emblem
    cx, cy = S // 2, int(S * 0.24)
    dc.ellipse([cx - 118, cy - 118, cx + 118, cy + 118], outline=vermilion, width=20)
    dh.ellipse([cx - 118, cy - 118, cx + 118, cy + 118], outline=236, width=20)
    dc.rectangle([cx - 58, cy - 52, cx + 58, cy + 62], outline=gilt, width=12)
    dc.line([(cx - 92, cy - 82), (cx + 92, cy + 82)], fill=vermilion, width=18)
    dh.line([(cx - 92, cy - 82), (cx + 92, cy + 82)], fill=240, width=18)

    # Register 1 (middle): Chiseled angular wedge/notch script lines (non-Latin)
    for r in range(4):
        yy = int(S * 0.46) + r * 48
        for k in range(9):
            wx = 110 + k * 92
            poly = [(wx - 18, yy - 12), (wx + 20, yy), (wx - 10, yy + 14)]
            dc.polygon(poly, fill=chalk)
            dh.polygon(poly, fill=84)

    dc.line([(84, int(S * 0.68)), (S - 84, int(S * 0.68))], fill=gilt, width=10)

    # Register 2 (bottom): Vertical hooked brush/seal script columns (non-Latin)
    for col in range(7):
        xx = 148 + col * 118
        dc.line([(xx, int(S * 0.73)), (xx, S - 76)], fill=gilt, width=8)
        dh.line([(xx, int(S * 0.73)), (xx, S - 76)], fill=90, width=8)
        for ry in range(int(S * 0.75), S - 88, 44):
            dc.arc([xx - 22, ry, xx + 22, ry + 28], 20, 210, fill=chalk, width=6)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88


def _paint_amphitriton_nacre_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Ys Quadrennial Amphitriton Tidal-Truce Nacre & Verdigris Scallop Emblem (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    verdigris = (64, 134, 118)
    nacre = (238, 246, 246)
    bronze = (206, 162, 74)
    deep_sea = (24, 68, 88)

    dc.rectangle([16, 16, S - 16, S - 16], fill=deep_sea, outline=bronze, width=22)
    dh.rectangle([16, 16, S - 16, S - 16], outline=232, width=22)
    cx, cy = S // 2, S // 2
    dc.ellipse([cx - 240, cy - 240, cx + 240, cy + 240], outline=verdigris, width=20)
    # 4 quadrennial tide-moon nodes + central 7-ribbed tridacna scallop
    for i in range(4):
        a = i * TAU / 4.0
        mx, my = cx + math.cos(a) * 240, cy + math.sin(a) * 240
        dc.ellipse([mx - 34, my - 34, mx + 34, my + 34], fill=nacre, outline=bronze, width=8)
        dh.ellipse([mx - 34, my - 34, mx + 34, my + 34], fill=236)
    for k in range(-3, 4):
        ang = math.radians(-90 + k * 22)
        dc.line([(cx, cy + 95), (cx + math.cos(ang) * 210, cy + 95 + math.sin(ang) * 210)], fill=nacre, width=22)
        dh.line([(cx, cy + 95), (cx + math.cos(ang) * 210, cy + 95 + math.sin(ang) * 210)], fill=232, width=22)
    dc.ellipse([cx - 42, cy + 55, cx + 42, cy + 125], fill=bronze)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


# ==============================================================================
# 2. SHARED 1024x1024 (1K) PBR MATERIAL PALETTE
# ==============================================================================

def build_materials() -> Dict[str, PBRMatSpec]:
    return {
        # --- Metals ---
        "gilt_bronze": PBRMatSpec("gilt_bronze", "metal.gold", tint=(0.92, 0.74, 0.28), keep=0.48, rough_bias=-0.16, metallic=0.95, tile_m=0.45, out_res=1024),
        "bronze_cast": PBRMatSpec("bronze_cast", "metal.bronze.cast", tint=(0.70, 0.52, 0.26), keep=0.55, rough_bias=-0.06, metallic=0.90, tile_m=0.55, out_res=1024),
        "bronze_mirror": PBRMatSpec("bronze_mirror", "metal.bronze", tint=(0.90, 0.74, 0.42), keep=0.42, rough_bias=-0.24, metallic=0.96, tile_m=0.50, out_res=1024),
        "bronze_verdigris": PBRMatSpec("bronze_verdigris", "metal.bronze.verdigris", tint=(0.42, 0.66, 0.56), keep=0.58, rough_bias=0.04, metallic=0.74, tile_m=0.55, out_res=1024),
        "brass_burnished": PBRMatSpec("brass_burnished", "metal.brass.burnished", tint=(0.86, 0.68, 0.28), keep=0.50, rough_bias=-0.12, metallic=0.93, tile_m=0.48, out_res=1024),
        "copper_hammered": PBRMatSpec("copper_hammered", "metal.copper.mantra", tint=(0.80, 0.44, 0.26), keep=0.52, rough_bias=-0.08, metallic=0.92, tile_m=0.50, out_res=1024),
        "paktong_silver": PBRMatSpec("paktong_silver", "metal.paktong.brushed", tint=(0.80, 0.84, 0.87), keep=0.52, rough_bias=-0.10, metallic=0.93, tile_m=0.50, out_res=1024),

        # --- Stones, Marbles, Plaster, Jade & Nacre ---
        "marble_white": PBRMatSpec("marble_white", "stone.marble.calacatta", tint=(0.94, 0.92, 0.88), keep=0.56, rough_bias=-0.12, metallic=0.0, tile_m=0.90, out_res=1024),
        "marble_black": PBRMatSpec("marble_black", "stone.marble.black", tint=(0.18, 0.20, 0.24), keep=0.55, rough_bias=-0.14, metallic=0.0, tile_m=0.85, out_res=1024),
        "pietra_lapis": PBRMatSpec("pietra_lapis", "stone.pietra-dura", tint=(0.20, 0.36, 0.72), keep=0.58, rough_bias=-0.14, metallic=0.04, tile_m=0.55, out_res=1024),
        "nephrite_jade": PBRMatSpec("nephrite_jade", "stone.nephrite", tint=(0.24, 0.52, 0.38), keep=0.54, rough_bias=-0.14, metallic=0.04, tile_m=0.50, out_res=1024),
        "basalt_dressed": PBRMatSpec("basalt_dressed", "stone.basalt.polished", tint=(0.24, 0.26, 0.30), keep=0.56, rough_bias=-0.04, metallic=0.0, tile_m=0.80, out_res=1024),
        "sandstone_ashlar": PBRMatSpec("sandstone_ashlar", "stone.sandstone.ashlar", tint=(0.82, 0.72, 0.56), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.90, out_res=1024),
        "coral_limestone": PBRMatSpec("coral_limestone", "rock.coral_stone_wall", tint=(0.86, 0.83, 0.75), keep=0.56, rough_bias=0.04, metallic=0.0, tile_m=0.85, out_res=1024),
        "whitewash_stucco": PBRMatSpec("whitewash_stucco", "plaster.white_stucco_02", tint=(0.95, 0.93, 0.89), keep=0.50, rough_bias=0.04, metallic=0.0, tile_m=0.85, out_res=1024),
        "kashi_turquoise": PBRMatSpec("kashi_turquoise", "tile.kashi.teal_relief", tint=(0.20, 0.66, 0.72), keep=0.58, rough_bias=-0.14, metallic=0.04, tile_m=0.55, out_res=1024),
        "nacre_tridacna": PBRMatSpec("nacre_tridacna", "shell.nacre.ys", tint=(0.90, 0.95, 0.95), keep=0.56, rough_bias=-0.18, metallic=0.18, tile_m=0.45, out_res=1024),

        # --- Woods, Lacquers, Textiles, Parchment, Wax & Florals ---
        "lacquer_crimson": PBRMatSpec("lacquer_crimson", "wood.lacquer.crimson", tint=(0.68, 0.14, 0.13), keep=0.48, rough_bias=-0.20, metallic=0.04, tile_m=0.60, out_res=1024),
        "cedar_carved": PBRMatSpec("cedar_carved", "wood.cedar.moorish", tint=(0.48, 0.26, 0.16), keep=0.58, rough_bias=0.0, metallic=0.0, tile_m=0.70, out_res=1024),
        "mahogany_dark": PBRMatSpec("mahogany_dark", "wood.mahogany", tint=(0.34, 0.16, 0.12), keep=0.56, rough_bias=-0.06, metallic=0.0, tile_m=0.65, out_res=1024),
        "silk_saffron": PBRMatSpec("silk_saffron", "cloth.silk", tint=(0.92, 0.60, 0.14), keep=0.46, rough_bias=-0.04, metallic=0.02, tile_m=0.50, out_res=1024),
        "silk_crimson": PBRMatSpec("silk_crimson", "cloth.silk", tint=(0.74, 0.16, 0.16), keep=0.46, rough_bias=-0.04, metallic=0.02, tile_m=0.50, out_res=1024),
        "silk_indigo": PBRMatSpec("silk_indigo", "cloth.silk", tint=(0.16, 0.26, 0.54), keep=0.46, rough_bias=-0.04, metallic=0.02, tile_m=0.50, out_res=1024),
        "silk_white": PBRMatSpec("silk_white", "cloth.silk", tint=(0.95, 0.93, 0.88), keep=0.46, rough_bias=-0.02, metallic=0.02, tile_m=0.50, out_res=1024),
        "velvet_royal": PBRMatSpec("velvet_royal", "cloth.velvet.cut", tint=(0.48, 0.12, 0.28), keep=0.50, rough_bias=0.08, metallic=0.0, tile_m=0.45, out_res=1024),
        "parchment_folio": PBRMatSpec("parchment_folio", "paper.parchment", tint=(0.92, 0.87, 0.75), keep=0.54, rough_bias=0.04, metallic=0.0, tile_m=0.45, out_res=1024),
        "wax_vermilion": PBRMatSpec("wax_vermilion", "wax.candle", tint=(0.78, 0.16, 0.12), keep=0.42, rough_bias=-0.12, metallic=0.02, tile_m=0.35, out_res=1024),
        "amber_translucent": PBRMatSpec("amber_translucent", "wax.candle", tint=(0.88, 0.54, 0.12), keep=0.38, rough_bias=-0.18, metallic=0.04, tile_m=0.35, out_res=1024, emissive_factor=[0.42, 0.22, 0.04]),
        "marigold_garland": PBRMatSpec("marigold_garland", "organic.flower.marigold_cluster", tint=(0.95, 0.58, 0.12), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.38, out_res=1024),
        "cord_braided": PBRMatSpec("cord_braided", "fibre.rope.twist", tint=(0.76, 0.62, 0.36), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.30, out_res=1024),

        # --- Emissives ---
        "ember_glow": PBRMatSpec("ember_glow", "ground.mushroom.glow", tint=(0.98, 0.52, 0.14), keep=0.35, rough_bias=0.02, metallic=0.0, tile_m=0.42, out_res=1024, emissive_factor=[1.75, 0.68, 0.16]),
        "votive_flame_glow": PBRMatSpec("votive_flame_glow", "ground.mushroom.glow", tint=(1.00, 0.78, 0.32), keep=0.30, rough_bias=-0.06, metallic=0.0, tile_m=0.35, out_res=1024, emissive_factor=[2.10, 1.38, 0.36]),
        "cyan_pearl_glow": PBRMatSpec("cyan_pearl_glow", "ground.mushroom.glow", tint=(0.30, 0.94, 0.90), keep=0.34, rough_bias=-0.08, metallic=0.0, tile_m=0.40, out_res=1024, emissive_factor=[0.36, 1.56, 1.48]),

        # --- Dedicated 1K Plaques & Banners (`wrap_repeat=False`, 0% English) ---
        "plaque_broken_wheel": PBRMatSpec("plaque_broken_wheel", "wood.lacquer.crimson", tint=(0.68, 0.14, 0.13), keep=0.20, rough_bias=-0.04, metallic=0.08, wrap_repeat=False, out_res=1024, painter=_paint_broken_wheel_plaque),
        "plaque_treaty_seal": PBRMatSpec("plaque_treaty_seal", "paper.parchment", tint=(0.90, 0.85, 0.74), keep=0.20, rough_bias=0.02, metallic=0.06, wrap_repeat=False, out_res=1024, painter=_paint_treaty_amber_seal_plaque),
        "banner_truce_split": PBRMatSpec("banner_truce_split", "cloth.silk", tint=(0.94, 0.88, 0.76), keep=0.22, rough_bias=0.02, metallic=0.04, wrap_repeat=False, out_res=1024, painter=_paint_truce_split_banner),
        "plaque_five_faith": PBRMatSpec("plaque_five_faith", "wood.cedar.moorish", tint=(0.46, 0.25, 0.15), keep=0.22, rough_bias=0.02, metallic=0.08, wrap_repeat=False, out_res=1024, painter=_paint_five_faith_shield_board),
        "plaque_fondaco_stele": PBRMatSpec("plaque_fondaco_stele", "stone.basalt.polished", tint=(0.22, 0.24, 0.28), keep=0.22, rough_bias=-0.04, metallic=0.06, wrap_repeat=False, out_res=1024, painter=_paint_fondaco_bilingual_stele),
        "plaque_amphitriton": PBRMatSpec("plaque_amphitriton", "shell.nacre.ys", tint=(0.88, 0.94, 0.94), keep=0.22, rough_bias=-0.08, metallic=0.18, wrap_repeat=False, out_res=1024, painter=_paint_amphitriton_nacre_plaque),
    }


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
# 3. 8 ANIMATED HERO STATIONS (`godot/data/stations/pilgrimage_diplomacy/*.glb`)
# ==============================================================================

def _add_reliquary_palanquin_superstructure(mb: MultiMatMeshBuilder, include_static_door_and_thuribles: bool = False) -> None:
    """Shared gilded 4-pole reliquary shrine palanquin superstructure (`y_pole_center = 0.79`).
    Used both by `pil_reliquary_procession_litter_rig` (resting on removable trestles) and by the
    standalone carryable prop `pil_reliquary_procession_litter.glb` (picked up off its supports!).
    """
    # Four gilded-ferrule cedar carrying poles (`z = -0.62, -0.38, +0.38, +0.62`, `x = -1.68..+1.68, y = 0.79`)
    for pz in (-0.62, -0.38, 0.38, 0.62):
        mb.add_cylinder("cedar_carved", 0.044, 0.044, 3.36, n_seg=12, axis="x", center=(0.0, 0.79, pz))
        for px_e in (-1.68, 1.68):
            mb.add_sphere("gilt_bronze", 0.058, center=(px_e, 0.79, pz))
    # Three transverse carved crimson-lacquer cross-yokes bolting all 4 poles into the lotus shrine base!
    for yx in (-0.64, 0.0, 0.64):
        mb.add_box("lacquer_crimson", (0.10, 0.08, 1.34), (yx, 0.83, 0.0))
    # Stepped lotus palanquin platform (`y = 0.84..0.98`)
    mb.add_box("gilt_bronze", (1.48, 0.14, 1.38), (0.0, 0.91, -0.04))
    # Four turned crimson-lacquer & gilt-bronze corner colonnettes (`sx = +-0.50, sz = -0.44, +0.36`) sealing all 4 corners!
    for sx in (-0.50, 0.50):
        for sz in (-0.44, 0.36):
            mb.add_cylinder("lacquer_crimson", 0.068, 0.064, 1.20, n_seg=14, center=(sx, 1.58, sz))
            mb.add_cylinder("gilt_bronze", 0.082, 0.082, 0.06, n_seg=14, center=(sx, 1.01, sz))
            mb.add_cylinder("gilt_bronze", 0.082, 0.082, 0.06, n_seg=14, center=(sx, 2.14, sz))
    # Rear & side crimson-lacquer tabernacle walls framed cleanly into the 4 corner colonnettes + front lintel
    mb.add_box("lacquer_crimson", (1.02, 1.18, 0.10), (0.0, 1.57, -0.44))
    for sx in (-0.50, 0.50):
        mb.add_box("lacquer_crimson", (0.10, 1.18, 0.80), (sx, 1.57, -0.04))
    mb.add_box("gilt_bronze", (0.96, 0.14, 0.10), (0.0, 2.09, 0.36))
    # Front-right brass hinge knuckles at `(0.44, 1.30/1.82, 0.40)` for the reliquary door
    for hy_k in (1.30, 1.82):
        mb.add_cylinder("gilt_bronze", 0.024, 0.024, 0.08, n_seg=10, center=(0.44, hy_k, 0.40))
    # Sacred relic monstrance inside shrine chamber + Broken-Wheel rear backing + tiered stupa spire (`y = 2.16..3.28`)
    mb.add_lathe("gilt_bronze", [(0.16, 0.0), (0.06, 0.16), (0.18, 0.34), (0.04, 0.52)], n_seg=16, offset=(0.0, 1.02, -0.06))
    mb.add_sphere("votive_flame_glow", 0.12, center=(0.0, 1.38, -0.06))
    mb.add_quad_panel("plaque_broken_wheel", 0.62, 0.62, (0.0, 1.58, -0.37))
    mb.add_box("gilt_bronze", (1.58, 0.14, 1.48), (0.0, 2.23, -0.04))
    mb.add_lathe("gilt_bronze", [(0.72, 0.0), (0.48, 0.34), (0.18, 0.68), (0.05, 0.92), (0.0, 0.98)], n_seg=8, smooth_radial=False, offset=(0.0, 2.30, -0.04))
    # Four upturned gilded lotus/dragon eaves outrigger brackets at all 4 roof corners!
    for sx in (-1.0, 1.0):
        # Front eaves outriggers projecting from `(+-0.72, 2.23, +0.62)` to `(+-0.98, 2.26, +0.66)` w/ suspension ring
        mb.add_polyline_taper("gilt_bronze", [(sx * 0.68, 2.22, 0.58), (sx * 0.86, 2.24, 0.63), (sx * 0.98, 2.28, 0.66)], 0.042, 0.024, n_seg=8)
        mb.add_torus("gilt_bronze", 0.032, 0.010, n_maj=12, n_min=6, axis="z", offset=(sx * 0.98, 2.23, 0.66))
        # Rear eaves outriggers projecting from `(+-0.68, 2.22, -0.66)` to `(+-0.94, 2.28, -0.74)` w/ crimson silk tassels
        mb.add_polyline_taper("gilt_bronze", [(sx * 0.68, 2.22, -0.66), (sx * 0.84, 2.24, -0.71), (sx * 0.94, 2.28, -0.74)], 0.042, 0.024, n_seg=8)
        mb.add_tube_between("gilt_bronze", (sx * 0.94, 2.26, -0.74), (sx * 0.94, 2.02, -0.74), 0.010, 0.010, n_seg=6)
        mb.add_cylinder("silk_crimson", 0.042, 0.024, 0.18, n_seg=10, center=(sx * 0.94, 1.94, -0.74))

    if include_static_door_and_thuribles:
        for sx in (-0.98, 0.98):
            mb.add_tube_between("gilt_bronze", (sx, 2.22, 0.66), (sx, 1.88, 0.66), 0.012, 0.012, n_seg=8)
            mb.add_lathe("copper_hammered", [(0.0, -0.14), (0.12, -0.06), (0.14, 0.02), (0.06, 0.08), (0.0, 0.10)], n_seg=16, offset=(sx, 1.82, 0.66))
            mb.add_sphere("ember_glow", 0.06, center=(sx, 1.84, 0.66))
        mb.add_cylinder("gilt_bronze", 0.020, 0.020, 0.92, n_seg=10, center=(0.44, 1.56, 0.40))
        mb.add_box("gilt_bronze", (0.86, 0.96, 0.04), (0.0, 1.56, 0.40))
        mb.add_box("nephrite_jade", (0.56, 0.68, 0.05), (0.0, 1.56, 0.40))


def build_carryable_reliquary_litter_prop(mats: Dict[str, PBRMatSpec]) -> SceneNodeSpec:
    """Standalone carryable 4-pole reliquary litter (`pil_reliquary_procession_litter.glb`),
    free of floor slab & resting trestles so bearers/players can lift it off its supports!
    Origin `(0, 0, 0)` is centered on the front-right inner carrying-pole grip `(0.98, 0.79, 0.38)`
    when carried in hand, while `ItemCatalog` auto-grounds `min_y -> 0` when placed in the world.
    """
    mb = MultiMatMeshBuilder("pil_reliquary_procession_litter", mats)
    _add_reliquary_palanquin_superstructure(mb, include_static_door_and_thuribles=True)
    # Shift so the pole bottom sits cleanly at `y = 0.0` (`dy = -(0.79 - 0.044) = -0.746`) centered at `x = 0, z = 0`!
    all_pts = np.vstack([np.vstack(v) for v in mb._pos.values()])
    min_y = float(all_pts[:, 1].min())
    for mk in mb._pos:
        for arr in mb._pos[mk]:
            arr[:, 1] -= min_y
    return SceneNodeSpec(name="pil_reliquary_procession_litter", visual=mb)


def build_all_8_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec]]:
    out: List[Tuple[str, SceneNodeSpec]] = []

    # --------------------------------------------------------------------------
    # 1. dip_audience_petition_throne_dais_rig
    #    Stepped marble-and-lacquer legation dais w/ canopy;
    #    `Pivot_DraftShutter` gilded privacy screen on lacquer hinge post +
    #    `Pivot_ChimeStriker` bronze protocol gong striker hung from cantilever hook!
    # --------------------------------------------------------------------------
    sid = "dip_audience_petition_throne_dais_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("marble_white", (3.60, 0.16, 2.50), (0.0, 0.08, 0.0))
    st.add_box("marble_black", (3.12, 0.14, 2.08), (0.0, 0.23, -0.12))
    st.add_box("marble_white", (2.64, 0.14, 1.68), (0.0, 0.37, -0.22))
    st.add_box("lacquer_crimson", (0.96, 0.42, 0.68), (0.0, 0.65, -0.52))
    st.add_box("velvet_royal", (0.82, 0.10, 0.58), (0.0, 0.89, -0.50))
    st.add_box("lacquer_crimson", (0.98, 1.18, 0.12), (0.0, 1.24, -0.82))
    st.add_box("gilt_bronze", (1.08, 0.12, 0.16), (0.0, 1.86, -0.82))
    for sx in (-0.44, 0.44):
        st.add_box("lacquer_crimson", (0.10, 0.32, 0.64), (sx, 0.98, -0.50))
    for sx in (-1.38, 1.38):
        for sz in (-0.98, 0.92):
            st.add_cylinder("lacquer_crimson", 0.075, 0.068, 2.58, n_seg=14, center=(sx, 1.45, sz))
            st.add_annulus("gilt_bronze", 0.07, 0.11, -0.04, 0.04, n_seg=16, axis="y", offset=(sx, 2.68, sz))
    st.add_box("lacquer_crimson", (2.98, 0.16, 2.12), (0.0, 2.82, -0.03))
    st.add_lathe("silk_crimson", [(1.62, 0.0), (1.12, 0.28), (0.24, 0.46), (0.0, 0.50)], n_seg=4, smooth_radial=False, rot=rot_y(math.pi / 4.0), offset=(0.0, 2.90, -0.03))
    st.add_quad_panel("plaque_treaty_seal", 0.68, 0.68, (0.0, 2.26, -0.96))
    # Left screen-support frame (`x = -1.24, -0.40, z = 0.42`) & top rail (`y = 2.04`) supporting `Pivot_DraftShutter`!
    for sx_s in (-1.24, -0.40):
        st.add_cylinder("lacquer_crimson", 0.038, 0.034, 1.66, n_seg=10, center=(sx_s, 1.25, 0.42))
    st.add_box("gilt_bronze", (0.92, 0.06, 0.07), (-0.82, 2.05, 0.42))
    # Right-side bronze protocol gong stand (`x = 0.96, z = 0.22`) + forward striker hook arm to `(0.96, 1.64, 0.48)`!
    for gx in (0.68, 1.24):
        st.add_cylinder("mahogany_dark", 0.038, 0.034, 1.42, n_seg=10, center=(gx, 1.08, 0.22))
    st.add_box("gilt_bronze", (0.72, 0.08, 0.10), (0.96, 1.82, 0.22))
    st.add_tube_between("gilt_bronze", (0.96, 1.80, 0.24), (0.96, 1.65, 0.48), 0.022, 0.018, n_seg=8)
    for gc_x in (0.84, 1.08):
        st.add_tube_between("cord_braided", (gc_x, 1.78, 0.22), (gc_x, 1.48, 0.22), 0.010, 0.010, n_seg=6)
    st.add_cylinder("bronze_mirror", 0.26, 0.26, 0.05, n_seg=24, axis="z", center=(0.96, 1.26, 0.22))
    st.add_sphere("gilt_bronze", 0.07, center=(0.96, 1.26, 0.25), scale_xyz=(1.0, 1.0, 0.45))

    pv_screen = MultiMatMeshBuilder("Mesh_PrivacyScreen", mats)
    pv_screen.add_cylinder("gilt_bronze", 0.022, 0.022, 0.76, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_screen.add_box("gilt_bronze", (0.72, 0.86, 0.04), (0.0, -0.44, 0.02))
    pv_screen.add_box("silk_saffron", (0.58, 0.72, 0.045), (0.0, -0.44, 0.02))

    pv_striker = MultiMatMeshBuilder("Mesh_ProtocolStriker", mats)
    pv_striker.add_torus("gilt_bronze", 0.026, 0.009, n_maj=10, n_min=5, axis="x", offset=(0.0, 0.0, 0.0))
    pv_striker.add_cylinder("cord_braided", 0.014, 0.014, 0.34, n_seg=8, center=(0.0, -0.17, 0.0))
    pv_striker.add_cylinder("mahogany_dark", 0.024, 0.024, 0.16, n_seg=10, axis="z", center=(0.0, -0.36, -0.02))
    pv_striker.add_sphere("silk_crimson", 0.052, center=(0.0, -0.36, -0.09))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_DraftShutter", translation=(-0.82, 2.02, 0.45), visual=pv_screen),
            SceneNodeSpec(name="Pivot_ChimeStriker", translation=(0.96, 1.62, 0.48), visual=pv_striker),
            SceneNodeSpec(name="Socket_WarmUplight", translation=(0.0, 1.65, -0.40)),
        ] + _op_children(sid, (0.0, 0.0, 1.56), (3.60, 3.42, 2.50))
    )))

    # --------------------------------------------------------------------------
    # 2. dip_chancery_seal_press_brazier_rig
    #    `Pivot_PlatenBlock` w/ guide screw through bronze press bridge +
    #    sibling `Pivot_PullBar` seated flush on top of press bridge boss!
    # --------------------------------------------------------------------------
    sid = "dip_chancery_seal_press_brazier_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("marble_black", (2.60, 0.14, 1.56), (0.0, 0.07, 0.0))
    for sx in (-1.04, 1.04):
        for sz in (-0.54, 0.54):
            st.add_box("cedar_carved", (0.14, 0.70, 0.14), (sx, 0.49, sz))
    st.add_box("cedar_carved", (2.36, 0.10, 1.32), (0.0, 0.88, 0.0))
    st.add_box("pietra_lapis", (2.12, 0.02, 1.08), (0.0, 0.94, 0.0))
    st.add_quad_panel("plaque_treaty_seal", 0.56, 0.56, (0.0, 0.52, 0.55))
    st.add_lathe("bronze_cast", [(0.24, 0.0), (0.18, 0.14), (0.30, 0.28), (0.32, 0.36), (0.26, 0.36), (0.0, 0.22)], n_seg=18, offset=(0.66, 0.95, 0.0))
    st.add_sphere("ember_glow", 0.21, center=(0.66, 1.29, 0.0), scale_xyz=(1.0, 0.42, 1.0))
    st.add_cylinder("copper_hammered", 0.09, 0.10, 0.10, n_seg=14, center=(0.66, 1.38, 0.0))
    st.add_cylinder("wax_vermilion", 0.075, 0.075, 0.03, n_seg=12, center=(0.66, 1.43, 0.0))
    for px in (-0.78, 0.06):
        st.add_box("bronze_cast", (0.11, 0.96, 0.16), (px, 1.43, -0.06))
    st.add_box("bronze_cast", (0.98, 0.13, 0.22), (-0.36, 1.96, -0.06))
    st.add_cylinder("gilt_bronze", 0.082, 0.082, 0.18, n_seg=16, center=(-0.36, 1.98, -0.06))
    st.add_box("parchment_folio", (0.48, 0.025, 0.38), (-0.36, 0.965, 0.02))
    st.add_cylinder("wax_vermilion", 0.055, 0.055, 0.02, n_seg=14, center=(-0.36, 0.985, -0.06))

    pv_platen = MultiMatMeshBuilder("Mesh_BullPlaten", mats)
    pv_platen.add_box("gilt_bronze", (0.36, 0.10, 0.26), (0.0, 0.0, 0.0))
    pv_platen.add_cylinder("paktong_silver", 0.034, 0.034, 0.64, n_seg=12, center=(0.0, 0.36, 0.0))

    pv_bar = MultiMatMeshBuilder("Mesh_ChanceryPullBar", mats)
    pv_bar.add_cylinder("gilt_bronze", 0.075, 0.075, 0.08, n_seg=16, center=(0.0, 0.0, 0.0))
    pv_bar.add_tube_between("paktong_silver", (0.0, 0.02, 0.05), (0.0, 0.03, 0.58), 0.026, 0.024, n_seg=10)
    pv_bar.add_sphere("mahogany_dark", 0.048, center=(0.0, 0.03, 0.61))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_PlatenBlock", translation=(-0.36, 1.32, -0.06), visual=pv_platen),
            SceneNodeSpec(name="Pivot_PullBar", translation=(-0.36, 2.09, -0.06), visual=pv_bar),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(0.66, 1.48, 0.0)),
        ] + _op_children(sid, (-0.18, 0.0, 1.18), (2.60, 2.38, 1.56))
    )))

    # --------------------------------------------------------------------------
    # 3. dip_witnessed_treaty_table_rig
    #    `Pivot_CrownGear` carousel seated on tabletop spindle boss +
    #    `Pivot_BalanceBeam` bullion scale hung on paktong swan-neck bracket!
    # --------------------------------------------------------------------------
    sid = "dip_witnessed_treaty_table_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("marble_white", 1.62, 1.52, 0.14, n_seg=6, smooth=False, center=(0.0, 0.07, 0.0))
    for k in range(3):
        ang = k * TAU / 3.0 + math.pi / 6.0
        st.add_cylinder("mahogany_dark", 0.13, 0.11, 0.68, n_seg=12, center=(math.cos(ang) * 0.82, 0.48, math.sin(ang) * 0.82))
        st.add_box("parchment_folio", (0.44, 0.02, 0.32), (math.cos(ang) * 0.78, 0.915, math.sin(ang) * 0.78), rot=rot_y(-ang))
    st.add_cylinder("mahogany_dark", 1.32, 1.32, 0.10, n_seg=3, smooth=False, center=(0.0, 0.85, 0.0))
    st.add_cylinder("pietra_lapis", 1.12, 1.12, 0.02, n_seg=6, smooth=False, center=(0.0, 0.905, 0.0))
    st.add_cylinder("gilt_bronze", 0.11, 0.12, 0.03, n_seg=18, center=(0.0, 0.925, 0.12))
    st.add_box("cedar_carved", (0.58, 0.36, 0.24), (0.0, 1.08, -0.78))
    st.add_quad_panel("plaque_treaty_seal", 0.48, 0.48, (0.0, 1.08, -0.65))
    # Indemnity scale pillar (`x = 0.78, z = -0.24, y = 0.90..1.80`) + paktong swan-neck arm to `(0.78, 1.78, -0.02)`!
    st.add_cylinder("paktong_silver", 0.048, 0.038, 0.90, n_seg=12, center=(0.78, 1.35, -0.24))
    st.add_box("paktong_silver", (0.07, 0.07, 0.26), (0.78, 1.78, -0.13))

    pv_carousel = MultiMatMeshBuilder("Mesh_MultiSealCarousel", mats)
    pv_carousel.add_cylinder("paktong_silver", 0.055, 0.055, 0.06, n_seg=14, center=(0.0, 0.0, 0.0))
    pv_carousel.add_cylinder("gilt_bronze", 0.30, 0.32, 0.05, n_seg=24, center=(0.0, 0.04, 0.0))
    pv_carousel.add_cylinder("nephrite_jade", 0.08, 0.05, 0.20, n_seg=16, center=(0.0, 0.16, 0.0))
    for k in range(5):
        ang = k * TAU / 5.0
        sx, sz = math.cos(ang) * 0.21, math.sin(ang) * 0.21
        pv_carousel.add_cylinder("wax_vermilion" if k % 2 == 0 else "amber_translucent", 0.045, 0.042, 0.06, n_seg=12, center=(sx, 0.095, sz))
        pv_carousel.add_cylinder("paktong_silver", 0.022, 0.016, 0.09, n_seg=10, center=(sx, 0.15, sz))

    pv_scale = MultiMatMeshBuilder("Mesh_BullionScaleBeam", mats)
    pv_scale.add_cylinder("paktong_silver", 0.022, 0.022, 0.10, n_seg=10, axis="z", center=(0.0, 0.0, -0.03))
    pv_scale.add_box("gilt_bronze", (0.64, 0.045, 0.045), (0.0, 0.0, 0.0))
    pv_scale.add_cylinder("paktong_silver", 0.028, 0.008, 0.16, n_seg=10, center=(0.0, 0.10, 0.0))
    for sx in (-0.28, 0.28):
        pv_scale.add_tube_between("paktong_silver", (sx, -0.02, 0.0), (sx, -0.32, 0.0), 0.010, 0.010, n_seg=8)
        pv_scale.add_cylinder("brass_burnished", 0.11, 0.09, 0.03, n_seg=16, center=(sx, -0.34, 0.0))
        pv_scale.add_box("gilt_bronze", (0.09, 0.035, 0.05), (sx, -0.31, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_CrownGear", translation=(0.0, 0.95, 0.12), visual=pv_carousel),
            SceneNodeSpec(name="Pivot_BalanceBeam", translation=(0.78, 1.78, 0.02), visual=pv_scale),
        ] + _op_children(sid, (0.0, 0.0, 1.58), (3.24, 2.02, 3.24))
    )))

    # --------------------------------------------------------------------------
    # 4. dip_embassy_protecting_power_mast_rig
    #    `Pivot_BucketRope` halyard connected to yardarm sheave +
    #    `Pivot_BellYoke` sanctuary bell hung in bronze gallows clevis!
    # --------------------------------------------------------------------------
    sid = "dip_embassy_protecting_power_mast_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_dressed", (2.80, 0.22, 1.70), (0.0, 0.11, 0.0))
    st.add_box("sandstone_ashlar", (0.56, 2.68, 0.58), (-0.54, 1.56, 0.0))
    st.add_box("bronze_cast", (0.64, 0.16, 0.66), (-0.54, 2.96, 0.0))
    st.add_sphere("gilt_bronze", 0.16, center=(-0.54, 3.18, 0.0))
    st.add_quad_panel("plaque_treaty_seal", 0.46, 0.46, (-0.54, 1.68, 0.30))
    # Sanctuary bell gallows bracket projecting left (`x = -1.36..-0.82, y = 2.74`) + bronze hanger clevis at `(-1.18, 2.64, 0.0)`!
    st.add_box("bronze_cast", (0.62, 0.10, 0.14), (-1.10, 2.74, 0.0))
    for sx_c in (-1.34, -1.02):
        st.add_box("bronze_cast", (0.04, 0.16, 0.10), (sx_c, 2.64, 0.0))
    # Right stepped bronze-sheathed protecting-power flagstaff (`x = +0.46, y = 0.22..4.36`) + yardarm (`y = 4.08`) + halyard block!
    st.add_cylinder("marble_white", 0.34, 0.28, 0.56, n_seg=8, smooth=False, center=(0.46, 0.50, 0.0))
    st.add_cylinder("bronze_verdigris", 0.10, 0.065, 3.62, n_seg=14, center=(0.46, 2.58, 0.0))
    st.add_sphere("gilt_bronze", 0.13, center=(0.46, 4.46, 0.0))
    st.add_box("gilt_bronze", (1.04, 0.07, 0.08), (0.98, 4.08, 0.0))
    st.add_cylinder("brass_burnished", 0.06, 0.06, 0.08, n_seg=12, axis="z", center=(1.04, 4.00, 0.0))

    pv_banner = MultiMatMeshBuilder("Mesh_ProtectingPowerBanner", mats)
    pv_banner.add_tube_between("cord_braided", (0.0, 0.48, 0.0), (0.0, 0.90, 0.0), 0.014, 0.014, n_seg=8)
    pv_banner.add_tube_between("cord_braided", (-0.22, 0.48, 0.0), (0.0, 0.66, 0.0), 0.010, 0.010, n_seg=6)
    pv_banner.add_tube_between("cord_braided", (0.22, 0.48, 0.0), (0.0, 0.66, 0.0), 0.010, 0.010, n_seg=6)
    pv_banner.add_cylinder("brass_burnished", 0.022, 0.022, 0.58, n_seg=10, axis="x", center=(0.0, 0.48, 0.0))
    pv_banner.add_quad_panel("banner_truce_split", 0.52, 0.96, (0.0, -0.02, 0.0), double_sided=True)
    pv_banner.add_box("silk_saffron", (0.52, 0.04, 0.03), (0.0, 0.46, 0.0))
    pv_banner.add_box("silk_white", (0.52, 0.04, 0.03), (0.0, -0.50, 0.0))

    pv_bell = MultiMatMeshBuilder("Mesh_SanctuaryBell", mats)
    pv_bell.add_cylinder("brass_burnished", 0.022, 0.022, 0.34, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_bell.add_box("mahogany_dark", (0.26, 0.08, 0.10), (0.0, -0.02, 0.0))
    pv_bell.add_lathe("gilt_bronze", [(0.06, 0.0), (0.14, -0.10), (0.17, -0.26), (0.22, -0.36), (0.18, -0.36)], n_seg=20, offset=(0.0, -0.06, 0.0))
    pv_bell.add_sphere("bronze_cast", 0.045, center=(0.0, -0.42, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BucketRope", translation=(1.04, 3.12, 0.0), visual=pv_banner),
            SceneNodeSpec(name="Pivot_BellYoke", translation=(-1.18, 2.62, 0.0), visual=pv_bell),
        ] + _op_children(sid, (0.0, 0.0, 1.24), (2.80, 4.58, 1.70))
    )))

    # --------------------------------------------------------------------------
    # 5. pil_tiered_votive_lamp_rack_rig
    #    `Pivot_WheelShaft` prayer cylinder in upper/lower spindle bearings +
    #    `Pivot_DraftShutter` brass wind-hood hinged directly on copper smoke-hood eaves!
    # --------------------------------------------------------------------------
    sid = "pil_tiered_votive_lamp_rack_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("sandstone_ashlar", (2.70, 0.18, 1.56), (0.0, 0.09, 0.0))
    tier_specs = [
        (0.42, 0.36, 1.48, 0.96, -0.06, 5),
        (0.80, 0.34, 1.38, 0.66, -0.20, 5),
        (1.14, 0.32, 1.28, 0.38, -0.34, 5),
    ]
    for cy_t, h_t, w_t, d_t, cz_t, n_lamps in tier_specs:
        st.add_box("lacquer_crimson", (w_t, h_t, d_t), (-0.36, cy_t, cz_t))
        st.add_box("gilt_bronze", (w_t + 0.04, 0.04, d_t + 0.04), (-0.36, cy_t + 0.5 * h_t, cz_t))
        y_lamp = cy_t + 0.5 * h_t + 0.02
        z_lamp = cz_t + 0.5 * d_t - 0.12
        for li in range(n_lamps):
            lx = -0.36 + (li - 0.5 * (n_lamps - 1)) * 0.25
            st.add_lathe("copper_hammered", [(0.04, 0.0), (0.02, 0.04), (0.06, 0.09), (0.05, 0.10)], n_seg=12, offset=(lx, y_lamp, z_lamp))
            st.add_sphere("votive_flame_glow", 0.032, center=(lx, y_lamp + 0.13, z_lamp), scale_xyz=(0.75, 1.35, 0.75))
    st.add_quad_panel("plaque_broken_wheel", 0.54, 0.54, (-0.36, 0.44, 0.43))
    # Canopy posts (`x = -1.16, +0.44, z = -0.46`) & copper smoke-hood projecting forward to `z = +0.26`!
    for px in (-1.16, 0.44):
        st.add_cylinder("gilt_bronze", 0.045, 0.040, 2.10, n_seg=12, center=(px, 1.23, -0.46))
    st.add_box("copper_hammered", (1.68, 0.28, 0.86), (-0.36, 2.34, -0.17))
    st.add_box("gilt_bronze", (1.24, 0.06, 0.06), (-0.36, 2.18, 0.25))
    # Right side (`x = +0.92`): Prayer-wheel frame posts (`x = 0.60, 1.24, z = 0.08`) & upper/lower spindle sockets!
    for px in (0.60, 1.24):
        st.add_cylinder("lacquer_crimson", 0.042, 0.038, 1.98, n_seg=12, center=(px, 1.17, 0.08))
    st.add_box("gilt_bronze", (0.78, 0.10, 0.22), (0.92, 2.20, 0.08))
    st.add_cylinder("sandstone_ashlar", 0.26, 0.20, 0.56, n_seg=14, center=(0.92, 0.46, 0.08))
    st.add_cylinder("gilt_bronze", 0.08, 0.08, 0.06, n_seg=14, center=(0.92, 0.76, 0.08))

    pv_mani = MultiMatMeshBuilder("Mesh_PrayerCylinder", mats)
    pv_mani.add_cylinder("brass_burnished", 0.034, 0.034, 1.44, n_seg=12, center=(0.0, 0.12, 0.0))
    pv_mani.add_cylinder("gilt_bronze", 0.21, 0.21, 0.78, n_seg=22, center=(0.0, 0.0, 0.0))
    pv_mani.add_annulus("lacquer_crimson", 0.19, 0.225, -0.26, 0.26, n_seg=22, axis="y")

    pv_hood = MultiMatMeshBuilder("Mesh_BrassWindHood", mats)
    pv_hood.add_cylinder("gilt_bronze", 0.022, 0.022, 1.18, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_hood.add_box("brass_burnished", (1.16, 0.34, 0.045), (0.0, -0.18, 0.02))
    pv_hood.add_box("copper_hammered", (1.02, 0.10, 0.055), (0.0, -0.29, 0.02))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_WheelShaft", translation=(0.92, 1.38, 0.08), visual=pv_mani),
            SceneNodeSpec(name="Pivot_DraftShutter", translation=(-0.36, 2.16, 0.29), visual=pv_hood),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(-0.36, 1.48, 0.02)),
        ] + _op_children(sid, (-0.12, 0.0, 1.24), (2.70, 2.58, 1.56))
    )))

    # --------------------------------------------------------------------------
    # 6. pil_passport_stamp_kiosk_rig
    #    `Pivot_PlatenBlock` w/ guide screw through stamp arch +
    #    sibling `Pivot_PullBar` seated on arch boss +
    #    `Pivot_BellYoke` tally bell hung in eaves clevis!
    # --------------------------------------------------------------------------
    sid = "pil_passport_stamp_kiosk_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("sandstone_ashlar", (2.56, 0.16, 1.58), (0.0, 0.08, 0.0))
    st.add_box("whitewash_stucco", (2.16, 0.72, 0.96), (0.0, 0.52, -0.06))
    st.add_box("cedar_carved", (2.32, 0.08, 1.12), (0.0, 0.92, -0.06))
    st.add_quad_panel("plaque_five_faith", 0.66, 0.66, (0.0, 0.52, 0.43))
    for sx in (-1.14, 1.14):
        for sz in (-0.62, 0.62):
            st.add_cylinder("cedar_carved", 0.065, 0.058, 2.46, n_seg=12, center=(sx, 1.39, sz))
    st.add_box("cedar_carved", (2.54, 0.12, 1.48), (0.0, 2.68, 0.0))
    st.add_lathe("lacquer_crimson", [(1.46, 0.0), (0.96, 0.26), (0.18, 0.42), (0.0, 0.45)], n_seg=4, smooth_radial=False, rot=rot_y(math.pi / 4.0), offset=(0.0, 2.74, 0.0))
    # Carved cedar tally-bell hanger clevis under front-right eaves `(0.74, 2.54, 0.34)`!
    for sx_b in (0.62, 0.86):
        st.add_box("cedar_carved", (0.04, 0.16, 0.08), (sx_b, 2.54, 0.34))
    for px in (-0.64, 0.12):
        st.add_box("brass_burnished", (0.10, 0.88, 0.14), (px, 1.40, -0.06))
    st.add_box("brass_burnished", (0.88, 0.12, 0.20), (-0.26, 1.90, -0.06))
    st.add_cylinder("gilt_bronze", 0.075, 0.075, 0.16, n_seg=14, center=(-0.26, 1.92, -0.06))
    st.add_box("parchment_folio", (0.38, 0.025, 0.28), (-0.26, 0.975, -0.04))
    st.add_cylinder("wax_vermilion", 0.065, 0.065, 0.025, n_seg=14, center=(0.42, 0.975, 0.08))

    pv_kstamp = MultiMatMeshBuilder("Mesh_PassportStampHead", mats)
    pv_kstamp.add_box("gilt_bronze", (0.30, 0.09, 0.22), (0.0, 0.0, 0.0))
    pv_kstamp.add_cylinder("paktong_silver", 0.030, 0.030, 0.60, n_seg=12, center=(0.0, 0.32, 0.0))

    pv_kbar = MultiMatMeshBuilder("Mesh_PassportPressHandle", mats)
    pv_kbar.add_cylinder("brass_burnished", 0.068, 0.068, 0.08, n_seg=14, center=(0.0, 0.0, 0.0))
    pv_kbar.add_tube_between("paktong_silver", (0.0, 0.02, 0.05), (0.0, 0.03, 0.52), 0.024, 0.022, n_seg=10)
    pv_kbar.add_sphere("lacquer_crimson", 0.044, center=(0.0, 0.03, 0.55))

    pv_kbell = MultiMatMeshBuilder("Mesh_TallyBell", mats)
    pv_kbell.add_cylinder("brass_burnished", 0.020, 0.020, 0.28, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_kbell.add_box("cedar_carved", (0.20, 0.06, 0.08), (0.0, -0.02, 0.0))
    pv_kbell.add_lathe("gilt_bronze", [(0.05, 0.0), (0.11, -0.08), (0.15, -0.24), (0.12, -0.24)], n_seg=18, offset=(0.0, -0.05, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_PlatenBlock", translation=(-0.26, 1.30, -0.06), visual=pv_kstamp),
            SceneNodeSpec(name="Pivot_PullBar", translation=(-0.26, 2.02, -0.06), visual=pv_kbar),
            SceneNodeSpec(name="Pivot_BellYoke", translation=(0.74, 2.50, 0.34), visual=pv_kbell),
        ] + _op_children(sid, (-0.10, 0.0, 1.18), (2.56, 3.18, 1.58))
    )))

    # --------------------------------------------------------------------------
    # 7. pil_reliquary_procession_litter_rig (CONNECTED CORNER COLONNETTES,
    #    EAVES OUTRIGGER BRACKETS, POLE SADDLES & FLUSH-HINGED SHRINE DOOR!)
    # --------------------------------------------------------------------------
    sid = "pil_reliquary_procession_litter_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("marble_white", (3.50, 0.12, 2.10), (0.0, 0.06, 0.0))
    # Twin carved crimson-lacquer resting trestle horses (`x = +-0.98, y = 0.12..0.75`) w/ gilt pole-saddle cradles!
    for tx in (-0.98, 0.98):
        st.add_box("lacquer_crimson", (0.16, 0.09, 1.48), (tx, 0.705, 0.0))
        for tz in (-0.58, 0.58):
            st.add_cylinder("cedar_carved", 0.058, 0.050, 0.56, n_seg=10, center=(tx, 0.40, tz))
        for pz in (-0.62, -0.38, 0.38, 0.62):
            for sz_ear in (-0.055, 0.055):
                st.add_box("gilt_bronze", (0.14, 0.05, 0.025), (tx, 0.77, pz + sz_ear))
    # Separable reliquary palanquin superstructure (`Prop_ReliquaryLitter`) resting in the trestle saddles so it can be lifted off its supports!
    prop_litter_mb = MultiMatMeshBuilder("Mesh_ReliquaryLitter", mats)
    _add_reliquary_palanquin_superstructure(prop_litter_mb, include_static_door_and_thuribles=False)

    # Pivot 1: `Pivot_BellYoke` (`bell_yoke_x`) — twin gilded incense thuribles hooked directly to the front eaves outrigger rings `(+-0.98, 2.22, 0.66)`!
    pv_thuribles = MultiMatMeshBuilder("Mesh_IncenseThuribles", mats)
    for sx in (-0.98, 0.98):
        pv_thuribles.add_torus("gilt_bronze", 0.026, 0.009, n_maj=10, n_min=5, axis="x", offset=(sx, 0.0, 0.0))
        pv_thuribles.add_tube_between("gilt_bronze", (sx, 0.0, 0.0), (sx, -0.34, 0.0), 0.012, 0.012, n_seg=8)
        pv_thuribles.add_lathe("copper_hammered", [(0.0, -0.14), (0.12, -0.06), (0.14, 0.02), (0.06, 0.08), (0.0, 0.10)], n_seg=16, offset=(sx, -0.40, 0.0))
        pv_thuribles.add_sphere("ember_glow", 0.06, center=(sx, -0.38, 0.0))

    # Pivot 2: `Pivot_FireboxDoor` (`door_osc_y`) — hinged directly on front-right colonnette `(0.44, 1.56, 0.435)` spanning flush across portal!
    pv_rdoor = MultiMatMeshBuilder("Mesh_ReliquaryShrineDoor", mats)
    pv_rdoor.add_cylinder("gilt_bronze", 0.020, 0.020, 0.92, n_seg=10, center=(0.0, 0.0, -0.03))
    pv_rdoor.add_box("gilt_bronze", (0.86, 0.96, 0.04), (-0.44, 0.0, 0.0))
    pv_rdoor.add_box("nephrite_jade", (0.56, 0.68, 0.05), (-0.44, 0.0, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Prop_ReliquaryLitter", visual=prop_litter_mb),
            SceneNodeSpec(name="Pivot_BellYoke", translation=(0.0, 2.21, 0.66), visual=pv_thuribles),
            SceneNodeSpec(name="Pivot_FireboxDoor", translation=(0.44, 1.56, 0.435), visual=pv_rdoor),
            SceneNodeSpec(name="Socket_WarmUplight", translation=(0.0, 1.48, 0.18)),
        ] + _op_children(sid, (0.0, 0.0, 1.42), (3.50, 3.28, 2.10))
    )))

    # --------------------------------------------------------------------------
    # 8. pil_ys_amphitriton_truce_altar_rig
    #    `Pivot_CrownGear` tidal-truce astrolabe ring on central bronze spindle +
    #    `Pivot_BucketRope` libation pearl-shell basin suspended from gantry arm tip!
    # --------------------------------------------------------------------------
    sid = "pil_ys_amphitriton_truce_altar_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("coral_limestone", 1.58, 1.46, 0.22, n_seg=8, smooth=False, center=(0.0, 0.11, 0.0))
    st.add_cylinder("basalt_dressed", 1.20, 1.12, 0.16, n_seg=8, smooth=False, center=(-0.18, 0.30, -0.08))
    st.add_lathe("nacre_tridacna", [(0.56, 0.0), (0.34, 0.28), (0.48, 0.62), (0.64, 0.78), (0.52, 0.80), (0.0, 0.66)], n_seg=22, offset=(-0.24, 0.38, -0.10))
    st.add_sphere("cyan_pearl_glow", 0.17, center=(-0.24, 1.22, -0.10))
    # Central verdigris-bronze astrolabe column rising from chalice `(-0.24, 1.22..1.86, -0.10)`!
    st.add_cylinder("bronze_verdigris", 0.052, 0.042, 0.66, n_seg=14, center=(-0.24, 1.54, -0.10))
    st.add_quad_panel("plaque_amphitriton", 0.54, 0.54, (-0.24, 0.78, 0.48))
    for i in range(5):
        a = -0.68 + i * 0.34
        sx = -0.24 + math.sin(a) * 0.86
        st.add_polyline_taper("nacre_tridacna", [(sx, 0.38, -0.78), (sx * 0.85, 1.68, -0.84), (-0.24, 2.74, -0.66)], 0.10, 0.048, n_seg=10)
    st.add_cylinder("bronze_verdigris", 0.085, 0.068, 2.50, n_seg=14, center=(1.08, 1.47, -0.16))
    st.add_tube_between("bronze_verdigris", (1.08, 2.68, -0.16), (0.94, 2.68, 0.38), 0.055, 0.048, n_seg=10)
    st.add_torus("gilt_bronze", 0.045, 0.014, n_maj=12, n_min=6, axis="x", offset=(0.94, 2.63, 0.38))

    pv_astro = MultiMatMeshBuilder("Mesh_TidalAstrolabeRing", mats)
    pv_astro.add_cylinder("gilt_bronze", 0.068, 0.068, 0.08, n_seg=14, center=(0.0, 0.0, 0.0))
    pv_astro.add_torus("bronze_verdigris", 0.38, 0.032, n_maj=24, n_min=8, offset=(0.0, 0.08, 0.0))
    pv_astro.add_torus("nacre_tridacna", 0.28, 0.024, n_maj=22, n_min=8, rot=rot_x(0.48), offset=(0.0, 0.08, 0.0))
    for i in range(4):
        a = i * TAU / 4.0
        pv_astro.add_tube_between("gilt_bronze", (math.cos(a) * 0.05, 0.02, math.sin(a) * 0.05), (math.cos(a) * 0.36, 0.08, math.sin(a) * 0.36), 0.014, 0.012, n_seg=6)
        pv_astro.add_sphere("gilt_bronze", 0.048, center=(math.cos(a) * 0.38, 0.08, math.sin(a) * 0.38))

    pv_shell = MultiMatMeshBuilder("Mesh_LibationPearlBasin", mats)
    pv_shell.add_tube_between("bronze_verdigris", (0.0, 0.06, 0.0), (0.0, 1.08, 0.0), 0.016, 0.016, n_seg=8)
    pv_shell.add_lathe("nacre_tridacna", [(0.0, -0.14), (0.22, -0.06), (0.26, 0.04), (0.20, 0.04), (0.0, -0.06)], n_seg=18, offset=(0.0, 0.0, 0.0))
    pv_shell.add_sphere("cyan_pearl_glow", 0.075, center=(0.0, 0.02, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_CrownGear", translation=(-0.24, 1.88, -0.10), visual=pv_astro),
            SceneNodeSpec(name="Pivot_BucketRope", translation=(0.94, 1.56, 0.38), visual=pv_shell),
            SceneNodeSpec(name="Socket_CyanGlow", translation=(-0.24, 1.38, -0.10)),
        ] + _op_children(sid, (0.12, 0.0, 1.48), (3.16, 2.84, 3.16))
    )))

    return out


# ==============================================================================
# 4. 6 TRAILSIDE SETPIECES (`pilgrimage_diplomacy_trailside_kit.glb`)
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


def build_all_6_setpieces(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    out: List[SceneNodeSpec] = []

    # 1. Pilgrim_WaysideCisternRestShelter
    nm = "Pilgrim_WaysideCisternRestShelter"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("sandstone_ashlar", (3.60, 0.18, 2.50), (0.0, 0.09, 0.0))
    mb.add_box("sandstone_ashlar", (1.92, 1.96, 1.12), (-0.58, 1.16, -0.36))
    mb.add_box("kashi_turquoise", (1.98, 0.28, 1.18), (-0.58, 1.98, -0.36))
    mb.add_lathe("whitewash_stucco", [(0.86, 0.0), (0.76, 0.32), (0.44, 0.56), (0.0, 0.66)], n_seg=18, offset=(-0.58, 2.14, -0.36))
    mb.add_box("marble_white", (1.46, 0.38, 0.44), (-0.58, 0.37, 0.40))
    for lx in (-0.92, -0.24):
        mb.add_tube_between("bronze_cast", (lx, 0.92, 0.18), (lx, 0.88, 0.38), 0.032, 0.024, n_seg=10)
        mb.add_tube_between("brass_burnished", (lx + 0.16, 1.42, 0.22), (lx + 0.16, 1.04, 0.26), 0.012, 0.012, n_seg=8)
        mb.add_sphere("copper_hammered", 0.068, center=(lx + 0.16, 1.00, 0.26), scale_xyz=(1.0, 0.65, 1.0))
    for px in (0.48, 1.56):
        for pz in (-0.86, 0.86):
            mb.add_cylinder("cedar_carved", 0.068, 0.060, 2.28, n_seg=12, center=(px, 1.32, pz))
    mb.add_box("cedar_carved", (1.42, 0.12, 2.04), (1.02, 2.50, 0.0))
    mb.add_box("cedar_carved", (1.06, 0.08, 1.36), (1.04, 0.56, -0.10))
    for bz in (-0.58, 0.38):
        mb.add_box("sandstone_ashlar", (0.86, 0.36, 0.16), (1.04, 0.36, bz))
    out.append(_setpiece_node(nm, mb, (3.60, 2.82, 2.50)))

    # 2. Pilgrim_XanaduCircuitChortenPillar
    nm = "Pilgrim_XanaduCircuitChortenPillar"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("sandstone_ashlar", (2.56, 0.24, 2.56), (0.0, 0.12, 0.0))
    mb.add_box("whitewash_stucco", (2.06, 0.42, 2.06), (0.0, 0.45, 0.0))
    mb.add_box("whitewash_stucco", (1.58, 0.68, 1.58), (0.0, 1.00, 0.0))
    mb.add_box("lacquer_crimson", (1.66, 0.14, 1.66), (0.0, 1.41, 0.0))
    mb.add_quad_panel("plaque_broken_wheel", 0.58, 0.58, (0.0, 1.00, 0.80))
    mb.add_lathe("whitewash_stucco", [(0.74, 0.0), (0.86, 0.38), (0.78, 0.82), (0.42, 1.12), (0.0, 1.18)], n_seg=24, offset=(0.0, 1.48, 0.0))
    mb.add_box("gilt_bronze", (0.56, 0.34, 0.56), (0.0, 2.80, 0.0))
    mb.add_lathe("gilt_bronze", [(0.34, 0.0), (0.28, 0.24), (0.22, 0.52), (0.16, 0.78), (0.08, 1.04), (0.0, 1.14)], n_seg=18, offset=(0.0, 2.97, 0.0))
    mb.add_torus("gilt_bronze", 0.14, 0.024, n_maj=18, n_min=6, axis="z", arc0=math.pi, arc1=TAU, offset=(0.0, 4.20, 0.0))
    mb.add_sphere("gilt_bronze", 0.075, center=(0.0, 4.24, 0.0))
    mb.add_torus("marigold_garland", 0.84, 0.055, n_maj=24, n_min=8, offset=(0.0, 1.88, 0.0))
    out.append(_setpiece_node(nm, mb, (2.56, 4.35, 2.56)))

    # 3. Pilgrim_SafeConductTollPost
    nm = "Pilgrim_SafeConductTollPost"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("sandstone_ashlar", 1.08, 0.96, 0.24, n_seg=8, smooth=False, center=(0.0, 0.12, 0.0))
    mb.add_box("cedar_carved", (0.34, 3.12, 0.34), (-0.24, 1.80, 0.0))
    mb.add_box("brass_burnished", (0.40, 0.14, 0.40), (-0.24, 3.36, 0.0))
    mb.add_lathe("lacquer_crimson", [(0.48, 0.0), (0.22, 0.22), (0.0, 0.34)], n_seg=4, smooth_radial=False, rot=rot_y(math.pi / 4.0), offset=(-0.24, 3.43, 0.0))
    mb.add_box("cedar_carved", (0.86, 0.86, 0.10), (-0.24, 2.18, 0.20))
    mb.add_quad_panel("plaque_five_faith", 0.78, 0.78, (-0.24, 2.18, 0.26))
    mb.add_box("brass_burnished", (0.72, 0.07, 0.07), (0.16, 2.92, 0.0))
    mb.add_tube_between("gilt_bronze", (0.46, 2.92, 0.0), (0.46, 2.80, 0.0), 0.014, 0.014, n_seg=6)
    mb.add_cylinder("gilt_bronze", 0.12, 0.15, 0.28, n_seg=12, center=(0.46, 2.68, 0.0))
    mb.add_sphere("votive_flame_glow", 0.09, center=(0.46, 2.68, 0.0))
    mb.add_cylinder("cedar_carved", 0.048, 0.036, 2.28, n_seg=10, axis="x", center=(0.38, 1.06, 0.0))
    mb.add_box("basalt_dressed", (0.32, 0.28, 0.28), (-0.68, 1.06, 0.0))
    out.append(_setpiece_node(nm, mb, (2.96, 3.80, 2.16)))

    # 4. Pilgrim_FestivalBannerPavilion
    nm = "Pilgrim_FestivalBannerPavilion"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("sandstone_ashlar", (3.40, 0.16, 3.40), (0.0, 0.08, 0.0))
    for sx in (-1.36, 1.36):
        for sz in (-1.36, 1.36):
            mb.add_cylinder("lacquer_crimson", 0.068, 0.058, 2.62, n_seg=12, center=(sx, 1.47, sz))
            mb.add_sphere("gilt_bronze", 0.095, center=(sx, 2.92, sz))
    mb.add_box("silk_saffron", (2.92, 0.24, 2.92), (0.0, 2.72, 0.0))
    mb.add_lathe("silk_crimson", [(2.12, 0.0), (1.36, 0.42), (0.38, 0.82), (0.0, 0.94)], n_seg=8, offset=(0.0, 2.84, 0.0))
    mb.add_lathe("silk_indigo", [(1.42, 0.0), (0.44, 0.44), (0.0, 0.56)], n_seg=8, offset=(0.0, 3.24, 0.0))
    mb.add_sphere("gilt_bronze", 0.13, center=(0.0, 3.84, 0.0))
    for sz in (-1.36, 1.36):
        mb.add_polyline_tube("marigold_garland", [(-1.32, 2.58, sz), (-0.66, 2.34, sz), (0.0, 2.56, sz), (0.66, 2.34, sz), (1.32, 2.58, sz)], 0.055, n_seg=8)
    mb.add_box("cedar_carved", (1.48, 0.72, 0.92), (0.0, 0.52, 0.0))
    mb.add_box("silk_saffron", (1.56, 0.04, 0.52), (0.0, 0.90, 0.0))
    for lx in (-0.42, 0.0, 0.42):
        mb.add_lathe("gilt_bronze", [(0.07, 0.0), (0.04, 0.06), (0.10, 0.14)], n_seg=14, offset=(lx, 0.92, 0.0))
        mb.add_sphere("votive_flame_glow", 0.048, center=(lx, 1.10, 0.0))
    out.append(_setpiece_node(nm, mb, (3.40, 3.98, 3.40)))

    # 5. Diplomacy_TierB_FondacoLimitStele
    nm = "Diplomacy_TierB_FondacoLimitStele"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("basalt_dressed", (2.40, 0.22, 2.40), (0.0, 0.11, 0.0))
    mb.add_box("marble_white", (1.68, 0.26, 1.68), (0.0, 0.35, 0.0))
    mb.add_lathe("basalt_dressed", [(0.48, 0.0), (0.34, 2.68), (0.0, 3.12)], n_seg=4, smooth_radial=False, rot=rot_y(math.pi / 4.0), offset=(0.0, 0.48, 0.0))
    mb.add_sphere("amber_translucent", 0.14, center=(0.0, 3.68, 0.0))
    mb.add_torus("gilt_bronze", 0.18, 0.024, n_maj=18, n_min=6, offset=(0.0, 3.68, 0.0))
    mb.add_quad_panel("plaque_fondaco_stele", 0.48, 1.38, (0.0, 1.62, 0.32))
    mb.add_quad_panel("plaque_fondaco_stele", 0.48, 1.38, (0.0, 1.62, -0.32), rot=rot_y(math.pi))
    corners = [(-0.96, -0.96), (0.96, -0.96), (0.96, 0.96), (-0.96, 0.96)]
    for i, (bx, bz) in enumerate(corners):
        mb.add_cylinder("bronze_cast", 0.075, 0.062, 0.78, n_seg=12, center=(bx, 0.61, bz))
        mb.add_sphere("gilt_bronze", 0.085, center=(bx, 1.02, bz))
        nx, nz = corners[(i + 1) % 4]
        mb.add_polyline_tube("bronze_verdigris", [(bx, 0.86, bz), (0.5 * (bx + nx), 0.68, 0.5 * (bz + nz)), (nx, 0.86, nz)], 0.020, n_seg=8)
    out.append(_setpiece_node(nm, mb, (2.40, 3.88, 2.40)))

    # 6. Diplomacy_EnvoyParleyCampRing
    nm = "Diplomacy_EnvoyParleyCampRing"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("sandstone_ashlar", 2.08, 1.96, 0.16, n_seg=16, center=(0.0, 0.08, 0.0))
    mb.add_annulus("basalt_dressed", 0.42, 0.64, 0.0, 0.24, n_seg=18, axis="y", offset=(0.0, 0.16, 0.0))
    mb.add_sphere("ember_glow", 0.38, center=(0.0, 0.26, 0.0), scale_xyz=(1.0, 0.38, 1.0))
    for i in range(4):
        ang = i * TAU / 4.0 + math.pi / 4.0
        sx, sz = math.cos(ang) * 1.32, math.sin(ang) * 1.32
        mb.add_box("marble_white", (0.68, 0.42, 0.52), (sx, 0.37, sz), rot=rot_y(-ang))
        mb.add_box("velvet_royal" if i % 2 == 0 else "silk_indigo", (0.60, 0.07, 0.44), (sx, 0.61, sz), rot=rot_y(-ang))
        mb.add_box("sandstone_ashlar", (0.68, 0.44, 0.10), (math.cos(ang) * 1.54, 0.68, math.sin(ang) * 1.54), rot=rot_y(-ang))
    mb.add_cylinder("bronze_cast", 0.22, 0.16, 0.28, n_seg=12, center=(0.0, 0.30, -1.52))
    mb.add_cylinder("cedar_carved", 0.042, 0.032, 3.24, n_seg=12, center=(0.0, 1.92, -1.52))
    mb.add_torus("gilt_bronze", 0.12, 0.022, n_maj=18, n_min=6, axis="z", offset=(0.0, 3.66, -1.52))
    mb.add_cylinder("gilt_bronze", 0.024, 0.024, 0.74, n_seg=10, axis="x", center=(0.35, 3.45, -1.52))
    mb.add_quad_panel("banner_truce_split", 0.66, 0.96, (0.36, 2.96, -1.52), double_sided=True)
    out.append(_setpiece_node(nm, mb, (4.16, 3.82, 4.16)))

    return out


def main() -> None:
    t0 = time.perf_counter()
    print("=== Building Wave #7: 8 Pilgrimage & Diplomacy 1K-PBR Hero Stations + 6 Trailside Setpieces + Carryable Litter ===")
    STATION_OUT_DIR.mkdir(parents=True, exist_ok=True)
    SETPIECE_OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    CARRYABLE_LITTER_OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    mats = build_materials()

    stations = build_all_8_stations(mats)
    built_sids = [sid for sid, _ in stations]
    assert built_sids == EXPECTED_8_STATIONS, f"Station ID mismatch: {built_sids} != {EXPECTED_8_STATIONS}"

    for idx, (sid, root_spec) in enumerate(stations, 1):
        joint_gap, min_clr = audit_station_16_phases_connected(sid, root_spec)
        out_p = STATION_OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, sid, [root_spec], mats, "build_pilgrimage_diplomacy_stations_and_setpieces.py"
        )
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]} != 0"
        assert_glb_100pct_pbr(out_p)
        print(
            f"  [Station {idx:d}/8] {sid + '.glb':<46} | {tris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | gap={joint_gap*100:4.1f}cm | "
            f"min_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:6.1f} KB"
        )

    # Export standalone carryable litter prop (no trestles, no floor slab)
    litter_prop = build_carryable_reliquary_litter_prop(mats)
    lp_tris, lp_bytes, lp_stats = export_pbr_setpieces_glb(
        CARRYABLE_LITTER_OUT_GLB,
        "pil_reliquary_procession_litter",
        [litter_prop],
        mats,
        "build_pilgrimage_diplomacy_stations_and_setpieces.py",
    )
    assert_glb_100pct_pbr(CARRYABLE_LITTER_OUT_GLB)
    _, _, lmin, lmax = lp_stats[0]
    lspan = lmax - lmin
    print(
        f"  [Carryable Prop] {CARRYABLE_LITTER_OUT_GLB.name:<40} | {lp_tris:5d} tris | "
        f"{lspan[0]:.2f}x{lspan[2]:.2f}x{lspan[1]:.2f} m | {lp_bytes / 1024.0:6.1f} KB"
    )

    setpieces = build_all_6_setpieces(mats)
    built_sp_names = [sp.name for sp in setpieces]
    assert built_sp_names == EXPECTED_6_SETPIECES, f"Setpiece mismatch: {built_sp_names} != {EXPECTED_6_SETPIECES}"

    sp_tris, sp_bytes, sp_stats = export_pbr_setpieces_glb(
        SETPIECE_OUT_GLB,
        "pilgrimage_diplomacy_trailside_kit",
        setpieces,
        mats,
        "build_pilgrimage_diplomacy_stations_and_setpieces.py",
    )
    assert_glb_100pct_pbr(SETPIECE_OUT_GLB)
    for idx, (rname, rtris, bmin, bmax) in enumerate(sp_stats, 1):
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]} != 0"
        print(
            f"  [Setpiece {idx:d}/6] {rname:<42} | {rtris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f}"
        )
    elapsed = time.perf_counter() - t0
    print(
        f"[OK] Exported 8 Hero Stations + Carryable Litter Prop + {SETPIECE_OUT_GLB.name} "
        f"(6 roots, {sp_tris} tris, {sp_bytes / (1024.0 * 1024.0):.2f} MB) in {elapsed:.2f}s!"
    )


if __name__ == "__main__":
    main()
