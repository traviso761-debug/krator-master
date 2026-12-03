#!/usr/bin/env python3
"""Godot-Native 1K PBR Hazmat Delvers, Cryo-Sleepers & Universal Civic Trades Wardrobe Builder
(`godot/tools/godot_native_garments/hazmat_and_trades_native.py`).

Ports and quality-upgrades all `14/14` `"hazmat_and_trades"` M+F tiers (`84` `mpfb_male` `hzm_m_*` + `84`
`mpfb_female` `hzm_f_*` = `168` 1K PBR + `UV2`-beveled `.glb` + `.gshapes.bin` pieces) while preserving 100% of
`peoples.json["hazmat_and_trades"]` metadata, exact tier shares (`sum == 1.000000`), GIDs, and `hold` loadouts:

  1.  `hypobaric_pass_rebreather` (`0.06`) — High-altitude brass/canvas rebreather mask, quilted pressure-parka, hose harness
  2.  `valley_rad_delver`         (`0.07`) — Leaded rubberized radiation hood, dosimeter chest-rig, heavy sealed gauntlets & boots
  3.  `fumarole_acid_suit`        (`0.06`) — Vulcanized sulfur-proof hood w/ mica lenses, waxed apron, acid-resistant waders
  4.  `blade_plague_doctor`       (`0.06`) — Beaked leather miasma mask w/ glass oculars, waxed ankle-length coat, wide hat
  5.  `copper_hardhat_diver`      (`0.06`) — Riveted spun-copper diving helmet w/ brass grille viewport, canvas drysuit, lead-soled boots
  6.  `cryo_vault_sleeper`        (`0.05`) — Pre-Cataclysm silvered thermal stasis jumpsuit, cryo-port collar, soft pod-boots
  7.  `tattered_stasis_survivor`  (`0.06`) — Weathered torn stasis suit wrapped in salvaged insulated foil & cordage
  8.  `town_blacksmith`           (`0.10`) — Scorched thick bullhide smith's apron, rolled linen shirt, iron tongs belt, heavy work-boots
  9.  `butcher_tanner`            (`0.08`) — Waxed blood/tannin-stained leather apron, arm-guards, whetstone belt
  10. `guild_baker_brewer`        (`0.09`) — Flour-dusted linen tunic, pleated baker's cap, coopered maltster's apron
  11. `tavern_innkeeper`          (`0.09`) — Warm embroidered waistcoat, crisp apron, cellar-key chatelaine
  12. `harbour_stevedore`         (`0.09`) — Tarred canvas docker's jerkin, padded shoulder-yoke, rope-belted breeches
  13. `town_chirurgeon`           (`0.07`) — High-collared dark wool physician's coat, leather instrument baldric, clean cuffs
  14. `ossuary_undertaker`        (`0.06`) — Somber charcoal wool mourning coat, tall flat-crowned hat, ash-censer stole

Strict File Ownership:
  - Writes ONLY `godot/data/characters/pieces/{mpfb_male,mpfb_female}/hzm_{m,f}_*.{glb,gshapes.bin}`
    and `godot/tools/godot_native_garments/out/hazmat_and_trades_manifest.json`.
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
from PIL import Image
from scipy.spatial import cKDTree

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms2  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments.core import (  # noqa: E402
    Part, J, L, R, FRONT, set_body, spine_at, first_hit, head_frame,
    surface_out, chest_front,
)
from garments.paint import P, B, PN, COTTON, WOOL, leathery  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, stand_collar, collar_disc, band  # noqa: E402
from garments.types.armor import articulated_pauldron  # noqa: E402
from garments.types.limbs import limb_tube, sleeve, trousers, full_gloves  # noqa: E402
from garments.types.footwear import boots, sandal  # noqa: E402
from garments.types.headgear import head_landmarks_exact, head_rings, brim, crown_band, horn  # noqa: E402
from garments.types.accoutrements import blob, tube, rosette  # noqa: E402

CULTURE_ID = "hazmat_and_trades"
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
# 1. PALETTE, ON-DISK PATTERNS & ATMOSPHERIC SINGLE-WALL MIXED-ORM 1K PBR SYNTHESIZERS
# ===========================================================================================================

HZM_HEX: Dict[str, str] = {
    "hzm_pass_ochre":     "#bc965c",  # High-altitude waxed pressure-parka canvas
    "hzm_bellows_brass":  "#d4ac54",  # Barometric rebreather & grille brass
    "hzm_lead_slate":     "#4b5158",  # Leaded rubberized radiation-hood slate
    "hzm_rad_amber":      "#e89626",  # Leaded amber radiation-glass & mica lens
    "hzm_dosimeter":      "#3de4c4",  # Phosphor Cherenkov dosimeter teal
    "hzm_acid_sulphur":   "#d8be38",  # Vulcanized sulfur-proof yellow oilskin
    "hzm_tar_pitch":      "#242220",  # Coal-tar seam pitch & vulcanized rubber
    "hzm_plague_wax":     "#222026",  # Carbolic-waxed ankle-length quarantine leather
    "hzm_plague_bone":    "#dfd8c8",  # Stiffened herb-beak miasma leather
    "hzm_quarantine_red": "#a82428",  # Blade quarantine cordon crimson
    "hzm_diver_copper":   "#b56032",  # Riveted spun-copper 12-bolt diving helmet
    "hzm_diver_canvas":   "#526456",  # Heavy waterproofed salvage-diver drysuit canvas
    "hzm_cryo_silver":    "#d6dde6",  # Pre-Cataclysm silvered thermal stasis elastomer
    "hzm_cryo_white":     "#eceff4",  # Stasis pod white accent
    "hzm_cryo_cyan":      "#44ccf0",  # Cryo-port telemetry cyan
    "hzm_mylar_gold":     "#e4b640",  # Salvaged crinkled thermal insulation foil
    "hzm_forge_pigskin":  "#6e4026",  # Scorched thick bullhide smith's apron
    "hzm_ember_soot":     "#2e2826",  # Forge clinker soot & iron scale
    "hzm_butcher_ox":     "#7c2220",  # Slaughterhouse blood & oak-bark tannin stain
    "hzm_tannin_bark":    "#5c3520",  # Waxed tannin-cured hide apron
    "hzm_tanner_lime":    "#dad6c8",  # Slaked hide-pit lime crust
    "hzm_flour_cream":    "#f0ece0",  # Flour-dusted guild baker linen
    "hzm_malt_amber":     "#946030",  # Coopered maltster's brown leather/twill
    "hzm_tavern_wine":    "#782032",  # Warm embroidered publican waistcoat burgundy
    "hzm_docker_tar":     "#383c3e",  # Tarred canvas harbour stevedore jerkin
    "hzm_hemp_rope":      "#b89c68",  # Braided quayside rope belt & cordage
    "hzm_physician_wool": "#1d262b",  # High-collared dark wool chirurgeon coat
    "hzm_chirurgeon_grn": "#2e5c4a",  # Apothecary green trim
    "hzm_ossuary_ash":    "#26252b",  # Somber charcoal wool undertaker mourning coat
    "hzm_stole_violet":   "#4a2858",  # Liturgical ossuary ash-censer stole violet
    "hzm_lens_void":      "#10131a",  # Deep dark glass/mica ocular backing
}

HZM_PATTERNS: Dict[str, str] = {
    "hzm_pat_ship":    "bandits/shipbreaker-riveted-patchwork",
    "hzm_pat_brocade": "court/brocade",
    "hzm_pat_suzani":  "common/suzani-roundels",
    "hzm_pat_sail":    "common/sail-band",
    "hzm_pat_grime":   "common/grime-streaks",
    "hzm_pat_rawhide": "common/rawhide",
    "hzm_pat_kilim":   "common/kilim-banded-brown",
}


def lin_c(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def pbr_riveted_spun_copper_diver() -> Callable[[int, int], Dict[str, Any]]:
    """Riveted spun-copper 12-bolt diving helmet & corselet (`metal=0.94, rough=0.24`) w/ verdigris salt patina & brass bolts."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_cop = lin_c(HZM_HEX["hzm_diver_copper"])
        c_brs = lin_c(HZM_HEX["hzm_bellows_brass"])
        c_vrd = lin_c("#387d6c")

        spin = 0.94 + 0.06 * np.sin(v * 90.0 * math.pi)
        alb = c_cop[None, None, :] * spin[..., None]

        # 12-bolt brass corselet flange along lower rim (`v > 0.80`) + salt verdigris in seam recesses
        bolt_u = ((u * 12.0) % 1.0) - 0.5
        bolt = np.hypot(bolt_u * 1.1, (v - 0.88) * 5.5) < 0.22
        flange = v > 0.80
        verdigris = (np.abs(v - 0.80) < 0.025) | ((np.sin(u * 23.0 + v * 17.0) > 0.62) & (v > 0.55))

        alb = np.where(verdigris[..., None], 0.55 * alb + 0.45 * c_vrd[None, None, :], alb)
        alb = np.where(bolt[..., None], c_brs[None, None, :], alb)
        rgh = np.where(bolt, 0.20, np.where(verdigris, 0.58, 0.26)).astype(np.float32)
        met = np.where(verdigris, 0.55, 0.94).astype(np.float32)
        hgt = np.where(bolt, 0.92, np.where(flange, 0.68, 0.52 * spin)).astype(np.float32)
        ao = np.clip(0.95 - 0.20 * verdigris.astype(np.float32), 0.55, 1.0).astype(np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.3}
    return _fn


def pbr_silvered_cryo_stasis(tattered: bool = False) -> Callable[[int, int], Dict[str, Any]]:
    """Pre-Cataclysm silvered thermal stasis jumpsuit (`tattered=False`) or weathered foil-patched survivor suit (`tattered=True`)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_sil = lin_c("#9da6b2" if tattered else HZM_HEX["hzm_cryo_silver"])
        c_cyn = lin_c(HZM_HEX["hzm_cryo_cyan"])
        c_foil = lin_c(HZM_HEX["hzm_mylar_gold"])
        c_cord = lin_c(HZM_HEX["hzm_hemp_rope"])

        rib = 0.5 + 0.5 * np.cos(v * 34.0 * math.pi)
        hex_w = 0.95 + 0.05 * np.sin(u * 120.0 * math.pi) * np.cos(v * 120.0 * math.pi)
        alb = c_sil[None, None, :] * (0.86 + 0.14 * rib[..., None]) * hex_w[..., None]

        # Telemetry conduit seams at lateral ribs (`u ~ 0.25, 0.75`)
        conduit = (np.abs(u - 0.25) < 0.014) | (np.abs(u - 0.75) < 0.014) | (v > 0.92)
        if not tattered:
            alb = np.where(conduit[..., None], c_cyn[None, None, :], alb)
            rgh = np.where(conduit, 0.20, 0.30 + 0.10 * (1.0 - rib)).astype(np.float32)
            met = np.where(conduit, 0.15, 0.62).astype(np.float32)
            hgt = np.clip(0.45 + 0.28 * rib + 0.18 * conduit.astype(np.float32), 0.0, 1.0).astype(np.float32)
        else:
            # Crinkled gold Mylar patches & lashed cordage bands over weathered torn stasis suit
            patch = (np.sin(u * 11.0 + 0.8 * np.cos(v * 9.0)) > 0.36) & (v > 0.18) & (v < 0.86)
            crinkle = 0.82 + 0.26 * np.sin(u * 75.0 + v * 61.0) * np.cos(u * 53.0 - v * 67.0)
            cord = np.abs(((v * 5.0 + 0.18 * np.sin(u * 6.283)) % 1.0) - 0.5) < 0.055
            grime = 0.72 + 0.28 * np.cos(u * 17.0 - v * 13.0)
            alb = alb * grime[..., None]
            alb = np.where(patch[..., None], np.clip(c_foil[None, None, :] * crinkle[..., None], 0.0, 1.0), alb)
            alb = np.where(cord[..., None], c_cord[None, None, :], alb)
            rgh = np.where(cord, 0.84, np.where(patch, 0.19, 0.62)).astype(np.float32)
            met = np.where(cord, 0.00, np.where(patch, 0.90, 0.34)).astype(np.float32)
            hgt = np.where(cord, 0.86, np.where(patch, 0.55 * crinkle, 0.42 + 0.20 * rib)).astype(np.float32)

        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32), "normal_strength": 3.1}
    return _fn


def pbr_leaded_faraday_smock() -> Callable[[int, int], Dict[str, Any]]:
    """`valley_rad_delver`: Leaded rubberized radiation cloth interwoven w/ copper Faraday grid & amber hazard hem."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_lead = lin_c(HZM_HEX["hzm_lead_slate"])
        c_cop = lin_c(HZM_HEX["hzm_diver_copper"])
        c_amb = lin_c(HZM_HEX["hzm_rad_amber"])

        gu = np.abs(((u * 22.0) % 1.0) - 0.5) < 0.075
        gv = np.abs(((v * 22.0) % 1.0) - 0.5) < 0.075
        wire = gu | gv
        chev = (v > 0.86) & (v < 0.94) & (((u * 14.0 + v * 8.0) % 1.0) < 0.5)

        alb = np.broadcast_to(c_lead, (sh_h, W, 3)).copy()
        alb = np.where(wire[..., None], c_cop[None, None, :], alb)
        alb = np.where(chev[..., None], c_amb[None, None, :], alb)
        rgh = np.where(wire, 0.28, np.where(chev, 0.46, 0.42)).astype(np.float32)
        met = np.where(wire, 0.88, np.where(chev, 0.00, 0.16)).astype(np.float32)
        hgt = np.where(wire, 0.76, 0.46).astype(np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32), "normal_strength": 2.9}
    return _fn


