"""Merge per-culture & legacy-module Godot-native v2 manifests into runtime overlay JSONs & `base_godot_native.gshapes.bin`.

    python godot/tools/godot_native_garments/merge_native_overlay.py               # the whole merge
    python godot/tools/godot_native_garments/merge_native_overlay.py --base-only   # only the skin's regions, no JSON written
--base-only is what a checkout needs after a pull that moved any item's `hide` (refresh_base_cover.py --check then says
STALE REGIONS): the kits stay as they are, and the bin, which git does not carry, is split again by them.
"""
from __future__ import annotations

import argparse
import base64
import copy
from decimal import Decimal, ROUND_HALF_UP
import json
import sys
import time
from pathlib import Path
from typing import Any, Dict, List

import numpy as np

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
REPO_ROOT = GODOT_DIR.parent
CHAR_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
CORE_CHAR_DIR = REPO_ROOT / "core" / "charactermodels"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
OUT_MANIFEST_DIR = HERE / "out"

if str(CHAR_TOOLS) not in sys.path:
    sys.path.insert(0, str(CHAR_TOOLS))

import glbio
import make_mpfb


def build_base_godot_native_gshapes(body_id: str, merged_items: List[Dict[str, Any]], n_targets: int) -> Path:
    """Build `base_godot_native.gshapes.bin` covering BOTH core items (`0..N_core-1`) AND Godot-native items (`N_core..`)!"""
    base_glb = GODOT_CHAR_DIR / "pieces" / body_id / "base.glb"
    base_morph = CORE_CHAR_DIR / "pieces" / body_id / "base.morph.bin"
    out_gsh = GODOT_CHAR_DIR / "pieces" / body_id / "base_godot_native.gshapes.bin"

    ents = make_mpfb.unpack_morphs(base_morph.read_bytes())
    j, _ = glbio.read_glb(base_glb.read_bytes())
    npz = {}
    for nd in j["nodes"]:
        if "mesh" in nd:
            mats = [j["materials"][p["material"]]["name"] for p in j["meshes"][nd["mesh"]]["primitives"] if "material" in p]
            e = next((x for x in ents if x[0] == mats), None)
            if e is not None:
                npz["d_" + nd["name"]] = make_mpfb.dense_morphs(e, n_targets)
    key_fn = lambda n: n if "d_" + n in npz else None

    mat, BP, BT = make_mpfb.body_primitive(str(base_glb))
    hid = [i for i, e in enumerate(merged_items) if "hide" in e]
    H = np.zeros((len(BT), len(hid)), bool)
    for k, i in enumerate(hid):
        H[:, k] = np.unpackbits(np.frombuffer(base64.b64decode(merged_items[i]["hide"]), np.uint8), bitorder="little")[:len(BT)].astype(bool)
    rows, tri_mask = np.unique(H, axis=0, return_inverse=True)
    cover = [[hid[k] for k in np.nonzero(r)[0]] for r in rows]

    out_bytes = make_mpfb.godot_shapes(str(base_glb), key_fn, npz, tri_mask.reshape(-1), mat, cover)
    tmp = out_gsh.with_name(out_gsh.name + ".tmp")  # a new file, not in place: it can be a hard link another checkout shares
    tmp.write_bytes(out_bytes)
    tmp.replace(out_gsh)
    # name the items by id beside their indices (cover_items), for refresh_base_cover.py --check once the kit moves on
    import refresh_base_cover
    refresh_base_cover.refresh(GODOT_CHAR_DIR, body_id, False)
    return out_gsh


ALL_SEXES = ("male", "female", "giant")
BODY_SPECS = (("male", "mpfb_male"), ("female", "mpfb_female"), ("giant", "mpfb_giant"))


