#!/usr/bin/env python3
"""Godot-Native New Heroes Batch C + 3 Legacy Hero Rebuilds (`heroes_jaqaar_matu_rorri_legacy_native.py`).

Builds 6 complete M+F 1K PBR Named Heroes / PCs / Legacy Hero Rebuilds (`36M + 36F = 72` garments + `4` bespoke 1K PBR props):
  Part A — 3 New Concept Heroes (M+F full parity):
    1. `beast_riders.pc_jaqaar_tiger_tribe` — `Jaqaar · Tiger Tribe Jaguar-Pelt Stalker (PC)` (`pc`, M+F, Image 9)
         - `jqr_{s}_jaguar_pelt_hood`, `jqr_{s}_jaguar_fur_coat`, `jqr_{s}_ringed_archer_bracers`,
           `jqr_{s}_jaguar_green_trousers` (`legged=True`), `jqr_{s}_jaguar_cuffed_boots`, `jqr_{s}_pelt_quiver_tail`
         - Held (`L`): `jqr_tiger_tribe_recurve_bow` (live `"string"`, `"arrow": "arrow"`, `"arrow_arm": 1.65`, zero static string!)
    2. `islanders.npc_matu_smuggler_chief` — `Matu · Islander Cyborg Smuggler Chief (NPC)` (`important_npc`, M+F, Image 10)
         - `mtu_{s}_tusk_feather_crest`, `mtu_{s}_shell_bib_cyborg_shoulder` (`open_torso=True`),
           `mtu_{s}_cyborg_right_arm`, `mtu_{s}_woven_apron_tattered_hide` (`legged=False`),
           `mtu_{s}_barefoot_anklets` (`open_feet=True`), `mtu_{s}_slung_smuggler_bow`
         - Held (`L`): `mtu_skull_masked_crow` (`hand: "L"`, `kind: "tool"`, `grip: "wide"`, `upright: [0, 1, 0]`)
    3. `fellgangs.pc_rorri_the_braggart` — `Rorri the Braggart · Fellgang Raider Champion (PC)` (`pc`, M+F, Image 11)
         - `rrr_{s}_warband_white_mane`, `rrr_{s}_baldric_rune_chest` (`open_torso=True`),
           `rrr_{s}_crimson_brawler_wraps`, `rrr_{s}_spiked_crimson_tasset_kilt` (`legged=False`),
           `rrr_{s}_shinguards_footwraps` (`open_feet=True`)
         - Held (`R` + `L`): `rrr_braggart_notched_cleaver` (`R`, ~1.48 m) + `rrr_braggart_bearded_hatchet` (`L`, `-Y` thumb-side head, `+Z` edge!)

  Part B — 3 Legacy Commented Hero Rebuilds as Cohesive Godot-Native 1K PBR (M+F full parity):
    4. `yusar.crescent_vigilant` — `Crescent Vigilant (Astral Night-Watcher)` (`ycv_{s}_*`, `important_npc`, M+F)
    5. `iron_republic.crimson_technomancer` — `Crimson Technomancer (Arc-Furnace Magus)` (`rct_{s}_*`, `important_npc`, M+F)
    6. `yuni.yuni_hero_qiblai_legate` — `Legate-Technate of the Qiblai Mission` (`yql_{s}_*`, `important_npc`, M+F)

Strict Non-Overlap Contract:
  - Writes ONLY `out/z_heroes_jaqaar_matu_rorri_legacy_manifest.json` + scoped `.glb`/`.gshapes.bin` files.
  - Zero touches to `peoples.json`, `godot_native_peoples.json`, `godot_native_props.json`, `comments.json`, or `.gd` files.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import io
import json
import math
import struct
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame, frame  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.torso import torso_tube, stand_collar  # noqa: E402
from garments.types.limbs import limb_tube, sleeve, full_gloves  # noqa: E402
from garments.types.headgear import brim, crown_band, horn as _raw_horn  # noqa: E402
from garments.types.accoutrements import blob, rosette as _raw_rosette  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402


def rosette(name: str, center: Any, out_vec: Any, side_vec: Any, radius: float, paint: Any, n: int = 14, thick: float = 0.014, rigid_joint: Optional[str] = None, role: Optional[str] = None, side: Optional[str] = None) -> Part:
    pt = _raw_rosette(name, center, out_vec, side_vec, radius, paint, n=n, thick=thick, rigid_joint=rigid_joint)
    if role is not None:
        pt.role = role
    if side is not None:
        pt.side = side
    return pt


def horn(name: str, path: Any, r0: float, r1: float, paint: Any, n: int = 12, rows: int = 10, rigid_joint: Optional[str] = None, role: Optional[str] = None, side: Optional[str] = None) -> Part:
    pt = _raw_horn(name, path, r0, r1, paint, n=n, rows=rows, rigid_joint=rigid_joint, role=role)
    if side is not None:
        pt.side = side
    return pt


# ===========================================================================================================
# 0. PALETTE & CULTURAL PATTERN REGISTRY
# ===========================================================================================================

HERO_HEX: Dict[str, str] = {
    # 1. Jaqaar (`jqr_`) — Tiger Tribe Jaguar-Pelt Stalker (Concept `media_1796089491107_438c2bb5.jpg`)
    "jqr_jaguar_gold":     "#e2a030",
    "jqr_jaguar_amber":    "#c2741c",
    "jqr_jaguar_spot":     "#181410",
    "jqr_belly_cream":     "#efe6d2",
    "jqr_forest_green":    "#245838",
    "jqr_green_legs":      "#265838",
    "jqr_green_deep":      "#183b24",
    "jqr_olive_band":      "#2c5e3c",
    "jqr_ochre_weave":     "#cf9a40",
    "jqr_leather_dark":    "#4a3020",
    "jqr_boot_brown":      "#422b1d",
    "jqr_leather_mid":     "#6b462c",
    "jqr_bronze_ring":     "#a88242",
    "jqr_bone_tooth":      "#eae0ca",
    "jqr_braid_black":     "#151211",
    "jqr_paint_white":     "#eeece4",
    "jqr_paint_charcoal":  "#201e22",
    "jqr_fletch_grey":     "#9aa2a8",
    # 2. Matu (`mtu_`) — Islander Cyborg Smuggler Chief (Concept `media_1796089628542_fc64ed8a.jpg`)
    "mtu_skin_umbrian":    "#58382c",
    "mtu_scalp_dark":      "#1f1614",
    "mtu_ash_white":       "#ebeae4",
    "mtu_plume_yellow":    "#e2bc34",
    "mtu_plume_orange":    "#c85c28",
    "mtu_plume_green":     "#78b842",
    "mtu_plume_black":     "#22201e",
    "mtu_ivory_tusk":      "#eae0cc",
    "mtu_skull_bone":      "#ebe4d4",
    "mtu_silver_ring":     "#bcc4cc",
    "mtu_bead_red":        "#c42822",
    "mtu_bead_blue":       "#2c5884",
    "mtu_nacre_pearl":     "#bcc4cc",
    "mtu_fibre_mat":       "#b8a27c",
    "mtu_tapa_shoulder":   "#a88462",
    "mtu_tapa_tan":        "#9e7a58",
    "mtu_tapa_dark":       "#442d1e",
    "mtu_cyborg_gunmetal": "#383e46",
    "mtu_cyborg_steel":    "#7c8490",
    "mtu_cyborg_dark":     "#22262c",
    "mtu_cyborg_cable":    "#b82824",
    "mtu_apron_yellow":    "#dec038",
    "mtu_apron_crimson":   "#be2822",
    # 3. Rorri the Braggart (`rrr_`) — Fellgang Raider Champion (Concept `media_1796089769309_2a856ee5.jpg`)
    "rrr_skin_pale":       "#dcd2ca",
    "rrr_mane_white":      "#ede6d6",
    "rrr_crimson_mask":    "#9e2620",
    "rrr_crimson_kilt":    "#8e2c26",
    "rrr_crimson_wrap":    "#8c2824",
    "rrr_rune_black":      "#18181c",
    "rrr_baldric_ochre":   "#b85c28",
    "rrr_belt_yellow":     "#c8962e",
    "rrr_corset_slate":    "#2e3c3a",
    "rrr_skirt_slate":     "#2c3838",
    "rrr_shaggy_fur":      "#b89e78",
    "rrr_pouch_brown":     "#784224",
    "rrr_cuff_brown":      "#784a2a",
    "rrr_linen_white":     "#dfd6c4",
    "rrr_spike_steel":     "#7c828c",
    "rrr_iron_dark":       "#4c525e",
    "rrr_hatchet_steel":   "#8e94a0",
    "rrr_buckle_brass":    "#a8843c",
    # 4. Crescent Vigilant (`ycv_`) — Yusar Astral Night-Watcher
    "ycv_midnight_indigo": "#18203b",
    "ycv_deep_astral":     "#101529",
    "ycv_pallid_silver":   "#c9d1db",
    "ycv_moon_glow":       "#dfe8f2",
    "ycv_slate_leather":   "#282d3d",
    "ycv_sash_plum":       "#3a2d54",
    # 5. Crimson Technomancer (`rct_`) — Iron Republic Arc-Furnace Magus
    "rct_crimson_wool":    "#8f1d24",
    "rct_crimson_bright":  "#b52830",
    "rct_charcoal_cloth":  "#24262b",
    "rct_gunmetal":        "#464b52",
    "rct_brass_gilt":      "#cfa242",
    "rct_copper_coil":     "#b86339",
    "rct_pigskin_dark":    "#36241c",
    "rct_arc_cyan":        "#5cd6eb",
    # 6. Qiblai Legate (`yql_`) — Legate-Technate of the Qiblai Mission
    "yql_qiblai_indigo":   "#1f3059",
    "yql_terracotta":      "#b84e32",
    "yql_sahel_ivory":     "#ebe3d2",
    "yql_legate_gold":     "#d9aa3c",
    "yql_leather_cognac":  "#633922",
    "yql_boot_ebony":      "#241d1a",
}

HERO_PATTERNS: Dict[str, str] = {
    "jqr_pelt_pat":    "beast-riders/tiger-sabercat-pelt",
    "jqr_cloth_pat":   "beast-riders/cloth-1",
    "jqr_quill_pat":   "beast-riders/lakota-quillwork-yoke",
    "mtu_ikat_pat":    "islander/kautoa-hinggi-ikat",
    "mtu_tapa_pat":    "islander/tapa",
    "mtu_scroll_pat":  "islander/kowhaiwhai",
    "rrr_daub_pat":    "fellgang/daub",
    "rrr_plaid_pat":   "fellgang/roadsign-plaid-salvage",
    "ycv_silk_pat":    "shumari/ablaq-mamluk-silk",
    "ycv_conduit_pat": "yusar/cyber-shibuya-conduit",
    "rct_braid_pat":   "republic/streltsy-ryasy-braid",
    "rct_wool_pat":    "republic/sword-triskelion-wool",
    "yql_mosaic_pat":  "yuni/trencadis-academic-mosaic",
    "yql_bazin_pat":   "yuni/eucalyptus-opal-bazin",
}


# ===========================================================================================================
# 1. CUSTOM MOTIF SYNTHESIZER + GEOMETRY / COMPILER HELPERS
# ===========================================================================================================

def _hero_motif(style: Any, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    """High-contrast concept-faithful procedural & cultural pattern motifs."""
    base = style.split(":")[0] if isinstance(style, str) else ""
    H, W = max(int(h), 1), max(int(w), 1)
    fg_c = np.asarray(fg, dtype=np.float64)[None, None, :]
    bg_c = np.asarray(bg, dtype=np.float64)[None, None, :]
    v = np.linspace(0.0, 1.0, H, endpoint=False)[:, None]
    u = np.linspace(0.0, 1.0, W, endpoint=False)[None, :]

    if base in ("jqr_rosette", "jqr_rosette_full"):
        # Crisp high-detail golden-amber jaguar/leopard pelage (`#e2a030`) with authentic black ring-rosettes (`#181410`),
        # warm tawny-amber interiors (`#c2741c`), central jaguar pinpoint spots, secondary solid spots, and creamy belly edge!
        nx = max(8.0, round(aspect * 10.5))
        ny = 8.0
        gx = np.floor(u * nx)
        gy = np.floor(v * ny)
        row_shift = 0.5 * (gy % 2.0)
        u_sh = u * nx + row_shift
        gx_s = np.floor(u_sh)
        jitter_x = 0.20 * np.sin(gx_s * 13.7 + gy * 29.3)
        jitter_y = 0.20 * np.cos(gx_s * 25.1 - gy * 19.7)
        lx = (u_sh % 1.0) - 0.5 - jitter_x
        ly = ((v * ny) % 1.0) - 0.5 - jitter_y
        warp = 1.0 + 0.14 * np.sin(3.0 * np.arctan2(ly, lx) + gx_s * 2.1 + gy * 1.7)
        rad = np.hypot(lx * 1.06, ly * 0.94) * warp
        ang = np.arctan2(ly, lx)
        # Broken lobed black jaguar ring-rosettes (4-5 lobes per rosette!)
        lobe_gap = np.sin(4.0 * ang + gx_s * 2.3 - gy * 3.1) > -0.42
        ring = (rad > 0.16) & (rad < 0.35) & lobe_gap
        core_warm = rad <= 0.17
        center_pin = (rad < 0.065) & ((np.sin(gx_s * 7.1 + gy * 5.3)) > -0.15)
        # Secondary smaller interstitial spots between rosettes
        lx2 = ((u_sh + 0.52) % 1.0) - 0.5
        ly2 = (((v * ny) + 0.48) % 1.0) - 0.5
        inter_spot = np.hypot(lx2 * 1.1, ly2 * 1.1) < 0.115
        # Subtle golden-amber dorsal shading + directional guard-hair micro-sheen
        hair_sheen = 0.94 + 0.11 * np.sin(u * 190.0 + 3.5 * np.sin(v * 28.0)) * 0.5 + 0.05 * np.cos(v * 14.0)
        amber_c = np.asarray(gnat.srgb_hex_to_lin("#c2741c"), dtype=np.float64)[None, None, :]
        cream_c = np.asarray(gnat.srgb_hex_to_lin("#efe6d2"), dtype=np.float64)[None, None, :]
        out = np.clip(bg_c * hair_sheen[..., None], 0.0, 1.0)
        out = np.where(core_warm[..., None], amber_c, out)
        out = np.where((ring | center_pin | (inter_spot & (~core_warm)))[..., None], fg_c, out)
        if base == "jqr_rosette":
            scallop_v = 0.82 + 0.05 * np.sin(u * 16.0 * math.pi)
            belly_spots = (v > scallop_v - 0.06) & (v <= scallop_v) & (np.hypot(((u * nx * 1.8) % 1.0) - 0.5, ((v * ny * 1.8) % 1.0) - 0.5) < 0.18)
            out = np.where(belly_spots[..., None], fg_c, out)
            out = np.where((v > scallop_v)[..., None], cream_c, out)
        return np.clip(out, 0.0, 1.0)

    if base == "jqr_green_geo":
        # Forest-green (`#245838`) & ochre (`#cf9a40`) Tiger Tribe stepped-key / spiral-fret geometric weave (Concept Art sash & leggings!)
        nx = max(6.0, round(aspect * 8.0))
        ny = 4.0
        lx = ((u * nx) % 1.0) * 2.0 - 1.0
        ly = ((v * ny) % 1.0) * 2.0 - 1.0
        ax, ay = np.abs(lx), np.abs(ly)
        box_outer = (np.maximum(ax, ay) > 0.68) & (np.maximum(ax, ay) < 0.84)
        box_inner = (np.maximum(ax, ay) > 0.30) & (np.maximum(ax, ay) < 0.45) & (~((lx > 0.0) & (ay < 0.16)))
        spiral_arm = ((np.abs(lx) < 0.11) & (ly > -0.35) & (ly < 0.42)) | ((np.abs(ly) < 0.11) & (lx > -0.35) & (lx < 0.35))
        bdr = (v < 0.08) | (v > 0.92) | ((v > 0.47) & (v < 0.53))
        deep_g = np.asarray(gnat.srgb_hex_to_lin("#173a24"), dtype=np.float64)[None, None, :]
        twill = 0.94 + 0.10 * (((np.floor(u * W * 0.5) + np.floor(v * H * 0.5)) % 2.0) - 0.5)
        out = np.clip(bg_c * twill[..., None], 0.0, 1.0)
        out = np.where((np.maximum(ax, ay) < 0.68)[..., None], deep_g * twill[..., None], out)
        out = np.where((box_outer | box_inner | spiral_arm | bdr)[..., None], fg_c, out)
        return np.clip(out, 0.0, 1.0)

    if base == "jqr_warpaint":
        # Fierce Tiger Tribe alternating chalk-white & charcoal war-paint stripes
        st_w = np.sin(2.0 * math.pi * u * 5.0) > 0.18
        char_c = np.asarray(gnat.srgb_hex_to_lin("#201e22"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(np.where(st_w[..., None], fg_c, char_c), (H, W, 3)).copy()
        return np.clip(out, 0.0, 1.0)

    if base == "mtu_bead_collar":
        # Vibrant red-and-yellow banded Islander trade-bead collar!
        seg_u = np.sin(2.0 * math.pi * u * max(14.0, round(aspect * 18.0))) > 0.0
        row_groove = np.abs(((v * 6.0) % 1.0) - 0.5) > 0.40
        dark_th = np.asarray(gnat.srgb_hex_to_lin("#2b1b14"), dtype=np.float64)[None, None, :]
        out = np.where(seg_u[..., None], fg_c, bg_c)
        out = np.where(row_groove[..., None], dark_th, out)
        return np.clip(out, 0.0, 1.0)

    if base == "mtu_shell_bib":
        # Overlapping hammered silver coin/shell scales (`#bcc4cc`) over natural woven pandanus fibre mat (`#b8a27c`)!
        nx, ny = 9.0, 11.0
        row_id = np.floor(v * ny)
        u_off = (u * nx + 0.5 * (row_id % 2.0)) % 1.0
        lx = u_off - 0.5
        ly = ((v * ny) % 1.0) - 0.48
        rr = np.hypot(lx * 1.04, ly * 1.08)
        in_scale_zone = v < 0.68
        disc = (rr < 0.46) & in_scale_zone
        rim_hi = (rr > 0.34) & (rr < 0.46) & in_scale_zone
        hole = (np.hypot(lx, ly + 0.20) < 0.085) & in_scale_zone
        # Woven natural pandanus mat texture in lower 32% & between scales
        weave_warp = ((np.floor(v * 38.0) + np.floor(u * 26.0)) % 2.0) < 0.5
        horiz_rib = np.abs(((v * 22.0) % 1.0) - 0.5) < 0.16
        silver_hi = np.asarray(gnat.srgb_hex_to_lin("#eef3f7"), dtype=np.float64)[None, None, :]
        dark_st = np.asarray(gnat.srgb_hex_to_lin("#3a2a1d"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        out = np.where(weave_warp[..., None], out * 0.84, out * 1.04)
        out = np.where((horiz_rib & (~in_scale_zone))[..., None], out * 0.78, out)
        shade_sc = 0.82 + 0.30 * np.clip(0.5 - lx - 0.4 * ly, 0.0, 1.0)
        out = np.where(disc[..., None], fg_c * shade_sc[..., None], out)
        out = np.where(rim_hi[..., None], 0.65 * fg_c + 0.35 * silver_hi, out)
        out = np.where(hole[..., None], dark_st, out)
        return np.clip(out, 0.0, 1.0)

    if base == "mtu_apron_stripe":
        # Bright yellow (`#dec038`) & crimson (`#be2822`) striped woven Islander front apron!
        red_band1 = (v > 0.28) & (v < 0.52)
        red_band2 = (v > 0.64) & (v < 0.72)
        ticks = red_band1 & (np.sin(2.0 * math.pi * u * 15.0) > 0.22)
        hem_weave = (v > 0.86) & (np.sin(2.0 * math.pi * u * 24.0) > 0.0)
        weave_tex = 0.94 + 0.10 * np.sin(2.0 * math.pi * v * 42.0)
        gold_tick = np.asarray(gnat.srgb_hex_to_lin("#ebd054"), dtype=np.float64)[None, None, :]
        dark_w = np.asarray(gnat.srgb_hex_to_lin("#4a3422"), dtype=np.float64)[None, None, :]
        out = np.clip(bg_c * weave_tex[..., None], 0.0, 1.0)
        out = np.where((red_band1 | red_band2)[..., None], fg_c * weave_tex[..., None], out)
        out = np.where(ticks[..., None], gold_tick, out)
        out = np.where(hem_weave[..., None], dark_w, out)
        return np.clip(out, 0.0, 1.0)

    if base == "mtu_feather_vane":
        # Realistic feather barb herringbone striations & dark tip/base shading around central rachis!
        dist_mid = np.abs(u - 0.5) * 2.0
        barb = 0.88 + 0.18 * np.sin(2.0 * math.pi * (v * 34.0 - dist_mid * 9.0))
        quill = dist_mid < 0.11
        tip_shade = np.where(v > 0.86, 0.72, 1.0)
        out = np.clip(bg_c * (barb * tip_shade)[..., None], 0.0, 1.0)
        out = np.where(quill[..., None], fg_c, out)
        return np.clip(out, 0.0, 1.0)

    if base == "ycv_moon_phase":
        nx = max(6.0, round(aspect * 7.0))
        lx = ((u * nx) % 1.0) - 0.5
        ly = (v - 0.5) * 1.7
        c1 = np.hypot(lx, ly) < 0.34
        c2 = np.hypot(lx - 0.14, ly) < 0.29
        cresc = c1 & (~c2)
        bdr = (v < 0.10) | (v > 0.90)
        return np.where((cresc | bdr)[..., None], fg_c, bg_c)

    if base == "rct_crimson_stripe":
        st = ((np.abs(u - 0.25) < 0.055) | (np.abs(u - 0.75) < 0.055) | (np.sin(2.0 * math.pi * u * 16.0) > 0.78)) & (v >= -1.0)
        return np.broadcast_to(np.where(st[..., None], fg_c, bg_c), (H, W, 3)).copy()

    if base == "yql_tiraz_gold":
        nx = max(8.0, round(aspect * 9.0))
        cu = np.abs(((u * nx) % 1.0) * 2.0 - 1.0)
        cv = np.abs((v * 2.0) - 1.0)
        fret = (np.abs(cu + cv - 0.85) < 0.16) | (cu < 0.14) | (v < 0.12) | (v > 0.88)
        terra = np.asarray(gnat.srgb_hex_to_lin("#b84e32"), dtype=np.float64)[None, None, :]
        core_m = (cu + cv) < 0.52
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        out = np.where(core_m[..., None], terra, out)
        out = np.where(fret[..., None], fg_c, out)
        return np.clip(out, 0.0, 1.0)

    if base in HERO_PATTERNS:
        return lib.sample_pattern_motif(HERO_PATTERNS[base], w, h, fg, bg, aspect=aspect, blend=0.82)
    return None


def _flat(items: Sequence[Any]) -> List[Part]:
    out: List[Part] = []
    for it in items:
        if it is None:
            continue
        if isinstance(it, (list, tuple)):
            out.extend(_flat(it))
        else:
            out.append(it)
    return out


def _tag_pbr(parts_or_part: Any, **pbr_kwargs: Any) -> Any:
    if "pattern" in pbr_kwargs and "pat_albedo_mix" not in pbr_kwargs:
        pbr_kwargs["pat_albedo_mix"] = 0.0
    for pt in _flat([parts_or_part]):
        cur = dict(getattr(pt, "pbr", None) or {})
        cur.update(pbr_kwargs)
        pt.pbr = cur
    return parts_or_part


def _strip(
    name: str,
    pts_center: Sequence[Sequence[float]],
    widths: Sequence[float],
    normal_hint: Sequence[float],
    paint: Any,
    rigid_joint: Optional[str] = None,
    role: str = "band",
    thick: float = 0.0042,
    side: Optional[str] = None,
) -> Part:
    """Watertight double-sided 6-col ribbon/lapel/strap/braid strip."""
    c_arr = np.asarray(pts_center, dtype=np.float64)
    n_h = np.asarray(normal_hint, dtype=np.float64)
    n_h /= max(float(np.linalg.norm(n_h)), 1e-8)
    Rn = len(c_arr)
    Q = np.zeros((Rn, 6, 3), dtype=np.float64)
    for i in range(Rn):
        tang = (
            (c_arr[1] - c_arr[0])
            if i == 0
            else ((c_arr[-1] - c_arr[-2]) if i == Rn - 1 else (c_arr[i + 1] - c_arr[i - 1]))
        )
        tang /= max(float(np.linalg.norm(tang)), 1e-8)
        sd = np.cross(n_h, tang)
        sd = (sd / float(np.linalg.norm(sd))) if float(np.linalg.norm(sd)) >= 1e-5 else np.array([1.0, 0.0, 0.0])
        out = np.cross(tang, sd)
        out /= max(float(np.linalg.norm(out)), 1e-8)
        if float(np.dot(out, n_h)) < 0.0:
            out = -out
        hw = 0.5 * float(widths[i])
        p = c_arr[i]
        Q[i, 0] = p - sd * hw + out * (0.5 * thick)
        Q[i, 1] = p + out * (0.80 * thick)
        Q[i, 2] = p + sd * hw + out * (0.5 * thick)
        Q[i, 3] = p + sd * hw - out * (0.5 * thick)
        Q[i, 4] = p - out * (0.80 * thick)
        Q[i, 5] = p - sd * hw - out * (0.5 * thick)
    pt = Part(name, Q, True, ["body"] * Rn, paint, rigid_joint=rigid_joint, role=role, side=side)
    pt.no_conform = True
    return pt


def _sculpted_feather_plume(
    name: str,
    spine_pts: Sequence[Sequence[float]],
    widths: Sequence[float],
    normal_hint: Sequence[float],
    vane_paint: Any,
    quill_paint: Any,
    rigid_joint: Optional[str] = "Head",
    serrated: bool = False,
) -> List[Part]:
    """Sculpted 3D cambered feather vane (`9x7` solidified blade with barbed edge notches) + central 3D rachis quill!"""
    c_raw = np.asarray(spine_pts, dtype=np.float64)
    t_raw = np.linspace(0.0, 1.0, len(c_raw))
    Rn, Cn = 9, 7
    t_fine = np.linspace(0.0, 1.0, Rn)
    c_arr = np.column_stack([np.interp(t_fine, t_raw, c_raw[:, k]) for k in range(3)])
    w_arr = np.interp(t_fine, np.linspace(0.0, 1.0, len(widths)), np.asarray(widths, dtype=np.float64))

    n_h = np.asarray(normal_hint, dtype=np.float64)
    n_h /= max(float(np.linalg.norm(n_h)), 1e-8)
    Q_vane = np.zeros((Rn, Cn, 3), dtype=np.float64)
    for i in range(Rn):
        tang = (
            (c_arr[1] - c_arr[0])
            if i == 0
            else ((c_arr[-1] - c_arr[-2]) if i == Rn - 1 else (c_arr[i + 1] - c_arr[i - 1]))
        )
        tang /= max(float(np.linalg.norm(tang)), 1e-8)
        sd = np.cross(n_h, tang)
        sd = (sd / float(np.linalg.norm(sd))) if float(np.linalg.norm(sd)) >= 1e-5 else np.array([1.0, 0.0, 0.0])
        out = np.cross(tang, sd)
        out /= max(float(np.linalg.norm(out)), 1e-8)
        if float(np.dot(out, n_h)) < 0.0:
            out = -out
        hw = 0.5 * float(w_arr[i])
        if serrated and 1 < i < Rn - 1:
            hw *= (0.76 if (i % 2 == 1) else 1.08)
        for j in range(Cn):
            uf = (j / float(Cn - 1)) * 2.0 - 1.0
            # Natural aerodynamic feather camber + slight barb sweep toward tip
            camber = 0.0045 * (1.0 - uf * uf)
            sweep = -0.008 * abs(uf) * (i / float(Rn - 1))
            Q_vane[i, j] = c_arr[i] + sd * (uf * hw) + out * camber + tang * sweep

    vane_pt = _solidify_keep_fabric(
        f"{name}_vane",
        Q_vane,
        vane_paint,
        ref_origin=c_arr[0] - n_h * 0.05,
        thick=0.0026,
        rim_lip=0.0008,
        rigid_joint=rigid_joint,
        role="band",
    )
    quill_pt = horn(
        f"{name}_quill",
        c_arr[:Rn - 1],
        0.0042,
        0.0014,
        quill_paint,
        n=8,
        rows=7,
        rigid_joint=rigid_joint,
        role="band",
    )
    quill_pt.no_conform = True
    return [vane_pt, quill_pt]


def _jagged_fur_border_ring(
    name: str,
    z_top: float,
    z_bot: float,
    host_parts: Any,
    paint: Any,
    n_spikes: int = 18,
    jag_amp: float = 0.022,
    flare_out: float = 0.016,
    jags_up: bool = False,
) -> Part:
    """Sculpted 3D plush jagged wolf/leopard-fur border ring (`no_conform=True`, ZERO spiky straw `fur` shells!)."""
    surf = lib.dense_surface_pts(host_parts) if host_parts else None
    bare = lib.bare_trunk_surface_pts()
    Rn, Cn = 5, n_spikes * 2
    Q = np.zeros((Rn, Cn, 3), dtype=np.float64)
    angs = np.linspace(0.0, 2.0 * math.pi, Cn, endpoint=False)
    for c_i, an in enumerate(angs):
        is_tip = (c_i % 2 == 1)
        jag = jag_amp * (1.0 if is_tip else -0.35) * (0.85 + 0.25 * math.sin(c_i * 1.7))
        zt = (z_top + jag) if jags_up else z_top
        zb = z_bot if jags_up else (z_bot - jag)
        u_dir = np.array([math.sin(an), math.cos(an)], dtype=np.float64)
        for r_i in range(Rn):
            vf = r_i / float(Rn - 1)
            pz = zt * (1.0 - vf) + zb * vf
            c_sp = spine_at(min(max(pz, core.CROTCH), core.TOP))
            c2 = c_sp[:2]
            r_ref = 0.135
            bm = np.abs(bare[:, 2] - pz) <= 0.024
            if bm.any():
                bv = bare[bm][:, :2] - c2[None, :]
                br = np.hypot(bv[:, 0], bv[:, 1])
                bsec = (bv @ u_dir) / np.maximum(br, 1e-6) >= math.cos(0.32)
                if bsec.any():
                    r_ref = max(r_ref, float(br[bsec].max()) + 0.014)
            if surf is not None and len(surf) >= 16:
                zm = np.abs(surf[:, 2] - pz) <= 0.026
                if zm.any():
                    tv = surf[zm][:, :2] - c2[None, :]
                    tr = np.hypot(tv[:, 0], tv[:, 1])
                    tsec = (tv @ u_dir) / np.maximum(tr, 1e-6) >= math.cos(0.32)
                    if tsec.any():
                        r_ref = max(r_ref, float(tr[tsec].max()) + 0.005)
            puff = math.sin(math.pi * vf) * 0.007 + (flare_out * (1.0 - vf if jags_up else vf) * (1.15 if is_tip else 0.45))
            rr = r_ref + puff
            Q[r_i, c_i] = [c2[0] + u_dir[0] * rr, c2[1] + u_dir[1] * rr, pz]
    pt = Part(name, Q, True, ["body"] * Rn, paint, role="band")
    pt.no_conform = True
    return pt


def _solidify_keep_fabric(
    name: str,
    Q_outer: np.ndarray,
    paint: Dict[str, Any],
    ref_origin: Any = None,
    thick: float = 0.0044,
    rim_lip: float = 0.0018,
    rigid_joint: Optional[str] = None,
    role: Optional[str] = "band",
    side: Optional[str] = None,
    no_conform: bool = True,
) -> Part:
    pt = pf.solidify_plate_grid(
        name,
        Q_outer,
        paint,
        ref_origin=ref_origin,
        thick=thick,
        rim_lip=rim_lip,
        rigid_joint=rigid_joint,
        role=role,
        side=side,
        no_conform=no_conform,
    )
    if isinstance(paint, dict):
        pt.paint = dict(paint)
    return pt


def _outside_in_head_pt(c_ax: np.ndarray, dir_unit: np.ndarray, clearance: float = 0.019) -> np.ndarray:
    """Outside-in raycast onto head/face avoiding MakeHuman's internal oral-cavity mesh bag (`garments-and-armor.md §3.3`)."""
    d_u = np.asarray(dir_unit, dtype=np.float64)
    d_u /= max(float(np.linalg.norm(d_u)), 1e-8)
    t_in = first_hit(c_ax + d_u * 0.30, -d_u, maxd=0.30)
    if t_in is not None:
        r_skin = 0.30 - float(t_in)
        if 0.035 < r_skin < 0.195:
            return c_ax + d_u * (r_skin + float(clearance))
    return c_ax + d_u * (0.105 + float(clearance))