def pbr_vulcanized_sulfur_oilskin() -> Callable[[int, int], Dict[str, Any]]:
    """`fumarole_acid_suit`: Glossy vulcanized sulfur-yellow oilskin w/ coal-tar pitched seams & waxed front apron."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_sul = lin_c(HZM_HEX["hzm_acid_sulphur"])
        c_tar = lin_c(HZM_HEX["hzm_tar_pitch"])

        in_apron = (np.abs(u - 0.50) < 0.21) & (v > 0.22) & (v < 0.94)
        tar_seam = (
            (np.abs(np.abs(u - 0.50) - 0.21) < 0.014) & (v > 0.22)
        ) | (np.abs(v - 0.54) < 0.016) | (v > 0.93)
        drape = 0.92 + 0.08 * np.cos(u * 16.0 * math.pi)
        alb = c_sul[None, None, :] * drape[..., None]
        alb = np.where(in_apron[..., None], alb * 0.84, alb)
        alb = np.where(tar_seam[..., None], c_tar[None, None, :], alb)
        rgh = np.where(tar_seam, 0.22, np.where(in_apron, 0.28, 0.34)).astype(np.float32)
        met = np.zeros((sh_h, W), dtype=np.float32)
        hgt = np.where(tar_seam, 0.82, np.where(in_apron, 0.62, 0.48 * drape)).astype(np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.95, np.float32), "normal_strength": 3.0}
    return _fn


def pbr_trade_apron_over_coat(mode: str) -> Callable[[int, int], Dict[str, Any]]:
    """True mixed-ORM single-wall trade apron-over-tunic/coat (`u in [0.28..0.72]` front apron vs. cloth/wool coat body):
    `mode in ('blacksmith', 'butcher', 'baker', 'innkeeper', 'chirurgeon', 'undertaker')`."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        in_front = (u >= 0.28) & (u <= 0.72) & (v >= 0.16)
        ap_edge = (np.abs(np.abs(u - 0.50) - 0.22) < 0.012) & (v >= 0.16)
        weave = 0.93 + 0.07 * np.sin(u * 140.0 * math.pi) * np.cos(v * 120.0 * math.pi)

        if mode == "blacksmith":
            c_shirt = lin_c("#c8beaa")
            c_hide = lin_c(HZM_HEX["hzm_forge_pigskin"])
            c_soot = lin_c(HZM_HEX["hzm_ember_soot"])
            c_brs = lin_c(HZM_HEX["hzm_bellows_brass"])
            scorch = np.clip((v - 0.42) / 0.58, 0.0, 1.0)
            ap_col = c_hide[None, None, :] * (1.0 - 0.58 * scorch[..., None]) + c_soot[None, None, :] * (0.58 * scorch[..., None])
            riv = (np.abs(np.abs(u - 0.50) - 0.195) < 0.010) & (np.abs(((v * 14.0) % 1.0) - 0.5) < 0.15) & in_front
            alb = np.where(in_front[..., None], ap_col, c_shirt[None, None, :] * weave[..., None])
            alb = np.where(riv[..., None], c_brs[None, None, :], alb)
            rgh = np.where(riv, 0.24, np.where(in_front, 0.52 + 0.26 * scorch, 0.82)).astype(np.float32)
            met = np.where(riv, 0.94, 0.00).astype(np.float32)
            hgt = np.where(riv, 0.90, np.where(in_front, 0.68, 0.44 * weave)).astype(np.float32)
        elif mode == "butcher":
            c_shirt = lin_c("#aba294")
            c_tan = lin_c(HZM_HEX["hzm_tannin_bark"])
            c_ox = lin_c(HZM_HEX["hzm_butcher_ox"])
            c_lime = lin_c(HZM_HEX["hzm_tanner_lime"])
            stain = (np.sin(u * 17.0 + v * 11.0) + 0.6 * np.cos(u * 29.0 - v * 19.0)) > 0.35
            lime_h = v > 0.84
            ap_col = np.where(stain[..., None], c_ox[None, None, :], c_tan[None, None, :])
            alb = np.where(in_front[..., None], ap_col, c_shirt[None, None, :] * weave[..., None])
            alb = np.where(lime_h[..., None], 0.55 * alb + 0.45 * c_lime[None, None, :], alb)
            rgh = np.where(lime_h, 0.86, np.where(in_front, 0.34, 0.80)).astype(np.float32)
            met = np.zeros((sh_h, W), dtype=np.float32)
            hgt = np.where(in_front, 0.66, 0.44 * weave).astype(np.float32)
        elif mode == "baker":
            c_tunic = lin_c(HZM_HEX["hzm_flour_cream"])
            c_malt = lin_c(HZM_HEX["hzm_malt_amber"])
            c_cop = lin_c(HZM_HEX["hzm_diver_copper"])
            flour_dust = np.clip(0.35 + 0.45 * np.sin(u * 15.0 + v * 11.0), 0.0, 1.0) * (v > 0.35)
            hoop = in_front & ((np.abs(v - 0.58) < 0.015) | (np.abs(v - 0.86) < 0.015))
            ap_col = c_malt[None, None, :] * (1.0 - 0.42 * flour_dust[..., None]) + c_tunic[None, None, :] * (0.42 * flour_dust[..., None])
            alb = np.where(in_front[..., None], ap_col, c_tunic[None, None, :] * weave[..., None])
            alb = np.where(hoop[..., None], c_cop[None, None, :], alb)
            rgh = np.where(hoop, 0.28, np.where(in_front, 0.54 + 0.24 * flour_dust, 0.78)).astype(np.float32)
            met = np.where(hoop, 0.90, 0.00).astype(np.float32)
            hgt = np.where(hoop, 0.84, np.where(in_front, 0.65, 0.46 * weave)).astype(np.float32)
        elif mode == "innkeeper":
            c_vest = lin_c(HZM_HEX["hzm_tavern_wine"])
            c_ap = lin_c(HZM_HEX["hzm_flour_cream"])
            c_gold = lin_c(HZM_HEX["hzm_bellows_brass"])
            in_ap_low = in_front & (v >= 0.40)
            tick = ((u * 38.0) % 1.0) < 0.22
            ap_col = np.where(tick[..., None], c_vest[None, None, :], c_ap[None, None, :])
            vest_col = c_vest[None, None, :] * weave[..., None]
            pat = lib.lfs_load_pattern_pbr("court/brocade", size=512)
            if pat is not None:
                palb = gnat._tile_sample_2d(pat["albedo_lin"], sh_h, W, 3.0, 2.0)
                vest_col = 0.65 * vest_col + 0.35 * palb
            emb_trim = (np.abs(v - 0.39) < 0.014) | ap_edge
            alb = np.where(in_ap_low[..., None], ap_col, vest_col)
            alb = np.where(emb_trim[..., None], c_gold[None, None, :], alb)
            rgh = np.where(emb_trim, 0.28, np.where(in_ap_low, 0.72, 0.56)).astype(np.float32)
            met = np.where(emb_trim, 0.86, 0.00).astype(np.float32)
            hgt = np.where(emb_trim, 0.82, np.where(in_ap_low, 0.64, 0.48 * weave)).astype(np.float32)
        elif mode == "chirurgeon":
            c_wool = lin_c(HZM_HEX["hzm_physician_wool"])
            c_grn = lin_c(HZM_HEX["hzm_chirurgeon_grn"])
            c_iv = lin_c(HZM_HEX["hzm_flour_cream"])
            c_brs = lin_c(HZM_HEX["hzm_bellows_brass"])
            lapel = (np.abs(np.abs(u - 0.50) - 0.075) < 0.018) & (v < 0.48)
            btn = (np.abs(np.abs(u - 0.50) - 0.055) < 0.009) & (np.abs(((v * 14.0) % 1.0) - 0.5) < 0.16) & (v < 0.65)
            hem_trim = v > 0.92
            alb = c_wool[None, None, :] * weave[..., None]
            alb = np.where((lapel | hem_trim)[..., None], c_grn[None, None, :], alb)
            alb = np.where((v < 0.06)[..., None], c_iv[None, None, :], alb)
            alb = np.where(btn[..., None], c_brs[None, None, :], alb)
            rgh = np.where(btn, 0.24, 0.84).astype(np.float32)
            met = np.where(btn, 0.92, 0.00).astype(np.float32)
            hgt = np.where(btn, 0.88, np.where(lapel, 0.68, 0.46 * weave)).astype(np.float32)
        else:  # undertaker
            c_ash = lin_c(HZM_HEX["hzm_ossuary_ash"])
            c_vio = lin_c(HZM_HEX["hzm_stole_violet"])
            c_bone = lin_c(HZM_HEX["hzm_plague_bone"])
            stole_band = ((np.abs(u - 0.42) < 0.036) | (np.abs(u - 0.58) < 0.036)) & (v > 0.08) & (v < 0.94)
            stole_pipe = ((np.abs(np.abs(u - 0.42) - 0.036) < 0.007) | (np.abs(np.abs(u - 0.58) - 0.036) < 0.007)) & (v > 0.08) & (v < 0.94)
            censer_cross = stole_band & (np.abs(((v * 7.0) % 1.0) - 0.5) < 0.08)
            alb = c_ash[None, None, :] * weave[..., None]
            alb = np.where(stole_band[..., None], c_vio[None, None, :], alb)
            alb = np.where((stole_pipe | censer_cross)[..., None], c_bone[None, None, :], alb)
            rgh = np.where(stole_band, 0.68, 0.87).astype(np.float32)
            met = np.zeros((sh_h, W), dtype=np.float32)
            hgt = np.where(stole_pipe | censer_cross, 0.80, np.where(stole_band, 0.64, 0.45 * weave)).astype(np.float32)

        ao = np.clip(0.95 - 0.16 * ap_edge.astype(np.float32), 0.55, 1.0).astype(np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}
    return _fn


# ===========================================================================================================
# 2. COMPILER HOOK & RIG / BONE-WEIGHT / 1K JPEG Q95 FINALIZER
# ===========================================================================================================

@contextmanager
def hzm_compiler_hook():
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


def _finalize_hzm_glb(glb_path: Path, slot: str) -> None:
    """Enforce `0.0000` `Head`/`face_*` bone weights on non-`head` slots AND encode `1024x1024` JPEG Q95 Albedo+Normal + `512x512` ORM."""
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


_HZM_CACHE_DIR = Path(tempfile.gettempdir()) / "krator_hzm_v3_cache_r1"


def compile_hzm_piece(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = False,
    covers_face: bool = False,
    open_torso: bool = False,
    legged: bool = False,
    full_head_hide: bool = False,
) -> Dict[str, Any]:
    assert gid.startswith(("hzm_m_", "hzm_f_")), f"Invalid Hazmat & Trades GID prefix: {gid}"
    body_id = str(core.BODY_ID)
    glb_expected = GODOT_CHAR_DIR / "pieces" / body_id / f"{gid}.glb"
    gsh_expected = glb_expected.with_suffix(".gshapes.bin")
    cache_f = _HZM_CACHE_DIR / f"{body_id}_{gid}.json"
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
    if slot == "head" and covers_face:
        ent["covers_face"] = True
        if full_head_hide:
            ent["hide_parts"] = list(FULL_HEAD_HIDE_PARTS)
    if slot == "torso" and open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            hp = [x for x in ent["hide_parts"] if x != "Human.nipple"]
            if hp:
                ent["hide_parts"] = hp
            else:
                ent.pop("hide_parts", None)

    _finalize_hzm_glb(GODOT_CHAR_DIR / ent["glb"], slot)
    try:
        _HZM_CACHE_DIR.mkdir(parents=True, exist_ok=True)
        cache_f.write_text(json.dumps(ent), encoding="utf-8")
    except Exception:
        pass
    gc.collect()
    return ent


# ===========================================================================================================
# 3. LAYER-SAFE & SPHERICAL/OUTSIDE-IN SOLIDIFIED HAZMAT / TRADE GEOMETRY PRIMITIVES
# ===========================================================================================================

def _nearest_pt(pts_flat: np.ndarray, target: Any) -> np.ndarray:
    t = np.asarray(target, dtype=np.float64)
    idx = int(np.argmin(np.linalg.norm(pts_flat - t, axis=1)))
    return pts_flat[idx].copy()


