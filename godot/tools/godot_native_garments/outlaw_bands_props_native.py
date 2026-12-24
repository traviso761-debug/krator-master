#!/usr/bin/env python3
"""Godot-native 1K PBR hand props for the bandit and pirate bands (W4 of core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md, 3.1).

Each band in scope gets a signature weapon, a token (its mark as an object) and one loot or ration prop
(`Bite_`/`Sip_` stages where it is eaten or drunk). Props a band already had in
`out/bandits_screamers_mercs_props_manifest.json` are reused as they are; where a leader holds one, a `_hero` variant is
built here from it (the old id stays for the rank and file).

Bands: BF-04 BF-05 BF-06 BF-07 BF-08 BF-11 BF-12 (part A, `outlaw_bands_props_a.py`),
       BF-13 BF-14 BF-16 BF-17 PF-02 PF-07 PF-08 (part B, `outlaw_bands_props_b.py`).
Left out: BF-01, BF-15 (W8, plans not agreed) and BF-02 (the owner set it aside, 2026-12-14).

Lore taboos: the Goldclaws (BF-13) use bronze and bone only; the Black Ninth (BF-11) carry no Japanese blades or
names; no English, and no script on any token unless the band's own script is the point.

Writes `godot/data/characters/pieces/props/<id>.glb` (a gitignored pack) and
`godot/tools/godot_native_garments/out/outlaw_bands_props_manifest.json`. `--register` then upserts these records into
`godot/data/characters/godot_native_props.json` (and nothing else there).

    python godot/tools/godot_native_garments/outlaw_bands_props_native.py [--part a|b] [--only id,id] [--register]
"""
from __future__ import annotations

import argparse
import json
import sys
import time
from pathlib import Path
from typing import Any, Dict, List

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import bandits_screamers_mercs_props_native as bsm  # noqa: E402  (shared mesh helpers and the 1K PBR exporter)
from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402

import outlaw_bands_props_a as part_a  # noqa: E402
import outlaw_bands_props_b as part_b  # noqa: E402

MANIFEST_OUT = HERE / "out" / "outlaw_bands_props_manifest.json"
PROPS_JSON = bsm.GODOT_CHAR_DIR / "godot_native_props.json"

PARTS = {"a": part_a, "b": part_b}
EXPECTED_PROPS: List[str] = list(part_a.PROP_IDS) + list(part_b.PROP_IDS)

# The exporter asserts each id is in its module's EXPECTED_PROPS: widen it with ours (read at call time).
bsm.EXPECTED_PROPS = list(bsm.EXPECTED_PROPS) + [p for p in EXPECTED_PROPS if p not in bsm.EXPECTED_PROPS]


def _merge_manifest(new_props: List[Dict[str, Any]], elapsed: float) -> Dict[str, Any]:
    """Keep records from earlier partial runs (--part/--only), replaced by this run's, in EXPECTED_PROPS order."""
    old: Dict[str, Dict[str, Any]] = {}
    if MANIFEST_OUT.is_file():
        for rec in json.loads(MANIFEST_OUT.read_text(encoding="utf-8")).get("props", []):
            old[rec["id"]] = rec
    for rec in new_props:
        old[rec["id"]] = rec
    props = [old[i] for i in EXPECTED_PROPS if i in old]
    total = 0
    for rec in props:
        p = bsm.OUT_PROPS_DIR / f"{rec['id']}.glb"
        if p.is_file():
            total += p.stat().st_size
    return {
        "compiler_version": 2,
        "culture": "outlaw_bands",
        "module": "outlaw_bands_props",
        "compile_seconds": round(elapsed, 2),
        "male_count": 0,
        "female_count": 0,
        "prop_count": len(props),
        "avg_garment_kb": 0.0,
        "total_glb_mb": round(total / (1024.0 * 1024.0), 2),
        "people": None,
        "male_items": [],
        "female_items": [],
        "props": props,
    }


def register(manifest: Dict[str, Any]) -> int:
    """Upsert this manifest's records into godot_native_props.json, keeping every other record and its order."""
    data = json.loads(PROPS_JSON.read_text(encoding="utf-8"))
    recs = data["props"]
    idx = {r.get("id"): i for i, r in enumerate(recs)}
    n = 0
    for rec in manifest["props"]:
        if rec["id"] in idx:
            recs[idx[rec["id"]]] = rec
        else:
            recs.append(rec)
        n += 1
    PROPS_JSON.write_text(json.dumps(data, indent=1, ensure_ascii=True) + "\n", encoding="utf-8", newline="\n")
    return n


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--part", choices=sorted(PARTS), help="build one part only")
    ap.add_argument("--only", default="", help="comma-separated prop ids to build")
    ap.add_argument("--register", action="store_true", help="upsert the manifest into godot_native_props.json")
    args = ap.parse_args()

    t0 = time.perf_counter()
    only = {s.strip() for s in args.only.split(",") if s.strip()}
    parts = [PARTS[args.part]] if args.part else [part_a, part_b]
    built: List[Dict[str, Any]] = []
    for mod in parts:
        built += mod.build_props(only or None)
    ids = [r["id"] for r in built]
    want = [i for p in parts for i in p.PROP_IDS if not only or i in only]
    assert ids == want, f"built {ids} != expected {want}"
    for k, rec in enumerate(built, 1):
        glb = bsm.OUT_PROPS_DIR / f"{rec['id']}.glb"
        assert glb.is_file() and glb.stat().st_size > 1024, f"missing or empty {glb}"
        assert_glb_100pct_pbr(glb)
        print(f"  [{k:2d}/{len(built)}] {rec['id'] + '.glb':<44} | {glb.stat().st_size / 1024.0:6.1f} KB | 1K PBR OK")
    manifest = _merge_manifest(built, time.perf_counter() - t0)
    MANIFEST_OUT.parent.mkdir(parents=True, exist_ok=True)
    MANIFEST_OUT.write_text(json.dumps(manifest, indent=1, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
    print(f"[OK] {len(built)} built; manifest holds {manifest['prop_count']}/{len(EXPECTED_PROPS)} -> {MANIFEST_OUT}")
    if args.register:
        assert manifest["prop_count"] == len(EXPECTED_PROPS), "register only a complete manifest"
        print(f"[OK] registered {register(manifest)} records in {PROPS_JSON}")


if __name__ == "__main__":
    main()
