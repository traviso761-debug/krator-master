#!/usr/bin/env python3
"""Godot-Native 1K PBR Captives, Gladiators, Manhunters & Rebel Maroons Wardrobe Builder
(`godot/tools/godot_native_garments/captives_and_arena_native.py`).

Upgrades `"captives_and_arena"` to 100% Godot-Native v2 1K PBR + `UV2`-beveled quality (`14` symmetric M+F tiers =
`84` `mpfb_male` `cap_m_*` + `84` `mpfb_female` `cap_f_*` = `168` `.glb` + `.gshapes.bin` pieces):

  - **10 Quality-Upgraded Legacy Tiers**:
      1.  `blitrit_plantation_thrall` (`0.150000`) — Coarse sackcloth, *Blïtrit* purple dye-stained wraps, forged iron neck-ring w/ stamped Vothic diamond (`vth_blitrit_harvest_sickle`)
      2.  `nazar_salvage_chaingang`   (`0.130000`) — `Ruins of Nazar` thrall in patched Ancient polymer canvas & iron wrist-shackles (`msh_arena_lead_sling`)
      3.  `solstice_altar_captive`    (`0.065000`) — Ceremonial white Sunboll-cotton sacrifice tunic w/ crimson/gold marigold cord & chalked chest mark
      4.  `galley_oar_thrall`         (`0.100000`) — Salt-bleached loin-kilt, heavy bronze rowing manacles & leather oar-pad (`vth_chitin_bireme_sweep_oar`)
      5.  `span_bone_myrmillo`        (`0.075000`) — Sculpted crested arena helm, articulated *manica* arm-guard, calcined bone-paste greaves (`msh_arena_span_bone_gladius` + `msh_izani_legion_scutum`)
      6.  `drum_cauldron_pitfighter`  (`0.075000`) — `Drum` `"The Cauldron"` `92x80m` gladiator: *Scrap-Vothic* tyre-and-barrel pauldron, iron cage-helm w/ dripping ash-white diamond (`msh_voth_drum_rail_sword` + `msh_voth_drum_door_shield`)
      7.  `arena_retiarius_netter`    (`0.065000`) — Sculpted high bronze *galerus* shoulder-shield, quilted *subligaculum* & ankle wraps (`msh_arena_retiarius_trident` + `cap_retiarius_weighted_castnet`)
      8.  `arena_champion`            (`0.040000`) — Gilded bronze laurel-visor helm, embossed muscle-cuirass & crimson trophy pteruges (`iziz_ornate_sword` + `msh_centurion_shield`)
      9.  `slave_catcher`             (`0.065000`) — Heavy oiled duster, studded brigandine & wide-brim tracker hat (`msh_slave_catcher_man_catcher`)
      10. `licensed_bounty_hunter`    (`0.055000`) — Reinforced leather warrant-coat, brass Vothic warrant-badge & bandolier (`msh_bounty_revolving_pepperbox_carbine`)
  - **3 Net-New Lore-Gap M+F Tiers** (13 positive crowd shares sum to exact `1.000000`):
      11. `wingman_arcology_thrall`     (`0.080000`) — `Wing` `416 km²` steel-cutting & river-barge thrall: scorched leather welder's apron, eye-slit slag visor, iron collar (`cap_wingman_quarry_wedge_hammer`)
      12. `voth_chitin_galley_overseer` (`0.050000`) — Naval deck-taskmaster in murex-trimmed leather cuirass & whistle-gorget (`vth_azoth_braided_slave_whip`)
      13. `azoth_runaway_maroon`        (`0.050000`) — Escaped plantation rebel bound for `Tallwalls`: snapped iron collar, chiselled-out Vothic diamond breastplate, forest camouflage cloak (`msh_voth_azoth_macahuitl_greatsword`)
  - **1 Named Rebel Boss (`share = 0.0` strictly last)**:
      14. `boss_iron_collar_bf03`       (`0.000000`) — *Nazar Chain-Breakers* (`BF-03`) warlord: forged broken-chain crown & inverted Vothic diamond steel cuirass (`msh_voth_drum_rivet_flail_maul` + `msh_voth_drum_tower_panel_shield`)

Strict File Ownership:
  - Writes ONLY `godot/data/characters/pieces/{mpfb_male,mpfb_female}/cap_{m,f}_*.{glb,gshapes.bin}`
    and `godot/tools/godot_native_garments/out/captives_and_arena_manifest.json`.
  - Touches ZERO files in `core/charactermodels/*`, `comments.json`, or shared overlay JSONs.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from contextlib import contextmanager
import copy
from decimal import Decimal
import gc
import io
import json
import math
import struct
import sys
import tempfile
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageDraw
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(GODOT_DIR / "tools"), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

from _vothic_script_svg import draw_vothic_line_pil  # noqa: E402
import arms2  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments.core import (  # noqa: E402
    Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame,
    surface_out, chest_front, frame,
)
from garments.paint import P, B, PN, C, COTTON  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, stand_collar, collar_disc, band, cape  # noqa: E402
from garments.types.armor import (  # noqa: E402
    cuirass_plate, articulated_pauldron, sculpted_vambraces, sculpted_greaves, hinged_tassets,
)
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves  # noqa: E402
from garments.types.footwear import boots, sandal  # noqa: E402
from garments.types.headgear import head_landmarks_exact, head_rings, conical_hat, brim, crown_band, horn  # noqa: E402
from garments.types.accoutrements import blob, tube, rosette  # noqa: E402

CULTURE_ID = "captives_and_arena"
BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)

FULL_HEAD_HIDE_PARTS = [
    "Human.lips",
    "Human.ears",
    "Human.eyebrow001",
    "Human.eyebrow002",
    "Human.eyelashes01",
    "Human.eyelashes02",
    "Human.low-poly",
]


# ===========================================================================================================
# 1. PALETTE, ON-DISK PATTERNS & REDRAWN-33 VOTHIC SCRIPT / DIAMOND PBR SYNTHESIZERS
# ===========================================================================================================

CAP_HEX: Dict[str, str] = {
    "cap_blitrit":       "#5c1268",  # Shim Blïtrit purple-crimson blood-reed sap
    "cap_blitrit_hi":    "#84228e",  # Fresh crushed Blïtrit sap highlight
    "cap_murex_deep":    "#441058",  # Vothic naval murex-Blïtrit purple trim
    "cap_hemp":          "#b9ae94",  # Unbleached coarse slave sackcloth hemp
    "cap_sack_dark":     "#7d725b",  # Sweat-darkened sackcloth hemp
    "cap_poly_canvas":   "#596157",  # Reclaimed Nazar Ancient polymer canvas
    "cap_poly_patch":    "#747a6c",  # Patched utility canvas panel
    "cap_slag_ash":      "#8a8780",  # Nazar quarry concrete-slag dust
    "cap_fetter_iron":   "#33363b",  # Forged black-iron shackle metal
    "cap_raw_chisel":    "#d6dfe8",  # Freshly chiselled-out bright steel scar
    "cap_rust_chain":    "#8b4524",  # Corroded shackle chain rust
    "cap_altar_chalk":   "#ece8de",  # Ceremonial white Sunboll-cotton & chalk
    "cap_marigold":      "#eb941e",  # Sacrificial marigold garland gold-orange
    "cap_sacred_red":    "#a81d1d",  # Sacrificial heart-ochre crimson
    "cap_salt_linen":    "#dad6cb",  # Salt-bleached galley loin-kilt linen
    "cap_tar_canvas":    "#3b3630",  # Pitch-stained galley canvas & oar chafe
    "cap_span_bone":     "#dfd5bd",  # Calcined Span megafauna bone-paste
    "cap_span_copper":   "#b56738",  # Repoussé Mound-Arena copper-bronze
    "cap_cauldron_pit":  "#443d39",  # Drum Cauldron oil-scorched scrap steel
    "cap_barrel_rust":   "#64432c",  # Drum scrap oil-barrel steel (`msh_voth_drum_*` match)
    "cap_tyre_rubber":   "#1c1c20",  # Vulcanized Drum truck-tyre pauldron rubber
    "cap_ash_diamond":   "#eee8de",  # Dripping ash-white Cauldron Vothic diamond paint
    "cap_blood_leather": "#5e221e",  # Arena-cured oxblood leather
    "cap_champion_gold": "#e4b644",  # Gilded laurel-victor bronze-gold
    "cap_warrant_wax":   "#9e1e24",  # Chartered bounty-warrant sealing wax
    "cap_warrant_brass": "#cfa03c",  # Stamped Vothic warrant-badge brass
    "cap_duster_hide":   "#523b2a",  # Heavy oiled road-warden duster leather
    "cap_welder_scorch": "#382419",  # Wing arcology slag-scorched welder bullhide
    "cap_slag_ember":    "#cf6224",  # Molten steel-cutting slag spatter
    "cap_camo_moss":     "#3a4f2d",  # Tallwalls forest-canopy moss green
    "cap_camo_bark":     "#473929",  # Forest-floor bark & fern brown
    "cap_camo_fern":     "#5c703c",  # Sun-dappled canopy leaf olive
    "cap_visor_void":    "#121318",  # Deep dark eye-slit shadow
}

CAP_PATTERNS: Dict[str, str] = {
    "cap_pat_reed":      "voth/dres-plantation-reed",
    "cap_pat_blitrit":   "voth/blitrit-diamond-brocade",
    "cap_pat_damask":    "voth/damask-purple-gold",
    "cap_pat_ordinator": "voth/ordinator-emerald-frieze",
    "cap_pat_ship":      "bandits/shipbreaker-riveted-patchwork",
    "cap_pat_alkali":    "desert-bandits/stalker-alkali-patchwork",
    "cap_pat_grime":     "common/grime-streaks",
    "cap_pat_rawhide":   "common/rawhide",
    "cap_pat_court":     "court/brocade",
}


def lin_c(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def _render_vothic_mask_ltr(
    sh_h: int,
    W: int,
    text: str,
    u_center: float = 0.50,
    u_span: float = 0.28,
    v_lo: float = 0.24,
    v_hi: float = 0.76,
    invert_180: bool = False,
    flip_ltr: bool = True,
) -> Tuple[np.ndarray, np.ndarray]:
    """Rasterize canonical 33-letter Vothic script (`draw_vothic_line_pil`) into `(ink_01, mark_01)` masks.
    Flips horizontally (`flip_ltr=True`) for cylindrical `torso_tube`/`collar_disc` front `u ~ 0.50` so glyphs read
    strictly left-to-right; `invert_180=True` turns the Vothic inscription upside-down (`boss_iron_collar_bf03`!)."""
    bw = max(64, int(round(W * u_span)))
    bh = max(32, int(round(sh_h * (v_hi - v_lo))))
    im_col = Image.new("RGB", (bw, bh), (0, 0, 0))
    im_h = Image.new("L", (bw, bh), 0)
    dr = ImageDraw.Draw(im_col)
    hdr = ImageDraw.Draw(im_h)
    draw_vothic_line_pil(
        dr, hdr, text,
        box=(bw * 0.05, bh * 0.06, bw * 0.95, bh * 0.94),
        ink_rgb=(255, 40, 40),
        mark_rgb=(40, 255, 40),
        h_val=240,
    )
    if invert_180:
        im_col = im_col.transpose(Image.Transpose.ROTATE_180)
    if flip_ltr:
        im_col = im_col.transpose(Image.Transpose.FLIP_LEFT_RIGHT)

    arr = np.asarray(im_col, dtype=np.float32) / 255.0
    ink_sub = np.clip((arr[:, :, 0] - 0.20 * arr[:, :, 1]) / 0.85, 0.0, 1.0)
    mrk_sub = np.clip((arr[:, :, 1] - 0.20 * arr[:, :, 0]) / 0.85, 0.0, 1.0)

    ink_full = np.zeros((sh_h, W), dtype=np.float32)
    mrk_full = np.zeros((sh_h, W), dtype=np.float32)
    x0 = int(np.clip(round((u_center - 0.5 * u_span) * W), 0, max(0, W - bw)))
    y0 = int(np.clip(round(v_lo * sh_h), 0, max(0, sh_h - bh)))
    x1 = min(W, x0 + bw)
    y1 = min(sh_h, y0 + bh)
    ink_full[y0:y1, x0:x1] = ink_sub[:y1 - y0, :x1 - x0]
    mrk_full[y0:y1, x0:x1] = mrk_sub[:y1 - y0, :x1 - x0]
    return ink_full, mrk_full


def _vothic_crowned_diamond_mask(
    u: np.ndarray,
    v: np.ndarray,
    u_c: float = 0.50,
    v_c: float = 0.44,
    ru: float = 0.085,
    rv: float = 0.24,
    invert: bool = False,
) -> Tuple[np.ndarray, np.ndarray]:
    """Asymmetric Vothic Imperial Crowned Diamond (`◆` with upper solar-chevron finial so `invert=True` is unmistakably
    upside-down!). Returns `(outer_frame_mask, inner_core_mask)`."""
    du = np.abs(u - u_c) / max(ru, 1e-4)
    dv_signed = ((v_c - v) if invert else (v - v_c)) / max(rv, 1e-4)
    d_loz = du + np.abs(dv_signed)
    # Upper crown finial chevron at `dv_signed < -0.55` (flips to bottom point when `invert=True`!)
    finial = (np.abs(du - 0.28) < 0.11) & (dv_signed < -0.45) & (dv_signed > -1.08)
    frame_m = ((d_loz >= 0.68) & (d_loz <= 1.00)) | finial
    core_m = d_loz <= 0.42
    return frame_m, core_m


def pbr_vothic_stamped_metal(
    base_hex: str,
    stamp_hex: str,
    vothic_text: str,
    metallic: float = 0.91,
    roughness: float = 0.34,
    is_disc: bool = False,
) -> Callable[[int, int], Dict[str, Any]]:
    """Forged iron neck-ring / brass warrant-badge with cold-stamped Vothic diamond & `draw_vothic_line_pil` estate tally."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_base = lin_c(base_hex)
        c_stmp = lin_c(stamp_hex)
        hammer = 0.93 + 0.07 * np.sin(u * 84.0 + 1.5 * np.cos(v * 64.0))
        alb = c_base[None, None, :] * hammer[..., None]

        if is_disc:
            fr_m, cr_m = _vothic_crowned_diamond_mask(u, v, u_c=0.50, v_c=0.38, ru=0.20, rv=0.24, invert=False)
            ink_m, mrk_m = _render_vothic_mask_ltr(sh_h, W, vothic_text, u_center=0.50, u_span=0.64, v_lo=0.56, v_hi=0.90, flip_ltr=False)
        else:
            fr_m, cr_m = _vothic_crowned_diamond_mask(u, v, u_c=0.50, v_c=0.50, ru=0.042, rv=0.34, invert=False)
            ink_m, mrk_m = _render_vothic_mask_ltr(sh_h, W, vothic_text, u_center=0.39, u_span=0.14, v_lo=0.18, v_hi=0.82, flip_ltr=True)
            ink_r, mrk_r = _render_vothic_mask_ltr(sh_h, W, vothic_text, u_center=0.61, u_span=0.14, v_lo=0.18, v_hi=0.82, flip_ltr=True)
            ink_m = np.maximum(ink_m, ink_r)
            mrk_m = np.maximum(mrk_m, mrk_r)

        glyph = np.clip(ink_m + mrk_m + (fr_m | cr_m).astype(np.float32), 0.0, 1.0)
        alb = alb * (1.0 - 0.80 * glyph[..., None]) + c_stmp[None, None, :] * (0.80 * glyph[..., None])
        rgh = np.clip(roughness + 0.24 * glyph, 0.14, 0.92).astype(np.float32)
        met = np.clip(metallic - 0.12 * glyph, 0.0, 1.0).astype(np.float32)
        hgt = np.clip(0.68 - 0.42 * glyph + 0.06 * hammer, 0.0, 1.0).astype(np.float32)
        ao = np.clip(0.96 - 0.30 * glyph, 0.48, 1.0).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.4}
    return _fn


def pbr_blitrit_stained_sackcloth(wick_start: float = 0.42) -> Callable[[int, int], Dict[str, Any]]:
    """Coarse unbleached slave sackcloth (`voth/dres-plantation-reed`) wicked with glossy purple *Blïtrit* blood-reed dye."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_hemp = lin_c(CAP_HEX["cap_hemp"])
        c_purp = lin_c(CAP_HEX["cap_blitrit"])
        c_hi = lin_c(CAP_HEX["cap_blitrit_hi"])

        weave = 0.88 + 0.12 * np.sin(u * 130.0 * math.pi) * np.cos(v * 110.0 * math.pi)
        alb = c_hemp[None, None, :] * weave[..., None]
        pat = lib.lfs_load_pattern_pbr("voth/dres-plantation-reed", size=512)
        if pat is not None:
            palb = gnat._tile_sample_2d(pat["albedo_lin"], sh_h, W, 3.0, 2.0)
            alb = 0.68 * alb + 0.32 * palb

        splat = 0.11 * np.sin(u * 14.0 * math.pi + 0.8) + 0.07 * np.cos(u * 34.0 * math.pi)
        wick = np.clip((v - wick_start + splat) / max(1.0 - wick_start, 0.15), 0.0, 1.0)
        wick = wick * wick * (3.0 - 2.0 * wick)
        sap_c = c_hi[None, None, :] * (1.0 - 0.65 * wick[..., None]) + c_purp[None, None, :] * (0.65 * wick[..., None])
        alb = alb * (1.0 - 0.88 * wick[..., None]) + sap_c * (0.88 * wick[..., None])

        rgh = np.clip(0.89 - 0.48 * (wick ** 1.4), 0.30, 0.94).astype(np.float32)
        met = np.zeros((sh_h, W), dtype=np.float32)
        hgt = np.clip(0.46 + 0.22 * weave - 0.12 * wick, 0.0, 1.0).astype(np.float32)
        ao = np.clip(0.95 - 0.15 * wick, 0.65, 1.0).astype(np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}
    return _fn


def pbr_cauldron_ash_diamond_cage() -> Callable[[int, int], Dict[str, Any]]:
    """`Drum` `"The Cauldron"` scrap-iron cage-helm & armor painted with a dripping ash-white Vothic diamond (`u ~ 0.50`)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_iron = lin_c(CAP_HEX["cap_cauldron_pit"])
        c_rust = lin_c(CAP_HEX["cap_barrel_rust"])
        c_ash = lin_c(CAP_HEX["cap_ash_diamond"])

        grime = 0.5 + 0.5 * np.sin(u * 29.0 + 2.1 * np.cos(v * 23.0))
        alb = c_iron[None, None, :] * (1.0 - 0.35 * grime[..., None]) + c_rust[None, None, :] * (0.35 * grime[..., None])

        fr_m, cr_m = _vothic_crowned_diamond_mask(u, v, u_c=0.50, v_c=0.42, ru=0.14, rv=0.26, invert=False)
        # Vertical ash-paint drips streaking down from the diamond's lower edges!
        drip_cols = (np.abs(u - 0.50) < 0.12) & (np.sin(u * 190.0) > 0.52)
        drip_len = 0.58 + 0.28 * (0.5 + 0.5 * np.cos(u * 83.0))
        drips = drip_cols & (v > 0.42) & (v < drip_len)
        paint_m = (fr_m | cr_m | drips).astype(np.float32)

        alb = alb * (1.0 - 0.90 * paint_m[..., None]) + c_ash[None, None, :] * (0.90 * paint_m[..., None])
        rgh = np.where(paint_m > 0.4, 0.80, 0.36 + 0.16 * grime).astype(np.float32)
        met = np.where(paint_m > 0.4, 0.00, 0.88).astype(np.float32)
        hgt = np.clip(0.54 + 0.24 * paint_m - 0.10 * grime, 0.0, 1.0).astype(np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.93, np.float32), "normal_strength": 3.2}
    return _fn


def pbr_maroon_chiselled_vothic_cuirass() -> Callable[[int, int], Dict[str, Any]]:
    """`azoth_runaway_maroon`: Captured Vothic blued-steel breastplate whose imperial Vothic diamond & `"atzoth"` tally
    have been **violently chiselled through** with bright raw-steel cold-chisel gouges!"""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_blued = lin_c("#282934")
        c_gilt = lin_c("#c89838")
        c_purp = lin_c(CAP_HEX["cap_blitrit"])
        c_raw = lin_c(CAP_HEX["cap_raw_chisel"])

        hammer = 0.94 + 0.06 * np.sin(u * 76.0 + np.cos(v * 58.0))
        alb = c_blued[None, None, :] * hammer[..., None]

        # Remnant Vothic purple-gold collar/hem border + defaced imperial diamond & `"atzoth"` tally
        in_border = (v < 0.10) | (v > 0.88)
        fr_m, cr_m = _vothic_crowned_diamond_mask(u, v, u_c=0.50, v_c=0.44, ru=0.11, rv=0.25, invert=False)
        ink_m, mrk_m = _render_vothic_mask_ltr(sh_h, W, "atzoth", u_center=0.50, u_span=0.24, v_lo=0.64, v_hi=0.84, flip_ltr=True)
        old_gilt = np.clip((fr_m | cr_m).astype(np.float32) + ink_m + mrk_m, 0.0, 1.0)
        alb = np.where(in_border[..., None], c_purp[None, None, :], alb)
        alb = alb * (1.0 - 0.72 * old_gilt[..., None]) + c_gilt[None, None, :] * (0.72 * old_gilt[..., None])

        # Deep X-cross & parallel cold-chisel gouges cutting straight THROUGH the Vothic diamond & estate script!
        du = u - 0.50
        dv = v - 0.48
        in_chest_zone = (np.abs(du) < 0.13) & (v > 0.18) & (v < 0.84)
        slash_a = np.abs(du * 1.85 - dv * 0.62) < 0.018
        slash_b = np.abs(du * 1.85 + dv * 0.62) < 0.018
        chisel_strikes = (
            in_chest_zone
            & ((np.abs(((du * 18.0 + dv * 11.0) % 1.0) - 0.5) < 0.19) & (old_gilt > 0.15))
        )
        gouge = (in_chest_zone & (slash_a | slash_b)) | chisel_strikes
        gouge_f = gouge.astype(np.float32)

        alb = np.where(gouge[..., None], c_raw[None, None, :], alb)
        rgh = np.where(gouge, 0.18, np.where(in_border, 0.74, 0.36)).astype(np.float32)
        met = np.where(gouge, 0.97, np.where(in_border, 0.00, 0.90)).astype(np.float32)
        hgt = np.clip(0.66 + 0.14 * old_gilt - 0.52 * gouge_f, 0.0, 1.0).astype(np.float32)
        ao = np.clip(0.95 - 0.32 * gouge_f, 0.45, 1.0).astype(np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.8}
    return _fn