def _snap_to_part(host_part: Any, target_pt: Any, push: float = 0.003) -> Tuple[np.ndarray, np.ndarray]:
    P_flat = np.vstack([hp.P.reshape(-1, 3) for hp in gnat._flatten_parts([host_part]) if getattr(hp, "P", None) is not None])
    p = _nearest_pt(P_flat, target_pt)
    c_ref = spine_at(min(max(float(p[2]), core.CROTCH), core.TOP)) if p[2] < core.NECK[2] + 0.02 else core.HEAD
    nrm = np.array([p[0] - c_ref[0], p[1] - c_ref[1], 0.0], dtype=np.float64)
    L_n = float(np.linalg.norm(nrm))
    nrm = (nrm / L_n) if L_n > 1e-5 else FRONT.copy()
    return p + nrm * float(push), nrm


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
    v_mask = (CO[:, 2] >= core.WAIST - 0.12) & (CO[:, 2] <= core.TOP + 0.05) & (np.abs(CO[:, 0]) <= 0.25)
    t_mask = v_mask[TRIS].all(axis=1)
    if not t_mask.any():
        return CO[v_mask]
    sub_t = TRIS[t_mask]
    va, vb, vc = CO[sub_t[:, 0]], CO[sub_t[:, 1]], CO[sub_t[:, 2]]
    return np.vstack([CO[v_mask], (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])


def _pre_expand_trunk_for_sleeves(trunk_pt: Part, slv_parts: Sequence[Part]) -> None:
    from chichani_native import _pre_expand_trunk_for_sleeves as _chn_pre
    _chn_pre(trunk_pt, slv_parts)


def _spherical_skull_bowl(
    name: str,
    paint: Any,
    f_brow: float = 0.64,
    f_low: float = -0.09,
    ease: float = 0.019,
    crown_lift: float = 0.019,
    bulge: float = 0.0,
    rows: int = 16,
    n: int = 40,
) -> Part:
    from chichani_native import _spherical_skull_bowl as _chn_bowl
    return _chn_bowl(name, paint, f_brow=f_brow, f_low=f_low, ease=ease, crown_lift=crown_lift, bulge=bulge, rows=rows, n=n)


def _sealed_hazmat_head_outside_in(
    gid: str,
    dome_paint: Any,
    face_paint: Any,
    rim_paint: Any,
    lens_paint: Any,
    mode: str = "rebreather",
    custom_dome_pbr: Optional[Any] = None,
) -> List[Part]:
    """Spherical `_spherical_skull_bowl` + **outside-in raycasted** faceplate (`>= 20.5 mm` clearance over MakeHuman
    nose/oral bag!) for `rebreather`, `rad`, `acid`, `plague` (beak + wide hat), and `diver` (brass grille viewport!)."""
    a, b, up, bk, left, f_nose, f_eyes, f_brow, _, x_eye = head_landmarks_exact()
    fwd = -bk
    rgt = -left
    ease_d = 0.022 if mode == "diver" else 0.019
    bowl = _spherical_skull_bowl(f"{gid}_cowl", dome_paint, f_brow=0.635, f_low=-0.10, ease=ease_d, crown_lift=0.020)
    if custom_dome_pbr is not None:
        bowl.custom_pbr_fn = custom_dome_pbr

    Rv, Cv = 11, 21
    f_vals = np.linspace(0.73, -0.06, Rv)
    az_vals = np.linspace(-0.54 * math.pi, 0.54 * math.pi, Cv)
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
    r_col_max = np.percentile(r_grid, 88, axis=0)
    Q_vis = np.zeros((Rv, Cv, 3), dtype=np.float64)
    extra_c = 0.024 if mode == "diver" else 0.0205
    for ri, fv in enumerate(f_vals):
        c_ax = a + (b - a) * float(fv)
        chin_taper = 0.007 * max(0.0, (0.20 - fv) / 0.26)
        for cj, az in enumerate(az_vals):
            d_r = math.cos(az) * fwd + math.sin(az) * rgt
            r_use = max(r_grid[ri, cj], 0.78 * r_col_max[cj] + 0.22 * r_grid[ri, cj]) + extra_c - chin_taper
            Q_vis[ri, cj] = c_ax + d_r * r_use

    face = pf.solidify_plate_grid(
        f"{gid}_mask", Q_vis, face_paint,
        ref_origin=a + (b - a) * 0.40, thick=0.0038, rim_lip=0.0016, rigid_joint="Head", no_conform=True,
    )
    if custom_dome_pbr is not None and mode == "diver":
        face.custom_pbr_fn = custom_dome_pbr

    parts: List[Part] = [bowl, face]
    fp_flat = Q_vis.reshape(-1, 3)
    bw_flat = bowl.P.reshape(-1, 3)

    if mode == "diver":
        p_vp = _nearest_pt(fp_flat, a + (b - a) * f_eyes + fwd * 0.14)
        parts.append(rosette(f"{gid}_front_porthole", p_vp + fwd * 0.004, fwd, left, 0.045, rim_paint, n=16, thick=0.012, rigid_joint="Head"))
        parts.append(rosette(f"{gid}_front_glass", p_vp + fwd * 0.007, fwd, left, 0.036, lens_paint, n=16, thick=0.006, rigid_joint="Head"))
        # Sculpted 3D crossed brass grille bars across the copper diving viewport!
        for offs in (-0.016, 0.0, 0.016):
            parts.append(tube(f"{gid}_grille_v_{offs:+.3f}", [p_vp + left * offs + up * 0.034 + fwd * 0.012, p_vp + left * offs - up * 0.034 + fwd * 0.012], 0.0032, rim_paint, n=6, rigid_joint="Head"))
            parts.append(tube(f"{gid}_grille_h_{offs:+.3f}", [p_vp + up * offs + left * 0.034 + fwd * 0.012, p_vp + up * offs - left * 0.034 + fwd * 0.012], 0.0032, rim_paint, n=6, rigid_joint="Head"))
        for sgn, tag in ((-1.0, "R"), (1.0, "L")):
            p_sp = _nearest_pt(bw_flat, a + (b - a) * f_eyes + left * (sgn * 0.10))
            parts.append(rosette(f"{gid}_side_port_{tag}", p_sp + left * (sgn * 0.004), left * sgn, fwd, 0.030, rim_paint, n=12, thick=0.010, rigid_joint="Head"))
    else:
        for sgn, tag in ((-1.0, "R"), (1.0, "L")):
            p_eye = _nearest_pt(fp_flat, a + (b - a) * f_eyes + left * (sgn * x_eye) + fwd * 0.13)
            parts.append(rosette(f"{gid}_ocular_rim_{tag}", p_eye + fwd * 0.004, fwd, left, 0.023, rim_paint, n=14, thick=0.010, rigid_joint="Head"))
            parts.append(rosette(f"{gid}_ocular_lens_{tag}", p_eye + fwd * 0.007, fwd, left, 0.017, lens_paint, n=14, thick=0.006, rigid_joint="Head"))

    p_snout = _nearest_pt(fp_flat, a + (b - a) * (f_nose - 0.10) + fwd * 0.13)
    if mode == "plague":
        w_brim = brim(f"{gid}_wax_brim", 0.65, 0.095, dome_paint, ease=ease_d - 0.002, rows=5, n=40, droop=0.014)
        w_brim.rigid_joint = "Head"
        parts.append(w_brim)
        parts.append(horn(
            f"{gid}_herb_beak",
            [p_snout - fwd * 0.004, p_snout + fwd * 0.062 - up * 0.015, p_snout + fwd * 0.112 - up * 0.042],
            0.030, 0.007, face_paint, n=12, rows=7, rigid_joint="Head",
        ))
    elif mode == "rebreather":
        parts.append(horn(f"{gid}_bellows_snout", [p_snout - fwd * 0.004, p_snout + fwd * 0.052 - up * 0.020], 0.025, 0.019, rim_paint, n=12, rows=6, rigid_joint="Head"))
    elif mode == "rad":
        for sgn, tag in ((-1.0, "R"), (1.0, "L")):
            p_chk = _nearest_pt(fp_flat, a + (b - a) * 0.18 + left * (sgn * 0.050) + fwd * 0.11)
            parts.append(horn(f"{gid}_filter_{tag}", [p_chk - fwd * 0.003, p_chk + fwd * 0.034 + left * (sgn * 0.022) - up * 0.015], 0.021, 0.023, rim_paint, n=10, rows=5, rigid_joint="Head"))
    elif mode == "acid":
        parts.append(horn(f"{gid}_lime_scrubber", [p_snout - fwd * 0.004, p_snout + fwd * 0.052 - up * 0.024], 0.026, 0.024, rim_paint, n=12, rows=6, rigid_joint="Head"))
    return parts


def _tall_flat_crowned_undertaker_hat(gid: str, hat_paint: Any, band_paint: Any) -> List[Part]:
    """`ossuary_undertaker`: Somber tall flat-crowned mourning hat w/ wide brim & occipital mourning veil."""
    a, b, up, bk, left = head_frame()
    skull = _spherical_skull_bowl(f"{gid}_skull_liner", hat_paint, f_brow=0.635, f_low=-0.095, ease=0.019)
    hat_brim = brim(f"{gid}_brim", 0.65, 0.082, hat_paint, ease=0.017, rows=5, n=40, droop=0.010)
    hat_brim.rigid_joint = "Head"
    # Tall flat-crowned cylinder (`11 cm` rise above brow) closed cleanly at its flat top roof
    c_base = a + (b - a) * 0.66
    c_top = c_base + up * 0.115
    cyl = horn(f"{gid}_flat_crown", [c_base, c_base + up * 0.058, c_top], 0.098, 0.104, hat_paint, n=36, rows=7, rigid_joint="Head")
    cap_disc = rosette(f"{gid}_crown_roof", c_top, up, left, 0.104, hat_paint, n=36, thick=0.006, rigid_joint="Head")
    m_band = crown_band(f"{gid}_mourning_ribbon", band_paint, f0=0.65, f1=0.77, ease=0.023, flare=0.004, rows=4, n=38)
    return [skull, hat_brim, cyl, cap_disc, m_band]


def _pleated_baker_toque(gid: str, linen_paint: Any, band_paint: Any) -> List[Part]:
    """`guild_baker_brewer`: 16-flute pleated white-linen baker's toque cap."""
    bowl = _spherical_skull_bowl(f"{gid}_toque", linen_paint, f_brow=0.635, f_low=-0.09, ease=0.0195, crown_lift=0.020, bulge=0.024, rows=16, n=48)
    a, b, up, bk, left = head_frame()
    R_b, C_b = bowl.P.shape[:2]
    angs = np.linspace(0.0, 2.0 * math.pi, C_b, endpoint=False)
    for ri in range(2, R_b - 1):
        u_r = math.sin(math.pi * (ri - 1) / float(R_b - 2))
        for cj, an in enumerate(angs):
            pleat = abs(math.cos(8.0 * an))  # 16 crisp baker's toque pleats!
            d_out = bk * math.cos(an) + left * math.sin(an)
            bowl.P[ri, cj] += d_out * (0.0055 * u_r * pleat) + up * (0.018 * (ri / float(R_b - 1)))
    t_band = crown_band(f"{gid}_band", band_paint, f0=0.63, f1=0.74, ease=0.022, flare=0.005, rows=5, n=40)
    return [bowl, t_band]


def _hzm_sleeves(gid: str, paint: Any, end: str = "wrist", ease: float = 0.016, ease_end: float = 0.0075, rows: int = 14, n: int = 28) -> List[Part]:
    out = []
    for s in (L, R):
        a, e, h = J(s + "Arm"), J(s + "ForeArm"), J(s + "Hand")
        if end == "cap":
            path, ee, r_use = [a, a + (e - a) * 0.36], 0.013, 7
        elif end == "elbow":
            path, ee, r_use = [a, a + (e - a) * 0.88], 0.011, 10
        elif end == "asymmetric_survivor":
            if s == L:
                path, ee, r_use = [a, e, e + (h - e) * 0.84], ease_end, rows
            else:
                path, ee, r_use = [a, a + (e - a) * 0.72], 0.011, 9
        else:
            path, ee, r_use = [a, e, e + (h - e) * 0.84], ease_end, rows
        out.append(limb_tube(
            f"{gid}_slv_{s[0]}", None, None, ease, paint, n=n, rows=r_use,
            ease_end=ee, start_back=0.055, path=path, bvh=core.BVH_A,
            rmax=0.135, role="sleeve", side=s[0],
        ))
    return out


def _proud_shawl(name: str, width: float, paint: Any, host_parts: Any, drop: float = 0.095, clearance: float = 0.0102) -> Part:
    from captives_and_arena_native import _proud_shawl as _cap_shawl
    return _cap_shawl(name, width, paint, host_parts, drop=drop, clearance=clearance, bare_trunk=False)


def _proud_chest_bib(name: str, z_bot: float, z_top: float, width: float, paint: Any, host_parts: Any, clearance: float = 0.0100) -> Part:
    rows_b, cols_b = 11, 25
    zs = np.linspace(float(z_top), float(z_bot), rows_b)
    hw = 0.5 * min(float(width), 0.20)
    xs = np.linspace(-hw, hw, cols_b)
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf):
        surf = surf[(surf[:, 1] < 0.01) & (np.abs(surf[:, 0]) <= hw + 0.045)]
    Q = np.zeros((rows_b, cols_b, 3), dtype=np.float64)
    for r_i, pz in enumerate(zs):
        c2 = spine_at(min(pz, core.TOP))[:2]
        clr = clearance + 0.0020 * math.sin(math.pi * r_i / max(rows_b - 1, 1))
        z_m = (np.abs(surf[:, 2] - pz) <= 0.022) if (surf is not None and len(surf)) else None
        tv = surf[z_m] if (z_m is not None and z_m.any()) else surf
        for c_i, px in enumerate(xs):
            d_raw = np.array([px - float(c2[0]), -0.14], dtype=np.float64)
            u_xy = d_raw / max(float(np.linalg.norm(d_raw)), 1e-6)
            r_req = 0.135
            if tv is not None and len(tv):
                tv_d = tv[:, :2] - c2[None, :]
                tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
                sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.24)
                if sec.any():
                    r_req = float(tv_r[sec].max()) + clr
            Q[r_i, c_i] = [float(c2[0]) + u_xy[0] * r_req, float(c2[1]) + u_xy[1] * r_req, pz]
    pt = Part(name, Q, False, ["body"] * rows_b, paint, role="band")
    pt.no_conform = True
    return pt


def _proud_crossed_sash(name: str, paint: Any, host_parts: Any, width: float = 0.062, clearance: float = 0.0108) -> Part:
    from captives_and_arena_native import _proud_crossed_sash as _cap_sash
    return _cap_sash(name, paint, host_parts, width=width, clearance=clearance, bare_trunk=False)


def _proud_belt(name: str, z_bot: float, z_top: float, paint: Any, host_parts: Any, clearance: float = 0.0095, extra_kilt_ease: float = 0.018) -> Part:
    from captives_and_arena_native import _proud_belt as _cap_belt
    return _cap_belt(name, z_bot, z_top, paint, host_parts, clearance=clearance, bare_trunk=False, extra_kilt_ease=extra_kilt_ease)


def _conform_front_ornament(part: Part, host_parts: Any, clearance: float = 0.0030) -> Part:
    surf = _dense_surface_pts(host_parts)
    if surf is not None and len(surf) >= 8:
        P_fl = part.P.reshape(-1, 3)
        zc = float(P_fl[:, 2].mean())
        c2 = spine_at(min(max(zc, core.CROTCH), core.TOP))[:2]
        xc, yc = float(P_fl[:, 0].mean()), float(P_fl[:, 1].mean())
        u_dir = np.array([xc - float(c2[0]), yc - float(c2[1])], dtype=np.float64)
        un = float(np.linalg.norm(u_dir))
        u_dir = (u_dir / un) if un > 1e-6 else np.array([0.0, -1.0], dtype=np.float64)
        rx = max(0.016, 0.5 * float(P_fl[:, 0].max() - P_fl[:, 0].min()))
        rz = max(0.016, 0.5 * float(P_fl[:, 2].max() - P_fl[:, 2].min()))
        near = surf[(np.abs(surf[:, 0] - xc) <= rx + 0.008) & (np.abs(surf[:, 2] - zc) <= rz + 0.008) & (surf[:, 1] < 0.02)]
        if len(near):
            v_back = float(((P_fl[:, :2] - c2[None, :]) @ u_dir).min())
            h_front = float(((near[:, :2] - c2[None, :]) @ u_dir).max())
            shift = (h_front + clearance) - v_back
            part.P[..., 0] += u_dir[0] * shift
            part.P[..., 1] += u_dir[1] * shift
        d_min = float(cKDTree(surf).query(part.P.reshape(-1, 3))[0].min())
        if d_min > 0.0065:
            pull = d_min - 0.0045
            part.P[..., 0] -= u_dir[0] * pull
            part.P[..., 1] -= u_dir[1] * pull
    part.no_conform = True
    return part


def _push_arm_out(part: Part, side: str, dr: float = 0.011) -> Part:
    from captives_and_arena_native import _push_arm_out as _cap_push
    return _cap_push(part, side, dr=dr)


