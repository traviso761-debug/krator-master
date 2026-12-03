#!/usr/bin/env python3
"""
godot/tools/build_fleetborn_vessels_and_fauna.py
Deterministic 100%-3-Map-1K-PBR Procedural Builder for Lane FB3 (0 paid Meshy calls, 0% ferrous iron/steel,
0 untextured primitives, Lengyel TANGENTs):

  1. 5 Net-New Specialist Fleet-Born & Shore-Kin Hulls (`godot/data/vehicles/fleetborn_deep_ward_vessels.glb`):
     - `arkBellScow`      (11.5 x 6.8 x 8.4 m twin-pontoon caustic-vent salvage scow straddling a central
                           cast-paktong & rock-crystal open-bottom diving bell on an A-frame capstan,
                           catechu-three-ring-border awning, frost-coral baskets)
     - `arkHydroSkiff`    (9.4 x 4.6 x 6.8 m, draft = 0.55 m wave-piercing single-outrigger proa w/ bow-well
                           260 Hz ceramic/nephrite hydrophone-jar winch & twin signal-flag-patchwork masts)
     - `arkCisternHulk`   (24.0 x 10.6 x 11.2 m butterfly-awning monsoon rainwater-catchment cistern &
                           floating scurvygrass / edible-kelp garden mother-barge w/ paktong spigots)
     - `arkBarterLighter` (12.8 x 4.4 x 5.2 m, draft = 0.75 m double-ended paktong-sheathed Farport-boom &
                           Copper-Tarn contactless dumb-barter lighter w/ long cargo sheerlegs)
     - `skByssusProa`     (7.6 x 3.2 x 5.4 m, draft = 0.45 m Shore-Kin pandan-lugger outrigger canoe w/
                           golden sea-byssus net-rack)

  2. 2 Rigged Pelagic Species (`godot/data/vehicles/fleetborn_pelagic_fauna_rigged.glb`):
     - `fb_click_porpoise`        (Sounder-Hound Dolphin, 2.4 m, sacred echolocating dive-kin w/ acoustic
                                   melon dome, sleek countershaded slate-indigo/pearl hide, dorsal fin,
                                   horizontal flukes, rough = 0.04 3D glossy gaze eyes)
     - `fb_drownlands_trench_ray` (Brucite-Vent Manta Ray, 3.1 m, wide undulating pectoral wings, cephalic
                                   lobes, bioluminescent-flecked indigo dorsal skin, whip tail, rough = 0.04
                                   3D glossy gaze eyes)
"""

from __future__ import annotations

import math
import os
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple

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
import build_cluster3_beast_rider_mounts as BR

OUT_VESSELS_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "fleetborn_deep_ward_vessels.glb"
OUT_FAUNA_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "fleetborn_pelagic_fauna_rigged.glb"


# ==============================================================================
# PART 1: 1K PBR MATERIALS & GEOMETRY HELPERS FOR THE 5 SPECIALIST HULLS
# ==============================================================================

def _paint_catechu_tally_board():
    """1K (`out_res=1024`) Unwritten Fleet-Born sea-ledger: drift-slate & cypress frame strung with knotted
    catechu cords, interlocked paktong 3-ring tokens, carved whalebone beads, and sawn-nephrite notches
    (0 terrestrial alphabets!)."""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        ov = Image.new("RGB", (res, res), (36, 42, 46))
        im = Image.blend(im, ov, 0.72)
        im_h = Image.new("L", (res, res), 124)
        dr = ImageDraw.Draw(im)
        dh = ImageDraw.Draw(im_h)
        # Paktong & nephrite outer ledger frame
        dr.rectangle([16, 16, res - 16, res - 16], outline=(212, 210, 202), width=14)
        dh.rectangle([16, 16, res - 16, res - 16], outline=215, width=14)
        dr.rectangle([34, 34, res - 34, res - 34], outline=(44, 128, 88), width=8)
        # Top interlocked cFlit-qBon 3-ring paktong & nephrite emblem
        cy_top = int(res * 0.22)
        for dx, col in ((-92, (218, 216, 208)), (0, (52, 150, 104)), (92, (218, 216, 208))):
            cx = res // 2 + dx
            dr.ellipse([cx - 66, cy_top - 66, cx + 66, cy_top + 66], outline=col, width=14)
            dh.ellipse([cx - 66, cy_top - 66, cx + 66, cy_top + 66], outline=225, width=14)
        # 7 knotted catechu tally cords with bone & paktong bead knots
        rng = np.random.default_rng(8915)
        for ci in range(7):
            x_c = int(res * (0.14 + ci * 0.12))
            dr.line([(x_c, int(res * 0.36)), (x_c, int(res * 0.92))], fill=(142, 46, 30), width=8)
            dh.line([(x_c, int(res * 0.36)), (x_c, int(res * 0.92))], fill=185, width=8)
            for ki in range(5):
                y_k = int(res * (0.42 + ki * 0.10 + rng.uniform(-0.015, 0.015)))
                kind = int(rng.integers(0, 3))
                if kind == 0:  # silvery paktong ring token
                    dr.ellipse([x_c - 18, y_k - 18, x_c + 18, y_k + 18], outline=(224, 222, 214), width=6)
                    dh.ellipse([x_c - 18, y_k - 18, x_c + 18, y_k + 18], outline=230, width=6)
                elif kind == 1:  # sawn green nephrite bar notch
                    dr.rectangle([x_c - 22, y_k - 9, x_c + 22, y_k + 9], fill=(46, 138, 94))
                    dh.rectangle([x_c - 22, y_k - 9, x_c + 22, y_k + 9], fill=215)
                else:  # whalebone bead + catechu double-knot
                    dr.ellipse([x_c - 14, y_k - 11, x_c + 14, y_k + 11], fill=(232, 224, 206))
                    dh.ellipse([x_c - 14, y_k - 11, x_c + 14, y_k + 11], fill=210)
        alb[:] = np.asarray(im, dtype=np.float32) / 255.0
        h[:] = (np.asarray(im_h, dtype=np.float32) / 255.0 - 0.5) * 0.65
        rgh[:] = np.clip(rgh * 0.85 + 0.10, 0.24, 0.72)
        met[h > 0.24] = 0.78
    return _painter


def _paint_rock_crystal_lens():
    """1K (`out_res=1024`) Thick pressure-proof beveled rock-crystal diving-bell viewport w/ caustic refraction highlights."""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        yy = np.broadcast_to(np.linspace(-1.0, 1.0, res)[:, None], (res, res))
        xx = np.broadcast_to(np.linspace(-1.0, 1.0, res)[None, :], (res, res))
        rr = np.sqrt(xx * xx + yy * yy)
        bevel = BR.smoothstep(0.68, 0.90, rr)
        glint = np.exp(-(((xx + 0.28) / 0.22) ** 2 + ((yy + 0.30) / 0.16) ** 2))
        core = (
            np.array([0.56, 0.80, 0.84])[None, None, :] * (1.0 - 0.42 * bevel[:, :, None])
            + np.array([0.84, 0.94, 0.96])[None, None, :] * (0.55 * glint[:, :, None])
        )
        rim_pak = np.array([0.82, 0.81, 0.77])[None, None, :]
        w_rim = BR.smoothstep(0.86, 0.92, rr)
        alb[:] = np.clip(core * (1.0 - w_rim[:, :, None]) + rim_pak * w_rim[:, :, None], 0.04, 0.99).astype(np.float32)
        h[:] = (0.32 * np.clip(1.0 - rr * rr, 0.0, 1.0) + 0.24 * w_rim).astype(np.float32)
        rgh[:] = (0.07 * (1.0 - w_rim) + 0.26 * w_rim).astype(np.float32)
        met[:] = (0.08 * (1.0 - w_rim) + 0.88 * w_rim).astype(np.float32)
    return _painter


def _paint_scurvygrass_kelp_bed():
    """1K (`out_res=1024`) Lush vitamin-rich scurvygrass rosettes & edible amber-emerald kelp fronds."""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        yy = np.broadcast_to(np.linspace(0.0, 1.0, res)[:, None], (res, res))
        xx = np.broadcast_to(np.linspace(0.0, 1.0, res)[None, :], (res, res))
        f1 = BR._fbm(res, res, [(14, 14, 0.55), (36, 36, 0.45)], 8921)
        rosettes = 0.5 + 0.5 * np.cos(xx * TAU * 18.0 + 2.1 * f1) * np.cos(yy * TAU * 18.0 - 1.9 * f1)
        fronds = BR.smoothstep(0.45, 0.72, np.sin(xx * TAU * 9.0 + 2.8 * f1))
        c_scurvy = np.array([0.20, 0.52, 0.24])[None, None, :] * (0.76 + 0.38 * rosettes[:, :, None])
        c_kelp = np.array([0.36, 0.44, 0.16])[None, None, :] * (0.80 + 0.30 * rosettes[:, :, None])
        blossoms = BR.smoothstep(0.84, 0.93, rosettes)
        c_white = np.array([0.88, 0.92, 0.84])[None, None, :]
        mix_veg = c_scurvy * (1.0 - 0.48 * fronds[:, :, None]) + c_kelp * (0.48 * fronds[:, :, None])
        alb[:] = np.clip(mix_veg * (1.0 - 0.55 * blossoms[:, :, None]) + c_white * (0.55 * blossoms[:, :, None]), 0.02, 0.98).astype(np.float32)
        h[:] = ((rosettes - 0.5) * 0.58).astype(np.float32)
        rgh[:] = np.clip(0.38 + 0.24 * (1.0 - rosettes), 0.24, 0.78).astype(np.float32)
        met[:] = 0.0
    return _painter


def _paint_pandan_lugger_sail():
    """1K (`out_res=1024`) Shore-Kin woven golden pandan-mat lugger sail w/ indigo seve-bleue & catechu creole borders."""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        ov = Image.new("RGB", (res, res), (198, 166, 102))
        im = Image.blend(im, ov, 0.52)
        im_h = Image.new("L", (res, res), 128)
        dr = ImageDraw.Draw(im)
        dh = ImageDraw.Draw(im_h)
        # Four-strand Shore-Kin creole border (seve-bleue indigo + catechu rust + nephrite teal + golden byssus)
        dr.rectangle([14, 14, res - 14, res - 14], outline=(28, 56, 84), width=22)
        dr.rectangle([38, 38, res - 38, res - 38], outline=(142, 46, 30), width=12)
        dr.rectangle([54, 54, res - 54, res - 54], outline=(44, 128, 88), width=7)
        for bi in range(1, 6):
            by = int(res * bi / 6)
            dr.line([(18, by), (res - 18, by)], fill=(122, 88, 46), width=8)
            dh.line([(18, by), (res - 18, by)], fill=195, width=8)
        # Stylised golden Pinna fan-shell & wave motif (0 letters!)
        cx, cy = res // 2, int(res * 0.48)
        dr.polygon([(cx, cy + 110), (cx - 95, cy - 75), (cx, cy - 115), (cx + 95, cy - 75)],
                   fill=(226, 184, 68), outline=(28, 56, 84))
        dh.polygon([(cx, cy + 110), (cx - 95, cy - 75), (cx, cy - 115), (cx + 95, cy - 75)], fill=185)
        alb[:] = np.asarray(im, dtype=np.float32) / 255.0
        h[:] = (np.asarray(im_h, dtype=np.float32) / 255.0 - 0.5) * 0.55 + h * 0.45
        rgh[:] = np.clip(rgh * 0.92 + 0.08, 0.42, 0.86)
        met[:] = 0.0
    return _painter


def build_fleetborn_vessel_materials() -> Dict[str, PBRMatSpec]:
    """100% 3-map 1K (`out_res=1024`) non-ferrous PBR material suite for `fleetborn_deep_ward_vessels.glb`."""
    return {
        "fb_tarred_cypress": PBRMatSpec(
            "fb_tarred_cypress", "wood.tarred", tint=(0.24, 0.13, 0.10), keep=0.42,
            rough_bias=0.04, tile_m=1.8, out_res=1024,
        ),
        "fb_cypress_deck": PBRMatSpec(
            "fb_cypress_deck", "wood.weathered_brown_planks", tint=(0.54, 0.36, 0.24), keep=0.48,
            rough_bias=0.02, tile_m=1.6, out_res=1024,
        ),
        "fb_kauri_spar": PBRMatSpec(
            "fb_kauri_spar", "wood.timber", tint=(0.66, 0.50, 0.32), keep=0.46,
            rough_bias=-0.02, tile_m=1.5, out_res=1024,
        ),
        "fb_paktong_bright": PBRMatSpec(
            "fb_paktong_bright", "metal.paktong.brushed", tint=(0.86, 0.85, 0.80), keep=0.46,
            rough_bias=-0.12, metallic=0.88, tile_m=1.0, out_res=1024,
        ),
        "fb_paktong_scale": PBRMatSpec(
            "fb_paktong_scale", "patterns/fleet-born/paktong-wave-scale", tint=(0.84, 0.84, 0.79), keep=0.62,
            rough_bias=-0.08, metallic=0.86, tile_m=0.9, out_res=1024,
        ),
        "fb_cast_bronze": PBRMatSpec(
            "fb_cast_bronze", "metal.bronze.cast", tint=(0.74, 0.54, 0.24), keep=0.46,
            rough_bias=-0.08, metallic=0.86, tile_m=1.0, out_res=1024,
        ),
        "fb_sawn_nephrite": PBRMatSpec(
            "fb_sawn_nephrite", "stone.nephrite", tint=(0.18, 0.48, 0.33), keep=0.48,
            rough_bias=-0.18, metallic=0.04, tile_m=1.1, out_res=1024,
        ),
        "fb_whalebone": PBRMatSpec(
            "fb_whalebone", "bone.ivory", tint=(0.88, 0.85, 0.77), keep=0.44,
            rough_bias=-0.06, metallic=0.0, tile_m=1.2, out_res=1024,
        ),
        "fb_catechu_awning": PBRMatSpec(
            "fb_catechu_awning", "patterns/fleet-born/catechu-three-ring-border", tint=(0.76, 0.30, 0.20), keep=0.68,
            rough_bias=0.04, tile_m=1.8, out_res=1024,
        ),
        "fb_signal_patchwork": PBRMatSpec(
            "fb_signal_patchwork", "patterns/fleet-born/signal-flag-patchwork", tint=(0.94, 0.92, 0.88), keep=0.78,
            rough_bias=0.02, tile_m=2.2, out_res=1024,
        ),
        "fb_seve_batik": PBRMatSpec(
            "fb_seve_batik", "patterns/fleet-born/seve-bleue-batik", tint=(0.24, 0.46, 0.62), keep=0.72,
            rough_bias=0.02, tile_m=1.4, out_res=1024,
        ),
        "fb_kelp_oilskin": PBRMatSpec(
            "fb_kelp_oilskin", "cloth.kelp.oilskin", tint=(0.28, 0.34, 0.22), keep=0.52,
            rough_bias=-0.10, tile_m=1.6, out_res=1024,
        ),
        "fb_golden_byssus": PBRMatSpec(
            "fb_golden_byssus", "cloth.silk.golden_cable", tint=(0.90, 0.74, 0.28), keep=0.56,
            rough_bias=-0.14, metallic=0.18, tile_m=0.8, out_res=1024,
        ),
        "fb_coir_cordage": PBRMatSpec(
            "fb_coir_cordage", "cloth.weave.burlap", tint=(0.58, 0.47, 0.33), keep=0.48,
            rough_bias=0.10, tile_m=0.7, out_res=1024,
        ),
        "fb_pandan_basket": PBRMatSpec(
            "fb_pandan_basket", "straw.plaited", tint=(0.68, 0.56, 0.36), keep=0.52,
            rough_bias=0.04, tile_m=0.8, out_res=1024,
        ),
        "sk_pandan_lug_sail": PBRMatSpec(
            "sk_pandan_lug_sail", "straw.plaited", tint=(0.76, 0.64, 0.40), keep=0.42,
            wrap_repeat=False, out_res=1024, painter=_paint_pandan_lugger_sail(),
        ),
        "fb_hydrophone_ceramic": PBRMatSpec(
            "fb_hydrophone_ceramic", "ceramic.celadon.crackle", tint=(0.56, 0.72, 0.66), keep=0.48,
            rough_bias=-0.20, tile_m=0.9, out_res=1024,
        ),
        "fb_rock_crystal": PBRMatSpec(
            "fb_rock_crystal", "ceramic.celadon.crackle", tint=(0.68, 0.88, 0.92), keep=0.18,
            wrap_repeat=False, out_res=1024, painter=_paint_rock_crystal_lens(),
        ),
        "fb_frost_coral_glow": PBRMatSpec(
            "fb_frost_coral_glow", "stone.coral", tint=(0.58, 0.95, 0.98), keep=0.32,
            rough_bias=-0.22, emissive_factor=[0.36, 0.84, 0.92], tile_m=0.6, out_res=1024,
        ),
        "fb_scurvygrass_bed": PBRMatSpec(
            "fb_scurvygrass_bed", "cloth.seaweed", tint=(0.24, 0.50, 0.24), keep=0.28,
            tile_m=1.2, out_res=1024, painter=_paint_scurvygrass_kelp_bed(),
        ),
        "fb_tally_board": PBRMatSpec(
            "fb_tally_board", "wood.carved", tint=(0.30, 0.32, 0.34), keep=0.22,
            wrap_repeat=False, out_res=1024, painter=_paint_catechu_tally_board(),
        ),
    }


