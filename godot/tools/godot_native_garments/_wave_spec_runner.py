#!/usr/bin/env python3
"""
godot/tools/godot_native_garments/_wave_spec_runner.py

Reusable data-driven production runner + verifier for Krator Outfit Quality Pass Waves 3-6.
Executes the hardened 8-function Krator stack (F1-F8):
  F1: Parametric garment blocks (proven cross=0 TailoredBlockSpec presets)
  F2: Symmetric MeshTailor PBD cloth drape + clean sleeve cuffs + edge-midpoint skin clearance
  F3: .mhclo C0 normal-tilt + closed 2-manifold *rigid 3-vertex triad hardware (0.0e+00 m morph error)
  F4: hm08 _VIDX cross-sex retargeting (mpfb_male -> mpfb_female)
  F5: 360-deg solidified forged plate armor + full-dome zero-clip pauldrons + dense inside-out clearance
  F6: 1024x1024 4x-RGSS cross-UV-seam geodesic decals (warpaint, tattoos, heraldry, sigils)
  F7: Hydrated 1K PBR textures + cultural material taboo validator + plate mottle cap (std <= 22)
  F8: Godot 4.7.2 KCharSpringCloth metadata + capsule collider specification
"""
from __future__ import annotations

import json
import struct
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np
from PIL import Image
import io

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import _wave_upgrade_kernel as wk  # noqa: E402
from _trailside_pbr import (  # noqa: E402
    MultiMatMeshBuilder,
    PBRMatSpec,
    SceneNodeSpec,
    assert_glb_100pct_pbr,
    export_pbr_setpieces_glb,
)
from garments import core as gcore  # noqa: E402
from garments.types import plate_forge as pforge  # noqa: E402
import parametric_pattern as ppat  # noqa: E402


# Proven cross=0 TailoredBlockSpec presets from Waves 1 & 2
def make_block_spec(preset: str, style_id: str) -> ppat.TailoredBlockSpec:
    if preset == "robe":
        return ppat.TailoredBlockSpec(
            style_id=style_id,
            chest_ease=0.13, waist_ease=0.12, hip_ease=0.24, hem_flare=0.18,
            hem_drop_ratio=0.64, sleeve_span_ratio=0.45,
        )
    if preset == "coat":
        return ppat.TailoredBlockSpec(
            style_id=style_id,
            chest_ease=0.11, waist_ease=0.09, hip_ease=0.22, hem_flare=0.16,
            hem_drop_ratio=0.56, sleeve_span_ratio=0.45,
        )
    if preset == "doublet":
        return ppat.TailoredBlockSpec(
            style_id=style_id,
            chest_ease=0.12, waist_ease=0.11, hip_ease=0.22, hem_flare=0.17,
            hem_drop_ratio=0.52, sleeve_span_ratio=0.44,
        )
    if preset == "sleeveless":
        return ppat.TailoredBlockSpec(
            style_id=style_id,
            chest_ease=0.10, waist_ease=0.09, hip_ease=0.18, hem_flare=0.12,
            hem_drop_ratio=0.46, sleeve_span_ratio=0.38,
        )
    raise ValueError(f"Unknown block preset: {preset!r}")


def _export_outfit_glb(
    out_dir: Path,
    gen_name: str,
    outfit_id: str,
    group_id: str,
    body_id: str,
    mb: MultiMatMeshBuilder,
    mats: Dict[str, PBRMatSpec],
    used_mats: Sequence[str],
    taboo_profile: Optional[str],
    all_P_list: Sequence[np.ndarray],
    scale_tag: float = 1.0,
) -> Dict[str, Any]:
    wk.validate_cultural_taboos(outfit_id, taboo_profile, used_mats, mats)
    out_path = out_dir / f"{outfit_id}.glb"
    tris, nbytes, _ = export_pbr_setpieces_glb(
        out_path,
        outfit_id,
        [SceneNodeSpec(name=outfit_id, visual=mb)],
        mats,
        gen_name,
    )
    if taboo_profile == "kimr":
        wk.patch_zero_metal_glb(out_path)
    assert_glb_100pct_pbr(out_path)
    ctx = wk.get_body_context(body_id)
    P_all = np.vstack([p.astype(np.float32) for p in all_P_list])
    n_pen, min_clr_m = wk.measure_skin_penetrations(P_all, ctx, threshold_m=-0.0020)
    return {
        "outfit_id": outfit_id,
        "group": group_id,
        "body_id": body_id,
        "glb": out_path.name,
        "tris": int(tris),
        "bytes": int(nbytes),
        "used_materials": sorted(set(used_mats)),
        "taboo_profile": taboo_profile,
        "scale_tag": float(scale_tag),
        "skin_penetrations_lt_neg2mm": int(n_pen),
        "min_skin_clearance_mm": round(min_clr_m * 1000.0, 2),
    }


