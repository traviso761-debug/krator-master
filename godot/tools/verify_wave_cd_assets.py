#!/usr/bin/env python3
"""
godot/tools/verify_wave_cd_assets.py
Comprehensive binary `.glb`, 1K PBR, articulation-node, skin-penetration, `.mhclo` `*rigid` distortion,
cross-seam geodesic warpaint, and cultural taboo verifier for Wave C (Masterwork Articulated Furniture)
and Wave D (Parametric Wardrobe, 360° Forged Damascus Panoply, Geodesic Warpaint & KCharSpringCloth).
"""
from __future__ import annotations

import json
import sys
from pathlib import Path
from typing import Any, Dict, List

import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

TOOLS_DIR = Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parents[1]
for p in (str(TOOLS_DIR), str(REPO_ROOT / "core" / "charactermodels" / "tools")):
    if p not in sys.path:
        sys.path.insert(0, p)

from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402
from verify_wave_ab_assets import inspect_glb_geometry, parse_glb, read_accessor  # noqa: E402


def verify_wave_c_furniture() -> List[Dict[str, Any]]:
    print("1. Auditing 4 Wave C Articulated 1K PBR Masterwork Furniture GLBs...")
    expected = {
        "xanadu_rosewood_apothecary_cabinet": ["Pivot_DoorL", "Pivot_DoorR", "Slide_Drawer_Top", "Slide_Drawer_Bot"],
        "yuni_mashrabiya_daybed_divan": ["Slide_Drawer"],
        "voth_arcology_brass_strongbox_desk": ["Pivot_Lid", "Slide_Drawer"],
        "kimr_bone_carapace_reliquary_chest": ["Pivot_Lid"],
    }
    furn_dir = REPO_ROOT / "godot" / "data" / "furniture"
    summary = []
    for sid, want_nodes in expected.items():
        glb_p = furn_dir / f"{sid}.glb"
        assert glb_p.exists(), f"Missing Wave C furniture GLB: {glb_p}"
        assert_glb_100pct_pbr(glb_p)
        info = inspect_glb_geometry(glb_p)
        assert abs(float(info["bmin"][1])) <= 1e-4, f"{sid}: ungrounded min_y={info['bmin'][1]:.6f}"
        assert 400 <= info["tris"] <= 18000, f"{sid}: tris={info['tris']} outside [400, 18000]"
        for wnd in want_nodes:
            assert wnd in info["names"], f"{sid}: missing articulated node {wnd}"
        if sid.startswith("kimr_"):
            for m in info["doc"].get("materials", []):
                met = float(m.get("pbrMetallicRoughness", {}).get("metallicFactor", 1.0))
                assert met == 0.0, f"{sid}: Kimr zero-metal taboo violated (metallicFactor={met})"
        kb = round(glb_p.stat().st_size / 1024.0, 1)
        summary.append({"id": sid, "tris": info["tris"], "articulated": want_nodes, "kb": kb})
        print(
            f"   [PASS] {sid:<38} | {info['tris']:6d} tris | nodes={len(want_nodes)} | "
            f"min_y={info['bmin'][1]:+.5f} m | {kb:6.1f} KB"
        )
    return summary


def _extract_glb_vertices(glb_p: Path) -> np.ndarray:
    doc, buf = parse_glb(glb_p)
    pts = []
    for nd in doc.get("nodes", []):
        if "mesh" not in nd or nd.get("name", "").endswith(("-convcolonly", "-colonly")):
            continue
        mesh = doc["meshes"][nd["mesh"]]
        for prim in mesh.get("primitives", []):
            pts.append(read_accessor(doc, buf, prim["attributes"]["POSITION"]).astype(np.float32))
    return np.vstack(pts)


