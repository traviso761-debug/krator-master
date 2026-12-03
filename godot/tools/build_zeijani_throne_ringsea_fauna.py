#!/usr/bin/env python3
"""
Ring Sea, Zeijani Dhelv & Throne Geothermal Rigged Fauna Builder (`0` Meshy Spend!)
===================================================================================
Generates `godot/data/fauna/zeijani_throne_ringsea_fauna_rigged.glb` containing `5`
multi-joint skinned & animated species with `1024x1024` 3-map + Emissive PBR textures
and organic, alive `rough = 0.04` 3D glossy gaze eyes (sclera, striated iris, pupil,
and dual specular catchlights — never blank orbs!):

  1. `rs_giant_sea_lion` (`4.20 m` L x `1.85 m` H) — Maned Ring Sea rookery bull sea-lion
     faithful to `kits/fauna/krator-fauna-ringsea.js`, thick battle-scarred neck-mane,
     whiskered muzzle, bull canines, articulated fore/hind flippers (`idle_breathe`,
     `galumph_walk`, `walk_cycle`, `walk`, `swim_cycle`, `bark_rear`).
  2. `zeijani_cave_olm_salamander` (`2.60 m` L x `0.68 m` H) — Pale leucistic,
     bioluminescent-spotted Dhelv troglodyte pack-newt / giant cave salamander
     (`kits/zeijani/PLAN.md:527`) w/ 6 feathery crimson-iridescent external gills,
     finned paddle tail, opalescent cave-eyes, and zero-iron native-copper & woven
     cave-reed pannier socket `Slot_Tack_ZeijaniCopperPannier` (`idle_breathe`,
     `walk_cycle`, `walk`, `swim_cycle`).
  3. `throne_maleo_geothermal_bird` (`1.10 m` L x `0.86 m` H) — Black-and-salmon-breasted
     casqued `Maleo` volcanic sand-nester of `Noah's Regret` / `Maleo Sands`
     (`PROPOSAL-THRONE.md:184`), helmeted cranial knob, strong 4-clawed digging feet
     (`idle_breathe`, `strut_walk`, `walk_cycle`, `walk`, `sand_dig`, `peck_cycle`).
  4. `rs_wild_coconut_crab` (`1.50 m` L) — Untacked Ring Isles coastal giant coconut
     land-crab packed from `kits/fauna/models/giant-land-crab.json` w/ 3D glossy
     eyestalk gaze eyes (`idle_breathe`, `idle_graze`, `walk_cycle`, `walk`, `attack_strike`).
  5. `islander_village_taro_pig` (`1.40 m` L) — Ring Isles village tusked taro pig packed
     from `kits/fauna/models/pig.json` w/ curved ivory tusks & 3D glossy hazel gaze eyes
     (`idle_breathe`, `idle_graze`, `walk_cycle`, `walk`, `peck_cycle`).
"""

from __future__ import annotations

import math
import sys
from pathlib import Path
from typing import Dict, List, Tuple

import numpy as np
from PIL import Image, ImageDraw

TOOLS_DIR = Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parent.parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from _trailside_pbr import assert_glb_100pct_pbr, rot_x, rot_y, rot_z
import build_cluster3_beast_rider_mounts as BR

OUT_FAUNA_GLB = REPO_ROOT / "godot" / "data" / "fauna" / "zeijani_throne_ringsea_fauna_rigged.glb"
TAU = 2.0 * math.pi


# ==============================================================================
# 1. 1024x1024 3-Map + Emissive PBR Atlas (`ZeijaniThroneRingseaFaunaPBR`)
# ==============================================================================

FAUNA_UV_TILES: Dict[str, Tuple[float, float, float, float]] = {
    # Top row (`v = 0.000 .. 0.125`): 5 organic `rough = 0.04` 3D glossy gaze eye tiles + ivory/claw tile
    "eye_sealion_espresso":     (0.0000, 0.000, 0.1250, 0.125),
    "eye_olm_opalescent":       (0.1250, 0.000, 0.2500, 0.125),
    "eye_maleo_amber":          (0.2500, 0.000, 0.3750, 0.125),
    "eye_crab_ruby":            (0.3750, 0.000, 0.5000, 0.125),
    "eye_pig_hazel":            (0.5000, 0.000, 0.6250, 0.125),
    "ivory_tusk_claw":          (0.6250, 0.000, 1.0000, 0.125),
    # Row 2 (`v = 0.125 .. 0.500`): Ring Sea Giant Sea-Lion sleek coat, scarred bull mane & leathery flippers
    "sealion_sleek_coat":       (0.0000, 0.125, 0.3750, 0.500),
    "sealion_scarred_mane":     (0.3750, 0.125, 0.7500, 0.500),
    "sealion_flipper_leathery": (0.7500, 0.125, 1.0000, 0.500),
    # Row 3 (`v = 0.500 .. 0.750`): Zeijani Cave Olm biolume hide, crimson-iridescent gills, zero-iron copper & cave-reed tack
    "olm_biolume_hide":         (0.0000, 0.500, 0.3750, 0.750),
    "olm_iridescent_gill":      (0.3750, 0.500, 0.5625, 0.750),
    "zeijani_copper_hammered":  (0.5625, 0.500, 0.78125, 0.750),
    "zeijani_cave_reed_weave":  (0.78125, 0.500, 1.0000, 0.750),
    # Row 4 (`v = 0.750 .. 1.000`): Throne Maleo obsidian plumage, salmon-rose breast, cranial casque & megapode legs
    "maleo_obsidian_plumage":   (0.0000, 0.750, 0.3750, 1.000),
    "maleo_salmon_breast":      (0.3750, 0.750, 0.6875, 1.000),
    "maleo_casque_and_legs":    (0.6875, 0.750, 1.0000, 1.000),
}


def map_r4_fauna_uv(tile: str, u: np.ndarray, v: np.ndarray, sub_v: Tuple[float, float] = (0.0, 1.0)) -> np.ndarray:
    u0, v0, u1, v1 = FAUNA_UV_TILES[tile]
    pad_u = 0.015 * (u1 - u0)
    pad_v = 0.015 * (v1 - v0)
    sv0 = v0 + sub_v[0] * (v1 - v0) + pad_v
    sv1 = v0 + sub_v[1] * (v1 - v0) - pad_v
    su0, su1 = u0 + pad_u, u1 - pad_u
    uu = su0 + np.clip(u, 0.0, 1.0) * (su1 - su0)
    vv = sv0 + np.clip(v, 0.0, 1.0) * (sv1 - sv0)
    return np.stack([uu, vv], axis=-1).astype(np.float32)


