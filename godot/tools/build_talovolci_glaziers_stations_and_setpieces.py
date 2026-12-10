#!/usr/bin/env python3
"""
godot/tools/build_talovolci_glaziers_stations_and_setpieces.py
Deterministic 100%-PBR Procedural Builder for Wave #3 — Talovolci & Vrivolci Giants + Laitwal Glaziers:

  A. 8 Multi-Node Animated Giant Hero Stations (`godot/data/stations/giants/<sid>.glb`):
     1. tlv_clivobredos_lungskin_rope_twister_rig.glb
     2. tlv_spirladunon_ship_timber_pit_saw_rig.glb
     3. tlv_godstep_tin_copper_bronze_tilt_rig.glb
     4. tlv_high_king_spiral_moot_carnyx_altar_rig.glb
     5. vrv_rilleforge_chainbreaker_anvil_helve_rig.glb
     6. vrv_tallwalls_nitre_saltpeter_leach_vat_rig.glb
     7. vrv_gatestep_boulder_deadfall_release_rig.glb
     8. vrv_cloudstep_madder_weld_fulling_trough_rig.glb

  B. 6 Multi-Node Animated Glazier Hero Stations (`godot/data/stations/glaziers/<sid>.glb`):
     1. lw_cullet_glassblowing_gloryhole_rig.glb
     2. lw_potch_moonglass_wet_gangsaw_rig.glb
     3. lw_crystal_opal_lens_lapidary_rig.glb
     4. lw_seeing_mirror_silvering_tilt_rig.glb
     5. lw_stair_foot_fifth_assay_balance_rig.glb
     6. lw_ledge_spicule_click_wheel_row_rig.glb

  C. 9 Grounded Trailside Setpieces (`godot/data/props/world/giants_glaziers_trailside_kit.glb`):
     1. Talovolci_OghamSpiralStandingStone
     2. Talovolci_ClivobredosCisternAndTollStair
     3. Talovolci_GodthroneSacredBoundaryCairn
     4. Vrivolci_FirstRiserBrokenFetterPillar
     5. Vrivolci_HollowWayRilleRefugeShelter
     6. Vrivolci_ShumarBorderSaltpeterCache
     7. Laitwal_StairFootFifthTreatyStele
     8. Laitwal_NeverComingTrainTimetableShrine
     9. OpalValley_SinterTarnMusselAndLotusPier

  D. 3 Modular Pan-Cultural Trade Cargo GLBs (`godot/data/props/trade/*.glb`):
     1. talovolci_scinropos_hawser_coil.glb
     2. vrivolci_nitre_saltpeter_cask.glb
     3. glazier_leaded_moonglass_crate.glb

HARD CANON & TECHNICAL INVARIANTS:
  - 0% English text anywhere; strictly sunwise / right-handed (+1) Talovolci & adopted Vrivolci spirals;
    ZERO Dalab "The God" / Solar-Eye priest emblems on Vrivolci works; authentic Tungang 8-spoke lamp-codes
    & Xanadui sound-grid geometric syllabary on Glazier registers and timetables.
  - Every station passes `audit_station_16_phases_connected(sid, root)` (`max_joint_gap <= 0.045 m`,
    `min_sweep_clr >= 0.018 m`, `min_y == 0.0000`, zero nested `Pivot_*`, complete visual load paths).
  - Every exported `.glb` passes `assert_glb_100pct_pbr()`.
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

GIANTS_STATION_DIR = REPO_ROOT / "godot" / "data" / "stations" / "giants"
GLAZIERS_STATION_DIR = REPO_ROOT / "godot" / "data" / "stations" / "glaziers"
SETPIECE_OUT_GLB = REPO_ROOT / "godot" / "data" / "props" / "world" / "giants_glaziers_trailside_kit.glb"
TRADE_OUT_DIR = REPO_ROOT / "godot" / "data" / "props" / "trade"


# ==============================================================================
# 1. CUSTOM EPIGRAPHIC & CULTURAL PLAQUE PAINTERS (0% English; sunwise +1; 0% Solar-Eye)
# ==============================================================================

def _draw_sunwise_spiral_2d(
    dc: ImageDraw.ImageDraw,
    dh: ImageDraw.ImageDraw,
    cx: float,
    cy: float,
    r_max: float,
    turns: float,
    col: Tuple[int, int, int],
    width: int,
) -> None:
    """Strictly sunwise / right-handed (+1 clockwise in screen XY where +Y is down!) spiral."""
    pts = []
    n = max(24, int(turns * 20))
    for i in range(n + 1):
        t = i / float(n)
        ang = t * turns * TAU
        rr = r_max * (0.12 + 0.88 * t)
        pts.append((cx + math.cos(ang) * rr, cy + math.sin(ang) * rr))
    dc.line(pts, fill=col, width=width)
    dh.line(pts, fill=232, width=width)


def _paint_talovolci_ogham_triskele(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Bronze-and-granite Talovolci sunwise (+1) triskele & 1-5 stroke Ogham-stave plaque (0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    bronze = (206, 152, 54)
    woad = (46, 80, 134)
    gold = (232, 186, 62)

    dc.rectangle([16, 16, S - 16, S - 16], outline=bronze, width=18)
    dh.rectangle([16, 16, S - 16, S - 16], outline=228, width=18)

    # Vertical Ogham arris stem lines on left & right borders with 1-5 cross-strokes
    for sx_f in (0.14, 0.86):
        ax = int(S * sx_f)
        dc.line([(ax, int(S * 0.14)), (ax, int(S * 0.86))], fill=bronze, width=10)
        dh.line([(ax, int(S * 0.14)), (ax, int(S * 0.86))], fill=220, width=10)
        _draw_sunwise_spiral_2d(dc, dh, ax, S * 0.12, S * 0.045, 1.6, gold, 6)
        _draw_sunwise_spiral_2d(dc, dh, ax, S * 0.88, S * 0.045, 1.6, gold, 6)
        for gi in range(6):
            yc = int(S * (0.24 + gi * 0.10))
            cnt = (gi % 5) + 1
            for k in range(cnt):
                yk = yc + (k - 2) * 8
                dc.line([(ax - 26, yk), (ax + 26, yk)], fill=gold, width=5)
                dh.line([(ax - 26, yk), (ax + 26, yk)], fill=235, width=5)

    # Central sunwise triskele medallion
    cx, cy = S * 0.50, S * 0.50
    dc.ellipse([int(cx - S * 0.25), int(cy - S * 0.25), int(cx + S * 0.25), int(cy + S * 0.25)], fill=woad, outline=bronze, width=12)
    for k in range(3):
        ang = k * TAU / 3.0 - math.pi * 0.5
        sx = cx + math.cos(ang) * (S * 0.11)
        sy = cy + math.sin(ang) * (S * 0.11)
        _draw_sunwise_spiral_2d(dc, dh, sx, sy, S * 0.095, 1.75, gold, 9)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def _paint_vrivolci_broken_fetter_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Vrivolci constitutional struck-shackle & adopted sunwise spiral plaque (ZERO Dalab Solar-Eye, 0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    madder = (158, 38, 30)
    weld = (224, 184, 58)
    iron = (78, 84, 94)

    dc.rectangle([14, 14, S - 14, S - 14], fill=madder, outline=weld, width=18)
    dh.rectangle([14, 14, S - 14, S - 14], outline=228, width=18)

    cx, cy = S // 2, int(S * 0.46)
    rl = int(S * 0.16)
    # Sundered iron manacles struck apart by a chisel-wedge lightning gap
    dc.arc([cx - rl * 2, cy - rl, cx - 22, cy + rl], start=55, end=305, fill=iron, width=26)
    dc.arc([cx + 22, cy - rl, cx + rl * 2, cy + rl], start=-125, end=125, fill=iron, width=26)
    dh.arc([cx - rl * 2, cy - rl, cx - 22, cy + rl], start=55, end=305, fill=240, width=26)
    dh.arc([cx + 22, cy - rl, cx + rl * 2, cy + rl], start=-125, end=125, fill=240, width=26)
    # Chisel sparks radiating from broken link gap (strictly non-eye vertical wedge)
    dc.polygon([(cx, cy + 44), (cx - 18, cy - 62), (cx + 18, cy - 62)], fill=weld)
    dh.polygon([(cx, cy + 44), (cx - 18, cy - 62), (cx + 18, cy - 62)], fill=236)

    # Lower register: twin adopted Talovolci sunwise (+1) spirals
    for sgn in (-1, 1):
        _draw_sunwise_spiral_2d(dc, dh, cx + sgn * S * 0.24, S * 0.78, S * 0.10, 1.8, weld, 9)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.85


def _paint_glazier_vein_and_timetable(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Order-blue enamel & Xanadui-gilt Vein Register / Never-Coming Train Timetable (8-spoke lamp-code + sound-grid, 0% English)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    order_blue = (28, 72, 130)
    gilt = (232, 184, 66)
    opal = (158, 228, 224)
    rose = (186, 62, 88)

    dc.rectangle([14, 14, S - 14, S - 14], fill=order_blue, outline=gilt, width=20)
    dh.rectangle([14, 14, S - 14, S - 14], outline=234, width=20)

    # Upper header: Archaic Tungang 8-spoke lamp-code wheel flanked by cholet lotus brackets
    cx, cy_top = S // 2, int(S * 0.22)
    rw = int(S * 0.11)
    dc.ellipse([cx - rw, cy_top - rw, cx + rw, cy_top + rw], outline=gilt, width=10)
    dh.ellipse([cx - rw, cy_top - rw, cx + rw, cy_top + rw], outline=232, width=10)
    for k in range(8):
        a = k * TAU / 8.0
        p1 = (cx + math.cos(a) * rw, cy_top + math.sin(a) * rw)
        dc.line([(cx, cy_top), p1], fill=gilt, width=6)
        dh.line([(cx, cy_top), p1], fill=228, width=6)
    dc.ellipse([cx - 20, cy_top - 20, cx + 20, cy_top + 20], fill=opal, outline=gilt, width=5)

    # Lower body: 5x6 geometric timetable / vein-depth matrix w/ Xanadui sound-grid dot-bars (0% Latin/English)
    x0, y0 = int(S * 0.11), int(S * 0.39)
    cw, ch = int(S * 0.145), int(S * 0.082)
    for ri in range(6):
        for ci in range(5):
            bx = x0 + ci * (cw + 8)
            by = y0 + ri * (ch + 8)
            dc.rectangle([bx, by, bx + cw, by + ch], outline=gilt, width=3)
            dh.rectangle([bx, by, bx + cw, by + ch], outline=196, width=3)
            # Geometric syllabary bar + lamp-dot code
            dot_c = opal if ((ri + ci) % 2 == 0) else rose
            dc.ellipse([bx + 10, by + 12, bx + 28, by + 30], fill=dot_c)
            n_bars = ((ri * 3 + ci) % 3) + 1
            for bi in range(n_bars):
                yb = by + 12 + bi * 11
                dc.line([(bx + 38, yb), (bx + cw - 12, yb)], fill=gilt, width=4)
                dh.line([(bx + 38, yb), (bx + cw - 12, yb)], fill=222, width=4)

    alb[:] = np.asarray(im, np.float32) / 255.0
    rgh[:] = np.clip(rgh * 0.45, 0.10, 0.35)
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.80


# ==============================================================================
# 2. SHARED PBR MATERIAL BANK (100% hydrated core/materials/{library,patterns})
# ==============================================================================

def build_materials() -> Dict[str, PBRMatSpec]:
    return {
        "cloud_oak": PBRMatSpec("cloud_oak", "wood.medieval_wood", tint=(0.54, 0.40, 0.27), keep=0.56, rough_bias=0.06, metallic=0.0, tile_m=0.80, out_res=512),
        "cork_oak": PBRMatSpec("cork_oak", "wood.carved", tint=(0.48, 0.35, 0.23), keep=0.54, rough_bias=0.08, metallic=0.0, tile_m=0.75, out_res=512),
        "birch_pale": PBRMatSpec("birch_pale", "wood.timber", tint=(0.76, 0.63, 0.46), keep=0.55, rough_bias=0.04, metallic=0.0, tile_m=0.70, out_res=512),
        "tarred_timber": PBRMatSpec("tarred_timber", "wood.tarred", tint=(0.28, 0.23, 0.19), keep=0.56, rough_bias=0.06, metallic=0.0, tile_m=0.80, out_res=512),
        "basalt_block": PBRMatSpec("basalt_block", "rock.basalt.polygonal", tint=(0.34, 0.35, 0.38), keep=0.60, rough_bias=0.08, metallic=0.0, tile_m=0.90, out_res=512),
        "granite_menhir": PBRMatSpec("granite_menhir", "stone.fortress.block", tint=(0.54, 0.52, 0.49), keep=0.60, rough_bias=0.08, metallic=0.0, tile_m=0.95, out_res=512),
        "precast_ring": PBRMatSpec("precast_ring", "concrete.ancient", tint=(0.64, 0.63, 0.60), keep=0.58, rough_bias=0.08, metallic=0.0, tile_m=0.90, out_res=512),
        "cholet_white": PBRMatSpec("cholet_white", "plaster.white_stucco_02", tint=(0.91, 0.89, 0.84), keep=0.52, rough_bias=0.04, metallic=0.0, tile_m=0.75, out_res=512),
        "cholet_front": PBRMatSpec("cholet_front", "patterns/glazier/cholet-front", tint=(0.88, 0.42, 0.52), keep=0.76, rough_bias=0.02, metallic=0.0, tile_m=0.85, out_res=512),
        "sinter_opaline": PBRMatSpec("sinter_opaline", "ground.sinter.opaline", tint=(0.84, 0.89, 0.88), keep=0.62, rough_bias=-0.04, metallic=0.0, tile_m=0.80, out_res=512),
        "potch_matrix": PBRMatSpec("potch_matrix", "rock.opal.matrix", tint=(0.72, 0.78, 0.80), keep=0.68, rough_bias=-0.08, metallic=0.0, tile_m=0.55, out_res=512),
        "opal_fire": PBRMatSpec("opal_fire", "stone.ammolite.opalshell", tint=(0.56, 0.88, 0.86), keep=0.72, rough_bias=-0.22, metallic=0.12, emissive_factor=[0.22, 0.48, 0.52], tile_m=0.35, out_res=512),
        "aura_quartz": PBRMatSpec("aura_quartz", "inlay.opal", tint=(0.54, 0.90, 0.94), keep=0.68, rough_bias=-0.22, metallic=0.10, emissive_factor=[0.24, 0.54, 0.58], tile_m=0.35, out_res=512),
        "peles_amber": PBRMatSpec("peles_amber", "rock.amber.blueearth", tint=(0.94, 0.58, 0.14), keep=0.52, rough_bias=-0.18, metallic=0.04, emissive_factor=[0.42, 0.22, 0.04], tile_m=0.35, out_res=512),
        "moonglass_glow": PBRMatSpec("moonglass_glow", "glass.moonglass.leaded", tint=(0.86, 0.92, 0.94), keep=0.60, rough_bias=-0.20, metallic=0.06, emissive_factor=[0.85, 0.68, 0.42], tile_m=0.45, out_res=512),
        "nitre_crystal": PBRMatSpec("nitre_crystal", "ground.salt", tint=(0.94, 0.96, 0.97), keep=0.52, rough_bias=-0.06, metallic=0.02, tile_m=0.45, out_res=512),
        "celadon_glaze": PBRMatSpec("celadon_glaze", "ceramic.celadon.crackle", tint=(0.58, 0.74, 0.68), keep=0.62, rough_bias=-0.18, metallic=0.0, tile_m=0.45, out_res=512),
        "lungskin_rope": PBRMatSpec("lungskin_rope", "leather.cuir_bouilli", tint=(0.24, 0.32, 0.31), keep=0.52, rough_bias=-0.04, metallic=0.0, tile_m=0.40, out_res=512),
        "lungrib_cord": PBRMatSpec("lungrib_cord", "bark.cord.braided", tint=(0.66, 0.72, 0.66), keep=0.58, rough_bias=0.10, metallic=0.0, tile_m=0.35, out_res=512),
        "gaulish_tartan": PBRMatSpec("gaulish_tartan", "patterns/talovolci/gaulish-tartan", tint=(0.85, 0.72, 0.22), keep=0.80, rough_bias=0.08, metallic=0.0, tile_m=0.65, out_res=512),
        "madder_vat": PBRMatSpec("madder_vat", "cloth.wool.fulled", tint=(0.66, 0.16, 0.14), keep=0.48, rough_bias=-0.06, metallic=0.0, tile_m=0.55, out_res=512),
        "weld_silk": PBRMatSpec("weld_silk", "cloth.silk.golden_cable", tint=(0.88, 0.72, 0.22), keep=0.55, rough_bias=-0.04, metallic=0.08, tile_m=0.50, out_res=512),
        "wicker_basket": PBRMatSpec("wicker_basket", "reed.mat.woven", tint=(0.68, 0.54, 0.34), keep=0.60, rough_bias=0.10, metallic=0.0, tile_m=0.45, out_res=512),
        "waxcloth_dark": PBRMatSpec("waxcloth_dark", "cloth.canvas.oiled", tint=(0.24, 0.26, 0.29), keep=0.52, rough_bias=-0.04, metallic=0.0, tile_m=0.50, out_res=512),
        "iron_forged": PBRMatSpec("iron_forged", "metal.iron.pitted", tint=(0.28, 0.30, 0.34), keep=0.55, rough_bias=0.02, metallic=0.89, tile_m=0.55, out_res=512),
        "steel_mirror": PBRMatSpec("steel_mirror", "metal.steel.hammered", tint=(0.80, 0.84, 0.88), keep=0.48, rough_bias=-0.22, metallic=0.96, tile_m=0.45, out_res=512),
        "tin_hoop": PBRMatSpec("tin_hoop", "metal.steel.brushed", tint=(0.72, 0.76, 0.80), keep=0.52, rough_bias=-0.08, metallic=0.92, tile_m=0.50, out_res=512),
        "bronze_torc": PBRMatSpec("bronze_torc", "metal.bronze.cast", tint=(0.78, 0.57, 0.22), keep=0.54, rough_bias=-0.08, metallic=0.92, tile_m=0.50, out_res=512),
        "copper_godstep": PBRMatSpec("copper_godstep", "metal.copper.mantra", tint=(0.80, 0.42, 0.22), keep=0.54, rough_bias=-0.08, metallic=0.93, tile_m=0.50, out_res=512),
        "brass_glazier": PBRMatSpec("brass_glazier", "metal.brass.burnished", tint=(0.84, 0.66, 0.28), keep=0.50, rough_bias=-0.12, metallic=0.95, tile_m=0.45, out_res=512),
        "xanadu_gilt": PBRMatSpec("xanadu_gilt", "metal.gold", tint=(0.92, 0.74, 0.26), keep=0.48, rough_bias=-0.16, metallic=0.97, tile_m=0.45, out_res=512),
        "ember_molten": PBRMatSpec("ember_molten", "ground.mushroom.glow", tint=(0.98, 0.48, 0.14), keep=0.35, rough_bias=-0.12, metallic=0.0, emissive_factor=[1.95, 0.66, 0.14], tile_m=0.40, out_res=512),
        "clodosriba_glow": PBRMatSpec("clodosriba_glow", "ground.mushroom.glow", tint=(0.52, 0.94, 0.82), keep=0.40, rough_bias=-0.08, metallic=0.0, emissive_factor=[0.65, 1.75, 1.35], tile_m=0.35, out_res=512),
        "lotus_petal": PBRMatSpec("lotus_petal", "cloth.silk", tint=(0.94, 0.72, 0.78), keep=0.45, rough_bias=-0.04, metallic=0.0, tile_m=0.35, out_res=512),
        "plaque_talovolci": PBRMatSpec("plaque_talovolci", "stone.fortress.block", tint=(0.56, 0.54, 0.50), keep=0.22, rough_bias=0.02, metallic=0.18, wrap_repeat=False, out_res=512, painter=_paint_talovolci_ogham_triskele),
        "plaque_vrivolci": PBRMatSpec("plaque_vrivolci", "cloth.wool.fulled", tint=(0.75, 0.22, 0.18), keep=0.20, rough_bias=0.04, metallic=0.12, wrap_repeat=False, out_res=512, painter=_paint_vrivolci_broken_fetter_plaque),
        "plaque_glazier": PBRMatSpec("plaque_glazier", "metal.enamel.scoured", tint=(0.14, 0.32, 0.58), keep=0.18, rough_bias=-0.14, metallic=0.20, wrap_repeat=False, out_res=512, painter=_paint_glazier_vein_and_timetable),
    }


def _op_children(sid: str, op_pos: Tuple[float, float, float], col_size: Tuple[float, float, float]) -> List[SceneNodeSpec]:
    col = build_convex_box_collider(col_size, 0.0)
    return [
        SceneNodeSpec(name=f"{sid}-convcolonly", collider=col),
        SceneNodeSpec(name="Op_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Operator_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Player", translation=(op_pos[0], op_pos[1], op_pos[2] + 0.38)),
    ]


def _spoked_wheel_x(
    mb: MultiMatMeshBuilder, rim_mat: str, tire_mat: str, hub_mat: str,
    radius: float, width: float, cx: float, cy: float, cz: float, n_spokes: int = 8,
) -> None:
    """Complete load-path wheel rotating about X axis (rim + tire + hub + radial spokes)."""
    mb.add_annulus(tire_mat, radius - 0.032, radius, cx - width * 0.5, cx + width * 0.5, n_seg=18, axis="x", offset=(0.0, cy, cz))
    mb.add_annulus(rim_mat, radius - 0.078, radius - 0.032, cx - width * 0.45, cx + width * 0.45, n_seg=18, axis="x", offset=(0.0, cy, cz))
    mb.add_cylinder(hub_mat, 0.068, 0.068, width * 1.35, n_seg=12, axis="x", center=(cx, cy, cz))
    for k in range(n_spokes):
        a = k * TAU / n_spokes
        mb.add_tube_between(rim_mat, (cx, cy, cz), (cx, cy + math.cos(a) * (radius - 0.055), cz + math.sin(a) * (radius - 0.055)), 0.018, 0.015, n_seg=6)


def _spoked_wheel_z(
    mb: MultiMatMeshBuilder, rim_mat: str, tire_mat: str, hub_mat: str,
    radius: float, width: float, cx: float, cy: float, cz: float, n_spokes: int = 8,
) -> None:
    """Complete load-path wheel rotating about Z axis (rim + tire + hub + radial spokes)."""
    mb.add_annulus(tire_mat, radius - 0.032, radius, cz - width * 0.5, cz + width * 0.5, n_seg=18, axis="z", offset=(cx, cy, 0.0))
    mb.add_annulus(rim_mat, radius - 0.078, radius - 0.032, cz - width * 0.45, cz + width * 0.45, n_seg=18, axis="z", offset=(cx, cy, 0.0))
    mb.add_cylinder(hub_mat, 0.068, 0.068, width * 1.35, n_seg=12, axis="z", center=(cx, cy, cz))
    for k in range(n_spokes):
        a = k * TAU / n_spokes
        mb.add_tube_between(rim_mat, (cx, cy, cz), (cx + math.cos(a) * (radius - 0.055), cy + math.sin(a) * (radius - 0.055), cz), 0.018, 0.015, n_seg=6)


def _add_sunwise_spiral_tube(
    mb: MultiMatMeshBuilder, mat: str, cx: float, cy: float, cz: float,
    r_max: float, turns: float, tube_r: float, plane: str = "xy",
) -> None:
    """Strictly sunwise / right-handed (+1, outward clockwise viewed from +Z or +Y) 3D spiral."""
    pts: List[Tuple[float, float, float]] = []
    n = max(14, int(round(turns * 14)))
    for i in range(n + 1):
        t = i / float(n)
        rad = r_max * (0.14 + 0.86 * t)
        ang = t * turns * TAU
        if plane == "xz":
            pts.append((cx + math.cos(ang) * rad, cy, cz + math.sin(ang) * rad))
        else:
            pts.append((cx + math.cos(-ang) * rad, cy + math.sin(-ang) * rad, cz))
    mb.add_polyline_tube(mat, pts, tube_r, n_seg=6)


# ==============================================================================
# 3. EIGHT GIANT HERO STATIONS (`godot/data/stations/giants/<sid>.glb`)
# ==============================================================================

def build_8_giant_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec]]:
    out: List[Tuple[str, SceneNodeSpec]] = []

    # 1. tlv_clivobredos_lungskin_rope_twister_rig
    sid = "tlv_clivobredos_lungskin_rope_twister_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_block", (3.20, 0.14, 2.20), (0.0, 0.07, 0.0))
    # Rear Z-axle laying head-frame at x = -0.82, z = -0.68.. -0.20 (bearing cheeks at z=-0.68, -0.20; wheel at z=-0.44)
    for sz_c in (-0.68, -0.20):
        st.add_box("cloud_oak", (0.24, 1.38, 0.12), (-0.82, 0.83, sz_c))
        st.add_box("bronze_torc", (0.16, 0.16, 0.14), (-0.82, 1.32, sz_c))
    # Central grooved oak laying-top cone post & 3 stretched Scinropos lung-skin strands
    st.add_box("cloud_oak", (0.20, 1.06, 0.20), (0.0, 0.67, 0.10))
    st.add_cylinder("cloud_oak", 0.12, 0.06, 0.28, n_seg=14, axis="x", center=(0.0, 1.24, 0.10))
    for dy_s, dz_s in ((0.06, 0.16), (-0.05, 0.04), (0.05, 0.04)):
        st.add_tube_between("lungskin_rope", (-0.82, 1.32 + dy_s, -0.34), (0.0, 1.24 + dy_s * 0.5, 0.10 + dz_s * 0.3), 0.018, 0.016, n_seg=8)
    st.add_tube_between("lungskin_rope", (0.08, 1.24, 0.10), (0.86, 1.18, 0.26), 0.032, 0.032, n_seg=10)
    # Right X-axle hawser take-up reel standards at x = 0.60, 1.16, z = 0.26 (reel centered at x=0.88, y=1.18, z=0.26)
    for sx_r in (0.60, 1.16):
        st.add_box("cloud_oak", (0.12, 1.22, 0.22), (sx_r, 0.75, 0.26))
        st.add_box("bronze_torc", (0.14, 0.16, 0.16), (sx_r, 1.18, 0.26))
    st.add_quad_panel("plaque_talovolci", 0.46, 0.46, (0.0, 0.68, 0.21))

    pv_twister = MultiMatMeshBuilder("Mesh_StrandTwister", mats)
    pv_twister.add_cylinder("iron_forged", 0.032, 0.032, 0.58, n_seg=10, axis="z", center=(0.0, 0.0, 0.0))
    _spoked_wheel_z(pv_twister, "cloud_oak", "bronze_torc", "iron_forged", 0.34, 0.08, 0.0, 0.0, 0.0, n_spokes=6)

    pv_reel = MultiMatMeshBuilder("Mesh_HawserReel", mats)
    pv_reel.add_cylinder("iron_forged", 0.032, 0.032, 0.66, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    _spoked_wheel_x(pv_reel, "cloud_oak", "lungskin_rope", "bronze_torc", 0.32, 0.18, 0.0, 0.0, 0.0, n_spokes=6)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_MainDrum", translation=(-0.82, 1.32, -0.44), visual=pv_twister),
            SceneNodeSpec(name="Pivot_Flywheel", translation=(0.88, 1.18, 0.26), visual=pv_reel),
        ] + _op_children(sid, (0.0, 0.0, 1.38), (3.20, 1.85, 2.20))
    )))

    # 2. tlv_spirladunon_ship_timber_pit_saw_rig
    sid = "tlv_spirladunon_ship_timber_pit_saw_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_block", (3.40, 0.14, 2.30), (0.0, 0.07, 0.0))
    # Heavy saw-trestle legs & cross-bolsters leaving a wide 0.36 m central saw kerf slot around x = 0.0!
    for sx_t in (-1.05, 1.05):
        for sz_t in (-0.52, 0.52):
            st.add_tube_between("cloud_oak", (sx_t * 1.12, 0.14, sz_t * 1.18), (sx_t * 0.88, 1.16, sz_t * 0.72), 0.095, 0.085, n_seg=8)
        st.add_box("cloud_oak", (0.22, 0.18, 1.16), (sx_t * 0.88, 1.20, 0.0))
    # Split Spirladunon ship-keel oak balks flanking the kerf slot (x = -0.82..-0.22 and x = +0.22..+0.82)
    for sx_b in (-0.54, 0.54):
        st.add_box("cloud_oak", (0.58, 0.28, 0.44), (sx_b, 1.43, 0.0))
        _add_sunwise_spiral_tube(st, "bronze_torc", sx_b, 1.43, 0.23, 0.09, 1.6, 0.008, "xy")
    # Overhead gallows guide-arch at y = 2.46 w/ central bronze guide-sleeve at (0.0, 2.40, 0.0)
    for sz_g in (-0.76, 0.76):
        st.add_box("cloud_oak", (0.16, 2.34, 0.16), (0.0, 1.31, sz_g))
    st.add_box("cloud_oak", (0.22, 0.18, 1.72), (0.0, 2.46, 0.0))
    st.add_cylinder("bronze_torc", 0.062, 0.062, 0.24, n_seg=12, center=(0.0, 2.42, 0.0))
    # Side X-axle crank flywheel standards at x = 1.02, 1.46, z = -0.58 (flywheel at (1.24, 1.10, -0.58))
    for sx_f in (1.02, 1.46):
        st.add_box("cloud_oak", (0.10, 1.14, 0.18), (sx_f, 0.71, -0.58))
        st.add_box("iron_forged", (0.12, 0.14, 0.14), (sx_f, 1.10, -0.58))

    pv_sash = MultiMatMeshBuilder("Mesh_PitSawSash", mats)
    # Central hoist rod (`hypot(x,z) <= 0.032 <= 0.065`) engages Base guide sleeve at (0, 2.42, 0)!
    pv_sash.add_cylinder("iron_forged", 0.026, 0.026, 0.56, n_seg=10, center=(0.0, 0.76, 0.0))
    for sz_s in (-0.28, 0.28):
        pv_sash.add_box("cloud_oak", (0.06, 0.92, 0.06), (0.0, 0.0, sz_s))
    for sy_s in (-0.44, 0.44):
        pv_sash.add_box("cloud_oak", (0.07, 0.07, 0.64), (0.0, sy_s, 0.0))
    pv_sash.add_box("steel_mirror", (0.012, 0.82, 0.08), (0.0, 0.0, 0.0))

    pv_saw_fw = MultiMatMeshBuilder("Mesh_SawFlywheel", mats)
    pv_saw_fw.add_cylinder("iron_forged", 0.030, 0.030, 0.54, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    _spoked_wheel_x(pv_saw_fw, "cloud_oak", "bronze_torc", "iron_forged", 0.34, 0.08, 0.0, 0.0, 0.0, n_spokes=8)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_PullRope", translation=(0.0, 1.44, 0.0), visual=pv_sash),
            SceneNodeSpec(name="Pivot_Flywheel", translation=(1.24, 1.10, -0.58), visual=pv_saw_fw),
        ] + _op_children(sid, (0.0, 0.0, 1.42), (3.40, 2.58, 2.30))
    )))

    # 3. tlv_godstep_tin_copper_bronze_tilt_rig
    sid = "tlv_godstep_tin_copper_bronze_tilt_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_block", (3.10, 0.14, 2.30), (0.0, 0.07, 0.0))
    # Volcanic basalt smelting hearth on left (x = -0.68, z = -0.10) inlaid w/ aura-quartz & ember bed
    st.add_box("basalt_block", (0.96, 0.72, 0.96), (-0.68, 0.50, -0.10))
    st.add_sphere("ember_molten", 0.30, center=(-0.68, 0.88, -0.10), scale_xyz=(1.0, 0.42, 1.0))
    st.add_crystal_prism("aura_quartz", (-1.08, 0.86, -0.44), (-0.18, 1.0, -0.12), 0.065, 0.24, n_sides=6)
    st.add_quad_panel("plaque_talovolci", 0.48, 0.48, (-0.68, 0.52, 0.39))
    # Bellows bag + tuyere + rear clevis posts at x = -0.82, -0.54, y = 1.38, z = -0.82
    st.add_box("lungskin_rope", (0.46, 0.28, 0.42), (-0.68, 0.74, -0.72))
    st.add_tube_between("copper_godstep", (-0.68, 0.78, -0.50), (-0.68, 0.82, -0.36), 0.036, 0.028, n_seg=8)
    for sx_b in (-0.82, -0.54):
        st.add_box("cloud_oak", (0.08, 1.32, 0.12), (sx_b, 0.80, -0.82))
        st.add_box("iron_forged", (0.10, 0.14, 0.14), (sx_b, 1.38, -0.82))
    # Right tilt-crucible gantry over basalt oxhide-ingot mould table (x = 0.66, z = 0.08)
    st.add_box("basalt_block", (0.86, 0.38, 0.68), (0.66, 0.33, 0.08))
    st.add_box("copper_godstep", (0.34, 0.04, 0.24), (0.66, 0.53, 0.08))
    for sx_c in (0.28, 1.04):
        st.add_box("basalt_block", (0.16, 1.18, 0.22), (sx_c, 0.73, 0.08))
        st.add_box("bronze_torc", (0.18, 0.16, 0.16), (sx_c, 1.24, 0.08))

    pv_bellows = MultiMatMeshBuilder("Mesh_GodstepBellows", mats)
    pv_bellows.add_cylinder("iron_forged", 0.028, 0.028, 0.36, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_bellows.add_box("cloud_oak", (0.08, 0.08, 0.92), (0.0, 0.0, 0.36))
    pv_bellows.add_sphere("bronze_torc", 0.055, center=(0.0, 0.0, 0.82))

    pv_crucible = MultiMatMeshBuilder("Mesh_TiltCrucible", mats)
    pv_crucible.add_cylinder("iron_forged", 0.032, 0.032, 0.86, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_crucible.add_lathe("basalt_block", [(0.0, -0.26), (0.16, -0.22), (0.21, 0.08), (0.18, 0.10), (0.0, 0.08)], n_seg=16)
    pv_crucible.add_cylinder("ember_molten", 0.16, 0.16, 0.04, n_seg=14, center=(0.0, 0.09, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BellowsArm", translation=(-0.68, 1.38, -0.82), visual=pv_bellows),
            SceneNodeSpec(name="Pivot_CradlePitch", translation=(0.66, 1.24, 0.08), visual=pv_crucible),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(-0.68, 0.96, -0.10)),
        ] + _op_children(sid, (0.0, 0.0, 1.40), (3.10, 1.78, 2.30))
    )))

    # 4. tlv_high_king_spiral_moot_carnyx_altar_rig
    sid = "tlv_high_king_spiral_moot_carnyx_altar_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("granite_menhir", (3.00, 0.16, 2.50), (0.0, 0.08, 0.0))
    st.add_cylinder("granite_menhir", 1.08, 1.02, 0.18, n_seg=20, center=(0.0, 0.25, 0.08))
    # Central sunwise spiral hearth & royal gold-torc offering block
    st.add_cylinder("basalt_block", 0.42, 0.38, 0.28, n_seg=16, center=(0.0, 0.48, 0.34))
    st.add_sphere("ember_molten", 0.24, center=(0.0, 0.64, 0.34), scale_xyz=(1.0, 0.38, 1.0))
    st.add_torus("xanadu_gilt", 0.16, 0.024, n_maj=18, n_min=8, arc0=0.25, arc1=TAU - 0.25, offset=(0.0, 0.36, 0.84))
    # Left Z-axle learned-order bronze calendar wheel gantry (x = -0.78, z = -0.64..-0.16)
    for sz_m in (-0.64, -0.16):
        st.add_box("cloud_oak", (0.18, 1.56, 0.12), (-0.78, 0.94, sz_m))
        st.add_box("bronze_torc", (0.16, 0.16, 0.14), (-0.78, 1.56, sz_m))
    # Right X-axis twin-carnyx chime arch (x = 0.34..1.18, z = -0.36; top hanger clevis at (0.76, 1.98, -0.36))
    for sx_a in (0.34, 1.18):
        st.add_box("granite_menhir", (0.20, 1.92, 0.22), (sx_a, 1.12, -0.36))
    st.add_box("cloud_oak", (1.08, 0.18, 0.24), (0.76, 2.12, -0.36))
    for sx_cl in (0.68, 0.84):
        st.add_box("bronze_torc", (0.04, 0.16, 0.12), (sx_cl, 1.98, -0.36))
    st.add_quad_panel("plaque_talovolci", 0.56, 0.56, (-0.78, 0.66, -0.09))

    pv_cal = MultiMatMeshBuilder("Mesh_BronzeCalendarWheel", mats)
    pv_cal.add_cylinder("bronze_torc", 0.032, 0.032, 0.56, n_seg=10, axis="z", center=(0.0, 0.0, 0.0))
    _spoked_wheel_z(pv_cal, "bronze_torc", "xanadu_gilt", "cloud_oak", 0.42, 0.06, 0.0, 0.0, 0.0, n_spokes=12)

    pv_yoke = MultiMatMeshBuilder("Mesh_CarnyxChimeYoke", mats)
    pv_yoke.add_cylinder("bronze_torc", 0.026, 0.026, 0.22, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    for sx_h in (-0.12, 0.12):
        pv_yoke.add_tube_between("bronze_torc", (sx_h, -0.02, 0.0), (sx_h, -0.56, 0.04), 0.022, 0.046, n_seg=10)
        pv_yoke.add_box("xanadu_gilt", (0.07, 0.09, 0.14), (sx_h, -0.60, 0.09))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_MainDrum", translation=(-0.78, 1.56, -0.40), visual=pv_cal),
            SceneNodeSpec(name="Pivot_BellYoke", translation=(0.76, 1.96, -0.36), visual=pv_yoke),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(0.0, 0.72, 0.34)),
        ] + _op_children(sid, (0.0, 0.0, 1.48), (3.00, 2.24, 2.50))
    )))

    # 5. vrv_rilleforge_chainbreaker_anvil_helve_rig (ZERO Dalab Solar-Eye!)
    sid = "vrv_rilleforge_chainbreaker_anvil_helve_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_block", (3.50, 0.14, 2.40), (0.0, 0.07, 0.0))
    # Lava-tube Clodosriba forge on left (x = -1.02, z = -0.32)
    st.add_box("basalt_block", (0.94, 0.78, 0.94), (-1.02, 0.53, -0.32))
    st.add_sphere("ember_molten", 0.28, center=(-1.02, 0.94, -0.32), scale_xyz=(1.0, 0.42, 1.0))
    st.add_quad_panel("plaque_vrivolci", 0.52, 0.52, (-1.02, 0.54, 0.16))
    # Massive chain-breaker anvil at (0.18, 0.14..0.82, 0.44) w/ sundered iron shackle trophies around base
    st.add_cylinder("cork_oak", 0.34, 0.30, 0.48, n_seg=14, center=(0.18, 0.38, 0.44))
    st.add_box("iron_forged", (0.68, 0.22, 0.28), (0.18, 0.73, 0.44))
    st.add_torus("iron_forged", 0.14, 0.022, n_maj=14, n_min=6, arc0=0.4, arc1=TAU - 0.8, offset=(0.54, 0.24, 0.44))
    # Helve trunnion standards at x = -0.08, 0.44, z = -0.44 (pivot at (0.18, 1.30, -0.44))
    for sx_h in (-0.08, 0.44):
        st.add_box("cork_oak", (0.14, 1.28, 0.20), (sx_h, 0.78, -0.44))
        st.add_box("iron_forged", (0.16, 0.16, 0.16), (sx_h, 1.30, -0.44))
    # Rear X-axle cam-wheel standards at x = 0.82, 1.34, z = -0.58 (cam-wheel at (1.08, 1.06, -0.58))
    for sx_w in (0.82, 1.34):
        st.add_box("cork_oak", (0.12, 1.12, 0.20), (sx_w, 0.70, -0.58))
        st.add_box("iron_forged", (0.14, 0.16, 0.16), (sx_w, 1.06, -0.58))

    pv_cam = MultiMatMeshBuilder("Mesh_RilleCamWheel", mats)
    pv_cam.add_cylinder("iron_forged", 0.034, 0.034, 0.62, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    _spoked_wheel_x(pv_cam, "cork_oak", "iron_forged", "tin_hoop", 0.38, 0.12, 0.0, 0.0, 0.0, n_spokes=8)

    pv_helve = MultiMatMeshBuilder("Mesh_ChainbreakerHelve", mats)
    pv_helve.add_cylinder("iron_forged", 0.032, 0.032, 0.62, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_helve.add_box("cork_oak", (0.15, 0.15, 1.16), (0.0, 0.0, 0.42))
    pv_helve.add_box("steel_mirror", (0.18, 0.22, 0.18), (0.0, -0.09, 0.88))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_Camshaft", translation=(1.08, 1.06, -0.58), visual=pv_cam),
            SceneNodeSpec(name="Pivot_HelveBeam", translation=(0.18, 1.30, -0.44), visual=pv_helve),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(-1.02, 1.02, -0.32)),
        ] + _op_children(sid, (0.18, 0.0, 1.48), (3.50, 1.85, 2.40))
    )))

    # 6. vrv_tallwalls_nitre_saltpeter_leach_vat_rig
    sid = "vrv_tallwalls_nitre_saltpeter_leach_vat_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_block", (3.30, 0.14, 2.40), (0.0, 0.07, 0.0))
    # Left boiling copper nitre cauldron in basalt fire-ring (x = -0.66, z = 0.0) + overhead hoist gantry
    st.add_cylinder("basalt_block", 0.62, 0.58, 0.52, n_seg=18, center=(-0.66, 0.40, 0.0))
    st.add_annulus("copper_godstep", 0.48, 0.56, 0.64, 0.84, n_seg=18, offset=(-0.66, 0.0, 0.0))
    st.add_cylinder("nitre_crystal", 0.47, 0.47, 0.04, n_seg=16, center=(-0.66, 0.72, 0.0))
    for sz_g in (-0.78, 0.78):
        st.add_box("cork_oak", (0.16, 2.24, 0.16), (-0.66, 1.26, sz_g))
    st.add_box("cork_oak", (0.22, 0.18, 1.76), (-0.66, 2.38, 0.0))
    st.add_cylinder("iron_forged", 0.058, 0.058, 0.24, n_seg=12, center=(-0.66, 2.32, 0.0))
    # Right coopered cork-oak crystallization agitator vat (x = 0.78, z = 0.0) w/ overhead bridge bearing
    st.add_annulus("cork_oak", 0.46, 0.54, 0.14, 0.96, n_seg=18, offset=(0.78, 0.0, 0.0))
    st.add_annulus("tin_hoop", 0.53, 0.555, 0.32, 0.38, n_seg=18, offset=(0.78, 0.0, 0.0))
    st.add_annulus("tin_hoop", 0.53, 0.555, 0.76, 0.82, n_seg=18, offset=(0.78, 0.0, 0.0))
    st.add_cylinder("nitre_crystal", 0.45, 0.45, 0.06, n_seg=16, center=(0.78, 0.42, 0.0))
    for sz_a in (-0.54, 0.54):
        st.add_box("cork_oak", (0.12, 0.44, 0.12), (0.78, 1.16, sz_a))
    st.add_box("cork_oak", (0.18, 0.12, 1.20), (0.78, 1.38, 0.0))
    st.add_cylinder("iron_forged", 0.052, 0.052, 0.18, n_seg=12, center=(0.78, 1.38, 0.0))
    st.add_quad_panel("plaque_vrivolci", 0.46, 0.46, (0.06, 0.58, 0.58))

    pv_basket = MultiMatMeshBuilder("Mesh_NitreLeachBasket", mats)
    pv_basket.add_cylinder("iron_forged", 0.024, 0.024, 0.88, n_seg=8, center=(0.0, 0.46, 0.0))
    pv_basket.add_cylinder("copper_godstep", 0.24, 0.28, 0.24, n_seg=14, center=(0.0, -0.02, 0.0))
    pv_basket.add_sphere("nitre_crystal", 0.21, center=(0.0, 0.08, 0.0), scale_xyz=(1.0, 0.45, 1.0))

    pv_paddle = MultiMatMeshBuilder("Mesh_NitreAgitatorShaft", mats)
    pv_paddle.add_cylinder("iron_forged", 0.032, 0.032, 0.88, n_seg=10, center=(0.0, -0.20, 0.0))
    pv_paddle.add_box("cork_oak", (0.64, 0.10, 0.05), (0.0, -0.52, 0.0))
    pv_paddle.add_box("cork_oak", (0.05, 0.10, 0.64), (0.0, -0.36, 0.0))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BucketRope", translation=(-0.66, 1.44, 0.0), visual=pv_basket),
            SceneNodeSpec(name="Pivot_WheelShaft", translation=(0.78, 1.24, 0.0), visual=pv_paddle),
        ] + _op_children(sid, (0.0, 0.0, 1.46), (3.30, 2.48, 2.40))
    )))

    # 7. vrv_gatestep_boulder_deadfall_release_rig
    sid = "vrv_gatestep_boulder_deadfall_release_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_block", (3.40, 0.16, 2.60), (0.0, 0.08, 0.0))
    # Inclined twin cork-oak boulder chute beams + seated vesicular basalt crag-boulders
    for sx_r in (-0.52, 0.52):
        st.add_box("cork_oak", (0.20, 1.26, 0.22), (sx_r, 0.79, -0.68))
        st.add_box("cork_oak", (0.20, 0.68, 0.22), (sx_r, 0.50, 0.74))
        st.add_tube_between("cork_oak", (sx_r, 1.34, -0.74), (sx_r, 0.78, 0.82), 0.095, 0.095, n_seg=8)
    # Slatted chute floor between the rails (rail centre line y = 1.34 - 0.359 * (z + 0.74)), so the boulders bear on it
    def _rail_y(z: float) -> float:
        return 1.34 - (z + 0.74) * (0.56 / 1.56)
    for sz_s in (-0.62, -0.44, -0.26, -0.08, 0.10, 0.28, 0.46, 0.64):
        st.add_cylinder("cork_oak", 0.05, 0.05, 1.04, n_seg=8, axis="x", center=(0.0, _rail_y(sz_s), sz_s))
    for bz, br in ((-0.50, 0.28), (0.14, 0.26)):
        by = _rail_y(bz) + 0.05 + br * 0.92 - 0.07
        st.add_sphere("basalt_block", br, center=(0.0, by, bz), scale_xyz=(1.08, 0.92, 1.0))
    # Trip-lever gallows arch at z = 0.52 (X-axis clevis cheeks at x = -0.28, 0.28, y = 1.84)
    for sx_g in (-0.76, 0.76):
        st.add_box("cork_oak", (0.18, 1.86, 0.20), (sx_g, 1.09, 0.52))
    st.add_box("cork_oak", (1.74, 0.18, 0.22), (0.0, 2.02, 0.52))
    for sx_cl in (-0.28, 0.28):
        st.add_box("iron_forged", (0.08, 0.24, 0.16), (sx_cl, 1.84, 0.52))
    # Side Z-axle chain-windlass standards at x = 1.16, z = -0.78..-0.26 (windlass at (1.16, 1.12, -0.52))
    for sz_w in (-0.78, -0.26):
        st.add_box("cork_oak", (0.22, 1.16, 0.12), (1.16, 0.74, sz_w))
        st.add_box("iron_forged", (0.16, 0.16, 0.14), (1.16, 1.12, sz_w))
    st.add_quad_panel("plaque_vrivolci", 0.52, 0.52, (-0.76, 0.84, 0.64))

    pv_winch = MultiMatMeshBuilder("Mesh_DeadfallWindlass", mats)
    pv_winch.add_cylinder("iron_forged", 0.034, 0.034, 0.60, n_seg=10, axis="z", center=(0.0, 0.0, 0.0))
    _spoked_wheel_z(pv_winch, "cork_oak", "iron_forged", "tin_hoop", 0.36, 0.12, 0.0, 0.0, 0.0, n_spokes=6)

    pv_trip = MultiMatMeshBuilder("Mesh_DeadfallReleaseArm", mats)
    pv_trip.add_cylinder("iron_forged", 0.030, 0.030, 0.64, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_trip.add_box("iron_forged", (0.12, 0.12, 0.90), (0.0, 0.0, -0.25))
    pv_trip.add_sphere("basalt_block", 0.11, center=(0.0, 0.0, -0.66))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_WindlassCrank", translation=(1.16, 1.12, -0.52), visual=pv_winch),
            SceneNodeSpec(name="Pivot_ReleaseLever", translation=(0.0, 1.80, 0.52), visual=pv_trip),
        ] + _op_children(sid, (0.0, 0.0, -1.52), (3.40, 2.14, 2.60))
    )))

    # 8. vrv_cloudstep_madder_weld_fulling_trough_rig
    sid = "vrv_cloudstep_madder_weld_fulling_trough_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_block", (3.20, 0.14, 2.30), (0.0, 0.07, 0.0))
    # Stone-curbed cork-oak madder fulling trough at (x = -0.24, z = 0.24) + weld-silk drying horse
    st.add_box("cork_oak", (1.46, 0.44, 0.82), (-0.24, 0.36, 0.24))
    st.add_box("madder_vat", (1.28, 0.06, 0.64), (-0.24, 0.57, 0.24))
    for sx_d in (0.86, 1.32):
        st.add_box("cork_oak", (0.10, 1.24, 0.10), (sx_d, 0.76, 0.34))
    st.add_cylinder("cork_oak", 0.045, 0.045, 0.62, n_seg=10, axis="x", center=(1.09, 1.34, 0.34))
    st.add_box("weld_silk", (0.36, 0.54, 0.12), (1.09, 1.06, 0.34))
    # Upper X-trunnion standards for fulling stocks at x = -0.68, 0.20, z = -0.54 (pivot at (-0.24, 1.48, -0.54))
    for sx_s in (-0.68, 0.20):
        st.add_box("cork_oak", (0.14, 1.50, 0.18), (sx_s, 0.89, -0.54))
        st.add_box("iron_forged", (0.16, 0.16, 0.16), (sx_s, 1.48, -0.54))
    # Right X-axle tappet flywheel standards at x = 0.68, 1.22, z = -0.54 (wheel at (0.95, 1.04, -0.54))
    for sx_fw in (0.68, 1.22):
        st.add_box("cork_oak", (0.12, 1.08, 0.18), (sx_fw, 0.68, -0.54))
        st.add_box("iron_forged", (0.14, 0.16, 0.16), (sx_fw, 1.04, -0.54))

    pv_stocks = MultiMatMeshBuilder("Mesh_FullingStocks", mats)
    pv_stocks.add_cylinder("iron_forged", 0.032, 0.032, 0.96, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    for sx_m in (-0.20, 0.20):
        pv_stocks.add_box("cork_oak", (0.11, 0.11, 0.82), (sx_m, 0.0, 0.38))
        pv_stocks.add_box("cork_oak", (0.16, 0.36, 0.18), (sx_m, -0.22, 0.76))

    pv_tappet = MultiMatMeshBuilder("Mesh_TappetWheel", mats)
    pv_tappet.add_cylinder("iron_forged", 0.032, 0.032, 0.64, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    _spoked_wheel_x(pv_tappet, "cork_oak", "tin_hoop", "iron_forged", 0.36, 0.10, 0.0, 0.0, 0.0, n_spokes=8)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_FullingStock", translation=(-0.24, 1.48, -0.54), visual=pv_stocks),
            SceneNodeSpec(name="Pivot_Flywheel", translation=(0.95, 1.04, -0.54), visual=pv_tappet),
        ] + _op_children(sid, (-0.24, 0.0, 1.38), (3.20, 1.76, 2.30))
    )))

    return out


# ==============================================================================
# 4. SIX GLAZIER HERO STATIONS (`godot/data/stations/glaziers/<sid>.glb`)
# ==============================================================================

def build_6_glazier_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, SceneNodeSpec]]:
    out: List[Tuple[str, SceneNodeSpec]] = []

    # 1. lw_cullet_glassblowing_gloryhole_rig
    sid = "lw_cullet_glassblowing_gloryhole_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("precast_ring", (2.70, 0.14, 2.20), (0.0, 0.07, 0.0))
    # Beehive cholet-whitewashed & gilt glory-hole furnace at (-0.36, 0.14..1.52, -0.10)
    st.add_cylinder("cholet_white", 0.68, 0.62, 0.78, n_seg=18, center=(-0.36, 0.53, -0.10))
    st.add_lathe("cholet_front", [(0.62, 0.0), (0.52, 0.34), (0.22, 0.58), (0.20, 0.72), (0.0, 0.72)], n_seg=18, offset=(-0.36, 0.92, -0.10))
    st.add_annulus("xanadu_gilt", 0.22, 0.30, 0.56, 0.60, n_seg=16, axis="z", offset=(-0.36, 0.96, 0.0))
    st.add_cylinder("ember_molten", 0.21, 0.21, 0.06, n_seg=16, axis="z", center=(-0.36, 0.96, 0.54))
    # Pintle hinge brackets at (-0.02, 0.96, 0.58) for radiation baffle door
    for sy_h in (0.82, 1.10):
        st.add_box("brass_glazier", (0.08, 0.05, 0.08), (-0.02, sy_h, 0.58))
    # Polished steel marvering bench & blowpipe yokes on right (x = 0.78, z = 0.16)
    st.add_box("birch_pale", (0.68, 0.70, 0.92), (0.78, 0.49, 0.16))
    st.add_box("steel_mirror", (0.64, 0.06, 0.86), (0.78, 0.87, 0.16))
    # Rear X-axis bellows clevis standards at x = -0.52, -0.20, z = -0.86 (bellows pivot at (-0.36, 1.28, -0.86))
    st.add_box("waxcloth_dark", (0.42, 0.26, 0.34), (-0.36, 0.72, -0.78))
    for sx_b in (-0.52, -0.20):
        st.add_box("birch_pale", (0.08, 1.20, 0.12), (sx_b, 0.74, -0.86))
        st.add_box("brass_glazier", (0.10, 0.14, 0.14), (sx_b, 1.28, -0.86))

    pv_door = MultiMatMeshBuilder("Mesh_GloryholeDoor", mats)
    pv_door.add_cylinder("brass_glazier", 0.024, 0.024, 0.34, n_seg=10, center=(0.0, 0.0, 0.0))
    pv_door.add_box("brass_glazier", (0.34, 0.32, 0.03), (-0.18, 0.0, 0.04))
    pv_door.add_quad_panel("plaque_glazier", 0.26, 0.24, (-0.18, 0.0, 0.06))

    pv_gbel = MultiMatMeshBuilder("Mesh_GloryholeBellows", mats)
    pv_gbel.add_cylinder("brass_glazier", 0.024, 0.024, 0.38, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_gbel.add_box("birch_pale", (0.07, 0.07, 0.78), (0.0, 0.0, -0.28))
    pv_gbel.add_sphere("xanadu_gilt", 0.048, center=(0.0, 0.0, -0.66))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_FireboxDoor", translation=(-0.02, 0.96, 0.58), visual=pv_door),
            SceneNodeSpec(name="Pivot_BellowsArm", translation=(-0.36, 1.28, -0.86), visual=pv_gbel),
            SceneNodeSpec(name="Socket_EmberGlow", translation=(-0.36, 0.96, 0.62)),
        ] + _op_children(sid, (0.20, 0.0, 1.35), (2.70, 1.72, 2.20))
    )))

    # 2. lw_potch_moonglass_wet_gangsaw_rig
    sid = "lw_potch_moonglass_wet_gangsaw_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("precast_ring", (2.80, 0.14, 2.10), (0.0, 0.07, 0.0))
    # Wet-cutting opaline basin & clamped raw potch-opal matrix block at (-0.18, 0.14..0.88, 0.0)
    st.add_box("cholet_white", (1.62, 0.56, 0.96), (-0.18, 0.42, 0.0))
    st.add_box("sinter_opaline", (1.46, 0.04, 0.80), (-0.18, 0.71, 0.0))
    st.add_box("potch_matrix", (0.54, 0.24, 0.42), (-0.18, 0.84, 0.0))
    # Twin bronze horizontal slide ways at z = -0.44, +0.44, top at y = 0.94 (engages Pivot_RiflingCarriage saddle y_local<=0.06!)
    for sz_w in (-0.44, 0.44):
        st.add_box("birch_pale", (1.58, 0.22, 0.10), (-0.18, 0.81, sz_w))
        st.add_box("brass_glazier", (1.54, 0.04, 0.08), (-0.18, 0.94, sz_w))
    # High overhead celadon milky-water drip cistern arch at y = 1.72 (well clear of sliding gangsaw!)
    for sx_c in (-0.92, 0.56):
        st.add_box("birch_pale", (0.10, 0.78, 0.10), (sx_c, 1.33, -0.44))
    st.add_box("birch_pale", (1.60, 0.10, 0.14), (-0.18, 1.72, -0.44))
    st.add_cylinder("celadon_glaze", 0.16, 0.14, 0.28, n_seg=16, center=(-0.18, 1.90, -0.44))
    # Right X-axle eccentric flywheel standards at x = 0.82, 1.24, z = 0.0 (flywheel at (1.03, 0.94, 0.0))
    for sx_f in (0.82, 1.24):
        st.add_box("birch_pale", (0.10, 0.96, 0.18), (sx_f, 0.62, 0.0))
        st.add_box("brass_glazier", (0.12, 0.14, 0.14), (sx_f, 0.94, 0.0))

    pv_gang = MultiMatMeshBuilder("Mesh_WetGangsawSash", mats)
    # Lower guide shoes (`y_local = 0.0..0.06 <= 0.105`) ride on Base ways at z = ±0.44; upper frame clears potch block!
    for sz_s in (-0.44, 0.44):
        pv_gang.add_box("brass_glazier", (0.86, 0.06, 0.10), (0.0, 0.03, sz_s))
        pv_gang.add_box("birch_pale", (0.08, 0.34, 0.08), (-0.38, 0.22, sz_s))
        pv_gang.add_box("birch_pale", (0.08, 0.34, 0.08), (0.38, 0.22, sz_s))
    for sx_b in (-0.38, 0.38):
        pv_gang.add_box("birch_pale", (0.08, 0.08, 0.96), (sx_b, 0.36, 0.0))
    for wz in (-0.14, -0.07, 0.0, 0.07, 0.14):
        pv_gang.add_tube_between("copper_godstep", (-0.36, 0.24, wz), (0.36, 0.24, wz), 0.006, 0.006, n_seg=6)

    pv_gfw = MultiMatMeshBuilder("Mesh_GangsawFlywheel", mats)
    pv_gfw.add_cylinder("brass_glazier", 0.028, 0.028, 0.50, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    _spoked_wheel_x(pv_gfw, "brass_glazier", "copper_godstep", "xanadu_gilt", 0.30, 0.07, 0.0, 0.0, 0.0, n_spokes=8)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_RiflingCarriage", translation=(-0.18, 0.96, 0.0), visual=pv_gang),
            SceneNodeSpec(name="Pivot_Flywheel", translation=(1.03, 0.94, 0.0), visual=pv_gfw),
        ] + _op_children(sid, (-0.18, 0.0, 1.28), (2.80, 2.06, 2.10))
    )))

    # 3. lw_crystal_opal_lens_lapidary_rig
    sid = "lw_crystal_opal_lens_lapidary_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("precast_ring", (2.30, 0.14, 1.80), (0.0, 0.07, 0.0))
    # Compact 0.94x ergonomic cholet lapidary bench (top y = 0.80)
    for sx_l in (-0.78, 0.78):
        for sz_l in (-0.46, 0.46):
            st.add_box("birch_pale", (0.12, 0.66, 0.12), (sx_l, 0.47, sz_l))
    st.add_box("cholet_front", (1.68, 0.10, 1.04), (0.0, 0.82, 0.0))
    # Splash basin around vertical spindle at (-0.28, 0.87, 0.04) + moonglass inspection lamp + prism rack
    st.add_annulus("copper_godstep", 0.34, 0.39, 0.87, 0.98, n_seg=20, offset=(-0.28, 0.0, 0.04))
    st.add_cylinder("brass_glazier", 0.056, 0.056, 0.12, n_seg=12, center=(-0.28, 0.91, 0.04))
    st.add_box("birch_pale", (0.10, 0.56, 0.10), (0.58, 1.15, -0.34))
    st.add_cylinder("moonglass_glow", 0.11, 0.13, 0.22, n_seg=8, center=(0.58, 1.48, -0.22))
    for px_o in (0.32, 0.48, 0.64):
        st.add_crystal_prism("opal_fire", (px_o, 0.87, 0.18), (0.0, 1.0, 0.0), 0.042, 0.13, n_sides=6)
    # Under-bench X-axle treadle flywheel bearings at x = 0.14, 0.58, y = 0.48, z = -0.10
    for sx_t in (0.14, 0.58):
        st.add_box("birch_pale", (0.08, 0.44, 0.14), (sx_t, 0.36, -0.10))
        st.add_box("brass_glazier", (0.10, 0.12, 0.12), (sx_t, 0.48, -0.10))

    pv_lap = MultiMatMeshBuilder("Mesh_LapidaryWheel", mats)
    pv_lap.add_cylinder("brass_glazier", 0.030, 0.030, 0.34, n_seg=10, center=(0.0, -0.06, 0.0))
    pv_lap.add_cylinder("copper_godstep", 0.24, 0.24, 0.04, n_seg=20, center=(0.0, 0.08, 0.0))
    pv_lap.add_cylinder("opal_fire", 0.14, 0.14, 0.02, n_seg=16, center=(0.0, 0.11, 0.0))

    pv_treadle = MultiMatMeshBuilder("Mesh_LapidaryFlywheel", mats)
    pv_treadle.add_cylinder("iron_forged", 0.026, 0.026, 0.52, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    _spoked_wheel_x(pv_treadle, "brass_glazier", "iron_forged", "xanadu_gilt", 0.24, 0.06, 0.0, 0.0, 0.0, n_spokes=6)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_WheelShaft", translation=(-0.28, 0.98, 0.04), visual=pv_lap),
            SceneNodeSpec(name="Pivot_Flywheel", translation=(0.36, 0.48, -0.10), visual=pv_treadle),
            SceneNodeSpec(name="Socket_LampGlow", translation=(0.58, 1.48, -0.22)),
        ] + _op_children(sid, (-0.28, 0.0, 1.18), (2.30, 1.66, 1.80))
    )))

    # 4. lw_seeing_mirror_silvering_tilt_rig
    sid = "lw_seeing_mirror_silvering_tilt_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("precast_ring", (2.50, 0.14, 2.00), (0.0, 0.07, 0.0))
    # Slate amalgam drainage trough below + twin whitewashed & gilt trunnion standards at x = -0.62, +0.62, z = 0.0
    st.add_box("basalt_block", (1.06, 0.24, 0.78), (0.0, 0.26, 0.0))
    st.add_box("steel_mirror", (0.90, 0.03, 0.62), (0.0, 0.39, 0.0))
    for sx_m in (-0.64, 0.64):
        st.add_box("cholet_white", (0.18, 1.16, 0.24), (sx_m, 0.72, 0.0))
        st.add_box("xanadu_gilt", (0.20, 0.18, 0.18), (sx_m, 1.24, 0.0))
    # Side Z-axle vernier worm-gear pedestal at x = 1.04, z = -0.32..0.12 (vernier wheel at (1.04, 1.04, -0.10))
    for sz_v in (-0.28, 0.08):
        st.add_box("birch_pale", (0.16, 0.98, 0.10), (1.04, 0.63, sz_v))
        st.add_box("brass_glazier", (0.14, 0.14, 0.12), (1.04, 1.04, sz_v))
    st.add_quad_panel("plaque_glazier", 0.44, 0.44, (-0.64, 0.68, 0.13))

    pv_mirror = MultiMatMeshBuilder("Mesh_SeeingMirrorTilt", mats)
    pv_mirror.add_cylinder("brass_glazier", 0.032, 0.032, 1.36, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_mirror.add_cylinder("xanadu_gilt", 0.46, 0.46, 0.06, n_seg=8, center=(0.0, 0.0, 0.0))
    pv_mirror.add_cylinder("steel_mirror", 0.40, 0.40, 0.075, n_seg=16, center=(0.0, 0.0, 0.0))

    pv_vern = MultiMatMeshBuilder("Mesh_SilveringVernier", mats)
    pv_vern.add_cylinder("brass_glazier", 0.026, 0.026, 0.44, n_seg=10, axis="z", center=(0.0, 0.0, 0.0))
    _spoked_wheel_z(pv_vern, "brass_glazier", "xanadu_gilt", "copper_godstep", 0.22, 0.05, 0.0, 0.0, 0.0, n_spokes=8)

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_SpeculumMirror", translation=(0.0, 1.24, 0.0), visual=pv_mirror),
            SceneNodeSpec(name="Pivot_Vernier", translation=(1.04, 1.04, -0.10), visual=pv_vern),
        ] + _op_children(sid, (0.0, 0.0, 1.26), (2.60, 1.62, 2.00))
    )))

    # 5. lw_stair_foot_fifth_assay_balance_rig
    sid = "lw_stair_foot_fifth_assay_balance_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("precast_ring", (2.40, 0.14, 1.70), (0.0, 0.07, 0.0))
    # Cholet & gilt treaty assay table (top y = 0.84) + Register of the Veins plaque + opal sorting tray
    st.add_box("cholet_white", (1.76, 0.70, 0.88), (0.0, 0.49, 0.0))
    st.add_box("cholet_front", (1.84, 0.08, 0.96), (0.0, 0.88, 0.0))
    st.add_quad_panel("plaque_glazier", 0.56, 0.46, (0.0, 0.50, 0.45))
    st.add_box("xanadu_gilt", (0.34, 0.04, 0.24), (0.0, 0.94, 0.24))
    for ox_s in (-0.10, 0.0, 0.10):
        st.add_sphere("opal_fire", 0.032, center=(ox_s, 0.97, 0.24), scale_xyz=(1.2, 0.65, 1.0))
    # Central Z-axis knife-edge balance pillar cheeks at z = -0.10, +0.06, y = 1.66 (pivot at (0.0, 1.66, -0.02))
    for sz_p in (-0.10, 0.06):
        st.add_box("brass_glazier", (0.10, 0.82, 0.05), (0.0, 1.33, sz_p))
    # Outer gilt assay-case arch w/ twin upper pan-arrestment guide collars at (-0.54, 1.56, -0.02) & (+0.54, 1.56, -0.02)!
    for sx_a in (-0.78, 0.78):
        st.add_box("birch_pale", (0.10, 0.98, 0.10), (sx_a, 1.41, -0.02))
    st.add_box("xanadu_gilt", (1.68, 0.08, 0.12), (0.0, 1.92, -0.02))
    for sx_pan in (-0.54, 0.54):
        st.add_box("brass_glazier", (0.06, 0.34, 0.06), (sx_pan, 1.73, -0.02))
        st.add_annulus("xanadu_gilt", 0.035, 0.065, 1.54, 1.59, n_seg=14, offset=(sx_pan, 0.0, -0.02))

    pv_beam = MultiMatMeshBuilder("Mesh_FifthAssayBeam", mats)
    pv_beam.add_cylinder("xanadu_gilt", 0.024, 0.024, 0.22, n_seg=10, axis="z", center=(0.0, 0.0, 0.0))
    pv_beam.add_box("xanadu_gilt", (0.86, 0.045, 0.035), (0.0, 0.0, 0.0))
    pv_beam.add_cylinder("brass_glazier", 0.016, 0.004, 0.18, n_seg=8, center=(0.0, 0.10, 0.0))

    def _make_assay_pan(nm_p: str, is_opal: bool) -> MultiMatMeshBuilder:
        mp = MultiMatMeshBuilder(nm_p, mats)
        # Central suspension rod (`hypot(x,z) <= 0.02 <= 0.065`) engages Base arrestment ring at y_local = +0.24!
        mp.add_cylinder("brass_glazier", 0.014, 0.014, 0.44, n_seg=8, center=(0.0, 0.04, 0.0))
        mp.add_cylinder("celadon_glaze", 0.14, 0.11, 0.04, n_seg=16, center=(0.0, -0.18, 0.0))
        if is_opal:
            mp.add_sphere("opal_fire", 0.055, center=(0.0, -0.14, 0.0), scale_xyz=(1.1, 0.7, 1.0))
        else:
            mp.add_cylinder("xanadu_gilt", 0.042, 0.038, 0.06, n_seg=12, center=(0.0, -0.13, 0.0))
        return mp

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec(name="Pivot_BalanceBeam", translation=(0.0, 1.66, -0.02), visual=pv_beam),
            SceneNodeSpec(name="Pivot_PanPivot_L", translation=(-0.54, 1.32, -0.02), visual=_make_assay_pan("Mesh_PanL", True)),
            SceneNodeSpec(name="Pivot_PanPivot_R", translation=(0.54, 1.32, -0.02), visual=_make_assay_pan("Mesh_PanR", False)),
        ] + _op_children(sid, (0.0, 0.0, 1.16), (2.40, 2.00, 1.70))
    )))

    # 6. lw_ledge_spicule_click_wheel_row_rig
    sid = "lw_ledge_spicule_click_wheel_row_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("precast_ring", (2.80, 0.16, 1.40), (0.0, 0.08, 0.0))
    # Battered Potala-style whitewashed cholet & gilt shrine frame w/ lower step-sockets (y=0.76) & upper lintel sockets (y=1.64)
    st.add_box("cholet_white", (2.44, 0.58, 0.62), (0.0, 0.45, -0.06))
    for sx_p in (-1.12, -0.38, 0.38, 1.12):
        st.add_box("birch_pale", (0.14, 0.94, 0.16), (sx_p, 1.20, -0.06))
    st.add_box("cholet_front", (2.56, 0.20, 0.74), (0.0, 1.74, -0.06))
    st.add_box("xanadu_gilt", (2.66, 0.08, 0.82), (0.0, 1.88, -0.06))
    for wx_c in (-0.75, 0.0, 0.75):
        st.add_cylinder("brass_glazier", 0.062, 0.062, 0.06, n_seg=12, center=(wx_c, 0.76, -0.06))
        st.add_cylinder("brass_glazier", 0.062, 0.062, 0.06, n_seg=12, center=(wx_c, 1.62, -0.06))
    # Twin eaves moonglass lanterns hung on connected gilt outrigger brackets
    for sx_l in (-1.22, 1.22):
        st.add_box("xanadu_gilt", (0.24, 0.06, 0.08), (sx_l, 1.74, 0.28))
        st.add_cylinder("moonglass_glow", 0.10, 0.08, 0.24, n_seg=8, center=(sx_l, 1.58, 0.32))
    st.add_quad_panel("plaque_glazier", 0.52, 0.38, (0.0, 0.45, 0.26))

    wheel_children = []
    for wi, wx_c in enumerate((-0.75, 0.0, 0.75)):
        pw = MultiMatMeshBuilder(f"Mesh_ClickWheel_{wi}", mats)
        pw.add_cylinder("brass_glazier", 0.032, 0.032, 0.88, n_seg=10, center=(0.0, 0.0, 0.0))
        pw.add_cylinder("xanadu_gilt", 0.22, 0.22, 0.54, n_seg=8, center=(0.0, 0.0, 0.0))
        pw.add_annulus("opal_fire", 0.215, 0.232, -0.08, 0.08, n_seg=8)
        for ci_s in range(6):
            a_s = ci_s * TAU / 6.0
            pw.add_cylinder("sinter_opaline", 0.010, 0.006, 0.14, n_seg=6, center=(math.cos(a_s) * 0.20, -0.32, math.sin(a_s) * 0.20))
        wheel_children.append(SceneNodeSpec(name=f"Pivot_WheelShaft_{wi}", translation=(wx_c, 1.19, -0.06), visual=pw))

    out.append((sid, SceneNodeSpec(
        name=sid, visual=st, children=wheel_children + [
            SceneNodeSpec(name="Socket_LampGlow", translation=(0.0, 1.58, 0.32)),
        ] + _op_children(sid, (0.0, 0.0, 1.06), (2.80, 1.94, 1.40))
    )))

    return out


# ==============================================================================
# 5. NINE TRAILSIDE SETPIECES (`godot/data/props/world/giants_glaziers_trailside_kit.glb`)
# ==============================================================================

def build_9_trailside_setpieces(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    roots: List[SceneNodeSpec] = []

    def _pack(nm: str, mb: MultiMatMeshBuilder, col_sz: Tuple[float, float, float]) -> None:
        roots.append(SceneNodeSpec(
            name=nm, visual=mb,
            children=[SceneNodeSpec(name=f"{nm}-convcolonly", collider=build_convex_box_collider(col_sz, 0.0))],
        ))

    # 1. Talovolci_OghamSpiralStandingStone
    nm = "Talovolci_OghamSpiralStandingStone"
    m = MultiMatMeshBuilder(nm, mats)
    m.add_cylinder("basalt_block", 1.35, 1.18, 0.28, n_seg=16, center=(0.0, 0.14, 0.0))
    m.add_box("granite_menhir", (0.74, 3.40, 0.56), (0.0, 1.98, 0.0))
    # Ogham 1-5 stroke arris notches along front corners + sunwise (+1) bronze spirals & Gaulish tartan sash
    for gi in range(8):
        yg = 0.68 + gi * 0.34
        for k in range((gi % 5) + 1):
            m.add_box("bronze_torc", (0.14, 0.022, 0.10), (0.37, yg + k * 0.042, 0.28))
            m.add_box("bronze_torc", (0.14, 0.022, 0.10), (-0.37, yg + k * 0.042, 0.28))
    _add_sunwise_spiral_tube(m, "bronze_torc", 0.0, 3.12, 0.29, 0.24, 2.0, 0.018, "xy")
    _add_sunwise_spiral_tube(m, "xanadu_gilt", 0.0, 0.62, 0.29, 0.18, 1.8, 0.014, "xy")
    m.add_box("gaulish_tartan", (0.82, 0.26, 0.62), (0.0, 1.46, 0.0))
    m.add_torus("bronze_torc", 0.22, 0.032, n_maj=16, n_min=8, arc0=0.3, arc1=TAU - 0.3, offset=(0.0, 0.305, 0.62))
    m.add_quad_panel("plaque_talovolci", 0.56, 0.56, (0.0, 2.22, 0.29))
    _pack(nm, m, (2.70, 3.70, 2.70))

    # 2. Talovolci_ClivobredosCisternAndTollStair
    nm = "Talovolci_ClivobredosCisternAndTollStair"
    m = MultiMatMeshBuilder(nm, mats)
    m.add_box("basalt_block", (3.20, 0.18, 2.40), (0.0, 0.09, 0.0))
    # Corbelled basalt rainwater cistern on left + bronze boar spout + Giant-riser (0.32 m) toll steps on right
    m.add_cylinder("basalt_block", 0.82, 0.74, 1.32, n_seg=16, center=(-0.68, 0.84, -0.10))
    m.add_cylinder("sinter_opaline", 0.66, 0.66, 0.06, n_seg=16, center=(-0.68, 1.48, -0.10))
    m.add_box("bronze_torc", (0.16, 0.16, 0.28), (-0.68, 0.94, 0.72))
    for si in range(4):
        m.add_box("granite_menhir", (1.16, 0.32 * (si + 1), 0.48), (0.76, 0.18 + 0.16 * (si + 1), 0.72 - si * 0.46))
    # Scinropos lung-skin rope balustrade & Ogham toll-tally post
    for pz, py in ((0.88, 0.96), (-0.68, 1.98)):
        m.add_box("cloud_oak", (0.16, 1.24, 0.16), (1.38, py, pz))
    m.add_tube_between("lungskin_rope", (1.38, 1.48, 0.88), (1.38, 2.48, -0.68), 0.032, 0.032, n_seg=8)
    m.add_quad_panel("plaque_talovolci", 0.54, 0.54, (-0.68, 0.84, -0.90), rot=rot_y(math.pi))
    _pack(nm, m, (3.20, 2.65, 2.40))

    # 3. Talovolci_GodthroneSacredBoundaryCairn
    nm = "Talovolci_GodthroneSacredBoundaryCairn"
    m = MultiMatMeshBuilder(nm, mats)
    m.add_cylinder("basalt_block", 1.45, 1.25, 0.24, n_seg=16, center=(0.0, 0.12, 0.0))
    for tier_i, (rt, ht, yt) in enumerate(((1.05, 0.48, 0.48), (0.78, 0.46, 0.95), (0.52, 0.44, 1.40))):
        m.add_cylinder("basalt_block", rt, rt * 0.86, ht, n_seg=14, center=(0.0, yt, 0.0))
    # Crowned w/ iridescent aura-quartz spires + pilgrim Pele's amber offering bowl + sunwise taboo stele
    for ang_q, rq, lq in ((0.0, 0.12, 0.68), (1.9, 0.08, 0.46), (4.1, 0.09, 0.50)):
        m.add_crystal_prism("aura_quartz", (math.cos(ang_q) * 0.16, 1.60, math.sin(ang_q) * 0.16), (math.cos(ang_q) * 0.18, 1.0, math.sin(ang_q) * 0.18), rq, lq, n_sides=6)
    m.add_cylinder("bronze_torc", 0.28, 0.20, 0.16, n_seg=14, center=(0.0, 0.32, 1.06))
    for ax_a in (-0.08, 0.0, 0.08):
        m.add_sphere("peles_amber", 0.065, center=(ax_a, 0.43, 1.06))
    m.add_quad_panel("plaque_talovolci", 0.52, 0.52, (0.0, 0.96, 0.78))
    _pack(nm, m, (2.90, 2.35, 2.90))

    # 4. Vrivolci_FirstRiserBrokenFetterPillar (ZERO Dalab Solar-Eye, 0% English!)
    nm = "Vrivolci_FirstRiserBrokenFetterPillar"
    m = MultiMatMeshBuilder(nm, mats)
    m.add_cylinder("basalt_block", 1.48, 1.32, 0.30, n_seg=8, center=(0.0, 0.15, 0.0))
    # Cluster of hexagonal basalt columns bound in sundered Dalabite slave-chains struck open
    for cx_p, cz_p, hp in ((0.0, 0.0, 3.60), (-0.42, 0.24, 2.45), (0.42, 0.24, 2.60), (0.0, -0.44, 2.80)):
        m.add_cylinder("basalt_block", 0.36, 0.33, hp, n_seg=6, smooth=False, center=(cx_p, 0.30 + hp * 0.5, cz_p))
    # Massive parted iron manacle halves rising out of the summit (inner ends embedded in the tallest column)
    m.add_torus("iron_forged", 0.36, 0.058, n_maj=16, n_min=8, axis="z", arc0=0.45, arc1=math.pi + 0.35, offset=(-0.22, 3.62, 0.0))
    m.add_torus("iron_forged", 0.36, 0.058, n_maj=16, n_min=8, axis="z", arc0=-math.pi - 0.35, arc1=-0.45, offset=(0.22, 3.62, 0.0))
    _add_sunwise_spiral_tube(m, "bronze_torc", 0.0, 2.95, 0.36, 0.22, 1.8, 0.016, "xy")
    m.add_quad_panel("plaque_vrivolci", 0.62, 0.62, (0.0, 1.68, 0.38))
    _pack(nm, m, (2.96, 4.10, 2.96))

    # 5. Vrivolci_HollowWayRilleRefugeShelter (Dual-scale 2.0x Giant + 1.0x Freedman equal-eye refuge!)
    nm = "Vrivolci_HollowWayRilleRefugeShelter"
    m = MultiMatMeshBuilder(nm, mats)
    m.add_box("basalt_block", (3.80, 0.16, 2.60), (0.0, 0.08, 0.0))
    # Lava-tube basalt walls & pitched heavy slab roof high enough for 3.6 m Giants
    for sx_w in (-1.68, 1.68):
        m.add_box("basalt_block", (0.34, 2.74, 2.24), (sx_w, 1.53, 0.0))
    m.add_box("basalt_block", (3.70, 2.74, 0.32), (0.0, 1.53, -0.96))
    m.add_box("basalt_block", (4.00, 0.24, 2.56), (0.0, 3.00, 0.0))
    # Dual-scale Equal-Voice Bench inside: Giant low basalt seat (h=0.78) + stepped human bench (seat at h=1.28 -> equal eye-height!)
    m.add_box("cork_oak", (1.36, 0.14, 0.68), (-0.72, 0.78, -0.36))
    for sx_l in (-1.24, -0.20):
        m.add_box("basalt_block", (0.20, 0.56, 0.60), (sx_l, 0.44, -0.36))
    m.add_box("basalt_block", (1.26, 0.44, 0.88), (0.78, 0.38, -0.28))
    m.add_box("cork_oak", (1.16, 0.12, 0.54), (0.78, 1.24, -0.44))
    for sx_hl in (0.32, 1.24):
        m.add_box("cork_oak", (0.14, 0.58, 0.48), (sx_hl, 0.89, -0.44))
    # Bioluminescent Clodosriba cave-mushroom cluster & water cask
    for mx_c, mz_c, rc in ((-1.26, 0.58, 0.16), (-1.10, 0.68, 0.11)):
        m.add_cylinder("cork_oak", 0.04, 0.03, 0.28, n_seg=8, center=(mx_c, 0.30, mz_c))
        m.add_sphere("clodosriba_glow", rc, center=(mx_c, 0.46, mz_c), scale_xyz=(1.2, 0.55, 1.2))
    m.add_quad_panel("plaque_vrivolci", 0.64, 0.64, (0.0, 2.02, -0.78))
    _pack(nm, m, (4.00, 3.14, 2.60))

    # 6. Vrivolci_ShumarBorderSaltpeterCache
    nm = "Vrivolci_ShumarBorderSaltpeterCache"
    m = MultiMatMeshBuilder(nm, mats)
    m.add_box("basalt_block", (3.00, 0.18, 2.20), (0.0, 0.09, 0.0))
    m.add_box("tarred_timber", (2.56, 0.14, 1.76), (0.0, 0.25, 0.0))
    # 4 tin-hooped cork-oak West-Crater saltpeter casks + nitre crystal spill + anti-walker iron grapnel rack
    for cx_k in (-0.64, 0.0, 0.64):
        m.add_cylinder("cork_oak", 0.26, 0.26, 0.68, n_seg=16, center=(cx_k, 0.66, -0.18))
        for yh in (0.44, 0.88):
            m.add_annulus("tin_hoop", 0.255, 0.275, yh - 0.025, yh + 0.025, n_seg=16, offset=(cx_k, 0.0, -0.18))
    m.add_cylinder("cork_oak", 0.25, 0.25, 0.66, n_seg=16, axis="x", center=(-0.32, 1.24, -0.18))
    m.add_sphere("nitre_crystal", 0.24, center=(0.56, 0.42, 0.48), scale_xyz=(1.2, 0.55, 1.0))
    # Slanted tarred-timber weather canopy on 4 posts
    for sx_p in (-1.18, 1.18):
        m.add_box("cork_oak", (0.14, 1.76, 0.14), (sx_p, 1.06, -0.74))
        m.add_box("cork_oak", (0.14, 1.48, 0.14), (sx_p, 0.92, 0.74))
        m.add_tube_between("cork_oak", (sx_p, 1.92, -0.82), (sx_p, 1.62, 0.82), 0.075, 0.075, n_seg=8)
    m.add_box("tarred_timber", (2.74, 0.08, 1.82), (0.0, 1.82, 0.0), rot=rot_x(0.18))
    m.add_quad_panel("plaque_vrivolci", 0.48, 0.48, (0.0, 0.68, 0.10))
    _pack(nm, m, (3.00, 2.05, 2.20))

    # 7. Laitwal_StairFootFifthTreatyStele
    nm = "Laitwal_StairFootFifthTreatyStele"
    m = MultiMatMeshBuilder(nm, mats)
    m.add_box("precast_ring", (2.40, 0.18, 1.60), (0.0, 0.09, 0.0))
    m.add_box("cholet_white", (1.68, 0.36, 1.06), (0.0, 0.36, 0.0))
    # Salvaged precast tunnel-ring arch framing the battered cholet & gilt treaty stele
    m.add_torus("precast_ring", 0.96, 0.14, n_maj=18, n_min=8, axis="z", arc0=0.0, arc1=math.pi, offset=(0.0, 1.44, -0.08))
    for sx_a in (-0.96, 0.96):
        m.add_box("precast_ring", (0.28, 1.28, 0.28), (sx_a, 0.82, -0.08))
    m.add_box("cholet_front", (1.06, 1.86, 0.34), (0.0, 1.46, -0.06))
    m.add_box("xanadu_gilt", (1.22, 0.14, 0.44), (0.0, 2.44, -0.06))
    m.add_cylinder("moonglass_glow", 0.14, 0.10, 0.28, n_seg=8, center=(0.0, 2.64, -0.06))
    m.add_quad_panel("plaque_glazier", 0.76, 1.06, (0.0, 1.50, 0.12))
    _pack(nm, m, (2.40, 2.80, 1.60))

    # 8. Laitwal_NeverComingTrainTimetableShrine
    nm = "Laitwal_NeverComingTrainTimetableShrine"
    m = MultiMatMeshBuilder(nm, mats)
    m.add_box("precast_ring", (2.90, 0.16, 1.70), (0.0, 0.08, 0.0))
    # Battered Potala-style whitewashed cholet altar wall w/ gilt cornice, Timetable plaque, 3 moonglass lamp-code roundels & wax offerings
    m.add_box("cholet_white", (2.46, 2.16, 0.48), (0.0, 1.24, -0.18))
    m.add_box("cholet_front", (2.62, 0.24, 0.62), (0.0, 2.42, -0.18))
    m.add_box("xanadu_gilt", (2.74, 0.10, 0.72), (0.0, 2.58, -0.18))
    m.add_quad_panel("plaque_glazier", 1.38, 0.98, (0.0, 1.46, 0.08))
    # 3 archaic Tungang 8-spoke lamp-code moonglass signal roundels above timetable
    for lx_s in (-0.64, 0.0, 0.64):
        m.add_annulus("xanadu_gilt", 0.13, 0.17, 0.06, 0.12, n_seg=16, axis="z", offset=(lx_s, 2.12, 0.0))
        m.add_cylinder("moonglass_glow", 0.13, 0.13, 0.06, n_seg=16, axis="z", center=(lx_s, 2.12, 0.08))
    # Front offering ledge w/ celadon bowls & flanking devotional click-wheels
    m.add_box("cholet_white", (2.10, 0.56, 0.48), (0.0, 0.44, 0.28))
    for cx_b in (-0.36, 0.0, 0.36):
        m.add_cylinder("celadon_glaze", 0.11, 0.08, 0.10, n_seg=14, center=(cx_b, 0.77, 0.30))
    for sx_w in (-0.92, 0.92):
        m.add_cylinder("xanadu_gilt", 0.14, 0.14, 0.38, n_seg=8, center=(sx_w, 1.28, 0.15))
    _pack(nm, m, (2.90, 2.66, 1.70))

    # 9. OpalValley_SinterTarnMusselAndLotusPier
    nm = "OpalValley_SinterTarnMusselAndLotusPier"
    m = MultiMatMeshBuilder(nm, mats)
    # Terraced opaline silica-sinter shore apron (`min_y = 0.0`) + birch pile pier + mussel baskets + opal water-lotus + moonglass post
    m.add_box("sinter_opaline", (3.20, 0.16, 2.80), (0.0, 0.08, 0.0))
    for sx_p in (-0.82, 0.82):
        for sz_p in (-0.96, 0.0, 0.96):
            m.add_cylinder("tarred_timber", 0.09, 0.08, 0.64, n_seg=10, center=(sx_p, 0.48, sz_p))
    m.add_box("birch_pale", (1.92, 0.12, 2.36), (0.0, 0.82, 0.0))
    # Woven opal-mussel creel baskets & blooming opal water-lotus sinter bowls + moonglass beacon post
    for bx_m, bz_m in ((-0.54, 0.52), (-0.42, 0.08)):
        m.add_cylinder("wicker_basket", 0.20, 0.24, 0.34, n_seg=14, center=(bx_m, 1.05, bz_m))
        m.add_sphere("opal_fire", 0.16, center=(bx_m, 1.20, bz_m), scale_xyz=(1.0, 0.45, 1.0))
    for lx_p, lz_p in ((1.18, -0.58), (1.14, 0.44), (-1.18, -0.44)):
        m.add_cylinder("sinter_opaline", 0.28, 0.24, 0.12, n_seg=14, center=(lx_p, 0.22, lz_p))
        m.add_sphere("lotus_petal", 0.16, center=(lx_p, 0.32, lz_p), scale_xyz=(1.2, 0.65, 1.2))
    m.add_box("birch_pale", (0.12, 1.36, 0.12), (0.76, 1.54, 0.96))
    m.add_cylinder("moonglass_glow", 0.12, 0.10, 0.26, n_seg=8, center=(0.76, 2.32, 0.96))
    _pack(nm, m, (3.20, 2.46, 2.80))

    return roots


# ==============================================================================
# 6. THREE MODULAR TRADE CARGO GLBS (`godot/data/props/trade/*.glb`)
# ==============================================================================

def _cargo_sockets(
    front: Tuple[float, float, float],
    top: Tuple[float, float, float],
    tie: Tuple[float, float, float],
) -> List[SceneNodeSpec]:
    return [
        SceneNodeSpec(name="Socket_Emblem_Front", translation=front),
        SceneNodeSpec(name="Socket_Emblem", translation=front),
        SceneNodeSpec(name="Socket_Seal_Top", translation=top),
        SceneNodeSpec(name="Socket_Seal", translation=top),
        SceneNodeSpec(name="Socket_Flourish_Tie", translation=tie),
        SceneNodeSpec(name="Socket_Flourish", translation=tie),
    ]


def build_3_trade_cargo_glbs(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, Path, SceneNodeSpec]]:
    out: List[Tuple[str, Path, SceneNodeSpec]] = []

    # 1. talovolci_scinropos_hawser_coil.glb (~0.52 x 0.48 x 0.34 m, min_y = 0.000)
    cid = "talovolci_scinropos_hawser_coil"
    m = MultiMatMeshBuilder(cid, mats)
    m.add_box("cloud_oak", (0.50, 0.044, 0.46), (0.0, 0.022, 0.0))
    for yh_c, r_maj in ((0.088, 0.175), (0.156, 0.172), (0.224, 0.165), (0.286, 0.152)):
        m.add_torus("lungskin_rope", r_maj, 0.038, n_maj=16, n_min=6, offset=(0.0, yh_c, 0.0))
    for ang_l in (0.0, math.pi * 0.5, math.pi, math.pi * 1.5):
        lx, lz = math.cos(ang_l) * 0.168, math.sin(ang_l) * 0.168
        m.add_box("lungrib_cord", (0.052, 0.255, 0.095), (lx, 0.172, lz), rot=rot_y(-ang_l))
    m.add_cylinder("bronze_torc", 0.056, 0.056, 0.018, n_seg=16, center=(0.0, 0.320, 0.145))
    out.append((cid, TRADE_OUT_DIR / f"{cid}.glb", SceneNodeSpec(
        name=cid, visual=m, children=_cargo_sockets((0.0, 0.17, 0.215), (0.0, 0.329, 0.145), (0.175, 0.26, 0.12))
    )))

    # 2. vrivolci_nitre_saltpeter_cask.glb (~0.44 x 0.44 x 0.48 m, min_y = 0.000)
    cid = "vrivolci_nitre_saltpeter_cask"
    m = MultiMatMeshBuilder(cid, mats)
    for sx_c in (-0.13, 0.13):
        m.add_box("cork_oak", (0.06, 0.04, 0.36), (sx_c, 0.02, 0.0))
    m.add_lathe(
        "cork_oak",
        [(0.0, 0.03), (0.175, 0.03), (0.208, 0.24), (0.175, 0.46), (0.0, 0.46)],
        n_seg=20, offset=(0.0, 0.0, 0.0),
    )
    for yh, rh in ((0.09, 0.188), (0.24, 0.210), (0.39, 0.188)):
        m.add_annulus("tin_hoop", rh - 0.012, rh + 0.008, yh - 0.018, yh + 0.018, n_seg=20)
    m.add_cylinder("nitre_crystal", 0.048, 0.038, 0.024, n_seg=14, center=(0.0, 0.468, 0.0))
    m.add_quad_panel("plaque_vrivolci", 0.13, 0.13, (0.0, 0.24, 0.212))
    out.append((cid, TRADE_OUT_DIR / f"{cid}.glb", SceneNodeSpec(
        name=cid, visual=m, children=_cargo_sockets((0.0, 0.24, 0.213), (0.0, 0.478, 0.0), (0.18, 0.39, 0.08))
    )))

    # 3. glazier_leaded_moonglass_crate.glb (~0.54 x 0.40 x 0.44 m, min_y = 0.000)
    cid = "glazier_leaded_moonglass_crate"
    m = MultiMatMeshBuilder(cid, mats)
    m.add_box("birch_pale", (0.54, 0.05, 0.40), (0.0, 0.025, 0.0))
    m.add_box("wicker_basket", (0.48, 0.06, 0.34), (0.0, 0.08, 0.0))
    # 4 leaded copper-came potch moonglass panes packed upright inside slatted birch & gilt A-frame crate
    for pz in (-0.105, -0.035, 0.035, 0.105):
        m.add_box("moonglass_glow", (0.42, 0.31, 0.022), (0.0, 0.255, pz))
        m.add_box("copper_godstep", (0.43, 0.018, 0.026), (0.0, 0.412, pz))
    for sx_f in (-0.25, 0.25):
        for sz_f in (-0.18, 0.18):
            m.add_box("birch_pale", (0.04, 0.39, 0.04), (sx_f, 0.245, sz_f))
    for sy_b in (0.14, 0.36):
        for sz_b in (-0.185, 0.185):
            m.add_box("birch_pale", (0.53, 0.045, 0.025), (0.0, sy_b, sz_b))
    m.add_box("birch_pale", (0.54, 0.032, 0.16), (0.0, 0.428, 0.0))
    m.add_quad_panel("plaque_glazier", 0.16, 0.12, (0.0, 0.25, 0.200))
    out.append((cid, TRADE_OUT_DIR / f"{cid}.glb", SceneNodeSpec(
        name=cid, visual=m, children=_cargo_sockets((0.0, 0.25, 0.201), (0.0, 0.443, 0.0), (0.25, 0.36, 0.185))
    )))

    return out


# ==============================================================================
# 7. MAIN ENTRYPOINT & AUTOMATED VERIFICATION GATES
# ==============================================================================

def main() -> None:
    print("=== Building Wave-3 Giant & Glazier Hero Stations (14) + Trailside Setpieces (9) + Trade Cargo (3) ===")
    GIANTS_STATION_DIR.mkdir(parents=True, exist_ok=True)
    GLAZIERS_STATION_DIR.mkdir(parents=True, exist_ok=True)
    SETPIECE_OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    TRADE_OUT_DIR.mkdir(parents=True, exist_ok=True)

    mats = build_materials()

    giant_stations = build_8_giant_stations(mats)
    assert len(giant_stations) == 8
    glazier_stations = build_6_glazier_stations(mats)
    assert len(glazier_stations) == 6

    all_stations = [(GIANTS_STATION_DIR, sid, sp) for sid, sp in giant_stations] + [
        (GLAZIERS_STATION_DIR, sid, sp) for sid, sp in glazier_stations
    ]
    for idx, (out_dir, sid, root_spec) in enumerate(all_stations, 1):
        joint_gap, min_clr = audit_station_16_phases_connected(sid, root_spec)
        out_p = out_dir / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, sid, [root_spec], mats, "build_talovolci_glaziers_stations_and_setpieces.py"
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

    setpieces = build_9_trailside_setpieces(mats)
    assert len(setpieces) == 9
    sp_tris, sp_bytes, sp_stats = export_pbr_setpieces_glb(
        SETPIECE_OUT_GLB, "GiantsGlaziersTrailsideKit", setpieces, mats, "build_talovolci_glaziers_stations_and_setpieces.py"
    )
    assert_glb_100pct_pbr(SETPIECE_OUT_GLB)
    for idx, (rname, rtris, bmin, bmax) in enumerate(sp_stats, 1):
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]} != 0"
        print(
            f"  [Setpiece {idx}/9]  {rname:<48} | {rtris:5d} tris | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.5f}"
        )
    print(f"  -> {SETPIECE_OUT_GLB} ({sp_tris} total tris, {sp_bytes / 1024.0:.1f} KB, 100% PBR OK)")

    cargos = build_3_trade_cargo_glbs(mats)
    assert len(cargos) == 3
    for idx, (cid, out_p, c_spec) in enumerate(cargos, 1):
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, cid, [c_spec], mats, "build_talovolci_glaziers_stations_and_setpieces.py"
        )
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{cid}: min_y={bmin[1]} != 0"
        assert 0.32 <= float(span[0]) <= 0.62 and 0.32 <= float(span[2]) <= 0.62 and 0.22 <= float(span[1]) <= 0.52, (
            f"{cid}: cart-bed envelope {span} out of bounds!"
        )
        gjson = assert_glb_100pct_pbr(out_p)
        node_names = {n.get("name", "") for n in gjson.get("nodes", [])}
        for req_sk in ("Socket_Emblem_Front", "Socket_Seal_Top", "Socket_Flourish_Tie"):
            assert req_sk in node_names, f"{cid}: missing {req_sk}"
        print(
            f"  [Cargo {idx}/3]    {cid + '.glb':<48} | {tris:5d} tris | "
            f"{span[0]:.3f}x{span[2]:.3f}x{span[1]:.3f} m | min_y={bmin[1]:+.5f} | {nbytes / 1024.0:6.1f} KB"
        )
    print("[OK] All 14 stations, 9 trailside setpieces, and 3 trade cargo GLBs verified 100% PBR & kinematically connected!")


if __name__ == "__main__":
    main()
()
