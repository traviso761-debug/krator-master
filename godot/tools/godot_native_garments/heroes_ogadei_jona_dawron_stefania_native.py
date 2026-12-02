#!/usr/bin/env python3
"""Godot-Native 1K PBR Named Heroes Batch A (`heroes_ogadei_jona_dawron_stefania_native.py`).

Builds 4 complete M+F 1K PBR hero / ruler wardrobes (`48` rigged `.glb` + `.gshapes.bin` pieces)
and `6` bespoke 1K PBR held weapons, shields & hand props:

  1. `historians.pc_ogadei_crimson_monk` — Ogadei · Crimson Warrior-Monk (PC, M+F, male primary)
       * `ogm_{s}_crimson_headband`    : Crimson silk martial headband + central 24k gold sun-medallion & studs
       * `ogm_{s}_crimson_fur_panoply` : Crimson-magenta brocade fur-lined coat over 24k gold laminar cuirass
                                         & asymmetric left 3-tier gold laminar pauldron + cross-belts
       * `ogm_{s}_gold_bracers`        : Gold laminar forearm vambraces over crimson silk & tawny fur cuffs
       * `ogm_{s}_gold_tasset_skirts`  : Gold laminar thigh-skirts + twin pointed gold/crimson tasset pendants
                                         framed by fur-trimmed crimson coat skirts over crimson trousers
       * `ogm_{s}_gold_greave_sandals` : Fluted gold shin-greaves over crimson wraps & fur-trimmed open sandals
       * `ogm_{s}_bow_quiver_pack`     : Curved recurve bow (with crimson silk tassel) + black-fletched quiver
       * `R`: `ogm_ogadei_crimson_sabre` (~1.02 m curved katana/sabre, +Y blade, +Z convex edge)

  2. `islanders.npc_jona_battered_isle_leader` — Jona · Leader of the Battered Isle Exiles (Ruler NPC, M+F)
       * `jon_{s}_ascetic_brows_beard` : Sculpted white temple hair-tufts, long white brows & pointed beard
       * `jon_{s}_exile_mala_tunic`    : `open_torso=True` sleeveless sage-green hemp tunic, white neck-scarf,
                                         16 sculpted walnut mala beads, slate-iron 3-lame pauldrons, crimson/white
                                         knotted sashes & twin yellow double-gourd flasks at left hip
       * `jon_{s}_iron_wrap_bracers`   : Slate-iron forearm splint-plates lashed over white linen wraps
       * `jon_{s}_exile_cropped_trousers`: Loose umber-brown cropped martial trousers gathered below knee
       * `jon_{s}_white_shin_wraps`    : `open_feet=True` crisscrossed white cloth shin-puttees (bare feet!)
       * `jon_{s}_fluttering_scarf_tails`: Twin sweeping white linen scarf tails streaming behind shoulders
       * `R`: `jon_jona_crescent_ji_halberd` (~1.88 m crescent halberd + bone lug + 3-node Verlet `Tassel_0` feathers)
       * `L`: `jon_jona_mountain_blossom` (5-petaled purple-violet mountain flower held delicately in offhand)

  3. `kimr.pc_dawron_roc_snatcher` — Dawron Roc-Snatcher · Kimr Canyon Raptor-Hunter (PC, M+F)
       * STRICT KIMR LAWS: `0.00` metalness (`max(ORM[..., 2]) == 0`), `0` wood, canonical Kimr geometric glyphs!
       * `dwr_{s}_raptor_beak_crest`   : Carved golden mammoth-ivory hooked raptor-beak mask, obsidian eye-rings,
                                         black Doedicurus cheek-plates, white dread-wraps, red headband & 3-prong Roc crest
       * `dwr_{s}_osteoderm_pictograph_harness`: `open_torso=True` black Doedicurus osteoderm cuirass & shoulder plaques
                                         with white Kimr labyrinth glyphs, crimson sinew X-ropes & saffron glyph streamers
       * `dwr_{s}_crimson_sinew_wraps` : Cochineal-red braided sinew coils on biceps & wrists
       * `dwr_{s}_osteoderm_tasset_kilt`: Three black osteoderm glyph plaques + red cord tassels over saffron loin-panel
                                         and dark charcoal hide knee-breeches
       * `dwr_{s}_crimson_ankle_cords` : `open_feet=True` cochineal-red braided ankle cords (bare feet!)
       * `dwr_{s}_saffron_glyph_cape`  : Full-length saffron canyon-wool cloak with crimson-on-gold Kimr frieze
       * `R`: `dwr_kimr_roc_snatcher_hook` (0 metal, 0 wood mammoth-bone haft, obsidian spear-tip & ivory Roc-gaff hook)
       * `L`: `dwr_kimr_osteoderm_talon_buckler` (0 metal, 0 wood hexagonal Doedicurus carapace shield, red X-cords & ivory talons)

  4. `eternian.pc_heir_stefania` — Heir Stefania · Silver-Skinned Valley Survivor (PC, M+F, female primary)
       * STRICT ETERNAL STATE COLOR LAW: `0%` RED (`R > 0.28 & R > 2.35*G == 0` across every pixel!)
       * `stf_{s}_silver_bob_corruption`: Sleek silver True-Heir bob, bronze-gold cord-wrapped front locks & obsidian jaw vein
       * `stf_{s}_true_heir_haori_kozane`: Dark teal-slate gold-bordered haori over amber-ochre kosode, black/gold kozane
                                          ring-crescent plackart, Imperial gold obi, olive right sleeve & left obsidian burst
       * `stf_{s}_corrupted_valley_claw`: Asymmetric dark-olive right kote cuff + full jagged black crystalline corrupted
                                          LeftForeArm & monstrous 5-clawed articulated LeftHand!
       * `stf_{s}_hakama_kozane_tasset` : Right-hip black/gold kozane crescent tasset + cream divided apron over charcoal hakama
       * `stf_{s}_mon_greaves_zori`     : Black-lacquered suneate shin-greaves with gold ring `O` mon over white tabi & zori
       * `stf_{s}_saya_scabbard`        : Black-and-gold lacquered nodachi saya scabbard tucked through left hip obi
       * `R`: `stf_stefania_true_heir_nodachi` (~1.24 m curved single-edged nodachi, white tsuka-ito, gold tsuba, 0% red)

Writes isolated `godot/tools/godot_native_garments/out/z_heroes_ogadei_jona_dawron_stefania_manifest.json`.
"""
from __future__ import annotations

from contextlib import contextmanager
import copy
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
from PIL import Image, ImageFilter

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
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame, frame  # noqa: E402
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
    "ogm_crimson_deep":  "#6e0f2b",
    "ogm_gold_lame":     "#e6b638",
    "ogm_gold_antique":  "#b58524",
    "ogm_tawny_fur":     "#bc8c54",
    "ogm_fur_dark":      "#7d562d",
    "ogm_cuir_brown":    "#59351f",
    "ogm_belt_dark":     "#382014",
    "ogm_cord_black":    "#1a1618",
    "ogm_ivory_collar":  "#ece5d8",
    "ogm_fletch_black":  "#1d1c20",
    # 2. Jona (`jon_` — Battered Isle Ascetic Master)
    "jon_sage_hemp":     "#6d8267",
    "jon_sage_dark":     "#4b5c47",
    "jon_white_linen":   "#eae5d9",
    "jon_beard_white":   "#f0eee8",
    "jon_walnut_bead":   "#633a1e",
    "jon_slate_iron":    "#424852",
    "jon_iron_dark":     "#282c33",
    "jon_sash_crimson":  "#b82924",
    "jon_gourd_yellow":  "#dfa42c",
    "jon_umber_pants":   "#523a2a",
    "jon_cord_tan":      "#825a3c",
    # 3. Dawron (`dwr_` — Kimr Canyon Raptor-Hunter, 0.00 Metal & 0 Wood!)
    "dwr_osteoderm_blk": "#21262d",
    "dwr_obsidian":      "#111318",
    "dwr_glyph_white":   "#f0ece2",
    "dwr_ivory_gold":    "#d8a436",
    "dwr_mammoth_pale":  "#eae0cb",
    "dwr_cochineal_red": "#c42420",
    "dwr_crimson_deep":  "#871714",
    "dwr_saffron_wool":  "#ebb228",
    "dwr_dread_white":   "#ebe7de",
    "dwr_hide_charcoal": "#24272c",
    # 4. Heir Stefania (`stf_` — Eternal State True-Heir Survivor, STRICT 0% RED!)
    "stf_silver_hair":   "#b8bfc9",
    "stf_silver_shadow": "#868f9c",
    "stf_haori_teal":    "#162830",
    "stf_haori_deep":    "#0f1c22",
    "stf_heir_gold":     "#dfb136",
    "stf_gold_bright":   "#f0c84b",
    "stf_amber_kosode":  "#c98e2c",
    "stf_bronze_wrap":   "#8c6528",
    "stf_olive_kote":    "#232b1f",
    "stf_obsidian_void": "#0e1016",
    "stf_void_indigo":   "#1c2033",
    "stf_cream_apron":   "#dad2be",
    "stf_hakama_slate":  "#383c40",
    "stf_tabi_white":    "#eeece6",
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
# 2. PROCEDURAL MOTIF, KIMR GEOMETRIC PICTOGRAPH & CUSTOM 1K PBR ENGINE
# ===========================================================================================================

def kimr_pictograph_mask(u: np.ndarray, v: np.ndarray, variant: int = 0) -> np.ndarray:
    """Crisp canonical Kimr stepped-mesa, canyon-labyrinth, & 3-toed Roc-talon geometric pictographs.
    100% geometric Southwestern/Tapu'at canyon iconography — ZERO real-world kanji or letters!
    """
    out = np.zeros_like(u, dtype=np.float32)
    if variant == 0:
        # Concentric stepped kiva-labyrinth diamond + terraced canyon-mesa corners
        dx = np.abs(u - 0.50) * 2.0
        dy = np.abs(v - 0.50) * 2.0
        q_man = np.round(dx * 6.0) / 6.0 + np.round(dy * 6.0) / 6.0
        ring1 = (np.abs(q_man - 0.48) < 0.075) & (dx < 0.62) & (dy < 0.62)
        ring2 = (np.abs(q_man - 0.96) < 0.075) & (dx < 0.84) & (dy < 0.84)
        cross_h = (np.abs(v - 0.50) < 0.042) & (dx < 0.82) & (dx > 0.14)
        cross_v = (np.abs(u - 0.50) < 0.042) & (dy < 0.82) & (dy > 0.14)
        eye = (dx < 0.09) & (dy < 0.09)
        border = ((dx > 0.86) & (dx < 0.93) & (dy < 0.93)) | ((dy > 0.86) & (dy < 0.93) & (dx < 0.93))
        out = (ring1 | ring2 | cross_h | cross_v | eye | border).astype(np.float32)
    elif variant == 1:
        # Tiled stepped canyon-key & raptor-talon chevron frieze (for cape hem & shoulder streamers!)
        cu = (u * 8.0) % 1.0
        lv = v
        step_x = np.floor(cu * 4.0) / 4.0
        mesa = (np.abs(lv - (0.28 + 0.44 * np.abs(cu - 0.5) * 2.0)) < 0.10) | (np.abs(cu - 0.50) < 0.08) & (lv > 0.22) & (lv < 0.78)
        key_hook = (np.abs(step_x - 0.25) < 0.05) & (np.abs(lv - 0.52) < 0.18)
        bars = (lv < 0.12) | (lv > 0.88)
        out = (mesa | key_hook | bars).astype(np.float32)
    else:
        # Raptor-talon 3-prong trident + stepped mesa base (for tasset plaques & buckler!)
        dx = u - 0.50
        adx = np.abs(dx)
        shaft = (adx < 0.048) & (v > 0.16) & (v < 0.84)
        tine_out = (np.abs(adx - (0.14 + 0.14 * np.clip(0.58 - v, 0.0, 0.4))) < 0.044) & (v > 0.18) & (v < 0.58)
        cross_bar = (np.abs(v - 0.58) < 0.045) & (adx < 0.28)
        step_base = ((np.abs(v - 0.74) < 0.045) & (adx < 0.36)) | ((np.abs(v - 0.84) < 0.045) & (adx < 0.44))
        out = (shaft | tine_out | cross_bar | step_base).astype(np.float32)
    return out


