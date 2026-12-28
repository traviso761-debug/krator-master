#!/usr/bin/env python3
"""Godot-Native 1K PBR Ring Sea & Throne Props Upgrader, Broken-Hold Repair & Edibles Builder
(`godot/tools/godot_native_garments/ringsea_throne_props_native.py`).

Deliverables:
  Part 1 — Non-destructively repairs, upgrades & ports 40 existing/legacy arms in
           `godot/data/characters/pieces/props/*.glb` and `godot_native_props.json`:
    1. 8 `zeijani` props (`msh_zeijani_*`) upgraded from `512x512` to crisp `1024x1024` JPEG Q95 Albedo
       + `512x512` OpenGL Tangent Normal + `512x512` 4:4:4 ORM (+ `512x512` Emissive where present),
       preserving exact meshes/orientations, `TEXCOORD_1`, `TANGENT`, and STRICT `0%` ferrous iron!
    2. 10 `and_slim_ash_nomad_*` (`msh_ash_nomad_*`) weapons & shields upgraded from flat v1 to v2
       `1024x1024` JPEG Q95 Albedo + `512x512` Normal + `512x512` 4:4:4 ORM + `TEXCOORD_1` + `TANGENT`,
       preserving exact Meshy mesh alignment & grip!
    3. 5 legacy `msh_isl_*` Islander arms (`msh_isl_tebutebu_sword`, `msh_isl_valapo_war_paddle` [fixing
       broken hold on `heri_exile_king` while preserving `Tassel_0 -> Tassel_0_tip`!], `msh_isl_kapkap_shield`,
       `msh_isl_stingray_longbow`, `msh_isl_shark_knuckle_trident`) ported into `godot_native_props.json`
       with non-destructive v2 `1024x1024` JPEG Albedo + `512x512` Normal/ORM + `TEXCOORD_1` + `TANGENT`.
    4. 12 legacy `msh_hykkousoi_*` arms ported into `godot_native_props.json` with non-destructive v2
       `1024x1024` JPEG Albedo + `512x512` Normal/ORM + `TEXCOORD_1` + `TANGENT`.
    5. 4 legacy `msh_mariner_*` arms + `msh_bandit_hullcutter_boarding_axe` ported into `godot_native_props.json`
       with non-destructive v2 `1024x1024` JPEG Albedo + `512x512` Normal/ORM + `TEXCOORD_1` + `TANGENT`.

  Part 2 — Authors 24 net-new sculpted multi-part 1K PBR cultural tools & progressive `Sip_*` / `Bite_*`
           edibles (`1024x1024` JPEG Q95 Albedo + `512x512` Normal + `512x512` 4:4:4 ORM + `TEXCOORD_0` +
           `TEXCOORD_1` + Lengyel `TANGENT`) and registers them in BOTH `godot_native_props.json` and `props.json`:
    - Zeijani (4, STRICT 0% iron!): `zj_bronze_skylight_mirror`, `zj_co2_canary_wicker_cage`,
      `Sip_ZeijaniAlecapGlassGoblet`, `Bite_ZeijaniAshrootFungiSkewer`
    - Andarū (2): `and_brimstone_gag_cake_pot`, `and_blue_ink_hide_scroll`
    - Islanders (6): `isl_hikau_wave_stick_chart`, `isl_kautoa_shell_money_string`,
      `isl_triton_conch_trumpet`, `isl_valapo_bloomery_tongs`,
      `Sip_IslanderCoconutKavaCup`, `Bite_IslanderPandanTaroParcel`
    - Hookfleet (4): `hf_port_mira_truce_charter_seal`, `hf_salvage_cutting_torch`,
      `Sip_HookfleetRanjrumTotMug`, `Bite_HookfleetPickledKelpBiscuit`
    - Throne Kipuka (3, 0% iron!): `tk_ranj_resin_spile_knife`, `tk_windward_gold_batea_pan`,
      `Sip_ThroneSpicedRanjGourd`
    - Ring Sea Sailors & Pirates (5): `rsm_brass_mariner_octant`, `rsm_caulking_mallet_pin`,
      `rsm_false_beacon_sulfur_lantern`, `Sip_PirateStonewareGrogJug`, `Bite_SailorSaltedSeaLionHardtack`
"""
from __future__ import annotations

import copy
import gc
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
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
TOOLS_DIR = GODOT_DIR / "tools"
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_PROPS_DIR = GODOT_CHAR_DIR / "pieces" / "props"
CORE_PROPS_DIR = REPO_ROOT / "core" / "charactermodels" / "pieces" / "props"

for _p in (str(HERE), str(TOOLS_DIR), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402


# ===========================================================================================================
# 0. CANONICAL PROP LISTS (40 UPGRADED/PORTED + 24 NET-NEW = 64 PROPS)
# ===========================================================================================================

ZEIJANI_8_IDS: List[str] = [
    "msh_zeijani_tuff_mason_pick",
    "msh_zeijani_glow_fungus_lantern",
    "msh_zeijani_kiva_basalt_staff",
    "msh_zeijani_obsidian_kopesh",
    "msh_zeijani_tube_boar_spear",
    "msh_zeijani_kipuka_poison_bow",
    "msh_zeijani_ranj_thurible",
    "msh_zeijani_labyrinth_shield",
]

ASH_NOMAD_10_IDS: List[str] = [
    "msh_ash_nomad_crescent_blade",
    "msh_ash_nomad_obsidian_blade",
    "msh_ash_nomad_hatchet",
    "msh_ash_nomad_herding_staff",
    "msh_ash_nomad_scabbard",
    "msh_ash_nomad_curved_shield",
    "msh_ash_nomad_oval_shell_shield",
    "msh_ash_nomad_round_shield",
    "msh_ash_nomad_buckler",
    "msh_ash_nomad_tall_panel_shield",
]

ISLANDER_5_IDS: List[str] = [
    "msh_isl_tebutebu_sword",
    "msh_isl_valapo_war_paddle",
    "msh_isl_kapkap_shield",
    "msh_isl_stingray_longbow",
    "msh_isl_shark_knuckle_trident",
]

HYKKOUSOI_12_IDS: List[str] = [
    "msh_hykkousoi_aspis_shield",
    "msh_hykkousoi_dipylon_shield",
    "msh_hykkousoi_figure_eight_shield",
    "msh_hykkousoi_pelta_shield",
    "msh_hykkousoi_thureos_shield",
    "msh_hykkousoi_akontion",
    "msh_hykkousoi_dory",
    "msh_hykkousoi_kopis",
    "msh_hykkousoi_sarissa",
    "msh_hykkousoi_xiphos",
    "msh_hykkousoi_toxotes_horn_bow",
    "msh_hykkousoi_boarding_drepane",
]

MARINER_BANDIT_5_IDS: List[str] = [
    "msh_mariner_boarding_cutlass",
    "msh_mariner_dragon_lantaka",
    "msh_mariner_flintlock_sea_pistol",
    "msh_mariner_grapnel_boarding_pike",
    "msh_bandit_hullcutter_boarding_axe",
]

PART1_40_IDS: List[str] = (
    ZEIJANI_8_IDS + ASH_NOMAD_10_IDS + ISLANDER_5_IDS + HYKKOUSOI_12_IDS + MARINER_BANDIT_5_IDS
)

PART2_24_IDS: List[str] = [
    # Zeijani (4, 0% iron!)
    "zj_bronze_skylight_mirror",
    "zj_co2_canary_wicker_cage",
    "Sip_ZeijaniAlecapGlassGoblet",
    "Bite_ZeijaniAshrootFungiSkewer",
    # Andarū (2)
    "and_brimstone_gag_cake_pot",
    "and_blue_ink_hide_scroll",
    # Islanders (6)
    "isl_hikau_wave_stick_chart",
    "isl_kautoa_shell_money_string",
    "isl_triton_conch_trumpet",
    "isl_valapo_bloomery_tongs",
    "Sip_IslanderCoconutKavaCup",
    "Bite_IslanderPandanTaroParcel",
    # Hookfleet (4)
    "hf_port_mira_truce_charter_seal",
    "hf_salvage_cutting_torch",
    "Sip_HookfleetRanjrumTotMug",
    "Bite_HookfleetPickledKelpBiscuit",
    # Throne Kipuka (3)
    "tk_ranj_resin_spile_knife",
    "tk_windward_gold_batea_pan",
    "Sip_ThroneSpicedRanjGourd",
    # Ring Sea Sailors & Pirates (5)
    "rsm_brass_mariner_octant",
    "rsm_caulking_mallet_pin",
    "rsm_false_beacon_sulfur_lantern",
    "Sip_PirateStonewareGrogJug",
    "Bite_SailorSaltedSeaLionHardtack",
]

PART2_EDIBLE_IDS = {pid for pid in PART2_24_IDS if pid.startswith(("Sip_", "Bite_"))}


def _lin(hx: str) -> np.ndarray:
    return np.asarray(gnat.srgb_hex_to_lin(hx), dtype=np.float32)


def _hex_u8(hx: str) -> Tuple[int, int, int]:
    s = hx.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))


def _downsample_2x(arr: np.ndarray) -> np.ndarray:
    return 0.25 * (arr[0::2, 0::2] + arr[1::2, 0::2] + arr[0::2, 1::2] + arr[1::2, 1::2])


def _encode_jpeg_bytes(rgb01: np.ndarray, is_srgb: bool, wh: Tuple[int, int], subsampling: int) -> bytes:
    vis = np.power(np.clip(rgb01, 0.0, 1.0), 1.0 / 2.2) if is_srgb else np.clip(rgb01, 0.0, 1.0)
    im = Image.fromarray(np.rint(vis * 255.0).astype(np.uint8), "RGB")
    if im.size != wh:
        im = im.resize(wh, Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    im.save(buf, "JPEG", quality=95, subsampling=subsampling, optimize=True)
    return buf.getvalue()


def _write_glb_bytes(out_path: Path, gltf_j: Dict[str, Any], blobs: List[bytes], bvs: List[Dict[str, Any]]) -> None:
    off = 0
    packed_parts: List[bytes] = []
    for k_i, raw in enumerate(blobs):
        pad = (-off) % 4
        if pad:
            packed_parts.append(b"\x00" * pad)
            off += pad
        bvs[k_i]["byteOffset"] = off
        bvs[k_i]["byteLength"] = len(raw)
        packed_parts.append(raw)
        off += len(raw)
    tail_pad = (-off) % 4
    if tail_pad:
        packed_parts.append(b"\x00" * tail_pad)
        off += tail_pad
    binb = b"".join(packed_parts)
    gltf_j["bufferViews"] = bvs
    gltf_j["buffers"] = [{"byteLength": len(binb)}]
    js = json.dumps(gltf_j, separators=(",", ":"), allow_nan=False).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_bytes(
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )


def _compute_mesh_uv2_creases(P: np.ndarray, N: np.ndarray, T: np.ndarray) -> np.ndarray:
    """Compute signed `TEXCOORD_1` (`UV2`) edge-bevel coordinates from dihedral sharpness."""
    v0, v1, v2 = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]
    fn = np.cross(v1 - v0, v2 - v0)
    fl = np.linalg.norm(fn, axis=1, keepdims=True)
    fn /= np.maximum(fl, 1e-8)
    vn_diff = np.zeros(len(P), dtype=np.float32)
    counts = np.zeros(len(P), dtype=np.float32)
    for c in range(3):
        vi = T[:, c]
        dots = np.clip(np.einsum("ij,ij->i", fn, N[vi]), -1.0, 1.0)
        np.add.at(vn_diff, vi, 1.0 - dots)
        np.add.at(counts, vi, 1.0)
    sharp = np.clip((vn_diff / np.maximum(counts, 1.0)) * 3.2, 0.0, 1.0)
    ymin, ymax = float(P[:, 1].min()), float(P[:, 1].max())
    vc = 2.0 * (P[:, 1] - ymin) / max(ymax - ymin, 1e-5) - 1.0
    return np.column_stack([2.0 * sharp - 1.0, vc]).astype(np.float32)


# ===========================================================================================================
# 1. PART 1: NON-DESTRUCTIVE UPGRADE & PORT OF 40 EXISTING / LEGACY ARMS
#    (`1024x1024` JPEG Q95 Albedo + `512x512` Normal + `512x512` 4:4:4 ORM + `TEXCOORD_1` + `TANGENT`)
# ===========================================================================================================

ZEIJANI_8_SLOT_MATS: Dict[str, List[Dict[str, Any]]] = {
    "msh_zeijani_tuff_mason_pick": [
        {"color": "#523828", "metallic": 0.0, "roughness": 0.72, "library": "wood.mahogany"},
        {"color": "#C88E46", "metallic": 0.90, "roughness": 0.30, "relief": "cuneiform_scale", "library": "metal.bronze.cast"},
        {"color": "#6E5A44", "metallic": 0.0, "roughness": 0.64, "library": "leather.cuir_bouilli"},
    ],
    "msh_zeijani_glow_fungus_lantern": [
        {"color": "#C88E46", "metallic": 0.90, "roughness": 0.28, "pattern": "zeijani/jali", "pat_mix": 0.45, "library": "metal.bronze.cast"},
        {"color": "#72F0C0", "metallic": 0.0, "roughness": 0.20, "emissive": "#72F0C0", "emissive_energy": 2.2},
        {"color": "#5C2D58", "metallic": 0.0, "roughness": 0.76, "library": "stone.tuff.hewn"},
    ],
    "msh_zeijani_kiva_basalt_staff": [
        {"color": "#8C2438", "metallic": 0.06, "roughness": 0.38, "relief": "cuneiform_scale", "library": "stone.tuff.polished"},
        {"color": "#DCE2EA", "metallic": 0.94, "roughness": 0.22, "relief": "watered_fluted", "library": "metal.paktong.brushed"},
        {"color": "#8E5CE6", "metallic": 0.14, "roughness": 0.16, "emissive": "#72F0C0", "emissive_energy": 1.6},
    ],
    "msh_zeijani_obsidian_kopesh": [
        {"color": "#C88E46", "metallic": 0.91, "roughness": 0.28, "relief": "cuneiform_scale", "library": "metal.bronze.cast"},
        {"color": "#181A20", "metallic": 0.12, "roughness": 0.13, "library": "stone.obsidian"},
        {"color": "#DCE2EA", "metallic": 0.93, "roughness": 0.24, "library": "metal.paktong.brushed"},
    ],
    "msh_zeijani_tube_boar_spear": [
        {"color": "#523828", "metallic": 0.0, "roughness": 0.70, "library": "wood.mahogany"},
        {"color": "#C88E46", "metallic": 0.91, "roughness": 0.29, "relief": "cuneiform_scale", "library": "metal.bronze.cast"},
        {"color": "#6E5A44", "metallic": 0.0, "roughness": 0.62, "library": "leather.cuir_bouilli"},
    ],
    "msh_zeijani_kipuka_poison_bow": [
        {"color": "#465438", "metallic": 0.0, "roughness": 0.44, "library": "bone.horn"},
        {"color": "#C88E46", "metallic": 0.90, "roughness": 0.29, "relief": "cuneiform_scale", "library": "metal.bronze.cast"},
        {"color": "#EAE6DC", "metallic": 0.0, "roughness": 0.26, "library": "bone.ivory"},
    ],
    "msh_zeijani_ranj_thurible": [
        {"color": "#C88E46", "metallic": 0.90, "roughness": 0.29, "pattern": "zeijani/jali", "pat_mix": 0.48, "library": "metal.bronze.cast"},
        {"color": "#B83C24", "metallic": 0.0, "roughness": 0.34, "emissive": "#E05A2B", "emissive_energy": 1.8},
    ],
    "msh_zeijani_labyrinth_shield": [
        {"color": "#8C2438", "metallic": 0.32, "roughness": 0.42, "pattern": "zeijani/labyrinth-relief", "pat_mix": 0.72, "library": "stone.tuff.hewn"},
        {"color": "#C88E46", "metallic": 0.91, "roughness": 0.29, "relief": "cuneiform_scale", "library": "metal.bronze.cast"},
        {"color": "#DCE2EA", "metallic": 0.94, "roughness": 0.22, "relief": "watered_fluted", "library": "metal.paktong.brushed"},
    ],
}


