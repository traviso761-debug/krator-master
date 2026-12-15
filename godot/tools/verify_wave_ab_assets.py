#!/usr/bin/env python3
"""
godot/tools/verify_wave_ab_assets.py
Comprehensive binary `.glb` & `cargo_amounts.json` parity verifier for Wave A (Hero Stations)
and Wave B (Modular Trade Cargo + Multi-LOD Organic Relic), mirroring `godot/tests/xanadu_gold_stations_test.gd`
and `godot/tests/trade_goods_map_test.gd` directly on the compiled `.glb` files.
"""
from __future__ import annotations

import json
import math
import struct
import sys
from pathlib import Path
from typing import Any, Dict, List, Tuple

import numpy as np

TOOLS_DIR = Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parents[1]
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402
from _station_joint_audit import classify_pivot_mode  # noqa: E402


def parse_glb(path: Path) -> Tuple[Dict[str, Any], memoryview]:
    raw = path.read_bytes()
    magic, ver, _ = struct.unpack_from("<III", raw, 0)
    assert magic == 0x46546C67 and ver == 2, f"{path}: invalid GLB header"
    j_len, j_type = struct.unpack_from("<II", raw, 12)
    assert j_type == 0x4E4F534A
    doc = json.loads(raw[20 : 20 + j_len].decode("utf-8"))
    b_off = 20 + j_len
    if b_off + 8 <= len(raw):
        b_len, b_type = struct.unpack_from("<II", raw, b_off)
        assert b_type == 0x004E4942
        buf = memoryview(raw)[b_off + 8 : b_off + 8 + b_len]
    else:
        buf = memoryview(b"")
    return doc, buf


def read_accessor(doc: Dict[str, Any], buf: memoryview, acc_idx: int) -> np.ndarray:
    acc = doc["accessors"][acc_idx]
    bv = doc["bufferViews"][acc["bufferView"]]
    dt = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}[acc["componentType"]]
    cnt = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}[acc["type"]]
    off = bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
    stride = bv.get("byteStride", 0)
    item_sz = np.dtype(dt).itemsize * cnt
    if stride and stride != item_sz:
        chunk = np.frombuffer(buf, dtype=np.uint8, count=stride * acc["count"], offset=off).reshape(acc["count"], stride)[:, :item_sz]
        return np.frombuffer(np.ascontiguousarray(chunk).tobytes(), dtype=dt).reshape(acc["count"], cnt).copy()
    return np.frombuffer(buf, dtype=dt, count=acc["count"] * cnt, offset=off).reshape(acc["count"], cnt).copy()


