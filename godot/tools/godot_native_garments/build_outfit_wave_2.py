#!/usr/bin/env python3
"""
godot/tools/godot_native_garments/build_outfit_wave_2.py

Wave 2 Production Outfit Quality Pass Builder (F1-F8 Upgrade Stack + Fellgangs Diversity Expansion).
Builds 16 culturally authentic Wave 2 outfits in Male + Female pairs (32 verified 1K PBR `.glb`s),
plus 4 vector-sharp 1024x1024 4x-RGSS cross-UV-seam geodesic decals, Heavy+Muscular morph
verification binaries, KCharSpringCloth specs, and `wave_2_manifest.json`
into `godot/data/characters/outfit_wave_2/`:

  2A — Dalabites (Photosynthetic Mound-Builders, Red=Holy, White/Gold Priests):
       1. `dlb_solar_eye_high_priest_{m,f}`    (F1+F2+F3+F4+F7+F8 + live morph binary)
       2. `dlb_mound_copper_warden_{m,f}`      (F3+F5+F6+F7+F8 — open deltoids + geodesic Cahokian markings)
  2B — Fellgangs (4-Archetype Diversity Expansion!) & Tungangs (Union Railway Lodges):
       3. `fg_blakhed_gorge_matriarch_{m,f}`   (F1+F2+F3+F4+F7+F8 — sweeping falu-red arisaid + copper brooch)
       4. `fg_high_fell_greatplaid_drover_{m,f}` (F1+F2+F3+F4+F7+F8 — highland twill doublet + horn flask)
       5. `fg_wildcat_sloth_skirmisher_{m,f}`  (F1+F2+F3+F4+F6+F7+F8 — sleeveless rawhide + 1024px woad boast-warpaint)
       6. `fg_west_rift_cable_forgemaster_{m,f}` (F3+F5+F7+F8 — riveted bog-iron smithing panoply)
       7. `tng_line_fixer_coverall_{m,f}`      (F1+F2+F3+F4+F7+F8 — 0.94x union Fixer coverall + Lamp-Code housing)
       8. `tng_strike_champion_railplate_{m,f}` (F3+F5+F7+F8 — 0.94x welded rail-steel Strike-Champion)
  2C — Kimr (Labyrinth Canyon — STRICT 0.00 METALNESS, 0 GLASS, 0 SCRIPT!):
       9. `km_labyrinth_carapace_warden_{m,f}` (F3+F5+F6+F7+F8 — 0.00 metal chitin/horn/ivory + geodesic ochre)
      10. `km_melyn_kiva_parka_{m,f}`          (F1+F2+F3+F4+F7+F8 — 0.00 metal buckskin + caribou fur + ivory toggle)
  2D — Iziz & Vassals (Pylon, Talia, Yonni):
      11. `iz_pylon_arcology_officer_{m,f}`    (F1+F2+F3+F4+F5+F7+F8 — Ancient-white & Iziz-orange officer)
      12. `iz_legion_mech_panoply_{m,f}`       (F3+F5+F7+F8 — 360° solidified Imperial brushed-steel & brass legionary)
  2E — Dasri (Jabal Sheikhdom, Confederacy & Silkhead):
      13. `ds_jabal_bisht_sheikh_{m,f}`        (F1+F2+F3+F4+F7+F8 — ivory/indigo dishdasha + gold sash + paktong amulet)
      14. `ds_chevron_copper_lancer_{m,f}`     (F3+F5+F7+F8 — Jabal copper-lamellar desert cavalry panoply)
  2F — Yuni & Qiblai (Sahel-and-Gaudí Court & White-Blade Military):
      15. `yn_sahel_gaudi_boubou_{m,f}`        (F1+F2+F3+F4+F6+F7+F8 — Sahelian indigo bazin + ochre silk + geodesic)
      16. `yn_white_blade_ranger_{m,f}`        (F3+F5+F7+F8 — gleaming White Ancient Vault-Alloy Ranger panoply)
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
OUT_DIR = REPO_ROOT / "godot" / "data" / "characters" / "outfit_wave_2"
GEN_NAME = "build_outfit_wave_2.py"

ONLY_OUTFITS: Optional[set] = None
EXISTING_MANIFEST: Dict[str, Any] = {}


def build_wave_2_materials() -> Dict[str, PBRMatSpec]:
    """100% hydrated (>2048 B) 1K PBR material library covering all 6 Wave 2 groups with rich contrast."""
    mats = {
        # --- 2A Dalabites ---
        "dlb_holy_white": PBRMatSpec("dlb_holy_white", "cloth.wool", tint=(0.90, 0.88, 0.82), keep=0.45, rough_bias=0.06, metallic=0.0, tile_m=0.30),
        "dlb_holy_red": PBRMatSpec("dlb_holy_red", "cloth.brocade.damask", tint=(0.68, 0.12, 0.11), keep=0.32, rough_bias=0.04, metallic=0.0, tile_m=0.28),
        "dlb_solar_gold": PBRMatSpec("dlb_solar_gold", "metal.gold", tint=(0.95, 0.75, 0.24), keep=0.40, rough_bias=-0.14, metallic=0.96, tile_m=0.24),
        "dlb_god_teal": PBRMatSpec("dlb_god_teal", "inlay.opal", tint=(0.14, 0.74, 0.68), keep=0.36, rough_bias=-0.18, metallic=0.24, tile_m=0.22),
        "dlb_copper_rep": PBRMatSpec("dlb_copper_rep", "metal.copper.mantra", tint=(0.82, 0.40, 0.20), keep=0.40, rough_bias=-0.10, metallic=0.92, tile_m=0.26),
        "dlb_bronze_plate": PBRMatSpec("dlb_bronze_plate", "metal.bronze.cast", tint=(0.76, 0.56, 0.26), keep=0.42, rough_bias=-0.08, metallic=0.92, tile_m=0.26),
        "dlb_cotton_cream": PBRMatSpec("dlb_cotton_cream", "cloth.cotton.coarse", tint=(0.82, 0.76, 0.64), keep=0.46, rough_bias=0.08, metallic=0.0, tile_m=0.32),

        # --- 2B Fellgangs (Diverse) & Tungangs ---
        "fg_falu_red": PBRMatSpec("fg_falu_red", "cloth.wool.fulled", tint=(0.56, 0.14, 0.12), keep=0.32, rough_bias=0.08, metallic=0.0, tile_m=0.32),
        "fg_slate_wool": PBRMatSpec("fg_slate_wool", "cloth.wool", tint=(0.20, 0.22, 0.26), keep=0.30, rough_bias=0.10, metallic=0.0, tile_m=0.32),
        "fg_sheepskin_felt": PBRMatSpec("fg_sheepskin_felt", "cloth.felt", tint=(0.76, 0.68, 0.56), keep=0.46, rough_bias=0.10, metallic=0.0, tile_m=0.30),
        "fg_plaid_moss": PBRMatSpec("fg_plaid_moss", "cloth.weave.twill", tint=(0.20, 0.34, 0.22), keep=0.34, rough_bias=0.06, metallic=0.0, tile_m=0.28),
        "fg_bog_leather": PBRMatSpec("fg_bog_leather", "leather.cuir_bouilli", tint=(0.28, 0.18, 0.11), keep=0.32, rough_bias=0.06, metallic=0.0, tile_m=0.34),
        "fg_wildcat_hide": PBRMatSpec("fg_wildcat_hide", "leather.buckskin", tint=(0.48, 0.34, 0.22), keep=0.36, rough_bias=0.08, metallic=0.0, tile_m=0.34),
        "fg_sloth_fur": PBRMatSpec("fg_sloth_fur", "fur.yak", tint=(0.30, 0.24, 0.19), keep=0.38, rough_bias=0.12, metallic=0.0, tile_m=0.30),
        "fg_horn_tally": PBRMatSpec("fg_horn_tally", "bone.horn", tint=(0.80, 0.74, 0.60), keep=0.46, rough_bias=0.04, metallic=0.0, tile_m=0.28),
        "fg_copper_brooch": PBRMatSpec("fg_copper_brooch", "metal.copper.mantra", tint=(0.84, 0.46, 0.24), keep=0.40, rough_bias=-0.10, metallic=0.92, tile_m=0.24),
        "fg_bog_iron": PBRMatSpec("fg_bog_iron", "metal.steel.hammered", tint=(0.40, 0.42, 0.45), keep=0.36, rough_bias=-0.04, metallic=0.90, tile_m=0.28),
        "fg_oiled_canvas": PBRMatSpec("fg_oiled_canvas", "cloth.canvas.oiled", tint=(0.36, 0.32, 0.26), keep=0.36, rough_bias=0.06, metallic=0.0, tile_m=0.34),
        "tng_fixer_canvas": PBRMatSpec("tng_fixer_canvas", "cloth.canvas.oiled", tint=(0.46, 0.43, 0.33), keep=0.38, rough_bias=0.06, metallic=0.0, tile_m=0.32),
        "tng_dark_canvas": PBRMatSpec("tng_dark_canvas", "cloth.canvas", tint=(0.22, 0.21, 0.19), keep=0.30, rough_bias=0.08, metallic=0.0, tile_m=0.32),
        "tng_highvis_amber": PBRMatSpec("tng_highvis_amber", "ceramic.glaze", tint=(0.94, 0.56, 0.12), keep=0.28, rough_bias=-0.22, metallic=0.04, tile_m=0.24),
        "tng_lamp_green": PBRMatSpec("tng_lamp_green", "ceramic.glaze", tint=(0.18, 0.78, 0.42), keep=0.26, rough_bias=-0.24, metallic=0.08, tile_m=0.22),
        "tng_fungus_leather": PBRMatSpec("tng_fungus_leather", "leather.buckskin", tint=(0.64, 0.52, 0.36), keep=0.42, rough_bias=0.06, metallic=0.0, tile_m=0.34),
        "tng_rail_steel": PBRMatSpec("tng_rail_steel", "metal.steel.brushed", tint=(0.56, 0.59, 0.64), keep=0.38, rough_bias=-0.12, metallic=0.94, tile_m=0.28),
        "tng_brass_gauge": PBRMatSpec("tng_brass_gauge", "metal.brass.burnished", tint=(0.90, 0.68, 0.26), keep=0.40, rough_bias=-0.12, metallic=0.94, tile_m=0.24),

        # --- 2C Kimr (STRICT 0.00 METALNESS, 0 GLASS, 0 SCRIPT!) ---
        "km_chitin_carapace": PBRMatSpec("km_chitin_carapace", "leather.chitin.carapace", tint=(0.42, 0.34, 0.24), keep=0.36, rough_bias=0.04, metallic=0.0, tile_m=0.28),
        "km_millipede_lame": PBRMatSpec("km_millipede_lame", "chitin.millipede", tint=(0.32, 0.22, 0.15), keep=0.36, rough_bias=0.04, metallic=0.0, tile_m=0.28),
        "km_rawhide_breech": PBRMatSpec("km_rawhide_breech", "armor.lamellar.rawhide", tint=(0.44, 0.32, 0.20), keep=0.38, rough_bias=0.08, metallic=0.0, tile_m=0.30),
        "km_reed_kilt": PBRMatSpec("km_reed_kilt", "straw.reed.plaited", tint=(0.58, 0.48, 0.32), keep=0.44, rough_bias=0.10, metallic=0.0, tile_m=0.30),
        "km_horn_gorget": PBRMatSpec("km_horn_gorget", "bone.horn", tint=(0.78, 0.70, 0.56), keep=0.46, rough_bias=0.04, metallic=0.0, tile_m=0.28),
        "km_ivory_toggle": PBRMatSpec("km_ivory_toggle", "bone.ivory", tint=(0.88, 0.82, 0.68), keep=0.48, rough_bias=0.04, metallic=0.0, tile_m=0.26),
        "km_antler_tube": PBRMatSpec("km_antler_tube", "bone.antler", tint=(0.72, 0.64, 0.50), keep=0.46, rough_bias=0.06, metallic=0.0, tile_m=0.28),
        "km_buckskin_parka": PBRMatSpec("km_buckskin_parka", "leather.buckskin", tint=(0.54, 0.38, 0.24), keep=0.38, rough_bias=0.08, metallic=0.0, tile_m=0.34),
        "km_caribou_fur": PBRMatSpec("km_caribou_fur", "fur.caribou", tint=(0.48, 0.42, 0.34), keep=0.44, rough_bias=0.12, metallic=0.0, tile_m=0.30),
        "km_madder_wool": PBRMatSpec("km_madder_wool", "cloth.wool", tint=(0.58, 0.16, 0.14), keep=0.34, rough_bias=0.08, metallic=0.0, tile_m=0.30),

        # --- 2D Iziz & Vassals (Pylon / Legion) ---
        "iz_pylon_white": PBRMatSpec("iz_pylon_white", "cloth.weave.twill", tint=(0.90, 0.89, 0.85), keep=0.45, rough_bias=0.05, metallic=0.0, tile_m=0.30),
        "iz_imperial_orange": PBRMatSpec("iz_imperial_orange", "cloth.brocade.damask", tint=(0.84, 0.36, 0.10), keep=0.32, rough_bias=0.04, metallic=0.0, tile_m=0.28),
        "iz_ancient_white": PBRMatSpec("iz_ancient_white", "metal.ancient.white", tint=(0.88, 0.90, 0.93), keep=0.40, rough_bias=-0.12, metallic=0.86, tile_m=0.28),
        "iz_legion_steel": PBRMatSpec("iz_legion_steel", "metal.steel.brushed", tint=(0.74, 0.77, 0.82), keep=0.38, rough_bias=-0.14, metallic=0.95, tile_m=0.28),
        "iz_legion_leather": PBRMatSpec("iz_legion_leather", "leather.cuir_bouilli", tint=(0.34, 0.16, 0.10), keep=0.32, rough_bias=0.06, metallic=0.0, tile_m=0.34),

        # --- 2E Dasri (Jabal Sheikhdom & Juss-Chevron) ---
        "ds_dishdasha_ivory": PBRMatSpec("ds_dishdasha_ivory", "cloth.silk.slub", tint=(0.86, 0.81, 0.70), keep=0.46, rough_bias=0.04, metallic=0.0, tile_m=0.30),
        "ds_gold_hizam": PBRMatSpec("ds_gold_hizam", "cloth.silk.golden_cable", tint=(0.88, 0.66, 0.22), keep=0.36, rough_bias=-0.04, metallic=0.26, tile_m=0.24),
        "ds_paktong_amulet": PBRMatSpec("ds_paktong_amulet", "metal.paktong.brushed", tint=(0.82, 0.85, 0.88), keep=0.40, rough_bias=-0.12, metallic=0.94, tile_m=0.24),
        "ds_sand_cotton": PBRMatSpec("ds_sand_cotton", "cloth.cotton.coarse", tint=(0.76, 0.66, 0.50), keep=0.44, rough_bias=0.08, metallic=0.0, tile_m=0.32),
        "ds_chevron_leather": PBRMatSpec("ds_chevron_leather", "leather.buckskin", tint=(0.46, 0.28, 0.16), keep=0.36, rough_bias=0.06, metallic=0.0, tile_m=0.34),

        # --- 2F Yuni & Qiblai ---
        "yn_sahel_indigo": PBRMatSpec("yn_sahel_indigo", "cloth.bazin.damask", tint=(0.11, 0.18, 0.42), keep=0.30, rough_bias=0.04, metallic=0.0, tile_m=0.28),
        "yn_yuni_yellow": PBRMatSpec("yn_yuni_yellow", "cloth.silk", tint=(0.92, 0.66, 0.14), keep=0.32, rough_bias=-0.02, metallic=0.08, tile_m=0.28),
        "yn_eucalyptus_kilt": PBRMatSpec("yn_eucalyptus_kilt", "leather.cuir_bouilli", tint=(0.24, 0.34, 0.24), keep=0.34, rough_bias=0.06, metallic=0.0, tile_m=0.34),
        "yn_stalker_opal": PBRMatSpec("yn_stalker_opal", "inlay.opal", tint=(0.14, 0.78, 0.88), keep=0.36, rough_bias=-0.18, metallic=0.28, tile_m=0.22),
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
    scale_tag: float = 1.0,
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
    sleeveless: bool = False,
    belted: bool = True,
    star_flute: float = 0.0,
    star_lobes: int = 8,
    collar_height: float = 0.062,
    taboo_profile: Optional[str] = None,
    geodesic_cfg: Optional[Dict[str, Any]] = None,
    save_morph_delta: bool = False,
    scale_tag: float = 1.0,
) -> Dict[str, Any]:
    if ONLY_OUTFITS is not None and base_id not in ONLY_OUTFITS:
        return EXISTING_MANIFEST.get(base_id)
    ctx_m = wk.get_body_context("mpfb_male")
    ctx_f = wk.get_body_context("mpfb_female")

    P_cm, N_cm, UV_c, T_c, d_stats = wk.drape_parametric_garment(
        ctx_m, block_spec, belted=belted, sleeveless=sleeveless, uv_scale=2.4, min_gap=0.0068, symmetrize=True
    )
    P_cf, N_cf, r_stats = wk.retarget_garment_cross_sex(P_cm, T_c, "mpfb_male", ctx_f, min_gap=0.0068, sleeveless=sleeveless)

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
        p_bfront, n_bfront = wk.belt_surface_anchor(P_belt_host, N_belt_host, ctx.meas.waist_y, angle_deg=0.0)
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

        delta_path = (OUT_DIR / f"{oid}_hm_delta.bin") if (save_morph_delta and suffix == "m") else None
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

        meta = _export_outfit_glb(oid, group_id, body_id, mb, mats, used_mats, taboo_profile, P_parts, scale_tag=scale_tag)
        meta["rigid_morph_error_m"] = float(rigid_err)
        meta["spring_cloth"] = wk.build_spring_cloth_spec(oid, block_spec.style_id, ctx.meas.waist_y, d_stats["hem_y"])
        pair_out[suffix] = meta
        print(
            f"  [OK] {oid:<38} | {meta['tris']:5d} tris | pen={meta['skin_penetrations_lt_neg2mm']} "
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
    include_pauldrons: bool = True,
    lames: int = 4,
    helm_mode: str = "galea",  # "galea" | "desert_cap" | "brow_crown" | "none"
    rigid_medallion_mat: Optional[str] = None,
    star_flute: float = 0.12,
    star_lobes: int = 8,
    taboo_profile: Optional[str] = None,
    geodesic_cfg: Optional[Dict[str, Any]] = None,
    scale_tag: float = 1.0,
) -> Dict[str, Any]:
    if ONLY_OUTFITS is not None and base_id not in ONLY_OUTFITS:
        return EXISTING_MANIFEST.get(base_id)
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

        rigid_err = 0.0
        if rigid_medallion_mat and cuir_P_list:
            P_host = np.vstack(cuir_P_list)
            anc_c = wk.find_cloth_anchor(P_host, ctx.meas.bust_y - 0.02, target_x=0.0, prefer_front=True, band_y=0.08)
            P_med, N_med, UV_med, T_med = wk.build_rigid_medallion(
                P_host[anc_c] + np.array([0.0, 0.0, 0.011], dtype=np.float32),
                size_xyz=(0.068, 0.068, 0.018),
                star_flute=star_flute,
                star_lobes=star_lobes,
            )
            rigid_err = wk.verify_mhclo_rigid_morph(body_id, P_host, [(P_med, anc_c)], slot="torso")
            mb.add_raw(rigid_medallion_mat, P_med, N_med, UV_med, T_med.reshape(-1))
            used_mats.append(rigid_medallion_mat)
            P_parts.append(P_med)

        meta = _export_outfit_glb(oid, group_id, body_id, mb, mats, used_mats, taboo_profile, P_parts, scale_tag=scale_tag)
        meta["rigid_morph_error_m"] = float(rigid_err)
        meta["spring_cloth"] = wk.build_spring_cloth_spec(oid, f"{base_id}_kilt", ctx.meas.waist_y, ctx.meas.knee_y + 0.06, stiffness=0.58, drag=0.30)
        pair_out[suffix] = meta
        print(
            f"  [OK] {oid:<38} | {meta['tris']:5d} tris | pen={meta['skin_penetrations_lt_neg2mm']} "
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
        mp = OUT_DIR / "wave_2_manifest.json"
        if mp.exists():
            EXISTING_MANIFEST = json.loads(mp.read_text(encoding="utf-8")).get("outfits", {})
    mats = build_wave_2_materials()
    manifest: Dict[str, Any] = {
        "generator": GEN_NAME,
        "wave": "Wave 2 (2A Dalab, 2B Fellgangs Diversity + Tungangs, 2C Kimr, 2D Iziz, 2E Dasri, 2F Yuni)",
        "outfits": {},
    }

    print("=== Building Wave 2 Production 1K PBR Outfit Suite (16 Outfits x M/F = 32 GLBs) ===")

    # -------------------------------------------------------------------------
    # GROUP 2A: DALABITES
    # -------------------------------------------------------------------------
    print("\n--- [2A] Dalabites (Red=Holy, White/Gold Priests & Photosynthetic Mound Guards) ---")
    manifest["outfits"]["dlb_solar_eye_high_priest"] = _build_parametric_pair(
        base_id="dlb_solar_eye_high_priest",
        group_id="2A_dalab",
        label="Dalab Solar-Eye High Priest Robe",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="dlb_priest_robe", chest_ease=0.12, waist_ease=0.11, hip_ease=0.23, hem_flare=0.18, hem_drop_ratio=0.62, sleeve_span_ratio=0.45),
        cloth_mat="dlb_holy_white",
        sash_mat="dlb_holy_red",
        collar_mat="dlb_holy_red",
        medallion_mat="dlb_solar_gold",
        scroll_mat="dlb_god_teal",
        star_flute=0.14,
        star_lobes=12,
        collar_height=0.068,
        save_morph_delta=True,
    )

    manifest["outfits"]["dlb_mound_copper_warden"] = _build_forged_armor_pair(
        base_id="dlb_mound_copper_warden",
        group_id="2A_dalab",
        label="Dalab Cahokian Copper Mound Warden",
        mats=mats,
        breech_mat="dlb_cotton_cream",
        kilt_mat="dlb_holy_red",
        plate_mat="dlb_copper_rep",
        trim_mat="dlb_solar_gold",
        include_pauldrons=False,  # Photosynthetic open-shoulder sun-basking law!
        helm_mode="brow_crown",
        rigid_medallion_mat="dlb_solar_gold",
        star_flute=0.15,
        star_lobes=12,
        geodesic_cfg={
            "filename": "dlb_mound_geodesic_decal.png",
            "decals": [
                {"anchor": (0.295, 1.368, 0.022), "radius": 0.135, "motif": "sun_spiral"},
                {"anchor": (-0.295, 1.368, 0.022), "radius": 0.135, "motif": "sun_spiral"},
            ],
            "col_primary": (36.0, 182.0, 166.0),
            "col_accent": (196.0, 40.0, 36.0),
        },
    )

    # -------------------------------------------------------------------------
    # GROUP 2B: FELLGANGS (4-ARCHETYPE DIVERSITY EXPANSION) & TUNGANGS
    # -------------------------------------------------------------------------
    print("\n--- [2B] Fellgangs Diversity Expansion (4 Silhouettes) & Tungang Union Lodges ---")
    manifest["outfits"]["fg_blakhed_gorge_matriarch"] = _build_parametric_pair(
        base_id="fg_blakhed_gorge_matriarch",
        group_id="2B_fellgang_tungang",
        label="Fellgang: Blakhed Gorge Matriarch Arisaid",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="fg_matriarch_arisaid", chest_ease=0.13, waist_ease=0.12, hip_ease=0.24, hem_flare=0.18, hem_drop_ratio=0.64, sleeve_span_ratio=0.45),
        cloth_mat="fg_falu_red",
        sash_mat="fg_sheepskin_felt",
        collar_mat="fg_slate_wool",
        medallion_mat="fg_copper_brooch",
        scroll_mat="fg_horn_tally",
        collar_height=0.066,
    )

    manifest["outfits"]["fg_high_fell_greatplaid_drover"] = _build_parametric_pair(
        base_id="fg_high_fell_greatplaid_drover",
        group_id="2B_fellgang_tungang",
        label="Fellgang: High-Fell Greatplaid Drover",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="fg_drover_doublet", chest_ease=0.12, waist_ease=0.11, hip_ease=0.22, hem_flare=0.17, hem_drop_ratio=0.52, sleeve_span_ratio=0.44),
        cloth_mat="fg_plaid_moss",
        sash_mat="fg_bog_leather",
        collar_mat="fg_falu_red",
        medallion_mat="tng_brass_gauge",
        scroll_mat="fg_horn_tally",
        satchel_mat="fg_bog_leather",
        collar_height=0.056,
    )

    manifest["outfits"]["fg_wildcat_sloth_skirmisher"] = _build_parametric_pair(
        base_id="fg_wildcat_sloth_skirmisher",
        group_id="2B_fellgang_tungang",
        label="Fellgang: Wildcat Boast-Runner (Geodesic Woad)",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="fg_wildcat_jerkin", chest_ease=0.10, waist_ease=0.09, hip_ease=0.18, hem_flare=0.12, hem_drop_ratio=0.46, sleeve_span_ratio=0.38),
        cloth_mat="fg_wildcat_hide",
        sash_mat="fg_bog_leather",
        collar_mat="fg_sloth_fur",
        medallion_mat="fg_horn_tally",
        scroll_mat="fg_horn_tally",
        sleeveless=True,
        collar_height=0.058,
        geodesic_cfg={
            "filename": "fg_wildcat_geodesic_decal.png",
            "decals": [
                {"anchor": (0.295, 1.368, 0.022), "radius": 0.135, "motif": "war_bands"},
                {"anchor": (-0.295, 1.368, 0.022), "radius": 0.135, "motif": "sun_spiral"},
            ],
            "col_primary": (36.0, 96.0, 152.0),
            "col_accent": (218.0, 154.0, 40.0),
        },
    )

    manifest["outfits"]["fg_west_rift_cable_forgemaster"] = _build_forged_armor_pair(
        base_id="fg_west_rift_cable_forgemaster",
        group_id="2B_fellgang_tungang",
        label="Fellgang: West-Rift Cable Forgemaster",
        mats=mats,
        breech_mat="fg_oiled_canvas",
        kilt_mat="fg_bog_leather",
        plate_mat="fg_bog_iron",
        trim_mat="fg_copper_brooch",
        lames=3,
        helm_mode="desert_cap",
        rigid_medallion_mat="fg_bog_iron",
        star_flute=0.06,
        star_lobes=6,
    )

    manifest["outfits"]["tng_line_fixer_coverall"] = _build_parametric_pair(
        base_id="tng_line_fixer_coverall",
        group_id="2B_fellgang_tungang",
        label="Tungang: Rift-Line Fixer Coverall (0.94x)",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="tng_fixer_coat", chest_ease=0.11, waist_ease=0.09, hip_ease=0.20, hem_flare=0.14, hem_drop_ratio=0.46, sleeve_span_ratio=0.42),
        cloth_mat="tng_fixer_canvas",
        sash_mat="tng_highvis_amber",
        collar_mat="tng_dark_canvas",
        medallion_mat="tng_lamp_green",
        scroll_mat="tng_brass_gauge",
        satchel_mat="tng_fungus_leather",
        collar_height=0.056,
        scale_tag=0.94,
    )

    manifest["outfits"]["tng_strike_champion_railplate"] = _build_forged_armor_pair(
        base_id="tng_strike_champion_railplate",
        group_id="2B_fellgang_tungang",
        label="Tungang: Strike-Champion Rail-Plate (0.94x)",
        mats=mats,
        breech_mat="tng_dark_canvas",
        kilt_mat="tng_fungus_leather",
        plate_mat="tng_rail_steel",
        trim_mat="tng_brass_gauge",
        lames=3,
        helm_mode="desert_cap",
        rigid_medallion_mat="tng_highvis_amber",
        star_flute=0.0,
        scale_tag=0.94,
    )

    # -------------------------------------------------------------------------
    # GROUP 2C: KIMR (STRICT 0.00 METALNESS, 0 GLASS, 0 SCRIPT!)
    # -------------------------------------------------------------------------
    print("\n--- [2C] Kimr (STRICT 0.00 Metalness, 0 Glass, 0 Script) ---")
    manifest["outfits"]["km_labyrinth_carapace_warden"] = _build_forged_armor_pair(
        base_id="km_labyrinth_carapace_warden",
        group_id="2C_kimr",
        label="Kimr Labyrinth Carapace Warden (0.00 Metal)",
        mats=mats,
        breech_mat="km_rawhide_breech",
        kilt_mat="km_reed_kilt",
        plate_mat="km_chitin_carapace",
        trim_mat="km_horn_gorget",
        pauldron_mat="km_millipede_lame",
        lames=3,
        helm_mode="brow_crown",
        rigid_medallion_mat="km_ivory_toggle",
        star_flute=0.08,
        star_lobes=4,
        taboo_profile="kimr",
        geodesic_cfg={
            "filename": "km_labyrinth_geodesic_decal.png",
            "decals": [
                {"anchor": (0.295, 1.368, 0.022), "radius": 0.135, "motif": "war_bands"},
                {"anchor": (-0.295, 1.368, 0.022), "radius": 0.135, "motif": "war_bands"},
            ],
            "col_primary": (166.0, 44.0, 34.0),
            "col_accent": (236.0, 226.0, 206.0),
        },
    )

    manifest["outfits"]["km_melyn_kiva_parka"] = _build_parametric_pair(
        base_id="km_melyn_kiva_parka",
        group_id="2C_kimr",
        label="Kimr Kiva Buckskin & Caribou Parka (0.00 Metal)",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="km_kiva_parka", chest_ease=0.11, waist_ease=0.09, hip_ease=0.22, hem_flare=0.16, hem_drop_ratio=0.56, sleeve_span_ratio=0.45),
        cloth_mat="km_buckskin_parka",
        sash_mat="km_madder_wool",
        collar_mat="km_caribou_fur",
        medallion_mat="km_ivory_toggle",
        scroll_mat="km_antler_tube",
        satchel_mat="km_rawhide_breech",
        collar_height=0.064,
        taboo_profile="kimr",
    )

    # -------------------------------------------------------------------------
    # GROUP 2D: IZIZ & VASSALS (PYLON, LEGION)
    # -------------------------------------------------------------------------
    print("\n--- [2D] Iziz & Vassals (Pylon Officer & Imperial Legion Panoply) ---")
    manifest["outfits"]["iz_pylon_arcology_officer"] = _build_parametric_pair(
        base_id="iz_pylon_arcology_officer",
        group_id="2D_iziz",
        label="Pylon Arcology White & Orange Officer",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="iz_pylon_officer", chest_ease=0.11, waist_ease=0.09, hip_ease=0.22, hem_flare=0.16, hem_drop_ratio=0.56, sleeve_span_ratio=0.45),
        cloth_mat="iz_pylon_white",
        sash_mat="iz_imperial_orange",
        collar_mat="iz_imperial_orange",
        medallion_mat="dlb_solar_gold",
        scroll_mat="tng_brass_gauge",
        pauldron_mat="iz_ancient_white",
        pauldron_lames=3,
        star_flute=0.12,
        star_lobes=8,
        collar_height=0.066,
    )

    manifest["outfits"]["iz_legion_mech_panoply"] = _build_forged_armor_pair(
        base_id="iz_legion_mech_panoply",
        group_id="2D_iziz",
        label="Iziz Imperial Legion & Mech-Pilot Panoply",
        mats=mats,
        breech_mat="iz_imperial_orange",
        kilt_mat="iz_legion_leather",
        plate_mat="iz_legion_steel",
        trim_mat="dlb_solar_gold",
        lames=4,
        helm_mode="galea",
        rigid_medallion_mat="dlb_solar_gold",
        star_flute=0.12,
        star_lobes=12,
    )

    # -------------------------------------------------------------------------
    # GROUP 2E: DASRI (JABAL SHEIKHDOM & JUSS-CHEVRON)
    # -------------------------------------------------------------------------
    print("\n--- [2E] Dasri (Jabal Sheikhdom & Juss-Chevron Cavalry) ---")
    manifest["outfits"]["ds_jabal_bisht_sheikh"] = _build_parametric_pair(
        base_id="ds_jabal_bisht_sheikh",
        group_id="2E_dasri",
        label="Dasri Jabal Sheikh Dishdasha & Hizam",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="ds_jabal_dishdasha", chest_ease=0.13, waist_ease=0.12, hip_ease=0.24, hem_flare=0.18, hem_drop_ratio=0.64, sleeve_span_ratio=0.45),
        cloth_mat="ds_dishdasha_ivory",
        sash_mat="ds_gold_hizam",
        collar_mat="ds_gold_hizam",
        medallion_mat="ds_paktong_amulet",
        scroll_mat="fg_horn_tally",
        satchel_mat="ds_chevron_leather",
        star_flute=0.08,
        star_lobes=8,
        collar_height=0.060,
    )

    manifest["outfits"]["ds_chevron_copper_lancer"] = _build_forged_armor_pair(
        base_id="ds_chevron_copper_lancer",
        group_id="2E_dasri",
        label="Dasri Juss-Chevron Copper Camel Warden",
        mats=mats,
        breech_mat="ds_sand_cotton",
        kilt_mat="ds_chevron_leather",
        plate_mat="dlb_copper_rep",
        trim_mat="tng_brass_gauge",
        lames=3,
        helm_mode="desert_cap",
        rigid_medallion_mat="ds_paktong_amulet",
        star_flute=0.10,
        star_lobes=6,
    )

    # -------------------------------------------------------------------------
    # GROUP 2F: YUNI & QIBLAI (SAHEL-GAUDI COURT & WHITE-BLADE MILITARY)
    # -------------------------------------------------------------------------
    print("\n--- [2F] Yuni (Sahel-Gaudí Bazin Court & White-Blade Ranger) ---")
    manifest["outfits"]["yn_sahel_gaudi_boubou"] = _build_parametric_pair(
        base_id="yn_sahel_gaudi_boubou",
        group_id="2F_yuni",
        label="Yuni Sahelian Indigo Bazin Boubou",
        mats=mats,
        block_spec=ppat.TailoredBlockSpec(style_id="yn_sahel_boubou", chest_ease=0.13, waist_ease=0.12, hip_ease=0.24, hem_flare=0.18, hem_drop_ratio=0.64, sleeve_span_ratio=0.45),
        cloth_mat="yn_sahel_indigo",
        sash_mat="yn_yuni_yellow",
        collar_mat="yn_yuni_yellow",
        medallion_mat="tng_brass_gauge",
        scroll_mat="tng_brass_gauge",
        satchel_mat="ds_chevron_leather",
        star_flute=0.10,
        star_lobes=6,
        collar_height=0.066,
        geodesic_cfg={
            "filename": "yn_sahel_geodesic_decal.png",
            "decals": [
                {"anchor": (0.295, 1.368, 0.022), "radius": 0.130, "motif": "sun_spiral"},
                {"anchor": (-0.295, 1.368, 0.022), "radius": 0.130, "motif": "sun_spiral"},
            ],
            "col_primary": (29.0, 46.0, 92.0),
            "col_accent": (238.0, 188.0, 36.0),
        },
    )

    manifest["outfits"]["yn_white_blade_ranger"] = _build_forged_armor_pair(
        base_id="yn_white_blade_ranger",
        group_id="2F_yuni",
        label="Yuni White-Blade Vault-Alloy Ranger",
        mats=mats,
        breech_mat="yn_sahel_indigo",
        kilt_mat="yn_eucalyptus_kilt",
        plate_mat="iz_ancient_white",
        trim_mat="dlb_solar_gold",
        lames=4,
        helm_mode="desert_cap",
        rigid_medallion_mat="yn_stalker_opal",
        star_flute=0.12,
        star_lobes=6,
    )

    # Export male Heavy+Muscular body morph delta for live interactive showcase morph slider!
    wk.get_body_context("mpfb_male")
    gcore.set_body("mpfb_male")
    kit_m = json.loads((wk.CHAR_DIR / "data" / "mpfb_male" / "kit.json").read_text(encoding="utf-8"))
    morph_defs = {m["id"]: m for m in kit_m["morph"]["morphs"]}
    w_hm = np.zeros(gcore.BASE_MORPH_D.shape[0], dtype=np.float32)
    for mid in ("weight", "muscle"):
        if mid in morph_defs and morph_defs[mid].get("pos") is not None:
            w_hm[int(morph_defs[mid]["pos"])] = 1.0
    body_delta_hm = np.tensordot(w_hm, gcore.BASE_MORPH_D, axes=([0], [0])).astype(np.float32)[gcore.BASE_VIDX]
    (OUT_DIR / "body_m_hm_delta.bin").write_bytes(body_delta_hm.astype(np.float16).tobytes())

    manifest["outfits"] = {k: v for k, v in manifest["outfits"].items() if v is not None}
    manifest["elapsed_sec"] = round(time.perf_counter() - t0, 2)
    (OUT_DIR / "wave_2_manifest.json").write_text(
        json.dumps(manifest, indent=2) + "\n", encoding="utf-8", newline="\n"
    )
    print(f"\n[DONE] Wrote {len(manifest['outfits'])} Wave 2 outfit pairs in {manifest['elapsed_sec']}s -> {OUT_DIR.relative_to(REPO_ROOT).as_posix()}")


if __name__ == "__main__":
    main()