def _compute_breech_hide_mask(breech_parts: Sequence[Part]) -> Tuple[str, int]:
    """Compute exact pelvic/glute/crotch hide mask from `breech_parts` ONLY so split-kilts cover 100% of glutes
    without hiding bare thighs/knees below the breechclout!"""
    import arms2
    import make_mpfb
    from make_kit import ray_hits

    v_list = []
    t_list = []
    v_off = 0
    for p in _flat(breech_parts):
        Rn, Cn = p.P.shape[:2]
        P_gl = arms2.to_gl(p.P.reshape(-1, 3)).reshape(Rn, Cn, 3)
        cols_uv = Cn + 1 if getattr(p, "closed", False) else Cn
        grid_v = np.zeros((Rn, cols_uv, 3), dtype=np.float64)
        for j in range(cols_uv):
            grid_v[:, j] = P_gl[:, j % Cn]
        v_list.append(grid_v.reshape(-1, 3))
        tris = []
        for i in range(Rn - 1):
            for j in range(cols_uv - 1):
                v00 = v_off + i * cols_uv + j
                v10 = v_off + (i + 1) * cols_uv + j
                v11 = v_off + (i + 1) * cols_uv + (j + 1)
                v01 = v_off + i * cols_uv + (j + 1)
                tris.append((v00, v10, v11))
                tris.append((v00, v11, v01))
        t_list.append(np.asarray(tris, dtype=np.int32))
        v_off += Rn * cols_uv

    AP = np.vstack(v_list)
    AT = np.vstack(t_list)
    BP, BT = core.BP_GL, core.BT
    N = np.zeros_like(BP)
    fn = np.cross(BP[BT[:, 1]] - BP[BT[:, 0]], BP[BT[:, 2]] - BP[BT[:, 0]])
    for k in range(3):
        np.add.at(N, BT[:, k], fn)
    N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
    t_out, _ = ray_hits(BP, N, AP, AT, 0.050, step=0.01)
    t_in, _ = ray_hits(BP, -N, AP, AT, 0.032, step=0.01)
    hit = np.isfinite(t_out) | np.isfinite(t_in)
    Z = np.tile([0.0, 0.0, 1.0], (len(BP), 1))
    y_min_gl = float(AP[:, 1].min()) + 0.012
    enc = np.isfinite(ray_hits(BP, Z, AP, AT, 0.35, step=0.01)[0]) & np.isfinite(ray_hits(BP, -Z, AP, AT, 0.35, step=0.01)[0])
    hit |= (enc & (BP[:, 1] >= y_min_gl))
    hit &= (BP[:, 1] >= y_min_gl - 0.008)
    tris_idx = np.nonzero(hit[BT].all(1))[0]
    return make_mpfb.bits(len(BT), tris_idx), int(len(tris_idx))


def _pack_glb_bytes(j: Dict[str, Any], bin_new: bytes) -> bytes:
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    return (
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(bin_new))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(bin_new), 0x004E4942) + bin_new
    )


def _strip_stray_head_weights(glb_path: Path) -> int:
    """Guarantee zero `Head`/`Jaw` bone weight on any non-`head` garment GLB."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    if not j.get("skins"):
        return 0
    skin = j["skins"][0]
    node_names = [nd.get("name", "") for nd in j.get("nodes", [])]
    joint_names = [node_names[ji] for ji in skin.get("joints", [])]
    head_slots = [idx for idx, nm in enumerate(joint_names) if nm in ("Head", "HeadTop_End", "LeftEye", "RightEye", "Jaw")]
    if not head_slots:
        return 0
    fallback_idx = next(
        (idx for idx, nm in enumerate(joint_names) if nm == "Neck"),
        next((idx for idx, nm in enumerate(joint_names) if nm == "Spine2"), 0),
    )
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    if "JOINTS_0" not in at or "WEIGHTS_0" not in at:
        return 0
    J_arr = glbio.accessor(j, b, at["JOINTS_0"]).copy()
    W_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()
    w_acc = j["accessors"][at["WEIGHTS_0"]]
    is_u8 = (w_acc.get("componentType") == 5121)
    W_f = (W_raw.astype(np.float32) / 255.0) if is_u8 else W_raw.astype(np.float32)

    bleed_mask = np.isin(J_arr, head_slots) & (W_f > 0.0)
    n_fixed = int(bleed_mask.any(axis=1).sum())
    if n_fixed == 0:
        return 0

    for vi in np.where(bleed_mask.any(axis=1))[0]:
        moved_w = 0.0
        for ci in range(4):
            if int(J_arr[vi, ci]) in head_slots and W_f[vi, ci] > 0.0:
                moved_w += float(W_f[vi, ci])
                W_f[vi, ci] = 0.0
                J_arr[vi, ci] = fallback_idx
        placed = False
        for ci in range(4):
            if int(J_arr[vi, ci]) == fallback_idx:
                W_f[vi, ci] += moved_w
                placed = True
                break
        if not placed:
            min_ci = int(np.argmin(W_f[vi]))
            J_arr[vi, min_ci] = fallback_idx
            W_f[vi, min_ci] += moved_w
        s_w = float(W_f[vi].sum())
        if s_w > 1e-6:
            W_f[vi] /= s_w
        else:
            J_arr[vi, 0] = fallback_idx
            W_f[vi] = [1.0, 0.0, 0.0, 0.0]

    bv_blobs = []
    for bv_meta in j["bufferViews"]:
        o = bv_meta.get("byteOffset", 0)
        bv_blobs.append(bytes(b[o:o + bv_meta["byteLength"]]))

    j_acc = j["accessors"][at["JOINTS_0"]]
    j_dtype = np.uint8 if j_acc.get("componentType") == 5121 else np.uint16
    bv_blobs[j_acc["bufferView"]] = np.ascontiguousarray(J_arr.astype(j_dtype)).tobytes()

    if is_u8:
        W_i = np.clip(np.rint(W_f * 255.0), 0, 255).astype(np.int32)
        diff_w = 255 - W_i.sum(axis=1)
        max_c = np.argmax(W_i, axis=1)
        W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
        bv_blobs[w_acc["bufferView"]] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
    else:
        bv_blobs[w_acc["bufferView"]] = np.ascontiguousarray(W_f.astype(np.float32)).tobytes()

    off = 0
    packed = []
    for bi, raw in enumerate(bv_blobs):
        pad = (-off) % 4
        packed.append(b"\0" * pad)
        off += pad
        j["bufferViews"][bi]["byteOffset"] = off
        j["bufferViews"][bi]["byteLength"] = len(raw)
        packed.append(raw)
        off += len(raw)
    bin_new = b"".join(packed) + b"\0" * ((-off) % 4)
    j["buffers"][0]["byteLength"] = len(bin_new)
    glb_path.write_bytes(_pack_glb_bytes(j, bin_new))
    return n_fixed


def _reencode_garment_jpegs_q95(glb_path: Path) -> None:
    """Ensure every garment GLB carries crisp `1024x1024` JPEG Q95 Albedo/Normal + `512x512` JPEG Q95 (4:4:4) ORM."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    bv_blobs = []
    for bv_meta in j["bufferViews"]:
        o = bv_meta.get("byteOffset", 0)
        bv_blobs.append(bytes(b[o:o + bv_meta["byteLength"]]))

    changed = False
    for im_m in j.get("images", []):
        if im_m.get("mimeType") != "image/jpeg":
            continue
        ibv = im_m["bufferView"]
        im = Image.open(io.BytesIO(bv_blobs[ibv])).convert("RGB")
        nm = str(im_m.get("name", ""))
        buf = io.BytesIO()
        if nm.endswith("_orm"):
            if im.size != (512, 512):
                im = im.resize((512, 512), Image.LANCZOS)
            im.save(buf, "JPEG", quality=95, subsampling=0)
        else:
            if im.size != (1024, 1024):
                im = im.resize((1024, 1024), Image.LANCZOS)
            im.save(buf, "JPEG", quality=95, subsampling=2)
        bv_blobs[ibv] = buf.getvalue()
        changed = True

    if not changed:
        return
    off = 0
    packed = []
    for bi, raw in enumerate(bv_blobs):
        pad = (-off) % 4
        packed.append(b"\0" * pad)
        off += pad
        j["bufferViews"][bi]["byteOffset"] = off
        j["bufferViews"][bi]["byteLength"] = len(raw)
        packed.append(raw)
        off += len(raw)
    bin_new = b"".join(packed) + b"\0" * ((-off) % 4)
    j["buffers"][0]["byteLength"] = len(bin_new)
    glb_path.write_bytes(_pack_glb_bytes(j, bin_new))


def _compile_hero_piece(
    cid: str,
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    open_feet: bool = False,
    allow_clearcoat: bool = True,
    breech_hide_parts: Optional[Sequence[Part]] = None,
    hide_right_arm_full: bool = False,
) -> Dict[str, Any]:
    flat_pts = _flat(parts)
    if slot not in ("head", "back"):
        z_cap = float(core.TOP) - 0.010
        for pt in flat_pts:
            if getattr(pt, "P", None) is not None:
                rj = getattr(pt, "rigid_joint", None)
                lim_x = 0.105 if rj in ("LeftShoulder", "RightShoulder", "LeftArm", "RightArm") else 0.120
                med = np.abs(pt.P[..., 0]) <= lim_x
                pt.P[..., 2] = np.where(med & (pt.P[..., 2] > z_cap), z_cap, pt.P[..., 2])
                if slot == "torso" and getattr(pt, "role", "") not in ("sleeve", "armwear", "cuff") and rj not in ("LeftArm", "RightArm"):
                    pt.P[..., 2] = np.maximum(pt.P[..., 2], core.CROTCH - 0.012)
                if slot == "feet":
                    pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.008 if open_feet else 0.000)

    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
        pbr_d["disable_auto_band_metal"] = True
        pt.pbr = pbr_d

    # Guarantee every small rigid/accessory sub-part (`<= 360` verts) is within `14 mm` (`< 18 mm` Check) of host garment/body!
    for idx_p, pt in enumerate(flat_pts):
        if getattr(pt, "P", None) is None or pt.P.size // 3 > 360:
            continue
        host_chunks = [core.CO]
        for j_p, op in enumerate(flat_pts):
            if j_p != idx_p and getattr(op, "P", None) is not None and op.P.size // 3 > 36:
                host_chunks.append(op.P.reshape(-1, 3))
        h_tree = cKDTree(np.vstack(host_chunks))
        p_flat = pt.P.reshape(-1, 3)
        dists, idxs = h_tree.query(p_flat)
        min_k = int(np.argmin(dists))
        if float(dists[min_k]) > 0.014:
            h_all = np.vstack(host_chunks)
            tgt_v = h_all[int(idxs[min_k])]
            src_v = p_flat[min_k]
            delta = (tgt_v - src_v) * ((float(dists[min_k]) - 0.011) / max(float(dists[min_k]), 1e-8))
            pt.P = pt.P + delta[None, None, :]

    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=flat_pts,
        culture=cid,
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    if not allow_clearcoat:
        ent.pop("clearcoat", None)
    if breech_hide_parts is not None and slot == "legs":
        h_bits, h_cnt = _compute_breech_hide_mask(breech_hide_parts)
        ent["hide"] = h_bits
        ent["hides"] = h_cnt
        ent.pop("loose", None)
    if hide_right_arm_full and slot == "gloves":
        import base64
        import make_mpfb

        BP, BT, RIG = core.BP_GL, core.BT, core.RIG
        p_ra = np.asarray(RIG.jpos[RIG.J["RightArm"]], dtype=np.float64)
        p_rfa = np.asarray(RIG.jpos[RIG.J["RightForeArm"]], dtype=np.float64)
        d_ra = p_rfa - p_ra
        d_ra /= max(float(np.linalg.norm(d_ra)), 1e-6)
        v_proj_r = (BP - p_ra[None, :]) @ d_ra
        r_arm_verts = (BP[:, 0] < -abs(float(p_ra[0])) - 0.035) & (v_proj_r >= 0.045)
        r_tris = np.nonzero(r_arm_verts[BT].all(1))[0]
        if ent.get("hide"):
            cur_bits = np.unpackbits(np.frombuffer(base64.b64decode(ent["hide"]), np.uint8), bitorder="little")[:len(BT)].astype(bool)
            cur_tris = np.nonzero(cur_bits)[0]
            r_tris = np.unique(np.concatenate([cur_tris, r_tris]))
        ent["hide"] = make_mpfb.bits(len(BT), r_tris)
        ent["hides"] = int(len(r_tris))
        ent["hide_by"] = "rays"
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
    if open_feet:
        ent["open_feet"] = True
    glb_p = lib.GODOT_CHAR_DIR / ent["glb"]
    if slot != "head":
        _strip_stray_head_weights(glb_p)
    _reencode_garment_jpegs_q95(glb_p)
    return ent


def _cape_cleared_over_parts(gid: str, paint_cape: Any, z_hem: float, ref_parts: Sequence[Any]) -> List[Part]:
    """`dorsal_cloth_cape(..., None, ...)` with `cp.cloth = None` + `t_dense` dorsal clearance (`<36mm` Gate 5B safe)."""
    cape_pts = lib.dorsal_cloth_cape(gid, None, paint_cape, z_hem=z_hem)
    cp = cape_pts[0]
    Rc, Cc = cp.P.shape[:2]
    cp.cloth = None
    t_dense = lib.dense_surface_pts(ref_parts)
    if t_dense is not None and len(t_dense):
        tb_back = t_dense[(t_dense[:, 1] > 0.020) & (t_dense[:, 1] < 0.24) & (np.abs(t_dense[:, 0]) <= 0.22)]
        if len(tb_back):
            tb_tree = cKDTree(tb_back[:, [0, 2]])
            for ri in range(1, Rc):
                w_ramp = min(1.0, ri / 2.0)
                for cj in range(Cc):
                    px_c, py_c, pz_c = float(cp.P[ri, cj, 0]), float(cp.P[ri, cj, 1]), float(cp.P[ri, cj, 2])
                    if pz_c <= core.SHOULDER - 0.022:
                        d_n, i_n = tb_tree.query([px_c, pz_c], k=min(24, len(tb_back)))
                        near_m = np.atleast_1d(i_n)[np.atleast_1d(d_n) <= 0.038]
                        if len(near_m):
                            y_req = min(float(tb_back[near_m, 1].max()) + 0.016, 0.245)
                            if py_c < y_req:
                                cp.P[ri, cj, 1] = py_c * (1.0 - w_ramp) + y_req * w_ramp
            for ri in range(1, Rc):
                cp.P[ri, :, 1] = np.minimum(np.maximum(cp.P[ri, :, 1], cp.P[ri - 1, :, 1] + 0.0008), 0.265)
    return cape_pts


# ===========================================================================================================
# 2. 1K PBR BESPOKE PROP EXPORTER & ALL 4 HERO WEAPONS / PROPS (`pieces/props/*.glb`)
# ===========================================================================================================

def _append_swept_tube_to_prop(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Sequence[float]],
    radii_xz: Sequence[Tuple[float, float]],
    mat_slot: int,
    n_seg: int = 14,
) -> None:
    """Append a smooth Frenet-swept elliptical tube along `spine_pts` into `NativePropMesh`."""
    c_arr = np.asarray(spine_pts, dtype=np.float64)
    Rn = len(c_arr)
    Cn = n_seg + 1
    pts = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    ref_up = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    for i in range(Rn):
        tang = (
            (c_arr[1] - c_arr[0])
            if i == 0
            else ((c_arr[-1] - c_arr[-2]) if i == Rn - 1 else (c_arr[i + 1] - c_arr[i - 1]))
        )
        tang /= max(float(np.linalg.norm(tang)), 1e-8)
        if abs(float(np.dot(tang, ref_up))) > 0.94:
            e1 = np.array([0.0, 0.0, 1.0], dtype=np.float64)
        else:
            e1 = ref_up - tang * float(np.dot(ref_up, tang))
            e1 /= max(float(np.linalg.norm(e1)), 1e-8)
        e2 = np.cross(tang, e1)
        e2 /= max(float(np.linalg.norm(e2)), 1e-8)
        rx, rz = radii_xz[i]
        vc = i / max(Rn - 1, 1)
        for j in range(Cn):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            p = c_arr[i] + e1 * (math.cos(ang) * rx) + e2 * (math.sin(ang) * rz)
            pts[i, j] = p.astype(np.float32)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(pts, uvs, mat_slot, uv2s=uv2s)


def _append_solid_plate_to_prop(
    mesh: gnat.NativePropMesh,
    Q_mid: np.ndarray,
    thick: float,
    mat_slot: int,
) -> None:
    """Append a double-sided solid plate/wing/vane/axe-cheek from `(R, C, 3)` mid-surface into `NativePropMesh`."""
    Rn, Cn = Q_mid.shape[:2]
    N = np.zeros_like(Q_mid, dtype=np.float64)
    for r in range(Rn):
        r0, r1 = max(0, r - 1), min(Rn - 1, r + 1)
        for c in range(Cn):
            c0, c1 = max(0, c - 1), min(Cn - 1, c + 1)
            nrm = np.cross(Q_mid[r, c1] - Q_mid[r, c0], Q_mid[r1, c] - Q_mid[r0, c])
            nl = float(np.linalg.norm(nrm))
            N[r, c] = (nrm / nl) if nl > 1e-8 else np.array([1.0, 0.0, 0.0])

    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    for r in range(Rn):
        vr = r / float(max(Rn - 1, 1))
        for c in range(Cn):
            uc = c / float(max(Cn - 1, 1))
            uvs[r, c] = (uc, vr)
            uv2s[r, c] = (2.0 * uc - 1.0, 2.0 * vr - 1.0)

    taper = np.ones((Rn, Cn, 1), dtype=np.float64)
    taper[0, :, 0] *= 0.25
    taper[-1, :, 0] *= 0.25
    taper[:, 0, 0] *= 0.25
    taper[:, -1, 0] *= 0.25
    P_top = (Q_mid + N * (0.5 * thick * taper)).astype(np.float32)
    P_bot = (Q_mid - N * (0.5 * thick * taper)).astype(np.float32)
    mesh._append_grid(P_top, uvs, mat_slot, flip=False, uv2s=uv2s)
    mesh._append_grid(P_bot, uvs, mat_slot, flip=True, uv2s=uv2s)


def export_native_prop_1k_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
) -> Dict[str, Any]:
    """Export a multi-slot 1K PBR prop `.glb` (`1024x1024` JPEG Q95 Albedo/Normal + `512x512` ORM + Lengyel `TANGENT`s)."""
    out_dir = gnat.GODOT_CHAR_DIR / "pieces" / "props"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / f"{prop_id}.glb"

    n_slots = max(1, len(slot_materials))
    H = W = 1024
    HO = WO = 512
    alb = np.zeros((H, W, 3), dtype=np.float32)
    ao_1k = np.ones((H, W), dtype=np.float32)
    rgh_1k = np.full((H, W), 0.5, dtype=np.float32)
    met_1k = np.zeros((H, W), dtype=np.float32)
    nrm = np.dstack([np.zeros((H, W), np.float32), np.zeros((H, W), np.float32), np.ones((H, W), np.float32)])
    em_full: Optional[np.ndarray] = None
    em_max = 0.0

    band_h = H // n_slots
    for si, sm in enumerate(slot_materials):
        y0 = si * band_h
        y1 = H if si == n_slots - 1 else (si + 1) * band_h
        sh = y1 - y0
        col_lin = np.asarray(
            gnat.srgb_hex_to_lin(sm["color"]) if isinstance(sm["color"], str) else sm["color"],
            dtype=np.float32,
        )
        met = float(sm.get("metallic", 0.0))
        rgh = float(sm.get("roughness", 0.55))
        relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else "kozane_lacquer"))
        hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.28, 0.38)
        nrm_s = gnat._sobel_height_to_normal(hgt_s, 2.8)
        alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)

        pat_rel = sm.get("pattern")
        if pat_rel:
            pat = lib.lfs_load_pattern_pbr(str(pat_rel), size=512)
            if pat is not None:
                palb = gnat._tile_sample_2d(pat["albedo_lin"], sh, W, 2.5, 1.8)
                pnrm = gnat._tile_sample_2d(pat["normal_xyz"], sh, W, 2.5, 1.8)
                prgh = gnat._tile_sample_2d(pat["roughness"], sh, W, 2.5, 1.8)
                mix_a = float(sm.get("pat_mix", 0.42))
                alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.72)
                rgh_arr = np.clip(0.55 * rgh + 0.45 * prgh, 0.12, 0.92)
            else:
                rgh_arr = np.full((sh, W), rgh, dtype=np.float32)
        else:
            rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

        proc_fn: Optional[Callable[[int, int], Tuple[np.ndarray, np.ndarray]]] = sm.get("proc_fn")
        if proc_fn is not None:
            p_alb, p_hgt = proc_fn(sh, W)
            alb_s = np.clip(p_alb.astype(np.float32) * (0.90 + 0.20 * hgt_s[..., None]), 0.0, 1.0)
            nrm_s = gnat._blend_rnm(nrm_s, gnat._sobel_height_to_normal(p_hgt.astype(np.float32), 3.4), 0.85)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = np.asarray(
                gnat.srgb_hex_to_lin(sm["emissive"]) if isinstance(sm["emissive"], str) else sm["emissive"],
                dtype=np.float32,
            )
            e_en = float(sm.get("emissive_energy", 2.0))
            em_full[y0:y1] = ec[None, None, :] * e_en
            em_max = max(em_max, float((ec * e_en).max()))

        alb[y0:y1] = alb_s
        ao_1k[y0:y1] = ao_s
        rgh_1k[y0:y1] = rgh_arr
        met_1k[y0:y1] = met
        nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

    ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
    rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
    met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
    orm_512 = np.dstack([ao_512[:HO, :WO], rgh_512[:HO, :WO], met_512[:HO, :WO]]).astype(np.float32)

    P_all = np.concatenate(mesh.P, axis=0).astype(np.float32)
    N_all = np.concatenate(mesh.N, axis=0).astype(np.float32)
    UV_raw = np.concatenate(mesh.UV, axis=0).astype(np.float32)
    UV2_all = np.concatenate(mesh.UV2, axis=0).astype(np.float32)
    M_all = np.concatenate(mesh.MAT_ID, axis=0)
    T_all = np.concatenate(mesh.T, axis=0)
    idx_dtype = np.uint32 if len(P_all) > 65535 else np.uint16
    idx_ctype = 5125 if len(P_all) > 65535 else 5123

    UV_all = UV_raw.copy()
    for si in range(n_slots):
        mask = M_all == si
        v0 = (si * band_h + 3.0) / H
        v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 3.0) / H
        UV_all[mask, 1] = v0 + np.clip(UV_raw[mask, 1], 0.0, 1.0) * (v1 - v0)

    TAN_all = gnat.compute_lengyel_tangents(P_all, N_all, UV_all, T_all.astype(np.int32))

    bvs, accs, blobs = [], [], []

    def _put_arr(arr: np.ndarray, ctype: int, vtype: str, target: int, minmax: bool = False) -> int:
        raw = np.ascontiguousarray(arr).tobytes()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw), "target": target})
        blobs.append(raw)
        a_obj: Dict[str, Any] = {"bufferView": bv_i, "componentType": ctype, "count": len(arr), "type": vtype}
        if minmax:
            a_obj["min"] = [float(x) for x in arr.min(axis=0)]
            a_obj["max"] = [float(x) for x in arr.max(axis=0)]
        ai = len(accs)
        accs.append(a_obj)
        return ai

    ai_pos = _put_arr(P_all, 5126, "VEC3", 34962, minmax=True)
    ai_nrm = _put_arr(N_all, 5126, "VEC3", 34962)
    ai_tan = _put_arr(TAN_all, 5126, "VEC4", 34962)
    ai_uv = _put_arr(UV_all, 5126, "VEC2", 34962)
    ai_uv2 = _put_arr(UV2_all, 5126, "VEC2", 34962)
    ai_idx = _put_arr(T_all.astype(idx_dtype).reshape(-1), idx_ctype, "SCALAR", 34963)

    images, textures = [], []

    def _put_img(rgb01: np.ndarray, is_srgb: bool, tag: str, subsampling: int = 2) -> int:
        vis = np.power(np.clip(rgb01, 0.0, 1.0), 1.0 / 2.2) if is_srgb else np.clip(rgb01, 0.0, 1.0)
        buf = io.BytesIO()
        im = Image.fromarray(np.rint(vis * 255.0).astype(np.uint8), "RGB")
        im.save(buf, "JPEG", quality=95, subsampling=subsampling)
        raw = buf.getvalue()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": "image/jpeg", "name": f"{prop_id}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    tx_alb = _put_img(alb, True, "albedo", subsampling=2)
    tx_orm = _put_img(orm_512, False, "orm", subsampling=0)
    tx_nrm = _put_img(nrm, False, "normal", subsampling=2)

    mat_def: Dict[str, Any] = {
        "name": prop_id,
        "doubleSided": True,
        "pbrMetallicRoughness": {
            "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
            "baseColorTexture": {"index": tx_alb},
            "metallicFactor": 1.0,
            "roughnessFactor": 1.0,
            "metallicRoughnessTexture": {"index": tx_orm},
        },
        "occlusionTexture": {"index": tx_orm, "strength": 0.90},
        "normalTexture": {"index": tx_nrm, "scale": 0.90},
    }
    if em_full is not None and em_max > 1e-4:
        tx_em = _put_img(em_full / em_max, True, "emissive", subsampling=2)
        mat_def["emissiveTexture"] = {"index": tx_em}
        mat_def["emissiveFactor"] = [round(em_max, 4)] * 3

    off = 0
    packed_parts = []
    for k_i, raw in enumerate(blobs):
        pad = (-off) % 4
        packed_parts.append(b"\0" * pad)
        off += pad
        bvs[k_i]["byteOffset"] = off
        bvs[k_i]["byteLength"] = len(raw)
        packed_parts.append(raw)
        off += len(raw)
    binb = b"".join(packed_parts) + b"\0" * ((-off) % 4)

    gltf_j = {
        "asset": {"version": "2.0", "generator": "Krator Godot-Native Prop Compiler v2 (1K)"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": prop_id, "mesh": 0}],
        "meshes": [{
            "name": prop_id,
            "primitives": [{
                "attributes": {
                    "POSITION": ai_pos,
                    "NORMAL": ai_nrm,
                    "TANGENT": ai_tan,
                    "TEXCOORD_0": ai_uv,
                    "TEXCOORD_1": ai_uv2,
                },
                "indices": ai_idx,
                "material": 0,
            }],
        }],
        "materials": [mat_def],
        "samplers": [{}],
        "images": images,
        "textures": textures,
        "bufferViews": bvs,
        "accessors": accs,
        "buffers": [{"byteLength": len(binb)}],
    }
    js = json.dumps(gltf_j, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    with open(out_path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb)))
        f.write(struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(binb), 0x004E4942) + binb)

    rec = dict(prop_meta)
    rec["id"] = prop_id
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["godot_native"] = True
    return rec