def pbr_bf03_inverted_vothic_cuirass() -> Callable[[int, int], Dict[str, Any]]:
    """`boss_iron_collar_bf03` (*Nazar Chain-Breakers*): Forged quarry-steel cuirass emblazoned with an **INVERTED**
    crowned Vothic diamond (`invert=True`) + upside-down `"nazar"` tally split by a broken-chain crimson/steel bar!"""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_steel = lin_c("#2d3138")
        c_bright = lin_c("#d8e0e8")
        c_red = lin_c("#a6201e")
        c_rust = lin_c(CAP_HEX["cap_rust_chain"])

        flute = 0.92 + 0.08 * np.cos(u * 48.0 * math.pi)
        alb = c_steel[None, None, :] * flute[..., None]

        # INVERTED Vothic crowned diamond (`invert=True` puts the solar crown chevron pointing DOWNWARD!)
        fr_inv, cr_inv = _vothic_crowned_diamond_mask(u, v, u_c=0.50, v_c=0.45, ru=0.12, rv=0.27, invert=True)
        ink_inv, mrk_inv = _render_vothic_mask_ltr(
            sh_h, W, "nazar", u_center=0.50, u_span=0.24, v_lo=0.16, v_hi=0.34, invert_180=True, flip_ltr=True
        )
        # Broken-chain link strike splitting horizontally across the inverted diamond (`v ~ 0.45`) with snapped center gap!
        chain_link = (
            (np.abs(v - 0.45) < 0.032)
            & (np.abs(u - 0.50) > 0.022)
            & (np.abs(u - 0.50) < 0.16)
        )
        inv_sigil = (fr_inv | cr_inv) | ((ink_inv + mrk_inv) > 0.30)
        alb = np.where(inv_sigil[..., None], c_red[None, None, :], alb)
        alb = np.where(chain_link[..., None], c_bright[None, None, :], alb)
        hem_rust = v > 0.90
        alb = np.where(hem_rust[..., None], c_rust[None, None, :], alb)

        rgh = np.where(chain_link, 0.20, np.where(inv_sigil, 0.58, 0.31)).astype(np.float32)
        met = np.where(chain_link, 0.96, np.where(inv_sigil, 0.15, 0.92)).astype(np.float32)
        hgt = np.where(chain_link, 0.88, np.where(inv_sigil, 0.74, 0.48 * flute)).astype(np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32), "normal_strength": 3.5}
    return _fn


def pbr_solstice_chalked_sunboll_tunic() -> Callable[[int, int], Dict[str, Any]]:
    """Ceremonial white Sunboll-cotton sacrifice tunic w/ chalked solar hand/sunburst chest mark & crimson/marigold hem."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_cotton = lin_c(CAP_HEX["cap_altar_chalk"])
        c_red = lin_c(CAP_HEX["cap_sacred_red"])
        c_gold = lin_c(CAP_HEX["cap_marigold"])

        muslin = 0.94 + 0.06 * np.sin(u * 160.0 * math.pi) * np.cos(v * 140.0 * math.pi)
        alb = c_cotton[None, None, :] * muslin[..., None]

        # Chalked & ochre-limned Solstice solar burst on chest (`u ~ 0.50, v ~ 0.36`)
        du = (u - 0.50) / 0.10
        dv = (v - 0.36) / 0.20
        rr = np.hypot(du, dv)
        th = np.arctan2(dv, du)
        sun_ring = (rr >= 0.42) & (rr <= 0.68)
        sun_rays = (rr > 0.68) & (rr < 1.15) & (np.cos(th * 12.0) > 0.55)
        sun_core = rr < 0.26
        hem_red = v > 0.86
        hem_gold = (v > 0.82) & (v <= 0.86)

        alb = np.where((sun_rays | hem_gold)[..., None], c_gold[None, None, :], alb)
        alb = np.where((sun_ring | sun_core | hem_red)[..., None], c_red[None, None, :], alb)
        rgh = np.where(sun_ring | sun_core, 0.88, 0.74).astype(np.float32)
        met = np.zeros((sh_h, W), dtype=np.float32)
        hgt = np.clip(0.50 + 0.18 * muslin + 0.16 * (sun_ring | sun_rays).astype(np.float32), 0.0, 1.0).astype(np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.96, np.float32), "normal_strength": 2.6}
    return _fn


def pbr_studded_duster_brigandine() -> Callable[[int, int], Dict[str, Any]]:
    """Single-wall heavy oiled tracker/warrant duster with brass-studded steel brigandine chest (`v < 0.44`) over oiled leather."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_hide = lin_c(CAP_HEX["cap_duster_hide"])
        c_steel = lin_c("#383c44")
        c_brass = lin_c(CAP_HEX["cap_warrant_brass"])

        upper = v < 0.44
        su = (u * 14.0) % 1.0
        sv = (v * 16.0) % 1.0
        stud = upper & (np.hypot(su - 0.5, sv - 0.5) < 0.16)
        splint = (~upper) & (su > 0.24) & (su < 0.44) & (v < 0.92)
        riv = splint & (np.abs(su - 0.34) < 0.06) & (np.abs(sv - 0.5) < 0.15)

        grain = 0.92 + 0.08 * np.sin(u * 90.0 + np.cos(v * 70.0))
        alb = c_hide[None, None, :] * grain[..., None]
        alb = np.where(splint[..., None], c_steel[None, None, :], alb)
        alb = np.where((stud | riv)[..., None], c_brass[None, None, :], alb)

        rgh = np.where(stud | riv, 0.24, np.where(splint, 0.32, np.where(upper, 0.46, 0.42))).astype(np.float32)
        met = np.where(stud | riv, 0.94, np.where(splint, 0.90, 0.00)).astype(np.float32)
        hgt = np.where(stud | riv, 0.90, np.where(splint, 0.68, 0.46 * grain)).astype(np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32), "normal_strength": 3.2}
    return _fn


def pbr_forest_camouflage_cloak() -> Callable[[int, int], Dict[str, Any]]:
    """`azoth_runaway_maroon` forest-foliage camouflage cloak bound for `Tallwalls` (mottled moss, fern, bark & Blïtrit hem)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_moss = lin_c(CAP_HEX["cap_camo_moss"])
        c_bark = lin_c(CAP_HEX["cap_camo_bark"])
        c_fern = lin_c(CAP_HEX["cap_camo_fern"])
        c_purp = lin_c(CAP_HEX["cap_blitrit"])

        n1 = np.sin(u * 19.0 + 1.4 * np.cos(v * 15.0)) + 0.6 * np.cos(u * 37.0 - v * 29.0)
        n2 = np.cos(u * 27.0 + v * 21.0)
        weave = 0.91 + 0.09 * np.sin(u * 130.0 * math.pi) * np.cos(v * 110.0 * math.pi)

        alb = c_moss[None, None, :] * weave[..., None]
        alb = np.where((n1 > 0.35)[..., None], c_fern[None, None, :] * weave[..., None], alb)
        alb = np.where((n2 < -0.35)[..., None], c_bark[None, None, :] * weave[..., None], alb)
        # Remnant torn plantation Blïtrit border at very bottom hem
        alb = np.where((v > 0.94)[..., None], c_purp[None, None, :], alb)
        rgh = np.full((sh_h, W), 0.86, dtype=np.float32)
        met = np.zeros((sh_h, W), dtype=np.float32)
        hgt = np.clip(0.48 + 0.22 * weave + 0.14 * (n1 > 0.35).astype(np.float32), 0.0, 1.0).astype(np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32), "normal_strength": 2.9}
    return _fn


# ===========================================================================================================
# 2. COMPILER HOOK & RIG / BONE-WEIGHT / 1K JPEG Q95 FINALIZER
# ===========================================================================================================

@contextmanager
def cap_compiler_hook():
    orig_synth = gnat.synthesize_godot_native_pbr_atlas
    orig_solid = gnat._auto_solidify_legacy_open_armor
    orig_slim = gnat.compact_and_slim_v2_glb

    def _wrapped_solid(parts, slot, culture):
        out_p, n_sol = orig_solid(parts, slot, culture)
        for src_p, dst_p in zip(parts, out_p):
            if hasattr(src_p, "custom_pbr_fn") and not hasattr(dst_p, "custom_pbr_fn"):
                dst_p.custom_pbr_fn = getattr(src_p, "custom_pbr_fn")
        return out_p, n_sol

    def _wrapped_synth(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
        alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta = orig_synth(
            parts, lens, share, base_albedo_lin, ao_3d_512=ao_3d_512, culture=culture
        )
        H = W = gnat.TEX_NATIVE
        ao_1k = np.repeat(np.repeat(orm_rgb[:, :, 0], 2, axis=0), 2, axis=1)
        rgh_1k = np.repeat(np.repeat(orm_rgb[:, :, 1], 2, axis=0), 2, axis=1)
        met_1k = np.repeat(np.repeat(orm_rgb[:, :, 2], 2, axis=0), 2, axis=1)
        nrm_xyz = nrm_rgb01 * 2.0 - 1.0
        nrm_xyz /= np.maximum(np.linalg.norm(nrm_xyz, axis=-1, keepdims=True), 1e-6)

        touched = False
        y0 = 0
        for k, p in enumerate(parts):
            sh_h = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
            if y0 + sh_h > H:
                sh_h = max(1, H - y0)
            fn = getattr(p, "custom_pbr_fn", None)
            if fn is not None:
                touched = True
                res = fn(sh_h, W)
                alb[y0:y0 + sh_h] = np.clip(res["albedo_lin"].astype(np.float32), 0.0, 1.0)
                rgh_1k[y0:y0 + sh_h] = np.clip(res["roughness"].astype(np.float32), 0.08, 0.96)
                met_1k[y0:y0 + sh_h] = np.clip(res["metallic"].astype(np.float32), 0.0, 1.0)
                ao_1k[y0:y0 + sh_h] = np.clip(ao_1k[y0:y0 + sh_h] * res["ao"].astype(np.float32), 0.25, 1.0)
                c_nrm = gnat._sobel_height_to_normal(res["height"].astype(np.float32), strength=float(res.get("normal_strength", 3.0)))
                nrm_xyz[y0:y0 + sh_h] = gnat._blend_rnm(nrm_xyz[y0:y0 + sh_h], c_nrm, 0.85)
            y0 = min(H - 1, y0 + sh_h)

        if touched:
            ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
            rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
            met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
            orm_rgb = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])
            nrm_rgb01 = np.clip(nrm_xyz * 0.5 + 0.5, 0.0, 1.0)
            mip_lo, mip_hi = gnat._compute_normal_mip_variance(nrm_xyz)
            meta["mip_var_lo"] = mip_lo
            meta["mip_var_hi"] = mip_hi

        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    def _wrapped_slim(glb_path: Path, recompress_bloated_jpegs: bool = False, slot: str = "") -> int:
        return orig_slim(glb_path, recompress_bloated_jpegs=False, slot=slot)

    gnat._auto_solidify_legacy_open_armor = _wrapped_solid
    gnat.synthesize_godot_native_pbr_atlas = _wrapped_synth
    gnat.compact_and_slim_v2_glb = _wrapped_slim
    try:
        yield
    finally:
        gnat._auto_solidify_legacy_open_armor = orig_solid
        gnat.synthesize_godot_native_pbr_atlas = orig_synth
        gnat.compact_and_slim_v2_glb = orig_slim


def _finalize_cap_glb(glb_path: Path, slot: str) -> None:
    """Enforce `0.0000` `Head`/`face_*` bone weights on all non-`head` slots AND encode `1024x1024` JPEG Q95 Albedo+Normal + `512x512` ORM."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    blobs: Dict[int, bytes] = {}
    changed = False

    if slot != "head" and j.get("skins"):
        skin = j["skins"][0]
        jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
        bad_prefixes = ("Head", "head", "face_", "eye", "jaw", "tongue", "teeth", "brow", "lid", "lip")
        bad_set = {idx for idx, nm in enumerate(jnames) if nm.startswith(bad_prefixes)}
        fallback_idx = jnames.index("Spine2") if "Spine2" in jnames else 0
        if bad_set:
            prim = j["meshes"][0]["primitives"][0]
            at = prim["attributes"]
            JJ = glbio.accessor(j, b, at["JOINTS_0"]).copy()
            w_acc = j["accessors"][at["WEIGHTS_0"]]
            WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()
            is_u8 = w_acc.get("componentType") == 5121
            WW = WW_raw.astype(np.float32) / (255.0 if is_u8 else 1.0)
            dirty_w = False
            for r_i in range(len(JJ)):
                if any(int(JJ[r_i, c_i]) in bad_set and WW[r_i, c_i] > 0.0 for c_i in range(4)):
                    dirty_w = True
                    add_fb = 0.0
                    for c_i in range(4):
                        if int(JJ[r_i, c_i]) in bad_set and WW[r_i, c_i] > 0.0:
                            add_fb += float(WW[r_i, c_i])
                            WW[r_i, c_i] = 0.0
                            JJ[r_i, c_i] = fallback_idx
                    fb_cols = [c_i for c_i in range(4) if int(JJ[r_i, c_i]) == fallback_idx]
                    if fb_cols:
                        tot = add_fb + sum(float(WW[r_i, c_i]) for c_i in fb_cols)
                        for c_i in fb_cols:
                            WW[r_i, c_i] = 0.0
                        WW[r_i, fb_cols[0]] = tot
                    else:
                        mc = int(np.argmin(WW[r_i]))
                        JJ[r_i, mc] = fallback_idx
                        WW[r_i, mc] = add_fb
            if dirty_w:
                changed = True
                WW /= np.maximum(WW.sum(axis=1, keepdims=True), 1e-6)
                j_ct = j["accessors"][at["JOINTS_0"]]["componentType"]
                blobs[j["accessors"][at["JOINTS_0"]]["bufferView"]] = np.ascontiguousarray(
                    JJ.astype(np.uint16 if j_ct == 5123 else np.uint8)
                ).tobytes()
                if is_u8:
                    W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
                    diff_w = 255 - W_i.sum(axis=1)
                    max_c = np.argmax(W_i, axis=1)
                    W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
                    blobs[w_acc["bufferView"]] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
                else:
                    blobs[w_acc["bufferView"]] = np.ascontiguousarray(WW.astype(np.float32)).tobytes()

    for im_meta in j.get("images", []):
        if im_meta.get("mimeType") == "image/png":
            continue
        ibv = im_meta["bufferView"]
        bv = j["bufferViews"][ibv]
        raw = blobs.get(ibv, bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]))
        nm = str(im_meta.get("name", ""))
        im_pil = Image.open(io.BytesIO(raw)).convert("RGB")
        target_sz = (512, 512) if nm.endswith("_orm") else (1024, 1024)
        if im_pil.size != target_sz:
            im_pil = im_pil.resize(target_sz, Image.LANCZOS)
        buf = io.BytesIO()
        im_pil.save(buf, "JPEG", quality=95, subsampling=0 if nm.endswith("_orm") else 2, optimize=False)
        im_meta["mimeType"] = "image/jpeg"
        blobs[ibv] = buf.getvalue()
        changed = True

    if changed:
        buf_parts, off = [], 0
        for k_bv, v_bv in enumerate(j["bufferViews"]):
            o = v_bv.get("byteOffset", 0)
            data = blobs.get(k_bv, bytes(b[o:o + v_bv["byteLength"]]))
            pad = (-off) % 4
            buf_parts.append(b"\0" * pad)
            off += pad
            v_bv["byteOffset"], v_bv["byteLength"] = off, len(data)
            buf_parts.append(data)
            off += len(data)
        binb = b"".join(buf_parts) + b"\0" * ((-off) % 4)
        j["buffers"] = [{"byteLength": len(binb)}]
        js = json.dumps(j, separators=(",", ":")).encode()
        js += b" " * ((-len(js)) % 4)
        glb_path.write_bytes(
            struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
            + struct.pack("<II", len(js), 0x4E4F534A) + js
            + struct.pack("<II", len(binb), 0x004E4942) + binb
        )


_CAP_CACHE_DIR = Path(tempfile.gettempdir()) / "krator_cap_v3_cache_r1"


def compile_cap_piece(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    open_torso: bool = False,
    legged: bool = False,
) -> Dict[str, Any]:
    assert gid.startswith(("cap_m_", "cap_f_")), f"Invalid Captives & Arena GID prefix: {gid}"
    body_id = str(core.BODY_ID)
    glb_expected = GODOT_CHAR_DIR / "pieces" / body_id / f"{gid}.glb"
    gsh_expected = glb_expected.with_suffix(".gshapes.bin")
    cache_f = _CAP_CACHE_DIR / f"{body_id}_{gid}.json"
    if "--rebuild" not in sys.argv and cache_f.exists() and glb_expected.exists() and gsh_expected.exists():
        if glb_expected.stat().st_size > 4096 and gsh_expected.stat().st_size > 128:
            try:
                return json.loads(cache_f.read_text(encoding="utf-8"))
            except Exception:
                pass

    flat_pts = gnat._flatten_parts(parts)
    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture=CULTURE_ID,
        covers_hair=(covers_hair if slot == "head" else False),
        covers_face=(covers_face if slot == "head" else False),
        legged=legged,
        open_torso=open_torso,
    )
    if slot == "torso" and open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            hp = [x for x in ent["hide_parts"] if x != "Human.nipple"]
            if hp:
                ent["hide_parts"] = hp
            else:
                ent.pop("hide_parts", None)
    if slot == "head" and covers_face:
        ent["covers_face"] = True
        ent["hide_parts"] = list(FULL_HEAD_HIDE_PARTS)

    _finalize_cap_glb(GODOT_CHAR_DIR / ent["glb"], slot)
    try:
        _CAP_CACHE_DIR.mkdir(parents=True, exist_ok=True)
        cache_f.write_text(json.dumps(ent), encoding="utf-8")
    except Exception:
        pass
    gc.collect()
    return ent


# ===========================================================================================================
# 3. LAYER-SAFE & SPHERICAL/OUTSIDE-IN SOLIDIFIED GEOMETRY HELPERS
# ===========================================================================================================

def _nearest_pt(pts_flat: np.ndarray, target: Any) -> np.ndarray:
    t = np.asarray(target, dtype=np.float64)
    idx = int(np.argmin(np.linalg.norm(pts_flat - t, axis=1)))
    return pts_flat[idx].copy()


def _dense_surface_pts(host_parts: Any) -> Optional[np.ndarray]:
    chunks = []
    for hp in gnat._flatten_parts([host_parts]):
        if getattr(hp, "P", None) is None or hp.P.ndim != 3:
            continue
        Pg = hp.P
        Pw = np.concatenate([Pg, Pg[:, :1]], axis=1) if getattr(hp, "closed", False) else Pg
        chunks.append(Pg.reshape(-1, 3))
        if Pw.shape[1] >= 2:
            for uc in (0.25, 0.50, 0.75):
                chunks.append(((1.0 - uc) * Pw[:, :-1] + uc * Pw[:, 1:]).reshape(-1, 3))
        if Pw.shape[0] >= 2:
            for ur in (0.25, 0.50, 0.75):
                Pr = (1.0 - ur) * Pw[:-1] + ur * Pw[1:]
                chunks.append(Pr[:, :-1].reshape(-1, 3) if getattr(hp, "closed", False) else Pr.reshape(-1, 3))
                if Pr.shape[1] >= 2:
                    chunks.append((0.5 * (Pr[:, :-1] + Pr[:, 1:])).reshape(-1, 3))
    return np.vstack(chunks) if chunks else None


def _bare_trunk_surface_pts() -> np.ndarray:
    CO, TRIS = core.CO, core.BT
    v_mask = (~core.ARM) & (CO[:, 2] >= core.WAIST - 0.12) & (CO[:, 2] <= core.TOP + 0.06) & (np.abs(CO[:, 0]) <= 0.24)
    t_mask = v_mask[TRIS].all(axis=1)
    if not t_mask.any():
        return CO[v_mask]
    sub_t = TRIS[t_mask]
    va, vb, vc = CO[sub_t[:, 0]], CO[sub_t[:, 1]], CO[sub_t[:, 2]]
    return np.vstack([
        CO[v_mask],
        (va + vb + vc) / 3.0,
        0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va),
    ])


def _pre_expand_trunk_for_sleeves(trunk_pt: Part, slv_parts: Sequence[Part]) -> None:
    from chichani_native import _pre_expand_trunk_for_sleeves as _chn_pre
    _chn_pre(trunk_pt, slv_parts)


def _spherical_skull_bowl(
    name: str,
    paint: Any,
    f_brow: float = 0.64,
    f_low: float = -0.09,
    ease: float = 0.0185,
    crown_lift: float = 0.019,
    rows: int = 16,
    n: int = 40,
) -> Part:
    """Spherical cranium bowl (`garments-and-armor.md` §3.2 — zero ogive spires!)."""
    from chichani_native import _spherical_skull_bowl as _chn_bowl
    return _chn_bowl(name, paint, f_brow=f_brow, f_low=f_low, ease=ease, crown_lift=crown_lift, rows=rows, n=n)


