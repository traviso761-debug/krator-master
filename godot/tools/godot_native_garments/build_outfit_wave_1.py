#!/usr/bin/env python3
"""
godot/tools/godot_native_garments/build_outfit_wave_1.py

Wave 1 Production Outfit Quality Pass Builder (F1-F8 Upgrade Stack).
Builds 12 culturally authentic Wave 1 outfits in Male + Female pairs (24 1K PBR `.glb`s),
plus 4 vector-sharp 1024x1024 4x-RGSS cross-UV-seam geodesic decals, Heavy+Muscular
morph verification binaries, KCharSpringCloth specs, and `wave_1_manifest.json`
into `godot/data/characters/outfit_wave_1/`:

  1A — Xanadu Sphere:
       1. `xa_vizier_chancery_kaftan_{m,f}`   (F1+F2+F3+F4+F7+F8)
       2. `xa_palace_chahar_aina_{m,f}`       (F5+F7)
       3. `xa_longsong_monk_chuba_{m,f}`      (F1+F2+F3+F4+F6+F7+F8)
  1B — Player Characters (PCs) & Named Party Heroes:
       4. `pc_sultan_court_panoply_{m,f}`     (F1+F2+F3+F4+F5+F7+F8)
       5. `pc_samyu_golden_tears_{m,f}`       (F1+F2+F3+F4+F5+F7+F8)
       6. `pc_frontier_wanderer_coat_{m,f}`   (F1+F2+F3+F4+F6+F7+F8)
  1C — Caravaneers (Northern, Catch & Xanadu Corridors):
       7. `caravan_master_chapan_{m,f}`       (F1+F2+F3+F4+F7+F8)
       8. `caravan_guard_brigandine_{m,f}`    (F5+F7)
  1D — Lizardmen (Great Rift Six-Caste Saurian Autarky — STRICT TABOO GATES):
       9. `lizardman_bronze_champion_{m,f}`   (F3+F5+F6+F7+F8 — 0 iron/steel, 0 woven cloth, 0 jade!)
      10. `lizardman_chitin_skirmisher_{m,f}` (F3+F5+F6+F7+F8 — 0 iron/steel, 0 woven cloth, 0 jade!)
  1E — The Order (Historians & Visionary Order of the Needle):
      11. `order_historian_habit_{m,f}`       (F1+F2+F3+F4+F6+F7+F8)
      12. `order_needle_seer_habit_{m,f}`     (F1+F2+F3+F4+F5+F7+F8 — 0% ferrous iron/steel!)
"""
from __future__ import annotations

import json
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import numpy as np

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

REPO_ROOT = wk.REPO_ROOT
OUT_DIR = REPO_ROOT / "godot" / "data" / "characters" / "outfit_wave_1"
GEN_NAME = "build_outfit_wave_1.py"


