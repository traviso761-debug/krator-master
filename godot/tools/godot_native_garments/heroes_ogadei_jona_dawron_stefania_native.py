#!/usr/bin/env python3
"""Godot-Native 1K PBR Named Heroes Batch A (`heroes_ogadei_jona_dawron_stefania_native.py`).

Builds 4 complete M+F 1K PBR hero / ruler wardrobes (`48` rigged `.glb` + `.gshapes.bin` pieces)
and `6` bespoke 1K PBR held weapons, shields & hand props:

  1. `historians.pc_ogadei_crimson_monk` — Ogadei · Crimson Warrior-Monk (PC, M+F, male primary)
       * `ogm_{s}_crimson_headband`    : Crimson silk martial headband + central 24k gold sun-medallion & studs
       * `ogm_{s}_crimson_fur_panoply` : Crimson-magenta brocade coat with sculpted 3D golden-tan plush fur lapels
                                         & cuffs over rectangular gold kozane/shanwen bib, asymmetric Left (+X)
                                         3-tier crimson-bordered gold lamellar pauldron + X-cross leather belts
       * `ogm_{s}_gold_bracers`        : Crimson leather & rectangular gold lamellar splints + plush fur cuffs
       * `ogm_{s}_gold_tasset_skirts`  : Sleek A-line fur-bordered crimson coat-skirt revealing rectangular gold
                                         lamellar thigh-skirts & twin V-pointed crimson/gold leather pendants
       * `ogm_{s}_gold_greave_sandals` : Crimson-and-gold embossed shin-greaves & fur-trimmed open-toe sandals
       * `ogm_{s}_bow_quiver_pack`     : Curved recurve bow (with crimson silk tassel) + black-fletched quiver
       * `R`: `ogm_ogadei_crimson_sabre` (~1.02 m curved katana/sabre, +Y blade, +Z convex edge)

  2. `islanders.npc_jona_battered_isle_leader` — Jona · Leader of the Battered Isle Exiles (Ruler NPC, M+F)
       * `jon_{s}_ascetic_brows_beard` : Swept-back white temple tufts, bushy brows, mustache & pointed white beard
       * `jon_{s}_exile_mala_tunic`    : `open_torso=True` true sage-celadon (#65826c) cross-wrap tunic, thick white
                                         linen cowl, 16 dark-walnut prayer beads, flat rectangular charcoal-slate
                                         3-lame laced shoulder sode, crimson/white sashes & twin golden calabashes
       * `jon_{s}_iron_wrap_bracers`   : Rectangular charcoal-slate iron splint-plates over crisscrossed white wraps
       * `jon_{s}_exile_cropped_trousers`: Asymmetric sage-celadon lower tunic over bloused umber cropped trousers
       * `jon_{s}_white_shin_wraps`    : `open_feet=True` crisscrossed white cloth shin-puttees (bare feet!)
       * `jon_{s}_fluttering_scarf_tails`: Twin sweeping white linen scarf tails streaming behind shoulders
       * `R`: `jon_jona_crescent_ji_halberd` (~1.88 m crescent halberd + bone lug + 3-node Verlet `Tassel_0` feathers)
       * `L`: `jon_jona_mountain_blossom` (5-petaled purple-violet mountain flower held delicately in offhand)

  3. `kimr.pc_dawron_roc_snatcher` — Dawron Roc-Snatcher · Kimr Canyon Raptor-Hunter (PC, M+F)
       * STRICT KIMR LAWS: `0.00` metalness (`max(ORM[..., 2]) == 0`), `0` wood, canonical Kimr geometric glyphs!
       * `dwr_{s}_raptor_beak_crest`   : Carved golden mammoth-ivory hooked raptor-beak mask, obsidian eye-rings,
                                         black Doedicurus cheek-plates, white dread-wraps, red headband & 3-prong Roc crest
       * `dwr_{s}_osteoderm_pictograph_harness`: `open_torso=True` wide matte-black Doedicurus osteoderm chest/back
                                         & shoulder plaques with bold chalk-white Kimr stepped-mesa/kiva glyphs,
                                         thick cochineal-red sinew X-ropes & saffron Kimr glyph streamers
       * `dwr_{s}_crimson_sinew_wraps` : Cochineal-red braided sinew coils on biceps & wrists
       * `dwr_{s}_osteoderm_tasset_kilt`: Sleek charcoal hide shorts under 3 rectangular black osteoderm glyph plaques
                                         + 5 thick crimson cord tassels over crimson-bordered saffron loin-apron
       * `dwr_{s}_crimson_ankle_cords` : `open_feet=True` cochineal-red braided ankle cords (bare feet!)
       * `dwr_{s}_saffron_glyph_cape`  : Wide-flared saffron canyon-wool cloak with bold crimson Kimr frieze
       * `R`: `dwr_kimr_roc_snatcher_hook` (0 metal, 0 wood mammoth-bone haft, obsidian spear-tip & ivory Roc-gaff hook)
       * `L`: `dwr_kimr_osteoderm_talon_buckler` (0 metal, 0 wood ribbed carapace/bone stave shield & red X-lashings)

  4. `eternian.pc_heir_stefania` — Heir Stefania · Silver-Skinned Valley Survivor (PC, M+F, female primary)
       * STRICT ETERNAL STATE COLOR LAW: `0%` RED (`R > 0.28 & R > 2.35*G == 0` across every pixel!)
       * `stf_{s}_silver_bob_corruption`: Sleek silver True-Heir bob, bronze-gold cord-wrapped front locks & obsidian jaw vein
       * `stf_{s}_true_heir_haori_kozane`: Midnight-teal Imperial-gold-bordered haori over amber-ochre kosode, black/gold
                                           kozane crescent plackart, golden-saffron obi, olive R sleeve & L obsidian burst
       * `stf_{s}_corrupted_valley_claw`: Asymmetric olive R kote cuff + volcanic-black obsidian LeftForeArm with
                                           11 upward-swept jagged obsidian crystal shards & 5 razor-tipped claws!
       * `stf_{s}_hakama_kozane_tasset` : Vertically-pinstriped charcoal samurai hakama, hip-length gold-bordered haori
                                           peplum, short split cream kosode under-tabs & Right-hip kozane crescent tasset
       * `stf_{s}_mon_greaves_zori`     : Matte-black suneate shin-greaves with centered gold ring `O` mon over crisp
                                           white split-toe tabi socks & plaited straw zori sandals
       * `stf_{s}_saya_scabbard`        : Black-and-gold lacquered nodachi saya scabbard tucked through left hip obi
       * `R`: `stf_stefania_true_heir_nodachi` (~1.24 m curved single-edged nodachi, white tsuka-ito, gold tsuba, 0% red)

Writes isolated `godot/tools/godot_native_garments/out/z_heroes_ogadei_jona_dawron_stefania_manifest.json`.
"""
from __future__ import annotations

from contextlib import contextmanager
import io
import json
import math
import os
import struct
import sys
import time
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms2  # noqa: E402
import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
import make_mpfb  # noqa: E402
from garments import core  # noqa: E402
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, frame  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.limbs import limb_tube, trousers  # noqa: E402
from garments.types.footwear import boot, sandal  # noqa: E402
from garments.types.headgear import head_landmarks_exact  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402


# ===========================================================================================================
# 1. PALETTE & ON-DISK CULTURAL PATTERN BINDINGS
# ===========================================================================================================

HERO_HEX: Dict[str, str] = {
    # 1. Ogadei (`ogm_` — Historians Crimson Warrior-Monk)
    "ogm_crimson":       "#a61942",
    "ogm_crimson_deep":  "#6e0e29",
    "ogm_headband_red":  "#ad1d45",
    "ogm_gold_lame":     "#e6b83c",
    "ogm_gold_antique":  "#bf8d28",
    "ogm_tawny_fur":     "#c89b62",
    "ogm_fur_dark":      "#82592c",
    "ogm_cuir_brown":    "#542f1a",
    "ogm_belt_dark":     "#381f12",
    "ogm_cord_black":    "#1a1618",
    "ogm_ivory_collar":  "#efe9dc",
    "ogm_fletch_black":  "#1d1c20",
    # 2. Jona (`jon_` — Battered Isle Ascetic Master)
    "jon_sage_hemp":     "#65826c",
    "jon_sage_dark":     "#475e4d",
    "jon_white_linen":   "#edeae0",
    "jon_sash_white":    "#f0ede4",
    "jon_beard_white":   "#f2f0ea",
    "jon_walnut_bead":   "#593016",
    "jon_slate_iron":    "#3d434b",
    "jon_iron_dark":     "#252930",
    "jon_sash_crimson":  "#bf2824",
    "jon_gourd_yellow":  "#dfa028",
    "jon_umber_pants":   "#543c2c",
    "jon_cord_tan":      "#825838",
    # 3. Dawron (`dwr_` — Kimr Canyon Raptor-Hunter, 0.00 Metal & 0 Wood!)
    "dwr_osteoderm_blk": "#1a2028",
    "dwr_obsidian":      "#101217",
    "dwr_glyph_white":   "#f5f2ea",
    "dwr_ivory_gold":    "#d8a436",
    "dwr_mammoth_pale":  "#eae0cb",
    "dwr_cochineal_red": "#cc221d",
    "dwr_crimson_deep":  "#8a1512",
    "dwr_saffron_wool":  "#edb224",
    "dwr_dread_white":   "#ede9e0",
    "dwr_hide_charcoal": "#20242a",
    # 4. Heir Stefania (`stf_` — Eternal State True-Heir Survivor, STRICT 0% RED!)
    "stf_silver_hair":   "#b8c0cc",
    "stf_silver_shadow": "#848d9b",
    "stf_haori_teal":    "#14252e",
    "stf_haori_deep":    "#0d1920",
    "stf_heir_gold":     "#e4af2e",
    "stf_gold_bright":   "#ecc040",
    "stf_obi_saffron":   "#f0b628",
    "stf_amber_kosode":  "#cc8c2e",
    "stf_bronze_wrap":   "#966c26",
    "stf_olive_kote":    "#222a1e",
    "stf_obsidian_void": "#0c0e14",
    "stf_void_indigo":   "#1b2033",
    "stf_cream_apron":   "#dfd6be",
    "stf_hakama_slate":  "#3a3e44",
    "stf_suneate_blk":   "#14171c",
    "stf_tabi_white":    "#f0eee8",
    "stf_zori_straw":    "#d6ccb4",
}

HERO_PATTERNS: Dict[str, str] = {
    "ogm_brocade":    "historians/longsong-mandala-brocade",
    "ogm_labyrinth":  "historians/labyrinth-panel",
    "jon_weave":      "islander/weave",
    "jon_ikat":       "islander/kautoa-hinggi-ikat",
    "dwr_labyrinth":  "kimr/labyrinth",
    "dwr_kilt":       "kimr/kilt-band",
    "dwr_madder":     "kimr/madder-labyrinth-weave",
    "stf_maze":       "eternian/circuit-maze",
    "stf_ancestors":  "eternian/closed-eye-ancestor-damask",
}