def _weld_brim(name: str, host_bowl: Part, f_level: float, width: float, paint: Any, droop: float = 0.020) -> Part:
    br = brim(name, f_level, width, paint, ease=0.015, rows=5, n=40, droop=droop)
    bw_pts = host_bowl.P.reshape(-1, 3)
    c_ctr = br.P[0].mean(axis=0)
    for j in range(br.P.shape[1]):
        p_near = _nearest_pt(bw_pts, br.P[0, j])
        d_rad = p_near - np.array([c_ctr[0], c_ctr[1], p_near[2]])
        rn = max(float(np.linalg.norm(d_rad)), 1e-6)
        br.P[0, j] = p_near - (d_rad / rn) * 0.0025
    br.rigid_joint = "Head"
    return br


def _outside_in_solidified_visor_helm(
    gid: str,
    bowl_paint: Any,
    visor_paint: Any,
    bar_paint: Any,
    crest_paint: Optional[Any] = None,
    brim_width: float = 0.0,
    laurel_paint: Optional[Any] = None,
    custom_bowl_pbr: Optional[Callable[[int, int], Dict[str, Any]]] = None,
    custom_visor_pbr: Optional[Callable[[int, int], Dict[str, Any]]] = None,
) -> List[Part]:
    """Full-enclosure arena/bailiff/slag-visor helmet (`covers_hair=True`, `covers_face=True`):
    - Spherical `_spherical_skull_bowl` (`f_low = -0.09` occiput-sealed, zero ogive spire)
    - **Outside-in raycasted** `pf.solidify_plate_grid` visor (`>= 20 mm` clearance over MakeHuman nose tip `r ~ 0.152 m`!)
    - Eye-slit recesses, nasal/brow reinforcement bars, optional seated sagittal crest or gilded 3D laurel wreath."""
    a, b, up, bk, left, f_nose, f_eyes, f_brow, _, x_eye = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    bowl = _spherical_skull_bowl(f"{gid}_bowl", bowl_paint, f_brow=0.635, f_low=-0.09, ease=0.019, crown_lift=0.0195, rows=16, n=40)
    if custom_bowl_pbr is not None:
        bowl.custom_pbr_fn = custom_bowl_pbr

    # Outside-in facial visor raycast (`garments-and-armor.md` §3.3)
    Rv, Cv = 11, 21
    f_vals = np.linspace(0.73, -0.04, Rv)
    az_vals = np.linspace(-0.52 * math.pi, 0.52 * math.pi, Cv)
    r_grid = np.full((Rv, Cv), 0.112, dtype=np.float64)
    for ri, fv in enumerate(f_vals):
        c_ax = a + (b - a) * float(fv)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30)
            if t_in is not None:
                r_sk = 0.30 - float(t_in)
                if 0.035 < r_sk < 0.190:
                    r_grid[ri, cj] = max(r_grid[ri, cj], r_sk)
    # Smooth convex monotone profile + >= 20.5 mm clearance
    r_col_max = np.percentile(r_grid, 88, axis=0)
    Q_vis = np.zeros((Rv, Cv, 3), dtype=np.float64)
    for ri, fv in enumerate(f_vals):
        c_ax = a + (b - a) * float(fv)
        chin_taper = 0.008 * max(0.0, (0.20 - fv) / 0.24)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            r_use = max(r_grid[ri, cj], 0.75 * r_col_max[cj] + 0.25 * r_grid[ri, cj]) + 0.0205 - chin_taper
            Q_vis[ri, cj] = c_ax + d_r * r_use

    vis_part = pf.solidify_plate_grid(
        f"{gid}_visor", Q_vis, pf.ensure_armor_metal(visor_paint, "metal.steel"),
        ref_origin=a + (b - a) * 0.40, thick=0.0040, rim_lip=0.0016, rigid_joint="Head", no_conform=True,
    )
    if custom_visor_pbr is not None:
        vis_part.custom_pbr_fn = custom_visor_pbr

    parts: List[Part] = [bowl, vis_part]
    vp_outer = Q_vis.reshape(-1, 3)
    slit_p = P("cap_visor_void", 0.02, fabric="metal.iron")
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        p_in = _nearest_pt(vp_outer, a + (b - a) * f_eyes + left * (sgn * (x_eye * 0.48)) + fwd * 0.13)
        p_out = _nearest_pt(vp_outer, a + (b - a) * f_eyes + left * (sgn * (x_eye * 1.45)) + fwd * 0.12)
        parts.append(tube(f"{gid}_eyeslit_{tag}", [p_in + fwd * 0.0035, p_out + fwd * 0.0035], 0.0050, slit_p, n=8, rigid_joint="Head"))

    b_l = _nearest_pt(vp_outer, a + (b - a) * f_brow + left * 0.058 + fwd * 0.12)
    b_m = _nearest_pt(vp_outer, a + (b - a) * (f_brow + 0.01) + fwd * 0.135)
    b_r = _nearest_pt(vp_outer, a + (b - a) * f_brow - left * 0.058 + fwd * 0.12)
    parts.append(tube(f"{gid}_brow_bar", [b_r + fwd * 0.0038, b_m + fwd * 0.0044, b_l + fwd * 0.0038], 0.0056, bar_paint, n=8, rigid_joint="Head"))

    n_top = _nearest_pt(vp_outer, a + (b - a) * f_brow + fwd * 0.13)
    n_mid = _nearest_pt(vp_outer, a + (b - a) * f_nose + fwd * 0.14)
    n_bot = _nearest_pt(vp_outer, a + (b - a) * 0.10 + fwd * 0.125)
    parts.append(tube(f"{gid}_nasal_bar", [n_top + fwd * 0.0038, n_mid + fwd * 0.0044, n_bot + fwd * 0.0038], 0.0054, bar_paint, n=8, rigid_joint="Head"))

    if brim_width > 0.005:
        parts.append(_weld_brim(f"{gid}_brim", bowl, 0.635, brim_width, bar_paint, droop=0.018))

    if crest_paint is not None:
        bw_flat = bowl.P.reshape(-1, 3)
        c_head = 0.5 * (a + b)
        ang_pts = [
            a + (b - a) * 0.78 + fwd * 0.10,
            a + (b - a) * 1.00 + fwd * 0.055 + up * 0.02,
            a + (b - a) * 1.13 + up * 0.035,
            a + (b - a) * 0.98 - fwd * 0.060 + up * 0.02,
            a + (b - a) * 0.70 - fwd * 0.105,
        ]
        fin_curve = []
        for idx_p, tgt_p in enumerate(ang_pts):
            p_b = _nearest_pt(bw_flat, tgt_p)
            n_out = p_b - c_head
            n_out /= max(float(np.linalg.norm(n_out)), 1e-6)
            h_lift = (-0.003 if idx_p in (0, 4) else (0.018 if idx_p in (1, 3) else 0.032))
            fin_curve.append(p_b + n_out * h_lift)
        parts.append(horn(f"{gid}_crest", fin_curve, 0.016, 0.012, crest_paint, n=10, rows=9, rigid_joint="Head"))

    if laurel_paint is not None:
        bw_flat = bowl.P.reshape(-1, 3)
        for sgn, tg in ((-1.0, "R"), (1.0, "L")):
            l_pts = []
            for st in range(7):
                t = st / 6.0
                az_l = sgn * (0.88 - 0.74 * t) * math.pi
                d_l = bk * math.cos(az_l) + left * math.sin(az_l)
                p_b = _nearest_pt(bw_flat, a + (b - a) * (0.64 + 0.14 * t) + d_l * 0.115)
                l_pts.append(p_b + d_l * 0.006)
            parts.append(horn(f"{gid}_laurel_{tg}", l_pts, 0.011, 0.005, laurel_paint, n=8, rows=7, rigid_joint="Head"))

    return parts


def _snug_neck_shackle(name: str, paint: Any, snapped_open_front: bool = False, custom_pbr: Optional[Any] = None) -> Part:
    """Anatomically seated forged neck-shackle (`role='band'`, `.no_conform=True`); `snapped_open_front=True` creates a
    broken open shackle C-collar for `azoth_runaway_maroon`!"""
    CO, TRIS = core.CO, core.BT
    vm = (~core.ARM) & (CO[:, 2] >= core.SHOULDER - 0.045) & (CO[:, 2] <= core.HEAD[2] + 0.01) & (np.abs(CO[:, 0]) <= 0.14)
    sub_t = TRIS[vm[TRIS].all(axis=1)]
    va, vb, vc = CO[sub_t[:, 0]], CO[sub_t[:, 1]], CO[sub_t[:, 2]]
    surf_n = np.vstack([CO[vm], (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])
    tree = cKDTree(surf_n)

    col = collar_disc(name, 0.024, paint, drop=0.014, rows=5, n=44, scallop=0.0, ease=0.010)
    R_c, C_c = col.P.shape[:2]
    for r_i in range(R_c):
        clr = 0.0096 + 0.0024 * math.sin(math.pi * r_i / max(R_c - 1, 1))
        for c_i in range(C_c):
            px, py, pz = float(col.P[r_i, c_i, 0]), float(col.P[r_i, c_i, 1]), float(col.P[r_i, c_i, 2])
            if abs(px) > 0.088:
                px = math.copysign(0.088, px)
            pz = min(pz, core.TOP + 0.016)
            _, idx_n = tree.query(np.array([px, py, pz], dtype=np.float64))
            p_sk = surf_n[int(idx_n)]
            c2 = spine_at(min(float(p_sk[2]), core.TOP))[:2]
            c_ref = np.array([c2[0], c2[1], min(float(p_sk[2]), core.TOP - 0.010)], dtype=np.float64)
            v_out = p_sk - c_ref
            L_out = float(np.linalg.norm(v_out))
            u_out = (v_out / L_out) if L_out > 1e-6 else np.array([0.0, -1.0, 0.0], dtype=np.float64)
            col.P[r_i, c_i] = p_sk + u_out * clr

    if snapped_open_front:
        # Remove front 6 columns (`c = 19..24` around `u=0.50` throat midline) so the snapped iron collar visibly gapes open!
        P_open = np.concatenate([col.P[:, 25:], col.P[:, :19]], axis=1)
        col = Part(name, P_open, False, ["body"] * R_c, paint, role="band")
        col._solidified_open_cols = P_open.shape[1]

    col.role = "band"
    col.no_conform = True
    if custom_pbr is not None:
        col.custom_pbr_fn = custom_pbr
    return col


def _proud_shawl(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.088, clearance: float = 0.0102, bare_trunk: bool = False) -> Part:
    sh = collar_disc(name, min(float(width), 0.125), paint, drop=min(float(drop), 0.102), rows=9, n=52, scallop=0.0, ease=0.022)
    sh.P[0, :, 2] += 0.006
    sh.P[1, :, 2] += 0.003
    x_acromion = abs(float(J("LeftArm")[0])) - 0.006
    R_s, C_s = sh.P.shape[:2]
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        x_cap = 0.092 + (x_acromion - 0.092) * (u_r ** 0.75)
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if abs(px) > x_cap:
                sh.P[r_i, c_i, 0] = math.copysign(x_cap, px)
                c2_cl = spine_at(min(pz, core.TOP))[:2]
                if abs(py - float(c2_cl[1])) <= 0.065 and pz >= core.SHOULDER - 0.035:
                    ro = np.array([sh.P[r_i, c_i, 0], py, core.TOP + 0.12])
                    hd = first_hit(ro, np.array([0.0, 0.0, -1.0]), maxd=0.28, bvh=core.BVH_T)
                    if hd is not None:
                        sh.P[r_i, c_i, 2] = (core.TOP + 0.12 - float(hd)) + 0.022
    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if bare_trunk:
        chunks.append(_bare_trunk_surface_pts())
    surf = np.vstack(chunks) if chunks else None
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.042]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        for r_i in range(R_s):
            clr = clearance + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.024)], dtype=np.float64)
                v_out = sh.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                req_L = L_out
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(sh.P[r_i, c_i], k=min(48, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.11]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.38)
                        if ok.any():
                            req_L = max(req_L, float((nb_v[ok] @ u_out).max()) + clr)
                if req_L > L_out and L_out > 1e-6:
                    sh.P[r_i, c_i] = c_ref + (v_out / L_out) * req_L
                px2, py2, pz2 = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
                if pz2 < core.TOP - 0.018:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.022
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    sh.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    sh.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
        sh.no_conform = True
    sh.role = "band"
    return sh


def _proud_crossed_sash(name: str, paint: Any, host_parts: Any, width: float = 0.060, clearance: float = 0.0108, bare_trunk: bool = False) -> Part:
    s = band(name, core.WAIST - 0.024, core.SHOULDER + 0.012, width, 0.032, paint, high=math.pi * 0.45, rows=7, n=64)
    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if bare_trunk:
        chunks.append(_bare_trunk_surface_pts())
    surf = np.vstack(chunks) if chunks else None
    if surf is not None and len(surf):
        surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.042]
    if surf is not None and len(surf) >= 16:
        tree = cKDTree(surf)
        R_s, C_s = s.P.shape[:2]
        x_sh_lim = min(0.118, abs(float(J("LeftArm")[0])) - 0.026)
        for r_i in range(R_s):
            clr = clearance + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
            for c_i in range(C_s):
                px, py, pz = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                u_sh = min(1.0, max(0.0, (pz - core.WAIST) / max(0.05, (core.TOP - 0.04) - core.WAIST)))
                x_lim = (1.0 - u_sh) * 0.142 + u_sh * x_sh_lim
                if abs(px) > x_lim:
                    px = math.copysign(x_lim, px)
                    s.P[r_i, c_i, 0] = px
                c2 = spine_at(min(pz, core.TOP))[:2]
                c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.020)], dtype=np.float64)
                v_out = s.P[r_i, c_i] - c_ref
                L_out = float(np.linalg.norm(v_out))
                if L_out > 1e-6:
                    u_out = v_out / L_out
                    d_nn, i_nn = tree.query(s.P[r_i, c_i], k=min(48, len(surf)))
                    nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.088]]
                    if len(nb):
                        nb_v = nb - c_ref[None, :]
                        nb_L = np.linalg.norm(nb_v, axis=1)
                        ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.42)
                        if ok.any():
                            s.P[r_i, c_i] = c_ref + u_out * (float((nb_v[ok] @ u_out).max()) + clr)
                px2, py2, pz2 = float(s.P[r_i, c_i, 0]), float(s.P[r_i, c_i, 1]), float(s.P[r_i, c_i, 2])
                if pz2 < core.SHOULDER - 0.012:
                    dx, dy = px2 - float(c2[0]), py2 - float(c2[1])
                    rc = math.hypot(dx, dy)
                    if rc > 1e-6:
                        u_xy = np.array([dx / rc, dy / rc])
                        z_m = np.abs(surf[:, 2] - pz2) <= 0.020
                        if z_m.any():
                            tv = surf[z_m]
                            tv_d = tv[:, :2] - c2[None, :]
                            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.28)
                            if sec.any():
                                r_req = float(tv_r[sec].max()) + clr
                                if rc < r_req:
                                    s.P[r_i, c_i, 0] = c2[0] + u_xy[0] * r_req
                                    s.P[r_i, c_i, 1] = c2[1] + u_xy[1] * r_req
        s.no_conform = True
    s.role = "band"
    return s


def _proud_belt(name: str, z_bot: float, z_top: float, paint: Any, host_parts: Any, clearance: float = 0.0096, bare_trunk: bool = False, extra_kilt_ease: float = 0.0) -> Part:
    z0, z1 = max(z_bot, z_top), min(z_bot, z_top)
    b_pt = torso_tube(name, z0, z1, 0.035, paint, n=52, rows=7, hull_from=z0, role="band")
    chunks = []
    if host_parts:
        hp_pts = _dense_surface_pts(host_parts)
        if hp_pts is not None:
            chunks.append(hp_pts)
    if bare_trunk or extra_kilt_ease > 0.0:
        bt = _bare_trunk_surface_pts().copy()
        if extra_kilt_ease > 0.0:
            for k_i in range(len(bt)):
                c2_b = spine_at(min(float(bt[k_i, 2]), core.TOP))[:2]
                dxy = bt[k_i, :2] - c2_b
                rn = math.hypot(float(dxy[0]), float(dxy[1]))
                if rn > 1e-6:
                    bt[k_i, :2] = c2_b + dxy * ((rn + extra_kilt_ease) / rn)
        chunks.append(bt)
    surf = np.vstack(chunks) if chunks else None
    if surf is not None and len(surf) >= 16:
        R_b, C_b = b_pt.P.shape[:2]
        for r_i in range(R_b):
            pz = float(np.median(b_pt.P[r_i, :, 2]))
            b_pt.P[r_i, :, 2] = pz
            bolster = 0.0022 * math.sin(math.pi * r_i / max(R_b - 1, 1))
            c2 = spine_at(min(pz, core.TOP))[:2]
            z_m = np.abs(surf[:, 2] - pz) <= 0.024
            tv = surf[z_m] if z_m.any() else surf
            tv_d = tv[:, :2] - c2[None, :]
            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
            for c_i in range(C_b):
                dx = float(b_pt.P[r_i, c_i, 0] - c2[0])
                dy = float(b_pt.P[r_i, c_i, 1] - c2[1])
                rc = math.hypot(dx, dy)
                if rc > 1e-6:
                    u_dir = np.array([dx / rc, dy / rc])
                    sec = (tv_d @ u_dir) / np.maximum(tv_r, 1e-6) >= math.cos(0.32)
                    if sec.any():
                        r_req = float(tv_r[sec].max()) + clearance + bolster
                        b_pt.P[r_i, c_i, 0] = c2[0] + u_dir[0] * r_req
                        b_pt.P[r_i, c_i, 1] = c2[1] + u_dir[1] * r_req
        b_pt.no_conform = True
    b_pt.role = "band"
    return b_pt


def _chest_medallion(name: str, host_parts: Any, target_pt: Any, radius: float, paint: Any, thick: float = 0.016, n: int = 14) -> Part:
    hps = gnat._flatten_parts([host_parts])
    all_v = np.vstack([hp.P.reshape(-1, 3) for hp in hps if hp is not None])
    front_v = all_v[all_v[:, 1] < -0.02]
    use_v = front_v if len(front_v) else all_v
    p_anc = _nearest_pt(use_v, target_pt)
    c_ref = spine_at(min(max(float(p_anc[2]), core.CROTCH), core.TOP))
    nrm = np.array([float(p_anc[0] - c_ref[0]), float(p_anc[1] - c_ref[1]), 0.0], dtype=np.float64)
    nrm /= max(float(np.linalg.norm(nrm)), 1e-6)
    eff_th = max(float(thick), 0.014)
    med = rosette(name, p_anc + nrm * (0.5 * eff_th + 0.0015), nrm, np.array([1.0, 0.0, 0.0]), radius, paint, n=n, thick=eff_th, rigid_joint="Spine2")
    d_min = float(cKDTree(all_v).query(med.P.reshape(-1, 3))[0].min())
    if d_min > 0.0040:
        med.P = med.P - nrm[None, None, :] * (d_min - 0.0020)
    med.no_conform = True
    return med


def _cap_sleeves(gid: str, paint: Any, end: str = "wrist", ease: float = 0.016, ease_end: float = 0.0075, rows: int = 14, n: int = 28) -> List[Part]:
    out = []
    for s in (L, R):
        a_j, e_j, h_j = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        if end == "cap":
            path = [a_j, a_j + (e_j - a_j) * 0.38]
            ee, r_use = 0.013, 7
        elif end == "elbow":
            path = [a_j, a_j + (e_j - a_j) * 0.88]
            ee, r_use = 0.011, 10
        else:
            path = [a_j, e_j, e_j + (h_j - e_j) * 0.84]
            ee, r_use = ease_end, rows
        out.append(limb_tube(
            f"{gid}_slv_{s[0]}", None, None, ease, paint, n=n, rows=r_use,
            ease_end=ee, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role="sleeve", side=s[0],
        ))
    return out


def _push_arm_out(part: Part, side: str, dr: float = 0.009) -> Part:
    a_j, e_j = J(side + "Arm"), J(side + "ForeArm")
    ax = e_j - a_j
    ax_u = ax / max(float(np.linalg.norm(ax)), 1e-6)
    x_lim = abs(float(a_j[0])) - 0.012
    P_new = part.P.copy()
    for r in range(P_new.shape[0]):
        for c in range(P_new.shape[1]):
            v = P_new[r, c] - a_j
            rad_v = v - ax_u * float(np.dot(v, ax_u))
            rn = float(np.linalg.norm(rad_v))
            if rn > 1e-6:
                P_new[r, c] = P_new[r, c] + (rad_v / rn) * float(dr)
            if abs(float(P_new[r, c, 0])) < x_lim:
                P_new[r, c, 0] = math.copysign(x_lim, float(a_j[0]))
    part.P = P_new
    return part


def _cap_pauldron_single(gid: str, side: str, plate_paint: Any, trim_paint: Any = None, lames: int = 3, ease: float = 0.012, dr: float = 0.003) -> List[Part]:
    pts = articulated_pauldron(gid, side, plate_paint, trim_paint=trim_paint, lames=lames, haute_piece=False, ease=ease)
    return [_push_arm_out(pt, side, dr=dr) for pt in pts]


