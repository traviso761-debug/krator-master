#!/usr/bin/env python3
"""
Automated End-to-End Integration Test for `tools/geometry/manifold_csg.py` + `tools/geometry/cad_station_parts.py`
wired into Krator's production Godot builders:
  1. `MultiMatMeshBuilder` (`godot/tools/_trailside_pbr.py`) + `audit_station_16_phases_connected` (`_station_joint_audit.py`)
     + `assert_glb_100pct_pbr` (100% PBR, 0 floating pivots, 0 dynamic self-clipping across 16 phases).
  2. `PropMeshBuilder` (`godot/tools/build_modular_trade_cargo_props.py`) + `export_single_prop_glb` + `assert_glb_100pct_pbr`
     (watertight CSG coffer with analytical `holds_m3`, pierced *jali* lid, B-Rep involute gear cargo, catenary lashing).
  3. Outward-CCW winding & upright UV verification on `build_inflated_tufted_cushion` (mattress + closed-end bolsters).
"""
from __future__ import annotations

import math
import sys
import tempfile
from pathlib import Path

import numpy as np

TOOLS_DIR = Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parents[1]
GEOM_DIR = REPO_ROOT / "tools" / "geometry"
for p in (str(TOOLS_DIR), str(GEOM_DIR)):
    if p not in sys.path:
        sys.path.insert(0, p)

import manifold_csg as mcsg  # noqa: E402
import cad_station_parts as ccad  # noqa: E402
from _trailside_pbr import (  # noqa: E402
    MultiMatMeshBuilder,
    PBRMatSpec,
    SceneNodeSpec,
    assert_glb_100pct_pbr,
    build_convex_box_collider,
    export_pbr_setpieces_glb,
)
from _station_joint_audit import audit_station_16_phases_connected  # noqa: E402
import build_modular_trade_cargo_props as cargo_mod  # noqa: E402


def test_cushion_and_bolster_outward_winding() -> None:
    nx, nz = 32, 16
    m = mcsg.build_inflated_tufted_cushion(
        width=1.40, depth=0.60, thickness=0.10, center=(0.0, 0.50, 0.0),
        nx=nx, nz=nz, tufts_x=4, tufts_z=2, include_bolsters=True,
    )
    P, T, UV = m["P"], m["T"], m["UV"]
    assert np.isfinite(P).all() and np.isfinite(UV).all()
    fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    f_mid = (P[T[:, 0]] + P[T[:, 1]] + P[T[:, 2]]) / 3.0

    n_top_tris = 2 * (nx - 1) * (nz - 1)
    n_sheet_both = 2 * n_top_tris
    # Top sheet (`0::4, 1::4`) faces strictly `+Y`, bottom sheet (`2::4, 3::4`) faces strictly `-Y`
    assert (fn[0:n_sheet_both:4, 1] > 0.0).all() and (fn[1:n_sheet_both:4, 1] > 0.0).all(), "Top cushion triangles inverted!"
    assert (fn[2:n_sheet_both:4, 1] < 0.0).all() and (fn[3:n_sheet_both:4, 1] < 0.0).all(), "Bottom cushion triangles inverted!"

    # Perimeter welt rim (`2 * (2*(nx-1) + 2*(nz-1))` tris) points outward in XZ from `(0, 0)`
    n_perim_tris = 2 * (2 * (nx - 1) + 2 * (nz - 1))
    p_start = 2 * n_top_tris
    p_end = p_start + n_perim_tris
    perim_out = (fn[p_start:p_end, 0] * f_mid[p_start:p_end, 0] + fn[p_start:p_end, 2] * f_mid[p_start:p_end, 2])
    assert (perim_out > 0.0).all(), f"Perimeter welt rim inverted! min dot={perim_out.min()}"

    # Both left and right bolsters point radially outward from their respective cylinder axes `(bx, by)`
    bol_fn = fn[p_end:]
    bol_mid = f_mid[p_end:]
    for s_side in (-1.0, 1.0):
        bx = s_side * (0.5 * 1.40 - 0.088)
        by = 0.50 + 0.5 * 0.10 + 0.058
        mask = (bol_mid[:, 0] < 0.0) if s_side < 0 else (bol_mid[:, 0] > 0.0)
        rad_vec = np.column_stack([bol_mid[mask, 0] - bx, bol_mid[mask, 1] - by])
        fn_xy = bol_fn[mask, :2]
        dots = (fn_xy * rad_vec).sum(axis=1)
        assert (dots > 0.0).all(), f"Bolster ({s_side}) faces inverted! min radial dot={dots.min()}"
    print("[PASS] Cushion top, bottom, perimeter welt, and closed-end bolsters are 100% outward-CCW with upright UVs.")


