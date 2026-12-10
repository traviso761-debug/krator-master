#!/usr/bin/env python3
"""
godot/tools/build_hykkousoi_scyvoi_stations_and_setpieces.py
Deterministic 100%-1K-PBR Procedural Builder for Wave #4 (Hykkousoi & Scyvoi / Borunsa):

  A. 16 Multi-Node Animated Hero Stations (`godot/data/stations/hykkousoi_scyvoi/<sid>.glb`):
     - Hykkousoi (9 — ZERO electrical tech, grown nacre/shell, karst marble, olive-wood, bronze,
       Tethis salvaged arcology steel, Hykkousik Greek biological script `Σ Δ Ω ψ λ κ α`, 0% English):
       1. hyk_ys_pearl_nacre_grading_cradle_rig
       2. hyk_ys_gill_mist_aerator_bath_rig
       3. hyk_kallipolis_murex_aril_dyeworks_rig
       4. hyk_ys_amphitriton_kleroterion_allotment_rig
       5. hyk_ys_drowned_genelab_lens_reader_rig
       6. hyk_tethis_arcology_rib_shear_forge_rig
       7. hyk_trigon_karst_orchid_cliff_winch_rig
       8. hyk_pontus_fumarole_sulfur_condenser_rig
       9. hyk_nephtos_trireme_ram_slipway_capstan_rig
     - Scyvoi / Borunsa (7 — polygonal red granophyre, black goat-hair, appliqué tamga felt,
       Fort Ebon salvaged lamellar steel, Boruntun geometric *tamga* brands, 0% phonetic alphabet):
      10. scv_baelu_windtower_karez_cistern_rig
      11. scv_borunsa_salamander_breaking_post_rig
      12. scv_kuren_felt_fulling_yurt_press_rig
      13. scv_steppe_vertical_kilim_loom_rig
      14. scv_fort_ebon_scrap_bloomery_bellows_rig
      15. scv_chariot_wheel_steam_bending_jig_rig
      16. scv_kiln_fire_watch_horn_brazier_rig

  B. 7 Grounded Trailside Setpieces (`godot/data/props/world/hykkousoi_scyvoi_trailside_kit.glb`):
      1. Hykkousoi_RoadsideGillMistFountain
      2. Trigon_KarstPoljeBoundaryHerm
      3. Pontus_SulfurStraitPharosCairn
      4. Scyvoi_KopjeTamgaBoundaryBoulder
      5. Scyvoi_KilnFireBreakAndAshPost
      6. Scyvoi_FortEbonScrapTrophyCairn
      7. Scyvoi_KraalSalamanderTetherAndSaltLick

  C. 2 Grounded Socketed Trade Cargo GLBs (`godot/data/props/trade/`):
      1. hykkousoi_murex_nacre_amphora_crate.glb
      2. scyvoi_myrrh_and_felt_bale.glb

  D. 3 Rigged Scyvoi Fire Salamander Mounts (`godot/data/vehicles/scyvoi_salamander_fauna_rigged.glb`):
      1. scyvoi_fire_salamander_riding
      2. scyvoi_fire_salamander_war_barded
      3. scyvoi_fire_salamander_draught_yoke

Strict Isolation:
  - Writes ONLY the owned Wave #4 files above; touches ZERO shared registries.
  - Every station passes `audit_station_16_phases_connected(sid, root)` AND `assert_glb_100pct_pbr(glb)`.
  - Every setpiece, trade cargo GLB, and rigged fauna GLB passes `assert_glb_100pct_pbr(glb)`.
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

from _station_joint_audit import audit_station_16_phases_connected  # noqa: E402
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
import build_cluster3_beast_rider_mounts as BR  # noqa: E402

STATION_OUT_DIR = REPO_ROOT / "godot" / "data" / "stations" / "hykkousoi_scyvoi"
SETPIECE_OUT_GLB = REPO_ROOT / "godot" / "data" / "props" / "world" / "hykkousoi_scyvoi_trailside_kit.glb"
TRADE_OUT_DIR = REPO_ROOT / "godot" / "data" / "props" / "trade"
FAUNA_OUT_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "scyvoi_salamander_fauna_rigged.glb"


# ==============================================================================
# 1. CANONICAL 1K EMBOSSED EPIGRAPHIC PLAQUE PAINTERS (0% ENGLISH!)
# ==============================================================================

def _draw_hykkousik_char(
    dc: ImageDraw.ImageDraw, dh: ImageDraw.ImageDraw, idx: int, cx: float, cy: float, r: float, col: Tuple[int, int, int], lw: int
) -> None:
    """Ancient gene-lab Greek biological characters (`Σ, Δ, Ω, ψ, λ, κ, α` + wind-over-wave stop). 0% English!"""
    g = idx % 8
    if g == 0:  # Σ
        pts = [(cx + r * 0.7, cy - r * 0.8), (cx - r * 0.7, cy - r * 0.8), (cx + r * 0.1, cy), (cx - r * 0.7, cy + r * 0.8), (cx + r * 0.7, cy + r * 0.8)]
        dc.line(pts, fill=col, width=lw)
        dh.line(pts, fill=232, width=lw)
    elif g == 1:  # Δ
        pts = [(cx, cy - r * 0.82), (cx + r * 0.78, cy + r * 0.78), (cx - r * 0.78, cy + r * 0.78), (cx, cy - r * 0.82)]
        dc.line(pts, fill=col, width=lw)
        dh.line(pts, fill=232, width=lw)
    elif g == 2:  # Ω
        dc.arc([cx - r * 0.72, cy - r * 0.82, cx + r * 0.72, cy + r * 0.56], 150, 390, fill=col, width=lw)
        dh.arc([cx - r * 0.72, cy - r * 0.82, cx + r * 0.72, cy + r * 0.56], 150, 390, fill=232, width=lw)
        for s in (-1, 1):
            dc.line([(cx + s * r * 0.85, cy + r * 0.72), (cx + s * r * 0.34, cy + r * 0.72)], fill=col, width=lw)
            dh.line([(cx + s * r * 0.85, cy + r * 0.72), (cx + s * r * 0.34, cy + r * 0.72)], fill=232, width=lw)
    elif g == 3:  # ψ
        dc.line([(cx, cy - r * 0.85), (cx, cy + r * 0.85)], fill=col, width=lw)
        dh.line([(cx, cy - r * 0.85), (cx, cy + r * 0.85)], fill=232, width=lw)
        dc.arc([cx - r * 0.72, cy - r * 0.72, cx + r * 0.72, cy + r * 0.25], 0, 180, fill=col, width=lw)
        dh.arc([cx - r * 0.72, cy - r * 0.72, cx + r * 0.72, cy + r * 0.25], 0, 180, fill=232, width=lw)
    elif g == 4:  # λ
        dc.line([(cx - r * 0.55, cy - r * 0.82), (cx + r * 0.65, cy + r * 0.82)], fill=col, width=lw)
        dc.line([(cx + r * 0.05, cy), (cx - r * 0.65, cy + r * 0.82)], fill=col, width=lw)
        dh.line([(cx - r * 0.55, cy - r * 0.82), (cx + r * 0.65, cy + r * 0.82)], fill=232, width=lw)
        dh.line([(cx + r * 0.05, cy), (cx - r * 0.65, cy + r * 0.82)], fill=232, width=lw)
    elif g == 5:  # κ
        dc.line([(cx - r * 0.55, cy - r * 0.82), (cx - r * 0.55, cy + r * 0.82)], fill=col, width=lw)
        dc.line([(cx + r * 0.62, cy - r * 0.72), (cx - r * 0.45, cy + r * 0.05), (cx + r * 0.66, cy + r * 0.80)], fill=col, width=lw)
        dh.line([(cx - r * 0.55, cy - r * 0.82), (cx - r * 0.55, cy + r * 0.82)], fill=232, width=lw)
        dh.line([(cx + r * 0.62, cy - r * 0.72), (cx - r * 0.45, cy + r * 0.05), (cx + r * 0.66, cy + r * 0.80)], fill=232, width=lw)
    elif g == 6:  # α
        dc.ellipse([cx - r * 0.68, cy - r * 0.52, cx + r * 0.32, cy + r * 0.52], outline=col, width=lw)
        dc.line([(cx + r * 0.25, cy - r * 0.52), (cx + r * 0.72, cy + r * 0.56)], fill=col, width=lw)
        dh.ellipse([cx - r * 0.68, cy - r * 0.52, cx + r * 0.32, cy + r * 0.52], outline=232, width=lw)
    else:  # Wind-over-wave full stop
        pts_w = [(cx - r * 0.75 + k * r * 0.38, cy + (r * 0.25 if k % 2 else -r * 0.10)) for k in range(5)]
        dc.line(pts_w, fill=col, width=lw)
        dc.arc([cx - r * 0.45, cy - r * 0.75, cx + r * 0.45, cy - r * 0.15], 190, 350, fill=col, width=lw)
        dh.line(pts_w, fill=232, width=lw)


def _paint_hykkousik_marble_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Karst white-marble & nacre League of Amphitriton plaque with Hykkousik Greek biological characters (`Σ Δ Ω ψ λ κ α`)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    marble = (238, 234, 226)
    aril_blue = (36, 98, 152)
    bay_purple = (116, 38, 96)
    bronze = (182, 138, 66)

    dc.rectangle([18, 18, S - 18, S - 18], fill=marble, outline=bronze, width=22)
    dh.rectangle([18, 18, S - 18, S - 18], outline=232, width=22)
    dc.rectangle([48, 48, S - 48, S - 48], outline=aril_blue, width=10)
    dh.rectangle([48, 48, S - 48, S - 48], outline=216, width=10)

    # Central Amphitriton scallop-shell fan & two lines of Hykkousik Greek biological glyphs
    cx = S // 2
    for k in range(-4, 5):
        ang = -math.pi * 0.5 + k * 0.22
        dc.line([(cx, int(S * 0.34)), (cx + math.cos(ang) * 145, int(S * 0.34) + math.sin(ang) * 125)], fill=bronze, width=10)
        dh.line([(cx, int(S * 0.34)), (cx + math.cos(ang) * 145, int(S * 0.34) + math.sin(ang) * 125)], fill=230, width=10)
    dc.ellipse([cx - 32, int(S * 0.34) - 32, cx + 32, int(S * 0.34) + 32], fill=aril_blue, outline=bronze, width=6)

    for row_i, ry_f in enumerate((0.56, 0.78)):
        cy = S * ry_f
        for gi in range(6):
            gx = 128 + gi * ((S - 256) / 5.0)
            _draw_hykkousik_char(
                dc, dh, gi + row_i * 3, gx, cy, 38.0,
                bay_purple if (gi + row_i) % 2 == 0 else aril_blue, 10,
            )

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.86


def _paint_boruntun_tamga_plaque(
    alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray
) -> None:
    """Borunsa stamped geometric *tamga* brand relief (0% phonetic letters — pure livestock/salamander brands!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

    madder = (148, 38, 34)
    cream = (238, 228, 204)
    saffron = (228, 168, 42)
    indigo = (36, 48, 92)

    dc.rectangle([18, 18, S - 18, S - 18], fill=madder, outline=saffron, width=22)
    dh.rectangle([18, 18, S - 18, S - 18], outline=232, width=22)
    dc.rectangle([50, 50, S - 50, S - 50], outline=indigo, width=14)
    dh.rectangle([50, 50, S - 50, S - 50], outline=218, width=14)

    cx, cy = S // 2, S // 2
    # Grand central Borunsa horned fire-lozenge & 4 cardinal koshkar-muiz ram's-horn / salamander-fork tamga brands
    for r_d, col in ((220, saffron), (140, cream)):
        poly = [(cx, cy - r_d), (cx + r_d, cy), (cx, cy + r_d), (cx - r_d, cy), (cx, cy - r_d)]
        dc.line(poly, fill=col, width=18)
        dh.line(poly, fill=236, width=18)
    for k in range(4):
        a = k * (TAU / 4.0)
        bx, by = cx + math.cos(a) * 235, cy + math.sin(a) * 235
        for s in (-1, 1):
            pa = a + s * 0.65
            pts = [
                (cx + math.cos(a) * 140, cy + math.sin(a) * 140),
                (bx, by),
                (bx + math.cos(pa) * 78, by + math.sin(pa) * 78),
                (bx + math.cos(pa + s * 0.9) * 54, by + math.sin(pa + s * 0.9) * 54),
            ]
            dc.line(pts, fill=cream, width=16)
            dh.line(pts, fill=234, width=16)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88


# ==============================================================================
# 2. SHARED 1024x1024 (1K) PBR MATERIAL PALETTE (100% HYDRATED LIBRARY & PATTERNS)
# ==============================================================================

def build_materials() -> Dict[str, PBRMatSpec]:
    return {
        # Hykkousoi Materials
        "karst_marble": PBRMatSpec("karst_marble", "rock.marble.white", tint=(0.93, 0.91, 0.88), keep=0.52, rough_bias=-0.08, metallic=0.0, tile_m=0.85, out_res=1024),
        "karst_limestone": PBRMatSpec("karst_limestone", "rock.limestone.karst", tint=(0.84, 0.82, 0.78), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=1.10, out_res=1024),
        "shell_lime": PBRMatSpec("shell_lime", "shell.conch", tint=(0.94, 0.90, 0.84), keep=0.48, rough_bias=-0.04, metallic=0.08, tile_m=0.70, out_res=1024),
        "nacre_ys": PBRMatSpec("nacre_ys", "shell.nacre.ys", tint=(0.92, 0.90, 0.95), keep=0.62, rough_bias=-0.18, metallic=0.34, tile_m=0.55, out_res=1024),
        "abalone_irid": PBRMatSpec("abalone_irid", "shell.abalone", tint=(0.56, 0.84, 0.80), keep=0.68, rough_bias=-0.20, metallic=0.38, tile_m=0.45, out_res=1024),
        "barnacle_stone": PBRMatSpec("barnacle_stone", "organic.barnacle", tint=(0.76, 0.74, 0.70), keep=0.60, rough_bias=0.08, metallic=0.0, tile_m=0.65, out_res=1024),
        "olive_timber": PBRMatSpec("olive_timber", "wood.beam", tint=(0.60, 0.53, 0.34), keep=0.54, rough_bias=-0.04, metallic=0.0, tile_m=0.75, out_res=1024),
        "tarred_timber": PBRMatSpec("tarred_timber", "wood.tarred", tint=(0.24, 0.20, 0.17), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.85, out_res=1024),
        "bronze_cast": PBRMatSpec("bronze_cast", "metal.bronze.cast", tint=(0.74, 0.56, 0.28), keep=0.55, rough_bias=-0.06, metallic=0.90, tile_m=0.55, out_res=1024),
        "bronze_polished": PBRMatSpec("bronze_polished", "metal.bronze", tint=(0.88, 0.70, 0.38), keep=0.46, rough_bias=-0.20, metallic=0.94, tile_m=0.50, out_res=1024),
        "bronze_verdigris": PBRMatSpec("bronze_verdigris", "metal.bronze.verdigris", tint=(0.40, 0.64, 0.54), keep=0.60, rough_bias=0.04, metallic=0.74, tile_m=0.55, out_res=1024),
        "tethis_steel": PBRMatSpec("tethis_steel", "metal.ancient", tint=(0.48, 0.53, 0.58), keep=0.56, rough_bias=-0.04, metallic=0.90, tile_m=0.70, out_res=1024),
        "sea_lens_glass": PBRMatSpec("sea_lens_glass", "tile.bath.lens", tint=(0.56, 0.88, 0.84), keep=0.45, rough_bias=-0.24, metallic=0.12, tile_m=0.45, out_res=1024),
        "sea_sponge": PBRMatSpec("sea_sponge", "organic.sponge.shoal", tint=(0.80, 0.62, 0.34), keep=0.55, rough_bias=0.10, metallic=0.0, tile_m=0.40, out_res=1024),
        "murex_purple": PBRMatSpec("murex_purple", "cloth.felt.boiled", tint=(0.46, 0.12, 0.38), keep=0.35, rough_bias=-0.10, metallic=0.04, tile_m=0.50, out_res=1024),
        "aril_blue": PBRMatSpec("aril_blue", "cloth.felt.boiled", tint=(0.14, 0.38, 0.68), keep=0.35, rough_bias=-0.08, metallic=0.04, tile_m=0.50, out_res=1024),
        "stone_orchid": PBRMatSpec("stone_orchid", "organic.cap.violet", tint=(0.68, 0.32, 0.82), keep=0.50, rough_bias=-0.06, metallic=0.0, tile_m=0.35, out_res=1024),
        "pontus_sulfur": PBRMatSpec("pontus_sulfur", "wood.sulphur", tint=(0.92, 0.82, 0.18), keep=0.50, rough_bias=-0.04, metallic=0.02, tile_m=0.45, out_res=1024),
        "pumice_grey": PBRMatSpec("pumice_grey", "stone.pumice", tint=(0.58, 0.56, 0.53), keep=0.60, rough_bias=0.08, metallic=0.0, tile_m=0.80, out_res=1024),
        "hyk_meander": PBRMatSpec("hyk_meander", "patterns/hykkousoi/nacre-meander-inlay", tint=(1.0, 1.0, 1.0), keep=0.85, rough_bias=-0.12, metallic=0.28, tile_m=0.50, out_res=1024),
        "pearl_biolume": PBRMatSpec("pearl_biolume", "shell.nacre", tint=(0.56, 0.96, 0.88), keep=0.35, rough_bias=-0.22, metallic=0.10, tile_m=0.35, emissive_factor=[0.48, 0.92, 0.84], out_res=1024),

        # Scyvoi / Borunsa Materials
        "kopje_granophyre": PBRMatSpec("kopje_granophyre", "rock.granite.tor", tint=(0.62, 0.34, 0.26), keep=0.56, rough_bias=0.04, metallic=0.0, tile_m=1.05, out_res=1024),
        "basalt_dark": PBRMatSpec("basalt_dark", "rock.basalt.polygonal", tint=(0.28, 0.27, 0.26), keep=0.60, rough_bias=0.04, metallic=0.0, tile_m=0.90, out_res=1024),
        "walnut_timber": PBRMatSpec("walnut_timber", "wood.timber", tint=(0.38, 0.24, 0.15), keep=0.56, rough_bias=-0.02, metallic=0.0, tile_m=0.75, out_res=1024),
        "poplar_light": PBRMatSpec("poplar_light", "wood.softwood", tint=(0.76, 0.65, 0.46), keep=0.54, rough_bias=0.0, metallic=0.0, tile_m=0.70, out_res=1024),
        "goat_black": PBRMatSpec("goat_black", "wool.fleece", tint=(0.15, 0.13, 0.12), keep=0.45, rough_bias=0.10, metallic=0.0, tile_m=0.55, out_res=1024),
        "felt_cream": PBRMatSpec("felt_cream", "cloth.felt.boiled", tint=(0.90, 0.86, 0.76), keep=0.48, rough_bias=0.08, metallic=0.0, tile_m=0.60, out_res=1024),
        "tamga_felt": PBRMatSpec("tamga_felt", "patterns/scyvoi/borunsa-tamga-felt", tint=(1.0, 1.0, 1.0), keep=0.88, rough_bias=0.04, metallic=0.0, tile_m=0.65, out_res=1024),
        "kilim_flame": PBRMatSpec("kilim_flame", "patterns/scyvoi/kilim-cold-flame", tint=(1.0, 1.0, 1.0), keep=0.88, rough_bias=0.04, metallic=0.0, tile_m=0.70, out_res=1024),
        "ebon_lamellar": PBRMatSpec("ebon_lamellar", "patterns/scyvoi/ebon-salvage-lamellar", tint=(0.82, 0.84, 0.88), keep=0.82, rough_bias=-0.08, metallic=0.86, tile_m=0.55, out_res=1024),
        "iron_forged": PBRMatSpec("iron_forged", "metal.iron.pitted", tint=(0.24, 0.24, 0.26), keep=0.58, rough_bias=0.04, metallic=0.88, tile_m=0.55, out_res=1024),
        "brass_steppe": PBRMatSpec("brass_steppe", "metal.brass.burnished", tint=(0.82, 0.62, 0.26), keep=0.52, rough_bias=-0.12, metallic=0.92, tile_m=0.48, out_res=1024),
        "copper_kettle": PBRMatSpec("copper_kettle", "metal.copper.mantra", tint=(0.76, 0.42, 0.24), keep=0.54, rough_bias=-0.08, metallic=0.90, tile_m=0.50, out_res=1024),
        "rawhide_tan": PBRMatSpec("rawhide_tan", "leather.cuir_bouilli", tint=(0.52, 0.34, 0.20), keep=0.55, rough_bias=0.02, metallic=0.0, tile_m=0.50, out_res=1024),
        "salamander_hide": PBRMatSpec("salamander_hide", "patterns/scyvoi/salamander-ember", tint=(0.95, 0.95, 0.95), keep=0.85, rough_bias=-0.06, metallic=0.0, tile_m=0.55, out_res=1024),
        "bison_horn": PBRMatSpec("bison_horn", "organic.bone", tint=(0.38, 0.30, 0.22), keep=0.50, rough_bias=-0.10, metallic=0.0, tile_m=0.45, out_res=1024),
        "reed_rope": PBRMatSpec("reed_rope", "straw.reed.plaited", tint=(0.72, 0.62, 0.42), keep=0.58, rough_bias=0.08, metallic=0.0, tile_m=0.40, out_res=1024),
        "myrrh_amber": PBRMatSpec("myrrh_amber", "rock.amber.blueearth", tint=(0.86, 0.54, 0.14), keep=0.48, rough_bias=-0.18, metallic=0.04, tile_m=0.35, out_res=1024),
        "halite_pink": PBRMatSpec("halite_pink", "rock.marble.white", tint=(0.92, 0.72, 0.68), keep=0.46, rough_bias=-0.08, metallic=0.0, tile_m=0.45, out_res=1024),
        "ember_glow": PBRMatSpec("ember_glow", "metal.scorched", tint=(0.96, 0.42, 0.12), keep=0.35, rough_bias=0.0, metallic=0.10, tile_m=0.45, emissive_factor=[0.96, 0.38, 0.10], out_res=1024),

        # Dedicated 1K Non-English Epigraphic Plaques
        "plaque_hykkousoi": PBRMatSpec("plaque_hykkousoi", "rock.marble.white", tint=(0.94, 0.92, 0.88), keep=0.25, rough_bias=-0.04, metallic=0.08, wrap_repeat=False, out_res=1024, painter=_paint_hykkousik_marble_plaque),
        "plaque_scyvoi": PBRMatSpec("plaque_scyvoi", "cloth.felt.boiled", tint=(0.60, 0.16, 0.15), keep=0.22, rough_bias=0.04, metallic=0.0, wrap_repeat=False, out_res=1024, painter=_paint_boruntun_tamga_plaque),
    }


def _spoked_wheel(
    mb: MultiMatMeshBuilder,
    rim_mat: str,
    spoke_mat: str,
    hub_mat: str,
    r_outer: float,
    rim_thick: float,
    axle_half_len: float,
    n_spokes: int = 6,
    axis: str = "x",
) -> None:
    """Complete load-path spoked wheel: axle journal + hub collar + radial spokes + outer rim annulus."""
    mb.add_cylinder(hub_mat, 0.030, 0.030, axle_half_len * 2.0, n_seg=12, axis=axis, center=(0.0, 0.0, 0.0))
    mb.add_cylinder(hub_mat, 0.072, 0.072, rim_thick * 1.4, n_seg=16, axis=axis, center=(0.0, 0.0, 0.0))
    mb.add_annulus(rim_mat, r_outer - rim_thick, r_outer, -0.5 * rim_thick, 0.5 * rim_thick, n_seg=24, axis=axis)
    for k in range(n_spokes):
        a = k * (TAU / n_spokes)
        c, s = math.cos(a) * (r_outer - 0.5 * rim_thick), math.sin(a) * (r_outer - 0.5 * rim_thick)
        if axis == "x":
            mb.add_tube_between(spoke_mat, (0.0, 0.0, 0.0), (0.0, c, s), 0.018, 0.015, n_seg=8)
        elif axis == "z":
            mb.add_tube_between(spoke_mat, (0.0, 0.0, 0.0), (c, s, 0.0), 0.018, 0.015, n_seg=8)
        else:
            mb.add_tube_between(spoke_mat, (0.0, 0.0, 0.0), (c, 0.0, s), 0.018, 0.015, n_seg=8)


def _op_children(sid: str, op_pos: Tuple[float, float, float], col_size: Tuple[float, float, float]) -> List[SceneNodeSpec]:
    return [
        SceneNodeSpec(name="Op_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Operator_0", translation=op_pos),
        SceneNodeSpec(name="Anchor_Player", translation=(op_pos[0], op_pos[1], op_pos[2] + 0.45)),
        SceneNodeSpec(name=f"{sid}-convcolonly", collider=build_convex_box_collider(col_size, y0=0.0)),
    ]


# ==============================================================================
# 3. 16 ANIMATED HERO STATIONS (`godot/data/stations/hykkousoi_scyvoi/<sid>.glb`)
# ==============================================================================

def build_all_16_stations(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, str, SceneNodeSpec]]:
    out: List[Tuple[str, str, SceneNodeSpec]] = []

    # 1. hyk_ys_pearl_nacre_grading_cradle_rig
    sid = "hyk_ys_pearl_nacre_grading_cradle_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("karst_marble", (2.80, 0.16, 1.70), (0.0, 0.08, 0.0))
    for sx in (-1.06, 1.06):
        for sz in (-0.56, 0.56):
            st.add_cylinder("shell_lime", 0.09, 0.075, 0.72, n_seg=14, center=(sx, 0.52, sz))
    st.add_box("olive_timber", (2.46, 0.10, 1.32), (0.0, 0.93, 0.0))
    st.add_quad_panel("plaque_hykkousoi", 0.62, 0.38, (0.0, 0.62, 0.58))
    # Fluted nacre pearl-grading bowls on right (+0.72) + central balance column (0.18) + trunnion cheeks on left (-0.64)
    for bz in (-0.28, 0.26):
        st.add_lathe("nacre_ys", [(0.0, 0.0), (0.18, 0.02), (0.22, 0.10), (0.19, 0.11), (0.0, 0.04)], n_seg=18, offset=(0.76, 0.98, bz))
        st.add_sphere("pearl_biolume", 0.045, center=(0.76, 1.05, bz))
    for sx in (-0.92, -0.36):
        st.add_box("bronze_cast", (0.06, 0.30, 0.10), (sx, 1.13, 0.0))
    # Balance post at (0.16, 0.98..1.62, -0.18) with Z-fulcrum fork at (0.16, 1.60, -0.26)
    st.add_cylinder("bronze_cast", 0.045, 0.038, 0.64, n_seg=14, center=(0.16, 1.30, -0.26))
    st.add_box("bronze_cast", (0.10, 0.12, 0.06), (0.16, 1.60, -0.26))

    pv_cradle = MultiMatMeshBuilder("Mesh_GradingCradle", mats)
    pv_cradle.add_cylinder("bronze_polished", 0.026, 0.026, 0.56, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    pv_cradle.add_box("olive_timber", (0.42, 0.06, 0.44), (0.0, 0.06, 0.0))
    pv_cradle.add_box("abalone_irid", (0.36, 0.02, 0.38), (0.0, 0.095, 0.0))

    pv_beam = MultiMatMeshBuilder("Mesh_PearlScaleBeam", mats)
    pv_beam.add_cylinder("bronze_polished", 0.024, 0.024, 0.22, n_seg=12, axis="z", center=(0.0, 0.0, -0.09))
    pv_beam.add_tube_between("bronze_polished", (-0.34, 0.0, 0.02), (0.34, 0.0, 0.02), 0.018, 0.018, n_seg=10)
    for sx in (-0.32, 0.32):
        pv_beam.add_tube_between("bronze_cast", (sx, 0.0, 0.02), (sx, -0.22, 0.02), 0.008, 0.008, n_seg=6)
        pv_beam.add_cylinder("nacre_ys", 0.075, 0.095, 0.03, n_seg=14, center=(sx, -0.23, 0.02))

    out.append(("hykkousoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_CradlePitch", translation=(-0.64, 1.24, 0.0), visual=pv_cradle),
            SceneNodeSpec("Pivot_BalanceBeam", translation=(0.16, 1.60, -0.16), visual=pv_beam),
        ] + _op_children(sid, (0.0, 0.0, 1.22), (2.80, 1.85, 1.70))
    )))

    # 2. hyk_ys_gill_mist_aerator_bath_rig
    sid = "hyk_ys_gill_mist_aerator_bath_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("karst_marble", 1.56, 1.46, 0.18, n_seg=16, center=(0.0, 0.09, 0.0))
    # Scalloped shell-lime misting basin + sea-water lens + gill-safe open-channel bench in front-left
    st.add_annulus("shell_lime", 0.72, 1.02, 0.18, 0.74, n_seg=24, axis="y", offset=(0.0, 0.0, -0.14))
    st.add_cylinder("sea_lens_glass", 0.73, 0.73, 0.06, n_seg=22, center=(0.0, 0.62, -0.14))
    for ang_s in (-0.9, 0.0, 0.9):
        st.add_sphere("sea_sponge", 0.11, center=(math.sin(ang_s) * 0.86, 0.78, -0.14 + math.cos(ang_s) * 0.86), scale_xyz=(1.1, 0.75, 1.0))
    st.add_quad_panel("plaque_hykkousoi", 0.56, 0.36, (0.0, 0.48, 0.89))
    # Bronze & marble paddle-wheel journal piers at x = +-0.26, z = -0.14
    for sx in (-0.26, 0.26):
        st.add_box("karst_marble", (0.10, 0.56, 0.18), (sx, 0.98, -0.14))
    # Right-side bronze misting bellows cylinder & X-trunnion clevis at (0.98, 0.18..0.98, 0.28)
    st.add_cylinder("bronze_verdigris", 0.20, 0.18, 0.62, n_seg=16, center=(0.98, 0.49, 0.28))
    st.add_tube_between("bronze_cast", (0.86, 0.66, 0.22), (0.62, 0.72, 0.05), 0.032, 0.026, n_seg=8)
    for sx in (0.82, 1.14):
        st.add_box("bronze_cast", (0.06, 0.32, 0.10), (sx, 0.94, 0.28))

    pv_aerator = MultiMatMeshBuilder("Mesh_MistAeratorWheel", mats)
    _spoked_wheel(pv_aerator, "bronze_polished", "bronze_cast", "nacre_ys", 0.32, 0.045, 0.26, n_spokes=6, axis="x")

    pv_pump = MultiMatMeshBuilder("Mesh_MistPumpLever", mats)
    pv_pump.add_cylinder("bronze_cast", 0.026, 0.026, 0.34, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_pump.add_tube_between("olive_timber", (0.0, 0.0, -0.06), (0.0, 0.14, 0.58), 0.026, 0.022, n_seg=10)
    pv_pump.add_sphere("nacre_ys", 0.038, center=(0.0, 0.14, 0.60))

    out.append(("hykkousoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_Flywheel", translation=(0.0, 1.18, -0.14), visual=pv_aerator),
            SceneNodeSpec("Pivot_BellowsLever", translation=(0.98, 1.06, 0.28), visual=pv_pump),
        ] + _op_children(sid, (0.42, 0.0, 1.48), (3.10, 1.65, 2.96))
    )))

    # 3. hyk_kallipolis_murex_aril_dyeworks_rig
    sid = "hyk_kallipolis_murex_aril_dyeworks_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("karst_limestone", (3.20, 0.18, 2.00), (0.0, 0.09, 0.0))
    # Left simmering bay-purple murex vat (-0.76) w/ glowing hearth & overhead stirrer bridge; right aril-blue screw wringer (+0.78)
    st.add_cylinder("karst_limestone", 0.66, 0.60, 0.72, n_seg=16, center=(-0.76, 0.54, 0.0))
    st.add_sphere("ember_glow", 0.18, center=(-0.76, 0.34, 0.56), scale_xyz=(1.1, 0.75, 0.5))
    st.add_lathe("bronze_cast", [(0.0, 0.0), (0.54, 0.04), (0.58, 0.34), (0.52, 0.36), (0.0, 0.08)], n_seg=20, offset=(-0.76, 0.88, 0.0))
    st.add_cylinder("murex_purple", 0.50, 0.50, 0.05, n_seg=18, center=(-0.76, 1.18, 0.0))
    for sx in (-1.36, -0.16):
        st.add_box("olive_timber", (0.12, 1.56, 0.14), (sx, 0.96, 0.0))
    st.add_box("olive_timber", (1.36, 0.12, 0.18), (-0.76, 1.72, 0.0))
    st.add_cylinder("bronze_cast", 0.075, 0.075, 0.16, n_seg=14, center=(-0.76, 1.72, 0.0))
    # Right aril-blue dye tub & screw-wringer frame (+0.78)
    st.add_cylinder("bronze_verdigris", 0.44, 0.38, 0.54, n_seg=16, center=(0.78, 0.45, 0.0))
    st.add_cylinder("aril_blue", 0.38, 0.38, 0.05, n_seg=16, center=(0.78, 0.70, 0.0))
    for sx in (0.30, 1.26):
        st.add_box("olive_timber", (0.12, 1.56, 0.14), (sx, 0.96, 0.0))
    st.add_box("olive_timber", (1.12, 0.14, 0.18), (0.78, 1.72, 0.0))
    st.add_quad_panel("plaque_hykkousoi", 0.58, 0.38, (0.04, 0.72, 0.42))

    pv_stir = MultiMatMeshBuilder("Mesh_MurexStirrer", mats)
    pv_stir.add_cylinder("bronze_polished", 0.030, 0.030, 0.44, n_seg=12, center=(0.0, 0.18, 0.0))
    _spoked_wheel(pv_stir, "bronze_cast", "olive_timber", "bronze_polished", 0.28, 0.04, 0.04, n_spokes=5, axis="y")
    pv_stir.add_cylinder("bronze_polished", 0.036, 0.036, 0.06, n_seg=12, center=(0.0, 0.36, 0.0))

    pv_wring = MultiMatMeshBuilder("Mesh_ArilScrewSpindle", mats)
    pv_wring.add_cylinder("bronze_cast", 0.032, 0.032, 0.62, n_seg=12, center=(0.0, 0.06, 0.0))
    pv_wring.add_tube_between("olive_timber", (-0.32, 0.34, 0.0), (0.32, 0.34, 0.0), 0.024, 0.024, n_seg=10)

    out.append(("hykkousoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_WheelShaft", translation=(-0.76, 1.80, 0.0), visual=pv_stir),
            SceneNodeSpec("Pivot_Spindle", translation=(0.78, 1.80, 0.0), visual=pv_wring),
        ] + _op_children(sid, (0.02, 0.0, 1.32), (3.20, 2.22, 2.00))
    )))

    # 4. hyk_ys_amphitriton_kleroterion_allotment_rig
    sid = "hyk_ys_amphitriton_kleroterion_allotment_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("karst_marble", (2.60, 0.22, 1.60), (0.0, 0.11, 0.0))
    st.add_box("hyk_meander", (2.24, 0.14, 1.26), (0.0, 0.29, 0.0))
    # Tall marble kleroterion allotment stele (-0.46) w/ bronze pinakia slot rows & Hykkousik plaque + bell arch (+0.66)
    st.add_box("karst_marble", (1.02, 2.10, 0.38), (-0.46, 1.41, -0.06))
    st.add_quad_panel("plaque_hykkousoi", 0.80, 0.88, (-0.46, 1.68, 0.14))
    for ry_s in (0.72, 0.88, 1.04):
        for cx_s in (-0.74, -0.46, -0.18):
            st.add_box("bronze_cast", (0.18, 0.035, 0.06), (cx_s, ry_s, 0.13))
    # Wide marble belfry arch on right (+0.66) giving > 14 cm lateral clearance around swinging bronze bell
    for sx in (0.30, 1.02):
        st.add_box("karst_marble", (0.14, 2.18, 0.24), (sx, 1.45, -0.06))
    st.add_box("karst_marble", (0.94, 0.18, 0.30), (0.66, 2.58, -0.06))
    st.add_box("bronze_cast", (0.10, 0.10, 0.10), (0.66, 2.46, -0.06))
    # Lower release-drum journal cheeks on front-left (-0.46, 0.55, 0.42)
    for sx in (-0.68, -0.24):
        st.add_box("bronze_cast", (0.08, 0.38, 0.14), (sx, 0.55, 0.42))

    pv_drum = MultiMatMeshBuilder("Mesh_KleroterionDrum", mats)
    pv_drum.add_cylinder("bronze_polished", 0.028, 0.028, 0.44, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    pv_drum.add_cylinder("bronze_cast", 0.15, 0.15, 0.22, n_seg=18, axis="x", center=(0.0, 0.0, 0.0))
    pv_drum.add_annulus("nacre_ys", 0.13, 0.165, -0.04, 0.04, n_seg=18, axis="x")

    pv_bell = MultiMatMeshBuilder("Mesh_AmphitritonBell", mats)
    pv_bell.add_box("bronze_cast", (0.18, 0.06, 0.08), (0.0, -0.02, 0.0))
    pv_bell.add_cylinder("bronze_cast", 0.016, 0.016, 0.16, n_seg=10, center=(0.0, -0.10, 0.0))
    pv_bell.add_lathe("bronze_polished", [(0.15, -0.46), (0.10, -0.28), (0.07, -0.18), (0.0, -0.18)], n_seg=18)
    pv_bell.add_sphere("nacre_ys", 0.034, center=(0.0, -0.47, 0.0))

    out.append(("hykkousoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_Drum", translation=(-0.46, 0.66, 0.42), visual=pv_drum),
            SceneNodeSpec("Pivot_BellYoke", translation=(0.66, 2.42, -0.06), visual=pv_bell),
        ] + _op_children(sid, (0.10, 0.0, 1.18), (2.60, 2.70, 1.60))
    )))

    # 5. hyk_ys_drowned_genelab_lens_reader_rig (ZERO ELECTRICITY!)
    sid = "hyk_ys_drowned_genelab_lens_reader_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("karst_marble", 1.26, 1.16, 0.18, n_seg=12, center=(0.0, 0.09, 0.0))
    st.add_lathe("shell_lime", [(0.62, 0.0), (0.34, 0.22), (0.28, 0.62), (0.52, 0.76), (0.0, 0.78)], n_seg=22, offset=(0.0, 0.18, 0.0))
    # Bioluminescent pearl condenser chalice at center + turret post (-0.34) + tilting specimen stage cheeks (+0.36)
    st.add_sphere("pearl_biolume", 0.11, center=(0.0, 1.08, -0.06))
    st.add_annulus("bronze_cast", 0.09, 0.14, -0.03, 0.03, n_seg=18, axis="y", offset=(0.0, 1.02, -0.06))
    st.add_cylinder("bronze_cast", 0.075, 0.065, 0.36, n_seg=16, center=(-0.34, 1.12, -0.06))
    for sx in (0.16, 0.56):
        st.add_box("bronze_cast", (0.06, 0.28, 0.10), (sx, 1.08, 0.08))
    st.add_quad_panel("plaque_hykkousoi", 0.48, 0.34, (0.0, 0.58, 0.48))

    pv_turret = MultiMatMeshBuilder("Mesh_SeaGlassLensTurret", mats)
    pv_turret.add_cylinder("bronze_polished", 0.028, 0.028, 0.26, n_seg=12, center=(0.0, 0.11, 0.0))
    for k in range(3):
        a = k * (TAU / 3.0)
        lx, lz = math.cos(a) * 0.20, math.sin(a) * 0.20
        pv_turret.add_tube_between("bronze_cast", (0.0, 0.20, 0.0), (lx, 0.20, lz), 0.018, 0.016, n_seg=8)
        pv_turret.add_annulus("bronze_polished", 0.055, 0.076, -0.018, 0.018, n_seg=16, axis="y", offset=(lx, 0.20, lz))
        pv_turret.add_cylinder("sea_lens_glass", 0.056, 0.056, 0.018, n_seg=16, center=(lx, 0.20, lz))

    pv_stage = MultiMatMeshBuilder("Mesh_VialSpecimenStage", mats)
    pv_stage.add_cylinder("bronze_polished", 0.024, 0.024, 0.40, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    pv_stage.add_box("nacre_ys", (0.28, 0.03, 0.24), (0.0, 0.05, 0.0))
    for vx in (-0.08, 0.0, 0.08):
        pv_stage.add_cylinder("sea_lens_glass", 0.022, 0.022, 0.11, n_seg=10, center=(vx, 0.12, 0.0))

    out.append(("hykkousoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_WheelShaft", translation=(-0.34, 1.30, -0.06), visual=pv_turret),
            SceneNodeSpec("Pivot_SpeculumMirror", translation=(0.36, 1.18, 0.08), visual=pv_stage),
        ] + _op_children(sid, (0.0, 0.0, 1.42), (2.52, 1.72, 2.40))
    )))

    # 6. hyk_tethis_arcology_rib_shear_forge_rig
    sid = "hyk_tethis_arcology_rib_shear_forge_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("basalt_dark", (3.10, 0.20, 2.00), (0.0, 0.10, 0.0))
    # Left coal hearth (-0.86) + salvaged curved Tethis Ancient arcology steel rib across center anvil bed + right shear frame
    st.add_cylinder("karst_limestone", 0.56, 0.50, 0.66, n_seg=14, center=(-0.88, 0.53, -0.18))
    st.add_sphere("ember_glow", 0.28, center=(-0.88, 0.88, -0.18), scale_xyz=(1.0, 0.45, 1.0))
    st.add_box("tethis_steel", (0.86, 0.56, 0.46), (0.36, 0.48, -0.08))
    st.add_polyline_taper("tethis_steel", [(-0.42, 0.84, -0.08), (0.28, 0.88, -0.08), (0.98, 1.06, -0.08)], 0.075, 0.055, n_seg=10)
    # Flywheel A-frame on rear-right (0.68, z=-0.56) + compound shear lever clevis on front-right (0.36, z=0.34)
    for sx in (0.44, 0.92):
        st.add_box("bronze_cast", (0.10, 0.98, 0.14), (sx, 0.69, -0.56))
    for sx in (0.18, 0.54):
        st.add_box("tethis_steel", (0.07, 0.42, 0.12), (sx, 0.96, 0.34))
    st.add_quad_panel("plaque_hykkousoi", 0.54, 0.36, (0.36, 0.48, 0.16))

    pv_fly = MultiMatMeshBuilder("Mesh_ShearFlywheel", mats)
    _spoked_wheel(pv_fly, "tethis_steel", "bronze_cast", "bronze_polished", 0.38, 0.055, 0.24, n_spokes=6, axis="x")

    pv_shear = MultiMatMeshBuilder("Mesh_RibShearLever", mats)
    pv_shear.add_cylinder("tethis_steel", 0.028, 0.028, 0.36, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    pv_shear.add_box("tethis_steel", (0.04, 0.18, 0.22), (0.0, -0.04, -0.16))
    pv_shear.add_tube_between("tethis_steel", (0.0, 0.02, 0.0), (0.0, 0.46, 0.72), 0.028, 0.022, n_seg=10)
    pv_shear.add_cylinder("bronze_polished", 0.032, 0.032, 0.14, n_seg=10, axis="x", center=(0.0, 0.46, 0.72))

    out.append(("hykkousoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_Flywheel", translation=(0.68, 1.12, -0.56), visual=pv_fly),
            SceneNodeSpec("Pivot_BellowsLever", translation=(0.36, 1.12, 0.34), visual=pv_shear),
        ] + _op_children(sid, (0.18, 0.0, 1.32), (3.10, 1.72, 2.00))
    )))

    # 7. hyk_trigon_karst_orchid_cliff_winch_rig
    sid = "hyk_trigon_karst_orchid_cliff_winch_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("karst_limestone", (2.60, 0.22, 2.20), (0.0, 0.11, 0.0))
    # Twin raked olive-timber derrick A-frames anchored by karst stone counterweights, projecting out to z = +0.68
    st.add_box("karst_marble", (1.40, 0.44, 0.56), (0.0, 0.44, -0.68))
    for sx in (-0.54, 0.54):
        st.add_box("olive_timber", (0.14, 1.24, 0.16), (sx, 0.84, -0.26))
        st.add_tube_between("olive_timber", (sx, 0.32, -0.72), (sx * 0.70, 2.48, 0.44), 0.075, 0.062, n_seg=10)
        st.add_tube_between("olive_timber", (sx, 1.36, -0.26), (sx * 0.70, 2.48, 0.44), 0.062, 0.055, n_seg=10)
        st.add_tube_between("bronze_cast", (sx * 0.66, 2.02, 0.20), (0.0, 2.02, 0.62), 0.022, 0.020, n_seg=8)
        st.add_box("bronze_cast", (0.08, 0.12, 0.44), (sx * 0.70, 2.48, 0.62))
    st.add_box("olive_timber", (1.22, 0.12, 0.14), (0.0, 1.42, -0.26))
    # Head-sheave Z-journal cheeks at (0.0, 2.48, 0.62 +- 0.18) + bronze hoist fairlead collar at (0.0, 2.02, 0.62)
    for sz_c in (0.44, 0.80):
        st.add_box("bronze_cast", (0.84, 0.14, 0.08), (0.0, 2.48, sz_c))
    st.add_annulus("bronze_cast", 0.026, 0.058, 1.99, 2.05, n_seg=14, axis="y", offset=(0.0, 0.0, 0.62))
    st.add_tube_between("reed_rope", (0.0, 1.42, -0.26), (0.0, 2.04, 0.62), 0.018, 0.018, n_seg=8)
    st.add_quad_panel("plaque_hykkousoi", 0.52, 0.34, (0.0, 0.48, -0.39))

    pv_winch = MultiMatMeshBuilder("Mesh_CliffWinchDrum", mats)
    pv_winch.add_cylinder("bronze_cast", 0.032, 0.032, 1.12, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    pv_winch.add_cylinder("olive_timber", 0.16, 0.16, 0.62, n_seg=18, axis="x", center=(0.0, 0.0, 0.0))
    pv_winch.add_cylinder("reed_rope", 0.175, 0.175, 0.42, n_seg=18, axis="x", center=(0.0, 0.0, 0.0))

    pv_sheave = MultiMatMeshBuilder("Mesh_CliffHeadSheave", mats)
    _spoked_wheel(pv_sheave, "bronze_cast", "bronze_polished", "bronze_cast", 0.22, 0.042, 0.18, n_spokes=6, axis="z")

    pv_creel = MultiMatMeshBuilder("Mesh_OrchidGatherCreel", mats)
    pv_creel.add_tube_between("reed_rope", (0.0, 0.16, 0.0), (0.0, 0.80, 0.0), 0.018, 0.018, n_seg=8)
    pv_creel.add_cylinder("reed_rope", 0.20, 0.24, 0.34, n_seg=16, center=(0.0, 0.0, 0.0))
    for k in range(4):
        a = k * (TAU / 4.0)
        pv_creel.add_sphere("stone_orchid", 0.075, center=(math.cos(a) * 0.11, 0.18, math.sin(a) * 0.11))

    out.append(("hykkousoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_Flywheel", translation=(0.0, 1.08, -0.26), visual=pv_winch),
            SceneNodeSpec("Pivot_SheavePulley", translation=(0.0, 2.48, 0.62), visual=pv_sheave),
            SceneNodeSpec("Pivot_BucketRope", translation=(0.0, 1.22, 0.62), visual=pv_creel),
        ] + _op_children(sid, (0.78, 0.0, 1.18), (2.60, 2.75, 2.20))
    )))

    # 8. hyk_pontus_fumarole_sulfur_condenser_rig
    sid = "hyk_pontus_fumarole_sulfur_condenser_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("pumice_grey", (3.00, 0.20, 1.90), (0.0, 0.10, 0.0))
    # Left volcanic fumarole dome (-0.76) crusted w/ Pontus yellow sulfur + verdigris sublimation arch -> right condenser (+0.72)
    st.add_lathe("pumice_grey", [(0.68, 0.0), (0.58, 0.56), (0.34, 1.06), (0.22, 1.28), (0.0, 1.30)], n_seg=18, offset=(-0.76, 0.20, -0.10))
    st.add_annulus("pontus_sulfur", 0.36, 0.66, 0.0, 0.12, n_seg=16, axis="y", offset=(-0.76, 0.20, -0.10))
    st.add_polyline_taper("bronze_verdigris", [(-0.76, 1.48, -0.10), (-0.18, 1.82, -0.10), (0.58, 1.38, -0.10)], 0.11, 0.075, n_seg=12)
    st.add_cylinder("shell_lime", 0.52, 0.46, 0.88, n_seg=18, center=(0.68, 0.64, -0.10))
    st.add_cylinder("pontus_sulfur", 0.42, 0.42, 0.06, n_seg=16, center=(0.68, 1.08, -0.10))
    # Z-axis valve boss on front of condenser (0.68, 0.76, 0.36) + X-trunnion scraper lever cheeks at (-0.10, 0.88, 0.38)
    st.add_cylinder("bronze_cast", 0.06, 0.06, 0.14, n_seg=12, axis="z", center=(0.68, 0.76, 0.40))
    for sx in (-0.26, 0.06):
        st.add_box("bronze_verdigris", (0.06, 0.72, 0.10), (sx, 0.56, 0.38))
    st.add_quad_panel("plaque_hykkousoi", 0.52, 0.34, (-0.10, 0.48, 0.44))

    pv_valve = MultiMatMeshBuilder("Mesh_SulfurDamperValve", mats)
    _spoked_wheel(pv_valve, "bronze_verdigris", "bronze_cast", "bronze_polished", 0.22, 0.036, 0.10, n_spokes=5, axis="z")

    pv_scraper = MultiMatMeshBuilder("Mesh_SulfurRakeLever", mats)
    pv_scraper.add_cylinder("bronze_cast", 0.026, 0.026, 0.34, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_scraper.add_tube_between("olive_timber", (0.0, 0.0, -0.10), (0.0, 0.26, 0.56), 0.024, 0.020, n_seg=10)
    pv_scraper.add_sphere("pontus_sulfur", 0.048, center=(0.0, 0.26, 0.58))

    out.append(("hykkousoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_LyneValve", translation=(0.68, 0.76, 0.52), visual=pv_valve),
            SceneNodeSpec("Pivot_BellowsLever", translation=(-0.10, 0.90, 0.38), visual=pv_scraper),
        ] + _op_children(sid, (0.20, 0.0, 1.28), (3.00, 1.95, 1.90))
    )))

    # 9. hyk_nephtos_trireme_ram_slipway_capstan_rig
    sid = "hyk_nephtos_trireme_ram_slipway_capstan_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("karst_limestone", (3.20, 0.20, 2.40), (0.0, 0.10, 0.0))
    # Rear slipway oak keel-blocks cradling a cast naval-bronze Nephtos three-fin trireme prow ram (-0.56, z=-0.62)
    for sx in (-0.92, -0.20):
        st.add_box("tarred_timber", (0.22, 0.24, 0.78), (sx, 0.32, -0.62))
    st.add_box("bronze_cast", (0.64, 0.38, 0.74), (-0.56, 0.62, -0.62))
    for fy in (0.48, 0.62, 0.76):
        st.add_box("bronze_polished", (0.72, 0.05, 0.24), (-0.56, fy, -0.22))
    st.add_quad_panel("plaque_hykkousoi", 0.54, 0.34, (-0.56, 0.64, -0.99), rot=rot_y(math.pi))
    # Front-right heavy slipway capstan plinth (+0.56, z=0.22), stationary bronze kingpost (y=0.60..1.24) & taut hawser
    st.add_cylinder("karst_marble", 0.54, 0.46, 0.26, n_seg=16, center=(0.56, 0.33, 0.22))
    st.add_cylinder("bronze_cast", 0.15, 0.14, 0.16, n_seg=16, center=(0.56, 0.54, 0.22))
    st.add_cylinder("bronze_cast", 0.045, 0.045, 0.64, n_seg=14, center=(0.56, 0.92, 0.22))
    st.add_tube_between("reed_rope", (-0.24, 0.54, -0.36), (0.42, 0.54, 0.14), 0.026, 0.026, n_seg=8)

    pv_barrel = MultiMatMeshBuilder("Mesh_SlipwayCapstanBarrel", mats)
    pv_barrel.add_cylinder("bronze_polished", 0.082, 0.082, 0.06, n_seg=14, center=(0.0, 0.03, 0.0))
    pv_barrel.add_lathe("olive_timber", [(0.06, 0.06), (0.21, 0.08), (0.16, 0.25), (0.20, 0.42), (0.06, 0.44)], n_seg=18)
    pv_barrel.add_annulus("reed_rope", 0.15, 0.20, 0.14, 0.34, n_seg=18, axis="y")

    pv_bar = MultiMatMeshBuilder("Mesh_CapstanSweepBar", mats)
    pv_bar.add_cylinder("bronze_cast", 0.11, 0.10, 0.10, n_seg=16, center=(0.0, 0.0, 0.0))
    pv_bar.add_tube_between("olive_timber", (0.0, 0.02, -0.18), (0.0, 0.02, 0.92), 0.032, 0.026, n_seg=10)
    pv_bar.add_sphere("bronze_polished", 0.042, center=(0.0, 0.02, 0.94))

    out.append(("hykkousoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_WheelShaft", translation=(0.56, 0.62, 0.22), visual=pv_barrel),
            SceneNodeSpec("Pivot_CapstanBar", translation=(0.56, 1.20, 0.22), visual=pv_bar),
        ] + _op_children(sid, (0.56, 0.0, 1.54), (3.20, 1.45, 2.40))
    )))

    # 10. scv_baelu_windtower_karez_cistern_rig (0% PHONETIC LETTERS — PURE BORUNTUN TAMGA!)
    sid = "scv_baelu_windtower_karez_cistern_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("kopje_granophyre", 1.58, 1.48, 0.22, n_seg=12, smooth=False, center=(0.0, 0.11, 0.0))
    # Fitted polygonal granophyre wellhead kerb (z=0.36, r_in=0.62) + rear karez windcatcher scoop tower (-0.78) + gallows (z=0.16)
    st.add_annulus("kopje_granophyre", 0.62, 0.86, 0.22, 0.72, n_seg=14, axis="y", smooth=False, offset=(0.0, 0.0, 0.36))
    st.add_box("kopje_granophyre", (1.16, 2.26, 0.68), (0.0, 1.35, -0.78))
    st.add_box("basalt_dark", (0.76, 0.64, 0.16), (0.0, 2.06, -0.42))
    st.add_quad_panel("plaque_scyvoi", 0.64, 0.44, (0.0, 1.24, -0.43))
    for sx in (-0.82, 0.82):
        st.add_box("walnut_timber", (0.16, 1.84, 0.18), (sx, 1.14, 0.16))
        st.add_box("iron_forged", (0.18, 0.16, 0.16), (sx * 0.88, 1.58, 0.16))
    st.add_box("walnut_timber", (1.88, 0.16, 0.22), (0.0, 2.12, 0.16))
    # Forward jib beam & iron hoist fairlead collar over well center (0.0, 1.66, 0.62)
    st.add_box("walnut_timber", (0.14, 0.14, 0.56), (0.0, 2.12, 0.42))
    st.add_cylinder("iron_forged", 0.032, 0.028, 0.44, n_seg=10, center=(0.0, 1.86, 0.62))

    pv_windlass = MultiMatMeshBuilder("Mesh_KarezWindlass", mats)
    pv_windlass.add_cylinder("iron_forged", 0.032, 0.032, 1.54, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    for sx_j in (-0.70, 0.70):
        pv_windlass.add_cylinder("iron_forged", 0.056, 0.056, 0.10, n_seg=12, axis="x", center=(sx_j, 0.0, 0.0))
    pv_windlass.add_cylinder("walnut_timber", 0.16, 0.16, 0.84, n_seg=16, axis="x", center=(0.0, 0.0, 0.0))
    _spoked_wheel(pv_windlass, "iron_forged", "walnut_timber", "brass_steppe", 0.30, 0.042, 0.06, n_spokes=6, axis="x")

    pv_skin = MultiMatMeshBuilder("Mesh_CisternWaterskinBucket", mats)
    pv_skin.add_tube_between("reed_rope", (0.0, 0.16, 0.0), (0.0, 0.70, 0.0), 0.018, 0.018, n_seg=8)
    pv_skin.add_lathe("goat_black", [(0.0, -0.20), (0.14, -0.14), (0.16, 0.02), (0.10, 0.16), (0.0, 0.18)], n_seg=16)
    pv_skin.add_torus("brass_steppe", 0.11, 0.015, n_maj=14, n_min=6, offset=(0.0, 0.14, 0.0))

    out.append(("scyvoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_Flywheel", translation=(0.0, 1.58, 0.16), visual=pv_windlass),
            SceneNodeSpec("Pivot_BucketRope", translation=(0.0, 0.96, 0.62), visual=pv_skin),
        ] + _op_children(sid, (0.62, 0.0, 1.48), (3.16, 2.52, 2.94))
    )))

    # 11. scv_borunsa_salamander_breaking_post_rig
    sid = "scv_borunsa_salamander_breaking_post_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("kopje_granophyre", 1.48, 1.38, 0.20, n_seg=12, smooth=False, center=(0.0, 0.10, 0.0))
    # Central iron-bound walnut breaking column wrapped in tamga felt + stationary forged-iron kingpost up to y=2.10
    st.add_cylinder("kopje_granophyre", 0.44, 0.36, 0.42, n_seg=10, smooth=False, center=(0.0, 0.41, 0.0))
    st.add_cylinder("walnut_timber", 0.18, 0.16, 0.86, n_seg=16, center=(0.0, 1.05, 0.0))
    st.add_annulus("tamga_felt", 0.165, 0.195, 0.72, 1.24, n_seg=18, axis="y")
    st.add_annulus("brass_steppe", 0.16, 0.195, 1.40, 1.48, n_seg=18, axis="y")
    st.add_cylinder("iron_forged", 0.055, 0.050, 0.66, n_seg=14, center=(0.0, 1.78, 0.0))
    st.add_quad_panel("plaque_scyvoi", 0.46, 0.34, (0.0, 0.44, 0.42))

    pv_ring = MultiMatMeshBuilder("Mesh_TetherSwivelCrown", mats)
    _spoked_wheel(pv_ring, "iron_forged", "brass_steppe", "iron_forged", 0.34, 0.045, 0.045, n_spokes=4, axis="y")

    pv_boom = MultiMatMeshBuilder("Mesh_BreakingGoadBoom", mats)
    pv_boom.add_cylinder("brass_steppe", 0.095, 0.088, 0.12, n_seg=16, center=(0.0, 0.0, 0.0))
    pv_boom.add_tube_between("walnut_timber", (-0.38, 0.04, 0.0), (1.02, 0.10, 0.0), 0.034, 0.026, n_seg=10)
    pv_boom.add_box("salamander_hide", (0.18, 0.24, 0.14), (0.98, -0.06, 0.0))
    pv_boom.add_sphere("kopje_granophyre", 0.11, center=(-0.40, 0.04, 0.0))

    out.append(("scyvoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_WheelShaft", translation=(0.0, 1.56, 0.0), visual=pv_ring),
            SceneNodeSpec("Pivot_Jib", translation=(0.0, 2.02, 0.0), visual=pv_boom),
        ] + _op_children(sid, (0.0, 0.0, 1.46), (2.96, 2.28, 2.96))
    )))

    # 12. scv_kuren_felt_fulling_yurt_press_rig (decoupled sibling Pivot_PlatenBlock + Pivot_PullBar + Pivot_Flywheel!)
    sid = "scv_kuren_felt_fulling_yurt_press_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("kopje_granophyre", (3.00, 0.18, 1.90), (0.0, 0.09, 0.0))
    # Left press frame (-0.42): bed at y=0.68, stacked felt layers to y=0.88, cheek uprights at -0.96 & +0.12, crossbeam at y=1.84
    st.add_box("walnut_timber", (1.24, 0.50, 0.92), (-0.42, 0.43, -0.08))
    st.add_box("felt_cream", (0.78, 0.08, 0.64), (-0.42, 0.72, -0.08))
    st.add_box("tamga_felt", (0.76, 0.08, 0.62), (-0.42, 0.80, -0.08))
    for sx in (-0.98, 0.14):
        st.add_box("walnut_timber", (0.16, 1.78, 0.20), (sx, 1.07, -0.08))
    st.add_box("walnut_timber", (1.36, 0.18, 0.24), (-0.42, 1.88, -0.08))
    st.add_cylinder("iron_forged", 0.09, 0.08, 0.16, n_seg=14, center=(-0.42, 2.02, -0.08))
    # Right wool-rolling fulling drum stanchions (+0.88)
    for sx in (0.56, 1.20):
        st.add_box("walnut_timber", (0.12, 0.96, 0.16), (sx, 0.66, -0.08))
    st.add_quad_panel("plaque_scyvoi", 0.56, 0.36, (-0.42, 0.44, 0.39))

    pv_platen = MultiMatMeshBuilder("Mesh_FullingPlaten", mats)
    pv_platen.add_cylinder("iron_forged", 0.034, 0.034, 0.78, n_seg=12, center=(0.0, 0.42, 0.0))
    pv_platen.add_box("walnut_timber", (0.68, 0.10, 0.54), (0.0, 0.05, 0.0))

    pv_bar = MultiMatMeshBuilder("Mesh_FullingPullBar", mats)
    pv_bar.add_cylinder("iron_forged", 0.10, 0.09, 0.12, n_seg=14, center=(0.0, 0.0, 0.0))
    pv_bar.add_tube_between("walnut_timber", (0.0, 0.03, 0.0), (0.0, 0.03, 0.84), 0.030, 0.024, n_seg=10)
    pv_bar.add_sphere("brass_steppe", 0.038, center=(0.0, 0.03, 0.86))

    pv_roller = MultiMatMeshBuilder("Mesh_FeltFullingRoller", mats)
    pv_roller.add_cylinder("iron_forged", 0.028, 0.028, 0.64, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    pv_roller.add_cylinder("felt_cream", 0.20, 0.20, 0.42, n_seg=18, axis="x", center=(0.0, 0.0, 0.0))
    pv_roller.add_annulus("tamga_felt", 0.18, 0.215, -0.10, 0.10, n_seg=18, axis="x")

    out.append(("scyvoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_PlatenBlock", translation=(-0.42, 1.14, -0.08), visual=pv_platen),
            SceneNodeSpec("Pivot_PullBar", translation=(-0.42, 2.14, -0.08), visual=pv_bar),
            SceneNodeSpec("Pivot_Flywheel", translation=(0.88, 1.06, -0.08), visual=pv_roller),
        ] + _op_children(sid, (-0.12, 0.0, 1.28), (3.00, 2.30, 1.90))
    )))

    # 13. scv_steppe_vertical_kilim_loom_rig
    sid = "scv_steppe_vertical_kilim_loom_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("walnut_timber", (2.50, 0.14, 1.50), (0.0, 0.07, 0.0))
    for sx in (-0.88, 0.88):
        st.add_box("walnut_timber", (0.14, 0.16, 1.18), (sx, 0.22, 0.0))
        st.add_box("walnut_timber", (0.14, 2.24, 0.16), (sx, 1.34, -0.08))
        st.add_box("iron_forged", (0.12, 0.14, 0.14), (sx * 0.96, 2.16, -0.08))
    st.add_box("walnut_timber", (1.96, 0.14, 0.20), (0.0, 2.48, -0.08))
    st.add_cylinder("walnut_timber", 0.07, 0.07, 1.62, n_seg=14, axis="x", center=(0.0, 0.48, -0.08))
    # Half-woven cold-flame kilim tapestry & vertical warp threads cleanly below top warp-beam sweep
    st.add_box("kilim_flame", (1.38, 0.84, 0.035), (0.0, 0.92, -0.08))
    for wx in np.linspace(-0.62, 0.62, 11):
        st.add_tube_between("felt_cream", (float(wx), 1.34, -0.08), (float(wx), 1.90, -0.08), 0.006, 0.006, n_seg=6)
    # Forward heddle clevis brackets on uprights at y = 1.46, z = 0.06
    for sx in (-0.88, 0.88):
        st.add_box("brass_steppe", (0.08, 0.10, 0.24), (sx, 1.46, 0.06))
    st.add_quad_panel("plaque_scyvoi", 0.52, 0.32, (0.0, 2.48, 0.03))

    pv_beam_top = MultiMatMeshBuilder("Mesh_WarpRollerBeam", mats)
    pv_beam_top.add_cylinder("iron_forged", 0.028, 0.028, 1.76, n_seg=12, axis="x", center=(0.0, 0.0, 0.0))
    pv_beam_top.add_cylinder("poplar_light", 0.085, 0.085, 1.40, n_seg=16, axis="x", center=(0.0, 0.0, 0.0))
    _spoked_wheel(pv_beam_top, "brass_steppe", "walnut_timber", "iron_forged", 0.19, 0.03, 0.04, n_spokes=4, axis="x")

    pv_heddle = MultiMatMeshBuilder("Mesh_HeddleShedBar", mats)
    pv_heddle.add_cylinder("poplar_light", 0.024, 0.024, 1.76, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_heddle.add_tube_between("walnut_timber", (-0.58, 0.0, 0.20), (0.58, 0.0, 0.20), 0.022, 0.022, n_seg=10)
    for sx in (-0.54, 0.54):
        pv_heddle.add_tube_between("brass_steppe", (sx, 0.0, 0.0), (sx, 0.0, 0.20), 0.016, 0.016, n_seg=8)

    out.append(("scyvoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_Flywheel", translation=(0.0, 2.16, -0.08), visual=pv_beam_top),
            SceneNodeSpec("Pivot_BellowsLever", translation=(0.0, 1.46, 0.16), visual=pv_heddle),
        ] + _op_children(sid, (0.0, 0.0, 1.12), (2.50, 2.60, 1.50))
    )))

    # 14. scv_fort_ebon_scrap_bloomery_bellows_rig
    sid = "scv_fort_ebon_scrap_bloomery_bellows_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("kopje_granophyre", (3.10, 0.20, 2.10), (0.0, 0.10, 0.0))
    # Conical red-granophyre & fireclay bloomery shaft (-0.42, z=-0.24) + glowing tap arch + Fort Ebon lamellar scrap + anvil (+0.92)
    st.add_lathe("kopje_granophyre", [(0.62, 0.0), (0.54, 0.72), (0.38, 1.56), (0.30, 1.88), (0.0, 1.90)], n_seg=16, offset=(-0.38, 0.20, -0.24))
    st.add_sphere("ember_glow", 0.24, center=(-0.38, 0.46, 0.34), scale_xyz=(1.0, 0.85, 0.55))
    st.add_sphere("ember_glow", 0.22, center=(-0.38, 2.10, -0.24), scale_xyz=(1.0, 0.45, 1.0))
    st.add_cylinder("walnut_timber", 0.26, 0.22, 0.54, n_seg=12, center=(0.94, 0.47, 0.24))
    st.add_box("ebon_lamellar", (0.44, 0.20, 0.20), (0.94, 0.84, 0.24))
    # Twin salamander-hide bellows bags (-1.12, z=0.18) + rocker clevis + rear blower flywheel stanchions (+0.78, z=-0.46)
    st.add_cylinder("salamander_hide", 0.28, 0.24, 0.52, n_seg=14, center=(-1.08, 0.46, 0.18))
    st.add_tube_between("iron_forged", (-0.86, 0.42, 0.08), (-0.64, 0.42, -0.10), 0.036, 0.030, n_seg=8)
    for sx in (-1.26, -0.90):
        st.add_box("walnut_timber", (0.08, 0.78, 0.12), (sx, 0.59, 0.18))
    for sx in (0.54, 1.02):
        st.add_box("iron_forged", (0.08, 0.94, 0.12), (sx, 0.67, -0.46))
    st.add_quad_panel("plaque_scyvoi", 0.50, 0.34, (0.32, 0.52, -0.36))

    pv_rocker = MultiMatMeshBuilder("Mesh_EbonBellowsLever", mats)
    pv_rocker.add_cylinder("iron_forged", 0.026, 0.026, 0.38, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_rocker.add_tube_between("walnut_timber", (0.0, 0.0, -0.12), (0.0, 0.22, 0.68), 0.028, 0.022, n_seg=10)
    pv_rocker.add_sphere("brass_steppe", 0.038, center=(0.0, 0.22, 0.70))

    pv_fan = MultiMatMeshBuilder("Mesh_DraftBlowerWheel", mats)
    _spoked_wheel(pv_fan, "iron_forged", "ebon_lamellar", "brass_steppe", 0.34, 0.048, 0.24, n_spokes=6, axis="x")

    out.append(("scyvoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_BellowsLever", translation=(-1.08, 0.96, 0.18), visual=pv_rocker),
            SceneNodeSpec("Pivot_Flywheel", translation=(0.78, 1.08, -0.46), visual=pv_fan),
        ] + _op_children(sid, (-0.12, 0.0, 1.38), (3.10, 2.22, 2.10))
    )))

    # 15. scv_chariot_wheel_steam_bending_jig_rig
    sid = "scv_chariot_wheel_steam_bending_jig_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_box("kopje_granophyre", (3.00, 0.16, 2.00), (0.0, 0.08, 0.0))
    # Left copper steam-kettle & timber steam-box (-0.96) + central circular felloe bending table (0.22, z=0.18) + rear-right spoke wheel (0.98, z=-0.62)
    st.add_cylinder("kopje_granophyre", 0.36, 0.32, 0.44, n_seg=12, center=(-0.96, 0.38, -0.34))
    st.add_lathe("copper_kettle", [(0.0, 0.0), (0.30, 0.04), (0.32, 0.28), (0.14, 0.44), (0.0, 0.46)], n_seg=18, offset=(-0.96, 0.60, -0.34))
    st.add_box("poplar_light", (0.36, 0.26, 1.16), (-0.96, 0.72, 0.24))
    # Trestle under the steam box's free end (box underside y = 0.59, plinth top y = 0.16)
    for sz_t in (0.42, 0.74):
        for sx_t in (-1.10, -0.82):
            st.add_box("walnut_timber", (0.07, 0.45, 0.07), (sx_t, 0.375, sz_t))
        st.add_box("walnut_timber", (0.36, 0.06, 0.07), (-0.96, 0.30, sz_t))
    st.add_tube_between("copper_kettle", (-0.96, 1.02, -0.34), (-0.96, 0.85, -0.18), 0.035, 0.030, n_seg=8)
    # Circular bending table on 4 walnut legs + stationary central brass kingpost up to y=1.18
    for ang_l in (0.6, 2.2, 3.8, 5.4):
        st.add_cylinder("walnut_timber", 0.07, 0.06, 0.66, n_seg=10, center=(0.22 + math.cos(ang_l) * 0.48, 0.49, 0.18 + math.sin(ang_l) * 0.48))
    st.add_cylinder("walnut_timber", 0.64, 0.64, 0.10, n_seg=24, center=(0.22, 0.87, 0.18))
    st.add_lathe("poplar_light", [(0.42, 0.92), (0.50, 0.92), (0.50, 1.00), (0.42, 1.00), (0.42, 0.92)], n_seg=22, axis="y", theta0=0.0, theta1=math.pi * 1.45, offset=(0.22, 0.0, 0.18))
    st.add_cylinder("brass_steppe", 0.085, 0.080, 0.26, n_seg=16, center=(0.22, 1.05, 0.18))
    # Rear-right spoke-lathe wheel stanchions (0.98, z=-0.62) cleanly separated from bending table
    for sx in (0.76, 1.20):
        st.add_box("walnut_timber", (0.08, 0.96, 0.12), (sx, 0.64, -0.62))
    st.add_quad_panel("plaque_scyvoi", 0.48, 0.32, (0.22, 0.56, 0.68))

    pv_sweep = MultiMatMeshBuilder("Mesh_FelloeBendingSweep", mats)
    pv_sweep.add_cylinder("iron_forged", 0.10, 0.095, 0.10, n_seg=16, center=(0.0, 0.0, 0.0))
    pv_sweep.add_tube_between("walnut_timber", (0.0, 0.02, -0.14), (0.0, 0.02, 0.82), 0.028, 0.024, n_seg=10)
    pv_sweep.add_sphere("brass_steppe", 0.036, center=(0.0, 0.02, 0.84))

    pv_lathe = MultiMatMeshBuilder("Mesh_SpokeTenonWheel", mats)
    _spoked_wheel(pv_lathe, "walnut_timber", "poplar_light", "brass_steppe", 0.26, 0.038, 0.22, n_spokes=8, axis="x")

    out.append(("scyvoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_CapstanBar", translation=(0.22, 1.14, 0.18), visual=pv_sweep),
            SceneNodeSpec("Pivot_Flywheel", translation=(0.98, 1.06, -0.62), visual=pv_lathe),
        ] + _op_children(sid, (0.22, 0.0, 1.38), (3.00, 1.52, 2.00))
    )))

    # 16. scv_kiln_fire_watch_horn_brazier_rig
    sid = "scv_kiln_fire_watch_horn_brazier_rig"
    st = MultiMatMeshBuilder(f"{sid}_Base", mats)
    st.add_cylinder("kopje_granophyre", 1.56, 1.44, 0.22, n_seg=10, smooth=False, center=(0.0, 0.11, 0.0))
    # Left tripod forged-iron wildfire signal brazier (-0.68) w/ complete 3-leg load path + X-trunnion shutter cheeks
    for k in range(3):
        a = k * (TAU / 3.0) + 0.4
        st.add_tube_between("iron_forged", (-0.68 + math.cos(a) * 0.46, 0.22, math.sin(a) * 0.46), (-0.68 + math.cos(a) * 0.34, 0.92, math.sin(a) * 0.34), 0.032, 0.026, n_seg=8)
    st.add_lathe("iron_forged", [(0.0, 0.84), (0.42, 0.92), (0.48, 1.12), (0.42, 1.14), (0.0, 0.92)], n_seg=18, offset=(-0.68, 0.0, 0.0))
    st.add_sphere("ember_glow", 0.32, center=(-0.68, 1.14, 0.0), scale_xyz=(1.0, 0.45, 1.0))
    for sx in (-0.88, -0.48):
        st.add_box("iron_forged", (0.06, 0.26, 0.10), (sx, 1.24, 0.44))
    # Right wide walnut alarm-horn gallows (+0.58; posts at 0.04 & 1.12) w/ overhead lintel, clevis & lower tamga brace
    for sx in (0.04, 1.12):
        st.add_box("walnut_timber", (0.14, 2.24, 0.16), (sx, 1.34, -0.06))
    st.add_box("walnut_timber", (1.28, 0.16, 0.20), (0.58, 2.48, -0.06))
    st.add_box("walnut_timber", (1.08, 0.10, 0.12), (0.58, 0.54, -0.06))
    st.add_box("brass_steppe", (0.12, 0.10, 0.12), (0.58, 2.36, -0.06))
    st.add_quad_panel("plaque_scyvoi", 0.56, 0.38, (0.58, 0.54, 0.01))

    pv_damp = MultiMatMeshBuilder("Mesh_BrazierSignalHoodLever", mats)
    pv_damp.add_cylinder("iron_forged", 0.024, 0.024, 0.40, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_damp.add_tube_between("iron_forged", (0.0, 0.02, -0.10), (0.0, 0.18, 0.44), 0.022, 0.018, n_seg=8)
    pv_damp.add_sphere("brass_steppe", 0.035, center=(0.0, 0.18, 0.46))

    pv_horn = MultiMatMeshBuilder("Mesh_GreatWatchBisonHorn", mats)
    pv_horn.add_box("brass_steppe", (0.16, 0.06, 0.08), (0.0, -0.02, 0.0))
    for sx in (-0.08, 0.08):
        pv_horn.add_tube_between("iron_forged", (sx, -0.04, 0.0), (sx, -0.34, 0.0), 0.012, 0.012, n_seg=6)
    pv_horn.add_polyline_taper("bison_horn", [(-0.28, -0.32, -0.04), (-0.08, -0.40, 0.0), (0.16, -0.36, 0.03), (0.30, -0.24, 0.06)], 0.030, 0.115, n_seg=14)
    pv_horn.add_torus("brass_steppe", 0.115, 0.016, n_maj=16, n_min=6, axis="x", offset=(0.30, -0.24, 0.06))

    out.append(("scyvoi", sid, SceneNodeSpec(
        name=sid, visual=st, children=[
            SceneNodeSpec("Pivot_BellowsLever", translation=(-0.68, 1.34, 0.44), visual=pv_damp),
            SceneNodeSpec("Pivot_BellYoke", translation=(0.58, 2.34, -0.06), visual=pv_horn),
        ] + _op_children(sid, (0.0, 0.0, 1.44), (3.12, 2.60, 2.88))
    )))

    return out


# ==============================================================================
# 4. 7 TRAILSIDE SETPIECES (`godot/data/props/world/hykkousoi_scyvoi_trailside_kit.glb`)
# ==============================================================================

def _setpiece_node(name: str, mb: MultiMatMeshBuilder, col_size: Tuple[float, float, float]) -> SceneNodeSpec:
    return SceneNodeSpec(
        name=name,
        visual=mb,
        children=[SceneNodeSpec(f"{name}-convcolonly", collider=build_convex_box_collider(col_size, y0=0.0))],
    )


def build_all_7_setpieces(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    out: List[SceneNodeSpec] = []

    # 1. Hykkousoi_RoadsideGillMistFountain
    nm = "Hykkousoi_RoadsideGillMistFountain"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("karst_marble", 1.24, 1.14, 0.18, n_seg=12, center=(0.0, 0.09, 0.0))
    mb.add_annulus("shell_lime", 0.62, 0.88, 0.18, 0.64, n_seg=20, axis="y", offset=(0.0, 0.0, 0.16))
    mb.add_cylinder("sea_lens_glass", 0.63, 0.63, 0.05, n_seg=18, center=(0.0, 0.56, 0.16))
    mb.add_box("karst_marble", (1.16, 1.88, 0.34), (0.0, 1.12, -0.56))
    mb.add_lathe("nacre_ys", [(0.62, 0.0), (0.34, 0.32), (0.0, 0.48)], n_seg=16, offset=(0.0, 2.06, -0.56))
    mb.add_quad_panel("plaque_hykkousoi", 0.68, 0.54, (0.0, 1.42, -0.38))
    mb.add_polyline_taper("bronze_polished", [(0.0, 1.02, -0.39), (0.0, 0.96, -0.10), (0.0, 0.84, 0.02)], 0.055, 0.030, n_seg=10)
    mb.add_sphere("pearl_biolume", 0.085, center=(0.0, 2.56, -0.56))
    out.append(_setpiece_node(nm, mb, (2.48, 2.68, 2.24)))

    # 2. Trigon_KarstPoljeBoundaryHerm
    nm = "Trigon_KarstPoljeBoundaryHerm"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("karst_limestone", (1.36, 0.22, 1.16), (0.0, 0.11, 0.0))
    mb.add_box("hyk_meander", (1.08, 0.16, 0.92), (0.0, 0.30, 0.0))
    mb.add_box("karst_marble", (0.64, 1.86, 0.44), (0.0, 1.31, 0.0))
    mb.add_quad_panel("plaque_hykkousoi", 0.50, 0.88, (0.0, 1.36, 0.23))
    mb.add_lathe("shell_lime", [(0.44, 0.0), (0.54, 0.16), (0.36, 0.32), (0.0, 0.38)], n_seg=16, offset=(0.0, 2.24, 0.0))
    for sx in (-0.42, 0.42):
        mb.add_sphere("stone_orchid", 0.11, center=(sx, 0.46, 0.26))
    out.append(_setpiece_node(nm, mb, (1.36, 2.64, 1.16)))

    # 3. Pontus_SulfurStraitPharosCairn
    nm = "Pontus_SulfurStraitPharosCairn"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("basalt_dark", 1.26, 1.12, 0.24, n_seg=10, smooth=False, center=(0.0, 0.12, 0.0))
    mb.add_cylinder("pumice_grey", 0.82, 0.52, 2.16, n_seg=10, smooth=False, center=(0.0, 1.32, 0.0))
    mb.add_annulus("pontus_sulfur", 0.58, 0.86, 0.24, 0.44, n_seg=12, axis="y")
    mb.add_quad_panel("plaque_hykkousoi", 0.48, 0.48, (0.0, 1.28, 0.69))
    # Verdigris bronze pharos lantern cage & bioluminescent beacon
    mb.add_cylinder("bronze_verdigris", 0.56, 0.50, 0.12, n_seg=12, center=(0.0, 2.46, 0.0))
    for k in range(6):
        a = k * (TAU / 6.0)
        mb.add_cylinder("bronze_verdigris", 0.025, 0.022, 0.52, n_seg=8, center=(math.cos(a) * 0.38, 2.78, math.sin(a) * 0.38))
    mb.add_sphere("pearl_biolume", 0.22, center=(0.0, 2.78, 0.0))
    mb.add_lathe("bronze_verdigris", [(0.48, 0.0), (0.22, 0.28), (0.0, 0.40)], n_seg=12, offset=(0.0, 3.04, 0.0))
    out.append(_setpiece_node(nm, mb, (2.46, 3.44, 2.46)))

    # 4. Scyvoi_KopjeTamgaBoundaryBoulder
    nm = "Scyvoi_KopjeTamgaBoundaryBoulder"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("kopje_granophyre", 1.38, 1.28, 0.18, n_seg=10, smooth=False, center=(0.0, 0.09, 0.0))
    mb.add_rock_boulder("kopje_granophyre", (0.86, 0.98, 0.72), base_y=0.16, cx=-0.16, cz=-0.08, seed=41)
    mb.add_box("plaque_scyvoi", (0.66, 0.66, 0.06), (-0.16, 1.12, 0.58))
    # Flanked by Borunsa horned standard pole & crimson tamga felt pennant
    mb.add_cylinder("walnut_timber", 0.048, 0.036, 2.68, n_seg=10, center=(0.82, 1.50, 0.12))
    mb.add_quad_panel("plaque_scyvoi", 0.56, 0.72, (0.52, 2.24, 0.14), double_sided=True)
    for s in (-1.0, 1.0):
        mb.add_polyline_taper("bison_horn", [(0.82, 2.82, 0.12), (0.82 + s * 0.26, 2.98, 0.12), (0.82 + s * 0.18, 3.14, 0.12)], 0.032, 0.008, n_seg=8)
    out.append(_setpiece_node(nm, mb, (2.72, 3.16, 2.46)))

    # 5. Scyvoi_KilnFireBreakAndAshPost
    nm = "Scyvoi_KilnFireBreakAndAshPost"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("basalt_dark", 1.28, 1.16, 0.18, n_seg=10, smooth=False, center=(0.0, 0.09, 0.0))
    mb.add_cylinder("kopje_granophyre", 0.52, 0.42, 0.62, n_seg=10, smooth=False, center=(0.0, 0.49, 0.0))
    mb.add_cylinder("walnut_timber", 0.075, 0.060, 2.24, n_seg=10, center=(0.0, 1.88, 0.0))
    mb.add_box("walnut_timber", (1.28, 0.12, 0.14), (0.0, 2.74, 0.0))
    # Brass fire-alarm gong & twin racked salamander-hide fire-beater flails + ash bucket
    mb.add_cylinder("brass_steppe", 0.26, 0.26, 0.04, n_seg=20, axis="z", center=(0.0, 2.28, 0.08))
    for sx in (-0.48, 0.48):
        mb.add_tube_between("poplar_light", (sx, 2.72, 0.04), (sx * 1.1, 1.24, 0.14), 0.022, 0.020, n_seg=8)
        mb.add_box("salamander_hide", (0.24, 0.36, 0.03), (sx * 1.1, 1.04, 0.15))
    mb.add_cylinder("iron_forged", 0.20, 0.24, 0.34, n_seg=14, center=(0.64, 0.35, 0.42))
    out.append(_setpiece_node(nm, mb, (2.52, 3.02, 2.32)))

    # 6. Scyvoi_FortEbonScrapTrophyCairn
    nm = "Scyvoi_FortEbonScrapTrophyCairn"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_cylinder("kopje_granophyre", 1.42, 1.28, 0.22, n_seg=10, smooth=False, center=(0.0, 0.11, 0.0))
    mb.add_rock_boulder("kopje_granophyre", (0.92, 0.62, 0.84), base_y=0.20, seed=67)
    # Salvaged pre-Cataclysm Fort Ebon Ancient steel ribs jutting from cairn + lamellar trophy shield & tamga banner
    for sx, ang_z in ((-0.42, 0.26), (0.44, -0.24)):
        mb.add_box("tethis_steel", (0.16, 2.18, 0.12), (sx, 1.68, -0.10), rot=rot_z(ang_z))
    mb.add_cylinder("ebon_lamellar", 0.46, 0.46, 0.08, n_seg=20, axis="z", center=(0.0, 1.72, 0.22))
    mb.add_sphere("brass_steppe", 0.12, center=(0.0, 1.72, 0.28), scale_xyz=(1.0, 1.0, 0.5))
    mb.add_quad_panel("plaque_scyvoi", 0.58, 0.42, (0.0, 0.88, 0.72))
    out.append(_setpiece_node(nm, mb, (2.82, 2.86, 2.58)))

    # 7. Scyvoi_KraalSalamanderTetherAndSaltLick
    nm = "Scyvoi_KraalSalamanderTetherAndSaltLick"
    mb = MultiMatMeshBuilder(nm, mats)
    mb.add_box("kopje_granophyre", (2.40, 0.16, 1.70), (0.0, 0.08, 0.0))
    # Brass-ringed granophyre tethering bollard (-0.64) + hollowed stone salt-lick & water trough (+0.44)
    mb.add_cylinder("kopje_granophyre", 0.34, 0.26, 1.18, n_seg=10, smooth=False, center=(-0.64, 0.75, 0.0))
    mb.add_torus("brass_steppe", 0.30, 0.032, n_maj=16, n_min=6, offset=(-0.64, 1.12, 0.0))
    mb.add_torus("iron_forged", 0.14, 0.022, n_maj=14, n_min=6, axis="z", offset=(-0.64, 1.10, 0.32))
    mb.add_box("kopje_granophyre", (1.16, 0.44, 0.68), (0.46, 0.38, 0.0))
    mb.add_box("halite_pink", (0.36, 0.24, 0.34), (0.18, 0.68, 0.0), rot=rot_y(0.22))
    mb.add_box("sea_lens_glass", (0.48, 0.05, 0.46), (0.72, 0.59, 0.0))
    mb.add_quad_panel("plaque_scyvoi", 0.46, 0.30, (0.46, 0.38, 0.35))
    out.append(_setpiece_node(nm, mb, (2.40, 1.42, 1.70)))

    return out


# ==============================================================================
# 5. 2 SOCKETED TRADE CARGO GLBS (`godot/data/props/trade/`)
# ==============================================================================

def _ground_and_center_mb(mb: MultiMatMeshBuilder) -> Tuple[np.ndarray, np.ndarray]:
    all_p = np.vstack([np.vstack(v) for v in mb._pos.values()])
    bmin, bmax = all_p.min(axis=0), all_p.max(axis=0)
    cx, cz = 0.5 * float(bmin[0] + bmax[0]), 0.5 * float(bmin[2] + bmax[2])
    y0 = float(bmin[1])
    for mk in mb._pos:
        for arr in mb._pos[mk]:
            arr[:, 0] -= cx
            arr[:, 1] -= y0
            arr[:, 2] -= cz
    all_p2 = np.vstack([np.vstack(v) for v in mb._pos.values()])
    return all_p2.min(axis=0), all_p2.max(axis=0)


def _cargo_socket_children(
    front_xyz: Tuple[float, float, float],
    top_xyz: Tuple[float, float, float],
    tie_xyz: Tuple[float, float, float],
) -> List[SceneNodeSpec]:
    return [
        SceneNodeSpec("Socket_Emblem_Front", translation=front_xyz),
        SceneNodeSpec("Socket_Seal_Top", translation=top_xyz),
        SceneNodeSpec("Socket_Flourish_Tie", translation=tie_xyz),
        SceneNodeSpec("Socket_Emblem", translation=front_xyz),
        SceneNodeSpec("Socket_Seal", translation=top_xyz),
        SceneNodeSpec("Socket_Flourish", translation=tie_xyz),
    ]


def build_trade_cargo_glbs(mats: Dict[str, PBRMatSpec]) -> List[Tuple[str, Path, int, np.ndarray]]:
    TRADE_OUT_DIR.mkdir(parents=True, exist_ok=True)
    results = []

    # 1. hykkousoi_murex_nacre_amphora_crate.glb (~0.50 x 0.38 x 0.44 m)
    cn1 = "hykkousoi_murex_nacre_amphora_crate"
    mb1 = MultiMatMeshBuilder(cn1, mats)
    mb1.add_box("olive_timber", (0.48, 0.032, 0.36), (0.0, 0.016, 0.0))
    for sx in (-0.222, 0.222):
        for sz in (-0.162, 0.162):
            mb1.add_box("bronze_cast", (0.036, 0.28, 0.036), (sx, 0.156, sz))
    for sy in (0.10, 0.24):
        for sz in (-0.170, 0.170):
            mb1.add_box("olive_timber", (0.488, 0.034, 0.018), (0.0, sy, sz))
        for sx in (-0.230, 0.230):
            mb1.add_box("olive_timber", (0.018, 0.034, 0.368), (sx, sy, 0.0))
    mb1.add_box("hyk_meander", (0.26, 0.08, 0.014), (0.0, 0.17, 0.178))
    mb1.add_sphere("reed_rope", 0.18, center=(0.0, 0.09, 0.0), scale_xyz=(1.2, 0.35, 0.85))
    # Twin shell-porcelain murex & aril-blue dye amphorae stoppered in bronze & nacre
    for ax, neck_mat in ((-0.11, "murex_purple"), (0.11, "aril_blue")):
        mb1.add_lathe(
            "shell_lime",
            [(0.0, 0.06), (0.075, 0.10), (0.096, 0.24), (0.044, 0.36), (0.052, 0.40), (0.0, 0.40)],
            n_seg=16, offset=(ax, 0.0, 0.0),
        )
        mb1.add_annulus(neck_mat, 0.044, 0.055, 0.34, 0.39, n_seg=14, axis="y", offset=(ax, 0.0, 0.0))
        mb1.add_cylinder("nacre_ys", 0.040, 0.034, 0.032, n_seg=12, center=(ax, 0.416, 0.0))
    bmin1, bmax1 = _ground_and_center_mb(mb1)
    root1 = SceneNodeSpec(
        cn1, visual=mb1,
        children=_cargo_socket_children((0.0, 0.17, float(bmax1[2]) - 0.0015), (0.0, float(bmax1[1]) - 0.0015, 0.0), (0.18, 0.24, float(bmax1[2]) - 0.0015)),
    )
    out_p1 = TRADE_OUT_DIR / f"{cn1}.glb"
    tris1, _, stats1 = export_pbr_setpieces_glb(out_p1, cn1, [root1], mats, "build_hykkousoi_scyvoi_stations_and_setpieces.py#cargo")
    assert_glb_100pct_pbr(out_p1)
    assert abs(float(stats1[0][2][1])) <= 1e-4
    results.append((cn1, out_p1, tris1, stats1[0][3] - stats1[0][2]))

    # 2. scyvoi_myrrh_and_felt_bale.glb (~0.54 x 0.40 x 0.38 m)
    cn2 = "scyvoi_myrrh_and_felt_bale"
    mb2 = MultiMatMeshBuilder(cn2, mats)
    mb2.add_box("walnut_timber", (0.50, 0.030, 0.36), (0.0, 0.015, 0.0))
    # Tightly rolled Borunsa tamga-felt & cold-flame kilim bales strapped w/ rawhide & topped w/ stitched myrrh resin pouch
    mb2.add_cylinder("tamga_felt", 0.135, 0.135, 0.48, n_seg=18, axis="x", center=(0.0, 0.165, -0.04))
    mb2.add_cylinder("kilim_flame", 0.095, 0.095, 0.46, n_seg=16, axis="x", center=(0.0, 0.135, 0.09))
    for rx in (-0.15, 0.15):
        mb2.add_torus("rawhide_tan", 0.155, 0.014, n_maj=18, n_min=6, axis="x", offset=(rx, 0.175, 0.01))
    mb2.add_sphere("goat_black", 0.105, center=(0.0, 0.31, -0.02), scale_xyz=(1.35, 0.62, 0.95))
    for mx_a in (-0.045, 0.0, 0.045):
        mb2.add_sphere("myrrh_amber", 0.026, center=(mx_a, 0.365, 0.01))
    bmin2, bmax2 = _ground_and_center_mb(mb2)
    root2 = SceneNodeSpec(
        cn2, visual=mb2,
        children=_cargo_socket_children((0.0, 0.145, float(bmax2[2]) - 0.0015), (0.0, float(bmax2[1]) - 0.0015, 0.0), (0.15, 0.21, float(bmax2[2]) - 0.0015)),
    )
    out_p2 = TRADE_OUT_DIR / f"{cn2}.glb"
    tris2, _, stats2 = export_pbr_setpieces_glb(out_p2, cn2, [root2], mats, "build_hykkousoi_scyvoi_stations_and_setpieces.py#cargo")
    assert_glb_100pct_pbr(out_p2)
    assert abs(float(stats2[0][2][1])) <= 1e-4
    results.append((cn2, out_p2, tris2, stats2[0][3] - stats2[0][2]))

    return results


# ==============================================================================
# 6. RIGGED SCYVOI FIRE SALAMANDER MOUNTS (`godot/data/vehicles/scyvoi_salamander_fauna_rigged.glb`)
# ==============================================================================

SCYVOI_SAL_TILES: Dict[str, Tuple[float, float, float, float]] = {
    "eye_salamander_gold":  (0.00, 0.00, 0.25, 0.25),
    "eye_salamander_ember": (0.25, 0.00, 0.50, 0.25),
    "claw_and_horn":        (0.50, 0.00, 0.75, 0.25),
    "brass_steppe_boss":    (0.75, 0.00, 1.00, 0.25),
    "sal_ember_hide":       (0.00, 0.25, 0.50, 0.50),
    "sal_dun_hide":         (0.50, 0.25, 1.00, 0.50),
    "tamga_felt_tack":      (0.00, 0.50, 0.50, 0.75),
    "kilim_war_tack":       (0.50, 0.50, 1.00, 0.75),
    "ebon_lamellar_bard":   (0.00, 0.75, 0.50, 1.00),
    "walnut_leather_tack":  (0.50, 0.75, 1.00, 1.00),
}
map_sal_uv = BR.make_uv_mapper(SCYVOI_SAL_TILES, pad=0.008)


def build_scyvoi_salamander_atlas() -> Tuple[bytes, bytes, bytes]:
    S = 1024
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.56, dtype=np.float64)
    metal = np.zeros((S, S), dtype=np.float64)
    ao = np.ones((S, S), dtype=np.float64)

    def put_rect(nm: str, alb: np.ndarray, hgt: np.ndarray, rgh, met=0.0, tile_ao=None) -> None:
        u0, v0, u1, v1 = SCYVOI_SAL_TILES[nm]
        x0, y0, x1, y1 = int(round(u0 * S)), int(round(v0 * S)), int(round(u1 * S)), int(round(v1 * S))
        albedo[y0:y1, x0:x1] = np.clip(alb, 0.01, 0.99)
        height[y0:y1, x0:x1] = hgt
        rough[y0:y1, x0:x1] = np.clip(rgh, 0.04, 0.99)
        metal[y0:y1, x0:x1] = np.clip(met, 0.0, 1.0)
        if tile_ao is not None:
            ao[y0:y1, x0:x1] = np.clip(tile_ao, 0.45, 1.0)

    # Row 0: Two `rough = 0.04` wet glossy 3D amphibian slit-pupil gaze eye tiles + claw/horn + brass hardware!
    ea1, eh1, _ = BR._paint_vivid_eye_tile(256, 256, (0.99, 0.80, 0.18), (0.86, 0.42, 0.06), (0.18, 0.15, 0.13), "slit")
    put_rect("eye_salamander_gold", ea1, eh1, np.full((256, 256), 0.04))
    ea2, eh2, _ = BR._paint_vivid_eye_tile(256, 256, (0.98, 0.56, 0.12), (0.76, 0.20, 0.05), (0.16, 0.13, 0.12), "slit")
    put_rect("eye_salamander_ember", ea2, eh2, np.full((256, 256), 0.04))

    yy256 = np.broadcast_to(np.linspace(0.0, 1.0, 256)[:, None], (256, 256))
    xx256 = np.broadcast_to(np.linspace(0.0, 1.0, 256)[None, :], (256, 256))
    f256 = BR._fbm(256, 256, [(16, 16, 0.55), (42, 42, 0.45)], 8401)
    cl_c = np.array([0.22, 0.18, 0.15])[None, None, :] * (0.86 + 0.22 * f256[:, :, None])
    cr_c = np.array([0.74, 0.18, 0.16])[None, None, :] * (0.88 + 0.18 * f256[:, :, None])
    w_cr = BR.smoothstep(0.50, 0.56, yy256)
    put_rect("claw_and_horn", cl_c * (1.0 - w_cr)[:, :, None] + cr_c * w_cr[:, :, None], 0.20 * f256, 0.36)

    sc_b = np.maximum(0.0, np.cos(xx256 * TAU * 14.0) * np.cos(yy256 * TAU * 14.0))
    bz_c = np.array([0.84, 0.64, 0.26])[None, None, :] * (0.84 + 0.26 * sc_b[:, :, None])
    put_rect("brass_steppe_boss", bz_c, 0.46 * sc_b, 0.24, met=0.90)

    # Row 1 (`512x256` each): `sal_ember_hide` (fire-black w/ glowing ember-orange & gold blotches) & `sal_dun_hide` (dun-red w/ saffron bands)
    th_h, tw_h = 256, 512
    yy_h = np.broadcast_to(np.linspace(0.0, 1.0, th_h)[:, None], (th_h, tw_h))
    xx_h = np.broadcast_to(np.linspace(0.0, 1.0, tw_h)[None, :], (th_h, tw_h))
    f_h1 = BR._fbm(th_h, tw_h, [(18, 18, 0.55), (48, 48, 0.45)], 8402)
    f_bl = BR._fbm(th_h, tw_h, [(6, 10, 0.62), (14, 20, 0.38)], 8403)
    pebbles = 0.5 + 0.5 * np.cos(xx_h * TAU * 72.0 + 2.2 * f_h1) * np.cos(yy_h * TAU * 46.0 - 2.0 * f_h1)
    dors = np.clip(1.0 - np.abs(xx_h - 0.5) * 2.15, 0.0, 1.0)
    belly = np.clip((np.abs(xx_h - 0.5) - 0.35) * 4.5, 0.0, 1.0)

    # Ember variant
    bl_e = f_bl * (0.65 + 0.35 * np.sin(yy_h * TAU * 6.0 + 2.0 * f_h1)) * dors
    we1 = BR.smoothstep(0.24, 0.38, bl_e)
    we2 = BR.smoothstep(0.42, 0.54, bl_e)
    c_blk = np.array([0.10, 0.10, 0.12])[None, None, :] * (0.85 + 0.25 * pebbles[:, :, None])
    c_emb = np.array([0.94, 0.42, 0.10])[None, None, :] * (0.90 + 0.16 * pebbles[:, :, None])
    c_gld = np.array([0.98, 0.76, 0.20])[None, None, :] * (0.92 + 0.12 * pebbles[:, :, None])
    c_bel = np.array([0.72, 0.46, 0.24])[None, None, :] * (0.90 + 0.14 * pebbles[:, :, None])
    emb_col = c_blk * (1.0 - we1)[:, :, None] + c_emb * we1[:, :, None]
    emb_col = emb_col * (1.0 - we2)[:, :, None] + c_gld * we2[:, :, None]
    emb_col = emb_col * (1.0 - 0.72 * belly)[:, :, None] + c_bel * (0.72 * belly)[:, :, None]
    put_rect("sal_ember_hide", emb_col, 0.22 * pebbles + 0.10 * we1, 0.20 + 0.12 * belly)

    # Dun-red & saffron-banded variant
    bands = BR.smoothstep(0.28, 0.58, np.sin(yy_h * TAU * 9.5 + 1.4 * f_h1)) * dors
    c_dun = np.array([0.38, 0.16, 0.10])[None, None, :] * (0.86 + 0.24 * pebbles[:, :, None])
    c_saf = np.array([0.88, 0.64, 0.18])[None, None, :] * (0.90 + 0.16 * pebbles[:, :, None])
    dun_col = c_dun * (1.0 - 0.82 * bands)[:, :, None] + c_saf * (0.82 * bands)[:, :, None]
    dun_col = dun_col * (1.0 - 0.74 * belly)[:, :, None] + c_bel * (0.74 * belly)[:, :, None]
    put_rect("sal_dun_hide", dun_col, 0.22 * pebbles + 0.08 * bands, 0.24 + 0.12 * belly)

    # Row 2: `tamga_felt_tack` (`patterns/scyvoi/borunsa-tamga-felt`) & `kilim_war_tack` (`patterns/scyvoi/kilim-cold-flame`)
    pat_tf = BR._load_lib_rgb("../patterns/scyvoi/borunsa-tamga-felt", tw_h, th_h)
    if pat_tf is None:
        with Image.open(REPO_ROOT / "core/materials/patterns/scyvoi/borunsa-tamga-felt/albedo.jpg") as pim:
            pat_tf = np.asarray(pim.convert("RGB").resize((tw_h, th_h), Image.Resampling.LANCZOS), dtype=np.float64) / 255.0
    put_rect("tamga_felt_tack", pat_tf * (0.90 + 0.16 * f_h1[:, :, None]), 0.26 * f_h1, 0.72)

    with Image.open(REPO_ROOT / "core/materials/patterns/scyvoi/kilim-cold-flame/albedo.jpg") as pim2:
        pat_kf = np.asarray(pim2.convert("RGB").resize((tw_h, th_h), Image.Resampling.LANCZOS), dtype=np.float64) / 255.0
    put_rect("kilim_war_tack", pat_kf * (0.90 + 0.16 * f_h1[:, :, None]), 0.28 * f_h1, 0.70)

    # Row 3: `ebon_lamellar_bard` (`patterns/scyvoi/ebon-salvage-lamellar`, metallic=0.86) & `walnut_leather_tack`
    with Image.open(REPO_ROOT / "core/materials/patterns/scyvoi/ebon-salvage-lamellar/albedo.jpg") as pim3:
        pat_lm = np.asarray(pim3.convert("RGB").resize((tw_h, th_h), Image.Resampling.LANCZOS), dtype=np.float64) / 255.0
    lam_grid = np.maximum(0.0, np.sin(xx_h * TAU * 18.0) * np.sin(yy_h * TAU * 9.0))
    put_rect("ebon_lamellar_bard", pat_lm * (0.86 + 0.22 * lam_grid[:, :, None]), 0.42 * lam_grid, 0.28, met=0.86)

    wl_c = np.array([0.36, 0.22, 0.14])[None, None, :] * (0.88 + 0.18 * f_h1[:, :, None])
    put_rect("walnut_leather_tack", wl_c, 0.20 * f_h1, 0.52)

    nrm_rgb, orm_rgb = BR._height_to_normal_and_orm(height, rough, metal, ao=ao, strength=2.1)
    return BR._encode_jpg(albedo, 92), BR._encode_jpg(nrm_rgb, 91), BR._encode_jpg(orm_rgb, 91)


def _build_scyvoi_salamander_variant(
    species_name: str,
    scale_s: float,
    hide_tile: str,
    eye_tile: str,
    tack_mode: str,
) -> Dict:
    bones = [
        ("Pelvis",        None,           ( 0.00, 0.50 * scale_s, -0.46 * scale_s)),
        ("Spine",         "Pelvis",       ( 0.00, 0.54 * scale_s,  0.06 * scale_s)),
        ("Chest",         "Spine",        ( 0.00, 0.55 * scale_s,  0.54 * scale_s)),
        ("Neck1",         "Chest",        ( 0.00, 0.58 * scale_s,  0.86 * scale_s)),
        ("Head",          "Neck1",        ( 0.00, 0.60 * scale_s,  1.12 * scale_s)),
        ("Jaw",           "Head",         ( 0.00, 0.50 * scale_s,  1.18 * scale_s)),
        ("Tail1",         "Pelvis",       ( 0.00, 0.46 * scale_s, -0.92 * scale_s)),
        ("Tail2",         "Tail1",        ( 0.00, 0.36 * scale_s, -1.36 * scale_s)),
        ("Tail3",         "Tail2",        ( 0.00, 0.24 * scale_s, -1.68 * scale_s)),
        ("FrontL_Upper",  "Chest",        ( 0.30 * scale_s, 0.48 * scale_s,  0.54 * scale_s)),
        ("FrontL_Lower",  "FrontL_Upper", ( 0.62 * scale_s, 0.32 * scale_s,  0.48 * scale_s)),
        ("FrontL_Foot",   "FrontL_Lower", ( 0.58 * scale_s, 0.05 * scale_s,  0.66 * scale_s)),
        ("FrontR_Upper",  "Chest",        (-0.30 * scale_s, 0.48 * scale_s,  0.54 * scale_s)),
        ("FrontR_Lower",  "FrontR_Upper", (-0.62 * scale_s, 0.32 * scale_s,  0.48 * scale_s)),
        ("FrontR_Foot",   "FrontR_Lower", (-0.58 * scale_s, 0.05 * scale_s,  0.66 * scale_s)),
        ("BackL_Upper",   "Pelvis",       ( 0.32 * scale_s, 0.46 * scale_s, -0.48 * scale_s)),
        ("BackL_Lower",   "BackL_Upper",  ( 0.64 * scale_s, 0.31 * scale_s, -0.38 * scale_s)),
        ("BackL_Foot",    "BackL_Lower",  ( 0.60 * scale_s, 0.05 * scale_s, -0.52 * scale_s)),
        ("BackR_Upper",   "Pelvis",       (-0.32 * scale_s, 0.46 * scale_s, -0.48 * scale_s)),
        ("BackR_Lower",   "BackR_Upper",  (-0.64 * scale_s, 0.31 * scale_s, -0.38 * scale_s)),
        ("BackR_Foot",    "BackR_Lower",  (-0.60 * scale_s, 0.05 * scale_s, -0.52 * scale_s)),
        ("Socket_Rider",  "Spine",        ( 0.00, 0.88 * scale_s,  0.08 * scale_s)),
        ("HitchSocket",   "Pelvis",       ( 0.00, 0.58 * scale_s, -0.92 * scale_s)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = BR.SkinnedBuilder(bnames, map_sal_uv)

    body_c = BR.catmull_rom([
        [0.0, 0.18 * scale_s, -1.72 * scale_s, 0.016 * scale_s, 0.052 * scale_s],
        [0.0, 0.28 * scale_s, -1.42 * scale_s, 0.052 * scale_s, 0.115 * scale_s],
        [0.0, 0.42 * scale_s, -1.02 * scale_s, 0.135 * scale_s, 0.165 * scale_s],
        [0.0, 0.50 * scale_s, -0.58 * scale_s, 0.295 * scale_s, 0.235 * scale_s],
        [0.0, 0.55 * scale_s,  0.02 * scale_s, 0.385 * scale_s, 0.275 * scale_s],
        [0.0, 0.56 * scale_s,  0.48 * scale_s, 0.365 * scale_s, 0.265 * scale_s],
        [0.0, 0.58 * scale_s,  0.84 * scale_s, 0.290 * scale_s, 0.215 * scale_s],
        [0.0, 0.60 * scale_s,  1.12 * scale_s, 0.315 * scale_s, 0.185 * scale_s],
        [0.0, 0.58 * scale_s,  1.34 * scale_s, 0.265 * scale_s, 0.135 * scale_s],
        [0.0, 0.55 * scale_s,  1.48 * scale_s, 0.145 * scale_s, 0.075 * scale_s],
    ], 58)
    acc.add_tube(
        body_c[:, :3], body_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Head", "Head", "Head"]),
        hide_tile, (0.02, 0.98), n_seg=28,
    )

    jaw_c = BR.catmull_rom([
        [0.0, 0.49 * scale_s, 1.06 * scale_s, 0.265 * scale_s, 0.068 * scale_s],
        [0.0, 0.47 * scale_s, 1.28 * scale_s, 0.220 * scale_s, 0.054 * scale_s],
        [0.0, 0.49 * scale_s, 1.45 * scale_s, 0.125 * scale_s, 0.036 * scale_s],
    ], 14)
    acc.add_tube(jaw_c[:, :3], jaw_c[:, 3:5], "Jaw", hide_tile, (0.04, 0.96), n_seg=16)
    for s in (-1.0, 1.0):
        acc.add_ellipsoid(
            (s * 0.24 * scale_s, 0.68 * scale_s, 1.02 * scale_s),
            (0.075 * scale_s, 0.048 * scale_s, 0.125 * scale_s),
            "Head", hide_tile, (0.35, 0.68), n_lat=8, n_lon=12, rot3=rot_y(s * 0.22),
        )

    # Skull-proud `rough = 0.04` 3D glossy amphibian gaze eyes!
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        acc.add_gaze_eye(
            s, (s * 0.215 * scale_s, 0.69 * scale_s, 1.22 * scale_s), 0.050 * scale_s, "Head",
            eye_tile, gaze_dir=(s * 0.76, 0.34, 0.55),
            eyelid_tile=hide_tile, eyelid_sub=(0.06, 0.44), ref_pts=head_snap,
        )

    for pre, top_b in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.125 * scale_s, 0.125 * scale_s), (0.092 * scale_s, 0.092 * scale_s), (0.066 * scale_s, 0.066 * scale_s)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], top_b,
            hide_tile, (0.08, 0.92), n_seg=14, sub_per_seg=6,
            foot_r=(0.125 * scale_s, 0.036 * scale_s, 0.140 * scale_s), n_claws=4, claw_len=0.055 * scale_s,
            claw_tile="claw_and_horn", claw_sub=(0.04, 0.46),
        )

    tb = BR.SkinnedBuilder(bnames, map_sal_uv)
    if tack_mode == "riding":
        # Appliqué Boruntun tamga-felt saddlepad, high-cantle walnut saddle, brass breast-discs & nose-ring bridle
        BR.add_saddle_frame_and_pads(
            tb, (0.0, 0.82 * scale_s, 0.08 * scale_s), 0.43 * scale_s, 0.28 * scale_s, 0.64 * scale_s, "Spine",
            cloth_tile="tamga_felt_tack", cloth_sub=(0.02, 0.98),
            wood_tile="walnut_leather_tack", wood_sub=(0.04, 0.96),
            trim_tile="brass_steppe_boss", trim_sub=(0.04, 0.96),
        )
        for s in (-1.0, 1.0):
            tb.add_ellipsoid((s * 0.30 * scale_s, 0.62 * scale_s, 0.68 * scale_s), (0.025 * scale_s, 0.055 * scale_s, 0.055 * scale_s), "Chest", "brass_steppe_boss", (0.04, 0.96))
            tb.add_tube(
                [[s * 0.26 * scale_s, 0.58 * scale_s, 1.24 * scale_s], [s * 0.14 * scale_s, 0.86 * scale_s, 0.34 * scale_s]],
                [[0.012 * scale_s, 0.012 * scale_s], [0.012 * scale_s, 0.012 * scale_s]],
                "Chest", "walnut_leather_tack", (0.04, 0.96), n_seg=6,
            )
        tack_slots = {"Slot_Tack_ScyvoiRiding": tb}
    elif tack_mode == "war":
        # Fort Ebon salvaged lamellar steel flank barding over cold-flame kilim & tamga felt + cranial war-crest + lance boot!
        BR.add_saddle_frame_and_pads(
            tb, (0.0, 0.83 * scale_s, 0.08 * scale_s), 0.45 * scale_s, 0.30 * scale_s, 0.68 * scale_s, "Spine",
            cloth_tile="kilim_war_tack", cloth_sub=(0.02, 0.98),
            wood_tile="walnut_leather_tack", wood_sub=(0.04, 0.96),
            trim_tile="brass_steppe_boss", trim_sub=(0.04, 0.96),
        )
        p_bard = np.zeros((9, 11, 3), dtype=np.float64)
        for iv, vf in enumerate(np.linspace(0.0, 1.0, 9)):
            z_v = (-0.42 + vf * 1.16) * scale_s
            for iu, uf in enumerate(np.linspace(-1.0, 1.0, 11)):
                ang = uf * 1.42
                p_bard[iv, iu] = [math.sin(ang) * 0.43 * scale_s, (0.53 + math.cos(ang) * 0.31) * scale_s, z_v]
        tb.add_double_sheet(p_bard, "Spine", "ebon_lamellar_bard", (0.02, 0.98), thick=0.018 * scale_s)
        # Fort Ebon steel chamfron & 5 crimson war-crest horns on Head (`56-sa-beasts.js` L53)
        tb.add_ellipsoid((0.0, 0.72 * scale_s, 1.16 * scale_s), (0.14 * scale_s, 0.03 * scale_s, 0.16 * scale_s), "Head", "ebon_lamellar_bard", (0.04, 0.96))
        for k in range(5):
            cz_c = (1.02 + k * 0.07) * scale_s
            ch_h = (0.18 - k * 0.022) * scale_s
            tb.add_tube(
                [[0.0, 0.73 * scale_s, cz_c], [0.0, (0.73 * scale_s) + ch_h, cz_c - 0.04 * scale_s]],
                [[0.026 * scale_s, 0.026 * scale_s], [0.004 * scale_s, 0.004 * scale_s]],
                "Head", "claw_and_horn", (0.56, 0.96), n_seg=6,
            )
        tack_slots = {"Slot_Tack_ScyvoiWarBarded": tb}
    else:
        # Heavy padded draught collar, walnut yoke-arch w/ brass tamga bosses, tamga back-pad & trace bars (`56-sa-beasts.js` L55-58)
        p_pad = np.zeros((7, 9, 3), dtype=np.float64)
        for iv, vf in enumerate(np.linspace(0.0, 1.0, 7)):
            z_v = (-0.22 + vf * 0.64) * scale_s
            for iu, uf in enumerate(np.linspace(-1.0, 1.0, 9)):
                ang = uf * 1.15
                p_pad[iv, iu] = [math.sin(ang) * 0.41 * scale_s, (0.54 + math.cos(ang) * 0.30) * scale_s, z_v]
        tb.add_double_sheet(p_pad, "Spine", "tamga_felt_tack", (0.02, 0.98), thick=0.018 * scale_s)
        # Padded leather collar + high carved walnut draught yoke arch across Chest (`z = 0.62 * S`)
        col_pts = [
            [math.sin(a) * 0.39 * scale_s, (0.56 + math.cos(a) * 0.31) * scale_s, 0.64 * scale_s]
            for a in np.linspace(-2.4, 2.4, 15)
        ]
        tb.add_tube(col_pts, [[0.055 * scale_s, 0.055 * scale_s]] * 15, "Chest", "walnut_leather_tack", (0.04, 0.96), n_seg=10)
        yoke_pts = [
            [-0.44 * scale_s, 0.60 * scale_s, 0.64 * scale_s],
            [-0.26 * scale_s, 1.02 * scale_s, 0.64 * scale_s],
            [ 0.00,           1.12 * scale_s, 0.64 * scale_s],
            [ 0.26 * scale_s, 1.02 * scale_s, 0.64 * scale_s],
            [ 0.44 * scale_s, 0.60 * scale_s, 0.64 * scale_s],
        ]
        tb.add_tube(yoke_pts, [[0.036 * scale_s, 0.036 * scale_s]] * 5, "Chest", "walnut_leather_tack", (0.04, 0.96), n_seg=10)
        tb.add_ellipsoid((0.0, 1.14 * scale_s, 0.64 * scale_s), (0.055 * scale_s, 0.055 * scale_s, 0.055 * scale_s), "Chest", "brass_steppe_boss", (0.04, 0.96))
        for s in (-1.0, 1.0):
            tb.add_tube(
                [[s * 0.43 * scale_s, 0.56 * scale_s, 0.62 * scale_s], [s * 0.42 * scale_s, 0.54 * scale_s, -0.92 * scale_s]],
                [[0.018 * scale_s, 0.018 * scale_s], [0.018 * scale_s, 0.018 * scale_s]],
                "Spine", "ebon_lamellar_bard", (0.04, 0.96), n_seg=8,
            )
        tack_slots = {"Slot_Tack_ScyvoiDraughtYoke": tb}

    return BR.finalize_species_package(
        species_name, "scyvoi_sprawl_salamander", bones, acc, None,
        tack_slots, ["Socket_Rider", "HitchSocket"],
        target_L=3.15 * scale_s, target_H=0.98 * scale_s,
        clips=["walk", "walk_cycle", "run", "idle_breathe", "idle_graze", "attack_strike", "rear_roar"],
        flying=False, stride_mps=1.50 * scale_s, min_tris=4200, max_tris=16000,
    )