def _retiarius_galerus_parts(gid: str, gal_paint: Any, host_parts: Any) -> List[Part]:
    sh = collar_disc(f"{gid}_galerus_yoke", 0.098, gal_paint, drop=0.068, rows=7, n=48, scallop=0.0, ease=0.018)
    x_acromion = abs(float(J("LeftArm")[0])) - 0.006
    R_s, C_s = sh.P.shape[:2]
    for r_i in range(R_s):
        u_r = r_i / float(max(R_s - 1, 1))
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            if px < -0.015:
                x_cap_r = 0.072 + 0.018 * u_r
                if abs(px) > x_cap_r:
                    sh.P[r_i, c_i, 0] = -x_cap_r
                sh.P[r_i, c_i, 2] = max(pz, core.SHOULDER - 0.018 - 0.018 * u_r)
            else:
                x_cap_l = 0.088 + (x_acromion - 0.088) * (u_r ** 0.72)
                if px > x_cap_l:
                    sh.P[r_i, c_i, 0] = x_cap_l
                if px > 0.055:
                    sh.P[r_i, c_i, 2] += 0.009 * u_r
    chunks = [_bare_trunk_surface_pts()]
    if host_parts:
        hp = _dense_surface_pts(host_parts)
        if hp is not None:
            chunks.append(hp)
    surf = np.vstack(chunks)
    surf = surf[np.abs(surf[:, 0]) <= abs(float(J("LeftArm")[0])) + 0.035]
    tree = cKDTree(surf)
    for r_i in range(R_s):
        clr = 0.0098 + 0.0020 * math.sin(math.pi * r_i / max(R_s - 1, 1))
        for c_i in range(C_s):
            px, py, pz = float(sh.P[r_i, c_i, 0]), float(sh.P[r_i, c_i, 1]), float(sh.P[r_i, c_i, 2])
            c2 = spine_at(min(pz, core.TOP))[:2]
            c_ref = np.array([c2[0], c2[1], min(pz, core.SHOULDER - 0.022)], dtype=np.float64)
            v_out = sh.P[r_i, c_i] - c_ref
            L_out = float(np.linalg.norm(v_out))
            if L_out > 1e-6:
                u_out = v_out / L_out
                d_nn, i_nn = tree.query(sh.P[r_i, c_i], k=min(40, len(surf)))
                nb = surf[np.atleast_1d(i_nn)[np.atleast_1d(d_nn) <= 0.095]]
                if len(nb):
                    nb_v = nb - c_ref[None, :]
                    nb_L = np.linalg.norm(nb_v, axis=1)
                    ok = ((nb_v @ u_out) / np.maximum(nb_L, 1e-6)) >= math.cos(0.40)
                    if ok.any():
                        sh.P[r_i, c_i] = c_ref + u_out * (float((nb_v[ok] @ u_out).max()) + clr)
    sh.role = "band"
    sh.no_conform = True
    arm_pld = _cap_pauldron_single(f"{gid}_galerus_arm_L", L, gal_paint, lames=3, ease=0.012, dr=0.003)
    return [sh] + arm_pld


def _wrist_wraps_28(gid: str, paint: Any, f0: float = 0.56, f1: float = 0.96, ease: float = 0.0135, custom_pbr: Any = None) -> List[Part]:
    out = []
    for s in (L, R):
        w = sleeve(f"{gid}_{s[0]}", s, paint, f0=f0, f1=f1, ease=ease, flare=0.002, rows=8, n=28)
        w.role = "cuff"
        w.side = s[0]
        if custom_pbr is not None:
            w.custom_pbr_fn = custom_pbr
        out.append(w)
    return out


def _sealed_vambrace_gauntlets(gid: str, cuff_paint: Any, hand_paint: Any, knuckle_paint: Any = None, couter_paint: Any = None, f0: float = 0.46, ease: float = 0.0155) -> List[Part]:
    raw = list(full_gloves(gid, cuff_paint, hand_paint, f0=f0, ease=ease, knuckle_paint=knuckle_paint))
    pts = []
    for pt in raw:
        nm = getattr(pt, "name", "")
        if "_cuff_" in nm:
            side = L if nm.endswith("_L") else R
            c28 = sleeve(nm, side, cuff_paint or hand_paint, f0=f0, f1=1.00, ease=ease, flare=0.0035, rows=9, n=28)
            c28.role = "cuff"
            c28.side = side[0]
            R_c = c28.P.shape[0]
            for r_i in range(R_c):
                ctr = c28.P[r_i].mean(axis=0)
                d = c28.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                if r_i == R_c - 1:
                    c28.P[r_i] = ctr + d * 0.58
                elif r_i == R_c - 2:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0038) / np.maximum(nrm, 1e-6))
                elif r_i == 0:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0080) / np.maximum(nrm, 1e-6))
                else:
                    c28.P[r_i] = ctr + d * ((nrm + 0.0068) / np.maximum(nrm, 1e-6))
            pts.append(c28)
        elif "_palm_" in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0038) / np.maximum(nrm, 1e-6))
            pts.append(pt)
        else:
            pts.append(pt)
    if couter_paint is not None:
        for s in (L, R):
            a_j, e_j, h_j = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
            x_ax, y_ax = frame(h_j - e_j)
            c_ang = math.atan2(float(np.dot(np.array([0.0, 1.0, 0.0]), y_ax)), float(np.dot(np.array([0.0, 1.0, 0.0]), x_ax)))
            ct = limb_tube(
                f"{gid}_couter_{s[0]}", None, None, 0.020, couter_paint,
                n=20, rows=5, ease_end=0.019, start_back=0.0,
                path=[e_j - (e_j - a_j) * 0.12, e_j + (h_j - e_j) * 0.16],
                arc=(c_ang - 1.25, c_ang + 1.25),
                bvh=core.BVH_A, rmax=0.112, role="cuff", side=s[0],
            )
            pts.append(ct)
    return pts


def _captive_kilt(gid: str, paint_main: Any, z_bot: float, flare: float = 0.075, custom_pbr: Any = None) -> List[Part]:
    WAIST, CROTCH = core.WAIST, core.CROTCH
    z_top = WAIST + 0.022
    kilt = torso_tube(
        f"{gid}_kilt", z_bot, z_top, ease=0.022, paint=paint_main,
        n=42, rows=17, hang_from=WAIST - 0.035, flare=max(float(flare), 0.065),
        group_below=CROTCH + 0.02, hull_from=WAIST - 0.020,
    )
    P_k = kilt.P
    P_k[0, :, 2] = np.maximum(P_k[0, :, 2], z_top)
    P_k[1, :, 2] = np.maximum(P_k[1, :, 2], WAIST + 0.004)
    for r_i in range(P_k.shape[0]):
        z_r = float(P_k[r_i, :, 2].mean())
        c_r = spine_at(min(max(z_r, CROTCH + 0.02), core.TOP))
        dx = P_k[r_i, :, 0] - c_r[0]
        dy = P_k[r_i, :, 1] - c_r[1]
        rad = np.maximum(np.hypot(dx, dy), 1e-6)
        if z_r >= WAIST - 0.052:
            t_w = float(np.clip((z_r - (WAIST - 0.052)) / 0.074, 0.0, 1.0))
            scale = np.maximum(0.05, rad - 0.0090 * t_w) / rad
            P_k[r_i, :, 0] = c_r[0] + dx * scale
            P_k[r_i, :, 1] = c_r[1] + dy * scale
        else:
            u_z = float(np.clip(((WAIST - 0.052) - z_r) / 0.032, 0.0, 1.0))
            w_z = u_z * u_z * (3.0 - 2.0 * u_z)
            front_w = np.clip(-dy / rad, 0.0, 1.0) ** 1.4
            P_k[r_i, :, 1] -= 0.011 * w_z * front_w
    if custom_pbr is not None:
        kilt.custom_pbr_fn = custom_pbr
    return [kilt]


def _captive_trousers(gid: str, paint: Any, cuff: Optional[float] = None, ease: float = 0.011, ease_end: float = 0.0074, bag: float = 0.004) -> List[Part]:
    cuff_use = (core.ANKLE + 0.028) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.022)
    return pts


def _greave_boots(gid: str, sole_paint: Any, boot_paint: Any, plate_paint: Any, trim_paint: Any, poleyn: bool = True) -> List[Part]:
    bt = list(boots(f"{gid}_ft", sole_paint, boot_paint, top=0.35, ease_top=0.010, cuff_paint=trim_paint))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.0002)
    gr = list(sculpted_greaves(f"{gid}_grv", plate_paint, trim_paint=trim_paint, poleyn=poleyn, ease=0.015))
    for pt in gr:
        if "_poleyn_" in getattr(pt, "name", ""):
            Qp = pt.P.copy()
            for r in range(Qp.shape[0]):
                Qp[r, :, 1] += 0.0040 * math.sin((r / float(max(Qp.shape[0] - 1, 1))) * math.pi)
            pt.P = Qp
    return bt + gr


def _two_surface_dorsal_pad(gid: str, pad_paint: Any, host_torso: Any = None, z_off: float = -0.010, pad_size: Tuple[float, float, float] = (0.19, 0.042, 0.22)) -> Tuple[Part, np.ndarray]:
    c_sp = spine_at(core.CHEST + z_off)
    p_bare = surface_out(c_sp, BACK_DIR, 0.012, bvh=core.BVH_T)
    xc, zc = float(p_bare[0]), float(p_bare[2])
    hw, hh = 0.5 * float(pad_size[0]), 0.5 * float(pad_size[2])

    bare_pts = _bare_trunk_surface_pts()
    bm = (bare_pts[:, 1] > 0.02) & (np.abs(bare_pts[:, 0] - xc) <= hw + 0.03) & (np.abs(bare_pts[:, 2] - zc) <= hh + 0.03)
    bare_back = bare_pts[bm] if bm.any() else None

    y_coat_max = float(p_bare[1]) + 0.042
    if bare_back is not None and len(bare_back):
        y_coat_max = max(y_coat_max, float(np.percentile(bare_back[:, 1], 95)) + 0.052)
    if host_torso is not None:
        t_surf = _dense_surface_pts(host_torso)
        if t_surf is not None and len(t_surf):
            tm = (t_surf[:, 1] > 0.02) & (np.abs(t_surf[:, 0] - xc) <= hw + 0.035) & (np.abs(t_surf[:, 2] - zc) <= hh + 0.035)
            if tm.any():
                y_coat_max = max(y_coat_max, float(np.percentile(t_surf[tm, 1], 98)) + 0.014)

    def _y_inner(qx: float, qz: float) -> float:
        if bare_back is not None and len(bare_back):
            nb = bare_back[(np.abs(bare_back[:, 0] - qx) <= 0.026) & (np.abs(bare_back[:, 2] - qz) <= 0.026)]
            if len(nb):
                return float(np.percentile(nb[:, 1], 90)) + 0.012
        return float(p_bare[1])

    rows_p, n_ring = 9, 20
    angs = np.linspace(0.0, 2.0 * math.pi, n_ring, endpoint=False)
    Q = np.zeros((rows_p, n_ring, 3), dtype=np.float64)
    for i in range(rows_p):
        u = 0.06 + 0.88 * (i / float(rows_p - 1))
        rz = zc + hh * math.cos(math.pi * u)
        rs = math.sin(math.pi * u)
        for j, an in enumerate(angs):
            px = xc + math.cos(an) * hw * rs
            s_a = math.sin(an)
            y_in = _y_inner(px, rz)
            py = (y_coat_max + 0.002 * s_a) if s_a >= 0.0 else (y_coat_max * (1.0 - ((-s_a) ** 1.35)) + y_in * ((-s_a) ** 1.35))
            Q[i, j] = [px, py, rz]

    pad = Part(f"{gid}_pad", Q, True, ["body"] * rows_p, pad_paint, rigid_joint="Spine2", role="drape")
    pad.no_conform = True
    return pad, np.array([xc, y_coat_max, zc], dtype=np.float64)


def _seat_blob_on_pad(name: str, p_out: np.ndarray, size: Tuple[float, float, float], paint: Any, dx: float = 0.0, dz: float = 0.0, sink: float = 0.0025, n: int = 14, rows: int = 6) -> Part:
    cy = float(p_out[1]) - float(sink) + 0.125 * float(size[1])
    ctr = np.array([float(p_out[0]) + float(dx), cy, float(p_out[2]) + float(dz)], dtype=np.float64)
    b_pt = blob(name, ctr, size, paint, n=n, rows=rows, out=BACK_DIR, rigid_joint="Spine2")
    b_pt.no_conform = True
    b_pt.role = "drape"
    return b_pt


def _mark_rigid_dorsal(parts: Sequence[Any]) -> List[Part]:
    out = gnat._flatten_parts(parts)
    for pt in out:
        pt.no_conform = True
        pt.role = "drape"
    return out


def _cap_dorsal_cape(name: str, paint: Any, host_torso: Any = None, z_bot: Optional[float] = None, custom_pbr: Any = None) -> Part:
    zb = (core.KNEE + 0.08) if z_bot is None else z_bot
    pt = cape(name, zb, paint, ease=0.022, flare=0.10, rows=28, n=38, stiff=0.88, back_push=0.0)
    R_p, C_p = pt.P.shape[:2]
    z_sh_lo = core.SHOULDER - 0.180
    z_cr = core.CROTCH
    if host_torso is not None:
        t_surf = _dense_surface_pts(host_torso)
        if t_surf is not None and len(t_surf):
            tb_pts = t_surf[(t_surf[:, 1] > 0.030) & (np.abs(t_surf[:, 0]) <= 0.180)]
            if len(tb_pts):
                for k in range(R_p):
                    z_r = float(pt.P[k, :, 2].mean())
                    w_top_keep = float(np.clip((core.SHOULDER - 0.012 - z_r) / 0.032, 0.0, 1.0))
                    if w_top_keep > 0.02 and z_r >= z_sh_lo - 0.015:
                        w_lo = 1.0 if z_r >= z_sh_lo else max(0.0, (z_r - (z_sh_lo - 0.015)) / 0.015)
                        w_u = w_top_keep * w_lo
                        y_row = pt.P[k, :, 1].copy()
                        for j in range(C_p):
                            px, py, pz = float(pt.P[k, j, 0]), float(pt.P[k, j, 1]), float(pt.P[k, j, 2])
                            near_tb = tb_pts[(np.abs(tb_pts[:, 0] - px) <= 0.026) & (np.abs(tb_pts[:, 2] - pz) <= 0.026)]
                            if len(near_tb):
                                y_lo = float(np.percentile(near_tb[:, 1], 96)) + 0.0095
                                y_hi = max(y_lo + 0.0010, float(np.percentile(near_tb[:, 1], 90)) + 0.016)
                                y_row[j] = (1.0 - w_u) * py + w_u * float(np.clip(py, y_lo, y_hi))
                        if C_p >= 6:
                            y_sm = y_row.copy()
                            y_sm[1:-1] = 0.50 * y_row[1:-1] + 0.25 * (y_row[:-2] + y_row[2:])
                            y_row = y_sm
                        pt.P[k, :, 1] = y_row
    glute_m = (np.abs(core.CO[:, 0]) <= 0.14) & (np.abs(core.CO[:, 2] - z_cr) <= 0.045) & (core.CO[:, 1] > 0.04)
    y_target_cr = (float(core.CO[glute_m, 1].max()) if glute_m.any() else 0.140) + 0.078
    k_anchor = 0
    for k in range(R_p):
        if float(pt.P[k, :, 2].mean()) >= z_sh_lo:
            k_anchor = k
    y_anchor = pt.P[k_anchor, :, 1].copy()
    z_anchor = float(pt.P[k_anchor, :, 2].mean())
    for k in range(k_anchor + 1, R_p):
        z_r = float(pt.P[k, :, 2].mean())
        if z_r >= z_cr:
            t_s = float(np.clip((z_anchor - z_r) / max(z_anchor - z_cr, 1e-6), 0.0, 1.0)) ** 1.12
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], y_anchor + np.maximum(0.024, y_target_cr - y_anchor) * t_s)
        else:
            t_low = min(1.0, (z_cr - z_r) / 0.65)
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], np.maximum(pt.P[k - 1, :, 1], y_target_cr) + 0.016 * t_low)
    for k in range(2, R_p):
        z_r = float(pt.P[k, :, 2].mean())
        if z_r <= core.SHOULDER - 0.045:
            dz_row = max(0.01, float(pt.P[k - 1, :, 2].mean() - z_r))
            max_step = 0.030 * (dz_row / 0.060)
            min_step = np.where(np.abs(pt.P[k, :, 0]) <= 0.085, -0.006 * (dz_row / 0.060), -0.034) if z_r >= z_sh_lo else np.full(C_p, 0.0008)
            pt.P[k, :, 1] = np.clip(pt.P[k, :, 1], pt.P[k - 1, :, 1] + min_step, pt.P[k - 1, :, 1] + max_step)
    z_lim = float(core.J("Spine1")[2]) - 0.030
    r_spine = int(np.argmin(np.abs(pt.P[:, :, 2].mean(axis=1) - z_lim)))
    while r_spine < R_p - 3 and float(pt.P[r_spine, :, 2].max()) + 0.02 >= float(core.J("Spine1")[2]) - 1e-4:
        r_spine += 1
    pt.cloth = {"start": r_spine, "stiff": 0.88, "layer": 2}
    pt.no_conform = True
    if custom_pbr is not None:
        pt.custom_pbr_fn = custom_pbr
    return pt


# ===========================================================================================================
# 4. TIER SPECIFICATIONS & 14 SYMMETRIC M+F WARDROBE BUILDERS (`84M + 84F = 168` PIECES)
# ===========================================================================================================

TIER_SPECS: List[Tuple[str, float, str, Optional[Dict[str, str]], bool]] = [
    # (tier_id, share, label, hold_dict, beard_none_on_male)
    ("blitrit_plantation_thrall",   0.150000, "Shim Blïtrit Blood-Reed Plantation Thrall",                   {"R": "vth_blitrit_harvest_sickle"}, False),
    ("nazar_salvage_chaingang",     0.130000, "Nazar Ruin-Quarry Salvage Chain-Gang",                        {"R": "msh_arena_lead_sling"}, False),
    ("solstice_altar_captive",      0.065000, "Solstice Sun-Altar Ceremonial Sacrifice Captive",             None, False),
    ("galley_oar_thrall",           0.100000, "Ring Sea Bireme Galley Oar-Thrall",                           {"R": "vth_chitin_bireme_sweep_oar"}, False),
    ("span_bone_myrmillo",          0.075000, "Span Mound-Arena Bone & Copper Myrmillo",                     {"R": "msh_arena_span_bone_gladius", "L": "msh_izani_legion_scutum"}, True),
    ("drum_cauldron_pitfighter",    0.075000, "Drum Cauldron Arcology Scrap-Pitfighter",                     {"R": "msh_voth_drum_rail_sword", "L": "msh_voth_drum_door_shield"}, True),
    ("arena_retiarius_netter",      0.065000, "Arena Hill Galerus & Net Retiarius",                          {"R": "msh_arena_retiarius_trident", "L": "cap_retiarius_weighted_castnet"}, False),
    ("arena_champion",              0.040000, "Undefeated Laurel-Crowned Arena Champion",                    {"R": "iziz_ornate_sword", "L": "msh_centurion_shield"}, True),
    ("slave_catcher",               0.065000, "Frontier Coffle-Whip Slave-Catcher",                          {"R": "msh_slave_catcher_man_catcher"}, False),
    ("licensed_bounty_hunter",      0.055000, "Chartered Vothic-Warrant Bounty Hunter",                      {"R": "msh_bounty_revolving_pepperbox_carbine"}, True),
    ("wingman_arcology_thrall",     0.080000, "Wing Arcology Steel-Cutting & River-Barge Thrall",            {"R": "cap_wingman_quarry_wedge_hammer"}, True),
    ("voth_chitin_galley_overseer", 0.050000, "Vothic Chitin-Galley Murex & Whistle Deck-Overseer",          {"R": "vth_azoth_braided_slave_whip"}, False),
    ("azoth_runaway_maroon",        0.050000, "Azoth Runaway Maroon Rebel Bound for Tallwalls",              {"R": "msh_voth_azoth_macahuitl_greatsword"}, False),
    ("boss_iron_collar_bf03",       0.000000, 'Warlord "Iron-Collar" · Nazar Chain-Breakers (BF-03)',        {"R": "msh_voth_drum_rivet_flail_maul", "L": "msh_voth_drum_tower_panel_shield"}, False),
]


