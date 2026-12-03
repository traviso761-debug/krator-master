#!/usr/bin/env python3
"""
godot/tools/build_voth_fauna_and_fleet.py
Deterministic 100%-3-Map-1K-PBR Procedural & Imported Builder for Subagent V6:

  1. 5 Rigged Voth Bay Fauna (`godot/data/vehicles/voth_bay_fauna_rigged.glb`):
     - `voth_elephant_bug` (Imported from `kits/fauna/models/elephant-bug.json` @ monumental Silt-Strider
       proportions + gleaming `rough = 0.04` 3D ruby-amber arthropod compound eyes & ocelli on `head`
       + `Socket_Rider` / `Socket_Handler` + `Slot_Tack_VothPassengerHowdah` w/ Blitrit purple canopy,
       ash-white diamond & redrawn 33-letter Vothic banner + `Slot_Tack_CargoHollows`)
     - `voth_giant_beetle` (Imported from `kits/fauna/models/beetle.json` + `rough = 0.04` 3D glossy
       arthropod eyes + `Socket_Rider` + `HitchSocket` + `Slot_Tack_VothCartYoke` & `Slot_Tack_DrumArenaPaint`
       w/ dripping ash-white Vothic diamond war-paint)
     - `voth_pit_lizard` (100% Procedural 3.90 m muscular draught & Drum Cauldron arena saurian matching
       `kits/fauna/krator-fauna-voth.js` — multi-jointed spine/tail, articulated toothy lower `Jaw`, dorsal
       osteoderm scute crest, 4 sprawling 5-clawed limbs, fine pebbled reptile-scale PBR hide, fiery slit-pupil
       `rough = 0.04` 3D amber predator eyes, `Socket_Rider` + `HitchSocket`, `Slot_Tack_VothHarness`, and
       procedural ground `walk`/`walk_cycle`/`run`/`idle_breathe`/`idle_graze`/`bite_strike`/`rear_roar` clips)
     - `voth_cliff_racer` (100% Procedural 2.65 m wingspan Voth caldera/ashlands aerial predator — sleek
       plum-slate & ash-ochre leathery wings on multi-jointed wing bones, tall blade-like cranial crest,
       long barbed tail-fluke, fierce `rough = 0.04` 3D glossy amber eyes, and procedural `fly_flap`,
       `glide`, `perch_idle`, `dive_strike` clips)
     - `scyvoi_aux_fire_salamander` (100% Procedural 3.10 m volcanic/steppe war-amphibian/salamander —
       glossy obsidian-slate skin patterned w/ glowing ember-orange & gold dorsal blotches, broad grinning
       head w/ gleaming `rough = 0.04` 3D gold-slit eyes, 4 sturdy webbed/clawed legs, `Socket_Rider` +
       `HitchSocket` + `Slot_Tack_VothAuxKhilat` purple-gold shawl & ash-white diamond cockade)

  2. 6 Voth Naval/Canal Vessels + 1 Court Palanquin (`godot/data/vehicles/voth_fleet_and_barges.glb`):
     - `voth_flagship` (stepped Tzun gilt stern-castle, Blitrit purple royal lateen/square sails w/ ash-white
       diamond & redrawn Vothic inscription, cast bronze sun-ram)
     - `voth_chitin_bireme` (Almua warship — dark iridescent chitin-sheathed naval hull [canon naval exception!],
       7 overlapping carapace deck arches, twin oar-banks w/ `Socket_OarBench`, cast naval-bronze ram)
     - `voth_shim_barge` (broad-beamed Lake of Shim & klir Rivrh bulk dye/grain barge w/ purple vat deck-cradles
       & sweep-rudder)
     - `voth_bay_dhow` (fast Ring Sea lateen spice dhow)
     - `voth_narrows_ferry` (flat-decked Bay/Drum river cable-and-sweep ferry)
     - `voth_canton_gondola` (sleek upturned-prow Voth city canal taxi w/ purple silk baldachin)
     - `voth_court_palanquin` (carved gilded-wood & Blitrit purple curtains w/ `BearerGrip_FL/FR/BL/BR` sockets)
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
from _vothic_script_svg import draw_vothic_line_pil
import build_cluster3_beast_rider_mounts as BR

OUT_FAUNA_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "voth_bay_fauna_rigged.glb"
OUT_FLEET_GLB = REPO_ROOT / "godot" / "data" / "vehicles" / "voth_fleet_and_barges.glb"


# ==============================================================================
# PART 1: 1K PBR ATLAS & 5 RIGGED VOTH BAY FAUNA (`voth_bay_fauna_rigged.glb`)
# ==============================================================================

VOTH_FAUNA_TILES: Dict[str, Tuple[float, float, float, float]] = {
    "eye_arthropod_ruby":    (0.00, 0.00, 0.25, 0.25),
    "eye_predator_amber":    (0.25, 0.00, 0.50, 0.25),
    "eye_racer_fierce":      (0.50, 0.00, 0.75, 0.25),
    "eye_salamander_gold":   (0.75, 0.00, 1.00, 0.25),
    "pit_lizard_hide":       (0.00, 0.25, 0.25, 0.50),
    "pit_lizard_scute_claw": (0.25, 0.25, 0.50, 0.50),
    "cliff_racer_body":      (0.50, 0.25, 0.75, 0.50),
    "cliff_racer_wing":      (0.75, 0.25, 1.00, 0.50),
    "salamander_obsidian":   (0.00, 0.50, 0.25, 0.75),
    "strider_beetle_chitin": (0.25, 0.50, 0.50, 0.75),
    "tack_blitrit_royal":    (0.50, 0.50, 0.75, 0.75),
    "tack_voth_banner":      (0.75, 0.50, 1.00, 0.75),
    "tack_arena_warpaint":   (0.00, 0.75, 0.25, 1.00),
    "tack_aux_khilat":       (0.25, 0.75, 0.50, 1.00),
    "voth_carved_timber":    (0.50, 0.75, 0.75, 1.00),
    "voth_gilt_bronze":      (0.75, 0.75, 1.00, 1.00),
}
map_voth_uv = BR.make_uv_mapper(VOTH_FAUNA_TILES, pad=0.008)


def _draw_ash_diamond(dr: ImageDraw.ImageDraw, cx: float, cy: float, rx: float, ry: float,
                      fill_rgb=(238, 232, 220), rim_rgb=(224, 176, 62), lw: int = 4) -> None:
    pts = [(cx, cy - ry), (cx + rx, cy), (cx, cy + ry), (cx - rx, cy)]
    dr.polygon(pts, fill=fill_rgb)
    dr.line(pts + [pts[0]], fill=rim_rgb, width=lw)
    irx, iry = rx * 0.44, ry * 0.44
    ipts = [(cx, cy - iry), (cx + irx, cy), (cx, cy + iry), (cx - irx, cy)]
    dr.polygon(ipts, fill=(75, 42, 110))


def build_voth_fauna_atlas() -> Tuple[bytes, bytes, bytes]:
    """Synthesizes a 1024x1024 3-map PBR atlas (`albedo`, OpenGL `normal`, `ORM`) with:
       - Strictly `rough = 0.04` wet-cornea 3D gaze eye tiles across Row 0
       - Fine high-frequency pebble-scale & leathery micro-relief (ZERO coarse 24-wave sine corduroy!)
       - Redrawn 33-letter Vothic script (`draw_vothic_line_pil`) on tack banners & arena livery.
    """
    S = 1024
    tw = th = 256
    albedo = np.zeros((S, S, 3), dtype=np.float64)
    height = np.zeros((S, S), dtype=np.float64)
    rough = np.full((S, S), 0.64, dtype=np.float64)
    metal = np.zeros((S, S), dtype=np.float64)
    ao = np.ones((S, S), dtype=np.float64)

    yy = np.broadcast_to(np.linspace(0.0, 1.0, th)[:, None], (th, tw))
    xx = np.broadcast_to(np.linspace(0.0, 1.0, tw)[None, :], (th, tw))
    f_a = BR._fbm(th, tw, [(18, 18, 0.55), (44, 44, 0.45)], 7601)
    f_b = BR._fbm(th, tw, [(22, 56, 0.50), (52, 112, 0.50)], 7602)
    f_blotch = BR._fbm(th, tw, [(6, 6, 0.62), (13, 13, 0.38)], 7603)

    # Fine 64-freq reticulated reptile pebble-scales & 78-freq leathery grain (NO 24-wave corduroy!)
    pebble_scales = 0.5 + 0.5 * np.cos(xx * TAU * 64.0 + 2.3 * f_a) * np.cos(yy * TAU * 64.0 - 2.3 * f_b)
    fine_grain = 0.5 + 0.5 * np.sin(xx * TAU * 78.0 + 3.0 * f_b) * np.cos(yy * TAU * 52.0 + 1.8 * f_a)

    def put(col: int, row: int, alb, hgt, rgh, met=None, tile_ao=None):
        y0, x0 = row * th, col * tw
        albedo[y0:y0 + th, x0:x0 + tw] = np.clip(alb, 0.01, 0.99)
        height[y0:y0 + th, x0:x0 + tw] = hgt
        rough[y0:y0 + th, x0:x0 + tw] = np.clip(rgh, 0.04, 0.99)
        if met is not None:
            metal[y0:y0 + th, x0:x0 + tw] = np.clip(met, 0.0, 1.0)
        if tile_ao is not None:
            ao[y0:y0 + th, x0:x0 + tw] = np.clip(tile_ao, 0.45, 1.0)

    # Row 0: Four `rough = 0.04` 3D glossy gaze eye tiles
    eye_specs = [
        ((0.92, 0.24, 0.12), (0.38, 0.06, 0.08), (0.18, 0.06, 0.06), "arthropod"),  # (0,0) ruby-amber ocelli/compound
        ((0.98, 0.68, 0.12), (0.78, 0.28, 0.04), (0.90, 0.84, 0.72), "slit"),       # (1,0) pit-lizard fiery slit amber
        ((0.96, 0.62, 0.14), (0.68, 0.22, 0.08), (0.86, 0.78, 0.68), "slit"),       # (2,0) cliff-racer fierce amber
        ((0.99, 0.80, 0.18), (0.86, 0.44, 0.06), (0.20, 0.16, 0.14), "slit"),       # (3,0) fire-salamander gold-slit
    ]
    for ci, espec in enumerate(eye_specs):
        ea, eh, _ = BR._paint_vivid_eye_tile(tw, th, *espec)
        put(ci, 0, ea, eh, np.full((th, tw), 0.04))

    # (0,1) pit_lizard_hide: Olive-moss reptile scales (`0x6d8a4b`) + dark forest dorsal bands (`0x3e5228`) + pale cream belly (`0xc4c48a`)
    lib_rep = BR._load_lib_rgb("skin.reptile.scales", tw, th)
    dorsal_m = np.clip(1.0 - np.abs(xx - 0.5) * 2.35, 0.0, 1.0)
    belly_m = np.clip((np.abs(xx - 0.5) - 0.32) * 4.4, 0.0, 1.0)
    bands_m = BR.smoothstep(0.24, 0.56, np.sin(yy * TAU * 7.5 + 1.5 * f_a)) * dorsal_m
    liz_base = np.array([0.43, 0.54, 0.29])[None, None, :] * (0.84 + 0.26 * pebble_scales[:, :, None])
    if lib_rep is not None:
        liz_base = 0.64 * liz_base + 0.36 * lib_rep
    liz_band = np.array([0.23, 0.31, 0.15])[None, None, :] * (0.84 + 0.24 * pebble_scales[:, :, None])
    liz_belly = np.array([0.76, 0.76, 0.54])[None, None, :] * (0.90 + 0.16 * pebble_scales[:, :, None])
    liz_col = liz_base * (1.0 - 0.82 * bands_m[:, :, None]) + liz_band * (0.82 * bands_m[:, :, None])
    liz_col = liz_col * (1.0 - 0.80 * belly_m[:, :, None]) + liz_belly * (0.80 * belly_m[:, :, None])
    put(0, 1, liz_col, 0.24 * pebble_scales + 0.08 * f_a, 0.48, tile_ao=0.88 + 0.12 * pebble_scales)

    # (1,1) pit_lizard_scute_claw: Olive-horn dorsal osteoderm scutes (0..0.45), ivory teeth (0.45..0.72), dark keratin claws (0.72..1.0)
    w_tth = BR.smoothstep(0.43, 0.48, yy) * (1.0 - BR.smoothstep(0.70, 0.75, yy))
    w_clw = BR.smoothstep(0.70, 0.75, yy)
    w_sct = np.clip(1.0 - w_tth - w_clw, 0.0, 1.0)
    c_sct = np.array([0.29, 0.36, 0.20])[None, None, :] * (0.84 + 0.24 * pebble_scales[:, :, None])
    c_tth = np.array([0.88, 0.84, 0.72])[None, None, :] * (0.90 + 0.14 * f_a[:, :, None])
    c_clw = np.array([0.16, 0.16, 0.13])[None, None, :] * (0.86 + 0.20 * fine_grain[:, :, None])
    put(1, 1, c_sct * w_sct[:, :, None] + c_tth * w_tth[:, :, None] + c_clw * w_clw[:, :, None],
        0.22 * pebble_scales * w_sct + 0.12 * fine_grain * (1.0 - w_sct), 0.38)

    # (2,1) cliff_racer_body: Plum-slate dorsal skin + ash-ochre flank + pale sage-ash belly + cranial blade-crest (0.72..1.0)
    w_crest = BR.smoothstep(0.70, 0.75, yy)
    cr_dors = np.array([0.30, 0.25, 0.35])[None, None, :] * (0.86 + 0.22 * pebble_scales[:, :, None])
    cr_ochre = np.array([0.56, 0.48, 0.34])[None, None, :] * (0.88 + 0.18 * pebble_scales[:, :, None])
    cr_belly = np.array([0.64, 0.62, 0.50])[None, None, :] * (0.90 + 0.14 * fine_grain[:, :, None])
    cr_body = cr_dors * dorsal_m[:, :, None] + cr_ochre * (1.0 - dorsal_m)[:, :, None]
    cr_body = cr_body * (1.0 - 0.75 * belly_m[:, :, None]) + cr_belly * (0.75 * belly_m[:, :, None])
    cr_blade = (
        np.array([0.46, 0.26, 0.38])[None, None, :] * (0.55 + 0.45 * xx[:, :, None])
        + np.array([0.74, 0.56, 0.32])[None, None, :] * (0.45 * (1.0 - xx[:, :, None]))
    ) * (0.88 + 0.18 * fine_grain[:, :, None])
    put(2, 1, cr_body * (1.0 - w_crest)[:, :, None] + cr_blade * w_crest[:, :, None],
        0.20 * pebble_scales * (1.0 - w_crest) + 0.26 * fine_grain * w_crest, 0.46)

    # (3,1) cliff_racer_wing: Leathery plum-slate & ash-ochre patagium membrane w/ subtle vascular micro-veins
    vein = BR.smoothstep(0.62, 0.88, np.sin((xx * 9.0 + yy * 4.0 + 0.8 * f_a) * math.pi))
    wm_plum = np.array([0.27, 0.22, 0.31])[None, None, :] * (0.88 + 0.18 * fine_grain[:, :, None])
    wm_ochre = np.array([0.62, 0.50, 0.33])[None, None, :] * (0.88 + 0.18 * fine_grain[:, :, None])
    wm_mix = wm_plum * (0.42 + 0.58 * yy[:, :, None]) + wm_ochre * (0.58 * (1.0 - yy[:, :, None]))
    wm_fin = wm_mix * (1.0 - 0.28 * vein[:, :, None]) + np.array([0.18, 0.14, 0.20])[None, None, :] * (0.28 * vein[:, :, None])
    put(3, 1, wm_fin, 0.18 * fine_grain + 0.16 * vein, 0.52)

    # (0,2) salamander_obsidian: Wet glossy obsidian-slate amphibian skin w/ glowing ember-orange & gold dorsal blotches!
    lib_amp = BR._load_lib_rgb("skin.amphibian.warty_toad", tw, th)
    sal_dors = np.clip(1.0 - np.abs(xx - 0.5) * 2.1, 0.0, 1.0)
    sal_belly = np.clip((np.abs(xx - 0.5) - 0.35) * 4.5, 0.0, 1.0)
    blotch_raw = f_blotch * (0.65 + 0.35 * np.sin(yy * TAU * 5.0 + 2.0 * f_a)) * sal_dors
    w_ember = BR.smoothstep(0.24, 0.38, blotch_raw)
    w_gold = BR.smoothstep(0.42, 0.54, blotch_raw)
    obs_skin = np.array([0.11, 0.12, 0.15])[None, None, :] * (0.84 + 0.28 * pebble_scales[:, :, None])
    if lib_amp is not None:
        obs_skin = 0.72 * obs_skin + 0.28 * (lib_amp * 0.35)
    c_ember = np.array([0.92, 0.36, 0.08])[None, None, :] * (0.90 + 0.16 * pebble_scales[:, :, None])
    c_gold = np.array([0.98, 0.76, 0.18])[None, None, :] * (0.92 + 0.12 * pebble_scales[:, :, None])
    c_sbel = np.array([0.24, 0.21, 0.23])[None, None, :] * (0.90 + 0.14 * pebble_scales[:, :, None])
    sal_col = obs_skin * (1.0 - w_ember)[:, :, None] + c_ember * w_ember[:, :, None]
    sal_col = sal_col * (1.0 - w_gold)[:, :, None] + c_gold * w_gold[:, :, None]
    sal_col = sal_col * (1.0 - 0.75 * sal_belly)[:, :, None] + c_sbel * (0.75 * sal_belly)[:, :, None]
    put(0, 2, sal_col, 0.22 * pebble_scales + 0.10 * w_ember, 0.22 + 0.10 * sal_belly, tile_ao=0.90 + 0.10 * pebble_scales)

    # (1,2) strider_beetle_chitin: Warm silt-amber & umber chitin eyelid/hollow match
    lib_ch = BR._load_lib_rgb("leather.chitin.carapace", tw, th)
    ch_col = np.array([0.38, 0.29, 0.20])[None, None, :] * (0.86 + 0.24 * fine_grain[:, :, None])
    if lib_ch is not None:
        ch_col = 0.55 * ch_col + 0.45 * lib_ch
    put(1, 2, ch_col, 0.24 * fine_grain, 0.28)

    # (2,2) tack_blitrit_royal: Deep Blitrit purple silk (`#4b2a6e`) w/ gold brocade border & ash-white Vothic diamond
    lib_silk = BR._load_lib_rgb("cloth.silk", tw, th)
    im_bl = Image.new("RGB", (tw, th), (75, 42, 110))
    dbl = ImageDraw.Draw(im_bl)
    dbl.rectangle([8, 8, tw - 8, th - 8], outline=(224, 176, 62), width=8)
    dbl.rectangle([18, 18, tw - 18, th - 18], outline=(238, 232, 220), width=3)
    _draw_ash_diamond(dbl, tw * 0.5, th * 0.5, 58, 72, lw=5)
    bl_arr = np.asarray(im_bl, dtype=np.float64) / 255.0
    if lib_silk is not None:
        lum_s = (0.3 * lib_silk[:, :, 0] + 0.59 * lib_silk[:, :, 1] + 0.11 * lib_silk[:, :, 2])[:, :, None]
        bl_arr = np.clip(bl_arr * (0.82 + 0.34 * lum_s), 0.02, 0.98)
    put(2, 2, bl_arr, 0.18 * fine_grain, 0.42)

    # (3,2) tack_voth_banner: Blitrit purple guild banner w/ ash-white diamond & redrawn 33-letter Vothic calligraphy!
    im_bn = Image.new("RGB", (tw, th), (66, 34, 98))
    im_bh = Image.new("L", (tw, th), 110)
    dbn = ImageDraw.Draw(im_bn)
    dbh = ImageDraw.Draw(im_bh)
    dbn.rectangle([6, 6, tw - 6, th - 6], outline=(226, 178, 64), width=7)
    _draw_ash_diamond(dbn, tw * 0.5, 76.0, 38.0, 46.0, lw=4)
    draw_vothic_line_pil(dbn, dbh, "blïtrit tzun.", (18, 136, tw - 18, 192), ink_rgb=(240, 234, 222), mark_rgb=(238, 188, 72))
    draw_vothic_line_pil(dbn, dbh, "klir voth", (22, 194, tw - 22, 242), ink_rgb=(232, 220, 202), mark_rgb=(238, 188, 72))
    bn_arr = (np.asarray(im_bn, dtype=np.float64) / 255.0) * (0.90 + 0.16 * fine_grain[:, :, None])
    bh_arr = np.asarray(im_bh, dtype=np.float64) / 255.0
    put(3, 2, bn_arr, 0.30 * bh_arr + 0.12 * fine_grain, 0.46)

    # (0,3) tack_arena_warpaint: Dark umber-chitin arena carapace splashed w/ dripping ash-white Vothic diamond war-paint!
    im_wp = Image.new("RGB", (tw, th), (56, 42, 32))
    im_wh = Image.new("L", (tw, th), 90)
    dwp = ImageDraw.Draw(im_wp)
    dwh = ImageDraw.Draw(im_wh)
    _draw_ash_diamond(dwp, tw * 0.5, 92.0, 68.0, 62.0, fill_rgb=(240, 235, 224), rim_rgb=(214, 72, 42), lw=5)
    # Bold vertical paint drips descending from the ash-white arena diamond
    for dx_px, d_len, d_w in ((-46, 78, 7), (-28, 114, 9), (-8, 136, 10), (14, 122, 8), (34, 96, 9), (50, 68, 6)):
        x_p = int(tw * 0.5 + dx_px)
        y_s = int(92 + 62 * (1.0 - abs(dx_px) / 72.0))
        dwp.line([(x_p, y_s - 6), (x_p, min(th - 10, y_s + d_len))], fill=(238, 232, 220), width=d_w)
        dwp.ellipse([x_p - d_w // 2 - 2, min(th - 16, y_s + d_len - 4), x_p + d_w // 2 + 2, min(th - 6, y_s + d_len + 6)], fill=(238, 232, 220))
        dwh.line([(x_p, y_s - 6), (x_p, min(th - 10, y_s + d_len))], fill=215, width=d_w)
    draw_vothic_line_pil(dwp, dwh, "tzun", (48, 58, tw - 48, 124), ink_rgb=(75, 42, 110), mark_rgb=(214, 72, 42))
    wp_arr = (np.asarray(im_wp, dtype=np.float64) / 255.0) * (0.88 + 0.18 * fine_grain[:, :, None])
    wh_arr = np.asarray(im_wh, dtype=np.float64) / 255.0
    put(0, 3, wp_arr, 0.34 * wh_arr + 0.16 * fine_grain, 0.34)

    # (1,3) tack_aux_khilat: Scyvoi-Auxiliary Blitrit purple & gold stepped khilat shawl + ash-white diamond cockade
    im_kh = Image.new("RGB", (tw, th), (82, 40, 118))
    im_khh = Image.new("L", (tw, th), 110)
    dkh = ImageDraw.Draw(im_kh)
    dkhh = ImageDraw.Draw(im_khh)
    dkh.rectangle([6, 6, tw - 6, th - 6], outline=(232, 184, 58), width=10)
    dkh.rectangle([20, 20, tw - 20, th - 20], outline=(198, 68, 34), width=5)
    _draw_ash_diamond(dkh, tw * 0.5, 92.0, 48.0, 54.0, lw=5)
    draw_vothic_line_pil(dkh, dkhh, "skyvoi voth", (24, 162, tw - 24, 226), ink_rgb=(242, 236, 224), mark_rgb=(236, 186, 64))
    kh_arr = (np.asarray(im_kh, dtype=np.float64) / 255.0) * (0.90 + 0.16 * fine_grain[:, :, None])
    khh_arr = np.asarray(im_khh, dtype=np.float64) / 255.0
    put(1, 3, kh_arr, 0.28 * khh_arr + 0.14 * fine_grain, 0.44)

    # (2,3) voth_carved_timber: Rich lacquered mahogany/teak howdah & yoke timber
    lib_wd = BR._load_lib_rgb("wood.mahogany", tw, th)
    wd_arr = np.array([0.34, 0.21, 0.14])[None, None, :] * (0.86 + 0.22 * fine_grain[:, :, None])
    if lib_wd is not None:
        wd_arr = 0.55 * wd_arr + 0.45 * lib_wd
    put(2, 3, wd_arr, 0.22 * fine_grain, 0.42)

    # (3,3) voth_gilt_bronze: Cast Vothic naval/tack gilt bronze hardware
    lib_bz = BR._load_lib_rgb("metal.bronze.cast", tw, th)
    bz_arr = np.array([0.80, 0.62, 0.28])[None, None, :] * (0.86 + 0.22 * fine_grain[:, :, None])
    if lib_bz is not None:
        bz_arr = 0.50 * bz_arr + 0.50 * lib_bz
    put(3, 3, bz_arr, 0.26 * fine_grain, 0.26, met=0.88)

    nrm_rgb, orm_rgb = BR._height_to_normal_and_orm(height, rough, metal, ao=ao, strength=2.1)
    return BR._encode_jpg(albedo, 92), BR._encode_jpg(nrm_rgb, 91), BR._encode_jpg(orm_rgb, 91)


def build_voth_elephant_bug(reg: BR.MaterialRegistry) -> Dict:
    """1. `voth_elephant_bug` <- `kits/fauna/models/elephant-bug.json` @ monumental Silt-Strider proportions."""
    S = 11.0  # ~20.2 m L x 18.4 m H x 16.4 m W monumental Silt-Strider!
    pkg, ppts, eye_acc = BR.load_json_fauna_rig(
        "voth_elephant_bug", "elephant-bug.json", None, S, reg, 0, map_voth_uv,
        sockets_spec=[
            ("Socket_Rider",   "thorax", (0.00, 18.45, -1.55)),
            ("Socket_Handler", "head",   (0.00, 13.55,  2.65)),
        ],
        clips=BR.GROUND_CLIPS, flying=False, stride_mps=2.45,
        bake_perch_bind=True,
    )
    h_pts = ppts["head"]
    # Anatomically seated ruby-amber compound eyes + anterior ocelli on the bulbous front `head` dome (`z = 6.8..7.6`)!
    for s in (-1.0, 1.0):
        eye_acc.add_gaze_eye(
            s, (s * 1.72, 12.55, 6.95), 0.38, "head",
            "eye_arthropod_ruby", gaze_dir=(s * 0.78, 0.14, 0.61),
            eyelid_tile="strider_beetle_chitin", eyelid_sub=(0.06, 0.94), ref_pts=h_pts,
        )
        eye_acc.add_gaze_eye(
            s, (s * 1.24, 13.30, 7.55), 0.20, "head",
            "eye_arthropod_ruby", gaze_dir=(s * 0.68, 0.24, 0.69),
            eyelid_tile="strider_beetle_chitin", eyelid_sub=(0.06, 0.94), ref_pts=h_pts,
        )

    bnames = [b["name"] for b in pkg["bones"]]

    # Tack 1: `Slot_Tack_VothPassengerHowdah` — Carved timber deck, gilt rails, Blitrit purple canopy & Vothic banners + handler deck
    t_howdah = BR.SkinnedBuilder(bnames, map_voth_uv)
    # Main dorsal howdah platform seated cleanly on thorax crown (`y ~ 18.25`, `z ~ -1.55`)
    deck_y = 18.22
    deck_z = -1.55
    t_howdah.add_box((0.0, deck_y, deck_z), (1.75, 0.18, 2.25), "thorax", "voth_carved_timber", (0.04, 0.96))
    # Cradle beams hugging dorsal carapace
    for sz_off in (-1.45, 0.0, 1.45):
        t_howdah.add_tube([[-2.35, deck_y - 0.85, deck_z + sz_off], [0.0, deck_y - 0.05, deck_z + sz_off], [2.35, deck_y - 0.85, deck_z + sz_off]],
                          [[0.12, 0.12], [0.15, 0.15], [0.12, 0.12]], "thorax", "voth_carved_timber", (0.04, 0.96), n_seg=8)
    # Carved corner posts + balustrade rails + arched Blitrit purple canopy roof
    canopy_y = deck_y + 2.35
    for sx in (-1.58, 1.58):
        t_howdah.add_box((sx, deck_y + 0.58, deck_z), (0.07, 0.42, 2.15), "thorax", "tack_blitrit_royal", (0.04, 0.96))
        for sz in (-2.05, 0.0, 2.05):
            t_howdah.add_tube([[sx, deck_y + 0.12, deck_z + sz], [sx, canopy_y, deck_z + sz]],
                              [[0.085, 0.085], [0.068, 0.068]], "thorax", "voth_carved_timber", (0.04, 0.96), n_seg=8)
            t_howdah.add_ellipsoid((sx, canopy_y + 0.12, deck_z + sz), (0.11, 0.14, 0.11), "thorax", "voth_gilt_bronze", (0.04, 0.96), n_lat=6, n_lon=10)
    # Arched Blitrit purple canopy sheet w/ ash-white diamond + gilt ridge spire
    n_u, n_v = 11, 9
    P_can = np.zeros((n_v, n_u, 3), dtype=np.float64)
    for iv, vf in enumerate(np.linspace(-1.0, 1.0, n_v)):
        for iu, uf in enumerate(np.linspace(-1.0, 1.0, n_u)):
            P_can[iv, iu] = [uf * 1.82, canopy_y + 0.62 * (1.0 - uf * uf), deck_z + vf * 2.32]
    t_howdah.add_double_sheet(P_can, "thorax", "tack_blitrit_royal", (0.02, 0.98), thick=0.06)
    t_howdah.add_tube([[0.0, canopy_y + 0.65, deck_z - 2.34], [0.0, canopy_y + 0.65, deck_z + 2.34]],
                      [[0.07, 0.07], [0.07, 0.07]], "thorax", "voth_gilt_bronze", (0.04, 0.96), n_seg=8)
    # Twin tall Blitrit purple banners bearing redrawn 33-letter Vothic script (`tack_voth_banner`)
    for sx in (-1.72, 1.72):
        bx, bz = sx, deck_z - 2.10
        t_howdah.add_tube([[bx, deck_y + 0.2, bz], [bx, canopy_y + 1.85, bz]],
                          [[0.055, 0.055], [0.038, 0.038]], "thorax", "voth_gilt_bronze", (0.04, 0.96), n_seg=7)
        t_howdah.add_box((bx + (0.04 if sx > 0 else -0.04), canopy_y + 0.72, bz - 0.42),
                         (0.025, 0.92, 0.46), "thorax", "tack_voth_banner", (0.02, 0.98))
    # Forward handler's steering pulpit on `head` (`(0.0, 13.40, 2.65)`)
    t_howdah.add_box((0.0, 13.38, 2.65), (0.92, 0.12, 0.88), "head", "voth_carved_timber", (0.04, 0.96))
    t_howdah.add_box((0.0, 13.88, 3.45), (0.88, 0.40, 0.06), "head", "tack_voth_banner", (0.02, 0.98))

    # Tack 2: `Slot_Tack_CargoHollows` — Twin flank cargo hollows, woven lashings & Blitrit-tarped freight bales
    t_cargo = BR.SkinnedBuilder(bnames, map_voth_uv)
    for sx in (-1.0, 1.0):
        cx, cy, cz = sx * 3.86, 14.10, -1.45
        # Carved chitin-rimmed cargo hollow rack & lashed purple/timber crates
        t_cargo.add_box((cx, cy, cz), (0.42, 0.95, 1.85), "thorax", "strider_beetle_chitin", (0.04, 0.96))
        t_cargo.add_box((cx + sx * 0.28, cy + 0.18, cz - 0.72), (0.44, 0.62, 0.68), "thorax", "tack_blitrit_royal", (0.04, 0.96))
        t_cargo.add_box((cx + sx * 0.28, cy + 0.14, cz + 0.72), (0.42, 0.58, 0.66), "thorax", "voth_carved_timber", (0.04, 0.96))
        for lz in (-0.85, 0.0, 0.85):
            t_cargo.add_tube([[sx * 1.8, 17.85, cz + lz], [cx + sx * 0.68, cy + 0.82, cz + lz], [cx + sx * 0.68, cy - 0.82, cz + lz]],
                              [[0.045, 0.045], [0.045, 0.045], [0.045, 0.045]], "thorax", "voth_gilt_bronze", (0.04, 0.96), n_seg=6)

    return BR.finalize_imported_species(pkg, eye_acc, {
        "Slot_Tack_VothPassengerHowdah": t_howdah,
        "Slot_Tack_CargoHollows": t_cargo,
    })


def build_voth_giant_beetle(reg: BR.MaterialRegistry) -> Dict:
    """2. `voth_giant_beetle` <- `kits/fauna/models/beetle.json` (`arena` horned breed) + 3D glossy eyes + yoke & arena paint."""
    S = 2.45
    pkg, ppts, eye_acc = BR.load_json_fauna_rig(
        "voth_giant_beetle", "beetle.json", "arena", S, reg, 0, map_voth_uv,
        sockets_spec=[
            ("Socket_Rider", "thorax", (0.00, 1.94, -0.34)),
            ("HitchSocket",  "abd",    (0.00, 1.12, -1.84)),
        ],
        clips=BR.GROUND_CLIPS, flying=False, stride_mps=1.15,
        bake_perch_bind=True,
    )
    h_pts = ppts["head"]
    for s in (-1.0, 1.0):
        eye_acc.add_gaze_eye(
            s, (s * 0.46, 1.44, 1.12), 0.082, "head",
            "eye_arthropod_ruby", gaze_dir=(s * 0.80, 0.22, 0.56),
            eyelid_tile="strider_beetle_chitin", eyelid_sub=(0.06, 0.94), ref_pts=h_pts,
        )

    bnames = [b["name"] for b in pkg["bones"]]

    # Tack 1: `Slot_Tack_VothCartYoke` — Carved hardwood collar-yoke, bronze trace rings, Blitrit pad & draught poles
    t_yoke = BR.SkinnedBuilder(bnames, map_voth_uv)
    BR.add_saddle_frame_and_pads(
        t_yoke, (0.0, 1.88, -0.34), 0.62, 0.34, 0.68, "thorax",
        cloth_tile="tack_blitrit_royal", cloth_sub=(0.04, 0.96),
        wood_tile="voth_carved_timber", wood_sub=(0.04, 0.96),
        trim_tile="voth_gilt_bronze", trim_sub=(0.04, 0.96),
    )
    # Heavy curved timber cart-yoke beam across pronotum + bronze trace bars back to HitchSocket
    t_yoke.add_tube([[-0.92, 1.56, 0.06], [0.0, 1.98, 0.12], [0.92, 1.56, 0.06]],
                    [[0.065, 0.065], [0.085, 0.085], [0.065, 0.065]], "thorax", "voth_carved_timber", (0.04, 0.96), n_seg=8)
    for sx in (-1.0, 1.0):
        t_yoke.add_torus((sx * 0.90, 1.52, 0.06), (1.0, 0.0, 0.0), 0.085, 0.022, "thorax", "voth_gilt_bronze", (0.04, 0.96))
        t_yoke.add_tube([[sx * 0.88, 1.50, 0.04], [sx * 0.72, 1.18, -1.80]],
                        [[0.032, 0.032], [0.028, 0.028]], "abd", "voth_carved_timber", (0.04, 0.96), n_seg=6)

    # Tack 2: `Slot_Tack_DrumArenaPaint` — Dripping ash-white Vothic diamond war-paint shell caparison & Drum Cauldron spikes
    t_arena = BR.SkinnedBuilder(bnames, map_voth_uv)
    # Form-fitted dorsal war-paint shell mantle slightly proud of `abd` (`y ~ 1.82`) and `thorax` (`y ~ 1.93`)
    n_u, n_v = 13, 11
    P_sh = np.zeros((n_v, n_u, 3), dtype=np.float64)
    for iv, vf in enumerate(np.linspace(0.0, 1.0, n_v)):
        z_v = -1.72 + vf * 0.72
        env = math.sin(math.pi * (0.12 + 0.78 * vf))
        for iu, uf in enumerate(np.linspace(-1.0, 1.0, n_u)):
            ang = uf * 1.18
            P_sh[iv, iu] = [math.sin(ang) * 0.82 * env, 1.16 + math.cos(ang) * 0.69 * (0.65 + 0.35 * env), z_v]
    t_arena.add_double_sheet(P_sh, "abd", "tack_arena_warpaint", (0.02, 0.98), thick=0.022)
    # Pronotum war-paint shield + bronze arena spikes & Vothic cauldron pennant
    P_th = np.zeros((9, 11, 3), dtype=np.float64)
    for iv, vf in enumerate(np.linspace(0.0, 1.0, 9)):
        z_v = -0.88 + vf * 0.92
        for iu, uf in enumerate(np.linspace(-1.0, 1.0, 11)):
            ang = uf * 1.05
            P_th[iv, iu] = [math.sin(ang) * 0.84, 1.24 + math.cos(ang) * 0.71, z_v]
    t_arena.add_double_sheet(P_th, "thorax", "tack_arena_warpaint", (0.02, 0.98), thick=0.022)
    for sx in (-0.54, 0.54):
        t_arena.add_tube([[sx, 1.78, -0.45], [sx * 1.28, 2.38, -0.62]],
                         [[0.042, 0.042], [0.014, 0.014]], "thorax", "voth_gilt_bronze", (0.04, 0.96), n_seg=7)
        t_arena.add_box((sx * 1.16, 2.12, -0.74), (0.014, 0.22, 0.16), "thorax", "tack_voth_banner", (0.02, 0.98))

    return BR.finalize_imported_species(pkg, eye_acc, {
        "Slot_Tack_VothCartYoke": t_yoke,
        "Slot_Tack_DrumArenaPaint": t_arena,
    })


def build_voth_pit_lizard() -> Dict:
    """3. `voth_pit_lizard` — 100% Procedural 3.90 m muscular draught & Drum Cauldron arena saurian."""
    bones = [
        ("Pelvis",        None,           ( 0.00, 0.62, -0.62)),
        ("Spine",         "Pelvis",       ( 0.00, 0.66,  0.05)),
        ("Chest",         "Spine",        ( 0.00, 0.68,  0.66)),
        ("Neck1",         "Chest",        ( 0.00, 0.72,  1.05)),
        ("Head",          "Neck1",        ( 0.00, 0.75,  1.36)),
        ("Jaw",           "Head",         ( 0.00, 0.62,  1.42)),
        ("Tail1",         "Pelvis",       ( 0.00, 0.58, -1.16)),
        ("Tail2",         "Tail1",        ( 0.00, 0.44, -1.64)),
        ("Tail3",         "Tail2",        ( 0.00, 0.28, -2.02)),
        # Semi-sprawling muscular saurian fore & hind limbs (`kits/fauna/krator-fauna-voth.js` L462-472)
        ("FrontL_Upper",  "Chest",        ( 0.34, 0.60,  0.66)),
        ("FrontL_Lower",  "FrontL_Upper", ( 0.74, 0.44,  0.58)),
        ("FrontL_Foot",   "FrontL_Lower", ( 0.70, 0.06,  0.78)),
        ("FrontR_Upper",  "Chest",        (-0.34, 0.60,  0.66)),
        ("FrontR_Lower",  "FrontR_Upper", (-0.74, 0.44,  0.58)),
        ("FrontR_Foot",   "FrontR_Lower", (-0.70, 0.06,  0.78)),
        ("BackL_Upper",   "Pelvis",       ( 0.36, 0.58, -0.64)),
        ("BackL_Lower",   "BackL_Upper",  ( 0.78, 0.43, -0.52)),
        ("BackL_Foot",    "BackL_Lower",  ( 0.72, 0.06, -0.68)),
        ("BackR_Upper",   "Pelvis",       (-0.36, 0.58, -0.64)),
        ("BackR_Lower",   "BackR_Upper",  (-0.78, 0.43, -0.52)),
        ("BackR_Foot",    "BackR_Lower",  (-0.72, 0.06, -0.68)),
        ("Socket_Rider",  "Spine",        ( 0.00, 1.04,  0.12)),
        ("HitchSocket",   "Pelvis",       ( 0.00, 0.72, -1.12)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = BR.SkinnedBuilder(bnames, map_voth_uv)

    # Broad barrel saurian body + tapering whip tail + wedge skull (`krator-fauna-voth.js` L440-459)
    body_c = BR.catmull_rom([
        [0.0, 0.18, -2.08, 0.022, 0.020],
        [0.0, 0.30, -1.72, 0.095, 0.084],
        [0.0, 0.48, -1.26, 0.210, 0.185],
        [0.0, 0.62, -0.76, 0.360, 0.285],
        [0.0, 0.67, -0.15, 0.465, 0.345],
        [0.0, 0.69,  0.48, 0.440, 0.335],
        [0.0, 0.71,  0.94, 0.330, 0.275],
        [0.0, 0.75,  1.28, 0.265, 0.220],
        [0.0, 0.73,  1.58, 0.210, 0.165],
        [0.0, 0.69,  1.82, 0.115, 0.095],
    ], 60)
    acc.add_tube(
        body_c[:, :3], body_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Head", "Head", "Head"]),
        "pit_lizard_hide", (0.02, 0.98), n_seg=28,
    )

    # Articulated muscular lower jaw + interlocking conical predator teeth!
    jaw_c = BR.catmull_rom([
        [0.0, 0.61, 1.28, 0.215, 0.075],
        [0.0, 0.59, 1.54, 0.165, 0.062],
        [0.0, 0.61, 1.79, 0.092, 0.042],
    ], 16)
    acc.add_tube(jaw_c[:, :3], jaw_c[:, 3:5], "Jaw", "pit_lizard_hide", (0.04, 0.96), n_seg=16)
    for s in (-1.0, 1.0):
        for k in range(7):
            u = k / 6.0
            tz = 1.36 + 0.40 * u
            tx = s * (0.168 - 0.076 * u)
            acc.add_tube([[tx, 0.665, tz], [tx, 0.615, tz + 0.006]], [[0.014, 0.014], [0.0025, 0.0025]],
                         "Head", "pit_lizard_scute_claw", (0.46, 0.68), n_seg=6)
            acc.add_tube([[tx * 0.90, 0.605, tz + 0.015], [tx * 0.90, 0.650, tz + 0.018]], [[0.012, 0.012], [0.0025, 0.0025]],
                         "Jaw", "pit_lizard_scute_claw", (0.46, 0.68), n_seg=6)

    # Dorsal osteoderm scute crest down neck, back & tail (`13` sculpted horn-scute plates)
    scute_bones = ["Neck1", "Chest", "Chest", "Spine", "Spine", "Spine", "Pelvis", "Pelvis", "Tail1", "Tail1", "Tail2", "Tail2", "Tail3"]
    for k, s_bn in enumerate(scute_bones):
        u_b = 0.80 - k * 0.056
        idx_b = min(len(body_c) - 1, max(0, int(round(u_b * (len(body_c) - 1)))))
        cy_top = float(body_c[idx_b, 1] + body_c[idx_b, 4])
        cz_top = float(body_c[idx_b, 2])
        sh = 0.095 * math.sin(math.pi * (0.15 + 0.75 * (1.0 - k / 13.0)))
        acc.add_tube([[0.0, cy_top - 0.02, cz_top + 0.03], [0.0, cy_top + sh, cz_top - 0.045]],
                     [[0.034, 0.048], [0.006, 0.008]], s_bn, "pit_lizard_scute_claw", (0.04, 0.42), n_seg=6)

    # Proud `rough = 0.04` fiery slit-pupil 3D amber predator gaze eyes!
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        acc.add_gaze_eye(
            s, (s * 0.195, 0.79, 1.48), 0.050, "Head",
            "eye_predator_amber", gaze_dir=(s * 0.85, 0.20, 0.48),
            eyelid_tile="pit_lizard_hide", eyelid_sub=(0.06, 0.46), ref_pts=head_snap,
        )

    # Muscular shoulder/haunch masses + sprawling 5-clawed limbs
    for pre, top_b, sh_r in (
        ("FrontL", "Chest",  (0.22, 0.20, 0.26)),
        ("FrontR", "Chest",  (0.22, 0.20, 0.26)),
        ("BackL",  "Pelvis", (0.25, 0.23, 0.30)),
        ("BackR",  "Pelvis", (0.25, 0.23, 0.30)),
    ):
        acc.add_ellipsoid(jmap[f"{pre}_Upper"], sh_r, f"{pre}_Upper", "pit_lizard_hide", (0.08, 0.88), n_lat=8, n_lon=12)
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.145, 0.145), (0.105, 0.105), (0.072, 0.072)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], top_b,
            "pit_lizard_hide", (0.08, 0.90), n_seg=14, sub_per_seg=6,
            foot_r=(0.115, 0.052, 0.145), n_claws=5, claw_len=0.078,
            claw_tile="pit_lizard_scute_claw", claw_sub=(0.74, 0.96),
        )

    # Cultural Tack: `Slot_Tack_VothHarness` — Draught collar, bronze trace rings & Blitrit purple Vothic flank pad
    t_har = BR.SkinnedBuilder(bnames, map_voth_uv)
    BR.add_saddle_frame_and_pads(
        t_har, (0.0, 0.98, 0.12), 0.46, 0.32, 0.64, "Spine",
        cloth_tile="tack_blitrit_royal", cloth_sub=(0.04, 0.96),
        wood_tile="voth_carved_timber", wood_sub=(0.04, 0.96),
        trim_tile="voth_gilt_bronze", trim_sub=(0.04, 0.96),
    )
    t_har.add_tube([[-0.44, 0.66, 0.78], [0.0, 0.56, 0.98], [0.44, 0.66, 0.78]],
                   [[0.042, 0.042], [0.052, 0.052], [0.042, 0.042]], "Chest", "voth_gilt_bronze", (0.04, 0.96), n_seg=8)
    for sx in (-1.0, 1.0):
        t_har.add_box((sx * 0.47, 0.72, 0.12), (0.025, 0.22, 0.28), "Spine", "tack_voth_banner", (0.02, 0.98))
        t_har.add_torus((sx * 0.44, 0.68, -0.58), (1.0, 0.0, 0.0), 0.055, 0.015, "Pelvis", "voth_gilt_bronze", (0.04, 0.96))

    return BR.finalize_species_package(
        "voth_pit_lizard", "voth_sprawl_saurian", bones, acc, None,
        {"Slot_Tack_VothHarness": t_har}, ["Socket_Rider", "HitchSocket"],
        target_L=3.90, target_H=1.08,
        clips=["walk", "walk_cycle", "run", "idle_breathe", "idle_graze", "bite_strike", "rear_roar"],
        flying=False, stride_mps=1.25, min_tris=4500, max_tris=15000,
    )


def build_voth_cliff_racer() -> Dict:
    """4. `voth_cliff_racer` — 100% Procedural 2.65 m wingspan caldera/ashlands aerial predator."""
    Y = 0.48
    bones = [
        ("Pelvis",      None,          ( 0.00, Y - 0.01, -0.20)),
        ("Chest",       "Pelvis",      ( 0.00, Y + 0.03,  0.14)),
        ("Neck1",       "Chest",       ( 0.00, Y + 0.08,  0.38)),
        ("Head",        "Neck1",       ( 0.00, Y + 0.13,  0.56)),
        ("Jaw",         "Head",        ( 0.00, Y + 0.07,  0.60)),
        ("Tail1",       "Pelvis",      ( 0.00, Y - 0.03, -0.62)),
        ("Tail2",       "Tail1",       ( 0.00, Y - 0.07, -1.04)),
        ("Tail3",       "Tail2",       ( 0.00, Y - 0.10, -1.36)),
        # Multi-jointed 2.65 m wingspan (`x` reaches +-1.325 m -> 2.65 m exact span!)
        ("WingL_Arm",   "Chest",       ( 0.11, Y + 0.08,  0.12)),
        ("WingL_Fore",  "WingL_Arm",   ( 0.54, Y + 0.18,  0.04)),
        ("WingL_Tip",   "WingL_Fore",  ( 1.04, Y + 0.24, -0.10)),
        ("WingR_Arm",   "Chest",       (-0.11, Y + 0.08,  0.12)),
        ("WingR_Fore",  "WingR_Arm",   (-0.54, Y + 0.18,  0.04)),
        ("WingR_Tip",   "WingR_Fore",  (-1.04, Y + 0.24, -0.10)),
        # Perching hind legs
        ("LegL_Upper",  "Pelvis",      ( 0.09, Y - 0.06, -0.10)),
        ("LegL_Lower",  "LegL_Upper",  ( 0.13, 0.25,      0.03)),
        ("LegL_Foot",   "LegL_Lower",  ( 0.12, 0.04,     -0.05)),
        ("LegR_Upper",  "Pelvis",      (-0.09, Y - 0.06, -0.10)),
        ("LegR_Lower",  "LegR_Upper",  (-0.13, 0.25,      0.03)),
        ("LegR_Foot",   "LegR_Lower",  (-0.12, 0.04,     -0.05)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = BR.SkinnedBuilder(bnames, map_voth_uv)

    # Torso + long barbed tail + narrow toothed snout (`z` from `-1.50` to `+0.85` = `2.35 m` exact!)
    body_c = BR.catmull_rom([
        [0.0, Y - 0.11, -1.50, 0.008, 0.008],
        [0.0, Y - 0.09, -1.16, 0.026, 0.024],
        [0.0, Y - 0.04, -0.74, 0.056, 0.052],
        [0.0, Y - 0.01, -0.32, 0.132, 0.118],
        [0.0, Y + 0.02,  0.06, 0.165, 0.138],
        [0.0, Y + 0.05,  0.34, 0.108, 0.102],
        [0.0, Y + 0.13,  0.54, 0.072, 0.068],
        [0.0, Y + 0.12,  0.70, 0.046, 0.040],
        [0.0, Y + 0.09,  0.85, 0.018, 0.016],
    ], 54)
    acc.add_tube(
        body_c[:, :3], body_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Tail3", "Tail2", "Tail1", "Pelvis", "Chest", "Neck1", "Head", "Head", "Head"]),
        "cliff_racer_body", (0.02, 0.66), n_seg=24,
    )

    # Barbed diamond tail-fluke vane at tail tip (`Tail3`)
    n_tf = 9
    P_fluke = np.zeros((n_tf, 5, 3), dtype=np.float64)
    for ir, u in enumerate(np.linspace(0.0, 1.0, n_tf)):
        fz = -1.24 - 0.26 * u
        fw = 0.11 * math.sin(math.pi * min(1.0, u * 1.08 + 0.04))
        for ic, vf in enumerate(np.linspace(-1.0, 1.0, 5)):
            P_fluke[ir, ic] = [vf * fw, Y - 0.10 - 0.01 * u, fz]
    acc.add_double_sheet(P_fluke, "Tail3", "cliff_racer_wing", (0.04, 0.96), thick=0.010)
    for s in (-1.0, 1.0):
        acc.add_tube([[s * 0.03, Y - 0.09, -1.28], [s * 0.09, Y - 0.09, -1.36]],
                     [[0.010, 0.008], [0.002, 0.002]], "Tail3", "pit_lizard_scute_claw", (0.74, 0.96), n_seg=5)

    # Tall swept blade-like cranial crest on `Head` (`y` reaches `0.92 m` exact!) + articulated toothed `Jaw`
    P_crest = np.zeros((9, 6, 3), dtype=np.float64)
    for ir, u in enumerate(np.linspace(0.0, 1.0, 9)):
        z_b = 0.72 - 0.34 * u
        y_b = Y + 0.13 + 0.02 * math.sin(math.pi * u)
        z_t = 0.62 - 0.52 * u
        y_t = Y + 0.22 + 0.22 * math.sin(math.pi * (0.15 + 0.78 * u))  # max y = 0.48 + 0.44 = 0.92 m!
        for ic, vf in enumerate(np.linspace(0.0, 1.0, 6)):
            P_crest[ir, ic] = [0.0, y_b + (y_t - y_b) * vf, z_b + (z_t - z_b) * vf]
    acc.add_double_sheet(P_crest, "Head", "cliff_racer_body", (0.74, 0.98), thick=0.014)

    jaw_c = BR.catmull_rom([
        [0.0, Y + 0.07, 0.56, 0.046, 0.024],
        [0.0, Y + 0.05, 0.70, 0.030, 0.018],
        [0.0, Y + 0.06, 0.83, 0.014, 0.010],
    ], 12)
    acc.add_tube(jaw_c[:, :3], jaw_c[:, 3:5], "Jaw", "cliff_racer_body", (0.04, 0.66), n_seg=12)
    for s in (-1.0, 1.0):
        for k in range(5):
            u = k / 4.0
            tz = 0.61 + 0.20 * u
            tx = s * (0.034 - 0.016 * u)
            acc.add_tube([[tx, Y + 0.095, tz], [tx, Y + 0.066, tz + 0.004]], [[0.006, 0.006], [0.0015, 0.0015]],
                         "Head", "pit_lizard_scute_claw", (0.46, 0.68), n_seg=5)

    # Fierce `rough = 0.04` 3D glossy amber gaze eyes on `Head`!
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        acc.add_gaze_eye(
            s, (s * 0.052, Y + 0.15, 0.61), 0.024, "Head",
            "eye_racer_fierce", gaze_dir=(s * 0.84, 0.16, 0.52),
            eyelid_tile="cliff_racer_body", eyelid_sub=(0.06, 0.52), ref_pts=head_snap,
        )

    # Sleek multi-jointed 2.65 m leathery wings (`x` out to `+-1.325 m`) + leading-edge arm & 3 wing-finger spars!
    for s, pre in ((1.0, "WingL"), (-1.0, "WingR")):
        w_chain = ["Chest", f"{pre}_Arm", f"{pre}_Fore", f"{pre}_Tip"]
        le_pts = BR.catmull_rom([
            [s * 0.11,  Y + 0.08,  0.24],
            [s * 0.54,  Y + 0.19,  0.16],
            [s * 1.04,  Y + 0.25, -0.02],
            [s * 1.325, Y + 0.20, -0.24],
        ], 18)
        te_pts = BR.catmull_rom([
            [s * 0.12,  Y + 0.03, -0.28],
            [s * 0.52,  Y + 0.11, -0.34],
            [s * 0.98,  Y + 0.17, -0.36],
            [s * 1.325, Y + 0.19, -0.28],
        ], 18)
        le_rad = [[0.028 * (1.0 - 0.68 * (i / 17.0)), 0.024 * (1.0 - 0.68 * (i / 17.0))] for i in range(18)]
        acc.add_tube(le_pts, le_rad, lambda u, wc=w_chain: BR.chain_w(u, wc), "cliff_racer_body", (0.04, 0.64), n_seg=10)

        P_wing = np.zeros((18, 9, 3), dtype=np.float64)
        W_wing = [[BR.chain_w(ir / 17.0, w_chain) for _ in range(9)] for ir in range(18)]
        for ir in range(18):
            for ic, vf in enumerate(np.linspace(0.0, 1.0, 9)):
                camber = 0.022 * math.sin(math.pi * vf) * (1.0 - 0.5 * (ir / 17.0))
                P_wing[ir, ic] = le_pts[ir] * (1.0 - vf) + te_pts[ir] * vf + np.array([0.0, camber, 0.0])
        if s < 0:
            P_wing = P_wing[:, ::-1, :]
        acc.add_double_sheet(P_wing, W_wing, "cliff_racer_wing", (0.02, 0.98), thick=0.008)

        # Wing-wrist claw + 3 dark wing-finger struts across patagium
        acc.add_tube([[s * 0.54, Y + 0.19, 0.17], [s * 0.58, Y + 0.21, 0.25]],
                     [[0.012, 0.012], [0.003, 0.003]], f"{pre}_Fore", "pit_lizard_scute_claw", (0.74, 0.96), n_seg=6)
        for fi_idx, b_nm in ((7, f"{pre}_Fore"), (11, f"{pre}_Tip"), (14, f"{pre}_Tip")):
            acc.add_tube([le_pts[fi_idx], te_pts[fi_idx]], [[0.012, 0.010], [0.004, 0.004]],
                         b_nm, "cliff_racer_body", (0.04, 0.64), n_seg=6)

    # Perching 3-clawed hind legs
    for pre in ("LegL", "LegR"):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.048, 0.052), (0.030, 0.032), (0.020, 0.022)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], "Pelvis",
            "cliff_racer_body", (0.06, 0.64), n_seg=12, sub_per_seg=5,
            foot_r=(0.034, 0.022, 0.052), n_claws=3, claw_len=0.048,
            claw_tile="pit_lizard_scute_claw", claw_sub=(0.74, 0.96),
        )

    return BR.finalize_species_package(
        "voth_cliff_racer", "voth_cliff_racer_flyer", bones, acc, None, {}, [],
        target_L=2.35, target_H=0.92,
        clips=["fly_flap", "glide", "perch_idle", "dive_strike"],
        flying=True, stride_mps=3.40, min_tris=4200, max_tris=15000,
    )


def build_scyvoi_aux_fire_salamander() -> Dict:
    """5. `scyvoi_aux_fire_salamander` — 100% Procedural 3.10 m volcanic/steppe war-amphibian/salamander."""
    bones = [
        ("Pelvis",        None,           ( 0.00, 0.50, -0.46)),
        ("Spine",         "Pelvis",       ( 0.00, 0.54,  0.06)),
        ("Chest",         "Spine",        ( 0.00, 0.55,  0.54)),
        ("Neck1",         "Chest",        ( 0.00, 0.58,  0.86)),
        ("Head",          "Neck1",        ( 0.00, 0.60,  1.12)),
        ("Jaw",           "Head",         ( 0.00, 0.50,  1.18)),
        ("Tail1",         "Pelvis",       ( 0.00, 0.46, -0.92)),
        ("Tail2",         "Tail1",        ( 0.00, 0.36, -1.36)),
        ("Tail3",         "Tail2",        ( 0.00, 0.24, -1.68)),
        ("FrontL_Upper",  "Chest",        ( 0.30, 0.48,  0.54)),
        ("FrontL_Lower",  "FrontL_Upper", ( 0.62, 0.32,  0.48)),
        ("FrontL_Foot",   "FrontL_Lower", ( 0.58, 0.05,  0.66)),
        ("FrontR_Upper",  "Chest",        (-0.30, 0.48,  0.54)),
        ("FrontR_Lower",  "FrontR_Upper", (-0.62, 0.32,  0.48)),
        ("FrontR_Foot",   "FrontR_Lower", (-0.58, 0.05,  0.66)),
        ("BackL_Upper",   "Pelvis",       ( 0.32, 0.46, -0.48)),
        ("BackL_Lower",   "BackL_Upper",  ( 0.64, 0.31, -0.38)),
        ("BackL_Foot",    "BackL_Lower",  ( 0.60, 0.05, -0.52)),
        ("BackR_Upper",   "Pelvis",       (-0.32, 0.46, -0.48)),
        ("BackR_Lower",   "BackR_Upper",  (-0.64, 0.31, -0.38)),
        ("BackR_Foot",    "BackR_Lower",  (-0.60, 0.05, -0.52)),
        ("Socket_Rider",  "Spine",        ( 0.00, 0.88,  0.08)),
        ("HitchSocket",   "Pelvis",       ( 0.00, 0.58, -0.92)),
    ]
    bnames = [b[0] for b in bones]
    jmap = {b[0]: np.array(b[2]) for b in bones}
    acc = BR.SkinnedBuilder(bnames, map_voth_uv)

    # Supple obsidian-and-ember salamander body w/ laterally compressed paddle tail & broad grinning amphibian skull!
    body_c = BR.catmull_rom([
        [0.0, 0.18, -1.72, 0.016, 0.052],
        [0.0, 0.28, -1.42, 0.052, 0.115],
        [0.0, 0.42, -1.02, 0.135, 0.165],
        [0.0, 0.50, -0.58, 0.295, 0.235],
        [0.0, 0.55,  0.02, 0.385, 0.275],
        [0.0, 0.56,  0.48, 0.365, 0.265],
        [0.0, 0.58,  0.84, 0.290, 0.215],
        [0.0, 0.60,  1.12, 0.315, 0.185],
        [0.0, 0.58,  1.34, 0.265, 0.135],
        [0.0, 0.55,  1.48, 0.145, 0.075],
    ], 58)
    acc.add_tube(
        body_c[:, :3], body_c[:, 3:5],
        lambda s: BR.chain_w(s, ["Tail3", "Tail2", "Tail1", "Pelvis", "Spine", "Chest", "Neck1", "Head", "Head", "Head"]),
        "salamander_obsidian", (0.02, 0.98), n_seg=28,
    )

    # Broad grinning lower amphibian jaw + parotoid ember-gland ridges behind eyes!
    jaw_c = BR.catmull_rom([
        [0.0, 0.49, 1.06, 0.265, 0.068],
        [0.0, 0.47, 1.28, 0.220, 0.054],
        [0.0, 0.49, 1.45, 0.125, 0.036],
    ], 14)
    acc.add_tube(jaw_c[:, :3], jaw_c[:, 3:5], "Jaw", "salamander_obsidian", (0.04, 0.96), n_seg=16)
    for s in (-1.0, 1.0):
        acc.add_ellipsoid((s * 0.24, 0.68, 1.02), (0.075, 0.048, 0.125), "Head",
                          "salamander_obsidian", (0.35, 0.68), n_lat=8, n_lon=12, rot3=rot_y(s * 0.22))

    # Gleaming `rough = 0.04` 3D gold-slit eyes seated on dorsolateral amphibian brow sockets!
    head_snap = np.vstack(acc.pos)
    for s in (-1.0, 1.0):
        acc.add_gaze_eye(
            s, (s * 0.215, 0.69, 1.22), 0.048, "Head",
            "eye_salamander_gold", gaze_dir=(s * 0.76, 0.34, 0.55),
            eyelid_tile="salamander_obsidian", eyelid_sub=(0.06, 0.44), ref_pts=head_snap,
        )

    # 4 sturdy webbed & clawed amphibian limbs
    for pre, top_b in (("FrontL", "Chest"), ("FrontR", "Chest"), ("BackL", "Pelvis"), ("BackR", "Pelvis")):
        acc.add_jointed_limb(
            [jmap[f"{pre}_Upper"], jmap[f"{pre}_Lower"], jmap[f"{pre}_Foot"]],
            [(0.125, 0.125), (0.092, 0.092), (0.066, 0.066)],
            [f"{pre}_Upper", f"{pre}_Lower", f"{pre}_Foot"], top_b,
            "salamander_obsidian", (0.08, 0.92), n_seg=14, sub_per_seg=6,
            foot_r=(0.125, 0.036, 0.140), n_claws=4, claw_len=0.055,
            claw_tile="pit_lizard_scute_claw", claw_sub=(0.74, 0.96),
        )

    # Cultural Tack: `Slot_Tack_VothAuxKhilat` — Purple-gold auxiliary khilat shawl saddle & ash-white diamond cockade!
    t_kh = BR.SkinnedBuilder(bnames, map_voth_uv)
    BR.add_saddle_frame_and_pads(
        t_kh, (0.0, 0.82, 0.08), 0.42, 0.28, 0.60, "Spine",
        cloth_tile="tack_aux_khilat", cloth_sub=(0.02, 0.98),
        wood_tile="voth_carved_timber", wood_sub=(0.04, 0.96),
        trim_tile="voth_gilt_bronze", trim_sub=(0.04, 0.96),
    )
    # Draped purple-gold khilat shoulder shawl across Chest + ash-white diamond brow cockade on Head!
    P_shawl = np.zeros((9, 11, 3), dtype=np.float64)
    for iv, vf in enumerate(np.linspace(0.0, 1.0, 9)):
        z_v = -0.28 + vf * 0.88
        for iu, uf in enumerate(np.linspace(-1.0, 1.0, 11)):
            ang = uf * 1.32
            P_shawl[iv, iu] = [math.sin(ang) * 0.41, 0.54 + math.cos(ang) * 0.30, z_v]
    t_kh.add_double_sheet(P_shawl, "Spine", "tack_aux_khilat", (0.02, 0.98), thick=0.016)
    # Forehead ash-white diamond cockade + gilt-bronze boss on `Head`
    t_kh.add_box((0.0, 0.74, 1.16), (0.085, 0.022, 0.095), "Head", "tack_blitrit_royal", (0.18, 0.82), rot3=rot_y(0.785))
    t_kh.add_tube([[0.0, 0.75, 1.14], [0.0, 0.96, 1.02]], [[0.022, 0.022], [0.008, 0.008]],
                  "Head", "tack_aux_khilat", (0.04, 0.96), n_seg=6)

    return BR.finalize_species_package(
        "scyvoi_aux_fire_salamander", "voth_sprawl_saurian", bones, acc, None,
        {"Slot_Tack_VothAuxKhilat": t_kh}, ["Socket_Rider", "HitchSocket"],
        target_L=3.10, target_H=0.96,
        clips=["walk", "walk_cycle", "run", "idle_breathe", "idle_graze", "attack_strike", "rear_roar"],
        flying=False, stride_mps=1.45, min_tris=4400, max_tris=15000,
    )


_orig_proc_clip = BR.synthesize_procedural_species_clip


def _voth_proc_clip(sp: Dict, clip_name: str, dur: float, n_frames: int):
    kind = sp["kind"]
    if kind in ("voth_sprawl_saurian", "voth_cliff_racer_flyer"):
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

            if kind == "voth_sprawl_saurian":
                if clip_name in ("walk", "walk_cycle", "run"):
                    amp = 0.32 if clip_name != "run" else 0.46
                    lat = 0.14 if clip_name != "run" else 0.22
                    d_pos[1] = 0.018 * math.cos(a2)
                    d_pos[0] = 0.025 * math.sin(a1)
                    # Saurian/amphibian diagonal trot + lateral S-wave spine/tail undulation!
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
                elif clip_name in ("bite_strike", "attack_strike"):
                    lunge = float(BR.smoothstep(0.14, 0.36, u) * (1.0 - BR.smoothstep(0.58, 0.86, u)))
                    wind = float(BR.smoothstep(0.02, 0.16, u) * (1.0 - BR.smoothstep(0.16, 0.32, u)))
                    d_pos[2] = 0.22 * lunge - 0.08 * wind
                    d_pos[1] = 0.04 * lunge
                    R["Chest"] = rot_x(-0.14 * wind + 0.18 * lunge)
                    R["Neck1"] = rot_x(-0.22 * wind + 0.26 * lunge)
                    R["Head"] = rot_x(-0.28 * wind + 0.12 * lunge)
                    if "Jaw" in bset:
                        R["Jaw"] = rot_x(0.56 * wind + 0.42 * float(BR.smoothstep(0.18, 0.30, u) * (1.0 - BR.smoothstep(0.32, 0.44, u))))
                    R["Tail1"] = rot_y(0.24 * math.sin(a2))
                    R["Tail2"] = rot_y(0.32 * math.sin(a2 - 0.6))
                elif clip_name == "rear_roar":
                    d_pos[1] = 0.08 * pulse
                    R["Spine"] = rot_x(-0.24 * pulse)
                    R["Chest"] = rot_x(-0.28 * pulse)
                    R["Neck1"] = rot_x(-0.32 * pulse) @ rot_y(0.16 * math.sin(a2) * pulse)
                    R["Head"] = rot_x(-0.22 * pulse) @ rot_y(0.20 * math.sin(a2) * pulse)
                    if "Jaw" in bset:
                        R["Jaw"] = rot_x(0.62 * pulse * (0.75 + 0.25 * math.sin(a2 * 2.0)))
                    R["Tail1"] = rot_y(0.20 * math.sin(a2))
                elif clip_name == "idle_graze":
                    d_pos[1] = -0.02 * pulse
                    R["Neck1"] = rot_x(0.24 * pulse)
                    R["Head"] = rot_x(0.18 * pulse) @ rot_y(0.16 * math.sin(a1) * pulse)
                    if "Jaw" in bset:
                        R["Jaw"] = rot_x(0.18 * abs(math.sin(a2 * 1.5)) * pulse)
                    R["Tail1"] = rot_y(0.12 * math.sin(a1))
                    R["Tail2"] = rot_y(0.18 * math.sin(a1 - 0.5))
                else:  # idle_breathe
                    d_pos[1] = 0.010 * math.sin(a1)
                    R["Chest"] = rot_x(0.028 * math.sin(a1))
                    R["Neck1"] = rot_y(0.06 * math.sin(a1))
                    R["Head"] = rot_y(0.09 * math.sin(a1 - 0.3))
                    R["Tail1"] = rot_y(0.10 * math.sin(a1))
                    R["Tail2"] = rot_y(0.15 * math.sin(a1 - 0.5))
                    if "Tail3" in bset:
                        R["Tail3"] = rot_y(0.20 * math.sin(a1 - 1.0))

            else:  # voth_cliff_racer_flyer
                if clip_name == "fly_flap":
                    d_pos[1] = 0.28 - 0.09 * math.sin(a1)
                    for s, pre in ((1.0, "WingL"), (-1.0, "WingR")):
                        flap_arm = 0.58 * math.sin(a1)
                        flap_fore = 0.42 * math.sin(a1 - 0.48)
                        flap_tip = 0.34 * math.sin(a1 - 0.92)
                        R[f"{pre}_Arm"] = rot_z(s * flap_arm) @ rot_y(-s * 0.10 * math.cos(a1))
                        R[f"{pre}_Fore"] = rot_z(s * flap_fore)
                        R[f"{pre}_Tip"] = rot_z(s * flap_tip)
                    for pre in ("LegL", "LegR"):
                        R[f"{pre}_Upper"] = rot_x(0.62)
                        R[f"{pre}_Lower"] = rot_x(-0.42)
                    R["Neck1"] = rot_x(0.06 * math.cos(a1))
                    R["Tail1"] = rot_x(-0.08 * math.cos(a1))
                    R["Tail2"] = rot_x(-0.10 * math.cos(a1 - 0.4))
                    R["Tail3"] = rot_x(-0.12 * math.cos(a1 - 0.8))
                elif clip_name == "glide":
                    d_pos[1] = 0.30 + 0.035 * math.sin(a1)
                    R["Pelvis"] = rot_z(0.10 * math.sin(a1))
                    for s, pre in ((1.0, "WingL"), (-1.0, "WingR")):
                        R[f"{pre}_Arm"] = rot_z(s * (0.08 + 0.03 * math.sin(a1)))
                        R[f"{pre}_Fore"] = rot_z(s * (-0.05 + 0.025 * math.cos(a1)))
                        R[f"{pre}_Tip"] = rot_z(s * 0.04 * math.sin(a2))
                    for pre in ("LegL", "LegR"):
                        R[f"{pre}_Upper"] = rot_x(0.68)
                        R[f"{pre}_Lower"] = rot_x(-0.46)
                    R["Head"] = rot_y(0.12 * math.sin(a1))
                    R["Tail1"] = rot_y(0.08 * math.sin(a1))
                    R["Tail2"] = rot_y(0.12 * math.sin(a1 - 0.4))
                elif clip_name == "dive_strike":
                    dive = float(BR.smoothstep(0.12, 0.42, u) * (1.0 - BR.smoothstep(0.62, 0.90, u)))
                    d_pos[1] = 0.34 - 0.22 * dive
                    d_pos[2] = 0.30 * dive
                    R["Pelvis"] = rot_x(0.46 * dive)
                    for s, pre in ((1.0, "WingL"), (-1.0, "WingR")):
                        R[f"{pre}_Arm"] = rot_y(s * 0.48 * dive) @ rot_z(s * 0.24 * (1.0 - dive))
                        R[f"{pre}_Fore"] = rot_y(s * 0.36 * dive)
                        R[f"{pre}_Tip"] = rot_z(-s * 0.22 * dive)
                    R["Jaw"] = rot_x(0.52 * dive)
                    for pre in ("LegL", "LegR"):
                        R[f"{pre}_Upper"] = rot_x(-0.44 * dive)
                        R[f"{pre}_Foot"] = rot_x(0.32 * dive)
                else:  # perch_idle
                    d_pos[1] = 0.008 * math.sin(a1)
                    for s, pre in ((1.0, "WingL"), (-1.0, "WingR")):
                        # Folded wings tucked sleekly back at sides while perched
                        R[f"{pre}_Arm"] = rot_z(-s * 0.46) @ rot_y(s * 0.38)
                        R[f"{pre}_Fore"] = rot_y(-s * 0.62) @ rot_z(s * 0.24)
                        R[f"{pre}_Tip"] = rot_y(s * 0.35)
                    R["Neck1"] = rot_x(-0.10 + 0.04 * math.sin(a1))
                    R["Head"] = rot_y(0.18 * math.sin(a1)) @ rot_x(0.06 * math.cos(a2))
                    R["Jaw"] = rot_x(0.08 * max(0.0, math.sin(a2)))
                    R["Tail1"] = rot_y(0.07 * math.sin(a1))
                    R["Tail2"] = rot_y(0.10 * math.sin(a1 - 0.4))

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


BR.synthesize_procedural_species_clip = _voth_proc_clip


def build_all_voth_fauna() -> None:
    print("\n=== [1/2] Building 5 Rigged Voth Bay Fauna (`voth_bay_fauna_rigged.glb`) ===")
    reg = BR.MaterialRegistry()
    alb_j, nrm_j, orm_j = build_voth_fauna_atlas()
    i_a = reg.add_image("voth_fauna_alb", alb_j, "image/jpeg")
    i_n = reg.add_image("voth_fauna_nrm", nrm_j, "image/jpeg")
    i_o = reg.add_image("voth_fauna_orm", orm_j, "image/jpeg")
    atlas_m = reg.add_pbr_material("Mat_Voth_Fauna_Atlas", i_a, i_n, i_o, metallic_factor=1.0, roughness_factor=1.0, double_sided=True)
    assert atlas_m == 0

    species = [
        build_voth_elephant_bug(reg),
        build_voth_giant_beetle(reg),
        build_voth_pit_lizard(),
        build_voth_cliff_racer(),
        build_scyvoi_aux_fire_salamander(),
    ]
    clip_durs = dict(BR.CLIP_SPECS) if hasattr(BR, "CLIP_SPECS") else {}
    clip_durs.update({
        "idle_graze":    (3.20, 33, True),
        "idle_breathe":  (2.80, 29, True),
        "walk":          (1.10, 29, True),
        "walk_cycle":    (1.10, 29, True),
        "run":           (0.75, 21, True),
        "bite_strike":   (1.40, 25, False),
        "attack_strike": (1.40, 25, False),
        "rear_roar":     (1.80, 25, False),
        "fly_flap":      (1.05, 25, True),
        "glide":         (2.60, 29, True),
        "perch_idle":    (3.00, 29, True),
        "dive_strike":   (1.50, 25, False),
    })

    OUT_FAUNA_GLB.parent.mkdir(parents=True, exist_ok=True)
    mb_sz = BR.export_rigged_pack_glb(
        OUT_FAUNA_GLB, "VothBayFaunaRigged",
        "godot/tools/build_voth_fauna_and_fleet.py#fauna",
        species, reg, clip_durs,
    )
    assert_glb_100pct_pbr(OUT_FAUNA_GLB)
    for sp in species:
        print(f"  [FAUNA] {sp['name']:<28} | {sp['total_tris']:6d} tris | sockets={sp['sockets']} | tack={list(sp['tack_slots'].keys())} | clips={sp['clips']}")
    print(f"  [OK] Exported {OUT_FAUNA_GLB.name} ({mb_sz:.2f} MiB)")


# ==============================================================================
# PART 2: 6 VOTH NAVAL/CANAL VESSELS + 1 COURT PALANQUIN (`voth_fleet_and_barges.glb`)
# ==============================================================================

def _paint_voth_royal_sail(line1: str, line2: str, bg_rgb: Tuple[int, int, int], batten_cnt: int = 6):
    """Painter for 1K (`out_res=1024`) PBR sail/banner cloth with ash-white Vothic diamond & redrawn 33-letter Vothic script!"""
    def _painter(alb: np.ndarray, rgh: np.ndarray, met: np.ndarray, ao: np.ndarray, h: np.ndarray) -> None:
        res = alb.shape[0]
        im = Image.fromarray(np.clip(alb * 255.0, 0, 255).astype(np.uint8), mode="RGB")
        im_h = Image.new("L", (res, res), 128)
        dr = ImageDraw.Draw(im)
        dh = ImageDraw.Draw(im_h)
        # Woven sailcloth tint + horizontal batten seams
        ov = Image.new("RGB", (res, res), bg_rgb)
        im = Image.blend(im, ov, 0.72)
        dr = ImageDraw.Draw(im)
        dr.rectangle([14, 14, res - 14, res - 14], outline=(228, 178, 62), width=14)
        dr.rectangle([32, 32, res - 32, res - 32], outline=(238, 232, 220), width=5)
        for bi in range(1, batten_cnt):
            by = int(res * bi / batten_cnt)
            dr.line([(18, by), (res - 18, by)], fill=(42, 24, 58), width=6)
            dh.line([(18, by), (res - 18, by)], fill=185, width=6)
        _draw_ash_diamond(dr, res * 0.5, res * 0.36, res * 0.16, res * 0.19, lw=10)
        draw_vothic_line_pil(dr, dh, line1, (72, int(res * 0.59), res - 72, int(res * 0.76)),
                             ink_rgb=(242, 236, 224), mark_rgb=(238, 188, 72), h_val=215)
        if line2:
            draw_vothic_line_pil(dr, dh, line2, (96, int(res * 0.77), res - 96, int(res * 0.91)),
                                 ink_rgb=(232, 218, 198), mark_rgb=(238, 188, 72), h_val=205)
        alb[:] = np.asarray(im, dtype=np.float32) / 255.0
        h[:] = (np.asarray(im_h, dtype=np.float32) / 255.0 - 0.5) * 0.65
        rgh[:] = np.clip(rgh * 0.85 + 0.10, 0.32, 0.82)
    return _painter


def build_voth_fleet_materials() -> Dict[str, PBRMatSpec]:
    """100% 3-map 1K (`out_res=1024`) PBR material library for Voth Fleet, Canal Craft & Court Palanquin."""
    return {
        "voth_lacquer_hull": PBRMatSpec(
            "voth_lacquer_hull", "wood.lacquer", tint=(0.20, 0.14, 0.10), keep=0.35,
            rough_bias=-0.12, tile_m=2.2, out_res=1024,
        ),
        "voth_tarred_timber": PBRMatSpec(
            "voth_tarred_timber", "wood.tarred", tint=(0.30, 0.23, 0.17), keep=0.40,
            rough_bias=0.02, tile_m=2.0, out_res=1024,
        ),
        "voth_deck_planks": PBRMatSpec(
            "voth_deck_planks", "wood.weathered_brown_planks", tint=(0.48, 0.38, 0.27), keep=0.45,
            rough_bias=0.04, tile_m=1.8, out_res=1024,
        ),
        "voth_carved_mahogany": PBRMatSpec(
            "voth_carved_mahogany", "wood.carved", tint=(0.42, 0.25, 0.16), keep=0.42,
            rough_bias=-0.05, tile_m=1.2, out_res=1024,
        ),
        "voth_almua_chitin": PBRMatSpec(
            # Canon naval exception: dark iridescent chitin-sheathed Almua warship hull!
            "voth_almua_chitin", "leather.chitin.carapace", tint=(0.18, 0.14, 0.22), keep=0.38,
            rough_bias=-0.22, metallic=0.18, tile_m=1.6, out_res=1024,
        ),
        "voth_chitin_rib": PBRMatSpec(
            "voth_chitin_rib", "chitin.shroudant.bronze", tint=(0.28, 0.20, 0.15), keep=0.42,
            rough_bias=-0.16, metallic=0.12, tile_m=1.4, out_res=1024,
        ),
        "voth_naval_bronze": PBRMatSpec(
            "voth_naval_bronze", "metal.bronze.cast", tint=(0.76, 0.56, 0.26), keep=0.45,
            rough_bias=-0.14, metallic=0.88, tile_m=1.2, out_res=1024,
        ),
        "voth_tzun_gilt": PBRMatSpec(
            "voth_tzun_gilt", "metal.gold.sheet.beaten", tint=(0.92, 0.74, 0.30), keep=0.45,
            rough_bias=-0.18, metallic=0.92, tile_m=1.0, out_res=1024,
        ),
        "voth_crimson_tile": PBRMatSpec(
            "voth_crimson_tile", "roof.clay_roof_tiles", tint=(0.46, 0.16, 0.14), keep=0.38,
            rough_bias=-0.06, tile_m=1.5, out_res=1024,
        ),
        "voth_blitrit_silk": PBRMatSpec(
            "voth_blitrit_silk", "cloth.silk", tint=(0.32, 0.16, 0.48), keep=0.32,
            rough_bias=-0.08, tile_m=1.4, out_res=1024,
        ),
        "voth_cream_canopy": PBRMatSpec(
            "voth_cream_canopy", "cloth.canvas.sail", tint=(0.88, 0.83, 0.72), keep=0.42,
            rough_bias=0.04, tile_m=1.6, out_res=1024,
        ),
        "voth_hemp_cordage": PBRMatSpec(
            "voth_hemp_cordage", "cloth.weave.burlap", tint=(0.58, 0.49, 0.35), keep=0.48,
            rough_bias=0.12, tile_m=0.8, out_res=1024,
        ),
        "voth_ocellus_blue": PBRMatSpec(
            "voth_ocellus_blue", "rock.azurite", tint=(0.20, 0.48, 0.88), keep=0.35,
            rough_bias=-0.32, metallic=0.15, emissive_factor=[0.06, 0.16, 0.34], tile_m=0.8, out_res=1024,
        ),
        "voth_royal_purple_sail": PBRMatSpec(
            "voth_royal_purple_sail", "cloth.canvas.sail", tint=(0.30, 0.15, 0.46), keep=0.28,
            wrap_repeat=False, out_res=1024,
            painter=_paint_voth_royal_sail("tzun voth.", "blïtrit almua", (74, 38, 110), batten_cnt=7),
        ),
        "voth_dhow_sail_banner": PBRMatSpec(
            "voth_dhow_sail_banner", "cloth.canvas.sail", tint=(0.86, 0.80, 0.68), keep=0.34,
            wrap_repeat=False, out_res=1024,
            painter=_paint_voth_royal_sail("klir shim.", "voth bay", (102, 58, 132), batten_cnt=5),
        ),
    }


def _add_tapered_hull_shell(
    mb: MultiMatMeshBuilder, hull_mat: str, deck_mat: str, trim_mat: str,
    length: float, beam: float, depth: float, sheer_bow: float, sheer_stern: float,
    transom_frac: float = 0.35, n_u: int = 24, n_v: int = 10, y_keel: float = 0.0,
) -> float:
    """Sculpts a continuous curved 3D monohull shell (`+Z` bow, `-Z` stern, `min_y = y_keel`) + cambered planked deck + wales."""
    half_L = 0.5 * length
    half_B = 0.5 * beam
    us = np.linspace(0.0, 1.0, n_u)  # 0 = stern (-Z), 1 = bow (+Z)

    def half_w_at(u: float) -> float:
        # Smooth pointed bow at u=1, transom_frac width at u=0
        bow_f = math.sin(math.pi * 0.5 * min(1.0, (1.0 - u) / 0.42)) ** 0.78 if u > 0.58 else 1.0
        stern_f = transom_frac + (1.0 - transom_frac) * (math.sin(math.pi * 0.5 * min(1.0, u / 0.34)) ** 0.75) if u < 0.34 else 1.0
        return half_B * bow_f * stern_f

    def sheer_at(u: float) -> float:
        s_a = sheer_stern * (max(0.0, (0.45 - u) / 0.45) ** 1.6)
        s_f = sheer_bow * (max(0.0, (u - 0.50) / 0.50) ** 1.6)
        return y_keel + depth + s_a + s_f

    for side in (-1.0, 1.0):
        verts, nrms, uvs, tris = [], [], [], []
        for iu, u in enumerate(us):
            z = -half_L + u * length
            hw = half_w_at(float(u))
            y_top = sheer_at(float(u))
            keel_lift = 0.22 * depth * (max(0.0, (float(u) - 0.80) / 0.20) ** 1.8)
            y_bot = y_keel + keel_lift
            for iv, vf in enumerate(np.linspace(0.0, 1.0, n_v)):
                # vf=0 at keel centerline, vf=1 at gunwale
                x = side * hw * (vf ** 0.68)
                y = y_bot + (y_top - y_bot) * (vf ** 1.25)
                nx = side * (0.35 + 0.65 * vf)
                ny = -(1.0 - 0.75 * vf)
                verts.append((x, y, z))
                nrms.append((nx, ny, 0.0))
                uvs.append((u * length / 2.0, vf * depth / 1.5))
        stride = n_v
        for iu in range(n_u - 1):
            for iv in range(n_v - 1):
                a = iu * stride + iv
                tris.extend([a, a + 1, a + stride + 1, a, a + stride + 1, a + stride])
        mb.add_raw(hull_mat, np.asarray(verts, np.float32), np.asarray(nrms, np.float32),
                   np.asarray(uvs, np.float32), np.asarray(tris, np.uint32))

        # Gunwale rub-rail wale along both sides
        wale_pts = [(side * half_w_at(float(u)) * 1.01, sheer_at(float(u)), -half_L + float(u) * length) for u in np.linspace(0.02, 0.98, 15)]
        mb.add_polyline_tube(trim_mat, wale_pts, radius=max(0.045, beam * 0.016), n_seg=7)

    # Stern transom closure if transom_frac > 0.05
    if transom_frac > 0.05:
        hw0 = half_w_at(0.0)
        yt0 = sheer_at(0.0)
        mb.add_box(hull_mat, (hw0 * 1.96, yt0 - y_keel - 0.06, 0.14), center=(0.0, 0.5 * (y_keel + yt0), -half_L + 0.07))

    # Cambered planked deck sheet across the hull interior
    d_verts, d_nrms, d_uvs, d_tris = [], [], [], []
    for iu, u in enumerate(us):
        z = -half_L + float(u) * length
        hw = max(0.04, half_w_at(float(u)) * 0.95)
        yd = sheer_at(float(u)) - 0.18 * depth
        for ic, xf in enumerate(np.linspace(-1.0, 1.0, 7)):
            cam = 0.04 * beam * (1.0 - xf * xf)
            d_verts.append((xf * hw, yd + cam, z))
            d_nrms.append((0.0, 1.0, 0.0))
            d_uvs.append(((xf * hw + half_B) / 1.8, (u * length) / 1.8))
    for iu in range(n_u - 1):
        for ic in range(6):
            a = iu * 7 + ic
            d_tris.extend([a, a + 1, a + 8, a, a + 8, a + 7])
    mb.add_raw(deck_mat, np.asarray(d_verts, np.float32), np.asarray(d_nrms, np.float32),
               np.asarray(d_uvs, np.float32), np.asarray(d_tris, np.uint32))

    # Keel & stem/stern post spine
    mb.add_box(trim_mat, (max(0.10, beam * 0.04), max(0.12, depth * 0.12), length * 0.86), center=(0.0, y_keel + max(0.06, depth * 0.06), 0.0))
    return y_keel + depth * 0.84


def _add_billowed_sail(
    mb: MultiMatMeshBuilder, mat_region: str, w: float, h: float, belly: float,
    center: Tuple[float, float, float] = (0.0, 0.0, 0.0), top_taper: float = 1.0,
    fore_aft: bool = False,
) -> None:
    """Double-sided billowed sail sheet w/ [0..1] UVs (`fore_aft=False`: square sail across X; `fore_aft=True`: lateen/fan along Z)."""
    nu, nv = 13, 11
    pos = np.zeros((nv * nu, 3), dtype=np.float32)
    nrm = np.zeros((nv * nu, 3), dtype=np.float32)
    uv = np.zeros((nv * nu, 2), dtype=np.float32)
    cx, cy, cz = center
    for iv, vf in enumerate(np.linspace(0.0, 1.0, nv)):  # 0 = bottom, 1 = top
        row_w = w * (1.0 - (1.0 - top_taper) * vf)
        for iu, uf in enumerate(np.linspace(0.0, 1.0, nu)):
            k = iv * nu + iu
            span_coord = (uf - 0.5) * row_w
            py = cy + (vf - 0.5) * h
            cam = belly * math.sin(math.pi * uf) * math.sin(math.pi * (0.12 + 0.82 * vf))
            if fore_aft:
                pos[k] = (cx + cam, py, cz + span_coord)
                nrm[k] = (1.0, 0.0, 0.0)
            else:
                pos[k] = (cx + span_coord, py, cz + cam)
                nrm[k] = (0.0, 0.0, 1.0)
            uv[k] = (uf, 1.0 - vf)
    tris_f, tris_b = [], []
    for iv in range(nv - 1):
        for iu in range(nu - 1):
            a = iv * nu + iu
            tris_f.extend([a, a + 1, a + nu + 1, a, a + nu + 1, a + nu])
            tris_b.extend([a, a + nu + 1, a + 1, a, a + nu, a + nu + 1])
    off_b = np.array([0.018, 0.0, 0.0] if fore_aft else [0.0, 0.0, 0.018], np.float32)
    mb.add_raw(mat_region, pos, nrm, uv, np.asarray(tris_f, np.uint32))
    mb.add_raw(mat_region, pos - off_b, -nrm, uv, np.asarray(tris_b, np.uint32))


def build_all_voth_fleet_and_palanquin() -> None:
    print("\n=== [2/2] Building 6 Voth Naval/Canal Vessels + 1 Court Palanquin (`voth_fleet_and_barges.glb`) ===")
    mats = build_voth_fleet_materials()
    roots: List[SceneNodeSpec] = []

    # --------------------------------------------------------------------------
    # 1. `voth_flagship` — Stepped Tzun gilt stern-castle, Blitrit purple royal sails, cast bronze sun-ram (24.0 m)
    # --------------------------------------------------------------------------
    fl_hull = MultiMatMeshBuilder("voth_flagship_hull", mats)
    fl_deck_y = _add_tapered_hull_shell(fl_hull, "voth_lacquer_hull", "voth_deck_planks", "voth_tzun_gilt",
                                        length=22.0, beam=5.8, depth=2.1, sheer_bow=1.1, sheer_stern=2.2, transom_frac=0.58)
    # Cast naval-bronze Sun-Ram at prow (+Z)
    fl_hull.add_crystal_prism("voth_naval_bronze", (0.0, 0.95, 10.6), (0.0, 0.08, 1.0), 0.56, 2.05, n_sides=6)
    fl_hull.add_torus("voth_tzun_gilt", 0.48, 0.08, axis="z", offset=(0.0, 1.15, 10.95))
    for k in range(8):
        ang = k * TAU / 8.0
        fl_hull.add_tube_between("voth_tzun_gilt", (0.0, 1.15, 11.0),
                                 (math.cos(ang) * 0.72, 1.15 + math.sin(ang) * 0.72, 11.25), 0.045, 0.015, n_seg=6)
    # Stepped 3-tier Tzun gilt & crimson-tiled stern-castle (`z = -9.8 .. -4.2`)
    c_y = fl_deck_y + 0.35
    for tier_i, (cw, cd, ch, cz) in enumerate(((4.6, 5.2, 1.35, -7.2), (3.6, 4.0, 1.25, -7.6), (2.6, 2.9, 1.15, -8.0))):
        fl_hull.add_box("voth_carved_mahogany", (cw, ch, cd), center=(0.0, c_y + 0.5 * ch, cz))
        fl_hull.add_box("voth_tzun_gilt", (cw + 0.14, 0.12, cd + 0.14), center=(0.0, c_y + ch, cz))
        fl_hull.add_lathe("voth_crimson_tile", [(0.58 * cw, 0.0), (0.28 * cw, 0.48), (0.0, 0.56)],
                          n_seg=4, smooth_radial=False, rot=rot_y(math.pi * 0.25), offset=(0.0, c_y + ch + 0.06, cz))
        c_y += ch + 0.14
    # Amidships Tzun command deckhouse + fore/main/mizzen masts & shrouds
    fl_hull.add_box("voth_carved_mahogany", (3.2, 1.35, 3.6), center=(0.0, fl_deck_y + 0.72, -0.8))
    fl_hull.add_box("voth_crimson_tile", (3.5, 0.22, 3.9), center=(0.0, fl_deck_y + 1.50, -0.8))
    fl_hull.add_cylinder("voth_tarred_timber", 0.18, 0.11, 10.6, n_seg=12, center=(0.0, fl_deck_y + 5.3, 1.2))
    fl_hull.add_cylinder("voth_tarred_timber", 0.14, 0.09, 8.2, n_seg=10, center=(0.0, fl_deck_y + 4.1, 6.4), rot=rot_x(0.10))
    for sx in (-2.55, 2.55):
        fl_hull.add_tube_between("voth_hemp_cordage", (sx, fl_deck_y + 0.6, 1.0), (0.0, fl_deck_y + 9.6, 1.2), 0.028, 0.020, n_seg=6)
        # Gilded bulwark stanchions
        for bz in np.linspace(-4.0, 8.5, 8):
            fl_hull.add_cylinder("voth_tzun_gilt", 0.04, 0.035, 0.65, n_seg=8, center=(sx * 0.94, fl_deck_y + 0.55, float(bz)))

    fl_main_yard = MultiMatMeshBuilder("fl_main_yard", mats)
    fl_main_yard.add_cylinder("voth_tarred_timber", 0.08, 0.06, 6.4, axis="x", center=(0.0, 2.35, 0.0))
    _add_billowed_sail(fl_main_yard, "voth_royal_purple_sail", 6.0, 4.6, 0.68, center=(0.0, 0.0, 0.18), top_taper=0.88)

    fl_fore_lateen = MultiMatMeshBuilder("fl_fore_lateen", mats)
    fl_fore_lateen.add_tube_between("voth_tarred_timber", (0.0, -1.6, -1.8), (0.0, 2.1, 2.2), 0.07, 0.05, n_seg=8)
    _add_billowed_sail(fl_fore_lateen, "voth_royal_purple_sail", 3.6, 3.4, 0.45, center=(0.12, -0.1, 0.15), top_taper=0.45, fore_aft=True)

    fl_rudder = MultiMatMeshBuilder("fl_rudder", mats)
    fl_rudder.add_box("voth_lacquer_hull", (0.14, 2.10, 0.95), center=(0.0, -0.75, -0.45))
    fl_rudder.add_cylinder("voth_tzun_gilt", 0.05, 0.05, 2.30, center=(0.0, 0.15, 0.0))

    fl_cargo = MultiMatMeshBuilder("fl_cargo", mats)
    for cx, cz in ((-0.85, 3.6), (0.85, 3.6), (0.0, 4.6)):
        fl_cargo.add_box("voth_carved_mahogany", (0.78, 0.54, 0.62), center=(cx, 0.27, cz))
        fl_cargo.add_box("voth_tzun_gilt", (0.80, 0.08, 0.64), center=(cx, 0.52, cz))

    roots.append(SceneNodeSpec("voth_flagship", visual=fl_hull, children=[
        SceneNodeSpec("Pivot_YardSail", visual=fl_main_yard, translation=(0.0, fl_deck_y + 6.2, 1.25)),
        SceneNodeSpec("Pivot_LateenYard", visual=fl_fore_lateen, translation=(0.0, fl_deck_y + 5.1, 6.65)),
        SceneNodeSpec("Pivot_Rudder", visual=fl_rudder, translation=(0.0, 1.55, -11.05)),
        SceneNodeSpec("Slot_Cargo_ImperialTithe", visual=fl_cargo, translation=(0.0, fl_deck_y + 0.10, 0.0)),
        SceneNodeSpec("voth_flagship_deck-convcolonly", collider=build_convex_box_collider((5.1, 0.32, 19.6), y0=fl_deck_y - 0.16)),
    ]))

    # --------------------------------------------------------------------------
    # 2. `voth_chitin_bireme` — Almua warship: dark iridescent chitin-sheathed hull, 7 carapace segments, twin oar-banks, bronze ram
    # --------------------------------------------------------------------------
    cb_hull = MultiMatMeshBuilder("voth_chitin_bireme_hull", mats)
    cb_deck_y = _add_tapered_hull_shell(cb_hull, "voth_almua_chitin", "voth_deck_planks", "voth_naval_bronze",
                                        length=18.4, beam=4.2, depth=1.55, sheer_bow=0.95, sheer_stern=1.35, transom_frac=0.18)
    # Cast naval-bronze Almua trident-beak ram + insectoid chitin prow w/ blue compound-eye domes & hooked mandibles (`71-rs-voth-chitin.js`)
    cb_hull.add_crystal_prism("voth_naval_bronze", (0.0, 0.62, 8.85), (0.0, -0.04, 1.0), 0.44, 1.95, n_sides=5)
    cb_hull.add_sphere("voth_almua_chitin", 0.78, center=(0.0, cb_deck_y + 0.55, 8.55), scale_xyz=(1.05, 0.82, 1.28))
    for sx in (-1.0, 1.0):
        cb_hull.add_sphere("voth_ocellus_blue", 0.32, center=(sx * 0.58, cb_deck_y + 0.72, 8.85))
        cb_hull.add_polyline_taper("voth_chitin_rib", [
            (sx * 0.44, cb_deck_y + 0.28, 8.85), (sx * 0.82, cb_deck_y + 0.18, 9.75), (sx * 0.18, cb_deck_y + 0.24, 10.45)
        ], 0.14, 0.03, n_seg=8)
        cb_hull.add_polyline_taper("voth_chitin_rib", [
            (sx * 0.34, cb_deck_y + 0.92, 8.75), (sx * 0.68, cb_deck_y + 1.85, 9.45), (sx * 0.96, cb_deck_y + 2.35, 10.15)
        ], 0.045, 0.015, n_seg=6)
    # Curled scorpion-sting chitin stern post
    cb_hull.add_polyline_taper("voth_almua_chitin", [
        (0.0, cb_deck_y + 0.3, -8.8), (0.0, cb_deck_y + 1.4, -9.6), (0.0, cb_deck_y + 2.6, -9.3), (0.0, cb_deck_y + 2.8, -8.5)
    ], 0.34, 0.05, n_seg=10)
    # 7 overlapping arched beetle-carapace deck segments (`71-rs-voth-chitin.js` L17-19)
    for seg_i in range(7):
        z_s = -5.6 + seg_i * 1.85
        arch_r = 1.62 + 0.22 * math.sin(math.pi * (seg_i + 0.5) / 7.0)
        cb_hull.add_lathe("voth_almua_chitin" if seg_i % 2 == 0 else "voth_chitin_rib",
                          [(arch_r, -0.98), (arch_r * 1.06, 0.98)],
                          n_seg=12, axis="z", theta0=-0.42 * math.pi, theta1=0.42 * math.pi,
                          offset=(0.0, cb_deck_y + 0.28, z_s))
    # Fore & aft bone-chitin masts
    cb_hull.add_cylinder("voth_chitin_rib", 0.13, 0.08, 7.6, n_seg=10, center=(0.0, cb_deck_y + 4.2, 1.6))
    cb_hull.add_cylinder("voth_chitin_rib", 0.11, 0.07, 5.8, n_seg=10, center=(0.0, cb_deck_y + 3.4, -4.6))

    cb_fan_sail = MultiMatMeshBuilder("cb_fan_sail", mats)
    _add_billowed_sail(cb_fan_sail, "voth_royal_purple_sail", 4.4, 3.8, 0.48, center=(0.08, 0.0, 0.0), top_taper=0.72, fore_aft=True)
    for rib_k in range(5):
        ang_r = -0.55 + rib_k * 0.275
        cb_fan_sail.add_tube_between("voth_chitin_rib", (0.06, -1.85, 0.0),
                                     (0.14, 1.85 * math.cos(ang_r * 0.5), math.sin(ang_r) * 2.3), 0.042, 0.022, n_seg=6)

    cb_children: List[SceneNodeSpec] = [
        SceneNodeSpec("Pivot_LateenYard", visual=cb_fan_sail, translation=(0.0, cb_deck_y + 5.2, 1.65)),
        SceneNodeSpec("Socket_OarBench", translation=(0.92, cb_deck_y + 0.42, 0.0)),
    ]
    # Twin banks of oars (`Pivot_Oar_0`..`Pivot_Oar_7`) + per-bench `Socket_OarBench_0..7`
    oar_idx = 0
    for bank_i, (oy, oz_list, olen) in enumerate(((cb_deck_y + 0.15, (-2.8, 1.2), 3.2), (cb_deck_y + 0.52, (-1.0, 3.0), 3.6))):
        for oz in oz_list:
            for sx, sfx in ((1.0, "_l"), (-1.0, "_r")):
                mb_o = MultiMatMeshBuilder(f"cb_oar_{oar_idx}", mats)
                mb_o.add_tube_between("voth_tarred_timber", (0.0, 0.0, 0.0), (sx * olen, -0.95 - 0.18 * bank_i, -0.35), 0.036, 0.026, n_seg=7)
                mb_o.add_box("voth_naval_bronze", (0.52, 0.035, 0.18), center=(sx * (olen + 0.18), -1.04 - 0.18 * bank_i, -0.38), rot=rot_z(-sx * 0.34))
                cb_children.append(SceneNodeSpec(f"Pivot_Oar_{oar_idx}", visual=mb_o, translation=(sx * 1.92, oy, oz)))
                cb_children.append(SceneNodeSpec(f"Socket_OarBench_{oar_idx}", translation=(sx * 1.12, oy + 0.22, oz)))
                oar_idx += 1
    cb_children.append(SceneNodeSpec("voth_bireme_deck-convcolonly", collider=build_convex_box_collider((3.8, 0.30, 16.8), y0=cb_deck_y - 0.12)))
    roots.append(SceneNodeSpec("voth_chitin_bireme", visual=cb_hull, children=cb_children))

    # --------------------------------------------------------------------------
    # 3. `voth_shim_barge` — Broad-beamed Lake of Shim & klir Rivrh bulk dye/grain barge (17.6 m x 5.4 m)
    # --------------------------------------------------------------------------
    sb_hull = MultiMatMeshBuilder("voth_shim_barge_hull", mats)
    sb_deck_y = _add_tapered_hull_shell(sb_hull, "voth_tarred_timber", "voth_deck_planks", "voth_carved_mahogany",
                                        length=17.6, beam=5.4, depth=1.35, sheer_bow=0.45, sheer_stern=0.42, transom_frac=0.82)
    # Aft bargemaster deckhouse + forward storehouse (`85-rs-voth-barge.js`)
    sb_hull.add_box("voth_carved_mahogany", (3.6, 1.85, 3.8), center=(0.0, sb_deck_y + 0.95, -5.8))
    sb_hull.add_lathe("voth_crimson_tile", [(2.15, 0.0), (0.85, 0.55), (0.0, 0.62)],
                      n_seg=4, smooth_radial=False, rot=rot_y(math.pi * 0.25), offset=(0.0, sb_deck_y + 1.90, -5.8))
    sb_hull.add_box("voth_carved_mahogany", (2.8, 1.35, 2.6), center=(0.0, sb_deck_y + 0.70, 6.2))
    # Derrick cargo mast + boom + Vothic barge pennant
    sb_hull.add_cylinder("voth_tarred_timber", 0.14, 0.10, 5.4, n_seg=10, center=(0.0, sb_deck_y + 2.7, -1.2))
    sb_hull.add_tube_between("voth_tarred_timber", (0.0, sb_deck_y + 0.9, -1.2), (1.1, sb_deck_y + 3.6, 2.8), 0.08, 0.06, n_seg=8)
    sb_hull.add_tube_between("voth_hemp_cordage", (0.0, sb_deck_y + 5.2, -1.2), (1.1, sb_deck_y + 3.6, 2.8), 0.024, 0.020, n_seg=6)
    _add_billowed_sail(sb_hull, "voth_royal_purple_sail", 1.35, 0.62, 0.08, center=(0.0, sb_deck_y + 5.1, -1.9), top_taper=0.65, fore_aft=True)

    # `Slot_Cargo_BlitritDyeVats` — Timber deck-cradles holding giant Blitrit purple dye vats!
    sb_vats = MultiMatMeshBuilder("sb_dye_vats", mats)
    for vx in (-1.25, 1.25):
        for vz in (-1.8, 0.8, 3.2):
            sb_vats.add_box("voth_carved_mahogany", (1.28, 0.22, 1.28), center=(vx, 0.14, vz))
            sb_vats.add_cylinder("voth_tarred_timber", 0.56, 0.62, 0.96, n_seg=14, center=(vx, 0.62, vz))
            sb_vats.add_cylinder("voth_blitrit_silk", 0.57, 0.57, 0.08, n_seg=14, center=(vx, 1.08, vz))
            sb_vats.add_torus("voth_naval_bronze", 0.60, 0.03, axis="y", offset=(vx, 0.82, vz))

    # `Slot_Cargo_ShimGrainSacks` — Alternate bulk grain sack stack
    sb_grain = MultiMatMeshBuilder("sb_grain_sacks", mats)
    for gx in (-1.05, 0.0, 1.05):
        for gz in (-1.6, 0.6, 2.8):
            sb_grain.add_sphere("voth_hemp_cordage", 0.52, center=(gx, 0.34, gz), scale_xyz=(1.05, 0.62, 1.35))

    sb_sweep = MultiMatMeshBuilder("sb_sweep", mats)
    sb_sweep.add_tube_between("voth_tarred_timber", (0.0, 0.18, 0.0), (0.0, -0.78, -3.4), 0.055, 0.038, n_seg=8)
    sb_sweep.add_box("voth_carved_mahogany", (0.08, 0.42, 1.15), center=(0.0, -0.86, -3.75))

    roots.append(SceneNodeSpec("voth_shim_barge", visual=sb_hull, children=[
        SceneNodeSpec("Pivot_SteeringSweep", visual=sb_sweep, translation=(0.0, sb_deck_y + 0.55, -8.55)),
        SceneNodeSpec("Slot_Cargo_BlitritDyeVats", visual=sb_vats, translation=(0.0, sb_deck_y + 0.08, 0.0)),
        SceneNodeSpec("Slot_Cargo_ShimGrainSacks", visual=sb_grain, translation=(0.0, sb_deck_y + 0.08, 0.0)),
        SceneNodeSpec("voth_shim_barge_deck-convcolonly", collider=build_convex_box_collider((5.0, 0.28, 16.8), y0=sb_deck_y - 0.14)),
    ]))

    # --------------------------------------------------------------------------
    # 4. `voth_bay_dhow` — Fast Ring Sea lateen spice dhow (14.4 m x 3.8 m, `87-rs-voth-dhow.js`)
    # --------------------------------------------------------------------------
    dh_hull = MultiMatMeshBuilder("voth_bay_dhow_hull", mats)
    dh_deck_y = _add_tapered_hull_shell(dh_hull, "voth_carved_mahogany", "voth_deck_planks", "voth_tarred_timber",
                                        length=14.4, beam=3.8, depth=1.35, sheer_bow=1.05, sheer_stern=0.75, transom_frac=0.28)
    # Forward-raked mast (`rk = 0.24 rad`) + coamed hold bin aft + bow cordage coils
    dh_hull.add_cylinder("voth_tarred_timber", 0.12, 0.08, 8.2, n_seg=10, center=(0.0, dh_deck_y + 4.0, 1.8), rot=rot_x(0.22))
    dh_hull.add_box("voth_carved_mahogany", (1.95, 0.58, 3.6), center=(0.0, dh_deck_y + 0.34, -2.4))
    for cz in (4.4, 5.1):
        dh_hull.add_torus("voth_hemp_cordage", 0.34, 0.09, axis="y", offset=(0.45, dh_deck_y + 0.22, cz))

    dh_lateen = MultiMatMeshBuilder("dh_lateen", mats)
    dh_lateen.add_tube_between("voth_tarred_timber", (0.0, -2.1, -3.6), (0.0, 2.5, 3.4), 0.068, 0.045, n_seg=8)
    _add_billowed_sail(dh_lateen, "voth_dhow_sail_banner", 5.8, 4.2, 0.48, center=(0.12, -0.25, -0.10), top_taper=0.38, fore_aft=True)

    dh_rudder = MultiMatMeshBuilder("dh_rudder", mats)
    dh_rudder.add_box("voth_tarred_timber", (0.10, 1.38, 0.62), center=(0.0, -0.45, -0.28))
    dh_rudder.add_tube_between("voth_carved_mahogany", (0.0, 0.28, 0.0), (0.0, 0.42, 1.15), 0.035, 0.028, n_seg=7)

    dh_cargo = MultiMatMeshBuilder("dh_spice_bales", mats)
    for sx in (-0.48, 0.48):
        for sz in (-3.2, -1.8):
            dh_cargo.add_box("voth_blitrit_silk", (0.68, 0.52, 0.82), center=(sx, 0.48, sz))
            dh_cargo.add_box("voth_tzun_gilt", (0.70, 0.08, 0.22), center=(sx, 0.50, sz))

    roots.append(SceneNodeSpec("voth_bay_dhow", visual=dh_hull, children=[
        SceneNodeSpec("Pivot_LateenYard", visual=dh_lateen, translation=(0.0, dh_deck_y + 5.2, 2.1)),
        SceneNodeSpec("Pivot_Rudder", visual=dh_rudder, translation=(0.0, 1.15, -7.15)),
        SceneNodeSpec("Slot_Cargo_SpiceBales", visual=dh_cargo, translation=(0.0, dh_deck_y + 0.12, 0.0)),
        SceneNodeSpec("voth_dhow_deck-convcolonly", collider=build_convex_box_collider((3.4, 0.26, 13.2), y0=dh_deck_y - 0.12)),
    ]))

    # --------------------------------------------------------------------------
    # 5. `voth_narrows_ferry` — Flat-decked Bay/Drum river cable-and-sweep ferry (14.8 m x 5.6 m, `83-rs-voth-ferry.js`)
    # --------------------------------------------------------------------------
    fe_hull = MultiMatMeshBuilder("voth_narrows_ferry_hull", mats)
    fe_deck_y = _add_tapered_hull_shell(fe_hull, "voth_tarred_timber", "voth_deck_planks", "voth_carved_mahogany",
                                        length=14.8, beam=5.6, depth=1.15, sheer_bow=0.32, sheer_stern=0.32, transom_frac=0.92)
    # Bow & stern boarding ramps + port-side iron/bronze river-cable fairlead rollers!
    for sz_sgn in (-1.0, 1.0):
        fe_hull.add_box("voth_deck_planks", (3.6, 0.14, 1.25), center=(0.0, fe_deck_y + 0.18, sz_sgn * 7.75), rot=rot_x(-sz_sgn * 0.16))
    for rz in (-4.8, 0.0, 4.8):
        fe_hull.add_box("voth_naval_bronze", (0.28, 0.62, 0.34), center=(-2.68, fe_deck_y + 0.42, rz))
        fe_hull.add_cylinder("voth_tzun_gilt", 0.11, 0.11, 0.26, axis="z", center=(-2.74, fe_deck_y + 0.62, rz))
    # Aft passenger cabin under Blitrit purple gable canopy + forward benches + auxiliary mast
    fe_hull.add_box("voth_cream_canopy", (3.8, 1.85, 3.6), center=(0.45, fe_deck_y + 0.96, -3.4))
    fe_hull.add_lathe("voth_blitrit_silk", [(2.25, 0.0), (0.65, 0.56), (0.0, 0.62)],
                      n_seg=4, smooth_radial=False, rot=rot_y(math.pi * 0.25), offset=(0.45, fe_deck_y + 1.90, -3.4))
    for bz in (0.8, 2.8):
        fe_hull.add_box("voth_carved_mahogany", (3.6, 0.44, 0.46), center=(0.35, fe_deck_y + 0.28, bz))
    fe_hull.add_cylinder("voth_tarred_timber", 0.11, 0.08, 6.2, n_seg=10, center=(0.0, fe_deck_y + 3.1, 2.2))

    fe_yard = MultiMatMeshBuilder("fe_yard", mats)
    fe_yard.add_cylinder("voth_tarred_timber", 0.06, 0.05, 3.8, axis="x", center=(0.0, 1.55, 0.0))
    _add_billowed_sail(fe_yard, "voth_dhow_sail_banner", 3.5, 3.1, 0.36, center=(0.0, 0.0, 0.12), top_taper=0.92)

    fe_sweep = MultiMatMeshBuilder("fe_sweep_r", mats)
    fe_sweep.add_tube_between("voth_tarred_timber", (0.0, 0.15, 0.0), (1.35, -0.72, -2.65), 0.048, 0.034, n_seg=8)
    fe_sweep.add_box("voth_carved_mahogany", (0.10, 0.34, 0.92), center=(1.48, -0.80, -2.92))

    fe_cargo = MultiMatMeshBuilder("fe_cargo", mats)
    fe_cargo.add_box("voth_carved_mahogany", (0.82, 0.56, 0.68), center=(-1.25, 0.28, 4.4))
    fe_cargo.add_cylinder("voth_tarred_timber", 0.36, 0.38, 0.78, n_seg=12, center=(1.35, 0.39, 4.4))

    roots.append(SceneNodeSpec("voth_narrows_ferry", visual=fe_hull, children=[
        SceneNodeSpec("Pivot_YardSail", visual=fe_yard, translation=(0.0, fe_deck_y + 4.1, 2.25)),
        SceneNodeSpec("Pivot_SweepOar_R", visual=fe_sweep, translation=(2.45, fe_deck_y + 0.55, -6.4)),
        SceneNodeSpec("Slot_Cargo_FerryLoad", visual=fe_cargo, translation=(0.0, fe_deck_y + 0.08, 0.0)),
        SceneNodeSpec("voth_ferry_deck-convcolonly", collider=build_convex_box_collider((5.2, 0.26, 14.4), y0=fe_deck_y - 0.12)),
    ]))

    # --------------------------------------------------------------------------
    # 6. `voth_canton_gondola` — Sleek upturned-prow Voth city canal water-taxi w/ purple silk baldachin (11.6 m x 2.1 m)
    # --------------------------------------------------------------------------
    go_hull = MultiMatMeshBuilder("voth_canton_gondola_hull", mats)
    go_deck_y = _add_tapered_hull_shell(go_hull, "voth_lacquer_hull", "voth_deck_planks", "voth_tzun_gilt",
                                        length=11.2, beam=2.15, depth=0.72, sheer_bow=0.98, sheer_stern=0.68, transom_frac=0.06)
    # High upturned Vothic swan-curl prow & gilt ferro blade (`84-rs-voth-taxi.js`)
    go_hull.add_polyline_taper("voth_lacquer_hull", [
        (0.0, go_deck_y + 0.55, 5.25), (0.0, go_deck_y + 1.45, 5.95), (0.0, go_deck_y + 2.05, 5.65)
    ], 0.12, 0.045, n_seg=8)
    go_hull.add_box("voth_tzun_gilt", (0.04, 0.62, 0.38), center=(0.0, go_deck_y + 1.95, 5.82), rot=rot_x(-0.22))
    # 6-post Blitrit purple silk baldachin canopy w/ gold tassels & Vothic frieze + cushioned passenger thwarts
    can_y = go_deck_y + 1.88
    for pz in (-2.4, 0.0, 2.4):
        for sx in (-0.82, 0.82):
            go_hull.add_cylinder("voth_carved_mahogany", 0.036, 0.032, 1.72, n_seg=8, center=(sx, go_deck_y + 0.98, pz))
            go_hull.add_sphere("voth_tzun_gilt", 0.055, center=(sx, can_y + 0.04, pz))
    go_hull.add_box("voth_blitrit_silk", (1.84, 0.12, 5.35), center=(0.0, can_y, 0.0))
    go_hull.add_box("voth_tzun_gilt", (0.52, 0.14, 5.38), center=(0.0, can_y + 0.02, 0.0))
    for sx in (-0.92, 0.92):
        _add_billowed_sail(go_hull, "voth_royal_purple_sail", 5.2, 0.34, 0.03 * (1.0 if sx > 0 else -1.0),
                           center=(sx, can_y - 0.20, 0.0), fore_aft=True)
    for bz in (-1.6, -0.2, 1.2):
        go_hull.add_box("voth_carved_mahogany", (1.42, 0.28, 0.42), center=(0.0, go_deck_y + 0.22, bz))
        go_hull.add_box("voth_blitrit_silk", (1.36, 0.09, 0.38), center=(0.0, go_deck_y + 0.39, bz))
    go_hull.add_torus("voth_cream_canopy", 0.24, 0.055, axis="x", offset=(0.72, go_deck_y + 0.55, 3.6))

    go_sweep = MultiMatMeshBuilder("go_sweep_r", mats)
    go_sweep.add_tube_between("voth_carved_mahogany", (0.0, 0.22, 0.0), (0.85, -0.68, -2.15), 0.034, 0.024, n_seg=8)
    go_sweep.add_box("voth_tzun_gilt", (0.06, 0.24, 0.68), center=(0.94, -0.76, -2.35))

    roots.append(SceneNodeSpec("voth_canton_gondola", visual=go_hull, children=[
        SceneNodeSpec("Pivot_SweepOar_R", visual=go_sweep, translation=(0.55, go_deck_y + 0.85, -3.95)),
        SceneNodeSpec("voth_gondola_deck-convcolonly", collider=build_convex_box_collider((1.95, 0.24, 9.8), y0=go_deck_y - 0.10)),
    ]))

    # --------------------------------------------------------------------------
    # 7. `voth_court_palanquin` — Carved gilded-wood & Blitrit purple curtains w/ `BearerGrip_FL/FR/BL/BR` (`min_y == 0.0000`!)
    # --------------------------------------------------------------------------
    pq_mb = MultiMatMeshBuilder("voth_court_palanquin_body", mats)
    # 4 carved gilt-bronze lion-claw resting feet at exact `min_y = 0.0000`!
    for sx in (-0.54, 0.54):
        for sz in (-0.82, 0.82):
            pq_mb.add_cylinder("voth_tzun_gilt", 0.075, 0.055, 0.18, n_seg=10, center=(sx, 0.09, sz))
    # Carved mahogany & gilt litter chassis (`y = 0.18 .. 0.34`) + twin long carrying poles (`z = -2.15 .. +2.15`, `y = 0.88`)
    pq_mb.add_box("voth_carved_mahogany", (1.22, 0.16, 1.84), center=(0.0, 0.26, 0.0))
    pq_mb.add_box("voth_tzun_gilt", (1.26, 0.06, 1.88), center=(0.0, 0.35, 0.0))
    pq_mb.add_box("voth_blitrit_silk", (0.98, 0.14, 0.72), center=(0.0, 0.44, -0.22))
    for sx in (-0.64, 0.64):
        pq_mb.add_cylinder("voth_carved_mahogany", 0.042, 0.042, 4.30, n_seg=10, axis="z", center=(sx, 0.88, 0.0))
        for p_end in (-2.12, 2.12):
            pq_mb.add_sphere("voth_tzun_gilt", 0.058, center=(sx, 0.88, p_end))
        for sz in (-0.80, 0.80):
            pq_mb.add_cylinder("voth_carved_mahogany", 0.045, 0.038, 1.48, n_seg=10, center=(sx * 0.86, 1.08, sz))
            pq_mb.add_box("voth_tzun_gilt", (0.12, 0.16, 0.12), center=(sx * 0.86, 0.88, sz))
    # Gilded dome canopy + lotus finial + Blitrit purple silk curtains w/ Vothic epigraphy & ash-white diamond
    pq_mb.add_box("voth_carved_mahogany", (1.30, 0.12, 1.92), center=(0.0, 1.84, 0.0))
    pq_mb.add_lathe("voth_blitrit_silk", [(0.82, 0.0), (0.62, 0.26), (0.22, 0.44), (0.0, 0.48)],
                    n_seg=4, smooth_radial=False, rot=rot_y(math.pi * 0.25), offset=(0.0, 1.90, 0.0))
    pq_mb.add_lathe("voth_tzun_gilt", [(0.08, 0.0), (0.12, 0.10), (0.04, 0.24), (0.0, 0.34)],
                    n_seg=12, offset=(0.0, 2.36, 0.0))
    # Side & rear draped Blitrit purple silk curtains w/ Vothic script
    for sx in (-0.56, 0.56):
        pq_mb.add_quad_panel("voth_royal_purple_sail", 1.56, 1.32, center=(sx, 1.12, 0.0),
                             rot=rot_y(math.pi * 0.5 if sx > 0 else -math.pi * 0.5), double_sided=True)
    pq_mb.add_quad_panel("voth_royal_purple_sail", 1.06, 1.32, center=(0.0, 1.12, -0.82),
                         rot=rot_y(math.pi), double_sided=True)

    roots.append(SceneNodeSpec("voth_court_palanquin", visual=pq_mb, children=[
        SceneNodeSpec("Socket_Rider",  translation=( 0.00, 0.50, -0.10)),
        SceneNodeSpec("BearerGrip_FL", translation=( 0.64, 0.88,  1.88)),
        SceneNodeSpec("BearerGrip_FR", translation=(-0.64, 0.88,  1.88)),
        SceneNodeSpec("BearerGrip_BL", translation=( 0.64, 0.88, -1.88)),
        SceneNodeSpec("BearerGrip_BR", translation=(-0.64, 0.88, -1.88)),
        SceneNodeSpec("voth_palanquin-convcolonly", collider=build_convex_box_collider((1.30, 1.90, 1.92), y0=0.0)),
    ]))

    OUT_FLEET_GLB.parent.mkdir(parents=True, exist_ok=True)
    tris, nbytes, stats = export_pbr_setpieces_glb(
        OUT_FLEET_GLB, "VothFleetAndBarges", roots, mats,
        "godot/tools/build_voth_fauna_and_fleet.py#fleet",
    )
    assert_glb_100pct_pbr(OUT_FLEET_GLB)
    for rname, rtris, bmin, bmax in stats:
        sp = bmax - bmin
        if rname == "voth_court_palanquin":
            assert abs(float(bmin[1])) <= 1e-4, f"voth_court_palanquin min_y={bmin[1]} != 0.0000!"
        print(f"  [VESSEL] {rname:<28} | {rtris:6d} tris | {sp[0]:.2f}x{sp[2]:.2f}x{sp[1]:.2f} m | min_y={bmin[1]:+.4f}")
    print(f"  [OK] Exported {OUT_FLEET_GLB.name} ({nbytes / (1024.0 * 1024.0):.2f} MiB, {tris} total tris)")


def main() -> None:
    build_all_voth_fauna()
    build_all_voth_fleet_and_palanquin()


if __name__ == "__main__":
    main()