_orig_proc_clip = BR.synthesize_procedural_species_clip


def _scyvoi_salamander_clip(sp: Dict, clip_name: str, dur: float, n_frames: int):
    if sp["kind"] == "scyvoi_sprawl_salamander":
        bnames = [b["name"] for b in sp["bones"]]
        bset = set(bnames)
        root_bn = bnames[0]
        root_rest = np.array(sp["bones"][0]["loc_t"], dtype=np.float64)
        times = np.linspace(0.0, dur, n_frames, dtype=np.float32)
        rots: Dict[str, List[np.ndarray]] = {nm: [] for nm in bnames}
        root_tr: List[np.ndarray] = []

        for t in times:
            u = (float(t) / dur) % 1.0
            a1, a2 = TAU * u, TAU * 2.0 * u
            pulse = float(BR.smoothstep(0.08, 0.34, u) * (1.0 - BR.smoothstep(0.66, 0.92, u)))
            R = {nm: np.eye(3) for nm in bnames}
            d_pos = np.zeros(3)

            if clip_name in ("walk", "walk_cycle", "run"):
                amp = 0.32 if clip_name != "run" else 0.46
                lat = 0.14 if clip_name != "run" else 0.22
                d_pos[1] = 0.018 * math.cos(a2)
                d_pos[0] = 0.024 * math.sin(a1)
                R["Pelvis"] = rot_y(lat * math.sin(a1))
                R["Spine"] = rot_y(-lat * 1.15 * math.sin(a1))
                R["Chest"] = rot_y(lat * 0.85 * math.sin(a1))
                R["Neck1"] = rot_y(-lat * 0.65 * math.sin(a1))
                R["Head"] = rot_y(-lat * 0.35 * math.sin(a1))
                for i_t, tnm in enumerate(("Tail1", "Tail2", "Tail3")):
                    if tnm in bset:
                        R[tnm] = rot_y(lat * (1.35 + 0.35 * i_t) * math.sin(a1 - 0.55 * (i_t + 1)))
                diag = (("FrontL", 0.0, 1.0), ("BackR", 0.0, -1.0), ("FrontR", 0.5, -1.0), ("BackL", 0.5, 1.0))
                for pre, ph0, sgn in diag:
                    ph = (u + ph0) % 1.0
                    sw, lift = math.sin(TAU * ph), max(0.0, math.cos(TAU * ph))
                    R[f"{pre}_Upper"] = rot_y(sgn * amp * 0.82 * sw) @ rot_z(sgn * amp * 0.45 * lift)
                    R[f"{pre}_Lower"] = rot_x(amp * 0.65 * lift)
                    R[f"{pre}_Foot"] = rot_x(-amp * 0.45 * lift)
            elif clip_name == "attack_strike":
                d_pos[2] = 0.12 * pulse
                R["Neck1"] = rot_x(-0.22 * pulse)
                R["Head"] = rot_x(-0.18 * pulse)
                if "Jaw" in bset:
                    R["Jaw"] = rot_x(0.42 * pulse)
            elif clip_name == "rear_roar":
                d_pos[1] = 0.08 * pulse
                R["Spine"] = rot_x(-0.24 * pulse)
                R["Chest"] = rot_x(-0.18 * pulse)
                if "Jaw" in bset:
                    R["Jaw"] = rot_x(0.48 * pulse)
            elif clip_name in ("idle_graze", "graze"):
                R["Neck1"] = rot_x(0.24 * pulse)
                R["Head"] = rot_x(0.16 * pulse) @ rot_y(0.12 * math.sin(a2) * pulse)
                R["Tail1"] = rot_y(0.10 * math.sin(a1))
            else:
                d_pos[1] = 0.010 * math.sin(a1)
                R["Chest"] = rot_x(0.03 * math.sin(a1))
                R["Head"] = rot_y(0.08 * math.sin(a1))
                R["Tail1"] = rot_y(0.10 * math.sin(a1))
                R["Tail2"] = rot_y(0.14 * math.sin(a1 - 0.5))

            root_tr.append(root_rest + d_pos)
            for nm in bnames:
                q = BR.mat_quat(R[nm])
                if rots[nm] and np.dot(rots[nm][-1], q) < 0:
                    q = -q
                rots[nm].append(q)

        for nm in bnames:
            rots[nm][-1] = rots[nm][0].copy() if np.dot(rots[nm][-1], rots[nm][0]) >= 0 else -rots[nm][0].copy()
        root_tr[-1] = root_tr[0].copy()
        return (
            {root_bn: np.array(root_tr, dtype=np.float32)},
            {nm: np.array(v, dtype=np.float32) for nm, v in rots.items()},
            {},
        )
    return _orig_proc_clip(sp, clip_name, dur, n_frames)