def _hzm_sealed_gloves(gid: str, cuff_paint: Any, hand_paint: Any, finger_paint: Any = None, f0: float = 0.48, ease: float = 0.0155, knuckle_paint: Any = None) -> List[Part]:
    raw = list(full_gloves(gid, cuff_paint, hand_paint, finger_paint=finger_paint, f0=f0, ease=ease, knuckle_paint=knuckle_paint))
    pts = []
    for pt in raw:
        nm = getattr(pt, "name", "")
        if "_cuff_" in nm:
            side = L if nm.endswith("_L") else R
            c28 = sleeve(nm, side, cuff_paint or hand_paint, f0=f0, f1=1.00, ease=ease, flare=0.004, rows=9, n=28)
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
                    c28.P[r_i] = ctr + d * ((nrm + 0.0070) / np.maximum(nrm, 1e-6))
            pts.append(c28)
        elif "_palm_" in nm:
            for r_i in (0, 1, 2):
                ctr = pt.P[r_i].mean(axis=0)
                d = pt.P[r_i] - ctr
                nrm = np.linalg.norm(d, axis=1, keepdims=True)
                pt.P[r_i] = ctr + d * ((nrm + 0.0040) / np.maximum(nrm, 1e-6))
            pts.append(pt)
        else:
            pts.append(pt)
    return pts


def _hzm_forearm_cuffs(gid: str, paint: Any, f0: float = 0.56, f1: float = 0.97, ease: float = 0.0152) -> List[Part]:
    pts = []
    for side, tag in ((L, "L"), (R, "R")):
        c28 = sleeve(f"{gid}_{tag}", side, paint, f0=f0, f1=f1, ease=ease, flare=0.003, rows=8, n=28)
        c28.role = "cuff"
        c28.side = side[0]
        R_c = c28.P.shape[0]
        for r_i in range(R_c):
            ctr = c28.P[r_i].mean(axis=0)
            d = c28.P[r_i] - ctr
            nrm = np.linalg.norm(d, axis=1, keepdims=True)
            if r_i == R_c - 1:
                c28.P[r_i] = ctr + d * 0.64
            elif r_i == 0:
                c28.P[r_i] = ctr + d * ((nrm + 0.0072) / np.maximum(nrm, 1e-6))
            else:
                c28.P[r_i] = ctr + d * ((nrm + 0.0066) / np.maximum(nrm, 1e-6))
        pts.append(c28)
    return pts


def _hzm_trousers(gid: str, paint: Any, ease: float = 0.011, ease_end: float = 0.0075, bag: float = 0.004, cuff: Optional[float] = None) -> List[Part]:
    cuff_use = (core.ANKLE + 0.028) if cuff is None else cuff
    pts = list(trousers(gid, paint, ease=ease, ease_end=ease_end, cuff=cuff_use, bag=bag, rows=15, n=24))
    if pts and pts[0].P.ndim == 3 and pts[0].P.shape[0] >= 2:
        pts[0].P[0, :, 2] = np.maximum(pts[0].P[0, :, 2], core.WAIST + 0.022)
    return pts


def _safe_boots(gid: str, sole_paint: Any, body_paint: Any, top: float = 0.38, ease_top: float = 0.016, **kw: Any) -> List[Part]:
    bt = list(boots(gid, sole_paint, body_paint, top=top, ease_top=ease_top, **kw))
    for pt in bt:
        if getattr(pt, "P", None) is not None:
            pt.P[..., 2] = np.maximum(pt.P[..., 2], 0.0002)
    return bt


def _dorsal_pad(gid: str, pad_paint: Any, z_off: float = -0.012, pad_size: Tuple[float, float, float] = (0.19, 0.040, 0.22), host_torso: Any = None) -> Tuple[Part, np.ndarray]:
    from captives_and_arena_native import _two_surface_dorsal_pad as _cap_pad
    return _cap_pad(gid, pad_paint, host_torso=host_torso, z_off=z_off, pad_size=pad_size)


def _seat_blob_on_pad(y_surf: float, depth_y: float, z_val: float, x_val: float = 0.0, sink: float = 0.003) -> np.ndarray:
    return np.array([float(x_val), float(y_surf) - float(sink) + 0.125 * float(depth_y), float(z_val)], dtype=np.float64)


def _seat_cyl_on_pad(y_surf: float, radius: float, p0_xz: Tuple[float, float], p1_xz: Tuple[float, float], sink: float = 0.003) -> List[np.ndarray]:
    cy = float(y_surf) - float(sink) + float(radius)
    return [
        np.array([float(p0_xz[0]), cy, float(p0_xz[1])], dtype=np.float64),
        np.array([float(p1_xz[0]), cy, float(p1_xz[1])], dtype=np.float64),
    ]


def _mark_rigid_dorsal(parts: Sequence[Any]) -> List[Part]:
    out = gnat._flatten_parts(parts)
    for pt in out:
        pt.no_conform = True
        pt.role = "drape"
    return out


def _build_single_wall_torso(
    gid: str,
    trunk_paint: Any,
    sleeve_paint: Any,
    belt_paint: Any,
    collar_paint: Any = None,
    collar_high: float = 0.032,
    long_coat: bool = True,
    z_coat_hem: Optional[float] = None,
    slv_end: str = "wrist",
    ease: float = 0.024,
    flare: float = 0.085,
    shawl_paint: Any = None,
    shawl_w: float = 0.120,
    shawl_drop: float = 0.098,
    bib_paint: Any = None,
    bib_w: float = 0.19,
    sash_paint: Any = None,
    sash_w: float = 0.060,
    pauldron_paint: Any = None,
    custom_trunk_pbr: Optional[Any] = None,
) -> Tuple[List[Part], Part, List[Part], Part]:
    if long_coat:
        z_hem = (core.KNEE - 0.045) if z_coat_hem is None else float(z_coat_hem)
        trunk = torso_tube(
            f"{gid}_coat", z_hem, core.TOP - 0.004, ease=ease,
            paint=trunk_paint, n=48, hang_from=core.WAIST - 0.020, flare=flare, rows=21,
        )
    else:
        trunk = torso_tube(
            f"{gid}_suit", core.WAIST - 0.062, core.TOP - 0.004, ease=ease,
            paint=trunk_paint, n=46, rows=15,
        )
    if custom_trunk_pbr is not None:
        trunk.custom_pbr_fn = custom_trunk_pbr

    slvs = _hzm_sleeves(gid, sleeve_paint, end=slv_end)
    _pre_expand_trunk_for_sleeves(trunk, slvs)

    parts: List[Part] = [trunk, stand_collar(f"{gid}_col", collar_paint or trunk_paint, high=collar_high), *slvs]
    host_stack: List[Part] = [trunk]

    if shawl_paint is not None:
        sh = _proud_shawl(f"{gid}_yoke", shawl_w, shawl_paint, host_stack, drop=shawl_drop, clearance=0.0102)
        parts.append(sh)
        host_stack.append(sh)

    if bib_paint is not None:
        bib = _proud_chest_bib(f"{gid}_bib", core.WAIST + 0.028, core.TOP - 0.078, bib_w, bib_paint, host_stack, clearance=0.0100)
        parts.append(bib)
        host_stack.append(bib)

    if sash_paint is not None:
        cs = _proud_crossed_sash(f"{gid}_bandolier", sash_paint, host_stack, width=sash_w, clearance=0.0108)
        parts.append(cs)
        host_stack.append(cs)

    if pauldron_paint is not None:
        for s_arm in (L, R):
            for pp in articulated_pauldron(gid, s_arm, pauldron_paint, trim_paint=belt_paint, lames=2, haute_piece=False, ease=0.022):
                parts.append(_push_arm_out(pp, s_arm, dr=0.011))

    blt = _proud_belt(
        f"{gid}_belt", core.WAIST - 0.048, core.WAIST + 0.026,
        belt_paint, host_stack, clearance=0.0095, extra_kilt_ease=(0.0 if long_coat else 0.018),
    )
    parts.append(blt)
    return parts, trunk, host_stack, blt


# ===========================================================================================================
# 4. BUILD ALL 14 M+F HAZMAT & CIVIC TRADES TIERS (`84M + 84F = 168` 1K PBR PIECES)
# ===========================================================================================================

ALL_14_TIERS: List[str] = [
    "hypobaric_pass_rebreather",
    "valley_rad_delver",
    "fumarole_acid_suit",
    "blade_plague_doctor",
    "copper_hardhat_diver",
    "cryo_vault_sleeper",
    "tattered_stasis_survivor",
    "town_blacksmith",
    "butcher_tanner",
    "guild_baker_brewer",
    "tavern_innkeeper",
    "harbour_stevedore",
    "town_chirurgeon",
    "ossuary_undertaker",
]