def build_hero_props() -> List[Dict[str, Any]]:
    props_out: List[Dict[str, Any]] = []

    def _jaguar_fur_prop_tex(sh: int, sw: int) -> Tuple[np.ndarray, np.ndarray]:
        gold = gnat.srgb_hex_to_lin("#e2a030")
        spot = gnat.srgb_hex_to_lin("#181410")
        alb = _hero_motif("jqr_rosette", sw, sh, spot, gold, aspect=2.4)
        assert alb is not None
        lum = 0.299 * alb[..., 0] + 0.587 * alb[..., 1] + 0.114 * alb[..., 2]
        return alb.astype(np.float32), lum.astype(np.float32)

    def _fellgang_rune_steel_tex(sh: int, sw: int) -> Tuple[np.ndarray, np.ndarray]:
        v = np.linspace(0.0, 1.0, sh, endpoint=False)[:, None]
        u = np.linspace(0.0, 1.0, sw, endpoint=False)[None, :]
        c_dark = np.asarray(gnat.srgb_hex_to_lin("#4c525e"), dtype=np.float32)[None, None, :]
        c_rune = np.asarray(gnat.srgb_hex_to_lin("#eef3fa"), dtype=np.float32)[None, None, :]
        # Bold white/silver Fellgang scratch-runes engraved near base/ricasso (`v = 0.04..0.44`)!
        in_band = (v > 0.04) & (v < 0.42) & (u > 0.10) & (u < 0.90)
        cell_id = np.floor(v * 11.0)
        cell_v = (v * 11.0) % 1.0
        cell_u = (u - 0.5) * 3.6
        slash1 = np.abs(cell_u - (cell_v - 0.5) * 1.25) < 0.095
        slash2 = (np.abs(cell_u + (cell_v - 0.5) * 1.05) < 0.085) & ((cell_id % 2) == 0)
        stem = (np.abs(cell_u + 0.16 * np.sin(cell_id * 1.7)) < 0.075) & (cell_v > 0.12) & (cell_v < 0.88)
        cross_t = (np.abs(cell_v - 0.62) < 0.075) & (np.abs(cell_u) < 0.42) & ((cell_id % 3) == 1)
        rune = in_band & (slash1 | slash2 | stem | cross_t) & (cell_v > 0.12) & (cell_v < 0.88)
        forge_var = 0.94 + 0.12 * np.sin(v * 85.0 + 2.0 * np.cos(u * 19.0))
        alb = np.where(rune[..., None], c_rune, np.clip(c_dark * forge_var[..., None], 0.0, 1.0))
        hgt = np.where(rune, 0.15, 0.68).astype(np.float32)
        return alb.astype(np.float32), hgt

    # -------------------------------------------------------------------------------------------------------
    # 1. `jqr_tiger_tribe_recurve_bow` — Double-Curved Reflex/Recurve Hunting Bow Wrapped in Spotted Leopard Pelt (`L`)
    #    Canonical dynamic bow fields: `"string": [0, 0.70, -0.11, 0, -0.70, -0.11]`, `"arrow": "arrow"`, `"arrow_arm": 1.65`
    # -------------------------------------------------------------------------------------------------------
    m_bow = gnat.NativePropMesh()
    # Contoured dark rawhide riser grip at `[0, 0, 0]`
    m_bow.add_lathe(
        [(-0.062, 0.0175), (-0.028, 0.0195), (0.0, 0.0180), (0.028, 0.0195), (0.062, 0.0175)],
        n_seg=14, scale_xz=(0.86, 1.15), mat_slot=2,
    )
    for sy in (1.0, -1.0):
        # Double-curved reflex/recurve limb: arches forward (+Z), sweeps back, then recurves sharply to nock `[0, ±0.70, -0.11]`!
        limb_pts = [
            [0.0, sy * 0.054,  0.000],
            [0.0, sy * 0.185,  0.032],
            [0.0, sy * 0.350,  0.026],
            [0.0, sy * 0.505, -0.028],
            [0.0, sy * 0.625, -0.088],
            [0.0, sy * 0.700, -0.110],  # exact live string nock `[0, ±0.70, -0.11]`!
            [0.0, sy * 0.742, -0.092],  # flicked bone recurve siyah tip!
        ]
        limb_rad = [
            (0.0145, 0.021), (0.014, 0.020), (0.013, 0.0185),
            (0.0115, 0.016), (0.010, 0.0135), (0.0085, 0.011), (0.0045, 0.006),
        ]
        if sy < 0.0:
            limb_pts = list(reversed(limb_pts))
            limb_rad = list(reversed(limb_rad))
        _append_swept_tube_to_prop(m_bow, limb_pts, limb_rad, mat_slot=0, n_seg=14)

        # Plush spotted golden leopard-pelt limb sleeves (`#e2a030` / `#181410`) & dark rawhide spiral bands!
        fur_pts = [
            [0.0, sy * 0.058, 0.002],
            [0.0, sy * 0.145, 0.022],
            [0.0, sy * 0.245, 0.031],
        ]
        fur_rad = [(0.020, 0.025), (0.0225, 0.0275), (0.0195, 0.0245)]
        if sy < 0.0:
            fur_pts = list(reversed(fur_pts))
            fur_rad = list(reversed(fur_rad))
        _append_swept_tube_to_prop(m_bow, fur_pts, fur_rad, mat_slot=1, n_seg=14)

        for y_l0, z_l0, y_l1, z_l1 in (
            (0.245, 0.031, 0.305, 0.029),
            (0.455, -0.010, 0.505, -0.028),
        ):
            lp_b = [[0.0, sy * y_l0, z_l0], [0.0, sy * y_l1, z_l1]]
            lr_b = [(0.016, 0.021), (0.015, 0.0195)]
            if sy < 0.0:
                lp_b = list(reversed(lp_b))
                lr_b = list(reversed(lr_b))
            _append_swept_tube_to_prop(m_bow, lp_b, lr_b, mat_slot=2, n_seg=12)

        # Carved pale bone recurve siyah tip & string-bridge collar
        nock_pts = [[0.0, sy * 0.665, -0.102], [0.0, sy * 0.700, -0.110], [0.0, sy * 0.744, -0.091]]
        nock_rad = [(0.010, 0.0125), (0.0095, 0.0115), (0.004, 0.0055)]
        if sy < 0.0:
            nock_pts = list(reversed(nock_pts))
            nock_rad = list(reversed(nock_rad))
        _append_swept_tube_to_prop(m_bow, nock_pts, nock_rad, mat_slot=3, n_seg=10)

    props_out.append(
        export_native_prop_1k_glb(
            "jqr_tiger_tribe_recurve_bow",
            m_bow,
            [
                {"color": "#583720", "metallic": 0.0, "roughness": 0.44, "pattern": "beast-riders/saddle", "pat_mix": 0.24},
                {"color": "#e2a030", "metallic": 0.0, "roughness": 0.78, "proc_fn": _jaguar_fur_prop_tex},
                {"color": "#362216", "metallic": 0.0, "roughness": 0.62},
                {"color": "#eae0ca", "metallic": 0.0, "roughness": 0.36},
            ],
            {
                "label": "Jaqaar's Jaguar-Fur Wrapped Tiger Tribe Recurve Bow",
                "hand": "L",
                "kind": "bow",
                "grip": "fist",
                "arrow_arm": 1.65,
                "string": [0, 0.70, -0.11, 0, -0.70, -0.11],
                "arrow": "arrow",
                "people": "beast_riders",
                "culture_label": "Beast Riders (Tiger Tribe)",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 2. `mtu_skull_masked_crow` — Perched Smuggler's Crow with Outspread Layered Primary Feathers (`~0.48m` span),
    #    Sculpted Pale Bone Bird-Skull Mask, Hanging Red/White Charm Tag & Tall Lime/Orange/Yellow Plumes (`L`)
    # -------------------------------------------------------------------------------------------------------
    m_crow = gnat.NativePropMesh()
    for sx_leg in (-1.0, 1.0):
        bx = sx_leg * 0.022
        _append_swept_tube_to_prop(
            m_crow,
            [[bx, 0.002, -0.004], [bx * 1.06, 0.045, 0.012], [bx * 0.92, 0.090, 0.006]],
            [(0.0048, 0.0048), (0.0044, 0.0044), (0.0095, 0.0105)],
            mat_slot=0, n_seg=8,
        )
        for toe_dx, toe_dz in ((-0.009, -0.028), (0.007, -0.030), (0.000, 0.024)):
            _append_swept_tube_to_prop(
                m_crow,
                [[bx, 0.004, -0.002], [bx + toe_dx * 0.6, -0.003, toe_dz * 0.6], [bx + toe_dx, -0.011, toe_dz]],
                [(0.0042, 0.0042), (0.0034, 0.0034), (0.0016, 0.0016)],
                mat_slot=0, n_seg=6,
            )

    # Muscular charcoal-black corvid body & breast (`z = +0.072` tail base to `z = -0.050` throat/head)
    _append_swept_tube_to_prop(
        m_crow,
        [
            [0.0, 0.076,  0.072],
            [0.0, 0.104,  0.034],
            [0.0, 0.140, -0.004],
            [0.0, 0.176, -0.034],
            [0.0, 0.204, -0.048],
        ],
        [(0.020, 0.020), (0.045, 0.040), (0.052, 0.046), (0.040, 0.038), (0.028, 0.028)],
        mat_slot=0, n_seg=14,
    )
    # Fanned layered black-brown tail feathers (`z = +0.065 .. +0.215 m`)
    for kt in range(-2, 3):
        ang_t = kt * 0.17
        Q_tail = np.array([
            [[math.sin(ang_t) * 0.012 - 0.015, 0.080, 0.064], [math.sin(ang_t) * 0.012 + 0.015, 0.080, 0.064]],
            [[math.sin(ang_t) * 0.036 - 0.022, 0.066, 0.138], [math.sin(ang_t) * 0.036 + 0.022, 0.066, 0.138]],
            [[math.sin(ang_t) * 0.056 - 0.015, 0.052, 0.212], [math.sin(ang_t) * 0.056 + 0.015, 0.052, 0.212]],
        ], dtype=np.float64)
        _append_solid_plate_to_prop(m_crow, Q_tail, 0.0036, mat_slot=0 if abs(kt) < 2 else 5)

    # Dramatically outspread layered black-brown wings (`wingspan ~0.48m`: `x = -0.245 .. +0.245m`)!
    for sx_w in (-1.0, 1.0):
        # Upper black covert wing-arm (`mat_slot=0`)
        Q_cov = np.array([
            [[sx_w * 0.032, 0.155, -0.024], [sx_w * 0.034, 0.146, 0.038]],
            [[sx_w * 0.095, 0.196, -0.046], [sx_w * 0.098, 0.180, 0.028]],
            [[sx_w * 0.165, 0.228, -0.054], [sx_w * 0.168, 0.210, 0.014]],
        ], dtype=np.float64)
        _append_solid_plate_to_prop(m_crow, Q_cov, 0.0055, mat_slot=0)

        # 7 overlapping splayed primary & secondary flight feather blades (`mat_slot=5` dark umber-brown & `0` charcoal-black)
        for kf_w in range(7):
            uf_w = kf_w / 6.0
            r_root = np.array([sx_w * (0.048 + 0.115 * uf_w), 0.162 + 0.064 * uf_w, -0.010 - 0.032 * uf_w])
            span_x = sx_w * (0.125 + 0.120 * uf_w)
            tip_y = 0.162 + 0.098 * (uf_w ** 0.85) - 0.018 * (1.0 - uf_w)
            tip_z = 0.095 - 0.118 * uf_w
            r_mid = 0.52 * r_root + 0.48 * np.array([span_x, tip_y + 0.012, tip_z - 0.010])
            r_tip = np.array([span_x, tip_y, tip_z])
            hw_f = 0.018 - 0.003 * uf_w
            Q_pf = np.array([
                [r_root - [0.0, 0.0, hw_f * 0.7], r_root + [0.0, 0.0, hw_f * 0.7]],
                [r_mid - [0.0, 0.002, hw_f], r_mid + [0.0, -0.002, hw_f]],
                [r_tip - [0.0, 0.001, 0.004], r_tip + [0.0, -0.001, 0.004]],
            ], dtype=np.float64)
            _append_solid_plate_to_prop(m_crow, Q_pf, 0.0032, mat_slot=0 if kf_w >= 5 else 5)

    # Sculpted pale bone bird-skull mask (`#ebe4d4`, `mat_slot=1`) with dark eye-sockets, curved upper beak & open jaw!
    _append_swept_tube_to_prop(
        m_crow,
        [
            [0.0, 0.212, -0.036],
            [0.0, 0.216, -0.068],
            [0.0, 0.205, -0.106],
            [0.0, 0.182, -0.138],
            [0.0, 0.156, -0.154],
        ],
        [(0.031, 0.027), (0.028, 0.023), (0.017, 0.015), (0.0095, 0.0095), (0.0022, 0.0028)],
        mat_slot=1, n_seg=12,
    )
    # Open lower mandible (`mat_slot=1`) + lateral zygomatic skull-cheek arches framing hollow dark eye-orbits!
    _append_swept_tube_to_prop(
        m_crow,
        [[0.0, 0.188, -0.054], [0.0, 0.170, -0.092], [0.0, 0.148, -0.124]],
        [(0.015, 0.011), (0.0095, 0.0075), (0.0022, 0.0028)],
        mat_slot=1, n_seg=8,
    )
    for sx_sk in (-1.0, 1.0):
        _append_swept_tube_to_prop(
            m_crow,
            [[sx_sk * 0.028, 0.212, -0.042], [sx_sk * 0.035, 0.198, -0.066], [sx_sk * 0.019, 0.198, -0.092]],
            [(0.0060, 0.0060), (0.0065, 0.0065), (0.0055, 0.0055)],
            mat_slot=1, n_seg=8,
        )

    # Hanging red-and-white smuggler charm tag on crimson neck-cord under throat!
    _append_swept_tube_to_prop(
        m_crow,
        [[0.0, 0.176, -0.056], [0.0, 0.152, -0.064]],
        [(0.0022, 0.0022), (0.0022, 0.0022)],
        mat_slot=3, n_seg=6,
    )
    m_crow.add_box((0.0, 0.140, -0.065), (0.0085, 0.012, 0.004), mat_slot=1, bevel=0.0012)
    m_crow.add_box((0.0, 0.120, -0.065), (0.0085, 0.011, 0.004), mat_slot=3, bevel=0.0012)

    # Tall curving lime-green (`#78b842`, `mat_slot=2`), burnt-orange (`#c85c28`, `mat_slot=3`) & yellow (`#e2bc34`, `mat_slot=4`) head-plumes!
    crest_specs = [
        (0.000, 0.356,  0.092, 0.028, 2),  # tall sweeping lime-green king-plume!
        (-0.028, 0.296, 0.104, 0.022, 3),  # arching burnt-orange plume!
        (0.024, 0.274, -0.028, 0.020, 4),  # forward-curving bright yellow plume!
    ]
    for dx_c, yt_c, dz_c, w_c, sl_c in crest_specs:
        p0_c = np.array([dx_c * 0.15, 0.218, -0.046])
        p1_c = np.array([dx_c * 0.45, 0.218 + 0.52 * (yt_c - 0.218), -0.042 + 0.28 * dz_c])
        p2_c = np.array([dx_c * 0.80, 0.218 + 0.86 * (yt_c - 0.218), -0.036 + 0.68 * dz_c])
        p3_c = np.array([dx_c, yt_c, -0.032 + dz_c])
        Q_cr = np.array([
            [p0_c - [0.004, 0.0, 0.0], p0_c + [0.004, 0.0, 0.0]],
            [p1_c - [0.0, 0.0, w_c * 0.48], p1_c + [0.0, 0.0, w_c * 0.48]],
            [p2_c - [0.0, 0.0, w_c * 0.52], p2_c + [0.0, 0.0, w_c * 0.52]],
            [p3_c - [0.0, 0.003, 0.003], p3_c + [0.0, 0.003, 0.003]],
        ], dtype=np.float64)
        _append_solid_plate_to_prop(m_crow, Q_cr, 0.0034, mat_slot=sl_c)
        _append_swept_tube_to_prop(m_crow, [p0_c, p1_c, p2_c], [(0.003, 0.003), (0.0024, 0.0024), (0.0014, 0.0014)], mat_slot=1, n_seg=6)

    props_out.append(
        export_native_prop_1k_glb(
            "mtu_skull_masked_crow",
            m_crow,
            [
                {"color": "#1e1c20", "metallic": 0.04, "roughness": 0.46, "relief": "watered_fluted"},
                {"color": "#ebe4d4", "metallic": 0.00, "roughness": 0.36},
                {"color": "#78b842", "metallic": 0.00, "roughness": 0.52, "relief": "watered_fluted"},
                {"color": "#c85c28", "metallic": 0.00, "roughness": 0.52, "relief": "watered_fluted"},
                {"color": "#e2bc34", "metallic": 0.00, "roughness": 0.50, "relief": "watered_fluted"},
                {"color": "#3c2d24", "metallic": 0.02, "roughness": 0.54, "relief": "watered_fluted"},
            ],
            {
                "label": "Matu's Skull-Masked Tropical Smuggler Crow",
                "hand": "L",
                "kind": "tool",
                "grip": "wide",
                "upright": [0, 1, 0],
                "people": "islanders",
                "culture_label": "Islanders",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 3. `rrr_braggart_notched_cleaver` — Massive Fellgang Executioner Cleaver-Greatsword (`~1.48m` total, `0.13m` wide, `R`)
    #    Square-sheared cleaver tip, 6 semicircular bite-notches, engraved white/silver Fellgang scratch-runes,
    #    crimson-leather wrapped two-hand grip, and conical iron spike pommel!
    # -------------------------------------------------------------------------------------------------------
    m_clv = gnat.NativePropMesh()
    # Conical forged iron spike pommel (`y = -0.300 .. -0.230 m`)
    m_clv.add_lathe(
        [(-0.300, 0.002), (-0.260, 0.026), (-0.244, 0.028), (-0.230, 0.0175)],
        n_seg=14, scale_xz=(0.84, 1.10), mat_slot=2,
    )
    # Crimson-leather wrapped two-hand grip (`y = -0.230 .. +0.056 m`) + iron collar rings
    m_clv.add_lathe(
        [(-0.230, 0.0165), (-0.150, 0.018), (-0.070, 0.0185), (0.000, 0.0185), (0.056, 0.020)],
        n_seg=14, scale_xz=(0.76, 1.18), mat_slot=3,
    )
    for y_ring in (-0.226, -0.145, -0.065, 0.052):
        m_clv.add_lathe([(y_ring - 0.006, 0.020), (y_ring + 0.006, 0.020)], n_seg=14, scale_xz=(0.80, 1.22), mat_slot=2)

    # Heavy forged iron Fellgang bolster & stepped ricasso block (`y = +0.056 .. +0.084 m`)
    m_clv.add_box((0.0, 0.070, 0.002), (0.014, 0.015, 0.048), mat_slot=2, bevel=0.003)

    # Colossal `0.13m`-wide heavy single-edged executioner cleaver blade (`y = +0.080 .. +1.180 m` -> `1.480 m` total!):
    #   * Square-sheared angled executioner cleaver tip (`y = 1.145 .. 1.180 m`)!
    #   * 6 deep semicircular bite-notches (`r = 0.029 m`) along the edge/ricasso profile!
    #   * Engraved white/silver Fellgang scratch-runes near the base (`mat_slot=1`) + honed bright bevel (`mat_slot=0`)!
    n_st_bl = 52
    ys_bl = np.linspace(0.080, 1.180, n_st_bl)
    dark_stations = []
    edge_stations = []
    notch_centers = (0.175, 0.305, 0.445, 0.585, 0.725, 0.865)
    notch_r = 0.029
    for yv in ys_bl:
        u_b = (yv - 0.080) / (1.180 - 0.080)
        # Full 0.130m wide executioner cleaver profile (`z_spine = -0.064 .. -0.056`, `z_edge = +0.066 .. +0.062`)
        # terminating in a bold square-sheared executioner cleaver tip!
        if u_b < 0.962:
            z_edge_raw = 0.066 - 0.004 * u_b
            # Stepped ricasso shoulder near base (`u_b < 0.18`)
            z_spine_raw = -0.052 if u_b < 0.14 else (-0.064 + 0.008 * u_b)
        else:
            # Crisp square-sheared executioner cleaver tip (`y = 1.138 .. 1.180 m`)!
            t_sh = (u_b - 0.962) / 0.038
            z_edge_raw = 0.062 - 0.105 * (t_sh ** 1.15)
            z_spine_raw = -0.056 + 0.012 * t_sh

        # Carve 6 deep semicircular bite-notches along the `+Z` cleaver edge/ricasso!
        bite_indent = 0.0
        for yc_n in notch_centers:
            dy_n = abs(float(yv) - yc_n)
            if dy_n < notch_r:
                bite_indent = max(bite_indent, 0.034 * math.sqrt(max(0.0, 1.0 - (dy_n / notch_r) ** 2)))

        z_edge = max(z_spine_raw + 0.016, z_edge_raw - bite_indent)
        z_spine = z_spine_raw
        th_x = max(0.0022, 0.0082 * (1.0 - 0.35 * u_b))

        # Keen bright steel bevel along `+Z` cutting edge (and lining the semicircular bite-notches!)
        bevel_w = min(0.028, 0.32 * (z_edge - z_spine))
        z_bevel_lo = z_edge - bevel_w
        edge_stations.append((float(yv), 0.5 * (z_edge + z_bevel_lo), max(0.003, bevel_w), th_x * 0.80))
        z_flat_hi = min(z_edge - 0.002, z_bevel_lo + 0.008)
        if z_flat_hi > z_spine + 0.002:
            dark_stations.append((float(yv), 0.5 * (z_flat_hi + z_spine), z_flat_hi - z_spine, th_x))

    m_clv.add_blade(edge_stations, mat_slot=0)
    m_clv.add_blade(dark_stations, mat_slot=1)

    props_out.append(
        export_native_prop_1k_glb(
            "rrr_braggart_notched_cleaver",
            m_clv,
            [
                {"color": "#d6dde6", "metallic": 0.95, "roughness": 0.20, "relief": "watered_fluted"},
                {"color": "#4c525e", "metallic": 0.86, "roughness": 0.30, "proc_fn": _fellgang_rune_steel_tex},
                {"color": "#585e6b", "metallic": 0.90, "roughness": 0.28},
                {"color": "#8c2824", "metallic": 0.00, "roughness": 0.58, "relief": "kozane_lacquer"},
            ],
            {
                "label": "Rorri's Notched Rune-Etched Fellgang Executioner Cleaver",
                "hand": "R",
                "kind": "sword",
                "grip": "fist",
                "blade": [0.08, 1.18],
                "support": [0.0, -0.15, 0.0, 0.0, -0.15, 0.0],
                "people": "fellgangs",
                "culture_label": "Fellgangs",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 4. `rrr_braggart_bearded_hatchet` — Broad Forged Steel Bearded Raiding Hatchet (`#8e94a0`, `L`, `-Y` thumb-side!)
    # -------------------------------------------------------------------------------------------------------
    m_axe = gnat.NativePropMesh()
    haft_pts = [
        [0.0, -0.456, -0.004],
        [0.0, -0.340, -0.002],
        [0.0, -0.175,  0.006],
        [0.0,  0.000,  0.000],
        [0.0,  0.108, -0.010],
        [0.0,  0.168, -0.026],
    ]
    haft_rad = [
        (0.0135, 0.0195), (0.0145, 0.0215), (0.014, 0.020),
        (0.0145, 0.0195), (0.0155, 0.021), (0.0185, 0.025),
    ]
    _append_swept_tube_to_prop(m_axe, haft_pts, haft_rad, mat_slot=2, n_seg=14)

    # Crimson leather grip-wrap (`#8c2824`) & sub-socket collar wrap
    _append_swept_tube_to_prop(
        m_axe,
        [[0.0, -0.070, 0.002], [0.0, 0.000, 0.000], [0.0, 0.070, -0.005]],
        [(0.016, 0.0215), (0.0165, 0.022), (0.016, 0.0215)],
        mat_slot=3, n_seg=14,
    )
    _append_swept_tube_to_prop(
        m_axe,
        [[0.0, -0.338, -0.002], [0.0, -0.258, 0.002]],
        [(0.016, 0.0225), (0.0155, 0.0215)],
        mat_slot=3, n_seg=12,
    )

    # Forged steel socket eye (`#8e94a0`) + 3 forged rivets along the upper cheek!
    _append_swept_tube_to_prop(
        m_axe,
        [[0.0, -0.450, -0.004], [0.0, -0.395, -0.003], [0.0, -0.340, -0.001]],
        [(0.019, 0.027), (0.020, 0.028), (0.018, 0.026)],
        mat_slot=1, n_seg=14,
    )
    for z_rv in (0.028, 0.062, 0.096):
        m_axe.add_box((0.0, -0.422, z_rv), (0.010, 0.006, 0.006), mat_slot=0, bevel=0.002)

    # Broad sweeping bearded raiding hatchet blade (`y = -0.444 .. -0.242 m`, `+Z` cutting edge!)
    Q_cheek = np.array([
        [[0.0, -0.444, 0.002], [0.0, -0.446, 0.058], [0.0, -0.448, 0.114], [0.0, -0.446, 0.156]],
        [[0.0, -0.395, 0.004], [0.0, -0.395, 0.062], [0.0, -0.396, 0.120], [0.0, -0.398, 0.164]],
        [[0.0, -0.344, 0.008], [0.0, -0.340, 0.068], [0.0, -0.336, 0.124], [0.0, -0.336, 0.166]],
        [[0.0, -0.302, 0.064], [0.0, -0.294, 0.094], [0.0, -0.286, 0.128], [0.0, -0.282, 0.158]],
        [[0.0, -0.258, 0.106], [0.0, -0.250, 0.120], [0.0, -0.245, 0.134], [0.0, -0.242, 0.146]],
    ], dtype=np.float64)
    _append_solid_plate_to_prop(m_axe, Q_cheek, 0.014, mat_slot=1)

    m_axe.add_blade(
        [
            (-0.446, 0.146, 0.028, 0.0052),
            (-0.398, 0.154, 0.030, 0.0055),
            (-0.336, 0.156, 0.030, 0.0055),
            (-0.282, 0.148, 0.026, 0.0048),
            (-0.242, 0.138, 0.020, 0.0034),
        ],
        mat_slot=0,
    )

    props_out.append(
        export_native_prop_1k_glb(
            "rrr_braggart_bearded_hatchet",
            m_axe,
            [
                {"color": "#dce3ec", "metallic": 0.96, "roughness": 0.20, "relief": "watered_fluted"},
                {"color": "#8e94a0", "metallic": 0.90, "roughness": 0.27, "relief": "watered_fluted"},
                {"color": "#9e653a", "metallic": 0.00, "roughness": 0.54},
                {"color": "#8c2824", "metallic": 0.00, "roughness": 0.58, "relief": "kozane_lacquer"},
            ],
            {
                "label": "Rorri's Broad Forged Steel Bearded Raiding Hatchet",
                "hand": "L",
                "kind": "axe",
                "grip": "fist",
                "low_turn": 0,
                "blade": [-0.45, -0.24],
                "people": "fellgangs",
                "culture_label": "Fellgangs",
            },
        )
    )

    return props_out


# ===========================================================================================================
# 3. PART A.1: JAQAAR · TIGER TRIBE JAGUAR-PELT STALKER (`beast_riders.pc_jaqaar_tiger_tribe`, Concept Art)
# ===========================================================================================================

def build_jaqaar_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "beast_riders"
    items: List[Dict[str, Any]] = []

    p_pelt = P(
        "jqr_jaguar_gold", 0.05,
        panels=[PN(0.02, 0.98, "jqr_rosette", "jqr_jaguar_spot", "jqr_jaguar_gold", 0.96)],
        fabric="fur.sable.sheared",
    )
    p_pelt_full = P(
        "jqr_jaguar_gold", 0.05,
        panels=[PN(0.02, 0.98, "jqr_rosette_full", "jqr_jaguar_spot", "jqr_jaguar_gold", 0.96)],
        fabric="fur.sable.sheared",
    )
    p_cream_fur = P("jqr_belly_cream", 0.06, fabric="fur.short")
    p_green = P(
        "jqr_forest_green", 0.05,
        bands=[B("bottom", 0.0, 0.24, "jqr_green_geo", "jqr_ochre_weave", "jqr_forest_green", 0.94)],
        panels=[PN(0.02, 0.98, "jqr_green_geo", "jqr_ochre_weave", "jqr_forest_green", 0.92)],
        fabric="cloth.weave.twill",
    )
    p_green_legs = P(
        "jqr_green_legs", 0.05,
        bands=[B("bottom", 0.0, 0.26, "jqr_green_geo", "jqr_ochre_weave", "jqr_green_legs", 0.94)],
        panels=[PN(0.02, 0.98, "jqr_green_geo", "jqr_ochre_weave", "jqr_green_legs", 0.92)],
        fabric="cloth.weave.twill",
    )
    p_warpaint_w = P("jqr_paint_white", 0.03, fabric="cloth.cotton.coarse")
    p_warpaint_d = P("jqr_paint_charcoal", 0.03, fabric="cloth.cotton.coarse")
    p_warpaint_band = P(
        "jqr_paint_charcoal", 0.04,
        panels=[PN(0.02, 0.98, "jqr_warpaint", "jqr_paint_white", "jqr_paint_charcoal", 0.94)],
        fabric="leather.buckskin",
    )
    p_bracer = P("jqr_leather_dark", 0.05, fabric="leather.cuir_bouilli")
    p_boot = P("jqr_boot_brown", 0.05, fabric="leather.cuir_bouilli")
    p_boot_trim = P("jqr_leather_mid", 0.05, fabric="leather.buckskin")
    p_bronze = P("jqr_bronze_ring", 0.04, fabric="metal.bronze")
    p_bone = P("jqr_bone_tooth", 0.04, fabric="armor.lamellar.horn")
    p_braid = P("jqr_braid_black", 0.05, fabric="cloth.wool.fulled")
    p_fletch = P("jqr_fletch_grey", 0.05, fabric="plumage.feathers.raptor")

    # --- 1. HEAD (`jqr_{s}_jaguar_pelt_hood`, `covers_hair=True, covers_face=False`) ---
    # Plush sculpted golden spotted jaguar/leopard head-pelt cowl (`#e2a030` / `#181410`, ZERO spiky porcupine fur-cards!)
    # with 3D feline ears, brow-snout, creamy-white fur brow-trim, two long spotted paw-lappets, long black braided locks,
    # and skin-flush white/charcoal vertical war-paint stripes on cheeks!
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    cowl_bowl = pf.forged_skull_bowl(f"jqr_{s}_pelt_cowl", p_pelt_full, f_brow=0.63, f_low=-0.14, high=1.12, ease=0.017)
    cowl_bowl.paint = dict(p_pelt_full)
    _tag_pbr(cowl_bowl, roughness=0.76, metallic=0.0)

    # Creamy-white fur brow-trim (`#efe6d2`) framing upper forehead & temples along cowl edge!
    angs_br = np.linspace(-0.82, 0.82, 17)
    Q_brow_trim = np.zeros((3, len(angs_br), 3), dtype=np.float64)
    for ri_bt, vf_bt in enumerate((0.0, 0.5, 1.0)):
        for cj_bt, an_bt in enumerate(angs_br):
            scallop = 0.008 * math.sin(cj_bt * 2.2) * vf_bt
            f_bt = (0.68 - 0.06 * vf_bt) - 0.08 * (abs(an_bt) / 0.82) ** 1.4 + scallop
            c_ax = a_mid + up * (f_bt * h_sp)
            Q_brow_trim[ri_bt, cj_bt] = _outside_in_head_pt(c_ax, fwd * math.cos(an_bt) + left * math.sin(an_bt), 0.0155 + 0.003 * (1.0 - vf_bt))
    brow_fur = _solidify_keep_fabric(
        f"jqr_{s}_cream_brow_trim",
        Q_brow_trim,
        p_cream_fur,
        ref_origin=a_mid + up * (0.65 * h_sp),
        thick=0.0055,
        rim_lip=0.0020,
        rigid_joint="Head",
    )

    # Sculpted 3D feline brow-snout, nasal bridge & nose pad sitting fiercely atop his head!
    snout_anchor, _ = lib.anchor_on_part(cowl_bowl, a_mid + up * (0.79 * h_sp) + fwd * 0.14, sink=0.004)
    jag_snout = blob(
        f"jqr_{s}_jag_snout",
        snout_anchor + fwd * 0.018 + up * 0.006,
        (0.046, 0.044, 0.028),
        p_pelt_full, n=14, rows=7, rigid_joint="Head",
    )
    jag_snout.no_conform = True
    nose_anchor, _ = lib.anchor_on_part(jag_snout, snout_anchor + fwd * 0.060, sink=0.004)
    jag_nose = blob(
        f"jqr_{s}_jag_nose_tip",
        nose_anchor + fwd * 0.005,
        (0.015, 0.013, 0.011),
        p_braid, n=10, rows=5, rigid_joint="Head",
    )
    jag_nose.no_conform = True

    head_extras: List[Part] = [cowl_bowl, brow_fur, jag_snout, jag_nose]
    for sgn_e, tag_e in ((-1.0, "R"), (1.0, "L")):
        # Fierce sculpted 3D rounded feline ears + creamy inner ear tuft
        ear_root, _ = lib.anchor_on_part(
            cowl_bowl,
            a_mid + up * (0.98 * h_sp) + left * (sgn_e * 0.084) + fwd * 0.012,
            sink=0.005,
        )
        ear_cup = horn(
            f"jqr_{s}_jag_ear_{tag_e}",
            [ear_root, ear_root + up * 0.024 + left * (sgn_e * 0.012), ear_root + up * 0.044 + left * (sgn_e * 0.016) - fwd * 0.004],
            0.025, 0.009, p_pelt_full, n=10, rows=5, rigid_joint="Head",
        )
        ear_tuft = blob(
            f"jqr_{s}_ear_tuft_{tag_e}",
            ear_root + up * 0.018 + left * (sgn_e * 0.008) + fwd * 0.008,
            (0.011, 0.008, 0.013),
            p_cream_fur, n=8, rows=4, rigid_joint="Head",
        )
        ear_cup.no_conform = True
        ear_tuft.no_conform = True
        head_extras.extend([ear_cup, ear_tuft])

        # Skin-flush white & dark vertical war-paint stripes on cheeks (`+2.6mm` outside-in so it sits flush on skin!)
        for ks_w, (an_sh, p_wp) in enumerate(((0.40, p_warpaint_w), (0.50, p_warpaint_d), (0.60, p_warpaint_w))):
            ck_hi = _outside_in_head_pt(a_mid + up * (0.41 * h_sp), fwd * math.cos(an_sh) + left * (sgn_e * math.sin(an_sh)), 0.0026)
            ck_md = _outside_in_head_pt(a_mid + up * (0.30 * h_sp), fwd * math.cos(an_sh) + left * (sgn_e * math.sin(an_sh)), 0.0026)
            ck_lo = _outside_in_head_pt(a_mid + up * (0.20 * h_sp), fwd * math.cos(an_sh * 0.95) + left * (sgn_e * math.sin(an_sh * 0.95)), 0.0026)
            head_extras.append(
                _strip(
                    f"jqr_{s}_cheek_stripe_{tag_e}_{ks_w}",
                    [ck_hi, ck_md, ck_lo],
                    [0.0075, 0.0085, 0.0060],
                    fwd * 0.8 + left * (sgn_e * 0.5),
                    p_wp, rigid_joint="Head", thick=0.0018,
                )
            )

        # Temple spotted pelt cowl-lappet + long black braided locks streaming down past shoulders!
        lp_0, _ = lib.anchor_on_part(cowl_bowl, a_mid + up * (0.55 * h_sp) + left * (sgn_e * 0.108) + fwd * 0.024, sink=0.004)
        lp_1 = lp_0 - up * 0.085 + left * (sgn_e * 0.016) + fwd * 0.014
        lp_2 = lp_1 - up * 0.090 + left * (sgn_e * 0.018) + fwd * 0.020
        lappet = _strip(
            f"jqr_{s}_cowl_lappet_{tag_e}",
            [lp_0, lp_1, lp_2],
            [0.056, 0.062, 0.052],
            left * (sgn_e * 0.82) + fwd * 0.48,
            p_pelt, rigid_joint="Head", role="drape", thick=0.0075,
        )
        head_extras.append(lappet)

        for kb_i, (fwd_sh, len_b) in enumerate(((0.022, 0.21), (-0.004, 0.24), (-0.028, 0.19))):
            b_p0, _ = lib.anchor_on_part(lappet, lp_0 + fwd * fwd_sh - up * 0.014, sink=0.003)
            b_p1 = b_p0 - up * (0.48 * len_b) + left * (sgn_e * 0.016) + fwd * 0.016
            b_p2 = b_p0 - up * len_b + left * (sgn_e * 0.024) + fwd * 0.026
            br = horn(f"jqr_{s}_temple_braid_{tag_e}_{kb_i}", [b_p0, b_p1, b_p2], 0.0085, 0.0042, p_braid, n=8, rows=8, rigid_joint="Head")
            br.no_conform = True
            bead = blob(f"jqr_{s}_braid_bead_{tag_e}_{kb_i}", b_p2, (0.0085, 0.0085, 0.010), p_bronze if kb_i == 0 else p_bone, n=8, rows=5, rigid_joint="Head")
            bead.no_conform = True
            head_extras.extend([br, bead])

    items.append(
        _compile_hero_piece(
            cid,
            f"jqr_{s}_jaguar_pelt_hood",
            "Sculpted Golden Spotted Jaguar Head-Pelt Cowl, Braided Locks & Cheek War-Paint",
            "head",
            head_extras,
            covers_hair=True,
            covers_face=False,
            allow_clearcoat=False,
        )
    )

    # --- 2. TORSO (`jqr_{s}_jaguar_fur_coat`) ---
    # Golden spotted leopard-pelt sleeveless hunting tunic/jerkin (`#e2a030` / `#181410`, creamy-white scalloped fur border
    # along bottom & shoulders) over forest-green geometric-patterned cloth (`#245838` with ochre key/spiral motifs) +
    # bone/claw necklace + two long spotted paw-lappets & black braids + sheathed spotted-hide hunting dagger at left hip!
    coat_body = torso_tube(f"jqr_{s}_pelt_coat", core.TOP - 0.012, core.WAIST - 0.052, ease=0.020, paint=p_pelt, n=48, rows=20)
    _tag_pbr(coat_body, roughness=0.76, metallic=0.0)

    # Forest-green geometric upper-arm bands + striped forearm war-paint (`ease_end=0.0062` tucks cleanly under bracers!)
    arm_parts_j: List[Part] = []
    for side_nm in (L, R):
        aj, ej, hj = J(side_nm + "Arm"), J(side_nm + "ForeArm"), J(side_nm + "Hand")
        bicep_b = limb_tube(
            f"jqr_{s}_green_armband_{side_nm[0]}",
            None, None, 0.013, p_green,
            n=24, rows=7, ease_end=0.011, start_back=0.048,
            path=[aj, aj + (ej - aj) * 0.74], bvh=core.BVH_A, rmax=0.128, role="sleeve", side=side_nm[0],
        )
        fore_wp = limb_tube(
            f"jqr_{s}_forearm_paint_{side_nm[0]}",
            None, None, 0.0065, p_warpaint_band,
            n=22, rows=6, ease_end=0.0055,
            path=[aj + (ej - aj) * 0.72, ej, ej + (hj - ej) * 0.48], bvh=core.BVH_A, rmax=0.112, role="sleeve", side=side_nm[0],
        )
        arm_parts_j.extend([bicep_b, fore_wp])

    lib.pre_expand_trunk_for_sleeves(coat_body, arm_parts_j)

    # Creamy-white scalloped fur border along the bottom of the jerkin + forest-green geometric collar yoke!
    coat_cream_hem = _jagged_fur_border_ring(
        f"jqr_{s}_coat_cream_border",
        core.WAIST - 0.028,
        core.WAIST - 0.062,
        [coat_body],
        p_cream_fur,
        n_spikes=20,
        jag_amp=0.015,
        flare_out=0.012,
        jags_up=False,
    )
    yoke_j = lib.proud_collar_shawl(f"jqr_{s}_green_geo_yoke", 0.106, p_green, [coat_body], drop=0.086, clearance=0.010)
    sh_cream = lib.proud_collar_shawl(f"jqr_{s}_shoulder_cream_trim", 0.118, p_cream_fur, [coat_body, yoke_j], drop=0.048, clearance=0.013)

    # Bone/claw necklace (7 curved ivory claws + bronze beads on pectoral cord)
    fy_coat = float(coat_body.P[:, :, 1].min())
    fang_parts: List[Part] = []
    for kf, xf_ang in enumerate((-0.44, -0.29, -0.14, 0.0, 0.14, 0.29, 0.44)):
        px_f = math.sin(xf_ang) * 0.092
        py_f = fy_coat - 0.011 + 0.010 * abs(xf_ang)
        pz_f = core.CHEST + 0.048 - 0.012 * (1.0 - abs(xf_ang))
        fg_t = horn(
            f"jqr_{s}_bone_claw_{kf}",
            [[px_f, py_f, pz_f], [px_f * 0.96, py_f - 0.009, pz_f - 0.024], [px_f * 0.92, py_f - 0.003, pz_f - 0.045]],
            0.0075, 0.0018, p_bone, n=8, rows=5,
        )
        fg_t.role = "band"
        fg_t.no_conform = True
        fang_parts.append(fg_t)

    # Forest-green woven waist-sash + dark studded leather belt!
    green_sash = lib.proud_waist_belt(f"jqr_{s}_green_waist_sash", core.WAIST - 0.040, core.WAIST + 0.042, p_green, [coat_body])
    belt_j = lib.proud_waist_belt(f"jqr_{s}_hunting_belt", core.WAIST - 0.020, core.WAIST + 0.016, p_boot, [coat_body, green_sash])
    fy_gs = float(green_sash.P[:, :, 1].min())

    # Two long spotted paw-lappets draping down past shoulders over chest + creamy paw-tips + long black braided locks!
    paw_lapels: List[Part] = []
    for sgn_p, tag_p in ((-1.0, "R"), (1.0, "L")):
        p_pts = [
            [sgn_p * 0.096, fy_coat + 0.016, core.TOP - 0.024],
            [sgn_p * 0.104, fy_coat - 0.014, core.CHEST + 0.020],
            [sgn_p * 0.108, fy_gs - 0.014, core.WAIST + 0.026],
            [sgn_p * 0.110, fy_gs - 0.018, core.WAIST - 0.048],
        ]
        paw_st = _strip(f"jqr_{s}_pelt_paw_lapel_{tag_p}", p_pts, [0.058, 0.066, 0.060, 0.048], [sgn_p * 0.22, -1.0, 0.0], p_pelt, role="band", thick=0.0085)
        paw_pad = blob(f"jqr_{s}_paw_tip_{tag_p}", np.asarray(p_pts[-1]), (0.028, 0.014, 0.024), p_cream_fur, n=10, rows=5, role="band")
        paw_pad.no_conform = True
        paw_lapels.extend([paw_st, paw_pad])
        for kb_c, dx_br in enumerate((-0.020, 0.002)):
            ch_braid = horn(
                f"jqr_{s}_chest_braid_{tag_p}_{kb_c}",
                [
                    [sgn_p * (0.074 + dx_br), fy_coat - 0.010, core.TOP - 0.028],
                    [sgn_p * (0.080 + dx_br), fy_coat - 0.018, core.CHEST + 0.005],
                    [sgn_p * (0.084 + dx_br), fy_gs - 0.019, core.WAIST - 0.038 - 0.030 * kb_c],
                ],
                0.0072, 0.0038, p_braid, n=8, rows=8, role="band",
            )
            ch_braid.no_conform = True
            paw_lapels.append(ch_braid)

    # Sheathed spotted-hide & dark-leather hunting dagger at his left hip (`+X`)!
    lx_b = float(belt_j.P[:, :, 0].max())
    sheath_j = lib.capped_tube(
        f"jqr_{s}_dagger_sheath",
        [[lx_b + 0.010, -0.048, core.WAIST + 0.018], [lx_b + 0.026, -0.008, core.WAIST - 0.105]],
        0.022, 0.012, p_pelt_full, n=10,
    )
    sheath_throat = lib.capped_tube(
        f"jqr_{s}_dagger_throat",
        [[lx_b + 0.008, -0.050, core.WAIST + 0.024], [lx_b + 0.013, -0.040, core.WAIST - 0.006]],
        0.024, 0.023, p_boot, n=10,
    )
    hilt_j = lib.capped_tube(
        f"jqr_{s}_dagger_hilt",
        [[lx_b + 0.002, -0.068, core.WAIST + 0.072], [lx_b + 0.009, -0.049, core.WAIST + 0.020]],
        0.014, 0.016, p_braid, n=10,
    )
    pommel_j = rosette(
        f"jqr_{s}_dagger_pommel",
        np.array([lx_b + 0.001, -0.070, core.WAIST + 0.076]),
        np.array([1.0, -0.3, 0.2]), np.array([0.0, 0.0, 1.0]),
        0.013, p_bone, n=12, thick=0.006, role="band",
    )
    for dg_p in (sheath_j, sheath_throat, hilt_j, pommel_j):
        dg_p.role = "band"
        dg_p.no_conform = True

    torso_parts_j = [coat_body, coat_cream_hem, *arm_parts_j, yoke_j, sh_cream, *fang_parts, green_sash, belt_j, *paw_lapels, sheath_j, sheath_throat, hilt_j, pommel_j]
    torso_ent_j = _compile_hero_piece(
        cid,
        f"jqr_{s}_jaguar_fur_coat",
        "Golden Spotted Leopard-Pelt Hunting Tunic, Forest-Green Cloth, Bone-Claw Necklace & Hip Dagger",
        "torso",
        torso_parts_j,
        allow_clearcoat=False,
    )
    items.append(torso_ent_j)

    # --- 3. GLOVES (`jqr_{s}_ringed_archer_bracers`) ---
    # Dark-brown strapped leather archery bracers (`#4a3020`) with brass & bone rings!
    glv_j: List[Part] = []
    for side_nm in (L, R):
        green_up = sleeve(f"jqr_{s}_bracer_green_cuff_{side_nm[0]}", side_nm, p_green, f0=0.08, f1=0.28, ease=0.012, flare=0.002, rows=5, n=22)
        green_up.role = "cuff"
        green_up.side = side_nm[0]
        bracer_l = sleeve(f"jqr_{s}_archer_bracer_{side_nm[0]}", side_nm, p_bracer, f0=0.38, f1=0.94, ease=0.0135, flare=0.003, rows=8, n=24)
        bracer_l.role = "cuff"
        bracer_l.side = side_nm[0]
        glv_j.extend([green_up, bracer_l])
        for kr_i, (rf0, rf1, p_rng) in enumerate(((0.43, 0.49, p_bronze), (0.58, 0.64, p_bone), (0.73, 0.79, p_bronze), (0.86, 0.92, p_bronze))):
            rng_b = sleeve(f"jqr_{s}_bracer_ring_{side_nm[0]}_{kr_i}", side_nm, p_rng, f0=rf0, f1=rf1, ease=0.0170, flare=0.001, rows=3, n=24)
            rng_b.role = "cuff"
            rng_b.side = side_nm[0]
            glv_j.append(rng_b)
    items.append(
        _compile_hero_piece(
            cid,
            f"jqr_{s}_ringed_archer_bracers",
            "Dark-Brown Strapped Leather Archery Bracers with Brass & Bone Rings",
            "gloves",
            glv_j,
            allow_clearcoat=False,
        )
    )

    # --- 4. LEGS (`jqr_{s}_jaguar_green_trousers`, `legged=True`) & 5. FEET (`jqr_{s}_jaguar_cuffed_boots`) ---
    tr_j, bt_j = lib.tucked_trousers_and_boots(
        f"jqr_{s}_jaguar_green_trousers",
        f"jqr_{s}_jaguar_cuffed_boots",
        p_green_legs,
        p_boot_trim,
        p_boot,
        paint_cuff=p_pelt,
        bag=0.020,
        boot_top=0.46,
    )
    # Forest-green geometric under-skirt flaps + scalloped golden spotted pelt skirt-flaps + draped woven tribal front sash!
    green_under_flaps = pf.forged_pteruges_skirt(
        f"jqr_{s}_green_under_flaps",
        p_green_legs,
        p_green,
        metal_trim_paint=p_green,
        z_bot=core.CROTCH - 0.11,
        n_straps=10,
        with_tassets=False,
    )
    for gu_p in green_under_flaps:
        gu_p.paint = dict(p_green_legs)

    pelt_flaps: List[Part] = []
    for p_tag, an0, an1 in (
        ("front_R", math.radians(-156.0), math.radians(-98.0)),
        ("front_L", math.radians(98.0),   math.radians(156.0)),
        ("back_R",  math.radians(-88.0),  math.radians(-18.0)),
        ("back_L",  math.radians(18.0),   math.radians(88.0)),
    ):
        R_pf, C_pf = 7, 7
        Q_pf = np.zeros((R_pf, C_pf, 3), dtype=np.float64)
        for ri_p in range(R_pf):
            vf_p = ri_p / float(R_pf - 1)
            zz_p = (core.WAIST - 0.028) * (1.0 - vf_p) + (core.CROTCH - 0.055) * vf_p
            c_sp = spine_at(min(max(zz_p, core.CROTCH), core.TOP))
            r_pf = 0.156 + 0.038 * vf_p
            for cj_p in range(C_pf):
                uf_p = cj_p / float(C_pf - 1)
                an_c = an0 + (an1 - an0) * uf_p
                scallop_z = -0.018 * vf_p * math.sin(math.pi * uf_p)
                Q_pf[ri_p, cj_p] = [c_sp[0] + math.sin(an_c) * r_pf, c_sp[1] + math.cos(an_c) * r_pf, zz_p + scallop_z]
        pelt_flaps.append(
            _solidify_keep_fabric(
                f"jqr_{s}_pelt_flap_{p_tag}",
                Q_pf,
                p_pelt,
                ref_origin=np.array([0.0, 0.0, core.CROTCH]),
                thick=0.0055,
                rim_lip=0.0020,
                role="drape",
            )
        )

    # Draped forest-green & ochre woven tribal front/hip sash!
    diag_sash = _strip(
        f"jqr_{s}_green_tribal_sash",
        [
            [0.015, fy_gs - 0.018, core.WAIST - 0.015],
            [-0.012, fy_gs - 0.032, core.CROTCH - 0.010],
            [-0.036, fy_gs - 0.036, core.KNEE + 0.110],
            [-0.048, fy_gs - 0.030, core.KNEE - 0.015],
        ],
        [0.118, 0.134, 0.142, 0.124],
        [-0.12, -0.99, 0.0],
        p_green,
        role="drape",
        thick=0.0060,
    )
    items.append(
        _compile_hero_piece(
            cid,
            f"jqr_{s}_jaguar_green_trousers",
            "Forest-Green & Ochre Geometric Tribal Leggings, Woven Front Sash & Spotted Pelt Flaps",
            "legs",
            tr_j + green_under_flaps + pelt_flaps + [diag_sash],
            legged=True,
            allow_clearcoat=False,
        )
    )

    # Dark-brown multi-strapped leather hunting boots (`#422b1d`) topped with plush golden spotted leopard-fur knee-cuffs!
    boot_cuffs_j: List[Part] = []
    for side_nm in (L, R):
        kj, fj = J(side_nm + "Leg"), J(side_nm + "Foot")
        p_cuff_hi = fj + (kj - fj) * 0.52
        p_cuff_lo = fj + (kj - fj) * 0.35
        fur_cf = limb_tube(
            f"jqr_{s}_boot_fur_cuff_{side_nm[0]}",
            None, None, 0.021, p_pelt,
            n=24, rows=6, ease_end=0.018,
            path=[p_cuff_hi, p_cuff_lo], bvh=core.BVH, role="band", side=side_nm[0],
        )
        fur_cf.no_conform = True
        cream_top = limb_tube(
            f"jqr_{s}_boot_cream_rim_{side_nm[0]}",
            None, None, 0.023, p_cream_fur,
            n=24, rows=3, ease_end=0.022,
            path=[fj + (kj - fj) * 0.55, fj + (kj - fj) * 0.49], bvh=core.BVH, role="band", side=side_nm[0],
        )
        cream_top.no_conform = True
        boot_cuffs_j.extend([fur_cf, cream_top])
        for ks_b, fs_b in enumerate((0.11, 0.19, 0.27, 0.34)):
            ps_b = fj + (kj - fj) * fs_b
            st_b = limb_tube(
                f"jqr_{s}_boot_strap_{side_nm[0]}_{ks_b}",
                None, None, 0.0155, p_bracer,
                n=22, rows=3, path=[ps_b + np.array([0.0, 0.0, 0.009]), ps_b - np.array([0.0, 0.0, 0.009])],
                bvh=core.BVH, role="band", side=side_nm[0],
            )
            st_b.no_conform = True
            boot_cuffs_j.append(st_b)

    items.append(
        _compile_hero_piece(
            cid,
            f"jqr_{s}_jaguar_cuffed_boots",
            "Dark-Brown Multi-Strapped Leather Hunting Boots with Plush Spotted Leopard-Fur Knee-Cuffs",
            "feet",
            bt_j + boot_cuffs_j,
            allow_clearcoat=False,
        )
    )

    # --- 6. BACK (`jqr_{s}_pelt_quiver_tail`) ---
    # Stitched leather arrow quiver packed with grey-fletched hunting arrows + plush spotted feline pelt tail!
    quiv_j = lib.build_quiver_or_case_back(
        f"jqr_{s}_pelt_quiver_tail",
        torso_ent_j,
        p_pelt_full,
        p_boot,
        p_bronze,
        fletch_paint=p_fletch,
        n_projectiles=7,
        tilt_x=-0.13,
    )
    oc_j = quiv_j[0].P.mean(axis=(0, 1))
    jag_tail = horn(
        f"jqr_{s}_jaguar_tail",
        [
            oc_j + np.array([0.008, 0.022, -0.07]),
            oc_j + np.array([0.020, 0.046, -0.25]),
            oc_j + np.array([0.006, 0.068, -0.45]),
            oc_j + np.array([-0.022, 0.086, -0.64]),
            oc_j + np.array([-0.044, 0.096, -0.78]),
        ],
        0.028, 0.018, p_pelt_full, n=12, rows=14, rigid_joint="Spine2", role="drape",
    )
    tail_tip = blob(
        f"jqr_{s}_jaguar_tail_tip",
        oc_j + np.array([-0.046, 0.098, -0.79]),
        (0.020, 0.020, 0.026),
        p_braid, n=10, rows=5, rigid_joint="Spine2", role="drape",
    )
    jag_tail.no_conform = True
    tail_tip.no_conform = True
    quiv_j.extend([jag_tail, tail_tip])

    items.append(
        _compile_hero_piece(
            cid,
            f"jqr_{s}_pelt_quiver_tail",
            "Stitched Leather Quiver with Grey-Fletched Hunting Arrows & Plush Spotted Leopard Tail",
            "back",
            quiv_j,
            allow_clearcoat=False,
        )
    )
    return items


# ===========================================================================================================
# 4. PART A.2: MATU · ISLANDER CYBORG SMUGGLER CHIEF (`islanders.npc_matu_smuggler_chief`, Concept Art)
# ===========================================================================================================

def build_matu_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "islanders"
    items: List[Dict[str, Any]] = []

    p_scalp = P("mtu_scalp_dark", 0.05, fabric="cloth.wool.fulled")
    p_ash = P("mtu_ash_white", 0.04, fabric="cloth.cotton.coarse")
    p_tusk = P("mtu_ivory_tusk", 0.04, fabric="armor.lamellar.horn")
    p_silver_ring = P("mtu_silver_ring", 0.03, fabric="metal.paktong.brushed")
    p_plume_y = P(
        "mtu_plume_yellow", 0.04,
        panels=[PN(0.02, 0.98, "mtu_feather_vane", "mtu_ivory_tusk", "mtu_plume_yellow", 0.92)],
        fabric="plumage.feathers.raptor",
    )
    p_plume_w = P(
        "mtu_ash_white", 0.04,
        panels=[PN(0.02, 0.98, "mtu_feather_vane", "mtu_ivory_tusk", "mtu_ash_white", 0.90)],
        fabric="plumage.feathers.raptor",
    )
    p_plume_o = P(
        "mtu_plume_orange", 0.04,
        panels=[PN(0.02, 0.98, "mtu_feather_vane", "mtu_ivory_tusk", "mtu_plume_orange", 0.92)],
        fabric="plumage.feathers.raptor",
    )
    p_plume_k = P(
        "mtu_plume_black", 0.04,
        panels=[PN(0.02, 0.98, "mtu_feather_vane", "mtu_scalp_dark", "mtu_plume_black", 0.88)],
        fabric="plumage.contour.corvid",
    )

    p_bead_collar = P(
        "mtu_bead_red", 0.04,
        panels=[PN(0.02, 0.98, "mtu_bead_collar", "mtu_plume_yellow", "mtu_bead_red", 0.95)],
        fabric="cloth.weave.twill",
    )
    p_bead_red = P("mtu_cyborg_cable", 0.04, fabric="leather.polished")
    p_bead_blue = P("mtu_bead_blue", 0.04, fabric="beads.glass")
    p_bib = P(
        "mtu_fibre_mat", 0.04,
        panels=[PN(0.02, 0.98, "mtu_shell_bib", "mtu_nacre_pearl", "mtu_fibre_mat", 0.96)],
        fabric="straw.reed.plaited",
    )
    p_silver_scale = P("mtu_nacre_pearl", 0.03, fabric="metal.paktong.brushed")
    p_tapa_sh = P(
        "mtu_tapa_shoulder", 0.06,
        panels=[PN(0.04, 0.96, "mtu_tapa_pat", "mtu_tapa_dark", "mtu_tapa_shoulder", 0.34)],
        fabric="cloth.bark.tapa",
    )
    p_tapa_skirt = P(
        "mtu_tapa_tan", 0.06,
        panels=[PN(0.04, 0.96, "mtu_tapa_pat", "mtu_tapa_dark", "mtu_tapa_tan", 0.32)],
        fabric="cloth.bark.tapa",
    )
    p_leather_matte = P("mtu_tapa_dark", 0.05, fabric="leather.buckskin")
    p_gunmetal = P("mtu_cyborg_gunmetal", 0.04, fabric="metal.steel.hammered")
    p_steel = P("mtu_cyborg_steel", 0.03, fabric="metal.steel.brushed")
    p_cyb_dark = P("mtu_cyborg_dark", 0.04, fabric="metal.iron")
    p_apron = P(
        "mtu_apron_yellow", 0.05,
        panels=[PN(0.02, 0.98, "mtu_apron_stripe", "mtu_apron_crimson", "mtu_apron_yellow", 0.96)],
        fabric="cloth.slops.abaca_stripe",
    )

    _tag_pbr_cyb = {"metallic": 0.88, "roughness": 0.28}
    _tag_pbr_steel = {"metallic": 0.92, "roughness": 0.24}
    _tag_pbr_scale = {"metallic": 0.88, "roughness": 0.24}
    _tag_pbr_tusk = {"metallic": 0.00, "roughness": 0.36}
    _tag_pbr_tapa = {"metallic": 0.00, "roughness": 0.86}

    # --- 1. HEAD (`mtu_{s}_tusk_feather_crest`, `covers_hair=True, covers_face=False`) ---
    # Curving ivory boar-tusks sweeping outward from cheeks/jaw + silver septum nose-ring + skin-flush white tribal
    # brow/cheek war-paint accents + Towering Islander Chief Plume Headdress (sculpted curved 3D feather vanes + central quills)!
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    scalp_m = pf.forged_skull_bowl(f"mtu_{s}_braided_scalp", p_scalp, f_brow=0.73, f_low=-0.06, high=1.06, ease=0.008)
    scalp_m.paint = dict(p_scalp)
    crest_band = crown_band(f"mtu_{s}_braided_headband", p_leather_matte, f0=0.73, f1=0.84, ease=0.015, flare=0.002, rows=4, n=38)
    crest_band.no_conform = True
    red_cord_h = crown_band(f"mtu_{s}_headband_red_tie", p_bead_red, f0=0.76, f1=0.80, ease=0.017, flare=0.001, rows=3, n=38)
    red_cord_h.no_conform = True

    head_m: List[Part] = [scalp_m, crest_band, red_cord_h]

    # Skin-flush white tribal brow & cheek war-paint accents (`+2.6mm` outside-in so it looks painted directly on skin!)
    for sgn_wp, tag_wp in ((-1.0, "R"), (1.0, "L")):
        br_0 = _outside_in_head_pt(a_mid + up * (0.68 * h_sp), fwd * 0.90 + left * (sgn_wp * 0.24), 0.0026)
        br_1 = _outside_in_head_pt(a_mid + up * (0.58 * h_sp), fwd * 0.86 + left * (sgn_wp * 0.36), 0.0026)
        ck_0 = _outside_in_head_pt(a_mid + up * (0.40 * h_sp), fwd * 0.80 + left * (sgn_wp * 0.52), 0.0026)
        ck_1 = _outside_in_head_pt(a_mid + up * (0.29 * h_sp), fwd * 0.78 + left * (sgn_wp * 0.46), 0.0026)
        head_m.append(_strip(f"mtu_{s}_brow_ash_{tag_wp}", [br_0, br_1], [0.015, 0.012], fwd, p_ash, rigid_joint="Head", thick=0.0018))
        head_m.append(_strip(f"mtu_{s}_cheek_ash_{tag_wp}", [ck_0, ck_1], [0.014, 0.010], fwd * 0.7 + left * (sgn_wp * 0.5), p_ash, rigid_joint="Head", thick=0.0018))

    # Towering Islander Chief Plume Headdress: sculpted curved 3D feather vanes + 3D rachis quills!
    crown_top, _ = lib.anchor_on_part(scalp_m, a_mid + up * (1.00 * h_sp) + fwd * 0.02, sink=0.004)
    plume_defs = [
        # 1. Tall sweeping golden-yellow king-plume (`#e2bc34`) arching high & to the right (`-left` = viewer left!)
        ("king_yellow", p_plume_y, p_tusk, False, [0.00, 0.00, 0.00], [-0.01, -0.01, 0.12], [-0.09, 0.01, 0.26], [-0.23, 0.04, 0.29], [0.016, 0.056, 0.068, 0.014]),
        # 2. White serrated cockatoo plume (`#ebeae4`) arching high & to the left (`+left` = viewer right!)
        ("cockatoo_white", p_plume_w, p_tusk, True, [0.01, 0.01, 0.00], [0.04, 0.02, 0.11], [0.10, 0.04, 0.22], [0.17, 0.06, 0.27], [0.015, 0.048, 0.056, 0.014]),
        # 3. Arching burnt-orange (`#c85c28`) plumes
        ("orange_right", p_plume_o, p_tusk, False, [-0.02, 0.00, -0.005], [-0.09, 0.01, 0.09], [-0.18, 0.03, 0.14], [-0.26, 0.05, 0.10], [0.014, 0.046, 0.052, 0.012]),
        ("orange_left",  p_plume_o, p_tusk, False, [0.02, 0.01, -0.005], [0.08, 0.02, 0.07], [0.15, 0.04, 0.10], [0.21, 0.06, 0.06], [0.013, 0.040, 0.044, 0.010]),
        # 4. Arching dark-charcoal (`#22201e`) lower fan plumes framing both temples
        ("charcoal_r1",  p_plume_k, p_scalp, False, [-0.03, 0.01, -0.010], [-0.11, 0.03, 0.04], [-0.19, 0.06, 0.00], [-0.24, 0.08, -0.07], [0.013, 0.036, 0.038, 0.010]),
        ("charcoal_l1",  p_plume_k, p_scalp, False, [0.03, 0.01, -0.010], [0.10, 0.03, 0.05], [0.18, 0.06, 0.02], [0.23, 0.08, -0.05], [0.013, 0.036, 0.038, 0.010]),
        ("charcoal_l2",  p_plume_k, p_scalp, False, [0.03, 0.02, -0.012], [0.09, 0.04, -0.01], [0.14, 0.06, -0.08], [0.17, 0.08, -0.15], [0.012, 0.030, 0.032, 0.009]),
    ]
    for p_nm, p_mat, q_mat, is_serr, d0, d1, d2, d3, w_arr in plume_defs:
        p_root_pl, _ = lib.anchor_on_part(scalp_m, crown_top + left * d0[0] + bk * d0[1] + up * d0[2], sink=0.003)
        pts_pl = [
            p_root_pl,
            crown_top + left * d1[0] + bk * d1[1] + up * d1[2],
            crown_top + left * d2[0] + bk * d2[1] + up * d2[2],
            crown_top + left * d3[0] + bk * d3[1] + up * d3[2],
        ]
        head_m.extend(_sculpted_feather_plume(f"mtu_{s}_plume_{p_nm}", pts_pl, w_arr, fwd, p_mat, q_mat, rigid_joint="Head", serrated=is_serr))

    # Curving ivory boar-tusks (`#eae0cc`) sweeping outward & upward from cheeks/jaw + silver septum nose-ring!
    for sgn_t, tag_t in ((-1.0, "R"), (1.0, "L")):
        st_top, _ = lib.anchor_on_part(crest_band, a_mid + up * (0.74 * h_sp) + left * (sgn_t * 0.105), sink=0.003)
        st_mid = _outside_in_head_pt(a_mid + up * (0.42 * h_sp), left * (sgn_t * 0.88) + fwd * 0.36, 0.016)
        tk_0 = _outside_in_head_pt(a_mid + up * (0.18 * h_sp), fwd * 0.80 + left * (sgn_t * 0.58), 0.018)
        jaw_strap = _strip(
            f"mtu_{s}_tusk_strap_{tag_t}",
            [st_top, st_mid, tk_0],
            [0.014, 0.016, 0.020],
            left * (sgn_t * 0.8) + fwd * 0.5,
            p_leather_matte, rigid_joint="Head", thick=0.0038,
        )
        head_m.append(jaw_strap)
        tk_1 = tk_0 + left * (sgn_t * 0.048) + fwd * 0.024 + up * 0.018
        tk_2 = tk_1 + left * (sgn_t * 0.030) + up * 0.052 - fwd * 0.004
        tk_3 = tk_2 - left * (sgn_t * 0.014) + up * 0.046 - fwd * 0.012
        boar_t = horn(f"mtu_{s}_boar_tusk_{tag_t}", [tk_0, tk_1, tk_2, tk_3], 0.0145, 0.0026, p_tusk, n=10, rows=9, rigid_joint="Head")
        boar_t.no_conform = True
        _tag_pbr(boar_t, **_tag_pbr_tusk)
        head_m.append(boar_t)

    sep_pt = _outside_in_head_pt(a_mid + up * (0.31 * h_sp), fwd, 0.011)
    septum = rosette(
        f"mtu_{s}_septum_ring",
        sep_pt - up * 0.010,
        fwd, left,
        0.0145, p_silver_ring, n=14, thick=0.0045, rigid_joint="Head",
    )
    septum.no_conform = True
    _tag_pbr(septum, **_tag_pbr_steel)
    head_m.append(septum)

    items.append(
        _compile_hero_piece(
            cid,
            f"mtu_{s}_tusk_feather_crest",
            "Towering Islander Chief Plume Headdress, Curving Ivory Boar-Tusks & Silver Septum Ring",
            "head",
            head_m,
            covers_hair=True,
            covers_face=False,
            allow_clearcoat=False,
        )
    )

    # --- 2. TORSO (`mtu_{s}_shell_bib_cyborg_shoulder`, `open_torso=True`!) ---
    # Exposed dark-mahogany chest (`#58382c`) framed by ragged tan tapa/hide shoulder-fringe (`#a88462`),
    # vibrant red-and-yellow banded Islander bead collar, blue-bead necklace, rectangular pectoral bib with overlapping
    # hammered silver coin/shell scales (`#bcc4cc`, `metal=0.88`, `rough=0.24`), and tusked gunmetal right shoulder!
    t_parts_m: List[Part] = []
    bare_m = lib.bare_trunk_surface_pts()

    if s == "f":
        f_band = torso_tube(f"mtu_{s}_tapa_chest_wrap", core.CHEST + 0.042, core.CHEST - 0.052, ease=0.011, paint=p_tapa_sh, n=44, rows=6)
        _tag_pbr(f_band, **_tag_pbr_tapa)
        t_parts_m.append(f_band)

    tapa_yoke = lib.proud_collar_shawl(f"mtu_{s}_tapa_shoulder_vest", 0.122, p_tapa_sh, t_parts_m or None, drop=0.096, clearance=0.011)
    _tag_pbr(tapa_yoke, **_tag_pbr_tapa)
    bead_col = lib.proud_collar_shawl(f"mtu_{s}_red_yellow_bead_collar", 0.076, p_bead_collar, [tapa_yoke], drop=0.060, clearance=0.016)
    _tag_pbr(bead_col, roughness=0.38, metallic=0.0)
    t_parts_m.extend([tapa_yoke, bead_col])

    # Ragged matte-tan tapa/hide chest-fringe strips framing both sides of the pectoral bib!
    for sgn_fr, tag_fr in ((-1.0, "R"), (1.0, "L")):
        for kf_i, (x_fr, z_bot_fr, w_fr) in enumerate(((0.088, core.CHEST - 0.095, 0.036), (0.118, core.CHEST - 0.055, 0.032))):
            pts_fr = []
            for z_st in (core.TOP - 0.045, core.CHEST + 0.025, z_bot_fr):
                near_f = bare_m[(np.abs(bare_m[:, 0] - sgn_fr * x_fr) <= 0.026) & (np.abs(bare_m[:, 2] - z_st) <= 0.026) & (bare_m[:, 1] < 0.0)]
                fy_f = float(near_f[:, 1].min()) if len(near_f) else -0.118
                pts_fr.append([sgn_fr * x_fr, fy_f - 0.012, z_st])
            fr_pt = _strip(f"mtu_{s}_tapa_fringe_{tag_fr}_{kf_i}", pts_fr, [w_fr, w_fr * 0.85, 0.008], [sgn_fr * 0.25, -1.0, 0.0], p_tapa_sh, role="band", thick=0.0040)
            _tag_pbr(fr_pt, **_tag_pbr_tapa)
            t_parts_m.append(fr_pt)

    # Rectangular pectoral bib (`x = -0.068..+0.068`, `z = TOP - 0.060 .. WAIST + 0.028`):
    # Upper 68% hammered silver coin/shell scales (`metal=0.88`, `rough=0.24`) over natural woven mat (`rough=0.82`)!
    R_bb, C_bb = 11, 9
    Q_bb = np.zeros((R_bb, C_bb, 3), dtype=np.float64)
    bib_len = (core.TOP - 0.060) - (core.WAIST + 0.028)
    for ri in range(R_bb):
        vf = ri / float(R_bb - 1)
        zz = (core.TOP - 0.060) * (1.0 - vf) + (core.WAIST + 0.028) * vf
        for cj in range(C_bb):
            uf = (cj / float(C_bb - 1)) * 2.0 - 1.0
            xx = uf * 0.068
            near_sk = bare_m[(np.abs(bare_m[:, 0] - xx) <= 0.026) & (np.abs(bare_m[:, 2] - zz) <= 0.026) & (bare_m[:, 1] < 0.0)]
            fy_sk = float(near_sk[:, 1].min()) if len(near_sk) else -0.125
            if s == "f":
                near_band = bare_m[(np.abs(bare_m[:, 0]) <= 0.095) & (np.abs(bare_m[:, 2] - zz) <= 0.024) & (bare_m[:, 1] < 0.0)]
                if len(near_band):
                    fy_sk = min(fy_sk, float(near_band[:, 1].min()) + 0.004 * abs(uf))
            Q_bb[ri, cj] = [xx, fy_sk - 0.014, zz]
    shell_bib = _solidify_keep_fabric(
        f"mtu_{s}_silver_scale_bib",
        Q_bb,
        p_bib,
        ref_origin=np.array([0.0, 0.0, core.CHEST]),
        thick=0.0052,
        rim_lip=0.0020,
        role="band",
    )
    _tag_pbr(shell_bib, roughness=0.82, metallic=0.0, pbr_bands=[(0.0, bib_len * 0.68, 0.88, 0.24)])
    t_parts_m.append(shell_bib)

    # Overlapping 3D hammered silver coin/shell scales across upper pectoral bib!
    for r_d in (1, 2, 4, 6):
        c_list = (1, 3, 5, 7) if (r_d % 2 == 1) else (2, 4, 6)
        for c_d in c_list:
            p_disc = Q_bb[r_d, c_d].copy()
            d_pt = rosette(f"mtu_{s}_silver_coin_{r_d}_{c_d}", p_disc + np.array([0.0, -0.004, 0.0]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.0125, p_silver_scale, n=12, thick=0.0042, role="band")
            d_pt.no_conform = True
            _tag_pbr(d_pt, **_tag_pbr_scale)
            t_parts_m.append(d_pt)

    blue_strand = horn(
        f"mtu_{s}_blue_bead_strand",
        [
            [-0.074, Q_bb[0, 1, 1] - 0.008, core.TOP - 0.048],
            [-0.084, Q_bb[3, 0, 1] - 0.010, core.CHEST + 0.015],
            [-0.046, Q_bb[4, 2, 1] - 0.012, core.CHEST - 0.016],
            [0.028, Q_bb[2, 5, 1] - 0.010, core.CHEST + 0.034],
        ],
        0.0075, 0.0075, p_bead_blue, n=8, rows=9, role="band",
    )
    blue_strand.no_conform = True
    _tag_pbr(blue_strand, roughness=0.32, metallic=0.0)
    t_parts_m.append(blue_strand)

    # RIGHT-ARM TUSKED CYBORG SHOULDER & BICEP (`-X` = `RightArm`, `metal=0.88`, `rough=0.28` + crimson cables + massive tusks!)
    cyb_pauldron = pf.forged_pauldrons(
        f"mtu_{s}_cyborg_deltoid",
        p_gunmetal,
        trim_paint=p_steel,
        sides=("Right",),
        lames=4,
        haute_piece=True,
        ease=0.030,
        dr=0.014,
    )
    _tag_pbr(cyb_pauldron, **_tag_pbr_cyb)
    t_parts_m.extend(cyb_pauldron)

    aj_r, ej_r = J("RightArm"), J("RightForeArm")
    cyb_bicep = limb_tube(
        f"mtu_{s}_cyborg_bicep_R",
        None, None, 0.020, p_gunmetal,
        n=24, rows=8, ease_end=0.016, start_back=0.038,
        path=[aj_r, aj_r + (ej_r - aj_r) * 0.90], bvh=core.BVH_A, rmax=0.138, role="sleeve", side="R",
    )
    _tag_pbr(cyb_bicep, **_tag_pbr_cyb)
    t_parts_m.append(cyb_bicep)

    # Crimson hydraulic cable snaking over Right cybernetic bicep!
    bicep_cable = horn(
        f"mtu_{s}_cyb_bicep_cable_R",
        [
            aj_r + np.array([-0.042, 0.028, 0.018]),
            aj_r + (ej_r - aj_r) * 0.42 + np.array([-0.056, -0.010, 0.005]),
            aj_r + (ej_r - aj_r) * 0.84 + np.array([-0.046, -0.028, 0.000]),
        ],
        0.0075, 0.0070, p_bead_red, n=8, rows=8, rigid_joint="RightArm", side="R",
    )
    bicep_cable.no_conform = True
    t_parts_m.append(bicep_cable)

    # 3 massive curved ivory boar-tusks lashed onto his mechanical right shoulder pauldron!
    sh_tusk_specs = [
        (aj_r + np.array([0.008, -0.022, 0.058]), np.array([-0.018, -0.018, 0.095]), 0.017),
        (aj_r + np.array([-0.048, -0.020, 0.020]), np.array([-0.105, -0.024, 0.062]), 0.016),
        (aj_r + np.array([-0.064, 0.006, -0.036]), np.array([-0.112, -0.014, 0.034]), 0.015),
    ]
    for kt_s, (p_r0, d_tip, r_tk) in enumerate(sh_tusk_specs):
        p_r1 = p_r0 + 0.55 * d_tip + np.array([-0.014, 0.0, -0.012])
        p_r2 = p_r0 + d_tip
        ctk = horn(f"mtu_{s}_cyb_sh_tusk_{kt_s}", [p_r0, p_r1, p_r2], r_tk, 0.003, p_tusk, n=10, rows=8, rigid_joint="RightArm", side="R")
        ctk.no_conform = True
        _tag_pbr(ctk, **_tag_pbr_tusk)
        t_parts_m.append(ctk)

    torso_ent_m = _compile_hero_piece(
        cid,
        f"mtu_{s}_shell_bib_cyborg_shoulder",
        "Hammered Silver Coin-Scale Bib, Red-Yellow Bead Collar & Tusked Gunmetal Right Shoulder",
        "torso",
        t_parts_m,
        open_torso=True,
        allow_clearcoat=False,
    )
    items.append(torso_ent_m)

    # --- 3. GLOVES (`mtu_{s}_cyborg_right_arm`, `hide_right_arm_full=True`!) ---
    # Beefy segmented dark-gunmetal cybernetic Right Arm (`#383e46`, `metal=0.88`, `rough=0.28`) with crimson hydraulic
    # cables (`#b82824`), massive curved ivory boar-tusks on outer forearm & spiked wrist-collar, and mechanical fingers!
    # Left arm stays natural dark skin with a dark woven bicep band & subtle ash forearm accents!
    glv_m: List[Part] = []
    hj_r = J("RightHand")
    u_fa_r = hj_r - ej_r
    u_fa_r_n = u_fa_r / max(float(np.linalg.norm(u_fa_r)), 1e-8)
    e1_r, e2_r = frame(u_fa_r_n)

    cyb_elbow = sleeve(f"mtu_{s}_cyb_elbow_R", R, p_steel, f0=0.46, f1=0.58, ease=0.021, flare=0.002, rows=4, n=24)
    cyb_elbow.role = "cuff"
    cyb_elbow.side = "R"
    _tag_pbr(cyb_elbow, **_tag_pbr_steel)

    cyb_fore = sleeve(f"mtu_{s}_cyb_forearm_R", R, p_gunmetal, f0=0.50, f1=0.98, ease=0.019, flare=0.004, rows=10, n=24)
    cyb_fore.role = "cuff"
    cyb_fore.side = "R"
    _tag_pbr(cyb_fore, **_tag_pbr_cyb)

    cyb_wrist = sleeve(f"mtu_{s}_cyb_wrist_collar_R", R, p_steel, f0=0.86, f1=1.00, ease=0.024, flare=0.003, rows=4, n=24)
    cyb_wrist.role = "cuff"
    cyb_wrist.side = "R"
    _tag_pbr(cyb_wrist, **_tag_pbr_steel)
    glv_m.extend([cyb_elbow, cyb_fore, cyb_wrist])

    # Crimson hydraulic cables (`#b82824`) + steel hydraulic pistons along RightForeArm!
    for kc_i, ang_c in enumerate((-0.35, 1.35)):
        d_c0 = e1_r * math.cos(ang_c) + e2_r * math.sin(ang_c)
        d_c1 = e1_r * math.cos(ang_c + 0.55) + e2_r * math.sin(ang_c + 0.55)
        cab = horn(
            f"mtu_{s}_cyb_hyd_cable_R_{kc_i}",
            [
                ej_r + u_fa_r * 0.08 + d_c0 * 0.048,
                ej_r + u_fa_r * 0.45 + 0.5 * (d_c0 + d_c1) * 0.050,
                ej_r + u_fa_r * 0.84 + d_c1 * 0.044,
            ],
            0.0072, 0.0068, p_bead_red, n=8, rows=8, rigid_joint="RightForeArm", side="R",
        )
        cab.no_conform = True
        glv_m.append(cab)

    for kp_i, ang_p in enumerate((0.45, 2.55)):
        d_rad = e1_r * math.cos(ang_p) + e2_r * math.sin(ang_p)
        pist = lib.capped_tube(
            f"mtu_{s}_cyb_piston_R_{kp_i}",
            [ej_r + u_fa_r * 0.12 + d_rad * 0.046, ej_r + u_fa_r * 0.68 + d_rad * 0.040],
            0.0085, 0.0075, p_steel, n=8, rigid_joint="RightForeArm",
        )
        pist.no_conform = True
        pist.side = "R"
        _tag_pbr(pist, **_tag_pbr_steel)
        glv_m.append(pist)

    # Mechanical gunmetal palm & 5 articulated gunmetal fingers!
    hand_tip_r = J("RightHandMiddle1")
    mech_palm = limb_tube(
        f"mtu_{s}_cyb_palm_R",
        None, None, 0.010, p_cyb_dark,
        n=20, rows=5, ease_end=0.009,
        path=[hj_r - u_fa_r_n * 0.018, hand_tip_r + (hand_tip_r - hj_r) * 0.16],
        bvh=core.BVH_A, rmax=0.088, role="cuff", side="R",
    )
    _tag_pbr(mech_palm, **_tag_pbr_cyb)
    glv_m.append(mech_palm)

    for d_nm in ("Thumb", "Index", "Middle", "Ring", "Pinky"):
        j1 = J(f"RightHand{d_nm}1")
        j2 = J(f"RightHand{d_nm}2")
        j3 = J(f"RightHand{d_nm}3")
        j_root = j1 - (j2 - j1) * 0.30
        j_end = j3 + (j3 - j2) * 1.05
        dig = horn(
            f"mtu_{s}_mechdigit_R_{d_nm}",
            [j_root, j1, j2, j3, j_end],
            0.0130 if d_nm == "Thumb" else 0.0116,
            0.0068,
            p_gunmetal, n=10, rows=8, side="R",
        )
        dig.no_conform = True
        _tag_pbr(dig, **_tag_pbr_cyb)
        glv_m.append(dig)

    # Massive curved ivory boar-tusks on outer cybernetic forearm & spiked wrist-collar!
    fa_tusks = [
        (ej_r + u_fa_r * 0.22 - np.array([0.044, 0.010, 0.0]), np.array([-0.082, -0.022, 0.072]), 0.0155, "RightForeArm"),
        (ej_r + u_fa_r * 0.54 - np.array([0.040, 0.012, 0.0]), np.array([-0.068, -0.018, 0.048]), 0.0135, "RightForeArm"),
        (ej_r + u_fa_r * 0.91 - np.array([0.036, 0.004, 0.0]), np.array([-0.062, -0.008, 0.016]), 0.0110, "RightForeArm"),
        (ej_r + u_fa_r * 0.91 + np.array([0.030, -0.012, 0.0]), np.array([0.052, -0.010, 0.014]), 0.0100, "RightForeArm"),
    ]
    for kt_f, (pr0, d_f, r_f, rj_f) in enumerate(fa_tusks):
        ftk = horn(
            f"mtu_{s}_cyb_fa_tusk_{kt_f}",
            [pr0, pr0 + 0.55 * d_f, pr0 + d_f],
            r_f, 0.0025, p_tusk, n=9, rows=7, rigid_joint=rj_f, side="R",
        )
        ftk.no_conform = True
        _tag_pbr(ftk, **_tag_pbr_tusk)
        glv_m.append(ftk)

    # Left Arm (`L`): Dark ribbed woven Islander bicep band (`#442d1e`) — natural dark skin on forearm & hand!
    aj_l, ej_l = J("LeftArm"), J("LeftForeArm")
    l_bicep = limb_tube(
        f"mtu_{s}_left_bicep_band",
        None, None, 0.012, p_leather_matte,
        n=22, rows=5, ease_end=0.011,
        path=[aj_l + (ej_l - aj_l) * 0.34, aj_l + (ej_l - aj_l) * 0.62],
        bvh=core.BVH_A, rmax=0.115, role="cuff", side="L",
    )
    _tag_pbr(l_bicep, roughness=0.84, metallic=0.0)
    glv_m.append(l_bicep)

    items.append(
        _compile_hero_piece(
            cid,
            f"mtu_{s}_cyborg_right_arm",
            "Beefy Segmented Gunmetal Right-Arm Cyborg Prosthetic with Crimson Cables, Ivory Tusks & Left Bicep Band",
            "gloves",
            glv_m,
            allow_clearcoat=False,
            hide_right_arm_full=True,
        )
    )

    # --- 4. LEGS (`mtu_{s}_woven_apron_tattered_hide`, `legged=True`!) ---
    # Fitted dark waist/hip breechclout covering pelvis & glutes 100% cleanly (ZERO glute gap, ZERO shiny thigh buckets!)
    # draped with layered organic ragged matte-tan tapa-barkcloth & hide strips (`#9e7a58`, `rough=0.86`, `metal=0.0`),
    # bright yellow-and-crimson striped woven front apron, studded dark leather belt, and 3 curved ivory tusks on left hip!
    breech_seat_m = torso_tube(
        f"mtu_{s}_breech_seat",
        core.WAIST + 0.022,
        core.CROTCH - 0.032,
        ease=0.014,
        paint=p_leather_matte,
        n=44,
        rows=8,
        hull_from=core.WAIST,
        role="trunk",
    )
    _tag_pbr(breech_seat_m, roughness=0.86, metallic=0.0)
    breech_legs_m: List[Part] = []
    for side_nm in (L, R):
        hip_j, knee_j = J(side_nm + "UpLeg"), J(side_nm + "Leg")
        bl_pt = limb_tube(
            f"mtu_{s}_breech_leg_{side_nm[0]}",
            None, None, 0.013, p_leather_matte,
            n=22, rows=6, ease_end=0.010, start_back=0.05,
            path=[hip_j, hip_j + (knee_j - hip_j) * 0.21],
            rmax=0.20, role="leg", side=side_nm[0],
        )
        _tag_pbr(bl_pt, roughness=0.86, metallic=0.0)
        breech_legs_m.append(bl_pt)

    hip_belt_m = lib.proud_waist_belt(f"mtu_{s}_studded_hip_belt", core.WAIST - 0.038, core.WAIST + 0.022, p_leather_matte, [breech_seat_m])
    _tag_pbr(hip_belt_m, roughness=0.76, metallic=0.0)
    fy_mb = float(hip_belt_m.P[:, :, 1].min())

    # Brass belt studs + blue waist bead strand along studded leather belt!
    belt_studs_m: List[Part] = []
    for ks_m, an_st in enumerate(np.linspace(-2.4, 2.4, 9)):
        c_sp_b = spine_at(core.WAIST - 0.008)
        u_st = np.array([math.sin(an_st), math.cos(an_st), 0.0])
        p_st, n_st = lib.anchor_on_part(hip_belt_m, c_sp_b + u_st * 0.18, sink=-0.003)
        st_d = rosette(f"mtu_{s}_belt_stud_{ks_m}", p_st, n_st, np.array([0.0, 0.0, 1.0]), 0.0075, p_silver_scale, n=8, thick=0.004, role="band")
        st_d.no_conform = True
        _tag_pbr(st_d, **_tag_pbr_scale)
        belt_studs_m.append(st_d)

    # Bright yellow-and-crimson striped woven front apron (`#dec038` / `#be2822`)
    R_ap, C_ap = 10, 9
    Q_ap = np.zeros((R_ap, C_ap, 3), dtype=np.float64)
    for ri in range(R_ap):
        vf = ri / float(R_ap - 1)
        for cj in range(C_ap):
            uf = (cj / float(C_ap - 1)) * 2.0 - 1.0
            jag = -0.022 * abs(math.sin(cj * 2.3)) * (vf ** 1.8)
            zz = (core.WAIST + 0.012) * (1.0 - vf) + (core.CROTCH - 0.068 + jag) * vf
            xx = uf * (0.102 + 0.010 * vf) - 0.012
            Q_ap[ri, cj] = [xx, fy_mb - 0.010 - 0.012 * vf, zz]
    apron_m = _solidify_keep_fabric(
        f"mtu_{s}_yellow_crimson_apron",
        Q_ap,
        p_apron,
        ref_origin=np.array([0.0, 0.0, core.CROTCH]),
        thick=0.0046,
        rim_lip=0.0018,
        role="drape",
    )
    _tag_pbr(apron_m, roughness=0.84, metallic=0.0)

    # Layered, organic, ragged matte-tan tapa-barkcloth & hide strips (`#9e7a58`, `rough=0.86`, `metal=0.0`)!
    tapa_strips_m: List[Part] = []
    strip_specs_m = [
        # (name_tag, an0_deg, an1_deg, z_bot, flare_r)
        ("flank_R_front", -132.0, -96.0, core.KNEE - 0.085, 0.048),
        ("flank_R_back",  -92.0,  -48.0, core.KNEE - 0.030, 0.056),
        ("flank_L_front",  98.0,  134.0, core.KNEE - 0.045, 0.046),
        ("flank_L_back",   48.0,   92.0, core.KNEE - 0.075, 0.054),
        ("rear_R",        -44.0,   -8.0, core.CROTCH - 0.145, 0.036),
        ("rear_L",          8.0,   44.0, core.CROTCH - 0.145, 0.036),
    ]
    for st_tag, a0_d, a1_d, z_b_st, fl_st in strip_specs_m:
        R_ts, C_ts = 9, 6
        Q_ts = np.zeros((R_ts, C_ts, 3), dtype=np.float64)
        a0_r, a1_r = math.radians(a0_d), math.radians(a1_d)
        for ri_s in range(R_ts):
            vf_s = ri_s / float(R_ts - 1)
            zz_s = (core.WAIST - 0.022) * (1.0 - vf_s) + z_b_st * vf_s
            c_sp_s = spine_at(min(max(zz_s, core.CROTCH), core.TOP))
            for cj_s in range(C_ts):
                uf_s = cj_s / float(C_ts - 1)
                an_s = a0_r + (a1_r - a0_r) * uf_s
                taper_w = 1.0 - 0.22 * vf_s
                an_eff = 0.5 * (a0_r + a1_r) + (an_s - 0.5 * (a0_r + a1_r)) * taper_w
                # Organic wave & ragged tip drop
                wave_r = 0.008 * math.sin(vf_s * 4.5 + cj_s * 1.3)
                r_st = 0.148 + fl_st * (vf_s ** 1.15) + wave_r
                rag_z = -0.026 * vf_s * (1.0 - abs(2.0 * uf_s - 1.0))
                Q_ts[ri_s, cj_s] = [c_sp_s[0] + math.sin(an_eff) * r_st, c_sp_s[1] + math.cos(an_eff) * r_st, zz_s + rag_z]
        ts_pt = _solidify_keep_fabric(
            f"mtu_{s}_tapa_strip_{st_tag}",
            Q_ts,
            p_tapa_skirt,
            ref_origin=np.array([0.0, 0.0, core.CROTCH]),
            thick=0.0040,
            rim_lip=0.0014,
            role="drape",
        )
        _tag_pbr(ts_pt, **_tag_pbr_tapa)
        tapa_strips_m.append(ts_pt)

    # Cluster of 3 large curved ivory tusks (`#eae0cc`) hanging from his left hip (`+X`)!
    lx_m = float(hip_belt_m.P[:, :, 0].max())
    hip_tusks_m: List[Part] = []
    for kt_h, (dy_h, dz_end, dx_end, r0_h) in enumerate((
        (-0.048, -0.068, 0.115, 0.022),
        (-0.018, -0.095, 0.098, 0.019),
        ( 0.014, -0.052, 0.088, 0.017),
    )):
        ht_p0 = np.array([lx_m - 0.004, dy_h, core.WAIST + 0.012])
        ht_p1 = np.array([lx_m + 0.028, dy_h + 0.012, core.WAIST - 0.062])
        ht_p2 = np.array([lx_m + 0.62 * dx_end, dy_h + 0.025, core.CROTCH + dz_end * 0.65])
        ht_p3 = np.array([lx_m + dx_end, dy_h + 0.036, core.CROTCH + dz_end * 0.45 + 0.018])
        ht_pt = horn(f"mtu_{s}_hip_ivory_tusk_{kt_h}", [ht_p0, ht_p1, ht_p2, ht_p3], r0_h, 0.004, p_tusk, n=10, rows=9, role="band")
        ht_pt.no_conform = True
        _tag_pbr(ht_pt, **_tag_pbr_tusk)
        hip_tusks_m.append(ht_pt)

    # Subtle skin-flush white ash chevron war-paint strokes directly on bare front thighs (`+2.4mm`, NO bulky tubes!)
    thigh_ash_m: List[Part] = []
    for side_nm, sx_th in ((L, 1.0), (R, -1.0)):
        uj, kj = J(side_nm + "UpLeg"), J(side_nm + "Leg")
        for kc_th, f_th in enumerate((0.40, 0.56, 0.70)):
            c_th = uj + (kj - uj) * f_th
            pts_chv = []
            for an_ch, dz_ch in ((-0.42, -0.018), (0.0, 0.012), (0.42, -0.018)):
                d_ch = np.array([sx_th * math.sin(an_ch), -math.cos(an_ch), 0.0])
                d_ch /= float(np.linalg.norm(d_ch))
                h_th = first_hit(c_th + np.array([0.0, 0.0, dz_ch]), d_ch, maxd=0.16)
                r_th = float(h_th) if (h_th is not None and 0.03 < h_th < 0.14) else 0.075
                pts_chv.append(c_th + np.array([0.0, 0.0, dz_ch]) + d_ch * (r_th + 0.0024))
            chv_pt = _strip(f"mtu_{s}_thigh_ash_{side_nm[0]}_{kc_th}", pts_chv, [0.008, 0.011, 0.008], [0.0, -1.0, 0.0], p_ash, role="band", thick=0.0018, side=side_nm[0])
            _tag_pbr(chv_pt, roughness=0.88, metallic=0.0)
            thigh_ash_m.append(chv_pt)

    breech_all_m = [breech_seat_m, *breech_legs_m]
    items.append(
        _compile_hero_piece(
            cid,
            f"mtu_{s}_woven_apron_tattered_hide",
            "Fitted Islander Breechclout, Matte-Tan Tapa Strips, Yellow-Crimson Woven Apron & Hip Tusks",
            "legs",
            [*breech_all_m, hip_belt_m, *belt_studs_m, apron_m, *tapa_strips_m, *hip_tusks_m, *thigh_ash_m],
            legged=True,
            allow_clearcoat=False,
            breech_hide_parts=breech_all_m,
        )
    )

    # --- 5. FEET (`mtu_{s}_barefoot_anklets`, `open_feet=True`) ---
    # Subtle matte white tribal ankle-paint bands above malleolus so Matu stands 100% barefoot just like the concept art!
    ft_m: List[Part] = []
    for side_nm in (L, R):
        fj, kj = J(side_nm + "Foot"), J(side_nm + "Leg")
        p_a0 = fj + (kj - fj) * 0.21
        p_a1 = fj + (kj - fj) * 0.27
        ank = limb_tube(
            f"mtu_{s}_ash_anklepaint_{side_nm[0]}",
            None, None, 0.0028, p_ash,
            n=20, rows=3, ease_end=0.0028,
            path=[p_a1, p_a0], bvh=core.BVH, role="band", side=side_nm[0],
        )
        ank.no_conform = True
        _tag_pbr(ank, roughness=0.88, metallic=0.0)
        ft_m.append(ank)

    items.append(
        _compile_hero_piece(
            cid,
            f"mtu_{s}_barefoot_anklets",
            "Subtle White Tribal Ankle-Paint Bands (Bare Islander Feet)",
            "feet",
            ft_m,
            open_feet=True,
            allow_clearcoat=False,
        )
    )

    # --- 6. BACK (`mtu_{s}_slung_smuggler_bow`) ---
    quiv_m = lib.build_quiver_or_case_back(
        f"mtu_{s}_slung_smuggler_bow",
        torso_ent_m,
        p_tapa_skirt,
        p_tapa_skirt,
        p_bead_red,
        fletch_paint=p_plume_o,
        n_projectiles=5,
        tilt_x=-0.13,
    )
    oc_m = quiv_m[0].P.mean(axis=(0, 1)) + np.array([0.0, 0.032, 0.0])
    bow_pts_m = [
        oc_m + np.array([-0.24, 0.018,  0.46]),
        oc_m + np.array([-0.11, 0.028,  0.22]),
        oc_m + np.array([ 0.02, 0.030,  0.00]),
        oc_m + np.array([ 0.14, 0.024, -0.22]),
        oc_m + np.array([ 0.25, 0.014, -0.44]),
    ]
    slung_bow_m = lib.capped_tube(f"mtu_{s}_pale_smuggler_bow", bow_pts_m, 0.014, 0.010, p_tusk, n=10, rigid_joint="Spine2")
    slung_bow_m.no_conform = True
    quiv_m.append(slung_bow_m)
    for kb_m, u_bm in enumerate((0.22, 0.76)):
        idx_bm = min(3, int(u_bm * 4))
        p_b0 = np.asarray(bow_pts_m[idx_bm])
        p_b1 = p_b0 + (np.asarray(bow_pts_m[idx_bm + 1]) - p_b0) * 0.35
        rb_m = lib.capped_tube(f"mtu_{s}_bow_red_band_{kb_m}", [p_b0, p_b1], 0.016, 0.016, p_bead_red, n=10, rigid_joint="Spine2")
        rb_m.no_conform = True
        quiv_m.append(rb_m)

    items.append(
        _compile_hero_piece(
            cid,
            f"mtu_{s}_slung_smuggler_bow",
            "Red-Banded Smuggler Longbow & Woven Reed Quiver Slung Across Back",
            "back",
            quiv_m,
            allow_clearcoat=False,
        )
    )
    return items


# ===========================================================================================================
# 5. PART A.3: RORRI THE BRAGGART · FELLGANG RAIDER CHAMPION (`fellgangs.pc_rorri_the_braggart`, Concept Art)
# ===========================================================================================================

def build_rorri_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "fellgangs"
    items: List[Dict[str, Any]] = []

    p_mane = P("rrr_mane_white", 0.05, fabric="fur.sable.sheared")
    p_ear_skin = P("rrr_skin_pale", 0.03, fabric="leather.buckskin")
    p_mask_red = P("rrr_crimson_mask", 0.04, fabric="cloth.cotton.coarse")
    p_rune_ink = P("rrr_rune_black", 0.03, fabric="cloth.cotton.coarse")
    p_baldric = P("rrr_baldric_ochre", 0.05, fabric="leather.cuir_bouilli")
    p_belt_yel = P("rrr_belt_yellow", 0.05, fabric="leather.cuir_bouilli")
    p_corset = P(
        "rrr_corset_slate", 0.05,
        panels=[PN(0.04, 0.96, "rrr_daub_pat", "rrr_skirt_slate", "rrr_corset_slate", 0.24)],
        fabric="leather.buckskin",
    )
    p_skirt_slate = P("rrr_skirt_slate", 0.06, fabric="cloth.wool.fulled")
    p_fur = P("rrr_shaggy_fur", 0.07, fabric="fur.wolf")
    p_pouch = P("rrr_pouch_brown", 0.05, fabric="leather.foundry.pigskin")
    p_cuff_brn = P("rrr_cuff_brown", 0.05, fabric="leather.foundry.pigskin")
    p_wrap_red = P("rrr_crimson_wrap", 0.05, fabric="leather.buckskin")
    p_kilt_red = P(
        "rrr_crimson_kilt", 0.05,
        panels=[PN(0.04, 0.96, "rrr_plaid_pat", "rrr_crimson_wrap", "rrr_crimson_kilt", 0.18)],
        fabric="leather.buckskin",
    )
    p_linen = P("rrr_linen_white", 0.05, fabric="cloth.cotton.coarse")
    p_spike = P("rrr_spike_steel", 0.03, fabric="metal.steel.brushed")
    p_iron = P("rrr_iron_dark", 0.04, fabric="metal.iron")
    p_brass_bkl = P("rrr_buckle_brass", 0.03, fabric="metal.brass")

    _tag_pbr_spike = {"metallic": 0.88, "roughness": 0.26}
    _tag_pbr_bkl = {"metallic": 0.88, "roughness": 0.28}

    # --- 1. HEAD (`rrr_{s}_warband_white_mane`, `covers_hair=True, covers_face=False`) ---
    # Wild, jagged, shoulder-sweeping platinum-white Fellgang mane (`#ede6d6`), pointed raider ears, AND
    # fierce skin-flush blood-crimson diamond/bandit war-paint mask (`#9e2620`) across eyes & upper nose (NO cloth tie!)
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    mane_cap = pf.forged_skull_bowl(f"rrr_{s}_white_mane_cap", p_mane, f_brow=0.70, f_low=-0.16, high=1.13, ease=0.017)
    mane_cap.paint = dict(p_mane)
    _tag_pbr(mane_cap, roughness=0.78, metallic=0.0)

    head_r: List[Part] = [mane_cap]

    # Sharp layered platinum-white side-locks framing his face + pointed raider ears jutting boldly outward!
    for sgn_b, tag_b in ((-1.0, "R"), (1.0, "L")):
        b0, _ = lib.anchor_on_part(mane_cap, a_mid + up * (0.82 * h_sp) + fwd * 0.11 + left * (sgn_b * 0.022), sink=0.004)
        b1 = _outside_in_head_pt(a_mid + up * (0.58 * h_sp), fwd * 0.68 + left * (sgn_b * 0.66), 0.016)
        b2 = b1 - up * 0.115 + left * (sgn_b * 0.042) + fwd * 0.008
        head_r.append(_strip(f"rrr_{s}_face_lock_{tag_b}", [b0, b1, b2], [0.048, 0.052, 0.008], left * (sgn_b * 0.65) + fwd * 0.65, p_mane, rigid_joint="Head", thick=0.0085))

        s0, _ = lib.anchor_on_part(mane_cap, a_mid + up * (0.64 * h_sp) + left * (sgn_b * 0.105) + fwd * 0.01, sink=0.004)
        s1 = s0 - up * 0.105 + left * (sgn_b * 0.056) - fwd * 0.012
        s2 = s1 - up * 0.115 + left * (sgn_b * 0.048) - fwd * 0.018
        head_r.append(_strip(f"rrr_{s}_sweep_lock_{tag_b}", [s0, s1, s2], [0.054, 0.046, 0.008], left * (sgn_b * 0.85) + bk * 0.35, p_mane, rigid_joint="Head", thick=0.0085))

        # Sculpted 3D pale pointed raider ear (`#dcd2ca`) + iron ear-ring!
        ear_p0 = _outside_in_head_pt(a_mid + up * (0.44 * h_sp), left * sgn_b + fwd * 0.06, 0.002)
        ear_p1 = ear_p0 + left * (sgn_b * 0.026) + up * 0.014 - fwd * 0.010
        ear_p2 = ear_p1 + left * (sgn_b * 0.024) + up * 0.018 - fwd * 0.014
        pt_ear = horn(f"rrr_{s}_pointed_ear_{tag_b}", [ear_p0, ear_p1, ear_p2], 0.013, 0.0022, p_ear_skin, n=8, rows=5, rigid_joint="Head")
        pt_ear.no_conform = True
        _tag_pbr(pt_ear, roughness=0.72, metallic=0.0)
        head_r.append(pt_ear)

    # 11 wild jagged shoulder-sweeping back hair-spikes cascading down his upper back!
    lock_angles = (-0.88, -0.68, -0.48, -0.28, -0.10, 0.10, 0.28, 0.48, 0.68, 0.88, 1.04)
    for kl, an_l in enumerate(lock_angles):
        d_lk = bk * math.cos(an_l) + left * math.sin(an_l)
        p_l0, _ = lib.anchor_on_part(mane_cap, a_mid + up * (0.48 * h_sp) + d_lk * 0.125, sink=0.004)
        len_lk = 0.27 + 0.06 * ((kl % 3) * 0.5)
        flare_y = 0.075 + 0.028 * (kl % 2)
        sweep_x = 0.055 * (1.0 if an_l >= 0 else -1.0)
        p_l1 = p_l0 - up * (0.44 * len_lk) + d_lk * (0.48 * flare_y) + left * (0.45 * sweep_x)
        p_l2 = p_l0 - up * len_lk + d_lk * flare_y + left * sweep_x
        head_r.append(_strip(f"rrr_{s}_mane_spike_{kl}", [p_l0, p_l1, p_l2], [0.062, 0.054, 0.008], d_lk, p_mane, rigid_joint="Head", role="drape", thick=0.009))

    # Fierce skin-flush (`+2.8mm`) blood-crimson diamond/bandit war-paint mask (`#9e2620`):
    #   * Diamond-peaked brow apex (`f = 0.74` at center sloping sharply down to `f = 0.52` at outer brows)
    #   * Open eye cutouts (`f = 0.43..0.52`) leaving eyeballs & fierce brows crisp!
    #   * Horizontal lower bandit mask bar (`f = 0.34..0.42`) + central nose-bridge + outer temple connectors!
    angs_mk = np.linspace(-0.54, 0.54, 17)
    Q_brow_d = np.zeros((3, len(angs_mk), 3), dtype=np.float64)
    for ri_m, vf_m in enumerate((0.0, 0.5, 1.0)):
        for cj_m, an_m in enumerate(angs_mk):
            t_lat = abs(an_m) / 0.54
            f_top_d = 0.74 * (1.0 - t_lat) + 0.54 * t_lat
            f_bot_d = 0.53 * (1.0 - 0.12 * t_lat)
            f_m = f_top_d * (1.0 - vf_m) + f_bot_d * vf_m
            c_ax = a_mid + up * (f_m * h_sp)
            Q_brow_d[ri_m, cj_m] = _outside_in_head_pt(c_ax, fwd * math.cos(an_m) + left * math.sin(an_m), 0.0028)
    head_r.append(_solidify_keep_fabric(f"rrr_{s}_diamond_brow_paint", Q_brow_d, p_mask_red, ref_origin=a_mid + up * (0.60 * h_sp), thick=0.0018, rim_lip=0.0005, rigid_joint="Head"))

    Q_cheek_d = np.zeros((3, len(angs_mk), 3), dtype=np.float64)
    for ri_m, vf_m in enumerate((0.0, 0.5, 1.0)):
        f_m = 0.42 * (1.0 - vf_m) + 0.34 * vf_m
        c_ax = a_mid + up * (f_m * h_sp)
        for cj_m, an_m in enumerate(angs_mk):
            Q_cheek_d[ri_m, cj_m] = _outside_in_head_pt(c_ax, fwd * math.cos(an_m) + left * math.sin(an_m), 0.0028)
    head_r.append(_solidify_keep_fabric(f"rrr_{s}_bandit_cheek_paint", Q_cheek_d, p_mask_red, ref_origin=a_mid + up * (0.38 * h_sp), thick=0.0018, rim_lip=0.0005, rigid_joint="Head"))

    nb_0 = _outside_in_head_pt(a_mid + up * (0.55 * h_sp), fwd, 0.0028)
    nb_1 = _outside_in_head_pt(a_mid + up * (0.47 * h_sp), fwd, 0.0028)
    nb_2 = _outside_in_head_pt(a_mid + up * (0.39 * h_sp), fwd, 0.0028)
    head_r.append(_strip(f"rrr_{s}_bandit_nose_paint", [nb_0, nb_1, nb_2], [0.024, 0.019, 0.026], fwd, p_mask_red, rigid_joint="Head", thick=0.0018))
    for sgn_tm, tag_tm in ((-1.0, "R"), (1.0, "L")):
        tm_0 = _outside_in_head_pt(a_mid + up * (0.54 * h_sp), fwd * math.cos(0.49) + left * (sgn_tm * math.sin(0.49)), 0.0028)
        tm_1 = _outside_in_head_pt(a_mid + up * (0.39 * h_sp), fwd * math.cos(0.49) + left * (sgn_tm * math.sin(0.49)), 0.0028)
        head_r.append(_strip(f"rrr_{s}_bandit_side_paint_{tag_tm}", [tm_0, tm_1], [0.016, 0.016], fwd * 0.8 + left * (sgn_tm * 0.5), p_mask_red, rigid_joint="Head", thick=0.0018))

    for pt_h in head_r:
        if "paint" in pt_h.name:
            _tag_pbr(pt_h, roughness=0.84, metallic=0.0)

    items.append(
        _compile_hero_piece(
            cid,
            f"rrr_{s}_warband_white_mane",
            "Wild Jagged Platinum-White Fellgang Mane, Pointed Raider Ears & Crimson Diamond War-Paint Mask",
            "head",
            head_r,
            covers_hair=True,
            covers_face=False,
            allow_clearcoat=False,
        )
    )

    # --- 2. TORSO (`rrr_{s}_baldric_rune_chest`, `open_torso=True`!) ---
    # Bare pale muscular raider chest (`#dcd2ca`) featuring a wide, thick, double-buckled russet-orange leather
    # diagonal chest baldric (`#b85c28`) with brass/iron twin-prong buckles + skin-flush dark Fellgang runic chest brand!
    t_parts_r: List[Part] = []
    bare_r = lib.bare_trunk_surface_pts()

    if s == "f":
        f_wrap_r = torso_tube(f"rrr_{s}_slate_chest_band", core.CHEST + 0.036, core.CHEST - 0.048, ease=0.011, paint=p_corset, n=44, rows=6)
        _tag_pbr(f_wrap_r, roughness=0.78, metallic=0.0)
        t_parts_r.append(f_wrap_r)

    # Skin-flush dark Fellgang runic chest brand (`#18181c`, `+2.0mm` off bare chest — ZERO mismatched skin square!)
    def _chest_skin_pt(qx: float, qz: float) -> np.ndarray:
        near_c = bare_r[(np.abs(bare_r[:, 0] - qx) <= 0.022) & (np.abs(bare_r[:, 2] - qz) <= 0.022) & (bare_r[:, 1] < 0.0)]
        fy_c = float(near_c[:, 1].min()) if len(near_c) else -0.128
        return np.array([qx, fy_c - 0.0022, qz], dtype=np.float64)

    z_rn_c = (core.CHEST + 0.078) if s == "f" else (core.CHEST + 0.042)
    x_rn_c = -0.042
    # Broken runic ring + vertical arrow stem + horizontal crossbar + Fellgang hook!
    ring_angs = np.linspace(0.35, 2.0 * math.pi - 0.35, 11)
    ring_pts = [_chest_skin_pt(x_rn_c + 0.026 * math.cos(an_g), z_rn_c + 0.026 * math.sin(an_g)) for an_g in ring_angs]
    stem_pts = [_chest_skin_pt(x_rn_c, z_rn_c + 0.034), _chest_skin_pt(x_rn_c, z_rn_c), _chest_skin_pt(x_rn_c, z_rn_c - 0.046)]
    bar_pts = [_chest_skin_pt(x_rn_c - 0.024, z_rn_c + 0.004), _chest_skin_pt(x_rn_c + 0.026, z_rn_c + 0.004)]
    hook_pts = [_chest_skin_pt(x_rn_c + 0.014, z_rn_c + 0.022), _chest_skin_pt(x_rn_c + 0.014, z_rn_c - 0.012)]
    for rn_nm, rn_p, rn_w in (
        ("ring", ring_pts, [0.0065] * len(ring_pts)),
        ("stem", stem_pts, [0.0065, 0.0065, 0.0045]),
        ("bar",  bar_pts,  [0.0060, 0.0060]),
        ("hook", hook_pts, [0.0055, 0.0055]),
    ):
        rp_pt = _strip(f"rrr_{s}_chest_rune_{rn_nm}", rn_p, rn_w, [0.0, -1.0, 0.0], p_rune_ink, role="band", thick=0.0018)
        _tag_pbr(rp_pt, roughness=0.88, metallic=0.0)
        t_parts_r.append(rp_pt)

    # Wide, thick, double-buckled russet-orange leather diagonal chest baldric (`#b85c28`)!
    baldric_r = lib.proud_sash_baldric(f"rrr_{s}_russet_baldric", p_baldric, t_parts_r if s == "f" else None, width=0.084, high=math.pi * 0.45)
    _tag_pbr(baldric_r, roughness=0.52, metallic=0.0)
    t_parts_r.append(baldric_r)

    # Twin side-by-side brass/iron rectangular buckles + punched eyelets on diagonal chest baldric!
    p_bal_mid, n_bal_mid = lib.anchor_on_part(baldric_r, [0.036, -0.145, core.CHEST + 0.006], sink=-0.005)
    for dx_bk, tag_bk in ((-0.018, "R"), (0.018, "L")):
        bkl_ch = rosette(f"rrr_{s}_baldric_bkl_{tag_bk}", p_bal_mid + np.array([dx_bk, -0.003, 0.0]), n_bal_mid, np.array([1.0, 0.0, 0.0]), 0.017, p_brass_bkl, n=4, thick=0.009, role="band")
        bkl_ch.no_conform = True
        _tag_pbr(bkl_ch, **_tag_pbr_bkl)
        t_parts_r.append(bkl_ch)
    for ke_i, z_ey in enumerate((core.CHEST + 0.075, core.CHEST + 0.045, core.CHEST - 0.035)):
        p_ey, n_ey = lib.anchor_on_part(baldric_r, [0.045 - 0.020 * ke_i, -0.145, z_ey], sink=-0.003)
        ey_pt = rosette(f"rrr_{s}_baldric_eyelet_{ke_i}", p_ey, n_ey, np.array([1.0, 0.0, 0.0]), 0.007, p_iron, n=10, thick=0.004, role="band")
        ey_pt.no_conform = True
        _tag_pbr(ey_pt, **_tag_pbr_spike)
        t_parts_r.append(ey_pt)

    items.append(
        _compile_hero_piece(
            cid,
            f"rrr_{s}_baldric_rune_chest",
            "Fellgang Rune-Branded Bare Raider Chest & Double-Buckled Russet Leather Diagonal Baldric",
            "torso",
            t_parts_r,
            open_torso=True,
            allow_clearcoat=False,
        )
    )

    # --- 3. GLOVES (`rrr_{s}_crimson_brawler_wraps`) ---
    # Asymmetric blood-crimson leather forearm & hand wraps (`#8c2824`) with riveted knuckles over cream linen bicep/wrist bandages!
    glv_r: List[Part] = []
    for side_nm in (L, R):
        aj, ej, hj = J(side_nm + "Arm"), J(side_nm + "ForeArm"), J(side_nm + "Hand")
        mid_kn = J(side_nm + "HandMiddle1")
        if side_nm == L:
            # Left arm: cream linen bicep/elbow bandages + full forearm crimson leather wrap!
            bicep_ln = limb_tube(
                f"rrr_{s}_linen_bicep_L",
                None, None, 0.0105, p_linen,
                n=22, rows=6, ease_end=0.010,
                path=[aj + (ej - aj) * 0.56, ej + (hj - ej) * 0.16],
                bvh=core.BVH_A, rmax=0.120, role="cuff", side="L",
            )
            crim_fa = sleeve(f"rrr_{s}_crimson_forewrap_L", L, p_wrap_red, f0=0.56, f1=0.98, ease=0.014, flare=0.003, rows=9, n=24)
            glv_r.extend([bicep_ln, crim_fa])
        else:
            # Right arm: cream linen mid-forearm bandages + lower-forearm crimson leather wrap!
            linen_up = sleeve(f"rrr_{s}_linen_forewrap_R", R, p_linen, f0=0.60, f1=0.76, ease=0.011, flare=0.002, rows=5, n=22)
            crim_fa = sleeve(f"rrr_{s}_crimson_forewrap_R", R, p_wrap_red, f0=0.72, f1=0.98, ease=0.014, flare=0.003, rows=7, n=24)
            glv_r.extend([linen_up, crim_fa])
        crim_fa.role = "cuff"
        crim_fa.side = side_nm[0]

        palm_wr = limb_tube(
            f"rrr_{s}_knuckle_band_{side_nm[0]}",
            None, None, 0.0085, p_wrap_red,
            n=20, rows=4, ease_end=0.0075,
            path=[hj - (hj - ej) * 0.06, mid_kn - (mid_kn - hj) * 0.10],
            bvh=core.BVH_A, rmax=0.082, role="cuff", side=side_nm[0],
        )
        glv_r.append(palm_wr)

        # Riveted forged iron knuckle studs!
        for fg_nm in ("Index", "Middle", "Ring", "Pinky"):
            kj_p = J(f"{side_nm}Hand{fg_nm}1")
            rv_k = rosette(f"rrr_{s}_knuckle_rivet_{side_nm[0]}_{fg_nm}", kj_p + np.array([0.0, 0.0, 0.016]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), 0.0055, p_spike, n=8, thick=0.004, rigid_joint=f"{side_nm}Hand", role="cuff", side=side_nm[0])
            rv_k.no_conform = True
            _tag_pbr(rv_k, **_tag_pbr_spike)
            glv_r.append(rv_k)

    for gp in glv_r:
        if "rivet" not in gp.name:
            _tag_pbr(gp, roughness=0.68 if "crimson" in gp.name or "knuckle" in gp.name else 0.84, metallic=0.0)

    items.append(
        _compile_hero_piece(
            cid,
            f"rrr_{s}_crimson_brawler_wraps",
            "Asymmetric Blood-Crimson Leather Brawler Wraps, Riveted Knuckles & Cream Linen Bandages",
            "gloves",
            glv_r,
            allow_clearcoat=False,
        )
    )

    # --- 4. LEGS (`rrr_{s}_spiked_crimson_tasset_kilt`, `legged=True`!) ---
    # High-waisted dark-slate leather girdle (`#2e3c3a`) bordered top & bottom by sculpted 3D jagged tan wolf-fur trim (`#b89e78`),
    # cinched by a wide double-buckled ochre-gold belt (`#c8962e`) + stitched russet pouches & hanging strap, with
    # 4 bold angled split-panels of weathered blood-crimson leather (`#8e2c26`) heavily studded with sculpted 3D forged
    # iron pyramid spikes (`#7c828c`, `metal=0.88`) layered PROUDLY OVER tattered dark-slate cloth inner panels (`#2c3838`)!
    breech_seat_r = torso_tube(
        f"rrr_{s}_slate_breech_seat",
        core.WAIST + 0.030,
        core.CROTCH - 0.032,
        ease=0.015,
        paint=p_skirt_slate,
        n=44,
        rows=8,
        hull_from=core.WAIST,
        role="trunk",
    )
    breech_legs_r: List[Part] = []
    for side_nm in (L, R):
        hip_j, knee_j = J(side_nm + "UpLeg"), J(side_nm + "Leg")
        bl_r = limb_tube(
            f"rrr_{s}_slate_breech_leg_{side_nm[0]}",
            None, None, 0.013, p_skirt_slate,
            n=22, rows=6, ease_end=0.010, start_back=0.05,
            path=[hip_j, hip_j + (knee_j - hip_j) * 0.21],
            rmax=0.20, role="leg", side=side_nm[0],
        )
        breech_legs_r.append(bl_r)
    breech_all_r = [breech_seat_r, *breech_legs_r]

    # High-waisted dark-slate leather girdle (`#2e3c3a`) + sculpted 3D jagged tan wolf-fur top & bottom borders (`#b89e78`)!
    girdle_r = lib.proud_waist_belt(f"rrr_{s}_slate_girdle", core.WAIST - 0.048, core.WAIST + 0.074, p_corset, breech_all_r)
    fur_top_r = _jagged_fur_border_ring(
        f"rrr_{s}_girdle_wolf_fur_top",
        core.WAIST + 0.078,
        core.WAIST + 0.052,
        [girdle_r],
        p_fur,
        n_spikes=20,
        jag_amp=0.022,
        flare_out=0.014,
        jags_up=True,
    )
    fur_bot_r = _jagged_fur_border_ring(
        f"rrr_{s}_girdle_wolf_fur_bot",
        core.WAIST - 0.032,
        core.WAIST - 0.064,
        [girdle_r],
        p_fur,
        n_spikes=20,
        jag_amp=0.026,
        flare_out=0.022,
        jags_up=False,
    )
    _tag_pbr([girdle_r, fur_top_r, fur_bot_r], roughness=0.82, metallic=0.0)

    # Wide double-buckled ochre-gold belt (`#c8962e`) + twin rectangular buckles + russet belt pouches & hanging strap!
    belt_hi = lib.proud_waist_belt(f"rrr_{s}_ochre_belt_hi", core.WAIST + 0.014, core.WAIST + 0.046, p_belt_yel, [girdle_r])
    belt_lo = lib.proud_waist_belt(f"rrr_{s}_ochre_belt_lo", core.WAIST - 0.022, core.WAIST + 0.010, p_belt_yel, [girdle_r])
    _tag_pbr([belt_hi, belt_lo], roughness=0.54, metallic=0.0)
    fy_by = float(belt_hi.P[:, :, 1].min())

    belt_acc_r: List[Part] = []
    for kb_y, zb_y in enumerate((core.WAIST + 0.030, core.WAIST - 0.006)):
        bkl_w = rosette(f"rrr_{s}_waist_bkl_{kb_y}", np.array([0.012, fy_by - 0.007, zb_y]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.020, p_brass_bkl, n=4, thick=0.010, role="band")
        bkl_w.no_conform = True
        _tag_pbr(bkl_w, **_tag_pbr_bkl)
        belt_acc_r.append(bkl_w)

    rx_by = float(belt_lo.P[:, :, 0].min())
    pouch_box = blob(f"rrr_{s}_hip_pouch_box", np.array([rx_by - 0.006, -0.056, core.WAIST + 0.008]), (0.038, 0.050, 0.054), p_pouch, n=12, rows=6, role="band")
    pouch_sack = blob(f"rrr_{s}_hip_coin_sack", np.array([rx_by + 0.038, fy_by - 0.016, core.WAIST - 0.032]), (0.030, 0.030, 0.040), p_belt_yel, n=10, rows=6, role="band")
    pouch_box.no_conform = True
    pouch_sack.no_conform = True
    _tag_pbr([pouch_box, pouch_sack], roughness=0.68, metallic=0.0)
    belt_acc_r.extend([pouch_box, pouch_sack])

    # Hanging russet leather belt-ring & long front-left strap (`+X`)!
    belt_ring = rosette(f"rrr_{s}_belt_iron_ring", np.array([0.044, fy_by - 0.010, core.WAIST - 0.024]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.018, p_spike, n=12, thick=0.007, role="band")
    belt_ring.no_conform = True
    _tag_pbr(belt_ring, **_tag_pbr_spike)
    hang_strap = _strip(
        f"rrr_{s}_belt_hang_strap",
        [
            [0.052, fy_by - 0.012, core.WAIST - 0.026],
            [0.062, fy_by - 0.020, core.CROTCH - 0.015],
            [0.058, fy_by - 0.026, core.KNEE + 0.145],
        ],
        [0.024, 0.022, 0.016],
        [0.15, -0.98, 0.0],
        p_baldric, role="drape", thick=0.0045,
    )
    _tag_pbr(hang_strap, roughness=0.58, metallic=0.0)
    belt_acc_r.extend([belt_ring, hang_strap])

    # Tattered dark-slate cloth inner split-panels (`#2c3838`, sitting INNER to the crimson spiked tassets — ZERO closed grey sack!)
    inner_slate_panels: List[Part] = []
    for in_tag, ia0, ia1, iz_bot in (
        ("center_front", -176.0, 176.0, core.KNEE - 0.055),  # handled specially across +-180 (`FRONT = -Y`)!
        ("side_R",       -128.0, -82.0, core.KNEE - 0.035),
        ("side_L",         82.0, 128.0, core.KNEE - 0.035),
        ("rear_mid",      -38.0,  38.0, core.KNEE - 0.045),
    ):
        R_is, C_is = 9, 6
        Q_is = np.zeros((R_is, C_is, 3), dtype=np.float64)
        for ri_i in range(R_is):
            vf_i = ri_i / float(R_is - 1)
            zz_i = (core.WAIST - 0.044) * (1.0 - vf_i) + iz_bot * vf_i
            c_sp_i = spine_at(min(max(zz_i, core.CROTCH), core.TOP))
            r_in = 0.140 + 0.034 * (vf_i ** 1.1)
            for cj_i in range(C_is):
                uf_i = cj_i / float(C_is - 1)
                if in_tag == "center_front":
                    an_i = math.radians(164.0 + 32.0 * uf_i)  # spans 164° .. 196° (-164°) right across FRONT (`180°` = `-Y`)!
                else:
                    an_i = math.radians(ia0 + (ia1 - ia0) * uf_i)
                jag_i = -0.022 * vf_i * abs(math.sin(cj_i * 2.4))
                Q_is[ri_i, cj_i] = [c_sp_i[0] + math.sin(an_i) * r_in, c_sp_i[1] + math.cos(an_i) * r_in, zz_i + jag_i]
        is_pt = _solidify_keep_fabric(
            f"rrr_{s}_slate_inner_{in_tag}",
            Q_is,
            p_skirt_slate,
            ref_origin=np.array([0.0, 0.0, core.CROTCH]),
            thick=0.0038,
            rim_lip=0.0012,
            role="drape",
        )
        _tag_pbr(is_pt, roughness=0.86, metallic=0.0)
        inner_slate_panels.append(is_pt)

    # 4 BOLD ANGLED SPLIT-PANELS of weathered blood-crimson leather (`#8e2c26`) + rear crimson panels
    # heavily studded with sculpted 3D forged iron 4-sided pyramid spikes (`#7c828c`, `metal=0.88`)!
    # NOTE: In MakeHuman space, `an = ±180°` is FRONT (`-Y`), `an = -90°` is RIGHT (`-X`), `an = +90°` is LEFT (`+X`), `an = 0°` is BACK (`+Y`)!
    crimson_panels_r: List[Part] = []
    panel_specs_r = [
        # (tag, an0_deg, an1_deg, z_bot, splay_r, tip_bias)
        ("front_R", -174.0, -124.0, core.KNEE - 0.072, 0.062, -1.0),
        ("front_L",  124.0,  174.0, core.KNEE - 0.072, 0.062,  1.0),
        ("flank_R", -118.0,  -46.0, core.KNEE - 0.038, 0.105, -1.0),
        ("flank_L",   46.0,  118.0, core.KNEE - 0.038, 0.105,  1.0),
    ]
    for p_tag, a0_d, a1_d, z_bot_p, splay_r, tip_b in panel_specs_r:
        R_tp, C_tp = 9, 7
        Q_tp = np.zeros((R_tp, C_tp, 3), dtype=np.float64)
        an0, an1 = math.radians(a0_d), math.radians(a1_d)
        for ri_t in range(R_tp):
            vf_t = ri_t / float(R_tp - 1)
            zz_t = (core.WAIST - 0.042) * (1.0 - vf_t) + z_bot_p * vf_t
            c_sp = spine_at(min(max(zz_t, core.CROTCH), core.TOP))
            r_base = 0.158 + splay_r * (vf_t ** 1.12)
            for cj_t in range(C_tp):
                uf_t = cj_t / float(C_tp - 1)
                # Angled split-kilt taper + bold pointed Fellgang battle-kilt lower corner!
                an_c = an0 + (an1 - an0) * uf_t
                edge_f = uf_t if tip_b > 0 else (1.0 - uf_t)
                pt_drop = -0.034 * vf_t * (edge_f ** 1.2)
                r_flare = r_base + 0.018 * vf_t * edge_f
                Q_tp[ri_t, cj_t] = [c_sp[0] + math.sin(an_c) * r_flare, c_sp[1] + math.cos(an_c) * r_flare, zz_t + pt_drop]
        tp_sol = _solidify_keep_fabric(
            f"rrr_{s}_crimson_kilt_{p_tag}",
            Q_tp,
            p_kilt_red,
            ref_origin=np.array([0.0, 0.0, core.CROTCH]),
            thick=0.0056,
            rim_lip=0.0022,
            role="drape",
        )
        _tag_pbr(tp_sol, roughness=0.58, metallic=0.0)
        crimson_panels_r.append(tp_sol)

        # Stud each crimson battle-kilt panel with 7 sculpted 3D forged iron 4-sided pyramid spikes (`#7c828c`, `metal=0.88`)!
        spike_coords = ((2, 1), (2, 5), (4, 2), (4, 4), (6, 1), (6, 3), (7, 5))
        for ks_p, (rr_i, cc_i) in enumerate(spike_coords):
            sp_pt = Q_tp[rr_i, cc_i].copy()
            r0_n, r1_n = max(0, rr_i - 1), min(R_tp - 1, rr_i + 1)
            c0_n, c1_n = max(0, cc_i - 1), min(C_tp - 1, cc_i + 1)
            out_n = np.cross(Q_tp[rr_i, c1_n] - Q_tp[rr_i, c0_n], Q_tp[r0_n, cc_i] - Q_tp[r1_n, cc_i])
            n_len = float(np.linalg.norm(out_n))
            if n_len < 1e-6:
                an_m = 0.5 * (an0 + an1)
                out_n = np.array([math.sin(an_m), math.cos(an_m), 0.15], dtype=np.float64)
            else:
                out_n /= n_len
                c_chk = spine_at(min(max(float(sp_pt[2]), core.CROTCH), core.TOP))
                if float(np.dot(out_n[:2], sp_pt[:2] - c_chk[:2])) < 0.0:
                    out_n = -out_n
            pyr = rosette(
                f"rrr_{s}_kilt_spike_{p_tag}_{ks_p}",
                sp_pt + out_n * 0.007,
                out_n, np.array([0.0, 0.0, 1.0]),
                0.0175, p_spike, n=4, thick=0.019, role="drape",
            )
            pyr.no_conform = True
            _tag_pbr(pyr, **_tag_pbr_spike)
            crimson_panels_r.append(pyr)

    items.append(
        _compile_hero_piece(
            cid,
            f"rrr_{s}_spiked_crimson_tasset_kilt",
            "Wolf-Fur Trimmed Slate Girdle, Ochre Double-Belt & Pyramid-Spiked Blood-Crimson Split Battle-Kilts",
            "legs",
            [*breech_all_r, girdle_r, fur_top_r, fur_bot_r, belt_hi, belt_lo, *belt_acc_r, *inner_slate_panels, *crimson_panels_r],
            legged=True,
            allow_clearcoat=False,
            breech_hide_parts=breech_all_r,
        )
    )

    # --- 5. FEET (`rrr_{s}_shinguards_footwraps`, `open_feet=True`) ---
    # Laced brown leather shin/ankle cuffs (`#784a2a`) over crisscrossed cream linen foot-bandages (`#dfd6c4`) leaving bare toes exposed!
    ft_r: List[Part] = []
    for side_nm in (L, R):
        sgn_f = 1.0 if side_nm == L else -1.0
        fj, tj, kj = J(side_nm + "Foot"), J(side_nm + "ToeBase"), J(side_nm + "Leg")
        calf_wr = limb_tube(
            f"rrr_{s}_linen_shinwrap_{side_nm[0]}",
            None, None, 0.0095, p_linen,
            n=22, rows=7, ease_end=0.010,
            path=[fj + (kj - fj) * 0.50, fj + (kj - fj) * 0.06],
            bvh=core.BVH, role="band", side=side_nm[0],
        )
        calf_wr.no_conform = True
        shin_gd = limb_tube(
            f"rrr_{s}_leather_shincuff_{side_nm[0]}",
            None, None, 0.016, p_cuff_brn,
            n=22, rows=6, ease_end=0.015,
            path=[fj + (kj - fj) * 0.40, fj + (kj - fj) * 0.12],
            bvh=core.BVH, role="band", side=side_nm[0],
        )
        shin_gd.no_conform = True
        _tag_pbr(calf_wr, roughness=0.84, metallic=0.0)
        _tag_pbr(shin_gd, roughness=0.66, metallic=0.0)
        ft_r.extend([calf_wr, shin_gd])

        # Front X-lacing ties across brown leather shin-cuff!
        for kl_s, fl_s in enumerate((0.19, 0.27, 0.34)):
            p_lc = fj + (kj - fj) * fl_s
            lc_pt = _strip(
                f"rrr_{s}_shincuff_lace_{side_nm[0]}_{kl_s}",
                [p_lc + np.array([-0.018, -0.056, 0.006]), p_lc + np.array([0.018, -0.056, -0.006])],
                [0.006, 0.006], [0.0, -1.0, 0.0], p_linen, role="band", thick=0.0028, side=side_nm[0],
            )
            _tag_pbr(lc_pt, roughness=0.82, metallic=0.0)
            ft_r.append(lc_pt)

        # Crisscrossed cream linen arch/instep foot-bandages (`z >= 0.009 m`, zero `_foot_` in name -> bare toes exposed!)
        fv = core.CO[(core.CO[:, 0] * sgn_f > 0.01) & (core.CO[:, 2] < fj[2] + 0.03)]
        n_aw = 20
        th_aw = np.linspace(0.0, 2.0 * math.pi, n_aw, endpoint=False)
        y_aw0 = float(tj[1] + (fj[1] - tj[1]) * 0.30)
        y_aw1 = float(tj[1] + (fj[1] - tj[1]) * 0.80)
        Q_aw = np.zeros((5, n_aw, 3), dtype=np.float64)
        for rk, y_st in enumerate(np.linspace(y_aw1, y_aw0, 5)):
            sub_f = fv[np.abs(fv[:, 1] - float(y_st)) < 0.025]
            if len(sub_f) < 4:
                sub_f = fv
            xc_k = 0.5 * (float(sub_f[:, 0].min()) + float(sub_f[:, 0].max()))
            hw_k = 0.5 * (float(sub_f[:, 0].max()) - float(sub_f[:, 0].min())) + 0.0060
            zmax_k = float(sub_f[:, 2].max()) + 0.0060
            for j_a, an_a in enumerate(th_aw):
                xj = xc_k + math.sin(an_a) * hw_k
                if math.cos(an_a) >= 0.0:
                    z_st = 0.010 + (math.cos(an_a) ** 0.58) * (max(0.030, zmax_k) - 0.010)
                else:
                    z_st = 0.0095
                Q_aw[rk, j_a] = [xj, float(y_st), z_st]
        arch_wr = Part(f"rrr_{s}_linen_archwrap_{side_nm[0]}", Q_aw, True, ["body"] * 5, p_linen, role="band", side=side_nm[0])
        arch_wr.no_conform = True
        _tag_pbr(arch_wr, roughness=0.84, metallic=0.0)
        ft_r.append(arch_wr)

    items.append(
        _compile_hero_piece(
            cid,
            f"rrr_{s}_shinguards_footwraps",
            "Laced Brown Leather Shin-Cuffs & Crisscrossed Cream Linen Foot-Bandages (Bare Raider Toes)",
            "feet",
            ft_r,
            open_feet=True,
            allow_clearcoat=False,
        )
    )

    # --- 6. BACK (`rrr_{s}_raider_back_sling` — `Rule D_back`-safe dorsal sling & jagged wolf-fur trophy tuft, ZERO straw fur!) ---
    pad_r, oc_r = lib.dorsal_pack_pad(
        f"rrr_{s}_raider_back_sling",
        None,
        p_baldric,
        w_pad=0.14,
        h_pad=0.16,
        z_center=core.WAIST + 0.085,
    )
    spare_haft = lib.capped_tube(
        f"rrr_{s}_spare_scabbard",
        [
            oc_r + np.array([0.105, 0.018,  0.145]),
            oc_r + np.array([0.045, 0.024,  0.005]),
            oc_r + np.array([-0.055, 0.026, -0.145]),
        ],
        0.018, 0.022, p_pouch, n=10, rigid_joint="Spine2",
    )
    spare_haft.no_conform = True
    pelt_tail_r = _strip(
        f"rrr_{s}_back_wolf_pelt",
        [
            oc_r + np.array([-0.055, 0.020, -0.020]),
            oc_r + np.array([-0.130, 0.032, -0.115]),
            oc_r + np.array([-0.205, 0.040, -0.205]),
        ],
        [0.068, 0.088, 0.024],
        [0.0, 1.0, 0.0],
        p_fur,
        rigid_joint="Spine2",
        role="drape",
        thick=0.0085,
    )
    iron_ring_r = rosette(
        f"rrr_{s}_back_sling_ring",
        oc_r + np.array([0.0, 0.026, 0.015]),
        np.array([0.0, 1.0, 0.0]),
        np.array([1.0, 0.0, 0.0]),
        0.024, p_iron, n=12, thick=0.009, rigid_joint="Spine2",
    )
    iron_ring_r.no_conform = True
    _tag_pbr([pad_r, spare_haft, pelt_tail_r], roughness=0.76, metallic=0.0)
    _tag_pbr(iron_ring_r, **_tag_pbr_spike)

    items.append(
        _compile_hero_piece(
            cid,
            f"rrr_{s}_raider_back_sling",
            "Fellgang Raider Dorsal Scabbard-Sling & Wolf-Pelt Trophy Tail",
            "back",
            [pad_r, spare_haft, pelt_tail_r, iron_ring_r],
            allow_clearcoat=False,
        )
    )
    return items


# ===========================================================================================================
# 6. PART B.4: CRESCENT VIGILANT (`yusar.crescent_vigilant` — Legacy Hero Rebuild, M+F)
# ===========================================================================================================

def build_crescent_vigilant_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "yusar"
    items: List[Dict[str, Any]] = []

    p_indigo = P(
        "ycv_midnight_indigo", 0.05,
        bands=[B("bottom", 0.0, 0.24, "ycv_moon_phase", "ycv_pallid_silver", "ycv_midnight_indigo", 0.88)],
        panels=[PN(0.04, 0.96, "ycv_silk_pat", "ycv_pallid_silver", "ycv_midnight_indigo", 0.28)],
        fabric="cloth.quilted.diamond",
    )
    p_cloak = P(
        "ycv_deep_astral", 0.06,
        bands=[B("bottom", 0.0, 0.22, "ycv_moon_phase", "ycv_pallid_silver", "ycv_deep_astral", 0.85)],
        fabric="cloth.wool.fulled",
    )
    p_silver = P(
        "ycv_pallid_silver", 0.03,
        panels=[PN(0.05, 0.95, "ycv_conduit_pat", "ycv_moon_glow", "ycv_pallid_silver", 0.22)],
        fabric="metal.paktong.brushed",
    )
    p_leather = P("ycv_slate_leather", 0.05, fabric="leather.polished")
    p_sash = P(
        "ycv_sash_plum", 0.05,
        bands=[B("bottom", 0.0, 0.28, "ycv_moon_phase", "ycv_pallid_silver", "ycv_sash_plum", 0.78)],
        fabric="cloth.silk.shot",
    )

    # 1. HEAD (`ycv_{s}_astral_sentinel_hat`, `covers_hair=True, covers_face=False`):
    #    Wide-brimmed midnight-indigo & silver-crescent Yusar astral sentinel hat + silver crescent brow-visor!
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    bowl_y = pf.forged_skull_bowl(f"ycv_{s}_sentinel_crown", p_indigo, f_brow=0.64, f_low=-0.08, high=1.16, ease=0.018)
    bowl_y.paint = dict(p_indigo)
    hat_brim = brim(f"ycv_{s}_sentinel_brim", 0.66, 0.115, p_indigo, ease=0.019, rows=6, n=44, droop=0.018, scallop=0.008)
    hat_brim.no_conform = True
    silv_band = crown_band(f"ycv_{s}_silver_hatband", p_silver, f0=0.66, f1=0.76, ease=0.021, flare=0.004, rows=4, n=40)
    silv_band.no_conform = True

    # Sculpted silver crescent moon emblem seated directly on `silv_band` / `bowl_y`!
    c_brow, _ = lib.anchor_on_part(silv_band, a_mid + up * (0.72 * h_sp) + fwd * 0.14, sink=0.003)
    cresc_horns: List[Part] = []
    for sgn_c, tag_c in ((-1.0, "R"), (1.0, "L")):
        ch = horn(
            f"ycv_{s}_moon_horn_{tag_c}",
            [c_brow, c_brow + left * (sgn_c * 0.036) + up * 0.024 + fwd * 0.006, c_brow + left * (sgn_c * 0.052) + up * 0.068],
            0.011, 0.0025, p_silver, n=10, rows=7, rigid_joint="Head",
        )
        ch.no_conform = True
        cresc_horns.append(ch)

    items.append(
        _compile_hero_piece(
            cid,
            f"ycv_{s}_astral_sentinel_hat",
            "Wide-Brimmed Midnight-Indigo Yusar Astral Sentinel Hat & Silver Crescent Crest",
            "head",
            [bowl_y, hat_brim, silv_band, *cresc_horns],
            covers_hair=True,
            covers_face=False,
        )
    )

    # 2. TORSO (`ycv_{s}_astral_watch_coat`):
    #    Midnight-indigo quilted astral watch-coat + full-length tapered sleeves + pallid-steel laminar pauldrons + sash!
    coat_y = torso_tube(f"ycv_{s}_watch_coat", core.TOP - 0.012, core.WAIST - 0.054, ease=0.021, paint=p_indigo, n=48, rows=20)
    slvs_y = lib.tapered_sleeves(f"ycv_{s}_watch_slv", p_indigo, end="wrist", ease=0.016, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(coat_y, slvs_y)

    gorget_y = lib.proud_collar_shawl(f"ycv_{s}_astral_collar", 0.102, p_silver, [coat_y], drop=0.080, clearance=0.011)
    pauldrons_y = pf.forged_pauldrons(f"ycv_{s}_pallid_pauldrons", p_silver, trim_paint=p_indigo, lames=4, haute_piece=True, ease=0.026)
    sash_y = lib.proud_waist_belt(f"ycv_{s}_astral_sash", core.WAIST - 0.034, core.WAIST + 0.042, p_sash, [coat_y])
    fy_sy = float(sash_y.P[:, :, 1].min())
    clasp_y = rosette(f"ycv_{s}_moon_clasp", np.array([0.0, fy_sy - 0.007, core.WAIST + 0.006]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.024, p_silver, n=14, thick=0.011, role="band")
    clasp_y.no_conform = True

    t_parts_y = [coat_y, *slvs_y, gorget_y, *pauldrons_y, sash_y, clasp_y]
    items.append(
        _compile_hero_piece(
            cid,
            f"ycv_{s}_astral_watch_coat",
            "Midnight-Indigo Quilted Astral Watch-Coat & Pallid-Steel Laminar Pauldrons",
            "torso",
            t_parts_y,
        )
    )

    # 3. GLOVES (`ycv_{s}_pallid_gauntlets` — seamlessly overlapping coat cuffs, zero wrist gap!):
    items.append(
        _compile_hero_piece(
            cid,
            f"ycv_{s}_pallid_gauntlets",
            "Articulated Pallid-Silver & Midnight-Leather Astral Gauntlets",
            "gloves",
            pf.forged_plate_gauntlets(f"ycv_{s}_pallid_gauntlets", p_silver, p_leather, finger_paint=p_silver, couter=True, f0=0.36),
        )
    )

    # 4. LEGS (`ycv_{s}_astral_hakama`, `legged=True`) & 5. FEET (`ycv_{s}_night_stalker_boots`):
    tr_y, bt_y = lib.tucked_trousers_and_boots(
        f"ycv_{s}_astral_hakama",
        f"ycv_{s}_night_stalker_boots",
        p_indigo,
        p_leather,
        p_leather,
        paint_cuff=p_silver,
        bag=0.036,
        boot_top=0.44,
    )
    skirts_y = pf.forged_pteruges_skirt(
        f"ycv_{s}_coat_skirts",
        p_indigo,
        p_sash,
        metal_trim_paint=p_silver,
        z_bot=core.KNEE - 0.05,
        n_straps=10,
        with_tassets=True,
        tasset_paint=p_silver,
    )
    items.append(
        _compile_hero_piece(
            cid,
            f"ycv_{s}_astral_hakama",
            "Pallid-Steel Tassets, Embroidered Watch-Coat Skirts & Midnight-Indigo Hakama",
            "legs",
            tr_y + skirts_y,
            legged=True,
        )
    )
    items.append(
        _compile_hero_piece(
            cid,
            f"ycv_{s}_night_stalker_boots",
            "Strapped Midnight-Leather & Pallid-Silver Night-Stalker Boots",
            "feet",
            bt_y,
        )
    )

    # 6. BACK (`ycv_{s}_astral_cloak` — `dorsal_cloth_cape(..., None, ...)` + `cp.cloth = None` + `t_dense` clearance!):
    cape_y = _cape_cleared_over_parts(f"ycv_{s}_astral_cloak", p_cloak, core.ANKLE + 0.10, [coat_y, gorget_y, sash_y, *tr_y, *skirts_y])
    items.append(
        _compile_hero_piece(
            cid,
            f"ycv_{s}_astral_cloak",
            "Flowing Midnight-Indigo & Silver Moon-Phase Yusar Astral Cloak",
            "back",
            cape_y,
        )
    )
    return items


# ===========================================================================================================
# 7. PART B.5: CRIMSON TECHNOMANCER (`iron_republic.crimson_technomancer` — Legacy Hero Rebuild, M+F)
# ===========================================================================================================

def build_crimson_technomancer_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "iron_republic"
    items: List[Dict[str, Any]] = []

    p_crimson = P(
        "rct_crimson_wool", 0.05,
        bands=[B("bottom", 0.0, 0.22, "rct_braid_pat", "rct_brass_gilt", "rct_crimson_wool", 0.42)],
        panels=[PN(0.04, 0.96, "rct_wool_pat", "rct_crimson_bright", "rct_crimson_wool", 0.22)],
        fabric="cloth.wool.fulled",
    )
    p_charcoal = P("rct_charcoal_cloth", 0.06, fabric="cloth.wool")
    p_breeches = P(
        "rct_charcoal_cloth", 0.06,
        panels=[PN(0.02, 0.98, "rct_crimson_stripe", "rct_crimson_bright", "rct_charcoal_cloth", 0.88)],
        fabric="cloth.weave.twill",
    )
    p_gunmetal = P("rct_gunmetal", 0.04, fabric="metal.steel.hammered")
    p_brass = P("rct_brass_gilt", 0.03, fabric="metal.brass")
    p_copper = P("rct_copper_coil", 0.04, fabric="metal.bronze")
    p_pigskin = P("rct_pigskin_dark", 0.05, fabric="leather.foundry.pigskin")
    p_arc = P("rct_arc_cyan", 0.02, fabric="glass.moonglass.leaded")
    _tag_arc_em = {"emissive": gnat.srgb_hex_to_lin("#5cd6eb"), "emissive_energy": 2.2, "metallic": 0.10, "roughness": 0.14}

    # 1. HEAD (`rct_{s}_arc_tricorn_shako`, `covers_hair=True, covers_face=False`):
    #    Brass-goggled crimson-and-gunmetal Republican arc-tricorn/shako (goggles resting on brow above eyes!)
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    shako_bowl = pf.forged_skull_bowl(f"rct_{s}_arc_shako_crown", p_crimson, f_brow=0.64, f_low=-0.08, high=1.18, ease=0.018)
    shako_bowl.paint = dict(p_crimson)
    tri_brim = brim(f"rct_{s}_tricorn_brim", 0.66, 0.088, p_charcoal, ease=0.019, rows=5, n=42, lift=0.036, scallop=0.022)
    tri_brim.no_conform = True
    brass_band = crown_band(f"rct_{s}_shako_brass_strap", p_brass, f0=0.67, f1=0.77, ease=0.022, flare=0.004, rows=4, n=38)
    brass_band.no_conform = True

    # Twin brass arc-goggles seated directly on `brass_band` (`f = 0.72`, face & eyes 100% open!)
    goggle_parts: List[Part] = [shako_bowl, tri_brim, brass_band]
    for sgn_g, tag_g in ((-1.0, "R"), (1.0, "L")):
        g_pt, _ = lib.anchor_on_part(brass_band, a_mid + up * (0.72 * h_sp) + fwd * 0.14 + left * (sgn_g * 0.038), sink=0.003)
        g_rim = rosette(f"rct_{s}_goggle_rim_{tag_g}", g_pt, fwd, up, 0.023, p_brass, n=14, thick=0.012, rigid_joint="Head")
        g_lens = rosette(f"rct_{s}_goggle_lens_{tag_g}", g_pt + fwd * 0.004, fwd, up, 0.016, p_arc, n=14, thick=0.006, rigid_joint="Head")
        g_rim.no_conform = True
        g_lens.no_conform = True
        _tag_pbr(g_lens, **_tag_arc_em)
        goggle_parts.extend([g_rim, g_lens])

    items.append(
        _compile_hero_piece(
            cid,
            f"rct_{s}_arc_tricorn_shako",
            "Brass-Goggled Crimson & Gunmetal Republican Arc-Tricorn Shako",
            "head",
            goggle_parts,
            covers_hair=True,
            covers_face=False,
        )
    )

    # 2. TORSO (`rct_{s}_crimson_arc_coat`):
    #    Tailored crimson fulled-wool long coat + full-length tailored sleeves + brass arc-coil chest harness & copper busbars!
    coat_t = torso_tube(f"rct_{s}_crimson_coat", core.TOP - 0.012, core.WAIST - 0.054, ease=0.021, paint=p_crimson, n=48, rows=20)
    slvs_t = lib.tapered_sleeves(f"rct_{s}_crimson_slv", p_crimson, end="wrist", ease=0.0165, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(coat_t, slvs_t)

    collar_t = lib.proud_collar_shawl(f"rct_{s}_charcoal_collar", 0.068, p_charcoal, [coat_t], drop=0.048, clearance=0.015)
    yoke_t = lib.proud_collar_shawl(f"rct_{s}_gunmetal_yoke", 0.104, p_gunmetal, [coat_t], drop=0.082, clearance=0.011)
    pauldrons_t = pf.forged_pauldrons(f"rct_{s}_brass_epaulettes", p_gunmetal, trim_paint=p_brass, lames=3, haute_piece=False, ease=0.025)
    baldric_t = lib.proud_sash_baldric(f"rct_{s}_coil_harness", p_pigskin, [coat_t], width=0.058)
    belt_t = lib.proud_waist_belt(f"rct_{s}_engineer_belt", core.WAIST - 0.032, core.WAIST + 0.036, p_pigskin, [coat_t, baldric_t])

    # Sternum brass arc-furnace core medallion + twin vertical copper busbars!
    fy_ct = float(coat_t.P[:, :, 1].min())
    arc_ring = rosette(f"rct_{s}_arc_housing", np.array([0.0, fy_ct - 0.012, core.CHEST + 0.018]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.034, p_brass, n=16, thick=0.014, role="band")
    arc_core = rosette(f"rct_{s}_arc_core_lens", np.array([0.0, fy_ct - 0.017, core.CHEST + 0.018]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.020, p_arc, n=14, thick=0.008, role="band")
    arc_ring.no_conform = True
    arc_core.no_conform = True
    _tag_pbr(arc_core, **_tag_arc_em)

    busbars: List[Part] = []
    for sgn_b, tag_b in ((-1.0, "R"), (1.0, "L")):
        bb = lib.capped_tube(
            f"rct_{s}_copper_busbar_{tag_b}",
            [
                [sgn_b * 0.056, fy_ct - 0.010, core.TOP - 0.042],
                [sgn_b * 0.048, fy_ct - 0.013, core.CHEST + 0.018],
                [sgn_b * 0.052, float(belt_t.P[:, :, 1].min()) - 0.004, core.WAIST + 0.024],
            ],
            0.0075, 0.0075, p_copper, n=8,
        )
        bb.role = "band"
        bb.no_conform = True
        busbars.append(bb)

    bkl_t = rosette(f"rct_{s}_belt_buckle", np.array([0.0, float(belt_t.P[:, :, 1].min()) - 0.007, core.WAIST + 0.004]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.022, p_brass, n=4, thick=0.010, role="band")
    bkl_t.no_conform = True

    torso_ent_t = _compile_hero_piece(
        cid,
        f"rct_{s}_crimson_arc_coat",
        "Tailored Crimson Wool Arc-Coat, Copper Busbar Harness & Glowing Sternum Arc-Core",
        "torso",
        [coat_t, *slvs_t, collar_t, yoke_t, *pauldrons_t, baldric_t, belt_t, arc_ring, arc_core, *busbars, bkl_t],
    )
    items.append(torso_ent_t)

    # 3. GLOVES (`rct_{s}_insulated_arc_gauntlets` — full articulated gloves with `f0=0.38` overlapping crimson sleeves!):
    glv_t = list(full_gloves(f"rct_{s}_insulated_arc_gauntlets", p_pigskin, p_pigskin, finger_paint=p_pigskin, f0=0.38, ease=0.015, knuckle_paint=p_brass, ring_paint=p_copper))
    for side_nm in (L, R):
        coil_cf = sleeve(f"rct_{s}_wrist_coil_{side_nm[0]}", side_nm, p_brass, f0=0.68, f1=0.78, ease=0.0185, flare=0.002, rows=4, n=24)
        coil_cf.role = "cuff"
        coil_cf.side = side_nm[0]
        glv_t.append(coil_cf)
    items.append(
        _compile_hero_piece(
            cid,
            f"rct_{s}_insulated_arc_gauntlets",
            "Brass-Cuffed Insulated Pigskin Arc-Gauntlets (Seamless Sleeve Overlap)",
            "gloves",
            glv_t,
        )
    )

    # 4. LEGS (`rct_{s}_striped_breeches`, `legged=True`) & 5. FEET (`rct_{s}_engineer_jackboots`):
    tr_t, bt_t = lib.tucked_trousers_and_boots(
        f"rct_{s}_striped_breeches",
        f"rct_{s}_engineer_jackboots",
        p_breeches,
        p_pigskin,
        p_pigskin,
        paint_cuff=p_brass,
        bag=0.018,
        boot_top=0.45,
    )
    coattails_t = pf.forged_pteruges_skirt(
        f"rct_{s}_crimson_coattails",
        p_crimson,
        p_charcoal,
        metal_trim_paint=p_brass,
        z_bot=core.KNEE - 0.03,
        n_straps=8,
        with_tassets=False,
    )
    for ct_p in coattails_t:
        ct_p.paint = dict(p_crimson)

    items.append(
        _compile_hero_piece(
            cid,
            f"rct_{s}_striped_breeches",
            "Crimson Fulled-Wool Coattails & Charcoal-Crimson Striped Republican Breeches",
            "legs",
            tr_t + coattails_t,
            legged=True,
        )
    )
    items.append(
        _compile_hero_piece(
            cid,
            f"rct_{s}_engineer_jackboots",
            "Brass-Buckled Dark Leather Republican Engineer Jackboots",
            "feet",
            bt_t,
        )
    )

    # 6. BACK (`rct_{s}_capacitor_coil_pack` — two-surface `Rule D_back`-safe dorsal pad + twin copper Leyden capacitor cylinders!):
    pad_t, oc_t = lib.dorsal_pack_pad(f"rct_{s}_capacitor_coil_pack", torso_ent_t, p_gunmetal, w_pad=0.18, h_pad=0.22, z_center=core.CHEST + 0.015)
    pack_parts_t: List[Part] = [pad_t]
    for sgn_c, tag_c in ((-1.0, "R"), (1.0, "L")):
        cx_p = float(oc_t[0]) + sgn_c * 0.056
        cy_p = float(oc_t[1]) + 0.026
        cz_p = float(oc_t[2])
        cyl = lib.capped_tube(
            f"rct_{s}_leyden_coil_{tag_c}",
            [[cx_p, cy_p, cz_p - 0.115], [cx_p, cy_p, cz_p + 0.115]],
            0.034, 0.034, p_copper, n=14, rigid_joint="Spine2",
        )
        cap_hi = lib.capped_tube(
            f"rct_{s}_coil_cap_hi_{tag_c}",
            [[cx_p, cy_p, cz_p + 0.095], [cx_p, cy_p, cz_p + 0.132]],
            0.038, 0.026, p_brass, n=14, rigid_joint="Spine2",
        )
        arc_node = rosette(
            f"rct_{s}_coil_arc_node_{tag_c}",
            np.array([cx_p, cy_p + 0.034, cz_p + 0.02]),
            np.array([0.0, 1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
            0.015, p_arc, n=12, thick=0.008, rigid_joint="Spine2",
        )
        cyl.no_conform = True
        cap_hi.no_conform = True
        arc_node.no_conform = True
        _tag_pbr(arc_node, **_tag_arc_em)
        pack_parts_t.extend([cyl, cap_hi, arc_node])

    bus_bridge = lib.capped_tube(
        f"rct_{s}_dorsal_bus_bridge",
        [[float(oc_t[0]) - 0.056, float(oc_t[1]) + 0.032, float(oc_t[2]) + 0.125], [float(oc_t[0]) + 0.056, float(oc_t[1]) + 0.032, float(oc_t[2]) + 0.125]],
        0.010, 0.010, p_brass, n=10, rigid_joint="Spine2",
    )
    bus_bridge.no_conform = True
    pack_parts_t.append(bus_bridge)

    items.append(
        _compile_hero_piece(
            cid,
            f"rct_{s}_capacitor_coil_pack",
            "Dorsal Twin-Cylinder Copper-Coil & Gunmetal Arc-Furnace Capacitor Pack",
            "back",
            pack_parts_t,
        )
    )
    return items


# ===========================================================================================================
# 8. PART B.6: QIBLAI LEGATE (`yuni.yuni_hero_qiblai_legate` — Legacy Hero Rebuild, M+F)
# ===========================================================================================================

def build_qiblai_legate_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "yuni"
    items: List[Dict[str, Any]] = []

    p_indigo = P(
        "yql_qiblai_indigo", 0.05,
        bands=[B("bottom", 0.0, 0.26, "yql_tiraz_gold", "yql_legate_gold", "yql_qiblai_indigo", 0.88)],
        panels=[PN(0.04, 0.96, "yql_bazin_pat", "yql_legate_gold", "yql_qiblai_indigo", 0.28)],
        fabric="cloth.bazin.damask",
    )
    p_terracotta = P(
        "yql_terracotta", 0.05,
        bands=[B("bottom", 0.0, 0.24, "yql_tiraz_gold", "yql_legate_gold", "yql_terracotta", 0.84)],
        panels=[PN(0.05, 0.95, "yql_mosaic_pat", "yql_sahel_ivory", "yql_terracotta", 0.26)],
        fabric="cloth.brocade.damask",
    )
    p_ivory = P(
        "yql_sahel_ivory", 0.06,
        bands=[B("bottom", 0.0, 0.20, "yql_tiraz_gold", "yql_qiblai_indigo", "yql_sahel_ivory", 0.55)],
        fabric="cloth.cotton.muslin",
    )
    p_gold = P("yql_legate_gold", 0.03, fabric="metal.brass")
    p_cognac = P("yql_leather_cognac", 0.05, fabric="leather.polished")
    p_ebony = P("yql_boot_ebony", 0.05, fabric="leather.polished")

    # 1. HEAD (`yql_{s}_mitre_shako`, `covers_hair=True, covers_face=False`):
    #    Tall gilded-brass & ivory Sahel-Gaudi Qiblai legate mitre-shako (open face!)
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    shako_base = pf.forged_skull_bowl(f"yql_{s}_legate_bowl", p_ivory, f_brow=0.64, f_low=-0.09, high=1.18, ease=0.018)
    shako_base.paint = dict(p_ivory)
    mitre_hi = crown_band(f"yql_{s}_mitre_tier", p_indigo, f0=0.72, f1=1.22, ease=0.022, flare=0.016, rows=7, n=40)
    mitre_hi.no_conform = True
    gold_brow = crown_band(f"yql_{s}_gilt_browband", p_gold, f0=0.63, f1=0.74, ease=0.024, flare=0.004, rows=4, n=40)
    gold_brow.no_conform = True

    # Sculpted Sahel-Gaudi parabolic gilt front mitre-plaque seated directly on `mitre_hi`!
    plq_pt, _ = lib.anchor_on_part(mitre_hi, a_mid + up * (0.94 * h_sp) + fwd * 0.14, sink=0.003)
    mitre_sun = rosette(f"yql_{s}_qiblai_crest", plq_pt, fwd, up, 0.032, p_gold, n=16, thick=0.012, rigid_joint="Head")
    mitre_sun.no_conform = True

    items.append(
        _compile_hero_piece(
            cid,
            f"yql_{s}_mitre_shako",
            "Tall Gilded-Brass & Ivory Sahel-Gaudi Qiblai Legate Mitre-Shako",
            "head",
            [shako_base, mitre_hi, gold_brow, mitre_sun],
            covers_hair=True,
            covers_face=False,
        )
    )

    # 2. TORSO (`yql_{s}_legate_frock_coat` — full-proportioned sleeves & gorget fixing the shrunken donor arms!):
    frock_q = torso_tube(f"yql_{s}_frock_body", core.TOP - 0.012, core.WAIST - 0.054, ease=0.021, paint=p_indigo, n=48, rows=20)
    slvs_q = lib.tapered_sleeves(f"yql_{s}_frock_slv", p_indigo, end="wrist", ease=0.017, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(frock_q, slvs_q)

    gorget_q = lib.proud_collar_shawl(f"yql_{s}_brass_gorget", 0.106, p_gold, [frock_q], drop=0.084, clearance=0.011)
    pauldrons_q = pf.forged_pauldrons(f"yql_{s}_legate_epaulettes", p_gold, trim_paint=p_terracotta, lames=3, haute_piece=False, ease=0.025)
    sash_baldric_q = lib.proud_sash_baldric(f"yql_{s}_terracotta_baldric", p_terracotta, [frock_q], width=0.068)
    belt_q = lib.proud_waist_belt(f"yql_{s}_tiraz_waist_sash", core.WAIST - 0.034, core.WAIST + 0.040, p_terracotta, [frock_q, sash_baldric_q])
    med_q = rosette(f"yql_{s}_qiblai_seal", np.array([0.0, float(belt_q.P[:, :, 1].min()) - 0.007, core.WAIST + 0.006]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.026, p_gold, n=16, thick=0.012, role="band")
    med_q.no_conform = True

    items.append(
        _compile_hero_piece(
            cid,
            f"yql_{s}_legate_frock_coat",
            "Indigo-and-Terracotta Brocade Qiblai Legate Frock-Coat & Gilded Brass Gorget",
            "torso",
            [frock_q, *slvs_q, gorget_q, *pauldrons_q, sash_baldric_q, belt_q, med_q],
        )
    )

    # 3. GLOVES (`yql_{s}_gilded_cuff_gloves` — full articulated gloves with gilded *tiraz* cuffs!):
    glv_q = list(full_gloves(f"yql_{s}_gilded_cuff_gloves", p_terracotta, p_ivory, finger_paint=p_ivory, f0=0.38, ease=0.015, knuckle_paint=p_gold, ring_paint=p_gold))
    items.append(
        _compile_hero_piece(
            cid,
            f"yql_{s}_gilded_cuff_gloves",
            "Gilded Tiraz-Cuffed Ivory Diplomatic Gauntlets",
            "gloves",
            glv_q,
        )
    )

    # 4. LEGS (`yql_{s}_riding_breeches`, `legged=True`) & 5. FEET (`yql_{s}_brass_riding_boots`):
    tr_q, bt_q = lib.tucked_trousers_and_boots(
        f"yql_{s}_riding_breeches",
        f"yql_{s}_brass_riding_boots",
        p_ivory,
        p_ebony,
        p_cognac,
        paint_cuff=p_gold,
        bag=0.026,
        boot_top=0.45,
    )
    frock_skirts_q = pf.forged_pteruges_skirt(
        f"yql_{s}_frock_skirts",
        p_indigo,
        p_terracotta,
        metal_trim_paint=p_gold,
        z_bot=core.KNEE - 0.04,
        n_straps=10,
        with_tassets=False,
    )
    for fq_p in frock_skirts_q:
        fq_p.paint = dict(p_indigo)

    items.append(
        _compile_hero_piece(
            cid,
            f"yql_{s}_riding_breeches",
            "Gilt-Bordered Indigo Frock-Skirts & Cream-and-Indigo Strapped Riding Breeches",
            "legs",
            tr_q + frock_skirts_q,
            legged=True,
        )
    )
    items.append(
        _compile_hero_piece(
            cid,
            f"yql_{s}_brass_riding_boots",
            "Polished Cognac-and-Ebony Brass-Trimmed Qiblai Riding Boots",
            "feet",
            bt_q,
        )
    )

    # 6. BACK (`yql_{s}_ceremonial_sash_cape` — `dorsal_cloth_cape(..., None, ...)` + `cp.cloth = None` + `t_dense` clearance!):
    cape_q = _cape_cleared_over_parts(f"yql_{s}_ceremonial_sash_cape", p_terracotta, core.ANKLE + 0.12, [frock_q, gorget_q, belt_q, *tr_q, *frock_skirts_q])
    items.append(
        _compile_hero_piece(
            cid,
            f"yql_{s}_ceremonial_sash_cape",
            "Ceremonial Terracotta-and-Gold Brocade Qiblai Legate Sash-Cape",
            "back",
            cape_q,
        )
    )
    return items


# ===========================================================================================================
# 9. OUTFIT RECORDS (`M+F` FULL PARITY) & STRICT SELF-VERIFICATION
# ===========================================================================================================

def jaqaar_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"jqr_{s}_jaguar_pelt_hood",
        "torso": f"jqr_{s}_jaguar_fur_coat",
        "gloves": f"jqr_{s}_ringed_archer_bracers",
        "legs": f"jqr_{s}_jaguar_green_trousers",
        "feet": f"jqr_{s}_jaguar_cuffed_boots",
        "back": f"jqr_{s}_pelt_quiver_tail",
        "hold": {"L": "jqr_tiger_tribe_recurve_bow"},
        "beard": None,
        "beard_chance": 0.0,
        "role": "pc",
        "char_type": "pc",
        "ancestry": {"asian": 0.68, "caucasian": 0.22, "african": 0.10},
        "skin": ["#a8744a"],
        "hair": "braid01",
        "hair_colors": ["#151211"],
        "eye_colors": ["#3b2a1a"],
        "morph": {"muscle": 0.74, "weight": 0.34, "cheek-bones-decr-incr": 0.38},
    }


def matu_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"mtu_{s}_tusk_feather_crest",
        "torso": f"mtu_{s}_shell_bib_cyborg_shoulder",
        "gloves": f"mtu_{s}_cyborg_right_arm",
        "legs": f"mtu_{s}_woven_apron_tattered_hide",
        "feet": f"mtu_{s}_barefoot_anklets",
        "back": f"mtu_{s}_slung_smuggler_bow",
        "hold": {"L": "mtu_skull_masked_crow"},
        "beard": None,
        "beard_chance": 0.0,
        "role": "important_npc",
        "char_type": "important_npc",
        "ancestry": {"asian": 0.52, "african": 0.36, "caucasian": 0.12},
        "skin": ["#58382c"],
        "hair": "Dreads_with_Fade" if s == "m" else "Two_Braided_Cornrows_Female",
        "hair_colors": ["#141010"],
        "eye_colors": ["#241815"],
        "morph": {"muscle": 0.72, "weight": 0.14, "proportion": 0.56},
    }


def rorri_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"rrr_{s}_warband_white_mane",
        "torso": f"rrr_{s}_baldric_rune_chest",
        "gloves": f"rrr_{s}_crimson_brawler_wraps",
        "legs": f"rrr_{s}_spiked_crimson_tasset_kilt",
        "feet": f"rrr_{s}_shinguards_footwraps",
        "back": f"rrr_{s}_raider_back_sling",
        "hold": {"R": "rrr_braggart_notched_cleaver", "L": "rrr_braggart_bearded_hatchet"},
        "beard": None,
        "beard_chance": 0.0,
        "role": "pc",
        "char_type": "pc",
        "scale": 1.06,
        "ancestry": {"caucasian": 0.76, "asian": 0.16, "african": 0.08},
        "skin": ["#dcd2ca"],
        "hair": "long01",
        "hair_colors": ["#ede6d6"],
        "eye_colors": ["#a8b8c4"],
        "morph": {"muscle": 1.18, "weight": 0.56, "ear-shape-pointed-triangle": 0.85},
    }


def crescent_vigilant_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"ycv_{s}_astral_sentinel_hat",
        "torso": f"ycv_{s}_astral_watch_coat",
        "gloves": f"ycv_{s}_pallid_gauntlets",
        "legs": f"ycv_{s}_astral_hakama",
        "feet": f"ycv_{s}_night_stalker_boots",
        "back": f"ycv_{s}_astral_cloak",
        "hold": {"R": "msh_yusar_shumar_notched_blade", "L": "msh_yusar_pallid_aegis"},
        "type": "important_npc",
        "role": "important_npc",
        "char_type": "important_npc",
        "ancestry": {"asian": 0.52, "caucasian": 0.32, "african": 0.16},
        "skin": ["#be926e"],
        "hair": "ponytail01",
        "hair_colors": ["#14110f"],
        "eye_colors": ["#6d8299"],
        "morph": {"muscle": 0.62, "weight": 0.34, "proportion": 0.55},
    }


def crimson_technomancer_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"rct_{s}_arc_tricorn_shako",
        "torso": f"rct_{s}_crimson_arc_coat",
        "gloves": f"rct_{s}_insulated_arc_gauntlets",
        "legs": f"rct_{s}_striped_breeches",
        "feet": f"rct_{s}_engineer_jackboots",
        "back": f"rct_{s}_capacitor_coil_pack",
        "hold": {"R": "rep_steampunk_pistol"},
        "type": "important_npc",
        "role": "important_npc",
        "char_type": "important_npc",
        "ancestry": {"caucasian": 0.80, "asian": 0.14, "african": 0.06},
        "skin": ["#e3bfa5"],
        "hair": "short02" if s == "m" else "short03",
        "hair_colors": ["#4d3522"],
        "eye_colors": ["#4a6375"],
        "morph": {"muscle": 0.58, "weight": 0.36, "age": 0.35},
    }


def qiblai_legate_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"yql_{s}_mitre_shako",
        "torso": f"yql_{s}_legate_frock_coat",
        "gloves": f"yql_{s}_gilded_cuff_gloves",
        "legs": f"yql_{s}_riding_breeches",
        "feet": f"yql_{s}_brass_riding_boots",
        "back": f"yql_{s}_ceremonial_sash_cape",
        "hold": {"R": "relic_ornate_assault_rifle"},
        "type": "important_npc",
        "role": "important_npc",
        "char_type": "important_npc",
        "ancestry": {"african": 0.42, "caucasian": 0.46, "asian": 0.12},
        "skin": ["#b07a52"],
        "hair": "short02" if s == "m" else "elvs_reverse_french_braid_bun",
        "hair_colors": ["#15110e"],
        "eye_colors": ["#38261a"],
        "morph": {"muscle": 0.60, "weight": 0.36, "proportion": 0.56},
    }


def _verify_all_outputs(
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
    props_list: Sequence[Dict[str, Any]],
) -> None:
    assert len(male_items) == 36 and len(female_items) == 36, (
        f"Expected 36M + 36F = 72 garments, got {len(male_items)}M + {len(female_items)}F"
    )
    assert len(props_list) == 4, f"Expected 4 bespoke props, got {len(props_list)}"

    for it in list(male_items) + list(female_items):
        glb_p = lib.GODOT_CHAR_DIR / it["glb"]
        gsh_p = glb_p.with_suffix(".gshapes.bin")
        assert glb_p.is_file() and glb_p.stat().st_size > 1024, f"Missing/empty garment GLB: {glb_p}"
        assert gsh_p.is_file() and gsh_p.stat().st_size > 64, f"Missing/empty gshapes: {gsh_p}"
        j, b = glbio.read_glb(glb_p.read_bytes())
        prim = j["meshes"][0]["primitives"][0]
        at = prim["attributes"]
        assert "TANGENT" in at and "TEXCOORD_1" in at, f"{it['id']} missing TANGENT or TEXCOORD_1!"
        imgs = j.get("images", [])
        assert len(imgs) >= 3, f"{it['id']} has fewer than 3 PBR textures!"
        for im_m in imgs:
            assert im_m.get("mimeType") == "image/jpeg", f"{it['id']} image {im_m.get('name')} is not JPEG!"
            bv = j["bufferViews"][im_m["bufferView"]]
            sz = Image.open(io.BytesIO(bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]))).size
            nm = str(im_m.get("name", ""))
            if nm.endswith("_orm"):
                assert sz == (512, 512), f"{it['id']} ORM size {sz} != (512, 512)"
            else:
                assert sz == (1024, 1024), f"{it['id']} {nm} size {sz} != (1024, 1024)"

        if it["id"].startswith(("jqr_", "mtu_", "rrr_")):
            assert "fur" not in it, f"{it['id']} must not emit porcupine kchar_fur shell layers!"
            assert "clearcoat" not in it, f"{it['id']} must not carry plastic whole-garment clearcoat!"
        if it["id"].endswith(("_woven_apron_tattered_hide", "_spiked_crimson_tasset_kilt", "_jaguar_green_trousers")):
            assert it.get("legged") is True, f"{it['id']} missing legged=True!"
            if not it["id"].endswith("_jaguar_green_trousers"):
                assert not it.get("loose"), f"{it['id']} must not carry loose=True bucket push!"
        if it["id"].endswith(("_shell_bib_cyborg_shoulder", "_baldric_rune_chest")):
            assert it.get("open_torso") is True, f"{it['id']} missing open_torso=True!"
            assert "Human.nipple" not in it.get("hide_parts", []), f"{it['id']} hides Human.nipple despite open_torso!"
        if it["id"].endswith(("_barefoot_anklets", "_shinguards_footwraps")):
            assert it.get("open_feet") is True, f"{it['id']} missing open_feet=True!"
            assert int(it.get("hides", 999)) <= 40, f"{it['id']} hides bare foot ({it.get('hides')}) despite open_feet!"
        if it["slot"] != "head" and j.get("skins"):
            skin = j["skins"][0]
            n_names = [nd.get("name", "") for nd in j.get("nodes", [])]
            j_names = [n_names[ji] for ji in skin.get("joints", [])]
            h_slots = [idx for idx, nm in enumerate(j_names) if nm in ("Head", "HeadTop_End", "LeftEye", "RightEye", "Jaw")]
            if h_slots:
                Ja = glbio.accessor(j, b, at["JOINTS_0"])
                Wa = glbio.accessor(j, b, at["WEIGHTS_0"])
                bad = int((np.isin(Ja, h_slots) & (Wa > 0)).any(axis=1).sum())
                assert bad == 0, f"{it['id']} ({it['slot']}) has {bad} vertices with Head bone weight!"

    by_pid = {pr["id"]: pr for pr in props_list}
    for pr in props_list:
        p_glb = lib.GODOT_CHAR_DIR / pr["glb"]
        assert p_glb.is_file() and p_glb.stat().st_size > 1024, f"Missing/empty prop GLB: {p_glb}"
        j, b = glbio.read_glb(p_glb.read_bytes())
        prim = j["meshes"][0]["primitives"][0]
        at = prim["attributes"]
        assert "TANGENT" in at and "TEXCOORD_1" in at, f"{pr['id']} missing TANGENT or TEXCOORD_1!"
        for im_m in j.get("images", []):
            assert im_m.get("mimeType") == "image/jpeg", f"{pr['id']} image {im_m.get('name')} is not JPEG!"
            bv = j["bufferViews"][im_m["bufferView"]]
            sz = Image.open(io.BytesIO(bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]))).size
            nm = str(im_m.get("name", ""))
            if nm.endswith("_orm"):
                assert sz == (512, 512), f"{pr['id']} ORM size {sz} != (512, 512)"
            else:
                assert sz == (1024, 1024), f"{pr['id']} {nm} size {sz} != (1024, 1024)"

    # 1. Verify `jqr_tiger_tribe_recurve_bow` canonical dynamic bow fields & zero static chord vertices
    bow = by_pid["jqr_tiger_tribe_recurve_bow"]
    assert bow.get("string") == [0, 0.70, -0.11, 0, -0.70, -0.11]
    assert bow.get("arrow") == "arrow" and bow.get("arrow_arm") == 1.65
    jb, bb = glbio.read_glb((lib.GODOT_CHAR_DIR / bow["glb"]).read_bytes())
    P_bow = glbio.accessor(jb, bb, jb["meshes"][0]["primitives"][0]["attributes"]["POSITION"])
    chord_v = int(((np.abs(P_bow[:, 1]) < 0.45) & (P_bow[:, 2] < -0.080)).sum())
    assert chord_v == 0, f"Static bowstring vertices detected on jqr_tiger_tribe_recurve_bow ({chord_v})!"

    # 2. Verify `rrr_braggart_notched_cleaver` (~1.48m total, >=0.125m wide) & `rrr_braggart_bearded_hatchet`
    clv = by_pid["rrr_braggart_notched_cleaver"]
    jcl, bcl = glbio.read_glb((lib.GODOT_CHAR_DIR / clv["glb"]).read_bytes())
    P_clv = glbio.accessor(jcl, bcl, jcl["meshes"][0]["primitives"][0]["attributes"]["POSITION"])
    assert float(P_clv[:, 1].max() - P_clv[:, 1].min()) >= 1.46, "Cleaver total length < 1.46m!"
    assert float(P_clv[:, 2].max() - P_clv[:, 2].min()) >= 0.125, "Cleaver blade width < 0.125m!"

    axe = by_pid["rrr_braggart_bearded_hatchet"]
    assert axe.get("hand") == "L" and axe.get("kind") == "axe" and axe.get("low_turn") == 0
    ja, ba = glbio.read_glb((lib.GODOT_CHAR_DIR / axe["glb"]).read_bytes())
    P_axe = glbio.accessor(ja, ba, ja["meshes"][0]["primitives"][0]["attributes"]["POSITION"])
    head_verts = P_axe[P_axe[:, 2] > 0.06]
    assert len(head_verts) > 20, "Missing bearded axe blade vertices toward +Z!"
    assert float(head_verts[:, 1].max()) <= -0.23 and float(head_verts[:, 1].min()) >= -0.46, (
        f"Axe head Y range {head_verts[:, 1].min():.3f}..{head_verts[:, 1].max():.3f} not on LeftHand -Y thumb-side!"
    )

    # 3. Verify `mtu_skull_masked_crow` stands upright on `LeftHand` (`+Y` in mesh with `upright=[0, 1, 0]`, ~0.48m wingspan)!
    crow = by_pid["mtu_skull_masked_crow"]
    assert crow.get("hand") == "L" and crow.get("upright") == [0, 1, 0] and crow.get("grip") == "wide"
    jc, bc = glbio.read_glb((lib.GODOT_CHAR_DIR / crow["glb"]).read_bytes())
    P_crow = glbio.accessor(jc, bc, jc["meshes"][0]["primitives"][0]["attributes"]["POSITION"])
    assert float(P_crow[:, 1].min()) >= -0.025 and float(P_crow[:, 1].max()) >= 0.32, (
        f"Crow Y bounds {P_crow[:, 1].min():.3f}..{P_crow[:, 1].max():.3f} not perched upright above [0,0,0]!"
    )
    assert float(P_crow[:, 0].max() - P_crow[:, 0].min()) >= 0.46, "Crow wingspan < 0.46m!"


def main() -> None:
    t0 = time.perf_counter()
    for mk, rel in HERO_PATTERNS.items():
        ap = lib.lfs_real(lib.PATTERNS_ROOT / rel / "albedo.jpg") or lib.lfs_real(lib.PATTERNS_ROOT / rel / "albedo.png")
        assert ap is not None, f"Missing pattern sheet for {mk}: {rel}"

    orig_slim = gnat.compact_and_slim_v2_glb

    def _slim_keep_1k(glb_path: Path, recompress_bloated_jpegs: bool = False, slot: str = "") -> int:
        return orig_slim(glb_path, recompress_bloated_jpegs=False, slot=slot)

    gnat.compact_and_slim_v2_glb = _slim_keep_1k
    try:
        with lib.cultural_motif_scope(HERO_HEX, {}, custom_fn=_hero_motif):
            if hasattr(gnat, "_MOTIF_TO_PATTERN_REL"):
                gnat._MOTIF_TO_PATTERN_REL.update(HERO_PATTERNS)

            print("[Batch C + Legacy Rebuilds] Building 4 bespoke 1K PBR hero weapons & props...")
            props_list = build_hero_props()

            print("[Batch C + Legacy Rebuilds] Compiling mpfb_male hero garments...")
            set_body("mpfb_male")
            male_items = (
                build_jaqaar_for_sex("m")
                + build_matu_for_sex("m")
                + build_rorri_for_sex("m")
                + build_crescent_vigilant_for_sex("m")
                + build_crimson_technomancer_for_sex("m")
                + build_qiblai_legate_for_sex("m")
            )

            print("[Batch C + Legacy Rebuilds] Compiling mpfb_female hero garments...")
            set_body("mpfb_female")
            female_items = (
                build_jaqaar_for_sex("f")
                + build_matu_for_sex("f")
                + build_rorri_for_sex("f")
                + build_crescent_vigilant_for_sex("f")
                + build_crimson_technomancer_for_sex("f")
                + build_qiblai_legate_for_sex("f")
            )
    finally:
        gnat.compact_and_slim_v2_glb = orig_slim

    _verify_all_outputs(male_items, female_items, props_list)

    tier_patches = [
        {
            "people_id": "beast_riders",
            "tier_id": "pc_jaqaar_tiger_tribe",
            "share": 0.0,
            "char_type": "pc",
            "label": "Jaqaar · Tiger Tribe Jaguar-Pelt Stalker (PC)",
            "male": jaqaar_outfit("m"),
            "female": jaqaar_outfit("f"),
        },
        {
            "people_id": "islanders",
            "tier_id": "npc_matu_smuggler_chief",
            "share": 0.0,
            "char_type": "important_npc",
            "label": "Matu · Islander Cyborg Smuggler Chief (NPC)",
            "male": matu_outfit("m"),
            "female": matu_outfit("f"),
        },
        {
            "people_id": "fellgangs",
            "tier_id": "pc_rorri_the_braggart",
            "share": 0.0,
            "char_type": "pc",
            "label": "Rorri the Braggart · Fellgang Raider Champion (PC)",
            "male": rorri_outfit("m"),
            "female": rorri_outfit("f"),
        },
        {
            "people_id": "yusar",
            "tier_id": "crescent_vigilant",
            "share": 0.0,
            "char_type": "important_npc",
            "label": "Crescent Vigilant (Astral Night-Watcher)",
            "male": crescent_vigilant_outfit("m"),
            "female": crescent_vigilant_outfit("f"),
        },
        {
            "people_id": "iron_republic",
            "tier_id": "crimson_technomancer",
            "share": 0.0,
            "char_type": "important_npc",
            "label": "Crimson Technomancer (Arc-Furnace Magus)",
            "male": crimson_technomancer_outfit("m"),
            "female": crimson_technomancer_outfit("f"),
        },
        {
            "people_id": "yuni",
            "tier_id": "yuni_hero_qiblai_legate",
            "share": 0.014694,
            "char_type": "important_npc",
            "label": "Legate-Technate of the Qiblai Mission",
            "male": qiblai_legate_outfit("m"),
            "female": qiblai_legate_outfit("f"),
        },
    ]

    gnat.write_culture_manifest(
        culture_id="beast_riders",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_heroes_jaqaar_matu_rorri_legacy",
        tier_patches=tier_patches,
    )


if __name__ == "__main__":
    main()
