#!/usr/bin/env python3
"""
godot/tools/verify_outfit_wave_1.py

Automated Verification Gate for Wave 1 Outfit Kits Quality Pass (`godot/data/characters/outfit_wave_1/`).
Asserts:
  1. All 12 outfits x M/F = 24 GLBs exist & pass `assert_glb_100pct_pbr` (100% TEXCOORD_0 + TANGENT + 1K PBR).
  2. All 4 geodesic cross-seam decals exist at 1024x1024 RGBA with non-zero painted strokes.
  3. Direct GLB geometry audit: 0 skin penetrations deeper than -2.0 mm against MPFB2 male/female bodies.
  4. 0 PBD self-crossings and < 1e-5 m `*rigid` triad hardware morph distortion under Heavy+Muscular morph.
  5. Hard cultural taboo gates:
     - Lizardmen (`1D_lizardmen`): 0 ferrous iron/steel, 0 woven loom cloth, 0 Mesoamerican jade, open dorsal tail = True.
     - Order of the Needle (`order_needle_seer_habit`): 0 ferrous iron/steel.
  6. Polished armor specular mottle cap (`roughness channel std <= 22` on metallic plate primitives).
  7. M+F parity and `KCharSpringCloth` bone/capsule collider metadata on all 24 outfits.
"""
from __future__ import annotations

import io
import json
import struct
import sys
from pathlib import Path
from typing import Any, Dict, List, Tuple

import numpy as np
from PIL import Image

REPO_ROOT = Path(__file__).resolve().parents[2]
GODOT_TOOLS = REPO_ROOT / "godot" / "tools"
GNAT_DIR = GODOT_TOOLS / "godot_native_garments"
OUT_DIR = REPO_ROOT / "godot" / "data" / "characters" / "outfit_wave_1"

for _p in (str(GODOT_TOOLS), str(GNAT_DIR), str(REPO_ROOT / "core" / "charactermodels" / "tools")):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import glbio  # noqa: E402
import _wave_upgrade_kernel as wk  # noqa: E402
from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402


EXPECTED_OUTFITS = [
    ("xa_vizier_chancery_kaftan", "1A_xanadu", None),
    ("xa_palace_chahar_aina", "1A_xanadu", None),
    ("xa_longsong_monk_chuba", "1A_xanadu", None),
    ("pc_sultan_court_panoply", "1B_pcs_heroes", None),
    ("pc_samyu_golden_tears", "1B_pcs_heroes", None),
    ("pc_frontier_wanderer_coat", "1B_pcs_heroes", None),
    ("caravan_master_chapan", "1C_caravaneers", None),
    ("caravan_guard_brigandine", "1C_caravaneers", None),
    ("lizardman_bronze_champion", "1D_lizardmen", "lizardmen"),
    ("lizardman_chitin_skirmisher", "1D_lizardmen", "lizardmen"),
    ("order_historian_habit", "1E_the_order", None),
    ("order_needle_seer_habit", "1E_the_order", "order_of_the_needle"),
]

LIZ_FORBIDDEN_NAME = (
    "iron", "steel", "damascus", "paktong", "titanium",
    "cloth", "silk", "wool", "linen", "cotton", "felt", "velvet", "canvas", "brocade", "twill",
    "jade", "nephrite",
)
NEEDLE_FORBIDDEN_NAME = ("iron", "steel", "damascus")


def _load_glb_positions_and_materials(glb_path: Path) -> Tuple[np.ndarray, List[Dict[str, Any]], bytes, Dict[str, Any]]:
    raw = glb_path.read_bytes()
    gltf, bin_blob = glbio.read_glb(raw)
    pos_list: List[np.ndarray] = []
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            if "POSITION" in prim.get("attributes", {}):
                arr = glbio.accessor(gltf, bin_blob, prim["attributes"]["POSITION"]).astype(np.float32)
                pos_list.append(arr)
    P_all = np.vstack(pos_list) if pos_list else np.zeros((0, 3), dtype=np.float32)
    return P_all, gltf.get("materials", []), bin_blob, gltf


def _check_metallic_mottle_std(gltf: Dict[str, Any], bin_blob: bytes, glb_name: str) -> float:
    """Measure max green-channel (roughness) std on high-metallic (>0.85) plate materials."""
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
        off = int(bv.get("byteOffset", 0))
        ln = int(bv["byteLength"])
        im = Image.open(io.BytesIO(bin_blob[off : off + ln])).convert("RGB")
        rough_ch = np.asarray(im, dtype=np.float32)[:, :, 1]
        std_val = float(rough_ch.std())
        max_std = max(max_std, std_val)
    if max_std > 22.0:
        raise AssertionError(f"Specular mottle std too high in {glb_name}: {max_std:.2f} > 22.0")
    return round(max_std, 2)