def build_hazmat_and_trades_for_sex(sex: str, tier_filter: Optional[Sequence[str]] = None) -> List[Dict[str, Any]]:
    want = set(tier_filter) if tier_filter else set(ALL_14_TIERS)
    entries: List[Dict[str, Any]] = []
    a, b, up, bk, left = head_frame()
    fwd = -bk

    brass_p = P("hzm_bellows_brass", 0.03, fabric="metal.brass")
    iron_p = P("iron", 0.04, fabric="metal.iron")
    mica_lens_p = P("hzm_rad_amber", 0.02, fabric="glass.moonglass.leaded")
    glass_lens_p = P("hzm_lens_void", 0.02, fabric="glass.moonglass.leaded")

    # -------------------------------------------------------------------------------------------------------
    # 1. hypobaric_pass_rebreather — High-altitude brass/canvas rebreather mask, quilted pressure-parka, hose harness
    # -------------------------------------------------------------------------------------------------------
    if "hypobaric_pass_rebreather" in want:
        gid_h = f"hzm_{sex}_hypobaric_rebreather_helm"
        fur_cowl_p = P("hzm_pass_ochre", 0.05, [B("bottom", 0.0, 0.04, "solid", "fur")], fabric="cloth.canvas.oiled")
        rb_parts = _sealed_hazmat_head_outside_in(
            gid_h, fur_cowl_p, P("leather", 0.05, fabric="leather.cuir_bouilli"),
            brass_p, mica_lens_p, mode="rebreather",
        )
        entries.append(compile_hzm_piece(gid_h, "High-Altitude Brass & Canvas Hypobaric Rebreather Mask", "head", rb_parts, covers_hair=True, covers_face=True, full_head_hide=True))

        gid_t = f"hzm_{sex}_hypobaric_parka"
        pk_p = P("hzm_pass_ochre", 0.05, [
            B("bottom", 0.0, 0.05, "solid", "fur"),
        ], [PN(0.0, 1.0, "diamond_quilt", "saddle", "hzm_pass_ochre", 0.18)], fabric="cloth.quilted.diamond")
        hose_sash_p = P("hzm_tar_pitch", 0.04, [B("top", 0.0, 0.02, "beads", "hzm_bellows_brass", "hzm_tar_pitch", 0.03)], fabric="rubber.tyre")
        pk_parts, pk_trunk, pk_hosts, _ = _build_single_wall_torso(
            gid_t, pk_p, pk_p, brass_p,
            collar_paint=P("fur", 0.06, fabric="fur.wolf"),
            long_coat=False, slv_end="wrist", ease=0.024,
            sash_paint=hose_sash_p, sash_w=0.058,
        )
        p_dial, n_dial = _snap_to_part(pk_trunk, chest_front(core.CHEST + 0.035, 0.024, x=-0.048), push=0.004)
        pk_gauge = rosette(f"{gid_t}_barometer_dial", p_dial, n_dial, left, 0.026, brass_p, n=12, thick=0.009)
        _conform_front_ornament(pk_gauge, pk_hosts, clearance=0.0098)
        pk_parts.append(pk_gauge)
        entries.append(compile_hzm_piece(gid_t, "Quilted High-Pass Pressure-Parka & Corrugated Hose Harness", "torso", pk_parts))

        gid_g = f"hzm_{sex}_hypobaric_gauntlets"
        entries.append(compile_hzm_piece(gid_g, "Fur-Cuffed Barometric Mountaineer Gauntlets", "gloves", _hzm_sealed_gloves(gid_g, P("fur", 0.06, fabric="fur.wolf"), P("saddle", 0.05, fabric="leather.buckskin"), knuckle_paint=brass_p)))

        gid_l = f"hzm_{sex}_hypobaric_trousers"
        entries.append(compile_hzm_piece(gid_l, "Quilted Goose-Down High-Pass Pressure Breeches", "legs", _hzm_trousers(gid_l, pk_p), legged=True))

        gid_f = f"hzm_{sex}_hypobaric_crampon_boots"
        entries.append(compile_hzm_piece(gid_f, "Brass-Crampon Insulated Pass Mukluks", "feet", _safe_boots(gid_f, iron_p, P("saddle", 0.05, fabric="leather.cuir_bouilli"), top=0.42, cuff_paint=P("fur", 0.06, fabric="fur.wolf"))))

        gid_b = f"hzm_{sex}_hypobaric_bellows_pack"
        pad, p_out = _dorsal_pad(gid_b, pk_p, host_torso=pk_parts)
        cyl_l = horn(f"{gid_b}_o2_cyl_L", _seat_cyl_on_pad(p_out[1], 0.035, (p_out[0] + 0.055, p_out[2] - 0.10), (p_out[0] + 0.055, p_out[2] + 0.11)), 0.036, 0.034, brass_p, n=12, rows=6, rigid_joint="Spine2")
        cyl_r = horn(f"{gid_b}_o2_cyl_R", _seat_cyl_on_pad(p_out[1], 0.035, (p_out[0] - 0.055, p_out[2] - 0.10), (p_out[0] - 0.055, p_out[2] + 0.11)), 0.036, 0.034, brass_p, n=12, rows=6, rigid_joint="Spine2")
        entries.append(compile_hzm_piece(gid_b, "Twin Brass Chlorate-Candle & Bellows Rebreather Pack", "back", _mark_rigid_dorsal([pad, cyl_l, cyl_r])))

    # -------------------------------------------------------------------------------------------------------
    # 2. valley_rad_delver — Leaded rubberized radiation hood, dosimeter chest-rig, heavy sealed gauntlets & boots
    # -------------------------------------------------------------------------------------------------------
    if "valley_rad_delver" in want:
        gid_h = f"hzm_{sex}_rad_delver_hood"
        lead_p = P("hzm_lead_slate", 0.05, [B("bottom", 0.0, 0.05, "solid", "hzm_diver_copper")], fabric="cloth.lead.oiled")
        cop_p = P("hzm_diver_copper", 0.03, fabric="metal.bronze")
        rd_parts = _sealed_hazmat_head_outside_in(gid_h, lead_p, lead_p, cop_p, mica_lens_p, mode="rad", custom_dome_pbr=pbr_leaded_faraday_smock())
        entries.append(compile_hzm_piece(gid_h, "Leaded Rubberized Radiation Hood & Amber Leaded-Glass Respirator", "head", rd_parts, covers_hair=True, covers_face=True, full_head_hide=True))

        gid_t = f"hzm_{sex}_rad_faraday_smock"
        rd_t_parts, _, rd_hosts, _ = _build_single_wall_torso(
            gid_t, lead_p, lead_p, cop_p,
            collar_paint=cop_p, long_coat=True, slv_end="wrist", ease=0.025, flare=0.088,
            shawl_paint=cop_p, shawl_w=0.120, shawl_drop=0.092,
            sash_paint=cop_p, sash_w=0.052,
            custom_trunk_pbr=pbr_leaded_faraday_smock(),
        )
        p_dos, _ = _snap_to_part(rd_hosts, chest_front(core.CHEST + 0.03, 0.026, x=0.050), push=0.004)
        rd_dos = blob(f"{gid_t}_dosimeter", p_dos, (0.038, 0.018, 0.052), P("hzm_dosimeter", 0.02, [B("top", 0.0, 0.02, "solid", "hzm_diver_copper")], fabric="glass.moonglass.leaded"), n=10, rows=5, out=FRONT)
        rd_dos.pbr = {"emissive": HZM_HEX["hzm_dosimeter"], "emissive_energy": 1.6}
        _conform_front_ornament(rd_dos, rd_hosts, clearance=0.0098)
        rd_t_parts.append(rd_dos)
        entries.append(compile_hzm_piece(gid_t, "Leaded Faraday Radiation Smock & Glowing Dosimeter Chest-Rig", "torso", rd_t_parts))

        gid_g = f"hzm_{sex}_rad_lead_gloves"
        entries.append(compile_hzm_piece(gid_g, "Heavy Sealed Leaded-Rubber & Copper Vault Gauntlets", "gloves", _hzm_sealed_gloves(gid_g, cop_p, P("hzm_lead_slate", 0.05, fabric="rubber.tyre"))))

        gid_l = f"hzm_{sex}_rad_lead_trousers"
        entries.append(compile_hzm_piece(gid_l, "Leaded Rubberized Anomaly Delver Trousers", "legs", _hzm_trousers(gid_l, lead_p), legged=True))

        gid_f = f"hzm_{sex}_rad_vault_boots"
        entries.append(compile_hzm_piece(gid_f, "Heavy Sealed Copper-Grounded Lead Vault Boots", "feet", _safe_boots(gid_f, P("hzm_tar_pitch", 0.06, fabric="rubber.tyre"), P("hzm_lead_slate", 0.05, [B("top", 0.0, 0.04, "solid", "hzm_rad_amber")], fabric="rubber.tyre"), top=0.42)))

        gid_b = f"hzm_{sex}_rad_geiger_pack"
        pad, p_out = _dorsal_pad(gid_b, lead_p, host_torso=rd_t_parts)
        gb_sz = (0.19, 0.070, 0.23)
        gbox = blob(f"{gid_b}_scrubber_case", _seat_blob_on_pad(p_out[1], gb_sz[1], p_out[2]), gb_sz, P("hzm_diver_copper", 0.03, [B("top", 0.0, 0.04, "solid", "hzm_dosimeter")], fabric="metal.bronze"), n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2")
        entries.append(compile_hzm_piece(gid_b, "Faraday Grounding-Coil & Phosphor Dosimeter Pack", "back", _mark_rigid_dorsal([pad, gbox])))

    # -------------------------------------------------------------------------------------------------------
    # 3. fumarole_acid_suit — Vulcanized sulfur-proof hood w/ mica lenses, waxed apron, acid-resistant waders
    # -------------------------------------------------------------------------------------------------------
    if "fumarole_acid_suit" in want:
        gid_h = f"hzm_{sex}_acid_fumarole_hood"
        acid_p = P("hzm_acid_sulphur", 0.05, [B("bottom", 0.0, 0.06, "solid", "hzm_tar_pitch")], fabric="cloth.oilskin.tarred_seams")
        pitch_p = P("hzm_tar_pitch", 0.05, fabric="rubber.tyre")
        ac_parts = _sealed_hazmat_head_outside_in(gid_h, acid_p, acid_p, pitch_p, mica_lens_p, mode="acid", custom_dome_pbr=pbr_vulcanized_sulfur_oilskin())
        entries.append(compile_hzm_piece(gid_h, "Vulcanized Sulfur-Proof Fumarole Hood w/ Mica Lenses", "head", ac_parts, covers_hair=True, covers_face=True, full_head_hide=True))

        gid_t = f"hzm_{sex}_acid_oilskin_coat"
        ac_t_parts, _, _, _ = _build_single_wall_torso(
            gid_t, acid_p, acid_p, pitch_p,
            collar_paint=pitch_p, long_coat=True, slv_end="wrist", ease=0.025, flare=0.090,
            shawl_paint=acid_p, shawl_w=0.124, shawl_drop=0.100,
            bib_paint=pitch_p, bib_w=0.19,
            custom_trunk_pbr=pbr_vulcanized_sulfur_oilskin(),
        )
        entries.append(compile_hzm_piece(gid_t, "Vulcanized Sulfur-Proof Coat & Waxed Tar-Pitch Acid Apron", "torso", ac_t_parts))

        gid_g = f"hzm_{sex}_acid_rubber_gloves"
        entries.append(compile_hzm_piece(gid_g, "Vulcanized Coal-Tar Acid-Handling Gauntlets", "gloves", _hzm_sealed_gloves(gid_g, acid_p, pitch_p)))

        gid_l = f"hzm_{sex}_acid_oilskin_waders"
        waders = _hzm_trousers(gid_l, acid_p)
        waders[0].custom_pbr_fn = pbr_vulcanized_sulfur_oilskin()
        entries.append(compile_hzm_piece(gid_l, "Tar-Pitched Acid-Resistant Sulfur Waders", "legs", waders, legged=True))

        gid_f = f"hzm_{sex}_acid_wader_boots"
        entries.append(compile_hzm_piece(gid_f, "Pitch-Sealed Sulfur-Vent Rubber Wader Boots", "feet", _safe_boots(gid_f, pitch_p, pitch_p, top=0.44, cuff_paint=acid_p)))

        gid_b = f"hzm_{sex}_acid_lime_scrubber"
        pad, p_out = _dorsal_pad(gid_b, pitch_p, host_torso=ac_t_parts)
        vat = horn(
            f"{gid_b}_lime_tank",
            _seat_cyl_on_pad(p_out[1], 0.058, (p_out[0], p_out[2] - 0.11), (p_out[0], p_out[2] + 0.12)),
            0.060, 0.056,
            P("hzm_tanner_lime", 0.05, [B("top", 0.0, 0.04, "solid", "hzm_tar_pitch"), B("bottom", 0.0, 0.04, "solid", "hzm_acid_sulphur")], fabric="metal.tin.patchwork"),
            n=14, rows=7, rigid_joint="Spine2",
        )
        entries.append(compile_hzm_piece(gid_b, "Slaked-Lime Alkaline Mist-Neutralizer Tank", "back", _mark_rigid_dorsal([pad, vat])))

    # -------------------------------------------------------------------------------------------------------
    # 4. blade_plague_doctor — Beaked leather miasma mask w/ glass oculars, waxed ankle-length coat, wide hat
    # -------------------------------------------------------------------------------------------------------
    if "blade_plague_doctor" in want:
        gid_h = f"hzm_{sex}_plague_beak_hat"
        plg_wax = P("hzm_plague_wax", 0.04, [B("bottom", 0.0, 0.04, "solid", "hzm_quarantine_red")], fabric="leather.polished")
        plg_beak = P("hzm_plague_bone", 0.04, [B("top", 0.0, 0.03, "solid", "hzm_bellows_brass")], fabric="leather.cuir_bouilli")
        pl_parts = _sealed_hazmat_head_outside_in(gid_h, plg_wax, plg_beak, brass_p, glass_lens_p, mode="plague")
        entries.append(compile_hzm_piece(gid_h, "Wide Quarantine Hat & Beaked Leather Miasma Mask w/ Glass Oculars", "head", pl_parts, covers_hair=True, covers_face=True, full_head_hide=True))

        gid_t = f"hzm_{sex}_plague_waxed_greatcoat"
        pl_sash_p = P("hzm_quarantine_red", 0.04, [B("top", 0.0, 0.02, "beads", "hzm_bellows_brass", "hzm_quarantine_red", 0.03)], fabric="leather.polished")
        pl_t_parts, _, _, _ = _build_single_wall_torso(
            gid_t, plg_wax, plg_wax, brass_p,
            collar_paint=plg_wax, collar_high=0.038,
            long_coat=True, z_coat_hem=core.ANKLE + 0.14, slv_end="wrist", ease=0.025, flare=0.105,
            shawl_paint=plg_wax, shawl_w=0.122, shawl_drop=0.098,
            sash_paint=pl_sash_p, sash_w=0.058,
        )
        entries.append(compile_hzm_piece(gid_t, "Carbolic-Waxed Ankle-Length Plague Physician Greatcoat", "torso", pl_t_parts))

        gid_g = f"hzm_{sex}_plague_wax_gauntlets"
        entries.append(compile_hzm_piece(gid_g, "Carbolic-Sealed Waxed Leather Quarantine Gauntlets", "gloves", _hzm_sealed_gloves(gid_g, P("hzm_quarantine_red", 0.04, fabric="leather.polished"), plg_wax)))

        gid_l = f"hzm_{sex}_plague_wax_breeches"
        entries.append(compile_hzm_piece(gid_l, "Waxed Sable Quarantine Breeches", "legs", _hzm_trousers(gid_l, plg_wax), legged=True))

        gid_f = f"hzm_{sex}_plague_buckle_boots"
        entries.append(compile_hzm_piece(gid_f, "Brass-Buckled Quarantine Ward Boots", "feet", _safe_boots(gid_f, P("soot", 0.08), plg_wax, top=0.42, wraps=2, wrap_paint=brass_p)))

        gid_b = f"hzm_{sex}_plague_censer_rig"
        pad, p_out = _dorsal_pad(gid_b, plg_wax, host_torso=pl_t_parts)
        censer = horn(f"{gid_b}_fumigator", _seat_cyl_on_pad(p_out[1], 0.050, (p_out[0], p_out[2] - 0.11), (p_out[0], p_out[2] + 0.12)), 0.054, 0.048, P("hzm_bellows_brass", 0.03, [B("top", 0.0, 0.04, "solid", "hzm_quarantine_red")], fabric="metal.bronze"), n=14, rows=7, rigid_joint="Spine2")
        entries.append(compile_hzm_piece(gid_b, "Perforated Brass Miasma Fumigation Censer & Carbolic Tank", "back", _mark_rigid_dorsal([pad, censer])))

    # -------------------------------------------------------------------------------------------------------
    # 5. copper_hardhat_diver — Riveted spun-copper diving helmet w/ brass grille viewport, canvas drysuit, lead-soled boots
    # -------------------------------------------------------------------------------------------------------
    if "copper_hardhat_diver" in want:
        gid_h = f"hzm_{sex}_copper_diver_helmet"
        cop_div = P("hzm_diver_copper", 0.03, [B("bottom", 0.0, 0.06, "beads", "hzm_bellows_brass", "verdigris", 0.035)], fabric="metal.bronze")
        dv_parts = _sealed_hazmat_head_outside_in(
            gid_h, cop_div, cop_div, brass_p, glass_lens_p, mode="diver",
            custom_dome_pbr=pbr_riveted_spun_copper_diver(),
        )
        entries.append(compile_hzm_piece(gid_h, "Riveted Spun-Copper 12-Bolt Diving Helmet w/ Brass Grille Viewport", "head", dv_parts, covers_hair=True, covers_face=True, full_head_hide=True))

        gid_t = f"hzm_{sex}_copper_diver_dress"
        dv_canv = P("hzm_diver_canvas", 0.05, [
            B("bottom", 0.0, 0.05, "solid", "hzm_bellows_brass"),
        ], [PN(0.0, 1.0, "hzm_pat_ship", "hzm_tar_pitch", "hzm_diver_canvas", 0.22)], fabric="cloth.canvas.oiled")
        dv_lead_p = P("hzm_lead_slate", 0.05, [B("top", 0.0, 0.03, "solid", "hzm_bellows_brass")], fabric="metal.iron")
        dv_t_parts, _, dv_hosts, _ = _build_single_wall_torso(
            gid_t, dv_canv, dv_canv, dv_lead_p,
            collar_paint=brass_p, long_coat=False, slv_end="wrist", ease=0.024,
            shawl_paint=cop_div, shawl_w=0.125, shawl_drop=0.102,
            pauldron_paint=cop_div,
        )
        dv_hosts[-1].custom_pbr_fn = pbr_riveted_spun_copper_diver()
        p_lw, _ = _snap_to_part(dv_hosts, chest_front(core.CHEST - 0.012, 0.026), push=0.004)
        dv_lead = blob(f"{gid_t}_lead_weight", p_lw, (0.088, 0.022, 0.096), dv_lead_p, n=12, rows=6, out=FRONT)
        _conform_front_ornament(dv_lead, dv_hosts, clearance=0.0098)
        dv_t_parts.append(dv_lead)
        entries.append(compile_hzm_piece(gid_t, "Waterproofed Canvas Drysuit, 12-Bolt Copper Corselet & Lead Weight", "torso", dv_t_parts))

        gid_g = f"hzm_{sex}_copper_diver_gloves"
        entries.append(compile_hzm_piece(gid_g, "Brass-Clamped Waterproof Rubber Drysuit Gauntlets", "gloves", _hzm_sealed_gloves(gid_g, brass_p, P("hzm_tar_pitch", 0.05, fabric="rubber.tyre"))))

        gid_l = f"hzm_{sex}_copper_diver_trousers"
        entries.append(compile_hzm_piece(gid_l, "Waterproofed Canvas Deep-Salvage Drysuit Trousers", "legs", _hzm_trousers(gid_l, dv_canv), legged=True))

        gid_f = f"hzm_{sex}_copper_diver_leadboots"
        entries.append(compile_hzm_piece(gid_f, "Heavy Lead-Soled & Spun-Copper Salvage Diver Boots", "feet", _safe_boots(gid_f, dv_lead_p, cop_div, top=0.40, cuff_paint=brass_p)))

        gid_b = f"hzm_{sex}_copper_diver_airtanks"
        pad, p_out = _dorsal_pad(gid_b, cop_div, host_torso=dv_t_parts)
        t_l = horn(f"{gid_b}_air_L", _seat_cyl_on_pad(p_out[1], 0.036, (p_out[0] + 0.058, p_out[2] - 0.11), (p_out[0] + 0.058, p_out[2] + 0.12)), 0.038, 0.036, cop_div, n=12, rows=6, rigid_joint="Spine2")
        t_r = horn(f"{gid_b}_air_R", _seat_cyl_on_pad(p_out[1], 0.036, (p_out[0] - 0.058, p_out[2] - 0.11), (p_out[0] - 0.058, p_out[2] + 0.12)), 0.038, 0.036, P("verdigris", 0.04, fabric="metal.bronze.verdigris"), n=12, rows=6, rigid_joint="Spine2")
        t_l.custom_pbr_fn = pbr_riveted_spun_copper_diver()
        entries.append(compile_hzm_piece(gid_b, "Twin Riveted Copper & Verdigris Air-Reservoir Manifold", "back", _mark_rigid_dorsal([pad, t_l, t_r])))

    # -------------------------------------------------------------------------------------------------------
    # 6. cryo_vault_sleeper — Pre-Cataclysm silvered thermal stasis jumpsuit, cryo-port collar, soft pod-boots
    # -------------------------------------------------------------------------------------------------------
    if "cryo_vault_sleeper" in want:
        gid_h = f"hzm_{sex}_cryo_telemetry_band"
        cryo_p = P("hzm_cryo_silver", 0.03, [B("bottom", 0.0, 0.04, "solid", "hzm_cryo_cyan")], fabric="cloth.voidsuit.mlis")
        cr_hb = head_rings(f"{gid_h}_headband", 0.66, 0.73, 0.0042, cryo_p, n=38, rows=5)
        cr_hb.rigid_joint = "Head"
        p_tem = cr_hb.P[2, 19].copy()
        cr_node = rosette(f"{gid_h}_neural_node", p_tem + fwd * 0.003, fwd, left, 0.015, P("hzm_cryo_cyan", 0.02, fabric="glass.moonglass.leaded"), n=10, thick=0.006, rigid_joint="Head")
        entries.append(compile_hzm_piece(gid_h, "Pre-Cataclysm Cryo-Pod Neural Telemetry Browband", "head", [cr_hb, cr_node], covers_hair=False))

        gid_t = f"hzm_{sex}_cryo_stasis_top"
        cryo_col_p = P("silver", 0.02, [B("top", 0.0, 0.02, "solid", "hzm_cryo_cyan")], fabric="metal.steel.brushed")
        cryo_belt_p = P("slate", 0.03, [B("top", 0.0, 0.02, "solid", "hzm_cryo_cyan")], fabric="armor.ancient.hex_weave")
        cr_t_parts, cr_trunk, cr_hosts, _ = _build_single_wall_torso(
            gid_t, cryo_p, cryo_p, cryo_belt_p,
            collar_paint=cryo_col_p, collar_high=0.040,
            long_coat=False, slv_end="wrist", ease=0.023,
            shawl_paint=cryo_col_p, shawl_w=0.106, shawl_drop=0.068,
            custom_trunk_pbr=pbr_silvered_cryo_stasis(tattered=False),
        )
        p_bio, n_bio = _snap_to_part(cr_trunk, chest_front(core.CHEST + 0.03, 0.022), push=0.004)
        cr_puck = rosette(f"{gid_t}_cryo_port", p_bio, n_bio, left, 0.028, P("hzm_cryo_cyan", 0.02, fabric="glass.moonglass.leaded"), n=14, thick=0.008)
        cr_puck.pbr = {"emissive": HZM_HEX["hzm_cryo_cyan"], "emissive_energy": 1.4}
        _conform_front_ornament(cr_puck, cr_hosts, clearance=0.0095)
        cr_t_parts.append(cr_puck)
        entries.append(compile_hzm_piece(gid_t, "Silvered Thermal Stasis Jumpsuit & Cryo-Port Collar", "torso", cr_t_parts))

        gid_g = f"hzm_{sex}_cryo_biometric_cuffs"
        entries.append(compile_hzm_piece(gid_g, "Silvered Cryo-Pod Biometric IV Wrist-Seals", "gloves", _hzm_forearm_cuffs(gid_g, cryo_p, f0=0.58, f1=0.97, ease=0.0152)))

        gid_l = f"hzm_{sex}_cryo_stasis_leggings"
        cr_legs = _hzm_trousers(gid_l, cryo_p, ease=0.010, ease_end=0.0072, bag=0.003)
        cr_legs[0].custom_pbr_fn = pbr_silvered_cryo_stasis(tattered=False)
        entries.append(compile_hzm_piece(gid_l, "Silvered Thermal Stasis Jumpsuit Leggings", "legs", cr_legs, legged=True))

        gid_f = f"hzm_{sex}_cryo_pod_slippers"
        entries.append(compile_hzm_piece(gid_f, "Soft-Soled Silvered Stasis Pod-Boots", "feet", _safe_boots(gid_f, P("slate", 0.04), cryo_p, top=0.36, ease_top=0.015)))

        gid_b = f"hzm_{sex}_cryo_umbilical_port"
        pad, p_out = _dorsal_pad(gid_b, cryo_p, pad_size=(0.17, 0.038, 0.20), host_torso=cr_t_parts)
        port = rosette(f"{gid_b}_cryo_socket", p_out + BACK_DIR * 0.005, BACK_DIR, left, 0.060, P("hzm_cryo_cyan", 0.02, [B("top", 0.0, 0.02, "solid", "silver")], fabric="metal.steel.brushed"), n=14, thick=0.016, rigid_joint="Spine2")
        entries.append(compile_hzm_piece(gid_b, "Frost-Rimed Dorsal Cryo-Umbilical Socket", "back", _mark_rigid_dorsal([pad, port])))

    # -------------------------------------------------------------------------------------------------------
    # 7. tattered_stasis_survivor — Weathered torn stasis suit wrapped in salvaged insulated foil & cordage
    # -------------------------------------------------------------------------------------------------------
    if "tattered_stasis_survivor" in want:
        gid_h = f"hzm_{sex}_survivor_bandage_band"
        mylar_p = P("hzm_mylar_gold", 0.03, [B("bottom", 0.0, 0.04, "solid", "silver")], fabric="cloth.mylar.foil")
        cord_p = P("hzm_hemp_rope", 0.06, fabric="straw.reed.plaited")
        sv_hb = head_rings(f"{gid_h}_headband", 0.66, 0.73, 0.0042, P("linen", 0.06, [B("bottom", 0.0, 0.03, "solid", "hzm_mylar_gold")], fabric=COTTON), n=38, rows=5)
        sv_hb.rigid_joint = "Head"
        entries.append(compile_hzm_piece(gid_h, "Salvaged Vault-Gauze & Foil Glare-Strip Browband", "head", [sv_hb], covers_hair=False))

        gid_t = f"hzm_{sex}_survivor_mylar_wrap"
        worn_cryo = P("ash", 0.06, [B("bottom", 0.0, 0.05, "solid", "slate")], fabric="cloth.voidsuit.mlis")
        sv_t_parts, _, _, _ = _build_single_wall_torso(
            gid_t, worn_cryo, worn_cryo, cord_p,
            collar_paint=worn_cryo, long_coat=False, slv_end="asymmetric_survivor", ease=0.024,
            sash_paint=mylar_p, sash_w=0.074,
            custom_trunk_pbr=pbr_silvered_cryo_stasis(tattered=True),
        )
        entries.append(compile_hzm_piece(gid_t, "Weathered Torn Stasis Suit Wrapped in Insulated Foil & Cordage", "torso", sv_t_parts))

        gid_g = f"hzm_{sex}_survivor_tape_wraps"
        tape_p = P("silver", 0.04, [B("top", 0.0, 0.03, "solid", "hzm_mylar_gold")], fabric="cloth.mylar.foil")
        entries.append(compile_hzm_piece(gid_g, "Salvaged Foil & Cordage Forearm Binds", "gloves", _hzm_forearm_cuffs(gid_g, tape_p, f0=0.56, f1=0.97, ease=0.0154)))

        gid_l = f"hzm_{sex}_survivor_patched_pants"
        pat_legs = _hzm_trousers(gid_l, worn_cryo)
        pat_legs[0].custom_pbr_fn = pbr_silvered_cryo_stasis(tattered=True)
        entries.append(compile_hzm_piece(gid_l, "Foil-Patched & Cord-Bound Torn Stasis Trousers", "legs", pat_legs, legged=True))

        gid_f = f"hzm_{sex}_survivor_lashed_boots"
        entries.append(compile_hzm_piece(gid_f, "Cord-Lashed Salvaged Stasis Pod-Boots", "feet", _safe_boots(gid_f, P("soot", 0.08), worn_cryo, top=0.38, wraps=3, wrap_paint=cord_p)))

        gid_b = f"hzm_{sex}_survivor_ration_roll"
        pad, p_out = _dorsal_pad(gid_b, worn_cryo, host_torso=sv_t_parts)
        rc_sz = (0.17, 0.058, 0.16)
        can = blob(f"{gid_b}_ration_case", _seat_blob_on_pad(p_out[1], rc_sz[1], p_out[2] - 0.035), rc_sz, P("hzm_cryo_white", 0.04, [B("top", 0.0, 0.03, "solid", "hzm_cryo_cyan")]), n=12, rows=6, out=BACK_DIR, rigid_joint="Spine2")
        roll = horn(f"{gid_b}_foil_bedroll", _seat_cyl_on_pad(p_out[1], 0.040, (p_out[0] - 0.095, p_out[2] + 0.065), (p_out[0] + 0.095, p_out[2] + 0.065)), 0.042, 0.042, mylar_p, n=12, rows=6, rigid_joint="Spine2")
        entries.append(compile_hzm_piece(gid_b, "Scavenged Vault Ration-Case & Insulated Foil Roll", "back", _mark_rigid_dorsal([pad, can, roll])))

    # -------------------------------------------------------------------------------------------------------
    # 8. town_blacksmith — Scorched thick bullhide smith's apron, rolled linen shirt, iron tongs belt, heavy work-boots
    # -------------------------------------------------------------------------------------------------------
    if "town_blacksmith" in want:
        gid_h = f"hzm_{sex}_smith_spark_goggles"
        pig_p = P("hzm_forge_pigskin", 0.05, [B("bottom", 0.0, 0.04, "solid", "hzm_ember_soot")], fabric="leather.foundry.pigskin")
        sm_cap = _spherical_skull_bowl(f"{gid_h}_skullcap", P("hzm_ember_soot", 0.05, fabric="leather.foundry.pigskin"), f_brow=0.635, f_low=-0.09, ease=0.019)
        sm_band = crown_band(f"{gid_h}_strap", pig_p, f0=0.635, f1=0.73, ease=0.022, flare=0.003, rows=5, n=38)
        sm_flat = sm_band.P.reshape(-1, 3)
        g_l = rosette(f"{gid_h}_mica_L", _nearest_pt(sm_flat, a + (b - a) * 0.67 + left * 0.034 + fwd * 0.11) + fwd * 0.004, fwd, left, 0.019, brass_p, n=12, thick=0.009, rigid_joint="Head")
        g_r = rosette(f"{gid_h}_mica_R", _nearest_pt(sm_flat, a + (b - a) * 0.67 - left * 0.034 + fwd * 0.11) + fwd * 0.004, fwd, left, 0.019, brass_p, n=12, thick=0.009, rigid_joint="Head")
        entries.append(compile_hzm_piece(gid_h, "Foundry Leather Skullcap & Brass Mica Spark-Goggles", "head", [sm_cap, sm_band, g_l, g_r], covers_hair=True))

        gid_t = f"hzm_{sex}_smith_pigskin_apron"
        sm_shirt_p = P("oat", 0.06, fabric=COTTON)
        sm_belt_p = leathery(P("hzm_ember_soot", 0.05, [B("top", 0.0, 0.02, "solid", "hzm_bellows_brass")]))
        sm_t_parts, _, _, sm_blt = _build_single_wall_torso(
            gid_t, pig_p, sm_shirt_p, sm_belt_p,
            collar_paint=sm_shirt_p, long_coat=True, slv_end="elbow", ease=0.024, flare=0.082,
            bib_paint=pig_p, bib_w=0.19,
            custom_trunk_pbr=pbr_trade_apron_over_coat("blacksmith"),
        )
        # 3D forged iron tongs slung at right hip of the smith's belt!
        p_tongs, n_tongs = _snap_to_part(sm_blt, np.array([-0.145, -0.04, core.WAIST - 0.01]), push=0.008)
        tongs_a = horn(f"{gid_t}_tongs_a", [p_tongs + up * 0.04, p_tongs - up * 0.14 + n_tongs * 0.010], 0.008, 0.005, iron_p, n=8, rows=6)
        tongs_b = horn(f"{gid_t}_tongs_b", [p_tongs + up * 0.04 + fwd * 0.014, p_tongs - up * 0.14 - fwd * 0.012 + n_tongs * 0.010], 0.008, 0.005, iron_p, n=8, rows=6)
        tongs_a.role = tongs_b.role = "band"
        tongs_a.no_conform = tongs_b.no_conform = True
        sm_t_parts.extend([tongs_a, tongs_b])
        entries.append(compile_hzm_piece(gid_t, "Scorched Thick Bullhide Smith's Apron, Rolled Linen Shirt & Tongs Belt", "torso", sm_t_parts))

        gid_g = f"hzm_{sex}_smith_forge_gauntlets"
        entries.append(compile_hzm_piece(gid_g, "Heat-Charred Welted Bullhide Forge Gauntlets", "gloves", _hzm_sealed_gloves(gid_g, pig_p, P("hzm_ember_soot", 0.06, fabric="leather.foundry.pigskin"))))

        gid_l = f"hzm_{sex}_smith_soot_trousers"
        entries.append(compile_hzm_piece(gid_l, "Clinker-Dusted Heavy Duck Forge Trousers", "legs", _hzm_trousers(gid_l, P("hzm_ember_soot", 0.06, fabric="cloth.canvas.duck.army")), legged=True))

        gid_f = f"hzm_{sex}_smith_iron_boots"
        entries.append(compile_hzm_piece(gid_f, "Heavy Iron-Capped Foundry Work-Boots", "feet", _safe_boots(gid_f, iron_p, pig_p, top=0.38)))

        gid_b = f"hzm_{sex}_smith_bellows_rack"
        pad, p_out = _dorsal_pad(gid_b, pig_p, host_torso=sm_t_parts)
        bw_sz = (0.20, 0.068, 0.24)
        bellows = blob(f"{gid_b}_forge_bellows", _seat_blob_on_pad(p_out[1], bw_sz[1], p_out[2]), bw_sz, P("saddle", 0.05, [B("top", 0.0, 0.04, "solid", "iron")], fabric="leather.cuir_bouilli"), n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2")
        entries.append(compile_hzm_piece(gid_b, "Portable Forge Hand-Bellows & Iron Tongs Rack", "back", _mark_rigid_dorsal([pad, bellows])))

    # -------------------------------------------------------------------------------------------------------
    # 9. butcher_tanner — Waxed blood/tannin-stained leather apron, arm-guards, whetstone belt
    # -------------------------------------------------------------------------------------------------------
    if "butcher_tanner" in want:
        gid_h = f"hzm_{sex}_butcher_linen_cap"
        bt_cap = _spherical_skull_bowl(f"{gid_h}_cap", P("hzm_tanner_lime", 0.06, [B("bottom", 0.0, 0.03, "solid", "hzm_butcher_ox")], fabric=COTTON), f_brow=0.635, f_low=-0.09, ease=0.019, bulge=0.014)
        entries.append(compile_hzm_piece(gid_h, "Lime-Washed Slaughterhouse Linen Cap", "head", [bt_cap], covers_hair=True))

        gid_t = f"hzm_{sex}_butcher_lime_apron"
        bt_bib_p = P("hzm_tannin_bark", 0.05, [B("bottom", 0.0, 0.06, "solid", "hzm_tanner_lime")], fabric="leather.cuir_bouilli")
        bt_shirt_p = P("shroudtaupe", 0.06, fabric=COTTON)
        bt_belt_p = leathery(P("hzm_butcher_ox", 0.05, [B("top", 0.0, 0.02, "solid", "iron")]))
        bt_t_parts, _, _, bt_blt = _build_single_wall_torso(
            gid_t, bt_bib_p, bt_shirt_p, bt_belt_p,
            collar_paint=bt_shirt_p, long_coat=True, slv_end="elbow", ease=0.024, flare=0.082,
            bib_paint=bt_bib_p, bib_w=0.19,
            custom_trunk_pbr=pbr_trade_apron_over_coat("butcher"),
        )
        # 3D slate whetstone & butcher's steel hone hung on belt!
        p_whet, n_whet = _snap_to_part(bt_blt, np.array([-0.142, -0.05, core.WAIST - 0.01]), push=0.008)
        whetstone = blob(f"{gid_t}_whetstone", p_whet - up * 0.055 + n_whet * 0.006, (0.018, 0.014, 0.075), P("slate", 0.04), n=10, rows=5, out=n_whet)
        whetstone.role = "band"
        whetstone.no_conform = True
        bt_t_parts.append(whetstone)
        entries.append(compile_hzm_piece(gid_t, "Waxed Blood & Tannin-Stained Leather Apron & Whetstone Belt", "torso", bt_t_parts))

        gid_g = f"hzm_{sex}_butcher_alum_bracers"
        entries.append(compile_hzm_piece(gid_g, "Waxed Tannin-Leather & Alum Scraping Arm-Guards", "gloves", _hzm_forearm_cuffs(gid_g, bt_bib_p, f0=0.52, f1=0.96, ease=0.0152)))

        gid_l = f"hzm_{sex}_butcher_oiled_trousers"
        entries.append(compile_hzm_piece(gid_l, "Lime-Pit Oiled Canvas Tanner Trousers", "legs", _hzm_trousers(gid_l, P("duneumber", 0.06, [B("bottom", 0.0, 0.05, "solid", "hzm_tanner_lime")], fabric="cloth.oiled.alkali")), legged=True))

        gid_f = f"hzm_{sex}_butcher_pit_clogs"
        entries.append(compile_hzm_piece(gid_f, "Thick Alder-Soled Tanning-Pit Boots", "feet", _safe_boots(gid_f, P("oat", 0.06), P("hzm_butcher_ox", 0.05, fabric="leather.cuir_bouilli"), top=0.38)))

        gid_b = f"hzm_{sex}_butcher_hide_frame"
        pad, p_out = _dorsal_pad(gid_b, bt_bib_p, host_torso=bt_t_parts)
        pelt_roll = horn(f"{gid_b}_cured_hides", _seat_cyl_on_pad(p_out[1], 0.058, (p_out[0], p_out[2] - 0.11), (p_out[0], p_out[2] + 0.13)), 0.060, 0.056, P("hide", 0.06, [B("top", 0.0, 0.04, "solid", "hzm_tanner_lime")], fabric="hide.panels.sewn"), n=14, rows=7, rigid_joint="Spine2")
        entries.append(compile_hzm_piece(gid_b, "Bundled Tannin-Cured Hides & Fleshing-Beam Frame", "back", _mark_rigid_dorsal([pad, pelt_roll])))

    # -------------------------------------------------------------------------------------------------------
    # 10. guild_baker_brewer — Flour-dusted linen tunic, pleated baker's cap, coopered maltster's apron
    # -------------------------------------------------------------------------------------------------------
    if "guild_baker_brewer" in want:
        gid_h = f"hzm_{sex}_baker_linen_toque"
        fl_p = P("hzm_flour_cream", 0.04, [B("bottom", 0.0, 0.03, "solid", "hzm_malt_amber")], fabric="cloth.cotton.muslin")
        malt_p = P("hzm_malt_amber", 0.05, fabric="leather.cuir_bouilli")
        entries.append(compile_hzm_piece(gid_h, "16-Pleat White-Linen Guild Baker's Toque Cap", "head", _pleated_baker_toque(gid_h, fl_p, fl_p), covers_hair=True))

        gid_t = f"hzm_{sex}_baker_flour_smock"
        bk_belt_p = P("hzm_malt_amber", 0.04, [B("top", 0.0, 0.02, "solid", "hzm_diver_copper")], fabric="leather.cuir_bouilli")
        bk_t_parts, _, _, _ = _build_single_wall_torso(
            gid_t, fl_p, fl_p, bk_belt_p,
            collar_paint=fl_p, long_coat=True, slv_end="elbow", ease=0.024, flare=0.086,
            bib_paint=malt_p, bib_w=0.19,
            custom_trunk_pbr=pbr_trade_apron_over_coat("baker"),
        )
        entries.append(compile_hzm_piece(gid_t, "Flour-Dusted Linen Tunic & Coopered Maltster's Apron", "torso", bk_t_parts))

        gid_g = f"hzm_{sex}_baker_oven_mitts"
        mitt_p = P("hzm_flour_cream", 0.06, [B("top", 0.0, 0.03, "solid", "hzm_malt_amber")], fabric="cloth.quilted")
        entries.append(compile_hzm_piece(gid_g, "Quilted Canvas Peel-Handler Oven Gauntlets", "gloves", _hzm_sealed_gloves(gid_g, mitt_p, mitt_p)))

        gid_l = f"hzm_{sex}_baker_oat_trousers"
        entries.append(compile_hzm_piece(gid_l, "Flour-Dusted Oat-Twill Bakehouse Trousers", "legs", _hzm_trousers(gid_l, P("oat", 0.05, fabric="cloth.weave.twill")), legged=True))

        gid_f = f"hzm_{sex}_baker_work_shoes"
        entries.append(compile_hzm_piece(gid_f, "Flour-Dusted Leather Bakehouse Work-Shoes", "feet", _safe_boots(gid_f, P("earth", 0.06), P("hzm_malt_amber", 0.05, fabric="leather.buckskin"), top=0.35)))

        gid_b = f"hzm_{sex}_baker_grain_keg"
        pad, p_out = _dorsal_pad(gid_b, malt_p, host_torso=bk_t_parts)
        keg = horn(f"{gid_b}_yeast_tun", _seat_cyl_on_pad(p_out[1], 0.064, (p_out[0], p_out[2] - 0.11), (p_out[0], p_out[2] + 0.11)), 0.066, 0.066, P("hzm_malt_amber", 0.05, [B("top", 0.0, 0.03, "solid", "hzm_diver_copper"), B("bottom", 0.0, 0.03, "solid", "hzm_diver_copper")], fabric="leather.cuir_bouilli"), n=16, rows=7, rigid_joint="Spine2")
        entries.append(compile_hzm_piece(gid_b, "Copper-Hooped Brewer Yeast-Keg & Malt Sack", "back", _mark_rigid_dorsal([pad, keg])))

    # -------------------------------------------------------------------------------------------------------
    # 11. tavern_innkeeper — Warm embroidered waistcoat, crisp apron, cellar-key chatelaine
    # -------------------------------------------------------------------------------------------------------
    if "tavern_innkeeper" in want:
        gid_h = f"hzm_{sex}_innkeeper_felt_cap"
        vest_p = P("hzm_tavern_wine", 0.04, [
            B("bottom", 0.0, 0.04, "hzm_pat_suzani", "hzm_bellows_brass", "hzm_tavern_wine", 0.16),
        ], [PN(0.0, 1.0, "hzm_pat_brocade", "hzm_bellows_brass", "hzm_tavern_wine", 0.22)], fabric="cloth.brocade.damask")
        inn_cap = _spherical_skull_bowl(f"{gid_h}_cap", P("hzm_tavern_wine", 0.04, [B("bottom", 0.0, 0.03, "solid", "hzm_bellows_brass")], fabric="cloth.felt.boiled"), f_brow=0.635, f_low=-0.09, ease=0.019, bulge=0.016)
        entries.append(compile_hzm_piece(gid_h, "Boiled-Felt Caravanserai Publican Cap", "head", [inn_cap], covers_hair=True))

        gid_t = f"hzm_{sex}_innkeeper_vest_apron"
        cream_slv_p = P("hzm_flour_cream", 0.04, fabric="cloth.cotton.muslin")
        in_belt_p = leathery(P("saddle", 0.04, [B("top", 0.0, 0.02, "solid", "hzm_bellows_brass")]))
        in_t_parts, _, _, in_blt = _build_single_wall_torso(
            gid_t, vest_p, cream_slv_p, in_belt_p,
            collar_paint=cream_slv_p, long_coat=True, slv_end="wrist", ease=0.024, flare=0.084,
            bib_paint=vest_p, bib_w=0.19,
            custom_trunk_pbr=pbr_trade_apron_over_coat("innkeeper"),
        )
        # Sculpted 3D brass cellar-key ring chatelaine hanging at waist!
        p_key, n_key = _snap_to_part(in_blt, np.array([0.135, -0.06, core.WAIST - 0.005]), push=0.010)
        k_ring = rosette(f"{gid_t}_chatelaine_ring", p_key, n_key, up, 0.024, brass_p, n=12, thick=0.006)
        k_ring.role = "band"
        k_ring.no_conform = True
        in_t_parts.append(k_ring)
        for ki, dx_k in enumerate((-0.010, 0.0, 0.010)):
            ky = horn(f"{gid_t}_cellar_key_{ki}", [p_key - up * 0.018 + left * dx_k, p_key - up * 0.072 + left * (dx_k * 1.3)], 0.0048, 0.0065, brass_p, n=6, rows=5)
            ky.role = "band"
            ky.no_conform = True
            in_t_parts.append(ky)
        entries.append(compile_hzm_piece(gid_t, "Warm Embroidered Waistcoat, Crisp Tapster Apron & Cellar-Key Chatelaine", "torso", in_t_parts))

        gid_g = f"hzm_{sex}_innkeeper_cuff_garters"
        entries.append(compile_hzm_piece(gid_g, "Brass-Buckled Publican Sleeve-Garters & Cuffs", "gloves", _hzm_forearm_cuffs(gid_g, vest_p, f0=0.58, f1=0.96, ease=0.0152)))

        gid_l = f"hzm_{sex}_innkeeper_breeches"
        entries.append(compile_hzm_piece(gid_l, "Tailored Umber Wool Taproom Breeches", "legs", _hzm_trousers(gid_l, P("umber", 0.05, fabric=WOOL)), legged=True))

        gid_f = f"hzm_{sex}_innkeeper_buckle_shoes"
        entries.append(compile_hzm_piece(gid_f, "Polished Brass-Buckle Innkeeper Shoes", "feet", _safe_boots(gid_f, P("soot", 0.08), P("leather", 0.04, fabric="leather.polished"), top=0.35, cuff_paint=brass_p)))

        gid_b = f"hzm_{sex}_innkeeper_tap_cask"
        pad, p_out = _dorsal_pad(gid_b, vest_p, host_torso=in_t_parts)
        cask = horn(f"{gid_b}_brandy_cask", _seat_cyl_on_pad(p_out[1], 0.060, (p_out[0] - 0.09, p_out[2]), (p_out[0] + 0.09, p_out[2])), 0.062, 0.062, P("saddle", 0.05, [B("top", 0.0, 0.03, "solid", "hzm_bellows_brass"), B("bottom", 0.0, 0.03, "solid", "hzm_bellows_brass")], fabric="leather.cuir_bouilli"), n=16, rows=6, rigid_joint="Spine2")
        entries.append(compile_hzm_piece(gid_b, "Brass-Spigoted Cordial Cask & Cellar Rack", "back", _mark_rigid_dorsal([pad, cask])))

    # -------------------------------------------------------------------------------------------------------
    # 12. harbour_stevedore — Tarred canvas docker's jerkin, padded shoulder-yoke, rope-belted breeches
    # -------------------------------------------------------------------------------------------------------
    if "harbour_stevedore" in want:
        gid_h = f"hzm_{sex}_stevedore_bandana"
        stv_cap = _spherical_skull_bowl(f"{gid_h}_bandana", P("tileblue", 0.05, [B("bottom", 0.0, 0.03, "stripes", "cream", "tileblue", 0.03)], fabric="cloth.slops.abaca_stripe"), f_brow=0.635, f_low=-0.09, ease=0.019)
        entries.append(compile_hzm_piece(gid_h, "Knotted Striped Abaca Quayside Bandana", "head", [stv_cap], covers_hair=True))

        gid_t = f"hzm_{sex}_stevedore_yoke_vest"
        stv_jerkin_p = P("hzm_docker_tar", 0.05, [
            B("bottom", 0.0, 0.04, "solid", "hzm_hemp_rope"),
        ], [PN(0.0, 1.0, "hzm_pat_sail", "sealinen", "hzm_docker_tar", 0.20)], fabric="cloth.oilskin.tarred_seams")
        stv_yoke_p = P("saddle", 0.06, [B("bottom", 0.0, 0.03, "solid", "hzm_hemp_rope")], fabric="cloth.quilted.diamond")
        rope_belt_p = P("hzm_hemp_rope", 0.07, [B("top", 0.0, 0.02, "stripes", "saddle", "hzm_hemp_rope", 0.03)], fabric="straw.reed.plaited")
        stv_t_parts, _, _, _ = _build_single_wall_torso(
            gid_t, stv_jerkin_p, stv_jerkin_p, rope_belt_p,
            collar_paint=stv_jerkin_p, long_coat=False, slv_end="cap", ease=0.024,
            shawl_paint=stv_yoke_p, shawl_w=0.125, shawl_drop=0.105,
        )
        entries.append(compile_hzm_piece(gid_t, "Tarred Canvas Docker's Jerkin, Padded Shoulder-Yoke & Rope Belt", "torso", stv_t_parts))

        gid_g = f"hzm_{sex}_stevedore_cord_wraps"
        entries.append(compile_hzm_piece(gid_g, "Tarred Hemp Bale-Hauler Wristwraps", "gloves", _hzm_forearm_cuffs(gid_g, rope_belt_p, f0=0.58, f1=0.96, ease=0.0150)))

        gid_l = f"hzm_{sex}_stevedore_abaca_slops"
        slop_p = P("sealinen", 0.06, [
            B("top", 0.0, 0.05, "solid", "hzm_hemp_rope"),
            B("bottom", 0.0, 0.05, "stripes", "tileblue", "sealinen", 0.035),
        ], fabric="cloth.slops.abaca_stripe")
        entries.append(compile_hzm_piece(gid_l, "Rope-Belted Striped Abaca Quayside Docker Breeches", "legs", _hzm_trousers(gid_l, slop_p, cuff=core.ANKLE + 0.09), legged=True))

        gid_f = f"hzm_{sex}_stevedore_rope_sandals"
        entries.append(compile_hzm_piece(gid_f, "Braided Coir & Tar-Leather Dock Sandals", "feet", sandal(gid_f, P("saddle", 0.06), rope_belt_p, guard=False, laces=2)))

        gid_b = f"hzm_{sex}_stevedore_crate_frame"
        pad, p_out = _dorsal_pad(gid_b, stv_yoke_p, host_torso=stv_t_parts)
        cr_sz = (0.22, 0.080, 0.25)
        crate = blob(f"{gid_b}_bale_crate", _seat_blob_on_pad(p_out[1], cr_sz[1], p_out[2] + 0.010), cr_sz, P("oat", 0.06, [B("top", 0.0, 0.04, "hzm_pat_sail", "tileblue", "oat", 0.18)], fabric="cloth.weave.burlap"), n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2")
        entries.append(compile_hzm_piece(gid_b, "Cord-Lashed Wharf Cargo Bale & Porter Frame", "back", _mark_rigid_dorsal([pad, crate])))

    # -------------------------------------------------------------------------------------------------------
    # 13. town_chirurgeon — High-collared dark wool physician's coat, leather instrument baldric, clean cuffs
    # -------------------------------------------------------------------------------------------------------
    if "town_chirurgeon" in want:
        gid_h = f"hzm_{sex}_chirurgeon_mirror_coif"
        coif_p = P("hzm_flour_cream", 0.04, [B("bottom", 0.0, 0.03, "solid", "hzm_chirurgeon_grn")], fabric="cloth.cotton.muslin")
        ch_coif = _spherical_skull_bowl(f"{gid_h}_coif", coif_p, f_brow=0.635, f_low=-0.09, ease=0.019)
        p_mir = _nearest_pt(ch_coif.P.reshape(-1, 3), a + (b - a) * 0.74 + fwd * 0.11)
        mir = rosette(f"{gid_h}_reflector_disc", p_mir + fwd * 0.004, fwd, left, 0.025, P("silver", 0.02, [B("top", 0.0, 0.02, "solid", "hzm_bellows_brass")], fabric="metal.steel.brushed"), n=14, thick=0.008, rigid_joint="Head")
        entries.append(compile_hzm_piece(gid_h, "Boiled-Linen Chirurgeon Coif & Concave Forehead Reflector", "head", [ch_coif, mir], covers_hair=True))

        gid_t = f"hzm_{sex}_chirurgeon_clinical_smock"
        phys_wool = P("hzm_physician_wool", 0.04, [B("bottom", 0.0, 0.04, "solid", "hzm_chirurgeon_grn")], fabric="cloth.wool.fulled")
        inst_lth = P("saddle", 0.04, [B("top", 0.0, 0.02, "beads", "hzm_bellows_brass", "saddle", 0.03)], fabric="leather.polished")
        ch_t_parts, _, _, _ = _build_single_wall_torso(
            gid_t, phys_wool, phys_wool, inst_lth,
            collar_paint=phys_wool, collar_high=0.044,
            long_coat=True, slv_end="wrist", ease=0.024, flare=0.086,
            sash_paint=inst_lth, sash_w=0.062,
            custom_trunk_pbr=pbr_trade_apron_over_coat("chirurgeon"),
        )
        entries.append(compile_hzm_piece(gid_t, "High-Collared Dark Wool Physician's Coat & Leather Instrument Baldric", "torso", ch_t_parts))

        gid_g = f"hzm_{sex}_chirurgeon_lancet_gloves"
        entries.append(compile_hzm_piece(gid_g, "Clean Boiled-Linen Cuffs & Fine Gutskin Surgical Gloves", "gloves", _hzm_sealed_gloves(gid_g, coif_p, P("buck", 0.03, fabric="hide.gut"))))

        gid_l = f"hzm_{sex}_chirurgeon_slate_trousers"
        entries.append(compile_hzm_piece(gid_l, "Tailored Dark Slate Physician Trousers", "legs", _hzm_trousers(gid_l, P("slate", 0.04, fabric="cloth.wool.fulled")), legged=True))

        gid_f = f"hzm_{sex}_chirurgeon_ward_boots"
        entries.append(compile_hzm_piece(gid_f, "Quiet-Soled Polished Calfskin Ward Boots", "feet", _safe_boots(gid_f, P("soot", 0.08), P("leather", 0.04, fabric="leather.polished"), top=0.38)))

        gid_b = f"hzm_{sex}_chirurgeon_apothecary_chest"
        pad, p_out = _dorsal_pad(gid_b, phys_wool, host_torso=ch_t_parts)
        mc_sz = (0.19, 0.068, 0.22)
        mchest = blob(f"{gid_b}_medicine_box", _seat_blob_on_pad(p_out[1], mc_sz[1], p_out[2]), mc_sz, inst_lth, n=14, rows=7, out=BACK_DIR, rigid_joint="Spine2")
        entries.append(compile_hzm_piece(gid_b, "Brass-Bound Mahogany Apothecary Phial-Chest", "back", _mark_rigid_dorsal([pad, mchest])))

    # -------------------------------------------------------------------------------------------------------
    # 14. ossuary_undertaker — Somber charcoal wool mourning coat, tall flat-crowned hat, ash-censer stole
    # -------------------------------------------------------------------------------------------------------
    if "ossuary_undertaker" in want:
        gid_h = f"hzm_{sex}_undertaker_mourning_hood"
        oss_p = P("hzm_ossuary_ash", 0.05, [B("bottom", 0.0, 0.05, "solid", "hzm_stole_violet")], fabric="cloth.wool.fulled")
        stole_p = P("hzm_stole_violet", 0.04, [B("bottom", 0.0, 0.05, "rays", "hzm_plague_bone", "hzm_stole_violet", 0.025)], fabric="cloth.velvet.cut")
        entries.append(compile_hzm_piece(gid_h, "Tall Flat-Crowned Charcoal Mourning Hat", "head", _tall_flat_crowned_undertaker_hat(gid_h, oss_p, stole_p), covers_hair=True))

        gid_t = f"hzm_{sex}_undertaker_cassock"
        u_belt_p = P("hzm_ossuary_ash", 0.04, [B("top", 0.0, 0.02, "solid", "hzm_plague_bone")], fabric="leather.cuir_bouilli")
        u_t_parts, _, _, _ = _build_single_wall_torso(
            gid_t, oss_p, oss_p, u_belt_p,
            collar_paint=oss_p, collar_high=0.040,
            long_coat=True, slv_end="wrist", ease=0.024, flare=0.090,
            shawl_paint=oss_p, shawl_w=0.118, shawl_drop=0.092,
            bib_paint=stole_p, bib_w=0.18,
            custom_trunk_pbr=pbr_trade_apron_over_coat("undertaker"),
        )
        entries.append(compile_hzm_piece(gid_t, "Somber Charcoal Wool Mourning Coat & Ash-Censer Stole", "torso", u_t_parts))

        gid_g = f"hzm_{sex}_undertaker_lime_gloves"
        entries.append(compile_hzm_piece(gid_g, "Quicklime-Dusted Dark Leather Sexton Gloves", "gloves", _hzm_sealed_gloves(gid_g, P("hzm_plague_bone", 0.04), P("hzm_ossuary_ash", 0.05, fabric="leather.cuir_bouilli"))))

        gid_l = f"hzm_{sex}_undertaker_wool_trousers"
        entries.append(compile_hzm_piece(gid_l, "Somber Fulled Charcoal Mourning Trousers", "legs", _hzm_trousers(gid_l, oss_p), legged=True))

        gid_f = f"hzm_{sex}_undertaker_grave_boots"
        entries.append(compile_hzm_piece(gid_f, "Lime-Caked Iron-Heeled Catacomb Boots", "feet", _safe_boots(gid_f, P("hzm_tanner_lime", 0.06), P("soot", 0.05, fabric="leather.cuir_bouilli"), top=0.42)))

        gid_b = f"hzm_{sex}_undertaker_lantern_rig"
        pad, p_out = _dorsal_pad(gid_b, oss_p, host_torso=u_t_parts)
        lant = horn(f"{gid_b}_ossuary_lantern", _seat_cyl_on_pad(p_out[1], 0.048, (p_out[0], p_out[2] - 0.11), (p_out[0], p_out[2] + 0.13)), 0.052, 0.046, P("iron", 0.04, [B("top", 0.0, 0.04, "solid", "hzm_stole_violet"), B("bottom", 0.0, 0.04, "solid", "hzm_plague_bone")], fabric="metal.iron"), n=12, rows=7, rigid_joint="Spine2")
        entries.append(compile_hzm_piece(gid_b, "Wrought-Iron Ash-Censer & Catacomb Lantern Frame", "back", _mark_rigid_dorsal([pad, lant])))

    return entries


# ===========================================================================================================
# 5. `peoples.json` EXACT PRESERVATION & AUTOMATED RIG/PBR AUDIT
# ===========================================================================================================

def build_hazmat_people_entry() -> Tuple[Dict[str, Any], Dict[str, Any]]:
    peoples_doc = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))
    orig = next(p for p in peoples_doc["peoples"] if p["id"] == CULTURE_ID)
    people_entry = copy.deepcopy(orig)
    people_entry["godot_native"] = True
    return people_entry, orig


def audit_hazmat_outputs(
    people_entry: Dict[str, Any],
    orig_people: Dict[str, Any],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
) -> Dict[str, Any]:
    assert len(male_items) == 84 and len(female_items) == 84, f"Expected 84M + 84F = 168, got {len(male_items)}M + {len(female_items)}F"

    # Verify 100% metadata, share, GID & hold preservation against `peoples.json["hazmat_and_trades"]`
    for k in ("name", "note", "ancestry", "skin", "hair", "eyes", "grey", "beard", "styles", "tiers", "tier_labels", "outfits"):
        assert people_entry[k] == orig_people[k], f"Mismatch on peoples.json['hazmat_and_trades']['{k}']!"

    share_sum = sum(Decimal(f"{w:.6f}") for _, w in people_entry["tiers"])
    assert share_sum == Decimal("1.000000"), f"Tier shares sum to {share_sum} != 1.000000"

    props_doc = json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))
    props_by_id = {p["id"]: p for p in props_doc["props"]}
    for mf in (HERE / "out").glob("*_manifest.json"):
        for p in json.loads(mf.read_text(encoding="utf-8")).get("props", []):
            props_by_id[p["id"]] = p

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

        for tid, _ in people_entry["tiers"]:
            outf = people_entry["outfits"][sex_key][tid]
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                assert outf[sl] in by_id and by_id[outf[sl]]["slot"] == sl, f"Invalid {sex_key}.{tid}.{sl}={outf[sl]}"
            for hk, pid in (outf.get("hold") or {}).items():
                assert pid in props_by_id and props_by_id[pid]["hand"] == hk, f"Invalid prop {sex_key}.{tid}.{hk}={pid}"

    return {"checked_glbs": checked, "tiers": 14, "share_sum": "1.000000", "holds_preserved": True}


