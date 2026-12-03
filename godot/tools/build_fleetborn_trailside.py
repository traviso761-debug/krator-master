#!/usr/bin/env python3
"""
godot/tools/build_fleetborn_trailside.py
Deterministic 100%-1K-PBR Multi-Root Procedural Builder for 8 Shoal, Trench & Sacrificial-Shore
Trailside Setpieces for Deep-Ward (`qDīp-cWād`, px [148, 492]) and The Fleet-Born (`cFlīt-qBōn`):

  1. DW_CyclopeanNephriteMooringRing      (cyclopean serpentinite & sawn green-nephrite shore mooring ring + paktong chain)
  2. DW_ProuTorreWaveSplitterBeacon       (knife-prowed columnar-basalt Prou-Torre wave-splitter & frost-coral storm beacon)
  3. DW_SubmergedHydrophoneBuoy           (260 Hz ceramic/nephrite Ghost-Tsunami trench-lip hydrophone watch buoy)
  4. DW_DriftwoodHarvestBoom              (megatsunami Araucaria/cypress driftwood-trapping boom & paktong chain-dogs)
  5. DW_TealcoppiceCoppiceBoundaryPost    (laterite & serpentinite rotational tealcoppice nickel-phytomining boundary post)
  6. DW_UnshackledBrokenChainMarker       (Exile = Unshackling: severed open paktong ark-shackle & whalebone taboo cairn)
  7. DW_DoubleDarkTideGaugePillar         (nephrite & paktong-ringed Neap/Mean/Spring/Double-Dark syzygy tide-gauge pillar)
  8. FB_FarportQuarantineBoomBuoy         (Farport outer sea-boom & Copper Tarn contactless dumb-barter sheerleg buoy)

HARD CULTURAL & TECHNICAL INVARIANTS:
  - 0% FERROUS IRON / STEEL (100% silvery paktong Cu-Ni-Zn, wave-scale paktong, bronze, sawn green nephrite, columnar basalt, serpentinite, laterite, whalebone, catechu, sève-bleue, sea-byssus, frost-coral).
  - 0% ENGLISH PROSE ON PLAQUES: Knotted catechu/paktong/bone token boards & Farport outer-boom click `sã-ma` marks!
  - `min_y == 0.0000`, `*-convcolonly` colliders, and `assert_glb_100pct_pbr()`.

Outputs to: `godot/data/props/fleetborn_drownlands_trailside_kit.glb`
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
from _eternian_script_svg import draw_eternian_board_pil

OUT_GLB = REPO_ROOT / "godot" / "data" / "props" / "fleetborn_drownlands_trailside_kit.glb"


# ==============================================================================
# 1. 1K KNOTTED TOKEN BOARD & FARPORT BOOM CLICK-MARK PLAQUE PAINTERS (0% ENGLISH)
# ==============================================================================

def _make_knot_token_painter(
    bg_rgb: Tuple[int, int, int],
    rim_rgb: Tuple[int, int, int],
    cord_rgb: Tuple[int, int, int],
    jade_rgb: Tuple[int, int, int],
    byssus_rgb: Tuple[int, int, int],
    n_cords: int = 6,
    broken_ring: bool = False,
):
    def _paint(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        S = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        hm = Image.new("L", (S, S), 128)
        dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)

        dc.rectangle([18, 18, S - 18, S - 18], fill=bg_rgb, outline=rim_rgb, width=22)
        dc.rectangle([48, 48, S - 48, S - 48], outline=byssus_rgb, width=8)
        dh.rectangle([18, 18, S - 18, S - 18], outline=226, width=22)

        cy = int(S * 0.22)
        rr = int(S * 0.075)
        if broken_ring:
            # Unshackled exile mark: severed open paktong chain-link!
            dc.arc([S // 2 - rr * 2, cy - rr, S // 2 + rr * 2, cy + rr], 35, 325, fill=rim_rgb, width=18)
            dh.arc([S // 2 - rr * 2, cy - rr, S // 2 + rr * 2, cy + rr], 35, 325, fill=234, width=18)
            dc.line([(S // 2 + int(rr * 1.2), cy - rr), (S // 2 + int(rr * 2.3), cy + rr)], fill=cord_rgb, width=14)
        else:
            for k in (-1, 0, 1):
                cx = S // 2 + int(k * rr * 1.32)
                col = jade_rgb if k == 0 else rim_rgb
                dc.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=col, width=14)
                dh.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=232, width=14)

        y0 = cy + rr + 24
        slot = (S - 196) / max(1, n_cords)
        for i in range(n_cords):
            cx = int(98 + (i + 0.5) * slot)
            y1 = S - 88 - ((i * 3) % 3) * 44
            dc.line([(cx, y0), (cx, y1)], fill=byssus_rgb if (i % 3 == 1) else cord_rgb, width=12)
            dh.line([(cx, y0), (cx, y1)], fill=212, width=12)
            for j in range(1, 4):
                ky = int(y0 + (y1 - y0) * (j / 3.7))
                dc.ellipse([cx - 18, ky - 18, cx + 18, ky + 18],
                           fill=jade_rgb if (i + j) % 2 == 0 else (234, 228, 214), outline=rim_rgb, width=5)
                dh.ellipse([cx - 18, ky - 18, cx + 18, ky + 18], fill=228)

        alb[:] = np.asarray(im, np.float32) / 255.0
        h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.86
    return _paint


def _paint_farport_click_boom_board(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
    """Farport outer quarantine boom bilingual contact plaque: top interlocked 3-ring cFlīt-qBōn seal +
    Farside click `sã-ma` (`office:market` + `~cqa`) — 0 English, 0 closed-eye medallion on pelagic float!"""
    S = alb.shape[0]
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    hm = Image.new("L", (S, S), 128)
    dc, dh = ImageDraw.Draw(im), ImageDraw.Draw(hm)
    bg = (34, 54, 68)
    paktong = (224, 232, 236)
    jade = (46, 152, 108)
    catechu = (176, 56, 40)
    dc.rectangle([18, 18, S - 18, S - 18], fill=bg, outline=paktong, width=22)
    dc.rectangle([48, 48, S - 48, S - 48], outline=catechu, width=8)
    dh.rectangle([18, 18, S - 18, S - 18], outline=226, width=22)
    rr = int(S * 0.072)
    cy = int(S * 0.22)
    for k in (-1, 0, 1):
        cx = S // 2 + int(k * rr * 1.32)
        dc.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=jade if k == 0 else paktong, width=14)
        dh.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=232, width=14)
    draw_eternian_board_pil(dc, dh, ["office:market", "~cqa"], (80, int(S * 0.38), S - 80, S - 84),
                            direction="h", scheme="shop", h_val=226, fill_bg=False)
    alb[:] = np.asarray(im, np.float32) / 255.0
    h[:] += (np.asarray(hm, np.float32) / 255.0 - 0.5) * 0.86


# ==============================================================================
# 2. 1024x1024 (1K) CULTURAL PBR MATERIALS
# ==============================================================================

def build_trailside_materials() -> Dict[str, PBRMatSpec]:
    return {
        "fb_paktong": PBRMatSpec("fb_paktong", "metal.paktong.brushed", tint=(0.83, 0.87, 0.89), keep=0.55, rough_bias=-0.10, metallic=0.92, tile_m=0.55, out_res=1024),
        "fb_paktong_dark": PBRMatSpec("fb_paktong_dark", "metal.paktong.brushed", tint=(0.54, 0.59, 0.62), keep=0.52, rough_bias=0.02, metallic=0.88, tile_m=0.55, out_res=1024),
        "fb_wave_scale": PBRMatSpec("fb_wave_scale", "patterns/fleet-born/paktong-wave-scale", tint=(0.80, 0.85, 0.87), keep=0.62, rough_bias=-0.06, metallic=0.88, tile_m=0.45, out_res=1024),
        "fb_nephrite": PBRMatSpec("fb_nephrite", "stone.nephrite", tint=(0.16, 0.48, 0.34), keep=0.56, rough_bias=-0.14, metallic=0.0, tile_m=0.55, out_res=1024),
        "fb_nephrite_pale": PBRMatSpec("fb_nephrite_pale", "stone.nephrite", tint=(0.30, 0.64, 0.48), keep=0.52, rough_bias=-0.12, metallic=0.0, tile_m=0.50, out_res=1024),
        "dw_serpentinite": PBRMatSpec("dw_serpentinite", "rock.serpentinite", tint=(0.23, 0.35, 0.28), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.85, out_res=1024),
        "dw_columnar_basalt": PBRMatSpec("dw_columnar_basalt", "rock.columnar", tint=(0.24, 0.26, 0.29), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.85, out_res=1024),
        "dw_laterite": PBRMatSpec("dw_laterite", "rock.laterite", tint=(0.62, 0.29, 0.18), keep=0.58, rough_bias=0.06, metallic=0.0, tile_m=0.75, out_res=1024),
        "dw_pumice": PBRMatSpec("dw_pumice", "stone.pumice", tint=(0.76, 0.73, 0.68), keep=0.55, rough_bias=0.08, metallic=0.0, tile_m=0.65, out_res=1024),
        "dw_teal_bark": PBRMatSpec("dw_teal_bark", "bark.bamboo.jade", tint=(0.24, 0.56, 0.48), keep=0.52, rough_bias=0.04, metallic=0.0, tile_m=0.55, out_res=1024),
        "fb_drift_teak": PBRMatSpec("fb_drift_teak", "wood.reclaimed", tint=(0.46, 0.34, 0.24), keep=0.58, rough_bias=0.04, metallic=0.0, tile_m=0.80, out_res=1024),
        "fb_red_cypress": PBRMatSpec("fb_red_cypress", "wood.carved.reddish", tint=(0.55, 0.28, 0.20), keep=0.58, rough_bias=0.02, metallic=0.0, tile_m=0.75, out_res=1024),
        "fb_tar_timber": PBRMatSpec("fb_tar_timber", "wood.tarred", tint=(0.26, 0.20, 0.16), keep=0.56, rough_bias=0.04, metallic=0.0, tile_m=0.75, out_res=1024),
        "fb_whalebone": PBRMatSpec("fb_whalebone", "bone.ivory", tint=(0.91, 0.88, 0.82), keep=0.54, rough_bias=-0.04, metallic=0.0, tile_m=0.55, out_res=1024),
        "fb_nacre": PBRMatSpec("fb_nacre", "ceramic.mask.porcelain", tint=(0.95, 0.93, 0.90), keep=0.45, rough_bias=-0.16, metallic=0.15, tile_m=0.45, out_res=1024),
        "fb_catechu": PBRMatSpec("fb_catechu", "patterns/fleet-born/catechu-three-ring-border", tint=(0.64, 0.22, 0.16), keep=0.68, rough_bias=0.04, metallic=0.0, tile_m=0.65, out_res=1024),
        "fb_signal_flag": PBRMatSpec("fb_signal_flag", "patterns/fleet-born/signal-flag-patchwork", tint=(0.84, 0.48, 0.20), keep=0.72, rough_bias=0.04, metallic=0.0, tile_m=0.70, out_res=1024),
        "fb_sea_byssus": PBRMatSpec("fb_sea_byssus", "cloth.silk.golden_cable", tint=(0.86, 0.68, 0.26), keep=0.62, rough_bias=-0.10, metallic=0.12, tile_m=0.42, out_res=1024),
        "fb_coir_rope": PBRMatSpec("fb_coir_rope", "fibre.rope.twist", tint=(0.72, 0.59, 0.38), keep=0.62, rough_bias=0.06, metallic=0.0, tile_m=0.32, out_res=1024),
        "fb_frost_coral_glow": PBRMatSpec("fb_frost_coral_glow", "stone.coral", tint=(0.38, 0.94, 0.90), keep=0.32, rough_bias=-0.16, metallic=0.0, tile_m=0.42, out_res=1024, emissive_factor=[0.48, 1.55, 1.48]),

        # Dedicated 1K Stele & Token Plaques (`wrap_repeat=False`)
        "stele_dw_mooring": PBRMatSpec(
            "stele_dw_mooring", "stone.nephrite", tint=(0.18, 0.44, 0.32), keep=0.26, rough_bias=-0.06, wrap_repeat=False, out_res=1024,
            painter=_make_knot_token_painter((26, 56, 42), (224, 232, 236), (172, 56, 40), (72, 188, 138), (226, 180, 72), n_cords=6),
        ),
        "stele_dw_coppice": PBRMatSpec(
            "stele_dw_coppice", "rock.laterite", tint=(0.56, 0.28, 0.18), keep=0.28, rough_bias=0.04, wrap_repeat=False, out_res=1024,
            painter=_make_knot_token_painter((68, 34, 24), (218, 226, 230), (54, 168, 146), (72, 196, 158), (226, 180, 72), n_cords=5),
        ),
        "stele_dw_unshackled": PBRMatSpec(
            "stele_dw_unshackled", "stone.basalt.polished", tint=(0.24, 0.26, 0.30), keep=0.26, rough_bias=0.04, wrap_repeat=False, out_res=1024,
            painter=_make_knot_token_painter((34, 38, 44), (218, 224, 228), (182, 52, 38), (96, 112, 118), (196, 158, 72), n_cords=4, broken_ring=True),
        ),
        "stele_fb_farport_boom": PBRMatSpec(
            "stele_fb_farport_boom", "metal.paktong.brushed", tint=(0.76, 0.80, 0.84), keep=0.25, rough_bias=-0.04, metallic=0.45, wrap_repeat=False, out_res=1024,
            painter=_paint_farport_click_boom_board,
        ),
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
# 3. EIGHT DROWNLANDS & FLEET-BORN TRAILSIDE SETPIECES
# ==============================================================================

def build_all_8_setpieces(mats: Dict[str, PBRMatSpec]) -> List[SceneNodeSpec]:
    roots: List[SceneNodeSpec] = []

    def _pack(name: str, mb: MultiMatMeshBuilder) -> None:
        w, h, d = _zero_min_y(mb)
        roots.append(SceneNodeSpec(name, visual=mb, children=[
            SceneNodeSpec(f"{name}-convcolonly", collider=build_convex_box_collider((w * 0.92, h * 0.94, d * 0.92), y0=0.0)),
        ]))

    # 1. DW_CyclopeanNephriteMooringRing
    m1 = MultiMatMeshBuilder("DW_CyclopeanNephriteMooringRing", mats)
    m1.add_box("dw_serpentinite", (2.68, 0.26, 2.24), center=(0.0, 0.13, 0.0))
    m1.add_rock_boulder("dw_serpentinite", (1.06, 0.56, 0.92), base_y=0.12, cx=-0.42, cz=-0.16, seed=811)
    # Cyclopean sawn green-nephrite pierced mooring monolith + massive paktong & nephrite warp-chain links
    m1.add_box("fb_nephrite", (1.24, 1.56, 0.68), center=(0.18, 1.04, -0.08))
    m1.add_torus("fb_nephrite_pale", 0.44, 0.14, n_maj=20, n_min=10, axis="z", offset=(0.18, 1.92, -0.08))
    for k in range(4):
        m1.add_torus("fb_paktong" if k % 2 == 0 else "fb_nephrite", 0.22, 0.052, n_maj=16, n_min=8,
                     axis="x" if k % 2 == 1 else "z", offset=(0.18, 1.54 - k * 0.30, 0.28 + k * 0.18))
    m1.add_box("stele_dw_mooring", (0.68, 0.54, 0.045), center=(0.18, 0.96, -0.44))
    m1.add_torus("fb_coir_rope", 0.28, 0.062, n_maj=16, n_min=8, offset=(-0.78, 0.32, 0.54))
    _pack("DW_CyclopeanNephriteMooringRing", m1)

    # 2. DW_ProuTorreWaveSplitterBeacon
    m2 = MultiMatMeshBuilder("DW_ProuTorreWaveSplitterBeacon", mats)
    m2.add_box("dw_serpentinite", (2.56, 0.22, 2.88), center=(0.0, 0.11, 0.0))
    # Knife-prowed columnar-basalt inundation tower (+z tsunami cutwater wedge!)
    m2.add_cylinder("dw_columnar_basalt", 0.88, 0.68, 2.54, n_seg=6, smooth=False, center=(0.0, 1.49, -0.24))
    m2.add_cylinder("dw_columnar_basalt", 0.72, 0.52, 2.48, n_seg=3, smooth=False, rot=rot_y(math.pi), center=(0.0, 1.46, 0.44))
    # Elevated dogged watertight paktong refuge hatch + frost-coral storm beacon cage
    m2.add_cylinder("fb_wave_scale", 0.32, 0.32, 0.09, n_seg=16, axis="z", center=(0.0, 1.88, -0.92))
    m2.add_torus("fb_paktong", 0.24, 0.032, n_maj=14, n_min=6, axis="z", offset=(0.0, 1.88, -0.98))
    m2.add_cylinder("fb_paktong", 0.56, 0.62, 0.14, n_seg=8, smooth=False, center=(0.0, 2.83, -0.14))
    m2.add_annulus("fb_paktong", 0.28, 0.36, 2.90, 3.42, n_seg=12, axis="y")
    m2.add_sphere("fb_frost_coral_glow", 0.22, center=(0.0, 3.16, -0.14))
    m2.add_cylinder("fb_paktong", 0.42, 0.06, 0.26, n_seg=12, center=(0.0, 3.55, -0.14))
    m2.add_box("fb_signal_flag", (0.52, 0.34, 0.032), center=(0.30, 3.84, -0.14))
    m2.add_cylinder("fb_paktong_dark", 0.025, 0.020, 0.72, n_seg=8, center=(0.0, 3.82, -0.14))
    _pack("DW_ProuTorreWaveSplitterBeacon", m2)

    # 3. DW_SubmergedHydrophoneBuoy
    m3 = MultiMatMeshBuilder("DW_SubmergedHydrophoneBuoy", mats)
    # Paktong-hooped red-cypress & pumice catamaran float base + 260 Hz ceramic/nephrite hydrophone bell
    for sx in (-0.64, 0.64):
        m3.add_cylinder("fb_red_cypress", 0.24, 0.20, 2.18, n_seg=14, axis="z", center=(sx, 0.24, 0.0))
        for sz in (-0.62, 0.62):
            m3.add_torus("fb_paktong", 0.24, 0.024, n_maj=14, n_min=6, axis="z", offset=(sx, 0.24, sz))
    m3.add_box("fb_drift_teak", (1.68, 0.12, 1.16), center=(0.0, 0.48, 0.0))
    m3.add_lathe("fb_nephrite", [
        (0.0, 0.0), (0.34, 0.0), (0.38, 0.34), (0.22, 0.62), (0.0, 0.62)
    ], n_seg=16, offset=(0.0, 0.54, 0.0))
    # Tripod paktong mast, acoustic horn, frost-coral day/night beacon & storm-semaphore diamond
    for k in range(3):
        a = k * TAU / 3.0
        m3.add_tube_between("fb_paktong", (math.cos(a) * 0.48, 0.54, math.sin(a) * 0.44), (0.0, 2.38, 0.0), 0.032, 0.024, n_seg=8)
    m3.add_lathe("fb_paktong", [(0.05, 0.0), (0.14, 0.16), (0.28, 0.30), (0.25, 0.30), (0.06, 0.04)],
                 n_seg=16, offset=(0.0, 1.72, 0.08), rot=rot_x(math.pi * 0.44))
    m3.add_box("fb_signal_flag", (0.48, 0.48, 0.04), center=(0.0, 2.68, 0.0), rot=rot_z(math.pi * 0.25))
    m3.add_sphere("fb_frost_coral_glow", 0.12, center=(0.0, 3.08, 0.0))
    _pack("DW_SubmergedHydrophoneBuoy", m3)

    # 4. DW_DriftwoodHarvestBoom
    m4 = MultiMatMeshBuilder("DW_DriftwoodHarvestBoom", mats)
    m4.add_box("dw_serpentinite", (3.12, 0.20, 2.08), center=(0.0, 0.10, 0.0))
    # Tarred timber sheer-crib & paktong chain-dogs trapping massive megatsunami Araucaria/cypress drift-spars
    for sx in (-1.08, 1.08):
        m4.add_box("fb_tar_timber", (0.36, 1.38, 0.42), center=(sx, 0.79, -0.32))
        m4.add_cylinder("fb_paktong", 0.18, 0.18, 0.12, n_seg=12, center=(sx, 1.54, -0.32))
    m4.add_cylinder("fb_red_cypress", 0.26, 0.22, 2.96, n_seg=14, axis="x", center=(0.0, 0.48, 0.26))
    m4.add_cylinder("fb_drift_teak", 0.22, 0.19, 2.78, n_seg=12, axis="x", center=(0.06, 0.86, 0.12), rot=rot_y(0.08))
    for cx_d in (-0.72, 0.0, 0.72):
        m4.add_torus("fb_paktong", 0.28, 0.032, n_maj=16, n_min=8, axis="x", offset=(cx_d, 0.86, 0.12))
        m4.add_tube_between("fb_paktong_dark", (cx_d, 1.08, 0.06), (cx_d * 1.2, 1.38, -0.28), 0.024, 0.024, n_seg=8)
    m4.add_box("stele_dw_mooring", (0.58, 0.42, 0.042), center=(-1.08, 1.04, -0.08))
    _pack("DW_DriftwoodHarvestBoom", m4)

    # 5. DW_TealcoppiceCoppiceBoundaryPost
    m5 = MultiMatMeshBuilder("DW_TealcoppiceCoppiceBoundaryPost", mats)
    m5.add_box("dw_laterite", (1.96, 0.22, 1.64), center=(0.0, 0.11, 0.0))
    m5.add_rock_boulder("dw_serpentinite", (0.78, 0.46, 0.68), base_y=0.14, cx=-0.46, cz=0.12, seed=823)
    # Hexagonal serpentinite boundary shaft + 5 paktong coppice-rotation collars + bundled tealcoppice stems
    m5.add_cylinder("dw_serpentinite", 0.24, 0.18, 2.28, n_seg=6, smooth=False, center=(0.16, 1.36, -0.06))
    for cy_r in (0.78, 1.14, 1.50, 1.86, 2.22):
        m5.add_torus("fb_paktong", 0.23, 0.026, n_maj=14, n_min=6, axis="y", offset=(0.16, cy_r, -0.06))
    m5.add_sphere("dw_teal_bark", 0.22, center=(0.16, 2.64, -0.06), scale_xyz=(0.9, 1.2, 0.9))
    for bx in (-0.62, -0.44, -0.28):
        m5.add_polyline_tube("dw_teal_bark", [(bx, 0.22, -0.28), (bx + 0.04, 0.92, -0.22), (bx - 0.03, 1.54, -0.18)], 0.042, n_seg=8)
    m5.add_box("stele_dw_coppice", (0.56, 0.48, 0.045), center=(0.16, 1.02, 0.20))
    _pack("DW_TealcoppiceCoppiceBoundaryPost", m5)

    # 6. DW_UnshackledBrokenChainMarker
    m6 = MultiMatMeshBuilder("DW_UnshackledBrokenChainMarker", mats)
    m6.add_box("dw_serpentinite", (2.36, 0.22, 1.84), center=(0.0, 0.11, 0.0))
    m6.add_rock_boulder("dw_columnar_basalt", (0.94, 0.68, 0.78), base_y=0.14, cx=0.0, cz=-0.12, seed=839)
    # Crossed bleached whale-jawbone arch + giant SEVERED OPEN paktong ark-ward shackle!
    for sx in (-1.0, 1.0):
        m6.add_polyline_tube("fb_whalebone", [
            (sx * 0.88, 0.22, 0.08), (sx * 0.66, 1.48, 0.04), (sx * 0.14, 2.52, 0.0)
        ], radius=0.068, n_seg=10)
    m6.add_torus("fb_paktong", 0.38, 0.062, n_maj=18, n_min=8, arc0=0.45, arc1=TAU - 0.45, axis="z", offset=(0.0, 1.78, 0.12))
    m6.add_box("stele_dw_unshackled", (0.62, 0.52, 0.045), center=(0.0, 0.86, 0.34))
    _pack("DW_UnshackledBrokenChainMarker", m6)

    # 7. DW_DoubleDarkTideGaugePillar
    m7 = MultiMatMeshBuilder("DW_DoubleDarkTideGaugePillar", mats)
    m7.add_box("dw_serpentinite", (2.12, 0.24, 2.12), center=(0.0, 0.12, 0.0))
    m7.add_cylinder("fb_nephrite", 0.68, 0.56, 0.34, n_seg=8, smooth=False, center=(0.0, 0.41, 0.0))
    # Tall octagonal nephrite & red-cypress tide-gauge shaft w/ 4 calibrated gleaming paktong datum collars!
    m7.add_cylinder("fb_red_cypress", 0.22, 0.18, 2.68, n_seg=8, smooth=False, center=(0.0, 1.92, 0.0))
    for ym, rw in [(1.06, 0.028), (1.62, 0.034), (2.18, 0.040), (2.74, 0.052)]:
        m7.add_torus("fb_paktong", 0.24, rw, n_maj=16, n_min=8, axis="y", offset=(0.0, ym, 0.0))
    # Double-Dark / Double-Full twin-moon syzygy finial at y = 3.52 m
    m7.add_torus("fb_paktong", 0.30, 0.030, n_maj=20, n_min=8, axis="z", offset=(0.0, 3.56, 0.0))
    m7.add_sphere("dw_columnar_basalt", 0.095, center=(-0.11, 3.56, 0.0))
    m7.add_sphere("fb_nacre", 0.095, center=(0.11, 3.56, 0.0))
    m7.add_box("stele_dw_mooring", (0.56, 0.44, 0.045), center=(0.0, 0.72, 0.58))
    _pack("DW_DoubleDarkTideGaugePillar", m7)

    # 8. FB_FarportQuarantineBoomBuoy
    m8 = MultiMatMeshBuilder("FB_FarportQuarantineBoomBuoy", mats)
    # Paktong-sheathed twin-pontoon dumb-barter lighter buoy + contactless cargo-swap sheerlegs
    for sx in (-0.82, 0.82):
        m8.add_cylinder("fb_wave_scale", 0.28, 0.24, 2.68, n_seg=16, axis="z", center=(sx, 0.28, 0.0))
    m8.add_box("fb_drift_teak", (2.18, 0.14, 1.76), center=(0.0, 0.58, 0.0))
    for sx in (-0.74, 0.74):
        m8.add_tube_between("fb_red_cypress", (sx, 0.64, -0.48), (0.0, 2.86, 0.56), 0.058, 0.044, n_seg=10)
    m8.add_tube_between("fb_paktong", (0.0, 0.64, -0.76), (0.0, 2.86, 0.56), 0.042, 0.034, n_seg=8)
    m8.add_tube_between("fb_coir_rope", (0.0, 2.82, 0.56), (0.0, 1.54, 0.56), 0.018, 0.018, n_seg=8)
    m8.add_torus("fb_paktong", 0.14, 0.030, n_maj=14, n_min=6, axis="z", offset=(0.0, 1.40, 0.56))
    # Catechu three-ring & golden sea-byssus quarantine flag + Farport click `sã-ma` board
    m8.add_cylinder("fb_paktong", 0.032, 0.026, 2.44, n_seg=10, center=(-0.78, 1.86, -0.58))
    m8.add_box("fb_catechu", (0.64, 0.44, 0.036), center=(-0.44, 2.78, -0.58))
    m8.add_box("fb_sea_byssus", (0.66, 0.08, 0.042), center=(-0.44, 2.54, -0.58))
    m8.add_box("stele_fb_farport_boom", (0.68, 0.52, 0.045), center=(0.56, 1.02, -0.58))
    _pack("FB_FarportQuarantineBoomBuoy", m8)

    return roots


def main() -> None:
    print("=== Building 8 Fleet-Born & Drownlands 1K-PBR Trailside Setpieces ===")
    OUT_GLB.parent.mkdir(parents=True, exist_ok=True)
    mats = build_trailside_materials()
    roots = build_all_8_setpieces(mats)
    assert len(roots) == 8

    tris, nbytes, stats = export_pbr_setpieces_glb(
        OUT_GLB, "fleetborn_drownlands_trailside_kit", roots, mats, "build_fleetborn_trailside.py"
    )
    assert_glb_100pct_pbr(OUT_GLB)
    for idx, (rname, rtris, bmin, bmax) in enumerate(stats, 1):
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]} != 0"
        print(f"  [{idx:2d}/8] {rname:<42} | {rtris:5d} tris | {span[0]:.2f}x{span[2]:.2f}x{span[1]:.2f} m | min_y={bmin[1]:+.4f}")
    print(f"[OK] Exported {OUT_GLB.name}: {len(roots)} roots, {tris} tris, {nbytes / 1024.0:.1f} KB (100% 3-map 1K PBR)!")


if __name__ == "__main__":
    main()
