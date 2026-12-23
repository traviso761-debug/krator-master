#!/usr/bin/env python3
"""Wave W8: Cluster 2 Bandits (`BF-01..BF-07`) Godot-Native 1K PBR Wardrobe, 3 Faction Bosses & Raider Cleaver
(`godot/tools/godot_native_garments/bandits_cluster2_native.py`).

Deliverables (`bdt_*` prefix -> isolated `godot/tools/godot_native_garments/out/z_bandits_cluster2_manifest.json`):
  1. 1K PBR Port of All 16 Existing `bandits` Tiers (Symmetric M/F Parity, `66M + 66F = 132` garments):
     - Upgrades every existing tier in `peoples.json["bandits"]` through `compiler.py` v2 (`1024x1024` JPEG Q95
       Albedo/Normal + `512x512` 4:4:4 ORM + baked 3D multi-part AO + `UV2` bevels + watertight 2-sided armor
       solidification + spherical `forged_skull_bowl` helmets + bespoke per-pixel mixed-material PBR).
  2. 4 New Catch-Bowl / Outlands Basin Raider Tiers (`BF-05` & `BF-07`, Symmetric M/F 1K PBR, `24M + 24F = 48` garments):
     - `bf05_salt_thirster_raider` (*Dust-Cloaks* / Esper's *Bani Qaht* — alkali-bleached dust-shroud, slung looted
       *qirba* waterskins, salt-crusted leather brigandine)
     - `bf05_solta_pan_deserter` (shattered iron ankle-shackle cuff, brine-stained *futa* kilt & quilted *sabkha*
       shoulder-pad, halite pick/cleaver harness)
     - `bf07_tin_skull_mimic` (*Tin-Skulls* — white-enamel Ancient `Stalker` hull scrap-plates lashed over oiled rags,
       smeared in amber `machine-wax` anti-scent grease, riveted skull-plate faceplate)
     - `bf07_godsgate_scrap_sniper` (rime-frosted yak-felt & salvaged Ancient alloy shoulder-pauldron, slit snow-goggles,
       long-barrel sling)
  3. 3 Named Bandit Faction Bosses (`share: 0.0` strictly last in `bandits`, Symmetric M/F 1K PBR, `18M + 18F = 36` garments):
     - `boss_dry_tongue_bf05` (*"Dry-Tongue"*, Boss of `BF-05` Salt-Thirsters — layered crimson-trimmed looted merchant
       pelisse over salt-encrusted scale hauberk, the band's cracked waterskin at the belt (W1, 2026-12-14; W8 hung twin brass
       *tasa* trophy cups there), `bdt_dust_cloak_culvert_cleaver`)
     - `boss_cracked_davo_bf06` (*Cracked Davo*, Boss of `BF-06` Glass-Eaters; W8's "Cracked Retort" renamed 2026-12-14 — scorched Locus asbestos/leather
       alchemist apron, copper condenser-coil shoulder rig, cracked quartz-lens gas hood)
     - `boss_unit_zero_nine_bf07` (*"Unit Zero-Nine"*, Boss of `BF-07` Tin-Skulls — asymmetric white-alloy `Stalker`
       carapace cuirass + glowing cyan optic-sensor trophy mask smeared with golden `machine-wax`)
  3b. W1 (core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md, 2026-12-14): the BF-05 and BF-07 lieutenants (`12M + 12F = 24`
     garments; section 6b), every BF-05/BF-07 tier's `body_from` (its home people), and the cracked waterskin as BF-05's
     mark on the raider, the deserter, the lieutenant and Dry-Tongue. Totals now `120M + 120F = 240`, 22 crowd tiers + 3 bosses.
  4. Sculpted 1K PBR Weapon Prop:
     - `godot/data/characters/pieces/props/bdt_dust_cloak_culvert_cleaver.glb` (heavy riveted culvert-steel two-edge
       raider cleaver wrapped in greased rawhide, `TEXCOORD_0` + `TEXCOORD_1` + Lengyel `TANGENT` + 1K 3-map PBR).

Strict Isolation Law:
  - Writes ONLY `bdt_*` piece GLBs/gshapes, `bdt_dust_cloak_culvert_cleaver.glb`, and `out/z_bandits_cluster2_manifest.json`.
  - Does NOT run `merge_native_overlay.py` and touches ZERO files in `core/charactermodels/` or shared JSONs.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")

from concurrent.futures import ProcessPoolExecutor
from contextlib import contextmanager
import copy
from decimal import Decimal, ROUND_HALF_UP
import importlib
import io
import json
import math
import struct
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageFilter

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CORE_CHAR_DIR = REPO_ROOT / "core" / "charactermodels"
CHAR_TOOLS = CORE_CHAR_DIR / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as gpaint  # noqa: E402
from garments.core import Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame, chest_front  # noqa: E402
from garments.paint import P, B, PN, COTTON, WOOL  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, stand_collar, collar_disc  # noqa: E402
from garments.types.footwear import boots, sandal  # noqa: E402
from garments.types.headgear import head_landmarks_exact, crown_band, hood, turban, horn  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402

BACK_DIR = np.array([0.0, 1.0, 0.0], dtype=np.float64)


# ===========================================================================================================
# 1. BANDIT CLUSTER 2 PALETTE, CULTURAL PATTERNS & `1.0 - u` LEFT-TO-RIGHT STENCIL HELPERS
# ===========================================================================================================

BDT_HEX: Dict[str, str] = {
    # Legacy Bandit & Frontier Outlaw Base Stops
    "bdt_hullprimer":     "#8e2d20",
    "bdt_oilskin":        "#36342b",
    "bdt_alkalisalt":     "#dbd4c4",
    "bdt_lithamindigo":   "#162247",
    "bdt_tyrerubber":     "#1f1f1d",
    "bdt_limedaub":       "#dedad0",
    "bdt_naphthagreen":   "#5eb069",
    "bdt_crudeoil":       "#262422",
    "bdt_vothpurple":     "#5c2c6d",
    "bdt_maroonred":      "#9b3135",
    "bdt_souwester":      "#c4932f",
    # BF-05 Catch-Bowl Salt-Thirsters & Solta Pan Deserters
    "bdt_dust_bleached":  "#d6ccb8",
    "bdt_dust_ochre":     "#b89968",
    "bdt_salt_crust":     "#ebe6dc",
    "bdt_sabkha_brine":   "#8c8270",
    "bdt_futa_indigo":    "#213458",
    "bdt_futa_ecru":      "#dfd5be",
    "bdt_qirba_hide":     "#6b442a",
    "bdt_rawhide_grease": "#4f321e",
    "bdt_tasa_brass":     "#d8a83e",
    "bdt_pelisse_crim":   "#8f1d24",
    "bdt_pelisse_gold":   "#deb249",
    "bdt_crack_dark":     "#1c130d",
    "bdt_dead_cell":      "#3b4a3f",
    # BF-06 Badland Glass-Eaters & Cracked Davo (W8's "Cracked Retort")
    "bdt_asbestos_pale":  "#aba493",
    "bdt_char_leather":   "#2e2018",
    "bdt_retort_copper":  "#c4643a",
    "bdt_vitriol_glow":   "#4ef075",
    "bdt_quartz_cyan":    "#6ce8d8",
    "bdt_amber_crack":    "#ff9d2e",
    # BF-07 Tin-Skulls (Stalker-Mimics), Godsgate Scrap-Snipers & "Unit Zero-Nine"
    "bdt_stalker_white":  "#e3e7ec",
    "bdt_stalker_alloy":  "#9aa4b0",
    "bdt_stalker_dark":   "#2f353d",
    "bdt_machine_wax":    "#d6891c",
    "bdt_wax_amber_hi":   "#f0aa30",
    "bdt_oiled_rag":      "#2b2620",
    "bdt_optic_cyan":     "#38f2ff",
    "bdt_yak_rime":       "#4c3b2e",
    "bdt_frost_white":    "#dce8f2",
    # Culvert-Steel & Rusted Shackle Metals
    "bdt_culvert_steel":  "#6b737c",
    "bdt_culvert_edge":   "#bfc7d0",
    "bdt_shackle_iron":   "#3c3a38",
    "bdt_oxide_rust":     "#7d381d",
}

BDT_PATTERNS: Dict[str, str] = {
    "bdt_shipbreaker": "bandits/shipbreaker-riveted-patchwork",
    "bdt_mudcloth":    "bandits/desert-bandolier-mudcloth",
    "bdt_alkali":      "desert-bandits/stalker-alkali-patchwork",
    "bdt_primer":      "port/primer",
    "bdt_hazard":      "port/hazard",
    "bdt_container":   "common/container-red",
    "bdt_sail":        "common/sail-band",
    "bdt_grime":       "common/grime-streaks",
    "bdt_suzani":      "common/suzani-roundels",
    "bdt_daub":        "fellgang/daub",
    "bdt_sadu":        "dasri/sadu-desert-horn",
    "bdt_rawhide":     "common/rawhide",
}


def lin_c(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


# Stencil numeral glyphs (5x7 with stencil bridges) for Ancient `Stalker` hull unit numbers (`07`, `09`) — ZERO letters!
_SERIAL_DIGIT_GLYPHS: Dict[str, Tuple[int, ...]] = {
    "0": (0b01010, 0b10001, 0b10011, 0b10101, 0b11001, 0b10001, 0b01010),
    "7": (0b11111, 0b00001, 0b00010, 0b00100, 0b01000, 0b01000, 0b01000),
    "9": (0b01110, 0b10001, 0b10001, 0b01111, 0b00001, 0b10001, 0b01110),
    "-": (0b00000, 0b00000, 0b00000, 0b01110, 0b00000, 0b00000, 0b00000),
    " ": (0b00000, 0b00000, 0b00000, 0b00000, 0b00000, 0b00000, 0b00000),
}


def ltr_cylindrical_serial_mask(
    u: np.ndarray,
    v: np.ndarray,
    digits: str = "09",
    u_center: float = 0.50,
    u_span: float = 0.16,
    v_lo: float = 0.24,
    v_hi: float = 0.44,
) -> np.ndarray:
    """Render Ancient Stalker hull unit digits (`07`, `09`) on MPFB cylindrical UVs using `1.0 - u`
    so front markings (`u ~ 0.50`, viewer left `u > 0.5` -> viewer right `u < 0.5`) read strictly LEFT-TO-RIGHT!"""
    u_ltr = 1.0 - u
    n_ch = max(1, len(digits))
    total_cols = n_ch * 6 - 1
    rel_u = (u_ltr - (u_center - 0.5 * u_span)) / max(u_span, 1e-4)
    rel_v = (v - v_lo) / max(v_hi - v_lo, 1e-4)
    in_box = (rel_u >= 0.0) & (rel_u < 1.0) & (rel_v >= 0.0) & (rel_v < 1.0)

    col_f = rel_u * total_cols
    char_idx = np.clip(np.floor(col_f / 6.0).astype(np.int32), 0, n_ch - 1)
    col_in = np.floor(col_f % 6.0).astype(np.int32)
    row_in = np.clip(np.floor(rel_v * 7.0).astype(np.int32), 0, 6)

    lut = np.zeros((n_ch, 7, 5), dtype=np.float32)
    for ci, ch in enumerate(digits):
        rows_b = _SERIAL_DIGIT_GLYPHS.get(ch, _SERIAL_DIGIT_GLYPHS[" "])
        for ri in range(7):
            bits = rows_b[ri]
            for xi in range(5):
                if (bits >> (4 - xi)) & 1:
                    lut[ci, ri, xi] = 1.0

    valid = in_box & (col_in >= 0) & (col_in < 5)
    return lut[char_idx, row_in, np.clip(col_in, 0, 4)] * valid.astype(np.float32)


def ham_contour_groove_mask(u: np.ndarray, v: np.ndarray, v_center: float = 0.86) -> np.ndarray:
    """Render non-alphabetic Ham (`cyContour`) tonal pitch-contour groove ending in an upward howl sweep (`1.0 - u`)."""
    u_ltr = (1.0 - u) * 3.0
    seg = u_ltr % 1.0
    # Continuous tonal wave with terminal upward sweep on the right end (`seg > 0.72`)
    howl_lift = np.where(seg > 0.72, 0.032 * (np.maximum(0.0, (seg - 0.72) / 0.28) ** 1.6), 0.0)
    wave_v = v_center - 0.012 * np.sin(seg * 2.5 * math.pi) - howl_lift
    groove = (np.abs(v - wave_v) < 0.0085) & (seg > 0.08) & (seg < 0.94)
    return groove.astype(np.float32)


# ===========================================================================================================
# 2. BESPOKE PER-PIXEL MIXED-MATERIAL 1K PBR GENERATORS & COMPILER HOOK
# ===========================================================================================================

def pbr_salt_crusted_brigandine(
    leather_hex: str = "#593b26",
    salt_hex: str = "#ece7dc",
    metal_hex: str = "#6e655e",
    lames: int = 6,
    salt_amount: float = 0.55,
) -> Callable[[int, int], Dict[str, Any]]:
    """Patched boiled-leather brigandine (`rough=0.46, metal=0.0`) with sparkling/chalky Catch-Bowl alkali salt crust
    and rusted/brass brigandine rivets (`metal=0.88, rough=0.34`) + `1.0 - u` Ham contour hem groove."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        u_ltr = 1.0 - u
        lv = (v * float(lames)) % 1.0
        cu = (u_ltr * 12.0) % 1.0

        seam = (lv < 0.08) | (np.abs(cu - 0.04) < 0.035)
        rivet = np.hypot((cu - 0.52) / 0.11, (lv - 0.26) / 0.15) < 1.0
        # Crystalline salt efflorescence accumulates along plate seams and toward lower dusty hem (`v > 0.58`)
        n1 = 0.5 + 0.5 * np.sin(u_ltr * 37.0 + 1.9 * np.cos(v * 29.0))
        n2 = 0.5 + 0.5 * np.cos(u_ltr * 83.0 - v * 71.0)
        salt_field = n1 * 0.65 + n2 * 0.35 + 0.42 * np.clip((v - 0.48) / 0.52, 0.0, 1.0) + 0.24 * (lv < 0.18).astype(np.float32)
        salt_mask = np.clip((salt_field - (1.08 - 0.55 * salt_amount)) * 3.2, 0.0, 1.0)
        ham_groove = ham_contour_groove_mask(u, v, v_center=0.90) > 0.5

        c_lth = lin_c(leather_hex)
        c_slt = lin_c(salt_hex)
        c_met = lin_c(metal_hex)
        grain = 0.90 + 0.16 * np.sin(u_ltr * 110.0) * np.cos(v * 95.0)
        alb = c_lth[None, None, :] * grain[..., None]
        alb = np.where(seam[..., None], (c_lth * 0.58)[None, None, :], alb)
        alb = alb * (1.0 - 0.78 * salt_mask[..., None]) + c_slt[None, None, :] * (0.78 * salt_mask[..., None])
        alb = np.where(ham_groove[..., None], c_slt[None, None, :], alb)
        alb = np.where(rivet[..., None], c_met[None, None, :], alb)

        # Sparkling halite crystal glints vs chalky alkali crust
        sparkle = (n2 > 0.84) & (salt_mask > 0.45)
        rgh = 0.46 + 0.34 * salt_mask
        rgh = np.where(sparkle, 0.20, rgh)
        rgh = np.where(rivet, 0.32, np.where(seam, 0.74, rgh)).astype(np.float32)
        met = np.where(rivet, 0.88, 0.0).astype(np.float32)
        hgt = np.where(rivet, 0.92, np.where(ham_groove, 0.22, np.where(seam, 0.20, 0.48 + 0.18 * salt_mask + 0.08 * grain))).astype(np.float32)
        ao = np.where(seam | ham_groove, 0.62, 0.94).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.3}
    return _fn


def pbr_stalker_white_enamel_wax(
    enamel_hex: str = "#e4e8ee",
    wax_hex: str = "#d98b1c",
    stencil_digits: str = "07",
    cyan_optic: bool = False,
) -> Callable[[int, int], Dict[str, Any]]:
    """BF-07 Tin-Skulls & Unit Zero-Nine signature PBR:
    Chipped white-enamel Ancient `Stalker` hull scrap-plates (`rough=0.20, metal=0.30`, chipped alloy rims `metal=0.92`),
    thick golden-amber `machine-wax` anti-scent grease smears (`rough=0.16`), and `1.0 - u` left-to-right unit digits!"""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        u_ltr = 1.0 - u

        pv = (v * 5.0) % 1.0
        pu = (u_ltr * 8.0) % 1.0
        panel_gap = (pv < 0.07) | (pu < 0.05)
        chip_noise = 0.5 + 0.5 * np.sin(u_ltr * 61.0 + 2.3 * np.cos(v * 53.0))
        chipped_edge = ((pv < 0.15) | (pv > 0.88) | (pu < 0.11)) & (chip_noise > 0.62)
        rivet = np.hypot((pu - 0.18) / 0.08, (pv - 0.22) / 0.12) < 1.0

        # Thick hand-smeared amber `machine-wax` grease streaks across plates
        wax_swirl = 0.5 + 0.5 * np.sin(u_ltr * 13.0 + 1.6 * np.sin(v * 9.0) - v * 5.0)
        wax_drip = 0.5 + 0.5 * np.cos(u_ltr * 29.0 + v * 11.0)
        wax_amt = np.clip((wax_swirl * 0.68 + wax_drip * 0.32 - 0.54) * 2.8, 0.0, 1.0)

        # Left-to-right `1.0 - u` stenciled Ancient Stalker unit digits (`07` or `09`) on front chest!
        serial = ltr_cylindrical_serial_mask(u, v, digits=stencil_digits, u_center=0.50, u_span=0.15, v_lo=0.22, v_hi=0.44) > 0.5

        c_enm = lin_c(enamel_hex)
        c_met = lin_c("#58626e")
        c_wax = lin_c(wax_hex)
        c_stn = lin_c("#252a32")

        alb = np.broadcast_to(c_enm[None, None, :], (sh_h, W, 3)).copy()
        alb = np.where(serial[..., None], c_stn[None, None, :], alb)
        alb = np.where((chipped_edge | rivet)[..., None], c_met[None, None, :], alb)
        alb = np.where(panel_gap[..., None], (c_met * 0.42)[None, None, :], alb)
        # Golden-amber machine-wax smears coat over enamel and serial markings realistically
        alb = alb * (1.0 - 0.76 * wax_amt[..., None]) + c_wax[None, None, :] * (0.76 * wax_amt[..., None])

        rgh = np.full((sh_h, W), 0.21, dtype=np.float32)
        rgh = np.where(serial, 0.52, rgh)
        rgh = np.where(chipped_edge | rivet, 0.30, np.where(panel_gap, 0.72, rgh))
        rgh = np.where(wax_amt > 0.25, np.clip(0.15 + 0.08 * (1.0 - wax_amt), 0.14, 0.26), rgh).astype(np.float32)

        met = np.where(chipped_edge | rivet, 0.92, np.where(panel_gap, 0.45, 0.26)).astype(np.float32)
        met = (met * (1.0 - 0.85 * wax_amt)).astype(np.float32)

        hgt = np.where(rivet, 0.92, np.where(panel_gap, 0.14, np.where(chipped_edge, 0.36, 0.56)))
        hgt = np.clip(hgt + 0.24 * wax_amt, 0.0, 1.0).astype(np.float32)
        ao = np.where(panel_gap, 0.52, 0.95).astype(np.float32)

        res: Dict[str, Any] = {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.4}
        if cyan_optic:
            optic_trace = (np.abs(v - 0.52) < 0.016) & (np.abs(((u_ltr * 10.0) % 1.0) - 0.5) < 0.30) & (~panel_gap)
            c_cy = lin_c("#38f2ff")
            res["albedo_lin"] = np.where(optic_trace[..., None], c_cy[None, None, :], res["albedo_lin"]).astype(np.float32)
            res["emissive_lin"] = np.where(optic_trace[..., None], (c_cy * 2.5)[None, None, :], 0.0).astype(np.float32)
        return res
    return _fn