def build_captives_tiers_for_sex(sex: str, tier_filter: Optional[Sequence[str]] = None) -> List[Dict[str, Any]]:
    want = set(tier_filter) if tier_filter else {t[0] for t in TIER_SPECS}
    entries: List[Dict[str, Any]] = []
    is_f = (sex == "f")
    a, b, up, bk, left = head_frame()
    fwd = -bk
    z_pec = 0.68 * core.CHEST + 0.32 * core.WAIST

    iron_p = P("cap_fetter_iron", 0.04, [B("top", 0.0, 0.02, "solid", "cap_rust_chain")], fabric="metal.iron")
    rust_p = P("cap_rust_chain", 0.05, fabric="metal.iron")
    hemp_p = P("cap_hemp", 0.07, [B("bottom", 0.0, 0.05, "cap_pat_reed", "cap_blitrit", "cap_hemp", 0.14)], fabric="cloth.weave.burlap")
    ox_ban_p = P("cap_blood_leather", 0.05, fabric="leather.cuir_bouilli")

    # -------------------------------------------------------------------------------------------------------
    # 1. blitrit_plantation_thrall — Coarse sackcloth, Blïtrit purple wraps, forged iron neck-ring w/ Vothic diamond
    # -------------------------------------------------------------------------------------------------------
    if "blitrit_plantation_thrall" in want:
        gid_h = f"cap_{sex}_blitrit_reed_hat"
        reed_p = P("oat", 0.06, [B("bottom", 0.0, 0.05, "cap_pat_reed", "cap_blitrit_hi", "oat", 0.14)], fabric="straw.reed.plaited")
        rhat_cap = _spherical_skull_bowl(f"{gid_h}_skullcap", reed_p, f_brow=0.635, f_low=-0.09, ease=0.019)
        rhat_cone = conical_hat(f"{gid_h}_kasa", reed_p, f_base=0.65, f_top=1.20, r_base=0.28, rows=9, n=40)
        entries.append(compile_cap_piece(gid_h, "Woven Shim Blood-Reed Plantation Sun Hat", "head", [rhat_cap, rhat_cone], covers_hair=True))

        gid_t = f"cap_{sex}_blitrit_collar_harness"
        smock = torso_tube(f"{gid_t}_sackcloth", core.WAIST - 0.062, core.TOP - 0.010, ease=0.021, paint=hemp_p, n=46, rows=15)
        smock.custom_pbr_fn = pbr_blitrit_stained_sackcloth(wick_start=0.55)
        slvs1 = _cap_sleeves(gid_t, hemp_p, end="cap")
        _pre_expand_trunk_for_sleeves(smock, slvs1)
        t_col = _snug_neck_shackle(
            f"{gid_t}_iron_collar", iron_p,
            custom_pbr=pbr_vothic_stamped_metal("#30333a", "#c8b89a", "shim", metallic=0.90, roughness=0.36, is_disc=False),
        )
        t_cord = _proud_crossed_sash(
            f"{gid_t}_reed_strap",
            P("cap_blitrit", 0.06, [B("bottom", 0.0, 0.02, "solid", "cap_hemp")], fabric="cloth.weave.burlap"),
            [smock, t_col], width=0.056, clearance=0.0108,
        )
        t_belt = _proud_belt(f"{gid_t}_rope_girdle", core.WAIST - 0.046, core.WAIST + 0.026, hemp_p, [smock, t_cord], extra_kilt_ease=0.014)
        t_tag = _chest_medallion(f"{gid_t}_estate_tally", [smock, t_cord], chest_front(z_pec, 0.024), 0.026, iron_p, thick=0.015, n=12)
        t_tag.custom_pbr_fn = pbr_vothic_stamped_metal("#34373e", "#dfd2ba", "blitrit", metallic=0.91, roughness=0.32, is_disc=True)
        t1_parts = [smock, *slvs1, t_col, t_cord, t_belt, t_tag]
        entries.append(compile_cap_piece(gid_t, "Coarse Sackcloth Tunic & Vothic-Stamped Iron Neck-Ring", "torso", t1_parts))

        gid_g = f"cap_{sex}_blitrit_wrist_binds"
        sap_wrap = P("cap_blitrit_hi", 0.06, [B("top", 0.0, 0.03, "solid", "cap_hemp")], fabric="cloth.weave.burlap")
        entries.append(compile_cap_piece(
            gid_g, "Blïtrit Purple Dye-Stained Forearm Bindings", "gloves",
            _wrist_wraps_28(gid_g, sap_wrap, f0=0.48, f1=0.96, ease=0.0135, custom_pbr=pbr_blitrit_stained_sackcloth(wick_start=0.22)),
        ))

        gid_l = f"cap_{sex}_blitrit_loin_kilt"
        entries.append(compile_cap_piece(
            gid_l, "Blïtrit Purple Sap-Stained Coarse Sackcloth Kilt", "legs",
            _captive_kilt(gid_l, hemp_p, core.KNEE + 0.05, flare=0.075, custom_pbr=pbr_blitrit_stained_sackcloth(wick_start=0.38)),
            legged=False,
        ))

        gid_f = f"cap_{sex}_blitrit_marsh_sandals"
        entries.append(compile_cap_piece(
            gid_f, "Blïtrit-Crusted Woven Rush Marsh Sandals", "feet",
            sandal(gid_f, P("cap_blitrit", 0.07), P("oat", 0.06, fabric="straw.reed.plaited"), guard=False, laces=2),
        ))

        gid_b = f"cap_{sex}_blitrit_reed_sheaf"
        pad1, p_out1 = _two_surface_dorsal_pad(gid_b, hemp_p, host_torso=[smock, t_cord])
        sheaf = horn(
            f"{gid_b}_sheaf",
            [p_out1 - up * 0.13 + BACK_DIR * 0.022, p_out1 + up * 0.17 + BACK_DIR * 0.032],
            0.064, 0.078,
            P("oat", 0.06, [B("bottom", 0.0, 0.09, "solid", "cap_blitrit_hi"), B("top", 0.0, 0.04, "solid", "cap_blitrit")], fabric="straw.reed.plaited"),
            n=14, rows=8, rigid_joint="Spine2",
        )
        entries.append(compile_cap_piece(gid_b, "Harvested Shim Blood-Reed Dorsal Sheaf", "back", _mark_rigid_dorsal([pad1, sheaf])))

    # -------------------------------------------------------------------------------------------------------
    # 2. nazar_salvage_chaingang — Ruins of Nazar thrall in patched Ancient polymer canvas & iron wrist-shackles
    # -------------------------------------------------------------------------------------------------------
    if "nazar_salvage_chaingang" in want:
        gid_h = f"cap_{sex}_nazar_convict_band"
        poly_p = P("cap_poly_canvas", 0.06, [
            B("bottom", 0.0, 0.04, "cap_pat_ship", "cap_poly_patch", "cap_poly_canvas", 0.16),
        ], [PN(0.0, 1.0, "cap_pat_ship", "cap_slag_ash", "cap_poly_canvas", 0.22)], fabric="cloth.canvas.oiled")
        cb = head_rings(f"{gid_h}_headband", 0.66, 0.74, 0.0042, poly_p, n=36, rows=5)
        cb.rigid_joint = "Head"
        entries.append(compile_cap_piece(gid_h, "Slag-Dusted Nazar Polymer-Canvas Convict Sweatband", "head", [cb], covers_hair=False))

        gid_t = f"cap_{sex}_nazar_shackle_yoke"
        nz_smock = torso_tube(f"{gid_t}_poly_vest", core.WAIST - 0.062, core.TOP - 0.010, ease=0.022, paint=poly_p, n=46, rows=15)
        nz_slvs = _cap_sleeves(gid_t, poly_p, end="elbow")
        _pre_expand_trunk_for_sleeves(nz_smock, nz_slvs)
        nz_col = _snug_neck_shackle(
            f"{gid_t}_shackle_ring", iron_p,
            custom_pbr=pbr_vothic_stamped_metal("#2f3238", "#c8b89a", "nazar", metallic=0.90, roughness=0.37, is_disc=False),
        )
        nz_chains = _proud_crossed_sash(f"{gid_t}_chain_x", iron_p, [nz_smock, nz_col], width=0.052, clearance=0.0108)
        nz_belt = _proud_belt(f"{gid_t}_iron_girdle", core.WAIST - 0.044, core.WAIST + 0.028, iron_p, [nz_smock, nz_chains], extra_kilt_ease=0.015)
        nz_lock = _chest_medallion(f"{gid_t}_padlock", [nz_smock, nz_chains], chest_front(z_pec, 0.024), 0.026, rust_p, thick=0.016, n=12)
        nz_lock.custom_pbr_fn = pbr_vothic_stamped_metal("#3c3028", "#d8c8ad", "nazar", metallic=0.88, roughness=0.40, is_disc=True)
        t2_parts = [nz_smock, *nz_slvs, nz_col, nz_chains, nz_belt, nz_lock]
        entries.append(compile_cap_piece(gid_t, "Patched Ancient Polymer-Canvas Tunic & Nazar Shackle-Yoke", "torso", t2_parts))

        gid_g = f"cap_{sex}_nazar_iron_manacles"
        entries.append(compile_cap_piece(
            gid_g, "Heavy Forged Iron Nazar Wrist-Shackles", "gloves",
            _wrist_wraps_28(gid_g, iron_p, f0=0.64, f1=0.95, ease=0.014, custom_pbr=pbr_vothic_stamped_metal("#32353b", "#b9ab94", "tzun", metallic=0.91, roughness=0.35)),
        ))

        gid_l = f"cap_{sex}_nazar_convict_trousers"
        entries.append(compile_cap_piece(gid_l, "Patched Ancient Polymer-Canvas Nazar Convict Trousers", "legs", _captive_trousers(gid_l, poly_p, cuff=core.ANKLE + 0.065), legged=True))

        gid_f = f"cap_{sex}_nazar_fetter_sandals"
        entries.append(compile_cap_piece(gid_f, "Iron Ankle-Fetter Nazar Quarry Sandals", "feet", sandal(gid_f, iron_p, P("leather", 0.06), guard=False, laces=2, strap_paint2=iron_p)))

        gid_b = f"cap_{sex}_nazar_slag_hod"
        pad2, p_out2 = _two_surface_dorsal_pad(gid_b, poly_p, host_torso=[nz_smock, nz_chains])
        hod = _seat_blob_on_pad(
            f"{gid_b}_hod_box", p_out2, (0.20, 0.082, 0.23),
            P("cap_slag_ash", 0.06, [B("top", 0.0, 0.04, "solid", "cap_rust_chain")], fabric="armor.salvage.tread_plate"),
        )
        entries.append(compile_cap_piece(gid_b, "Riveted Scrap-Iron Nazar Ruin-Slag Hod", "back", _mark_rigid_dorsal([pad2, hod])))

    # -------------------------------------------------------------------------------------------------------
    # 3. solstice_altar_captive — Ceremonial white Sunboll-cotton sacrifice tunic w/ marigold cord & chalked mark
    # -------------------------------------------------------------------------------------------------------
    if "solstice_altar_captive" in want:
        gid_h = f"cap_{sex}_solstice_garland_wreath"
        wr = head_rings(
            f"{gid_h}_headband", 0.66, 0.74, 0.0042,
            P("cap_marigold", 0.05, [B("bottom", 0.0, 0.03, "beads", "gold", "cap_sacred_red", 0.025)], fabric="cloth.silk.slub"),
            n=36, rows=5,
        )
        wr.rigid_joint = "Head"
        entries.append(compile_cap_piece(gid_h, "Marigold & Gilded Bronze Solstice Altar Wreath", "head", [wr], covers_hair=False))

        gid_t = f"cap_{sex}_solstice_sacred_pectoral"
        sunboll_p = P("cap_altar_chalk", 0.04, [B("bottom", 0.0, 0.05, "solid", "cap_sacred_red")], fabric="cloth.cotton.muslin")
        sc_tunic = torso_tube(f"{gid_t}_sunboll_tunic", core.WAIST - 0.062, core.TOP - 0.010, ease=0.020, paint=sunboll_p, n=46, rows=16)
        sc_tunic.custom_pbr_fn = pbr_solstice_chalked_sunboll_tunic()
        sc_slvs = _cap_sleeves(gid_t, sunboll_p, end="cap")
        _pre_expand_trunk_for_sleeves(sc_tunic, sc_slvs)
        sc_ring = _snug_neck_shackle(f"{gid_t}_gilt_collar", P("gold", 0.02, fabric="metal.gold"))
        sc_sash = _proud_crossed_sash(
            f"{gid_t}_garland_cord",
            P("cap_marigold", 0.05, [B("top", 0.0, 0.02, "solid", "cap_sacred_red")], fabric="cloth.silk.golden_cable"),
            [sc_tunic, sc_ring], width=0.058, clearance=0.0108,
        )
        sc_belt = _proud_belt(
            f"{gid_t}_crimson_girdle", core.WAIST - 0.044, core.WAIST + 0.026,
            P("cap_sacred_red", 0.04, [B("top", 0.0, 0.02, "solid", "gold")], fabric="cloth.silk"),
            [sc_tunic, sc_sash], extra_kilt_ease=0.014,
        )
        sc_disc = _chest_medallion(f"{gid_t}_altar_mirror", [sc_tunic, sc_sash], chest_front(z_pec, 0.024), 0.032, P("gold", 0.02, fabric="metal.gold"), thick=0.014, n=14)
        t3_parts = [sc_tunic, *sc_slvs, sc_ring, sc_sash, sc_belt, sc_disc]
        entries.append(compile_cap_piece(gid_t, "Ceremonial White Sunboll-Cotton Sacrifice Tunic & Marigold Cord", "torso", t3_parts))

        gid_g = f"cap_{sex}_solstice_gilt_cuffs"
        gilt_cuff_p = P("gold", 0.02, [B("bottom", 0.0, 0.03, "solid", "cap_sacred_red")], fabric="metal.gold")
        entries.append(compile_cap_piece(gid_g, "Gilded Bronze Solstice Altar Manacles", "gloves", _wrist_wraps_28(gid_g, gilt_cuff_p, f0=0.66, f1=0.94, ease=0.013)))

        gid_l = f"cap_{sex}_solstice_altar_skirt"
        entries.append(compile_cap_piece(
            gid_l, "Pleated Sunboll-Cotton & Crimson Solstice Sacrifice Kilt", "legs",
            _captive_kilt(gid_l, sunboll_p, core.KNEE + 0.03, flare=0.078, custom_pbr=pbr_solstice_chalked_sunboll_tunic()),
            legged=False,
        ))

        gid_f = f"cap_{sex}_solstice_cord_sandals"
        entries.append(compile_cap_piece(gid_f, "Gilded Cord & Crimson-Leather Altar Sandals", "feet", sandal(gid_f, P("cap_sacred_red", 0.05), P("gold", 0.03, fabric="metal.gold"), guard=False, laces=2)))

        gid_b = f"cap_{sex}_solstice_tablet_yoke"
        pad3, p_out3 = _two_surface_dorsal_pad(gid_b, P("cap_sacred_red", 0.04, fabric="cloth.silk"), host_torso=[sc_tunic, sc_sash])
        stele = _seat_blob_on_pad(f"{gid_b}_sun_tablet", p_out3, (0.18, 0.048, 0.24), sunboll_p, dz=0.015)
        stele.custom_pbr_fn = pbr_solstice_chalked_sunboll_tunic()
        entries.append(compile_cap_piece(gid_b, "Consecrated Solstice Sun-Votive Dorsal Tablet", "back", _mark_rigid_dorsal([pad3, stele])))

    # -------------------------------------------------------------------------------------------------------
    # 4. galley_oar_thrall — Salt-bleached loin-kilt, heavy bronze rowing manacles & leather oar-pad
    # -------------------------------------------------------------------------------------------------------
    if "galley_oar_thrall" in want:
        gid_h = f"cap_{sex}_galley_sweat_rag"
        rag_p = P("cap_salt_linen", 0.06, [B("bottom", 0.0, 0.04, "stripes", "deepsea", "cap_salt_linen", 0.03)], fabric="cloth.linen.sea")
        gsr_cap = _spherical_skull_bowl(f"{gid_h}_bandana", rag_p, f_brow=0.635, f_low=-0.09, ease=0.019)
        gsr_fold = crown_band(f"{gid_h}_knotband", rag_p, f0=0.635, f1=0.76, ease=0.0205, flare=0.005, rows=5, n=38)
        entries.append(compile_cap_piece(gid_h, "Salt-Bleached Galley Rower Bandana Rag", "head", [gsr_cap, gsr_fold], covers_hair=True))

        gid_t = f"cap_{sex}_galley_bench_harness"
        v_bronze = P("verdigris", 0.04, [B("top", 0.0, 0.02, "solid", "bronze")], fabric="metal.bronze.verdigris")
        gl_col = _snug_neck_shackle(f"{gid_t}_bronze_collar", v_bronze)
        host_4 = [torso_tube(f"{gid_t}_bandeau", core.SHOULDER - 0.048, core.CHEST - 0.105, 0.0155, rag_p, n=48, rows=9), gl_col] if is_f else [gl_col]
        gl_pad = _proud_crossed_sash(f"{gid_t}_oar_pad", P("saddle", 0.06, [B("top", 0.0, 0.02, "solid", "bronze")], fabric="leather.cuir_bouilli"), host_4, width=0.070, clearance=0.0110, bare_trunk=True)
        gl_belt = _proud_belt(f"{gid_t}_tar_belt", core.WAIST - 0.044, core.WAIST + 0.028, P("cap_tar_canvas", 0.06, fabric="leather.cuir_bouilli"), host_4 + [gl_pad], bare_trunk=True, extra_kilt_ease=0.014)
        t4_parts = host_4 + [gl_pad, gl_belt]
        entries.append(compile_cap_piece(gid_t, "Verdigris Bench-Collar & Heavy Leather Oar-Pad Harness", "torso", t4_parts, open_torso=True))

        gid_g = f"cap_{sex}_galley_oar_wraps"
        entries.append(compile_cap_piece(
            gid_g, "Heavy Bronze Rowing Manacles & Pitch-Leather Wraps", "gloves",
            _wrist_wraps_28(gid_g, v_bronze, f0=0.58, f1=0.95, ease=0.014),
        ))

        gid_l = f"cap_{sex}_galley_breech_kilt"
        salt_k_p = P("cap_salt_linen", 0.06, [
            B("bottom", 0.0, 0.06, "cap_pat_alkali", "cap_tar_canvas", "cap_salt_linen", 0.14),
        ], [PN(0.0, 1.0, "cap_pat_alkali", "cap_salt_linen", "sealinen", 0.18)], fabric="cloth.linen.sea")
        entries.append(compile_cap_piece(gid_l, "Salt-Bleached Sailcloth Galley Loin-Kilt", "legs", _captive_kilt(gid_l, salt_k_p, core.KNEE + 0.05, flare=0.075), legged=False))

        gid_f = f"cap_{sex}_galley_deck_sandals"
        entries.append(compile_cap_piece(gid_f, "Bronze-Shackled Coir Bireme Deck Sandals", "feet", sandal(gid_f, P("cap_tar_canvas", 0.07), v_bronze, guard=False, laces=2)))

        gid_b = f"cap_{sex}_galley_chain_gourd"
        pad4, p_out4 = _two_surface_dorsal_pad(gid_b, P("cap_tar_canvas", 0.06, fabric="leather.cuir_bouilli"), host_torso=t4_parts)
        coil = rosette(f"{gid_b}_chain_coil", p_out4 + BACK_DIR * 0.008, BACK_DIR, left, 0.092, v_bronze, n=14, thick=0.022, rigid_joint="Spine2")
        gourd = _seat_blob_on_pad(f"{gid_b}_water_gourd", p_out4, (0.090, 0.068, 0.115), P("ochre", 0.05, fabric="leather.cuir_bouilli"), dx=0.045, dz=-0.055, sink=0.001)
        entries.append(compile_cap_piece(gid_b, "Coiled Bronze Rowing-Bench Chain & Ration Gourd", "back", _mark_rigid_dorsal([pad4, coil, gourd])))

    # -------------------------------------------------------------------------------------------------------
    # 5. span_bone_myrmillo — Sculpted crested arena helm, articulated manica, calcined bone-paste greaves
    # -------------------------------------------------------------------------------------------------------
    if "span_bone_myrmillo" in want:
        gid_h = f"cap_{sex}_span_myrmillo_helm"
        bone_p = P("cap_span_bone", 0.04, [B("bottom", 0.0, 0.04, "solid", "cap_span_copper")], fabric="armor.lamellar.horn")
        cop_p = P("cap_span_copper", 0.03, [B("top", 0.0, 0.03, "dentils", "cap_span_bone", "cap_span_copper", 0.025)], fabric="metal.bronze")
        m_helm = _outside_in_solidified_visor_helm(gid_h, bone_p, cop_p, cop_p, crest_paint=bone_p, brim_width=0.046)
        entries.append(compile_cap_piece(gid_h, "Span Sculpted Crested Bone & Copper Myrmillo Helm", "head", m_helm, covers_hair=True, covers_face=True))

        gid_t = f"cap_{sex}_span_myrmillo_harness"
        host_5 = [torso_tube(f"{gid_t}_bandeau", core.SHOULDER - 0.048, core.CHEST - 0.105, 0.0155, ox_ban_p, n=48, rows=9)] if is_f else []
        m_sash = _proud_crossed_sash(f"{gid_t}_baldric", cop_p, host_5, width=0.068, clearance=0.0108, bare_trunk=True)
        m_belt = _proud_belt(f"{gid_t}_balteus", core.WAIST - 0.046, core.WAIST + 0.030, cop_p, host_5 + [m_sash], bare_trunk=True, extra_kilt_ease=0.014)
        m_pR = _cap_pauldron_single(f"{gid_t}_manica_pauldron_R", R, cop_p, trim_paint=bone_p, lames=4, ease=0.012, dr=0.003)
        m_boss = _chest_medallion(f"{gid_t}_pectoral", host_5 + [m_sash], chest_front(z_pec, 0.022), 0.038, cop_p, thick=0.016, n=14)
        t5_parts = host_5 + [m_sash, m_belt, m_boss] + m_pR
        entries.append(compile_cap_piece(gid_t, "Span Articulated Manica Shoulder-Guard & Copper Balteus", "torso", t5_parts, open_torso=True))

        gid_g = f"cap_{sex}_span_bone_manica"
        entries.append(compile_cap_piece(gid_g, "Articulated Bone-Paste & Copper Arena Manica Arm-Guards", "gloves", sculpted_vambraces(gid_g, bone_p, trim_paint=cop_p, couter=True, ease=0.014)))

        gid_l = f"cap_{sex}_span_subligaculum"
        sub_p = P("crimson", 0.05, [
            B("bottom", 0.0, 0.06, "dentils", "cap_span_bone", "cap_span_copper", 0.03),
        ], [PN(0.0, 1.0, "bone_lamellar", "cap_span_bone", "crimson", 0.18)], fabric="leather.pteruges.studded")
        entries.append(compile_cap_piece(gid_l, "Crimson & Calcined-Bone Pteruges Subligaculum", "legs", _captive_kilt(gid_l, sub_p, core.KNEE + 0.05, flare=0.078), legged=False))

        gid_f = f"cap_{sex}_span_greave_sandals"
        entries.append(compile_cap_piece(
            gid_f, "Calcined Bone-Paste Ocrea-Greaves & Arena Sandals", "feet",
            [sandal(gid_f, ox_ban_p, cop_p, guard=False, laces=2), sculpted_greaves(f"{gid_f}_grv", bone_p, trim_paint=cop_p, poleyn=True, ease=0.014)],
        ))

        gid_b = f"cap_{sex}_span_scutum_rack"
        pad5, p_out5 = _two_surface_dorsal_pad(gid_b, cop_p, host_torso=t5_parts)
        scutum = _seat_blob_on_pad(f"{gid_b}_bone_scutum", p_out5, (0.24, 0.048, 0.30), bone_p, dz=0.015, n=14, rows=7)
        entries.append(compile_cap_piece(gid_b, "Curved Calcined-Bone & Copper Trophy Scutum", "back", _mark_rigid_dorsal([pad5, scutum])))

    # -------------------------------------------------------------------------------------------------------
    # 6. drum_cauldron_pitfighter — Scrap-Vothic tyre-and-barrel pauldron, iron cage-helm w/ dripping ash-white diamond
    # -------------------------------------------------------------------------------------------------------
    if "drum_cauldron_pitfighter" in want:
        gid_h = f"cap_{sex}_cauldron_cage_helm"
        pit_iron = P("cap_cauldron_pit", 0.05, [B("bottom", 0.0, 0.04, "solid", "cap_barrel_rust")], fabric="armor.salvage.tread_plate")
        c_helm = _outside_in_solidified_visor_helm(
            gid_h, pit_iron, pit_iron, rust_p, crest_paint=rust_p,
            custom_bowl_pbr=pbr_cauldron_ash_diamond_cage(),
            custom_visor_pbr=pbr_cauldron_ash_diamond_cage(),
        )
        entries.append(compile_cap_piece(gid_h, "Drum Cauldron Iron Cage-Helm w/ Dripping Ash-White Diamond", "head", c_helm, covers_hair=True, covers_face=True))

        gid_t = f"cap_{sex}_cauldron_scrap_harness"
        tyre_p = P("cap_tyre_rubber", 0.05, [B("bottom", 0.0, 0.03, "solid", "cap_barrel_rust")], fabric="rubber.tyre")
        barrel_p = P("cap_barrel_rust", 0.05, [B("top", 0.0, 0.03, "solid", "cap_ash_diamond")], fabric="armor.salvage.tread_plate")
        host_6 = [torso_tube(f"{gid_t}_bandeau", core.SHOULDER - 0.048, core.CHEST - 0.105, 0.0155, tyre_p, n=48, rows=9)] if is_f else []
        pit_gorg = _proud_shawl(f"{gid_t}_gorg", 0.094, tyre_p, host_6, drop=0.064, clearance=0.0100, bare_trunk=True)
        pit_sash = _proud_crossed_sash(f"{gid_t}_strap", ox_ban_p, host_6 + [pit_gorg], width=0.068, clearance=0.0108, bare_trunk=True)
        pit_belt = _proud_belt(f"{gid_t}_belt", core.WAIST - 0.046, core.WAIST + 0.030, barrel_p, host_6 + [pit_sash], bare_trunk=True, extra_kilt_ease=0.014)
        pit_pL = _cap_pauldron_single(f"{gid_t}_tyre_barrel_pauldron_L", L, barrel_p, trim_paint=tyre_p, lames=4, ease=0.013, dr=0.003)
        pit_pR = _cap_pauldron_single(f"{gid_t}_tyre_pauldron_R", R, tyre_p, trim_paint=barrel_p, lames=2, ease=0.012, dr=0.002)
        pit_med = _chest_medallion(f"{gid_t}_diamond_plate", host_6 + [pit_sash], chest_front(z_pec, 0.022), 0.036, barrel_p, thick=0.016, n=12)
        pit_med.custom_pbr_fn = pbr_cauldron_ash_diamond_cage()
        t6_parts = host_6 + [pit_gorg, pit_sash, pit_belt, pit_med] + pit_pL + pit_pR
        entries.append(compile_cap_piece(gid_t, "Scrap-Vothic Tyre-and-Barrel Pauldron & Cauldron Pit-Harness", "torso", t6_parts, open_torso=True))

        gid_g = f"cap_{sex}_cauldron_cestus_gauntlets"
        entries.append(compile_cap_piece(
            gid_g, "Scrap-Vothic Barrel-Steel Vambraces & Tyre Cestus Gauntlets", "gloves",
            _sealed_vambrace_gauntlets(gid_g, barrel_p, tyre_p, knuckle_paint=rust_p, couter_paint=barrel_p, f0=0.44, ease=0.015),
        ))

        gid_l = f"cap_{sex}_cauldron_pit_breeches"
        pit_br_p = P("cap_tar_canvas", 0.06, [
            B("bottom", 0.0, 0.05, "solid", "cap_barrel_rust"),
        ], [PN(0.0, 1.0, "cap_pat_ship", "cap_barrel_rust", "cap_tar_canvas", 0.22)], fabric="leather.cuir_bouilli")
        entries.append(compile_cap_piece(gid_l, "Oil-Scorched Quilted Leather Cauldron Pit-Breeches", "legs", _captive_trousers(gid_l, pit_br_p), legged=True))

        gid_f = f"cap_{sex}_cauldron_iron_stompers"
        entries.append(compile_cap_piece(gid_f, "Barrel-Iron Greaves & Drum Cauldron Pit-Stompers", "feet", _greave_boots(gid_f, tyre_p, barrel_p, barrel_p, rust_p, poleyn=True)))

        gid_b = f"cap_{sex}_cauldron_saw_buckler"
        pad6, p_out6 = _two_surface_dorsal_pad(gid_b, tyre_p, host_torso=t6_parts)
        saw = rosette(f"{gid_b}_buzz_buckler", p_out6 + up * 0.015 + BACK_DIR * 0.008, BACK_DIR, left, 0.145, barrel_p, n=18, thick=0.022, rigid_joint="Spine2")
        saw.custom_pbr_fn = pbr_cauldron_ash_diamond_cage()
        entries.append(compile_cap_piece(gid_b, "Serrated Drum Arcology Saw-Blade Pit Buckler", "back", _mark_rigid_dorsal([pad6, saw])))

    # -------------------------------------------------------------------------------------------------------
    # 7. arena_retiarius_netter — Sculpted high bronze galerus shoulder-shield, quilted subligaculum & ankle wraps
    # -------------------------------------------------------------------------------------------------------
    if "arena_retiarius_netter" in want:
        gid_h = f"cap_{sex}_retiarius_browband"
        ret_hb = head_rings(f"{gid_h}_headband", 0.66, 0.74, 0.0040, P("bronze", 0.03, [B("bottom", 0.0, 0.03, "solid", "verdigris")], fabric="metal.bronze"), n=36, rows=5)
        ret_hb.rigid_joint = "Head"
        entries.append(compile_cap_piece(gid_h, "Bronze Trident-Crested Retiarius Brow Circlet", "head", [ret_hb], covers_hair=False))

        gid_t = f"cap_{sex}_retiarius_galerus"
        gal_p = P("bronze", 0.03, [
            B("top", 0.0, 0.03, "solid", "verdigris"),
            B("bottom", 0.0, 0.03, "scales", "gold", "bronze", 0.03),
        ], fabric="metal.bronze")
        sea_ban_p = P("sealinen", 0.05, fabric="cloth.quilted.diamond")
        host_7 = [torso_tube(f"{gid_t}_bandeau", core.SHOULDER - 0.048, core.CHEST - 0.105, 0.0155, sea_ban_p, n=48, rows=9)] if is_f else []
        gal_parts = _retiarius_galerus_parts(gid_t, gal_p, host_7)
        r_sash = _proud_crossed_sash(f"{gid_t}_net_cord", sea_ban_p, host_7 + [gal_parts[0]], width=0.064, clearance=0.0108, bare_trunk=True)
        r_belt = _proud_belt(f"{gid_t}_balteus", core.WAIST - 0.044, core.WAIST + 0.028, P("cap_blood_leather", 0.05, [B("top", 0.0, 0.02, "solid", "bronze")], fabric="leather.cuir_bouilli"), host_7 + [r_sash], bare_trunk=True, extra_kilt_ease=0.014)
        t7_parts = host_7 + gal_parts + [r_sash, r_belt]
        entries.append(compile_cap_piece(gid_t, "Sculpted High Bronze Galerus Shoulder-Shield & Balteus", "torso", t7_parts, open_torso=True))

        gid_g = f"cap_{sex}_retiarius_manica_L"
        entries.append(compile_cap_piece(gid_g, "Sculpted Bronze Retiarius Vambraces & Net-Guard Couters", "gloves", sculpted_vambraces(gid_g, gal_p, couter=True, ease=0.014)))

        gid_l = f"cap_{sex}_retiarius_kilt"
        ret_k_p = P("sealinen", 0.05, [
            B("bottom", 0.0, 0.06, "solid", "verdigris"),
        ], [PN(0.0, 1.0, "diamond_quilt", "bronze", "sealinen", 0.16)], fabric="cloth.quilted.diamond")
        entries.append(compile_cap_piece(gid_l, "Quilted Sea-Linen & Bronze-Trimmed Retiarius Subligaculum", "legs", _captive_kilt(gid_l, ret_k_p, core.KNEE + 0.05, flare=0.078), legged=False))

        gid_f = f"cap_{sex}_retiarius_sandals"
        ank_wrap_p = P("sealinen", 0.05, [B("top", 0.0, 0.03, "solid", "bronze")], fabric="cloth.quilted")
        s_parts = list(sandal(gid_f, P("saddle", 0.05), P("bronze", 0.03, fabric="metal.bronze"), guard=False, laces=3))
        for s_side in (L, R):
            a_leg, k_leg = J(s_side + "Foot"), J(s_side + "Leg")
            aw = limb_tube(f"{gid_f}_anklewrap_{s_side[0]}", None, None, 0.013, ank_wrap_p, n=24, rows=6, ease_end=0.012, path=[a_leg + (k_leg - a_leg) * 0.08, a_leg + (k_leg - a_leg) * 0.34], bvh=core.BVH, rmax=0.095, role="cuff", side=s_side[0])
            s_parts.append(aw)
        entries.append(compile_cap_piece(gid_f, "Quilted Ankle-Wraps & High-Laced Arena Sandals", "feet", s_parts))

        gid_b = f"cap_{sex}_retiarius_cast_net"
        pad7, p_out7 = _two_surface_dorsal_pad(gid_b, gal_p, host_torso=t7_parts)
        net_bundle = horn(
            f"{gid_b}_folded_net",
            [p_out7 - left * 0.055 - up * 0.12 + BACK_DIR * 0.020, p_out7 + left * 0.055 + up * 0.14 + BACK_DIR * 0.028],
            0.054, 0.048, ret_k_p, n=12, rows=7, rigid_joint="Spine2",
        )
        entries.append(compile_cap_piece(gid_b, "Coiled Lead-Sinker Spare Retiarius Net Roll", "back", _mark_rigid_dorsal([pad7, net_bundle])))

    # -------------------------------------------------------------------------------------------------------
    # 8. arena_champion — Gilded bronze laurel-visor helm, embossed muscle-cuirass & crimson trophy pteruges
    # -------------------------------------------------------------------------------------------------------
    if "arena_champion" in want:
        gid_h = f"cap_{sex}_champion_cassid_helm"
        ch_gold = P("cap_champion_gold", 0.02, [
            B("bottom", 0.0, 0.04, "solid", "crimson"),
        ], [PN(0.0, 1.0, "cap_pat_court", "gold", "cap_champion_gold", 0.18)], fabric="metal.gold")
        pure_gold = P("gold", 0.02, fabric="metal.gold")
        ch_helm = _outside_in_solidified_visor_helm(
            gid_h, ch_gold, ch_gold, pure_gold,
            crest_paint=P("crimson", 0.04, [B("top", 0.0, 0.03, "rays", "gold", "crimson", 0.02)], fabric="cloth.velvet.cut"),
            brim_width=0.048, laurel_paint=pure_gold,
        )
        entries.append(compile_cap_piece(gid_h, "Gilded Bronze Laurel-Visor Arena Champion Helm", "head", ch_helm, covers_hair=True, covers_face=True))

        gid_t = f"cap_{sex}_champion_phalera_harness"
        ch_cuir = list(cuirass_plate(f"{gid_t}_cuir", ch_gold, trim_paint=pure_gold, style="musculata", z_bot=core.WAIST - 0.062, faulds=0, ease=0.024))
        ch_trunk = ch_cuir[0]
        ch_col = stand_collar(gid_t, pure_gold, high=0.030)
        ch_slvs = _cap_sleeves(gid_t, P("crimson", 0.04, [B("bottom", 0.0, 0.06, "solid", "gold")], fabric="cloth.velvet.cut"), end="elbow", ease=0.016, rows=9, n=26)
        _pre_expand_trunk_for_sleeves(ch_trunk, ch_slvs)
        ch_gorg = _proud_shawl(f"{gid_t}_gorg", 0.105, ch_gold, [ch_trunk], drop=0.075, clearance=0.0102)
        ch_sash = _proud_crossed_sash(f"{gid_t}_crimson_sash", P("crimson", 0.04, [B("top", 0.0, 0.02, "solid", "gold")], fabric="cloth.velvet.cut"), [ch_trunk, ch_gorg], width=0.070, clearance=0.0108)
        ch_belt = _proud_belt(f"{gid_t}_champion_belt", core.WAIST - 0.056, core.WAIST + 0.026, ch_gold, [ch_trunk, ch_sash], extra_kilt_ease=0.015)
        ph_l = _chest_medallion(f"{gid_t}_phalera_L", [ch_trunk, ch_gorg, ch_sash], chest_front(core.CHEST + 0.015, 0.032, x=0.052), 0.028, pure_gold, thick=0.014, n=12)
        ph_r = _chest_medallion(f"{gid_t}_phalera_R", [ch_trunk, ch_gorg, ch_sash], chest_front(core.CHEST + 0.015, 0.032, x=-0.052), 0.028, pure_gold, thick=0.014, n=12)
        ch_pld = (_cap_pauldron_single(f"{gid_t}_pld_L", L, ch_gold, trim_paint=pure_gold, lames=3, ease=0.022, dr=0.010)
                  + _cap_pauldron_single(f"{gid_t}_pld_R", R, ch_gold, trim_paint=pure_gold, lames=3, ease=0.022, dr=0.010))
        t8_parts = ch_cuir + [ch_col] + ch_slvs + [ch_gorg, ch_sash, ch_belt, ph_l, ph_r] + ch_pld
        entries.append(compile_cap_piece(gid_t, "Embossed Gilded Muscle-Cuirass & Victory Phalerae", "torso", t8_parts))

        gid_g = f"cap_{sex}_champion_scale_gauntlets"
        entries.append(compile_cap_piece(
            gid_g, "Sculpted Gilded Bronze Champion Vambraces & Gauntlets", "gloves",
            _sealed_vambrace_gauntlets(gid_g, ch_gold, P("crimson", 0.04, fabric="leather.polished"), knuckle_paint=pure_gold, couter_paint=ch_gold, f0=0.46, ease=0.0155),
        ))

        gid_l = f"cap_{sex}_champion_pteruges"
        ch_pt_p = P("crimson", 0.04, [
            B("bottom", 0.0, 0.07, "dentils", "gold", "crimson", 0.03),
        ], [PN(0.0, 1.0, "lorica_lames", "cap_champion_gold", "crimson", 0.18)], fabric="leather.pteruges.studded")
        entries.append(compile_cap_piece(gid_l, "Crimson Velvet & Gilded Trophy Pteruges War-Kilt", "legs", _captive_kilt(gid_l, ch_pt_p, core.KNEE + 0.03, flare=0.080), legged=False))

        gid_f = f"cap_{sex}_champion_greave_boots"
        entries.append(compile_cap_piece(gid_f, "Sculpted Gilded Laurel Ocrea-Greaves & Warboots", "feet", _greave_boots(gid_f, P("soot", 0.08), ch_gold, ch_gold, pure_gold, poleyn=True)))

        gid_b = f"cap_{sex}_champion_victory_mantle"
        vmantle = _cap_dorsal_cape(
            f"{gid_b}_mantle",
            P("crimson", 0.04, [B("bottom", 0.0, 0.06, "cap_pat_court", "cap_champion_gold", "crimson", 0.16)], fabric="cloth.velvet.cut"),
            host_torso=[ch_trunk, ch_gorg, ch_sash, ch_belt],
            z_bot=core.CROTCH - 0.10,
        )
        entries.append(compile_cap_piece(gid_b, "Gold-Bordered Crimson Velvet Arena Victor Mantle", "back", [vmantle]))

    # -------------------------------------------------------------------------------------------------------
    # 9. slave_catcher — Heavy oiled duster, studded brigandine & wide-brim tracker hat
    # -------------------------------------------------------------------------------------------------------
    if "slave_catcher" in want:
        gid_h = f"cap_{sex}_catcher_slouch_hat"
        sc_hide = P("cap_duster_hide", 0.05, [B("bottom", 0.0, 0.03, "beads", "brass", "cap_duster_hide", 0.03)], fabric="leather.cuir_bouilli")
        sc_bowl = _spherical_skull_bowl(f"{gid_h}_crown", sc_hide, f_brow=0.635, f_low=-0.09, ease=0.019)
        sc_brim = _weld_brim(f"{gid_h}_brim", sc_bowl, 0.64, 0.092, sc_hide, droop=0.022)
        sc_hband = crown_band(f"{gid_h}_band", P("cap_warrant_brass", 0.02, fabric="metal.brass"), f0=0.64, f1=0.74, ease=0.0205, flare=0.004, rows=4, n=38)
        entries.append(compile_cap_piece(gid_h, "Wide-Brim Oiled Leather Coffle-Tracker Slouch Hat", "head", [sc_bowl, sc_brim, sc_hband], covers_hair=True))

        gid_t = f"cap_{sex}_catcher_brigandine"
        sc_duster = torso_tube(
            f"{gid_t}_duster", core.KNEE - 0.050, core.TOP - 0.006, ease=0.024, paint=sc_hide,
            n=46, rows=23, hang_from=core.WAIST - 0.020, flare=0.105,
            group_below=core.CROTCH + 0.02, hull_from=core.WAIST - 0.015,
        )
        sc_duster.custom_pbr_fn = pbr_studded_duster_brigandine()
        sc_col = stand_collar(gid_t, sc_hide, high=0.032)
        sc_slvs = _cap_sleeves(gid_t, sc_hide, end="wrist", ease=0.016, ease_end=0.0075, rows=14, n=28)
        _pre_expand_trunk_for_sleeves(sc_duster, sc_slvs)
        sc_gorg = _proud_shawl(f"{gid_t}_gorg", 0.110, sc_hide, [sc_duster], drop=0.084, clearance=0.0102)
        sc_band = _proud_crossed_sash(f"{gid_t}_manacle_bandolier", iron_p, [sc_duster, sc_gorg], width=0.058, clearance=0.0108)
        sc_belt = _proud_belt(f"{gid_t}_belt", core.WAIST - 0.048, core.WAIST + 0.028, iron_p, [sc_duster, sc_band], clearance=0.0098)
        sc_pld = _cap_pauldron_single(f"{gid_t}_pld_L", L, iron_p, trim_paint=rust_p, lames=2, ease=0.022, dr=0.010)
        t9_parts = [sc_duster, sc_col] + sc_slvs + [sc_gorg, sc_band, sc_belt] + sc_pld
        entries.append(compile_cap_piece(gid_t, "Heavy Oiled Duster & Brass-Studded Brigandine", "torso", t9_parts))

        gid_g = f"cap_{sex}_catcher_whip_gauntlets"
        entries.append(compile_cap_piece(
            gid_g, "Studded Rawhide Coffle-Handler Gauntlets", "gloves",
            _sealed_vambrace_gauntlets(gid_g, sc_hide, P("saddle", 0.05, fabric="leather.buckskin"), knuckle_paint=iron_p, f0=0.48, ease=0.0155),
        ))

        gid_l = f"cap_{sex}_catcher_trail_trousers"
        tr_c_p = P("drabd", 0.05, [B("bottom", 0.0, 0.04, "solid", "cap_duster_hide")], fabric="cloth.canvas.oiled")
        entries.append(compile_cap_piece(gid_l, "Thorn-Proof Oiled Canvas Tracker Breeches", "legs", _captive_trousers(gid_l, tr_c_p), legged=True))

        gid_f = f"cap_{sex}_catcher_mud_boots"
        bt9 = list(boots(gid_f, P("soot", 0.08), sc_hide, top=0.38, ease_top=0.011, wraps=2, wrap_paint=P("saddle", 0.05)))
        for pt in bt9:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.0002)
        entries.append(compile_cap_piece(gid_f, "Hobnailed Marsh-Tracker Leather Boots", "feet", bt9))

        gid_b = f"cap_{sex}_catcher_shackle_rack"
        pad9, p_out9 = _two_surface_dorsal_pad(gid_b, sc_hide, host_torso=[sc_duster, sc_gorg, sc_band])
        fork_bar = horn(f"{gid_b}_mancatcher_shaft", [p_out9 - up * 0.13 + BACK_DIR * 0.012, p_out9 + up * 0.19 + BACK_DIR * 0.022], 0.022, 0.018, iron_p, n=10, rows=7, rigid_joint="Spine2")
        prong_ring = rosette(f"{gid_b}_collar_fork", p_out9 + up * 0.17 + BACK_DIR * 0.022, BACK_DIR, left, 0.082, iron_p, n=14, thick=0.016, rigid_joint="Spine2")
        entries.append(compile_cap_piece(gid_b, "Spare Iron Neck-Collars & Coffle Shackle Rack", "back", _mark_rigid_dorsal([pad9, fork_bar, prong_ring])))

    # -------------------------------------------------------------------------------------------------------
    # 10. licensed_bounty_hunter — Reinforced leather warrant-coat, brass Vothic warrant-badge & bandolier
    # -------------------------------------------------------------------------------------------------------
    if "licensed_bounty_hunter" in want:
        gid_h = f"cap_{sex}_bounty_sallet_helm"
        bh_steel = P("gunmetal" if "gunmetal" in C else "iron", 0.03, [B("bottom", 0.0, 0.03, "solid", "cap_warrant_brass")], fabric="metal.steel.brushed")
        bh_brass = P("cap_warrant_brass", 0.02, fabric="metal.brass")
        bh_helm = _outside_in_solidified_visor_helm(gid_h, bh_steel, bh_steel, bh_brass, brim_width=0.060)
        entries.append(compile_cap_piece(gid_h, "Brimmed Brushed-Steel Warrant Bailiff Slit-Sallet", "head", bh_helm, covers_hair=True, covers_face=True))

        gid_t = f"cap_{sex}_bounty_splint_duster"
        sc_hide10 = P("cap_duster_hide", 0.05, [B("bottom", 0.0, 0.06, "solid", "cap_warrant_brass")], fabric="cloth.oilskin.tarred_seams")
        bh_coat = torso_tube(
            f"{gid_t}_duster", core.KNEE - 0.055, core.TOP - 0.006, ease=0.025, paint=sc_hide10,
            n=46, rows=24, hang_from=core.WAIST - 0.020, flare=0.115,
            group_below=core.CROTCH + 0.02, hull_from=core.WAIST - 0.015,
        )
        bh_coat.custom_pbr_fn = pbr_studded_duster_brigandine()
        bh_col = stand_collar(gid_t, bh_steel, high=0.032)
        bh_slvs = _cap_sleeves(gid_t, sc_hide10, end="wrist", ease=0.016, ease_end=0.0075, rows=14, n=28)
        _pre_expand_trunk_for_sleeves(bh_coat, bh_slvs)
        bh_capelet = _proud_shawl(f"{gid_t}_capelet", 0.118, bh_steel, [bh_coat], drop=0.092, clearance=0.0102)
        bh_bandolier = _proud_crossed_sash(
            f"{gid_t}_warrant_bandolier",
            P("cap_warrant_wax", 0.04, [B("top", 0.0, 0.02, "solid", "cap_warrant_brass")], fabric="leather.cuir_bouilli"),
            [bh_coat, bh_capelet], width=0.062, clearance=0.0108,
        )
        bh_belt = _proud_belt(f"{gid_t}_bailiff_belt", core.WAIST - 0.048, core.WAIST + 0.028, bh_brass, [bh_coat, bh_bandolier], clearance=0.0098)
        bh_seal = _chest_medallion(f"{gid_t}_warrant_badge", [bh_coat, bh_capelet, bh_bandolier], chest_front(core.CHEST + 0.020, 0.036, x=0.055), 0.030, bh_brass, thick=0.014, n=12)
        bh_seal.custom_pbr_fn = pbr_vothic_stamped_metal("#d4a43c", "#42220e", "tzun voth", metallic=0.95, roughness=0.23, is_disc=True)
        bh_pld = (_cap_pauldron_single(f"{gid_t}_pld_L", L, bh_steel, trim_paint=bh_brass, lames=2, ease=0.022, dr=0.010)
                  + _cap_pauldron_single(f"{gid_t}_pld_R", R, bh_steel, trim_paint=bh_brass, lames=2, ease=0.022, dr=0.010))
        t10_parts = [bh_coat, bh_col] + bh_slvs + [bh_capelet, bh_bandolier, bh_belt, bh_seal] + bh_pld
        entries.append(compile_cap_piece(gid_t, "Reinforced Leather Warrant-Coat, Brass Vothic Badge & Bandolier", "torso", t10_parts))

        gid_g = f"cap_{sex}_bounty_steel_gauntlets"
        entries.append(compile_cap_piece(
            gid_g, "Sculpted Brushed-Steel Bailiff Vambraces & Gauntlets", "gloves",
            _sealed_vambrace_gauntlets(gid_g, bh_steel, sc_hide10, knuckle_paint=bh_brass, couter_paint=bh_steel, f0=0.46, ease=0.0155),
        ))

        gid_l = f"cap_{sex}_bounty_riding_breeches"
        bh_br_p = P("charcoal", 0.04, [B("bottom", 0.0, 0.04, "solid", "cap_warrant_brass")], fabric="cloth.wool.fulled")
        entries.append(compile_cap_piece(gid_l, "Charcoal Splint-Reinforced Warrant Riding Breeches", "legs", _captive_trousers(gid_l, bh_br_p), legged=True))

        gid_f = f"cap_{sex}_bounty_jackboots"
        entries.append(compile_cap_piece(gid_f, "Sculpted Steel Greaves & Chartered Bailiff Jackboots", "feet", _greave_boots(gid_f, P("soot", 0.08), P("repblack", 0.04, fabric="leather.polished"), bh_steel, bh_brass, poleyn=True)))

        gid_b = f"cap_{sex}_bounty_warrant_pack"
        pad10, p_out10 = _two_surface_dorsal_pad(gid_b, sc_hide10, host_torso=[bh_coat, bh_capelet, bh_bandolier])
        bolster = _seat_blob_on_pad(f"{gid_b}_bolo_case", p_out10, (0.19, 0.072, 0.18), sc_hide10, dz=-0.035)
        wtube = horn(f"{gid_b}_warrant_cylinder", [p_out10 - left * 0.088 + up * 0.065 + BACK_DIR * 0.022, p_out10 + left * 0.088 + up * 0.065 + BACK_DIR * 0.022], 0.030, 0.030, bh_brass, n=12, rows=6, rigid_joint="Spine2")
        wtube.custom_pbr_fn = pbr_vothic_stamped_metal("#d4a43c", "#6e181c", "voth", metallic=0.94, roughness=0.24)
        entries.append(compile_cap_piece(gid_b, "Wax-Sealed Brass Vothic Warrant Cylinder & Bolo Pack", "back", _mark_rigid_dorsal([pad10, bolster, wtube])))

    # -------------------------------------------------------------------------------------------------------
    # 11. wingman_arcology_thrall (NET-NEW) — Wing 416 km² steel-cutting & river-barge thrall
    # -------------------------------------------------------------------------------------------------------
    if "wingman_arcology_thrall" in want:
        w_leather = P("cap_welder_scorch", 0.06, [
            B("bottom", 0.0, 0.06, "solid", "cap_fetter_iron"),
        ], [PN(0.0, 1.0, "cap_pat_ship", "cap_slag_ember", "cap_welder_scorch", 0.22)], fabric="leather.foundry.pigskin")
        w_iron = P("cap_fetter_iron", 0.04, [B("bottom", 0.0, 0.03, "solid", "cap_slag_ember")], fabric="armor.salvage.tread_plate")
        w_canvas = P("cap_poly_canvas", 0.06, [B("bottom", 0.0, 0.04, "solid", "cap_welder_scorch")], fabric="cloth.canvas.duck.army")

        gid_h = f"cap_{sex}_wingman_slag_visor"
        w_helm = _outside_in_solidified_visor_helm(
            gid_h, w_leather, w_iron, rust_p, brim_width=0.038,
            custom_visor_pbr=pbr_vothic_stamped_metal("#34373e", "#d67a38", "ving", metallic=0.91, roughness=0.35),
        )
        entries.append(compile_cap_piece(gid_h, "Wing Arcology Eye-Slit Slag-Cutter Visor & Bullhide Hood", "head", w_helm, covers_hair=True, covers_face=True))

        gid_t = f"cap_{sex}_wingman_welder_apron"
        w_apron = torso_tube(
            f"{gid_t}_apron_coat", core.KNEE - 0.055, core.TOP - 0.010, ease=0.024, paint=w_leather,
            n=46, rows=22, hang_from=core.WAIST - 0.020, flare=0.090,
            group_below=core.CROTCH + 0.02, hull_from=core.WAIST - 0.015,
        )
        w_slvs = _cap_sleeves(gid_t, w_canvas, end="elbow")
        _pre_expand_trunk_for_sleeves(w_apron, w_slvs)
        w_col = _snug_neck_shackle(
            f"{gid_t}_wing_collar", w_iron,
            custom_pbr=pbr_vothic_stamped_metal("#2d3036", "#d8c8ad", "ving", metallic=0.91, roughness=0.35),
        )
        w_yoke = _proud_shawl(f"{gid_t}_slag_bib", 0.112, w_leather, [w_apron], drop=0.088, clearance=0.0102)
        w_sling = _proud_crossed_sash(f"{gid_t}_hawser_strap", w_iron, [w_apron, w_yoke], width=0.056, clearance=0.0108)
        w_belt = _proud_belt(f"{gid_t}_barge_belt", core.WAIST - 0.046, core.WAIST + 0.028, w_iron, [w_apron, w_sling], clearance=0.0096)
        t11_parts = [w_apron, *w_slvs, w_col, w_yoke, w_sling, w_belt]
        entries.append(compile_cap_piece(gid_t, "Scorched Bullhide Welder's Apron & Stamped Wing Iron Collar", "torso", t11_parts))

        gid_g = f"cap_{sex}_wingman_slag_gauntlets"
        entries.append(compile_cap_piece(
            gid_g, "Slag-Charred Pigskin Steel-Cutter Gauntlets", "gloves",
            _sealed_vambrace_gauntlets(gid_g, w_leather, w_leather, knuckle_paint=w_iron, f0=0.44, ease=0.0155),
        ))

        gid_l = f"cap_{sex}_wingman_barge_trousers"
        entries.append(compile_cap_piece(gid_l, "Slag-Spattered Heavy Duck River-Barge Trousers", "legs", _captive_trousers(gid_l, w_canvas), legged=True))

        gid_f = f"cap_{sex}_wingman_quay_boots"
        entries.append(compile_cap_piece(gid_f, "Steel-Toed Wing River-Barge Thrall Boots", "feet", _greave_boots(gid_f, P("soot", 0.08), w_leather, w_iron, rust_p, poleyn=False)))

        gid_b = f"cap_{sex}_wingman_hawser_pack"
        pad11, p_out11 = _two_surface_dorsal_pad(gid_b, w_leather, host_torso=[w_apron, w_yoke, w_sling])
        hawser = rosette(f"{gid_b}_barge_hawser", p_out11 + BACK_DIR * 0.010, BACK_DIR, left, 0.105, P("cap_sack_dark", 0.07, fabric="straw.reed.plaited"), n=16, thick=0.028, rigid_joint="Spine2")
        wedge_box = _seat_blob_on_pad(f"{gid_b}_slag_bucket", p_out11, (0.14, 0.062, 0.16), w_iron, dz=-0.045)
        entries.append(compile_cap_piece(gid_b, "Coiled River-Barge Hawser & Steel-Cutting Wedge Caddy", "back", _mark_rigid_dorsal([pad11, hawser, wedge_box])))

    # -------------------------------------------------------------------------------------------------------
    # 12. voth_chitin_galley_overseer (NET-NEW) — Murex-trimmed leather cuirass & whistle-gorget
    # -------------------------------------------------------------------------------------------------------
    if "voth_chitin_galley_overseer" in want:
        murex_p = P("cap_murex_deep", 0.04, [
            B("bottom", 0.0, 0.05, "cap_pat_blitrit", "cap_warrant_brass", "cap_murex_deep", 0.16),
        ], [PN(0.0, 1.0, "cap_pat_damask", "cap_warrant_brass", "cap_murex_deep", 0.22)], fabric="cloth.brocade.damask")
        ov_lth = P("cap_blood_leather", 0.04, [
            B("bottom", 0.0, 0.05, "solid", "cap_murex_deep"),
            B("top", 0.0, 0.03, "solid", "cap_warrant_brass"),
        ], [PN(0.0, 1.0, "cap_pat_blitrit", "cap_murex_deep", "cap_blood_leather", 0.20)], fabric="leather.cuir_bouilli")
        ov_brz = P("cap_warrant_brass", 0.03, fabric="metal.bronze")

        gid_h = f"cap_{sex}_overseer_deck_cap"
        ov_bowl = _spherical_skull_bowl(f"{gid_h}_cap", murex_p, f_brow=0.635, f_low=-0.09, ease=0.019)
        ov_visor = _weld_brim(f"{gid_h}_peak", ov_bowl, 0.64, 0.048, ov_lth, droop=0.016)
        ov_band = crown_band(f"{gid_h}_band", ov_brz, f0=0.64, f1=0.75, ease=0.0205, flare=0.004, rows=4, n=38)
        ov_badge = rosette(f"{gid_h}_cockade", a + (b - a) * 0.72 + fwd * 0.122, fwd, left, 0.018, ov_brz, n=12, thick=0.008, rigid_joint="Head")
        entries.append(compile_cap_piece(gid_h, "Murex-Trimmed Vothic Naval Taskmaster Peak-Cap", "head", [ov_bowl, ov_visor, ov_band, ov_badge], covers_hair=True))

        gid_t = f"cap_{sex}_overseer_whistle_cuirass"
        ov_cuir = torso_tube(f"{gid_t}_cuirass", core.WAIST - 0.062, core.TOP - 0.008, ease=0.023, paint=ov_lth, n=48, rows=16)
        ov_col = stand_collar(gid_t, murex_p, high=0.030)
        ov_slvs = _cap_sleeves(gid_t, murex_p, end="wrist", ease=0.016, ease_end=0.0075)
        _pre_expand_trunk_for_sleeves(ov_cuir, ov_slvs)
        ov_gorg = _proud_shawl(f"{gid_t}_whistle_gorget", 0.112, ov_brz, [ov_cuir], drop=0.086, clearance=0.0102)
        ov_gorg.custom_pbr_fn = pbr_vothic_stamped_metal("#b68638", "#3d124a", "almua", metallic=0.93, roughness=0.27)
        ov_sash = _proud_crossed_sash(f"{gid_t}_murex_baldric", murex_p, [ov_cuir, ov_gorg], width=0.062, clearance=0.0108)
        ov_belt = _proud_belt(f"{gid_t}_deck_belt", core.WAIST - 0.048, core.WAIST + 0.028, ov_brz, [ov_cuir, ov_sash], extra_kilt_ease=0.014)
        # Sculpted 3D bronze boatswain stroke-whistle hanging proud on chest gorget!
        p_wh = chest_front(core.CHEST + 0.030, 0.034, x=-0.032)
        whistle = horn(f"{gid_t}_boatswain_whistle", [p_wh + up * 0.028, p_wh - up * 0.024 + fwd * 0.008], 0.0085, 0.0120, ov_brz, n=10, rows=6, rigid_joint="Spine2")
        whistle.no_conform = True
        ov_pld = (_cap_pauldron_single(f"{gid_t}_pld_L", L, ov_lth, trim_paint=ov_brz, lames=2, ease=0.021, dr=0.009)
                  + _cap_pauldron_single(f"{gid_t}_pld_R", R, ov_lth, trim_paint=ov_brz, lames=2, ease=0.021, dr=0.009))
        t12_parts = [ov_cuir, ov_col, *ov_slvs, ov_gorg, ov_sash, ov_belt, whistle, *ov_pld]
        entries.append(compile_cap_piece(gid_t, "Murex-Trimmed Leather Naval Cuirass & Bronze Whistle-Gorget", "torso", t12_parts))

        gid_g = f"cap_{sex}_overseer_lash_bracers"
        entries.append(compile_cap_piece(
            gid_g, "Murex-Piped Leather & Bronze Whip-Master Bracers", "gloves",
            _sealed_vambrace_gauntlets(gid_g, ov_lth, murex_p, knuckle_paint=ov_brz, f0=0.46, ease=0.0155),
        ))

        gid_l = f"cap_{sex}_overseer_murex_breeches"
        entries.append(compile_cap_piece(gid_l, "Murex-Brocade & Sea-Wool Galley Overseer Breeches", "legs", _captive_trousers(gid_l, murex_p), legged=True))

        gid_f = f"cap_{sex}_overseer_deck_boots"
        bt12 = list(boots(gid_f, P("soot", 0.08), ov_lth, top=0.40, ease_top=0.012, cuff_paint=murex_p))
        for pt in bt12:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.0002)
        entries.append(compile_cap_piece(gid_f, "Salt-Waxed Murex-Cuffed Naval Deck Boots", "feet", bt12))

        gid_b = f"cap_{sex}_overseer_stroke_drum"
        pad12, p_out12 = _two_surface_dorsal_pad(gid_b, ov_lth, host_torso=[ov_cuir, ov_gorg, ov_sash])
        sdrum = horn(
            f"{gid_b}_cadence_drum",
            [p_out12 - left * 0.075 + BACK_DIR * 0.048, p_out12 + left * 0.075 + BACK_DIR * 0.048],
            0.052, 0.052, ov_brz, n=14, rows=6, rigid_joint="Spine2",
        )
        entries.append(compile_cap_piece(gid_b, "Bronze Oar-Cadence Stroke Drum & Spare Lash Rig", "back", _mark_rigid_dorsal([pad12, sdrum])))

    # -------------------------------------------------------------------------------------------------------
    # 13. azoth_runaway_maroon (NET-NEW) — Snapped iron collar, chiselled-out Vothic diamond breastplate, forest cloak
    # -------------------------------------------------------------------------------------------------------
    if "azoth_runaway_maroon" in want:
        camo_p = P("cap_camo_moss", 0.06, [
            B("bottom", 0.0, 0.05, "solid", "cap_blitrit"),
        ], [PN(0.0, 1.0, "cap_pat_reed", "cap_camo_fern", "cap_camo_moss", 0.22)], fabric="cloth.wool.fulled")
        mr_steel = P("cap_fetter_iron", 0.04, fabric="armor.republic.cuirass_steel")

        gid_h = f"cap_{sex}_maroon_canopy_hood"
        mr_cowl = _spherical_skull_bowl(f"{gid_h}_cowl", camo_p, f_brow=0.635, f_low=-0.095, ease=0.0195)
        mr_cowl.custom_pbr_fn = pbr_forest_camouflage_cloak()
        mr_band = crown_band(f"{gid_h}_blitrit_rag", P("cap_blitrit_hi", 0.06, fabric="cloth.weave.burlap"), f0=0.64, f1=0.75, ease=0.021, flare=0.005, rows=4, n=38)
        entries.append(compile_cap_piece(gid_h, "Tallwalls Forest-Camouflage Hood & Torn Blïtrit Headband", "head", [mr_cowl, mr_band], covers_hair=True))

        gid_t = f"cap_{sex}_maroon_chiselled_cuirass"
        mr_cuir = torso_tube(f"{gid_t}_breastplate", core.WAIST - 0.062, core.TOP - 0.012, ease=0.023, paint=mr_steel, n=48, rows=16)
        mr_cuir.custom_pbr_fn = pbr_maroon_chiselled_vothic_cuirass()
        mr_slvs = _cap_sleeves(gid_t, hemp_p, end="elbow")
        _pre_expand_trunk_for_sleeves(mr_cuir, mr_slvs)
        # Snapped open-front iron slave collar + broken dangling iron link at clavicle!
        mr_col = _snug_neck_shackle(f"{gid_t}_snapped_collar", iron_p, snapped_open_front=True)
        p_link = chest_front(core.TOP - 0.028, 0.024, x=0.042)
        broken_link = horn(f"{gid_t}_broken_link", [p_link, p_link - up * 0.038 + fwd * 0.008], 0.0075, 0.0065, iron_p, n=8, rows=5, rigid_joint="Spine2")
        broken_link.no_conform = True
        mr_sash = _proud_crossed_sash(f"{gid_t}_rebel_baldric", camo_p, [mr_cuir], width=0.058, clearance=0.0108)
        mr_belt = _proud_belt(f"{gid_t}_maroon_belt", core.WAIST - 0.046, core.WAIST + 0.028, ox_ban_p, [mr_cuir, mr_sash], extra_kilt_ease=0.014)
        t13_parts = [mr_cuir, *mr_slvs, mr_col, broken_link, mr_sash, mr_belt]
        entries.append(compile_cap_piece(gid_t, "Snapped Iron Collar & Chiselled-Out Vothic Diamond Breastplate", "torso", t13_parts))

        gid_g = f"cap_{sex}_maroon_rebel_wraps"
        entries.append(compile_cap_piece(
            gid_g, "Shattered-Manacle Cuff & Blïtrit-Stained Rebel Arm-Wraps", "gloves",
            _wrist_wraps_28(gid_g, hemp_p, f0=0.46, f1=0.96, ease=0.014, custom_pbr=pbr_blitrit_stained_sackcloth(wick_start=0.35)),
        ))

        gid_l = f"cap_{sex}_maroon_bush_trousers"
        bush_tr = _captive_trousers(gid_l, camo_p)
        entries.append(compile_cap_piece(gid_l, "Thorn-Patched Forest-Maroon Rebel Trousers", "legs", bush_tr, legged=True))

        gid_f = f"cap_{sex}_maroon_trail_boots"
        bt13 = list(boots(gid_f, P("cap_camo_bark", 0.06), P("saddle", 0.06, fabric="leather.buckskin"), top=0.36, ease_top=0.012, wraps=2, wrap_paint=hemp_p))
        for pt in bt13:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.0002)
        entries.append(compile_cap_piece(gid_f, "Quiet Buckskin Tallwalls Trail-Runner Boots", "feet", bt13))

        gid_b = f"cap_{sex}_maroon_camo_cloak"
        c_cloak = _cap_dorsal_cape(
            f"{gid_b}_cloak", camo_p,
            host_torso=[mr_cuir, mr_sash, mr_belt],
            z_bot=core.KNEE + 0.06,
            custom_pbr=pbr_forest_camouflage_cloak(),
        )
        entries.append(compile_cap_piece(gid_b, "Moss & Fern Forest-Camouflage Maroon Cloak", "back", [c_cloak]))

    # -------------------------------------------------------------------------------------------------------
    # 14. boss_iron_collar_bf03 (REBEL BOSS, share=0.0) — Forged broken-chain crown & inverted Vothic diamond cuirass
    # -------------------------------------------------------------------------------------------------------
    if "boss_iron_collar_bf03" in want:
        bf_steel = P("cap_fetter_iron", 0.03, [B("bottom", 0.0, 0.04, "solid", "cap_sacred_red")], fabric="armor.republic.cuirass_steel")
        bf_crimson = P("cap_sacred_red", 0.05, [B("bottom", 0.0, 0.04, "solid", "cap_fetter_iron")], fabric="cloth.wool.fulled")

        gid_h = f"cap_{sex}_boss_bf03_chain_crown"
        cr_skull = _spherical_skull_bowl(f"{gid_h}_cap", P("cap_tar_canvas", 0.05, fabric="leather.cuir_bouilli"), f_brow=0.65, f_low=-0.08, ease=0.0185)
        cr_raw = crown_band(f"{gid_h}_shackle_band_raw", bf_steel, f0=0.64, f1=0.79, ease=0.022, flare=0.005, rows=5, n=40)
        cr_coronet = pf.solidify_plate_grid(
            f"{gid_h}_shackle_crown", cr_raw.P[:, 4:37], pf.ensure_armor_metal(bf_steel, "metal.steel"),
            ref_origin=a + (b - a) * 0.55, thick=0.0044, rim_lip=0.0018, rigid_joint="Head", no_conform=True,
        )
        cr_coronet.custom_pbr_fn = pbr_vothic_stamped_metal("#2c2f36", "#d8e0e8", "nazar", metallic=0.94, roughness=0.28)
        # 5 upturned forged broken-chain link prongs around the warlord's shackle-crown!
        crown_parts: List[Part] = [cr_skull, cr_coronet]
        for idx_sp, az_sp in enumerate((-0.56, -0.28, 0.0, 0.28, 0.56)):
            d_sp = math.cos(az_sp) * fwd + math.sin(az_sp) * (-left)
            h_sp = 0.044 if idx_sp == 2 else (0.034 if idx_sp in (1, 3) else 0.026)
            p_base = a + (b - a) * 0.77 + d_sp * 0.116
            crown_parts.append(horn(
                f"{gid_h}_chain_prong_{idx_sp}",
                [p_base - up * 0.006, p_base + up * (0.55 * h_sp) + d_sp * 0.006, p_base + up * h_sp + d_sp * 0.002],
                0.0105, 0.0045, bf_steel, n=8, rows=6, rigid_joint="Head",
            ))
        entries.append(compile_cap_piece(gid_h, "Forged Broken-Chain Shackle Crown of BF-03", "head", crown_parts, covers_hair=True))

        gid_t = f"cap_{sex}_boss_bf03_inverted_cuirass"
        bf_cuir = list(cuirass_plate(f"{gid_t}_cuir", bf_steel, trim_paint=rust_p, style="musculata", z_bot=core.WAIST - 0.060, faulds=0, ease=0.025))
        bf_trunk = bf_cuir[0]
        bf_trunk.custom_pbr_fn = pbr_bf03_inverted_vothic_cuirass()
        bf_slvs = _cap_sleeves(gid_t, bf_crimson, end="wrist", ease=0.016, ease_end=0.0075)
        _pre_expand_trunk_for_sleeves(bf_trunk, bf_slvs)
        # Warlord's namesake massive forged iron trophy collar + crossed quarry-chain baldrics + heavy pauldrons
        bf_col = _snug_neck_shackle(
            f"{gid_t}_warlord_iron_collar", bf_steel,
            custom_pbr=pbr_vothic_stamped_metal("#282b32", "#e2e8f0", "nazar", metallic=0.95, roughness=0.25),
        )
        bf_gorg = _proud_shawl(f"{gid_t}_gorget", 0.112, bf_steel, [bf_trunk], drop=0.084, clearance=0.0102)
        bf_chain_sash = _proud_crossed_sash(f"{gid_t}_breaker_chains", rust_p, [bf_trunk, bf_gorg], width=0.066, clearance=0.0110)
        bf_belt = _proud_belt(f"{gid_t}_warlord_girdle", core.WAIST - 0.052, core.WAIST + 0.028, bf_steel, [bf_trunk, bf_chain_sash], extra_kilt_ease=0.016)
        bf_pld = (_cap_pauldron_single(f"{gid_t}_pld_L", L, bf_steel, trim_paint=rust_p, lames=4, ease=0.023, dr=0.010)
                  + _cap_pauldron_single(f"{gid_t}_pld_R", R, bf_steel, trim_paint=rust_p, lames=4, ease=0.023, dr=0.010))
        t14_parts = bf_cuir + bf_slvs + [bf_col, bf_gorg, bf_chain_sash, bf_belt] + bf_pld
        entries.append(compile_cap_piece(gid_t, "Inverted Vothic Diamond Steel Cuirass & Iron-Collar Gorget", "torso", t14_parts))

        gid_g = f"cap_{sex}_boss_bf03_shackle_gauntlets"
        entries.append(compile_cap_piece(
            gid_g, "Chain-Breaker Forged Shackle-Plate Gauntlets", "gloves",
            _sealed_vambrace_gauntlets(gid_g, bf_steel, ox_ban_p, knuckle_paint=rust_p, couter_paint=bf_steel, f0=0.44, ease=0.0155),
        ))

        gid_l = f"cap_{sex}_boss_bf03_breaker_breeches"
        bf_trw = _captive_trousers(gid_l, bf_crimson)
        bf_tas = hinged_tassets(gid_l, bf_steel, trim_paint=rust_p, lames=3, ease=0.024)
        entries.append(compile_cap_piece(gid_l, "Nazar Chain-Breaker Tasset-Armored War Breeches", "legs", [*bf_trw, *bf_tas], legged=True))

        gid_f = f"cap_{sex}_boss_bf03_iron_sabatons"
        entries.append(compile_cap_piece(gid_f, "Forged Quarry-Iron Greaves & Warlord Sabatons", "feet", _greave_boots(gid_f, P("soot", 0.08), bf_steel, bf_steel, rust_p, poleyn=True)))

        gid_b = f"cap_{sex}_boss_bf03_fetter_trophy"
        pad14, p_out14 = _two_surface_dorsal_pad(gid_b, bf_steel, host_torso=[bf_trunk, bf_gorg, bf_chain_sash])
        rack_box = _seat_blob_on_pad(f"{gid_b}_anvil_trophy", p_out14, (0.20, 0.068, 0.22), bf_steel, dz=-0.010)
        rack_box.custom_pbr_fn = pbr_bf03_inverted_vothic_cuirass()
        for sgn, tg in ((-1.0, "R"), (1.0, "L")):
            sh_ring = rosette(f"{gid_b}_trophy_collar_{tg}", p_out14 + left * (sgn * 0.072) + up * 0.085 + BACK_DIR * 0.042, BACK_DIR, left, 0.056, rust_p, n=12, thick=0.016, rigid_joint="Spine2")
            pad14_extra = sh_ring
            rack_box = [rack_box, pad14_extra] if not isinstance(rack_box, list) else rack_box + [pad14_extra]
        entries.append(compile_cap_piece(gid_b, "Shattered Overseer-Collars & Chain-Breaker Dorsal Standard", "back", _mark_rigid_dorsal([pad14, rack_box])))

    return entries


