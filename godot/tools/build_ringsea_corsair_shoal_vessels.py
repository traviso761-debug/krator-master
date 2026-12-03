#!/usr/bin/env python3
"""
godot/tools/build_ringsea_corsair_shoal_vessels.py
Deterministic 100%-3-Map-1K-PBR Procedural Watercraft Builder for Subagent R4 (`0` Meshy spend):

Builds 3 Net-New Ring Sea & Throne Watercraft (`89r–89t`) into:
  - `godot/data/vehicles/ringsea_corsair_and_shoal_vessels.glb`
  - `godot/data/vehicles/ringsea_corsair_and_shoal_vessels.glb.json`
  - `godot/tools/_stage_r4_vehicles_manifest_entry.json` (for coordinator merge into `vehicles-manifest.json`)

Vessels (`y = 0.0` true waterline, `+Z` bow, `-Z` stern, Lengyel VEC4 `TANGENT`s, `*-convcolonly` deck colliders):
  1. `rs_pirate_prize_xebec` (`89r`, ~19.0 m x 5.2 m, draft 1.25 m):
     Sleek three-masted lateen/lug-rigged 9 t Hookfleet Contraband Sloop / PF-01 Corsair xebec
     with overhanging raked bowsprit/beakhead, overhanging slatted stern grating gallery,
     woven coir boarding nettings along waist bulwarks, 4 sweep oars, and twin dragon-mouthed
     cast-bronze `lantaka` rail swivels (`Pivot_Lantaka_L`, `Pivot_Lantaka_R`).
  2. `rs_isl_vinta_skiff` (`89s`, ~9.5 m x 3.8 m, draft 0.42 m):
     Double-bamboo-outrigger Ring Isles shoal `vinta` skiff (`PROPOSAL-RING-ISLES.md:279`)
     with vibrant polychrome geometric square lugsail (`Pivot_YardSail`) & openwork carved
     okir/sea-fern bow-scroll (`panolong`) + rattan-lashed golden bamboo `katig` floats.
  3. `rs_throne_vaipou_dugout` (`89t`, ~7.8 m x 1.35 m, draft 0.36 m):
     Fire-hollowed dark Throne hardwood `Vai Pou` river & crater-lagoon dugout canoe
     (`PROPOSAL-THRONE.md:169`, indigenous `kipuka` river clans — 0 Zeijani sea ships, 0 Andaru watercraft!)
     with arched plaited pandan rain-canopy hoop, carved fumarole-lantern bow post, & copper-shod river-poles.
"""

from __future__ import annotations

import json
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

OUT_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "ringsea_corsair_and_shoal_vessels.glb"
OUT_GLB_JSON = REPO_ROOT / "godot" / "data" / "vehicles" / "ringsea_corsair_and_shoal_vessels.glb.json"
OUT_STAGE_MANIFEST = REPO_ROOT / "godot" / "tools" / "_stage_r4_vehicles_manifest_entry.json"


# ==============================================================================
# 1. Custom 1K (`out_res=1024`) Painted Sail, Netting & Carved Scroll Painters
# ==============================================================================

def _paint_corsair_xebec_lateen_sail():
    """1K (`1024x1024`) Sun-bleached canvas lateen/settee sail w/ bold Hookfleet/Noah's Regret
    crimson-and-tar diagonal reefing bands, stitched cloth seams, & brass cringle grommets (0 text!)."""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        ov = Image.new("RGB", (res, res), (224, 210, 182))
        im = Image.blend(im, ov, 0.58)
        im_h = Image.new("L", (res, res), 128)
        dr = ImageDraw.Draw(im)
        dh = ImageDraw.Draw(im_h)

        # Bold corsair blood-ochre / madder crimson broad bands & charcoal tarred bolt-rope border
        for band_y0, band_y1, col in (
            (int(res * 0.18), int(res * 0.31), (154, 36, 28)),
            (int(res * 0.54), int(res * 0.67), (154, 36, 28)),
            (int(res * 0.72), int(res * 0.76), (42, 36, 34)),
        ):
            dr.rectangle([20, band_y0, res - 20, band_y1], fill=col)

        # Vertical stitched canvas cloth seams + reef-point eyelet rows
        for si in range(1, 9):
            sx = int(res * si / 9.0)
            dr.line([(sx, 16), (sx, res - 16)], fill=(168, 150, 122), width=4)
            dh.line([(sx, 16), (sx, res - 16)], fill=168, width=5)
            for ry in (int(res * 0.36), int(res * 0.70)):
                dr.ellipse([sx - 8, ry - 8, sx + 8, ry + 8], outline=(188, 146, 62), width=4)
                dh.ellipse([sx - 8, ry - 8, sx + 8, ry + 8], outline=212, width=4)

        # Central stylized crossed-grapnel & crescent sea-emblem (pure geometric motif, 0 letters!)
        cx, cy = res // 2, int(res * 0.43)
        dr.ellipse([cx - 68, cy - 68, cx + 68, cy + 68], outline=(38, 30, 28), width=12)
        dr.polygon([(cx, cy - 54), (cx + 46, cy), (cx, cy + 54), (cx - 46, cy)], outline=(154, 36, 28), width=10)
        dr.rectangle([12, 12, res - 12, res - 12], outline=(92, 68, 44), width=18)
        dh.rectangle([12, 12, res - 12, res - 12], outline=196, width=18)

        alb_new = np.asarray(im, dtype=np.float32) / 255.0
        alb[:] = np.clip(0.76 * alb_new + 0.24 * alb, 0.02, 0.98)
        h[:] = (np.asarray(im_h, dtype=np.float32) / 255.0 - 0.5) * 0.55
        rgh[:] = np.clip(rgh * 0.90 + 0.10, 0.48, 0.88)
        met[:] = 0.0
    return _painter


def _paint_vinta_polychrome_lugsail():
    """1K (`1024x1024`) Vibrant Ring Isles `vinta` polychrome geometric tapestry square lugsail:
    concentric diamonds, sawtooth reef triangles, & bold bands in turmeric-gold, madder-crimson,
    deep indigo, coral-vermilion, lagoon-teal, and shell-white (0 letters!)."""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        im = Image.new("RGB", (res, res), (234, 178, 44))  # rich turmeric-gold ground
        im_h = Image.new("L", (res, res), 128)
        dr = ImageDraw.Draw(im)
        dh = ImageDraw.Draw(im_h)

        # Horizontal color-block registers
        stripes = [
            (0.00, 0.14, (176, 34, 42)),   # madder crimson top
            (0.14, 0.26, (24, 54, 112)),   # deep Ring Sea indigo
            (0.26, 0.74, (232, 172, 38)),  # central sun-gold diamond field
            (0.74, 0.86, (28, 128, 118)),  # lagoon teal
            (0.86, 1.00, (198, 68, 28)),   # coral vermilion foot
        ]
        for y0f, y1f, col in stripes:
            dr.rectangle([0, int(res * y0f), res, int(res * y1f)], fill=col)

        # Sawtooth geometric triangles along upper & lower borders
        n_teeth = 12
        tw = res / n_teeth
        for i in range(n_teeth):
            x0 = int(i * tw)
            xm = int((i + 0.5) * tw)
            x1 = int((i + 1.0) * tw)
            c_t = (242, 234, 214) if (i % 2 == 0) else (28, 128, 118)
            dr.polygon([(x0, int(res * 0.14)), (xm, int(res * 0.24)), (x1, int(res * 0.14))], fill=c_t)
            dr.polygon([(x0, int(res * 0.86)), (xm, int(res * 0.76)), (x1, int(res * 0.86))], fill=c_t)
            dh.line([(x0, int(res * 0.14)), (xm, int(res * 0.24)), (x1, int(res * 0.14))], fill=172, width=4)

        # Concentric stepped/diamond central Ring Isles sunburst-star motif
        cx, cy = res // 2, res // 2
        for rad, col in (
            (235, (24, 54, 112)),
            (190, (242, 234, 214)),
            (148, (176, 34, 42)),
            (104, (28, 128, 118)),
            (60,  (238, 184, 48)),
        ):
            dr.polygon([(cx, cy - rad), (cx + int(rad * 1.18), cy), (cx, cy + rad), (cx - int(rad * 1.18), cy)], fill=col)
            dh.polygon([(cx, cy - rad), (cx + int(rad * 1.18), cy), (cx, cy + rad), (cx - int(rad * 1.18), cy)], outline=182)

        # Flanking smaller geometric lozenges on port & starboard leeches
        for sx in (int(res * 0.16), int(res * 0.84)):
            for sy in (int(res * 0.36), int(res * 0.64)):
                dr.polygon([(sx, sy - 46), (sx + 46, sy), (sx, sy + 46), (sx - 46, sy)], fill=(176, 34, 42), outline=(242, 234, 214))

        # Outer rattan/abaca bolt-rope frame & bamboo batten pockets
        dr.rectangle([10, 10, res - 10, res - 10], outline=(104, 66, 34), width=16)
        for by_f in (0.14, 0.26, 0.50, 0.74, 0.86):
            by = int(res * by_f)
            dr.line([(12, by), (res - 12, by)], fill=(96, 62, 30), width=7)
            dh.line([(12, by), (res - 12, by)], fill=198, width=8)

        weave_tex = np.asarray(im, dtype=np.float32) / 255.0
        # Modulate with underlying cloth weave grain from `alb`!
        lum = (0.33 * alb[..., 0] + 0.34 * alb[..., 1] + 0.33 * alb[..., 2])[..., None]
        grain = np.clip(0.82 + 0.36 * lum, 0.72, 1.22)
        alb[:] = np.clip(weave_tex * grain, 0.02, 0.99)
        h[:] = (np.asarray(im_h, dtype=np.float32) / 255.0 - 0.5) * 0.52
        rgh[:] = np.clip(rgh * 0.88 + 0.12, 0.44, 0.86)
        met[:] = 0.0
    return _painter


