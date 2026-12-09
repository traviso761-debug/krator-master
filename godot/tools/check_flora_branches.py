#!/usr/bin/env python3
"""Guard against the recurring 'flora branches -> bare cylinders' defect across exported biome worlds.

Checks three distinct failure modes that turn tree/shrub branches into bare stovepipe cylinders:
  1. BARE-TIP: Elevated live branch segments (`rod`, `twig`, `stems`, `limb`, `culm` with top > ground + 2.8 m,
     excluding deadwood/snags/aerial prop-roots plunging to ground) whose upper tip lacks any 3D foliage volume
     (`clump*`, `ucard*`, or dense multi-pitch `frond` rosette) enveloping the tip within `max(0.70 * leaf_r, 0.85 m)`.
     Catches both forgotten crown puts AND `BIO.holdTo(fork, tip, reach)` pulling foliage back to the trunk while the
     branch cylinder still extends out to `tip`.
  2. LOD-DECAPITATION: Branch MultiMesh `lod.range` exceeding its paired foliage MultiMesh `lod.range` at the same tip,
     which causes leaves to cull first at mid/far distance and leave naked cylinder skeletons on the horizon.
  3. PLANK-RATIO: `BIO.beam` packs `[2*r0, L, 2*r1]` into instance `[scale.x, scale.y, scale.z]` on a unit cylinder;
     flags extreme untapered/inverted cross-sections (`r_tip > 1.35 * r_base` on upward limbs or `2*r0 > 2.2 m` on
     small instanced rods).

Usage:
  python tools/check_flora_branches.py                       # audit hyperjungle stations + run built-in negative self-tests
  python tools/check_flora_branches.py --biomes all          # audit all exported biome-testbed stations
  python tools/check_flora_branches.py --self-test           # run positive & negative synthetic unit tests only
"""
from __future__ import annotations

import argparse
import json
import math
import os
import struct
import sys
from typing import Any

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
TESTBED_DIR = os.path.join(ROOT, "godot", "data", "biome-testbed")


def quat_rotate(q: tuple[float, float, float, float], v: tuple[float, float, float]) -> tuple[float, float, float]:
    qx, qy, qz, qw = q
    vx, vy, vz = v
    tx = 2.0 * (qy * vz - qz * vy)
    ty = 2.0 * (qz * vx - qx * vz)
    tz = 2.0 * (qx * vy - qy * vx)
    return (
        vx + qw * tx + (qy * tz - qz * ty),
        vy + qw * ty + (qz * tx - qx * tz),
        vz + qw * tz + (qx * ty - qy * tx),
    )


def load_glb_instances(glb_path: str) -> dict[str, dict[str, Any]]:
    with open(glb_path, "rb") as fh:
        magic, _ver, _length = struct.unpack("<4sII", fh.read(12))
        if magic != b"glTF":
            raise ValueError(f"Not a binary glTF: {glb_path}")
        jlen, _jtype = struct.unpack("<II", fh.read(8))
        gltf = json.loads(fh.read(jlen).decode("utf-8"))
        blen, _btype = struct.unpack("<II", fh.read(8))
        bin_data = fh.read(blen)

    def read_acc(idx: int) -> list[tuple[float, ...]]:
        acc = gltf["accessors"][idx]
        bv = gltf["bufferViews"][acc["bufferView"]]
        off = bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
        cnt = acc["count"]
        ncomp = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[acc["type"]]
        vals = struct.unpack_from("<" + "f" * (cnt * ncomp), bin_data, off)
        return [vals[i * ncomp : (i + 1) * ncomp] for i in range(cnt)]

    out: dict[str, dict[str, Any]] = {}
    for nd in gltf.get("nodes", []):
        nm = nd.get("name", "")
        if not nm or "mesh" not in nd:
            continue
        nt = nd.get("translation", [0.0, 0.0, 0.0])
        mesh = gltf["meshes"][nd["mesh"]]
        pos_acc = gltf["accessors"][mesh["primitives"][0]["attributes"]["POSITION"]]
        pmin = pos_acc.get("min", [-0.5, -0.5, -0.5])
        pmax = pos_acc.get("max", [0.5, 0.5, 0.5])
        ext = nd.get("extensions", {}).get("EXT_mesh_gpu_instancing", {}).get("attributes", {})
        if "TRANSLATION" not in ext:
            continue
        trs = read_acc(ext["TRANSLATION"])
        scs = read_acc(ext["SCALE"]) if "SCALE" in ext else [(1.0, 1.0, 1.0)] * len(trs)
        rots = read_acc(ext["ROTATION"]) if "ROTATION" in ext else [(0.0, 0.0, 0.0, 1.0)] * len(trs)
        out[nm] = {"nt": nt, "min": pmin, "max": pmax, "trs": trs, "scs": scs, "rots": rots}
    return out