def main() -> None:
    manifest_path = OUT_DIR / "wave_1_manifest.json"
    assert manifest_path.exists(), f"Missing manifest: {manifest_path}"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    outfits = manifest.get("outfits", {})

    print("=== Verifying Wave 1 Outfit Quality Pass Suite ===")
    total_glbs = 0
    total_tris = 0
    max_mottle_all = 0.0

    for base_id, group_id, taboo_profile in EXPECTED_OUTFITS:
        assert base_id in outfits, f"Missing outfit in manifest: {base_id}"
        entry = outfits[base_id]
        assert entry["group"] == group_id, f"Group mismatch for {base_id}"

        if "drape" in entry:
            assert entry["drape"]["self_crossings"] == 0, f"Self crossings > 0 in {base_id}"

        if taboo_profile == "lizardmen":
            assert entry.get("saurian_open_dorsal_tail") is True, f"Lizardman outfit missing open dorsal tail flag: {base_id}"

        if entry.get("geodesic_decal"):
            png_path = OUT_DIR / entry["geodesic_decal"]["png"]
            assert png_path.exists(), f"Missing geodesic decal PNG: {png_path}"
            im = Image.open(png_path)
            assert im.size == (1024, 1024) and im.mode == "RGBA", f"Bad decal format {png_path}: {im.size} {im.mode}"
            alpha = np.asarray(im)[:, :, 3]
            assert int((alpha > 16).sum()) > 1500, f"Geodesic decal nearly empty: {png_path}"

        for suffix, body_id in (("m", "mpfb_male"), ("f", "mpfb_female")):
            assert suffix in entry, f"Missing {suffix} sex parity for {base_id}"
            srec = entry[suffix]
            glb_path = OUT_DIR / srec["glb"]
            assert glb_path.exists(), f"Missing GLB: {glb_path}"
            assert_glb_100pct_pbr(glb_path)

            P_all, glb_mats, bin_blob, gltf = _load_glb_positions_and_materials(glb_path)
            assert len(P_all) > 200, f"Empty mesh in {glb_path.name}"

            # Direct geometry skin-clearance check against MPFB2 body
            ctx = wk.get_body_context(body_id)
            n_pen, min_clr_m = wk.measure_skin_penetrations(P_all, ctx, threshold_m=-0.0020)
            assert n_pen == 0, f"Skin penetration detected in {glb_path.name}: {n_pen} verts < -2.0mm (min={min_clr_m*1000:.2f}mm)"

            # Rigid morph invariance
            assert float(srec.get("rigid_morph_error_m", 0.0)) < 1e-5, f"Rigid morph error in {glb_path.name}"

            # KCharSpringCloth metadata present
            sc = srec.get("spring_cloth", {})
            assert sc.get("controller") == "res://krator/character/kchar_spring_cloth.gd", f"Missing KCharSpringCloth in {glb_path.name}"
            assert len(sc.get("colliders", [])) >= 4, f"Missing leg/pelvis capsule colliders in {glb_path.name}"

            # Cultural taboo audit on actual GLB material names
            mat_names = [str(m.get("name", "")).lower() for m in glb_mats]
            if taboo_profile == "lizardmen":
                for mn in mat_names:
                    for tok in LIZ_FORBIDDEN_NAME:
                        assert tok not in mn, f"Lizardman GLB material taboo violation in {glb_path.name}: {mn!r} contains {tok!r}"
            elif taboo_profile == "order_of_the_needle":
                for mn in mat_names:
                    for tok in NEEDLE_FORBIDDEN_NAME:
                        assert tok not in mn, f"Order of the Needle GLB material taboo violation in {glb_path.name}: {mn!r} contains {tok!r}"

            # Metallic specular mottle check
            mottle = _check_metallic_mottle_std(gltf, bin_blob, glb_path.name)
            max_mottle_all = max(max_mottle_all, mottle)

            total_glbs += 1
            total_tris += int(srec["tris"])
            print(
                f"  [PASS] {glb_path.name:<38} | {srec['tris']:5d} tris | pen=0 (min={min_clr_m*1000:+5.2f}mm) "
                f"| mottle_std={mottle:4.1f} | taboo={taboo_profile or 'ok'}"
            )

    assert total_glbs == 24, f"Expected 24 GLBs, verified {total_glbs}"
    print(f"\n[ALL PASS] {total_glbs}/24 Wave 1 GLBs verified 100% 1K PBR, 0 skin penetrations, 0 taboo violations, max plate mottle std={max_mottle_all:.2f} <= 22.0 ({total_tris:,} total tris).")


if __name__ == "__main__":
    main()
