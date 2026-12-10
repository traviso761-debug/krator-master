#!/usr/bin/env python3
"""
godot/tools/build_iziz_vassals_stations_and_setpieces.py
Deterministic 100%-1K-PBR Procedural Builder for Wave #3 — Empire of Iziz & Vassals:

  A. 10 Multi-Node Animated Hero Stations (`godot/data/stations/iziz_vassals/<sid>.glb`):
     1. iziz_forgemaster_mech_gantry_winch_rig.glb
     2. iziz_watch_hq_warrant_dispatch_press_rig.glb
     3. marr_navigators_greta_charta_orrery_rig.glb
     4. marr_xedaz_smuggler_watergate_portcullis_rig.glb
     5. marr_bodega_copper_rrom_alembic_mill_rig.glb
     6. pyl_monolith_breakers_shear_derrick_rig.glb
     7. tal_university_observatory_dome_refractor_rig.glb
     8. tal_east_gate_caravan_weighbridge_rig.glb
     9. dil_salpan_potash_calciner_rake_rig.glb
    10. shell_goto_sulfur_convoy_coaling_crane_rig.glb

  B. 6 Grounded Trailside Setpieces (`godot/data/props/world/iziz_vassals_trailside_kit.glb`):
     1. Iziz_ImperialSunOrbMilestone
     2. Marr_CistalEstuaryGaritaBeacon
     3. Pylon_MonolithSalvageTitheBoundary
     4. Talia_SunAndGiantPassArchShrine
     5. Dilihan_AidolRepublicContrabandPost
     6. Shell_SteampitsSulfurPeonWarningPost

  C. 3 Grounded Modular Trade Cargo Parcels (`godot/data/props/trade/*.glb`):
     1. marr_rrom_puncheon_cask.glb
     2. dilihan_potash_salt_cask.glb
     3. eidolon_sky_poppy_ampoule_crate.glb

HARD CANON & TECHNICAL INVARIANTS:
  - 0% English text on plaques, milestones, tally boards, or seals (monumental straight-stroke
    Izani capitals with Roman interpuncts `·` & Sun-Orb terminals, plus rounded Jamtokku strokes
    on Dilihan bilingual registers).
  - One Orange Bridge (`#e07a2a` Imperial Orange + warm off-whites: Pylon `#EEEBE5`, Talia `#F4F1EA`,
    Marr `#F2ECE1`, Dilihan 1/4 oxblood brick + 3/4 Iziz Vernacular).
  - Every station passes `audit_station_16_phases_connected(sid, root)` (`max_joint_gap <= 4.5 cm`,
    `min_sweep_clr >= 1.8 cm`, `0` nested pivots, `0` floating geometry) AND `assert_glb_100pct_pbr()`.
  - Every setpiece and cargo `.glb` has `min_y == 0.0000` (`|min_y| <= 1e-4`) and passes `assert_glb_100pct_pbr()`.
"""
from __future__ import annotations

import json
import math
import os
import struct
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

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
    bake_pbr_textures,
    build_convex_box_collider,
    export_pbr_setpieces_glb,
    rot_x,
    rot_y,
    rot_z,
)
from _station_joint_audit import audit_station_16_phases_connected  # noqa: E402

STATION_OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "iziz_vassals"
SETPIECE_OUT_GLB = REPO_ROOT / "godot" / "data" / "props" / "world" / "iziz_vassals_trailside_kit.glb"
TRADE_OUT_DIR = REPO_ROOT / "godot" / "data" / "props" / "trade"


# ===========================================================================================================
# 1. IN-WORLD EPIGRAPHIC PLAQUE PAINTERS (0% ENGLISH — Izani Straight-Stroke & Bilingual Jamtokku)
# ===========================================================================================================

def _draw_izani_line(
    dc: ImageDraw.ImageDraw,
    dh: ImageDraw.ImageDraw,
    x0: float,
    x1: float,
    yc: float,
    cap_h: float,
    col: Tuple[int, int, int],
    h_val: int = 230,
    seed: int = 5,
) -> None:
    sw = max(2, int(round(cap_h * 0.14)))
    step = cap_h * 0.92
    n_g = max(3, int((x1 - x0) / max(step, 8.0)))
    sx = 0.5 * (x0 + x1 - min(x1 - x0, n_g * step))
    yt, yb = yc - 0.5 * cap_h, yc + 0.5 * cap_h
    for gi in range(n_g):
        gx0 = sx + gi * step
        gx1 = gx0 + cap_h * 0.54
        gxm = 0.5 * (gx0 + gx1)
        if gi == n_g - 1:
            ro = 0.35 * cap_h
            dc.ellipse([gxm - ro, yc - ro, gxm + ro, yc + ro], outline=col, width=sw)
            dh.ellipse([gxm - ro, yc - ro, gxm + ro, yc + ro], outline=h_val, width=sw)
            pr = max(2.0, 0.11 * cap_h)
            dc.ellipse([gxm - pr, yc - pr, gxm + pr, yc + pr], fill=col)
            dh.ellipse([gxm - pr, yc - pr, gxm + pr, yc + pr], fill=h_val)
            continue
        if gi % 3 == 1:
            pr = max(2.0, 0.11 * cap_h)
            dc.ellipse([gxm - pr, yc - pr, gxm + pr, yc + pr], fill=col)
            dh.ellipse([gxm - pr, yc - pr, gxm + pr, yc + pr], fill=h_val)
            continue
        kind = (gi * 7 + seed) % 6
        if kind == 0:
            segs = [((gxm, yt), (gxm, yb)), ((gx0, yt), (gx1, yt)), ((gx0, yb), (gx1, yb))]
        elif kind == 1:
            segs = [((gx0, yt), (gxm, yb)), ((gx1, yt), (gxm, yb)), ((gx0, yt), (gx1, yt))]
        elif kind == 2:
            segs = [((gx0, yt), (gx1, yb)), ((gx1, yt), (gx0, yb))]
        elif kind == 3:
            segs = [((gx0, yt), (gx0, yb)), ((gx1, yt), (gx1, yb)), ((gx0, yt), (gx1, yt)), ((gx0, yc), (gx1, yc))]
        elif kind == 4:
            segs = [((gx0, yb), (gxm, yt)), ((gx1, yb), (gxm, yt)), ((gxm, yc), (gxm, yb))]
        else:
            segs = [((gxm, yt), (gxm, yb)), ((gx0, yt), (gx1, yt)), ((gx0, yt), (gx0, yc))]
        for p0, p1 in segs:
            dc.line([p0, p1], fill=col, width=sw)
            dh.line([p0, p1], fill=h_val, width=sw)


def _draw_jamtokku_line(
    dc: ImageDraw.ImageDraw,
    dh: ImageDraw.ImageDraw,
    x0: float,
    x1: float,
    yc: float,
    cap_h: float,
    col: Tuple[int, int, int],
    h_val: int = 212,
) -> None:
    sw = max(2, int(round(cap_h * 0.13)))
    step = cap_h * 0.88
    n_g = max(3, int((x1 - x0) / max(step, 8.0)))
    sx = 0.5 * (x0 + x1 - min(x1 - x0, n_g * step))
    r = 0.34 * cap_h
    for gi in range(n_g):
        cx = sx + (gi + 0.45) * step
        dc.arc([cx - r, yc - r, cx + r, yc + r], start=18, end=318, fill=col, width=sw)
        dh.arc([cx - r, yc - r, cx + r, yc + r], start=18, end=318, fill=h_val, width=sw)
        dc.arc([cx - 0.5 * r, yc - 0.9 * r, cx + 0.75 * r, yc + 0.2 * r], start=185, end=355, fill=col, width=sw)