def build_wave_1_materials() -> Dict[str, PBRMatSpec]:
    """100% hydrated (>2048 B) 1K PBR material library covering all 5 Wave 1 groups."""
    mats = {
        # --- 1A Xanadu Sphere ---
        "xa_velvet_noir": PBRMatSpec("xa_velvet_noir", "cloth.velvet.cut", tint=(0.08, 0.07, 0.10), keep=0.22, rough_bias=0.14, metallic=0.0, tile_m=0.28),
        "xa_oxblood_broc": PBRMatSpec("xa_oxblood_broc", "cloth.brocade.damask", tint=(0.48, 0.09, 0.13), keep=0.34, rough_bias=0.05, metallic=0.0, tile_m=0.30),
        "xa_gold_sash": PBRMatSpec("xa_gold_sash", "cloth.silk.golden_cable", tint=(0.88, 0.66, 0.20), keep=0.36, rough_bias=-0.04, metallic=0.28, tile_m=0.24),
        "xa_peacock_broc": PBRMatSpec("xa_peacock_broc", "cloth.brocade.damask", tint=(0.10, 0.34, 0.38), keep=0.34, rough_bias=0.04, metallic=0.0, tile_m=0.30),
        "xa_saffron_wool": PBRMatSpec("xa_saffron_wool", "cloth.wool.fulled", tint=(0.82, 0.44, 0.10), keep=0.36, rough_bias=0.08, metallic=0.0, tile_m=0.34),
        "xa_indigo_sash": PBRMatSpec("xa_indigo_sash", "cloth.bazin.damask", tint=(0.12, 0.22, 0.46), keep=0.32, rough_bias=0.05, metallic=0.0, tile_m=0.28),
        "xa_steel_mirror": PBRMatSpec("xa_steel_mirror", "metal.steel.brushed", tint=(0.76, 0.79, 0.84), keep=0.38, rough_bias=-0.14, metallic=0.95, tile_m=0.28),
        "xa_brass_gilt": PBRMatSpec("xa_brass_gilt", "metal.brass.burnished", tint=(0.94, 0.72, 0.26), keep=0.40, rough_bias=-0.12, metallic=0.95, tile_m=0.24),
        "xa_copper_mantra": PBRMatSpec("xa_copper_mantra", "metal.copper.mantra", tint=(0.84, 0.44, 0.22), keep=0.40, rough_bias=-0.10, metallic=0.92, tile_m=0.24),
        "xa_ivory_scroll": PBRMatSpec("xa_ivory_scroll", "bone.ivory", tint=(0.88, 0.82, 0.68), keep=0.48, rough_bias=0.04, metallic=0.0, tile_m=0.28),
        "xa_leather_burg": PBRMatSpec("xa_leather_burg", "leather.cuir_bouilli", tint=(0.36, 0.11, 0.12), keep=0.30, rough_bias=0.06, metallic=0.0, tile_m=0.34),

        # --- 1B PCs & Named Party Heroes ---
        "pc_peacock_silk": PBRMatSpec("pc_peacock_silk", "cloth.silk.shot", tint=(0.08, 0.36, 0.42), keep=0.32, rough_bias=-0.02, metallic=0.14, tile_m=0.28),
        "pc_royal_gold": PBRMatSpec("pc_royal_gold", "metal.gold", tint=(0.95, 0.75, 0.26), keep=0.40, rough_bias=-0.14, metallic=0.96, tile_m=0.24),
        "pc_seafoam_broc": PBRMatSpec("pc_seafoam_broc", "cloth.brocade.damask", tint=(0.14, 0.42, 0.40), keep=0.36, rough_bias=0.04, metallic=0.0, tile_m=0.30),
        "pc_persimmon_twill": PBRMatSpec("pc_persimmon_twill", "cloth.weave.twill", tint=(0.78, 0.26, 0.09), keep=0.34, rough_bias=0.06, metallic=0.0, tile_m=0.30),
        "pc_electrum_plate": PBRMatSpec("pc_electrum_plate", "metal.gilt.leaf", tint=(0.92, 0.80, 0.48), keep=0.40, rough_bias=-0.12, metallic=0.94, tile_m=0.26),
        "pc_frontier_twill": PBRMatSpec("pc_frontier_twill", "cloth.weave.twill", tint=(0.68, 0.60, 0.48), keep=0.45, rough_bias=0.08, metallic=0.0, tile_m=0.30),
        "pc_saddle_leather": PBRMatSpec("pc_saddle_leather", "leather.buckskin", tint=(0.38, 0.22, 0.13), keep=0.34, rough_bias=0.08, metallic=0.0, tile_m=0.34),

        # --- 1C Caravaneers ---
        "car_quilted_indigo": PBRMatSpec("car_quilted_indigo", "cloth.quilted.diamond", tint=(0.15, 0.24, 0.38), keep=0.34, rough_bias=0.08, metallic=0.0, tile_m=0.30),
        "car_camel_felt": PBRMatSpec("car_camel_felt", "cloth.felt", tint=(0.64, 0.48, 0.30), keep=0.42, rough_bias=0.10, metallic=0.0, tile_m=0.34),
        "car_oiled_canvas": PBRMatSpec("car_oiled_canvas", "cloth.canvas.oiled", tint=(0.42, 0.34, 0.24), keep=0.38, rough_bias=0.06, metallic=0.0, tile_m=0.34),
        "car_cuir_brown": PBRMatSpec("car_cuir_brown", "leather.cuir_bouilli", tint=(0.34, 0.20, 0.11), keep=0.32, rough_bias=0.06, metallic=0.0, tile_m=0.34),
        "car_buckskin_kilt": PBRMatSpec("car_buckskin_kilt", "leather.buckskin", tint=(0.48, 0.32, 0.18), keep=0.36, rough_bias=0.08, metallic=0.0, tile_m=0.34),
        "car_brass_tally": PBRMatSpec("car_brass_tally", "metal.brass.burnished", tint=(0.88, 0.66, 0.26), keep=0.42, rough_bias=-0.10, metallic=0.94, tile_m=0.24),

        # --- 1D Lizardmen (STRICT TABOO: 0 iron/steel, 0 woven loom cloth, 0 jade!) ---
        "liz_bronze_cast": PBRMatSpec("liz_bronze_cast", "metal.bronze.cast", tint=(0.76, 0.56, 0.26), keep=0.44, rough_bias=-0.08, metallic=0.92, tile_m=0.26),
        "liz_bronze_verdigris": PBRMatSpec("liz_bronze_verdigris", "metal.bronze.verdigris", tint=(0.24, 0.52, 0.44), keep=0.44, rough_bias=0.02, metallic=0.72, tile_m=0.28),
        "liz_urushi_oxblood": PBRMatSpec("liz_urushi_oxblood", "ceramic.glaze", tint=(0.46, 0.08, 0.09), keep=0.26, rough_bias=-0.16, metallic=0.04, tile_m=0.28),
        "liz_rawhide": PBRMatSpec("liz_rawhide", "armor.lamellar.rawhide", tint=(0.42, 0.30, 0.19), keep=0.38, rough_bias=0.08, metallic=0.0, tile_m=0.30),
        "liz_chitin_moss": PBRMatSpec("liz_chitin_moss", "leather.chitin.carapace", tint=(0.20, 0.36, 0.22), keep=0.36, rough_bias=-0.02, metallic=0.0, tile_m=0.28),
        "liz_chitin_millipede": PBRMatSpec("liz_chitin_millipede", "chitin.millipede", tint=(0.34, 0.22, 0.14), keep=0.38, rough_bias=-0.04, metallic=0.0, tile_m=0.28),
        "liz_marsh_reed": PBRMatSpec("liz_marsh_reed", "straw.reed.plaited", tint=(0.56, 0.50, 0.30), keep=0.46, rough_bias=0.10, metallic=0.0, tile_m=0.30),
        "liz_obsidian": PBRMatSpec("liz_obsidian", "stone.obsidian.pancake_flaked", tint=(0.10, 0.11, 0.14), keep=0.36, rough_bias=-0.20, metallic=0.08, tile_m=0.24),
        "liz_nacre_shell": PBRMatSpec("liz_nacre_shell", "shell.nacre", tint=(0.84, 0.80, 0.72), keep=0.48, rough_bias=-0.14, metallic=0.14, tile_m=0.24),
        "liz_bone_horn": PBRMatSpec("liz_bone_horn", "bone.horn", tint=(0.78, 0.72, 0.58), keep=0.46, rough_bias=0.04, metallic=0.0, tile_m=0.28),

        # --- 1E The Order (Historians + Non-Ferrous Order of the Needle) ---
        "ord_hist_blue": PBRMatSpec("ord_hist_blue", "cloth.wool", tint=(0.12, 0.24, 0.50), keep=0.32, rough_bias=0.06, metallic=0.0, tile_m=0.32),
        "ord_saffron_silk": PBRMatSpec("ord_saffron_silk", "cloth.silk", tint=(0.88, 0.58, 0.14), keep=0.34, rough_bias=-0.02, metallic=0.06, tile_m=0.28),
        "ord_prism_broc": PBRMatSpec("ord_prism_broc", "cloth.brocade.damask", tint=(0.16, 0.32, 0.60), keep=0.34, rough_bias=0.04, metallic=0.0, tile_m=0.28),
        "ord_spider_silk": PBRMatSpec("ord_spider_silk", "cloth.silk.spider", tint=(0.14, 0.20, 0.32), keep=0.34, rough_bias=-0.02, metallic=0.12, tile_m=0.28),
        "ord_wax_linen": PBRMatSpec("ord_wax_linen", "cloth.canvas.oiled", tint=(0.78, 0.72, 0.60), keep=0.46, rough_bias=0.06, metallic=0.0, tile_m=0.32),
        "ord_titanium": PBRMatSpec("ord_titanium", "metal.titanium", tint=(0.64, 0.72, 0.84), keep=0.40, rough_bias=-0.12, metallic=0.94, tile_m=0.26),
        "ord_bismuth_opal": PBRMatSpec("ord_bismuth_opal", "inlay.opal", tint=(0.52, 0.42, 0.82), keep=0.40, rough_bias=-0.16, metallic=0.32, tile_m=0.22),
    }
    wk.assert_material_library_hydrated(mats)
    return mats