def _paint_coir_boarding_netting():
    """1K (`1024x1024`) Tarred coir diamond-mesh anti-boarding netting over dark sea-rail shadow."""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        yy = np.broadcast_to(np.linspace(0.0, 1.0, res)[:, None], (res, res))
        xx = np.broadcast_to(np.linspace(0.0, 1.0, res)[None, :], (res, res))
        d1 = np.abs(np.sin((xx + yy) * math.pi * 14.0))
        d2 = np.abs(np.sin((xx - yy) * math.pi * 14.0))
        cord = np.maximum((d1 > 0.88).astype(np.float32), (d2 > 0.88).astype(np.float32))
        knot = ((d1 > 0.88) & (d2 > 0.88)).astype(np.float32)
        bg = np.array([0.11, 0.10, 0.09], dtype=np.float32)[None, None, :]
        rope_c = np.array([0.46, 0.35, 0.22], dtype=np.float32)[None, None, :] * (0.85 + 0.30 * alb)
        alb[:] = np.clip(bg * (1.0 - cord[..., None]) + rope_c * cord[..., None] + 0.08 * knot[..., None], 0.02, 0.95)
        h[:] = (0.42 * cord + 0.22 * knot - 0.18).astype(np.float32)
        ao[:] = np.clip(0.58 + 0.38 * cord, 0.50, 1.0).astype(np.float32)
        rgh[:] = np.clip(0.78 - 0.12 * cord, 0.55, 0.94).astype(np.float32)
        met[:] = 0.0
    return _painter


def build_vessel_materials() -> Dict[str, PBRMatSpec]:
    """100% 3-Map 1K (`out_res=1024`) PBR material library for `ringsea_corsair_and_shoal_vessels.glb`."""
    return {
        "rs_tarred_hull": PBRMatSpec(
            "rs_tarred_hull", "wood.tarred", tint=(0.20, 0.13, 0.10), keep=0.44,
            rough_bias=0.02, tile_m=1.8, out_res=1024,
        ),
        "rs_mahogany_strake": PBRMatSpec(
            "rs_mahogany_strake", "wood.mahogany", tint=(0.48, 0.22, 0.13), keep=0.48,
            rough_bias=-0.04, tile_m=1.5, out_res=1024,
        ),
        "rs_crimson_wale": PBRMatSpec(
            "rs_crimson_wale", "wood.lacquer.crimson", tint=(0.58, 0.14, 0.11), keep=0.46,
            rough_bias=-0.02, tile_m=1.4, out_res=1024,
        ),
        "rs_teak_deck": PBRMatSpec(
            "rs_teak_deck", "wood.weathered_brown_planks", tint=(0.58, 0.43, 0.28), keep=0.52,
            rough_bias=0.02, tile_m=1.6, out_res=1024,
        ),
        "rs_spar_pine": PBRMatSpec(
            "rs_spar_pine", "wood.timber", tint=(0.66, 0.49, 0.31), keep=0.48,
            rough_bias=-0.02, tile_m=1.6, out_res=1024,
        ),
        "rs_lantaka_bronze": PBRMatSpec(
            "rs_lantaka_bronze", "metal.bronze.cast", tint=(0.76, 0.56, 0.24), keep=0.48,
            rough_bias=-0.10, metallic=0.88, tile_m=0.9, out_res=1024,
        ),
        "rs_forged_iron": PBRMatSpec(
            "rs_forged_iron", "metal.iron.pitted", tint=(0.26, 0.26, 0.28), keep=0.46,
            rough_bias=-0.04, metallic=0.82, tile_m=0.9, out_res=1024,
        ),
        "rs_coir_cordage": PBRMatSpec(
            "rs_coir_cordage", "fibre.rope.twist", tint=(0.58, 0.45, 0.29), keep=0.52,
            rough_bias=0.06, tile_m=0.6, out_res=1024,
        ),
        "rs_boarding_net": PBRMatSpec(
            "rs_boarding_net", "cloth.weave.burlap", tint=(0.45, 0.35, 0.22), keep=0.30,
            tile_m=1.1, out_res=1024, painter=_paint_coir_boarding_netting(),
        ),
        "rs_corsair_sail": PBRMatSpec(
            "rs_corsair_sail", "cloth.weave.canvas", tint=(0.88, 0.82, 0.70), keep=0.34,
            wrap_repeat=False, out_res=1024, painter=_paint_corsair_xebec_lateen_sail(),
        ),
        "isl_carved_hull": PBRMatSpec(
            "isl_carved_hull", "wood.totem.adzed", tint=(0.46, 0.27, 0.16), keep=0.50,
            rough_bias=-0.02, tile_m=1.3, out_res=1024,
        ),
        "isl_okir_scroll": PBRMatSpec(
            "isl_okir_scroll", "wood.carved.reddish", tint=(0.64, 0.30, 0.16), keep=0.50,
            rough_bias=-0.04, tile_m=0.9, out_res=1024,
        ),
        "isl_golden_bamboo": PBRMatSpec(
            "isl_golden_bamboo", "wood.bamboo001c", tint=(0.82, 0.68, 0.34), keep=0.56,
            rough_bias=-0.08, tile_m=1.1, out_res=1024,
        ),
        "isl_rattan_lashing": PBRMatSpec(
            "isl_rattan_lashing", "fibre.rattan", tint=(0.38, 0.24, 0.14), keep=0.48,
            rough_bias=0.04, tile_m=0.5, out_res=1024,
        ),
        "isl_vinta_sail": PBRMatSpec(
            "isl_vinta_sail", "cloth.weave.canvas", tint=(0.90, 0.72, 0.28), keep=0.28,
            wrap_repeat=False, out_res=1024, painter=_paint_vinta_polychrome_lugsail(),
        ),
        "thr_charred_ironwood": PBRMatSpec(
            "thr_charred_ironwood", "wood.tarred.b", tint=(0.16, 0.12, 0.10), keep=0.42,
            rough_bias=0.06, tile_m=1.2, out_res=1024,
        ),
        "thr_oiled_hardwood": PBRMatSpec(
            "thr_oiled_hardwood", "wood.mahogany", tint=(0.30, 0.18, 0.12), keep=0.46,
            rough_bias=-0.06, tile_m=1.3, out_res=1024,
        ),
        "thr_pandan_mat": PBRMatSpec(
            "thr_pandan_mat", "straw.plaited", tint=(0.72, 0.60, 0.36), keep=0.54,
            rough_bias=0.04, tile_m=0.8, out_res=1024,
        ),
        "thr_copper_shoe": PBRMatSpec(
            "thr_copper_shoe", "metal.copper.mantra", tint=(0.80, 0.46, 0.28), keep=0.46,
            rough_bias=-0.08, metallic=0.86, tile_m=0.8, out_res=1024,
        ),
        "thr_fumarole_glow": PBRMatSpec(
            "thr_fumarole_glow", "stone.geyserite", tint=(1.00, 0.74, 0.26), keep=0.24,
            rough_bias=-0.20, emissive_factor=[0.96, 0.62, 0.18], tile_m=0.5, out_res=1024,
        ),
    }


# ==============================================================================
# 2. Shared Naval Hull, Hollow Dugout & Billowing Sail Sculptors
# ==============================================================================

