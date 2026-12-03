#!/usr/bin/env python3
"""
godot/tools/build_andaru_dzagh_kulanewa_fauna_cargo.py
Deterministic 100%-PBR Procedural & Imported Builder for Subagent B4:
  1. Rigged Fauna (`godot/data/vehicles/andaru_dzagh_kulanewa_fauna_rigged.glb`):
     - `ash_runner` (2.10 m 6-legged hexapod theropod matching `kits/fauna/krator-fauna-ash.js`,
       ochre/rust dorsal stripes, skull spine crest, hexapod `walk_cycle`/`walk`/`idle_breathe`/`idle_graze`/`graze`)
     - `ash_staghorn_beetle_mount` (from `kits/fauna/models/staghorn-beetle.json` + `Slot_Tack_AshNomad`
       black/red/yellow Nazca-Dunmer chitin war-saddle & Gas-Giant triskele banners + `Socket_Rider`)
     - `ash_draught_millipede_herd` (from `kits/fauna/models/draught-millipede.json` + `Slot_Tack_AshNomad`
       chitin harness, pannier chests & triskele banner + `Socket_Rider` + `HitchSocket`)
     - `dv_chivalric_destrier` (Dzagh-Vardzi mountain war-steed + `Slot_Tack_DzaghVardzi` crimson/apricot
       ablaq, bronze-scale & emerald-nephrite caparison + `Socket_Rider` + `HitchSocket`)
     - `dv_crookwash_tur` (spiral-horned Caucasus crag-goat/ibex)
     * CRITICAL EYE LAW: Every vertebrate & arthropod above carries proud, outward-projected 3D glossy
       gaze eye spheres (`rough = 0.04`, cornea + iris + pupil / compound eye domes) clearly visible
       from side & 3/4 camera angles!

  2. Kulanewa Watercraft (`godot/data/vehicles/kulanewa_watercraft.glb`):
     - `kl_karum_river_cog` (*Suurgild* amber-and-oak clinker river cog)
     - `kl_suudme_treaty_barge` (*Tooka-Hoov* `paktong` five-headed *Uktena*-prowed glazed pavilion barge)

  3. 6 Trade Cargo `.glb`s (`godot/data/props/trade/*.glb`) + 12 Cultural Packaging Nodes appended to
     `godot/data/props/trade/cultural_packaging_kit.glb` (`ashnomad`, `andaru`, `dzagh_vardzi`, `kulanewa`):
     - `chitin_scute_bale.glb`
     - `grub_wine_carboy_crate.glb`
     - `mepe_qvevri_wax_amphora.glb`
     - `nephrite_weregild_crate.glb`
     - `valgevask_bell_ingot_chest.glb`
     - `ampala_tablet_coffer.glb`

  4. 9 PBR Trailside Setpieces (`godot/data/props/andaru_dzagh_kulanewa_trailside_kit.glb`):
     - `AshNomad_NazcaBeetleWayCairn`, `AshNomad_ChitinAshScreenCamp`, `Andaru_GasGiantFumeShrine`,
       `Dzagh_SkyBridgeDuelStela`, `Dzagh_AblaqNephriteCrossSpring`, `Dzagh_KoshkiRopewayPost`,
       `Kulanewa_KarumAmpalaBoundaryStone`, `Kulanewa_IkkiUncrownedBellPost`, `Kulanewa_SuudmeGlazedTidePylon`
"""

from __future__ import annotations

import math
import os
import sys
from pathlib import Path
from typing import Any, Dict, List, Tuple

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
import build_modular_trade_cargo_props as TC
from build_andaru_dzagh_kulanewa_stations import build_station_materials

OUT_FAUNA_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "andaru_dzagh_kulanewa_fauna_rigged.glb"
OUT_BOATS_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "kulanewa_watercraft.glb"
OUT_TRADE_DIR = REPO_ROOT / "godot" / "data" / "props" / "trade"
OUT_TRAILSIDE_GLB = REPO_ROOT / "godot" / "data" / "props" / "andaru_dzagh_kulanewa_trailside_kit.glb"


# ==============================================================================
# PART 1: RIGGED FAUNA (`andaru_dzagh_kulanewa_fauna_rigged.glb`)
# ==============================================================================

ADK_FAUNA_TILES: Dict[str, Tuple[float, float, float, float]] = {
    "eye_predator_amber":  (0.00, 0.00, 0.25, 0.25),
    "eye_herbivore_hazel": (0.25, 0.00, 0.50, 0.25),
    "eye_arthropod_ruby":  (0.50, 0.00, 0.75, 0.25),
    "eye_caprid_gold":     (0.75, 0.00, 1.00, 0.25),
    "ash_runner_hide":     (0.00, 0.25, 0.25, 0.50),
    "ash_bone_spine":      (0.25, 0.25, 0.50, 0.50),
    "staghorn_crab":       (0.50, 0.25, 0.75, 0.50),
    "millipede_rings":     (0.75, 0.25, 1.00, 0.50),
    "tack_ashnomad":       (0.00, 0.50, 0.25, 0.75),
    "destrier_coat":       (0.25, 0.50, 0.50, 0.75),
    "tack_dzagh_ablaq":    (0.50, 0.50, 0.75, 0.75),
    "tur_coat_horn":       (0.75, 0.50, 1.00, 0.75),
    "walnut_ash_wood":     (0.00, 0.75, 0.25, 1.00),
    "bronze_scale_hdw":    (0.25, 0.75, 0.50, 1.00),
}
map_adk_uv = BR.make_uv_mapper(ADK_FAUNA_TILES, pad=0.008)