BR.synthesize_procedural_species_clip = _scyvoi_salamander_clip


def build_rigged_scyvoi_salamanders() -> List[Dict]:
    reg = BR.MaterialRegistry()
    alb_j, nrm_j, orm_j = build_scyvoi_salamander_atlas()
    i_a = reg.add_image("scyvoi_sal_alb", alb_j, "image/jpeg")
    i_n = reg.add_image("scyvoi_sal_nrm", nrm_j, "image/jpeg")
    i_o = reg.add_image("scyvoi_sal_orm", orm_j, "image/jpeg")
    m_idx = reg.add_pbr_material("Mat_Scyvoi_Salamander_Atlas", i_a, i_n, i_o, metallic_factor=1.0, roughness_factor=1.0, double_sided=True)
    assert m_idx == 0

    species = [
        _build_scyvoi_salamander_variant("scyvoi_fire_salamander_riding", 1.00, "sal_ember_hide", "eye_salamander_gold", "riding"),
        _build_scyvoi_salamander_variant("scyvoi_fire_salamander_war_barded", 1.08, "sal_ember_hide", "eye_salamander_ember", "war"),
        _build_scyvoi_salamander_variant("scyvoi_fire_salamander_draught_yoke", 1.22, "sal_dun_hide", "eye_salamander_gold", "draught"),
    ]
    clip_durs = dict(BR.CLIP_SPECS) if hasattr(BR, "CLIP_SPECS") else {}
    for k_c, v_c in (
        ("idle_graze", (3.20, 33, True)),
        ("idle_breathe", (2.80, 29, True)),
        ("walk", (1.10, 29, True)),
        ("walk_cycle", (1.10, 29, True)),
        ("run", (0.75, 21, True)),
        ("attack_strike", (1.40, 25, False)),
        ("rear_roar", (1.80, 25, False)),
    ):
        clip_durs.setdefault(k_c, v_c)

    FAUNA_OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    mb_sz = BR.export_rigged_pack_glb(
        FAUNA_OUT_GLB, "ScyvoiSalamanderFaunaRigged",
        "godot/tools/build_hykkousoi_scyvoi_stations_and_setpieces.py#fauna",
        species, reg, clip_durs,
    )
    assert_glb_100pct_pbr(FAUNA_OUT_GLB)
    for sp in species:
        print(f"  [FAUNA] {sp['name']:<36} | {sp['total_tris']:5d} tris | tack={list(sp['tack_slots'].keys())}")
    print(f"[OK] Exported {FAUNA_OUT_GLB.name} ({mb_sz:.2f} MiB, 100% 1K PBR + rough=0.04 3D gaze eyes)")
    return species


