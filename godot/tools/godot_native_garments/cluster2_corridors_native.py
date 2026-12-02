#!/usr/bin/env python3
"""Wave W7 — Cluster 2 Caravaneers, Dasri, East Abyss/Tabisti/Reed-Lake & Coyotes 1K PBR Fits,
6 Heroes/PCs & 38 Hand Props Builder (`godot/tools/godot_native_garments/cluster2_corridors_native.py`).

Compiles all 336 M+F 1K PBR garments (`168 M + 168 F`) and 38 sculpted 1K PBR hand props via
`ProcessPoolExecutor(max_workers=6)` and emits ONLY the isolated overlay manifest:
    `godot/tools/godot_native_garments/out/z_cluster2_corridors_manifest.json`

HARD ISOLATION GUARANTEE:
  - Does NOT run `merge_native_overlay.py`
  - Does NOT write to `kit_godot_native.json`, `godot_native_peoples.json`, `godot_native_props.json`,
    `props.json`, `peoples.json`, `player_avatar.gd`, `comments.json`, or `base_godot_native.gshapes.bin`!
"""
from __future__ import annotations

import os

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

from concurrent.futures import ProcessPoolExecutor, as_completed
import copy
from decimal import Decimal, ROUND_HALF_UP
import json
import sys
import time
from pathlib import Path
from typing import Any, Dict, List, Sequence

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_MANIFEST_DIR = HERE / "out"