def _paint_horiz_caprid_eye(tw: int, th: int) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Glossy (`rough = 0.04`) golden-amber Caucasus tur/goat eye with horizontal rectangular pupil & corneal catchlight!"""
    alb, hgt, rgh = BR._paint_vivid_eye_tile(tw, th, (0.94, 0.70, 0.18), (0.64, 0.36, 0.08), (0.94, 0.90, 0.82), "round")
    im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
    dr = ImageDraw.Draw(im)
    cx, cy = tw // 2, th // 2
    # Horizontal rectangular caprid pupil + specular glint
    dr.rounded_rectangle([cx - int(tw * 0.20), cy - int(th * 0.065), cx + int(tw * 0.20), cy + int(th * 0.065)],
                         radius=6, fill=(14, 10, 10))
    dr.ellipse([cx - int(tw * 0.10), cy - int(th * 0.14), cx - int(tw * 0.02), cy - int(th * 0.06)], fill=(252, 250, 244))
    rgh[:] = 0.04  # Strictly 0.04 wet corneal gloss!
    return np.asarray(im, dtype=np.float64) / 255.0, hgt, rgh


def build_adk_fauna_atlas() -> Tuple[bytes, bytes, bytes]:
    S = 1024
    tw = th = 256
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.68, dtype=np.float64)
    metal = np.zeros((S, S), dtype=np.float64)
    ao = np.ones((S, S), dtype=np.float64)

    yy = np.broadcast_to(np.linspace(0.0, 1.0, th)[:, None], (th, tw))
    xx = np.broadcast_to(np.linspace(0.0, 1.0, tw)[None, :], (th, tw))
    f_fur = BR._fbm(th, tw, [(18, 54, 0.55), (42, 108, 0.45)], 9101)
    f_gen = BR._fbm(th, tw, [(16, 16, 0.55), (38, 38, 0.45)], 9102)
    # Fine pebble-scale & fine hair micro-relief (never coarse 24-wave corduroy!)
    pebbles = 0.5 + 0.5 * np.cos(xx * TAU * 58.0 + 2.4 * f_gen) * np.cos(yy * TAU * 58.0 - 2.4 * f_fur)
    fine_hair = 0.5 + 0.5 * np.sin(xx * TAU * 76.0 + 3.2 * f_fur)

    def put(col: int, row: int, alb, hgt, rgh, met=None):
        y0, x0 = row * th, col * tw
        albedo[y0:y0 + th, x0:x0 + tw] = np.clip(alb, 0.01, 0.99)
        height[y0:y0 + th, x0:x0 + tw] = hgt
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh, 0.04, 0.99)
        if met is not None:
            metal[y0:y0 + th, x0:x0 + tw] = np.clip(met, 0.0, 1.0)

    # Row 0: Four proud 3D glossy (`rough = 0.04`) gaze eye tiles!
    for col_i, args in enumerate([
        ((0.98, 0.72, 0.14), (0.82, 0.34, 0.05), (0.94, 0.90, 0.80), "slit"),
        ((0.40, 0.21, 0.09), (0.16, 0.08, 0.03), (0.26, 0.17, 0.12), "round"),
        ((0.88, 0.20, 0.10), (0.28, 0.04, 0.06), (0.16, 0.06, 0.05), "arthropod"),
    ]):
        ea, eh, _ = BR._paint_vivid_eye_tile(tw, th, *args)
        put(col_i, 0, ea, eh, np.full((th, tw), 0.04))
    ca, ch, cr = _paint_horiz_caprid_eye(tw, th)
    put(3, 0, ca, ch, cr)

    # (0,1) ash_runner_hide: Scaled grey-brown theropod hide w/ transverse ochre-rust saddle bands along `yy` + pale belly
    lib_rep = BR._load_lib_rgb("leather.reptile", tw, th)
    # In `add_tube`, `u` (`xx`) wraps circumference (`0.5` ~ top/side, `0/1` ~ bottom) and `v` (`yy`) runs tail -> snout!
    dorsal_mask = np.clip(1.0 - np.abs(xx - 0.5) * 2.4, 0.0, 1.0)
    belly_mask = np.clip((np.abs(xx - 0.5) - 0.32) * 4.5, 0.0, 1.0)
    trans_bands = BR.smoothstep(0.22, 0.52, np.sin(yy * TAU * 8.5 + 1.3 * f_gen)) * dorsal_mask
    ash_base = np.array([0.42, 0.38, 0.32])[None, None, :] * (0.86 + 0.22 * pebbles[:, :, None])
    if lib_rep is not None:
        ash_base = 0.65 * ash_base + 0.35 * lib_rep
    ochre_st = np.array([0.70, 0.44, 0.17])[None, None, :] * (0.88 + 0.20 * pebbles[:, :, None])
    ash_bel = np.array([0.72, 0.66, 0.56])[None, None, :] * (0.90 + 0.14 * pebbles[:, :, None])
    ash_mix = ash_base * (1.0 - 0.80 * trans_bands[:, :, None]) + ochre_st * (0.80 * trans_bands[:, :, None])
    ash_fin = ash_mix * (1.0 - 0.78 * belly_mask[:, :, None]) + ash_bel * (0.78 * belly_mask[:, :, None])
    put(0, 1, ash_fin, 0.18 * pebbles + 0.08 * f_gen, 0.58)

    # (1,1) ash_bone_spine: Pale skull spine/tooth ivory (0..0.60) + dark claw keratin (0.60..1.0)
    w_clw = BR.smoothstep(0.58, 0.64, yy)
    bn_c = np.array([0.88, 0.83, 0.72])[None, None, :] * (0.90 + 0.14 * f_gen[:, :, None])
    cl_c = np.array([0.20, 0.17, 0.14])[None, None, :] * (0.88 + 0.18 * f_gen[:, :, None])
    put(1, 1, bn_c * (1.0 - w_clw)[:, :, None] + cl_c * w_clw[:, :, None], 0.16 * f_gen, 0.38)

    # (2,1) staghorn_crab & (3,1) millipede_rings (eyelid & harness chitin matches)
    lib_bt = BR._load_lib_rgb("chitin.shroudant.bronze", tw, th)
    bt_c = np.array([0.24, 0.19, 0.14])[None, None, :] * (0.85 + 0.25 * f_gen[:, :, None])
    if lib_bt is not None:
        bt_c = 0.55 * bt_c + 0.45 * lib_bt
    put(2, 1, bt_c, 0.28 * f_gen, 0.28)

    lib_ml = BR._load_lib_rgb("chitin.millipede", tw, th)
    ml_c = np.array([0.30, 0.20, 0.14])[None, None, :] * (0.85 + 0.25 * f_gen[:, :, None])
    if lib_ml is not None:
        ml_c = 0.55 * ml_c + 0.45 * lib_ml
    put(3, 1, ml_c, 0.30 * f_gen, 0.30)

    # (0,2) tack_ashnomad: Black/red/yellow Nazca-Dunmer step-fret chitin saddle (0..0.52) + Gas-Giant triskele banner (0.52..1.0)
    im_an = Image.new("RGB", (tw, th), (34, 30, 27))
    dan = ImageDraw.Draw(im_an)
    dan.rectangle([8, 8, tw - 8, 124], outline=(232, 184, 48), width=8)
    for i in range(6):
        x0 = 16 + i * 38
        dan.line([(x0, 112), (x0, 86), (x0 + 24, 86), (x0 + 24, 102)], fill=(196, 48, 30), width=5)
    dan.rectangle([6, 134, tw - 6, th - 6], fill=(32, 28, 25), outline=(196, 48, 30), width=8)
    cx_t, cy_t = tw * 0.5, 195.0
    for k in range(3):
        a0 = k * TAU / 3.0 - math.pi * 0.5
        pts = [(cx_t + math.cos(a0 + (s / 18.0) * 2.4) * (4.0 + 42.0 * (s / 18.0)),
                cy_t + math.sin(a0 + (s / 18.0) * 2.4) * (4.0 + 42.0 * (s / 18.0))) for s in range(19)]
        dan.line(pts, fill=(236, 188, 52) if k < 2 else (208, 54, 34), width=6)
    an_arr = (np.asarray(im_an, dtype=np.float64) / 255.0) * (0.88 + 0.18 * f_gen[:, :, None])
    put(0, 2, an_arr, 0.26 * f_gen, 0.36)

    # (1,2) destrier_coat: Smooth bay-brown equine eyelid/leather match (0..0.66) + dark mane (0.66..1.0)
    w_mn = BR.smoothstep(0.64, 0.70, yy)
    dap = BR.smoothstep(0.42, 0.68, f_gen)
    ds_coat = (
        np.array([0.36, 0.24, 0.16])[None, None, :] * (1.0 - 0.32 * dap[:, :, None])
        + np.array([0.24, 0.16, 0.12])[None, None, :] * (0.32 * dap[:, :, None])
    ) * (0.92 + 0.14 * fine_hair[:, :, None])
    ds_mane = np.array([0.13, 0.11, 0.10])[None, None, :] * (0.90 + 0.16 * fine_hair[:, :, None])
    put(1, 2, ds_coat * (1.0 - w_mn)[:, :, None] + ds_mane * w_mn[:, :, None], 0.14 * fine_hair, 0.62)

    # (2,2) tack_dzagh_ablaq: Crimson/apricot ablaq quilted caparison + emerald-nephrite Bolnisi cross (0 white quartz!)
    im_dv = Image.new("RGB", (tw, th), (156, 38, 40))
    ddv = ImageDraw.Draw(im_dv)
    for row_b in range(0, 128, 32):
        if (row_b // 32) % 2 == 1:
            ddv.rectangle([0, row_b, tw, row_b + 30], fill=(216, 130, 90))
    ddv.rectangle([8, 8, tw - 8, 122], outline=(218, 168, 56), width=7)
    ddv.rectangle([8, 134, tw - 8, th - 8], fill=(148, 34, 36), outline=(218, 168, 56), width=8)
    ddv.ellipse([cx_t - 48, 194 - 48, cx_t + 48, 194 + 48], fill=(30, 108, 76), outline=(218, 168, 56), width=6)
    ddv.rectangle([cx_t - 10, 194 - 38, cx_t + 10, 194 + 38], fill=(110, 198, 154))
    ddv.rectangle([cx_t - 38, 194 - 10, cx_t + 38, 194 + 10], fill=(110, 198, 154))
    dv_arr = (np.asarray(im_dv, dtype=np.float64) / 255.0) * (0.90 + 0.16 * f_gen[:, :, None])
    put(2, 2, dv_arr, 0.24 * f_gen, 0.48)

    # (3,2) tur_coat_horn: Fine caprid eyelid/pelt (0..0.55) + heavily ridged Caucasus tur spiral horn keratin (0.55..1.0)
    w_hrn = BR.smoothstep(0.53, 0.59, yy)
    tur_p = np.array([0.46, 0.36, 0.27])[None, None, :] * (0.90 + 0.16 * fine_hair[:, :, None])
    ann = 0.5 + 0.5 * np.sin(yy * TAU * 34.0)
    tur_h = np.array([0.26, 0.22, 0.18])[None, None, :] * (0.76 + 0.34 * ann[:, :, None])
    put(3, 2, tur_p * (1.0 - w_hrn)[:, :, None] + tur_h * w_hrn[:, :, None],
        0.14 * fine_hair * (1.0 - w_hrn) + 0.72 * ann * w_hrn, 0.72 * (1.0 - w_hrn) + 0.40 * w_hrn)

    # (0,3) walnut_ash_wood & (1,3) bronze_scale_hdw
    wd_c = np.array([0.40, 0.26, 0.17])[None, None, :] * (0.88 + 0.18 * fine_hair[:, :, None])
    put(0, 3, wd_c, 0.20 * fine_hair, 0.52)

    sc_pat = np.maximum(0.0, np.cos(xx * TAU * 18.0) * np.cos(yy * TAU * 18.0))
    bz_c = np.array([0.74, 0.55, 0.26])[None, None, :] * (0.82 + 0.28 * sc_pat[:, :, None])
    put(1, 3, bz_c, 0.52 * sc_pat, 0.28, met=0.86)

    nrm_rgb, orm_rgb = BR._height_to_normal_and_orm(height, rough, metal, ao=ao, strength=2.0)
    return BR._encode_jpg(albedo, 92), BR._encode_jpg(nrm_rgb, 91), BR._encode_jpg(orm_rgb, 91)


def build_ash_runner() -> Dict:
    """1. `ash_runner` — 2.10 m 6-legged hexapod theropod matching `kits/fauna/krator-fauna-ash.js`."""
    bones = [
        ("Pelvis",       None,          ( 0.00, 0.66, -0.30)),
        ("Spine",        "Pelvis",      ( 0.00, 0.64,  0.04)),
        ("Chest",        "Spine",       ( 0.00, 0.61,  0.34)),
        ("Neck1",        "Chest",       ( 0.00, 0.72,  0.54)),
        ("Head",         "Neck1",       ( 0.00, 0.82,  0.70)),
        ("Jaw",          "Head",        ( 0.00, 0.74,  0.76)),
        ("Tail1",        "Pelvis",      ( 0.00, 0.68, -0.62)),
        ("Tail2",        "Tail1",       ( 0.00, 0.70, -0.98)),
        # Front & middle pairs: bent elbow outward/back, smaller theropod fore-limbs (`krator-fauna-ash.js` L96-100)
        ("FrontL_Upper", "Chest",       ( 0.14, 0.54,  0.34)),
        ("FrontL_Lower", "FrontL_Upper",( 0.23, 0.30,  0.26)),
        ("FrontL_Foot",  "FrontL_Lower",( 0.19, 0.04,  0.40)),
        ("FrontR_Upper", "Chest",       (-0.14, 0.54,  0.34)),
        ("FrontR_Lower", "FrontR_Upper",(-0.23, 0.30,  0.26)),
        ("FrontR_Foot",  "FrontR_Lower",(-0.19, 0.04,  0.40)),
        ("MidL_Upper",   "Spine",       ( 0.16, 0.56,  0.04)),
        ("MidL_Lower",   "MidL_Upper",  ( 0.25, 0.31, -0.06)),
        ("MidL_Foot",    "MidL_Lower",  ( 0.21, 0.04,  0.08)),
        ("MidR_Upper",   "Spine",       (-0.16, 0.56,  0.04)),
        ("MidR_Lower",   "MidR_Upper",  (-0.25, 0.31, -0.06)),
        ("MidR_Foot",    "MidR_Lower",  (-0.21, 0.04,  0.08)),
        # Hind pair: strong bird-like digitigrade theropod leg (forward knee, backward hock, upright metatarsus!)
        ("BackL_Upper",  "Pelvis",      ( 0.16, 0.64, -0.30)),
        ("BackL_Lower",  "BackL_Upper", ( 0.20, 0.44, -0.14)),
        ("BackL_Hock",   "BackL_Lower", ( 0.19, 0.24, -0.38)),
        ("BackL_Foot",   "BackL_Hock",  ( 0.19, 0.04, -0.26)),
        ("BackR_Upper",  "Pelvis",      (-0.16, 0.64, -0.30)),
        ("BackR_Lower",  "BackR_Upper", (-0.20, 0.44, -0.14)),
        ("BackR_Hock",   "BackR_Lower", (-0.19, 0.24, -0.38)),
        ("BackR_Foot",   "BackR_Hock",  (-0.19, 0.04, -0.26)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = BR.SkinnedBuilder(bnames, map_adk_uv)

    # Level muscular body, deep haunches, S-curved theropod neck & long stiff horizontal counter-tail (`krator-fauna-ash.js` L62-74)
    body_c = BR.catmull_rom([
        [0.0, 0.72, -1.32, 0.014, 0.016],
        [0.0, 0.70, -0.96, 0.068, 0.078],
        [0.0, 0.68, -0.58, 0.135, 0.155],
        [0.0, 0.66, -0.26, 0.205, 0.225],
        [0.0, 0.63,  0.06, 0.195, 0.215],
        [0.0, 0.60,  0.34, 0.165, 0.185],
        [0.0, 0.71,  0.54, 0.112, 0.128],
        [0.0, 0.83,  0.69, 0.115, 0.132],
        [0.0, 0.82,  0.86, 0.092, 0.098],
        [0.0, 0.78,  1.02, 0.052, 0.056],
    ], 56)
    acc.add_tube(body_c[:, :3], body_c[:, 3:5],
                 lambda s: BR.chain_w(s, ["Tail2", "Tail1", "Pelvis", "Pelvis", "Spine", "Chest", "Neck1", "Head", "Head", "Head"]),
                 "ash_runner_hide", (0.02, 0.98), n_seg=28)
    # Sculpted articulated lower jaw + toothy theropod grin (`krator-fauna-ash.js` L74-82)
    jaw_c = BR.catmull_rom([
        [0.0, 0.74, 0.68, 0.082, 0.044],
        [0.0, 0.72, 0.84, 0.066, 0.036],
        [0.0, 0.73, 0.99, 0.038, 0.024],
    ], 14)
    acc.add_tube(jaw_c[:, :3], jaw_c[:, 3:5], "Jaw", "ash_runner_hide", (0.04, 0.96), n_seg=14)
    for s in (-1.0, 1.0):
        for k in range(6):
            u = k / 5.0
            tz = 0.74 + 0.23 * u
            tx = s * (0.068 - 0.030 * u)
            acc.add_tube([[tx, 0.765, tz], [tx, 0.736, tz + 0.004]], [[0.008, 0.008], [0.0015, 0.0015]],
                         "Head", "ash_bone_spine", (0.04, 0.52), n_seg=5)
            acc.add_tube([[tx * 0.90, 0.732, tz], [tx * 0.90, 0.756, tz + 0.003]], [[0.007, 0.007], [0.0015, 0.0015]],
                         "Jaw", "ash_bone_spine", (0.04, 0.52), n_seg=5)

    # Low ochre skull crest ridge + 5 swept spines (`krator-fauna-ash.js` L84-86)
    acc.add_ellipsoid((0.0, 0.92, 0.76), (0.024, 0.042, 0.125), "Head", "ash_runner_hide", (0.10, 0.40), n_lat=8, n_lon=12)
    for k in range(5):
        sp_z = 0.84 - k * 0.062
        sp_y = 0.93 - k * 0.028
        sp_len = 0.09 + 0.05 * math.sin(math.pi * (k + 0.5) / 5.0)
        sp_bn = "Head" if k < 3 else "Neck1"
        acc.add_tube([[0.0, sp_y, sp_z], [0.0, sp_y + sp_len * 0.65, sp_z - sp_len * 0.75]],
                     [[0.018, 0.022], [0.003, 0.003]], sp_bn, "ash_bone_spine", (0.04, 0.52), n_seg=7)

    # Proud 3D glossy (`rough = 0.04`) slit predator amber gaze eyes!
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        acc.add_gaze_eye(
            s, (s * 0.092, 0.85, 0.80), 0.036, "Head",
            "eye_predator_amber", gaze_dir=(s * 0.86, 0.14, 0.48),
            eyelid_tile="ash_runner_hide", eyelid_sub=(0.06, 0.48), ref_pts=head_snap,
        )

    # Bent fore & middle hexapod limbs (4-clawed) + powerful 4-segment bird-like digitigrade hind legs (3 toes + dewclaw)
    for pre, top_b in (("FrontL", "Chest"), ("FrontR", "Chest"), ("MidL", "Spine"), ("MidR", "Spine")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.068, 0.078), (0.046, 0.050), (0.032, 0.034)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], top_b,
            "ash_runner_hide", (0.08, 0.88), n_seg=14, sub_per_seg=6,
            foot_r=(0.042, 0.030, 0.058), n_claws=4, claw_len=0.038,
            claw_tile="ash_bone_spine", claw_sub=(0.64, 0.96),
        )
    for pre in ("BackL", "BackR"):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Hock"], jmap[f"{pre}_Foot"]],
            [(0.115, 0.138), (0.072, 0.082), (0.044, 0.048), (0.036, 0.038)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Hock", f"{pre}_Foot"], "Pelvis",
            "ash_runner_hide", (0.06, 0.92), n_seg=16, sub_per_seg=6,
            foot_r=(0.054, 0.034, 0.082), n_claws=3, claw_len=0.052,
            claw_tile="ash_bone_spine", claw_sub=(0.64, 0.96),
        )

    return BR.finalize_species_package(
        "ash_runner", "hexapod_runner", bones, acc, None, {}, [],
        target_L=2.15, target_H=1.02,
        clips=["walk_cycle", "walk", "idle_breathe", "idle_graze", "graze"],
        flying=False, stride_mps=1.70, min_tris=4500, max_tris=15000,
    )


def _add_ashnomad_war_tack(tb: BR.SkinnedBuilder, seat_pos: Tuple[float, float, float],
                           rx: float, ry: float, slen: float, bone_nm: str, banner_h: float = 1.05) -> None:
    """Black/red/yellow Nazca-Dunmer chitin war-saddle + twin Gas-Giant triskele banners!"""
    BR.add_saddle_frame_and_pads(
        tb, seat_pos, rx, ry, slen, bone_nm,
        cloth_tile="tack_ashnomad", cloth_sub=(0.02, 0.48),
        wood_tile="walnut_ash_wood", wood_sub=(0.04, 0.96),
        trim_tile="ash_bone_spine", trim_sub=(0.04, 0.52),
    )
    sx, sy, sz = seat_pos
    for s in (-1.0, 1.0):
        px, pz = sx + s * (rx * 0.62), sz - slen * 0.42
        tb.add_tube([[px, sy, pz], [px, sy + banner_h, pz - 0.08]], [[0.022, 0.022], [0.014, 0.014]],
                    bone_nm, "walnut_ash_wood", (0.04, 0.96), n_seg=7)
        # Gas-Giant 3-spiral triskele banner flag!
        tb.add_box((px, sy + banner_h * 0.72, pz - 0.24), (0.012, 0.22, 0.18),
                   bone_nm, "tack_ashnomad", (0.54, 0.98))


def build_ash_staghorn_beetle_mount(reg: BR.MaterialRegistry) -> Dict:
    """2. `ash_staghorn_beetle_mount` <- `kits/fauna/models/staghorn-beetle.json` + proud 3D glossy eyes + `Slot_Tack_AshNomad`."""
    S = 2.0855 * (3.75 / 4.543)
    pkg, ppts, eye_acc = BR.load_json_fauna_rig(
        "ash_staghorn_beetle_mount", "staghorn-beetle.json", None, S, reg, 0, map_adk_uv,
        sockets_spec=[("Socket_Rider", "thorax", (0.01, 1.28, -0.36))],
        clips=BR.GROUND_CLIPS, flying=False, stride_mps=1.55,
        bake_perch_bind=True,
    )
    h_pts = ppts["head"]
    for s, ax in ((1.0, 0.37), (-1.0, -0.35)):
        eye_acc.add_gaze_eye(
            s, (ax, 0.86, 0.45), 0.074, "head",
            "eye_arthropod_ruby", gaze_dir=(s * 0.86, 0.24, 0.45),
            eyelid_tile="staghorn_crab", eyelid_sub=(0.04, 0.94), ref_pts=h_pts,
        )
    bnames = [b["name"] for b in pkg["bones"]]
    t_an = BR.SkinnedBuilder(bnames, map_adk_uv)
    _add_ashnomad_war_tack(t_an, (0.01, 1.23, -0.36), 0.50, 0.36, 0.66, "thorax", banner_h=1.08)
    return BR.finalize_imported_species(pkg, eye_acc, {"Slot_Tack_AshNomad": t_an})


def build_ash_draught_millipede_herd(reg: BR.MaterialRegistry) -> Dict:
    """3. `ash_draught_millipede_herd` <- `kits/fauna/models/draught-millipede.json` + proud 3D glossy eyes + `Slot_Tack_AshNomad`."""
    S = 3.84 * (7.30 / 7.266)
    pkg, ppts, eye_acc = BR.load_json_fauna_rig(
        "ash_draught_millipede_herd", "draught-millipede.json", None, S, reg, 0, map_adk_uv,
        sockets_spec=[
            ("Socket_Rider", "seg3",  (0.00, 0.94,  1.28)),
            ("HitchSocket",  "seg16", (0.00, 0.54, -3.60)),
        ],
        clips=BR.GROUND_CLIPS, flying=False, stride_mps=1.15,
    )
    h_pts = ppts["head"]
    for s in (-1.0, 1.0):
        eye_acc.add_gaze_eye(
            s, (s * 0.32, 0.62, 2.98), 0.076, "head",
            "eye_arthropod_ruby", gaze_dir=(s * 0.82, 0.28, 0.50),
            eyelid_tile="millipede_rings", eyelid_sub=(0.04, 0.94), ref_pts=h_pts,
        )
    bnames = [b["name"] for b in pkg["bones"]]
    t_an = BR.SkinnedBuilder(bnames, map_adk_uv)
    _add_ashnomad_war_tack(t_an, (0.0, 0.90, 1.28), 0.66, 0.32, 0.56, "seg3", banner_h=0.98)
    for seg_nm, pz in (("seg5", 0.58), ("seg7", 0.00), ("seg9", -0.69), ("seg11", -1.35)):
        for s in (-1.0, 1.0):
            t_an.add_box((s * 0.78, 0.72, pz), (0.17, 0.20, 0.22), seg_nm, "tack_ashnomad", (0.04, 0.48))
        t_an.add_tube([[-0.78, 0.91, pz], [0.78, 0.91, pz]], [[0.026, 0.018], [0.026, 0.018]],
                      seg_nm, "walnut_ash_wood", (0.04, 0.96), n_seg=6)
    return BR.finalize_imported_species(pkg, eye_acc, {"Slot_Tack_AshNomad": t_an})


def build_dv_chivalric_destrier(reg: BR.MaterialRegistry) -> Dict:
    """4. `dv_chivalric_destrier` <- `kits/fauna/models/horse.json` + proud 3D glossy eyes + `Slot_Tack_DzaghVardzi` + `HitchSocket`."""
    sc = 1.18
    pkg, ppts, eye_acc = BR.load_json_fauna_rig(
        "dv_chivalric_destrier", "horse.json", None, sc, reg, 0, map_adk_uv,
        sockets_spec=[
            ("Socket_Rider", "torso", (0.00, 1.69, -0.08)),
            ("HitchSocket",  "torso", (0.00, 1.18, -0.94)),
        ],
        clips=BR.GROUND_CLIPS, flying=False, stride_mps=1.85,
        bake_perch_bind=True,
    )
    # Exact textured eye-socket centers on `horse.json` @ `sc=1.18` (head turned slightly toward +X)
    for s, epos, gdir in (
        ( 1.0, ( 0.142, 1.945, 0.758), ( 0.82, 0.06, 0.28)),
        (-1.0, (-0.090, 1.960, 0.818), (-0.72, 0.06, 0.68)),
    ):
        eye_acc.add_gaze_eye(
            s, epos, 0.024, "head",
            "eye_herbivore_hazel", gaze_dir=gdir,
            eyelid_tile="destrier_coat", eyelid_sub=(0.04, 0.56), ref_pts=None,
        )

    bnames = [b["name"] for b in pkg["bones"]]
    t_dv = BR.SkinnedBuilder(bnames, map_adk_uv)
    BR.add_saddle_frame_and_pads(
        t_dv, (0.0, 1.62, -0.08), 0.36, 0.38, 0.68, "torso",
        cloth_tile="tack_dzagh_ablaq", cloth_sub=(0.02, 0.48),
        wood_tile="walnut_ash_wood", wood_sub=(0.04, 0.96),
        trim_tile="bronze_scale_hdw", trim_sub=(0.04, 0.96),
    )
    for s in (-1.0, 1.0):
        # Emerald-nephrite Bolnisi cross-medallion flank caparison + bronze-scale peytral plates
        t_dv.add_box((s * 0.37, 1.28, -0.50), (0.024, 0.24, 0.28), "torso", "tack_dzagh_ablaq", (0.54, 0.98))
        t_dv.add_box((s * 0.34, 1.26,  0.42), (0.026, 0.20, 0.22), "torso", "bronze_scale_hdw", (0.04, 0.96))
    # Sleek bronze-and-nephrite forehead chamfron rondel on skull bridge
    t_dv.add_ellipsoid((0.028, 2.02, 0.84), (0.052, 0.088, 0.024), "head",
                       "bronze_scale_hdw", (0.04, 0.96), n_lat=8, n_lon=12, rot3=rot_x(-0.42))
    return BR.finalize_imported_species(pkg, eye_acc, {"Slot_Tack_DzaghVardzi": t_dv})


def build_dv_crookwash_tur(reg: BR.MaterialRegistry) -> Dict:
    """5. `dv_crookwash_tur` <- `kits/fauna/models/goat.json` + sweeping Caucasus Tur spiral horns + proud 3D glossy caprid eyes."""
    sc = 0.88
    pkg, ppts, eye_acc = BR.load_json_fauna_rig(
        "dv_crookwash_tur", "goat.json", None, sc, reg, 0, map_adk_uv,
        sockets_spec=[],
        clips=BR.GROUND_CLIPS, flying=False, stride_mps=1.75,
        bake_perch_bind=True,
    )
    # Exact outer-cheek eye-socket centers on `goat.json` @ `sc=0.88` (`y=1.265`, `x_surf=[-0.105, +0.098]`)
    for s, epos, gdir in (
        ( 1.0, ( 0.088, 1.265, 0.695), ( 0.84, 0.14, 0.42)),
        (-1.0, (-0.095, 1.265, 0.665), (-0.84, 0.14, 0.42)),
    ):
        eye_acc.add_gaze_eye(
            s, epos, 0.022, "head",
            "eye_caprid_gold", gaze_dir=gdir,
            eyelid_tile="tur_coat_horn", eyelid_sub=(0.04, 0.48), ref_pts=None,
        )
        # Heavy annulated East Caucasian Tur (*Capra cylindricornis*) sweeping lyre-spiral horns anchored to skull crown!
        hx0 = -0.028 + s * 0.048
        h_spiral = BR.catmull_rom([
            [hx0,            1.43, 0.63],
            [hx0 + s * 0.11, 1.64, 0.51],
            [hx0 + s * 0.25, 1.70, 0.29],
            [hx0 + s * 0.29, 1.55, 0.07],
            [hx0 + s * 0.19, 1.44, -0.03],
            [hx0 + s * 0.24, 1.52, -0.11],
        ], 20)
        h_rad = [[0.050 * (1.0 - 0.76 * (i / 19.0)), 0.056 * (1.0 - 0.76 * (i / 19.0))] for i in range(20)]
        eye_acc.add_tube(h_spiral, h_rad, "head", "tur_coat_horn", (0.60, 0.98), n_seg=12)

    return BR.finalize_imported_species(pkg, eye_acc, {})


_orig_proc_clip = BR.synthesize_procedural_species_clip


def _custom_proc_clip(sp: Dict, clip_name: str, dur: float, n_frames: int):
    if sp["kind"] == "hexapod_runner":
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
            pulse = float(BR.smoothstep(0.10, 0.34, u) * (1.0 - BR.smoothstep(0.68, 0.92, u)))
            R = {nm: np.eye(3) for nm in bnames}
            d_pos = np.zeros(3)

            if clip_name in ("walk_cycle", "walk", "run"):
                amp = 0.34 if clip_name != "run" else 0.46
                d_pos[1] = 0.022 * math.cos(a2)
                # True alternating hexapod tripod gait: (FrontL, MidR, BackL) at 0.0; (FrontR, MidL, BackR) at 0.5!
                tripod = (("FrontL", 0.0), ("MidR", 0.0), ("BackL", 0.0),
                          ("FrontR", 0.5), ("MidL", 0.5), ("BackR", 0.5))
                for pre, ph0 in tripod:
                    ph = (u + ph0) % 1.0
                    sw, lift = math.sin(TAU * ph), max(0.0, math.cos(TAU * ph))
                    R[f"{pre}_Upper"] = rot_x(-amp * sw)
                    R[f"{pre}_Lower"] = rot_x(amp * 1.10 * lift)
                    if f"{pre}_Hock" in R:
                        R[f"{pre}_Hock"] = rot_x(-amp * 0.60 * lift)
                    R[f"{pre}_Foot"] = rot_x(amp * sw - amp * 0.50 * lift)
                R["Neck1"] = rot_x(0.05 * math.sin(a2))
                R["Tail1"] = rot_y(0.12 * math.sin(a1))
                R["Tail2"] = rot_y(0.16 * math.sin(a1 - 0.5))
            elif clip_name in ("graze", "idle_graze"):
                d_pos[1] = -0.02 * pulse
                R["Neck1"] = rot_x(0.38 * pulse)
                R["Head"] = rot_x(0.24 * pulse) @ rot_y(0.12 * math.sin(a2) * pulse)
                if "Jaw" in bset:
                    R["Jaw"] = rot_x(0.14 * abs(math.sin(a2 * 2.0)) * pulse)
                R["Tail1"] = rot_y(0.10 * math.sin(a1))
            else:  # idle_breathe
                d_pos[1] = 0.012 * math.sin(a1)
                R["Chest"] = rot_x(0.03 * math.sin(a1))
                R["Neck1"] = rot_x(0.05 * math.cos(a1))
                R["Head"] = rot_y(0.10 * math.sin(a1))
                R["Tail1"] = rot_y(0.08 * math.sin(a1))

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


BR.synthesize_procedural_species_clip = _custom_proc_clip


def build_all_fauna() -> None:
    print("\n=== [1/4] Building 5 Rigged Fauna (w/ Proud 3D Glossy rough=0.04 Gaze Eyes!) ===")
    reg = BR.MaterialRegistry()
    alb_j, nrm_j, orm_j = build_adk_fauna_atlas()
    i_a = reg.add_image("adk_fauna_alb", alb_j, "image/jpeg")
    i_n = reg.add_image("adk_fauna_nrm", nrm_j, "image/jpeg")
    i_o = reg.add_image("adk_fauna_orm", orm_j, "image/jpeg")
    atlas_m = reg.add_pbr_material("Mat_ADK_Fauna_Atlas", i_a, i_n, i_o, metallic_factor=1.0, roughness_factor=1.0, double_sided=True)
    assert atlas_m == 0

    species = [
        build_ash_runner(),
        build_ash_staghorn_beetle_mount(reg),
        build_ash_draught_millipede_herd(reg),
        build_dv_chivalric_destrier(reg),
        build_dv_crookwash_tur(reg),
    ]
    clip_durs = dict(BR.CLIP_SPECS) if hasattr(BR, "CLIP_SPECS") else {
        "idle_graze":    (3.20, 33, True),
        "idle_breathe":  (2.80, 29, True),
        "graze":         (3.20, 33, True),
        "walk":          (1.10, 29, True),
        "walk_cycle":    (1.10, 29, True),
        "run":           (0.75, 21, True),
        "attack_strike": (1.40, 25, False),
        "rear_roar":     (1.80, 25, False),
    }
    for extra_k, extra_v in (("walk_cycle", (1.10, 29, True)), ("idle_breathe", (2.80, 29, True)), ("graze", (3.20, 33, True))):
        clip_durs.setdefault(extra_k, extra_v)

    OUT_FAUNA_GLB.parent.mkdir(parents=True, exist_ok=True)
    mb_sz = BR.export_rigged_pack_glb(
        OUT_FAUNA_GLB, "AndaruDzaghKulanewaFaunaRigged",
        "godot/tools/build_andaru_dzagh_kulanewa_fauna_cargo.py#fauna",
        species, reg, clip_durs,
    )
    assert_glb_100pct_pbr(OUT_FAUNA_GLB)
    for sp in species:
        print(f"  [FAUNA] {sp['name']:<30} | {sp['total_tris']:5d} tris | tack={list(sp['tack_slots'].keys())} | clips={sp['clips']}")
    print(f"  [OK] Exported {OUT_FAUNA_GLB.name} ({mb_sz:.2f} MiB)")


# ==============================================================================
# PART 2: KULANEWA WATERCRAFT (`kulanewa_watercraft.glb`)
# ==============================================================================

def build_kulanewa_watercraft(mats: Dict[str, PBRMatSpec]) -> None:
    print("\n=== [2/4] Building Kulanewa Watercraft (`kl_karum_river_cog` & `kl_suudme_treaty_barge`) ===")

    # 1. `kl_karum_river_cog`: Suurgild amber-and-oak clinker river cog (8.8 m x 3.0 m)
    cog_hull = MultiMatMeshBuilder("cog_hull", mats)
    # Clinker bog-oak hull strakes, high raked stem/stern posts, amber-studded castle rails & mast
    for sy, hw, hl in ((0.18, 0.95, 3.60), (0.46, 1.28, 4.05), (0.78, 1.44, 4.30)):
        cog_hull.add_box("kl_bog_oak", (hw * 2.0, 0.30, hl * 2.0), center=(0.0, sy, 0.0))
    cog_hull.add_box("kl_pine_tarred", (2.56, 0.08, 7.60), center=(0.0, 0.94, 0.0))
    # Raked bow & stern posts + aft castle deck
    cog_hull.add_tube_between("kl_bog_oak", (0.0, 0.05, 3.60), (0.0, 1.95, 4.55), 0.11, 0.08, n_seg=8)
    cog_hull.add_tube_between("kl_bog_oak", (0.0, 0.05, -3.60), (0.0, 1.85, -4.40), 0.11, 0.08, n_seg=8)
    cog_hull.add_box("kl_bog_oak", (2.48, 0.56, 1.90), center=(0.0, 1.24, -2.95))
    cog_hull.add_box("kl_ampala_dial", (0.64, 0.42, 0.04), center=(0.0, 1.26, -3.92))
    for sx in (-1.38, 1.38):
        cog_hull.add_box("kl_bog_oak", (0.10, 0.32, 7.80), center=(sx, 1.12, 0.0))
        for az in (-2.4, -0.8, 0.8, 2.4):
            cog_hull.add_sphere("kl_amber_gold", 0.045, center=(sx * 1.03, 1.14, az))
    # Mainmast & shrouds
    cog_hull.add_cylinder("kl_pine_tarred", 0.11, 0.075, 5.20, n_seg=12, center=(0.0, 3.52, 0.35))
    for sx in (-1.34, 1.34):
        cog_hull.add_tube_between("an_hemp_cord", (sx, 1.20, 0.10), (0.0, 5.40, 0.35), 0.018, 0.014, n_seg=6)

    pv_rudder = MultiMatMeshBuilder("cog_rudder", mats)
    pv_rudder.add_box("kl_bog_oak", (0.09, 1.18, 0.52), center=(0.0, -0.35, -0.26))
    pv_rudder.add_tube_between("kl_paktong", (0.0, 0.24, 0.0), (0.0, 0.34, 0.92), 0.028, 0.024, n_seg=8)

    pv_yard = MultiMatMeshBuilder("cog_yard", mats)
    pv_yard.add_cylinder("kl_pine_tarred", 0.055, 0.045, 3.80, n_seg=10, axis="x", center=(0.0, 0.0, 0.0))
    pv_yard.add_box("kl_flax_bale", (3.46, 2.45, 0.05), center=(0.0, -1.26, 0.12))
    pv_yard.add_box("kl_ampala_dial", (0.88, 0.88, 0.06), center=(0.0, -1.22, 0.14))

    cog_cargo = MultiMatMeshBuilder("cog_cargo", mats)
    for cx, cz in ((-0.46, 1.35), (0.46, 1.35), (0.0, 2.05)):
        cog_cargo.add_box("kl_flax_bale", (0.68, 0.48, 0.54), center=(cx, 0.24, cz))
        cog_cargo.add_box("kl_amber_gold", (0.20, 0.12, 0.56), center=(cx, 0.24, cz))

    cog_root = SceneNodeSpec("kl_karum_river_cog", visual=cog_hull, children=[
        SceneNodeSpec("Pivot_Rudder", visual=pv_rudder, translation=(0.0, 1.08, -4.38)),
        SceneNodeSpec("Pivot_YardSail", visual=pv_yard, translation=(0.0, 4.75, 0.46)),
        SceneNodeSpec("Slot_Cargo_AmberBales", visual=cog_cargo, translation=(0.0, 0.98, 0.0)),
        SceneNodeSpec("kl_cog_deck-convcolonly", collider=build_convex_box_collider((2.64, 0.26, 7.60), y0=0.72)),
    ])

    # 2. `kl_suudme_treaty_barge`: Tooka-Hoov paktong five-headed Uktena-prowed lapis-glazed pavilion barge
    barge_hull = MultiMatMeshBuilder("barge_hull", mats)
    for sy, hw, hl in ((0.16, 1.15, 4.30), (0.44, 1.48, 4.85), (0.72, 1.58, 5.10)):
        barge_hull.add_box("kl_bog_oak", (hw * 2.0, 0.28, hl * 2.0), center=(0.0, sy, 0.0))
    barge_hull.add_box("kl_pine_tarred", (2.96, 0.08, 9.60), center=(0.0, 0.88, 0.0))
    for sx in (-1.52, 1.52):
        barge_hull.add_box("kl_paktong", (0.08, 0.26, 9.60), center=(sx, 1.04, 0.0))
    # Five-headed bimetallic paktong & amber-crested Uktena serpent figurehead at prow (+Z)!
    for k in range(-2, 3):
        ang = k * 0.24
        px = math.sin(ang) * 0.62
        barge_hull.add_polyline_taper("kl_paktong", [
            (px * 0.4, 0.78, 4.95), (px * 0.85, 1.48, 5.55), (px, 2.02 - abs(k) * 0.10, 5.92)
        ], 0.09, 0.055, n_seg=8)
        barge_hull.add_sphere("kl_amber_gold", 0.048, center=(px, 2.08 - abs(k) * 0.10, 5.96))
    # Babylonian lapis-glazed & paktong-columned diplomatic treaty pavilion amidships
    barge_hull.add_box("kl_lapis_glaze", (2.36, 0.42, 4.20), center=(0.0, 1.12, -0.35))
    for sx in (-1.06, 1.06):
        for sz in (-2.25, -0.35, 1.55):
            barge_hull.add_cylinder("kl_paktong", 0.055, 0.048, 1.86, n_seg=10, center=(sx, 2.04, sz))
    barge_hull.add_box("kl_lapis_glaze", (2.56, 0.16, 4.56), center=(0.0, 3.04, -0.35))
    barge_hull.add_lathe("kl_turq_glaze", [(1.28, 0.0), (0.72, 0.36), (0.18, 0.64), (0.0, 0.70)],
                         n_seg=4, smooth_radial=False, offset=(0.0, 3.12, -0.35))
    # Uncrowned Bell hung forward of pavilion
    barge_hull.add_lathe("kl_valgevask", [(0.20, 0.0), (0.14, 0.28), (0.12, 0.36), (0.0, 0.36)],
                         n_seg=16, offset=(0.0, 2.38, 1.85))

    pv_sweep = MultiMatMeshBuilder("barge_sweep", mats)
    pv_sweep.add_tube_between("kl_bog_oak", (0.0, 0.10, 0.0), (0.0, -0.58, -2.15), 0.042, 0.032, n_seg=8)
    pv_sweep.add_box("kl_paktong", (0.05, 0.32, 0.78), center=(0.0, -0.62, -2.35))

    pv_oar_l = MultiMatMeshBuilder("barge_oar_l", mats)
    pv_oar_l.add_tube_between("kl_pine_tarred", (0.0, 0.0, 0.0), (1.45, -0.62, -0.25), 0.032, 0.024, n_seg=8)
    pv_oar_l.add_box("kl_bog_oak", (0.48, 0.04, 0.18), center=(1.58, -0.68, -0.28), rot=rot_z(-0.38))

    pv_oar_r = MultiMatMeshBuilder("barge_oar_r", mats)
    pv_oar_r.add_tube_between("kl_pine_tarred", (0.0, 0.0, 0.0), (-1.45, -0.62, -0.25), 0.032, 0.024, n_seg=8)
    pv_oar_r.add_box("kl_bog_oak", (0.48, 0.04, 0.18), center=(-1.58, -0.68, -0.28), rot=rot_z(0.38))

    barge_cargo = MultiMatMeshBuilder("barge_cargo", mats)
    for cx in (-0.48, 0.48):
        barge_cargo.add_box("kl_bog_oak", (0.62, 0.40, 0.46), center=(cx, 0.20, 2.85))
        barge_cargo.add_box("kl_valgevask", (0.64, 0.08, 0.48), center=(cx, 0.38, 2.85))

    barge_root = SceneNodeSpec("kl_suudme_treaty_barge", visual=barge_hull, children=[
        SceneNodeSpec("Pivot_SteeringSweep", visual=pv_sweep, translation=(0.0, 1.18, -4.85)),
        SceneNodeSpec("Pivot_Oar_0", visual=pv_oar_l, translation=(1.54, 1.08, 2.40)),
        SceneNodeSpec("Pivot_Oar_1", visual=pv_oar_r, translation=(-1.54, 1.08, 2.40)),
        SceneNodeSpec("Slot_Cargo_TreatyCoffers", visual=barge_cargo, translation=(0.0, 0.92, 0.0)),
        SceneNodeSpec("kl_barge_deck-convcolonly", collider=build_convex_box_collider((2.96, 0.26, 9.60), y0=0.66)),
    ])

    OUT_BOATS_GLB.parent.mkdir(parents=True, exist_ok=True)
    tris, nbytes, stats = export_pbr_setpieces_glb(
        OUT_BOATS_GLB, "KulanewaWatercraft", [cog_root, barge_root], mats,
        "build_andaru_dzagh_kulanewa_fauna_cargo.py#watercraft",
    )
    assert_glb_100pct_pbr(OUT_BOATS_GLB)
    for rname, rtris, bmin, bmax in stats:
        sp = bmax - bmin
        print(f"  [BOAT]  {rname:<30} | {rtris:5d} tris | {sp[0]:.2f}x{sp[2]:.2f}x{sp[1]:.2f} m | min_y={bmin[1]:+.4f}")
    print(f"  [OK] Exported {OUT_BOATS_GLB.name} ({nbytes / 1024.0:.1f} KB, {tris} total tris)")


# ==============================================================================
# PART 3: 6 TRADE CARGO PROPS & 12 CULTURAL PACKAGING EMBLEMS/SEALS/FLOURISHES
# ==============================================================================

def _assert_trade_glb_pbr(glb_path: Path) -> None:
    """Verifies 100% 3-map PBR textures (JPEG or lossless PNG) + TEXCOORD_0 + TANGENT on trade GLBs."""
    import json
    import struct
    raw = glb_path.read_bytes()
    json_len = struct.unpack_from("<I", raw, 12)[0]
    gjson = json.loads(raw[20:20 + json_len].decode("utf-8"))
    mats = gjson.get("materials", [])
    texs = gjson.get("textures", [])
    imgs = gjson.get("images", [])
    bvs = gjson.get("bufferViews", [])
    assert mats, f"{glb_path}: 0 materials"
    for mi, m in enumerate(gjson.get("meshes", [])):
        for pi, pr in enumerate(m.get("primitives", [])):
            attrs = pr.get("attributes", {})
            assert "TEXCOORD_0" in attrs and "TANGENT" in attrs and pr.get("material") is not None, (
                f"{glb_path}: mesh {mi}[{pi}] missing UV/tangent/material"
            )
    for i, mat in enumerate(mats):
        pbr = mat.get("pbrMetallicRoughness", {})
        for tkey, tref in (
            ("baseColorTexture", pbr["baseColorTexture"]),
            ("metallicRoughnessTexture", pbr["metallicRoughnessTexture"]),
            ("normalTexture", mat["normalTexture"]),
        ):
            bv = bvs[imgs[texs[tref["index"]]["source"]]["bufferView"]]
            bv_off = 20 + json_len + 8 + bv["byteOffset"]
            magic2 = raw[bv_off:bv_off + 2]
            assert bv["byteLength"] > 2048 and magic2 in (b"\xff\xd8", b"\x89P"), (
                f"{glb_path}: mat[{i}].{tkey} invalid ({bv['byteLength']} bytes, magic={magic2!r})"
            )


def build_trade_cargo_and_emblems() -> None:
    print("\n=== [3/4] Building 6 Grounded Trade Cargo Props + Appending 4 Cultures to `cultural_packaging_kit.glb` ===")
    OUT_TRADE_DIR.mkdir(parents=True, exist_ok=True)
    tile_lib = TC.synthesize_tile_library()

    cargo_specs: List[Tuple[str, Tuple[float, float, float], TC.PropMeshBuilder, List[Any]]] = []

    # 1. `chitin_scute_bale.glb` (0.52 x 0.40 x 0.36 m)
    m = TC.PropMeshBuilder("chitin_scute_bale")
    m.add_box("hardwood_dark", (0.50, 0.032, 0.38), center=(0.0, 0.016, 0.0))
    for i in range(5):
        sy = 0.055 + i * 0.056
        m.add_ellipsoid("cult_liz_chitin", (0.24, 0.036, 0.175), center=(0.0, sy, 0.0), n_seg=14, n_rings=5)
    for rx in (-0.14, 0.14):
        m.add_torus("rawhide_lash", 0.175, 0.011, n_maj=16, n_min=4, axis="x", scale_xz=(0.95, 1.05), offset=(rx, 0.18, 0.0))
    m.add_box("cloth_madder", (0.16, 0.10, 0.016), center=(0.0, 0.16, 0.19))
    sk = m.normalize_to_envelope((0.52, 0.40, 0.36), TC._std_sockets(
        front_xyz=(0.0, 0.16, 0.198), top_xyz=(0.0, 0.355, 0.0), tie_xyz=(0.14, 0.18, 0.195), include_short_aliases=True,
    ))
    cargo_specs.append(("chitin_scute_bale", (0.52, 0.40, 0.36), m, sk))

    # 2. `grub_wine_carboy_crate.glb` (0.48 x 0.40 x 0.44 m)
    m = TC.PropMeshBuilder("grub_wine_carboy_crate")
    m.add_box("hardwood_dark", (0.46, 0.03, 0.38), center=(0.0, 0.015, 0.0))
    for sx in (-0.215, 0.215):
        for sz in (-0.175, 0.175):
            m.add_box("hardwood_dark", (0.032, 0.28, 0.032), center=(sx, 0.155, sz))
    for sy in (0.10, 0.24):
        for sz in (-0.182, 0.182):
            m.add_box("timber_stave", (0.468, 0.034, 0.018), center=(0.0, sy, sz))
        for sx in (-0.222, 0.222):
            m.add_box("timber_stave", (0.018, 0.034, 0.388), center=(sx, sy, 0.0))
    m.add_ellipsoid("frostoat_straw", (0.20, 0.055, 0.16), center=(0.0, 0.075, 0.0), n_seg=12, n_rings=4)
    m.add_lathe("carboy_acid_glass", [(0.0, 0.06), (0.14, 0.08), (0.165, 0.22), (0.065, 0.36), (0.075, 0.41), (0.0, 0.41)], n_seg=16)
    m.add_cylinder("honeycomb_wax", 0.052, 0.045, 0.036, n_seg=10, center=(0.0, 0.422, 0.0))
    sk = m.normalize_to_envelope((0.48, 0.40, 0.44), TC._std_sockets(
        front_xyz=(0.0, 0.17, 0.196), top_xyz=(0.0, 0.44, 0.0), tie_xyz=(0.15, 0.24, 0.194), include_short_aliases=True,
    ))
    cargo_specs.append(("grub_wine_carboy_crate", (0.48, 0.40, 0.44), m, sk))

    # 3. `mepe_qvevri_wax_amphora.glb` (0.42 x 0.42 x 0.48 m — 0 white quartz!)
    m = TC.PropMeshBuilder("mepe_qvevri_wax_amphora")
    m.add_torus("willow_wicker", 0.135, 0.032, n_maj=16, n_min=6, offset=(0.0, 0.032, 0.0))
    m.add_lathe("cult_dalab_clay", [
        (0.0, 0.02), (0.065, 0.05), (0.185, 0.20), (0.195, 0.30), (0.115, 0.41), (0.135, 0.445), (0.0, 0.445)
    ], n_seg=18)
    m.add_lathe("honeycomb_wax", [(0.14, 0.435), (0.145, 0.458), (0.08, 0.48), (0.0, 0.48)], n_seg=16)
    m.add_torus("hemp_rope", 0.192, 0.010, n_maj=18, n_min=4, offset=(0.0, 0.28, 0.0))
    sk = m.normalize_to_envelope((0.42, 0.42, 0.48), TC._std_sockets(
        front_xyz=(0.0, 0.27, 0.202), top_xyz=(0.0, 0.48, 0.0), tie_xyz=(0.12, 0.28, 0.165), include_short_aliases=True,
    ))
    cargo_specs.append(("mepe_qvevri_wax_amphora", (0.42, 0.42, 0.48), m, sk))

    # 4. `nephrite_weregild_crate.glb` (0.54 x 0.40 x 0.36 m — 0 white quartz!)
    m = TC.PropMeshBuilder("nephrite_weregild_crate")
    m.add_box("cedar_warm", (0.52, 0.19, 0.38), center=(0.0, 0.095, 0.0), omit_top=True)
    m.add_box("cloth_madder", (0.48, 0.025, 0.34), center=(0.0, 0.16, 0.0))
    for sx in (-0.12, 0.0, 0.12):
        m.add_box("compass_nephrite", (0.075, 0.18, 0.28), center=(sx, 0.255, 0.0), rot=rot_z(0.08))
    for sx in (-0.245, 0.245):
        for sz in (-0.178, 0.178):
            m.add_box("cast_bronze", (0.034, 0.20, 0.034), center=(sx, 0.10, sz))
    sk = m.normalize_to_envelope((0.54, 0.40, 0.36), TC._std_sockets(
        front_xyz=(0.0, 0.10, 0.196), top_xyz=(0.0, 0.355, 0.0), tie_xyz=(0.18, 0.16, 0.194), include_short_aliases=True,
    ))
    cargo_specs.append(("nephrite_weregild_crate", (0.54, 0.40, 0.36), m, sk))

    # 5. `valgevask_bell_ingot_chest.glb` (0.50 x 0.38 x 0.34 m — 0 crowns!)
    m = TC.PropMeshBuilder("valgevask_bell_ingot_chest")
    m.add_box("charred_oak", (0.48, 0.21, 0.36), center=(0.0, 0.105, 0.0), omit_top=True)
    for sx in (-0.21, 0.0, 0.21):
        m.add_box("white_ancient_metal", (0.036, 0.215, 0.372), center=(sx, 0.108, 0.0))
    # Stacked flat-sheared Uncrowned Bell alloy ingots & honey-amber nodules inside open chest
    for ix in (-0.12, 0.12):
        m.add_trapezoid_prism("white_ancient_metal", (0.16, 0.24), (0.12, 0.20), 0.085, center=(ix, 0.235, 0.0))
    m.add_ellipsoid("amber_nodule", (0.048, 0.038, 0.042), center=(0.0, 0.285, 0.02), n_seg=10, n_rings=5)
    sk = m.normalize_to_envelope((0.50, 0.38, 0.34), TC._std_sockets(
        front_xyz=(0.0, 0.11, 0.188), top_xyz=(0.0, 0.335, 0.0), tie_xyz=(0.21, 0.16, 0.188), include_short_aliases=True,
    ))
    cargo_specs.append(("valgevask_bell_ingot_chest", (0.50, 0.38, 0.34), m, sk))

    # 6. `ampala_tablet_coffer.glb` (0.48 x 0.36 x 0.32 m)
    m = TC.PropMeshBuilder("ampala_tablet_coffer")
    m.add_box("hardwood_dark", (0.46, 0.20, 0.34), center=(0.0, 0.10, 0.0), omit_top=True)
    m.add_box("cloth_indigo", (0.42, 0.022, 0.30), center=(0.0, 0.165, 0.0))
    # Pigeonhole dividers + baked ampala-kiri clay envelopes & amber cylinder-seal roller
    for ix in (-0.13, 0.0, 0.13):
        m.add_box("cult_dalab_clay", (0.095, 0.12, 0.22), center=(ix, 0.235, -0.01), rot=rot_x(-0.14))
    m.add_cylinder("amber_nodule", 0.022, 0.022, 0.09, n_seg=10, axis="x", center=(0.0, 0.295, 0.06))
    for sx in (-0.215, 0.215):
        m.add_box("tin_pewter", (0.032, 0.205, 0.352), center=(sx, 0.103, 0.0))
    sk = m.normalize_to_envelope((0.48, 0.36, 0.32), TC._std_sockets(
        front_xyz=(0.0, 0.10, 0.178), top_xyz=(0.0, 0.315, 0.0), tie_xyz=(0.18, 0.15, 0.178), include_short_aliases=True,
    ))
    cargo_specs.append(("ampala_tablet_coffer", (0.48, 0.36, 0.32), m, sk))

    for cname, target_wdh, mb, sockets in cargo_specs:
        out_p = OUT_TRADE_DIR / f"{cname}.glb"
        tris, nbytes, bmin, bmax = TC.export_single_prop_glb(out_p, cname, mb, sockets, tile_lib)
        span = bmax - bmin
        assert abs(float(bmin[1])) <= 0.0015, f"{cname}: min_y={bmin[1]}"
        _assert_trade_glb_pbr(out_p)
        print(f"  [CARGO] {cname + '.glb':<34} | {tris:4d} tris | {span[0]:.3f}x{span[2]:.3f}x{span[1]:.3f} m | min_y={bmin[1]:+.5f}")

    # Append 4 new cultures (12 nodes: Emblem_*, Seal_*, Flourish_*) onto existing 84-node packaging kit!
    kit_items = list(TC.build_cultural_packaging_kit())
    existing_names = {nm for nm, _ in kit_items}

    # --- ASH NOMADS (`ashnomad`) ---
    m = TC.PropMeshBuilder("Emblem_ashnomad")
    hex_pts = [(0.056 * math.cos(k * TAU / 6.0), 0.056 * math.sin(k * TAU / 6.0)) for k in range(6)]
    m.add_polygon_extrusion("cult_liz_chitin", hex_pts, -0.001, 0.010, bevel=0.002)
    for k in range(3):
        a = k * TAU / 3.0
        m.add_ellipsoid("cloth_saffron" if k < 2 else "cloth_madder", (0.022, 0.010, 0.005),
                        center=(0.020 * math.cos(a), 0.020 * math.sin(a), 0.013), n_seg=8, n_rings=4, rot=rot_z(a + 0.5))
    kit_items.append(("Emblem_ashnomad", m))

    m = TC.PropMeshBuilder("Seal_ashnomad")
    disc = [(0.044 * math.cos(k * TAU / 12.0), 0.044 * math.sin(k * TAU / 12.0)) for k in range(12)]
    m.add_polygon_extrusion("cult_liz_chitin", disc, -0.001, 0.008, bevel=0.002)
    m.add_cylinder("honeycomb_wax", 0.026, 0.022, 0.007, n_seg=10, axis="z", center=(0.0, 0.0, 0.011))
    kit_items.append(("Seal_ashnomad", m))

    m = TC.PropMeshBuilder("Flourish_ashnomad")
    m.add_torus("rawhide_lash", 0.014, 0.004, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.028, 0.008))
    for sx in (-0.016, 0.016):
        m.add_cylinder("cult_kimr_bone", 0.006, 0.002, 0.046, n_seg=6, center=(sx, -0.010, 0.010), rot=rot_z(sx * 6.0))
    m.add_ellipsoid("cloth_madder", (0.016, 0.018, 0.010), center=(0.0, 0.006, 0.012), n_seg=8, n_rings=4)
    kit_items.append(("Flourish_ashnomad", m))

    # --- ANDARŪ (`andaru`) ---
    m = TC.PropMeshBuilder("Emblem_andaru")
    oct_pts = [(0.056 * math.cos(k * TAU / 8.0), 0.056 * math.sin(k * TAU / 8.0)) for k in range(8)]
    m.add_polygon_extrusion("cult_korona_obsidian", oct_pts, -0.001, 0.010, bevel=0.002)
    m.add_torus("coin_gold", 0.032, 0.005, n_maj=12, n_min=4, axis="z", offset=(0.0, 0.0, 0.012))
    m.add_cylinder("cloth_saffron", 0.014, 0.010, 0.008, n_seg=8, axis="z", center=(0.0, 0.0, 0.013))
    kit_items.append(("Emblem_andaru", m))

    m = TC.PropMeshBuilder("Seal_andaru")
    m.add_cylinder("cult_korona_obsidian", 0.042, 0.038, 0.009, n_seg=12, axis="z", center=(0.0, 0.0, 0.005))
    m.add_cylinder("coin_gold", 0.024, 0.020, 0.006, n_seg=10, axis="z", center=(0.0, 0.0, 0.012))
    kit_items.append(("Seal_andaru", m))

    m = TC.PropMeshBuilder("Flourish_andaru")
    m.add_torus("hemp_rope", 0.013, 0.004, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.028, 0.008))
    m.add_ellipsoid("cult_korona_obsidian", (0.016, 0.028, 0.010), center=(0.0, -0.008, 0.012), n_seg=8, n_rings=5)
    m.add_torus("coin_gold", 0.015, 0.0035, n_maj=10, n_min=4, axis="y", offset=(0.0, 0.008, 0.012))
    kit_items.append(("Flourish_andaru", m))

    # --- DZAGH-VARDZI (`dzagh_vardzi` — 0 white quartz!) ---
    m = TC.PropMeshBuilder("Emblem_dzagh_vardzi")
    dv_disc = [(0.056 * math.cos(k * TAU / 12.0), 0.056 * math.sin(k * TAU / 12.0)) for k in range(12)]
    m.add_polygon_extrusion("cast_bronze", dv_disc, -0.001, 0.009, bevel=0.002)
    m.add_box("compass_nephrite", (0.022, 0.078, 0.007), center=(0.0, 0.0, 0.012))
    m.add_box("compass_nephrite", (0.078, 0.022, 0.007), center=(0.0, 0.0, 0.012))
    kit_items.append(("Emblem_dzagh_vardzi", m))

    m = TC.PropMeshBuilder("Seal_dzagh_vardzi")
    wax_d = [(0.044 * math.cos(k * TAU / 12.0), 0.044 * math.sin(k * TAU / 12.0)) for k in range(12)]
    m.add_polygon_extrusion("honeycomb_wax", wax_d, -0.001, 0.009, bevel=0.002)
    m.add_cylinder("compass_nephrite", 0.018, 0.015, 0.006, n_seg=10, axis="z", center=(0.0, 0.0, 0.011))
    kit_items.append(("Seal_dzagh_vardzi", m))

    m = TC.PropMeshBuilder("Flourish_dzagh_vardzi")
    m.add_torus("hemp_rope", 0.013, 0.004, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.028, 0.008))
    m.add_ellipsoid("qiviut_fleece", (0.022, 0.026, 0.014), center=(0.0, -0.006, 0.013), n_seg=9, n_rings=5)
    m.add_ellipsoid("placer_gold", (0.010, 0.008, 0.008), center=(0.0, -0.006, 0.024), n_seg=7, n_rings=4)
    kit_items.append(("Flourish_dzagh_vardzi", m))

    # --- KULANEWA (`kulanewa` — 0 royal crowns!) ---
    m = TC.PropMeshBuilder("Emblem_kulanewa")
    kl_sh = [(-0.048, 0.054), (0.048, 0.054), (0.054, -0.010), (0.0, -0.058), (-0.054, -0.010)]
    m.add_polygon_extrusion("stoneware_glaze", kl_sh, -0.001, 0.009, bevel=0.002)
    # Flat-topped Uncrowned Bell relief in white valge-vask alloy!
    m.add_trapezoid_prism("white_ancient_metal", (0.044, 0.008), (0.024, 0.008), 0.046, center=(0.0, 0.004, 0.013))
    m.add_ellipsoid("amber_nodule", (0.010, 0.010, 0.007), center=(0.0, -0.022, 0.014), n_seg=8, n_rings=4)
    kit_items.append(("Emblem_kulanewa", m))

    m = TC.PropMeshBuilder("Seal_kulanewa")
    m.add_box("cult_dalab_clay", (0.072, 0.062, 0.010), center=(0.0, 0.0, 0.005))
    m.add_cylinder("amber_nodule", 0.018, 0.016, 0.007, n_seg=10, axis="z", center=(0.0, 0.0, 0.012))
    kit_items.append(("Seal_kulanewa", m))

    m = TC.PropMeshBuilder("Flourish_kulanewa")
    m.add_torus("hemp_rope", 0.013, 0.004, n_maj=9, n_min=4, axis="z", offset=(0.0, 0.028, 0.008))
    for sx, sy in ((-0.015, -0.006), (0.015, -0.006), (0.0, -0.024)):
        m.add_ellipsoid("amber_nodule", (0.012, 0.014, 0.010), center=(sx, sy, 0.012), n_seg=8, n_rings=5)
    m.add_cylinder("white_ancient_metal", 0.010, 0.014, 0.016, n_seg=8, center=(0.0, 0.010, 0.012))
    kit_items.append(("Flourish_kulanewa", m))

    assert existing_names.issubset({nm for nm, _ in kit_items}), "Lost existing packaging nodes!"
    kit_path = OUT_TRADE_DIR / "cultural_packaging_kit.glb"
    kit_tris, kit_bytes, _ = TC.export_packaging_kit_glb(kit_path, kit_items, tile_lib)
    _assert_trade_glb_pbr(kit_path)
    print(f"  [OK] Updated {kit_path.name}: {len(kit_items)} root nodes ({kit_tris} tris, {kit_bytes / 1024.0:.1f} KB)")


# ==============================================================================
# PART 4: 9 PBR TRAILSIDE SETPIECES (`andaru_dzagh_kulanewa_trailside_kit.glb`)
# ==============================================================================

def build_trailside_setpieces(mats: Dict[str, PBRMatSpec]) -> None:
    print("\n=== [4/4] Building 9 PBR Trailside Setpieces (`andaru_dzagh_kulanewa_trailside_kit.glb`) ===")
    roots: List[SceneNodeSpec] = []

    # 1. AshNomad_NazcaBeetleWayCairn
    m = MultiMatMeshBuilder("an_cairn", mats)
    m.add_rock_boulder("an_basalt_throne", (0.72, 0.24, 0.64), base_y=0.0, seed=11)
    m.add_rock_boulder("an_basalt_throne", (0.50, 0.22, 0.46), base_y=0.36, seed=12)
    m.add_cylinder("an_ash_timber", 0.055, 0.042, 2.30, n_seg=8, center=(0.0, 1.45, 0.0))
    m.add_box("an_nazca_plaque", (0.64, 0.64, 0.05), center=(0.0, 1.78, 0.08))
    # Staghorn beetle carapace & mandible crest atop cairn
    m.add_sphere("an_chitin_amber", 0.26, center=(0.0, 2.58, 0.0), scale_xyz=(0.85, 0.55, 1.15))
    for sx in (-1.0, 1.0):
        m.add_polyline_taper("an_chitin_dark", [(sx * 0.12, 2.62, 0.22), (sx * 0.28, 2.86, 0.42), (sx * 0.14, 3.02, 0.48)], 0.036, 0.010, n_seg=8)
    roots.append(SceneNodeSpec("AshNomad_NazcaBeetleWayCairn", visual=m, children=[
        SceneNodeSpec("an_way_cairn-convcolonly", collider=build_convex_box_collider((1.35, 2.60, 1.25), y0=0.0)),
    ]))

    # 2. AshNomad_ChitinAshScreenCamp
    m = MultiMatMeshBuilder("an_camp", mats)
    m.add_box("an_basalt_throne", (2.40, 0.10, 1.90), center=(0.0, 0.05, 0.0))
    for ang_i, (px, pz, ry) in enumerate(((-0.78, -0.46, 0.35), (0.0, -0.64, 0.0), (0.78, -0.46, -0.35))):
        m.add_box("an_chitin_dark", (0.82, 1.48, 0.05), center=(px, 0.84, pz), rot=rot_y(ry))
        if ang_i == 1:
            m.add_box("an_nazca_plaque", (0.66, 0.86, 0.06), center=(px, 0.92, pz + 0.02), rot=rot_y(ry))
    m.add_cylinder("an_basalt_throne", 0.38, 0.34, 0.18, n_seg=12, center=(0.0, 0.18, 0.32))
    m.add_sphere("an_ember_bed", 0.22, center=(0.0, 0.28, 0.32), scale_xyz=(1.0, 0.35, 1.0))
    m.add_lathe("an_clay_carboy", [(0.0, 0.0), (0.14, 0.0), (0.18, 0.18), (0.09, 0.36), (0.0, 0.38)], n_seg=14, offset=(0.64, 0.10, 0.36))
    roots.append(SceneNodeSpec("AshNomad_ChitinAshScreenCamp", visual=m, children=[
        SceneNodeSpec("an_screen_camp-convcolonly", collider=build_convex_box_collider((2.32, 1.60, 1.80), y0=0.0)),
    ]))

    # 3. Andaru_GasGiantFumeShrine
    m = MultiMatMeshBuilder("and_shrine", mats)
    m.add_cylinder("an_basalt_throne", 0.96, 0.84, 0.28, n_seg=6, smooth=False, center=(0.0, 0.14, 0.0))
    m.add_cylinder("an_basalt_throne", 0.56, 0.42, 1.86, n_seg=6, smooth=False, center=(0.0, 1.21, 0.0))
    m.add_torus("an_electrum", 0.64, 0.036, n_maj=20, n_min=6, axis="z", offset=(0.0, 2.48, 0.0))
    m.add_sphere("an_sulfur_cryst", 0.26, center=(0.0, 2.48, 0.0))
    m.add_box("an_nazca_plaque", (0.52, 0.52, 0.05), center=(0.0, 1.18, 0.48))
    for k in range(3):
        a = k * TAU / 3.0 + 0.5
        m.add_crystal_prism("an_obsidian_core", (math.cos(a) * 0.68, 0.24, math.sin(a) * 0.68), (0.0, 1.0, 0.0), 0.11, 0.64, n_sides=6)
    roots.append(SceneNodeSpec("Andaru_GasGiantFumeShrine", visual=m, children=[
        SceneNodeSpec("and_fume_shrine-convcolonly", collider=build_convex_box_collider((1.85, 2.85, 1.85), y0=0.0)),
    ]))

    # 4. Dzagh_SkyBridgeDuelStela (0 white quartz, 0 gunpowder!)
    m = MultiMatMeshBuilder("dv_stela", mats)
    m.add_box("dv_basalt_ablaq", (1.48, 0.22, 1.08), center=(0.0, 0.11, 0.0))
    m.add_box("dv_tuff_apricot", (1.24, 0.22, 0.86), center=(0.0, 0.33, 0.0))
    m.add_box("dv_tuff_apricot", (0.86, 1.96, 0.28), center=(0.0, 1.42, 0.0))
    m.add_box("dv_khachkar_relief", (0.68, 1.48, 0.05), center=(0.0, 1.42, 0.15))
    m.add_lathe("dv_verdigris_cop", [(0.56, 0.0), (0.34, 0.28), (0.0, 0.48)], n_seg=12, smooth_radial=False, offset=(0.0, 2.40, 0.0))
    roots.append(SceneNodeSpec("Dzagh_SkyBridgeDuelStela", visual=m, children=[
        SceneNodeSpec("dv_duel_stela-convcolonly", collider=build_convex_box_collider((1.42, 2.85, 1.02), y0=0.0)),
    ]))

    # 5. Dzagh_AblaqNephriteCrossSpring (0 white quartz!)
    m = MultiMatMeshBuilder("dv_spring", mats)
    m.add_box("dv_basalt_ablaq", (1.96, 0.22, 1.64), center=(0.0, 0.11, 0.0))
    m.add_box("dv_tuff_apricot", (1.76, 0.42, 0.92), center=(0.0, 0.43, 0.26))
    m.add_box("dv_basalt_ablaq", (1.36, 1.56, 0.36), center=(0.0, 1.00, -0.44))
    m.add_box("dv_tuff_crimson", (1.44, 0.18, 0.44), center=(0.0, 1.86, -0.44))
    m.add_box("dv_khachkar_relief", (0.62, 0.62, 0.05), center=(0.0, 1.28, -0.25))
    m.add_tube_between("dv_tin_bronze", (0.0, 0.88, -0.26), (0.0, 0.82, 0.04), 0.036, 0.030, n_seg=10)
    m.add_box("dv_nephrite_jade", (1.42, 0.06, 0.62), center=(0.0, 0.62, 0.26))
    roots.append(SceneNodeSpec("Dzagh_AblaqNephriteCrossSpring", visual=m, children=[
        SceneNodeSpec("dv_cross_spring-convcolonly", collider=build_convex_box_collider((1.90, 1.96, 1.58), y0=0.0)),
    ]))

    # 6. Dzagh_KoshkiRopewayPost (0 white quartz!)
    m = MultiMatMeshBuilder("dv_post", mats)
    m.add_cylinder("dv_basalt_ablaq", 0.78, 0.58, 1.48, n_seg=4, smooth=False, center=(0.0, 0.74, 0.0), rot=rot_y(math.pi * 0.25))
    m.add_cylinder("dv_tuff_apricot", 0.58, 0.46, 1.24, n_seg=4, smooth=False, center=(0.0, 2.10, 0.0), rot=rot_y(math.pi * 0.25))
    m.add_lathe("dv_basalt_ablaq", [(0.56, 0.0), (0.0, 0.42)], n_seg=4, smooth_radial=False, offset=(0.0, 2.72, 0.0), rot=rot_y(math.pi * 0.25))
    m.add_box("dv_cypress_red", (0.16, 0.16, 1.46), center=(0.0, 2.48, 0.52))
    m.add_cylinder("dv_tin_bronze", 0.20, 0.20, 0.07, n_seg=16, axis="x", center=(0.0, 2.34, 1.12))
    m.add_cylinder("dv_wicker_basket", 0.22, 0.26, 0.36, n_seg=12, center=(0.0, 1.48, 1.12))
    m.add_tube_between("an_hemp_cord", (0.0, 2.34, 1.12), (0.0, 1.66, 1.12), 0.016, 0.016, n_seg=6)
    roots.append(SceneNodeSpec("Dzagh_KoshkiRopewayPost", visual=m, children=[
        SceneNodeSpec("dv_ropeway_post-convcolonly", collider=build_convex_box_collider((1.20, 3.10, 1.90), y0=0.0, cz=0.35)),
    ]))

    # 7. Kulanewa_KarumAmpalaBoundaryStone
    m = MultiMatMeshBuilder("kl_stone", mats)
    m.add_box("kl_limestone", (1.36, 0.24, 1.06), center=(0.0, 0.12, 0.0))
    m.add_box("kl_lapis_glaze", (1.12, 0.20, 0.84), center=(0.0, 0.34, 0.0))
    m.add_box("kl_limestone", (0.84, 1.72, 0.34), center=(0.0, 1.30, 0.0))
    m.add_box("kl_ampala_dial", (0.68, 1.24, 0.05), center=(0.0, 1.30, 0.18))
    m.add_box("kl_paktong", (0.94, 0.12, 0.44), center=(0.0, 2.22, 0.0))
    m.add_sphere("kl_amber_gold", 0.11, center=(0.0, 2.38, 0.0))
    roots.append(SceneNodeSpec("Kulanewa_KarumAmpalaBoundaryStone", visual=m, children=[
        SceneNodeSpec("kl_boundary_stone-convcolonly", collider=build_convex_box_collider((1.32, 2.48, 1.02), y0=0.0)),
    ]))

    # 8. Kulanewa_IkkiUncrownedBellPost (0 royal crowns!)
    m = MultiMatMeshBuilder("kl_bellpost", mats)
    m.add_box("kl_limestone", (1.64, 0.22, 1.16), center=(0.0, 0.11, 0.0))
    for sx in (-0.54, 0.54):
        m.add_box("kl_bog_oak", (0.16, 2.56, 0.16), center=(sx, 1.50, 0.0))
    m.add_box("kl_bog_oak", (1.46, 0.18, 0.24), center=(0.0, 2.74, 0.0))
    m.add_lathe("kl_paktong", [(0.86, 0.0), (0.0, 0.34)], n_seg=4, smooth_radial=False, offset=(0.0, 2.83, 0.0), rot=rot_y(math.pi * 0.25))
    # Flat-sheared crownless valge-vask Uncrowned Bell!
    m.add_lathe("kl_valgevask", [(0.30, 0.0), (0.20, 0.32), (0.17, 0.52), (0.0, 0.52)], n_seg=18, offset=(0.0, 2.08, 0.0))
    m.add_sphere("kl_amber_gold", 0.05, center=(0.0, 2.04, 0.0))
    roots.append(SceneNodeSpec("Kulanewa_IkkiUncrownedBellPost", visual=m, children=[
        SceneNodeSpec("kl_bell_post-convcolonly", collider=build_convex_box_collider((1.58, 3.12, 1.12), y0=0.0)),
    ]))

    # 9. Kulanewa_SuudmeGlazedTidePylon
    m = MultiMatMeshBuilder("kl_pylon", mats)
    m.add_cylinder("kl_limestone", 0.92, 0.82, 0.30, n_seg=8, smooth=False, center=(0.0, 0.15, 0.0))
    m.add_cylinder("kl_lapis_glaze", 0.68, 0.46, 2.46, n_seg=8, smooth=False, center=(0.0, 1.53, 0.0))
    for hy, hr in ((0.88, 0.63), (1.56, 0.57), (2.24, 0.51)):
        m.add_torus("kl_paktong", hr, 0.030, n_maj=8, n_min=6, offset=(0.0, hy, 0.0))
    m.add_box("kl_ampala_dial", (0.50, 0.50, 0.05), center=(0.0, 1.56, 0.56))
    m.add_cylinder("kl_turq_glaze", 0.54, 0.44, 0.42, n_seg=8, smooth=False, center=(0.0, 2.97, 0.0))
    m.add_sphere("kl_amber_gold", 0.22, center=(0.0, 3.36, 0.0))
    roots.append(SceneNodeSpec("Kulanewa_SuudmeGlazedTidePylon", visual=m, children=[
        SceneNodeSpec("kl_tide_pylon-convcolonly", collider=build_convex_box_collider((1.76, 3.55, 1.76), y0=0.0)),
    ]))

    OUT_TRAILSIDE_GLB.parent.mkdir(parents=True, exist_ok=True)
    tris, nbytes, stats = export_pbr_setpieces_glb(
        OUT_TRAILSIDE_GLB, "AndaruDzaghKulanewaTrailsideKit", roots, mats,
        "build_andaru_dzagh_kulanewa_fauna_cargo.py#trailside",
    )
    assert_glb_100pct_pbr(OUT_TRAILSIDE_GLB)
    for rname, rtris, bmin, bmax in stats:
        sp = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-4, f"{rname}: min_y={bmin[1]}"
        print(f"  [TRAIL] {rname:<36} | {rtris:4d} tris | {sp[0]:.2f}x{sp[2]:.2f}x{sp[1]:.2f} m | min_y={bmin[1]:+.4f}")
    print(f"  [OK] Exported {OUT_TRAILSIDE_GLB.name} ({nbytes / 1024.0:.1f} KB, {tris} total tris)")


def main() -> None:
    st_mats = build_station_materials()
    build_all_fauna()
    build_kulanewa_watercraft(st_mats)
    build_trade_cargo_and_emblems()
    build_trailside_setpieces(st_mats)
    print("\n[ALL DONE] Rigged Fauna, Kulanewa Watercraft, 6 Trade Cargo + Packaging Kit & 9 Trailside Setpieces verified!")


if __name__ == "__main__":
    main()