def pbr_looted_pelisse_suzani(
    silk_hex: str = "#8f1d24",
    trim_hex: str = "#deb249",
    salt_rime: float = 0.38,
) -> Callable[[int, int], Dict[str, Any]]:
    """Plundered crimson caravan-merchant pelisse silk (`rough=0.34` anisotropic weave) with gilt braid frogs (`metal=0.90`)
    and Catch-Bowl salt-pan dust crust along the lower hem."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        u_ltr = 1.0 - u
        warp = 0.5 + 0.5 * np.sin(u_ltr * 160.0 * math.pi)
        weft = 0.5 + 0.5 * np.cos(v * 130.0 * math.pi)
        # Lozenges & gilt merchant braid frogs across chest & hem
        med_u = ((u_ltr * 10.0) % 1.0) - 0.5
        med_v = ((v * 6.0) % 1.0) - 0.5
        rosette_m = (np.hypot(med_u, med_v) > 0.24) & (np.hypot(med_u, med_v) < 0.33)
        hem_braid = ((v > 0.86) & (v < 0.94)) | ((v > 0.05) & (v < 0.11))
        frog_cord = (v > 0.16) & (v < 0.58) & (np.abs(u_ltr - 0.50) < 0.085) & (np.abs(((v * 14.0) % 1.0) - 0.5) < 0.18)
        gilt = rosette_m | hem_braid | frog_cord

        rime_n = 0.5 + 0.5 * np.sin(u_ltr * 43.0 + v * 31.0)
        rime = np.clip((v - (1.0 - salt_rime)) / max(salt_rime, 0.05) * (0.65 + 0.55 * rime_n), 0.0, 1.0)

        c_slk = lin_c(silk_hex)
        c_glt = lin_c(trim_hex)
        c_slt = lin_c("#e8e2d5")
        alb = c_slk[None, None, :] * (0.88 + 0.22 * warp * weft)[..., None]
        alb = np.where(gilt[..., None], c_glt[None, None, :], alb)
        alb = alb * (1.0 - 0.68 * rime[..., None]) + c_slt[None, None, :] * (0.68 * rime[..., None])

        rgh = np.where(gilt, 0.25, 0.34 + 0.06 * warp)
        rgh = np.clip(rgh + 0.42 * rime, 0.22, 0.88).astype(np.float32)
        met = np.where(gilt, 0.90 * (1.0 - 0.7 * rime), 0.04).astype(np.float32)
        hgt = np.where(gilt, 0.82, 0.44 + 0.14 * warp * weft + 0.16 * rime).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32), "normal_strength": 3.0}
    return _fn


def pbr_scorched_alchemist_retort(
    leather_hex: str = "#362318",
    asbestos_hex: str = "#a8a190",
    copper_hex: str = "#c4643a",
    acid_glow: bool = True,
) -> Callable[[int, int], Dict[str, Any]]:
    """BF-06 Glass-Eaters & Cracked Davo PBR:
    Scorched Locus mineral-asbestos weave (`rough=0.88`) stitched to charred pigskin (`rough=0.58`), copper rivets
    (`metal=0.92, rough=0.26`), and glowing vitriolic naphtha/acid splash burns."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        u_ltr = 1.0 - u
        weave = 0.5 + 0.5 * np.sin(u_ltr * 120.0 * math.pi) * np.cos(v * 110.0 * math.pi)
        asbestos_panel = (u_ltr > 0.26) & (u_ltr < 0.74) & (v > 0.10) & (v < 0.88)
        strap = (np.abs(u_ltr - 0.26) < 0.022) | (np.abs(u_ltr - 0.74) < 0.022) | (np.abs(v - 0.10) < 0.025)
        rivet = strap & (np.abs(((v * 16.0) % 1.0) - 0.5) < 0.16)

        scorch = np.clip(0.55 * np.sin(u_ltr * 19.0 + v * 13.0) + 0.55 * np.cos(u_ltr * 27.0 - v * 17.0), 0.0, 1.0)
        acid_splash = (scorch > 0.76) & (v > 0.24) & (v < 0.80) if acid_glow else np.zeros_like(strap)

        c_lth = lin_c(leather_hex)
        c_asb = lin_c(asbestos_hex)
        c_cop = lin_c(copper_hex)
        c_chr = lin_c("#141110")
        c_acd = lin_c("#4ef075")

        alb = np.where(asbestos_panel[..., None], c_asb[None, None, :], c_lth[None, None, :]) * (0.88 + 0.20 * weave)[..., None]
        alb = alb * (1.0 - 0.55 * (scorch ** 2)[..., None]) + c_chr[None, None, :] * (0.55 * (scorch ** 2)[..., None])
        alb = np.where(strap[..., None], (c_lth * 0.72)[None, None, :], alb)
        alb = np.where(rivet[..., None], c_cop[None, None, :], alb)
        if acid_glow:
            alb = np.where(acid_splash[..., None], c_acd[None, None, :], alb)

        rgh = np.where(rivet, 0.25, np.where(acid_splash, 0.20, np.where(asbestos_panel, 0.88, 0.58))).astype(np.float32)
        met = np.where(rivet, 0.92, 0.0).astype(np.float32)
        hgt = np.where(rivet, 0.92, np.where(strap, 0.72, 0.44 + 0.18 * weave - 0.12 * scorch)).astype(np.float32)
        res: Dict[str, Any] = {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.92, np.float32), "normal_strength": 3.2}
        if acid_glow:
            res["emissive_lin"] = np.where(acid_splash[..., None], (c_acd * 1.9)[None, None, :], 0.0).astype(np.float32)
        return res
    return _fn


def pbr_rime_frosted_yak_felt(
    felt_hex: str = "#4c3b2e",
    rime_hex: str = "#dce8f2",
    alloy_hex: str = "#b8c2cc",
) -> Callable[[int, int], Dict[str, Any]]:
    """BF-07 Godsgate Scrap-Sniper PBR: coarse fulled yak-felt (`rough=0.90`) dusted with crystalline mountain rime
    and salvaged Ancient alloy reinforcement strips (`metal=0.90, rough=0.28`)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        u_ltr = 1.0 - u
        tuft = 0.5 + 0.5 * np.sin(u_ltr * 95.0 + 1.4 * np.cos(v * 80.0))
        rime_f = np.clip((0.5 + 0.5 * np.cos(u_ltr * 31.0 - v * 23.0)) * (0.45 + 0.75 * np.maximum(1.0 - v * 1.5, (v - 0.65) * 2.2)) - 0.36, 0.0, 1.0)
        alloy_band = (v > 0.85) & (v < 0.92) & (np.abs(((u_ltr * 12.0) % 1.0) - 0.5) < 0.38)
        ham_m = ham_contour_groove_mask(u, v, v_center=0.79) > 0.5

        c_flt = lin_c(felt_hex)
        c_rim = lin_c(rime_hex)
        c_aly = lin_c(alloy_hex)
        alb = c_flt[None, None, :] * (0.86 + 0.24 * tuft)[..., None]
        alb = alb * (1.0 - 0.70 * rime_f[..., None]) + c_rim[None, None, :] * (0.70 * rime_f[..., None])
        alb = np.where(ham_m[..., None], c_rim[None, None, :], alb)
        alb = np.where(alloy_band[..., None], c_aly[None, None, :], alb)

        rgh = np.where(alloy_band, 0.28, 0.90 - 0.46 * rime_f).astype(np.float32)
        met = np.where(alloy_band, 0.90, 0.0).astype(np.float32)
        hgt = np.where(alloy_band, 0.86, np.where(ham_m, 0.22, 0.45 + 0.22 * tuft + 0.14 * rime_f)).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.93, np.float32), "normal_strength": 3.1}
    return _fn


@contextmanager
def _protect_core_writes():
    """Hard isolation guard: block any accidental write inside `core/charactermodels/`."""
    orig_wt = Path.write_text
    orig_wb = Path.write_bytes
    core_res = CORE_CHAR_DIR.resolve()

    def _safe_wt(self: Path, data: str, *a: Any, **kw: Any) -> int:
        if self.resolve().is_relative_to(core_res):
            raise RuntimeError(f"Forbidden write blocked inside core/charactermodels: {self}")
        return orig_wt(self, data, *a, **kw)

    def _safe_wb(self: Path, data: bytes, *a: Any, **kw: Any) -> int:
        if self.resolve().is_relative_to(core_res):
            raise RuntimeError(f"Forbidden write blocked inside core/charactermodels: {self}")
        return orig_wb(self, data, *a, **kw)

    Path.write_text = _safe_wt  # type: ignore[assignment]
    Path.write_bytes = _safe_wb  # type: ignore[assignment]
    try:
        yield
    finally:
        Path.write_text = orig_wt  # type: ignore[assignment]
        Path.write_bytes = orig_wb  # type: ignore[assignment]


@contextmanager
def bdt_pbr_hook():
    """Extend `gnat.synthesize_godot_native_pbr_atlas` & `_auto_solidify_legacy_open_armor` to honor `Part.custom_pbr_fn`."""
    orig_synth = gnat.synthesize_godot_native_pbr_atlas
    orig_solid = gnat._auto_solidify_legacy_open_armor

    def _wrapped_solid(parts: Any, slot: str, culture: str):
        out_p, n_sol = orig_solid(parts, slot, culture)
        for src_p, dst_p in zip(parts, out_p):
            if hasattr(src_p, "custom_pbr_fn") and not hasattr(dst_p, "custom_pbr_fn"):
                dst_p.custom_pbr_fn = getattr(src_p, "custom_pbr_fn")
        return out_p, n_sol

    def _wrapped_synth(parts: Any, lens: Any, share: Any, base_albedo_lin: Any, ao_3d_512: Any = None, culture: str = ""):
        alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta = orig_synth(
            parts, lens, share, base_albedo_lin, ao_3d_512=ao_3d_512, culture=culture
        )
        H = W = gnat.TEX_NATIVE
        ao_1k = np.repeat(np.repeat(orm_rgb[:, :, 0], 2, axis=0), 2, axis=1)
        rgh_1k = np.repeat(np.repeat(orm_rgb[:, :, 1], 2, axis=0), 2, axis=1)
        met_1k = np.repeat(np.repeat(orm_rgb[:, :, 2], 2, axis=0), 2, axis=1)
        nrm_xyz = nrm_rgb01 * 2.0 - 1.0
        nrm_xyz /= np.maximum(np.linalg.norm(nrm_xyz, axis=-1, keepdims=True), 1e-6)

        em_full = None
        if em_tex01 is not None and em_factor is not None:
            em_full = em_tex01.astype(np.float32) * float(max(em_factor))

        touched = False
        y0 = 0
        for k, p in enumerate(parts):
            sh_h = H - y0 if k == len(parts) - 1 else max(4, int(round(share[k] * H)))
            if y0 + sh_h > H:
                sh_h = max(1, H - y0)
            fn: Optional[Callable[[int, int], Dict[str, Any]]] = getattr(p, "custom_pbr_fn", None)
            if fn is not None:
                touched = True
                res = fn(sh_h, W)
                alb[y0:y0 + sh_h] = np.clip(res["albedo_lin"].astype(np.float32), 0.0, 1.0)
                rgh_1k[y0:y0 + sh_h] = np.clip(res["roughness"].astype(np.float32), 0.08, 0.96)
                met_1k[y0:y0 + sh_h] = np.clip(res["metallic"].astype(np.float32), 0.0, 1.0)
                ao_1k[y0:y0 + sh_h] = np.clip(ao_1k[y0:y0 + sh_h] * res["ao"].astype(np.float32), 0.25, 1.0)
                c_nrm = gnat._sobel_height_to_normal(res["height"].astype(np.float32), strength=float(res.get("normal_strength", 3.0)))
                nrm_xyz[y0:y0 + sh_h] = gnat._blend_rnm(nrm_xyz[y0:y0 + sh_h], c_nrm, float(res.get("normal_blend", 0.85)))
                if res.get("emissive_lin") is not None:
                    if em_full is None:
                        em_full = np.zeros((H, W, 3), dtype=np.float32)
                    em_full[y0:y0 + sh_h] = np.maximum(em_full[y0:y0 + sh_h], res["emissive_lin"].astype(np.float32))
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
            if em_full is not None and float(em_full.max()) > 1e-4:
                e_max = float(em_full.max())
                em_tex01 = np.clip(em_full / e_max, 0.0, 1.0)
                em_factor = (round(e_max, 4), round(e_max, 4), round(e_max, 4))

        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    gnat._auto_solidify_legacy_open_armor = _wrapped_solid
    gnat.synthesize_godot_native_pbr_atlas = _wrapped_synth
    try:
        yield
    finally:
        gnat._auto_solidify_legacy_open_armor = orig_solid
        gnat.synthesize_godot_native_pbr_atlas = orig_synth


def strip_non_head_bone_weights_and_slim(glb_path: Path, slot: str) -> None:
    """Guarantee non-head slots never carry `Head` bone weights, and slim noisy JPEG DCT tails so avg `.glb` < 350 KB
    while preserving 1024x1024 Albedo/Normal + 512x512 ORM resolution."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    blobs: Dict[int, bytes] = {}
    changed = False

    if slot != "head" and j.get("skins"):
        skin = j["skins"][0]
        jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
        if "Head" in jnames and "Spine2" in jnames:
            head_idx = jnames.index("Head")
            sp2_idx = jnames.index("Spine2")
            prim = j["meshes"][0]["primitives"][0]
            at = prim["attributes"]
            JJ = glbio.accessor(j, b, at["JOINTS_0"]).copy()
            w_acc = j["accessors"][at["WEIGHTS_0"]]
            WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()
            has_head = (JJ == head_idx) & (WW_raw > 0)
            if has_head.any():
                changed = True
                is_u8 = (w_acc.get("componentType") == 5121)
                WW = WW_raw.astype(np.float32) / (255.0 if is_u8 else 1.0)
                for r_i in np.nonzero(has_head.any(axis=1))[0]:
                    add_sp2 = 0.0
                    for c_i in range(4):
                        if int(JJ[r_i, c_i]) == head_idx and WW[r_i, c_i] > 0.0:
                            add_sp2 += float(WW[r_i, c_i])
                            WW[r_i, c_i] = 0.0
                            JJ[r_i, c_i] = sp2_idx
                    placed = False
                    for c_i in range(4):
                        if int(JJ[r_i, c_i]) == sp2_idx:
                            WW[r_i, c_i] += add_sp2
                            placed = True
                            break
                    if not placed:
                        c_min = int(np.argmin(WW[r_i]))
                        JJ[r_i, c_min] = sp2_idx
                        WW[r_i, c_min] += add_sp2
                    s_w = float(WW[r_i].sum())
                    if s_w > 1e-6:
                        WW[r_i] /= s_w
                j_bv = j["accessors"][at["JOINTS_0"]]["bufferView"]
                w_bv = w_acc["bufferView"]
                blobs[j_bv] = np.ascontiguousarray(JJ).tobytes()
                if is_u8:
                    W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
                    diff_w = 255 - W_i.sum(axis=1)
                    max_c = np.argmax(W_i, axis=1)
                    W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
                    blobs[w_bv] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
                else:
                    blobs[w_bv] = np.ascontiguousarray(WW.astype(np.float32)).tobytes()

    if len(b) > 205000:
        for im_meta in j.get("images", []):
            if im_meta.get("mimeType") == "image/jpeg":
                ibv = im_meta["bufferView"]
                bv_m = j["bufferViews"][ibv]
                raw = blobs.get(ibv, bytes(b[bv_m.get("byteOffset", 0):bv_m.get("byteOffset", 0) + bv_m["byteLength"]]))
                nm = str(im_meta.get("name", ""))
                if nm.endswith("_orm") and len(raw) > 25000:
                    im = Image.open(io.BytesIO(raw)).convert("RGB").filter(ImageFilter.GaussianBlur(radius=0.55))
                    buf = io.BytesIO()
                    im.save(buf, "JPEG", quality=76, subsampling=0, optimize=True)
                    if len(buf.getvalue()) < len(raw):
                        blobs[ibv] = buf.getvalue()
                        changed = True
                elif len(raw) > 33000 and not nm.endswith("_orm"):
                    im = Image.open(io.BytesIO(raw)).convert("RGB").filter(ImageFilter.GaussianBlur(radius=0.65))
                    buf = io.BytesIO()
                    im.save(buf, "JPEG", quality=74 if nm.endswith("_normal") else 77, subsampling=2, optimize=True)
                    if len(buf.getvalue()) < len(raw):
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


def compile_bdt_piece(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    legged: bool = False,
    open_torso: bool = False,
    role: str = "outlaw",
) -> Dict[str, Any]:
    assert gid.startswith("bdt_"), f"Bandit garment ID must use bdt_ prefix, got '{gid}'"
    ent = gnat.compile_godot_garment(
        gid=gid,
        label=label,
        slot=slot,
        parts=parts,
        culture="bandits",
        covers_hair=covers_hair,
        covers_face=covers_face,
        legged=legged,
        open_torso=open_torso,
    )
    ent["role"] = role
    strip_non_head_bone_weights_and_slim(GODOT_CHAR_DIR / ent["glb"], slot)
    return ent


# ===========================================================================================================
# 3. SCULPTED 1K PBR WEAPON PROP: `bdt_dust_cloak_culvert_cleaver.glb`
# ===========================================================================================================

def _add_swept_tube(
    mesh: gnat.NativePropMesh,
    centers: Sequence[Tuple[float, float, float]],
    radii: Sequence[Tuple[float, float]],
    mat_slot: int = 0,
    n_seg: int = 12,
    cap_ends: bool = True,
) -> None:
    pts_c = [np.asarray(c, dtype=np.float64) for c in centers]
    r_arr = list(radii)
    if cap_ends and len(pts_c) >= 2:
        t0 = pts_c[1] - pts_c[0]
        t0 /= max(float(np.linalg.norm(t0)), 1e-9)
        t1 = pts_c[-1] - pts_c[-2]
        t1 /= max(float(np.linalg.norm(t1)), 1e-9)
        pts_c = [pts_c[0] - t0 * 0.002] + pts_c + [pts_c[-1] + t1 * 0.002]
        r_arr = [(0.0008, 0.0008)] + r_arr + [(0.0008, 0.0008)]

    R_n = len(pts_c)
    C_n = n_seg + 1
    grid = np.zeros((R_n, C_n, 3), dtype=np.float32)
    uvs = np.zeros((R_n, C_n, 2), dtype=np.float32)
    uv2s = np.zeros((R_n, C_n, 2), dtype=np.float32)
    prev_n = np.array([1.0, 0.0, 0.0], dtype=np.float64)

    for i in range(R_n):
        tang = (pts_c[1] - pts_c[0]) if i == 0 else ((pts_c[-1] - pts_c[-2]) if i == R_n - 1 else (pts_c[i + 1] - pts_c[i - 1]))
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        n_vec = prev_n - tang * float(np.dot(prev_n, tang))
        if float(np.linalg.norm(n_vec)) < 1e-5:
            alt = np.array([0.0, 0.0, 1.0]) if abs(tang[2]) < 0.85 else np.array([0.0, 1.0, 0.0])
            n_vec = np.cross(tang, alt)
        n_vec /= max(float(np.linalg.norm(n_vec)), 1e-9)
        b_vec = np.cross(tang, n_vec)
        b_vec /= max(float(np.linalg.norm(b_vec)), 1e-9)
        prev_n = n_vec
        rn, rb = float(r_arr[i][0]), float(r_arr[i][1])
        vc = i / float(max(R_n - 1, 1))
        for j in range(C_n):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn) + b_vec * (math.sin(ang) * rb)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def _culvert_steel_two_edge_pbr(sh_h: int, W: int) -> Dict[str, Any]:
    """1K PBR map for `add_blade` (`u=0.0` primary `+Z` cutting edge, `u=0.25/0.75` corrugated culvert fuller flats,
    `u=0.50` secondary `-Z` back-cleaver edge): mirror-honed `rough=0.22` steel bevels + corrugated pitted fuller!"""
    v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
    u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
    # Distance to twin cutting edges at u in {0.0, 0.5, 1.0}
    d_edge1 = np.minimum(u, 1.0 - u)
    d_edge2 = np.abs(u - 0.5)
    bevel = np.clip(1.0 - np.minimum(d_edge1, d_edge2) / 0.11, 0.0, 1.0)

    # Corrugated Ancient culvert-pipe ridges & alkali/rust pitting on central flats (`u ~ 0.25` and `u ~ 0.75`)
    corrug = 0.5 + 0.5 * np.sin(v * 26.0 * math.pi)
    grind = 0.5 + 0.5 * np.sin((u * 90.0 + v * 140.0) * math.pi)
    pit_n = 0.5 + 0.5 * np.sin(u * 53.0 + 2.1 * np.cos(v * 47.0))
    rust_patch = (bevel < 0.15) & (pit_n > 0.72)

    c_edge = lin_c("#cfd6de")
    c_flat = lin_c("#586069")
    c_rust = lin_c("#7a391e")
    c_salt = lin_c("#e3ddd0")

    alb = c_flat[None, None, :] * (0.82 + 0.28 * corrug)[..., None]
    alb = np.where(rust_patch[..., None], c_rust[None, None, :], alb)
    alb = alb * (1.0 - bevel[..., None]) + (c_edge[None, None, :] * (0.94 + 0.08 * grind[..., None])) * bevel[..., None]
    salt_dust = np.clip((1.0 - v * 1.8) * 0.35 * pit_n, 0.0, 0.35) * (1.0 - bevel)
    alb = alb * (1.0 - salt_dust[..., None]) + c_salt[None, None, :] * salt_dust[..., None]

    rgh = np.where(bevel > 0.35, 0.22 + 0.04 * (1.0 - grind), np.where(rust_patch, 0.72, 0.44 - 0.08 * corrug)).astype(np.float32)
    met = np.where(rust_patch, 0.35, np.where(bevel > 0.35, 0.96, 0.89)).astype(np.float32)
    hgt = np.where(bevel > 0.35, 0.62 + 0.10 * grind, np.where(rust_patch, 0.24, 0.38 + 0.34 * corrug)).astype(np.float32)
    ao = np.where(rust_patch, 0.68, 0.86 + 0.12 * corrug).astype(np.float32)
    return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.5}