def rebuild_bases() -> None:
    """--base-only: `base_godot_native.gshapes.bin` of every body this checkout has the pieces of, from its kits as they stand"""
    import refresh_base_cover
    for _, body_id in BODY_SPECS:
        need = [GODOT_CHAR_DIR / body_id / "kit_godot_native.json", GODOT_CHAR_DIR / "pieces" / body_id / "base.glb",
                CORE_CHAR_DIR / "pieces" / body_id / "base.morph.bin"]
        missing = [p.relative_to(REPO_ROOT).as_posix() for p in need if not p.exists()]
        if missing:
            print(f"  [{body_id}] skipped, not here: {', '.join(missing)}")
            continue
        items = refresh_base_cover.merged_items(GODOT_CHAR_DIR, body_id)
        n_targets = len(json.loads((GODOT_CHAR_DIR / body_id / "kit.json").read_text(encoding="utf-8"))["morph"]["targets"])
        gsh_p = build_base_godot_native_gshapes(body_id, items, n_targets)
        print(f"  [{body_id}] {gsh_p.name}: {gsh_p.stat().st_size / 1024.0:.1f} KB, {len(items)} items")


def normalize_delete_outfits(raw: Any, default_people_id: str = "") -> List[Dict[str, Any]]:
    """Normalize manifest `delete_outfits` (list of dicts or nested `{people_id: {sex: [tier_ids]}}`) into flat specs."""
    if not raw:
        return []
    out: List[Dict[str, Any]] = []
    if isinstance(raw, dict):
        for k, v in raw.items():
            if k in ALL_SEXES and default_people_id:
                tids = [v] if isinstance(v, str) else list(v or [])
                for tid in tids:
                    out.append({"people_id": default_people_id, "sex": k, "tier_id": str(tid)})
            elif isinstance(v, dict):
                for sx, tids_v in v.items():
                    tids = [tids_v] if isinstance(tids_v, str) else list(tids_v or [])
                    for tid in tids:
                        out.append({"people_id": str(k), "sex": str(sx), "tier_id": str(tid)})
            elif isinstance(v, (list, tuple)):
                for tid in v:
                    out.append({"people_id": str(k), "sex": None, "tier_id": str(tid)})
    elif isinstance(raw, list):
        for item in raw:
            if isinstance(item, str) and default_people_id:
                out.append({"people_id": default_people_id, "sex": None, "tier_id": item})
            elif isinstance(item, dict):
                pid = str(item.get("people_id") or default_people_id)
                if not pid:
                    continue
                sexes = item.get("sexes")
                if sexes is None:
                    sx_val = item.get("sex")
                    sexes = [str(sx_val)] if sx_val else [None]
                tids = item.get("tier_ids")
                if tids is None:
                    tid_val = item.get("tier_id")
                    tids = [str(tid_val)] if tid_val else []
                for sx in sexes:
                    for tid in tids:
                        out.append({"people_id": pid, "sex": (str(sx) if sx else None), "tier_id": str(tid)})
    return out


def apply_delete_outfits(ppl: Dict[str, Any], deletes: List[Dict[str, Any]]) -> int:
    """Prune specific `(sex, tier_id)` (or whole-tier when `sex` is None) entries from `ppl`, cleaning orphaned tiers."""
    if not deletes:
        return 0
    outs = ppl.get("outfits")
    if not isinstance(outs, dict):
        return 0
    removed = 0
    touched_tids = set()
    for d in deletes:
        tid = str(d["tier_id"])
        sx = d.get("sex")
        target_sexes = (str(sx),) if sx else tuple(outs.keys())
        for s_k in target_sexes:
            s_dict = outs.get(s_k)
            if isinstance(s_dict, dict) and tid in s_dict:
                s_dict.pop(tid, None)
                removed += 1
                touched_tids.add(tid)
        if sx is None:
            touched_tids.add(tid)
    # Clean up empty sex sub-dicts for optional bodies (e.g. `giant`) and orphan tiers present in zero sexes
    if "giant" in outs and isinstance(outs["giant"], dict) and not outs["giant"]:
        outs.pop("giant", None)
    orphan_tids = {
        tid for tid in touched_tids
        if not any(isinstance(outs.get(s_k), dict) and tid in outs[s_k] for s_k in outs)
    }
    if orphan_tids:
        old_tiers = ppl.get("tiers", [])
        had_pos = any(str(tw[0]) in orphan_tids and float(tw[1]) > 0.0 for tw in old_tiers)
        kept = [tw for tw in old_tiers if str(tw[0]) not in orphan_tids]
        if had_pos:
            q6 = Decimal("0.000001")
            pos = [[str(tw[0]), float(tw[1])] for tw in kept if float(tw[1]) > 0.0]
            zero = [[str(tw[0]), 0.0] for tw in kept if float(tw[1]) <= 0.0]
            if pos:
                s_pos = sum(tw[1] for tw in pos)
                scaled = [[tw[0], tw[1] / s_pos] for tw in pos]
                dec = [Decimal(str(tw[1])).quantize(q6, rounding=ROUND_HALF_UP) for tw in scaled]
                dec[max(range(len(dec)), key=lambda i: dec[i])] += Decimal("1.000000") - sum(dec)
                pos = [[scaled[i][0], float(dec[i])] for i in range(len(scaled))]
            ppl["tiers"] = pos + zero
        else:
            ppl["tiers"] = kept
        t_labels = ppl.get("tier_labels")
        if isinstance(t_labels, dict):
            for tid in orphan_tids:
                t_labels.pop(tid, None)
    return removed


