#!/usr/bin/env python3
"""
godot/tools/build_eternian_fauna_mechs_fleet.py
Deterministic 100%-3-Map-1K-PBR Procedural & Imported Builder for Subagent E6:

  1. 7 Rigged Endemic Farside & Battered Isle Fauna (`godot/data/vehicles/farside_battered_fauna_rigged.glb`):
     - `farside_lung_octopus` (1.0 m terrestrial air-breathing 8-arm kelp hunter — mottled wineweed-crimson & slate
       wet bulbous mantle, breathing siphon, 8 curled multi-jointed suckered tentacles `Arm0..7_Base/Mid/Tip`,
       gleaming horizontal-bar cephalopod `rough = 0.04` 3D golden-bronze eyes, procedural 8-arm crawl/idle/strike)
     - `farside_kelp_goat` (Imported from `kits/fauna/models/goat.json` @ `sc=0.86` w/ shaggy salt-crusted
       kelp-green/slate wool & swept coastal horns, gleaming horizontal-pupil 3D golden caprid eyes at outer cheek
       `(0.086, 1.24, 0.68)` / `(-0.093, 1.24, 0.65)` `radius=0.022`, `HitchSocket`, `Slot_Tack_KelpPannier`,
       `Slot_Tack_EternianStateConvoy` w/ 72-sign plaque & closed-eye medallion, & `Slot_Tack_HayrantPassPack`)
     - `farside_mudfish` (1.35 m amphibious pectoral-walking strand mudskipper — glistening olive-ochre &
       turquoise-spotted skin, muscular walking pectoral fins, tall dorsal fin-sail, twin dorsal turret-mounted
       `rough = 0.04` 3D glossy periscope eyes)
     - `farside_strand_whelk` (1.40 m giant calcified ribbed spiral-conch intertidal gastropod — whorled coral-pink
       & corallime shell, wet muscular foot, twin tentacle eye-stalks tipped w/ `rough = 0.04` 3D glossy ocelli)
     - `farside_sea_hare` (1.25 m iridescent wineweed-plum & bioluminescent-gold Aplysia littoral sea-hare —
       undulating swimming/crawling parapodia frills, paired rabbit-ear rhinophores, gleaming 3D ocelli)
     - `battered_sound_seal` (2.15 m sleek mottled storm-grey & dark-spotted Bè-tõ-pò pinniped — streamlined
       blubber body, front/rear flippers, snout vibrissae whiskers, soulful wet `rough = 0.04` 3D dark-obsidian
       eyes w/ white catchlight)
     - `battered_stack_petrel` (1.45 m wingspan pelagic basalt-stack seabird — dark slate-indigo wings, white
       breast, hooked tube-nose bill, 3D glossy amber-dark eyes, `fly_flap` / `glide` / `perch_idle` / `dive_strike`)

  2. 5 Rigged Skinned Ancient Keeper Walkers (`godot/data/vehicles/ancient_keeper_walkers_rigged.glb`):
     - `anc_watcher` (digitigrade reconnaissance biped w/ articulated sensor-head & twin `#6ff2ff` ocular lenses)
     - `anc_trooper` (armored bipedal Keeper sentinel w/ rotary pulse-arm & shield-vane)
     - `anc_tripod` (5.2 m towering 3-legged valley interdiction strider w/ underslung emitter & triple cyan optics)
     - `anc_lifter` (heavy 4-limbed industrial gantry/salvage loader walker w/ hydraulic claws + `Slot_Tack_YusarSalvageRig`)
     - `anc_mender` (multi-limbed spider-like 6-legged maintenance & conduit-welder automaton w/ precision arc-arms)

  3. 4 Watercraft + 1 Salvage Crawler (`godot/data/vehicles/eternia_valley_fleet.glb`):
     - `et_canal_barge` (20.0 x 4.4 m Jìng-Hǎi flat-bottomed canal barge — State Black & celadon cabin,
       closed-eye bow medallion, 72-sign `office:boat` porcelain plaque & State sail)
     - `farport_overseas_trader_hull` (alien non-Kratorian pelagic vessel anchored off ma-gè — curved rib-like
       sea-ivory spars, iridescent nacre-scale hull strakes, twin oiled-kelp fan-sails)
     - `bp_blockade_lugger` (weather-beaten Bè-tõ-pò cliff-hoist blockade runner — open-eyed driftwood figurehead,
       Latin nameboards, hoist-ring shackles on keel/deck, patched indigo lug-sails)
     - `bp_delta_skiff` (nimble Battered Sound seal-hunter & smuggling skiff)
     - `yusar_sixwheel_salvage_crawler` (6-wheeled articulated Carcosa Faraday-caged ruin crawler w/ HV capacitor
       bank & winch boom)
"""

from __future__ import annotations

import io
import math
import os
import sys
from pathlib import Path
from typing import Callable, Dict, List, Optional, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageDraw, ImageFont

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
from _eternian_script_svg import draw_closed_eye_medallion_pil, draw_eternian_board_pil
import build_cluster3_beast_rider_mounts as BR

OUT_FAUNA_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "farside_battered_fauna_rigged.glb"
OUT_MECHS_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "ancient_keeper_walkers_rigged.glb"
OUT_FLEET_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "eternia_valley_fleet.glb"


# ==============================================================================
# Helper: Latin Letter Stencil / Carve Painter (ONLY for Bè-tõ-pò Heirs & Yusar Carcosa!)
# ==============================================================================

def _draw_latin_banner_pil(
    dr: ImageDraw.ImageDraw,
    dh: Optional[ImageDraw.ImageDraw],
    text: str,
    box: Tuple[int, int, int, int],
    ink_rgb: Tuple[int, int, int],
    h_val: int = 210,
) -> None:
    """Draws bold weathered Roman/Latin capitals (canonical Heir / Battered Isle & Yusar Carcosa script!)."""
    x0, y0, x1, y1 = box
    bh = max(14, y1 - y0)
    font = None
    for cand in ("C:/Windows/Fonts/georgia.ttf", "C:/Windows/Fonts/arialbd.ttf", "C:/Windows/Fonts/consolab.ttf"):
        if os.path.exists(cand):
            try:
                font = ImageFont.truetype(cand, size=max(12, int(bh * 0.68)))
                break
            except Exception:
                pass
    if font is None:
        font = ImageFont.load_default()
    bbox = dr.textbbox((0, 0), text, font=font)
    tw_px = max(1, bbox[2] - bbox[0])
    th_px = max(1, bbox[3] - bbox[1])
    tx = x0 + 0.5 * ((x1 - x0) - tw_px) - bbox[0]
    ty = y0 + 0.5 * ((y1 - y0) - th_px) - bbox[1]
    dr.text((tx, ty), text, fill=ink_rgb, font=font)
    if dh is not None:
        dh.text((tx, ty), text, fill=h_val, font=font)