def _synthesize_band_1k_maps(
    slot_materials: Sequence[Dict[str, Any]],
    match_512_band_layout: bool = False,
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, Optional[np.ndarray], float]:
    """Synthesize `1024x1024` linear Albedo + `512x512` ORM + `512x512` OpenGL Normal (+ `512x512` Emissive)."""
    n_slots = max(1, len(slot_materials))
    H = W = 1024
    alb = np.zeros((H, W, 3), dtype=np.float32)
    ao_1k = np.ones((H, W), dtype=np.float32)
    rgh_1k = np.full((H, W), 0.50, dtype=np.float32)
    met_1k = np.zeros((H, W), dtype=np.float32)
    nrm_1k = np.dstack([np.zeros((H, W), np.float32), np.zeros((H, W), np.float32), np.ones((H, W), np.float32)])
    em_full: Optional[np.ndarray] = None
    em_max = 0.0

    band_h = (2 * (512 // n_slots)) if match_512_band_layout else (H // n_slots)
    for si, sm in enumerate(slot_materials):
        y0 = si * band_h
        y1 = H if si == n_slots - 1 else (si + 1) * band_h
        sh = y1 - y0
        custom_fn = sm.get("custom_band_fn")
        if custom_fn is not None:
            res = custom_fn(sh, W)
            alb[y0:y1] = np.clip(res["albedo_lin"], 0.0, 1.0)
            ao_1k[y0:y1] = np.clip(res["ao"], 0.25, 1.0)
            rgh_1k[y0:y1] = np.clip(res["roughness"], 0.06, 0.96)
            met_1k[y0:y1] = np.clip(res["metallic"], 0.0, 1.0)
            nrm_s = gnat._sobel_height_to_normal(res["height"].astype(np.float32), float(res.get("normal_strength", 3.0)))
            nrm_1k[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)
            if res.get("emissive_lin") is not None:
                if em_full is None:
                    em_full = np.zeros((H, W, 3), dtype=np.float32)
                em_val = np.asarray(res["emissive_lin"], dtype=np.float32)
                em_full[y0:y1] = em_val
                em_max = max(em_max, float(em_val.max()))
            continue

        col_lin = _lin(sm["color"]) if isinstance(sm["color"], str) else np.asarray(sm["color"], dtype=np.float32)
        met = float(sm.get("metallic", 0.0))
        rgh = float(sm.get("roughness", 0.50))
        relief = str(sm.get("relief", "watered_fluted" if met > 0.5 else "quilted_kazaghand"))
        hgt_s, ao_s, _ = gnat._procedural_relief(relief, sh, W, 0.28, 0.36)
        nrm_s = gnat._sobel_height_to_normal(hgt_s, float(sm.get("relief_strength", 2.7)))
        alb_s = np.clip(col_lin[None, None, :] * (0.86 + 0.28 * hgt_s[..., None]), 0.0, 1.0)
        rgh_arr = np.full((sh, W), rgh, dtype=np.float32)

        lib_id = sm.get("library")
        if lib_id:
            lp = lib.lfs_load_library_pbr(str(lib_id), size=256)
            if lp is not None:
                if lp.get("normal_xyz") is not None:
                    lnrm = gnat._tile_sample_2d(lp["normal_xyz"], sh, W, 2.5, 2.0)
                    nrm_s = gnat._blend_rnm(nrm_s, lnrm, 0.60)
                if lp.get("roughness") is not None:
                    lrgh = gnat._tile_sample_2d(lp["roughness"], sh, W, 2.5, 2.0)
                    rgh_arr = np.clip(0.65 * rgh + 0.35 * lrgh, 0.08, 0.94)

        pat_rel = sm.get("pattern")
        if pat_rel:
            pat = lib.lfs_load_pattern_pbr(str(pat_rel), size=512)
            if pat is not None:
                rep_u = float(sm.get("pat_rep_u", 2.0))
                rep_v = float(sm.get("pat_rep_v", 1.5))
                palb = gnat._tile_sample_2d(pat["albedo_lin"], sh, W, rep_u, rep_v)
                pnrm = gnat._tile_sample_2d(pat["normal_xyz"], sh, W, rep_u, rep_v)
                mix_a = float(sm.get("pat_mix", 0.56))
                alb_s = alb_s * (1.0 - mix_a) + palb * mix_a
                nrm_s = gnat._blend_rnm(nrm_s, pnrm, 0.74)

        if sm.get("emissive") is not None:
            if em_full is None:
                em_full = np.zeros((H, W, 3), dtype=np.float32)
            ec = _lin(sm["emissive"]) if isinstance(sm["emissive"], str) else np.asarray(sm["emissive"], dtype=np.float32)
            e_en = float(sm.get("emissive_energy", 2.2))
            em_val = ec[None, None, :] * e_en * (0.80 + 0.20 * hgt_s[..., None])
            em_full[y0:y1] = em_val
            em_max = max(em_max, float(em_val.max()))

        alb[y0:y1] = np.clip(alb_s, 0.0, 1.0)
        ao_1k[y0:y1] = ao_s
        rgh_1k[y0:y1] = rgh_arr
        met_1k[y0:y1] = met
        nrm_1k[y0:y1] = np.clip(nrm_s * 0.5 + 0.5, 0.0, 1.0)

    orm_512 = np.dstack([
        np.clip(_downsample_2x(ao_1k), 0.0, 1.0),
        np.clip(_downsample_2x(rgh_1k), 0.06, 1.0),
        np.clip(_downsample_2x(met_1k), 0.0, 1.0),
    ])
    nrm_xyz_512 = _downsample_2x(nrm_1k) * 2.0 - 1.0
    nrm_xyz_512 /= np.maximum(np.linalg.norm(nrm_xyz_512, axis=-1, keepdims=True), 1e-6)
    nrm_512 = np.clip(nrm_xyz_512 * 0.5 + 0.5, 0.0, 1.0)
    em_512 = np.clip(_downsample_2x(em_full) / max(em_max, 1e-4), 0.0, 1.0) if (em_full is not None and em_max > 1e-4) else None
    return alb, orm_512, nrm_512, em_512, em_max


def _upgrade_zeijani_glb_in_place(prop_id: str) -> None:
    """Upgrade existing `msh_zeijani_*.glb` from `512x512` to `1024x1024` Albedo + `512x512` Normal/ORM non-destructively."""
    glb_p = OUT_PROPS_DIR / f"{prop_id}.glb"
    assert glb_p.is_file(), f"Missing Zeijani GLB: {glb_p}"
    j_src, b_src = glbio.read_glb(glb_p.read_bytes())

    alb, orm_512, nrm_512, em_512, em_max = _synthesize_band_1k_maps(
        ZEIJANI_8_SLOT_MATS[prop_id], match_512_band_layout=True
    )

    bvs: List[Dict[str, Any]] = []
    accs: List[Dict[str, Any]] = []
    blobs: List[bytes] = []

    def _put_arr(arr: np.ndarray, ctype: int, vtype: str, target: int, minmax: bool = False) -> int:
        raw = np.ascontiguousarray(arr).tobytes()
        bvi = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw), "target": target})
        blobs.append(raw)
        a_obj: Dict[str, Any] = {"bufferView": bvi, "componentType": ctype, "count": int(len(arr)), "type": vtype}
        if minmax:
            a_obj["min"] = [float(x) for x in arr.min(axis=0)]
            a_obj["max"] = [float(x) for x in arr.max(axis=0)]
        ai = len(accs)
        accs.append(a_obj)
        return ai

    new_meshes: List[Dict[str, Any]] = []
    for m_src in j_src.get("meshes", []):
        new_prims = []
        for pr in m_src.get("primitives", []):
            at = pr["attributes"]
            P = glbio.accessor(j_src, b_src, at["POSITION"]).astype(np.float32)
            N = glbio.accessor(j_src, b_src, at["NORMAL"]).astype(np.float32)
            UV = glbio.accessor(j_src, b_src, at["TEXCOORD_0"]).astype(np.float32)
            T = glbio.accessor(j_src, b_src, pr["indices"]).reshape(-1, 3).astype(np.int32)
            UV2 = (
                glbio.accessor(j_src, b_src, at["TEXCOORD_1"]).astype(np.float32)
                if "TEXCOORD_1" in at
                else _compute_mesh_uv2_creases(P, N, T)
            )
            TAN = gnat.compute_lengyel_tangents(P, N, UV, T)
            idx_acc = (
                _put_arr(T.reshape(-1).astype(np.uint16), 5123, "SCALAR", 34963)
                if len(P) <= 65535
                else _put_arr(T.reshape(-1).astype(np.uint32), 5125, "SCALAR", 34963)
            )
            new_prims.append({
                "attributes": {
                    "POSITION": _put_arr(P, 5126, "VEC3", 34962, minmax=True),
                    "NORMAL": _put_arr(N, 5126, "VEC3", 34962),
                    "TANGENT": _put_arr(TAN, 5126, "VEC4", 34962),
                    "TEXCOORD_0": _put_arr(UV, 5126, "VEC2", 34962),
                    "TEXCOORD_1": _put_arr(UV2, 5126, "VEC2", 34962),
                },
                "indices": idx_acc,
                "material": 0,
            })
        new_meshes.append({"name": m_src.get("name", prop_id), "primitives": new_prims})

    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []

    def _add_tex(raw_b: bytes, tag: str) -> int:
        bvi = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw_b)})
        blobs.append(raw_b)
        imi = len(images)
        images.append({"bufferView": bvi, "mimeType": "image/jpeg", "name": f"{prop_id}_{tag}"})
        txi = len(textures)
        textures.append({"sampler": 0, "source": imi})
        return txi

    tx_alb = _add_tex(_encode_jpeg_bytes(alb, True, (1024, 1024), 1), "albedo")
    tx_orm = _add_tex(_encode_jpeg_bytes(orm_512, False, (512, 512), 0), "orm")
    tx_nrm = _add_tex(_encode_jpeg_bytes(nrm_512, False, (512, 512), 1), "normal")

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
        "normalTexture": {"index": tx_nrm, "scale": 0.92},
    }
    if em_512 is not None and em_max > 1e-4:
        tx_em = _add_tex(_encode_jpeg_bytes(em_512, True, (512, 512), 1), "emissive")
        mat_def["emissiveTexture"] = {"index": tx_em}
        mat_def["emissiveFactor"] = [round(em_max, 4)] * 3

    gltf_out = {
        "asset": {"version": "2.0", "generator": "ringsea_throne_props_native.py v2"},
        "scene": j_src.get("scene", 0),
        "scenes": copy.deepcopy(j_src["scenes"]),
        "nodes": copy.deepcopy(j_src["nodes"]),
        "meshes": new_meshes,
        "materials": [mat_def],
        "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}],
        "images": images,
        "textures": textures,
        "accessors": accs,
    }
    _write_glb_bytes(glb_p, gltf_out, blobs, bvs)
    assert_glb_100pct_pbr(glb_p)


def _upgrade_existing_meshy_or_legacy_glb_v2(glb_rel: str, prop_id: str) -> None:
    """Non-destructively upgrade any existing Meshy/procedural `.glb` in `godot/data/characters/<glb_rel>`
    to `1024x1024` JPEG Q95 Albedo + `512x512` Normal + `512x512` 4:4:4 ORM + `TEXCOORD_1` + `TANGENT`,
    preserving 100% of existing vertex positions, indices, transforms, and multi-node hierarchies!"""
    glb_p = GODOT_CHAR_DIR / glb_rel
    assert glb_p.is_file(), f"Missing GLB to upgrade: {glb_p}"
    j_src, b_src = glbio.read_glb(glb_p.read_bytes())

    bvs: List[Dict[str, Any]] = []
    accs: List[Dict[str, Any]] = []
    blobs: List[bytes] = []

    def _put_arr(arr: np.ndarray, ctype: int, vtype: str, target: int, minmax: bool = False) -> int:
        raw = np.ascontiguousarray(arr).tobytes()
        bvi = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw), "target": target})
        blobs.append(raw)
        a_obj: Dict[str, Any] = {"bufferView": bvi, "componentType": ctype, "count": int(len(arr)), "type": vtype}
        if minmax:
            a_obj["min"] = [float(x) for x in arr.min(axis=0)]
            a_obj["max"] = [float(x) for x in arr.max(axis=0)]
        ai = len(accs)
        accs.append(a_obj)
        return ai

    # Preload crisp micro-detail maps for normal/albedo enrichment
    lp_brz = lib.lfs_load_library_pbr("metal.bronze.cast", size=256)
    lp_wd = lib.lfs_load_library_pbr("wood.mahogany", size=256)
    lp_ch = lib.lfs_load_library_pbr("leather.chitin.carapace", size=256)

    images_out: List[Dict[str, Any]] = []
    textures_out: List[Dict[str, Any]] = []
    materials_out: List[Dict[str, Any]] = []

    def _extract_src_img(tex_info: Optional[Dict[str, Any]]) -> Optional[Image.Image]:
        if not tex_info:
            return None
        tx = j_src["textures"][tex_info["index"]]
        im_meta = j_src["images"][tx["source"]]
        bv = j_src["bufferViews"][im_meta["bufferView"]]
        raw = b_src[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]
        return Image.open(io.BytesIO(raw)).convert("RGB")

    def _add_jpeg_raw(raw_b: bytes, tag: str) -> int:
        bvi = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw_b)})
        blobs.append(raw_b)
        imi = len(images_out)
        images_out.append({"bufferView": bvi, "mimeType": "image/jpeg", "name": f"{prop_id}_{tag}"})
        txi = len(textures_out)
        textures_out.append({"sampler": 0, "source": imi})
        return txi

    src_mats = j_src.get("materials") or [{"name": prop_id, "pbrMetallicRoughness": {}}]
    for mi, m_in in enumerate(src_mats):
        pbr_in = m_in.get("pbrMetallicRoughness", {})
        pil_alb = _extract_src_img(pbr_in.get("baseColorTexture"))
        pil_mr = _extract_src_img(pbr_in.get("metallicRoughnessTexture"))
        pil_nrm = _extract_src_img(m_in.get("normalTexture"))

        if pil_alb is None:
            bcf = pbr_in.get("baseColorFactor", [0.7, 0.7, 0.7, 1.0])[:3]
            srgb_1k = np.broadcast_to(np.asarray(bcf, dtype=np.float32), (1024, 1024, 3)).copy()
            was_upscaled = True
        else:
            was_upscaled = pil_alb.size[0] < 1024 or pil_alb.size[1] < 1024
            if pil_alb.size != (1024, 1024):
                pil_alb = pil_alb.resize((1024, 1024), Image.Resampling.LANCZOS)
            srgb_1k = np.asarray(pil_alb, dtype=np.float32) / 255.0

        # Subtle crisp 1K micro-grain enhancement when upscaling 512x512 procedural PNGs to 1024x1024
        if was_upscaled and lp_wd is not None and lp_wd.get("albedo_lin") is not None:
            g_lin = gnat._tile_sample_2d(lp_wd["albedo_lin"], 1024, 1024, 4.0, 4.0)
            g_lum = g_lin.mean(axis=-1, keepdims=True)
            g_mod = np.clip(0.96 + 0.08 * (g_lum / max(float(g_lum.mean()), 0.12)), 0.92, 1.08)
            srgb_1k = np.clip(srgb_1k * g_mod, 0.0, 1.0)

        r, g, bl = srgb_1k[..., 0], srgb_1k[..., 1], srgb_1k[..., 2]
        cmax = np.maximum(np.maximum(r, g), bl)
        cmin = np.minimum(np.minimum(r, g), bl)
        sat = (cmax - cmin) / np.maximum(cmax, 1e-4)
        lum_1k = 0.299 * r + 0.587 * g + 0.114 * bl

        # Cavity AO at 512x512 from luminance contrast
        lum_512 = _downsample_2x(lum_1k)
        blur_512 = (
            np.asarray(
                Image.fromarray(np.rint(lum_512 * 255.0).astype(np.uint8), "L").filter(ImageFilter.GaussianBlur(radius=3)),
                dtype=np.float32,
            )
            / 255.0
        )
        cav_512 = np.clip(lum_512 - blur_512, -0.35, 0.35)
        ao_synth_512 = np.clip(0.92 + 0.55 * cav_512, 0.50, 1.0).astype(np.float32)

        is_shield = "shield" in prop_id or "buckler" in prop_id
        is_obsidian = "obsidian" in prop_id
        is_ash = "ash_nomad" in prop_id

        r5, g5, b5 = _downsample_2x(r), _downsample_2x(g), _downsample_2x(bl)
        sat5 = _downsample_2x(sat)
        cmax5 = _downsample_2x(cmax)

        is_warm_metal = (r5 > 0.32) & (g5 > 0.22) & (r5 > b5 * 1.32) & (sat5 > 0.18)
        is_steel_silver = (lum_512 > 0.36) & (sat5 < 0.15) & (not is_obsidian) & (not (is_shield and is_ash))
        is_gloss_chitin_obs = ((cmax5 < 0.24) & (cmax5 > 0.02)) & (is_obsidian or is_ash)

        if pil_mr is not None:
            mr_512 = np.asarray(pil_mr.resize((512, 512), Image.Resampling.LANCZOS), dtype=np.float32) / 255.0
            ao_512 = np.clip(np.maximum(mr_512[..., 0], 0.52) * ao_synth_512, 0.48, 1.0)
            rgh_512 = np.clip(mr_512[..., 1] - 0.06 * cav_512, 0.10, 0.94)
            met_512 = np.clip(mr_512[..., 2], 0.0, 1.0)
        else:
            ao_512 = ao_synth_512
            met_512 = np.where(is_warm_metal, 0.91, np.where(is_steel_silver, 0.90, 0.00)).astype(np.float32)
            rgh_base = np.where(
                is_obsidian & (lum_512 < 0.28),
                0.14,
                np.where(
                    is_warm_metal | is_steel_silver,
                    0.24,
                    np.where(is_gloss_chitin_obs, 0.23, 0.56),
                ),
            )
            rgh_512 = np.clip(rgh_base - 0.10 * cav_512, 0.12, 0.90).astype(np.float32)

        orm_512 = np.dstack([ao_512, rgh_512, met_512]).astype(np.float32)

        # Synthesize / refine 512x512 OpenGL tangent-space normal
        hgt_512 = (0.60 * lum_512 + 0.25 * is_warm_metal.astype(np.float32) + 0.15 * is_steel_silver.astype(np.float32)).astype(np.float32)
        sobel_nxyz = gnat._sobel_height_to_normal(hgt_512, strength=2.6)
        if pil_nrm is not None:
            src_nxyz = np.asarray(pil_nrm.resize((512, 512), Image.Resampling.LANCZOS), dtype=np.float32) / 127.5 - 1.0
            src_nxyz /= np.maximum(np.linalg.norm(src_nxyz, axis=-1, keepdims=True), 1e-6)
            nxyz = gnat._blend_rnm(src_nxyz, sobel_nxyz, 0.32)
        else:
            nxyz = sobel_nxyz
            det_lp = lp_ch if is_ash else (lp_brz if ("hykkousoi" in prop_id or "mariner" in prop_id) else lp_wd)
            if det_lp is not None and det_lp.get("normal_xyz") is not None:
                dn = gnat._tile_sample_2d(det_lp["normal_xyz"], 512, 512, 4.0, 4.0)
                nxyz = gnat._blend_rnm(nxyz, dn, 0.45)
        nrm_512 = np.clip(nxyz * 0.5 + 0.5, 0.0, 1.0).astype(np.float32)

        sfx_m = "" if len(src_mats) == 1 else f"_m{mi}"
        buf_alb = io.BytesIO()
        Image.fromarray(np.rint(np.clip(srgb_1k, 0.0, 1.0) * 255.0).astype(np.uint8), "RGB").save(
            buf_alb, "JPEG", quality=95, subsampling=1, optimize=True
        )
        tx_a = _add_jpeg_raw(buf_alb.getvalue(), f"albedo{sfx_m}")
        tx_o = _add_jpeg_raw(_encode_jpeg_bytes(orm_512, False, (512, 512), 0), f"orm{sfx_m}")
        tx_n = _add_jpeg_raw(_encode_jpeg_bytes(nrm_512, False, (512, 512), 1), f"normal{sfx_m}")

        materials_out.append({
            "name": m_in.get("name", prop_id),
            "doubleSided": bool(m_in.get("doubleSided", True)),
            "pbrMetallicRoughness": {
                "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                "baseColorTexture": {"index": tx_a},
                "metallicFactor": 1.0,
                "roughnessFactor": 1.0,
                "metallicRoughnessTexture": {"index": tx_o},
            },
            "occlusionTexture": {"index": tx_o, "strength": 0.90},
            "normalTexture": {"index": tx_n, "scale": 0.92},
        })

    meshes_out: List[Dict[str, Any]] = []
    for m_src in j_src.get("meshes", []):
        prims_out = []
        for pr in m_src.get("primitives", []):
            at = pr["attributes"]
            P = glbio.accessor(j_src, b_src, at["POSITION"]).astype(np.float32)
            N = glbio.accessor(j_src, b_src, at["NORMAL"]).astype(np.float32)
            UV = glbio.accessor(j_src, b_src, at["TEXCOORD_0"]).astype(np.float32)
            T = glbio.accessor(j_src, b_src, pr["indices"]).reshape(-1, 3).astype(np.int32)
            UV2 = _compute_mesh_uv2_creases(P, N, T)
            TAN = gnat.compute_lengyel_tangents(P, N, UV, T)
            idx_acc = (
                _put_arr(T.reshape(-1).astype(np.uint16), 5123, "SCALAR", 34963)
                if len(P) <= 65535
                else _put_arr(T.reshape(-1).astype(np.uint32), 5125, "SCALAR", 34963)
            )
            prims_out.append({
                "attributes": {
                    "POSITION": _put_arr(P, 5126, "VEC3", 34962, minmax=True),
                    "NORMAL": _put_arr(N, 5126, "VEC3", 34962),
                    "TANGENT": _put_arr(TAN, 5126, "VEC4", 34962),
                    "TEXCOORD_0": _put_arr(UV, 5126, "VEC2", 34962),
                    "TEXCOORD_1": _put_arr(UV2, 5126, "VEC2", 34962),
                },
                "indices": idx_acc,
                "material": min(int(pr.get("material", 0)), len(materials_out) - 1),
            })
        meshes_out.append({"name": m_src.get("name", prop_id), "primitives": prims_out})

    gltf_out = {
        "asset": {"version": "2.0", "generator": "ringsea_throne_props_native.py v2"},
        "scene": j_src.get("scene", 0),
        "scenes": copy.deepcopy(j_src["scenes"]),
        "nodes": copy.deepcopy(j_src["nodes"]),
        "meshes": meshes_out,
        "materials": materials_out,
        "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}],
        "images": images_out,
        "textures": textures_out,
        "accessors": accs,
    }
    _write_glb_bytes(glb_p, gltf_out, blobs, bvs)
    assert_glb_100pct_pbr(glb_p)