# ===========================================================================================================
# 5. OUTFITS, `peoples.json` METADATA PRESERVATION & AUTOMATED AUDIT
# ===========================================================================================================

def _outfit_gids_for_sex(sex: str) -> Dict[str, Dict[str, Any]]:
    base: Dict[str, Dict[str, Any]] = {
        "blitrit_plantation_thrall": {
            "head": f"cap_{sex}_blitrit_reed_hat",
            "torso": f"cap_{sex}_blitrit_collar_harness",
            "gloves": f"cap_{sex}_blitrit_wrist_binds",
            "legs": f"cap_{sex}_blitrit_loin_kilt",
            "feet": f"cap_{sex}_blitrit_marsh_sandals",
            "back": f"cap_{sex}_blitrit_reed_sheaf",
        },
        "nazar_salvage_chaingang": {
            "head": f"cap_{sex}_nazar_convict_band",
            "torso": f"cap_{sex}_nazar_shackle_yoke",
            "gloves": f"cap_{sex}_nazar_iron_manacles",
            "legs": f"cap_{sex}_nazar_convict_trousers",
            "feet": f"cap_{sex}_nazar_fetter_sandals",
            "back": f"cap_{sex}_nazar_slag_hod",
        },
        "solstice_altar_captive": {
            "head": f"cap_{sex}_solstice_garland_wreath",
            "torso": f"cap_{sex}_solstice_sacred_pectoral",
            "gloves": f"cap_{sex}_solstice_gilt_cuffs",
            "legs": f"cap_{sex}_solstice_altar_skirt",
            "feet": f"cap_{sex}_solstice_cord_sandals",
            "back": f"cap_{sex}_solstice_tablet_yoke",
        },
        "galley_oar_thrall": {
            "head": f"cap_{sex}_galley_sweat_rag",
            "torso": f"cap_{sex}_galley_bench_harness",
            "gloves": f"cap_{sex}_galley_oar_wraps",
            "legs": f"cap_{sex}_galley_breech_kilt",
            "feet": f"cap_{sex}_galley_deck_sandals",
            "back": f"cap_{sex}_galley_chain_gourd",
        },
        "span_bone_myrmillo": {
            "head": f"cap_{sex}_span_myrmillo_helm",
            "torso": f"cap_{sex}_span_myrmillo_harness",
            "gloves": f"cap_{sex}_span_bone_manica",
            "legs": f"cap_{sex}_span_subligaculum",
            "feet": f"cap_{sex}_span_greave_sandals",
            "back": f"cap_{sex}_span_scutum_rack",
        },
        "drum_cauldron_pitfighter": {
            "head": f"cap_{sex}_cauldron_cage_helm",
            "torso": f"cap_{sex}_cauldron_scrap_harness",
            "gloves": f"cap_{sex}_cauldron_cestus_gauntlets",
            "legs": f"cap_{sex}_cauldron_pit_breeches",
            "feet": f"cap_{sex}_cauldron_iron_stompers",
            "back": f"cap_{sex}_cauldron_saw_buckler",
        },
        "arena_retiarius_netter": {
            "head": f"cap_{sex}_retiarius_browband",
            "torso": f"cap_{sex}_retiarius_galerus",
            "gloves": f"cap_{sex}_retiarius_manica_L",
            "legs": f"cap_{sex}_retiarius_kilt",
            "feet": f"cap_{sex}_retiarius_sandals",
            "back": f"cap_{sex}_retiarius_cast_net",
        },
        "arena_champion": {
            "head": f"cap_{sex}_champion_cassid_helm",
            "torso": f"cap_{sex}_champion_phalera_harness",
            "gloves": f"cap_{sex}_champion_scale_gauntlets",
            "legs": f"cap_{sex}_champion_pteruges",
            "feet": f"cap_{sex}_champion_greave_boots",
            "back": f"cap_{sex}_champion_victory_mantle",
        },
        "slave_catcher": {
            "head": f"cap_{sex}_catcher_slouch_hat",
            "torso": f"cap_{sex}_catcher_brigandine",
            "gloves": f"cap_{sex}_catcher_whip_gauntlets",
            "legs": f"cap_{sex}_catcher_trail_trousers",
            "feet": f"cap_{sex}_catcher_mud_boots",
            "back": f"cap_{sex}_catcher_shackle_rack",
        },
        "licensed_bounty_hunter": {
            "head": f"cap_{sex}_bounty_sallet_helm",
            "torso": f"cap_{sex}_bounty_splint_duster",
            "gloves": f"cap_{sex}_bounty_steel_gauntlets",
            "legs": f"cap_{sex}_bounty_riding_breeches",
            "feet": f"cap_{sex}_bounty_jackboots",
            "back": f"cap_{sex}_bounty_warrant_pack",
        },
        "wingman_arcology_thrall": {
            "head": f"cap_{sex}_wingman_slag_visor",
            "torso": f"cap_{sex}_wingman_welder_apron",
            "gloves": f"cap_{sex}_wingman_slag_gauntlets",
            "legs": f"cap_{sex}_wingman_barge_trousers",
            "feet": f"cap_{sex}_wingman_quay_boots",
            "back": f"cap_{sex}_wingman_hawser_pack",
        },
        "voth_chitin_galley_overseer": {
            "head": f"cap_{sex}_overseer_deck_cap",
            "torso": f"cap_{sex}_overseer_whistle_cuirass",
            "gloves": f"cap_{sex}_overseer_lash_bracers",
            "legs": f"cap_{sex}_overseer_murex_breeches",
            "feet": f"cap_{sex}_overseer_deck_boots",
            "back": f"cap_{sex}_overseer_stroke_drum",
        },
        "azoth_runaway_maroon": {
            "head": f"cap_{sex}_maroon_canopy_hood",
            "torso": f"cap_{sex}_maroon_chiselled_cuirass",
            "gloves": f"cap_{sex}_maroon_rebel_wraps",
            "legs": f"cap_{sex}_maroon_bush_trousers",
            "feet": f"cap_{sex}_maroon_trail_boots",
            "back": f"cap_{sex}_maroon_camo_cloak",
        },
        "boss_iron_collar_bf03": {
            "type": "important_npc",
            "char_type": "important_npc",
            "role": "important_npc",
            "primary_sex": "male",
            "region": "bf03_nazar_chainbreakers",
            "label": 'Warlord "Iron-Collar" · Nazar Chain-Breakers (BF-03)',
            "head": f"cap_{sex}_boss_bf03_chain_crown",
            "torso": f"cap_{sex}_boss_bf03_inverted_cuirass",
            "gloves": f"cap_{sex}_boss_bf03_shackle_gauntlets",
            "legs": f"cap_{sex}_boss_bf03_breaker_breeches",
            "feet": f"cap_{sex}_boss_bf03_iron_sabatons",
            "back": f"cap_{sex}_boss_bf03_fetter_trophy",
            "ancestry": {"african": 0.35, "asian": 0.35, "caucasian": 0.30},
            "skin": ["#8f6347"],
            "hair_colors": ["#14100d"],
            "eye_colors": ["#4a301c"],
            "morph": {"age": 0.46, "muscle": 0.74, "weight": 0.24, "proportion": 0.56},
        },
    }
    for tid, _, _, hold_d, beard_none in TIER_SPECS:
        if sex == "m" and beard_none:
            base[tid]["beard"] = None
        if hold_d is not None:
            base[tid]["hold"] = dict(hold_d)
    return base