def _paint_obsidian_seal_eye(tw: int, th: int) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Soulful wet `rough = 0.04` 3D dark-obsidian pinniped eye w/ rich dark-umber limbus & dual white corneal catchlights."""
    yy = np.broadcast_to(np.linspace(-1.0, 1.0, th)[:, None], (th, tw))
    xx = np.broadcast_to(np.linspace(-1.0, 1.0, tw)[None, :], (th, tw))
    rr = np.sqrt(xx * xx + yy * yy)
    alb = np.zeros((th, tw, 3), dtype=np.float64)
    # Dark wet rim -> warm deep espresso iris -> large glossy obsidian pupil -> crisp dual sea-sky catchlights
    rim = np.array([0.14, 0.13, 0.15])[None, None, :]
    iris = np.array([0.18, 0.11, 0.08])[None, None, :] * (0.85 + 0.30 * np.clip(1.0 - np.abs(rr - 0.58) * 3.5, 0.0, 1.0))[:, :, None]
    pupil = np.array([0.025, 0.028, 0.038])[None, None, :]
    w_iris = 1.0 - BR.smoothstep(0.74, 0.86, rr)
    w_pup = 1.0 - BR.smoothstep(0.46, 0.56, rr)
    alb = rim * (1.0 - w_iris)[:, :, None] + iris * w_iris[:, :, None]
    alb = alb * (1.0 - w_pup)[:, :, None] + pupil * w_pup[:, :, None]
    # Primary & secondary sky catchlights
    c1 = np.exp(-(((xx + 0.24) / 0.14) ** 2 + ((yy + 0.26) / 0.11) ** 2))
    c2 = np.exp(-(((xx - 0.22) / 0.07) ** 2 + ((yy - 0.20) / 0.06) ** 2))
    catch = np.clip(c1 + 0.65 * c2, 0.0, 1.0)
    alb = alb * (1.0 - catch)[:, :, None] + np.array([0.98, 0.99, 1.00])[None, None, :] * catch[:, :, None]
    hgt = 0.5 + 0.18 * np.clip(1.0 - rr, 0.0, 1.0)
    rgh = np.full((th, tw), 0.04, dtype=np.float64)
    return alb, hgt, rgh


# ==============================================================================
# PART 1: 7 RIGGED FARSIDE & BATTERED ISLE FAUNA (`farside_battered_fauna_rigged.glb`)
# ==============================================================================

FARSIDE_FAUNA_TILES: Dict[str, Tuple[float, float, float, float]] = {
    "eye_ceph_bronze":           (0.00, 0.00, 0.25, 0.25),
    "eye_caprid_gold":           (0.25, 0.00, 0.50, 0.25),
    "eye_seal_obsidian":         (0.50, 0.00, 0.75, 0.25),
    "eye_amber_ocelli":          (0.75, 0.00, 1.00, 0.25),
    "octopus_mantle_skin":       (0.00, 0.25, 0.25, 0.50),
    "mudfish_skin_fin":          (0.25, 0.25, 0.50, 0.50),
    "whelk_shell_foot":          (0.50, 0.25, 0.75, 0.50),
    "seahare_plum_gold":         (0.75, 0.25, 1.00, 0.50),
    "seal_storm_blubber":        (0.00, 0.50, 0.25, 0.75),
    "petrel_plumage_bill":       (0.25, 0.50, 0.50, 0.75),
    "kelp_goat_wool_horn":       (0.50, 0.50, 0.75, 0.75),
    "tack_kelp_wicker":          (0.75, 0.50, 1.00, 0.75),
    "tack_etn_porcelain_plaque": (0.00, 0.75, 0.25, 1.00),
    "tack_etn_state_banner":     (0.25, 0.75, 0.50, 1.00),
    "tack_hayrant_pack":         (0.50, 0.75, 0.75, 1.00),
    "tack_celadon_bronze":       (0.75, 0.75, 1.00, 1.00),
}
map_fauna_uv = BR.make_uv_mapper(FARSIDE_FAUNA_TILES, pad=0.008)


def build_farside_fauna_atlas() -> Tuple[bytes, bytes, bytes]:
    """Synthesizes a 1024x1024 3-map PBR atlas with:
       - Strictly `rough = 0.04` 3D glossy gaze eye tiles across Row 0
       - Fine 64/78-freq pebble, wet-skin & coastal-fur micro-relief (NEVER coarse 24-wave corduroy!)
       - Canonical 72-sign Eternian script (`draw_eternian_board_pil`) & closed-eye medallion on State convoy tack.
    """
    S = 1024
    tw = th = 256
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.58, dtype=np.float64)
    metal = np.zeros((S, S), dtype=np.float64)
    ao = np.ones((S, S), dtype=np.float64)

    yy = np.broadcast_to(np.linspace(0.0, 1.0, th)[:, None], (th, tw))
    xx = np.broadcast_to(np.linspace(0.0, 1.0, tw)[None, :], (th, tw))
    f_a = BR._fbm(th, tw, [(18, 18, 0.55), (46, 46, 0.45)], 9101)
    f_b = BR._fbm(th, tw, [(24, 58, 0.50), (56, 116, 0.50)], 9102)
    f_mottle = BR._fbm(th, tw, [(7, 7, 0.60), (15, 15, 0.40)], 9103)

    # Fine 64-freq dermal pebble papillae & 78-freq coastal fur/fleece micro-grain (ZERO 24-wave corduroy!)
    pebble_64 = 0.5 + 0.5 * np.cos(xx * TAU * 64.0 + 2.4 * f_a) * np.cos(yy * TAU * 64.0 - 2.4 * f_b)
    fur_78 = 0.5 + 0.5 * np.sin(xx * TAU * 78.0 + 3.1 * f_b) * np.cos(yy * TAU * 58.0 + 2.0 * f_a)

    def put(col: int, row: int, alb, hgt, rgh, met=None, tile_ao=None):
        y0, x0 = row * th, col * tw
        albedo[y0:y0 + th, x0:x0 + tw] = np.clip(alb, 0.01, 0.99)
        height[y0:y0 + th, x0:x0 + tw] = hgt
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh, 0.04, 0.99)
        if met is not None:
            metal[y0:y0 + th, x0:x0 + tw] = np.clip(met, 0.0, 1.0)
        if tile_ao is not None:
            ao[y0:y0 + th, x0:x0 + tw] = np.clip(tile_ao, 0.45, 1.0)

    # Row 0: Four `rough = 0.04` 3D glossy gaze eye tiles!
    # (0,0) eye_ceph_bronze: Horizontal-bar cephalopod golden-bronze eye
    ea0, eh0, _ = BR._paint_vivid_eye_tile(tw, th, (0.94, 0.68, 0.22), (0.58, 0.32, 0.08), (0.34, 0.14, 0.16), "horiz")
    put(0, 0, ea0, eh0, np.full((th, tw), 0.04))
    # (1,0) eye_caprid_gold: Horizontal-pupil golden caprid eye
    ea1, eh1, _ = BR._paint_vivid_eye_tile(tw, th, (0.98, 0.78, 0.18), (0.72, 0.44, 0.08), (0.92, 0.88, 0.78), "horiz")
    put(1, 0, ea1, eh1, np.full((th, tw), 0.04))
    # (2,0) eye_seal_obsidian: Wet dark-obsidian seal eye w/ bright white catchlight
    ea2, eh2, er2 = _paint_obsidian_seal_eye(tw, th)
    put(2, 0, ea2, eh2, er2)
    # (3,0) eye_amber_ocelli: Glossy amber-dark seabird & littoral ocelli eye
    ea3, eh3, _ = BR._paint_vivid_eye_tile(tw, th, (0.88, 0.54, 0.12), (0.42, 0.18, 0.05), (0.18, 0.15, 0.14), "round")
    put(3, 0, ea3, eh3, np.full((th, tw), 0.04))

    # (0,1) octopus_mantle_skin: Mottled wineweed-crimson (`#7c1d32`) & coastal slate (`#313a46`) wet skin + pale rose suckers (0.72..1.0)
    w_suck = BR.smoothstep(0.70, 0.75, yy)
    mot_w = BR.smoothstep(0.36, 0.64, f_mottle)
    oct_crim = np.array([0.49, 0.12, 0.20])[None, None, :] * (0.84 + 0.28 * pebble_64[:, :, None])
    oct_slat = np.array([0.20, 0.24, 0.30])[None, None, :] * (0.84 + 0.26 * pebble_64[:, :, None])
    oct_skin = oct_crim * (1.0 - 0.62 * mot_w[:, :, None]) + oct_slat * (0.62 * mot_w[:, :, None])
    oct_suck = np.array([0.82, 0.64, 0.62])[None, None, :] * (0.88 + 0.16 * pebble_64[:, :, None])
    put(0, 1, oct_skin * (1.0 - w_suck)[:, :, None] + oct_suck * w_suck[:, :, None],
        0.26 * pebble_64 * (1.0 - w_suck) + 0.18 * fur_78 * w_suck,
        0.18 * (1.0 - w_suck) + 0.26 * w_suck, tile_ao=0.88 + 0.12 * pebble_64)

    # (1,1) mudfish_skin_fin: Glistening olive-ochre + glowing turquoise spots (0..0.64) + rayed dorsal fin-sail (0.64..1.0)
    w_fin = BR.smoothstep(0.62, 0.67, yy)
    sp_grid = np.cos(xx * TAU * 11.0 + 1.8 * f_a) * np.cos(yy * TAU * 11.0 - 1.8 * f_b)
    turq_spots = BR.smoothstep(0.56, 0.74, sp_grid)
    mf_olive = np.array([0.42, 0.41, 0.20])[None, None, :] * (0.82 + 0.26 * pebble_64[:, :, None])
    mf_ochre = np.array([0.62, 0.54, 0.28])[None, None, :] * (0.86 + 0.20 * pebble_64[:, :, None])
    mf_skin = mf_olive * (0.45 + 0.55 * (1.0 - yy[:, :, None])) + mf_ochre * (0.55 * yy[:, :, None])
    mf_turq = np.array([0.16, 0.74, 0.72])[None, None, :] * (0.90 + 0.14 * pebble_64[:, :, None])
    mf_skin = mf_skin * (1.0 - 0.78 * turq_spots[:, :, None]) + mf_turq * (0.78 * turq_spots[:, :, None])
    rays = 0.5 + 0.5 * np.sin(xx * TAU * 32.0 + 0.5 * f_a)
    mf_sail = (
        np.array([0.28, 0.38, 0.24])[None, None, :] * (0.65 + 0.35 * rays[:, :, None])
        + np.array([0.18, 0.68, 0.66])[None, None, :] * (0.35 * turq_spots[:, :, None])
    )
    put(1, 1, mf_skin * (1.0 - w_fin)[:, :, None] + mf_sail * w_fin[:, :, None],
        0.22 * pebble_64 * (1.0 - w_fin) + 0.32 * rays * w_fin,
        0.16 * (1.0 - w_fin) + 0.28 * w_fin, tile_ao=0.90 + 0.10 * pebble_64)

    # (2,1) whelk_shell_foot: Calcified ribbed coral-pink & corallime shell (0..0.64) + wet ochre-plum gastropod foot (0.64..1.0)
    w_foot = BR.smoothstep(0.62, 0.67, yy)
    ribs_fine = 0.5 + 0.5 * np.sin(xx * TAU * 48.0 + 1.2 * f_a)
    wh_lime = np.array([0.70, 0.66, 0.56])[None, None, :] * (0.82 + 0.24 * ribs_fine[:, :, None])
    wh_coral = np.array([0.74, 0.32, 0.26])[None, None, :] * (0.84 + 0.22 * pebble_64[:, :, None])
    wh_band = BR.smoothstep(0.28, 0.68, np.sin(yy * TAU * 6.0 + 1.4 * f_mottle))
    wh_shell = wh_lime * (1.0 - 0.72 * wh_band[:, :, None]) + wh_coral * (0.72 * wh_band[:, :, None])
    wh_ft = np.array([0.52, 0.36, 0.30])[None, None, :] * (0.80 + 0.30 * pebble_64[:, :, None])
    put(2, 1, wh_shell * (1.0 - w_foot)[:, :, None] + wh_ft * w_foot[:, :, None],
        (0.36 * ribs_fine + 0.16 * pebble_64) * (1.0 - w_foot) + 0.26 * pebble_64 * w_foot,
        0.54 * (1.0 - w_foot) + 0.18 * w_foot, tile_ao=0.84 + 0.16 * ribs_fine)

    # (3,1) seahare_plum_gold: Iridescent wineweed-plum Aplysia skin w/ bioluminescent-gold ocellar rings & frill rim!
    im_sh = Image.new("RGB", (tw, th), (74, 26, 68))
    dsh = ImageDraw.Draw(im_sh)
    rng_sh = np.random.default_rng(9109)
    for _ in range(26):
        cx_s = float(rng_sh.uniform(18, tw - 18))
        cy_s = float(rng_sh.uniform(18, th - 36))
        rr_s = float(rng_sh.uniform(8, 19))
        dsh.ellipse([cx_s - rr_s, cy_s - rr_s, cx_s + rr_s, cy_s + rr_s], outline=(246, 198, 58), width=3)
        dsh.ellipse([cx_s - rr_s * 0.45, cy_s - rr_s * 0.45, cx_s + rr_s * 0.45, cy_s + rr_s * 0.45], fill=(38, 14, 42))
    # Golden bioluminescent parapodia margin band along bottom (`0.84..1.0`)
    dsh.rectangle([0, int(th * 0.85), tw, th], fill=(238, 186, 52))
    dsh.rectangle([0, int(th * 0.81), tw, int(th * 0.85)], fill=(128, 42, 96))
    sh_arr = (np.asarray(im_sh, dtype=np.float64) / 255.0) * (0.86 + 0.24 * pebble_64[:, :, None])
    put(3, 1, sh_arr, 0.22 * pebble_64, 0.18, met=0.08, tile_ao=0.90 + 0.10 * pebble_64)

    # (0,2) seal_storm_blubber: Sleek mottled storm-grey (`#5e6770`) & dark-spotted pinniped coat + silver belly (0.68..1.0)
    w_sbel = BR.smoothstep(0.66, 0.74, yy)
    seal_spots = BR.smoothstep(0.58, 0.72, np.cos(xx * TAU * 9.0 + 2.2 * f_a) * np.cos(yy * TAU * 9.0 - 2.0 * f_b))
    sl_top = np.array([0.37, 0.41, 0.45])[None, None, :] * (0.86 + 0.20 * fur_78[:, :, None])
    sl_drk = np.array([0.14, 0.16, 0.20])[None, None, :] * (0.86 + 0.18 * fur_78[:, :, None])
    sl_coat = sl_top * (1.0 - 0.76 * seal_spots[:, :, None]) + sl_drk * (0.76 * seal_spots[:, :, None])
    sl_bel = np.array([0.68, 0.71, 0.73])[None, None, :] * (0.90 + 0.14 * fur_78[:, :, None])
    put(0, 2, sl_coat * (1.0 - w_sbel)[:, :, None] + sl_bel * w_sbel[:, :, None],
        0.16 * fur_78 + 0.08 * pebble_64, 0.22 + 0.08 * w_sbel)

    # (1,2) petrel_plumage_bill: Dark slate-indigo pelagic wings (0..0.52), seafoam-white breast (0.52..0.78), dark hooked bill (0.78..1.0)
    w_pbrs = BR.smoothstep(0.50, 0.55, yy) * (1.0 - BR.smoothstep(0.76, 0.81, yy))
    w_pbil = BR.smoothstep(0.77, 0.82, yy)
    w_pwng = np.clip(1.0 - w_pbrs - w_pbil, 0.0, 1.0)
    c_pwng = np.array([0.16, 0.19, 0.26])[None, None, :] * (0.84 + 0.24 * fur_78[:, :, None])
    c_pbrs = np.array([0.91, 0.92, 0.90])[None, None, :] * (0.90 + 0.14 * fur_78[:, :, None])
    c_pbil = np.array([0.13, 0.13, 0.15])[None, None, :] * (0.86 + 0.20 * pebble_64[:, :, None])
    put(1, 2, c_pwng * w_pwng[:, :, None] + c_pbrs * w_pbrs[:, :, None] + c_pbil * w_pbil[:, :, None],
        0.24 * fur_78 * (1.0 - w_pbil) + 0.18 * pebble_64 * w_pbil,
        0.54 * (1.0 - w_pbil) + 0.30 * w_pbil)

    # (2,2) kelp_goat_wool_horn: Shaggy salt-crusted kelp-green/slate wool (0..0.64) + ridged coastal caprid horn (0.64..1.0)
    w_ghrn = BR.smoothstep(0.62, 0.67, yy)
    salt_crust = BR.smoothstep(0.58, 0.78, f_mottle)
    gt_kelp = np.array([0.25, 0.36, 0.27])[None, None, :] * (0.82 + 0.28 * fur_78[:, :, None])
    gt_slat = np.array([0.30, 0.35, 0.38])[None, None, :] * (0.84 + 0.24 * fur_78[:, :, None])
    gt_wool = 0.55 * gt_kelp + 0.45 * gt_slat
    gt_wool = gt_wool * (1.0 - 0.35 * salt_crust[:, :, None]) + np.array([0.76, 0.78, 0.74])[None, None, :] * (0.35 * salt_crust[:, :, None])
    hrn_rings = 0.5 + 0.5 * np.sin(yy * TAU * 44.0 + 0.8 * f_a)
    gt_horn = np.array([0.24, 0.23, 0.20])[None, None, :] * (0.80 + 0.30 * hrn_rings[:, :, None])
    put(2, 2, gt_wool * (1.0 - w_ghrn)[:, :, None] + gt_horn * w_ghrn[:, :, None],
        0.34 * fur_78 * (1.0 - w_ghrn) + 0.36 * hrn_rings * w_ghrn,
        0.78 * (1.0 - w_ghrn) + 0.40 * w_ghrn)

    # (3,2) tack_kelp_wicker: Plaited oiled-kelp & driftwood Farside coastal pannier wicker
    lib_rat = BR._load_lib_rgb("straw.rattan.weave", tw, th)
    plait_64 = 0.5 + 0.5 * np.sin(xx * TAU * 32.0) * np.cos(yy * TAU * 32.0)
    wk_col = np.array([0.34, 0.36, 0.22])[None, None, :] * (0.80 + 0.32 * plait_64[:, :, None])
    if lib_rat is not None:
        wk_col = 0.62 * wk_col + 0.38 * (lib_rat * np.array([0.75, 0.85, 0.65])[None, None, :])
    put(3, 2, wk_col, 0.38 * plait_64 + 0.12 * fur_78, 0.58)

    # (0,3) tack_etn_porcelain_plaque: Lux white porcelain (`#f2efe8`) w/ vermilion-framed 72-sign `office:coin` registry!
    im_pq = Image.new("RGB", (tw, th), (242, 239, 232))
    im_pqh = Image.new("L", (tw, th), 128)
    dpq = ImageDraw.Draw(im_pq)
    dpqh = ImageDraw.Draw(im_pqh)
    dpq.rectangle([8, 8, tw - 8, th - 8], outline=(125, 168, 139), width=8)
    dpq.rectangle([18, 18, tw - 18, th - 18], outline=(184, 41, 30), width=4)
    draw_eternian_board_pil(dpq, dpqh, ["office:coin", "grain", "#18"], (26, 30, tw - 26, 138), direction="h", scheme="office", h_val=215)
    draw_eternian_board_pil(dpq, dpqh, ["loop", "paper", "~wòke"], (26, 142, tw - 26, 228), direction="h", scheme="office", h_val=210)
    pq_arr = np.asarray(im_pq, dtype=np.float64) / 255.0
    pqh_arr = np.asarray(im_pqh, dtype=np.float64) / 255.0
    put(0, 3, pq_arr, 0.28 * pqh_arr + 0.04 * pebble_64, 0.20)

    # (1,3) tack_etn_state_banner: State Black (`#141416`) & celadon border + closed-eye medallion + 0%-RED gold 72-sign motto!
    im_sb = Image.new("RGB", (tw, th), (22, 24, 26))
    im_sbh = Image.new("L", (tw, th), 112)
    dsb = ImageDraw.Draw(im_sb)
    dsbh = ImageDraw.Draw(im_sbh)
    dsb.rectangle([6, 6, tw - 6, th - 6], outline=(125, 168, 139), width=10)
    dsb.rectangle([20, 20, tw - 20, th - 20], outline=(223, 176, 56), width=4)
    draw_closed_eye_medallion_pil(dsb, dsbh, tw * 0.5, 86.0, 48.0)
    draw_eternian_board_pil(dsb, dsbh, ["!gold", "loop", "paper", "road"], (24, 152, tw - 24, 232),
                            direction="h", scheme="garment_white", h_val=215)
    sb_arr = (np.asarray(im_sb, dtype=np.float64) / 255.0) * (0.92 + 0.12 * fur_78[:, :, None])
    sbh_arr = np.asarray(im_sbh, dtype=np.float64) / 255.0
    put(1, 3, sb_arr, 0.30 * sbh_arr + 0.10 * fur_78, 0.44)

    # (2,3) tack_hayrant_pack: Hayrant *attush* elm-bark geometric pack cloth & larch frame + sã-ma coda marks (`~utari`)
    im_hp = Image.new("RGB", (tw, th), (196, 176, 142))
    im_hph = Image.new("L", (tw, th), 118)
    dhp = ImageDraw.Draw(im_hp)
    dhph = ImageDraw.Draw(im_hph)
    dhp.rectangle([0, 0, tw, 44], fill=(34, 52, 78))
    dhp.rectangle([0, th - 44, tw, th], fill=(34, 52, 78))
    # Stepped indigo Ainu/Hayrant *moreunoka* geometric border brackets
    for x_step in range(16, tw - 24, 48):
        dhp.rectangle([x_step, 52, x_step + 32, 84], outline=(34, 52, 78), width=4)
        dhp.rectangle([x_step + 8, 60, x_step + 24, 76], outline=(168, 58, 42), width=3)
    draw_eternian_board_pil(dhp, dhph, ["mountain", "~utari"], (24, 102, tw - 24, 198), direction="h", scheme="office", h_val=205)
    hp_arr = (np.asarray(im_hp, dtype=np.float64) / 255.0) * (0.88 + 0.18 * fur_78[:, :, None])
    hph_arr = np.asarray(im_hph, dtype=np.float64) / 255.0
    put(2, 3, hp_arr, 0.28 * hph_arr + 0.18 * fur_78, 0.64)

    # (3,3) tack_celadon_bronze: Celadon ceramic glaze (0..0.52) + coastal bronze hardware (0.52..1.0)
    w_cbz = BR.smoothstep(0.50, 0.55, yy)
    c_cel = np.array([0.48, 0.66, 0.56])[None, None, :] * (0.90 + 0.14 * pebble_64[:, :, None])
    c_brz = np.array([0.74, 0.58, 0.28])[None, None, :] * (0.86 + 0.22 * fur_78[:, :, None])
    put(3, 3, c_cel * (1.0 - w_cbz)[:, :, None] + c_brz * w_cbz[:, :, None],
        0.12 * pebble_64 * (1.0 - w_cbz) + 0.24 * fur_78 * w_cbz,
        0.18 * (1.0 - w_cbz) + 0.28 * w_cbz, met=0.86 * w_cbz)

    nrm_rgb, orm_rgb = BR._height_to_normal_and_orm(height, rough, metal, ao=ao, strength=2.0)
    return BR._encode_jpg(albedo, 92), BR._encode_jpg(nrm_rgb, 91), BR._encode_jpg(orm_rgb, 91)


def _assert_eye_seated(species_nm: str, eye_ctr: np.ndarray, radius: float, ref_pts: np.ndarray) -> None:
    """Verifies that a 3D gaze eye sits anatomically in its socket (neither sunken inside nor floating in air!)."""
    dists = np.linalg.norm(ref_pts.astype(np.float64) - eye_ctr[None, :], axis=-1)
    min_d = float(dists.min())
    assert min_d <= radius * 1.45 + 0.015, f"{species_nm}: eye at {eye_ctr} is floating in air (min_d={min_d:.4f}, r={radius:.4f})!"


def build_farside_lung_octopus() -> Dict:
    """1. `farside_lung_octopus` — 1.0 m terrestrial air-breathing 8-arm kelp hunter."""
    arm_angles = [
        0.38, -0.38,     # Arm0, Arm1 (anterior hunting pair)
        1.12, -1.12,     # Arm2, Arm3 (anterolateral pair)
        1.98, -1.98,     # Arm4, Arm5 (posterolateral pair)
        2.72, -2.72,     # Arm6, Arm7 (posterior trailing pair)
    ]
    bones: List[Tuple[str, Optional[str], Tuple[float, float, float]]] = [
        ("Body",   None,   (0.00, 0.20,  0.04)),
        ("Mantle", "Body", (0.00, 0.34, -0.16)),
        ("Head",   "Body", (0.00, 0.25,  0.10)),
        ("Siphon", "Body", (0.11, 0.22,  0.05)),
    ]
    arm_curves: List[np.ndarray] = []
    for k, ang in enumerate(arm_angles):
        sx, sz = math.sin(ang), math.cos(ang)
        p_base = (sx * 0.14, 0.14, 0.06 + sz * 0.14)
        p_mid = (sx * 0.32, 0.05, 0.06 + sz * 0.32)
        # Curled distal tentacle tip resting along the strand
        curl_perp_x, curl_perp_z = math.cos(ang) * (1.0 if sx >= 0 else -1.0), -math.sin(ang) * (1.0 if sx >= 0 else -1.0)
        p_tip = (sx * 0.46 + 0.07 * curl_perp_x, 0.035, 0.06 + sz * 0.46 + 0.07 * curl_perp_z)
        bones.append((f"Arm{k}_Base", "Body", p_base))
        bones.append((f"Arm{k}_Mid",  f"Arm{k}_Base", p_mid))
        bones.append((f"Arm{k}_Tip",  f"Arm{k}_Mid",  p_tip))
        p_end = (sx * 0.49 + 0.13 * curl_perp_x, 0.075, 0.06 + sz * 0.49 + 0.13 * curl_perp_z)
        arm_curves.append(BR.catmull_rom([
            [sx * 0.09, 0.18, 0.06 + sz * 0.09, 0.058, 0.052],
            [p_base[0], p_base[1], p_base[2],   0.050, 0.045],
            [p_mid[0],  p_mid[1],  p_mid[2],    0.034, 0.030],
            [p_tip[0],  p_tip[1],  p_tip[2],    0.018, 0.016],
            [p_end[0],  p_end[1],  p_end[2],    0.006, 0.006],
        ], 20))

    bnames = [b[0] for b in bones]
    acc = BR.SkinnedBuilder(bnames, map_fauna_uv)

    # Bulbous air-breathing vascularized mantle sac + muscular head & interbrachial web skirt
    mantle_c = BR.catmull_rom([
        [0.0, 0.46, -0.44, 0.035, 0.032],
        [0.0, 0.45, -0.34, 0.155, 0.135],
        [0.0, 0.39, -0.18, 0.215, 0.180],
        [0.0, 0.30, -0.02, 0.165, 0.145],
        [0.0, 0.25,  0.10, 0.142, 0.118],
        [0.0, 0.20,  0.20, 0.105, 0.082],
    ], 34)
    acc.add_tube(
        mantle_c[:, :3], mantle_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Mantle", "Mantle", "Mantle", "Body", "Head", "Head"]),
        "octopus_mantle_skin", (0.02, 0.68), n_seg=24,
    )
    # Muscular breathing siphon funnel w/ flared valve rim on right-ventral mantle collar
    siph_c = BR.catmull_rom([
        [0.08, 0.24, -0.04, 0.046, 0.044],
        [0.13, 0.23,  0.05, 0.036, 0.036],
        [0.16, 0.22,  0.13, 0.028, 0.028],
    ], 10)
    acc.add_tube(siph_c[:, :3], siph_c[:, 3:5], "Siphon", "octopus_mantle_skin", (0.04, 0.68), n_seg=12)
    acc.add_torus((0.16, 0.22, 0.13), (0.25, -0.08, 0.96), 0.026, 0.008, "Siphon", "octopus_mantle_skin", (0.74, 0.96))

    # Dorsolateral ocular turrets on `Head` + gleaming horizontal-bar `rough = 0.04` 3D golden-bronze eyes!
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.105, 0.30, 0.10), (0.052, 0.048, 0.058), "Head", "octopus_mantle_skin", (0.06, 0.64), n_lat=8, n_lon=12)
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        ectr = acc.add_gaze_eye(
            s, (s * 0.125, 0.315, 0.115), 0.032, "Head",
            "eye_ceph_bronze", gaze_dir=(s * 0.80, 0.26, 0.54),
            eyelid_tile="octopus_mantle_skin", eyelid_sub=(0.08, 0.56), ref_pts=head_snap,
        )
        _assert_eye_seated("farside_lung_octopus", ectr, 0.032, head_snap)

    # 8 curled multi-jointed tentacles + twin alternating rows of fleshy rose-cream 3D suckers!
    for k, ac in enumerate(arm_curves):
        w_chain = ["Body", f"Arm{k}_Base", f"Arm{k}_Mid", f"Arm{k}_Tip", f"Arm{k}_Tip"]
        acc.add_tube(ac[:, :3], ac[:, 3:5], lambda u, wc=w_chain: BR.chain_w(u, wc),
                     "octopus_mantle_skin", (0.04, 0.68), n_seg=12)
        for si in range(2, 16, 3):
            u_s = si / 19.0
            c_pt = ac[si, :3]
            r_pt = float(ac[si, 4])
            tang = BR.normalize(ac[min(19, si + 1), :3] - ac[max(0, si - 1), :3])
            lat = BR.normalize(np.cross(np.array([0.0, 1.0, 0.0]), tang))
            w_s = BR.chain_w(u_s, w_chain)
            for side_s in (-1.0, 1.0):
                suck_p = c_pt + np.array([0.0, -0.78 * r_pt, 0.0]) + side_s * 0.42 * r_pt * lat
                sr = max(0.005, r_pt * 0.34)
                acc.add_ellipsoid(suck_p, (sr, sr * 0.58, sr), w_s, "octopus_mantle_skin", (0.74, 0.98), n_lat=4, n_lon=7)

    return BR.finalize_species_package(
        "farside_lung_octopus", "farside_octopus", bones, acc, None, {}, [],
        target_L=1.02, target_H=0.52,
        clips=["walk", "walk_cycle", "crawl", "run", "idle_breathe", "idle_graze", "attack_strike", "rear_roar"],
        flying=False, stride_mps=0.95, min_tris=3500, max_tris=15000,
    )


def build_farside_kelp_goat(reg: BR.MaterialRegistry) -> Dict:
    """2. `farside_kelp_goat` <- `kits/fauna/models/goat.json` @ `sc=0.86` w/ shaggy kelp-green/slate wool,
    swept coastal horns, outer-cheek `(0.086, 1.24, 0.68)` / `(-0.093, 1.24, 0.65)` `r=0.022` 3D golden caprid eyes,
    `HitchSocket`, `Slot_Tack_KelpPannier`, `Slot_Tack_EternianStateConvoy`, & `Slot_Tack_HayrantPassPack`!"""
    S = 0.86
    pkg, ppts, eye_acc = BR.load_json_fauna_rig(
        "farside_kelp_goat", "goat.json", None, S, reg, 0, map_fauna_uv,
        sockets_spec=[
            ("Socket_Rider", "torso", (0.00, 1.04, -0.10)),
            ("HitchSocket",  "torso", (0.00, 0.76, -0.78)),
        ],
        clips=BR.GROUND_CLIPS, flying=False, stride_mps=1.22,
        bake_perch_bind=True,
    )
    # Tint `Mat_farside_kelp_goat` subtly toward coastal kelp-green & salt-crusted slate wool while keeping baked AO/fur detail!
    mat_idx = reg.mat_key_map["Mat_farside_kelp_goat"]
    reg.materials[mat_idx]["pbrMetallicRoughness"]["baseColorFactor"] = [0.66, 0.78, 0.70, 1.0]

    h_pts = ppts["head"]
    # Exact anatomically verified outer-cheek 3D golden horizontal-pupil caprid eyes (`rough = 0.04`)!
    ectr_l = eye_acc.add_gaze_eye(
        1.0, (0.086, 1.24, 0.68), 0.022, "head",
        "eye_caprid_gold", gaze_dir=(0.86, 0.14, 0.49),
        eyelid_tile="kelp_goat_wool_horn", eyelid_sub=(0.06, 0.56), ref_pts=h_pts,
    )
    ectr_r = eye_acc.add_gaze_eye(
        -1.0, (-0.093, 1.24, 0.65), 0.022, "head",
        "eye_caprid_gold", gaze_dir=(-0.86, 0.14, 0.49),
        eyelid_tile="kelp_goat_wool_horn", eyelid_sub=(0.06, 0.56), ref_pts=h_pts,
    )
    _assert_eye_seated("farside_kelp_goat_L", ectr_l, 0.022, h_pts)
    _assert_eye_seated("farside_kelp_goat_R", ectr_r, 0.022, h_pts)

    # Swept ridged coastal horns + shaggy salt-crusted kelp-wool chest & beard locks on `head` / `torso`
    for s in (-1.0, 1.0):
        horn_c = BR.catmull_rom([
            [s * 0.048, 1.36, 0.58, 0.032, 0.028],
            [s * 0.105, 1.49, 0.46, 0.025, 0.022],
            [s * 0.165, 1.54, 0.28, 0.017, 0.015],
            [s * 0.195, 1.48, 0.12, 0.008, 0.007],
        ], 14)
        eye_acc.add_tube(horn_c[:, :3], horn_c[:, 3:5], "head", "kelp_goat_wool_horn", (0.66, 0.98), n_seg=10)
    beard_c = BR.catmull_rom([
        [-0.01, 1.09, 0.72, 0.032, 0.028],
        [-0.01, 0.96, 0.70, 0.024, 0.020],
        [-0.01, 0.86, 0.66, 0.010, 0.008],
    ], 9)
    eye_acc.add_tube(beard_c[:, :3], beard_c[:, 3:5], "head", "kelp_goat_wool_horn", (0.04, 0.58), n_seg=8)

    bnames = [b["name"] for b in pkg["bones"]]

    # Tack 1: `Slot_Tack_KelpPannier` — Driftwood saddle-tree + twin woven oiled-kelp wicker coastal panniers & celadon jars
    t_kelp = BR.SkinnedBuilder(bnames, map_fauna_uv)
    BR.add_saddle_frame_and_pads(
        t_kelp, (0.0, 0.98, -0.12), 0.24, 0.20, 0.44, "torso",
        cloth_tile="tack_kelp_wicker", cloth_sub=(0.04, 0.96),
        wood_tile="tack_kelp_wicker", wood_sub=(0.04, 0.96),
        trim_tile="tack_celadon_bronze", trim_sub=(0.54, 0.96),
    )
    for sx in (-1.0, 1.0):
        px, py, pz = sx * 0.27, 0.80, -0.14
        t_kelp.add_box((px, py, pz), (0.095, 0.16, 0.24), "torso", "tack_kelp_wicker", (0.04, 0.96))
        t_kelp.add_ellipsoid((px, py + 0.17, pz - 0.08), (0.075, 0.065, 0.085), "torso", "octopus_mantle_skin", (0.04, 0.62), n_lat=7, n_lon=10)
        t_kelp.add_ellipsoid((px, py + 0.18, pz + 0.09), (0.062, 0.082, 0.062), "torso", "tack_celadon_bronze", (0.04, 0.48), n_lat=7, n_lon=10)

    # Tack 2: `Slot_Tack_EternianStateConvoy` — State Black & celadon caparison w/ closed-eye medallion + 72-sign porcelain plaque!
    t_state = BR.SkinnedBuilder(bnames, map_fauna_uv)
    BR.add_saddle_frame_and_pads(
        t_state, (0.0, 0.99, -0.12), 0.25, 0.21, 0.46, "torso",
        cloth_tile="tack_etn_state_banner", cloth_sub=(0.02, 0.98),
        wood_tile="tack_celadon_bronze", wood_sub=(0.04, 0.48),
        trim_tile="tack_celadon_bronze", trim_sub=(0.54, 0.96),
    )
    for sx in (-1.0, 1.0):
        # Coffered State Black dispatch chest + Lux white porcelain 72-sign `office:coin` registry plaque (`tack_etn_porcelain_plaque`)
        t_state.add_box((sx * 0.26, 0.82, -0.14), (0.085, 0.14, 0.22), "torso", "tack_etn_state_banner", (0.02, 0.98))
        t_state.add_box((sx * 0.352, 0.82, -0.14), (0.008, 0.11, 0.18), "torso", "tack_etn_porcelain_plaque", (0.02, 0.98))
        t_state.add_torus((sx * 0.22, 0.78, -0.68), (1.0, 0.0, 0.0), 0.038, 0.010, "torso", "tack_celadon_bronze", (0.54, 0.96))
    # Upright State convoy sashimono pennant w/ closed-eye medallion & 0%-red gold 72-sign inscription
    t_state.add_tube([[0.0, 1.02, -0.34], [0.0, 1.62, -0.36]], [[0.014, 0.014], [0.010, 0.010]],
                     "torso", "tack_celadon_bronze", (0.54, 0.96), n_seg=7)
    t_state.add_box((0.0, 1.40, -0.49), (0.010, 0.19, 0.12), "torso", "tack_etn_state_banner", (0.02, 0.98))

    # Tack 3: `Slot_Tack_HayrantPassPack` — Larch-wood cross-tree sawbuck + *attush* elm-bark geometric mountain bales
    t_hay = BR.SkinnedBuilder(bnames, map_fauna_uv)
    BR.add_saddle_frame_and_pads(
        t_hay, (0.0, 0.99, -0.12), 0.25, 0.20, 0.45, "torso",
        cloth_tile="tack_hayrant_pack", cloth_sub=(0.02, 0.98),
        wood_tile="tack_kelp_wicker", wood_sub=(0.04, 0.96),
        trim_tile="tack_celadon_bronze", trim_sub=(0.54, 0.96),
    )
    for sz_x in (-0.26, 0.08):
        t_hay.add_tube([[-0.18, 0.92, sz_x], [0.14, 1.18, sz_x]], [[0.016, 0.016], [0.014, 0.014]], "torso", "tack_kelp_wicker", (0.04, 0.96), n_seg=6)
        t_hay.add_tube([[ 0.18, 0.92, sz_x], [-0.14, 1.18, sz_x]], [[0.016, 0.016], [0.014, 0.014]], "torso", "tack_kelp_wicker", (0.04, 0.96), n_seg=6)
    for sx in (-1.0, 1.0):
        t_hay.add_box((sx * 0.26, 0.84, -0.12), (0.095, 0.15, 0.23), "torso", "tack_hayrant_pack", (0.02, 0.98))
    t_hay.add_tube([[0.0, 1.15, -0.32], [0.0, 1.15, 0.08]], [[0.09, 0.075], [0.09, 0.075]], "torso", "tack_hayrant_pack", (0.02, 0.98), n_seg=12)

    return BR.finalize_imported_species(pkg, eye_acc, {
        "Slot_Tack_KelpPannier": t_kelp,
        "Slot_Tack_EternianStateConvoy": t_state,
        "Slot_Tack_HayrantPassPack": t_hay,
    })


def build_farside_mudfish() -> Dict:
    """3. `farside_mudfish` — 1.35 m amphibious pectoral-walking strand mudskipper w/ dorsal turret periscope eyes."""
    bones = [
        ("Pelvis",      None,          ( 0.00, 0.18, -0.10)),
        ("Spine",       "Pelvis",      ( 0.00, 0.21,  0.14)),
        ("Chest",       "Spine",       ( 0.00, 0.23,  0.34)),
        ("Head",        "Chest",       ( 0.00, 0.25,  0.50)),
        ("Jaw",         "Head",        ( 0.00, 0.15,  0.54)),
        ("DorsalSail",  "Spine",       ( 0.00, 0.34,  0.06)),
        ("Tail1",       "Pelvis",      ( 0.00, 0.17, -0.34)),
        ("Tail2",       "Tail1",       ( 0.00, 0.14, -0.52)),
        ("TailFin",     "Tail2",       ( 0.00, 0.14, -0.64)),
        ("PectL_Upper", "Chest",       ( 0.15, 0.17,  0.34)),
        ("PectL_Fin",   "PectL_Upper", ( 0.28, 0.04,  0.38)),
        ("PectR_Upper", "Chest",       (-0.15, 0.17,  0.34)),
        ("PectR_Fin",   "PectR_Upper", (-0.28, 0.04,  0.38)),
        ("PelvL_Fin",   "Chest",       ( 0.07, 0.03,  0.28)),
        ("PelvR_Fin",   "Chest",       (-0.07, 0.03,  0.28)),
    ]
    bnames = [b[0] for b in bones]
    acc = BR.SkinnedBuilder(bnames, map_fauna_uv)

    # Fusiform mudskipper body w/ puffed branchial gill-chambers & blunt downturned snout (`1.35 m` exact)
    body_c = BR.catmull_rom([
        [0.0, 0.14, -0.66, 0.018, 0.052],
        [0.0, 0.15, -0.48, 0.052, 0.082],
        [0.0, 0.18, -0.24, 0.095, 0.110],
        [0.0, 0.21,  0.04, 0.135, 0.132],
        [0.0, 0.23,  0.30, 0.165, 0.148],
        [0.0, 0.25,  0.48, 0.185, 0.152],
        [0.0, 0.22,  0.62, 0.142, 0.118],
        [0.0, 0.18,  0.69, 0.075, 0.065],
    ], 48)
    acc.add_tube(
        body_c[:, :3], body_c[:, 3:5],
        lambda s: BR.chain_w(s, ["TailFin", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Head", "Head"]),
        "mudfish_skin_fin", (0.02, 0.60), n_seg=24,
    )
    # Puffed opercular gill-cheeks + articulated mud-grazing lower jaw
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.155, 0.22, 0.44), (0.068, 0.078, 0.095), "Head", "mudfish_skin_fin", (0.06, 0.58), n_lat=8, n_lon=12)
    jaw_c = BR.catmull_rom([
        [0.0, 0.14, 0.48, 0.135, 0.042],
        [0.0, 0.12, 0.58, 0.110, 0.036],
        [0.0, 0.13, 0.67, 0.064, 0.024],
    ], 12)
    acc.add_tube(jaw_c[:, :3], jaw_c[:, 3:5], "Jaw", "mudfish_skin_fin", (0.08, 0.58), n_seg=14)

    # Twin dorsal turret stalks on crown of `Head` + `rough = 0.04` 3D glossy periscope eyes!
    for s in (-1.0, 1.0):
        stalk_c = BR.catmull_rom([
            [s * 0.054, 0.34, 0.52, 0.040, 0.040],
            [s * 0.058, 0.41, 0.54, 0.034, 0.034],
        ], 7)
        acc.add_tube(stalk_c[:, :3], stalk_c[:, 3:5], "Head", "mudfish_skin_fin", (0.04, 0.56), n_seg=12)
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        ectr = acc.add_gaze_eye(
            s, (s * 0.060, 0.425, 0.555), 0.030, "Head",
            "eye_amber_ocelli", gaze_dir=(s * 0.42, 0.22, 0.88),
            eyelid_tile="mudfish_skin_fin", eyelid_sub=(0.06, 0.52), ref_pts=head_snap,
        )
        _assert_eye_seated("farside_mudfish", ectr, 0.030, head_snap)

    # Tall rayed dorsal fin-sail (`DorsalSail`) + rounded paddle caudal fin (`TailFin`)
    P_sail = np.zeros((13, 7, 3), dtype=np.float64)
    for ir, u in enumerate(np.linspace(0.0, 1.0, 13)):
        zb = 0.28 - 0.62 * u
        yb = 0.32 - 0.10 * u
        sh = 0.24 * math.sin(math.pi * (0.10 + 0.84 * u))
        for ic, vf in enumerate(np.linspace(0.0, 1.0, 7)):
            P_sail[ir, ic] = [0.0, yb + sh * vf, zb - 0.05 * vf]
    acc.add_double_sheet(P_sail, "DorsalSail", "mudfish_skin_fin", (0.66, 0.98), thick=0.010)

    P_caud = np.zeros((9, 7, 3), dtype=np.float64)
    for ir, u in enumerate(np.linspace(0.0, 1.0, 9)):
        zc = -0.50 - 0.18 * u
        fh = 0.13 * math.sin(math.pi * min(1.0, 0.18 + 0.80 * u))
        for ic, vf in enumerate(np.linspace(-1.0, 1.0, 7)):
            P_caud[ir, ic] = [0.0, max(0.015, 0.14 + vf * fh), zc]
    acc.add_double_sheet(P_caud, "TailFin", "mudfish_skin_fin", (0.66, 0.98), thick=0.010)

    # Muscular pectoral walking crutch-limbs + splayed rayed pectoral fin-pads & pelvic sucker-fins
    for s, pre in ((1.0, "PectL"), (-1.0, "PectR")):
        limb_c = BR.catmull_rom([
            [s * 0.14, 0.18, 0.34, 0.054, 0.048],
            [s * 0.24, 0.11, 0.35, 0.044, 0.038],
            [s * 0.29, 0.03, 0.39, 0.036, 0.024],
        ], 12)
        acc.add_tube(limb_c[:, :3], limb_c[:, 3:5],
                     lambda u, p=pre: BR.chain_w(u, [f"{p}_Upper", f"{p}_Upper", f"{p}_Fin"]),
                     "mudfish_skin_fin", (0.04, 0.58), n_seg=12)
        P_pf = np.zeros((7, 6, 3), dtype=np.float64)
        for ir, u in enumerate(np.linspace(-1.0, 1.0, 7)):
            ang = u * 0.65
            for ic, vf in enumerate(np.linspace(0.0, 1.0, 6)):
                P_pf[ir, ic] = [
                    s * (0.28 + vf * 0.11 * math.cos(ang)),
                    0.022 * (1.0 - 0.6 * vf),
                    0.39 + vf * 0.11 * math.sin(ang),
                ]
        if s < 0:
            P_pf = P_pf[::-1, :, :]
        acc.add_double_sheet(P_pf, f"{pre}_Fin", "mudfish_skin_fin", (0.66, 0.98), thick=0.008)

    for s, pnm in ((1.0, "PelvL_Fin"), (-1.0, "PelvR_Fin")):
        acc.add_ellipsoid((s * 0.075, 0.022, 0.29), (0.048, 0.018, 0.068), pnm, "mudfish_skin_fin", (0.66, 0.96), n_lat=6, n_lon=10)

    return BR.finalize_species_package(
        "farside_mudfish", "farside_mudfish", bones, acc, None, {}, [],
        target_L=1.35, target_H=0.56,
        clips=["walk", "walk_cycle", "run", "idle_breathe", "idle_graze", "attack_strike", "rear_roar"],
        flying=False, stride_mps=1.05, min_tris=4200, max_tris=15000,
    )


def build_farside_strand_whelk() -> Dict:
    """4. `farside_strand_whelk` — 1.40 m giant calcified ribbed spiral-conch intertidal gastropod."""
    bones = [
        ("FootBase",    None,          ( 0.00, 0.08, -0.02)),
        ("FootFront",   "FootBase",    ( 0.00, 0.09,  0.38)),
        ("FootTail",    "FootBase",    ( 0.00, 0.07, -0.44)),
        ("Head",        "FootFront",   ( 0.00, 0.20,  0.50)),
        ("ShellPivot",  "FootBase",    ( 0.00, 0.34, -0.08)),
        ("Siphon",      "Head",        (-0.08, 0.26,  0.46)),
        ("StalkL_Base", "Head",        ( 0.09, 0.26,  0.54)),
        ("StalkL_Tip",  "StalkL_Base", ( 0.16, 0.40,  0.64)),
        ("StalkR_Base", "Head",        (-0.09, 0.26,  0.54)),
        ("StalkR_Tip",  "StalkR_Base", (-0.16, 0.40,  0.64)),
    ]
    bnames = [b[0] for b in bones]
    acc = BR.SkinnedBuilder(bnames, map_fauna_uv)

    # Broad ruffled muscular gastropod creeping foot (`min_y = 0.0`, `z = -0.70 .. +0.70` = 1.40 m!)
    foot_c = BR.catmull_rom([
        [0.0, 0.04, -0.70, 0.055, 0.035],
        [0.0, 0.07, -0.46, 0.185, 0.068],
        [0.0, 0.09, -0.10, 0.285, 0.095],
        [0.0, 0.10,  0.26, 0.275, 0.092],
        [0.0, 0.09,  0.54, 0.215, 0.075],
        [0.0, 0.06,  0.70, 0.110, 0.045],
    ], 42)
    acc.add_tube(
        foot_c[:, :3], foot_c[:, 3:5],
        lambda s: BR.chain_w(s, ["FootTail", "FootTail", "FootBase", "FootBase", "FootFront", "FootFront"]),
        "whelk_shell_foot", (0.66, 0.98), n_seg=22,
        profile_fn=lambda s, angs, dx, dy: (dx * (1.0 + 0.08 * np.sin(angs * 7.0)), np.where(dy < 0.0, dy * 0.55, dy)),
    )
    # Muscular neck/head column + horny operculum disc on `FootTail` + anterior respiratory `Siphon` canal
    neck_c = BR.catmull_rom([
        [0.0, 0.14, 0.18, 0.165, 0.125],
        [0.0, 0.20, 0.40, 0.135, 0.110],
        [0.0, 0.21, 0.58, 0.095, 0.082],
    ], 16)
    acc.add_tube(neck_c[:, :3], neck_c[:, 3:5], lambda s: BR.chain_w(s, ["FootBase", "FootFront", "Head"]),
                 "whelk_shell_foot", (0.66, 0.98), n_seg=18)
    acc.add_ellipsoid((0.0, 0.13, -0.46), (0.14, 0.025, 0.18), "FootTail", "kelp_goat_wool_horn", (0.66, 0.96), n_lat=6, n_lon=12)
    siph_c = BR.catmull_rom([
        [-0.06, 0.24, 0.42, 0.036, 0.036],
        [-0.10, 0.30, 0.56, 0.028, 0.028],
        [-0.12, 0.35, 0.68, 0.022, 0.022],
    ], 10)
    acc.add_tube(siph_c[:, :3], siph_c[:, 3:5], "Siphon", "whelk_shell_foot", (0.68, 0.96), n_seg=10)

    # Monumental calcified 4.5-whorl logarithmic spiral conch shell w/ shoulder varices (`ShellPivot`)!
    n_sp = 96
    sp_pts = np.zeros((n_sp, 3), dtype=np.float64)
    sp_rad = np.zeros((n_sp, 2), dtype=np.float64)
    # Spire axis tilted backward & slightly dextral (`(-0.14, 0.42, -0.90)`)
    ax_spire = BR.normalize([-0.14, 0.42, -0.90])
    e1 = BR.normalize(np.cross(np.array([0.0, 1.0, 0.0]), ax_spire))
    e2 = BR.normalize(np.cross(ax_spire, e1))
    apex = np.array([-0.08, 0.62, -0.58])
    for i, u in enumerate(np.linspace(0.0, 1.0, n_sp)):
        theta = u * 4.25 * TAU
        grow = 0.018 + 0.285 * (u ** 1.55)
        along = 0.72 * (u ** 1.25)
        rib_bump = 1.0 + 0.12 * max(0.0, math.cos(theta * 9.0 / TAU * TAU))
        # Wait: 9 varices per whorl -> `cos(9 * theta)`!
        rib_bump = 1.0 + 0.11 * max(0.0, math.cos(9.0 * theta))
        sp_pts[i] = apex - ax_spire * along + (e1 * math.cos(theta) + e2 * math.sin(theta)) * (grow * 0.72)
        sp_rad[i] = [grow * 0.76 * rib_bump, grow * 0.82 * rib_bump]
    acc.add_tube(sp_pts, sp_rad, "ShellPivot", "whelk_shell_foot", (0.02, 0.60), n_seg=18)

    # Twin curved tentacle eye-stalks (`StalkL_Base -> StalkL_Tip`, `StalkR_Base -> StalkR_Tip`) + terminal 3D glossy ocelli!
    for s, pre in ((1.0, "StalkL"), (-1.0, "StalkR")):
        st_c = BR.catmull_rom([
            [s * 0.075, 0.23, 0.52, 0.026, 0.026],
            [s * 0.125, 0.33, 0.59, 0.020, 0.020],
            [s * 0.165, 0.41, 0.65, 0.022, 0.022],
        ], 12)
        acc.add_tube(st_c[:, :3], st_c[:, 3:5],
                     lambda u, p=pre: BR.chain_w(u, ["Head", f"{p}_Base", f"{p}_Tip"]),
                     "whelk_shell_foot", (0.68, 0.96), n_seg=10)
        tip_snap = st_c[-3:, :3]
        ectr = acc.add_gaze_eye(
            s, (s * 0.168, 0.415, 0.662), 0.022, f"{pre}_Tip",
            "eye_amber_ocelli", gaze_dir=(s * 0.36, 0.18, 0.92),
            eyelid_tile="whelk_shell_foot", eyelid_sub=(0.68, 0.94), ref_pts=tip_snap,
        )
        _assert_eye_seated(f"farside_strand_whelk_{pre}", ectr, 0.022, tip_snap)

    return BR.finalize_species_package(
        "farside_strand_whelk", "farside_gastropod", bones, acc, None, {}, [],
        target_L=1.40, target_H=0.76,
        clips=["walk", "walk_cycle", "run", "idle_breathe", "idle_graze", "attack_strike", "rear_roar"],
        flying=False, stride_mps=0.55, min_tris=4200, max_tris=15000,
    )


def build_farside_sea_hare() -> Dict:
    """5. `farside_sea_hare` — 1.25 m iridescent wineweed-plum & bioluminescent-gold Aplysia littoral sea-hare."""
    bones = [
        ("FootBase",    None,        ( 0.00, 0.09, -0.04)),
        ("Mantle",      "FootBase",  ( 0.00, 0.28, -0.06)),
        ("Neck",        "FootBase",  ( 0.00, 0.20,  0.24)),
        ("Head",        "Neck",      ( 0.00, 0.20,  0.42)),
        ("Tail",        "FootBase",  ( 0.00, 0.06, -0.44)),
        ("ParaL_Mid",   "Mantle",    ( 0.16, 0.28, -0.06)),
        ("ParaL_Edge",  "ParaL_Mid", ( 0.28, 0.42, -0.06)),
        ("ParaR_Mid",   "Mantle",    (-0.16, 0.28, -0.06)),
        ("ParaR_Edge",  "ParaR_Mid", (-0.28, 0.42, -0.06)),
        ("RhinophoreL", "Head",      ( 0.055, 0.28, 0.40)),
        ("RhinophoreR", "Head",      (-0.055, 0.28, 0.40)),
        ("OralTentL",   "Head",      ( 0.065, 0.17, 0.52)),
        ("OralTentR",   "Head",      (-0.065, 0.17, 0.52)),
    ]
    bnames = [b[0] for b in bones]
    acc = BR.SkinnedBuilder(bnames, map_fauna_uv)

    # Plump *Aplysia* visceral body & creeping sole (`1.25 m` total length, `min_y = 0.0`)
    body_c = BR.catmull_rom([
        [0.0, 0.03, -0.62, 0.025, 0.018],
        [0.0, 0.08, -0.42, 0.125, 0.075],
        [0.0, 0.20, -0.14, 0.215, 0.185],
        [0.0, 0.22,  0.08, 0.195, 0.175],
        [0.0, 0.19,  0.28, 0.125, 0.115],
        [0.0, 0.19,  0.44, 0.105, 0.092],
        [0.0, 0.16,  0.56, 0.068, 0.055],
    ], 46)
    acc.add_tube(
        body_c[:, :3], body_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Tail", "Tail", "FootBase", "Mantle", "Neck", "Head", "Head"]),
        "seahare_plum_gold", (0.02, 0.80), n_seg=26,
        profile_fn=lambda s, angs, dx, dy: (dx, np.where(dy < 0.0, dy * 0.52, dy)),
    )

    # Undulating swimming/crawling parapodia wing-frills (`ParaL_Mid -> ParaL_Edge`, `ParaR_Mid -> ParaR_Edge`)
    for s, pre in ((1.0, "ParaL"), (-1.0, "ParaR")):
        n_u, n_v = 22, 9
        P_frill = np.zeros((n_u, n_v, 3), dtype=np.float64)
        W_frill = [[BR.chain_w(iv / 8.0, ["Mantle", f"{pre}_Mid", f"{pre}_Edge"]) for iv in range(n_v)] for _ in range(n_u)]
        for iu, u in enumerate(np.linspace(0.0, 1.0, n_u)):
            z_u = -0.38 + u * 0.62
            env = math.sin(math.pi * (0.06 + 0.88 * u))
            for iv, vf in enumerate(np.linspace(0.0, 1.0, n_v)):
                wave = 0.045 * math.sin(u * TAU * 2.5) * (vf ** 1.4)
                P_frill[iu, iv] = [
                    s * (0.12 + (0.20 * env + wave) * vf),
                    0.20 + (0.26 * env) * (vf ** 0.85),
                    z_u,
                ]
        if s < 0:
            P_frill = P_frill[:, ::-1, :]
            W_frill = [row[::-1] for row in W_frill]
        acc.add_double_sheet(P_frill, W_frill, "seahare_plum_gold", (0.06, 0.98), thick=0.014)

    # Paired upright rabbit-ear rolled `RhinophoreL`/`R` + flared `OralTentL`/`R` veil lobes
    for s, rnm, onm in ((1.0, "RhinophoreL", "OralTentL"), (-1.0, "RhinophoreR", "OralTentR")):
        rh_c = BR.catmull_rom([
            [s * 0.048, 0.27, 0.40, 0.026, 0.022],
            [s * 0.082, 0.38, 0.39, 0.032, 0.020],
            [s * 0.105, 0.48, 0.37, 0.020, 0.014],
            [s * 0.112, 0.53, 0.35, 0.008, 0.006],
        ], 12)
        acc.add_tube(rh_c[:, :3], rh_c[:, 3:5], rnm, "seahare_plum_gold", (0.12, 0.98), n_seg=10)

        or_c = BR.catmull_rom([
            [s * 0.052, 0.17, 0.50, 0.028, 0.018],
            [s * 0.115, 0.16, 0.58, 0.036, 0.014],
            [s * 0.145, 0.15, 0.63, 0.014, 0.008],
        ], 10)
        acc.add_tube(or_c[:, :3], or_c[:, 3:5], onm, "seahare_plum_gold", (0.20, 0.98), n_seg=10)

    # Gleaming `rough = 0.04` 3D glossy ocelli seated cleanly anterolateral to the rhinophores on `Head`!
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        ectr = acc.add_gaze_eye(
            s, (s * 0.078, 0.245, 0.445), 0.020, "Head",
            "eye_amber_ocelli", gaze_dir=(s * 0.76, 0.28, 0.58),
            eyelid_tile="seahare_plum_gold", eyelid_sub=(0.10, 0.65), ref_pts=head_snap,
        )
        _assert_eye_seated("farside_sea_hare", ectr, 0.020, head_snap)

    return BR.finalize_species_package(
        "farside_sea_hare", "farside_seahare", bones, acc, None, {}, [],
        target_L=1.25, target_H=0.54,
        clips=["walk", "walk_cycle", "run", "idle_breathe", "idle_graze", "attack_strike", "rear_roar"],
        flying=False, stride_mps=0.72, min_tris=4200, max_tris=15000,
    )


def build_battered_sound_seal() -> Dict:
    """6. `battered_sound_seal` — 2.15 m sleek mottled storm-grey & dark-spotted Bè-tõ-pò pinniped."""
    bones = [
        ("Pelvis",          None,             ( 0.00, 0.20, -0.36)),
        ("Spine",           "Pelvis",         ( 0.00, 0.24,  0.06)),
        ("Chest",           "Spine",          ( 0.00, 0.28,  0.42)),
        ("Neck1",           "Chest",          ( 0.00, 0.36,  0.66)),
        ("Head",            "Neck1",          ( 0.00, 0.43,  0.84)),
        ("Jaw",             "Head",           ( 0.00, 0.36,  0.90)),
        ("Tail1",           "Pelvis",         ( 0.00, 0.14, -0.74)),
        ("FlipperL_Upper",  "Chest",          ( 0.24, 0.16,  0.38)),
        ("FlipperL_Blade",  "FlipperL_Upper", ( 0.44, 0.03,  0.32)),
        ("FlipperR_Upper",  "Chest",          (-0.24, 0.16,  0.38)),
        ("FlipperR_Blade",  "FlipperR_Upper", (-0.44, 0.03,  0.32)),
        ("HindL_Flipper",   "Tail1",          ( 0.10, 0.07, -0.82)),
        ("HindR_Flipper",   "Tail1",          (-0.10, 0.07, -0.82)),
    ]
    bnames = [b[0] for b in bones]
    acc = BR.SkinnedBuilder(bnames, map_fauna_uv)

    # Streamlined fusiform storm-grey blubber body (`2.15 m` total nose-to-rear-flipper length!)
    body_c = BR.catmull_rom([
        [0.0, 0.11, -0.88, 0.055, 0.048],
        [0.0, 0.16, -0.66, 0.145, 0.115],
        [0.0, 0.22, -0.34, 0.235, 0.195],
        [0.0, 0.26,  0.06, 0.285, 0.235],
        [0.0, 0.28,  0.42, 0.265, 0.225],
        [0.0, 0.36,  0.66, 0.185, 0.165],
        [0.0, 0.43,  0.84, 0.145, 0.132],
        [0.0, 0.40,  0.98, 0.095, 0.082],
        [0.0, 0.37,  1.06, 0.052, 0.042],
    ], 56)
    acc.add_tube(
        body_c[:, :3], body_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Tail1", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Head", "Head", "Head"]),
        "seal_storm_blubber", (0.02, 0.96), n_seg=28,
        profile_fn=lambda s, angs, dx, dy: (dx, np.where((dy < 0.0) & (s < 0.62), dy * 0.78, dy)),
    )
    # Jaw, plump muzzle whisker-pads & 12 curved 3D vibrissae whiskers (`6` per cheek)
    jaw_c = BR.catmull_rom([
        [0.0, 0.34, 0.84, 0.088, 0.036],
        [0.0, 0.33, 0.96, 0.066, 0.028],
        [0.0, 0.34, 1.04, 0.038, 0.020],
    ], 10)
    acc.add_tube(jaw_c[:, :3], jaw_c[:, 3:5], "Jaw", "seal_storm_blubber", (0.68, 0.96), n_seg=12)
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.062, 0.39, 1.00), (0.042, 0.034, 0.048), "Head", "seal_storm_blubber", (0.10, 0.62), n_lat=6, n_lon=10)
        for wi in range(6):
            wy = 0.395 - 0.008 * (wi % 3)
            wz = 0.98 + 0.022 * (wi // 3)
            w_pts = BR.catmull_rom([
                [s * 0.082, wy, wz],
                [s * 0.165, wy - 0.015, wz - 0.015],
                [s * 0.225, wy - 0.048, wz - 0.045],
            ], 6)
            acc.add_tube(w_pts, [[0.0032, 0.0032]] * 4 + [[0.0012, 0.0012]] * 2, "Head", "petrel_plumage_bill", (0.54, 0.74), n_seg=5)

    # Soulful wet `rough = 0.04` 3D dark-obsidian eyes w/ white catchlight!
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        ectr = acc.add_gaze_eye(
            s, (s * 0.108, 0.455, 0.90), 0.032, "Head",
            "eye_seal_obsidian", gaze_dir=(s * 0.72, 0.26, 0.64),
            eyelid_tile="seal_storm_blubber", eyelid_sub=(0.06, 0.54), ref_pts=head_snap,
        )
        _assert_eye_seated("battered_sound_seal", ectr, 0.032, head_snap)

    # Swept fore-flippers (`FlipperL/R_Upper -> Blade`) + bilobed trailing hind-flippers (`HindL/R_Flipper`)
    for s, pre in ((1.0, "FlipperL"), (-1.0, "FlipperR")):
        fl_c = BR.catmull_rom([
            [s * 0.22, 0.18,  0.40, 0.075, 0.045],
            [s * 0.38, 0.06,  0.34, 0.088, 0.024],
            [s * 0.54, 0.02,  0.22, 0.072, 0.016],
            [s * 0.62, 0.015, 0.10, 0.032, 0.010],
        ], 14)
        acc.add_tube(fl_c[:, :3], fl_c[:, 3:5],
                     lambda u, p=pre: BR.chain_w(u, ["Chest", f"{p}_Upper", f"{p}_Blade", f"{p}_Blade"]),
                     "seal_storm_blubber", (0.06, 0.64), n_seg=12)

    for s, hnm in ((1.0, "HindL_Flipper"), (-1.0, "HindR_Flipper")):
        hf_c = BR.catmull_rom([
            [s * 0.06, 0.10, -0.80, 0.052, 0.032],
            [s * 0.12, 0.07, -0.96, 0.085, 0.020],
            [s * 0.16, 0.05, -1.09, 0.098, 0.014],
        ], 12)
        acc.add_tube(hf_c[:, :3], hf_c[:, 3:5], hnm, "seal_storm_blubber", (0.06, 0.64), n_seg=12)

    return BR.finalize_species_package(
        "battered_sound_seal", "battered_seal", bones, acc, None, {}, [],
        target_L=2.15, target_H=0.58,
        clips=["walk", "walk_cycle", "run", "idle_breathe", "idle_graze", "attack_strike", "rear_roar"],
        flying=False, stride_mps=1.18, min_tris=4200, max_tris=15000,
    )


def build_battered_stack_petrel() -> Dict:
    """7. `battered_stack_petrel` — 1.45 m wingspan pelagic basalt-stack seabird w/ hooked tube-nose bill."""
    Y = 0.24
    bones = [
        ("Pelvis",     None,         ( 0.00, Y - 0.01, -0.06)),
        ("Chest",      "Pelvis",     ( 0.00, Y + 0.02,  0.08)),
        ("Neck1",      "Chest",      ( 0.00, Y + 0.07,  0.18)),
        ("Head",       "Neck1",      ( 0.00, Y + 0.11,  0.24)),
        ("Jaw",        "Head",       ( 0.00, Y + 0.08,  0.28)),
        ("Tail1",      "Pelvis",     ( 0.00, Y - 0.01, -0.20)),
        ("Tail2",      "Tail1",      ( 0.00, Y - 0.02, -0.30)),
        ("Tail3",      "Tail2",      ( 0.00, Y - 0.02, -0.38)),
        # High-aspect-ratio 1.45 m pelagic wings (`x` reaches +-0.725 m -> 1.45 m span!)
        ("WingL_Arm",  "Chest",      ( 0.08, Y + 0.05,  0.08)),
        ("WingL_Fore", "WingL_Arm",  ( 0.34, Y + 0.09,  0.04)),
        ("WingL_Tip",  "WingL_Fore", ( 0.58, Y + 0.11, -0.04)),
        ("WingR_Arm",  "Chest",      (-0.08, Y + 0.05,  0.08)),
        ("WingR_Fore", "WingR_Arm",  (-0.34, Y + 0.09,  0.04)),
        ("WingR_Tip",  "WingR_Fore", (-0.58, Y + 0.11, -0.04)),
        ("LegL_Upper", "Pelvis",     ( 0.055, Y - 0.04, -0.04)),
        ("LegL_Lower", "LegL_Upper", ( 0.065, 0.10,      0.01)),
        ("LegL_Foot",  "LegL_Lower", ( 0.065, 0.015,     0.04)),
        ("LegR_Upper", "Pelvis",     (-0.055, Y - 0.04, -0.04)),
        ("LegR_Lower", "LegR_Upper", (-0.065, 0.10,      0.01)),
        ("LegR_Foot",  "LegR_Lower", (-0.065, 0.015,     0.04)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = BR.SkinnedBuilder(bnames, map_fauna_uv)

    # Pelagic seabird body (white breast, slate-indigo back) + fanned tail + hooked tube-nose bill!
    body_c = BR.catmull_rom([
        [0.0, Y - 0.02, -0.34, 0.024, 0.016],
        [0.0, Y - 0.01, -0.18, 0.065, 0.058],
        [0.0, Y + 0.01, -0.02, 0.098, 0.088],
        [0.0, Y + 0.03,  0.12, 0.092, 0.085],
        [0.0, Y + 0.08,  0.20, 0.058, 0.056],
        [0.0, Y + 0.11,  0.26, 0.048, 0.046],
    ], 36)
    acc.add_tube(
        body_c[:, :3], body_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Tail2", "Tail1", "Pelvis", "Chest", "Neck1", "Head"]),
        "petrel_plumage_bill", (0.04, 0.74), n_seg=22,
    )
    # Hooked procellariiform culmen + distinct dorsal salt-gland tube-nose (`Head`) + `Jaw`
    beak_c = BR.catmull_rom([
        [0.0, Y + 0.105, 0.28, 0.022, 0.020],
        [0.0, Y + 0.102, 0.35, 0.014, 0.015],
        [0.0, Y + 0.094, 0.39, 0.009, 0.011],
        [0.0, Y + 0.078, 0.405, 0.004, 0.005],
    ], 12)
    acc.add_tube(beak_c[:, :3], beak_c[:, 3:5], "Head", "petrel_plumage_bill", (0.80, 0.98), n_seg=10)
    # Dorsal nasal tube atop upper bill!
    acc.add_tube([[0.0, Y + 0.122, 0.285], [0.0, Y + 0.118, 0.345]], [[0.008, 0.007], [0.007, 0.006]],
                 "Head", "petrel_plumage_bill", (0.80, 0.98), n_seg=8)
    acc.add_tube([[0.0, Y + 0.090, 0.28], [0.0, Y + 0.086, 0.38]], [[0.016, 0.009], [0.004, 0.004]],
                 "Jaw", "petrel_plumage_bill", (0.80, 0.98), n_seg=8)

    # Glossy `rough = 0.04` 3D amber-dark seabird eyes!
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        ectr = acc.add_gaze_eye(
            s, (s * 0.036, Y + 0.12, 0.268), 0.014, "Head",
            "eye_amber_ocelli", gaze_dir=(s * 0.84, 0.16, 0.52),
            eyelid_tile="petrel_plumage_bill", eyelid_sub=(0.06, 0.44), ref_pts=head_snap,
        )
        _assert_eye_seated("battered_stack_petrel", ectr, 0.014, head_snap)

    # Fanned pelagic tail feathers (`Tail1 -> Tail3`)
    P_tail = np.zeros((8, 7, 3), dtype=np.float64)
    for ir, u in enumerate(np.linspace(0.0, 1.0, 8)):
        tz = -0.20 - 0.22 * u
        tw_f = 0.04 + 0.075 * u
        for ic, vf in enumerate(np.linspace(-1.0, 1.0, 7)):
            P_tail[ir, ic] = [vf * tw_f, Y - 0.015 - 0.01 * u, tz]
    acc.add_double_sheet(P_tail, "Tail2", "petrel_plumage_bill", (0.04, 0.48), thick=0.008)

    # Long narrow 1.45 m dynamic-soaring pelagic wings (`+-0.725 m`)
    for s, pre in ((1.0, "WingL"), (-1.0, "WingR")):
        w_chain = ["Chest", f"{pre}_Arm", f"{pre}_Fore", f"{pre}_Tip"]
        le_pts = BR.catmull_rom([
            [s * 0.075, Y + 0.05,  0.13],
            [s * 0.340, Y + 0.10,  0.09],
            [s * 0.580, Y + 0.12,  0.00],
            [s * 0.725, Y + 0.10, -0.13],
        ], 18)
        te_pts = BR.catmull_rom([
            [s * 0.080, Y + 0.02, -0.09],
            [s * 0.330, Y + 0.06, -0.11],
            [s * 0.560, Y + 0.09, -0.14],
            [s * 0.725, Y + 0.095,-0.16],
        ], 18)
        le_rad = [[0.018 * (1.0 - 0.65 * (i / 17.0)), 0.014 * (1.0 - 0.65 * (i / 17.0))] for i in range(18)]
        acc.add_tube(le_pts, le_rad, lambda u, wc=w_chain: BR.chain_w(u, wc), "petrel_plumage_bill", (0.04, 0.48), n_seg=9)

        P_wing = np.zeros((18, 8, 3), dtype=np.float64)
        W_wing = [[BR.chain_w(ir / 17.0, w_chain) for _ in range(8)] for ir in range(18)]
        for ir in range(18):
            for ic, vf in enumerate(np.linspace(0.0, 1.0, 8)):
                camber = 0.014 * math.sin(math.pi * vf) * (1.0 - 0.45 * (ir / 17.0))
                P_wing[ir, ic] = le_pts[ir] * (1.0 - vf) + te_pts[ir] * vf + np.array([0.0, camber, 0.0])
        if s < 0:
            P_wing = P_wing[:, ::-1, :]
        acc.add_double_sheet(P_wing, W_wing, "petrel_plumage_bill", (0.04, 0.48), thick=0.007)

    # Webbed basalt-perching legs
    for pre in ("LegL", "LegR"):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.022, 0.024), (0.012, 0.012), (0.010, 0.010)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], "Pelvis",
            "petrel_plumage_bill", (0.80, 0.98), n_seg=10, sub_per_seg=4,
            foot_r=(0.028, 0.008, 0.038), n_claws=3, claw_len=0.016,
            claw_tile="petrel_plumage_bill", claw_sub=(0.80, 0.98),
        )

    return BR.finalize_species_package(
        "battered_stack_petrel", "voth_cliff_racer_flyer", bones, acc, None, {}, [],
        target_L=0.83, target_H=0.39,
        clips=["fly_flap", "glide", "perch_idle", "dive_strike"],
        flying=True, stride_mps=3.60, min_tris=4000, max_tris=15000,
    )


# ==============================================================================
# PART 2: 5 RIGGED ANCIENT KEEPER WALKERS (`ancient_keeper_walkers_rigged.glb`)
# ==============================================================================

ANC_MECH_TILES: Dict[str, Tuple[float, float, float, float]] = {
    "eye_cyan_optic":        (0.00, 0.00, 0.25, 0.25),
    "eye_amber_suboptic":    (0.25, 0.00, 0.50, 0.25),
    "anc_white_ceramic":     (0.50, 0.00, 0.75, 0.25),
    "anc_titanium_trim":     (0.75, 0.00, 1.00, 0.25),
    "anc_carbon_actuator":   (0.00, 0.25, 0.25, 0.50),
    "anc_gold_busbar":       (0.25, 0.25, 0.50, 0.50),
    "anc_work_hazard":       (0.50, 0.25, 0.75, 0.50),
    "anc_chrome_piston":     (0.75, 0.25, 1.00, 0.50),
    "yusar_faraday_copper":  (0.00, 0.50, 0.25, 0.75),
    "yusar_salvage_canvas":  (0.25, 0.50, 0.50, 0.75),
    "anc_emitter_core":      (0.50, 0.50, 0.75, 0.75),
    "anc_rubber_bellows":    (0.75, 0.50, 1.00, 0.75),
}
map_mech_uv = BR.make_uv_mapper(ANC_MECH_TILES, pad=0.008)


def build_ancient_mech_atlas() -> Tuple[bytes, bytes, bytes, bytes]:
    """Synthesizes 1024x1024 3-map PBR + Emissive maps for the 5 Ancient Keeper Walkers:
       - Brushed white/titanium pre-Cataclysm ceramic, dark carbon-steel actuators, gold busbars,
         Ancient work-yellow hazard bumpers, and glowing `#6ff2ff` (`(111, 242, 255)`) cyan optical sensor domes (`rough = 0.04`!).
    """
    S = 1024
    tw = th = 256
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    emissive = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.42, dtype=np.float64)
    metal = np.zeros((S, S), dtype=np.float64)
    ao = np.ones((S, S), dtype=np.float64)

    yy = np.broadcast_to(np.linspace(0.0, 1.0, th)[:, None], (th, tw))
    xx = np.broadcast_to(np.linspace(0.0, 1.0, tw)[None, :], (th, tw))
    f_m = BR._fbm(th, tw, [(16, 16, 0.55), (42, 42, 0.45)], 9201)
    brush_78 = 0.5 + 0.5 * np.sin(xx * TAU * 78.0 + 1.5 * f_m) * np.cos(yy * TAU * 64.0 + 1.1 * f_m)

    def put(col: int, row: int, alb, hgt, rgh, met=0.0, emi=None, tile_ao=None):
        y0, x0 = row * th, col * tw
        albedo[y0:y0 + th, x0:x0 + tw] = np.clip(alb, 0.01, 0.99)
        height[y0:y0 + th, x0:x0 + tw] = hgt
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh, 0.04, 0.99)
        metal[y0:y0 + th, x0:x0 + tw] = np.clip(met, 0.0, 1.0)
        if emi is not None:
            emissive[y0:y0 + th, x0:x0 + tw] = np.clip(emi, 0.0, 1.0)
        if tile_ao is not None:
            ao[y0:y0 + th, x0:x0 + tw] = np.clip(tile_ao, 0.45, 1.0)

    # (0,0) eye_cyan_optic: Glowing `#6ff2ff` (0.435, 0.949, 1.0) cyan optical dome (`rough = 0.04`!)
    rx_e = (xx - 0.5) * 2.0
    ry_e = (yy - 0.5) * 2.0
    rr_e = np.sqrt(rx_e * rx_e + ry_e * ry_e)
    ring_reticle = np.exp(-((rr_e - 0.56) / 0.045) ** 2) + 0.65 * np.exp(-((rr_e - 0.30) / 0.035) ** 2)
    core_glow = np.clip(1.0 - BR.smoothstep(0.0, 0.78, rr_e) + 0.45 * ring_reticle, 0.0, 1.0)
    catch_e = np.exp(-(((rx_e + 0.24) / 0.13) ** 2 + ((ry_e + 0.26) / 0.10) ** 2))
    cyan_rgb = np.array([0.435, 0.949, 1.000])[None, None, :]
    dark_housing = np.array([0.08, 0.14, 0.18])[None, None, :]
    ey_alb = dark_housing * (1.0 - core_glow)[:, :, None] + cyan_rgb * core_glow[:, :, None]
    ey_alb = np.clip(ey_alb + catch_e[:, :, None] * 0.85, 0.02, 1.0)
    ey_emi = cyan_rgb * (0.85 * core_glow[:, :, None])
    put(0, 0, ey_alb, 0.5 + 0.22 * (1.0 - np.clip(rr_e, 0.0, 1.0)), np.full((th, tw), 0.04), met=0.10, emi=ey_emi)

    # (1,0) eye_amber_suboptic: Glowing `#ffc448` amber auxiliary sensor lens (`rough = 0.04`!)
    amb_rgb = np.array([1.00, 0.74, 0.24])[None, None, :]
    am_alb = np.array([0.14, 0.10, 0.06])[None, None, :] * (1.0 - core_glow)[:, :, None] + amb_rgb * core_glow[:, :, None]
    am_alb = np.clip(am_alb + catch_e[:, :, None] * 0.80, 0.02, 1.0)
    put(1, 0, am_alb, 0.5 + 0.20 * (1.0 - np.clip(rr_e, 0.0, 1.0)), np.full((th, tw), 0.04), met=0.10, emi=amb_rgb * (0.65 * core_glow[:, :, None]))

    # (2,0) anc_white_ceramic: Brushed white/titanium pre-Cataclysm composite ceramic armor w/ panel lines & subtle rain-wear
    im_wc = Image.new("RGB", (tw, th), (204, 208, 216))
    im_wch = Image.new("L", (tw, th), 165)
    dwc = ImageDraw.Draw(im_wc)
    dwch = ImageDraw.Draw(im_wch)
    for py_s in (64, 192):
        dwc.line([(0, py_s), (tw, py_s)], fill=(134, 142, 152), width=4)
        dwch.line([(0, py_s), (tw, py_s)], fill=65, width=4)
    dwc.line([(128, 64), (128, 192)], fill=(142, 148, 158), width=3)
    dwch.line([(128, 64), (128, 192)], fill=75, width=3)
    # Pre-Cataclysm Ancient chassis serial code (explicitly sanctioned on Ancient machine chassis!)
    _draw_latin_banner_pil(dwc, dwch, "KP-09 // SEC", (28, 18, 178, 52), (96, 104, 114), h_val=110)
    wc_arr = (np.asarray(im_wc, dtype=np.float64) / 255.0) * (0.92 + 0.10 * brush_78[:, :, None] - 0.06 * f_m[:, :, None])
    wch_arr = np.asarray(im_wch, dtype=np.float64) / 255.0
    put(2, 0, wc_arr, 0.34 * wch_arr + 0.12 * brush_78, 0.32 + 0.10 * f_m, met=0.14)

    # (3,0) anc_titanium_trim: Satin titanium-grey armor bevels & cowls
    ti_arr = np.array([0.62, 0.65, 0.70])[None, None, :] * (0.90 + 0.16 * brush_78[:, :, None])
    put(3, 0, ti_arr, 0.18 * brush_78, 0.32, met=0.68)

    # (0,1) anc_carbon_actuator: Dark carbon-steel hydraulic actuators & joint drums
    cb_arr = np.array([0.16, 0.18, 0.21])[None, None, :] * (0.86 + 0.22 * brush_78[:, :, None])
    put(0, 1, cb_arr, 0.22 * brush_78, 0.36, met=0.82)

    # (1,1) anc_gold_busbar: 24k gold superconducting busbars & brass waveguide collars
    gd_arr = np.array([0.88, 0.70, 0.26])[None, None, :] * (0.90 + 0.16 * brush_78[:, :, None])
    put(1, 1, gd_arr, 0.16 * brush_78, 0.20, met=0.94)

    # (2,1) anc_work_hazard: Ancient industrial work-yellow ceramic (0..0.72) + diagonal black/yellow hazard stripe (0.72..1.0)
    im_hz = Image.new("RGB", (tw, th), (218, 166, 48))
    dhz = ImageDraw.Draw(im_hz)
    dhz.rectangle([0, int(th * 0.72), tw, th], fill=(32, 34, 38))
    for sx_h in range(-th, tw + th, 36):
        dhz.polygon([(sx_h, int(th * 0.72)), (sx_h + 18, int(th * 0.72)), (sx_h - 14, th), (sx_h - 32, th)], fill=(228, 174, 46))
    hz_arr = (np.asarray(im_hz, dtype=np.float64) / 255.0) * (0.90 + 0.14 * brush_78[:, :, None])
    put(2, 1, hz_arr, 0.20 * brush_78, 0.34, met=0.16)

    # (3,1) anc_chrome_piston: Polished chrome hydraulic rods
    ch_arr = np.array([0.86, 0.89, 0.93])[None, None, :] * (0.94 + 0.08 * brush_78[:, :, None])
    put(3, 1, ch_arr, 0.08 * brush_78, 0.14, met=0.95)

    # (0,2) yusar_faraday_copper: Braided Carcosa copper Faraday mesh + HV porcelain standoffs (`Slot_Tack_YusarSalvageRig`)
    mesh_64 = 0.5 + 0.5 * np.sin(xx * TAU * 48.0) * np.sin(yy * TAU * 48.0)
    cu_arr = np.array([0.74, 0.44, 0.24])[None, None, :] * (0.78 + 0.36 * mesh_64[:, :, None])
    put(0, 2, cu_arr, 0.38 * mesh_64, 0.30, met=0.88)

    # (1,2) yusar_salvage_canvas: Oil-tarred Carcosa salvage tarp w/ crooked Latin Yusar stencil (`CARCOSA-HV`)
    im_yu = Image.new("RGB", (tw, th), (58, 56, 48))
    im_yuh = Image.new("L", (tw, th), 120)
    dyu = ImageDraw.Draw(im_yu)
    dyuh = ImageDraw.Draw(im_yuh)
    dyu.rectangle([10, 10, tw - 10, th - 10], outline=(188, 122, 54), width=6)
    _draw_latin_banner_pil(dyu, dyuh, "CARCOSA // YUSAR", (18, 86, tw - 18, 168), (228, 214, 176), h_val=205)
    yu_arr = (np.asarray(im_yu, dtype=np.float64) / 255.0) * (0.88 + 0.18 * brush_78[:, :, None])
    yuh_arr = np.asarray(im_yuh, dtype=np.float64) / 255.0
    put(1, 2, yu_arr, 0.28 * yuh_arr + 0.16 * brush_78, 0.62)

    # (2,2) anc_emitter_core: Intense `#6ff2ff` plasma/arc-welder emitter core (`rough = 0.04`)
    em_c = np.array([0.52, 0.96, 1.00])[None, None, :] * (0.85 + 0.15 * brush_78[:, :, None])
    put(2, 2, em_c, 0.12 * brush_78, 0.04, met=0.15, emi=np.array([0.44, 0.95, 1.00])[None, None, :])

    # (3,2) anc_rubber_bellows: Ribbed dark synthetic actuator bellows & hoses
    rib_b = 0.5 + 0.5 * np.sin(yy * TAU * 36.0)
    rb_arr = np.array([0.13, 0.14, 0.16])[None, None, :] * (0.80 + 0.30 * rib_b[:, :, None])
    put(3, 2, rb_arr, 0.38 * rib_b, 0.68, met=0.05)

    nrm_rgb, orm_rgb = BR._height_to_normal_and_orm(height, rough, metal, ao=ao, strength=2.0)
    return BR._encode_jpg(albedo, 92), BR._encode_jpg(nrm_rgb, 91), BR._encode_jpg(orm_rgb, 91), BR._encode_jpg(emissive, 90)


def _add_cyan_sensor_dome(
    acc: BR.SkinnedBuilder, side_sign: float, pos: Tuple[float, float, float], radius: float,
    bone_nm: str, gaze_dir: Tuple[float, float, float], ref_pts: Optional[np.ndarray] = None,
    tile: str = "eye_cyan_optic", bezel_tile: str = "anc_gold_busbar",
) -> None:
    """Seats a `rough = 0.04` 3D `#6ff2ff` cyan optical dome inside a machined gold/titanium bezel collar."""
    ctr = acc.add_gaze_eye(
        side_sign, pos, radius, bone_nm, tile, gaze_dir=gaze_dir,
        eyelid_tile=None, ref_pts=ref_pts, n_lat=12, n_lon=18,
    )
    acc.add_torus(ctr - BR.normalize(gaze_dir) * (radius * 0.12), gaze_dir, radius * 1.04, radius * 0.18, bone_nm, bezel_tile, (0.04, 0.96))


def build_anc_watcher() -> Dict:
    """1. `anc_watcher` — Digitigrade reconnaissance biped w/ spherical white ceramic pod-head (`krator-mechs-ancient-watcher.js`),
    under-slung hook claw, whip aerials, gold busbars, and twin `#6ff2ff` `rough = 0.04` ocular lenses."""
    bones = [
        ("Pelvis",    None,        ( 0.00, 1.12, -0.04)),
        ("Torso",     "Pelvis",    ( 0.00, 1.38,  0.02)),
        ("Head",      "Torso",     ( 0.00, 1.66,  0.10)),
        ("Claw",      "Torso",     ( 0.00, 1.24,  0.18)),
        ("LegL_Hip",  "Pelvis",    ( 0.24, 1.08, -0.04)),
        ("LegL_Knee", "LegL_Hip",  ( 0.28, 0.66,  0.18)),
        ("LegL_Hock", "LegL_Knee", ( 0.27, 0.34, -0.14)),
        ("LegL_Foot", "LegL_Hock", ( 0.27, 0.05,  0.08)),
        ("LegR_Hip",  "Pelvis",    (-0.24, 1.08, -0.04)),
        ("LegR_Knee", "LegR_Hip",  (-0.28, 0.66,  0.18)),
        ("LegR_Hock", "LegR_Knee", (-0.27, 0.34, -0.14)),
        ("LegR_Foot", "LegR_Hock", (-0.27, 0.05,  0.08)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = BR.SkinnedBuilder(bnames, map_mech_uv)

    # Compact carbon-steel hip gimbal (`Pelvis`) + articulated neck/gyros (`Torso`)
    acc.add_box((0.0, 1.12, -0.04), (0.24, 0.11, 0.18), "Pelvis", "anc_carbon_actuator", (0.04, 0.96))
    acc.add_tube([[0.0, 1.18, -0.02], [0.0, 1.46, 0.04]], [[0.11, 0.11], [0.13, 0.13]], "Torso", "anc_rubber_bellows", (0.04, 0.96), n_seg=12)
    acc.add_box((0.0, 1.38, -0.14), (0.20, 0.16, 0.12), "Torso", "anc_white_ceramic", (0.04, 0.96))
    acc.add_torus((0.0, 1.50, 0.06), (0.0, 1.0, 0.0), 0.14, 0.024, "Torso", "anc_gold_busbar", (0.04, 0.96))

    # Canonical `an_watcher` spherical white ceramic sensor-head (`Head`), equatorial band, crown tell-lamp & twin whip aerials!
    acc.add_ellipsoid((0.0, 1.70, 0.10), (0.31, 0.28, 0.33), "Head", "anc_white_ceramic", (0.02, 0.98), n_lat=14, n_lon=22)
    acc.add_torus((0.0, 1.68, 0.10), (0.0, 1.0, 0.0), 0.315, 0.032, "Head", "anc_titanium_trim", (0.04, 0.96))
    # Forward optical visor housing + twin `#6ff2ff` `rough = 0.04` 3D ocular lenses!
    acc.add_box((0.0, 1.70, 0.36), (0.20, 0.09, 0.10), "Head", "anc_carbon_actuator", (0.04, 0.96))
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        _add_cyan_sensor_dome(acc, s, (s * 0.092, 1.70, 0.455), 0.056, "Head", (s * 0.12, 0.0, 0.99), ref_pts=head_snap)
        # Twin rear swept whip aerials (`an_watcher` L74)
        acc.add_tube([[s * 0.12, 1.94, -0.04], [s * 0.16, 2.18, -0.18], [s * 0.18, 2.34, -0.30]],
                     [[0.014, 0.014], [0.008, 0.008], [0.004, 0.004]], "Head", "anc_titanium_trim", (0.04, 0.96), n_seg=6)
    # Crown tell-lamp dome
    _add_cyan_sensor_dome(acc, 1.0, (0.0, 1.99, 0.08), 0.034, "Head", (0.0, 1.0, 0.05), tile="eye_amber_suboptic")

    # Folded ventral manipulator hook-claw (`an_watcher` L89-95)
    claw_pts = BR.catmull_rom([
        [0.0, 1.26, 0.18, 0.030, 0.030],
        [0.0, 1.04, 0.30, 0.022, 0.022],
        [0.0, 0.94, 0.42, 0.018, 0.018],
        [0.0, 1.02, 0.48, 0.008, 0.008],
    ], 12)
    acc.add_tube(claw_pts[:, :3], claw_pts[:, 3:5], "Claw", "anc_chrome_piston", (0.04, 0.96), n_seg=8)

    # Agile reverse-jointed digitigrade reconnaissance biped legs w/ white ceramic thigh plates & chrome hydraulic struts
    for s, pre in ((1.0, "LegL"), (-1.0, "LegR")):
        hip, knee, hock, foot = jmap[f"{pre}_Hip"], jmap[f"{pre}_Knee"], jmap[f"{pre}_Hock"], jmap[f"{pre}_Foot"]
        acc.add_ellipsoid(hip, (0.075, 0.075, 0.075), f"{pre}_Hip", "anc_carbon_actuator", (0.04, 0.96), n_lat=7, n_lon=10)
        acc.add_tube([hip, knee], [[0.082, 0.095], [0.062, 0.072]], f"{pre}_Hip", "anc_white_ceramic", (0.04, 0.96), n_seg=10)
        acc.add_ellipsoid(knee, (0.065, 0.065, 0.065), f"{pre}_Knee", "anc_gold_busbar", (0.04, 0.96), n_lat=7, n_lon=10)
        acc.add_tube([knee, hock], [[0.055, 0.062], [0.042, 0.048]], f"{pre}_Knee", "anc_carbon_actuator", (0.04, 0.96), n_seg=10)
        acc.add_tube([knee + np.array([0.0, -0.05, -0.05]), hock + np.array([0.0, 0.06, 0.04])],
                     [[0.018, 0.018], [0.018, 0.018]], f"{pre}_Knee", "anc_chrome_piston", (0.04, 0.96), n_seg=7)
        acc.add_tube([hock, foot], [[0.040, 0.045], [0.032, 0.036]], f"{pre}_Hock", "anc_white_ceramic", (0.04, 0.96), n_seg=10)
        # Splayed 2-toe digitigrade foot + rear stabilizer spur resting at `y = 0.0`
        acc.add_box(foot + np.array([0.0, -0.01, 0.06]), (0.085, 0.040, 0.14), f"{pre}_Foot", "anc_carbon_actuator", (0.04, 0.96))
        for ts in (-0.048, 0.048):
            acc.add_tube([foot + np.array([ts, -0.01, 0.14]), foot + np.array([ts * 1.2, -0.025, 0.25])],
                         [[0.026, 0.022], [0.010, 0.010]], f"{pre}_Foot", "anc_titanium_trim", (0.04, 0.96), n_seg=6)

    return BR.finalize_species_package(
        "anc_watcher", "anc_biped_mech", bones, acc, None, {}, [],
        target_L=1.25, target_H=2.15,
        clips=["walk", "walk_cycle", "run", "idle_graze", "patrol_scan", "idle_breathe", "attack_strike", "rear_roar"],
        flying=False, stride_mps=2.30, min_tris=4200, max_tris=15000,
    )


def build_anc_trooper() -> Dict:
    """2. `anc_trooper` — Armored hunched bipedal Keeper sentinel (`krator-mechs-ancient-trooper.js`, 2.95 m)
    w/ rotary pulse-arm, heavy left composite shield-vane, shoulder cannon & glowing `#6ff2ff` cyan optics."""
    bones = [
        ("Pelvis",      None,         ( 0.00, 1.38, -0.10)),
        ("Torso",       "Pelvis",     ( 0.00, 1.62, -0.04)),
        ("Head",        "Torso",      ( 0.00, 2.38,  0.22)),
        ("ShoulderGun", "Torso",      (-0.48, 2.52, -0.08)),
        ("ArmL_Upper",  "Torso",      ( 0.58, 2.22,  0.04)),
        ("ArmL_Fore",   "ArmL_Upper", ( 0.64, 1.68,  0.12)),
        ("ArmR_Upper",  "Torso",      (-0.58, 2.22,  0.04)),
        ("ArmR_Fore",   "ArmR_Upper", (-0.62, 1.68,  0.18)),
        ("LegL_Hip",    "Pelvis",     ( 0.28, 1.30, -0.08)),
        ("LegL_Knee",   "LegL_Hip",   ( 0.31, 0.68,  0.06)),
        ("LegL_Foot",   "LegL_Knee",  ( 0.32, 0.08, -0.02)),
        ("LegR_Hip",    "Pelvis",     (-0.28, 1.30, -0.08)),
        ("LegR_Knee",   "LegR_Hip",   (-0.31, 0.68,  0.06)),
        ("LegR_Foot",   "LegR_Knee",  (-0.32, 0.08, -0.02)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = BR.SkinnedBuilder(bnames, map_mech_uv)

    # Pelvis chassis + hunched white ceramic torso carapace + rear power-cell pack w/ twin cooling towers (`an_trooper` L66-80)
    acc.add_box((0.0, 1.38, -0.08), (0.36, 0.17, 0.26), "Pelvis", "anc_carbon_actuator", (0.04, 0.96))
    acc.add_box((0.0, 1.36, 0.18), (0.24, 0.14, 0.05), "Pelvis", "anc_white_ceramic", (0.04, 0.96))
    acc.add_tube([[0.0, 1.50, -0.08], [0.0, 1.72, -0.04]], [[0.18, 0.18], [0.22, 0.20]], "Torso", "anc_rubber_bellows", (0.04, 0.96), n_seg=12)
    acc.add_box((0.0, 2.06, 0.04), (0.50, 0.38, 0.34), "Torso", "anc_white_ceramic", (0.02, 0.98), rot3=rot_x(0.22))
    acc.add_box((0.0, 2.08, -0.40), (0.38, 0.32, 0.16), "Torso", "anc_carbon_actuator", (0.04, 0.96))
    for s in (-1.0, 1.0):
        acc.add_tube([[s * 0.22, 2.36, -0.44], [s * 0.22, 2.72, -0.46]], [[0.068, 0.068], [0.058, 0.058]], "Torso", "anc_titanium_trim", (0.04, 0.96), n_seg=10)
        acc.add_box((s * 0.56, 2.38, 0.02), (0.22, 0.11, 0.24), "Torso", "anc_white_ceramic", (0.04, 0.96), rot3=rot_z(-s * 0.20))
        acc.add_tube([[s * 0.34, 1.88, -0.28], [s * 0.44, 2.28, -0.10]], [[0.026, 0.026], [0.026, 0.026]], "Torso", "anc_gold_busbar", (0.04, 0.96), n_seg=7)

    # Low hunched visored sentinel helm (`Head`) + `#6ff2ff` `rough = 0.04` 3D cyan optical domes!
    acc.add_ellipsoid((0.0, 2.50, 0.24), (0.21, 0.17, 0.24), "Head", "anc_titanium_trim", (0.04, 0.96), n_lat=10, n_lon=16)
    acc.add_box((0.0, 2.44, 0.36), (0.18, 0.06, 0.10), "Head", "anc_carbon_actuator", (0.04, 0.96))
    head_snap = np.vstack(acc.pos)
    _add_cyan_sensor_dome(acc, 1.0, (0.0, 2.45, 0.46), 0.042, "Head", (0.0, -0.05, 1.0), ref_pts=head_snap)
    for s in (-1.0, 1.0):
        _add_cyan_sensor_dome(acc, s, (s * 0.095, 2.45, 0.44), 0.028, "Head", (s * 0.24, -0.05, 0.97), ref_pts=head_snap)

    # Right-shoulder drum-fed cannon (`ShoulderGun`, `an_trooper` L93-102)
    acc.add_box((-0.48, 2.58, 0.18), (0.11, 0.11, 0.38), "ShoulderGun", "anc_carbon_actuator", (0.04, 0.96))
    acc.add_tube([[-0.48, 2.58, 0.54], [-0.48, 2.58, 1.12]], [[0.048, 0.048], [0.044, 0.044]], "ShoulderGun", "anc_titanium_trim", (0.04, 0.96), n_seg=10)
    acc.add_tube([[-0.68, 2.54, 0.04], [-0.56, 2.54, 0.04]], [[0.15, 0.15], [0.15, 0.15]], "ShoulderGun", "anc_white_ceramic", (0.04, 0.96), n_seg=12)

    # Left Arm (`ArmL_Upper` / `ArmL_Fore`): Heavy composite riot/blast Shield-Vane (`an_trooper` heavy forearm shield!)
    acc.add_tube([jmap["ArmL_Upper"], jmap["ArmL_Fore"]], [[0.10, 0.10], [0.09, 0.09]], "ArmL_Upper", "anc_carbon_actuator", (0.04, 0.96), n_seg=10)
    acc.add_box((0.66, 1.40, 0.22), (0.14, 0.32, 0.16), "ArmL_Fore", "anc_carbon_actuator", (0.04, 0.96))
    # Broad curved white-ceramic & gold-busbar Shield-Vane mounted outside left forearm!
    acc.add_box((0.78, 1.42, 0.28), (0.055, 0.54, 0.34), "ArmL_Fore", "anc_white_ceramic", (0.02, 0.98), rot3=rot_y(-0.22))
    acc.add_box((0.82, 1.42, 0.29), (0.025, 0.46, 0.06), "ArmL_Fore", "anc_gold_busbar", (0.04, 0.96), rot3=rot_y(-0.22))

    # Right Arm (`ArmR_Upper` / `ArmR_Fore`): Rotary 3-barrel Pulse-Arm w/ gold coil & cyan muzzle core!
    acc.add_tube([jmap["ArmR_Upper"], jmap["ArmR_Fore"]], [[0.10, 0.10], [0.09, 0.09]], "ArmR_Upper", "anc_carbon_actuator", (0.04, 0.96), n_seg=10)
    acc.add_box((-0.62, 1.48, 0.28), (0.15, 0.16, 0.24), "ArmR_Fore", "anc_white_ceramic", (0.04, 0.96))
    acc.add_torus((-0.62, 1.44, 0.52), (0.0, 0.0, 1.0), 0.095, 0.022, "ArmR_Fore", "anc_gold_busbar", (0.04, 0.96))
    for k in range(3):
        ba = k * TAU / 3.0
        bx = -0.62 + 0.055 * math.cos(ba)
        by = 1.44 + 0.055 * math.sin(ba)
        acc.add_tube([[bx, by, 0.46], [bx, by, 0.92]], [[0.024, 0.024], [0.022, 0.022]], "ArmR_Fore", "anc_chrome_piston", (0.04, 0.96), n_seg=8)
    acc.add_ellipsoid((-0.62, 1.44, 0.88), (0.042, 0.042, 0.042), "ArmR_Fore", "anc_emitter_core", (0.04, 0.96), n_lat=6, n_lon=10)

    # Armored bipedal legs w/ white ceramic thigh shells, rubber shin bellows, chrome pistons & stomping feet (`y = 0.0`)
    for s, pre in ((1.0, "LegL"), (-1.0, "LegR")):
        hip, knee, foot = jmap[f"{pre}_Hip"], jmap[f"{pre}_Knee"], jmap[f"{pre}_Foot"]
        acc.add_box(0.5 * (hip + knee), (0.14, 0.30, 0.16), f"{pre}_Hip", "anc_white_ceramic", (0.04, 0.96))
        acc.add_ellipsoid(knee, (0.10, 0.10, 0.10), f"{pre}_Knee", "anc_carbon_actuator", (0.04, 0.96), n_lat=7, n_lon=10)
        acc.add_tube([knee, foot], [[0.095, 0.095], [0.075, 0.075]], f"{pre}_Knee", "anc_rubber_bellows", (0.04, 0.96), n_seg=10)
        acc.add_box(knee + np.array([0.0, -0.24, 0.09]), (0.10, 0.18, 0.04), f"{pre}_Knee", "anc_white_ceramic", (0.04, 0.96))
        acc.add_tube([hip + np.array([0.0, -0.22, -0.14]), knee + np.array([0.0, -0.20, -0.10])],
                     [[0.028, 0.028], [0.024, 0.024]], f"{pre}_Knee", "anc_chrome_piston", (0.04, 0.96), n_seg=7)
        acc.add_box(foot + np.array([0.0, -0.03, 0.06]), (0.145, 0.050, 0.24), f"{pre}_Foot", "anc_carbon_actuator", (0.04, 0.96))

    return BR.finalize_species_package(
        "anc_trooper", "anc_biped_mech", bones, acc, None, {}, [],
        target_L=1.68, target_H=2.92,
        clips=["walk", "walk_cycle", "run", "idle_graze", "patrol_scan", "idle_breathe", "attack_strike", "rear_roar"],
        flying=False, stride_mps=1.75, min_tris=4500, max_tris=15000,
    )


def build_anc_tripod() -> Dict:
    """3. `anc_tripod` — 5.2 m towering 3-legged valley interdiction strider (`krator-mechs-ancient-tripod.js`)
    w/ cowled lozenge hull, underslung beam-lance emitter, 3 belly feelers & triple `#6ff2ff` `rough = 0.04` cyan optics."""
    H_BODY = 4.35
    leg_specs = [
        ("LegFL",  0.95),
        ("LegFR", -0.95),
        ("LegR",   math.pi),
    ]
    bones: List[Tuple[str, Optional[str], Tuple[float, float, float]]] = [
        ("Body",    None,   ( 0.00, H_BODY,        0.00)),
        ("Head",    "Body", ( 0.00, H_BODY - 0.04, 1.18)),
        ("Lance",   "Body", ( 0.00, H_BODY - 0.40, 0.36)),
        ("Feeler0", "Body", ( 0.28, H_BODY - 0.48,-0.18)),
        ("Feeler1", "Body", (-0.28, H_BODY - 0.48,-0.18)),
        ("Feeler2", "Body", ( 0.00, H_BODY - 0.48,-0.58)),
    ]
    for lnm, ang in leg_specs:
        sx, sz = math.sin(ang), math.cos(ang)
        bones.append((f"{lnm}_Hip",  "Body",       (sx * 0.54, H_BODY - 0.18, sz * 0.54)))
        bones.append((f"{lnm}_Knee", f"{lnm}_Hip", (sx * 1.48, H_BODY + 0.12, sz * 1.48)))
        bones.append((f"{lnm}_Foot", f"{lnm}_Knee",(sx * 2.08, 0.16,          sz * 2.08)))

    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = BR.SkinnedBuilder(bnames, map_mech_uv)

    # White-ceramic lozenge hull + dorsal spine fins + rear exhaust rings (`an_tripod` L56-68)
    acc.add_ellipsoid((0.0, H_BODY + 0.08, 0.05), (0.72, 0.46, 1.22), "Body", "anc_white_ceramic", (0.02, 0.98), n_lat=14, n_lon=22)
    acc.add_ellipsoid((0.0, H_BODY - 0.26, 0.00), (0.52, 0.30, 0.88), "Body", "anc_carbon_actuator", (0.04, 0.96), n_lat=10, n_lon=16)
    acc.add_box((0.0, H_BODY + 0.48, -0.18), (0.18, 0.18, 1.15), "Body", "anc_titanium_trim", (0.04, 0.96))
    for i in range(5):
        acc.add_box((0.0, H_BODY + 0.58, -0.68 + i * 0.26), (0.30, 0.038, 0.065), "Body", "anc_gold_busbar", (0.04, 0.96))
    for i in range(3):
        acc.add_torus((0.0, H_BODY - 0.04, -1.24 - i * 0.09), (0.0, 0.0, 1.0), 0.24 - i * 0.03, 0.035, "Body", "anc_titanium_trim", (0.04, 0.96))

    # Hooded prow sensor `Head` + TRIPLE `#6ff2ff` `rough = 0.04` 3D cyan optical sensor domes (`an_tripod` L70-78)!
    acc.add_ellipsoid((0.0, H_BODY + 0.10, 1.42), (0.40, 0.32, 0.52), "Head", "anc_white_ceramic", (0.02, 0.98), n_lat=12, n_lon=18)
    acc.add_ellipsoid((0.0, H_BODY - 0.02, 1.42), (0.30, 0.24, 0.40), "Head", "anc_carbon_actuator", (0.04, 0.96), n_lat=10, n_lon=16)
    head_snap = np.vstack(acc.pos)
    _add_cyan_sensor_dome(acc, 1.0, (0.0, H_BODY - 0.02, 1.82), 0.082, "Head", (0.0, -0.10, 0.99), ref_pts=head_snap)
    for s in (-1.0, 1.0):
        _add_cyan_sensor_dome(acc, s, (s * 0.20, H_BODY - 0.05, 1.74), 0.056, "Head", (s * 0.38, -0.10, 0.92), ref_pts=head_snap)

    # 3 trailing segmented belly feeler-tendrils (`Feeler0..2`)
    for i_f, fnm in enumerate(("Feeler0", "Feeler1", "Feeler2")):
        fp = jmap[fnm]
        flen = 1.45 + i_f * 0.16
        f_pts = BR.catmull_rom([
            [fp[0], fp[1], fp[2], 0.048, 0.048],
            [fp[0] * 1.1, fp[1] - 0.5 * flen, fp[2] - 0.12, 0.034, 0.034],
            [fp[0] * 0.9, fp[1] - flen, fp[2] - 0.06, 0.020, 0.020],
        ], 14)
        acc.add_tube(f_pts[:, :3], f_pts[:, 3:5], fnm, "anc_rubber_bellows", (0.04, 0.96), n_seg=8)
        acc.add_ellipsoid(f_pts[-1, :3], (0.032, 0.032, 0.032), fnm, "anc_gold_busbar", (0.04, 0.96), n_lat=6, n_lon=8)

    # Underslung pitching Beam-Lance emitter (`Lance`, `an_tripod` L94-108) w/ gold focusing collars & cyan muzzle!
    lp = jmap["Lance"]
    acc.add_tube([[lp[0], lp[1], lp[2] - 0.38], [lp[0], lp[1], lp[2] + 1.92]],
                 [[0.11, 0.11], [0.068, 0.068]], "Lance", "anc_white_ceramic", (0.04, 0.96), n_seg=12)
    for k in range(4):
        acc.add_torus((lp[0], lp[1], lp[2] + 0.25 + k * 0.44), (0.0, 0.0, 1.0), 0.105 - k * 0.008, 0.022, "Lance", "anc_gold_busbar", (0.04, 0.96))
    acc.add_ellipsoid((lp[0], lp[1], lp[2] + 1.98), (0.088, 0.088, 0.088), "Lance", "anc_emitter_core", (0.04, 0.96), n_lat=8, n_lon=12)

    # 3 towering splayed stilt legs (`Hip` rising outward to high `Knee`, then long tapering shin down to 3-claw `Foot` at `y = 0.0`!)
    for lnm, ang in leg_specs:
        hip, knee, foot = jmap[f"{lnm}_Hip"], jmap[f"{lnm}_Knee"], jmap[f"{lnm}_Foot"]
        acc.add_ellipsoid(hip, (0.20, 0.20, 0.20), f"{lnm}_Hip", "anc_carbon_actuator", (0.04, 0.96), n_lat=8, n_lon=12)
        acc.add_tube([hip, knee], [[0.18, 0.18], [0.16, 0.16]], f"{lnm}_Hip", "anc_white_ceramic", (0.04, 0.96), n_seg=12)
        acc.add_ellipsoid(knee, (0.22, 0.22, 0.22), f"{lnm}_Knee", "anc_titanium_trim", (0.04, 0.96), n_lat=8, n_lon=12)
        acc.add_tube([knee, foot], [[0.16, 0.16], [0.068, 0.068]], f"{lnm}_Knee", "anc_white_ceramic", (0.04, 0.96), n_seg=12)
        # Hydraulic actuator piston bridging thigh & shin + gold conduit rings
        acc.add_tube([0.45 * hip + 0.55 * knee + np.array([0.0, -0.22, 0.0]), knee * 0.78 + foot * 0.22],
                     [[0.045, 0.045], [0.036, 0.036]], f"{lnm}_Knee", "anc_chrome_piston", (0.04, 0.96), n_seg=8)
        for rk in (0.25, 0.50, 0.72):
            rp = knee * (1.0 - rk) + foot * rk
            acc.add_torus(rp, knee - foot, 0.165 * (1.0 - 0.52 * rk), 0.022, f"{lnm}_Knee", "anc_carbon_actuator", (0.04, 0.96))
        # 3-toed heavy interdiction claw foot resting cleanly at `y = 0.0`
        acc.add_ellipsoid(foot, (0.18, 0.10, 0.18), f"{lnm}_Foot", "anc_carbon_actuator", (0.04, 0.96), n_lat=7, n_lon=12)
        for ti in range(3):
            ta = ang + (ti - 1) * 0.68
            t_end = np.array([foot[0] + math.sin(ta) * 0.36, 0.02, foot[2] + math.cos(ta) * 0.36])
            acc.add_tube([foot, t_end], [[0.065, 0.055], [0.024, 0.018]], f"{lnm}_Foot", "anc_titanium_trim", (0.04, 0.96), n_seg=7)

    return BR.finalize_species_package(
        "anc_tripod", "anc_tripod_mech", bones, acc, None, {}, [],
        target_L=4.65, target_H=5.20,
        clips=["walk", "walk_cycle", "run", "idle_graze", "patrol_scan", "idle_breathe", "attack_strike", "rear_roar"],
        flying=False, stride_mps=2.85, min_tris=4600, max_tris=15000,
    )


def build_anc_lifter() -> Dict:
    """4. `anc_lifter` — Heavy 4-limbed industrial gantry/salvage loader walker (`krator-mechs-ancient-lifter.js`
    silhouette adapted onto 4 heavy articulated industrial walker limbs + twin hydraulic loader claws +
    `Slot_Tack_YusarSalvageRig` Faraday-caged Carcosa salvage rig!)."""
    YB = 1.65
    bones: List[Tuple[str, Optional[str], Tuple[float, float, float]]] = [
        ("Body",           None,             ( 0.00, YB,        0.00)),
        ("Head",           "Body",           ( 0.00, YB - 0.04, 0.98)),
        ("Winch",          "Body",           ( 0.00, YB - 0.36, 0.06)),
        ("ClawL_Shoulder", "Body",           ( 0.62, YB - 0.16, 0.82)),
        ("ClawL_Fore",     "ClawL_Shoulder", ( 0.74, YB - 0.56, 1.34)),
        ("ClawR_Shoulder", "Body",           (-0.62, YB - 0.16, 0.82)),
        ("ClawR_Fore",     "ClawR_Shoulder", (-0.74, YB - 0.56, 1.34)),
        ("Socket_Rider",   "Body",           ( 0.00, YB + 0.42,-0.10)),
        ("HitchSocket",    "Body",           ( 0.00, YB - 0.18,-1.18)),
    ]
    quad_legs = [
        ("LegFL",  0.88,  0.76),
        ("LegFR", -0.88,  0.76),
        ("LegBL",  0.88, -0.76),
        ("LegBR", -0.88, -0.76),
    ]
    for lnm, lx, lz in quad_legs:
        bones.append((f"{lnm}_Hip",  "Body",       (lx,        YB - 0.10, lz)))
        bones.append((f"{lnm}_Knee", f"{lnm}_Hip", (lx * 1.48, YB * 0.56, lz * 1.18)))
        bones.append((f"{lnm}_Foot", f"{lnm}_Knee",(lx * 1.56, 0.08,      lz * 1.24)))

    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = BR.SkinnedBuilder(bnames, map_mech_uv)

    # Wide flat brushed-white & work-yellow gantry slab hull w/ hazard bumpers (`an_lifter` L64-75)
    acc.add_box((0.0, YB + 0.06, 0.0), (0.96, 0.28, 0.92), "Body", "anc_white_ceramic", (0.02, 0.98))
    acc.add_box((0.0, YB + 0.30, -0.10), (0.72, 0.10, 0.64), "Body", "anc_work_hazard", (0.04, 0.68))
    for sz in (-0.94, 0.94):
        acc.add_box((0.0, YB - 0.06, sz), (0.92, 0.11, 0.06), "Body", "anc_work_hazard", (0.72, 0.98))
    for i in range(4):
        acc.add_box((-0.48 + i * 0.32, YB + 0.36, 0.36), (0.11, 0.025, 0.22), "Body", "anc_carbon_actuator", (0.04, 0.96))
    acc.add_torus((0.0, YB - 0.32, 0.06), (0.0, 1.0, 0.0), 0.26, 0.055, "Winch", "anc_gold_busbar", (0.04, 0.96))
    acc.add_tube([[0.0, YB - 0.36, 0.06], [0.0, YB - 0.98, 0.08], [0.0, YB - 1.08, 0.18]],
                 [[0.032, 0.032], [0.028, 0.028], [0.018, 0.018]], "Winch", "anc_chrome_piston", (0.04, 0.96), n_seg=8)

    # Front sensor visor strip (`Head`) w/ twin `#6ff2ff` `rough = 0.04` 3D cyan optical domes & amber crown beacon!
    acc.add_box((0.0, YB - 0.04, 1.04), (0.48, 0.16, 0.12), "Head", "anc_titanium_trim", (0.04, 0.96))
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        _add_cyan_sensor_dome(acc, s, (s * 0.22, YB - 0.03, 1.17), 0.062, "Head", (s * 0.12, 0.0, 0.99), ref_pts=head_snap)
    _add_cyan_sensor_dome(acc, 1.0, (0.0, YB + 0.15, 1.06), 0.040, "Head", (0.0, 0.35, 0.94), tile="eye_amber_suboptic")

    # Twin heavy forward articulated hydraulic loader claws (`ClawL_*`, `ClawR_*`)
    for s, pre in ((1.0, "ClawL"), (-1.0, "ClawR")):
        sh, fr = jmap[f"{pre}_Shoulder"], jmap[f"{pre}_Fore"]
        acc.add_tube([sh, fr], [[0.095, 0.095], [0.082, 0.082]], f"{pre}_Shoulder", "anc_work_hazard", (0.04, 0.68), n_seg=10)
        acc.add_tube([sh + np.array([0.0, 0.12, -0.06]), fr + np.array([0.0, 0.08, -0.08])],
                     [[0.028, 0.028], [0.024, 0.024]], f"{pre}_Shoulder", "anc_chrome_piston", (0.04, 0.96), n_seg=7)
        acc.add_box(fr, (0.11, 0.10, 0.12), f"{pre}_Fore", "anc_carbon_actuator", (0.04, 0.96))
        for jaw_s in (-1.0, 1.0):
            p_pts = BR.catmull_rom([
                fr + np.array([jaw_s * 0.065, 0.0, 0.08]),
                fr + np.array([jaw_s * 0.115, -0.03, 0.28]),
                fr + np.array([jaw_s * 0.035, -0.05, 0.44]),
            ], 8)
            acc.add_tube(p_pts, [[0.032, 0.045]] * 5 + [[0.016, 0.026]] * 3, f"{pre}_Fore", "anc_titanium_trim", (0.04, 0.96), n_seg=8)

    # 4 heavy industrial gantry outrigger walker limbs
    for lnm, lx, lz in quad_legs:
        hip, knee, foot = jmap[f"{lnm}_Hip"], jmap[f"{lnm}_Knee"], jmap[f"{lnm}_Foot"]
        acc.add_box(0.5 * (hip + knee), (0.11, 0.12, 0.34), f"{lnm}_Hip", "anc_white_ceramic", (0.04, 0.96),
                    rot3=rot_y(math.atan2(knee[0] - hip[0], knee[2] - hip[2])))
        acc.add_ellipsoid(knee, (0.13, 0.13, 0.13), f"{lnm}_Knee", "anc_carbon_actuator", (0.04, 0.96), n_lat=7, n_lon=10)
        acc.add_tube([knee, foot], [[0.115, 0.115], [0.088, 0.088]], f"{lnm}_Knee", "anc_work_hazard", (0.04, 0.68), n_seg=10)
        acc.add_tube([knee + np.array([0.0, 0.10, 0.0]), 0.35 * knee + 0.65 * foot + np.array([0.0, 0.0, 0.06])],
                     [[0.032, 0.032], [0.028, 0.028]], f"{lnm}_Knee", "anc_chrome_piston", (0.04, 0.96), n_seg=7)
        acc.add_box(foot + np.array([0.0, -0.03, 0.0]), (0.20, 0.055, 0.22), f"{lnm}_Foot", "anc_carbon_actuator", (0.04, 0.96))

    # Cultural Tack: `Slot_Tack_YusarSalvageRig` — Braided Carcosa copper Faraday cage, HV Leiden jars & salvage crates!
    t_yusar = BR.SkinnedBuilder(bnames, map_mech_uv)
    deck_y = YB + 0.40
    t_yusar.add_box((0.0, deck_y + 0.05, -0.10), (0.82, 0.06, 0.78), "Body", "yusar_salvage_canvas", (0.04, 0.96))
    # Copper Faraday-cage ribs arching over dorsal salvage platform
    for rz in (-0.72, -0.10, 0.52):
        rib_pts = BR.catmull_rom([
            [-0.78, deck_y + 0.06, rz],
            [-0.68, deck_y + 0.68, rz],
            [ 0.00, deck_y + 0.92, rz],
            [ 0.68, deck_y + 0.68, rz],
            [ 0.78, deck_y + 0.06, rz],
        ], 15)
        t_yusar.add_tube(rib_pts, [[0.028, 0.028]] * 15, "Body", "yusar_faraday_copper", (0.04, 0.96), n_seg=8)
    for rx_bar in (-0.52, 0.0, 0.52):
        t_yusar.add_tube([[rx_bar, deck_y + 0.78, -0.74], [rx_bar, deck_y + 0.78, 0.54]],
                         [[0.020, 0.020], [0.020, 0.020]], "Body", "yusar_faraday_copper", (0.04, 0.96), n_seg=6)
    # 4 glowing HV Ley-capacitor jars + Carcosa stenciled salvage crate
    for cx_j in (-0.52, 0.52):
        for cz_j in (-0.48, 0.22):
            t_yusar.add_tube([[cx_j, deck_y + 0.08, cz_j], [cx_j, deck_y + 0.52, cz_j]],
                             [[0.085, 0.085], [0.078, 0.078]], "Body", "anc_emitter_core", (0.04, 0.96), n_seg=10)
            t_yusar.add_torus((cx_j, deck_y + 0.50, cz_j), (0.0, 1.0, 0.0), 0.088, 0.018, "Body", "anc_gold_busbar", (0.04, 0.96))
    t_yusar.add_box((0.0, deck_y + 0.24, -0.44), (0.34, 0.18, 0.28), "Body", "yusar_salvage_canvas", (0.02, 0.98))

    return BR.finalize_species_package(
        "anc_lifter", "anc_quad_mech", bones, acc, None,
        {"Slot_Tack_YusarSalvageRig": t_yusar}, ["Socket_Rider", "HitchSocket"],
        target_L=3.15, target_H=2.25,
        clips=["walk", "walk_cycle", "run", "idle_graze", "patrol_scan", "idle_breathe", "attack_strike", "rear_roar"],
        flying=False, stride_mps=1.55, min_tris=4600, max_tris=15000,
    )


def build_anc_mender() -> Dict:
    """5. `anc_mender` — Multi-limbed spider-like 6-legged maintenance & conduit-welder automaton (`krator-mechs-ancient-mender.js`)
    w/ domed pod, triple `#6ff2ff` `rough = 0.04` cyan lenses & twin precision dorsal arc-welder arms."""
    YB = 0.54
    hex_angs = [0.72, -0.72, 1.57, -1.57, 2.42, -2.42]
    bones: List[Tuple[str, Optional[str], Tuple[float, float, float]]] = [
        ("Body",          None,            ( 0.00, YB,        0.00)),
        ("Head",          "Body",          ( 0.00, YB + 0.02, 0.34)),
        ("WeldArmL_Base", "Body",          ( 0.14, YB + 0.16,-0.08)),
        ("WeldArmL_Fore", "WeldArmL_Base", ( 0.18, YB + 0.42, 0.16)),
        ("WeldArmR_Base", "Body",          (-0.14, YB + 0.16,-0.08)),
        ("WeldArmR_Fore", "WeldArmR_Base", (-0.18, YB + 0.42, 0.16)),
    ]
    for i, ang in enumerate(hex_angs):
        sx, sz = math.sin(ang), math.cos(ang)
        bones.append((f"Leg{i}_Hip",  "Body",        (sx * 0.28, YB - 0.06, sz * 0.28)))
        bones.append((f"Leg{i}_Knee", f"Leg{i}_Hip", (sx * 0.58, YB + 0.06, sz * 0.58)))
        bones.append((f"Leg{i}_Foot", f"Leg{i}_Knee",(sx * 0.72, 0.04,      sz * 0.72)))

    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = BR.SkinnedBuilder(bnames, map_mech_uv)

    # Domed brushed-white & work-yellow pod w/ hazard ring & gold busbars (`an_mender` L66-74)
    acc.add_ellipsoid((0.0, YB + 0.05, 0.0), (0.34, 0.22, 0.38), "Body", "anc_white_ceramic", (0.02, 0.98), n_lat=12, n_lon=18)
    acc.add_box((0.0, YB - 0.08, 0.0), (0.28, 0.06, 0.32), "Body", "anc_carbon_actuator", (0.04, 0.96))
    acc.add_torus((0.0, YB - 0.02, 0.0), (0.0, 1.0, 0.0), 0.33, 0.032, "Body", "anc_work_hazard", (0.72, 0.98))
    _add_cyan_sensor_dome(acc, 1.0, (0.0, YB + 0.27, -0.02), 0.028, "Body", (0.0, 1.0, 0.05), tile="eye_amber_suboptic")

    # Front sensor cluster (`Head`) w/ 3 `#6ff2ff` `rough = 0.04` 3D cyan lenses (`an_mender` L76-81)!
    acc.add_tube([[0.0, YB + 0.02, 0.28], [0.0, YB + 0.02, 0.44]], [[0.11, 0.10], [0.095, 0.088]], "Head", "anc_carbon_actuator", (0.04, 0.96), n_seg=12)
    head_snap = np.vstack(acc.pos)
    _add_cyan_sensor_dome(acc, 1.0, (0.0, YB + 0.05, 0.455), 0.034, "Head", (0.0, 0.05, 1.0), ref_pts=head_snap)
    for s in (-1.0, 1.0):
        _add_cyan_sensor_dome(acc, s, (s * 0.052, YB - 0.015, 0.448), 0.024, "Head", (s * 0.22, -0.05, 0.97), ref_pts=head_snap)

    # Twin precision dorsal arc-welder manipulator arms (`WeldArmL_*`, `WeldArmR_*`)
    for s, pre in ((1.0, "WeldArmL"), (-1.0, "WeldArmR")):
        bs, fr = jmap[f"{pre}_Base"], jmap[f"{pre}_Fore"]
        acc.add_ellipsoid(bs, (0.042, 0.042, 0.042), f"{pre}_Base", "anc_gold_busbar", (0.04, 0.96), n_lat=6, n_lon=10)
        acc.add_tube([bs, fr], [[0.032, 0.032], [0.026, 0.026]], f"{pre}_Base", "anc_work_hazard", (0.04, 0.68), n_seg=8)
        tip = fr + np.array([-s * 0.04, -0.22, 0.34])
        acc.add_ellipsoid(fr, (0.034, 0.034, 0.034), f"{pre}_Fore", "anc_carbon_actuator", (0.04, 0.96), n_lat=6, n_lon=10)
        acc.add_tube([fr, tip], [[0.024, 0.024], [0.014, 0.014]], f"{pre}_Fore", "anc_chrome_piston", (0.04, 0.96), n_seg=8)
        acc.add_ellipsoid(tip + np.array([0.0, -0.01, 0.02]), (0.024, 0.024, 0.024), f"{pre}_Fore", "anc_emitter_core", (0.04, 0.96), n_lat=6, n_lon=8)

    # 6 spider-like splayed multi-jointed hexapod legs (`Leg0..5`)
    for i in range(6):
        hip, knee, foot = jmap[f"Leg{i}_Hip"], jmap[f"Leg{i}_Knee"], jmap[f"Leg{i}_Foot"]
        acc.add_ellipsoid(hip, (0.042, 0.042, 0.042), f"Leg{i}_Hip", "anc_gold_busbar", (0.04, 0.96), n_lat=6, n_lon=9)
        acc.add_tube([hip, knee], [[0.032, 0.032], [0.026, 0.026]], f"Leg{i}_Hip", "anc_white_ceramic", (0.04, 0.96), n_seg=8)
        acc.add_ellipsoid(knee, (0.036, 0.036, 0.036), f"Leg{i}_Knee", "anc_carbon_actuator", (0.04, 0.96), n_lat=6, n_lon=9)
        acc.add_tube([knee, foot], [[0.024, 0.024], [0.015, 0.015]], f"Leg{i}_Knee", "anc_titanium_trim", (0.04, 0.96), n_seg=8)
        acc.add_ellipsoid(foot, (0.034, 0.022, 0.034), f"Leg{i}_Foot", "anc_rubber_bellows", (0.04, 0.96), n_lat=6, n_lon=9)

    return BR.finalize_species_package(
        "anc_mender", "anc_hexapod_mech", bones, acc, None, {}, [],
        target_L=1.52, target_H=0.98,
        clips=["walk", "walk_cycle", "run", "idle_graze", "patrol_scan", "idle_breathe", "attack_strike", "rear_roar"],
        flying=False, stride_mps=1.35, min_tris=4200, max_tris=15000,
    )


# ==============================================================================
# Procedural Clip Synthesizer for Farside/Battered Fauna & 5 Ancient Walkers
# ==============================================================================

_base_proc_clip = BR.synthesize_procedural_species_clip


def _eternian_proc_clip(sp: Dict, clip_name: str, dur: float, n_frames: int):
    kind = sp["kind"]
    custom_kinds = {
        "farside_octopus", "farside_mudfish", "farside_gastropod", "farside_seahare",
        "battered_seal", "voth_cliff_racer_flyer",
        "anc_biped_mech", "anc_tripod_mech", "anc_quad_mech", "anc_hexapod_mech",
    }
    if kind not in custom_kinds:
        return _base_proc_clip(sp, clip_name, dur, n_frames)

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
        pulse = float(BR.smoothstep(0.10, 0.36, u) * (1.0 - BR.smoothstep(0.64, 0.90, u)))
        R = {nm: np.eye(3) for nm in bnames}
        d_pos = np.zeros(3)

        if kind == "farside_octopus":
            if clip_name in ("walk", "walk_cycle", "crawl", "run"):
                amp = 0.34 if clip_name != "run" else 0.48
                d_pos[1] = 0.022 * math.sin(a2)
                d_pos[2] = 0.025 * math.cos(a1)
                R["Mantle"] = rot_x(0.08 * math.sin(a2)) @ rot_y(0.06 * math.sin(a1))
                R["Siphon"] = rot_z(0.14 * math.sin(a2))
                for k in range(8):
                    ph = a1 + k * (TAU / 8.0) * 1.5
                    R[f"Arm{k}_Base"] = rot_y(amp * 0.55 * math.sin(ph)) @ rot_x(amp * 0.28 * max(0.0, math.cos(ph)))
                    R[f"Arm{k}_Mid"] = rot_x(-amp * 0.45 * math.sin(ph - 0.5))
                    R[f"Arm{k}_Tip"] = rot_x(amp * 0.55 * math.cos(ph - 0.9))
            elif clip_name == "attack_strike":
                d_pos[2] = 0.14 * pulse
                d_pos[1] = 0.05 * pulse
                R["Mantle"] = rot_x(-0.26 * pulse)
                for k in (0, 1, 2, 3):
                    R[f"Arm{k}_Base"] = rot_x(-0.55 * pulse)
                    R[f"Arm{k}_Mid"] = rot_x(0.42 * pulse)
            elif clip_name == "rear_roar":
                d_pos[1] = 0.09 * pulse
                R["Mantle"] = rot_x(-0.34 * pulse)
                for k in range(8):
                    R[f"Arm{k}_Base"] = rot_x(-0.38 * pulse)
                    R[f"Arm{k}_Tip"] = rot_x(0.46 * pulse)
            else:  # idle_breathe / idle_graze
                d_pos[1] = 0.008 * math.sin(a1)
                R["Mantle"] = rot_x(0.06 * math.sin(a1))
                R["Siphon"] = rot_x(0.10 * math.cos(a1))
                for k in range(8):
                    R[f"Arm{k}_Mid"] = rot_y(0.09 * math.sin(a1 + k * 0.8))
                    R[f"Arm{k}_Tip"] = rot_x(0.14 * math.cos(a1 + k * 0.8))

        elif kind == "farside_mudfish":
            if clip_name in ("walk", "walk_cycle", "run"):
                amp = 0.42 if clip_name != "run" else 0.58
                # Mudskipper synchronous pectoral-crutching vault!
                lift = max(0.0, math.sin(a1))
                d_pos[1] = 0.038 * lift
                d_pos[2] = 0.03 * math.cos(a1)
                for s, pre in ((1.0, "PectL"), (-1.0, "PectR")):
                    R[f"{pre}_Upper"] = rot_y(s * amp * math.cos(a1)) @ rot_z(s * 0.28 * lift)
                    R[f"{pre}_Fin"] = rot_z(-s * 0.22 * lift)
                R["Tail1"] = rot_y(0.22 * math.sin(a1))
                R["Tail2"] = rot_y(0.30 * math.sin(a1 - 0.6))
                R["DorsalSail"] = rot_z(0.08 * math.sin(a2))
            elif clip_name in ("rear_roar", "attack_strike"):
                d_pos[1] = 0.05 * pulse
                d_pos[2] = 0.12 * pulse if clip_name == "attack_strike" else 0.0
                R["Chest"] = rot_x(-0.18 * pulse)
                R["Jaw"] = rot_x(0.45 * pulse)
                R["DorsalSail"] = rot_x(-0.22 * pulse) @ rot_z(0.14 * math.sin(a2) * pulse)
            else:
                R["Head"] = rot_y(0.12 * math.sin(a1))
                R["Jaw"] = rot_x(0.10 * abs(math.sin(a2)))
                R["DorsalSail"] = rot_z(0.07 * math.sin(a1))
                R["Tail1"] = rot_y(0.10 * math.sin(a1))

        elif kind == "farside_gastropod":
            if clip_name in ("walk", "walk_cycle", "run"):
                d_pos[2] = 0.018 * math.sin(a1)
                R["FootFront"] = rot_x(0.06 * math.sin(a1))
                R["FootTail"] = rot_x(-0.06 * math.sin(a1 - 1.0))
                R["ShellPivot"] = rot_z(0.07 * math.sin(a1)) @ rot_x(0.04 * math.cos(a1))
                R["Head"] = rot_y(0.12 * math.sin(a1))
                R["StalkL_Base"] = rot_x(0.16 * math.sin(a1)) @ rot_y(0.14 * math.cos(a1))
                R["StalkR_Base"] = rot_x(0.16 * math.cos(a1)) @ rot_y(-0.14 * math.sin(a1))
                R["Siphon"] = rot_y(0.18 * math.sin(a2))
            elif clip_name in ("attack_strike", "rear_roar"):
                R["ShellPivot"] = rot_x(0.16 * pulse)
                R["Head"] = rot_x(-0.22 * pulse)
                R["StalkL_Base"] = rot_x(-0.35 * pulse)
                R["StalkR_Base"] = rot_x(-0.35 * pulse)
                R["Siphon"] = rot_x(0.28 * pulse)
            else:
                R["ShellPivot"] = rot_z(0.03 * math.sin(a1))
                R["Head"] = rot_y(0.10 * math.sin(a1)) @ rot_x(0.08 * pulse)
                R["StalkL_Tip"] = rot_y(0.18 * math.sin(a1))
                R["StalkR_Tip"] = rot_y(-0.18 * math.cos(a1))

        elif kind == "farside_seahare":
            wave_amp = 0.36 if clip_name in ("walk", "walk_cycle", "run") else (0.52 * pulse if clip_name in ("rear_roar", "attack_strike") else 0.16)
            for s, pre in ((1.0, "ParaL"), (-1.0, "ParaR")):
                R[f"{pre}_Mid"] = rot_z(s * wave_amp * math.sin(a1))
                R[f"{pre}_Edge"] = rot_z(s * wave_amp * 0.85 * math.sin(a1 - 0.7))
            R["Head"] = rot_y(0.12 * math.sin(a1)) @ rot_x(-0.16 * pulse if clip_name == "rear_roar" else 0.05 * math.cos(a1))
            R["RhinophoreL"] = rot_x(0.14 * math.sin(a1))
            R["RhinophoreR"] = rot_x(0.14 * math.cos(a1))
            R["OralTentL"] = rot_y(0.16 * math.sin(a2))
            R["OralTentR"] = rot_y(-0.16 * math.sin(a2))

        elif kind == "battered_seal":
            if clip_name in ("walk", "walk_cycle", "run"):
                amp = 0.34 if clip_name != "run" else 0.48
                # Pinniped caterpillar galumph + fore-flipper row!
                d_pos[1] = 0.032 * abs(math.sin(a1))
                R["Pelvis"] = rot_x(0.12 * math.sin(a1))
                R["Spine"] = rot_x(-0.14 * math.sin(a1 - 0.6))
                R["Chest"] = rot_x(0.12 * math.sin(a1 - 1.2))
                R["Neck1"] = rot_x(-0.10 * math.sin(a1))
                for s, pre in ((1.0, "FlipperL"), (-1.0, "FlipperR")):
                    R[f"{pre}_Upper"] = rot_y(s * amp * math.cos(a1)) @ rot_z(s * 0.22 * max(0.0, math.sin(a1)))
                R["Tail1"] = rot_y(0.18 * math.sin(a1))
            elif clip_name in ("rear_roar", "attack_strike"):
                d_pos[1] = 0.05 * pulse
                R["Chest"] = rot_x(-0.24 * pulse)
                R["Neck1"] = rot_x(-0.28 * pulse)
                R["Head"] = rot_x(-0.18 * pulse)
                R["Jaw"] = rot_x(0.44 * pulse)
            else:
                R["Neck1"] = rot_x(-0.12 * pulse) @ rot_y(0.10 * math.sin(a1))
                R["Head"] = rot_y(0.16 * math.sin(a1 - 0.3))
                R["Tail1"] = rot_y(0.08 * math.sin(a1))

        elif kind == "voth_cliff_racer_flyer":
            if clip_name == "fly_flap":
                d_pos[1] = 0.20 - 0.06 * math.sin(a1)
                for s, pre in ((1.0, "WingL"), (-1.0, "WingR")):
                    R[f"{pre}_Arm"] = rot_z(s * 0.56 * math.sin(a1)) @ rot_y(-s * 0.08 * math.cos(a1))
                    R[f"{pre}_Fore"] = rot_z(s * 0.40 * math.sin(a1 - 0.45))
                    R[f"{pre}_Tip"] = rot_z(s * 0.32 * math.sin(a1 - 0.85))
                for pre in ("LegL", "LegR"):
                    R[f"{pre}_Upper"] = rot_x(0.58)
            elif clip_name == "glide":
                d_pos[1] = 0.22 + 0.03 * math.sin(a1)
                R["Pelvis"] = rot_z(0.10 * math.sin(a1))
                for s, pre in ((1.0, "WingL"), (-1.0, "WingR")):
                    R[f"{pre}_Arm"] = rot_z(s * (0.06 + 0.03 * math.sin(a1)))
                    R[f"{pre}_Tip"] = rot_z(s * 0.04 * math.sin(a2))
                for pre in ("LegL", "LegR"):
                    R[f"{pre}_Upper"] = rot_x(0.62)
            elif clip_name == "dive_strike":
                d_pos[1] = 0.24 - 0.16 * pulse
                d_pos[2] = 0.20 * pulse
                R["Pelvis"] = rot_x(0.42 * pulse)
                for s, pre in ((1.0, "WingL"), (-1.0, "WingR")):
                    R[f"{pre}_Arm"] = rot_y(s * 0.44 * pulse)
                    R[f"{pre}_Fore"] = rot_y(s * 0.32 * pulse)
            else:  # perch_idle
                for s, pre in ((1.0, "WingL"), (-1.0, "WingR")):
                    R[f"{pre}_Arm"] = rot_z(-s * 0.42) @ rot_y(s * 0.35)
                    R[f"{pre}_Fore"] = rot_y(-s * 0.58) @ rot_z(s * 0.20)
                R["Head"] = rot_y(0.20 * math.sin(a1)) @ rot_x(0.05 * math.cos(a2))

        elif kind == "anc_biped_mech":
            if clip_name in ("walk", "walk_cycle", "run"):
                amp = 0.42 if clip_name != "run" else 0.58
                d_pos[1] = 0.035 * math.cos(a2)
                R["Pelvis"] = rot_z(0.04 * math.sin(a1)) @ rot_y(0.06 * math.sin(a1))
                R["Torso"] = rot_y(-0.08 * math.sin(a1)) @ rot_x(0.05 if clip_name == "run" else 0.0)
                R["Head"] = rot_y(0.06 * math.sin(a1))
                for ph0, pre in ((0.0, "LegL"), (0.5, "LegR")):
                    ph = (u + ph0) % 1.0
                    sw, lift = math.sin(TAU * ph), max(0.0, math.cos(TAU * ph))
                    R[f"{pre}_Hip"] = rot_x(-amp * sw)
                    R[f"{pre}_Knee"] = rot_x(amp * 0.95 * lift)
                    if f"{pre}_Hock" in bset:
                        R[f"{pre}_Hock"] = rot_x(-amp * 0.65 * lift)
                    R[f"{pre}_Foot"] = rot_x(amp * sw - amp * 0.35 * lift)
                if "ArmL_Upper" in bset:
                    R["ArmL_Upper"] = rot_x(0.24 * math.sin(a1))
                    R["ArmR_Upper"] = rot_x(-0.24 * math.sin(a1))
            elif clip_name == "attack_strike":
                if "ArmL_Upper" in bset:  # anc_trooper shield-brace + rotary burst (`an_trooper` L34-40)
                    R["Torso"] = rot_x(-0.12 * pulse) @ rot_y(0.10 * pulse)
                    R["ArmL_Upper"] = rot_x(-0.95 * pulse) @ rot_z(0.25 * pulse)
                    R["ArmL_Fore"] = rot_x(-0.65 * pulse)
                    R["ArmR_Upper"] = rot_x(-0.55 * pulse)
                    R["ShoulderGun"] = rot_x(-0.18 * pulse - 0.08 * math.sin(a2 * 3.0) * pulse)
                else:  # anc_watcher hook lunge (`an_watcher` L54-56)
                    d_pos[2] = 0.22 * pulse
                    R["Torso"] = rot_x(0.28 * pulse)
                    R["Claw"] = rot_x(-0.85 * pulse)
            elif clip_name == "rear_roar":
                R["Torso"] = rot_x(-0.20 * pulse)
                R["Head"] = rot_y(0.45 * math.sin(a1) * pulse)
                if "ArmR_Upper" in bset:
                    R["ArmR_Upper"] = rot_x(-0.75 * pulse)
            else:  # patrol_scan / idle_graze / idle_breathe
                scan = 0.52 * math.sin(a1)
                R["Head"] = rot_y(scan) @ rot_x(0.08 * math.sin(a2))
                R["Torso"] = rot_y(0.14 * math.sin(a1))
                if "Claw" in bset:
                    R["Claw"] = rot_x(0.10 * math.sin(a2))

        elif kind == "anc_tripod_mech":
            if clip_name in ("walk", "walk_cycle", "run"):
                amp = 0.26 if clip_name != "run" else 0.36
                d_pos[1] = 0.06 * math.sin(TAU * 3.0 * u)
                R["Body"] = rot_z(0.03 * math.sin(a1)) @ rot_x(0.03 * math.cos(a1))
                R["Head"] = rot_y(0.14 * math.sin(a1))
                for ph0, lnm in ((0.0, "LegFL"), (1.0 / 3.0, "LegFR"), (2.0 / 3.0, "LegR")):
                    ph = (u + ph0) % 1.0
                    sw, lift = math.sin(TAU * ph), max(0.0, math.cos(TAU * ph))
                    R[f"{lnm}_Hip"] = rot_x(-amp * 0.65 * sw)
                    R[f"{lnm}_Knee"] = rot_x(amp * 0.85 * lift)
                    R[f"{lnm}_Foot"] = rot_x(amp * 0.65 * sw - amp * 0.85 * lift)
                for fi in range(3):
                    R[f"Feeler{fi}"] = rot_x(0.18 * math.sin(a1 - fi * 0.6)) @ rot_z(0.10 * math.cos(a1 + fi))
            elif clip_name in ("attack_strike", "rear_roar"):
                # Beam-lance level, charge & recoil (`an_tripod` L38-41)!
                recoil = float(BR.smoothstep(0.46, 0.54, u) * (1.0 - BR.smoothstep(0.56, 0.76, u)))
                d_pos[2] = -0.18 * recoil
                R["Body"] = rot_x(0.06 * pulse - 0.08 * recoil)
                R["Head"] = rot_x(0.14 * pulse)
                R["Lance"] = rot_x(-0.28 * pulse - 0.12 * recoil)
            else:  # patrol_scan / idle_graze
                R["Head"] = rot_y(0.42 * math.sin(a1)) @ rot_x(0.10 * math.cos(a2))
                R["Lance"] = rot_x(0.04 * math.sin(a1)) @ rot_y(0.05 * math.cos(a1))
                for fi in range(3):
                    R[f"Feeler{fi}"] = rot_z(0.10 * math.sin(a1 + fi * 0.9))

        elif kind == "anc_quad_mech":
            if clip_name in ("walk", "walk_cycle", "run"):
                amp = 0.28 if clip_name != "run" else 0.40
                d_pos[1] = 0.03 * math.cos(a2)
                diag = (("LegFL", 0.0), ("LegBR", 0.0), ("LegFR", 0.5), ("LegBL", 0.5))
                for lnm, ph0 in diag:
                    ph = (u + ph0) % 1.0
                    sw, lift = math.sin(TAU * ph), max(0.0, math.cos(TAU * ph))
                    R[f"{lnm}_Hip"] = rot_x(-amp * sw)
                    R[f"{lnm}_Knee"] = rot_x(amp * 0.85 * lift)
                    R[f"{lnm}_Foot"] = rot_x(amp * sw - amp * 0.85 * lift)
                R["Winch"] = rot_y(0.25 * math.sin(a1))
            elif clip_name in ("attack_strike", "rear_roar"):
                R["Body"] = rot_x(0.08 * pulse)
                for s, pre in ((1.0, "ClawL"), (-1.0, "ClawR")):
                    R[f"{pre}_Shoulder"] = rot_x(-0.42 * pulse) @ rot_y(-s * 0.24 * pulse)
                    R[f"{pre}_Fore"] = rot_y(s * 0.36 * pulse)
            else:
                R["Head"] = rot_y(0.28 * math.sin(a1))
                R["Winch"] = rot_y(0.30 * math.sin(a1))
                for s, pre in ((1.0, "ClawL"), (-1.0, "ClawR")):
                    R[f"{pre}_Fore"] = rot_y(s * 0.08 * math.sin(a1))

        elif kind == "anc_hexapod_mech":
            if clip_name in ("walk", "walk_cycle", "run"):
                amp = 0.32 if clip_name != "run" else 0.46
                d_pos[1] = 0.015 * math.cos(a2)
                # Alternating tripod hexapod gait (`an_mender` offsets `[0, 0.5, 0.5, 0, 0, 0.5]`)
                offsets = (0.0, 0.5, 0.5, 0.0, 0.0, 0.5)
                for i, ph0 in enumerate(offsets):
                    ph = (u + ph0) % 1.0
                    sw, lift = math.sin(TAU * ph), max(0.0, math.cos(TAU * ph))
                    sgn = 1.0 if (i % 2 == 0) else -1.0
                    R[f"Leg{i}_Hip"] = rot_y(sgn * amp * sw)
                    R[f"Leg{i}_Knee"] = rot_z(-sgn * amp * 0.65 * lift)
                    R[f"Leg{i}_Foot"] = rot_z(sgn * amp * 0.65 * lift)
            elif clip_name in ("attack_strike", "rear_roar"):
                # Welding arms unfold forward & strike an arc (`an_mender` L37-40)!
                R["Head"] = rot_x(0.22 * pulse)
                for s, pre in ((1.0, "WeldArmL"), (-1.0, "WeldArmR")):
                    R[f"{pre}_Base"] = rot_x(0.58 * pulse) @ rot_y(-s * 0.14 * math.sin(a2 * 2.0) * pulse)
                    R[f"{pre}_Fore"] = rot_x(0.34 * pulse)
            else:
                R["Head"] = rot_y(0.32 * math.sin(a1)) @ rot_x(0.12 * pulse)
                for s, pre in ((1.0, "WeldArmL"), (-1.0, "WeldArmR")):
                    R[f"{pre}_Fore"] = rot_x(0.10 * math.sin(a1 + s * 0.5))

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


BR.synthesize_procedural_species_clip = _eternian_proc_clip


def _shared_clip_durs() -> Dict[str, Tuple[float, int, bool]]:
    clip_durs = dict(BR.CLIP_SPECS) if hasattr(BR, "CLIP_SPECS") else {}
    clip_durs.update({
        "idle_graze":    (3.20, 33, True),
        "patrol_scan":   (3.40, 33, True),
        "idle_breathe":  (2.80, 29, True),
        "walk":          (1.15, 29, True),
        "walk_cycle":    (1.15, 29, True),
        "crawl":         (1.25, 29, True),
        "run":           (0.76, 21, True),
        "attack_strike": (1.50, 25, False),
        "rear_roar":     (1.80, 25, False),
        "fly_flap":      (0.95, 25, True),
        "glide":         (2.60, 29, True),
        "perch_idle":    (3.00, 29, True),
        "dive_strike":   (1.45, 25, False),
    })
    return clip_durs


def build_all_farside_battered_fauna() -> None:
    print("\n=== [1/3] Building 7 Rigged Farside & Battered Isle Fauna (`farside_battered_fauna_rigged.glb`) ===")
    reg = BR.MaterialRegistry()
    alb_j, nrm_j, orm_j = build_farside_fauna_atlas()
    i_a = reg.add_image("farside_fauna_alb", alb_j, "image/jpeg")
    i_n = reg.add_image("farside_fauna_nrm", nrm_j, "image/jpeg")
    i_o = reg.add_image("farside_fauna_orm", orm_j, "image/jpeg")
    atlas_m = reg.add_pbr_material("Mat_Farside_Fauna_Atlas", i_a, i_n, i_o, metallic_factor=1.0, roughness_factor=1.0, double_sided=True)
    assert atlas_m == 0

    species = [
        build_farside_lung_octopus(),
        build_farside_kelp_goat(reg),
        build_farside_mudfish(),
        build_farside_strand_whelk(),
        build_farside_sea_hare(),
        build_battered_sound_seal(),
        build_battered_stack_petrel(),
    ]
    OUT_FAUNA_GLB.parent.mkdir(parents=True, exist_ok=True)
    mb_sz = BR.export_rigged_pack_glb(
        OUT_FAUNA_GLB, "FarsideBatteredFaunaRigged",
        "godot/tools/build_eternian_fauna_mechs_fleet.py#fauna",
        species, reg, _shared_clip_durs(),
    )
    assert_glb_100pct_pbr(OUT_FAUNA_GLB)
    for sp in species:
        print(f"  [FAUNA] {sp['name']:<26} | {sp['total_tris']:6d} tris | sockets={sp['sockets']} | tack={list(sp['tack_slots'].keys())} | clips={sp['clips']}")
    print(f"  [OK] Exported {OUT_FAUNA_GLB.name} ({mb_sz:.2f} MiB)")


def build_all_ancient_keeper_walkers() -> None:
    print("\n=== [2/3] Building 5 Rigged Skinned Ancient Keeper Walkers (`ancient_keeper_walkers_rigged.glb`) ===")
    reg = BR.MaterialRegistry()
    alb_j, nrm_j, orm_j, emi_j = build_ancient_mech_atlas()
    i_a = reg.add_image("anc_mech_alb", alb_j, "image/jpeg")
    i_n = reg.add_image("anc_mech_nrm", nrm_j, "image/jpeg")
    i_o = reg.add_image("anc_mech_orm", orm_j, "image/jpeg")
    i_e = reg.add_image("anc_mech_emi", emi_j, "image/jpeg")
    atlas_m = reg.add_pbr_material("Mat_Ancient_Walkers_Atlas", i_a, i_n, i_o, metallic_factor=1.0, roughness_factor=1.0, double_sided=True)
    assert atlas_m == 0
    # Attach `#6ff2ff` cyan/amber emissive map directly onto the shared Ancient Walker PBR material!
    reg.materials[atlas_m]["emissiveTexture"] = {"index": i_e}
    reg.materials[atlas_m]["emissiveFactor"] = [1.0, 1.0, 1.0]

    walkers = [
        build_anc_watcher(),
        build_anc_trooper(),
        build_anc_tripod(),
        build_anc_lifter(),
        build_anc_mender(),
    ]
    OUT_MECHS_GLB.parent.mkdir(parents=True, exist_ok=True)
    mb_sz = BR.export_rigged_pack_glb(
        OUT_MECHS_GLB, "AncientKeeperWalkersRigged",
        "godot/tools/build_eternian_fauna_mechs_fleet.py#walkers",
        walkers, reg, _shared_clip_durs(),
    )
    assert_glb_100pct_pbr(OUT_MECHS_GLB)
    for sp in walkers:
        print(f"  [WALKER] {sp['name']:<25} | {sp['total_tris']:6d} tris | sockets={sp['sockets']} | tack={list(sp['tack_slots'].keys())} | clips={sp['clips']}")
    print(f"  [OK] Exported {OUT_MECHS_GLB.name} ({mb_sz:.2f} MiB)")


# ==============================================================================
# PART 3: 4 WATERCRAFT + 1 SALVAGE CRAWLER (`eternia_valley_fleet.glb`)
# ==============================================================================

def _paint_eternian_barge_plaque():
    """1K (`out_res=1024`) Lux white porcelain `office:boat` 72-sign canal registry plaque + closed-eye bow medallion!"""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        im = Image.new("RGB", (res, res), (242, 239, 232))
        im_h = Image.new("L", (res, res), 128)
        dr = ImageDraw.Draw(im)
        dh = ImageDraw.Draw(im_h)
        # Upper half (0..0.52): Lux porcelain `office:boat` 72-sign canal board (`scheme="office"`)
        dr.rectangle([16, 16, res - 16, int(res * 0.50)], outline=(125, 168, 139), width=14)
        dr.rectangle([34, 34, res - 34, int(res * 0.50) - 18], outline=(184, 41, 30), width=8)
        draw_eternian_board_pil(dr, dh, ["office:boat", "water", "#08", "~wòke"],
                                (56, 56, res - 56, int(res * 0.48) - 24), direction="h", scheme="office", h_val=215)
        # Lower half (0.52..1.0): State Black & gold closed-eye prow medallion (`100%` closed horizontal eyelids, `0%` sun-rays!)
        dr.rectangle([0, int(res * 0.52), res, res], fill=(20, 22, 24))
        draw_closed_eye_medallion_pil(dr, dh, res * 0.5, res * 0.76, res * 0.21)
        alb[:] = np.asarray(im, dtype=np.float32) / 255.0
        h[:] = (np.asarray(im_h, dtype=np.float32) / 255.0 - 0.5) * 0.55
        rgh[:int(res * 0.52), :] = 0.16
        rgh[int(res * 0.52):, :] = 0.28
        met[int(res * 0.52):, :] = 0.35
    return _painter


def _paint_eternian_canal_sail():
    """1K (`out_res=1024`) State Black & celadon battened *Jìng-Hǎi* canal sail w/ 0%-RED gold/white 72-sign script & closed-eye emblem."""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        ov = Image.new("RGB", (res, res), (24, 28, 30))
        im = Image.blend(im, ov, 0.78)
        im_h = Image.new("L", (res, res), 128)
        dr = ImageDraw.Draw(im)
        dh = ImageDraw.Draw(im_h)
        dr.rectangle([16, 16, res - 16, res - 16], outline=(125, 168, 139), width=18)
        dr.rectangle([40, 40, res - 40, res - 40], outline=(223, 176, 56), width=6)
        for bi in range(1, 7):
            by = int(res * bi / 7)
            dr.line([(20, by), (res - 20, by)], fill=(78, 108, 92), width=7)
            dh.line([(20, by), (res - 20, by)], fill=190, width=7)
        draw_closed_eye_medallion_pil(dr, dh, res * 0.5, res * 0.30, res * 0.14)
        draw_eternian_board_pil(dr, dh, ["!gold", "loop", "paper", "boat"],
                                (80, int(res * 0.52), res - 80, int(res * 0.74)),
                                direction="h", scheme="garment_white", h_val=215)
        draw_eternian_board_pil(dr, dh, ["water", "grain", "~tete"],
                                (110, int(res * 0.75), res - 110, int(res * 0.91)),
                                direction="h", scheme="garment_white", h_val=205)
        alb[:] = np.asarray(im, dtype=np.float32) / 255.0
        h[:] = (np.asarray(im_h, dtype=np.float32) / 255.0 - 0.5) * 0.60
        rgh[:] = np.clip(rgh * 0.85 + 0.12, 0.34, 0.80)
    return _painter


def _paint_farport_nacre_strakes():
    """1K (`out_res=1024`) Alien non-Kratorian imbricated iridescent nacre-scale pelagic hull strakes."""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        yy = np.broadcast_to(np.linspace(0.0, 1.0, res)[:, None], (res, res))
        xx = np.broadcast_to(np.linspace(0.0, 1.0, res)[None, :], (res, res))
        row_idx = np.floor(yy * 14.0)
        sx = (xx * 14.0 + 0.5 * (row_idx % 2.0)) % 1.0 - 0.5
        sy = (yy * 14.0) % 1.0
        scale_d = np.sqrt(sx * sx * 1.4 + (sy - 0.45) ** 2)
        rim = BR.smoothstep(0.42, 0.54, scale_d)
        irid_phase = xx * TAU * 3.0 + yy * TAU * 5.0 + scale_d * 6.0
        nacre = np.stack([
            0.66 + 0.18 * np.sin(irid_phase),
            0.78 + 0.14 * np.sin(irid_phase + 2.1),
            0.80 + 0.16 * np.sin(irid_phase + 4.2),
        ], axis=-1)
        groove_c = np.array([0.22, 0.30, 0.34])[None, None, :]
        alb[:] = (nacre * (1.0 - 0.68 * rim[:, :, None]) + groove_c * (0.68 * rim[:, :, None])).astype(np.float32)
        h[:] = ((0.5 - 0.75 * rim) * 0.65).astype(np.float32)
        rgh[:] = (0.18 + 0.24 * rim).astype(np.float32)
        met[:] = (0.32 * (1.0 - rim)).astype(np.float32)
    return _painter


def _paint_farport_kelp_fansail():
    """1K (`out_res=1024`) Alien translucent amber-olive oiled-kelp fan-sail w/ radial sea-ivory pleats & spiral pelagic glyphs."""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        yy = np.broadcast_to(np.linspace(0.0, 1.0, res)[:, None], (res, res))
        xx = np.broadcast_to(np.linspace(0.0, 1.0, res)[None, :], (res, res))
        ang = np.arctan2(yy, xx - 0.5)
        pleats = 0.5 + 0.5 * np.cos(ang * 28.0)
        kelp_amber = np.array([0.58, 0.48, 0.18])[None, None, :] * (0.78 + 0.34 * pleats[:, :, None])
        kelp_olive = np.array([0.26, 0.36, 0.20])[None, None, :] * (0.82 + 0.26 * pleats[:, :, None])
        base = kelp_amber * (1.0 - 0.45 * yy[:, :, None]) + kelp_olive * (0.45 * yy[:, :, None])
        im = Image.fromarray(np.clip(base * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        dr = ImageDraw.Draw(im)
        # Non-Kratorian concentric click-trade dot spirals (0 terrestrial alphabets!)
        cx_p, cy_p = res * 0.5, res * 0.46
        for k in range(38):
            th_s = k * 0.46
            rr_s = 18.0 + k * 5.2
            px, py = cx_p + math.cos(th_s) * rr_s, cy_p + math.sin(th_s) * rr_s
            dr.ellipse([px - 7, py - 7, px + 7, py + 7], fill=(238, 232, 206))
        alb[:] = np.asarray(im, dtype=np.float32) / 255.0
        h[:] = ((pleats - 0.5) * 0.55).astype(np.float32)
        rgh[:] = (0.28 + 0.14 * (1.0 - pleats)).astype(np.float32)
    return _painter


def _paint_battered_patched_lugsail():
    """1K (`out_res=1024`) Patched indigo canvas blockade-runner lug-sail + Bè-tõ-pò Latin hull/figurehead tile!"""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        ov = Image.new("RGB", (res, res), (34, 48, 86))
        im = Image.blend(im, ov, 0.74)
        im_h = Image.new("L", (res, res), 128)
        dr = ImageDraw.Draw(im)
        dh = ImageDraw.Draw(im_h)
        # Salt-bleached & rust-dyed repair patches stitched onto weathered indigo lug-sail
        for (x0, y0, x1, y1, col) in (
            (90, 110, 340, 290, (74, 88, 118)),
            (580, 240, 880, 470, (168, 158, 136)),
            (180, 520, 490, 740, (54, 66, 96)),
        ):
            dr.rectangle([x0, y0, x1, y1], fill=col, outline=(212, 202, 182), width=4)
            dh.rectangle([x0, y0, x1, y1], outline=195, width=5)
        for ry in (int(res * 0.34), int(res * 0.68)):
            dr.line([(24, ry), (res - 24, ry)], fill=(198, 188, 166), width=5)
        _draw_latin_banner_pil(dr, dh, "BE-TO-PO · VII", (120, int(res * 0.78), res - 120, int(res * 0.93)),
                               (234, 228, 212), h_val=205)
        alb[:] = np.asarray(im, dtype=np.float32) / 255.0
        h[:] = (np.asarray(im_h, dtype=np.float32) / 255.0 - 0.5) * 0.55
        rgh[:] = np.clip(rgh * 0.9 + 0.14, 0.48, 0.88)
    return _painter


def _paint_battered_open_eye_board():
    """1K (`out_res=1024`) Bè-tõ-pò open-eyed figurehead face (top half) + Latin nameboard `BÈ-TÕ-PÒ // OPEN EYE` (bottom half)!"""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        im = Image.new("RGB", (res, res), (92, 76, 62))
        im_h = Image.new("L", (res, res), 128)
        dr = ImageDraw.Draw(im)
        dh = ImageDraw.Draw(im_h)
        # Top half (0..0.52): Wide-open staring painted white/amber/obsidian figurehead eye!
        cx, cy = res * 0.5, res * 0.26
        dr.ellipse([cx - 210, cy - 115, cx + 210, cy + 115], fill=(242, 238, 226), outline=(22, 20, 18), width=14)
        dr.ellipse([cx - 96, cy - 96, cx + 96, cy + 96], fill=(224, 152, 36), outline=(58, 34, 14), width=8)
        dr.ellipse([cx - 42, cy - 42, cx + 42, cy + 42], fill=(14, 14, 18))
        dr.ellipse([cx - 64, cy - 62, cx - 26, cy - 28], fill=(252, 252, 255))
        dh.ellipse([cx - 210, cy - 115, cx + 210, cy + 115], fill=195)
        # Bottom half (0.52..1.0): Tarred oak Latin nameboard (`BE-TO-PO · OPEN EYE`)
        dr.rectangle([18, int(res * 0.54), res - 18, res - 18], fill=(32, 30, 28), outline=(218, 208, 184), width=10)
        _draw_latin_banner_pil(dr, dh, "BE-TO-PO", (48, int(res * 0.57), res - 48, int(res * 0.76)), (240, 234, 218), h_val=215)
        _draw_latin_banner_pil(dr, dh, "OPEN EYE · III", (48, int(res * 0.76), res - 48, int(res * 0.94)), (218, 174, 78), h_val=205)
        alb[:] = np.asarray(im, dtype=np.float32) / 255.0
        h[:] = (np.asarray(im_h, dtype=np.float32) / 255.0 - 0.5) * 0.55
        rgh[:int(res * 0.52), :] = 0.08
        rgh[int(res * 0.52):, :] = 0.56
    return _painter


def _paint_yusar_carcosa_plate():
    """1K (`out_res=1024`) Riveted Carcosa Faraday-caged iron & copper warning plate w/ crooked Yusar Latin stencil."""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        ov = Image.new("RGB", (res, res), (44, 46, 48))
        im = Image.blend(im, ov, 0.72)
        im_h = Image.new("L", (res, res), 128)
        dr = ImageDraw.Draw(im)
        dh = ImageDraw.Draw(im_h)
        dr.rectangle([18, 18, res - 18, res - 18], outline=(194, 118, 56), width=14)
        for rx_r in range(48, res - 36, 96):
            for ry_r in (48, res - 48):
                dr.ellipse([rx_r - 9, ry_r - 9, rx_r + 9, ry_r + 9], fill=(182, 120, 62))
                dh.ellipse([rx_r - 9, ry_r - 9, rx_r + 9, ry_r + 9], fill=220)
        _draw_latin_banner_pil(dr, dh, "CARCOSA · 06", (56, int(res * 0.24), res - 56, int(res * 0.50)), (236, 222, 184), h_val=210)
        _draw_latin_banner_pil(dr, dh, "SPEAK CROOKED // HV", (56, int(res * 0.54), res - 56, int(res * 0.76)), (111, 242, 255), h_val=205)
        alb[:] = np.asarray(im, dtype=np.float32) / 255.0
        h[:] = (np.asarray(im_h, dtype=np.float32) / 255.0 - 0.5) * 0.60
        rgh[:] = np.clip(rgh * 0.85 + 0.12, 0.30, 0.68)
        met[:] = 0.76
    return _painter


def build_eternia_fleet_materials() -> Dict[str, PBRMatSpec]:
    """100% 3-map 1K (`out_res=1024`) PBR material library for Eternia, Farport, Battered Isle & Yusar Fleet/Crawler."""
    return {
        "etn_state_urushi": PBRMatSpec(
            "etn_state_urushi", "wood.lacquer", tint=(0.09, 0.10, 0.11), keep=0.28,
            rough_bias=-0.18, tile_m=2.0, out_res=1024,
        ),
        "etn_celadon_ceramic": PBRMatSpec(
            "etn_celadon_ceramic", "roof.tile.celadon", tint=(0.48, 0.66, 0.55), keep=0.45,
            rough_bias=-0.18, tile_m=1.4, out_res=1024,
        ),
        "etn_hinoki_deck": PBRMatSpec(
            "etn_hinoki_deck", "wood.weathered_brown_planks", tint=(0.62, 0.50, 0.36), keep=0.46,
            rough_bias=0.02, tile_m=1.8, out_res=1024,
        ),
        "etn_gilt_bronze": PBRMatSpec(
            "etn_gilt_bronze", "metal.bronze.cast", tint=(0.82, 0.66, 0.28), keep=0.44,
            rough_bias=-0.16, metallic=0.90, tile_m=1.0, out_res=1024,
        ),
        "etn_barge_plaque": PBRMatSpec(
            "etn_barge_plaque", "ceramic.mask.porcelain", tint=(0.95, 0.94, 0.91), keep=0.18,
            wrap_repeat=False, out_res=1024, painter=_paint_eternian_barge_plaque(),
        ),
        "etn_canal_sail": PBRMatSpec(
            "etn_canal_sail", "cloth.canvas.sail", tint=(0.12, 0.14, 0.15), keep=0.24,
            wrap_repeat=False, out_res=1024, painter=_paint_eternian_canal_sail(),
        ),
        "fp_nacre_strakes": PBRMatSpec(
            "fp_nacre_strakes", "stone.ammolite.opalshell", tint=(0.74, 0.84, 0.86), keep=0.22,
            tile_m=1.6, out_res=1024, painter=_paint_farport_nacre_strakes(),
        ),
        "fp_sea_ivory": PBRMatSpec(
            "fp_sea_ivory", "bone.ivory", tint=(0.90, 0.86, 0.76), keep=0.40,
            rough_bias=-0.12, tile_m=1.4, out_res=1024,
        ),
        "fp_oiled_kelp_sail": PBRMatSpec(
            "fp_oiled_kelp_sail", "cloth.canvas.sail", tint=(0.56, 0.46, 0.20), keep=0.22,
            wrap_repeat=False, out_res=1024, painter=_paint_farport_kelp_fansail(),
        ),
        "bp_tarred_clinker": PBRMatSpec(
            "bp_tarred_clinker", "wood.tarred", tint=(0.22, 0.20, 0.18), keep=0.44,
            rough_bias=0.06, tile_m=1.8, out_res=1024,
        ),
        "bp_driftwood": PBRMatSpec(
            "bp_driftwood", "wood.weathered_brown_planks", tint=(0.48, 0.44, 0.39), keep=0.50,
            rough_bias=0.10, tile_m=1.5, out_res=1024,
        ),
        "bp_forged_iron": PBRMatSpec(
            "bp_forged_iron", "metal.iron.pitted", tint=(0.24, 0.25, 0.27), keep=0.45,
            rough_bias=0.02, metallic=0.84, tile_m=1.0, out_res=1024,
        ),
        "bp_patched_lugsail": PBRMatSpec(
            "bp_patched_lugsail", "cloth.canvas.sail", tint=(0.18, 0.24, 0.42), keep=0.28,
            wrap_repeat=False, out_res=1024, painter=_paint_battered_patched_lugsail(),
        ),
        "bp_open_eye_board": PBRMatSpec(
            "bp_open_eye_board", "wood.carved", tint=(0.42, 0.35, 0.28), keep=0.22,
            wrap_repeat=False, out_res=1024, painter=_paint_battered_open_eye_board(),
        ),
        "hemp_rigging": PBRMatSpec(
            "hemp_rigging", "cloth.weave.burlap", tint=(0.56, 0.48, 0.35), keep=0.48,
            rough_bias=0.12, tile_m=0.8, out_res=1024,
        ),
        "yusar_carcosa_plate": PBRMatSpec(
            "yusar_carcosa_plate", "metal.iron", tint=(0.22, 0.23, 0.25), keep=0.30,
            wrap_repeat=False, out_res=1024, painter=_paint_yusar_carcosa_plate(),
        ),
        "yusar_copper_mesh": PBRMatSpec(
            "yusar_copper_mesh", "metal.bronze.cast", tint=(0.78, 0.44, 0.22), keep=0.42,
            rough_bias=-0.12, metallic=0.88, tile_m=0.9, out_res=1024,
        ),
        "yusar_hv_cyan": PBRMatSpec(
            "yusar_hv_cyan", "rock.azurite", tint=(0.43, 0.94, 1.00), keep=0.28,
            rough_bias=-0.36, metallic=0.15, emissive_factor=[0.28, 0.72, 0.82], tile_m=0.8, out_res=1024,
        ),
        "yusar_rubber_tyre": PBRMatSpec(
            "yusar_rubber_tyre", "leather.chitin.carapace", tint=(0.12, 0.12, 0.13), keep=0.25,
            rough_bias=0.22, metallic=0.04, tile_m=1.0, out_res=1024,
        ),
    }


def _add_monohull_shell(
    mb: MultiMatMeshBuilder, hull_mat: str, deck_mat: str, trim_mat: str,
    length: float, beam: float, depth: float, sheer_bow: float, sheer_stern: float,
    transom_frac: float = 0.35, bow_frac: float = 0.0, flat_bottom: float = 0.35,
    n_u: int = 24, n_v: int = 10, y_keel: float = 0.0,
) -> float:
    """Sculpts a continuous curved 3D hull (`+Z` bow, `-Z` stern, `min_y = y_keel`) + cambered deck + gunwale wales."""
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
            z = -half_L + uf * length
            hw = half_w_at(uf)
            y_top = sheer_at(uf)
            keel_lift = 0.24 * depth * (max(0.0, (uf - 0.82) / 0.18) ** 1.8)
            y_bot = y_keel + keel_lift
            for vf in np.linspace(0.0, 1.0, n_v):
                vfl = float(vf)
                x = side * hw * (vfl ** (0.52 if flat_bottom > 0.5 else 0.70))
                y = y_bot + (y_top - y_bot) * (max(0.0, (vfl - flat_bottom * 0.45) / (1.0 - flat_bottom * 0.45)) ** 1.2)
                verts.append((x, y, z))
                nrms.append((side * (0.35 + 0.65 * vfl), -(1.0 - 0.78 * vfl), 0.0))
                uvs.append((uf * length / 2.0, vfl * depth / 1.4))
        for iu in range(n_u - 1):
            for iv in range(n_v - 1):
                a = iu * n_v + iv
                tris.extend([a, a + 1, a + n_v + 1, a, a + n_v + 1, a + n_v])
        mb.add_raw(hull_mat, np.asarray(verts, np.float32), np.asarray(nrms, np.float32),
                   np.asarray(uvs, np.float32), np.asarray(tris, np.uint32))
        wale_pts = [(side * half_w_at(float(u)) * 1.01, sheer_at(float(u)), -half_L + float(u) * length) for u in np.linspace(0.02, 0.98, 15)]
        mb.add_polyline_tube(trim_mat, wale_pts, radius=max(0.04, beam * 0.015), n_seg=7)

    if transom_frac > 0.05:
        hw0, yt0 = half_w_at(0.0), sheer_at(0.0)
        mb.add_box(hull_mat, (hw0 * 1.96, yt0 - y_keel - 0.06, 0.12), center=(0.0, 0.5 * (y_keel + yt0), -half_L + 0.06))
    if bow_frac > 0.05:
        hw1, yt1 = half_w_at(1.0), sheer_at(1.0)
        mb.add_box(hull_mat, (hw1 * 1.96, yt1 - y_keel - 0.12, 0.14), center=(0.0, 0.5 * (y_keel + yt1) + 0.06, half_L - 0.07))

    d_verts, d_nrms, d_uvs, d_tris = [], [], [], []
    for u in us:
        uf = float(u)
        z = -half_L + uf * length
        hw = max(0.04, half_w_at(uf) * 0.95)
        yd = sheer_at(uf) - 0.18 * depth
        for xf in np.linspace(-1.0, 1.0, 7):
            xfl = float(xf)
            cam = 0.035 * beam * (1.0 - xfl * xfl)
            d_verts.append((xfl * hw, yd + cam, z))
            d_nrms.append((0.0, 1.0, 0.0))
            d_uvs.append(((xfl * hw + half_B) / 1.8, (uf * length) / 1.8))
    for iu in range(n_u - 1):
        for ic in range(6):
            a = iu * 7 + ic
            d_tris.extend([a, a + 1, a + 8, a, a + 8, a + 7])
    mb.add_raw(deck_mat, np.asarray(d_verts, np.float32), np.asarray(d_nrms, np.float32),
               np.asarray(d_uvs, np.float32), np.asarray(d_tris, np.uint32))

    mb.add_box(trim_mat, (max(0.08, beam * 0.04), max(0.10, depth * 0.10), length * 0.86), center=(0.0, y_keel + max(0.05, depth * 0.05), 0.0))
    return y_keel + depth * 0.84


def _add_sail_sheet(
    mb: MultiMatMeshBuilder, mat_region: str, w: float, h: float, belly: float,
    center: Tuple[float, float, float] = (0.0, 0.0, 0.0), top_taper: float = 1.0, fore_aft: bool = False,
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
    off_b = np.array([0.016, 0.0, 0.0] if fore_aft else [0.0, 0.0, 0.016], np.float32)
    mb.add_raw(mat_region, pos, nrm, uv, np.asarray(tris_f, np.uint32))
    mb.add_raw(mat_region, pos - off_b, -nrm, uv, np.asarray(tris_b, np.uint32))


def _add_uv_quad(
    mb: MultiMatMeshBuilder, mat_region: str, p00, p10, p11, p01,
    uv_rect: Tuple[float, float, float, float] = (0.0, 0.0, 1.0, 1.0), double_sided: bool = False,
) -> None:
    u0, v0, u1, v1 = uv_rect
    P = np.array([p00, p10, p11, p01], dtype=np.float32)
    fn = np.cross(P[1] - P[0], P[2] - P[0])
    fn /= max(1e-8, float(np.linalg.norm(fn)))
    N = np.repeat(fn[None, :], 4, axis=0).astype(np.float32)
    UV = np.array([[u0, v1], [u1, v1], [u1, v0], [u0, v0]], dtype=np.float32)
    mb.add_raw(mat_region, P, N, UV, np.array([0, 1, 2, 0, 2, 3], dtype=np.uint32))
    if double_sided:
        mb.add_raw(mat_region, P - fn * 0.012, -N, UV, np.array([0, 2, 1, 0, 3, 2], dtype=np.uint32))


def build_all_eternia_valley_fleet() -> None:
    print("\n=== [3/3] Building 4 Watercraft + 1 Salvage Crawler (`eternia_valley_fleet.glb`) ===")
    mats = build_eternia_fleet_materials()
    roots: List[SceneNodeSpec] = []

    # --------------------------------------------------------------------------
    # 1. `et_canal_barge` — 20.0 x 4.4 m *Jìng-Hǎi* flat-bottomed canal barge
    #    State Black & celadon cabin, closed-eye bow medallion, 72-sign `office:boat` porcelain plaque!
    # --------------------------------------------------------------------------
    et_hull = MultiMatMeshBuilder("et_canal_barge_hull", mats)
    et_dy = _add_monohull_shell(et_hull, "etn_state_urushi", "etn_hinoki_deck", "etn_celadon_ceramic",
                                length=20.0, beam=4.4, depth=1.18, sheer_bow=0.38, sheer_stern=0.42,
                                transom_frac=0.78, bow_frac=0.64, flat_bottom=0.72)
    # State Black & celadon low-bridge *Jìng-Hǎi* canal cabin (`z = -7.6..-1.8`)
    et_hull.add_box("etn_state_urushi", (3.25, 1.55, 5.80), center=(0.0, et_dy + 0.82, -4.70))
    et_hull.add_box("etn_celadon_ceramic", (3.58, 0.16, 6.20), center=(0.0, et_dy + 1.66, -4.70))
    et_hull.add_box("etn_gilt_bronze", (3.32, 0.07, 5.88), center=(0.0, et_dy + 1.56, -4.70))
    # Forward lock-master coaming & tabernacle mast step (`z = 3.2`)
    et_hull.add_box("etn_state_urushi", (3.10, 0.42, 6.40), center=(0.0, et_dy + 0.24, 2.40))
    et_hull.add_cylinder("etn_state_urushi", 0.12, 0.09, 6.40, n_seg=10, center=(0.0, et_dy + 3.20, 2.80))

    # Closed-Eye Bow Medallion (`uv_rect=(0.15, 0.54, 0.85, 0.98)` of `etn_barge_plaque`) on +Z stem!
    et_hull.add_cylinder("etn_gilt_bronze", 0.50, 0.50, 0.08, axis="z", n_seg=8, center=(0.0, et_dy + 0.12, 10.02))
    _add_uv_quad(et_hull, "etn_barge_plaque",
                 (-0.42, et_dy - 0.30, 10.07), (0.42, et_dy - 0.30, 10.07),
                 ( 0.42, et_dy + 0.54, 10.07), (-0.42, et_dy + 0.54, 10.07),
                 uv_rect=(0.14, 0.54, 0.86, 0.98))
    # 72-Sign `office:boat` Lux porcelain plaques on port & starboard cabin walls (`uv_rect=(0.02, 0.02, 0.98, 0.50)`)!
    _add_uv_quad(et_hull, "etn_barge_plaque",
                 (1.64, et_dy + 0.55, -3.20), (1.64, et_dy + 0.55, -6.20),
                 (1.64, et_dy + 1.30, -6.20), (1.64, et_dy + 1.30, -3.20),
                 uv_rect=(0.02, 0.02, 0.98, 0.50))
    _add_uv_quad(et_hull, "etn_barge_plaque",
                 (-1.64, et_dy + 0.55, -6.20), (-1.64, et_dy + 0.55, -3.20),
                 (-1.64, et_dy + 1.30, -3.20), (-1.64, et_dy + 1.30, -6.20),
                 uv_rect=(0.02, 0.02, 0.98, 0.50))

    et_sail = MultiMatMeshBuilder("et_canal_sail", mats)
    et_sail.add_cylinder("etn_state_urushi", 0.06, 0.05, 3.80, axis="z", center=(0.0, 2.05, 0.0))
    _add_sail_sheet(et_sail, "etn_canal_sail", 3.60, 4.00, 0.34, center=(0.08, 0.0, 0.0), top_taper=0.86, fore_aft=True)

    et_sweep = MultiMatMeshBuilder("et_yuloh_sweep", mats)
    et_sweep.add_tube_between("etn_state_urushi", (0.0, 0.22, 0.0), (0.0, -0.72, -3.60), 0.052, 0.036, n_seg=8)
    et_sweep.add_box("etn_celadon_ceramic", (0.08, 0.38, 1.25), center=(0.0, -0.80, -3.95))

    et_cel_cargo = MultiMatMeshBuilder("et_celadon_crates", mats)
    for cx in (-0.85, 0.85):
        for cz in (0.2, 1.8, 3.4):
            et_cel_cargo.add_box("etn_state_urushi", (1.05, 0.52, 1.15), center=(cx, 0.26, cz))
            et_cel_cargo.add_cylinder("etn_celadon_ceramic", 0.24, 0.20, 0.42, n_seg=12, center=(cx - 0.22, 0.72, cz))
            et_cel_cargo.add_cylinder("etn_celadon_ceramic", 0.24, 0.20, 0.42, n_seg=12, center=(cx + 0.22, 0.72, cz))

    et_rice_cargo = MultiMatMeshBuilder("et_rice_bales", mats)
    for rx in (-0.82, 0.0, 0.82):
        for rz in (0.4, 2.0, 3.6):
            et_rice_cargo.add_sphere("hemp_rigging", 0.48, center=(rx, 0.30, rz), scale_xyz=(0.95, 0.62, 1.32))

    roots.append(SceneNodeSpec("et_canal_barge", visual=et_hull, children=[
        SceneNodeSpec("Pivot_YardSail", visual=et_sail, translation=(0.0, et_dy + 4.05, 2.65)),
        SceneNodeSpec("Pivot_SteeringSweep", visual=et_sweep, translation=(0.0, et_dy + 0.48, -9.85)),
        SceneNodeSpec("Slot_Cargo_CeladonCrates", visual=et_cel_cargo, translation=(0.0, et_dy + 0.16, 0.0)),
        SceneNodeSpec("Slot_Cargo_RiceBales", visual=et_rice_cargo, translation=(0.0, et_dy + 0.16, 0.0)),
        SceneNodeSpec("et_canal_barge_deck-convcolonly", collider=build_convex_box_collider((4.1, 0.28, 19.2), y0=et_dy - 0.12)),
    ]))

    # --------------------------------------------------------------------------
    # 2. `farport_overseas_trader_hull` — Alien non-Kratorian pelagic vessel anchored off `ma-gè`
    #    Curved rib-like sea-ivory spars, iridescent nacre-scale hull strakes, twin oiled-kelp fan-sails!
    # --------------------------------------------------------------------------
    fp_hull = MultiMatMeshBuilder("farport_overseas_trader", mats)
    fp_dy = _add_monohull_shell(fp_hull, "fp_nacre_strakes", "fp_sea_ivory", "fp_sea_ivory",
                                length=21.2, beam=4.8, depth=1.85, sheer_bow=1.65, sheer_stern=1.55,
                                transom_frac=0.06, bow_frac=0.02, flat_bottom=0.15)
    # Sweeping alien curved leviathan sea-ivory rib-spars arching over the pelagic hull (`9` paired ribs + spiral prow/stern horns!)
    for ri, rz in enumerate(np.linspace(-6.8, 6.8, 9)):
        arch_h = 2.15 + 0.55 * math.sin(math.pi * (ri + 0.5) / 9.0)
        arch_w = 2.25 * math.sin(math.pi * (0.14 + 0.72 * (ri / 8.0)))
        for sx in (-1.0, 1.0):
            rib_pts = [
                (sx * arch_w, fp_dy + 0.05, float(rz)),
                (sx * arch_w * 1.12, fp_dy + arch_h * 0.52, float(rz) + 0.12),
                (sx * 0.12, fp_dy + arch_h, float(rz) - 0.18),
            ]
            fp_hull.add_polyline_taper("fp_sea_ivory", rib_pts, 0.11, 0.038, n_seg=8)
    # Alien nautilus-chambered central cabin pod + curved sea-ivory outrigger floats
    fp_hull.add_sphere("fp_nacre_strakes", 1.55, center=(0.0, fp_dy + 0.95, -1.6), scale_xyz=(1.12, 0.82, 2.05))
    for sx in (-1.0, 1.0):
        # Curved outrigger sea-ivory Akas & sleek nacre stabilizer float!
        for az in (-3.2, 2.4):
            fp_hull.add_polyline_taper("fp_sea_ivory", [
                (sx * 1.85, fp_dy + 0.25, az), (sx * 3.15, fp_dy + 0.52, az), (sx * 3.85, 0.42, az)
            ], 0.085, 0.052, n_seg=8)
        fp_hull.add_sphere("fp_nacre_strakes", 0.42, center=(sx * 3.85, 0.36, -0.4), scale_xyz=(0.65, 0.72, 9.2))
    # Twin curved rib-like sea-ivory mast-spars
    fp_hull.add_polyline_taper("fp_sea_ivory", [(0.0, fp_dy, 3.6), (0.0, fp_dy + 4.2, 4.2), (0.0, fp_dy + 8.4, 2.9)], 0.16, 0.06, n_seg=10)
    fp_hull.add_polyline_taper("fp_sea_ivory", [(0.0, fp_dy, -3.4), (0.0, fp_dy + 3.8, -3.0), (0.0, fp_dy + 7.4, -4.4)], 0.14, 0.05, n_seg=10)

    fp_fore_fan = MultiMatMeshBuilder("fp_fore_fansail", mats)
    _add_sail_sheet(fp_fore_fan, "fp_oiled_kelp_sail", 5.2, 5.4, 0.56, center=(0.10, 0.0, 0.0), top_taper=0.58, fore_aft=True)
    for fk in range(6):
        ang_f = -0.62 + fk * 0.248
        fp_fore_fan.add_tube_between("fp_sea_ivory", (0.05, -2.5, 0.0),
                                     (0.14, 2.5 * math.cos(ang_f * 0.45), math.sin(ang_f) * 2.7), 0.048, 0.020, n_seg=7)

    fp_aft_fan = MultiMatMeshBuilder("fp_aft_fansail", mats)
    _add_sail_sheet(fp_aft_fan, "fp_oiled_kelp_sail", 4.4, 4.6, 0.48, center=(0.10, 0.0, 0.0), top_taper=0.58, fore_aft=True)
    for fk in range(5):
        ang_f = -0.56 + fk * 0.28
        fp_aft_fan.add_tube_between("fp_sea_ivory", (0.05, -2.1, 0.0),
                                    (0.14, 2.1 * math.cos(ang_f * 0.45), math.sin(ang_f) * 2.3), 0.044, 0.018, n_seg=7)

    fp_sweep = MultiMatMeshBuilder("fp_ivory_rudder", mats)
    fp_sweep.add_polyline_taper("fp_sea_ivory", [(0.0, 0.3, 0.0), (0.0, -0.8, -1.8), (0.0, -1.3, -2.8)], 0.07, 0.03, n_seg=8)
    fp_sweep.add_box("fp_nacre_strakes", (0.08, 0.55, 1.10), center=(0.0, -1.15, -2.35))

    fp_cargo = MultiMatMeshBuilder("fp_nacre_pods", mats)
    for px, pz in ((-0.75, 1.4), (0.75, 1.4), (0.0, 2.5)):
        fp_cargo.add_sphere("fp_nacre_strakes", 0.44, center=(px, 0.34, pz), scale_xyz=(1.0, 0.78, 1.35))

    roots.append(SceneNodeSpec("farport_overseas_trader_hull", visual=fp_hull, children=[
        SceneNodeSpec("Pivot_YardSail", visual=fp_fore_fan, translation=(0.0, fp_dy + 4.9, 3.65)),
        SceneNodeSpec("Pivot_LateenYard", visual=fp_aft_fan, translation=(0.0, fp_dy + 4.3, -3.55)),
        SceneNodeSpec("Pivot_SteeringSweep", visual=fp_sweep, translation=(0.0, fp_dy + 0.85, -10.2)),
        SceneNodeSpec("Slot_Cargo_PelagicNacre", visual=fp_cargo, translation=(0.0, fp_dy + 0.14, 0.0)),
        SceneNodeSpec("farport_trader_deck-convcolonly", collider=build_convex_box_collider((4.4, 0.30, 19.6), y0=fp_dy - 0.14)),
    ]))

    # --------------------------------------------------------------------------
    # 3. `bp_blockade_lugger` — Weather-beaten `Bè-tõ-pò` cliff-hoist blockade runner (14.8 x 4.0 m)
    #    Open-eyed driftwood figurehead, Latin letters, hoist-ring shackles on keel/deck, patched indigo lug-sails!
    # --------------------------------------------------------------------------
    bp_hull = MultiMatMeshBuilder("bp_blockade_lugger_hull", mats)
    bp_dy = _add_monohull_shell(bp_hull, "bp_tarred_clinker", "bp_driftwood", "bp_forged_iron",
                                length=14.8, beam=4.0, depth=1.45, sheer_bow=0.92, sheer_stern=0.68,
                                transom_frac=0.38, bow_frac=0.04, flat_bottom=0.25)
    # Open-Eyed Driftwood Figurehead at bowsprit stem (`+Z = 7.4..8.6`)!
    bp_hull.add_tube_between("bp_driftwood", (0.0, bp_dy + 0.55, 6.2), (0.0, bp_dy + 1.15, 8.85), 0.10, 0.065, n_seg=8)
    bp_hull.add_sphere("bp_driftwood", 0.34, center=(0.0, bp_dy + 0.72, 7.75), scale_xyz=(0.78, 0.95, 1.32))
    for sx in (-1.0, 1.0):
        # Staring wide-open figurehead eyes (`uv_rect=(0.12, 0.04, 0.88, 0.48)` of `bp_open_eye_board`)!
        _add_uv_quad(bp_hull, "bp_open_eye_board",
                     (sx * 0.27, bp_dy + 0.62, 7.55 if sx > 0 else 8.05),
                     (sx * 0.27, bp_dy + 0.62, 8.05 if sx > 0 else 7.55),
                     (sx * 0.27, bp_dy + 0.88, 8.05 if sx > 0 else 7.55),
                     (sx * 0.27, bp_dy + 0.88, 7.55 if sx > 0 else 8.05),
                     uv_rect=(0.12, 0.04, 0.88, 0.48))
        # Painted Latin hull nameboards (`BE-TO-PO · OPEN EYE III`, `uv_rect=(0.04, 0.54, 0.96, 0.96)`)!
        _add_uv_quad(bp_hull, "bp_open_eye_board",
                     (sx * 1.48, bp_dy + 0.12, 3.60 if sx > 0 else 5.60),
                     (sx * 1.48, bp_dy + 0.12, 5.60 if sx > 0 else 3.60),
                     (sx * 1.48, bp_dy + 0.58, 5.60 if sx > 0 else 3.60),
                     (sx * 1.48, bp_dy + 0.58, 3.60 if sx > 0 else 5.60),
                     uv_rect=(0.04, 0.54, 0.96, 0.96))

    # Heavy Forged-Iron Cliff-Hoist Shackle Rings & Keel-Linked Lifting Bridles (`z = -3.4` and `z = +3.2`)!
    for hz in (-3.4, 3.2):
        # Keel-anchored vertical iron tie-beam rising through deck to giant forged cliff-crane hoist ring!
        bp_hull.add_cylinder("bp_forged_iron", 0.065, 0.065, bp_dy + 0.62, n_seg=8, center=(0.0, 0.5 * (bp_dy + 0.62), hz))
        bp_hull.add_box("bp_forged_iron", (1.65, 0.10, 0.24), center=(0.0, bp_dy + 0.16, hz))
        bp_hull.add_torus("bp_forged_iron", 0.26, 0.055, axis="x", offset=(0.0, bp_dy + 0.78, hz))
        for sx in (-1.65, 1.65):
            # Hull-side chain-plate shackle rings strapped down to the keel!
            bp_hull.add_torus("bp_forged_iron", 0.14, 0.035, axis="z", offset=(sx, bp_dy + 0.28, hz))
            bp_hull.add_tube_between("bp_forged_iron", (sx, bp_dy + 0.26, hz), (0.0, bp_dy + 0.72, hz), 0.028, 0.028, n_seg=6)

    # Low smuggling cuddy cabin + fore & main lugger masts
    bp_hull.add_box("bp_driftwood", (2.10, 0.85, 2.80), center=(0.0, bp_dy + 0.46, -4.4))
    bp_hull.add_cylinder("bp_driftwood", 0.12, 0.08, 7.8, n_seg=10, center=(0.0, bp_dy + 3.9, 2.1), rot=rot_x(-0.06))
    bp_hull.add_cylinder("bp_driftwood", 0.11, 0.075, 6.8, n_seg=10, center=(0.0, bp_dy + 3.4, -2.2), rot=rot_x(-0.08))

    bp_fore_lug = MultiMatMeshBuilder("bp_fore_lugsail", mats)
    bp_fore_lug.add_tube_between("bp_driftwood", (0.0, 1.5, -1.8), (0.0, 2.4, 2.0), 0.058, 0.042, n_seg=8)
    _add_sail_sheet(bp_fore_lug, "bp_patched_lugsail", 3.6, 3.8, 0.42, center=(0.10, 0.0, 0.1), top_taper=0.76, fore_aft=True)

    bp_main_lug = MultiMatMeshBuilder("bp_main_lugsail", mats)
    bp_main_lug.add_tube_between("bp_driftwood", (0.0, 1.3, -1.6), (0.0, 2.1, 1.7), 0.052, 0.038, n_seg=8)
    _add_sail_sheet(bp_main_lug, "bp_patched_lugsail", 3.1, 3.3, 0.36, center=(0.10, 0.0, 0.05), top_taper=0.76, fore_aft=True)

    bp_rudder = MultiMatMeshBuilder("bp_rudder", mats)
    bp_rudder.add_box("bp_tarred_clinker", (0.11, 1.55, 0.72), center=(0.0, -0.52, -0.34))
    bp_rudder.add_tube_between("bp_driftwood", (0.0, 0.32, 0.0), (0.0, 0.42, 1.15), 0.04, 0.03, n_seg=6)

    bp_cargo = MultiMatMeshBuilder("bp_contraband", mats)
    for cx, cz in ((-0.58, -0.4), (0.58, -0.4), (0.0, 0.7)):
        bp_cargo.add_box("bp_tarred_clinker", (0.72, 0.46, 0.86), center=(cx, 0.24, cz))
        bp_cargo.add_cylinder("bp_driftwood", 0.26, 0.28, 0.58, n_seg=10, center=(cx, 0.29, cz + 0.95))

    roots.append(SceneNodeSpec("bp_blockade_lugger", visual=bp_hull, children=[
        SceneNodeSpec("Pivot_YardSail", visual=bp_fore_lug, translation=(0.0, bp_dy + 4.4, 2.0)),
        SceneNodeSpec("Pivot_LateenYard", visual=bp_main_lug, translation=(0.0, bp_dy + 3.9, -2.3)),
        SceneNodeSpec("Pivot_Rudder", visual=bp_rudder, translation=(0.0, bp_dy + 0.25, -7.42)),
        SceneNodeSpec("Slot_Cargo_SmuggledContraband", visual=bp_cargo, translation=(0.0, bp_dy + 0.12, 0.0)),
        SceneNodeSpec("bp_blockade_lugger_deck-convcolonly", collider=build_convex_box_collider((3.6, 0.28, 13.8), y0=bp_dy - 0.12)),
    ]))

    # --------------------------------------------------------------------------
    # 4. `bp_delta_skiff` — Nimble Battered Sound seal-hunter & smuggling skiff (7.4 x 2.0 m)
    # --------------------------------------------------------------------------
    sk_hull = MultiMatMeshBuilder("bp_delta_skiff_hull", mats)
    sk_dy = _add_monohull_shell(sk_hull, "bp_tarred_clinker", "bp_driftwood", "bp_forged_iron",
                                length=7.4, beam=2.0, depth=0.68, sheer_bow=0.42, sheer_stern=0.34,
                                transom_frac=0.14, bow_frac=0.02, flat_bottom=0.32)
    for tz in (-1.4, 0.0, 1.4):
        sk_hull.add_box("bp_driftwood", (1.62, 0.06, 0.26), center=(0.0, sk_dy + 0.18, tz))
    # Coiled harpoon line, bow hoist shackle & seal-skin float bladders
    sk_hull.add_torus("bp_forged_iron", 0.11, 0.028, axis="x", offset=(0.0, sk_dy + 0.36, 3.15))
    sk_hull.add_torus("hemp_rigging", 0.24, 0.065, axis="y", offset=(0.0, sk_dy + 0.10, 2.35))
    sk_hull.add_tube_between("bp_driftwood", (0.35, sk_dy + 0.18, 0.4), (0.28, sk_dy + 0.28, 3.25), 0.024, 0.016, n_seg=6)

    sk_children: List[SceneNodeSpec] = []
    for oi, (sx, oz) in enumerate(((1.0, 0.0), (-1.0, 0.0))):
        mb_so = MultiMatMeshBuilder(f"sk_oar_{oi}", mats)
        mb_so.add_tube_between("bp_driftwood", (0.0, 0.0, 0.0), (sx * 2.05, -0.42, -0.18), 0.030, 0.022, n_seg=7)
        mb_so.add_box("bp_driftwood", (0.44, 0.025, 0.14), center=(sx * 2.22, -0.46, -0.20), rot=rot_z(-sx * 0.22))
        sk_children.append(SceneNodeSpec(f"Pivot_Oar_{oi}", visual=mb_so, translation=(sx * 0.92, sk_dy + 0.28, oz)))

    sk_sweep = MultiMatMeshBuilder("sk_sweep", mats)
    sk_sweep.add_tube_between("bp_driftwood", (0.0, 0.15, 0.0), (0.0, -0.36, -1.85), 0.032, 0.022, n_seg=7)
    sk_sweep.add_box("bp_driftwood", (0.05, 0.24, 0.65), center=(0.0, -0.40, -2.05))
    sk_children.append(SceneNodeSpec("Pivot_SteeringSweep", visual=sk_sweep, translation=(0.0, sk_dy + 0.30, -3.55)))

    sk_pelts = MultiMatMeshBuilder("sk_seal_pelts", mats)
    sk_pelts.add_sphere("bp_tarred_clinker", 0.36, center=(0.0, 0.18, -0.75), scale_xyz=(1.15, 0.52, 1.55))
    sk_pelts.add_sphere("hemp_rigging", 0.24, center=(-0.32, 0.22, 0.85), scale_xyz=(0.95, 0.72, 1.25))
    sk_children.append(SceneNodeSpec("Slot_Cargo_SealPelts", visual=sk_pelts, translation=(0.0, sk_dy + 0.06, 0.0)))
    sk_children.append(SceneNodeSpec("bp_delta_skiff_deck-convcolonly", collider=build_convex_box_collider((1.75, 0.20, 6.8), y0=sk_dy - 0.08)))
    roots.append(SceneNodeSpec("bp_delta_skiff", visual=sk_hull, children=sk_children))

    # --------------------------------------------------------------------------
    # 5. `yusar_sixwheel_salvage_crawler` — 6-wheeled articulated Carcosa Faraday-caged ruin crawler
    #    HV Ley-capacitor bank, copper Faraday mesh cage, A-frame winch boom & 6 `Pivot_Wheel_*` bogie wheels (`r=0.56 m`)!
    # --------------------------------------------------------------------------
    W_RAD = 0.56
    cr_body = MultiMatMeshBuilder("yusar_crawler_chassis", mats)
    # Articulated front & rear steel chassis frames (`y = 0.56..1.18`, `z = -3.1..+3.1` = 6.2 m + drawbar!)
    cr_body.add_box("yusar_carcosa_plate", (2.05, 0.38, 2.75), center=(0.0, 0.84, 1.55))
    cr_body.add_box("bp_forged_iron", (0.56, 0.32, 0.75), center=(0.0, 0.80, 0.0))  # central articulated bogie joint!
    cr_body.add_torus("yusar_copper_mesh", 0.32, 0.065, axis="y", offset=(0.0, 0.82, 0.0))
    cr_body.add_box("yusar_carcosa_plate", (2.15, 0.36, 3.05), center=(0.0, 0.84, -1.65))
    # Forward tow drawbar & hitch ring (`HitchSocket` at `(0, 0.78, 3.65)`)
    for sx in (-0.38, 0.38):
        cr_body.add_tube_between("bp_forged_iron", (sx, 0.78, 2.85), (0.0, 0.78, 3.62), 0.048, 0.038, n_seg=7)
    cr_body.add_torus("yusar_copper_mesh", 0.11, 0.032, axis="y", offset=(0.0, 0.78, 3.65))

    # Faraday-caged forward operator cab (`z = 0.55..2.75`, `y = 1.04..2.48`)
    cr_body.add_box("yusar_carcosa_plate", (1.92, 0.52, 2.10), center=(0.0, 1.28, 1.62))
    for cx_p in (-0.92, 0.92):
        for cz_p in (0.65, 1.62, 2.55):
            cr_body.add_cylinder("yusar_copper_mesh", 0.042, 0.038, 1.05, n_seg=8, center=(cx_p, 1.98, cz_p))
        cr_body.add_tube_between("yusar_copper_mesh", (cx_p, 2.48, 0.62), (cx_p, 2.48, 2.58), 0.040, 0.040, n_seg=8)
    for cz_r in np.linspace(0.65, 2.55, 6):
        cr_body.add_tube_between("yusar_copper_mesh", (-0.94, 2.48, float(cz_r)), (0.94, 2.48, float(cz_r)), 0.030, 0.030, n_seg=7)
        # Fine copper Faraday mesh bars across windshield & side windows
        cr_body.add_tube_between("yusar_copper_mesh", (-0.94, 1.95, float(cz_r)), (0.94, 1.95, 2.58), 0.014, 0.014, n_seg=5)

    # Rear High-Voltage Ley-Capacitor Bank (`6` glowing `#6ff2ff` Leiden cylinders + copper/gold busbars, `z = -1.95..-0.45`)!
    cr_body.add_box("bp_forged_iron", (1.88, 0.16, 1.65), center=(0.0, 1.10, -1.20))
    for cap_x in (-0.62, 0.0, 0.62):
        for cap_z in (-0.78, -1.58):
            cr_body.add_cylinder("yusar_hv_cyan", 0.21, 0.21, 0.96, n_seg=14, center=(cap_x, 1.64, cap_z))
            for ring_y in (1.28, 1.64, 2.02):
                cr_body.add_torus("yusar_copper_mesh", 0.225, 0.028, axis="y", offset=(cap_x, ring_y, cap_z))
            cr_body.add_sphere("etn_gilt_bronze", 0.085, center=(cap_x, 2.18, cap_z))
        cr_body.add_tube_between("etn_gilt_bronze", (cap_x, 2.18, -0.78), (cap_x, 2.18, -1.58), 0.026, 0.026, n_seg=6)
    cr_body.add_tube_between("yusar_copper_mesh", (-0.62, 2.18, -1.18), (0.62, 2.18, -1.18), 0.028, 0.028, n_seg=6)
    # Rear winch drum
    cr_body.add_cylinder("bp_forged_iron", 0.26, 0.26, 0.78, axis="x", n_seg=12, center=(0.0, 1.28, -2.42))
    cr_body.add_cylinder("yusar_copper_mesh", 0.22, 0.22, 0.62, axis="x", n_seg=12, center=(0.0, 1.28, -2.42))

    # Articulated A-Frame Salvage Winch Boom (`Pivot_WinchBoom` at `(0, 1.25, -2.75)`)
    cr_boom = MultiMatMeshBuilder("yusar_winch_boom", mats)
    for sx in (-0.58, 0.58):
        cr_boom.add_tube_between("bp_forged_iron", (sx, 0.0, 0.0), (0.0, 1.85, -1.55), 0.068, 0.048, n_seg=8)
    cr_boom.add_torus("yusar_copper_mesh", 0.16, 0.038, axis="x", offset=(0.0, 1.85, -1.58))
    cr_boom.add_tube_between("bp_forged_iron", (0.0, 1.78, -1.58), (0.0, 0.45, -1.58), 0.022, 0.022, n_seg=6)
    cr_boom.add_torus("etn_gilt_bronze", 0.14, 0.032, axis="z", offset=(0.0, 0.34, -1.58))

    # 6 heavy bogie wheels (`Pivot_Wheel_FL/FR/ML/MR/BL/BR` centered at `y = 0.56` -> exact `min_y = 0.0000`!)
    cr_children: List[SceneNodeSpec] = [
        SceneNodeSpec("HitchSocket", translation=(0.0, 0.78, 3.65)),
        SceneNodeSpec("DraftHitch", translation=(0.0, 0.78, 3.65)),
        SceneNodeSpec("Pivot_WinchBoom", visual=cr_boom, translation=(0.0, 1.25, -2.75)),
    ]
    wheel_positions = [
        ("Pivot_Wheel_FL",  1.22,  2.05),
        ("Pivot_Wheel_FR", -1.22,  2.05),
        ("Pivot_Wheel_ML",  1.22, -0.35),
        ("Pivot_Wheel_MR", -1.22, -0.35),
        ("Pivot_Wheel_BL",  1.22, -2.15),
        ("Pivot_Wheel_BR", -1.22, -2.15),
    ]
    for w_nm, wx, wz in wheel_positions:
        mb_w = MultiMatMeshBuilder(f"cr_{w_nm}", mats)
        mb_w.add_cylinder("yusar_rubber_tyre", W_RAD, W_RAD, 0.34, axis="x", n_seg=20, center=(0.0, 0.0, 0.0))
        mb_w.add_cylinder("bp_forged_iron", 0.34, 0.34, 0.36, axis="x", n_seg=14, center=(0.0, 0.0, 0.0))
        mb_w.add_cylinder("yusar_copper_mesh", 0.14, 0.14, 0.40, axis="x", n_seg=10, center=(0.0, 0.0, 0.0))
        for sp_k in range(6):
            ang_s = sp_k * TAU / 6.0
            mb_w.add_box("bp_forged_iron", (0.37, 0.055, 0.085),
                         center=(0.0, math.sin(ang_s) * 0.44, math.cos(ang_s) * 0.44), rot=rot_x(-ang_s))
        cr_children.append(SceneNodeSpec(w_nm, visual=mb_w, translation=(wx, W_RAD, wz)))

    cr_cores = MultiMatMeshBuilder("cr_ancient_cores", mats)
    cr_cores.add_sphere("fp_sea_ivory", 0.32, center=(-0.45, 0.30, 0.55), scale_xyz=(1.0, 0.85, 1.2))
    cr_cores.add_cylinder("yusar_hv_cyan", 0.18, 0.18, 0.48, n_seg=10, center=(0.45, 0.26, 0.55))
    cr_children.append(SceneNodeSpec("Slot_Cargo_AncientCores", visual=cr_cores, translation=(0.0, 1.06, 0.0)))
    cr_children.append(SceneNodeSpec("yusar_crawler_chassis-convcolonly", collider=build_convex_box_collider((2.45, 1.45, 6.2), y0=0.42)))
    roots.append(SceneNodeSpec("yusar_sixwheel_salvage_crawler", visual=cr_body, children=cr_children))

    OUT_FLEET_GLB.parent.mkdir(parents=True, exist_ok=True)
    tris, nbytes, stats = export_pbr_setpieces_glb(
        OUT_FLEET_GLB, "EterniaValleyFleet", roots, mats,
        "godot/tools/build_eternian_fauna_mechs_fleet.py#fleet",
    )
    assert_glb_100pct_pbr(OUT_FLEET_GLB)
    for rname, rtris, bmin, bmax in stats:
        sp = bmax - bmin
        assert abs(float(bmin[1])) <= 1e-3, f"{rname} min_y={bmin[1]} != 0.0000!"
        print(f"  [VESSEL] {rname:<30} | {rtris:6d} tris | {sp[0]:.2f}x{sp[2]:.2f}x{sp[1]:.2f} m | min_y={bmin[1]:+.4f}")
    print(f"  [OK] Exported {OUT_FLEET_GLB.name} ({nbytes / (1024 * 1024):.2f} MiB, {tris} total tris)")


def main() -> None:
    build_all_farside_battered_fauna()
    build_all_ancient_keeper_walkers()
    build_all_eternia_valley_fleet()
    print("\n=== ALL 3 ETERNIA / FARSIDE / BATTERED / ANCIENT / YUSAR GLB PACKS BUILT & 100%-PBR VERIFIED! ===")


if __name__ == "__main__":
    main()