def _export_outfit_glb(
    outfit_id: str,
    group_id: str,
    body_id: str,
    mb: MultiMatMeshBuilder,
    mats: Dict[str, PBRMatSpec],
    used_mats: Sequence[str],
    taboo_profile: Optional[str],
    all_P_list: Sequence[np.ndarray],
) -> Dict[str, Any]:
    wk.validate_cultural_taboos(outfit_id, taboo_profile, used_mats, mats)
    out_path = OUT_DIR / f"{outfit_id}.glb"
    tris, nbytes, _ = export_pbr_setpieces_glb(
        out_path,
        outfit_id,
        [SceneNodeSpec(name=outfit_id, visual=mb)],
        mats,
        GEN_NAME,
    )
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
        "skin_penetrations_lt_neg2mm": int(n_pen),
        "min_skin_clearance_mm": round(min_clr_m * 1000.0, 2),
    }


ONLY_OUTFITS: Optional[set] = None
EXISTING_MANIFEST: Dict[str, Any] = {}


def _build_parametric_pair(
    base_id: str,
    group_id: str,
    label: str,
    mats: Dict[str, PBRMatSpec],
    block_spec: ppat.TailoredBlockSpec,
    cloth_mat: str,
    sash_mat: Optional[str],
    collar_mat: Optional[str],
    medallion_mat: str,
    scroll_mat: Optional[str] = None,
    satchel_mat: Optional[str] = None,
    pauldron_mat: Optional[str] = None,
    pauldron_lames: int = 3,
    helm_bowl_mat: Optional[str] = None,
    sleeveless: bool = False,
    belted: bool = True,
    star_flute: float = 0.0,
    star_lobes: int = 8,
    collar_height: float = 0.064,
    taboo_profile: Optional[str] = None,
    geodesic_cfg: Optional[Dict[str, Any]] = None,
    save_morph_delta: bool = False,
) -> Dict[str, Any]:
    """Build an M+F parametric PBD + `*rigid` triad + optional snug armor + geodesic decal outfit pair."""
    if ONLY_OUTFITS is not None and base_id not in ONLY_OUTFITS and base_id in EXISTING_MANIFEST:
        return EXISTING_MANIFEST[base_id]
    ctx_m = wk.get_body_context("mpfb_male")
    ctx_f = wk.get_body_context("mpfb_female")

    # F1 + F2: Male parametric PBD drape
    P_cm, N_cm, UV_c, T_c, d_stats = wk.drape_parametric_garment(
        ctx_m, block_spec, belted=belted, sleeveless=sleeveless, uv_scale=2.4, min_gap=0.0068, symmetrize=True
    )
    # F4: Cross-sex hm08 retarget to female
    P_cf, N_cf, r_stats = wk.retarget_garment_cross_sex(P_cm, T_c, "mpfb_male", ctx_f, min_gap=0.0068, sleeveless=sleeveless)

    # F6: Optional 1024px 4x-RGSS geodesic cross-seam decal
    geodesic_meta: Optional[Dict[str, Any]] = None
    if geodesic_cfg is not None:
        mask_png = OUT_DIR / geodesic_cfg["filename"]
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
        "pipeline": "F1+F2+F3+F4" + ("+F5" if (pauldron_mat or helm_bowl_mat) else "") + ("+F6" if geodesic_cfg else "") + "+F7+F8",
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

        # Sculpted waist wrap sash (flush against garment!)
        P_belt_host, N_belt_host = P_cloth, N_cloth
        if sash_mat:
            P_s, N_s, UV_s, T_s = wk.build_wrap_sash_belt(
                P_cloth, ctx.meas.waist_y, band_h=0.066, ease=0.0022, body_ctx=ctx
            )
            mb.add_raw(sash_mat, P_s, N_s, UV_s, T_s.reshape(-1))
            used_mats.append(sash_mat)
            P_parts.append(P_s)
            P_belt_host, N_belt_host = P_s, N_s

        # Tailored standing collar anchored directly onto the garment neckline
        if collar_mat:
            P_col, N_col, UV_col, T_col = wk.build_standing_collar_wrap(
                ctx, height=min(collar_height, 0.052), flare_top=0.005, P_cloth=P_cloth
            )
            mb.add_raw(collar_mat, P_col, N_col, UV_col, T_col.reshape(-1))
            used_mats.append(collar_mat)
            P_parts.append(P_col)

        # F3: Closed 2-manifold `*rigid` 3-vertex triad hardware seated flush on belt surface!
        rigid_specs: List[Tuple[np.ndarray, int]] = []
        anc_front = wk.find_cloth_anchor(P_cloth, ctx.meas.waist_y, target_x=0.0, prefer_front=True)
        p_bfront, n_bfront = wk.belt_surface_anchor(P_belt_host, N_belt_host, ctx.meas.waist_y, angle_deg=0.0)
        med_size = (0.064, 0.054, 0.018) if suffix == "m" else (0.056, 0.046, 0.016)
        # Embed backplate 2mm into outer belt face so sculpted rim & boss sit cleanly proud IN FRONT of the belt!
        med_center = np.array([0.0, ctx.meas.waist_y, float(p_bfront[2]) + 0.007], dtype=np.float32)
        P_med, N_med, UV_med, T_med = wk.build_rigid_medallion(
            med_center,
            size_xyz=med_size,
            star_flute=star_flute,
            star_lobes=star_lobes,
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
                sc_center,
                radius=0.018,
                length=0.132,
                tilt_z_deg=-14.0,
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
                sat_center,
                size_xyz=(0.084, 0.098, 0.034),
                yaw_deg=-42.0,
            )
            P_sat = wk.seat_rigid_hip_prop(P_sat, n_bl, ctx, min_skin_clr=0.0065)
            mb.add_raw(satchel_mat, P_sat, N_sat, UV_sat, T_sat.reshape(-1))
            used_mats.append(satchel_mat)
            P_parts.append(P_sat)
            rigid_specs.append((P_sat, anc_l))

        # Verify `*rigid` 3-vertex triad edge invariance under Heavy+Muscular morph (male & female)
        delta_path = (OUT_DIR / f"{oid}_hm_delta.bin") if (save_morph_delta and suffix == "m") else None
        rigid_err = wk.verify_mhclo_rigid_morph(body_id, P_cloth, rigid_specs, slot="torso", save_delta_path=delta_path)

        # F5: Optional snug 360° solidified pauldrons seated <= 10.5 mm over coat shoulders
        if pauldron_mat:
            gcore.set_body(body_id)
            dummy_paint = {"base": (0.8, 0.8, 0.8), "fabric": "metal.bronze"}
            raw_pauls = pforge.forged_pauldrons(
                f"{oid}_paul", dummy_paint, trim_paint=dummy_paint, lames=pauldron_lames, haute_piece=False, ease=0.0082, dr=0.0075
            )
            snug_list = wk.snug_pauldrons_over_cloth(raw_pauls, P_cloth, N_cloth, ctx, max_float_m=0.0102)
            for P_p, N_p, UV_p, T_p in snug_list:
                mb.add_raw(pauldron_mat, P_p, N_p, UV_p * 1.8, T_p.reshape(-1))
                P_parts.append(P_p)
            used_mats.append(pauldron_mat)

        # Optional spherical forged skull bowl (e.g. Samyu electrum ogive cap)
        if helm_bowl_mat:
            gcore.set_body(body_id)
            dummy_paint = {"base": (0.88, 0.78, 0.48), "fabric": "metal.bronze"}
            bowl = pforge.forged_skull_bowl(f"{oid}_bowl", dummy_paint, f_brow=0.64, f_low=-0.06, high=1.18, ease=0.0175)
            P_h, N_h, UV_h, T_h = wk.part_to_gl_mesh(bowl)
            P_h, _ = wk.enforce_skin_clearance(P_h, T_h, ctx.BP, ctx.VN, min_gap=0.0055, max_dist=0.05)
            N_h = wk.compute_smooth_normals(P_h, T_h)
            mb.add_raw(helm_bowl_mat, P_h, N_h, UV_h * 1.8, T_h.reshape(-1))
            used_mats.append(helm_bowl_mat)
            P_parts.append(P_h)

        meta = _export_outfit_glb(oid, group_id, body_id, mb, mats, used_mats, taboo_profile, P_parts)
        meta["rigid_morph_error_m"] = float(rigid_err)
        meta["spring_cloth"] = wk.build_spring_cloth_spec(oid, block_spec.style_id, ctx.meas.waist_y, d_stats["hem_y"])
        pair_out[suffix] = meta
        print(
            f"  [OK] {oid:<36} | {meta['tris']:5d} tris | pen={meta['skin_penetrations_lt_neg2mm']} "
            f"| cross={d_stats['self_crossings']} | rigid_err={rigid_err:.1e} m | {meta['bytes']/1024.0:5.1f} KB"
        )

    return pair_out