def _run_sex_shard(sex: str, tier_ids: Sequence[str]) -> List[Dict[str, Any]]:
    body_id = "mpfb_male" if sex == "m" else "mpfb_female"
    with lib.cultural_motif_scope(HZM_HEX, HZM_PATTERNS), hzm_compiler_hook():
        set_body(body_id)
        built = build_hazmat_and_trades_for_sex(sex, tier_ids)
    return built


def main() -> None:
    t0 = time.perf_counter()
    shards = [
        ("m", ALL_14_TIERS[:7]),
        ("m", ALL_14_TIERS[7:]),
        ("f", ALL_14_TIERS[:7]),
        ("f", ALL_14_TIERS[7:]),
    ]
    print(">>> [1/3] Compiling 168 Hazmat & Trades M+F 1K PBR + UV2-beveled garments (84M + 84F across 14 tiers)...")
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

    people_entry, orig_people = build_hazmat_people_entry()
    male_items: List[Dict[str, Any]] = []
    female_items: List[Dict[str, Any]] = []
    for tid in ALL_14_TIERS:
        for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
            male_items.append(m_map[people_entry["outfits"]["male"][tid][sl]])
            female_items.append(f_map[people_entry["outfits"]["female"][tid][sl]])

    print(">>> [2/3] Auditing all 168 hzm_{m,f}_* GLBs, gshapes, 1K JPEG Q95 maps, bone weights & hold preservation...")
    audit = audit_hazmat_outputs(people_entry, orig_people, male_items, female_items)
    print(f"  [AUDIT PASS] {audit}")

    print(">>> [3/3] Writing isolated out/hazmat_and_trades_manifest.json...")
    out_manifest = gnat.write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem=CULTURE_ID,
    )
    print(f"[HAZMAT & TRADES COMPLETE] 84M + 84F = 168 garments -> {out_manifest}")


if __name__ == "__main__":
    main()