def _add_decked_hull_shell(
    mb: MultiMatMeshBuilder,
    hull_mat: str,
    deck_mat: str,
    trim_mat: str,
    length: float,
    beam: float,
    depth: float,
    sheer_bow: float,
    sheer_stern: float,
    y_keel: float,
    transom_frac: float = 0.22,
    bow_frac: float = 0.02,
    flat_bottom: float = 0.22,
    n_u: int = 28,
    n_v: int = 11,
) -> float:
    half_L, half_B = 0.5 * length, 0.5 * beam
    us = np.linspace(0.0, 1.0, n_u)

    def half_w_at(u: float) -> float:
        bow_f = bow_frac + (1.0 - bow_frac) * (math.sin(math.pi * 0.5 * min(1.0, (1.0 - u) / 0.40)) ** 0.80) if u > 0.60 else 1.0
        stern_f = transom_frac + (1.0 - transom_frac) * (math.sin(math.pi * 0.5 * min(1.0, u / 0.34)) ** 0.76) if u < 0.34 else 1.0
        return half_B * bow_f * stern_f

    def sheer_at(u: float) -> float:
        s_a = sheer_stern * (max(0.0, (0.44 - u) / 0.44) ** 1.65)
        s_f = sheer_bow * (max(0.0, (u - 0.52) / 0.48) ** 1.55)
        return y_keel + depth + s_a + s_f

    for side in (-1.0, 1.0):
        verts, nrms, uvs, tris = [], [], [], []
        for u in us:
            uf = float(u)
            z = -half_L + uf * length
            hw = half_w_at(uf)
            y_top = sheer_at(uf)
            keel_lift = 0.25 * depth * (max(0.0, (uf - 0.82) / 0.18) ** 1.8) + 0.16 * depth * (max(0.0, (0.16 - uf) / 0.16) ** 1.8)
            y_bot = y_keel + keel_lift
            for vf in np.linspace(0.0, 1.0, n_v):
                vfl = float(vf)
                x = side * hw * (vfl ** (0.52 if flat_bottom > 0.4 else 0.72))
                y = y_bot + (y_top - y_bot) * (max(0.0, (vfl - flat_bottom * 0.42) / (1.0 - flat_bottom * 0.42)) ** 1.18)
                verts.append((x, y, z))
                nrms.append((side * (0.36 + 0.64 * vfl), -(1.0 - 0.80 * vfl), 0.0))
                uvs.append((uf * length / 1.8, vfl * depth / 1.4))
        for iu in range(n_u - 1):
            for iv in range(n_v - 1):
                a = iu * n_v + iv
                if side > 0:
                    tris.extend([a, a + 1, a + n_v + 1, a, a + n_v + 1, a + n_v])
                else:
                    tris.extend([a, a + n_v + 1, a + 1, a, a + n_v, a + n_v + 1])
        mb.add_raw(hull_mat, np.asarray(verts, np.float32), np.asarray(nrms, np.float32),
                   np.asarray(uvs, np.float32), np.asarray(tris, np.uint32))
        wale_pts = [(side * half_w_at(float(u)) * 1.02, sheer_at(float(u)), -half_L + float(u) * length)
                    for u in np.linspace(0.02, 0.98, 17)]
        mb.add_polyline_tube(trim_mat, wale_pts, radius=max(0.035, beam * 0.016), n_seg=7)

    if transom_frac > 0.06:
        hw0, yt0 = half_w_at(0.0), sheer_at(0.0)
        mb.add_box(hull_mat, (hw0 * 1.92, yt0 - y_keel - 0.10, 0.12), center=(0.0, 0.5 * (y_keel + yt0), -half_L + 0.06))

    d_verts, d_nrms, d_uvs, d_tris = [], [], [], []
    for u in us:
        uf = float(u)
        z = -half_L + uf * length
        hw = max(0.04, half_w_at(uf) * 0.95)
        yd = sheer_at(uf) - 0.18 * depth
        for xf in np.linspace(-1.0, 1.0, 7):
            xfl = float(xf)
            cam = 0.028 * beam * (1.0 - xfl * xfl)
            d_verts.append((xfl * hw, yd + cam, z))
            d_nrms.append((0.0, 1.0, 0.0))
            d_uvs.append(((xfl * hw + half_B) / 1.6, (uf * length) / 1.6))
    for iu in range(n_u - 1):
        for ic in range(6):
            a = iu * 7 + ic
            d_tris.extend([a, a + 1, a + 8, a, a + 8, a + 7])
    mb.add_raw(deck_mat, np.asarray(d_verts, np.float32), np.asarray(d_nrms, np.float32),
               np.asarray(d_uvs, np.float32), np.asarray(d_tris, np.uint32))

    # Solid keel shoe + raked stem & sternpost
    mb.add_box(trim_mat, (max(0.08, beam * 0.036), max(0.09, depth * 0.08), length * 0.82),
               center=(0.0, y_keel + 0.045, 0.0))
    mb.add_polyline_taper(
        trim_mat,
        [(0.0, y_keel + 0.06, half_L * 0.76), (0.0, sheer_at(0.94) * 0.45, half_L * 0.96), (0.0, sheer_at(1.0) + 0.22, half_L * 1.03)],
        max(0.06, beam * 0.022), max(0.035, beam * 0.013), n_seg=7,
    )
    return y_keel + depth * 0.82


def _add_hollow_dugout_hull(
    mb: MultiMatMeshBuilder,
    outer_mat: str,
    inner_mat: str,
    gunwale_mat: str,
    length: float,
    beam: float,
    depth: float,
    y_keel: float,
    sheer_bow: float = 0.36,
    sheer_stern: float = 0.28,
    wall_t: float = 0.065,
) -> float:
    """True fire-hollowed double-walled dugout canoe shell (`outer_mat` adzed hardwood outside,
    `inner_mat` fire-charred trough inside, solid carved gunwale lips & thwarts)."""
    half_L, half_B = 0.5 * length, 0.5 * beam
    n_u, n_c = 28, 15
    us = np.linspace(0.0, 1.0, n_u)
    angs = np.linspace(-math.pi * 0.5, math.pi * 0.5, n_c)

    P_out = np.zeros((n_u, n_c, 3), dtype=np.float32)
    N_out = np.zeros((n_u, n_c, 3), dtype=np.float32)
    UV_out = np.zeros((n_u, n_c, 2), dtype=np.float32)

    P_in = np.zeros((n_u, n_c, 3), dtype=np.float32)
    N_in = np.zeros((n_u, n_c, 3), dtype=np.float32)
    UV_in = np.zeros((n_u, n_c, 2), dtype=np.float32)

    for iu, u in enumerate(us):
        uf = float(u)
        z = -half_L + uf * length
        taper = math.sin(math.pi * min(1.0, max(0.02, uf))) ** 0.58
        hw = max(0.045, half_B * taper)
        sh = sheer_bow * (max(0.0, (uf - 0.55) / 0.45) ** 1.7) + sheer_stern * (max(0.0, (0.45 - uf) / 0.45) ** 1.7)
        rocker = 0.18 * depth * (max(0.0, (uf - 0.78) / 0.22) ** 1.8 + max(0.0, (0.22 - uf) / 0.22) ** 1.8)
        yb = y_keel + rocker
        yt = y_keel + depth + sh
        ihw = max(0.02, hw - wall_t * taper)
        iyb = yb + wall_t * 1.35

        for ic, a in enumerate(angs):
            sa, ca = math.sin(float(a)), math.cos(float(a))
            # U-section dugout cross-profile
            ox = hw * sa
            oy = yt - (yt - yb) * (ca ** 0.78)
            P_out[iu, ic] = (ox, oy, z)
            N_out[iu, ic] = (sa, -ca, 0.0)
            UV_out[iu, ic] = (uf * length / 1.3, (ic / float(n_c - 1)) * 1.4)

            ix = ihw * sa
            iy = yt - (yt - iyb) * (ca ** 0.82)
            P_in[iu, ic] = (ix, iy, z)
            N_in[iu, ic] = (-sa, ca, 0.0)
            UV_in[iu, ic] = (uf * length / 1.2, (ic / float(n_c - 1)) * 1.2)

    tris_o, tris_i = [], []
    for iu in range(n_u - 1):
        for ic in range(n_c - 1):
            a = iu * n_c + ic
            tris_o.extend([a, a + 1, a + n_c + 1, a, a + n_c + 1, a + n_c])
            tris_i.extend([a, a + n_c + 1, a + 1, a, a + n_c, a + n_c + 1])

    mb.add_raw(outer_mat, P_out.reshape(-1, 3), N_out.reshape(-1, 3), UV_out.reshape(-1, 2), np.asarray(tris_o, np.uint32))
    mb.add_raw(inner_mat, P_in.reshape(-1, 3), N_in.reshape(-1, 3), UV_in.reshape(-1, 2), np.asarray(tris_i, np.uint32))

    # Gunwale tubes capping port & starboard rims cleanly
    for ic_edge in (0, n_c - 1):
        pts_g = [tuple(float(v) for v in P_out[iu, ic_edge]) for iu in range(n_u)]
        mb.add_polyline_tube(gunwale_mat, pts_g, radius=wall_t * 0.68, n_seg=8)

    return y_keel + wall_t * 1.5