def build_parametric_pair(
    out_dir: Path,
    gen_name: str,
    mats: Dict[str, PBRMatSpec],
    spec: Dict[str, Any],
) -> Dict[str, Any]:
    base_id = spec["id"]
    group_id = spec["group"]
    label = spec["label"]
    preset = spec.get("preset", "coat")
    sleeveless = bool(spec.get("sleeveless", preset == "sleeveless"))
    belted = bool(spec.get("belted", True))
    block_spec = make_block_spec(preset, base_id)
    cloth_mat = spec["cloth_mat"]
    sash_mat = spec.get("sash_mat")
    collar_mat = spec.get("collar_mat")
    medallion_mat = spec["medallion_mat"]
    scroll_mat = spec.get("scroll_mat")
    satchel_mat = spec.get("satchel_mat")
    pauldron_mat = spec.get("pauldron_mat")
    pauldron_lames = int(spec.get("pauldron_lames", 3))
    star_flute = float(spec.get("star_flute", 0.0))
    star_lobes = int(spec.get("star_lobes", 8))
    collar_height = float(spec.get("collar_height", 0.050))
    taboo_profile = spec.get("taboo_profile")
    geodesic_cfg = spec.get("geodesic_cfg")
    save_morph_delta = bool(spec.get("save_morph_delta", False))
    scale_tag = float(spec.get("scale_tag", 1.0))

    ctx_m = wk.get_body_context("mpfb_male")
    ctx_f = wk.get_body_context("mpfb_female")

    P_cm, N_cm, UV_c, T_c, d_stats = wk.drape_parametric_garment(
        ctx_m, block_spec, belted=belted, sleeveless=sleeveless, uv_scale=2.4, min_gap=0.0068, symmetrize=True
    )
    P_cf, N_cf, r_stats = wk.retarget_garment_cross_sex(P_cm, T_c, "mpfb_male", ctx_f, min_gap=0.0068, sleeveless=sleeveless)

    geodesic_meta: Optional[Dict[str, Any]] = None
    if geodesic_cfg is not None:
        mask_png = out_dir / geodesic_cfg["filename"]
        g_stats = wk.bake_geodesic_decal_png(
            ctx_m,
            decals=geodesic_cfg["decals"],
            col_primary_rgb=geodesic_cfg["col_primary"],
            col_accent_rgb=geodesic_cfg["col_accent"],
            out_png=mask_png,
            tex_size=1024,
        )
        geodesic_meta = {"png": mask_png.name, "stats": g_stats}

    pair_out: Dict[str, Any] = {
        "label": label,
        "group": group_id,
        "notes": spec.get("notes", ""),
        "pipeline": "F1+F2+F3+F4" + ("+F5" if pauldron_mat else "") + ("+F6" if geodesic_cfg else "") + "+F7+F8",
        "drape": d_stats,
        "retarget": r_stats,
        "geodesic_decal": geodesic_meta,
    }

    for suffix, body_id, ctx, P_cloth, N_cloth in (
        ("m", "mpfb_male", ctx_m, P_cm, N_cm),
        ("f", "mpfb_female", ctx_f, P_cf, N_cf),
    ):
        oid = f"{base_id}_{suffix}"
        mb = MultiMatMeshBuilder(oid, mats)
        used_mats: List[str] = [cloth_mat]
        P_parts: List[np.ndarray] = [P_cloth]
        mb.add_raw(cloth_mat, P_cloth, N_cloth, UV_c, T_c.reshape(-1))

        P_belt_host, N_belt_host = P_cloth, N_cloth
        if sash_mat:
            P_s, N_s, UV_s, T_s = wk.build_wrap_sash_belt(
                P_cloth, ctx.meas.waist_y, band_h=0.066, ease=0.0022, body_ctx=ctx
            )
            mb.add_raw(sash_mat, P_s, N_s, UV_s, T_s.reshape(-1))
            used_mats.append(sash_mat)
            P_parts.append(P_s)
            P_belt_host, N_belt_host = P_s, N_s

        if collar_mat:
            P_col, N_col, UV_col, T_col = wk.build_standing_collar_wrap(
                ctx, height=min(collar_height, 0.052), flare_top=0.005, P_cloth=P_cloth
            )
            mb.add_raw(collar_mat, P_col, N_col, UV_col, T_col.reshape(-1))
            used_mats.append(collar_mat)
            P_parts.append(P_col)

        rigid_specs: List[Tuple[np.ndarray, int]] = []
        anc_front = wk.find_cloth_anchor(P_cloth, ctx.meas.waist_y, target_x=0.0, prefer_front=True)
        p_bfront, _ = wk.belt_surface_anchor(P_belt_host, N_belt_host, ctx.meas.waist_y, angle_deg=0.0)
        med_size = (0.064, 0.054, 0.018) if suffix == "m" else (0.056, 0.046, 0.016)
        med_center = np.array([0.0, ctx.meas.waist_y, float(p_bfront[2]) + 0.007], dtype=np.float32)
        P_med, N_med, UV_med, T_med = wk.build_rigid_medallion(
            med_center, size_xyz=med_size, star_flute=star_flute, star_lobes=star_lobes
        )
        mb.add_raw(medallion_mat, P_med, N_med, UV_med, T_med.reshape(-1))
        used_mats.append(medallion_mat)
        P_parts.append(P_med)
        rigid_specs.append((P_med, anc_front))

        if scroll_mat:
            p_br, n_br = wk.belt_surface_anchor(P_belt_host, N_belt_host, ctx.meas.waist_y - 0.015, angle_deg=42.0)
            anc_r = wk.find_cloth_anchor(P_cloth, ctx.meas.waist_y - 0.055, target_x=float(p_br[0]), prefer_front=True, band_x=0.07)
            sc_center = p_br + n_br * 0.012 + np.array([0.0, -0.044, 0.0], dtype=np.float32)
            P_sc, N_sc, UV_sc, T_sc = wk.build_rigid_scroll_case(
                sc_center, radius=0.018, length=0.132, tilt_z_deg=-14.0
            )
            P_sc = wk.seat_rigid_hip_prop(P_sc, n_br, ctx, min_skin_clr=0.0065)
            mb.add_raw(scroll_mat, P_sc, N_sc, UV_sc, T_sc.reshape(-1))
            used_mats.append(scroll_mat)
            P_parts.append(P_sc)
            rigid_specs.append((P_sc, anc_r))

        if satchel_mat:
            p_bl, n_bl = wk.belt_surface_anchor(P_belt_host, N_belt_host, ctx.meas.waist_y - 0.015, angle_deg=-42.0)
            anc_l = wk.find_cloth_anchor(P_cloth, ctx.meas.waist_y - 0.055, target_x=float(p_bl[0]), prefer_front=True, band_x=0.07)
            sat_center = p_bl + n_bl * 0.014 + np.array([0.0, -0.040, 0.0], dtype=np.float32)
            P_sat, N_sat, UV_sat, T_sat = wk.build_rigid_satchel(
                sat_center, size_xyz=(0.084, 0.098, 0.034), yaw_deg=-42.0
            )
            P_sat = wk.seat_rigid_hip_prop(P_sat, n_bl, ctx, min_skin_clr=0.0065)
            mb.add_raw(satchel_mat, P_sat, N_sat, UV_sat, T_sat.reshape(-1))
            used_mats.append(satchel_mat)
            P_parts.append(P_sat)
            rigid_specs.append((P_sat, anc_l))

        delta_path = (out_dir / f"{oid}_hm_delta.bin") if (save_morph_delta and suffix == "m") else None
        rigid_err = wk.verify_mhclo_rigid_morph(body_id, P_cloth, rigid_specs, slot="torso", save_delta_path=delta_path)

        if pauldron_mat:
            gcore.set_body(body_id)
            dummy_paint = {"base": (0.8, 0.8, 0.8), "fabric": "metal.bronze"}
            raw_pauls = pforge.forged_pauldrons(
                f"{oid}_paul", dummy_paint, trim_paint=dummy_paint, lames=pauldron_lames, haute_piece=False, ease=0.0082, dr=0.0075
            )
            for P_p, N_p, UV_p, T_p in wk.snug_pauldrons_over_cloth(raw_pauls, P_cloth, N_cloth, ctx, max_float_m=0.0102):
                mb.add_raw(pauldron_mat, P_p, N_p, UV_p * 1.8, T_p.reshape(-1))
                P_parts.append(P_p)
            used_mats.append(pauldron_mat)

        meta = _export_outfit_glb(out_dir, gen_name, oid, group_id, body_id, mb, mats, used_mats, taboo_profile, P_parts, scale_tag=scale_tag)
        meta["rigid_morph_error_m"] = float(rigid_err)
        meta["spring_cloth"] = wk.build_spring_cloth_spec(oid, block_spec.style_id, ctx.meas.waist_y, d_stats["hem_y"])
        pair_out[suffix] = meta
        print(
            f"  [OK] {oid:<40} | {meta['tris']:5d} tris | pen={meta['skin_penetrations_lt_neg2mm']} "
            f"| cross={d_stats['self_crossings']} | rigid_err={rigid_err:.1e} m | {meta['bytes']/1024.0:5.1f} KB"
        )

    return pair_out