def _greased_rawhide_wrap_pbr(sh_h: int, W: int) -> Dict[str, Any]:
    """Cross-wrapped greased rawhide grip (`metal=0.0, rough=0.44..0.68`) with sweat/wax burnish & deep cordage grooves."""
    v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
    u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
    wrap_a = np.abs(np.sin((v * 11.0 + u * 2.0) * math.pi))
    wrap_b = np.abs(np.sin((v * 11.0 - u * 2.0) * math.pi))
    strap_h = np.maximum(wrap_a, wrap_b)
    crevice = strap_h < 0.32
    grease = 0.5 + 0.5 * np.cos(v * 7.0 * math.pi + u * 4.0)

    c_hi = lin_c("#6e462b")
    c_lo = lin_c("#2e1b10")
    alb = c_lo[None, None, :] * (1.0 - strap_h[..., None]) + c_hi[None, None, :] * strap_h[..., None]
    rgh = np.where(crevice, 0.76, 0.40 + 0.14 * (1.0 - grease)).astype(np.float32)
    hgt = (0.20 + 0.72 * strap_h).astype(np.float32)
    ao = np.where(crevice, 0.48, 0.94).astype(np.float32)
    return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": np.zeros((sh_h, W), np.float32), "height": hgt, "ao": ao, "normal_strength": 3.8}


def build_culvert_cleaver_prop() -> Dict[str, Any]:
    """Build `godot/data/characters/pieces/props/bdt_dust_cloak_culvert_cleaver.glb`:
    Heavy riveted culvert-steel two-edge raider cleaver (`0.78 m`, `y = -0.16 .. +0.62 m`) wrapped in greased rawhide,
    `TEXCOORD_0` + `TEXCOORD_1` (`UV2`) + analytical Lengyel `TANGENT` + 1K (`1024x1024` JPEG Q95 Albedo/Normal + `512x512` ORM) PBR!"""
    prop_id = "bdt_dust_cloak_culvert_cleaver"
    out_dir = GODOT_CHAR_DIR / "pieces" / "props"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / f"{prop_id}.glb"

    m = gnat.NativePropMesh()

    # 1. Greased rawhide cross-wrapped oval grip (`y = -0.130 .. +0.058`, `mat_slot = 2`)
    grip_prof = [
        (-0.132, 0.015, 0.020),
        (-0.095, 0.016, 0.022),
        (-0.045, 0.017, 0.024),
        (0.000,  0.017, 0.023),
        (0.042,  0.016, 0.022),
        (0.060,  0.018, 0.025),
    ]
    m.add_lathe(grip_prof, n_seg=16, mat_slot=2)

    # 2. Riveted culvert-flange ring pommel (`y = -0.162 .. -0.126`, `mat_slot = 1`)
    pommel_ring = [
        (0.0, -0.146 + 0.018 * math.sin(a), 0.020 * math.cos(a))
        for a in np.linspace(0.0, 2.0 * math.pi, 17)
    ]
    _add_swept_tube(m, pommel_ring, [(0.0065, 0.0075)] * 17, mat_slot=1, n_seg=10, cap_ends=False)
    m.add_box((0.0, -0.130, 0.0), (0.016, 0.008, 0.023), mat_slot=1, bevel=0.003)

    # 3. Corrugated culvert-rib crossguard & forward `+Z` knuckle-guard (`y = +0.058 .. +0.084`, `mat_slot = 1`)
    _add_swept_tube(
        m,
        [(0.0, 0.062, -0.052), (0.0, 0.070, 0.0), (0.0, 0.068, 0.056), (0.0, 0.026, 0.064)],
        [(0.014, 0.010), (0.020, 0.014), (0.016, 0.011), (0.011, 0.008)],
        mat_slot=1, n_seg=10,
    )

    # 4. Heavy two-edge culvert-steel raider cleaver blade (`y = +0.074 .. +0.620`, `mat_slot = 0`)
    # Primary forward chopping belly toward `+Z` (knuckle side) + sharpened back-cleaver edge along `-Z`!
    cleaver_stations = [
        (0.074, 0.004, 0.064, 0.0075),
        (0.140, 0.006, 0.074, 0.0080),
        (0.240, 0.010, 0.088, 0.0082),
        (0.350, 0.014, 0.102, 0.0085),
        (0.455, 0.018, 0.114, 0.0082),
        (0.535, 0.020, 0.118, 0.0072),
        (0.588, 0.015, 0.092, 0.0052),
        (0.620, 0.008, 0.018, 0.0018),
    ]
    m.add_blade(cleaver_stations, mat_slot=0)

    # 5. Salvaged culvert lap-plate reinforcement strap & 5 heavy dome-head steel rivets (`mat_slot = 1`)
    m.add_box((0.0, 0.225, -0.006), (0.0098, 0.135, 0.018), mat_slot=1, bevel=0.003)
    for yr in (0.115, 0.170, 0.225, 0.280, 0.335):
        m.add_box((0.0, yr, -0.006), (0.0135, 0.0085, 0.0085), mat_slot=1, bevel=0.0025)
    # Brutalist culvert-flange counterweight lug near upper `-Z` spine (`y = +0.495`)
    m.add_box((0.0, 0.495, -0.032), (0.0092, 0.022, 0.014), mat_slot=1, bevel=0.003)

    slot_materials = [
        {"custom_fn": _culvert_steel_two_edge_pbr},
        {"color": "#7d3d25", "roughness": 0.40, "metallic": 0.86, "pattern": "bandits/shipbreaker-riveted-patchwork", "pat_mix": 0.42},
        {"custom_fn": _greased_rawhide_wrap_pbr},
    ]

    H = W = 1024
    n_slots = len(slot_materials)
    alb = np.zeros((H, W, 3), dtype=np.float32)
    ao_1k = np.ones((H, W), dtype=np.float32)
    rgh_1k = np.full((H, W), 0.5, dtype=np.float32)
    met_1k = np.zeros((H, W), dtype=np.float32)
    nrm = np.dstack([np.zeros((H, W), np.float32), np.zeros((H, W), np.float32), np.ones((H, W), np.float32)])

    band_h = H // n_slots
    for si, sm in enumerate(slot_materials):
        y0 = si * band_h
        y1 = H if si == n_slots - 1 else (si + 1) * band_h
        sh = y1 - y0
        cfn = sm.get("custom_fn")
        if cfn is not None:
            res = cfn(sh, W)
            alb_s = np.clip(res["albedo_lin"].astype(np.float32), 0.0, 1.0)
            rgh_s = np.clip(res["roughness"].astype(np.float32), 0.10, 0.95)
            met_s = np.clip(res["metallic"].astype(np.float32), 0.0, 1.0)
            ao_s = np.clip(res["ao"].astype(np.float32), 0.35, 1.0)
            nrm_s = gnat._sobel_height_to_normal(res["height"].astype(np.float32), float(res.get("normal_strength", 3.3)))
        else:
            col_lin = lin_c(str(sm["color"]))
            met_v = float(sm.get("metallic", 0.85))
            rgh_v = float(sm.get("roughness", 0.42))
            hgt_s, ao_s, _ = gnat._procedural_relief("watered_fluted", sh, W, 0.30, 0.35)
            nrm_s = gnat._sobel_height_to_normal(hgt_s, 3.0)
            alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)
            pat = lib.lfs_load_pattern_pbr(str(sm["pattern"]), size=512) if sm.get("pattern") else None
            if pat is not None:
                palb = gnat._tile_sample_2d(pat["albedo_lin"], sh, W, 2.5, 1.5)
                pnrm = gnat._tile_sample_2d(pat["normal_xyz"], sh, W, 2.5, 1.5)
                prgh = gnat._tile_sample_2d(pat["roughness"], sh, W, 2.5, 1.5)
                mx = float(sm.get("pat_mix", 0.42))
                alb_s = alb_s * (1.0 - mx) + palb * mx
                nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.72)
                rgh_s = np.clip(0.55 * rgh_v + 0.45 * prgh, 0.16, 0.88).astype(np.float32)
            else:
                rgh_s = np.full((sh, W), rgh_v, dtype=np.float32)
            met_s = np.full((sh, W), met_v, dtype=np.float32)

        alb[y0:y1] = alb_s
        ao_1k[y0:y1] = ao_s
        rgh_1k[y0:y1] = rgh_s
        met_1k[y0:y1] = met_s
        nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

    orm_512 = np.dstack([
        0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2]),
        0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2]),
        0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2]),
    ])

    P_all = np.concatenate(m.P, axis=0).astype(np.float32)
    N_all = np.concatenate(m.N, axis=0).astype(np.float32)
    UV_raw = np.concatenate(m.UV, axis=0).astype(np.float32)
    UV2_all = np.concatenate(m.UV2, axis=0).astype(np.float32)
    M_all = np.concatenate(m.MAT_ID, axis=0)
    T_all = np.concatenate(m.T, axis=0).astype(np.uint16)

    UV_all = UV_raw.copy()
    for si in range(n_slots):
        msk = M_all == si
        v0 = (si * band_h + 3.0) / H
        v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 3.0) / H
        UV_all[msk, 1] = v0 + np.clip(UV_raw[msk, 1], 0.0, 1.0) * (v1 - v0)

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
    ai_idx = _put_arr(T_all.reshape(-1), 5123, "SCALAR", 34963)

    images, textures = [], []

    def _put_img(rgb01: np.ndarray, is_srgb: bool, tag: str, subsampling: int = 2, quality: int = 95) -> int:
        vis = np.power(np.clip(rgb01, 0.0, 1.0), 1.0 / 2.2) if is_srgb else np.clip(rgb01, 0.0, 1.0)
        buf = io.BytesIO()
        im = Image.fromarray(np.rint(vis * 255.0).astype(np.uint8), "RGB")
        im.save(buf, "JPEG", quality=quality, subsampling=subsampling, optimize=True)
        raw = buf.getvalue()
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": "image/jpeg", "name": f"{prop_id}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    tx_alb = _put_img(alb, True, "alb", subsampling=2, quality=95)
    tx_orm = _put_img(orm_512, False, "orm", subsampling=0, quality=95)
    tx_nrm = _put_img(nrm, False, "nrm", subsampling=2, quality=95)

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
        "asset": {"version": "2.0", "generator": "Krator Godot-Native 1K Prop Compiler v2"},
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
    out_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )

    return {
        "id": prop_id,
        "label": "Dust-Cloak Riveted Culvert-Steel Two-Edge Raider Cleaver",
        "hand": "R",
        "kind": "sword",
        "glb": f"pieces/props/{prop_id}.glb",
        "grip": "fist",
        "blade": [0.074, 0.620],
        "support": [0.0, -0.10, 0.0, 0.0, -0.10, 0.0],
        "people": "bandits",
        "culture_label": "Bandits & Outlaw Confederacies",
        "subset": "BF-05 Dust-Cloak Arms",
        "godot_native": True,
    }


# ===========================================================================================================
# 4. 1K PBR PORT OF ALL 16 EXISTING `bandits` TIERS (`bdt_m_*` / `bdt_f_*`)
# ===========================================================================================================

def _upgrade_legacy_bandit_part_pbr(gid: str, slot: str, pt: Part) -> None:
    """Attach rich 1K PBR material specs, cultural pattern normals & emissive glass vials to legacy bandit parts."""
    nm = str(getattr(pt, "name", "") or "").lower()
    pnt = dict(getattr(pt, "paint", None) or {})
    pbr_d = dict(getattr(pt, "pbr", None) or {})

    if any(k in nm for k in ("retort_", "carboy", "biogel_vial")):
        pbr_d["emissive"] = "#46eb72" if "biogel" not in nm else "#38e8d8"
        pbr_d["emissive_energy"] = 2.1
        pnt["fabric"] = "glass.moonglass.leaded"
    elif "lantern" in nm:
        pbr_d["emissive"] = "#ffa62b"
        pbr_d["emissive_energy"] = 2.4
        pnt["fabric"] = "glass.moonglass.leaded"
    elif "jubba" in nm or "looted_vest" in nm or "shalwar" in nm:
        pt.custom_pbr_fn = pbr_looted_pelisse_suzani("#8f1d24", "#deb249", salt_rime=0.14)
        pnt["fabric"] = "cloth.silk.slub"
    elif "grenadier_coat" in nm:
        pt.custom_pbr_fn = pbr_scorched_alchemist_retort("#4a2d1b", "#9e9684", "#c4643a", acid_glow=True)
        pnt["fabric"] = "leather.foundry.pigskin"
    elif "alkali_breeches" in nm or "sailcloth_poncho" in nm:
        pbr_d.setdefault("pattern", "desert-bandits/stalker-alkali-patchwork")
        pbr_d.setdefault("pat_albedo_mix", 0.30)
        pbr_d.setdefault("pat_normal_mix", 0.72)
    elif "container_brigandine" in nm or "hulk_duster" in nm:
        pbr_d.setdefault("pattern", "bandits/shipbreaker-riveted-patchwork")
        pbr_d.setdefault("pat_albedo_mix", 0.28)
        pbr_d.setdefault("pat_normal_mix", 0.75)

    pt.paint = pnt
    if pbr_d:
        pt.pbr = pbr_d


def build_legacy_16_bandits_for_sex(sex: str) -> List[Dict[str, Any]]:
    """Port all 16 existing `bandits` tiers (shared lowers/footwear/gloves + 16 tier head/torso/back) to 1K PBR v2."""
    legacy_bdt = importlib.import_module("garments.cultures.bandits")
    compiled_items: List[Dict[str, Any]] = []
    orig_core_asm = core.assemble_garment
    orig_mod_asm = legacy_bdt.assemble_garment

    # Upgrade metal skull-cap helmets (`crimson_agal_helm`, `defaced_galea`, `spiked_pot_helm`) to spherical `forged_skull_bowl`
    spherical_metal_helms = {
        f"bdt_{sex}_crimson_agal_helm",
        f"bdt_{sex}_defaced_galea",
        f"bdt_{sex}_spiked_pot_helm",
    }

    def _intercept_asm(gid: str, label: str, slot: str, culture: str, parts: Any, **kw: Any) -> Dict[str, Any]:
        flat_pts = gnat._flatten_parts(parts)
        if gid in spherical_metal_helms and flat_pts:
            src_paint = getattr(flat_pts[0], "paint", P("iron", 0.04, fabric="metal.steel.hammered"))
            new_bowl = pf.forged_skull_bowl(f"{gid}_sph_bowl", src_paint, f_brow=0.63, f_low=-0.09, ease=0.018, rows=16, n=40)
            flat_pts[0] = new_bowl
            for sub_p in flat_pts[1:]:
                snm = str(getattr(sub_p, "name", ""))
                if snm.endswith(("_spike", "_fin")):
                    base_c = sub_p.P[0].mean(axis=0)
                    p_cr, _ = lib.anchor_on_part([new_bowl], base_c, sink=0.005)
                    sub_p.P = sub_p.P + (p_cr - base_c)[None, None, :]
        for pt in flat_pts:
            _upgrade_legacy_bandit_part_pbr(gid, slot, pt)
        ent = compile_bdt_piece(
            gid=gid,
            label=f"{label} (1K PBR)",
            slot=slot,
            parts=flat_pts,
            covers_hair=bool(kw.get("covers_hair", False)),
            covers_face=bool(kw.get("covers_face", False)),
            legged=bool(kw.get("legged", False)),
            open_torso=bool(kw.get("open_torso", False)),
            role="outlaw",
        )
        compiled_items.append(ent)
        return ent

    with _protect_core_writes(), legacy_bdt._bandit_motif_ctx():
        core.assemble_garment = _intercept_asm
        legacy_bdt.assemble_garment = _intercept_asm
        try:
            legacy_bdt._build_shared_pieces(sex)
            legacy_bdt._build_bandit_tiers(sex)
        finally:
            core.assemble_garment = orig_core_asm
            legacy_bdt.assemble_garment = orig_mod_asm

    return compiled_items


# ===========================================================================================================
# 5. SHARED LAYER-AUDIT GEOMETRY PRIMITIVES FOR THE 4 NEW TIERS & 3 NAMED BOSSES
# ===========================================================================================================

def outside_in_faceplate(
    name: str,
    paint: Any,
    f_top: float = 0.64,
    f_bot: float = -0.06,
    az_max: float = 0.44 * math.pi,
    offset_m: float = 0.0205,
    solid_thick: float = 0.0040,
) -> Tuple[Part, np.ndarray]:
    """Oral-cavity-immune outside-in raycast facial visor/mask (`0.035 < r_skin < 0.195`, `>= +19.5 mm` nose clearance)."""
    hc, fwd, rgt, up, z_bot, z_top, a, _b = pf._skull_basis()
    h_span = max(0.16, z_top - z_bot)
    R_v, C_v = 12, 23
    Q_vis = np.zeros((R_v, C_v, 3), dtype=np.float64)
    az_vals = np.linspace(-az_max, az_max, C_v)
    for ri in range(R_v):
        vf = ri / float(R_v - 1)
        f_cur = f_top * (1.0 - vf) + f_bot * vf
        c_ax = a + up * (f_cur * h_span)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30, bvh=core.BVH)
            r_skin = (0.30 - float(t_in)) if t_in is not None else 0.116
            if not (0.035 < r_skin < 0.195):
                r_skin = 0.116
            nose_arch = 0.006 * math.sin(vf * math.pi) * (math.cos(az) ** 2.4)
            Q_vis[ri, cj] = c_ax + d_r * (r_skin + offset_m + nose_arch)
    sol = pf.solidify_plate_grid(name, Q_vis, paint, ref_origin=hc, thick=solid_thick, rim_lip=0.0016, rigid_joint="Head")
    return sol, Q_vis


def sculpted_chest_plate_over_trunk(
    name: str,
    host_trunk: Part,
    paint: Any,
    z_hi: float,
    z_lo: float,
    ang_span: Tuple[float, float] = (0.56 * math.pi, 1.44 * math.pi),
    clearance: float = 0.0102,
    rows: int = 9,
    cols: int = 24,
) -> Part:
    """Watertight 2-sided `solidify_plate_grid` chest/apron/scrap armor seated cleanly proud over `host_trunk`."""
    surf = lib.dense_surface_pts([host_trunk])
    Q = np.zeros((rows, cols, 3), dtype=np.float64)
    for ri in range(rows):
        vr = ri / float(rows - 1)
        pz = z_hi * (1.0 - vr) + z_lo * vr
        c2 = spine_at(min(pz, core.TOP))[:2]
        zm = np.abs(surf[:, 2] - pz) <= 0.024
        tv = surf[zm] if zm.any() else surf
        tv_d = tv[:, :2] - c2[None, :]
        tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
        for cj, aj in enumerate(np.linspace(ang_span[0], ang_span[1], cols)):
            u_xy = np.array([math.sin(aj), math.cos(aj)])
            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.28)
            r_h = float(tv_r[sec].max()) if sec.any() else 0.145
            Q[ri, cj] = [c2[0] + u_xy[0] * (r_h + clearance), c2[1] + u_xy[1] * (r_h + clearance), pz]
    return pf.solidify_plate_grid(name, Q, paint, ref_origin=spine_at(core.CHEST), thick=0.0042, rim_lip=0.0018, role="band", no_conform=True)


def thigh_scrap_tassets(gid: str, host_legs: Sequence[Part], paint: Any, custom_fn: Any = None) -> List[Part]:
    """UpLeg-weighted 2-sided thigh armor plates seated cleanly below the `UpLeg` hip crease (`+4..5.6 mm` outside breeches)."""
    out: List[Part] = []
    for side_nm, sgn_x, leg_idx in ((L, 1.0, 1), (R, -1.0, 2)):
        hip_j, knee_j = np.asarray(J(side_nm + "UpLeg"), dtype=np.float64), np.asarray(J(side_nm + "Leg"), dtype=np.float64)
        leg_v = host_legs[min(leg_idx, len(host_legs) - 1)].P.reshape(-1, 3)
        R_t, C_t = 7, 10
        Q_t = np.zeros((R_t, C_t, 3), dtype=np.float64)
        z_hi = min(float(hip_j[2]) - 0.058, core.CROTCH + 0.018)
        z_lo = max(float(knee_j[2]) + 0.145, core.CROTCH - 0.215)
        for ri in range(R_t):
            vr = ri / float(R_t - 1)
            pz = z_hi * (1.0 - vr) + z_lo * vr
            t_seg = (float(hip_j[2]) - pz) / max(1e-6, float(hip_j[2] - knee_j[2]))
            c_th = hip_j + (knee_j - hip_j) * min(max(t_seg, 0.0), 1.0)
            zm = np.abs(leg_v[:, 2] - pz) <= 0.026
            sl = leg_v[zm] if zm.any() else leg_v
            edge_taper = 0.0042 if ri in (0, R_t - 1) else 0.0056
            for cj, ang_deg in enumerate(np.linspace(22.0, 84.0, C_t)):
                ar = math.radians(ang_deg)
                u_xy = np.array([sgn_x * math.sin(ar), -math.cos(ar)])
                dv = sl[:, :2] - c_th[:2][None, :]
                dr = np.hypot(dv[:, 0], dv[:, 1])
                sec = (dv @ u_xy) / np.maximum(dr, 1e-6) >= math.cos(0.32)
                r_hit = float(dr[sec].max()) if sec.any() else 0.096
                Q_t[ri, cj] = [c_th[0] + u_xy[0] * (r_hit + edge_taper), c_th[1] + u_xy[1] * (r_hit + edge_taper), pz]
        t_sol = pf.solidify_plate_grid(
            f"{gid}_tasset_{side_nm[0]}", Q_t, paint, ref_origin=hip_j,
            thick=0.0036, rim_lip=0.0014, rigid_joint=side_nm + "UpLeg", role="band", side=side_nm[0], no_conform=True,
        )
        if custom_fn is not None:
            t_sol.custom_pbr_fn = custom_fn
        out.append(t_sol)
    return out


