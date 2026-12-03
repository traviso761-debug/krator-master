#!/usr/bin/env python3
"""100% Godot-Native Throne Kipuka (6 Tiers), Zeijani Heroes (+2 Tiers) & Andarū Bespoke Heroes (2 Tiers)
1K PBR Wardrobe Builder (`throne_kipuka_heroes_native.py`).

Compiles 10 symmetric M+F tiers (`10 x 6 slots x 2 bodies = 120` 1K PBR + `UV2`-beveled `.glb`s):
  1. `throne_kipuka` (`6` Net-New Tiers = `72` `.glb`s, prefix `tk_`, **0% main-cone ferrous iron!**):
       - `tk_vaipou_dugout_fisher` (`0.300000`)
       - `tk_gold_pan_washer`      (`0.260000`, holding `tk_windward_gold_batea_pan`)
       - `tk_fumarole_ranj_tapper` (`0.260000`, holding `tk_ranj_resin_spile_knife`)
       - `tk_geyser_sinter_shaman` (`0.180000`, holding `Sip_ThroneSpicedRanjGourd`)
       - `hero_vaipou_kipuka_elder`(`0.0`, High River-Speaker of Vai Pou)
       - `pc_throne_ranj_runner`   (`0.0`, Playable Kipuka Spice-Runner)
  2. `zeijani` (`+2` Net-New Hero/PC Tiers = `24` `.glb`s, prefix `zej2_`, **STRICT 0% FERROUS IRON!**):
       - `hero_dhelv_lamp_mother_archon` (`0.0`, Sovereign High Speaker of Dhelv's Kailasa Council, holding `zj_bronze_skylight_mirror`)
       - `pc_zeijani_tube_warden`        (`0.0`, Playable Lava-Tube & Skylight Ranger, holding `zj_co2_canary_wicker_cage`)
  3. `andaru` (`2` Rebuilt Bespoke Hero/PC Tiers = `24` `.glb`s, prefix `and2_`):
       - `hero_throne_plume_archon` (`0.0`, ringed-gas-giant staghorn-crest archon helm, blue-ink 25-wedge pale hide & gilded chitin mantle, holding `and_blue_ink_hide_scroll`)
       - `pc_staghorn_outrider`     (`0.0`, sulfur-goggled chitin-visored outrider hood, beetle-carapace harness & riding chaps, holding `and_brimstone_gag_cake_pot` + ash-nomad weapon/shield)

STRICT ISOLATION:
  - Writes ONLY `godot/data/characters/pieces/{mpfb_male,mpfb_female}/{tk_,zej2_,and2_}*.glb` (+ `.gshapes.bin`)
    and stages ready-to-merge dictionaries into `godot/tools/godot_native_garments/_stage_r2_peoples.json`.
  - ZERO Meshy API calls, ZERO headless Godot runs, ZERO touches to `godot_native_peoples.json`, `props.json`,
    or `core/charactermodels/`.
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from concurrent.futures import ProcessPoolExecutor
import copy
from decimal import Decimal
import json
import math
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
GODOT_TOOLS_DIR = HERE.parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
PATTERNS_ROOT = REPO_ROOT / "core" / "materials" / "patterns"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
STAGE_R2_PATH = HERE / "_stage_r2_peoples.json"

for _p in (str(HERE), str(GODOT_TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
from garments import core  # noqa: E402
from garments import paint as paint_mod  # noqa: E402
from garments.core import Part, J, FRONT, set_body, spine_at, first_hit  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.limbs import full_gloves  # noqa: E402
from garments.types.footwear import boots, sandal  # noqa: E402
from garments.types.headgear import crown_band, brim, crest  # noqa: E402
from garments.types.accoutrements import rosette  # noqa: E402

from islanders_full_native import (  # noqa: E402
    BACK_DIR,
    build_foundry_bib_plaque,
    build_flush_sweatband,
    build_outside_in_face_grid,
    compile_v2_piece,
    discover_prop_hands,
    islander_pbr_scope,
    lin_c,
    normalize_outfit_holds,
    sym_head_basis,
    update_stage_r2_json,
    verify_compiled_batch,
)

FORBIDDEN_FERROUS = {
    "metal.iron",
    "metal.steel",
    "metal.steel.hammered",
    "metal.steel.brushed",
    "armor.republic.cuirass_steel",
    "armor.lamellar.iron",
    "armor.uruk.slab_iron",
    "armor.salvage.tread_plate",
}


# ===========================================================================================================
# 1. PALETTES & ON-DISK PATTERN BINDINGS (`throne_kipuka`, `zeijani`, `andaru`)
# ===========================================================================================================
TK_HERO_PALETTE: Dict[str, str] = {
    # Throne Kipuka & Vai Pou Clans (0% Iron: Oiled Pandan, Ranj Bark-Fiber, Silica Sinter, River-Gold & Bronze)
    "tk_pandan_oil":      "#756a42",  # Oiled cloud-rain pandan cape & hat
    "tk_pandan_light":    "#c4b07e",  # Sun-cured Vai Pou pandanus fiber
    "tk_ranj_amber":      "#b84a22",  # Fumarole-cured wild Ranj resin amber-crimson
    "tk_ranj_crimson":    "#8c221b",  # Deep Dragon's-blood / Ranj sap stain
    "tk_ranj_bark":       "#6e452c",  # Beaten Ranj & lehua inner barkcloth
    "tk_sinter_white":    "#edeae2",  # Great-Geyser white silica sinter beadwork
    "tk_sulfur_scarf":    "#d8a832",  # Dampened turmeric-alkali sulfur-filter cloth
    "tk_river_gold":      "#ebb634",  # Hammered Vai Pou placer river-gold
    "tk_kipuka_bronze":   "#be863e",  # Non-ferrous Kipuka tin-bronze
    "tk_obsidian":        "#191b20",  # Mirror-black knapped Throne obsidian
    "tk_cloud_moss":      "#2e593b",  # Cloud-forest emerald plumage & moss dye
    "tk_maleo_rose":      "#c44638",  # Geothermal maleo-bird & lehua blossom crest
    "tk_thunderegg":      "#7a4ba8",  # Split agate star-thunderegg charm
    # Zeijani Kailasa Archon & Tube-Warden (STRICT 0% FERROUS IRON!)
    "zj_silbaru_silver":  "#dce2ea",  # Cupelled Ṣilbaru silver bullion
    "zj_electrum_gold":   "#deb044",  # Alluvial electrum-gold 25-wedge brocade
    "zj_cast_copper":     "#c86d3b",  # Cast Dhelv native copper
    "zj_work_bronze":     "#c88e46",  # Work-hardened tunnel bronze scale
    "zj_alecap_royal":    "#622e73",  # Royal alecap Tyrian-fungal velvet purple
    "zj_tuff_cream":      "#e6ddd0",  # Hewn Dhelv cream tuff bead & pale cave-hide
    "zj_tuff_rose":       "#c99d94",  # Zey'danin rose ignimbrite tuff
    "zj_mat_olive":       "#58523e",  # Damp-proofed subterranean mat-leather
    "zj_lamp_cyan":       "#72f0c0",  # Bioluminescent Lamp-Mother cyan glow-fungus (`etex`)
    # Andarū Plume-Archon & Staghorn Outrider
    "and_pale_hide":      "#dfd6c7",  # Bleached pale grazer parchment-hide for blue-ink wedges
    "and_blue_ink":       "#1e467a",  # Sacred 25-wedge cobalt-indigo hide ink
    "and_irid_chitin":    "#2b3d38",  # Iridescent dark scarab/staghorn beetle carapace
    "and_carapace_umber": "#473423",  # Articulated crawler carapace umber
    "and_gilded_scute":   "#dfb03a",  # Gilded chitin-scute & electrum rim
    "and_ash_buckskin":   "#8e7659",  # Smoked ash-dune riding buckskin
    "and_soot_cloth":     "#1e1b19",  # Soot-black breather & ash-gaiter lining
    "and_fume_amber":     "#ffb829",  # Glowing fumarole-amber pectoral & sulfur lens (`etex`)
}

TK_HERO_PATTERNS: Dict[str, str] = {
    "tk_p_tapa":          "islander/tapa",
    "tk_p_weave":         "islander/weave",
    "tk_p_mat_diamond":   "islander/mat-diamond",
    "tk_p_basket":        "common/basket-coil",
    "tk_p_bead":          "common/trim-bead-fringe",
    "tk_p_feather":       "common/trim-feather-fringe",
    "zj_p_alecap":        "zeijani/alecap-labyrinth-velvet",
    "zj_p_kiva":          "zeijani/kiva-mural",
    "zj_p_tablita":       "zeijani/tablita-spirit-painted",
    "zj_p_labyrinth":     "zeijani/labyrinth-relief",
    "zj_p_textile":       "zeijani/textile",
    "and_p_brimstone":    "andaru/brimstone-plume-weave",
    "and_p_tachylite":    "andaru/obsidian-tachylite-scale",
    "and_p_nazca_blue":   "ashnomad/nazca-panel.blue",
    "and_p_fret":         "ashnomad/fret-band",
    "and_p_fret_blue":    "ashnomad/fret-band.blue",
}


def verify_tk_hero_patterns() -> Dict[str, str]:
    out: Dict[str, str] = {}
    for k, rel in TK_HERO_PATTERNS.items():
        ap = lib.lfs_real(PATTERNS_ROOT / rel / "albedo.jpg") or lib.lfs_real(PATTERNS_ROOT / rel / "albedo.png")
        if ap is None:
            raise FileNotFoundError(f"Missing required pattern sheet '{k}': {PATTERNS_ROOT / rel}")
        out[k] = rel
    return out


VERIFIED_TK_PATTERNS = verify_tk_hero_patterns()
gnat.register_palette(TK_HERO_PALETTE)


# ===========================================================================================================
# 2. CUSTOM 1K PBR MIXED-MATERIAL & EMISSIVE SYNTHESIZERS
# ===========================================================================================================
def make_kipuka_ranj_pbr_fn(rel_pattern: str, tint_hex: str = "#b84a22", tint_mix: float = 0.28, gold_trim: bool = False, oiled: bool = False) -> Callable[[int, int], Dict[str, Any]]:
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_c = max(sh_h, 8)
        pat = lib.lfs_load_pattern_pbr(rel_pattern, size=512)
        assert pat is not None
        alb = gnat._tile_sample_2d(pat["albedo_lin"], H_c, W, 3.0, 2.0).astype(np.float32)
        nrm = gnat._tile_sample_2d(pat["normal_xyz"], H_c, W, 3.0, 2.0).astype(np.float32)
        rgh = gnat._tile_sample_2d(pat["roughness"], H_c, W, 3.0, 2.0).astype(np.float32)
        if tint_mix > 0.01:
            tc = lin_c(tint_hex)
            lum = np.maximum(alb.mean(axis=-1, keepdims=True), 0.04)
            rel_l = np.clip(lum / max(float(lum.mean()), 0.06), 0.42, 1.60)
            alb = np.clip((1.0 - tint_mix) * alb + tint_mix * (tc[None, None, :] * rel_l), 0.0, 1.0)
        met = np.zeros((H_c, W), dtype=np.float32)
        rgh = np.clip(rgh * (0.66 if oiled else 0.95), 0.34 if oiled else 0.58, 0.88).astype(np.float32)
        if gold_trim:
            bh = max(4, int(H_c * 0.08))
            g_lin = lin_c("#ebb634")
            alb[-bh:] = g_lin
            met[-bh:] = 0.92
            rgh[-bh:] = 0.22
        return {"albedo_lin": alb, "normal_xyz": nrm, "roughness": rgh, "metallic": met, "ao": np.ones((H_c, W), np.float32)}
    return _fn


def make_zeijani_wedge_brocade_pbr_fn(rel_pattern: str = "zeijani/alecap-labyrinth-velvet") -> Callable[[int, int], Dict[str, Any]]:
    """Royal `alecap`-purple fungal velvet inlaid with non-ferrous electrum-gold 25-wedge cuneiform borders (`0%` iron!)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_c = max(sh_h, 8)
        pat = lib.lfs_load_pattern_pbr(rel_pattern, size=512)
        assert pat is not None
        alb = gnat._tile_sample_2d(pat["albedo_lin"], H_c, W, 3.0, 2.2).astype(np.float32)
        nrm = gnat._tile_sample_2d(pat["normal_xyz"], H_c, W, 3.0, 2.2).astype(np.float32)
        rgh = np.clip(gnat._tile_sample_2d(pat["roughness"], H_c, W, 3.0, 2.2).astype(np.float32), 0.58, 0.86)
        met = np.zeros((H_c, W), dtype=np.float32)

        # Draw crisp electrum-gold 25-wedge cuneiform border frieze along bottom & collar bands
        im_srgb = Image.fromarray(np.rint(np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2) * 255.0).astype(np.uint8), "RGB")
        hm = Image.new("L", (W, H_c), 128)
        dr = ImageDraw.Draw(im_srgb)
        hd = ImageDraw.Draw(hm)
        band_y0 = int(H_c * 0.78)
        band_y1 = int(H_c * 0.95)
        dr.rectangle([0, band_y0, W, band_y0 + max(2, H_c // 110)], fill=(222, 176, 68))
        dr.rectangle([0, band_y1, W, band_y1 + max(2, H_c // 110)], fill=(222, 176, 68))
        hd.rectangle([0, band_y0, W, band_y0 + max(2, H_c // 110)], fill=235)
        hd.rectangle([0, band_y1, W, band_y1 + max(2, H_c // 110)], fill=235)
        ym = (band_y0 + band_y1) // 2
        n_w = 18
        for wi in range(n_w):
            x0 = int(W * (wi + 0.18) / n_w)
            x1 = int(W * (wi + 0.78) / n_w)
            hw_y = max(3, (band_y1 - band_y0) // 3)
            dr.polygon([(x0, ym - hw_y), (x0 + max(4, (x1 - x0) // 3), ym), (x0, ym + hw_y)], fill=(222, 176, 68))
            dr.line([(x0 + 2, ym), (x1, ym)], fill=(222, 176, 68), width=max(2, H_c // 120))
            hd.polygon([(x0, ym - hw_y), (x0 + max(4, (x1 - x0) // 3), ym), (x0, ym + hw_y)], fill=240)
            hd.line([(x0 + 2, ym), (x1, ym)], fill=235, width=max(2, H_c // 120))

        alb_out = np.power(np.asarray(im_srgb, dtype=np.float32) / 255.0, 2.2).astype(np.float32)
        h_arr = np.asarray(hm, dtype=np.float32) / 255.0
        gold_m = h_arr > 0.80
        met = np.where(gold_m, 0.90, 0.0).astype(np.float32)
        rgh = np.where(gold_m, 0.24, rgh).astype(np.float32)
        return {
            "albedo_lin": alb_out, "normal_xyz": nrm, "roughness": rgh, "metallic": met,
            "ao": np.ones((H_c, W), np.float32), "height": h_arr, "normal_strength": 2.6,
        }
    return _fn


def make_andaru_blueink_hide_pbr_fn() -> Callable[[int, int], Dict[str, Any]]:
    """Andarū Sovereign Pale Parchment-Hide painted with Blue-Ink 25-Wedge Cuneiform Columns & Gilded Chitin Scute Rims."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_c = max(sh_h, 8)
        pat = lib.lfs_load_pattern_pbr("ashnomad/nazca-panel.blue", size=512)
        assert pat is not None
        nrm = gnat._tile_sample_2d(pat["normal_xyz"], H_c, W, 2.5, 2.0).astype(np.float32)
        pat_alb = gnat._tile_sample_2d(pat["albedo_lin"], H_c, W, 2.5, 2.0).astype(np.float32)

        hide_c = lin_c("#dfd6c7")
        alb = np.clip(0.76 * hide_c[None, None, :] + 0.24 * pat_alb, 0.0, 1.0)
        im_srgb = Image.fromarray(np.rint(np.power(alb, 1.0 / 2.2) * 255.0).astype(np.uint8), "RGB")
        hm = Image.new("L", (W, H_c), 128)
        dr = ImageDraw.Draw(im_srgb)
        hd = ImageDraw.Draw(hm)

        # Gilded chitin-scute hem border
        gh = max(5, int(H_c * 0.10))
        dr.rectangle([0, H_c - gh, W, H_c], fill=(223, 176, 58))
        hd.rectangle([0, H_c - gh, W, H_c], fill=238)

        # Cobalt blue-ink 25-wedge cuneiform script rows across pale hide
        for row_f in (0.24, 0.44, 0.64):
            yc = int(H_c * row_f)
            dr.line([(0, yc - max(4, H_c // 42)), (W, yc - max(4, H_c // 42))], fill=(30, 70, 122), width=max(1, H_c // 180))
            n_w = 20
            for wi in range(n_w):
                x0 = int(W * (wi + 0.15) / n_w)
                x1 = int(W * (wi + 0.75) / n_w)
                wy = max(3, H_c // 46)
                dr.polygon([(x0, yc - wy), (x0 + max(4, (x1 - x0) // 3), yc), (x0, yc + wy)], fill=(26, 64, 118))
                dr.line([(x0 + 2, yc), (x1, yc)], fill=(26, 64, 118), width=max(2, H_c // 140))
                hd.line([(x0, yc), (x1, yc)], fill=104, width=max(2, H_c // 140))

        alb_out = np.power(np.asarray(im_srgb, dtype=np.float32) / 255.0, 2.2).astype(np.float32)
        h_arr = np.asarray(hm, dtype=np.float32) / 255.0
        gilded = h_arr > 0.84
        met = np.where(gilded, 0.90, 0.0).astype(np.float32)
        rgh = np.where(gilded, 0.24, 0.66).astype(np.float32)
        return {
            "albedo_lin": alb_out, "normal_xyz": nrm, "roughness": rgh, "metallic": met,
            "ao": np.ones((H_c, W), np.float32), "height": h_arr, "normal_strength": 2.4,
        }
    return _fn


def make_biolum_emissive_pbr_fn(base_hex: str, glow_hex: str) -> Callable[[int, int], Dict[str, Any]]:
    cb = lin_c(base_hex)
    cg = lin_c(glow_hex)

    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        H_c = max(sh_h, 8)
        v = np.linspace(0.0, 1.0, H_c, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        vein = 0.5 + 0.5 * np.sin(u * 32.0 + 2.0 * np.cos(v * 16.0)) * np.cos(v * 24.0)
        alb = cb[None, None, :] * (0.70 + 0.30 * vein[..., None])
        em = cg[None, None, :] * (1.60 + 0.90 * vein[..., None])
        return {
            "albedo_lin": np.clip(alb, 0.0, 1.0).astype(np.float32),
            "roughness": np.full((H_c, W), 0.18, dtype=np.float32),
            "metallic": np.zeros((H_c, W), dtype=np.float32),
            "ao": np.ones((H_c, W), dtype=np.float32),
            "height": vein.astype(np.float32),
            "normal_strength": 2.2,
            "emissive_lin": em.astype(np.float32),
        }
    return _fn


# ===========================================================================================================
# 3. BESPOKE HEAD, TORSO & DORSAL SILHOUETTE BUILDERS FOR THRONE KIPUKA, ZEIJANI & ANDARU HEROES
# ===========================================================================================================
def build_throne_hero_head(culture: str, gid: str, label: str, spec: Dict[str, Any]) -> Dict[str, Any]:
    style = spec["head_style"]
    p_main = spec["p_head_main"]
    p_trim = spec["p_head_trim"]
    p_acc = spec.get("p_badge", p_trim)
    a_s, _, up_u, fwd, rgt, h_ab, f_nose, f_eyes, f_brow, _, _ = sym_head_basis()
    bf = max(float(f_brow), float(f_eyes) + 0.095, 0.635)

    if style == "placer_headband":
        pts = build_flush_sweatband(gid, p_main, badge_paint=p_acc)
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=False, covers_face=False)

    if style == "sulfur_scarf_band":
        pts = build_flush_sweatband(gid, p_main, badge_paint=p_acc)
        Q_v, hc = build_outside_in_face_grid(float(f_nose) + 0.035, -0.09, az_max=0.44 * math.pi, rows=10, cols=23, clearance=0.0195)
        scarf = pf.solidify_plate_grid(f"{gid}_sulfur_scarf", Q_v, p_trim, ref_origin=hc, thick=0.0036, rim_lip=0.0014, rigid_joint="Head", no_conform=True)
        scarf.paint = p_trim
        pts.append(scarf)
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=False, covers_face=True)

    if style == "pandan_rain_hat":
        bowl = pf.forged_skull_bowl(f"{gid}_cap", p_main, f_brow=bf, f_low=-0.10, ease=0.0175, rows=14, n=38, medial_comb=0.001)
        bowl.paint = p_main
        z_zen = float(bowl.P[:, :, 2].max())
        y_zen = float(bowl.P[-1, :, 1].mean())
        z_rim = float(a_s[2]) + (bf + 0.024) * h_ab
        r_hat = 0.255
        R_k, C_k = 7, 38
        angs_k = np.linspace(0.0, 2.0 * math.pi, C_k, endpoint=False)
        Q_k = np.zeros((R_k, C_k, 3), dtype=np.float64)
        for ri in range(R_k):
            vf = ri / float(R_k - 1)
            rad_k = 0.006 + r_hat * (vf ** 0.90)
            pz_k = (z_zen + 0.012) * (1.0 - vf) + z_rim * vf
            for cj, an in enumerate(angs_k):
                Q_k[ri, cj] = [math.cos(an) * rad_k, y_zen + math.sin(an) * rad_k * 1.03, pz_k]
        cone = pf.solidify_plate_grid(f"{gid}_rain_cone", Q_k, p_trim, ref_origin=a_s, thick=0.0044, rim_lip=0.0018, rigid_joint="Head", no_conform=True)
        cone.paint = p_trim
        return compile_v2_piece(culture, gid, label, "head", [bowl, cone], covers_hair=True, covers_face=False)

    if style == "sinter_maleo_crown":
        bowl = pf.forged_skull_bowl(f"{gid}_cap", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=15, n=40, medial_comb=0.001)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_sinter_band", p_trim, bf - 0.01, bf + 0.090, ease=0.0225, flare=0.007, rows=5, n=42)
        pts = [bowl, cb]
        for ang in (-0.36, -0.18, 0.0, 0.18, 0.36):
            d_p = fwd * math.cos(ang) + rgt * math.sin(ang)
            p0, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.055) * h_ab) + d_p * 0.135, sink=0.003)
            h_pl = 0.088 - 0.05 * abs(ang)
            p1 = p0 + up_u * h_pl + d_p * 0.014
            pl = lib.capped_tube(f"{gid}_maleo_plume_{ang:+.2f}", [p0, 0.5 * (p0 + p1), p1], 0.011, 0.004, p_acc if abs(ang) > 0.1 else p_trim, n=8, rigid_joint="Head")
            pl.no_conform = True
            pts.append(pl)
        p_ctr, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.03) * h_ab) + fwd * 0.145, sink=0.002)
        ag = rosette(f"{gid}_thunderegg", p_ctr + fwd * 0.004, fwd, rgt, radius=0.020, paint=P("tk_thunderegg", 0.02, fabric="stone.ammolite.opalshell"), n=14, thick=0.008, rigid_joint="Head")
        ag.no_conform = True
        pts.append(ag)
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    if style == "river_gold_circlet":
        # Vai Pou Elder: open hammered placer river-gold crescent circlet (`covers_hair=False, covers_face=False`)
        pts = build_flush_sweatband(gid, p_main, badge_paint=p_acc)
        # Hammered river-gold crescent horns rising cleanly from the front circlet
        p_front = pts[0].P[2, pts[0].P.shape[1] // 2].copy()
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            p0 = p_front + rgt * (sgn * 0.022)
            p1 = p0 + rgt * (sgn * 0.036) + up_u * 0.032 + fwd * 0.006
            p2 = p0 + rgt * (sgn * 0.020) + up_u * 0.058 + fwd * 0.004
            cr = lib.capped_tube(f"{gid}_gold_cresc_{tg}", [p0, p1, p2], 0.0075, 0.0032, p_main, n=8, rigid_joint="Head")
            cr.no_conform = True
            pts.append(cr)
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=False, covers_face=False)

    if style == "ranj_runner_cowl":
        bowl = pf.forged_skull_bowl(f"{gid}_cowl", p_main, f_brow=bf, f_low=-0.11, ease=0.0195, rows=15, n=40, medial_comb=0.002)
        bowl.paint = p_main
        brm = brim(f"{gid}_hood_brim", bf + 0.01, 0.048, p_trim, ease=0.0195, droop=0.012)
        pts = [bowl, brm]
        # Bronze-rimmed obsidian glare-goggles resting on brow (`covers_face=False`)
        p_obs = P("tk_obsidian", 0.02, fabric="stone.obsidian.pancake_flaked")
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            d_g = fwd * 0.94 + rgt * (sgn * 0.28)
            d_g /= np.linalg.norm(d_g)
            pg, _ = lib.anchor_on_part(bowl, a_s + up_u * ((bf + 0.045) * h_ab) + d_g * 0.14, sink=0.002)
            sg = np.cross(up_u, d_g)
            sg /= max(float(np.linalg.norm(sg)), 1e-9)
            rm = rosette(f"{gid}_gog_rim_{tg}", pg + d_g * 0.003, d_g, sg, radius=0.016, paint=p_acc, n=12, thick=0.007, rigid_joint="Head")
            ln = rosette(f"{gid}_gog_obs_{tg}", pg + d_g * 0.006, d_g, sg, radius=0.011, paint=p_obs, n=12, thick=0.004, rigid_joint="Head")
            rm.no_conform = ln.no_conform = True
            pts.extend([rm, ln])
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    if style == "zeijani_lamp_halo":
        # Stepped-arch Ṣilbaru silver & glowing cyan-emerald lamp-glass halo crown (`etex`!)
        bowl = pf.forged_skull_bowl(f"{gid}_mitre", p_main, f_brow=bf, f_low=-0.10, ease=0.0185, rows=15, n=40, medial_comb=0.002)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_silbaru_diadem", p_trim, bf - 0.01, bf + 0.095, ease=0.0225, flare=0.007, rows=5, n=42)
        pts = [bowl, cb]
        # Pueblo-Cappadocian 4-stepped Ṣilbaru silver arch framing a glowing cyan Lamp-Mother glass orb
        step_offsets = [(-0.075, 0.038), (-0.045, 0.068), (0.0, 0.096), (0.045, 0.068), (0.075, 0.038)]
        arch_pts = []
        for xo, zo in step_offsets:
            pb, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.05) * h_ab) + fwd * 0.06 + rgt * xo, sink=0.003)
            arch_pts.append(pb + up_u * zo)
        arch = lib.capped_tube(f"{gid}_stepped_arch", arch_pts, 0.011, 0.011, p_trim, n=10, rigid_joint="Head")
        arch.no_conform = True
        pts.append(arch)

        p_orb_base, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.065) * h_ab) + fwd * 0.115, sink=0.002)
        orb = rosette(f"{gid}_lamp_orb", p_orb_base + up_u * 0.024 + fwd * 0.004, fwd, rgt, radius=0.024, paint=P("zj_lamp_cyan", 0.01, fabric="glass.moonglass.leaded"), n=16, thick=0.010, rigid_joint="Head")
        orb.no_conform = True
        orb.custom_pbr_fn = make_biolum_emissive_pbr_fn("#5be6ba", "#72f0c0")
        pts.append(orb)
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    if style == "zeijani_tube_helm":
        # Copper-rimmed obsidian-lens cave helm w/ side-mounted glowing cyan glow-fungus vial (`etex`, `0%` iron!)
        bowl = pf.forged_skull_bowl(f"{gid}_cave_helm", p_main, f_brow=bf, f_low=-0.11, ease=0.0195, rows=15, n=40, medial_comb=0.003)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_copper_rim", p_trim, bf - 0.01, bf + 0.085, ease=0.0225, flare=0.005, rows=5, n=40)
        pts = [bowl, cb]
        p_obs = P("tk_obsidian", 0.02, fabric="stone.obsidian.pancake_flaked")
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            d_g = fwd * 0.94 + rgt * (sgn * 0.28)
            d_g /= np.linalg.norm(d_g)
            pg, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.03) * h_ab) + d_g * 0.14, sink=0.002)
            sg = np.cross(up_u, d_g)
            sg /= max(float(np.linalg.norm(sg)), 1e-9)
            rm = rosette(f"{gid}_cop_rim_{tg}", pg + d_g * 0.003, d_g, sg, radius=0.017, paint=p_trim, n=12, thick=0.008, rigid_joint="Head")
            ln = rosette(f"{gid}_obs_lns_{tg}", pg + d_g * 0.006, d_g, sg, radius=0.012, paint=p_obs, n=12, thick=0.005, rigid_joint="Head")
            rm.no_conform = ln.no_conform = True
            pts.extend([rm, ln])
        # Right-temple glowing bioluminescent fungus vial
        pv0, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.02) * h_ab) + rgt * 0.11 + fwd * 0.02, sink=0.003)
        vial = lib.capped_tube(f"{gid}_glow_vial", [pv0 - up_u * 0.018, pv0 + up_u * 0.038], 0.011, 0.010, P("zj_lamp_cyan", 0.01, fabric="glass.moonglass.leaded"), n=10, rigid_joint="Head")
        vial.no_conform = True
        vial.custom_pbr_fn = make_biolum_emissive_pbr_fn("#5be6ba", "#72f0c0")
        pts.append(vial)
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    if style == "andaru_archon_staghorn_helm":
        # Bespoke ringed-gas-giant halo & iridescent staghorn-beetle mandible-crest archon helm!
        bowl = pf.forged_skull_bowl(f"{gid}_casque", p_main, f_brow=bf, f_low=-0.12, ease=0.020, rows=16, n=42, medial_comb=0.004)
        bowl.paint = p_main
        cb = crown_band(f"{gid}_electrum_brow", p_trim, bf - 0.01, bf + 0.095, ease=0.023, flare=0.007, rows=5, n=42)
        pts = [bowl, cb]
        # Twin towering branched iridescent staghorn-beetle mandible crests
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            p0, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.055) * h_ab) + rgt * (sgn * 0.052) + fwd * 0.055, sink=0.004)
            p1 = p0 + rgt * (sgn * 0.048) + up_u * 0.068 + fwd * 0.020
            p2 = p0 + rgt * (sgn * 0.022) + up_u * 0.145 + fwd * 0.012
            st = lib.capped_tube(f"{gid}_staghorn_{tg}", [p0, p1, p2], 0.018, 0.005, p_main, n=10, rigid_joint="Head")
            tine = lib.capped_tube(f"{gid}_tine_{tg}", [p1, p1 - rgt * (sgn * 0.024) + up_u * 0.032], 0.009, 0.004, p_trim, n=8, rigid_joint="Head")
            st.no_conform = tine.no_conform = True
            pts.extend([st, tine])
        # Central ringed-gas-giant sovereign emblem between the staghorns
        pg_c, _ = lib.anchor_on_part(cb, a_s + up_u * ((bf + 0.055) * h_ab) + fwd * 0.135, sink=0.002)
        orb_c = pg_c + up_u * 0.045 + fwd * 0.006
        giant_orb = rosette(f"{gid}_gas_giant_orb", orb_c, fwd, rgt, radius=0.022, paint=P("and_blue_ink", 0.02, fabric="stone.ammolite.opalshell"), n=16, thick=0.010, rigid_joint="Head")
        ring_bar = lib.capped_tube(f"{gid}_planet_ring", [orb_c - rgt * 0.048 - up_u * 0.008, orb_c, orb_c + rgt * 0.048 + up_u * 0.008], 0.0050, 0.0050, p_trim, n=8, rigid_joint="Head")
        giant_orb.no_conform = ring_bar.no_conform = True
        pts.extend([giant_orb, ring_bar])
        return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)

    # Default (`andaru_outrider_visor_hood`): sulfur-goggled articulated chitin-visored outrider hood!
    bowl = pf.forged_skull_bowl(f"{gid}_hood", p_main, f_brow=bf, f_low=-0.12, ease=0.020, rows=15, n=40, medial_comb=0.002)
    bowl.paint = p_main
    Q_v, hc = build_outside_in_face_grid(bf + 0.13, bf + 0.005, az_max=0.38 * math.pi, rows=6, cols=19, clearance=0.0235)
    visor = pf.solidify_plate_grid(f"{gid}_chitin_visor", Q_v, p_trim, ref_origin=hc, thick=0.0044, rim_lip=0.0016, rigid_joint="Head", no_conform=True)
    visor.paint = p_trim
    pts = [bowl, visor]
    p_sulf = P("and_fume_amber", 0.02, fabric="glass.moonglass.leaded")
    for sgn, tg in ((-1.0, "L"), (1.0, "R")):
        d_g = fwd * 0.94 + rgt * (sgn * 0.28)
        d_g /= np.linalg.norm(d_g)
        pg, _ = lib.anchor_on_part(visor, a_s + up_u * ((bf + 0.04) * h_ab) + d_g * 0.15, sink=0.002)
        sg = np.cross(up_u, d_g)
        sg /= max(float(np.linalg.norm(sg)), 1e-9)
        rm = rosette(f"{gid}_sulf_rim_{tg}", pg + d_g * 0.003, d_g, sg, radius=0.017, paint=p_acc, n=12, thick=0.007, rigid_joint="Head")
        ln = rosette(f"{gid}_sulf_lns_{tg}", pg + d_g * 0.006, d_g, sg, radius=0.012, paint=p_sulf, n=12, thick=0.004, rigid_joint="Head")
        rm.no_conform = ln.no_conform = True
        pts.extend([rm, ln])
        # Short swept staghorn brow-prongs
        p0, _ = lib.anchor_on_part(visor, a_s + up_u * ((bf + 0.08) * h_ab) + rgt * (sgn * 0.058) + fwd * 0.08, sink=0.003)
        pr = lib.capped_tube(f"{gid}_brow_prong_{tg}", [p0, p0 + up_u * 0.048 + fwd * 0.018 + rgt * (sgn * 0.016)], 0.010, 0.0035, p_trim, n=8, rigid_joint="Head")
        pr.no_conform = True
        pts.append(pr)
    return compile_v2_piece(culture, gid, label, "head", pts, covers_hair=True, covers_face=False)


def build_throne_dorsal_rig(gid: str, torso_ent: Dict[str, Any], pad_paint: Any, body_paint: Any, accent_paint: Any, style: str) -> List[Part]:
    pad, oc = lib.dorsal_pack_pad(gid, torso_ent, pad_paint, w_pad=0.175, h_pad=0.205, z_center=core.CHEST + 0.012)
    parts: List[Part] = [pad]

    if style == "sluice_riffle":
        # Wooden gold-panning sluice box + bronze sample jars
        R_b, C_b = 8, 20
        angs = np.linspace(0.0, 2.0 * math.pi, C_b, endpoint=False)
        Q = np.zeros((R_b, C_b, 3), dtype=np.float64)
        for ri in range(R_b):
            vf = ri / float(R_b - 1)
            pz = float(oc[2]) + 0.125 - 0.250 * vf
            cap_s = 0.05 if ri in (0, R_b - 1) else (0.94 if ri in (1, R_b - 2) else 1.0)
            for cj, an in enumerate(angs):
                ca, sa = math.cos(an), math.sin(an)
                rx = math.copysign(abs(ca) ** 0.50, ca) * 0.095 * cap_s
                ry = (0.5 + 0.5 * math.copysign(abs(sa) ** 0.50, sa)) * 0.036 * cap_s
                Q[ri, cj] = [float(oc[0]) + rx, float(oc[1]) - 0.004 + ry, pz]
        box = Part(f"{gid}_sluice", Q, True, ["body"] * R_b, body_paint, rigid_joint="Spine2", role="drape")
        box.no_conform = True
        parts.append(box)
        for xo, tg in ((-0.048, "L"), (0.048, "R")):
            jr = lib.capped_tube(f"{gid}_gold_jar_{tg}", [oc + np.array([xo, 0.038, -0.065]), oc + np.array([xo, 0.040, 0.065])], 0.020, 0.016, accent_paint, n=10, rigid_joint="Spine2")
            jr.no_conform = True
            parts.append(jr)

    elif style == "ranj_rack":
        # Curing rack of crimson Ranj resin cakes & tapped sap gourds
        for sgn, tg in ((-1.0, "L"), (1.0, "R")):
            post = lib.capped_tube(f"{gid}_rack_post_{tg}", [oc + np.array([sgn * 0.072, 0.022, -0.115]), oc + np.array([sgn * 0.072, 0.028, 0.120])], 0.012, 0.011, body_paint, n=8, rigid_joint="Spine2")
            post.no_conform = True
            parts.append(post)
        for zo, tg in ((-0.055, "lo"), (0.045, "hi")):
            bar = lib.capped_tube(f"{gid}_rack_bar_{tg}", [oc + np.array([-0.080, 0.026, zo]), oc + np.array([0.080, 0.026, zo])], 0.011, 0.011, body_paint, n=8, rigid_joint="Spine2")
            cake = rosette(f"{gid}_ranj_cake_{tg}", oc + np.array([0.0, 0.038, zo]), BACK_DIR, np.array([1.0, 0.0, 0.0]), radius=0.042, paint=accent_paint, n=14, thick=0.016, rigid_joint="Spine2")
            bar.no_conform = cake.no_conform = True
            parts.extend([bar, cake])

    elif style == "tube_beacon_coil":
        # Coiled skylight climbing rope + copper pitons + bioluminescent cyan glow-fungus beacon (`etex`!)
        coil_pts = [oc + np.array([0.082 * math.sin(th), 0.026, 0.082 * math.cos(th)], dtype=np.float64) for th in np.linspace(0.0, 2.0 * math.pi, 19)]
        coil = lib.capped_tube(f"{gid}_climb_rope", coil_pts, 0.021, 0.021, body_paint, n=10, rigid_joint="Spine2")
        beacon = lib.capped_tube(f"{gid}_glow_beacon", [oc + np.array([0.0, 0.036, -0.045]), oc + np.array([0.0, 0.040, 0.055])], 0.026, 0.024, P("zj_lamp_cyan", 0.01, fabric="glass.moonglass.leaded"), n=12, rigid_joint="Spine2")
        beacon.custom_pbr_fn = make_biolum_emissive_pbr_fn("#5be6ba", "#72f0c0")
        cap = lib.capped_tube(f"{gid}_cop_cap", [oc + np.array([0.0, 0.040, 0.048]), oc + np.array([0.0, 0.042, 0.075])], 0.029, 0.012, accent_paint, n=12, rigid_joint="Spine2")
        coil.no_conform = beacon.no_conform = cap.no_conform = True
        parts.extend([coil, beacon, cap])

    else:  # "contraband_satchel" / "basket_creel"
        p0 = oc + np.array([0.0, 0.030, -0.108], dtype=np.float64)
        p1 = oc + np.array([0.0, 0.040, 0.106], dtype=np.float64)
        cr = lib.capped_tube(f"{gid}_creel", [p0, 0.5 * (p0 + p1), p1], 0.068, 0.082, body_paint, n=14, rigid_joint="Spine2")
        rim = lib.capped_tube(f"{gid}_rim", [p1 - np.array([0, 0, 0.020]), p1 + np.array([0, 0, 0.014])], 0.086, 0.086, accent_paint, n=14, rigid_joint="Spine2")
        cr.no_conform = rim.no_conform = True
        parts.extend([cr, rim])
    return parts


def build_throne_6slot_tier(
    culture: str,
    prefix: str,
    sex: str,
    tier_id: str,
    spec: Dict[str, Any],
    zero_iron: bool = False,
) -> Tuple[List[Dict[str, Any]], Dict[str, Any]]:
    slug = spec["slug"]
    base_gid = f"{prefix}_{sex}_{slug}"

    head_ent = build_throne_hero_head(culture, f"{base_gid}_head", spec["head_label"], spec)

    t_style = spec["torso_style"]
    p_torso = spec["p_torso"]
    p_slv = spec["p_sleeve"]
    p_trim = spec["p_trim"]
    p_belt = spec["p_belt"]

    if t_style == "cuirass":
        cuir, ov_fn = pf.forged_cuirass(
            f"{base_gid}_cuir", p_torso, trim_paint=p_trim,
            style=spec.get("cuirass_style", "lamellar"),
            z_top=core.TOP - 0.013, z_bot=core.WAIST - 0.048, ease=0.022,
            plackart=True,
        )
        if spec.get("torso_pbr_fn") is not None:
            cuir.custom_pbr_fn = spec["torso_pbr_fn"]
        slv_end = spec.get("slv_end", "wrist")
        slvs = [] if slv_end == "none" else lib.tapered_sleeves(f"{base_gid}_slv", p_slv, end=slv_end, ease=0.014, ease_end=0.0076)
        if slvs:
            lib.pre_expand_trunk_for_sleeves(cuir, slvs)
        gorg_pts = pf.forged_gorget(f"{base_gid}_gorget", p_trim, p_belt, [cuir], width=0.110, drop=0.080, v_point=True)
        for gp_i in gorg_pts:
            gp_i.P[..., 2] = np.minimum(gp_i.P[..., 2], float(core.TOP) - 0.012)
            gp_i.role = "band"
            gp_i.no_conform = True
        t_parts: List[Part] = [cuir] + slvs + ov_fn(cuir) + gorg_pts
        if spec.get("with_pauldrons", True):
            t_parts.extend(pf.forged_pauldrons(f"{base_gid}_pauld", spec.get("p_pauldron", p_trim), trim_paint=p_belt, lames=3))
        if spec.get("emissive_pectoral_hex") is not None:
            surf = lib.dense_surface_pts([cuir])
            zc = float(core.CHEST) + 0.020
            near = surf[(np.abs(surf[:, 0]) <= 0.030) & (np.abs(surf[:, 2] - zc) <= 0.028) & (surf[:, 1] < 0.0)]
            py = (float(np.percentile(near[:, 1], 6)) if len(near) else -0.145) - 0.010
            pec = rosette(f"{base_gid}_amber_pec", np.array([0.0, py, zc]), FRONT, np.array([1.0, 0.0, 0.0]), radius=0.036, paint=P("and_fume_amber", 0.02, fabric="glass.moonglass.leaded"), n=16, thick=0.010, rigid_joint="Spine2")
            pec.role = "band"
            pec.no_conform = True
            pec.custom_pbr_fn = make_biolum_emissive_pbr_fn("#e69c1e", spec["emissive_pectoral_hex"])
            t_parts.append(pec)
        belt = lib.proud_waist_belt(f"{base_gid}_belt", core.WAIST - 0.038, core.WAIST + 0.026, p_belt, host_parts=[cuir])
        t_parts.append(belt)
    else:
        trunk = torso_tube(f"{base_gid}_trunk", core.TOP - 0.013, core.WAIST - 0.054, 0.020, p_torso, n=52, rows=22)
        if spec.get("torso_pbr_fn") is not None:
            trunk.custom_pbr_fn = spec["torso_pbr_fn"]
        slv_end = spec.get("slv_end", "elbow")
        slvs = [] if slv_end == "none" else lib.tapered_sleeves(f"{base_gid}_slv", p_slv, end=slv_end, ease=0.016, ease_end=0.0078)
        if slvs:
            lib.pre_expand_trunk_for_sleeves(trunk, slvs)
        t_parts = [trunk] + slvs
        host_ov: List[Part] = [trunk]

        shawl = lib.proud_collar_shawl(f"{base_gid}_capelet", float(spec.get("shawl_w", 0.116)), spec.get("p_shawl", p_trim), [trunk], drop=float(spec.get("shawl_drop", 0.092)))
        shawl.P[..., 2] = np.minimum(shawl.P[..., 2], float(core.TOP) - 0.012)
        if spec.get("shawl_pbr_fn") is not None:
            shawl.custom_pbr_fn = spec["shawl_pbr_fn"]
        t_parts.append(shawl)
        host_ov.append(shawl)

        if spec.get("p_baldric") is not None:
            bald = lib.proud_sash_baldric(f"{base_gid}_baldric", spec["p_baldric"], host_parts=host_ov, width=0.058)
            t_parts.append(bald)
            host_ov.append(bald)

        if spec.get("with_apron_bib", False):
            bib = build_foundry_bib_plaque(f"{base_gid}_bib", trunk, core.CHEST - 0.022, 0.084, 0.092, spec.get("p_bib", p_trim))
            t_parts.append(bib)

        if spec.get("with_pectoral_disc", False):
            surf = lib.dense_surface_pts(host_ov)
            zc = float(core.CHEST) + 0.018
            near = surf[(np.abs(surf[:, 0]) <= 0.030) & (np.abs(surf[:, 2] - zc) <= 0.028) & (surf[:, 1] < 0.0)]
            py = (float(np.percentile(near[:, 1], 6)) if len(near) else -0.145) - 0.010
            d1 = rosette(f"{base_gid}_pec_outer", np.array([0.0, py, zc]), FRONT, np.array([1.0, 0.0, 0.0]), radius=0.042, paint=spec.get("p_pec_outer", p_trim), n=16, thick=0.008, rigid_joint="Spine2")
            d2 = rosette(f"{base_gid}_pec_inner", np.array([0.0, py, zc]) + FRONT * 0.004, FRONT, np.array([1.0, 0.0, 0.0]), radius=0.024, paint=spec.get("p_pec_inner", p_belt), n=14, thick=0.006, rigid_joint="Spine2")
            d1.role = d2.role = "band"
            d1.no_conform = d2.no_conform = True
            t_parts.extend([d1, d2])

        belt = lib.proud_waist_belt(f"{base_gid}_belt", core.WAIST - 0.038, core.WAIST + 0.026, p_belt, host_parts=host_ov)
        t_parts.append(belt)

    if zero_iron:
        for pt_chk in t_parts:
            fab = str((getattr(pt_chk, "paint", None) or {}).get("fabric") or "").lower()
            assert fab not in FORBIDDEN_FERROUS, f"0%-Iron violation in {base_gid}_torso: {fab}"

    torso_ent = compile_v2_piece(culture, f"{base_gid}_torso", spec["torso_label"], "torso", t_parts)

    # 3. GLOVES
    if spec.get("plate_gauntlets", False):
        g_parts = pf.forged_plate_gauntlets(f"{base_gid}_glv", spec.get("p_glove_cuff", p_trim), spec.get("p_glove_hand", p_belt), couter=bool(spec.get("couter", False)), f0=0.34)
    else:
        g_parts = list(full_gloves(f"{base_gid}_glv", spec.get("p_glove_cuff", p_trim), spec.get("p_glove_hand", p_slv), f0=0.36, ease=0.0125))
    gloves_ent = compile_v2_piece(culture, f"{base_gid}_gloves", spec["gloves_label"], "gloves", g_parts)

    # 4. LEGS & 5. FEET
    l_style = spec.get("legs_style", "trousers")
    p_legs = spec["p_legs"]
    p_boot = spec["p_feet"]
    if l_style == "sarong":
        l_parts = pf.forged_pteruges_skirt(
            f"{base_gid}_skirt", p_legs, spec.get("p_underlegs", p_slv),
            metal_trim_paint=p_belt if spec.get("with_tassets", False) else None,
            z_bot=float(spec.get("skirt_z_bot", core.ANKLE + 0.07)),
            n_straps=12, with_tassets=bool(spec.get("with_tassets", False)),
            tasset_paint=spec.get("p_tasset", p_trim),
        )
        if spec.get("legs_pbr_fn") is not None:
            l_parts[-1].custom_pbr_fn = spec["legs_pbr_fn"]
        if spec.get("sandals", True):
            f_parts = list(sandal(f"{base_gid}_snd", p_boot, p_trim, laces=2))
            for fp_i in f_parts:
                fp_i.role = "band"
        elif spec.get("plate_greaves", False):
            f_parts = pf.forged_greaves_and_sabatons(f"{base_gid}_grv", p_boot, trim_paint=p_belt, boot_leather_paint=p_trim, poleyn=True, sabatons=bool(spec.get("sabatons", False)))
        else:
            f_parts = list(boots(f"{base_gid}_bt", p_boot, spec.get("p_boot_shaft", p_boot), top=0.38, cuff_paint=p_trim, ease_top=0.0095))
    else:
        tr_pts, bt_pts = lib.tucked_trousers_and_boots(
            f"{base_gid}_tr", f"{base_gid}_bt", p_legs, p_boot,
            spec.get("p_boot_shaft", p_boot), paint_cuff=p_trim, bag=float(spec.get("bag", 0.012)),
        )
        l_parts = list(tr_pts)
        if spec.get("legs_pbr_fn") is not None:
            for lp in l_parts:
                lp.custom_pbr_fn = spec["legs_pbr_fn"]
        if spec.get("with_tassets", False):
            l_parts.extend(pf.forged_tassets(f"{base_gid}_tas", spec.get("p_tasset", p_trim), trim_paint=p_belt, lames=int(spec.get("tasset_lames", 3)), ease=0.028))
        if spec.get("sandals", False):
            f_parts = list(sandal(f"{base_gid}_snd", p_boot, p_trim, laces=2))
            for fp_i in f_parts:
                fp_i.role = "band"
        elif spec.get("plate_greaves", False):
            f_parts = pf.forged_greaves_and_sabatons(f"{base_gid}_grv", p_boot, trim_paint=p_belt, boot_leather_paint=p_trim, poleyn=True, sabatons=bool(spec.get("sabatons", False)))
        else:
            f_parts = bt_pts

    legs_ent = compile_v2_piece(culture, f"{base_gid}_legs", spec["legs_label"], "legs", l_parts, legged=True)
    feet_ent = compile_v2_piece(culture, f"{base_gid}_feet", spec["feet_label"], "feet", f_parts)

    # 6. BACK
    b_style = spec["back_style"]
    p_back = spec["p_back"]
    p_b_acc = spec.get("p_back_accent", p_trim)
    if b_style == "cape":
        b_parts = lib.dorsal_cloth_cape(f"{base_gid}_cape", torso_ent, p_back, z_hem=float(spec.get("cape_hem", core.KNEE + 0.02)))
        for _ri in range(b_parts[0].P.shape[0]):
            b_parts[0].P[_ri, :, 1] += 0.008 + 0.022 * (_ri / float(max(b_parts[0].P.shape[0] - 1, 1)))
        if spec.get("back_pbr_fn") is not None:
            b_parts[0].custom_pbr_fn = spec["back_pbr_fn"]
    else:
        b_parts = build_throne_dorsal_rig(f"{base_gid}_pack", torso_ent, p_belt, p_back, p_b_acc, style=b_style)

    back_ent = compile_v2_piece(culture, f"{base_gid}_back", spec["back_label"], "back", b_parts)

    outfit: Dict[str, Any] = {
        "head": head_ent["id"],
        "torso": torso_ent["id"],
        "gloves": gloves_ent["id"],
        "legs": legs_ent["id"],
        "feet": feet_ent["id"],
        "back": back_ent["id"],
        "godot_native": True,
    }
    if "region" in spec:
        outfit["region"] = spec["region"]
    if spec.get("hold"):
        outfit["hold"] = copy.deepcopy(spec["hold"])
    for opt_k in ("type", "char_type", "role"):
        if opt_k in spec:
            outfit[opt_k] = spec[opt_k]
    return [head_ent, torso_ent, gloves_ent, legs_ent, feet_ent, back_ent], outfit


# ===========================================================================================================
# 4. ALL 10 TIER SPECIFICATIONS (`6` `throne_kipuka` + `2` `zeijani` + `2` `andaru`)
# ===========================================================================================================
def get_all_10_specs() -> List[Tuple[str, str, str, str, bool, Dict[str, Any]]]:
    """Returns `(culture_id, prefix, tier_id, share_str, zero_iron, spec_dict)` for all 10 tiers."""
    # Throne Kipuka materials (0% ferrous iron!)
    p_pandan_oil = P("tk_pandan_oil", 0.05, fabric="straw.reed.plaited")
    p_pandan_lt = P("tk_pandan_light", 0.05, fabric="straw.plaited")
    p_ranj_amb = P("tk_ranj_amber", 0.04, panels=[PN(0.05, 0.95, "tk_p_tapa", "tk_ranj_crimson", "tk_ranj_amber", 0.24)], fabric="cloth.bark.tapa")
    p_ranj_crim = P("tk_ranj_crimson", 0.04, fabric="cloth.bark.tapa")
    p_ranj_bark = P("tk_ranj_bark", 0.05, fabric="cloth.bark.cedar")
    p_sinter = P("tk_sinter_white", 0.03, fabric="shell.nacre")
    p_sulf_scarf = P("tk_sulfur_scarf", 0.05, fabric="cloth.cotton.coarse")
    p_riv_gold = P("tk_river_gold", 0.02, fabric="metal.gold")
    p_tk_bronze = P("tk_kipuka_bronze", 0.03, fabric="metal.bronze")
    p_tk_obs = P("tk_obsidian", 0.02, fabric="stone.obsidian.pancake_flaked")
    p_cloud_plume = P("tk_cloud_moss", 0.04, panels=[PN(0.05, 0.95, "tk_p_feather", "tk_maleo_rose", "tk_cloud_moss", 0.24)], fabric="plumage.feathers.raptor")
    p_maleo = P("tk_maleo_rose", 0.04, fabric="plumage.feathers.raptor")

    fn_oiled_pandan = make_kipuka_ranj_pbr_fn("islander/weave", tint_hex="#756a42", tint_mix=0.30, oiled=True)
    fn_ranj_tapa = make_kipuka_ranj_pbr_fn("islander/tapa", tint_hex="#b84a22", tint_mix=0.34)
    fn_elder_brocade = make_kipuka_ranj_pbr_fn("islander/mat-diamond", tint_hex="#9c2a1e", tint_mix=0.32, gold_trim=True)

    # Zeijani materials (STRICT 0% FERROUS IRON!)
    p_silbaru = P("zj_silbaru_silver", 0.02, fabric="metal.paktong.brushed")
    p_zj_gold = P("zj_electrum_gold", 0.02, fabric="metal.gold")
    p_zj_copper = P("zj_cast_copper", 0.03, fabric="metal.bronze")
    p_zj_bronze = P("zj_work_bronze", 0.03, fabric="armor.lamellar.bronze")
    p_alecap = P("zj_alecap_royal", 0.04, panels=[PN(0.05, 0.95, "zj_p_alecap", "zj_electrum_gold", "zj_alecap_royal", 0.20)], fabric="cloth.velvet.cut")
    p_tuff_hide = P("zj_tuff_cream", 0.04, fabric="cloth.quilted.diamond")
    p_tuff_rose = P("zj_tuff_rose", 0.03, fabric="beads.glass")
    p_mat_olive = P("zj_mat_olive", 0.04, panels=[PN(0.05, 0.95, "zj_p_textile", "zj_tuff_cream", "zj_mat_olive", 0.22)], fabric="leather.buckskin")
    fn_zj_brocade = make_zeijani_wedge_brocade_pbr_fn("zeijani/alecap-labyrinth-velvet")
    fn_zj_kiva = make_kipuka_ranj_pbr_fn("zeijani/kiva-mural", tint_hex="#622e73", tint_mix=0.18, gold_trim=True)

    # Andarū Hero/PC materials
    p_irid_chitin = P("and_irid_chitin", 0.03, fabric="leather.chitin.carapace")
    p_umber_chitin = P("and_carapace_umber", 0.03, fabric="armor.lamellar.chitin")
    p_gilt_scute = P("and_gilded_scute", 0.02, fabric="metal.gold")
    p_pale_hide = P("and_pale_hide", 0.04, panels=[PN(0.05, 0.95, "and_p_nazca_blue", "and_blue_ink", "and_pale_hide", 0.20)], fabric="leather.buckskin")
    p_brimstone_w = P("and_carapace_umber", 0.04, panels=[PN(0.05, 0.95, "and_p_brimstone", "and_gilded_scute", "and_carapace_umber", 0.20)], fabric="cloth.quilted")
    p_buckskin = P("and_ash_buckskin", 0.05, bands=[B("bottom", 0.0, 0.18, "and_p_fret", "and_gilded_scute", "and_soot_cloth", 0.20)], fabric="leather.buckskin")
    p_soot = P("and_soot_cloth", 0.05, fabric="cloth.tent.black")
    fn_blueink_hide = make_andaru_blueink_hide_pbr_fn()
    fn_brimstone = make_kipuka_ranj_pbr_fn("andaru/brimstone-plume-weave", tint_hex="#473423", tint_mix=0.12)

    return [
        # === A. THRONE KIPUKA (`6` TIERS = `72` GLBs, `0%` IRON) ===
        ("throne_kipuka", "tk", "tk_vaipou_dugout_fisher", "0.300000", True, {
            "slug": "vaipou_fisher", "region": "vai_pou",
            "hold": {"R": "Sip_ThroneSpicedRanjGourd"},
            "head_label": "Woven Conical Vai Pou Pandan Rain-Hat",
            "head_style": "pandan_rain_hat", "p_head_main": p_ranj_bark, "p_head_trim": p_pandan_oil, "p_badge": p_tk_bronze,
            "torso_style": "tunic", "slv_end": "elbow", "shawl_w": 0.122, "shawl_drop": 0.098,
            "p_torso": p_pandan_lt, "p_sleeve": p_ranj_bark, "p_trim": p_pandan_oil, "p_shawl": p_pandan_oil, "p_belt": p_ranj_bark, "p_baldric": p_pandan_lt,
            "torso_pbr_fn": fn_oiled_pandan, "shawl_pbr_fn": fn_oiled_pandan,
            "torso_label": "Oiled Reed-and-Pandan Rain Capelet & River-Cord Wrap",
            "p_glove_cuff": p_pandan_oil, "p_glove_hand": p_ranj_bark,
            "gloves_label": "Braided River-Cord Dugout Paddle Wrist-Wraps",
            "legs_style": "sarong", "skirt_z_bot": core.KNEE + 0.02, "p_legs": p_ranj_bark, "p_underlegs": p_pandan_lt,
            "legs_label": "Rolled Vai Pou River-Cord & Barkcloth Wading Wrap",
            "p_feet": p_pandan_oil, "sandals": True,
            "feet_label": "Plaited Pandan & Rawhide River-Wading Sandals",
            "back_style": "basket_creel", "p_back": p_pandan_lt, "p_back_accent": p_ranj_amb,
            "back_label": "Woven Vai Pou Dugout Fish-Trap Creel & Gourd Float",
        }),
        ("throne_kipuka", "tk", "tk_gold_pan_washer", "0.260000", True, {
            "slug": "gold_washer", "region": "vai_pou",
            "hold": {"L": "tk_windward_gold_batea_pan"},
            "head_label": "Placer-Stream Woven Pandan & River-Gold Bead Headband",
            "head_style": "placer_headband", "p_head_main": p_pandan_lt, "p_head_trim": p_riv_gold, "p_badge": p_riv_gold,
            "torso_style": "tunic", "slv_end": "elbow",
            "p_torso": p_ranj_bark, "p_sleeve": p_pandan_lt, "p_trim": p_riv_gold, "p_shawl": p_ranj_amb, "p_baldric": p_ranj_bark, "p_belt": p_riv_gold,
            "torso_pbr_fn": fn_ranj_tapa,
            "torso_label": "Rolled Barkcloth Tunic & Placer Gold-Dust Pouch Belt",
            "p_glove_cuff": p_tk_bronze, "p_glove_hand": p_ranj_bark,
            "gloves_label": "Stream-Cured Buckskin & Bronze Sluice Wristlets",
            "legs_style": "trousers", "bag": 0.015, "p_legs": p_ranj_bark,
            "legs_label": "Rolled Basalt-Gravel Placer Stream Trousers",
            "p_feet": p_tk_bronze, "p_boot_shaft": p_ranj_bark, "sandals": False,
            "feet_label": "Bronze-Buckled Windward Stream-Gravel Wading Boots",
            "back_style": "sluice_riffle", "p_back": p_pandan_oil, "p_back_accent": p_riv_gold,
            "back_label": "Dorsal Wooden Sluice-Riffle Box & Gold-Dust Sample Jars",
        }),
        ("throne_kipuka", "tk", "tk_fumarole_ranj_tapper", "0.260000", True, {
            "slug": "ranj_tapper", "region": "kipuka_vents",
            "hold": {"R": "tk_ranj_resin_spile_knife"},
            "head_label": "Dampened Turmeric Sulfur-Filter Nose-Scarf & Headband",
            "head_style": "sulfur_scarf_band", "p_head_main": p_pandan_oil, "p_head_trim": p_sulf_scarf, "p_badge": p_tk_bronze,
            "torso_style": "tunic", "slv_end": "wrist", "with_apron_bib": True, "p_bib": p_ranj_crim,
            "p_torso": p_ranj_amb, "p_sleeve": p_ranj_bark, "p_trim": p_ranj_crim, "p_shawl": p_pandan_oil, "p_baldric": p_ranj_crim, "p_belt": p_tk_bronze,
            "torso_pbr_fn": fn_ranj_tapa,
            "torso_label": "Resin-Stained Ranj-Bark Apron Vest & Sap-Flask Baldric",
            "plate_gauntlets": True, "couter": False, "p_glove_cuff": p_ranj_crim, "p_glove_hand": p_ranj_bark,
            "gloves_label": "Resin-Cured Leather Wild-Ranj Bark-Tapping Gauntlets",
            "legs_style": "trousers", "with_tassets": True, "p_tasset": p_ranj_bark, "p_legs": p_ranj_amb, "legs_pbr_fn": fn_ranj_tapa,
            "legs_label": "Fumarole-Cured Amber Ranj-Bark Leggings & Knee-Guards",
            "p_feet": p_ranj_bark, "p_boot_shaft": p_pandan_oil, "sandals": False,
            "feet_label": "Thick-Soled Warm-Ground Silica-Sinter Tapper Boots",
            "back_style": "ranj_rack", "p_back": p_ranj_bark, "p_back_accent": p_ranj_crim,
            "back_label": "Dorsal Curing Rack of Crimson Ranj Cakes & Sap-Gourds",
        }),
        ("throne_kipuka", "tk", "tk_geyser_sinter_shaman", "0.180000", True, {
            "slug": "sinter_shaman", "region": "kipuka_vents",
            "hold": {"R": "Sip_ThroneSpicedRanjGourd"},
            "head_label": "White Silica-Sinter & Maleo-Feather Geyser Shaman Headdress",
            "head_style": "sinter_maleo_crown", "p_head_main": p_ranj_crim, "p_head_trim": p_sinter, "p_badge": p_maleo,
            "torso_style": "tunic", "slv_end": "wrist", "with_pectoral_disc": True, "p_pec_outer": p_sinter, "p_pec_inner": P("tk_thunderegg", 0.02, fabric="stone.ammolite.opalshell"),
            "p_torso": p_ranj_crim, "p_sleeve": p_ranj_amb, "p_trim": p_sinter, "p_shawl": p_maleo, "p_baldric": p_sinter, "p_belt": p_sinter,
            "torso_pbr_fn": fn_ranj_tapa,
            "torso_label": "Fumarole-Dyed Ochre/Crimson Mantle & Thunderegg Charm Girdle",
            "p_glove_cuff": p_sinter, "p_glove_hand": p_tk_bronze,
            "gloves_label": "Silica-Sinter Bead & Cast-Bronze Basin Rattle Cuffs",
            "legs_style": "sarong", "skirt_z_bot": core.ANKLE + 0.06, "p_legs": p_ranj_crim, "p_underlegs": p_sinter, "legs_pbr_fn": fn_ranj_tapa,
            "legs_label": "Pleated Crimson-and-Ochre Fumarole-Dyed Shaman Skirt",
            "p_feet": p_sinter, "sandals": True,
            "feet_label": "Plaited Pandan & White Sinter-Bead Geyser-Basin Sandals",
            "back_style": "cape", "cape_hem": core.KNEE - 0.02, "p_back": p_maleo,
            "back_label": "Maleo-Feather & White Silica-Sinter Spirit Mantle",
        }),
        ("throne_kipuka", "tk", "hero_vaipou_kipuka_elder", "0.0", True, {
            "slug": "hero_vaipou_elder", "region": "vai_pou", "type": "important_npc", "char_type": "important_npc",
            "hold": {"R": "Sip_ThroneSpicedRanjGourd", "L": "tk_windward_gold_batea_pan"},
            "head_label": "Hammered Vai Pou River-Gold Crescent Speaker Circlet",
            "head_style": "river_gold_circlet", "p_head_main": p_riv_gold, "p_head_trim": p_sinter, "p_badge": p_maleo,
            "torso_style": "tunic", "slv_end": "wrist", "with_pectoral_disc": True, "p_pec_outer": p_riv_gold, "p_pec_inner": p_sinter,
            "p_torso": p_ranj_crim, "p_sleeve": p_ranj_amb, "p_trim": p_riv_gold, "p_shawl": p_riv_gold, "p_baldric": p_sinter, "p_belt": p_riv_gold,
            "torso_pbr_fn": fn_elder_brocade,
            "torso_label": "Ranj-Dyed Gold-Bordered Robe & Hammered River-Gold Gorget",
            "p_glove_cuff": p_riv_gold, "p_glove_hand": p_sinter,
            "gloves_label": "Chased Placer River-Gold & Sinter-Bead Elder Cuffs",
            "legs_style": "sarong", "skirt_z_bot": core.ANKLE + 0.06, "with_tassets": True, "p_tasset": p_riv_gold,
            "p_legs": p_ranj_crim, "p_underlegs": p_ranj_amb, "legs_pbr_fn": fn_elder_brocade,
            "legs_label": "Ceremonial Diamond-Weave & River-Gold Vai Pou Sarong",
            "p_feet": p_riv_gold, "sandals": True,
            "feet_label": "Hammered River-Gold Buckled High-Speaker Sandals",
            "back_style": "cape", "cape_hem": core.ANKLE + 0.12, "p_back": p_cloud_plume, "back_pbr_fn": fn_elder_brocade,
            "back_label": "Layered Cloud-Forest Feather & Ranj-Dyed Ceremonial Cloak",
        }),
        ("throne_kipuka", "tk", "pc_throne_ranj_runner", "0.0", True, {
            "slug": "pc_ranj_runner", "region": "kipuka_vents", "type": "pc", "char_type": "pc", "role": "pc",
            "hold": {"R": "tk_ranj_resin_spile_knife"},
            "head_label": "Hooded Ash-Shedding Travel Cowl & Obsidian Glare-Goggles",
            "head_style": "ranj_runner_cowl", "p_head_main": p_pandan_oil, "p_head_trim": p_ranj_amb, "p_badge": p_tk_bronze,
            "torso_style": "cuirass", "cuirass_style": "lamellar", "slv_end": "wrist", "with_pauldrons": True,
            "p_torso": p_pandan_oil, "p_sleeve": p_ranj_bark, "p_trim": p_tk_bronze, "p_pauldron": p_tk_obs, "p_belt": p_tk_bronze,
            "torso_pbr_fn": fn_oiled_pandan,
            "torso_label": "Ash-Shedding Travel Poncho over Obsidian & Bronze Climbing Harness",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_tk_bronze, "p_glove_hand": p_tk_obs,
            "gloves_label": "Knapped-Obsidian & Bronze Lava-Tube Climbing Bracers",
            "legs_style": "trousers", "with_tassets": True, "p_tasset": p_ranj_bark, "p_legs": p_pandan_oil, "legs_pbr_fn": fn_oiled_pandan,
            "legs_label": "Agile Kipuka Fern-Gully & Lava-Tube Runner Breeches",
            "p_feet": p_tk_bronze, "p_boot_shaft": p_ranj_bark, "sandals": False,
            "feet_label": "Bronze-Cleated Basalt-Scree Spice-Runner Climbing Boots",
            "back_style": "contraband_satchel", "p_back": p_pandan_oil, "p_back_accent": p_ranj_crim,
            "back_label": "Waxed Wild-Ranj Contraband Satchel & Grappling-Line Pack",
        }),

        # === B. ZEIJANI BESPOKE HERO & PC (`+2` TIERS = `24` GLBs, STRICT `0%` FERROUS IRON!) ===
        ("zeijani", "zej2", "hero_dhelv_lamp_mother_archon", "0.0", True, {
            "slug": "hero_lamp_archon", "region": "dhelv_galleries", "type": "important_npc", "char_type": "important_npc",
            "hold": {"L": "zj_bronze_skylight_mirror", "R": "Sip_ZeijaniAlecapGlassGoblet"},
            "head_label": "Stepped-Arch Ṣilbaru Silver & Glowing Lamp-Glass Halo Crown",
            "head_style": "zeijani_lamp_halo", "p_head_main": p_alecap, "p_head_trim": p_silbaru, "p_badge": p_zj_gold,
            "torso_style": "tunic", "slv_end": "wrist",
            "with_pectoral_disc": True, "p_pec_outer": p_zj_bronze, "p_pec_inner": p_tk_obs,
            "p_torso": p_alecap, "p_sleeve": p_tuff_hide, "p_trim": p_zj_gold, "p_shawl": p_silbaru, "p_baldric": p_zj_gold, "p_belt": p_silbaru,
            "torso_pbr_fn": fn_zj_brocade,
            "torso_label": "Royal Alecap-Purple & Gold-Wedge Dalmatic w/ Bronze/Obsidian Pectoral",
            "p_glove_cuff": p_silbaru, "p_glove_hand": p_tuff_rose,
            "gloves_label": "Cupelled Ṣilbaru-Silver & Rose-Tuff Kailasa Council Cuffs",
            "legs_style": "sarong", "skirt_z_bot": core.ANKLE + 0.06, "with_tassets": True, "p_tasset": p_zj_gold,
            "p_legs": p_alecap, "p_underlegs": p_tuff_hide, "legs_pbr_fn": fn_zj_brocade,
            "legs_label": "Royal Alecap-Velvet & 25-Wedge Gold-Brocade Dalmatic Skirt",
            "p_feet": p_silbaru, "p_boot_shaft": p_alecap, "sandals": False,
            "feet_label": "Ṣilbaru-Inlaid Dhelv Gallery Archon Boots",
            "back_style": "cape", "cape_hem": core.ANKLE + 0.12, "p_back": p_alecap, "back_pbr_fn": fn_zj_kiva,
            "back_label": "Sovereign Kiva-Mural & Alecap-Velvet Kailasa Council Mantle",
        }),
        ("zeijani", "zej2", "pc_zeijani_tube_warden", "0.0", True, {
            "slug": "pc_tube_warden", "region": "dhelv_galleries", "type": "pc", "char_type": "pc", "role": "pc",
            "hold": {"L": "zj_co2_canary_wicker_cage", "R": "msh_zeijani_obsidian_kopesh"},
            "head_label": "Copper-Rimmed Obsidian-Lens Cave Helm & Glow-Fungus Vial",
            "head_style": "zeijani_tube_helm", "p_head_main": p_tuff_hide, "p_head_trim": p_zj_copper, "p_badge": p_zj_bronze,
            "torso_style": "cuirass", "cuirass_style": "scale", "slv_end": "wrist", "with_pauldrons": True,
            "p_torso": p_zj_bronze, "p_sleeve": p_tuff_hide, "p_trim": p_zj_copper, "p_pauldron": p_zj_bronze, "p_belt": p_zj_copper,
            "torso_label": "Quilted Pale-Hide & Bronze-Scale Lava-Tube Brigandine",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_zj_bronze, "p_glove_hand": p_tuff_hide,
            "gloves_label": "Bronze-Splinted & Pale Cave-Hide Skylight-Ranger Vambraces",
            "legs_style": "trousers", "with_tassets": True, "p_tasset": p_zj_bronze, "p_legs": p_mat_olive,
            "legs_label": "Damp-Proofed Mat-Leather & Bronze-Scale Tunnel Breeches",
            "plate_greaves": True, "sabatons": False, "sandals": False, "p_feet": p_zj_bronze,
            "feet_label": "Bronze-Cleated Ropy-Lava Tube-Warden Greave-Boots",
            "back_style": "tube_beacon_coil", "p_back": p_tuff_hide, "p_back_accent": p_zj_copper,
            "back_label": "Skylight Climbing-Rope Coil, Copper Pitons & Glow-Beacon Pack",
        }),

        # === C. ANDARU REBUILT BESPOKE HERO & PC (`2` TIERS = `24` GLBs) ===
        ("andaru", "and2", "hero_throne_plume_archon", "0.0", False, {
            "slug": "hero_plume_archon",
            "hold": {"L": "and_blue_ink_hide_scroll", "R": "andaru_plume_barometer_staff"},
            "head_label": "Ringed-Gas-Giant Halo & Iridescent Staghorn-Crest Archon Helm",
            "head_style": "andaru_archon_staghorn_helm", "p_head_main": p_irid_chitin, "p_head_trim": p_gilt_scute, "p_badge": p_gilt_scute,
            "torso_style": "cuirass", "cuirass_style": "plate", "slv_end": "wrist", "with_pauldrons": True,
            "emissive_pectoral_hex": "#ffb829",
            "p_torso": p_pale_hide, "p_sleeve": p_irid_chitin, "p_trim": p_gilt_scute, "p_pauldron": p_irid_chitin, "p_belt": p_gilt_scute,
            "torso_pbr_fn": fn_blueink_hide,
            "torso_label": "Blue-Ink 25-Wedge Pale-Hide & Gilded Chitin-Scute Archon Cuirass",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_irid_chitin, "p_glove_hand": p_gilt_scute,
            "gloves_label": "Gilded Scarab-Chitin & Electrum Plume-Archon Gauntlets",
            "legs_style": "sarong", "skirt_z_bot": core.ANKLE + 0.07, "with_tassets": True, "p_tasset": p_irid_chitin,
            "p_legs": p_pale_hide, "p_underlegs": p_soot, "legs_pbr_fn": fn_blueink_hide,
            "legs_label": "Blue-Ink 25-Wedge Painted Hide Skirt & Gilded Chitin Tassets",
            "plate_greaves": True, "sabatons": True, "sandals": False, "p_feet": p_irid_chitin,
            "feet_label": "Gilded Carapace & Tachylite-Obsidian Archon Sabatons",
            "back_style": "cape", "cape_hem": core.ANKLE + 0.12, "p_back": p_pale_hide, "back_pbr_fn": fn_blueink_hide,
            "back_label": "Blue-Ink 25-Wedge Painted Hide & Gilded Scute Sovereign Mantle",
        }),
        ("andaru", "and2", "pc_staghorn_outrider", "0.0", False, {
            "slug": "pc_staghorn_outrider",
            "hold": {"L": "and_brimstone_gag_cake_pot", "R": "msh_ash_nomad_crescent_blade"},
            "head_label": "Sulfur-Goggled Articulated Chitin-Visored Staghorn Outrider Hood",
            "head_style": "andaru_outrider_visor_hood", "p_head_main": p_brimstone_w, "p_head_trim": p_irid_chitin, "p_badge": p_gilt_scute,
            "torso_style": "cuirass", "cuirass_style": "lamellar", "slv_end": "wrist", "with_pauldrons": True,
            "p_torso": p_umber_chitin, "p_sleeve": p_brimstone_w, "p_trim": p_irid_chitin, "p_pauldron": p_irid_chitin, "p_belt": p_gilt_scute,
            "torso_pbr_fn": fn_brimstone,
            "torso_label": "Articulated Beetle-Carapace Shoulder & Chest Outrider Harness",
            "plate_gauntlets": True, "couter": True, "p_glove_cuff": p_umber_chitin, "p_glove_hand": p_buckskin,
            "gloves_label": "Articulated Beetle-Chitin & Smoked-Buckskin Outrider Gauntlets",
            "legs_style": "trousers", "with_tassets": True, "tasset_lames": 3, "p_tasset": p_umber_chitin, "p_legs": p_buckskin,
            "legs_label": "Fret-Banded Smoked-Buckskin & Carapace Ash-Gaiter Riding Chaps",
            "plate_greaves": True, "sabatons": False, "sandals": False, "p_feet": p_umber_chitin,
            "feet_label": "Ash-Sealed Beetle-Carapace & Buckskin Outrider Riding Boots",
            "back_style": "cape", "cape_hem": core.KNEE + 0.02, "p_back": p_brimstone_w, "back_pbr_fn": fn_brimstone,
            "back_label": "Wind-Cut Brimstone-Weave Ash-Dune Outrider Cloak",
        }),
    ]


# ===========================================================================================================
# 5. PARALLEL WORKERS & PEOPLE DICTIONARY ASSEMBLY (`throne_kipuka`, `zeijani`, `andaru`)
# ===========================================================================================================
SHARDS_TK: Dict[str, Tuple[str, str, int, int]] = {
    "tk_m_0": ("mpfb_male", "m", 0, 5),
    "tk_m_1": ("mpfb_male", "m", 5, 10),
    "tk_f_0": ("mpfb_female", "f", 0, 5),
    "tk_f_1": ("mpfb_female", "f", 5, 10),
}


def _run_tk_shard(shard_id: str) -> Tuple[str, List[Dict[str, Any]], Dict[str, Dict[str, Any]], float]:
    t0 = time.perf_counter()
    body_id, sex_ch, i0, i1 = SHARDS_TK[shard_id]
    set_body(body_id)
    items_out: List[Dict[str, Any]] = []
    outfits_out: Dict[str, Dict[str, Any]] = {}
    with islander_pbr_scope(palette_extra=TK_HERO_PALETTE, pattern_extra=VERIFIED_TK_PATTERNS):
        specs = get_all_10_specs()[i0:i1]
        orig_ensure = pf.ensure_armor_metal

        def _non_ferrous_ensure(paint_in: Any, fallback: str = "metal.bronze") -> Any:
            if not isinstance(paint_in, dict):
                return paint_in
            p = dict(paint_in)
            fab = str(p.get("fabric") or "").lower().strip()
            if not fab or fab in FORBIDDEN_FERROUS:
                p["fabric"] = "metal.bronze" if fallback in FORBIDDEN_FERROUS else fallback
            return p

        for cult_id, pref, tid, _, z_iron, sp in specs:
            if z_iron:
                pf.ensure_armor_metal = _non_ferrous_ensure
            else:
                pf.ensure_armor_metal = orig_ensure
            try:
                its, outf = build_throne_6slot_tier(cult_id, pref, sex_ch, tid, sp, zero_iron=z_iron)
            finally:
                pf.ensure_armor_metal = orig_ensure
            items_out.extend(its)
            outfits_out[tid] = outf
    return shard_id, items_out, outfits_out, round(time.perf_counter() - t0, 2)


def build_three_people_dicts(
    m_outfits: Dict[str, Dict[str, Any]],
    f_outfits: Dict[str, Dict[str, Any]],
) -> Dict[str, Dict[str, Any]]:
    gnp = json.loads((GODOT_CHAR_DIR / "godot_native_peoples.json").read_text(encoding="utf-8"))
    by_id = {p["id"]: p for p in gnp["peoples"]}
    prop_hands = discover_prop_hands()
    specs = get_all_10_specs()

    for _, _, tid, _, _, _ in specs:
        normalize_outfit_holds(m_outfits[tid], prop_hands)
        normalize_outfit_holds(f_outfits[tid], prop_hands)
        # Ensure Andarū pc_staghorn_outrider always pairs `and_brimstone_gag_cake_pot` with a complementary opposite-hand Ash-Nomad weapon/shield!
        if tid == "pc_staghorn_outrider":
            for outf in (m_outfits[tid], f_outfits[tid]):
                h = outf.setdefault("hold", {})
                pot_h = prop_hands.get("and_brimstone_gag_cake_pot", "L")
                h[pot_h] = "and_brimstone_gag_cake_pot"
                if pot_h == "L":
                    h["R"] = "msh_ash_nomad_herding_staff"
                else:
                    h["L"] = "msh_ash_nomad_curved_shield"
        elif tid == "hero_throne_plume_archon":
            for outf in (m_outfits[tid], f_outfits[tid]):
                h = outf.setdefault("hold", {})
                scr_h = prop_hands.get("and_blue_ink_hide_scroll", "L")
                h[scr_h] = "and_blue_ink_hide_scroll"
                if scr_h == "L":
                    h["R"] = "andaru_plume_barometer_staff"
                else:
                    h["L"] = "andaru_cagebulb_lantern"

    # 1. `throne_kipuka` (6 Net-New Tiers)
    tk_specs = [s for s in specs if s[0] == "throne_kipuka"]
    tk_pos = [Decimal(s[3]) for s in tk_specs if Decimal(s[3]) > 0]
    assert sum(tk_pos) == Decimal("1.000000")
    throne_kipuka_dict: Dict[str, Any] = {
        "id": "throne_kipuka",
        "name": "Throne Kipuka & Vai Pou Clans",
        "aliases": ["vai_pou", "throne_natives", "kipuka_clans"],
        "region": "The Throne · Windward Kipuka & Vai Pou Geyser Valleys",
        "godot_native": True,
        "body_weights": {"mpfb_male": 0.5, "mpfb_female": 0.5},
        "note": (
            "Indigenous forest, river-gold, and fumarole clans of S6 Windward Kipuka & the Vai Pou valleys of The Throne "
            "(~9,500 souls; biomes/throne/NOTES.md, LORE.md §6.17): warm Austronesian-volcanic material culture of oiled "
            "pandan rain-capes, fumarole-cured amber/crimson Ranj bark-fiber wraps, Great-Geyser white silica-sinter beadwork, "
            "knapped obsidian, and placer river-gold & bronze ornaments — strictly 0% main-cone ferrous iron (6 M+F 1K PBR tiers)."
        ),
        "ancestry": {"african": [0.18, 0.36], "asian": [0.42, 0.68], "caucasian": [0.05, 0.20]},
        "skin": ["#ba8a60", "#a3754e", "#8a5e3c", "#6e482c"],
        "hair": ["#120e0c", "#1d1612", "#2c211a"],
        "eyes": ["#2e1c12", "#452a19", "#5c3920"],
        "grey": 0.45,
        "beard": 0.22,
        "morph": {"weight": [-0.05, 0.35], "muscle": [0.10, 0.58]},
        "styles": {
            "male": ["long01", "culturalibre_hair_02", "braid01", "ponytail01", "Dreads_with_Fade"],
            "female": ["long01", "punkduck_alpha7_curly", "braid01", "elvs_braid_bun", "AfroPonytail"],
        },
        "tiers": [[s[2], float(Decimal(s[3]))] for s in tk_specs],
        "tier_labels": {
            "tk_vaipou_dugout_fisher": "Vai Pou Dugout Fisher & Oiled-Reed Rain-Cape Paddler",
            "tk_gold_pan_washer":      "Windward Placer-Stream Batea Gold-Pan Washer",
            "tk_fumarole_ranj_tapper": "Warm-Ground Fumarole Wild-Ranj Resin Tapper",
            "tk_geyser_sinter_shaman": "Great-Geyser Silica-Sinter & Maleo-Feather Shaman",
            "hero_vaipou_kipuka_elder": "High River-Speaker of Vai Pou · Kipuka Clan Elder (Hero)",
            "pc_throne_ranj_runner":   "Kipuka Spice-Runner · Recruitable Ranj Contraband Scout (PC)",
        },
        "outfits": {
            "male": {s[2]: m_outfits[s[2]] for s in tk_specs},
            "female": {s[2]: f_outfits[s[2]] for s in tk_specs},
        },
    }

    # 2. `zeijani` (Preserve all 15 existing tiers untouched + append 2 bespoke 0%-iron Hero/PC tiers)
    zej_dict = copy.deepcopy(by_id["zeijani"])
    zej_dict["godot_native"] = True
    zej_new = [
        ("hero_dhelv_lamp_mother_archon", "High Speaker of Dhelv's Kailasa Council · Lamp-Mother Archon (Hero)"),
        ("pc_zeijani_tube_warden", "Lava-Tube & Skylight Warden · Recruitable Delve Ranger (PC)"),
    ]
    existing_zej_ids = {t[0] for t in zej_dict["tiers"]}
    for tid, lbl in zej_new:
        if tid not in existing_zej_ids:
            zej_dict["tiers"].append([tid, 0.0])
        zej_dict.setdefault("tier_labels", {})[tid] = lbl
        zej_dict["outfits"]["male"][tid] = m_outfits[tid]
        zej_dict["outfits"]["female"][tid] = f_outfits[tid]

    # 3. `andaru` (Preserve all 10 regular crowd tiers untouched + replace kitbashed meshes on 2 Hero/PC tiers)
    and_dict = copy.deepcopy(by_id["andaru"])
    and_dict["godot_native"] = True
    for tid in ("hero_throne_plume_archon", "pc_staghorn_outrider"):
        for sex_key, new_o in (("male", m_outfits[tid]), ("female", f_outfits[tid])):
            prev_o = dict(and_dict["outfits"][sex_key].get(tid, {}))
            for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                prev_o[sl] = new_o[sl]
            prev_o["hold"] = new_o["hold"]
            prev_o["godot_native"] = True
            and_dict["outfits"][sex_key][tid] = prev_o

    return {
        "throne_kipuka": throne_kipuka_dict,
        "zeijani": zej_dict,
        "andaru": and_dict,
    }


def main() -> None:
    t0 = time.perf_counter()
    shards = list(SHARDS_TK.keys())
    print(f"[throne_kipuka_heroes_native] Compiling 120 M+F 1K PBR garments (10 tiers x 6 slots x 2) across {len(shards)} shards...")

    shard_items: Dict[str, List[Dict[str, Any]]] = {}
    shard_outfits: Dict[str, Dict[str, Dict[str, Any]]] = {}
    with ProcessPoolExecutor(max_workers=min(4, len(shards))) as pool:
        for sid, items_out, outfits_out, sec_s in pool.map(_run_tk_shard, shards):
            shard_items[sid] = items_out
            shard_outfits[sid] = outfits_out
            print(f"  [shard {sid:<8}] compiled {len(items_out):>3} garments in {sec_s:>6.2f}s")

    male_items = shard_items["tk_m_0"] + shard_items["tk_m_1"]
    female_items = shard_items["tk_f_0"] + shard_items["tk_f_1"]
    m_outfits = {**shard_outfits["tk_m_0"], **shard_outfits["tk_m_1"]}
    f_outfits = {**shard_outfits["tk_f_0"], **shard_outfits["tk_f_1"]}

    verify_compiled_batch([it for it in male_items if it["id"].startswith("tk_m_")], 36, "tk_m_")
    verify_compiled_batch([it for it in female_items if it["id"].startswith("tk_f_")], 36, "tk_f_")
    verify_compiled_batch([it for it in male_items if it["id"].startswith("zej2_m_")], 12, "zej2_m_")
    verify_compiled_batch([it for it in female_items if it["id"].startswith("zej2_f_")], 12, "zej2_f_")
    verify_compiled_batch([it for it in male_items if it["id"].startswith("and2_m_")], 12, "and2_m_")
    verify_compiled_batch([it for it in female_items if it["id"].startswith("and2_f_")], 12, "and2_f_")

    three_peoples = build_three_people_dicts(m_outfits, f_outfits)
    update_stage_r2_json(three_peoples, male_items, female_items)
    dt = time.perf_counter() - t0
    tot_kb = sum((GODOT_CHAR_DIR / it["glb"]).stat().st_size for it in male_items + female_items) / 1024.0
    print(
        f"[throne_kipuka_heroes_native OK] 60M + 60F = 120 (`72 tk_* + 24 zej2_* + 24 and2_*`) 1K PBR UV2 GLBs "
        f"(avg {tot_kb / 120.0:.1f} KB, total {tot_kb / 1024.0:.2f} MiB) staged -> {STAGE_R2_PATH} in {dt:.2f}s"
    )


if __name__ == "__main__":
    main()