def _add_offset_hull_shell(
    mb: MultiMatMeshBuilder,
    hull_mat: str,
    deck_mat: str,
    trim_mat: str,
    length: float,
    beam: float,
    depth: float,
    sheer_bow: float,
    sheer_stern: float,
    cx: float = 0.0,
    cz: float = 0.0,
    y_keel: float = -0.75,
    transom_frac: float = 0.16,
    bow_frac: float = 0.02,
    flat_bottom: float = 0.25,
    n_u: int = 26,
    n_v: int = 10,
) -> float:
    """Sculpts a curved watercraft hull (`+Z` bow, `-Z` stern, centered at `(cx, cz)`, keel at `y_keel < 0`
    so `y = 0.0` is true waterline!) with paktong/kauri stem & keel spine, gunwale wales, and cambered deck."""
    half_L, half_B = 0.5 * length, 0.5 * beam
    us = np.linspace(0.0, 1.0, n_u)

    def half_w_at(u: float) -> float:
        bow_f = bow_frac + (1.0 - bow_frac) * (math.sin(math.pi * 0.5 * min(1.0, (1.0 - u) / 0.38)) ** 0.78) if u > 0.62 else 1.0
        stern_f = transom_frac + (1.0 - transom_frac) * (math.sin(math.pi * 0.5 * min(1.0, u / 0.34)) ** 0.76) if u < 0.34 else 1.0
        return half_B * bow_f * stern_f

    def sheer_at(u: float) -> float:
        s_a = sheer_stern * (max(0.0, (0.45 - u) / 0.45) ** 1.6)
        s_f = sheer_bow * (max(0.0, (u - 0.52) / 0.48) ** 1.6)
        return y_keel + depth + s_a + s_f

    for side in (-1.0, 1.0):
        verts, nrms, uvs, tris = [], [], [], []
        for u in us:
            uf = float(u)
            z = cz - half_L + uf * length
            hw = half_w_at(uf)
            y_top = sheer_at(uf)
            keel_lift = 0.22 * depth * (max(0.0, (uf - 0.84) / 0.16) ** 1.8) + 0.14 * depth * (max(0.0, (0.14 - uf) / 0.14) ** 1.8)
            y_bot = y_keel + keel_lift
            for vf in np.linspace(0.0, 1.0, n_v):
                vfl = float(vf)
                x = cx + side * hw * (vfl ** (0.50 if flat_bottom > 0.5 else 0.70))
                y = y_bot + (y_top - y_bot) * (max(0.0, (vfl - flat_bottom * 0.45) / (1.0 - flat_bottom * 0.45)) ** 1.2)
                verts.append((x, y, z))
                nrms.append((side * (0.35 + 0.65 * vfl), -(1.0 - 0.78 * vfl), 0.0))
                uvs.append((uf * length / 1.8, vfl * depth / 1.4))
        for iu in range(n_u - 1):
            for iv in range(n_v - 1):
                a = iu * n_v + iv
                tris.extend([a, a + 1, a + n_v + 1, a, a + n_v + 1, a + n_v])
        mb.add_raw(hull_mat, np.asarray(verts, np.float32), np.asarray(nrms, np.float32),
                   np.asarray(uvs, np.float32), np.asarray(tris, np.uint32))
        wale_pts = [(cx + side * half_w_at(float(u)) * 1.015, sheer_at(float(u)), cz - half_L + float(u) * length)
                    for u in np.linspace(0.02, 0.98, 15)]
        mb.add_polyline_tube(trim_mat, wale_pts, radius=max(0.032, beam * 0.018), n_seg=7)

    if transom_frac > 0.06:
        hw0, yt0 = half_w_at(0.0), sheer_at(0.0)
        mb.add_box(hull_mat, (hw0 * 1.94, yt0 - y_keel - 0.08, 0.11), center=(cx, 0.5 * (y_keel + yt0), cz - half_L + 0.06))
    if bow_frac > 0.06:
        hw1, yt1 = half_w_at(1.0), sheer_at(1.0)
        mb.add_box(hull_mat, (hw1 * 1.94, yt1 - y_keel - 0.12, 0.12), center=(cx, 0.5 * (y_keel + yt1) + 0.04, cz + half_L - 0.06))

    d_verts, d_nrms, d_uvs, d_tris = [], [], [], []
    for u in us:
        uf = float(u)
        z = cz - half_L + uf * length
        hw = max(0.04, half_w_at(uf) * 0.95)
        yd = sheer_at(uf) - 0.16 * depth
        for xf in np.linspace(-1.0, 1.0, 7):
            xfl = float(xf)
            cam = 0.03 * beam * (1.0 - xfl * xfl)
            d_verts.append((cx + xfl * hw, yd + cam, z))
            d_nrms.append((0.0, 1.0, 0.0))
            d_uvs.append(((xfl * hw + half_B) / 1.6, (uf * length) / 1.6))
    for iu in range(n_u - 1):
        for ic in range(6):
            a = iu * 7 + ic
            d_tris.extend([a, a + 1, a + 8, a, a + 8, a + 7])
    mb.add_raw(deck_mat, np.asarray(d_verts, np.float32), np.asarray(d_nrms, np.float32),
               np.asarray(d_uvs, np.float32), np.asarray(d_tris, np.uint32))

    # Paktong / timber keel-shoe & stem/stern forefoot straps
    keel_h = max(0.07, depth * 0.08)
    mb.add_box(trim_mat, (max(0.07, beam * 0.045), keel_h, length * 0.84),
               center=(cx, y_keel + 0.5 * keel_h, cz))
    mb.add_polyline_taper(
        trim_mat,
        [(cx, y_keel + 0.06, cz + half_L * 0.78), (cx, sheer_at(0.95) * 0.5, cz + half_L * 0.96), (cx, sheer_at(1.0) + 0.24, cz + half_L * 1.02)],
        max(0.055, beam * 0.025), max(0.032, beam * 0.015), n_seg=7,
    )
    mb.add_polyline_taper(
        trim_mat,
        [(cx, y_keel + 0.06, cz - half_L * 0.78), (cx, sheer_at(0.05) * 0.5, cz - half_L * 0.96), (cx, sheer_at(0.0) + 0.18, cz - half_L * 1.01)],
        max(0.050, beam * 0.022), max(0.030, beam * 0.014), n_seg=7,
    )
    return y_keel + depth * 0.84


def _add_sail_sheet(
    mb: MultiMatMeshBuilder, mat_region: str, w: float, h: float, belly: float,
    center: Tuple[float, float, float] = (0.0, 0.0, 0.0), top_taper: float = 0.72, fore_aft: bool = True,
) -> None:
    nu, nv = 13, 11
    pos = np.zeros((nv * nu, 3), dtype=np.float32)
    nrm = np.zeros((nv * nu, 3), dtype=np.float32)
    uv = np.zeros((nv * nu, 2), dtype=np.float32)
    cx, cy, cz = center
    for iv, vf in enumerate(np.linspace(0.0, 1.0, nv)):
        row_w = w * (1.0 - (1.0 - top_taper) * float(vf))
        for iu, uf in enumerate(np.linspace(0.0, 1.0, nu)):
            k = iv * nu + iu
            span_c = (float(uf) - 0.5) * row_w
            py = cy + (float(vf) - 0.5) * h
            cam = belly * math.sin(math.pi * float(uf)) * math.sin(math.pi * (0.12 + 0.82 * float(vf)))
            if fore_aft:
                pos[k] = (cx + cam, py, cz + span_c)
                nrm[k] = (1.0, 0.0, 0.0)
            else:
                pos[k] = (cx + span_c, py, cz + cam)
                nrm[k] = (0.0, 0.0, 1.0)
            uv[k] = (float(uf), 1.0 - float(vf))
    tris_f, tris_b = [], []
    for iv in range(nv - 1):
        for iu in range(nu - 1):
            a = iv * nu + iu
            tris_f.extend([a, a + 1, a + nu + 1, a, a + nu + 1, a + nu])
            tris_b.extend([a, a + nu + 1, a + 1, a, a + nu, a + nu + 1])
    off_b = np.array([0.015, 0.0, 0.0] if fore_aft else [0.0, 0.0, 0.015], np.float32)
    mb.add_raw(mat_region, pos, nrm, uv, np.asarray(tris_f, np.uint32))
    mb.add_raw(mat_region, pos - off_b, -nrm, uv, np.asarray(tris_b, np.uint32))


def _add_nephrite_coupling_hinge(mb: MultiMatMeshBuilder, x: float, y: float, z: float, side_x: float) -> None:
    """Sawn emerald-nephrite ball-and-socket Ark-Ward coupling hinge in a brushed paktong bracket."""
    mb.add_box("fb_paktong_bright", (0.28, 0.28, 0.40), center=(x - side_x * 0.08, y, z))
    mb.add_torus("fb_sawn_nephrite", 0.24, 0.075, n_maj=14, n_min=7, axis="z",
                 arc0=-0.65 * math.pi, arc1=0.65 * math.pi, offset=(x + side_x * 0.14, y, z))
    mb.add_sphere("fb_sawn_nephrite", 0.16, center=(x + side_x * 0.16, y, z), n_seg=12, n_rings=8)
    mb.add_cylinder("fb_paktong_bright", 0.042, 0.042, 0.48, n_seg=8, center=(x + side_x * 0.16, y, z))


def _add_frost_coral_basket(mb: MultiMatMeshBuilder, bx: float, by: float, bz: float, seed: int = 1) -> None:
    """Plaited pandan harvest basket brimming with emissive cyan-teal frost-coral branches."""
    mb.add_cylinder("fb_pandan_basket", 0.28, 0.36, 0.44, n_seg=12, center=(bx, by + 0.22, bz))
    mb.add_torus("fb_coir_cordage", 0.37, 0.030, n_maj=14, n_min=6, axis="y", offset=(bx, by + 0.43, bz))
    rng = np.random.default_rng(seed)
    for k in range(7):
        ang = k * TAU / 7.0 + float(rng.uniform(-0.2, 0.2))
        r0 = 0.08 + 0.08 * (k % 2)
        p0 = (bx + math.cos(ang) * r0 * 0.5, by + 0.36, bz + math.sin(ang) * r0 * 0.5)
        d_vec = (math.cos(ang) * 0.32, 0.92, math.sin(ang) * 0.32)
        mb.add_crystal_prism("fb_frost_coral_glow", p0, d_vec, radius=0.048, length=0.38 + 0.08 * (k % 3), n_sides=6)