def main() -> None:
    t0 = time.perf_counter()
    print("=== Wave #4: Building 16 Stations + 7 Setpieces + 2 Trade Cargo + 3 Rigged Scyvoi Salamanders ===")
    STATION_OUT_DIR.mkdir(parents=True, exist_ok=True)
    SETPIECE_OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    mats = build_materials()

    # 1. 16 Hero Stations
    stations = build_all_16_stations(mats)
    assert len(stations) == 16
    for idx, (_, sid, root_spec) in enumerate(stations, 1):
        max_gap, min_clr = audit_station_16_phases_connected(sid, root_spec)
        out_p = STATION_OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(
            out_p, sid, [root_spec], mats, "build_hykkousoi_scyvoi_stations_and_setpieces.py"
        )
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]} != 0"
        assert_glb_100pct_pbr(out_p)
        print(
            f"  [Station {idx:2d}/16] {sid + '.glb':<50} | {tris:5d} tris | "
            f"gap={max_gap * 100.0:4.1f} cm | clr={min_clr * 100.0:4.1f} cm | "
            f"{span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | {nbytes / 1024.0:6.1f} KB"
        )

    # 2. 7 Trailside Setpieces
    setpieces = build_all_7_setpieces(mats)
    assert len(setpieces) == 7
    sp_tris, sp_bytes, sp_stats = export_pbr_setpieces_glb(
        SETPIECE_OUT_GLB, "hykkousoi_scyvoi_trailside_kit", setpieces, mats,
        "build_hykkousoi_scyvoi_stations_and_setpieces.py#trailside",
    )
    assert_glb_100pct_pbr(SETPIECE_OUT_GLB)
    for idx, (rname, rtris, bmin, bmax) in enumerate(sp_stats, 1):
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]} != 0"
        print(f"  [Setpiece {idx}/7]  {rname:<44} | {rtris:4d} tris | {span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f}")
    print(f"[OK] Exported {SETPIECE_OUT_GLB.name} ({sp_bytes / 1024.0:.1f} KB, {sp_tris} tris)")

    # 3. 2 Trade Cargo GLBs
    cargos = build_trade_cargo_glbs(mats)
    for cname, cp, ctris, cspan in cargos:
        print(f"  [Cargo]         {cp.name:<44} | {ctris:4d} tris | {cspan[0]:.3f}x{cspan[2]:.3f}x{cspan[1]:.3f} m | 100% PBR OK")

    # 4. 3 Rigged Scyvoi Fire Salamander Mounts
    build_rigged_scyvoi_salamanders()
    print(f"\n[ALL WAVE #4 GLBS VERIFIED] Completed in {time.perf_counter() - t0:.2f}s!")


if __name__ == "__main__":
    main()