def verify_wave_d_wardrobe_and_runtime() -> Dict[str, Any]:
    print("\n2. Auditing 6 Wave D 1K PBR Parametric Wardrobe & 360° Forged Armor GLBs + Geodesic Mask...")
    from garments import core as gcore  # noqa: E402

    wdir = REPO_ROOT / "godot" / "data" / "characters" / "wave_d_wardrobe"
    manifest_p = wdir / "wardrobe_manifest.json"
    assert manifest_p.exists(), f"Missing {manifest_p}"
    manifest = json.loads(manifest_p.read_text(encoding="utf-8"))
    items = manifest["items"]

    # Check manifest metrics
    kaft = items["xanadu_parametric_court_kaftan"]
    assert int(kaft["self_crossings"]) == 0, f"Kaftan self_crossings={kaft['self_crossings']} != 0"
    assert float(kaft["rigid_buckle_distortion_m"]) < 1e-5, f"*rigid buckle distorted: {kaft['rigid_buckle_distortion_m']}"
    assert int(kaft["male_penetrations"]) == 0 and int(kaft["female_penetrations"]) == 0

    body_trees = {}
    for body_id in ("mpfb_male", "mpfb_female"):
        gcore.set_body(body_id)
        bp = gcore.BP_GL.astype(np.float32).copy()
        vn = gcore.BASE_VN0_VID[gcore.BASE_VIDX].astype(np.float32).copy()
        body_trees[body_id] = (cKDTree(bp), bp, vn)

    expected_glbs = [
        ("xanadu_parametric_court_kaftan_m", "mpfb_male", False),
        ("xanadu_parametric_court_kaftan_f", "mpfb_female", False),
        ("voth_forged_damascus_panoply_m", "mpfb_male", False),
        ("voth_forged_damascus_panoply_f", "mpfb_female", False),
        ("painted_geodesic_ceremonial_tunic_m", "mpfb_male", False),
        ("kimr_carapace_shaman_coat_m", "mpfb_male", True),
    ]
    for stem, body_id, is_kimr in expected_glbs:
        glb_p = wdir / f"{stem}.glb"
        assert glb_p.exists(), f"Missing Wave D GLB: {glb_p}"
        assert_glb_100pct_pbr(glb_p)
        info = inspect_glb_geometry(glb_p)
        assert info["tris"] >= 1000, f"{stem}: unexpectedly low tris={info['tris']}"
        tree, bp, vn = body_trees[body_id]
        P_w = _extract_glb_vertices(glb_p)
        _, nn = tree.query(P_w)
        clr = ((P_w - bp[nn]) * vn[nn]).sum(axis=1)
        deep_pen = int((clr < -0.002).sum())
        assert deep_pen == 0, f"{stem}: {deep_pen} vertices deeply penetrate {body_id} skin!"
        if is_kimr:
            for m in info["doc"].get("materials", []):
                met = float(m.get("pbrMetallicRoughness", {}).get("metallicFactor", 1.0))
                assert met == 0.0, f"{stem}: Kimr zero-metal taboo violated (metallicFactor={met})"
        if stem.startswith("voth_forged_damascus_panoply_"):
            doc_p, buf_p = parse_glb(glb_p)
            mat_names = [m.get("name", "") for m in doc_p.get("materials", [])]
            wool_pts, pter_pts = [], []
            for nd_p in doc_p.get("nodes", []):
                if "mesh" not in nd_p:
                    continue
                for pr_p in doc_p["meshes"][nd_p["mesh"]].get("primitives", []):
                    mn_p = mat_names[int(pr_p.get("material", 0))]
                    pos_p = read_accessor(doc_p, buf_p, pr_p["attributes"]["POSITION"]).astype(np.float32)
                    idx_p = read_accessor(doc_p, buf_p, pr_p["indices"]).astype(np.int32).reshape(-1, 3)
                    mids_p = (pos_p[idx_p[:, 0]] + pos_p[idx_p[:, 1]] + pos_p[idx_p[:, 2]]) / 3.0
                    all_p = np.vstack([pos_p, mids_p])
                    if "wool" in mn_p:
                        wool_pts.append(all_p)
                    elif "leather" in mn_p:
                        pter_pts.append(all_p)
            W_p = np.vstack(wool_pts)
            L_p = np.vstack(pter_pts)
            # Check entire hip/upper-thigh overlap band (above scalloped strap tips)
            y_band = (W_p[:, 1] >= float(L_p[:, 1].min()) + 0.045) & (W_p[:, 1] <= float(L_p[:, 1].max()) - 0.012)
            W_band = W_p[y_band]
            pter_tree = cKDTree(L_p)
            d_lp, nn_lp = pter_tree.query(W_band)
            _, nn_body = tree.query(L_p[nn_lp])
            out_nrm = vn[nn_body]
            # Signed protrusion of wool outside nearest pteruges leather point (> 0 means wool pokes outside leather!)
            protrude = ((W_band - L_p[nn_lp]) * out_nrm).sum(axis=1)
            hip_clips = int(((protrude > -0.0015) & (d_lp < 0.055)).sum())
            assert hip_clips == 0, (
                f"{stem}: {hip_clips} inner breeches points poke through/near outer pteruges hip cone "
                f"(max protrusion={float(protrude.max()) * 1000.0:+.2f} mm)!"
            )
        kb = round(glb_p.stat().st_size / 1024.0, 1)
        print(f"   [PASS] {stem:<38} | {info['tris']:6d} tris | body={body_id:<11} | deep_pen=0 | {kb:6.1f} KB")

    # Audit 1024x1024 cross-seam geodesic shoulder warpaint mask
    mask_p = wdir / "painted_shoulder_warpaint_geodesic_mask.png"
    assert mask_p.exists(), f"Missing geodesic warpaint mask: {mask_p}"
    im = Image.open(mask_p)
    assert im.size == (1024, 1024) and im.mode == "RGBA", f"Unexpected geodesic mask size/mode: {im.size} {im.mode}"
    arr = np.asarray(im)
    cov_px = int((arr[:, :, 3] > 24).sum())
    assert cov_px >= 2500, f"Geodesic warpaint alpha coverage too sparse ({cov_px} px)"
    print(f"   [PASS] {mask_p.name:<38} | 1024x1024 RGBA | painted_px={cov_px:,}")

    # Audit Godot 4.7.2 KCharSpringCloth helper & JS twin sync
    spring_gd = REPO_ROOT / "godot" / "krator" / "character" / "kchar_spring_cloth.gd"
    fig_gd = REPO_ROOT / "godot" / "krator" / "character" / "kchar_figure.gd"
    fig_js = REPO_ROOT / "core" / "charactermodels" / "src" / "50-figure.js"
    for fp, token in (
        (spring_gd, "SpringBoneSimulator3D"),
        (spring_gd, "SpringBoneCollisionCapsule3D"),
        (fig_gd, "build_spring_cloth"),
        (fig_js, "describeSpringClothColliders"),
    ):
        assert fp.exists(), f"Missing runtime file: {fp}"
        txt = fp.read_text(encoding="utf-8")
        assert token in txt, f"{fp}: missing expected symbol {token}"
    print("   [PASS] Godot 4.7.2 KCharSpringCloth + kchar_figure.gd + 50-figure.js twin descriptors verified")
    return {"wardrobe_count": len(expected_glbs), "geodesic_painted_px": cov_px}


def main() -> None:
    print("=== Running Unified Wave C + Wave D Production Asset & Runtime Audit ===")
    furn = verify_wave_c_furniture()
    ward = verify_wave_d_wardrobe_and_runtime()
    print(
        f"\n[ALL WAVE C + WAVE D CHECKS PASSED] {len(furn)} articulated furniture GLBs + "
        f"{ward['wardrobe_count']} wardrobe/armor GLBs + 1024px geodesic decal + KCharSpringCloth twin verified."
    )


if __name__ == "__main__":
    main()