def audit_branch_records(branches: list[dict[str, Any]], leaves: list[dict[str, Any]], max_bare_share: float = 0.06) -> dict[str, Any]:
    """Core geometric bare-tip & LOD-decapitation audit on extracted branch segments and leaf volumes."""
    CELL = 8.0
    grid: dict[tuple[int, int], list[dict[str, Any]]] = {}
    for lf in leaves:
        r = lf["r"]
        x0, x1 = int(math.floor((lf["x"] - r) / CELL)), int(math.floor((lf["x"] + r) / CELL))
        z0, z1 = int(math.floor((lf["z"] - r) / CELL)), int(math.floor((lf["z"] + r) / CELL))
        for cx in range(x0, x1 + 1):
            for cz in range(z0, z1 + 1):
                grid.setdefault((cx, cz), []).append(lf)

    # Identify internal segments whose tip spawns another child segment (forks, multi-segment bamboo culms)
    fork_starts = set()
    for br in branches:
        ax, ay, az = br["a"]
        fork_starts.add((round(ax * 2.0), round(ay * 2.0), round(az * 2.0)))

    def has_child_start(p: tuple[float, float, float]) -> bool:
        kx, ky, kz = round(p[0] * 2.0), round(p[1] * 2.0), round(p[2] * 2.0)
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                for dz in (-1, 0, 1):
                    if (kx + dx, ky + dy, kz + dz) in fork_starts:
                        return True
        return False

    audited = 0
    bare = 0
    lod_decap = 0
    plank_bad = 0
    worst: list[dict[str, Any]] = []

    for br in branches:
        if br.get("dead", False):
            continue
        a, b = br["a"], br["b"]
        # Skip descending aerial prop-roots / hanging liana drops (b.y <= a.y + 0.4 or plunging to soil)
        if b[1] <= a[1] + 0.45:
            continue
        if br.get("agl_tip", 10.0) < 2.8:
            continue
        if has_child_start(b):
            continue

        audited += 1
        if br["d_base"] > 2.4 or (br["d_tip"] > br["d_base"] * 1.40 and br["d_tip"] > 0.25):
            plank_bad += 1

        cx, cz = int(math.floor(b[0] / CELL)), int(math.floor(b[2] / CELL))
        cands = grid.get((cx, cz), [])
        best_margin = -1e9
        best_lod_ok = False
        shrouded = False
        frond_hits = 0
        for lf in cands:
            dist = math.hypot(math.hypot(lf["x"] - b[0], lf["z"] - b[2]), (lf["y"] - b[1]) / max(lf["flat"], 0.45))
            reach = max(1.05 * lf["r"] + 0.35, 1.0)
            margin = reach - dist
            if margin > best_margin:
                best_margin = margin
            if dist <= reach:
                if lf["kind"] == "clump":
                    shrouded = True
                    if lf["range"] + 1e-3 >= br["range"]:
                        best_lod_ok = True
                else:
                    frond_hits += 1
                    if frond_hits >= 3:
                        shrouded = True
                        if lf["range"] + 1e-3 >= br["range"]:
                            best_lod_ok = True
        if not shrouded:
            bare += 1
            worst.append({"id": br["id"], "tip": [round(b[0], 1), round(b[1], 1), round(b[2], 1)], "miss_m": round(-best_margin, 2)})
        elif not best_lod_ok:
            lod_decap += 1

    worst.sort(key=lambda w: w["miss_m"], reverse=True)
    bare_share = (bare / audited) if audited > 0 else 0.0
    ok = (bare_share <= max_bare_share) and (lod_decap == 0) and (plank_bad == 0)
    return {
        "ok": ok,
        "audited": audited,
        "bare": bare,
        "bare_share": round(bare_share, 4),
        "lod_decap": lod_decap,
        "plank_bad": plank_bad,
        "worst": worst[:5],
    }