def build_all_fleetborn_vessels() -> None:
    print("\n=== [1/2] Building 5 Net-New Specialist Hulls (`fleetborn_deep_ward_vessels.glb`) ===")
    mats = build_fleetborn_vessel_materials()
    roots: List[SceneNodeSpec] = []

    # ==========================================================================
    # 1. `arkBellScow` — 11.5 x 6.8 x 8.4 m Twin-Pontoon Caustic-Vent Salvage Scow
    #    Straddling a central cast-paktong & rock-crystal open-bottom diving bell
    #    on an A-frame capstan, catechu awning, frost-coral baskets (`draft = 1.15 m`).
    # ==========================================================================
    bs_hull = MultiMatMeshBuilder("arkBellScow_hull", mats)
    bs_draft = 1.15
    for sx in (-1.0, 1.0):
        _add_offset_hull_shell(
            bs_hull, "fb_tarred_cypress", "fb_cypress_deck", "fb_paktong_bright",
            length=11.25, beam=2.06, depth=1.95, sheer_bow=0.52, sheer_stern=0.40,
            cx=sx * 2.34, cz=0.0, y_keel=-bs_draft, transom_frac=0.42, bow_frac=0.14, flat_bottom=0.42,
        )
    bs_dy = 0.92
    # Heavy cypress crossbeams & paktong shoes bridging twin pontoons around central 3.0 x 3.6 m bell moon-well
    for bz in (-4.85, -3.55, -2.15, 2.15, 3.55, 4.85):
        bs_hull.add_box("fb_kauri_spar", (6.52, 0.24, 0.28), center=(0.0, bs_dy - 0.10, bz))
        for sx in (-1.0, 1.0):
            bs_hull.add_box("fb_paktong_bright", (0.38, 0.28, 0.34), center=(sx * 2.34, bs_dy - 0.09, bz))
    # Interrupted midships crossbeams flanking central diving-bell well (`x in [-1.52, +1.52], z in [-1.90, +1.90]`)
    for sx in (-1.0, 1.0):
        bs_hull.add_box("fb_kauri_spar", (1.72, 0.24, 0.28), center=(sx * 2.34, bs_dy - 0.10, 0.0))
        _add_nephrite_coupling_hinge(bs_hull, sx * 3.04, bs_dy - 0.05, -2.15, sx)
        _add_nephrite_coupling_hinge(bs_hull, sx * 3.04, bs_dy - 0.05,  2.15, sx)

    # Fore, aft, port & starboard bridge deck planking
    bs_hull.add_box("fb_cypress_deck", (6.20, 0.09, 3.10), center=(0.0, bs_dy + 0.06,  3.55))
    bs_hull.add_box("fb_cypress_deck", (6.20, 0.09, 3.10), center=(0.0, bs_dy + 0.06, -3.55))
    for sx in (-1.0, 1.0):
        bs_hull.add_box("fb_cypress_deck", (1.55, 0.09, 4.02), center=(sx * 2.32, bs_dy + 0.06, 0.0))
        # Moon-well coaming & paktong safety stanchions
        bs_hull.add_box("fb_tarred_cypress", (0.18, 0.36, 4.06), center=(sx * 1.54, bs_dy + 0.28, 0.0))
    for sz in (-1.0, 1.0):
        bs_hull.add_box("fb_tarred_cypress", (3.24, 0.36, 0.18), center=(0.0, bs_dy + 0.28, sz * 1.94))
        bs_hull.add_cylinder("fb_paktong_bright", 0.075, 0.075, 2.6, axis="x", n_seg=10, center=(0.0, bs_dy + 0.50, sz * 1.94))

    # Towering Red-Cypress & Paktong A-Frame Diving-Bell Capstan Gantry (`apex y = +7.25 m` -> `8.40 m` total H!)
    apex_y = 7.05
    for sx in (-1.0, 1.0):
        for sz in (-1.0, 1.0):
            bs_hull.add_box("fb_paktong_bright", (0.36, 0.20, 0.36), center=(sx * 2.15, bs_dy + 0.18, sz * 1.85))
            bs_hull.add_tube_between("fb_kauri_spar", (sx * 2.15, bs_dy + 0.24, sz * 1.85),
                                     (sx * 0.42, apex_y, 0.0), 0.135, 0.095, n_seg=10)
        bs_hull.add_tube_between("fb_paktong_bright", (sx * 1.35, bs_dy + 3.15, -1.05),
                                 (sx * 1.35, bs_dy + 3.15,  1.05), 0.055, 0.055, n_seg=8)
        bs_hull.add_tube_between("fb_coir_cordage", (sx * 0.42, apex_y, 0.0), (sx * 2.55, bs_dy + 0.20, 4.55), 0.028, 0.028, n_seg=6)
        bs_hull.add_tube_between("fb_coir_cordage", (sx * 0.42, apex_y, 0.0), (sx * 2.55, bs_dy + 0.20, -4.55), 0.028, 0.028, n_seg=6)
    # Gantry crown cross-head & twin paktong sheave wheels (reaching `y = +7.25 m`!)
    bs_hull.add_box("fb_paktong_bright", (1.28, 0.34, 0.54), center=(0.0, apex_y + 0.03, 0.0))
    bs_hull.add_cylinder("fb_cast_bronze", 0.24, 0.24, 0.16, axis="x", n_seg=14, center=(0.0, apex_y - 0.22, 0.0))
    # Aft counterweight windlass capstan (`z = -3.15`) + carved green-nephrite counterweight block
    for sx in (-1.0, 1.0):
        bs_hull.add_box("fb_kauri_spar", (0.28, 1.12, 0.32), center=(sx * 1.35, bs_dy + 0.64, -3.15))
    bs_hull.add_cylinder("fb_paktong_bright", 0.22, 0.22, 2.52, axis="x", n_seg=12, center=(0.0, bs_dy + 0.88, -3.15))
    bs_hull.add_cylinder("fb_coir_cordage", 0.27, 0.27, 1.45, axis="x", n_seg=14, center=(0.0, bs_dy + 0.88, -3.15))
    bs_hull.add_tube_between("fb_coir_cordage", (0.0, bs_dy + 1.12, -3.15), (0.0, apex_y - 0.18, -0.08), 0.032, 0.032, n_seg=7)
    bs_hull.add_box("fb_sawn_nephrite", (0.68, 0.82, 0.48), center=(0.0, bs_dy + 1.85, -1.65))
    bs_hull.add_tube_between("fb_coir_cordage", (0.0, apex_y - 0.20, -0.18), (0.0, bs_dy + 2.26, -1.65), 0.028, 0.028, n_seg=6)

    # Foredeck `catechu-three-ring-border` dive-tender sun/spray awning (`z = 2.25..4.95`)
    for sx in (-2.45, 2.45):
        for sz in (2.35, 4.75):
            bs_hull.add_cylinder("fb_whalebone", 0.048, 0.038, 2.15, n_seg=8, center=(sx, bs_dy + 1.16, sz))
    bs_hull.add_tube_between("fb_kauri_spar", (0.0, bs_dy + 2.52, 2.25), (0.0, bs_dy + 2.52, 4.88), 0.055, 0.055, n_seg=8)
    for sx in (-1.0, 1.0):
        p00 = (0.0, bs_dy + 2.52, 2.22)
        p10 = (sx * 2.58, bs_dy + 2.12, 2.22)
        p11 = (sx * 2.58, bs_dy + 2.12, 4.92)
        p01 = (0.0, bs_dy + 2.52, 4.92)
        P_aw = np.array([p00, p10, p11, p01] if sx > 0 else [p10, p00, p01, p11], dtype=np.float32)
        fn_aw = np.cross(P_aw[1] - P_aw[0], P_aw[2] - P_aw[0])
        fn_aw /= max(1e-8, float(np.linalg.norm(fn_aw)))
        N_aw = np.repeat(fn_aw[None, :], 4, axis=0).astype(np.float32)
        UV_aw = np.array([[0.0, 1.5], [1.5, 1.5], [1.5, 0.0], [0.0, 0.0]], dtype=np.float32)
        bs_hull.add_raw("fb_catechu_awning", P_aw, N_aw, UV_aw, np.array([0, 1, 2, 0, 2, 3], dtype=np.uint32))
        bs_hull.add_raw("fb_catechu_awning", P_aw - fn_aw * 0.015, -N_aw, UV_aw, np.array([0, 2, 1, 0, 3, 2], dtype=np.uint32))

    # Central Cast-Paktong & Rock-Crystal Open-Bottom Air-Pocket Diving Bell (`Pivot_WinchBoom` / `Pivot_DivingBell`)!
    bs_bell = MultiMatMeshBuilder("arkBellScow_diving_bell", mats)
    # Hollow open-bottom cast-paktong bell dome (`r_bot = 1.06 m`, `h = 2.15 m`, open underside w/ inner air-cavity wall!)
    bell_prof = [
        (1.06, -1.05), (1.09, -0.82), (1.00, -0.20), (0.86, 0.42), (0.58, 0.86), (0.18, 1.08), (0.0, 1.12),
    ]
    bs_bell.add_lathe("fb_paktong_scale", bell_prof, n_seg=20, axis="y")
    # Inner cavity wall of open-bottom air pocket + internal whalebone/cypress diver breathing bench!
    bell_in_prof = [(0.96, -1.04), (0.90, -0.20), (0.76, 0.38), (0.48, 0.80), (0.0, 0.98)][::-1]
    bs_bell.add_lathe("fb_paktong_bright", bell_in_prof, n_seg=18, axis="y")
    bs_bell.add_box("fb_cypress_deck", (1.42, 0.08, 0.38), center=(0.0, -0.42, 0.0))
    # Heavy sawn green-nephrite open-skirt ballast collar + 4-chain paktong hoist bridle + 6 rock-crystal viewports!
    bs_bell.add_torus("fb_sawn_nephrite", 1.04, 0.11, n_maj=20, n_min=8, axis="y", offset=(0.0, -0.98, 0.0))
    bs_bell.add_torus("fb_paktong_bright", 0.22, 0.048, n_maj=14, n_min=7, axis="x", offset=(0.0, 1.24, 0.0))
    bs_bell.add_tube_between("fb_coir_cordage", (0.0, 1.28, 0.0), (0.0, 5.10, 0.0), 0.036, 0.036, n_seg=8)
    for vp_i in range(6):
        ang = vp_i * TAU / 6.0
        vx, vz = math.sin(ang) * 0.93, math.cos(ang) * 0.93
        ry_m = rot_y(ang)
        bs_bell.add_cylinder("fb_paktong_bright", 0.22, 0.22, 0.08, axis="z", n_seg=12, center=(vx, 0.18, vz), rot=ry_m)
        bs_bell.add_cylinder("fb_rock_crystal", 0.17, 0.17, 0.095, axis="z", n_seg=12, center=(vx * 1.02, 0.18, vz * 1.02), rot=ry_m)

    bs_sweep = MultiMatMeshBuilder("arkBellScow_sweep", mats)
    bs_sweep.add_tube_between("fb_kauri_spar", (0.0, 0.35, 0.0), (0.0, -0.85, -1.65), 0.055, 0.038, n_seg=8)
    bs_sweep.add_box("fb_paktong_bright", (0.07, 0.46, 0.92), center=(0.0, -0.92, -1.80))

    bs_cargo = MultiMatMeshBuilder("arkBellScow_frost_coral_baskets", mats)
    for idx_b, (bx, bz) in enumerate(((-2.05, 2.85), (2.05, 2.85), (-1.95, 3.85), (1.95, 3.85))):
        _add_frost_coral_basket(bs_cargo, bx, 0.0, bz, seed=70 + idx_b)
        bs_cargo.add_torus("fb_coir_cordage", 0.34, 0.075, n_maj=14, n_min=6, axis="y", offset=(bx * 0.55, 0.08, -2.65 if idx_b < 2 else 4.35))

    roots.append(SceneNodeSpec("arkBellScow", visual=bs_hull, children=[
        SceneNodeSpec("Pivot_DivingBell", visual=bs_bell, translation=(0.0, 1.65, 0.0)),
        SceneNodeSpec("Pivot_SteeringSweep", visual=bs_sweep, translation=(2.34, bs_dy + 0.32, -3.50)),
        SceneNodeSpec("Slot_Cargo_FrostCoralBaskets", visual=bs_cargo, translation=(0.0, bs_dy + 0.10, 0.0)),
        SceneNodeSpec("arkBellScow_fore-convcolonly", collider=build_convex_box_collider((6.1, 0.24, 3.0), y0=bs_dy - 0.12, cx=0.0, cz=3.55)),
        SceneNodeSpec("arkBellScow_aft-convcolonly", collider=build_convex_box_collider((6.1, 0.24, 3.0), y0=bs_dy - 0.12, cx=0.0, cz=-3.55)),
        SceneNodeSpec("arkBellScow_port-convcolonly", collider=build_convex_box_collider((1.5, 0.24, 4.0), y0=bs_dy - 0.12, cx=-2.32, cz=0.0)),
        SceneNodeSpec("arkBellScow_stbd-convcolonly", collider=build_convex_box_collider((1.5, 0.24, 4.0), y0=bs_dy - 0.12, cx=2.32, cz=0.0)),
    ]))

    # ==========================================================================
    # 2. `arkHydroSkiff` — 9.4 x 4.6 x 6.8 m (`draft = 0.55 m`) Wave-Piercing
    #    Single-Outrigger Tsunami-Watch Proa w/ bow-well 260 Hz ceramic/nephrite
    #    hydrophone-jar winch & twin `signal-flag-patchwork` storm-warning masts.
    # ==========================================================================
    hs_hull = MultiMatMeshBuilder("arkHydroSkiff_hull", mats)
    hs_draft = 0.55
    _add_offset_hull_shell(
        hs_hull, "fb_tarred_cypress", "fb_cypress_deck", "fb_paktong_bright",
        length=9.25, beam=1.62, depth=1.18, sheer_bow=0.58, sheer_stern=0.44,
        cx=-1.28, cz=0.0, y_keel=-hs_draft, transom_frac=0.04, bow_frac=0.02, flat_bottom=0.22,
    )
    hs_dy = 0.52
    # Sleek starboard wave-piercing outrigger `ama` float (`x = +2.14 m`, `y_min = -0.34 m` -> total beam `4.6 m`!)
    hs_hull.add_lathe(
        "fb_tarred_cypress",
        [(0.0, -3.65), (0.22, -2.85), (0.34, -1.20), (0.34, 1.20), (0.22, 2.85), (0.0, 3.72)],
        n_seg=14, axis="z", offset=(2.14, -0.02, 0.0),
    )
    hs_hull.add_cylinder("fb_paktong_bright", 0.06, 0.02, 0.48, axis="z", n_seg=10, center=(2.14, 0.02, 3.82))
    # 3 curved cypress & paktong-lashed `aka` cross-booms + slatted deck bridge (`x = -1.28 .. +2.14`)
    for az in (-2.25, 0.0, 2.25):
        hs_hull.add_polyline_taper(
            "fb_kauri_spar",
            [(-1.72, hs_dy + 0.08, az), (0.28, hs_dy + 0.34, az), (2.14, 0.28, az)],
            0.085, 0.055, n_seg=8,
        )
        hs_hull.add_torus("fb_coir_cordage", 0.095, 0.025, n_maj=10, n_min=5, axis="z", offset=(2.14, 0.26, az))
    for sx_b in np.linspace(-0.45, 1.15, 6):
        hs_hull.add_box("fb_cypress_deck", (0.18, 0.055, 4.45), center=(float(sx_b), hs_dy + 0.28, 0.0))

    # Bow-Well `260 Hz` Ceramic & Sawn-Nephrite Hydrophone-Jar Winch (`x = -1.28, z = +2.65`)
    hs_hull.add_annulus("fb_paktong_bright", 0.26, 0.40, hs_dy + 0.04, hs_dy + 0.34, n_seg=14, axis="y", offset=(-1.28, 0.0, 2.65))
    # Curved deck listening horn (`260 Hz` Ghost-Tsunami resonator) + cast-paktong alarm gong!
    hs_hull.add_polyline_taper(
        "fb_hydrophone_ceramic",
        [(-1.02, hs_dy + 0.24, 2.45), (-0.82, hs_dy + 0.78, 2.15), (-0.64, hs_dy + 1.18, 1.82)],
        0.055, 0.22, n_seg=12,
    )
    hs_hull.add_torus("fb_sawn_nephrite", 0.22, 0.032, n_maj=14, n_min=6, axis="z", offset=(-0.64, hs_dy + 1.18, 1.82))
    hs_hull.add_cylinder("fb_paktong_bright", 0.32, 0.32, 0.045, axis="x", n_seg=16, center=(-0.22, hs_dy + 1.12, -1.65))
    hs_hull.add_tube_between("fb_kauri_spar", (-0.22, hs_dy + 0.30, -1.20), (-0.22, hs_dy + 1.56, -1.20), 0.042, 0.036, n_seg=7)
    hs_hull.add_tube_between("fb_kauri_spar", (-0.22, hs_dy + 0.30, -2.10), (-0.22, hs_dy + 1.56, -2.10), 0.042, 0.036, n_seg=7)
    hs_hull.add_tube_between("fb_paktong_bright", (-0.22, hs_dy + 1.54, -2.15), (-0.22, hs_dy + 1.54, -1.15), 0.038, 0.038, n_seg=7)

    # Twin Storm-Warning Masts (`fore y_top = +6.25 m` -> exact `6.80 m` height from `y_keel = -0.55 m`!)
    hs_hull.add_cylinder("fb_kauri_spar", 0.085, 0.052, 5.68, n_seg=10, center=(-1.28, hs_dy + 2.86, 1.05))
    hs_hull.add_cylinder("fb_kauri_spar", 0.075, 0.046, 4.85, n_seg=10, center=(-1.28, hs_dy + 2.45, -1.85))
    hs_hull.add_sphere("fb_sawn_nephrite", 0.11, center=(-1.28, 6.14, 1.05), n_seg=10, n_rings=7)

    hs_winch = MultiMatMeshBuilder("arkHydroSkiff_hydrophone_winch", mats)
    hs_winch.add_tube_between("fb_paktong_bright", (-0.28, 0.0, 0.0), (0.28, 0.0, 0.0), 0.042, 0.042, n_seg=8)
    hs_winch.add_cylinder("fb_coir_cordage", 0.14, 0.14, 0.36, axis="x", n_seg=12, center=(0.0, 0.0, 0.0))
    hs_winch.add_tube_between("fb_paktong_bright", (0.0, 0.0, 0.0), (0.0, 0.52, 0.62), 0.045, 0.032, n_seg=8)
    hs_winch.add_tube_between("fb_coir_cordage", (0.0, 0.50, 0.60), (0.0, -0.92, 0.60), 0.018, 0.018, n_seg=6)
    # Submerged `260 Hz` celadon-ceramic & sawn-nephrite hydrophone resonator jar!
    hs_winch.add_lathe(
        "fb_hydrophone_ceramic",
        [(0.0, -1.32), (0.14, -1.26), (0.20, -1.08), (0.17, -0.88), (0.08, -0.78), (0.0, -0.76)],
        n_seg=14, axis="y", offset=(0.0, 0.0, 0.60),
    )
    hs_winch.add_torus("fb_sawn_nephrite", 0.19, 0.032, n_maj=14, n_min=6, axis="y", offset=(0.0, -1.06, 0.60))

    hs_fore_sail = MultiMatMeshBuilder("arkHydroSkiff_fore_signal_sail", mats)
    hs_fore_sail.add_tube_between("fb_kauri_spar", (0.0, -1.55, -1.25), (0.0, 1.95, 1.35), 0.048, 0.030, n_seg=8)
    _add_sail_sheet(hs_fore_sail, "fb_signal_patchwork", 2.55, 3.65, 0.34, center=(0.08, 0.15, 0.05), top_taper=0.52, fore_aft=True)

    hs_aft_sail = MultiMatMeshBuilder("arkHydroSkiff_aft_signal_sail", mats)
    hs_aft_sail.add_tube_between("fb_kauri_spar", (0.0, -1.30, -1.05), (0.0, 1.65, 1.15), 0.044, 0.028, n_seg=8)
    _add_sail_sheet(hs_aft_sail, "fb_signal_patchwork", 2.15, 3.05, 0.28, center=(0.08, 0.12, 0.04), top_taper=0.48, fore_aft=True)

    hs_sweep = MultiMatMeshBuilder("arkHydroSkiff_sweep", mats)
    hs_sweep.add_tube_between("fb_kauri_spar", (0.0, 0.28, 0.0), (0.0, -0.68, -1.15), 0.045, 0.030, n_seg=8)
    hs_sweep.add_box("fb_paktong_bright", (0.055, 0.38, 0.72), center=(0.0, -0.74, -1.25))

    hs_cargo = MultiMatMeshBuilder("arkHydroSkiff_spools", mats)
    for sz_c in (-0.85, 0.55):
        hs_cargo.add_cylinder("fb_hydrophone_ceramic", 0.14, 0.16, 0.38, n_seg=12, center=(0.45, 0.20, sz_c))
        hs_cargo.add_torus("fb_sawn_nephrite", 0.16, 0.025, n_maj=12, n_min=6, axis="y", offset=(0.45, 0.22, sz_c))

    roots.append(SceneNodeSpec("arkHydroSkiff", visual=hs_hull, children=[
        SceneNodeSpec("Pivot_WinchBoom", visual=hs_winch, translation=(-1.28, hs_dy + 0.54, 2.05)),
        SceneNodeSpec("Pivot_YardSail", visual=hs_fore_sail, translation=(-1.28, hs_dy + 3.45, 1.05)),
        SceneNodeSpec("Pivot_LateenYard", visual=hs_aft_sail, translation=(-1.28, hs_dy + 2.95, -1.85)),
        SceneNodeSpec("Pivot_SteeringSweep", visual=hs_sweep, translation=(-0.82, hs_dy + 0.34, -3.05)),
        SceneNodeSpec("Slot_Cargo_HydrophoneSpools", visual=hs_cargo, translation=(0.0, hs_dy + 0.30, 0.0)),
        SceneNodeSpec("arkHydroSkiff_deck-convcolonly", collider=build_convex_box_collider((3.15, 0.22, 7.6), y0=hs_dy + 0.05, cx=-0.10, cz=0.0)),
    ]))

    # ==========================================================================
    # 3. `arkCisternHulk` — 24.0 x 10.6 x 11.2 m Butterfly-Awning Monsoon
    #    Rainwater-Catchment Cistern & Floating Scurvygrass / Kelp Mother-Barge.
    # ==========================================================================
    ch_hull = MultiMatMeshBuilder("arkCisternHulk_hull", mats)
    ch_draft = 1.65
    for sx in (-1.0, 1.0):
        _add_offset_hull_shell(
            ch_hull, "fb_tarred_cypress", "fb_cypress_deck", "fb_paktong_bright",
            length=23.6, beam=3.45, depth=2.85, sheer_bow=0.72, sheer_stern=0.62,
            cx=sx * 3.32, cz=0.0, y_keel=-ch_draft, transom_frac=0.56, bow_frac=0.38, flat_bottom=0.58,
        )
    ch_dy = 1.32
    # Heavy crossbeams & broad 22.8 x 10.2 m mother-barge main deck + nephrite Ward coupling hinges!
    for bz in np.linspace(-10.2, 10.2, 9):
        ch_hull.add_box("fb_kauri_spar", (10.20, 0.30, 0.34), center=(0.0, ch_dy - 0.12, float(bz)))
    ch_hull.add_box("fb_cypress_deck", (9.95, 0.12, 22.2), center=(0.0, ch_dy + 0.08, 0.0))
    for sx in (-1.0, 1.0):
        for hz in (-7.2, 0.0, 7.2):
            _add_nephrite_coupling_hinge(ch_hull, sx * 5.04, ch_dy - 0.04, hz, sx)

    # Central Raised Sawn-Nephrite & Paktong Rain-Cistern Tank (`w = 3.6 m, l = 13.6 m, h = 1.45 m`) + Paktong Spigots!
    ch_hull.add_box("fb_tarred_cypress", (3.65, 1.42, 13.6), center=(0.0, ch_dy + 0.84, -0.40))
    ch_hull.add_box("fb_sawn_nephrite", (3.78, 0.22, 13.75), center=(0.0, ch_dy + 1.60, -0.40))
    ch_hull.add_box("fb_paktong_scale", (3.72, 0.36, 13.68), center=(0.0, ch_dy + 0.32, -0.40))
    # 12 Brushed Paktong Freshwater Rationing Spigots + Nephrite Drip-Basins along Port & Starboard Cistern Flanks!
    for sx in (-1.0, 1.0):
        ch_hull.add_box("fb_sawn_nephrite", (0.42, 0.18, 12.4), center=(sx * 2.08, ch_dy + 0.22, -0.40))
        for sz_sp in np.linspace(-5.2, 4.4, 6):
            z_sp = float(sz_sp)
            ch_hull.add_cylinder("fb_paktong_bright", 0.055, 0.045, 0.34, axis="x", n_seg=8, center=(sx * 1.98, ch_dy + 0.78, z_sp))
            ch_hull.add_tube_between("fb_paktong_bright", (sx * 2.12, ch_dy + 0.78, z_sp), (sx * 2.18, ch_dy + 0.58, z_sp), 0.036, 0.028, n_seg=7)
            ch_hull.add_box("fb_cast_bronze", (0.05, 0.16, 0.05), center=(sx * 2.04, ch_dy + 0.90, z_sp))

    # Terraced Floating `scurvygrass` & Edible-Kelp Garden Planter Beds (Port/Starboard Wings & Fore/Aft Terraces!)
    garden_boxes = [
        (-3.55, -0.40, 2.25, 12.6),
        ( 3.55, -0.40, 2.25, 12.6),
        (-2.20,  8.35, 3.60,  3.4),
        ( 2.20,  8.35, 3.60,  3.4),
        ( 0.00, -8.85, 6.20,  2.8),
    ]
    for gx, gz, gw, gl in garden_boxes:
        ch_hull.add_box("fb_tarred_cypress", (gw, 0.42, gl), center=(gx, ch_dy + 0.34, gz))
        ch_hull.add_box("fb_sawn_nephrite", (gw + 0.08, 0.08, gl + 0.08), center=(gx, ch_dy + 0.56, gz))
        ch_hull.add_box("fb_scurvygrass_bed", (gw - 0.22, 0.18, gl - 0.22), center=(gx, ch_dy + 0.58, gz))

    # Monumental Inward-Sloping V-Butterfly Monsoon Rain-Catchment Awning (`y_outer = +7.45 m`, `y_valley = +4.85 m`,
    # plus forward storm-mast reaching `y = +9.55 m` -> exact `11.20 m` height from `y_keel = -1.65 m`!)
    y_val = ch_dy + 3.55
    y_wing = ch_dy + 6.05
    # Central overhead sawn-nephrite & paktong rain-collecting aqueduct trough + downspouts into cistern!
    ch_hull.add_box("fb_paktong_bright", (0.68, 0.34, 15.2), center=(0.0, y_val - 0.12, -0.40))
    ch_hull.add_box("fb_sawn_nephrite", (0.52, 0.22, 15.0), center=(0.0, y_val + 0.04, -0.40))
    for dz_p in (-5.6, -0.4, 4.8):
        ch_hull.add_cylinder("fb_paktong_bright", 0.14, 0.14, y_val - (ch_dy + 1.65), n_seg=10,
                             center=(0.0, 0.5 * (y_val + ch_dy + 1.65), dz_p))
        for sx in (-1.0, 1.0):
            ch_hull.add_tube_between("fb_kauri_spar", (sx * 4.65, ch_dy + 0.14, dz_p), (sx * 5.12, y_wing, dz_p), 0.14, 0.10, n_seg=9)
            ch_hull.add_tube_between("fb_kauri_spar", (sx * 1.75, ch_dy + 1.65, dz_p), (sx * 5.12, y_wing, dz_p), 0.10, 0.08, n_seg=8)
            ch_hull.add_tube_between("fb_kauri_spar", (0.0, y_val - 0.10, dz_p), (sx * 5.12, y_wing, dz_p), 0.11, 0.085, n_seg=8)

    for sx in (-1.0, 1.0):
        p00 = (0.0, y_val + 0.06, -8.05)
        p10 = (sx * 5.22, y_wing, -8.05)
        p11 = (sx * 5.22, y_wing,  7.25)
        p01 = (0.0, y_val + 0.06,  7.25)
        P_bf = np.array([p00, p10, p11, p01] if sx > 0 else [p10, p00, p01, p11], dtype=np.float32)
        fn_bf = np.cross(P_bf[1] - P_bf[0], P_bf[2] - P_bf[0])
        fn_bf /= max(1e-8, float(np.linalg.norm(fn_bf)))
        N_bf = np.repeat(fn_bf[None, :], 4, axis=0).astype(np.float32)
        UV_bf = np.array([[0.0, 6.0], [3.2, 6.0], [3.2, 0.0], [0.0, 0.0]], dtype=np.float32)
        ch_hull.add_raw("fb_catechu_awning", P_bf, N_bf, UV_bf, np.array([0, 1, 2, 0, 2, 3], dtype=np.uint32))
        bs_under = P_bf - fn_bf * 0.022
        ch_hull.add_raw("fb_kelp_oilskin", bs_under, -N_bf, UV_bf, np.array([0, 2, 1, 0, 3, 2], dtype=np.uint32))

    # Forward steadying mast reaching `y = +9.55 m` (`11.20 m` total height from `-1.65 m` keel!)
    ch_hull.add_cylinder("fb_kauri_spar", 0.15, 0.09, 8.02, n_seg=12, center=(0.0, ch_dy + 4.08, 8.95))
    ch_hull.add_sphere("fb_sawn_nephrite", 0.15, center=(0.0, 9.40, 8.95), n_seg=12, n_rings=8)

    ch_sail = MultiMatMeshBuilder("arkCisternHulk_sail", mats)
    ch_sail.add_cylinder("fb_kauri_spar", 0.075, 0.055, 5.6, axis="x", n_seg=8, center=(0.0, 1.85, 0.0))
    _add_sail_sheet(ch_sail, "fb_catechu_awning", 5.2, 3.6, 0.44, center=(0.0, 0.0, 0.14), top_taper=0.88, fore_aft=False)

    ch_sweep = MultiMatMeshBuilder("arkCisternHulk_sweep", mats)
    for sx in (-3.32, 3.32):
        ch_sweep.add_tube_between("fb_kauri_spar", (sx, 0.45, 0.0), (sx, -1.15, -2.15), 0.075, 0.052, n_seg=8)
        ch_sweep.add_box("fb_paktong_bright", (0.09, 0.65, 1.15), center=(sx, -1.25, -2.35))

    ch_cargo = MultiMatMeshBuilder("arkCisternHulk_carboys", mats)
    for cx_c in (-1.45, 0.0, 1.45):
        for cz_c in (6.8, 7.6):
            ch_cargo.add_cylinder("fb_paktong_bright", 0.28, 0.30, 0.56, n_seg=12, center=(cx_c, 0.28, cz_c))
            ch_cargo.add_sphere("fb_kelp_oilskin", 0.25, center=(cx_c, 0.42, cz_c), scale_xyz=(1.0, 1.25, 1.0))

    roots.append(SceneNodeSpec("arkCisternHulk", visual=ch_hull, children=[
        SceneNodeSpec("Pivot_YardSail", visual=ch_sail, translation=(0.0, ch_dy + 5.65, 9.05)),
        SceneNodeSpec("Pivot_SteeringSweep", visual=ch_sweep, translation=(0.0, ch_dy + 0.55, -9.05)),
        SceneNodeSpec("Slot_Cargo_FreshwaterCarboys", visual=ch_cargo, translation=(0.0, ch_dy + 0.14, 0.0)),
        SceneNodeSpec("arkCisternHulk_deck-convcolonly", collider=build_convex_box_collider((9.8, 0.30, 22.0), y0=ch_dy - 0.14, cx=0.0, cz=0.0)),
    ]))

    # ==========================================================================
    # 4. `arkBarterLighter` — 12.8 x 4.4 x 5.2 m (`draft = 0.75 m`) Double-Ended
    #    Paktong-Sheathed Farport-Boom & Copper-Tarn Contactless Dumb-Barter Lighter.
    # ==========================================================================
    bl_hull = MultiMatMeshBuilder("arkBarterLighter_hull", mats)
    bl_draft = 0.75
    _add_offset_hull_shell(
        bl_hull, "fb_paktong_scale", "fb_cypress_deck", "fb_paktong_bright",
        length=12.55, beam=4.32, depth=1.52, sheer_bow=0.62, sheer_stern=0.62,
        cx=0.0, cz=0.0, y_keel=-bl_draft, transom_frac=0.04, bow_frac=0.04, flat_bottom=0.52,
    )
    bl_dy = 0.58
    # Heavy beach-grounding paktong surf-skids under flat bottom + double-ended quarantine bumper fenders!
    for sx in (-1.15, 1.15):
        bl_hull.add_box("fb_paktong_bright", (0.18, 0.14, 9.6), center=(sx, -bl_draft + 0.07, 0.0))
    for sz_end in (-1.0, 1.0):
        bl_hull.add_torus("fb_coir_cordage", 0.38, 0.095, n_maj=14, n_min=7, axis="y", offset=(0.0, bl_dy + 0.52, sz_end * 6.02))
    # Midships Unwritten Catechu-Cord & Nephrite Dumb-Barter Tally Frame (`fb_tally_board`)!
    bl_hull.add_box("fb_kauri_spar", (1.58, 1.32, 0.14), center=(0.0, bl_dy + 0.76, -1.85))
    bl_hull.add_quad_panel("fb_tally_board", 1.42, 1.16, center=(0.0, bl_dy + 0.78, -1.76), double_sided=False)
    bl_hull.add_quad_panel("fb_tally_board", 1.42, 1.16, center=(0.0, bl_dy + 0.78, -1.94), rot=rot_y(math.pi), double_sided=False)
    # Sheerlegs step A-frame pedestal & nephrite counterweight bollard (`z = +0.65`)
    for sx in (-1.35, 1.35):
        bl_hull.add_box("fb_paktong_bright", (0.36, 0.28, 0.44), center=(sx, bl_dy + 0.18, 0.65))
    bl_hull.add_cylinder("fb_kauri_spar", 0.20, 0.20, 2.55, axis="x", n_seg=12, center=(0.0, bl_dy + 0.48, -0.55))
    bl_hull.add_cylinder("fb_coir_cordage", 0.25, 0.25, 1.25, axis="x", n_seg=12, center=(0.0, bl_dy + 0.48, -0.55))

    # Long Contactless Cargo-Swap Sheerlegs Boom (`Pivot_WinchBoom`, reaching `y = +4.45 m` -> `5.20 m` total H!)
    bl_boom = MultiMatMeshBuilder("arkBarterLighter_sheerlegs", mats)
    apex_bl = (0.0, 3.68, 3.85)
    for sx in (-1.35, 1.35):
        bl_boom.add_tube_between("fb_kauri_spar", (sx, 0.0, 0.0), apex_bl, 0.115, 0.075, n_seg=9)
    # Backstay & counterweight arm extending aft + suspended dumb-barter paktong cargo tray!
    bl_boom.add_tube_between("fb_paktong_bright", apex_bl, (0.0, 1.15, -2.85), 0.065, 0.055, n_seg=8)
    bl_boom.add_sphere("fb_sawn_nephrite", 0.26, center=(0.0, 1.05, -2.95), n_seg=12, n_rings=8)
    bl_boom.add_box("fb_paktong_bright", (0.32, 0.28, 0.36), center=apex_bl)
    bl_boom.add_tube_between("fb_coir_cordage", apex_bl, (0.0, 1.15, 3.85), 0.026, 0.026, n_seg=6)
    bl_boom.add_box("fb_paktong_bright", (1.15, 0.12, 1.15), center=(0.0, 1.08, 3.85))
    for sx_t in (-0.52, 0.52):
        for sz_t in (-0.52, 0.52):
            bl_boom.add_tube_between("fb_coir_cordage", (0.0, 1.82, 3.85), (sx_t, 1.12, 3.85 + sz_t), 0.018, 0.018, n_seg=5)

    bl_children: List[SceneNodeSpec] = [
        SceneNodeSpec("Pivot_WinchBoom", visual=bl_boom, translation=(0.0, bl_dy + 0.06, 0.65)),
    ]
    for oi, (ox, oz) in enumerate(((-1.92, -2.4), (1.92, -2.4), (-1.92, 2.0), (1.92, 2.0))):
        oar_mb = MultiMatMeshBuilder(f"arkBarterLighter_oar_{oi}", mats)
        sx_o = -1.0 if ox < 0 else 1.0
        oar_mb.add_tube_between("fb_kauri_spar", (0.0, 0.16, 0.0), (sx_o * 0.22, -0.78, -2.15), 0.044, 0.030, n_seg=7)
        oar_mb.add_box("fb_paktong_bright", (0.18, 0.28, 0.62), center=(sx_o * 0.24, -0.84, -2.35))
        bl_children.append(SceneNodeSpec(f"Pivot_Oar_{oi}", visual=oar_mb, translation=(ox, bl_dy + 0.32, oz)))

    bl_sweep = MultiMatMeshBuilder("arkBarterLighter_sweep", mats)
    bl_sweep.add_tube_between("fb_kauri_spar", (0.0, 0.30, 0.0), (0.0, -0.75, -1.45), 0.052, 0.036, n_seg=8)
    bl_sweep.add_box("fb_paktong_bright", (0.07, 0.42, 0.82), center=(0.0, -0.82, -1.62))
    bl_children.append(SceneNodeSpec("Pivot_SteeringSweep", visual=bl_sweep, translation=(0.0, bl_dy + 0.42, -4.35)))

    bl_cargo = MultiMatMeshBuilder("arkBarterLighter_cargo", mats)
    for cx_b in (-0.82, 0.82):
        # Sawn-nephrite cradle stacked with notched silvery paktong ingots + seve-bleue batik bolts!
        bl_cargo.add_box("fb_sawn_nephrite", (0.86, 0.16, 1.12), center=(cx_b, 0.08, 2.15))
        for iy in range(3):
            bl_cargo.add_box("fb_paktong_bright", (0.68 - 0.08 * iy, 0.12, 0.92), center=(cx_b, 0.22 + 0.12 * iy, 2.15))
        bl_cargo.add_cylinder("fb_seve_batik", 0.20, 0.20, 0.95, axis="z", n_seg=12, center=(cx_b, 0.22, -3.35))
    bl_children.append(SceneNodeSpec("Slot_Cargo_PaktongBarterSwap", visual=bl_cargo, translation=(0.0, bl_dy + 0.10, 0.0)))
    bl_children.append(SceneNodeSpec("arkBarterLighter_deck-convcolonly", collider=build_convex_box_collider((3.85, 0.24, 11.2), y0=bl_dy - 0.10, cx=0.0, cz=0.0)))
    roots.append(SceneNodeSpec("arkBarterLighter", visual=bl_hull, children=bl_children))

    # ==========================================================================
    # 5. `skByssusProa` — 7.6 x 3.2 x 5.4 m (`draft = 0.45 m`) Shore-Kin
    #    Pandan-Lugger Outrigger Canoe w/ Golden Sea-Byssus Net-Rack.
    # ==========================================================================
    sk_hull = MultiMatMeshBuilder("skByssusProa_hull", mats)
    sk_draft = 0.45
    _add_offset_hull_shell(
        sk_hull, "fb_kauri_spar", "fb_cypress_deck", "fb_paktong_bright",
        length=7.48, beam=1.18, depth=0.96, sheer_bow=0.46, sheer_stern=0.38,
        cx=-0.88, cz=0.0, y_keel=-sk_draft, transom_frac=0.03, bow_frac=0.02, flat_bottom=0.20,
    )
    sk_dy = 0.40
    # Asymmetric port/starboard outrigger `ama` float (`x = +1.36 m` -> total beam `3.20 m`!)
    sk_hull.add_lathe(
        "fb_kauri_spar",
        [(0.0, -2.95), (0.16, -2.25), (0.24, -0.95), (0.24, 0.95), (0.16, 2.25), (0.0, 3.02)],
        n_seg=12, axis="z", offset=(1.36, -0.02, 0.0),
    )
    for az in (-1.65, 1.55):
        sk_hull.add_polyline_taper(
            "fb_kauri_spar",
            [(-1.22, sk_dy + 0.06, az), (0.18, sk_dy + 0.26, az), (1.36, 0.20, az)],
            0.068, 0.045, n_seg=7,
        )
        sk_hull.add_torus("fb_coir_cordage", 0.075, 0.020, n_maj=10, n_min=5, axis="z", offset=(1.36, 0.18, az))
    for sx_p in np.linspace(-0.35, 0.78, 5):
        sk_hull.add_box("fb_cypress_deck", (0.15, 0.048, 3.35), center=(float(sx_p), sk_dy + 0.22, -0.05))
    # Kauri mast reaching `y = +4.95 m` -> `5.40 m` total height from `-0.45 m` keel!
    sk_hull.add_cylinder("fb_kauri_spar", 0.072, 0.044, 4.52, n_seg=10, center=(-0.88, sk_dy + 2.28, 0.65))
    sk_hull.add_sphere("fb_whalebone", 0.085, center=(-0.88, 4.91, 0.65), n_seg=10, n_rings=6)

    sk_sail = MultiMatMeshBuilder("skByssusProa_pandan_sail", mats)
    sk_sail.add_tube_between("fb_kauri_spar", (0.0, -1.35, -1.15), (0.0, 1.72, 1.25), 0.042, 0.026, n_seg=8)
    sk_sail.add_tube_between("fb_kauri_spar", (0.0, -1.45, -1.10), (0.0, -0.85, 1.35), 0.038, 0.026, n_seg=8)
    _add_sail_sheet(sk_sail, "sk_pandan_lug_sail", 2.35, 3.05, 0.30, center=(0.07, 0.12, 0.06), top_taper=0.68, fore_aft=True)

    sk_pad = MultiMatMeshBuilder("skByssusProa_paddle", mats)
    sk_pad.add_tube_between("fb_kauri_spar", (0.0, 0.24, 0.0), (0.0, -0.58, -0.92), 0.038, 0.026, n_seg=7)
    sk_pad.add_box("fb_kauri_spar", (0.045, 0.32, 0.62), center=(0.0, -0.64, -1.06))

    # Golden `sea-byssus` Net-Rack & Pinna Mussel Harvest Frame (`Slot_Cargo_ByssusNets`)!
    sk_nets = MultiMatMeshBuilder("skByssusProa_byssus_nets", mats)
    for sz_r in (-1.45, 1.25):
        sk_nets.add_tube_between("fb_kauri_spar", (-0.28, 0.0, sz_r), (0.22, 1.08, sz_r), 0.035, 0.028, n_seg=7)
        sk_nets.add_tube_between("fb_kauri_spar", ( 0.68, 0.0, sz_r), (0.22, 1.08, sz_r), 0.035, 0.028, n_seg=7)
    sk_nets.add_tube_between("fb_kauri_spar", (0.22, 1.06, -1.52), (0.22, 1.06, 1.32), 0.036, 0.036, n_seg=8)
    # Draped shimmering golden `sea-byssus` skeins & woven net curtains + pandan mussel baskets!
    _add_sail_sheet(sk_nets, "fb_golden_byssus", 2.45, 0.88, 0.16, center=(0.22, 0.60, -0.10), top_taper=0.96, fore_aft=True)
    for hs_z in (-0.95, -0.30, 0.35, 0.95):
        sk_nets.add_torus("fb_golden_byssus", 0.15, 0.048, n_maj=12, n_min=6, axis="x", offset=(0.22, 0.96, hs_z))
    sk_nets.add_cylinder("fb_pandan_basket", 0.22, 0.28, 0.34, n_seg=10, center=(-0.88, 0.18, -1.85))
    sk_nets.add_sphere("fb_golden_byssus", 0.20, center=(-0.88, 0.36, -1.85), scale_xyz=(1.0, 0.55, 1.0))

    roots.append(SceneNodeSpec("skByssusProa", visual=sk_hull, children=[
        SceneNodeSpec("Pivot_LateenYard", visual=sk_sail, translation=(-0.88, sk_dy + 2.75, 0.65)),
        SceneNodeSpec("Pivot_Paddle", visual=sk_pad, translation=(-0.55, sk_dy + 0.26, -2.35)),
        SceneNodeSpec("Slot_Cargo_ByssusNets", visual=sk_nets, translation=(0.0, sk_dy + 0.24, 0.0)),
        SceneNodeSpec("skByssusProa_deck-convcolonly", collider=build_convex_box_collider((2.45, 0.20, 6.2), y0=sk_dy, cx=-0.12, cz=0.0)),
    ]))

    tot_tris, tot_bytes, stats = export_pbr_setpieces_glb(
        OUT_VESSELS_GLB, "FleetbornDeepWardVessels", roots, mats,
        "godot/tools/build_fleetborn_vessels_and_fauna.py#vessels",
    )
    assert_glb_100pct_pbr(OUT_VESSELS_GLB)
    for r_nm, r_tr, bmin, bmax in stats:
        dims = bmax - bmin
        print(f"  [VESSEL] {r_nm:<18} | {r_tr:6d} tris | L={dims[2]:5.2f}m W={dims[0]:5.2f}m H={dims[1]:5.2f}m | y=[{bmin[1]:+5.2f}, {bmax[1]:+5.2f}]")
    print(f"  [OK] Exported {OUT_VESSELS_GLB.name} ({tot_bytes / (1024 * 1024):.2f} MiB, {tot_tris} tris)")