for _p in (str(HERE), str(CHAR_TOOLS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import arms_wardrobe_lib as lib  # noqa: E402
import compiler as gnat  # noqa: E402
import glbio  # noqa: E402
from garments.core import set_body  # noqa: E402

import _c2_props_pbr as c2p  # noqa: E402
import _c2_caravaneers as c2car  # noqa: E402
import _c2_cultures_heroes as c2ch  # noqa: E402


def run_garment_shard(shard_id: str) -> Dict[str, Any]:
    """Compile one of 6 disjoint M/F garment shards inside a `ProcessPoolExecutor(max_workers=6)` worker."""
    t_sh = time.perf_counter()
    with lib.cultural_motif_scope(c2p.C2_HEX, c2p.C2_PATTERNS, custom_fn=c2p.custom_c2_motif), c2p.c2_pbr_hook():
        if shard_id == "car_m":
            set_body("mpfb_male")
            items = c2car.build_catch_caravaneers_12_for_sex("m") + c2car.build_dalil_hero_for_sex("m")
        elif shard_id == "car_f":
            set_body("mpfb_female")
            items = c2car.build_catch_caravaneers_12_for_sex("f") + c2car.build_dalil_hero_for_sex("f")
        elif shard_id == "dasri_coy_m":
            set_body("mpfb_male")
            items = c2ch.build_dasri_new_and_hero_for_sex("m") + c2ch.build_coyote_new_and_heroes_for_sex("m")
        elif shard_id == "dasri_coy_f":
            set_body("mpfb_female")
            items = c2ch.build_dasri_new_and_hero_for_sex("f") + c2ch.build_coyote_new_and_heroes_for_sex("f")
        elif shard_id == "tab_m":
            set_body("mpfb_male")
            items = c2ch.build_tabisti_new_and_heroes_for_sex("m")
        elif shard_id == "tab_f":
            set_body("mpfb_female")
            items = c2ch.build_tabisti_new_and_heroes_for_sex("f")
        else:
            raise ValueError(f"Unknown shard_id={shard_id!r}")
    return {"shard_id": shard_id, "items": items, "elapsed": round(time.perf_counter() - t_sh, 2)}


def verify_manifest_and_merge_dryrun(
    manifest_path: Path,
    props_list: Sequence[Dict[str, Any]],
    male_items: Sequence[Dict[str, Any]],
    female_items: Sequence[Dict[str, Any]],
) -> None:
    """Verify 100% 3-map PBR + `TEXCOORD_0` + `TANGENT`, `< 350 KB` average garment size, snout-safe `coy_*`
    edibles, `1,800–3,400` tri rebuilds, and in-memory `merge_native_overlay.py` schema & share math (read-only!)."""
    doc = json.loads(manifest_path.read_text(encoding="utf-8"))
    avg_kb = float(doc["avg_garment_kb"])
    assert avg_kb < 350.0, f"avg_garment_kb={avg_kb} >= 350.0 KB!"
    assert len(male_items) == 168 and len(female_items) == 168, f"Expected 168M + 168F, got {len(male_items)}M + {len(female_items)}F"
    assert len(props_list) == 38, f"Expected 38 props, got {len(props_list)}"

    # 1. Verify every prop & garment GLB has >=3 PBR images + POSITION, NORMAL, TANGENT, TEXCOORD_0
    rebuilds_7 = {
        "car_two_horns_split_tally", "car_bore_diver_lamp_hook", "car_lung_salt_chunk",
        "dasri_halite_slab", "dasri_halite_adze", "dasri_qishr_jebena_pot", "dasri_qishr_cup",
    }
    for pr_rec in props_list:
        gp = GODOT_CHAR_DIR / pr_rec["glb"]
        assert gp.exists() and gp.stat().st_size > 4096, f"Missing prop GLB: {gp}"
        j, _ = glbio.read_glb(gp.read_bytes())
        assert len(j.get("images", [])) >= 3, f"Prop {pr_rec['id']} has <3 PBR textures"
        tot_tris = 0
        for m_obj in j["meshes"]:
            prim = m_obj["primitives"][0]
            for req_a in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0"):
                assert req_a in prim["attributes"], f"Prop {pr_rec['id']} missing {req_a}"
            tot_tris += j["accessors"][prim["indices"]]["count"] // 3
        if pr_rec["id"] in rebuilds_7:
            assert 1800 <= tot_tris <= 3400, f"Rebuild {pr_rec['id']} tris={tot_tris} outside 1800..3400"
        if pr_rec["id"] in ("coy_snout_mutton_fungus_skewer", "coy_ostrich_egg_spout_flask"):
            pt = pr_rec.get("point") or [0.0, 0.0, 0.0]
            reach = (pt[0] ** 2 + pt[1] ** 2 + pt[2] ** 2) ** 0.5
            assert reach >= 0.255, f"Coyote edible {pr_rec['id']} snout reach={reach:.3f}m < 0.255m!"
            nd_names = {nd.get("name") for nd in j.get("nodes", [])}
            assert ("Bite_Pos" in nd_names) or ("Sip_Pos" in nd_names), f"{pr_rec['id']} missing Bite_Pos/Sip_Pos marker!"

    for it in list(male_items) + list(female_items):
        gp = GODOT_CHAR_DIR / it["glb"]
        gsh = gp.with_suffix(".gshapes.bin")
        assert gp.exists() and gsh.exists(), f"Missing garment GLB or gshapes: {it['id']}"
        j, _ = glbio.read_glb(gp.read_bytes())
        assert len(j.get("images", [])) >= 3, f"Garment {it['id']} has <3 PBR textures"
        prim = j["meshes"][0]["primitives"][0]
        for req_a in ("POSITION", "NORMAL", "TANGENT", "TEXCOORD_0", "JOINTS_0", "WEIGHTS_0"):
            assert req_a in prim["attributes"], f"Garment {it['id']} missing {req_a}"

    # 2. Simulate `merge_native_overlay.py` in memory across ALL `out/*_manifest.json` (strictly read-only!)
    base_peoples = {
        str(p["id"]): p for p in json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))["peoples"]
    }
    props_all = {p["id"]: p for p in json.loads((GODOT_CHAR_DIR / "props.json").read_text(encoding="utf-8"))["props"]}
    core_m = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_male" / "kit.json").read_text(encoding="utf-8"))["items"]}
    core_f = {it["id"]: it["slot"] for it in json.loads((GODOT_CHAR_DIR / "mpfb_female" / "kit.json").read_text(encoding="utf-8"))["items"]}

    peoples_by_id: Dict[str, Dict[str, Any]] = {}
    tier_patches_by_pid: Dict[str, List[Dict[str, Any]]] = {}

    for mp in sorted(OUT_MANIFEST_DIR.glob("*_manifest.json")):
        d = json.loads(mp.read_text(encoding="utf-8"))
        ppl = d.get("people")
        if isinstance(ppl, dict) and ppl.get("id"):
            peoples_by_id[str(ppl["id"])] = copy.deepcopy(ppl)
        for tp in d.get("tier_patches", []):
            if isinstance(tp, dict) and tp.get("people_id") and tp.get("tier_id"):
                tier_patches_by_pid.setdefault(str(tp["people_id"]), []).append(tp)
        for pr in d.get("props", []):
            props_all[pr["id"]] = pr
        for it in d.get("male_items", []):
            core_m[it["id"]] = it["slot"]
        for it in d.get("female_items", []):
            core_f[it["id"]] = it["slot"]

    q6 = Decimal("0.000001")
    for pid, patches in tier_patches_by_pid.items():
        if pid not in peoples_by_id:
            assert pid in base_peoples, f"Unknown people_id={pid}"
            peoples_by_id[pid] = copy.deepcopy(base_peoples[pid])
        ppl = peoples_by_id[pid]
        dedup = {str(pt["tier_id"]): pt for pt in patches}
        patch_list = list(dedup.values())
        patch_ids = set(dedup.keys())
        kept = [tw for tw in ppl.get("tiers", []) if str(tw[0]) not in patch_ids]
        pos_tiers = [[str(tw[0]), float(tw[1])] for tw in kept if float(tw[1]) > 0.0]
        zero_tiers = [[str(tw[0]), 0.0] for tw in kept if float(tw[1]) <= 0.0]
        pos_patches = [pt for pt in patch_list if float(pt.get("share", 0.0)) > 0.0]
        zero_patches = [pt for pt in patch_list if float(pt.get("share", 0.0)) <= 0.0]
        if pos_patches:
            ns = sum(float(pt["share"]) for pt in pos_patches)
            assert 0.0 < ns < 0.95, f"Invalid positive tier_patches sum {ns} for {pid}!"
            old_sum = sum(tw[1] for tw in pos_tiers)
            sc = (1.0 - ns) / old_sum if old_sum > 0.0 else 0.0
            comb = [[tw[0], tw[1] * sc] for tw in pos_tiers] + [[str(pt["tier_id"]), float(pt["share"])] for pt in pos_patches]
            decs = [Decimal(str(tw[1])).quantize(q6, rounding=ROUND_HALF_UP) for tw in comb]
            decs[max(range(len(decs)), key=lambda i: decs[i])] += Decimal("1.000000") - sum(decs)
            assert sum(decs) == Decimal("1.000000"), f"{pid} sum != 1.000000"
            pos_tiers = [[comb[i][0], float(decs[i])] for i in range(len(comb))]
        for pt in zero_patches:
            zero_tiers.append([str(pt["tier_id"]), 0.0])
        ppl["tiers"] = pos_tiers + zero_tiers
        for pt in patch_list:
            tid = str(pt["tier_id"])
            if "male" in pt:
                ppl["outfits"]["male"][tid] = pt["male"]
            if "female" in pt:
                ppl["outfits"]["female"][tid] = pt["female"]

    # Check every outfit & prop slot on all 6 peoples we touched!
    for check_pid in ("catch_twins_caravaneers", "northern_pass_caravaneers", "xanadu_expats", "dasri", "tabisti", "coyote_men"):
        ppl = peoples_by_id[check_pid]
        seen_zero = False
        for tid, w in ppl["tiers"]:
            if float(w) == 0.0:
                seen_zero = True
            else:
                assert not seen_zero, f"{check_pid}: positive tier {tid} after 0.0 tier!"
            for sk, smap in (("male", core_m), ("female", core_f)):
                outf = ppl["outfits"][sk][tid]
                for sl in ("head", "torso", "gloves", "legs", "feet", "back"):
                    gid = outf.get(sl)
                    if gid:
                        assert gid in smap and smap[gid] == sl, f"{check_pid}.{sk}.{tid}.{sl} invalid GID {gid}"
                for hk, prid in (outf.get("hold") or {}).items():
                    assert prid in props_all, f"{check_pid}.{sk}.{tid}.hold.{hk} missing prop {prid}"
                    if check_pid == "northern_pass_caravaneers":
                        assert prid not in ("lantern", "goad", "scroll", "feedbag", "sack"), f"Placeholder {prid} still on {tid}!"