def _add_lateen_sail(
    mb: MultiMatMeshBuilder,
    sail_mat: str,
    spar_mat: str,
    yard_len: float,
    foot_len: float,
    h_drop: float,
    belly: float = 0.42,
) -> None:
    """Sculpts a tilted lateen/settee yardarm + billowing triangular/trapezoidal lateen sail sheet."""
    p_tack = (0.0, -0.45 * h_drop, 0.48 * yard_len)
    p_peak = (0.0,  0.58 * h_drop, -0.44 * yard_len)
    p_clew = (0.0, -0.48 * h_drop, -0.46 * foot_len)
    p_throat = (0.0, -0.18 * h_drop, 0.46 * yard_len)
    mb.add_tube_between(spar_mat, p_tack, p_peak, 0.068, 0.038, n_seg=9)

    nu, nv = 14, 11
    pos = np.zeros((nv * nu, 3), dtype=np.float32)
    nrm = np.zeros((nv * nu, 3), dtype=np.float32)
    uv = np.zeros((nv * nu, 2), dtype=np.float32)
    for iv, vf in enumerate(np.linspace(0.0, 1.0, nv)):
        # Interpolate top edge (throat -> peak) and bottom edge (tack -> clew)
        top_z = p_throat[2] * (1.0 - vf) + p_peak[2] * vf
        top_y = p_throat[1] * (1.0 - vf) + p_peak[1] * vf
        bot_z = p_tack[2] * (1.0 - vf) + p_clew[2] * vf
        bot_y = p_tack[1] * (1.0 - vf) + p_clew[1] * vf
        for iu, uf in enumerate(np.linspace(0.0, 1.0, nu)):
            k = iv * nu + iu
            py = bot_y * (1.0 - uf) + top_y * uf
            pz = bot_z * (1.0 - uf) + top_z * uf
            cam = belly * math.sin(math.pi * float(vf)) * math.sin(math.pi * (0.12 + 0.84 * float(uf)))
            pos[k] = (cam, py, pz)
            nrm[k] = (1.0, 0.0, 0.0)
            uv[k] = (float(vf), 1.0 - float(uf))

    tris_f, tris_b = [], []
    for iv in range(nv - 1):
        for iu in range(nu - 1):
            a = iv * nu + iu
            tris_f.extend([a, a + 1, a + nu + 1, a, a + nu + 1, a + nu])
            tris_b.extend([a, a + nu + 1, a + 1, a, a + nu, a + nu + 1])
    off_b = np.array([0.016, 0.0, 0.0], dtype=np.float32)
    mb.add_raw(sail_mat, pos, nrm, uv, np.asarray(tris_f, np.uint32))
    mb.add_raw(sail_mat, pos - off_b, -nrm, uv, np.asarray(tris_b, np.uint32))


def _add_square_lugsail(
    mb: MultiMatMeshBuilder,
    sail_mat: str,
    spar_mat: str,
    w: float,
    h: float,
    belly: float = 0.38,
) -> None:
    """Tilted upper yard + lower boom + billowing polychrome `vinta` square lugsail."""
    mb.add_tube_between(spar_mat, (0.0, 0.44 * h,  0.52 * w), (0.0, 0.54 * h, -0.52 * w), 0.044, 0.034, n_seg=9)
    mb.add_tube_between(spar_mat, (0.0, -0.50 * h, 0.50 * w), (0.0, -0.44 * h, -0.50 * w), 0.040, 0.032, n_seg=9)

    nu, nv = 15, 13
    pos = np.zeros((nv * nu, 3), dtype=np.float32)
    nrm = np.zeros((nv * nu, 3), dtype=np.float32)
    uv = np.zeros((nv * nu, 2), dtype=np.float32)
    for iv, vf in enumerate(np.linspace(0.0, 1.0, nv)):
        y_lo = -0.50 * h * (1.0 - vf) - 0.44 * h * vf
        y_hi =  0.44 * h * (1.0 - vf) + 0.54 * h * vf
        pz = (0.50 - float(vf)) * w
        for iu, uf in enumerate(np.linspace(0.0, 1.0, nu)):
            k = iv * nu + iu
            py = y_lo * (1.0 - uf) + y_hi * uf
            cam = belly * math.sin(math.pi * float(vf)) * math.sin(math.pi * (0.08 + 0.86 * float(uf)))
            pos[k] = (cam, py, pz)
            nrm[k] = (1.0, 0.0, 0.0)
            uv[k] = (float(vf), 1.0 - float(uf))

    tris_f, tris_b = [], []
    for iv in range(nv - 1):
        for iu in range(nu - 1):
            a = iv * nu + iu
            tris_f.extend([a, a + 1, a + nu + 1, a, a + nu + 1, a + nu])
            tris_b.extend([a, a + nu + 1, a + 1, a, a + nu, a + nu + 1])
    off_b = np.array([0.015, 0.0, 0.0], dtype=np.float32)
    mb.add_raw(sail_mat, pos, nrm, uv, np.asarray(tris_f, np.uint32))
    mb.add_raw(sail_mat, pos - off_b, -nrm, uv, np.asarray(tris_b, np.uint32))


def _build_lantaka_swivel(name: str, mats: Dict[str, PBRMatSpec], side_x: float = 1.0) -> MultiMatMeshBuilder:
    """Cast-bronze Ring-Sea Corsair `lantaka` rail swivel cannon aimed outboard (`side_x`):
    iron/bronze Y-pintle fork, octagonal-to-fluted dragon-mouthed bronze barrel (`1.18 m`), cascabel monkey-tail tiller."""
    mb = MultiMatMeshBuilder(name, mats)
    yaw_rot = rot_y(side_x * 1.18)
    # Pintle stem & Y-trunnion swivel fork
    mb.add_cylinder("rs_forged_iron", 0.036, 0.032, 0.24, n_seg=8, center=(0.0, -0.06, 0.0))
    for sx in (-0.09, 0.09):
        p_fork = yaw_rot @ np.array([sx, 0.22, 0.0], dtype=np.float32)
        mb.add_tube_between("rs_lantaka_bronze", (0.0, 0.04, 0.0), tuple(float(v) for v in p_fork), 0.028, 0.024, n_seg=7)
    mb.add_cylinder("rs_forged_iron", 0.022, 0.022, 0.24, axis="x", n_seg=8, center=(0.0, 0.20, 0.0), rot=yaw_rot)
    # Tapered cast-bronze `lantaka` barrel aimed outboard + flared dragon-ring muzzle & cascabel monkey-tail tiller!
    p_breech = tuple(float(v) for v in (yaw_rot @ np.array([0.0, 0.20, -0.28], dtype=np.float32)))
    p_muzzle = tuple(float(v) for v in (yaw_rot @ np.array([0.0, 0.23,  0.76], dtype=np.float32)))
    p_flare  = tuple(float(v) for v in (yaw_rot @ np.array([0.0, 0.235, 0.86], dtype=np.float32)))
    p_tail1  = tuple(float(v) for v in (yaw_rot @ np.array([0.0, 0.14, -0.52], dtype=np.float32)))
    p_tail2  = tuple(float(v) for v in (yaw_rot @ np.array([0.0, 0.05, -0.72], dtype=np.float32)))
    mb.add_tube_between("rs_lantaka_bronze", p_breech, p_muzzle, 0.076, 0.050, n_seg=12)
    mb.add_tube_between("rs_lantaka_bronze", p_muzzle, p_flare, 0.050, 0.074, n_seg=12)
    for rz_f in (-0.18, 0.10, 0.42, 0.74):
        c_ring = tuple(float(v) for v in (yaw_rot @ np.array([0.0, 0.20 + 0.03 * max(0.0, rz_f), rz_f], dtype=np.float32)))
        mb.add_sphere("rs_lantaka_bronze", 0.082 if rz_f < 0.2 else 0.068, center=c_ring, scale_xyz=(1.0, 1.0, 0.55), n_seg=10, n_rings=6)
    mb.add_polyline_taper("rs_lantaka_bronze", [p_breech, p_tail1, p_tail2], 0.028, 0.014, n_seg=7)
    return mb


# ==============================================================================
# 3. Build All 3 Watercraft (`89r` Xebec, `89s` Vinta, `89t` Vai Pou Dugout)
# ==============================================================================