def _build_forged_armor_pair(
    base_id: str,
    group_id: str,
    label: str,
    mats: Dict[str, PBRMatSpec],
    breech_mat: str,
    kilt_mat: str,
    plate_mat: str,
    trim_mat: str,
    pauldron_mat: Optional[str] = None,
    cuirass_style: str = "musculata",
    lames: int = 4,
    helm_mode: str = "galea",  # "galea" | "desert_cap" | "saurian_crown" | "none"
    open_dorsal_tail: bool = False,
    rigid_medallion_mat: Optional[str] = None,
    taboo_profile: Optional[str] = None,
    geodesic_cfg: Optional[Dict[str, Any]] = None,
) -> Dict[str, Any]:
    """Build an M+F 360° solidified inside-out forged armor panoply (0 hip/shoulder clipping)."""
    if ONLY_OUTFITS is not None and base_id not in ONLY_OUTFITS and base_id in EXISTING_MANIFEST:
        return EXISTING_MANIFEST[base_id]
    ctx_m = wk.get_body_context("mpfb_male")

    geodesic_meta: Optional[Dict[str, Any]] = None
    if geodesic_cfg is not None:
        mask_png = OUT_DIR / geodesic_cfg["filename"]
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
        "pipeline": "F5" + ("+F3" if rigid_medallion_mat else "") + ("+F6" if geodesic_cfg else "") + "+F7+F8",
        "saurian_open_dorsal_tail": bool(open_dorsal_tail),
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

        cuir_parts = pforge.forged_cuirass(f"{oid}_cuir", p_plate, trim_paint=p_trim, style=cuirass_style)
        gorg_part = pforge.forged_gorget(f"{oid}_gorg", p_trim, p_plate, cuir_parts)
        paul_parts = pforge.forged_pauldrons(f"{oid}_paul", p_plate, trim_paint=p_trim, lames=lames, haute_piece=False)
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
        elif helm_mode == "saurian_crown":
            # Reptile snout/crest-safe open-face skull brow crown (fits_beast=True, covers_face=False)
            helm_parts = [
                pforge.forged_skull_bowl(f"{oid}_crown", p_trim, f_brow=0.66, f_low=0.38, high=1.12, ease=0.0185)
            ]

        sub_parts = [p for p in pter_parts if p is not None and "_sub" in str(getattr(p, "name", ""))]
        kilt_parts = [p for p in pter_parts if p is not None and "_sub" not in str(getattr(p, "name", ""))]

        mb = MultiMatMeshBuilder(oid, mats)
        used_mats: List[str] = [breech_mat, kilt_mat, plate_mat, trim_mat]
        P_parts: List[np.ndarray] = []

        # Layer 1: Inner breeches (zero hand/thumb vertices)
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

        # Layer 2: Sculpted A-line pteruges/kilt smoothly hugging V_breeches (with optional dorsal tail opening)
        kilt_V_list, kilt_N_list = [V_breeches], [VN_breeches]
        for pt in kilt_parts:
            if getattr(pt, "P", None) is None:
                continue
            P_p, N_p, UV_p, T_p = wk.fit_sculpted_kilt_over_breeches(
                pt, V_breeches, ctx, open_dorsal_tail=open_dorsal_tail
            )
            mb.add_raw(kilt_mat, P_p, N_p, UV_p * 2.0, T_p.reshape(-1))
            P_parts.append(P_p)
            kV, kN = wk.dense_layer_cloud(P_p, T_p, ctx.tree, ctx.VN)
            kilt_V_list.append(kV)
            kilt_N_list.append(kN)

        V_lower = np.vstack(kilt_V_list)
        VN_lower = np.vstack(kilt_N_list)

        # Layer 3A: 360° solidified cuirass, gorget, and helm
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

        # Layer 3B: Pauldrons seated cleanly OUTSIDE cuirass+gorget (0 shoulder clipping, 0 stray lame spikes!)
        for pt in list(paul_parts):
            if pt is None or getattr(pt, "P", None) is None:
                continue
            fab = str((pt.paint or {}).get("fabric", ""))
            if pauldron_mat:
                mkey = pauldron_mat
                used_mats.append(pauldron_mat)
            elif fab == "plate_trim":
                mkey = trim_mat
            else:
                mkey = plate_mat
            P_p, N_p, UV_p, T_p = wk.part_to_gl_mesh(pt)
            P_p, N_p = wk.fit_forged_pauldrons_over_cuirass(P_p, T_p, V_cuir, VN_cuir, ctx)
            mb.add_raw(mkey, P_p, N_p, UV_p * 2.0, T_p.reshape(-1))
            P_parts.append(P_p)

        # Optional `*rigid` 3-vertex triad obsidian/bronze pectoral clasp verified under Heavy+Muscular morph!
        rigid_err = 0.0
        if rigid_medallion_mat and cuir_P_list:
            P_host = np.vstack(cuir_P_list)
            anc_c = wk.find_cloth_anchor(P_host, ctx.meas.bust_y - 0.02, target_x=0.0, prefer_front=True, band_y=0.08)
            P_med, N_med, UV_med, T_med = wk.build_rigid_medallion(
                P_host[anc_c] + np.array([0.0, 0.0, 0.011], dtype=np.float32),
                size_xyz=(0.068, 0.068, 0.018),
                star_flute=0.12,
                star_lobes=8,
            )
            rigid_err = wk.verify_mhclo_rigid_morph(body_id, P_host, [(P_med, anc_c)], slot="torso")
            mb.add_raw(rigid_medallion_mat, P_med, N_med, UV_med, T_med.reshape(-1))
            used_mats.append(rigid_medallion_mat)
            P_parts.append(P_med)

        meta = _export_outfit_glb(oid, group_id, body_id, mb, mats, used_mats, taboo_profile, P_parts)
        meta["rigid_morph_error_m"] = float(rigid_err)
        meta["spring_cloth"] = wk.build_spring_cloth_spec(oid, f"{base_id}_kilt", ctx.meas.waist_y, ctx.meas.knee_y + 0.06, stiffness=0.58, drag=0.30)
        pair_out[suffix] = meta
        print(
            f"  [OK] {oid:<36} | {meta['tris']:5d} tris | pen={meta['skin_penetrations_lt_neg2mm']} "
            f"| rigid_err={rigid_err:.1e} m | {meta['bytes']/1024.0:5.1f} KB"
        )

    return pair_out


