"""Merge per-culture & legacy-module Godot-native v2 manifests into runtime overlay JSONs & `base_godot_native.gshapes.bin`."""
from __future__ import annotations

import base64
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
    out_gsh.write_bytes(out_bytes)
    return out_gsh


def main() -> None:
    t0 = time.perf_counter()
    manifests = sorted(OUT_MANIFEST_DIR.glob("*_manifest.json"))
    if not manifests:
        raise SystemExit(f"No *_manifest.json files found in {OUT_MANIFEST_DIR}")

    peoples_by_id: Dict[str, Dict[str, Any]] = {}
    props_by_id: Dict[str, Dict[str, Any]] = {}
    male_by_id: Dict[str, Dict[str, Any]] = {}
    female_by_id: Dict[str, Dict[str, Any]] = {}
    stats = []

    for mp in manifests:
        data = json.loads(mp.read_text(encoding="utf-8"))
        ppl = data.get("people")
        if isinstance(ppl, dict) and ppl.get("id"):
            peoples_by_id[str(ppl["id"])] = ppl
        for p in data.get("props", []):
            props_by_id[p["id"]] = p
        for it in data.get("male_items", []):
            it_clean = {k: v for k, v in it.items() if k != "_body"}
            male_by_id[it_clean["id"]] = it_clean
        for it in data.get("female_items", []):
            it_clean = {k: v for k, v in it.items() if k != "_body"}
            female_by_id[it_clean["id"]] = it_clean
        stats.append((
            str(data.get("module") or data["culture"]),
            int(data.get("male_count", 0)),
            int(data.get("female_count", 0)),
            int(data.get("prop_count", 0)),
            float(data.get("avg_garment_kb", 0.0)),
            float(data.get("total_glb_mb", 0.0)),
            float(data.get("compile_seconds", 0.0)),
        ))

    # 1. Write `godot_native_peoples.json` & `godot_native_props.json`
    (GODOT_CHAR_DIR / "godot_native_peoples.json").write_text(
        json.dumps({"peoples": list(peoples_by_id.values())}, indent=1), encoding="utf-8", newline="\n"
    )
    (GODOT_CHAR_DIR / "godot_native_props.json").write_text(
        json.dumps({"props": list(props_by_id.values())}, indent=1), encoding="utf-8", newline="\n"
    )

    # 2. Write `mpfb_{male,female}/kit_godot_native.json` and rebuild `base_godot_native.gshapes.bin`
    for body_id, nat_map in (("mpfb_male", male_by_id), ("mpfb_female", female_by_id)):
        core_kit = json.loads((GODOT_CHAR_DIR / body_id / "kit.json").read_text(encoding="utf-8"))
        nat_items = list(nat_map.values())
        (GODOT_CHAR_DIR / body_id / "kit_godot_native.json").write_text(
            json.dumps({"body": body_id, "items": nat_items, "roles": {}}, indent=1),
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
    tot_m = tot_f = tot_p = 0
    tot_mb = 0.0
    for mod_nm, nm, nf, np_c, avg_kb, mb, sec in stats:
        tot_m += nm
        tot_f += nf
        tot_p += np_c
        tot_mb += mb
        print(f"  - {mod_nm:<22}: {nm:>3}M + {nf:>3}F = {nm + nf:>3} garments (avg {avg_kb:>5.1f} KB), {np_c:>2} props | {mb:>6.2f} MiB | {sec:>6.2f}s")
    print(f"  TOTAL: {tot_m + tot_f} garments + {tot_p} props ({tot_mb:.2f} MiB) | Merge completed in {dt:.2f}s (0 core/charactermodels files touched!)")


if __name__ == "__main__":
    main()