def build_captives_people_entry() -> Dict[str, Any]:
    peoples_doc = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))
    orig = next(p for p in peoples_doc["peoples"] if p["id"] == CULTURE_ID)

    # Preserve exact ancestry, skin, hair, eyes, grey, beard, morph (if any), styles from peoples.json!
    out_p: Dict[str, Any] = {
        "id": CULTURE_ID,
        "name": orig["name"],
        "note": (
            "Cross-cutting enslaved castes, arena fighters, manhunters, and rebel maroons across the continent: "
            "Voth's 74,000 Shim Blïtrit blood-reed thralls, Nazar salvage chain-gangs, Wing 416 km² steel-cutting "
            "thralls, solstice sun-altar captives, Ring Sea bireme oar-thralls and murex-whistle galley overseers; "
            "Span megafauna-bone myrmillos, Drum Cauldron scrap-pitfighters, Arena Hill retiarii and laurelled "
            "champions; coffle slave-catchers and Vothic-warrant bounty hunters; plus Tallwalls-bound Azoth runaway "
            "maroons and BF-03 Nazar Chain-Breakers warlord Iron-Collar."
        ),
    }
    for k in ("ancestry", "skin", "hair", "eyes", "grey", "beard", "morph", "styles"):
        if k in orig:
            out_p[k] = copy.deepcopy(orig[k])

    tiers_list = [[tid, round(float(sh), 6)] for tid, sh, _, _, _ in TIER_SPECS]
    pos_sum = sum(Decimal(f"{sh:.6f}") for _, sh, _, _, _ in TIER_SPECS if sh > 0.0)
    assert pos_sum == Decimal("1.000000"), f"Positive shares sum to {pos_sum} != 1.000000"
    assert tiers_list[-1] == ["boss_iron_collar_bf03", 0.0], "0.0-share boss must be strictly last!"

    out_p["tiers"] = tiers_list
    out_p["tier_labels"] = {tid: lbl for tid, _, lbl, _, _ in TIER_SPECS}
    out_p["outfits"] = {
        "male": _outfit_gids_for_sex("m"),
        "female": _outfit_gids_for_sex("f"),
    }
    out_p["godot_native"] = True
    return out_p