def main() -> None:
    global ONLY_OUTFITS, EXISTING_MANIFEST
    t0 = time.perf_counter()
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    if "--only" in sys.argv:
        idx = sys.argv.index("--only")
        ONLY_OUTFITS = set(sys.argv[idx + 1 :])
        mp = OUT_DIR / "wave_1_manifest.json"
        if mp.exists():
            EXISTING_MANIFEST = json.loads(mp.read_text(encoding="utf-8")).get("outfits", {})
    mats = build_wave_1_materials()
    manifest: Dict[str, Any] = {
        "generator": GEN_NAME,
        "wave": "Wave 1 (1A Xanadu, 1B PCs & Heroes, 1C Caravaneers, 1D Lizardmen, 1E The Order)",
        "outfits": {},
    }

    print("=== Building Wave 1 Production 1K PBR Outfit Suite (12 Outfits x M/F = 24 GLBs) ===")

    # -------------------------------------------------------------------------
    # GROUP 1A: XANADU SPHERE
    # -------------------------------------------------------------------------
    print("\n--- [1A] Xanadu Sphere ---")
    manifest["outfits"]["xa_vizier_chancery_kaftan"] = _build_parametric_pair(
        base_id="xa_vizier_chancery_kaftan",
        group_id="1A_xanadu",
        label="Xanadu Chancery Vizier Kaftan",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="xa_vizier_kaftan", chest_ease=0.11, waist_ease=0.09, hip_ease=0.22, hem_flare=0.16, hem_drop_ratio=0.56, sleeve_span_ratio=0.45),
        cloth_mat="xa_velvet_noir",
        sash_mat="xa_gold_sash",
        collar_mat="xa_oxblood_broc",
        medallion_mat="xa_brass_gilt",
        scroll_mat="xa_ivory_scroll",
        star_flute=0.10,
        star_lobes=8,
        collar_height=0.070,
        save_morph_delta=True,
    )

    manifest["outfits"]["xa_palace_chahar_aina"] = _build_forged_armor_pair(
        base_id="xa_palace_chahar_aina",
        group_id="1A_xanadu",
        label="Xanadu Palace Chahar-Aina Panoply",
        mats=mats,
        breech_mat="xa_peacock_broc",
        kilt_mat="xa_leather_burg",
        plate_mat="xa_steel_mirror",
        trim_mat="xa_brass_gilt",
        cuirass_style="musculata",
        lames=4,
        helm_mode="galea",
    )

    manifest["outfits"]["xa_longsong_monk_chuba"] = _build_parametric_pair(
        base_id="xa_longsong_monk_chuba",
        group_id="1A_xanadu",
        label="Longsong Monastic Chuba",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="xa_longsong_chuba", chest_ease=0.13, waist_ease=0.12, hip_ease=0.24, hem_flare=0.18, hem_drop_ratio=0.62, sleeve_span_ratio=0.44),
        cloth_mat="xa_saffron_wool",
        sash_mat="xa_indigo_sash",
        collar_mat="xa_indigo_sash",
        medallion_mat="xa_copper_mantra",
        scroll_mat="xa_copper_mantra",
        collar_height=0.056,
        geodesic_cfg={
            "filename": "xa_longsong_geodesic_decal.png",
            "decals": [
                {"anchor": (0.295, 1.368, 0.022), "radius": 0.130, "motif": "sun_spiral"},
                {"anchor": (-0.295, 1.368, 0.022), "radius": 0.130, "motif": "sun_spiral"},
            ],
            "col_primary": (28.0, 58.0, 128.0),
            "col_accent": (232.0, 178.0, 54.0),
        },
    )

    # -------------------------------------------------------------------------
    # GROUP 1B: PLAYER CHARACTERS (PCs) & NAMED PARTY HEROES
    # -------------------------------------------------------------------------
    print("\n--- [1B] Player Characters (PCs) & Named Party Heroes ---")
    manifest["outfits"]["pc_sultan_court_panoply"] = _build_parametric_pair(
        base_id="pc_sultan_court_panoply",
        group_id="1B_pcs_heroes",
        label="Sultan & Royal Noble Court Panoply",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="pc_sultan_coat", chest_ease=0.12, waist_ease=0.11, hip_ease=0.22, hem_flare=0.17, hem_drop_ratio=0.58, sleeve_span_ratio=0.44),
        cloth_mat="pc_peacock_silk",
        sash_mat="xa_gold_sash",
        collar_mat="pc_peacock_silk",
        medallion_mat="pc_royal_gold",
        pauldron_mat="pc_royal_gold",
        pauldron_lames=3,
        star_flute=0.12,
        star_lobes=8,
        collar_height=0.072,
    )

    manifest["outfits"]["pc_samyu_golden_tears"] = _build_parametric_pair(
        base_id="pc_samyu_golden_tears",
        group_id="1B_pcs_heroes",
        label="Samyu (Golden Tears Recruitable Hero)",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="pc_samyu_surcoat", chest_ease=0.11, waist_ease=0.09, hip_ease=0.20, hem_flare=0.14, hem_drop_ratio=0.48, sleeve_span_ratio=0.40),
        cloth_mat="pc_seafoam_broc",
        sash_mat="pc_persimmon_twill",
        collar_mat="pc_persimmon_twill",
        medallion_mat="pc_electrum_plate",
        scroll_mat="pc_electrum_plate",
        pauldron_mat="pc_electrum_plate",
        pauldron_lames=3,
        helm_bowl_mat="pc_electrum_plate",
        collar_height=0.056,
    )

    manifest["outfits"]["pc_frontier_wanderer_coat"] = _build_parametric_pair(
        base_id="pc_frontier_wanderer_coat",
        group_id="1B_pcs_heroes",
        label="Frontier Wanderer PC Tunic (Geodesic Shoulders)",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="pc_frontier_tunic", chest_ease=0.10, waist_ease=0.09, hip_ease=0.18, hem_flare=0.12, hem_drop_ratio=0.46, sleeve_span_ratio=0.38),
        cloth_mat="pc_frontier_twill",
        sash_mat="pc_saddle_leather",
        collar_mat=None,
        medallion_mat="xa_brass_gilt",
        satchel_mat="pc_saddle_leather",
        sleeveless=True,
        geodesic_cfg={
            "filename": "pc_frontier_geodesic_decal.png",
            "decals": [
                {"anchor": (0.295, 1.368, 0.022), "radius": 0.135, "motif": "sun_spiral"},
                {"anchor": (-0.295, 1.368, 0.022), "radius": 0.135, "motif": "war_bands"},
            ],
            "col_primary": (26.0, 86.0, 168.0),
            "col_accent": (236.0, 184.0, 62.0),
        },
    )

    # -------------------------------------------------------------------------
    # GROUP 1C: CARAVANEERS
    # -------------------------------------------------------------------------
    print("\n--- [1C] Caravaneers (Northern, Catch & Silk Corridors) ---")
    manifest["outfits"]["caravan_master_chapan"] = _build_parametric_pair(
        base_id="caravan_master_chapan",
        group_id="1C_caravaneers",
        label="Karavan-Bashi Quilted Chapan & Waybill Kit",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="caravan_chapan", chest_ease=0.13, waist_ease=0.12, hip_ease=0.22, hem_flare=0.16, hem_drop_ratio=0.58, sleeve_span_ratio=0.45),
        cloth_mat="car_quilted_indigo",
        sash_mat="car_cuir_brown",
        collar_mat="car_camel_felt",
        medallion_mat="car_brass_tally",
        scroll_mat="car_brass_tally",
        satchel_mat="car_cuir_brown",
        collar_height=0.062,
    )

    manifest["outfits"]["caravan_guard_brigandine"] = _build_forged_armor_pair(
        base_id="caravan_guard_brigandine",
        group_id="1C_caravaneers",
        label="Two-Horns Caravaneer Escort Brigandine",
        mats=mats,
        breech_mat="car_oiled_canvas",
        kilt_mat="car_buckskin_kilt",
        plate_mat="car_cuir_brown",
        trim_mat="car_brass_tally",
        cuirass_style="musculata",
        lames=3,
        helm_mode="desert_cap",
    )

    # -------------------------------------------------------------------------
    # GROUP 1D: LIZARDMEN (STRICT TABOO: 0 iron/steel, 0 woven cloth, 0 jade!)
    # -------------------------------------------------------------------------
    print("\n--- [1D] Lizardmen (Great Rift Six-Caste — 0 Iron/Steel, 0 Woven Cloth, 0 Jade) ---")
    manifest["outfits"]["lizardman_bronze_champion"] = _build_forged_armor_pair(
        base_id="lizardman_bronze_champion",
        group_id="1D_lizardmen",
        label="Lizardman Shang Bronze & Urushi Champion",
        mats=mats,
        breech_mat="liz_rawhide",
        kilt_mat="liz_urushi_oxblood",
        plate_mat="liz_bronze_verdigris",
        trim_mat="liz_bronze_cast",
        pauldron_mat="liz_chitin_moss",
        cuirass_style="musculata",
        lames=3,
        helm_mode="none",
        open_dorsal_tail=True,
        rigid_medallion_mat="liz_obsidian",
        taboo_profile="lizardmen",
        geodesic_cfg={
            "filename": "lizardman_bronze_geodesic_decal.png",
            "decals": [
                {"anchor": (0.295, 1.368, 0.022), "radius": 0.135, "motif": "war_bands"},
                {"anchor": (-0.295, 1.368, 0.022), "radius": 0.135, "motif": "war_bands"},
            ],
            "col_primary": (64.0, 146.0, 122.0),
            "col_accent": (214.0, 134.0, 38.0),
        },
    )

    manifest["outfits"]["lizardman_chitin_skirmisher"] = _build_forged_armor_pair(
        base_id="lizardman_chitin_skirmisher",
        group_id="1D_lizardmen",
        label="Lizardman Hexapod Chitin & Marsh-Reed Skirmisher",
        mats=mats,
        breech_mat="liz_rawhide",
        kilt_mat="liz_marsh_reed",
        plate_mat="liz_chitin_moss",
        trim_mat="liz_nacre_shell",
        pauldron_mat="liz_chitin_millipede",
        cuirass_style="musculata",
        lames=3,
        helm_mode="none",
        open_dorsal_tail=True,
        rigid_medallion_mat="liz_obsidian",
        taboo_profile="lizardmen",
    )

    # -------------------------------------------------------------------------
    # GROUP 1E: THE ORDER (HISTORIANS & NON-FERROUS ORDER OF THE NEEDLE)
    # -------------------------------------------------------------------------
    print("\n--- [1E] The Order (Historians & Visionary Order of the Needle) ---")
    manifest["outfits"]["order_historian_habit"] = _build_parametric_pair(
        base_id="order_historian_habit",
        group_id="1E_the_order",
        label="Order of Historians Prismatic Archivist Habit",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="order_hist_habit", chest_ease=0.12, waist_ease=0.11, hip_ease=0.23, hem_flare=0.18, hem_drop_ratio=0.64, sleeve_span_ratio=0.45),
        cloth_mat="ord_hist_blue",
        sash_mat="ord_prism_broc",
        collar_mat="ord_saffron_silk",
        medallion_mat="xa_brass_gilt",
        scroll_mat="xa_ivory_scroll",
        satchel_mat="pc_saddle_leather",
        star_flute=0.10,
        star_lobes=8,
        collar_height=0.064,
        geodesic_cfg={
            "filename": "order_historian_geodesic_decal.png",
            "decals": [
                {"anchor": (0.295, 1.368, 0.022), "radius": 0.130, "motif": "sun_spiral"},
                {"anchor": (-0.295, 1.368, 0.022), "radius": 0.130, "motif": "sun_spiral"},
            ],
            "col_primary": (34.0, 74.0, 162.0),
            "col_accent": (236.0, 174.0, 48.0),
        },
    )

    manifest["outfits"]["order_needle_seer_habit"] = _build_parametric_pair(
        base_id="order_needle_seer_habit",
        group_id="1E_the_order",
        label="Order of the Needle Seer Habit (0% Ferrous Law)",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="order_needle_habit", chest_ease=0.12, waist_ease=0.11, hip_ease=0.22, hem_flare=0.17, hem_drop_ratio=0.58, sleeve_span_ratio=0.44),
        cloth_mat="ord_spider_silk",
        sash_mat="ord_wax_linen",
        collar_mat="ord_wax_linen",
        medallion_mat="ord_bismuth_opal",
        scroll_mat="pc_royal_gold",
        pauldron_mat="ord_titanium",
        pauldron_lames=3,
        collar_height=0.066,
        taboo_profile="order_of_the_needle",
    )

    # Export male + female Heavy+Muscular body morph delta for interactive showcase morph slider!
    ctx_m = wk.get_body_context("mpfb_male")
    gcore.set_body("mpfb_male")
    kit_m = json.loads((wk.CHAR_DIR / "data" / "mpfb_male" / "kit.json").read_text(encoding="utf-8"))
    morph_defs = {m["id"]: m for m in kit_m["morph"]["morphs"]}
    w_hm = np.zeros(gcore.BASE_MORPH_D.shape[0], dtype=np.float32)
    for mid in ("weight", "muscle"):
        if mid in morph_defs and morph_defs[mid].get("pos") is not None:
            w_hm[int(morph_defs[mid]["pos"])] = 1.0
    body_delta_hm = np.tensordot(w_hm, gcore.BASE_MORPH_D, axes=([0], [0])).astype(np.float32)[gcore.BASE_VIDX]
    (OUT_DIR / "body_m_hm_delta.bin").write_bytes(body_delta_hm.astype(np.float16).tobytes())

    manifest["elapsed_sec"] = round(time.perf_counter() - t0, 2)
    (OUT_DIR / "wave_1_manifest.json").write_text(
        json.dumps(manifest, indent=2) + "\n", encoding="utf-8", newline="\n"
    )
    print(f"\n[DONE] Built 24 Wave 1 1K PBR outfit GLBs + 4 geodesic decals in {manifest['elapsed_sec']}s -> {OUT_DIR.relative_to(REPO_ROOT).as_posix()}")


if __name__ == "__main__":
    main()