def main() -> None:
    t0 = time.perf_counter()
    manifests = sorted(OUT_MANIFEST_DIR.glob("*_manifest.json"))
    if not manifests:
        raise SystemExit(f"No *_manifest.json files found in {OUT_MANIFEST_DIR}")

    base_peoples_doc = json.loads((GODOT_CHAR_DIR / "peoples.json").read_text(encoding="utf-8"))
    base_peoples_by_id: Dict[str, Dict[str, Any]] = {
        str(p["id"]): p for p in base_peoples_doc.get("peoples", []) if isinstance(p, dict) and p.get("id")
    }

    peoples_by_id: Dict[str, Dict[str, Any]] = {}
    props_by_id: Dict[str, Dict[str, Any]] = {}
    male_by_id: Dict[str, Dict[str, Any]] = {}
    female_by_id: Dict[str, Dict[str, Any]] = {}
    giant_by_id: Dict[str, Dict[str, Any]] = {}
    ops_by_pid: Dict[str, List[tuple]] = {}
    stats = []

    for mp in manifests:
        data = json.loads(mp.read_text(encoding="utf-8"))
        ppl = data.get("people")
        if isinstance(ppl, dict) and ppl.get("id"):
            peoples_by_id[str(ppl["id"])] = copy.deepcopy(ppl)
        for ppl_i in data.get("peoples", []):
            if isinstance(ppl_i, dict) and ppl_i.get("id"):
                peoples_by_id[str(ppl_i["id"])] = copy.deepcopy(ppl_i)
        tps_here: Dict[str, List[Dict[str, Any]]] = {}
        for tp in data.get("tier_patches", []):
            if isinstance(tp, dict) and tp.get("people_id") and tp.get("tier_id"):
                tps_here.setdefault(str(tp["people_id"]), []).append(tp)
        htp = data.get("hero_tier_patch")
        if isinstance(htp, dict) and htp.get("tier_id") and data.get("culture"):
            outfits_h = htp.get("outfits", {}) if isinstance(htp.get("outfits"), dict) else {}
            conv_tp: Dict[str, Any] = {
                "people_id": str(data["culture"]),
                "tier_id": str(htp["tier_id"]),
                "label": str(htp.get("tier_label") or htp.get("label") or htp["tier_id"]),
                "share": float(htp.get("tier_weight", htp.get("share", 0.0))),
            }
            for sx_h in ALL_SEXES:
                if sx_h in outfits_h:
                    conv_tp[sx_h] = outfits_h[sx_h]
            tps_here.setdefault(str(data["culture"]), []).append(conv_tp)
        for pid_tp, pts_tp in tps_here.items():
            ops_by_pid.setdefault(pid_tp, []).append(("patch", pts_tp))
        dels_here: Dict[str, List[Dict[str, Any]]] = {}
        for d_spec in normalize_delete_outfits(data.get("delete_outfits"), str(data.get("culture") or "")):
            dels_here.setdefault(str(d_spec["people_id"]), []).append(d_spec)
        for pid_del, d_list in dels_here.items():
            ops_by_pid.setdefault(pid_del, []).append(("delete", d_list))
        for p in data.get("props", []):
            props_by_id[p["id"]] = p
        for it in data.get("male_items", []):
            it_clean = {k: v for k, v in it.items() if k != "_body"}
            male_by_id[it_clean["id"]] = it_clean
        for it in data.get("female_items", []):
            it_clean = {k: v for k, v in it.items() if k != "_body"}
            female_by_id[it_clean["id"]] = it_clean
        for it in data.get("giant_items", []):
            it_clean = {k: v for k, v in it.items() if k != "_body"}
            giant_by_id[it_clean["id"]] = it_clean
        stats.append((
            str(data.get("module") or data["culture"]),
            int(data.get("male_count", 0)),
            int(data.get("female_count", 0)),
            int(data.get("giant_count", len(data.get("giant_items", [])))),
            int(data.get("prop_count", 0)),
            float(data.get("avg_garment_kb", 0.0)),
            float(data.get("total_glb_mb", 0.0)),
            float(data.get("compile_seconds", 0.0)),
        ))

    # Apply standalone hero & mercenary roster `tier_patches` and `delete_outfits` in manifest order onto target peoples
    q6 = Decimal("0.000001")
    for pid, op_list in ops_by_pid.items():
        if pid not in peoples_by_id:
            if pid not in base_peoples_by_id:
                raise KeyError(f"tier_patches target people_id={pid!r} not found in peoples.json or native manifests")
            peoples_by_id[pid] = copy.deepcopy(base_peoples_by_id[pid])
            peoples_by_id[pid]["godot_native"] = True
        ppl = peoples_by_id[pid]
        for op_kind, op_payload in op_list:
            if op_kind == "delete":
                apply_delete_outfits(ppl, op_payload)
                continue
            patches = op_payload
            dedup_patches: Dict[str, Dict[str, Any]] = {}
            for pt in patches:
                dedup_patches[str(pt["tier_id"])] = pt
            patch_list = list(dedup_patches.values())
            patch_ids = set(dedup_patches.keys())

            kept_tiers = [tw for tw in ppl.get("tiers", []) if str(tw[0]) not in patch_ids]
            pos_tiers = [[str(tw[0]), float(tw[1])] for tw in kept_tiers if float(tw[1]) > 0.0]
            zero_tiers = [[str(tw[0]), 0.0] for tw in kept_tiers if float(tw[1]) <= 0.0]

            pos_patches = [pt for pt in patch_list if float(pt.get("share", 0.0)) > 0.0]
            zero_patches = [pt for pt in patch_list if float(pt.get("share", 0.0)) <= 0.0]

            if pos_patches:
                new_share_sum = sum(float(pt["share"]) for pt in pos_patches)
                if not (0.0 < new_share_sum < 0.95):
                    raise ValueError(f"Invalid positive tier_patches share sum {new_share_sum} for {pid}")
                old_sum = sum(tw[1] for tw in pos_tiers)
                scale_old = (1.0 - new_share_sum) / old_sum if old_sum > 0.0 else 0.0
                combined_pos = [[tw[0], tw[1] * scale_old] for tw in pos_tiers] + [
                    [str(pt["tier_id"]), float(pt["share"])] for pt in pos_patches
                ]
                dec_shares = [Decimal(str(tw[1])).quantize(q6, rounding=ROUND_HALF_UP) for tw in combined_pos]
                diff = Decimal("1.000000") - sum(dec_shares)
                max_idx = max(range(len(dec_shares)), key=lambda idx: dec_shares[idx])
                dec_shares[max_idx] += diff
                assert sum(dec_shares) == Decimal("1.000000"), f"{pid} positive shares != 1.000000"
                pos_tiers = [[combined_pos[i][0], float(dec_shares[i])] for i in range(len(combined_pos))]

            for pt in zero_patches:
                zero_tiers.append([str(pt["tier_id"]), 0.0])

            ppl["tiers"] = pos_tiers + zero_tiers
            t_labels = ppl.setdefault("tier_labels", {})
            outfits = ppl.setdefault("outfits", {})
            outfits.setdefault("male", {})
            outfits.setdefault("female", {})
            for pt in patch_list:
                tid = str(pt["tier_id"])
                if pt.get("label"):
                    t_labels[tid] = str(pt["label"])
                for sx_p in ALL_SEXES:
                    if sx_p in pt:
                        outfits.setdefault(sx_p, {})[tid] = pt[sx_p]

    # 1. Write `godot_native_peoples.json` & `godot_native_props.json`
    (GODOT_CHAR_DIR / "godot_native_peoples.json").write_text(
        json.dumps({"peoples": list(peoples_by_id.values())}, indent=1), encoding="utf-8", newline="\n"
    )
    (GODOT_CHAR_DIR / "godot_native_props.json").write_text(
        json.dumps({"props": list(props_by_id.values())}, indent=1), encoding="utf-8", newline="\n"
    )

    # 2. Write `mpfb_{male,female,giant}/kit_godot_native.json` and rebuild `base_godot_native.gshapes.bin`
    for body_id, nat_map in (("mpfb_male", male_by_id), ("mpfb_female", female_by_id), ("mpfb_giant", giant_by_id)):
        if body_id == "mpfb_giant" and not nat_map and not (GODOT_CHAR_DIR / body_id / "kit_godot_native.json").exists():
            continue
        core_kit = json.loads((GODOT_CHAR_DIR / body_id / "kit.json").read_text(encoding="utf-8"))
        nat_items = list(nat_map.values())
        (GODOT_CHAR_DIR / body_id / "kit_godot_native.json").write_text(
            json.dumps({"body": body_id, "items": nat_items, "roles": {}}, separators=(",", ":")),
            encoding="utf-8",
            newline="\n",
        )
        merged_items = list(core_kit["items"])
        seen = {it["id"]: i for i, it in enumerate(merged_items)}
        for nit in nat_items:
            if nit["id"] in seen:
                merged_items[seen[nit["id"]]] = nit
            else:
                seen[nit["id"]] = len(merged_items)
                merged_items.append(nit)
        n_targets = len(core_kit["morph"]["targets"])
        gsh_p = build_base_godot_native_gshapes(body_id, merged_items, n_targets)
        print(f"  [{body_id}] kit_godot_native.json: +{len(nat_items)} v2 items (merged total={len(merged_items)}), {gsh_p.name}={gsh_p.stat().st_size / 1024.0:.1f} KB")

    dt = time.perf_counter() - t0
    print("\n=== Godot-Native v2 Character Kit Overlay Summary ===")
    tot_m = tot_f = tot_g = tot_p = 0
    tot_mb = 0.0
    for mod_nm, nm, nf, ng, np_c, avg_kb, mb, sec in stats:
        tot_m += nm
        tot_f += nf
        tot_g += ng
        tot_p += np_c
        tot_mb += mb
        g_str = f" + {ng:>2}G" if ng else ""
        print(f"  - {mod_nm:<22}: {nm:>3}M + {nf:>3}F{g_str} = {nm + nf + ng:>3} garments (avg {avg_kb:>5.1f} KB), {np_c:>2} props | {mb:>6.2f} MiB | {sec:>6.2f}s")
    print(f"  TOTAL: {tot_m + tot_f + tot_g} garments + {tot_p} props ({tot_mb:.2f} MiB) | Merge completed in {dt:.2f}s (0 core/charactermodels files touched!)")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--base-only", action="store_true", help="rebuild only the skin's regions, from the kits as they are")
    if ap.parse_args().base_only:
        rebuild_bases()
    else:
        main()