# ==============================================================================
# PART 2: 2 RIGGED PELAGIC SPECIES (`fleetborn_pelagic_fauna_rigged.glb`)
# ==============================================================================

PELAGIC_FAUNA_TILES: Dict[str, Tuple[float, float, float, float]] = {
    "eye_porpoise_indigo":  (0.00, 0.00, 0.25, 0.25),
    "eye_manta_abyssal":    (0.25, 0.00, 0.50, 0.25),
    "porpoise_dorsal_flank":(0.50, 0.00, 0.75, 0.25),
    "porpoise_pearl_belly": (0.75, 0.00, 1.00, 0.25),
    "manta_dorsal_biolume": (0.00, 0.25, 0.50, 0.75),
    "manta_ventral_gills":  (0.50, 0.25, 1.00, 0.75),
    "fin_fluke_slate":      (0.00, 0.75, 0.50, 1.00),
    "melon_cephalic_skin":  (0.50, 0.75, 1.00, 1.00),
}
map_pelagic_uv = BR.make_uv_mapper(PELAGIC_FAUNA_TILES, pad=0.008)


def _paint_cetacean_indigo_eye(tw: int, th: int, iris_rgb: Tuple[float, float, float]) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Skull-proud wet `rough = 0.04` 3D pelagic cetacean/mobulid gaze eye w/ deep indigo-obsidian iris & dual sky catchlights."""
    yy = np.broadcast_to(np.linspace(-1.0, 1.0, th)[:, None], (th, tw))
    xx = np.broadcast_to(np.linspace(-1.0, 1.0, tw)[None, :], (th, tw))
    rr = np.sqrt(xx * xx + yy * yy)
    rim = np.array([0.16, 0.15, 0.22])[None, None, :]
    iris = np.asarray(iris_rgb, dtype=np.float64)[None, None, :] * (
        0.82 + 0.34 * np.clip(1.0 - np.abs(rr - 0.56) * 3.4, 0.0, 1.0)
    )[:, :, None]
    pupil = np.array([0.020, 0.024, 0.038])[None, None, :]
    w_iris = 1.0 - BR.smoothstep(0.74, 0.86, rr)
    w_pup = 1.0 - BR.smoothstep(0.44, 0.54, rr)
    alb = rim * (1.0 - w_iris)[:, :, None] + iris * w_iris[:, :, None]
    alb = alb * (1.0 - w_pup)[:, :, None] + pupil * w_pup[:, :, None]
    c1 = np.exp(-(((xx + 0.24) / 0.14) ** 2 + ((yy + 0.26) / 0.11) ** 2))
    c2 = np.exp(-(((xx - 0.22) / 0.07) ** 2 + ((yy - 0.20) / 0.06) ** 2))
    catch = np.clip(c1 + 0.65 * c2, 0.0, 1.0)
    alb = alb * (1.0 - catch)[:, :, None] + np.array([0.98, 0.99, 1.00])[None, None, :] * catch[:, :, None]
    hgt = 0.5 + 0.20 * np.clip(1.0 - rr, 0.0, 1.0)
    rgh = np.full((th, tw), 0.04, dtype=np.float64)
    return alb, hgt, rgh


def build_pelagic_fauna_atlas() -> Tuple[bytes, bytes, bytes, bytes]:
    """Synthesizes a 1024x1024 3-map PBR + Emissive atlas sampling `skin.sky-ray` & `leather.shagreen.rayskin` with:
       - Strictly `rough = 0.04` 3D glossy gaze eye tiles (`eye_porpoise_indigo`, `eye_manta_abyssal`)
       - Fine 72-freq wet dermal micro-grain (ZERO coarse 24-wave corduroy!)
       - Bioluminescent cyan-teal frost-coral spots & chevrons on `manta_dorsal_biolume`.
    """
    S = 1024
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    emissive = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.22, dtype=np.float64)
    metal = np.zeros((S, S), dtype=np.float64)
    ao = np.ones((S, S), dtype=np.float64)

    def put_rect(u0: float, v0: float, u1: float, v1: float, alb, hgt, rgh, met=0.0, emi=None, tile_ao=None):
        x0, y0, x1, y1 = int(round(u0 * S)), int(round(v0 * S)), int(round(u1 * S)), int(round(v1 * S))
        albedo[y0:y1, x0:x1] = np.clip(alb, 0.01, 0.99)
        height[y0:y1, x0:x1] = hgt
        rough[y0:y1, x0:x1] = np.clip(rgh, 0.04, 0.99)
        metal[y0:y1, x0:x1] = np.clip(met, 0.0, 1.0)
        if emi is not None:
            emissive[y0:y1, x0:x1] = np.clip(emi, 0.0, 1.0)
        if tile_ao is not None:
            ao[y0:y1, x0:x1] = np.clip(tile_ao, 0.45, 1.0)

    # 1. `eye_porpoise_indigo` & `eye_manta_abyssal` (`256x256`, `rough = 0.04`!)
    ea0, eh0, er0 = _paint_cetacean_indigo_eye(256, 256, (0.20, 0.26, 0.46))
    put_rect(0.00, 0.00, 0.25, 0.25, ea0, eh0, er0)
    ea1, eh1, er1 = _paint_cetacean_indigo_eye(256, 256, (0.16, 0.44, 0.54))
    put_rect(0.25, 0.00, 0.50, 0.25, ea1, eh1, er1)

    # 2. `porpoise_dorsal_flank` & `porpoise_pearl_belly` (`256x256`)
    yy2 = np.broadcast_to(np.linspace(0.0, 1.0, 256)[:, None], (256, 256))
    xx2 = np.broadcast_to(np.linspace(0.0, 1.0, 256)[None, :], (256, 256))
    fa2 = BR._fbm(256, 256, [(18, 18, 0.55), (48, 48, 0.45)], 9401)
    dermal_72 = 0.5 + 0.5 * np.cos(xx2 * TAU * 72.0 + 2.0 * fa2) * np.cos(yy2 * TAU * 72.0 - 2.0 * fa2)
    lib_ray_256 = BR._load_lib_rgb("skin.sky-ray", 256, 256)
    # Countershaded slate-indigo dorsal -> seve-bleue flank wave -> pearl-silver ventral
    w_flank = BR.smoothstep(0.54, 0.78, yy2 + 0.08 * np.sin(xx2 * TAU * 2.0))
    c_dors = np.array([0.15, 0.20, 0.31])[None, None, :] * (0.88 + 0.18 * dermal_72[:, :, None])
    c_seve = np.array([0.26, 0.42, 0.56])[None, None, :] * (0.90 + 0.15 * dermal_72[:, :, None])
    c_pear = np.array([0.84, 0.86, 0.89])[None, None, :] * (0.92 + 0.12 * dermal_72[:, :, None])
    porp_d = c_dors * (1.0 - w_flank)[:, :, None] + c_seve * w_flank[:, :, None]
    if lib_ray_256 is not None:
        porp_d = 0.76 * porp_d + 0.24 * (lib_ray_256 * np.array([0.65, 0.78, 1.05])[None, None, :])
    put_rect(0.50, 0.00, 0.75, 0.25, porp_d, 0.12 * dermal_72, 0.14)
    put_rect(0.75, 0.00, 1.00, 0.25, c_pear, 0.09 * dermal_72, 0.16)

    # 3. `manta_dorsal_biolume` (`512x512` — deep indigo shagreen + glowing `#5ef4ff` frost-coral spots & chevrons!)
    tw5 = th5 = 512
    yy5 = np.broadcast_to(np.linspace(0.0, 1.0, th5)[:, None], (th5, tw5))
    xx5 = np.broadcast_to(np.linspace(0.0, 1.0, tw5)[None, :], (th5, tw5))
    fa5 = BR._fbm(th5, tw5, [(18, 18, 0.55), (52, 52, 0.45)], 9405)
    shagreen_84 = 0.5 + 0.5 * np.cos(xx5 * TAU * 84.0 + 2.2 * fa5) * np.cos(yy5 * TAU * 84.0 - 2.2 * fa5)
    lib_shag = BR._load_lib_rgb("leather.shagreen.rayskin", tw5, th5)
    manta_base = np.array([0.11, 0.14, 0.26])[None, None, :] * (0.84 + 0.24 * shagreen_84[:, :, None])
    if lib_shag is not None:
        manta_base = 0.72 * manta_base + 0.28 * (lib_shag * np.array([0.45, 0.58, 0.95])[None, None, :])

    im_bio = Image.new("RGB", (tw5, th5), (0, 0, 0))
    dbio = ImageDraw.Draw(im_bio)
    rng_m = np.random.default_rng(9411)
    # Shoulder chevron saddlebars + scattered bioluminescent cyan-indigo trench ocelli!
    for s_ch in (-1, 1):
        cx_c = tw5 // 2 + s_ch * 105
        dbio.polygon([(cx_c, 92), (cx_c + s_ch * 88, 168), (cx_c + s_ch * 64, 212), (cx_c, 146)], fill=(68, 224, 242))
    for _ in range(64):
        sx_m = float(rng_m.uniform(34, tw5 - 34))
        sy_m = float(rng_m.uniform(44, th5 - 44))
        rr_m = float(rng_m.uniform(5.0, 14.0))
        dbio.ellipse([sx_m - rr_m, sy_m - rr_m, sx_m + rr_m, sy_m + rr_m], fill=(76, 236, 248))
        if rr_m > 9.5:
            dbio.ellipse([sx_m - rr_m * 0.45, sy_m - rr_m * 0.45, sx_m + rr_m * 0.45, sy_m + rr_m * 0.45], fill=(22, 34, 68))
    bio_arr = np.asarray(im_bio, dtype=np.float64) / 255.0
    bio_w = np.clip(bio_arr.max(axis=-1, keepdims=True), 0.0, 1.0)
    manta_alb = manta_base * (1.0 - 0.78 * bio_w) + bio_arr * 0.92
    put_rect(0.00, 0.25, 0.50, 0.75, manta_alb, 0.20 * shagreen_84 + 0.12 * bio_w[..., 0], 0.18, emi=bio_arr * 0.58)

    # 4. `manta_ventral_gills` (`512x512` — pearlescent white-lilac belly w/ 5 paired anatomical branchial gill slits!)
    im_vg = Image.new("RGB", (tw5, th5), (226, 230, 238))
    im_vgh = Image.new("L", (tw5, th5), 140)
    dvg = ImageDraw.Draw(im_vg)
    dvgh = ImageDraw.Draw(im_vgh)
    for gi in range(5):
        gy = 148 + gi * 44
        for s_g in (-1, 1):
            x_in = tw5 // 2 + s_g * 36
            x_out = tw5 // 2 + s_g * 146
            dvg.line([(x_in, gy), (x_out, gy + 16)], fill=(64, 58, 86), width=10)
            dvgh.line([(x_in, gy), (x_out, gy + 16)], fill=48, width=12)
    vg_alb = (np.asarray(im_vg, dtype=np.float64) / 255.0) * (0.92 + 0.10 * shagreen_84[:, :, None])
    vg_hgt = (np.asarray(im_vgh, dtype=np.float64) / 255.0) * 0.34 + 0.08 * shagreen_84
    put_rect(0.50, 0.25, 1.00, 0.75, vg_alb, vg_hgt, 0.18)

    # 5. `fin_fluke_slate` & `melon_cephalic_skin` (`512x256`)
    yy_b = np.broadcast_to(np.linspace(0.0, 1.0, 256)[:, None], (256, 512))
    xx_b = np.broadcast_to(np.linspace(0.0, 1.0, 512)[None, :], (256, 512))
    fin_rays = 0.5 + 0.5 * np.sin(xx_b * TAU * 48.0)
    fin_alb = np.array([0.14, 0.18, 0.29])[None, None, :] * (0.84 + 0.22 * fin_rays[:, :, None])
    put_rect(0.00, 0.75, 0.50, 1.00, fin_alb, 0.18 * fin_rays, 0.16)

    melon_alb = (
        np.array([0.22, 0.30, 0.44])[None, None, :] * (1.0 - 0.55 * yy_b[:, :, None])
        + np.array([0.74, 0.78, 0.84])[None, None, :] * (0.55 * yy_b[:, :, None])
    )
    put_rect(0.50, 0.75, 1.00, 1.00, melon_alb, 0.10 * fin_rays, 0.14)

    nrm_rgb, orm_rgb = BR._height_to_normal_and_orm(height, rough, metal, ao=ao, strength=2.0)
    return BR._encode_jpg(albedo, 92), BR._encode_jpg(nrm_rgb, 91), BR._encode_jpg(orm_rgb, 91), BR._encode_jpg(emissive, 90)


def _assert_eye_seated(species_nm: str, eye_ctr: np.ndarray, radius: float, ref_pts: np.ndarray) -> None:
    dists = np.linalg.norm(ref_pts.astype(np.float64) - eye_ctr[None, :], axis=-1)
    min_d = float(dists.min())
    assert min_d <= radius * 1.45 + 0.015, f"{species_nm}: eye at {eye_ctr} floating (min_d={min_d:.4f}, r={radius:.4f})!"


def build_fb_click_porpoise() -> Dict:
    """1. `fb_click_porpoise` (*Sounder-Hound Dolphin*, `2.4 m`) — Sacred echolocating dive-kin w/
    bulbous acoustic melon forehead dome, blowhole crease, sleek countershaded slate-indigo/pearl hide,
    falcate dorsal fin, hydrofoil pectoral flippers, horizontal flukes, & `rough = 0.04` 3D glossy gaze eyes."""
    Y = 0.36
    bones = [
        ("Pelvis",     None,         ( 0.00, Y,        -0.12)),
        ("Spine",      "Pelvis",     ( 0.00, Y + 0.02,  0.22)),
        ("Chest",      "Spine",      ( 0.00, Y + 0.02,  0.54)),
        ("Neck1",      "Chest",      ( 0.00, Y + 0.01,  0.76)),
        ("Head",       "Neck1",      ( 0.00, Y + 0.01,  0.92)),
        ("Melon",      "Head",       ( 0.00, Y + 0.09,  1.02)),
        ("Jaw",        "Head",       ( 0.00, Y - 0.06,  1.00)),
        ("DorsalFin",  "Spine",      ( 0.00, Y + 0.22,  0.06)),
        ("PectL_Base", "Chest",      ( 0.19, Y - 0.11,  0.52)),
        ("PectL_Tip",  "PectL_Base", ( 0.42, Y - 0.24,  0.34)),
        ("PectR_Base", "Chest",      (-0.19, Y - 0.11,  0.52)),
        ("PectR_Tip",  "PectR_Base", (-0.42, Y - 0.24,  0.34)),
        ("Tail1",      "Pelvis",     ( 0.00, Y - 0.01, -0.46)),
        ("Tail2",      "Tail1",      ( 0.00, Y - 0.02, -0.78)),
        ("Tail3",      "Tail2",      ( 0.00, Y - 0.02, -1.02)),
        ("FlukeL",     "Tail3",      ( 0.16, Y - 0.02, -1.12)),
        ("FlukeR",     "Tail3",      (-0.16, Y - 0.02, -1.12)),
    ]
    bnames = [b[0] for b in bones]
    acc = BR.SkinnedBuilder(bnames, map_pelagic_uv)

    # Streamlined countershaded cetacean fuselage (`z = -1.12 .. +1.20` -> `2.40 m` total w/ flukes!)
    body_c = BR.catmull_rom([
        [0.0, Y - 0.02, -1.08, 0.024, 0.042],
        [0.0, Y - 0.02, -0.82, 0.058, 0.092],
        [0.0, Y - 0.01, -0.48, 0.135, 0.165],
        [0.0, Y + 0.01, -0.10, 0.215, 0.235],
        [0.0, Y + 0.02,  0.32, 0.245, 0.255],
        [0.0, Y + 0.02,  0.66, 0.215, 0.225],
        [0.0, Y + 0.01,  0.90, 0.155, 0.168],
        [0.0, Y - 0.02,  1.08, 0.082, 0.075],
        [0.0, Y - 0.03,  1.20, 0.032, 0.026],
    ], 58)
    acc.add_tube(
        body_c[:, :3], body_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Head", "Head", "Head"]),
        "porpoise_dorsal_flank", (0.04, 0.96), n_seg=28,
    )
    # Pearlescent ventral countershade belly-strip + lower echolocating mandible (`Jaw`)
    belly_c = BR.catmull_rom([
        [0.0, Y - 0.11, -0.46, 0.085, 0.055],
        [0.0, Y - 0.16,  0.10, 0.155, 0.082],
        [0.0, Y - 0.15,  0.56, 0.165, 0.085],
        [0.0, Y - 0.10,  0.88, 0.110, 0.058],
    ], 24)
    acc.add_tube(
        belly_c[:, :3], belly_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Tail1", "Pelvis", "Chest", "Head"]),
        "porpoise_pearl_belly", (0.06, 0.94), n_seg=18,
    )
    jaw_c = BR.catmull_rom([
        [0.0, Y - 0.06, 0.90, 0.092, 0.038],
        [0.0, Y - 0.06, 1.06, 0.058, 0.028],
        [0.0, Y - 0.05, 1.19, 0.026, 0.018],
    ], 12)
    acc.add_tube(jaw_c[:, :3], jaw_c[:, 3:5], "Jaw", "porpoise_pearl_belly", (0.10, 0.90), n_seg=12)

    # Prominent bulbous Sounder-Hound acoustic `Melon` dome + crescent blowhole valve on crown!
    melon_c = BR.catmull_rom([
        [0.0, Y + 0.09, 0.78, 0.125, 0.095],
        [0.0, Y + 0.12, 0.96, 0.132, 0.115],
        [0.0, Y + 0.08, 1.10, 0.088, 0.078],
        [0.0, Y + 0.02, 1.16, 0.042, 0.034],
    ], 18)
    acc.add_tube(melon_c[:, :3], melon_c[:, 3:5], "Melon", "melon_cephalic_skin", (0.06, 0.86), n_seg=18)
    acc.add_torus((0.0, Y + 0.185, 0.82), (0.0, 1.0, -0.15), 0.032, 0.008, "Head", "fin_fluke_slate", (0.10, 0.90), n_maj=12, n_min=6)

    # Skull-proud `rough = 0.04` 3D glossy cetacean gaze eyes!
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        ectr = acc.add_gaze_eye(
            s, (s * 0.142, Y + 0.025, 0.92), 0.026, "Head",
            "eye_porpoise_indigo", gaze_dir=(s * 0.86, 0.12, 0.49),
            eyelid_tile="porpoise_dorsal_flank", eyelid_sub=(0.08, 0.48), ref_pts=head_snap,
        )
        _assert_eye_seated("fb_click_porpoise", ectr, 0.026, head_snap)

    # Tall swept-back falcate `DorsalFin` (`y_max = Y + 0.36`!)
    P_dors = np.zeros((11, 7, 3), dtype=np.float64)
    for ir, u in enumerate(np.linspace(0.0, 1.0, 11)):
        h_f = 0.31 * u
        z_le = 0.22 - 0.26 * (u ** 1.35)
        z_te = -0.16 - 0.10 * (u ** 2.1) + 0.05 * math.sin(math.pi * u)
        for ic, vf in enumerate(np.linspace(0.0, 1.0, 7)):
            P_dors[ir, ic] = [0.0, Y + 0.20 + h_f, z_le * (1.0 - vf) + z_te * vf]
    acc.add_double_sheet(P_dors, "DorsalFin", "fin_fluke_slate", (0.06, 0.94), thick=0.018)

    # Hydrofoil `PectL` / `PectR` flippers
    for s, pre in ((1.0, "PectL"), (-1.0, "PectR")):
        fl_c = BR.catmull_rom([
            [s * 0.18, Y - 0.10, 0.54, 0.072, 0.026],
            [s * 0.32, Y - 0.19, 0.44, 0.085, 0.018],
            [s * 0.45, Y - 0.25, 0.30, 0.056, 0.012],
            [s * 0.51, Y - 0.26, 0.20, 0.022, 0.008],
        ], 14)
        acc.add_tube(fl_c[:, :3], fl_c[:, 3:5],
                     lambda u, p=pre: BR.chain_w(u, ["Chest", f"{p}_Base", f"{p}_Tip", f"{p}_Tip"]),
                     "fin_fluke_slate", (0.08, 0.92), n_seg=12)

    # Broad horizontal notched cetacean tail flukes (`FlukeL` & `FlukeR`, `z = -0.96..-1.20` -> `2.40 m` exact!)
    for s, fnm in ((1.0, "FlukeL"), (-1.0, "FlukeR")):
        P_flk = np.zeros((10, 7, 3), dtype=np.float64)
        for ir, u in enumerate(np.linspace(0.0, 1.0, 10)):
            fx = s * (0.015 + 0.34 * u)
            z_le = -0.96 - 0.18 * (u ** 1.25)
            z_te = -1.13 - 0.07 * math.sin(math.pi * u)
            for ic, vf in enumerate(np.linspace(0.0, 1.0, 7)):
                P_flk[ir, ic] = [fx, Y - 0.02, z_le * (1.0 - vf) + z_te * vf]
        if s < 0:
            P_flk = P_flk[:, ::-1, :]
        acc.add_double_sheet(P_flk, fnm, "fin_fluke_slate", (0.08, 0.92), thick=0.016)

    return BR.finalize_species_package(
        "fb_click_porpoise", "pelagic_porpoise", bones, acc, None, {}, [],
        target_L=2.40, target_H=0.62,
        clips=["idle_stand", "idle_swim", "walk_cycle", "walk", "swim_cycle", "moonpool_surface", "echolocate_click"],
        flying=False, stride_mps=2.85, min_tris=4200, max_tris=15000,
    )


def build_fb_drownlands_trench_ray() -> Dict:
    """2. `fb_drownlands_trench_ray` (*Brucite-Vent Manta Ray*, `3.1 m`) — Wide undulating pectoral wings
    (`3.10 m` span), paired forward cephalic horn-lobes, bioluminescent frost-coral flecked indigo dorsal skin,
    gill-slit ventral belly, slender whip tail (`3.10 m` nose-to-whip-tip), & `rough = 0.04` 3D glossy gaze eyes."""
    Y = 0.24
    bones = [
        ("DiscRoot",    None,          ( 0.00, Y,        0.10)),
        ("SpineFwd",    "DiscRoot",    ( 0.00, Y + 0.01, 0.56)),
        ("Head",        "SpineFwd",    ( 0.00, Y + 0.01, 0.90)),
        ("CephL_Base",  "Head",        ( 0.24, Y,        0.98)),
        ("CephL_Tip",   "CephL_Base",  ( 0.30, Y - 0.03, 1.34)),
        ("CephR_Base",  "Head",        (-0.24, Y,        0.98)),
        ("CephR_Tip",   "CephR_Base",  (-0.30, Y - 0.03, 1.34)),
        ("WingL_Inner", "DiscRoot",    ( 0.36, Y + 0.01, 0.24)),
        ("WingL_Mid",   "WingL_Inner", ( 0.78, Y + 0.02, 0.16)),
        ("WingL_Outer", "WingL_Mid",   ( 1.06, Y + 0.03, 0.04)),
        ("WingL_Tip",   "WingL_Outer", ( 1.39, Y + 0.04,-0.12)),
        ("WingR_Inner", "DiscRoot",    (-0.36, Y + 0.01, 0.24)),
        ("WingR_Mid",   "WingR_Inner", (-0.74, Y + 0.02, 0.16)),
        ("WingR_Outer", "WingR_Mid",   (-1.06, Y + 0.03, 0.04)),
        ("WingR_Tip",   "WingR_Outer", (-1.39, Y + 0.04,-0.12)),
        ("Tail1",       "DiscRoot",    ( 0.00, Y - 0.02,-0.52)),
        ("Tail2",       "Tail1",       ( 0.00, Y - 0.04,-1.14)),
        ("Tail3",       "Tail2",       ( 0.00, Y - 0.05,-1.74)),
    ]
    bnames = [b[0] for b in bones]
    acc = BR.SkinnedBuilder(bnames, map_pelagic_uv)

    # Central diamond-fusiform mobulid body disc (`z = -0.58 .. +1.02`, dorsal bioluminescent & ventral gill-slit belly)
    disc_c = BR.catmull_rom([
        [0.0, Y - 0.01, -0.56, 0.095, 0.052],
        [0.0, Y + 0.01, -0.18, 0.340, 0.115],
        [0.0, Y + 0.02,  0.26, 0.440, 0.145],
        [0.0, Y + 0.02,  0.66, 0.395, 0.125],
        [0.0, Y + 0.01,  0.96, 0.285, 0.075],
    ], 32)
    acc.add_tube(
        disc_c[:, :3], disc_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Tail1", "DiscRoot", "DiscRoot", "SpineFwd", "Head"]),
        "manta_dorsal_biolume", (0.04, 0.96), n_seg=26,
    )
    vent_c = BR.catmull_rom([
        [0.0, Y - 0.06, -0.36, 0.220, 0.042],
        [0.0, Y - 0.09,  0.22, 0.365, 0.055],
        [0.0, Y - 0.07,  0.74, 0.310, 0.045],
    ], 18)
    acc.add_tube(vent_c[:, :3], vent_c[:, 3:5],
                 lambda s: BR.chain_w(s, ["DiscRoot", "DiscRoot", "SpineFwd"]),
                 "manta_ventral_gills", (0.06, 0.94), n_seg=20)

    # Paired forward-curving unfurled cephalic horn-lobes (`CephL` & `CephR`, reaching `z = +1.35 m`!)
    for s, pre in ((1.0, "CephL"), (-1.0, "CephR")):
        ceph_c = BR.catmull_rom([
            [s * 0.24, Y + 0.01, 0.88, 0.082, 0.058],
            [s * 0.29, Y,        1.08, 0.072, 0.052],
            [s * 0.30, Y - 0.02, 1.24, 0.054, 0.040],
            [s * 0.25, Y - 0.03, 1.35, 0.024, 0.020],
        ], 16)
        acc.add_tube(ceph_c[:, :3], ceph_c[:, 3:5],
                     lambda u, p=pre: BR.chain_w(u, ["Head", f"{p}_Base", f"{p}_Tip", f"{p}_Tip"]),
                     "melon_cephalic_skin", (0.08, 0.92), n_seg=12)

    # Dorsolateral cephalic ocular bosses + `rough = 0.04` 3D glossy abyssal gaze eyes!
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.295, Y + 0.035, 0.93), (0.048, 0.042, 0.058), "Head", "manta_dorsal_biolume", (0.08, 0.45), n_lat=7, n_lon=10)
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        ectr = acc.add_gaze_eye(
            s, (s * 0.328, Y + 0.042, 0.94), 0.028, "Head",
            "eye_manta_abyssal", gaze_dir=(s * 0.88, 0.24, 0.41),
            eyelid_tile="manta_dorsal_biolume", eyelid_sub=(0.08, 0.42), ref_pts=head_snap,
        )
        _assert_eye_seated("fb_drownlands_trench_ray", ectr, 0.028, head_snap)

    # Wide 3.10 m Undulating Pectoral Wings (`x = -1.55 .. +1.55 m`!) w/ dorsal bioluminescence & ventral pearl sheet
    for s, pre in ((1.0, "WingL"), (-1.0, "WingR")):
        w_chain = ["DiscRoot", f"{pre}_Inner", f"{pre}_Mid", f"{pre}_Outer", f"{pre}_Tip"]
        nr, nc = 22, 12
        le_pts = BR.catmull_rom([
            [s * 0.26, Y + 0.02,  0.86],
            [s * 0.62, Y + 0.025, 0.56],
            [s * 1.04, Y + 0.035, 0.22],
            [s * 1.39, Y + 0.045,-0.14],
        ], nr)
        te_pts = BR.catmull_rom([
            [s * 0.16, Y - 0.01, -0.48],
            [s * 0.54, Y + 0.005,-0.32],
            [s * 0.98, Y + 0.02, -0.24],
            [s * 1.39, Y + 0.045,-0.17],
        ], nr)
        P_top = np.zeros((nr, nc, 3), dtype=np.float64)
        P_bot = np.zeros((nr, nc, 3), dtype=np.float64)
        W_wing = [[BR.chain_w(ir / float(nr - 1), w_chain) for _ in range(nc)] for ir in range(nr)]
        for ir in range(nr):
            u_span = ir / float(nr - 1)
            max_thk = 0.085 * ((1.0 - u_span) ** 1.25) + 0.010
            for ic, vf in enumerate(np.linspace(0.0, 1.0, nc)):
                foil = math.sin(math.pi * (vf ** 0.72)) * max_thk
                mid_p = le_pts[ir] * (1.0 - vf) + te_pts[ir] * vf
                P_top[ir, ic] = mid_p + np.array([0.0,  0.62 * foil, 0.0])
                P_bot[ir, ic] = mid_p - np.array([0.0,  0.38 * foil, 0.0])
        uu_w = np.broadcast_to(np.linspace(0.0, 1.0, nc)[None, :], (nr, nc))
        vv_w = np.broadcast_to(np.linspace(0.0, 1.0, nr)[:, None], (nr, nc))
        UV_top = map_pelagic_uv("manta_dorsal_biolume", uu_w, vv_w, sub_v=(0.04, 0.96))
        UV_bot = map_pelagic_uv("manta_ventral_gills", uu_w, vv_w, sub_v=(0.04, 0.96))
        acc.add_grid(P_top, UV_top, W_wing, closed_u=False, flip=(s > 0))
        acc.add_grid(P_bot, UV_bot, W_wing, closed_u=False, flip=(s < 0))
        # Leading-edge hydrofoil spar tube so wing leading edge is smoothly rounded & watertight!
        le_r = [[0.048 * (1.0 - 0.72 * (i / float(nr - 1))), 0.032 * (1.0 - 0.72 * (i / float(nr - 1)))] for i in range(nr)]
        acc.add_tube(le_pts, le_r, lambda u, wc=w_chain: BR.chain_w(u, wc), "manta_dorsal_biolume", (0.06, 0.92), n_seg=10)

    # Small dorsal finlet at tail base + slender `Tail1 -> Tail2 -> Tail3` whip tail (`z = -1.75 m` -> `3.10 m` total L!)
    acc.add_ellipsoid((0.0, Y + 0.055, -0.44), (0.018, 0.052, 0.095), "Tail1", "fin_fluke_slate", (0.10, 0.90), n_lat=6, n_lon=10)
    whip_c = BR.catmull_rom([
        [0.0, Y - 0.01, -0.46, 0.048, 0.044],
        [0.0, Y - 0.03, -0.92, 0.026, 0.024],
        [0.0, Y - 0.04, -1.36, 0.014, 0.014],
        [0.0, Y - 0.05, -1.75, 0.006, 0.006],
    ], 24)
    acc.add_tube(
        whip_c[:, :3], whip_c[:, 3:5],
        lambda s: BR.chain_w(s, ["DiscRoot", "Tail1", "Tail2", "Tail3"]),
        "fin_fluke_slate", (0.08, 0.92), n_seg=10,
    )

    return BR.finalize_species_package(
        "fb_drownlands_trench_ray", "pelagic_manta_ray", bones, acc, None, {}, [],
        target_L=3.10, target_H=0.38,
        clips=["idle_stand", "idle_swim", "walk_cycle", "walk", "swim_cycle", "moonpool_surface", "glide"],
        flying=False, stride_mps=2.40, min_tris=4200, max_tris=15000,
    )


_orig_proc_clip = BR.synthesize_procedural_species_clip


def _fleetborn_pelagic_proc_clip(sp: Dict, clip_name: str, dur: float, n_frames: int):
    kind = sp["kind"]
    if kind not in ("pelagic_porpoise", "pelagic_manta_ray"):
        return _orig_proc_clip(sp, clip_name, dur, n_frames)

    bnames = [b["name"] for b in sp["bones"]]
    root_bn = bnames[0]
    root_rest = np.array(sp["bones"][0]["loc_t"], dtype=np.float64)
    times = np.linspace(0.0, dur, n_frames, dtype=np.float32)
    rots: Dict[str, List[np.ndarray]] = {nm: [] for nm in bnames}
    root_tr: List[np.ndarray] = []

    for t in times:
        u = (float(t) / dur) % 1.0
        a1, a2 = TAU * u, TAU * 2.0 * u
        pulse = float(BR.smoothstep(0.12, 0.42, u) * (1.0 - BR.smoothstep(0.58, 0.88, u)))
        R = {nm: np.eye(3, dtype=np.float64) for nm in bnames}
        d_pos = np.zeros(3, dtype=np.float64)

        if kind == "pelagic_porpoise":
            if clip_name in ("swim_cycle", "walk_cycle", "walk"):
                # True cetacean dorsoventral traveling fluke propulsion wave!
                d_pos[1] = 0.065 * math.sin(a1)
                R["Pelvis"] = rot_x(0.09 * math.cos(a1)) @ rot_z(0.04 * math.sin(a1))
                R["Spine"] = rot_x(-0.07 * math.cos(a1 - 0.5))
                R["Head"] = rot_x(-0.06 * math.cos(a1 - 0.9)) @ rot_y(0.05 * math.sin(a1))
                R["Tail1"] = rot_x(0.24 * math.sin(a1 - 0.45))
                R["Tail2"] = rot_x(0.32 * math.sin(a1 - 1.05))
                R["Tail3"] = rot_x(0.28 * math.sin(a1 - 1.55))
                R["FlukeL"] = rot_x(0.18 * math.sin(a1 - 1.95))
                R["FlukeR"] = rot_x(0.18 * math.sin(a1 - 1.95))
                for s, pre in ((1.0, "PectL"), (-1.0, "PectR")):
                    R[f"{pre}_Base"] = rot_z(s * 0.14 * math.sin(a1)) @ rot_x(0.10 * math.cos(a1))
            elif clip_name == "moonpool_surface":
                # Graceful moon-pool spy-hop / blowhole breathe arc!
                d_pos[1] = 0.24 * pulse
                d_pos[2] = 0.08 * math.sin(a1)
                R["Pelvis"] = rot_x(-0.28 * pulse)
                R["Chest"] = rot_x(-0.14 * pulse)
                R["Head"] = rot_x(0.18 * pulse) @ rot_y(0.14 * math.sin(a2) * pulse)
                R["Jaw"] = rot_x(0.16 * pulse)
                R["Tail1"] = rot_x(0.22 * math.sin(a2))
                R["Tail2"] = rot_x(0.28 * math.sin(a2 - 0.7))
            elif clip_name == "echolocate_click":
                # Rapid acoustic-melon click-scanning sweep!
                d_pos[1] = 0.03 * math.sin(a1)
                R["Neck1"] = rot_y(0.24 * math.sin(a1))
                R["Head"] = rot_y(0.18 * math.sin(a2)) @ rot_x(0.08 * math.sin(TAU * 4.0 * u))
                R["Melon"] = rot_x(0.05 * math.sin(TAU * 6.0 * u))
                R["Tail1"] = rot_x(0.14 * math.sin(a1))
                R["Tail2"] = rot_x(0.18 * math.sin(a1 - 0.8))
            else:  # idle_stand / idle_swim
                d_pos[1] = 0.035 * math.sin(a1)
                R["Pelvis"] = rot_x(0.04 * math.cos(a1))
                R["Head"] = rot_y(0.10 * math.sin(a1)) @ rot_x(0.04 * math.sin(a2))
                R["Tail1"] = rot_x(0.14 * math.sin(a1 - 0.4))
                R["Tail2"] = rot_x(0.20 * math.sin(a1 - 1.0))
                R["FlukeL"] = rot_x(0.12 * math.sin(a1 - 1.5))
                R["FlukeR"] = rot_x(0.12 * math.sin(a1 - 1.5))
                for s, pre in ((1.0, "PectL"), (-1.0, "PectR")):
                    R[f"{pre}_Base"] = rot_z(s * 0.08 * math.sin(a1))

        elif kind == "pelagic_manta_ray":
            is_act = clip_name in ("swim_cycle", "walk_cycle", "walk", "moonpool_surface")
            amp = 0.34 if is_act else 0.16
            d_pos[1] = (0.14 * pulse if clip_name == "moonpool_surface" else 0.055 * math.sin(a1))
            R["DiscRoot"] = rot_x((0.06 if is_act else 0.03) * math.cos(a1) - (0.14 * pulse if clip_name == "moonpool_surface" else 0.0))
            for s, pre in ((1.0, "WingL"), (-1.0, "WingR")):
                # Smooth traveling sinusoidal mobulid pectoral wing-flap from inner disc to wingtips!
                R[f"{pre}_Inner"] = rot_z(s * amp * 0.62 * math.sin(a1))
                R[f"{pre}_Mid"]   = rot_z(s * amp * 0.82 * math.sin(a1 - 0.55)) @ rot_x(0.08 * math.cos(a1 - 0.55))
                R[f"{pre}_Outer"] = rot_z(s * amp * 0.95 * math.sin(a1 - 1.10)) @ rot_x(0.12 * math.cos(a1 - 1.10))
                R[f"{pre}_Tip"]   = rot_z(s * amp * 0.85 * math.sin(a1 - 1.60))
            for s, cpre in ((1.0, "CephL"), (-1.0, "CephR")):
                R[f"{cpre}_Base"] = rot_y(-s * 0.12 * math.sin(a1))
                R[f"{cpre}_Tip"]  = rot_y(-s * 0.18 * math.sin(a1 - 0.5)) @ rot_z(s * 0.14 * pulse)
            R["Tail1"] = rot_x(0.10 * math.sin(a1 - 0.5)) @ rot_y(0.10 * math.cos(a1))
            R["Tail2"] = rot_x(0.16 * math.sin(a1 - 1.1)) @ rot_y(0.15 * math.cos(a1 - 0.6))
            R["Tail3"] = rot_x(0.20 * math.sin(a1 - 1.7)) @ rot_y(0.18 * math.cos(a1 - 1.2))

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


BR.synthesize_procedural_species_clip = _fleetborn_pelagic_proc_clip


def _pelagic_clip_durs() -> Dict[str, Tuple[float, int, bool]]:
    clip_durs = dict(BR.CLIP_SPECS) if hasattr(BR, "CLIP_SPECS") else {}
    clip_durs.update({
        "idle_stand":       (3.00, 31, True),
        "idle_swim":        (3.00, 31, True),
        "walk":             (1.45, 29, True),
        "walk_cycle":       (1.45, 29, True),
        "swim_cycle":       (1.45, 29, True),
        "glide":            (2.80, 29, True),
        "moonpool_surface": (3.20, 33, True),
        "echolocate_click": (2.60, 29, True),
    })
    return clip_durs


def build_all_fleetborn_pelagic_fauna() -> None:
    print("\n=== [2/2] Building 2 Rigged Pelagic Species (`fleetborn_pelagic_fauna_rigged.glb`) ===")
    reg = BR.MaterialRegistry()
    alb_j, nrm_j, orm_j, emi_j = build_pelagic_fauna_atlas()
    i_a = reg.add_image("pelagic_fauna_alb", alb_j, "image/jpeg")
    i_n = reg.add_image("pelagic_fauna_nrm", nrm_j, "image/jpeg")
    i_o = reg.add_image("pelagic_fauna_orm", orm_j, "image/jpeg")
    i_e = reg.add_image("pelagic_fauna_emi", emi_j, "image/jpeg")
    atlas_m = reg.add_pbr_material(
        "Mat_Fleetborn_Pelagic_Fauna", i_a, i_n, i_o,
        metallic_factor=1.0, roughness_factor=1.0, double_sided=True,
    )
    assert atlas_m == 0
    reg.materials[atlas_m]["emissiveTexture"] = {"index": i_e}
    reg.materials[atlas_m]["emissiveFactor"] = [1.0, 1.0, 1.0]

    species = [
        build_fb_click_porpoise(),
        build_fb_drownlands_trench_ray(),
    ]
    # Verify exact pelagic envelopes (2.40 m porpoise length; 3.10 m manta wingspan & length!)
    p_porp = species[0]["primitives"][0][1][0]
    p_ray = species[1]["primitives"][0][1][0]
    porp_L = float(p_porp[:, 2].max() - p_porp[:, 2].min())
    ray_L = float(p_ray[:, 2].max() - p_ray[:, 2].min())
    ray_W = float(p_ray[:, 0].max() - p_ray[:, 0].min())
    assert abs(porp_L - 2.40) < 0.05, f"fb_click_porpoise L={porp_L:.3f}m != 2.40m"
    assert abs(ray_L - 3.10) < 0.05 and abs(ray_W - 3.10) < 0.15, f"fb_drownlands_trench_ray L={ray_L:.3f}m W={ray_W:.3f}m"

    OUT_FAUNA_GLB.parent.mkdir(parents=True, exist_ok=True)
    mb_sz = BR.export_rigged_pack_glb(
        OUT_FAUNA_GLB, "FleetbornPelagicFaunaRigged",
        "godot/tools/build_fleetborn_vessels_and_fauna.py#fauna",
        species, reg, _pelagic_clip_durs(),
    )
    assert_glb_100pct_pbr(OUT_FAUNA_GLB)
    for sp in species:
        P0 = sp["primitives"][0][1][0]
        dims = P0.max(axis=0) - P0.min(axis=0)
        print(f"  [FAUNA] {sp['name']:<26} | {sp['total_tris']:6d} tris | W={dims[0]:4.2f}m H={dims[1]:4.2f}m L={dims[2]:4.2f}m | clips={sp['clips']}")
    print(f"  [OK] Exported {OUT_FAUNA_GLB.name} ({mb_sz:.2f} MiB)")


def main() -> None:
    build_all_fleetborn_vessels()
    build_all_fleetborn_pelagic_fauna()


if __name__ == "__main__":
    main()