def _paint_izani_sun_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Imperial Orange `#e07a2a` & gilt-bronze plaque with radiant Sun-Orb & Izani straight-stroke inscription."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    orange = (224, 122, 42)
    gilt = (228, 184, 74)
    ivory = (242, 236, 225)
    dc.rectangle([14, 14, S - 14, S - 14], fill=orange, outline=gilt, width=22)
    dh.rectangle([14, 14, S - 14, S - 14], outline=236, width=22)
    cx, cy = S // 2, int(S * 0.38)
    for k in range(12):
        a = k * TAU / 12.0
        rt = int(S * (0.22 if k % 2 == 0 else 0.16))
        p0 = (cx + math.cos(a - 0.13) * S * 0.08, cy + math.sin(a - 0.13) * S * 0.08)
        p1 = (cx + math.cos(a) * rt, cy + math.sin(a) * rt)
        p2 = (cx + math.cos(a + 0.13) * S * 0.08, cy + math.sin(a + 0.13) * S * 0.08)
        dc.polygon([p0, p1, p2], fill=gilt)
        dh.polygon([p0, p1, p2], fill=232)
    dc.ellipse([cx - int(S * 0.09), cy - int(S * 0.09), cx + int(S * 0.09), cy + int(S * 0.09)], fill=ivory, outline=gilt, width=8)
    _draw_izani_line(dc, dh, S * 0.12, S * 0.88, S * 0.70, S * 0.10, ivory, 228, seed=11)
    _draw_izani_line(dc, dh, S * 0.18, S * 0.82, S * 0.84, S * 0.08, gilt, 224, seed=19)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def _paint_talia_sun_giant_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Talia white-limewash `#F4F1EA` & damascene-niello plaque with dual Sun-Orb & Banded-Gas-Giant emblem."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    cream = (244, 241, 234)
    niello = (28, 32, 40)
    gilt = (218, 170, 62)
    orange = (224, 122, 42)
    dc.rectangle([14, 14, S - 14, S - 14], fill=cream, outline=niello, width=20)
    dh.rectangle([14, 14, S - 14, S - 14], outline=86, width=20)
    # Left: radiant Sun-Orb; Right: Banded Gas Giant + oblique ring
    sy = int(S * 0.40)
    sx_l, sx_r = int(S * 0.32), int(S * 0.68)
    rs = int(S * 0.11)
    for k in range(12):
        a = k * TAU / 12.0
        dc.line([(sx_l, sy), (sx_l + math.cos(a) * rs * 1.5, sy + math.sin(a) * rs * 1.5)], fill=gilt, width=7)
    dc.ellipse([sx_l - rs, sy - rs, sx_l + rs, sy + rs], fill=orange, outline=gilt, width=7)
    dh.ellipse([sx_l - rs, sy - rs, sx_l + rs, sy + rs], fill=226)
    dc.ellipse([sx_r - rs, sy - rs, sx_r + rs, sy + rs], fill=niello, outline=gilt, width=7)
    for dy_f, bcol in ((-0.42, orange), (0.0, gilt), (0.42, cream)):
        dy = int(rs * dy_f)
        hw = int(math.sqrt(max(1.0, rs * rs - dy * dy)) * 0.88)
        dc.line([(sx_r - hw, sy + dy), (sx_r + hw, sy + dy)], fill=bcol, width=10)
    dc.ellipse([sx_r - int(rs * 1.65), sy - int(rs * 0.36), sx_r + int(rs * 1.65), sy + int(rs * 0.36)], outline=gilt, width=8)
    dh.ellipse([sx_r - int(rs * 1.65), sy - int(rs * 0.36), sx_r + int(rs * 1.65), sy + int(rs * 0.36)], outline=232, width=8)
    _draw_izani_line(dc, dh, S * 0.14, S * 0.86, S * 0.76, S * 0.10, niello, 88, seed=23)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def _paint_dilihan_bilingual_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Dilihan & Shell slate/oxblood bilingual plaque: Izani straight strokes + rounded Jamtokku strokes."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    slate = (46, 50, 54)
    brass = (212, 166, 66)
    orange = (224, 122, 42)
    chalk = (238, 230, 214)
    dc.rectangle([14, 14, S - 14, S - 14], fill=slate, outline=brass, width=20)
    dh.rectangle([14, 14, S - 14, S - 14], outline=230, width=20)
    _draw_izani_line(dc, dh, S * 0.12, S * 0.88, S * 0.30, S * 0.11, orange, 228, seed=31)
    dc.line([(int(S * 0.14), S // 2), (int(S * 0.86), S // 2)], fill=brass, width=6)
    _draw_jamtokku_line(dc, dh, S * 0.14, S * 0.86, S * 0.70, S * 0.11, chalk, 218)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


# ===========================================================================================================
# 2. WAVE #3 PBR MATERIAL PALETTE (`core/materials/library/*` & `patterns/*`)
# ===========================================================================================================

def build_materials() -> Dict[str, PBRMatSpec]:
    return {
        # Iziz & Shared Imperial Materials
        "iziz_orange": PBRMatSpec("iziz_orange", "render.orange.worn", tint=(0.88, 0.48, 0.16), keep=0.42, rough_bias=0.04, metallic=0.0, tile_m=0.85, out_res=1024),
        "travertine": PBRMatSpec("travertine", "stone.travertine", tint=(0.86, 0.82, 0.74), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.90, out_res=1024),
        "basalt_dark": PBRMatSpec("basalt_dark", "stone.flag.basalt", tint=(0.34, 0.35, 0.37), keep=0.60, rough_bias=0.08, metallic=0.0, tile_m=0.85, out_res=1024),
        "walnut_wood": PBRMatSpec("walnut_wood", "wood.mahogany", tint=(0.46, 0.27, 0.16), keep=0.55, rough_bias=-0.02, metallic=0.0, tile_m=0.70, out_res=1024),
        "oak_heavy": PBRMatSpec("oak_heavy", "wood.medieval_wood", tint=(0.54, 0.40, 0.26), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.75, out_res=1024),
        "tarred_wood": PBRMatSpec("tarred_wood", "wood.tarred", tint=(0.28, 0.23, 0.19), keep=0.56, rough_bias=0.05, metallic=0.0, tile_m=0.80, out_res=1024),
        "iron_forged": PBRMatSpec("iron_forged", "metal.iron", tint=(0.28, 0.30, 0.33), keep=0.55, rough_bias=0.02, metallic=0.88, tile_m=0.55, out_res=1024),
        "steel_bright": PBRMatSpec("steel_bright", "metal.steel.hammered", tint=(0.68, 0.72, 0.76), keep=0.52, rough_bias=-0.08, metallic=0.93, tile_m=0.50, out_res=1024),
        "brass_gilt": PBRMatSpec("brass_gilt", "metal.brass.burnished", tint=(0.88, 0.68, 0.28), keep=0.48, rough_bias=-0.12, metallic=0.95, tile_m=0.45, out_res=1024),
        "copper_still": PBRMatSpec("copper_still", "metal.copper.mantra", tint=(0.82, 0.46, 0.25), keep=0.52, rough_bias=-0.08, metallic=0.93, tile_m=0.50, out_res=1024),
        "verdigris": PBRMatSpec("verdigris", "metal.bronze.verdigris", tint=(0.34, 0.60, 0.52), keep=0.56, rough_bias=0.04, metallic=0.62, tile_m=0.55, out_res=1024),
        "rope_hemp": PBRMatSpec("rope_hemp", "bark.cord.braided", tint=(0.72, 0.60, 0.40), keep=0.58, rough_bias=0.12, metallic=0.0, tile_m=0.35, out_res=1024),
        # Porta Marr (`#F2ECE1` warm plaster + azulejo)
        "marr_render": PBRMatSpec("marr_render", "plaster.white_stucco_02", tint=(0.95, 0.93, 0.88), keep=0.48, rough_bias=0.06, metallic=0.0, tile_m=0.90, out_res=1024),
        "marr_azulejo": PBRMatSpec("marr_azulejo", "patterns/marr/azulejo-maritime", tint=(0.94, 0.94, 0.96), keep=0.84, rough_bias=-0.16, metallic=0.0, tile_m=0.55, out_res=1024),
        # Pylon (`#EEEBE5` concrete/render + salvage cyan cell)
        "pylon_concrete": PBRMatSpec("pylon_concrete", "concrete.board", tint=(0.66, 0.64, 0.61), keep=0.60, rough_bias=0.08, metallic=0.0, tile_m=0.95, out_res=1024),
        "pylon_white": PBRMatSpec("pylon_white", "concrete.ancient", tint=(0.93, 0.92, 0.90), keep=0.48, rough_bias=0.04, metallic=0.0, tile_m=0.95, out_res=1024),
        "cyan_glow": PBRMatSpec("cyan_glow", "glass.moonglass", tint=(0.38, 0.88, 0.98), keep=0.35, rough_bias=-0.18, metallic=0.1, emissive_factor=[0.42, 1.45, 1.85], tile_m=0.40, out_res=1024),
        # Talia (`#F4F1EA` white limewash + damascene-niello)
        "talia_white": PBRMatSpec("talia_white", "plaster.white_stucco_02", tint=(0.96, 0.95, 0.92), keep=0.45, rough_bias=0.04, metallic=0.0, tile_m=0.90, out_res=1024),
        "talia_niello": PBRMatSpec("talia_niello", "patterns/talia/damascene-niello", tint=(0.32, 0.35, 0.40), keep=0.72, rough_bias=-0.12, metallic=0.90, tile_m=0.45, out_res=1024),
        # Dilihan (1/4 Jamtokku oxblood/red brick + jali + potash salt) & Shell/Eidolon
        "dil_oxblood_brick": PBRMatSpec("dil_oxblood_brick", "brick.oxblood", tint=(0.56, 0.22, 0.18), keep=0.62, rough_bias=0.08, metallic=0.0, tile_m=0.75, out_res=1024),
        "terracotta_jali": PBRMatSpec("terracotta_jali", "ceramic.terracotta", tint=(0.74, 0.38, 0.24), keep=0.58, rough_bias=0.08, metallic=0.0, tile_m=0.60, out_res=1024),
        "potash_salt": PBRMatSpec("potash_salt", "rock.halite.cut", tint=(0.93, 0.91, 0.87), keep=0.52, rough_bias=0.10, metallic=0.0, tile_m=0.50, out_res=1024),
        "sulfur_crust": PBRMatSpec("sulfur_crust", "ground.sulfur.crust", tint=(0.88, 0.78, 0.20), keep=0.62, rough_bias=0.08, metallic=0.0, tile_m=0.55, out_res=1024),
        "crab_chitin": PBRMatSpec("crab_chitin", "leather.chitin.carapace", tint=(0.58, 0.24, 0.15), keep=0.58, rough_bias=-0.08, metallic=0.08, tile_m=0.50, out_res=1024),
        "poppy_ampoule_glow": PBRMatSpec("poppy_ampoule_glow", "glass.moonglass", tint=(0.52, 0.42, 0.92), keep=0.35, rough_bias=-0.18, metallic=0.1, emissive_factor=[0.55, 0.38, 1.45], tile_m=0.35, out_res=1024),
        "ember_glow": PBRMatSpec("ember_glow", "ground.mushroom.glow", tint=(0.96, 0.48, 0.14), keep=0.35, rough_bias=-0.10, metallic=0.0, emissive_factor=[1.80, 0.62, 0.15], tile_m=0.40, out_res=1024),
        # Non-repeating epigraphic plaques
        "plaque_izani": PBRMatSpec("plaque_izani", "stone.travertine", tint=(0.90, 0.86, 0.78), keep=0.22, rough_bias=0.02, metallic=0.15, wrap_repeat=False, out_res=1024, painter=_paint_izani_sun_plaque),
        "plaque_talia": PBRMatSpec("plaque_talia", "stone.marble.calacatta", tint=(0.95, 0.94, 0.92), keep=0.22, rough_bias=0.02, metallic=0.15, wrap_repeat=False, out_res=1024, painter=_paint_talia_sun_giant_plaque),
        "plaque_dilihan": PBRMatSpec("plaque_dilihan", "wall.slate.coursed", tint=(0.40, 0.42, 0.44), keep=0.22, rough_bias=0.06, metallic=0.05, wrap_repeat=False, out_res=1024, painter=_paint_dilihan_bilingual_plaque),
    }


def _op_children(sid: str, op_pos: Tuple[float, float, float], col_size: Tuple[float, float, float]) -> List[SceneNodeSpec]:
    col = build_convex_box_collider(col_size, 0.0)
    return [
        SceneNodeSpec(name=f"{sid}-convcolonly", collider=col),
        SceneNodeSpec(name="Op_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Operator_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Player", translation=(op_pos[0], op_pos[1], op_pos[2] + 0.35)),
    ]


def _spoked_wheel_axis(
    mb: MultiMatMeshBuilder,
    rim_mat: str,
    hub_mat: str,
    radius: float,
    width: float,
    axis: str,
    center: Tuple[float, float, float],
    n_spokes: int = 6,
) -> None:
    """Complete load-bearing spoked wheel (rim + hub + radial spokes — zero floating rings!)."""
    cx, cy, cz = center
    if axis == "x":
        mb.add_annulus(rim_mat, radius - 0.036, radius, cx - width * 0.5, cx + width * 0.5, n_seg=18, axis="x", offset=(0.0, cy, cz))
        mb.add_cylinder(hub_mat, 0.056, 0.056, width * 1.4, n_seg=12, axis="x", center=center)
        for k in range(n_spokes):
            a = k * TAU / n_spokes
            mb.add_tube_between(rim_mat, center, (cx, cy + math.cos(a) * (radius - 0.03), cz + math.sin(a) * (radius - 0.03)), 0.014, 0.012, n_seg=6)
    elif axis == "z":
        mb.add_annulus(rim_mat, radius - 0.036, radius, cz - width * 0.5, cz + width * 0.5, n_seg=18, axis="z", offset=(cx, cy, 0.0))
        mb.add_cylinder(hub_mat, 0.056, 0.056, width * 1.4, n_seg=12, axis="z", center=center)
        for k in range(n_spokes):
            a = k * TAU / n_spokes
            mb.add_tube_between(rim_mat, center, (cx + math.cos(a) * (radius - 0.03), cy + math.sin(a) * (radius - 0.03), cz), 0.014, 0.012, n_seg=6)
    else:
        mb.add_annulus(rim_mat, radius - 0.036, radius, cy - width * 0.5, cy + width * 0.5, n_seg=18, axis="y", offset=(cx, 0.0, cz))
        mb.add_cylinder(hub_mat, 0.056, 0.056, width * 1.4, n_seg=12, axis="y", center=center)
        for k in range(n_spokes):
            a = k * TAU / n_spokes
            mb.add_tube_between(rim_mat, center, (cx + math.cos(a) * (radius - 0.03), cy, cz + math.sin(a) * (radius - 0.03)), 0.014, 0.012, n_seg=6)


# ===========================================================================================================
# 3. BUILD ALL 10 WAVE #3 HERO STATIONS (`godot/data/stations/iziz_vassals/<sid>.glb`)
# ===========================================================================================================

def build_all_10_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec]]:
    out: List[Tuple[str, SceneNodeSpec]] = []

    # ---------------------------------------------------------------------------------------------------------
    # 1. iziz_forgemaster_mech_gantry_winch_rig
    # ---------------------------------------------------------------------------------------------------------
    sid = "iziz_forgemaster_mech_gantry_winch_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("travertine", (3.00, 0.16, 2.20), (0.0, 0.08, 0.0))
    st.add_box("iziz_orange", (2.88, 0.06, 2.08), (0.0, 0.19, 0.0))
    # Twin A-frame cast-iron gantry legs at x = ±1.06 + overhead cross-girder at y = 2.44
    for sx in (-1.06, 1.06):
        st.add_box("iron_forged", (0.28, 0.12, 1.40), (sx, 0.28, 0.0))
        st.add_tube_between("iron_forged", (sx, 0.34, -0.56), (sx, 2.40, -0.10), 0.075, 0.065, n_seg=8)
        st.add_tube_between("iron_forged", (sx, 0.34, 0.56), (sx, 2.40, 0.10), 0.075, 0.065, n_seg=8)
        st.add_box("iziz_orange", (0.16, 0.10, 0.84), (sx, 1.28, 0.0))
        st.add_tube_between("iron_forged", (sx * 0.94, 1.98, 0.0), (sx * 0.62, 2.38, 0.0), 0.045, 0.045, n_seg=6)
    st.add_box("iron_forged", (2.46, 0.18, 0.28), (0.0, 2.46, 0.0))
    st.add_box("brass_gilt", (0.36, 0.14, 0.34), (0.0, 2.34, 0.0))  # Central overhead hoist trolley block
    st.add_quad_panel("plaque_izani", 0.56, 0.28, (0.0, 2.46, 0.148))
    # Side winch bearing cheek on left leg (-1.06, 1.12, 0.34) & right-side brazier anvil pot
    st.add_box("iron_forged", (0.14, 0.24, 0.24), (-1.14, 1.12, 0.34))
    st.add_cylinder("basalt_dark", 0.26, 0.24, 0.44, n_seg=12, center=(0.68, 0.44, -0.48))
    st.add_sphere("ember_glow", 0.18, center=(0.68, 0.68, -0.48), scale_xyz=(1.0, 0.45, 1.0))

    pv_winch = MultiMatMeshBuilder("Mesh_WinchDrum", mats)
    pv_winch.add_cylinder("steel_bright", 0.032, 0.032, 0.36, n_seg=10, axis="x", center=(0.05, 0.0, 0.0))
    _spoked_wheel_axis(pv_winch, "iziz_orange", "brass_gilt", 0.26, 0.05, "x", (-0.12, 0.0, 0.0), n_spokes=6)
    pv_winch.add_box("brass_gilt", (0.12, 0.03, 0.03), (-0.19, 0.20, 0.0))

    pv_hoist = MultiMatMeshBuilder("Mesh_MechActuatorHoist", mats)
    # Central steel hoist cable (y = -0.60 .. +0.04, within hypot(x,z)<=0.065 touching trolley at y=2.34!)
    pv_hoist.add_cylinder("steel_bright", 0.022, 0.022, 0.66, n_seg=10, center=(0.0, -0.29, 0.0))
    # Suspended Castra walker knee-actuator assembly (y_local = -1.35 .. -0.62 -> world y = 0.97 .. 1.70, well clear of Base!)
    pv_hoist.add_box("iziz_orange", (0.36, 0.26, 0.28), (0.0, -0.75, 0.0))
    pv_hoist.add_cylinder("brass_gilt", 0.14, 0.14, 0.36, n_seg=14, axis="x", center=(0.0, -0.98, 0.0))
    pv_hoist.add_cylinder("iron_forged", 0.10, 0.13, 0.34, n_seg=12, center=(0.0, -1.20, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_WinchDrum", translation=(-1.30, 1.12, 0.34), visual=pv_winch),
            SceneNodeSpec(name="Pivot_PullRope", translation=(0.0, 2.32, 0.0), visual=pv_hoist),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(0.68, 0.76, -0.48)),
        ] + _op_children(sid, (-0.30, 0.0, 1.38), (3.00, 2.58, 2.20))
    )))

    # ---------------------------------------------------------------------------------------------------------
    # 2. iziz_watch_hq_warrant_dispatch_press_rig (`Pivot_PlatenBlock` + sibling `Pivot_PullBar`!)
    # ---------------------------------------------------------------------------------------------------------
    sid = "iziz_watch_hq_warrant_dispatch_press_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("travertine", (2.10, 0.14, 1.60), (0.0, 0.07, 0.0))
    for sx in (-0.64, 0.64):
        for sz in (-0.42, 0.42):
            st.add_box("walnut_wood", (0.12, 0.72, 0.12), (sx, 0.50, sz))
        st.add_box("walnut_wood", (0.12, 0.10, 0.88), (sx, 0.30, 0.0))
    st.add_box("walnut_wood", (1.56, 0.12, 1.06), (0.0, 0.90, 0.0))  # Press table bed (top at y = 0.96)
    st.add_box("travertine", (0.64, 0.05, 0.52), (0.0, 0.985, 0.0))  # Lithographic warrant stone (top at y = 1.01)
    # Twin heavy walnut press-frame uprights at x = ±0.44 & arched bronze-mounted crosshead at y = 1.62..1.78
    for sx in (-0.44, 0.44):
        st.add_box("walnut_wood", (0.14, 0.82, 0.18), (sx, 1.37, 0.0))
    st.add_box("walnut_wood", (1.08, 0.18, 0.24), (0.0, 1.72, 0.0))
    st.add_cylinder("brass_gilt", 0.11, 0.11, 0.24, n_seg=16, center=(0.0, 1.72, 0.0))
    st.add_quad_panel("plaque_izani", 0.56, 0.15, (0.0, 1.72, 0.126))
    # Side sealing-wax brazier cup on right end of press table
    st.add_cylinder("brass_gilt", 0.11, 0.09, 0.14, n_seg=14, center=(0.58, 1.03, 0.24))
    st.add_sphere("ember_glow", 0.075, center=(0.58, 1.11, 0.24), scale_xyz=(1.0, 0.5, 1.0))

    pv_platen = MultiMatMeshBuilder("Mesh_PlatenBlock", mats)
    # Central bronze screw shaft (hypot(x,z)<=0.045, y = -0.22..+0.14 engages crosshead at y=1.60..1.74!)
    pv_platen.add_cylinder("brass_gilt", 0.042, 0.042, 0.42, n_seg=14, center=(0.0, -0.06, 0.0))
    # Heavy platen block at y = -0.32 (world y = 1.28 at rest, drops 0.08 -> 1.20, 19 cm clear above stone at 1.01 & 14 cm inside uprights!)
    pv_platen.add_box("iron_forged", (0.48, 0.09, 0.40), (0.0, -0.30, 0.0))
    pv_platen.add_cylinder("iziz_orange", 0.12, 0.14, 0.05, n_seg=14, center=(0.0, -0.23, 0.0))

    pv_bar = MultiMatMeshBuilder("Mesh_PullBar", mats)
    # Central collar seated on top of Base brass nut at y = 1.88 (world) + forward fly-bar oscillating ±0.48 rad
    pv_bar.add_cylinder("brass_gilt", 0.085, 0.085, 0.09, n_seg=16, center=(0.0, 0.0, 0.0))
    pv_bar.add_tube_between("steel_bright", (0.0, 0.09, 0.0), (0.0, 0.09, 0.62), 0.022, 0.020, n_seg=10)
    pv_bar.add_sphere("iziz_orange", 0.062, center=(0.0, 0.09, 0.64))
    pv_bar.add_tube_between("steel_bright", (0.0, 0.09, 0.0), (0.0, 0.09, -0.44), 0.022, 0.020, n_seg=10)
    pv_bar.add_sphere("brass_gilt", 0.058, center=(0.0, 0.09, -0.46))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_PlatenBlock", translation=(0.0, 1.60, 0.0), visual=pv_platen),
            SceneNodeSpec(name="Pivot_PullBar", translation=(0.0, 1.88, 0.0), visual=pv_bar),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(0.58, 1.15, 0.24)),
        ] + _op_children(sid, (0.0, 0.0, 1.18), (2.10, 2.02, 1.60))
    )))

    # ---------------------------------------------------------------------------------------------------------
    # 3. marr_navigators_greta_charta_orrery_rig
    # ---------------------------------------------------------------------------------------------------------
    sid = "marr_navigators_greta_charta_orrery_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("travertine", 1.08, 1.02, 0.16, n_seg=8, smooth=False, center=(0.0, 0.08, 0.0))
    st.add_cylinder("marr_azulejo", 0.62, 0.54, 0.72, n_seg=8, smooth=False, center=(0.0, 0.52, 0.0))
    st.add_cylinder("walnut_wood", 0.68, 0.64, 0.12, n_seg=8, smooth=False, center=(0.0, 0.94, 0.0))
    # 4 wrought-iron scrollwork buttress ribs & central brass spindle bearing column (top at y = 1.16)
    for k in range(4):
        a = k * TAU / 4.0 + math.pi / 4.0
        st.add_tube_between("iron_forged", (math.cos(a) * 0.82, 0.16, math.sin(a) * 0.82), (math.cos(a) * 0.52, 0.88, math.sin(a) * 0.52), 0.028, 0.024, n_seg=8)
    st.add_cylinder("brass_gilt", 0.14, 0.11, 0.18, n_seg=16, center=(0.0, 1.08, 0.0))
    # Front tide-gear journal boss protruding at (0.0, 0.62, 0.58)
    st.add_box("brass_gilt", (0.24, 0.24, 0.10), (0.0, 0.62, 0.58))
    st.add_quad_panel("plaque_izani", 0.36, 0.22, (0.0, 0.62, -0.60), rot=rot_y(math.pi))

    pv_globe = MultiMatMeshBuilder("Mesh_OrreryGlobe", mats)
    # Base spindle sleeve at y = 0.0 (world y = 1.18, contacts Base brass column at 1.17!)
    pv_globe.add_cylinder("brass_gilt", 0.068, 0.052, 0.24, n_seg=14, center=(0.0, 0.08, 0.0))
    # Elevated armillary Ring-Sea globe & oblique brass ecliptic rings centered at y_local = 0.52 (world y = 1.70, well above pedestal!)
    pv_globe.add_sphere("verdigris", 0.26, center=(0.0, 0.52, 0.0), n_seg=20, n_rings=12)
    pv_globe.add_torus("brass_gilt", 0.36, 0.018, n_maj=24, n_min=6, offset=(0.0, 0.52, 0.0), rot=rot_z(0.38))
    pv_globe.add_torus("copper_still", 0.42, 0.016, n_maj=24, n_min=6, axis="x", offset=(0.0, 0.52, 0.0))
    pv_globe.add_cylinder("brass_gilt", 0.022, 0.022, 0.86, n_seg=10, center=(0.0, 0.52, 0.0))
    pv_globe.add_sphere("iziz_orange", 0.055, center=(0.36 * math.cos(0.38), 0.52 + 0.36 * math.sin(0.38), 0.0))

    pv_vern = MultiMatMeshBuilder("Mesh_TideVernier", mats)
    pv_vern.add_cylinder("steel_bright", 0.028, 0.028, 0.16, n_seg=10, axis="z", center=(0.0, 0.0, -0.05))
    _spoked_wheel_axis(pv_vern, "brass_gilt", "copper_still", 0.20, 0.036, "z", (0.0, 0.0, 0.06), n_spokes=6)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Globe", translation=(0.0, 1.18, 0.0), visual=pv_globe),
            SceneNodeSpec(name="Pivot_Vernier", translation=(0.0, 0.62, 0.68), visual=pv_vern),
        ] + _op_children(sid, (0.0, 0.0, 1.32), (2.16, 2.20, 2.16))
    )))

    # ---------------------------------------------------------------------------------------------------------
    # 4. marr_xedaz_smuggler_watergate_portcullis_rig
    # ---------------------------------------------------------------------------------------------------------
    sid = "marr_xedaz_smuggler_watergate_portcullis_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("travertine", (2.90, 0.16, 1.50), (0.0, 0.08, 0.0))
    # Twin canal-gate ashlar & azulejo piers at x = ±0.96 (clear inner opening = 1.48 m, x = -0.74..+0.74!)
    for sx in (-0.96, 0.96):
        st.add_box("marr_render", (0.44, 2.24, 0.76), (sx, 1.28, 0.0))
        st.add_box("marr_azulejo", (0.36, 0.56, 0.80), (sx, 1.86, 0.0))
        st.add_box("tarred_wood", (0.12, 2.10, 0.18), (sx * 0.76, 1.21, 0.0))
    # Lintel arch beam spanning top (y = 2.40..2.72) + central chain sheave housing at (0.0, 2.46, 0.0)
    st.add_box("travertine", (2.56, 0.32, 0.88), (0.0, 2.56, 0.0))
    st.add_box("iron_forged", (0.32, 0.18, 0.32), (0.0, 2.38, 0.0))
    st.add_cylinder("brass_gilt", 0.056, 0.056, 0.18, n_seg=12, center=(0.0, 2.34, 0.0))
    st.add_quad_panel("plaque_izani", 0.64, 0.22, (0.0, 2.56, 0.448))
    # Right-pier winch journal boss at (0.96, 1.14, 0.44) & left-pier verdigris canal lantern
    st.add_box("iron_forged", (0.20, 0.22, 0.14), (0.96, 1.14, 0.44))
    st.add_tube_between("iron_forged", (-0.96, 1.92, 0.38), (-0.96, 2.04, 0.62), 0.022, 0.018, n_seg=8)
    st.add_cylinder("verdigris", 0.10, 0.08, 0.20, n_seg=8, center=(-0.96, 1.88, 0.62))
    st.add_sphere("ember_glow", 0.065, center=(-0.96, 1.88, 0.62))

    pv_gate = MultiMatMeshBuilder("Mesh_WatergatePortcullis", mats)
    # Central iron hoist chain (y = -0.44..+0.04, hypot(x,z)<=0.045 engaging Base sheave at y = 2.38!)
    pv_gate.add_cylinder("iron_forged", 0.032, 0.032, 0.52, n_seg=10, center=(0.0, -0.20, 0.0))
    # Wrought-iron portcullis grille: width 1.12 m (x = -0.56..+0.56 -> 11 cm clear of tarred guides at ±0.67!),
    # world y = 0.52..1.90 at rest (`±0.14 m` hoist stays >= 0.38 m above slab and >= 0.34 m below lintel!)
    for hy_g in (-0.52, -1.05, -1.56):
        pv_gate.add_box("iron_forged", (1.12, 0.06, 0.06), (0.0, hy_g, 0.0))
    for vx_g in (-0.50, -0.25, 0.0, 0.25, 0.50):
        pv_gate.add_cylinder("iron_forged", 0.022, 0.022, 1.24, n_seg=8, center=(vx_g, -1.08, 0.0))
        pv_gate.add_cylinder("brass_gilt", 0.026, 0.004, 0.12, n_seg=8, center=(vx_g, -1.76, 0.0))

    pv_crank = MultiMatMeshBuilder("Mesh_WatergateWinch", mats)
    pv_crank.add_cylinder("steel_bright", 0.028, 0.028, 0.20, n_seg=10, axis="z", center=(0.0, 0.0, -0.06))
    _spoked_wheel_axis(pv_crank, "iron_forged", "brass_gilt", 0.24, 0.04, "z", (0.0, 0.0, 0.07), n_spokes=6)
    pv_crank.add_cylinder("walnut_wood", 0.020, 0.020, 0.14, n_seg=8, axis="z", center=(0.18, 0.0, 0.15))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_CounterweightBlock", translation=(0.0, 2.36, 0.0), visual=pv_gate),
            SceneNodeSpec(name="Pivot_WindlassCrank", translation=(0.96, 1.14, 0.56), visual=pv_crank),
            SceneNodeSpec(name="Socket_LanternGlow", translation=(-0.96, 1.88, 0.62)),
        ] + _op_children(sid, (0.72, 0.0, 1.22), (2.90, 2.74, 1.50))
    )))

    # ---------------------------------------------------------------------------------------------------------
    # 5. marr_bodega_copper_rrom_alembic_mill_rig
    # ---------------------------------------------------------------------------------------------------------
    sid = "marr_bodega_copper_rrom_alembic_mill_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("travertine", (2.80, 0.14, 1.80), (0.0, 0.07, 0.0))
    # Left: whitewashed & azulejo-trimmed oxblood-brick rrom furnace (`x = -0.64`) + copper onion alembic dome
    st.add_cylinder("dil_oxblood_brick", 0.56, 0.52, 0.72, n_seg=16, center=(-0.64, 0.50, 0.0))
    st.add_annulus("marr_azulejo", 0.51, 0.55, 0.64, 0.84, n_seg=16, offset=(-0.64, 0.0, 0.0))
    st.add_box("iron_forged", (0.32, 0.28, 0.14), (-0.64, 0.34, 0.52))
    st.add_sphere("ember_glow", 0.13, center=(-0.64, 0.30, 0.54), scale_xyz=(1.0, 0.7, 0.5))
    st.add_lathe("copper_still", [(0.48, 0.86), (0.54, 1.10), (0.38, 1.38), (0.18, 1.58), (0.14, 1.70), (0.0, 1.70)], n_seg=20, offset=(-0.64, 0.0, 0.0))
    st.add_cylinder("brass_gilt", 0.11, 0.10, 0.12, n_seg=14, center=(-0.64, 1.74, 0.0))
    # Right: coopered oak condenser worm-tub on timber stand (`x = +0.68`) + arching copper swan-neck lyne arm
    for sx_t in (0.38, 0.98):
        for sz_t in (-0.28, 0.28):
            st.add_box("oak_heavy", (0.10, 0.42, 0.10), (sx_t, 0.35, sz_t))
    st.add_cylinder("oak_heavy", 0.46, 0.42, 0.86, n_seg=18, center=(0.68, 0.98, 0.0))
    for hy_h in (0.68, 0.98, 1.28):
        st.add_torus("verdigris", 0.45, 0.016, n_maj=18, n_min=5, offset=(0.68, hy_h, 0.0))
    # Copper lyne pipe curving off-axis (`z = -0.22`) from alembic neck into condenser worm-tub so agitator wheel clears it!
    st.add_polyline_taper(
        "copper_still",
        [(-0.52, 1.58, -0.14), (-0.20, 1.82, -0.24), (0.28, 1.72, -0.22), (0.62, 1.42, -0.10)],
        0.068,
        0.042,
        n_seg=12,
    )
    # Front brass distillate valve boss on worm-tub at (0.68, 0.78, 0.48)
    st.add_box("brass_gilt", (0.16, 0.16, 0.12), (0.68, 0.78, 0.48))

    pv_agit = MultiMatMeshBuilder("Mesh_MashAgitatorWheel", mats)
    pv_agit.add_cylinder("brass_gilt", 0.048, 0.048, 0.26, n_seg=12, center=(0.0, 0.10, 0.0))
    _spoked_wheel_axis(pv_agit, "brass_gilt", "copper_still", 0.24, 0.04, "y", (0.0, 0.24, 0.0), n_spokes=6)

    pv_valve = MultiMatMeshBuilder("Mesh_LyneValve", mats)
    pv_valve.add_cylinder("brass_gilt", 0.026, 0.026, 0.16, n_seg=10, axis="z", center=(0.0, 0.0, -0.05))
    _spoked_wheel_axis(pv_valve, "copper_still", "brass_gilt", 0.18, 0.032, "z", (0.0, 0.0, 0.06), n_spokes=5)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_WheelShaft", translation=(-0.64, 1.80, 0.0), visual=pv_agit),
            SceneNodeSpec(name="Pivot_LyneValve", translation=(0.68, 0.78, 0.58), visual=pv_valve),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(-0.64, 0.34, 0.62)),
        ] + _op_children(sid, (0.12, 0.0, 1.32), (2.80, 2.10, 1.80))
    )))

    # ---------------------------------------------------------------------------------------------------------
    # 6. pyl_monolith_breakers_shear_derrick_rig
    # ---------------------------------------------------------------------------------------------------------
    sid = "pyl_monolith_breakers_shear_derrick_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("pylon_concrete", (2.90, 0.16, 2.20), (0.0, 0.08, 0.0))
    # Rear-left braced kingpost mast (`(-0.68, y, -0.36)`) & white-rendered orange pill-niche capacitor bollard
    st.add_cylinder("iron_forged", 0.20, 0.17, 1.56, n_seg=14, center=(-0.68, 0.94, -0.36))
    for ba in (0.0, 0.5 * math.pi, math.pi):
        st.add_tube_between(
            "iron_forged",
            (-0.68 + math.cos(ba) * 0.56, 0.16, -0.36 + math.sin(ba) * 0.56),
            (-0.68, 1.18, -0.36),
            0.055,
            0.048,
            n_seg=8,
        )
    st.add_box("iron_forged", (0.16, 0.24, 0.24), (-0.88, 0.96, -0.36))  # Left flywheel journal boss
    # Salvage anvil chocks + Ancient alloy hull slab + orange-lined capacitor control bollard on right
    st.add_box("pylon_concrete", (0.96, 0.38, 0.76), (0.42, 0.35, 0.18))
    st.add_box("pylon_white", (0.84, 0.12, 0.58), (0.42, 0.60, 0.18))
    st.add_box("pylon_white", (0.52, 1.08, 0.44), (0.92, 0.70, -0.58))
    st.add_box("iziz_orange", (0.36, 0.72, 0.06), (0.92, 0.72, -0.35))
    st.add_cylinder("cyan_glow", 0.085, 0.085, 0.34, n_seg=14, center=(0.92, 0.72, -0.28))

    pv_jib = MultiMatMeshBuilder("Mesh_ShearDerrickJib", mats)
    # Slewing pintle sleeve at (0,0,0) -> world (-0.68, 1.74, -0.36) engaging top of Base kingpost (top at 1.72)!
    pv_jib.add_cylinder("iziz_orange", 0.15, 0.14, 0.24, n_seg=14, center=(0.0, 0.04, 0.0))
    pv_jib.add_cylinder("iron_forged", 0.09, 0.08, 0.58, n_seg=12, center=(0.0, 0.42, 0.0))
    # Inclined lattice derrick boom & tension tie-rod extending forward-right (+X/+Z, y stays >= 1.85 m world!)
    pv_jib.add_tube_between("iron_forged", (0.08, 0.12, 0.08), (1.05, 0.64, 0.58), 0.062, 0.048, n_seg=10)
    pv_jib.add_tube_between("steel_bright", (0.0, 0.66, 0.0), (1.02, 0.64, 0.56), 0.022, 0.022, n_seg=8)
    pv_jib.add_cylinder("brass_gilt", 0.09, 0.09, 0.08, n_seg=12, axis="x", center=(1.06, 0.58, 0.58))
    pv_jib.add_cylinder("steel_bright", 0.022, 0.022, 0.42, n_seg=8, center=(1.06, 0.34, 0.58))
    pv_jib.add_box("iziz_orange", (0.18, 0.16, 0.16), (1.06, 0.12, 0.58))

    pv_fly = MultiMatMeshBuilder("Mesh_ShearFlywheel", mats)
    pv_fly.add_cylinder("steel_bright", 0.032, 0.032, 0.24, n_seg=10, axis="x", center=(0.06, 0.0, 0.0))
    _spoked_wheel_axis(pv_fly, "iron_forged", "iziz_orange", 0.26, 0.05, "x", (-0.08, 0.0, 0.0), n_spokes=6)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Jib", translation=(-0.68, 1.74, -0.36), visual=pv_jib),
            SceneNodeSpec(name="Pivot_Flywheel", translation=(-1.04, 0.96, -0.36), visual=pv_fly),
            SceneNodeSpec(name="Socket_ArcGlow", translation=(0.92, 0.88, -0.22)),
        ] + _op_children(sid, (0.24, 0.0, 1.42), (2.90, 2.52, 2.20))
    )))

    # ---------------------------------------------------------------------------------------------------------
    # 7. tal_university_observatory_dome_refractor_rig
    # ---------------------------------------------------------------------------------------------------------
    sid = "tal_university_observatory_dome_refractor_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("travertine", 1.12, 1.06, 0.16, n_seg=8, smooth=False, center=(0.0, 0.08, 0.0))
    st.add_cylinder("talia_white", 0.48, 0.40, 1.04, n_seg=8, smooth=False, center=(0.0, 0.68, 0.0))
    st.add_cylinder("talia_niello", 0.52, 0.48, 0.12, n_seg=16, center=(0.0, 1.24, 0.0))
    st.add_quad_panel("plaque_talia", 0.36, 0.32, (0.0, 0.72, 0.485))
    # Wide equatorial brass fork mount: yoke base at y = 1.34 + twin trunnion arms at x = ±0.38 rising to y = 1.98!
    st.add_box("brass_gilt", (0.92, 0.12, 0.32), (0.0, 1.36, 0.0))
    for sx in (-0.38, 0.38):
        st.add_box("brass_gilt", (0.10, 0.64, 0.22), (sx, 1.70, 0.0))
        st.add_cylinder("talia_niello", 0.085, 0.085, 0.14, n_seg=14, axis="x", center=(sx, 1.94, 0.0))
    # Side RA worm-drive gear boss at (0.44, 1.12, 0.40)
    st.add_box("brass_gilt", (0.16, 0.18, 0.20), (0.44, 1.12, 0.40))

    pv_tel = MultiMatMeshBuilder("Mesh_RefractorTube", mats)
    # X-axis trunnion axle spanning x = -0.38..+0.38 (hypot(y,z)<=0.045 engages fork bearings!)
    pv_tel.add_cylinder("talia_niello", 0.040, 0.040, 0.80, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    # Long brass & damascene-niello refractor barrel (max radius 0.14 -> 24 cm clear of fork cheeks at ±0.38,
    # tilted 34 deg skyward so lower eyepiece stays > 1.48 m above floor & > 0.36 m clear of yoke base at 1.42!)
    r_tilt = rot_x(-0.58)
    pv_tel.add_cylinder("talia_niello", 0.15, 0.15, 0.28, n_seg=18, center=(0.0, 0.0, 0.0), rot=r_tilt)
    pv_tel.add_cylinder("brass_gilt", 0.125, 0.140, 1.68, n_seg=20, center=(0.0, 0.16 * math.sin(0.58), -0.16 * math.cos(0.58)), rot=rot_x(-(math.pi * 0.5 - 0.58)))
    # Objective dew-shield & glowing moonglass doublet lens at skyward end + brass eyepiece at observer end
    pv_tel.add_cylinder("cyan_glow", 0.128, 0.128, 0.06, n_seg=18, center=(0.0, 0.58, -0.84), rot=rot_x(-(math.pi * 0.5 - 0.58)))
    pv_tel.add_cylinder("brass_gilt", 0.055, 0.045, 0.22, n_seg=14, center=(0.0, -0.34, 0.50), rot=rot_x(-(math.pi * 0.5 - 0.58)))

    pv_ra = MultiMatMeshBuilder("Mesh_RAVernier", mats)
    pv_ra.add_cylinder("steel_bright", 0.028, 0.028, 0.22, n_seg=10, axis="z", center=(0.0, 0.0, -0.05))
    _spoked_wheel_axis(pv_ra, "brass_gilt", "talia_niello", 0.19, 0.032, "z", (0.0, 0.0, 0.08), n_spokes=6)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_ElevationTrunnion", translation=(0.0, 1.94, 0.0), visual=pv_tel),
            SceneNodeSpec(name="Pivot_Vernier", translation=(0.44, 1.12, 0.54), visual=pv_ra),
        ] + _op_children(sid, (0.0, 0.0, 1.36), (2.24, 2.65, 2.24))
    )))

    # ---------------------------------------------------------------------------------------------------------
    # 8. tal_east_gate_caravan_weighbridge_rig
    # ---------------------------------------------------------------------------------------------------------
    sid = "tal_east_gate_caravan_weighbridge_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("travertine", (3.00, 0.16, 1.70), (0.0, 0.08, 0.0))
    # Twin outer whitewashed Talia ashlar piers at x = ±1.18 + high lintel beam at y = 2.48
    for sx in (-1.18, 1.18):
        st.add_box("talia_white", (0.34, 2.24, 0.54), (sx, 1.28, 0.0))
        st.add_box("talia_niello", (0.38, 0.12, 0.58), (sx, 2.36, 0.0))
    st.add_box("talia_white", (2.82, 0.24, 0.56), (0.0, 2.54, 0.0))
    st.add_quad_panel("plaque_talia", 0.68, 0.20, (0.0, 2.54, 0.286))
    # Central Z-fulcrum clevis hanging down from lintel to y = 2.18 (cheeks at z = ±0.16 so beam sweeps cleanly between!)
    for sz in (-0.16, 0.16):
        st.add_box("talia_niello", (0.14, 0.34, 0.05), (0.0, 2.30, sz))
    # Fixed pan-guide brackets + tight bronze sleeves around suspension rods at x = ±0.72, z = 0.38
    for sx_g in (-0.72, 0.72):
        st.add_box("brass_gilt", (0.12, 0.12, 0.26), (sx_g, 2.38, 0.30))
        st.add_cylinder("brass_gilt", 0.048, 0.048, 0.14, n_seg=12, center=(sx_g, 2.32, 0.38))

    pv_beam = MultiMatMeshBuilder("Mesh_SteelyardBeam", mats)
    # Z-axis fulcrum journal spanning z = -0.17..+0.17 at (0,0,0) -> world (0, 2.18, 0)
    pv_beam.add_cylinder("steel_bright", 0.032, 0.032, 0.36, n_seg=10, axis="z", center=(0.0, 0.0, 0.0))
    # Graduated niello-steel balance beam along X (`x = -0.82..+0.82` at z = 0.0 -> 32 cm clear of pans at z = +0.38 & 19 cm clear of piers at ±1.01!)
    pv_beam.add_box("talia_niello", (1.64, 0.08, 0.06), (0.0, 0.0, 0.0))
    pv_beam.add_cylinder("brass_gilt", 0.05, 0.01, 0.16, n_seg=10, center=(0.0, 0.12, 0.0))
    for sx_b in (-0.76, 0.76):
        pv_beam.add_sphere("brass_gilt", 0.055, center=(sx_b, 0.0, 0.0))

    def _make_pan(mat_load: str, is_bale: bool) -> MultiMatMeshBuilder:
        pm = MultiMatMeshBuilder("Mesh_WeighPan", mats)
        # Central vertical suspension rod (y = -1.36..+0.04, within hypot(x,z)<=0.065 engaging Base guide at y = 2.34!)
        pm.add_cylinder("steel_bright", 0.020, 0.020, 1.42, n_seg=8, center=(0.0, -0.67, 0.0))
        pm.add_cylinder("brass_gilt", 0.24, 0.22, 0.05, n_seg=16, center=(0.0, -1.40, 0.0))
        if is_bale:
            pm.add_box(mat_load, (0.28, 0.20, 0.24), (0.0, -1.28, 0.0))
        else:
            pm.add_cylinder(mat_load, 0.10, 0.08, 0.18, n_seg=12, center=(0.0, -1.28, 0.0))
        return pm

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BalanceBeam", translation=(0.0, 2.18, 0.0), visual=pv_beam),
            SceneNodeSpec(name="Pivot_PanPivot_L", translation=(-0.72, 2.34, 0.38), visual=_make_pan("iziz_orange", True)),
            SceneNodeSpec(name="Pivot_PanPivot_R", translation=(0.72, 2.34, 0.38), visual=_make_pan("talia_niello", False)),
        ] + _op_children(sid, (0.0, 0.0, 1.24), (3.00, 2.68, 1.70))
    )))

    # ---------------------------------------------------------------------------------------------------------
    # 9. dil_salpan_potash_calciner_rake_rig (1/4 Jamtokku oxblood brick + 3/4 Iziz Vernacular)
    # ---------------------------------------------------------------------------------------------------------
    sid = "dil_salpan_potash_calciner_rake_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("travertine", (2.70, 0.14, 2.20), (0.0, 0.07, 0.0))
    # Calcining furnace body: warm Iziz/marr render lower walls + 1/4 Jamtokku oxblood brick quoins & coping + jali vent
    st.add_box("marr_render", (1.84, 0.62, 1.32), (0.0, 0.45, 0.10))
    st.add_box("dil_oxblood_brick", (1.92, 0.16, 1.40), (0.0, 0.84, 0.10))
    st.add_box("terracotta_jali", (0.56, 0.34, 0.06), (-0.48, 0.48, 0.77))
    st.add_box("iron_forged", (0.44, 0.34, 0.10), (0.16, 0.36, 0.76))
    st.add_sphere("ember_glow", 0.15, center=(0.16, 0.30, 0.78), scale_xyz=(1.1, 0.6, 0.5))
    st.add_quad_panel("plaque_dilihan", 0.48, 0.26, (-0.48, 0.50, -0.57), rot=rot_y(math.pi))
    # Shallow iron calcining pan on top (y = 0.92..1.04) filled with crystalline white potash salt (top at 1.02)
    st.add_box("iron_forged", (1.68, 0.10, 1.16), (0.0, 0.97, 0.10))
    st.add_box("potash_salt", (1.52, 0.06, 1.00), (0.0, 1.03, 0.10))
    # Rear oak A-frame rake gallows at z = -0.78 with X-trunnion cheeks at x = ±0.34, y = 1.62!
    for sx in (-0.34, 0.34):
        st.add_box("oak_heavy", (0.12, 1.56, 0.16), (sx, 0.92, -0.78))
        st.add_box("iron_forged", (0.14, 0.16, 0.18), (sx, 1.62, -0.78))
    # Front-right flue damper journal boss protruding forward of front furnace wall (`z = 0.84`) at (0.72, 0.52, 0.82)
    st.add_box("iron_forged", (0.18, 0.18, 0.16), (0.72, 0.52, 0.82))

    pv_rake = MultiMatMeshBuilder("Mesh_PotashRakeBeam", mats)
    # X-trunnion axle spanning x = -0.36..+0.36 at (0,0,0) -> world (0, 1.62, -0.78)
    pv_rake.add_cylinder("iron_forged", 0.036, 0.036, 0.76, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    # Timber & copper calciner rake sweep boom extending forward (+Z) over potash pan (stays >= 1.22 m world, 16 cm above pan!)
    pv_rake.add_box("oak_heavy", (0.12, 0.10, 1.66), (0.0, 0.0, 0.54))
    pv_rake.add_box("dil_oxblood_brick", (0.26, 0.20, 0.22), (0.0, 0.02, -0.26))  # Rear brick counterweight
    pv_rake.add_box("copper_still", (0.52, 0.08, 0.06), (0.0, -0.26, 1.18))
    pv_rake.add_tube_between("copper_still", (0.0, -0.02, 1.18), (0.0, -0.24, 1.18), 0.028, 0.028, n_seg=8)

    pv_flue = MultiMatMeshBuilder("Mesh_FlueDamperWheel", mats)
    pv_flue.add_cylinder("steel_bright", 0.028, 0.028, 0.22, n_seg=10, axis="z", center=(0.0, 0.0, -0.05))
    _spoked_wheel_axis(pv_flue, "iziz_orange", "iron_forged", 0.20, 0.036, "z", (0.0, 0.0, 0.08), n_spokes=6)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_SweepBeam", translation=(0.0, 1.62, -0.78), visual=pv_rake),
            SceneNodeSpec(name="Pivot_WindlassCrank", translation=(0.72, 0.52, 0.96), visual=pv_flue),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(0.16, 0.34, 0.84)),
        ] + _op_children(sid, (0.0, 0.0, 1.38), (2.70, 1.92, 2.20))
    )))

    # ---------------------------------------------------------------------------------------------------------
    # 10. shell_goto_sulfur_convoy_coaling_crane_rig
    # ---------------------------------------------------------------------------------------------------------
    sid = "shell_goto_sulfur_convoy_coaling_crane_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_dark", (2.90, 0.16, 2.20), (0.0, 0.08, 0.0))
    # Riveted iron slewing crane column at (-0.70, y, -0.34) + diagonal basalt/iron stays
    st.add_cylinder("iron_forged", 0.20, 0.17, 1.54, n_seg=14, center=(-0.70, 0.93, -0.34))
    for ba in (0.0, 0.5 * math.pi, math.pi):
        st.add_tube_between(
            "iron_forged",
            (-0.70 + math.cos(ba) * 0.56, 0.16, -0.34 + math.sin(ba) * 0.56),
            (-0.70, 1.16, -0.34),
            0.055,
            0.048,
            n_seg=8,
        )
    st.add_box("iron_forged", (0.16, 0.24, 0.24), (-0.90, 0.94, -0.34))  # Winch X-journal boss
    # Right-side riveted iron & basalt sulfur bunker bin heaped with yellow hydrothermal sulfur + Ruling #78 tally plaque
    st.add_box("iron_forged", (1.16, 0.62, 0.96), (0.54, 0.47, 0.16))
    st.add_sphere("sulfur_crust", 0.44, center=(0.54, 0.78, 0.16), scale_xyz=(1.1, 0.46, 0.88))
    st.add_quad_panel("plaque_dilihan", 0.54, 0.28, (0.54, 0.50, 0.648))

    pv_sjib = MultiMatMeshBuilder("Mesh_SulfurCraneJib", mats)
    pv_sjib.add_cylinder("iziz_orange", 0.15, 0.14, 0.24, n_seg=14, center=(0.0, 0.04, 0.0))
    pv_sjib.add_cylinder("iron_forged", 0.09, 0.08, 0.56, n_seg=12, center=(0.0, 0.40, 0.0))
    pv_sjib.add_tube_between("iron_forged", (0.08, 0.12, 0.08), (1.12, 0.66, 0.54), 0.062, 0.048, n_seg=10)
    pv_sjib.add_tube_between("rope_hemp", (0.0, 0.64, 0.0), (1.08, 0.66, 0.52), 0.022, 0.022, n_seg=8)
    pv_sjib.add_cylinder("iron_forged", 0.022, 0.022, 0.44, n_seg=8, center=(1.12, 0.40, 0.54))
    pv_sjib.add_cylinder("crab_chitin", 0.16, 0.12, 0.20, n_seg=12, center=(1.12, 0.14, 0.54))  # Suspended sulfur skip bucket

    pv_swinch = MultiMatMeshBuilder("Mesh_SulfurWinchDrum", mats)
    pv_swinch.add_cylinder("steel_bright", 0.032, 0.032, 0.24, n_seg=10, axis="x", center=(0.06, 0.0, 0.0))
    _spoked_wheel_axis(pv_swinch, "iron_forged", "brass_gilt", 0.26, 0.05, "x", (-0.08, 0.0, 0.0), n_spokes=6)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Jib", translation=(-0.70, 1.72, -0.34), visual=pv_sjib),
            SceneNodeSpec(name="Pivot_WinchDrum", translation=(-1.06, 0.94, -0.34), visual=pv_swinch),
        ] + _op_children(sid, (-0.18, 0.0, 1.38), (2.90, 2.52, 2.20))
    )))

    return out