def lin_c(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def sanitize_zero_red_srgb01(rgb01: np.ndarray) -> np.ndarray:
    """Guarantee STRICT 0% Red (`R > 0.28 & R > 2.35*G == 0` with wide safety margin) on all Eternian textures."""
    out = rgb01.copy()
    r = out[..., 0]
    g = out[..., 1]
    b = out[..., 2]
    warm = (r > 0.18) & (r > 1.75 * np.maximum(g, 0.012))
    if warm.any():
        out[..., 1] = np.where(warm, np.maximum(g, r * 0.72), g)
        out[..., 2] = np.where(warm, np.minimum(b, r * 0.30), b)
    return out


# ===========================================================================================================
# 2. 3D WORLD-TO-UV COORDINATE SAMPLER, MOTIFS, KIMR GLYPHS & PRISTINE Q95 PBR ENGINE
# ===========================================================================================================

def sample_part_xyz_on_uv(part: Part, sh_h: int, W: int) -> Tuple[np.ndarray, np.ndarray]:
    """Bilinearly interpolate exact 3D MakeHuman coordinates `(x, y, z)` and row-centers `(cx, cy, cz)`
    across a Part's `(sh_h, W)` UV strip (`+X=Left, -X=Right, -Y=Front, +Y=Back, +Z=Up`)."""
    P_base = np.asarray(part.P, dtype=np.float32)
    P_uv = np.concatenate([P_base, P_base[:, :1, :]], axis=1) if bool(getattr(part, "closed", False)) else P_base
    R_cnt, C_uv = P_uv.shape[:2]

    vf = np.linspace(0.0, float(max(R_cnt - 1, 1)), sh_h, dtype=np.float32)
    i0 = np.clip(np.floor(vf).astype(np.int32), 0, R_cnt - 1)
    i1 = np.clip(i0 + 1, 0, R_cnt - 1)
    tv = (vf - i0)[:, None, None]

    uf = np.linspace(0.0, float(max(C_uv - 1, 1)), W, dtype=np.float32)
    j0 = np.clip(np.floor(uf).astype(np.int32), 0, C_uv - 1)
    j1 = np.clip(j0 + 1, 0, C_uv - 1)
    tu = (uf - j0)[None, :, None]

    P_r = P_uv[i0] * (1.0 - tv) + P_uv[i1] * tv
    xyz = P_r[:, j0, :] * (1.0 - tu) + P_r[:, j1, :] * tu
    ctr_rows = P_base.mean(axis=1)
    row_ctr = (ctr_rows[i0, None, :] * (1.0 - tv) + ctr_rows[i1, None, :] * tv)
    return xyz, row_ctr


def plush_fur_pbr(sh_h: int, W: int, rep_u: float = 28.0, rep_v: float = 12.0) -> Dict[str, Any]:
    """Rich multi-tone plush golden-tan fur PBR (`#c89b62` / `#e0c18c` tips / `#7d5328` undercoat)."""
    v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
    u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
    tuft_a = np.sin(u * rep_u * 2.0 * math.pi + 1.6 * np.sin(v * rep_v * math.pi))
    tuft_b = np.cos(v * rep_v * 2.0 * math.pi + 1.4 * np.cos(u * rep_u * 1.5 * math.pi))
    fine = 0.5 + 0.5 * np.sin((u * rep_u * 5.0 + v * rep_v * 2.2) * 2.0 * math.pi)
    hgt = np.clip(0.50 + 0.24 * tuft_a + 0.16 * tuft_b + 0.18 * (fine - 0.5), 0.08, 0.98).astype(np.float32)
    c_root = lin_c("#7d5328")
    c_mid = lin_c("#c89b62")
    c_tip = lin_c("#e3c590")
    t_lo = np.clip(hgt / 0.55, 0.0, 1.0)[..., None]
    t_hi = np.clip((hgt - 0.55) / 0.42, 0.0, 1.0)[..., None]
    alb = c_root[None, None, :] * (1.0 - t_lo) + c_mid[None, None, :] * t_lo
    alb = alb * (1.0 - 0.55 * t_hi) + c_tip[None, None, :] * (0.55 * t_hi)
    return {
        "albedo_lin": alb.astype(np.float32),
        "roughness": (0.88 - 0.10 * hgt).astype(np.float32),
        "metallic": np.zeros((sh_h, W), np.float32),
        "height": hgt,
        "ao": (0.66 + 0.34 * hgt).astype(np.float32),
        "normal_strength": 4.2,
    }


def kimr_pictograph_mask(u: np.ndarray, v: np.ndarray, variant: int = 0) -> np.ndarray:
    """Bold, thick-stroke canonical Kimr stepped-mesa, kiva-labyrinth & Roc-talon geometric pictographs.
    100% geometric Tapu'at / Southwestern canyon iconography — ZERO real-world kanji or letters!
    """
    if variant == 0:
        # Two-register architectural kiva-altar & stepped-canyon grid (chest & front tasset plaques!)
        dx = np.abs(u - 0.50) * 2.0  # 0 at center -> 1 at plate edges
        # Upper register (`v in 0.08..0.46`): 3-pillared stepped canyon crown + wide crossbeam
        u_sp = (np.abs(dx) < 0.095) | (np.abs(dx - 0.44) < 0.090)
        up_vert = u_sp & (v > 0.09) & (v < 0.44)
        up_bar1 = (np.abs(v - 0.24) < 0.042) & (dx < 0.66)
        up_bar2 = (np.abs(v - 0.41) < 0.042) & (dx < 0.74)
        up_hooks = (np.abs(dx - 0.64) < 0.085) & (v > 0.14) & (v < 0.26)
        # Lower register (`v in 0.54..0.91`): bold kiva-portal arch + central totem axis & stepped terrace bars
        lo_spine = (dx < 0.095) & (v > 0.53) & (v < 0.92)
        lo_arch_top = (np.abs(v - 0.62) < 0.044) & (dx < 0.68)
        lo_arch_legs = (np.abs(dx - 0.58) < 0.092) & (v > 0.60) & (v < 0.88)
        lo_inner_bar = (np.abs(v - 0.76) < 0.040) & (dx < 0.42)
        return (up_vert | up_bar1 | up_bar2 | up_hooks | lo_spine | lo_arch_top | lo_arch_legs | lo_inner_bar).astype(np.float32)
    elif variant == 1:
        # Bold tiled stepped canyon-mesa & kiva-key frieze (for wide saffron cloak hem & shoulder streamers!)
        cu = (u * 7.0) % 1.0
        dc = np.abs(cu - 0.50) * 2.0
        top_rail = (v > 0.06) & (v < 0.18)
        bot_rail = (v > 0.82) & (v < 0.94)
        pillar = (dc < 0.16) & (v > 0.22) & (v < 0.78)
        step_hi = (np.abs(v - 0.36) < 0.065) & (dc < 0.74)
        step_lo = (np.abs(v - 0.64) < 0.065) & (dc < 0.56)
        side_drop = (np.abs(dc - 0.66) < 0.12) & (v > 0.34) & (v < 0.72)
        return (top_rail | bot_rail | pillar | step_hi | step_lo | side_drop).astype(np.float32)
    elif variant == 3:
        # Vertical stacked Kimr canyon-totem glyphs (for vertical saffron shoulder streamers!)
        cv = (v * 3.0) % 1.0
        dx = np.abs(u - 0.50) * 2.0
        border = (dx > 0.76) | (v < 0.04) | (v > 0.96)
        v_bar = (dx < 0.16) & (cv > 0.14) & (cv < 0.86)
        h_bar1 = (np.abs(cv - 0.32) < 0.085) & (dx < 0.58)
        h_bar2 = (np.abs(cv - 0.68) < 0.085) & (dx < 0.48)
        return (border | v_bar | h_bar1 | h_bar2).astype(np.float32)
    else:
        # Bold double-barred kiva-lattice & 3-prong Roc-talon glyph (for hip plaques, pauldrons & buckler!)
        dx = np.abs(u - 0.50) * 2.0
        v_mid = (dx < 0.095) & (v > 0.10) & (v < 0.90)
        v_out = (np.abs(dx - 0.46) < 0.088) & (v > 0.16) & (v < 0.84)
        h1 = (np.abs(v - 0.28) < 0.046) & (dx < 0.72)
        h2 = (np.abs(v - 0.50) < 0.048) & (dx < 0.76)
        h3 = (np.abs(v - 0.72) < 0.046) & (dx < 0.72)
        box_rim = (np.abs(dx - 0.68) < 0.075) & (v > 0.48) & (v < 0.82)
        return (v_mid | v_out | h1 | h2 | h3 | box_rim).astype(np.float32)


def shanwen_gold_lame_field(u: np.ndarray, v: np.ndarray, cols: int = 16, rows: int = 8) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Crisp rectangular `kozane`/`shanwen` gold lamellar plates with dark cord lacing pairs & embossed bosses."""
    cu = (u * cols) % 1.0
    rv = (v * rows) % 1.0
    seam_u = (cu < 0.085) | (cu > 0.915)
    seam_v = rv < 0.13
    cord_pair = ((np.abs(cu - 0.30) < 0.065) | (np.abs(cu - 0.70) < 0.065)) & (rv < 0.34)
    boss = np.hypot((cu - 0.50) / 0.15, (rv - 0.60) / 0.17) < 1.0
    is_cord = cord_pair | seam_v | seam_u
    bevel = np.clip(np.minimum(np.minimum(cu, 1.0 - cu) / 0.16, rv / 0.20), 0.0, 1.0)
    hgt = np.where(
        cord_pair, 0.76,
        np.where(seam_u | seam_v, 0.14, np.where(boss, 0.90, 0.42 + 0.34 * bevel * (0.65 + 0.35 * rv))),
    ).astype(np.float32)
    ao = np.where(seam_u | seam_v, 0.52, np.where(cord_pair, 0.74, 0.92 + 0.08 * bevel)).astype(np.float32)
    return hgt, is_cord, ao


_PRISTINE_PBR_CACHE: Dict[str, Tuple[np.ndarray, np.ndarray, np.ndarray]] = {}


@contextmanager
def hero_pbr_hook():
    """Extend `gnat.synthesize_godot_native_pbr_atlas` in-memory to support `Part.custom_pbr_fn`,
    Kimr `0.00` metalness enforcement, Eternian `0%` red sanitization, and pristine Q95 caching."""
    orig_synth = gnat.synthesize_godot_native_pbr_atlas

    def _wrapped(parts, lens, share, base_albedo_lin, ao_3d_512=None, culture=""):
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
            fn: Optional[Callable[[int, int], Dict[str, Any]]] = getattr(p, "custom_pbr_fn", None)
            if fn is not None:
                touched = True
                res = fn(sh_h, W)
                alb[y0:y0 + sh_h] = np.clip(res["albedo_lin"].astype(np.float32), 0.0, 1.0)
                rgh_1k[y0:y0 + sh_h] = np.clip(res["roughness"].astype(np.float32), 0.08, 0.96)
                met_1k[y0:y0 + sh_h] = np.clip(res["metallic"].astype(np.float32), 0.0, 1.0)
                ao_1k[y0:y0 + sh_h] = np.clip(ao_1k[y0:y0 + sh_h] * res["ao"].astype(np.float32), 0.25, 1.0)
                c_nrm = gnat._sobel_height_to_normal(res["height"].astype(np.float32), strength=float(res.get("normal_strength", 3.4)))
                nrm_xyz[y0:y0 + sh_h] = gnat._blend_rnm(nrm_xyz[y0:y0 + sh_h], c_nrm, float(res.get("normal_blend", 0.88)))
            y0 = min(H - 1, y0 + sh_h)

        if culture.lower() == "kimr":
            met_1k[:] = 0.0
            touched = True
        if culture.lower() == "eternian":
            srgb = np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2)
            alb = np.power(np.clip(sanitize_zero_red_srgb01(srgb), 0.0, 1.0), 2.2).astype(np.float32)
            touched = True

        if touched:
            ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
            rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
            met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
            if culture.lower() == "kimr":
                met_512[:] = 0.0
            orm_rgb = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])
            nrm_rgb01 = np.clip(nrm_xyz * 0.5 + 0.5, 0.0, 1.0)
            mip_lo, mip_hi = gnat._compute_normal_mip_variance(nrm_xyz)
            meta["mip_var_lo"] = mip_lo
            meta["mip_var_hi"] = mip_hi

        srgb_out = np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2)
        if culture.lower() == "eternian":
            srgb_out = sanitize_zero_red_srgb01(srgb_out)
        _PRISTINE_PBR_CACHE["last"] = (
            np.rint(np.clip(srgb_out, 0.0, 1.0) * 255.0).astype(np.uint8),
            np.rint(np.clip(orm_rgb, 0.0, 1.0) * 255.0).astype(np.uint8),
            np.rint(np.clip(nrm_rgb01, 0.0, 1.0) * 255.0).astype(np.uint8),
        )
        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    gnat.synthesize_godot_native_pbr_atlas = _wrapped
    try:
        yield
    finally:
        gnat.synthesize_godot_native_pbr_atlas = orig_synth
        _PRISTINE_PBR_CACHE.clear()


# ===========================================================================================================
# 3. GLB POST-PROCESSORS (PRISTINE 1K JPEG Q95, ZERO-METAL, ZERO-RED, HEAD-WEIGHT STRIPPING)
# ===========================================================================================================

def _rewrite_glb_blobs(glb_path: Path, j: Dict[str, Any], b: bytes, blobs: Dict[int, bytes]) -> None:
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


def strip_non_head_bone_weights(glb_path: Path, slot: str) -> None:
    if slot == "head":
        return
    j, b = glbio.read_glb(glb_path.read_bytes())
    if not j.get("skins"):
        return
    skin = j["skins"][0]
    jnames = [j["nodes"][k].get("name", "").split(":")[-1] for k in skin["joints"]]
    if "Head" not in jnames or "Spine2" not in jnames:
        return
    head_idx = jnames.index("Head")
    sp2_idx = jnames.index("Spine2")
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    JJ = glbio.accessor(j, b, at["JOINTS_0"]).copy()
    w_acc = j["accessors"][at["WEIGHTS_0"]]
    WW_raw = glbio.accessor(j, b, at["WEIGHTS_0"]).copy()
    has_head = (JJ == head_idx) & (WW_raw > 0)
    if not has_head.any():
        return
    is_u8 = (w_acc.get("componentType") == 5121)
    WW = WW_raw.astype(np.float32) / (255.0 if is_u8 else 1.0)
    for r_i in np.nonzero(has_head.any(axis=1))[0]:
        add_sp2 = 0.0
        for c_i in range(4):
            if int(JJ[r_i, c_i]) == head_idx and WW[r_i, c_i] > 0.0:
                add_sp2 += float(WW[r_i, c_i])
                WW[r_i, c_i] = 0.0
                JJ[r_i, c_i] = sp2_idx
        sp2_cols = [c_i for c_i in range(4) if int(JJ[r_i, c_i]) == sp2_idx]
        if sp2_cols:
            tot = add_sp2 + sum(float(WW[r_i, c_i]) for c_i in sp2_cols)
            for c_i in sp2_cols:
                WW[r_i, c_i] = 0.0
            WW[r_i, sp2_cols[0]] = tot
        else:
            mc = int(np.argmin(WW[r_i]))
            JJ[r_i, mc] = sp2_idx
            WW[r_i, mc] = add_sp2
    WW /= np.maximum(WW.sum(axis=1, keepdims=True), 1e-6)
    blobs: Dict[int, bytes] = {}
    j_bv = j["accessors"][at["JOINTS_0"]]["bufferView"]
    blobs[j_bv] = np.ascontiguousarray(JJ.astype(np.uint16 if j["accessors"][at["JOINTS_0"]]["componentType"] == 5123 else np.uint8)).tobytes()
    w_bv = w_acc["bufferView"]
    if is_u8:
        W_i = np.clip(np.rint(WW * 255.0), 0, 255).astype(np.int32)
        diff_w = 255 - W_i.sum(axis=1)
        max_c = np.argmax(W_i, axis=1)
        W_i[np.arange(len(W_i)), max_c] = np.clip(W_i[np.arange(len(W_i)), max_c] + diff_w, 0, 255)
        blobs[w_bv] = np.ascontiguousarray(W_i.astype(np.uint8)).tobytes()
    else:
        blobs[w_bv] = np.ascontiguousarray(WW.astype(np.float32)).tobytes()
    _rewrite_glb_blobs(glb_path, j, b, blobs)


def finalize_garment_glb_specs(glb_path: Path, zero_metal: bool = False, zero_red: bool = False) -> None:
    """Write pristine `1024x1024` JPEG Q95 Albedo/Normal + `512x512` ORM (no Q88 blur!), plus Kimr `B==0` & Stefania `0` red."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    blobs: Dict[int, bytes] = {}
    changed = False
    cached = _PRISTINE_PBR_CACHE.get("last")

    if zero_metal:
        for mat in j.get("materials", []):
            pbr = mat.get("pbrMetallicRoughness")
            if isinstance(pbr, dict) and float(pbr.get("metallicFactor", 1.0)) != 0.0:
                pbr["metallicFactor"] = 0.0
                changed = True

    for im_meta in j.get("images", []):
        ibv = im_meta["bufferView"]
        bv = j["bufferViews"][ibv]
        raw = bytes(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])
        nm = str(im_meta.get("name", ""))

        if nm.endswith("_orm"):
            if cached is not None and cached[1].shape[:2] == (512, 512):
                arr = cached[1].copy()
            else:
                pil_orm = Image.open(io.BytesIO(raw)).convert("RGB")
                if pil_orm.size != (512, 512):
                    pil_orm = pil_orm.resize((512, 512), Image.LANCZOS)
                arr = np.asarray(pil_orm, dtype=np.uint8).copy()

            if zero_metal:
                arr[..., 2] = 0
                q_im = Image.fromarray(arr, "RGB").quantize(colors=64, method=Image.FASTOCTREE, dither=Image.NONE)
                pal = list(q_im.getpalette() or [])
                for i_p in range(len(pal) // 3):
                    pal[3 * i_p + 2] = 0
                q_im.putpalette(pal)
                buf = io.BytesIO()
                q_im.save(buf, "PNG", optimize=True)
                blobs[ibv] = buf.getvalue()
                im_meta["mimeType"] = "image/png"
                changed = True
            else:
                buf = io.BytesIO()
                Image.fromarray(arr, "RGB").save(buf, "JPEG", quality=95, subsampling=0, optimize=True)
                blobs[ibv] = buf.getvalue()
                im_meta["mimeType"] = "image/jpeg"
                changed = True
        elif nm.endswith("_albedo") and im_meta.get("mimeType") != "image/png":
            if cached is not None and cached[0].shape[:2] == (1024, 1024):
                arr_a = cached[0].copy()
            else:
                pil_a = Image.open(io.BytesIO(raw)).convert("RGB").resize((1024, 1024), Image.LANCZOS)
                arr_a = np.asarray(pil_a, dtype=np.uint8).copy()
            if zero_red:
                clean01 = sanitize_zero_red_srgb01(arr_a.astype(np.float32) / 255.0)
                arr_a = np.rint(clean01 * 255.0).astype(np.uint8)
            buf = io.BytesIO()
            Image.fromarray(arr_a, "RGB").save(buf, "JPEG", quality=95, subsampling=0 if zero_red else 1, optimize=True)
            blobs[ibv] = buf.getvalue()
            im_meta["mimeType"] = "image/jpeg"
            changed = True
        elif nm.endswith("_normal"):
            if cached is not None and cached[2].shape[:2] == (1024, 1024):
                arr_n = cached[2]
            else:
                pil_n = Image.open(io.BytesIO(raw)).convert("RGB").resize((1024, 1024), Image.LANCZOS)
                arr_n = np.asarray(pil_n, dtype=np.uint8)
            buf = io.BytesIO()
            Image.fromarray(arr_n, "RGB").save(buf, "JPEG", quality=95, subsampling=1, optimize=True)
            blobs[ibv] = buf.getvalue()
            im_meta["mimeType"] = "image/jpeg"
            changed = True
        else:
            pil = Image.open(io.BytesIO(raw)).convert("RGB")
            if pil.size != (1024, 1024) or im_meta.get("mimeType") != "image/jpeg":
                pil = pil.resize((1024, 1024), Image.LANCZOS)
                buf = io.BytesIO()
                pil.save(buf, "JPEG", quality=95, subsampling=0 if zero_red else 1, optimize=True)
                blobs[ibv] = buf.getvalue()
                im_meta["mimeType"] = "image/jpeg"
                changed = True

    if changed:
        _rewrite_glb_blobs(glb_path, j, b, blobs)


def compile_hero_piece(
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
    flat_pts = gnat._flatten_parts(parts)
    # Ensure every solidified double-wall armor plate has slightly smaller inner-wall area than outer-wall area
    # so `core.py` outward-normal voting (`vote > 0`) NEVER flips a thin flat armor plaque inside-out!
    for pt in flat_pts:
        if (
            getattr(pt, "P", None) is not None
            and pt.P.ndim == 3
            and bool(getattr(pt, "closed", False))
            and pt.P.shape[1] >= 8
            and pt.P.shape[1] % 2 == 0
            and any(k in str(getattr(pt, "name", "")).lower() for k in ("chest", "plack", "sode", "splint", "osteoderm", "kozane", "pauldron", "tasset", "lame", "cop"))
        ):
            c_half = pt.P.shape[1] // 2
            ctr_p = pt.P[:, :c_half, :].mean(axis=(0, 1), keepdims=True)
            pt.P[:, c_half:, :] = ctr_p + 0.94 * (pt.P[:, c_half:, :] - ctr_p)

    if slot not in ("head", "back"):
        z_cap = float(core.TOP) - 0.010
        for pt in flat_pts:
            if getattr(pt, "P", None) is not None:
                rj = getattr(pt, "rigid_joint", None)
                lim_x = 0.105 if rj in ("LeftShoulder", "RightShoulder", "LeftArm", "RightArm") else 0.115
                med = np.abs(pt.P[..., 0]) <= lim_x
                pt.P[..., 2] = np.where(med & (pt.P[..., 2] > z_cap), z_cap, pt.P[..., 2])

    if cid == "kimr":
        for pt in flat_pts:
            pnt = dict(getattr(pt, "paint", None) or {})
            fab = str(pnt.get("fabric") or "cloth.wool").lower()
            if fab.startswith("metal.") or any(m in fab for m in ("steel", "bronze", "iron", "gold", "brass")):
                pnt["fabric"] = "armor.osteoderm.scute"
            pt.paint = pnt
            pbr_d = dict(getattr(pt, "pbr", None) or {})
            pbr_d["metallic"] = 0.0
            pbr_d["disable_auto_band_metal"] = True
            pt.pbr = pbr_d

    _PRISTINE_PBR_CACHE.pop("last", None)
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
    glb_p = GODOT_CHAR_DIR / ent["glb"]
    strip_non_head_bone_weights(glb_p, slot)
    finalize_garment_glb_specs(glb_p, zero_metal=(cid == "kimr"), zero_red=(cid == "eternian"))
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
    if open_feet:
        ent["open_feet"] = True
    return ent


# ===========================================================================================================
# 4. GEOMETRY HELPERS (RIBBONS, PLUSH FUR BOLSTERS, SWEPT TUBES, CAPE CONFORMING, 1K PBR PROPS)
# ===========================================================================================================

def ribbon_strip(
    name: str,
    pts_center: Sequence[Sequence[float]],
    widths: Sequence[float],
    normal_hint: Sequence[float],
    paint: Any,
    rigid_joint: Optional[str] = None,
    role: str = "band",
    thick: float = 0.0038,
) -> Part:
    c_arr = np.asarray(pts_center, dtype=np.float64)
    n_h = np.asarray(normal_hint, dtype=np.float64)
    n_h /= max(float(np.linalg.norm(n_h)), 1e-8)
    Rn = len(c_arr)
    Q = np.zeros((Rn, 6, 3), dtype=np.float64)
    for i in range(Rn):
        tang = (c_arr[1] - c_arr[0]) if i == 0 else ((c_arr[-1] - c_arr[-2]) if i == Rn - 1 else (c_arr[i + 1] - c_arr[i - 1]))
        tang /= max(float(np.linalg.norm(tang)), 1e-8)
        side = np.cross(n_h, tang)
        side = (side / float(np.linalg.norm(side))) if float(np.linalg.norm(side)) >= 1e-5 else np.array([1.0, 0.0, 0.0])
        out = np.cross(tang, side)
        out /= max(float(np.linalg.norm(out)), 1e-8)
        if float(np.dot(out, n_h)) < 0.0:
            out = -out
        hw = 0.5 * float(widths[i])
        p = c_arr[i]
        Q[i, 0] = p - side * hw + out * (0.5 * thick)
        Q[i, 1] = p + out * (0.75 * thick)
        Q[i, 2] = p + side * hw + out * (0.5 * thick)
        Q[i, 3] = p + side * hw - out * (0.5 * thick)
        Q[i, 4] = p - out * (0.75 * thick)
        Q[i, 5] = p - side * hw - out * (0.5 * thick)
    pt = Part(name, Q, True, ["body"] * Rn, paint, rigid_joint=rigid_joint, role=role)
    pt.no_conform = True
    return pt


def sculpted_fur_bolster(
    name: str,
    pts_center: Sequence[Sequence[float]],
    rx: float,
    ry: float,
    paint: Any,
    rigid_joint: Optional[str] = None,
    role: str = "band",
    n_seg: int = 12,
    rep_v: float = 10.0,
) -> Part:
    """3D tufted plush fur trim tube with scalloped fur-lock silhouette modulation."""
    pts = np.asarray(pts_center, dtype=np.float64)
    Rn = len(pts)
    Q = np.zeros((Rn, n_seg, 3), dtype=np.float64)
    prev_n = np.array([0.0, -1.0, 0.0], dtype=np.float64)
    for i in range(Rn):
        tang = (pts[1] - pts[0]) if i == 0 else ((pts[-1] - pts[-2]) if i == Rn - 1 else (pts[i + 1] - pts[i - 1]))
        tang /= max(float(np.linalg.norm(tang)), 1e-8)
        n_v = prev_n - tang * float(np.dot(prev_n, tang))
        if float(np.linalg.norm(n_v)) < 1e-5:
            n_v = np.cross(tang, np.array([1.0, 0.0, 0.0]))
        n_v /= max(float(np.linalg.norm(n_v)), 1e-8)
        b_v = np.cross(tang, n_v)
        b_v /= max(float(np.linalg.norm(b_v)), 1e-8)
        prev_n = n_v
        taper = 0.45 if i in (0, Rn - 1) else 1.0
        tuft_r = 1.0 + 0.14 * math.sin(i * 2.3)
        for j in range(n_seg):
            ang = j * (2.0 * math.pi / n_seg)
            tuft_c = 1.0 + 0.12 * math.cos(ang * 4.0 + i * 1.4)
            Q[i, j] = pts[i] + n_v * (math.cos(ang) * rx * taper * tuft_r * tuft_c) + b_v * (math.sin(ang) * ry * taper * tuft_r * tuft_c)
    pt = Part(name, Q, True, ["body"] * Rn, paint, rigid_joint=rigid_joint, role=role)
    pt.no_conform = True
    pt.pbr = {"fur": "plush", "roughness": 0.85, "metallic": 0.0}
    pt.custom_pbr_fn = lambda sh_h, W: plush_fur_pbr(sh_h, W, rep_u=14.0, rep_v=rep_v)
    return pt


def build_outside_in_face_grid(
    f_top: float,
    f_bot: float,
    az_max: float = 0.44 * math.pi,
    rows: int = 14,
    cols: int = 25,
    clearance: float = 0.019,
    nose_ridge: float = 0.010,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray, np.ndarray, float]:
    a, b, up, bk, left, f_nose, f_eyes, f_brow, f_crown, _ = head_landmarks_exact()
    a_s = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    b_s = np.array([0.0, float(b[1]), float(b[2])], dtype=np.float64)
    h_ab = float(np.linalg.norm(b_s - a_s))
    up_u = (b_s - a_s) / max(h_ab, 1e-6)
    fwd = np.array([0.0, -1.0, 0.0], dtype=np.float64)
    rgt = np.array([1.0, 0.0, 0.0], dtype=np.float64)

    Q = np.zeros((rows, cols, 3), dtype=np.float64)
    angs = np.linspace(-az_max, az_max, cols)
    for ri in range(rows):
        vf = ri / float(max(rows - 1, 1))
        f_cur = f_top * (1.0 - vf) + f_bot * vf
        c_ax = a_s + up_u * (f_cur * h_ab)
        for cj, az in enumerate(angs):
            d_r = fwd * math.cos(az) + rgt * math.sin(az)
            t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30)
            r_sk = (0.30 - float(t_in)) if (t_in is not None and 0.035 < (0.30 - float(t_in)) < 0.190) else 0.098
            n_boost = nose_ridge * math.exp(-((az / 0.18) ** 2)) * math.exp(-(((f_cur - f_nose) / 0.18) ** 2))
            Q[ri, cj] = c_ax + d_r * (r_sk + clearance + n_boost)
    return Q, a_s, up_u, fwd, rgt, left, h_ab


def conform_cape_behind_garments(mp: Part, host_ents: Sequence[Optional[Dict[str, Any]]], margin: float = 0.022) -> None:
    chunks = []
    for ent in host_ents:
        if ent is None or "glb" not in ent:
            continue
        gp = GODOT_CHAR_DIR / ent["glb"]
        if not gp.exists():
            continue
        gj, gb = glbio.read_glb(gp.read_bytes())
        pr = gj["meshes"][0]["primitives"][0]
        Pg = arms2.from_gl(glbio.accessor(gj, gb, pr["attributes"]["POSITION"]).astype(np.float64))
        Tg = glbio.accessor(gj, gb, pr["indices"]).reshape(-1, 3)
        va, vb, vc = Pg[Tg[:, 0]], Pg[Tg[:, 1]], Pg[Tg[:, 2]]
        surf = np.vstack([Pg, (va + vb + vc) / 3.0, 0.5 * (va + vb), 0.5 * (vb + vc), 0.5 * (vc + va)])
        bk = surf[(surf[:, 1] > 0.015) & (np.abs(surf[:, 0]) <= 0.42)]
        if len(bk):
            chunks.append(bk)
    if not chunks:
        return
    bk_all = np.vstack(chunks)
    R_m, C_m = mp.P.shape[:2]
    for ri in range(4, R_m):
        ramp = min(1.0, (ri - 3) / 5.0)
        y_req = mp.P[ri, :, 1].copy()
        for cj in range(C_m):
            px, py, pz = float(mp.P[ri, cj, 0]), float(mp.P[ri, cj, 1]), float(mp.P[ri, cj, 2])
            near = bk_all[(np.abs(bk_all[:, 0] - px) <= 0.048) & (np.abs(bk_all[:, 2] - pz) <= 0.036)]
            if len(near):
                tgt_y = float(np.percentile(near[:, 1], 96)) + float(margin)
                y_req[cj] = max(py, py * (1.0 - ramp) + tgt_y * ramp)
        if C_m >= 5:
            y_sm = y_req.copy()
            y_sm[1:-1] = 0.50 * y_req[1:-1] + 0.25 * (y_req[:-2] + y_req[2:])
            y_req = np.maximum(y_req, y_sm)
        y_req = np.maximum(y_req, mp.P[ri - 1, :, 1] + 0.0008)
        mp.P[ri, :, 1] = y_req


def add_swept_tube(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Tuple[float, float, float]],
    radii: Sequence[Tuple[float, float]],
    mat_slot: int = 0,
    n_seg: int = 14,
    cap_ends: bool = True,
) -> None:
    pts_c = np.asarray(spine_pts, dtype=np.float64)
    r_arr = np.asarray(radii, dtype=np.float64)
    if cap_ends:
        t0 = pts_c[1] - pts_c[0]
        t0 /= max(float(np.linalg.norm(t0)), 1e-9)
        t1 = pts_c[-1] - pts_c[-2]
        t1 /= max(float(np.linalg.norm(t1)), 1e-9)
        pts_c = np.vstack([pts_c[0] - t0 * 0.002, pts_c, pts_c[-1] + t1 * 0.002])
        r_arr = np.vstack([[r_arr[0] * 0.04], r_arr, [r_arr[-1] * 0.04]])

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
        rn, rb = float(r_arr[i, 0]), float(r_arr[i, 1])
        vc = i / float(max(R_n - 1, 1))
        for j in range(C_n):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn) + b_vec * (math.sin(ang) * rb)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def export_hero_prop_glb(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
    zero_metal: bool = False,
    zero_red: bool = False,
) -> Dict[str, Any]:
    """Export 1K JPEG Q95 Albedo/Normal + 512x512 ORM prop `.glb` with optional 3-node Verlet `Tassel_0 -> Tassel_0_tip`."""
    out_dir = GODOT_CHAR_DIR / "pieces" / "props"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / f"{prop_id}.glb"

    n_slots = max(1, len(slot_materials))
    H = W = 1024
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
        custom_fn = sm.get("custom_band_fn")
        if custom_fn is not None:
            res = custom_fn(sh, W)
            alb[y0:y1] = np.clip(res["albedo_lin"], 0.0, 1.0)
            ao_1k[y0:y1] = np.clip(res["ao"], 0.25, 1.0)
            rgh_1k[y0:y1] = np.clip(res["roughness"], 0.08, 0.96)
            met_1k[y0:y1] = 0.0 if zero_metal else np.clip(res["metallic"], 0.0, 1.0)
            nrm_s = gnat._sobel_height_to_normal(res["height"].astype(np.float32), float(res.get("normal_strength", 3.0)))
            nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)
        else:
            col_lin = np.asarray(gnat.srgb_hex_to_lin(sm["color"]) if isinstance(sm["color"], str) else sm["color"], dtype=np.float32)
            met = 0.0 if zero_metal else float(sm.get("metallic", 0.0))
            rgh = float(sm.get("roughness", 0.52))
            relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else ""))
            hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.25, 0.35)
            nrm_s = gnat._sobel_height_to_normal(hgt_s, 2.8)
            alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)
            alb[y0:y1] = alb_s
            ao_1k[y0:y1] = ao_s
            rgh_1k[y0:y1] = rgh
            met_1k[y0:y1] = met
            nrm[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

    if zero_red:
        srgb_a = np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2)
        alb = np.power(np.clip(sanitize_zero_red_srgb01(srgb_a), 0.0, 1.0), 2.2).astype(np.float32)

    ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
    rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
    met_512 = np.zeros((512, 512), dtype=np.float32) if zero_metal else (
        0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
    )
    orm_512 = np.dstack([np.clip(ao_512, 0.0, 1.0), np.clip(rgh_512, 0.06, 1.0), np.clip(met_512, 0.0, 1.0)])

    bvs: List[Dict[str, Any]] = []
    accs: List[Dict[str, Any]] = []
    blobs: List[bytes] = []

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

    def _emit_mesh_obj(m_obj: gnat.NativePropMesh, m_name: str) -> Dict[str, Any]:
        P_all = np.concatenate(m_obj.P, axis=0).astype(np.float32)
        N_all = np.concatenate(m_obj.N, axis=0).astype(np.float32)
        UV_raw = np.concatenate(m_obj.UV, axis=0).astype(np.float32)
        UV2_all = np.concatenate(m_obj.UV2, axis=0).astype(np.float32)
        M_all = np.concatenate(m_obj.MAT_ID, axis=0)
        T_all = np.concatenate(m_obj.T, axis=0).astype(np.uint16)

        UV_all = UV_raw.copy()
        for si in range(n_slots):
            mask = M_all == si
            v0 = (si * band_h + 2.0) / H
            v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 2.0) / H
            UV_all[mask, 1] = v0 + np.clip(UV_raw[mask, 1], 0.0, 1.0) * (v1 - v0)

        TAN_all = gnat.compute_lengyel_tangents(P_all, N_all, UV_all, T_all.astype(np.int32))
        return {
            "name": m_name,
            "primitives": [{
                "attributes": {
                    "POSITION": _put_arr(P_all, 5126, "VEC3", 34962, minmax=True),
                    "NORMAL": _put_arr(N_all, 5126, "VEC3", 34962),
                    "TANGENT": _put_arr(TAN_all, 5126, "VEC4", 34962),
                    "TEXCOORD_0": _put_arr(UV_all, 5126, "VEC2", 34962),
                    "TEXCOORD_1": _put_arr(UV2_all, 5126, "VEC2", 34962),
                },
                "indices": _put_arr(T_all.reshape(-1), 5123, "SCALAR", 34963),
                "material": 0,
            }],
        }

    gltf_meshes = [_emit_mesh_obj(mesh, prop_id)]
    if tassel_spec is not None:
        sock_xyz, l1_v, l2_v, m_t1, m_t2 = tassel_spec
        gltf_meshes.append(_emit_mesh_obj(m_t1, "Tassel_0"))
        gltf_meshes.append(_emit_mesh_obj(m_t2, "Tassel_0_tip"))
        gltf_nodes: List[Dict[str, Any]] = [
            {"name": prop_id, "mesh": 0, "children": [1]},
            {"name": "Tassel_0", "mesh": 1, "translation": [round(float(x), 4) for x in sock_xyz], "children": [2], "extras": {"l1": round(float(l1_v), 4), "l2": round(float(l2_v), 4)}},
            {"name": "Tassel_0_tip", "mesh": 2, "translation": [0.0, 0.0, round(float(l1_v), 4)]},
        ]
    else:
        gltf_nodes = [{"name": prop_id, "mesh": 0}]

    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []

    def _put_img_bytes(raw: bytes, mime: str, tag: str) -> int:
        bv_i = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw)})
        blobs.append(raw)
        im_i = len(images)
        images.append({"bufferView": bv_i, "mimeType": mime, "name": f"{prop_id}_{tag}"})
        tx_i = len(textures)
        textures.append({"sampler": 0, "source": im_i})
        return tx_i

    alb_srgb = np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2)
    if zero_red:
        alb_srgb = sanitize_zero_red_srgb01(alb_srgb)
    alb_buf = io.BytesIO()
    Image.fromarray(np.rint(alb_srgb * 255.0).astype(np.uint8), "RGB").save(
        alb_buf, "JPEG", quality=95, subsampling=0 if zero_red else 1, optimize=True
    )
    tx_alb = _put_img_bytes(alb_buf.getvalue(), "image/jpeg", "alb")

    orm_u8 = np.rint(np.clip(orm_512, 0.0, 1.0) * 255.0).astype(np.uint8)
    orm_buf = io.BytesIO()
    if zero_metal:
        orm_u8[..., 2] = 0
        q_im = Image.fromarray(orm_u8, "RGB").quantize(colors=64, method=Image.FASTOCTREE, dither=Image.NONE)
        pal = list(q_im.getpalette() or [])
        for i_p in range(len(pal) // 3):
            pal[3 * i_p + 2] = 0
        q_im.putpalette(pal)
        q_im.save(orm_buf, "PNG", optimize=True)
        tx_orm = _put_img_bytes(orm_buf.getvalue(), "image/png", "orm")
    else:
        Image.fromarray(orm_u8, "RGB").save(orm_buf, "JPEG", quality=95, subsampling=0, optimize=True)
        tx_orm = _put_img_bytes(orm_buf.getvalue(), "image/jpeg", "orm")

    nrm_buf = io.BytesIO()
    Image.fromarray(np.rint(np.clip(nrm, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(
        nrm_buf, "JPEG", quality=95, subsampling=1, optimize=True
    )
    tx_nrm = _put_img_bytes(nrm_buf.getvalue(), "image/jpeg", "nrm")

    mat_def: Dict[str, Any] = {
        "name": prop_id,
        "doubleSided": True,
        "pbrMetallicRoughness": {
            "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
            "baseColorTexture": {"index": tx_alb},
            "metallicFactor": 0.0 if zero_metal else 1.0,
            "roughnessFactor": 1.0,
            "metallicRoughnessTexture": {"index": tx_orm},
        },
        "occlusionTexture": {"index": tx_orm, "strength": 0.90},
        "normalTexture": {"index": tx_nrm, "scale": 0.90},
    }

    off = 0
    packed_parts: List[bytes] = []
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
        "asset": {"version": "2.0", "generator": "Krator Godot-Native Hero Prop Compiler v2"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": gltf_nodes,
        "meshes": gltf_meshes,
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

    rec = dict(prop_meta)
    rec["id"] = prop_id
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["godot_native"] = True
    return rec


# ===========================================================================================================
# 5. BESPOKE 1K PBR PROPS FOR ALL 4 HEROES (6 PROPS TOTAL)
# ===========================================================================================================

def build_all_hero_props() -> List[Dict[str, Any]]:
    props: List[Dict[str, Any]] = []

    # -------------------------------------------------------------------------------------------------------
    # 1. Ogadei's Curved Crimson-Monk Sabre (`ogm_ogadei_crimson_sabre`, ~1.02 m, +Y blade, +Z convex edge!)
    # -------------------------------------------------------------------------------------------------------
    m_og = gnat.NativePropMesh()
    # Chased 24k gold pommel cap (`kashira`: y = -0.224 .. -0.192) + central grip menuki ring
    m_og.add_lathe([(-0.224, 0.004, 0.006), (-0.216, 0.014, 0.021), (-0.192, 0.0135, 0.020)], n_seg=16, mat_slot=0)
    # Diamond-wrapped black silk tsuka hilt (`y = -0.192 .. +0.024`)
    m_og.add_lathe([(-0.192, 0.012, 0.0185), (-0.084, 0.0128, 0.0192), (0.024, 0.0132, 0.020)], n_seg=16, mat_slot=1)
    # Ornate chased circular gold lotus tsuba guard (`y = +0.024 .. +0.036, r = 0.046`) + seppa & gold habaki
    m_og.add_lathe([(0.022, 0.016), (0.025, 0.046), (0.034, 0.046), (0.037, 0.016)], n_seg=28, mat_slot=0)
    m_og.add_box((0.0, 0.050, 0.002), (0.0068, 0.015, 0.0175), mat_slot=0, bevel=0.002)
    # Single-edged curved katana/sabre blade (`y = +0.060 .. +0.805`, convex cutting belly faces `+Z` knuckles!)
    sabre_stations = []
    for k in range(17):
        t = k / 16.0
        yv = 0.060 + 0.745 * t
        zc = 0.004 + 0.010 * math.sin(math.pi * t) - 0.038 * (t ** 2.15)
        wz = (0.034 - 0.008 * t) * (1.0 if t < 0.88 else max(0.06, (1.0 - t) / 0.12))
        tx = 0.0044 * (1.0 - 0.52 * t) * (1.0 if t < 0.92 else 0.35)
        sabre_stations.append((yv, zc, wz, tx))
    m_og.add_blade(sabre_stations, mat_slot=2)

    def _ogm_gold_band(sh: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        petals = 0.5 + 0.5 * np.cos(u * 12.0 * 2.0 * math.pi) * np.sin(v * 3.0 * math.pi)
        c_hi = lin_c("#f0c246")
        c_lo = lin_c("#b58420")
        alb = c_lo[None, None, :] * (1.0 - 0.72 * petals[..., None]) + c_hi[None, None, :] * (0.72 * petals[..., None])
        return {
            "albedo_lin": alb,
            "roughness": (0.20 + 0.10 * (1.0 - petals)).astype(np.float32),
            "metallic": np.full((sh, W), 0.96, np.float32),
            "height": (0.38 + 0.45 * petals).astype(np.float32),
            "ao": (0.78 + 0.22 * petals).astype(np.float32),
        }

    def _tsuka_band(sh: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        d1 = np.abs(((u * 8.0 + v * 12.0) % 1.0) - 0.5) * 2.0
        d2 = np.abs(((u * 8.0 - v * 12.0) % 1.0) - 0.5) * 2.0
        wrap = (d1 < 0.38) | (d2 < 0.38)
        menuki = (~wrap) & (np.abs(v - 0.50) < 0.12)
        c_blk = lin_c("#16151a")
        c_ray = lin_c("#a61942")
        c_gld = lin_c("#e6b83c")
        alb = np.where(wrap[..., None], c_blk[None, None, :], np.where(menuki[..., None], c_gld[None, None, :], c_ray[None, None, :]))
        return {
            "albedo_lin": alb,
            "roughness": np.where(wrap, 0.68, np.where(menuki, 0.22, 0.38)).astype(np.float32),
            "metallic": np.where(menuki, 0.94, 0.0).astype(np.float32),
            "height": np.where(wrap, 0.78, np.where(menuki, 0.62, 0.28)).astype(np.float32),
            "ao": np.where(wrap, 0.94, 0.68).astype(np.float32),
        }

    props.append(export_hero_prop_glb(
        "ogm_ogadei_crimson_sabre",
        m_og,
        [
            {"custom_band_fn": _ogm_gold_band},
            {"custom_band_fn": _tsuka_band},
            {"color": "#dce2ec", "roughness": 0.18, "metallic": 0.96},
        ],
        {
            "label": "Ogadei's Gold-Tsuba Crimson Monk Sabre",
            "hand": "R",
            "kind": "scimitar",
            "grip": "fist",
            "people": "historians",
            "culture_label": "Historians",
            "subset": "Named Heroes Batch A",
            "blade": [0.06, 0.805],
            "support": [0.0, -0.10, 0.0, 0.0, -0.10, 0.0],
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # 2. Jona's Crescent Ji Halberd (`jon_jona_crescent_ji_halberd`, ~1.88 m + 3-node Verlet `Tassel_0`!)
    # -------------------------------------------------------------------------------------------------------
    m_ji = gnat.NativePropMesh()
    m_ji.add_lathe([(-0.66, 0.004), (-0.64, 0.0155), (-0.08, 0.0148), (0.34, 0.0148), (0.72, 0.0152)], n_seg=14, mat_slot=0)
    for y_lo, y_hi in ((-0.06, 0.16), (0.58, 0.65), (0.79, 0.85)):
        m_ji.add_lathe([(y_lo, 0.0168), (0.5 * (y_lo + y_hi), 0.0172), (y_hi, 0.0168)], n_seg=14, mat_slot=1)
    m_ji.add_lathe([(0.65, 0.0175), (0.74, 0.021), (0.84, 0.018)], n_seg=14, mat_slot=2)
    spear_pts = [
        (0.84, 0.0, 0.044, 0.0065),
        (0.92, 0.0, 0.056, 0.0062),
        (1.04, 0.0, 0.042, 0.0050),
        (1.15, 0.0, 0.022, 0.0032),
        (1.22, 0.0, 0.002, 0.0010),
    ]
    m_ji.add_blade(spear_pts, mat_slot=2)
    crescent_pts = []
    for k in range(13):
        ang = math.radians(-68.0 + 136.0 * (k / 12.0))
        yv = 0.79 + 0.165 * math.sin(ang)
        zc = 0.045 + 0.115 * math.cos(ang * 0.78)
        wz = 0.048 * math.cos(ang * 0.82) + 0.006
        tx = 0.0042 * math.cos(ang * 0.75) + 0.0012
        crescent_pts.append((yv, zc, wz, tx))
    m_ji.add_blade(crescent_pts, mat_slot=2)
    for y_strut in (0.71, 0.81):
        m_ji.add_box((0.0, y_strut, 0.058), (0.0055, 0.014, 0.046), mat_slot=2, bevel=0.002)
    add_swept_tube(
        m_ji,
        [(0.0, 0.75, -0.016), (0.0, 0.752, -0.075), (0.0, 0.756, -0.132)],
        [(0.014, 0.016), (0.012, 0.014), (0.013, 0.015)],
        mat_slot=3, n_seg=10,
    )
    for dy_k in (-0.016, 0.016):
        add_swept_tube(
            m_ji,
            [(0.0, 0.756, -0.125), (0.0, 0.756 + dy_k, -0.152)],
            [(0.010, 0.010), (0.012, 0.012)],
            mat_slot=3, n_seg=8,
        )

    L1_ji, L2_ji = 0.135, 0.185
    m_ts1 = gnat.NativePropMesh()
    m_ts2 = gnat.NativePropMesh()
    for dx_f, dy_f, len_mul in ((-0.016, -0.018, 0.92), (0.0, 0.016, 1.00), (0.016, -0.006, 0.86)):
        add_swept_tube(
            m_ts1,
            [(dx_f * 0.3, dy_f * 0.3, 0.0), (dx_f * 0.8, dy_f * 0.8, L1_ji * 0.65), (dx_f, dy_f, L1_ji)],
            [(0.0032, 0.0032), (0.0030, 0.0030), (0.0040, 0.0080)],
            mat_slot=1, n_seg=6,
        )
        f_grid = np.zeros((7, 5, 3), dtype=np.float32)
        f_uv = np.zeros((7, 5, 2), dtype=np.float32)
        for ri in range(7):
            vf = ri / 6.0
            zv = vf * L2_ji * len_mul
            w_vane = 0.022 * math.sin(math.pi * (vf ** 0.75))
            for cj, uf in enumerate((-1.0, -0.5, 0.0, 0.5, 1.0)):
                arch_x = 0.0035 * (1.0 - uf * uf)
                f_grid[ri, cj] = (dx_f + arch_x, dy_f + uf * w_vane, zv)
                f_uv[ri, cj] = (0.5 + 0.5 * uf, vf)
        m_ts2._append_grid(f_grid, f_uv, mat_slot=4)

    def _eagle_feather_band(sh: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        quill = np.abs(u - 0.50) < 0.045
        dark_tip = (v > 0.64) | ((v > 0.36) & (v < 0.45)) | ((v > 0.50) & (v < 0.57))
        barbs = 0.5 + 0.5 * np.sin((v * 95.0 - np.abs(u - 0.5) * 45.0))
        c_wht = lin_c("#ede8dc")
        c_brn = lin_c("#4a301e")
        c_qul = lin_c("#f5f0e6")
        alb = np.where(quill[..., None], c_qul[None, None, :], np.where(dark_tip[..., None], c_brn[None, None, :], c_wht[None, None, :]))
        return {
            "albedo_lin": alb * (0.90 + 0.14 * barbs[..., None]),
            "roughness": np.full((sh, W), 0.58, np.float32),
            "metallic": np.zeros((sh, W), np.float32),
            "height": np.where(quill, 0.82, 0.38 + 0.25 * barbs).astype(np.float32),
            "ao": np.full((sh, W), 0.94, np.float32),
        }

    props.append(export_hero_prop_glb(
        "jon_jona_crescent_ji_halberd",
        m_ji,
        [
            {"color": "#5c3b24", "roughness": 0.56, "metallic": 0.0},
            {"color": "#87613e", "roughness": 0.68, "metallic": 0.0},
            {"color": "#cfd6e0", "roughness": 0.23, "metallic": 0.94},
            {"color": "#ebe3d2", "roughness": 0.38, "metallic": 0.0},
            {"custom_band_fn": _eagle_feather_band},
        ],
        {
            "label": "Jona's Bone-Lugged Crescent Ji Halberd & Eagle Feathers",
            "hand": "R",
            "kind": "spear",
            "grip": "fist",
            "people": "islanders",
            "culture_label": "Islanders (Battered Isle Exiles)",
            "subset": "Named Heroes Batch A",
            "blade": [0.66, 1.22],
            "support": [0.0, 0.24, 0.0, 0.0, 0.60, 0.0],
        },
        tassel_spec=((0.0, 0.745, -0.092), L1_ji, L2_ji, m_ts1, m_ts2),
    ))

    # -------------------------------------------------------------------------------------------------------
    # 3. Jona's Delicate Purple Mountain Blossom (`jon_jona_mountain_blossom`, `L`, `upright: [0, 1, 0]`)
    # -------------------------------------------------------------------------------------------------------
    m_fl = gnat.NativePropMesh()
    add_swept_tube(
        m_fl,
        [(0.018, -0.095, -0.012), (0.005, -0.030, -0.004), (0.000, 0.045, 0.004), (0.004, 0.115, 0.010)],
        [(0.0030, 0.0030), (0.0032, 0.0032), (0.0030, 0.0030), (0.0042, 0.0042)],
        mat_slot=0, n_seg=8,
    )
    for sgn_l, y_lf in ((-1.0, 0.038), (1.0, 0.072)):
        add_swept_tube(
            m_fl,
            [(0.002, y_lf, 0.004), (0.018 * sgn_l, y_lf + 0.018, 0.016), (0.034 * sgn_l, y_lf + 0.026, 0.024)],
            [(0.0025, 0.004), (0.0020, 0.010), (0.0010, 0.002)],
            mat_slot=0, n_seg=6,
        )
    blossom_c = np.array([0.004, 0.120, 0.012], dtype=np.float64)
    for k_p in range(5):
        ang_p = k_p * (2.0 * math.pi / 5.0)
        dx_p, dz_p = math.cos(ang_p), math.sin(ang_p)
        add_swept_tube(
            m_fl,
            [
                tuple(blossom_c),
                tuple(blossom_c + np.array([dx_p * 0.022, 0.016, dz_p * 0.022])),
                tuple(blossom_c + np.array([dx_p * 0.042, 0.026, dz_p * 0.042])),
            ],
            [(0.003, 0.006), (0.0025, 0.015), (0.0012, 0.003)],
            mat_slot=1, n_seg=8,
        )
    m_fl.add_lathe([(0.116, 0.002), (0.124, 0.009), (0.133, 0.003)], n_seg=10, offset=(0.004, 0.0, 0.012), mat_slot=2)

    props.append(export_hero_prop_glb(
        "jon_jona_mountain_blossom",
        m_fl,
        [
            {"color": "#46753b", "roughness": 0.54, "metallic": 0.0},
            {"color": "#8448c4", "roughness": 0.42, "metallic": 0.0},
            {"color": "#f2c636", "roughness": 0.48, "metallic": 0.0},
        ],
        {
            "label": "Battered Isle Five-Petaled Purple Mountain Blossom",
            "hand": "L",
            "kind": "tool",
            "grip": "pinch",
            "upright": [0, 1, 0],
            "people": "islanders",
            "culture_label": "Islanders (Battered Isle Exiles)",
            "subset": "Named Heroes Batch A",
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # 4. Dawron's Kimr Roc-Snatcher Hook (`dwr_kimr_roc_snatcher_hook`, R, STRICT 0.00 METAL & 0 WOOD!)
    # -------------------------------------------------------------------------------------------------------
    m_hk = gnat.NativePropMesh()
    bone_pts = [(0.0, -0.48 + 0.122 * k, 0.012 * math.sin(k * 0.45)) for k in range(11)]
    add_swept_tube(m_hk, bone_pts, [(0.016, 0.018)] * 11, mat_slot=0, n_seg=12)
    for y_lo, y_hi in ((-0.10, 0.16), (0.58, 0.74), (-0.46, -0.38)):
        m_hk.add_lathe([(y_lo, 0.0185), (0.5 * (y_lo + y_hi), 0.0195), (y_hi, 0.0185)], n_seg=14, mat_slot=1)
    m_hk.add_box((0.0, 0.725, 0.005), (0.022, 0.045, 0.026), mat_slot=2, bevel=0.005)
    obs_blade = [
        (0.75, 0.005, 0.052, 0.009),
        (0.83, 0.005, 0.064, 0.008),
        (0.94, 0.004, 0.038, 0.005),
        (1.04, 0.002, 0.003, 0.001),
    ]
    m_hk.add_blade(obs_blade, mat_slot=3)
    add_swept_tube(
        m_hk,
        [(0.0, 0.72, 0.020), (0.0, 0.77, 0.088), (0.0, 0.73, 0.145), (0.0, 0.64, 0.128), (0.0, 0.66, 0.092)],
        [(0.012, 0.016), (0.011, 0.015), (0.009, 0.013), (0.006, 0.009), (0.002, 0.003)],
        mat_slot=4, n_seg=10,
    )

    props.append(export_hero_prop_glb(
        "dwr_kimr_roc_snatcher_hook",
        m_hk,
        [
            {"color": "#ebe0ca", "roughness": 0.44, "metallic": 0.0},
            {"color": "#cc221d", "roughness": 0.66, "metallic": 0.0},
            {"color": "#1a2028", "roughness": 0.40, "metallic": 0.0},
            {"color": "#101217", "roughness": 0.16, "metallic": 0.0},
            {"color": "#d8a436", "roughness": 0.34, "metallic": 0.0},
        ],
        {
            "label": "Dawron's Mammoth-Bone & Obsidian Roc-Snatcher Gaff Hook",
            "hand": "R",
            "kind": "spear",
            "grip": "fist",
            "people": "kimr",
            "culture_label": "Kimr",
            "subset": "Named Heroes Batch A",
            "blade": [0.64, 1.04],
            "support": [0.0, 0.22, 0.0, 0.0, 0.54, 0.0],
        },
        zero_metal=True,
    ))

    # -------------------------------------------------------------------------------------------------------
    # 5. Dawron's Osteoderm & Talon Arm-Shield (`dwr_kimr_osteoderm_talon_buckler`, L, `low_turn: 90`, 0 METAL!)
    # -------------------------------------------------------------------------------------------------------
    m_sh = gnat.NativePropMesh()
    n_seg_hex = 6
    pts_f = np.zeros((5, n_seg_hex + 1, 3), dtype=np.float32)
    pts_b = np.zeros((5, n_seg_hex + 1, 3), dtype=np.float32)
    uv_sh = np.zeros((5, n_seg_hex + 1, 2), dtype=np.float32)
    for i_r, rf in enumerate((0.02, 0.35, 0.68, 0.92, 1.00)):
        arch_x = -0.096 + 0.040 * (rf * rf)
        for j_c in range(n_seg_hex + 1):
            ang = (j_c % n_seg_hex) * (2.0 * math.pi / n_seg_hex)
            py = math.cos(ang) * 0.265 * rf
            pz = math.sin(ang) * 0.215 * rf
            pts_f[i_r, j_c] = (arch_x, py, pz)
            pts_b[i_r, j_c] = (arch_x + 0.014, py, pz)
            uv_sh[i_r, j_c] = (0.5 + 0.46 * rf * math.sin(ang), 0.5 - 0.46 * rf * math.cos(ang))
    m_sh._append_grid(pts_f, uv_sh, mat_slot=0, flip=True)
    m_sh._append_grid(pts_b, uv_sh, mat_slot=1, flip=False)

    add_swept_tube(m_sh, [(-0.042, -0.085, 0.0), (-0.008, -0.055, 0.0), (-0.008, 0.055, 0.0), (-0.042, 0.085, 0.0)], [(0.012, 0.012)] * 4, mat_slot=3, n_seg=10)
    for y_band in (-0.11, -0.06, 0.06, 0.11):
        c_pts = [(-0.098 + 0.032 * (zf * zf), y_band, zf * 0.205) for zf in np.linspace(-1.0, 1.0, 9)]
        add_swept_tube(m_sh, c_pts, [(0.0095, 0.0095)] * 9, mat_slot=2, n_seg=8)
    for sgn_x_cord in (-1.0, 1.0):
        x_pts = [(-0.100 + 0.028 * (tf * tf), tf * 0.165, sgn_x_cord * tf * 0.175) for tf in np.linspace(-1.0, 1.0, 9)]
        add_swept_tube(m_sh, x_pts, [(0.0105, 0.0105)] * 9, mat_slot=2, n_seg=8)
    for k_t in range(6):
        ang_t = (k_t + 0.5) * (2.0 * math.pi / 6.0)
        by, bz = math.cos(ang_t) * 0.225, math.sin(ang_t) * 0.185
        add_swept_tube(
            m_sh,
            [(-0.062, by * 0.92, bz * 0.92), (-0.082, by * 1.08, bz * 1.08), (-0.058, by * 1.20, bz * 1.20)],
            [(0.011, 0.011), (0.008, 0.008), (0.002, 0.002)],
            mat_slot=3, n_seg=8,
        )

    def _buckler_glyph_band(sh: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        glyph = kimr_pictograph_mask(u, v, variant=2)
        ribs = 0.5 + 0.5 * np.cos(u * 14.0 * 2.0 * math.pi)
        c_blk = lin_c("#1a2028")
        c_wht = lin_c("#f5f2ea")
        alb = np.where(glyph[..., None] > 0.5, c_wht[None, None, :], c_blk[None, None, :] * (0.86 + 0.22 * ribs[..., None]))
        return {
            "albedo_lin": alb,
            "roughness": np.where(glyph > 0.5, 0.54, 0.38).astype(np.float32),
            "metallic": np.zeros((sh, W), np.float32),
            "height": np.where(glyph > 0.5, 0.78, 0.35 + 0.25 * ribs).astype(np.float32),
            "ao": (0.84 + 0.16 * ribs).astype(np.float32),
        }

    props.append(export_hero_prop_glb(
        "dwr_kimr_osteoderm_talon_buckler",
        m_sh,
        [
            {"custom_band_fn": _buckler_glyph_band},
            {"color": "#20252c", "roughness": 0.50, "metallic": 0.0},
            {"color": "#cc221d", "roughness": 0.66, "metallic": 0.0},
            {"color": "#d8a436", "roughness": 0.34, "metallic": 0.0},
        ],
        {
            "label": "Dawron's Sinew-Lashed Doedicurus Carapace & Roc-Talon Shield",
            "hand": "L",
            "kind": "shield",
            "low_turn": 90,
            "grip": "fist",
            "people": "kimr",
            "culture_label": "Kimr",
            "subset": "Named Heroes Batch A",
        },
        zero_metal=True,
    ))

    # -------------------------------------------------------------------------------------------------------
    # 6. Heir Stefania's True-Heir Nodachi (`stf_stefania_true_heir_nodachi`, ~1.24 m, R, STRICT 0% RED!)
    # -------------------------------------------------------------------------------------------------------
    m_st = gnat.NativePropMesh()
    m_st.add_lathe([(-0.280, 0.004, 0.006), (-0.274, 0.012, 0.018), (-0.252, 0.012, 0.018)], n_seg=14, mat_slot=0)
    m_st.add_lathe([(-0.252, 0.0115, 0.0175), (-0.110, 0.012, 0.018), (0.024, 0.0125, 0.0185)], n_seg=14, mat_slot=1)
    m_st.add_lathe([(0.024, 0.013), (0.026, 0.042), (0.033, 0.042), (0.035, 0.014)], n_seg=24, mat_slot=0)
    m_st.add_box((0.0, 0.048, 0.002), (0.0058, 0.014, 0.016), mat_slot=0, bevel=0.002)
    nodachi_pts = []
    for k in range(17):
        t = k / 16.0
        yv = 0.060 + 0.900 * t
        zc = 0.003 + 0.008 * math.sin(math.pi * t) - 0.046 * (t ** 2.2)
        wz = (0.030 - 0.007 * t) * (1.0 if t < 0.90 else max(0.06, (1.0 - t) / 0.10))
        tx = 0.0038 * (1.0 - 0.50 * t) * (1.0 if t < 0.93 else 0.35)
        nodachi_pts.append((yv, zc, wz, tx))
    m_st.add_blade(nodachi_pts, mat_slot=2)

    def _white_tsuka_band(sh: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        d1 = np.abs(((u * 8.0 + v * 13.0) % 1.0) - 0.5) * 2.0
        d2 = np.abs(((u * 8.0 - v * 13.0) % 1.0) - 0.5) * 2.0
        wrap = (d1 < 0.38) | (d2 < 0.38)
        c_iv = lin_c("#f0eee8")
        c_dk = lin_c("#1e222a")
        alb = np.where(wrap[..., None], c_iv[None, None, :], c_dk[None, None, :])
        return {
            "albedo_lin": alb,
            "roughness": np.where(wrap, 0.62, 0.40).astype(np.float32),
            "metallic": np.zeros((sh, W), np.float32),
            "height": np.where(wrap, 0.76, 0.28).astype(np.float32),
            "ao": np.where(wrap, 0.94, 0.70).astype(np.float32),
        }

    def _hamon_steel_band(sh: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        diag = ((v * 5.5 + u * 0.4) % 1.0) < 0.32
        edge_hi = (np.abs(u - 0.0) < 0.12) | (np.abs(u - 1.0) < 0.12)
        c_hi = lin_c("#dce3ed")
        c_lo = lin_c("#69717d")
        alb = np.where((diag | edge_hi)[..., None], c_hi[None, None, :], c_lo[None, None, :])
        return {
            "albedo_lin": alb,
            "roughness": np.where(diag | edge_hi, 0.16, 0.28).astype(np.float32),
            "metallic": np.full((sh, W), 0.95, np.float32),
            "height": np.where(edge_hi, 0.72, 0.50).astype(np.float32),
            "ao": np.full((sh, W), 0.96, np.float32),
        }

    props.append(export_hero_prop_glb(
        "stf_stefania_true_heir_nodachi",
        m_st,
        [
            {"color": "#ecc040", "roughness": 0.22, "metallic": 0.96},
            {"custom_band_fn": _white_tsuka_band},
            {"custom_band_fn": _hamon_steel_band},
        ],
        {
            "label": "Heir Stefania's White-Wrapped True-Heir Nodachi",
            "hand": "R",
            "kind": "scimitar",
            "grip": "fist",
            "people": "eternian",
            "culture_label": "Eternians",
            "subset": "Named Heroes Batch A",
            "blade": [0.06, 0.96],
            "support": [0.0, -0.14, 0.0, 0.0, -0.14, 0.0],
        },
        zero_red=True,
    ))

    return props


# ===========================================================================================================
# 6. CHARACTER 1: OGADEI · CRIMSON WARRIOR-MONK (`historians.pc_ogadei_crimson_monk`, `ogm_{s}_*`)
# ===========================================================================================================

def build_ogadei_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "historians"
    px = f"ogm_{s}"
    items: List[Dict[str, Any]] = []

    p_crimson = P(
        "ogm_crimson", 0.05,
        panels=[PN(0.04, 0.96, "ogm_brocade", "ogm_crimson_deep", "ogm_crimson", 0.20)],
        fabric="cloth.brocade.damask",
    )
    p_gold_lame = P("ogm_gold_lame", 0.03, fabric="armor.lorica.lames")
    p_gold = P("ogm_gold_lame", 0.02, fabric="metal.gold")
    p_fur = P("ogm_tawny_fur", 0.10, fabric="fur.wolf")
    p_lthr = P("ogm_cuir_brown", 0.05, fabric="leather.cuir_bouilli")
    p_belt = P("ogm_belt_dark", 0.05, fabric="leather.polished")

    def _crimson_bordered_gold_lame_pbr(cols: int = 12, rows: int = 5, border_bot: float = 0.22, header_top: float = 0.0) -> Callable[[int, int], Dict[str, Any]]:
        def _fn(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            u_f = np.clip(u * 2.0, 0.0, 1.0)
            hgt_l, is_cord, ao_l = shanwen_gold_lame_field(u_f, v, cols=cols, rows=rows)
            in_hdr = (header_top > 0.01) & (v < header_top)
            in_bot = (border_bot > 0.01) & (v > (1.0 - border_bot))
            in_side = (u_f < 0.065) | (u_f > 0.935)
            in_crim = (u < 0.52) & (in_hdr | in_bot | in_side)
            # Gold diamond studs along crimson header & bottom leather border
            stud_hdr = in_hdr & (np.hypot((((u_f * 3.0) % 1.0) - 0.50) / 0.16, ((v / max(header_top, 0.05)) - 0.50) / 0.28) < 1.0)
            stud_bot = in_bot & (np.hypot((((u_f * 5.0) % 1.0) - 0.50) / 0.18, (((v - (1.0 - border_bot)) / max(border_bot, 0.05)) - 0.50) / 0.30) < 1.0)
            gold_pip = (np.abs(v - header_top) < 0.022) & (header_top > 0.01) | (np.abs(v - (1.0 - border_bot)) < 0.022) & (border_bot > 0.01)
            is_stud = (u < 0.52) & (stud_hdr | stud_bot | gold_pip)

            c_gld = lin_c("#e6b83c")
            c_crd = lin_c("#1c1618")
            c_crm = lin_c("#a61942")
            lame_rgb = np.where(is_cord[..., None], c_crd[None, None, :], c_gld[None, None, :] * (0.82 + 0.30 * hgt_l[..., None]))
            alb = np.where(is_stud[..., None], c_gld[None, None, :], np.where(in_crim[..., None], c_crm[None, None, :], lame_rgb))
            rgh = np.where(is_stud, 0.20, np.where(in_crim, 0.42, np.where(is_cord, 0.72, 0.22))).astype(np.float32)
            met = np.where(is_stud | ((~in_crim) & (~is_cord)), 0.94, 0.02).astype(np.float32)
            hgt = np.where(is_stud, 0.92, np.where(in_crim, 0.58, hgt_l)).astype(np.float32)
            return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao_l}
        return _fn

    # --- 1. HEAD (`ogm_{s}_crimson_headband`): Crimson silk martial headband + central gold sun/floral medallion & ties ---
    Q_hb, a_s, up_u, fwd, rgt, _, h_ab = build_outside_in_face_grid(
        0.70, 0.55, az_max=math.pi, rows=6, cols=40, clearance=0.0195, nose_ridge=0.0
    )
    hb_pt = pf.solidify_plate_grid(f"{px}_band", Q_hb[:, :-1], p_crimson, ref_origin=a_s + up_u * (0.62 * h_ab), thick=0.0032, rim_lip=0.0012, rigid_joint="Head", no_conform=True)
    hb_pt.paint = p_crimson

    def _headband_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        pip = (v < 0.11) | (v > 0.89)
        silk = 0.92 + 0.14 * np.sin(u * 90.0) * np.cos(v * 24.0)
        c_red = lin_c("#ad1d45")
        c_gld = lin_c("#e6b83c")
        alb = np.where(pip[..., None], c_gld[None, None, :], c_red[None, None, :] * silk[..., None])
        return {
            "albedo_lin": alb,
            "roughness": np.where(pip, 0.26, 0.44).astype(np.float32),
            "metallic": np.where(pip, 0.88, 0.04).astype(np.float32),
            "height": np.where(pip, 0.76, 0.45 * silk).astype(np.float32),
            "ao": np.full((sh_h, W), 0.95, np.float32),
        }

    hb_pt.custom_pbr_fn = _headband_pbr
    brow_pt = a_s + up_u * (0.625 * h_ab) + fwd * (float(-Q_hb[2, 20, 1] + a_s[1]) + 0.004)
    med_sun = rosette(f"{px}_sun_med", brow_pt, fwd, rgt, 0.017, p_gold, n=16, thick=0.0075, rigid_joint="Head")
    h_parts: List[Part] = [hb_pt, med_sun]
    for sgn_h, tag_h in ((-1.0, "R"), (1.0, "L")):
        for idx_st, (az_st, rad_st) in enumerate(((0.14, 0.0095), (0.28, 0.0075))):
            p_st = a_s + up_u * (0.625 * h_ab) + (fwd * math.cos(az_st) + rgt * (sgn_h * math.sin(az_st))) * 0.115
            h_parts.append(rosette(f"{px}_stud_{tag_h}_{idx_st}", p_st, fwd, rgt, rad_st, p_gold, n=10, thick=0.0055, rigid_joint="Head"))
        occ = a_s + up_u * (0.58 * h_ab) - fwd * 0.118
        tail_pts = [
            occ + rgt * (sgn_h * 0.012),
            occ - fwd * 0.030 + rgt * (sgn_h * 0.034) - up_u * 0.052,
            occ - fwd * 0.042 + rgt * (sgn_h * 0.052) - up_u * 0.125,
        ]
        tl_p = ribbon_strip(f"{px}_tail_{tag_h}", tail_pts, [0.018, 0.024, 0.014], -fwd, p_crimson, rigid_joint="Head")
        tl_p.custom_pbr_fn = _headband_pbr
        h_parts.append(tl_p)

    items.append(compile_hero_piece(cid, f"{px}_crimson_headband", "Crimson Silk Martial Headband & Gold Sun-Medallion", "head", h_parts, covers_hair=False, covers_face=False))

    # --- 2. TORSO (`ogm_{s}_crimson_fur_panoply`): Crimson silk coat + sculpted 3D plush fur lapels + flat gold lamellar bib + Left pauldron ---
    z_coat_top = core.TOP - 0.012
    z_coat_bot = core.WAIST - 0.054
    coat = torso_tube(f"{px}_coat", z_coat_top, z_coat_bot, ease=0.019, paint=p_crimson, n=56, rows=24)
    slvs = lib.tapered_sleeves(f"{px}_slv", p_crimson, end="wrist", ease=0.019, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(coat, slvs)

    def _x_lapel_at_z(zv: np.ndarray) -> np.ndarray:
        """Diagonal V-lapel half-width in meters: ~8.8cm at throat tapering to ~5.1cm at waist!"""
        tz = np.clip((z_coat_top - zv) / max(z_coat_top - (core.WAIST + 0.010), 0.10), 0.0, 1.0)
        return 0.088 * (1.0 - 0.42 * tz)

    def _ogm_coat_3d_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        xyz, ctr = sample_part_xyz_on_uv(coat, sh_h, W)
        px_w, py_w, pz_w = xyz[..., 0], xyz[..., 1], xyz[..., 2]
        dy = py_w - ctr[..., 1]
        is_front = dy < -0.015
        ax = np.abs(px_w)
        x_lap = _x_lapel_at_z(pz_w)

        in_v_bib = is_front & (ax < x_lap)
        in_fur_edge = is_front & (ax >= x_lap) & (ax < x_lap + 0.022)
        in_white_collar = in_v_bib & (pz_w > z_coat_top - 0.036) & (ax < 0.042)
        in_crim_gorget = in_v_bib & (~in_white_collar) & (pz_w > z_coat_top - 0.070)
        in_gold_pip = is_front & (np.abs(ax - (x_lap + 0.023)) < 0.0045)

        u_bib = np.clip((px_w + 0.085) / 0.170, 0.0, 1.0)
        v_bib = np.clip((z_coat_top - 0.068 - pz_w) / max((z_coat_top - 0.068) - z_coat_bot, 0.12), 0.0, 1.0)
        hgt_l, is_cord, ao_l = shanwen_gold_lame_field(u_bib, v_bib, cols=9, rows=8)
        gorg_stud = in_crim_gorget & (np.hypot(((px_w / 0.036 + 0.5) % 1.0 - 0.5) / 0.20, ((pz_w - (z_coat_top - 0.054)) / 0.010)) < 1.0)

        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        damask = 0.90 + 0.18 * np.sin(u * 52.0 + 0.5 * np.cos(v * 34.0)) * np.cos(v * 40.0)
        fur_d = plush_fur_pbr(sh_h, W, rep_u=32.0, rep_v=14.0)

        c_crm = lin_c("#a61942")
        c_gld = lin_c("#e6b83c")
        c_crd = lin_c("#1c1618")
        c_iv = lin_c("#f0ebe0")

        lame_rgb = np.where(is_cord[..., None], c_crd[None, None, :], c_gld[None, None, :] * (0.82 + 0.30 * hgt_l[..., None]))
        alb = c_crm[None, None, :] * damask[..., None]
        alb = np.where(in_gold_pip[..., None], c_gld[None, None, :], alb)
        alb = np.where(in_fur_edge[..., None], fur_d["albedo_lin"], alb)
        alb = np.where(in_v_bib[..., None], lame_rgb, alb)
        alb = np.where(in_crim_gorget[..., None], c_crm[None, None, :] * 0.88, alb)
        alb = np.where(gorg_stud[..., None], c_gld[None, None, :], alb)
        alb = np.where(in_white_collar[..., None], c_iv[None, None, :], alb)

        rgh = np.full((sh_h, W), 0.42, np.float32)
        rgh = np.where(in_fur_edge, fur_d["roughness"], rgh)
        rgh = np.where(in_v_bib, np.where(is_cord, 0.72, 0.22), rgh)
        rgh = np.where(in_crim_gorget, 0.44, rgh)
        rgh = np.where(gorg_stud | in_gold_pip, 0.22, rgh)
        rgh = np.where(in_white_collar, 0.65, rgh)

        met = np.zeros((sh_h, W), np.float32) + 0.04
        met = np.where(in_v_bib & (~is_cord) & (~in_crim_gorget) & (~in_white_collar), 0.94, met)
        met = np.where(gorg_stud | in_gold_pip, 0.94, met)

        hgt = (0.44 * damask).astype(np.float32)
        hgt = np.where(in_fur_edge, fur_d["height"], hgt)
        hgt = np.where(in_v_bib, hgt_l, hgt)
        hgt = np.where(gorg_stud | in_gold_pip, 0.88, hgt)
        ao = np.where(in_v_bib, ao_l, 0.94).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao}

    coat.custom_pbr_fn = _ogm_coat_3d_pbr

    def _ogm_sleeve_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        damask = 0.91 + 0.16 * np.sin(u * 28.0) * np.cos(v * 34.0)
        pip = np.abs(v - 0.14) < 0.014
        c_crm = lin_c("#a61942")
        c_gld = lin_c("#e6b83c")
        alb = np.where(pip[..., None], c_gld[None, None, :], c_crm[None, None, :] * damask[..., None])
        return {
            "albedo_lin": alb,
            "roughness": np.where(pip, 0.25, 0.43).astype(np.float32),
            "metallic": np.where(pip, 0.90, 0.04).astype(np.float32),
            "height": np.where(pip, 0.78, 0.45 * damask).astype(np.float32),
            "ao": np.full((sh_h, W), 0.95, np.float32),
        }

    for sl_p in slvs:
        sl_p.custom_pbr_fn = _ogm_sleeve_pbr

    # Flat/anatomically contoured rectangular laced gold lamellar center bib (`kozane`/`shanwen`) tucked inside V-lapels!
    surf_c = lib.dense_surface_pts([coat])
    R_pl, C_pl = 10, 15
    Q_pl = np.zeros((R_pl, C_pl, 3), dtype=np.float64)
    z_pl_hi, z_pl_lo = z_coat_top - 0.036, core.WAIST + 0.022
    for ri in range(R_pl):
        vr = ri / float(R_pl - 1)
        pz = z_pl_hi * (1.0 - vr) + z_pl_lo * vr
        hw_bib = float(_x_lapel_at_z(np.array([pz]))[0]) * 0.95
        zm = (np.abs(surf_c[:, 2] - pz) <= 0.020) & (surf_c[:, 1] < -0.02) & (np.abs(surf_c[:, 0]) <= hw_bib + 0.02)
        y_ant = float(np.percentile(surf_c[zm, 1], 12)) if zm.any() else -0.145
        for cj, xf in enumerate(np.linspace(-hw_bib, hw_bib, C_pl)):
            curve_y = 0.012 * ((xf / max(hw_bib, 0.02)) ** 2)
            Q_pl[ri, cj] = [xf, y_ant - 0.0055 + curve_y, pz]
    gold_plack = pf.solidify_plate_grid(f"{px}_gold_laminar_chest", Q_pl, p_gold_lame, ref_origin=spine_at(core.CHEST), thick=0.0036, rim_lip=0.0014, role="band", no_conform=True)
    gold_plack.custom_pbr_fn = _crimson_bordered_gold_lame_pbr(cols=7, rows=7, border_bot=0.06, header_top=0.18)

    # Sculpted 3D Golden-Tan Plush Fur Collar + BOTH Diagonal Front Coat Lapels (`L` & `R`)!
    fur_collar = lib.proud_collar_shawl(f"{px}_fur_collar", 0.072, p_fur, [coat], drop=0.044, clearance=0.0095)
    fur_collar.pbr = {"fur": "plush", "roughness": 0.85, "metallic": 0.0}
    fur_collar.custom_pbr_fn = lambda sh_h, W: plush_fur_pbr(sh_h, W, rep_u=26.0, rep_v=10.0)

    fur_lapels: List[Part] = []
    for sgn_lp, tag_lp in ((-1.0, "R"), (1.0, "L")):
        lp_pts = []
        for zv_l in np.linspace(z_coat_top - 0.016, core.WAIST + 0.018, 9):
            xl = sgn_lp * (float(_x_lapel_at_z(np.array([zv_l]))[0]) + 0.015)
            anc_l, _ = lib.anchor_on_part([coat], [xl, -0.19, float(zv_l)], sink=-0.006)
            anc_l[0] = xl
            anc_l[2] = min(float(zv_l), float(core.TOP) - 0.014)
            lp_pts.append(anc_l)
        fur_lapels.append(sculpted_fur_bolster(f"{px}_fur_lapel_{tag_lp}", lp_pts, 0.0160, 0.0140, p_fur, role="band", n_seg=12, rep_v=12.0))

    # Asymmetric LEFT 3-tiered crimson-bordered gold lamellar pauldron (`+X` ONLY) + plush fur fringe underneath!
    l_pauld = pf.forged_pauldrons(f"{px}_left_gold_pauldron", p_gold_lame, trim_paint=p_crimson, sides=(L,), lames=3, haute_piece=False, ease=0.027, dr=0.011)
    for pd_l in l_pauld:
        pd_l.custom_pbr_fn = _crimson_bordered_gold_lame_pbr(cols=11, rows=4, border_bot=0.25, header_top=0.0)
    a_l, e_l = J("LeftArm"), J("LeftForeArm")
    fur_fringe_l = limb_tube(f"{px}_pauld_fur_L", None, None, 0.027, p_fur, n=22, rows=4, path=[a_l + (e_l - a_l) * 0.40, a_l + (e_l - a_l) * 0.57], bvh=core.BVH_A, role="sleeve", side="L")
    fur_fringe_l.pbr = {"fur": "plush", "roughness": 0.85, "metallic": 0.0}
    fur_fringe_l.custom_pbr_fn = lambda sh_h, W: plush_fur_pbr(sh_h, W, rep_u=18.0, rep_v=6.0)

    # Right shoulder (`-X`) sleek crimson silk coat gold crescent/sun medallion!
    r_med_anc, r_med_nrm = lib.anchor_on_part(coat, [-0.096, -0.12, core.SHOULDER + 0.008], sink=-0.004)
    r_sh_med = rosette(f"{px}_right_sh_med", r_med_anc, r_med_nrm, np.array([1.0, 0.0, 0.0]), 0.022, p_gold, n=14, thick=0.008, rigid_joint="Spine2")
    r_sh_med.no_conform = True

    # Rich brown leather X-cross-belts at waist + embossed gold buckles + companion hilt!
    belt = lib.proud_waist_belt(f"{px}_waist_belt", core.WAIST - 0.036, core.WAIST + 0.028, p_lthr, [coat, gold_plack] + fur_lapels)

    def _leather_belt_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        x_strap1 = np.abs(v - (0.20 + 0.60 * ((u * 2.0) % 1.0))) < 0.22
        x_strap2 = np.abs(v - (0.80 - 0.60 * ((u * 2.0) % 1.0))) < 0.22
        studs = np.hypot((((u * 18.0) % 1.0) - 0.5) / 0.18, (v - 0.50) / 0.16) < 1.0
        c_lt1 = lin_c("#59321b")
        c_lt2 = lin_c("#3e2112")
        c_gld = lin_c("#e6b83c")
        alb = np.where(studs[..., None], c_gld[None, None, :], np.where((x_strap1 ^ x_strap2)[..., None], c_lt1[None, None, :], c_lt2[None, None, :]))
        return {
            "albedo_lin": alb,
            "roughness": np.where(studs, 0.22, 0.44).astype(np.float32),
            "metallic": np.where(studs, 0.94, 0.0).astype(np.float32),
            "height": np.where(studs, 0.92, np.where(x_strap1 | x_strap2, 0.66, 0.36)).astype(np.float32),
            "ao": np.full((sh_h, W), 0.92, np.float32),
        }

    belt.custom_pbr_fn = _leather_belt_pbr
    fy_b = float(belt.P[:, :, 1].min())
    sq_bkl = rosette(f"{px}_gold_buckle", np.array([0.020, fy_b - 0.008, core.WAIST - 0.004]), np.array([0.0, -1.0, 0.0]), np.array([0.78, 0.0, 0.62]), 0.028, p_gold, n=4, thick=0.012)
    sq_bkl.role = "band"
    sq_bkl.no_conform = True

    comp_hilt = lib.capped_tube(
        f"{px}_companion_hilt",
        [np.array([0.056, fy_b - 0.024, core.CHEST - 0.032]), np.array([0.094, fy_b - 0.016, core.WAIST + 0.014])],
        0.015, 0.017, p_crimson, n=10, rigid_joint="Spine1",
    )
    comp_hilt.no_conform = True
    comp_pom = rosette(f"{px}_companion_pommel", np.array([0.053, fy_b - 0.026, core.CHEST - 0.028]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.020, p_gold, n=12, thick=0.014, rigid_joint="Spine1")
    comp_pom.no_conform = True

    t_parts = [coat] + slvs + [gold_plack, fur_collar] + fur_lapels + l_pauld + [fur_fringe_l, r_sh_med, belt, sq_bkl, comp_hilt, comp_pom]
    torso_ent = compile_hero_piece(cid, f"{px}_crimson_fur_panoply", "Crimson Fur-Lined Martial Coat & 24k Gold Laminar Panoply", "torso", t_parts)
    items.append(torso_ent)

    # --- 3. GLOVES (`ogm_{s}_gold_bracers`): Crimson leather vambraces inlaid with gold lamellar splints & plush fur cuffs ---
    glv_pts: List[Part] = []
    for side_nm in (L, R):
        ej, hj = J(side_nm + "ForeArm"), J(side_nm + "Hand")
        fur_top = limb_tube(f"{px}_cuff_fur_{side_nm[0]}", None, None, 0.024, p_fur, n=22, rows=4, path=[ej + (hj - ej) * 0.22, ej + (hj - ej) * 0.40], bvh=core.BVH_A, role="sleeve", side=side_nm[0])
        fur_top.pbr = {"fur": "plush", "roughness": 0.85, "metallic": 0.0}
        fur_top.custom_pbr_fn = lambda sh_h, W: plush_fur_pbr(sh_h, W, rep_u=16.0, rep_v=5.0)

        vam = limb_tube(f"{px}_gold_vam_{side_nm[0]}", None, None, 0.0160, p_gold_lame, n=24, rows=8, ease_end=0.0130, path=[ej + (hj - ej) * 0.36, ej + (hj - ej) * 0.86], bvh=core.BVH_A, role="sleeve", side=side_nm[0])
        vam.custom_pbr_fn = _crimson_bordered_gold_lame_pbr(cols=9, rows=4, border_bot=0.16, header_top=0.16)

        fur_w = limb_tube(f"{px}_wrist_fur_{side_nm[0]}", None, None, 0.0175, p_fur, n=20, rows=4, path=[ej + (hj - ej) * 0.83, ej + (hj - ej) * 0.94], bvh=core.BVH_A, role="sleeve", side=side_nm[0])
        fur_w.pbr = {"fur": "plush", "roughness": 0.85, "metallic": 0.0}
        fur_w.custom_pbr_fn = lambda sh_h, W: plush_fur_pbr(sh_h, W, rep_u=16.0, rep_v=4.0)
        glv_pts.extend([fur_top, vam, fur_w])
    items.append(compile_hero_piece(cid, f"{px}_gold_bracers", "Crimson-Bordered Gold Lamellar Bracers & Tawny Fur Wrist-Cuffs", "gloves", glv_pts))

    # --- 4. LEGS (`ogm_{s}_gold_tasset_skirts`, `legged=True`): Sleek A-line fur-trimmed crimson coat-skirt + gold lamellar skirts + twin V-pendants ---
    tr_pts = list(trousers(f"{px}_trousers", p_crimson, ease=0.0085, ease_end=0.0075, bag=0.004, cuff=core.ANKLE + 0.034))

    z_sk_top = core.WAIST + 0.018
    z_sk_bot = core.KNEE - 0.070
    coat_skirt = torso_tube(
        f"{px}_coat_skirt", z_sk_bot, z_sk_top, ease=0.016, ease_bottom=0.028,
        paint=p_crimson, n=68, rows=20, hang_from=core.WAIST - 0.020, flare=0.058,
    )
    # Conform coat_skirt cleanly +9mm outside sleek undertrousers WITHOUT hip puffing (`no_conform=True, cloth=None`)!
    inner_tr_v = np.vstack([tp.P.reshape(-1, 3) for tp in tr_pts[1:]])
    Q_sk = coat_skirt.P.copy()
    R_sk, C_sk = Q_sk.shape[:2]
    for ri in range(R_sk):
        vr = ri / float(max(R_sk - 1, 1))
        pz = float(Q_sk[ri, :, 2].mean())
        c2 = spine_at(pz)[:2]
        x_sp_r = 0.056 + 0.148 * vr
        zm = np.abs(inner_tr_v[:, 2] - pz) <= 0.028
        iv = inner_tr_v[zm] if zm.any() else None
        lame_step = 0.0022 * ((vr * 8.0) % 1.0)
        for cj in range(C_sk):
            dx, dy = float(Q_sk[ri, cj, 0] - c2[0]), float(Q_sk[ri, cj, 1] - c2[1])
            rc = math.hypot(dx, dy)
            if rc < 1e-6:
                continue
            u_d = np.array([dx / rc, dy / rc])
            r_need = rc
            if iv is not None:
                iv_d = iv[:, :2] - c2[None, :]
                iv_r = np.hypot(iv_d[:, 0], iv_d[:, 1])
                sec = (iv_d @ u_d) / np.maximum(iv_r, 1e-6) >= math.cos(0.32)
                if sec.any():
                    r_need = float(iv_r[sec].max()) + 0.0095
            in_front_lame = (dy < -0.02) and (abs(dx) < x_sp_r)
            r_final = max(rc, r_need) + (lame_step if in_front_lame else 0.0)
            Q_sk[ri, cj, 0] = c2[0] + u_d[0] * r_final
            Q_sk[ri, cj, 1] = c2[1] + u_d[1] * r_final
    coat_skirt.P = Q_sk
    coat_skirt.cloth = None
    coat_skirt.no_conform = True

    # Tuck `tr_pts[0]` (`_seat`) strictly -10mm inside `coat_skirt` so ZERO hip shelf corners ever poke out!
    if tr_pts and getattr(tr_pts[0], "P", None) is not None:
        tr_pts[0].no_conform = True
        sk_v = coat_skirt.P.reshape(-1, 3)
        for ri_s in range(tr_pts[0].P.shape[0]):
            pz_s = float(tr_pts[0].P[ri_s, :, 2].mean())
            c2_s = spine_at(pz_s)[:2]
            zm_s = np.abs(sk_v[:, 2] - pz_s) <= 0.032
            sv = sk_v[zm_s] if zm_s.any() else sk_v
            for cj_s in range(tr_pts[0].P.shape[1]):
                dx_s = float(tr_pts[0].P[ri_s, cj_s, 0] - c2_s[0])
                dy_s = float(tr_pts[0].P[ri_s, cj_s, 1] - c2_s[1])
                rc_s = math.hypot(dx_s, dy_s)
                if rc_s > 1e-6:
                    u_s = np.array([dx_s / rc_s, dy_s / rc_s])
                    sv_d = sv[:, :2] - c2_s[None, :]
                    sv_r = np.hypot(sv_d[:, 0], sv_d[:, 1])
                    sec_s = (sv_d @ u_s) / np.maximum(sv_r, 1e-6) >= math.cos(0.34)
                    if sec_s.any():
                        r_cap = max(0.04, float(sv_r[sec_s].min()) - 0.010)
                        if rc_s > r_cap:
                            tr_pts[0].P[ri_s, cj_s, 0] = c2_s[0] + u_s[0] * r_cap
                            tr_pts[0].P[ri_s, cj_s, 1] = c2_s[1] + u_s[1] * r_cap

    def _ogm_skirt_3d_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        xyz, ctr = sample_part_xyz_on_uv(coat_skirt, sh_h, W)
        px_w, py_w, pz_w = xyz[..., 0], xyz[..., 1], xyz[..., 2]
        dy = py_w - ctr[..., 1]
        is_front = dy < -0.015
        vf = np.clip((z_sk_top - pz_w) / max(z_sk_top - z_sk_bot, 0.15), 0.0, 1.0)
        ax = np.abs(px_w)
        x_split = 0.056 + 0.148 * vf

        in_v_laminar = is_front & (ax < x_split)
        in_crim_lame_hem = in_v_laminar & ((vf > 0.91) | (ax < 0.012))
        in_fur_trim = (is_front & (ax >= x_split) & (ax < x_split + 0.024)) | ((~in_v_laminar) & (vf > 0.89))

        u_lm = np.clip((px_w + 0.22) / 0.44, 0.0, 1.0)
        hgt_l, is_cord, ao_l = shanwen_gold_lame_field(u_lm, vf, cols=16, rows=8)
        fur_d = plush_fur_pbr(sh_h, W, rep_u=34.0, rep_v=14.0)

        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        damask = 0.90 + 0.18 * np.sin(u * 54.0) * np.cos(vf * 38.0)
        c_crm = lin_c("#a61942")
        c_gld = lin_c("#e6b83c")
        c_crd = lin_c("#1c1618")

        lame_rgb = np.where(is_cord[..., None], c_crd[None, None, :], c_gld[None, None, :] * (0.82 + 0.30 * hgt_l[..., None]))
        alb = c_crm[None, None, :] * damask[..., None]
        alb = np.where(in_v_laminar[..., None], lame_rgb, alb)
        alb = np.where(in_crim_lame_hem[..., None], c_crm[None, None, :] * 0.86, alb)
        alb = np.where(in_fur_trim[..., None], fur_d["albedo_lin"], alb)

        rgh = np.full((sh_h, W), 0.43, np.float32)
        rgh = np.where(in_v_laminar, np.where(is_cord, 0.72, 0.22), rgh)
        rgh = np.where(in_crim_lame_hem, 0.45, rgh)
        rgh = np.where(in_fur_trim, fur_d["roughness"], rgh)

        met = np.full((sh_h, W), 0.04, np.float32)
        met = np.where(in_v_laminar & (~is_cord) & (~in_crim_lame_hem), 0.94, met)
        met = np.where(in_fur_trim, 0.0, met)

        hgt = (0.44 * damask).astype(np.float32)
        hgt = np.where(in_v_laminar, hgt_l, hgt)
        hgt = np.where(in_fur_trim, fur_d["height"], hgt)
        ao = np.where(in_v_laminar, ao_l, 0.94).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao}

    coat_skirt.custom_pbr_fn = _ogm_skirt_3d_pbr

    # Sculpted 3D Golden-Tan Plush Fur Split-Borders along BOTH A-Frame Coat-Skirt Edges (cleanly outside V-pendants)!
    sk_fur_parts: List[Part] = []
    for sgn_sf, tag_sf in ((-1.0, "R"), (1.0, "L")):
        sf_pts = []
        for vr_f in np.linspace(0.02, 0.97, 9):
            zv_f = z_sk_top * (1.0 - vr_f) + z_sk_bot * vr_f
            xf_f = sgn_sf * (0.056 + 0.148 * vr_f + 0.013)
            anc_sf, _ = lib.anchor_on_part(coat_skirt, [xf_f, -0.22, float(zv_f)], sink=-0.006)
            anc_sf[0] = xf_f
            anc_sf[2] = float(zv_f)
            sf_pts.append(anc_sf)
        sk_fur_parts.append(sculpted_fur_bolster(f"{px}_skirt_fur_{tag_sf}", sf_pts, 0.0150, 0.0130, p_fur, rigid_joint="Hips", role="band", n_seg=10, rep_v=12.0))

    # Two sculpted 3D central V-pointed crimson-bordered gold-studded leather pendant aprons hanging between thighs!
    def _pendant_apron_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        du_p = np.abs(u - 0.25) / 0.25
        in_border = (u <= 0.52) & ((du_p > 0.72) | (v > 0.88))
        stud = (u <= 0.50) & (np.hypot(du_p / 0.26, (((v * 4.0) % 1.0) - 0.50) / 0.24) < 1.0) & (v < 0.86)
        c_ant = lin_c("#bf8d28")
        c_gld = lin_c("#f0c244")
        c_crm = lin_c("#a61942")
        alb = np.where(stud[..., None], c_gld[None, None, :], np.where(in_border[..., None], c_crm[None, None, :], c_ant[None, None, :]))
        return {
            "albedo_lin": alb,
            "roughness": np.where(stud, 0.20, np.where(in_border, 0.44, 0.30)).astype(np.float32),
            "metallic": np.where(stud, 0.96, np.where(in_border, 0.04, 0.78)).astype(np.float32),
            "height": np.where(stud, 0.94, np.where(in_border, 0.62, 0.46)).astype(np.float32),
            "ao": np.full((sh_h, W), 0.94, np.float32),
        }

    pendant_parts: List[Part] = []
    for sgn_pd, tag_pd, rj_pd in ((-1.0, "R", "RightUpLeg"), (1.0, "L", "LeftUpLeg")):
        pd_pts = []
        for vr_p in (0.03, 0.26, 0.50, 0.68):
            zv_p = z_sk_top * (1.0 - vr_p) + z_sk_bot * vr_p
            xp_p = sgn_pd * (0.025 + 0.005 * vr_p)
            anc_p, _ = lib.anchor_on_part(coat_skirt, [xp_p, -0.22, float(zv_p)], sink=-0.006)
            anc_p[0] = xp_p
            anc_p[2] = float(zv_p)
            pd_pts.append(anc_p)
        pd_strip = ribbon_strip(f"{px}_v_pendant_{tag_pd}", pd_pts, [0.044, 0.048, 0.046, 0.006], [0.0, -1.0, 0.0], p_gold, rigid_joint=rj_pd, thick=0.0048)
        pd_strip.custom_pbr_fn = _pendant_apron_pbr
        pendant_parts.append(pd_strip)

    # Contoured front leather X-straps hugging `coat_skirt` smoothly (7 curved stations, zero lateral corner wings!)
    hip_x_parts: List[Part] = []
    for sgn_hx, tag_hx in ((-1.0, "A"), (1.0, "B")):
        hx_pts = []
        for tf_x in np.linspace(0.0, 1.0, 7):
            xh = (-sgn_hx * 0.082) * (1.0 - tf_x) + (sgn_hx * 0.105) * tf_x
            zh = (z_sk_top - 0.010) * (1.0 - tf_x) + (z_sk_top - 0.115) * tf_x
            anc_x, _ = lib.anchor_on_part(coat_skirt, [float(xh), -0.22, float(zh)], sink=-0.005)
            anc_x[0] = float(xh)
            anc_x[2] = float(zh)
            hx_pts.append(anc_x)
        hx_st = ribbon_strip(f"{px}_hip_xstrap_{tag_hx}", hx_pts, [0.028] * 7, [0.0, -1.0, 0.0], p_lthr, rigid_joint="Hips", thick=0.0040)
        hx_st.custom_pbr_fn = _leather_belt_pbr
        hip_x_parts.append(hx_st)

    items.append(compile_hero_piece(
        cid, f"{px}_gold_tasset_skirts",
        "Sleek Fur-Bordered Crimson Coat-Skirt, Gold Lamellar Tassets & V-Pendants",
        "legs", tr_pts + [coat_skirt] + sk_fur_parts + pendant_parts + hip_x_parts, legged=True,
    ))

    # --- 5. FEET (`ogm_{s}_gold_greave_sandals`, `open_feet=True`): Crimson-and-gold embossed shin-greaves & fur sandals ---
    ft_pts = list(sandal(f"{px}_sandal", p_belt, p_crimson, guard=True, laces=2, greave=None, strap_paint2=p_fur))
    for pt_s in ft_pts:
        if "_sole_" not in pt_s.name:
            pt_s.role = "band"
    for side_nm in (L, R):
        foot_j, knee_j = J(side_nm + "Foot"), J(side_nm + "Leg")
        grv_sh = limb_tube(f"{px}_crimson_gold_greave_{side_nm[0]}", foot_j + (knee_j - foot_j) * 0.16, foot_j + (knee_j - foot_j) * 0.80, 0.0135, p_gold, n=24, rows=9, role="shaft", side=side_nm[0])

        def _ogm_greave_pbr(sh_h: int, W: int, grv_ref: Part = grv_sh) -> Dict[str, Any]:
            xyz, ctr = sample_part_xyz_on_uv(grv_ref, sh_h, W)
            dx = xyz[..., 0] - ctr[..., 0]
            dy = xyz[..., 1] - ctr[..., 1]
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            is_ant = dy < -0.005
            ax_d = np.abs(dx)
            # Ornate embossed gold anterior shin-plate + central cross-flute over rich crimson leather!
            in_gold_plate = is_ant & ((ax_d < 0.030) | ((v > 0.68) & (ax_d < 0.044)))
            in_strap = (np.abs(v - 0.18) < 0.04) | (np.abs(v - 0.52) < 0.04) | (v < 0.07) | (v > 0.92)
            flute = np.exp(-((dx / 0.010) ** 2))
            c_gld = lin_c("#e6b83c")
            c_crm = lin_c("#a61942")
            c_brn = lin_c("#472615")
            alb = np.where(in_gold_plate[..., None], c_gld[None, None, :] * (0.85 + 0.25 * flute[..., None]), np.where(in_strap[..., None], c_brn[None, None, :], c_crm[None, None, :]))
            rgh = np.where(in_gold_plate, 0.22, np.where(in_strap, 0.46, 0.42)).astype(np.float32)
            met = np.where(in_gold_plate, 0.95, 0.03).astype(np.float32)
            hgt = np.where(in_gold_plate, 0.68 + 0.26 * flute, np.where(in_strap, 0.64, 0.38)).astype(np.float32)
            return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32)}

        grv_sh.custom_pbr_fn = _ogm_greave_pbr
        fur_top_s = limb_tube(f"{px}_greave_fur_{side_nm[0]}", foot_j + (knee_j - foot_j) * 0.78, foot_j + (knee_j - foot_j) * 0.89, 0.0195, p_fur, n=20, rows=4, role="band", side=side_nm[0])
        fur_top_s.pbr = {"fur": "plush", "roughness": 0.85, "metallic": 0.0}
        fur_top_s.custom_pbr_fn = lambda sh_h, W: plush_fur_pbr(sh_h, W, rep_u=16.0, rep_v=4.0)
        ft_pts.extend([grv_sh, fur_top_s])
    items.append(compile_hero_piece(cid, f"{px}_gold_greave_sandals", "Crimson & Embossed 24k Gold Shin-Greaves over Fur-Trimmed Sandals", "feet", ft_pts, open_feet=True))

    # --- 6. BACK (`ogm_{s}_bow_quiver_pack`): Curved recurve bow (with crimson tassel) + black-fletched arrow quiver ---
    bk_pts = lib.build_quiver_or_case_back(f"{px}_quiver", torso_ent, p_lthr, p_belt, p_gold, fletch_paint=P("ogm_fletch_black", 0.05, fabric="plumage.feathers.raptor"), n_projectiles=6, tilt_x=-0.14)
    _, oc_bk = lib.dorsal_pack_pad(f"{px}_ref", torso_ent, p_lthr)
    bow_arc = [
        oc_bk + np.array([0.14, 0.045, -0.26]),
        oc_bk + np.array([0.02, 0.052, -0.06]),
        oc_bk + np.array([-0.15, 0.050, 0.13]),
        oc_bk + np.array([-0.28, 0.036, 0.27]),
    ]
    bow_pt = lib.capped_tube(f"{px}_recurve_bow", bow_arc, 0.0145, 0.0115, p_belt, n=10, rigid_joint="Spine2")
    bow_pt.no_conform = True
    siyah_tip = bow_arc[-1]
    siyah_gold = lib.capped_tube(f"{px}_bow_siyah", [bow_arc[-2] * 0.25 + siyah_tip * 0.75, siyah_tip + np.array([-0.026, -0.01, 0.032])], 0.0125, 0.007, p_gold, n=8, rigid_joint="Spine2")
    siyah_gold.no_conform = True
    tassel_cap = rosette(f"{px}_tassel_cap", siyah_tip + np.array([-0.022, -0.01, 0.01]), np.array([0.0, 0.0, 1.0]), np.array([1.0, 0.0, 0.0]), 0.010, p_gold, n=10, thick=0.012, rigid_joint="Spine2")
    tassel_cap.no_conform = True
    tassel_bow = lib.capped_tube(f"{px}_bow_tassel", [siyah_tip + np.array([-0.022, -0.01, 0.008]), siyah_tip + np.array([-0.026, -0.01, -0.155])], 0.006, 0.020, p_crimson, n=10, rigid_joint="Spine2")
    tassel_bow.no_conform = True
    bk_pts.extend([bow_pt, siyah_gold, tassel_cap, tassel_bow])
    items.append(compile_hero_piece(cid, f"{px}_bow_quiver_pack", "Recurve Bow with Crimson Tassel & Black-Fletched Quiver", "back", bk_pts))

    return items


# ===========================================================================================================
# 7. CHARACTER 2: JONA · LEADER OF THE BATTERED ISLE EXILES (`islanders.npc_jona_battered_isle_leader`)
# ===========================================================================================================

def build_jona_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "islanders"
    px = f"jon_{s}"
    items: List[Dict[str, Any]] = []

    p_sage = P("jon_sage_hemp", 0.06, fabric="cloth.ramie.stepped")
    p_linen = P("jon_white_linen", 0.06, fabric="cloth.linen.sea")
    p_sash_wht = P("jon_sash_white", 0.05, fabric="cloth.linen.sea")
    p_beard = P("jon_beard_white", 0.06, fabric="fur.yak")
    p_bead = P("jon_walnut_bead", 0.04, fabric="leather.polished")
    p_iron = P("jon_slate_iron", 0.04, fabric="metal.iron")
    p_crimson = P("jon_sash_crimson", 0.06, fabric="cloth.cotton.coarse")
    p_gourd = P("jon_gourd_yellow", 0.03, fabric="ceramic.mask.porcelain")
    p_pants = P("jon_umber_pants", 0.07, fabric="cloth.cotton.coarse")
    p_cord = P("jon_cord_tan", 0.06, fabric="leather.buckskin")

    def _white_hair_beard_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        strands = 0.5 + 0.5 * np.sin(u * 42.0 + 0.6 * np.cos(v * 18.0))
        c_hi = lin_c("#f6f4ee")
        c_lo = lin_c("#ccc7ba")
        alb = c_lo[None, None, :] * (1.0 - 0.72 * strands[..., None]) + c_hi[None, None, :] * (0.72 * strands[..., None])
        return {
            "albedo_lin": alb,
            "roughness": np.full((sh_h, W), 0.64, np.float32),
            "metallic": np.zeros((sh_h, W), np.float32),
            "height": (0.35 + 0.50 * strands).astype(np.float32),
            "ao": (0.82 + 0.18 * strands).astype(np.float32),
        }

    def _jona_sage_tunic_pbr(part_ref: Part, cross_lapel: bool = True) -> Callable[[int, int], Dict[str, Any]]:
        """Rich muted sage-celadon green (`#65826c`) slub-hemp weave — NEVER washed out to sandy burlap!"""
        def _fn(sh_h: int, W: int) -> Dict[str, Any]:
            xyz, ctr = sample_part_xyz_on_uv(part_ref, sh_h, W)
            px_w, py_w, pz_w = xyz[..., 0], xyz[..., 1], xyz[..., 2]
            dy = py_w - ctr[..., 1]
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            slub = 0.92 + 0.10 * np.sin(u * 130.0) * np.cos(v * 115.0)
            folds = 0.93 + 0.11 * np.cos(px_w * 58.0 + v * 4.5)
            c_sage = lin_c("#65826c")
            c_trim = lin_c("#4d6954")
            c_seam = lin_c("#374d3d")
            alb = c_sage[None, None, :] * (slub * folds)[..., None]
            hgt = (0.45 * slub * folds).astype(np.float32)
            ao = (0.88 + 0.12 * folds / 1.04).astype(np.float32)
            if cross_lapel:
                # Diagonal martial cross-wrap (`surplice`) lapel crossing from left shoulder to right waist!
                x_diag = 0.065 - 0.155 * v
                d_lap = px_w - x_diag
                in_collar_band = (dy < -0.015) & (d_lap > -0.026) & (d_lap < 0.006)
                in_seam_line = (dy < -0.015) & (np.abs(d_lap + 0.026) < 0.004)
                alb = np.where(in_collar_band[..., None], c_trim[None, None, :] * slub[..., None], alb)
                alb = np.where(in_seam_line[..., None], c_seam[None, None, :], alb)
                hgt = np.where(in_collar_band, 0.72, np.where(in_seam_line, 0.18, hgt)).astype(np.float32)
                ao = np.where(in_seam_line, 0.62, ao).astype(np.float32)
            return {
                "albedo_lin": alb.astype(np.float32),
                "roughness": np.full((sh_h, W), 0.80, np.float32),
                "metallic": np.zeros((sh_h, W), np.float32),
                "height": hgt,
                "ao": ao,
            }
        return _fn

    def _slate_sode_pbr(cols: int = 4, rows: int = 1) -> Callable[[int, int], Dict[str, Any]]:
        """Matte dark charcoal-slate rectangular laced iron/lacquer *sode* plates (`#3d434b`, `metal=0.55`, `rough=0.42`)."""
        def _fn(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            u_f = np.clip(u * 2.0, 0.0, 1.0)
            cu = (u_f * cols) % 1.0
            rv = (v * rows) % 1.0
            seam = (cu < 0.06) | (cu > 0.94) | (rv < 0.08) | (rv > 0.92)
            rim = (u < 0.50) & ((u_f < 0.04) | (u_f > 0.96) | (v < 0.09) | (v > 0.91))
            lace = (u < 0.50) & ((np.abs(cu - 0.32) < 0.05) | (np.abs(cu - 0.68) < 0.05)) & ((rv < 0.28) | (rv > 0.74))
            rivet = (u < 0.50) & (np.hypot((cu - 0.50) / 0.11, (rv - 0.50) / 0.14) < 1.0)
            c_slt = lin_c("#3d434b")
            c_drk = lin_c("#22262c")
            c_riv = lin_c("#58606b")
            alb = np.where(lace[..., None] | seam[..., None], c_drk[None, None, :], np.where(rivet[..., None], c_riv[None, None, :], c_slt[None, None, :]))
            rgh = np.where(lace, 0.76, np.where(rivet | rim, 0.36, 0.42)).astype(np.float32)
            met = np.where(lace, 0.04, 0.55).astype(np.float32)
            hgt = np.where(lace, 0.74, np.where(seam, 0.16, np.where(rivet | rim, 0.84, 0.50))).astype(np.float32)
            ao = np.where(seam, 0.58, 0.94).astype(np.float32)
            return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao}
        return _fn

    # --- 1. HEAD (`jon_{s}_ascetic_brows_beard`): Bald crown + feathery white temple tufts, bushy brows & pointed beard ---
    a, b, up, bk, left, f_nose, f_eyes, f_brow, _, _ = head_landmarks_exact()
    a_s = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    b_s = np.array([0.0, float(b[1]), float(b[2])], dtype=np.float64)
    h_ab = float(np.linalg.norm(b_s - a_s))
    up_u = (b_s - a_s) / max(h_ab, 1e-6)
    fwd = np.array([0.0, -1.0, 0.0], dtype=np.float64)
    rgt = np.array([1.0, 0.0, 0.0], dtype=np.float64)

    def _skin_pt(f_h: float, az: float, clr: float = 0.008) -> np.ndarray:
        c_ax = a_s + up_u * (f_h * h_ab)
        d_r = fwd * math.cos(az) + rgt * math.sin(az)
        t_in = first_hit(c_ax + d_r * 0.30, -d_r, maxd=0.30)
        r_sk = (0.30 - float(t_in)) if (t_in is not None and 0.035 < (0.30 - float(t_in)) < 0.190) else 0.095
        return c_ax + d_r * (r_sk + clr)

    h_parts: List[Part] = []
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        # Bushy expressive white ascetic eyebrows flaring outward & upward (`eyes 100% open`)
        b0 = _skin_pt(f_brow + 0.015, sgn * 0.10, 0.008)
        b1 = _skin_pt(f_brow + 0.038, sgn * 0.27, 0.014)
        b2 = _skin_pt(f_brow + 0.062, sgn * 0.46, 0.025)
        br_p = lib.capped_tube(f"{px}_brow_{tag}", [b0, b1, b2], 0.0105, 0.0038, p_beard, n=8, rigid_joint="Head")
        br_p.custom_pbr_fn = _white_hair_beard_pbr
        h_parts.append(br_p)
        # Layered swept-back white temple & ear-side hair tufts (bald top dome!)
        for k_t, (f_t, az_t, lift_z) in enumerate(((0.50, 0.54, 0.026), (0.42, 0.58, 0.018), (0.33, 0.62, 0.008), (0.24, 0.66, -0.004))):
            t0 = _skin_pt(f_t, sgn * az_t, 0.006)
            t1 = _skin_pt(f_t + 0.03, sgn * (az_t + 0.18), 0.018)
            t2 = t1 - fwd * 0.042 + rgt * (sgn * 0.022) + up_u * lift_z
            tf_p = lib.capped_tube(f"{px}_tuft_{tag}_{k_t}", [t0, t1, t2], 0.0145, 0.0038, p_beard, n=8, rigid_joint="Head")
            tf_p.custom_pbr_fn = _white_hair_beard_pbr
            h_parts.append(tf_p)
        # Full sweeping white mustache
        m0 = _skin_pt(f_nose - 0.075, sgn * 0.03, 0.011)
        m1 = _skin_pt(f_nose - 0.105, sgn * 0.22, 0.017)
        m2 = _skin_pt(f_nose - 0.185, sgn * 0.38, 0.022)
        st_p = lib.capped_tube(f"{px}_stache_{tag}", [m0, m1, m2], 0.0125, 0.0042, p_beard, n=8, rigid_joint="Head")
        st_p.custom_pbr_fn = _white_hair_beard_pbr
        h_parts.append(st_p)

    # Full pointed white ascetic beard (9 converging sculpted locks framing jaw cleanly)
    chin_apex = _skin_pt(-0.04, 0.0, 0.024) - up_u * 0.105 + fwd * 0.020
    for k_b, az_b in enumerate(np.linspace(-0.40, 0.40, 9)):
        u_mid = 1.0 - abs(az_b) / 0.46
        j0 = _skin_pt(0.06 + 0.09 * (1.0 - u_mid), az_b, 0.009)
        j1 = _skin_pt(-0.04, az_b * 0.72, 0.020) - up_u * (0.032 * u_mid)
        j2 = chin_apex + rgt * (az_b * 0.028) + up_u * (0.032 * (1.0 - u_mid))
        bd_p = lib.capped_tube(f"{px}_beard_{k_b}", [j0, j1, j2], 0.0165, 0.0042, p_beard, n=8, rigid_joint="Head")
        bd_p.custom_pbr_fn = _white_hair_beard_pbr
        h_parts.append(bd_p)

    items.append(compile_hero_piece(cid, f"{px}_ascetic_brows_beard", "Ascetic Master's White Temple-Tufts, Long Brows & Pointed Beard", "head", h_parts, covers_hair=False, covers_face=False))

    # --- 2. TORSO (`jon_{s}_exile_mala_tunic`, `open_torso=True`!): True sage-celadon tunic, white cowl, 16 walnut beads, rectangular sode & gourds ---
    tunic = torso_tube(f"{px}_tunic", core.TOP - 0.014, core.WAIST - 0.054, ease=0.019, paint=p_sage, n=52, rows=20)
    x_arm_lim = abs(float(J("LeftArm")[0])) - 0.022
    for r_i in range(tunic.P.shape[0]):
        z_r = float(tunic.P[r_i, :, 2].mean())
        if z_r > core.SHOULDER - 0.065:
            t_sh = min(1.0, (z_r - (core.SHOULDER - 0.065)) / 0.09)
            cap_x = x_arm_lim * (1.0 - 0.22 * t_sh) + 0.09 * (0.22 * t_sh)
            tunic.P[r_i, :, 0] = np.clip(tunic.P[r_i, :, 0], -cap_x, cap_x)
    tunic.custom_pbr_fn = _jona_sage_tunic_pbr(tunic, cross_lapel=True)

    # Thick sculpted white linen cowl-scarf around neck (`#edeae0`)
    scarf = lib.proud_collar_shawl(f"{px}_white_scarf", 0.106, p_linen, [tunic], drop=0.086, clearance=0.012)

    def _white_cowl_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        drape = 0.5 + 0.5 * np.sin(v * 5.0 * math.pi + 0.8 * np.cos(u * 6.0 * math.pi))
        weave = 0.95 + 0.08 * np.sin(u * 140.0) * np.cos(v * 90.0)
        c_hi = lin_c("#f2efe6")
        c_lo = lin_c("#cfc9ba")
        alb = (c_lo[None, None, :] * (1.0 - 0.76 * drape[..., None]) + c_hi[None, None, :] * (0.76 * drape[..., None])) * weave[..., None]
        return {
            "albedo_lin": alb.astype(np.float32),
            "roughness": np.full((sh_h, W), 0.78, np.float32),
            "metallic": np.zeros((sh_h, W), np.float32),
            "height": (0.30 + 0.52 * drape).astype(np.float32),
            "ao": (0.78 + 0.22 * drape).astype(np.float32),
        }

    scarf.custom_pbr_fn = _white_cowl_pbr
    baldric = lib.proud_sash_baldric(f"{px}_gourd_strap", p_cord, [tunic], width=0.036)

    # 16 Rich Dark-Walnut 3D Sculpted Prayer-Bead Spheres (`#593016`, `rough=0.42`) contrasting boldly against sage tunic & white cowl!
    def _walnut_bead_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        grain = 0.5 + 0.5 * np.sin(v * 22.0 + 1.4 * np.sin(u * 12.0))
        c_hi = lin_c("#6e3d1d")
        c_lo = lin_c("#3d1e0b")
        alb = c_lo[None, None, :] * (1.0 - 0.65 * grain[..., None]) + c_hi[None, None, :] * (0.65 * grain[..., None])
        return {
            "albedo_lin": alb,
            "roughness": (0.38 + 0.08 * (1.0 - grain)).astype(np.float32),
            "metallic": np.zeros((sh_h, W), np.float32),
            "height": (0.42 + 0.28 * grain).astype(np.float32),
            "ao": np.full((sh_h, W), 0.94, np.float32),
        }

    mala_pts: List[Part] = []
    n_beads = 16
    for bi in range(n_beads):
        ang_m = (bi / float(n_beads)) * 2.0 * math.pi
        front_drop = max(0.0, -math.cos(ang_m)) ** 1.12
        pz_b = (core.TOP - 0.028) - 0.148 * front_drop
        rx_b = 0.095 + 0.028 * math.sin(math.pi * front_drop)
        tgt_b = np.array([math.sin(ang_m) * rx_b, math.cos(ang_m) * 0.148, pz_b], dtype=np.float64)
        p_surf, _ = lib.anchor_on_part([tunic, scarf], tgt_b, sink=-0.018)
        p_surf[2] = min(float(p_surf[2]), float(core.TOP) - 0.024)
        bd = blob(f"{px}_mala_{bi}", p_surf, (0.037, 0.037, 0.037), p_bead, n=12, rows=7, rigid_joint="Spine2", role="band")
        bd.no_conform = True
        bd.custom_pbr_fn = _walnut_bead_pbr
        mala_pts.append(bd)

    # Flat-arched rectangular 3-lame dark charcoal-slate laced iron/lacquer shoulder *sode* (`#3d434b`, `metal=0.55`, `rough=0.42`)!
    sode_parts: List[Part] = []
    arm_ties: List[Part] = []
    for side_nm in (L, R):
        sgn_sd = 1.0 if side_nm == L else -1.0
        aj, ej = J(side_nm + "Arm"), J(side_nm + "ForeArm")
        u_arm = (ej - aj) / max(float(np.linalg.norm(ej - aj)), 1e-6)
        ap_ax = np.array([0.0, 1.0, 0.0], dtype=np.float64)  # front (-Y) to back (+Y) across rectangular sode
        out_ax = np.cross(u_arm, ap_ax) * (-sgn_sd)
        out_ax /= max(float(np.linalg.norm(out_ax)), 1e-6)
        if out_ax[2] < 0.0:
            out_ax = -out_ax
        for k_l in range(3):
            f0 = -0.08 + k_l * 0.145
            f1 = f0 + 0.175
            hw_ap = 0.078 - 0.004 * k_l
            Q_sd = np.zeros((4, 9, 3), dtype=np.float64)
            for ri_s, tf_s in enumerate(np.linspace(f0, f1, 4)):
                c_a = aj + (ej - aj) * float(tf_s)
                for cj_s, uf_s in enumerate(np.linspace(-1.0, 1.0, 9)):
                    arch_drop = 0.056 + 0.005 * k_l - 0.022 * (uf_s * uf_s)
                    Q_sd[ri_s, cj_s] = c_a + out_ax * arch_drop + ap_ax * (uf_s * hw_ap)
            sd_lame = pf.solidify_plate_grid(
                f"{px}_sode_{k_l}_{side_nm[0]}", Q_sd, p_iron, ref_origin=aj,
                thick=0.0040, rim_lip=0.0014, rigid_joint=side_nm + "Arm", role="pauldron", side=side_nm[0], no_conform=True,
            )
            sd_lame.custom_pbr_fn = _slate_sode_pbr(cols=4, rows=1)
            sode_parts.append(sd_lame)

        arm_ties.append(limb_tube(f"{px}_bicep_tie_{side_nm[0]}", None, None, 0.0090, p_cord, n=18, rows=3, path=[aj + (ej - aj) * 0.44, aj + (ej - aj) * 0.53], bvh=core.BVH_A, role="sleeve", side=side_nm[0]))

    # Layered crimson (`#bf2824`) & white (`#f0ede4`) knotted martial waist sashes + 2-band crimson-striped white sash tails!
    red_sash = lib.proud_waist_belt(f"{px}_red_sash", core.WAIST - 0.038, core.WAIST + 0.036, p_crimson, [tunic, baldric])
    wht_sash = lib.proud_waist_belt(f"{px}_wht_sash", core.WAIST - 0.018, core.WAIST + 0.020, p_sash_wht, [red_sash])
    knot_anc, _ = lib.anchor_on_part(wht_sash, [0.0, -0.19, core.WAIST + 0.002], sink=-0.008)
    sash_knot = blob(f"{px}_sash_knot", knot_anc, (0.044, 0.032, 0.038), p_sash_wht, n=12, rows=6, rigid_joint="Hips", role="band")
    sash_knot.no_conform = True

    def _jona_sash_tail_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        """Crisp white sash tail (`#f0ede4`) with TWO crimson stripes (`#bf2824`) near the tip + crimson tip hem!"""
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        band1 = (v > 0.72) & (v < 0.77)
        band2 = (v > 0.82) & (v < 0.87)
        tip_red = v > 0.91
        is_red = band1 | band2 | tip_red
        weave = 0.94 + 0.10 * np.sin(u * 60.0) * np.cos(v * 90.0)
        c_wht = lin_c("#f0ede4")
        c_red = lin_c("#bf2824")
        alb = np.where(is_red[..., None], c_red[None, None, :] * weave[..., None], c_wht[None, None, :] * weave[..., None])
        return {
            "albedo_lin": alb.astype(np.float32),
            "roughness": np.full((sh_h, W), 0.76, np.float32),
            "metallic": np.zeros((sh_h, W), np.float32),
            "height": np.where(is_red, 0.62, 0.46 * weave).astype(np.float32),
            "ao": np.full((sh_h, W), 0.94, np.float32),
        }

    st1_top, _ = lib.anchor_on_part(wht_sash, [0.012, -0.19, core.WAIST + 0.005], sink=-0.006)
    st1_pts = [st1_top + np.array([0.014 * t, -0.018 * t, -0.192 * t]) for t in np.linspace(0.0, 1.0, 9)]
    sash_tail_1 = ribbon_strip(
        f"{px}_sash_tail_v", st1_pts, list(np.linspace(0.040, 0.054, 9)),
        [0.0, -1.0, 0.0], p_sash_wht, rigid_joint="Hips", thick=0.0045,
    )
    sash_tail_1.custom_pbr_fn = _jona_sash_tail_pbr

    st2_top, _ = lib.anchor_on_part(wht_sash, [-0.016, -0.19, core.WAIST + 0.002], sink=-0.006)
    st2_pts = [st2_top + np.array([-0.138 * t, -0.012 * math.sin(math.pi * t), -0.085 * t]) for t in np.linspace(0.0, 1.0, 9)]
    sash_tail_2 = ribbon_strip(
        f"{px}_sash_tail_r", st2_pts, list(np.linspace(0.038, 0.050, 9)),
        [0.0, -1.0, 0.0], p_sash_wht, rigid_joint="Hips", thick=0.0045,
    )
    sash_tail_2.custom_pbr_fn = _jona_sash_tail_pbr

    # Two rich golden-ochre double-gourd calabashes (`#dfa028`) lashed at his left hip (`+X`)!
    gourd_pts: List[Part] = []
    for gi, (tgt_g, dz_drop) in enumerate((([0.175, -0.085, core.WAIST - 0.020], -0.050), ([0.192, 0.015, core.WAIST - 0.016], -0.044))):
        g_anc, _ = lib.anchor_on_part(red_sash, tgt_g, sink=-0.014)
        gc = g_anc + np.array([0.006, 0.0, dz_drop], dtype=np.float64)
        g_hi = blob(f"{px}_gourd_hi_{gi}", g_anc - np.array([0.0, 0.0, 0.008]), (0.042, 0.042, 0.044), p_gourd, n=12, rows=6, rigid_joint="Hips", role="band")
        g_lo = blob(f"{px}_gourd_lo_{gi}", gc - np.array([0.0, 0.0, 0.018]), (0.062, 0.062, 0.064), p_gourd, n=14, rows=7, rigid_joint="Hips", role="band")
        g_tie = lib.capped_tube(f"{px}_gourd_tie_{gi}", [g_anc - np.array([0.0, 0.0, 0.022]), g_anc - np.array([0.0, 0.0, 0.038])], 0.023, 0.023, p_crimson, n=10, rigid_joint="Hips")
        g_plug = lib.capped_tube(f"{px}_gourd_plug_{gi}", [g_anc + np.array([0.0, 0.0, 0.012]), g_anc + np.array([0.0, 0.0, 0.028])], 0.010, 0.008, p_bead, n=8, rigid_joint="Hips")
        for gp_i in (g_lo, g_hi, g_tie, g_plug):
            gp_i.no_conform = True
        gourd_pts.extend([g_lo, g_hi, g_tie, g_plug])

    t_parts = [tunic, scarf, baldric] + mala_pts + sode_parts + arm_ties + [red_sash, wht_sash, sash_knot, sash_tail_1, sash_tail_2] + gourd_pts
    torso_ent = compile_hero_piece(cid, f"{px}_exile_mala_tunic", "Sage-Celadon Cross-Wrap Tunic, 16 Walnut Mala Beads, Slate Sode & Calabashes", "torso", t_parts, open_torso=True)
    items.append(torso_ent)

    # --- 3. GLOVES (`jon_{s}_iron_wrap_bracers`): Rectangular charcoal-slate splint-plates over crisscrossed white wraps ---
    def _crisscross_puttee_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        b1 = np.abs(((v * 6.5 + u * 1.3) % 1.0) - 0.5) * 2.0
        b2 = np.abs(((v * 6.5 - u * 1.3) % 1.0) - 0.5) * 2.0
        seam = np.minimum(b1, b2) < 0.13
        c_w = lin_c("#edeae0")
        c_s = lin_c("#b8b2a2")
        alb = np.where(seam[..., None], c_s[None, None, :], c_w[None, None, :])
        return {
            "albedo_lin": alb,
            "roughness": np.full((sh_h, W), 0.78, np.float32),
            "metallic": np.zeros((sh_h, W), np.float32),
            "height": np.where(seam, 0.24, 0.68).astype(np.float32),
            "ao": np.where(seam, 0.66, 0.95).astype(np.float32),
        }

    glv_pts: List[Part] = []
    for side_nm in (L, R):
        ej, hj = J(side_nm + "ForeArm"), J(side_nm + "Hand")
        wrap_f = limb_tube(f"{px}_linen_wrap_{side_nm[0]}", None, None, 0.0115, p_linen, n=20, rows=8, ease_end=0.0095, path=[ej + (hj - ej) * 0.22, ej + (hj - ej) * 0.88], bvh=core.BVH_A, role="sleeve", side=side_nm[0])
        wrap_f.custom_pbr_fn = _crisscross_puttee_pbr
        sgn_s = 1.0 if side_nm == L else -1.0
        out_hint = np.array([0.75 * sgn_s, 0.20, 0.62], dtype=np.float64)
        out_hint /= np.linalg.norm(out_hint)
        R_w, C_w = wrap_f.P.shape[:2]
        c_mid = wrap_f.P[R_w // 2].mean(axis=0)
        dots = (wrap_f.P[R_w // 2] - c_mid[None, :]) @ out_hint
        best_c = int(np.argmax(dots))
        cols_sp = [(best_c + dc) % C_w for dc in range(-3, 4)]
        Q_sp = np.zeros((6, len(cols_sp), 3), dtype=np.float64)
        for ri_s, rw_i in enumerate(range(1, 7)):
            cr_w = wrap_f.P[rw_i].mean(axis=0)
            for cj_s, cw_i in enumerate(cols_sp):
                v_rad = wrap_f.P[rw_i, cw_i] - cr_w
                v_u = v_rad / max(float(np.linalg.norm(v_rad)), 1e-6)
                Q_sp[ri_s, cj_s] = wrap_f.P[rw_i, cw_i] + v_u * 0.0055
        splint = pf.solidify_plate_grid(f"{px}_iron_splint_{side_nm[0]}", Q_sp, p_iron, ref_origin=c_mid, thick=0.0038, rim_lip=0.0014, rigid_joint=side_nm + "ForeArm", role="cuff", side=side_nm[0], no_conform=True)
        splint.is_arm = True
        splint.custom_pbr_fn = _slate_sode_pbr(cols=2, rows=1)
        glv_pts.extend([wrap_f, splint])
    items.append(compile_hero_piece(cid, f"{px}_iron_wrap_bracers", "Slate-Iron Forearm Splint-Plates & White Linen Wraps", "gloves", glv_pts))

    # --- 4. LEGS (`jon_{s}_exile_cropped_trousers`, `legged=True`): Asymmetric sage-celadon lower tunic + umber cropped trousers ---
    tr_pts = list(trousers(f"{px}_cropped_pants", p_pants, ease=0.018, ease_end=0.0095, bag=0.038, cuff=core.KNEE - 0.055))
    tunic_skirt = torso_tube(
        f"{px}_sage_lower_tunic", core.CROTCH - 0.055, core.WAIST + 0.018, ease=0.017, ease_bottom=0.024,
        paint=p_sage, n=52, rows=12, hang_from=core.WAIST - 0.018, flare=0.042,
    )
    # Asymmetric martial wrap hem (angling slightly lower toward front-left like the painting!) + conform cleanly outside trousers
    inner_jp = np.vstack([tp.P.reshape(-1, 3) for tp in tr_pts])
    Q_jt = tunic_skirt.P.copy()
    for ri in range(Q_jt.shape[0]):
        vr = ri / float(max(Q_jt.shape[0] - 1, 1))
        pz = float(Q_jt[ri, :, 2].mean())
        c2 = spine_at(pz)[:2]
        zm = np.abs(inner_jp[:, 2] - pz) <= 0.032
        iv = inner_jp[zm] if zm.any() else inner_jp
        for cj in range(Q_jt.shape[1]):
            dx, dy = float(Q_jt[ri, cj, 0] - c2[0]), float(Q_jt[ri, cj, 1] - c2[1])
            rc = math.hypot(dx, dy)
            if rc > 1e-6:
                u_d = np.array([dx / rc, dy / rc])
                iv_d = iv[:, :2] - c2[None, :]
                iv_r = np.hypot(iv_d[:, 0], iv_d[:, 1])
                sec = (iv_d @ u_d) / np.maximum(iv_r, 1e-6) >= math.cos(0.34)
                r_req = (float(iv_r[sec].max()) + 0.012) if sec.any() else rc
                Q_jt[ri, cj, 0] = c2[0] + u_d[0] * max(rc, r_req)
                Q_jt[ri, cj, 1] = c2[1] + u_d[1] * max(rc, r_req)
            # Asymmetric front wrap drop (`+X` left-front dips ~3cm lower)
            Q_jt[ri, cj, 2] -= 0.028 * vr * max(0.0, dx / 0.16) * max(0.0, -dy / 0.14)
    tunic_skirt.P = Q_jt
    tunic_skirt.cloth = None
    tunic_skirt.no_conform = True
    tunic_skirt.custom_pbr_fn = _jona_sage_tunic_pbr(tunic_skirt, cross_lapel=False)

    # Tuck `tr_pts[0]` (`_seat`) strictly -10mm inside `tunic_skirt` so zero brown Z-fighting at lower abdomen!
    if tr_pts and getattr(tr_pts[0], "P", None) is not None:
        tr_pts[0].no_conform = True
        jt_v = tunic_skirt.P.reshape(-1, 3)
        for ri_s in range(tr_pts[0].P.shape[0]):
            pz_s = float(tr_pts[0].P[ri_s, :, 2].mean())
            c2_s = spine_at(pz_s)[:2]
            zm_s = np.abs(jt_v[:, 2] - pz_s) <= 0.035
            sv = jt_v[zm_s] if zm_s.any() else jt_v
            for cj_s in range(tr_pts[0].P.shape[1]):
                dx_s = float(tr_pts[0].P[ri_s, cj_s, 0] - c2_s[0])
                dy_s = float(tr_pts[0].P[ri_s, cj_s, 1] - c2_s[1])
                rc_s = math.hypot(dx_s, dy_s)
                if rc_s > 1e-6:
                    u_s = np.array([dx_s / rc_s, dy_s / rc_s])
                    sv_d = sv[:, :2] - c2_s[None, :]
                    sv_r = np.hypot(sv_d[:, 0], sv_d[:, 1])
                    sec_s = (sv_d @ u_s) / np.maximum(sv_r, 1e-6) >= math.cos(0.36)
                    if sec_s.any():
                        r_cap = max(0.04, float(sv_r[sec_s].min()) - 0.010)
                        if rc_s > r_cap:
                            tr_pts[0].P[ri_s, cj_s, 0] = c2_s[0] + u_s[0] * r_cap
                            tr_pts[0].P[ri_s, cj_s, 1] = c2_s[1] + u_s[1] * r_cap

    for side_nm in (L, R):
        kj, fj = J(side_nm + "Leg"), J(side_nm + "Foot")
        p_tie = kj + (fj - kj) * 0.14
        tr_pts.append(limb_tube(f"{px}_knee_cord_{side_nm[0]}", p_tie, p_tie + np.array([0.0, 0.0, 0.024]), 0.012, p_pants, n=18, rows=3, role="band", side=side_nm[0]))
    items.append(compile_hero_piece(cid, f"{px}_exile_cropped_trousers", "Asymmetric Sage Lower Tunic & Bloused Umber Cropped Martial Trousers", "legs", tr_pts + [tunic_skirt], legged=True))

    # --- 5. FEET (`jon_{s}_white_shin_wraps`, `open_feet=True`!): Crisscrossed white cloth shin-puttees (bare feet!) ---
    ft_pts: List[Part] = []
    for side_nm in (L, R):
        fj, kj = J(side_nm + "Foot"), J(side_nm + "Leg")
        puttee = limb_tube(f"{px}_puttee_{side_nm[0]}", fj + (kj - fj) * 0.16, fj + (kj - fj) * 0.82, 0.0098, p_linen, n=20, rows=9, role="band", side=side_nm[0])
        puttee.custom_pbr_fn = _crisscross_puttee_pbr
        ft_pts.append(puttee)
    items.append(compile_hero_piece(cid, f"{px}_white_shin_wraps", "Crisscrossed White Linen Shin-Puttees (Bare Ascetic Feet)", "feet", ft_pts, open_feet=True))

    # --- 6. BACK (`jon_{s}_fluttering_scarf_tails`): Twin draped white linen scarf tails flowing behind shoulders ---
    pad_sc, oc_sc = lib.dorsal_pack_pad(f"{px}_scarf_knot", torso_ent, p_linen, w_pad=0.10, h_pad=0.08, z_center=core.SHOULDER + 0.012, gap=0.005, thick=0.016)
    pad_sc.custom_pbr_fn = _white_cowl_pbr
    bk_pts_j: List[Part] = [pad_sc]
    for idx_t, (dx_end, dz_drop) in enumerate(((-0.065, -0.22), (0.075, -0.28))):
        s_pts = [
            oc_sc + np.array([dx_end * 0.18, 0.008, 0.008]),
            oc_sc + np.array([dx_end * 0.55, 0.024, dz_drop * 0.42]),
            oc_sc + np.array([dx_end * 0.85, 0.032, dz_drop * 0.76]),
            oc_sc + np.array([dx_end, 0.036, dz_drop]),
        ]
        sc_t = ribbon_strip(f"{px}_scarf_tail_{idx_t}", s_pts, [0.036, 0.048, 0.052, 0.038], [0.0, 1.0, 0.0], p_linen, rigid_joint="Spine2", role="drape", thick=0.0042)
        sc_t.custom_pbr_fn = _white_cowl_pbr
        bk_pts_j.append(sc_t)
    items.append(compile_hero_piece(cid, f"{px}_fluttering_scarf_tails", "Twin Draped White Linen Ascetic Scarf Tails", "back", bk_pts_j))

    return items


# ===========================================================================================================
# 8. CHARACTER 3: DAWRON ROC-SNATCHER (`kimr.pc_dawron_roc_snatcher` — 0.00 METAL, 0 WOOD, KIMR GLYPHS!)
# ===========================================================================================================

def build_dawron_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "kimr"
    px = f"dwr_{s}"
    items: List[Dict[str, Any]] = []

    p_osteo = P("dwr_osteoderm_blk", 0.04, fabric="armor.osteoderm.scute")
    p_obs = P("dwr_obsidian", 0.02, fabric="stone.obsidian.pancake_flaked")
    p_ivory = P("dwr_ivory_gold", 0.04, fabric="keratin.beak.hornbill")
    p_dread = P("dwr_dread_white", 0.08, fabric="cloth.felt.boiled")
    p_red = P("dwr_cochineal_red", 0.06, fabric="cloth.wool.fulled")
    p_saffron = P("dwr_saffron_wool", 0.06, fabric="cloth.wool")
    p_hide = P("dwr_hide_charcoal", 0.06, fabric="leather.buckskin")

    def _braided_crimson_sinew_pbr(rep_u: float = 16.0, rep_v: float = 5.0) -> Callable[[int, int], Dict[str, Any]]:
        def _fn(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            strands = 0.5 + 0.5 * np.sin((v * rep_v + 0.35 * np.sin(u * rep_u * 2.0 * math.pi)) * 2.0 * math.pi)
            twist = 0.5 + 0.5 * np.cos((u * rep_u - v * rep_v * 2.0) * 2.0 * math.pi)
            hgt = (0.32 + 0.44 * strands + 0.20 * twist).astype(np.float32)
            c_hi = lin_c("#d92721")
            c_lo = lin_c("#8c1410")
            alb = c_lo[None, None, :] * (1.0 - 0.72 * strands[..., None]) + c_hi[None, None, :] * (0.72 * strands[..., None])
            return {
                "albedo_lin": alb,
                "roughness": np.full((sh_h, W), 0.64, np.float32),
                "metallic": np.zeros((sh_h, W), np.float32),
                "height": hgt,
                "ao": (0.72 + 0.28 * strands).astype(np.float32),
            }
        return _fn

    def _glyph_plate_pbr_fn(variant_idx: int, split_seam: float = 0.48) -> Callable[[int, int], Dict[str, Any]]:
        """High-contrast matte-black Doedicurus osteoderm (`#1a2028`) with wide black frame & bold chalk-white (`#f5f2ea`) Kimr pictographs!"""
        def _fn(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            u_face = np.clip(u * 2.0, 0.0, 1.0)
            # Inset pictograph inside a crisp 14% solid matte-black osteoderm margin so every black plaque silhouette pops!
            in_box = (u < 0.495) & (u_face > 0.14) & (u_face < 0.86) & (v > 0.11) & (v < 0.89)
            u_in = np.clip((u_face - 0.14) / 0.72, 0.0, 1.0)
            v_in = np.clip((v - 0.11) / 0.78, 0.0, 1.0)
            glyph = in_box & (kimr_pictograph_mask(u_in, v_in, variant=variant_idx) > 0.5)
            seam = (split_seam > 0.05) & (np.abs(v - split_seam) < 0.022)
            rim = (u < 0.50) & ((u_face < 0.045) | (u_face > 0.955) | (v < 0.04) | (v > 0.96))
            c_blk = lin_c("#1a2028")
            c_rim = lin_c("#272f3b")
            c_wht = lin_c("#f5f2ea")
            alb = np.where(glyph[..., None] & (~seam[..., None]), c_wht[None, None, :], np.where(rim[..., None], c_rim[None, None, :], c_blk[None, None, :]))
            return {
                "albedo_lin": alb,
                "roughness": np.where(glyph, 0.54, 0.38).astype(np.float32),
                "metallic": np.zeros((sh_h, W), np.float32),
                "height": np.where(seam, 0.14, np.where(glyph, 0.80, np.where(rim, 0.64, 0.46))).astype(np.float32),
                "ao": np.where(seam, 0.56, 0.94).astype(np.float32),
            }
        return _fn

    def _saffron_streamer_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        """Crisp saffron-gold (`#edb224`) streamer with bold cochineal-red (`#cc221d`) Kimr geometric canyon-glyphs!"""
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        u_f = np.clip(u * 2.0, 0.0, 1.0)
        glyph = (u <= 0.52) & (kimr_pictograph_mask(u_f, v, variant=3) > 0.5)
        c_saf = lin_c("#edb224")
        c_red = lin_c("#cc221d")
        alb = np.where(glyph[..., None], c_red[None, None, :], c_saf[None, None, :])
        return {
            "albedo_lin": alb,
            "roughness": np.full((sh_h, W), 0.78, np.float32),
            "metallic": np.zeros((sh_h, W), np.float32),
            "height": np.where(glyph, 0.68, 0.44).astype(np.float32),
            "ao": np.full((sh_h, W), 0.95, np.float32),
        }

    # --- 1. HEAD (`dwr_{s}_raptor_beak_crest`): Mammoth-ivory raptor-beak mask, dread-wraps, red band & 3-prong Roc crest ---
    Q_mk, a_s, up_u, fwd, rgt, _, h_ab = build_outside_in_face_grid(
        0.64, -0.06, az_max=0.45 * math.pi, rows=14, cols=25, clearance=0.019, nose_ridge=0.006
    )
    mask_pt = pf.solidify_plate_grid(f"{px}_cheek_mask", Q_mk, p_osteo, ref_origin=a_s + up_u * (0.35 * h_ab), thick=0.0042, rim_lip=0.0016, rigid_joint="Head", no_conform=True)
    mask_pt.paint = p_osteo

    skull_cap = pf.forged_skull_bowl(f"{px}_dread_crown", p_dread, f_brow=0.62, f_low=-0.08, ease=0.020, rows=12, n=36, medial_comb=0.001)
    skull_cap.paint = p_dread
    h_parts: List[Part] = [skull_cap, mask_pt]

    for k_d, az_d in enumerate(np.linspace(-0.88 * math.pi, 0.88 * math.pi, 14)):
        if abs(az_d) < 0.30 * math.pi:
            continue
        d_xy = fwd * math.cos(az_d) + rgt * math.sin(az_d)
        p0_d = a_s + up_u * (0.60 * h_ab) + d_xy * 0.112
        p1_d = a_s + up_u * (0.20 * h_ab) + d_xy * 0.124
        p2_d = a_s - up_u * (0.28 * h_ab) + d_xy * 0.136 + fwd * (0.026 if abs(az_d) < 0.55 * math.pi else -0.015)
        h_parts.append(lib.capped_tube(f"{px}_dread_{k_d}", [p0_d, p1_d, p2_d], 0.0175, 0.0135, p_dread, n=8, rigid_joint="Head"))

    for sgn_e, tag_e in ((-1.0, "R"), (1.0, "L")):
        eye_p = a_s + up_u * (0.45 * h_ab) + fwd * 0.118 + rgt * (sgn_e * 0.035)
        h_parts.append(rosette(f"{px}_obs_eye_{tag_e}", eye_p, fwd, rgt, 0.017, p_obs, n=12, thick=0.008, rigid_joint="Head"))

    beak_root = a_s + up_u * (0.34 * h_ab) + fwd * 0.116
    beak_pts = [
        beak_root,
        beak_root + fwd * 0.048 - up_u * 0.006,
        beak_root + fwd * 0.094 - up_u * 0.026,
        beak_root + fwd * 0.116 - up_u * 0.056,
    ]
    h_parts.append(lib.capped_tube(f"{px}_raptor_beak", beak_pts, 0.030, 0.0035, p_ivory, n=10, rigid_joint="Head"))
    jaw_pts = [beak_root - up_u * 0.026, beak_root + fwd * 0.064 - up_u * 0.038]
    h_parts.append(lib.capped_tube(f"{px}_beak_mandible", jaw_pts, 0.020, 0.006, p_ivory, n=8, rigid_joint="Head"))

    Q_rb, _, _, _, _, _, _ = build_outside_in_face_grid(0.73, 0.58, az_max=math.pi, rows=5, cols=38, clearance=0.027, nose_ridge=0.0)
    rb_pt = pf.solidify_plate_grid(f"{px}_red_headband", Q_rb[:, :-1], p_red, ref_origin=a_s + up_u * (0.65 * h_ab), thick=0.0038, rim_lip=0.0014, rigid_joint="Head", no_conform=True)
    rb_pt.paint = p_red
    h_parts.append(rb_pt)
    for k_r, dz_r in enumerate((0.02, -0.04)):
        rib_p = [
            a_s + up_u * (0.64 * h_ab) - rgt * 0.118,
            a_s + up_u * ((0.60 + dz_r) * h_ab) - rgt * 0.220 - fwd * 0.035,
            a_s + up_u * ((0.45 + dz_r) * h_ab) - rgt * 0.315 - fwd * 0.065,
        ]
        h_parts.append(ribbon_strip(f"{px}_head_rib_{k_r}", rib_p, [0.022, 0.028, 0.015], fwd, p_red, rigid_joint="Head"))

    crest_base = a_s + up_u * (0.76 * h_ab) + fwd * 0.088
    crest_mid = crest_base + up_u * 0.095 + fwd * 0.028
    h_parts.append(lib.capped_tube(f"{px}_crest_socket", [crest_base, crest_base + up_u * 0.062 + fwd * 0.018], 0.030, 0.016, p_ivory, n=12, rigid_joint="Head"))
    h_parts.append(lib.capped_tube(f"{px}_crest_tine_mid", [crest_mid - up_u * 0.03, crest_mid + up_u * 0.128 + fwd * 0.024], 0.009, 0.0025, p_ivory, n=8, rigid_joint="Head"))
    for sgn_t, tag_t in ((-1.0, "R"), (1.0, "L")):
        tine_p = [
            crest_mid,
            crest_mid + rgt * (sgn_t * 0.035) + up_u * 0.038 + fwd * 0.008,
            crest_mid + rgt * (sgn_t * 0.040) + up_u * 0.108 + fwd * 0.020,
        ]
        h_parts.append(lib.capped_tube(f"{px}_crest_tine_{tag_t}", tine_p, 0.0075, 0.0022, p_ivory, n=8, rigid_joint="Head"))

    items.append(compile_hero_piece(cid, f"{px}_raptor_beak_crest", "Carved Mammoth-Ivory Raptor-Beak Mask, Dread-Wraps & Roc-Trident Crest", "head", h_parts, covers_hair=True, covers_face=True))

    # --- 2. TORSO (`dwr_{s}_osteoderm_pictograph_harness`, `open_torso=True`!): Wide black osteoderm glyph plates & bold red X-ropes ---
    waist_cord = lib.proud_waist_belt(f"{px}_waist_sinew", core.WAIST - 0.036, core.WAIST + 0.028, p_red, host_parts=None)
    waist_cord.custom_pbr_fn = _braided_crimson_sinew_pbr(rep_u=24.0, rep_v=4.0)
    bare_t = lib.bare_trunk_surface_pts()

    # Wider, crisp rectangular matte-black Doedicurus osteoderm pectoral plaque (`x` in [-0.118..+0.118])!
    R_pec, C_pec = 11, 19
    Q_pec = np.zeros((R_pec, C_pec, 3), dtype=np.float64)
    z_pec_hi, z_pec_lo = core.TOP - 0.034, core.WAIST + 0.014
    for ri in range(R_pec):
        vr = ri / float(R_pec - 1)
        pz = z_pec_hi * (1.0 - vr) + z_pec_lo * vr
        zm = (np.abs(bare_t[:, 2] - pz) <= 0.024) & (bare_t[:, 1] < 0.0) & (np.abs(bare_t[:, 0]) <= 0.135)
        y_ant = float(np.percentile(bare_t[zm, 1], 10)) if zm.any() else -0.135
        lame_step = -0.0035 if vr < 0.48 else 0.0
        for cj, xf in enumerate(np.linspace(-0.118, 0.118, C_pec)):
            curve_y = 0.024 * ((xf / 0.118) ** 2)
            Q_pec[ri, cj] = [xf, y_ant - 0.012 + curve_y + lame_step, pz]
    pec_plaque = pf.solidify_plate_grid(f"{px}_pec_osteoderm", Q_pec, p_osteo, ref_origin=spine_at(core.CHEST), thick=0.0058, rim_lip=0.0022, role="band", no_conform=True)
    pec_plaque.paint = p_osteo
    pec_plaque.custom_pbr_fn = _glyph_plate_pbr_fn(0, split_seam=0.48)

    # Matching wide dorsal osteoderm back-plaque
    Q_dbk = np.zeros((9, 15, 3), dtype=np.float64)
    for ri in range(9):
        vr = ri / 8.0
        pz = (core.TOP - 0.042) * (1.0 - vr) + (core.WAIST + 0.026) * vr
        zm = (np.abs(bare_t[:, 2] - pz) <= 0.024) & (bare_t[:, 1] > 0.0) & (np.abs(bare_t[:, 0]) <= 0.125)
        y_pos = float(np.percentile(bare_t[zm, 1], 90)) if zm.any() else 0.114
        for cj, xf in enumerate(np.linspace(0.114, -0.114, 15)):
            Q_dbk[ri, cj] = [xf, y_pos + 0.012 - 0.018 * ((xf / 0.114) ** 2), pz]
    back_plaque = pf.solidify_plate_grid(f"{px}_back_osteoderm", Q_dbk, p_osteo, ref_origin=spine_at(core.CHEST), thick=0.0052, rim_lip=0.0020, role="band", no_conform=True)
    back_plaque.paint = p_osteo
    back_plaque.custom_pbr_fn = _glyph_plate_pbr_fn(0, split_seam=0.48)

    # Thicker, bolder sculpted 3D cochineal-red braided sinew X-ropes + central crimson knot & rib lashings!
    x_ropes: List[Part] = []
    for tag_x, c_hi, c_lo in (("A", C_pec - 1, 0), ("B", 0, C_pec - 1)):
        xr_pts = [
            Q_pec[0, c_hi] + np.array([0.0, -0.007, 0.0]),
            Q_pec[R_pec // 2, C_pec // 2] + np.array([0.0, -0.011, 0.0]),
            Q_pec[-1, c_lo] + np.array([0.0, -0.007, 0.0]),
        ]
        xr = lib.capped_tube(f"{px}_xrope_{tag_x}", xr_pts, 0.0148, 0.0148, p_red, n=10, rigid_joint="Spine2")
        xr.no_conform = True
        xr.custom_pbr_fn = _braided_crimson_sinew_pbr(rep_u=8.0, rep_v=10.0)
        x_ropes.append(xr)

    chest_knot = blob(f"{px}_chest_knot", Q_pec[R_pec // 2, C_pec // 2] + np.array([0.0, -0.014, 0.0]), (0.034, 0.024, 0.034), p_red, n=12, rows=6, rigid_joint="Spine2", role="band")
    chest_knot.no_conform = True
    chest_knot.custom_pbr_fn = _braided_crimson_sinew_pbr(rep_u=8.0, rep_v=6.0)
    x_ropes.append(chest_knot)

    for sgn_rb, tag_rb, col_rb in ((-1.0, "R", 0), (1.0, "L", C_pec - 1)):
        rb_front = Q_pec[R_pec // 2 + 1, col_rb] + np.array([0.0, -0.004, 0.0])
        rb_side = np.array([sgn_rb * 0.155, 0.01, core.WAIST + 0.055], dtype=np.float64)
        rb_back = Q_dbk[5, 0 if sgn_rb > 0 else -1] + np.array([0.0, 0.004, 0.0])
        rib_c = lib.capped_tube(f"{px}_rib_cord_{tag_rb}", [rb_front, rb_side, rb_back], 0.0125, 0.0125, p_red, n=8, rigid_joint="Spine1")
        rib_c.no_conform = True
        rib_c.custom_pbr_fn = _braided_crimson_sinew_pbr(rep_u=8.0, rep_v=8.0)
        x_ropes.append(rib_c)

    # Wide rectangular black Doedicurus shoulder-plaques with bold white Kimr pictographs + saffron glyph streamers!
    pauldrons = pf.forged_pauldrons(f"{px}_sh_osteoderm", p_osteo, trim_paint=p_osteo, lames=2, haute_piece=False, ease=0.028, dr=0.012)
    for pd_i in pauldrons:
        pd_i.paint = p_osteo
        pd_i.custom_pbr_fn = _glyph_plate_pbr_fn(2, split_seam=0.0)

    streamers: List[Part] = []
    for sgn_s, tag_s in ((-1.0, "R"), (1.0, "L")):
        # Front saffron Kimr glyph streamer hanging beside pectoral plate
        st_anc, _ = lib.anchor_on_part(pauldrons, [sgn_s * 0.130, -0.088, core.SHOULDER + 0.016], sink=-0.004)
        st_f = [
            st_anc,
            st_anc + np.array([sgn_s * 0.006, -0.056, -0.065]),
            st_anc + np.array([sgn_s * 0.010, -0.068, -0.165]),
        ]
        st_front = ribbon_strip(f"{px}_saf_streamer_{tag_s}", st_f, [0.044, 0.050, 0.050], [0.0, -1.0, 0.0], p_saffron, rigid_joint="Spine2", thick=0.0042)
        st_front.custom_pbr_fn = _saffron_streamer_pbr
        streamers.append(st_front)

        # Lateral saffron Kimr glyph streamer + crimson sinew ribbon flaring off outer pauldron!
        lat_anc, _ = lib.anchor_on_part(pauldrons, [sgn_s * 0.215, 0.015, core.SHOULDER - 0.015], sink=-0.004)
        st_lat = ribbon_strip(
            f"{px}_lat_streamer_{tag_s}",
            [lat_anc, lat_anc + np.array([sgn_s * 0.075, 0.028, -0.055]), lat_anc + np.array([sgn_s * 0.145, 0.045, -0.105])],
            [0.038, 0.044, 0.042], [0.0, 1.0, 0.0], p_saffron, rigid_joint=f"{'Left' if sgn_s > 0 else 'Right'}Arm", thick=0.0040,
        )
        st_lat.is_arm = True
        st_lat.custom_pbr_fn = _saffron_streamer_pbr
        streamers.append(st_lat)

    t_parts = [waist_cord, pec_plaque, back_plaque] + x_ropes + pauldrons + streamers
    torso_ent = compile_hero_piece(cid, f"{px}_osteoderm_pictograph_harness", "Doedicurus Osteoderm Kimr Pictograph Harness & Sinew X-Ropes", "torso", t_parts, open_torso=True)
    items.append(torso_ent)

    # --- 3. GLOVES (`dwr_{s}_crimson_sinew_wraps`): Cochineal-red braided sinew coils on biceps & wrists ---
    glv_pts: List[Part] = []
    for side_nm in (L, R):
        aj, ej, hj = J(side_nm + "Arm"), J(side_nm + "ForeArm"), J(side_nm + "Hand")
        bicep_w = limb_tube(f"{px}_bicep_sinew_{side_nm[0]}", None, None, 0.0105, p_red, n=20, rows=5, path=[aj + (ej - aj) * 0.34, aj + (ej - aj) * 0.58], bvh=core.BVH_A, role="sleeve", side=side_nm[0])
        bicep_w.custom_pbr_fn = _braided_crimson_sinew_pbr(rep_u=14.0, rep_v=4.0)
        wrist_w = limb_tube(f"{px}_wrist_sinew_{side_nm[0]}", None, None, 0.0100, p_red, n=18, rows=6, path=[ej + (hj - ej) * 0.56, ej + (hj - ej) * 0.90], bvh=core.BVH_A, role="sleeve", side=side_nm[0])
        wrist_w.custom_pbr_fn = _braided_crimson_sinew_pbr(rep_u=12.0, rep_v=5.0)
        glv_pts.extend([bicep_w, wrist_w])
    items.append(compile_hero_piece(cid, f"{px}_crimson_sinew_wraps", "Cochineal-Red Braided Sinew Bicep & Wrist Coils", "gloves", glv_pts))

    # --- 4. LEGS (`dwr_{s}_osteoderm_tasset_kilt`, `legged=True`): Sleek charcoal shorts (bag=0.008) + 3 rectangular black glyph tassets + 5 crimson tassels + saffron apron ---
    breeches = list(trousers(f"{px}_breeches", p_hide, ease=0.010, ease_end=0.0085, bag=0.008, cuff=core.KNEE - 0.030))
    if breeches and getattr(breeches[0], "P", None) is not None:
        breeches[0].no_conform = True

    wa_f_anc, _ = lib.anchor_on_part(breeches, [0.0, -0.16, core.WAIST - 0.024], sink=-0.004)
    y_wa_f = float(wa_f_anc[1])
    saf_loin = ribbon_strip(
        f"{px}_saffron_loin",
        [[0.0, y_wa_f + 0.003, float(wa_f_anc[2])], [0.0, y_wa_f - 0.001, core.CROTCH - 0.05], [0.0, y_wa_f - 0.004, core.KNEE - 0.095]],
        [0.21, 0.23, 0.24], [0.0, -1.0, 0.0], p_saffron, rigid_joint="Hips", thick=0.0045,
    )

    def _saffron_loin_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        du = np.abs(u - 0.25) / 0.25
        border = (u <= 0.52) & ((np.abs(du - 0.84) < 0.07) | (np.abs(v - 0.91) < 0.035))
        c_saf = lin_c("#edb224")
        c_red = lin_c("#cc221d")
        alb = np.where(border[..., None], c_red[None, None, :], c_saf[None, None, :])
        return {
            "albedo_lin": alb,
            "roughness": np.full((sh_h, W), 0.80, np.float32),
            "metallic": np.zeros((sh_h, W), np.float32),
            "height": np.where(border, 0.66, 0.44).astype(np.float32),
            "ao": np.full((sh_h, W), 0.95, np.float32),
        }

    saf_loin.custom_pbr_fn = _saffron_loin_pbr

    # 1. Central rectangular black osteoderm front tasset plaque (+16mm IN FRONT OF saffron loin-apron!) + 5 thick crimson tassels!
    Q_f_tas = np.zeros((9, 13, 3), dtype=np.float64)
    for ri in range(9):
        vr = ri / 8.0
        pz = float(wa_f_anc[2]) * (1.0 - vr) + (core.KNEE + 0.055) * vr
        for cj, xf in enumerate(np.linspace(-0.094, 0.094, 13)):
            Q_f_tas[ri, cj] = [xf, y_wa_f - 0.018 + 0.008 * ((xf / 0.094) ** 2), pz]
    front_tas = pf.solidify_plate_grid(f"{px}_front_osteoderm", Q_f_tas, p_osteo, ref_origin=spine_at(core.CROTCH), thick=0.0052, rim_lip=0.0020, rigid_joint="Hips", role="band", no_conform=True)
    front_tas.paint = p_osteo
    front_tas.custom_pbr_fn = _glyph_plate_pbr_fn(2, split_seam=0.0)

    tassels_f: List[Part] = []
    for kt, col_t in enumerate((2, 4, 6, 8, 10)):
        tp0 = Q_f_tas[-1, col_t] + np.array([0.0, -0.005, 0.008], dtype=np.float64)
        tp_mid = tp0 + np.array([0.0, -0.004, -0.052], dtype=np.float64)
        tp1 = tp0 + np.array([0.0, -0.005, -0.112], dtype=np.float64)
        ts_pt = lib.capped_tube(f"{px}_front_tassel_{kt}", [tp0, tp_mid, tp1], 0.0115, 0.0075, p_red, n=8, rigid_joint="Hips")
        ts_pt.no_conform = True
        ts_pt.custom_pbr_fn = _braided_crimson_sinew_pbr(rep_u=6.0, rep_v=7.0)
        tassels_f.append(ts_pt)

    # 2 & 3. Sleek vertical rectangular Left & Right hip/thigh black osteoderm glyph plaques (`UpLeg`-weighted, ZERO waist doughnut!)
    hip_tas_list: List[Part] = []
    br_surf = np.vstack([bp.P.reshape(-1, 3) for bp in breeches])
    for side_nm in (L, R):
        sgn_ht = 1.0 if side_nm == L else -1.0
        hip_j, knee_j = J(side_nm + "UpLeg"), J(side_nm + "Leg")
        R_ht, C_ht = 10, 11
        Q_ht = np.zeros((R_ht, C_ht, 3), dtype=np.float64)
        z_ht_hi = float(wa_f_anc[2]) - 0.004
        z_ht_lo = float(knee_j[2]) + 0.018
        for ri in range(R_ht):
            vr = ri / float(R_ht - 1)
            pz = z_ht_hi * (1.0 - vr) + z_ht_lo * vr
            c_th = hip_j + (knee_j - hip_j) * vr
            zm = (np.abs(br_surf[:, 2] - pz) <= 0.028) & (br_surf[:, 0] * sgn_ht > 0.01)
            sl_b = br_surf[zm] if zm.any() else br_surf
            step_l = -0.0030 * ((vr * 3.0) % 1.0)
            # Sweep 78-degree anterolateral arc (`-30 deg` front to `+48 deg` outer hip) — athletic & flat, never wrapping wide around waist!
            for cj, ang_deg in enumerate(np.linspace(-26.0, 56.0, C_ht)):
                ar = math.radians(ang_deg)
                u_xy = np.array([sgn_ht * math.sin(ar), -math.cos(ar)])
                dv = sl_b[:, :2] - c_th[:2][None, :]
                dr = np.hypot(dv[:, 0], dv[:, 1])
                sec = (dv @ u_xy) / np.maximum(dr, 1e-6) >= math.cos(0.32)
                r_hit = float(dr[sec].max()) if sec.any() else 0.095
                r_pl = r_hit + 0.012 - step_l
                Q_ht[ri, cj] = [c_th[0] + u_xy[0] * r_pl, c_th[1] + u_xy[1] * r_pl, pz]
        ht_solid = pf.solidify_plate_grid(
            f"{px}_hip_osteoderm_{side_nm[0]}", Q_ht, p_osteo, ref_origin=0.5 * (hip_j + knee_j),
            thick=0.0048, rim_lip=0.0018, rigid_joint=side_nm + "UpLeg", role="band", side=side_nm[0], no_conform=True,
        )
        ht_solid.paint = p_osteo
        ht_solid.custom_pbr_fn = _glyph_plate_pbr_fn(0, split_seam=0.50)
        hip_tas_list.append(ht_solid)

        # Diagonal crimson sinew lashing cord from central waist knot to each hip plaque!
        dc0 = np.array([0.0, y_wa_f - 0.015, float(wa_f_anc[2])], dtype=np.float64)
        dc1 = Q_ht[3, 2] + np.array([0.0, -0.008, 0.0], dtype=np.float64)
        dc_pt = lib.capped_tube(f"{px}_hip_cord_{side_nm[0]}", [dc0, dc1], 0.0095, 0.0095, p_red, n=8, rigid_joint=side_nm + "UpLeg")
        dc_pt.no_conform = True
        dc_pt.custom_pbr_fn = _braided_crimson_sinew_pbr(rep_u=6.0, rep_v=6.0)
        hip_tas_list.append(dc_pt)

    legs_ent = compile_hero_piece(
        cid, f"{px}_osteoderm_tasset_kilt",
        "Black Doedicurus Glyph Tassets, Saffron Loin-Panel & Charcoal Breeches",
        "legs", breeches + [saf_loin, front_tas] + tassels_f + hip_tas_list, legged=True,
    )
    items.append(legs_ent)

    # --- 5. FEET (`dwr_{s}_crimson_ankle_cords`, `open_feet=True`): Cochineal-red braided ankle cords (bare feet!) ---
    ft_pts: List[Part] = []
    for side_nm in (L, R):
        fj, kj = J(side_nm + "Foot"), J(side_nm + "Leg")
        ank_c = limb_tube(f"{px}_ankle_sinew_{side_nm[0]}", fj + (kj - fj) * 0.14, fj + (kj - fj) * 0.28, 0.0105, p_red, n=20, rows=5, role="band", side=side_nm[0])
        ank_c.custom_pbr_fn = _braided_crimson_sinew_pbr(rep_u=12.0, rep_v=4.0)
        ft_pts.append(ank_c)
    items.append(compile_hero_piece(cid, f"{px}_crimson_ankle_cords", "Cochineal-Red Braided Sinew Ankle-Cords (Bare Canyon Feet)", "feet", ft_pts, open_feet=True))

    # --- 6. BACK (`dwr_{s}_saffron_glyph_cape`): Wide-flared saffron canyon-wool cloak framing shoulders & legs from front! ---
    cape_pts = lib.dorsal_cloth_cape(f"{px}_saffron_cape", torso_ent, p_saffron, z_hem=core.ANKLE + 0.065)
    cp_main = cape_pts[0]
    # Widen lateral silhouette from below scapular rows (`ri >= 4`) out to ~0.36m at calf hem while keeping scapulae Gate-5B clean!
    R_cp, C_cp = cp_main.P.shape[:2]
    for ri in range(4, R_cp):
        vr_c = (ri - 3) / float(max(R_cp - 4, 1))
        w_scale = 1.0 + 0.72 * (vr_c ** 0.85)
        cx_r = float(cp_main.P[ri, :, 0].mean())
        cp_main.P[ri, :, 0] = cx_r + (cp_main.P[ri, :, 0] - cx_r) * w_scale
        # Gentle forward wrap ONLY on outermost columns below waist so saffron hem wings peek cleanly past legs in front view!
        for cj in range(C_cp):
            edge_u = abs((cj / float(max(C_cp - 1, 1))) - 0.5) * 2.0
            if edge_u > 0.72 and vr_c > 0.25:
                cp_main.P[ri, cj, 1] -= 0.045 * ((edge_u - 0.72) / 0.28) * vr_c
    conform_cape_behind_garments(cp_main, [torso_ent, legs_ent], margin=0.026)

    def _saffron_cape_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_saf = lin_c("#edb224")
        c_red = lin_c("#cc221d")
        in_frieze = v >= 0.74
        fv = np.clip((v - 0.74) / 0.24, 0.0, 1.0)
        glyph = in_frieze & (v < 0.98) & (kimr_pictograph_mask(u, fv, variant=1) > 0.5)
        side_frieze = ((u < 0.085) | (u > 0.915)) & (kimr_pictograph_mask(np.clip(np.minimum(u, 1.0 - u) / 0.085, 0.0, 1.0), (v * 2.5) % 1.0, variant=3) > 0.5)
        is_red = glyph | side_frieze
        weave = 0.93 + 0.12 * np.sin(u * 120.0) * np.cos(v * 120.0)
        alb = np.where(is_red[..., None], c_red[None, None, :], c_saf[None, None, :] * weave[..., None])
        return {
            "albedo_lin": alb,
            "roughness": np.full((sh_h, W), 0.80, np.float32),
            "metallic": np.zeros((sh_h, W), np.float32),
            "height": np.where(is_red, 0.72, 0.45 * weave).astype(np.float32),
            "ao": np.full((sh_h, W), 0.95, np.float32),
        }

    cp_main.custom_pbr_fn = _saffron_cape_pbr
    items.append(compile_hero_piece(cid, f"{px}_saffron_glyph_cape", "Saffron Canyon-Wool Cloak with Crimson Kimr Stepped-Mesa Frieze", "back", cape_pts))

    return items


# ===========================================================================================================
# 9. CHARACTER 4: HEIR STEFANIA (`eternian.pc_heir_stefania` — FEMALE PRIMARY + M PARITY, STRICT 0% RED!)
# ===========================================================================================================

def _apply_left_only_claw_hide(glb_path: Path, ent: Dict[str, Any]) -> None:
    """Hide ONLY LeftForeArm/LeftHand/LeftFinger bare skin triangles so Stefania's Right silver sword-hand stays 100% visible!"""
    BP_GL, BT = core.BP_GL, core.BT
    tris_cov = make_mpfb.covered(BP_GL, BT, str(glb_path), out=0.048, inward=0.028)
    tris_cov = tris_cov[(np.abs(BP_GL[BT[tris_cov], 0]).min(1) > 0.28)]
    p_fa_g = np.asarray(core.RIG.jpos[core.RIG.J["LeftForeArm"]], dtype=np.float64)
    p_hd_g = np.asarray(core.RIG.jpos[core.RIG.J["LeftHand"]], dtype=np.float64)
    d_hd_g = p_hd_g - p_fa_g
    d_hd_g /= max(float(np.linalg.norm(d_hd_g)), 1e-6)
    v_proj = (BP_GL - p_hd_g[None, :]) @ d_hd_g
    v_left_hand = (BP_GL[:, 0] > 0.30) & (v_proj >= -0.032)
    left_hand_tris = np.where(v_left_hand[BT].all(axis=1))[0]
    tris = np.unique(np.concatenate([tris_cov, left_hand_tris]))
    ent["hide"] = make_mpfb.bits(len(BT), tris)
    ent["hides"] = int(len(tris))
    ent["hide_by"] = "rays"


def build_stefania_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "eternian"
    px = f"stf_{s}"
    items: List[Dict[str, Any]] = []

    p_silver_hair = P("stf_silver_hair", 0.05, fabric="cloth.silk")
    p_teal = P("stf_haori_teal", 0.05, fabric="cloth.weave.twill")
    p_gold = P("stf_heir_gold", 0.03, fabric="metal.gold")
    p_obi_gold = P("stf_obi_saffron", 0.04, fabric="cloth.silk")
    p_bronze_wrap = P("stf_bronze_wrap", 0.05, bands=[B("bottom", 0.1, 0.9, "stf_maze", "stf_heir_gold", "stf_bronze_wrap", 0.40)], fabric="cloth.silk.golden_cable")
    p_olive = P("stf_olive_kote", 0.06, fabric="cloth.weave.twill")
    p_obs_void = P("stf_obsidian_void", 0.02, fabric="armor.lamellar.urushi")
    p_suneate = P("stf_suneate_blk", 0.02, fabric="armor.lamellar.urushi")
    p_cream = P("stf_cream_apron", 0.05, fabric="cloth.linen.sea")
    p_hakama = P("stf_hakama_slate", 0.06, fabric="cloth.quilted.channel")
    p_tabi = P("stf_tabi_white", 0.04, fabric="cloth.cotton.muslin")
    p_straw = P("stf_zori_straw", 0.06, fabric="straw.plaited")

    def _kozane_crescent_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        """Deep glossy black *urushi* `kozane` armor (`#0e1117`) with subtle bronze lacing & bright Imperial-gold crescent crest (0% red!)."""
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        u_f = np.clip(u * 2.0, 0.0, 1.0)
        hgt_k, _, ao_k = shanwen_gold_lame_field(u_f, v, cols=10, rows=6)
        cu = (u_f * 10.0) % 1.0
        rv = (v * 6.0) % 1.0
        lace_dot = (u < 0.495) & ((np.abs(cu - 0.32) < 0.045) | (np.abs(cu - 0.68) < 0.045)) & (rv < 0.24)
        r_ring = np.hypot((u_f - 0.50) / 0.34, (v - 0.76) / 0.44)
        crescent = (u < 0.495) & (r_ring > 0.64) & (r_ring < 0.86) & (v < 0.90)
        c_obs = lin_c("#0e1117")
        c_gld = lin_c("#f0c442")
        c_brz = lin_c("#5e461e")
        alb = np.where(crescent[..., None], c_gld[None, None, :], np.where(lace_dot[..., None], c_brz[None, None, :], c_obs[None, None, :]))
        rgh = np.where(crescent, 0.18, np.where(lace_dot, 0.48, 0.18)).astype(np.float32)
        met = np.where(crescent, 0.96, np.where(lace_dot, 0.32, 0.04)).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": np.where(crescent, 0.88, hgt_k).astype(np.float32), "ao": ao_k}

    def _bronze_cord_wrap_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        """Crisscrossed burnished bronze-ochre cord wrap (`#966c26` / `#c99630` — 0% red!)."""
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        d1 = np.abs(((v * 6.0 + u * 2.0) % 1.0) - 0.5) * 2.0
        d2 = np.abs(((v * 6.0 - u * 2.0) % 1.0) - 0.5) * 2.0
        cross = np.minimum(d1, d2) < 0.24
        c_lo = lin_c("#8c6422")
        c_hi = lin_c("#cca034")
        alb = np.where(cross[..., None], c_hi[None, None, :], c_lo[None, None, :])
        return {
            "albedo_lin": alb,
            "roughness": np.full((sh_h, W), 0.52, np.float32),
            "metallic": np.where(cross, 0.35, 0.15).astype(np.float32),
            "height": np.where(cross, 0.76, 0.36).astype(np.float32),
            "ao": np.full((sh_h, W), 0.92, np.float32),
        }

    # --- 1. HEAD (`stf_{s}_silver_bob_corruption`, `covers_hair=True, covers_face=False`): Sleek silver bob + bronze-gold locks + jaw corruption ---
    a, b, up, bk, left, _, f_eyes, f_brow, f_crown, _ = head_landmarks_exact()
    a_s = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    b_s = np.array([0.0, float(b[1]), float(b[2])], dtype=np.float64)
    h_ab = float(np.linalg.norm(b_s - a_s))
    up_u = (b_s - a_s) / max(h_ab, 1e-6)
    fwd = np.array([0.0, -1.0, 0.0], dtype=np.float64)
    rgt = np.array([1.0, 0.0, 0.0], dtype=np.float64)

    R_bob, C_bob = 13, 33
    angs_bob = np.linspace(-0.68 * math.pi, 0.68 * math.pi, C_bob)
    Q_bob = np.zeros((R_bob, C_bob, 3), dtype=np.float64)
    c_cr = a_s + up_u * (0.58 * h_ab)
    for ri in range(R_bob):
        vf = ri / float(R_bob - 1)
        for cj, az_b in enumerate(angs_bob):
            d_b = -fwd * math.cos(az_b) + rgt * math.sin(az_b)
            if vf < 0.45:
                pol = (vf / 0.45) * (0.50 * math.pi)
                Q_bob[ri, cj] = c_cr + up_u * (math.cos(pol) * 0.118) + d_b * (math.sin(pol) * 0.116)
            else:
                drop_t = (vf - 0.45) / 0.55
                flare = 0.114 + 0.018 * (drop_t ** 1.1)
                Q_bob[ri, cj] = c_cr - up_u * (drop_t * 0.145) + d_b * flare

    bob_pt = pf.solidify_plate_grid(f"{px}_silver_bob", Q_bob, p_silver_hair, ref_origin=c_cr, thick=0.0065, rim_lip=0.0022, rigid_joint="Head", no_conform=True)
    bob_pt.paint = p_silver_hair

    def _bob_hair_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        strands = 0.5 + 0.5 * np.sin(u * 190.0 + 0.3 * np.sin(v * 14.0))
        c_hi = lin_c("#c4ccd8")
        c_lo = lin_c("#86909e")
        alb = c_lo[None, None, :] * (1.0 - strands[..., None] * 0.68) + c_hi[None, None, :] * (strands[..., None] * 0.68)
        return {"albedo_lin": alb, "roughness": np.full((sh_h, W), 0.38, np.float32), "metallic": np.full((sh_h, W), 0.08, np.float32), "height": (0.35 + 0.46 * strands).astype(np.float32), "ao": np.full((sh_h, W), 0.94, np.float32)}

    bob_pt.custom_pbr_fn = _bob_hair_pbr
    h_parts: List[Part] = [bob_pt]

    for sgn_l, tag_l in ((-1.0, "R"), (1.0, "L")):
        part_top = a_s + up_u * (1.00 * h_ab) + rgt * (sgn_l * 0.012) + fwd * 0.072
        part_mid = a_s + up_u * (0.86 * h_ab) + rgt * (sgn_l * 0.054) + fwd * 0.076
        lk_top = a_s + up_u * (0.64 * h_ab) + rgt * (sgn_l * 0.084) + fwd * 0.052
        bang_pt = ribbon_strip(
            f"{px}_parted_bang_{tag_l}",
            [part_top, part_mid, lk_top],
            [0.026, 0.032, 0.028],
            (fwd + rgt * (sgn_l * 0.55)),
            p_silver_hair,
            rigid_joint="Head",
            thick=0.0055,
        )
        bang_pt.custom_pbr_fn = _bob_hair_pbr
        h_parts.append(bang_pt)
        lk_mid = a_s + up_u * (0.14 * h_ab) + rgt * (sgn_l * 0.080) + fwd * 0.056
        lk_bot = a_s - up_u * (0.28 * h_ab) + rgt * (sgn_l * 0.072) + fwd * 0.062
        sl_pt = lib.capped_tube(f"{px}_sidelock_{tag_l}", [lk_top, lk_mid], 0.0155, 0.014, p_silver_hair, n=10, rigid_joint="Head")
        sl_pt.custom_pbr_fn = _bob_hair_pbr
        h_parts.append(sl_pt)
        wr_pt = lib.capped_tube(f"{px}_lock_wrap_{tag_l}", [lk_mid + up_u * 0.01, lk_bot], 0.0160, 0.0140, p_bronze_wrap, n=10, rigid_joint="Head")
        wr_pt.custom_pbr_fn = _bronze_cord_wrap_pbr
        h_parts.append(wr_pt)

    for kc, (dx_c, dy_c, dz_c) in enumerate(((0.054, -0.055, -0.14), (0.064, -0.042, -0.06), (0.058, -0.068, -0.02))):
        p_c0 = a_s + np.array([dx_c, dy_c, dz_c * h_ab])
        p_c1 = p_c0 + np.array([0.008, -0.008, 0.050])
        h_parts.append(lib.capped_tube(f"{px}_jaw_corrupt_{kc}", [p_c0, p_c1], 0.0115, 0.0025, p_obs_void, n=6, rigid_joint="Head"))

    items.append(compile_hero_piece(cid, f"{px}_silver_bob_corruption", "True-Heir Silver Bob, Bronze-Gold Wrapped Locks & Valley Jaw Corruption", "head", h_parts, covers_hair=True, covers_face=False))

    # --- 2. TORSO (`stf_{s}_true_heir_haori_kozane`): Midnight-teal Imperial-gold-bordered haori over amber kosode + kozane plackart + saffron obi ---
    z_ha_top = core.TOP - 0.012
    z_ha_bot = core.WAIST - 0.052
    haori = torso_tube(f"{px}_haori", z_ha_top, z_ha_bot, ease=0.021, paint=p_teal, n=56, rows=22)

    # Billowed elbow-length haori sleeves (`wide=True` samurai bell silhouette) + fitted olive R undersleeve + L obsidian arm!
    slvs: List[Part] = []
    for side_nm in (L, R):
        aj, ej, hj = J(side_nm + "Arm"), J(side_nm + "ForeArm"), J(side_nm + "Hand")
        h_slv = limb_tube(
            f"{px}_haori_slv_{side_nm[0]}", None, None, 0.032, p_teal,
            n=24, rows=10, ease_end=0.036, start_back=0.052,
            path=[aj, aj + (ej - aj) * 1.02], bvh=core.BVH_A, rmax=0.155, role="sleeve", side=side_nm[0], wide=True,
        )
        for ri in range(2, 8):
            c_r = h_slv.P[ri].mean(axis=0)
            billow = 1.0 + 0.18 * math.sin(math.pi * (ri - 1) / 7.0)
            h_slv.P[ri] = c_r[None, :] + (h_slv.P[ri] - c_r[None, :]) * billow
            h_slv.P[ri, :, 2] -= 0.014 * math.sin(math.pi * (ri - 1) / 7.0)
        slvs.append(h_slv)
        if side_nm == R:
            slvs.append(limb_tube(f"{px}_olive_slv_R", None, None, 0.0130, p_olive, n=22, rows=10, ease_end=0.0076, start_back=0.045, path=[aj + (ej - aj) * 0.55, ej, ej + (hj - ej) * 0.85], bvh=core.BVH_A, rmax=0.115, role="sleeve", side="R"))
        else:
            slvs.append(limb_tube(f"{px}_corrupt_slv_L", None, None, 0.0145, p_obs_void, n=22, rows=10, ease_end=0.0085, start_back=0.045, path=[aj + (ej - aj) * 0.55, ej, ej + (hj - ej) * 0.45], bvh=core.BVH_A, rmax=0.115, role="sleeve", side="L"))

    lib.pre_expand_trunk_for_sleeves(haori, slvs)

    def _stf_haori_3d_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        xyz, ctr = sample_part_xyz_on_uv(haori, sh_h, W)
        px_w, py_w, pz_w = xyz[..., 0], xyz[..., 1], xyz[..., 2]
        dy = py_w - ctr[..., 1]
        is_front = dy < -0.015
        ax = np.abs(px_w)
        tz = np.clip((z_ha_top - pz_w) / max(z_ha_top - (core.WAIST + 0.01), 0.12), 0.0, 1.0)
        # Wide open V-lapel tapering from ~9.2cm at neck/shoulders to ~3.4cm at waist obi!
        x_open = 0.092 - 0.058 * tz
        in_kosode = is_front & (ax < x_open)
        in_cream_collar = in_kosode & (pz_w > z_ha_top - 0.055) & (np.abs(ax - (x_open - 0.022)) < 0.014)
        in_gold_lapel = is_front & (ax >= x_open) & (ax < x_open + 0.030)

        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        twill = 0.92 + 0.13 * np.sin((u + v) * 140.0)
        kosode_cross = np.abs(px_w - (0.040 - 0.085 * tz)) < 0.004

        c_tl = lin_c("#14252e")
        c_gd = lin_c("#e4af2e")
        c_am = lin_c("#cc8c2e")
        c_cr = lin_c("#dfd6be")

        alb = c_tl[None, None, :] * twill[..., None]
        alb = np.where(in_gold_lapel[..., None], c_gd[None, None, :], alb)
        alb = np.where(in_kosode[..., None], c_am[None, None, :] * np.where(kosode_cross[..., None], 0.78, 1.0), alb)
        alb = np.where(in_cream_collar[..., None], c_cr[None, None, :], alb)

        rgh = np.where(in_gold_lapel, 0.34, np.where(in_kosode, 0.50, 0.72)).astype(np.float32)
        met = np.where(in_gold_lapel, 0.36, 0.0).astype(np.float32)
        hgt = np.where(in_gold_lapel, 0.72, np.where(in_cream_collar, 0.64, 0.45 * twill)).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32)}

    haori.custom_pbr_fn = _stf_haori_3d_pbr

    # Rectangular Matte-Black & Imperial-Gold Laced `Kozane` Chest Plackart + Golden Crescent Crest!
    surf_h = lib.dense_surface_pts([haori])
    R_kp, C_kp = 8, 15
    Q_kp = np.zeros((R_kp, C_kp, 3), dtype=np.float64)
    z_kp_hi, z_kp_lo = core.CHEST + 0.048, core.WAIST + 0.040
    for ri in range(R_kp):
        vr = ri / float(R_kp - 1)
        pz = z_kp_hi * (1.0 - vr) + z_kp_lo * vr
        zm = (np.abs(surf_h[:, 2] - pz) <= 0.022) & (surf_h[:, 1] < -0.02) & (np.abs(surf_h[:, 0]) <= 0.105)
        y_ant = float(np.percentile(surf_h[zm, 1], 12)) if zm.any() else -0.142
        for cj, xf in enumerate(np.linspace(-0.088, 0.088, C_kp)):
            Q_kp[ri, cj] = [xf, y_ant - 0.0085 + 0.016 * ((xf / 0.088) ** 2), pz]
    koz_plack = pf.solidify_plate_grid(f"{px}_kozane_plackart", Q_kp, p_obs_void, ref_origin=spine_at(core.CHEST), thick=0.0042, rim_lip=0.0016, role="band", no_conform=True)
    koz_plack.custom_pbr_fn = _kozane_crescent_pbr

    sh_straps: List[Part] = []
    for sgn_st, tag_st, col_i in ((-1.0, "R", 2), (1.0, "L", C_kp - 3)):
        p_bot_s = Q_kp[0, col_i].copy()
        p_top_s, _ = lib.anchor_on_part(haori, [sgn_st * 0.072, -0.085, core.TOP - 0.018], sink=-0.004)
        st_p = ribbon_strip(f"{px}_plack_strap_{tag_st}", [p_top_s, 0.5 * (p_top_s + p_bot_s) + np.array([0.0, -0.008, 0.0]), p_bot_s], [0.024, 0.024, 0.024], [0.0, -1.0, 0.0], p_bronze_wrap, rigid_joint="Spine2")
        st_p.custom_pbr_fn = _bronze_cord_wrap_pbr
        sh_straps.append(st_p)

    # Wide Golden-Saffron Obi Sash (`#f0b628`) + Burnished Bronze Obijime + Twin Braided Gold Cord Tassels!
    obi = lib.proud_waist_belt(f"{px}_gold_obi", core.WAIST - 0.036, core.WAIST + 0.044, p_obi_gold, [haori, koz_plack])

    def _saffron_obi_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        pleats = 0.5 + 0.5 * np.cos(v * 5.0 * 2.0 * math.pi)
        silk = 0.94 + 0.08 * np.sin(u * 120.0)
        c_hi = lin_c("#f5c032")
        c_lo = lin_c("#cc921e")
        alb = (c_lo[None, None, :] * (1.0 - 0.72 * pleats[..., None]) + c_hi[None, None, :] * (0.72 * pleats[..., None])) * silk[..., None]
        return {
            "albedo_lin": alb.astype(np.float32),
            "roughness": np.full((sh_h, W), 0.42, np.float32),
            "metallic": np.full((sh_h, W), 0.16, np.float32),
            "height": (0.35 + 0.48 * pleats).astype(np.float32),
            "ao": (0.82 + 0.18 * pleats).astype(np.float32),
        }

    obi.custom_pbr_fn = _saffron_obi_pbr
    obijime = lib.proud_waist_belt(f"{px}_obijime", core.WAIST - 0.004, core.WAIST + 0.012, p_bronze_wrap, [obi])
    obijime.custom_pbr_fn = _bronze_cord_wrap_pbr

    obi_tassels: List[Part] = []
    for kt, (dx_o, len_z) in enumerate(((-0.046, -0.155), (-0.028, -0.125))):
        tc_top, _ = lib.anchor_on_part(obi, [dx_o, -0.18, core.WAIST + 0.032], sink=-0.005)
        tc = lib.capped_tube(f"{px}_obi_cord_{kt}", [tc_top, tc_top + np.array([0.0, -0.006, len_z])], 0.0060, 0.0105, p_gold, n=8, rigid_joint="Hips")
        tc.no_conform = True
        obi_tassels.append(tc)

    t_parts = [haori] + slvs + [koz_plack] + sh_straps + [obi, obijime] + obi_tassels
    torso_ent = compile_hero_piece(cid, f"{px}_true_heir_haori_kozane", "True-Heir Teal-Gold Haori, Kozane Crescent Plackart & Imperial Gold Obi", "torso", t_parts)
    items.append(torso_ent)

    # --- 3. GLOVES (`stf_{s}_corrupted_valley_claw`): Olive R Kote Cuff + Dramatic Jagged Volcanic-Black Obsidian Left Forearm & 5 Razor Claws! ---
    glv_pts: List[Part] = []
    ej_r, hj_r = J("RightForeArm"), J("RightHand")
    glv_pts.append(limb_tube(f"{px}_olive_cuff_R", None, None, 0.0115, p_olive, n=20, rows=7, ease_end=0.0095, path=[ej_r + (hj_r - ej_r) * 0.42, ej_r + (hj_r - ej_r) * 0.90], bvh=core.BVH_A, role="sleeve", side="R"))

    ej_l, hj_l = J("LeftForeArm"), J("LeftHand")

    def _obsidian_claw_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        facets = np.abs(np.sin(u * 28.0 + 1.9 * np.cos(v * 20.0)) * np.cos(v * 24.0 - 1.6 * np.sin(u * 16.0)))
        ridges = 0.5 + 0.5 * np.sin((v * 14.0 - u * 6.0) * math.pi)
        c_obs = lin_c("#0c0e14")
        c_ind = lin_c("#1e253b")
        alb = c_obs[None, None, :] * (1.0 - 0.48 * facets[..., None]) + c_ind[None, None, :] * (0.48 * facets[..., None])
        return {
            "albedo_lin": alb,
            "roughness": (0.14 + 0.08 * (1.0 - facets)).astype(np.float32),
            "metallic": np.full((sh_h, W), 0.16, np.float32),
            "height": (0.28 + 0.48 * facets + 0.22 * ridges).astype(np.float32),
            "ao": (0.78 + 0.22 * facets).astype(np.float32),
            "normal_strength": 4.2,
        }

    corrupt_fa = limb_tube(f"{px}_obsidian_forearm_L", None, None, 0.0165, p_obs_void, n=24, rows=12, ease_end=0.0130, path=[ej_l + (hj_l - ej_l) * 0.02, hj_l], bvh=core.BVH_A, role="sleeve", side="L")
    corrupt_fa.custom_pbr_fn = _obsidian_claw_pbr
    glv_pts.append(corrupt_fa)

    # 11 Dramatic Upward-Swept Jagged Obsidian Crystal Shards along outer/dorsal LeftForeArm (0 torso clipping in A-pose or Idle!)
    ax_l = hj_l - ej_l
    shard_specs = (
        (1, 0.55, 0.056, 0.24),
        (2, 0.15, 0.048, 0.20),
        (2, 0.85, 0.052, 0.22),
        (3, 0.45, 0.054, 0.22),
        (4, 0.10, 0.046, 0.18),
        (5, 0.65, 0.050, 0.20),
        (6, 0.35, 0.046, 0.18),
        (7, 0.80, 0.044, 0.18),
        (8, 0.25, 0.040, 0.16),
        (9, 0.60, 0.036, 0.14),
        (10, 0.40, 0.030, 0.12),
    )
    for ks, (r_idx, y_bias, out_len, back_sweep) in enumerate(shard_specs):
        c_row = corrupt_fa.P[r_idx].mean(axis=0)
        # Strictly outer-dorsal/extensor directions (`+X` outer forearm, `+Z` dorsal, variable `y_bias`) so shards NEVER point medial toward ribs!
        out_hint = np.array([0.78, -0.25 + 0.65 * y_bias, 0.68], dtype=np.float64)
        out_hint /= np.linalg.norm(out_hint)
        best_j = int(np.argmax((corrupt_fa.P[r_idx] - c_row[None, :]) @ out_hint))
        v_surf = corrupt_fa.P[r_idx, best_j]
        d_sh = v_surf - c_row
        d_sh /= max(float(np.linalg.norm(d_sh)), 1e-6)
        sp_root = v_surf - d_sh * 0.006
        sp_mid = v_surf + d_sh * (0.52 * out_len) - ax_l * (0.45 * back_sweep)
        sp_tip = v_surf + d_sh * out_len - ax_l * back_sweep
        shard = lib.capped_tube(f"{px}_obs_shard_{ks}", [sp_root, sp_mid, sp_tip], 0.0155, 0.0018, p_obs_void, n=6, rigid_joint="LeftForeArm")
        shard.is_arm = True
        shard.custom_pbr_fn = _obsidian_claw_pbr
        glv_pts.append(shard)

    # Articulated Left Palm + 5 Elongated, Curved, Razor-Tipped Black Obsidian Claws!
    idx1, mid1, pnk1 = J("LeftHandIndex1"), J("LeftHandMiddle1"), J("LeftHandPinky1")
    d_hand = mid1 - hj_l
    u_ax = d_hand / max(float(np.linalg.norm(d_hand)), 1e-6)
    span_vec = idx1 - pnk1
    x_ax = span_vec - u_ax * float(np.dot(span_vec, u_ax))
    x_ax /= max(float(np.linalg.norm(x_ax)), 1e-6)
    y_ax = np.cross(u_ax, x_ax)
    y_ax /= max(float(np.linalg.norm(y_ax)), 1e-6)
    if y_ax[2] < 0:
        y_ax = -y_ax

    angs_p = np.linspace(0.0, 2.0 * math.pi, 20, endpoint=False)
    palm_s_vals = (-0.32, -0.14, 0.0, 0.34, 0.68, 1.04)
    palm_rows = []
    for s_t in palm_s_vals:
        cp = hj_l + d_hand * s_t
        rx = (0.045 + 0.018 * s_t) if s_t < 0.0 else (0.045 + 0.008 * s_t)
        ry = (0.026 - 0.008 * s_t) if s_t < 0.0 else (0.026 * (1.0 - 0.08 * s_t))
        palm_rows.append([cp + x_ax * (math.cos(an) * rx) + y_ax * (math.sin(an) * ry) for an in angs_p])
    pt_palm_l = Part(f"{px}_claw_palm_L", np.array(palm_rows), True, ["helper-tights"] * len(palm_s_vals), p_obs_void, role="cuff", side="L")
    pt_palm_l.row_joints = ["LeftForeArm", "LeftForeArm", "LeftHand", "LeftHand", "LeftHand", "LeftHand"]
    pt_palm_l.is_arm = True
    pt_palm_l.custom_pbr_fn = _obsidian_claw_pbr
    glv_pts.append(pt_palm_l)

    for fg, r_base in (("Thumb", 0.0132), ("Index", 0.0120), ("Middle", 0.0126), ("Ring", 0.0118), ("Pinky", 0.0108)):
        p1, p2, p3 = J(f"LeftHand{fg}1"), J(f"LeftHand{fg}2"), J(f"LeftHand{fg}3")
        tip_dir = p3 - p2
        tip_u = tip_dir / max(float(np.linalg.norm(tip_dir)), 1e-6)
        root_pt = p1 - 0.36 * (p2 - p1)
        mid12 = 0.5 * (p1 + p2)
        tip1 = p3 + tip_u * 0.022 - y_ax * 0.004
        talon_tip = p3 + tip_u * 0.048 - y_ax * 0.018
        f_pts = [root_pt, p1, mid12, p2, p3, tip1, talon_tip]
        f_rads = [r_base * 1.24, r_base * 1.12, r_base * 1.04, r_base * 0.96, r_base * 0.86, r_base * 0.54, 0.0012]
        f_joints = ["LeftHand", f"LeftHand{fg}1", f"LeftHand{fg}1", f"LeftHand{fg}2", f"LeftHand{fg}3", f"LeftHand{fg}3", f"LeftHand{fg}3"]
        angs_f = np.linspace(0.0, 2.0 * math.pi, 10, endpoint=False)
        f_rows = []
        for idx_r, (cp, rad) in enumerate(zip(f_pts, f_rads)):
            seg_d = f_pts[min(idx_r + 1, len(f_pts) - 1)] - f_pts[max(idx_r - 1, 0)]
            t_v = seg_d / max(float(np.linalg.norm(seg_d)), 1e-6)
            ref_v = np.array([0.0, 0.0, 1.0]) if abs(t_v[2]) < 0.9 else np.array([1.0, 0.0, 0.0])
            u_v = np.cross(t_v, ref_v)
            u_v /= np.linalg.norm(u_v) + 1e-12
            v_v = np.cross(t_v, u_v)
            v_v /= np.linalg.norm(v_v) + 1e-12
            f_rows.append([cp + (u_v * math.cos(an) + v_v * math.sin(an)) * rad for an in angs_f])
        pt_claw = Part(f"{px}_claw_L_{fg}", np.array(f_rows), True, ["helper-tights"] * len(f_rows), p_obs_void, role="cuff", side="L")
        pt_claw.row_joints = f_joints
        pt_claw.is_arm = True
        pt_claw.custom_pbr_fn = _obsidian_claw_pbr
        glv_pts.append(pt_claw)

    glv_ent = compile_hero_piece(cid, f"{px}_corrupted_valley_claw", "Asymmetric Olive Kote Cuff & Monstrous 5-Clawed Black Obsidian Left Arm", "gloves", glv_pts)
    _apply_left_only_claw_hide(GODOT_CHAR_DIR / glv_ent["glb"], glv_ent)
    items.append(glv_ent)

    # --- 4. LEGS (`stf_{s}_hakama_kozane_tasset`, `legged=True`): Pinstriped charcoal hakama + hip-length haori peplum + short cream tabs + R kozane tasset! ---
    hakama_pts = list(trousers(f"{px}_hakama", p_hakama, ease=0.022, ease_end=0.011, bag=0.044, cuff=core.KNEE - 0.055))
    if hakama_pts and getattr(hakama_pts[0], "P", None) is not None:
        hakama_pts[0].no_conform = True

    def _hakama_pinstripe_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        """Tailored charcoal-slate samurai *hakama* (`#3a3e44`) with crisp vertical pleat ridges & pinstripes!"""
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        pleat_w = np.cos(u * 12.0 * 2.0 * math.pi)
        stripe = np.abs(((u * 12.0) % 1.0) - 0.5) < 0.09
        twill = 0.94 + 0.08 * np.sin((u + v) * 140.0)
        c_sl = lin_c("#3b4046")
        c_st = lin_c("#202328")
        alb = np.where(stripe[..., None], c_st[None, None, :], c_sl[None, None, :] * (0.90 + 0.14 * pleat_w[..., None])) * twill[..., None]
        return {
            "albedo_lin": alb.astype(np.float32),
            "roughness": np.full((sh_h, W), 0.78, np.float32),
            "metallic": np.zeros((sh_h, W), np.float32),
            "height": np.where(stripe, 0.22, 0.52 + 0.30 * pleat_w).astype(np.float32),
            "ao": np.where(stripe, 0.68, 0.90 + 0.10 * pleat_w).astype(np.float32),
        }

    for hk_p in hakama_pts:
        hk_p.custom_pbr_fn = _hakama_pinstripe_pbr

    # Hip-length midnight-teal *haori* peplum (`z_top = WAIST + 0.018` down ONLY to `CROTCH + 0.008` — NO knee-length boxy skirt!)
    z_pep_top = core.WAIST + 0.018
    z_pep_bot = core.CROTCH + 0.008
    haori_peplum = torso_tube(
        f"{px}_haori_peplum", z_pep_bot, z_pep_top, ease=0.018, ease_bottom=0.028,
        paint=p_teal, n=56, rows=12, hang_from=core.WAIST - 0.014, flare=0.055,
    )
    hk_verts = np.vstack([hp.P.reshape(-1, 3) for hp in hakama_pts])
    Q_pep = haori_peplum.P.copy()
    for ri in range(Q_pep.shape[0]):
        pz = float(Q_pep[ri, :, 2].mean())
        c2 = spine_at(pz)[:2]
        zm = np.abs(hk_verts[:, 2] - pz) <= 0.028
        iv = hk_verts[zm] if zm.any() else hk_verts
        for cj in range(Q_pep.shape[1]):
            dx, dy = float(Q_pep[ri, cj, 0] - c2[0]), float(Q_pep[ri, cj, 1] - c2[1])
            rc = math.hypot(dx, dy)
            if rc > 1e-6:
                u_d = np.array([dx / rc, dy / rc])
                iv_d = iv[:, :2] - c2[None, :]
                iv_r = np.hypot(iv_d[:, 0], iv_d[:, 1])
                sec = (iv_d @ u_d) / np.maximum(iv_r, 1e-6) >= math.cos(0.32)
                r_req = (float(iv_r[sec].max()) + 0.010) if sec.any() else rc
                Q_pep[ri, cj, 0] = c2[0] + u_d[0] * max(rc, r_req)
                Q_pep[ri, cj, 1] = c2[1] + u_d[1] * max(rc, r_req)
    haori_peplum.P = Q_pep
    haori_peplum.cloth = None
    haori_peplum.no_conform = True

    # Tuck `hakama_pts[0]` (`_seat`) strictly -10mm inside `haori_peplum` so zero seat bleed!
    if hakama_pts and getattr(hakama_pts[0], "P", None) is not None:
        pep_v = haori_peplum.P.reshape(-1, 3)
        for ri_s in range(hakama_pts[0].P.shape[0]):
            pz_s = float(hakama_pts[0].P[ri_s, :, 2].mean())
            c2_s = spine_at(pz_s)[:2]
            zm_s = np.abs(pep_v[:, 2] - pz_s) <= 0.032
            sv = pep_v[zm_s] if zm_s.any() else pep_v
            for cj_s in range(hakama_pts[0].P.shape[1]):
                dx_s = float(hakama_pts[0].P[ri_s, cj_s, 0] - c2_s[0])
                dy_s = float(hakama_pts[0].P[ri_s, cj_s, 1] - c2_s[1])
                rc_s = math.hypot(dx_s, dy_s)
                if rc_s > 1e-6:
                    u_s = np.array([dx_s / rc_s, dy_s / rc_s])
                    sv_d = sv[:, :2] - c2_s[None, :]
                    sv_r = np.hypot(sv_d[:, 0], sv_d[:, 1])
                    sec_s = (sv_d @ u_s) / np.maximum(sv_r, 1e-6) >= math.cos(0.35)
                    if sec_s.any():
                        r_cap = max(0.04, float(sv_r[sec_s].min()) - 0.010)
                        if rc_s > r_cap:
                            hakama_pts[0].P[ri_s, cj_s, 0] = c2_s[0] + u_s[0] * r_cap
                            hakama_pts[0].P[ri_s, cj_s, 1] = c2_s[1] + u_s[1] * r_cap

    def _stf_peplum_3d_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        xyz, ctr = sample_part_xyz_on_uv(haori_peplum, sh_h, W)
        px_w, py_w, pz_w = xyz[..., 0], xyz[..., 1], xyz[..., 2]
        dy = py_w - ctr[..., 1]
        is_front = dy < -0.015
        ax = np.abs(px_w)
        vf = np.clip((z_pep_top - pz_w) / max(z_pep_top - z_pep_bot, 0.08), 0.0, 1.0)
        x_open = 0.036 + 0.012 * vf
        in_kosode = is_front & (ax < x_open)
        in_gold_lapel = is_front & (ax >= x_open) & (ax < x_open + 0.028)
        in_gold_hem = (~in_kosode) & (vf > 0.80)

        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        twill = 0.92 + 0.13 * np.sin((u + vf) * 120.0)
        c_tl = lin_c("#14252e")
        c_gd = lin_c("#e4af2e")
        c_am = lin_c("#cc8c2e")

        alb = np.where((in_gold_lapel | in_gold_hem)[..., None], c_gd[None, None, :], np.where(in_kosode[..., None], c_am[None, None, :], c_tl[None, None, :] * twill[..., None]))
        rgh = np.where(in_gold_lapel | in_gold_hem, 0.34, np.where(in_kosode, 0.50, 0.72)).astype(np.float32)
        met = np.where(in_gold_lapel | in_gold_hem, 0.36, 0.0).astype(np.float32)
        hgt = np.where(in_gold_lapel | in_gold_hem, 0.74, 0.45 * twill).astype(np.float32)
        return {"albedo_lin": alb.astype(np.float32), "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32)}

    haori_peplum.custom_pbr_fn = _stf_peplum_3d_pbr

    # Two short, neat, split cream-linen kosode under-tabs (`#dfd6be`) peeking ~8cm below the haori peplum hem!
    def _cream_tab_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        folds = 0.5 + 0.5 * np.cos((u * 7.0 + v * 0.8) * 2.0 * math.pi)
        seam = np.abs(((u * 5.0 + v * 0.6) % 1.0) - 0.5) < 0.06
        c_cr = lin_c("#dfd6be")
        c_sh = lin_c("#b5ac94")
        alb = np.where(seam[..., None], c_sh[None, None, :], c_cr[None, None, :] * (0.92 + 0.12 * folds[..., None]))
        return {
            "albedo_lin": alb.astype(np.float32),
            "roughness": np.full((sh_h, W), 0.74, np.float32),
            "metallic": np.zeros((sh_h, W), np.float32),
            "height": np.where(seam, 0.24, 0.48 + 0.26 * folds).astype(np.float32),
            "ao": np.full((sh_h, W), 0.94, np.float32),
        }

    cream_tabs: List[Part] = []
    for side_nm, sgn_ct, leg_pt in ((L, 1.0, hakama_pts[1]), (R, -1.0, hakama_pts[2])):
        z_ct_hi = z_pep_bot + 0.012
        z_ct_lo = core.CROTCH - 0.088
        ct_pts = []
        for zv_c in (z_ct_hi, 0.5 * (z_ct_hi + z_ct_lo), z_ct_lo):
            anc_c, _ = lib.anchor_on_part(leg_pt, [sgn_ct * 0.056, -0.18, float(zv_c)], sink=-0.007)
            anc_c[0] = sgn_ct * 0.056
            anc_c[2] = float(zv_c)
            ct_pts.append(anc_c)
        tab_p = ribbon_strip(f"{px}_cream_tab_{side_nm[0]}", ct_pts, [0.086, 0.090, 0.092], [0.0, -1.0, 0.0], p_cream, rigid_joint=side_nm + "UpLeg", thick=0.0045)
        tab_p.custom_pbr_fn = _cream_tab_pbr
        cream_tabs.append(tab_p)

    # Right-Hip (`-X`, `RightUpLeg`) Rectangular Matte-Black & Gold `Kozane` Tasset Plate flanking the right cream tab!
    r_hip_j, r_knee_j = J("RightUpLeg"), J("RightLeg")
    R_rt, C_rt = 8, 11
    Q_rt = np.zeros((R_rt, C_rt, 3), dtype=np.float64)
    z_rt_hi = z_pep_bot + 0.018
    z_rt_lo = core.CROTCH - 0.105
    r_hk_v = hakama_pts[2].P.reshape(-1, 3)
    for ri in range(R_rt):
        vr = ri / float(R_rt - 1)
        pz = z_rt_hi * (1.0 - vr) + z_rt_lo * vr
        c_rth = r_hip_j + (r_knee_j - r_hip_j) * (0.28 * vr)
        zm = np.abs(r_hk_v[:, 2] - pz) <= 0.026
        sl_r = r_hk_v[zm] if zm.any() else r_hk_v
        for cj, ang_deg in enumerate(np.linspace(18.0, 86.0, C_rt)):
            ar = math.radians(ang_deg)
            u_xy = np.array([-math.sin(ar), -math.cos(ar)])
            dv = sl_r[:, :2] - c_rth[:2][None, :]
            dr = np.hypot(dv[:, 0], dv[:, 1])
            sec = (dv @ u_xy) / np.maximum(dr, 1e-6) >= math.cos(0.32)
            r_hit = float(dr[sec].max()) if sec.any() else 0.105
            Q_rt[ri, cj] = [c_rth[0] + u_xy[0] * (r_hit + 0.012), c_rth[1] + u_xy[1] * (r_hit + 0.012), pz]
    r_kozane_tas = pf.solidify_plate_grid(
        f"{px}_right_kozane_tas", Q_rt, p_obs_void, ref_origin=r_hip_j,
        thick=0.0045, rim_lip=0.0018, rigid_joint="RightUpLeg", role="band", side="R", no_conform=True,
    )
    r_kozane_tas.custom_pbr_fn = _kozane_crescent_pbr

    items.append(compile_hero_piece(
        cid, f"{px}_hakama_kozane_tasset",
        "Pinstriped Charcoal Hakama, Gold-Bordered Haori Peplum, Cream Under-Tabs & Right Kozane Tasset",
        "legs", hakama_pts + [haori_peplum] + cream_tabs + [r_kozane_tas], legged=True,
    ))

    # --- 5. FEET (`stf_{s}_mon_greaves_zori`): Seamless welded black suneate shin-greaves (`shaft`) with centered gold `O` mon over crisp white tabi (`foot`) & zori (`sole`)! ---
    ft_pts: List[Part] = []
    for side_nm in (L, R):
        # `top_f=0.84` builds: [0]=sole (plaited straw zori), [1]=shaft (shin from ankle to 84% knee!), [2]=u_foot (foot strictly below ankle!)
        bt_side = boot(f"{px}_tabi", side_nm, p_suneate, top_f=0.84, ease=0.0095, sole_paint=p_straw)
        sole_pt, shaft_pt, foot_pt = bt_side[0], bt_side[1], bt_side[2]
        foot_pt.paint = p_tabi

        def _suneate_3d_mon_pbr(sh_h: int, W: int, sh_ref: Part = shaft_pt) -> Dict[str, Any]:
            xyz, ctr = sample_part_xyz_on_uv(sh_ref, sh_h, W)
            dx = xyz[..., 0] - ctr[..., 0]
            dy = xyz[..., 1] - ctr[..., 1]
            pz = xyz[..., 2]
            z_hi = float(sh_ref.P[0, :, 2].mean())
            z_lo = float(sh_ref.P[-1, :, 2].mean())
            z_span = max(z_hi - z_lo, 0.16)
            # Centered circular Imperial-gold `enso` ring mon on the exact anterior shin (`dy < -0.014`)!
            z_mon = z_lo + 0.56 * z_span
            r_3d = np.hypot(dx, pz - z_mon)
            in_mon = (dy < -0.014) & (r_3d >= 0.0185) & (r_3d <= 0.0305)
            # Subtle dark bronze-ochre horizontal cord ties near top & bottom of shin-greave (0% red!)
            vf = np.clip((z_hi - pz) / z_span, 0.0, 1.0)
            in_cord = (np.abs(vf - 0.06) < 0.014) | (np.abs(vf - 0.14) < 0.012) | (np.abs(vf - 0.80) < 0.012) | (np.abs(vf - 0.88) < 0.014)
            in_ank_tabi = vf > 0.96

            c_blk = lin_c("#12151a")
            c_gld = lin_c("#f2c844")
            c_brz = lin_c("#6e501e")
            c_wht = lin_c("#f0eee8")

            alb = np.where(
                in_ank_tabi[..., None], c_wht[None, None, :],
                np.where(in_mon[..., None], c_gld[None, None, :], np.where(in_cord[..., None], c_brz[None, None, :], c_blk[None, None, :])),
            )
            rgh = np.where(in_ank_tabi, 0.74, np.where(in_mon, 0.18, np.where(in_cord, 0.48, 0.20))).astype(np.float32)
            met = np.where(in_mon, 0.95, np.where(in_cord, 0.38, 0.04)).astype(np.float32)
            hgt = np.where(in_mon, 0.86, np.where(in_cord, 0.72, 0.42)).astype(np.float32)
            return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.95, np.float32)}

        def _white_tabi_foot_pbr(sh_h: int, W: int, ft_ref: Part = foot_pt) -> Dict[str, Any]:
            xyz, ctr = sample_part_xyz_on_uv(ft_ref, sh_h, W)
            dx = xyz[..., 0] - ctr[..., 0]
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            # Subtle split-toe tabi cleft seam near front toe tip (`v > 0.72`)
            cleft = (v > 0.72) & (np.abs(dx + (0.008 if side_nm == L else -0.008)) < 0.0035)
            weave = 0.96 + 0.06 * np.sin(u * 110.0) * np.cos(v * 90.0)
            c_tb = lin_c("#f0eee8")
            c_cl = lin_c("#b5b2a8")
            alb = np.where(cleft[..., None], c_cl[None, None, :], c_tb[None, None, :] * weave[..., None])
            return {
                "albedo_lin": alb.astype(np.float32),
                "roughness": np.full((sh_h, W), 0.74, np.float32),
                "metallic": np.zeros((sh_h, W), np.float32),
                "height": np.where(cleft, 0.16, 0.50 * weave).astype(np.float32),
                "ao": np.where(cleft, 0.58, 0.96).astype(np.float32),
            }

        shaft_pt.custom_pbr_fn = _suneate_3d_mon_pbr
        foot_pt.custom_pbr_fn = _white_tabi_foot_pbr

        # Sculpted 3D matte-black *zori* sandal V-straps (`hanao`) + ankle strap over white tabi foot!
        fj = J(side_nm + "Foot")
        sgn_f = 1.0 if side_nm == L else -1.0
        fv = core.CO[(core.CO[:, 0] * sgn_f > 0.01) & (core.CO[:, 2] < fj[2] + 0.03)]
        y_toe_f = float(fv[:, 1].min()) + 0.020
        xc_f = 0.5 * (float(fv[:, 0].min()) + float(fv[:, 0].max()))
        p_thong, _ = lib.anchor_on_part([sole_pt, foot_pt], [xc_f, y_toe_f, 0.042], sink=0.002)
        zori_straps: List[Part] = []
        for sgn_v, tag_v in ((-1.0, "in"), (1.0, "out")):
            p_side_z, _ = lib.anchor_on_part([sole_pt, foot_pt], [xc_f + sgn_v * 0.055, float(fj[1]) - 0.012, 0.016], sink=0.002)
            p_mid_z, _ = lib.anchor_on_part([sole_pt, foot_pt], [xc_f + sgn_v * 0.025, 0.5 * (y_toe_f + float(fj[1])), 0.064], sink=-0.004)
            zs_p = lib.capped_tube(f"{px}_zori_strap_{side_nm[0]}_{tag_v}", [p_thong, p_mid_z, p_side_z], 0.0075, 0.0075, p_suneate, n=8, rigid_joint=side_nm + "Foot")
            zs_p.no_conform = True
            zori_straps.append(zs_p)

        ft_pts.extend([sole_pt, shaft_pt, foot_pt] + zori_straps)

    items.append(compile_hero_piece(cid, f"{px}_mon_greaves_zori", "True-Heir Ring-Mon Lacquered Suneate Greaves, White Tabi & Zori", "feet", ft_pts))

    # --- 6. BACK (`stf_{s}_saya_scabbard`): Black-and-gold lacquered katana saya scabbard tucked through left hip obi ---
    pad_sy, oc_sy = lib.dorsal_pack_pad(f"{px}_saya_mount", None, p_bronze_wrap, w_pad=0.12, h_pad=0.10, z_center=core.WAIST + 0.015, gap=0.011, thick=0.038)
    pad_sy.custom_pbr_fn = _bronze_cord_wrap_pbr
    lx_obi = float(obi.P[:, :, 0].max()) + 0.012
    saya_pts = [
        np.array([lx_obi + 0.010, -0.025, core.WAIST + 0.068], dtype=np.float64),
        np.array([0.042, float(oc_sy[1]) - 0.003, core.WAIST + 0.015], dtype=np.float64),
        np.array([-0.035, float(oc_sy[1]) + 0.018, core.WAIST - 0.075], dtype=np.float64),
        np.array([-0.155, float(oc_sy[1]) + 0.068, core.KNEE + 0.055], dtype=np.float64),
    ]
    saya_body = lib.capped_tube(f"{px}_saya_body", saya_pts, 0.017, 0.014, p_obs_void, n=12, rigid_joint="Hips")
    saya_body.no_conform = True
    koiguchi = lib.capped_tube(f"{px}_saya_koiguchi", [saya_pts[0], saya_pts[0] * 0.82 + saya_pts[1] * 0.18], 0.0195, 0.0185, p_gold, n=12, rigid_joint="Hips")
    koiguchi.no_conform = True
    kojiri = lib.capped_tube(f"{px}_saya_kojiri", [saya_pts[-2] * 0.18 + saya_pts[-1] * 0.82, saya_pts[-1]], 0.0155, 0.008, p_gold, n=12, rigid_joint="Hips")
    kojiri.no_conform = True
    sageo = lib.capped_tube(f"{px}_saya_sageo", [saya_pts[1] * 0.85 + saya_pts[2] * 0.15, saya_pts[1] * 0.65 + saya_pts[2] * 0.35], 0.021, 0.021, p_bronze_wrap, n=12, rigid_joint="Hips")
    sageo.no_conform = True
    sageo.custom_pbr_fn = _bronze_cord_wrap_pbr

    items.append(compile_hero_piece(cid, f"{px}_saya_scabbard", "Black-and-Gold Urushi True-Heir Nodachi Saya Scabbard", "back", [pad_sy, saya_body, koiguchi, kojiri, sageo]))

    return items


# ===========================================================================================================
# 10. OUTFIT DEFINITIONS & MANIFEST ASSEMBLY
# ===========================================================================================================

def ogadei_outfit(s: str) -> Dict[str, Any]:
    px = f"ogm_{s}"
    return {
        "head": f"{px}_crimson_headband",
        "torso": f"{px}_crimson_fur_panoply",
        "gloves": f"{px}_gold_bracers",
        "legs": f"{px}_gold_tasset_skirts",
        "feet": f"{px}_gold_greave_sandals",
        "back": f"{px}_bow_quiver_pack",
        "hold": {"R": "ogm_ogadei_crimson_sabre"},
        "char_type": "pc",
        "type": "pc",
        "role": "pc",
        "primary_sex": "male",
        "ancestry": {"asian": 0.78, "caucasian": 0.16, "african": 0.06},
        "skin": ["#d4a682"],
        "hair": "hair_s3_10_long_back_plait",
        "hair_colors": ["#141214"],
        "eye_colors": ["#2b1e17"],
        "morph": {"muscle": 0.68, "weight": 0.48, "proportion": 0.54, "age": 0.28},
    }


def jona_outfit(s: str) -> Dict[str, Any]:
    px = f"jon_{s}"
    return {
        "head": f"{px}_ascetic_brows_beard",
        "torso": f"{px}_exile_mala_tunic",
        "gloves": f"{px}_iron_wrap_bracers",
        "legs": f"{px}_exile_cropped_trousers",
        "feet": f"{px}_white_shin_wraps",
        "back": f"{px}_fluttering_scarf_tails",
        "hold": {"R": "jon_jona_crescent_ji_halberd", "L": "jon_jona_mountain_blossom"},
        "char_type": "important_npc",
        "type": "important_npc",
        "role": "important_npc",
        "primary_sex": "male",
        "ancestry": {"asian": 0.56, "african": 0.28, "caucasian": 0.16},
        "skin": ["#b98a62"],
        "hair": None,
        "hair_colors": ["#f2f0ea"],
        "eye_colors": ["#3c2c20"],
        "morph": {"age": 0.72, "weight": -0.18, "muscle": 0.38},
    }


def dawron_outfit(s: str) -> Dict[str, Any]:
    px = f"dwr_{s}"
    return {
        "head": f"{px}_raptor_beak_crest",
        "torso": f"{px}_osteoderm_pictograph_harness",
        "gloves": f"{px}_crimson_sinew_wraps",
        "legs": f"{px}_osteoderm_tasset_kilt",
        "feet": f"{px}_crimson_ankle_cords",
        "back": f"{px}_saffron_glyph_cape",
        "hold": {"R": "dwr_kimr_roc_snatcher_hook", "L": "dwr_kimr_osteoderm_talon_buckler"},
        "char_type": "pc",
        "type": "pc",
        "role": "pc",
        "primary_sex": "male",
        "ancestry": {"asian": 0.66, "caucasian": 0.24, "african": 0.10},
        "skin": ["#c28c66"],
        "hair": None,
        "hair_colors": ["#ede9e0"],
        "eye_colors": ["#332218"],
        "morph": {"muscle": 0.92, "weight": 0.68, "proportion": 0.60},
    }


def stefania_outfit(s: str) -> Dict[str, Any]:
    px = f"stf_{s}"
    return {
        "head": f"{px}_silver_bob_corruption",
        "torso": f"{px}_true_heir_haori_kozane",
        "gloves": f"{px}_corrupted_valley_claw",
        "legs": f"{px}_hakama_kozane_tasset",
        "feet": f"{px}_mon_greaves_zori",
        "back": f"{px}_saya_scabbard",
        "hold": {"R": "stf_stefania_true_heir_nodachi"},
        "char_type": "pc",
        "type": "pc",
        "role": "pc",
        "primary_sex": "female",
        "caste": "true_heir",
        "ancestry": {"asian": 0.68, "caucasian": 0.26, "african": 0.06},
        "skin": ["#cfd5de"],
        "hair": None,
        "hair_colors": ["#b8c0cc"],
        "eye_colors": ["#9aa6b8"],
        "morph": {"muscle": 0.56, "weight": 0.42, "proportion": 0.54, "age": 0.24},
    }


def main() -> None:
    t0 = time.perf_counter()
    with lib.cultural_motif_scope(HERO_HEX, HERO_PATTERNS), hero_pbr_hook():
        props_list = build_all_hero_props()

        set_body("mpfb_male")
        male_items = (
            build_ogadei_for_sex("m")
            + build_jona_for_sex("m")
            + build_dawron_for_sex("m")
            + build_stefania_for_sex("m")
        )

        set_body("mpfb_female")
        female_items = (
            build_ogadei_for_sex("f")
            + build_jona_for_sex("f")
            + build_dawron_for_sex("f")
            + build_stefania_for_sex("f")
        )

    tier_patches = [
        {
            "people_id": "historians",
            "tier_id": "pc_ogadei_crimson_monk",
            "share": 0.0,
            "label": "Ogadei · Crimson Warrior-Monk (PC)",
            "male": ogadei_outfit("m"),
            "female": ogadei_outfit("f"),
        },
        {
            "people_id": "islanders",
            "tier_id": "npc_jona_battered_isle_leader",
            "share": 0.0,
            "label": "Jona · Leader of the Battered Isle Exiles (Ruler NPC)",
            "male": jona_outfit("m"),
            "female": jona_outfit("f"),
        },
        {
            "people_id": "kimr",
            "tier_id": "pc_dawron_roc_snatcher",
            "share": 0.0,
            "label": "Dawron Roc-Snatcher · Kimr Canyon Raptor-Hunter (PC)",
            "male": dawron_outfit("m"),
            "female": dawron_outfit("f"),
        },
        {
            "people_id": "eternian",
            "tier_id": "pc_heir_stefania",
            "share": 0.0,
            "label": "Heir Stefania · Silver-Skinned Valley Survivor (PC)",
            "male": stefania_outfit("m"),
            "female": stefania_outfit("f"),
        },
    ]

    gnat.write_culture_manifest(
        culture_id="eternian",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_heroes_ogadei_jona_dawron_stefania",
        tier_patches=tier_patches,
    )


if __name__ == "__main__":
    main()