def _paint_organic_eye_tile(
    tw: int,
    th: int,
    sclera_rgb: Tuple[float, float, float],
    limbus_rgb: Tuple[float, float, float],
    iris_outer_rgb: Tuple[float, float, float],
    iris_inner_rgb: Tuple[float, float, float],
    pupil_rx: float = 0.30,
    pupil_ry: float = 0.30,
    emi_iris_rgb: Tuple[float, float, float] = (0.0, 0.0, 0.0),
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Paints an organic, living vertebrate/crustacean eye with shaded sclera, dark limbal ring,
    radially striated two-tone iris, sharp pupil, dual corneal specular catchlights, and `rough = 0.04`."""
    yy, xx = np.mgrid[0:th, 0:tw]
    nx = (xx + 0.5) / tw * 2.0 - 1.0
    ny = (yy + 0.5) / th * 2.0 - 1.0
    rr = np.sqrt(nx * nx + ny * ny)
    ang = np.arctan2(ny, nx)

    # Organic sclera with subtle corner vascular warmth & spherical shading
    scl_shade = np.clip(1.04 - 0.28 * (rr ** 1.5), 0.65, 1.05)
    scl = np.array(sclera_rgb, dtype=np.float64)[None, None, :] * scl_shade[:, :, None]

    # Radial iris fibers (32 + 71 harmonic striations so iris looks alive up close)
    fibers = 0.5 + 0.32 * np.sin(ang * 32.0 + 1.5 * np.sin(rr * 9.0)) + 0.18 * np.cos(ang * 71.0 - 2.0 * rr)
    t_rad = np.clip((rr - pupil_rx) / max(0.72 - pupil_rx, 0.08), 0.0, 1.0)
    iris_col = (
        np.array(iris_inner_rgb, dtype=np.float64)[None, None, :] * (1.0 - t_rad[:, :, None])
        + np.array(iris_outer_rgb, dtype=np.float64)[None, None, :] * t_rad[:, :, None]
    ) * (0.80 + 0.36 * fibers[:, :, None])

    # Dark limbal ring around outer iris (`rr ~ 0.68..0.76`)
    w_limbus = np.exp(-(((rr - 0.72) / 0.055) ** 2))
    iris_with_limbus = iris_col * (1.0 - 0.72 * w_limbus[:, :, None]) + np.array(limbus_rgb)[None, None, :] * (0.72 * w_limbus[:, :, None])

    w_iris = 1.0 - BR.smoothstep(0.70, 0.78, rr)
    pr = np.sqrt((nx / max(pupil_rx, 0.05)) ** 2 + (ny / max(pupil_ry, 0.05)) ** 2)
    w_pupil = 1.0 - BR.smoothstep(0.86, 1.04, pr)

    alb = scl * (1.0 - w_iris[:, :, None]) + iris_with_limbus * w_iris[:, :, None]
    pupil_col = np.array([0.015, 0.015, 0.022], dtype=np.float64)[None, None, :]
    alb = alb * (1.0 - w_pupil[:, :, None]) + pupil_col * w_pupil[:, :, None]

    # Crisp primary upper-left sky catchlight + secondary lower-right water bounce catchlight!
    c1 = np.exp(-(((nx + 0.25) / 0.13) ** 2 + ((ny + 0.27) / 0.10) ** 2))
    c2 = np.exp(-(((nx - 0.23) / 0.065) ** 2 + ((ny - 0.22) / 0.055) ** 2))
    catch = np.clip(c1 + 0.68 * c2, 0.0, 1.0)
    alb = alb * (1.0 - catch[:, :, None]) + np.array([0.99, 0.99, 1.00])[None, None, :] * catch[:, :, None]

    emi = np.array(emi_iris_rgb, dtype=np.float64)[None, None, :] * (w_iris * (1.0 - w_pupil))[:, :, None]
    hgt = 0.50 + 0.24 * np.clip(1.0 - rr, 0.0, 1.0)
    rgh = np.full((th, tw), 0.04, dtype=np.float64)
    return alb, hgt, rgh, emi


def build_r4_fauna_atlas() -> Tuple[bytes, bytes, bytes, bytes]:
    S = 1024
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    emissive = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.45, dtype=np.float64)
    metal = np.zeros((S, S), dtype=np.float64)
    ao = np.ones((S, S), dtype=np.float64)

    def put_tile(tile_nm: str, alb, hgt, rgh, met=0.0, emi=None, tile_ao=None):
        u0, v0, u1, v1 = FAUNA_UV_TILES[tile_nm]
        x0, y0, x1, y1 = int(round(u0 * S)), int(round(v0 * S)), int(round(u1 * S)), int(round(v1 * S))
        albedo[y0:y1, x0:x1] = np.clip(alb, 0.01, 0.99)
        height[y0:y1, x0:x1] = hgt
        rough[y0:y1, x0:x1] = np.clip(rgh, 0.04, 0.99)
        metal[y0:y1, x0:x1] = np.clip(met, 0.0, 1.0)
        if emi is not None:
            emissive[y0:y1, x0:x1] = np.clip(emi, 0.0, 1.0)
        if tile_ao is not None:
            ao[y0:y1, x0:x1] = np.clip(tile_ao, 0.40, 1.0)

    # --- 1. 5 Organic `rough = 0.04` 3D Glossy Gaze Eye Tiles (`128x128` each) ---
    ea, eh, er, ee = _paint_organic_eye_tile(
        128, 128, (0.82, 0.76, 0.70), (0.08, 0.05, 0.04), (0.28, 0.15, 0.08), (0.44, 0.24, 0.12), 0.34, 0.34
    )
    put_tile("eye_sealion_espresso", ea, eh, er, emi=ee)
    ea, eh, er, ee = _paint_organic_eye_tile(
        128, 128, (0.88, 0.85, 0.92), (0.20, 0.24, 0.42), (0.34, 0.78, 0.86), (0.68, 0.94, 0.98), 0.26, 0.26,
        emi_iris_rgb=(0.18, 0.54, 0.62)
    )
    put_tile("eye_olm_opalescent", ea, eh, er, emi=ee)
    ea, eh, er, ee = _paint_organic_eye_tile(
        128, 128, (0.94, 0.80, 0.26), (0.14, 0.08, 0.03), (0.72, 0.34, 0.08), (0.95, 0.62, 0.14), 0.30, 0.30
    )
    put_tile("eye_maleo_amber", ea, eh, er, emi=ee)
    ea, eh, er, ee = _paint_organic_eye_tile(
        128, 128, (0.32, 0.18, 0.14), (0.08, 0.03, 0.03), (0.52, 0.10, 0.08), (0.78, 0.20, 0.12), 0.32, 0.32
    )
    put_tile("eye_crab_ruby", ea, eh, er, emi=ee)
    ea, eh, er, ee = _paint_organic_eye_tile(
        128, 128, (0.90, 0.83, 0.79), (0.12, 0.08, 0.05), (0.38, 0.24, 0.11), (0.58, 0.38, 0.17), 0.30, 0.28
    )
    put_tile("eye_pig_hazel", ea, eh, er, emi=ee)

    # Ivory canine / boar tusk / keratin claw tile (`384x128`)
    tw_iv, th_iv = 384, 128
    yy_iv = np.broadcast_to(np.linspace(0.0, 1.0, th_iv)[:, None], (th_iv, tw_iv))
    xx_iv = np.broadcast_to(np.linspace(0.0, 1.0, tw_iv)[None, :], (th_iv, tw_iv))
    flutes_iv = 0.5 + 0.5 * np.sin(xx_iv * TAU * 28.0)
    iv_alb = (
        np.array([0.62, 0.54, 0.40])[None, None, :] * (1.0 - yy_iv[:, :, None])
        + np.array([0.93, 0.90, 0.80])[None, None, :] * yy_iv[:, :, None]
    ) * (0.93 + 0.10 * flutes_iv[:, :, None])
    put_tile("ivory_tusk_claw", iv_alb, 0.18 * flutes_iv, 0.24)

    # --- 2. Ring Sea Giant Sea-Lion Tiles (`v = 0.125 .. 0.500`, `h = 384`) ---
    # `sealion_sleek_coat` (`384x384`): golden-brown `0x8a5a2a` dorsal -> warm tan `0xb88a52` ventral + wet hair grain
    tw_sl, th_sl = 384, 384
    yy_sl = np.broadcast_to(np.linspace(0.0, 1.0, th_sl)[:, None], (th_sl, tw_sl))
    xx_sl = np.broadcast_to(np.linspace(0.0, 1.0, tw_sl)[None, :], (th_sl, tw_sl))
    fbm_sl = BR._fbm(th_sl, tw_sl, [(14, 14, 0.55), (42, 42, 0.45)], 4101)
    hair_sl = 0.5 + 0.5 * np.sin(xx_sl * TAU * 68.0 + 1.8 * fbm_sl) * np.cos(yy_sl * TAU * 22.0)
    w_belly = BR.smoothstep(0.52, 0.86, yy_sl + 0.05 * fbm_sl)
    c_coat = np.array([0.54, 0.35, 0.165])[None, None, :] * (0.86 + 0.24 * hair_sl[:, :, None])
    c_bel = np.array([0.72, 0.54, 0.32])[None, None, :] * (0.88 + 0.20 * hair_sl[:, :, None])
    sl_alb = c_coat * (1.0 - w_belly[:, :, None]) + c_bel * w_belly[:, :, None]
    put_tile("sealion_sleek_coat", sl_alb, 0.22 * hair_sl + 0.12 * fbm_sl, 0.20)

    # `sealion_scarred_mane` (`384x384`): coarse dark chestnut `0x6a3e1c` bull mane + pale rookery fight scars!
    mane_strands = 0.5 + 0.5 * np.sin(xx_sl * TAU * 34.0 + 2.8 * fbm_sl) * np.cos(yy_sl * TAU * 14.0 - 1.4 * fbm_sl)
    mane_alb = np.array([0.415, 0.243, 0.110])[None, None, :] * (0.76 + 0.42 * mane_strands[:, :, None])
    im_sc = Image.new("L", (tw_sl, th_sl), 0)
    dsc = ImageDraw.Draw(im_sc)
    for sx0, sy0, sx1, sy1 in ((58, 72, 142, 118), (210, 96, 304, 154), (112, 224, 198, 258), (248, 240, 326, 294)):
        dsc.line([(sx0, sy0), (sx1, sy1)], fill=215, width=5)
    scar_w = (np.asarray(im_sc, dtype=np.float64) / 255.0)
    mane_alb = mane_alb * (1.0 - 0.55 * scar_w[:, :, None]) + np.array([0.70, 0.56, 0.46])[None, None, :] * (0.55 * scar_w[:, :, None])
    put_tile("sealion_scarred_mane", mane_alb, 0.46 * mane_strands - 0.20 * scar_w, 0.58 - 0.22 * scar_w)

    # `sealion_flipper_leathery` (`256x384`): wet dark-umber paddle hide w/ digital rays
    tw_fl, th_fl = 256, 384
    yy_fl = np.broadcast_to(np.linspace(0.0, 1.0, th_fl)[:, None], (th_fl, tw_fl))
    xx_fl = np.broadcast_to(np.linspace(0.0, 1.0, tw_fl)[None, :], (th_fl, tw_fl))
    rays_fl = 0.5 + 0.5 * np.sin(xx_fl * TAU * 16.0)
    fl_alb = np.array([0.19, 0.13, 0.095])[None, None, :] * (0.84 + 0.24 * rays_fl[:, :, None])
    put_tile("sealion_flipper_leathery", fl_alb, 0.22 * rays_fl, 0.16)

    # --- 3. Zeijani Cave Olm + Zero-Iron Copper & Cave-Reed Tack (`v = 0.500 .. 0.750`, `h = 256`) ---
    tw_om, th_om = 384, 256
    yy_om = np.broadcast_to(np.linspace(0.0, 1.0, th_om)[:, None], (th_om, tw_om))
    xx_om = np.broadcast_to(np.linspace(0.0, 1.0, tw_om)[None, :], (th_om, tw_om))
    fbm_om = BR._fbm(th_om, tw_om, [(16, 16, 0.6), (44, 44, 0.4)], 4203)
    w_om_v = BR.smoothstep(0.55, 0.88, yy_om)
    olm_base = (
        np.array([0.82, 0.77, 0.84])[None, None, :] * (1.0 - w_om_v[:, :, None])
        + np.array([0.92, 0.88, 0.90])[None, None, :] * w_om_v[:, :, None]
    ) * (0.92 + 0.12 * fbm_om[:, :, None])
    # Bioluminescent cyan-aqua & lilac lateral-line ocelli spots!
    im_ob = Image.new("RGB", (tw_om, th_om), (0, 0, 0))
    dob = ImageDraw.Draw(im_ob)
    rng_ob = np.random.default_rng(4219)
    for k_sp in range(46):
        px_o = float(rng_ob.uniform(22, tw_om - 22))
        py_o = float(rng_ob.uniform(36, int(th_om * 0.72)))
        rr_o = float(rng_ob.uniform(4.5, 11.5))
        dob.ellipse([px_o - rr_o, py_o - rr_o, px_o + rr_o, py_o + rr_o], fill=(64, 232, 224))
        if rr_o > 7.5:
            dob.ellipse([px_o - rr_o * 0.45, py_o - rr_o * 0.45, px_o + rr_o * 0.45, py_o + rr_o * 0.45], fill=(176, 252, 255))
    ob_arr = np.asarray(im_ob, dtype=np.float64) / 255.0
    ob_w = np.clip(ob_arr.max(axis=-1, keepdims=True), 0.0, 1.0)
    olm_alb = olm_base * (1.0 - 0.68 * ob_w) + ob_arr * 0.88
    put_tile("olm_biolume_hide", olm_alb, 0.10 * fbm_om + 0.14 * ob_w[..., 0], 0.12, emi=ob_arr * 0.64)

    # `olm_iridescent_gill` (`192x256`): feathery crimson-violet external gill filaments!
    tw_gl, th_gl = 192, 256
    yy_gl = np.broadcast_to(np.linspace(0.0, 1.0, th_gl)[:, None], (th_gl, tw_gl))
    xx_gl = np.broadcast_to(np.linspace(0.0, 1.0, tw_gl)[None, :], (th_gl, tw_gl))
    fronds = 0.5 + 0.5 * np.sin(xx_gl * TAU * 26.0)
    gill_alb = (
        np.array([0.68, 0.14, 0.30])[None, None, :] * (1.0 - yy_gl[:, :, None])
        + np.array([0.88, 0.36, 0.64])[None, None, :] * yy_gl[:, :, None]
    ) * (0.80 + 0.34 * fronds[:, :, None])
    gill_emi = np.array([0.24, 0.06, 0.20])[None, None, :] * (yy_gl * fronds)[:, :, None]
    put_tile("olm_iridescent_gill", gill_alb, 0.34 * fronds, 0.22, emi=gill_emi)

    # `zeijani_copper_hammered` (`224x256`): hammered Dhelv native copper w/ turquoise-verdigris patina (`0%` iron!)
    tw_cp, th_cp = 224, 256
    fbm_cp = BR._fbm(th_cp, tw_cp, [(12, 12, 0.55), (36, 36, 0.45)], 4231)
    peen = 0.5 + 0.5 * np.cos(np.linspace(0.0, TAU * 14.0, tw_cp)[None, :] + 2.2 * fbm_cp) * np.cos(np.linspace(0.0, TAU * 16.0, th_cp)[:, None] - 2.2 * fbm_cp)
    w_pat = BR.smoothstep(0.66, 0.88, fbm_cp)
    cop_alb = (
        np.array([0.78, 0.44, 0.25])[None, None, :] * (0.86 + 0.24 * peen[:, :, None]) * (1.0 - w_pat[:, :, None])
        + np.array([0.30, 0.58, 0.50])[None, None, :] * w_pat[:, :, None]
    )
    put_tile("zeijani_copper_hammered", cop_alb, 0.28 * peen, 0.28 + 0.36 * w_pat, met=0.86 * (1.0 - 0.65 * w_pat))

    # `zeijani_cave_reed_weave` (`224x256`): top 0..0.72 woven cave-reed basketry + turquoise cord; bottom 0.72..1.0 glow-fungus lantern!
    yy_rd = np.broadcast_to(np.linspace(0.0, 1.0, th_cp)[:, None], (th_cp, tw_cp))
    xx_rd = np.broadcast_to(np.linspace(0.0, 1.0, tw_cp)[None, :], (th_cp, tw_cp))
    weave = 0.5 + 0.5 * np.sin(xx_rd * TAU * 20.0) * np.sin(yy_rd * TAU * 24.0)
    reed_alb = np.array([0.72, 0.61, 0.42])[None, None, :] * (0.78 + 0.36 * weave[:, :, None])
    # Turquoise cordage band (`v = 0.56..0.72`) + Dhelv bioluminescent cave-fungus pod (`v = 0.74..1.0`)
    m_turq = (yy_rd >= 0.56) & (yy_rd < 0.72)
    m_fung = yy_rd >= 0.72
    reed_alb = np.where(m_turq[:, :, None], np.array([0.18, 0.56, 0.58])[None, None, :] * (0.82 + 0.28 * weave[:, :, None]), reed_alb)
    reed_alb = np.where(m_fung[:, :, None], np.array([0.38, 0.92, 0.80])[None, None, :], reed_alb)
    reed_emi = np.where(m_fung[:, :, None], np.array([0.32, 0.86, 0.72])[None, None, :], 0.0)
    put_tile("zeijani_cave_reed_weave", reed_alb, 0.36 * weave, np.where(m_fung, 0.18, 0.68), emi=reed_emi)

    # --- 4. Throne Maleo Geothermal Bird Tiles (`v = 0.750 .. 1.000`, `h = 256`) ---
    # `maleo_obsidian_plumage` (`384x256`): volcanic glossy black plumage w/ subtle violet-slate feather barbs
    tw_m1, th_m1 = 384, 256
    yy_m1 = np.broadcast_to(np.linspace(0.0, 1.0, th_m1)[:, None], (th_m1, tw_m1))
    xx_m1 = np.broadcast_to(np.linspace(0.0, 1.0, tw_m1)[None, :], (th_m1, tw_m1))
    barbs = 0.5 + 0.5 * np.sin(xx_m1 * TAU * 42.0 + 4.0 * yy_m1) * np.cos(yy_m1 * TAU * 12.0)
    mal_blk = np.array([0.10, 0.105, 0.135])[None, None, :] * (0.76 + 0.44 * barbs[:, :, None])
    put_tile("maleo_obsidian_plumage", mal_blk, 0.28 * barbs, 0.34)

    # `maleo_salmon_breast` (`320x256`): warm apricot-salmon breast plumage (`#eb9880` -> `#f5bfb0`)
    tw_m2, th_m2 = 320, 256
    yy_m2 = np.broadcast_to(np.linspace(0.0, 1.0, th_m2)[:, None], (th_m2, tw_m2))
    xx_m2 = np.broadcast_to(np.linspace(0.0, 1.0, tw_m2)[None, :], (th_m2, tw_m2))
    down_b = 0.5 + 0.5 * np.sin(xx_m2 * TAU * 36.0) * np.cos(yy_m2 * TAU * 16.0)
    mal_sal = (
        np.array([0.91, 0.58, 0.48])[None, None, :] * (1.0 - 0.45 * yy_m2[:, :, None])
        + np.array([0.96, 0.76, 0.68])[None, None, :] * (0.45 * yy_m2[:, :, None])
    ) * (0.90 + 0.16 * down_b[:, :, None])
    put_tile("maleo_salmon_breast", mal_sal, 0.20 * down_b, 0.46)

    # `maleo_casque_and_legs` (`320x256`):
    #   sub_v 0.00..0.34: dark slate-horn helmeted cranial casque (`#1f222b`)
    #   sub_v 0.34..0.64: coral-orange bill & golden orbital skin (`#de6a2c`)
    #   sub_v 0.64..1.00: blue-grey scaled megapode digging legs (`#465062`)
    yy_m3 = yy_m2
    scales_m3 = 0.5 + 0.5 * np.cos(xx_m2 * TAU * 28.0) * np.cos(yy_m3 * TAU * 34.0)
    casq_c = np.array([0.13, 0.14, 0.18])[None, None, :] * (0.88 + 0.20 * scales_m3[:, :, None])
    bill_c = np.array([0.86, 0.42, 0.18])[None, None, :] * (0.90 + 0.16 * scales_m3[:, :, None])
    legs_c = np.array([0.28, 0.33, 0.41])[None, None, :] * (0.82 + 0.30 * scales_m3[:, :, None])
    m3_alb = np.where(yy_m3[:, :, None] < 0.34, casq_c, np.where(yy_m3[:, :, None] < 0.64, bill_c, legs_c))
    m3_rgh = np.where(yy_m3 < 0.64, 0.28, 0.48)
    put_tile("maleo_casque_and_legs", m3_alb, 0.26 * scales_m3, m3_rgh)

    nrm_rgb, orm_rgb = BR._height_to_normal_and_orm(height, rough, metal, ao=ao, strength=2.1)
    return BR._encode_jpg(albedo, 92), BR._encode_jpg(nrm_rgb, 91), BR._encode_jpg(orm_rgb, 91), BR._encode_jpg(emissive, 90)


def _assert_eye_seated(species_nm: str, eye_ctr: np.ndarray, radius: float, ref_pts: np.ndarray) -> None:
    dists = np.linalg.norm(ref_pts.astype(np.float64) - eye_ctr[None, :], axis=-1)
    min_d = float(dists.min())
    assert min_d <= radius * 1.45 + 0.018, (
        f"{species_nm}: eye at {eye_ctr.round(4)} floating off skull (min_d={min_d:.4f}, r={radius:.4f})!"
    )


# ==============================================================================
# 2. Procedural Species Builders (1-3) + Repo Meshy Zero-Spend Rig Builders (4-5)
# ==============================================================================

def build_rs_giant_sea_lion() -> Dict:
    """1. `rs_giant_sea_lion` (`4.20 m` L x `1.85 m` H) — Maned Ring Sea rookery bull sea-lion
    faithful to `kits/fauna/krator-fauna-ringsea.js` (`FA_RS_SEALION[0]`)."""
    bones = [
        ("Pelvis",       None,          ( 0.00, 0.48, -0.78)),
        ("Spine",        "Pelvis",      ( 0.00, 0.64, -0.05)),
        ("Chest",        "Spine",       ( 0.00, 0.82,  0.68)),
        ("Neck1",        "Chest",       ( 0.00, 1.12,  1.12)),
        ("Neck2",        "Neck1",       ( 0.00, 1.40,  1.34)),
        ("Head",         "Neck2",       ( 0.00, 1.54,  1.52)),
        ("Jaw",          "Head",        ( 0.00, 1.42,  1.68)),
        ("EarL",         "Head",        ( 0.18, 1.72,  1.45)),
        ("EarR",         "Head",        (-0.18, 1.72,  1.45)),
        ("Tail1",        "Pelvis",      ( 0.00, 0.48, -1.52)),
        ("ForeL_Upper",  "Chest",       ( 0.44, 0.62,  0.88)),
        ("ForeL_Mid",    "ForeL_Upper", ( 0.68, 0.32,  0.84)),
        ("ForeL_Paddle", "ForeL_Mid",   ( 0.84, 0.04,  0.72)),
        ("ForeR_Upper",  "Chest",       (-0.44, 0.62,  0.88)),
        ("ForeR_Mid",    "ForeR_Upper", (-0.68, 0.32,  0.84)),
        ("ForeR_Paddle", "ForeR_Mid",   (-0.84, 0.04,  0.72)),
        ("HindL_Upper",  "Pelvis",      ( 0.16, 0.36, -1.28)),
        ("HindL_Paddle", "HindL_Upper", ( 0.32, 0.05, -1.96)),
        ("HindR_Upper",  "Pelvis",      (-0.16, 0.36, -1.28)),
        ("HindR_Paddle", "HindR_Upper", (-0.32, 0.05, -1.96)),
    ]
    bnames = [b[0] for b in bones]
    acc = BR.SkinnedBuilder(bnames, map_r4_fauna_uv)

    # Thick torpedo fuselage (`z = -1.62 .. +1.48`), deepest at shoulders (`r = 0.54 x 0.50`), upright bull neck!
    torpedo_c = BR.catmull_rom([
        [0.0, 0.46, -1.60, 0.06, 0.07],
        [0.0, 0.50, -1.24, 0.26, 0.29],
        [0.0, 0.62, -0.52, 0.46, 0.44],
        [0.0, 0.74,  0.28, 0.54, 0.50],
        [0.0, 0.88,  0.86, 0.45, 0.48],
        [0.0, 1.15,  1.20, 0.34, 0.37],
        [0.0, 1.46,  1.42, 0.26, 0.29],
    ], 48)
    acc.add_tube(
        torpedo_c[:, :3], torpedo_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Neck2", "Head"]),
        "sealion_sleek_coat", (0.04, 0.96), n_seg=28,
    )

    # Shaggy Battle-Scarred Bull Neck-Mane (`Neck1 -> Neck2`, layered tufted collars!)
    mane_c = BR.catmull_rom([
        [0.0, 0.96, 0.94, 0.42, 0.45],
        [0.0, 1.18, 1.18, 0.41, 0.44],
        [0.0, 1.38, 1.35, 0.35, 0.38],
        [0.0, 1.50, 1.44, 0.28, 0.31],
    ], 22)
    acc.add_tube(
        mane_c[:, :3], mane_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Chest", "Neck1", "Neck2", "Head"]),
        "sealion_scarred_mane", (0.04, 0.96), n_seg=22,
    )
    # Sculpted shaggy mane crest tufts around neck & shoulders so silhouette reads unmistakably as a bull sea-lion!
    for ring_i, (yc, zc, rx_m, ry_m) in enumerate(((1.04, 1.04, 0.41, 0.44), (1.22, 1.22, 0.39, 0.42), (1.36, 1.34, 0.33, 0.36))):
        b_ring = "Neck1" if ring_i < 2 else "Neck2"
        for k_t in range(10):
            ang = -0.78 * math.pi + (k_t / 9.0) * 1.56 * math.pi
            bx = rx_m * math.sin(ang)
            by = yc + ry_m * math.cos(ang)
            tx = (rx_m + 0.065) * math.sin(ang)
            ty = yc + (ry_m + 0.055) * math.cos(ang) - 0.05
            acc.add_tube([[bx, by, zc + 0.03], [tx, ty, zc - 0.09]], [[0.065, 0.045], [0.016, 0.012]],
                         b_ring, "sealion_scarred_mane", (0.08, 0.92), n_seg=6)

    # Skull, Muzzle, Dark Wet Nose, Articulated Lower Jaw, Ivory Bull Canines & 12 Whiskers!
    head_c = BR.catmull_rom([
        [0.0, 1.52, 1.36, 0.25, 0.27],
        [0.0, 1.58, 1.62, 0.20, 0.21],
        [0.0, 1.51, 1.86, 0.135, 0.125],
        [0.0, 1.47, 2.02, 0.088, 0.082],
    ], 22)
    acc.add_tube(head_c[:, :3], head_c[:, 3:5], "Head", "sealion_sleek_coat", (0.04, 0.72), n_seg=20)
    # Sagittal crest on mature bull crown (`y_max ~ 1.85 m`!)
    acc.add_ellipsoid((0.0, 1.76, 1.52), (0.12, 0.095, 0.17), "Head", "sealion_scarred_mane", (0.10, 0.85), n_lat=8, n_lon=12)
    # Dark wet nose pad (`z = +2.07 m`)
    acc.add_ellipsoid((0.0, 1.49, 2.04), (0.058, 0.044, 0.042), "Head", "sealion_flipper_leathery", (0.10, 0.90), n_lat=8, n_lon=10)
    # Lower jaw (`Jaw`)
    jaw_c = BR.catmull_rom([
        [0.0, 1.41, 1.60, 0.125, 0.065],
        [0.0, 1.39, 1.82, 0.092, 0.052],
        [0.0, 1.39, 1.98, 0.062, 0.038],
    ], 12)
    acc.add_tube(jaw_c[:, :3], jaw_c[:, 3:5], "Jaw", "sealion_sleek_coat", (0.55, 0.96), n_seg=12)

    head_snap = np.vstack(acc.pos[-4:])
    for s in (-1.0, 1.0):
        ectr = acc.add_gaze_eye(
            s, (s * 0.162, 1.62, 1.71), 0.036, "Head",
            "eye_sealion_espresso", gaze_dir=(s * 0.74, 0.16, 0.65),
            eyelid_tile="sealion_sleek_coat", eyelid_sub=(0.06, 0.46), ref_pts=head_snap,
        )
        _assert_eye_seated("rs_giant_sea_lion", ectr, 0.036, head_snap)
        # Small rolled otariid external ear pinna (`EarL` / `EarR`)
        eb = "EarL" if s > 0 else "EarR"
        acc.add_ellipsoid((s * 0.195, 1.72, 1.46), (0.028, 0.062, 0.032), eb, "sealion_flipper_leathery",
                          (0.10, 0.90), n_lat=7, n_lon=9, rot3=rot_z(-s * 0.36))
        # Upper bull canine (`ivory_tusk_claw`)
        acc.add_tube([[s * 0.056, 1.43, 1.91], [s * 0.062, 1.33, 1.94]], [[0.016, 0.018], [0.004, 0.004]],
                     "Head", "ivory_tusk_claw", (0.08, 0.92), n_seg=7)
        # 6 stiff sensory vibrissae whiskers per side
        for kw in range(6):
            wz = 1.83 + kw * 0.026
            wy = 1.46 - (kw % 3) * 0.016
            acc.add_tube(
                [[s * 0.065, wy, wz], [s * 0.28, wy - 0.045 - kw * 0.012, wz + 0.06]],
                [[0.005, 0.005], [0.0018, 0.0018]], "Head", "ivory_tusk_claw", (0.20, 0.95), n_seg=4,
            )

    # Short otariid tail (`Tail1`)
    acc.add_tube([[0.0, 0.49, -1.50], [0.0, 0.44, -1.72]], [[0.055, 0.055], [0.020, 0.020]],
                 "Tail1", "sealion_sleek_coat", (0.08, 0.60), n_seg=8)

    # Long Load-Bearing Fore-Flippers (`ForeL` / `ForeR`) w/ 3 Keratin Nails Each!
    for s, pre in ((1.0, "ForeL"), (-1.0, "ForeR")):
        fore_c = BR.catmull_rom([
            [s * 0.44, 0.64, 0.92, 0.13, 0.16],
            [s * 0.68, 0.34, 0.86, 0.085, 0.18],
            [s * 0.84, 0.05, 0.74, 0.048, 0.22],
            [s * 0.94, 0.025, 0.60, 0.022, 0.16],
        ], 18)
        acc.add_tube(
            fore_c[:, :3], fore_c[:, 3:5],
            lambda u, p=pre: BR.chain_w(u, ["Chest", f"{p}_Upper", f"{p}_Mid", f"{p}_Paddle"]),
            "sealion_flipper_leathery", (0.06, 0.94), n_seg=14,
        )
        for kn in (-1, 0, 1):
            acc.add_tube(
                [[s * 0.86, 0.035, 0.74 + kn * 0.085], [s * 0.92, 0.015, 0.76 + kn * 0.095]],
                [[0.015, 0.012], [0.004, 0.004]], f"{pre}_Paddle", "ivory_tusk_claw", (0.08, 0.65), n_seg=5,
            )

    # Trailing Folded Hind-Flippers (`HindL` / `HindR`, reaching `z = -2.12 m` -> `4.20 m` total length!)
    for s, pre in ((1.0, "HindL"), (-1.0, "HindR")):
        hind_c = BR.catmull_rom([
            [s * 0.15, 0.38, -1.25, 0.13, 0.13],
            [s * 0.25, 0.20, -1.70, 0.12, 0.065],
            [s * 0.34, 0.04, -2.12, 0.21, 0.032],
        ], 16)
        acc.add_tube(
            hind_c[:, :3], hind_c[:, 3:5],
            lambda u, p=pre: BR.chain_w(u, ["Pelvis", f"{p}_Upper", f"{p}_Paddle"]),
            "sealion_flipper_leathery", (0.06, 0.94), n_seg=14,
        )

    return BR.finalize_species_package(
        "rs_giant_sea_lion", "ringsea_sealion", bones, acc, None, {}, [],
        target_L=4.20, target_H=1.85,
        clips=["idle_breathe", "galumph_walk", "walk_cycle", "walk", "swim_cycle", "bark_rear"],
        flying=False, stride_mps=1.25, min_tris=3800, max_tris=16000,
    )


def build_zeijani_cave_olm_salamander() -> Dict:
    """2. `zeijani_cave_olm_salamander` (`2.60 m` L x `0.68 m` H) — Pale leucistic, bioluminescent-spotted
    Dhelv troglodyte pack-newt / giant cave salamander (`kits/zeijani/PLAN.md:527`), fitted with
    zero-iron copper & woven cave-reed pannier socket `Slot_Tack_ZeijaniCopperPannier`!"""
    bones = [
        ("Pelvis",       None,           ( 0.00, 0.32, -0.36)),
        ("Spine1",       "Pelvis",       ( 0.00, 0.35,  0.02)),
        ("Socket_Pack",  "Spine1",       ( 0.00, 0.56,  0.06)),
        ("Spine2",       "Spine1",       ( 0.00, 0.36,  0.38)),
        ("Chest",        "Spine2",       ( 0.00, 0.35,  0.68)),
        ("Neck",         "Chest",        ( 0.00, 0.36,  0.90)),
        ("Head",         "Neck",         ( 0.00, 0.37,  1.06)),
        ("Jaw",          "Head",         ( 0.00, 0.31,  1.14)),
        ("GillL",        "Head",         ( 0.16, 0.39,  0.96)),
        ("GillR",        "Head",         (-0.16, 0.39,  0.96)),
        ("Tail1",        "Pelvis",       ( 0.00, 0.30, -0.72)),
        ("Tail2",        "Tail1",        ( 0.00, 0.27, -1.04)),
        ("Tail3",        "Tail2",        ( 0.00, 0.24, -1.28)),
        ("FrontL_Upper", "Chest",        ( 0.20, 0.30,  0.66)),
        ("FrontL_Lower", "FrontL_Upper", ( 0.36, 0.16,  0.70)),
        ("FrontL_Foot",  "FrontL_Lower", ( 0.42, 0.03,  0.78)),
        ("FrontR_Upper", "Chest",        (-0.20, 0.30,  0.66)),
        ("FrontR_Lower", "FrontR_Upper", (-0.36, 0.16,  0.70)),
        ("FrontR_Foot",  "FrontR_Lower", (-0.42, 0.03,  0.78)),
        ("BackL_Upper",  "Pelvis",       ( 0.19, 0.28, -0.36)),
        ("BackL_Lower",  "BackL_Upper",  ( 0.35, 0.15, -0.40)),
        ("BackL_Foot",   "BackL_Lower",  ( 0.40, 0.03, -0.32)),
        ("BackR_Upper",  "Pelvis",       (-0.19, 0.28, -0.36)),
        ("BackR_Lower",  "BackR_Upper",  (-0.35, 0.15, -0.40)),
        ("BackR_Foot",   "BackR_Lower",  (-0.40, 0.03, -0.32)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = BR.SkinnedBuilder(bnames, map_r4_fauna_uv)

    # Sinuous elongated cave-proteid body (`z = -1.30 .. +1.30` -> `2.60 m` total length!)
    body_c = BR.catmull_rom([
        [0.0, 0.24, -1.30, 0.018, 0.055],
        [0.0, 0.27, -1.02, 0.055, 0.105],
        [0.0, 0.30, -0.68, 0.115, 0.135],
        [0.0, 0.33, -0.34, 0.185, 0.165],
        [0.0, 0.36,  0.06, 0.215, 0.185],
        [0.0, 0.36,  0.46, 0.210, 0.180],
        [0.0, 0.35,  0.76, 0.185, 0.155],
        [0.0, 0.37,  0.98, 0.195, 0.125],
        [0.0, 0.37,  1.18, 0.165, 0.088],
        [0.0, 0.35,  1.30, 0.095, 0.048],
    ], 56)
    acc.add_tube(
        body_c[:, :3], body_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Tail3", "Tail2", "Tail1", "Pelvis", "Spine1", "Spine2", "Chest", "Neck", "Head", "Head"]),
        "olm_biolume_hide", (0.04, 0.96), n_seg=26,
    )

    # Lower spatulate amphibian mandible (`Jaw`)
    jaw_c = BR.catmull_rom([
        [0.0, 0.31, 1.02, 0.155, 0.042],
        [0.0, 0.30, 1.16, 0.135, 0.034],
        [0.0, 0.31, 1.28, 0.082, 0.022],
    ], 12)
    acc.add_tube(jaw_c[:, :3], jaw_c[:, 3:5], "Jaw", "olm_biolume_hide", (0.58, 0.96), n_seg=12)

    # Dorsolateral Cave-Adapted Opalescent `rough = 0.04` 3D Glossy Gaze Eyes!
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        ectr = acc.add_gaze_eye(
            s, (s * 0.145, 0.415, 1.11), 0.028, "Head",
            "eye_olm_opalescent", gaze_dir=(s * 0.68, 0.36, 0.64),
            eyelid_tile="olm_biolume_hide", eyelid_sub=(0.08, 0.48), ref_pts=head_snap,
        )
        _assert_eye_seated("zeijani_cave_olm_salamander", ectr, 0.028, head_snap)

    # 3 Pairs (`6` Total) of Feathery Crimson-Iridescent External Branchial Gill Plumes (`GillL` / `GillR`)!
    for s, gbone in ((1.0, "GillL"), (-1.0, "GillR")):
        for gi, (dy_g, dz_g, span_g) in enumerate(((0.06, 0.01, 0.24), (0.01, -0.04, 0.27), (-0.04, -0.09, 0.21))):
            stalk = BR.catmull_rom([
                [s * 0.16, 0.38 + dy_g * 0.4, 0.97 + dz_g],
                [s * (0.16 + 0.55 * span_g), 0.43 + dy_g, 0.90 + dz_g],
                [s * (0.16 + span_g), 0.46 + dy_g * 1.3, 0.80 + dz_g],
            ], 10)
            acc.add_tube(stalk, [[0.022, 0.016]] * 5 + [[0.012, 0.008]] * 5, gbone, "olm_iridescent_gill", (0.06, 0.94), n_seg=7)
            # Feathery gill frond fin-blade along each stalk
            P_gf = np.zeros((10, 5, 3), dtype=np.float64)
            for ir in range(10):
                u_f = ir / 9.0
                drop = 0.065 * math.sin(math.pi * (u_f ** 0.75))
                for ic, vf in enumerate(np.linspace(0.0, 1.0, 5)):
                    P_gf[ir, ic] = stalk[ir] + np.array([0.0, -drop * vf, -0.045 * vf])
            if s < 0:
                P_gf = P_gf[:, ::-1, :]
            acc.add_double_sheet(P_gf, gbone, "olm_iridescent_gill", (0.08, 0.95), thick=0.008)

    # Translucent Dorsal-to-Caudal Paddle Tail Fin Crest (`Spine2 -> Tail3`)
    P_fin = np.zeros((22, 6, 3), dtype=np.float64)
    W_fin = []
    for ir, u_t in enumerate(np.linspace(0.0, 1.0, 22)):
        z_t = 0.15 - 1.45 * u_t
        y_base = 0.46 - 0.20 * u_t
        h_crest = 0.13 * math.sin(math.pi * (u_t ** 0.82))
        w_row = BR.chain_w(u_t, ["Spine1", "Pelvis", "Tail1", "Tail2", "Tail3"])
        W_fin.append([w_row for _ in range(6)])
        for ic, vf in enumerate(np.linspace(0.0, 1.0, 6)):
            P_fin[ir, ic] = [0.0, y_base + h_crest * vf, z_t]
    uu_f = np.broadcast_to(np.linspace(0.0, 1.0, 6)[None, :], (22, 6))
    vv_f = np.broadcast_to(np.linspace(0.0, 1.0, 22)[:, None], (22, 6))
    UV_fin = map_r4_fauna_uv("olm_biolume_hide", uu_f, vv_f, sub_v=(0.06, 0.65))
    acc.add_grid(P_fin, UV_fin, W_fin, closed_u=False, flip=False)
    acc.add_grid(P_fin + np.array([0.006, 0.0, 0.0]), UV_fin, W_fin, closed_u=False, flip=True)

    # 4 Splayed Cave-Clinging Amphibian Limbs w/ 4 Gripping Toes Each
    for pre, top_b in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.062, 0.068), (0.046, 0.048), (0.036, 0.036)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], top_b,
            "olm_biolume_hide", (0.12, 0.88), n_seg=12, sub_per_seg=6,
            foot_r=(0.055, 0.022, 0.068), n_claws=4, claw_len=0.038,
            claw_tile="olm_iridescent_gill", claw_sub=(0.15, 0.85),
        )

    # --- Cultural Tack: `Slot_Tack_ZeijaniCopperPannier` (STRICT ZERO FERROUS IRON — Native Copper + Woven Cave-Reed + Glow-Fungus!) ---
    t_cop = BR.SkinnedBuilder(bnames, map_r4_fauna_uv)
    # Woven cave-reed dorsal pack pad (`Spine1`..`Spine2`)
    P_pad = np.zeros((9, 13, 3), dtype=np.float64)
    for ir, zf in enumerate(np.linspace(-0.24, 0.42, 9)):
        for ic, uf in enumerate(np.linspace(-1.0, 1.0, 13)):
            ang = uf * 1.15
            P_pad[ir, ic] = [0.225 * math.sin(ang), 0.36 + 0.195 * math.cos(ang), zf]
    t_cop.add_double_sheet(P_pad, "Spine1", "zeijani_cave_reed_weave", sub_v=(0.02, 0.54), thick=0.016)
    # Hammered native-copper saddle-tree arches (`zeijani_copper_hammered`) + turquoise belly cinches
    for z_arch in (-0.16, 0.34):
        arch_c = BR.catmull_rom([
            [-0.22, 0.36, z_arch], [-0.14, 0.57, z_arch], [0.0, 0.62, z_arch], [0.14, 0.57, z_arch], [0.22, 0.36, z_arch]
        ], 11)
        t_cop.add_tube(arch_c, [[0.018, 0.016]] * 11, "Spine1", "zeijani_copper_hammered", (0.04, 0.96), n_seg=8)
        angs = np.linspace(0.0, TAU, 21); angs[-1] = 0.0
        cinch = np.column_stack([0.225 * np.sin(angs), 0.36 + 0.195 * np.cos(angs), np.full_like(angs, z_arch)])
        t_cop.add_tube(cinch, [[0.020, 0.009]] * 21, "Spine1", "zeijani_cave_reed_weave", (0.57, 0.70), n_seg=6, cap_start=False, cap_end=False)

    # Twin Woven Cave-Reed Pannier Baskets w/ Hammered Copper Rim Hoops & Sealed Copper Specimen Tubes!
    for s in (-1.0, 1.0):
        bx, by, bz = s * 0.285, 0.39, 0.09
        t_cop.add_box((bx, by, bz), (0.095, 0.135, 0.24), "Spine1", "zeijani_cave_reed_weave", (0.02, 0.54))
        # Copper rim band + lid clasp
        t_cop.add_box((bx, by + 0.125, bz), (0.102, 0.022, 0.248), "Spine1", "zeijani_copper_hammered", (0.04, 0.96))
        t_cop.add_tube([[bx, by + 0.15, bz - 0.18], [bx, by + 0.15, bz + 0.18]], [[0.028, 0.028], [0.028, 0.028]],
                       "Spine1", "zeijani_copper_hammered", (0.04, 0.96), n_seg=8)
    # Forward Dhelv Copper-Caged Bioluminescent Cave-Fungus Guide Lantern (`Chest`)!
    t_cop.add_tube([[0.0, 0.52, 0.62], [0.0, 0.66, 0.80]], [[0.016, 0.016], [0.012, 0.012]],
                   "Chest", "zeijani_copper_hammered", (0.04, 0.96), n_seg=7)
    t_cop.add_ellipsoid((0.0, 0.57, 0.82), (0.048, 0.062, 0.048), "Chest", "zeijani_cave_reed_weave", (0.76, 0.98), n_lat=8, n_lon=10)
    t_cop.add_torus((0.0, 0.57, 0.82), (0.0, 1.0, 0.0), 0.054, 0.010, "Chest", "zeijani_copper_hammered", (0.04, 0.96), n_maj=10, n_min=6)

    return BR.finalize_species_package(
        "zeijani_cave_olm_salamander", "zeijani_cave_olm", bones, acc, None,
        {"Slot_Tack_ZeijaniCopperPannier": t_cop}, ["Socket_Pack"],
        target_L=2.60, target_H=0.66,
        clips=["idle_breathe", "walk_cycle", "walk", "swim_cycle"],
        flying=False, stride_mps=1.05, min_tris=3800, max_tris=16000,
    )


def build_throne_maleo_geothermal_bird() -> Dict:
    """3. `throne_maleo_geothermal_bird` (`1.10 m` L x `0.86 m` H) — Black-and-salmon-breasted
    casqued `Maleo` volcanic sand-nester of `Noah's Regret` / `Maleo Sands` (`PROPOSAL-THRONE.md:184`)."""
    bones = [
        ("Pelvis",      None,          ( 0.00, 0.44, -0.06)),
        ("Chest",       "Pelvis",      ( 0.00, 0.48,  0.14)),
        ("Neck1",       "Chest",       ( 0.00, 0.60,  0.26)),
        ("Neck2",       "Neck1",       ( 0.00, 0.71,  0.31)),
        ("Head",        "Neck2",       ( 0.00, 0.77,  0.35)),
        ("Beak",        "Head",        ( 0.00, 0.75,  0.44)),
        ("WingL_Base",  "Chest",       ( 0.14, 0.51,  0.12)),
        ("WingL_Tip",   "WingL_Base",  ( 0.16, 0.43, -0.22)),
        ("WingR_Base",  "Chest",       (-0.14, 0.51,  0.12)),
        ("WingR_Tip",   "WingR_Base",  (-0.16, 0.43, -0.22)),
        ("TailFan",     "Pelvis",      ( 0.00, 0.54, -0.26)),
        ("LegL_Thigh",  "Pelvis",      ( 0.095, 0.38, -0.02)),
        ("LegL_Tarsus", "LegL_Thigh",  ( 0.100, 0.20, -0.07)),
        ("LegL_Foot",   "LegL_Tarsus", ( 0.100, 0.03,  0.01)),
        ("LegR_Thigh",  "Pelvis",      (-0.095, 0.38, -0.02)),
        ("LegR_Tarsus", "LegR_Thigh",  (-0.100, 0.20, -0.07)),
        ("LegR_Foot",   "LegR_Tarsus", (-0.100, 0.03,  0.01)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = BR.SkinnedBuilder(bnames, map_r4_fauna_uv)

    # Plump megapode dorsal body & graceful S-curved neck (`maleo_obsidian_plumage`)
    dors_c = BR.catmull_rom([
        [0.0, 0.50, -0.28, 0.085, 0.095],
        [0.0, 0.47, -0.08, 0.155, 0.165],
        [0.0, 0.49,  0.14, 0.165, 0.175],
        [0.0, 0.58,  0.25, 0.095, 0.105],
        [0.0, 0.70,  0.31, 0.068, 0.074],
        [0.0, 0.77,  0.36, 0.066, 0.068],
    ], 34)
    acc.add_tube(
        dors_c[:, :3], dors_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Pelvis", "Pelvis", "Chest", "Neck1", "Neck2", "Head"]),
        "maleo_obsidian_plumage", (0.06, 0.94), n_seg=22,
    )

    # Signature Maleo Warm Salmon-Rose Breast & Belly (`maleo_salmon_breast`)!
    breast_c = BR.catmull_rom([
        [0.0, 0.35, -0.14, 0.115, 0.085],
        [0.0, 0.38,  0.08, 0.148, 0.125],
        [0.0, 0.44,  0.24, 0.132, 0.115],
        [0.0, 0.53,  0.29, 0.078, 0.068],
    ], 18)
    acc.add_tube(
        breast_c[:, :3], breast_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Pelvis", "Chest", "Chest", "Neck1"]),
        "maleo_salmon_breast", (0.06, 0.94), n_seg=18,
    )

    # Prominent Helmeted Cranial Casque Knob (`y_max = 0.86 m`!) + Coral-Orange Megapode Digging Bill (`z = +0.52 m`)!
    casque_c = BR.catmull_rom([
        [0.0, 0.80, 0.28, 0.044, 0.042],
        [0.0, 0.85, 0.33, 0.048, 0.056],
        [0.0, 0.84, 0.39, 0.040, 0.046],
        [0.0, 0.79, 0.42, 0.026, 0.028],
    ], 14)
    acc.add_tube(casque_c[:, :3], casque_c[:, 3:5], "Head", "maleo_casque_and_legs", (0.02, 0.32), n_seg=12)

    beak_c = BR.catmull_rom([
        [0.0, 0.76, 0.40, 0.036, 0.038],
        [0.0, 0.75, 0.47, 0.022, 0.026],
        [0.0, 0.73, 0.53, 0.007, 0.010],
    ], 12)
    acc.add_tube(beak_c[:, :3], beak_c[:, 3:5], "Beak", "maleo_casque_and_legs", (0.36, 0.62), n_seg=10)

    # Yellow orbital skin ring + `rough = 0.04` `eye_maleo_amber` 3D glossy gaze eyes!
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        ectr = acc.add_gaze_eye(
            s, (s * 0.058, 0.775, 0.375), 0.020, "Head",
            "eye_maleo_amber", gaze_dir=(s * 0.82, 0.12, 0.56),
            eyelid_tile="maleo_casque_and_legs", eyelid_sub=(0.36, 0.60), ref_pts=head_snap,
        )
        _assert_eye_seated("throne_maleo_geothermal_bird", ectr, 0.020, head_snap)

    # Folded Layered Volcanic-Black Wings (`WingL` / `WingR`)
    for s, pre in ((1.0, "WingL"), (-1.0, "WingR")):
        wing_c = BR.catmull_rom([
            [s * 0.145, 0.52,  0.16, 0.038, 0.115],
            [s * 0.165, 0.48, -0.02, 0.042, 0.135],
            [s * 0.155, 0.44, -0.20, 0.032, 0.105],
            [s * 0.125, 0.41, -0.34, 0.016, 0.055],
        ], 16)
        acc.add_tube(
            wing_c[:, :3], wing_c[:, 3:5],
            lambda u, p=pre: BR.chain_w(u, ["Chest", f"{p}_Base", f"{p}_Tip", f"{p}_Tip"]),
            "maleo_obsidian_plumage", (0.08, 0.92), n_seg=12,
        )

    # High Cocked Broad Black Megapode Tail Fan (`TailFan`, reaching `z = -0.57 m` -> `1.10 m` total length!)
    for kf in range(5):
        ang_f = (kf - 2.0) * 0.16
        P_tf = np.zeros((9, 5, 3), dtype=np.float64)
        for ir, u_f in enumerate(np.linspace(0.0, 1.0, 9)):
            zc = -0.24 - 0.33 * u_f
            yc = 0.52 + 0.22 * u_f - 0.04 * (u_f ** 2)
            xc = math.sin(ang_f) * 0.22 * u_f
            w_feath = 0.052 * math.sin(math.pi * (0.18 + 0.72 * u_f))
            for ic, vf in enumerate(np.linspace(-1.0, 1.0, 5)):
                P_tf[ir, ic] = [xc + vf * w_feath * math.cos(ang_f), yc + abs(vf) * 0.012, zc]
        acc.add_double_sheet(P_tf, "TailFan", "maleo_obsidian_plumage", (0.08, 0.94), thick=0.010)

    # Strong Blue-Grey Geothermal Sand-Digging Megapode Legs & 4-Clawed Shovel Feet!
    for s, pre in ((1.0, "LegL"), (-1.0, "LegR")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Thigh"], jmap[f"{pre}_Tarsus"], jmap[f"{pre}_Foot"]],
            [(0.048, 0.056), (0.026, 0.028), (0.022, 0.022)],
            [f"{pre}_Thigh", f"{pre}_Tarsus", f"{pre}_Foot"], "Pelvis",
            "maleo_casque_and_legs", (0.66, 0.98), n_seg=12, sub_per_seg=6,
            foot_r=(0.042, 0.018, 0.058), n_claws=3, claw_len=0.052,
            claw_tile="ivory_tusk_claw", claw_sub=(0.10, 0.85),
        )
        # Rear hallux stabilizer claw
        acc.add_tube(
            [[s * 0.10, 0.028, -0.02], [s * 0.10, 0.010, -0.085]],
            [[0.014, 0.014], [0.004, 0.004]], f"{pre}_Foot", "ivory_tusk_claw", (0.10, 0.85), n_seg=6,
        )

    return BR.finalize_species_package(
        "throne_maleo_geothermal_bird", "throne_maleo", bones, acc, None, {}, [],
        target_L=1.10, target_H=0.86,
        clips=["idle_breathe", "strut_walk", "walk_cycle", "walk", "sand_dig", "peck_cycle"],
        flying=False, stride_mps=1.15, min_tris=3200, max_tris=14000,
    )


def build_rs_wild_coconut_crab(reg: BR.MaterialRegistry) -> Dict:
    """4. `rs_wild_coconut_crab` (`1.50 m` L, `0` Meshy spend) — Untacked Ring Isles coastal
    giant coconut land-crab from `kits/fauna/models/giant-land-crab.json`, upgraded w/ `rough = 0.04`
    3D glossy `eye_crab_ruby` eyestalk gaze eyes!"""
    S_crab = 1.150  # Exact `L = 1.50 m` coastal variant (`krator-fauna-ringsea.js` size.length = 1.50)
    pkg, ppts, eye_acc = BR.load_json_fauna_rig(
        "rs_wild_coconut_crab", "giant-land-crab.json", None, S_crab, reg, 0, map_r4_fauna_uv,
        sockets_spec=[],
        clips=["idle_breathe", "idle_graze", "walk_cycle", "walk", "attack_strike"],
        flying=False, stride_mps=0.90,
    )
    t_pts = ppts["thorax"]
    scale_ratio = S_crab / (1.1 * (3.20 / 1.90))
    for s, ax_br in ((1.0, 0.255), (-1.0, -0.275)):
        approx = (ax_br * scale_ratio, 1.78 * scale_ratio, 0.39 * scale_ratio)
        ectr = eye_acc.add_gaze_eye(
            s, approx, 0.040, "thorax",
            "eye_crab_ruby", gaze_dir=(s * 0.42, 0.32, 0.85),
            eyelid_tile="sealion_flipper_leathery", eyelid_sub=(0.10, 0.80), ref_pts=t_pts,
        )
        _assert_eye_seated("rs_wild_coconut_crab", ectr, 0.040, t_pts)
    return BR.finalize_imported_species(pkg, eye_acc, {})


def build_islander_village_taro_pig(reg: BR.MaterialRegistry) -> Dict:
    """5. `islander_village_taro_pig` (`1.40 m` L, `0` Meshy spend) — Ring Isles village tusked
    taro pig from `kits/fauna/models/pig.json`, upgraded w/ `rough = 0.04` 3D glossy `eye_pig_hazel`
    gaze eyes AND curved Pacific boar ivory tusks!"""
    S_pig = 1.40 / 1.90425  # Exact `L = 1.40 m` village tusked pig
    pkg, ppts, eye_acc = BR.load_json_fauna_rig(
        "islander_village_taro_pig", "pig.json", None, S_pig, reg, 0, map_r4_fauna_uv,
        sockets_spec=[],
        clips=["idle_breathe", "idle_graze", "walk_cycle", "walk", "peck_cycle"],
        flying=False, stride_mps=1.15,
    )
    h_pts = ppts["head"]
    # Compute true snout axis from rear-cranial vs anterior-snout centroids of `head` vertices!
    z_min, z_max = float(h_pts[:, 2].min()), float(h_pts[:, 2].max())
    rear_c = h_pts[h_pts[:, 2] < z_min + 0.35 * (z_max - z_min)].mean(axis=0)
    snout_c = h_pts[h_pts[:, 2] > z_min + 0.80 * (z_max - z_min)].mean(axis=0)
    fwd_p = BR.normalize(np.array([snout_c[0] - rear_c[0], 0.0, snout_c[2] - rear_c[2]], dtype=np.float64))
    lat_p = BR.normalize(np.array([fwd_p[2], 0.0, -fwd_p[0]], dtype=np.float64))

    # Sample the orbital band (`z` 38%..62% along head, `y` mid-upper cranium) to seat eyes flush on BOTH cheeks!
    orb_z0 = z_min + 0.38 * (z_max - z_min)
    orb_z1 = z_min + 0.62 * (z_max - z_min)
    y_min_h, y_max_h = float(h_pts[:, 1].min()), float(h_pts[:, 1].max())
    orb_band = h_pts[
        (h_pts[:, 2] >= orb_z0) & (h_pts[:, 2] <= orb_z1)
        & (h_pts[:, 1] >= y_min_h + 0.34 * (y_max_h - y_min_h))
        & (h_pts[:, 1] <= y_min_h + 0.62 * (y_max_h - y_min_h))
    ]
    orb_mid = orb_band.mean(axis=0)
    lat_proj = (orb_band - orb_mid[None, :]) @ lat_p

    for s in (-1.0, 1.0):
        side_pts = orb_band[lat_proj * s > 0.02]
        idx_ext = int(np.argmax((side_pts - orb_mid[None, :]) @ (s * lat_p)))
        approx_eye = side_pts[idx_ext] - s * 0.008 * lat_p
        gdir = BR.normalize(s * 0.74 * lat_p + 0.16 * np.array([0.0, 1.0, 0.0]) + 0.65 * fwd_p)
        ectr = eye_acc.add_gaze_eye(
            s, approx_eye, 0.024, "head",
            "eye_pig_hazel", gaze_dir=gdir,
            eyelid_tile="sealion_sleek_coat", eyelid_sub=(0.10, 0.55),
            ref_pts=h_pts, fwd_hint=fwd_p,
        )
        _assert_eye_seated("islander_village_taro_pig", ectr, 0.024, h_pts)

        # Curved Pacific Islander boar ivory tusk (`ivory_tusk_claw`, skinned to `head`!)
        tusk_base = snout_c - 0.055 * fwd_p + np.array([0.0, -0.024, 0.0]) + s * 0.044 * lat_p
        tusk_mid = tusk_base + s * 0.038 * lat_p + 0.020 * fwd_p + np.array([0.0, 0.024, 0.0])
        tusk_tip = tusk_mid + s * 0.016 * lat_p - 0.010 * fwd_p + np.array([0.0, 0.042, 0.0])
        tusk_c = BR.catmull_rom([tusk_base.tolist(), tusk_mid.tolist(), tusk_tip.tolist()], 10)
        tusk_r = [[0.012 * (1.0 - 0.75 * (i / 9.0)), 0.014 * (1.0 - 0.75 * (i / 9.0))] for i in range(10)]
        eye_acc.add_tube(tusk_c, tusk_r, "head", "ivory_tusk_claw", (0.08, 0.92), n_seg=8)

    return BR.finalize_imported_species(pkg, eye_acc, {})


# ==============================================================================
# 3. Custom Procedural & Imported Species Animation Synthesizers
# ==============================================================================

_orig_proc_clip = BR.synthesize_procedural_species_clip
_orig_imp_clip = BR.synthesize_imported_species_clip


def _r4_proc_clip(sp: Dict, clip_name: str, dur: float, n_frames: int):
    kind = sp["kind"]
    if kind not in ("ringsea_sealion", "zeijani_cave_olm", "throne_maleo"):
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
        pulse = float(BR.smoothstep(0.10, 0.36, u) * (1.0 - BR.smoothstep(0.64, 0.92, u)))
        R = {nm: np.eye(3, dtype=np.float64) for nm in bnames}
        d_pos = np.zeros(3, dtype=np.float64)

        if kind == "ringsea_sealion":
            if clip_name in ("galumph_walk", "walk_cycle", "walk"):
                # Authentic otariid beach galumphing gait: chest & fore-flippers heave body forward!
                d_pos[1] = 0.075 * abs(math.sin(a1)) - 0.025
                d_pos[2] = 0.055 * math.sin(a1)
                R["Pelvis"] = rot_x(0.12 * math.sin(a1))
                R["Chest"] = rot_x(-0.14 * math.sin(a1 - 0.6))
                R["Neck1"] = rot_x(0.10 * math.cos(a1)) @ rot_y(0.06 * math.sin(a1))
                R["Head"] = rot_x(-0.08 * math.cos(a1))
                for s, pre, ph in ((1.0, "ForeL", 0.0), (-1.0, "ForeR", math.pi)):
                    R[f"{pre}_Upper"] = rot_x(0.32 * math.sin(a1 + ph)) @ rot_z(s * 0.10 * math.cos(a1 + ph))
                    R[f"{pre}_Mid"] = rot_x(-0.18 * math.cos(a1 + ph))
                for s, pre in ((1.0, "HindL"), (-1.0, "HindR")):
                    R[f"{pre}_Upper"] = rot_x(0.20 * math.sin(a1 - 0.9))
            elif clip_name == "swim_cycle":
                # Powerful underwater pectoral-wing stroke + streamlined neck!
                d_pos[1] = 0.055 * math.sin(a1)
                R["Pelvis"] = rot_x(0.08 * math.cos(a1))
                R["Neck1"] = rot_x(0.28)
                R["Head"] = rot_x(-0.18) @ rot_y(0.08 * math.sin(a1))
                for s, pre in ((1.0, "ForeL"), (-1.0, "ForeR")):
                    R[f"{pre}_Upper"] = rot_z(s * 0.44 * math.sin(a1)) @ rot_x(0.24 * math.cos(a1))
                    R[f"{pre}_Mid"] = rot_z(s * 0.26 * math.sin(a1 - 0.6))
                for s, pre in ((1.0, "HindL"), (-1.0, "HindR")):
                    R[f"{pre}_Paddle"] = rot_y(s * 0.16 * math.sin(a1 - 0.8))
            elif clip_name == "bark_rear":
                # Bull rookery territorial sky-rear & roaring open-jaw bark!
                d_pos[1] = 0.08 * pulse
                R["Chest"] = rot_x(-0.24 * pulse)
                R["Neck1"] = rot_x(-0.28 * pulse) @ rot_y(0.14 * math.sin(a2) * pulse)
                R["Neck2"] = rot_x(-0.22 * pulse)
                R["Head"] = rot_x(-0.18 * pulse) @ rot_z(0.10 * math.sin(TAU * 3.0 * u) * pulse)
                R["Jaw"] = rot_x((0.36 + 0.16 * math.sin(TAU * 5.0 * u)) * pulse)
            else:  # idle_breathe
                d_pos[1] = 0.018 * math.sin(a1)
                R["Chest"] = rot_x(0.04 * math.sin(a1))
                R["Neck1"] = rot_y(0.16 * math.sin(a1)) @ rot_x(0.05 * math.cos(a1))
                R["Head"] = rot_y(0.12 * math.sin(a1 - 0.5)) @ rot_x(0.04 * math.sin(a2))
                R["Jaw"] = rot_x(0.05 * max(0.0, math.sin(a1)))

        elif kind == "zeijani_cave_olm":
            is_swim = clip_name == "swim_cycle"
            is_walk = clip_name in ("walk_cycle", "walk")
            if is_swim or is_walk:
                # Lateral S-wave amphibian undulation + diagonal limb stepping + gill flutter!
                amp = 0.28 if is_swim else 0.18
                d_pos[0] = 0.04 * math.sin(a1)
                R["Pelvis"] = rot_y(amp * 0.55 * math.sin(a1))
                R["Spine1"] = rot_y(-amp * 0.65 * math.sin(a1 - 0.7))
                R["Spine2"] = rot_y(amp * 0.55 * math.sin(a1 - 1.4))
                R["Head"] = rot_y(-amp * 0.45 * math.sin(a1 - 2.0))
                R["Tail1"] = rot_y(amp * 0.95 * math.sin(a1 + 0.7))
                R["Tail2"] = rot_y(amp * 1.25 * math.sin(a1 + 1.4))
                R["Tail3"] = rot_y(amp * 1.35 * math.sin(a1 + 2.1))
                for s, gnm in ((1.0, "GillL"), (-1.0, "GillR")):
                    R[gnm] = rot_y(-s * 0.16 * math.sin(a2))
                if is_walk:
                    for pre, ph in (("FrontL", 0.0), ("BackR", 0.0), ("FrontR", math.pi), ("BackL", math.pi)):
                        R[f"{pre}_Upper"] = rot_y(0.32 * math.sin(a1 + ph)) @ rot_z(0.14 * max(0.0, math.cos(a1 + ph)))
                        R[f"{pre}_Lower"] = rot_x(0.18 * math.cos(a1 + ph))
                else:
                    for pre, s_l in (("FrontL", 1.0), ("FrontR", -1.0), ("BackL", 1.0), ("BackR", -1.0)):
                        R[f"{pre}_Upper"] = rot_y(-s_l * 0.48)
            else:  # idle_breathe — rhythmic crimson external gill pulse + slow cave-scent sweep!
                R["Head"] = rot_y(0.14 * math.sin(a1)) @ rot_x(0.04 * math.cos(a1))
                R["Tail1"] = rot_y(0.10 * math.sin(a1 - 0.5))
                R["Tail2"] = rot_y(0.16 * math.sin(a1 - 1.1))
                R["Tail3"] = rot_y(0.20 * math.sin(a1 - 1.7))
                for s, gnm in ((1.0, "GillL"), (-1.0, "GillR")):
                    R[gnm] = rot_y(-s * (0.12 + 0.16 * math.sin(a2))) @ rot_z(s * 0.08 * math.cos(a2))

        elif kind == "throne_maleo":
            if clip_name in ("strut_walk", "walk_cycle", "walk"):
                # High-stepping megapode strut with avian head-bob & cocked tail fan!
                d_pos[1] = 0.035 * abs(math.cos(a1))
                R["Pelvis"] = rot_x(0.06 * math.sin(a2)) @ rot_z(0.05 * math.sin(a1))
                R["Neck1"] = rot_x(0.16 * math.sin(a2))
                R["Head"] = rot_x(-0.16 * math.sin(a2))
                R["TailFan"] = rot_x(0.10 * math.cos(a2))
                for pre, ph in (("LegL", 0.0), ("LegR", math.pi)):
                    sw = math.sin(a1 + ph)
                    lf = max(0.0, math.cos(a1 + ph))
                    R[f"{pre}_Thigh"] = rot_x(-0.42 * sw - 0.18 * lf)
                    R[f"{pre}_Tarsus"] = rot_x(0.52 * lf + 0.16 * max(0.0, sw))
                    R[f"{pre}_Foot"] = rot_x(-0.28 * lf)
            elif clip_name == "sand_dig":
                # Signature Maleo geothermal volcanic-sand nest excavation (rapid alternating backward leg kicks)!
                d_pos[1] = -0.05 * pulse
                R["Pelvis"] = rot_x(0.28 * pulse)
                R["Neck1"] = rot_x(0.22 * pulse)
                R["Head"] = rot_x(-0.26 * pulse) @ rot_y(0.12 * math.sin(a2))
                R["TailFan"] = rot_x(-0.20 * pulse)
                for pre, ph in (("LegL", 0.0), ("LegR", math.pi)):
                    kick = math.sin(TAU * 3.0 * u + ph) * pulse
                    R[f"{pre}_Thigh"] = rot_x(0.55 * kick)
                    R[f"{pre}_Tarsus"] = rot_x(0.45 * max(0.0, kick))
                    R[f"{pre}_Foot"] = rot_x(0.35 * kick)
            elif clip_name == "peck_cycle":
                # Geothermal sand temperature probe & seed/insect peck!
                dip = max(0.0, math.sin(a2))
                R["Pelvis"] = rot_x(0.24 * dip)
                R["Neck1"] = rot_x(0.42 * dip)
                R["Neck2"] = rot_x(0.32 * dip)
                R["Head"] = rot_x(0.18 * dip)
                R["Beak"] = rot_x(0.14 * dip)
            else:  # idle_breathe
                R["Chest"] = rot_x(0.03 * math.sin(a1))
                R["Neck1"] = rot_x(0.05 * math.cos(a1))
                R["Head"] = rot_y(0.24 * math.sin(a1)) @ rot_z(0.06 * math.sin(a2))
                R["TailFan"] = rot_x(0.06 * math.sin(a1))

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


def _r4_imp_clip(sp: Dict, clip_name: str, dur: float, n_frames: int, is_loop: bool):
    """Maps `idle_breathe` -> `perch`, `walk_cycle` -> `walk`, and `peck_cycle` -> `graze`
    cleanly on `rs_wild_coconut_crab` and `islander_village_taro_pig`."""
    anims = sp["imported_anims"]["anims"]
    mapped = clip_name
    if clip_name == "idle_breathe":
        mapped = "idle_perch"
    elif clip_name == "walk_cycle":
        mapped = "walk"
    elif clip_name == "peck_cycle":
        if "graze" in anims:
            # Temporarily route `idle_graze` to `graze` if present in `M.anims` (`pig.json` has `graze`!)
            orig_perch = anims.get("perch")
            anims["perch"] = anims["graze"]
            try:
                return _orig_imp_clip(sp, "idle_graze", dur, n_frames, True)
            finally:
                if orig_perch is not None:
                    anims["perch"] = orig_perch
        mapped = "idle_graze"
    return _orig_imp_clip(sp, mapped, dur, n_frames, is_loop)


BR.synthesize_procedural_species_clip = _r4_proc_clip
BR.synthesize_imported_species_clip = _r4_imp_clip


def _r4_clip_specs() -> Dict[str, Tuple[float, int, bool]]:
    specs = dict(BR.CLIP_SPECS) if hasattr(BR, "CLIP_SPECS") else {}
    specs.update({
        "idle_breathe":  (3.00, 31, True),
        "idle_graze":    (3.20, 33, True),
        "walk":          (1.40, 29, True),
        "walk_cycle":    (1.40, 29, True),
        "galumph_walk":  (1.50, 31, True),
        "strut_walk":    (1.20, 25, True),
        "swim_cycle":    (1.50, 31, True),
        "peck_cycle":    (2.40, 29, True),
        "sand_dig":      (2.20, 31, True),
        "bark_rear":     (2.40, 29, False),
        "attack_strike": (1.35, 25, False),
    })
    return specs


def main() -> None:
    print("\n=== Building 5 Rigged Species (`zeijani_throne_ringsea_fauna_rigged.glb`, `0` Meshy Spend) ===")
    reg = BR.MaterialRegistry()
    alb_j, nrm_j, orm_j, emi_j = build_r4_fauna_atlas()
    i_a = reg.add_image("ztr_fauna_alb", alb_j, "image/jpeg")
    i_n = reg.add_image("ztr_fauna_nrm", nrm_j, "image/jpeg")
    i_o = reg.add_image("ztr_fauna_orm", orm_j, "image/jpeg")
    i_e = reg.add_image("ztr_fauna_emi", emi_j, "image/jpeg")
    atlas_m = reg.add_pbr_material(
        "Mat_ZeijaniThroneRingsea_Fauna", i_a, i_n, i_o,
        metallic_factor=1.0, roughness_factor=1.0, double_sided=True,
    )
    assert atlas_m == 0
    reg.materials[atlas_m]["emissiveTexture"] = {"index": i_e}
    reg.materials[atlas_m]["emissiveFactor"] = [1.0, 1.0, 1.0]

    species = [
        build_rs_giant_sea_lion(),
        build_zeijani_cave_olm_salamander(),
        build_throne_maleo_geothermal_bird(),
        build_rs_wild_coconut_crab(reg),
        build_islander_village_taro_pig(reg),
    ]

    OUT_FAUNA_GLB.parent.mkdir(parents=True, exist_ok=True)
    mb_sz = BR.export_rigged_pack_glb(
        OUT_FAUNA_GLB,
        "ZeijaniThroneRingseaFaunaRigged",
        "godot/tools/build_zeijani_throne_ringsea_fauna.py",
        species,
        reg,
        _r4_clip_specs(),
    )
    assert_glb_100pct_pbr(OUT_FAUNA_GLB)

    for sp in species:
        all_p = np.vstack([pt[1][0] for pt in sp["primitives"]])
        dims = all_p.max(axis=0) - all_p.min(axis=0)
        tacks = list(sp.get("tack_slots", {}).keys())
        print(
            f"  [FAUNA] {sp['name']:<30} | {sp['total_tris']:6d} tris | "
            f"W={dims[0]:4.2f}m H={dims[1]:4.2f}m L={dims[2]:4.2f}m | tack={tacks} | clips={sp['clips']}"
        )
    print(f"[OK] Exported {OUT_FAUNA_GLB} ({mb_sz:.2f} MiB)")


if __name__ == "__main__":
    main()
