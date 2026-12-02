#!/usr/bin/env python3
"""Godot-Native New Heroes Batch B Builder (`heroes_eguardo_vizelia_henrix_darmodhi_voth_native.py`).

Builds 5 complete M+F 1K PBR Named Heroes / PCs / NPCs (`27M + 27F = 54` garments + `7` bespoke 1K PBR props):
  1. `izani.npc_eguardo_iziz` — `Eguardo · Iziz Veteran Quest-Giver (NPC)` (`important_npc`, M+F, male primary)
       - `egu_{s}_veteran_scarf_collar`, `egu_{s}_iziz_coat_lamellar`, `egu_{s}_quilted_cuffs`,
         `egu_{s}_iziz_coat_skirts`, `egu_{s}_strapped_russet_boots` + `egu_iziz_veteran_greatsword` (`R`)
  2. `izani.npc_vizelia_iziz` — `Vizelia · Iziz Mirror-Cuirass Quest-Giver (NPC)` (`important_npc`, M+F, female primary)
       - `viz_{s}_jade_hoop_earrings`, `viz_{s}_char_aina_mirror_panoply`, `viz_{s}_studded_bracers_wraps`,
         `viz_{s}_brass_apron_terracotta_skirt`, `viz_{s}_cross_wrapped_boots`
         + `viz_iziz_mirror_sabre` (`R`) & `viz_iziz_mirror_scabbard` (`L`)
  3. `talovolci.pc_henrix_talovolci` — `Henrix · Gaulish-Talovolci Longbowman (PC)` (`pc`, M+F, male primary)
       - `hnx_{s}_gaulish_fur_cap_mustache`, `hnx_{s}_gaulish_torc_tartan_tunic`, `hnx_{s}_archer_cuffs`,
         `hnx_{s}_gaulish_braccae_quiver`, `hnx_{s}_cuffed_leather_boots` + `hnx_gaulish_carved_longbow` (`L`)
  4. `jimjam.pc_darmodhi_jimjam` — `Darmodhi · Jimjam Twin-Spear Mercenary (PC)` (`pc`, M+F, male primary)
       - `drm_{s}_kettle_cap_muttonchops`, `drm_{s}_crimson_laced_surcoat`, `drm_{s}_lilac_embroidered_cuffs`,
         `drm_{s}_lilac_wide_trousers`, `drm_{s}_shinwraps_buttoned_turnshoes`, `drm_{s}_quiver_bow_pack`
         + `drm_darmodhi_twin_spear` (`R`) & `drm_darmodhi_clay_pipe` (`L`)
  5. `voth_arcologies.npc_voth_assassin` — `Voth Assassin · Arcology Veil-Blade Stalker (NPC)` (`important_npc`, M+F)
       - `vth_{s}_teal_braid_tusk_veil`, `vth_{s}_striped_mantle_pectoral` (`open_torso=True`),
         `vth_{s}_silver_arm_bangles`, `vth_{s}_poison_gourd_tattered_skirt`, `vth_{s}_assassin_ash_wraps`,
         `vth_{s}_sea_green_mantle_train` + `vth_assassin_curved_glaive` (`R`)

Strict Non-Overlap Contract:
  - Writes ONLY `out/z_heroes_eguardo_vizelia_henrix_darmodhi_voth_manifest.json` + scoped `.glb`/`.gshapes.bin` files.
  - Zero files modified in `core/charactermodels/` or runtime overlay JSONs.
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
from typing import Any, Dict, List, Optional, Sequence, Tuple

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
from garments.core import Part, J, L, R, set_body, spine_at, first_hit, head_frame  # noqa: E402
from garments.paint import P, B, PN  # noqa: E402
from garments.types.torso import torso_tube  # noqa: E402
from garments.types.limbs import limb_tube, sleeve, full_gloves  # noqa: E402
from garments.types.headgear import brim, crown_band, head_rings, horn  # noqa: E402
from garments.types.accoutrements import blob, rosette  # noqa: E402
from garments.types import plate_forge as pf  # noqa: E402


# ===========================================================================================================
# 0. PALETTE & CULTURAL PATTERN REGISTRY
# ===========================================================================================================

HERO_HEX: Dict[str, str] = {
    # 1. Eguardo (`egu_`) — Iziz Veteran Quest-Giver
    "egu_cream_coat":      "#eae3d3",
    "egu_stripe_black":    "#1c1d22",
    "egu_sage_chevron":    "#8a948c",
    "egu_russet_scarf":    "#a85234",
    "egu_russet_boot":     "#9c4e32",
    "egu_russet_dark":     "#5c2e1e",
    "egu_lamellar_steel":  "#786d68",
    "egu_gambeson_taupe":  "#8c8178",
    "egu_sash_brown":      "#6e402b",
    "egu_trouser_umber":   "#4a3525",
    "egu_brass_buckle":    "#c9a24b",
    # 2. Vizelia (`viz_`) — Iziz Mirror-Cuirass Quest-Giver
    "viz_terracotta":      "#c45c33",
    "viz_cream_scroll":    "#e8dec8",
    "viz_plum_lame":       "#765a69",
    "viz_dusty_plum":      "#6c5666",
    "viz_mirror_brass":    "#d8c672",
    "viz_brass_deep":      "#b59f4a",
    "viz_maille_iron":     "#6c686e",
    "viz_leather_brown":   "#6b442b",
    "viz_wrap_dark":       "#473224",
    "viz_shoe_tan":        "#a66240",
    "viz_hand_wrap":       "#e3ddcc",
    "viz_jade_sea":        "#3da88e",
    # 3. Henrix (`hnx_`) — Gaulish-Talovolci Longbowman
    "hnx_fur_sable":       "#1c1a1c",
    "hnx_silver_blonde":   "#d8d2c5",
    "hnx_silver_slate":    "#8c8a86",
    "hnx_gaul_indigo":     "#43567d",
    "hnx_scarf_slate":     "#6c86a3",
    "hnx_scarf_navy":      "#2b3d59",
    "hnx_gaul_gold":       "#d9a43d",
    "hnx_taupe_wool":      "#7c716e",
    "hnx_braccae_taupe":   "#9e918b",
    "hnx_braccae_check":   "#786c68",
    "hnx_crimson_cuff":    "#8c282c",
    "hnx_quiver_tan":      "#b56e40",
    "hnx_boot_ochre":      "#b87442",
    "hnx_leg_wrap":        "#dcd7c6",
    "hnx_pouch_brown":     "#78533d",
    "hnx_fletch_ochre":    "#ba8234",
    "hnx_axe_steel":       "#9da4ad",
    # 4. Darmodhi (`drm_`) — Jimjam Twin-Spear Mercenary
    "drm_kettle_steel":    "#868a91",
    "drm_beard_brown":     "#6e4d3a",
    "drm_salmon_scarf":    "#dc9c9a",
    "drm_salmon_stripe":   "#bd7876",
    "drm_crimson_surcoat": "#9c3539",
    "drm_lacing_dark":     "#381619",
    "drm_lilac_tunic":     "#8e7da6",
    "drm_ochre_sash":      "#c9a64c",
    "drm_sky_apron":       "#5c8cb8",
    "drm_satchel_brown":   "#78533e",
    "drm_white_wrap":      "#e8e6e0",
    "drm_rose_shoe":       "#c27b79",
    "drm_quiver_buff":     "#bf9e75",
    "drm_fletch_orange":   "#e05c22",
    "drm_bow_dark":        "#3d2a20",
    # 5. Voth Assassin (`vth_`) — Arcology Veil-Blade Stalker
    "vth_ash_skin":        "#565c60",
    "vth_ash_scalp":       "#484e52",
    "vth_sea_green":       "#1b5c52",
    "vth_deep_teal":       "#123d37",
    "vth_stark_white":     "#eaece8",
    "vth_silver_gorget":   "#bfc8cc",
    "vth_ivory_tusk":      "#dfd9cc",
    "vth_tusk_leather":    "#28221e",
    "vth_iron_chain":      "#3c4245",
    "vth_pale_fur":        "#aeb4b5",
    "vth_tattered_grey":   "#8a9194",
    "vth_satchel_plum":    "#595059",
    "vth_gourd_bronze":    "#47382c",
    "vth_strap_black":     "#1a1d1f",
}

HERO_PATTERNS: Dict[str, str] = {
    "izp_scroll":     "iziz/agbada-scroll-bazin",
    "izp_lamellar":   "iziz/lamellar-ancient-watch",
    "izp_gilt":       "iziz/gilt",
    "izp_sun":        "iziz/clavus-sun-orb",
    "tlp_tartan":     "talovolci/gaulish-tartan",
    "tlp_ogham":      "talovolci/ogham-stave-hem",
    "tlp_triskele":   "talovolci/right-spiral-triskele",
    "jjp_chevron":    "jimjam/shaft-chevron",
    "jjp_diamond":    "jimjam/shaft-diamond",
    "jjp_tracery":    "jimjam/shaft-tracery",
    "jjp_stole":      "jimjam/jamtokku-palm-stole",
    "jjp_scale":      "jimjam/kavacha-clinker-scale",
    "vtp_jade":       "voth/inlay-jade-gold",
    "vtp_frieze":     "voth/ordinator-emerald-frieze",
    "vtp_kilim":      "voth/kilim-tri",
    "vtp_brocade":    "voth/blitrit-diamond-brocade",
}


# ===========================================================================================================
# 1. CUSTOM WOVEN MOTIF SYNTHESIZER + GEOMETRY / COMPILER HELPERS
# ===========================================================================================================

def _hero_motif(style: Any, w: int, h: int, fg: Any, bg: Any, aspect: float = 1.0) -> Optional[np.ndarray]:
    """High-contrast concept-faithful woven motifs + on-disk cultural pattern sheets."""
    base = style.split(":")[0] if isinstance(style, str) else ""
    H, W = max(int(h), 1), max(int(w), 1)
    fg_c = np.asarray(fg, dtype=np.float64)[None, None, :]
    bg_c = np.asarray(bg, dtype=np.float64)[None, None, :]
    v = np.linspace(0.0, 1.0, H, endpoint=False)[:, None]
    u = np.linspace(0.0, 1.0, W, endpoint=False)[None, :]

    if base == "egu_speckle":
        # Speckled cream/off-white Iziz woven wool with crisp scattered dark slub flecks (Image 5 left)
        gx = np.floor(u * max(28.0, W / 7.0))
        gy = np.floor(v * max(28.0, H / 7.0))
        hsh = np.mod(np.sin(gx * 127.1 + gy * 311.7) * 43758.5453, 1.0)
        ly = (v * max(28.0, H / 7.0)) % 1.0
        lx = (u * max(28.0, W / 7.0)) % 1.0
        fleck = ((hsh > 0.915) & (lx > 0.25) & (lx < 0.65) & (ly > 0.15) & (ly < 0.80)).astype(np.float64)
        return np.clip(bg_c * (1.0 - 0.78 * fleck[..., None]) + fg_c * (0.78 * fleck[..., None]), 0.0, 1.0)

    if base == "egu_triple_band":
        # Triple black horizontal stripes + sage-grey chevron band above them (Image 5 sleeves & lower hem)
        s1 = ((v >= 0.56) & (v <= 0.66)) | ((v >= 0.72) & (v <= 0.80)) | ((v >= 0.85) & (v <= 0.95))
        chev_u = np.abs(((u * 14.0) % 1.0) * 2.0 - 1.0)
        chev_v = (v - 0.22) / 0.24
        chev = (v >= 0.20) & (v <= 0.46) & (np.abs(chev_v - chev_u) < 0.20)
        sage = np.asarray(gnat.srgb_hex_to_lin("#7d8a80"), dtype=np.float64)[None, None, :]
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        out = np.where(chev[..., None], sage, out)
        out = np.where(s1[..., None], fg_c, out)
        return np.clip(out, 0.0, 1.0)

    if base == "hnx_gaul_triangles":
        # Alternating rows of gold & slate-blue Gaulish triangles + La Tène diamond check (Image 6 sleeves & hem!)
        slate_c = np.asarray(gnat.srgb_hex_to_lin("#6e88a8"), dtype=np.float64)[None, None, :]
        n_c = max(10.0, round(aspect * 12.0))
        cu = (u * n_c) % 1.0
        row_f = v * 3.0
        ri = np.floor(row_f)
        rv = row_f % 1.0
        tri_mask = np.abs(cu - 0.5) * 2.0 < (1.0 - rv * 0.92)
        even_r = (np.mod(ri, 2.0) < 0.5)
        out = np.broadcast_to(bg_c, (H, W, 3)).copy()
        out = np.where((tri_mask & even_r)[..., None], fg_c, out)
        out = np.where((tri_mask & (~even_r))[..., None], slate_c, out)
        border = (v < 0.08) | (v > 0.92)
        out = np.where(border[..., None], fg_c, out)
        return np.clip(out, 0.0, 1.0)

    if base == "hnx_scarf_stripe":
        # Blue-and-slate striped Gaulish wool neck-scarf with pale dot-circles (Image 6)
        stripe = np.sin(2.0 * math.pi * (u * 7.0 + v * 1.5)) > 0.15
        du = ((u * 14.0) % 1.0) - 0.5
        dv = ((v * 5.0) % 1.0) - 0.5
        ring = (np.hypot(du, dv) > 0.18) & (np.hypot(du, dv) < 0.30)
        pale = np.asarray(gnat.srgb_hex_to_lin("#a8bfd6"), dtype=np.float64)[None, None, :]
        out = np.where(stripe[..., None], fg_c, bg_c)
        out = np.where(ring[..., None], pale, out)
        return np.clip(out, 0.0, 1.0)

    if base == "vth_zebra":
        # Bold sweeping deep sea-green & stark bone-white Voth assassin chevron/zebra stripes (Image 8!)
        wave = u * 5.5 + 0.55 * np.sin(2.0 * math.pi * v * 1.5) + v * 1.35
        band_m = ((wave % 1.0) < 0.40) & (u > 0.18) & (u < 0.88)
        return np.where(band_m[..., None], fg_c, bg_c)

    if base == "vth_ash_dots":
        # Painted white Voth ritual ash-spots along dark ashen forearm (Image 8)
        cu = ((u * 6.0) % 1.0) - 0.5
        cv = ((v * 2.0) % 1.0) - 0.5
        spot = (np.hypot(cu * 1.1, cv * 0.85) < 0.23) & (v > 0.22) & (v < 0.78)
        return np.where(spot[..., None], fg_c, bg_c)

    if base == "hnx_hawk_feather":
        # Barred brown, cream, and slate-charcoal raptor feather vanes (Image 6)
        bar = np.sin(2.0 * math.pi * v * 5.5) > 0.05
        tip_dark = v > 0.84
        shaft = np.abs(u - 0.5) < 0.055
        dark_c = np.asarray(gnat.srgb_hex_to_lin("#3d312c"), dtype=np.float64)[None, None, :]
        out = np.where(bar[..., None], fg_c, bg_c)
        out = np.where(tip_dark[..., None], dark_c, out)
        out = np.where(shaft[..., None], fg_c, out)
        return np.clip(out, 0.0, 1.0)

    if base in HERO_PATTERNS:
        return lib.sample_pattern_motif(HERO_PATTERNS[base], w, h, fg, bg, aspect=aspect, blend=0.86)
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
        side = np.cross(n_h, tang)
        side = (side / float(np.linalg.norm(side))) if float(np.linalg.norm(side)) >= 1e-5 else np.array([1.0, 0.0, 0.0])
        out = np.cross(tang, side)
        out /= max(float(np.linalg.norm(out)), 1e-8)
        if float(np.dot(out, n_h)) < 0.0:
            out = -out
        hw = 0.5 * float(widths[i])
        p = c_arr[i]
        Q[i, 0] = p - side * hw + out * (0.5 * thick)
        Q[i, 1] = p + out * (0.80 * thick)
        Q[i, 2] = p + side * hw + out * (0.5 * thick)
        Q[i, 3] = p + side * hw - out * (0.5 * thick)
        Q[i, 4] = p - out * (0.80 * thick)
        Q[i, 5] = p - side * hw - out * (0.5 * thick)
    pt = Part(name, Q, True, ["body"] * Rn, paint, rigid_joint=rigid_joint, role=role)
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
) -> Dict[str, Any]:
    flat_pts = _flat(parts)
    if slot != "head":
        for pt in flat_pts:
            if getattr(pt, "P", None) is not None:
                pt.P[..., 2] = np.minimum(pt.P[..., 2], core.TOP - 0.011)
                if slot == "torso" and getattr(pt, "role", "") not in ("sleeve", "armwear", "cuff"):
                    pt.P[..., 2] = np.maximum(pt.P[..., 2], core.CROTCH - 0.010)
    for pt in flat_pts:
        pbr_d = dict(getattr(pt, "pbr", None) or {})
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
    if open_torso:
        ent["open_torso"] = True
        if "hide_parts" in ent:
            ent["hide_parts"] = [hp for hp in ent["hide_parts"] if hp != "Human.nipple"]
    glb_p = lib.GODOT_CHAR_DIR / ent["glb"]
    if slot != "head":
        _strip_stray_head_weights(glb_p)
    _reencode_garment_jpegs_q95(glb_p)
    return ent


# ===========================================================================================================
# 2. 1K PBR BESPOKE PROP EXPORTER & ALL 7 HERO WEAPONS / PROPS (`pieces/props/*.glb`)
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
        relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else ""))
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
                mix_a = float(sm.get("pat_mix", 0.45))
                alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.72)
                rgh_arr = np.clip(0.55 * rgh + 0.45 * prgh, 0.12, 0.92)
            else:
                rgh_arr = np.full((sh, W), rgh, dtype=np.float32)
        else:
            rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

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

    # Downsample ORM cleanly to `512x512` (`R=AO, G=Roughness, B=Metallic`) per v2 memory rule!
    ao_512 = 0.25 * (ao_1k[0::2, 0::2] + ao_1k[1::2, 0::2] + ao_1k[0::2, 1::2] + ao_1k[1::2, 1::2])
    rgh_512 = 0.25 * (rgh_1k[0::2, 0::2] + rgh_1k[1::2, 0::2] + rgh_1k[0::2, 1::2] + rgh_1k[1::2, 1::2])
    met_512 = 0.25 * (met_1k[0::2, 0::2] + met_1k[1::2, 0::2] + met_1k[0::2, 1::2] + met_1k[1::2, 1::2])
    orm_512 = np.dstack([ao_512[:HO, :WO], rgh_512[:HO, :WO], met_512[:HO, :WO]]).astype(np.float32)

    P_all = np.concatenate(mesh.P, axis=0).astype(np.float32)
    N_all = np.concatenate(mesh.N, axis=0).astype(np.float32)
    UV_raw = np.concatenate(mesh.UV, axis=0).astype(np.float32)
    UV2_all = np.concatenate(mesh.UV2, axis=0).astype(np.float32)
    M_all = np.concatenate(mesh.MAT_ID, axis=0)
    T_all = np.concatenate(mesh.T, axis=0).astype(np.uint16)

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
    ai_idx = _put_arr(T_all.reshape(-1), 5123, "SCALAR", 34963)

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

    # -------------------------------------------------------------------------------------------------------
    # 1. `egu_iziz_veteran_greatsword` — Straight Double-Edged Fullered Steel Greatsword (~1.34 m, R)
    # -------------------------------------------------------------------------------------------------------
    m_gs = gnat.NativePropMesh()
    # Brass wheel/capstan pommel (-0.26 .. -0.21 m)
    m_gs.add_lathe(
        [(-0.260, 0.004), (-0.252, 0.026), (-0.232, 0.028), (-0.215, 0.016)],
        n_seg=16, scale_xz=(0.72, 1.05), mat_slot=2,
    )
    # Dark leather wire-wrapped two-hand grip (-0.215 .. +0.060 m, waisted with central riser ring)
    m_gs.add_lathe(
        [
            (-0.215, 0.015), (-0.150, 0.016), (-0.085, 0.019),
            (-0.070, 0.016), (0.000, 0.017), (0.058, 0.019),
        ],
        n_seg=16, scale_xz=(0.74, 1.16), mat_slot=1,
    )
    # Brass oval crossguard (+0.060 .. +0.078 m, spanning z = -0.132 .. +0.132 m) + central ricasso langet
    _append_swept_tube_to_prop(
        m_gs,
        [
            [0.0, 0.064, -0.132], [0.0, 0.068, -0.072], [0.0, 0.070, 0.000],
            [0.0, 0.068, 0.072], [0.0, 0.064, 0.132],
        ],
        [(0.010, 0.012), (0.013, 0.015), (0.017, 0.020), (0.013, 0.015), (0.010, 0.012)],
        mat_slot=2, n_seg=12,
    )
    # Straight double-edged steel blade (+0.070 .. +1.080 m -> 1.34 m total!) + sculpted central fuller ribs
    m_gs.add_blade(
        [
            (0.070, 0.0, 0.056, 0.0068),
            (0.240, 0.0, 0.052, 0.0062),
            (0.520, 0.0, 0.046, 0.0055),
            (0.820, 0.0, 0.038, 0.0046),
            (0.990, 0.0, 0.024, 0.0034),
            (1.080, 0.0, 0.002, 0.0012),
        ],
        mat_slot=0,
    )
    for sx_f in (-1.0, 1.0):
        m_gs.add_box((sx_f * 0.0052, 0.45, 0.0), (0.0018, 0.36, 0.0085), mat_slot=3, bevel=0.0012)

    props_out.append(
        export_native_prop_1k_glb(
            "egu_iziz_veteran_greatsword",
            m_gs,
            [
                {"color": "#c6ccd4", "metallic": 0.95, "roughness": 0.22, "relief": "watered_fluted"},
                {"color": "#26201d", "metallic": 0.08, "roughness": 0.62, "relief": "kozane_lacquer"},
                {"color": "#cfa64d", "metallic": 0.93, "roughness": 0.27, "pattern": "iziz/gilt", "pat_mix": 0.35},
                {"color": "#7b828c", "metallic": 0.90, "roughness": 0.34},
            ],
            {
                "label": "Eguardo's Iziz Veteran Fullered Greatsword",
                "hand": "R",
                "kind": "sword",
                "grip": "fist",
                "blade": [0.08, 1.08],
                "support": [0.0, -0.14, 0.0, 0.0, -0.14, 0.0],
                "people": "izani",
                "culture_label": "Izani (Iziz)",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 2. `viz_iziz_mirror_sabre` — Curved Iziz Sabre with Hooked Brass Pommel (R, convex edge +Z!)
    # -------------------------------------------------------------------------------------------------------
    m_sb = gnat.NativePropMesh()
    # Hooked brass eagle/beak pommel curving forward (+Z) + ribbed brown leather grip
    _append_swept_tube_to_prop(
        m_sb,
        [[0.0, -0.125, 0.026], [0.0, -0.112, 0.008], [0.0, -0.090, 0.000]],
        [(0.009, 0.012), (0.014, 0.018), (0.014, 0.017)],
        mat_slot=2, n_seg=12,
    )
    m_sb.add_lathe(
        [(-0.092, 0.014), (-0.045, 0.016), (0.000, 0.016), (0.048, 0.017)],
        n_seg=14, scale_xz=(0.76, 1.15), mat_slot=1,
    )
    # Brass Iziz crossguard collar (+0.048 .. +0.064 m)
    m_sb.add_box((0.0, 0.056, 0.0), (0.013, 0.009, 0.052), mat_slot=2, bevel=0.003)
    # Single-edged curved sabre blade: convex cutting edge bows toward +Z, tip sweeps back toward -Z!
    m_sb.add_blade(
        [
            (0.062,  0.000, 0.036, 0.0052),
            (0.220,  0.005, 0.036, 0.0048),
            (0.400,  0.002, 0.035, 0.0044),
            (0.570, -0.012, 0.033, 0.0038),
            (0.710, -0.034, 0.026, 0.0030),
            (0.795, -0.056, 0.003, 0.0012),
        ],
        mat_slot=0,
    )
    props_out.append(
        export_native_prop_1k_glb(
            "viz_iziz_mirror_sabre",
            m_sb,
            [
                {"color": "#ccd2da", "metallic": 0.95, "roughness": 0.20, "relief": "watered_fluted"},
                {"color": "#5e3924", "metallic": 0.0, "roughness": 0.58, "relief": "kozane_lacquer"},
                {"color": "#d6be69", "metallic": 0.94, "roughness": 0.25, "pattern": "iziz/gilt", "pat_mix": 0.38},
            ],
            {
                "label": "Vizelia's Hook-Pommel Iziz Mirror Sabre",
                "hand": "R",
                "kind": "sword",
                "grip": "fist",
                "blade": [0.065, 0.795],
                "sheath": "viz_iziz_mirror_scabbard",
                "people": "izani",
                "culture_label": "Izani (Iziz)",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 3. `viz_iziz_mirror_scabbard` — Cross-Strapped Terracotta-Leather & Brass Sabre Scabbard (L)
    #    Mouth near [0, +0.045, 0], chape down -Y curving toward +Z (`arms-props-and-godot-native.md`)!
    # -------------------------------------------------------------------------------------------------------
    m_sc = gnat.NativePropMesh()
    sc_pts = [
        [0.0,  0.045, 0.000],
        [0.0, -0.100, 0.002],
        [0.0, -0.280, 0.010],
        [0.0, -0.460, 0.025],
        [0.0, -0.620, 0.046],
        [0.0, -0.725, 0.066],
    ]
    sc_rad = [(0.012, 0.024), (0.012, 0.023), (0.011, 0.022), (0.011, 0.021), (0.010, 0.019), (0.006, 0.012)]
    _append_swept_tube_to_prop(m_sc, sc_pts, sc_rad, mat_slot=0, n_seg=14)
    # Brass throat locket, two suspension bands, and brass chape
    _append_swept_tube_to_prop(m_sc, [[0.0, 0.048, 0.0], [0.0, 0.012, 0.0]], [(0.014, 0.026), (0.014, 0.026)], mat_slot=1, n_seg=14)
    _append_swept_tube_to_prop(m_sc, [[0.0, -0.16, 0.005], [0.0, -0.20, 0.007]], [(0.014, 0.025), (0.014, 0.025)], mat_slot=1, n_seg=14)
    _append_swept_tube_to_prop(m_sc, [[0.0, -0.64, 0.049], [0.0, -0.73, 0.068]], [(0.012, 0.021), (0.005, 0.010)], mat_slot=1, n_seg=12)
    # Diagonal dark leather cross-wraps along the body (matching Image 5 right!)
    for y_w, z_w in ((-0.31, 0.012), (-0.43, 0.022), (-0.54, 0.035)):
        m_sc.add_box((0.0, y_w, z_w), (0.0135, 0.016, 0.024), mat_slot=2, bevel=0.003)

    props_out.append(
        export_native_prop_1k_glb(
            "viz_iziz_mirror_scabbard",
            m_sc,
            [
                {"color": "#a85a3a", "metallic": 0.0, "roughness": 0.56, "pattern": "iziz/agbada-scroll-bazin", "pat_mix": 0.25},
                {"color": "#d6be69", "metallic": 0.94, "roughness": 0.25, "pattern": "iziz/gilt", "pat_mix": 0.35},
                {"color": "#3d261a", "metallic": 0.0, "roughness": 0.64},
            ],
            {
                "label": "Vizelia's Cross-Strapped Iziz Sabre Scabbard",
                "hand": "L",
                "kind": "sheath",
                "grip": "fist",
                "for_weapon": "viz_iziz_mirror_sabre",
                "people": "izani",
                "culture_label": "Izani (Iziz)",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 4. `hnx_gaulish_carved_longbow` — Carved Yew & La Tène Bone/Silver Spiral Longbow (L, ZERO static string!)
    # -------------------------------------------------------------------------------------------------------
    m_bow = gnat.NativePropMesh()
    # Central leather riser grip at [0, 0, 0]
    m_bow.add_lathe(
        [(-0.052, 0.0165), (-0.025, 0.018), (0.0, 0.0175), (0.025, 0.018), (0.052, 0.0165)],
        n_seg=14, scale_xz=(0.86, 1.12), mat_slot=2,
    )
    for sy in (1.0, -1.0):
        # Warm carved yew stave sweeping from riser [0, ±0.05, 0] back to horn nocks at [0, ±0.72, -0.14]
        limb_pts = [
            [0.0, sy * 0.048,  0.000],
            [0.0, sy * 0.170, -0.010],
            [0.0, sy * 0.320, -0.032],
            [0.0, sy * 0.480, -0.068],
            [0.0, sy * 0.620, -0.108],
            [0.0, sy * 0.720, -0.140],  # exact live string nock!
            [0.0, sy * 0.752, -0.152],  # carved horn nock tip
        ]
        limb_rad = [
            (0.014, 0.019), (0.014, 0.018), (0.013, 0.017),
            (0.011, 0.015), (0.010, 0.013), (0.008, 0.010), (0.004, 0.005),
        ]
        if sy < 0.0:
            limb_pts = list(reversed(limb_pts))
            limb_rad = list(reversed(limb_rad))
        _append_swept_tube_to_prop(m_bow, limb_pts, limb_rad, mat_slot=0, n_seg=14)

        # Signature carved bone/silver La Tène spiral grip-plates above & below the riser (Image 6!)
        plate_pts = [
            [0.0, sy * 0.050,  0.000],
            [0.0, sy * 0.115, -0.005],
            [0.0, sy * 0.185, -0.012],
        ]
        plate_rad = [(0.0165, 0.022), (0.016, 0.0215), (0.0145, 0.0195)]
        if sy < 0.0:
            plate_pts = list(reversed(plate_pts))
            plate_rad = list(reversed(plate_rad))
        _append_swept_tube_to_prop(m_bow, plate_pts, plate_rad, mat_slot=1, n_seg=14)

        # Dark horn nock collar at y = ±0.70..±0.752
        nock_pts = [[0.0, sy * 0.695, -0.131], [0.0, sy * 0.725, -0.142], [0.0, sy * 0.754, -0.153]]
        nock_rad = [(0.0095, 0.012), (0.009, 0.011), (0.004, 0.005)]
        if sy < 0.0:
            nock_pts = list(reversed(nock_pts))
            nock_rad = list(reversed(nock_rad))
        _append_swept_tube_to_prop(m_bow, nock_pts, nock_rad, mat_slot=2, n_seg=10)

    props_out.append(
        export_native_prop_1k_glb(
            "hnx_gaulish_carved_longbow",
            m_bow,
            [
                {"color": "#945b38", "metallic": 0.0, "roughness": 0.48},
                {"color": "#e3ded2", "metallic": 0.38, "roughness": 0.28, "pattern": "talovolci/right-spiral-triskele", "pat_mix": 0.58},
                {"color": "#3d291e", "metallic": 0.0, "roughness": 0.62},
            ],
            {
                "label": "Henrix's La Tène Spiral-Carved Yew Longbow",
                "hand": "L",
                "kind": "bow",
                "grip": "fist",
                "arrow_arm": 1.65,
                "string": [0.0, 0.72, -0.14, 0.0, -0.72, -0.14],
                "arrow": "arrow",
                "people": "talovolci",
                "culture_label": "Talovolci (Gaulish)",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 5. `drm_darmodhi_twin_spear` — Reddish-Lacquered Ash Twin-Headed Lugged Spear (~1.92 m, R)
    # -------------------------------------------------------------------------------------------------------
    m_sp = gnat.NativePropMesh()
    # Reddish-lacquered ash shaft (y = -0.66 .. +0.72 m)
    m_sp.add_lathe(
        [(-0.665, 0.0145), (-0.300, 0.0155), (0.000, 0.016), (0.350, 0.0155), (0.725, 0.0145)],
        n_seg=14, mat_slot=0,
    )
    # Socketed, lugged steel spearheads at BOTH +Y (+0.70..+1.00 m) AND -Y (-0.64..-0.92 m)!
    for sy, y_base, tip_len in ((1.0, 0.695, 0.305), (-1.0, -0.635, 0.285)):
        sock_prof = [
            (y_base, 0.0175),
            (y_base + sy * 0.045, 0.0195),
            (y_base + sy * 0.085, 0.0145),
        ]
        if sy < 0.0:
            sock_prof = list(reversed(sock_prof))
        m_sp.add_lathe(sock_prof, n_seg=12, mat_slot=2)
        # Twin lateral lug wings on socket (+Z / -Z)
        m_sp.add_box((0.0, y_base + sy * 0.052, 0.0), (0.007, 0.014, 0.036), mat_slot=2, bevel=0.0025)
        # Keen diamond-section steel spear blade
        bl_prof = [
            (y_base + sy * 0.078, 0.0, 0.038, 0.0072),
            (y_base + sy * 0.145, 0.0, 0.044, 0.0068),
            (y_base + sy * 0.225, 0.0, 0.028, 0.0052),
            (y_base + sy * tip_len, 0.0, 0.002, 0.0014),
        ]
        if sy < 0.0:
            bl_prof = list(reversed(bl_prof))
        m_sp.add_blade(bl_prof, mat_slot=1)

    props_out.append(
        export_native_prop_1k_glb(
            "drm_darmodhi_twin_spear",
            m_sp,
            [
                {"color": "#b85c54", "metallic": 0.0, "roughness": 0.38, "pattern": "jimjam/shaft-chevron", "pat_mix": 0.24},
                {"color": "#c9cfd6", "metallic": 0.95, "roughness": 0.22, "relief": "watered_fluted"},
                {"color": "#7e858f", "metallic": 0.90, "roughness": 0.34},
            ],
            {
                "label": "Darmodhi's Twin-Headed Lugged Lacquer Spear",
                "hand": "R",
                "kind": "spear",
                "grip": "fist",
                "blade": [0.74, 1.00],
                "support": [0.0, 0.24, 0.0, 0.0, 0.52, 0.0],
                "people": "jimjam",
                "culture_label": "Jimjam",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 6. `drm_darmodhi_clay_pipe` — Carved White Meerschaum/Bone Smoking Pipe with Speckled Bowl (L)
    #    Remember LeftHand basis: -Y is thumb-side, +Z is knuckles! Bowl cradled near fist, stem rises -Y!
    # -------------------------------------------------------------------------------------------------------
    m_pp = gnat.NativePropMesh()
    # Speckled white meerschaum/clay bowl nestled forward-and-thumb-side of left fist
    bowl_pts = [
        [0.0, -0.012, 0.032],
        [0.0, -0.026, 0.048],
        [0.0, -0.052, 0.056],
        [0.0, -0.078, 0.058],
    ]
    bowl_rad = [(0.008, 0.008), (0.017, 0.017), (0.021, 0.021), (0.022, 0.022)]
    _append_swept_tube_to_prop(m_pp, bowl_pts, bowl_rad, mat_slot=0, n_seg=14)
    # Glowing dark tobacco coal disk recessed at top of bowl
    _append_swept_tube_to_prop(
        m_pp,
        [[0.0, -0.074, 0.058], [0.0, -0.081, 0.058]],
        [(0.016, 0.016), (0.003, 0.003)],
        mat_slot=2, n_seg=12,
    )
    # Long graceful curved white bone stem sweeping thumb-side (-Y) toward smoker's mouth
    stem_pts = [
        [0.0,  0.024, 0.000],
        [0.0, -0.012, 0.028],
        [0.0, -0.068, 0.018],
        [0.0, -0.145, -0.008],
        [0.0, -0.215, -0.038],
        [0.0, -0.248, -0.056],
    ]
    stem_rad = [(0.006, 0.006), (0.0075, 0.0075), (0.0065, 0.0065), (0.0055, 0.0055), (0.0045, 0.0045), (0.004, 0.0055)]
    _append_swept_tube_to_prop(m_pp, stem_pts, stem_rad, mat_slot=1, n_seg=12)

    props_out.append(
        export_native_prop_1k_glb(
            "drm_darmodhi_clay_pipe",
            m_pp,
            [
                {"color": "#e0ddd4", "metallic": 0.0, "roughness": 0.34, "pattern": "jimjam/zenana-coin-veil", "pat_mix": 0.28},
                {"color": "#edeae2", "metallic": 0.0, "roughness": 0.26},
                {"color": "#38221a", "metallic": 0.0, "roughness": 0.78, "emissive": "#ff6a22", "emissive_energy": 1.4},
            ],
            {
                "label": "Darmodhi's Carved Speckled Meerschaum Pipe",
                "hand": "L",
                "kind": "tool",
                "grip": "fist",
                "people": "jimjam",
                "culture_label": "Jimjam",
            },
        )
    )

    # -------------------------------------------------------------------------------------------------------
    # 7. `vth_assassin_curved_glaive` — Heavy Voth Pole-Glaive (~1.82 m, R, convex cutting edge +Z!)
    # -------------------------------------------------------------------------------------------------------
    m_gl = gnat.NativePropMesh()
    # Black iron-shod shaft (-0.85 .. +0.26 m) + ringed iron butt-ferrule
    m_gl.add_lathe(
        [(-0.850, 0.005), (-0.835, 0.020), (-0.775, 0.017), (-0.760, 0.0155)],
        n_seg=14, mat_slot=2,
    )
    m_gl.add_lathe(
        [(-0.760, 0.0155), (-0.300, 0.016), (0.000, 0.0165), (0.240, 0.018)],
        n_seg=14, mat_slot=3,
    )
    # Heavy spiral-ribbed black-iron socket collar (y = +0.23 .. +0.41 m, matching Image 8!)
    m_gl.add_lathe(
        [
            (0.230, 0.022), (0.255, 0.026), (0.295, 0.024),
            (0.350, 0.027), (0.395, 0.031), (0.415, 0.024),
        ],
        n_seg=16, scale_xz=(0.82, 1.18), mat_slot=2,
    )
    # Wide forward/upward-sweeping single-edged dark-damascus curved glaive blade (+0.35 .. +0.97 m, convex edge +Z!)
    m_gl.add_blade(
        [
            (0.355,  0.012, 0.056, 0.0075),
            (0.450,  0.026, 0.072, 0.0072),
            (0.580,  0.034, 0.078, 0.0066),
            (0.720,  0.024, 0.074, 0.0058),
            (0.855, -0.004, 0.054, 0.0046),
            (0.935, -0.032, 0.026, 0.0030),
            (0.970, -0.050, 0.003, 0.0012),
        ],
        mat_slot=0,
    )
    # Dark teal-damascus fuller spine overlay along -Z back of blade so +Z bevel shines like honed steel!
    m_gl.add_blade(
        [
            (0.365, -0.002, 0.032, 0.0082),
            (0.520,  0.010, 0.042, 0.0076),
            (0.690,  0.008, 0.038, 0.0066),
            (0.840, -0.014, 0.024, 0.0050),
        ],
        mat_slot=1,
    )
    props_out.append(
        export_native_prop_1k_glb(
            "vth_assassin_curved_glaive",
            m_gl,
            [
                {"color": "#bfc9cc", "metallic": 0.96, "roughness": 0.19, "relief": "watered_fluted"},
                {"color": "#263b3a", "metallic": 0.86, "roughness": 0.30, "pattern": "voth/ordinator-emerald-frieze", "pat_mix": 0.36},
                {"color": "#22272a", "metallic": 0.88, "roughness": 0.35, "relief": "kozane_lacquer"},
                {"color": "#1c1f21", "metallic": 0.15, "roughness": 0.56},
            ],
            {
                "label": "Voth Assassin's Dark-Damascus Curved Pole-Glaive",
                "hand": "R",
                "kind": "spear",
                "grip": "fist",
                "blade": [0.36, 0.97],
                "support": [0.0, -0.24, 0.0, 0.0, 0.16, 0.0],
                "people": "voth_arcologies",
                "culture_label": "Voth Arcologies",
            },
        )
    )

    return props_out


# ===========================================================================================================
# 3. CHARACTER 1: EGUARDO · IZIZ VETERAN QUEST-GIVER (`izani.npc_eguardo_iziz`)
# ===========================================================================================================

def build_eguardo_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "izani"
    items: List[Dict[str, Any]] = []

    p_coat = P(
        "egu_cream_coat", 0.06,
        bands=[B("bottom", 0.0, 0.34, "egu_triple_band", "egu_stripe_black", "egu_cream_coat", 0.92)],
        panels=[PN(0.02, 0.64, "egu_speckle", "egu_stripe_black", "egu_cream_coat", 0.85)],
        fabric="cloth.wool.fulled",
    )
    p_coat_plain = P(
        "egu_cream_coat", 0.06,
        panels=[PN(0.04, 0.96, "egu_speckle", "egu_stripe_black", "egu_cream_coat", 0.85)],
        fabric="cloth.wool.fulled",
    )
    p_lamellar = P(
        "egu_lamellar_steel", 0.05,
        panels=[PN(0.04, 0.96, "izp_lamellar", "egu_stripe_black", "egu_lamellar_steel", 0.38)],
        fabric="armor.lamellar.iron",
    )
    p_russet = P("egu_russet_scarf", 0.07, fabric="cloth.wool")
    p_epaulette = P(
        "egu_russet_boot", 0.05,
        panels=[PN(0.06, 0.94, "jjp_chevron", "egu_russet_dark", "egu_russet_boot", 0.45)],
        fabric="leather.cuir_bouilli",
    )
    p_sash = P(
        "egu_sash_brown", 0.06,
        panels=[PN(0.05, 0.95, "jjp_chevron", "egu_russet_boot", "egu_sash_brown", 0.50)],
        fabric="cloth.weave.twill",
    )
    p_gambeson = P("egu_gambeson_taupe", 0.06, fabric="cloth.quilted.channel")
    p_trouser = P("egu_trouser_umber", 0.07, fabric="cloth.wool")
    p_boot = P("egu_russet_boot", 0.05, fabric="leather.polished")
    p_strap = P("egu_russet_dark", 0.05, fabric="leather.cuir_bouilli")
    p_brass = P("egu_brass_buckle", 0.04, fabric="metal.brass")

    # 1. HEAD: Warm russet-terracotta neck-scarf tucked smoothly inside coat collar (generous spherical clearance!)
    scarf_ring = head_rings(f"egu_{s}_scarf_coil", -0.17, 0.03, 0.028, p_russet, n=36, rows=6)
    scarf_ring.no_conform = True
    items.append(
        _compile_hero_piece(
            cid,
            f"egu_{s}_veteran_scarf_collar",
            "Warm Russet-Terracotta Iziz Veteran Neck-Scarf",
            "head",
            [scarf_ring],
            covers_hair=False,
            covers_face=False,
        )
    )

    # 2. TORSO: Open-front speckled cream Iziz coat + russet laminar epaulettes + lamellar cuirass + 2 belly daggers!
    cuirass = torso_tube(
        f"egu_{s}_lamellar_trunk",
        core.TOP - 0.012,
        core.WAIST - 0.052,
        ease=0.022,
        paint=p_lamellar,
        n=48,
        rows=20,
    )
    # Wide speckled-cream coat sleeves flaring cleanly to mid-forearm (with triple black stripes & sage chevrons!)
    slvs: List[Part] = []
    for side_nm in (L, R):
        aj, ej, hj = J(side_nm + "Arm"), J(side_nm + "ForeArm"), J(side_nm + "Hand")
        slvs.append(
            limb_tube(
                f"egu_{s}_coat_slv_{side_nm[0]}",
                None, None, 0.028, p_coat,
                n=26, rows=10, ease_end=0.042, start_back=0.052,
                path=[aj, ej, ej + (hj - ej) * 0.64],
                bvh=core.BVH_A, rmax=0.148, role="sleeve", side=side_nm[0],
            )
        )
    lib.pre_expand_trunk_for_sleeves(cuirass, slvs)

    # Open-front speckled cream coat body wrapping back & left/right chest while leaving central lamellar exposed!
    R_ct, C_ct = 14, 34
    Q_ct = np.zeros((R_ct, C_ct, 3), dtype=np.float64)
    # Sweep from right front lapel (-148 deg) around back (0 deg) to left front lapel (+148 deg)
    angs_ct = np.linspace(math.radians(-148.0), math.radians(148.0), C_ct)
    t_surf = lib.dense_surface_pts([cuirass])
    for ri in range(R_ct):
        vf = ri / float(R_ct - 1)
        zz = (core.TOP - 0.020) * (1.0 - vf) + (core.WAIST - 0.045) * vf
        c_sp = spine_at(min(zz, core.TOP))
        zm = t_surf[np.abs(t_surf[:, 2] - zz) <= 0.024]
        for cj, an in enumerate(angs_ct):
            ux, uy = math.sin(an), math.cos(an)  # 0 = +Y back, ±pi = -Y front!
            r_host = 0.145
            if len(zm):
                dv = zm[:, :2] - c_sp[:2][None, :]
                dr = np.hypot(dv[:, 0], dv[:, 1])
                sec = (dv[:, 0] * ux + dv[:, 1] * uy) / np.maximum(dr, 1e-6) >= math.cos(0.28)
                if sec.any():
                    r_host = float(dr[sec].max())
            Q_ct[ri, cj] = [c_sp[0] + ux * (r_host + 0.012), c_sp[1] + uy * (r_host + 0.012), zz]
    coat_shell = _solidify_keep_fabric(
        f"egu_{s}_open_coat_shell",
        Q_ct,
        p_coat_plain,
        ref_origin=np.array([0.0, 0.0, core.CHEST]),
        thick=0.0046,
        rim_lip=0.0020,
        role="band",
    )

    lapel_collar = lib.proud_collar_shawl(f"egu_{s}_cream_collar", 0.106, p_coat_plain, [cuirass, coat_shell], drop=0.088, clearance=0.009)
    epaulettes = pf.forged_pauldrons(f"egu_{s}_russet_epaulettes", p_epaulette, trim_paint=p_strap, lames=4, haute_piece=False, ease=0.032, dr=0.011)
    for ep in epaulettes:
        ep.paint = dict(p_epaulette)

    sash = lib.proud_waist_belt(f"egu_{s}_chevron_sash", core.WAIST - 0.034, core.WAIST + 0.038, p_sash, [cuirass, coat_shell])
    fy_s = float(sash.P[:, :, 1].min())

    # Two sculpted daggers tucked diagonally across the belly above the chevron waist-sash (Image 5 left!)
    daggers: List[Part] = []
    for k_d, (p0_d, p1_d, p2_d) in enumerate((
        (np.array([-0.048, fy_s - 0.005, core.WAIST + 0.018]), np.array([0.018, fy_s - 0.014, core.WAIST + 0.095]), np.array([0.062, fy_s - 0.020, core.WAIST + 0.155])),
        (np.array([0.010, fy_s - 0.006, core.WAIST + 0.015]), np.array([0.065, fy_s - 0.014, core.WAIST + 0.080]), np.array([0.102, fy_s - 0.018, core.WAIST + 0.128])),
    )):
        dg_scab = lib.capped_tube(f"egu_{s}_dagger_scab_{k_d}", [p0_d, p1_d], 0.013, 0.015, p_strap, n=10)
        dg_scab.role = "band"
        dg_scab.no_conform = True
        dg_hilt = lib.capped_tube(f"egu_{s}_dagger_hilt_{k_d}", [p1_d, p2_d], 0.012, 0.015, p_brass, n=10)
        dg_hilt.role = "band"
        dg_hilt.no_conform = True
        daggers.extend([dg_scab, dg_hilt])

    # Hanging russet leather lapel tie-tassels on right chest
    tie_r = _strip(
        f"egu_{s}_coat_tie",
        [[-0.082, fy_s - 0.006, core.CHEST - 0.03], [-0.088, fy_s - 0.012, core.WAIST + 0.02], [-0.080, fy_s - 0.014, core.WAIST - 0.04]],
        [0.014, 0.016, 0.012],
        [0.0, -1.0, 0.0],
        p_russet,
    )

    torso_ent = _compile_hero_piece(
        cid,
        f"egu_{s}_iziz_coat_lamellar",
        "Speckled Cream Striped Iziz Coat, Lamellar Cuirass & Belly Daggers",
        "torso",
        [cuirass, *slvs, coat_shell, lapel_collar, *epaulettes, sash, *daggers, tie_r],
    )
    items.append(torso_ent)

    # 3. GLOVES: Ribbed grey-taupe gambeson inner sleeve cuffs emerging under wide cream coat sleeves
    glv_cuffs: List[Part] = []
    for side_nm in (L, R):
        cf = sleeve(f"egu_{s}_gamb_cuff_{side_nm[0]}", side_nm, p_gambeson, f0=0.52, f1=0.95, ease=0.012, flare=0.003, rows=8, n=26)
        cf.role = "cuff"
        cf.side = side_nm[0]
        glv_cuffs.append(cf)
    items.append(
        _compile_hero_piece(
            cid,
            f"egu_{s}_quilted_cuffs",
            "Ribbed Grey-Taupe Quilted Gambeson Inner Cuffs",
            "gloves",
            glv_cuffs,
        )
    )

    # 4. LEGS & 5. FEET: Open-front cream striped coat-skirts over lamellar tassets & umber trousers + 3-strap russet boots!
    tr_l, bt_f = lib.tucked_trousers_and_boots(
        f"egu_{s}_iziz_coat_skirts",
        f"egu_{s}_strapped_russet_boots",
        p_trouser,
        p_boot,
        p_boot,
        paint_cuff=p_strap,
        bag=0.026,
        boot_top=0.46,
    )
    tasset_skirt = pf.forged_pteruges_skirt(
        f"egu_{s}_lamellar_skirt",
        p_lamellar,
        p_trouser,
        metal_trim_paint=p_strap,
        z_bot=core.KNEE + 0.01,
        n_straps=10,
        with_tassets=False,
    )
    # Proud open-front lower cream coat-skirt wrapping sides & back with triple black stripes & sage chevrons!
    R_sk, C_sk = 13, 34
    Q_sk = np.zeros((R_sk, C_sk, 3), dtype=np.float64)
    angs_sk = np.linspace(math.radians(-152.0), math.radians(152.0), C_sk)
    leg_surf = lib.dense_surface_pts(tr_l + tasset_skirt)
    for ri in range(R_sk):
        vf = ri / float(R_sk - 1)
        zz = (core.WAIST - 0.018) * (1.0 - vf) + (core.KNEE - 0.035) * vf
        zm = leg_surf[np.abs(leg_surf[:, 2] - zz) <= 0.030]
        for cj, an in enumerate(angs_sk):
            ux, uy = math.sin(an), math.cos(an)
            r_h = 0.155 + 0.045 * vf
            if len(zm):
                dr = np.hypot(zm[:, 0], zm[:, 1])
                sec = (zm[:, 0] * ux + zm[:, 1] * uy) / np.maximum(dr, 1e-6) >= math.cos(0.30)
                if sec.any():
                    r_h = max(r_h, float(dr[sec].max()) + 0.014 + 0.018 * vf)
            Q_sk[ri, cj] = [ux * r_h, uy * r_h, zz]
    cream_skirt = _solidify_keep_fabric(
        f"egu_{s}_open_cream_skirt",
        Q_sk,
        p_coat,
        ref_origin=np.array([0.0, 0.0, core.CROTCH]),
        thick=0.0045,
        rim_lip=0.0018,
        role="drape",
    )
    items.append(
        _compile_hero_piece(
            cid,
            f"egu_{s}_iziz_coat_skirts",
            "Open-Front Striped Cream Iziz Coat-Skirts, Lamellar Tassets & Umber Trousers",
            "legs",
            tr_l + tasset_skirt + [cream_skirt],
            legged=True,
        )
    )

    # Add 3 horizontal buckled straps across each russet boot shin (Image 5 left!)
    boot_extras: List[Part] = []
    bt_surf = lib.dense_surface_pts(bt_f)
    for side_nm, sx_b in ((L, 1.0), (R, -1.0)):
        kj, aj_k = J(side_nm + "Leg"), J(side_nm + "Foot")
        for ks, fs in enumerate((0.58, 0.72, 0.86)):
            p_sh = kj + (aj_k - kj) * fs
            st = limb_tube(
                f"egu_{s}_boot_strap_{side_nm[0]}_{ks}",
                None, None, 0.016, p_strap,
                n=22, rows=3, path=[p_sh + np.array([0.0, 0.0, 0.011]), p_sh - np.array([0.0, 0.0, 0.011])],
                bvh=core.BVH, role="band", side=side_nm[0],
            )
            st.no_conform = True
            boot_extras.append(st)
            near_b = bt_surf[(np.sign(bt_surf[:, 0]) == sx_b) & (np.abs(bt_surf[:, 2] - p_sh[2]) <= 0.018)]
            fy_bk = float(near_b[:, 1].min()) - 0.006 if len(near_b) else (float(p_sh[1]) - 0.062)
            bk = rosette(
                f"egu_{s}_boot_bkl_{side_nm[0]}_{ks}",
                np.array([float(p_sh[0]) + sx_b * 0.012, fy_bk, float(p_sh[2])]),
                np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
                0.014, p_brass, n=4, thick=0.008,
            )
            bk.role = "band"
            bk.no_conform = True
            boot_extras.append(bk)

    items.append(
        _compile_hero_piece(
            cid,
            f"egu_{s}_strapped_russet_boots",
            "Three-Strap Buckled Russet Leather Iziz Veteran Boots",
            "feet",
            bt_f + boot_extras,
        )
    )
    return items


# ===========================================================================================================
# 4. CHARACTER 2: VIZELIA · IZIZ MIRROR-CUIRASS QUEST-GIVER (`izani.npc_vizelia_iziz`)
# ===========================================================================================================

def build_vizelia_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "izani"
    items: List[Dict[str, Any]] = []

    p_terra = P(
        "viz_terracotta", 0.06,
        bands=[B("bottom", 0.0, 0.28, "izp_scroll", "viz_cream_scroll", "viz_terracotta", 0.72)],
        fabric="cloth.cotton.coarse",
    )
    p_terra_plain = P("viz_terracotta", 0.06, fabric="cloth.cotton.coarse")
    p_plum_lame = P(
        "viz_plum_lame", 0.05,
        panels=[PN(0.05, 0.95, "izp_lamellar", "viz_wrap_dark", "viz_plum_lame", 0.32)],
        fabric="armor.lamellar.urushi",
    )
    p_maille = P("viz_maille_iron", 0.04, fabric="armor.scale.squamata")
    p_mirror = P(
        "viz_mirror_brass", 0.03,
        bands=[B("bottom", 0.0, 0.22, "izp_gilt", "viz_brass_deep", "viz_mirror_brass", 0.24)],
        fabric="metal.brass",
    )
    p_brass_lame = P(
        "viz_mirror_brass", 0.04,
        panels=[PN(0.05, 0.95, "izp_lamellar", "viz_brass_deep", "viz_mirror_brass", 0.26)],
        fabric="armor.lamellar.bronze",
    )
    p_lthr = P("viz_leather_brown", 0.06, fabric="leather.cuir_bouilli")
    p_wrap = P("viz_wrap_dark", 0.07, fabric="cloth.weave.twill")
    p_plum_pants = P("viz_dusty_plum", 0.07, fabric="cloth.wool")
    p_hand = P("viz_hand_wrap", 0.06, fabric="cloth.cotton.muslin")
    p_shoe = P("viz_shoe_tan", 0.05, fabric="leather.polished")
    p_jade = P("viz_jade_sea", 0.02, fabric="stone.ammolite.opalshell")

    # 1. HEAD: Twin carved sea-green jade hoop earrings & upper-ear cuffs (`no_conform=True`)
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    head_v = core.CO[core.CO[:, 2] >= float(core.NECK[2])]

    h_parts: List[Part] = []
    for sgn, tag in ((-1.0, "R"), (1.0, "L")):
        q_lobe = a_mid + up * (0.33 * h_sp) + left * (sgn * 0.094) + fwd * 0.008
        ear_pt = head_v[int(np.argmin(np.linalg.norm(head_v - q_lobe[None, :], axis=1)))].copy()
        # Carved sea-green jade torus hoop hanging cleanly below earlobe
        hoop_pts = []
        c_hp = ear_pt - up * 0.015 + left * (sgn * 0.004)
        for kh in range(13):
            th = 2.0 * math.pi * kh / 12.0
            hoop_pts.append(c_hp + up * (0.013 * math.cos(th)) + fwd * (0.013 * math.sin(th)))
        hoop = horn(f"viz_{s}_jade_hoop_{tag}", hoop_pts, 0.0038, 0.0038, p_jade, n=8, rows=13, rigid_joint="Head")
        hoop.no_conform = True
        h_parts.append(hoop)
        # 2 small jade/brass helix ear-cuffs along upper pinna
        for kc, du in enumerate((0.016, 0.030)):
            cf_e = rosette(
                f"viz_{s}_ear_cuff_{tag}_{kc}",
                ear_pt + up * du + left * (sgn * 0.005) - fwd * 0.006,
                left * sgn, fwd, 0.0055, p_jade if kc == 0 else p_mirror, n=8, thick=0.004, rigid_joint="Head",
            )
            cf_e.no_conform = True
            h_parts.append(cf_e)

    items.append(
        _compile_hero_piece(
            cid,
            f"viz_{s}_jade_hoop_earrings",
            "Carved Sea-Green Jade Hoop Earrings & Helix Ear-Cuffs",
            "head",
            h_parts,
            covers_hair=False,
            covers_face=False,
        )
    )

    # 2. TORSO: Terracotta tunic + plum-taupe laminar shoulder-guards + maille backing + char-aina mirror-disc!
    tunic = torso_tube(
        f"viz_{s}_terra_tunic",
        core.TOP - 0.012,
        core.WAIST - 0.052,
        ease=0.020,
        paint=p_terra_plain,
        n=48,
        rows=20,
    )
    slvs = lib.tapered_sleeves(f"viz_{s}_terra_slv", p_terra_plain, end="wrist", ease=0.016, ease_end=0.0076)
    lib.pre_expand_trunk_for_sleeves(tunic, slvs)

    collar = lib.proud_collar_shawl(f"viz_{s}_plum_collar", 0.096, p_plum_lame, [tunic], drop=0.072, clearance=0.009)
    pauldrons = pf.forged_pauldrons(f"viz_{s}_plum_pauldrons", p_plum_lame, trim_paint=p_lthr, lames=4, haute_piece=False, ease=0.028, dr=0.0115)
    for pd_p in pauldrons:
        pd_p.paint = dict(p_plum_lame)

    # Scale/maille upper-chest backing + square brass backing plate smoothly bridging sternum valley!
    R_bp, C_bp = 9, 11
    Q_bp = np.zeros((R_bp, C_bp, 3), dtype=np.float64)
    t_dense = lib.dense_surface_pts([tunic])
    fy_chest = float(t_dense[np.abs(t_dense[:, 2] - core.CHEST) <= 0.04, 1].min())
    for ri in range(R_bp):
        vf = ri / float(R_bp - 1)
        zz = (core.SHOULDER - 0.015) * (1.0 - vf) + (core.WAIST + 0.045) * vf
        for cj in range(C_bp):
            uf = (cj / float(C_bp - 1)) * 2.0 - 1.0
            xx = uf * 0.098
            arch_y = fy_chest - 0.010 + 0.018 * (uf * uf) + 0.006 * vf
            Q_bp[ri, cj] = [xx, arch_y, zz]
    sq_plate = _solidify_keep_fabric(
        f"viz_{s}_square_backing",
        Q_bp,
        p_brass_lame,
        ref_origin=np.array([0.0, 0.0, core.CHEST]),
        thick=0.0045,
        rim_lip=0.0018,
        role="band",
    )

    # Studded leather shoulder harness straps flanking the mirror plate
    harness_parts: List[Part] = []
    for sx_h, tag_h in ((-1.0, "R"), (1.0, "L")):
        st_pts = [
            [sx_h * 0.088, fy_chest + 0.024, core.TOP - 0.024],
            [sx_h * 0.086, fy_chest - 0.012, core.CHEST + 0.032],
            [sx_h * 0.082, fy_chest - 0.014, core.WAIST + 0.048],
        ]
        harness_parts.append(_strip(f"viz_{s}_harness_{tag_h}", st_pts, [0.034, 0.034, 0.030], [0.0, -1.0, 0.0], p_lthr))

    # Signature large circular brass/gilded *char-aina* / *krug* mirror-disc chest plate + central domed boss!
    zc_m = core.CHEST - 0.004
    yc_m = fy_chest - 0.017
    mirror_outer = rosette(
        f"viz_{s}_char_aina_disc",
        np.array([0.0, yc_m, zc_m]),
        np.array([0.0, -1.0, 0.0]),
        np.array([1.0, 0.0, 0.0]),
        0.094, p_mirror, n=24, thick=0.012,
    )
    mirror_outer.role = "band"
    mirror_outer.no_conform = True
    mirror_ring = rosette(
        f"viz_{s}_char_aina_ring",
        np.array([0.0, yc_m - 0.006, zc_m]),
        np.array([0.0, -1.0, 0.0]),
        np.array([1.0, 0.0, 0.0]),
        0.062, p_brass_lame, n=20, thick=0.010,
    )
    mirror_ring.role = "band"
    mirror_ring.no_conform = True
    mirror_boss = blob(
        f"viz_{s}_char_aina_boss",
        np.array([0.0, yc_m - 0.013, zc_m]),
        (0.032, 0.018, 0.032),
        p_mirror, n=16, rows=7, role="band",
    )
    mirror_boss.no_conform = True

    # Multi-corded brown leather & terracotta waist-belt
    belt = lib.proud_waist_belt(f"viz_{s}_corded_belt", core.WAIST - 0.032, core.WAIST + 0.042, p_lthr, [tunic, sq_plate])

    items.append(
        _compile_hero_piece(
            cid,
            f"viz_{s}_char_aina_mirror_panoply",
            "Gilded Char-Aina Mirror-Disc Cuirass, Plum Laminar Pauldrons & Terracotta Tunic",
            "torso",
            [tunic, *slvs, collar, *pauldrons, sq_plate, *harness_parts, mirror_outer, mirror_ring, mirror_boss, belt],
        )
    )

    # 3. GLOVES: Brown leather forearm bracers with brass rivet-studs & cord lacing over cream fingerless wraps!
    glv_v = list(full_gloves(f"viz_{s}_wraps", p_lthr, p_hand, finger_paint=p_hand, f0=0.34, ease=0.013, knuckle_paint=p_hand, ring_paint=p_mirror))
    for side_nm, sx_g in ((L, 1.0), (R, -1.0)):
        ej, hj = J(side_nm + "ForeArm"), J(side_nm + "Hand")
        for kr, fr in enumerate((0.46, 0.62, 0.78)):
            pr_v = ej + (hj - ej) * fr
            stud = rosette(
                f"viz_{s}_bracer_stud_{side_nm[0]}_{kr}",
                pr_v + np.array([sx_g * 0.036, -0.018, 0.0]),
                np.array([sx_g, -0.5, 0.0]), np.array([0.0, 0.0, 1.0]),
                0.0085, p_mirror, n=8, thick=0.006,
            )
            stud.role = "cuff"
            stud.side = side_nm[0]
            stud.no_conform = True
            glv_v.append(stud)
    items.append(
        _compile_hero_piece(
            cid,
            f"viz_{s}_studded_bracers_wraps",
            "Brass-Studded Leather Forearm Bracers & Cream Fingerless Hand-Wraps",
            "gloves",
            glv_v,
        )
    )

    # 4. LEGS & 5. FEET: Asymmetric diagonal terracotta scroll-skirt + rectangular brass laminar groin-apron + plum trousers!
    tr_v, bt_v = lib.tucked_trousers_and_boots(
        f"viz_{s}_brass_apron_terracotta_skirt",
        f"viz_{s}_cross_wrapped_boots",
        p_plum_pants,
        p_shoe,
        p_wrap,
        paint_cuff=p_wrap,
        bag=0.034,
        boot_top=0.44,
    )
    # Asymmetric diagonal-hem terracotta tunic-skirt (shorter on right -X, sweeping past knee on left +X, Image 5 right!)
    R_vs, C_vs = 14, 38
    Q_vs = np.zeros((R_vs, C_vs, 3), dtype=np.float64)
    angs_vs = np.linspace(0.0, 2.0 * math.pi, C_vs, endpoint=False)
    tr_surf = lib.dense_surface_pts(tr_v)
    for ri in range(R_vs):
        vf = ri / float(R_vs - 1)
        for cj, an in enumerate(angs_vs):
            ux, uy = math.sin(an), math.cos(an)
            # Diagonal hem: left (+X, ux=+1) drops to ANKLE + 0.16; right (-X, ux=-1) sits near KNEE + 0.04!
            z_hem_ang = (core.KNEE - 0.02) - 0.095 * ux
            zz = (core.WAIST - 0.016) * (1.0 - vf) + z_hem_ang * vf
            zm = tr_surf[np.abs(tr_surf[:, 2] - zz) <= 0.030]
            r_h = 0.150 + 0.052 * vf
            if len(zm):
                dr = np.hypot(zm[:, 0], zm[:, 1])
                sec = (zm[:, 0] * ux + zm[:, 1] * uy) / np.maximum(dr, 1e-6) >= math.cos(0.30)
                if sec.any():
                    r_h = max(r_h, float(dr[sec].max()) + 0.014 + 0.020 * vf)
            Q_vs[ri, cj] = [ux * r_h, uy * r_h, zz]
    asym_skirt = Part(f"viz_{s}_asym_terra_skirt", Q_vs, True, ["body"] * R_vs, p_terra, role="drape")
    asym_skirt.no_conform = True

    # Rectangular horizontal-lame brass laminar groin-apron at center-front + hanging leather belt-tongue!
    R_ap, C_ap = 12, 11
    Q_ap = np.zeros((R_ap, C_ap, 3), dtype=np.float64)
    for ri in range(R_ap):
        vf = ri / float(R_ap - 1)
        zz = (core.WAIST - 0.014) * (1.0 - vf) + (core.KNEE + 0.020) * vf
        step_y = -0.003 * ((ri * 5) % 3 == 0)
        for cj in range(C_ap):
            uf = (cj / float(C_ap - 1)) * 2.0 - 1.0
            xx = uf * 0.088
            pa, _ = lib.anchor_on_part([asym_skirt], [xx, -0.22, zz], sink=-0.010)
            Q_ap[ri, cj] = [xx, float(pa[1]) + step_y, zz]
    brass_apron = _solidify_keep_fabric(
        f"viz_{s}_brass_groin_apron",
        Q_ap,
        p_brass_lame,
        ref_origin=np.array([0.0, 0.0, core.CROTCH]),
        thick=0.0045,
        rim_lip=0.0018,
        role="drape",
    )
    belt_tongue = _strip(
        f"viz_{s}_belt_tongue",
        [
            [-0.022, float(Q_ap[0, 5, 1]) - 0.007, core.WAIST - 0.020],
            [-0.026, float(Q_ap[6, 5, 1]) - 0.009, core.CROTCH - 0.040],
            [-0.024, float(Q_ap[-1, 5, 1]) - 0.010, core.KNEE - 0.010],
        ],
        [0.020, 0.018, 0.015],
        [0.0, -1.0, 0.0],
        p_lthr,
        role="drape",
    )

    items.append(
        _compile_hero_piece(
            cid,
            f"viz_{s}_brass_apron_terracotta_skirt",
            "Brass Laminar Groin-Apron, Asymmetric Scroll-Bordered Terracotta Skirt & Plum Trousers",
            "legs",
            tr_v + [asym_skirt, brass_apron, belt_tongue],
            legged=True,
        )
    )

    # Cross-gartered dark brown shin-wraps over tan leather ankle shoes
    wrap_rings: List[Part] = []
    for side_nm in (L, R):
        kj, aj_k = J(side_nm + "Leg"), J(side_nm + "Foot")
        for kw, fw in enumerate((0.60, 0.72, 0.84)):
            pw = kj + (aj_k - kj) * fw
            wr = limb_tube(
                f"viz_{s}_xwrap_{side_nm[0]}_{kw}",
                None, None, 0.014, p_lthr,
                n=22, rows=3, path=[pw + np.array([0.0, 0.0, 0.014]), pw - np.array([0.0, 0.0, 0.014])],
                bvh=core.BVH, role="band", side=side_nm[0],
            )
            wr.no_conform = True
            wrap_rings.append(wr)
    items.append(
        _compile_hero_piece(
            cid,
            f"viz_{s}_cross_wrapped_boots",
            "Dark Cross-Gartered Shin-Wraps & Tan Leather Iziz Shoes",
            "feet",
            bt_v + wrap_rings,
        )
    )
    return items


# ===========================================================================================================
# 5. CHARACTER 3: HENRIX · GAULISH-TALOVOLCI LONGBOWMAN (`talovolci.pc_henrix_talovolci`)
# ===========================================================================================================

def build_henrix_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "talovolci"
    items: List[Dict[str, Any]] = []

    p_fur = P("hnx_fur_sable", 0.08, fabric="fur.sable.sheared")
    p_hair_silv = P(
        "hnx_silver_blonde", 0.07,
        bands=[B("bottom", 0.0, 0.35, "tlp_ogham", "hnx_silver_slate", "hnx_silver_blonde", 0.35)],
        fabric="fur.wolf",
    )
    p_gold = P(
        "hnx_gaul_gold", 0.04,
        panels=[PN(0.05, 0.95, "tlp_triskele", "hnx_silver_blonde", "hnx_gaul_gold", 0.28)],
        fabric="metal.gold",
    )
    p_feather = P(
        "hnx_silver_blonde", 0.06,
        panels=[PN(0.02, 0.98, "hnx_hawk_feather", "hnx_pouch_brown", "hnx_silver_blonde", 0.92)],
        fabric="plumage.feathers.raptor",
    )
    p_indigo = P(
        "hnx_gaul_indigo", 0.06,
        bands=[B("bottom", 0.0, 0.42, "hnx_gaul_triangles", "hnx_gaul_gold", "hnx_gaul_indigo", 0.92)],
        panels=[PN(0.04, 0.56, "tlp_triskele", "hnx_scarf_slate", "hnx_gaul_indigo", 0.16)],
        fabric="cloth.wool.fulled",
    )
    p_scarf = P(
        "hnx_scarf_slate", 0.07,
        panels=[PN(0.02, 0.98, "hnx_scarf_stripe", "hnx_scarf_navy", "hnx_scarf_slate", 0.90)],
        fabric="cloth.wool",
    )
    p_taupe = P("hnx_taupe_wool", 0.07, fabric="cloth.wool")
    p_crimson = P("hnx_crimson_cuff", 0.05, fabric="leather.cuir_bouilli")
    p_braccae = P(
        "hnx_braccae_taupe", 0.07,
        panels=[PN(0.02, 0.98, "tlp_tartan", "hnx_braccae_check", "hnx_braccae_taupe", 0.52)],
        fabric="cloth.wool",
    )
    p_quiver = P("hnx_quiver_tan", 0.05, fabric="leather.cuir_bouilli")
    p_pouch = P("hnx_pouch_brown", 0.06, fabric="leather.buckskin")
    p_boot = P("hnx_boot_ochre", 0.06, fabric="leather.buckskin")
    p_wrap = P("hnx_leg_wrap", 0.07, fabric="cloth.wool")
    p_fletch = P("hnx_fletch_ochre", 0.06, fabric="plumage.feathers.raptor")
    p_steel = P("hnx_axe_steel", 0.04, fabric="metal.steel.hammered")

    # 1. HEAD (`hnx_{s}_gaulish_fur_cap_mustache`, `covers_hair=True, covers_face=False`):
    #    Dark sable/bear-fur cap + gold La Tène penannular brooch + long barred hawk feather + silver-streaked hair + handlebar mustache!
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    cap_bowl = pf.forged_skull_bowl(f"hnx_{s}_fur_bowl", p_fur, f_brow=0.64, f_low=-0.06, high=1.18, ease=0.022)
    cap_bowl.paint = dict(p_fur)
    _tag_pbr(cap_bowl, fur="plush")
    fur_cuff = crown_band(f"hnx_{s}_fur_rim", p_fur, f0=0.60, f1=0.82, ease=0.026, flare=0.014, rows=6, n=38)
    fur_cuff.no_conform = True
    _tag_pbr(fur_cuff, fur="plush")

    # Gold La Tène crescent/penannular brooch on left side of cap + long sweeping barred hawk feather!
    brooch_c = a_mid + up * (0.74 * h_sp) + left * 0.098 + bk * 0.018
    brooch = rosette(f"hnx_{s}_latene_brooch", brooch_c, left * 0.85 + up * 0.35, fwd, 0.024, p_gold, n=14, thick=0.009, rigid_joint="Head")
    brooch.no_conform = True
    feather = _strip(
        f"hnx_{s}_hawk_feather",
        [
            brooch_c + up * 0.010,
            brooch_c + up * 0.068 + bk * 0.065 + left * 0.012,
            brooch_c + up * 0.122 + bk * 0.145 + left * 0.020,
            brooch_c + up * 0.155 + bk * 0.215 + left * 0.024,
        ],
        [0.012, 0.044, 0.048, 0.018],
        left * 0.85 - fwd * 0.35,
        p_feather,
        rigid_joint="Head",
        thick=0.0032,
    )

    # Silver-streaked hair peeking beneath cap rim at brow, temples & nape (keeps eyes & face 100% open!)
    hair_peeks: List[Part] = []
    brow_peek = _strip(
        f"hnx_{s}_brow_tuft",
        [
            _outside_in_head_pt(a_mid + up * (0.61 * h_sp), fwd * 0.92 + left * 0.28, 0.014),
            _outside_in_head_pt(a_mid + up * (0.58 * h_sp), fwd * 0.96 + left * 0.08, 0.015),
            _outside_in_head_pt(a_mid + up * (0.55 * h_sp), fwd * 0.98 - left * 0.12, 0.016),
        ],
        [0.020, 0.024, 0.012],
        fwd,
        p_hair_silv,
        rigid_joint="Head",
    )
    hair_peeks.append(brow_peek)
    for sgn_t, tag_t in ((-1.0, "R"), (1.0, "L")):
        nape_lock = _strip(
            f"hnx_{s}_nape_hair_{tag_t}",
            [
                _outside_in_head_pt(a_mid + up * (0.30 * h_sp), bk * 0.80 + left * (sgn_t * 0.55), 0.014),
                _outside_in_head_pt(a_mid + up * (0.10 * h_sp), bk * 0.82 + left * (sgn_t * 0.50), 0.016),
                _outside_in_head_pt(a_mid - up * (0.06 * h_sp), bk * 0.85 + left * (sgn_t * 0.44), 0.018),
            ],
            [0.032, 0.036, 0.022],
            bk + left * (sgn_t * 0.4),
            p_hair_silv,
            rigid_joint="Head",
        )
        hair_peeks.append(nape_lock)

    # Magnificent sweeping silver-blonde Gaulish handlebar mustache (`no_conform=True`, outside-in facial clearance!)
    stache_parts: List[Part] = []
    if s == "m":
        c_lip = a_mid + up * (0.175 * h_sp)
        p_mid_st = _outside_in_head_pt(c_lip, fwd, 0.008)
        for sgn_m, tag_m in ((-1.0, "R"), (1.0, "L")):
            m_pts = [
                p_mid_st - up * 0.002,
                _outside_in_head_pt(c_lip - up * 0.006, fwd * 0.92 + left * (sgn_m * 0.26), 0.011),
                _outside_in_head_pt(c_lip - up * 0.016, fwd * 0.78 + left * (sgn_m * 0.52), 0.015),
                _outside_in_head_pt(c_lip - up * 0.008, fwd * 0.65 + left * (sgn_m * 0.68), 0.022),
            ]
            st_pt = horn(
                f"hnx_{s}_gaul_stache_{tag_m}",
                m_pts, 0.0115, 0.0045, p_hair_silv, n=10, rows=9, rigid_joint="Head",
            )
            st_pt.no_conform = True
            stache_parts.append(st_pt)

    items.append(
        _compile_hero_piece(
            cid,
            f"hnx_{s}_gaulish_fur_cap_mustache",
            "Sable-Fur Gaulish Hunter's Cap, La Tène Hawk-Feather Brooch & Handlebar Mustache",
            "head",
            [cap_bowl, fur_cuff, brooch, feather, *hair_peeks, *stache_parts],
            covers_hair=True,
            covers_face=False,
        )
    )

    # 2. TORSO (`hnx_{s}_gaulish_torc_tartan_tunic`):
    #    Braided golden Gaulish neck-torc + blue-slate striped scarf + indigo triangle-woven Gaulish surcoat + chest cloak-rings + belt pouches!
    tunic_h = torso_tube(
        f"hnx_{s}_indigo_tunic",
        core.TOP - 0.012,
        core.WAIST - 0.052,
        ease=0.022,
        paint=p_indigo,
        n=48,
        rows=20,
    )
    # Long taupe wool undersleeves + wide flared mid-arm indigo Gaulish triangle-woven oversleeves!
    under_slvs = lib.tapered_sleeves(f"hnx_{s}_taupe_slv", p_taupe, end="wrist", ease=0.015, ease_end=0.0076)
    over_slvs: List[Part] = []
    for side_nm in (L, R):
        aj, ej = J(side_nm + "Arm"), J(side_nm + "ForeArm")
        ov = limb_tube(
            f"hnx_{s}_gaul_ovslv_{side_nm[0]}",
            None, None, 0.028, p_indigo,
            n=26, rows=8, ease_end=0.048, start_back=0.045,
            path=[aj, aj + (ej - aj) * 1.06],
            bvh=core.BVH_A, rmax=0.145, role="sleeve", side=side_nm[0],
        )
        over_slvs.append(ov)
    lib.pre_expand_trunk_for_sleeves(tunic_h, under_slvs + over_slvs)

    # Blue-and-slate striped wool neck-scarf + heavy braided golden Gaulish neck-torc with spherical buffer-terminals!
    scarf_h = lib.proud_collar_shawl(f"hnx_{s}_striped_scarf", 0.112, p_scarf, [tunic_h], drop=0.088, clearance=0.011)
    t_dense_h = lib.dense_surface_pts([tunic_h])
    z_torc = core.TOP - 0.036
    c_tc = spine_at(z_torc)
    torc_pts = []
    for kt in range(15):
        # Open-front C-torc from -142 deg around neck to +142 deg, terminals at front throat!
        an_t = math.radians(-148.0 + 296.0 * kt / 14.0)
        ux, uy = math.sin(an_t), math.cos(an_t)
        torc_pts.append([c_tc[0] + ux * 0.082, c_tc[1] + uy * 0.086 - 0.012, z_torc - 0.018 * (1.0 - uy) * 0.5])
    torc_arc = horn(f"hnx_{s}_gold_torc", torc_pts, 0.0085, 0.0085, p_gold, n=10, rows=15, role="band")
    torc_arc.no_conform = True
    term_l = blob(f"hnx_{s}_torc_term_l", np.asarray(torc_pts[-1]), (0.014, 0.014, 0.014), p_gold, n=10, rows=5, role="band")
    term_r = blob(f"hnx_{s}_torc_term_r", np.asarray(torc_pts[0]), (0.014, 0.014, 0.014), p_gold, n=10, rows=5, role="band")
    term_l.no_conform = True
    term_r.no_conform = True

    # Twin gold penannular cloak-rings on upper chest (Image 6!)
    fy_ch_h = float(t_dense_h[np.abs(t_dense_h[:, 2] - core.CHEST) <= 0.04, 1].min())
    cloak_rings: List[Part] = []
    for sx_r, tag_r in ((-1.0, "R"), (1.0, "L")):
        cr = rosette(
            f"hnx_{s}_cloak_ring_{tag_r}",
            np.array([sx_r * 0.068, fy_ch_h - 0.009, core.CHEST + 0.042]),
            np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]),
            0.019, p_gold, n=14, thick=0.007,
        )
        cr.role = "band"
        cr.no_conform = True
        cloak_rings.append(cr)

    # Leather waist-belt hung with 3 stitched archer utility pouches!
    belt_h = lib.proud_waist_belt(f"hnx_{s}_pouch_belt", core.WAIST - 0.026, core.WAIST + 0.032, p_pouch, [tunic_h])
    pouches_h: List[Part] = []
    for kp, an_p in enumerate((math.radians(115.0), math.radians(82.0), math.radians(-98.0))):
        ux_p, uy_p = math.sin(an_p), math.cos(an_p)
        pch = blob(
            f"hnx_{s}_belt_pouch_{kp}",
            np.array([ux_p * 0.165, uy_p * 0.135, core.WAIST - 0.028]),
            (0.028, 0.036, 0.046),
            p_pouch, n=12, rows=6, role="band",
        )
        pch.no_conform = True
        pouches_h.append(pch)

    items.append(
        _compile_hero_piece(
            cid,
            f"hnx_{s}_gaulish_torc_tartan_tunic",
            "Golden Gaulish Neck-Torc, Striped Scarf & Triangle-Woven Indigo Tunic",
            "torso",
            [tunic_h, *under_slvs, *over_slvs, scarf_h, torc_arc, term_l, term_r, *cloak_rings, belt_h, *pouches_h],
        )
    )

    # 3. GLOVES (`hnx_{s}_archer_cuffs`): Taupe wool sleeve cuffs with crimson leather archer wrist-guards!
    glv_h: List[Part] = []
    for side_nm in (L, R):
        cf_t = sleeve(f"hnx_{s}_taupe_cuff_{side_nm[0]}", side_nm, p_taupe, f0=0.52, f1=0.88, ease=0.012, flare=0.004, rows=6, n=24)
        cf_t.role = "cuff"
        cf_t.side = side_nm[0]
        cf_r = sleeve(f"hnx_{s}_crimson_guard_{side_nm[0]}", side_nm, p_crimson, f0=0.72, f1=0.95, ease=0.015, flare=0.002, rows=5, n=24)
        cf_r.role = "cuff"
        cf_r.side = side_nm[0]
        glv_h.extend([cf_t, cf_r])
    items.append(
        _compile_hero_piece(
            cid,
            f"hnx_{s}_archer_cuffs",
            "Taupe Wool Cuffs & Crimson Leather Gaulish Archer Wrist-Guards",
            "gloves",
            glv_h,
        )
    )

    # 4. LEGS (`hnx_{s}_gaulish_braccae_quiver`, `legged=True`) & 5. FEET (`hnx_{s}_cuffed_leather_boots`):
    tr_h, bt_h = lib.tucked_trousers_and_boots(
        f"hnx_{s}_gaulish_braccae_quiver",
        f"hnx_{s}_cuffed_leather_boots",
        p_braccae,
        p_boot,
        p_wrap,
        paint_cuff=p_boot,
        bag=0.038,
        boot_top=0.40,
    )
    skirt_h = pf.forged_pteruges_skirt(
        f"hnx_{s}_indigo_skirt",
        p_indigo,
        p_braccae,
        metal_trim_paint=p_gold,
        z_bot=core.KNEE + 0.02,
        n_straps=8,
        with_tassets=False,
    )
    for sk_p in skirt_h:
        sk_p.paint = dict(p_indigo)

    # Stitched tan leather horizontal hip-quiver packed with 6 fletched arrows on left hip (+X, Image 6!)
    lx_hip = 0.178
    q_front = np.array([lx_hip, -0.095, core.CROTCH + 0.005], dtype=np.float64)
    q_mid = np.array([lx_hip + 0.012, 0.025, core.WAIST - 0.045], dtype=np.float64)
    q_back = np.array([lx_hip + 0.016, 0.155, core.WAIST - 0.005], dtype=np.float64)
    hip_quiver = lib.capped_tube(f"hnx_{s}_hip_quiver", [q_front, q_mid, q_back], 0.034, 0.040, p_quiver, n=14)
    hip_quiver.role = "band"
    hip_quiver.no_conform = True
    q_axis = (q_back - q_front) / max(float(np.linalg.norm(q_back - q_front)), 1e-8)
    arrows_h: List[Part] = []
    for ka in range(6):
        ang_a = 2.0 * math.pi * ka / 6.0
        off_a = np.array([0.012 * math.cos(ang_a), 0.0, 0.014 * math.sin(ang_a)], dtype=np.float64)
        ar = lib.capped_tube(f"hnx_{s}_quiv_arr_{ka}", [q_back - q_axis * 0.03 + off_a, q_back + q_axis * 0.11 + off_a], 0.0055, 0.0095, p_fletch, n=8)
        ar.role = "band"
        ar.no_conform = True
        arrows_h.append(ar)

    # Tucked bearded Gaulish hand-axe at front-left hip (Image 6!)
    ax_haft = lib.capped_tube(
        f"hnx_{s}_hip_axe_haft",
        [[0.125, -0.135, core.WAIST + 0.015], [0.065, -0.165, core.CROTCH + 0.035]],
        0.011, 0.012, p_pouch, n=8,
    )
    ax_haft.role = "band"
    ax_haft.no_conform = True
    ax_blade = _strip(
        f"hnx_{s}_hip_axe_head",
        [[0.088, -0.155, core.CROTCH + 0.055], [0.055, -0.178, core.CROTCH + 0.025], [0.032, -0.185, core.CROTCH - 0.015]],
        [0.026, 0.052, 0.064],
        [0.5, -0.85, 0.0],
        p_steel,
        thick=0.008,
    )

    items.append(
        _compile_hero_piece(
            cid,
            f"hnx_{s}_gaulish_braccae_quiver",
            "Checkered Gaulish Braccae, Chevron Tunic-Skirts, Hip-Quiver & Bearded Hand-Axe",
            "legs",
            tr_h + skirt_h + [hip_quiver, *arrows_h, ax_haft, ax_blade],
            legged=True,
        )
    )

    # Fold-over cuffed tan-ochre stitched leather Gaulish boots over cream leg-wraps
    fold_cuffs: List[Part] = []
    for side_nm in (L, R):
        kj, aj_k = J(side_nm + "Leg"), J(side_nm + "Foot")
        pc = kj + (aj_k - kj) * 0.56
        fc = limb_tube(
            f"hnx_{s}_boot_fold_{side_nm[0]}",
            None, None, 0.022, p_boot,
            n=22, rows=5, ease_end=0.015,
            path=[pc + np.array([0.0, 0.0, 0.032]), pc - np.array([0.0, 0.0, 0.034])],
            bvh=core.BVH, role="band", side=side_nm[0],
        )
        fc.no_conform = True
        fold_cuffs.append(fc)

    items.append(
        _compile_hero_piece(
            cid,
            f"hnx_{s}_cuffed_leather_boots",
            "Fold-Over Cuffed Tan-Ochre Stitched Gaulish Boots & Cream Leg-Wraps",
            "feet",
            bt_h + fold_cuffs,
        )
    )
    return items


# ===========================================================================================================
# 6. CHARACTER 4: DARMODHI · JIMJAM TWIN-SPEAR MERCENARY (`jimjam.pc_darmodhi_jimjam`)
# ===========================================================================================================

def build_darmodhi_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "jimjam"
    items: List[Dict[str, Any]] = []

    p_steel = P("drm_kettle_steel", 0.04, fabric="metal.steel.hammered")
    p_beard = P("drm_beard_brown", 0.08, fabric="fur.wolf")
    p_scarf = P(
        "drm_salmon_scarf", 0.06,
        bands=[B("bottom", 0.0, 0.25, "jjp_stole", "drm_salmon_stripe", "drm_salmon_scarf", 0.45)],
        fabric="cloth.wool",
    )
    p_crimson = P(
        "drm_crimson_surcoat", 0.06,
        bands=[B("bottom", 0.0, 0.24, "jjp_diamond", "drm_lacing_dark", "drm_crimson_surcoat", 0.45)],
        fabric="cloth.wool.fulled",
    )
    p_lacing = P("drm_lacing_dark", 0.05, fabric="leather.cuir_bouilli")
    p_lilac = P(
        "drm_lilac_tunic", 0.06,
        bands=[B("bottom", 0.0, 0.28, "jjp_diamond", "drm_ochre_sash", "drm_lilac_tunic", 0.55)],
        fabric="cloth.cotton.coarse",
    )
    p_apron = P("drm_sky_apron", 0.06, fabric="cloth.quilted.channel")
    p_ochre = P(
        "drm_ochre_sash", 0.06,
        bands=[B("bottom", 0.0, 0.22, "jjp_chevron", "drm_satchel_brown", "drm_ochre_sash", 0.35)],
        fabric="cloth.weave.twill",
    )
    p_satchel = P("drm_satchel_brown", 0.06, fabric="leather.buckskin")
    p_wrap = P("drm_white_wrap", 0.06, fabric="cloth.cotton.muslin")
    p_shoe = P("drm_rose_shoe", 0.05, fabric="leather.buckskin")
    p_quiver = P("drm_quiver_buff", 0.06, fabric="leather.cuir_bouilli")
    p_orange = P("drm_fletch_orange", 0.06, fabric="plumage.feathers.raptor")
    p_bow = P("drm_bow_dark", 0.05, fabric="leather.cuir_bouilli")
    p_brass = P("egu_brass_buckle", 0.04, fabric="metal.brass")

    # 1. HEAD (`drm_{s}_kettle_cap_muttonchops`, `covers_hair=True, covers_face=False`):
    #    Riveted steel peaked kettle-brim helmet with scalloped cheek-guards + drooping mustache & muttonchops!
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))

    k_bowl = pf.forged_skull_bowl(f"drm_{s}_kettle_bowl", p_steel, f_brow=0.64, f_low=-0.08, high=1.15, ease=0.019, medial_comb=0.003)
    k_brim = brim(f"drm_{s}_kettle_peak", 0.64, 0.048, p_steel, ease=0.020, rows=5, n=42, droop=0.014)
    k_brim.no_conform = True

    # Scalloped 3-rivet steel cheek/temple guards (kept cleanly lateral & posterior to eyes so face is 100% open!)
    cheek_parts: List[Part] = []
    for sgn_c, tag_c in ((-1.0, "R"), (1.0, "L")):
        ck_pts = [
            _outside_in_head_pt(a_mid + up * (0.60 * h_sp), left * (sgn_c * 0.88) + fwd * 0.25, 0.018),
            _outside_in_head_pt(a_mid + up * (0.38 * h_sp), left * (sgn_c * 0.92) + fwd * 0.18, 0.020),
            _outside_in_head_pt(a_mid + up * (0.16 * h_sp), left * (sgn_c * 0.88) + fwd * 0.12, 0.022),
        ]
        cheek_parts.append(_strip(f"drm_{s}_cheek_guard_{tag_c}", ck_pts, [0.052, 0.048, 0.032], left * sgn_c, p_steel, rigid_joint="Head", thick=0.0045))

    # Brow hair fringe + on male: thick brown drooping mustache & bushy muttonchop sideburns!
    hair_m_parts: List[Part] = []
    fringe_d = _strip(
        f"drm_{s}_brow_fringe",
        [
            _outside_in_head_pt(a_mid + up * (0.58 * h_sp), fwd * 0.92 + left * 0.28, 0.012),
            _outside_in_head_pt(a_mid + up * (0.57 * h_sp), fwd, 0.012),
            _outside_in_head_pt(a_mid + up * (0.58 * h_sp), fwd * 0.92 - left * 0.28, 0.012),
        ],
        [0.016, 0.020, 0.016],
        fwd,
        p_beard,
        rigid_joint="Head",
    )
    hair_m_parts.append(fringe_d)

    if s == "m":
        c_lip_d = a_mid + up * (0.17 * h_sp)
        p_st_mid = _outside_in_head_pt(c_lip_d, fwd, 0.009)
        for sgn_d, tag_d in ((-1.0, "R"), (1.0, "L")):
            # Drooping walrus mustache sweeping into thick muttonchop sideburns along the jaw!
            chop_pts = [
                p_st_mid,
                _outside_in_head_pt(c_lip_d - up * 0.014, fwd * 0.88 + left * (sgn_d * 0.34), 0.013),
                _outside_in_head_pt(a_mid + up * (0.09 * h_sp), fwd * 0.62 + left * (sgn_d * 0.68), 0.015),
                _outside_in_head_pt(a_mid + up * (0.24 * h_sp), fwd * 0.32 + left * (sgn_d * 0.88), 0.014),
                _outside_in_head_pt(a_mid + up * (0.40 * h_sp), fwd * 0.18 + left * (sgn_d * 0.92), 0.013),
            ]
            chop = horn(f"drm_{s}_muttonchop_{tag_d}", chop_pts, 0.015, 0.012, p_beard, n=10, rows=11, rigid_joint="Head")
            chop.no_conform = True
            hair_m_parts.append(chop)
    else:
        for sgn_d, tag_d in ((-1.0, "R"), (1.0, "L")):
            lock_f = _strip(
                f"drm_{s}_side_lock_{tag_d}",
                [
                    _outside_in_head_pt(a_mid + up * (0.36 * h_sp), left * (sgn_d * 0.88) + bk * 0.35, 0.013),
                    _outside_in_head_pt(a_mid + up * (0.14 * h_sp), left * (sgn_d * 0.84) + bk * 0.42, 0.015),
                ],
                [0.026, 0.018],
                left * sgn_d,
                p_beard,
                rigid_joint="Head",
            )
            hair_m_parts.append(lock_f)

    items.append(
        _compile_hero_piece(
            cid,
            f"drm_{s}_kettle_cap_muttonchops",
            "Riveted Steel Peaked Kettle-Cap & Mercenary Muttonchops",
            "head",
            [k_bowl, k_brim, *cheek_parts, *hair_m_parts],
            covers_hair=True,
            covers_face=False,
        )
    )

    # 2. TORSO (`drm_{s}_crimson_laced_surcoat`):
    #    Salmon striped wrapped neck-scarf + crimson cross-laced short-sleeved surcoat over lilac long-sleeved tunic
    #    + sky-blue quilted front waist-apron + leather hip-satchel + sheathed cleaver-knife!
    surcoat = torso_tube(
        f"drm_{s}_crimson_body",
        core.TOP - 0.012,
        core.WAIST - 0.052,
        ease=0.022,
        paint=p_crimson,
        n=48,
        rows=20,
    )
    lilac_slvs = lib.tapered_sleeves(f"drm_{s}_lilac_slv", p_lilac, end="wrist", ease=0.020, ease_end=0.0078)
    crimson_caps: List[Part] = []
    for side_nm, sx_l in ((L, 1.0), (R, -1.0)):
        aj, ej = J(side_nm + "Arm"), J(side_nm + "ForeArm")
        cap_s = limb_tube(
            f"drm_{s}_crim_cap_{side_nm[0]}",
            None, None, 0.027, p_crimson,
            n=24, rows=7, ease_end=0.032, start_back=0.048,
            path=[aj, aj + (ej - aj) * 0.68],
            bvh=core.BVH_A, rmax=0.140, role="sleeve", side=side_nm[0],
        )
        crimson_caps.append(cap_s)
    lib.pre_expand_trunk_for_sleeves(surcoat, lilac_slvs + crimson_caps)

    # Dark cross-laced shoulder seams over crimson upper shoulders (Image 7!)
    lace_strips: List[Part] = []
    for sx_l, tag_l in ((-1.0, "R"), (1.0, "L")):
        aj_s = J(("Left" if sx_l > 0 else "Right") + "Arm")
        lace_strips.append(
            _strip(
                f"drm_{s}_sh_lace_{tag_l}",
                [
                    [sx_l * 0.082, 0.0, core.TOP - 0.018],
                    [float(aj_s[0]) * 1.04, float(aj_s[1]) - 0.015, float(aj_s[2]) + 0.042],
                    [float(aj_s[0]) * 1.18, float(aj_s[1]) - 0.022, float(aj_s[2]) - 0.015],
                ],
                [0.022, 0.024, 0.018],
                [sx_l * 0.4, -0.4, 0.8],
                p_lacing,
            )
        )

    # Dusty-rose/salmon striped wrapped wool neck-scarf + draping front chest scarf-end!
    scarf_d = lib.proud_collar_shawl(f"drm_{s}_salmon_scarf", 0.118, p_scarf, [surcoat], drop=0.095, clearance=0.012)
    t_dense_d = lib.dense_surface_pts([surcoat])
    fy_d = float(t_dense_d[np.abs(t_dense_d[:, 2] - core.CHEST) <= 0.05, 1].min())
    scarf_tail = _strip(
        f"drm_{s}_scarf_tail",
        [
            [-0.045, fy_d - 0.014, core.CHEST + 0.045],
            [-0.052, fy_d - 0.018, core.CHEST - 0.045],
            [-0.056, fy_d - 0.020, core.WAIST + 0.030],
        ],
        [0.068, 0.074, 0.076],
        [0.0, -1.0, 0.0],
        p_scarf,
        thick=0.006,
    )

    belt_d = lib.proud_waist_belt(f"drm_{s}_waist_sash", core.WAIST - 0.026, core.WAIST + 0.034, p_ochre, [surcoat])
    fy_bd = float(belt_d.P[:, :, 1].min())

    # Sky-blue quilted front waist-apron hanging cleanly across front belly!
    apron_d = _strip(
        f"drm_{s}_sky_apron",
        [
            [-0.032, fy_bd - 0.008, core.WAIST + 0.028],
            [-0.035, fy_bd - 0.014, core.WAIST - 0.030],
            [-0.036, fy_bd - 0.016, core.CROTCH + 0.045],
        ],
        [0.105, 0.112, 0.115],
        [0.0, -1.0, 0.0],
        p_apron,
        thick=0.006,
    )

    # Rounded stitched brown leather hip-satchel + sheathed cleaver-knife on left hip (+X, Image 7!)
    satchel = blob(
        f"drm_{s}_hip_satchel",
        np.array([0.158, -0.045, core.WAIST - 0.022]),
        (0.036, 0.058, 0.058),
        p_satchel, n=14, rows=7, role="band",
    )
    satchel.no_conform = True
    cleaver_hilt = lib.capped_tube(
        f"drm_{s}_cleaver_hilt",
        [[0.128, -0.095, core.CHEST - 0.035], [0.145, -0.072, core.WAIST + 0.028]],
        0.012, 0.015, p_satchel, n=8,
    )
    cleaver_hilt.role = "band"
    cleaver_hilt.no_conform = True
    cleaver_scab = _strip(
        f"drm_{s}_cleaver_sheath",
        [[0.145, -0.072, core.WAIST + 0.028], [0.165, -0.042, core.WAIST - 0.028], [0.176, -0.020, core.CROTCH + 0.045]],
        [0.036, 0.042, 0.046],
        [0.85, -0.5, 0.0],
        p_steel,
        thick=0.008,
    )

    torso_ent_d = _compile_hero_piece(
        cid,
        f"drm_{s}_crimson_laced_surcoat",
        "Salmon Scarf, Laced Crimson Surcoat, Sky-Blue Quilted Apron & Hip-Satchel",
        "torso",
        [surcoat, *lilac_slvs, *crimson_caps, *lace_strips, scarf_d, scarf_tail, belt_d, apron_d, satchel, cleaver_hilt, cleaver_scab],
    )
    items.append(torso_ent_d)

    # 3. GLOVES (`drm_{s}_lilac_embroidered_cuffs`): Wide lilac tunic cuffs with ochre-and-cream geometric embroidery!
    glv_d: List[Part] = []
    for side_nm in (L, R):
        cf_l = sleeve(f"drm_{s}_lilac_cuff_{side_nm[0]}", side_nm, p_lilac, f0=0.48, f1=0.92, ease=0.018, flare=0.012, rows=8, n=26)
        cf_l.role = "cuff"
        cf_l.side = side_nm[0]
        glv_d.append(cf_l)
    items.append(
        _compile_hero_piece(
            cid,
            f"drm_{s}_lilac_embroidered_cuffs",
            "Wide Embroidered Lilac-Lavender Tunic Cuffs",
            "gloves",
            glv_d,
        )
    )

    # 4. LEGS (`drm_{s}_lilac_wide_trousers`, `legged=True`) & 5. FEET (`drm_{s}_shinwraps_buttoned_turnshoes`):
    tr_d, bt_d = lib.tucked_trousers_and_boots(
        f"drm_{s}_lilac_wide_trousers",
        f"drm_{s}_shinwraps_buttoned_turnshoes",
        p_lilac,
        p_shoe,
        p_wrap,
        paint_cuff=p_shoe,
        bag=0.042,
        boot_top=0.40,
    )
    crim_skirt = pf.forged_pteruges_skirt(
        f"drm_{s}_crimson_hem_skirt",
        p_crimson,
        p_lilac,
        metal_trim_paint=p_ochre,
        z_bot=core.KNEE + 0.06,
        n_straps=10,
        with_tassets=False,
    )
    for cs_p in crim_skirt:
        cs_p.paint = dict(p_crimson)

    # Long knotted mustard-ochre hanging sash draping down left thigh/shin (Image 7!)
    ochre_hang = _strip(
        f"drm_{s}_ochre_hanging_sash",
        [
            [0.145, -0.065, core.WAIST - 0.015],
            [0.158, -0.055, core.CROTCH - 0.050],
            [0.162, -0.045, core.KNEE + 0.020],
            [0.156, -0.040, core.ANKLE + 0.220],
        ],
        [0.056, 0.064, 0.042, 0.068],
        [0.85, -0.5, 0.0],
        p_ochre,
        role="drape",
        thick=0.0055,
    )
    items.append(
        _compile_hero_piece(
            cid,
            f"drm_{s}_lilac_wide_trousers",
            "Crimson Surcoat-Skirt, Knotted Mustard Sash & Wide Embroidered Lilac Trousers",
            "legs",
            tr_d + crim_skirt + [ochre_hang],
            legged=True,
        )
    )

    # Buttoned dusty-rose/tan pointed leather turnshoes with folded ankle cuff & 4 brass side-buttons + white shin-wraps!
    shoe_btns: List[Part] = []
    for side_nm, sx_s in ((L, 1.0), (R, -1.0)):
        kj, aj_k = J(side_nm + "Leg"), J(side_nm + "Foot")
        p_ak = kj + (aj_k - kj) * 0.82
        cuff_sh = limb_tube(
            f"drm_{s}_shoe_cuff_{side_nm[0]}",
            None, None, 0.018, p_shoe,
            n=22, rows=4, ease_end=0.014,
            path=[p_ak + np.array([0.0, 0.0, 0.026]), p_ak - np.array([0.0, 0.0, 0.028])],
            bvh=core.BVH, role="band", side=side_nm[0],
        )
        cuff_sh.no_conform = True
        shoe_btns.append(cuff_sh)
        for kb_s in range(4):
            ang_b = math.radians(-30.0 + 20.0 * kb_s)
            btn = rosette(
                f"drm_{s}_shoe_btn_{side_nm[0]}_{kb_s}",
                p_ak + np.array([sx_s * 0.052 * math.cos(ang_b), -0.048 * math.sin(ang_b) - 0.012, -0.006]),
                np.array([sx_s, -0.3, 0.0]), np.array([0.0, 0.0, 1.0]),
                0.0055, p_brass, n=8, thick=0.004,
            )
            btn.role = "band"
            btn.no_conform = True
            shoe_btns.append(btn)

    items.append(
        _compile_hero_piece(
            cid,
            f"drm_{s}_shinwraps_buttoned_turnshoes",
            "Crisscrossed White Shin-Wraps & Brass-Buttoned Dusty-Rose Leather Turnshoes",
            "feet",
            bt_d + shoe_btns,
        )
    )

    # 6. BACK (`drm_{s}_quiver_bow_pack`): Tan back-quiver with bright orange-fletched arrows + slung recurve bow (`Rule D_back` safe!)
    quiv_parts = lib.build_quiver_or_case_back(
        f"drm_{s}_quiver_bow_pack",
        torso_ent_d,
        p_satchel,
        p_quiver,
        p_quiver,
        fletch_paint=p_orange,
        n_projectiles=6,
        tilt_x=0.09,
    )
    # Cord-wrapped recurve bow slung diagonally alongside the quiver!
    oc_d = quiv_parts[0].P.mean(axis=(0, 1)) + np.array([0.0, 0.034, 0.0])
    slung_bow = lib.capped_tube(
        f"drm_{s}_slung_recurve",
        [
            oc_d + np.array([-0.08, 0.018, -0.22]),
            oc_d + np.array([0.02, 0.026, -0.04]),
            oc_d + np.array([0.07, 0.022, 0.16]),
            oc_d + np.array([0.10, 0.032, 0.34]),
            oc_d + np.array([0.08, 0.016, 0.42]),
        ],
        0.013, 0.010, p_bow, n=10, rigid_joint="Spine2",
    )
    slung_bow.no_conform = True
    quiv_parts.append(slung_bow)

    items.append(
        _compile_hero_piece(
            cid,
            f"drm_{s}_quiver_bow_pack",
            "Tan Leather Back-Quiver with Orange-Fletched Arrows & Slung Recurve Bow",
            "back",
            quiv_parts,
        )
    )
    return items


# ===========================================================================================================
# 7. CHARACTER 5: VOTH ASSASSIN · ARCOLOGY VEIL-BLADE STALKER (`voth_arcologies.npc_voth_assassin`)
# ===========================================================================================================

def build_voth_assassin_for_sex(s: str) -> List[Dict[str, Any]]:
    cid = "voth_arcologies"
    items: List[Dict[str, Any]] = []

    p_scalp = P("vth_ash_scalp", 0.05, fabric="leather.buckskin")
    p_teal = P(
        "vth_sea_green", 0.06,
        bands=[B("bottom", 0.0, 0.22, "vtp_frieze", "vth_deep_teal", "vth_sea_green", 0.35)],
        fabric="cloth.cotton.coarse",
    )
    p_braid = P("vth_sea_green", 0.07, fabric="cloth.gansey.sea_knit")
    p_mantle = P(
        "vth_sea_green", 0.06,
        panels=[PN(0.02, 0.98, "vth_zebra", "vth_stark_white", "vth_sea_green", 0.94)],
        fabric="cloth.wool.fulled",
    )
    p_silver = P(
        "vth_silver_gorget", 0.04,
        panels=[PN(0.05, 0.95, "vtp_jade", "vth_stark_white", "vth_silver_gorget", 0.22)],
        fabric="metal.paktong.brushed",
    )
    p_tusk = P("vth_ivory_tusk", 0.04, fabric="armor.lamellar.horn")
    p_tleather = P("vth_tusk_leather", 0.06, fabric="leather.cuir_bouilli")
    p_chain = P("vth_iron_chain", 0.04, fabric="metal.iron")
    p_fur = P("vth_pale_fur", 0.08, fabric="fur.short")
    p_loin = P("vth_tattered_grey", 0.08, fabric="cloth.cotton.coarse")
    p_satchel = P(
        "vth_satchel_plum", 0.06,
        panels=[PN(0.05, 0.95, "vtp_kilim", "vth_pale_fur", "vth_satchel_plum", 0.36)],
        fabric="leather.cuir_bouilli",
    )
    p_gourd = P("vth_gourd_bronze", 0.04, fabric="metal.bronze.verdigris")
    p_strap = P("vth_strap_black", 0.05, fabric="leather.polished")
    p_ash_paint = P(
        "vth_ash_skin", 0.05,
        panels=[PN(0.04, 0.96, "vth_ash_dots", "vth_stark_white", "vth_ash_skin", 0.92)],
        fabric="leather.buckskin",
    )

    # 1. HEAD (`vth_{s}_teal_braid_tusk_veil`, `covers_hair=True, covers_face=False`):
    #    Shaved ash scalp + dark-teal braided topknot + nose-bridge braid + high lower-face veil + silver ear-crescents + 6 curved ivory tusks!
    a, b, up, bk, left = head_frame()
    fwd = -bk
    a_mid = np.array([0.0, float(a[1]), float(a[2])], dtype=np.float64)
    h_sp = float(np.linalg.norm(b - a))
    head_v = core.CO[core.CO[:, 2] >= float(core.NECK[2])]

    scalp_cap = pf.forged_skull_bowl(f"vth_{s}_shaved_scalp", p_scalp, f_brow=0.68, f_low=0.05, high=1.08, ease=0.008)
    scalp_cap.paint = dict(p_scalp)

    # Coiled dark-teal braided topknot on crown + single thin teal braid hanging down nose bridge!
    topknot = crown_band(f"vth_{s}_teal_topknot", p_braid, f0=0.82, f1=1.04, ease=0.018, flare=0.010, rows=6, n=32)
    topknot.no_conform = True

    nose_braid_pts = [
        _outside_in_head_pt(a_mid + up * (0.86 * h_sp), fwd * 0.72 + up * 0.68, 0.012),
        _outside_in_head_pt(a_mid + up * (0.66 * h_sp), fwd, 0.010),
        _outside_in_head_pt(a_mid + up * (0.48 * h_sp), fwd, 0.009),  # between pale eyes!
        _outside_in_head_pt(a_mid + up * (0.31 * h_sp), fwd, 0.022),  # drapes cleanly onto top of veil!
        _outside_in_head_pt(a_mid + up * (0.10 * h_sp), fwd, 0.026),
    ]
    nose_braid = horn(f"vth_{s}_nose_braid", nose_braid_pts, 0.0075, 0.0045, p_braid, n=8, rows=9, rigid_joint="Head")
    nose_braid.no_conform = True

    # High dark-teal lower-face veil (`f = -0.14 .. +0.34`, outside-in raycast >= 19mm so eyes & upper nose stay 100% clear!)
    R_vl, C_vl = 10, 32
    Q_vl = np.zeros((R_vl, C_vl, 3), dtype=np.float64)
    angs_vl = np.linspace(0.0, 2.0 * math.pi, C_vl, endpoint=False)
    for ri in range(R_vl):
        vf = ri / float(R_vl - 1)
        # Peak slightly higher over nose tip (+0.34) and dip gently below cheekbones (+0.27) so eyes at ~0.46 are 100% unobstructed!
        for cj, an in enumerate(angs_vl):
            d_h = fwd * math.cos(an) + left * math.sin(an)
            nose_lift = 0.06 * max(0.0, math.cos(an)) ** 2.0
            f_row = (0.28 + nose_lift) * (1.0 - vf) + (-0.16) * vf
            c_ax = a_mid + up * (f_row * h_sp)
            clr_v = 0.019 + 0.008 * vf + 0.003 * math.sin(5.0 * vf * math.pi)
            Q_vl[ri, cj] = _outside_in_head_pt(c_ax, d_h, clr_v)
    veil_tube = Part(f"vth_{s}_face_veil", Q_vl, True, ["head"] * R_vl, p_teal, rigid_joint="Head")
    veil_tube.no_conform = True

    # Silver crescent ear-hoops!
    ear_silver: List[Part] = []
    for sgn_e, tag_e in ((-1.0, "R"), (1.0, "L")):
        q_ev = a_mid + up * (0.35 * h_sp) + left * (sgn_e * 0.095)
        ep_v = head_v[int(np.argmin(np.linalg.norm(head_v - q_ev[None, :], axis=1)))].copy()
        er = rosette(f"vth_{s}_ear_cresc_{tag_e}", ep_v - up * 0.008 + left * (sgn_e * 0.006), left * sgn_e, fwd, 0.016, p_silver, n=12, thick=0.005, rigid_joint="Head")
        er.no_conform = True
        ear_silver.append(er)

    # Dramatic collar of 6 large curved pale ivory beast-tusks bound in dark leather & iron chain around base of veil!
    tusk_parts: List[Part] = []
    z_tk = float(core.NECK[2]) - 0.008
    for sgn_t, tag_t in ((-1.0, "R"), (1.0, "L")):
        for kt, (an_deg, tk_len, tk_r) in enumerate(((26.0, 0.088, 0.015), (54.0, 0.105, 0.017), (84.0, 0.095, 0.016))):
            an_r = math.radians(an_deg)
            ux_t = sgn_t * math.sin(an_r)
            uy_t = -math.cos(an_r)
            p_root = np.array([ux_t * 0.082, uy_t * 0.088 - 0.014, z_tk + 0.012 * kt], dtype=np.float64)
            p_mid = p_root + np.array([ux_t * 0.042, uy_t * 0.038 - 0.012, -0.045 * (tk_len / 0.10)])
            p_tip = p_mid + np.array([-sgn_t * 0.018, -0.032, -0.028])
            tk = horn(f"vth_{s}_ivory_tusk_{tag_t}_{kt}", [p_root, p_mid, p_tip], tk_r, 0.003, p_tusk, n=10, rows=8, rigid_joint="Neck")
            tk.no_conform = True
            wrap_tk = horn(f"vth_{s}_tusk_wrap_{tag_t}_{kt}", [p_root - (p_mid - p_root) * 0.15, p_root + (p_mid - p_root) * 0.38], tk_r * 1.18, tk_r * 1.12, p_tleather, n=10, rows=4, rigid_joint="Neck")
            wrap_tk.no_conform = True
            tusk_parts.extend([tk, wrap_tk])
    # Central round silver/bone clasp + iron chain links between tusks
    med_v = rosette(f"vth_{s}_tusk_clasp", np.array([0.0, -0.108, z_tk + 0.006]), np.array([0.0, -1.0, 0.0]), np.array([1.0, 0.0, 0.0]), 0.018, p_silver, n=12, thick=0.008, rigid_joint="Neck")
    med_v.no_conform = True
    tusk_parts.append(med_v)

    items.append(
        _compile_hero_piece(
            cid,
            f"vth_{s}_teal_braid_tusk_veil",
            "Dark-Teal Braided Topknot, Nose-Bridge Braid, High Veil & Six-Tusk Collar",
            "head",
            [scalp_cap, topknot, nose_braid, veil_tube, *ear_silver, *tusk_parts],
            covers_hair=True,
            covers_face=False,
        )
    )

    # 2. TORSO (`vth_{s}_striped_mantle_pectoral`, `open_torso=True`!):
    #    Hammered silver crescent pectoral gorget over muscular bare right chest + sweeping sea-green & white zebra mantle over left shoulder/arm!
    t_parts_v: List[Part] = []
    bare_v = lib.bare_trunk_surface_pts()

    # Modest sleek dark-teal chest-band on female while preserving `open_torso=True` bare right shoulder & midriff!
    if s == "f":
        f_wrap = torso_tube(f"vth_{s}_chest_band", core.CHEST + 0.045, core.CHEST - 0.055, ease=0.012, paint=p_teal, n=44, rows=7)
        t_parts_v.append(f_wrap)

    # Hammered silver crescent pectoral gorget sitting proud over upper sternum (`role='band'`)!
    R_pg, C_pg = 7, 15
    Q_pg = np.zeros((R_pg, C_pg, 3), dtype=np.float64)
    for ri in range(R_pg):
        vr = ri / float(R_pg - 1)
        r_rad = 0.042 + 0.052 * vr
        for cj in range(C_pg):
            an_g = math.radians(-78.0 + 156.0 * cj / float(C_pg - 1))
            xx = math.sin(an_g) * r_rad
            zz = (core.TOP - 0.028) - math.cos(an_g) * r_rad * 0.92
            near_sk = bare_v[(np.abs(bare_v[:, 0] - xx) <= 0.024) & (np.abs(bare_v[:, 2] - zz) <= 0.024) & (bare_v[:, 1] < 0.0)]
            fy_sk = float(near_sk[:, 1].min()) if len(near_sk) else -0.125
            Q_pg[ri, cj] = [xx, fy_sk - 0.011, zz]
    pectoral_v = _solidify_keep_fabric(
        f"vth_{s}_silver_pectoral",
        Q_pg,
        p_silver,
        ref_origin=np.array([0.0, 0.0, core.CHEST + 0.04]),
        thick=0.0042,
        rim_lip=0.0018,
        role="band",
    )
    t_parts_v.append(pectoral_v)

    # Asymmetrical sweeping sea-green & stark-white zebra-striped Voth mantle draping left shoulder, left torso & left upper arm!
    R_mn, C_mn = 14, 24
    Q_mn = np.zeros((R_mn, C_mn, 3), dtype=np.float64)
    # Sweep from front-left (+168 deg) around left flank (+90 deg) & back (0 deg) to right scapula (-55 deg), leaving right front chest bare!
    angs_mn = np.linspace(math.radians(-55.0), math.radians(172.0), C_mn)
    for ri in range(R_mn):
        vf = ri / float(R_mn - 1)
        zz = (core.TOP - 0.018) * (1.0 - vf) + (core.WAIST - 0.042) * vf
        c_sp = spine_at(min(zz, core.TOP))
        zm = bare_v[np.abs(bare_v[:, 2] - zz) <= 0.026]
        for cj, an in enumerate(angs_mn):
            ux, uy = math.sin(an), math.cos(an)
            r_sk = 0.138
            if len(zm):
                dv = zm[:, :2] - c_sp[:2][None, :]
                dr = np.hypot(dv[:, 0], dv[:, 1])
                sec = (dv[:, 0] * ux + dv[:, 1] * uy) / np.maximum(dr, 1e-6) >= math.cos(0.30)
                if sec.any():
                    r_sk = float(dr[sec].max())
            clr_m = 0.016 + 0.010 * max(0.0, ux)
            Q_mn[ri, cj] = [c_sp[0] + ux * (r_sk + clr_m), c_sp[1] + uy * (r_sk + clr_m), zz]
    mantle_body = _solidify_keep_fabric(
        f"vth_{s}_asym_mantle_body",
        Q_mn,
        p_mantle,
        ref_origin=np.array([0.0, 0.0, core.CHEST]),
        thick=0.0046,
        rim_lip=0.0018,
        role="band",
    )
    t_parts_v.append(mantle_body)

    # Wide draped zebra-striped mantle sleeve on LEFT arm ONLY (right arm stays muscular & bare!)
    aj_l, ej_l, hj_l = J("LeftArm"), J("LeftForeArm"), J("LeftHand")
    left_mantle_slv = limb_tube(
        f"vth_{s}_left_mantle_slv",
        None, None, 0.032, p_mantle,
        n=26, rows=10, ease_end=0.056, start_back=0.055,
        path=[aj_l, ej_l, ej_l + (hj_l - ej_l) * 0.42],
        bvh=core.BVH_A, rmax=0.155, role="sleeve", side="L",
    )
    t_parts_v.append(left_mantle_slv)

    # Subtle right-shoulder teal lapel fold framing right side of neck (leaving right chest & right deltoid exposed!)
    r_lapel = _strip(
        f"vth_{s}_right_clav_fold",
        [
            [-0.088, 0.025, core.TOP - 0.020],
            [-0.118, -0.045, core.CHEST + 0.035],
            [-0.125, -0.068, core.WAIST + 0.030],
        ],
        [0.048, 0.056, 0.046],
        [-0.5, -0.85, 0.0],
        p_teal,
        thick=0.005,
    )
    t_parts_v.append(r_lapel)

    torso_ent_v = _compile_hero_piece(
        cid,
        f"vth_{s}_striped_mantle_pectoral",
        "Hammered Silver Pectoral Gorget & Asymmetric Zebra-Striped Sea-Green Voth Mantle",
        "torso",
        t_parts_v,
        open_torso=True,
    )
    items.append(torso_ent_v)

    # 3. GLOVES (`vth_{s}_silver_arm_bangles`): Twin heavy hammered silver arm-bangles + white Voth ritual ash-spots on left forearm!
    glv_vth: List[Part] = []
    # Fitted left-forearm ash-painted band + 2 heavy hammered silver bangles on Left, 1 silver bangle on Right!
    ash_band = sleeve(f"vth_{s}_left_ash_spots", L, p_ash_paint, f0=0.22, f1=0.68, ease=0.006, flare=0.001, rows=6, n=24)
    ash_band.role = "cuff"
    ash_band.side = "L"
    glv_vth.append(ash_band)

    for kb_l, (f0_b, f1_b) in enumerate(((0.62, 0.72), (0.80, 0.90))):
        bg_l = sleeve(f"vth_{s}_silv_bangle_L_{kb_l}", L, p_silver, f0=f0_b, f1=f1_b, ease=0.016, flare=0.002, rows=4, n=24)
        bg_l.role = "cuff"
        bg_l.side = "L"
        glv_vth.append(bg_l)
    bg_r = sleeve(f"vth_{s}_silv_bangle_R", R, p_silver, f0=0.80, f1=0.90, ease=0.015, flare=0.002, rows=4, n=24)
    bg_r.role = "cuff"
    bg_r.side = "R"
    glv_vth.append(bg_r)

    items.append(
        _compile_hero_piece(
            cid,
            f"vth_{s}_silver_arm_bangles",
            "Twin Hammered Silver Arm-Bangles & Voth Ritual Ash-Painted Forearm",
            "gloves",
            glv_vth,
        )
    )

    # 4. LEGS (`vth_{s}_poison_gourd_tattered_skirt`, `legged=True`) & 5. FEET (`vth_{s}_assassin_ash_wraps`):
    p_ash_leg = P("vth_ash_skin", 0.05, fabric="cloth.cotton.coarse")
    tr_vth, bt_vth = lib.tucked_trousers_and_boots(
        f"vth_{s}_poison_gourd_tattered_skirt",
        f"vth_{s}_assassin_ash_wraps",
        p_ash_leg,
        p_strap,
        p_teal,
        paint_cuff=p_silver,
        bag=0.008,
        boot_top=0.34,
    )
    # Pale fur-trimmed waist-wrap + knotted dark-teal waist-sash!
    fur_waist = torso_tube(f"vth_{s}_fur_waist", core.WAIST + 0.032, core.WAIST - 0.022, ease=0.028, paint=p_fur, n=48, rows=5, role="band")
    fur_waist.no_conform = True
    _tag_pbr(fur_waist, fur="short")
    teal_sash = lib.proud_waist_belt(f"vth_{s}_teal_sash", core.WAIST - 0.038, core.WAIST + 0.016, p_teal, [fur_waist])
    fy_tv = float(teal_sash.P[:, :, 1].min())

    # Tattered ash-grey front loin-panel + sea-green floor-grazing side-drapes + black thigh-straps!
    R_ln, C_ln = 13, 11
    Q_ln = np.zeros((R_ln, C_ln, 3), dtype=np.float64)
    for ri in range(R_ln):
        vf = ri / float(R_ln - 1)
        for cj in range(C_ln):
            uf = (cj / float(C_ln - 1)) * 2.0 - 1.0
            jag = -0.028 * abs(math.sin(cj * 1.7)) * (vf ** 2.0)
            zz = (core.WAIST - 0.024) * (1.0 - vf) + (core.ANKLE + 0.18 + jag) * vf
            xx = uf * (0.095 + 0.018 * vf)
            Q_ln[ri, cj] = [xx, fy_tv - 0.006 - 0.018 * vf, zz]
    tattered_loin = _solidify_keep_fabric(
        f"vth_{s}_tattered_loin",
        Q_ln,
        p_loin,
        ref_origin=np.array([0.0, 0.0, core.CROTCH]),
        thick=0.0040,
        rim_lip=0.0016,
        role="drape",
    )
    side_drapes = pf.forged_pteruges_skirt(
        f"vth_{s}_seagreen_drapes",
        p_teal,
        p_ash_leg,
        metal_trim_paint=p_teal,
        z_bot=core.ANKLE + 0.14,
        n_straps=8,
        with_tassets=False,
    )
    for sd_p in side_drapes:
        sd_p.paint = dict(p_teal)

    # Black leather thigh-straps around both thighs (Image 8!)
    thigh_straps: List[Part] = []
    for side_nm in (L, R):
        uj, kj = J(side_nm + "UpLeg"), J(side_nm + "Leg")
        for kt_s, ft_s in enumerate((0.52, 0.64)):
            pt_th = uj + (kj - uj) * ft_s
            ts = limb_tube(
                f"vth_{s}_thigh_strap_{side_nm[0]}_{kt_s}",
                None, None, 0.014, p_strap,
                n=22, rows=3, path=[pt_th + np.array([0.0, 0.0, 0.010]), pt_th - np.array([0.0, 0.0, 0.010])],
                bvh=core.BVH, role="band", side=side_nm[0],
            )
            ts.no_conform = True
            thigh_straps.append(ts)

    # Dark bronze-and-teal double alchemical poison gourd at front-left hip (+X) + chevron-tooled grey satchel on right hip (-X)!
    gourd_pts = [
        [0.068, fy_tv - 0.018, core.WAIST + 0.008],
        [0.075, fy_tv - 0.026, core.WAIST - 0.028],
        [0.078, fy_tv - 0.022, core.WAIST - 0.062],
        [0.082, fy_tv - 0.028, core.WAIST - 0.105],
        [0.084, fy_tv - 0.022, core.WAIST - 0.132],
    ]
    gourd_top = blob(f"vth_{s}_gourd_bulb_hi", np.asarray(gourd_pts[1]), (0.032, 0.028, 0.026), p_gourd, n=12, rows=6, role="band")
    gourd_waist = lib.capped_tube(f"vth_{s}_gourd_cord", [gourd_pts[1], gourd_pts[3]], 0.018, 0.018, p_braid, n=10)
    gourd_bot = blob(f"vth_{s}_gourd_bulb_lo", np.asarray(gourd_pts[3]), (0.036, 0.032, 0.030), p_gourd, n=12, rows=6, role="band")
    vial_sub = blob(f"vth_{s}_gourd_vial", np.array([0.042, fy_tv - 0.024, core.WAIST - 0.125]), (0.022, 0.020, 0.028), p_gourd, n=10, rows=5, role="band")
    r_satchel = blob(f"vth_{s}_chevron_satchel", np.array([-0.156, -0.055, core.CROTCH + 0.010]), (0.034, 0.058, 0.082), p_satchel, n=14, rows=7, role="band")
    for gp in (gourd_top, gourd_waist, gourd_bot, vial_sub, r_satchel):
        gp.role = "band"
        gp.no_conform = True

    items.append(
        _compile_hero_piece(
            cid,
            f"vth_{s}_poison_gourd_tattered_skirt",
            "Double Bronze Alchemical Poison Gourd, Chevron Satchel & Tattered Voth Skirt",
            "legs",
            tr_vth + [fur_waist, teal_sash, tattered_loin, *side_drapes, *thigh_straps, gourd_top, gourd_waist, gourd_bot, vial_sub, r_satchel],
            legged=True,
        )
    )

    items.append(
        _compile_hero_piece(
            cid,
            f"vth_{s}_assassin_ash_wraps",
            "Silent Dark-Charcoal & Sea-Green Voth Stalker Foot-Wraps",
            "feet",
            bt_vth,
        )
    )

    # 6. BACK (`vth_{s}_sea_green_mantle_train`): Flowing sea-green & white-striped asymmetric cape train (`Rule D_back` safe!)
    cape_v = lib.dorsal_cloth_cape(f"vth_{s}_sea_green_mantle_train", torso_ent_v, p_mantle, z_hem=core.ANKLE + 0.06)
    cp_v = cape_v[0]
    Rc_v, Cc_v = cp_v.P.shape[:2]
    for ri in range(4, Rc_v):
        vf = (ri - 4) / float(max(Rc_v - 5, 1))
        for cj in range(Cc_v):
            uc = cj / float(max(Cc_v - 1, 1))
            # Sweep longer train down the left (+X) side matching the left-draped Voth assassin mantle!
            asym_z = -0.045 * vf * max(0.0, uc - 0.35) + 0.014 * math.sin(9.0 * uc * math.pi) * (vf ** 2.2)
            cp_v.P[ri, cj, 2] += asym_z

    items.append(
        _compile_hero_piece(
            cid,
            f"vth_{s}_sea_green_mantle_train",
            "Flowing Sea-Green & White Zebra-Striped Asymmetric Voth Mantle Train",
            "back",
            cape_v,
        )
    )
    return items


# ===========================================================================================================
# 8. OUTFIT RECORDS (`M+F` FULL PARITY) & STRICT SELF-VERIFICATION
# ===========================================================================================================

def eguardo_outfit(s: str) -> Dict[str, Any]:
    out: Dict[str, Any] = {
        "head": f"egu_{s}_veteran_scarf_collar",
        "torso": f"egu_{s}_iziz_coat_lamellar",
        "gloves": f"egu_{s}_quilted_cuffs",
        "legs": f"egu_{s}_iziz_coat_skirts",
        "feet": f"egu_{s}_strapped_russet_boots",
        "hold": {"R": "egu_iziz_veteran_greatsword"},
        "role": "important_npc",
        "char_type": "important_npc",
        "ancestry": {"caucasian": 0.62, "asian": 0.24, "african": 0.14},
        "skin": ["#d49e84"],
        "hair": "short02" if s == "m" else "short03",
        "hair_colors": ["#1b191c"],
        "eye_colors": ["#2e231c"],
        "morph": {"muscle": 0.58, "weight": 0.24, "age": 0.28},
    }
    if s == "m":
        out["beard"] = "rehmanpolanski_beard_viking"
    return out


def vizelia_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"viz_{s}_jade_hoop_earrings",
        "torso": f"viz_{s}_char_aina_mirror_panoply",
        "gloves": f"viz_{s}_studded_bracers_wraps",
        "legs": f"viz_{s}_brass_apron_terracotta_skirt",
        "feet": f"viz_{s}_cross_wrapped_boots",
        "hold": {"R": "viz_iziz_mirror_sabre", "L": "viz_iziz_mirror_scabbard"},
        "role": "important_npc",
        "char_type": "important_npc",
        "ancestry": {"asian": 0.48, "caucasian": 0.34, "african": 0.18},
        "skin": ["#c28f6c"],
        "hair": "elvs_reverse_french_braid_bun" if s == "f" else "ponytail01",
        "hair_colors": ["#2d201a"],
        "eye_colors": ["#2b1f19"],
        "morph": {"muscle": 0.56, "weight": 0.32, "proportion": 0.54},
    }


def henrix_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"hnx_{s}_gaulish_fur_cap_mustache",
        "torso": f"hnx_{s}_gaulish_torc_tartan_tunic",
        "gloves": f"hnx_{s}_archer_cuffs",
        "legs": f"hnx_{s}_gaulish_braccae_quiver",
        "feet": f"hnx_{s}_cuffed_leather_boots",
        "hold": {"L": "hnx_gaulish_carved_longbow"},
        "role": "pc",
        "char_type": "pc",
        "ancestry": {"caucasian": 0.90, "asian": 0.10},
        "skin": ["#e6bfa4"],
        "hair": "ponytail01",
        "hair_colors": ["#cfc9bc"],
        "eye_colors": ["#4a5d6e"],
        "morph": {"muscle": 0.64, "weight": 0.38, "age": 0.42},
    }


def darmodhi_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"drm_{s}_kettle_cap_muttonchops",
        "torso": f"drm_{s}_crimson_laced_surcoat",
        "gloves": f"drm_{s}_lilac_embroidered_cuffs",
        "legs": f"drm_{s}_lilac_wide_trousers",
        "feet": f"drm_{s}_shinwraps_buttoned_turnshoes",
        "back": f"drm_{s}_quiver_bow_pack",
        "hold": {"R": "drm_darmodhi_twin_spear", "L": "drm_darmodhi_clay_pipe"},
        "role": "pc",
        "char_type": "pc",
        "ancestry": {"caucasian": 0.56, "asian": 0.24, "african": 0.20},
        "skin": ["#d2a384"],
        "hair": "short02" if s == "m" else "short03",
        "hair_colors": ["#5e4030"],
        "eye_colors": ["#3b2a1e"],
        "morph": {"muscle": 0.62, "weight": 0.36, "age": 0.34},
    }


def voth_assassin_outfit(s: str) -> Dict[str, Any]:
    return {
        "head": f"vth_{s}_teal_braid_tusk_veil",
        "torso": f"vth_{s}_striped_mantle_pectoral",
        "gloves": f"vth_{s}_silver_arm_bangles",
        "legs": f"vth_{s}_poison_gourd_tattered_skirt",
        "feet": f"vth_{s}_assassin_ash_wraps",
        "back": f"vth_{s}_sea_green_mantle_train",
        "hold": {"R": "vth_assassin_curved_glaive"},
        "role": "important_npc",
        "char_type": "important_npc",
        "ancestry": {"asian": 0.42, "caucasian": 0.38, "african": 0.20},
        "skin": ["#565c60"],
        "hair": "ponytail01",
        "hair_colors": ["#16544b"],
        "eye_colors": ["#b8c6c8"],
        "morph": {"muscle": 0.78, "weight": 0.34, "proportion": 0.58},
    }


def _verify_all_outputs(
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
    props_list: Sequence[Dict[str, Any]],
) -> None:
    assert len(male_items) == 27 and len(female_items) == 27, (
        f"Expected 27M + 27F garments, got {len(male_items)}M + {len(female_items)}F"
    )
    assert len(props_list) == 7, f"Expected 7 bespoke props, got {len(props_list)}"

    # Verify every garment `.glb` (`mpfb_male` & `mpfb_female`): 1024x1024 JPEG Albedo/Normal + 512x512 ORM + TANGENTs + zero non-head Head weights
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
        if it["id"].endswith("_striped_mantle_pectoral"):
            assert it.get("open_torso") is True, f"{it['id']} missing open_torso=True!"
            assert "Human.nipple" not in it.get("hide_parts", []), f"{it['id']} hides Human.nipple despite open_torso!"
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

    # Verify every prop `.glb` (`1024x1024` JPEG Albedo/Normal + `512x512` ORM + TANGENTs) & `hnx_gaulish_carved_longbow` live string!
    bow_checked = False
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
        if pr["id"] == "hnx_gaulish_carved_longbow":
            assert pr.get("string") == [0.0, 0.72, -0.14, 0.0, -0.72, -0.14], f"Bad bow string: {pr.get('string')}"
            assert pr.get("arrow") == "arrow" and pr.get("arrow_arm") == 1.65, f"Bad bow arrow meta: {pr}"
            P_bow = glbio.accessor(j, b, at["POSITION"])
            chord_verts = int(((np.abs(P_bow[:, 1]) < 0.45) & (P_bow[:, 2] < -0.095)).sum())
            assert chord_verts == 0, f"Static bowstring vertices detected on hnx_gaulish_carved_longbow ({chord_verts})!"
            bow_checked = True
    assert bow_checked, "hnx_gaulish_carved_longbow missing from props_list!"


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

            print("[Batch B Heroes] Building 7 bespoke 1K PBR hero weapons & props...")
            props_list = build_hero_props()

            print("[Batch B Heroes] Compiling 27 mpfb_male hero garments...")
            set_body("mpfb_male")
            male_items = (
                build_eguardo_for_sex("m")
                + build_vizelia_for_sex("m")
                + build_henrix_for_sex("m")
                + build_darmodhi_for_sex("m")
                + build_voth_assassin_for_sex("m")
            )

            print("[Batch B Heroes] Compiling 27 mpfb_female hero garments...")
            set_body("mpfb_female")
            female_items = (
                build_eguardo_for_sex("f")
                + build_vizelia_for_sex("f")
                + build_henrix_for_sex("f")
                + build_darmodhi_for_sex("f")
                + build_voth_assassin_for_sex("f")
            )
    finally:
        gnat.compact_and_slim_v2_glb = orig_slim

    _verify_all_outputs(male_items, female_items, props_list)

    tier_patches = [
        {
            "people_id": "izani",
            "tier_id": "npc_eguardo_iziz",
            "share": 0.0,
            "char_type": "important_npc",
            "label": "Eguardo · Iziz Veteran Quest-Giver (NPC)",
            "male": eguardo_outfit("m"),
            "female": eguardo_outfit("f"),
        },
        {
            "people_id": "izani",
            "tier_id": "npc_vizelia_iziz",
            "share": 0.0,
            "char_type": "important_npc",
            "primary_sex": "female",
            "label": "Vizelia · Iziz Mirror-Cuirass Quest-Giver (NPC)",
            "male": vizelia_outfit("m"),
            "female": vizelia_outfit("f"),
        },
        {
            "people_id": "talovolci",
            "tier_id": "pc_henrix_talovolci",
            "share": 0.0,
            "char_type": "pc",
            "label": "Henrix · Gaulish-Talovolci Longbowman (PC)",
            "male": henrix_outfit("m"),
            "female": henrix_outfit("f"),
        },
        {
            "people_id": "jimjam",
            "tier_id": "pc_darmodhi_jimjam",
            "share": 0.0,
            "char_type": "pc",
            "label": "Darmodhi · Jimjam Twin-Spear Mercenary (PC)",
            "male": darmodhi_outfit("m"),
            "female": darmodhi_outfit("f"),
        },
        {
            "people_id": "voth_arcologies",
            "tier_id": "npc_voth_assassin",
            "share": 0.0,
            "char_type": "important_npc",
            "label": "Voth Assassin · Arcology Veil-Blade Stalker (NPC)",
            "male": voth_assassin_outfit("m"),
            "female": voth_assassin_outfit("f"),
        },
    ]

    gnat.write_culture_manifest(
        culture_id="izani",
        people_entry=None,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_heroes_eguardo_vizelia_henrix_darmodhi_voth",
        tier_patches=tier_patches,
    )


if __name__ == "__main__":
    main()
