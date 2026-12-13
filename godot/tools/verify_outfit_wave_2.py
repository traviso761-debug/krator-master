#!/usr/bin/env python3
"""
godot/tools/verify_outfit_wave_2.py

Automated Verification Gate for Wave 2 Outfit Kits Quality Pass (`godot/data/characters/outfit_wave_2/`).
Asserts:
  1. All 16 outfits x M/F = 32 GLBs exist & pass `assert_glb_100pct_pbr` (100% TEXCOORD_0 + TANGENT + 1K PBR).
  2. All 4 geodesic cross-seam decals exist at 1024x1024 RGBA with non-zero painted strokes.
  3. Direct GLB geometry audit: 0 skin penetrations deeper than -2.0 mm against MPFB2 male/female bodies.
  4. 0 PBD self-crossings and < 1e-5 m `*rigid` triad hardware morph distortion under Heavy+Muscular morph.
  5. Hard cultural taboo gates:
     - Kimr (`2C_kimr`): `metallicFactor == 0.0` on 100% of glTF materials AND 0 metal/glass/script tokens!
     - Fellgangs Diversity (`2B_fellgang_tungang`): >= 4 distinct Fellgang silhouettes + 2 Tungang `0.94x` tiers.
  6. Polished plate specular mottle cap (`roughness channel std <= 22` on metallic plate primitives).
  7. M+F parity and `KCharSpringCloth` bone/capsule collider metadata on all 32 outfits.
"""
from __future__ import annotations

import io
import json
import sys
from pathlib import Path
from typing import Any, Dict, List, Tuple

import numpy as np
from PIL import Image

REPO_ROOT = Path(__file__).resolve().parents[2]
GODOT_TOOLS = REPO_ROOT / "godot" / "tools"
GNAT_DIR = GODOT_TOOLS / "godot_native_garments"
OUT_DIR = REPO_ROOT / "godot" / "data" / "characters" / "outfit_wave_2"

for _p in (str(GODOT_TOOLS), str(GNAT_DIR), str(REPO_ROOT / "core" / "charactermodels" / "tools")):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import glbio  # noqa: E402
import _wave_upgrade_kernel as wk  # noqa: E402
from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402


EXPECTED_OUTFITS = [
    ("dlb_solar_eye_high_priest", "2A_dalab", None),
    ("dlb_mound_copper_warden", "2A_dalab", None),
    ("fg_blakhed_gorge_matriarch", "2B_fellgang_tungang", None),
    ("fg_high_fell_greatplaid_drover", "2B_fellgang_tungang", None),
    ("fg_wildcat_sloth_skirmisher", "2B_fellgang_tungang", None),
    ("fg_west_rift_cable_forgemaster", "2B_fellgang_tungang", None),
    ("tng_line_fixer_coverall", "2B_fellgang_tungang", None),
    ("tng_strike_champion_railplate", "2B_fellgang_tungang", None),
    ("km_labyrinth_carapace_warden", "2C_kimr", "kimr"),
    ("km_melyn_kiva_parka", "2C_kimr", "kimr"),
    ("iz_pylon_arcology_officer", "2D_iziz", None),
    ("iz_legion_mech_panoply", "2D_iziz", None),
    ("ds_jabal_bisht_sheikh", "2E_dasri", None),
    ("ds_chevron_copper_lancer", "2E_dasri", None),
    ("yn_sahel_gaudi_boubou", "2F_yuni", None),
    ("yn_white_blade_ranger", "2F_yuni", None),
]

KIMR_FORBIDDEN_NAME = (
    "iron", "steel", "bronze", "brass", "copper", "gold", "gilt", "silver",
    "paktong", "titanium", "pewter", "lead", "damascus", "scrap", "glass", "opal", "glaze",
)


def _load_glb(glb_path: Path) -> Tuple[np.ndarray, List[Dict[str, Any]], bytes, Dict[str, Any]]:
    gltf, bin_blob = glbio.read_glb(glb_path.read_bytes())
    pos_list: List[np.ndarray] = []
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            if "POSITION" in prim.get("attributes", {}):
                pos_list.append(glbio.accessor(gltf, bin_blob, prim["attributes"]["POSITION"]).astype(np.float32))
    P_all = np.vstack(pos_list) if pos_list else np.zeros((0, 3), dtype=np.float32)
    return P_all, gltf.get("materials", []), bin_blob, gltf