# ===========================================================================================================
# 4. BUILD ALL 6 GROUNDED TRAILSIDE SETPIECES (`godot/data/props/world/iziz_vassals_trailside_kit.glb`)
# ===========================================================================================================

def build_all_6_setpieces(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    roots: List[SceneNodeSpec] = []

    def _finish_root(nm: str, mb: MultiMatMeshBuilder, col_size: Tuple[float, float, float], extra: Optional[List[SceneNodeSpec]] = None) -> None:
        all_p = np.vstack([np.vstack(v) for v in mb._pos.values()])
        min_y = float(all_p[:, 1].min())
        if abs(min_y) > 1e-6:
            for mk in mb._pos:
                for chunk in mb._pos[mk]:
                    chunk[:, 1] -= min_y
        ch = [SceneNodeSpec(name=f"{nm}-convcolonly", collider=build_convex_box_collider(col_size, 0.0))]
        if extra:
            ch.extend(extra)
        roots.append(SceneNodeSpec(name=nm, visual=mb, children=ch))

    # 1. Iziz_ImperialSunOrbMilestone
    nm = "Iziz_ImperialSunOrbMilestone"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("travertine", (1.50, 0.18, 1.50), (0.0, 0.09, 0.0))
    mb.add_box("travertine", (1.10, 0.22, 1.10), (0.0, 0.29, 0.0))
    mb.add_box("iziz_orange", (0.76, 1.44, 0.76), (0.0, 1.12, 0.0))
    mb.add_box("travertine", (0.92, 0.16, 0.92), (0.0, 1.92, 0.0))
    mb.add_quad_panel("plaque_izani", 0.56, 0.76, (0.0, 1.16, 0.386))
    # Crowned 3D gilt-bronze Sun-Orb & radial spikes on pedestal finial
    mb.add_cylinder("brass_gilt", 0.20, 0.14, 0.20, n_seg=16, center=(0.0, 2.10, 0.0))
    mb.add_torus("brass_gilt", 0.28, 0.030, n_maj=20, n_min=6, axis="z", offset=(0.0, 2.48, 0.0))
    mb.add_sphere("brass_gilt", 0.14, center=(0.0, 2.48, 0.0))
    for k in range(8):
        a = k * TAU / 8.0
        mb.add_tube_between("brass_gilt", (0.0, 2.48, 0.0), (math.cos(a) * 0.38, 2.48 + math.sin(a) * 0.38, 0.0), 0.022, 0.006, n_seg=6)
    _finish_root(nm, mb, (1.50, 2.86, 1.50))

    # 2. Marr_CistalEstuaryGaritaBeacon
    nm = "Marr_CistalEstuaryGaritaBeacon"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("travertine", 0.98, 0.88, 0.24, n_seg=8, smooth=False, center=(0.0, 0.12, 0.0))
    mb.add_lathe("travertine", [(0.86, 0.24), (0.58, 0.72), (0.82, 1.08)], n_seg=8, smooth_radial=False)
    mb.add_cylinder("marr_render", 0.80, 0.80, 1.24, n_seg=8, smooth=False, center=(0.0, 1.70, 0.0))
    mb.add_annulus("marr_azulejo", 0.78, 0.83, 1.10, 1.38, n_seg=8, smooth=False)
    # 4 wrought-iron scrollwork corbel ribs + verdigris ogee dome + glowing lantern turret
    for k in range(4):
        a = k * TAU / 4.0
        mb.add_tube_between("iron_forged", (math.cos(a) * 0.58, 0.68, math.sin(a) * 0.58), (math.cos(a) * 0.82, 1.12, math.sin(a) * 0.82), 0.032, 0.026, n_seg=6)
        mb.add_cylinder("iron_forged", 0.024, 0.024, 0.44, n_seg=8, center=(math.cos(a) * 0.36, 2.66, math.sin(a) * 0.36))
    mb.add_lathe("verdigris", [(0.86, 2.32), (0.72, 2.46), (0.44, 2.50), (0.0, 2.50)], n_seg=8, smooth_radial=False)
    mb.add_sphere("ember_glow", 0.20, center=(0.0, 2.66, 0.0))
    mb.add_lathe("verdigris", [(0.46, 2.88), (0.22, 3.12), (0.04, 3.30), (0.0, 3.34)], n_seg=12)
    _finish_root(nm, mb, (1.96, 3.34, 1.96), [SceneNodeSpec(name="Socket_BeaconGlow", translation=(0.0, 2.66, 0.0))])

    # 3. Pylon_MonolithSalvageTitheBoundary
    nm = "Pylon_MonolithSalvageTitheBoundary"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("pylon_concrete", (1.60, 0.18, 1.10), (0.0, 0.09, 0.0))
    mb.add_box("pylon_white", (1.08, 2.28, 0.52), (0.0, 1.32, 0.0))
    # Recessed orange pill-niche & bolted gunmetal salvage girder with glowing cyan capacitor cell
    mb.add_box("iziz_orange", (0.64, 1.48, 0.08), (0.0, 1.32, 0.24))
    mb.add_cylinder("iziz_orange", 0.32, 0.32, 0.08, n_seg=16, axis="z", center=(0.0, 2.06, 0.24))
    mb.add_cylinder("cyan_glow", 0.11, 0.11, 0.44, n_seg=14, center=(0.0, 1.56, 0.30))
    mb.add_box("iron_forged", (0.28, 0.08, 0.16), (0.0, 1.32, 0.30))
    mb.add_box("iron_forged", (0.28, 0.08, 0.16), (0.0, 1.80, 0.30))
    mb.add_quad_panel("plaque_izani", 0.52, 0.34, (0.0, 0.88, 0.286))
    for sx in (-0.64, 0.64):
        mb.add_tube_between("iron_forged", (sx, 0.18, 0.32), (sx * 0.80, 1.86, 0.0), 0.042, 0.036, n_seg=8)
    _finish_root(nm, mb, (1.60, 2.48, 1.10), [SceneNodeSpec(name="Socket_CellGlow", translation=(0.0, 1.56, 0.36))])

    # 4. Talia_SunAndGiantPassArchShrine
    nm = "Talia_SunAndGiantPassArchShrine"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("travertine", (2.10, 0.20, 1.30), (0.0, 0.10, 0.0))
    for sx in (-0.72, 0.72):
        mb.add_cylinder("talia_white", 0.18, 0.16, 1.68, n_seg=14, center=(sx, 1.04, 0.0))
        mb.add_box("talia_niello", (0.42, 0.12, 0.42), (sx, 1.94, 0.0))
    # Rear whitewashed apse wall + Sun-and-Giant tympanum plaque + barrel-vaulted arch canopy + stone altar lamp
    mb.add_box("talia_white", (1.26, 1.78, 0.22), (0.0, 1.09, -0.34))
    mb.add_quad_panel("plaque_talia", 0.86, 0.72, (0.0, 1.38, -0.224))
    mb.add_lathe("talia_white", [(0.86, -0.46), (0.94, -0.46), (0.94, 0.46), (0.86, 0.46)], n_seg=16, axis="z", theta0=-0.5 * math.pi, theta1=0.5 * math.pi, rot=rot_z(0.5 * math.pi), offset=(0.0, 2.00, 0.0))
    mb.add_box("talia_white", (1.88, 0.16, 0.94), (0.0, 2.04, 0.0))
    mb.add_box("travertine", (0.64, 0.62, 0.46), (0.0, 0.51, 0.04))
    mb.add_sphere("ember_glow", 0.075, center=(0.0, 0.86, 0.08))
    _finish_root(nm, mb, (2.10, 2.88, 1.30), [SceneNodeSpec(name="Socket_ShrineLamp", translation=(0.0, 0.88, 0.08))])

    # 5. Dilihan_AidolRepublicContrabandPost
    nm = "Dilihan_AidolRepublicContrabandPost"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("travertine", (2.00, 0.16, 1.40), (0.0, 0.08, 0.0))
    # 1/4 Jamtokku oxblood brick + 3/4 Iziz render customs stele & timber shade hood
    mb.add_box("dil_oxblood_brick", (0.78, 0.54, 0.48), (-0.46, 0.43, -0.14))
    mb.add_box("marr_render", (0.72, 1.18, 0.42), (-0.46, 1.29, -0.14))
    mb.add_box("iziz_orange", (0.88, 0.12, 0.62), (-0.46, 1.94, -0.14))
    mb.add_quad_panel("plaque_dilihan", 0.54, 0.68, (-0.46, 1.32, 0.076))
    # Right: seized Aidol contraband strongbox on brick bench + porous terracotta zeer cooling jar in timber tripod
    mb.add_box("dil_oxblood_brick", (0.82, 0.36, 0.58), (0.44, 0.34, 0.04))
    mb.add_box("walnut_wood", (0.54, 0.28, 0.38), (0.36, 0.66, 0.04))
    mb.add_box("brass_gilt", (0.56, 0.04, 0.40), (0.36, 0.80, 0.04))
    mb.add_lathe("terracotta_jali", [(0.0, 0.52), (0.14, 0.56), (0.19, 0.74), (0.11, 0.92), (0.13, 0.98), (0.0, 0.98)], n_seg=16, offset=(0.74, 0.0, 0.28))
    for k in range(3):
        a = k * TAU / 3.0
        mb.add_tube_between("oak_heavy", (0.74 + math.cos(a) * 0.22, 0.16, 0.28 + math.sin(a) * 0.22), (0.74 + math.cos(a) * 0.15, 0.72, 0.28 + math.sin(a) * 0.15), 0.024, 0.020, n_seg=6)
    _finish_root(nm, mb, (2.00, 2.04, 1.40))

    # 6. Shell_SteampitsSulfurPeonWarningPost
    nm = "Shell_SteampitsSulfurPeonWarningPost"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("basalt_dark", (1.70, 0.16, 1.30), (0.0, 0.08, 0.0))
    mb.add_rock_boulder("sulfur_crust", (0.44, 0.24, 0.38), 0.16, cx=-0.46, cz=0.14, seed=78)
    # Riveted iron gallows post + crossarm + Ruling #78 debt-peonage slate + taut iron chains suspending Land-Crab carapace gong!
    mb.add_box("iron_forged", (0.18, 2.24, 0.18), (0.28, 1.28, -0.10))
    mb.add_box("iron_forged", (1.28, 0.14, 0.16), (-0.18, 2.32, -0.10))
    mb.add_tube_between("iron_forged", (0.20, 1.82, -0.10), (-0.22, 2.26, -0.10), 0.036, 0.032, n_seg=6)
    mb.add_box("basalt_dark", (0.62, 0.74, 0.06), (0.28, 1.34, 0.02))
    mb.add_quad_panel("plaque_dilihan", 0.54, 0.66, (0.28, 1.34, 0.056))
    # Taut suspension chains from crossarm (-0.54, 2.26, -0.10) to curved Land-Crab carapace horn gong
    for dx_c in (-0.14, 0.14):
        mb.add_tube_between("iron_forged", (-0.54 + dx_c, 2.26, -0.10), (-0.54 + dx_c * 0.8, 1.72, -0.10), 0.016, 0.016, n_seg=6)
    mb.add_torus("crab_chitin", 0.24, 0.068, n_maj=16, n_min=8, axis="z", arc0=0.15 * math.pi, arc1=1.45 * math.pi, offset=(-0.54, 1.56, -0.10))
    mb.add_cylinder("brass_gilt", 0.085, 0.065, 0.08, n_seg=12, center=(-0.32, 1.66, -0.10))
    _finish_root(nm, mb, (1.70, 2.42, 1.30))

    return roots


# ===========================================================================================================
# 5. BUILD ALL 3 GROUNDED 1K PBR TRADE CARGO `.glb` PROPS (`godot/data/props/trade/*.glb`, `min_y == 0.0000`)
# ===========================================================================================================

def _socket_quat_from_normal(
    outward_nrm: Tuple[float, float, float],
    up_hint: Tuple[float, float, float] = (0.0, 1.0, 0.0),
) -> List[float]:
    z_ax = np.asarray(outward_nrm, dtype=np.float64)
    zn = float(np.linalg.norm(z_ax))
    z_ax = np.array([0.0, 0.0, 1.0], dtype=np.float64) if zn < 1e-9 else (z_ax / zn)
    up = np.asarray(up_hint, dtype=np.float64)
    if abs(float(np.dot(z_ax, up))) > 0.94 * max(float(np.linalg.norm(up)), 1e-6):
        up = np.array([0.0, 0.0, -1.0], dtype=np.float64) if z_ax[1] > 0.0 else np.array([0.0, 0.0, 1.0], dtype=np.float64)
    x_ax = np.cross(up, z_ax)
    x_ax /= max(float(np.linalg.norm(x_ax)), 1e-9)
    y_ax = np.cross(z_ax, x_ax)
    y_ax /= max(float(np.linalg.norm(y_ax)), 1e-9)
    m = np.column_stack([x_ax, y_ax, z_ax])
    tr = float(np.trace(m))
    if tr > 0.0:
        s = math.sqrt(tr + 1.0) * 2.0
        q = np.array([(m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s, 0.25 * s])
    else:
        i = int(np.argmax(np.diag(m)))
        if i == 0:
            s = math.sqrt(max(1e-12, 1.0 + m[0, 0] - m[1, 1] - m[2, 2])) * 2.0
            q = np.array([0.25 * s, (m[0, 1] + m[1, 0]) / s, (m[0, 2] + m[2, 0]) / s, (m[2, 1] - m[1, 2]) / s])
        elif i == 1:
            s = math.sqrt(max(1e-12, 1.0 + m[1, 1] - m[0, 0] - m[2, 2])) * 2.0
            q = np.array([(m[0, 1] + m[1, 0]) / s, 0.25 * s, (m[1, 2] + m[2, 1]) / s, (m[0, 2] - m[2, 0]) / s])
        else:
            s = math.sqrt(max(1e-12, 1.0 + m[2, 2] - m[0, 0] - m[1, 1])) * 2.0
            q = np.array([(m[0, 2] + m[2, 0]) / s, (m[1, 2] + m[2, 1]) / s, 0.25 * s, (m[1, 0] - m[0, 1]) / s])
    q /= max(float(np.linalg.norm(q)), 1e-12)
    return [round(float(q[0]), 6), round(float(q[1]), 6), round(float(q[2]), 6), round(float(q[3]), 6)]


def _export_trade_cargo_glb(
    out_path: Path,
    cargo_id: str,
    mb: MultiMatMeshBuilder,
    mat_specs: Dict[str, PBRMatSpec],
    front_xyz: Tuple[float, float, float],
    top_xyz: Tuple[float, float, float],
    tie_xyz: Tuple[float, float, float],
) -> Tuple[int, int, np.ndarray, np.ndarray]:
    """Exports grounded (`min_y == 0.0000`) 1K PBR trade cargo GLB with standardized cultural packaging sockets."""
    # Exact resting floor normalization BEFORE compiling primitives & placing sockets
    all_raw = np.vstack([np.vstack(v) for v in mb._pos.values()])
    min_y = float(all_raw[:, 1].min())
    cx = 0.5 * float(all_raw[:, 0].min() + all_raw[:, 0].max())
    cz = 0.5 * float(all_raw[:, 2].min() + all_raw[:, 2].max())
    for mk in mb._pos:
        for chunk in mb._pos[mk]:
            chunk[:, 0] -= cx
            chunk[:, 1] -= min_y
            chunk[:, 2] -= cz

    prims = mb.compile_primitives()
    used_mat_names = []
    for p in prims:
        mn = str(p["material"])
        if mn not in used_mat_names:
            used_mat_names.append(mn)
    spec_by_mat = {f"mat_{s.name}": s for s in mat_specs.values()}

    bin_chunks: List[bytes] = []
    bvs: List[Dict[str, Any]] = []
    accs: List[Dict[str, Any]] = []
    byte_off = 0

    def _app_bv(raw: bytes, target: Optional[int] = None) -> int:
        nonlocal byte_off
        pad = (4 - (len(raw) % 4)) % 4
        bv: Dict[str, Any] = {"buffer": 0, "byteOffset": byte_off, "byteLength": len(raw)}
        if target is not None:
            bv["target"] = target
        idx_b = len(bvs)
        bvs.append(bv)
        bin_chunks.append(raw + (b"\x00" * pad))
        byte_off += len(raw) + pad
        return idx_b

    def _app_acc(arr: np.ndarray, ctype: int, atype: str, target: int, minmax: bool = False) -> int:
        bvi = _app_bv(np.ascontiguousarray(arr).tobytes(), target=target)
        acc: Dict[str, Any] = {"bufferView": bvi, "byteOffset": 0, "componentType": ctype, "count": int(len(arr)), "type": atype}
        if minmax:
            acc["min"] = [float(v) for v in arr.min(axis=0)]
            acc["max"] = [float(v) for v in arr.max(axis=0)]
        ai = len(accs)
        accs.append(acc)
        return ai

    samplers = [
        {"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497},
        {"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071},
    ]
    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []
    materials: List[Dict[str, Any]] = []
    mat_idx_map: Dict[str, int] = {}

    for mn in used_mat_names:
        ms = spec_by_mat[mn]
        alb_j, orm_j, nrm_j = bake_pbr_textures(ms)
        si = 0 if ms.wrap_repeat else 1
        t_idxs = []
        for sfx, jb in (("albedo", alb_j), ("orm", orm_j), ("normal", nrm_j)):
            bvi = _app_bv(jb, None)
            imi = len(images)
            images.append({"name": f"{ms.name}_{sfx}", "bufferView": bvi, "mimeType": "image/jpeg"})
            txi = len(textures)
            textures.append({"sampler": si, "source": imi})
            t_idxs.append(txi)
        m_ent: Dict[str, Any] = {
            "name": mn,
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": t_idxs[0]},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": t_idxs[1]},
            },
            "normalTexture": {"index": t_idxs[2], "scale": 1.0},
            "occlusionTexture": {"index": t_idxs[1], "strength": 0.86},
            "doubleSided": False,
        }
        if ms.emissive_factor is not None:
            m_ent["emissiveFactor"] = [float(x) for x in ms.emissive_factor]
            m_ent["emissiveTexture"] = {"index": t_idxs[0]}
        mat_idx_map[mn] = len(materials)
        materials.append(m_ent)

    g_prims = []
    tot_tris = 0
    pts_all = []
    for p in prims:
        pos, idx = p["pos"], p["idx"]
        pts_all.append(pos)
        tot_tris += len(idx) // 3
        g_prims.append({
            "attributes": {
                "POSITION": _app_acc(pos, 5126, "VEC3", 34962, minmax=True),
                "NORMAL": _app_acc(p["nrm"], 5126, "VEC3", 34962),
                "TANGENT": _app_acc(p["tan"], 5126, "VEC4", 34962),
                "TEXCOORD_0": _app_acc(p["uv"], 5126, "VEC2", 34962),
            },
            "indices": _app_acc(idx.astype(np.uint16), 5123, "SCALAR", 34963),
            "material": mat_idx_map[str(p["material"])],
            "mode": 4,
        })

    q_front = _socket_quat_from_normal((0.0, 0.0, 1.0), (0.0, 1.0, 0.0))
    q_top = _socket_quat_from_normal((0.0, 1.0, 0.0), (0.0, 0.0, -1.0))
    q_tie = _socket_quat_from_normal((0.7071, 0.0, 0.7071), (0.0, 1.0, 0.0))
    socket_defs = [
        ("Socket_Emblem_Front", front_xyz, q_front),
        ("Socket_Seal_Top", top_xyz, q_top),
        ("Socket_Flourish_Tie", tie_xyz, q_tie),
        ("Socket_Emblem", front_xyz, q_front),
        ("Socket_Seal", top_xyz, q_top),
        ("Socket_Flourish", tie_xyz, q_tie),
        ("Socket_ShippingTag", front_xyz, q_front),
        ("Socket_CultureSeal", top_xyz, q_top),
        ("Socket_TrimCloth", tie_xyz, q_tie),
    ]
    nodes: List[Dict[str, Any]] = [{"name": cargo_id, "mesh": 0}]
    ch_idxs = []
    for snm, sxyz, sq in socket_defs:
        ci = len(nodes)
        ch_idxs.append(ci)
        nodes.append({"name": snm, "translation": [round(float(c), 5) for c in sxyz], "rotation": sq})
    nodes[0]["children"] = ch_idxs

    gltf_d = {
        "asset": {"version": "2.0", "generator": "build_iziz_vassals_stations_and_setpieces.py"},
        "scene": 0,
        "scenes": [{"name": cargo_id, "nodes": [0]}],
        "nodes": nodes,
        "meshes": [{"name": f"{cargo_id}_mesh", "primitives": g_prims}],
        "materials": materials,
        "textures": textures,
        "images": images,
        "samplers": samplers,
        "accessors": accs,
        "bufferViews": bvs,
        "buffers": [{"byteLength": byte_off}],
    }
    js = json.dumps(gltf_d, separators=(",", ":"), allow_nan=False).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    bin_b = b"".join(bin_chunks)
    total_len = 28 + len(js) + len(bin_b)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, total_len)
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(bin_b), 0x004E4942) + bin_b
    )
    assert_glb_100pct_pbr(out_path)
    p_cat = np.vstack(pts_all)
    return tot_tris, total_len, p_cat.min(axis=0), p_cat.max(axis=0)