def dorsal_lashing_mat(gid: str, outer_center: np.ndarray, paint: Any, w: float = 0.13, h: float = 0.15) -> Part:
    """Flush `5x7` `closed=False` dorsal lashing-mat patch on the outer face of `dorsal_pack_pad` (`Rule D_back`)."""
    Q = np.zeros((5, 7, 3), dtype=np.float64)
    for ri, vf in enumerate(np.linspace(0.5 * h, -0.5 * h, 5)):
        for cj, uf in enumerate(np.linspace(-0.5 * w, 0.5 * w, 7)):
            arch = 0.003 * math.cos(uf / max(0.5 * w, 1e-4) * 0.5 * math.pi)
            Q[ri, cj] = outer_center + np.array([uf, 0.002 + arch, vf], dtype=np.float64)
    pt = Part(f"{gid}_lash_mat", Q, False, ["body"] * 5, paint, rigid_joint="Spine2", role="drape")
    pt.no_conform = True
    return pt


def cracked_waterskin_parts(prefix: str, host_belt: Part, target: np.ndarray, p_hide: Any, p_brass: Any,
                            size: Tuple[float, float, float] = (0.050, 0.040, 0.098)) -> List[Part]:
    """The Salt-Thirsters' mark (BF-05): a slack goat-hide qirba hung at the belt, split down its belly by a dark,
    salt-rimed fissure, the brass spout still stoppered and a rawhide thong to the belt. Hips-rigid, seated on the belt."""
    p_at, n_at = lib.anchor_on_part([host_belt], target, sink=-0.012)
    n_at = n_at / max(float(np.linalg.norm(n_at)), 1e-6)
    c = p_at + n_at * (0.5 * size[1] - 0.006) + np.array([0.0, 0.0, -0.5 * size[2] + 0.018])
    skin = blob(f"{prefix}_cracked_skin", c, size, p_hide, n=14, rows=7, out=n_at, rigid_joint="Hips")
    skin.no_conform = True
    # the fissure: a jagged line over the skin's outer face, from the shoulder of the bag down to its belly
    crack_pts = []
    for k, (dx, dz) in enumerate(((-0.012, 0.030), (0.004, 0.016), (-0.006, 0.002), (0.009, -0.014), (-0.003, -0.030))):
        tgt = c + n_at * 0.08 + np.array([dx, 0.0, dz])
        p_c, n_c = lib.anchor_on_part([skin], tgt, sink=-0.0015)
        crack_pts.append(p_c)
    crack = lib.capped_tube(f"{prefix}_skin_fissure", crack_pts, 0.0032, 0.0026,
                            P("bdt_crack_dark", 0.02, [B("bottom", 0.0, 0.2, "solid", "bdt_salt_crust")], fabric="leather.buckskin"),
                            n=6, rigid_joint="Hips")
    crack.no_conform = True
    top = c + np.array([0.0, 0.0, 0.5 * size[2] - 0.004])
    spout = lib.capped_tube(f"{prefix}_skin_spout", [top - n_at * 0.004, top + np.array([0.0, 0.0, 0.020])], 0.0085, 0.0070, p_brass, n=8, rigid_joint="Hips")
    spout.no_conform = True
    return [skin, crack, spout]


def lock_dorsal_parts(parts: Sequence[Part]) -> List[Part]:
    out = []
    for p in gnat._flatten_parts(parts):
        p.no_conform = True
        p.role = "drape"
        if not getattr(p, "rigid_joint", None):
            p.rigid_joint = "Spine2"
        out.append(p)
    return out


# ===========================================================================================================
# 6. FOUR NEW CATCH-BOWL / OUTLANDS BASIN RAIDER TIERS (`BF-05` & `BF-07`, SYMMETRIC M/F 1K PBR)
# ===========================================================================================================