def build_forged_armor_pair(
    out_dir: Path,
    gen_name: str,
    mats: Dict[str, PBRMatSpec],
    spec: Dict[str, Any],
) -> Dict[str, Any]:
    base_id = spec["id"]
    group_id = spec["group"]
    label = spec["label"]
    breech_mat = spec["breech_mat"]
    kilt_mat = spec["kilt_mat"]
    plate_mat = spec["plate_mat"]
    trim_mat = spec["trim_mat"]
    pauldron_mat = spec.get("pauldron_mat")
    include_pauldrons = bool(spec.get("include_pauldrons", True))
    lames = int(spec.get("lames", 4))
    helm_mode = spec.get("helm_mode", "galea")
    rigid_medallion_mat = spec.get("rigid_medallion_mat")
    star_flute = float(spec.get("star_flute", 0.12))
    star_lobes = int(spec.get("star_lobes", 8))
    taboo_profile = spec.get("taboo_profile")
    geodesic_cfg = spec.get("geodesic_cfg")
    scale_tag = float(spec.get("scale_tag", 1.0))

    ctx_m = wk.get_body_context("mpfb_male")
    geodesic_meta: Optional[Dict[str, Any]] = None
    if geodesic_cfg is not None:
        mask_png = out_dir / geodesic_cfg["filename"]
        g_stats = wk.bake_geodesic_decal_png(
            ctx_m,
            decals=geodesic_cfg["decals"],
            col_primary_rgb=geodesic_cfg["col_primary"],
            col_accent_rgb=geodesic_cfg["col_accent"],
            out_png=mask_png,
            tex_size=1024,
        )
        geodesic_meta = {"png": mask_png.name, "stats": g_stats}

    pair_out: Dict[str, Any] = {
        "label": label,
        "group": group_id,
        "notes": spec.get("notes", ""),
        "pipeline": "F5" + ("+F3" if rigid_medallion_mat else "") + ("+F6" if geodesic_cfg else "") + "+F7+F8",
        "geodesic_decal": geodesic_meta,
    }

    p_plate = {"base": (0.76, 0.78, 0.82), "fabric": "plate_main"}
    p_trim = {"base": (0.86, 0.68, 0.34), "fabric": "plate_trim"}
    p_wool = {"base": (0.42, 0.22, 0.22), "fabric": "under_breech"}
    p_kilt = {"base": (0.38, 0.23, 0.14), "fabric": "kilt_main"}

    for suffix, body_id in (("m", "mpfb_male"), ("f", "mpfb_female")):
        oid = f"{base_id}_{suffix}"
        ctx = wk.get_body_context(body_id)
        gcore.set_body(body_id)

        cuir_parts = pforge.forged_cuirass(f"{oid}_cuir", p_plate, trim_paint=p_trim, style="musculata")
        gorg_part = pforge.forged_gorget(f"{oid}_gorg", p_trim, p_plate, cuir_parts)
        paul_parts = (
            pforge.forged_pauldrons(f"{oid}_paul", p_plate, trim_paint=p_trim, lames=lames, haute_piece=False)
            if include_pauldrons else []
        )
        pter_parts = pforge.forged_pteruges_skirt(f"{oid}_pter", p_kilt, p_wool, metal_trim_paint=p_trim)

        helm_parts: List[Any] = []
        if helm_mode == "galea":
            helm_parts = pforge.forged_galea(
                f"{oid}_galea", p_plate, p_trim, cheek_guards=True, neck_guard=True, brow_peak=True
            )
        elif helm_mode == "desert_cap":
            helm_parts = pforge.forged_galea(
                f"{oid}_dcap", p_plate, p_trim, cheek_guards=False, neck_guard=True, brow_peak=True
            )
        elif helm_mode == "brow_crown":
            helm_parts = [
                pforge.forged_skull_bowl(f"{oid}_crown", p_trim, f_brow=0.66, f_low=0.38, high=1.12, ease=0.0185)
            ]

        sub_parts = [p for p in pter_parts if p is not None and "_sub" in str(getattr(p, "name", ""))]
        kilt_parts = [p for p in pter_parts if p is not None and "_sub" not in str(getattr(p, "name", ""))]

        mb = MultiMatMeshBuilder(oid, mats)
        used_mats: List[str] = [breech_mat, kilt_mat, plate_mat, trim_mat]
        P_parts: List[np.ndarray] = []

        breech_V_list, breech_N_list = [], []
        for pt in sub_parts:
            if getattr(pt, "P", None) is None:
                continue
            P_p, N_p, UV_p, T_p = wk.part_to_gl_mesh(pt)
            P_p, _ = wk.enforce_skin_clearance(P_p, T_p, ctx.BP, ctx.VN, min_gap=0.0040)
            N_p = wk.compute_smooth_normals(P_p, T_p)
            mb.add_raw(breech_mat, P_p, N_p, UV_p * 2.0, T_p.reshape(-1))
            P_parts.append(P_p)
            bV, bN = wk.dense_layer_cloud(P_p, T_p, ctx.tree, ctx.VN)
            breech_V_list.append(bV)
            breech_N_list.append(bN)

        V_breeches = np.vstack(breech_V_list)
        VN_breeches = np.vstack(breech_N_list)

        kilt_V_list, kilt_N_list = [V_breeches], [VN_breeches]
        for pt in kilt_parts:
            if getattr(pt, "P", None) is None:
                continue
            P_p, N_p, UV_p, T_p = wk.fit_sculpted_kilt_over_breeches(pt, V_breeches, ctx, open_dorsal_tail=False)
            mb.add_raw(kilt_mat, P_p, N_p, UV_p * 2.0, T_p.reshape(-1))
            P_parts.append(P_p)
            kV, kN = wk.dense_layer_cloud(P_p, T_p, ctx.tree, ctx.VN)
            kilt_V_list.append(kV)
            kilt_N_list.append(kN)

        V_lower = np.vstack(kilt_V_list)
        VN_lower = np.vstack(kilt_N_list)

        cuir_P_list: List[np.ndarray] = []
        cuir_V_cloud: List[np.ndarray] = []
        cuir_N_cloud: List[np.ndarray] = []
        for pt in list(cuir_parts) + [gorg_part] + list(helm_parts):
            if pt is None or getattr(pt, "P", None) is None:
                continue
            pname = str(getattr(pt, "name", ""))
            fab = str((pt.paint or {}).get("fabric", ""))
            mkey = trim_mat if fab == "plate_trim" else plate_mat
            P_p, N_p, UV_p, T_p = wk.part_to_gl_mesh(pt)
            P_p, _ = wk.enforce_skin_clearance(P_p, T_p, ctx.BP, ctx.VN, min_gap=0.0045)
            if "cuir" in pname or "gorg" in pname:
                P_p = wk.clamp_upper_armor_spikes(P_p, T_p, ctx, max_body_offset=0.044, min_skin_gap=0.0045)
            if "cuir" in pname:
                P_p, _ = wk.enforce_skin_clearance(P_p, T_p, V_lower, VN_lower, min_gap=0.0042, max_dist=0.048)
                cuir_P_list.append(P_p)
            N_p = wk.compute_smooth_normals(P_p, T_p)
            mb.add_raw(mkey, P_p, N_p, UV_p * 2.0, T_p.reshape(-1))
            P_parts.append(P_p)
            if "cuir" in pname or "gorg" in pname:
                cV, cN = wk.dense_layer_cloud(P_p, T_p, ctx.tree, ctx.VN)
                cuir_V_cloud.append(cV)
                cuir_N_cloud.append(cN)

        V_cuir = np.vstack(cuir_V_cloud) if cuir_V_cloud else None
        VN_cuir = np.vstack(cuir_N_cloud) if cuir_N_cloud else None

        for pt in list(paul_parts):
            if pt is None or getattr(pt, "P", None) is None:
                continue
            fab = str((pt.paint or {}).get("fabric", ""))
            mkey = (pauldron_mat if pauldron_mat else plate_mat) if fab != "plate_trim" else trim_mat
            if mkey not in used_mats:
                used_mats.append(mkey)
            P_p, N_p, UV_p, T_p = wk.part_to_gl_mesh(pt)
            P_p, N_p = wk.fit_forged_pauldrons_over_cuirass(
                P_p, T_p, V_cuir, VN_cuir, ctx, min_cuir_gap=0.0055, min_skin_gap=0.0070, max_body_offset=0.058
            )
            mb.add_raw(mkey, P_p, N_p, UV_p * 2.0, T_p.reshape(-1))
            P_parts.append(P_p)

        rigid_err = 0.0
        if rigid_medallion_mat and cuir_P_list:
            P_cuir_all = np.vstack(cuir_P_list)
            front_chest = P_cuir_all[
                (np.abs(P_cuir_all[:, 0]) < 0.05)
                & (np.abs(P_cuir_all[:, 1] - (ctx.meas.bust_y - 0.05)) < 0.06)
                & (P_cuir_all[:, 2] > 0.0)
            ]
            z_ch = float(front_chest[:, 2].max()) if len(front_chest) else float(ctx.meas.front_z + 0.025)
            med_center = np.array([0.0, ctx.meas.bust_y - 0.05, z_ch + 0.010], dtype=np.float32)
            P_med, N_med, UV_med, T_med = wk.build_rigid_medallion(
                med_center, size_xyz=(0.068, 0.068, 0.018), star_flute=star_flute, star_lobes=star_lobes
            )
            mb.add_raw(rigid_medallion_mat, P_med, N_med, UV_med, T_med.reshape(-1))
            used_mats.append(rigid_medallion_mat)
            P_parts.append(P_med)
            anc = wk.find_cloth_anchor(P_cuir_all, ctx.meas.bust_y - 0.05, target_x=0.0, prefer_front=True)
            rigid_err = wk.verify_mhclo_rigid_morph(body_id, P_cuir_all, [(P_med, anc)], slot="torso")

        meta = _export_outfit_glb(out_dir, gen_name, oid, group_id, body_id, mb, mats, used_mats, taboo_profile, P_parts, scale_tag=scale_tag)
        meta["rigid_morph_error_m"] = float(rigid_err)
        meta["spring_cloth"] = wk.build_spring_cloth_spec(oid, "forged_pteruges", ctx.meas.waist_y, ctx.meas.waist_y - 0.44)
        pair_out[suffix] = meta
        print(
            f"  [OK] {oid:<40} | {meta['tris']:5d} tris | pen={meta['skin_penetrations_lt_neg2mm']} "
            f"| rigid_err={rigid_err:.1e} m | {meta['bytes']/1024.0:5.1f} KB"
        )

    return pair_out