def build_all_vessels() -> None:
    print("\n=== Building 3 Net-New Ring Sea & Throne Watercraft (`89r–89t`) ===")
    mats = build_vessel_materials()
    roots: List[SceneNodeSpec] = []

    # ==========================================================================
    # 1. `89r` `rs_pirate_prize_xebec` (~19.0 m x 5.2 m, draft = 1.25 m)
    #    Sleek 3-masted lateen-rigged 9 t Hookfleet Contraband Sloop / PF-01 Corsair xebec
    #    w/ overhanging bowsprit, overhanging slatted stern grating, boarding nettings,
    #    4 sweep oars, and twin cast-bronze `lantaka` rail swivels!
    # ==========================================================================
    xb_hull = MultiMatMeshBuilder("rs_pirate_prize_xebec_hull", mats)
    xb_draft = 1.25
    # Main hull body `15.4 m` (`z = -7.7 .. +7.7`) + overhanging stern grating (`z = -9.45`) + bowsprit (`z = +9.55`) => `~19.0 m` LOA!
    xb_dy = _add_decked_hull_shell(
        xb_hull, "rs_tarred_hull", "rs_teak_deck", "rs_crimson_wale",
        length=15.4, beam=5.12, depth=2.38, sheer_bow=0.68, sheer_stern=0.82,
        y_keel=-xb_draft, transom_frac=0.36, bow_frac=0.03, flat_bottom=0.20,
    )
    # Crimson & mahogany waist strakes + gunwale bulwark rails
    for sx in (-1.0, 1.0):
        wale_mid = [(sx * 2.48 * (math.sin(math.pi * float(u)) ** 0.42), 0.72 + 0.36 * abs(float(u) - 0.5), -7.2 + float(u) * 14.4)
                    for u in np.linspace(0.06, 0.94, 15)]
        xb_hull.add_polyline_tube("rs_mahogany_strake", wale_mid, radius=0.065, n_seg=7)

    # Signature Xebec Overhanging Slatted Stern Grating Gallery (`z = -7.30 .. -9.45`, `y = 1.68 .. 2.25`)
    for sx in (-1.38, -0.46, 0.46, 1.38):
        xb_hull.add_tube_between("rs_mahogany_strake", (sx, 1.35, -7.10), (sx * 0.88, 1.88, -9.42), 0.085, 0.065, n_seg=8)
    for gz in np.linspace(-7.35, -9.35, 11):
        w_st = 2.86 * (1.0 - 0.16 * ((-float(gz) - 7.35) / 2.0))
        gy = 1.56 + 0.30 * ((-float(gz) - 7.35) / 2.0)
        xb_hull.add_box("rs_teak_deck", (w_st, 0.055, 0.11), center=(0.0, gy, float(gz)))
    # Carved stern gallery taffrail balustrade & brass stern lantern (`z = -9.42`)
    for sx in (-1.0, 1.0):
        xb_hull.add_tube_between("rs_crimson_wale", (sx * 1.42, 2.05, -7.35), (sx * 1.22, 2.34, -9.40), 0.055, 0.048, n_seg=7)
    xb_hull.add_box("rs_crimson_wale", (2.48, 0.24, 0.10), center=(0.0, 2.26, -9.40))
    xb_hull.add_cylinder("rs_lantaka_bronze", 0.16, 0.12, 0.42, n_seg=10, center=(0.0, 2.68, -9.42))
    xb_hull.add_sphere("thr_fumarole_glow", 0.12, center=(0.0, 2.68, -9.42), n_seg=10, n_rings=8)

    # Signature Xebec Overhanging Beakhead Grating & Long Raked Bowsprit (`z = +7.30 .. +9.55` -> `19.0 m` LOA!)
    xb_hull.add_tube_between("rs_spar_pine", (0.0, 1.48, 6.20), (0.0, 2.62, 9.55), 0.135, 0.068, n_seg=10)
    for sx in (-1.0, 1.0):
        xb_hull.add_tube_between("rs_crimson_wale", (sx * 0.85, 1.62, 6.85), (0.0, 2.15, 8.65), 0.058, 0.038, n_seg=7)
        xb_hull.add_tube_between("rs_coir_cordage", (0.0, 2.58, 9.48), (sx * 1.25, 1.45, 6.40), 0.024, 0.024, n_seg=6)

    # Midships Deck Grating Hatch + Woven Coir Anti-Boarding Nettings along Port & Starboard Waist (`z = -3.8 .. +3.6`)!
    xb_hull.add_box("rs_mahogany_strake", (1.85, 0.22, 2.65), center=(0.0, xb_dy + 0.22, -0.35))
    for gz_h in np.linspace(-1.50, 0.80, 8):
        xb_hull.add_box("rs_teak_deck", (1.68, 0.05, 0.14), center=(0.0, xb_dy + 0.34, float(gz_h)))
    for sx in (-1.0, 1.0):
        for nz_p in np.linspace(-3.6, 3.4, 6):
            xw = sx * 2.38 * (math.sin(math.pi * ((float(nz_p) + 7.7) / 15.4)) ** 0.38)
            xb_hull.add_tube_between("rs_forged_iron", (xw, xb_dy + 0.35, float(nz_p)), (xw * 1.03, xb_dy + 1.22, float(nz_p)), 0.028, 0.022, n_seg=6)
        xb_hull.add_quad_panel(
            "rs_boarding_net", 6.95, 0.78,
            center=(sx * 2.38, xb_dy + 0.82, -0.10),
            rot=rot_y(math.pi * 0.5), double_sided=True,
        )
        # Quarter-rail bronze `lantaka` swivel stanchion posts (`z = -5.45`)
        xb_hull.add_cylinder("rs_mahogany_strake", 0.11, 0.13, 0.78, n_seg=10, center=(sx * 1.98, xb_dy + 0.68, -5.45))
        xb_hull.add_torus("rs_lantaka_bronze", 0.12, 0.024, n_maj=12, n_min=6, axis="y", offset=(sx * 1.98, xb_dy + 1.06, -5.45))

    # Three Raked Xebec Masts: Foremast (forward-raked! `z = +4.65`), Mainmast (`z = +0.25`), Mizzen (`z = -5.15`)
    xb_hull.add_tube_between("rs_spar_pine", (0.0, xb_dy, 4.45), (0.0, 9.65, 5.55), 0.145, 0.085, n_seg=10)
    xb_hull.add_tube_between("rs_spar_pine", (0.0, xb_dy, 0.25), (0.0, 11.45, 0.15), 0.165, 0.095, n_seg=10)
    xb_hull.add_tube_between("rs_spar_pine", (0.0, xb_dy, -5.15), (0.0, 8.15, -5.45), 0.120, 0.072, n_seg=10)
    for sx in (-1.0, 1.0):
        xb_hull.add_tube_between("rs_coir_cordage", (0.0, 9.20, 5.45), (sx * 1.95, xb_dy + 0.55, 4.35), 0.024, 0.024, n_seg=6)
        xb_hull.add_tube_between("rs_coir_cordage", (0.0, 10.90, 0.16), (sx * 2.38, xb_dy + 0.45, 0.10), 0.028, 0.028, n_seg=6)
        xb_hull.add_tube_between("rs_coir_cordage", (0.0, 7.75, -5.42), (sx * 1.88, xb_dy + 0.65, -5.20), 0.022, 0.022, n_seg=6)

    xb_fore_sail = MultiMatMeshBuilder("rs_xebec_fore_lateen", mats)
    _add_lateen_sail(xb_fore_sail, "rs_corsair_sail", "rs_spar_pine", yard_len=8.2, foot_len=5.8, h_drop=6.4, belly=0.42)

    xb_main_sail = MultiMatMeshBuilder("rs_xebec_main_lateen", mats)
    _add_lateen_sail(xb_main_sail, "rs_corsair_sail", "rs_spar_pine", yard_len=10.2, foot_len=7.2, h_drop=7.8, belly=0.48)

    xb_miz_sail = MultiMatMeshBuilder("rs_xebec_mizzen_lateen", mats)
    _add_lateen_sail(xb_miz_sail, "rs_corsair_sail", "rs_spar_pine", yard_len=6.4, foot_len=4.6, h_drop=5.0, belly=0.34)

    xb_rudder = MultiMatMeshBuilder("rs_xebec_rudder", mats)
    xb_rudder.add_box("rs_mahogany_strake", (0.14, 2.35, 0.72), center=(0.0, -0.75, -0.32))
    xb_rudder.add_tube_between("rs_spar_pine", (0.0, 0.52, -0.10), (0.0, 0.68, 1.55), 0.055, 0.040, n_seg=8)

    xb_lan_l = _build_lantaka_swivel("rs_xebec_lantaka_l", mats, side_x=-1.0)
    xb_lan_r = _build_lantaka_swivel("rs_xebec_lantaka_r", mats, side_x=1.0)

    xb_children: List[SceneNodeSpec] = [
        SceneNodeSpec("Pivot_ForeLateenYard", visual=xb_fore_sail, translation=(0.0, 6.45, 5.15)),
        SceneNodeSpec("Pivot_LateenYard", visual=xb_main_sail, translation=(0.0, 7.55, 0.18)),
        SceneNodeSpec("Pivot_MizzenLateenYard", visual=xb_miz_sail, translation=(0.0, 5.45, -5.32)),
        SceneNodeSpec("Pivot_Rudder", visual=xb_rudder, translation=(0.0, 0.85, -7.75)),
        SceneNodeSpec("Pivot_Lantaka_L", visual=xb_lan_l, translation=(-1.98, xb_dy + 1.08, -5.45)),
        SceneNodeSpec("Pivot_Lantaka_R", visual=xb_lan_r, translation=( 1.98, xb_dy + 1.08, -5.45)),
    ]
    for oi, (ox, oz) in enumerate(((-2.36, -2.2), (2.36, -2.2), (-2.36, 1.8), (2.36, 1.8))):
        oar_mb = MultiMatMeshBuilder(f"rs_xebec_oar_{oi}", mats)
        sx_o = -1.0 if ox < 0 else 1.0
        oar_mb.add_tube_between("rs_spar_pine", (-sx_o * 0.42, 0.24, 0.25), (sx_o * 0.14, -1.06, -1.55), 0.046, 0.032, n_seg=7)
        oar_mb.add_box("rs_mahogany_strake", (0.12, 0.14, 0.78), center=(sx_o * 0.18, -1.16, -1.82))
        xb_children.append(SceneNodeSpec(f"Pivot_Oar_{oi}", visual=oar_mb, translation=(ox, xb_dy + 0.35, oz)))

    xb_cargo = MultiMatMeshBuilder("rs_xebec_prize_cargo", mats)
    for cx_c, cz_c in ((-0.82, 2.35), (0.82, 2.35), (-0.75, -3.15), (0.75, -3.15)):
        # Iron-hooped `Ranjrum` contraband casks + seized spice chests
        xb_cargo.add_cylinder("rs_mahogany_strake", 0.28, 0.28, 0.68, axis="z", n_seg=12, center=(cx_c, 0.28, cz_c))
        for hz in (-0.22, 0.22):
            xb_cargo.add_torus("rs_forged_iron", 0.285, 0.018, n_maj=12, n_min=5, axis="z", offset=(cx_c, 0.28, cz_c + hz))
    xb_cargo.add_box("rs_crimson_wale", (0.78, 0.44, 0.52), center=(0.0, 0.22, 2.45))
    xb_cargo.add_box("rs_lantaka_bronze", (0.82, 0.08, 0.56), center=(0.0, 0.44, 2.45))
    xb_children.append(SceneNodeSpec("Slot_Cargo_RanjrumContraband", visual=xb_cargo, translation=(0.0, xb_dy + 0.12, 0.0)))
    xb_children.append(SceneNodeSpec("rs_pirate_prize_xebec_deck-convcolonly", collider=build_convex_box_collider((4.35, 0.26, 14.6), y0=xb_dy - 0.12, cx=0.0, cz=-0.4)))
    roots.append(SceneNodeSpec("rs_pirate_prize_xebec", visual=xb_hull, children=xb_children))

    # ==========================================================================
    # 2. `89s` `rs_isl_vinta_skiff` (~9.5 m x 3.8 m, draft = 0.42 m)
    #    Double-bamboo-outrigger Ring Isles shoal `vinta` skiff w/ vibrant polychrome
    #    geometric square lugsail & carved bow-scroll (`PROPOSAL-RING-ISLES.md:279`)!
    # ==========================================================================
    vt_hull = MultiMatMeshBuilder("rs_isl_vinta_skiff_hull", mats)
    vt_draft = 0.42
    vt_dy = _add_decked_hull_shell(
        vt_hull, "isl_carved_hull", "rs_teak_deck", "isl_okir_scroll",
        length=8.55, beam=1.12, depth=0.92, sheer_bow=0.38, sheer_stern=0.34,
        y_keel=-vt_draft, transom_frac=0.03, bow_frac=0.02, flat_bottom=0.18,
    )
    # Ornate Bifid Carved Okir / Sea-Fern Bow-Scroll (`panolong`, reaching `z = +4.82 m`) & Stern Finial (`z = -4.72 m`) => `9.54 m` LOA!
    vt_hull.add_polyline_taper(
        "isl_okir_scroll",
        [(0.0, 0.32, 3.95), (0.0, 0.62, 4.48), (0.0, 1.04, 4.82), (0.0, 1.24, 4.62)],
        0.11, 0.032, n_seg=9,
    )
    vt_hull.add_torus("isl_okir_scroll", 0.16, 0.036, n_maj=14, n_min=7, axis="x", offset=(0.0, 1.12, 4.62))
    # Lower jaw-scroll of bifid Sama/Ring-Isles `buaya` / sea-fern prow
    vt_hull.add_polyline_taper(
        "isl_okir_scroll",
        [(0.0, 0.14, 3.98), (0.0, 0.24, 4.55), (0.0, 0.42, 4.78)],
        0.085, 0.026, n_seg=8,
    )
    vt_hull.add_polyline_taper(
        "isl_okir_scroll",
        [(0.0, 0.30, -3.95), (0.0, 0.68, -4.45), (0.0, 1.06, -4.72)],
        0.095, 0.028, n_seg=8,
    )

    # Double Golden Bamboo Outrigger Floats (`katig` at `x = +-1.76 m` -> `3.80 m` total beam!)
    for sx in (-1.0, 1.0):
        # Twin stacked golden bamboo culms per side with upturned wave-skimming tips
        for dy_b, rad_b, len_b in ((0.00, 0.135, 7.35), (0.20, 0.095, 6.65)):
            b_pts = [
                (sx * 1.76, -0.04 + dy_b + (0.24 if abs(zf) > 0.82 else 0.0), zf * 0.5 * len_b)
                for zf in (-1.0, -0.78, 0.0, 0.78, 1.0)
            ]
            vt_hull.add_polyline_tube("isl_golden_bamboo", b_pts, radius=rad_b, n_seg=10)
            for nz_node in np.linspace(-0.42 * len_b, 0.42 * len_b, 7):
                vt_hull.add_torus("isl_rattan_lashing", rad_b * 1.03, 0.014, n_maj=10, n_min=5, axis="z",
                                  offset=(sx * 1.76, -0.04 + dy_b, float(nz_node)))

    # 3 Curved Bamboo `batangan` Cross-Booms + Slatted Bamboo Side-Walkways (`lantay`)
    for bz in (-2.05, 0.0, 2.05):
        arch_b = [
            (-1.76, 0.18, bz), (-1.15, vt_dy + 0.34, bz), (0.0, vt_dy + 0.38, bz),
            ( 1.15, vt_dy + 0.34, bz), ( 1.76, 0.18, bz),
        ]
        vt_hull.add_polyline_tube("isl_golden_bamboo", arch_b, radius=0.068, n_seg=9)
        for lx in (-1.76, -0.52, 0.52, 1.76):
            ly = 0.18 if abs(lx) > 1.2 else vt_dy + 0.34
            vt_hull.add_torus("isl_rattan_lashing", 0.082, 0.022, n_maj=10, n_min=5, axis="x", offset=(lx, ly, bz))

    for sx in (-1.0, 1.0):
        for bx_slat in (0.72, 0.94, 1.16):
            vt_hull.add_cylinder("isl_golden_bamboo", 0.036, 0.036, 4.35, axis="z", n_seg=8,
                                 center=(sx * bx_slat, vt_dy + 0.38, 0.0))

    # Bamboo Tripod Mast (`tadjuk` — two side legs + forward forestay leg meeting at `y = +5.65 m`)
    apex_vt = (0.0, 5.65, 0.75)
    vt_hull.add_tube_between("isl_golden_bamboo", (-0.48, vt_dy + 0.25, 0.45), apex_vt, 0.068, 0.046, n_seg=9)
    vt_hull.add_tube_between("isl_golden_bamboo", ( 0.48, vt_dy + 0.25, 0.45), apex_vt, 0.068, 0.046, n_seg=9)
    vt_hull.add_tube_between("isl_golden_bamboo", ( 0.00, vt_dy + 0.28, 2.35), apex_vt, 0.062, 0.044, n_seg=9)
    vt_hull.add_sphere("isl_rattan_lashing", 0.10, center=apex_vt, n_seg=10, n_rings=7)

    vt_sail = MultiMatMeshBuilder("rs_vinta_polychrome_sail", mats)
    _add_square_lugsail(vt_sail, "isl_vinta_sail", "isl_golden_bamboo", w=4.35, h=4.25, belly=0.40)

    vt_paddle = MultiMatMeshBuilder("rs_vinta_steering_paddle", mats)
    vt_paddle.add_tube_between("isl_carved_hull", (0.0, 0.35, 0.0), (0.0, -0.62, -0.95), 0.038, 0.028, n_seg=7)
    vt_paddle.add_box("isl_okir_scroll", (0.045, 0.34, 0.66), center=(0.0, -0.70, -1.12))

    vt_cargo = MultiMatMeshBuilder("rs_vinta_pearl_baskets", mats)
    for bz_c in (-1.05, 1.35):
        vt_cargo.add_cylinder("thr_pandan_mat", 0.22, 0.27, 0.34, n_seg=12, center=(0.0, 0.17, bz_c))
        vt_cargo.add_torus("isl_rattan_lashing", 0.275, 0.022, n_maj=12, n_min=5, axis="y", offset=(0.0, 0.33, bz_c))
    vt_cargo.add_torus("rs_coir_cordage", 0.24, 0.055, n_maj=12, n_min=6, axis="y", offset=(0.0, 0.06, -1.85))

    roots.append(SceneNodeSpec("rs_isl_vinta_skiff", visual=vt_hull, children=[
        SceneNodeSpec("Pivot_YardSail", visual=vt_sail, translation=(0.0, 3.35, 0.55)),
        SceneNodeSpec("Pivot_Paddle", visual=vt_paddle, translation=(0.42, vt_dy + 0.26, -3.05)),
        SceneNodeSpec("Slot_Cargo_PearlShellBaskets", visual=vt_cargo, translation=(0.0, vt_dy + 0.06, 0.0)),
        SceneNodeSpec("rs_isl_vinta_skiff_deck-convcolonly", collider=build_convex_box_collider((2.65, 0.22, 6.8), y0=vt_dy + 0.08, cx=0.0, cz=0.0)),
    ]))

    # ==========================================================================
    # 3. `89t` `rs_throne_vaipou_dugout` (~7.8 m x 1.35 m, draft = 0.36 m)
    #    Fire-hollowed dark Throne hardwood `Vai Pou` river & crater-lagoon dugout canoe
    #    w/ pandan rain-canopy hoop, fumarole-lantern bow post & copper-shod river-poles!
    # ==========================================================================
    vp_hull = MultiMatMeshBuilder("rs_throne_vaipou_dugout_hull", mats)
    vp_draft = 0.36
    vp_floor_y = _add_hollow_dugout_hull(
        vp_hull, "thr_oiled_hardwood", "thr_charred_ironwood", "thr_oiled_hardwood",
        length=7.80, beam=1.35, depth=0.78, y_keel=-vp_draft,
        sheer_bow=0.34, sheer_stern=0.26, wall_t=0.068,
    )
    # Recessed grated river-bilge floorduckboards + 4 solid adzed hardwood cross-thwarts!
    vp_hull.add_box("rs_teak_deck", (0.72, 0.045, 5.20), center=(0.0, vp_floor_y + 0.03, 0.0))
    for tz in (-2.45, -1.05, 1.05, 2.35):
        taper_w = 1.18 * (math.sin(math.pi * ((tz + 3.9) / 7.8)) ** 0.52)
        vp_hull.add_box("thr_oiled_hardwood", (taper_w, 0.065, 0.24), center=(0.0, 0.28, tz))

    # Arched Woven Pandan Rain-Canopy Hoop (`z = -1.25 .. +1.25`, `y_apex = 1.54 m`)!
    n_ribs, n_arc = 6, 13
    rib_zs = np.linspace(-1.22, 1.22, n_ribs)
    arc_angs = np.linspace(-0.46 * math.pi, 0.46 * math.pi, n_arc)
    P_can = np.zeros((n_ribs, n_arc, 3), dtype=np.float32)
    N_can = np.zeros((n_ribs, n_arc, 3), dtype=np.float32)
    UV_can = np.zeros((n_ribs, n_arc, 2), dtype=np.float32)
    for ir, rz in enumerate(rib_zs):
        rib_pts = []
        for ia, ang in enumerate(arc_angs):
            sa, ca = math.sin(float(ang)), math.cos(float(ang))
            px = 0.64 * sa
            py = 0.42 + 1.08 * ca
            P_can[ir, ia] = (px, py, float(rz))
            N_can[ir, ia] = (sa, ca, 0.0)
            UV_can[ir, ia] = ((float(rz) + 1.22) / 0.8, ia / float(n_arc - 1) * 2.2)
            rib_pts.append((px, py - 0.018, float(rz)))
        vp_hull.add_polyline_tube("isl_golden_bamboo", rib_pts, radius=0.024, n_seg=7)
    for sx_str in (-0.58, 0.0, 0.58):
        sy_str = 0.42 + 1.08 * math.cos(math.asin(sx_str / 0.64))
        vp_hull.add_tube_between("isl_golden_bamboo", (sx_str, sy_str, -1.26), (sx_str, sy_str, 1.26), 0.022, 0.022, n_seg=7)

    tris_c1, tris_c2 = [], []
    for ir in range(n_ribs - 1):
        for ia in range(n_arc - 1):
            a = ir * n_arc + ia
            tris_c1.extend([a, a + 1, a + n_arc + 1, a, a + n_arc + 1, a + n_arc])
            tris_c2.extend([a, a + n_arc + 1, a + 1, a, a + n_arc, a + n_arc + 1])
    vp_hull.add_raw("thr_pandan_mat", P_can.reshape(-1, 3), N_can.reshape(-1, 3), UV_can.reshape(-1, 2), np.asarray(tris_c1, np.uint32))
    vp_hull.add_raw("thr_pandan_mat", (P_can - 0.016 * N_can).reshape(-1, 3), (-N_can).reshape(-1, 3), UV_can.reshape(-1, 2), np.asarray(tris_c2, np.uint32))

    # Carved Fumarole-Lantern Bow Post (`z = +3.35 .. +3.72`) w/ Copper Cage & Glowing Amber Geyserite Core!
    vp_hull.add_polyline_taper(
        "thr_oiled_hardwood",
        [(0.0, 0.48, 3.32), (0.0, 1.22, 3.55), (0.0, 1.48, 3.74), (0.0, 1.36, 3.86)],
        0.068, 0.032, n_seg=8,
    )
    vp_hull.add_cylinder("thr_copper_shoe", 0.016, 0.016, 0.18, n_seg=6, center=(0.0, 1.27, 3.86))
    vp_hull.add_cylinder("thr_copper_shoe", 0.13, 0.09, 0.05, n_seg=10, center=(0.0, 1.18, 3.86))
    vp_hull.add_sphere("thr_fumarole_glow", 0.095, center=(0.0, 1.06, 3.86), n_seg=10, n_rings=8)
    vp_hull.add_cylinder("thr_copper_shoe", 0.08, 0.11, 0.05, n_seg=10, center=(0.0, 0.94, 3.86))

    # Pair of Spare Copper-Shod Ironwood River-Poles Lashed Along Starboard Gunwale Chocks
    for dy_sp in (0.44, 0.50):
        vp_hull.add_tube_between("isl_golden_bamboo", (0.58, dy_sp, -2.35), (0.52, dy_sp + 0.04, 2.35), 0.022, 0.018, n_seg=7)
        vp_hull.add_cylinder("thr_copper_shoe", 0.024, 0.014, 0.22, axis="z", n_seg=8, center=(0.58, dy_sp, -2.44))

    vp_pole = MultiMatMeshBuilder("rs_vaipou_punt_pole", mats)
    vp_pole.add_tube_between("isl_golden_bamboo", (0.0, 1.45, 0.35), (0.18, -1.15, -1.05), 0.026, 0.022, n_seg=8)
    vp_pole.add_cylinder("thr_copper_shoe", 0.028, 0.016, 0.24, axis="y", n_seg=8, center=(0.19, -1.18, -1.07))

    vp_paddle = MultiMatMeshBuilder("rs_vaipou_paddle", mats)
    vp_paddle.add_tube_between("thr_oiled_hardwood", (0.0, 0.38, 0.0), (0.0, -0.52, -0.78), 0.032, 0.024, n_seg=7)
    vp_paddle.add_box("thr_oiled_hardwood", (0.038, 0.28, 0.54), center=(0.0, -0.58, -0.92))

    vp_cargo = MultiMatMeshBuilder("rs_vaipou_placer_cargo", mats)
    # Wooden `Vai Pou` gold-washing batea pan + sealed Ranj gourds & pandan indigo bundles under rain canopy
    vp_cargo.add_cylinder("thr_oiled_hardwood", 0.28, 0.12, 0.11, n_seg=14, center=(0.0, 0.10, 0.45))
    for gz_r in (-0.52, -0.12):
        vp_cargo.add_sphere("isl_okir_scroll", 0.16, center=(-0.16, 0.18, gz_r), scale_xyz=(1.0, 1.25, 1.0))
        vp_cargo.add_cylinder("isl_rattan_lashing", 0.045, 0.055, 0.08, n_seg=8, center=(-0.16, 0.38, gz_r))
    vp_cargo.add_box("thr_pandan_mat", (0.34, 0.22, 0.46), center=(0.18, 0.14, -0.32))

    roots.append(SceneNodeSpec("rs_throne_vaipou_dugout", visual=vp_hull, children=[
        SceneNodeSpec("Pivot_PuntPole", visual=vp_pole, translation=(-0.36, 0.58, -2.55)),
        SceneNodeSpec("Pivot_Paddle", visual=vp_paddle, translation=(0.34, 0.44, -2.65)),
        SceneNodeSpec("Slot_Cargo_PlacerGoldRanj", visual=vp_cargo, translation=(0.0, vp_floor_y + 0.05, 0.0)),
        SceneNodeSpec("rs_throne_vaipou_dugout_deck-convcolonly", collider=build_convex_box_collider((1.05, 0.18, 6.2), y0=vp_floor_y - 0.04, cx=0.0, cz=0.0)),
    ]))

    tot_tris, tot_bytes, stats = export_pbr_setpieces_glb(
        OUT_GLB, "RingseaCorsairAndShoalVessels", roots, mats,
        "godot/tools/build_ringsea_corsair_shoal_vessels.py",
    )
    assert_glb_100pct_pbr(OUT_GLB)

    vessel_meta_specs = {
        "rs_pirate_prize_xebec": {
            "name": "Hookfleet & Corsair Prize Xebec (PF-01)",
            "culture": "hookfleet",
            "family": "raider",
            "role": "9 t contraband prize sloop and three-masted corsair xebec",
            "propulsion": ["sail", "oars"],
            "hull": "monohull",
            "crew": 28,
            "wealth": "guild",
            "draft": xb_draft,
            "deckY": round(xb_dy, 3),
            "blurb": "Sleek three-masted lateen-rigged 9 t Hookfleet & Noah's Regret prize xebec with overhanging bowsprit, slatted stern grating, coir boarding nettings, and twin bronze lantaka rail swivels.",
            "fixtures": [
                {"pos": [0.0, 2.68, -9.42], "dir": [0, 0, -1], "kind": "lantern", "color": [1.0, 0.70, 0.30], "range": 11, "amp": 1.0},
            ],
        },
        "rs_isl_vinta_skiff": {
            "name": "Ring Isles Double-Outrigger Vinta Skiff",
            "culture": "ringsea-islander",
            "family": "coaster",
            "role": "double-bamboo-outrigger shoal skiff and pearl/reef runner",
            "propulsion": ["sail", "paddles"],
            "hull": "outrigger",
            "crew": 4,
            "wealth": "common",
            "draft": vt_draft,
            "deckY": round(vt_dy + 0.18, 3),
            "blurb": "Fast double-bamboo-outrigger Ring Isles shoal vinta skiff carrying a vibrant polychrome geometric square lugsail and openwork carved okir bow-scroll.",
            "fixtures": [],
        },
        "rs_throne_vaipou_dugout": {
            "name": "Vai Pou Kipuka River & Lagoon Dugout",
            "culture": "kipuka",
            "family": "rivercraft",
            "role": "placer-river and geothermal crater-lagoon dugout canoe",
            "propulsion": ["poles", "paddles"],
            "hull": "dugout",
            "crew": 3,
            "wealth": "common",
            "draft": vp_draft,
            "deckY": round(vp_floor_y + 0.05, 3),
            "blurb": "Fire-hollowed dark Throne ironwood Vai Pou river and geyser-lagoon dugout with arched pandan rain-canopy hoop, copper-caged fumarole bow lantern, and copper-shod river poles.",
            "fixtures": [
                {"pos": [0.0, 1.06, 3.86], "dir": [0, 0, 1], "kind": "lantern", "color": [1.0, 0.74, 0.28], "range": 9, "amp": 0.95},
            ],
        },
    }

    prototypes_json = {}
    manifest_pieces = {}
    order_keys = []

    for r_nm, r_tr, bmin, bmax in stats:
        dims = bmax - bmin
        w_m = round(float(dims[0]), 3)
        h_m = round(float(dims[1]), 3)
        d_m = round(float(dims[2]), 3)
        air_h = round(float(bmax[1]), 3)
        bounds_6 = [round(float(bmin[0]), 3), round(float(bmin[1]), 3), round(float(bmin[2]), 3),
                    round(float(bmax[0]), 3), round(float(bmax[1]), 3), round(float(bmax[2]), 3)]
        vm = vessel_meta_specs[r_nm]
        order_keys.append(r_nm)

        prototypes_json[f"{r_nm}#0"] = {
            "node": r_nm,
            "key": r_nm,
            "v": 0,
            "variantName": "Standard",
            "w": w_m,
            "d": d_m,
            "h": h_m,
            "airH": air_h,
            "draft": round(float(vm["draft"]), 3),
            "deckY": vm["deckY"],
            "bounds": bounds_6,
            "tris": int(r_tr),
            "fixtures": vm["fixtures"],
            "surfaces": [],
        }
        manifest_pieces[r_nm] = {
            "key": r_nm,
            "name": vm["name"],
            "culture": vm["culture"],
            "family": vm["family"],
            "role": vm["role"],
            "propulsion": vm["propulsion"],
            "hull": vm["hull"],
            "crew": vm["crew"],
            "wealth": vm["wealth"],
            "blurb": vm["blurb"],
            "w": w_m,
            "d": d_m,
            "h": h_m,
            "draft": round(float(vm["draft"]), 3),
            "deckY": vm["deckY"],
            "variants": 1,
            "variantNames": ["Standard"],
            "waterline": True,
            "airH": air_h,
            "tris": int(r_tr),
            "bounds": bounds_6,
        }
        print(f"  [VESSEL] {r_nm:<25} | {r_tr:6d} tris | L={d_m:5.2f}m W={w_m:5.2f}m H={h_m:5.2f}m | y=[{bmin[1]:+5.2f}, {bmax[1]:+5.2f}]")

    glb_sidecar = {
        "format": "krator-vehicles-glb-meta",
        "version": 1,
        "collectionId": "ringsea_corsair_shoal",
        "category": "vessel",
        "waterline": True,
        "texDirs": ["core/materials/library"],
        "glbFile": OUT_GLB.name,
        "bytes": int(tot_bytes),
        "protoCount": len(order_keys),
        "totalTris": int(tot_tris),
        "prototypes": prototypes_json,
    }
    OUT_GLB_JSON.write_text(json.dumps(glb_sidecar, indent=2) + "\n", encoding="utf-8", newline="\n")

    stage_manifest = {
        "collection_id": "ringsea_corsair_shoal",
        "glb_file": OUT_GLB.name,
        "canon_audit": {
            "zeijani_sea_ships": 0,
            "andaru_watercraft": 0,
            "andaru_wheeled_vehicles": 0,
        },
        "collection": {
            "id": "ringsea_corsair_shoal",
            "name": "Ring Sea Corsair, Islander Vinta & Throne Kipuka Watercraft",
            "category": "vessel",
            "waterline": True,
            "glbFile": OUT_GLB.name,
            "source": "godot/tools/build_ringsea_corsair_shoal_vessels.py",
            "texDirs": ["core/materials/library"],
            "blurb": "Three 1K PBR multi-material hulls (89r Hookfleet/Pirate Prize Xebec, 89s Ring Isles Vinta Skiff, 89t Vai Pou Kipuka River Dugout) moored at true y=0 waterline with walkable convex deck colliders and articulated pivots.",
            "pieceCount": len(order_keys),
            "protoCount": len(order_keys),
            "totalTris": int(tot_tris),
            "bytes": int(tot_bytes),
            "cultures": ["hookfleet", "kipuka", "ringsea-islander"],
            "order": order_keys,
            "pieces": manifest_pieces,
        },
    }
    OUT_STAGE_MANIFEST.write_text(json.dumps(stage_manifest, indent=2) + "\n", encoding="utf-8", newline="\n")
    print(f"  [OK] Exported {OUT_GLB.name} ({tot_bytes / (1024 * 1024):.2f} MiB, {tot_tris} tris) + .glb.json + {OUT_STAGE_MANIFEST.name}")


if __name__ == "__main__":
    build_all_vessels()