def build_all_3_trade_cargo(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, int, np.ndarray, np.ndarray]]:
    results = []

    # 1. marr_rrom_puncheon_cask.glb (`~0.50 x 0.42 x 0.44 m`, horizontal coopered Porta Marr rrom cask on tarred chocks)
    cid = "marr_rrom_puncheon_cask"
    mb = MultiMatMeshBuilder(cid, mats)
    for sx in (-0.15, 0.15):
        mb.add_box("tarred_wood", (0.07, 0.08, 0.38), (sx, 0.04, 0.0))
    # Horizontal bilged oak puncheon along X (`x = -0.24..+0.24`, centered at y = 0.24)
    mb.add_lathe(
        "oak_heavy",
        [(0.0, -0.24), (0.16, -0.24), (0.195, -0.10), (0.200, 0.0), (0.195, 0.10), (0.16, 0.24), (0.0, 0.24)],
        n_seg=18,
        axis="x",
        offset=(0.0, 0.24, 0.0),
    )
    for hx, hr, hm in ((-0.19, 0.175, "verdigris"), (-0.08, 0.198, "brass_gilt"), (0.08, 0.198, "brass_gilt"), (0.19, 0.175, "verdigris")):
        mb.add_annulus(hm, hr - 0.006, hr + 0.008, hx - 0.014, hx + 0.014, n_seg=18, axis="x", offset=(0.0, 0.24, 0.0))
    # Top orange-wax bung & front azulejo guild tally plaque
    mb.add_cylinder("iziz_orange", 0.032, 0.028, 0.030, n_seg=12, center=(0.0, 0.445, 0.0))
    mb.add_box("marr_azulejo", (0.13, 0.085, 0.014), (0.0, 0.24, 0.198))
    tris, nbytes, bmin, bmax = _export_trade_cargo_glb(
        TRADE_OUT_DIR / f"{cid}.glb", cid, mb, mats,
        front_xyz=(0.0, 0.24, 0.203), top_xyz=(0.0, 0.458, 0.0), tie_xyz=(0.19, 0.36, 0.13),
    )
    assert abs(float(bmin[1])) <= 1e-4 and 250 <= tris <= 1400, f"{cid}: min_y={bmin[1]}, tris={tris}"
    results.append((cid, tris, bmin, bmax))

    # 2. dilihan_potash_salt_cask.glb (`~0.44 x 0.44 x 0.48 m`, upright copper-hooped oxblood-lined Salpan Dellu potash cask)
    cid = "dilihan_potash_salt_cask"
    mb = MultiMatMeshBuilder(cid, mats)
    mb.add_lathe(
        "oak_heavy",
        [(0.0, 0.0), (0.175, 0.0), (0.210, 0.14), (0.212, 0.28), (0.186, 0.45), (0.162, 0.45), (0.162, 0.40), (0.0, 0.40)],
        n_seg=18,
    )
    for hy, hr in ((0.07, 0.194), (0.23, 0.214), (0.39, 0.195)):
        mb.add_annulus("copper_still", hr - 0.005, hr + 0.008, hy - 0.014, hy + 0.014, n_seg=18)
    mb.add_annulus("dil_oxblood_brick", 0.152, 0.178, 0.435, 0.462, n_seg=18)
    mb.add_sphere("potash_salt", 0.152, center=(0.0, 0.425, 0.0), n_seg=14, n_rings=6, scale_xyz=(1.0, 0.38, 1.0))
    mb.add_quad_panel("plaque_dilihan", 0.13, 0.085, (0.0, 0.23, 0.216))
    tris, nbytes, bmin, bmax = _export_trade_cargo_glb(
        TRADE_OUT_DIR / f"{cid}.glb", cid, mb, mats,
        front_xyz=(0.0, 0.23, 0.214), top_xyz=(0.0, 0.480, 0.0), tie_xyz=(0.145, 0.39, 0.145),
    )
    assert abs(float(bmin[1])) <= 1e-4 and 250 <= tris <= 1400, f"{cid}: min_y={bmin[1]}, tris={tris}"
    results.append((cid, tris, bmin, bmax))

    # 3. eidolon_sky_poppy_ampoule_crate.glb (`~0.52 x 0.38 x 0.36 m`, brass-bound walnut apothecary crate w/ 6 glowing ampoules)
    cid = "eidolon_sky_poppy_ampoule_crate"
    mb = MultiMatMeshBuilder(cid, mats)
    mb.add_box("walnut_wood", (0.50, 0.20, 0.36), (0.0, 0.10, 0.0))
    for sx in (-0.242, 0.242):
        for sz in (-0.172, 0.172):
            mb.add_box("brass_gilt", (0.028, 0.206, 0.028), (sx, 0.103, sz))
    # Partition dividers + 6 brass-capped sky-poppy moonglass ampoules (3x2 grid)
    mb.add_box("oak_heavy", (0.44, 0.02, 0.30), (0.0, 0.195, 0.0))
    for ax in (-0.14, 0.0, 0.14):
        for az in (-0.068, 0.068):
            mb.add_cylinder("poppy_ampoule_glow", 0.032, 0.032, 0.085, n_seg=10, center=(ax, 0.238, az))
            mb.add_cylinder("brass_gilt", 0.022, 0.016, 0.024, n_seg=10, center=(ax, 0.292, az))
    # Angled propped apothecary lid at rear + front Izani seal plaque
    mb.add_box("walnut_wood", (0.50, 0.026, 0.24), (0.0, 0.285, -0.115), rot=rot_x(-0.56))
    mb.add_quad_panel("plaque_izani", 0.14, 0.085, (0.0, 0.115, 0.183))
    tris, nbytes, bmin, bmax = _export_trade_cargo_glb(
        TRADE_OUT_DIR / f"{cid}.glb", cid, mb, mats,
        front_xyz=(0.0, 0.115, 0.182), top_xyz=(0.0, 0.335, -0.105), tie_xyz=(0.24, 0.20, 0.17),
    )
    assert abs(float(bmin[1])) <= 1e-4 and 250 <= tris <= 1400, f"{cid}: min_y={bmin[1]}, tris={tris}"
    results.append((cid, tris, bmin, bmax))

    return results