def run_wave_build(
    wave_num: int,
    title: str,
    out_dir: Path,
    gen_name: str,
    mats: Dict[str, PBRMatSpec],
    groups: List[Dict[str, str]],
    specs: List[Dict[str, Any]],
) -> None:
    only_set: Optional[set] = None
    if "--only" in sys.argv:
        idx = sys.argv.index("--only")
        only_set = set(sys.argv[idx + 1 :])

    out_dir.mkdir(parents=True, exist_ok=True)
    manifest_p = out_dir / f"wave_{wave_num}_manifest.json"
    existing: Dict[str, Any] = {}
    if only_set and manifest_p.exists():
        existing = json.loads(manifest_p.read_text(encoding="utf-8")).get("outfits", {})

    t0 = time.time()
    print(f"=== Building {title} ({len(specs)} Outfits x M/F = {len(specs)*2} GLBs) ===")
    outfits_manifest: Dict[str, Any] = {}

    cur_grp = None
    for spec in specs:
        if spec["group"] != cur_grp:
            cur_grp = spec["group"]
            gtitle = next((g["title"] for g in groups if g["id"] == cur_grp), cur_grp)
            print(f"\n--- {gtitle} ---")
        oid = spec["id"]
        if only_set is not None and oid not in only_set:
            if oid in existing:
                outfits_manifest[oid] = existing[oid]
            continue
        if spec["kind"] == "parametric":
            outfits_manifest[oid] = build_parametric_pair(out_dir, gen_name, mats, spec)
        elif spec["kind"] == "forged":
            outfits_manifest[oid] = build_forged_armor_pair(out_dir, gen_name, mats, spec)
        else:
            raise ValueError(f"Unknown outfit kind: {spec['kind']!r}")

    manifest = {
        "wave": wave_num,
        "title": title,
        "groups": groups,
        "outfits": outfits_manifest,
        "total_outfits": len(outfits_manifest),
        "total_glbs": len(outfits_manifest) * 2,
    }
    manifest_p.write_text(json.dumps(manifest, indent=2), encoding="utf-8", newline="\n")
    print(f"\n[DONE] Wrote {len(outfits_manifest)} Wave {wave_num} outfit pairs in {time.time()-t0:.2f}s -> {out_dir.relative_to(wk.REPO_ROOT).as_posix()}")


