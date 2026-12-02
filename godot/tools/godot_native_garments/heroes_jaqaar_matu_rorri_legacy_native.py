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
    # 1. Jaqaar (`jqr_`) — Tiger Tribe Jaguar-Pelt Stalker (Image 9)
    "jqr_jaguar_gold":     "#dea649",
    "jqr_jaguar_amber":    "#b87828",
    "jqr_jaguar_spot":     "#1a1410",
    "jqr_belly_cream":     "#efe6cf",
    "jqr_forest_green":    "#2b4c33",
    "jqr_olive_band":      "#3d5738",
    "jqr_ochre_weave":     "#bd8c42",
    "jqr_leather_dark":    "#3b2618",
    "jqr_leather_mid":     "#5c3a24",
    "jqr_bronze_ring":     "#9c783e",
    "jqr_bone_tooth":      "#e8dfc8",
    "jqr_braid_black":     "#171413",
    "jqr_paint_white":     "#eceae4",
    "jqr_paint_charcoal":  "#262528",
    "jqr_fletch_grey":     "#9aa0a6",
    # 2. Matu (`mtu_`) — Islander Cyborg Smuggler Chief (Image 10)
    "mtu_skin_umbrian":    "#6e433d",
    "mtu_scalp_dark":      "#211716",
    "mtu_ash_white":       "#edeae2",
    "mtu_plume_yellow":    "#e0b83a",
    "mtu_plume_orange":    "#cc4f2b",
    "mtu_plume_green":     "#76ab46",
    "mtu_plume_black":     "#1c1b1e",
    "mtu_ivory_tusk":      "#e6ddca",
    "mtu_silver_ring":     "#c6ccd2",
    "mtu_bead_red":        "#b82b24",
    "mtu_bead_blue":       "#2f5278",
    "mtu_nacre_pearl":     "#dce3e6",
    "mtu_fibre_mat":       "#b8a582",
    "mtu_tapa_tan":        "#ab8560",
    "mtu_tapa_dark":       "#5c422f",
    "mtu_cyborg_gunmetal": "#4b5057",
    "mtu_cyborg_steel":    "#8b929c",
    "mtu_cyborg_dark":     "#25282c",
    "mtu_apron_yellow":    "#d6b849",
    "mtu_apron_crimson":   "#a82a24",
    # 3. Rorri the Braggart (`rrr_`) — Fellgang Raider Champion (Image 11)
    "rrr_skin_pale":       "#d8cfc8",
    "rrr_mane_white":      "#ebe6da",
    "rrr_crimson_mask":    "#a82420",
    "rrr_crimson_kilt":    "#94302a",
    "rrr_crimson_wrap":    "#852824",
    "rrr_rune_black":      "#1c1c20",
    "rrr_baldric_ochre":   "#bd6828",
    "rrr_belt_yellow":     "#cca034",
    "rrr_corset_slate":    "#374244",
    "rrr_skirt_slate":     "#2d3739",
    "rrr_shaggy_fur":      "#a89474",
    "rrr_pouch_brown":     "#6e3c22",
    "rrr_linen_white":     "#e6e2d6",
    "rrr_spike_steel":     "#adb4bd",
    "rrr_iron_dark":       "#3c4047",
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

    if base == "jqr_rosette":
        # Golden jaguar pelt with dark broken ring-rosettes enclosing amber centers + creamy white belly border!
        nx = max(7.0, round(aspect * 9.0))
        ny = 7.0
        gx = np.floor(u * nx)
        gy = np.floor(v * ny)
        jitter_x = 0.22 * np.sin(gx * 12.7 + gy * 31.3)
        jitter_y = 0.22 * np.cos(gx * 27.1 - gy * 17.9)
        lx = ((u * nx) % 1.0) - 0.5 - jitter_x
        ly = ((v * ny) % 1.0) - 0.5 - jitter_y
        rad = np.hypot(lx * 1.08, ly * 0.96)
        ang = np.arctan2(ly, lx)
        gap = np.sin(3.0 * ang + gx * 1.9 + gy * 2.7) > -0.45
        ring = (rad > 0.16) & (rad < 0.34) & gap
        core_warm = rad <= 0.16
        dot_sub = (np.hypot(((u * nx * 2.0 + 0.5) % 1.0) - 0.5, ((v * ny * 2.0 + 0.5) % 1.0) - 0.5) < 0.14)
        amber_c = np.asarray(gnat.srgb_hex_to_lin("#b57120"), dtype=np.float64)[None, None, :]
        cream_c = np.asarray(gnat.srgb_hex_to_lin("#efe6cf"), dtype=np.float64)[None, None, :]
        belly = v > (0.84 + 0.04 * np.sin(u * 12.0 * math.pi))
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        out = np.where(core_warm[..., None], amber_c, out)
        out = np.where((ring | (dot_sub & (~core_warm)))[..., None], fg_c, out)
        out = np.where(belly[..., None], cream_c, out)
        return np.clip(out, 0.0, 1.0)

    if base == "jqr_green_geo":
        # Forest-green & ochre geometric diamond/chevron Tiger Tribe weave (Image 9 sash & trousers!)
        nx = max(6.0, round(aspect * 8.0))
        cu = np.abs(((u * nx) % 1.0) * 2.0 - 1.0)
        cv = np.abs(((v * 4.0) % 1.0) * 2.0 - 1.0)
        diam = (np.abs(cu + cv - 1.0) < 0.20) | (np.abs(cu + cv - 0.42) < 0.12)
        bdr = (v < 0.10) | (v > 0.90) | ((v > 0.46) & (v < 0.54))
        dark_g = np.asarray(gnat.srgb_hex_to_lin("#1c3322"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        out = np.where((cu + cv < 0.42)[..., None], dark_g, out)
        out = np.where((diam | bdr)[..., None], fg_c, out)
        return np.clip(out, 0.0, 1.0)

    if base == "jqr_warpaint":
        # Fierce Tiger Tribe alternating white & charcoal war-paint stripes (Image 9 cheeks & forearms!)
        st_w = np.sin(2.0 * math.pi * u * 7.0) > 0.28
        st_d = np.sin(2.0 * math.pi * u * 7.0 + math.pi) > 0.35
        char_c = np.asarray(gnat.srgb_hex_to_lin("#242326"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        out = np.where(st_d[..., None], char_c, out)
        out = np.where(st_w[..., None], fg_c, out)
        return np.clip(out, 0.0, 1.0)

    if base == "mtu_shell_bib":
        # Rows of shimmering iridescent mother-of-pearl discs stitched onto woven pandanus fibre (Image 10!)
        nx, ny = 8.0, 10.0
        lx = ((u * nx) % 1.0) - 0.5
        ly = ((v * ny) % 1.0) - 0.5
        rr = np.hypot(lx, ly)
        disc = (rr < 0.41) & (v < 0.68)
        hole = (rr < 0.09) & (v < 0.68)
        weave_line = (v >= 0.68) & (((np.floor(v * 28.0) + np.floor(u * 18.0)) % 2.0) < 0.5)
        pearl_hi = np.asarray(gnat.srgb_hex_to_lin("#eef4f7"), dtype=np.float64)[None, None, :]
        dark_st = np.asarray(gnat.srgb_hex_to_lin("#4a3a2a"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        out = np.where(weave_line[..., None], bg_c * 0.76, out)
        out = np.where(disc[..., None], fg_c * (0.85 + 0.22 * (lx + 0.5))[..., None] + 0.10 * pearl_hi, out)
        out = np.where(hole[..., None], dark_st, out)
        return np.clip(out, 0.0, 1.0)

    if base == "mtu_apron_stripe":
        # Vibrant Islander yellow apron crossed by crimson-and-ochre vertical/horizontal band (Image 10!)
        red_band = (v > 0.34) & (v < 0.58)
        ticks = red_band & (np.sin(2.0 * math.pi * u * 16.0) > 0.25)
        hem_weave = (v > 0.84) & (np.sin(2.0 * math.pi * u * 22.0) > 0.0)
        gold_tick = np.asarray(gnat.srgb_hex_to_lin("#e6be45"), dtype=np.float64)[None, None, :]
        dark_w = np.asarray(gnat.srgb_hex_to_lin("#5c442c"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        out = np.where(red_band[..., None], fg_c, out)
        out = np.where(ticks[..., None], gold_tick, out)
        out = np.where(hem_weave[..., None], dark_w, out)
        return np.clip(out, 0.0, 1.0)

    if base == "mtu_ash_thigh":
        # Bold white volcanic-ash chevron & band war-paint over Islander skin (Image 10 thighs & forearm!)
        chev = np.abs(((v * 4.5) % 1.0) - 0.5 - 0.28 * np.abs(((u * 3.0) % 1.0) * 2.0 - 1.0)) < 0.13
        dots = (np.hypot(((u * 9.0) % 1.0) - 0.5, ((v * 9.0) % 1.0) - 0.5) < 0.18) & (v > 0.20) & (v < 0.80)
        mask = (chev | dots) & (v > 0.12) & (v < 0.88)
        return np.where(mask[..., None], fg_c, bg_c)

    if base == "rrr_rune_brand":
        # Crisp black Fellgang circle-cross-hook warband brand on right pectoral (Image 11!)
        dx = (u - 0.5) * 2.2
        dy = (v - 0.46) * 2.2
        rr = np.hypot(dx, dy)
        ring = (rr > 0.44) & (rr < 0.62) & (~((dx > 0.15) & (dy < -0.10)))
        stem = (np.abs(dx) < 0.075) & (dy > -0.58) & (dy < 0.92)
        bar = (np.abs(dy + 0.05) < 0.075) & (dx > -0.45) & (dx < 0.48)
        hook = (np.abs(dx - 0.24) < 0.07) & (dy > -0.48) & (dy < 0.12)
        glyph = ring | stem | bar | hook
        return np.where(glyph[..., None], fg_c, bg_c)

    if base == "ycv_moon_phase":
        # Silver crescent & astral star-phase border on midnight-indigo silk
        nx = max(6.0, round(aspect * 7.0))
        lx = ((u * nx) % 1.0) - 0.5
        ly = (v - 0.5) * 1.7
        c1 = np.hypot(lx, ly) < 0.34
        c2 = np.hypot(lx - 0.14, ly) < 0.29
        cresc = c1 & (~c2)
        bdr = (v < 0.10) | (v > 0.90)
        return np.where((cresc | bdr)[..., None], fg_c, bg_c)

    if base == "rct_crimson_stripe":
        # Republican technomancer charcoal-and-crimson vertical cavalry/engineer trouser stripe
        st = ((np.abs(u - 0.25) < 0.055) | (np.abs(u - 0.75) < 0.055) | (np.sin(2.0 * math.pi * u * 16.0) > 0.78)) & (v >= -1.0)
        return np.broadcast_to(np.where(st[..., None], fg_c, bg_c), (H, W, 3)).copy()

    if base == "yql_tiraz_gold":
        # Sahel-Gaudi Qiblai geometric tiraz fretwork & medallion band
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
    """Watertight double-sided 6-col ribbon/lapel/strap/feather/braid strip."""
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
        gold = gnat.srgb_hex_to_lin("#dea649")
        spot = gnat.srgb_hex_to_lin("#1a1410")
        alb = _hero_motif("jqr_rosette", sw, sh, spot, gold, aspect=2.2)
        assert alb is not None
        lum = 0.299 * alb[..., 0] + 0.587 * alb[..., 1] + 0.114 * alb[..., 2]
        return alb.astype(np.float32), lum.astype(np.float32)

    def _fellgang_rune_steel_tex(sh: int, sw: int) -> Tuple[np.ndarray, np.ndarray]:
        v = np.linspace(0.0, 1.0, sh, endpoint=False)[:, None]
        u = np.linspace(0.0, 1.0, sw, endpoint=False)[None, :]
        c_dark = np.asarray(gnat.srgb_hex_to_lin("#3d404a"), dtype=np.float32)[None, None, :]
        c_rune = np.asarray(gnat.srgb_hex_to_lin("#dfe5ed"), dtype=np.float32)[None, None, :]
        # Angular etched Fellgang runes running along lower half of blade flat (Image 11!)
        in_band = (v > 0.08) & (v < 0.44) & (u > 0.12) & (u < 0.88)
        cell_v = (v * 9.0) % 1.0
        cell_u = (u - 0.5) * 4.5
        slash1 = np.abs(cell_u - (cell_v - 0.5) * 1.1) < 0.075
        slash2 = (np.abs(cell_u + (cell_v - 0.5) * 0.9) < 0.065) & (np.floor(v * 9.0) % 2 == 0)
        stem = (np.abs(cell_u) < 0.055) & (cell_v > 0.15) & (cell_v < 0.85)
        rune = in_band & (slash1 | slash2 | stem) & (cell_v > 0.14) & (cell_v < 0.86)
        alb = np.where(rune[..., None], c_rune, c_dark)
        hgt = np.where(rune, 0.20, 0.65).astype(np.float32)
        return alb, hgt

    # -------------------------------------------------------------------------------------------------------
    # 1. `jqr_tiger_tribe_recurve_bow` — Jaguar-Fur Wrapped Recurve Composite Hunting Bow (L, ZERO static string!)
    # -------------------------------------------------------------------------------------------------------
    m_bow = gnat.NativePropMesh()
    # Leather riser grip at [0, 0, 0]
    m_bow.add_lathe(
        [(-0.056, 0.0165), (-0.025, 0.0185), (0.0, 0.0175), (0.025, 0.0185), (0.056, 0.0165)],
        n_seg=14, scale_xz=(0.86, 1.14), mat_slot=2,
    )
    for sy in (1.0, -1.0):
        # Recurve composite horn-and-wood limb: bows slightly forward (+Z) near mid-limb then recurves back to nock [0, ±0.64, -0.15]!
        limb_pts = [
            [0.0, sy * 0.050,  0.000],
            [0.0, sy * 0.175,  0.018],
            [0.0, sy * 0.320,  0.006],
            [0.0, sy * 0.460, -0.048],
            [0.0, sy * 0.575, -0.118],
            [0.0, sy * 0.640, -0.150],  # exact live string nock!
            [0.0, sy * 0.672, -0.138],  # carved bone siyah recurve tip!
        ]
        limb_rad = [
            (0.014, 0.020), (0.0135, 0.019), (0.0125, 0.0175),
            (0.011, 0.015), (0.0095, 0.013), (0.008, 0.010), (0.0045, 0.006),
        ]
        if sy < 0.0:
            limb_pts = list(reversed(limb_pts))
            limb_rad = list(reversed(limb_rad))
        _append_swept_tube_to_prop(m_bow, limb_pts, limb_rad, mat_slot=0, n_seg=14)

        # Signature plush spotted golden jaguar-fur limb wraps above & below riser + dark rawhide cross-lashing (Image 9!)
        fur_pts = [
            [0.0, sy * 0.055, 0.002],
            [0.0, sy * 0.125, 0.012],
            [0.0, sy * 0.195, 0.018],
        ]
        fur_rad = [(0.019, 0.024), (0.021, 0.026), (0.0185, 0.0235)]
        if sy < 0.0:
            fur_pts = list(reversed(fur_pts))
            fur_rad = list(reversed(fur_rad))
        _append_swept_tube_to_prop(m_bow, fur_pts, fur_rad, mat_slot=1, n_seg=14)

        lash_pts = [[0.0, sy * 0.195, 0.018], [0.0, sy * 0.255, 0.014], [0.0, sy * 0.310, 0.008]]
        lash_rad = [(0.016, 0.021), (0.0155, 0.020), (0.0145, 0.019)]
        if sy < 0.0:
            lash_pts = list(reversed(lash_pts))
            lash_rad = list(reversed(lash_rad))
        _append_swept_tube_to_prop(m_bow, lash_pts, lash_rad, mat_slot=2, n_seg=12)

        # Pale bone recurve siyah tip & nock collar
        nock_pts = [[0.0, sy * 0.610, -0.136], [0.0, sy * 0.642, -0.150], [0.0, sy * 0.674, -0.137]]
        nock_rad = [(0.0095, 0.012), (0.009, 0.011), (0.004, 0.0055)]
        if sy < 0.0:
            nock_pts = list(reversed(nock_pts))
            nock_rad = list(reversed(nock_rad))
        _append_swept_tube_to_prop(m_bow, nock_pts, nock_rad, mat_slot=3, n_seg=10)

    props_out.append(
        export_native_prop_1k_glb(
            "jqr_tiger_tribe_recurve_bow",
            m_bow,
            [
                {"color": "#5c3b24", "metallic": 0.0, "roughness": 0.46, "pattern": "beast-riders/saddle", "pat_mix": 0.28},
                {"color": "#dea649", "metallic": 0.0, "roughness": 0.80, "proc_fn": _jaguar_fur_prop_tex},
                {"color": "#332015", "metallic": 0.0, "roughness": 0.64},
                {"color": "#e6dcc5", "metallic": 0.0, "roughness": 0.36},
            ],
            {
                "label": "Jaqaar's Jaguar-Fur Wrapped Tiger Tribe Recurve Bow",
                "hand": "L",
                "kind": "bow",
                "grip": "fist",
                "arrow_arm": 1.65,
                "string": [0.0, 0.64, -0.15, 0.0, -0.64, -0.15],
                "arrow": "arrow",
                "people": "beast_riders",
                "culture_label": "Beast Riders (Tiger Tribe)",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 2. `mtu_skull_masked_crow` — Skull-Masked Tropical Crow Perched on Left Hand (L, `upright: [0, 1, 0]`)
    #    Verified LeftHand `upright: [0, 1, 0]` transform (`M = Q_turn @ GQ @ Rx(PI)`):
    #      mesh `+Y` -> World `[0, +1, 0]` (STRAIGHT UP!)
    #      mesh `-Z` -> World `[+0.352, 0, +0.936]` (FORWARD toward viewer!)
    #      mesh `±X` -> Horizontal spread wingspan!
    # -------------------------------------------------------------------------------------------------------
    m_crow = gnat.NativePropMesh()
    # Twin scaly dark talons gripping `[0, 0, 0]` & legs rising to body at `y = 0.082 m`
    for sx_leg in (-1.0, 1.0):
        bx = sx_leg * 0.022
        _append_swept_tube_to_prop(
            m_crow,
            [[bx, 0.002, -0.004], [bx * 1.05, 0.042, 0.012], [bx * 0.90, 0.085, 0.006]],
            [(0.0045, 0.0045), (0.0042, 0.0042), (0.0085, 0.0095)],
            mat_slot=0, n_seg=8,
        )
        for toe_dx, toe_dz in ((-0.008, -0.026), (0.006, -0.028), (0.000, 0.022)):
            _append_swept_tube_to_prop(
                m_crow,
                [[bx, 0.004, -0.002], [bx + toe_dx * 0.6, -0.003, toe_dz * 0.6], [bx + toe_dx, -0.010, toe_dz]],
                [(0.004, 0.004), (0.0032, 0.0032), (0.0015, 0.0015)],
                mat_slot=0, n_seg=6,
            )

    # Glossy charcoal-black corvid body & neck rising forward-and-up (`z = +0.06` tail base to `z = -0.055` breast/head)
    _append_swept_tube_to_prop(
        m_crow,
        [
            [0.0, 0.072,  0.068],
            [0.0, 0.098,  0.032],
            [0.0, 0.132, -0.004],
            [0.0, 0.168, -0.032],
            [0.0, 0.196, -0.046],
        ],
        [(0.018, 0.018), (0.042, 0.038), (0.048, 0.044), (0.038, 0.036), (0.026, 0.026)],
        mat_slot=0, n_seg=14,
    )
    # Fanned black tail feathers (`z = +0.06 .. +0.20 m`)
    for kt in range(-2, 3):
        ang_t = kt * 0.16
        Q_tail = np.array([
            [[math.sin(ang_t) * 0.012 - 0.014, 0.078, 0.062], [math.sin(ang_t) * 0.012 + 0.014, 0.078, 0.062]],
            [[math.sin(ang_t) * 0.034 - 0.020, 0.064, 0.132], [math.sin(ang_t) * 0.034 + 0.020, 0.064, 0.132]],
            [[math.sin(ang_t) * 0.052 - 0.016, 0.052, 0.198], [math.sin(ang_t) * 0.052 + 0.016, 0.052, 0.198]],
        ], dtype=np.float64)
        _append_solid_plate_to_prop(m_crow, Q_tail, 0.0036, mat_slot=0)

    # Dramatic outspread black-and-umber wings (`x = ±0.038 .. ±0.285 m`, arched upward with splayed primary tips!)
    for sx_w in (-1.0, 1.0):
        Q_wing = np.zeros((5, 6, 3), dtype=np.float64)
        span_u = [0.036, 0.095, 0.162, 0.228, 0.285]
        lift_y = [0.146, 0.186, 0.218, 0.236, 0.244]
        lead_z = [-0.026, -0.048, -0.056, -0.044, -0.024]
        chord_z = [0.088, 0.112, 0.118, 0.096, 0.056]
        for r_w in range(5):
            for c_w in range(6):
                fc_w = c_w / 5.0
                jag_z = 0.014 * (fc_w ** 1.5) * abs(math.sin(r_w * 2.4))
                Q_wing[r_w, c_w] = [
                    sx_w * span_u[r_w],
                    lift_y[r_w] - 0.024 * fc_w,
                    lead_z[r_w] + (chord_z[r_w] + jag_z) * fc_w,
                ]
        _append_solid_plate_to_prop(m_crow, Q_wing, 0.0045, mat_slot=0)

    # Miniature carved pale ivory bird-skull mask (`mat_slot=1`, `metallic=0.0`, open hooked upper & lower beak pointing `-Z`!)
    _append_swept_tube_to_prop(
        m_crow,
        [
            [0.0, 0.204, -0.036],
            [0.0, 0.208, -0.066],
            [0.0, 0.198, -0.102],
            [0.0, 0.176, -0.132],
            [0.0, 0.152, -0.146],
        ],
        [(0.029, 0.026), (0.027, 0.022), (0.016, 0.014), (0.009, 0.009), (0.0025, 0.003)],
        mat_slot=1, n_seg=12,
    )
    # Open lower mandible + lateral zygomatic skull-cheek arches framing dark eye sockets!
    _append_swept_tube_to_prop(
        m_crow,
        [[0.0, 0.182, -0.054], [0.0, 0.166, -0.088], [0.0, 0.148, -0.116]],
        [(0.014, 0.010), (0.009, 0.007), (0.0025, 0.003)],
        mat_slot=1, n_seg=8,
    )
    for sx_sk in (-1.0, 1.0):
        _append_swept_tube_to_prop(
            m_crow,
            [[sx_sk * 0.026, 0.204, -0.040], [sx_sk * 0.032, 0.194, -0.064], [sx_sk * 0.018, 0.194, -0.088]],
            [(0.0055, 0.0055), (0.006, 0.006), (0.005, 0.005)],
            mat_slot=1, n_seg=8,
        )

    # Red-and-ivory smuggler tally neck-tag dangling beneath skull mask (`mat_slot=3`)
    m_crow.add_box((0.0, 0.132, -0.066), (0.008, 0.024, 0.004), mat_slot=3, bevel=0.0015)

    # Tall sweeping lime-green (`mat_slot=2`), vermilion-orange (`mat_slot=3`) & golden-yellow (`mat_slot=4`) feather crest!
    crest_specs = [
        # (dx_tip, y_tip, dz_tip, width, slot_i)
        (0.000, 0.342,  0.078, 0.024, 2),  # tall sweeping lime-green main plume!
        (-0.026, 0.285, 0.088, 0.020, 3),  # sweeping vermilion-orange plume!
        (0.024, 0.268,  0.046, 0.018, 4),  # bright yellow forward-arched plume!
    ]
    for dx_c, yt_c, dz_c, w_c, sl_c in crest_specs:
        p0_c = np.array([dx_c * 0.15, 0.212, -0.044])
        p1_c = np.array([dx_c * 0.55, 0.212 + 0.62 * (yt_c - 0.212), -0.036 + 0.35 * dz_c])
        p2_c = np.array([dx_c, yt_c, -0.030 + dz_c])
        Q_cr = np.array([
            [p0_c - [0.004, 0.0, 0.0], p0_c + [0.004, 0.0, 0.0]],
            [p1_c - [0.0, 0.0, w_c * 0.5], p1_c + [0.0, 0.0, w_c * 0.5]],
            [p2_c - [0.0, 0.004, 0.004], p2_c + [0.0, 0.004, 0.004]],
        ], dtype=np.float64)
        _append_solid_plate_to_prop(m_crow, Q_cr, 0.0032, mat_slot=sl_c)

    props_out.append(
        export_native_prop_1k_glb(
            "mtu_skull_masked_crow",
            m_crow,
            [
                {"color": "#242226", "metallic": 0.06, "roughness": 0.42, "relief": "watered_fluted"},
                {"color": "#e8e1cf", "metallic": 0.00, "roughness": 0.34},
                {"color": "#78b046", "metallic": 0.00, "roughness": 0.52, "relief": "watered_fluted"},
                {"color": "#cc4d29", "metallic": 0.00, "roughness": 0.52, "relief": "watered_fluted"},
                {"color": "#e0b83a", "metallic": 0.00, "roughness": 0.50, "relief": "watered_fluted"},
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
    # 3. `rrr_braggart_notched_cleaver` — Colossal Fellgang Notched Raider Greatsword (~1.48 m, R, edge +Z, notched spine -Z!)
    # -------------------------------------------------------------------------------------------------------
    m_clv = gnat.NativePropMesh()
    # Conical iron spike pommel (`y = -0.300 .. -0.232 m`)
    m_clv.add_lathe(
        [(-0.300, 0.002), (-0.262, 0.025), (-0.245, 0.026), (-0.232, 0.017)],
        n_seg=14, scale_xz=(0.82, 1.08), mat_slot=2,
    )
    # Long crimson-leather wrapped two-hand grip (`y = -0.232 .. +0.055 m`) + iron collar rings
    m_clv.add_lathe(
        [(-0.232, 0.0165), (-0.150, 0.0175), (-0.075, 0.018), (0.000, 0.018), (0.055, 0.0195)],
        n_seg=14, scale_xz=(0.76, 1.18), mat_slot=3,
    )
    for y_ring in (-0.228, -0.115, 0.052):
        m_clv.add_lathe([(y_ring - 0.007, 0.0195), (y_ring + 0.007, 0.0195)], n_seg=14, scale_xz=(0.80, 1.22), mat_slot=2)

    # Heavy dark-iron Fellgang bolster block (`y = +0.055 .. +0.082 m`)
    m_clv.add_box((0.0, 0.068, 0.005), (0.013, 0.014, 0.042), mat_slot=2, bevel=0.003)

    # Colossal broad single-edged cleaver-greatsword blade (`y = +0.078 .. +1.180 m` -> `1.48 m` total length!):
    #   * Keen honed bright-steel cutting bevel along `+Z` (`mat_slot=0`)
    #   * Broad dark-steel rune-etched flat + semicircular-notched `-Z` spine (`mat_slot=1`)!
    # Build 26 fine stations along `y = 0.078 .. 1.180 m` so the 6 semicircular spine notches on `-Z` are sculpted in true 3D!
    n_st_bl = 34
    ys_bl = np.linspace(0.078, 1.180, n_st_bl)
    dark_stations = []
    edge_stations = []
    notch_centers = (0.17, 0.31, 0.45, 0.59, 0.73, 0.87)
    notch_r = 0.026
    for yv in ys_bl:
        u_b = (yv - 0.078) / (1.180 - 0.078)
        # Straight/slightly sweeping keen cutting edge on +Z tapering cleanly to fierce spear-tip at y=1.180!
        if u_b < 0.72:
            z_edge = 0.062 - 0.010 * u_b
            z_spine_base = -0.058 + 0.014 * u_b
        else:
            t_tip = (u_b - 0.72) / 0.28
            z_edge = 0.055 * (1.0 - t_tip ** 1.25) + 0.0015
            z_spine_base = -0.048 * (1.0 - t_tip ** 1.15) - 0.0015

        # Carve semicircular notches into the `-Z` spine (`z_spine` indents inward toward `+Z` at each notch!)
        indent = 0.0
        for yc_n in notch_centers:
            dy_n = abs(float(yv) - yc_n)
            if dy_n < notch_r:
                indent = max(indent, 0.024 * math.sqrt(max(0.0, 1.0 - (dy_n / notch_r) ** 2)))
        z_spine = min(z_edge - 0.012, z_spine_base + indent)
        th_x = max(0.0014, 0.0078 * (1.0 - 0.78 * (u_b ** 1.4)))

        # Honed bright `+Z` edge bevel (`z_spine*0.18 .. z_edge`)
        z_bevel_lo = z_edge - max(0.003, 0.34 * (z_edge - z_spine))
        edge_stations.append((float(yv), 0.5 * (z_edge + z_bevel_lo), max(0.002, z_edge - z_bevel_lo), th_x * 0.82))
        # Dark rune-etched flat & notched `-Z` spine (`z_spine .. z_bevel_lo + 0.006`)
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
                {"color": "#cfd6de", "metallic": 0.96, "roughness": 0.20, "relief": "watered_fluted"},
                {"color": "#3d404a", "metallic": 0.88, "roughness": 0.32, "proc_fn": _fellgang_rune_steel_tex},
                {"color": "#4f545e", "metallic": 0.91, "roughness": 0.30},
                {"color": "#8f2c26", "metallic": 0.00, "roughness": 0.58, "relief": "kozane_lacquer"},
            ],
            {
                "label": "Rorri's Notched Rune-Etched Fellgang Raider Cleaver",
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
    # 4. `rrr_braggart_bearded_hatchet` — Fellgang Bearded Raider Hatchet (`L`, `kind: "axe"`, `low_turn: 0`)
    #    CRITICAL `LeftHand` rule (`arms-props-and-godot-native.md §1`):
    #      On `LeftHand`, `-Y` is THUMB-SIDE and `+Y` is PINKY-SIDE, `+Z` is KNUCKLES!
    #      * Wooden haft runs from `+0.16 m` (pinky butt) down to `-0.45 m` (thumb-side top)!
    #      * Bearded steel axe head sits at `y = -0.44 .. -0.26 m` (`-Y` thumb-side) with cutting edge facing `+Z`!
    # -------------------------------------------------------------------------------------------------------
    m_axe = gnat.NativePropMesh()
    # Curved ash-wood haft (`y = +0.160` pinky-end down through `[0, 0, 0]` grip to `y = -0.450` thumb-end!)
    haft_pts = [
        [0.0, -0.452, -0.004],
        [0.0, -0.340, -0.002],
        [0.0, -0.180,  0.004],
        [0.0,  0.000,  0.000],
        [0.0,  0.105, -0.008],
        [0.0,  0.160, -0.022],
    ]
    haft_rad = [
        (0.013, 0.019), (0.014, 0.021), (0.0135, 0.0195),
        (0.014, 0.019), (0.015, 0.020), (0.018, 0.024),
    ]
    _append_swept_tube_to_prop(m_axe, haft_pts, haft_rad, mat_slot=2, n_seg=14)

    # Crimson leather grip-wrap around `[0, 0, 0]` (`y = -0.065 .. +0.065 m`) + collar wrap below socket (`y = -0.275 .. -0.220 m`)
    _append_swept_tube_to_prop(
        m_axe,
        [[0.0, -0.065, 0.001], [0.0, 0.000, 0.000], [0.0, 0.065, -0.004]],
        [(0.0155, 0.021), (0.016, 0.0215), (0.0155, 0.021)],
        mat_slot=3, n_seg=14,
    )
    _append_swept_tube_to_prop(
        m_axe,
        [[0.0, -0.285, 0.000], [0.0, -0.225, 0.003]],
        [(0.0155, 0.022), (0.015, 0.021)],
        mat_slot=3, n_seg=12,
    )

    # Forged iron eye-socket sleeve at thumb-side top (`y = -0.445 .. -0.345 m`)
    _append_swept_tube_to_prop(
        m_axe,
        [[0.0, -0.446, -0.004], [0.0, -0.395, -0.003], [0.0, -0.345, -0.001]],
        [(0.018, 0.026), (0.019, 0.027), (0.0175, 0.025)],
        mat_slot=1, n_seg=14,
    )

    # Sweeping bearded Raider axe cheek & keen `+Z` cutting edge at `y = -0.440 .. -0.260 m`!
    # Notice how at `y = -0.440..-0.350` it bridges solidly from the socket (`z = 0.00`) out to `+Z` (`z = +0.145`),
    # and from `y = -0.350 .. -0.260` the classic Norse/Fellgang beard sweeps down toward the hand at `z = +0.085..+0.142`!
    Q_cheek = np.array([
        [[0.0, -0.440, 0.002], [0.0, -0.442, 0.055], [0.0, -0.444, 0.105], [0.0, -0.442, 0.138]],
        [[0.0, -0.395, 0.004], [0.0, -0.395, 0.058], [0.0, -0.396, 0.112], [0.0, -0.398, 0.146]],
        [[0.0, -0.350, 0.008], [0.0, -0.346, 0.062], [0.0, -0.342, 0.114], [0.0, -0.342, 0.148]],
        [[0.0, -0.320, 0.054], [0.0, -0.312, 0.082], [0.0, -0.304, 0.116], [0.0, -0.300, 0.144]],
        [[0.0, -0.278, 0.092], [0.0, -0.270, 0.108], [0.0, -0.264, 0.124], [0.0, -0.260, 0.136]],
    ], dtype=np.float64)
    _append_solid_plate_to_prop(m_axe, Q_cheek, 0.013, mat_slot=1)

    # Bright honed `+Z` cutting bevel strip along `y = -0.442 .. -0.260 m`!
    m_axe.add_blade(
        [
            (-0.442, 0.130, 0.026, 0.0050),
            (-0.398, 0.138, 0.028, 0.0052),
            (-0.342, 0.140, 0.028, 0.0052),
            (-0.300, 0.136, 0.026, 0.0048),
            (-0.260, 0.128, 0.020, 0.0034),
        ],
        mat_slot=0,
    )

    props_out.append(
        export_native_prop_1k_glb(
            "rrr_braggart_bearded_hatchet",
            m_axe,
            [
                {"color": "#d2d9e0", "metallic": 0.96, "roughness": 0.20, "relief": "watered_fluted"},
                {"color": "#7d8491", "metallic": 0.91, "roughness": 0.30, "relief": "watered_fluted"},
                {"color": "#945b34", "metallic": 0.00, "roughness": 0.54},
                {"color": "#8f2c26", "metallic": 0.00, "roughness": 0.58, "relief": "kozane_lacquer"},
            ],
            {
                "label": "Rorri's Fellgang Bearded Raider Hatchet",
                "hand": "L",
                "kind": "axe",
                "grip": "fist",
                "low_turn": 0,
                "blade": [-0.44, -0.26],
                "people": "fellgangs",
                "culture_label": "Fellgangs",
            },
        )
    )

    return props_out


# ===========================================================================================================
# 3. PART A.1: JAQAAR · TIGER TRIBE JAGUAR-PELT STALKER (`beast_riders.pc_jaqaar_tiger_tribe`, Image 9)
# ===========================================================================================================

def build_jaqaar_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "beast_riders"
    items: List[Dict[str, Any]] = []

    p_pelt = P(
        "jqr_jaguar_gold", 0.06,
        panels=[PN(0.02, 0.98, "jqr_rosette", "jqr_jaguar_spot", "jqr_jaguar_gold", 0.94)],
        fabric="fur.wolf",
    )
    p_cream_fur = P("jqr_belly_cream", 0.07, fabric="fur.short")
    p_green = P(
        "jqr_forest_green", 0.06,
        bands=[B("bottom", 0.0, 0.24, "jqr_green_geo", "jqr_ochre_weave", "jqr_forest_green", 0.90)],
        panels=[PN(0.04, 0.96, "jqr_green_geo", "jqr_ochre_weave", "jqr_forest_green", 0.88)],
        fabric="cloth.weave.twill",
    )
    p_olive = P(
        "jqr_olive_band", 0.06,
        bands=[B("bottom", 0.0, 0.28, "jqr_cloth_pat", "jqr_ochre_weave", "jqr_olive_band", 0.48)],
        fabric="cloth.cotton.coarse",
    )
    p_warpaint = P(
        "jqr_paint_charcoal", 0.04,
        panels=[PN(0.04, 0.96, "jqr_warpaint", "jqr_paint_white", "jqr_paint_charcoal", 0.92)],
        fabric="leather.buckskin",
    )
    p_leather = P("jqr_leather_dark", 0.05, fabric="leather.cuir_bouilli")
    p_boot = P("jqr_leather_mid", 0.05, fabric="leather.polished")
    p_bronze = P("jqr_bronze_ring", 0.04, fabric="metal.bronze")
    p_bone = P("jqr_bone_tooth", 0.04, fabric="armor.lamellar.horn")
    p_braid = P("jqr_braid_black", 0.06, fabric="cloth.wool.fulled")
    p_fletch = P("jqr_fletch_grey", 0.05, fabric="plumage.feathers.raptor")

    # --- 1. HEAD (`jqr_{s}_jaguar_pelt_hood`, `covers_hair=True, covers_face=False`) ---
    # Sculpted golden-spotted jaguar head-pelt cowl (`no_conform=True`, face 100% open!) + rounded feline ears +
    # jaguar snout resting atop the brow + vertical white-and-charcoal war-paint cheek stripes + dark beaded braids!
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    cowl_bowl = pf.forged_skull_bowl(f"jqr_{s}_pelt_cowl", p_pelt, f_brow=0.64, f_low=-0.12, high=1.14, ease=0.020)
    cowl_bowl.paint = dict(p_pelt)
    _tag_pbr(cowl_bowl, fur="pelt", pattern="beast-riders/tiger-sabercat-pelt")

    # Sculpted jaguar muzzle/snout & brow ridge seated directly onto `cowl_bowl` above `f_brow` (eyes 100% open!)
    snout_anchor, _ = lib.anchor_on_part(cowl_bowl, a_mid + up * (0.78 * h_sp) + fwd * 0.14, sink=0.004)
    jag_snout = blob(
        f"jqr_{s}_jag_snout",
        snout_anchor + fwd * 0.016 + up * 0.006,
        (0.044, 0.042, 0.030),
        p_pelt, n=14, rows=7, rigid_joint="Head",
    )
    jag_snout.no_conform = True
    _tag_pbr(jag_snout, fur="pelt")
    nose_anchor, _ = lib.anchor_on_part(jag_snout, snout_anchor + fwd * 0.060, sink=0.004)
    jag_nose = blob(
        f"jqr_{s}_jag_nose_tip",
        nose_anchor + fwd * 0.006,
        (0.015, 0.014, 0.012),
        p_leather, n=10, rows=5, rigid_joint="Head",
    )
    jag_nose.no_conform = True

    # Rounded feline jaguar ears (`L` & `R`) seated directly onto `cowl_bowl` + side pelt lappets & dark beaded braids!
    head_extras: List[Part] = [cowl_bowl, jag_snout, jag_nose]
    for sgn_e, tag_e in ((-1.0, "R"), (1.0, "L")):
        ear_root, _ = lib.anchor_on_part(
            cowl_bowl,
            a_mid + up * (0.98 * h_sp) + left * (sgn_e * 0.085) + fwd * 0.010,
            sink=0.005,
        )
        ear_cup = horn(
            f"jqr_{s}_jag_ear_{tag_e}",
            [ear_root, ear_root + up * 0.024 + left * (sgn_e * 0.012), ear_root + up * 0.042 + left * (sgn_e * 0.016)],
            0.024, 0.010, p_pelt, n=10, rows=5, rigid_joint="Head",
        )
        ear_cup.no_conform = True
        _tag_pbr(ear_cup, fur="pelt")
        head_extras.append(ear_cup)

        # Vertical white-and-charcoal Tiger Tribe cheek war-paint stripe (`outside-in` +12mm below eye level!)
        ck_hi = _outside_in_head_pt(a_mid + up * (0.40 * h_sp), fwd * 0.84 + left * (sgn_e * 0.46), 0.012)
        ck_lo = _outside_in_head_pt(a_mid + up * (0.20 * h_sp), fwd * 0.82 + left * (sgn_e * 0.44), 0.012)
        wp_strip = _strip(
            f"jqr_{s}_cheek_paint_{tag_e}",
            [ck_hi, 0.5 * (ck_hi + ck_lo), ck_lo],
            [0.020, 0.022, 0.018],
            fwd * 0.8 + left * (sgn_e * 0.5),
            p_warpaint, rigid_joint="Head", thick=0.0024,
        )
        head_extras.append(wp_strip)

        # Upper temple jaguar-pelt side-cowl flap + twin dark beaded braids welded onto `cowl_bowl`!
        lp_0, _ = lib.anchor_on_part(cowl_bowl, a_mid + up * (0.58 * h_sp) + left * (sgn_e * 0.11) + fwd * 0.03, sink=0.004)
        lp_1 = lp_0 - up * 0.075 + left * (sgn_e * 0.014) + fwd * 0.012
        lp_2 = lp_1 - up * 0.075 + left * (sgn_e * 0.010) + fwd * 0.016
        lappet = _strip(
            f"jqr_{s}_cowl_lappet_{tag_e}",
            [lp_0, lp_1, lp_2],
            [0.052, 0.056, 0.048],
            left * (sgn_e * 0.85) + fwd * 0.45,
            p_pelt, rigid_joint="Head", role="drape", thick=0.007,
        )
        _tag_pbr(lappet, fur="pelt")
        head_extras.append(lappet)

        for kb_i, fwd_sh in enumerate((0.020, -0.008)):
            b_p0, _ = lib.anchor_on_part(lappet, lp_0 + fwd * fwd_sh - up * 0.015, sink=0.003)
            b_p1 = b_p0 - up * 0.090 + left * (sgn_e * 0.012) + fwd * 0.018
            b_p2 = b_p1 - up * 0.085 + left * (sgn_e * 0.008) + fwd * 0.014
            br = horn(f"jqr_{s}_temple_braid_{tag_e}_{kb_i}", [b_p0, b_p1, b_p2], 0.0085, 0.0050, p_braid, n=8, rows=7, rigid_joint="Head")
            br.no_conform = True
            bead = blob(f"jqr_{s}_braid_bead_{tag_e}_{kb_i}", b_p2, (0.009, 0.009, 0.011), p_bronze if kb_i == 0 else p_bone, n=8, rows=5, rigid_joint="Head")
            bead.no_conform = True
            head_extras.extend([br, bead])

    items.append(
        _compile_hero_piece(
            cid,
            f"jqr_{s}_jaguar_pelt_hood",
            "Golden-Spotted Jaguar Head-Pelt Cowl, Cheek War-Paint & Beaded Braids",
            "head",
            head_extras,
            covers_hair=True,
            covers_face=False,
        )
    )

    # --- 2. TORSO (`jqr_{s}_jaguar_fur_coat`) ---
    # Sleeveless spotted jaguar-pelt hunting coat (`fur="pelt"`, white-bellied lower border!) + front draping spotted pelt
    # paw-lapels & long chest braids + olive woven bicep bands & forearm stripe war-paint + bone-tooth pectoral necklace +
    # wide forest-green geometric waist-sash + hip hunting-knife sheath!
    coat_body = torso_tube(f"jqr_{s}_pelt_coat", core.TOP - 0.012, core.WAIST - 0.056, ease=0.022, paint=p_pelt, n=48, rows=20)
    _tag_pbr(coat_body, fur="pelt", pattern="beast-riders/tiger-sabercat-pelt")

    # Scalloped white-bellied fur lower trim on coat hem
    coat_hem = torso_tube(f"jqr_{s}_coat_cream_hem", core.WAIST - 0.036, core.WAIST - 0.062, ease=0.025, paint=p_cream_fur, n=48, rows=4, role="band")
    coat_hem.no_conform = True
    _tag_pbr(coat_hem, fur="short")

    # Olive-green woven upper-arm bands + forearm white-and-charcoal Tiger Tribe war-paint sleeves (`ease_end=0.0068` under bracers!)
    arm_parts_j: List[Part] = []
    for side_nm in (L, R):
        aj, ej, hj = J(side_nm + "Arm"), J(side_nm + "ForeArm"), J(side_nm + "Hand")
        bicep_b = limb_tube(
            f"jqr_{s}_olive_armband_{side_nm[0]}",
            None, None, 0.015, p_olive,
            n=24, rows=7, ease_end=0.013, start_back=0.048,
            path=[aj, aj + (ej - aj) * 0.78], bvh=core.BVH_A, rmax=0.130, role="sleeve", side=side_nm[0],
        )
        fore_wp = limb_tube(
            f"jqr_{s}_forearm_paint_{side_nm[0]}",
            None, None, 0.0085, p_warpaint,
            n=22, rows=6, ease_end=0.0068,
            path=[aj + (ej - aj) * 0.76, ej, ej + (hj - ej) * 0.56], bvh=core.BVH_A, rmax=0.115, role="sleeve", side=side_nm[0],
        )
        arm_parts_j.extend([bicep_b, fore_wp])

    lib.pre_expand_trunk_for_sleeves(coat_body, arm_parts_j)

    # Woven olive-and-ochre collar yoke + 5 curved pale bone-tooth fangs on pectoral cord!
    yoke_j = lib.proud_collar_shawl(f"jqr_{s}_quill_yoke", 0.104, p_olive, [coat_body], drop=0.084, clearance=0.011)
    fy_coat = float(coat_body.P[:, :, 1].min())
    fang_parts: List[Part] = []
    for kf, xf_ang in enumerate((-0.36, -0.18, 0.0, 0.18, 0.36)):
        px_f = math.sin(xf_ang) * 0.088
        py_f = fy_coat - 0.010 + 0.010 * abs(xf_ang)
        pz_f = core.CHEST + 0.045 - 0.010 * (1.0 - abs(xf_ang))
        fg_t = horn(
            f"jqr_{s}_bone_fang_{kf}",
            [[px_f, py_f, pz_f], [px_f * 0.96, py_f - 0.008, pz_f - 0.022], [px_f * 0.92, py_f - 0.003, pz_f - 0.042]],
            0.0075, 0.0020, p_bone, n=8, rows=5,
        )
        fg_t.role = "band"
        fg_t.no_conform = True
        fang_parts.append(fg_t)

    # Wide forest-green geometric-woven waist-sash + leather belt!
    green_sash = lib.proud_waist_belt(f"jqr_{s}_green_waist_sash", core.WAIST - 0.042, core.WAIST + 0.042, p_green, [coat_body])
    belt_j = lib.proud_waist_belt(f"jqr_{s}_hunting_belt", core.WAIST - 0.022, core.WAIST + 0.014, p_leather, [coat_body, green_sash])
    fy_gs = float(green_sash.P[:, :, 1].min())

    # Twin spotted jaguar-pelt front paw-lapels & long chest braids draping down from shoulders over chest (Image 9!)
    paw_lapels: List[Part] = []
    for sgn_p, tag_p in ((-1.0, "R"), (1.0, "L")):
        p_pts = [
            [sgn_p * 0.095, fy_coat + 0.018, core.TOP - 0.026],
            [sgn_p * 0.102, fy_coat - 0.014, core.CHEST + 0.025],
            [sgn_p * 0.108, fy_gs - 0.014, core.WAIST + 0.028],
            [sgn_p * 0.112, fy_gs - 0.018, core.WAIST - 0.036],
        ]
        paw_st = _strip(f"jqr_{s}_pelt_paw_lapel_{tag_p}", p_pts, [0.056, 0.062, 0.058, 0.050], [sgn_p * 0.25, -1.0, 0.0], p_pelt, role="band", thick=0.0085)
        _tag_pbr(paw_st, fur="pelt")
        paw_pad = blob(f"jqr_{s}_paw_tip_{tag_p}", np.asarray(p_pts[-1]), (0.026, 0.014, 0.022), p_cream_fur, n=10, rows=5, role="band")
        paw_pad.no_conform = True
        _tag_pbr(paw_pad, fur="short")
        ch_braid = horn(
            f"jqr_{s}_chest_braid_{tag_p}",
            [
                [sgn_p * 0.072, fy_coat - 0.010, core.TOP - 0.030],
                [sgn_p * 0.080, fy_coat - 0.018, core.CHEST + 0.010],
                [sgn_p * 0.086, fy_gs - 0.018, core.WAIST - 0.015],
            ],
            0.0075, 0.0045, p_braid, n=8, rows=8, role="band",
        )
        ch_braid.no_conform = True
        paw_lapels.extend([paw_st, paw_pad, ch_braid])

    # Diagonal bone-hilted hip hunting-knife & studded sheath on left hip (`+X`, Image 9!)
    lx_b = float(belt_j.P[:, :, 0].max())
    sheath_j = lib.capped_tube(
        f"jqr_{s}_knife_sheath",
        [[lx_b + 0.008, -0.045, core.WAIST + 0.012], [lx_b + 0.020, -0.010, core.WAIST - 0.095]],
        0.020, 0.011, p_leather, n=10,
    )
    sheath_j.role = "band"
    sheath_j.no_conform = True
    hilt_j = lib.capped_tube(
        f"jqr_{s}_knife_hilt",
        [[lx_b + 0.002, -0.060, core.WAIST + 0.056], [lx_b + 0.008, -0.045, core.WAIST + 0.012]],
        0.013, 0.015, p_bone, n=10,
    )
    hilt_j.role = "band"
    hilt_j.no_conform = True

    torso_parts_j = [coat_body, coat_hem, *arm_parts_j, yoke_j, *fang_parts, green_sash, belt_j, *paw_lapels, sheath_j, hilt_j]
    torso_ent_j = _compile_hero_piece(
        cid,
        f"jqr_{s}_jaguar_fur_coat",
        "Spotted Jaguar-Pelt Hunting Coat, Bone-Fang Necklace, Forest-Green Sash & Knife Sheath",
        "torso",
        torso_parts_j,
    )
    items.append(torso_ent_j)

    # --- 3. GLOVES (`jqr_{s}_ringed_archer_bracers`) ---
    # Dark leather archer's forearm bracers reinforced with 3 tarnished-bronze bands!
    glv_j: List[Part] = []
    for side_nm in (L, R):
        bracer_l = sleeve(f"jqr_{s}_archer_bracer_{side_nm[0]}", side_nm, p_leather, f0=0.40, f1=0.92, ease=0.014, flare=0.003, rows=8, n=24)
        bracer_l.role = "cuff"
        bracer_l.side = side_nm[0]
        glv_j.append(bracer_l)
        for kr_i, (rf0, rf1) in enumerate(((0.46, 0.53), (0.64, 0.71), (0.81, 0.88))):
            rng_b = sleeve(f"jqr_{s}_bronze_band_{side_nm[0]}_{kr_i}", side_nm, p_bronze, f0=rf0, f1=rf1, ease=0.0175, flare=0.001, rows=3, n=24)
            rng_b.role = "cuff"
            rng_b.side = side_nm[0]
            glv_j.append(rng_b)
    items.append(
        _compile_hero_piece(
            cid,
            f"jqr_{s}_ringed_archer_bracers",
            "Dark Leather Archer Bracers Reinforced with Three Tarnished-Bronze Bands",
            "gloves",
            glv_j,
        )
    )

    # --- 4. LEGS (`jqr_{s}_jaguar_green_trousers`, `legged=True`) & 5. FEET (`jqr_{s}_jaguar_cuffed_boots`) ---
    tr_j, bt_j = lib.tucked_trousers_and_boots(
        f"jqr_{s}_jaguar_green_trousers",
        f"jqr_{s}_jaguar_cuffed_boots",
        p_green,
        p_leather,
        p_boot,
        paint_cuff=p_pelt,
        bag=0.022,
        boot_top=0.46,
    )
    # Scalloped spotted jaguar-pelt hip-skirt + diagonal forest-green geometric hanging sash-panel!
    pelt_skirt = pf.forged_pteruges_skirt(
        f"jqr_{s}_pelt_hip_skirt",
        p_pelt,
        p_green,
        metal_trim_paint=p_cream_fur,
        z_bot=core.CROTCH - 0.06,
        n_straps=10,
        with_tassets=False,
    )
    for ps_p in pelt_skirt:
        ps_p.paint = dict(p_pelt)
        _tag_pbr(ps_p, fur="pelt")

    diag_sash = _strip(
        f"jqr_{s}_green_diag_sash",
        [
            [-0.035, fy_gs - 0.014, core.WAIST - 0.020],
            [0.015, fy_gs - 0.022, core.CROTCH - 0.015],
            [0.055, fy_gs - 0.018, core.KNEE + 0.085],
            [0.072, fy_gs - 0.012, core.KNEE - 0.010],
        ],
        [0.105, 0.118, 0.126, 0.112],
        [0.18, -0.98, 0.0],
        p_green,
        role="drape",
        thick=0.0055,
    )
    items.append(
        _compile_hero_piece(
            cid,
            f"jqr_{s}_jaguar_green_trousers",
            "Scalloped Spotted Jaguar-Pelt Hip-Skirt, Diagonal Woven Sash & Forest-Green Trousers",
            "legs",
            tr_j + pelt_skirt + [diag_sash],
            legged=True,
        )
    )

    # Thick spotted jaguar-fur cuff below the knee + dark leather cross-straps on hunting boots!
    boot_cuffs_j: List[Part] = []
    for side_nm in (L, R):
        kj, fj = J(side_nm + "Leg"), J(side_nm + "Foot")
        p_cuff_hi = fj + (kj - fj) * 0.50
        p_cuff_lo = fj + (kj - fj) * 0.36
        fur_cf = limb_tube(
            f"jqr_{s}_boot_fur_cuff_{side_nm[0]}",
            None, None, 0.022, p_pelt,
            n=24, rows=5, ease_end=0.018,
            path=[p_cuff_hi, p_cuff_lo], bvh=core.BVH, role="band", side=side_nm[0],
        )
        fur_cf.no_conform = True
        _tag_pbr(fur_cf, fur="pelt")
        boot_cuffs_j.append(fur_cf)
        for ks_b, fs_b in enumerate((0.18, 0.28)):
            ps_b = fj + (kj - fj) * fs_b
            st_b = limb_tube(
                f"jqr_{s}_boot_strap_{side_nm[0]}_{ks_b}",
                None, None, 0.015, p_leather,
                n=22, rows=3, path=[ps_b + np.array([0.0, 0.0, 0.010]), ps_b - np.array([0.0, 0.0, 0.010])],
                bvh=core.BVH, role="band", side=side_nm[0],
            )
            st_b.no_conform = True
            boot_cuffs_j.append(st_b)

    items.append(
        _compile_hero_piece(
            cid,
            f"jqr_{s}_jaguar_cuffed_boots",
            "Cross-Strapped Leather Hunting Boots with Spotted Jaguar-Fur Knee Cuffs",
            "feet",
            bt_j + boot_cuffs_j,
        )
    )

    # --- 6. BACK (`jqr_{s}_pelt_quiver_tail`) ---
    # Leather arrow quiver bristling with 6 grey-fletched arrows + spotted jaguar tail hanging cleanly down the back (`Rule D_back` safe!)
    quiv_j = lib.build_quiver_or_case_back(
        f"jqr_{s}_pelt_quiver_tail",
        torso_ent_j,
        p_pelt,
        p_leather,
        p_bronze,
        fletch_paint=p_fletch,
        n_projectiles=6,
        tilt_x=-0.12,
    )
    _tag_pbr(quiv_j[0], fur="pelt")
    oc_j = quiv_j[0].P.mean(axis=(0, 1))
    jag_tail = horn(
        f"jqr_{s}_jaguar_tail",
        [
            oc_j + np.array([0.010, 0.022, -0.08]),
            oc_j + np.array([0.018, 0.048, -0.26]),
            oc_j + np.array([0.008, 0.068, -0.46]),
            oc_j + np.array([-0.018, 0.084, -0.64]),
            oc_j + np.array([-0.035, 0.095, -0.74]),
        ],
        0.024, 0.015, p_pelt, n=12, rows=12, rigid_joint="Spine2", role="drape",
    )
    jag_tail.no_conform = True
    _tag_pbr(jag_tail, fur="pelt")
    quiv_j.append(jag_tail)

    items.append(
        _compile_hero_piece(
            cid,
            f"jqr_{s}_pelt_quiver_tail",
            "Tooled Leather Quiver with Grey-Fletched Arrows & Trailing Spotted Jaguar Tail",
            "back",
            quiv_j,
        )
    )
    return items


# ===========================================================================================================
# 4. PART A.2: MATU · ISLANDER CYBORG SMUGGLER CHIEF (`islanders.npc_matu_smuggler_chief`, Image 10)
# ===========================================================================================================

def build_matu_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "islanders"
    items: List[Dict[str, Any]] = []

    p_scalp = P("mtu_scalp_dark", 0.05, fabric="leather.buckskin")
    p_ash = P("mtu_ash_white", 0.05, fabric="cloth.cotton.coarse")
    p_tusk = P("mtu_ivory_tusk", 0.04, fabric="armor.lamellar.horn")
    p_silver = P("mtu_silver_ring", 0.03, fabric="metal.paktong.brushed")
    p_plume_y = P("mtu_plume_yellow", 0.05, fabric="plumage.feathers.raptor")
    p_plume_o = P("mtu_plume_orange", 0.05, fabric="plumage.feathers.raptor")
    p_plume_w = P("mtu_ash_white", 0.05, fabric="plumage.feathers.raptor")
    p_plume_k = P("mtu_plume_black", 0.05, fabric="plumage.contour.corvid")

    p_bead_red = P(
        "mtu_bead_red", 0.04,
        bands=[B("bottom", 0.0, 0.35, "mtu_ikat_pat", "mtu_plume_yellow", "mtu_bead_red", 0.72)],
        fabric="beads.glass",
    )
    p_bead_blue = P("mtu_bead_blue", 0.04, fabric="beads.glass")
    p_bib = P(
        "mtu_fibre_mat", 0.04,
        panels=[PN(0.02, 0.98, "mtu_shell_bib", "mtu_nacre_pearl", "mtu_fibre_mat", 0.96)],
        fabric="shell.nacre",
    )
    p_pearl = P("mtu_nacre_pearl", 0.03, fabric="shell.nacre")
    p_tapa = P(
        "mtu_tapa_tan", 0.07,
        panels=[PN(0.04, 0.96, "mtu_tapa_pat", "mtu_tapa_dark", "mtu_tapa_tan", 0.42)],
        fabric="cloth.bark.tapa",
    )
    p_leather = P("mtu_tapa_dark", 0.05, fabric="leather.cuir_bouilli")
    p_gunmetal = P("mtu_cyborg_gunmetal", 0.04, fabric="metal.steel.hammered")
    p_steel = P("mtu_cyborg_steel", 0.03, fabric="metal.steel.brushed")
    p_cyb_dark = P("mtu_cyborg_dark", 0.04, fabric="metal.iron")
    p_apron = P(
        "mtu_apron_yellow", 0.06,
        panels=[PN(0.02, 0.98, "mtu_apron_stripe", "mtu_apron_crimson", "mtu_apron_yellow", 0.94)],
        fabric="cloth.slops.abaca_stripe",
    )
    p_thigh_paint = P(
        "mtu_skin_umbrian", 0.05,
        panels=[PN(0.04, 0.96, "mtu_ash_thigh", "mtu_ash_white", "mtu_skin_umbrian", 0.94)],
        fabric="leather.buckskin",
    )

    _tag_pbr_cyb = {"metallic": 0.90, "roughness": 0.26}
    _tag_pbr_tusk = {"metallic": 0.00, "roughness": 0.36}

    # --- 1. HEAD (`mtu_{s}_tusk_feather_crest`, `covers_hair=True, covers_face=False`) ---
    # Shaved/braided scalp + white skull-and-brow war-paint + tall multi-colored tropical feather war-crest +
    # twin large curved pale ivory boar-tusks (`>= 20mm` outside-in clearance!) + silver septum nose-ring!
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    scalp_m = pf.forged_skull_bowl(f"mtu_{s}_braided_scalp", p_scalp, f_brow=0.68, f_low=-0.04, high=1.08, ease=0.009)
    scalp_m.paint = dict(p_scalp)

    # Bold white ash forehead war-paint band + crimson-and-black woven crest headband (`f = 0.64..0.82`)
    ash_brow = crown_band(f"mtu_{s}_ash_brow_paint", p_ash, f0=0.60, f1=0.74, ease=0.015, flare=0.002, rows=4, n=36)
    ash_brow.no_conform = True
    crest_band = crown_band(f"mtu_{s}_crest_cord", p_bead_red, f0=0.75, f1=0.86, ease=0.018, flare=0.004, rows=4, n=36)
    crest_band.no_conform = True

    head_m: List[Part] = [scalp_m, ash_brow, crest_band]

    # Tall multi-colored tropical feather war-crest seated directly onto `scalp_m` / `crest_band`!
    crown_top, _ = lib.anchor_on_part(scalp_m, a_mid + up * (1.02 * h_sp) + fwd * 0.02, sink=0.004)
    plume_defs = [
        ("yellow_main", p_plume_y, [0.00, 0.00, 0.00], [0.02, -0.02, 0.14], [0.12, 0.03, 0.27], [0.22, 0.06, 0.24], [0.022, 0.056, 0.064, 0.018]),
        ("white_tall",  p_plume_w, [-0.01, 0.01, 0.00], [-0.05, 0.03, 0.12], [-0.11, 0.06, 0.24], [-0.15, 0.08, 0.27], [0.018, 0.046, 0.050, 0.014]),
        ("orange_arc",  p_plume_o, [0.02, 0.00, -0.005], [0.09, 0.01, 0.09], [0.18, 0.03, 0.13], [0.25, 0.05, 0.07], [0.018, 0.048, 0.052, 0.014]),
        ("black_l1",    p_plume_k, [0.03, 0.01, -0.008], [0.11, 0.04, 0.03], [0.18, 0.07, -0.03], [0.22, 0.09, -0.10], [0.016, 0.036, 0.038, 0.012]),
        ("black_r1",    p_plume_k, [-0.03, 0.01, -0.008], [-0.10, 0.04, 0.04], [-0.17, 0.07, -0.01], [-0.21, 0.09, -0.08], [0.016, 0.036, 0.038, 0.012]),
        ("black_r2",    p_plume_k, [-0.02, 0.015, -0.005], [-0.08, 0.05, 0.09], [-0.14, 0.08, 0.11], [-0.18, 0.10, 0.08], [0.016, 0.038, 0.036, 0.012]),
    ]
    for p_nm, p_mat, d0, d1, d2, d3, w_arr in plume_defs:
        p_root_pl, _ = lib.anchor_on_part(scalp_m, crown_top + left * d0[0] + bk * d0[1] + up * d0[2], sink=0.003)
        pts_pl = [
            p_root_pl,
            crown_top + left * d1[0] + bk * d1[1] + up * d1[2],
            crown_top + left * d2[0] + bk * d2[1] + up * d2[2],
            crown_top + left * d3[0] + bk * d3[1] + up * d3[2],
        ]
        head_m.append(_strip(f"mtu_{s}_plume_{p_nm}", pts_pl, w_arr, fwd, p_mat, rigid_joint="Head", role="band", thick=0.0036))

    # Temple-to-jaw dark leather tusk-harness + twin large curved pale ivory boar-tusks (`no_conform=True`, >= 22mm face clearance!)
    for sgn_t, tag_t in ((-1.0, "R"), (1.0, "L")):
        st_top, _ = lib.anchor_on_part(crest_band, a_mid + up * (0.72 * h_sp) + left * (sgn_t * 0.11), sink=0.003)
        st_mid = _outside_in_head_pt(a_mid + up * (0.42 * h_sp), left * (sgn_t * 0.90) + fwd * 0.35, 0.022)
        tk_0 = _outside_in_head_pt(a_mid + up * (0.16 * h_sp), fwd * 0.78 + left * (sgn_t * 0.62), 0.022)
        jaw_strap = _strip(
            f"mtu_{s}_tusk_strap_{tag_t}",
            [st_top, st_mid, tk_0],
            [0.016, 0.018, 0.022],
            left * (sgn_t * 0.8) + fwd * 0.5,
            p_leather, rigid_joint="Head", thick=0.004,
        )
        head_m.append(jaw_strap)
        tk_1 = tk_0 + left * (sgn_t * 0.046) + fwd * 0.024 + up * 0.016
        tk_2 = tk_1 + left * (sgn_t * 0.028) + up * 0.048 - fwd * 0.006
        tk_3 = tk_2 - left * (sgn_t * 0.012) + up * 0.042 - fwd * 0.014
        boar_t = horn(f"mtu_{s}_boar_tusk_{tag_t}", [tk_0, tk_1, tk_2, tk_3], 0.0135, 0.0028, p_tusk, n=10, rows=9, rigid_joint="Head")
        boar_t.no_conform = True
        _tag_pbr(boar_t, **_tag_pbr_tusk)
        head_m.append(boar_t)

    # Silver septum nose-ring anchored cleanly under nasal septum!
    sep_pt = _outside_in_head_pt(a_mid + up * (0.31 * h_sp), fwd, 0.012)
    septum = rosette(
        f"mtu_{s}_septum_ring",
        sep_pt - up * 0.010,
        fwd, left,
        0.014, p_silver, n=14, thick=0.0045, rigid_joint="Head",
    )
    septum.no_conform = True
    head_m.append(septum)

    items.append(
        _compile_hero_piece(
            cid,
            f"mtu_{s}_tusk_feather_crest",
            "Tropical Feather War-Crest, Twin Curved Ivory Boar-Tusks & Silver Septum Ring",
            "head",
            head_m,
            covers_hair=True,
            covers_face=False,
        )
    )

    # --- 2. TORSO (`mtu_{s}_shell_bib_cyborg_shoulder`, `open_torso=True`!) ---
    # Exposed reddish-umbrian torso (`open_torso=True`), ragged tan tapa shoulder-vest, red-and-gold trade-bead collar &
    # blue bead strand, rectangular shimmering mother-of-pearl shell-disc chest-bib, AND Right-Shoulder (`RightArm`)
    # articulated gunmetal cybernetic deltoid armor housing studded with 3 curved ivory tusks!
    t_parts_m: List[Part] = []
    bare_m = lib.bare_trunk_surface_pts()

    if s == "f":
        f_band = torso_tube(f"mtu_{s}_tapa_chest_wrap", core.CHEST + 0.042, core.CHEST - 0.052, ease=0.012, paint=p_tapa, n=44, rows=6)
        t_parts_m.append(f_band)

    # Ragged tan tapa-hide shoulder yoke & trade-bead collar
    tapa_yoke = lib.proud_collar_shawl(f"mtu_{s}_tapa_shoulder_vest", 0.118, p_tapa, t_parts_m or None, drop=0.098, clearance=0.012)
    bead_col = lib.proud_collar_shawl(f"mtu_{s}_red_gold_bead_collar", 0.072, p_bead_red, [tapa_yoke], drop=0.056, clearance=0.018)
    t_parts_m.extend([tapa_yoke, bead_col])

    # Rectangular shimmering mother-of-pearl shell-disc chest-bib (`x = -0.068..+0.068`, `z = TOP - 0.065 .. WAIST + 0.035`)!
    R_bb, C_bb = 11, 9
    Q_bb = np.zeros((R_bb, C_bb, 3), dtype=np.float64)
    for ri in range(R_bb):
        vf = ri / float(R_bb - 1)
        zz = (core.TOP - 0.062) * (1.0 - vf) + (core.WAIST + 0.032) * vf
        for cj in range(C_bb):
            uf = (cj / float(C_bb - 1)) * 2.0 - 1.0
            xx = uf * 0.068
            near_sk = bare_m[(np.abs(bare_m[:, 0] - xx) <= 0.026) & (np.abs(bare_m[:, 2] - zz) <= 0.026) & (bare_m[:, 1] < 0.0)]
            fy_sk = float(near_sk[:, 1].min()) if len(near_sk) else -0.125
            if s == "f":
                # Bridge smoothly across female sternum valley (`garments-and-armor.md §2.6`)!
                near_band = bare_m[(np.abs(bare_m[:, 0]) <= 0.095) & (np.abs(bare_m[:, 2] - zz) <= 0.024) & (bare_m[:, 1] < 0.0)]
                if len(near_band):
                    fy_sk = min(fy_sk, float(near_band[:, 1].min()) + 0.004 * abs(uf))
            Q_bb[ri, cj] = [xx, fy_sk - 0.015, zz]
    shell_bib = _solidify_keep_fabric(
        f"mtu_{s}_mother_of_pearl_bib",
        Q_bb,
        p_bib,
        ref_origin=np.array([0.0, 0.0, core.CHEST]),
        thick=0.0052,
        rim_lip=0.0020,
        role="band",
    )
    t_parts_m.append(shell_bib)

    # 3D embossed iridescent nacre pearl discs + asymmetric blue trade-bead strand over right chest!
    for r_d in (1, 3, 5):
        for c_d in (1, 3, 5, 7):
            p_disc = Q_bb[r_d, c_d].copy()
            d_pt = rosette(f"mtu_{s}_pearl_disc_{r_d}_{c_d}", p_disc + np.array([0.0, -0.004, 0.0]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.011, p_pearl, n=10, thick=0.004, role="band")
            d_pt.no_conform = True
            t_parts_m.append(d_pt)

    blue_strand = horn(
        f"mtu_{s}_blue_bead_strand",
        [
            [-0.072, Q_bb[0, 1, 1] - 0.008, core.TOP - 0.048],
            [-0.082, Q_bb[3, 0, 1] - 0.010, core.CHEST + 0.015],
            [-0.048, Q_bb[4, 2, 1] - 0.012, core.CHEST - 0.015],
            [0.025, Q_bb[2, 5, 1] - 0.010, core.CHEST + 0.032],
        ],
        0.0075, 0.0075, p_bead_blue, n=8, rows=9, role="band",
    )
    blue_strand.no_conform = True
    t_parts_m.append(blue_strand)

    # RIGHT SHOULDER / UPPER-ARM (`RightArm`, `-X`): Articulated gunmetal cybernetic deltoid armor housing + 3 curved ivory tusks!
    cyb_pauldron = pf.forged_pauldrons(
        f"mtu_{s}_cyborg_deltoid",
        p_gunmetal,
        trim_paint=p_steel,
        sides=("Right",),
        lames=4,
        haute_piece=True,
        ease=0.028,
        dr=0.013,
    )
    _tag_pbr(cyb_pauldron, **_tag_pbr_cyb)
    t_parts_m.extend(cyb_pauldron)

    aj_r, ej_r = J("RightArm"), J("RightForeArm")
    cyb_bicep = limb_tube(
        f"mtu_{s}_cyborg_bicep_R",
        None, None, 0.018, p_gunmetal,
        n=22, rows=7, ease_end=0.014, start_back=0.035,
        path=[aj_r, aj_r + (ej_r - aj_r) * 0.82], bvh=core.BVH_A, rmax=0.135, role="sleeve", side="R",
    )
    _tag_pbr(cyb_bicep, **_tag_pbr_cyb)
    t_parts_m.append(cyb_bicep)

    # 3 prominent curved pale ivory tusks jutting from the Right cybernetic shoulder & deltoid housing (Image 10!)
    sh_tusk_specs = [
        (aj_r + np.array([0.012, -0.024, 0.055]), np.array([-0.015, -0.020, 0.078]), 0.015),
        (aj_r + np.array([-0.048, -0.018, 0.018]), np.array([-0.088, -0.022, 0.048]), 0.014),
        (aj_r + np.array([-0.062, 0.006, -0.038]), np.array([-0.095, -0.012, 0.024]), 0.013),
    ]
    for kt_s, (p_r0, d_tip, r_tk) in enumerate(sh_tusk_specs):
        p_r1 = p_r0 + 0.55 * d_tip + np.array([-0.012, 0.0, -0.010])
        p_r2 = p_r0 + d_tip
        ctk = horn(f"mtu_{s}_cyb_sh_tusk_{kt_s}", [p_r0, p_r1, p_r2], r_tk, 0.003, p_tusk, n=10, rows=7, rigid_joint="RightArm", side="R")
        ctk.no_conform = True
        _tag_pbr(ctk, **_tag_pbr_tusk)
        t_parts_m.append(ctk)

    torso_ent_m = _compile_hero_piece(
        cid,
        f"mtu_{s}_shell_bib_cyborg_shoulder",
        "Mother-of-Pearl Shell-Disc Bib, Trade-Bead Collar & Tusked Cybernetic Right Shoulder",
        "torso",
        t_parts_m,
        open_torso=True,
    )
    items.append(torso_ent_m)

    # --- 3. GLOVES (`mtu_{s}_cyborg_right_arm`) ---
    # Asymmetric Islander-cyborg signature piece:
    #   * Right Arm (`R`): Full articulated dark-gunmetal & steel cybernetic forearm, elbow pistons, wrist-ring &
    #     5-fingered mechanical hand (named `mechdigit` WITHOUT `_finger_` so Left bare hand stays 100% visible!),
    #     lashed with crimson cord and studded with curved pale ivory tusks!
    #   * Left Arm (`L`): Dark woven Islander bicep-band & white ash forearm war-paint cuff!
    glv_m: List[Part] = []
    hj_r = J("RightHand")
    u_fa_r = hj_r - ej_r
    u_fa_r_n = u_fa_r / max(float(np.linalg.norm(u_fa_r)), 1e-8)
    e1_r, e2_r = frame(u_fa_r_n)

    # Gunmetal cybernetic forearm cannon + steel elbow couter + hydraulic pistons + heavy wrist-ring!
    cyb_fore = sleeve(f"mtu_{s}_cyb_forearm_R", R, p_gunmetal, f0=0.02, f1=0.96, ease=0.016, flare=0.004, rows=10, n=24)
    cyb_fore.role = "cuff"
    cyb_fore.side = "R"
    _tag_pbr(cyb_fore, **_tag_pbr_cyb)
    glv_m.append(cyb_fore)

    cyb_wrist = sleeve(f"mtu_{s}_cyb_wrist_ring_R", R, p_steel, f0=0.84, f1=0.98, ease=0.021, flare=0.003, rows=4, n=24)
    cyb_wrist.role = "cuff"
    cyb_wrist.side = "R"
    _tag_pbr(cyb_wrist, **_tag_pbr_cyb)
    glv_m.append(cyb_wrist)

    #Crimson lashing cord + hydraulic piston struts along RightForeArm
    crim_lash = sleeve(f"mtu_{s}_cyb_crimson_cord_R", R, p_bead_red, f0=0.44, f1=0.52, ease=0.019, flare=0.001, rows=3, n=22)
    crim_lash.role = "cuff"
    crim_lash.side = "R"
    glv_m.append(crim_lash)

    for kp_i, ang_p in enumerate((0.4, 2.6)):
        d_rad = e1_r * math.cos(ang_p) + e2_r * math.sin(ang_p)
        pist = lib.capped_tube(
            f"mtu_{s}_cyb_piston_R_{kp_i}",
            [ej_r + u_fa_r * 0.10 + d_rad * 0.044, ej_r + u_fa_r * 0.62 + d_rad * 0.038],
            0.0075, 0.0065, p_steel, n=8, rigid_joint="RightForeArm",
        )
        pist.no_conform = True
        pist.side = "R"
        _tag_pbr(pist, **_tag_pbr_cyb)
        glv_m.append(pist)

    # Articulated gunmetal mechanical palm housing + 5 mechanical digits on `RightHand` (`mechdigit` avoids hiding Left bare hand!)
    hand_tip_r = J("RightHandMiddle1")
    mech_palm = limb_tube(
        f"mtu_{s}_cyb_palm_R",
        None, None, 0.0085, p_cyb_dark,
        n=20, rows=5, ease_end=0.0075,
        path=[hj_r - u_fa_r_n * 0.012, hand_tip_r + (hand_tip_r - hj_r) * 0.10],
        bvh=core.BVH_A, rmax=0.085, role="cuff", side="R",
    )
    _tag_pbr(mech_palm, **_tag_pbr_cyb)
    glv_m.append(mech_palm)

    for d_nm in ("Thumb", "Index", "Middle", "Ring", "Pinky"):
        j1 = J(f"RightHand{d_nm}1")
        j2 = J(f"RightHand{d_nm}2")
        j3 = J(f"RightHand{d_nm}3")
        j_end = j3 + (j3 - j2) * 0.88
        dig = horn(
            f"mtu_{s}_mechdigit_R_{d_nm}",
            [j1, j2, j3, j_end],
            0.0115 if d_nm == "Thumb" else 0.0102,
            0.0072,
            p_steel, n=10, rows=7, side="R",
        )
        dig.no_conform = True
        _tag_pbr(dig, **_tag_pbr_cyb)
        glv_m.append(dig)

    # Curved pale ivory tusks/spikes jutting from Right cybernetic forearm & wrist-ring (`metallic=0.0`, Image 10!)
    fa_tusks = [
        (ej_r + u_fa_r * 0.24 - np.array([0.042, 0.010, 0.0]), np.array([-0.068, -0.018, 0.058]), 0.013, "RightForeArm"),
        (ej_r + u_fa_r * 0.52 - np.array([0.038, 0.012, 0.0]), np.array([-0.056, -0.016, 0.038]), 0.011, "RightForeArm"),
        (ej_r + u_fa_r * 0.90 - np.array([0.034, 0.005, 0.0]), np.array([-0.052, -0.008, 0.014]), 0.0095, "RightForeArm"),
        (ej_r + u_fa_r * 0.90 + np.array([0.028, -0.012, 0.0]), np.array([0.044, -0.010, 0.012]), 0.0085, "RightForeArm"),
    ]
    for kt_f, (pr0, d_f, r_f, rj_f) in enumerate(fa_tusks):
        ftk = horn(
            f"mtu_{s}_cyb_fa_tusk_{kt_f}",
            [pr0, pr0 + 0.55 * d_f, pr0 + d_f],
            r_f, 0.0025, p_tusk, n=9, rows=6, rigid_joint=rj_f, side="R",
        )
        ftk.no_conform = True
        _tag_pbr(ftk, **_tag_pbr_tusk)
        glv_m.append(ftk)

    # Left Arm (`L`): Dark ribbed Islander bicep-band + white volcanic-ash forearm war-paint cuff!
    aj_l, ej_l = J("LeftArm"), J("LeftForeArm")
    l_bicep = limb_tube(
        f"mtu_{s}_left_bicep_band",
        None, None, 0.013, p_leather,
        n=22, rows=4, ease_end=0.012,
        path=[aj_l + (ej_l - aj_l) * 0.36, aj_l + (ej_l - aj_l) * 0.60],
        bvh=core.BVH_A, rmax=0.115, role="cuff", side="L",
    )
    l_ash = sleeve(f"mtu_{s}_left_ash_paint", L, p_thigh_paint, f0=0.42, f1=0.88, ease=0.0055, flare=0.001, rows=6, n=22)
    l_ash.role = "cuff"
    l_ash.side = "L"
    glv_m.extend([l_bicep, l_ash])

    items.append(
        _compile_hero_piece(
            cid,
            f"mtu_{s}_cyborg_right_arm",
            "Tusked Gunmetal Cybernetic Right Arm & Left Islander Bicep-Band + Ash War-Paint",
            "gloves",
            glv_m,
        )
    )

    # --- 4. LEGS (`mtu_{s}_woven_apron_tattered_hide`, `legged=False`) ---
    # Vibrant yellow-and-crimson striped woven Islander loin-apron & studded leather hip-belt with curved pale ivory
    # signal-horns at left hip + long tattered tan hide hip-streamers + white geometric thigh war-paint bands!
    hip_belt_m = lib.proud_waist_belt(f"mtu_{s}_studded_hip_belt", core.WAIST - 0.042, core.WAIST + 0.016, p_leather)
    fy_mb = float(hip_belt_m.P[:, :, 1].min())

    # Vibrant yellow-and-crimson striped front Islander loin-apron
    R_ap, C_ap = 10, 9
    Q_ap = np.zeros((R_ap, C_ap, 3), dtype=np.float64)
    for ri in range(R_ap):
        vf = ri / float(R_ap - 1)
        for cj in range(C_ap):
            uf = (cj / float(C_ap - 1)) * 2.0 - 1.0
            jag = -0.018 * abs(math.sin(cj * 2.1)) * (vf ** 2.0)
            zz = (core.WAIST + 0.008) * (1.0 - vf) + (core.CROTCH - 0.065 + jag) * vf
            xx = uf * (0.098 + 0.010 * vf) - 0.016
            Q_ap[ri, cj] = [xx, fy_mb - 0.010 - 0.012 * vf, zz]
    apron_m = _solidify_keep_fabric(
        f"mtu_{s}_yellow_crimson_apron",
        Q_ap,
        p_apron,
        ref_origin=np.array([0.0, 0.0, core.CROTCH]),
        thick=0.0044,
        rim_lip=0.0018,
        role="drape",
    )

    # Modest dark inner loincloth breech so `legged=False` hides pelvic underwear cleanly without enclosing thighs!
    breech_m = torso_tube(f"mtu_{s}_inner_breech", core.WAIST - 0.018, core.CROTCH - 0.015, ease=0.016, paint=p_leather, n=44, rows=6)

    # Long tattered tan tapa-hide hip-streamers draping down both outer flanks past knees (Image 10!)
    streamers_m: List[Part] = []
    for sgn_st, tag_st in ((-1.0, "R"), (1.0, "L")):
        for ks_i, (y_off, z_end, w_mid) in enumerate(((-0.035, core.KNEE - 0.075, 0.088), (0.045, core.KNEE - 0.035, 0.076))):
            st_pts = [
                [sgn_st * 0.145, y_off, core.WAIST - 0.020],
                [sgn_st * 0.172, y_off - 0.008, core.CROTCH - 0.035],
                [sgn_st * 0.195, y_off - 0.014, core.KNEE + 0.085],
                [sgn_st * 0.212, y_off - 0.018, z_end],
            ]
            streamers_m.append(
                _strip(f"mtu_{s}_tapa_streamer_{tag_st}_{ks_i}", st_pts, [0.062, w_mid, w_mid * 0.92, 0.048], [sgn_st * 0.92, -0.35, 0.0], p_tapa, role="drape", thick=0.0045)
            )

    # Curved pale ivory signal-horn & secondary tusk slung at left hip (`+X`, Image 10!)
    lx_m = float(hip_belt_m.P[:, :, 0].max())
    sig_horn = horn(
        f"mtu_{s}_ivory_signal_horn",
        [
            [lx_m - 0.005, -0.055, core.WAIST + 0.025],
            [lx_m + 0.026, -0.025, core.WAIST - 0.068],
            [lx_m + 0.072, 0.008, core.CROTCH - 0.048],
            [lx_m + 0.125, 0.025, core.CROTCH - 0.032],
        ],
        0.026, 0.005, p_tusk, n=12, rows=10, role="band",
    )
    sig_horn.no_conform = True
    _tag_pbr(sig_horn, **_tag_pbr_tusk)

    # White geometric Islander war-paint wraps around upper/mid thighs (`legged=False` keeps calves & knees bare!)
    thigh_paints_m: List[Part] = []
    for side_nm in (L, R):
        uj, kj = J(side_nm + "UpLeg"), J(side_nm + "Leg")
        tp_band = limb_tube(
            f"mtu_{s}_thigh_warpaint_{side_nm[0]}",
            None, None, 0.0055, p_thigh_paint,
            n=24, rows=6, ease_end=0.0050,
            path=[uj + (kj - uj) * 0.28, uj + (kj - uj) * 0.78],
            bvh=core.BVH, role="band", side=side_nm[0],
        )
        tp_band.no_conform = True
        thigh_paints_m.append(tp_band)

    items.append(
        _compile_hero_piece(
            cid,
            f"mtu_{s}_woven_apron_tattered_hide",
            "Yellow-Crimson Woven Islander Loin-Apron, Ivory Signal-Horn, Tattered Tapa Streamers & Thigh War-Paint",
            "legs",
            [breech_m, hip_belt_m, apron_m, *streamers_m, sig_horn, *thigh_paints_m],
            legged=False,
        )
    )

    # --- 5. FEET (`mtu_{s}_barefoot_anklets`, `open_feet=True`) ---
    # Minimal braided cord & nacre-shell ankle-bands leaving bare Islander feet exposed (`open_feet=True`, zero `_foot_` names!)
    ft_m: List[Part] = []
    for side_nm, sx_f in ((L, 1.0), (R, -1.0)):
        fj, kj = J(side_nm + "Foot"), J(side_nm + "Leg")
        p_a0 = fj + (kj - fj) * 0.13
        p_a1 = fj + (kj - fj) * 0.24
        ank = limb_tube(
            f"mtu_{s}_shell_anklet_{side_nm[0]}",
            None, None, 0.0095, p_leather,
            n=20, rows=4, ease_end=0.0095,
            path=[p_a1, p_a0], bvh=core.BVH, role="band", side=side_nm[0],
        )
        ank.no_conform = True
        ft_m.append(ank)
        sh_b = rosette(
            f"mtu_{s}_anklet_shell_{side_nm[0]}",
            0.5 * (p_a0 + p_a1) + np.array([sx_f * 0.046, -0.015, 0.0]),
            np.array([sx_f, -0.3, 0.0]), np.array([0.0, 0.0, 1.0]),
            0.009, p_pearl, n=10, thick=0.004, role="band",
        )
        sh_b.no_conform = True
        ft_m.append(sh_b)

    items.append(
        _compile_hero_piece(
            cid,
            f"mtu_{s}_barefoot_anklets",
            "Braided Fibre & Mother-of-Pearl Shell Anklets (Bare Islander Feet)",
            "feet",
            ft_m,
            open_feet=True,
        )
    )

    # --- 6. BACK (`mtu_{s}_slung_smuggler_bow`) ---
    # Long red-banded smuggler's bow & woven arrow quiver slung diagonally across the back (`Rule D_back` safe, Image 10!)
    quiv_m = lib.build_quiver_or_case_back(
        f"mtu_{s}_slung_smuggler_bow",
        torso_ent_m,
        p_tapa,
        p_tapa,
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
        )
    )
    return items


# ===========================================================================================================
# 5. PART A.3: RORRI THE BRAGGART · FELLGANG RAIDER CHAMPION (`fellgangs.pc_rorri_the_braggart`, Image 11)
# ===========================================================================================================

def build_rorri_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "fellgangs"
    items: List[Dict[str, Any]] = []

    p_mane = P("rrr_mane_white", 0.06, fabric="fur.wolf")
    p_mask_red = P("rrr_crimson_mask", 0.05, fabric="leather.buckskin")
    p_rune_chest = P(
        "rrr_skin_pale", 0.03,
        panels=[PN(0.02, 0.98, "rrr_rune_brand", "rrr_rune_black", "rrr_skin_pale", 0.98)],
        fabric="leather.buckskin",
    )
    p_baldric = P("rrr_baldric_ochre", 0.05, fabric="leather.cuir_bouilli")
    p_belt_yel = P("rrr_belt_yellow", 0.05, fabric="leather.polished")
    p_corset = P(
        "rrr_corset_slate", 0.06,
        panels=[PN(0.04, 0.96, "rrr_daub_pat", "rrr_skirt_slate", "rrr_corset_slate", 0.28)],
        fabric="leather.cuir_bouilli",
    )
    p_skirt_slate = P("rrr_skirt_slate", 0.07, fabric="cloth.wool.fulled")
    p_fur = P("rrr_shaggy_fur", 0.08, fabric="fur.wolf")
    p_pouch = P("rrr_pouch_brown", 0.05, fabric="leather.foundry.pigskin")
    p_wrap_red = P("rrr_crimson_wrap", 0.06, fabric="leather.buckskin")
    p_kilt_red = P(
        "rrr_crimson_kilt", 0.06,
        panels=[PN(0.04, 0.96, "rrr_plaid_pat", "rrr_crimson_wrap", "rrr_crimson_kilt", 0.22)],
        fabric="leather.cuir_bouilli",
    )
    p_linen = P("rrr_linen_white", 0.06, fabric="cloth.cotton.coarse")
    p_spike = P("rrr_spike_steel", 0.03, fabric="metal.steel.brushed")
    p_iron = P("rrr_iron_dark", 0.04, fabric="metal.iron")

    # --- 1. HEAD (`rrr_{s}_warband_white_mane`, `covers_hair=True, covers_face=False`) ---
    # Sculpted wild jagged white-blonde Fellgang mane (`#ebe6da`) + sharp V-bangs + long spiky back-locks +
    # horizontal crimson-red war-paint mask band across eyes/nose bridge (`outside-in` +18mm with open eye cutouts!)
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    mane_cap = pf.forged_skull_bowl(f"rrr_{s}_white_mane_cap", p_mane, f_brow=0.66, f_low=-0.14, high=1.14, ease=0.019)
    mane_cap.paint = dict(p_mane)

    head_r: List[Part] = [mane_cap]

    # Sharp V-parted white-blonde front bangs + jagged back-locks anchored onto `mane_cap`!
    for sgn_b, tag_b in ((-1.0, "R"), (1.0, "L")):
        b0, _ = lib.anchor_on_part(mane_cap, a_mid + up * (0.78 * h_sp) + fwd * 0.12 + left * (sgn_b * 0.03), sink=0.004)
        b1 = _outside_in_head_pt(a_mid + up * (0.56 * h_sp), fwd * 0.72 + left * (sgn_b * 0.62), 0.020)
        b2 = b1 - up * 0.088 + left * (sgn_b * 0.028) + fwd * 0.010
        head_r.append(_strip(f"rrr_{s}_front_bang_{tag_b}", [b0, b1, b2], [0.044, 0.048, 0.012], left * (sgn_b * 0.6) + fwd * 0.7, p_mane, rigid_joint="Head", thick=0.008))

    # Wild jagged layered spiky white-blonde back-locks cascading past the shoulders (Image 11!)
    lock_angles = (-0.68, -0.40, -0.14, 0.14, 0.40, 0.68, 0.92)
    for kl, an_l in enumerate(lock_angles):
        d_lk = bk * math.cos(an_l) + left * math.sin(an_l)
        p_l0, _ = lib.anchor_on_part(mane_cap, a_mid + up * (0.44 * h_sp) + d_lk * 0.13, sink=0.004)
        len_lk = 0.24 + 0.05 * (1.0 - abs(an_l) * 0.5)
        flare_y = 0.065 + 0.025 * (kl % 2)
        p_l1 = p_l0 - up * (0.42 * len_lk) + d_lk * (0.45 * flare_y) + left * (0.025 * (1.0 if an_l >= 0 else -1.0))
        p_l2 = p_l0 - up * len_lk + d_lk * flare_y + left * (0.055 * (1.0 if an_l >= 0 else -1.0))
        head_r.append(_strip(f"rrr_{s}_mane_spike_{kl}", [p_l0, p_l1, p_l2], [0.058, 0.052, 0.010], d_lk, p_mane, rigid_joint="Head", role="drape", thick=0.009))

    # Bold horizontal crimson-red war-paint mask band (`outside-in` +18mm, welded via nose-bridge to `mane_cap`!)
    angs_mk = np.linspace(-0.56, 0.56, 15)
    for bar_nm, f_hi_m, f_lo_m in (("brow_bar", 0.65, 0.51), ("cheek_bar", 0.38, 0.29)):
        Q_mk = np.zeros((3, len(angs_mk), 3), dtype=np.float64)
        for ri_m, vf_m in enumerate((0.0, 0.5, 1.0)):
            f_m = f_hi_m * (1.0 - vf_m) + f_lo_m * vf_m
            c_ax = a_mid + up * (f_m * h_sp)
            for cj_m, an_m in enumerate(angs_mk):
                Q_mk[ri_m, cj_m] = _outside_in_head_pt(c_ax, fwd * math.cos(an_m) + left * math.sin(an_m), 0.018)
        head_r.append(_solidify_keep_fabric(f"rrr_{s}_crimson_{bar_nm}", Q_mk, p_mask_red, ref_origin=a_mid + up * (0.45 * h_sp), thick=0.0028, rim_lip=0.0008, rigid_joint="Head"))

    # Central crimson nose-bridge connecting brow-bar to cheek-bar between the eyes!
    nb_0 = _outside_in_head_pt(a_mid + up * (0.56 * h_sp), fwd, 0.018)
    nb_1 = _outside_in_head_pt(a_mid + up * (0.44 * h_sp), fwd, 0.018)
    nb_2 = _outside_in_head_pt(a_mid + up * (0.33 * h_sp), fwd, 0.018)
    head_r.append(_strip(f"rrr_{s}_crimson_nose_bridge", [nb_0, nb_1, nb_2], [0.026, 0.022, 0.028], fwd, p_mask_red, rigid_joint="Head", thick=0.0028))

    items.append(
        _compile_hero_piece(
            cid,
            f"rrr_{s}_warband_white_mane",
            "Jagged White-Blonde Fellgang Mane & Crimson Eye-Band War-Paint",
            "head",
            head_r,
            covers_hair=True,
            covers_face=False,
        )
    )

    # --- 2. TORSO (`rrr_{s}_baldric_rune_chest`, `open_torso=True`!) ---
    # Bare pale muscular chest (`open_torso=True`), black Fellgang rune-brand emblem on right pec (`-X`),
    # wide tan-ochre diagonal leather chest-baldric with twin heavy rectangular iron buckles, AND high jagged
    # dark-slate leather waist-corset trimmed top & bottom with shaggy tan fur + double yellow-ochre buckled belt & hip-pouches!
    t_parts_r: List[Part] = []
    bare_r = lib.bare_trunk_surface_pts()

    if s == "f":
        f_wrap_r = torso_tube(f"rrr_{s}_slate_chest_band", core.CHEST + 0.040, core.CHEST - 0.050, ease=0.012, paint=p_corset, n=44, rows=6)
        t_parts_r.append(f_wrap_r)
    else:
        # Flush black Fellgang rune-brand patch contoured closely (`+3.5mm`) onto right pectoral (`x = -0.095..-0.025`, Image 11!)
        Q_rn = np.zeros((5, 5, 3), dtype=np.float64)
        for ri_n in range(5):
            zz_n = (core.CHEST + 0.058) - 0.018 * ri_n
            for cj_n in range(5):
                xx_n = -0.098 + 0.018 * cj_n
                near_p = bare_r[(np.abs(bare_r[:, 0] - xx_n) <= 0.020) & (np.abs(bare_r[:, 2] - zz_n) <= 0.020) & (bare_r[:, 1] < 0.0)]
                fy_p = float(near_p[:, 1].min()) if len(near_p) else -0.130
                Q_rn[ri_n, cj_n] = [xx_n, fy_p - 0.0038, zz_n]
        rune_patch = Part(f"rrr_{s}_pec_rune_brand", Q_rn, False, ["body"] * 5, p_rune_chest, role="band")
        rune_patch.no_conform = True
        t_parts_r.append(rune_patch)

    # High jagged dark-slate leather waist-corset (`WAIST + 0.072 .. WAIST - 0.055`) + shaggy tan fur top & bottom rims!
    corset_r = lib.proud_waist_belt(f"rrr_{s}_slate_corset", core.WAIST - 0.054, core.WAIST + 0.070, p_corset, t_parts_r or None)
    fur_top_r = torso_tube(f"rrr_{s}_corset_fur_top", core.WAIST + 0.082, core.WAIST + 0.056, ease=0.028, paint=p_fur, n=48, rows=4, role="band")
    fur_bot_r = torso_tube(f"rrr_{s}_corset_fur_bot", core.WAIST - 0.042, core.WAIST - 0.072, ease=0.032, paint=p_fur, n=48, rows=4, role="band")
    fur_top_r.no_conform = True
    fur_bot_r.no_conform = True
    _tag_pbr([fur_top_r, fur_bot_r], fur="pelt")
    t_parts_r.extend([corset_r, fur_top_r, fur_bot_r])

    # Wide tan-ochre diagonal leather chest-baldric (`Left` shoulder `+X` down to `Right` hip `-X`, matching Image 11!)
    baldric_r = lib.proud_sash_baldric(f"rrr_{s}_ochre_baldric", p_baldric, t_parts_r, width=0.074, high=math.pi * 0.45)
    t_parts_r.append(baldric_r)

    # Twin heavy rectangular iron buckles side-by-side on front chest of the diagonal baldric!
    p_bal_mid, n_bal_mid = lib.anchor_on_part(baldric_r, [0.028, -0.145, core.CHEST + 0.005], sink=-0.005)
    for dx_bk in (-0.016, 0.016):
        bkl_ch = rosette(f"rrr_{s}_baldric_bkl_{'R' if dx_bk < 0 else 'L'}", p_bal_mid + np.array([dx_bk, -0.003, 0.0]), n_bal_mid, np.array([1.0, 0.0, 0.0]), 0.015, p_iron, n=4, thick=0.009, role="band")
        bkl_ch.no_conform = True
        t_parts_r.append(bkl_ch)

    # Double yellow-ochre buckled leather belt + twin iron buckles + russet-brown hip-pouches on right hip (`-X`)!
    belt_hi = lib.proud_waist_belt(f"rrr_{s}_yellow_belt_hi", core.WAIST + 0.012, core.WAIST + 0.044, p_belt_yel, [corset_r, baldric_r])
    belt_lo = lib.proud_waist_belt(f"rrr_{s}_yellow_belt_lo", core.WAIST - 0.026, core.WAIST + 0.006, p_belt_yel, [corset_r, baldric_r])
    t_parts_r.extend([belt_hi, belt_lo])

    fy_by = float(belt_hi.P[:, :, 1].min())
    for kb_y, zb_y in enumerate((core.WAIST + 0.028, core.WAIST - 0.010)):
        bkl_w = rosette(f"rrr_{s}_waist_bkl_{kb_y}", np.array([0.010, fy_by - 0.007, zb_y]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.019, p_iron, n=4, thick=0.010, role="band")
        bkl_w.no_conform = True
        t_parts_r.append(bkl_w)

    rx_by = float(belt_lo.P[:, :, 0].min())
    pouch_box = blob(f"rrr_{s}_hip_pouch_box", np.array([rx_by - 0.008, -0.048, core.WAIST + 0.005]), (0.036, 0.048, 0.052), p_pouch, n=12, rows=6, role="band")
    pouch_sack = blob(f"rrr_{s}_hip_coin_sack", np.array([rx_by + 0.032, fy_by - 0.016, core.WAIST - 0.034]), (0.028, 0.030, 0.038), p_baldric, n=10, rows=6, role="band")
    pouch_box.no_conform = True
    pouch_sack.no_conform = True
    t_parts_r.extend([pouch_box, pouch_sack])

    items.append(
        _compile_hero_piece(
            cid,
            f"rrr_{s}_baldric_rune_chest",
            "Fellgang Rune-Branded Bare Chest, Twin-Buckled Ochre Baldric & Fur-Trimmed Corset Girdle",
            "torso",
            t_parts_r,
            open_torso=True,
        )
    )

    # --- 3. GLOVES (`rrr_{s}_crimson_brawler_wraps`) ---
    # Tightly bound crimson-red leather forearm & fingerless knuckle-wraps (NO `_finger_` name so bare fingers stay visible!) +
    # pale linen upper-forearm bandages and riveted cuff straps!
    glv_r: List[Part] = []
    for side_nm in (L, R):
        ej, hj = J(side_nm + "ForeArm"), J(side_nm + "Hand")
        mid_kn = J(side_nm + "HandMiddle1")
        linen_up = sleeve(f"rrr_{s}_linen_elbow_wrap_{side_nm[0]}", side_nm, p_linen, f0=0.06, f1=0.34, ease=0.011, flare=0.002, rows=5, n=22)
        linen_up.role = "cuff"
        linen_up.side = side_nm[0]
        crim_fa = sleeve(f"rrr_{s}_crimson_forewrap_{side_nm[0]}", side_nm, p_wrap_red, f0=0.30, f1=0.96, ease=0.0135, flare=0.003, rows=8, n=24)
        crim_fa.role = "cuff"
        crim_fa.side = side_nm[0]
        palm_wr = limb_tube(
            f"rrr_{s}_knuckle_band_{side_nm[0]}",
            None, None, 0.0075, p_wrap_red,
            n=20, rows=4, ease_end=0.0065,
            path=[hj - (hj - ej) * 0.06, mid_kn - (mid_kn - hj) * 0.12],
            bvh=core.BVH_A, rmax=0.080, role="cuff", side=side_nm[0],
        )
        glv_r.extend([linen_up, crim_fa, palm_wr])
    items.append(
        _compile_hero_piece(
            cid,
            f"rrr_{s}_crimson_brawler_wraps",
            "Bound Crimson Leather Fingerless Brawler Wraps & Linen Forearm Bandages",
            "gloves",
            glv_r,
        )
    )

    # --- 4. LEGS (`rrr_{s}_spiked_crimson_tasset_kilt`, `legged=False`) ---
    # Four splayed crimson-red heavy leather tasset panels studded with 3D faceted steel pyramid spikes layered over
    # a tattered dark-slate inner split-skirt (`legged=False` — bare muscular knees & thighs visible through splits!)
    breech_r = torso_tube(f"rrr_{s}_slate_pelvic_wrap", core.WAIST - 0.018, core.CROTCH - 0.020, ease=0.018, paint=p_skirt_slate, n=44, rows=6)
    slate_skirt = pf.forged_pteruges_skirt(
        f"rrr_{s}_tattered_slate_underskirt",
        p_skirt_slate,
        p_skirt_slate,
        metal_trim_paint=p_skirt_slate,
        z_bot=core.KNEE - 0.04,
        n_straps=8,
        with_tassets=False,
    )
    for ss_p in slate_skirt:
        ss_p.paint = dict(p_skirt_slate)

    # Four splayed crimson leather tasset panels (`front-R`, `front-L`, `flank-R`, `flank-L`) + 3D 4-sided steel pyramid spikes!
    kilt_panels_r: List[Part] = [breech_r, *slate_skirt]
    panel_angles = [
        ("front_R", math.radians(-148.0), math.radians(-108.0), core.KNEE - 0.055, 0.055),
        ("front_L", math.radians(108.0),  math.radians(148.0),  core.KNEE - 0.055, 0.055),
        ("flank_R", math.radians(-102.0), math.radians(-52.0),  core.KNEE - 0.015, 0.095),
        ("flank_L", math.radians(52.0),   math.radians(102.0),  core.KNEE - 0.015, 0.095),
    ]
    for p_tag, an0, an1, z_bot_p, splay_r in panel_angles:
        R_tp, C_tp = 9, 7
        Q_tp = np.zeros((R_tp, C_tp, 3), dtype=np.float64)
        for ri_t in range(R_tp):
            vf_t = ri_t / float(R_tp - 1)
            zz_t = (core.WAIST - 0.036) * (1.0 - vf_t) + z_bot_p * vf_t
            c_sp = spine_at(min(max(zz_t, core.CROTCH), core.TOP))
            r_base = 0.148 + splay_r * (vf_t ** 1.15)
            for cj_t in range(C_tp):
                uf_t = cj_t / float(C_tp - 1)
                an_c = an0 + (an1 - an0) * uf_t
                # Pointed Fellgang raider panel corner flare
                pt_drop = -0.024 * vf_t * (1.0 - abs(2.0 * uf_t - 1.0))
                Q_tp[ri_t, cj_t] = [c_sp[0] + math.sin(an_c) * r_base, c_sp[1] + math.cos(an_c) * r_base, zz_t + pt_drop]
        tp_sol = _solidify_keep_fabric(
            f"rrr_{s}_crimson_tasset_{p_tag}",
            Q_tp,
            p_kilt_red,
            ref_origin=np.array([0.0, 0.0, core.CROTCH]),
            thick=0.0052,
            rim_lip=0.0020,
            role="drape",
        )
        kilt_panels_r.append(tp_sol)

        # Stud each crimson tasset panel with 5 faceted 4-sided steel pyramid spikes (`rosette(..., n=4)`)!
        for ks_p, (rr_i, cc_i) in enumerate(((2, 1), (2, 5), (4, 3), (6, 1), (6, 5))):
            sp_pt = Q_tp[rr_i, cc_i].copy()
            an_mid = 0.5 * (an0 + an1)
            out_n = np.array([math.sin(an_mid), math.cos(an_mid), 0.12], dtype=np.float64)
            out_n /= float(np.linalg.norm(out_n))
            pyr = rosette(
                f"rrr_{s}_kilt_spike_{p_tag}_{ks_p}",
                sp_pt + out_n * 0.006,
                out_n, np.array([0.0, 0.0, 1.0]),
                0.015, p_spike, n=4, thick=0.016, role="drape",
            )
            pyr.no_conform = True
            kilt_panels_r.append(pyr)

    items.append(
        _compile_hero_piece(
            cid,
            f"rrr_{s}_spiked_crimson_tasset_kilt",
            "Four Splayed Pyramid-Spiked Crimson Leather Raider Tassets & Tattered Slate Split-Skirt",
            "legs",
            kilt_panels_r,
            legged=False,
        )
    )

    # --- 5. FEET (`rrr_{s}_shinguards_footwraps`, `open_feet=True`) ---
    # Stitched russet-brown laced leather shin-guards over crisp white linen ankle & arch foot-wraps leaving bare toes & heels exposed!
    ft_r: List[Part] = []
    for side_nm in (L, R):
        sgn_f = 1.0 if side_nm == L else -1.0
        fj, tj, kj = J(side_nm + "Foot"), J(side_nm + "ToeBase"), J(side_nm + "Leg")
        # White linen lower-calf & ankle wrap (`0.08..0.52` along shin)
        calf_wr = limb_tube(
            f"rrr_{s}_linen_shinwrap_{side_nm[0]}",
            None, None, 0.010, p_linen,
            n=22, rows=7, ease_end=0.011,
            path=[fj + (kj - fj) * 0.52, fj + (kj - fj) * 0.08],
            bvh=core.BVH, role="band", side=side_nm[0],
        )
        calf_wr.no_conform = True
        # Stitched russet-brown leather shin-guard over linen wrap (`0.14..0.44`)
        shin_gd = limb_tube(
            f"rrr_{s}_leather_shinguard_{side_nm[0]}",
            None, None, 0.0165, p_pouch,
            n=22, rows=6, ease_end=0.0155,
            path=[fj + (kj - fj) * 0.43, fj + (kj - fj) * 0.14],
            bvh=core.BVH, role="band", side=side_nm[0],
        )
        shin_gd.no_conform = True
        ft_r.extend([calf_wr, shin_gd])

        # Contoured white linen arch/instep foot-wrap (`z >= 0.009 m`, zero `_foot_` in name -> bare toes & heel exposed!)
        fv = core.CO[(core.CO[:, 0] * sgn_f > 0.01) & (core.CO[:, 2] < fj[2] + 0.03)]
        n_aw = 20
        th_aw = np.linspace(0.0, 2.0 * math.pi, n_aw, endpoint=False)
        y_aw0 = float(tj[1] + (fj[1] - tj[1]) * 0.28)
        y_aw1 = float(tj[1] + (fj[1] - tj[1]) * 0.78)
        Q_aw = np.zeros((5, n_aw, 3), dtype=np.float64)
        for rk, y_st in enumerate(np.linspace(y_aw1, y_aw0, 5)):
            sub_f = fv[np.abs(fv[:, 1] - float(y_st)) < 0.025]
            if len(sub_f) < 4:
                sub_f = fv
            xc_k = 0.5 * (float(sub_f[:, 0].min()) + float(sub_f[:, 0].max()))
            hw_k = 0.5 * (float(sub_f[:, 0].max()) - float(sub_f[:, 0].min())) + 0.0065
            zmax_k = float(sub_f[:, 2].max()) + 0.0065
            for j_a, an_a in enumerate(th_aw):
                xj = xc_k + math.sin(an_a) * hw_k
                if math.cos(an_a) >= 0.0:
                    z_st = 0.010 + (math.cos(an_a) ** 0.58) * (max(0.030, zmax_k) - 0.010)
                else:
                    z_st = 0.0095
                Q_aw[rk, j_a] = [xj, float(y_st), z_st]
        arch_wr = Part(f"rrr_{s}_linen_archwrap_{side_nm[0]}", Q_aw, True, ["body"] * 5, p_linen, role="band", side=side_nm[0])
        arch_wr.no_conform = True
        ft_r.append(arch_wr)

    items.append(
        _compile_hero_piece(
            cid,
            f"rrr_{s}_shinguards_footwraps",
            "Stitched Russet Leather Shin-Guards & White Linen Arch Foot-Wraps (Bare Raider Toes)",
            "feet",
            ft_r,
            open_feet=True,
        )
    )

    # --- 6. BACK (`rrr_{s}_raider_back_sling` — `Rule D_back`-safe dorsal trophy pelt & slung spare hatchet/scabbard, Image 11!) ---
    pad_r, oc_r = lib.dorsal_pack_pad(
        f"rrr_{s}_raider_back_sling",
        None,
        p_baldric,
        w_pad=0.15,
        h_pad=0.17,
        z_center=core.WAIST + 0.085,
    )
    # Diagonal wooden scabbard/haft + steel blade-tip & shaggy wolf-pelt trophy tail visible behind hips in Image 11!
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
            oc_r + np.array([-0.125, 0.032, -0.120]),
            oc_r + np.array([-0.195, 0.042, -0.215]),
        ],
        [0.068, 0.084, 0.038],
        [0.0, 1.0, 0.0],
        p_fur,
        rigid_joint="Spine2",
        role="drape",
        thick=0.008,
    )
    _tag_pbr(pelt_tail_r, fur="pelt")
    iron_ring_r = rosette(
        f"rrr_{s}_back_sling_ring",
        oc_r + np.array([0.0, 0.026, 0.015]),
        np.array([0.0, 1.0, 0.0]),
        np.array([1.0, 0.0, 0.0]),
        0.024, p_iron, n=12, thick=0.009, rigid_joint="Spine2",
    )
    iron_ring_r.no_conform = True

    items.append(
        _compile_hero_piece(
            cid,
            f"rrr_{s}_raider_back_sling",
            "Fellgang Raider Dorsal Scabbard-Sling & Shaggy Wolf-Pelt Trophy Tail",
            "back",
            [pad_r, spare_haft, pelt_tail_r, iron_ring_r],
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
        "role": "pc",
        "char_type": "pc",
        "ancestry": {"asian": 0.68, "caucasian": 0.22, "african": 0.10},
        "skin": ["#a8744a"],
        "hair": "braid01",
        "hair_colors": ["#171413"],
        "eye_colors": ["#3b2a1a"],
        "morph": {"muscle": 0.72, "weight": 0.34, "cheek-bones-decr-incr": 0.38},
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
        "role": "important_npc",
        "char_type": "important_npc",
        "ancestry": {"asian": 0.52, "african": 0.36, "caucasian": 0.12},
        "skin": ["#6e433d"],
        "hair": "Dreads_with_Fade" if s == "m" else "Two_Braided_Cornrows_Female",
        "hair_colors": ["#141010"],
        "eye_colors": ["#241815"],
        "morph": {"muscle": 0.68, "weight": 0.12, "proportion": 0.56},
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
        "role": "pc",
        "char_type": "pc",
        "scale": 1.06,
        "ancestry": {"caucasian": 0.76, "asian": 0.16, "african": 0.08},
        "skin": ["#d8cfc8"],
        "hair": "long01",
        "hair_colors": ["#ebe6da"],
        "eye_colors": ["#a8b8c4"],
        "morph": {"muscle": 1.18, "weight": 0.56, "ear-shape-pointed-triangle": 0.65},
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

    # 1. Verify `jqr_tiger_tribe_recurve_bow` live string & zero static chord vertices
    bow = by_pid["jqr_tiger_tribe_recurve_bow"]
    assert bow.get("string") == [0.0, 0.64, -0.15, 0.0, -0.64, -0.15]
    assert bow.get("arrow") == "arrow" and bow.get("arrow_arm") == 1.65
    jb, bb = glbio.read_glb((lib.GODOT_CHAR_DIR / bow["glb"]).read_bytes())
    P_bow = glbio.accessor(jb, bb, jb["meshes"][0]["primitives"][0]["attributes"]["POSITION"])
    chord_v = int(((np.abs(P_bow[:, 1]) < 0.42) & (P_bow[:, 2] < -0.095)).sum())
    assert chord_v == 0, f"Static bowstring vertices detected on jqr_tiger_tribe_recurve_bow ({chord_v})!"

    # 2. Verify `rrr_braggart_bearded_hatchet` has axe head on `-Y` (thumb-side of `LeftHand`) and blade toward `+Z`!
    axe = by_pid["rrr_braggart_bearded_hatchet"]
    assert axe.get("hand") == "L" and axe.get("kind") == "axe" and axe.get("low_turn") == 0
    ja, ba = glbio.read_glb((lib.GODOT_CHAR_DIR / axe["glb"]).read_bytes())
    P_axe = glbio.accessor(ja, ba, ja["meshes"][0]["primitives"][0]["attributes"]["POSITION"])
    head_verts = P_axe[P_axe[:, 2] > 0.06]
    assert len(head_verts) > 20, "Missing bearded axe blade vertices toward +Z!"
    assert float(head_verts[:, 1].max()) <= -0.24 and float(head_verts[:, 1].min()) >= -0.46, (
        f"Axe head Y range {head_verts[:, 1].min():.3f}..{head_verts[:, 1].max():.3f} not on LeftHand -Y thumb-side!"
    )

    # 3. Verify `mtu_skull_masked_crow` stands upright on `LeftHand` (`+Y` in mesh with `upright=[0, 1, 0]`)!
    crow = by_pid["mtu_skull_masked_crow"]
    assert crow.get("hand") == "L" and crow.get("upright") == [0, 1, 0]
    jc, bc = glbio.read_glb((lib.GODOT_CHAR_DIR / crow["glb"]).read_bytes())
    P_crow = glbio.accessor(jc, bc, jc["meshes"][0]["primitives"][0]["attributes"]["POSITION"])
    assert float(P_crow[:, 1].min()) >= -0.025 and float(P_crow[:, 1].max()) >= 0.30, (
        f"Crow Y bounds {P_crow[:, 1].min():.3f}..{P_crow[:, 1].max():.3f} not perched upright above [0,0,0]!"
    )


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