def main() -> None:
    print("=== Wave #3 (Iziz & Vassals): Building 10 Hero Stations + 6 Trailside Setpieces + 3 Trade Cargo GLBs ===")
    mats = build_materials()

    # 1. 10 Hero Stations
    STATION_OUT_DIR.mkdir(parents=True, exist_ok=True)
    stations = build_all_10_stations(mats)
    assert len(stations) == 10
    for idx, (sid, root) in enumerate(stations, 1):
        max_gap, min_clr = audit_station_16_phases_connected(sid, root)
        glb_p = STATION_OUT_DIR / f"{sid}.glb"
        tris, nbytes, _ = export_pbr_setpieces_glb(glb_p, sid, [root], mats, "build_iziz_vassals_stations_and_setpieces.py")
        assert_glb_100pct_pbr(glb_p)
        print(
            f"  [STATION {idx:2d}/10] {glb_p.name:<48} | {tris:5d} tris | "
            f"joint_gap={max_gap * 100.0:4.1f}cm | sweep_clr={min_clr * 100.0:4.1f}cm | {nbytes / 1024.0:6.1f} KB"
        )

    # 2. 6 Trailside Setpieces
    setpieces = build_all_6_setpieces(mats)
    assert len(setpieces) == 6
    tot_tris, tot_bytes, sp_stats = export_pbr_setpieces_glb(
        SETPIECE_OUT_GLB, "IzizVassalsTrailsideKit", setpieces, mats, "build_iziz_vassals_stations_and_setpieces.py"
    )
    assert_glb_100pct_pbr(SETPIECE_OUT_GLB)
    for nm, r_tris, bmin, bmax in sp_stats:
        assert abs(float(bmin[1])) <= 1e-4, f"{nm}: min_y={bmin[1]} != 0"
        span = bmax - bmin
        print(f"  [SETPIECE]      {nm:<44} | {r_tris:4d} tris | {span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f}m | min_y={bmin[1]:+.5f}")
    print(f"  -> Wrote {SETPIECE_OUT_GLB} ({tot_tris} tris, {tot_bytes / 1024.0:.1f} KB)")

    # 3. 3 Trade Cargo GLBs
    cargo_res = build_all_3_trade_cargo(mats)
    assert len(cargo_res) == 3
    for cid, tris, bmin, bmax in cargo_res:
        span = bmax - bmin
        print(f"  [CARGO]         {cid + '.glb':<44} | {tris:4d} tris | {span[0]:.3f}x{span[2]:.3f}x{span[1]:.3f}m | min_y={bmin[1]:+.5f}")

    print("[OK] All 10 Hero Stations, 6 Trailside Setpieces, and 3 Trade Cargo GLBs passed 16-phase connected kinematic & 100% PBR audits!")


if __name__ == "__main__":
    main()