def verify_wave_suite(wave_num: int, out_dir: Path) -> None:
    manifest_p = out_dir / f"wave_{wave_num}_manifest.json"
    assert manifest_p.exists(), f"Missing manifest {manifest_p}"
    manifest = json.loads(manifest_p.read_text(encoding="utf-8"))
    outfits = manifest["outfits"]
    print(f"=== Verifying Wave {wave_num} Outfit Quality Pass Suite ({len(outfits)*2} GLBs) ===")

    total_tris = 0
    max_mottle = 0.0
    n_glbs = 0
    for base_id, entry in outfits.items():
        for sx in ("m", "f"):
            meta = entry[sx]
            glb_p = out_dir / meta["glb"]
            assert glb_p.exists(), f"Missing GLB {glb_p}"
            assert_glb_100pct_pbr(glb_p)
            assert meta["skin_penetrations_lt_neg2mm"] == 0, f"{meta['glb']}: pen={meta['skin_penetrations_lt_neg2mm']}"
            assert meta.get("rigid_morph_error_m", 0.0) <= 1e-4, f"{meta['glb']}: rigid_err={meta.get('rigid_morph_error_m')}"

            # Inspect metallic textures for plate mottle std <= 22.0 and Kimr 0.00 metal
            raw = glb_p.read_bytes()
            jlen = struct.unpack_from("<I", raw, 12)[0]
            gltf = json.loads(raw[20 : 20 + jlen].decode("utf-8"))
            bin_data = raw[20 + jlen + 8 :]
            mottle_max_local = 0.0
            for gm in gltf.get("materials", []):
                pbr = gm.get("pbrMetallicRoughness", {})
                mf = float(pbr.get("metallicFactor", 0.0))
                if meta.get("taboo_profile") == "kimr":
                    assert mf == 0.0, f"Kimr GLB {meta['glb']} has metallicFactor={mf}"
                if mf >= 0.85 and "metallicRoughnessTexture" in pbr:
                    tidx = pbr["metallicRoughnessTexture"]["index"]
                    img_idx = gltf["textures"][tidx]["source"]
                    bv = gltf["bufferViews"][gltf["images"][img_idx]["bufferView"]]
                    sl = bin_data[bv.get("byteOffset", 0) : bv.get("byteOffset", 0) + bv["byteLength"]]
                    arr = np.asarray(Image.open(io.BytesIO(sl)).convert("RGB"), dtype=np.float32)
                    std_val = float(arr[:, :, 1].std())
                    mottle_max_local = max(mottle_max_local, std_val)
            assert mottle_max_local <= 22.0, f"{meta['glb']}: plate mottle std={mottle_max_local:.2f} > 22.0"
            max_mottle = max(max_mottle, mottle_max_local)
            total_tris += int(meta["tris"])
            n_glbs += 1
            tab_tag = meta.get("taboo_profile") or "ok"
            print(
                f"  [PASS] {meta['glb']:<42} | {meta['tris']:5d} tris | pen=0 "
                f"(min={meta['min_skin_clearance_mm']:+5.2f}mm) | mottle_std={mottle_max_local:4.1f} | taboo={tab_tag}"
            )
    print(
        f"\n[ALL PASS] {n_glbs}/{n_glbs} Wave {wave_num} GLBs verified 100% 1K PBR, "
        f"0 skin penetrations, 0 taboo violations, max plate mottle std={max_mottle:.2f} <= 22.0 ({total_tris:,} total tris)."
    )