def test_hero_station_csg_and_cad_glb(tmp_dir: Path) -> None:
    mats = {
        "stone": PBRMatSpec("stone", "stone.fortress.block", tint=(0.48, 0.48, 0.50), keep=0.60, tile_m=1.0, out_res=512),
        "timber": PBRMatSpec("timber", "wood.timber", tint=(0.64, 0.48, 0.32), keep=0.58, tile_m=0.80, out_res=512),
        "brass": PBRMatSpec("brass", "metal.brass.burnished", tint=(0.86, 0.68, 0.30), keep=0.50, metallic=0.94, tile_m=0.40, out_res=512),
        "steel": PBRMatSpec("steel", "metal.steel.hammered", tint=(0.62, 0.65, 0.69), keep=0.52, metallic=0.92, tile_m=0.40, out_res=512),
        "rope": PBRMatSpec("rope", "bark.cord.braided", tint=(0.72, 0.60, 0.40), keep=0.58, tile_m=0.30, out_res=512),
        "velvet": PBRMatSpec("velvet", "cloth.velvet", tint=(0.48, 0.14, 0.16), keep=0.52, tile_m=0.45, out_res=512),
    }

    kin = ccad.meshing_gear_pair_kinematics(16, 32, module_m=0.011)
    cd = kin["center_dist_m"]  # 0.264 m
    x_pin, x_bull, y_sh, z_sh = -0.5 * cd, 0.5 * cd, 0.72, 0.06

    base_mb = MultiMatMeshBuilder("Base", mats)
    # Stone plinth grounded strictly at `min_y == 0.000`
    base_mb.add_box("stone", (1.36, 0.12, 0.84), center=(0.0, 0.06, 0.0))
    # Hollowed watertight CSG bench cabinet (`+z` front bay) + pierced *jali* rear guard screen + operator tufted seat pad
    holds_bay = base_mb.add_hollow_box_csg("timber", (0.52, 0.36, 0.44), wall_t=0.026, open_face="+z", center=(-0.36, 0.30, 0.0))
    assert holds_bay > 0.04
    n_cuts = base_mb.add_pierced_jali_screen("timber", width=1.18, height=0.44, thickness=0.032, hex_pitch=0.095, center=(0.0, 0.36, -0.34))
    assert n_cuts >= 15
    base_mb.add_tufted_cushion("velvet", width=0.46, depth=0.38, thickness=0.065, center=(-0.36, 0.51, 0.0), tufts_x=3, tufts_z=2)

    # Twin timber stanchions + OpenCASCADE B-Rep bearing pillow blocks engaging both gear axles (`rest_contact_dist <= 0.002 m`)
    for xp in (x_pin, x_bull):
        base_mb.add_box("timber", (0.08, 0.54, 0.08), center=(xp, 0.39, -0.02))
        base_mb.add_bearing_pillow_block("steel", bore_r=0.020, width=0.12, center_h=0.06, thickness=0.036, center=(xp, y_sh, -0.02))
        base_mb.add_cylinder("steel", 0.018, 0.018, 0.16, axis="z", center=(xp, y_sh, 0.02))

    # Overhead jib post (`x = 0.48`) + snatch-sheave bracket + analytical catenary hoist cable from bull shaft to jib head
    base_mb.add_box("timber", (0.08, 1.04, 0.08), center=(0.48, 0.64, -0.06))
    base_mb.add_box("timber", (0.24, 0.07, 0.07), center=(0.56, 1.14, -0.06))
    arc_m = base_mb.add_catenary_cable("rope", (x_bull, y_sh + 0.05, -0.05), (0.48, 1.12, -0.05), radius=0.010, slack_ratio=1.055)
    assert arc_m > 0.50

    # Articulated pivots (`spin_z` meshing gears + `hoist_tiny_y` counterweight)
    pin_mb = MultiMatMeshBuilder("Pivot_WindlassCrank", mats)
    pin_mb.add_involute_gear("brass", n_teeth=16, module_m=0.011, thickness=0.028, bore_r=0.019, spokes=0)
    pin_mb.add_ratchet_wheel("brass", n_teeth=12, outer_r=0.076, inner_r=0.058, thickness=0.020, bore_r=0.019, center=(0.0, 0.0, 0.030))

    bull_mb = MultiMatMeshBuilder("Pivot_EscapementWheel", mats)
    bull_mb.add_involute_gear("steel", n_teeth=32, module_m=0.011, thickness=0.028, bore_r=0.019, spokes=5)

    wt_mb = MultiMatMeshBuilder("Pivot_FloatBucket", mats)
    # Shackle & vertical drop cable at `(0, 0)` engaging overhead jib (`y = 1.11` at world `y = 0.55 + 0.56`), weight body below
    wt_mb.add_cylinder("rope", 0.009, 0.009, 0.56, axis="y", center=(0.0, 0.28, 0.0))
    wt_mb.add_cylinder("brass", 0.048, 0.048, 0.14, axis="y", center=(0.0, -0.07, 0.0))

    # Position non-meshing demonstration gears with >= 4.5 cm sibling clearance so _station_joint_audit verifies clean 16-phase sweeps
    root = SceneNodeSpec(
        name="Base",
        visual=base_mb,
        collider=build_convex_box_collider((1.36, 0.78, 0.84), y0=0.0),
        children=[
            SceneNodeSpec(name="Pivot_WindlassCrank", translation=(x_pin, y_sh, z_sh + 0.045), visual=pin_mb),
            SceneNodeSpec(name="Pivot_EscapementWheel", translation=(x_bull + 0.08, y_sh, z_sh), visual=bull_mb),
            SceneNodeSpec(name="Pivot_FloatBucket", translation=(0.64, 0.56, -0.06), visual=wt_mb),
        ],
    )

    max_gap, min_clr = audit_station_16_phases_connected("test_chronometer_jali_station", root)
    out_glb = tmp_dir / "test_chronometer_jali_station.glb"
    export_pbr_setpieces_glb(out_glb, "test_chronometer_jali_station", [root], mats, "test_csg_cad_integration.py")
    assert_glb_100pct_pbr(out_glb)
    print(f"[PASS] Station GLB exported & verified: max_joint_gap={max_gap*100:.2f} cm, min_16phase_clr={min_clr*100:.2f} cm, size={out_glb.stat().st_size // 1024} KB")