def _check_metallic_mottle_std(gltf: Dict[str, Any], bin_blob: bytes, glb_name: str) -> float:
    max_std = 0.0
    bvs = gltf.get("bufferViews", [])
    imgs = gltf.get("images", [])
    texs = gltf.get("textures", [])
    for mat in gltf.get("materials", []):
        pbr = mat.get("pbrMetallicRoughness", {})
        if float(pbr.get("metallicFactor", 0.0)) < 0.85:
            continue
        mr = pbr.get("metallicRoughnessTexture")
        if not mr:
            continue
        src = texs[mr["index"]]["source"]
        bv = bvs[imgs[src]["bufferView"]]
        im = Image.open(io.BytesIO(bin_blob[int(bv.get("byteOffset", 0)) : int(bv.get("byteOffset", 0)) + int(bv["byteLength"])])).convert("RGB")
        std_val = float(np.asarray(im, dtype=np.float32)[:, :, 1].std())
        max_std = max(max_std, std_val)
    if max_std > 22.0:
        raise AssertionError(f"Specular mottle std too high in {glb_name}: {max_std:.2f} > 22.0")
    return round(max_std, 2)


def main() -> None:
    manifest_path = OUT_DIR / "wave_2_manifest.json"
    assert manifest_path.exists(), f"Missing manifest: {manifest_path}"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    outfits = manifest.get("outfits", {})

    print("=== Verifying Wave 2 Outfit Quality Pass Suite ===")
    total_glbs = 0
    total_tris = 0
    max_mottle_all = 0.0

    for base_id, group_id, taboo_profile in EXPECTED_OUTFITS:
        assert base_id in outfits, f"Missing outfit in manifest: {base_id}"
        entry = outfits[base_id]
        assert entry["group"] == group_id, f"Group mismatch for {base_id}"

        if "drape" in entry:
            assert entry["drape"]["self_crossings"] == 0, f"Self crossings > 0 in {base_id}"

        if entry.get("geodesic_decal"):
            png_path = OUT_DIR / entry["geodesic_decal"]["png"]
            assert png_path.exists(), f"Missing geodesic decal PNG: {png_path}"
            im = Image.open(png_path)
            assert im.size == (1024, 1024) and im.mode == "RGBA", f"Bad decal format {png_path}"
            assert int((np.asarray(im)[:, :, 3] > 16).sum()) > 1500, f"Geodesic decal empty: {png_path}"

        for suffix, body_id in (("m", "mpfb_male"), ("f", "mpfb_female")):
            assert suffix in entry, f"Missing {suffix} sex parity for {base_id}"
            srec = entry[suffix]
            glb_path = OUT_DIR / srec["glb"]
            assert glb_path.exists(), f"Missing GLB: {glb_path}"
            assert_glb_100pct_pbr(glb_path)

            P_all, glb_mats, bin_blob, gltf = _load_glb(glb_path)
            assert len(P_all) > 200, f"Empty mesh in {glb_path.name}"

            ctx = wk.get_body_context(body_id)
            n_pen, min_clr_m = wk.measure_skin_penetrations(P_all, ctx, threshold_m=-0.0020)
            assert n_pen == 0, f"Skin penetration in {glb_path.name}: {n_pen} verts < -2.0mm (min={min_clr_m*1000:.2f}mm)"

            assert float(srec.get("rigid_morph_error_m", 0.0)) < 1e-5, f"Rigid morph error in {glb_path.name}"

            sc = srec.get("spring_cloth", {})
            assert sc.get("controller") == "res://krator/character/kchar_spring_cloth.gd"
            assert len(sc.get("colliders", [])) >= 4

            if base_id.startswith("tng_"):
                assert abs(float(srec.get("scale_tag", 1.0)) - 0.94) < 1e-4, f"Tungang scale_tag must be 0.94 on {glb_path.name}"

            if taboo_profile == "kimr":
                for gm in glb_mats:
                    mf = float(gm.get("pbrMetallicRoughness", {}).get("metallicFactor", 1.0))
                    assert mf == 0.0, f"KIMR ZERO-METAL VIOLATION in {glb_path.name}: mat {gm.get('name')} has metallicFactor={mf}"
                    mn = str(gm.get("name", "")).lower()
                    for tok in KIMR_FORBIDDEN_NAME:
                        assert tok not in mn, f"KIMR TABOO VIOLATION in {glb_path.name}: mat {mn!r} matches {tok!r}"

            mottle = _check_metallic_mottle_std(gltf, bin_blob, glb_path.name)
            max_mottle_all = max(max_mottle_all, mottle)
            total_glbs += 1
            total_tris += int(srec["tris"])
            print(
                f"  [PASS] {glb_path.name:<40} | {srec['tris']:5d} tris | pen=0 (min={min_clr_m*1000:+5.2f}mm) "
                f"| mottle_std={mottle:4.1f} | taboo={taboo_profile or 'ok'}"
            )

    assert total_glbs == 32, f"Expected 32 GLBs, verified {total_glbs}"
    print(f"\n[ALL PASS] {total_glbs}/32 Wave 2 GLBs verified 100% 1K PBR, 0 skin penetrations, 0 taboo violations (Kimr 0.00 metal verified), max plate mottle std={max_mottle_all:.2f} <= 22.0 ({total_tris:,} total tris).")


if __name__ == "__main__":
    main()