def main() -> None:
    t0 = time.perf_counter()
    print(">>> [1/3] Compiling 38 Sculpted 1K PBR Hand Props, Quality Rebuilds & Snout-Safe Edibles...")
    with lib.cultural_motif_scope(c2p.C2_HEX, c2p.C2_PATTERNS, custom_fn=c2p.custom_c2_motif), c2p.c2_pbr_hook():
        props_list = c2p.build_all_38_c2_props()
    print(f"  [PROPS OK] Built {len(props_list)} 1K PBR props in {time.perf_counter() - t0:.2f}s.")
    if "--smoke-props" in sys.argv:
        return

    shards = ("car_m", "car_f", "dasri_coy_m", "dasri_coy_f", "tab_m", "tab_f")
    print(f">>> [2/3] Compiling 336 M+F 1K PBR Garments via ProcessPoolExecutor(max_workers=6)...")
    shard_results: Dict[str, List[Dict[str, Any]]] = {}
    with ProcessPoolExecutor(max_workers=6) as pool:
        futs = {pool.submit(run_garment_shard, sh): sh for sh in shards}
        for fut in as_completed(futs):
            res = fut.result()
            sid = res["shard_id"]
            shard_results[sid] = res["items"]
            print(f"  [SHARD DONE] {sid:<12}: {len(res['items']):>3} garments compiled in {res['elapsed']}s")

    male_items = shard_results["car_m"] + shard_results["dasri_coy_m"] + shard_results["tab_m"]
    female_items = shard_results["car_f"] + shard_results["dasri_coy_f"] + shard_results["tab_f"]
    car_people = c2car.build_catch_caravaneers_people_entry()
    tier_patches = c2ch.build_all_c2_tier_patches()

    print(">>> [3/3] Emitting out/z_cluster2_corridors_manifest.json & running read-only merge verification...")
    out_manifest = gnat.write_culture_manifest(
        culture_id="catch_twins_caravaneers",
        people_entry=car_people,
        male_items=male_items,
        female_items=female_items,
        props_list=props_list,
        elapsed_sec=time.perf_counter() - t0,
        manifest_stem="z_cluster2_corridors",
        tier_patches=tier_patches,
    )
    verify_manifest_and_merge_dryrun(out_manifest, props_list, male_items, female_items)
    doc = json.loads(out_manifest.read_text(encoding="utf-8"))
    print(
        f"[WAVE W7 COMPLETE] {out_manifest.name}: {doc['male_count']}M + {doc['female_count']}F = "
        f"{doc['male_count'] + doc['female_count']} garments (avg {doc['avg_garment_kb']} KB < 350 KB), "
        f"{doc['prop_count']} props, {len(tier_patches)} tier_patches | {doc['total_glb_mb']} MiB | {doc['compile_seconds']}s"
    )


if __name__ == "__main__":
    main()
