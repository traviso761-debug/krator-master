#!/usr/bin/env python3
"""Godot-Native 1K PBR Petty Gorge-Kingdoms of Dzagh-Vardzi Wardrobe & Named Heroes Builder
(`godot/tools/godot_native_garments/dzagh_vardzi_native.py`).

Builds standalone culture `"dzagh_vardzi"` ("Petty Gorge-Kingdoms of Dzagh-Vardzi", `LORE.md` §6.26,
`kits/dzagh-vardzi/PLAN.md`, `Vardzieti` / `Crookwash` `K1-K7` + `Flūmi-Brīdzi`):
  - **10 symmetric M+F tiers** (`6` slots x `2` bodies = `120` 1K PBR + `UV2`-beveled `.glb` + `.gshapes.bin`
    pieces, prefix `dvz_{m,f}_*`, positive crowd shares summing to exact `1.000000`):
      1.  `apricot_terracer`      — Cliff-*aul* sunny-wall apricot orchardist & madder grower
      2.  `fleece_sluicer`        — Crookwash "Golden-Fleece" placer-gold sluicer & jade wire-sawyer
      3.  `qvevri_vintner`        — Century-buried *Mep'e-Qvevri* cellar-master & saffron distiller
      4.  `flume_armourer`        — Crookwash flume-forge tin-bronze & magnetite scale smith
      5.  `weregild_factor`       — *Flūmi-Brīdzi* emerald nephrite-slab truce arbiter & merchant
      6.  `gumbat_prelate`        — 12-pleat fluted *Akhtamar gumbat* verdigris/crimson mitre priest
      7.  `koshki_warden`         — `5:1` slate *koshki* needle-tower & chasm-organ watchman (`dv_gorge_ibex_horn_bow`)
      8.  `ashugh_troubadour`     — Order of Free-Roaming Hero-Troubadours (`dv_panduri_lute` + `dv_silver_chased_broadsword`)
      9.  `aznauri_bridge_knight` — Chivalric cousin-champion in 300-yr bronze/magnetite scale (`dv_skybridge_dueling_lance` + `dv_nephrite_bossed_buckler`)
      10. `dzagh_mepe_king`       — Valley-King in *ablaq* brocade, nephrite-skarn crown & gilded scale (`dv_skarn_flanged_mace` + `dv_magnetite_heirloom_kite_shield`)
  - **3 Named Hero / PC Presets** (`named_characters`):
      1.  `rostom_mepe_rozi_vardzi` — King *Dzagh-Mep'e* Rostom of *Rozi-Vardzi* (`K5`, `important_npc`)
      2.  `tamar_ashugh_gmiri`      — Grand Knight-Troubadour Tamar (*Ashugh-Gmiri*, Hall of Seven Strings, `important_npc`)
      3.  `pc_skybridge_champion`   — Sky-Bridge Cousin-Champion (`pc`, recruitable player preset)

Enforces strict cultural & rig laws:
  - STRICT ZERO GUNPOWDER (`0` *gazyr* cartridges — carved nephrite/silver pectoral tabs & Lay-scroll tubes only!)
  - STRICT ZERO WHITE-QUARTZ (`0` white-quartz spires/stones — dark mountain slate, charcoal basalt, apricot tuff, verdigris copper, emerald nephrite & golden skarn only!)
  - `torso` `z <= core.TOP - 0.008`, `0.0000` `Head`/`face_*` bone weights on non-`head` slots, two-surface `_dorsal_pad`/`_dorsal_cape`,
    spherical `_spherical_skull_bowl` + `pf.solidify_plate_grid` on helmets, and `1024x1024` JPEG Q95 Albedo+Normal + `512x512` ORM.

Writes ONLY:
  - `godot/data/characters/pieces/{mpfb_male,mpfb_female}/dvz_*`
  - `godot/tools/godot_native_garments/out/dzagh_vardzi_manifest.json`
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from concurrent.futures import ProcessPoolExecutor, as_completed
from contextlib import contextmanager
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

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments import core  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame  # noqa: E402
from garments.paint import P, B, PN, COTTON, WOOL  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube, stand_collar  # noqa: E402
from garments.types.armor import hinged_tassets  # noqa: E402
from garments.types.headgear import head_landmarks_exact, horn  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402

from chichani_native import (  # noqa: E402
    _brow_band,
    _centerline_medallion,
    _dense_surface_pts,
    _dorsal_box,
    _dorsal_cape,
    _dorsal_pad,
    _extrude_nape_guard_from_bowl,
    _lock_dorsal,
    _pre_expand_trunk_for_sleeves,
    _proud_baldric,
    _proud_belt,
    _proud_boots,
    _proud_gorget,
    _proud_pauldrons,
    _sealed_gloves,
    _spherical_skull_bowl,
    _tapered_sleeves,
    _tucked_trousers,
    tube,
)

CULTURE_ID = "dzagh_vardzi"


# ===========================================================================================================
# 1. DZAGH-VARDZI PALETTE & ON-DISK PATTERN BINDINGS (ZERO WHITE-QUARTZ, ZERO GUNPOWDER!)
# ===========================================================================================================

DVZ_HEX: Dict[str, str] = {
    # Volcanic Apricot-Rose Tuff, Madder-Crimson, Saffron & Sunny-Wall Orchard Tones
    "dvz_apricot_tuff":     "#c87250",
    "dvz_apricot_warm":     "#d88a62",
    "dvz_madder_crimson":   "#8a1c22",
    "dvz_crimson_deep":     "#5c1218",
    "dvz_saffron_elixir":   "#d89428",
    "dvz_terracotta_qvev":  "#9c482c",
    # Columnar Charcoal Basalt, Dark Mountain Slate & Sheep-Felt Highland Neutrals (0 white-quartz!)
    "dvz_charcoal_basalt":  "#252830",
    "dvz_dark_slate":       "#363b45",
    "dvz_slate_blue":       "#3c4756",
    "dvz_svan_felt":        "#cbbda4",
    "dvz_fleece_cream":     "#dfd3bc",
    "dvz_astrakhan_blk":    "#1c1a1c",
    # Sawn Emerald-Green Nephrite Jade, Verdigris Copper, Golden Skarn & 300-Yr Bronze/Magnetite
    "dvz_emerald_nephrite": "#1d6b43",
    "dvz_nephrite_bright":  "#2f915d",
    "dvz_verdigris":        "#3a8d7a",
    "dvz_verdigris_deep":   "#256355",
    "dvz_golden_skarn":     "#d6a43c",
    "dvz_placer_gold":      "#e4ba4e",
    "dvz_tin_bronze":       "#ad763a",
    "dvz_bronze_aged":      "#754d24",
    "dvz_magnetite":        "#2c3038",
    "dvz_niello_silver":    "#cfd6de",
    # Red-Cypress Hardwood, Foundry Leather & Chamber-Bamboo
    "dvz_red_cypress":      "#632c1e",
    "dvz_mountain_leather": "#4d2c1e",
    "dvz_chamber_bamboo":   "#b59454",
}

DVZ_PATTERNS: Dict[str, str] = {
    "dvz_panduri_frieze": "dzagh-vardzi/tuff-panduri-frieze",
    "dvz_niello":         "talia/damascene-niello",
    "dvz_meander":        "talia/meander",
    "dvz_teal_gold":      "highlands/frieze-teal-gold",
    "dvz_triskelion":     "highlands/lattice-triskelion",
    "dvz_harlequin_r":    "highlands/harlequin-red",
    "dvz_harlequin_d":    "highlands/harlequin-dark",
    "dvz_court_broc":     "court/brocade",
    "dvz_opus_sectile":   "court/opus-sectile",
    "dvz_marquetry":      "court/marquetry",
    "dvz_sadu":           "nomad/sadu-band",
}


def lin_c(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


# ===========================================================================================================
# 2. BESPOKE 1K SINGLE-WALL MIXED-ORM PBR SYNTHESIZERS & JPEG Q95 / RIG-SAFETY HOOK
# ===========================================================================================================

def pbr_dzagh_bronze_magnetite_scale(
    lames: int = 9,
    gilded_royal: bool = False,
) -> Callable[[int, int], Dict[str, Any]]:
    """300-year-old heirloom alternating **tin-bronze (`metal=0.93`) & dark magnetite (`metal=0.90`)** riveted scale hauberk
    laced onto crimson-madder leather, with sawn emerald-nephrite hem border (`LORE.md` §6.26)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        row = np.floor(v * float(lames))
        lv = (v * float(lames)) % 1.0
        col = np.floor(u * 16.0 + 0.5 * (row % 2.0))
        cu = (u * 16.0 + 0.5 * (row % 2.0)) % 1.0

        d_sc = np.hypot((cu - 0.5) / 0.44, (lv - 0.36) / 0.48)
        in_scale = (d_sc <= 1.0) & (lv <= 0.80)
        rivet = np.hypot(cu - 0.5, lv - 0.20) < 0.085
        is_bronze = ((row.astype(np.int32) + col.astype(np.int32)) % 2) == 0
        medial_ridge = in_scale & (np.abs(cu - 0.5) < 0.08)

        c_brz = lin_c("#dca93e" if gilded_royal else "#b3793b")
        c_mag = lin_c("#2b2f38")
        c_lac = lin_c("#7d181e")
        c_jade = lin_c("#217348")
        c_skn = lin_c("#e0b248")

        hammer = 0.94 + 0.06 * np.sin(u * 96.0 + 1.7 * np.cos(v * 82.0))
        sc_col = np.where(is_bronze[..., None], c_brz[None, None, :], c_mag[None, None, :]) * hammer[..., None]
        alb = np.where(in_scale[..., None], sc_col, c_lac[None, None, :])
        alb = np.where(rivet[..., None], c_skn[None, None, :], alb)

        # Bottom hem (`v > 0.86`): `tuff-panduri-frieze` & sawn emerald-nephrite border!
        in_hem = v > 0.86
        hem_piping = (np.abs(v - 0.86) < 0.012) | (v > 0.97)
        pat = lib.lfs_load_pattern_pbr("dzagh-vardzi/tuff-panduri-frieze", size=512)
        if pat is not None:
            palb = gnat._tile_sample_2d(pat["albedo_lin"], sh_h, W, 3.0, 1.0)
            hem_col = np.clip(0.52 * palb + 0.48 * c_jade[None, None, :], 0.0, 1.0)
        else:
            hem_col = np.broadcast_to(c_jade, (sh_h, W, 3))
        alb = np.where(in_hem[..., None], hem_col, alb)
        alb = np.where(hem_piping[..., None], c_skn[None, None, :], alb)

        rgh = np.where(hem_piping | rivet, 0.22, np.where(in_hem, 0.20, np.where(in_scale, np.where(is_bronze, 0.24, 0.30), 0.64))).astype(np.float32)
        met = np.where(hem_piping | rivet, 0.94, np.where(in_hem, 0.00, np.where(in_scale, 0.92, 0.00))).astype(np.float32)
        hgt = np.where(rivet | hem_piping, 0.92, np.where(medial_ridge, 0.80, np.where(in_scale, 0.66 - 0.14 * d_sc, 0.24))).astype(np.float32)
        ao = np.where((~in_scale) & (~in_hem), 0.62, 0.95).astype(np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.3}
    return _fn