def shanwen_gold_lame_field(u: np.ndarray, v: np.ndarray, cols: int = 18, rows: int = 9) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Rectangular Chinese/Steppe `shanwen`/`kozane` gold laminar plates with dark cord lacing & rivets."""
    cu = (u * cols) % 1.0
    rv = (v * rows) % 1.0
    seam_u = (cu < 0.09) | (cu > 0.91)
    seam_v = rv < 0.12
    cord = ((np.abs(cu - 0.28) < 0.06) | (np.abs(cu - 0.72) < 0.06)) & (rv < 0.30)
    rivet = np.hypot((cu - 0.50) / 0.14, (rv - 0.58) / 0.16) < 1.0
    is_cord = cord | (seam_u & seam_v)
    hgt = np.where(is_cord, 0.72, np.where(seam_u | seam_v, 0.16, np.where(rivet, 0.86, 0.46 + 0.28 * rv))).astype(np.float32)
    ao = np.where(seam_u | seam_v, 0.56, 0.92 + 0.08 * rv).astype(np.float32)
    return hgt, is_cord, ao


@contextmanager
def hero_pbr_hook():
    """Extend `gnat.synthesize_godot_native_pbr_atlas` in-memory to support `Part.custom_pbr_fn`,
    Kimr `0.00` metalness enforcement, and Eternian `0%` red sRGB sanitization."""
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
                c_nrm = gnat._sobel_height_to_normal(res["height"].astype(np.float32), strength=float(res.get("normal_strength", 3.2)))
                nrm_xyz[y0:y0 + sh_h] = gnat._blend_rnm(nrm_xyz[y0:y0 + sh_h], c_nrm, float(res.get("normal_blend", 0.85)))
            y0 = min(H - 1, y0 + sh_h)

        if culture.lower() == "kimr":
            met_1k[:] = 0.0
            touched = True
        if culture.lower() == "eternian":
            srgb = np.power(np.clip(alb, 0.0, 1.0), 1.0 / 2.2)
            alb = np.power(np.clip(sanitize_zero_red_srgb01(srgb), 0.0, 1.0), 2.2).astype(np.float32)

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

        return alb, alpha_full, orm_rgb, nrm_rgb01, em_tex01, em_factor, meta

    gnat.synthesize_godot_native_pbr_atlas = _wrapped
    try:
        yield
    finally:
        gnat.synthesize_godot_native_pbr_atlas = orig_synth


# ===========================================================================================================
# 3. GLB POST-PROCESSORS (1K JPEG Q95 ENFORCEMENT, ZERO-METAL, ZERO-RED, HEAD-WEIGHT STRIPPING)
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
    """Guarantee exact `1024x1024` JPEG Q95 Albedo/Normal + `512x512` ORM, plus Kimr `B==0` & Stefania `0` red."""
    j, b = glbio.read_glb(glb_path.read_bytes())
    blobs: Dict[int, bytes] = {}
    changed = False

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
        pil = Image.open(io.BytesIO(raw)).convert("RGB")

        if nm.endswith("_orm"):
            if pil.size != (512, 512):
                pil = pil.resize((512, 512), Image.LANCZOS)
                changed = True
            arr = np.asarray(pil, dtype=np.uint8).copy()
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
            elif pil.size != (512, 512):
                buf = io.BytesIO()
                pil.save(buf, "JPEG", quality=95, subsampling=0, optimize=True)
                blobs[ibv] = buf.getvalue()
                im_meta["mimeType"] = "image/jpeg"
                changed = True
        else:
            need_save = (pil.size != (1024, 1024)) or (im_meta.get("mimeType") != "image/jpeg")
            if pil.size != (1024, 1024):
                pil = pil.resize((1024, 1024), Image.LANCZOS)
            if zero_red and nm.endswith("_albedo"):
                arr01 = np.asarray(pil, dtype=np.float32) / 255.0
                clean01 = sanitize_zero_red_srgb01(arr01)
                pil = Image.fromarray(np.rint(clean01 * 255.0).astype(np.uint8), "RGB")
                need_save = True
            if need_save:
                buf = io.BytesIO()
                pil.save(buf, "JPEG", quality=95, subsampling=0 if zero_red else 2, optimize=True)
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
# 4. GEOMETRY HELPERS (RIBBONS, SWEPT TUBES, CAPE CONFORMING, 1K PBR PROPS + VERLET TASSEL_0)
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
        bk = surf[(surf[:, 1] > 0.02) & (np.abs(surf[:, 0]) <= 0.38)]
        if len(bk):
            chunks.append(bk)
    if not chunks:
        return
    bk_all = np.vstack(chunks)
    R_m, C_m = mp.P.shape[:2]
    for ri in range(5, R_m):
        ramp = min(1.0, (ri - 4) / 5.0)
        y_req = mp.P[ri, :, 1].copy()
        for cj in range(C_m):
            px, py, pz = float(mp.P[ri, cj, 0]), float(mp.P[ri, cj, 1]), float(mp.P[ri, cj, 2])
            near = bk_all[(np.abs(bk_all[:, 0] - px) <= 0.042) & (np.abs(bk_all[:, 2] - pz) <= 0.032)]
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
        alb_buf, "JPEG", quality=95, subsampling=0 if zero_red else 2, optimize=True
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
        nrm_buf, "JPEG", quality=95, subsampling=2, optimize=True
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
    # Gold pommel cap (`kashira`: y = -0.220 .. -0.190)
    m_og.add_lathe([(-0.220, 0.004, 0.006), (-0.214, 0.013, 0.020), (-0.190, 0.013, 0.019)], n_seg=14, mat_slot=0)
    # Diamond-wrapped black silk tsuka hilt (`y = -0.190 .. +0.024`)
    m_og.add_lathe([(-0.190, 0.012, 0.018), (-0.085, 0.0125, 0.0185), (0.024, 0.013, 0.0195)], n_seg=14, mat_slot=1)
    # Ornate circular chased gold tsuba guard (`y = +0.024 .. +0.036, r = 0.044`) + gold habaki collar (`+0.036 .. +0.062`)
    m_og.add_lathe([(0.024, 0.014), (0.026, 0.044), (0.034, 0.044), (0.036, 0.015)], n_seg=24, mat_slot=0)
    m_og.add_box((0.0, 0.049, 0.002), (0.0065, 0.014, 0.017), mat_slot=0, bevel=0.002)
    # Single-edged curved katana/sabre blade (`y = +0.060 .. +0.800`, curving back `-Z` so convex cutting belly faces `+Z` knuckles!)
    sabre_stations = []
    for k in range(15):
        t = k / 14.0
        yv = 0.060 + 0.740 * t
        zc = 0.004 + 0.010 * math.sin(math.pi * t) - 0.036 * (t ** 2.15)
        wz = (0.033 - 0.008 * t) * (1.0 if t < 0.88 else max(0.06, (1.0 - t) / 0.12))
        tx = 0.0042 * (1.0 - 0.55 * t) * (1.0 if t < 0.92 else 0.35)
        sabre_stations.append((yv, zc, wz, tx))
    m_og.add_blade(sabre_stations, mat_slot=2)

    def _tsuka_band(sh: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        d1 = np.abs(((u * 8.0 + v * 11.0) % 1.0) - 0.5) * 2.0
        d2 = np.abs(((u * 8.0 - v * 11.0) % 1.0) - 0.5) * 2.0
        wrap = (d1 < 0.36) | (d2 < 0.36)
        c_blk = lin_c("#18171c")
        c_ray = lin_c("#9e193c")
        alb = np.where(wrap[..., None], c_blk[None, None, :], c_ray[None, None, :])
        return {
            "albedo_lin": alb,
            "roughness": np.where(wrap, 0.68, 0.38).astype(np.float32),
            "metallic": np.zeros((sh, W), np.float32),
            "height": np.where(wrap, 0.75, 0.28).astype(np.float32),
            "ao": np.where(wrap, 0.92, 0.68).astype(np.float32),
        }

    props.append(export_hero_prop_glb(
        "ogm_ogadei_crimson_sabre",
        m_og,
        [
            {"color": "#e8b83a", "roughness": 0.22, "metallic": 0.96},
            {"custom_band_fn": _tsuka_band},
            {"color": "#d8dee8", "roughness": 0.19, "metallic": 0.96},
        ],
        {
            "label": "Ogadei's Gold-Tsuba Crimson Monk Sabre",
            "hand": "R",
            "kind": "scimitar",
            "grip": "fist",
            "people": "historians",
            "culture_label": "Historians",
            "subset": "Named Heroes Batch A",
            "blade": [0.06, 0.80],
            "support": [0.0, -0.10, 0.0, 0.0, -0.10, 0.0],
        },
    ))

    # -------------------------------------------------------------------------------------------------------
    # 2. Jona's Crescent Ji Halberd (`jon_jona_crescent_ji_halberd`, ~1.88 m + 3-node Verlet `Tassel_0`!)
    # -------------------------------------------------------------------------------------------------------
    m_ji = gnat.NativePropMesh()
    # Turned hardwood shaft (`y = -0.66 .. +0.84, r = 0.0148 m` -> total length `-0.66 .. +1.22 = 1.88 m`!)
    m_ji.add_lathe([(-0.66, 0.004), (-0.64, 0.0155), (-0.08, 0.0148), (0.34, 0.0148), (0.72, 0.0152)], n_seg=14, mat_slot=0)
    # Cord-wrapped grip & socket bindings
    for y_lo, y_hi in ((-0.06, 0.16), (0.58, 0.65), (0.79, 0.85)):
        m_ji.add_lathe([(y_lo, 0.0168), (0.5 * (y_lo + y_hi), 0.0172), (y_hi, 0.0168)], n_seg=14, mat_slot=1)
    # Steel socket collar (`y = +0.65 .. +0.84`) + double-edged steel spearhead (`y = +0.84 .. +1.22`)
    m_ji.add_lathe([(0.65, 0.0175), (0.74, 0.021), (0.84, 0.018)], n_seg=14, mat_slot=2)
    spear_pts = [
        (0.84, 0.0, 0.044, 0.0065),
        (0.92, 0.0, 0.056, 0.0062),
        (1.04, 0.0, 0.042, 0.0050),
        (1.15, 0.0, 0.022, 0.0032),
        (1.22, 0.0, 0.002, 0.0010),
    ]
    m_ji.add_blade(spear_pts, mat_slot=2)
    # Forward-swept Crescent Moon Axe-Blade on `+Z` (`y = +0.62 .. +0.96, z = +0.06 .. +0.168`) + twin mounting struts!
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
    # Carved pale Bone Cross-Lug on `-Z` (`y = +0.75, z = -0.018 .. -0.148`, forked condyle knob at end!)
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

    # 3-Node Verlet `Tassel_0 -> Tassel_0_tip` suspended from bone cross-lug (`[0.0, 0.745, -0.092]`)
    L1_ji, L2_ji = 0.135, 0.185
    m_ts1 = gnat.NativePropMesh()
    m_ts2 = gnat.NativePropMesh()
    for fi, (dx_f, dy_f, len_mul) in enumerate(((-0.016, -0.018, 0.92), (0.0, 0.016, 1.00), (0.016, -0.006, 0.86))):
        # Segment 1 (`[0,0,0] .. [0,0,+L1]`): braided leather thong + upper feather quill
        add_swept_tube(
            m_ts1,
            [(dx_f * 0.3, dy_f * 0.3, 0.0), (dx_f * 0.8, dy_f * 0.8, L1_ji * 0.65), (dx_f, dy_f, L1_ji)],
            [(0.0032, 0.0032), (0.0030, 0.0030), (0.0040, 0.0080)],
            mat_slot=1, n_seg=6,
        )
        # Segment 2 (`[0,0,0] .. [0,0,+L2]`): sculpted barred eagle feather vane!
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
    # Gracefully curved green stem (`y = -0.095 .. +0.115`)
    add_swept_tube(
        m_fl,
        [(0.018, -0.095, -0.012), (0.005, -0.030, -0.004), (0.000, 0.045, 0.004), (0.004, 0.115, 0.010)],
        [(0.0030, 0.0030), (0.0032, 0.0032), (0.0030, 0.0030), (0.0042, 0.0042)],
        mat_slot=0, n_seg=8,
    )
    # 2 small green stem leaves
    for sgn_l, y_lf in ((-1.0, 0.038), (1.0, 0.072)):
        add_swept_tube(
            m_fl,
            [(0.002, y_lf, 0.004), (0.018 * sgn_l, y_lf + 0.018, 0.016), (0.034 * sgn_l, y_lf + 0.026, 0.024)],
            [(0.0025, 0.004), (0.0020, 0.010), (0.0010, 0.002)],
            mat_slot=0, n_seg=6,
        )
    # 5 spreading purple-violet petals (`y = +0.115 .. +0.156`) + golden stamen center!
    blossom_c = np.array([0.004, 0.120, 0.012], dtype=np.float64)
    for k_p in range(5):
        ang_p = k_p * (2.0 * math.pi / 5.0)
        dx_p, dz_p = math.cos(ang_p), math.sin(ang_p)
        add_swept_tube(
            m_fl,
            [
                tuple(blossom_c),
                tuple(blossom_c + np.array([dx_p * 0.022, 0.016, dz_p * 0.022])),
                tuple(blossom_c + np.array([dx_p * 0.040, 0.026, dz_p * 0.040])),
            ],
            [(0.003, 0.006), (0.0025, 0.014), (0.0012, 0.003)],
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
    # Slightly curved carved pale mammoth-bone haft (`y = -0.48 .. +0.74`, ZERO wood!)
    bone_pts = [(0.0, -0.48 + 0.122 * k, 0.012 * math.sin(k * 0.45)) for k in range(11)]
    add_swept_tube(m_hk, bone_pts, [(0.016, 0.018)] * 11, mat_slot=0, n_seg=12)
    # Cochineal-crimson braided sinew grip & lashing coils
    for y_lo, y_hi in ((-0.10, 0.16), (0.58, 0.74), (-0.46, -0.38)):
        m_hk.add_lathe([(y_lo, 0.0185), (0.5 * (y_lo + y_hi), 0.0195), (y_hi, 0.0185)], n_seg=14, mat_slot=1)
    # Black Doedicurus osteoderm socket collar (`y = +0.68 .. +0.77`)
    m_hk.add_box((0.0, 0.725, 0.005), (0.022, 0.045, 0.026), mat_slot=2, bevel=0.005)
    # Knapped glossy-black obsidian spear-point (`y = +0.75 .. +1.04`, `0.00` metal!)
    obs_blade = [
        (0.75, 0.005, 0.052, 0.009),
        (0.83, 0.005, 0.064, 0.008),
        (0.94, 0.004, 0.038, 0.005),
        (1.04, 0.002, 0.003, 0.001),
    ]
    m_hk.add_blade(obs_blade, mat_slot=3)
    # Wicked forward-swept barbed golden mammoth-ivory Roc-gaff hook on `+Z` (`y = +0.64 .. +0.84`)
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
            {"color": "#c42420", "roughness": 0.66, "metallic": 0.0},
            {"color": "#21262d", "roughness": 0.40, "metallic": 0.0},
            {"color": "#111318", "roughness": 0.16, "metallic": 0.0},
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
    # Curved hexagonal black Doedicurus carapace shield facing `-X` (`x = -0.052 .. -0.098`, handle at `x = -0.008`)!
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

    # Rear mammoth-bone & rawhide grip bar (`x = -0.008`)
    add_swept_tube(m_sh, [(-0.042, -0.085, 0.0), (-0.008, -0.055, 0.0), (-0.008, 0.055, 0.0), (-0.042, 0.085, 0.0)], [(0.012, 0.012)] * 4, mat_slot=3, n_seg=10)
    # Thick sculpted 3D cochineal-red sinew X-lashings & horizontal cord bands across outer carapace (echoing Image 3!)
    for y_band in (-0.11, -0.06, 0.06, 0.11):
        c_pts = [(-0.098 + 0.032 * (zf * zf), y_band, zf * 0.205) for zf in np.linspace(-1.0, 1.0, 9)]
        add_swept_tube(m_sh, c_pts, [(0.0085, 0.0085)] * 9, mat_slot=2, n_seg=8)
    for sgn_x_cord in (-1.0, 1.0):
        x_pts = [(-0.100 + 0.028 * (tf * tf), tf * 0.165, sgn_x_cord * tf * 0.175) for tf in np.linspace(-1.0, 1.0, 9)]
        add_swept_tube(m_sh, x_pts, [(0.0090, 0.0090)] * 9, mat_slot=2, n_seg=8)
    # 6 curved golden mammoth-ivory Roc-talons studded around the hexagonal rim!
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
        c_blk = lin_c("#20252c")
        c_wht = lin_c("#f0ece2")
        alb = np.where(glyph[..., None] > 0.5, c_wht[None, None, :], c_blk[None, None, :])
        return {
            "albedo_lin": alb,
            "roughness": np.where(glyph > 0.5, 0.56, 0.40).astype(np.float32),
            "metallic": np.zeros((sh, W), np.float32),
            "height": np.where(glyph > 0.5, 0.68, 0.42).astype(np.float32),
            "ao": np.full((sh, W), 0.94, np.float32),
        }

    props.append(export_hero_prop_glb(
        "dwr_kimr_osteoderm_talon_buckler",
        m_sh,
        [
            {"custom_band_fn": _buckler_glyph_band},
            {"color": "#262b32", "roughness": 0.52, "metallic": 0.0},
            {"color": "#c42420", "roughness": 0.68, "metallic": 0.0},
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
    # Gold kashira pommel (`y = -0.280 .. -0.252`) + ivory-white diamond tsuka-ito hilt (`y = -0.252 .. +0.024`)
    m_st.add_lathe([(-0.280, 0.004, 0.006), (-0.274, 0.012, 0.018), (-0.252, 0.012, 0.018)], n_seg=14, mat_slot=0)
    m_st.add_lathe([(-0.252, 0.0115, 0.0175), (-0.110, 0.012, 0.018), (0.024, 0.0125, 0.0185)], n_seg=14, mat_slot=1)
    # Circular Imperial gold tsuba (`y = +0.024 .. +0.035, r = 0.042`) + gold habaki (`+0.035 .. +0.062`)
    m_st.add_lathe([(0.024, 0.013), (0.026, 0.042), (0.033, 0.042), (0.035, 0.014)], n_seg=24, mat_slot=0)
    m_st.add_box((0.0, 0.048, 0.002), (0.0058, 0.014, 0.016), mat_slot=0, bevel=0.002)
    # Slender ~0.90m curved nodachi blade (`y = +0.060 .. +0.960`, total `-0.28 .. +0.96 = 1.24 m`!, convex edge `+Z`)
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
        c_iv = lin_c("#eeece6")
        c_dk = lin_c("#20242c")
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
        # Subtle geometric slanted polish bands along the blade matching Image 4!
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
            {"color": "#e6b838", "roughness": 0.22, "metallic": 0.96},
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
        bands=[B("bottom", 0.0, 0.16, "ogm_brocade", "ogm_gold_lame", "ogm_crimson", 0.24)],
        panels=[PN(0.06, 0.94, "ogm_brocade", "ogm_crimson_deep", "ogm_crimson", 0.22)],
        fabric="cloth.brocade.damask",
    )
    p_gold_lame = P("ogm_gold_lame", 0.03, fabric="armor.lorica.lames")
    p_gold = P("ogm_gold_lame", 0.02, fabric="metal.gold")
    p_fur = P("ogm_tawny_fur", 0.10, fabric="fur.wolf")
    p_fur_pbr = {"fur": "plush", "roughness": 0.84, "metallic": 0.0}
    p_lthr = P("ogm_cuir_brown", 0.05, fabric="leather.cuir_bouilli")
    p_belt = P("ogm_belt_dark", 0.05, fabric="leather.polished")
    p_cord = P("ogm_cord_black", 0.05, fabric="cloth.silk")

    # --- 1. HEAD (`ogm_{s}_crimson_headband`): Spherical-clearance silk band + central gold sun-medallion & studs ---
    Q_hb, a_s, up_u, fwd, rgt, _, h_ab = build_outside_in_face_grid(
        0.70, 0.55, az_max=math.pi, rows=6, cols=40, clearance=0.0195, nose_ridge=0.0
    )
    hb_pt = pf.solidify_plate_grid(f"{px}_band", Q_hb[:, :-1], p_crimson, ref_origin=a_s + up_u * (0.62 * h_ab), thick=0.0032, rim_lip=0.0012, rigid_joint="Head", no_conform=True)
    hb_pt.paint = p_crimson
    brow_pt = a_s + up_u * (0.625 * h_ab) + fwd * (float(-Q_hb[2, 20, 1] + a_s[1]) + 0.004)
    med_sun = rosette(f"{px}_sun_med", brow_pt, fwd, rgt, 0.016, p_gold, n=14, thick=0.007, rigid_joint="Head")
    h_parts: List[Part] = [hb_pt, med_sun]
    for sgn_h, tag_h in ((-1.0, "R"), (1.0, "L")):
        for idx_st, az_st in enumerate((0.18, 0.34)):
            p_st = a_s + up_u * (0.625 * h_ab) + (fwd * math.cos(az_st) + rgt * (sgn_h * math.sin(az_st))) * 0.114
            h_parts.append(rosette(f"{px}_stud_{tag_h}_{idx_st}", p_st, fwd, rgt, 0.0075, p_gold, n=8, thick=0.005, rigid_joint="Head"))
        # Rear tied silk headband tails behind occiput
        occ = a_s + up_u * (0.58 * h_ab) - fwd * 0.118
        tail_pts = [
            occ + rgt * (sgn_h * 0.012),
            occ - fwd * 0.028 + rgt * (sgn_h * 0.032) - up_u * 0.045,
            occ - fwd * 0.038 + rgt * (sgn_h * 0.048) - up_u * 0.105,
        ]
        h_parts.append(ribbon_strip(f"{px}_tail_{tag_h}", tail_pts, [0.018, 0.022, 0.012], -fwd, p_crimson, rigid_joint="Head"))

    items.append(compile_hero_piece(cid, f"{px}_crimson_headband", "Crimson Silk Martial Headband & Gold Sun-Medallion", "head", h_parts, covers_hair=False, covers_face=False))

    # --- 2. TORSO (`ogm_{s}_crimson_fur_panoply`): Crimson fur-lined coat over 24k gold laminar cuirass & Left pauldron ---
    coat = torso_tube(f"{px}_coat", core.TOP - 0.012, core.WAIST - 0.054, ease=0.022, paint=p_crimson, n=52, rows=22)

    def _ogm_coat_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        # In torso_tube u=0.50 is anterior sternum midline! V-shaped coat opening reveals gold laminar cuirass!
        du = np.abs(u - 0.50)
        v_open = 0.14 * (1.0 - 0.58 * v)
        in_cuir = du < v_open
        in_fur_lapel = (du >= v_open) & (du < v_open + 0.036)
        hgt_l, is_cord, ao_l = shanwen_gold_lame_field(u, v, cols=22, rows=10)
        c_gld = lin_c("#ebb838")
        c_crd = lin_c("#211a18")
        c_crm = lin_c("#a61942")
        c_fur = lin_c("#bc8c54")
        damask = 0.90 + 0.18 * np.sin(u * 48.0) * np.cos(v * 36.0)
        lame_rgb = np.where(is_cord[..., None], c_crd[None, None, :], c_gld[None, None, :] * (0.82 + 0.28 * hgt_l[..., None]))
        alb = np.where(in_cuir[..., None], lame_rgb, np.where(in_fur_lapel[..., None], c_fur[None, None, :], c_crm[None, None, :] * damask[..., None]))
        rgh = np.where(in_cuir, np.where(is_cord, 0.72, 0.22), np.where(in_fur_lapel, 0.85, 0.42)).astype(np.float32)
        met = np.where(in_cuir & (~is_cord), 0.96, 0.06).astype(np.float32)
        hgt = np.where(in_cuir, hgt_l, np.where(in_fur_lapel, 0.78, 0.44 * damask)).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.where(in_cuir, ao_l, 0.94).astype(np.float32)}

    coat.custom_pbr_fn = _ogm_coat_pbr
    slvs = lib.tapered_sleeves(f"{px}_slv", p_crimson, end="wrist", ease=0.020, ease_end=0.0078)
    lib.pre_expand_trunk_for_sleeves(coat, slvs)

    # Solid 3D 24k gold laminar chest plackart bridging sternum + crimson studded pectoral header
    surf_c = lib.dense_surface_pts([coat])
    R_pl, C_pl = 8, 17
    Q_pl = np.zeros((R_pl, C_pl, 3), dtype=np.float64)
    angs_pl = np.linspace(math.pi - 0.26 * math.pi, math.pi + 0.26 * math.pi, C_pl)
    z_pl_hi, z_pl_lo = core.TOP - 0.048, core.WAIST + 0.025
    for ri in range(R_pl):
        vr = ri / float(R_pl - 1)
        pz = z_pl_hi * (1.0 - vr) + z_pl_lo * vr
        c2 = spine_at(pz)[:2]
        zm = np.abs(surf_c[:, 2] - pz) <= 0.022
        tv = surf_c[zm] if zm.any() else surf_c
        for cj, aj in enumerate(angs_pl):
            u_xy = np.array([math.sin(aj), math.cos(aj)])
            tv_d = tv[:, :2] - c2[None, :]
            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.24)
            rh = float(tv_r[sec].max()) if sec.any() else 0.145
            step = 0.0025 * ((ri * 1.7) % 1.0)
            Q_pl[ri, cj] = [c2[0] + u_xy[0] * (rh + 0.0075 + step), c2[1] + u_xy[1] * (rh + 0.0075 + step), pz]
    gold_plack = pf.solidify_plate_grid(f"{px}_gold_laminar_chest", Q_pl, p_gold_lame, ref_origin=spine_at(core.CHEST), thick=0.0040, rim_lip=0.0016, role="band", no_conform=True)

    # High crimson-gold collar + sculpted 3D plush tawny fur collar-shawl & diagonal fur lapels
    fur_collar = lib.proud_collar_shawl(f"{px}_fur_collar", 0.102, p_fur, [coat], drop=0.082, clearance=0.0115)
    fur_collar.pbr = dict(p_fur_pbr)

    # Asymmetric LEFT 3-tier gold laminar pauldron (`sides=(L,)`) + tawny fur fringe under lowest lame!
    l_pauld = pf.forged_pauldrons(f"{px}_left_gold_pauldron", p_gold_lame, trim_paint=p_crimson, sides=(L,), lames=4, haute_piece=True, ease=0.030, dr=0.0125)
    a_l, e_l = J("LeftArm"), J("LeftForeArm")
    fur_fringe_l = limb_tube(f"{px}_pauld_fur_L", None, None, 0.028, p_fur, n=22, rows=4, path=[a_l + (e_l - a_l) * 0.42, a_l + (e_l - a_l) * 0.58], bvh=core.BVH_A, role="sleeve", side="L")
    fur_fringe_l.pbr = dict(p_fur_pbr)

    # Brown leather diagonal cross-baldric + waist belt + tilted square gold buckle + companion chest-hilt!
    baldric = lib.proud_sash_baldric(f"{px}_cross_strap", p_lthr, [coat, gold_plack], width=0.048)
    belt = lib.proud_waist_belt(f"{px}_waist_belt", core.WAIST - 0.034, core.WAIST + 0.030, p_belt, [coat, gold_plack, baldric])
    fy_b = float(belt.P[:, :, 1].min())
    sq_bkl = rosette(f"{px}_gold_buckle", np.array([0.018, fy_b - 0.007, core.WAIST - 0.004]), np.array([0.0, -1.0, 0.0]), np.array([0.82, 0.0, 0.57]), 0.026, p_gold, n=4, thick=0.011)
    sq_bkl.role = "band"
    sq_bkl.no_conform = True

    comp_hilt = lib.capped_tube(
        f"{px}_companion_hilt",
        [np.array([0.055, fy_b - 0.024, core.CHEST - 0.035]), np.array([0.095, fy_b - 0.016, core.WAIST + 0.015])],
        0.016, 0.018, p_crimson, n=10, rigid_joint="Spine1",
    )
    comp_hilt.no_conform = True
    comp_pom = rosette(f"{px}_companion_pommel", np.array([0.052, fy_b - 0.026, core.CHEST - 0.030]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.020, p_gold, n=12, thick=0.014, rigid_joint="Spine1")
    comp_pom.no_conform = True

    t_parts = [coat] + slvs + [gold_plack, fur_collar] + l_pauld + [fur_fringe_l, baldric, belt, sq_bkl, comp_hilt, comp_pom]
    torso_ent = compile_hero_piece(cid, f"{px}_crimson_fur_panoply", "Crimson Fur-Lined Martial Coat & 24k Gold Laminar Panoply", "torso", t_parts)
    items.append(torso_ent)

    # --- 3. GLOVES (`ogm_{s}_gold_bracers`): Gold laminar vambraces over crimson silk & plush tawny fur cuffs ---
    glv_pts: List[Part] = []
    for side_nm in (L, R):
        ej, hj = J(side_nm + "ForeArm"), J(side_nm + "Hand")
        fur_top = limb_tube(f"{px}_cuff_fur_{side_nm[0]}", None, None, 0.024, p_fur, n=22, rows=4, path=[ej + (hj - ej) * 0.24, ej + (hj - ej) * 0.42], bvh=core.BVH_A, role="sleeve", side=side_nm[0])
        fur_top.pbr = dict(p_fur_pbr)
        vam = limb_tube(f"{px}_gold_vam_{side_nm[0]}", None, None, 0.0165, p_gold_lame, n=22, rows=7, ease_end=0.0135, path=[ej + (hj - ej) * 0.38, ej + (hj - ej) * 0.86], bvh=core.BVH_A, role="sleeve", side=side_nm[0])
        fur_w = limb_tube(f"{px}_wrist_fur_{side_nm[0]}", None, None, 0.0175, p_fur, n=20, rows=3, path=[ej + (hj - ej) * 0.83, ej + (hj - ej) * 0.93], bvh=core.BVH_A, role="sleeve", side=side_nm[0])
        fur_w.pbr = dict(p_fur_pbr)
        glv_pts.extend([fur_top, vam, fur_w])
    items.append(compile_hero_piece(cid, f"{px}_gold_bracers", "24k Gold Laminar Vambraces & Tawny Fur Wrist-Cuffs", "gloves", glv_pts))

    # --- 4. LEGS (`ogm_{s}_gold_tasset_skirts`, `legged=True`): Gold laminar skirts + twin pointed tassets + fur coat hem ---
    tr_pts = list(trousers(f"{px}_trousers", p_crimson, ease=0.014, ease_end=0.0078, bag=0.018, cuff=core.ANKLE + 0.032))
    lam_skirts = pf.forged_pteruges_skirt(
        f"{px}_gold_skirts", p_crimson, p_gold_lame, metal_trim_paint=p_gold, z_bot=core.KNEE - 0.08, n_straps=12, with_tassets=True, tasset_paint=p_gold_lame
    )
    sk_main = lam_skirts[-1]

    def _ogm_skirt_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        du = np.abs(u - 0.50)
        # Front parted fur-bordered coat edges revealing twin central pointed gold pendants & gold laminar thigh-panels!
        in_pendant = (du > 0.012) & (du < 0.075 - 0.045 * np.clip((v - 0.55) / 0.30, 0.0, 1.0)) & (v < 0.84)
        in_laminar = (du >= 0.075) & (du < 0.24)
        in_fur = (np.abs(du - 0.24) < 0.028) | (v > 0.90)
        hgt_l, is_cord, ao_l = shanwen_gold_lame_field(u, v, cols=26, rows=9)
        c_gld = lin_c("#e8b638")
        c_ant = lin_c("#b58524")
        c_crm = lin_c("#a61942")
        c_fur = lin_c("#bc8c54")
        c_crd = lin_c("#201918")
        lame_rgb = np.where(is_cord[..., None], c_crd[None, None, :], c_gld[None, None, :] * (0.82 + 0.28 * hgt_l[..., None]))
        alb = np.where(in_fur[..., None], c_fur[None, None, :], np.where(in_pendant[..., None], c_ant[None, None, :], np.where(in_laminar[..., None], lame_rgb, c_crm[None, None, :])))
        rgh = np.where(in_fur, 0.85, np.where(in_pendant | (in_laminar & (~is_cord)), 0.24, 0.44)).astype(np.float32)
        met = np.where(in_pendant | (in_laminar & (~is_cord)), 0.94, 0.04).astype(np.float32)
        hgt = np.where(in_fur, 0.80, np.where(in_laminar, hgt_l, 0.52)).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.where(in_laminar, ao_l, 0.94).astype(np.float32)}

    sk_main.custom_pbr_fn = _ogm_skirt_pbr
    items.append(compile_hero_piece(cid, f"{px}_gold_tasset_skirts", "Gold Laminar Thigh-Skirts, Pointed Tassets & Fur-Lined Coat Hem", "legs", tr_pts + lam_skirts, legged=True))

    # --- 5. FEET (`ogm_{s}_gold_greave_sandals`, `open_feet=True`): Fluted gold shin-greaves & fur-trimmed martial sandals ---
    ft_pts = list(sandal(f"{px}_sandal", p_belt, p_belt, guard=True, laces=2, greave=p_gold, strap_paint2=p_fur))
    for pt_s in ft_pts:
        if "_sole_" not in pt_s.name and "_greave_" not in pt_s.name:
            pt_s.role = "band"
    for side_nm in (L, R):
        foot_j, knee_j = J(side_nm + "Foot"), J(side_nm + "Leg")
        wrap_sh = limb_tube(f"{px}_crimson_shin_{side_nm[0]}", foot_j + (knee_j - foot_j) * 0.16, foot_j + (knee_j - foot_j) * 0.80, 0.0115, p_crimson, n=20, rows=7, role="shaft", side=side_nm[0])
        fur_top_s = limb_tube(f"{px}_greave_fur_{side_nm[0]}", foot_j + (knee_j - foot_j) * 0.78, foot_j + (knee_j - foot_j) * 0.88, 0.019, p_fur, n=20, rows=3, role="band", side=side_nm[0])
        fur_top_s.pbr = dict(p_fur_pbr)
        ft_pts.extend([wrap_sh, fur_top_s])
    items.append(compile_hero_piece(cid, f"{px}_gold_greave_sandals", "Fluted 24k Gold Shin-Greaves & Fur-Trimmed Martial Sandals", "feet", ft_pts, open_feet=True))

    # --- 6. BACK (`ogm_{s}_bow_quiver_pack`): Curved recurve bow (with crimson tassel) + black-fletched arrow quiver ---
    bk_pts = lib.build_quiver_or_case_back(f"{px}_quiver", torso_ent, p_lthr, p_belt, p_gold, fletch_paint=P("ogm_fletch_black", 0.05, fabric="plumage.feathers.raptor"), n_projectiles=5, tilt_x=-0.13)
    _, oc_bk = lib.dorsal_pack_pad(f"{px}_ref", torso_ent, p_lthr)
    # Sculpted recurve bow arcing cleanly outside dorsal quiver (`-X` right-side tip with hanging crimson silk tassel!)
    bow_arc = [
        oc_bk + np.array([0.14, 0.045, -0.26]),
        oc_bk + np.array([0.02, 0.052, -0.06]),
        oc_bk + np.array([-0.14, 0.050, 0.12]),
        oc_bk + np.array([-0.26, 0.036, 0.25]),
    ]
    bow_pt = lib.capped_tube(f"{px}_recurve_bow", bow_arc, 0.014, 0.011, p_belt, n=10, rigid_joint="Spine2")
    bow_pt.no_conform = True
    siyah_tip = bow_arc[-1]
    siyah_gold = lib.capped_tube(f"{px}_bow_siyah", [bow_arc[-2] * 0.25 + siyah_tip * 0.75, siyah_tip + np.array([-0.025, -0.01, 0.03])], 0.012, 0.007, p_gold, n=8, rigid_joint="Spine2")
    siyah_gold.no_conform = True
    tassel_bow = lib.capped_tube(f"{px}_bow_tassel", [siyah_tip + np.array([-0.02, -0.01, 0.02]), siyah_tip + np.array([-0.024, -0.01, -0.14])], 0.006, 0.018, p_crimson, n=10, rigid_joint="Spine2")
    tassel_bow.no_conform = True
    bk_pts.extend([bow_pt, siyah_gold, tassel_bow])
    items.append(compile_hero_piece(cid, f"{px}_bow_quiver_pack", "Recurve Bow with Crimson Tassel & Black-Fletched Quiver", "back", bk_pts))

    return items


# ===========================================================================================================
# 7. CHARACTER 2: JONA · LEADER OF THE BATTERED ISLE EXILES (`islanders.npc_jona_battered_isle_leader`)
# ===========================================================================================================

def build_jona_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "islanders"
    px = f"jon_{s}"
    items: List[Dict[str, Any]] = []

    p_sage = P("jon_sage_hemp", 0.08, panels=[PN(0.06, 0.94, "jon_weave", "jon_sage_dark", "jon_sage_hemp", 0.16)], fabric="cloth.ramie.stepped")
    p_linen = P("jon_white_linen", 0.07, fabric="cloth.linen.sea")
    p_beard = P("jon_beard_white", 0.08, fabric="fur.yak")
    p_bead = P("jon_walnut_bead", 0.04, fabric="leather.polished")
    p_iron = P("jon_slate_iron", 0.04, fabric="metal.iron")
    p_crimson = P("jon_sash_crimson", 0.06, fabric="cloth.cotton.coarse")
    p_gourd = P("jon_gourd_yellow", 0.03, fabric="ceramic.mask.porcelain")
    p_pants = P("jon_umber_pants", 0.08, fabric="cloth.cotton.coarse")
    p_cord = P("jon_cord_tan", 0.06, fabric="leather.buckskin")

    # --- 1. HEAD (`jon_{s}_ascetic_brows_beard`): Bald crown + white temple tufts, jutting white brows & pointed beard ---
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
        # Expressive long white ascetic eyebrows flaring outward & upward above eyes (`eyes/brow 100% open!`)
        b0 = _skin_pt(f_brow + 0.015, sgn * 0.12, 0.007)
        b1 = _skin_pt(f_brow + 0.035, sgn * 0.28, 0.012)
        b2 = _skin_pt(f_brow + 0.055, sgn * 0.44, 0.022)
        h_parts.append(lib.capped_tube(f"{px}_brow_{tag}", [b0, b1, b2], 0.0085, 0.0035, p_beard, n=8, rigid_joint="Head"))
        # Swept-back white temple & ear-side hair-tufts (leaving top dome 100% bald!)
        for k_t, f_t in enumerate((0.46, 0.36, 0.26)):
            t0 = _skin_pt(f_t, sgn * 0.56, 0.006)
            t1 = _skin_pt(f_t + 0.04, sgn * 0.74, 0.016)
            t2 = t1 - fwd * 0.034 + rgt * (sgn * 0.018) + up_u * (0.018 - 0.006 * k_t)
            h_parts.append(lib.capped_tube(f"{px}_tuft_{tag}_{k_t}", [t0, t1, t2], 0.013, 0.004, p_beard, n=8, rigid_joint="Head"))
        # Sweeping white handlebar mustache
        m0 = _skin_pt(f_nose - 0.08, sgn * 0.04, 0.010)
        m1 = _skin_pt(f_nose - 0.11, sgn * 0.22, 0.015)
        m2 = _skin_pt(f_nose - 0.18, sgn * 0.36, 0.020)
        h_parts.append(lib.capped_tube(f"{px}_stache_{tag}", [m0, m1, m2], 0.011, 0.0045, p_beard, n=8, rigid_joint="Head"))

    # Full pointed white ascetic master's beard (7 sculpted converging locks below mouth/jaw!)
    chin_apex = _skin_pt(-0.04, 0.0, 0.022) - up_u * 0.095 + fwd * 0.018
    for k_b, az_b in enumerate(np.linspace(-0.36, 0.36, 7)):
        u_mid = 1.0 - abs(az_b) / 0.42
        j0 = _skin_pt(0.06 + 0.08 * (1.0 - u_mid), az_b, 0.009)
        j1 = _skin_pt(-0.04, az_b * 0.72, 0.018) - up_u * (0.028 * u_mid)
        j2 = chin_apex + rgt * (az_b * 0.032) + up_u * (0.028 * (1.0 - u_mid))
        h_parts.append(lib.capped_tube(f"{px}_beard_{k_b}", [j0, j1, j2], 0.016, 0.0045, p_beard, n=8, rigid_joint="Head"))

    items.append(compile_hero_piece(cid, f"{px}_ascetic_brows_beard", "Ascetic Master's White Temple-Tufts, Long Brows & Pointed Beard", "head", h_parts, covers_hair=False, covers_face=False))

    # --- 2. TORSO (`jon_{s}_exile_mala_tunic`, `open_torso=True`!): Sleeveless sage tunic, 16 mala beads, pauldrons & gourds ---
    tunic = torso_tube(f"{px}_tunic", core.TOP - 0.014, core.WAIST - 0.054, ease=0.019, paint=p_sage, n=52, rows=20)
    # Trim upper lateral armscye of sleeveless tunic medial to shoulders so lean arms stay 100% bare!
    x_arm_lim = abs(float(J("LeftArm")[0])) - 0.022
    for r_i in range(tunic.P.shape[0]):
        z_r = float(tunic.P[r_i, :, 2].mean())
        if z_r > core.SHOULDER - 0.065:
            t_sh = min(1.0, (z_r - (core.SHOULDER - 0.065)) / 0.09)
            cap_x = x_arm_lim * (1.0 - 0.22 * t_sh) + 0.09 * (0.22 * t_sh)
            tunic.P[r_i, :, 0] = np.clip(tunic.P[r_i, :, 0], -cap_x, cap_x)

    scarf = lib.proud_collar_shawl(f"{px}_white_scarf", 0.098, p_linen, [tunic], drop=0.078, clearance=0.011)
    baldric = lib.proud_sash_baldric(f"{px}_gourd_strap", p_cord, [tunic], width=0.036)

    # 16 Distinct 3D Sculpted Walnut-Wood Prayer-Bead Spheres (`mala`) anchored directly onto `[tunic, scarf]`!
    mala_pts: List[Part] = []
    n_beads = 16
    for bi in range(n_beads):
        ang_m = (bi / float(n_beads)) * 2.0 * math.pi
        front_drop = max(0.0, -math.cos(ang_m)) ** 1.15
        pz_b = (core.TOP - 0.030) - 0.138 * front_drop
        rx_b = 0.092 + 0.024 * math.sin(math.pi * front_drop)
        tgt_b = np.array([math.sin(ang_m) * rx_b, math.cos(ang_m) * 0.145, pz_b], dtype=np.float64)
        p_surf, nrm_b = lib.anchor_on_part([tunic, scarf], tgt_b, sink=-0.010)
        p_surf[2] = min(float(p_surf[2]), float(core.TOP) - 0.026)
        bd = blob(f"{px}_mala_{bi}", p_surf, (0.032, 0.032, 0.032), p_bead, n=12, rows=7, rigid_joint="Spine2", role="band")
        bd.no_conform = True
        mala_pts.append(bd)

    # Dark slate-iron riveted 3-lame shoulder guards (`pauldrons`) + upper-arm leather tie-bands
    pauldrons = pf.forged_pauldrons(f"{px}_iron_pauldrons", p_iron, trim_paint=p_iron, lames=3, haute_piece=False, ease=0.024, dr=0.010)
    arm_ties: List[Part] = []
    for side_nm in (L, R):
        aj, ej = J(side_nm + "Arm"), J(side_nm + "ForeArm")
        arm_ties.append(limb_tube(f"{px}_bicep_tie_{side_nm[0]}", None, None, 0.0085, p_cord, n=18, rows=3, path=[aj + (ej - aj) * 0.42, aj + (ej - aj) * 0.50], bvh=core.BVH_A, role="sleeve", side=side_nm[0]))

    # Layered crimson & white knotted waist sashes + hanging front sash tails anchored onto `wht_sash`!
    red_sash = lib.proud_waist_belt(f"{px}_red_sash", core.WAIST - 0.036, core.WAIST + 0.034, p_crimson, [tunic, baldric])
    wht_sash = lib.proud_waist_belt(f"{px}_wht_sash", core.WAIST - 0.018, core.WAIST + 0.018, p_linen, [red_sash])
    p_tail_sash = P("jon_white_linen", 0.06, bands=[B("bottom", 0.0, 0.22, "jon_ikat", "jon_sash_crimson", "jon_white_linen", 0.85)], fabric="cloth.linen.sea")
    st1_top, _ = lib.anchor_on_part(wht_sash, [0.012, -0.18, core.WAIST + 0.005], sink=-0.004)
    sash_tail_1 = ribbon_strip(
        f"{px}_sash_tail_v",
        [st1_top, st1_top + np.array([0.006, -0.010, -0.100]), st1_top + np.array([0.012, -0.016, -0.205])],
        [0.038, 0.044, 0.048], [0.0, -1.0, 0.0], p_tail_sash, rigid_joint="Hips",
    )
    st2_top, _ = lib.anchor_on_part(wht_sash, [-0.014, -0.18, core.WAIST + 0.002], sink=-0.004)
    sash_tail_2 = ribbon_strip(
        f"{px}_sash_tail_r",
        [st2_top, st2_top + np.array([-0.062, -0.008, -0.038]), st2_top + np.array([-0.120, 0.004, -0.068])],
        [0.036, 0.042, 0.045], [0.0, -1.0, 0.0], p_tail_sash, rigid_joint="Hips",
    )

    # Twin tied yellow double-gourd (`calabash`) flasks anchored directly onto `red_sash` at Left Hip (`+X`)!
    gourd_pts: List[Part] = []
    for gi, (tgt_g, dz_drop) in enumerate((([0.18, -0.08, core.WAIST - 0.025], -0.042), ([0.19, 0.02, core.WAIST - 0.020], -0.036))):
        g_anc, g_nrm = lib.anchor_on_part(red_sash, tgt_g, sink=-0.012)
        gc = g_anc + np.array([0.0, 0.0, dz_drop], dtype=np.float64)
        g_hi = blob(f"{px}_gourd_hi_{gi}", g_anc - np.array([0.0, 0.0, 0.008]), (0.036, 0.036, 0.038), p_gourd, n=12, rows=6, rigid_joint="Hips", role="band")
        g_lo = blob(f"{px}_gourd_lo_{gi}", gc - np.array([0.0, 0.0, 0.014]), (0.052, 0.052, 0.054), p_gourd, n=14, rows=7, rigid_joint="Hips", role="band")
        g_tie = lib.capped_tube(f"{px}_gourd_tie_{gi}", [g_anc - np.array([0.0, 0.0, 0.018]), g_anc - np.array([0.0, 0.0, 0.032])], 0.021, 0.021, p_crimson, n=10, rigid_joint="Hips")
        for gp_i in (g_lo, g_hi, g_tie):
            gp_i.no_conform = True
        gourd_pts.extend([g_lo, g_hi, g_tie])

    t_parts = [tunic, scarf, baldric] + mala_pts + pauldrons + arm_ties + [red_sash, wht_sash, sash_tail_1, sash_tail_2] + gourd_pts
    torso_ent = compile_hero_piece(cid, f"{px}_exile_mala_tunic", "Sleeveless Sage Hemp Tunic, 16-Bead Mala, Iron Pauldrons & Twin Gourds", "torso", t_parts, open_torso=True)
    items.append(torso_ent)

    # --- 3. GLOVES (`jon_{s}_iron_wrap_bracers`): Slate-iron splint-plates lashed over white linen forearm wraps ---
    glv_pts: List[Part] = []
    for side_nm in (L, R):
        ej, hj = J(side_nm + "ForeArm"), J(side_nm + "Hand")
        wrap_f = limb_tube(f"{px}_linen_wrap_{side_nm[0]}", None, None, 0.0115, p_linen, n=20, rows=8, ease_end=0.0095, path=[ej + (hj - ej) * 0.22, ej + (hj - ej) * 0.88], bvh=core.BVH_A, role="sleeve", side=side_nm[0])
        # Derive dorsal slate-iron splint plate directly +5.5mm outside `wrap_f.P` outer columns so M & F fit with 0 float!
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
        glv_pts.extend([wrap_f, splint])
    items.append(compile_hero_piece(cid, f"{px}_iron_wrap_bracers", "Slate-Iron Forearm Splint-Plates & White Linen Wraps", "gloves", glv_pts))

    # --- 4. LEGS (`jon_{s}_exile_cropped_trousers`, `legged=True`): Loose umber-brown cropped martial trousers ---
    tr_pts = list(trousers(f"{px}_cropped_pants", p_pants, ease=0.018, ease_end=0.0095, bag=0.036, cuff=core.KNEE - 0.055))
    tunic_hem = pf.forged_pteruges_skirt(f"{px}_sage_hem", p_sage, p_iron, z_bot=core.CROTCH - 0.04, n_straps=8, with_tassets=False)
    for side_nm in (L, R):
        kj, fj = J(side_nm + "Leg"), J(side_nm + "Foot")
        p_tie = kj + (fj - kj) * 0.14
        tr_pts.append(limb_tube(f"{px}_knee_cord_{side_nm[0]}", p_tie, p_tie + np.array([0.0, 0.0, 0.022]), 0.012, p_pants, n=18, rows=3, role="band", side=side_nm[0]))
    items.append(compile_hero_piece(cid, f"{px}_exile_cropped_trousers", "Loose Bloused Umber-Brown Cropped Martial Trousers", "legs", tr_pts + tunic_hem, legged=True))

    # --- 5. FEET (`jon_{s}_white_shin_wraps`, `open_feet=True`!): Crisscrossed white cloth shin-puttees (bare feet!) ---
    ft_pts: List[Part] = []
    for side_nm in (L, R):
        fj, kj = J(side_nm + "Foot"), J(side_nm + "Leg")
        z_lo = fj + (kj - fj) * 0.16  # Safely above malleolus so bare ascetic feet & ankles remain 100% uncovered!
        z_hi = fj + (kj - fj) * 0.82
        puttee = limb_tube(f"{px}_puttee_{side_nm[0]}", z_lo, z_hi, 0.0095, p_linen, n=20, rows=9, role="band", side=side_nm[0])

        def _puttee_pbr(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            b1 = np.abs(((v * 6.0 + u * 1.2) % 1.0) - 0.5) * 2.0
            b2 = np.abs(((v * 6.0 - u * 1.2) % 1.0) - 0.5) * 2.0
            seam = np.minimum(b1, b2) < 0.12
            c_w = lin_c("#eae5d9")
            c_s = lin_c("#bfb8a8")
            alb = np.where(seam[..., None], c_s[None, None, :], c_w[None, None, :])
            return {"albedo_lin": alb, "roughness": np.full((sh_h, W), 0.78, np.float32), "metallic": np.zeros((sh_h, W), np.float32), "height": np.where(seam, 0.25, 0.68).astype(np.float32), "ao": np.where(seam, 0.68, 0.95).astype(np.float32)}

        puttee.custom_pbr_fn = _puttee_pbr
        ft_pts.append(puttee)
    items.append(compile_hero_piece(cid, f"{px}_white_shin_wraps", "Crisscrossed White Linen Shin-Puttees (Bare Ascetic Feet)", "feet", ft_pts, open_feet=True))

    # --- 6. BACK (`jon_{s}_fluttering_scarf_tails`): Twin draped white linen scarf tails flowing down upper back ---
    pad_sc, oc_sc = lib.dorsal_pack_pad(f"{px}_scarf_knot", torso_ent, p_linen, w_pad=0.10, h_pad=0.08, z_center=core.SHOULDER + 0.012, gap=0.005, thick=0.016)
    bk_pts_j: List[Part] = [pad_sc]
    for idx_t, (dx_end, dz_drop) in enumerate(((-0.055, -0.21), (0.062, -0.26))):
        s_pts = [
            oc_sc + np.array([dx_end * 0.18, 0.008, 0.008]),
            oc_sc + np.array([dx_end * 0.55, 0.022, dz_drop * 0.42]),
            oc_sc + np.array([dx_end * 0.85, 0.030, dz_drop * 0.76]),
            oc_sc + np.array([dx_end, 0.034, dz_drop]),
        ]
        bk_pts_j.append(ribbon_strip(f"{px}_scarf_tail_{idx_t}", s_pts, [0.034, 0.046, 0.050, 0.036], [0.0, 1.0, 0.0], p_linen, rigid_joint="Spine2", role="drape", thick=0.0040))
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

    # --- 1. HEAD (`dwr_{s}_raptor_beak_crest`): Mammoth-ivory raptor-beak mask, dread-wraps, red band & 3-prong Roc crest ---
    Q_mk, a_s, up_u, fwd, rgt, _, h_ab = build_outside_in_face_grid(
        0.64, -0.06, az_max=0.45 * math.pi, rows=14, cols=25, clearance=0.019, nose_ridge=0.006
    )
    mask_pt = pf.solidify_plate_grid(f"{px}_cheek_mask", Q_mk, p_osteo, ref_origin=a_s + up_u * (0.35 * h_ab), thick=0.0042, rim_lip=0.0016, rigid_joint="Head", no_conform=True)
    mask_pt.paint = p_osteo

    # Skull cap + 14 thick roped white felted canyon-wool dread-wraps draping to the shoulders!
    skull_cap = pf.forged_skull_bowl(f"{px}_dread_crown", p_dread, f_brow=0.62, f_low=-0.08, ease=0.020, rows=12, n=36, medial_comb=0.001)
    skull_cap.paint = p_dread
    h_parts: List[Part] = [skull_cap, mask_pt]

    for k_d, az_d in enumerate(np.linspace(-0.88 * math.pi, 0.88 * math.pi, 14)):
        if abs(az_d) < 0.30 * math.pi:
            continue  # Keep face & beak 100% clear in front!
        d_xy = fwd * math.cos(az_d) + rgt * math.sin(az_d)
        p0_d = a_s + up_u * (0.60 * h_ab) + d_xy * 0.112
        p1_d = a_s + up_u * (0.20 * h_ab) + d_xy * 0.124
        p2_d = a_s - up_u * (0.26 * h_ab) + d_xy * 0.136 + fwd * (0.025 if abs(az_d) < 0.55 * math.pi else -0.015)
        h_parts.append(lib.capped_tube(f"{px}_dread_{k_d}", [p0_d, p1_d, p2_d], 0.017, 0.013, p_dread, n=8, rigid_joint="Head"))

    # Obsidian eye-rings (`±0.034 m`) + Fierce hooked golden mammoth-ivory Raptor-Beak!
    for sgn_e, tag_e in ((-1.0, "R"), (1.0, "L")):
        eye_p = a_s + up_u * (0.45 * h_ab) + fwd * 0.118 + rgt * (sgn_e * 0.035)
        h_parts.append(rosette(f"{px}_obs_eye_{tag_e}", eye_p, fwd, rgt, 0.017, p_obs, n=12, thick=0.008, rigid_joint="Head"))

    beak_root = a_s + up_u * (0.34 * h_ab) + fwd * 0.116
    beak_pts = [
        beak_root,
        beak_root + fwd * 0.048 - up_u * 0.006,
        beak_root + fwd * 0.092 - up_u * 0.026,
        beak_root + fwd * 0.112 - up_u * 0.055,
    ]
    h_parts.append(lib.capped_tube(f"{px}_raptor_beak", beak_pts, 0.030, 0.0035, p_ivory, n=10, rigid_joint="Head"))
    jaw_pts = [beak_root - up_u * 0.026, beak_root + fwd * 0.064 - up_u * 0.038]
    h_parts.append(lib.capped_tube(f"{px}_beak_mandible", jaw_pts, 0.020, 0.006, p_ivory, n=8, rigid_joint="Head"))

    # Cochineal-red woven headband + right-side knot & trailing crimson ribbons!
    Q_rb, _, _, _, _, _, _ = build_outside_in_face_grid(0.73, 0.58, az_max=math.pi, rows=5, cols=38, clearance=0.027, nose_ridge=0.0)
    rb_pt = pf.solidify_plate_grid(f"{px}_red_headband", Q_rb[:, :-1], p_red, ref_origin=a_s + up_u * (0.65 * h_ab), thick=0.0036, rim_lip=0.0014, rigid_joint="Head", no_conform=True)
    rb_pt.paint = p_red
    h_parts.append(rb_pt)
    for k_r, dz_r in enumerate((0.02, -0.04)):
        rib_p = [
            a_s + up_u * (0.64 * h_ab) - rgt * 0.118,
            a_s + up_u * ((0.60 + dz_r) * h_ab) - rgt * 0.215 - fwd * 0.035,
            a_s + up_u * ((0.46 + dz_r) * h_ab) - rgt * 0.305 - fwd * 0.065,
        ]
        h_parts.append(ribbon_strip(f"{px}_head_rib_{k_r}", rib_p, [0.020, 0.026, 0.014], fwd, p_red, rigid_joint="Head"))

    # Tall carved golden mammoth-ivory 3-Pronged Roc-Trident Crest above forehead!
    crest_base = a_s + up_u * (0.76 * h_ab) + fwd * 0.088
    crest_mid = crest_base + up_u * 0.095 + fwd * 0.028
    h_parts.append(lib.capped_tube(f"{px}_crest_socket", [crest_base, crest_base + up_u * 0.062 + fwd * 0.018], 0.030, 0.016, p_ivory, n=12, rigid_joint="Head"))
    h_parts.append(lib.capped_tube(f"{px}_crest_tine_mid", [crest_mid - up_u * 0.03, crest_mid + up_u * 0.125 + fwd * 0.024], 0.009, 0.0025, p_ivory, n=8, rigid_joint="Head"))
    for sgn_t, tag_t in ((-1.0, "R"), (1.0, "L")):
        tine_p = [
            crest_mid,
            crest_mid + rgt * (sgn_t * 0.034) + up_u * 0.038 + fwd * 0.008,
            crest_mid + rgt * (sgn_t * 0.038) + up_u * 0.105 + fwd * 0.020,
        ]
        h_parts.append(lib.capped_tube(f"{px}_crest_tine_{tag_t}", tine_p, 0.0075, 0.0022, p_ivory, n=8, rigid_joint="Head"))

    items.append(compile_hero_piece(cid, f"{px}_raptor_beak_crest", "Carved Mammoth-Ivory Raptor-Beak Mask, Dread-Wraps & Roc-Trident Crest", "head", h_parts, covers_hair=True, covers_face=True))

    # --- 2. TORSO (`dwr_{s}_osteoderm_pictograph_harness`, `open_torso=True`!): Black osteoderm glyph cuirass & red X-ropes ---
    waist_cord = lib.proud_waist_belt(f"{px}_waist_sinew", core.WAIST - 0.034, core.WAIST + 0.028, p_red, host_parts=None)
    bare_t = lib.bare_trunk_surface_pts()

    def _glyph_plate_pbr_fn(variant_idx: int) -> Callable[[int, int], Dict[str, Any]]:
        def _fn(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            # Solidified plate outer face occupies u in [0.0, 0.50] (`u = 0.25` is center!)
            u_face = np.clip(u * 2.0, 0.0, 1.0)
            glyph = (u < 0.50) & (kimr_pictograph_mask(u_face, v, variant=variant_idx) > 0.5)
            seam = np.abs(v - 0.48) < 0.025
            c_blk = lin_c("#20252c")
            c_wht = lin_c("#f0ece2")
            alb = np.where(glyph[..., None], c_wht[None, None, :], c_blk[None, None, :])
            return {
                "albedo_lin": alb,
                "roughness": np.where(glyph, 0.58, 0.42).astype(np.float32),
                "metallic": np.zeros((sh_h, W), np.float32),
                "height": np.where(seam, 0.20, np.where(glyph, 0.72, 0.48)).astype(np.float32),
                "ao": np.where(seam, 0.65, 0.94).astype(np.float32),
            }
        return _fn

    # Heavy rectangular black Doedicurus osteoderm pectoral plaque (`solidify_plate_grid`, bridges sternum cleanly!)
    R_pec, C_pec = 10, 17
    Q_pec = np.zeros((R_pec, C_pec, 3), dtype=np.float64)
    z_pec_hi, z_pec_lo = core.TOP - 0.038, core.WAIST + 0.018
    for ri in range(R_pec):
        vr = ri / float(R_pec - 1)
        pz = z_pec_hi * (1.0 - vr) + z_pec_lo * vr
        zm = (np.abs(bare_t[:, 2] - pz) <= 0.024) & (bare_t[:, 1] < 0.0) & (np.abs(bare_t[:, 0]) <= 0.125)
        y_ant = float(np.percentile(bare_t[zm, 1], 10)) if zm.any() else -0.132
        for cj, xf in enumerate(np.linspace(-0.106, 0.106, C_pec)):
            curve_y = 0.022 * ((xf / 0.106) ** 2)
            Q_pec[ri, cj] = [xf, y_ant - 0.011 + curve_y, pz]
    pec_plaque = pf.solidify_plate_grid(f"{px}_pec_osteoderm", Q_pec, p_osteo, ref_origin=spine_at(core.CHEST), thick=0.0055, rim_lip=0.0022, role="band", no_conform=True)
    pec_plaque.paint = p_osteo
    pec_plaque.custom_pbr_fn = _glyph_plate_pbr_fn(0)

    # Matching dorsal osteoderm back-plaque
    Q_dbk = np.zeros((8, 13, 3), dtype=np.float64)
    for ri in range(8):
        vr = ri / 7.0
        pz = (core.TOP - 0.045) * (1.0 - vr) + (core.WAIST + 0.030) * vr
        zm = (np.abs(bare_t[:, 2] - pz) <= 0.024) & (bare_t[:, 1] > 0.0) & (np.abs(bare_t[:, 0]) <= 0.115)
        y_pos = float(np.percentile(bare_t[zm, 1], 90)) if zm.any() else 0.112
        for cj, xf in enumerate(np.linspace(0.102, -0.102, 13)):
            Q_dbk[ri, cj] = [xf, y_pos + 0.011 - 0.016 * ((xf / 0.102) ** 2), pz]
    back_plaque = pf.solidify_plate_grid(f"{px}_back_osteoderm", Q_dbk, p_osteo, ref_origin=spine_at(core.CHEST), thick=0.0050, rim_lip=0.0020, role="band", no_conform=True)
    back_plaque.paint = p_osteo
    back_plaque.custom_pbr_fn = _glyph_plate_pbr_fn(0)

    # Thick sculpted 3D cochineal-red twisted sinew X-ropes welded onto front of black pectoral plaque!
    x_ropes: List[Part] = []
    for sgn_x, tag_x, c_hi, c_lo in ((-1.0, "A", C_pec - 1, 0), (1.0, "B", 0, C_pec - 1)):
        xr_pts = [
            Q_pec[0, c_hi] + np.array([0.0, -0.005, 0.0]),
            Q_pec[R_pec // 2, C_pec // 2] + np.array([0.0, -0.007, 0.0]),
            Q_pec[-1, c_lo] + np.array([0.0, -0.005, 0.0]),
        ]
        xr = lib.capped_tube(f"{px}_xrope_{tag_x}", xr_pts, 0.0115, 0.0115, p_red, n=10, rigid_joint="Spine2")
        xr.no_conform = True
        x_ropes.append(xr)

    # Curved black Doedicurus shoulder-plaques with white Kimr glyphs + saffron glyph shoulder-streamers!
    pauldrons = pf.forged_pauldrons(f"{px}_sh_osteoderm", p_osteo, trim_paint=p_osteo, lames=2, haute_piece=False, ease=0.026, dr=0.012)
    for pd_i in pauldrons:
        pd_i.paint = p_osteo
        pd_i.custom_pbr_fn = _glyph_plate_pbr_fn(2)

    streamers: List[Part] = []
    p_saf_glyph = P("dwr_saffron_wool", 0.05, bands=[B("bottom", 0.0, 0.95, "dwr_kilt", "dwr_cochineal_red", "dwr_saffron_wool", 0.55)], fabric="cloth.wool")
    for sgn_s, tag_s in ((-1.0, "R"), (1.0, "L")):
        st_anc, _ = lib.anchor_on_part(pauldrons, [sgn_s * 0.125, -0.085, core.SHOULDER + 0.015], sink=-0.003)
        st_f = [
            st_anc,
            st_anc + np.array([sgn_s * 0.008, -0.055, -0.055]),
            st_anc + np.array([sgn_s * 0.014, -0.068, -0.145]),
        ]
        streamers.append(ribbon_strip(f"{px}_saf_streamer_{tag_s}", st_f, [0.038, 0.044, 0.044], [0.0, -1.0, 0.0], p_saf_glyph, rigid_joint="Spine2"))

    t_parts = [waist_cord, pec_plaque, back_plaque] + x_ropes + pauldrons + streamers
    torso_ent = compile_hero_piece(cid, f"{px}_osteoderm_pictograph_harness", "Doedicurus Osteoderm Kimr Pictograph Harness & Sinew X-Ropes", "torso", t_parts, open_torso=True)
    items.append(torso_ent)

    # --- 3. GLOVES (`dwr_{s}_crimson_sinew_wraps`): Cochineal-red braided sinew coils on biceps & wrists ---
    glv_pts: List[Part] = []
    for side_nm in (L, R):
        aj, ej, hj = J(side_nm + "Arm"), J(side_nm + "ForeArm"), J(side_nm + "Hand")
        bicep_w = limb_tube(f"{px}_bicep_sinew_{side_nm[0]}", None, None, 0.0095, p_red, n=20, rows=5, path=[aj + (ej - aj) * 0.36, aj + (ej - aj) * 0.58], bvh=core.BVH_A, role="sleeve", side=side_nm[0])
        wrist_w = limb_tube(f"{px}_wrist_sinew_{side_nm[0]}", None, None, 0.0095, p_red, n=18, rows=6, path=[ej + (hj - ej) * 0.58, ej + (hj - ej) * 0.90], bvh=core.BVH_A, role="sleeve", side=side_nm[0])
        glv_pts.extend([bicep_w, wrist_w])
    items.append(compile_hero_piece(cid, f"{px}_crimson_sinew_wraps", "Cochineal-Red Braided Sinew Bicep & Wrist Coils", "gloves", glv_pts))

    # --- 4. LEGS (`dwr_{s}_osteoderm_tasset_kilt`, `legged=True`): 3 black glyph osteoderm tassets + saffron apron + breeches ---
    breeches = list(trousers(f"{px}_breeches", p_hide, ease=0.015, ease_end=0.0090, bag=0.018, cuff=core.KNEE - 0.035))
    # Saffron-ochre crimson-bordered front loin-panel anchored onto `breeches` front waist!
    wa_f_anc, _ = lib.anchor_on_part(breeches, [0.0, -0.16, core.WAIST - 0.025], sink=-0.005)
    y_wa_f = float(wa_f_anc[1])
    saf_loin = ribbon_strip(
        f"{px}_saffron_loin",
        [[0.0, y_wa_f, float(wa_f_anc[2])], [0.0, y_wa_f - 0.008, core.CROTCH - 0.05], [0.0, y_wa_f - 0.012, core.KNEE - 0.11]],
        [0.19, 0.21, 0.22], [0.0, -1.0, 0.0], p_saf_glyph, rigid_joint="Hips", thick=0.005,
    )
    # Central black osteoderm front apron plaque + 5 hanging crimson knotted cord tassels welded to its lower edge!
    Q_f_tas = np.zeros((8, 13, 3), dtype=np.float64)
    for ri in range(8):
        vr = ri / 7.0
        pz = float(wa_f_anc[2]) * (1.0 - vr) + (core.KNEE + 0.045) * vr
        for cj, xf in enumerate(np.linspace(-0.088, 0.088, 13)):
            Q_f_tas[ri, cj] = [xf, y_wa_f - 0.008 + 0.012 * ((xf / 0.088) ** 2), pz]
    front_tas = pf.solidify_plate_grid(f"{px}_front_osteoderm", Q_f_tas, p_osteo, ref_origin=spine_at(core.CROTCH), thick=0.0050, rim_lip=0.0020, rigid_joint="Hips", role="band", no_conform=True)
    front_tas.paint = p_osteo
    front_tas.custom_pbr_fn = _glyph_plate_pbr_fn(0)

    tassels_f: List[Part] = []
    for kt, col_t in enumerate((2, 4, 6, 8, 10)):
        tp0 = Q_f_tas[-1, col_t] + np.array([0.0, 0.0, 0.006], dtype=np.float64)
        tp1 = tp0 + np.array([0.0, -0.004, -0.095], dtype=np.float64)
        ts_pt = lib.capped_tube(f"{px}_front_tassel_{kt}", [tp0, tp1], 0.0085, 0.0065, p_red, n=8, rigid_joint="Hips")
        ts_pt.no_conform = True
        tassels_f.append(ts_pt)

    # Left & Right hip/thigh black osteoderm glyph plaques (`UpLeg`-weighted)
    hip_tas_list = pf.forged_tassets(f"{px}_hip_osteoderm", p_osteo, trim_paint=p_osteo, lames=3, ease=0.032)
    for ht_p in hip_tas_list:
        ht_p.paint = p_osteo
        ht_p.custom_pbr_fn = _glyph_plate_pbr_fn(2)

    legs_ent = compile_hero_piece(cid, f"{px}_osteoderm_tasset_kilt", "Black Doedicurus Glyph Tassets, Saffron Loin-Panel & Charcoal Breeches", "legs", breeches + [saf_loin, front_tas] + tassels_f + hip_tas_list, legged=True)
    items.append(legs_ent)

    # --- 5. FEET (`dwr_{s}_crimson_ankle_cords`, `open_feet=True`): Cochineal-red braided ankle cords (bare feet!) ---
    ft_pts: List[Part] = []
    for side_nm in (L, R):
        fj, kj = J(side_nm + "Foot"), J(side_nm + "Leg")
        ank_c = limb_tube(f"{px}_ankle_sinew_{side_nm[0]}", fj + (kj - fj) * 0.14, fj + (kj - fj) * 0.28, 0.0095, p_red, n=20, rows=5, role="band", side=side_nm[0])
        ft_pts.append(ank_c)
    items.append(compile_hero_piece(cid, f"{px}_crimson_ankle_cords", "Cochineal-Red Braided Sinew Ankle-Cords (Bare Canyon Feet)", "feet", ft_pts, open_feet=True))

    # --- 6. BACK (`dwr_{s}_saffron_glyph_cape`): Full-length saffron canyon-wool cloak with crimson Kimr frieze ---
    cape_pts = lib.dorsal_cloth_cape(f"{px}_saffron_cape", torso_ent, p_saffron, z_hem=core.ANKLE + 0.08)
    conform_cape_behind_garments(cape_pts[0], [torso_ent, legs_ent], margin=0.025)

    def _saffron_cape_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        c_saf = lin_c("#ebb228")
        c_red = lin_c("#c42420")
        in_frieze = v >= 0.78
        fv = np.clip((v - 0.78) / 0.22, 0.0, 1.0)
        glyph = in_frieze & (kimr_pictograph_mask(u, fv, variant=1) > 0.5)
        side_border = (u < 0.024) | (u > 0.976)
        is_red = glyph | side_border
        weave = 0.93 + 0.12 * np.sin(u * 120.0) * np.cos(v * 120.0)
        alb = np.where(is_red[..., None], c_red[None, None, :], c_saf[None, None, :] * weave[..., None])
        return {
            "albedo_lin": alb,
            "roughness": np.full((sh_h, W), 0.82, np.float32),
            "metallic": np.zeros((sh_h, W), np.float32),
            "height": np.where(is_red, 0.68, 0.45 * weave).astype(np.float32),
            "ao": np.full((sh_h, W), 0.95, np.float32),
        }

    cape_pts[0].custom_pbr_fn = _saffron_cape_pbr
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
    p_gold_silk = P("stf_heir_gold", 0.04, fabric="cloth.silk")
    p_amber = P("stf_amber_kosode", 0.05, fabric="cloth.silk.slub")
    p_bronze_wrap = P("stf_bronze_wrap", 0.05, bands=[B("bottom", 0.1, 0.9, "stf_maze", "stf_heir_gold", "stf_bronze_wrap", 0.40)], fabric="cloth.silk.golden_cable")
    p_olive = P("stf_olive_kote", 0.06, fabric="cloth.weave.twill")
    p_obs_void = P("stf_obsidian_void", 0.02, fabric="armor.lamellar.urushi")
    p_cream = P("stf_cream_apron", 0.05, fabric="cloth.linen.sea")
    p_hakama = P("stf_hakama_slate", 0.06, fabric="cloth.quilted.channel")
    p_tabi = P("stf_tabi_white", 0.04, fabric="cloth.cotton.muslin")
    p_straw = P("stf_zori_straw", 0.06, fabric="straw.plaited")

    # --- 1. HEAD (`stf_{s}_silver_bob_corruption`, `covers_hair=True, covers_face=False`): Sleek silver bob + bronze-gold locks + jaw corruption ---
    a, b, up, bk, left, _, f_eyes, f_brow, f_crown, _ = head_landmarks_exact()
    a_s = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    b_s = np.array([0.0, float(b[1]), float(b[2])], dtype=np.float64)
    h_ab = float(np.linalg.norm(b_s - a_s))
    up_u = (b_s - a_s) / max(h_ab, 1e-6)
    fwd = np.array([0.0, -1.0, 0.0], dtype=np.float64)
    rgt = np.array([1.0, 0.0, 0.0], dtype=np.float64)

    # Sleek chin-length silver bob canopy enveloping crown, sides, and back while leaving face (`az in [-0.32pi..+0.32pi]` below brow) 100% open!
    R_bob, C_bob = 13, 33
    angs_bob = np.linspace(-0.68 * math.pi, 0.68 * math.pi, C_bob)  # Centered on BACK (`-fwd`) sweeping forward to temples!
    Q_bob = np.zeros((R_bob, C_bob, 3), dtype=np.float64)
    c_cr = a_s + up_u * (0.58 * h_ab)
    for ri in range(R_bob):
        vf = ri / float(R_bob - 1)
        for cj, az_b in enumerate(angs_bob):
            # az_b = 0 is straight back (`-fwd`), ±0.68*pi reaches front temples!
            d_b = -fwd * math.cos(az_b) + rgt * math.sin(az_b)
            if vf < 0.45:
                # Spherical upper cranium hair dome (`0 -> pi/2` from crown zenith)
                pol = (vf / 0.45) * (0.50 * math.pi)
                Q_bob[ri, cj] = c_cr + up_u * (math.cos(pol) * 0.118) + d_b * (math.sin(pol) * 0.116)
            else:
                # Sleek chin-length flared bob curtain (`vf = 0.45..1.00`)
                drop_t = (vf - 0.45) / 0.55
                flare = 0.114 + 0.018 * (drop_t ** 1.1)
                Q_bob[ri, cj] = c_cr - up_u * (drop_t * 0.145) + d_b * flare

    bob_pt = pf.solidify_plate_grid(f"{px}_silver_bob", Q_bob, p_silver_hair, ref_origin=c_cr, thick=0.0065, rim_lip=0.0022, rigid_joint="Head", no_conform=True)
    bob_pt.paint = p_silver_hair

    def _bob_hair_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        strands = 0.5 + 0.5 * np.sin(u * 190.0 + 0.3 * np.sin(v * 14.0))
        c_hi = lin_c("#c4cbd6")
        c_lo = lin_c("#8c95a3")
        alb = c_lo[None, None, :] * (1.0 - strands[..., None] * 0.65) + c_hi[None, None, :] * (strands[..., None] * 0.65)
        return {"albedo_lin": alb, "roughness": np.full((sh_h, W), 0.38, np.float32), "metallic": np.full((sh_h, W), 0.08, np.float32), "height": (0.35 + 0.45 * strands).astype(np.float32), "ao": np.full((sh_h, W), 0.94, np.float32)}

    bob_pt.custom_pbr_fn = _bob_hair_pbr
    h_parts: List[Part] = [bob_pt]

    # Sleek center-parted temple curtains + two front side-locks bound in burnished bronze & Imperial gold cord-wraps (0% red!)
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
        lk_bot = a_s - up_u * (0.26 * h_ab) + rgt * (sgn_l * 0.074) + fwd * 0.060
        sl_pt = lib.capped_tube(f"{px}_sidelock_{tag_l}", [lk_top, lk_mid], 0.0155, 0.014, p_silver_hair, n=10, rigid_joint="Head")
        sl_pt.custom_pbr_fn = _bob_hair_pbr
        h_parts.append(sl_pt)
        h_parts.append(lib.capped_tube(f"{px}_lock_wrap_{tag_l}", [lk_mid + up_u * 0.01, lk_bot], 0.0155, 0.0135, p_bronze_wrap, n=10, rigid_joint="Head"))

    # Jagged black crystalline Ancient's-Valley obsidian corruption creeping up Left neck/jaw (`+X` = Left)!
    for kc, (dx_c, dy_c, dz_c) in enumerate(((0.054, -0.055, -0.14), (0.064, -0.042, -0.06), (0.058, -0.068, -0.02))):
        p_c0 = a_s + np.array([dx_c, dy_c, dz_c * h_ab])
        p_c1 = p_c0 + np.array([0.008, -0.008, 0.048])
        h_parts.append(lib.capped_tube(f"{px}_jaw_corrupt_{kc}", [p_c0, p_c1], 0.011, 0.0025, p_obs_void, n=6, rigid_joint="Head"))

    items.append(compile_hero_piece(cid, f"{px}_silver_bob_corruption", "True-Heir Silver Bob, Bronze-Gold Wrapped Locks & Valley Jaw Corruption", "head", h_parts, covers_hair=True, covers_face=False))

    # --- 2. TORSO (`stf_{s}_true_heir_haori_kozane`): Teal-gold haori over amber kosode, black/gold kozane plackart, gold obi & left corruption ---
    haori = torso_tube(f"{px}_haori", core.TOP - 0.012, core.WAIST - 0.054, ease=0.022, paint=p_teal, n=52, rows=22)

    def _stf_haori_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        du = np.abs(u - 0.50)
        v_open = 0.13 * (1.0 - 0.35 * v)
        in_kosode = du < v_open
        in_gold_lapel = (du >= v_open) & (du < v_open + 0.040)
        in_gold_hem = v > 0.90
        c_tl = lin_c("#162830")
        c_gd = lin_c("#dfb136")
        c_am = lin_c("#c98e2c")
        twill = 0.92 + 0.14 * np.sin((u + v) * 140.0)
        alb = np.where((in_gold_lapel | in_gold_hem)[..., None], c_gd[None, None, :], np.where(in_kosode[..., None], c_am[None, None, :], c_tl[None, None, :] * twill[..., None]))
        rgh = np.where(in_gold_lapel | in_gold_hem, 0.36, np.where(in_kosode, 0.48, 0.72)).astype(np.float32)
        met = np.where(in_gold_lapel | in_gold_hem, 0.32, 0.0).astype(np.float32)
        hgt = np.where(in_gold_lapel | in_gold_hem, 0.68, 0.45 * twill).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.94, np.float32)}

    haori.custom_pbr_fn = _stf_haori_pbr

    # Billowed short haori sleeves (`L` & `R` to elbow) + fitted dark-olive Right undersleeve + Left obsidian corruption arm!
    slvs: List[Part] = []
    for side_nm in (L, R):
        aj, ej, hj = J(side_nm + "Arm"), J(side_nm + "ForeArm"), J(side_nm + "Hand")
        h_slv = limb_tube(f"{px}_haori_slv_{side_nm[0]}", None, None, 0.032, p_teal, n=24, rows=9, ease_end=0.026, start_back=0.052, path=[aj, aj + (ej - aj) * 0.95], bvh=core.BVH_A, rmax=0.145, role="sleeve", side=side_nm[0])
        for ri in range(2, 7):
            c_r = h_slv.P[ri].mean(axis=0)
            h_slv.P[ri] = c_r[None, :] + (h_slv.P[ri] - c_r[None, :]) * (1.0 + 0.15 * math.sin(math.pi * (ri - 1) / 6.0))
        slvs.append(h_slv)
        if side_nm == R:
            slvs.append(limb_tube(f"{px}_olive_slv_R", None, None, 0.0135, p_olive, n=22, rows=10, ease_end=0.0076, start_back=0.045, path=[aj + (ej - aj) * 0.55, ej, ej + (hj - ej) * 0.85], bvh=core.BVH_A, rmax=0.115, role="sleeve", side="R"))
        else:
            slvs.append(limb_tube(f"{px}_corrupt_slv_L", None, None, 0.0145, p_obs_void, n=22, rows=10, ease_end=0.0085, start_back=0.045, path=[aj + (ej - aj) * 0.55, ej, ej + (hj - ej) * 0.50], bvh=core.BVH_A, rmax=0.115, role="sleeve", side="L"))

    lib.pre_expand_trunk_for_sleeves(haori, slvs)

    # Black-and-Gold Kozane Chest Plackart with Golden Crescent-Ring Emblem + Bronze Shoulder Straps!
    def _kozane_crescent_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        u_f = np.clip(u * 2.0, 0.0, 1.0)
        hgt_k, is_lace, ao_k = shanwen_gold_lame_field(u_f, v, cols=12, rows=6)
        r_ring = np.hypot((u_f - 0.50) / 0.34, (v - 0.72) / 0.44)
        crescent = (u < 0.50) & (r_ring > 0.62) & (r_ring < 0.88) & (v < 0.88)
        gold_lace = (u < 0.50) & is_lace
        c_obs = lin_c("#0e1016")
        c_gld = lin_c("#ecc042")
        c_brz = lin_c("#a87a2c")
        alb = np.where(crescent[..., None], c_gld[None, None, :], np.where(gold_lace[..., None], c_brz[None, None, :], c_obs[None, None, :]))
        rgh = np.where(crescent, 0.20, np.where(gold_lace, 0.42, 0.18)).astype(np.float32)
        met = np.where(crescent, 0.96, np.where(gold_lace, 0.45, 0.04)).astype(np.float32)
        return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": np.where(crescent, 0.82, hgt_k).astype(np.float32), "ao": ao_k}

    surf_h = lib.dense_surface_pts([haori])
    R_kp, C_kp = 7, 15
    Q_kp = np.zeros((R_kp, C_kp, 3), dtype=np.float64)
    z_kp_hi, z_kp_lo = core.CHEST + 0.048, core.WAIST + 0.042
    for ri in range(R_kp):
        vr = ri / float(R_kp - 1)
        pz = z_kp_hi * (1.0 - vr) + z_kp_lo * vr
        c2 = spine_at(pz)[:2]
        zm = np.abs(surf_h[:, 2] - pz) <= 0.022
        tv = surf_h[zm] if zm.any() else surf_h
        for cj, aj in enumerate(np.linspace(math.pi - 0.22 * math.pi, math.pi + 0.22 * math.pi, C_kp)):
            u_xy = np.array([math.sin(aj), math.cos(aj)])
            tv_d = tv[:, :2] - c2[None, :]
            tv_r = np.hypot(tv_d[:, 0], tv_d[:, 1])
            sec = (tv_d @ u_xy) / np.maximum(tv_r, 1e-6) >= math.cos(0.24)
            rh = float(tv_r[sec].max()) if sec.any() else 0.145
            Q_kp[ri, cj] = [c2[0] + u_xy[0] * (rh + 0.0085), c2[1] + u_xy[1] * (rh + 0.0085), pz]
    koz_plack = pf.solidify_plate_grid(f"{px}_kozane_plackart", Q_kp, p_obs_void, ref_origin=spine_at(core.CHEST), thick=0.0042, rim_lip=0.0016, role="band", no_conform=True)
    koz_plack.custom_pbr_fn = _kozane_crescent_pbr

    sh_straps: List[Part] = []
    for sgn_st, tag_st, col_i in ((-1.0, "R", 2), (1.0, "L", C_kp - 3)):
        p_bot_s = Q_kp[0, col_i].copy()
        p_top_s, _ = lib.anchor_on_part(haori, [sgn_st * 0.075, -0.085, core.TOP - 0.020], sink=-0.004)
        sh_straps.append(ribbon_strip(f"{px}_plack_strap_{tag_st}", [p_top_s, 0.5 * (p_top_s + p_bot_s) + np.array([0.0, -0.008, 0.0]), p_bot_s], [0.022, 0.022, 0.022], [0.0, -1.0, 0.0], p_bronze_wrap, rigid_joint="Spine2"))

    # Wide pleated Imperial Gold Obi Sash + bronze obijime cord + twin hanging gold tassel cords!
    obi = lib.proud_waist_belt(f"{px}_gold_obi", core.WAIST - 0.038, core.WAIST + 0.042, p_gold_silk, [haori, koz_plack])
    obijime = lib.proud_waist_belt(f"{px}_obijime", core.WAIST - 0.004, core.WAIST + 0.010, p_bronze_wrap, [obi])
    obi_tassels: List[Part] = []
    for kt, (dx_o, len_z) in enumerate(((-0.042, -0.145), (-0.026, -0.115))):
        tc_top, _ = lib.anchor_on_part(obi, [dx_o, -0.18, core.WAIST + 0.025], sink=-0.004)
        tc = lib.capped_tube(f"{px}_obi_cord_{kt}", [tc_top, tc_top + np.array([0.0, -0.004, len_z])], 0.0055, 0.0095, p_gold, n=8, rigid_joint="Hips")
        tc.no_conform = True
        obi_tassels.append(tc)

    t_parts = [haori] + slvs + [koz_plack] + sh_straps + [obi, obijime] + obi_tassels
    torso_ent = compile_hero_piece(cid, f"{px}_true_heir_haori_kozane", "True-Heir Teal-Gold Haori, Kozane Crescent Plackart & Imperial Gold Obi", "torso", t_parts)
    items.append(torso_ent)

    # --- 3. GLOVES (`stf_{s}_corrupted_valley_claw`): Olive Right Kote Cuff + Jagged Black Obsidian Corrupted Left Forearm & 5-Clawed Hand! ---
    glv_pts: List[Part] = []
    # Right arm: sleek dark-olive kote wrist cuff (leaving Right silver sword-hand 100% bare!)
    ej_r, hj_r = J("RightForeArm"), J("RightHand")
    glv_pts.append(limb_tube(f"{px}_olive_cuff_R", None, None, 0.0115, p_olive, n=20, rows=7, ease_end=0.0095, path=[ej_r + (hj_r - ej_r) * 0.42, ej_r + (hj_r - ej_r) * 0.90], bvh=core.BVH_A, role="sleeve", side="R"))

    # Left arm: Faceted Black Obsidian Corrupted Forearm + 6 Jagged Dorsal Obsidian Shards + Articulated 5-Clawed Monstrous Hand!
    ej_l, hj_l = J("LeftForeArm"), J("LeftHand")

    def _obsidian_claw_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        facets = np.abs(np.sin(u * 26.0 + 1.8 * np.cos(v * 18.0)) * np.cos(v * 22.0 - 1.5 * np.sin(u * 15.0)))
        c_obs = lin_c("#0d0f15")
        c_ind = lin_c("#1d2238")
        alb = c_obs[None, None, :] * (1.0 - 0.45 * facets[..., None]) + c_ind[None, None, :] * (0.45 * facets[..., None])
        return {"albedo_lin": alb, "roughness": (0.18 + 0.08 * (1.0 - facets)).astype(np.float32), "metallic": np.full((sh_h, W), 0.14, np.float32), "height": (0.30 + 0.58 * facets).astype(np.float32), "ao": (0.82 + 0.18 * facets).astype(np.float32), "normal_strength": 3.8}

    corrupt_fa = limb_tube(f"{px}_obsidian_forearm_L", None, None, 0.0155, p_obs_void, n=22, rows=10, ease_end=0.0125, path=[ej_l + (hj_l - ej_l) * 0.05, hj_l], bvh=core.BVH_A, role="sleeve", side="L")
    corrupt_fa.custom_pbr_fn = _obsidian_claw_pbr
    glv_pts.append(corrupt_fa)

    ax_l = hj_l - ej_l
    for ks, r_idx in enumerate((1, 2, 4, 5, 7, 8)):
        c_row = corrupt_fa.P[r_idx].mean(axis=0)
        # Pick outer-dorsal vertex on `corrupt_fa` and weld shard root 4mm inside!
        out_hint = np.array([0.75, 0.25 + 0.20 * ((ks % 3) - 1), 0.55], dtype=np.float64)
        best_j = int(np.argmax((corrupt_fa.P[r_idx] - c_row[None, :]) @ out_hint))
        v_surf = corrupt_fa.P[r_idx, best_j]
        d_sh = v_surf - c_row
        d_sh /= max(float(np.linalg.norm(d_sh)), 1e-6)
        sp_root = v_surf - d_sh * 0.004
        sp_tip = v_surf + d_sh * (0.038 - 0.004 * ks) - ax_l * 0.15
        shard = lib.capped_tube(f"{px}_obs_shard_{ks}", [sp_root, sp_tip], 0.013, 0.0022, p_obs_void, n=6, rigid_joint="LeftForeArm")
        shard.is_arm = True
        shard.custom_pbr_fn = _obsidian_claw_pbr
        glv_pts.append(shard)

    # Articulated Left Palm (`LeftForeArm` + `LeftHand`) + 5 Articulated Razor-Talon Claws (`claw_L_*`, NOT `_finger_`!)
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
        rx = (0.044 + 0.018 * s_t) if s_t < 0.0 else (0.044 + 0.008 * s_t)
        ry = (0.025 - 0.008 * s_t) if s_t < 0.0 else (0.025 * (1.0 - 0.08 * s_t))
        palm_rows.append([cp + x_ax * (math.cos(an) * rx) + y_ax * (math.sin(an) * ry) for an in angs_p])
    pt_palm_l = Part(f"{px}_claw_palm_L", np.array(palm_rows), True, ["helper-tights"] * len(palm_s_vals), p_obs_void, role="cuff", side="L")
    pt_palm_l.row_joints = ["LeftForeArm", "LeftForeArm", "LeftHand", "LeftHand", "LeftHand", "LeftHand"]
    pt_palm_l.is_arm = True
    pt_palm_l.custom_pbr_fn = _obsidian_claw_pbr
    glv_pts.append(pt_palm_l)

    for fg, r_base in (("Thumb", 0.0128), ("Index", 0.0116), ("Middle", 0.0122), ("Ring", 0.0114), ("Pinky", 0.0104)):
        p1, p2, p3 = J(f"LeftHand{fg}1"), J(f"LeftHand{fg}2"), J(f"LeftHand{fg}3")
        tip_dir = p3 - p2
        tip_u = tip_dir / max(float(np.linalg.norm(tip_dir)), 1e-6)
        root_pt = p1 - 0.36 * (p2 - p1)
        mid12 = 0.5 * (p1 + p2)
        tip1 = p3 + tip_u * 0.016
        # Curved monstrous black talon hooking palm-ward (`-y_ax`)!
        talon_tip = p3 + tip_u * 0.036 - y_ax * 0.012
        f_pts = [root_pt, p1, mid12, p2, p3, tip1, talon_tip]
        f_rads = [r_base * 1.22, r_base * 1.10, r_base * 1.02, r_base * 0.96, r_base * 0.88, r_base * 0.52, 0.0014]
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

    # --- 4. LEGS (`stf_{s}_hakama_kozane_tasset`, `legged=True`): Right-hip kozane crescent tasset + cream apron + charcoal hakama ---
    hakama_pts = list(trousers(f"{px}_hakama", p_hakama, ease=0.018, ease_end=0.0082, bag=0.032, cuff=core.KNEE - 0.09))
    apron_skirts = pf.forged_pteruges_skirt(f"{px}_apron_skirts", p_teal, p_cream, metal_trim_paint=p_gold, z_bot=core.KNEE + 0.055, n_straps=10, with_tassets=False)
    sk_stf = apron_skirts[-1]

    def _stf_apron_pbr(sh_h: int, W: int) -> Dict[str, Any]:
        v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
        u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
        du = np.abs(u - 0.50)
        in_amber = (du < 0.055) & (v < 0.62)
        in_cream = (v >= 0.58) & (du > 0.025) & (du < 0.24)
        in_gold_b = ((v >= 0.52) & (v < 0.58) & (du >= 0.055)) | (np.abs(du - 0.055) < 0.022) & (v < 0.58)
        c_tl = lin_c("#162830")
        c_gd = lin_c("#dfb136")
        c_am = lin_c("#c98e2c")
        c_cr = lin_c("#dad2be")
        pleat = 0.90 + 0.16 * np.cos(u * 90.0)
        alb = np.where(in_gold_b[..., None], c_gd[None, None, :], np.where(in_amber[..., None], c_am[None, None, :], np.where(in_cream[..., None], c_cr[None, None, :] * pleat[..., None], c_tl[None, None, :])))
        return {"albedo_lin": alb, "roughness": np.where(in_gold_b, 0.36, 0.68).astype(np.float32), "metallic": np.where(in_gold_b, 0.30, 0.0).astype(np.float32), "height": np.where(in_gold_b, 0.72, 0.45 * pleat).astype(np.float32), "ao": np.full((sh_h, W), 0.94, np.float32)}

    sk_stf.custom_pbr_fn = _stf_apron_pbr

    # Asymmetric Right-Hip (`-X` = Right) Black-and-Gold Kozane Tasset with Golden Crescent-Ring Motif!
    r_tas_both = pf.forged_tassets(f"{px}_right_kozane_tas", p_obs_void, trim_paint=p_gold, lames=3, ease=0.034)
    r_tas_only = [pt_t for pt_t in r_tas_both if float(pt_t.P[..., 0].mean()) < 0.0]
    for pt_t in r_tas_only:
        pt_t.custom_pbr_fn = _kozane_crescent_pbr

    items.append(compile_hero_piece(cid, f"{px}_hakama_kozane_tasset", "Right-Hip Kozane Crescent Tasset, Cream Divided Apron & Charcoal Hakama", "legs", hakama_pts + apron_skirts + r_tas_only, legged=True))

    # --- 5. FEET (`stf_{s}_mon_greaves_zori`): Black-lacquered suneate shin-greaves with gold ring `O` mon over white tabi & zori ---
    ft_pts: List[Part] = []
    for side_nm in (L, R):
        bt_side = boot(f"{px}_tabi", side_nm, p_tabi, top_f=0.22, ease=0.010, sole_paint=p_straw)
        # Add black zori sandal V-straps welded cleanly onto white tabi foot!
        fj, tj, kj = J(side_nm + "Foot"), J(side_nm + "ToeBase"), J(side_nm + "Leg")
        sgn_f = 1.0 if side_nm == L else -1.0
        fv = core.CO[(core.CO[:, 0] * sgn_f > 0.01) & (core.CO[:, 2] < fj[2] + 0.03)]
        y_toe_f = float(fv[:, 1].min()) + 0.022
        xc_f = 0.5 * (float(fv[:, 0].min()) + float(fv[:, 0].max()))
        p_thong, _ = lib.anchor_on_part(bt_side, [xc_f, y_toe_f, 0.045], sink=0.002)
        for sgn_v, tag_v in ((-1.0, "in"), (1.0, "out")):
            p_side_z, _ = lib.anchor_on_part(bt_side, [xc_f + sgn_v * 0.055, float(fj[1]) - 0.015, 0.018], sink=0.002)
            p_mid_z, _ = lib.anchor_on_part(bt_side, [xc_f + sgn_v * 0.024, 0.5 * (y_toe_f + float(fj[1])), 0.062], sink=-0.003)
            bt_side.append(lib.capped_tube(f"{px}_zori_strap_{side_nm[0]}_{tag_v}", [p_thong, p_mid_z, p_side_z], 0.0065, 0.0065, p_obs_void, n=8, rigid_joint=side_nm + "Foot"))

        # Black-lacquered suneate shin-greaves (`f = 0.16..0.82`) emblazoned with bold True-Heir Gold Ring `O` Mon!
        suneate = limb_tube(f"{px}_suneate_{side_nm[0]}", fj + (kj - fj) * 0.16, fj + (kj - fj) * 0.82, 0.0125, p_obs_void, n=24, rows=10, role="shaft", side=side_nm[0])

        def _suneate_mon_pbr(sh_h: int, W: int) -> Dict[str, Any]:
            v = np.linspace(0.0, 1.0, sh_h, dtype=np.float32)[:, None]
            u = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
            # Bold True-Heir Imperial Gold Ring `O` Mon on anterior/outer shin (`u ~ 0.25` and `u ~ 0.75` so visible front & side!)
            du_m = np.minimum(np.abs(u - 0.25), np.abs(u - 0.75))
            r_mon = np.hypot(du_m / 0.10, (v - 0.34) / 0.15)
            in_mon = (r_mon > 0.64) & (r_mon < 0.96)
            in_cord = (v < 0.07) | ((v > 0.12) & (v < 0.16)) | ((v > 0.84) & (v < 0.88)) | (v > 0.93)
            c_blk = lin_c("#10131a")
            c_gld = lin_c("#ebb836")
            c_brz = lin_c("#9a6e28")
            alb = np.where(in_mon[..., None], c_gld[None, None, :], np.where(in_cord[..., None], c_brz[None, None, :], c_blk[None, None, :]))
            rgh = np.where(in_mon, 0.20, np.where(in_cord, 0.52, 0.18)).astype(np.float32)
            met = np.where(in_mon, 0.96, np.where(in_cord, 0.35, 0.04)).astype(np.float32)
            hgt = np.where(in_mon, 0.80, np.where(in_cord, 0.68, 0.42)).astype(np.float32)
            return {"albedo_lin": alb, "roughness": rgh, "metallic": met, "height": hgt, "ao": np.full((sh_h, W), 0.95, np.float32)}

        suneate.custom_pbr_fn = _suneate_mon_pbr
        ft_pts.extend(bt_side + [suneate])

    items.append(compile_hero_piece(cid, f"{px}_mon_greaves_zori", "True-Heir Ring-Mon Lacquered Suneate Greaves, White Tabi & Zori", "feet", ft_pts))

    # --- 6. BACK (`stf_{s}_saya_scabbard`): Black-and-gold lacquered katana saya scabbard tucked through left hip obi ---
    pad_sy, oc_sy = lib.dorsal_pack_pad(f"{px}_saya_mount", None, p_bronze_wrap, w_pad=0.12, h_pad=0.10, z_center=core.WAIST + 0.015, gap=0.011, thick=0.038)
    lx_obi = float(obi.P[:, :, 0].max()) + 0.012
    saya_pts = [
        np.array([lx_obi + 0.010, -0.025, core.WAIST + 0.068], dtype=np.float64),          # koiguchi mouth at left front waist
        np.array([0.042, float(oc_sy[1]) - 0.003, core.WAIST + 0.015], dtype=np.float64),  # welded to outer face of dorsal waist mount!
        np.array([-0.035, float(oc_sy[1]) + 0.018, core.WAIST - 0.075], dtype=np.float64),
        np.array([-0.155, float(oc_sy[1]) + 0.068, core.KNEE + 0.055], dtype=np.float64),  # kojiri chape behind right thigh!
    ]
    saya_body = lib.capped_tube(f"{px}_saya_body", saya_pts, 0.017, 0.014, p_obs_void, n=12, rigid_joint="Hips")
    saya_body.no_conform = True
    koiguchi = lib.capped_tube(f"{px}_saya_koiguchi", [saya_pts[0], saya_pts[0] * 0.82 + saya_pts[1] * 0.18], 0.0195, 0.0185, p_gold, n=12, rigid_joint="Hips")
    koiguchi.no_conform = True
    kojiri = lib.capped_tube(f"{px}_saya_kojiri", [saya_pts[-2] * 0.18 + saya_pts[-1] * 0.82, saya_pts[-1]], 0.0155, 0.008, p_gold, n=12, rigid_joint="Hips")
    kojiri.no_conform = True
    sageo = lib.capped_tube(f"{px}_saya_sageo", [saya_pts[1] * 0.85 + saya_pts[2] * 0.15, saya_pts[1] * 0.65 + saya_pts[2] * 0.35], 0.021, 0.021, p_bronze_wrap, n=12, rigid_joint="Hips")
    sageo.no_conform = True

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
        "hair_colors": ["#f0eee8"],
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
        "hair_colors": ["#ebe7de"],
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
        "hair_colors": ["#b8bfc9"],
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