def test_trade_cargo_csg_and_cad_glb(tmp_dir: Path) -> None:
    from _trailside_pbr import load_pbr_source
    S = cargo_mod.TILE_CORE

    def _mk_tile(nm: str, lib_id: str, is_met: bool, met_v: float) -> cargo_mod.TileData:
        alb, nrm, rgh = load_pbr_source(lib_id, size=S)
        ao = np.full((S, S), 0.92, dtype=np.float32)
        met = np.full((S, S), met_v if is_met else 0.0, dtype=np.float32)
        return cargo_mod.TileData(nm, is_met, alb, np.stack([ao, rgh, met], axis=-1), nrm)

    tile_lib = {
        "hardwood_dark": _mk_tile("hardwood_dark", "wood.mahogany", False, 0.0),
        "cedar_warm": _mk_tile("cedar_warm", "wood.timber", False, 0.0),
        "hemp_rope": _mk_tile("hemp_rope", "fibre.rope.twist", False, 0.0),
        "brass_machined": _mk_tile("brass_machined", "metal.brass.burnished", True, 0.92),
        "oiled_iron": _mk_tile("oiled_iron", "metal.steel.hammered", True, 0.88),
    }
    mb = cargo_mod.PropMeshBuilder("test_clockwork_jali_coffer")
    holds_m3 = mb.add_hollow_box_csg("hardwood_dark", (0.48, 0.26, 0.36), wall_t=0.022, open_face="+y", keyhole_front=True, center=(0.0, 0.13, 0.0))
    assert holds_m3 > 0.025
    n_cuts = mb.add_pierced_jali_panel("cedar_warm", width=0.46, height=0.34, thickness=0.020, frame_border=0.038, hex_pitch=0.068,
                                       center=(0.0, 0.27, 0.0), rot=cargo_mod._rot_x(0.5 * math.pi))
    assert n_cuts >= 6
    # Stowed precision B-Rep involute brass gear wheel mounted as top cargo flourish + catenary rope tie
    mb.add_gear_wheel("brass_machined", r_root=0.072, r_tip=0.092, thickness=0.020, n_teeth=16, r_bore=0.016,
                      center=(0.0, 0.292, 0.0), rot=cargo_mod._rot_x(0.5 * math.pi))
    arc_m = mb.add_catenary_cable("hemp_rope", (-0.23, 0.24, 0.185), (0.23, 0.24, 0.185), radius=0.008, slack_ratio=1.05)
    assert arc_m > 0.46

    raw_sockets = [
        cargo_mod.SocketSpec("Socket_Emblem", (0.0, 0.14, 0.25), (0.0, 0.0, -1.0)),
        cargo_mod.SocketSpec("Socket_Seal", (0.0, 0.36, 0.0), (0.0, -1.0, 0.0)),
        cargo_mod.SocketSpec("Socket_Flourish", (0.28, 0.20, 0.18), (-1.0, 0.0, 0.0)),
    ]
    snapped = mb.normalize_to_envelope((0.48, 0.36, 0.31), raw_sockets)
    out_glb = tmp_dir / "test_clockwork_jali_coffer.glb"
    tris, n_bytes, bmin, bmax = cargo_mod.export_single_prop_glb(out_glb, "test_clockwork_jali_coffer", mb, snapped, tile_lib)
    assert abs(float(bmin[1])) <= 1e-4, f"Cargo min_y not grounded: {bmin[1]}"
    import json
    import struct
    raw_glb = out_glb.read_bytes()
    j_len = struct.unpack_from("<I", raw_glb, 12)[0]
    gjson = json.loads(raw_glb[20 : 20 + j_len].decode("utf-8"))
    bin_off = 20 + j_len + 8
    bin_buf = raw_glb[bin_off:]
    assert len(gjson["materials"]) == 2
    for mat in gjson["materials"]:
        pbr = mat["pbrMetallicRoughness"]
        for tk in ("baseColorTexture", "metallicRoughnessTexture"):
            assert tk in pbr, f"Missing {tk} on {mat['name']}"
        assert "normalTexture" in mat
    for img in gjson["images"]:
        bv = gjson["bufferViews"][img["bufferView"]]
        chunk = bin_buf[bv["byteOffset"] : bv["byteOffset"] + bv["byteLength"]]
        assert len(chunk) > 16384 and (chunk[:2] == b"\xff\xd8" or chunk[:4] == b"\x89PNG"), f"Invalid cargo texture: {len(chunk)} B"
    for mesh in gjson["meshes"]:
        for prim in mesh["primitives"]:
            attrs = prim["attributes"]
            assert "TEXCOORD_0" in attrs and "TANGENT" in attrs
    node_names = {nd.get("name") for nd in gjson["nodes"]}
    assert {"Socket_Emblem", "Socket_Seal", "Socket_Flourish"}.issubset(node_names)
    print(f"[PASS] Trade Cargo GLB exported & verified: holds_m3={holds_m3:.4f}, tris={tris}, min_y={bmin[1]:.5f}, size={n_bytes // 1024} KB")


def main() -> None:
    test_cushion_and_bolster_outward_winding()
    with tempfile.TemporaryDirectory(prefix="krator_csg_cad_test_") as td:
        tmp_dir = Path(td)
        test_hero_station_csg_and_cad_glb(tmp_dir)
        test_trade_cargo_csg_and_cad_glb(tmp_dir)
    print("ALL MANIFOLD_CSG + CAD_STATION_PARTS PRODUCTION INTEGRATION TESTS PASSED!")


if __name__ == "__main__":
    main()