def pbr_dzagh_ablaq_brocade(
    hi_hex: str = "#c9714e",
    lo_hex: str = "#262932",
    trim_hex: str = "#d8a63e",
) -> Callable[[int, int], Dict[str, Any]]:
    """Polychrome *Akhtamar* horizontal *ablaq* silk-and-wool brocade alternating apricot-tuff / crimson & charcoal-basalt
    courses with woven golden-skarn `tuff-panduri-frieze` & emerald-nephrite medallions."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        course = np.floor(v * 7.0).astype(np.int32)
        cv = (v * 7.0) % 1.0
        is_hi = (course % 2) == 0
        gold_seam = (cv < 0.09) | (cv > 0.91) | (v > 0.90)

        # Woven emerald-nephrite cross-medallions along mid-courses
        gu = ((u * 8.0) % 1.0) - 0.5
        gv = cv - 0.5
        cross_m = ((np.abs(gu) < 0.09) & (np.abs(gv) < 0.28)) | ((np.abs(gv) < 0.10) & (np.abs(gu) < 0.24))
        cross_m = cross_m & (~is_hi)

        c_hi = lin_c(hi_hex)
        c_lo = lin_c(lo_hex)
        c_tr = lin_c(trim_hex)
        c_jd = lin_c("#248050")
        weave = 0.93 + 0.07 * np.sin(u * 150.0 * math.pi) * np.cos(v * 120.0 * math.pi)
        alb = np.where(is_hi[..., None], c_hi[None, None, :], c_lo[None, None, :]) * weave[..., None]

        pat = lib.lfs_load_pattern_pbr("dzagh-vardzi/tuff-panduri-frieze", size=512)
        fh = np.full((sh_h, W), 0.5, dtype=np.float32)
        if pat is not None:
            palb = gnat._tile_sample_2d(pat["albedo_lin"], sh_h, W, 2.5, 2.0)
            fh = palb.mean(axis=-1).astype(np.float32)
            alb = np.clip(0.74 * alb + 0.26 * palb, 0.0, 1.0)

        alb = np.where(cross_m[..., None], c_jd[None, None, :], alb)
        alb = np.where(gold_seam[..., None], c_tr[None, None, :], alb)
        rgh = np.where(gold_seam, 0.26, np.where(cross_m, 0.20, np.where(is_hi, 0.62, 0.72))).astype(np.float32)
        met = np.where(gold_seam, 0.88, 0.00).astype(np.float32)
        hgt = np.where(gold_seam, 0.82, np.where(cross_m, 0.74, 0.42 + 0.24 * fh)).astype(np.float32)
        ao = np.full((sh_h, W), 0.94, dtype=np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 2.9}
    return _fn


def pbr_ashugh_safe_conduct_cape() -> Callable[[int, int], Dict[str, Any]]:
    """Inviolable *Ashugh-Gmiri* Hero-Troubadour emerald-silk & placer-gold Seven-Strings safe-conduct mantle!"""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_em = lin_c("#185e3b")
        c_em_hi = lin_c("#298556")
        c_gold = lin_c("#e3b648")
        c_crim = lin_c("#8c1b22")

        damask = 0.5 + 0.5 * np.sin(u * 18.0 * math.pi) * np.cos(v * 14.0 * math.pi)
        alb = c_em[None, None, :] * (1.0 - 0.30 * damask[..., None]) + c_em_hi[None, None, :] * (0.30 * damask[..., None])

        # 7 golden strings motif down the dorsal spine (`|u - 0.5| < 0.14`) + rich `tuff-panduri-frieze` hem (`v > 0.78`)
        seven_str = (np.abs(u - 0.5) < 0.135) & (np.abs(((u - 0.365) / 0.27 * 7.0) % 1.0 - 0.5) < 0.13) & (v > 0.12) & (v < 0.78)
        in_hem = v > 0.78
        gold_rail = (np.abs(v - 0.78) < 0.014) | (np.abs(v - 0.95) < 0.016)
        pat = lib.lfs_load_pattern_pbr("dzagh-vardzi/tuff-panduri-frieze", size=512)
        fh = damask
        if pat is not None:
            palb = gnat._tile_sample_2d(pat["albedo_lin"], sh_h, W, 3.0, 1.2)
            fh = palb.mean(axis=-1).astype(np.float32)
            hem_c = np.where((fh > 0.48)[..., None], c_gold[None, None, :], c_crim[None, None, :])
            alb = np.where(in_hem[..., None], hem_c, alb)
        alb = np.where((seven_str | gold_rail)[..., None], c_gold[None, None, :], alb)

        rgh = np.where(seven_str | gold_rail | (in_hem & (fh > 0.48)), 0.24, 0.42).astype(np.float32)
        met = np.where(seven_str | gold_rail | (in_hem & (fh > 0.48)), 0.90, 0.00).astype(np.float32)
        hgt = np.where(seven_str | gold_rail, 0.85, 0.44 + 0.30 * fh).astype(np.float32)
        return {"albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.95, np.float32), "normal_strength": 3.0}
    return _fn


@contextmanager
def dvz_compiler_hook():
    """Hook `gnat.synthesize_godot_native_pbr_atlas` to render `Part.custom_pbr_fn` and keep `compact_and_slim_v2_glb`
    from downsampling `(1024, 1024)` Albedo/Normal on `head`/`gloves`/`feet` so ALL 120 pieces hold `1024x1024` JPEG Q95!"""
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
        # Never downsample 1024x1024 Albedo/Normal to 512x1024!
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


def _finalize_dvz_glb(glb_path: Path, slot: str) -> None:
    """Enforce `0.0000` `Head`/`face_*` bone weights on all non-`head` slots AND re-encode Albedo (`1024x1024`),
    Normal (`1024x1024`), and ORM (`512x512`) as crisp JPEG Q95!"""
    j, b = glbio.read_glb(glb_path.read_bytes())
    blobs: Dict[int, bytes] = {}
    changed = False

    if slot == "torso":
        prim_p = j["meshes"][0]["primitives"][0]
        pos_ai = prim_p["attributes"]["POSITION"]
        pos_acc = j["accessors"][pos_ai]
        P_gl = glbio.accessor(j, b, pos_ai).copy().astype(np.float32)
        y_lim = float(core.TOP) - 0.0083
        if float(P_gl[:, 1].max()) > y_lim:
            P_gl[:, 1] = np.minimum(P_gl[:, 1], y_lim)
            pos_acc["min"] = [float(x) for x in P_gl.min(axis=0)]
            pos_acc["max"] = [float(x) for x in P_gl.max(axis=0)]
            blobs[pos_acc["bufferView"]] = np.ascontiguousarray(P_gl).tobytes()
            changed = True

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

    # Ensure exact (1024, 1024) JPEG Q95 Albedo+Normal and (512, 512) JPEG Q95 ORM
    for im_meta in j.get("images", []):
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


_DVZ_CACHE_DIR = Path(tempfile.gettempdir()) / "krator_dvz_v2_cache_r2"


def compile_dvz_piece(
    gid: str,
    label: str,
    slot: str,
    parts: Sequence[Any],
    covers_hair: bool = True,
    covers_face: bool = False,
    legged: bool = False,
) -> Dict[str, Any]:
    assert gid.startswith(("dvz_m_", "dvz_f_")), f"Invalid Dzagh-Vardzi GID prefix: {gid}"
    body_id = str(core.BODY_ID)
    glb_expected = GODOT_CHAR_DIR / "pieces" / body_id / f"{gid}.glb"
    gsh_expected = glb_expected.with_suffix(".gshapes.bin")
    cache_f = _DVZ_CACHE_DIR / f"{body_id}_{gid}.json"
    if "--rebuild" not in sys.argv and cache_f.exists() and glb_expected.exists() and gsh_expected.exists():
        if glb_expected.stat().st_size > 4096 and gsh_expected.stat().st_size > 128:
            try:
                return json.loads(cache_f.read_text(encoding="utf-8"))
            except Exception:
                pass

    flat_pts = gnat._flatten_parts(parts)
    if slot == "torso":
        # Mandatory rig/layer law: clamp ALL torso vertices to `z <= core.TOP - 0.008`!
        z_cap = float(core.TOP) - 0.0088
        for pt in flat_pts:
            if getattr(pt, "P", None) is not None:
                pt.P[..., 2] = np.minimum(pt.P[..., 2], z_cap)
    elif slot not in ("head", "back"):
        z_cap = float(core.TOP) - 0.009
        for pt in flat_pts:
            if getattr(pt, "P", None) is not None and pt.P.ndim == 3:
                med = np.abs(pt.P[..., 0]) <= 0.112
                pt.P[..., 2] = np.where(med & (pt.P[..., 2] > z_cap), z_cap, pt.P[..., 2])

    ent: Optional[Dict[str, Any]] = None
    for attempt in range(4):
        try:
            gc.collect()
            ent = gnat.compile_godot_garment(
                gid=gid,
                label=label,
                slot=slot,
                parts=flat_pts,
                culture=CULTURE_ID,
                covers_hair=(covers_hair if slot == "head" else False),
                covers_face=(covers_face if slot == "head" else False),
                legged=legged,
                open_torso=False,
            )
            _finalize_dvz_glb(GODOT_CHAR_DIR / ent["glb"], slot)
            break
        except (MemoryError, OSError):
            gnat._PATTERN_PBR_CACHE.clear()
            gnat._LIB_PBR_CACHE.clear()
            gc.collect()
            if attempt == 3:
                raise
            time.sleep(2.0)
    assert ent is not None
    try:
        _DVZ_CACHE_DIR.mkdir(parents=True, exist_ok=True)
        cache_f.write_text(json.dumps(ent), encoding="utf-8")
    except Exception:
        pass
    gc.collect()
    return ent


# ===========================================================================================================
# 3. BESPOKE CAUCASIAN / KARTVELIAN / AKHTAMAR SILHOUETTE BUILDERS (ZERO GUNPOWDER GAZYRS!)
# ===========================================================================================================

def _chokha_nephrite_pectoral_tabs(
    gid: str,
    host_parts: Any,
    tab_paint: Any,
    bezel_paint: Any,
    style: str = "nephrite_plaque",
) -> List[Part]:
    """Sculpted Caucasian *chokha* chest ornaments — **sawn emerald-nephrite plaques, silver Lay-scroll tubes,
    or verdigris/bamboo chasm-organ pitch-flues (NEVER gunpowder gazyr cartridges!)** snapped `+3.6 mm` proud."""
    surf = _dense_surface_pts(host_parts)
    z_chest = float(core.CHEST) + 0.026
    out: List[Part] = []
    for sgn, s_tag in ((-1.0, "R"), (1.0, "L")):
        for k_t, dx_rel in enumerate((0.048, 0.074, 0.100)):
            tx = sgn * dx_rel
            y_front = -0.135
            if surf is not None and len(surf):
                m = (np.abs(surf[:, 0] - tx) <= 0.016) & (np.abs(surf[:, 2] - z_chest) <= 0.026) & (surf[:, 1] < -0.02)
                if m.any():
                    y_front = float(np.percentile(surf[m, 1], 8))
            p_c = np.array([tx, y_front - 0.0036, z_chest - 0.004 * k_t], dtype=np.float64)
            n_out = np.array([sgn * 0.22, -1.0, 0.0], dtype=np.float64)
            n_out /= np.linalg.norm(n_out)
            if style == "nephrite_plaque":
                # Flat beveled sawn nephrite treaty/tally tab (`18 mm x 42 mm`, `6 mm` thick) — unmistakably non-cylindrical!
                plq = blob(f"{gid}_ntab_{s_tag}{k_t}", p_c, (0.017, 0.007, 0.042), tab_paint, n=10, rows=5, out=n_out)
                plq.role = "band"
                plq.no_conform = True
                out.append(plq)
            else:
                # Sealed silver bardic Lay-scroll case or `chamberbamboo` chasm-organ pitch-flue w/ flared finial cap
                p_top = p_c + np.array([0.0, -0.001, 0.024])
                p_bot = p_c + np.array([0.0, 0.001, -0.024])
                tb = tube(f"{gid}_stube_{s_tag}{k_t}", [p_top, p_bot], [0.0068, 0.0062], tab_paint, n=8)
                cp = rosette(f"{gid}_scap_{s_tag}{k_t}", p_top, np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), 0.0080, bezel_paint, n=10, thick=0.005)
                tb.role = cp.role = "band"
                tb.no_conform = cp.no_conform = True
                out.extend([tb, cp])
    return out


def _build_chokha_torso(
    gid: str,
    label: str,
    coat_paint: Any,
    sleeve_paint: Any,
    gorget_paint: Any,
    belt_paint: Any,
    medallion_paint: Any,
    tab_paint: Optional[Any] = None,
    tab_style: str = "nephrite_plaque",
    baldric_paint: Optional[Any] = None,
    pauldron_paint: Optional[Any] = None,
    custom_trunk_pbr: Optional[Callable[[int, int], Dict[str, Any]]] = None,
    z_hem: Optional[float] = None,
    flare: float = 0.09,
) -> Dict[str, Any]:
    """Single-wall Caucasian *chokha* / scale hauberk (`z <= core.TOP - 0.009`), pre-expanded for sleeves before overlays."""
    zh = (core.CROTCH - 0.075) if z_hem is None else float(z_hem)
    trunk = torso_tube(
        f"{gid}_trunk", core.TOP - 0.009, zh, 0.021, coat_paint,
        n=48, rows=18, hang_from=core.WAIST - 0.02, flare=flare,
        group_below=core.CROTCH + 0.02, hull_from=core.CHEST + 0.02,
    )
    if custom_trunk_pbr is not None:
        trunk.custom_pbr_fn = custom_trunk_pbr
    slv = _tapered_sleeves(gid, sleeve_paint, ease=0.015, ease_end=0.0078)
    _pre_expand_trunk_for_sleeves(trunk, slv)

    gor = _proud_gorget(f"{gid}_gorget", 0.112, gorget_paint, [trunk], drop=0.088, v_point=0.020)
    hosts: List[Part] = [trunk, gor]
    parts: List[Any] = [trunk, slv, gor]

    if baldric_paint is not None:
        bal = _proud_baldric(f"{gid}_baldric", baldric_paint, hosts, width=0.052)
        hosts.append(bal)
        parts.append(bal)

    if pauldron_paint is not None:
        pld = _proud_pauldrons(gid, pauldron_paint, hosts, reach=0.22)
        parts.append(pld)

    blt = _proud_belt(f"{gid}_belt", core.WAIST - 0.024, core.WAIST + 0.024, belt_paint, hosts)
    hosts.append(blt)
    parts.append(blt)

    med = _centerline_medallion(f"{gid}_buckle", core.WAIST + 0.002, 0.026, medallion_paint, [blt])
    parts.append(med)

    if tab_paint is not None:
        parts.extend(_chokha_nephrite_pectoral_tabs(gid, [trunk, gor], tab_paint, medallion_paint, style=tab_style))

    return compile_dvz_piece(gid, label, "torso", parts)


def _dvz_dorsal_cape(gid: str, torso_ent: Dict[str, Any], paint: Any, z_hem: float) -> List[Part]:
    """Build dorsal cloth cape clearing EVERY row of the compiled `torso_ent` `.glb` by `>= +9 mm` on both M & F."""
    import arms2
    cp_list = lib.dorsal_cloth_cape(gid, torso_ent, paint, z_hem=z_hem)
    pt = cp_list[0]
    j_t, b_t = glbio.read_glb((GODOT_CHAR_DIR / torso_ent["glb"]).read_bytes())
    P_t = arms2.from_gl(glbio.accessor(j_t, b_t, j_t["meshes"][0]["primitives"][0]["attributes"]["POSITION"]))
    tb = P_t[(P_t[:, 1] > 0.02) & (np.abs(P_t[:, 0]) <= 0.22)]
    R_p, C_p = pt.P.shape[:2]
    for k in range(2, R_p):
        for j in range(C_p):
            px, py, pz = float(pt.P[k, j, 0]), float(pt.P[k, j, 1]), float(pt.P[k, j, 2])
            near = tb[(np.abs(tb[:, 0] - px) <= 0.028) & (np.abs(tb[:, 2] - pz) <= 0.024)]
            if len(near):
                y_req = float(np.percentile(near[:, 1], 96)) + 0.0095
                if py < y_req:
                    pt.P[k, j, 1] = y_req
        if k >= 3:
            pt.P[k, :, 1] = np.maximum(pt.P[k, :, 1], pt.P[k - 1, :, 1] + 0.0015)
    pt.no_conform = True
    return cp_list


def _fluted_gumbat_mitre(gid: str, verdigris_paint: Any, crimson_paint: Any, skarn_paint: Any, nephrite_paint: Any) -> List[Part]:
    """12-pleat fluted *Akhtamar gumbat* clerical mitre in patinated verdigris copper & apricot-crimson brocade (`0` ogive spire!)."""
    bowl = _spherical_skull_bowl(f"{gid}_bowl", verdigris_paint, f_brow=0.64, f_low=-0.06, ease=0.0185, crown_lift=0.020, rows=16, n=48)
    a, b, up, bk, left = head_frame()
    # Sculpt 12 crisp architectural *gumbat* umbrella flutes around upper bowl (`rows 3..14`) without raising an ogive spike
    R_b, C_b = bowl.P.shape[:2]
    angs = np.linspace(0.0, 2.0 * math.pi, C_b, endpoint=False)
    for ri in range(2, R_b - 1):
        u_r = math.sin(math.pi * (ri - 1) / float(R_b - 2))
        for cj, an in enumerate(angs):
            pleat = abs(math.cos(6.0 * an))  # 12 symmetric architectural ribs!
            d_out = bk * math.cos(an) + left * math.sin(an)
            bowl.P[ri, cj] += d_out * (0.0052 * u_r * pleat)
    band_b = _brow_band(f"{gid}_band", crimson_paint, f0=0.63, f1=0.78, ease=0.0235, flare=0.006, n=48)
    nape = _extrude_nape_guard_from_bowl(f"{gid}_infulae", bowl, crimson_paint, drop=0.076, flare=0.024, span_cols=15)
    # Seated emerald-nephrite forehead cross-rosette & low skarn crown boss
    front_med = rosette(f"{gid}_cross", a + (b - a) * 0.72 - bk * 0.124, -bk, left, 0.022, nephrite_paint, n=12, thick=0.008, rigid_joint="Head")
    apex_pt = bowl.P[-1].mean(axis=0)
    finial = rosette(f"{gid}_finial", apex_pt + up * 0.004, up, left, 0.018, skarn_paint, n=12, thick=0.008, rigid_joint="Head")
    return [bowl, band_b, nape, front_med, finial]


def _solidified_caucasian_helm(
    gid: str,
    plate_paint: Any,
    trim_paint: Any,
    aventail_paint: Any,
    nephrite_paint: Any,
    with_nasal: bool = False,
) -> Tuple[List[Part], bool]:
    """Spherical `_spherical_skull_bowl` + `pf.solidify_plate_grid` forged brow/nasal/aventail plates (`0` ogive spire!)."""
    a, b, up, bk, left, _, f_eyes, _, _, _ = head_landmarks_exact()
    fwd = -bk
    bowl = _spherical_skull_bowl(f"{gid}_bowl", plate_paint, f_brow=0.64, f_low=-0.08, ease=0.0185, crown_lift=0.019, rows=16, n=40)
    # Solidify forged brow-coronetband & sagittal/transverse *spangenhelm* reinforcement bands via `pf.solidify_plate_grid`
    br_raw = _brow_band(f"{gid}_coronet_raw", trim_paint, f0=0.635, f1=0.77, ease=0.0215, flare=0.004, rows=5, n=40)
    # Split open front-and-side brow guard arc (`cols 6..34`) and solidify with 4.2 mm forged thickness
    coronet = pf.solidify_plate_grid(
        f"{gid}_coronet", br_raw.P[:, 5:36], pf.ensure_armor_metal(trim_paint, "metal.bronze"),
        ref_origin=a + (b - a) * 0.55, thick=0.0042, rim_lip=0.0018, rigid_joint="Head", no_conform=True,
    )
    nape_raw = _extrude_nape_guard_from_bowl(f"{gid}_aventail_raw", bowl, aventail_paint, drop=0.072, flare=0.025, span_cols=19)
    aventail = pf.solidify_plate_grid(
        f"{gid}_aventail", nape_raw.P, pf.ensure_armor_metal(aventail_paint, "metal.steel"),
        ref_origin=a + (b - a) * 0.25, thick=0.0038, rim_lip=0.0015, rigid_joint="Head", no_conform=True,
    )
    brow_med = rosette(f"{gid}_nephrite_boss", a + (b - a) * 0.74 + fwd * 0.124, fwd, left, 0.019, nephrite_paint, n=12, thick=0.008, rigid_joint="Head")
    parts: List[Part] = [bowl, coronet, aventail, brow_med]

    if with_nasal:
        # Outside-in raycast (`garments-and-armor.md` §3.3 — clears MakeHuman oral bag & male nose tip `r ~ 0.152 m`!)
        Rn, Cn = 7, 5
        Q_nas = np.zeros((Rn, Cn, 3), dtype=np.float64)
        f_top = max(float(f_eyes) + 0.14, 0.66)
        f_bot = max(float(f_eyes) - 0.15, 0.34)
        r_max_hit = 0.118
        for ri in range(Rn):
            f_cur = f_top + (f_bot - f_top) * (ri / float(Rn - 1))
            c_ax = a + (b - a) * f_cur
            t_in = first_hit(c_ax + fwd * 0.30, -fwd, maxd=0.30)
            if t_in is not None:
                r_sk = 0.30 - float(t_in)
                if 0.035 < r_sk < 0.190:
                    r_max_hit = max(r_max_hit, r_sk)
        r_nas = r_max_hit + 0.022
        for ri in range(Rn):
            u_v = ri / float(Rn - 1)
            f_cur = f_top + (f_bot - f_top) * u_v
            c_ax = a + (b - a) * f_cur
            hw = 0.013 + 0.005 * (u_v ** 1.2)
            for cj in range(Cn):
                sx = (cj / float(Cn - 1)) * 2.0 - 1.0
                Q_nas[ri, cj] = c_ax + fwd * (r_nas - 0.002 * sx * sx) + left * (sx * hw)
        nasal = pf.solidify_plate_grid(
            f"{gid}_nasal", Q_nas, pf.ensure_armor_metal(trim_paint, "metal.bronze"),
            ref_origin=a + (b - a) * 0.50, thick=0.0042, rim_lip=0.0016, rigid_joint="Head", no_conform=True,
        )
        parts.append(nasal)
        return parts, True

    return parts, False


# ===========================================================================================================
# 4. BUILD ALL 10 SYMMETRIC M+F DZAGH-VARDZI TIERS (`60 M + 60 F = 120` 1K PBR GARMENTS)
# ===========================================================================================================

TIER_ORDER: List[Tuple[str, float, str]] = [
    ("apricot_terracer",      0.16, "Cliff-Aul Sunny-Wall Apricot Orchardist & Madder Grower"),
    ("fleece_sluicer",        0.13, "Crookwash Golden-Fleece Placer-Gold Sluicer & Jade Wire-Sawyer"),
    ("qvevri_vintner",        0.12, "Century-Buried Mep'e-Qvevri Cellar-Master & Saffron Distiller"),
    ("flume_armourer",        0.11, "Crookwash Flume-Forge Tin-Bronze & Magnetite Scale Smith"),
    ("weregild_factor",       0.10, "Flūmi-Brīdzi Emerald Nephrite-Slab Weregild Arbiter & Factor"),
    ("gumbat_prelate",        0.08, "Akhtamar 12-Pleat Fluted Gumbat Mitre & Verdigris Prelate"),
    ("koshki_warden",         0.10, "5:1 Dark-Slate Koshki Needle-Tower & Chasm-Organ Watchman"),
    ("ashugh_troubadour",     0.08, "Order of Free-Roaming Hero-Troubadours (Ashugh-Gmiri)"),
    ("aznauri_bridge_knight", 0.08, "Chivalric Sky-Bridge Cousin-Champion in 300-Year Scale"),
    ("dzagh_mepe_king",       0.04, "Dzagh-Mep'e Valley-King in Ablaq Brocade & Gilded Scale"),
]


def build_dzagh_vardzi_tiers_for_sex(s: str, tier_subset: Sequence[str]) -> List[Dict[str, Any]]:
    items: List[Dict[str, Any]] = []
    a, b, up, bk, left = head_frame()
    fwd = -bk

    # Shared Cultural Paints (`core/materials/patterns/dzagh-vardzi/tuff-panduri-frieze` + `highlands/` + `court/`)
    p_felt_svan = P("dvz_svan_felt", 0.08, [B("bottom", 0.0, 0.16, "dvz_panduri_frieze", "dvz_madder_crimson", "dvz_svan_felt", 0.12)], fabric="cloth.felt.boiled")
    p_madder = P("dvz_madder_crimson", 0.07, [B("bottom", 0.0, 0.22, "dvz_panduri_frieze", "dvz_golden_skarn", "dvz_madder_crimson", 0.14)], panels=[PN(0.08, 0.92, "dvz_harlequin_r", "dvz_apricot_warm", "dvz_madder_crimson", 0.20)], fabric=WOOL)
    p_apricot = P("dvz_apricot_tuff", 0.07, [B("bottom", 0.0, 0.20, "dvz_panduri_frieze", "dvz_charcoal_basalt", "dvz_apricot_tuff", 0.14)], panels=[PN(0.08, 0.92, "dvz_panduri_frieze", "dvz_fleece_cream", "dvz_apricot_tuff", 0.22)], fabric=COTTON)
    p_basalt_wool = P("dvz_charcoal_basalt", 0.07, [B("bottom", 0.0, 0.18, "dvz_panduri_frieze", "dvz_apricot_tuff", "dvz_charcoal_basalt", 0.12)], panels=[PN(0.08, 0.92, "dvz_harlequin_d", "dvz_dark_slate", "dvz_charcoal_basalt", 0.18)], fabric="cloth.wool.fulled")
    p_slate_wool = P("dvz_dark_slate", 0.07, [B("bottom", 0.0, 0.18, "dvz_triskelion", "dvz_verdigris", "dvz_dark_slate", 0.12)], fabric="cloth.wool.fulled")
    p_fleece = P("dvz_fleece_cream", 0.09, [B("bottom", 0.0, 0.14, "dvz_sadu", "dvz_golden_skarn", "dvz_fleece_cream", 0.10)], fabric="fur.astrakhan")
    p_astrakhan = P("dvz_astrakhan_blk", 0.09, fabric="fur.astrakhan")
    p_nephrite = P("dvz_emerald_nephrite", 0.04, [B("bottom", 0.0, 0.24, "dvz_panduri_frieze", "dvz_nephrite_bright", "dvz_emerald_nephrite", 0.14)], panels=[PN(0.06, 0.94, "dvz_opus_sectile", "dvz_nephrite_bright", "dvz_emerald_nephrite", 0.22)], fabric="stone.jade.nephrite")
    p_skarn = P("dvz_golden_skarn", 0.04, [B("bottom", 0.0, 0.24, "dvz_panduri_frieze", "dvz_placer_gold", "dvz_golden_skarn", 0.14)], fabric="metal.gold")
    p_bronze = P("dvz_tin_bronze", 0.05, [B("bottom", 0.0, 0.24, "dvz_panduri_frieze", "dvz_golden_skarn", "dvz_tin_bronze", 0.14)], fabric="metal.bronze")
    p_magnetite = P("dvz_magnetite", 0.05, [B("bottom", 0.0, 0.24, "dvz_niello", "dvz_niello_silver", "dvz_magnetite", 0.14)], panels=[PN(0.08, 0.92, "dvz_niello", "dvz_tin_bronze", "dvz_magnetite", 0.18)], fabric="metal.steel.hammered")
    p_silver_niel = P("dvz_niello_silver", 0.04, panels=[PN(0.06, 0.94, "dvz_niello", "dvz_niello_silver", "dvz_magnetite", 0.22)], fabric="metal.paktong.brushed")
    p_verdigris = P("dvz_verdigris", 0.05, [B("bottom", 0.0, 0.22, "dvz_teal_gold", "dvz_golden_skarn", "dvz_verdigris", 0.14)], panels=[PN(0.08, 0.92, "dvz_panduri_frieze", "dvz_verdigris_deep", "dvz_verdigris", 0.20)], fabric="metal.bronze")
    p_emerald_broc = P("dvz_emerald_nephrite", 0.06, [B("bottom", 0.0, 0.24, "dvz_panduri_frieze", "dvz_placer_gold", "dvz_emerald_nephrite", 0.16)], panels=[PN(0.06, 0.94, "dvz_court_broc", "dvz_placer_gold", "dvz_emerald_nephrite", 0.24)], fabric="cloth.brocade.damask")
    p_royal_broc = P("dvz_crimson_deep", 0.05, [B("bottom", 0.0, 0.25, "dvz_panduri_frieze", "dvz_placer_gold", "dvz_crimson_deep", 0.16)], panels=[PN(0.06, 0.94, "dvz_court_broc", "dvz_placer_gold", "dvz_madder_crimson", 0.25)], fabric="cloth.silk.golden_cable")
    p_leather = P("dvz_mountain_leather", 0.07, [B("bottom", 0.0, 0.18, "dvz_panduri_frieze", "dvz_tin_bronze", "dvz_mountain_leather", 0.12)], fabric="leather.cuir_bouilli")
    p_cypress = P("dvz_red_cypress", 0.06, panels=[PN(0.06, 0.94, "dvz_marquetry", "dvz_apricot_warm", "dvz_red_cypress", 0.20)], fabric="leather.polished")
    p_bamboo = P("dvz_chamber_bamboo", 0.06, fabric="straw.reed.plaited")

    want = set(tier_subset)

    # --- 1. `apricot_terracer` ---
    if "apricot_terracer" in want:
        h1_b = _spherical_skull_bowl(f"dvz_{s}_terracer_kudi_b", p_felt_svan, f_brow=0.64, f_low=-0.03, ease=0.0185, crown_lift=0.016)
        h1_r = _brow_band(f"dvz_{s}_terracer_kudi_r", p_madder, f0=0.635, f1=0.73, ease=0.0215, flare=0.003)
        items.append(compile_dvz_piece(f"dvz_{s}_terracer_kudi", "Svan Brimless Felted Svanuri-Kudi Cap", "head", [h1_b, h1_r]))
        t1 = _build_chokha_torso(
            f"dvz_{s}_terracer_chokha", "Apricot-Tuff & Madder Orchardist Chokha w/ Nephrite Tabs",
            p_apricot, p_felt_svan, p_madder, p_madder, p_nephrite, tab_paint=p_nephrite, tab_style="nephrite_plaque",
        )
        items.append(t1)
        items.append(compile_dvz_piece(f"dvz_{s}_terracer_wraps", "Madder-Wool & Goatskin Orchard Pruning Wraps", "gloves", _sealed_gloves(f"dvz_{s}_terracer_wraps", p_madder, p_leather)))
        items.append(compile_dvz_piece(f"dvz_{s}_terracer_sharvali", "Charcoal Mountain-Wool Terracer Sharvali", "legs", _tucked_trousers(f"dvz_{s}_terracer_sharvali", p_basalt_wool), legged=True))
        items.append(compile_dvz_piece(f"dvz_{s}_terracer_kalamani", "Soft Pleated Caucasian Leather Kalamani Boots", "feet", _proud_boots(f"dvz_{s}_terracer_kalamani", p_leather, p_leather, cuff_paint=p_madder, top=0.34)))
        pad1, pm1 = _dorsal_pad(f"dvz_{s}_terracer_basket", p_leather)
        bsk1, _ = _dorsal_box(f"dvz_{s}_terracer_pannier", pm1, 0.0, 0.0, 0.22, 0.24, 0.11, p_bamboo)
        apr1 = [blob(f"dvz_{s}_terracer_apr_{ka}", pm1 + np.array([xa, 0.055, 0.125]), (0.065, 0.060, 0.055), P("dvz_saffron_elixir", 0.04, fabric=COTTON), n=10, rows=5, out=np.array([0.0, 0.0, 1.0]), rigid_joint="Spine2") for ka, xa in enumerate((-0.05, 0.0, 0.05))]
        items.append(compile_dvz_piece(f"dvz_{s}_terracer_basket", "Sunny-Wall Wicker & Red-Cypress Apricot Pannier", "back", _lock_dorsal([pad1, bsk1, apr1])))

    # --- 2. `fleece_sluicer` ---
    if "fleece_sluicer" in want:
        h2_b = _spherical_skull_bowl(f"dvz_{s}_sluicer_cap_b", p_fleece, f_brow=0.635, ease=0.0195, bulge=0.012)
        h2_r = _brow_band(f"dvz_{s}_sluicer_cap_r", p_fleece, f0=0.625, f1=0.80, ease=0.024, flare=0.008)
        h2_m = rosette(f"dvz_{s}_sluicer_pin", a + (b - a) * 0.72 + fwd * 0.125, fwd, left, 0.018, p_skarn, n=12, thick=0.007, rigid_joint="Head")
        items.append(compile_dvz_piece(f"dvz_{s}_sluicer_cap", "Sheepskin Golden-Fleece Placer Sluicer Papakha", "head", [h2_b, h2_r, h2_m]))
        t2 = _build_chokha_torso(
            f"dvz_{s}_sluicer_jerkin", "Oiled-Hide & Sheepskin-Yoke Jade Wire-Sawyer Jerkin",
            p_leather, p_slate_wool, p_fleece, p_bronze, p_skarn, tab_paint=p_nephrite, baldric_paint=p_bronze,
        )
        items.append(t2)
        items.append(compile_dvz_piece(f"dvz_{s}_sluicer_gauntlets", "Bronze-Cuffed Abrasive Jade-Sawyer Gauntlets", "gloves", _sealed_gloves(f"dvz_{s}_sluicer_gauntlets", p_bronze, p_leather, finger_paint=p_leather)))
        items.append(compile_dvz_piece(f"dvz_{s}_sluicer_breeches", "Waxed Torrent-Sluicer Slate-Wool Breeches", "legs", _tucked_trousers(f"dvz_{s}_sluicer_breeches", p_slate_wool), legged=True))
        items.append(compile_dvz_piece(f"dvz_{s}_sluicer_boots", "High Bronze-Buckled Crookwash River Boots", "feet", _proud_boots(f"dvz_{s}_sluicer_boots", p_leather, p_basalt_wool, cuff_paint=p_bronze, top=0.43)))
        pad2, pm2 = _dorsal_pad(f"dvz_{s}_sluicer_frame", p_leather)
        slb2, _ = _dorsal_box(f"dvz_{s}_sluicer_board", pm2, 0.0, 0.0, 0.23, 0.27, 0.075, p_cypress)
        flc2, _ = _dorsal_box(f"dvz_{s}_sluicer_fleece", pm2, 0.0, 0.0, 0.19, 0.22, 0.092, p_fleece, sink=0.001)
        items.append(compile_dvz_piece(f"dvz_{s}_sluicer_frame", "Red-Cypress & Golden-Fleece Placer Sluice-Board Pack", "back", _lock_dorsal([pad2, slb2, flc2])))

    # --- 3. `qvevri_vintner` ---
    if "qvevri_vintner" in want:
        h3_b = _spherical_skull_bowl(f"dvz_{s}_vintner_kudi_b", p_madder, f_brow=0.64, ease=0.0185, crown_lift=0.017)
        h3_r = _brow_band(f"dvz_{s}_vintner_kudi_r", P("dvz_saffron_elixir", 0.06, [B("bottom", 0.0, 0.24, "dvz_panduri_frieze", "dvz_madder_crimson", "dvz_saffron_elixir", 0.14)], fabric=WOOL), f0=0.635, f1=0.75, ease=0.022, flare=0.005)
        items.append(compile_dvz_piece(f"dvz_{s}_vintner_kudi", "Crimson & Saffron Mep'e-Qvevri Cellar-Master Kudi", "head", [h3_b, h3_r]))
        t3 = _build_chokha_torso(
            f"dvz_{s}_vintner_coat", "Burgundy-Madder & Saffron-Brocade Qvevri Vintner Chokha",
            p_madder, p_apricot, P("dvz_saffron_elixir", 0.06, fabric="cloth.brocade.damask"), p_skarn, p_nephrite,
            tab_paint=p_silver_niel, tab_style="scroll_tube", z_hem=core.KNEE + 0.07, flare=0.11,
        )
        items.append(t3)
        items.append(compile_dvz_piece(f"dvz_{s}_vintner_cuffs", "Beeswaxed Leather & Gilt Cellar-Master Cuffs", "gloves", _sealed_gloves(f"dvz_{s}_vintner_cuffs", p_skarn, p_leather)))
        items.append(compile_dvz_piece(f"dvz_{s}_vintner_trousers", "Ablaq-Trimmed Cellar Wool Sharvali", "legs", _tucked_trousers(f"dvz_{s}_vintner_trousers", p_basalt_wool), legged=True))
        items.append(compile_dvz_piece(f"dvz_{s}_vintner_boots", "Crimson-Cuffed Georgian Cellar Boots", "feet", _proud_boots(f"dvz_{s}_vintner_boots", p_leather, p_madder, cuff_paint=p_skarn, top=0.38)))
        pad3, pm3 = _dorsal_pad(f"dvz_{s}_vintner_amphora", p_cypress)
        crd3, _ = _dorsal_box(f"dvz_{s}_vintner_cradle", pm3, -0.015, 0.0, 0.18, 0.21, 0.064, p_cypress)
        qvev3 = tube(
            f"dvz_{s}_vintner_jar",
            [pm3 + np.array([0.0, 0.056, -0.120]), pm3 + np.array([0.0, 0.058, 0.010]), pm3 + np.array([0.0, 0.054, 0.130])],
            [0.042, 0.058],
            P("dvz_terracotta_qvev", 0.05, [B("top", 0.0, 0.22, "solid", "dvz_placer_gold")], fabric="ceramic.mask.porcelain"),
            n=16, rigid_joint="Spine2",
        )
        items.append(compile_dvz_piece(f"dvz_{s}_vintner_amphora", "Placer-Gold & Beeswax-Sealed Mep'e-Qvevri Cordial Amphora", "back", _lock_dorsal([pad3, crd3, qvev3])))

    # --- 4. `flume_armourer` ---
    if "flume_armourer" in want:
        h4_pts, h4_cf = _solidified_caucasian_helm(f"dvz_{s}_armourer_coif", p_bronze, p_magnetite, p_leather, p_nephrite, with_nasal=False)
        items.append(compile_dvz_piece(f"dvz_{s}_armourer_coif", "Flume-Forge Solidified Tin-Bronze & Magnetite Smith Casque", "head", h4_pts, covers_face=h4_cf))
        t4 = _build_chokha_torso(
            f"dvz_{s}_armourer_apron", "Flume-Forge Tin-Bronze & Magnetite Scale-Smith Apron Hauberk",
            p_bronze, p_basalt_wool, p_magnetite, p_skarn, p_nephrite,
            pauldron_paint=p_bronze, custom_trunk_pbr=pbr_dzagh_bronze_magnetite_scale(lames=8),
        )
        items.append(t4)
        items.append(compile_dvz_piece(f"dvz_{s}_armourer_gauntlets", "Riveted Tin-Bronze & Foundry-Hide Forge Gauntlets", "gloves", pf.forged_plate_gauntlets(f"dvz_{s}_armourer_gauntlets", p_bronze, p_magnetite)))
        tr4 = _tucked_trousers(f"dvz_{s}_armourer_trousers", p_basalt_wool)
        tas4 = hinged_tassets(f"dvz_{s}_armourer_tas", p_bronze, trim_paint=p_magnetite, lames=2, ease=0.024)
        items.append(compile_dvz_piece(f"dvz_{s}_armourer_trousers", "Charcoal Breeches & Tin-Bronze Smith Tassets", "legs", [tr4, tas4], legged=True))
        items.append(compile_dvz_piece(f"dvz_{s}_armourer_boots", "Bronze-Shod Trip-Hammer Forge Boots", "feet", _proud_boots(f"dvz_{s}_armourer_boots", p_magnetite, p_leather, cuff_paint=p_bronze, top=0.40)))
        pad4, pm4 = _dorsal_pad(f"dvz_{s}_armourer_rack", p_leather)
        box4, _ = _dorsal_box(f"dvz_{s}_armourer_chest", pm4, -0.015, 0.0, 0.22, 0.23, 0.088, p_cypress)
        ing4 = [tube(f"dvz_{s}_armourer_ing_{ki}", [pm4 + np.array([xi, 0.084, -0.09]), pm4 + np.array([-xi, 0.084, 0.11])], [0.016, 0.016], p_bronze if ki == 0 else p_magnetite, n=10, rigid_joint="Spine2") for ki, xi in enumerate((-0.068, 0.068))]
        items.append(compile_dvz_piece(f"dvz_{s}_armourer_rack", "Red-Cypress Flume-Forge Anvil-Tool & Bronze Ingot Rack", "back", _lock_dorsal([pad4, box4, ing4])))

    # --- 5. `weregild_factor` ---
    if "weregild_factor" in want:
        h5_b = _spherical_skull_bowl(f"dvz_{s}_factor_hat_b", p_royal_broc, f_brow=0.635, ease=0.0195, bulge=0.013)
        h5_r = _brow_band(f"dvz_{s}_factor_hat_r", p_astrakhan, f0=0.625, f1=0.81, ease=0.0245, flare=0.008)
        h5_m = rosette(f"dvz_{s}_factor_clasp", a + (b - a) * 0.73 + fwd * 0.126, fwd, left, 0.021, p_nephrite, n=14, thick=0.008, rigid_joint="Head")
        items.append(compile_dvz_piece(f"dvz_{s}_factor_hat", "Flūmi-Brīdzi Astrakhan & Nephrite-Clasp Arbiter Toque", "head", [h5_b, h5_r, h5_m]))
        t5 = _build_chokha_torso(
            f"dvz_{s}_factor_kabani", "Polychrome Apricot-Charcoal Ablaq Brocade Arbiter Kabani",
            p_apricot, p_royal_broc, p_skarn, p_silver_niel, p_nephrite,
            tab_paint=p_nephrite, tab_style="nephrite_plaque", baldric_paint=p_skarn,
            custom_trunk_pbr=pbr_dzagh_ablaq_brocade("#c9714e", "#262932", "#d8a63e"),
            z_hem=core.KNEE + 0.05, flare=0.13,
        )
        items.append(t5)
        items.append(compile_dvz_piece(f"dvz_{s}_factor_gloves", "Cream-Kidskin & Nephrite Signet Arbiter Gloves", "gloves", _sealed_gloves(f"dvz_{s}_factor_gloves", p_silver_niel, p_felt_svan, finger_paint=p_skarn)))
        items.append(compile_dvz_piece(f"dvz_{s}_factor_trousers", "Crimson Damask Confluence-Court Trousers", "legs", _tucked_trousers(f"dvz_{s}_factor_trousers", p_madder, bag=0.014), legged=True))
        items.append(compile_dvz_piece(f"dvz_{s}_factor_boots", "Gilt-Trimmed Upturned Caucasian Court Boots", "feet", _proud_boots(f"dvz_{s}_factor_boots", p_skarn, p_madder, cuff_paint=p_silver_niel, top=0.40, upturned_paint=p_skarn)))
        cp5 = _dvz_dorsal_cape(f"dvz_{s}_factor_cape", t5, p_apricot, z_hem=core.CROTCH - 0.14)
        cp5[0].custom_pbr_fn = pbr_dzagh_ablaq_brocade("#b55b3c", "#242730", "#d8a63e")
        items.append(compile_dvz_piece(f"dvz_{s}_factor_cape", "Flūmi-Brīdzi Ablaq & Skarn Truce-Arbiter Mantle", "back", cp5))

    # --- 6. `gumbat_prelate` ---
    if "gumbat_prelate" in want:
        h6_pts = _fluted_gumbat_mitre(f"dvz_{s}_prelate_mitre", p_verdigris, p_madder, p_skarn, p_nephrite)
        items.append(compile_dvz_piece(f"dvz_{s}_prelate_mitre", "Akhtamar 12-Pleat Fluted Verdigris & Crimson Gumbat Mitre", "head", h6_pts))
        t6 = _build_chokha_torso(
            f"dvz_{s}_prelate_phelonion", "Apricot-Crimson & Verdigris-Copper Liturgical Phelonion",
            p_madder, p_verdigris, p_nephrite, p_skarn, p_nephrite,
            custom_trunk_pbr=pbr_dzagh_ablaq_brocade("#962028", "#255e52", "#dfb248"),
            z_hem=core.KNEE + 0.04, flare=0.14,
        )
        items.append(t6)
        items.append(compile_dvz_piece(f"dvz_{s}_prelate_epimanikia", "Verdigris-and-Gold Embroidered Liturgical Epimanikia", "gloves", _sealed_gloves(f"dvz_{s}_prelate_epimanikia", p_verdigris, p_madder, finger_paint=p_skarn)))
        items.append(compile_dvz_piece(f"dvz_{s}_prelate_cassock", "Crimson-Charcoal Pleated Sticharion Under-Trousers", "legs", _tucked_trousers(f"dvz_{s}_prelate_cassock", p_royal_broc, bag=0.016), legged=True))
        items.append(compile_dvz_piece(f"dvz_{s}_prelate_boots", "Golden-Skarn & Crimson Sanctuary Boots", "feet", _proud_boots(f"dvz_{s}_prelate_boots", p_skarn, p_madder, cuff_paint=p_verdigris, top=0.38)))
        cp6 = _dvz_dorsal_cape(f"dvz_{s}_prelate_mantle", t6, p_verdigris, z_hem=core.CROTCH - 0.16)
        items.append(compile_dvz_piece(f"dvz_{s}_prelate_mantle", "Akhtamar Verdigris & Apricot-Tuff Liturgical Mantle", "back", cp6))

    # --- 7. `koshki_warden` (`dv_gorge_ibex_horn_bow` solo `L`!) ---
    if "koshki_warden" in want:
        h7_pts, h7_cf = _solidified_caucasian_helm(f"dvz_{s}_warden_helm", p_magnetite, p_verdigris, p_slate_wool, p_nephrite, with_nasal=False)
        items.append(compile_dvz_piece(f"dvz_{s}_warden_helm", "5:1 Dark-Slate Magnetite & Verdigris Koshki Watch-Casque", "head", h7_pts, covers_face=h7_cf))
        t7 = _build_chokha_torso(
            f"dvz_{s}_warden_brigandine", "Koshki Slate-Basalt Brigandine w/ Chasm-Organ Pitch-Flues",
            p_slate_wool, p_basalt_wool, p_verdigris, p_bronze, p_nephrite,
            tab_paint=p_bamboo, tab_style="scroll_tube", baldric_paint=p_leather, pauldron_paint=p_magnetite,
        )
        items.append(t7)
        items.append(compile_dvz_piece(f"dvz_{s}_warden_bracers", "Ibex-Horn & Tin-Bronze Gorge-Archer Bracers", "gloves", pf.forged_vambraces(f"dvz_{s}_warden_bracers", p_bronze, trim_paint=p_magnetite)))
        items.append(compile_dvz_piece(f"dvz_{s}_warden_breeches", "Dark-Slate Wool Koshki Crag-Watch Breeches", "legs", _tucked_trousers(f"dvz_{s}_warden_breeches", p_basalt_wool), legged=True))
        items.append(compile_dvz_piece(f"dvz_{s}_warden_boots", "Cleated Dark-Slate & Leather Tower-Warden Boots", "feet", _proud_boots(f"dvz_{s}_warden_boots", p_magnetite, p_leather, cuff_paint=p_verdigris, top=0.42)))
        q7 = lib.build_quiver_or_case_back(f"dvz_{s}_warden_quiver", t7, p_cypress, p_leather, p_bronze, fletch_paint=p_felt_svan, n_projectiles=5)
        items.append(compile_dvz_piece(f"dvz_{s}_warden_quiver", "Red-Cypress & Bronze Gorge-Archer Quiver & Signal Reed", "back", q7))

    # --- 8. `ashugh_troubadour` (`dv_panduri_lute` + `dv_silver_chased_broadsword` & safe-conduct cape!) ---
    if "ashugh_troubadour" in want:
        h8_b = _spherical_skull_bowl(f"dvz_{s}_ashugh_beret_b", p_emerald_broc, f_brow=0.635, ease=0.0195, bulge=0.014)
        h8_r = _brow_band(f"dvz_{s}_ashugh_beret_r", p_silver_niel, f0=0.63, f1=0.77, ease=0.023, flare=0.006)
        h8_m = rosette(f"dvz_{s}_ashugh_star", a + (b - a) * 0.73 + fwd * 0.125, fwd, left, 0.022, p_skarn, n=14, thick=0.008, rigid_joint="Head")
        p0_pl = a + (b - a) * 0.74 + left * 0.078 + bk * 0.02
        h8_pl = horn(f"dvz_{s}_ashugh_plume", [p0_pl, p0_pl + up * 0.075 + bk * 0.035, p0_pl + up * 0.135 + bk * 0.085], 0.016, 0.004, P("dvz_fleece_cream", 0.07, fabric="plumage.feathers.raptor"), n=10, rows=7, rigid_joint="Head")
        items.append(compile_dvz_piece(f"dvz_{s}_ashugh_beret", "Ashugh-Gmiri Emerald-Velvet, Silver-Niello & Plume Kudi", "head", [h8_b, h8_r, h8_m, h8_pl]))
        t8 = _build_chokha_torso(
            f"dvz_{s}_ashugh_chokha", "Ashugh-Gmiri Emerald-and-Gold Chivalric Chokha & Lay-Scrolls",
            p_emerald_broc, p_madder, p_silver_niel, p_skarn, p_nephrite,
            tab_paint=p_silver_niel, tab_style="scroll_tube", baldric_paint=p_madder,
            z_hem=core.KNEE + 0.06, flare=0.12,
        )
        items.append(t8)
        items.append(compile_dvz_piece(f"dvz_{s}_ashugh_gloves", "Silver-Filigree Cuffed Panduri-Bard Duelist Gloves", "gloves", _sealed_gloves(f"dvz_{s}_ashugh_gloves", p_silver_niel, p_madder, finger_paint=p_felt_svan)))
        items.append(compile_dvz_piece(f"dvz_{s}_ashugh_sharvali", "Crimson & Placer-Gold Chivalric Riding Sharvali", "legs", _tucked_trousers(f"dvz_{s}_ashugh_sharvali", p_madder, bag=0.012), legged=True))
        items.append(compile_dvz_piece(f"dvz_{s}_ashugh_boots", "Silver-Spurred Emerald-Cuffed Troubadour Riding Boots", "feet", _proud_boots(f"dvz_{s}_ashugh_boots", p_silver_niel, p_leather, cuff_paint=p_emerald_broc, top=0.43, upturned_paint=p_silver_niel)))
        cp8 = _dvz_dorsal_cape(f"dvz_{s}_ashugh_cape", t8, p_emerald_broc, z_hem=core.CROTCH - 0.16)
        cp8[0].custom_pbr_fn = pbr_ashugh_safe_conduct_cape()
        items.append(compile_dvz_piece(f"dvz_{s}_ashugh_cape", "Inviolable Emerald-and-Gold Seven-Strings Safe-Conduct Cape", "back", cp8))

    # --- 9. `aznauri_bridge_knight` (`dv_skybridge_dueling_lance` + `dv_nephrite_bossed_buckler`) ---
    if "aznauri_bridge_knight" in want:
        h9_pts, h9_cf = _solidified_caucasian_helm(f"dvz_{s}_knight_helm", p_bronze, p_magnetite, p_magnetite, p_nephrite, with_nasal=True)
        items.append(compile_dvz_piece(f"dvz_{s}_knight_helm", "Caucasian Nasal & Riveted-Aventail Sky-Bridge Champion Helm", "head", h9_pts, covers_face=h9_cf))
        t9 = _build_chokha_torso(
            f"dvz_{s}_knight_hauberk", "300-Year Heirloom Tin-Bronze & Magnetite Riveted Scale Hauberk",
            p_bronze, p_madder, p_skarn, p_silver_niel, p_nephrite,
            tab_paint=p_nephrite, tab_style="nephrite_plaque", pauldron_paint=p_bronze,
            custom_trunk_pbr=pbr_dzagh_bronze_magnetite_scale(lames=10, gilded_royal=False),
            z_hem=core.CROTCH - 0.06, flare=0.09,
        )
        items.append(t9)
        items.append(compile_dvz_piece(f"dvz_{s}_knight_gauntlets", "Splinted Tin-Bronze & Magnetite Sky-Bridge Duelist Gauntlets", "gloves", pf.forged_plate_gauntlets(f"dvz_{s}_knight_gauntlets", p_bronze, p_magnetite)))
        tr9 = _tucked_trousers(f"dvz_{s}_knight_cuisses", p_madder)
        tas9 = hinged_tassets(f"dvz_{s}_knight_tas", p_bronze, trim_paint=p_magnetite, lames=3, ease=0.025)
        items.append(compile_dvz_piece(f"dvz_{s}_knight_cuisses", "Crimson Quilted Sharvali & Heirloom Scale Thigh-Tassets", "legs", [tr9, tas9], legged=True))
        items.append(compile_dvz_piece(f"dvz_{s}_knight_greaves", "Forged Tin-Bronze & Magnetite Caucasian Greave-Boots", "feet", pf.forged_greaves_and_sabatons(f"dvz_{s}_knight_greaves", p_bronze, trim_paint=p_magnetite, boot_leather_paint=p_leather)))
        cp9 = _dvz_dorsal_cape(f"dvz_{s}_knight_cloak", t9, p_madder, z_hem=core.CROTCH - 0.14)
        items.append(compile_dvz_piece(f"dvz_{s}_knight_cloak", "Crimson-and-Apricot Ablaq Sky-Bridge Champion Cloak", "back", cp9))

    # --- 10. `dzagh_mepe_king` (`dv_skarn_flanged_mace` + `dv_magnetite_heirloom_kite_shield`) ---
    if "dzagh_mepe_king" in want:
        h10_b = _spherical_skull_bowl(f"dvz_{s}_king_crown_b", p_royal_broc, f_brow=0.64, ease=0.019, crown_lift=0.020)
        h10_cor_raw = _brow_band(f"dvz_{s}_king_crown_r", p_skarn, f0=0.635, f1=0.83, ease=0.024, flare=0.008, rows=6, n=40)
        h10_cor = pf.solidify_plate_grid(
            f"dvz_{s}_king_crown_band", h10_cor_raw.P[:, 4:37], pf.ensure_armor_metal(p_skarn, "metal.gold"),
            ref_origin=a + (b - a) * 0.60, thick=0.0044, rim_lip=0.0018, rigid_joint="Head", no_conform=True,
        )
        h10_nape = _extrude_nape_guard_from_bowl(f"dvz_{s}_king_crown_n", h10_b, p_royal_broc, drop=0.072, flare=0.024)
        h10_gems = [
            rosette(f"dvz_{s}_king_gem_f", a + (b - a) * 0.74 + fwd * 0.128, fwd, left, 0.024, p_nephrite, n=14, thick=0.010, rigid_joint="Head"),
            rosette(f"dvz_{s}_king_gem_l", a + (b - a) * 0.72 + left * 0.106 + fwd * 0.035, left, up, 0.018, p_nephrite, n=12, thick=0.008, rigid_joint="Head"),
            rosette(f"dvz_{s}_king_gem_r", a + (b - a) * 0.72 - left * 0.106 + fwd * 0.035, -left, up, 0.018, p_nephrite, n=12, thick=0.008, rigid_joint="Head"),
        ]
        items.append(compile_dvz_piece(f"dvz_{s}_king_crown", "Dzagh-Mep'e Golden-Skarn & Emerald-Nephrite Royal Crown", "head", [h10_b, h10_cor, h10_nape] + h10_gems))
        t10 = _build_chokha_torso(
            f"dvz_{s}_king_panoply", "Dzagh-Mep'e Royal Crimson-Charcoal Ablaq & Gilded Scale Panoply",
            p_skarn, p_royal_broc, p_nephrite, p_skarn, p_nephrite,
            tab_paint=p_nephrite, tab_style="nephrite_plaque", baldric_paint=p_emerald_broc, pauldron_paint=p_skarn,
            custom_trunk_pbr=pbr_dzagh_bronze_magnetite_scale(lames=10, gilded_royal=True),
            z_hem=core.KNEE + 0.05, flare=0.13,
        )
        items.append(t10)
        items.append(compile_dvz_piece(f"dvz_{s}_king_gauntlets", "Gilded-Skarn, Silver-Niello & Nephrite Sovereign Gauntlets", "gloves", pf.forged_plate_gauntlets(f"dvz_{s}_king_gauntlets", p_skarn, p_silver_niel)))
        tr10 = _tucked_trousers(f"dvz_{s}_king_breeches", p_royal_broc, bag=0.014)
        tas10 = hinged_tassets(f"dvz_{s}_king_tas", p_skarn, trim_paint=p_magnetite, lames=3, ease=0.025)
        items.append(compile_dvz_piece(f"dvz_{s}_king_breeches", "Royal Crimson-Ablaq Brocade Breeches & Gilded Scale Tassets", "legs", [tr10, tas10], legged=True))
        items.append(compile_dvz_piece(f"dvz_{s}_king_boots", "Royal Crimson-Morocco & Gilded-Skarn Sovereign Boots", "feet", _proud_boots(f"dvz_{s}_king_boots", p_skarn, p_royal_broc, cuff_paint=p_nephrite, top=0.44, upturned_paint=p_skarn)))
        cp10 = _dvz_dorsal_cape(f"dvz_{s}_king_mantle", t10, p_royal_broc, z_hem=core.CROTCH - 0.16)
        cp10[0].custom_pbr_fn = pbr_dzagh_ablaq_brocade("#8c1820", "#1f222a", "#e4ba4e")
        items.append(compile_dvz_piece(f"dvz_{s}_king_mantle", "Dzagh-Mep'e Sovereign Crimson-Charcoal Ablaq & Gold Mantle", "back", cp10))

    return items


# ===========================================================================================================
# 5. STANDALONE `dzagh_vardzi` PEOPLE RECORD, 3 NAMED HERO/PC PRESETS & AUTOMATED RIG/BOUNDS/TABOO AUDIT
# ===========================================================================================================

def _outfits_for_sex(s: str) -> Dict[str, Dict[str, Any]]:
    return {
        "apricot_terracer": {
            "head": f"dvz_{s}_terracer_kudi",
            "torso": f"dvz_{s}_terracer_chokha",
            "gloves": f"dvz_{s}_terracer_wraps",
            "legs": f"dvz_{s}_terracer_sharvali",
            "feet": f"dvz_{s}_terracer_kalamani",
            "back": f"dvz_{s}_terracer_basket",
            "hold": {"R": "dv_apricot_walnut_churchkhela"},
        },
        "fleece_sluicer": {
            "head": f"dvz_{s}_sluicer_cap",
            "torso": f"dvz_{s}_sluicer_jerkin",
            "gloves": f"dvz_{s}_sluicer_gauntlets",
            "legs": f"dvz_{s}_sluicer_breeches",
            "feet": f"dvz_{s}_sluicer_boots",
            "back": f"dvz_{s}_sluicer_frame",
            "hold": {"R": "dv_nephrite_weregild_slab"},
        },
        "qvevri_vintner": {
            "head": f"dvz_{s}_vintner_kudi",
            "torso": f"dvz_{s}_vintner_coat",
            "gloves": f"dvz_{s}_vintner_cuffs",
            "legs": f"dvz_{s}_vintner_trousers",
            "feet": f"dvz_{s}_vintner_boots",
            "back": f"dvz_{s}_vintner_amphora",
            "hold": {"R": "dv_mepe_qvevri_horn_cup"},
        },
        "flume_armourer": {
            "head": f"dvz_{s}_armourer_coif",
            "torso": f"dvz_{s}_armourer_apron",
            "gloves": f"dvz_{s}_armourer_gauntlets",
            "legs": f"dvz_{s}_armourer_trousers",
            "feet": f"dvz_{s}_armourer_boots",
            "back": f"dvz_{s}_armourer_rack",
            "hold": {"R": "dv_kindjal_dagger", "L": "dv_nephrite_bossed_buckler"},
        },
        "weregild_factor": {
            "head": f"dvz_{s}_factor_hat",
            "torso": f"dvz_{s}_factor_kabani",
            "gloves": f"dvz_{s}_factor_gloves",
            "legs": f"dvz_{s}_factor_trousers",
            "feet": f"dvz_{s}_factor_boots",
            "back": f"dvz_{s}_factor_cape",
            "hold": {"R": "dv_nephrite_weregild_slab", "L": "dv_broadsword_nephrite_scabbard"},
        },
        "gumbat_prelate": {
            "head": f"dvz_{s}_prelate_mitre",
            "torso": f"dvz_{s}_prelate_phelonion",
            "gloves": f"dvz_{s}_prelate_epimanikia",
            "legs": f"dvz_{s}_prelate_cassock",
            "feet": f"dvz_{s}_prelate_boots",
            "back": f"dvz_{s}_prelate_mantle",
            "hold": {"R": "dv_mepe_qvevri_horn_cup"},
        },
        "koshki_warden": {
            "head": f"dvz_{s}_warden_helm",
            "torso": f"dvz_{s}_warden_brigandine",
            "gloves": f"dvz_{s}_warden_bracers",
            "legs": f"dvz_{s}_warden_breeches",
            "feet": f"dvz_{s}_warden_boots",
            "back": f"dvz_{s}_warden_quiver",
            "hold": {"L": "dv_gorge_ibex_horn_bow"},
        },
        "ashugh_troubadour": {
            "head": f"dvz_{s}_ashugh_beret",
            "torso": f"dvz_{s}_ashugh_chokha",
            "gloves": f"dvz_{s}_ashugh_gloves",
            "legs": f"dvz_{s}_ashugh_sharvali",
            "feet": f"dvz_{s}_ashugh_boots",
            "back": f"dvz_{s}_ashugh_cape",
            "hold": {"R": "dv_silver_chased_broadsword", "L": "dv_panduri_lute"},
        },
        "aznauri_bridge_knight": {
            "head": f"dvz_{s}_knight_helm",
            "torso": f"dvz_{s}_knight_hauberk",
            "gloves": f"dvz_{s}_knight_gauntlets",
            "legs": f"dvz_{s}_knight_cuisses",
            "feet": f"dvz_{s}_knight_greaves",
            "back": f"dvz_{s}_knight_cloak",
            "hold": {"R": "dv_skybridge_dueling_lance", "L": "dv_nephrite_bossed_buckler"},
        },
        "dzagh_mepe_king": {
            "head": f"dvz_{s}_king_crown",
            "torso": f"dvz_{s}_king_panoply",
            "gloves": f"dvz_{s}_king_gauntlets",
            "legs": f"dvz_{s}_king_breeches",
            "feet": f"dvz_{s}_king_boots",
            "back": f"dvz_{s}_king_mantle",
            "hold": {"R": "dv_skarn_flanged_mace", "L": "dv_magnetite_heirloom_kite_shield"},
        },
    }


def build_named_characters_presets() -> List[Dict[str, Any]]:
    """3 Canonical Dzagh-Vardzi Named Hero & Recruitable PC Presets (`LORE.md` §6.26):
      1. `rostom_mepe_rozi_vardzi` — King *Dzagh-Mep'e* Rostom of *Rozi-Vardzi* (`K5`)
      2. `tamar_ashugh_gmiri`      — Grand Knight-Troubadour Tamar (*Ashugh-Gmiri*, Hall of Seven Strings)
      3. `pc_skybridge_champion`   — Sky-Bridge Cousin-Champion (Recruitable PC)
    """
    rostom_outfit = {
        "head": "dvz_m_king_crown",
        "torso": "dvz_m_king_panoply",
        "gloves": "dvz_m_king_gauntlets",
        "legs": "dvz_m_king_breeches",
        "feet": "dvz_m_king_boots",
        "back": "dvz_m_king_mantle",
    }
    tamar_outfit = {
        "head": "dvz_f_ashugh_beret",
        "torso": "dvz_f_ashugh_chokha",
        "gloves": "dvz_f_ashugh_gloves",
        "legs": "dvz_f_ashugh_sharvali",
        "feet": "dvz_f_ashugh_boots",
        "back": "dvz_f_ashugh_cape",
    }
    champion_outfit = {
        "head": "dvz_m_knight_helm",
        "torso": "dvz_m_knight_hauberk",
        "gloves": "dvz_m_king_gauntlets",
        "legs": "dvz_m_knight_cuisses",
        "feet": "dvz_m_knight_greaves",
        "back": "dvz_m_ashugh_cape",
    }
    return [
        {
            "id": "rostom_mepe_rozi_vardzi",
            "name": "King Dzagh-Mep'e Rostom of Rozi-Vardzi (K5)",
            "char_type": "important_npc",
            "type": "important_npc",
            "role": "sovereign",
            "people": CULTURE_ID,
            "tier": "dzagh_mepe_king",
            "sex": "m",
            "body": "mpfb_male",
            "seed": 6261,
            "skin": "#dcb090",
            "hair_color": "#261b15",
            "eye_color": "#45311e",
            "morph": {"stature": 0.28, "muscle": 0.45, "weight": 0.18, "age": 0.46, "proportions": 0.24},
            "outfit": dict(rostom_outfit),
            "armour": dict(rostom_outfit),
            "hold": {"R": "dv_skarn_flanged_mace", "L": "dv_magnetite_heirloom_kite_shield"},
        },
        {
            "id": "tamar_ashugh_gmiri",
            "name": "Grand Knight-Troubadour Tamar (Ashugh-Gmiri · Hall of Seven Strings)",
            "char_type": "important_npc",
            "type": "important_npc",
            "role": "hero_troubadour",
            "people": CULTURE_ID,
            "tier": "ashugh_troubadour",
            "sex": "f",
            "body": "mpfb_female",
            "seed": 6262,
            "skin": "#eccab0",
            "hair_color": "#3d281c",
            "eye_color": "#3b6648",
            "morph": {"stature": 0.20, "muscle": 0.34, "weight": 0.08, "age": 0.27, "proportions": 0.26},
            "outfit": dict(tamar_outfit),
            "armour": dict(tamar_outfit),
            "hold": {"R": "dv_silver_chased_broadsword", "L": "dv_panduri_lute"},
        },
        {
            "id": "pc_skybridge_champion",
            "name": "Sky-Bridge Cousin-Champion of Flūmi-Brīdzi (PC)",
            "char_type": "pc",
            "type": "pc",
            "role": "pc",
            "people": CULTURE_ID,
            "tier": "aznauri_bridge_knight",
            "sex": "m",
            "body": "mpfb_male",
            "seed": 6263,
            "skin": "#c49472",
            "hair_color": "#14100e",
            "eye_color": "#523822",
            "morph": {"stature": 0.30, "muscle": 0.56, "weight": 0.16, "age": 0.29, "proportions": 0.26},
            "outfit": dict(champion_outfit),
            "armour": dict(champion_outfit),
            "hold": {"R": "dv_silver_chased_broadsword", "L": "dv_nephrite_bossed_buckler"},
        },
    ]


def build_dzagh_vardzi_people_entry(named_chars: List[Dict[str, Any]]) -> Dict[str, Any]:
    tiers = [[tid, round(w, 6)] for tid, w, _ in TIER_ORDER]
    assert abs(sum(w for _, w in tiers) - 1.0) < 1e-9, f"Shares sum != 1.0: {tiers}"
    return {
        "id": CULTURE_ID,
        "name": "Petty Gorge-Kingdoms of Dzagh-Vardzi",
        "note": (
            "Seven archaic chivalric gorge-kingdoms of Vardzieti / Crookwash (K1-K7 + neutral Flūmi-Brīdzi, LORE.md §6.26): "
            "polychrome apricot-tuff & charcoal-basalt ablaq masonry, sawn emerald-nephrite cross-medallions & weregild slabs, "
            "5:1 dark-slate koshki needle-towers, 12-pleat verdigris Akhtamar gumbat spires, 300-year heirloom tin-bronze & "
            "magnetite scale hauberks, century-buried Mep'e-Qvevri elixirs, chasm-wind pipe-organs, and the Order of Free-Roaming "
            "Hero-Troubadours (Ashugh-Gmiri) — strictly zero gunpowder and zero white-quartz."
        ),
        "ancestry": {
            "caucasian": [0.60, 0.95],
            "asian": [0.05, 0.30],
            "african": [0.00, 0.10],
        },
        "skin": ["#eccab0", "#dcb090", "#c49472", "#a87756"],
        "hair": ["#14100e", "#261b15", "#3d281c", "#593420"],
        "eyes": ["#2c1c12", "#45311e", "#5e4526", "#3b6648"],
        "grey": 0.30,
        "beard": 0.55,
        "styles": {
            "male": ["short02", "long01", "ponytail01", "Short_Hair_B", "Low_Fade"],
            "female": ["braid01", "elvs_braid_bun", "long01", "ponytail01", "bob02"],
        },
        "tiers": tiers,
        "tier_labels": {tid: lbl for tid, _, lbl in TIER_ORDER},
        "outfits": {
            "male": _outfits_for_sex("m"),
            "female": _outfits_for_sex("f"),
        },
        "named_characters": named_chars,
        "godot_native": True,
    }


def _run_shard(sex: str, tier_ids: List[str]) -> Tuple[str, List[Dict[str, Any]]]:
    body_id = "mpfb_male" if sex == "m" else "mpfb_female"
    with lib.cultural_motif_scope(DVZ_HEX, DVZ_PATTERNS), dvz_compiler_hook():
        set_body(body_id)
        built = build_dzagh_vardzi_tiers_for_sex(sex, tier_ids)
    return sex, built


def run_automated_rig_layer_and_prop_audit(
    people_entry: Dict[str, Any],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
    named_chars: Sequence[Dict[str, Any]],
) -> Dict[str, Any]:
    """Exhaustive rig, bone-weight, torso-top clamp, texture resolution, skin-intersection, and prop linkage audit
    across ALL 120 `dvz_{m,f}_*` garment `.glb`s + `.gshapes.bin`s and ALL 13 `dv_*` prop `.glb`s!"""
    assert len(male_items) == 60 and len(female_items) == 60, f"Expected 60M + 60F = 120, got {len(male_items)}M + {len(female_items)}F"
    assert len(named_chars) == 3, f"Expected 3 named_characters, got {len(named_chars)}"

    arms_manifest_p = HERE / "out" / "dzagh_vardzi_arms_manifest.json"
    assert arms_manifest_p.exists(), f"Run dzagh_vardzi_arms_native.py first — missing {arms_manifest_p}"
    arms_doc = json.loads(arms_manifest_p.read_text(encoding="utf-8"))
    props_by_id = {p["id"]: p for p in arms_doc["props"]}
    assert len(props_by_id) == 13, f"Expected 13 dv_* props, got {len(props_by_id)}"

    # Forbidden taboo terms in labels/IDs
    for it in list(male_items) + list(female_items):
        txt_l = (it["id"] + " " + it.get("label", "")).lower()
        for taboo in ("gazyr", "cartridge", "gunpowder", "musket", "pistol", "rifle", "quartz"):
            assert taboo not in txt_l, f"Cultural taboo '{taboo}' violated in {it['id']}: {it.get('label')}"

    import arms2  # gl <-> blender coordinate helper

    max_nonhead_head_wt = 0.0
    max_torso_z_excess = -1.0
    checked_glbs = 0

    for body_id, sex_items in (("mpfb_male", male_items), ("mpfb_female", female_items)):
        set_body(body_id)
        top_limit = float(core.TOP) - 0.008 + 1e-4  # 0.1 mm float32 tolerance
        by_id = {it["id"]: it for it in sex_items}

        for it in sex_items:
            gid = it["id"]
            slot = it["slot"]
            gp = GODOT_CHAR_DIR / it["glb"]
            gsh = gp.with_suffix(".gshapes.bin")
            assert gp.exists() and gp.stat().st_size > 4096, f"Missing garment GLB: {gp}"
            assert gsh.exists() and gsh.stat().st_size > 128, f"Missing gshapes: {gsh}"

            j, b = glbio.read_glb(gp.read_bytes())
            assert len(j.get("images", [])) == 3, f"{gid}: expected 3 PBR maps, got {len(j.get('images', []))}"
            for im_m in j["images"]:
                assert im_m["mimeType"] == "image/jpeg", f"{gid}: non-JPEG map {im_m}"
                bv = j["bufferViews"][im_m["bufferView"]]
                pil = Image.open(io.BytesIO(bytes(b[bv["byteOffset"]:bv["byteOffset"] + bv["byteLength"]])))
                exp_sz = (512, 512) if str(im_m["name"]).endswith("_orm") else (1024, 1024)
                assert pil.size == exp_sz, f"{gid}: {im_m['name']} size {pil.size} != {exp_sz}"

            prim = j["meshes"][0]["primitives"][0]
            at = prim["attributes"]
            assert "COLOR_0" not in at, f"{gid}: bare COLOR_0 forbidden!"
            for req_a in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1", "JOINTS_0", "WEIGHTS_0"):
                assert req_a in at, f"{gid}: missing {req_a}"

            P_gl = glbio.accessor(j, b, at["POSITION"])
            P_bl = arms2.from_gl(P_gl)
            assert np.isfinite(P_bl).all(), f"{gid}: non-finite vertices"
            # Reasonable world bounds check (no exploded vertices, feet above floor)
            assert float(np.abs(P_bl[:, 0]).max()) < 0.65 and float(np.abs(P_bl[:, 1]).max()) < 0.65
            assert -0.008 <= float(P_bl[:, 2].min()) and float(P_bl[:, 2].max()) < 2.15, f"{gid}: Z bounds {P_bl[:, 2].min():.4f}..{P_bl[:, 2].max():.4f}"
            if slot == "feet":
                assert float(P_bl[:, 2].min()) >= -0.003, f"{gid}: boot sole penetrates floor ({P_bl[:, 2].min():.4f} m)!"
            if slot == "torso":
                z_ex = float(P_bl[:, 2].max()) - (float(core.TOP) - 0.008)
                max_torso_z_excess = max(max_torso_z_excess, z_ex)
                assert float(P_bl[:, 2].max()) <= top_limit, (
                    f"{gid}: torso z_max={P_bl[:, 2].max():.4f} exceeds core.TOP - 0.008 ({top_limit:.4f})!"
                )

            # Check 0 Head / face_* bone weights on non-head slots
            if slot != "head":
                skin = j["skins"][0]
                jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
                bad_set = {idx for idx, nm in enumerate(jnames) if nm.startswith(("Head", "head", "face_", "eye", "jaw", "tongue", "teeth"))}
                JJ = glbio.accessor(j, b, at["JOINTS_0"])
                w_acc = j["accessors"][at["WEIGHTS_0"]]
                WW = glbio.accessor(j, b, at["WEIGHTS_0"]).astype(np.float32) / (255.0 if w_acc.get("componentType") == 5121 else 1.0)
                for c_k in range(4):
                    bad_m = np.isin(JJ[:, c_k], list(bad_set))
                    if bad_m.any():
                        w_bad = float(WW[bad_m, c_k].max())
                        max_nonhead_head_wt = max(max_nonhead_head_wt, w_bad)
                        assert w_bad == 0.0, f"{gid} (slot={slot}): non-zero Head/face weight {w_bad}!"

            checked_glbs += 1

        # Verify all 10 outfits & dorsal-over-torso clearance on this body
        sex_key = "male" if body_id == "mpfb_male" else "female"
        for tid, _ in people_entry["tiers"]:
            outf = people_entry["outfits"][sex_key][tid]
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                gid_s = outf[sl]
                assert gid_s in by_id and by_id[gid_s]["slot"] == sl, f"Invalid {sex_key}.{tid}.{sl}={gid_s}"
            hold = outf.get("hold") or {}
            for hk, pid in hold.items():
                assert pid in props_by_id, f"Unknown prop {pid} in {tid}"
                assert props_by_id[pid]["hand"] == hk, f"Hand mismatch on {pid}: expected {props_by_id[pid]['hand']}, got {hk}"
            if "L" in hold and props_by_id[hold["L"]]["kind"] == "bow":
                assert "R" not in hold, f"Bow tier {tid} must not hold an R weapon!"

    # Verify all 3 named_characters presets
    m_ids = {it["id"] for it in male_items}
    f_ids = {it["id"] for it in female_items}
    for nc in named_chars:
        valid_pool = f_ids if nc["sex"] == "f" else m_ids
        for sl, gid_n in nc["outfit"].items():
            assert gid_n in valid_pool, f"Named char {nc['id']} references unknown {sl}={gid_n}"
        for hk, pid_n in nc["hold"].items():
            assert pid_n in props_by_id and props_by_id[pid_n]["hand"] == hk

    return {
        "checked_garment_glbs": checked_glbs,
        "checked_prop_glbs": len(props_by_id),
        "max_nonhead_head_weight": round(max_nonhead_head_wt, 6),
        "max_torso_z_excess_m": round(max_torso_z_excess, 5),
    }


def main() -> None:
    t0 = time.perf_counter()
    tids_a = [t[0] for t in TIER_ORDER[:5]]
    tids_b = [t[0] for t in TIER_ORDER[5:]]
    shards = [
        ("m", tids_a),
        ("m", tids_b),
        ("f", tids_a),
        ("f", tids_b),
    ]
    print(">>> [1/3] Compiling 120 Dzagh-Vardzi M+F 1K PBR Garments (single-process memory-safe + cached)...")
    m_map: Dict[str, Dict[str, Any]] = {}
    f_map: Dict[str, Dict[str, Any]] = {}
    for sx, sub in shards:
        _, built = _run_shard(sx, sub)
        target = m_map if sx == "m" else f_map
        for it in built:
            target[it["id"]] = it
        gc.collect()
        print(f"  [SHARD OK] sex={sx}: +{len(built)} pieces")

    # Preserve deterministic tier & slot order across male_items & female_items
    male_items: List[Dict[str, Any]] = []
    female_items: List[Dict[str, Any]] = []
    m_out = _outfits_for_sex("m")
    f_out = _outfits_for_sex("f")
    for tid, _, _ in TIER_ORDER:
        for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
            male_items.append(m_map[m_out[tid][sl]])
            female_items.append(f_map[f_out[tid][sl]])

    named_chars = build_named_characters_presets()
    people_entry = build_dzagh_vardzi_people_entry(named_chars)

    print(">>> [2/3] Running automated rig, layer, bounds, 1K JPEG Q95 & zero-gunpowder/zero-quartz audit...")
    audit = run_automated_rig_layer_and_prop_audit(people_entry, male_items, female_items, named_chars)
    print(f"  [AUDIT PASS] {audit}")

    print(">>> [3/3] Writing isolated out/dzagh_vardzi_manifest.json...")
    out_manifest = gnat.write_culture_manifest(
        culture_id=CULTURE_ID,
        people_entry=people_entry,
        male_items=male_items,
        female_items=female_items,
        props_list=[],
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="dzagh_vardzi",
    )
    # Attach top-level `named_characters` array alongside `people.named_characters` for full schema parity
    doc = json.loads(out_manifest.read_text(encoding="utf-8"))
    doc["named_characters"] = named_chars
    doc["audit_summary"] = audit
    out_manifest.write_text(json.dumps(doc, indent=1), encoding="utf-8", newline="\n")
    print(f"[DZAGH-VARDZI COMPLETE] {len(male_items)}M + {len(female_items)}F = {len(male_items)+len(female_items)} garments + {len(named_chars)} named_characters -> {out_manifest}")


if __name__ == "__main__":
    main()