def build_4_new_basin_raider_tiers_for_sex(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    """Build all 4 new `BF-05` & `BF-07` outlaw tiers (`bf05_salt_thirster_raider`, `bf05_solta_pan_deserter`,
    `bf07_tin_skull_mimic`, `bf07_godsgate_scrap_sniper`) for sex `s` ('m' or 'f')."""
    items: List[Dict[str, Any]] = []
    outfits: Dict[str, Dict[str, Any]] = {}
    px = f"bdt_{s}"
    a_h, b_h, up_h, bk_h, left_h, _fn, f_eyes_ex, _fb, _fc, _xe = head_landmarks_exact()
    fwd_h = -bk_h

    # -------------------------------------------------------------------------------------------------------
    # TIER 1: `bf05_salt_thirster_raider` (*Dust-Cloaks* / Esper's *Bani Qaht*)
    # Alkali-bleached dust-shroud, slung looted *qirba* waterskins, salt-crusted leather brigandine
    # -------------------------------------------------------------------------------------------------------
    p_dust_cloth = P("bdt_dust_bleached", 0.05, [B("bottom", 0.0, 0.07, "bdt_alkali", "bdt_salt_crust", "bdt_dust_ochre", 0.14)], fabric="cloth.oiled.alkali")
    p_salt_brig = P("bdt_qirba_hide", 0.05, [B("bottom", 0.0, 0.06, "solid", "bdt_salt_crust")], fabric="leather.cuir_bouilli")
    p_rawhide = P("bdt_rawhide_grease", 0.05, [B("top", 0.0, 0.03, "solid", "bdt_tasa_brass")], fabric="leather.buckskin")
    p_brass = P("bdt_tasa_brass", 0.03, fabric="metal.brass")

    # Head: Alkali-bleached dust-shroud hood + outside-in salt-crusted litham veil (`covers_hair=True, covers_face=True`)
    shroud_hd = hood(f"{px}_bf05_shroud_hd", p_dust_cloth, ease=0.028, ease_low=0.044, open_front=0.88, low=-0.18, rows=13, n=36)
    veil_05, Q_v05 = outside_in_faceplate(f"{px}_bf05_dust_veil", p_dust_cloth, f_top=max(f_eyes_ex - 0.05, 0.44), f_bot=-0.06, az_max=0.42 * math.pi, offset_m=0.0195)
    nose_clasp = lib.capped_tube(f"{px}_bf05_veil_bar", [Q_v05[0, 9] + fwd_h * 0.004, Q_v05[0, 11] + fwd_h * 0.006, Q_v05[0, 13] + fwd_h * 0.004], 0.0048, 0.0048, p_brass, n=8, rigid_joint="Head")
    items.append(compile_bdt_piece(f"{px}_bf05_dust_shroud", "Dust-Cloak Alkali-Bleached Shroud & Salt-Litham", "head",
                                   [shroud_hd, veil_05, nose_clasp], covers_hair=True, covers_face=True))

    # Torso: Bleached *Dust-Cloak* tunic + sculpted 2-sided salt-crusted leather brigandine + dust mantle + slung mini qirba flasks
    tr_05 = torso_tube(f"{px}_bf05_tunic", core.TOP - 0.008, core.KNEE + 0.04, 0.024, p_dust_cloth, n=44, rows=20, hang_from=core.WAIST - 0.02, flare=0.11)
    slv_05 = lib.tapered_sleeves(f"{px}_bf05", p_dust_cloth, end="wrist")
    lib.pre_expand_trunk_for_sleeves(tr_05, slv_05)
    brig_05 = sculpted_chest_plate_over_trunk(f"{px}_bf05_salt_brig", tr_05, p_salt_brig, core.TOP - 0.028, core.WAIST + 0.018, ang_span=(0.25 * math.pi, 1.75 * math.pi), clearance=0.0105)
    brig_05.custom_pbr_fn = pbr_salt_crusted_brigandine("#5c3a24", "#ece7dc", "#8c7554", lames=6, salt_amount=0.62)
    shawl_05 = lib.proud_collar_shawl(f"{px}_bf05_dust_mantle", 0.115, p_dust_cloth, [tr_05, brig_05], drop=0.090)
    sash_05 = lib.proud_sash_baldric(f"{px}_bf05_qirba_strap", p_rawhide, [tr_05, brig_05], width=0.056)
    belt_05 = lib.proud_waist_belt(f"{px}_bf05_belt", core.WAIST - 0.034, core.WAIST + 0.030, p_rawhide, [tr_05, brig_05])
    # The band's mark on the left hip (`+X`): the cracked waterskin (W1, 2026-12-14), where W8 hung a whole qirba
    hip_qirba = cracked_waterskin_parts(f"{px}_bf05", belt_05, spine_at(core.WAIST - 0.02) + np.array([0.14, -0.05, -0.03]), p_salt_brig, p_brass)
    torso_05_ent = compile_bdt_piece(f"{px}_bf05_thirster_brigandine", "Salt-Crusted Leather Brigandine & Bleached Dust-Cloak", "torso",
                                     [tr_05, slv_05, brig_05, shawl_05, sash_05, belt_05] + hip_qirba)
    items.append(torso_05_ent)

    # Gloves, Legs, Feet
    items.append(compile_bdt_piece(f"{px}_bf05_rawhide_wraps", "Salt-Stained Rawhide & Canvas Raider Gauntlets", "gloves",
                                   pf.full_gloves(f"{px}_bf05_glv", p_rawhide, p_dust_cloth, f0=0.46, ease=0.015)))
    legs_05, boots_05 = lib.tucked_trousers_and_boots(f"{px}_bf05_legs", f"{px}_bf05_boots", p_dust_cloth, p_rawhide, p_salt_brig, paint_cuff=p_dust_cloth, boot_top=0.42)
    tas_05 = thigh_scrap_tassets(f"{px}_bf05", legs_05, p_salt_brig, custom_fn=pbr_salt_crusted_brigandine("#5c3a24", "#ece7dc", "#8c7554", lames=4))
    items.append(compile_bdt_piece(f"{px}_bf05_alkali_shalwar", "Alkali-Bleached Scrub Breeches & Salt-Crusted Tassets", "legs", legs_05 + tas_05, legged=True))
    items.append(compile_bdt_piece(f"{px}_bf05_sabkha_boots", "Salt-Rimmed Sabkha Scrub Raider Boots", "feet", boots_05))

    # Back: Two-surface dorsal pad + twin slung looted *qirba* goat-hide waterskins w/ brass spigots!
    pad_05, oc_05 = lib.dorsal_pack_pad(f"{px}_bf05_pack", torso_05_ent, p_rawhide, w_pad=0.17, h_pad=0.19)
    mat_05 = dorsal_lashing_mat(f"{px}_bf05_pack", oc_05, p_dust_cloth)
    qirba_l = blob(f"{px}_bf05_qirba_L", oc_05 + np.array([0.052, 0.008, -0.01]), (0.068, 0.056, 0.155), p_salt_brig, n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2")
    qirba_r = blob(f"{px}_bf05_qirba_R", oc_05 + np.array([-0.052, 0.008, 0.01]), (0.068, 0.056, 0.155), p_rawhide, n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2")
    p_spl, _ = lib.anchor_on_part([qirba_l], oc_05 + np.array([0.052, 0.025, 0.09]), sink=0.005)
    p_spr, _ = lib.anchor_on_part([qirba_r], oc_05 + np.array([-0.052, 0.025, 0.11]), sink=0.005)
    spig_l = lib.capped_tube(f"{px}_bf05_spig_L", [p_spl, p_spl + np.array([0.010, 0.008, 0.038])], 0.012, 0.009, p_brass, n=8, rigid_joint="Spine2")
    spig_r = lib.capped_tube(f"{px}_bf05_spig_R", [p_spr, p_spr + np.array([-0.010, 0.008, 0.038])], 0.012, 0.009, p_brass, n=8, rigid_joint="Spine2")
    items.append(compile_bdt_piece(f"{px}_bf05_qirba_twin_pack", "Twin Slung Looted Qirba Waterskins & Rope Harness", "back",
                                   lock_dorsal_parts([pad_05, mat_05, qirba_l, qirba_r, spig_l, spig_r])))

    outfits["bf05_salt_thirster_raider"] = {
        "region": "bf05_salt_thirsters",
        "label": "BF-05 Salt-Thirster Dust-Cloak Raider (Catch-Bowl)",
        "head": f"{px}_bf05_dust_shroud",
        "torso": f"{px}_bf05_thirster_brigandine",
        "gloves": f"{px}_bf05_rawhide_wraps",
        "legs": f"{px}_bf05_alkali_shalwar",
        "feet": f"{px}_bf05_sabkha_boots",
        "back": f"{px}_bf05_qirba_twin_pack",
        "hold": {"R": "bdt_dust_cloak_culvert_cleaver", "L": "bdt_sth_cracked_waterskin"},
    }
    if s == "m":
        outfits["bf05_salt_thirster_raider"]["beard"] = None

    # -------------------------------------------------------------------------------------------------------
    # TIER 2: `bf05_solta_pan_deserter`
    # Shattered iron ankle-shackle cuff, brine-stained *futa* kilt & quilted *sabkha* shoulder-pad, halite pick/cleaver harness
    # -------------------------------------------------------------------------------------------------------
    p_brine_linen = P("bdt_sabkha_brine", 0.06, [B("bottom", 0.0, 0.08, "solid", "bdt_salt_crust")], fabric="cloth.oiled.alkali")
    p_quilt_pad = P("bdt_dust_ochre", 0.05, [B("bottom", 0.0, 0.05, "solid", "bdt_salt_crust")], fabric="cloth.quilted.diamond")
    p_futa = P("bdt_futa_indigo", 0.05, [
        B("bottom", 0.0, 0.14, "stripes", "bdt_salt_crust", "bdt_futa_ecru", 0.08),
        B("top", 0.0, 0.04, "solid", "bdt_rawhide_grease"),
    ], [PN(0.0, 1.0, "stripes", "bdt_futa_ecru", "bdt_futa_indigo", 0.18)], fabric="cloth.cotton.coarse")
    p_shackle = P("bdt_shackle_iron", 0.04, [B("bottom", 0.0, 0.05, "solid", "bdt_oxide_rust")], fabric="metal.iron")

    # Head: Brine-bleached salt-pan headwrap & knotted sweatband (`covers_hair=True, covers_face=False`)
    trb_sd = turban(f"{px}_bf05_pan_wrap", p_brine_linen, wrap_paint=P("bdt_futa_indigo", 0.05, fabric=COTTON), f0=0.60, f1=1.13, bulge=0.030, ease=0.018)
    items.append(compile_bdt_piece(f"{px}_bf05_sabkha_sunwrap", "Solta Brine-Bleached Salt-Raker Sun-Wrap", "head",
                                   [trb_sd], covers_hair=True, covers_face=False))

    # Torso: Brine-stained tunic (`WAIST - 0.052`), heavy quilted *sabkha* shoulder-pad + halite pick/cleaver harness
    tr_sd = torso_tube(f"{px}_bf05_des_tunic", core.TOP - 0.008, core.WAIST - 0.052, 0.023, p_brine_linen, n=42, rows=15)
    slv_sd = lib.tapered_sleeves(f"{px}_bf05_des", p_brine_linen, end="elbow", ease_end=0.012)
    lib.pre_expand_trunk_for_sleeves(tr_sd, slv_sd)
    sabkha_yoke = lib.proud_collar_shawl(f"{px}_bf05_sabkha_yoke", 0.118, p_quilt_pad, [tr_sd], drop=0.095)
    sabkha_pad_L = pf.forged_pauldrons(f"{px}_bf05_sabkha_padL", p_quilt_pad, p_rawhide, sides=(L,), lames=2, haute_piece=False)
    for sp_l in sabkha_pad_L:
        sp_l.paint = p_quilt_pad
    pick_harn = lib.proud_sash_baldric(f"{px}_bf05_pick_harness", p_rawhide, [tr_sd], width=0.062)
    belt_sd = lib.proud_waist_belt(f"{px}_bf05_des_belt", core.WAIST - 0.038, core.WAIST + 0.028, p_rawhide, [tr_sd, pick_harn])
    p_loop, n_loop = lib.anchor_on_part([belt_sd], spine_at(core.WAIST - 0.01) + np.array([-0.145, -0.04, 0.0]), sink=-0.010)
    cleaver_ring = rosette(f"{px}_bf05_cleaver_loop", p_loop, n_loop, np.array([0.0, 0.0, 1.0]), 0.028, p_shackle, n=12, thick=0.010, rigid_joint="Hips")
    cleaver_ring.no_conform = True
    # the band's mark: the cracked waterskin at the left front of the belt (W1)
    sd_mark = cracked_waterskin_parts(f"{px}_bf05_des", belt_sd, spine_at(core.WAIST - 0.02) + np.array([0.12, -0.07, -0.03]), p_rawhide,
                                      P("bdt_tasa_brass", 0.03, fabric="metal.brass"), size=(0.044, 0.036, 0.086))
    torso_sd_ent = compile_bdt_piece(f"{px}_bf05_sabkha_pad_harness", "Quilted Sabkha Shoulder-Pad & Halite Pick/Cleaver Harness", "torso",
                                     [tr_sd, slv_sd, sabkha_yoke, sabkha_pad_L, pick_harn, belt_sd, cleaver_ring] + sd_mark)
    items.append(torso_sd_ent)

    # Gloves: Brine-cured calloused hand-wraps
    items.append(compile_bdt_piece(f"{px}_bf05_brine_callus_wraps", "Brine-Cured Pigskin & Cordage Hand-Wraps", "gloves",
                                   pf.full_gloves(f"{px}_bf05_des_glv", p_quilt_pad, p_rawhide, f0=0.56, ease=0.014)))

    # Legs: Brine-stained striped *futa* kilt (`legged=False`)
    futa_kilt = torso_tube(f"{px}_bf05_futa", core.WAIST - 0.042, core.KNEE + 0.03, 0.025, p_futa, n=42, rows=15, hang_from=core.WAIST - 0.042, flare=0.082)
    items.append(compile_bdt_piece(f"{px}_bf05_brine_futa_kilt", "Brine-Stained Solta Striped Futa Salt-Pan Kilt", "legs",
                                   [futa_kilt], legged=False))

    # Feet: Salt-pan rawhide sandals + sculpted 3D SHATTERED IRON ANKLE-SHACKLE CUFF & broken chain links on Right ankle!
    snd_parts = list(sandal(f"{px}_bf05_des_snd", P("bdt_rawhide_grease", 0.06, fabric="leather.foundry.pigskin"), p_rawhide, guard=False, laces=2))
    r_knee_j, r_ank_j = J("RightLeg"), J("RightFoot")
    shk_a = r_ank_j + (r_knee_j - r_ank_j) * 0.14
    shk_b = r_ank_j + (r_knee_j - r_ank_j) * 0.24
    ank_cuff = pf.limb_tube(f"{px}_bf05_ankle_shackle", shk_b, shk_a, 0.015, p_shackle, n=22, rows=5, ease_end=0.015, bvh=core.BVH, role="band", side="R")
    ank_cuff.rigid_joint = "RightLeg"
    c_lug, _ = lib.anchor_on_part([ank_cuff], shk_a + np.array([-0.052, -0.018, 0.0]), sink=0.004)
    broken_links = lib.capped_tube(f"{px}_bf05_shackle_chain", [c_lug, c_lug + np.array([-0.018, -0.010, -0.032]), c_lug + np.array([-0.014, 0.006, -0.056])], 0.0095, 0.0085, p_shackle, n=8, rigid_joint="RightLeg")
    items.append(compile_bdt_piece(f"{px}_bf05_shackle_sandals", "Salt-Pan Sandals & Shattered Iron Ankle-Shackle Cuff", "feet",
                                   snd_parts + [ank_cuff, broken_links]))

    # Back: Woven halite-panning hod & iron pry-wedge on two-surface dorsal pad
    pad_sd, oc_sd = lib.dorsal_pack_pad(f"{px}_bf05_hod", torso_sd_ent, p_quilt_pad, w_pad=0.16, h_pad=0.18)
    mat_sd = dorsal_lashing_mat(f"{px}_bf05_hod", oc_sd, p_rawhide)
    hod_basket = blob(f"{px}_bf05_hod_bsk", oc_sd + np.array([0.0, 0.008, 0.0]), (0.125, 0.062, 0.175),
                      P("bdt_dust_ochre", 0.06, [B("top", 0.0, 0.05, "solid", "bdt_salt_crust")], fabric="straw.reed.plaited"),
                      n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2")
    pry_w = lib.capped_tube(f"{px}_bf05_pry_wedge", [oc_sd + np.array([-0.062, 0.012, -0.11]), oc_sd + np.array([0.0, 0.014, 0.0]), oc_sd + np.array([0.058, 0.018, 0.13])], 0.013, 0.009, p_shackle, n=8, rigid_joint="Spine2")
    items.append(compile_bdt_piece(f"{px}_bf05_halite_hod_pack", "Solta Woven Halite-Hod Basket & Iron Salt-Wedge", "back",
                                   lock_dorsal_parts([pad_sd, mat_sd, hod_basket, pry_w])))

    outfits["bf05_solta_pan_deserter"] = {
        "region": "bf05_salt_thirsters",
        "label": "BF-05 Solta Salt-Pan Shackle Deserter (Catch-Bowl)",
        "head": f"{px}_bf05_sabkha_sunwrap",
        "torso": f"{px}_bf05_sabkha_pad_harness",
        "gloves": f"{px}_bf05_brine_callus_wraps",
        "legs": f"{px}_bf05_brine_futa_kilt",
        "feet": f"{px}_bf05_shackle_sandals",
        "back": f"{px}_bf05_halite_hod_pack",
        "hold": {"R": "dasri_halite_adze", "L": "dasri_halite_slab"},
    }

    # -------------------------------------------------------------------------------------------------------
    # TIER 3: `bf07_tin_skull_mimic` (*Tin-Skulls*)
    # White-enamel Ancient `Stalker` hull scrap-plates lashed over oiled rags, smeared in amber `machine-wax`
    # anti-scent grease, riveted skull-plate faceplate
    # -------------------------------------------------------------------------------------------------------
    p_stalker_plate = P("bdt_stalker_white", 0.03, [B("bottom", 0.0, 0.06, "solid", "bdt_machine_wax")], fabric="armor.ancient.hex_weave")
    p_stalker_trim = P("bdt_stalker_alloy", 0.03, fabric="metal.steel.brushed")
    p_oiled_rag = P("bdt_oiled_rag", 0.06, [B("bottom", 0.0, 0.06, "solid", "bdt_machine_wax")], fabric="cloth.oilskin.tarred_seams")
    p_wax_glaze = P("bdt_machine_wax", 0.04, fabric="armor.biogel.vat")

    # Head: Spherical `Stalker` hull scrap bowl + riveted skull-plate faceplate w/ nasal cavity & jaw-teeth bars (`covers_hair=True, covers_face=True`)
    ts_bowl = pf.forged_skull_bowl(f"{px}_bf07_ts_bowl", p_stalker_plate, f_brow=0.63, f_low=-0.09, ease=0.0185, rows=16, n=40)
    ts_bowl.custom_pbr_fn = pbr_stalker_white_enamel_wax("#e4e8ee", "#d98b1c", stencil_digits="07")
    ts_face, Q_ts = outside_in_faceplate(f"{px}_bf07_ts_skullplate", p_stalker_plate, f_top=0.66, f_bot=-0.05, az_max=0.43 * math.pi, offset_m=0.0205)
    ts_face.custom_pbr_fn = pbr_stalker_white_enamel_wax("#e4e8ee", "#d98b1c", stencil_digits="  ")
    # Riveted dark eye-slit bars + vertical skull-teeth bars across jaw!
    r_ey = 4
    slit_r = lib.capped_tube(f"{px}_bf07_eye_R", [Q_ts[r_ey, 5] + fwd_h * 0.004, Q_ts[r_ey, 9] + fwd_h * 0.005], 0.0055, 0.0055, P("bdt_stalker_dark", 0.02, fabric="metal.iron"), n=8, rigid_joint="Head")
    slit_l = lib.capped_tube(f"{px}_bf07_eye_L", [Q_ts[r_ey, 13] + fwd_h * 0.005, Q_ts[r_ey, 17] + fwd_h * 0.004], 0.0055, 0.0055, P("bdt_stalker_dark", 0.02, fabric="metal.iron"), n=8, rigid_joint="Head")
    teeth_bars = [
        lib.capped_tube(f"{px}_bf07_tooth_{ci}", [Q_ts[8, ci] + fwd_h * 0.004, Q_ts[11, ci] + fwd_h * 0.004], 0.0042, 0.0038, p_stalker_trim, n=6, rigid_joint="Head")
        for ci in (8, 10, 12, 14)
    ]
    items.append(compile_bdt_piece(f"{px}_bf07_tinskull_helm", "Tin-Skull Riveted Stalker Faceplate & Wax-Smeared Helm", "head",
                                   [ts_bowl, ts_face, slit_r, slit_l] + teeth_bars, covers_hair=True, covers_face=True))

    # Torso: Oiled rags under-tunic + lashed white-enamel `Stalker` hull scrap-plates smeared in amber `machine-wax` (`07` `1.0 - u`!)
    tr_ts = torso_tube(f"{px}_bf07_rags", core.TOP - 0.008, core.WAIST - 0.050, 0.023, p_oiled_rag, n=42, rows=16)
    slv_ts = lib.tapered_sleeves(f"{px}_bf07_ts", p_oiled_rag, end="wrist")
    lib.pre_expand_trunk_for_sleeves(tr_ts, slv_ts)
    scrap_chest = sculpted_chest_plate_over_trunk(f"{px}_bf07_stalker_plates", tr_ts, p_stalker_plate, core.TOP - 0.026, core.WAIST + 0.020, ang_span=(0.30 * math.pi, 1.70 * math.pi), clearance=0.011)
    scrap_chest.custom_pbr_fn = pbr_stalker_white_enamel_wax("#e4e8ee", "#d98b1c", stencil_digits="07")
    pld_ts = pf.forged_pauldrons(f"{px}_bf07_ts_pld", p_stalker_plate, p_stalker_trim, lames=3, haute_piece=True)
    for pp_t in pld_ts:
        pp_t.custom_pbr_fn = pbr_stalker_white_enamel_wax("#e4e8ee", "#e09422", stencil_digits="  ")
    lash_sash = lib.proud_sash_baldric(f"{px}_bf07_ts_lash", p_rawhide, [tr_ts, scrap_chest], width=0.052)
    belt_ts = lib.proud_waist_belt(f"{px}_bf07_ts_belt", core.WAIST - 0.036, core.WAIST + 0.028, p_rawhide, [tr_ts, scrap_chest])
    torso_ts_ent = compile_bdt_piece(f"{px}_bf07_stalker_scrap_rig", "White-Enamel Stalker Hull Scrap-Plates & Amber Machine-Wax Rags", "torso",
                                     [tr_ts, slv_ts, scrap_chest, pld_ts, lash_sash, belt_ts])
    items.append(torso_ts_ent)

    # Gloves, Legs, Feet, Back
    glv_ts = pf.forged_plate_gauntlets(f"{px}_bf07_ts_glv", p_stalker_plate, p_oiled_rag, couter=True, f0=0.44)
    for gp_t in glv_ts:
        if getattr(gp_t, "paint", None) is p_stalker_plate:
            gp_t.custom_pbr_fn = pbr_stalker_white_enamel_wax("#e4e8ee", "#d98b1c", stencil_digits="  ")
    items.append(compile_bdt_piece(f"{px}_bf07_waxed_scrap_splints", "Wax-Smeared Stalker Scrap Forearm Splints & Oiled Mitts", "gloves", glv_ts))

    legs_ts, boots_ts = lib.tucked_trousers_and_boots(f"{px}_bf07_ts_legs", f"{px}_bf07_ts_boots", p_oiled_rag, p_oiled_rag, p_stalker_plate, paint_cuff=p_stalker_trim, boot_top=0.44)
    for bp_t in boots_ts:
        bp_t.custom_pbr_fn = pbr_stalker_white_enamel_wax("#e4e8ee", "#d98b1c", stencil_digits="  ")
    tas_ts = thigh_scrap_tassets(f"{px}_bf07_ts", legs_ts, p_stalker_plate, custom_fn=pbr_stalker_white_enamel_wax("#e4e8ee", "#d98b1c", stencil_digits="  "))
    items.append(compile_bdt_piece(f"{px}_bf07_oiled_rag_breeches", "Grease-Soaked Rag Trousers & Stalker Hull Thigh-Plates", "legs", legs_ts + tas_ts, legged=True))
    items.append(compile_bdt_piece(f"{px}_bf07_stalker_tread_boots", "Salvaged Stalker Actuator-Plate & Oiled-Hide Boots", "feet", boots_ts))

    pad_ts, oc_ts = lib.dorsal_pack_pad(f"{px}_bf07_ts_pack", torso_ts_ent, p_oiled_rag, w_pad=0.17, h_pad=0.19)
    mat_ts = dorsal_lashing_mat(f"{px}_bf07_ts_pack", oc_ts, p_rawhide)
    wax_pot = blob(f"{px}_bf07_wax_drum", oc_ts + np.array([0.0, 0.008, -0.01]), (0.095, 0.062, 0.135), p_wax_glaze, n=14, rows=6, out=BACK_DIR, rigid_joint="Spine2")
    strut_l = lib.capped_tube(f"{px}_bf07_strut_L", [oc_ts + np.array([0.056, 0.008, -0.09]), oc_ts + np.array([0.068, 0.016, 0.03]), oc_ts + np.array([0.082, 0.028, 0.16])], 0.015, 0.010, p_stalker_plate, n=8, rigid_joint="Spine2")
    strut_r = lib.capped_tube(f"{px}_bf07_strut_R", [oc_ts + np.array([-0.056, 0.008, -0.09]), oc_ts + np.array([-0.068, 0.016, 0.03]), oc_ts + np.array([-0.082, 0.028, 0.16])], 0.015, 0.010, p_stalker_plate, n=8, rigid_joint="Spine2")
    strut_l.custom_pbr_fn = strut_r.custom_pbr_fn = pbr_stalker_white_enamel_wax("#e4e8ee", "#d98b1c", stencil_digits="  ")
    items.append(compile_bdt_piece(f"{px}_bf07_wax_grease_pack", "Stalker Servo-Strut Trophy Rack & Machine-Wax Grease Drum", "back",
                                   lock_dorsal_parts([pad_ts, mat_ts, wax_pot, strut_l, strut_r])))

    outfits["bf07_tin_skull_mimic"] = {
        "region": "bf07_tinskulls",
        "label": "BF-07 Tin-Skull Stalker-Mimic Scavenger (The Catch)",
        "head": f"{px}_bf07_tinskull_helm",
        "torso": f"{px}_bf07_stalker_scrap_rig",
        "gloves": f"{px}_bf07_waxed_scrap_splints",
        "legs": f"{px}_bf07_oiled_rag_breeches",
        "feet": f"{px}_bf07_stalker_tread_boots",
        "back": f"{px}_bf07_wax_grease_pack",
        "hold": {"R": "msh_stalker_salvaged_hook_blade", "L": "bdt_tin_skull_wax_pot"},
    }
    if s == "m":
        outfits["bf07_tin_skull_mimic"]["beard"] = None

    # -------------------------------------------------------------------------------------------------------
    # TIER 4: `bf07_godsgate_scrap_sniper`
    # Rime-frosted yak-felt & salvaged Ancient alloy shoulder-pauldron, slit snow-goggles, long-barrel sling
    # -------------------------------------------------------------------------------------------------------
    p_yak_felt = P("bdt_yak_rime", 0.06, [B("bottom", 0.0, 0.07, "solid", "bdt_frost_white")], fabric="cloth.felt.boiled")
    p_yak_fur = P("bdt_yak_rime", 0.06, fabric="fur.yak")

    # Head: Rime-frosted yak-felt mountain hood + sculpted Ancient-alloy horizontal SLIT SNOW-GOGGLES (`covers_hair=True, covers_face=False`)
    sn_hood = hood(f"{px}_bf07_sn_hood", p_yak_felt, ease=0.028, ease_low=0.044, open_front=0.86, low=-0.18, rows=13, n=36)
    sn_hood.custom_pbr_fn = pbr_rime_frosted_yak_felt()
    gog_vis, Q_sg = outside_in_faceplate(f"{px}_bf07_slit_goggles", p_stalker_trim, f_top=min(f_eyes_ex + 0.08, 0.68), f_bot=max(f_eyes_ex - 0.07, 0.44), az_max=0.35 * math.pi, offset_m=0.0205, solid_thick=0.0045)
    # Dark horizontal snow-slit groove bar across the center of the snow-goggle band!
    slit_groove = lib.capped_tube(f"{px}_bf07_snow_slit", [Q_sg[6, 3] + fwd_h * 0.004, Q_sg[6, 11] + fwd_h * 0.005, Q_sg[6, 19] + fwd_h * 0.004], 0.0038, 0.0038, P("bdt_stalker_dark", 0.02, fabric="metal.iron"), n=8, rigid_joint="Head")
    items.append(compile_bdt_piece(f"{px}_bf07_snow_slit_hood", "Rime-Frosted Yak-Felt Hood & Alloy Slit Snow-Goggles", "head",
                                   [sn_hood, gog_vis, slit_groove], covers_hair=True, covers_face=False))

    # Torso: Rime-frosted yak-felt coat + salvaged Ancient white-alloy shoulder-pauldron + long-barrel sling & ammo loops
    tr_sn = torso_tube(f"{px}_bf07_sn_coat", core.TOP - 0.008, core.KNEE + 0.05, 0.025, p_yak_felt, n=44, rows=22, hang_from=core.WAIST - 0.02, flare=0.12)
    tr_sn.custom_pbr_fn = pbr_rime_frosted_yak_felt()
    slv_sn = lib.tapered_sleeves(f"{px}_bf07_sn", p_yak_felt, end="wrist")
    lib.pre_expand_trunk_for_sleeves(tr_sn, slv_sn)
    fur_yoke = lib.proud_collar_shawl(f"{px}_bf07_yak_collar", 0.112, p_yak_fur, [tr_sn], drop=0.088)
    alloy_pld = pf.forged_pauldrons(f"{px}_bf07_alloy_pld", p_stalker_plate, p_stalker_trim, sides=(R,), lames=4, haute_piece=True)
    for ap in alloy_pld:
        ap.custom_pbr_fn = pbr_stalker_white_enamel_wax("#dce2e8", "#d98b1c", stencil_digits="  ")
    rifle_sling = lib.proud_sash_baldric(f"{px}_bf07_barrel_sling", p_rawhide, [tr_sn], width=0.060)
    belt_sn = lib.proud_waist_belt(f"{px}_bf07_sn_belt", core.WAIST - 0.036, core.WAIST + 0.028, p_rawhide, [tr_sn, rifle_sling])
    torso_sn_ent = compile_bdt_piece(f"{px}_bf07_godsgate_sniper_coat", "Rime-Frosted Yak-Felt Coat & Salvaged Ancient Alloy Pauldron", "torso",
                                     [tr_sn, slv_sn, fur_yoke, alloy_pld, rifle_sling, belt_sn])
    items.append(torso_sn_ent)

    items.append(compile_bdt_piece(f"{px}_bf07_frost_trigger_mitts", "High-Pass Yak-Wool & Buckskin Trigger Gauntlets", "gloves",
                                   pf.full_gloves(f"{px}_bf07_sn_glv", p_yak_felt, p_rawhide, f0=0.46, ease=0.015)))
    legs_sn, boots_sn = lib.tucked_trousers_and_boots(f"{px}_bf07_sn_legs", f"{px}_bf07_sn_boots", p_yak_felt, p_rawhide, p_yak_fur, paint_cuff=p_stalker_trim, boot_top=0.44)
    for ls_p in legs_sn:
        ls_p.custom_pbr_fn = pbr_rime_frosted_yak_felt()
    items.append(compile_bdt_piece(f"{px}_bf07_rime_felt_trews", "Rime-Frosted Yak-Felt High-Pass Trews", "legs", legs_sn, legged=True))
    items.append(compile_bdt_piece(f"{px}_bf07_crampon_pass_boots", "Fur-Topped Pass Boots w/ Salvaged Alloy Crampon Straps", "feet", boots_sn))

    # Back: Long-barrel padded yak-felt & Ancient-alloy rifle scabbard + wind-bipod rods
    back_sn = lib.build_quiver_or_case_back(f"{px}_bf07_sling_case", torso_sn_ent, p_yak_felt, p_rawhide, p_stalker_trim, fletch_paint=p_stalker_plate, n_projectiles=2, tilt_x=0.14)
    items.append(compile_bdt_piece(f"{px}_bf07_longbarrel_sling_pack", "Godsgate Long-Barrel Scabbard Sling & Alloy Bipod Rest", "back",
                                   lock_dorsal_parts(back_sn)))

    outfits["bf07_godsgate_scrap_sniper"] = {
        "region": "bf07_tinskulls",
        "label": "BF-07 Godsgate Rime-Felt & Ancient-Scrap Sniper",
        "head": f"{px}_bf07_snow_slit_hood",
        "torso": f"{px}_bf07_godsgate_sniper_coat",
        "gloves": f"{px}_bf07_frost_trigger_mitts",
        "legs": f"{px}_bf07_rime_felt_trews",
        "feet": f"{px}_bf07_crampon_pass_boots",
        "back": f"{px}_bf07_longbarrel_sling_pack",
        "hold": {"R": "relic_sniper_rifle"},
    }

    return items, outfits


# ===========================================================================================================
# 6b. W1 (PLAN-BANDIT-OUTFITS-AND-PROPS.md, 2026-12-14): THE BF-05 AND BF-07 LIEUTENANTS
# ===========================================================================================================

def build_2_lieutenant_tiers_for_sex(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    """The lieutenant rank of the Salt-Thirsters (BF-05) and the Tin-Skulls (BF-07), on the raider kits above:
    `bf05_salt_thirster_lieutenant` (Dry-Tongue's crimson looted mantle over the dust-cloak, a salt-rimed steel casque,
    the cracked waterskin) and `bf07_tin_skull_lieutenant` (the mimic's Stalker plate with dead power cells riveted
    across the chest as rank badges, per kits/tin-skulls/PLAN.md, and a heavier left prow-pauldron)."""
    items: List[Dict[str, Any]] = []
    outfits: Dict[str, Dict[str, Any]] = {}
    px = f"bdt_{s}"
    a_h, b_h, up_h, bk_h, left_h, _fn, f_eyes_ex, _fb, _fc, _xe = head_landmarks_exact()
    fwd_h = -bk_h

    # ---- BF-05 lieutenant --------------------------------------------------------------------------------
    p_dust_cloth = P("bdt_dust_bleached", 0.05, [B("bottom", 0.0, 0.07, "bdt_alkali", "bdt_salt_crust", "bdt_dust_ochre", 0.14)], fabric="cloth.oiled.alkali")
    p_salt_brig = P("bdt_qirba_hide", 0.05, [B("bottom", 0.0, 0.06, "solid", "bdt_salt_crust")], fabric="leather.cuir_bouilli")
    p_rawhide = P("bdt_rawhide_grease", 0.05, [B("top", 0.0, 0.03, "solid", "bdt_tasa_brass")], fabric="leather.buckskin")
    p_brass = P("bdt_tasa_brass", 0.03, fabric="metal.brass")
    p_steel_salt = P("bdt_culvert_steel", 0.04, [B("bottom", 0.0, 0.08, "solid", "bdt_salt_crust")], fabric="metal.steel.hammered")
    p_crim = P("bdt_pelisse_crim", 0.04, [B("bottom", 0.0, 0.10, "bdt_suzani", "bdt_pelisse_gold", "bdt_pelisse_crim", 0.14)], fabric="cloth.silk.shot")

    lt_bowl = pf.forged_skull_bowl(f"{px}_bf05lt_casque", p_steel_salt, f_brow=0.63, f_low=-0.09, ease=0.018, rows=16, n=40)
    lt_bowl.custom_pbr_fn = pbr_salt_crusted_brigandine("#606770", "#ede8de", "#d8a83e", lames=5, salt_amount=0.48)
    lt_wrap = crown_band(f"{px}_bf05lt_dustwrap", p_dust_cloth, f0=0.58, f1=0.80, ease=0.026, flare=0.008, rows=6, n=40)
    lt_wrap.rigid_joint = "Head"
    veil_lt, Q_vl = outside_in_faceplate(f"{px}_bf05lt_veil", p_dust_cloth, f_top=max(f_eyes_ex - 0.05, 0.44), f_bot=-0.06, az_max=0.42 * math.pi, offset_m=0.0195)
    items.append(compile_bdt_piece(f"{px}_bf05lt_casque_veil", "Salt-Thirster Lieutenant's Salt-Rimed Casque & Dust-Litham", "head",
                                   [lt_bowl, lt_wrap, veil_lt], covers_hair=True, covers_face=True))

    tr_lt = torso_tube(f"{px}_bf05lt_tunic", core.TOP - 0.008, core.KNEE + 0.04, 0.024, p_dust_cloth, n=44, rows=20, hang_from=core.WAIST - 0.02, flare=0.11)
    slv_lt = lib.tapered_sleeves(f"{px}_bf05lt", p_dust_cloth, end="wrist")
    lib.pre_expand_trunk_for_sleeves(tr_lt, slv_lt)
    brig_lt = sculpted_chest_plate_over_trunk(f"{px}_bf05lt_brig", tr_lt, p_salt_brig, core.TOP - 0.028, core.WAIST + 0.018, ang_span=(0.25 * math.pi, 1.75 * math.pi), clearance=0.0105)
    brig_lt.custom_pbr_fn = pbr_salt_crusted_brigandine("#5c3a24", "#ece7dc", "#8c7554", lames=6, salt_amount=0.55)
    # the lieutenant's rank: a looted crimson-and-gold mantle over the shoulders, the boss's own colours
    mantle_lt = lib.proud_collar_shawl(f"{px}_bf05lt_crimson_mantle", 0.128, p_crim, [tr_lt, brig_lt], drop=0.104)
    mantle_lt.custom_pbr_fn = pbr_looted_pelisse_suzani("#8f1d24", "#deb249", salt_rime=0.30)
    belt_lt = lib.proud_waist_belt(f"{px}_bf05lt_belt", core.WAIST - 0.036, core.WAIST + 0.032, p_rawhide, [tr_lt, brig_lt])
    mark_lt = cracked_waterskin_parts(f"{px}_bf05lt", belt_lt, spine_at(core.WAIST - 0.02) + np.array([0.13, -0.06, -0.03]), p_salt_brig, p_brass)
    torso_lt_ent = compile_bdt_piece(f"{px}_bf05lt_crimson_mantle_brig", "Salt-Thirster Lieutenant's Crimson Looted Mantle & Salt Brigandine", "torso",
                                     [tr_lt, slv_lt, brig_lt, mantle_lt, belt_lt] + mark_lt)
    items.append(torso_lt_ent)
    items.append(compile_bdt_piece(f"{px}_bf05lt_brass_vambraces", "Salt-Thirster Lieutenant's Brass-Scale Vambraces", "gloves",
                                   pf.forged_plate_gauntlets(f"{px}_bf05lt_glv", p_brass, p_rawhide, couter=True, f0=0.44)))
    legs_lt, boots_lt = lib.tucked_trousers_and_boots(f"{px}_bf05lt_legs", f"{px}_bf05lt_boots", p_dust_cloth, p_rawhide, p_salt_brig, paint_cuff=p_brass, boot_top=0.43)
    tas_lt = thigh_scrap_tassets(f"{px}_bf05lt", legs_lt, p_salt_brig, custom_fn=pbr_salt_crusted_brigandine("#5c3a24", "#ece7dc", "#8c7554", lames=4))
    items.append(compile_bdt_piece(f"{px}_bf05lt_salt_tasset_breeches", "Salt-Thirster Lieutenant's Breeches & Salt Tassets", "legs", legs_lt + tas_lt, legged=True))
    items.append(compile_bdt_piece(f"{px}_bf05lt_brass_cuff_boots", "Salt-Thirster Lieutenant's Brass-Cuffed Sabkha Boots", "feet", boots_lt))
    pad_lt, oc_lt = lib.dorsal_pack_pad(f"{px}_bf05lt_pack", torso_lt_ent, p_rawhide, w_pad=0.17, h_pad=0.19)
    mat_lt = dorsal_lashing_mat(f"{px}_bf05lt_pack", oc_lt, p_dust_cloth)
    cask_lt = lib.capped_tube(f"{px}_bf05lt_toll_cask", [oc_lt + np.array([-0.085, 0.030, 0.02]), oc_lt + np.array([0.085, 0.030, 0.02])], 0.048, 0.048, p_salt_brig, n=16, rigid_joint="Spine2")
    hoop_l = rosette(f"{px}_bf05lt_hoop_L", oc_lt + np.array([0.062, 0.030, 0.02]), np.array([1.0, 0.0, 0.0]), BACK_DIR, 0.051, p_brass, n=16, thick=0.009, rigid_joint="Spine2")
    hoop_r = rosette(f"{px}_bf05lt_hoop_R", oc_lt + np.array([-0.062, 0.030, 0.02]), np.array([-1.0, 0.0, 0.0]), BACK_DIR, 0.051, p_brass, n=16, thick=0.009, rigid_joint="Spine2")
    items.append(compile_bdt_piece(f"{px}_bf05lt_toll_cask_pack", "Salt-Thirster Lieutenant's Brass-Hooped Toll-Water Cask", "back",
                                   lock_dorsal_parts([pad_lt, mat_lt, cask_lt, hoop_l, hoop_r])))
    outfits["bf05_salt_thirster_lieutenant"] = {
        "region": "bf05_salt_thirsters",
        "label": "BF-05 Salt-Thirster Lieutenant (Dry-Tongue's Crimson)",
        "head": f"{px}_bf05lt_casque_veil",
        "torso": f"{px}_bf05lt_crimson_mantle_brig",
        "gloves": f"{px}_bf05lt_brass_vambraces",
        "legs": f"{px}_bf05lt_salt_tasset_breeches",
        "feet": f"{px}_bf05lt_brass_cuff_boots",
        "back": f"{px}_bf05lt_toll_cask_pack",
        "hold": {"R": "bdt_dust_cloak_culvert_cleaver", "L": "bdt_sth_cracked_waterskin"},
    }
    if s == "m":
        outfits["bf05_salt_thirster_lieutenant"]["beard"] = None

    # ---- BF-07 lieutenant --------------------------------------------------------------------------------
    p_stalker_plate = P("bdt_stalker_white", 0.03, [B("bottom", 0.0, 0.06, "solid", "bdt_machine_wax")], fabric="armor.ancient.hex_weave")
    p_stalker_trim = P("bdt_stalker_alloy", 0.03, fabric="metal.steel.brushed")
    p_oiled_rag = P("bdt_oiled_rag", 0.06, [B("bottom", 0.0, 0.06, "solid", "bdt_machine_wax")], fabric="cloth.oilskin.tarred_seams")
    p_dead_cell = P("bdt_dead_cell", 0.02, [B("top", 0.0, 0.22, "solid", "bdt_stalker_alloy")], fabric="metal.enamel.scoured")
    wax_fn = pbr_stalker_white_enamel_wax("#e4e8ee", "#d98b1c", stencil_digits="  ")

    ts_bowl = pf.forged_skull_bowl(f"{px}_bf07lt_bowl", p_stalker_plate, f_brow=0.63, f_low=-0.09, ease=0.0185, rows=16, n=40, medial_comb=0.0035)
    ts_bowl.custom_pbr_fn = pbr_stalker_white_enamel_wax("#e4e8ee", "#d98b1c", stencil_digits="07")
    ts_face, Q_ts = outside_in_faceplate(f"{px}_bf07lt_skullplate", p_stalker_plate, f_top=0.66, f_bot=-0.05, az_max=0.43 * math.pi, offset_m=0.0205)
    ts_face.custom_pbr_fn = wax_fn
    slit_r = lib.capped_tube(f"{px}_bf07lt_eye_R", [Q_ts[4, 5] + fwd_h * 0.004, Q_ts[4, 9] + fwd_h * 0.005], 0.0055, 0.0055, P("bdt_stalker_dark", 0.02, fabric="metal.iron"), n=8, rigid_joint="Head")
    slit_l = lib.capped_tube(f"{px}_bf07lt_eye_L", [Q_ts[4, 13] + fwd_h * 0.005, Q_ts[4, 17] + fwd_h * 0.004], 0.0055, 0.0055, P("bdt_stalker_dark", 0.02, fabric="metal.iron"), n=8, rigid_joint="Head")
    # a dead cell set in the brow: the rank read at the face
    brow_cell = lib.capped_tube(f"{px}_bf07lt_brow_cell", [Q_ts[1, 9] + fwd_h * 0.006, Q_ts[1, 13] + fwd_h * 0.006], 0.0075, 0.0075, p_dead_cell, n=10, rigid_joint="Head")
    items.append(compile_bdt_piece(f"{px}_bf07lt_cell_helm", "Tin-Skull Lieutenant's Stalker Faceplate & Dead-Cell Brow", "head",
                                   [ts_bowl, ts_face, slit_r, slit_l, brow_cell], covers_hair=True, covers_face=True))

    tr_ts = torso_tube(f"{px}_bf07lt_rags", core.TOP - 0.008, core.WAIST - 0.050, 0.023, p_oiled_rag, n=42, rows=16)
    slv_ts = lib.tapered_sleeves(f"{px}_bf07lt", p_oiled_rag, end="wrist")
    lib.pre_expand_trunk_for_sleeves(tr_ts, slv_ts)
    scrap_chest = sculpted_chest_plate_over_trunk(f"{px}_bf07lt_plates", tr_ts, p_stalker_plate, core.TOP - 0.026, core.WAIST + 0.020, ang_span=(0.30 * math.pi, 1.70 * math.pi), clearance=0.011)
    scrap_chest.custom_pbr_fn = pbr_stalker_white_enamel_wax("#e4e8ee", "#d98b1c", stencil_digits="07")
    pld_big = pf.forged_pauldrons(f"{px}_bf07lt_prow_L", p_stalker_plate, p_stalker_trim, sides=(L,), lames=4, haute_piece=True, ease=0.026)
    pld_small = pf.forged_pauldrons(f"{px}_bf07lt_cuff_R", p_stalker_trim, p_stalker_plate, sides=(R,), lames=2, haute_piece=False, ease=0.022)
    for pp_t in pld_big + pld_small:
        pp_t.custom_pbr_fn = wax_fn
    # the rank badges: a row of dead power cells riveted across the chest, dull and dark (they no longer glow)
    cells: List[Part] = []
    for k_c, x_c in enumerate((-0.060, -0.030, 0.0, 0.030, 0.060)):
        p_c, n_c = lib.anchor_on_part([scrap_chest], chest_front(core.CHEST + 0.045, 0.025, x=x_c), sink=-0.004)
        cyl = lib.capped_tube(f"{px}_bf07lt_cell_{k_c}", [p_c + np.array([0.0, 0.0, -0.022]) + n_c * 0.007, p_c + np.array([0.0, 0.0, 0.022]) + n_c * 0.007],
                              0.0085, 0.0085, p_dead_cell, n=10, rigid_joint="Spine2")
        cyl.no_conform = True
        cells.append(cyl)
    belt_ts = lib.proud_waist_belt(f"{px}_bf07lt_belt", core.WAIST - 0.036, core.WAIST + 0.028, p_rawhide, [tr_ts, scrap_chest])
    torso_ts_ent = compile_bdt_piece(f"{px}_bf07lt_dead_cell_rig", "Tin-Skull Lieutenant's Stalker Plates & Dead-Cell Rank Badges", "torso",
                                     [tr_ts, slv_ts, scrap_chest, pld_big, pld_small, belt_ts] + cells)
    items.append(torso_ts_ent)
    glv_ts = pf.forged_plate_gauntlets(f"{px}_bf07lt_glv", p_stalker_plate, p_oiled_rag, couter=True, f0=0.44)
    for gp_t in glv_ts:
        if getattr(gp_t, "paint", None) is p_stalker_plate:
            gp_t.custom_pbr_fn = wax_fn
    items.append(compile_bdt_piece(f"{px}_bf07lt_scrap_splints", "Tin-Skull Lieutenant's Wax-Smeared Stalker Splints", "gloves", glv_ts))
    legs_ts, boots_ts = lib.tucked_trousers_and_boots(f"{px}_bf07lt_legs", f"{px}_bf07lt_boots", p_oiled_rag, p_oiled_rag, p_stalker_plate, paint_cuff=p_stalker_trim, boot_top=0.44)
    for bp_t in boots_ts:
        bp_t.custom_pbr_fn = wax_fn
    tas_ts = thigh_scrap_tassets(f"{px}_bf07lt", legs_ts, p_stalker_plate, custom_fn=wax_fn)
    items.append(compile_bdt_piece(f"{px}_bf07lt_rag_breeches", "Tin-Skull Lieutenant's Rag Trousers & Stalker Thigh-Plates", "legs", legs_ts + tas_ts, legged=True))
    items.append(compile_bdt_piece(f"{px}_bf07lt_tread_boots", "Tin-Skull Lieutenant's Stalker Actuator-Plate Boots", "feet", boots_ts))
    pad_ts, oc_ts = lib.dorsal_pack_pad(f"{px}_bf07lt_pack", torso_ts_ent, p_oiled_rag, w_pad=0.17, h_pad=0.19)
    mat_ts = dorsal_lashing_mat(f"{px}_bf07lt_pack", oc_ts, p_rawhide)
    wax_pot = blob(f"{px}_bf07lt_wax_drum", oc_ts + np.array([0.0, 0.008, -0.03]), (0.090, 0.060, 0.120), P("bdt_machine_wax", 0.04, fabric="armor.biogel.vat"), n=14, rows=6, out=BACK_DIR, rigid_joint="Spine2")
    fin = horn(f"{px}_bf07lt_sensor_fin", [oc_ts + np.array([0.0, 0.012, 0.04]), oc_ts + np.array([0.0, 0.030, 0.14]), oc_ts + np.array([0.0, 0.044, 0.24])], 0.020, 0.005, p_stalker_plate, n=10, rows=8, rigid_joint="Spine2")
    fin.custom_pbr_fn = wax_fn
    items.append(compile_bdt_piece(f"{px}_bf07lt_fin_pack", "Tin-Skull Lieutenant's Stalker Sensor-Fin & Wax Drum", "back",
                                   lock_dorsal_parts([pad_ts, mat_ts, wax_pot, fin])))
    outfits["bf07_tin_skull_lieutenant"] = {
        "region": "bf07_tinskulls",
        "label": "BF-07 Tin-Skull Lieutenant (Dead-Cell Badges)",
        "head": f"{px}_bf07lt_cell_helm",
        "torso": f"{px}_bf07lt_dead_cell_rig",
        "gloves": f"{px}_bf07lt_scrap_splints",
        "legs": f"{px}_bf07lt_rag_breeches",
        "feet": f"{px}_bf07lt_tread_boots",
        "back": f"{px}_bf07lt_fin_pack",
        "hold": {"R": "msh_stalker_salvaged_hook_blade", "L": "bdt_ts_dead_cell_badge"},
    }
    if s == "m":
        outfits["bf07_tin_skull_lieutenant"]["beard"] = None
    return items, outfits


# ===========================================================================================================
# 7. THREE NAMED BANDIT FACTION BOSSES (`share: 0.0` STRICTLY LAST IN `bandits`, SYMMETRIC M/F 1K PBR)
# ===========================================================================================================

def build_3_bandit_bosses_for_sex(s: str) -> Tuple[List[Dict[str, Any]], Dict[str, Dict[str, Any]]]:
    """Build all 3 Named Bandit Faction Bosses (`boss_dry_tongue_bf05`, `boss_cracked_davo_bf06`,
    `boss_unit_zero_nine_bf07`) for sex `s` ('m' or 'f')."""
    items: List[Dict[str, Any]] = []
    boss_outfits: Dict[str, Dict[str, Any]] = {}
    px = f"bdt_{s}"
    a_h, b_h, up_h, bk_h, left_h, _fn, f_eyes_ex, _fb, _fc, _xe = head_landmarks_exact()
    fwd_h = -bk_h

    # -------------------------------------------------------------------------------------------------------
    # BOSS 1: `boss_dry_tongue_bf05` ("Dry-Tongue", Boss of `BF-05` Salt-Thirsters)
    # Layered crimson-trimmed looted merchant pelisse over salt-encrusted scale hauberk,
    # the cracked waterskin at the belt (W1), `bdt_dust_cloak_culvert_cleaver`
    # -------------------------------------------------------------------------------------------------------
    p_salt_scale = P("bdt_culvert_steel", 0.04, [B("bottom", 0.0, 0.08, "solid", "bdt_salt_crust")], fabric="armor.scale.squamata")
    p_pelisse = P("bdt_pelisse_crim", 0.04, [B("bottom", 0.0, 0.09, "bdt_suzani", "bdt_pelisse_gold", "bdt_pelisse_crim", 0.14)], fabric="cloth.silk.shot")
    p_tasa_brass = P("bdt_tasa_brass", 0.02, fabric="metal.brass")
    p_rawhide = P("bdt_rawhide_grease", 0.05, [B("top", 0.0, 0.03, "solid", "bdt_tasa_brass")], fabric="leather.cuir_bouilli")

    # Head: Salt-crusted steel-and-brass desert kulah casque wrapped in looted crimson-and-gold silk turban coil (`covers_hair=True, covers_face=False`)
    dt_bowl = pf.forged_skull_bowl(f"{px}_drytongue_casque", p_salt_scale, f_brow=0.63, f_low=-0.09, ease=0.018, rows=16, n=40)
    dt_bowl.custom_pbr_fn = pbr_salt_crusted_brigandine("#606770", "#ede8de", "#d8a83e", lames=5, salt_amount=0.52)
    dt_turban = crown_band(f"{px}_drytongue_agal", p_pelisse, f0=0.60, f1=0.84, ease=0.026, flare=0.008, rows=6, n=40)
    dt_turban.rigid_joint = "Head"
    dt_turban.custom_pbr_fn = pbr_looted_pelisse_suzani("#8f1d24", "#deb249", salt_rime=0.22)
    p_horn_c, n_horn_c = lib.anchor_on_part([dt_turban], a_h + (b_h - a_h) * 0.72 + fwd_h * 0.13, sink=-0.003)
    dt_crest = rosette(f"{px}_drytongue_medallion", p_horn_c, n_horn_c, left_h, 0.025, p_tasa_brass, n=12, thick=0.009, rigid_joint="Head")
    items.append(compile_bdt_piece(f"{px}_boss_drytongue_helm", "Dry-Tongue Salt-Crusted Kulah & Crimson Merchant Turban", "head",
                                   [dt_bowl, dt_turban, dt_crest], covers_hair=True, covers_face=False, role="important_npc"))

    # Torso: Single-wall salt-encrusted scale hauberk + 2-sided sculpted open-front crimson-trimmed looted merchant pelisse + the cracked waterskin at the belt
    haub_dt = torso_tube(f"{px}_drytongue_hauberk", core.TOP - 0.008, core.KNEE + 0.03, 0.024, p_salt_scale, n=46, rows=22, hang_from=core.WAIST - 0.02, flare=0.10)
    haub_dt.custom_pbr_fn = pbr_salt_crusted_brigandine("#586068", "#eee9df", "#d8a83e", lames=8, salt_amount=0.58)
    slv_dt = lib.tapered_sleeves(f"{px}_drytongue", p_pelisse, end="wrist")
    for s_p in slv_dt:
        s_p.custom_pbr_fn = pbr_looted_pelisse_suzani("#8f1d24", "#deb249", salt_rime=0.28)
    lib.pre_expand_trunk_for_sleeves(haub_dt, slv_dt)

    # Open-front layered crimson-trimmed looted merchant pelisse flanks (`left` & `right` front/back coat panels leaving scale hauberk visible down sternum!)
    pel_left = sculpted_chest_plate_over_trunk(f"{px}_drytongue_pelisse_L", haub_dt, p_pelisse, core.TOP - 0.024, core.CROTCH + 0.03, ang_span=(-0.10 * math.pi, 0.86 * math.pi), clearance=0.0115, rows=12, cols=20)
    pel_right = sculpted_chest_plate_over_trunk(f"{px}_drytongue_pelisse_R", haub_dt, p_pelisse, core.TOP - 0.024, core.CROTCH + 0.03, ang_span=(1.14 * math.pi, 2.10 * math.pi), clearance=0.0115, rows=12, cols=20)
    pel_left.custom_pbr_fn = pel_right.custom_pbr_fn = pbr_looted_pelisse_suzani("#8f1d24", "#deb249", salt_rime=0.40)

    collar_dt = lib.proud_collar_shawl(f"{px}_drytongue_collar", 0.120, P("bdt_pelisse_crim", 0.05, [B("bottom", 0.0, 0.04, "solid", "bdt_pelisse_gold")], fabric="cloth.velvet.cut"), [haub_dt, pel_left, pel_right], drop=0.095)
    belt_dt = lib.proud_waist_belt(f"{px}_drytongue_belt", core.WAIST - 0.038, core.WAIST + 0.034, p_rawhide, [haub_dt, pel_left, pel_right])

    # The band's mark (PLAN-BANDIT-OUTFITS-AND-PROPS.md 2.3, the 2026-12-14 ruling): a CRACKED WATERSKIN hung empty at the
    # right front of the belt, not the brass trophy cups W8 gave him. A slack goat-hide qirba, its split a dark
    # salt-rimed fissure down the belly, the brass spout still stoppered.
    cracked_skin = cracked_waterskin_parts(f"{px}_drytongue", belt_dt, spine_at(core.WAIST - 0.022) + np.array([-0.118, -0.092, -0.035]), P("bdt_qirba_hide", 0.05, [B("bottom", 0.0, 0.10, "solid", "bdt_salt_crust")], fabric="leather.buckskin"), p_tasa_brass)

    torso_dt_ent = compile_bdt_piece(f"{px}_boss_drytongue_pelisse", "Crimson Looted Merchant Pelisse over Salt-Encrusted Scale Hauberk & the Cracked Waterskin", "torso",
                                     [haub_dt, slv_dt, pel_left, pel_right, collar_dt, belt_dt] + cracked_skin, role="important_npc")
    items.append(torso_dt_ent)

    items.append(compile_bdt_piece(f"{px}_boss_drytongue_vambraces", "Salt-Crusted Brass-Scale Vambraces & Crimson Gauntlets", "gloves",
                                   pf.forged_plate_gauntlets(f"{px}_dt_glv", p_tasa_brass, p_pelisse, couter=True, f0=0.42), role="important_npc"))
    legs_dt, boots_dt = lib.tucked_trousers_and_boots(f"{px}_dt_legs", f"{px}_dt_boots", p_pelisse, p_rawhide, p_pelisse, paint_cuff=p_tasa_brass, boot_top=0.45)
    for lp_d in legs_dt:
        lp_d.custom_pbr_fn = pbr_looted_pelisse_suzani("#781820", "#deb249", salt_rime=0.45)
    tas_dt = thigh_scrap_tassets(f"{px}_dt", legs_dt, p_salt_scale, custom_fn=pbr_salt_crusted_brigandine("#586068", "#eee9df", "#d8a83e", lames=4))
    items.append(compile_bdt_piece(f"{px}_boss_drytongue_shalwar", "Plundered Silk Breeches & Salt-Scale Tassets", "legs", legs_dt + tas_dt, legged=True, role="important_npc"))
    items.append(compile_bdt_piece(f"{px}_boss_drytongue_boots", "Crimson-Cuffed Alkali-Rimed Raider Warlord Boots", "feet", boots_dt, role="important_npc"))

    pad_dt, oc_dt = lib.dorsal_pack_pad(f"{px}_dt_pack", torso_dt_ent, p_rawhide, w_pad=0.18, h_pad=0.20)
    mat_dt = dorsal_lashing_mat(f"{px}_dt_pack", oc_dt, p_pelisse)
    cask_dt = lib.capped_tube(f"{px}_dt_water_cask", [oc_dt + np.array([-0.10, 0.032, 0.02]), oc_dt + np.array([0.10, 0.032, 0.02])], 0.056, 0.056, p_rawhide, n=16, rigid_joint="Spine2")
    hoop_l = rosette(f"{px}_dt_hoop_L", oc_dt + np.array([0.075, 0.032, 0.02]), np.array([1.0, 0.0, 0.0]), BACK_DIR, 0.059, p_tasa_brass, n=16, thick=0.010, rigid_joint="Spine2")
    hoop_r = rosette(f"{px}_dt_hoop_R", oc_dt + np.array([-0.075, 0.032, 0.02]), np.array([-1.0, 0.0, 0.0]), BACK_DIR, 0.059, p_tasa_brass, n=16, thick=0.010, rigid_joint="Spine2")
    items.append(compile_bdt_piece(f"{px}_boss_drytongue_trophy_pack", "Dry-Tongue Brass-Bound Tribute Water-Cask Pack", "back",
                                   lock_dorsal_parts([pad_dt, mat_dt, cask_dt, hoop_l, hoop_r]), role="important_npc"))

    dt_rec: Dict[str, Any] = {
        "type": "important_npc", "char_type": "important_npc", "role": "important_npc",
        "primary_sex": "male",
        "region": "bf05_salt_thirsters",
        "label": "\"Dry-Tongue\" · Chieftain of the BF-05 Salt-Thirsters",
        "head": f"{px}_boss_drytongue_helm",
        "torso": f"{px}_boss_drytongue_pelisse",
        "gloves": f"{px}_boss_drytongue_vambraces",
        "legs": f"{px}_boss_drytongue_shalwar",
        "feet": f"{px}_boss_drytongue_boots",
        "back": f"{px}_boss_drytongue_trophy_pack",
        "hold": {"R": "bdt_dust_cloak_culvert_cleaver", "L": "qirba_waterskin"},
        "ancestry": {"african": 0.35, "asian": 0.30, "caucasian": 0.35},
        "skin": ["#9e6c46"],
        "hair_colors": ["#2b2018"],
        "eye_colors": ["#6e5a2e"],
        "morph": {"age": 0.54, "muscle": 0.68, "weight": 0.22, "proportion": 0.54},
    }
    if s == "m":
        dt_rec["beard"] = "beard_s4_05_wavy_wedge"
    boss_outfits["boss_dry_tongue_bf05"] = dt_rec

    # -------------------------------------------------------------------------------------------------------
    # BOSS 2: `boss_cracked_davo_bf06` (Cracked Davo, Boss of `BF-06` Glass-Eaters; W8's "Cracked Retort" renamed 2026-12-14)
    # Scorched Locus asbestos/leather alchemist apron, copper condenser-coil shoulder rig, cracked quartz-lens gas hood
    # -------------------------------------------------------------------------------------------------------
    p_asbestos = P("bdt_asbestos_pale", 0.05, [B("bottom", 0.0, 0.06, "solid", "bdt_char_leather")], fabric="cloth.canvas.duck.army")
    p_char_lth = P("bdt_char_leather", 0.05, [B("bottom", 0.0, 0.06, "solid", "bdt_retort_copper")], fabric="leather.foundry.pigskin")
    p_copper = P("bdt_retort_copper", 0.03, fabric="metal.bronze")
    p_quartz = P("bdt_quartz_cyan", 0.02, fabric="glass.moonglass.leaded")
    p_vitriol = P("bdt_vitriol_glow", 0.02, fabric="glass.moonglass.leaded")

    # Head: Scorched Locus asbestos hood + copper respirator mask + CRACKED QUARTZ-LENS GAS GOGGLES (`covers_hair=True, covers_face=True`)
    cr_hood = hood(f"{px}_davo_hood", p_asbestos, ease=0.028, ease_low=0.046, open_front=0.88, low=-0.20, rows=13, n=36)
    cr_hood.custom_pbr_fn = pbr_scorched_alchemist_retort("#2e2018", "#aba493", "#c4643a", acid_glow=False)
    cr_mask, Q_cr = outside_in_faceplate(f"{px}_davo_gasmask", p_char_lth, f_top=0.66, f_bot=-0.06, az_max=0.43 * math.pi, offset_m=0.0205)
    # Twin copper goggle bezels + glowing quartz lenses (Right lens split by a jagged amber fracture bar!)
    lens_parts: List[Part] = []
    for cj_idx, tg_l, is_cracked in ((7, "R", True), (15, "L", False)):
        c_ey = Q_cr[4, cj_idx] + fwd_h * 0.005
        bez = rosette(f"{px}_davo_bez_{tg_l}", c_ey, fwd_h, left_h, 0.024, p_copper, n=12, thick=0.012, rigid_joint="Head")
        lns = rosette(f"{px}_davo_lens_{tg_l}", c_ey + fwd_h * 0.006, fwd_h, left_h, 0.018, p_quartz, n=12, thick=0.006, rigid_joint="Head")
        lns.pbr = {"emissive": "#ff9d2e" if is_cracked else "#4ef075", "emissive_energy": 2.3}
        lens_parts.extend([bez, lns])
        if is_cracked:
            crack_bar = lib.capped_tube(f"{px}_davo_crack_scar", [c_ey + fwd_h * 0.010 - left_h * 0.016 - up_h * 0.014, c_ey + fwd_h * 0.011 + left_h * 0.004, c_ey + fwd_h * 0.010 + left_h * 0.015 + up_h * 0.015], 0.0028, 0.0028, p_copper, n=6, rigid_joint="Head")
            lens_parts.append(crack_bar)
    snout_c = Q_cr[9, 11] + fwd_h * 0.018
    filter_can = blob(f"{px}_davo_snout", snout_c, (0.036, 0.040, 0.045), p_copper, n=12, rows=6, out=fwd_h, rigid_joint="Head")
    # The crack across his face (question 7's default): a copper-brazed fissure over the mask from the left brow,
    # through the cracked right lens's bezel, down to the right of the jaw, the name he is known by
    face_crack_pts = [Q_cr[r_c, c_c] + fwd_h * 0.0042 for r_c, c_c in ((1, 15), (2, 13), (3, 12), (4, 10), (6, 8), (7, 7), (9, 6), (10, 5))]
    face_crack = lib.capped_tube(f"{px}_davo_face_crack", face_crack_pts, 0.0030, 0.0024, p_copper, n=6, rigid_joint="Head")
    face_crack.no_conform = True
    items.append(compile_bdt_piece(f"{px}_boss_davo_gashood", "Cracked Davo's Cracked Quartz-Lens Gas Hood & Copper Respirator", "head",
                                   [cr_hood, cr_mask, filter_can, face_crack] + lens_parts, covers_hair=True, covers_face=True, role="important_npc"))

    # Torso: Charred foundry coat + sculpted 2-sided SCORCHED LOCUS ASBESTOS/LEATHER ALCHEMIST APRON + COPPER CONDENSER-COIL SHOULDER RIG!
    tr_cr = torso_tube(f"{px}_davo_coat", core.TOP - 0.008, core.KNEE + 0.04, 0.030, p_char_lth, n=44, rows=20, hang_from=core.WAIST + 0.015, flare=0.165)
    for ri_c in range(tr_cr.P.shape[0]):
        z_rc = float(tr_cr.P[ri_c, :, 2].mean())
        if z_rc < core.WAIST + 0.02:
            t_hc = min(1.0, max(0.0, (core.WAIST + 0.02 - z_rc) / max(1e-4, core.WAIST + 0.02 - (core.CROTCH - 0.04))))
            s_hc = t_hc * t_hc * (3.0 - 2.0 * t_hc)
            c_spc = spine_at(min(max(z_rc, core.CROTCH), core.TOP))[:2]
            dvc = tr_cr.P[ri_c, :, :2] - c_spc[None, :]
            drc = np.maximum(np.hypot(dvc[:, 0], dvc[:, 1]), 1e-6)[:, None]
            tr_cr.P[ri_c, :, :2] += (dvc / drc) * (0.026 * s_hc)
    slv_cr = lib.tapered_sleeves(f"{px}_davo", p_char_lth, end="wrist")
    lib.pre_expand_trunk_for_sleeves(tr_cr, slv_cr)
    apron_cr = sculpted_chest_plate_over_trunk(f"{px}_davo_asbestos_apron", tr_cr, p_asbestos, core.TOP - 0.030, core.KNEE + 0.06, ang_span=(0.66 * math.pi, 1.34 * math.pi), clearance=0.0115, rows=13, cols=20)
    apron_cr.custom_pbr_fn = pbr_scorched_alchemist_retort("#362318", "#aba493", "#c4643a", acid_glow=True)

    # Helical 3D copper condenser-coil rig over Left (`+X`) shoulder & upper chest + brass pressure gauge!
    coil_pts = []
    for k_c in range(15):
        tc = k_c / 14.0
        ang_c = tc * 3.0 * 2.0 * math.pi
        tgt_c = np.array([
            0.065 + 0.048 * math.sin(tc * math.pi),
            -0.12 * math.cos((tc - 0.5) * math.pi),
            core.SHOULDER + 0.012 - 0.11 * abs(tc - 0.5),
        ], dtype=np.float64)
        p_surf_c, n_surf_c = lib.anchor_on_part([tr_cr, apron_cr], tgt_c, sink=-0.010)
        coil_pts.append(p_surf_c + n_surf_c * (0.006 * (1.0 + math.cos(ang_c))) + np.array([0.0, 0.0, 0.008 * math.sin(ang_c)]))
    copper_coil = lib.capped_tube(f"{px}_davo_condenser_coil", coil_pts, 0.0095, 0.0095, p_copper, n=8, rigid_joint="Spine2")
    copper_coil.no_conform = True
    pld_cr_R = pf.forged_pauldrons(f"{px}_davo_pldR", p_copper, p_char_lth, sides=(R,), lames=3, haute_piece=False)
    p_gauge, n_gauge = lib.anchor_on_part([apron_cr], chest_front(core.CHEST + 0.03, 0.028, x=-0.055), sink=-0.005)
    gauge_r = rosette(f"{px}_davo_gauge", p_gauge, n_gauge, np.array([1.0, 0.0, 0.0]), 0.024, p_tasa_brass, n=12, thick=0.010, rigid_joint="Spine2")
    gauge_r.no_conform = True
    belt_cr = lib.proud_waist_belt(f"{px}_davo_belt", core.WAIST - 0.036, core.WAIST + 0.032, p_char_lth, [tr_cr, apron_cr])

    torso_cr_ent = compile_bdt_piece(f"{px}_boss_davo_coil_apron", "Cracked Davo's Scorched Locus Asbestos Alchemist Apron & Copper Condenser-Coil Rig", "torso",
                                     [tr_cr, slv_cr, apron_cr, copper_coil, pld_cr_R, gauge_r, belt_cr], role="important_npc")
    items.append(torso_cr_ent)

    items.append(compile_bdt_piece(f"{px}_boss_davo_asbestos_gauntlets", "Cracked Davo's Scorched Mineral-Asbestos & Copper-Riveted Acid Gauntlets", "gloves",
                                   pf.full_gloves(f"{px}_cr_glv", p_asbestos, p_char_lth, f0=0.44, ease=0.015, knuckle_paint=p_copper), role="important_npc"))
    legs_cr, boots_cr = lib.tucked_trousers_and_boots(f"{px}_cr_legs", f"{px}_cr_boots", p_char_lth, p_char_lth, p_asbestos, paint_cuff=p_copper, boot_top=0.44)
    tas_cr = thigh_scrap_tassets(f"{px}_cr", legs_cr, p_asbestos, custom_fn=pbr_scorched_alchemist_retort("#362318", "#aba493", "#c4643a", acid_glow=True))
    items.append(compile_bdt_piece(f"{px}_boss_davo_scorched_breeches", "Cracked Davo's Acid-Scorched Foundry Breeches & Asbestos Thigh-Guards", "legs", legs_cr + tas_cr, legged=True, role="important_npc"))
    items.append(compile_bdt_piece(f"{px}_boss_davo_foundry_boots", "Cracked Davo's Copper-Buckled Acid-Proof Locus Foundry Boots", "feet", boots_cr, role="important_npc"))

    # Back: Twin fractional distillation retorts (intact glowing green + wire-bound glowing amber cracked retort) + gooseneck coil
    pad_cr, oc_cr = lib.dorsal_pack_pad(f"{px}_cr_pack", torso_cr_ent, p_char_lth, w_pad=0.18, h_pad=0.20)
    mat_cr = dorsal_lashing_mat(f"{px}_cr_pack", oc_cr, p_asbestos)
    ret_l = blob(f"{px}_cr_retort_L", oc_cr + np.array([0.052, 0.010, -0.01]), (0.068, 0.060, 0.165), p_vitriol, n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2")
    ret_l.pbr = {"emissive": "#4ef075", "emissive_energy": 2.4}
    ret_r = blob(f"{px}_cr_retort_R", oc_cr + np.array([-0.052, 0.010, -0.01]), (0.068, 0.060, 0.165), P("bdt_amber_crack", 0.02, [B("top", 0.0, 0.18, "stripes", "bdt_retort_copper", "bdt_amber_crack", 0.06)], fabric="glass.moonglass.leaded"), n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2")
    ret_r.pbr = {"emissive": "#ff9d2e", "emissive_energy": 2.5}
    p_sw_l, _ = lib.anchor_on_part([ret_l], oc_cr + np.array([0.052, 0.022, 0.10]), sink=0.005)
    p_sw_r, _ = lib.anchor_on_part([ret_r], oc_cr + np.array([-0.052, 0.022, 0.10]), sink=0.005)
    swan_arc = lib.capped_tube(f"{px}_cr_swan_neck", [p_sw_l, 0.5 * (p_sw_l + p_sw_r) + np.array([0.0, 0.014, 0.048]), p_sw_r], 0.012, 0.012, p_copper, n=10, rigid_joint="Spine2")
    items.append(compile_bdt_piece(f"{px}_boss_davo_alembic_rig", "Cracked Davo's Twin Fractional Naphtha Carboys & Copper Gooseneck Alembic", "back",
                                   lock_dorsal_parts([pad_cr, mat_cr, ret_l, ret_r, swan_arc]), role="important_npc"))

    cr_rec: Dict[str, Any] = {
        "type": "important_npc", "char_type": "important_npc", "role": "important_npc",
        "primary_sex": "male",
        "region": "bf06_glasseaters",
        "label": "Cracked Davo · Boss of the BF-06 Glass-Eaters",
        "head": f"{px}_boss_davo_gashood",
        "torso": f"{px}_boss_davo_coil_apron",
        "gloves": f"{px}_boss_davo_asbestos_gauntlets",
        "legs": f"{px}_boss_davo_scorched_breeches",
        "feet": f"{px}_boss_davo_foundry_boots",
        "back": f"{px}_boss_davo_alembic_rig",
        "hold": {"R": "bdt_naphtha_fire_pot"},
        "ancestry": {"asian": 0.45, "caucasian": 0.35, "african": 0.20},
        "skin": ["#c7966c"],
        "hair_colors": ["#181412"],
        "eye_colors": ["#4a5a3a"],
        "morph": {"age": 0.42, "muscle": 0.56, "weight": 0.15, "proportion": 0.52},
    }
    if s == "m":
        cr_rec["beard"] = None
    boss_outfits["boss_cracked_davo_bf06"] = cr_rec

    # -------------------------------------------------------------------------------------------------------
    # BOSS 3: `boss_unit_zero_nine_bf07` ("Unit Zero-Nine", Boss of `BF-07` Tin-Skulls)
    # Asymmetric white-alloy `Stalker` carapace cuirass + glowing cyan optic-sensor trophy mask smeared with golden `machine-wax`
    # -------------------------------------------------------------------------------------------------------
    p_u09_white = P("bdt_stalker_white", 0.02, [B("bottom", 0.0, 0.06, "solid", "bdt_wax_amber_hi")], fabric="armor.ancient.hex_weave")
    p_u09_alloy = P("bdt_stalker_alloy", 0.03, fabric="metal.steel.brushed")
    p_u09_cyan = P("bdt_optic_cyan", 0.01, fabric="glass.moonglass.leaded")
    p_oiled_rag = P("bdt_oiled_rag", 0.05, [B("bottom", 0.0, 0.05, "solid", "bdt_wax_amber_hi")], fabric="cloth.oilskin.tarred_seams")

    # Head: White-alloy `Stalker` cranial shell + glowing CYAN OPTIC-SENSOR TROPHY MASK smeared w/ golden `machine-wax` (`covers_hair=True, covers_face=True`)
    u9_bowl = pf.forged_skull_bowl(f"{px}_u09_cranial", p_u09_white, f_brow=0.63, f_low=-0.09, ease=0.0185, rows=16, n=40, medial_comb=0.0035)
    u9_bowl.custom_pbr_fn = pbr_stalker_white_enamel_wax("#eaedf2", "#eab026", stencil_digits="09", cyan_optic=True)
    u9_mask, Q_u9 = outside_in_faceplate(f"{px}_u09_optic_mask", p_u09_white, f_top=0.68, f_bot=-0.06, az_max=0.44 * math.pi, offset_m=0.0215)
    u9_mask.custom_pbr_fn = pbr_stalker_white_enamel_wax("#eaedf2", "#eab026", stencil_digits="  ", cyan_optic=True)

    # Tri-optic `Stalker` sensor cluster (large central cyclops telemetry eye + twin flanking targeter optics in glowing cyan!)
    optics_u9: List[Part] = []
    for cj_o, r_o, rad_o, tg_o in ((11, 4, 0.022, "C"), (6, 5, 0.014, "R"), (16, 5, 0.014, "L")):
        c_op = Q_u9[r_o, cj_o] + fwd_h * 0.005
        housing = rosette(f"{px}_u09_housing_{tg_o}", c_op, fwd_h, left_h, rad_o + 0.005, p_u09_alloy, n=12, thick=0.012, rigid_joint="Head")
        eye_gem = rosette(f"{px}_u09_optic_{tg_o}", c_op + fwd_h * 0.006, fwd_h, left_h, rad_o, p_u09_cyan, n=12, thick=0.007, rigid_joint="Head")
        eye_gem.pbr = {"emissive": "#38f2ff", "emissive_energy": 2.9}
        optics_u9.extend([housing, eye_gem])
    items.append(compile_bdt_piece(f"{px}_boss_unit09_mask", "Unit Zero-Nine Glowing Cyan Stalker Optic-Sensor Trophy Mask", "head",
                                   [u9_bowl, u9_mask] + optics_u9, covers_hair=True, covers_face=True, role="important_npc"))

    # Torso: ASYMMETRIC WHITE-ALLOY `STALKER` CARAPACE CUIRASS (`09` `1.0 - u`!) + oversized Left Stalker prow-pauldron & golden `machine-wax`
    cuir_u9, ov_fn_u9 = pf.forged_cuirass(f"{px}_u09_cuir", p_u09_white, trim_paint=p_u09_alloy, style="gothic", plackart=True)
    cuir_u9.custom_pbr_fn = pbr_stalker_white_enamel_wax("#eaedf2", "#eab026", stencil_digits="09", cyan_optic=True)
    slv_u9 = lib.tapered_sleeves(f"{px}_u09", p_oiled_rag, end="wrist")
    lib.pre_expand_trunk_for_sleeves(cuir_u9, slv_u9)
    ov_u9 = ov_fn_u9(cuir_u9)
    for op_u in ov_u9:
        op_u.custom_pbr_fn = pbr_stalker_white_enamel_wax("#eaedf2", "#eab026", stencil_digits="  ", cyan_optic=False)

    gor_u9 = pf.forged_gorget(f"{px}_u09_gorget", p_u09_white, p_u09_alloy, [cuir_u9], width=0.118, drop=0.088)
    for gp_u in gor_u9:
        gp_u.custom_pbr_fn = pbr_stalker_white_enamel_wax("#eaedf2", "#eab026", stencil_digits="  ")

    # Asymmetric pauldrons: massive Left (`+X`, 5-lame haute-piece Stalker carapace prow) vs compact Right (`-X`, 2-lame servo cuff)
    pld_u9_L = pf.forged_pauldrons(f"{px}_u09_prow_L", p_u09_white, p_u09_alloy, sides=(L,), lames=5, haute_piece=True, ease=0.027)
    pld_u9_R = pf.forged_pauldrons(f"{px}_u09_servo_R", p_u09_alloy, p_u09_white, sides=(R,), lames=2, haute_piece=False, ease=0.022)
    for pl_p in pld_u9_L + pld_u9_R:
        pl_p.custom_pbr_fn = pbr_stalker_white_enamel_wax("#eaedf2", "#eab026", stencil_digits="  ", cyan_optic=True)

    # Central glowing cyan Stalker core-cell inlaid at sternum (`|x| = 0` snapped at `+5 mm`)
    p_core_c, n_core_c = lib.anchor_on_part([cuir_u9], chest_front(core.CHEST + 0.028, 0.025, x=0.0), sink=-0.005)
    core_bez = rosette(f"{px}_u09_core_bez", p_core_c, n_core_c, np.array([1.0, 0.0, 0.0]), 0.028, p_u09_alloy, n=12, thick=0.010, rigid_joint="Spine2")
    core_gem = rosette(f"{px}_u09_core_gem", p_core_c + n_core_c * 0.005, n_core_c, np.array([1.0, 0.0, 0.0]), 0.018, p_u09_cyan, n=12, thick=0.006, rigid_joint="Spine2")
    core_gem.pbr = {"emissive": "#38f2ff", "emissive_energy": 2.8}
    core_bez.no_conform = core_gem.no_conform = True
    belt_u9 = lib.proud_waist_belt(f"{px}_u09_belt", core.WAIST - 0.038, core.WAIST + 0.032, P("bdt_wax_amber_hi", 0.04, fabric="leather.cuir_bouilli"), [cuir_u9] + ov_u9)

    torso_u9_ent = compile_bdt_piece(f"{px}_boss_unit09_cuirass", "Asymmetric White-Alloy Stalker Carapace Cuirass Smeared w/ Golden Machine-Wax", "torso",
                                     [cuir_u9, slv_u9, ov_u9, gor_u9, pld_u9_L, pld_u9_R, core_bez, core_gem, belt_u9], role="important_npc")
    items.append(torso_u9_ent)

    glv_u9 = pf.forged_plate_gauntlets(f"{px}_u09_glv", p_u09_white, p_oiled_rag, couter=True, f0=0.40)
    for gp9 in glv_u9:
        if getattr(gp9, "paint", None) is p_u09_white:
            gp9.custom_pbr_fn = pbr_stalker_white_enamel_wax("#eaedf2", "#eab026", stencil_digits="  ")
    items.append(compile_bdt_piece(f"{px}_boss_unit09_gauntlets", "Unit Zero-Nine Stalker Actuator Gauntlets", "gloves", glv_u9, role="important_npc"))

    legs_u9, _ = lib.tucked_trousers_and_boots(f"{px}_u09_legs", f"{px}_u09_bt_tmp", p_oiled_rag, p_oiled_rag, p_u09_white, boot_top=0.42)
    tas_u9 = thigh_scrap_tassets(f"{px}_u09", legs_u9, p_u09_white, custom_fn=pbr_stalker_white_enamel_wax("#eaedf2", "#eab026", stencil_digits="  "))
    items.append(compile_bdt_piece(f"{px}_boss_unit09_greave_breeches", "Oiled Rag Breeches & Wax-Smeared Stalker Carapace Tassets", "legs", legs_u9 + tas_u9, legged=True, role="important_npc"))

    sabatons_u9 = pf.forged_greaves_and_sabatons(f"{px}_u09_sab", p_u09_white, trim_paint=p_u09_alloy, boot_leather_paint=p_oiled_rag, poleyn=True, sabatons=True)
    for sb_p in sabatons_u9:
        if getattr(sb_p, "paint", None) is p_u09_white:
            sb_p.custom_pbr_fn = pbr_stalker_white_enamel_wax("#eaedf2", "#eab026", stencil_digits="  ")
    items.append(compile_bdt_piece(f"{px}_boss_unit09_sabatons", "Unit Zero-Nine Stalker Carapace Greaves & Sabatons", "feet", sabatons_u9, role="important_npc"))

    # Back: Dorsal `Stalker` telemetry sensor-fin pylons + glowing cyan capacitor core + golden `machine-wax` reliquary
    pad_u9, oc_u9 = lib.dorsal_pack_pad(f"{px}_u09_pack", torso_u9_ent, p_oiled_rag, w_pad=0.18, h_pad=0.20)
    mat_u9 = dorsal_lashing_mat(f"{px}_u09_pack", oc_u9, p_u09_alloy)
    p_pyl_l, _ = lib.anchor_on_part([pad_u9], oc_u9 + np.array([0.058, 0.008, -0.04]), sink=0.004)
    p_pyl_r, _ = lib.anchor_on_part([pad_u9], oc_u9 + np.array([-0.058, 0.008, -0.04]), sink=0.004)
    pylon_l = horn(f"{px}_u09_pylon_L", [p_pyl_l, p_pyl_l + np.array([0.028, 0.022, 0.12]), p_pyl_l + np.array([0.052, 0.036, 0.24])], 0.022, 0.006, p_u09_white, n=10, rows=8, rigid_joint="Spine2")
    pylon_r = horn(f"{px}_u09_pylon_R", [p_pyl_r, p_pyl_r + np.array([-0.028, 0.022, 0.12]), p_pyl_r + np.array([-0.052, 0.036, 0.24])], 0.022, 0.006, p_u09_white, n=10, rows=8, rigid_joint="Spine2")
    pylon_l.custom_pbr_fn = pylon_r.custom_pbr_fn = pbr_stalker_white_enamel_wax("#eaedf2", "#eab026", stencil_digits="  ", cyan_optic=True)
    d_core = rosette(f"{px}_u09_dorsal_node", oc_u9 + np.array([0.0, 0.012, 0.03]), BACK_DIR, np.array([1.0, 0.0, 0.0]), 0.042, p_u09_cyan, n=12, thick=0.020, rigid_joint="Spine2")
    d_core.pbr = {"emissive": "#38f2ff", "emissive_energy": 2.7}
    wax_urn = blob(f"{px}_u09_wax_urn", oc_u9 + np.array([0.0, 0.010, -0.06]), (0.068, 0.052, 0.075), P("bdt_wax_amber_hi", 0.03, fabric="armor.biogel.vat"), n=12, rows=6, out=BACK_DIR, rigid_joint="Spine2")
    items.append(compile_bdt_piece(f"{px}_boss_unit09_pylon_pack", "Stalker Dorsal Telemetry Pylons & Golden Machine-Wax Reliquary", "back",
                                   lock_dorsal_parts([pad_u9, mat_u9, pylon_l, pylon_r, d_core, wax_urn]), role="important_npc"))

    u9_rec: Dict[str, Any] = {
        "type": "important_npc", "char_type": "important_npc", "role": "important_npc",
        "primary_sex": "male",
        "region": "bf07_tinskulls",
        "label": "\"Unit Zero-Nine\" · High Mimic-Lord of the BF-07 Tin-Skulls",
        "head": f"{px}_boss_unit09_mask",
        "torso": f"{px}_boss_unit09_cuirass",
        "gloves": f"{px}_boss_unit09_gauntlets",
        "legs": f"{px}_boss_unit09_greave_breeches",
        "feet": f"{px}_boss_unit09_sabatons",
        "back": f"{px}_boss_unit09_pylon_pack",
        "hold": {"R": "msh_stalker_salvaged_hook_blade", "L": "bdt_tin_skull_wax_pot"},
        "ancestry": {"caucasian": 0.40, "asian": 0.40, "african": 0.20},
        "skin": ["#e0be9e"],
        "hair_colors": ["#181412"],
        "eye_colors": ["#4e6a80"],
        "morph": {"age": 0.48, "muscle": 0.72, "weight": 0.26, "proportion": 0.56},
    }
    if s == "m":
        u9_rec["beard"] = None
    boss_outfits["boss_unit_zero_nine_bf07"] = u9_rec

    return items, boss_outfits


# ===========================================================================================================
# 8. COMPLETE `bandits` PEOPLE ASSEMBLY, PARALLEL `ProcessPoolExecutor(max_workers=6)` & STRICT AUDIT
# ===========================================================================================================

NEW_4_TIER_SHARES: List[Tuple[str, float]] = [
    ("bf05_salt_thirster_raider", 0.050000),
    ("bf05_solta_pan_deserter",   0.050000),
    ("bf07_tin_skull_mimic",      0.050000),
    ("bf07_godsgate_scrap_sniper", 0.050000),
    # W1: the lieutenants, one in about a dozen of the band
    ("bf05_salt_thirster_lieutenant", 0.010000),
    ("bf07_tin_skull_lieutenant",     0.010000),
]

# W0 (PLAN-BANDIT-OUTFITS-AND-PROPS.md 2.1): a band's members are bodied by their home people (KChar.home_people)
BODY_FROM: Dict[str, Any] = {
    "bf05_salt_thirster_raider":     [["dasri", 0.5], ["catch_twins_caravaneers", 0.5]],
    "bf05_solta_pan_deserter":       [["dasri", 0.5], ["catch_twins_caravaneers", 0.5]],
    "bf05_salt_thirster_lieutenant": [["dasri", 0.5], ["catch_twins_caravaneers", 0.5]],
    "bf07_tin_skull_mimic":          "catch_twins_caravaneers",
    "bf07_godsgate_scrap_sniper":    "catch_twins_caravaneers",
    "bf07_tin_skull_lieutenant":     "catch_twins_caravaneers",
    # W2 (BF-06): the legacy Glass-Eater raider tier is bodied by the band's home people too
    "bf_retort_raider":              "yuni",
}

BOSS_ZERO_TIERS: List[Tuple[str, str]] = [
    ("boss_dry_tongue_bf05",     "Dry-Tongue · Chieftain of the BF-05 Salt-Thirsters"),
    ("boss_cracked_davo_bf06",   "Cracked Davo · Boss of the BF-06 Glass-Eaters"),
    ("boss_unit_zero_nine_bf07", "Unit Zero-Nine · High Mimic-Lord of the BF-07 Tin-Skulls"),
]

STALE_FEMALE_W8_BOSSES: List[Dict[str, str]] = [
    {"people_id": "bandits", "sex": "female", "tier_id": tid}
    for tid, _ in BOSS_ZERO_TIERS
]

FACE_COVERED_LEGACY_BANDITS = {
    "db_aral_salt_stalker",
    "ac_dune_ambusher",
    "ih_broken_stair_footpad",
    "hp_godsgate_toll_taker",
    "bf_retort_raider",
    "bf_fume_gang",
    "bf_unsacrificed",
}


def assemble_complete_bandits_people(
    new4_m: Dict[str, Dict[str, Any]],
    new4_f: Dict[str, Dict[str, Any]],
    boss_m: Dict[str, Dict[str, Any]],
) -> Dict[str, Any]:
    """Read `peoples.json["bandits"]` (read-only!), preserve all 16 existing tiers, append the 4 new `BF-05`/`BF-07`
    tiers (`sum(positive shares) == 1.000000`), and place all 3 male-only `0.0`-share Bosses strictly LAST!"""
    base_doc = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))
    ppl = next(copy.deepcopy(p) for p in base_doc["peoples"] if p.get("id") == "bandits")

    # Suppress male beard poke-through on masked legacy tiers
    for tid_fc in FACE_COVERED_LEGACY_BANDITS:
        if tid_fc in ppl["outfits"]["male"]:
            ppl["outfits"]["male"][tid_fc]["beard"] = None

    pos_old = [[str(t), float(w)] for t, w in ppl["tiers"] if float(w) > 0.0]
    zero_old = [[str(t), 0.0] for t, w in ppl["tiers"] if float(w) <= 0.0 and str(t) not in boss_m]

    new_sum = sum(w for _, w in NEW_4_TIER_SHARES)  # 0.220000
    old_sum = sum(w for _, w in pos_old)            # 1.000000
    scale_old = (1.0 - new_sum) / old_sum

    combined_pos = [[tid, w * scale_old] for tid, w in pos_old] + [[tid, w] for tid, w in NEW_4_TIER_SHARES]
    q6 = Decimal("0.000001")
    dec_shares = [Decimal(str(w)).quantize(q6, rounding=ROUND_HALF_UP) for _, w in combined_pos]
    diff = Decimal("1.000000") - sum(dec_shares)
    max_idx = max(range(len(dec_shares)), key=lambda idx: dec_shares[idx])
    dec_shares[max_idx] += diff
    assert sum(dec_shares) == Decimal("1.000000"), f"Positive shares != 1.000000: {sum(dec_shares)}"

    final_pos = [[combined_pos[i][0], float(dec_shares[i])] for i in range(len(combined_pos))]
    final_zero = zero_old + [[tid, 0.0] for tid, _ in BOSS_ZERO_TIERS]
    ppl["tiers"] = final_pos + final_zero

    t_labels = ppl.setdefault("tier_labels", {})
    for tid, _ in NEW_4_TIER_SHARES:
        t_labels[tid] = new4_m[tid]["label"]
        ppl["outfits"]["male"][tid] = new4_m[tid]
        ppl["outfits"]["female"][tid] = new4_f[tid]
        if tid in BODY_FROM:
            ppl["outfits"]["male"][tid]["body_from"] = BODY_FROM[tid]
            ppl["outfits"]["female"][tid]["body_from"] = BODY_FROM[tid]
    for tid, bf in BODY_FROM.items():
        for sx in ("male", "female"):
            if tid in ppl["outfits"][sx]:
                ppl["outfits"][sx][tid]["body_from"] = bf
    for tid, lbl in BOSS_ZERO_TIERS:
        t_labels[tid] = lbl
        boss_m[tid]["label"] = lbl
        ppl["outfits"]["male"][tid] = boss_m[tid]
        ppl["outfits"]["female"].pop(tid, None)

    assert len(ppl.get("hair", [])) > 0, "hair array must never be empty!"
    ppl["godot_native"] = True
    return ppl


def run_strict_bandits_audit(
    people_entry: Dict[str, Any],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
    props_list: Sequence[Dict[str, Any]],
) -> None:
    """Verify 100% PBR maps, < 350 KB average garment size, `bdt_*` prefix isolation, and `merge_native_overlay.py` compatibility."""
    # 1. Verify weapon prop `bdt_dust_cloak_culvert_cleaver.glb`
    assert len(props_list) == 1 and props_list[0]["id"] == "bdt_dust_cloak_culvert_cleaver"
    pr = props_list[0]
    p_glb = GODOT_CHAR_DIR / pr["glb"]
    assert p_glb.exists() and p_glb.stat().st_size > 8192, f"Missing/tiny cleaver GLB: {p_glb}"
    jp, bp = glbio.read_glb(p_glb.read_bytes())
    prim_p = jp["meshes"][0]["primitives"][0]
    for req_attr in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1"):
        assert req_attr in prim_p["attributes"], f"Missing {req_attr} on {pr['id']}"
    mat_p = jp["materials"][0]
    assert "baseColorTexture" in mat_p["pbrMetallicRoughness"]
    assert "metallicRoughnessTexture" in mat_p["pbrMetallicRoughness"]
    assert "normalTexture" in mat_p and "occlusionTexture" in mat_p
    P_v = glbio.accessor(jp, bp, prim_p["attributes"]["POSITION"])
    assert np.isfinite(P_v).all()
    span_y = float(P_v[:, 1].max() - P_v[:, 1].min())
    assert 0.72 <= span_y <= 0.84, f"Unexpected cleaver span_y={span_y:.3f} m"

    # 2. Verify all crowd tiers + 3 male-only zero-share bosses strictly last
    pos_s = [Decimal(str(w)) for _, w in people_entry["tiers"] if float(w) > 0.0]
    assert len(pos_s) == 16 + len(NEW_4_TIER_SHARES) and sum(pos_s) == Decimal("1.000000"), f"Bad positive tiers: len={len(pos_s)}, sum={sum(pos_s)}"
    seen_z = False
    for tid, w in people_entry["tiers"]:
        if float(w) == 0.0:
            seen_z = True
        elif seen_z:
            raise AssertionError(f"Positive tier '{tid}' placed after 0.0 boss tier!")
    boss_set = {tid for tid, _ in BOSS_ZERO_TIERS}
    assert [t for t, w in people_entry["tiers"] if float(w) == 0.0][-3:] == [
        "boss_dry_tongue_bf05",
        "boss_cracked_davo_bf06",
        "boss_unit_zero_nine_bf07",
    ]

    props_all = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}
    np_file = GODOT_CHAR_DIR / "godot_native_props.json"
    if np_file.exists():
        for p in json.loads(np_file.read_text(encoding="utf-8")).get("props", []):
            props_all[p["id"]] = p
    for p in props_list:
        props_all[p["id"]] = p

    m_by_id = {it["id"]: it for it in male_items}
    f_by_id = {it["id"]: it for it in female_items}
    assert len(m_by_id) == len(male_items) and len(f_by_id) == len(female_items), "Duplicate item IDs!"

    for sex_k, imap in (("male", m_by_id), ("female", f_by_id)):
        for tid, _ in people_entry["tiers"]:
            if sex_k == "female" and tid in boss_set:
                assert tid not in people_entry["outfits"]["female"], f"Stale female boss {tid} not pruned!"
                continue
            assert tid in people_entry["outfits"][sex_k], f"Missing {sex_k}.{tid}"
            o = people_entry["outfits"][sex_k][tid]
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid = o.get(sl)
                assert gid is not None and gid in imap and imap[gid]["slot"] == sl, f"Invalid {sex_k}.{tid}.{sl}={gid}"
                assert gid.startswith("bdt_"), f"Non-bdt_ prefix on {gid}"
            hold = o.get("hold") or {}
            for hk in ("R", "L"):
                pid = hold.get(hk)
                if pid is not None:
                    assert pid in props_all, f"Unknown prop {pid} on {sex_k}.{tid}.{hk}"
                    assert props_all[pid].get("hand") == hk, f"Hand mismatch on {sex_k}.{tid}.{hk}: {pid}"

    # 3. Verify 100% PBR textures, finite geometry, and average garment `.glb` < 350 KB
    tot_bytes = 0
    all_garments = list(male_items) + list(female_items)
    for it in all_garments:
        gp = GODOT_CHAR_DIR / it["glb"]
        gsh = gp.with_suffix(".gshapes.bin")
        assert gp.exists() and gsh.exists(), f"Missing GLB or gshapes: {gp}"
        tot_bytes += gp.stat().st_size
        jg, bg = glbio.read_glb(gp.read_bytes())
        prim_g = jg["meshes"][0]["primitives"][0]
        for req_a in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
            assert req_a in prim_g["attributes"], f"Missing {req_a} in {it['id']}"
        mg = jg["materials"][0]
        assert "baseColorTexture" in mg["pbrMetallicRoughness"]
        assert "metallicRoughnessTexture" in mg["pbrMetallicRoughness"]
        assert "normalTexture" in mg and "occlusionTexture" in mg
        Pg = glbio.accessor(jg, bg, prim_g["attributes"]["POSITION"])
        assert len(Pg) >= 24 and np.isfinite(Pg).all(), f"Bad vertices in {it['id']}"

    avg_kb = tot_bytes / 1024.0 / max(1, len(all_garments))
    assert avg_kb < 350.0, f"Average garment `.glb` {avg_kb:.1f} KB exceeds 350 KB cap!"
    print(
        f"[AUDIT PASS] {len(male_items)}M + {len(female_items)}F = {len(all_garments)} `bdt_*` 1K PBR garments "
        f"(avg {avg_kb:.1f} KB < 350 KB), {16 + len(NEW_4_TIER_SHARES)} crowd tiers + 3 male bosses, & `bdt_dust_cloak_culvert_cleaver.glb` verified!"
    )


def _worker_compile_bandit_batch(job_kind: str, sex: str) -> Any:
    with _protect_core_writes(), lib.cultural_motif_scope(BDT_HEX, BDT_PATTERNS), bdt_pbr_hook():
        set_body("mpfb_male" if sex == "m" else "mpfb_female")
        if job_kind == "legacy16":
            return build_legacy_16_bandits_for_sex(sex)
        if job_kind == "new4":
            # W8's four basin tiers and W1's two lieutenants, one job
            i4, o4 = build_4_new_basin_raider_tiers_for_sex(sex)
            i2, o2 = build_2_lieutenant_tiers_for_sex(sex)
            return i4 + i2, {**o4, **o2}
        if job_kind == "bosses3":
            return build_3_bandit_bosses_for_sex(sex)
        raise ValueError(f"Unknown job_kind={job_kind}")


def main() -> None:
    t0 = time.perf_counter()
    np_doc = json.loads((GODOT_CHAR_DIR / "godot_native_props.json").read_text(encoding="utf-8"))
    existing_cleaver = next((p for p in np_doc.get("props", []) if p.get("id") == "bdt_dust_cloak_culvert_cleaver"), None)
    if existing_cleaver and (GODOT_CHAR_DIR / existing_cleaver["glb"]).exists():
        props_list = [existing_cleaver]
    else:
        with _protect_core_writes(), lib.cultural_motif_scope(BDT_HEX, BDT_PATTERNS), bdt_pbr_hook():
            print(">>> [1/3] Sculpting 1K PBR `bdt_dust_cloak_culvert_cleaver.glb` weapon prop...")
            props_list = [build_culvert_cleaver_prop()]

    print(">>> [2/3] Compiling M+F `bdt_*` 1K PBR garments across ProcessPoolExecutor(max_workers=5)...")
    jobs = [
        ("legacy16", "m"), ("new4", "m"), ("bosses3", "m"),
        ("legacy16", "f"), ("new4", "f"),
    ]
    with ProcessPoolExecutor(max_workers=5) as ex:
        futs = [ex.submit(_worker_compile_bandit_batch, jk, sx) for jk, sx in jobs]
        leg_m = futs[0].result()
        new_m_items, new_m_outfits = futs[1].result()
        boss_m_items, boss_m_outfits = futs[2].result()
        leg_f = futs[3].result()
        new_f_items, new_f_outfits = futs[4].result()

    male_items = leg_m + new_m_items + boss_m_items
    female_items = leg_f + new_f_items

    print(">>> [3/3] Building isolated `z_bandits_cluster2_manifest.json` & running strict 1K PBR audit...")
    people_entry = assemble_complete_bandits_people(new_m_outfits, new_f_outfits, boss_m_outfits)
    run_strict_bandits_audit(people_entry, male_items, female_items, props_list)

    gnat.write_culture_manifest(
        culture_id="bandits",
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_bandits_cluster2",
        delete_outfits=STALE_FEMALE_W8_BOSSES,
    )


if __name__ == "__main__":
    main()
