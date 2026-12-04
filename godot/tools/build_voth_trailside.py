#!/usr/bin/env python3
"""
godot/tools/build_voth_trailside.py
Deterministic 100%-1K-PBR Multi-Root Trailside Setpiece Builder for Voth, Shim, Driyan,
Azoth, The Drum (Vinvolk), The Torus (Rinkvolk), Nazar, Almua, and Zeydanin:

  1. Voth_DiamondCausewayMilestone
  2. Voth_RoadsideAncestorUrnShrine
  3. Shim_BlitritChinampaMooringAndVat
  4. Driyan_SutonQappuBilingualTruceStele      (bilingual 33-letter Vothic + 28-letter Shumari!)
  5. Azoth_RunawaySlaveManaclePost
  6. Drum_WreckPalisadeAndTyreWatchpost
  7. Torus_RingTerraceTitheGranaryMarker       (distinct Rinkvolk ceramic-white & fruitvine boundary stone)
  8. Nazar_OrdinatorAntiHistorianWarningPylon
  9. Almua_DipLagoonSaltPanWindlass
  10. Zeydanin_FourLayerHarbourBoundaryStone

Exports single multi-root GLB: `godot/data/props/voth_sw_trailside_kit.glb`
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
from _vothic_script_svg import draw_shumari_line_pil, draw_vothic_line_pil

OUT_GLB = REPO_ROOT / "godot" / "data" / "props" / "voth_sw_trailside_kit.glb"


# ==============================================================================
# 1. IN-WORLD EPIGRAPHY PAINTERS (REDRAWN 33-LETTER VOTHIC & 28-LETTER SHUMARI — 0 ENGLISH!)
# ==============================================================================

def _paint_voth_imperial_stele(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    gold = (232, 184, 68)
    ink = (236, 228, 214)
    bg = (28, 22, 30)
    c = S * 0.5
    dc.rectangle([16, 16, S - 16, S - 16], fill=bg, outline=gold, width=16)
    dc.rectangle([40, 40, S - 40, S - 40], outline=(146, 46, 62), width=8)
    dh.rectangle([16, 16, S - 16, S - 16], outline=224, width=16)
    # Vothic diamond emblem in upper medallion
    cy, rr = S * 0.28, S * 0.13
    dia = [(c, cy - rr), (c + rr * 0.78, cy), (c, cy + rr), (c - rr * 0.78, cy)]
    dc.polygon(dia, fill=(74, 24, 38), outline=gold)
    dc.line(dia + [dia[0]], fill=gold, width=10)
    dh.line(dia + [dia[0]], fill=225, width=10)
    draw_vothic_line_pil(dc, dh, "voth khal dhor .", (60, int(S * 0.46), S - 60, int(S * 0.68)), ink_rgb=ink, mark_rgb=gold, h_val=228)
    draw_vothic_line_pil(dc, dh, "tzhintzhun shol .", (60, int(S * 0.70), S - 60, int(S * 0.92)), ink_rgb=ink, mark_rgb=gold, h_val=228)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88


def _paint_driyan_bilingual_truce(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """True bilingual Suton-Qappu treaty tablet: upper 33-letter Vothic + lower 28-letter Shumari blade-script (0 English!)."""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    gold = (228, 178, 66)
    ink_v = (238, 228, 214)
    ink_s = (224, 216, 198)
    # Upper porphyry Vothic register + lower dark-basalt Shumari register
    dc.rectangle([16, 16, S - 16, S // 2 - 6], fill=(64, 24, 34), outline=gold, width=12)
    dc.rectangle([16, S // 2 + 6, S - 16, S - 16], fill=(28, 30, 34), outline=gold, width=12)
    dh.rectangle([16, 16, S - 16, S - 16], outline=224, width=14)
    dc.line([(24, S // 2), (S - 24, S // 2)], fill=gold, width=14)
    dh.line([(24, S // 2), (S - 24, S // 2)], fill=230, width=14)

    # Upper half: Redrawn 33-letter Vothic
    draw_vothic_line_pil(dc, dh, "suton kappu .", (54, 48, S - 54, 230), ink_rgb=ink_v, mark_rgb=gold, h_val=228)
    draw_vothic_line_pil(dc, dh, "dhriyan voth .", (54, 250, S - 54, S // 2 - 36), ink_rgb=ink_v, mark_rgb=gold, h_val=228)

    # Lower half: 28-letter Shumari blade-alphabet
    draw_shumari_line_pil(dc, dh, "suton qappu .", (54, S // 2 + 38, S - 54, S // 2 + 230), blade_rgb=ink_s, thorn_rgb=gold, h_val=226)
    draw_shumari_line_pil(dc, dh, "shubaru shu .", (54, S // 2 + 250, S - 54, S - 48), blade_rgb=ink_s, thorn_rgb=gold, h_val=226)

    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.90


def _paint_drum_vinvolk_shield(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    c = S * 0.5
    brz = (214, 166, 62)
    dc.rectangle([18, 18, S - 18, S - 18], fill=(68, 24, 34), outline=brz, width=16)
    dh.rectangle([18, 18, S - 18, S - 18], outline=222, width=16)
    rr, cy = S * 0.17, S * 0.34
    for k in range(12):
        a = k * TAU / 12.0
        dc.line([(c + math.cos(a) * rr * 0.78, cy + math.sin(a) * rr * 0.78),
                 (c + math.cos(a) * rr * 1.24, cy + math.sin(a) * rr * 1.24)], fill=brz, width=12)
    dc.ellipse([c - rr, cy - rr, c + rr, cy + rr], fill=(38, 36, 38), outline=brz, width=10)
    dia = [(c, cy - rr * 0.7), (c + rr * 0.55, cy), (c, cy + rr * 0.7), (c - rr * 0.55, cy)]
    dc.polygon(dia, fill=(112, 32, 46), outline=brz)
    draw_vothic_line_pil(dc, dh, "dhrum vinvolk .", (56, int(S * 0.62), S - 56, S - 64), ink_rgb=(234, 226, 212), mark_rgb=brz, h_val=226)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.88


def _paint_torus_rinkvolk_marker(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    c = S * 0.5
    moss = (58, 114, 64)
    amber = (214, 148, 42)
    ruby = (176, 46, 62)
    dc.rectangle([18, 18, S - 18, S - 18], fill=(240, 236, 224), outline=moss, width=16)
    dc.rectangle([42, 42, S - 42, S - 42], outline=amber, width=8)
    dh.rectangle([18, 18, S - 18, S - 18], outline=220, width=16)
    rr, cy = S * 0.17, S * 0.34
    dc.ellipse([c - rr * 1.12, cy - rr * 1.12, c + rr * 1.12, cy + rr * 1.12], outline=moss, width=14)
    dc.ellipse([c - rr * 0.68, cy - rr * 0.68, c + rr * 0.68, cy + rr * 0.68], outline=amber, width=10)
    for k in range(8):
        a = k * TAU / 8.0
        bx, by = c + math.cos(a) * rr * 0.90, cy + math.sin(a) * rr * 0.90
        dc.ellipse([bx - 12, by - 12, bx + 12, by + 12], fill=ruby)
        dh.ellipse([bx - 12, by - 12, bx + 12, by + 12], fill=224)
    draw_vothic_line_pil(dc, dh, "torush rinkvolk .", (56, int(S * 0.62), S - 56, S - 64), ink_rgb=(48, 72, 46), mark_rgb=amber, h_val=224)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.86


# ==============================================================================
# 2. 1024x1024 (1K) CULTURAL PBR MATERIALS
# ==============================================================================

def build_trailside_materials() -> Dict[str, PBRMatSpec]:
    return {
        "voth_obsidian": PBRMatSpec("voth_obsidian", "stone.obsidian", tint=(0.14, 0.14, 0.17), keep=0.55, rough_bias=-0.14, metallic=0.0, tile_m=0.85, out_res=1024),
        "voth_basalt": PBRMatSpec("voth_basalt", "stone.basalt.polished", tint=(0.24, 0.24, 0.27), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.95, out_res=1024),
        "voth_porphyry": PBRMatSpec("voth_porphyry", "rock.sandstone.bedded.red", tint=(0.46, 0.15, 0.21), keep=0.45, rough_bias=-0.06, metallic=0.0, tile_m=0.80, out_res=1024),
        "voth_ash_ceramic": PBRMatSpec("voth_ash_ceramic", "ceramic.celadon.crackle", tint=(0.76, 0.74, 0.68), keep=0.48, rough_bias=-0.10, metallic=0.0, tile_m=0.55, out_res=1024),
        "voth_gilt": PBRMatSpec("voth_gilt", "metal.gold.sheet.beaten", tint=(0.92, 0.74, 0.28), keep=0.55, rough_bias=-0.14, metallic=0.94, tile_m=0.55, out_res=1024),
        "voth_bronze": PBRMatSpec("voth_bronze", "metal.bronze.cast", tint=(0.74, 0.54, 0.26), keep=0.55, rough_bias=-0.06, metallic=0.90, tile_m=0.55, out_res=1024),
        "voth_verdigris": PBRMatSpec("voth_verdigris", "metal.bronze.verdigris", tint=(0.26, 0.58, 0.48), keep=0.58, rough_bias=-0.04, metallic=0.82, tile_m=0.55, out_res=1024),
        "voth_walnut": PBRMatSpec("voth_walnut", "wood.mahogany", tint=(0.34, 0.23, 0.16), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.80, out_res=1024),
        "voth_lacquer": PBRMatSpec("voth_lacquer", "wood.lacquer", tint=(0.14, 0.12, 0.13), keep=0.52, rough_bias=-0.16, metallic=0.0, tile_m=0.65, out_res=1024),
        "voth_ember": PBRMatSpec("voth_ember", "ground.mushroom.glow", tint=(0.98, 0.46, 0.14), keep=0.38, rough_bias=0.04, metallic=0.0, tile_m=0.45, out_res=1024, emissive_factor=[1.65, 0.58, 0.14]),
        "shim_blitrit": PBRMatSpec("shim_blitrit", "cloth.velvet.cut", tint=(0.46, 0.14, 0.56), keep=0.35, rough_bias=-0.06, metallic=0.0, tile_m=0.48, out_res=1024),
        "shim_copper": PBRMatSpec("shim_copper", "metal.copper.mantra", tint=(0.82, 0.44, 0.26), keep=0.52, rough_bias=-0.08, metallic=0.90, tile_m=0.55, out_res=1024),
        "almua_salt": PBRMatSpec("almua_salt", "ground.salt", tint=(0.94, 0.92, 0.88), keep=0.58, rough_bias=-0.04, metallic=0.0, tile_m=0.55, out_res=1024),
        "almua_limestone": PBRMatSpec("almua_limestone", "stone.travertine", tint=(0.78, 0.74, 0.66), keep=0.60, rough_bias=0.04, metallic=0.0, tile_m=0.85, out_res=1024),
        "almua_rope": PBRMatSpec("almua_rope", "fibre.rope.twist", tint=(0.72, 0.60, 0.42), keep=0.62, rough_bias=0.06, metallic=0.0, tile_m=0.32, out_res=1024),
        "drum_steel": PBRMatSpec("drum_steel", "metal.plate.riveted.painted", tint=(0.30, 0.31, 0.34), keep=0.52, rough_bias=-0.04, metallic=0.88, tile_m=0.70, out_res=1024),
        "drum_iron": PBRMatSpec("drum_iron", "metal.iron.pitted", tint=(0.22, 0.22, 0.24), keep=0.56, rough_bias=0.04, metallic=0.88, tile_m=0.60, out_res=1024),
        "drum_tyre": PBRMatSpec("drum_tyre", "rubber.tyre", tint=(0.18, 0.18, 0.19), keep=0.62, rough_bias=0.08, metallic=0.0, tile_m=0.55, out_res=1024),
        "torus_white_ceramic": PBRMatSpec("torus_white_ceramic", "ceramic.mask.porcelain", tint=(0.93, 0.91, 0.86), keep=0.52, rough_bias=-0.12, metallic=0.0, tile_m=0.75, out_res=1024),
        "torus_moss": PBRMatSpec("torus_moss", "paving.grassy_cobblestone", tint=(0.36, 0.56, 0.34), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.75, out_res=1024),
        "torus_amber_oak": PBRMatSpec("torus_amber_oak", "wood.carved", tint=(0.74, 0.50, 0.24), keep=0.56, rough_bias=0.0, metallic=0.0, tile_m=0.75, out_res=1024),
        "torus_ruby_fruit": PBRMatSpec("torus_ruby_fruit", "ceramic.glaze", tint=(0.68, 0.16, 0.24), keep=0.40, rough_bias=-0.14, metallic=0.0, tile_m=0.45, out_res=1024),

        # 1K Epigraphy & Heraldry Plaques (0 English!)
        "stele_voth_script": PBRMatSpec("stele_voth_script", "stone.obsidian", tint=(0.16, 0.14, 0.18), keep=0.25, rough_bias=-0.10, metallic=0.12, wrap_repeat=False, out_res=1024, painter=_paint_voth_imperial_stele),
        "stele_driyan_bilingual": PBRMatSpec("stele_driyan_bilingual", "stone.basalt.polished", tint=(0.22, 0.18, 0.20), keep=0.25, rough_bias=-0.08, metallic=0.10, wrap_repeat=False, out_res=1024, painter=_paint_driyan_bilingual_truce),
        "stele_drum_vinvolk": PBRMatSpec("stele_drum_vinvolk", "metal.plate.riveted.painted", tint=(0.34, 0.16, 0.20), keep=0.25, rough_bias=-0.06, metallic=0.45, wrap_repeat=False, out_res=1024, painter=_paint_drum_vinvolk_shield),
        "stele_torus_rinkvolk": PBRMatSpec("stele_torus_rinkvolk", "ceramic.mask.porcelain", tint=(0.90, 0.88, 0.82), keep=0.25, rough_bias=-0.12, metallic=0.0, wrap_repeat=False, out_res=1024, painter=_paint_torus_rinkvolk_marker),
    }


def _zero_min_y(mb: MultiMatMeshBuilder) -> Tuple[float, float, float]:
    pts = np.vstack([np.vstack(v) for v in mb._pos.values()])
    bmin = pts.min(axis=0)
    if abs(float(bmin[1])) > 1e-6:
        dy = -float(bmin[1])
        for m in mb._pos:
            for arr in mb._pos[m]:
                arr[:, 1] += dy
        pts = np.vstack([np.vstack(v) for v in mb._pos.values()])
    bmin, bmax = pts.min(axis=0), pts.max(axis=0)
    span = bmax - bmin
    return float(span[0]), float(span[1]), float(span[2])


# ==============================================================================
# 3. TEN TRAILSIDE SETPIECES
# ==============================================================================

def build_all_10_setpieces(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    roots: List[SceneNodeSpec] = []

    def _pack(name: str, mb: MultiMatMeshBuilder) -> None:
        w, h, d = _zero_min_y(mb)
        roots.append(SceneNodeSpec(name, visual=mb, children=[
            SceneNodeSpec(f"{name}-convcolonly", collider=build_convex_box_collider((w * 0.92, h * 0.94, d * 0.92), y0=0.0)),
        ]))

    # 1. Voth_DiamondCausewayMilestone
    m1 = MultiMatMeshBuilder("Voth_DiamondCausewayMilestone", mats)
    m1.add_box("voth_obsidian", (1.64, 0.20, 1.64), center=(0.0, 0.10, 0.0))
    m1.add_box("voth_porphyry", (1.24, 0.22, 1.24), center=(0.0, 0.31, 0.0))
    m1.add_cylinder("voth_obsidian", 0.44, 0.32, 2.08, n_seg=4, smooth=False, rot=rot_y(math.pi * 0.25), center=(0.0, 1.46, 0.0))
    for sy in (-1, 1):
        m1.add_box("stele_voth_script", (0.48, 0.88, 0.045), center=(0.0, 1.38, sy * 0.29))
    m1.add_box("voth_gilt", (0.58, 0.10, 0.58), center=(0.0, 2.54, 0.0))
    # Crowning 3D gilded Voth Diamond & glowing amber road-lantern
    m1.add_box("voth_gilt", (0.36, 0.36, 0.09), center=(0.0, 2.86, 0.0), rot=rot_z(math.pi * 0.25))
    m1.add_sphere("voth_ember", 0.095, center=(0.0, 2.86, 0.0))
    _pack("Voth_DiamondCausewayMilestone", m1)

    # 2. Voth_RoadsideAncestorUrnShrine
    m2 = MultiMatMeshBuilder("Voth_RoadsideAncestorUrnShrine", mats)
    m2.add_box("voth_basalt", (1.96, 0.18, 1.56), center=(0.0, 0.09, 0.0))
    m2.add_box("voth_porphyry", (1.62, 0.28, 1.22), center=(0.0, 0.32, -0.06))
    m2.add_box("voth_obsidian", (1.44, 1.38, 0.18), center=(0.0, 1.15, -0.54))
    m2.add_box("stele_voth_script", (0.66, 0.62, 0.04), center=(0.0, 1.32, -0.43))
    for sx in (-0.68, 0.68):
        m2.add_cylinder("voth_walnut", 0.075, 0.065, 1.38, n_seg=10, center=(sx, 1.15, 0.38))
    m2.add_cylinder("voth_lacquer", 1.18, 0.18, 0.48, n_seg=4, smooth=False, rot=rot_y(math.pi * 0.25), center=(0.0, 2.08, -0.06))
    m2.add_sphere("voth_gilt", 0.065, center=(0.0, 2.36, -0.06))
    for ux in (-0.36, 0.36):
        m2.add_lathe("voth_ash_ceramic", [(0.0, 0.0), (0.11, 0.0), (0.19, 0.20), (0.14, 0.38), (0.08, 0.46), (0.0, 0.46)],
                     n_seg=14, offset=(ux, 0.46, -0.14))
        m2.add_sphere("voth_gilt", 0.035, center=(ux, 0.94, -0.14))
    m2.add_lathe("voth_bronze", [(0.0, 0.0), (0.14, 0.0), (0.18, 0.12), (0.0, 0.10)], n_seg=12, offset=(0.0, 0.46, 0.24))
    m2.add_sphere("voth_ember", 0.09, center=(0.0, 0.58, 0.24), scale_xyz=(1.0, 0.45, 1.0))
    _pack("Voth_RoadsideAncestorUrnShrine", m2)

    # 3. Shim_BlitritChinampaMooringAndVat
    m3 = MultiMatMeshBuilder("Shim_BlitritChinampaMooringAndVat", mats)
    m3.add_box("voth_basalt", (2.56, 0.22, 1.88), center=(0.0, 0.11, 0.0))
    # Chinampa mooring bollard wrapped in lagoon hawser on -x (-0.86)
    m3.add_cylinder("voth_walnut", 0.16, 0.14, 1.18, n_seg=12, center=(-0.86, 0.81, 0.36))
    m3.add_sphere("shim_copper", 0.17, center=(-0.86, 1.42, 0.36), scale_xyz=(1.0, 0.55, 1.0))
    for ry in (0.56, 0.66, 0.76):
        m3.add_torus("almua_rope", 0.17, 0.032, n_maj=16, n_min=6, offset=(-0.86, ry, 0.36))
    # Copper-rimmed Blitrit purple dye vat + walnut wringing rail with violet skeins on +x (+0.32)
    m3.add_lathe("voth_basalt", [(0.0, 0.0), (0.58, 0.0), (0.62, 0.56), (0.50, 0.56), (0.48, 0.42), (0.0, 0.42)],
                 n_seg=18, offset=(0.34, 0.22, -0.08))
    m3.add_torus("shim_copper", 0.57, 0.032, n_maj=18, n_min=6, offset=(0.34, 0.78, -0.08))
    m3.add_cylinder("shim_blitrit", 0.48, 0.48, 0.04, n_seg=16, center=(0.34, 0.64, -0.08))
    for sx in (-0.28, 0.96):
        m3.add_box("voth_walnut", (0.10, 1.48, 0.12), center=(sx, 0.96, -0.08))
    m3.add_cylinder("voth_walnut", 0.035, 0.035, 1.42, n_seg=10, axis="x", center=(0.34, 1.66, -0.08))
    for kx in (0.08, 0.34, 0.60):
        m3.add_box("shim_blitrit", (0.16, 0.72, 0.05), center=(kx, 1.28, -0.08))
    m3.add_box("stele_voth_script", (0.48, 0.30, 0.04), center=(-0.86, 0.46, -0.48))
    _pack("Shim_BlitritChinampaMooringAndVat", m3)

    # 4. Driyan_SutonQappuBilingualTruceStele (Bilingual 33-letter Vothic + 28-letter Shumari!)
    m4 = MultiMatMeshBuilder("Driyan_SutonQappuBilingualTruceStele", mats)
    m4.add_box("voth_basalt", (2.16, 0.20, 1.48), center=(0.0, 0.10, 0.0))
    m4.add_box("voth_porphyry", (1.76, 0.22, 1.12), center=(0.0, 0.31, 0.0))
    # Split porphyry/basalt treaty monolith + bilingual tablet on both faces + flanking bronze truce-spears
    m4.add_box("voth_basalt", (1.16, 1.08, 0.34), center=(0.0, 0.96, 0.0))
    m4.add_box("voth_porphyry", (1.08, 1.08, 0.32), center=(0.0, 2.04, 0.0))
    m4.add_box("voth_bronze", (1.22, 0.09, 0.38), center=(0.0, 1.50, 0.0))
    for sz in (-0.18, 0.18):
        m4.add_box("stele_driyan_bilingual", (0.88, 1.76, 0.04), center=(0.0, 1.52, sz))
    m4.add_cylinder("voth_gilt", 0.62, 0.08, 0.36, n_seg=4, smooth=False, rot=rot_y(math.pi * 0.25), center=(0.0, 2.76, 0.0))
    for sx in (-0.78, 0.78):
        m4.add_cylinder("voth_bronze", 0.032, 0.026, 2.36, n_seg=10, center=(sx, 1.40, 0.0))
        m4.add_cylinder("voth_gilt", 0.075, 0.005, 0.32, n_seg=4, smooth=False, center=(sx, 2.74, 0.0))
    _pack("Driyan_SutonQappuBilingualTruceStele", m4)

    # 5. Azoth_RunawaySlaveManaclePost
    m5 = MultiMatMeshBuilder("Azoth_RunawaySlaveManaclePost", mats)
    m5.add_box("voth_basalt", (1.68, 0.20, 1.58), center=(0.0, 0.10, 0.0))
    m5.add_cylinder("voth_basalt", 0.28, 0.20, 2.48, n_seg=4, smooth=False, center=(0.0, 1.44, 0.0))
    for by in (0.68, 1.42, 2.16):
        m5.add_box("drum_iron", (0.44, 0.09, 0.44), center=(0.0, by, 0.0))
    m5.add_box("drum_iron", (1.36, 0.11, 0.14), center=(0.0, 2.16, 0.0))
    # Hanging iron manacle chains & wrist/neck collars on left and right arms
    for sx in (-0.54, 0.54):
        m5.add_polyline_tube("drum_iron", [(sx, 2.12, 0.0), (sx * 0.94, 1.62, 0.06), (sx * 0.90, 1.18, 0.02)], 0.020, n_seg=6)
        m5.add_torus("drum_iron", 0.085, 0.020, n_maj=14, n_min=6, rot=rot_x(1.2), offset=(sx * 0.90, 1.10, 0.02))
    m5.add_box("stele_voth_script", (0.44, 0.58, 0.04), center=(0.0, 1.56, 0.24))
    m5.add_cylinder("voth_bronze", 0.22, 0.02, 0.34, n_seg=4, smooth=False, center=(0.0, 2.85, 0.0))
    _pack("Azoth_RunawaySlaveManaclePost", m5)

    # 6. Drum_WreckPalisadeAndTyreWatchpost
    m6 = MultiMatMeshBuilder("Drum_WreckPalisadeAndTyreWatchpost", mats)
    m6.add_box("voth_basalt", (2.88, 0.18, 2.12), center=(0.0, 0.09, 0.0))
    # Salvaged angled steel hull-plate & girder abatis palisade
    for px in (-1.04, -0.52, 0.0, 0.52, 1.04):
        m6.add_box("drum_steel", (0.44, 1.68, 0.07), center=(px, 0.94, 0.48), rot=rot_x(-0.22))
        m6.add_tube_between("drum_iron", (px, 0.18, -0.18), (px, 1.36, 0.42), 0.04, 0.035, n_seg=6)
    # Stacked heavy rubber haul-truck tyres forming lookout parapet on -x (-0.72) + steel drum crow's-nest on +x (+0.66)
    for ty in (0.34, 0.68, 1.02):
        m6.add_torus("drum_tyre", 0.42, 0.16, n_maj=18, n_min=10, offset=(-0.74, ty, -0.32))
    m6.add_cylinder("drum_steel", 0.52, 0.52, 2.24, n_seg=16, center=(0.68, 1.30, -0.28))
    m6.add_torus("drum_iron", 0.54, 0.03, n_maj=16, n_min=6, offset=(0.68, 2.38, -0.28))
    m6.add_box("stele_drum_vinvolk", (0.58, 0.58, 0.045), center=(0.0, 1.06, 0.62), rot=rot_x(-0.22))
    _pack("Drum_WreckPalisadeAndTyreWatchpost", m6)

    # 7. Torus_RingTerraceTitheGranaryMarker (Distinct Rinkvolk ceramic-white, moss & fruitvine boundary stone)
    m7 = MultiMatMeshBuilder("Torus_RingTerraceTitheGranaryMarker", mats)
    m7.add_box("torus_moss", (1.96, 0.22, 1.64), center=(0.0, 0.11, 0.0))
    m7.add_box("torus_white_ceramic", (1.42, 0.24, 1.16), center=(0.0, 0.34, 0.0))
    m7.add_box("torus_white_ceramic", (0.86, 1.28, 0.46), center=(-0.18, 1.10, 0.0))
    m7.add_box("stele_torus_rinkvolk", (0.68, 0.88, 0.04), center=(-0.18, 1.12, 0.25))
    # Sculpted circular white-ceramic Forest-Ring torus halo + ruby fruitvine clusters at crown
    m7.add_torus("torus_white_ceramic", 0.42, 0.068, n_maj=24, n_min=10, axis="z", offset=(-0.18, 2.18, 0.0))
    for k in range(6):
        a = k * TAU / 6.0
        m7.add_sphere("torus_ruby_fruit", 0.055, center=(-0.18 + math.cos(a) * 0.42, 2.18 + math.sin(a) * 0.42, 0.06))
    # Amber-oak bushel measure tub on +x (+0.52)
    m7.add_lathe("torus_amber_oak", [(0.0, 0.0), (0.22, 0.0), (0.25, 0.42), (0.20, 0.44), (0.0, 0.40)],
                 n_seg=14, offset=(0.52, 0.46, 0.12))
    _pack("Torus_RingTerraceTitheGranaryMarker", m7)

    # 8. Nazar_OrdinatorAntiHistorianWarningPylon
    m8 = MultiMatMeshBuilder("Nazar_OrdinatorAntiHistorianWarningPylon", mats)
    m8.add_cylinder("voth_obsidian", 0.96, 0.86, 0.22, n_seg=6, smooth=False, center=(0.0, 0.11, 0.0))
    m8.add_cylinder("voth_obsidian", 0.38, 0.24, 2.68, n_seg=6, smooth=False, center=(0.0, 1.56, 0.0))
    m8.add_cylinder("voth_verdigris", 0.30, 0.04, 0.56, n_seg=6, smooth=False, center=(0.0, 3.18, 0.0))
    m8.add_box("stele_voth_script", (0.48, 0.78, 0.045), center=(0.0, 1.48, 0.34))
    # Cantilevered iron confiscation cage holding seized brass Historian scroll-cylinders + glowing ward lantern
    m8.add_box("drum_iron", (0.72, 0.09, 0.10), center=(0.48, 2.46, 0.0))
    m8.add_cylinder("drum_iron", 0.20, 0.20, 0.48, n_seg=8, smooth=False, center=(0.74, 2.02, 0.0))
    m8.add_cylinder("voth_gilt", 0.08, 0.08, 0.34, n_seg=10, rot=rot_z(0.3), center=(0.74, 2.00, 0.0))
    m8.add_sphere("voth_ember", 0.11, center=(-0.46, 2.38, 0.0))
    m8.add_box("drum_iron", (0.42, 0.08, 0.08), center=(-0.34, 2.52, 0.0))
    _pack("Nazar_OrdinatorAntiHistorianWarningPylon", m8)

    # 9. Almua_DipLagoonSaltPanWindlass
    m9 = MultiMatMeshBuilder("Almua_DipLagoonSaltPanWindlass", mats)
    m9.add_box("almua_limestone", (2.64, 0.20, 2.04), center=(0.0, 0.10, 0.0))
    # Evaporite salt-pan bund & white crystallised salt mound on +x (+0.62)
    m9.add_box("almua_salt", (1.96, 0.08, 1.44), center=(-0.14, 0.24, 0.0))
    m9.add_lathe("almua_salt", [(0.0, 0.0), (0.44, 0.0), (0.28, 0.36), (0.08, 0.56), (0.0, 0.58)],
                 n_seg=14, offset=(0.74, 0.20, 0.28))
    # Walnut A-frame brine windlass & rope barrel over pan (-0.36)
    for sx in (-0.96, 0.24):
        m9.add_tube_between("voth_walnut", (sx, 0.20, -0.58), (sx, 1.68, 0.0), 0.06, 0.05, n_seg=8)
        m9.add_tube_between("voth_walnut", (sx, 0.20, 0.58), (sx, 1.68, 0.0), 0.06, 0.05, n_seg=8)
    m9.add_cylinder("voth_walnut", 0.12, 0.12, 1.42, n_seg=12, axis="x", center=(-0.36, 1.62, 0.0))
    for rx in (-0.48, -0.36, -0.24):
        m9.add_torus("almua_rope", 0.135, 0.024, n_maj=14, n_min=6, axis="x", offset=(rx, 1.62, 0.0))
    m9.add_tube_between("almua_rope", (-0.36, 1.56, 0.0), (-0.36, 0.78, 0.0), 0.016, 0.016, n_seg=6)
    m9.add_lathe("voth_walnut", [(0.0, 0.0), (0.16, 0.0), (0.19, 0.32), (0.0, 0.30)], n_seg=12, offset=(-0.36, 0.48, 0.0))
    m9.add_box("stele_voth_script", (0.44, 0.32, 0.04), center=(0.74, 0.44, -0.58))
    _pack("Almua_DipLagoonSaltPanWindlass", m9)

    # 10. Zeydanin_FourLayerHarbourBoundaryStone
    m10 = MultiMatMeshBuilder("Zeydanin_FourLayerHarbourBoundaryStone", mats)
    # Distinct 4-Layer stratified harbour stele: 1=basalt quay, 2=limestone store, 3=porphyry canton, 4=gilt admiralty crown
    m10.add_box("voth_basalt", (1.84, 0.46, 1.48), center=(0.0, 0.23, 0.0))
    m10.add_box("almua_limestone", (1.48, 0.52, 1.16), center=(0.0, 0.72, 0.0))
    m10.add_box("voth_porphyry", (1.16, 0.56, 0.88), center=(0.0, 1.26, 0.0))
    m10.add_box("torus_white_ceramic", (0.86, 0.54, 0.64), center=(0.0, 1.81, 0.0))
    m10.add_box("voth_gilt", (0.94, 0.10, 0.72), center=(0.0, 2.13, 0.0))
    m10.add_box("voth_gilt", (0.42, 0.42, 0.10), center=(0.0, 2.48, 0.0), rot=rot_z(math.pi * 0.25))
    for sz in (-0.46, 0.46):
        m10.add_box("stele_voth_script", (0.64, 0.46, 0.04), center=(0.0, 1.26, sz))
    _pack("Zeydanin_FourLayerHarbourBoundaryStone", m10)

    return roots


def main() -> None:
    print("=== Building 10 Vothic & Shumari 1K-PBR Trailside Setpieces ===")
    OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    mats = build_trailside_materials()
    roots = build_all_10_setpieces(mats)
    assert len(roots) == 10

    tris, nbytes, stats = export_pbr_setpieces_glb(
        OUT_GLB, "voth_sw_trailside_kit", roots, mats, "build_voth_trailside.py"
    )
    assert_glb_100pct_pbr(OUT_GLB)
    for idx, (rname, rtris, bmin, bmax) in enumerate(stats, 1):
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]} != 0"
        print(f"  [{idx:2d}/10] {rname:<44} | {rtris:5d} tris | {span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f}")
    print(f"[OK] Exported {OUT_GLB.name}: {len(roots)} roots, {tris} tris, {nbytes / 1024.0:.1f} KB (100% 3-map 1K PBR)!")


if __name__ == "__main__":
    main()