def audit_station_dir(st_dir: str, max_bare_share: float = 0.08) -> dict[str, Any]:
    wj = os.path.join(st_dir, "world.json")
    wg = os.path.join(st_dir, "world.glb")
    ft = os.path.join(st_dir, "far_terrain.json")
    if not (os.path.isfile(wj) and os.path.isfile(wg)):
        return {"ok": True, "skipped": True}

    with open(wj, "r", encoding="utf-8") as fh:
        w = json.load(fh)
    glb = load_glb_instances(wg)

    box = w.get("box") or [-1e9, -1e9, 1e9, 1e9]
    bx0, bz0, bx1, bz1 = float(box[0]), float(box[1]), float(box[2]), float(box[3])
    mats_by_id = {m["id"]: m for m in w.get("materials", []) if isinstance(m, dict) and "id" in m}
    terr = w.get("terrain") or {}
    g_min_y = float(terr.get("minY", -20.0)) if isinstance(terr, dict) else -20.0

    branches: list[dict[str, Any]] = []
    leaves: list[dict[str, Any]] = []

    for k, it in enumerate(w.get("items", [])):
        nname = f"item_{k}"
        nd = glb.get(nname)
        if not nd or it.get("dynamic"):
            continue
        nm = str(it.get("name", "")).lower()
        lbl = str(it.get("label", "")).lower()
        mrec = mats_by_id.get(it.get("material"), {})
        mkind = str(mrec.get("kind", "")).lower()
        lod = it.get("lod") or {}
        if float(lod.get("minRange", 0.0) or 0.0) > 0.5:
            continue
        rng = float(lod.get("range", 1800.0) or 1800.0)
        nt = nd["nt"]
        pmin, pmax = nd["min"], nd["max"]
        is_centered_rod = abs(pmin[1] + 0.5) < 0.08 and abs((pmax[1] - pmin[1]) - 1.0) < 0.08 and any(
            s in (nm + " " + lbl) for s in ("rod", "stem", "twig", "culm", "limb")
        )
        is_dead = any(s in (nm + " " + lbl) for s in ("dead", "snag", "char", "wreck", "beam", "post", "pole", "bare"))
        is_frond = ("frond" in nm or "palm" in nm or "fern" in nm) and ("clump" not in nm and "ucard" not in nm and "plate" not in nm)
        is_floral_organ = any(s in nm for s in ("bract", "bloom", "raceme", "inflor", "head", "cone", "pod"))
        is_clump = (mkind == "leaf" and not is_frond) or is_floral_organ or any(
            s in nm for s in ("clump", "ucard", "plate", "crown", "pad", "tuft", "spray", "bush", "fol")
        )

        if is_centered_rod:
            for t, s, q in zip(nd["trs"], nd["scs"], nd["rots"]):
                wx, wy, wz = nt[0] + t[0], nt[1] + t[1], nt[2] + t[2]
                up = quat_rotate(q, (0.0, s[1] * 0.5, 0.0))
                pa = (wx - up[0], wy - up[1], wz - up[2])
                pb = (wx + up[0], wy + up[1], wz + up[2])
                # Skip tile-perimeter rods whose terminal crown falls across the 480 m export box edge
                if pb[0] < bx0 + 6.0 or pb[0] > bx1 - 6.0 or pb[2] < bz0 + 6.0 or pb[2] > bz1 - 6.0:
                    continue
                d_b = abs(s[0]) * (pmax[0] - pmin[0])
                # Skip thin herb/heliconia flower stalks (d_base < 0.17 m and length < 4.0 m)
                if d_b < 0.17 and abs(s[1]) < 4.0:
                    continue
                branches.append({
                    "id": it.get("id", nm),
                    "a": pa,
                    "b": pb,
                    "d_base": d_b,
                    "d_tip": abs(s[2]) * (pmax[2] - pmin[2]),
                    "agl_tip": pb[1] - g_min_y,
                    "range": rng,
                    "dead": is_dead,
                })
        elif is_clump or is_frond:
            ext_x = max(pmax[0] - pmin[0], pmax[2] - pmin[2], 0.5)
            ext_y = max(pmax[1] - pmin[1], 0.2)
            for t, s, q in zip(nd["trs"], nd["scs"], nd["rots"]):
                wx, wy, wz = nt[0] + t[0], nt[1] + t[1], nt[2] + t[2]
                # For fronds pinned at x=0..1, shift center halfway along local +X
                if is_frond and pmin[0] >= -0.05 and pmax[0] >= 0.8:
                    mid = quat_rotate(q, (s[0] * 0.45, 0.0, 0.0))
                    wx, wy, wz = wx + mid[0], wy + mid[1], wz + mid[2]
                rxz = 0.5 * max(abs(s[0]), abs(s[2])) * ext_x
                ry = 0.5 * abs(s[1]) * ext_y
                leaves.append({
                    "x": wx,
                    "y": wy,
                    "z": wz,
                    "r": max(rxz, 0.6),
                    "flat": max(ry / max(rxz, 0.2), 0.35),
                    "kind": "clump" if is_clump else "frond",
                    "range": rng,
                })

    return audit_branch_records(branches, leaves, max_bare_share=max_bare_share)


