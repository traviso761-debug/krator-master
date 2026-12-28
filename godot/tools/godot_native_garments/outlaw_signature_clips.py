"""Stamp each outlaw leader's signature clip (core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md 2.2) onto their outfits.

The clip is the leader's own idle, made in core/charactermodels/tools/outlaw_leader_clips.py and listed in clips.json; the
registry (godot/data/characters/outlaw_bands.json) names it per leader as `signature_clip`, beside the hold. The crowd plays
an outfit's `signature_clip` in place of the plain idle (KratorSimCrowd._pick_idle_clip).

The hero builders do not write the field, and patch_native_overlay.py replaces a tier's outfit whole, so a re-applied hero
manifest drops it: run this after applying one (outlaw_heroes_test fails a leader whose outfit has lost its clip).

What it stamps: the registry's `leader` and `war_leader` tiers with their own clips, and the band's other `boss_` tiers (the
Ostler's night outfit, W8's female boss outfits) with the leader's; both sexes, in godot_native_peoples.json and in the
committed out/z_outlaw_*_manifest.json tier patches (so a re-apply of an unchanged manifest keeps it).

    python godot/tools/godot_native_garments/outlaw_signature_clips.py [--check]
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Dict

HERE = Path(__file__).resolve().parent
GCD = HERE.parents[1] / "data" / "characters"
REGISTRY = GCD / "outlaw_bands.json"
PEOPLES = GCD / "godot_native_peoples.json"
CLIPS = GCD / "clips.json"


def clip_map() -> Dict[str, str]:
    reg = json.loads(REGISTRY.read_text(encoding="utf-8"))
    peoples = json.loads(PEOPLES.read_text(encoding="utf-8"))["peoples"]
    B = next(p for p in peoples if p["id"] == reg["people"])
    known = {c["key"] for c in json.loads(CLIPS.read_text(encoding="utf-8"))["clips"]}
    out: Dict[str, str] = {}
    for band in reg["bands"]:
        own = {}
        for role in ("leader", "war_leader"):
            L = band.get(role)
            if isinstance(L, dict) and L.get("signature_clip"):
                assert L["signature_clip"] in known, f"{L['tier']}: {L['signature_clip']} is not in clips.json"
                own[L["tier"]] = L["signature_clip"]
        if not own:
            continue
        out.update(own)
        lead = (band.get("leader") or {}).get("signature_clip")
        for sex in ("male", "female", "giant"):
            for tid, o in (B.get("outfits", {}).get(sex, {}) or {}).items():
                if lead and tid.startswith("boss_") and o.get("region") == band["id"] and tid not in out:
                    out[tid] = lead
    return out


def _stamp_outfits(outfits_by_sex: Dict[str, Dict], m: Dict[str, str]) -> int:
    n = 0
    for sex in ("male", "female", "giant"):
        for tid, o in (outfits_by_sex.get(sex) or {}).items():
            if tid in m and isinstance(o, dict) and o.get("signature_clip") != m[tid]:
                o["signature_clip"] = m[tid]
                n += 1
    return n


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--check", action="store_true", help="report what is missing, write nothing")
    a = ap.parse_args(argv)
    m = clip_map()
    doc = json.loads(PEOPLES.read_text(encoding="utf-8"))
    B = next(p for p in doc["peoples"] if p["id"] == "bandits")
    n = _stamp_outfits(B.get("outfits", {}), m)
    mans = []
    for mp in sorted((HERE / "out").glob("z_outlaw_*_manifest.json")):
        md = json.loads(mp.read_text(encoding="utf-8"))
        k = 0
        for tp in md.get("tier_patches") or []:
            if tp.get("tier_id") in m:
                k += _stamp_outfits({s: {tp["tier_id"]: tp[s]} for s in ("male", "female", "giant") if s in tp}, m)
        if k:
            mans.append((mp, md, k))
    print(f"{len(m)} leader tiers; {n} outfits to stamp in godot_native_peoples.json; "
          f"manifests: {[(p.name, k) for p, _, k in mans]}")
    if a.check:
        return 1 if n or mans else 0
    if n:
        PEOPLES.write_text(json.dumps(doc, indent=1) + "\n", encoding="utf-8", newline="\n")
    for mp, md, _ in mans:
        raw = mp.read_text(encoding="utf-8")
        ind = 1 if raw.startswith("{\n \"") else (2 if raw.startswith("{\n  \"") else None)
        mp.write_text(json.dumps(md, indent=ind) +("\n" if raw.endswith("\n") else ""),
                      encoding="utf-8", newline="\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