# ===========================================================================================================
# 2. SCULPTED 3D GEOMETRY PRIMITIVES & CUSTOM CULTURAL RELIEF BANDS FOR PART 2
# ===========================================================================================================

def add_swept_tube(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Tuple[float, float, float]],
    radii: Sequence[Tuple[float, float]],
    mat_slot: int = 0,
    n_seg: int = 16,
    cap_ends: bool = True,
    twist_rad: float = 0.0,
    flute_amp: float = 0.0,
    flute_freq: int = 6,
) -> None:
    pts_c = np.asarray(spine_pts, dtype=np.float64)
    r_arr = np.asarray(radii, dtype=np.float64)
    if cap_ends:
        t0 = pts_c[1] - pts_c[0]
        t0 /= max(float(np.linalg.norm(t0)), 1e-9)
        t1 = pts_c[-1] - pts_c[-2]
        t1 /= max(float(np.linalg.norm(t1)), 1e-9)
        pts_c = np.vstack([pts_c[0] - t0 * 0.0018, pts_c, pts_c[-1] + t1 * 0.0018])
        r_arr = np.vstack([[r_arr[0] * 0.04], r_arr, [r_arr[-1] * 0.04]])

    Rn = len(pts_c)
    Cn = n_seg + 1
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    prev_n = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    for i in range(Rn):
        tang = (pts_c[1] - pts_c[0]) if i == 0 else ((pts_c[-1] - pts_c[-2]) if i == Rn - 1 else (pts_c[i + 1] - pts_c[i - 1]))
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
        vc = i / float(max(Rn - 1, 1))
        for j in range(Cn):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang + twist_rad * vc)
            grid[i, j] = pts_c[i] + n_vec * (math.cos(ang) * rn * fl) + b_vec * (math.sin(ang) * rb * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def add_helical_cord(
    mesh: gnat.NativePropMesh,
    y0: float,
    y1: float,
    rx: float,
    rz: float,
    turns: float,
    r_cord: float,
    mat_slot: int,
    n_steps: int = 24,
    n_seg: int = 8,
    axis: str = "y",
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
) -> None:
    ox, oy, oz = offset
    pts = []
    for i in range(n_steps):
        t = i / float(max(n_steps - 1, 1))
        ang = t * turns * 2.0 * math.pi
        ax_v = y0 + (y1 - y0) * t
        if axis == "y":
            pts.append((ox + math.cos(ang) * rx, oy + ax_v, oz + math.sin(ang) * rz))
        else:
            pts.append((ox + math.cos(ang) * rx, oy + math.sin(ang) * rz, oz + ax_v))
    add_swept_tube(mesh, pts, [(r_cord, r_cord)] * n_steps, mat_slot=mat_slot, n_seg=n_seg, flute_amp=0.12, flute_freq=3, twist_rad=14.0)


def add_lathe_y(
    mesh: gnat.NativePropMesh,
    profile_yr: Sequence[Tuple[float, float]],
    n_seg: int = 24,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale_xz: Tuple[float, float] = (1.0, 1.0),
    flute_amp: float = 0.0,
    flute_freq: int = 8,
) -> None:
    Rn = len(profile_yr)
    Cn = n_seg + 1
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    ox, oy, oz = offset
    sx, sz = scale_xz
    for i, (yv, rv) in enumerate(profile_yr):
        vc = i / float(max(Rn - 1, 1))
        for j in range(Cn):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
            grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + yv, oz + math.sin(ang) * rv * sz * fl)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def add_lathe_z(
    mesh: gnat.NativePropMesh,
    profile_zr: Sequence[Tuple[float, float]],
    n_seg: int = 24,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
    scale_xy: Tuple[float, float] = (1.0, 1.0),
    flute_amp: float = 0.0,
    flute_freq: int = 8,
) -> None:
    Rn = len(profile_zr)
    Cn = n_seg + 1
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    ox, oy, oz = offset
    sx, sy = scale_xy
    for i, (zv, rv) in enumerate(profile_zr):
        vc = i / float(max(Rn - 1, 1))
        for j in range(Cn):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            fl = 1.0 + flute_amp * math.cos(flute_freq * ang) * math.sin(vc * math.pi)
            grid[i, j] = (ox + math.cos(ang) * rv * sx * fl, oy + math.sin(ang) * rv * sy * fl, oz + zv)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def add_lathe_x(
    mesh: gnat.NativePropMesh,
    profile_xr: Sequence[Tuple[float, float]],
    n_seg: int = 24,
    mat_slot: int = 0,
    offset: Tuple[float, float, float] = (0.0, 0.0, 0.0),
) -> None:
    Rn = len(profile_xr)
    Cn = n_seg + 1
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    ox, oy, oz = offset
    for i, (xv, rv) in enumerate(profile_xr):
        vc = i / float(max(Rn - 1, 1))
        for j in range(Cn):
            ang = (j % n_seg) * (2.0 * math.pi / n_seg)
            grid[i, j] = (ox + xv, oy + math.cos(ang) * rv, oz + math.sin(ang) * rv)
            uvs[i, j] = (j / float(n_seg), vc)
            uv2s[i, j] = (0.0, 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_slot, uv2s=uv2s)


def add_torus_link(
    mesh: gnat.NativePropMesh,
    center: Tuple[float, float, float],
    r_maj_a: float,
    r_maj_b: float,
    r_tube: float,
    plane: str,
    mat_slot: int,
    n_maj: int = 16,
    n_seg: int = 8,
    arc_rad: float = 2.0 * math.pi,
    ang0: float = 0.0,
) -> None:
    cx, cy, cz = center
    closed = abs(arc_rad - 2.0 * math.pi) < 1e-4
    steps = (n_maj + 1) if closed else n_maj
    pts = []
    for k in range(steps):
        ang = ang0 + (k / float(n_maj if closed else max(n_maj - 1, 1))) * arc_rad
        ca, sa = math.cos(ang), math.sin(ang)
        if plane == "yz":
            pts.append((cx, cy + ca * r_maj_a, cz + sa * r_maj_b))
        elif plane == "xz":
            pts.append((cx + ca * r_maj_a, cy, cz + sa * r_maj_b))
        else:
            pts.append((cx + ca * r_maj_a, cy + sa * r_maj_b, cz))
    add_swept_tube(mesh, pts, [(r_tube, r_tube)] * len(pts), mat_slot=mat_slot, n_seg=n_seg, cap_ends=not closed)


def add_fullered_blade(
    mesh: gnat.NativePropMesh,
    spine_pts: Sequence[Tuple[float, float, float]],
    widths: Sequence[float],
    thicks: Sequence[float],
    edge_dir: Tuple[float, float, float] = (0.0, 0.0, 1.0),
    mat_blade: int = 0,
    double_edged: bool = False,
) -> None:
    pts = np.asarray(spine_pts, dtype=np.float64)
    ed = np.asarray(edge_dir, dtype=np.float64)
    ed /= max(float(np.linalg.norm(ed)), 1e-9)
    Rn = len(pts)
    Cn = 9
    grid = np.zeros((Rn, Cn, 3), dtype=np.float32)
    uvs = np.zeros((Rn, Cn, 2), dtype=np.float32)
    uv2s = np.zeros((Rn, Cn, 2), dtype=np.float32)
    sec_e = [1.0, 0.48, 0.0, -0.48, -1.0, -0.48, 0.0, 0.48, 1.0] if double_edged else [1.0, 0.52, 0.0, -0.45, -0.56, -0.45, 0.0, 0.52, 1.0]
    sec_s = [0.0, 0.55, 1.0, 0.55, 0.0, -0.55, -1.0, -0.55, 0.0] if double_edged else [0.0, 0.42, 1.0, 0.88, 0.0, -0.88, -1.0, -0.42, 0.0]
    for i in range(Rn):
        tang = (pts[1] - pts[0]) if i == 0 else ((pts[-1] - pts[-2]) if i == Rn - 1 else (pts[i + 1] - pts[i - 1]))
        tang /= max(float(np.linalg.norm(tang)), 1e-9)
        e_vec = ed - tang * float(np.dot(ed, tang))
        e_vec /= max(float(np.linalg.norm(e_vec)), 1e-9)
        s_vec = np.cross(tang, e_vec)
        s_vec /= max(float(np.linalg.norm(s_vec)), 1e-9)
        w, th = float(widths[i]), 0.5 * float(thicks[i])
        vc = i / float(max(Rn - 1, 1))
        for j in range(Cn):
            grid[i, j] = pts[i] + e_vec * (sec_e[j] * w) + s_vec * (sec_s[j] * th)
            uvs[i, j] = (j / 8.0, vc)
            uv2s[i, j] = (1.0 if j in (0, 8) else (-1.0 if j == 4 else 0.0), 2.0 * vc - 1.0)
    mesh._append_grid(grid, uvs, mat_blade, uv2s=uv2s)


