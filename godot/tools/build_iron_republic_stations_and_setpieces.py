#!/usr/bin/env python3
"""
godot/tools/build_iron_republic_stations_and_setpieces.py
Deterministic 100%-1K-PBR Procedural Builder for Wave #5 — The Iron Republic:
  A. 8 Multi-Node Animated Hero Stations (`godot/data/stations/iron_republic/*.glb`):
     1. rep_snou_bruk_pelton_dynamo_rig.glb
     2. rep_hydro_helve_trip_hammer_rig.glb
     3. rep_roketstad_tube_boring_lathe_rig.glb
     4. rep_urverkstad_lens_grinding_mill_rig.glb
     5. rep_urverkstad_master_escapement_rig.glb
     6. rep_kors_slussen_miter_lock_capstan_rig.glb
     7. rep_lipp_quiet_copy_assay_bench_rig.glb
     8. rep_footfall_starport_cryo_winch_rig.glb

  B. 4 Grounded Trailside Setpieces (`godot/data/props/world/iron_republic_trailside_kit.glb`):
     1. Rep_StolbtsyPitchedShrinePost
     2. Rep_CantonTriskelionMilestone
     3. Rep_SnouBrukSluiceGaugePost
     4. Rep_LippEmbargoWarningStele

HARD CULTURAL CANON & TECHNICAL INVARIANTS (`ROKETSTAD-BLUEPRINT.md` §3, `PROPOSAL-IRON-REPUBLIC.md`):
  - Pure Slavic / Carpathian / Novgorodian + Swiss-Alpine hydro-industrial aesthetic:
      * ZERO Tlingit / Pacific-Northwest ovoids, eye-joints, or raven/bear formline!
      * Three-arm sword triskelion emblem, Carpathian 6-petal `rozetka` compass-rosettes,
        falu-red & pine/larch timber, Zsolnay iridescent teal/green ceramic tile,
        riveted dark steel, burnished Stahlborn clockwork brass, copper DC busbars,
        and salvaged cyan-tinted Footfall Ancient optical glass.
      * 0% English text on plaques/dials (geometric three-arm triskelion, `rozetka` rosette,
        vernier tick arcs, and angular Hajlandsk/runic strokes only!).
  - Strict File Isolation:
      * Writes ONLY `godot/data/stations/iron_republic/<sid>.glb` (8) and
        `godot/data/props/world/iron_republic_trailside_kit.glb` (4).
      * Touches ZERO shared files (`hero_station_rig.gd`, `trailside_setpieces.gd`, etc.).
  - Grounded `min_y == 0.0000`, `Op_0` + `Anchor_Operator_0` + `Anchor_Player` markers,
    `*-convcolonly` colliders, 16-phase kinematic clearance (`min_clr >= 3.0 cm`),
    decoupled platen/bar siblings, and `assert_glb_100pct_pbr()` on every exported `.glb`.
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

STATION_OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "iron_republic"
SETPIECE_OUT_GLB = REPO_ROOT / "godot" / "data" / "props" / "world" / "iron_republic_trailside_kit.glb"

EXPECTED_8_STATIONS: List[str] = [
    "rep_snou_bruk_pelton_dynamo_rig",
    "rep_hydro_helve_trip_hammer_rig",
    "rep_roketstad_tube_boring_lathe_rig",
    "rep_urverkstad_lens_grinding_mill_rig",
    "rep_urverkstad_master_escapement_rig",
    "rep_kors_slussen_miter_lock_capstan_rig",
    "rep_lipp_quiet_copy_assay_bench_rig",
    "rep_footfall_starport_cryo_winch_rig",
]

EXPECTED_4_SETPIECES: List[str] = [
    "Rep_StolbtsyPitchedShrinePost",
    "Rep_CantonTriskelionMilestone",
    "Rep_SnouBrukSluiceGaugePost",
    "Rep_LippEmbargoWarningStele",
]


# ==============================================================================
# 1. CANONICAL 1K EMBOSSED PLAQUE & DIAL PAINTERS (0% ENGLISH, 0% FORMLINE!)
# ==============================================================================

def _draw_rozetka(
    dc: ImageDraw.ImageDraw,
    dh: ImageDraw.ImageDraw,
    cx: float,
    cy: float,
    rad: float,
    col_ring: Tuple[int, int, int],
    col_petal: Tuple[int, int, int],
    col_hub: Tuple[int, int, int],
) -> None:
    """Carpathian 6-petal compass-rosette (`rozetka`)."""
    w_r = max(3, int(rad * 0.09))
    dc.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], outline=col_ring, width=w_r)
    dh.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], outline=232, width=w_r)
    for k in range(6):
        a = k * TAU / 6.0
        nx, ny = -math.sin(a), math.cos(a)
        pts = []
        for st in range(13):
            u = st / 12.0
            w = math.sin(u * math.pi) * rad * 0.24
            d = u * rad * 0.90
            pts.append((cx + math.cos(a) * d + nx * w, cy + math.sin(a) * d + ny * w))
        for st in range(12, -1, -1):
            u = st / 12.0
            w = -math.sin(u * math.pi) * rad * 0.24
            d = u * rad * 0.90
            pts.append((cx + math.cos(a) * d + nx * w, cy + math.sin(a) * d + ny * w))
        dc.polygon(pts, fill=col_petal, outline=col_ring)
        dh.polygon(pts, fill=236)
    hr = rad * 0.19
    dc.ellipse([cx - hr, cy - hr, cx + hr, cy + hr], fill=col_hub, outline=col_ring)
    dh.ellipse([cx - hr, cy - hr, cx + hr, cy + hr], fill=244)


def _draw_sword_triskelion(
    dc: ImageDraw.ImageDraw,
    dh: ImageDraw.ImageDraw,
    cx: float,
    cy: float,
    rad: float,
    sleeve_rgb: Tuple[int, int, int] = (172, 44, 34),
    blade_rgb: Tuple[int, int, int] = (232, 236, 242),
    brass_rgb: Tuple[int, int, int] = (224, 178, 66),
    cuff_rgb: Tuple[int, int, int] = (38, 80, 128),
) -> None:
    """Canonical Iron Republic three-arm sword triskelion (`kits/highlands/src/71b-hl-motif.js:hlEmblem`)."""
    w_r = max(4, int(rad * 0.08))
    dc.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], outline=brass_rgb, width=w_r)
    dh.ellipse([cx - rad, cy - rad, cx + rad, cy + rad], outline=236, width=w_r)
    for k in range(3):
        a0 = k * TAU / 3.0 - math.pi * 0.5
        ca, sa = math.cos(a0), math.sin(a0)

        def _rot(lx: float, ly: float) -> Tuple[float, float]:
            return (cx + (lx * ca - ly * sa) * rad, cy + (lx * sa + ly * ca) * rad)

        p_sh, p_el, p_wr = _rot(0.0, -0.05), _rot(0.0, -0.44), _rot(0.28, -0.44)
        arm_w = max(5, int(rad * 0.15))
        dc.line([p_sh, p_el, p_wr], fill=sleeve_rgb, width=arm_w)
        dh.line([p_sh, p_el, p_wr], fill=226, width=arm_w)
        dc.line([_rot(0.21, -0.44), p_wr], fill=cuff_rgb, width=arm_w + 2)
        b0, b1 = _rot(0.34, -0.50), _rot(0.34, -0.92)
        dc.line([b0, b1], fill=blade_rgb, width=max(4, int(rad * 0.09)))
        dh.line([b0, b1], fill=246, width=max(4, int(rad * 0.09)))
        g0, g1 = _rot(0.18, -0.50), _rot(0.50, -0.50)
        dc.line([g0, g1], fill=brass_rgb, width=max(3, int(rad * 0.07)))
        dh.line([g0, g1], fill=240, width=max(3, int(rad * 0.07)))
        pm = _rot(0.34, -0.32)
        pr = max(3.0, rad * 0.06)
        dc.ellipse([pm[0] - pr, pm[1] - pr, pm[0] + pr, pm[1] + pr], fill=brass_rgb)
    hr = max(5.0, rad * 0.15)
    dc.ellipse([cx - hr, cy - hr, cx + hr, cy + hr], fill=brass_rgb, outline=sleeve_rgb)
    dh.ellipse([cx - hr, cy - hr, cx + hr, cy + hr], fill=246)


def _draw_hajlandsk_strokes(
    dc: ImageDraw.ImageDraw,
    dh: ImageDraw.ImageDraw,
    x0: float,
    y0: float,
    x1: float,
    y1: float,
    n_glyphs: int,
    col: Tuple[int, int, int],
    h_val: int = 86,
) -> None:
    """Non-Latin angular Hajlandsk/runic strokes (0% English letters!)."""
    span_w = max(16.0, x1 - x0)
    gh = max(12.0, y1 - y0)
    step = span_w / max(1, n_glyphs)
    lw = max(3, int(gh * 0.12))
    for i in range(n_glyphs):
        gx = x0 + (i + 0.5) * step
        hw = step * 0.28
        ym = 0.5 * (y0 + y1)
        dc.line([(gx, y0), (gx, y1)], fill=col, width=lw)
        dh.line([(gx, y0), (gx, y1)], fill=h_val, width=lw)
        kind = (i * 5 + 2) % 5
        if kind == 0:
            dc.line([(gx - hw, y0 + gh * 0.22), (gx + hw, ym)], fill=col, width=lw)
            dh.line([(gx - hw, y0 + gh * 0.22), (gx + hw, ym)], fill=h_val, width=lw)
        elif kind == 1:
            dc.line([(gx, y0 + gh * 0.16), (gx + hw, ym), (gx, y1 - gh * 0.16)], fill=col, width=lw)
            dh.line([(gx, y0 + gh * 0.16), (gx + hw, ym), (gx, y1 - gh * 0.16)], fill=h_val, width=lw)
        elif kind == 2:
            dc.line([(gx - hw, ym - gh * 0.24), (gx + hw, ym + gh * 0.24)], fill=col, width=lw)
            dh.line([(gx - hw, ym - gh * 0.24), (gx + hw, ym + gh * 0.24)], fill=h_val, width=lw)
        elif kind == 3:
            dc.line([(gx - hw, y1 - gh * 0.14), (gx, ym - gh * 0.14), (gx + hw, y1 - gh * 0.14)], fill=col, width=lw)
            dh.line([(gx - hw, y1 - gh * 0.14), (gx, ym - gh * 0.14), (gx + hw, y1 - gh * 0.14)], fill=h_val, width=lw)
        else:
            dc.line([(gx - hw, y0 + gh * 0.18), (gx, ym), (gx - hw, y1 - gh * 0.18)], fill=col, width=lw)
            dh.line([(gx - hw, y0 + gh * 0.18), (gx, ym), (gx - hw, y1 - gh * 0.18)], fill=h_val, width=lw)


def _paint_rep_triskelion_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Cast-bronze & falu-red Canton Three-Arm Sword Triskelion plaque w/ corner rozetkas (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 124)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    bg_iron = (44, 48, 54)
    brass = (218, 174, 66)
    falu = (158, 40, 32)
    teal = (32, 128, 120)
    cream = (236, 228, 208)

    dc.rectangle([18, 18, S - 18, S - 18], fill=bg_iron, outline=brass, width=22)
    dh.rectangle([18, 18, S - 18, S - 18], outline=234, width=22)
    for cx_c, cy_c in ((110, 110), (S - 110, 110), (110, S - 110), (S - 110, S - 110)):
        _draw_rozetka(dc, dh, cx_c, cy_c, 64, brass, falu, cream)
    _draw_sword_triskelion(dc, dh, S * 0.5, S * 0.46, S * 0.28)
    _draw_hajlandsk_strokes(dc, dh, S * 0.22, S * 0.80, S * 0.78, S * 0.91, 7, brass, 228)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h_arr = np.asarray(hm, np.float32) / 255.0
    h[:] += (h_arr - 0.5) * 0.90
    met[:] = np.where(h_arr > 0.72, 0.92, 0.76)
    rgh[:] = np.where(h_arr > 0.72, 0.24, 0.42)
    _ = teal


def _paint_rep_rozetka_carved_board(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Carpathian/Novgorodian larch wayside shrine panel w/ 6-petal rozetka & rospis border (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    larch = (162, 108, 60)
    falu = (164, 42, 34)
    ochre = (222, 174, 66)
    teal = (34, 126, 118)
    cream = (240, 232, 212)

    dc.rectangle([16, 16, S - 16, S - 16], fill=larch, outline=falu, width=24)
    dh.rectangle([16, 16, S - 16, S - 16], outline=228, width=24)
    dc.rectangle([48, 48, S - 48, S - 48], outline=ochre, width=10)
    dh.rectangle([48, 48, S - 48, S - 48], outline=220, width=10)
    _draw_rozetka(dc, dh, S * 0.5, S * 0.5, S * 0.33, falu, ochre, cream)
    for k in range(8):
        a = k * TAU / 8.0 + math.pi / 8.0
        px, py = S * 0.5 + math.cos(a) * S * 0.39, S * 0.5 + math.sin(a) * S * 0.39
        dc.ellipse([px - 16, py - 16, px + 16, py + 16], fill=teal, outline=cream, width=4)
        dh.ellipse([px - 16, py - 16, px + 16, py + 16], fill=232)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88


def _paint_rep_vernier_gauge_dial(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Urverkstad / Snou Bruk precision vernier & hydro-head pressure dial (0% English!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    enamel = (238, 232, 216)
    brass = (212, 168, 62)
    teal = (28, 128, 122)
    falu = (182, 46, 36)
    ink = (28, 32, 40)

    dc.rectangle([12, 12, S - 12, S - 12], fill=(38, 44, 50), outline=brass, width=20)
    cx, cy = S // 2, S // 2
    r_d = int(S * 0.43)
    dc.ellipse([cx - r_d, cy - r_d, cx + r_d, cy + r_d], fill=enamel, outline=brass, width=22)
    dh.ellipse([cx - r_d, cy - r_d, cx + r_d, cy + r_d], outline=238, width=22)
    # Safe Zsolnay-teal operating arc & high-head falu-red sector
    r_arc = int(r_d * 0.82)
    dc.arc([cx - r_arc, cy - r_arc, cx + r_arc, cy + r_arc], start=145, end=325, fill=teal, width=22)
    dc.arc([cx - r_arc, cy - r_arc, cx + r_arc, cy + r_arc], start=325, end=395, fill=falu, width=26)
    for k in range(29):
        ang = math.radians(145 + k * (250.0 / 28.0))
        r0 = r_d * (0.64 if k % 4 == 0 else 0.72)
        r1 = r_d * 0.88
        col = falu if k >= 21 else ink
        dc.line([(cx + math.cos(ang) * r0, cy + math.sin(ang) * r0), (cx + math.cos(ang) * r1, cy + math.sin(ang) * r1)], fill=col, width=8 if k % 4 == 0 else 4)
        dh.line([(cx + math.cos(ang) * r0, cy + math.sin(ang) * r0), (cx + math.cos(ang) * r1, cy + math.sin(ang) * r1)], fill=90, width=8)
    _draw_sword_triskelion(dc, dh, cx, cy + r_d * 0.28, r_d * 0.22)
    # Blued-steel Bourdon pointer needle
    ang_p = math.radians(285.0)
    dc.line([(cx, cy), (cx + math.cos(ang_p) * r_d * 0.74, cy + math.sin(ang_p) * r_d * 0.74)], fill=(26, 54, 96), width=12)
    dc.ellipse([cx - 26, cy - 26, cx + 26, cy + 26], fill=brass, outline=ink, width=5)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.86


def _paint_lipp_embargo_stele_board(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Lipp Anti-Smuggling Embargo Checkpoint Board: falu-red ground, lead-and-wax triskelion seals,
    rozetka corners & angular Hajlandsk customs decrees (STRICT 0% ENGLISH!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    falu = (146, 36, 28)
    iron = (36, 40, 46)
    lead = (138, 144, 152)
    brass = (220, 176, 66)
    cream = (238, 228, 206)

    dc.rectangle([14, 14, S - 14, S - 14], fill=falu, outline=iron, width=26)
    dh.rectangle([14, 14, S - 14, S - 14], outline=234, width=26)
    dc.rectangle([44, 44, S - 44, S - 44], outline=brass, width=10)
    # Central stamped lead-disc customs seal bearing the 3-arm sword triskelion
    cx, cy = S // 2, int(S * 0.40)
    r_lead = int(S * 0.24)
    dc.ellipse([cx - r_lead, cy - r_lead, cx + r_lead, cy + r_lead], fill=lead, outline=brass, width=14)
    dh.ellipse([cx - r_lead, cy - r_lead, cx + r_lead, cy + r_lead], fill=215, outline=240, width=14)
    _draw_sword_triskelion(dc, dh, cx, cy, r_lead * 0.82)
    # Flanking Carpathian rozetkas & two rows of angular Hajlandsk embargo strokes below
    _draw_rozetka(dc, dh, S * 0.16, cy, S * 0.09, brass, cream, iron)
    _draw_rozetka(dc, dh, S * 0.84, cy, S * 0.09, brass, cream, iron)
    _draw_hajlandsk_strokes(dc, dh, S * 0.12, S * 0.70, S * 0.88, S * 0.79, 9, cream, 225)
    _draw_hajlandsk_strokes(dc, dh, S * 0.18, S * 0.83, S * 0.82, S * 0.91, 7, brass, 225)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88


# ==============================================================================
# 2. SHARED 1024x1024 (1K) PBR MATERIAL PALETTE
# ==============================================================================

def build_materials() -> Dict[str, PBRMatSpec]:
    return {
        # --- Canonical Iron Republic Metals ---
        "steel_riveted": PBRMatSpec("steel_riveted", "metal.plate.riveted.painted", tint=(0.24, 0.27, 0.31), keep=0.56, rough_bias=0.02, metallic=0.88, tile_m=0.65, out_res=1024),
        "steel_brushed": PBRMatSpec("steel_brushed", "metal.steel.brushed", tint=(0.74, 0.78, 0.82), keep=0.52, rough_bias=-0.08, metallic=0.95, tile_m=0.55, out_res=1024),
        "iron_forged": PBRMatSpec("iron_forged", "metal.iron.pitted", tint=(0.22, 0.23, 0.25), keep=0.58, rough_bias=0.06, metallic=0.86, tile_m=0.60, out_res=1024),
        "stahlborn_brass": PBRMatSpec("stahlborn_brass", "metal.brass.burnished", tint=(0.86, 0.67, 0.26), keep=0.52, rough_bias=-0.10, metallic=0.94, tile_m=0.48, out_res=1024),
        "copper_busbar": PBRMatSpec("copper_busbar", "metal.copper.mantra", tint=(0.82, 0.44, 0.25), keep=0.52, rough_bias=-0.08, metallic=0.93, tile_m=0.48, out_res=1024),
        "lead_seal": PBRMatSpec("lead_seal", "metal.steel.hammered", tint=(0.50, 0.53, 0.57), keep=0.56, rough_bias=0.08, metallic=0.82, tile_m=0.50, out_res=1024),
        "ancient_cryo_white": PBRMatSpec("ancient_cryo_white", "metal.ancient.white", tint=(0.88, 0.90, 0.93), keep=0.54, rough_bias=-0.06, metallic=0.72, tile_m=0.75, out_res=1024),

        # --- Zsolnay Iridescent Ceramic Tiles, Alpine Granite & Marble ---
        "zsolnay_teal": PBRMatSpec("zsolnay_teal", "roof.tile.zsolnay.teal", tint=(0.14, 0.52, 0.49), keep=0.62, rough_bias=-0.16, metallic=0.08, tile_m=0.55, out_res=1024),
        "zsolnay_fine": PBRMatSpec("zsolnay_fine", "roof.tile.zsolnay.fine", tint=(0.22, 0.58, 0.44), keep=0.64, rough_bias=-0.14, metallic=0.08, tile_m=0.50, out_res=1024),
        "alpine_granite": PBRMatSpec("alpine_granite", "rock.granite.tor", tint=(0.56, 0.57, 0.59), keep=0.60, rough_bias=0.04, metallic=0.00, tile_m=0.85, out_res=1024),
        "marble_ashlar": PBRMatSpec("marble_ashlar", "stone.marble.ashlar", tint=(0.84, 0.83, 0.80), keep=0.58, rough_bias=-0.04, metallic=0.00, tile_m=0.80, out_res=1024),
        "firebrick": PBRMatSpec("firebrick", "ceramic.terracotta.sooty", tint=(0.58, 0.34, 0.26), keep=0.58, rough_bias=0.06, metallic=0.00, tile_m=0.60, out_res=1024),

        # --- Falu-Red, Larch, Pine & Carved Carpathian Timber + Rope ---
        "falu_red_timber": PBRMatSpec("falu_red_timber", "wood.painted", tint=(0.58, 0.16, 0.13), keep=0.48, rough_bias=0.04, metallic=0.00, tile_m=0.75, out_res=1024),
        "larch_timber": PBRMatSpec("larch_timber", "wood.softwood", tint=(0.64, 0.46, 0.28), keep=0.58, rough_bias=0.02, metallic=0.00, tile_m=0.75, out_res=1024),
        "carpathian_oak": PBRMatSpec("carpathian_oak", "wood.carved.reddish", tint=(0.42, 0.27, 0.17), keep=0.58, rough_bias=0.02, metallic=0.00, tile_m=0.70, out_res=1024),
        "hemp_cable": PBRMatSpec("hemp_cable", "fibre.rope.twist", tint=(0.66, 0.54, 0.36), keep=0.60, rough_bias=0.06, metallic=0.00, tile_m=0.32, out_res=1024),

        # --- Footfall Cyan Optical Glass & Emissive Cores ---
        "footfall_cyan_glass": PBRMatSpec("footfall_cyan_glass", "glass.moonglass", tint=(0.36, 0.90, 0.92), keep=0.38, rough_bias=-0.24, metallic=0.06, tile_m=0.45, out_res=1024, emissive_factor=[0.28, 1.32, 1.42]),
        "ember_bloom_glow": PBRMatSpec("ember_bloom_glow", "ground.mushroom.glow", tint=(0.98, 0.48, 0.14), keep=0.36, rough_bias=-0.06, metallic=0.00, tile_m=0.42, out_res=1024, emissive_factor=[1.75, 0.58, 0.14]),

        # --- Dedicated 1K Embossed Plaques & Dials (`wrap_repeat=False`, 0% English) ---
        "plaque_triskelion": PBRMatSpec("plaque_triskelion", "metal.brass.burnished", tint=(0.75, 0.62, 0.30), keep=0.20, rough_bias=-0.04, metallic=0.80, wrap_repeat=False, out_res=1024, painter=_paint_rep_triskelion_plaque),
        "plaque_rozetka": PBRMatSpec("plaque_rozetka", "wood.carved", tint=(0.62, 0.42, 0.24), keep=0.22, rough_bias=0.02, metallic=0.00, wrap_repeat=False, out_res=1024, painter=_paint_rep_rozetka_carved_board),
        "plaque_vernier_dial": PBRMatSpec("plaque_vernier_dial", "metal.brass.burnished", tint=(0.82, 0.78, 0.68), keep=0.18, rough_bias=-0.06, metallic=0.25, wrap_repeat=False, out_res=1024, painter=_paint_rep_vernier_gauge_dial),
        "plaque_lipp_embargo": PBRMatSpec("plaque_lipp_embargo", "wood.painted", tint=(0.56, 0.16, 0.13), keep=0.20, rough_bias=0.02, metallic=0.12, wrap_repeat=False, out_res=1024, painter=_paint_lipp_embargo_stele_board),
    }


def _spoked_wheel(
    mb: MultiMatMeshBuilder,
    rim_mat: str,
    spoke_mat: str,
    hub_mat: str,
    radius: float,
    rim_thick: float,
    axial_w: float,
    n_spokes: int = 6,
    axis: str = "z",
) -> None:
    mb.add_annulus(rim_mat, radius - rim_thick, radius, -0.5 * axial_w, +0.5 * axial_w, n_seg=24, axis=axis)
    mb.add_cylinder(hub_mat, min(0.10, radius * 0.24), min(0.10, radius * 0.24), axial_w * 1.35, n_seg=14, axis=axis)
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
# 3. 8 ANIMATED IRON REPUBLIC HERO STATIONS (`godot/data/stations/iron_republic/*.glb`)
# ==============================================================================

def build_all_8_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec]]:
    out: List[Tuple[str, SceneNodeSpec]] = []

    # --------------------------------------------------------------------------
    # 1. rep_snou_bruk_pelton_dynamo_rig
    #    Pivot_WaterWheel (`spin_z` bucketed Pelton turbine wheel on bolted bulkhead shaft) +
    #    Pivot_Flywheel (`spin_x` copper-wound DC dynamo rotor in end-bell bearings) + Socket_CyanGlow
    # --------------------------------------------------------------------------
    sid = "rep_snou_bruk_pelton_dynamo_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("alpine_granite", (3.60, 0.22, 1.90), (0.0, 0.11, 0.0))
    # Left Pelton splash casing rear bulkhead (`z = -0.38`) + bolted bearing boss to `z = -0.08`
    st.add_box("steel_riveted", (1.56, 1.76, 0.12), (-1.05, 1.10, -0.38))
    st.add_cylinder("steel_riveted", 0.088, 0.080, 0.26, n_seg=16, axis="z", center=(-1.05, 1.38, -0.22))
    for sx in (-1.78, -0.32):
        st.add_box("alpine_granite", (0.22, 1.24, 0.36), (sx, 0.84, 0.0))
    # High-head penstock pipe & Stahlborn brass needle-jet nozzle aimed tangentially at bottom buckets
    st.add_cylinder("steel_riveted", 0.14, 0.12, 0.56, n_seg=16, axis="x", center=(-1.92, 0.62, 0.0))
    st.add_cylinder("stahlborn_brass", 0.11, 0.055, 0.22, n_seg=16, axis="x", center=(-1.68, 0.62, 0.0))
    # Center bevel-gearbox transfer pedestal (`x = +0.08`) + horizontal drive shaft into dynamo end-bell!
    st.add_box("steel_riveted", (0.34, 1.24, 0.36), (0.08, 0.84, 0.0))
    st.add_quad_panel("plaque_vernier_dial", 0.30, 0.30, (0.08, 1.14, 0.19))
    st.add_cylinder("steel_brushed", 0.046, 0.046, 0.34, n_seg=12, axis="x", center=(0.40, 1.36, 0.0))
    # Right DC Dynamo stator frame (`x = +0.92`, `z = +-0.58`) + end-bell bearing piers (`x = 0.54, 1.30`)
    st.add_box("alpine_granite", (0.96, 0.48, 1.32), (0.92, 0.46, 0.0))
    for bx_p in (0.54, 1.30):
        st.add_box("steel_riveted", (0.12, 0.78, 0.24), (bx_p, 1.06, 0.0))
        st.add_cylinder("stahlborn_brass", 0.075, 0.075, 0.14, n_seg=14, axis="x", center=(bx_p, 1.36, 0.0))
    for sz in (-0.58, 0.58):
        st.add_box("steel_riveted", (0.58, 1.28, 0.18), (0.92, 1.34, sz))
    st.add_box("zsolnay_teal", (0.72, 0.14, 1.34), (0.92, 2.05, 0.0))
    for bx in (0.78, 1.06):
        st.add_box("copper_busbar", (0.06, 0.36, 0.10), (bx, 2.30, 0.0))
    st.add_lathe("footfall_cyan_glass", [(0.18, 0.0), (0.14, 0.10), (0.17, 0.18), (0.11, 0.28), (0.0, 0.34)], n_seg=20, offset=(0.92, 2.12, 0.0))

    pv_pelton = MultiMatMeshBuilder("Mesh_PeltonWheel", mats)
    pv_pelton.add_cylinder("steel_brushed", 0.044, 0.044, 0.30, n_seg=12, axis="z", center=(0.0, 0.0, -0.08))
    _spoked_wheel(pv_pelton, "stahlborn_brass", "steel_brushed", "steel_riveted", 0.40, 0.05, 0.10, n_spokes=8, axis="z")
    for k in range(12):
        a = k * TAU / 12.0
        ca, sa = math.cos(a), math.sin(a)
        pv_pelton.add_sphere("stahlborn_brass", 0.065, center=(ca * 0.46, sa * 0.46, 0.0), scale_xyz=(0.85, 0.85, 1.25))

    pv_dynamo = MultiMatMeshBuilder("Mesh_DynamoRotor", mats)
    pv_dynamo.add_cylinder("steel_brushed", 0.048, 0.048, 0.82, n_seg=14, axis="x", center=(0.0, 0.0, 0.0))
    pv_dynamo.add_cylinder("copper_busbar", 0.26, 0.26, 0.30, n_seg=22, axis="x", center=(0.0, 0.0, 0.0))
    pv_dynamo.add_cylinder("stahlborn_brass", 0.16, 0.16, 0.44, n_seg=18, axis="x", center=(0.0, 0.0, 0.0))
    _spoked_wheel(pv_dynamo, "steel_brushed", "stahlborn_brass", "steel_riveted", 0.36, 0.045, 0.07, n_spokes=6, axis="x")

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_WaterWheel", translation=(-1.05, 1.38, 0.0), visual=pv_pelton),
            SceneNodeSpec(name="Pivot_Flywheel", translation=(0.92, 1.36, 0.0), visual=pv_dynamo),
            SceneNodeSpec(name="Socket_CyanGlow", translation=(0.92, 2.48, 0.0)),
        ] + _op_children(sid, (0.08, 0.0, 1.36), (3.60, 2.52, 1.90))
    )))

    # --------------------------------------------------------------------------
    # 2. rep_hydro_helve_trip_hammer_rig
    #    Pivot_CamShaft (`spin_x` lugged cam barrel on full steel shaft in pillow blocks) +
    #    Pivot_BalanceBeam (`lever_osc_z` helve hammer on steel trunnion shaft in fulcrum cheeks)
    # --------------------------------------------------------------------------
    sid = "rep_hydro_helve_trip_hammer_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("alpine_granite", (3.60, 0.20, 2.10), (0.0, 0.10, 0.0))
    # Rear cam-barrel pillow-block piers (`x = -1.56, -0.54`, `z = -0.48`)
    for sx in (-1.56, -0.54):
        st.add_box("falu_red_timber", (0.24, 0.88, 0.32), (sx, 0.64, -0.48))
        st.add_box("iron_forged", (0.26, 0.16, 0.26), (sx, 1.14, -0.48))
    # Central trunnion fulcrum cheeks (`x = -0.18`, `z = -0.18` and `z = +0.54`)
    for sz in (-0.18, 0.54):
        st.add_box("steel_riveted", (0.28, 1.24, 0.14), (-0.18, 0.82, sz))
        st.add_cylinder("stahlborn_brass", 0.075, 0.075, 0.16, n_seg=14, axis="z", center=(-0.18, 1.36, sz))
    st.add_quad_panel("plaque_triskelion", 0.38, 0.38, (-0.18, 0.78, 0.62))
    # Right oak-and-iron forge anvil (`x = +0.96, z = +0.18`) + glowing orange bloom (`y = 0.72..0.82`)
    st.add_cylinder("carpathian_oak", 0.36, 0.32, 0.38, n_seg=16, center=(0.96, 0.39, 0.18))
    st.add_box("iron_forged", (0.52, 0.16, 0.28), (0.96, 0.65, 0.18))
    st.add_box("ember_bloom_glow", (0.28, 0.09, 0.18), (0.96, 0.775, 0.18))
    # Background forge hood chimney at `x = +1.38, z = -0.56`
    st.add_box("firebrick", (0.68, 1.92, 0.58), (1.38, 1.16, -0.56))
    st.add_box("zsolnay_fine", (0.74, 0.14, 0.64), (1.38, 2.18, -0.56))

    pv_cam = MultiMatMeshBuilder("Mesh_CamBarrel", mats)
    pv_cam.add_cylinder("steel_brushed", 0.055, 0.055, 1.16, n_seg=14, axis="x", center=(0.0, 0.0, 0.0))
    pv_cam.add_cylinder("larch_timber", 0.18, 0.18, 0.62, n_seg=16, axis="x", center=(0.0, 0.0, 0.0))
    for xc in (-0.24, 0.0, 0.24):
        pv_cam.add_annulus("iron_forged", 0.17, 0.21, xc - 0.03, xc + 0.03, n_seg=16, axis="x")
    for k in range(5):
        a = k * TAU / 5.0
        pv_cam.add_box("steel_brushed", (0.10, 0.06, 0.14), (0.0, math.cos(a) * 0.24, math.sin(a) * 0.24), rot=rot_x(-a))

    pv_helve = MultiMatMeshBuilder("Mesh_HelveBeam", mats)
    pv_helve.add_cylinder("steel_brushed", 0.048, 0.048, 0.84, n_seg=14, axis="z", center=(0.0, 0.0, 0.0))
    pv_helve.add_box("larch_timber", (1.46, 0.18, 0.18), (0.45, 0.0, 0.0))
    for xb in (-0.12, 0.42, 0.96):
        pv_helve.add_box("iron_forged", (0.08, 0.20, 0.20), (xb, 0.0, 0.0))
    pv_helve.add_box("steel_brushed", (0.22, 0.24, 0.20), (1.14, -0.10, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_CamShaft", translation=(-1.05, 1.14, -0.48), visual=pv_cam),
            SceneNodeSpec(name="Pivot_BalanceBeam", translation=(-0.18, 1.36, 0.18), visual=pv_helve),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(0.96, 0.88, 0.18)),
        ] + _op_children(sid, (0.42, 0.0, 1.36), (3.60, 2.28, 2.10))
    )))

    # --------------------------------------------------------------------------
    # 3. rep_roketstad_tube_boring_lathe_rig (CONNECTED HEADSTOCK SPINDLE, STEADY-REST,
    #    FULL LEADSCREW, WAYS-SEATED RIFLING CARRIAGE & COAXIAL BORING BAR!)
    # --------------------------------------------------------------------------
    sid = "rep_roketstad_tube_boring_lathe_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("alpine_granite", (3.80, 0.20, 1.70), (0.0, 0.10, 0.0))
    for sx in (-1.34, 1.34):
        st.add_box("steel_riveted", (0.38, 0.64, 0.66), (sx, 0.52, 0.0))
    # Precision ground steel lathe ways (`y = 0.84..0.94, z = -0.23..+0.23`) + full front steel leadscrew (`z = +0.26, y = 0.89`)
    st.add_box("steel_brushed", (3.16, 0.10, 0.46), (0.0, 0.89, 0.0))
    st.add_cylinder("steel_brushed", 0.024, 0.024, 2.74, n_seg=12, axis="x", center=(0.08, 0.89, 0.26))
    for lx_b in (-1.26, 1.44):
        st.add_box("stahlborn_brass", (0.06, 0.10, 0.10), (lx_b, 0.89, 0.25))
    st.add_quad_panel("plaque_triskelion", 0.42, 0.32, (0.0, 0.62, 0.24))
    # Left headstock gearbox (`x = -1.52..-1.14`) + spindle nose boss (`x = -1.10`) + Zsolnay cap
    st.add_box("steel_riveted", (0.38, 0.68, 0.58), (-1.35, 1.28, 0.0))
    st.add_cylinder("stahlborn_brass", 0.13, 0.13, 0.10, n_seg=18, axis="x", center=(-1.12, 1.28, 0.0))
    st.add_box("zsolnay_teal", (0.40, 0.08, 0.62), (-1.35, 1.66, 0.0))
    # Bed-mounted circular steady-rest supporting the rocket tube (`x = -0.24`, inner bore `r = 0.126` around `r = 0.092` tube)
    st.add_box("steel_riveted", (0.14, 0.18, 0.44), (-0.24, 1.03, 0.0))
    st.add_annulus("stahlborn_brass", 0.126, 0.180, -0.30, -0.18, n_seg=22, axis="x", offset=(0.0, 1.28, 0.0))
    # Right tailstock (`x = +1.38..+1.58`) w/ coaxial dead-center barrel at `y = 1.28`
    st.add_box("steel_riveted", (0.22, 0.54, 0.44), (1.48, 1.21, 0.0))
    st.add_cylinder("steel_brushed", 0.048, 0.042, 0.22, n_seg=14, axis="x", center=(1.32, 1.28, 0.0))

    pv_chuck = MultiMatMeshBuilder("Mesh_ChuckAndRocketTube", mats)
    pv_chuck.add_cylinder("steel_brushed", 0.068, 0.068, 0.22, n_seg=14, axis="x", center=(-0.08, 0.0, 0.0))
    _spoked_wheel(pv_chuck, "stahlborn_brass", "steel_brushed", "steel_riveted", 0.24, 0.04, 0.08, n_spokes=4, axis="x")
    pv_chuck.add_cylinder("steel_brushed", 0.082, 0.082, 1.12, n_seg=20, axis="x", center=(0.60, 0.0, 0.0))
    pv_chuck.add_annulus("falu_red_timber", 0.080, 0.088, 0.80, 1.02, n_seg=20, axis="x")
    for xr in (0.22, 0.54, 1.10):
        pv_chuck.add_annulus("stahlborn_brass", 0.080, 0.092, xr - 0.02, xr + 0.02, n_seg=20, axis="x")

    pv_carriage = MultiMatMeshBuilder("Mesh_RiflingCarriage", mats)
    # Saddle seated directly on bed ways (`y_local = 0.0..0.09, y_world = 0.94..1.03`) + front apron wrapping leadscrew (`y_local = -0.09..0.04, z = 0.23..0.30`)
    pv_carriage.add_box("stahlborn_brass", (0.36, 0.09, 0.52), (0.0, 0.045, 0.0))
    pv_carriage.add_box("steel_riveted", (0.32, 0.13, 0.07), (0.0, -0.025, 0.265))
    pv_carriage.add_annulus("stahlborn_brass", 0.08, 0.105, 0.30, 0.325, n_seg=16, axis="z", offset=(0.0, -0.025, 0.0))
    pv_carriage.add_cylinder("steel_brushed", 0.022, 0.022, 0.05, n_seg=10, axis="z", center=(0.0, -0.025, 0.31))
    # Cross-slide & heavy boring-bar turret (`y_local = 0.09..0.41`) holding coaxial hardened-steel boring bar at `y_local = 0.34` (`y_world = 1.28`!)
    pv_carriage.add_box("steel_riveted", (0.24, 0.14, 0.30), (0.0, 0.16, 0.0))
    pv_carriage.add_box("stahlborn_brass", (0.20, 0.18, 0.20), (0.0, 0.32, 0.0))
    pv_carriage.add_cylinder("steel_brushed", 0.034, 0.032, 0.72, n_seg=14, axis="x", center=(-0.02, 0.34, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Flywheel", translation=(-1.02, 1.28, 0.0), visual=pv_chuck),
            SceneNodeSpec(name="Pivot_RiflingCarriage", translation=(0.68, 0.94, 0.0), visual=pv_carriage),
        ] + _op_children(sid, (0.20, 0.0, 1.24), (3.80, 1.74, 1.70))
    )))

    # --------------------------------------------------------------------------
    # 4. rep_urverkstad_lens_grinding_mill_rig
    #    Pivot_WheelShaft (`spin_y` cyan glass lap seated on slurry-pan spindle) +
    #    Pivot_Spindle (`screw_press_y` polishing spindle guided through overarm sleeve)
    # --------------------------------------------------------------------------
    sid = "rep_urverkstad_lens_grinding_mill_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("alpine_granite", (3.10, 0.20, 1.80), (0.0, 0.10, 0.0))
    st.add_box("carpathian_oak", (2.68, 0.68, 1.36), (0.0, 0.54, 0.0))  # Bench top `y = 0.88`
    st.add_box("zsolnay_teal", (2.68, 0.22, 0.12), (0.0, 0.99, -0.62))
    st.add_quad_panel("plaque_rozetka", 0.56, 0.38, (0.0, 0.56, 0.69))
    # Left slurry catch-pan (`x = -0.58, y = 0.88..0.95`) + central spindle hub (`y_top = 0.96`)
    st.add_annulus("stahlborn_brass", 0.44, 0.50, 0.88, 0.95, n_seg=26, axis="y", offset=(-0.58, 0.0, 0.0))
    st.add_cylinder("steel_riveted", 0.11, 0.11, 0.08, n_seg=16, center=(-0.58, 0.92, 0.0))
    # Right lens work-chuck (`x = +0.58, y = 0.88..1.02`) + overarm column & guide sleeve (`y = 1.76..2.02`)
    st.add_cylinder("stahlborn_brass", 0.22, 0.20, 0.08, n_seg=20, center=(0.58, 0.92, 0.0))
    st.add_cylinder("footfall_cyan_glass", 0.17, 0.17, 0.06, n_seg=20, center=(0.58, 0.99, 0.0))
    st.add_box("steel_riveted", (0.20, 1.14, 0.20), (1.14, 1.45, -0.36))
    st.add_box("stahlborn_brass", (0.76, 0.10, 0.56), (0.86, 1.98, -0.14))
    st.add_cylinder("stahlborn_brass", 0.068, 0.068, 0.22, n_seg=14, center=(0.58, 1.88, 0.0))

    pv_lap = MultiMatMeshBuilder("Mesh_CyanGlassTable", mats)
    pv_lap.add_cylinder("steel_brushed", 0.055, 0.055, 0.06, n_seg=14, center=(0.0, 0.0, 0.0))
    pv_lap.add_cylinder("stahlborn_brass", 0.41, 0.41, 0.05, n_seg=28, center=(0.0, 0.045, 0.0))
    pv_lap.add_cylinder("footfall_cyan_glass", 0.36, 0.34, 0.08, n_seg=28, center=(0.0, 0.11, 0.0))
    for k in range(3):
        a = k * TAU / 3.0
        pv_lap.add_box("stahlborn_brass", (0.05, 0.06, 0.05), (math.cos(a) * 0.37, 0.10, math.sin(a) * 0.37))

    pv_spindle = MultiMatMeshBuilder("Mesh_PolishingSpindle", mats)
    pv_spindle.add_cylinder("steel_brushed", 0.034, 0.034, 0.72, n_seg=14, center=(0.0, 0.13, 0.0))
    pv_spindle.add_cylinder("copper_busbar", 0.16, 0.14, 0.06, n_seg=20, center=(0.0, -0.21, 0.0))
    _spoked_wheel(pv_spindle, "stahlborn_brass", "steel_brushed", "copper_busbar", 0.22, 0.032, 0.04, n_spokes=6, axis="y")

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_WheelShaft", translation=(-0.58, 0.96, 0.0), visual=pv_lap),
            SceneNodeSpec(name="Pivot_Spindle", translation=(0.58, 1.50, 0.0), visual=pv_spindle),
            SceneNodeSpec(name="Socket_CyanGlow", translation=(-0.58, 1.28, 0.0)),
        ] + _op_children(sid, (0.0, 0.0, 1.26), (3.10, 2.08, 1.80))
    )))

    # --------------------------------------------------------------------------
    # 5. rep_urverkstad_master_escapement_rig (CONNECTED ARBOR + FRONT COCK-BRIDGE
    #    & CAST-BRASS PENDULUM SUSPENSION COCK!)
    # --------------------------------------------------------------------------
    sid = "rep_urverkstad_master_escapement_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("marble_ashlar", (2.60, 0.24, 1.60), (0.0, 0.12, 0.0))
    for sx in (-0.88, 0.88):
        st.add_box("falu_red_timber", (0.24, 2.54, 0.30), (sx, 1.51, -0.22))
        st.add_quad_panel("plaque_rozetka", 0.22, 0.62, (sx, 1.48, -0.06))
    # Steep Zsolnay iridescent teal pitched regulator hood (`y = 2.78..3.28`) + astronomical vernier dial (`z = -0.24`)
    st.add_box("carpathian_oak", (2.06, 0.14, 0.62), (0.0, 2.84, -0.16))
    st.add_box("zsolnay_teal", (1.22, 0.12, 0.72), (-0.48, 3.06, -0.16), rot=rot_z(0.36))
    st.add_box("zsolnay_teal", (1.22, 0.12, 0.72), (0.48, 3.06, -0.16), rot=rot_z(-0.36))
    st.add_box("steel_riveted", (1.48, 2.38, 0.10), (0.0, 1.48, -0.32))
    st.add_quad_panel("plaque_vernier_dial", 0.96, 0.96, (0.0, 2.18, -0.24))
    # Main clockwork steel arbor shaft & stepped U-shaped Stahlborn-brass front cock-bridge (>8cm tooth clearance)!
    st.add_cylinder("steel_brushed", 0.038, 0.038, 0.38, n_seg=14, axis="z", center=(0.0, 2.18, -0.09))
    for sx_b in (-0.48, 0.48):
        st.add_tube_between("stahlborn_brass", (sx_b, 2.18, -0.27), (sx_b, 2.18, 0.20), 0.024, 0.022, n_seg=8)
        st.add_tube_between("stahlborn_brass", (sx_b, 2.18, 0.20), (0.0, 2.18, 0.20), 0.022, 0.020, n_seg=8)
    st.add_cylinder("stahlborn_brass", 0.068, 0.068, 0.04, n_seg=16, axis="z", center=(0.0, 2.18, 0.20))
    # Cast-brass pendulum suspension cock bracket projecting from backplate to `(0.0, 1.66, 0.22)`!
    st.add_box("stahlborn_brass", (0.16, 0.08, 0.52), (0.0, 1.72, -0.02))
    for sx_p in (-0.12, 0.12):
        st.add_box("stahlborn_brass", (0.04, 0.12, 0.10), (sx_p, 1.66, 0.22))

    pv_escape = MultiMatMeshBuilder("Mesh_EscapementWheel", mats)
    pv_escape.add_cylinder("steel_brushed", 0.036, 0.036, 0.24, n_seg=12, axis="z", center=(0.0, 0.0, 0.02))
    _spoked_wheel(pv_escape, "stahlborn_brass", "steel_brushed", "copper_busbar", 0.34, 0.042, 0.05, n_spokes=6, axis="z")
    for k in range(12):
        a = k * TAU / 12.0
        pv_escape.add_box("stahlborn_brass", (0.03, 0.07, 0.04), (math.cos(a) * 0.36, math.sin(a) * 0.36, 0.0), rot=rot_z(a - 0.35))

    pv_pend = MultiMatMeshBuilder("Mesh_GridironPendulum", mats)
    # Top steel trunnion suspension bar & brass suspension leaf engaging the cast-brass cock at `(0.0, 1.66, 0.22)`!
    pv_pend.add_cylinder("steel_brushed", 0.022, 0.022, 0.28, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_pend.add_box("stahlborn_brass", (0.06, 0.12, 0.04), (0.0, -0.04, 0.0))
    pv_pend.add_box("stahlborn_brass", (0.32, 0.03, 0.05), (0.0, -0.10, 0.0))
    for rx_i, rmat in ((-0.12, "stahlborn_brass"), (-0.06, "steel_brushed"), (0.0, "stahlborn_brass"), (0.06, "steel_brushed"), (0.12, "stahlborn_brass")):
        pv_pend.add_cylinder(rmat, 0.009, 0.009, 0.78, n_seg=8, center=(rx_i, -0.49, 0.0))
    pv_pend.add_box("stahlborn_brass", (0.34, 0.04, 0.07), (0.0, -0.89, 0.0))
    for jx in (-0.10, 0.10):
        pv_pend.add_cylinder("footfall_cyan_glass", 0.052, 0.052, 0.22, n_seg=16, center=(jx, -0.87, 0.0))
        pv_pend.add_cylinder("lead_seal", 0.042, 0.042, 0.14, n_seg=14, center=(jx, -0.90, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_EscapementWheel", translation=(0.0, 2.18, 0.06), visual=pv_escape),
            SceneNodeSpec(name="Pivot_BellYoke", translation=(0.0, 1.66, 0.22), visual=pv_pend),
        ] + _op_children(sid, (0.0, 0.0, 1.24), (2.60, 3.28, 1.60))
    )))

    # --------------------------------------------------------------------------
    # 6. rep_kors_slussen_miter_lock_capstan_rig
    #    Pivot_CapstanBar (`press_bar_y` seated flush on granite bollard) +
    #    Pivot_CounterweightBlock (`hoist_y` in-plane sluice paddle w/ rack engaging lintel pinion)
    # --------------------------------------------------------------------------
    sid = "rep_kors_slussen_miter_lock_capstan_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("alpine_granite", (3.60, 0.22, 2.00), (0.0, 0.11, 0.0))
    # Left Kors-Slussen sluice gate frame (`x = -1.38, -0.18`, `z = -0.20`, lintel `y = 2.66`) + brass rack-pinion housing!
    for sx in (-1.38, -0.18):
        st.add_box("steel_riveted", (0.22, 2.40, 0.26), (sx, 1.42, -0.20))
    st.add_box("steel_riveted", (1.46, 0.18, 0.32), (-0.78, 2.66, -0.20))
    st.add_box("stahlborn_brass", (0.28, 0.24, 0.22), (-0.78, 2.60, -0.20))
    st.add_box("zsolnay_fine", (1.52, 0.10, 0.36), (-0.78, 2.80, -0.20))
    st.add_quad_panel("plaque_triskelion", 0.38, 0.38, (-0.18, 1.52, -0.06))
    # Right granite & brass capstan bollard pedestal (`x = +0.82, z = +0.12, y = 0.22..0.86`)
    st.add_cylinder("alpine_granite", 0.38, 0.34, 0.56, n_seg=12, smooth=False, center=(0.82, 0.50, 0.12))
    st.add_cylinder("steel_riveted", 0.34, 0.30, 0.08, n_seg=16, center=(0.82, 0.82, 0.12))

    pv_capstan = MultiMatMeshBuilder("Mesh_CanalCapstan", mats)
    pv_capstan.add_cylinder("steel_brushed", 0.08, 0.08, 0.08, n_seg=14, center=(0.0, 0.0, 0.0))
    pv_capstan.add_lathe("stahlborn_brass", [(0.16, 0.04), (0.15, 0.18), (0.21, 0.36), (0.24, 0.44), (0.0, 0.46)], n_seg=20, offset=(0.0, 0.0, 0.0))
    for k in range(4):
        a = k * TAU / 4.0 + 0.35
        pv_capstan.add_tube_between("larch_timber", (math.cos(a) * 0.16, 0.36, math.sin(a) * 0.16), (math.cos(a) * 0.58, 0.38, math.sin(a) * 0.58), 0.028, 0.022, n_seg=10)
        pv_capstan.add_sphere("stahlborn_brass", 0.032, center=(math.cos(a) * 0.59, 0.38, math.sin(a) * 0.59))

    pv_paddle = MultiMatMeshBuilder("Mesh_SluicePaddleRack", mats)
    pv_paddle.add_box("falu_red_timber", (0.72, 0.78, 0.08), (0.0, -0.20, 0.0))
    pv_paddle.add_box("steel_riveted", (0.76, 0.08, 0.10), (0.0, 0.18, 0.0))
    pv_paddle.add_box("steel_riveted", (0.76, 0.08, 0.10), (0.0, -0.56, 0.0))
    # Central steel toothed rack bar (`w = 0.07, d = 0.06 -> hypot(x,z) <= 0.046`) engaging directly into lintel pinion housing (`y = 2.60`)!
    pv_paddle.add_box("steel_brushed", (0.07, 1.24, 0.06), (0.0, 0.78, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_CapstanBar", translation=(0.82, 0.87, 0.12), visual=pv_capstan),
            SceneNodeSpec(name="Pivot_CounterweightBlock", translation=(-0.78, 1.38, -0.20), visual=pv_paddle),
        ] + _op_children(sid, (0.82, 0.0, 1.38), (3.60, 2.86, 2.00))
    )))

    # --------------------------------------------------------------------------
    # 7. rep_lipp_quiet_copy_assay_bench_rig
    #    Pivot_PlatenBlock (`platen_drop_y` w/ guide screw through arch) +
    #    sibling Pivot_PullBar (`press_bar_y` seated on top of arch boss) +
    #    Pivot_BalanceBeam (`lever_osc_z` hung on swan-neck bracket)
    # --------------------------------------------------------------------------
    sid = "rep_lipp_quiet_copy_assay_bench_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("alpine_granite", (3.20, 0.14, 1.70), (0.0, 0.07, 0.0))
    st.add_box("carpathian_oak", (2.82, 0.72, 1.18), (0.0, 0.50, 0.0))  # Bench top `y = 0.86`
    st.add_quad_panel("plaque_lipp_embargo", 0.68, 0.46, (0.0, 0.52, 0.60))
    # Left embargo die-stamp double-column arch (`x = -1.14, -0.22`, `z = -0.12`, top bridge `y = 1.98..2.12`)
    for sx in (-1.14, -0.22):
        st.add_box("steel_riveted", (0.14, 1.14, 0.18), (sx, 1.43, -0.12))
    st.add_box("steel_riveted", (1.10, 0.14, 0.22), (-0.68, 2.05, -0.12))
    st.add_cylinder("stahlborn_brass", 0.08, 0.08, 0.18, n_seg=16, center=(-0.68, 2.07, -0.12))
    st.add_cylinder("lead_seal", 0.22, 0.20, 0.09, n_seg=18, center=(-0.68, 0.905, -0.12))
    # Right assay balance rear column (`x = +0.68, z = -0.28`) + cast-brass swan-neck fulcrum arm out to `z = +0.04`!
    st.add_cylinder("stahlborn_brass", 0.055, 0.042, 0.74, n_seg=16, center=(0.68, 1.23, -0.28))
    st.add_box("stahlborn_brass", (0.08, 0.08, 0.36), (0.68, 1.56, -0.12))

    pv_platen = MultiMatMeshBuilder("Mesh_EmbargoPlaten", mats)
    pv_platen.add_box("steel_brushed", (0.36, 0.10, 0.24), (0.0, 0.02, 0.0))
    pv_platen.add_cylinder("stahlborn_brass", 0.14, 0.14, 0.06, n_seg=20, center=(0.0, -0.05, 0.0))
    pv_platen.add_cylinder("steel_brushed", 0.034, 0.034, 0.78, n_seg=12, center=(0.0, 0.44, 0.0))

    pv_pullbar = MultiMatMeshBuilder("Mesh_PressPullBar", mats)
    pv_pullbar.add_cylinder("stahlborn_brass", 0.085, 0.085, 0.08, n_seg=16, center=(0.0, 0.0, 0.0))
    pv_pullbar.add_tube_between("steel_brushed", (0.0, 0.02, 0.06), (0.0, 0.04, 0.56), 0.024, 0.020, n_seg=10)
    pv_pullbar.add_sphere("stahlborn_brass", 0.058, center=(0.0, 0.04, 0.58))

    pv_scale = MultiMatMeshBuilder("Mesh_CustomsAssayBalance", mats)
    pv_scale.add_cylinder("steel_brushed", 0.024, 0.024, 0.10, n_seg=10, axis="z", center=(0.0, 0.0, -0.03))
    pv_scale.add_box("stahlborn_brass", (0.74, 0.04, 0.03), (0.0, 0.0, 0.0))
    for sgn, load_mat in ((-1.0, "stahlborn_brass"), (1.0, "footfall_cyan_glass")):
        px_s = sgn * 0.34
        pv_scale.add_tube_between("copper_busbar", (px_s, -0.02, 0.0), (px_s, -0.26, 0.0), 0.008, 0.008, n_seg=6)
        pv_scale.add_cylinder("stahlborn_brass", 0.11, 0.12, 0.025, n_seg=16, center=(px_s, -0.27, 0.0))
        pv_scale.add_box(load_mat, (0.09, 0.035, 0.09), (px_s, -0.24, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_PlatenBlock", translation=(-0.68, 1.24, -0.12), visual=pv_platen),
            SceneNodeSpec(name="Pivot_PullBar", translation=(-0.68, 2.18, -0.12), visual=pv_pullbar),
            SceneNodeSpec(name="Pivot_BalanceBeam", translation=(0.68, 1.56, 0.08), visual=pv_scale),
        ] + _op_children(sid, (0.0, 0.0, 1.18), (3.20, 2.26, 1.70))
    )))

    # --------------------------------------------------------------------------
    # 8. rep_footfall_starport_cryo_winch_rig
    #    Pivot_MainDrum (`spin_z` geared salvage cable drum on full steel axle) +
    #    Pivot_DiverCage (`hoist_y` cryo-tank segment suspended from gantry head-sheave)
    # --------------------------------------------------------------------------
    sid = "rep_footfall_starport_cryo_winch_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("alpine_granite", (3.80, 0.22, 2.40), (0.0, 0.11, 0.0))
    # Riveted-steel salvage A-frame gantry (`x = +-1.58`, top girder `y = 3.56..3.76`) + head-sheave block & haul cable!
    for sx in (-1.58, 1.58):
        st.add_tube_between("steel_riveted", (sx, 0.22, -0.92), (sx * 0.92, 3.58, 0.0), 0.10, 0.09, n_seg=8)
        st.add_tube_between("steel_riveted", (sx, 0.22, 0.92), (sx * 0.92, 3.58, 0.0), 0.10, 0.09, n_seg=8)
    st.add_box("steel_riveted", (3.36, 0.20, 0.34), (0.0, 3.66, 0.0))
    st.add_box("steel_riveted", (0.24, 0.22, 0.22), (0.64, 3.48, 0.0))
    st.add_cylinder("stahlborn_brass", 0.13, 0.13, 0.08, n_seg=16, axis="z", center=(0.64, 3.46, 0.0))
    st.add_cylinder("stahlborn_brass", 0.042, 0.042, 1.06, n_seg=12, axis="z", center=(-0.62, 1.66, 0.0))
    st.add_tube_between("steel_brushed", (-0.62, 1.66, 0.0), (0.64, 3.52, 0.0), 0.018, 0.018, n_seg=8)
    st.add_quad_panel("plaque_triskelion", 0.46, 0.46, (-1.46, 1.92, 0.54))
    # Left winch cheek-plates (`x = -0.80, z = +-0.50`) + brass journal bearings & fairlead posts
    for sz in (-0.50, 0.50):
        st.add_box("steel_riveted", (0.54, 1.48, 0.10), (-0.80, 0.96, sz))
        st.add_cylinder("stahlborn_brass", 0.075, 0.075, 0.14, n_seg=14, axis="z", center=(-0.80, 1.24, sz))

    pv_drum = MultiMatMeshBuilder("Mesh_SalvageCableDrum", mats)
    pv_drum.add_cylinder("steel_brushed", 0.048, 0.048, 1.08, n_seg=14, axis="z", center=(0.0, 0.0, 0.0))
    pv_drum.add_cylinder("hemp_cable", 0.24, 0.24, 0.44, n_seg=20, axis="z", center=(0.0, 0.0, 0.0))
    _spoked_wheel(pv_drum, "stahlborn_brass", "steel_brushed", "steel_riveted", 0.38, 0.048, 0.06, n_spokes=6, axis="z")

    pv_cryo = MultiMatMeshBuilder("Mesh_CryoTankSegment", mats)
    pv_cryo.add_lathe(
        "ancient_cryo_white",
        [(0.0, -0.56), (0.38, -0.46), (0.44, -0.26), (0.44, 0.32), (0.36, 0.50), (0.0, 0.58)],
        n_seg=24, offset=(0.0, 0.0, 0.0),
    )
    for hy in (-0.22, 0.26):
        pv_cryo.add_annulus("falu_red_timber", 0.43, 0.48, hy - 0.04, hy + 0.04, n_seg=24, axis="y")
    pv_cryo.add_annulus("stahlborn_brass", 0.43, 0.49, 0.0, 0.05, n_seg=24, axis="y")
    pv_cryo.add_sphere("footfall_cyan_glass", 0.14, center=(0.0, 0.04, 0.44), scale_xyz=(1.0, 1.2, 0.55))
    pv_cryo.add_tube_between("steel_brushed", (0.0, 0.56, 0.0), (0.0, 1.66, 0.0), 0.024, 0.024, n_seg=8)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_MainDrum", translation=(-0.80, 1.24, 0.0), visual=pv_drum),
            SceneNodeSpec(name="Pivot_DiverCage", translation=(0.64, 1.84, 0.0), visual=pv_cryo),
            SceneNodeSpec(name="Socket_CyanGlow", translation=(0.64, 1.88, 0.52)),
        ] + _op_children(sid, (-0.80, 0.0, 1.46), (3.80, 3.76, 2.40))
    )))

    return out


# ==============================================================================
# 4. 4 GROUNDED TRAILSIDE SETPIECES (`iron_republic_trailside_kit.glb`)
# ==============================================================================

def _setpiece_node(nm: str, mb: MultiMatMeshBuilder, col_size: Tuple[float, float, float]) -> SceneNodeSpec:
    all_pts = np.vstack([np.vstack(v) for v in mb._pos.values()])
    min_y = float(all_pts[:, 1].min())
    if abs(min_y) > 1e-6:
        for mk in mb._pos:
            for arr in mb._pos[mk]:
                arr[:, 1] -= min_y
    return SceneNodeSpec(
        name=nm,
        visual=mb,
        children=[
            SceneNodeSpec(
                name=f"{nm}-convcolonly",
                collider=build_convex_box_collider(col_size, y0=0.0, cx=0.0, cz=0.0),
            )
        ],
    )


def build_all_4_setpieces(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    out: List[SceneNodeSpec] = []

    # 1. Rep_StolbtsyPitchedShrinePost
    #    Carpathian `rozetka`-carved larch wayside post w/ Zsolnay teal shingle hood & brass lantern
    nm = "Rep_StolbtsyPitchedShrinePost"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("alpine_granite", 0.78, 0.68, 0.28, n_seg=8, smooth=False, center=(0.0, 0.14, 0.0))
    mb.add_cylinder("falu_red_timber", 0.44, 0.40, 0.18, n_seg=8, smooth=False, center=(0.0, 0.37, 0.0))
    mb.add_box("larch_timber", (0.34, 1.98, 0.34), (0.0, 1.45, 0.0))
    for rot_p, off_p in ((None, (0.0, 1.62, 0.175)), (rot_y(math.pi), (0.0, 1.62, -0.175))):
        mb.add_quad_panel("plaque_rozetka", 0.30, 0.58, off_p, rot=rot_p)
    # Steep Zsolnay iridescent teal shingle pitched hood (`y = 2.44..3.18`) + triskelion ridge finial
    mb.add_box("falu_red_timber", (0.96, 0.10, 0.96), (0.0, 2.46, 0.0))
    mb.add_box("zsolnay_teal", (0.68, 0.10, 1.04), (-0.26, 2.74, 0.0), rot=rot_z(0.62))
    mb.add_box("zsolnay_teal", (0.68, 0.10, 1.04), (0.26, 2.74, 0.0), rot=rot_z(-0.62))
    mb.add_cylinder("stahlborn_brass", 0.04, 0.015, 0.32, n_seg=10, center=(0.0, 3.08, 0.0))
    # Wrought-iron bracket & chain-suspended burnished brass wayside lantern on `+Z`
    mb.add_tube_between("iron_forged", (0.0, 2.18, 0.17), (0.0, 2.26, 0.56), 0.022, 0.018, n_seg=8)
    mb.add_tube_between("iron_forged", (0.0, 2.26, 0.56), (0.0, 2.18, 0.56), 0.014, 0.014, n_seg=6)
    mb.add_lathe("stahlborn_brass", [(0.14, 0.0), (0.11, 0.08), (0.0, 0.14)], n_seg=14, offset=(0.0, 2.08, 0.56))
    mb.add_sphere("ember_bloom_glow", 0.095, center=(0.0, 1.98, 0.56))
    mb.add_cylinder("stahlborn_brass", 0.11, 0.07, 0.06, n_seg=14, center=(0.0, 1.88, 0.56))
    out.append(_setpiece_node(nm, mb, (1.56, 3.24, 1.56)))

    # 2. Rep_CantonTriskelionMilestone
    #    Dressed Alpine granite boundary obelisk w/ cast-bronze 3-arm sword triskelion plaque
    nm = "Rep_CantonTriskelionMilestone"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("alpine_granite", (1.64, 0.24, 1.64), (0.0, 0.12, 0.0))
    mb.add_box("marble_ashlar", (1.18, 0.22, 1.18), (0.0, 0.35, 0.0))
    mb.add_box("alpine_granite", (0.68, 2.18, 0.68), (0.0, 1.55, 0.0))
    mb.add_box("zsolnay_fine", (0.76, 0.14, 0.76), (0.0, 2.70, 0.0))
    mb.add_lathe("alpine_granite", [(0.48, 0.0), (0.04, 0.52), (0.0, 0.54)], n_seg=4, smooth_radial=False, rot=rot_y(math.pi * 0.25), offset=(0.0, 2.77, 0.0))
    mb.add_sphere("stahlborn_brass", 0.07, center=(0.0, 3.34, 0.0))
    for rot_p, off_p in ((None, (0.0, 1.68, 0.345)), (rot_y(math.pi), (0.0, 1.68, -0.345))):
        mb.add_quad_panel("plaque_triskelion", 0.54, 0.54, off_p, rot=rot_p)
    out.append(_setpiece_node(nm, mb, (1.64, 3.42, 1.64)))

    # 3. Rep_SnouBrukSluiceGaugePost
    #    Riveted steel & Zsolnay-tile hydro-headwater pressure gauge & brass handwheel stand
    nm = "Rep_SnouBrukSluiceGaugePost"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("alpine_granite", (2.10, 0.24, 1.50), (0.0, 0.12, 0.0))
    mb.add_box("zsolnay_teal", (1.84, 0.10, 1.24), (0.0, 0.29, 0.0))
    # Left riveted-steel pressure standpipe (`x = -0.36`) + circular brass Bourdon headwater gauge (`0%` English!)
    mb.add_cylinder("steel_riveted", 0.18, 0.16, 2.08, n_seg=18, center=(-0.36, 1.38, 0.0))
    mb.add_cylinder("stahlborn_brass", 0.34, 0.34, 0.14, n_seg=24, axis="z", center=(-0.36, 2.12, 0.16))
    mb.add_quad_panel("plaque_vernier_dial", 0.54, 0.54, (-0.36, 2.12, 0.24))
    mb.add_box("zsolnay_fine", (0.86, 0.10, 0.58), (-0.36, 2.56, 0.10))
    mb.add_polyline_tube("copper_busbar", [(-0.18, 0.52, 0.0), (0.08, 0.92, 0.0), (-0.16, 1.88, 0.12)], 0.028, n_seg=8)
    # Right brass bypass handwheel stand (`x = +0.48`)
    mb.add_cylinder("steel_riveted", 0.11, 0.09, 1.12, n_seg=14, center=(0.48, 0.90, 0.0))
    mb.add_annulus("stahlborn_brass", 0.24, 0.29, 1.44, 1.49, n_seg=22, axis="y", offset=(0.48, 0.0, 0.0))
    for k in range(5):
        a = k * TAU / 5.0
        mb.add_tube_between("stahlborn_brass", (0.48, 1.46, 0.0), (0.48 + math.cos(a) * 0.26, 1.46, math.sin(a) * 0.26), 0.018, 0.016, n_seg=8)
    out.append(_setpiece_node(nm, mb, (2.10, 2.64, 1.50)))

    # 4. Rep_LippEmbargoWarningStele
    #    Falu-red & riveted iron customs checkpoint stele w/ lead-stamped triskelion seal board (0% English!)
    nm = "Rep_LippEmbargoWarningStele"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("alpine_granite", (2.40, 0.26, 1.30), (0.0, 0.13, 0.0))
    mb.add_box("steel_riveted", (2.06, 0.16, 0.96), (0.0, 0.34, 0.0))
    for sx in (-0.76, 0.76):
        mb.add_box("falu_red_timber", (0.22, 2.38, 0.24), (sx, 1.61, 0.0))
        for hy in (0.68, 1.58, 2.48):
            mb.add_box("steel_riveted", (0.25, 0.08, 0.27), (sx, hy, 0.0))
    # Framed embargo warning board (`0%` English!) + pitched riveted-steel & Zsolnay cornice + hung lead bullae
    mb.add_box("falu_red_timber", (1.34, 1.24, 0.10), (0.0, 1.82, 0.0))
    for rot_p, off_p in ((None, (0.0, 1.82, 0.056)), (rot_y(math.pi), (0.0, 1.82, -0.056))):
        mb.add_quad_panel("plaque_lipp_embargo", 1.22, 1.12, off_p, rot=rot_p)
    for bx in (-0.42, -0.14, 0.14, 0.42):
        mb.add_tube_between("stahlborn_brass", (bx, 1.20, 0.0), (bx, 1.04, 0.0), 0.010, 0.010, n_seg=6)
        mb.add_cylinder("lead_seal", 0.065, 0.065, 0.03, n_seg=14, axis="z", center=(bx, 0.99, 0.0))
    mb.add_box("steel_riveted", (2.08, 0.12, 0.64), (0.0, 2.84, 0.0))
    mb.add_box("zsolnay_teal", (1.16, 0.10, 0.72), (-0.50, 3.04, 0.0), rot=rot_z(0.32))
    mb.add_box("zsolnay_teal", (1.16, 0.10, 0.72), (0.50, 3.04, 0.0), rot=rot_z(-0.32))
    out.append(_setpiece_node(nm, mb, (2.40, 3.22, 1.30)))

    return out


# ==============================================================================
# 5. EXACT 16-PHASE KINEMATIC SELF-CLIPPING AUDIT (`hero_station_rig.gd` PARITY)
# ==============================================================================

def _classify_mode_py(nm: str) -> str:
    """1:1 parity with `godot/krator/hero_station_rig.gd:_classify_pivot_mode`."""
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
    if "spindle" in low or "platenscrew" in low:
        return "screw_press_y"
    if any(k in low for k in ("wheel", "camshaft", "flywheel", "drum", "pulley", "crank", "shutterwinch")):
        return "spin_x"
    if "bellyoke" in low:
        return "bell_yoke_x"
    if "beamtilt" in low or "balancebeam" in low:
        return "lever_osc_z"
    if any(k in low for k in ("divercage", "bosunchair", "bucketrope", "counterweightblock", "pullrope")):
        return "hoist_y"
    if "panpivot" in low:
        return "scale_pan_y"
    if "riflingcarriage" in low or "counterweightslide" in low or "hourjack" in low:
        return "slide_x"
    if "recoil" in low:
        return "slide_z"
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
    print("=== Building Wave #5 — The Iron Republic: 8 Hero Stations + 4 Trailside Setpieces (100% 1K PBR) ===")
    STATION_OUT_DIR.mkdir(parents=True, exist_ok=True)
    SETPIECE_OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    mats = build_materials()

    stations = build_all_8_stations(mats)
    built_sids = [sid for sid, _ in stations]
    assert built_sids == EXPECTED_8_STATIONS, f"Station ID mismatch: {built_sids} != {EXPECTED_8_STATIONS}"

    for idx, (sid, root_spec) in enumerate(stations, 1):
        joint_gap, min_clr = audit_station_16_phases_connected(sid, root_spec)
        out_p = STATION_OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, sid, [root_spec], mats, "build_iron_republic_stations_and_setpieces.py"
        )
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]} != 0"
        assert_glb_100pct_pbr(out_p)
        print(
            f"  [Station {idx}/8] {sid + '.glb':<44} | {tris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | gap={joint_gap*100:4.1f}cm | "
            f"min_clr={min_clr * 100.0:5.1f} cm | {nbytes / 1024.0:6.1f} KB"
        )

    setpieces = build_all_4_setpieces(mats)
    built_sp_names = [sp.name for sp in setpieces]
    assert built_sp_names == EXPECTED_4_SETPIECES, f"Setpiece mismatch: {built_sp_names} != {EXPECTED_4_SETPIECES}"

    sp_tris, sp_bytes, sp_stats = export_pbr_setpieces_glb(
        SETPIECE_OUT_GLB,
        "iron_republic_trailside_kit",
        setpieces,
        mats,
        "build_iron_republic_stations_and_setpieces.py",
    )
    assert_glb_100pct_pbr(SETPIECE_OUT_GLB)
    for idx, (rname, rtris, bmin, bmax) in enumerate(sp_stats, 1):
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]} != 0"
        print(
            f"  [Setpiece {idx}/4] {rname:<38} | {rtris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f}"
        )
    print(
        f"[OK] Exported {SETPIECE_OUT_GLB.name}: 4 roots, {sp_tris} tris, "
        f"{sp_bytes / (1024.0 * 1024.0):.2f} MB (100% 1K PBR, 0% English, 0% Formline)!"
    )


if __name__ == "__main__":
    main()
