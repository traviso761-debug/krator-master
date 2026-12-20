#!/usr/bin/env python3
"""The outfit audit's sets for a wave of tiers (core/charactermodels/tools/outfit_audit.py --sets): each tier of a
manifest (its `people` outfits and its `tier_patches`), on each sex's body, with the parts it wears and their hide masks
as the kits list them (kit.json and kit_godot_native.json, so a merged wave and the pieces it reuses both resolve).

  python godot/tools/outlaw_outfit_sets.py <manifest.json> [<manifest.json> ...] --out sets.json
      [--people bandits] [--match bf04_,pf07_]   # tier ids, or prefixes ending in "_"
  python core/charactermodels/tools/outfit_audit.py --sets sets.json --out <dir>
"""
from __future__ import annotations

import argparse
import json
import os
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
DATA = os.path.join(ROOT, "godot", "data", "characters")
SLOTS = ("head", "torso", "gloves", "legs", "feet", "back")


def kit_items(body: str) -> dict:
    items = {}
    for fn in ("kit.json", "kit_godot_native.json"):
        p = os.path.join(DATA, body, fn)
        if os.path.exists(p):
            for it in json.load(open(p, encoding="utf-8")).get("items", []):
                items[it["id"]] = it
    return items


def wanted(tid: str, match: list) -> bool:
    return not match or any(tid == m or (m.endswith("_") and tid.startswith(m)) for m in match)


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("manifests", nargs="+")
    ap.add_argument("--out", required=True)
    ap.add_argument("--people", default="bandits")
    ap.add_argument("--match", default="")
    opt = ap.parse_args(argv)
    match = [m for m in opt.match.split(",") if m]
    tiers = {"male": {}, "female": {}}
    own = {"male": {}, "female": {}}
    for mp in opt.manifests:
        d = json.load(open(mp, encoding="utf-8"))
        for sex in ("male", "female"):
            for it in d.get("%s_items" % sex, []):
                own[sex][it["id"]] = it
        ppl = d.get("people")
        if ppl and ppl.get("id") == opt.people:
            for sex in ("male", "female"):
                for tid, o in ppl.get("outfits", {}).get(sex, {}).items():
                    tiers[sex][tid] = o
        for tp in d.get("tier_patches") or []:
            if tp.get("people_id") == opt.people:
                for sex in ("male", "female"):
                    if tp.get(sex):
                        tiers[sex][tp["tier_id"]] = tp[sex]
    sets = []
    missing = []
    for sex in ("male", "female"):
        body = "mpfb_" + sex
        kit = kit_items(body)
        kit.update({k: v for k, v in own[sex].items() if k not in kit})
        for tid in sorted(tiers[sex]):
            if not wanted(tid, match):
                continue
            o = tiers[sex][tid]
            parts = []
            for sl in SLOTS:
                gid = o.get(sl)
                if not gid:
                    continue
                it = kit.get(gid)
                if it is None or not it.get("glb"):
                    missing.append("%s.%s.%s=%s" % (sex, tid, sl, gid))
                    continue
                parts.append({"key": it["glb"][len("pieces/"):-len(".glb")], "role": "armour", "slot": it["slot"], "item": gid,
                              "hide": it.get("hide"), "hide_parts": it.get("hide_parts")})
            for mod in o.get("mods") or []:
                it = kit.get(mod)
                if it and it.get("glb"):
                    parts.append({"key": it["glb"][len("pieces/"):-len(".glb")], "role": "mod", "slot": "mods", "item": mod,
                                  "hide": it.get("hide"), "hide_parts": it.get("hide_parts")})
            sets.append({"name": "%s:%s" % (body, tid), "body": body, "parts": parts})
    with open(opt.out, "w", encoding="utf-8", newline="\n") as fh:
        json.dump({"sets": sets}, fh, indent=1)
    print("%d sets -> %s" % (len(sets), opt.out))
    for m in missing:
        print("MISSING", m, file=sys.stderr)
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