def audit_captives_outputs(
    people_entry: Dict[str, Any],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
) -> Dict[str, Any]:
    assert len(male_items) == 84 and len(female_items) == 84, f"Expected 84M + 84F = 168, got {len(male_items)}M + {len(female_items)}F"

    pos_shares = [Decimal(f"{w:.6f}") for _, w in people_entry["tiers"] if float(w) > 0.0]
    assert len(pos_shares) == 13 and sum(pos_shares) == Decimal("1.000000")
    seen_zero = False
    for tid, w in people_entry["tiers"]:
        if float(w) == 0.0:
            seen_zero = True
        else:
            assert not seen_zero, f"Positive tier {tid} placed after 0.0-share boss!"

    checked = 0
    for body_id, sex_items, sex_key in (("mpfb_male", male_items, "male"), ("mpfb_female", female_items, "female")):
        by_id = {it["id"]: it for it in sex_items}
        for it in sex_items:
            gid = it["id"]
            slot = it["slot"]
            gp = GODOT_CHAR_DIR / it["glb"]
            gsh = gp.with_suffix(".gshapes.bin")
            assert gp.is_file() and gp.stat().st_size > 4096, f"Missing GLB: {gp}"
            assert gsh.is_file() and gsh.stat().st_size > 128, f"Missing gshapes: {gsh}"

            j, b = glbio.read_glb(gp.read_bytes())
            assert len(j.get("images", [])) >= 3, f"{gid}: <3 PBR textures"
            for im_m in j["images"]:
                bv = j["bufferViews"][im_m["bufferView"]]
                pil = Image.open(io.BytesIO(bytes(b[bv["byteOffset"]:bv["byteOffset"] + bv["byteLength"]])))
                exp_sz = (512, 512) if str(im_m["name"]).endswith("_orm") else (1024, 1024)
                assert pil.size == exp_sz, f"{gid}: {im_m['name']} size {pil.size} != {exp_sz}"

            prim = j["meshes"][0]["primitives"][0]
            at = prim["attributes"]
            for req in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
                assert req in at, f"{gid}: missing {req}"
            P_bl = arms2.from_gl(glbio.accessor(j, b, at["POSITION"]))
            assert np.isfinite(P_bl).all(), f"{gid}: non-finite vertices"
            if slot == "feet":
                assert float(P_bl[:, 2].min()) >= -0.003, f"{gid}: sole below floor {P_bl[:, 2].min():.4f}"

            if slot != "head" and j.get("skins"):
                skin = j["skins"][0]
                jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
                bad_set = {idx for idx, nm in enumerate(jnames) if nm.startswith(("Head", "head", "face_", "eye", "jaw", "tongue", "teeth"))}
                JJ = glbio.accessor(j, b, at["JOINTS_0"])
                WW = glbio.accessor(j, b, at["WEIGHTS_0"])
                assert int((np.isin(JJ, list(bad_set)) & (WW > 0)).sum()) == 0, f"{gid} ({slot}) has Head/face weights!"
            checked += 1

        for tid, _, _, hold_d, _ in TIER_SPECS:
            outf = people_entry["outfits"][sex_key][tid]
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                assert outf[sl] in by_id and by_id[outf[sl]]["slot"] == sl, f"Invalid {sex_key}.{tid}.{sl}={outf[sl]}"
            if hold_d is not None:
                assert outf.get("hold") == hold_d, f"Hold mismatch on {sex_key}.{tid}: {outf.get('hold')} != {hold_d}"

    return {"checked_glbs": checked, "positive_tiers": 13, "boss_tiers": 1, "share_sum": "1.000000"}


def _run_sex_shard(sex: str, tier_ids: Sequence[str]) -> List[Dict[str, Any]]:
    body_id = "mpfb_male" if sex == "m" else "mpfb_female"
    with lib.cultural_motif_scope(CAP_HEX, CAP_PATTERNS), cap_compiler_hook():
        set_body(body_id)
        built = build_captives_tiers_for_sex(sex, tier_ids)
    return built


def main() -> None:
    t0 = time.perf_counter()
    all_tids = [t[0] for t in TIER_SPECS]
    shards = [
        ("m", all_tids[:7]),
        ("m", all_tids[7:]),
        ("f", all_tids[:7]),
        ("f", all_tids[7:]),
    ]
    print(">>> [1/3] Compiling 168 Captives & Arena M+F 1K PBR + UV2-beveled garments (84M + 84F across 14 tiers)...")
    m_map: Dict[str, Dict[str, Any]] = {}
    f_map: Dict[str, Dict[str, Any]] = {}
    for sx, sub_tids in shards:
        built = _run_sex_shard(sx, sub_tids)
        dst = m_map if sx == "m" else f_map
        for it in built:
            dst[it["id"]] = it
        gnat._PATTERN_PBR_CACHE.clear()
        gnat._LIB_PBR_CACHE.clear()
        gc.collect()
        print(f"  [SHARD OK] sex={sx}: +{len(built)} pieces")

    m_out = _outfit_gids_for_sex("m")
    f_out = _outfit_gids_for_sex("f")
    male_items: List[Dict[str, Any]] = []
    female_items: List[Dict[str, Any]] = []
    for tid, _, _, _, _ in TIER_SPECS:
        for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
            male_items.append(m_map[m_out[tid][sl]])
            female_items.append(f_map[f_out[tid][sl]])

    people_entry = build_captives_people_entry()
    print(">>> [2/3] Auditing all 168 cap_{m,f}_* GLBs, gshapes, 1K JPEG Q95 maps, bone weights & hold bindings...")
    audit = audit_captives_outputs(people_entry, male_items, female_items)
    print(f"  [AUDIT PASS] {audit}")

    print(">>> [3/3] Writing isolated out/captives_and_arena_manifest.json...")
    out_manifest = gnat.write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem=CULTURE_ID,
    )
    print(f"[CAPTIVES & ARENA COMPLETE] 84M + 84F = 168 garments -> {out_manifest}")


if __name__ == "__main__":
    main()