def _quat_to_mat(q: List[float]) -> np.ndarray:
    x, y, z, w = float(q[0]), float(q[1]), float(q[2]), float(q[3])
    return np.array([
        [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
        [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
        [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)],
    ], dtype=np.float64)


def _node_local_mat(node: Dict[str, Any]) -> np.ndarray:
    if "matrix" in node:
        return np.asarray(node["matrix"], dtype=np.float64).reshape(4, 4).T
    M = np.eye(4, dtype=np.float64)
    r = _quat_to_mat(node.get("rotation", [0.0, 0.0, 0.0, 1.0]))
    s = np.asarray(node.get("scale", [1.0, 1.0, 1.0]), dtype=np.float64)
    M[:3, :3] = r * s[None, :]
    M[:3, 3] = np.asarray(node.get("translation", [0.0, 0.0, 0.0]), dtype=np.float64)
    return M


def inspect_glb_geometry(path: Path) -> Dict[str, Any]:
    doc, buf = parse_glb(path)
    nodes = doc.get("nodes", [])
    parents: Dict[int, int] = {}
    for idx, nd in enumerate(nodes):
        for ch in nd.get("children", []):
            parents[ch] = idx

    def world_mat(idx: int) -> np.ndarray:
        M = _node_local_mat(nodes[idx])
        cur = idx
        while cur in parents:
            cur = parents[cur]
            M = _node_local_mat(nodes[cur]) @ M
        return M

    vis_pts = []
    vis_tris = 0
    col_nodes = []
    piv_nodes = []
    all_names = [nd.get("name", "") for nd in nodes]

    for idx, nd in enumerate(nodes):
        nm = nd.get("name", "")
        is_col = nm.endswith("-convcolonly") or nm.endswith("-colonly")
        if is_col:
            col_nodes.append((idx, nm))
        if nm.startswith("Pivot_"):
            piv_nodes.append((idx, nm))
        if "mesh" in nd and not is_col:
            W = world_mat(idx)
            mesh = doc["meshes"][nd["mesh"]]
            for prim in mesh.get("primitives", []):
                pos = read_accessor(doc, buf, prim["attributes"]["POSITION"]).astype(np.float64)
                wpos = (pos @ W[:3, :3].T) + W[:3, 3]
                vis_pts.append(wpos)
                if "indices" in prim:
                    vis_tris += int(doc["accessors"][prim["indices"]]["count"]) // 3
                else:
                    vis_tris += len(pos) // 3

    # Verify zero colliders nested under any Pivot_*
    piv_set = {i for i, _ in piv_nodes}
    nested_cols = []
    for c_idx, c_nm in col_nodes:
        cur = c_idx
        while cur in parents:
            cur = parents[cur]
            if cur in piv_set or "Pivot" in nodes[cur].get("name", ""):
                nested_cols.append(c_nm)

    pts_all = np.vstack(vis_pts) if vis_pts else np.zeros((1, 3), dtype=np.float64)
    bmin = pts_all.min(axis=0)
    bmax = pts_all.max(axis=0)
    return {
        "doc": doc,
        "tris": vis_tris,
        "bmin": bmin,
        "bmax": bmax,
        "size": bmax - bmin,
        "center": 0.5 * (bmin + bmax),
        "names": set(all_names),
        "pivots": [nm for _, nm in piv_nodes],
        "colliders": [nm for _, nm in col_nodes],
        "nested_colliders": nested_cols,
    }


def verify_mm_library() -> None:
    print("1. Auditing 5 Material Maker 1.8 procedural PBR & RGBA decal sets...")
    lib_root = REPO_ROOT / "core" / "materials" / "library"
    expected = [
        ("metal.damascus.forged", False),
        ("metal.bronze.clockwork", False),
        ("wood.oak.coopered", False),
        ("ceramic.celadon.glazed", False),
        ("decal.workshop.wear", True),
    ]
    for lid, want_cutout in expected:
        d = lib_root / lid
        meta = json.loads((d / "meta.json").read_text(encoding="utf-8"))
        alb_fn = meta["maps"]["map"]
        assert (d / alb_fn).stat().st_size > 2048, f"{lid}: missing/stub {alb_fn}"
        assert (d / "normal.jpg").stat().st_size > 2048, f"{lid}: missing/stub normal.jpg"
        assert (d / "roughness.png").stat().st_size > 2048, f"{lid}: missing/stub roughness.png"
        assert (d / "metallic.png").stat().st_size > 512, f"{lid}: missing/stub metallic.png"
        assert bool(meta["processing"]["stats"]["has_cutout_alpha"]) == want_cutout, f"{lid}: cutout mismatch"
        print(f"   [PASS] {lid:<26} ({alb_fn}, size={meta['processing']['stats']['size']}, cutout={want_cutout})")


def verify_wave_a_stations() -> List[Dict[str, Any]]:
    print("\n2. Auditing 10 Upgraded Wave A Mechanical Hero Stations (xanadu_gold_stations_test.gd parity)...")
    gold_expected = {
        "xau_stamp_battery_rig": (
            {"Pivot_CamShaft": "spin_x", "Pivot_Stamp_0": "cam_stamp", "Pivot_Stamp_3": "cam_stamp",
             "Pivot_Stamp_1": "cam_stamp", "Pivot_Stamp_4": "cam_stamp", "Pivot_Stamp_2": "cam_stamp",
             "Pivot_WaterWheel": "spin_z"},
            ["Socket_OreFeed", "Socket_PulpOut"],
        ),
        "xau_horse_whim_hoist": (
            {"Pivot_WhimDrum": "spin_y", "Pivot_HeadSheave": "spin_x", "Pivot_Kibble": "hoist_y"},
            ["Socket_Draught"],
        ),
        "xau_rag_and_chain_pump": (
            {"Pivot_CrankWheel": "spin_x", "Pivot_Chain": "hoist_y"},
            [],
        ),
        "xau_mint_rolling_mill": (
            {"Pivot_Roller_Top": "spin_x", "Pivot_Roller_Bottom": "spin_x", "Pivot_CrankWheel": "spin_x"},
            [],
        ),
        "xau_mint_blank_cutter": (
            {"Pivot_PressLever": "press_bar_y", "Pivot_Punch": "platen_drop_y"},
            [],
        ),
        "xau_mint_annealing_furnace": (
            {"Pivot_Tray": "slide_z", "Pivot_FurnaceDoor": "door_osc_y"},
            ["Socket_EmberGlow"],
        ),
    }
    guild_expected = {
        "xg_prayer_wheel_lathe_rig": {"Pivot_DrumMandrel": "spin_x", "Pivot_Flywheel": "spin_x", "Pivot_Treadle": "lever_osc_x"},
        "xg_cacao_press_rig": {"Pivot_PullBar": "press_bar_y", "Pivot_PlatenBlock": "platen_drop_y"},
    }

    summary = []
    for sid, (want_pivs, want_socks) in gold_expected.items():
        p = REPO_ROOT / "godot" / "data" / "stations" / "xanadu_gold" / f"{sid}.glb"
        assert_glb_100pct_pbr(p)
        info = inspect_glb_geometry(p)
        assert abs(float(info["bmin"][1])) <= 0.01, f"{sid}: ungrounded min_y={info['bmin'][1]}"
        assert len(info["colliders"]) >= 1 and not info["nested_colliders"], f"{sid}: collider failure"
        assert set(info["pivots"]) == set(want_pivs.keys()), f"{sid}: pivots {info['pivots']} != {list(want_pivs)}"
        for pnm, wmode in want_pivs.items():
            assert classify_pivot_mode(pnm) == wmode, f"{sid}/{pnm}: mode {classify_pivot_mode(pnm)} != {wmode}"
        for sk in want_socks + ["Op_0", "Anchor_Player"]:
            assert sk in info["names"], f"{sid}: missing node {sk}"
        summary.append({"id": sid, "path": p.relative_to(REPO_ROOT).as_posix(), "tris": info["tris"], "kb": round(p.stat().st_size / 1024.0, 1)})
        print(f"   [PASS] {sid:<34} | {info['tris']:6d} tris | pivots={len(info['pivots'])} | min_y={info['bmin'][1]:+.4f} m")

    for sid, want_pivs in guild_expected.items():
        p = REPO_ROOT / "godot" / "data" / "stations" / "xanadu_guilds" / f"{sid}.glb"
        assert_glb_100pct_pbr(p)
        info = inspect_glb_geometry(p)
        assert abs(float(info["bmin"][1])) <= 0.01, f"{sid}: ungrounded min_y={info['bmin'][1]}"
        assert len(info["colliders"]) >= 1 and not info["nested_colliders"], f"{sid}: collider failure"
        assert set(info["pivots"]) == set(want_pivs.keys()), f"{sid}: pivots {info['pivots']} != {list(want_pivs)}"
        for sk in ["Op_0", "Anchor_Player"]:
            assert sk in info["names"], f"{sid}: missing node {sk}"
        summary.append({"id": sid, "path": p.relative_to(REPO_ROOT).as_posix(), "tris": info["tris"], "kb": round(p.stat().st_size / 1024.0, 1)})
        print(f"   [PASS] {sid:<34} | {info['tris']:6d} tris | pivots={len(info['pivots'])} | min_y={info['bmin'][1]:+.4f} m")

    hero_Atlas_checks = [
        ("gihon_qud_coin_press", REPO_ROOT / "godot" / "data" / "xanadu" / "gihon_qud_coin_press.glb", ["FlyBarPivot", "ScrewRamNode"]),
        ("longsong_hall_of_hours_clocks", REPO_ROOT / "godot" / "data" / "oidong" / "longsong_hall_of_hours_clocks.glb",
         ["CelestialGlobePivot", "EscapementWaterWheelPivot", "HourJackTrackPivot", "VernierDriftDialPivot"]),
    ]
    for sid, p, req_nodes in hero_Atlas_checks:
        info = inspect_glb_geometry(p)
        doc_h = info["doc"]
        atlas_mats = [
            m for m in doc_h.get("materials", [])
            if m.get("alphaMode", "OPAQUE") == "OPAQUE" and "emissiveFactor" not in m
        ]
        assert len(atlas_mats) >= 2, f"{sid}: expected >= 2 opaque PBR atlas materials"
        for m in atlas_mats:
            pbr = m.get("pbrMetallicRoughness", {})
            assert "baseColorTexture" in pbr and "metallicRoughnessTexture" in pbr and "normalTexture" in m, f"{sid}: {m.get('name')} missing 3-map PBR"
        assert 8000 <= info["tris"] <= 28000, f"{sid}: tris={info['tris']} outside [8000, 28000]"
        assert p.stat().st_size <= int(2.50 * 1024 * 1024), f"{sid}: exceeds 2.50 MiB"
        assert abs(float(info["bmin"][1])) <= 0.03, f"{sid}: min_y={info['bmin'][1]}"
        assert len(info["colliders"]) >= 1 and not info["nested_colliders"], f"{sid}: collider failure"
        for rn in req_nodes:
            assert rn in info["names"], f"{sid}: missing articulated node {rn}"
        summary.append({"id": sid, "path": p.relative_to(REPO_ROOT).as_posix(), "tris": info["tris"], "kb": round(p.stat().st_size / 1024.0, 1)})
        print(f"   [PASS] {sid:<34} | {info['tris']:6d} tris | nodes={len(req_nodes)} | min_y={info['bmin'][1]:+.4f} m")

    return summary


def verify_wave_b_cargo_and_relics() -> List[Dict[str, Any]]:
    print("\n3. Auditing Wave B Rebuilt Trade Cargo (T4, T5, T7) & Multi-LOD Organic Relic (trade_goods_map_test.gd parity)...")
    import trade_goods_t4 as T4
    import trade_goods_t5 as T5
    import trade_goods_t7 as T7

    trade_dir = REPO_ROOT / "godot" / "data" / "props" / "trade"
    amounts = json.loads((trade_dir / "cargo_amounts.json").read_text(encoding="utf-8"))

    long_limits: Dict[str, Tuple[float, float]] = {}
    for mod in (T4, T5, T7):
        long_limits.update(getattr(mod, "LONG", {}))

    req_sockets = {"Socket_Emblem_Front", "Socket_Seal_Top", "Socket_Flourish_Tie"}
    all_props: List[Tuple[str, bool]] = []
    for mod in (T4, T5, T7):
        for pid in mod.GOODS.values():
            all_props.append((pid, True))
        for pid in getattr(mod, "TWINS", {}).keys():
            all_props.append((pid, False))
        for pid in getattr(mod, "PROPS", []):
            all_props.append((pid, False))

    summary = []
    for pid, check_cart_grid in all_props:
        p = trade_dir / f"{pid}.glb"
        assert p.is_file(), f"Missing trade cargo GLB: {p}"
        assert_glb_100pct_pbr(p)
        info = inspect_glb_geometry(p)
        assert 160 <= info["tris"] <= 2400, f"{pid}: tris={info['tris']} outside [160, 2400]"
        assert abs(float(info["bmin"][1])) <= 0.001, f"{pid}: min_y={info['bmin'][1]} > 1 mm"
        assert abs(float(info["center"][0])) <= 0.002 and abs(float(info["center"][2])) <= 0.002, f"{pid}: off-center XZ {info['center']}"
        miss_sk = req_sockets - info["names"]
        assert not miss_sk, f"{pid}: missing packaging sockets {miss_sk}"

        sx, sy, sz = float(info["size"][0]), float(info["size"][1]), float(info["size"][2])
        if pid in long_limits:
            lim_l, lim_h = long_limits[pid]
            assert max(sx, sz) <= lim_l + 0.005 and sy <= lim_h + 0.005, f"{pid}: exceeds LONG {long_limits[pid]} got {(sx, sy, sz)}"
        elif check_cart_grid:
            assert 0.315 <= max(sx, sz) <= 0.625 and 0.215 <= sy <= 0.525, f"{pid}: outside cart-bed grid got {(sx, sy, sz)}"
        summary.append({"id": pid, "tris": info["tris"], "kb": round(p.stat().st_size / 1024.0, 1)})

    # Specific trade_goods_map_test.gd bullion & non-cargo prop invariants
    bar_rule = amounts["props"]["xau_bullion_bar_stack"]
    assert bar_rule["mode"] == "stack" and len(bar_rule["slots"]) == 36 and abs(float(bar_rule["piece_kg"][0]) - 1.0) < 0.01
    chest_rule = amounts["props"]["xau_bullion_chest_sealed"]
    assert float(chest_rule["holds_m3"]) >= 0.003 and abs(float(chest_rule["holds_kg"]) - 40.0) < 0.01
    for non_cargo in ("xau_gold_leaf_packet_crate", "xau_gold_thread_spool_case"):
        assert non_cargo not in amounts["props"], f"{non_cargo} must not have an amount rule in cargo_amounts.json"
    print(f"   [PASS] All {len(all_props)} rebuilt T4/T5/T7 trade cargo GLBs passed 1K PBR, [160..2400] tris, min_y=0, sockets & cargo_amounts.json checks!")

    # Verify multi-LOD organic relic pair (`kimr_carved_mammoth_totem_lod0.glb` & `_lod1.glb`)
    lod_tris = {}
    for sfx in ("lod0", "lod1"):
        pid = f"kimr_carved_mammoth_totem_{sfx}"
        p = trade_dir / f"{pid}.glb"
        assert_glb_100pct_pbr(p)
        info = inspect_glb_geometry(p)
        assert 160 <= info["tris"] <= 2400, f"{pid}: tris={info['tris']} outside [160, 2400]"
        assert abs(float(info["bmin"][1])) <= 0.001, f"{pid}: min_y={info['bmin'][1]}"
        assert not (req_sockets - info["names"]), f"{pid}: missing sockets"
        for mat in info["doc"].get("materials", []):
            mf = float(mat.get("pbrMetallicRoughness", {}).get("metallicFactor", 1.0))
            assert mf == 0.0, f"{pid}: Kimr cultural taboo violated (metallicFactor={mf} != 0.0)"
        lod_tris[sfx] = info["tris"]
        print(f"   [PASS] {pid:<34} | {info['tris']:6d} tris | metallicFactor=0.00 | min_y={info['bmin'][1]:+.4f} m")
    assert lod_tris["lod1"] < lod_tris["lod0"] * 0.70, f"LOD1 ({lod_tris['lod1']}) not < 70% of LOD0 ({lod_tris['lod0']})"
    return summary


def main() -> None:
    verify_mm_library()
    st_sum = verify_wave_a_stations()
    cg_sum = verify_wave_b_cargo_and_relics()
    print(f"\nALL WAVE A ({len(st_sum)} hero stations) + WAVE B ({len(cg_sum)} cargo props + 2 organic relic LODs) VERIFICATIONS PASSED!")


if __name__ == "__main__":
    main()