def export_sculpted_prop_glb_v2(
    prop_id: str,
    mesh: gnat.NativePropMesh,
    slot_materials: Sequence[Dict[str, Any]],
    prop_meta: Dict[str, Any],
    tassel_spec: Optional[Tuple[Tuple[float, float, float], float, float, gnat.NativePropMesh, gnat.NativePropMesh]] = None,
    stage_nodes: Optional[Sequence[Tuple[str, gnat.NativePropMesh, Tuple[float, float, float], Dict[str, Any]]]] = None,
    marker_nodes: Optional[Sequence[Tuple[str, Tuple[float, float, float], Dict[str, Any]]]] = None,
) -> Dict[str, Any]:
    """Export a sculpted `1024x1024` JPEG Q95 Albedo + `512x512` Normal + `512x512` 4:4:4 ORM prop `.glb`."""
    OUT_PROPS_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_PROPS_DIR / f"{prop_id}.glb"

    n_slots = max(1, len(slot_materials))
    H = W = 1024
    band_h = H // n_slots
    alb, orm_512, nrm_512, em_512, em_max = _synthesize_band_1k_maps(slot_materials, match_512_band_layout=False)

    bvs: List[Dict[str, Any]] = []
    accs: List[Dict[str, Any]] = []
    blobs: List[bytes] = []

    def _put_arr(arr: np.ndarray, ctype: int, vtype: str, target: int, minmax: bool = False) -> int:
        raw = np.ascontiguousarray(arr).tobytes()
        bvi = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw), "target": target})
        blobs.append(raw)
        a_obj: Dict[str, Any] = {"bufferView": bvi, "componentType": ctype, "count": int(len(arr)), "type": vtype}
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
        assert len(P_all) < 65535, f"{prop_id}:{m_name} exceeds u16 index limit ({len(P_all)})"
        T_all = np.concatenate(m_obj.T, axis=0).astype(np.uint16)

        UV_all = UV_raw.copy()
        for si in range(n_slots):
            mask = M_all == si
            v0 = (si * band_h + 2.5) / H
            v1 = (((si + 1) * band_h if si < n_slots - 1 else H) - 2.5) / H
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

    gltf_meshes: List[Dict[str, Any]] = [_emit_mesh_obj(mesh, prop_id)]
    gltf_nodes: List[Dict[str, Any]] = [{"name": prop_id, "mesh": 0}]
    root_children: List[int] = []

    if tassel_spec is not None:
        sock_xyz, l1_v, l2_v, m_t1, m_t2 = tassel_spec
        m1_i = len(gltf_meshes)
        gltf_meshes.append(_emit_mesh_obj(m_t1, "Tassel_0"))
        m2_i = len(gltf_meshes)
        gltf_meshes.append(_emit_mesh_obj(m_t2, "Tassel_0_tip"))
        n1_i = len(gltf_nodes)
        n2_i = n1_i + 1
        root_children.append(n1_i)
        gltf_nodes.append({
            "name": "Tassel_0",
            "mesh": m1_i,
            "translation": [round(float(x), 4) for x in sock_xyz],
            "children": [n2_i],
            "extras": {"l1": round(float(l1_v), 4), "l2": round(float(l2_v), 4)},
        })
        gltf_nodes.append({
            "name": "Tassel_0_tip",
            "mesh": m2_i,
            "translation": [0.0, 0.0, round(float(l1_v), 4)],
        })

    if stage_nodes is not None:
        for st_name, st_mesh, st_tr, st_ex in stage_nodes:
            m_i = len(gltf_meshes)
            gltf_meshes.append(_emit_mesh_obj(st_mesh, f"{st_name}_mesh"))
            nd_i = len(gltf_nodes)
            root_children.append(nd_i)
            nd_obj: Dict[str, Any] = {"name": st_name, "mesh": m_i, "extras": dict(st_ex)}
            if any(abs(float(c)) > 1e-6 for c in st_tr):
                nd_obj["translation"] = [round(float(c), 4) for c in st_tr]
            gltf_nodes.append(nd_obj)

    if marker_nodes is not None:
        for mk_name, mk_tr, mk_ex in marker_nodes:
            nd_i = len(gltf_nodes)
            root_children.append(nd_i)
            gltf_nodes.append({
                "name": mk_name,
                "translation": [round(float(c), 4) for c in mk_tr],
                "extras": dict(mk_ex),
            })

    if root_children:
        gltf_nodes[0]["children"] = root_children

    images: List[Dict[str, Any]] = []
    textures: List[Dict[str, Any]] = []

    def _add_tex(raw_b: bytes, tag: str) -> int:
        bvi = len(bvs)
        bvs.append({"buffer": 0, "byteOffset": 0, "byteLength": len(raw_b)})
        blobs.append(raw_b)
        imi = len(images)
        images.append({"bufferView": bvi, "mimeType": "image/jpeg", "name": f"{prop_id}_{tag}"})
        txi = len(textures)
        textures.append({"sampler": 0, "source": imi})
        return txi

    tx_alb = _add_tex(_encode_jpeg_bytes(alb, True, (1024, 1024), 1), "albedo")
    tx_orm = _add_tex(_encode_jpeg_bytes(orm_512, False, (512, 512), 0), "orm")
    tx_nrm = _add_tex(_encode_jpeg_bytes(nrm_512, False, (512, 512), 1), "normal")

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
        "normalTexture": {"index": tx_nrm, "scale": 0.92},
    }
    if em_512 is not None and em_max > 1e-4:
        tx_em = _add_tex(_encode_jpeg_bytes(em_512, True, (512, 512), 1), "emissive")
        mat_def["emissiveTexture"] = {"index": tx_em}
        mat_def["emissiveFactor"] = [round(em_max, 4)] * 3

    gltf_j = {
        "asset": {"version": "2.0", "generator": "ringsea_throne_props_native.py v2"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": gltf_nodes,
        "meshes": gltf_meshes,
        "materials": [mat_def],
        "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071}],
        "images": images,
        "textures": textures,
        "accessors": accs,
    }
    _write_glb_bytes(out_path, gltf_j, blobs, bvs)
    assert_glb_100pct_pbr(out_path)

    rec = dict(prop_meta)
    rec["id"] = prop_id
    rec.setdefault("name", rec.get("label", prop_id))
    rec.setdefault("slot", "hand")
    rec["glb"] = f"pieces/props/{prop_id}.glb"
    rec.setdefault("grip", "fist")
    rec["godot_native"] = True
    del alb, orm_512, nrm_512, em_512
    gc.collect()
    return rec


# --- Custom In-World Script & Iconography Band Synthesizers (`0%` English!) ---

def band_zeijani_tuff_cuneiform() -> Callable[[int, int], Dict[str, Any]]:
    """Hewn cream volcanic tuff bezel carved with 25-wedge Zeijani cuneiform & Spiral-in-Stepped-Arch (`0%` iron, `0` English)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh_h), _hex_u8("#e6ddd0"))
        h_im = Image.new("L", (W, sh_h), 172)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)
        rose = _hex_u8("#8c2438")
        cop = _hex_u8("#c86d3b")
        bh = max(3, sh_h // 14)
        dc.rectangle([0, bh, W, bh * 2], fill=cop)
        dc.rectangle([0, sh_h - bh * 2, W, sh_h - bh], fill=cop)
        dh.rectangle([0, bh, W, bh * 2], fill=232)
        dh.rectangle([0, sh_h - bh * 2, W, sh_h - bh], fill=232)
        for ci in range(12):
            cx = int((ci + 0.5) * W / 12.0)
            cy = sh_h // 2
            w_sz = max(6, sh_h // 6)
            dc.polygon([(cx - w_sz, cy - w_sz // 2), (cx - w_sz // 4, cy), (cx - w_sz, cy + w_sz // 2)], fill=rose)
            dc.line([(cx - w_sz // 3, cy), (cx + w_sz, cy)], fill=rose, width=max(2, sh_h // 32))
            dh.polygon([(cx - w_sz, cy - w_sz // 2), (cx - w_sz // 4, cy), (cx - w_sz, cy + w_sz // 2)], fill=84)
            dh.line([(cx - w_sz // 3, cy), (cx + w_sz, cy)], fill=84, width=max(2, sh_h // 32))
            if ci % 2 == 0:
                dc.polygon([(cx + w_sz // 3, cy - w_sz), (cx + w_sz, cy - w_sz // 3), (cx + w_sz // 3, cy - w_sz // 4)], fill=rose)
                dh.polygon([(cx + w_sz // 3, cy - w_sz), (cx + w_sz, cy - w_sz // 3), (cx + w_sz // 3, cy - w_sz // 4)], fill=84)
        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        is_cop = hgt > 0.86
        rgh = np.where(is_cop, 0.28, 0.64).astype(np.float32)
        met = np.where(is_cop, 0.90, 0.00).astype(np.float32)
        ao = np.clip(0.68 + 0.32 * hgt, 0.52, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.2}
    return _fn


def band_andaru_blue_wedge_parchment() -> Callable[[int, int], Dict[str, Any]]:
    """Pale cured beetle-parchment painted with cobalt-blue 25-wedge Andarū cuneiform columns (`0` English!)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh_h), _hex_u8("#ebe2c8"))
        h_im = Image.new("L", (W, sh_h), 156)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)
        ink = _hex_u8("#1a468c")
        och = _hex_u8("#b85a24")
        # Border double rules
        m_px = max(6, sh_h // 12)
        dc.rectangle([m_px, m_px, W - m_px, sh_h - m_px], outline=och, width=max(2, sh_h // 48))
        dh.rectangle([m_px, m_px, W - m_px, sh_h - m_px], outline=130, width=max(2, sh_h // 48))
        # 4 rows x 14 columns of 25-wedge blue-ink glyphs
        for ri in range(4):
            ry = int(sh_h * (0.22 + 0.19 * ri))
            dc.line([(m_px * 2, ry + 8), (W - m_px * 2, ry + 8)], fill=_hex_u8("#cfc2a4"), width=1)
            for ci in range(14):
                cx = int(W * (0.09 + 0.06 * ci))
                g_kind = (ri * 7 + ci * 5) % 5
                dc.polygon([(cx - 8, ry - 5), (cx - 1, ry), (cx - 8, ry + 5)], fill=ink)
                dc.line([(cx - 3, ry), (cx + 9, ry)], fill=ink, width=2)
                dh.line([(cx - 3, ry), (cx + 9, ry)], fill=124, width=2)
                if g_kind in (1, 3, 4):
                    dc.polygon([(cx + 2, ry - 9), (cx + 6, ry - 9), (cx + 4, ry + 4)], fill=ink)
                if g_kind in (2, 4):
                    dc.polygon([(cx + 6, ry - 4), (cx + 12, ry - 1), (cx + 7, ry + 3)], fill=och if ci % 5 == 0 else ink)
        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        rgh = np.where(hgt < 0.52, 0.42, 0.68).astype(np.float32)
        ao = np.clip(0.84 + 0.16 * hgt, 0.72, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin, "roughness": rgh, "metallic": np.zeros((sh_h, W), np.float32), "height": hgt, "ao": ao, "normal_strength": 2.4}
    return _fn


def band_port_mira_truce_compass() -> Callable[[int, int], Dict[str, Any]]:
    """Port Mira 50-km Truce brass compass-rose & salvage-grapnel emblem (`0` English!)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh_h), _hex_u8("#233244"))
        h_im = Image.new("L", (W, sh_h), 124)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)
        brs = _hex_u8("#e2b448")
        wax = _hex_u8("#9e2226")
        cx, cy = W * 0.5, sh_h * 0.5
        rr = min(W, sh_h) * 0.38
        dc.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=wax, outline=brs, width=max(3, sh_h // 24))
        dh.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=165, outline=235, width=max(3, sh_h // 24))
        for k in range(8):
            ang = k * (math.pi / 4.0)
            r_tip = rr * (0.86 if k % 2 == 0 else 0.58)
            p_tip = (cx + math.cos(ang) * r_tip, cy + math.sin(ang) * r_tip)
            p_l = (cx + math.cos(ang + 0.28) * rr * 0.20, cy + math.sin(ang + 0.28) * rr * 0.20)
            p_r = (cx + math.cos(ang - 0.28) * rr * 0.20, cy + math.sin(ang - 0.28) * rr * 0.20)
            dc.polygon([p_l, p_tip, p_r], fill=brs)
            dh.polygon([p_l, p_tip, p_r], fill=242)
        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        is_brs = hgt > 0.88
        rgh = np.where(is_brs, 0.22, 0.42).astype(np.float32)
        met = np.where(is_brs, 0.92, 0.00).astype(np.float32)
        ao = np.clip(0.80 + 0.20 * hgt, 0.65, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}
    return _fn


def band_hooked_sun_pirate() -> Callable[[int, int], Dict[str, Any]]:
    """Gold-on-Black *Hooked Sun* / *Bloody Ruephus* skull-and-boarding-hook wax stamp (`0` English!)."""
    def _fn(sh_h: int, W: int) -> Dict[str, Any]:
        col_im = Image.new("RGB", (W, sh_h), _hex_u8("#171516"))
        h_im = Image.new("L", (W, sh_h), 120)
        dc = ImageDraw.Draw(col_im)
        dh = ImageDraw.Draw(h_im)
        gld = _hex_u8("#eab838")
        cx, cy = W * 0.5, sh_h * 0.5
        rr = min(W, sh_h) * 0.36
        dc.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=gld, width=max(3, sh_h // 26))
        dh.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=232, width=max(3, sh_h // 26))
        # 8 hooked sun-rays curving clockwise
        for k in range(8):
            ang = k * (math.pi / 4.0)
            p0 = (cx + math.cos(ang) * rr * 0.42, cy + math.sin(ang) * rr * 0.42)
            p1 = (cx + math.cos(ang + 0.18) * rr * 0.84, cy + math.sin(ang + 0.18) * rr * 0.84)
            p2 = (cx + math.cos(ang + 0.46) * rr * 0.68, cy + math.sin(ang + 0.46) * rr * 0.68)
            dc.line([p0, p1, p2], fill=gld, width=max(3, sh_h // 28))
            dh.line([p0, p1, p2], fill=238, width=max(3, sh_h // 28))
        dc.ellipse([cx - rr * 0.32, cy - rr * 0.34, cx + rr * 0.32, cy + rr * 0.28], fill=gld)
        dh.ellipse([cx - rr * 0.32, cy - rr * 0.34, cx + rr * 0.32, cy + rr * 0.28], fill=242)
        for sx in (-1, 1):
            ex = cx + sx * rr * 0.12
            dc.ellipse([ex - rr * 0.07, cy - rr * 0.10, ex + rr * 0.07, cy + rr * 0.04], fill=_hex_u8("#171516"))
            dh.ellipse([ex - rr * 0.07, cy - rr * 0.10, ex + rr * 0.07, cy + rr * 0.04], fill=90)
        srgb = np.asarray(col_im, dtype=np.float32) / 255.0
        alb_lin = np.power(np.clip(srgb, 0.0, 1.0), 2.2)
        hgt = np.asarray(h_im, dtype=np.float32) / 255.0
        is_gld = hgt > 0.84
        rgh = np.where(is_gld, 0.22, 0.38).astype(np.float32)
        met = np.where(is_gld, 0.92, 0.00).astype(np.float32)
        ao = np.clip(0.82 + 0.18 * hgt, 0.66, 1.0).astype(np.float32)
        return {"albedo_lin": alb_lin, "roughness": rgh, "metallic": met, "height": hgt, "ao": ao, "normal_strength": 3.0}
    return _fn


# ===========================================================================================================
# 3. PART 2: BUILD ALL 24 NET-NEW 1K PBR CULTURAL TOOLS & `Sip_*` / `Bite_*` EDIBLES
# ===========================================================================================================

def build_24_new_ringsea_throne_props() -> Dict[str, Dict[str, Any]]:
    built: Dict[str, Dict[str, Any]] = {}

    MAT_ZEIJ_COPPER = {"color": "#C86D3B", "metallic": 0.92, "roughness": 0.26, "relief": "cuneiform_scale", "library": "metal.copper.mantra"}
    MAT_ZEIJ_BRONZE = {"color": "#C88E46", "metallic": 0.91, "roughness": 0.28, "relief": "cuneiform_scale", "library": "metal.bronze.cast"}
    MAT_ZEIJ_SILBARU = {"color": "#DCE2EA", "metallic": 0.95, "roughness": 0.20, "relief": "watered_fluted", "library": "metal.paktong.brushed"}
    MAT_ZEIJ_OBSIDIAN = {"color": "#161820", "metallic": 0.10, "roughness": 0.10, "library": "stone.obsidian"}
    MAT_BRASS = {"color": "#DBA642", "metallic": 0.93, "roughness": 0.23, "relief": "watered_fluted", "library": "metal.gold"}
    MAT_TEAK = {"color": "#5B3822", "metallic": 0.00, "roughness": 0.56, "library": "wood.mahogany"}
    MAT_SENNIT = {"color": "#9E7A4C", "metallic": 0.00, "roughness": 0.78, "library": "fibre.rope.twist"}
    MAT_NACRE = {"color": "#F0EEE6", "metallic": 0.04, "roughness": 0.16, "library": "shell.nacre"}
    MAT_PANDAN = {"color": "#456F36", "metallic": 0.00, "roughness": 0.52, "library": "straw.plaited"}

    # -------------------------------------------------------------------------------------------------------
    # 1. `zj_bronze_skylight_mirror` (Zeijani — cast bronze & polished obsidian heliostat mirror, 0% iron!)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.135, 0.005), (-0.115, 0.020), (-0.085, 0.014), (0.075, 0.015), (0.100, 0.022)], n_seg=20, mat_slot=0)
    add_helical_cord(m, -0.070, 0.055, 0.016, 0.016, 4.5, 0.0028, mat_slot=2, n_steps=20)
    # Stepped-arch tin-bronze trunnion fork (`y = 0.095..0.245`)
    for sgn in (-1.0, 1.0):
        add_swept_tube(
            m,
            [(0.0, 0.095, 0.0), (0.0, 0.135, sgn * 0.088), (0.0, 0.245, sgn * 0.106)],
            [(0.010, 0.010), (0.009, 0.012), (0.008, 0.010)],
            mat_slot=1, n_seg=12,
        )
    # Carved cream-tuff cuneiform wedge bezel (`r = 0.098`, centered at `y = 0.245`, axis along `X`)
    add_lathe_x(m, [(-0.013, 0.092), (-0.010, 0.100), (0.010, 0.100), (0.013, 0.092)], n_seg=28, mat_slot=3, offset=(0.0, 0.245, 0.0))
    # Stepped-arch bronze crown crest atop mirror bezel
    m.add_box((0.0, 0.352, 0.0), (0.010, 0.016, 0.046), mat_slot=1, bevel=0.003)
    m.add_box((0.0, 0.372, 0.0), (0.009, 0.012, 0.026), mat_slot=2, bevel=0.002)
    # Dual-face heliostat: `+X` polished mirror-black obsidian, `-X` burnished speculum-Ṣilbaru/bronze!
    add_lathe_x(m, [(0.002, 0.086), (0.011, 0.084), (0.012, 0.003)], n_seg=28, mat_slot=4, offset=(0.0, 0.245, 0.0))
    add_lathe_x(m, [(-0.012, 0.003), (-0.011, 0.084), (-0.002, 0.086)], n_seg=28, mat_slot=2, offset=(0.0, 0.245, 0.0))
    built["zj_bronze_skylight_mirror"] = export_sculpted_prop_glb_v2(
        "zj_bronze_skylight_mirror", m,
        [MAT_ZEIJ_COPPER, MAT_ZEIJ_BRONZE, MAT_ZEIJ_SILBARU, {"custom_band_fn": band_zeijani_tuff_cuneiform()}, MAT_ZEIJ_OBSIDIAN],
        {
            "label": "Zeijani Cast-Bronze, Tuff-Bezel & Polished Obsidian Heliostat Mirror",
            "hand": "R", "kind": "tool", "grip": "fist", "blade": [0.12, 0.38],
            "people": "zeijani", "culture_label": "Zeijani (Dhelv & Zey'danin)", "subset": "Zeijani Subterranean Tools & Edibles",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 2. `zj_co2_canary_wicker_cage` (Zeijani — cave-reed & copper-wire dead-air canary cage, 0% iron!)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_torus_link(m, (0.0, 0.0, 0.018), 0.032, 0.022, 0.0055, "yz", mat_slot=0)
    # Stepped-arch copper crown (`z = 0.038..0.068`) & cream-tuff floor pan (`z = 0.222..0.248`)
    add_lathe_z(m, [(0.036, 0.006), (0.046, 0.036), (0.062, 0.068), (0.072, 0.076)], n_seg=24, mat_slot=0)
    add_lathe_z(m, [(0.218, 0.078), (0.236, 0.074), (0.248, 0.056), (0.252, 0.005)], n_seg=24, mat_slot=2)
    # 8 woven cave-reed & copper-wire ribs + 3 horizontal wicker hoop-rings (`z = 0.072..0.220`)
    for hz in (0.105, 0.148, 0.190):
        add_torus_link(m, (0.0, 0.0, hz), 0.076, 0.076, 0.0042, "xy", mat_slot=1, n_maj=20)
    for kr in range(8):
        ang = kr * (math.pi / 4.0)
        ca, sa = math.cos(ang), math.sin(ang)
        add_swept_tube(
            m,
            [(ca * 0.072, sa * 0.072, 0.070), (ca * 0.078, sa * 0.078, 0.148), (ca * 0.074, sa * 0.074, 0.222)],
            [(0.0035, 0.0035)] * 3,
            mat_slot=0 if kr % 2 == 0 else 1, n_seg=8,
        )
    # Internal copper perch bar (`z = 0.172`) + sculpted yellow CO2-sentinel cave-finch w/ 3D glossy eyes!
    add_swept_tube(m, [(0.0, -0.064, 0.172), (0.0, 0.064, 0.172)], [(0.004, 0.004)] * 2, mat_slot=0, n_seg=8)
    # Bird body + head + tail + beak + skull-proud 3D eyes
    add_swept_tube(
        m,
        [(-0.022, 0.0, 0.168), (0.0, 0.0, 0.152), (0.020, 0.0, 0.138), (0.028, 0.0, 0.128)],
        [(0.006, 0.010), (0.018, 0.020), (0.015, 0.015), (0.004, 0.004)],
        mat_slot=3, n_seg=14,
    )
    add_swept_tube(m, [(-0.018, 0.0, 0.166), (-0.046, 0.0, 0.184)], [(0.005, 0.011), (0.002, 0.007)], mat_slot=3, n_seg=8)
    add_swept_tube(m, [(0.027, 0.0, 0.128), (0.039, 0.0, 0.130)], [(0.0045, 0.0045), (0.001, 0.001)], mat_slot=0, n_seg=8)
    for sgn_e in (-1.0, 1.0):
        add_lathe_y(m, [(-0.003, 0.001), (0.0, 0.0035), (0.003, 0.001)], n_seg=10, mat_slot=4, offset=(0.022, sgn_e * 0.012, 0.134))
    built["zj_co2_canary_wicker_cage"] = export_sculpted_prop_glb_v2(
        "zj_co2_canary_wicker_cage", m,
        [
            MAT_ZEIJ_COPPER,
            {"color": "#B89A64", "metallic": 0.00, "roughness": 0.76, "library": "fibre.wicker"},
            {"custom_band_fn": band_zeijani_tuff_cuneiform()},
            {"color": "#E6BE38", "metallic": 0.00, "roughness": 0.58, "relief": "quilted_kazaghand"},
            {"color": "#121318", "metallic": 0.04, "roughness": 0.05, "relief": ""},
        ],
        {
            "label": "Zeijani Cave-Reed & Copper-Wire Dead-Air Canary Sentinel Cage",
            "hand": "L", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.082, 0.082, 0.255],
            "people": "zeijani", "culture_label": "Zeijani (Dhelv & Zey'danin)", "subset": "Zeijani Subterranean Tools & Edibles",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 3. `Sip_ZeijaniAlecapGlassGoblet` (Zeijani — blown lamp-glass & copper goblet of purple alecap, 0% iron!)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    gx = 0.026
    # Hammered copper & Ṣilbaru stepped-arch filigree foot (`y = -0.086..+0.018`) + blown iridescent lamp-glass bell (`y = 0.015..0.118`)
    add_lathe_y(
        m,
        [(-0.086, 0.004), (-0.082, 0.044), (-0.072, 0.038), (-0.056, 0.016), (-0.016, 0.013), (0.002, 0.021), (0.018, 0.016)],
        n_seg=32, mat_slot=0, offset=(gx, 0.0, 0.0), flute_amp=0.05, flute_freq=8,
    )
    add_lathe_y(m, [(-0.004, 0.022), (0.006, 0.022)], n_seg=28, mat_slot=1, offset=(gx, 0.0, 0.0))
    glass_prof = [
        (0.014, 0.015), (0.036, 0.040), (0.068, 0.052), (0.102, 0.056),
        (0.118, 0.058), (0.119, 0.053), (0.084, 0.047), (0.042, 0.032), (0.022, 0.004),
    ]
    add_lathe_y(m, glass_prof, n_seg=32, mat_slot=2, offset=(gx, 0.0, 0.0), flute_amp=0.035, flute_freq=12)
    add_lathe_y(m, [(0.113, 0.057), (0.119, 0.059), (0.120, 0.054)], n_seg=32, mat_slot=1, offset=(gx, 0.0, 0.0))
    sip_zj = []
    for sk_i, (snm, sy_l, sr_l) in enumerate((("Sip_0", 0.104, 0.050), ("Sip_1", 0.078, 0.045), ("Sip_2", 0.050, 0.035))):
        sm = gnat.NativePropMesh()
        add_lathe_y(sm, [(-0.003, 0.002), (0.0, sr_l), (0.003, 0.002)], n_seg=24, mat_slot=3)
        sip_zj.append((snm, sm, (gx, sy_l, 0.0), {"stage": sk_i, "edible": "drink"}))
    built["Sip_ZeijaniAlecapGlassGoblet"] = export_sculpted_prop_glb_v2(
        "Sip_ZeijaniAlecapGlassGoblet", m,
        [
            MAT_ZEIJ_COPPER,
            MAT_ZEIJ_SILBARU,
            {"color": "#B8D8E4", "metallic": 0.08, "roughness": 0.11, "relief": "watered_fluted"},
            {"color": "#742894", "metallic": 0.04, "roughness": 0.09, "emissive": "#5A1E78", "emissive_energy": 0.65},
        ],
        {
            "label": "Zeijani Blown Lamp-Glass & Copper Filigree Goblet of Alecap Distillate",
            "hand": "R", "kind": "cup", "grip": "wide",
            "upright": [0, 1, 0], "point": [0.072, 0.119, -0.036],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "zeijani", "culture_label": "Zeijani (Dhelv & Zey'danin)", "subset": "Zeijani Subterranean Tools & Edibles",
        },
        stage_nodes=sip_zj,
        marker_nodes=[("Sip_Pos", (0.072, 0.119, -0.036), {"socket": "Sip_Pos"}), ("Sip_Rim", (0.072, 0.119, -0.036), {"socket": "Sip_Rim"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 4. `Bite_ZeijaniAshrootFungiSkewer` (Zeijani — hammered copper skewer of pale-fungi & ashroot, 0% iron!)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_swept_tube(
        m,
        [(0.0, -0.105 + 0.034 * i, 0.0) for i in range(11)],
        [(0.0055, 0.0055)] * 3 + [(0.0042, 0.0042)] * 6 + [(0.003, 0.003), (0.0012, 0.0012)],
        mat_slot=0, n_seg=12, flute_amp=0.10, flute_freq=4, twist_rad=12.0,
    )
    add_torus_link(m, (0.0, -0.112, 0.0), 0.016, 0.016, 0.004, "yz", mat_slot=0)
    add_lathe_y(m, [(-0.085, 0.013), (0.036, 0.013), (0.044, 0.020), (0.048, 0.005)], n_seg=18, mat_slot=1)
    zj_bites = []
    for bi, (bnm, yc) in enumerate((("Bite_0", 0.205), ("Bite_1", 0.142), ("Bite_2", 0.080))):
        bm = gnat.NativePropMesh()
        # Roasted pleated pale-lilac cave-fungi cap + caramelized amber ashroot medallion
        add_lathe_y(
            bm,
            [(yc - 0.006, 0.012), (yc + 0.004, 0.036), (yc + 0.018, 0.030), (yc + 0.026, 0.005)],
            n_seg=22, mat_slot=2, flute_amp=0.08, flute_freq=14,
        )
        add_lathe_y(
            bm,
            [(yc - 0.028, 0.006), (yc - 0.022, 0.028), (yc - 0.008, 0.027), (yc - 0.004, 0.008)],
            n_seg=18, mat_slot=3, scale_xz=(0.92, 1.08),
        )
        zj_bites.append((bnm, bm, (0.0, 0.0, 0.0), {"stage": bi, "edible": "food"}))
    built["Bite_ZeijaniAshrootFungiSkewer"] = export_sculpted_prop_glb_v2(
        "Bite_ZeijaniAshrootFungiSkewer", m,
        [
            MAT_ZEIJ_COPPER,
            {"color": "#6E5A44", "metallic": 0.00, "roughness": 0.62, "library": "leather.cuir_bouilli"},
            {"color": "#C9B4D4", "metallic": 0.00, "roughness": 0.44, "relief": "pleated_hakama"},
            {"color": "#9E4E24", "metallic": 0.00, "roughness": 0.28, "relief": "salamander_scute"},
        ],
        {
            "label": "Zeijani Hammered-Copper Skewer of Roasted Pale-Fungi Caps & Glazed Ashroot",
            "hand": "R", "kind": "food", "grip": "fist", "point": [0.025, 0.204, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "zeijani", "culture_label": "Zeijani (Dhelv & Zey'danin)", "subset": "Zeijani Subterranean Tools & Edibles",
        },
        stage_nodes=zj_bites,
        marker_nodes=[("Bite_Pos", (0.025, 0.204, 0.0), {"socket": "Bite_Pos"}), ("Bite_Tip", (0.025, 0.204, 0.0), {"socket": "Bite_Tip"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 5. `and_brimstone_gag_cake_pot` (Andarū — vented volcanic-clay fumarole pot w/ smoldering sulfur gag-cake)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_torus_link(m, (0.0, 0.0, 0.016), 0.030, 0.022, 0.005, "yz", mat_slot=1)
    for ang_c in (0.0, 2.094, 4.188):
        add_swept_tube(
            m,
            [(0.0, 0.0, 0.032), (math.cos(ang_c) * 0.068, math.sin(ang_c) * 0.068, 0.118)],
            [(0.0035, 0.0035)] * 2, mat_slot=1, n_seg=8,
        )
    # Globular vented volcanic-clay fumarole pot (`z = 0.108..0.242`) + smoldering yellow sulfur-iron gag-cake mound
    add_lathe_z(
        m,
        [(0.112, 0.062), (0.128, 0.082), (0.175, 0.086), (0.218, 0.068), (0.238, 0.040), (0.242, 0.005)],
        n_seg=26, mat_slot=0, flute_amp=0.04, flute_freq=8,
    )
    add_lathe_z(m, [(0.145, 0.087), (0.182, 0.088)], n_seg=26, mat_slot=2)  # Fret-band waist
    # Conical vented chimney hood & glowing crystalline yellow brimstone gag-cake chunks inside neck!
    add_lathe_z(m, [(0.088, 0.016), (0.104, 0.048), (0.116, 0.064)], n_seg=18, mat_slot=1, flute_amp=0.10, flute_freq=6)
    for gx_s, gy_s in ((0.0, 0.0), (0.024, -0.018), (-0.022, 0.020)):
        add_lathe_z(m, [(0.102, 0.004), (0.114, 0.026), (0.128, 0.022), (0.132, 0.004)], n_seg=12, mat_slot=3, offset=(gx_s, gy_s, 0.0))
    built["and_brimstone_gag_cake_pot"] = export_sculpted_prop_glb_v2(
        "and_brimstone_gag_cake_pot", m,
        [
            {"color": "#7A3B28", "metallic": 0.00, "roughness": 0.72, "library": "ceramic.terracotta"},
            MAT_ZEIJ_BRONZE,
            {"color": "#C8421E", "metallic": 0.00, "roughness": 0.56, "pattern": "ashnomad/fret-band", "pat_mix": 0.80},
            {"color": "#ECD22E", "metallic": 0.06, "roughness": 0.34, "emissive": "#F2B818", "emissive_energy": 1.75},
        ],
        {
            "label": "Andarū Vented Volcanic-Clay Fumarole Pot Smoldering w/ Brimstone Gag-Cake",
            "hand": "L", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.086, 0.086, 0.245],
            "people": "andaru", "culture_label": "Andaru · Throne Ash-Nomads", "subset": "Ash-Nomad & Andaru Hand Props",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 6. `and_blue_ink_hide_scroll` (Andarū — pale beetle-parchment scroll w/ blue-ink 25-wedge glyphs & chitin rod)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Twin dark scarab-chitin & electrum finial scroll rollers (`z = -0.075` and `z = +0.075`, length along `Y`)
    for sz_r, r_roll in ((-0.074, 0.018), (0.074, 0.022)):
        add_lathe_y(m, [(-0.125, r_roll), (0.135, r_roll)], n_seg=22, mat_slot=0, offset=(0.006, 0.0, sz_r))
        for sy_f in (-0.138, 0.148):
            add_lathe_y(
                m,
                [(sy_f - 0.014, 0.004), (sy_f - 0.006, 0.022), (sy_f + 0.006, 0.022), (sy_f + 0.014, 0.004)],
                n_seg=18, mat_slot=1, offset=(0.006, 0.0, sz_r),
            )
            add_lathe_y(m, [(sy_f - 0.018, 0.008), (sy_f + 0.018, 0.008)], n_seg=14, mat_slot=2, offset=(0.006, 0.0, sz_r))
    # Unrolled taut parchment span between the two rollers (`+X` reading face, `y = -0.118..+0.128`, `z = -0.070..+0.070`)
    for is_back, dx_p in ((False, 0.014), (True, 0.009)):
        gp = np.zeros((10, 12, 3), dtype=np.float32)
        uvp = np.zeros((10, 12, 2), dtype=np.float32)
        uv2p = np.zeros((10, 12, 2), dtype=np.float32)
        for iy, v01 in enumerate(np.linspace(0.0, 1.0, 10)):
            yv = -0.118 + 0.246 * v01
            for ix, u01 in enumerate(np.linspace(0.0, 1.0, 12)):
                zv = -0.070 + 0.140 * u01
                arch_x = 0.006 * math.sin(math.pi * u01)
                gp[iy, ix] = (dx_p + arch_x, yv, zv)
                uvp[iy, ix] = (u01, 1.0 - v01)
                uv2p[iy, ix] = (2.0 * u01 - 1.0, 2.0 * v01 - 1.0)
        m._append_grid(gp, uvp, 0 if not is_back else 3, flip=not is_back, uv2s=uv2p)
    built["and_blue_ink_hide_scroll"] = export_sculpted_prop_glb_v2(
        "and_blue_ink_hide_scroll", m,
        [
            {"custom_band_fn": band_andaru_blue_wedge_parchment()},
            {"color": "#261A16", "metallic": 0.00, "roughness": 0.20, "library": "leather.chitin.carapace"},
            MAT_BRASS,
            {"color": "#DFD4B8", "metallic": 0.00, "roughness": 0.68, "library": "leather.buckskin"},
        ],
        {
            "label": "Andarū Rolled Pale Beetle-Parchment Scroll w/ Blue-Ink 25-Wedge Glyphs & Chitin Rod",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0],
            "people": "andaru", "culture_label": "Andaru · Throne Ash-Nomads", "subset": "Ash-Nomad & Andaru Hand Props",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 7. `isl_hikau_wave_stick_chart` (Islanders — coconut-midrib & cowrie swell-refraction navigation chart)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Perimeter frame of lashed coconut-palm midribs (`y = -0.145..+0.165`, `z = -0.125..+0.125`, centered near `x = 0.008`)
    cx_w = 0.008
    for sy_b in (-0.145, 0.165):
        add_swept_tube(m, [(cx_w, sy_b, -0.130), (cx_w, sy_b, 0.130)], [(0.0045, 0.0045)] * 2, mat_slot=0, n_seg=10)
    for sz_b in (-0.125, 0.125):
        add_swept_tube(m, [(cx_w, -0.150, sz_b), (cx_w, 0.170, sz_b)], [(0.0048, 0.0048)] * 2, mat_slot=0, n_seg=10)
    # Cross & diagonal wave-vector midribs
    add_swept_tube(m, [(cx_w, -0.145, -0.125), (cx_w + 0.003, 0.010, 0.0), (cx_w, 0.165, 0.125)], [(0.0038, 0.0038)] * 3, mat_slot=0, n_seg=8)
    add_swept_tube(m, [(cx_w, -0.145, 0.125), (cx_w + 0.003, 0.010, 0.0), (cx_w, 0.165, -0.125)], [(0.0038, 0.0038)] * 3, mat_slot=0, n_seg=8)
    add_swept_tube(m, [(cx_w - 0.002, 0.010, -0.128), (cx_w - 0.002, 0.010, 0.128)], [(0.0042, 0.0042)] * 2, mat_slot=0, n_seg=8)
    # 4 curved swell-refraction bentwood arcs!
    for sgn_y in (-1.0, 1.0):
        arc_y = [
            (cx_w + 0.004, sgn_y * 0.138, -0.108 + 0.216 * (k / 8.0))
            for k in range(9)
        ]
        arc_y = [(px, py - sgn_y * 0.058 * math.sin(math.pi * k / 8.0), pz) for k, (px, py, pz) in enumerate(arc_y)]
        add_swept_tube(m, arc_y, [(0.0036, 0.0036)] * 9, mat_slot=0, n_seg=8)
    for sgn_z in (-1.0, 1.0):
        arc_z = [
            (cx_w + 0.005, -0.128 + 0.276 * (k / 8.0), sgn_z * (0.118 - 0.054 * math.sin(math.pi * k / 8.0)))
            for k in range(9)
        ]
        add_swept_tube(m, arc_z, [(0.0036, 0.0036)] * 9, mat_slot=0, n_seg=8)
    # Sennit lashing knots & 7 glossy white cowrie-shell island markers!
    cowrie_nodes = [
        (0.010, 0.0), (-0.072, -0.068), (-0.072, 0.068), (0.094, -0.068),
        (0.094, 0.068), (0.010, -0.125), (0.165, 0.0),
    ]
    for cy_c, cz_c in cowrie_nodes:
        add_lathe_x(m, [(-0.006, 0.008), (0.0, 0.010), (0.006, 0.008)], n_seg=10, mat_slot=1, offset=(cx_w, cy_c, cz_c))
        add_lathe_y(
            m,
            [(-0.013, 0.002), (-0.007, 0.009), (0.0, 0.011), (0.007, 0.009), (0.013, 0.002)],
            n_seg=14, mat_slot=2, offset=(cx_w + 0.009, cy_c, cz_c), scale_xz=(0.68, 0.92),
        )
    built["isl_hikau_wave_stick_chart"] = export_sculpted_prop_glb_v2(
        "isl_hikau_wave_stick_chart", m,
        [
            {"color": "#C49A56", "metallic": 0.00, "roughness": 0.54, "library": "straw.plaited"},
            MAT_SENNIT,
            MAT_NACRE,
        ],
        {
            "label": "Hikau Coconut-Midrib & Cowrie-Shell Swell-Refraction Wave Stick-Chart",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0],
            "people": "islanders", "culture_label": "Ring Sea Islanders", "subset": "Islander Navigation, Craft & Edibles",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 8. `isl_kautoa_shell_money_string` (Islanders — sennit tally-cord of nacre discs & Sumba `mamuli` pendant)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Sennit grip hank at `(0, 0, 0)` + twin festooned loops of Kautoan royal nacre & coral shell-money discs along `+Z`
    add_torus_link(m, (0.0, 0.0, 0.016), 0.032, 0.022, 0.0065, "yz", mat_slot=0)
    for loop_i, (w_y, z_bot) in enumerate(((0.056, 0.185), (0.038, 0.145))):
        n_beads = 18 if loop_i == 0 else 13
        strand_pts = []
        for k in range(n_beads):
            th = math.pi * (k / float(n_beads - 1))
            py_s = math.cos(th) * w_y
            pz_s = 0.028 + math.sin(th) * (z_bot - 0.028)
            px_s = (0.006 if loop_i == 0 else -0.006) * math.sin(th)
            strand_pts.append((px_s, py_s, pz_s))
            if 1 <= k <= n_beads - 2:
                mat_b = 2 if (k % 5 == 0) else 1
                add_lathe_z(m, [(pz_s - 0.0035, 0.013), (pz_s + 0.0035, 0.013)], n_seg=14, mat_slot=mat_b, offset=(px_s, py_s, 0.0))
        add_swept_tube(m, strand_pts, [(0.0032, 0.0032)] * len(strand_pts), mat_slot=0, n_seg=8)
    # Ornate Sumba `mamuli` gold/brass omega pendant suspended at apex (`z = 0.195..0.256`)!
    add_torus_link(m, (0.0, 0.0, 0.222), 0.028, 0.028, 0.0065, "yz", mat_slot=3, n_maj=18, arc_rad=1.65 * math.pi, ang0=0.68 * math.pi)
    for sgn_m in (-1.0, 1.0):
        m.add_box((0.0, sgn_m * 0.022, 0.246), (0.006, 0.014, 0.016), mat_slot=3, bevel=0.003)
        add_torus_link(m, (0.0, sgn_m * 0.036, 0.226), 0.008, 0.008, 0.0028, "yz", mat_slot=3, n_maj=10)
    built["isl_kautoa_shell_money_string"] = export_sculpted_prop_glb_v2(
        "isl_kautoa_shell_money_string", m,
        [
            MAT_SENNIT,
            MAT_NACRE,
            {"color": "#BA2D22", "metallic": 0.00, "roughness": 0.26, "library": "beads.glass"},
            {"color": "#F0B628", "metallic": 0.95, "roughness": 0.20, "relief": "cuneiform_scale", "library": "metal.gold"},
        ],
        {
            "label": "Kautoan Coiled Sennit Tally-Cord of Royal Nacre Shell-Money & Gold Mamuli Pendant",
            "hand": "L", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.078, 0.078, 0.26],
            "people": "islanders", "culture_label": "Ring Sea Islanders", "subset": "Islander Navigation, Craft & Edibles",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 9. `isl_triton_conch_trumpet` (Islanders — carved banded *Charonia triton* war-horn `pu` w/ sennit sling)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Spiraled & whorled *Charonia tritonis* shell body (`y = -0.155..+0.345`) w/ carved apex mouthpiece at `-Y`
    conch_prof = [
        (-0.155, 0.012), (-0.132, 0.015), (-0.095, 0.024), (-0.045, 0.038),
        (0.015, 0.056), (0.085, 0.074), (0.165, 0.088), (0.245, 0.096),
        (0.315, 0.082), (0.345, 0.046), (0.352, 0.008),
    ]
    add_lathe_y(m, conch_prof, n_seg=28, mat_slot=0, scale_xz=(0.88, 1.06), flute_amp=0.065, flute_freq=9)
    # Carved nacre/brass embouchure collar at `-Y` + spiral suture ridges + glossy coral-pink flared aperture lip (`+Z`)
    add_lathe_y(m, [(-0.158, 0.014), (-0.135, 0.017)], n_seg=20, mat_slot=1)
    add_helical_cord(m, -0.090, 0.240, 0.064, 0.076, 3.2, 0.0055, mat_slot=2, n_steps=28)
    add_lathe_z(
        m,
        [(0.055, 0.025), (0.082, 0.068), (0.104, 0.078), (0.108, 0.064), (0.075, 0.012)],
        n_seg=24, mat_slot=3, offset=(0.0, 0.235, 0.0), scale_xy=(0.68, 1.18), flute_amp=0.05, flute_freq=10,
    )
    # Braided crimson `hinggi` & coconut-sennit carrying sling arched along `-Z`
    sling_pts = [
        (0.0, -0.085, -0.034), (0.0, -0.015, -0.092), (0.0, 0.095, -0.115),
        (0.0, 0.195, -0.098), (0.0, 0.255, -0.068),
    ]
    add_swept_tube(m, sling_pts, [(0.0065, 0.0065)] * len(sling_pts), mat_slot=4, n_seg=10, flute_amp=0.12, flute_freq=3, twist_rad=12.0)
    built["isl_triton_conch_trumpet"] = export_sculpted_prop_glb_v2(
        "isl_triton_conch_trumpet", m,
        [
            {"color": "#E6D4B8", "metallic": 0.00, "roughness": 0.26, "pattern": "nacre/banded-trim", "pat_mix": 0.62, "library": "shell.nacre"},
            MAT_BRASS,
            {"color": "#8C4A2B", "metallic": 0.00, "roughness": 0.34, "relief": "salamander_scute"},
            {"color": "#E88672", "metallic": 0.04, "roughness": 0.14, "library": "shell.nacre"},
            {"color": "#A8261C", "metallic": 0.00, "roughness": 0.72, "pattern": "islander/kautoa-hinggi-ikat", "pat_mix": 0.65},
        ],
        {
            "label": "Carved Banded Charonia Triton Shell War-Horn (Pū) w/ Braided Sennit Sling",
            "hand": "R", "kind": "tool", "grip": "fist", "blade": [0.12, 0.35],
            "people": "islanders", "culture_label": "Ring Sea Islanders", "subset": "Islander Navigation, Craft & Edibles",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 10. `isl_valapo_bloomery_tongs` (Islanders — forged Valapo charcoal-iron tongs gripping glowing bloom bar)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Twin forged charcoal-iron tong reins (`y = -0.19..+0.20`) crossing at riveted pivot boss (`y = 0.205`) -> box jaws (`y = 0.205..0.385`)
    for sgn_r in (-1.0, 1.0):
        rein_pts = [
            (0.0, -0.185, sgn_r * 0.022),
            (0.0, -0.020, sgn_r * 0.015),
            (0.0, 0.115, sgn_r * 0.012),
            (sgn_r * 0.005, 0.205, 0.0),
            (0.0, 0.255, -sgn_r * 0.028),
            (0.0, 0.365, -sgn_r * 0.026),
        ]
        add_swept_tube(
            m, rein_pts,
            [(0.0075, 0.0075), (0.007, 0.007), (0.007, 0.008), (0.009, 0.012), (0.008, 0.011), (0.007, 0.011)],
            mat_slot=0, n_seg=12,
        )
    add_lathe_x(m, [(-0.014, 0.016), (0.014, 0.016)], n_seg=14, mat_slot=0, offset=(0.0, 0.205, 0.0))
    # Grip rawhide/coir heat-wraps on reins + incandescent glowing orange-gold forged iron bloom bar (`y = 0.325..0.555`)!
    for sgn_r in (-1.0, 1.0):
        add_lathe_y(m, [(-0.065, 0.010), (0.065, 0.010)], n_seg=12, mat_slot=1, offset=(0.0, 0.0, sgn_r * 0.015))
    m.add_box((0.0, 0.440, 0.0), (0.022, 0.115, 0.020), mat_slot=2, bevel=0.005)
    m.add_box((0.0, 0.335, 0.0), (0.023, 0.028, 0.021), mat_slot=0, bevel=0.004)  # Darker cooling base end of bloom
    built["isl_valapo_bloomery_tongs"] = export_sculpted_prop_glb_v2(
        "isl_valapo_bloomery_tongs", m,
        [
            {"color": "#383C42", "metallic": 0.90, "roughness": 0.38, "relief": "watered_fluted", "library": "metal.steel.hammered"},
            MAT_SENNIT,
            {"color": "#FF9828", "metallic": 0.20, "roughness": 0.32, "emissive": "#FF6214", "emissive_energy": 2.6, "relief": "salamander_scute"},
        ],
        {
            "label": "Valapo Charcoal-Iron Smith's Box-Jaw Tongs Gripping Glowing Bloom Bar",
            "hand": "R", "kind": "tool", "grip": "fist", "blade": [0.22, 0.56],
            "people": "islanders", "culture_label": "Ring Sea Islanders", "subset": "Islander Navigation, Craft & Edibles",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 11. `Sip_IslanderCoconutKavaCup` (Islanders — polished half-coconut `bilo` shell filled w/ earthy `kava`)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    bx_k = 0.026
    bilo_prof = [
        (-0.042, 0.004), (-0.038, 0.032), (-0.018, 0.056), (0.018, 0.068),
        (0.054, 0.072), (0.058, 0.067), (0.020, 0.061), (-0.016, 0.046), (-0.028, 0.004),
    ]
    add_lathe_y(m, bilo_prof, n_seg=32, mat_slot=0, offset=(bx_k, 0.0, 0.0))
    add_lathe_y(m, [(0.044, 0.071), (0.058, 0.074), (0.059, 0.068)], n_seg=32, mat_slot=1, offset=(bx_k, 0.0, 0.0))
    add_torus_link(m, (bx_k, 0.046, -0.074), 0.012, 0.012, 0.0032, "yz", mat_slot=2, n_maj=12)
    sip_kava = []
    for sk_i, (snm, sy_l, sr_l) in enumerate((("Sip_0", 0.046, 0.063), ("Sip_1", 0.026, 0.056), ("Sip_2", 0.005, 0.044))):
        sm = gnat.NativePropMesh()
        add_lathe_y(sm, [(-0.003, 0.002), (0.0, sr_l), (0.003, 0.002)], n_seg=24, mat_slot=3)
        sip_kava.append((snm, sm, (bx_k, sy_l, 0.0), {"stage": sk_i, "edible": "drink"}))
    built["Sip_IslanderCoconutKavaCup"] = export_sculpted_prop_glb_v2(
        "Sip_IslanderCoconutKavaCup", m,
        [
            {"color": "#3E2416", "metallic": 0.00, "roughness": 0.22, "library": "wood.mahogany"},
            MAT_PANDAN,
            MAT_NACRE,
            {"color": "#A69072", "metallic": 0.00, "roughness": 0.18, "relief": "quilted_kazaghand"},
        ],
        {
            "label": "Polished Half-Coconut Bilo Cup of Earthy Ceremonial Kava",
            "hand": "R", "kind": "cup", "grip": "wide",
            "upright": [0, 1, 0], "point": [0.084, 0.058, -0.045],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "islanders", "culture_label": "Ring Sea Islanders", "subset": "Islander Navigation, Craft & Edibles",
        },
        stage_nodes=sip_kava,
        marker_nodes=[("Sip_Pos", (0.084, 0.058, -0.045), {"socket": "Sip_Pos"}), ("Sip_Rim", (0.084, 0.058, -0.045), {"socket": "Sip_Rim"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 12. `Bite_IslanderPandanTaroParcel` (Islanders — folded green pandan-leaf packet w/ purple taro & breadfruit)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(
        m,
        [(-0.080, 0.005), (-0.068, 0.026), (-0.015, 0.038), (0.042, 0.044), (0.046, 0.038), (-0.012, 0.005)],
        n_seg=22, mat_slot=0, scale_xz=(0.76, 1.16), flute_amp=0.05, flute_freq=6,
    )
    add_helical_cord(m, -0.055, 0.018, 0.028, 0.038, 3.0, 0.0032, mat_slot=1, n_steps=18)
    taro_bites = []
    for bi, (bnm, y_top) in enumerate((("Bite_0", 0.142), ("Bite_1", 0.104), ("Bite_2", 0.068))):
        bm = gnat.NativePropMesh()
        add_lathe_y(bm, [(0.024, 0.028), (y_top - 0.010, 0.032), (y_top, 0.025), (y_top + 0.006, 0.004)], n_seg=20, mat_slot=2, scale_xz=(0.74, 1.10))
        add_lathe_y(bm, [(0.030, 0.018), (y_top - 0.008, 0.022), (y_top + 0.004, 0.014), (y_top + 0.008, 0.003)], n_seg=16, mat_slot=3, offset=(0.012, 0.0, 0.0), scale_xz=(0.56, 1.05))
        taro_bites.append((bnm, bm, (0.0, 0.0, 0.0), {"stage": bi, "edible": "food"}))
    built["Bite_IslanderPandanTaroParcel"] = export_sculpted_prop_glb_v2(
        "Bite_IslanderPandanTaroParcel", m,
        [
            MAT_PANDAN,
            MAT_SENNIT,
            {"color": "#6E3B8C", "metallic": 0.00, "roughness": 0.54, "relief": "quilted_kazaghand"},
            {"color": "#DFAC48", "metallic": 0.00, "roughness": 0.42, "relief": "salamander_scute"},
        ],
        {
            "label": "Folded Pandan-Leaf Packet of Roasted Purple Taro & Breadfruit Cake",
            "hand": "R", "kind": "food", "grip": "fist", "point": [0.023, 0.138, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "islanders", "culture_label": "Ring Sea Islanders", "subset": "Islander Navigation, Craft & Edibles",
        },
        stage_nodes=taro_bites,
        marker_nodes=[("Bite_Pos", (0.023, 0.138, 0.0), {"socket": "Bite_Pos"}), ("Bite_Tip", (0.023, 0.138, 0.0), {"socket": "Bite_Tip"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 13. `hf_port_mira_truce_charter_seal` (Hookfleet — brass 50-km Truce compass-seal stamp & prize ledger)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Leather-bound Port Mira prize & salvage charter ledger (`+X` face, `0.24 x 0.18 x 0.036 m`) + brass corner bosses
    m.add_box((0.008, 0.010, 0.0), (0.016, 0.120, 0.088), mat_slot=0, bevel=0.004)
    m.add_box((0.008, 0.010, 0.004), (0.013, 0.114, 0.084), mat_slot=1, bevel=0.002)  # Cream ledger page block
    for sy_c in (-0.104, 0.124):
        for sz_c in (-0.082, 0.082):
            m.add_box((0.010, sy_c, sz_c), (0.019, 0.016, 0.016), mat_slot=2, bevel=0.002)
    # Stamped 50-km Truce crimson-wax & brass compass medallion + silk ribbons on `+X` cover!
    add_lathe_x(m, [(0.022, 0.042), (0.028, 0.040), (0.030, 0.003)], n_seg=24, mat_slot=3, offset=(0.0, 0.016, 0.0))
    for sz_rb, ang_r in ((-0.016, 0.2), (0.016, -0.2)):
        add_swept_tube(m, [(0.025, -0.015, sz_rb * 0.5), (0.026, -0.095, sz_rb * 1.8)], [(0.003, 0.011), (0.002, 0.013)], mat_slot=4, n_seg=8)
    # Heavy turned-brass compass-seal hand-stamp holstered along `+Z` spine loop!
    add_lathe_y(
        m,
        [(-0.045, 0.022), (-0.036, 0.024), (-0.022, 0.011), (0.020, 0.010), (0.052, 0.020), (0.068, 0.016), (0.072, 0.004)],
        n_seg=20, mat_slot=2, offset=(0.014, 0.015, 0.106),
    )
    built["hf_port_mira_truce_charter_seal"] = export_sculpted_prop_glb_v2(
        "hf_port_mira_truce_charter_seal", m,
        [
            {"color": "#28364A", "metallic": 0.00, "roughness": 0.46, "library": "leather.polished"},
            {"color": "#EFE6CE", "metallic": 0.00, "roughness": 0.72, "relief": "pleated_hakama"},
            MAT_BRASS,
            {"custom_band_fn": band_port_mira_truce_compass()},
            {"color": "#9E2226", "metallic": 0.00, "roughness": 0.58, "library": "cloth.silk.slub"},
        ],
        {
            "label": "Port Mira Heavy Brass 50-km Truce Compass-Seal Stamp & Wax-Sealed Prize Ledger",
            "hand": "L", "kind": "tool", "grip": "flat", "upright": [1, 0, 0],
            "people": "hykkousoi", "culture_label": "Hookfleet · Port Mira Truce", "subset": "Hookfleet Salvage & Prize Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 14. `hf_salvage_cutting_torch` (Hookfleet — brass & braided-hose oxy-arc hull-cutter torch)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Insulated ribbed leather grip (`y = -0.12..+0.095`) + machined brass valve block (`y = 0.095..0.165`)
    add_lathe_y(m, [(-0.122, 0.016), (-0.105, 0.022), (0.092, 0.022), (0.105, 0.018)], n_seg=20, mat_slot=0, flute_amp=0.06, flute_freq=10)
    m.add_box((0.0, 0.132, 0.0), (0.022, 0.036, 0.028), mat_slot=1, bevel=0.004)
    # Knurled oxygen & fuel brass/copper thumbwheel valves
    for sgn_v, m_v in ((-1.0, 1), (1.0, 2)):
        add_lathe_x(m, [(sgn_v * 0.020, 0.007), (sgn_v * 0.034, 0.016), (sgn_v * 0.038, 0.015), (sgn_v * 0.040, 0.003)], n_seg=14, mat_slot=m_v, offset=(0.0, 0.132, -0.010))
    # Twin parallel brass gas-delivery tubes (`y = 0.165..0.415`) bending into `75°` copper cutting nozzle (`+Z`)
    for dz_t in (-0.010, 0.010):
        add_swept_tube(
            m,
            [(0.0, 0.162, dz_t), (0.0, 0.355, dz_t), (0.0, 0.420, 0.025 + dz_t * 0.4), (0.0, 0.445, 0.058)],
            [(0.006, 0.006), (0.0055, 0.0055), (0.006, 0.006), (0.008, 0.008)],
            mat_slot=1, n_seg=12,
        )
    # Copper-alloy hull-cutter head + glowing cyan-white oxy-arc cutting cone (`z = 0.058..0.125`)!
    add_lathe_z(m, [(0.048, 0.015), (0.082, 0.013), (0.095, 0.009)], n_seg=16, mat_slot=2, offset=(0.0, 0.448, 0.0))
    add_lathe_z(m, [(0.092, 0.008), (0.115, 0.005), (0.138, 0.0015)], n_seg=12, mat_slot=4, offset=(0.0, 0.448, 0.0))
    # Twin braided canvas-armored supply hose loops at `-Y` (`y = -0.12..-0.24`)
    for sgn_h in (-1.0, 1.0):
        add_swept_tube(
            m,
            [(sgn_h * 0.008, -0.120, 0.0), (sgn_h * 0.016, -0.185, -0.022), (sgn_h * 0.022, -0.235, -0.055)],
            [(0.0075, 0.0075)] * 3, mat_slot=3, n_seg=10, flute_amp=0.10, flute_freq=6, twist_rad=16.0,
        )
    built["hf_salvage_cutting_torch"] = export_sculpted_prop_glb_v2(
        "hf_salvage_cutting_torch", m,
        [
            {"color": "#3E281C", "metallic": 0.00, "roughness": 0.56, "library": "leather.cuir_bouilli"},
            MAT_BRASS,
            MAT_ZEIJ_COPPER,
            {"color": "#5E6856", "metallic": 0.00, "roughness": 0.74, "library": "cloth.canvas.oiled"},
            {"color": "#B8F8FF", "metallic": 0.00, "roughness": 0.08, "emissive": "#66EAFF", "emissive_energy": 3.0},
        ],
        {
            "label": "Hookfleet Brass & Braided-Hose Oxy-Arc Hull-Cutter Salvage Torch",
            "hand": "R", "kind": "tool", "grip": "fist", "blade": [0.18, 0.48],
            "people": "hykkousoi", "culture_label": "Hookfleet · Port Mira Truce", "subset": "Hookfleet Salvage & Prize Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 15. `Sip_HookfleetRanjrumTotMug` (Hookfleet — coopered brass-hooped teak tot-mug of dark spiced `ranjrum`)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    mx_h = 0.028
    mug_prof = [
        (-0.068, 0.004), (-0.065, 0.052), (0.010, 0.047), (0.088, 0.043),
        (0.092, 0.038), (0.015, 0.040), (-0.048, 0.043), (-0.052, 0.004),
    ]
    add_lathe_y(m, mug_prof, n_seg=24, mat_slot=0, offset=(mx_h, 0.0, 0.0), flute_amp=0.02, flute_freq=12)
    for yb_m, rb_m in ((-0.044, 0.051), (0.066, 0.045)):
        add_lathe_y(m, [(yb_m - 0.007, rb_m), (yb_m + 0.007, rb_m)], n_seg=24, mat_slot=1, offset=(mx_h, 0.0, 0.0))
    # Riveted brass D-handle on `-Z` (grip side) so `+X/+Z` stays clear for drinking
    add_swept_tube(
        m,
        [(mx_h, -0.036, -0.048), (mx_h, -0.032, -0.078), (mx_h, 0.052, -0.074), (mx_h, 0.058, -0.043)],
        [(0.006, 0.009)] * 4, mat_slot=1, n_seg=10,
    )
    sip_rum = []
    for sk_i, (snm, sy_l, sr_l) in enumerate((("Sip_0", 0.076, 0.038), ("Sip_1", 0.048, 0.039), ("Sip_2", 0.018, 0.040))):
        sm = gnat.NativePropMesh()
        add_lathe_y(sm, [(-0.003, 0.002), (0.0, sr_l), (0.003, 0.002)], n_seg=20, mat_slot=2)
        sip_rum.append((snm, sm, (mx_h, sy_l, 0.0), {"stage": sk_i, "edible": "drink"}))
    built["Sip_HookfleetRanjrumTotMug"] = export_sculpted_prop_glb_v2(
        "Sip_HookfleetRanjrumTotMug", m,
        [
            MAT_TEAK,
            MAT_BRASS,
            {"color": "#3E140C", "metallic": 0.04, "roughness": 0.09, "relief": ""},
        ],
        {
            "label": "Hookfleet Coopered Brass-Hooped Teak Tot-Mug of Dark Spiced Ranjrum",
            "hand": "R", "kind": "cup", "grip": "fist",
            "upright": [0, 1, 0], "point": [0.061, 0.088, -0.026],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "hykkousoi", "culture_label": "Hookfleet · Port Mira Truce", "subset": "Hookfleet Salvage & Prize Gear",
        },
        stage_nodes=sip_rum,
        marker_nodes=[("Sip_Pos", (0.061, 0.088, -0.026), {"socket": "Sip_Pos"}), ("Sip_Rim", (0.061, 0.088, -0.026), {"socket": "Sip_Rim"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 16. `Bite_HookfleetPickledKelpBiscuit` (Hookfleet — stamped ship's hardtack w/ brined kelp & smoked fish)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Oiled canvas ration napkin base (`y = -0.055..+0.025`)
    m.add_box((0.0, -0.018, 0.0), (0.015, 0.036, 0.042), mat_slot=0, bevel=0.005)
    kelp_bites = []
    for bi, (bnm, y_hi) in enumerate((("Bite_0", 0.124), ("Bite_1", 0.092), ("Bite_2", 0.058))):
        bm = gnat.NativePropMesh()
        cy_b = 0.5 * (0.015 + y_hi)
        hy_b = 0.5 * (y_hi - 0.015)
        bm.add_box((0.0, cy_b, 0.0), (0.011, hy_b, 0.040), mat_slot=1, bevel=0.004)
        # Brined emerald kelp ribbon + smoked copper-red fish fillet slice on `+X` top face
        bm.add_box((0.013, cy_b + 0.004, 0.0), (0.004, hy_b * 0.84, 0.032), mat_slot=2, bevel=0.002)
        bm.add_box((0.018, cy_b + 0.006, 0.0), (0.005, hy_b * 0.72, 0.022), mat_slot=3, bevel=0.002)
        kelp_bites.append((bnm, bm, (0.0, 0.0, 0.0), {"stage": bi, "edible": "food"}))
    built["Bite_HookfleetPickledKelpBiscuit"] = export_sculpted_prop_glb_v2(
        "Bite_HookfleetPickledKelpBiscuit", m,
        [
            {"color": "#AEA082", "metallic": 0.00, "roughness": 0.78, "library": "cloth.canvas.oiled"},
            {"color": "#D6B278", "metallic": 0.00, "roughness": 0.74, "relief": "quilted_kazaghand"},
            {"color": "#264E30", "metallic": 0.00, "roughness": 0.28, "library": "bark.kelp.stipe"},
            {"color": "#9E4028", "metallic": 0.02, "roughness": 0.34, "relief": "watered_fluted"},
        ],
        {
            "label": "Hookfleet Stamped Ship's Hardtack Topped w/ Brined Kelp & Smoked Fish",
            "hand": "R", "kind": "food", "grip": "wide", "point": [0.023, 0.112, 0.0],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "hykkousoi", "culture_label": "Hookfleet · Port Mira Truce", "subset": "Hookfleet Salvage & Prize Gear",
        },
        stage_nodes=kelp_bites,
        marker_nodes=[("Bite_Pos", (0.023, 0.112, 0.0), {"socket": "Bite_Pos"}), ("Bite_Tip", (0.023, 0.112, 0.0), {"socket": "Bite_Tip"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 17. `tk_ranj_resin_spile_knife` (Throne Kipuka — curved bronze/obsidian bark-scoring knife & bamboo spile, 0% iron!)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.120, 0.006), (-0.102, 0.019), (-0.075, 0.015), (0.068, 0.016), (0.088, 0.021)], n_seg=18, mat_slot=0)
    add_helical_cord(m, -0.065, 0.052, 0.017, 0.017, 4.0, 0.0028, mat_slot=3, n_steps=18)
    # Hooked tin-bronze bark-scoring spine + inset mirror-black knapped obsidian inner edge (`y = 0.085..0.325`)
    sp_k = [
        (0.0, 0.085, 0.000), (0.0, 0.155, 0.006), (0.0, 0.225, 0.022),
        (0.0, 0.285, 0.052), (0.0, 0.322, 0.082),
    ]
    add_fullered_blade(m, sp_k, [0.018, 0.020, 0.022, 0.018, 0.006], [0.008, 0.007, 0.006, 0.005, 0.002], edge_dir=(0.0, 0.0, 1.0), mat_blade=1)
    add_fullered_blade(
        m,
        [(0.0, 0.135, 0.014), (0.0, 0.215, 0.032), (0.0, 0.278, 0.062), (0.0, 0.318, 0.086)],
        [0.009, 0.011, 0.009, 0.003], [0.004, 0.004, 0.003, 0.0015], edge_dir=(0.0, 0.0, 1.0), mat_blade=2,
    )
    # Lashed split-bamboo `Ranj` sap-spile & amber resin tear slung alongside hilt (`-Z`)
    add_swept_tube(m, [(0.018, -0.045, -0.022), (0.018, 0.095, -0.026)], [(0.009, 0.009), (0.005, 0.009)], mat_slot=3, n_seg=12)
    add_lathe_y(m, [(0.088, 0.002), (0.102, 0.009), (0.114, 0.005), (0.118, 0.001)], n_seg=12, mat_slot=4, offset=(0.018, 0.0, -0.026))
    built["tk_ranj_resin_spile_knife"] = export_sculpted_prop_glb_v2(
        "tk_ranj_resin_spile_knife", m,
        [
            MAT_TEAK,
            MAT_ZEIJ_BRONZE,
            MAT_ZEIJ_OBSIDIAN,
            {"color": "#C4A45E", "metallic": 0.00, "roughness": 0.48, "library": "straw.plaited"},
            {"color": "#D4521E", "metallic": 0.00, "roughness": 0.18, "relief": ""},
        ],
        {
            "label": "Throne Kipuka Curved Bronze & Obsidian Bark-Scoring Knife w/ Bamboo Ranj Sap-Spile",
            "hand": "R", "kind": "dagger", "grip": "fist", "blade": [0.085, 0.325],
            "people": "zeijani", "culture_label": "Throne Windward Kipukas", "subset": "Throne Kipuka Resin & Placer Tools",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 18. `tk_windward_gold_batea_pan` (Throne Kipuka — fluted dark hardwood conical placer-gold washing `batea` bowl)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    bx_p = 0.045
    batea_prof = [
        (-0.046, 0.004), (-0.042, 0.028), (-0.018, 0.086), (0.018, 0.148),
        (0.036, 0.168), (0.039, 0.162), (0.012, 0.136), (-0.016, 0.072), (-0.030, 0.004),
    ]
    add_lathe_y(m, batea_prof, n_seg=36, mat_slot=0, offset=(bx_p, 0.0, 0.0), flute_amp=0.025, flute_freq=16)
    # Central black volcanic magnetite-sand vortex + gleaming 24k windward placer gold-dust & nuggets!
    add_lathe_y(m, [(-0.029, 0.003), (-0.022, 0.056), (-0.018, 0.003)], n_seg=24, mat_slot=1, offset=(bx_p, 0.0, 0.0), flute_amp=0.06, flute_freq=7)
    for gn_x, gn_z, gn_r in ((0.0, 0.0, 0.014), (0.018, 0.014, 0.008), (-0.016, 0.018, 0.007), (0.012, -0.020, 0.007)):
        add_lathe_y(m, [(-0.021, 0.002), (-0.016, gn_r), (-0.013, 0.002)], n_seg=12, mat_slot=2, offset=(bx_p + gn_x, 0.0, gn_z))
    built["tk_windward_gold_batea_pan"] = export_sculpted_prop_glb_v2(
        "tk_windward_gold_batea_pan", m,
        [
            {"color": "#3C2316", "metallic": 0.00, "roughness": 0.42, "relief": "watered_fluted", "library": "wood.mahogany"},
            {"color": "#1E2024", "metallic": 0.14, "roughness": 0.36, "library": "stone.basalt.polished"},
            {"color": "#F5C428", "metallic": 0.96, "roughness": 0.16, "library": "metal.gold"},
        ],
        {
            "label": "Throne Windward Fluted Hardwood Conical Placer-Gold Washing Batea Bowl",
            "hand": "L", "kind": "tool", "grip": "wide", "upright": [0, 1, 0],
            "people": "zeijani", "culture_label": "Throne Windward Kipukas", "subset": "Throne Kipuka Resin & Placer Tools",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 19. `Sip_ThroneSpicedRanjGourd` (Throne Kipuka — pyrographed calabash gourd cup w/ spiced `Ranj`-bark infusion)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    rx_g = 0.026
    ranj_prof = [
        (-0.068, 0.004), (-0.062, 0.036), (-0.028, 0.058), (0.022, 0.062),
        (0.068, 0.052), (0.094, 0.044), (0.096, 0.039), (0.052, 0.044),
        (0.004, 0.050), (-0.042, 0.034), (-0.048, 0.004),
    ]
    add_lathe_y(m, ranj_prof, n_seg=30, mat_slot=0, offset=(rx_g, 0.0, 0.0), flute_amp=0.03, flute_freq=10)
    add_lathe_y(m, [(0.008, 0.063), (0.046, 0.059)], n_seg=30, mat_slot=1, offset=(rx_g, 0.0, 0.0))  # Pyrographed spiral band
    add_lathe_y(m, [(0.088, 0.045), (0.096, 0.046), (0.097, 0.040)], n_seg=30, mat_slot=2, offset=(rx_g, 0.0, 0.0))  # Copper rim (0% iron!)
    # Aromatic cinnamon-like `Ranj`-bark quill stirrer resting inside rim!
    add_swept_tube(m, [(rx_g - 0.012, 0.015, -0.015), (rx_g + 0.018, 0.118, 0.022)], [(0.005, 0.005)] * 2, mat_slot=1, n_seg=10)
    sip_ranj = []
    for sk_i, (snm, sy_l, sr_l) in enumerate((("Sip_0", 0.082, 0.040), ("Sip_1", 0.054, 0.044), ("Sip_2", 0.024, 0.048))):
        sm = gnat.NativePropMesh()
        add_lathe_y(sm, [(-0.003, 0.002), (0.0, sr_l), (0.003, 0.002)], n_seg=22, mat_slot=3)
        sip_ranj.append((snm, sm, (rx_g, sy_l, 0.0), {"stage": sk_i, "edible": "drink"}))
    built["Sip_ThroneSpicedRanjGourd"] = export_sculpted_prop_glb_v2(
        "Sip_ThroneSpicedRanjGourd", m,
        [
            {"color": "#BA722C", "metallic": 0.00, "roughness": 0.34, "relief": "watered_fluted"},
            {"color": "#4A2214", "metallic": 0.00, "roughness": 0.56, "pattern": "zeijani/labyrinth-relief", "pat_mix": 0.65},
            MAT_ZEIJ_COPPER,
            {"color": "#8E2816", "metallic": 0.04, "roughness": 0.10, "relief": ""},
        ],
        {
            "label": "Pyrographed Calabash Gourd Cup of Steaming Spiced Ranj-Bark Infusion",
            "hand": "R", "kind": "cup", "grip": "wide",
            "upright": [0, 1, 0], "point": [0.062, 0.096, -0.028],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "zeijani", "culture_label": "Throne Windward Kipukas", "subset": "Throne Kipuka Resin & Placer Tools",
        },
        stage_nodes=sip_ranj,
        marker_nodes=[("Sip_Pos", (0.062, 0.096, -0.028), {"socket": "Sip_Pos"}), ("Sip_Rim", (0.062, 0.096, -0.028), {"socket": "Sip_Rim"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 20. `rsm_brass_mariner_octant` (Ring Sea Mariners — vernier brass sea-octant w/ ebony frame & mirrors)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.115, 0.005), (-0.098, 0.018), (0.068, 0.016), (0.082, 0.020)], n_seg=18, mat_slot=0)
    # Ebony `45°` A-frame radii (`y = 0.08..0.30`, `z = -0.11..+0.11`) + central cross-strut
    apex_o = (0.0, 0.082, -0.020)
    for sgn_a, z_end in ((-1.0, -0.125), (1.0, 0.105)):
        add_swept_tube(m, [apex_o, (0.0, 0.295, z_end)], [(0.007, 0.010), (0.006, 0.009)], mat_slot=0, n_seg=10)
    add_swept_tube(m, [(0.0, 0.205, -0.082), (0.0, 0.205, 0.068)], [(0.0055, 0.008)] * 2, mat_slot=0, n_seg=10)
    # Engraved vernier brass graduated limb arc (`45°` sector at `r = 0.235` from `apex_o`)
    arc_limb = []
    for k in range(13):
        ang_l = -0.46 + 0.96 * (k / 12.0)
        arc_limb.append((0.0, apex_o[1] + math.cos(ang_l) * 0.235, apex_o[2] + math.sin(ang_l) * 0.235))
    add_swept_tube(m, arc_limb, [(0.0045, 0.014)] * len(arc_limb), mat_slot=1, n_seg=10)
    # Pivoting brass index arm + vernier clamp + silvered index mirror at apex + horizon mirror & colored sun-shades!
    add_swept_tube(m, [(0.008, apex_o[1], apex_o[2]), (0.008, apex_o[1] + 0.242, apex_o[2] + 0.036)], [(0.004, 0.010)] * 2, mat_slot=1, n_seg=10)
    m.add_box((0.014, apex_o[1], apex_o[2]), (0.006, 0.022, 0.016), mat_slot=2, bevel=0.002)  # Index mirror
    m.add_box((0.012, 0.175, 0.048), (0.005, 0.018, 0.014), mat_slot=2, bevel=0.002)          # Horizon half-mirror
    m.add_box((0.012, 0.148, 0.028), (0.004, 0.013, 0.013), mat_slot=3, bevel=0.002)          # Ruby sun-filter glass
    add_lathe_z(m, [(-0.115, 0.008), (-0.068, 0.010)], n_seg=14, mat_slot=1, offset=(0.012, 0.175, 0.0))  # Sighting telescope tube
    built["rsm_brass_mariner_octant"] = export_sculpted_prop_glb_v2(
        "rsm_brass_mariner_octant", m,
        [
            {"color": "#1E1918", "metallic": 0.00, "roughness": 0.30, "library": "wood.mahogany"},
            MAT_BRASS,
            {"color": "#E6ECF2", "metallic": 0.96, "roughness": 0.06, "relief": ""},
            {"color": "#B82018", "metallic": 0.04, "roughness": 0.12, "relief": ""},
        ],
        {
            "label": "Engraved Vernier Brass Mariner's Sea-Octant w/ Ebony Frame & Horizon Mirrors",
            "hand": "R", "kind": "tool", "grip": "fist", "blade": [0.08, 0.33],
            "people": "ring_sea_mariners", "culture_label": "Ring Sea Mariners", "subset": "Ring Sea Navigation, Shipwright & Pirate Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 21. `rsm_caulking_mallet_pin` (Ring Sea Mariners — shipwright caulking mallet & brass belaying pin)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_lathe_y(m, [(-0.145, 0.005), (-0.125, 0.019), (-0.095, 0.014), (0.285, 0.015), (0.325, 0.019), (0.335, 0.005)], n_seg=18, mat_slot=0)
    add_helical_cord(m, -0.075, 0.065, 0.016, 0.016, 5.0, 0.0028, mat_slot=2, n_steps=20)
    # Long double-ended live-oak caulking mallet head (`z = -0.115..+0.115` at `y = 0.295`) w/ 4 iron/brass strike ferrules
    add_lathe_z(
        m,
        [(-0.118, 0.005), (-0.112, 0.026), (-0.035, 0.032), (0.035, 0.032), (0.112, 0.026), (0.118, 0.005)],
        n_seg=22, mat_slot=0, offset=(0.0, 0.295, 0.0),
    )
    for sz_f, r_f in ((-0.098, 0.028), (-0.042, 0.033), (0.042, 0.033), (0.098, 0.028)):
        add_lathe_z(m, [(sz_f - 0.009, r_f), (sz_f + 0.009, r_f)], n_seg=22, mat_slot=3, offset=(0.0, 0.295, 0.0))
    # Turned solid-brass belaying pin slung on tarred marline lanyard alongside handle!
    add_swept_tube(m, [(0.0, -0.125, 0.0), (0.018, -0.155, -0.024), (0.024, -0.095, -0.034)], [(0.0032, 0.0032)] * 3, mat_slot=2, n_seg=8)
    add_lathe_y(
        m,
        [(-0.215, 0.004), (-0.145, 0.010), (-0.075, 0.011), (-0.068, 0.018), (-0.055, 0.011), (-0.025, 0.016), (-0.010, 0.018), (-0.004, 0.004)],
        n_seg=18, mat_slot=1, offset=(0.024, 0.0, -0.036),
    )
    built["rsm_caulking_mallet_pin"] = export_sculpted_prop_glb_v2(
        "rsm_caulking_mallet_pin", m,
        [
            MAT_TEAK,
            MAT_BRASS,
            MAT_SENNIT,
            {"color": "#424850", "metallic": 0.90, "roughness": 0.38, "library": "metal.steel.hammered"},
        ],
        {
            "label": "Shipwright's Live-Oak Caulking Mallet & Turned Brass Belaying Pin",
            "hand": "R", "kind": "tool", "grip": "fist", "blade": [0.24, 0.34],
            "people": "ring_sea_mariners", "culture_label": "Ring Sea Mariners", "subset": "Ring Sea Navigation, Shipwright & Pirate Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 22. `rsm_false_beacon_sulfur_lantern` (Pirates — hooded corroded-brass wrecker lantern w/ sulfur lens)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    add_torus_link(m, (0.0, 0.0, 0.018), 0.032, 0.024, 0.0055, "yz", mat_slot=0)
    # Vented corroded-brass Boiling-Bay storm-lantern chimney (`z = 0.040..0.092`), cylindrical body (`z = 0.092..0.228`), oil font (`z = 0.228..0.258`)
    add_lathe_z(
        m,
        [(0.038, 0.006), (0.052, 0.038), (0.078, 0.044), (0.094, 0.068), (0.228, 0.068), (0.248, 0.074), (0.258, 0.058), (0.262, 0.005)],
        n_seg=24, mat_slot=0, flute_amp=0.03, flute_freq=8,
    )
    # Hooded wrecker blinder visor & forward (`-X` / `+Y` visible) protruding bullseye sulfur condenser lens!
    add_lathe_x(m, [(-0.058, 0.048), (-0.078, 0.046), (-0.082, 0.040)], n_seg=22, mat_slot=1, offset=(0.0, 0.0, 0.160))
    add_lathe_x(m, [(-0.076, 0.040), (-0.094, 0.032), (-0.100, 0.005)], n_seg=22, mat_slot=2, offset=(0.0, 0.0, 0.160))
    # Protective crossed brass wire lens-guard bars
    for ang_g in (0.0, 0.5 * math.pi):
        cy_g, cz_g = math.cos(ang_g) * 0.044, math.sin(ang_g) * 0.044
        add_swept_tube(
            m,
            [(-0.076, -cy_g, 0.160 - cz_g), (-0.103, 0.0, 0.160), (-0.076, cy_g, 0.160 + cz_g)],
            [(0.0032, 0.0032)] * 3, mat_slot=1, n_seg=8,
        )
    built["rsm_false_beacon_sulfur_lantern"] = export_sculpted_prop_glb_v2(
        "rsm_false_beacon_sulfur_lantern", m,
        [
            {"color": "#588672", "metallic": 0.86, "roughness": 0.46, "library": "metal.bronze.verdigris"},
            MAT_BRASS,
            {"color": "#C6F538", "metallic": 0.04, "roughness": 0.12, "emissive": "#B2F024", "emissive_energy": 2.8},
        ],
        {
            "label": "Boiling-Bay Hooded Corroded-Brass Wrecker Storm-Lantern w/ Green-Yellow Sulfur Lens",
            "hand": "L", "kind": "tool", "grip": "fist",
            "hang": [0, 0, 1], "hang_clear": [0.086, 0.086, 0.262],
            "people": "ring_sea_mariners", "culture_label": "Ring Sea Pirates & Wreckers", "subset": "Ring Sea Navigation, Shipwright & Pirate Gear",
        },
    )

    # -------------------------------------------------------------------------------------------------------
    # 23. `Sip_PirateStonewareGrogJug` (Pirates — salt-glazed Bellarmine stoneware grog jug w/ Hooked-Sun stamp)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    jx_p = 0.026
    jug_prof = [
        (-0.102, 0.005), (-0.096, 0.048), (-0.045, 0.072), (0.020, 0.068),
        (0.075, 0.042), (0.108, 0.022), (0.134, 0.024), (0.136, 0.018),
        (0.098, 0.016), (0.055, 0.004),
    ]
    add_lathe_y(m, jug_prof, n_seg=28, mat_slot=0, offset=(jx_p, 0.0, 0.0), flute_amp=0.025, flute_freq=9)
    # Finger-loop stoneware ear-handle on `-Z` + chained cork stopper + Gold-on-Black Hooked-Sun shoulder medallion (`+Z`)!
    add_swept_tube(
        m,
        [(jx_p, 0.118, -0.020), (jx_p, 0.112, -0.055), (jx_p, 0.058, -0.068), (jx_p, 0.042, -0.052)],
        [(0.007, 0.010)] * 4, mat_slot=0, n_seg=10,
    )
    add_lathe_z(m, [(0.050, 0.028), (0.064, 0.026), (0.066, 0.003)], n_seg=20, mat_slot=1, offset=(jx_p, 0.048, 0.0))
    add_lathe_y(m, [(0.072, 0.004), (0.082, 0.015), (0.102, 0.018), (0.105, 0.004)], n_seg=14, mat_slot=2, offset=(jx_p, 0.0, 0.046))
    add_swept_tube(m, [(jx_p, 0.112, 0.020), (jx_p, 0.096, 0.044)], [(0.0028, 0.0028)] * 2, mat_slot=2, n_seg=6)
    sip_grog = []
    for sk_i, (snm, sy_l, sr_l) in enumerate((("Sip_0", 0.126, 0.017), ("Sip_1", 0.108, 0.0165), ("Sip_2", 0.090, 0.016))):
        sm = gnat.NativePropMesh()
        add_lathe_y(sm, [(-0.003, 0.002), (0.0, sr_l), (0.003, 0.002)], n_seg=18, mat_slot=3)
        sip_grog.append((snm, sm, (jx_p, sy_l, 0.0), {"stage": sk_i, "edible": "drink"}))
    built["Sip_PirateStonewareGrogJug"] = export_sculpted_prop_glb_v2(
        "Sip_PirateStonewareGrogJug", m,
        [
            {"color": "#8A5E3E", "metallic": 0.00, "roughness": 0.32, "library": "ceramic.terracotta"},
            {"custom_band_fn": band_hooked_sun_pirate()},
            MAT_SENNIT,
            {"color": "#582410", "metallic": 0.04, "roughness": 0.10, "relief": ""},
        ],
        {
            "label": "Salt-Glazed Bellarmine Stoneware Grog Jug w/ Hooked-Sun Stamp & Cork",
            "hand": "R", "kind": "cup", "grip": "fist",
            "upright": [0, 1, 0], "point": [0.045, 0.134, -0.015],
            "edible": {"kind": "drink", "mode": "drink", "stages": ["Sip_0", "Sip_1", "Sip_2"]},
            "people": "ring_sea_mariners", "culture_label": "Ring Sea Pirates & Wreckers", "subset": "Ring Sea Navigation, Shipwright & Pirate Gear",
        },
        stage_nodes=sip_grog,
        marker_nodes=[("Sip_Pos", (0.045, 0.134, -0.015), {"socket": "Sip_Pos"}), ("Sip_Rim", (0.045, 0.134, -0.015), {"socket": "Sip_Rim"})],
    )

    # -------------------------------------------------------------------------------------------------------
    # 24. `Bite_SailorSaltedSeaLionHardtack` (Sailors — square sea-biscuit & dark spiced sea-lion jerky strip)
    # -------------------------------------------------------------------------------------------------------
    m = gnat.NativePropMesh()
    # Tarred twine / sailcloth grip wrap at base (`y = -0.055..+0.022`)
    m.add_box((0.0, -0.018, 0.0), (0.015, 0.036, 0.040), mat_slot=0, bevel=0.004)
    add_helical_cord(m, -0.042, 0.012, 0.018, 0.042, 2.5, 0.0028, mat_slot=1, n_steps=16)
    jerky_bites = []
    for bi, (bnm, y_hi) in enumerate((("Bite_0", 0.142), ("Bite_1", 0.102), ("Bite_2", 0.064))):
        bm = gnat.NativePropMesh()
        cy_j = 0.5 * (0.015 + y_hi)
        hy_j = 0.5 * (y_hi - 0.015)
        bm.add_box((-0.003, cy_j, 0.0), (0.010, hy_j * 0.88, 0.038), mat_slot=2, bevel=0.004)
        # Thick twisted strip of dark spiced salted sea-lion jerky rising slightly above the biscuit
        add_swept_tube(
            bm,
            [(0.011, 0.015, -0.008), (0.013, cy_j, 0.006), (0.010, y_hi, -0.004)],
            [(0.007, 0.018), (0.008, 0.020), (0.005, 0.014)],
            mat_slot=3, n_seg=12, flute_amp=0.12, flute_freq=4, twist_rad=6.0,
        )
        jerky_bites.append((bnm, bm, (0.0, 0.0, 0.0), {"stage": bi, "edible": "food"}))
    built["Bite_SailorSaltedSeaLionHardtack"] = export_sculpted_prop_glb_v2(
        "Bite_SailorSaltedSeaLionHardtack", m,
        [
            {"color": "#B8AA8E", "metallic": 0.00, "roughness": 0.80, "library": "cloth.canvas.oiled"},
            MAT_SENNIT,
            {"color": "#CFA86E", "metallic": 0.00, "roughness": 0.76, "relief": "quilted_kazaghand"},
            {"color": "#4E1D14", "metallic": 0.02, "roughness": 0.34, "relief": "salamander_scute"},
        ],
        {
            "label": "Square Ship's Sea-Biscuit & Dark Spiced Salted Sea-Lion Jerky Strip",
            "hand": "R", "kind": "food", "grip": "wide", "point": [0.016, 0.132, -0.002],
            "edible": {"kind": "food", "mode": "eat", "stages": ["Bite_0", "Bite_1", "Bite_2"]},
            "people": "ring_sea_mariners", "culture_label": "Ring Sea Mariners", "subset": "Ring Sea Navigation, Shipwright & Pirate Gear",
        },
        stage_nodes=jerky_bites,
        marker_nodes=[("Bite_Pos", (0.016, 0.132, -0.002), {"socket": "Bite_Pos"}), ("Bite_Tip", (0.016, 0.132, -0.002), {"socket": "Bite_Tip"})],
    )

    return built


# ===========================================================================================================
# 4. REGISTRY MERGE (`godot_native_props.json` & `props.json`) + END-TO-END VERIFICATION
# ===========================================================================================================

def update_prop_registries_and_audit(built_24: Dict[str, Dict[str, Any]]) -> Tuple[int, int]:
    gnp_path = GODOT_CHAR_DIR / "godot_native_props.json"
    pj_path = GODOT_CHAR_DIR / "props.json"

    gnp_doc = json.loads(gnp_path.read_text(encoding="utf-8"))
    pj_doc = json.loads(pj_path.read_text(encoding="utf-8"))

    gnp_by_id: Dict[str, int] = {str(p["id"]): i for i, p in enumerate(gnp_doc["props"])}
    pj_by_id: Dict[str, int] = {str(p["id"]): i for i, p in enumerate(pj_doc["props"])}

    # 1. Upgrade Part 1 (40 existing/legacy arms) GLBs on disk and port all 40 into `godot_native_props.json`!
    for pid in ZEIJANI_8_IDS:
        _upgrade_zeijani_glb_in_place(pid)
        rec = copy.deepcopy(gnp_doc["props"][gnp_by_id[pid]])
        rec["godot_native"] = True
        rec.setdefault("name", rec.get("label", pid))
        gnp_doc["props"][gnp_by_id[pid]] = rec
        if pid not in pj_by_id:
            pj_by_id[pid] = len(pj_doc["props"])
            pj_doc["props"].append({k: v for k, v in rec.items() if k != "godot_native"})

    for pid in ASH_NOMAD_10_IDS:
        rec = copy.deepcopy(gnp_doc["props"][gnp_by_id[pid]])
        _upgrade_existing_meshy_or_legacy_glb_v2(str(rec["glb"]), pid)
        rec["godot_native"] = True
        rec.setdefault("name", rec.get("label", pid))
        gnp_doc["props"][gnp_by_id[pid]] = rec

    for pid in ISLANDER_5_IDS + HYKKOUSOI_12_IDS + MARINER_BANDIT_5_IDS:
        assert pid in pj_by_id, f"Missing legacy prop in props.json: {pid}"
        base_rec = copy.deepcopy(pj_doc["props"][pj_by_id[pid]])
        _upgrade_existing_meshy_or_legacy_glb_v2(str(base_rec["glb"]), pid)
        nat_rec = copy.deepcopy(base_rec)
        nat_rec.setdefault("name", nat_rec.get("label", pid))
        nat_rec["godot_native"] = True
        if pid in gnp_by_id:
            gnp_doc["props"][gnp_by_id[pid]] = nat_rec
        else:
            gnp_by_id[pid] = len(gnp_doc["props"])
            gnp_doc["props"].append(nat_rec)

    # 2. Register all 24 net-new Part 2 props in BOTH `godot_native_props.json` and `props.json`!
    for pid in PART2_24_IDS:
        nat_rec = copy.deepcopy(built_24[pid])
        nat_rec["godot_native"] = True
        if pid in gnp_by_id:
            gnp_doc["props"][gnp_by_id[pid]] = nat_rec
        else:
            gnp_by_id[pid] = len(gnp_doc["props"])
            gnp_doc["props"].append(nat_rec)

        pj_rec = {k: v for k, v in nat_rec.items() if k != "godot_native"}
        if pid in pj_by_id:
            pj_doc["props"][pj_by_id[pid]] = pj_rec
        else:
            pj_by_id[pid] = len(pj_doc["props"])
            pj_doc["props"].append(pj_rec)

    gnp_path.write_text(json.dumps(gnp_doc, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
    pj_path.write_text(json.dumps(pj_doc, indent=2, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")

    # 3. Strict 64-prop verification
    gnp_reload = {str(p["id"]): p for p in json.loads(gnp_path.read_text(encoding="utf-8"))["props"]}
    pj_reload = {str(p["id"]): p for p in json.loads(pj_path.read_text(encoding="utf-8"))["props"]}

    for pid in PART1_40_IDS + PART2_24_IDS:
        assert pid in gnp_reload, f"{pid} missing from godot_native_props.json"
        assert pid in pj_reload, f"{pid} missing from props.json"
        glb_p = GODOT_CHAR_DIR / str(gnp_reload[pid]["glb"])
        assert glb_p.is_file(), f"Missing GLB on disk: {glb_p}"
        assert_glb_100pct_pbr(glb_p)
        j, b = glbio.read_glb(glb_p.read_bytes())
        for m_o in j["meshes"]:
            for pr_o in m_o["primitives"]:
                at = pr_o["attributes"]
                for req_a in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "TEXCOORD_1"):
                    assert req_a in at, f"{pid} missing {req_a}"
        for mat_o in j["materials"]:
            pbr_o = mat_o["pbrMetallicRoughness"]
            ia = j["images"][j["textures"][pbr_o["baseColorTexture"]["index"]]["source"]]
            io_m = j["images"][j["textures"][pbr_o["metallicRoughnessTexture"]["index"]]["source"]]
            in_m = j["images"][j["textures"][mat_o["normalTexture"]["index"]]["source"]]
            for im_chk, exp_sz in ((ia, (1024, 1024)), (io_m, (512, 512)), (in_m, (512, 512))):
                assert im_chk["mimeType"] == "image/jpeg", f"{pid} non-JPEG map: {im_chk}"
                bv = j["bufferViews"][im_chk["bufferView"]]
                sz = Image.open(io.BytesIO(b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]])).size
                assert sz == exp_sz, f"{pid} image {im_chk.get('name')} size {sz} != {exp_sz}"
        if pid in PART2_EDIBLE_IDS:
            n_names = {nd.get("name", "") for nd in j["nodes"]}
            stages = gnp_reload[pid]["edible"]["stages"]
            assert len(stages) == 3 and all(st in n_names for st in stages), f"{pid} missing stages {stages}"
        if pid == "msh_isl_valapo_war_paddle":
            n_names = {nd.get("name", "") for nd in j["nodes"]}
            assert {"msh_isl_valapo_war_paddle", "Tassel_0", "Tassel_0_tip"}.issubset(n_names), "valapo tassel lost!"

    return len(gnp_reload), len(pj_reload)


def main() -> None:
    t0 = time.perf_counter()
    print("[ringsea_throne_props_native] Building 24 net-new 1K PBR cultural tools & Sip_*/Bite_* edibles...")
    built_24 = build_24_new_ringsea_throne_props()
    assert len(built_24) == 24, f"Expected 24 new props, got {len(built_24)}"

    print("[ringsea_throne_props_native] Upgrading & porting 40 existing/legacy arms + syncing JSON registries...")
    n_gnp, n_pj = update_prop_registries_and_audit(built_24)
    dt = time.perf_counter() - t0
    print(
        f"[OK] Verified all 64 props (40 upgraded/ported + 24 net-new) in {dt:.2f}s | "
        f"godot_native_props.json={n_gnp}, props.json={n_pj}"
    )


if __name__ == "__main__":
    main()