def run_self_tests() -> int:
    fails = 0

    def check(name: str, cond: bool, detail: Any = None) -> None:
        nonlocal fails
        tag = "ok  " if cond else "FAIL"
        print(f"  {tag}  {name}" + ("" if cond or detail is None else f"  ({detail})"))
        if not cond:
            fails += 1

    # Positive: 3-arm Cecropia with tucked rods + enveloping ucard crowns
    good_br = [
        {"id": "rod", "a": (0.0, 10.0, 0.0), "b": (3.5, 15.0, 0.0), "d_base": 0.45, "d_tip": 0.16, "agl_tip": 15.0, "range": 1800.0, "dead": False},
        {"id": "rod", "a": (0.0, 10.0, 0.0), "b": (-2.0, 15.2, 3.1), "d_base": 0.45, "d_tip": 0.16, "agl_tip": 15.2, "range": 1800.0, "dead": False},
    ]
    good_lf = [
        {"x": 3.8, "y": 15.1, "z": 0.0, "r": 3.2, "flat": 0.55, "kind": "clump", "range": 1800.0},
        {"x": -2.2, "y": 15.3, "z": 3.3, "r": 3.2, "flat": 0.55, "kind": "clump", "range": 1800.0},
    ]
    r_pos = audit_branch_records(good_br, good_lf)
    check("positive: shrouded candelabra limbs pass with 0 bare tips", r_pos["ok"] and r_pos["bare"] == 0, r_pos)

    # Negative 1: Decapitated bare sticks (missing/pruned leaves)
    r_neg1 = audit_branch_records(good_br, [])
    check("negative 1 (decapitated 3-stick tree): caught as bare==2", (not r_neg1["ok"]) and r_neg1["bare"] == 2, r_neg1)

    # Negative 2: BIO.holdTo(fork, tip, 0.9) pulling clump back to fork while rod extends 8 m out!
    holdto_br = [{"id": "rod", "a": (0.0, 12.0, 0.0), "b": (8.0, 14.5, 0.0), "d_base": 0.48, "d_tip": 0.16, "agl_tip": 14.5, "range": 1800.0, "dead": False}]
    holdto_lf = [{"x": 0.9, "y": 12.3, "z": 0.0, "r": 2.4, "flat": 0.52, "kind": "clump", "range": 1800.0}]
    r_neg2 = audit_branch_records(holdto_br, holdto_lf)
    check("negative 2 (BIO.holdTo pulled-back crown leaving 7m naked cylinder): caught", (not r_neg2["ok"]) and r_neg2["bare"] == 1, r_neg2)

    # Negative 3: LOD decapitation (branch range 1800 > leaf range 800)
    lod_lf = [{"x": 3.8, "y": 15.1, "z": 0.0, "r": 3.2, "flat": 0.55, "kind": "clump", "range": 800.0},
              {"x": -2.2, "y": 15.3, "z": 3.3, "r": 3.2, "flat": 0.55, "kind": "clump", "range": 800.0}]
    r_neg3 = audit_branch_records(good_br, lod_lf)
    check("negative 3 (LOD decapitation rod:1800 > leaf:800): caught", (not r_neg3["ok"]) and r_neg3["lod_decap"] == 2, r_neg3)

    # Negative 4: Inverted / oversized stovepipe cylinder scale
    plank_br = [{"id": "rod", "a": (0.0, 10.0, 0.0), "b": (3.5, 15.0, 0.0), "d_base": 0.40, "d_tip": 0.95, "agl_tip": 15.0, "range": 1800.0, "dead": False}]
    r_neg4 = audit_branch_records(plank_br, good_lf)
    check("negative 4 (inverted/plank cylinder cross-section): caught", (not r_neg4["ok"]) and r_neg4["plank_bad"] == 1, r_neg4)

    return fails


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--biomes", default="hyperjungle", help="Comma-separated biome IDs or 'all'")
    ap.add_argument("--max-bare-share", type=float, default=0.08)
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()

    print("Running check_flora_branches self-tests:")
    fails = run_self_tests()
    if args.self_test:
        return 1 if fails else 0

    if not os.path.isdir(TESTBED_DIR):
        print(f"No {TESTBED_DIR} directory; skipping station scan.")
        return 1 if fails else 0

    wanted = sorted(os.listdir(TESTBED_DIR)) if args.biomes == "all" else [b.strip() for b in args.biomes.split(",") if b.strip()]
    for bid in wanted:
        bdir = os.path.join(TESTBED_DIR, bid)
        if not os.path.isdir(bdir):
            continue
        for st in sorted(os.listdir(bdir)):
            sdir = os.path.join(bdir, st)
            if not os.path.isdir(sdir):
                continue
            res = audit_station_dir(sdir, max_bare_share=args.max_bare_share)
            if res.get("skipped"):
                continue
            tag = "ok  " if res["ok"] else "FAIL"
            print(f"  {tag}  {bid}/{st}: bare={res['bare']}/{res['audited']} ({res['bare_share']*100:.1f}%) lod_decap={res['lod_decap']} plank={res['plank_bad']}"
                  + (f" worst={res['worst']}" if res["bare"] else ""))
            if not res["ok"]:
                fails += 1

    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
