#!/usr/bin/env python3
"""Apply a few manifests to the merged overlay as it stands, instead of re-merging every manifest (merge_native_overlay.py).

The merged files (godot_native_peoples.json, godot_native_props.json, mpfb_*/kit_godot_native.json) carry edits no
manifest in out/ holds (styles added by hand, peoples whose manifests live elsewhere), so a full re-merge in a
checkout loses them. This applies only the manifests named, three-way: for each key of a manifest's `people` (and each
tier of its outfits), the manifest's value is taken when the merged file still holds what the manifest's previous
version (--base-rev, from git) held there, and the merged file's own value is kept when only it changed; both changed is
a conflict, reported, the merged value kept. `tier_patches` are applied as the full merge applies them (patched tiers
replaced, other positive shares rescaled, 0.0-share tiers last). Items and props: the manifest's are upserted in place,
and those its previous version had and it no longer has are removed. base_godot_native.gshapes.bin is rebuilt.

  python godot/tools/godot_native_garments/patch_native_overlay.py out/z_bandits_cluster2_manifest.json [...] [--base-rev HEAD]
"""
from __future__ import annotations

import argparse
import copy
import json
import subprocess
import sys
from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path
from typing import Any, Dict, List, Optional

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import merge_native_overlay as mno  # noqa: E402

GCD = mno.GODOT_CHAR_DIR
REPO = mno.REPO_ROOT


def _git_json(rev: str, path: Path) -> Optional[Dict[str, Any]]:
    rel = path.resolve().relative_to(REPO.resolve()).as_posix()
    r = subprocess.run(["git", "-C", str(REPO), "show", f"{rev}:{rel}"], capture_output=True)
    if r.returncode != 0:
        return None
    return json.loads(r.stdout.decode("utf-8-sig"))


def _three_way(cur: Any, base: Any, new: Any, has_base: bool, where: str, conflicts: List[str]) -> Any:
    if not has_base or cur == base:
        return copy.deepcopy(new)
    if new == base or new == cur:
        return cur
    conflicts.append(where)
    return cur


def patch_people(cur: Optional[Dict[str, Any]], base: Optional[Dict[str, Any]], new: Dict[str, Any], conflicts: List[str]) -> Dict[str, Any]:
    if cur is None:
        return copy.deepcopy(new)
    out = copy.deepcopy(cur)
    hb = base is not None
    base = base or {}
    for k in set(new) | set(base):
        if k == "outfits":
            continue
        if k not in new:
            if hb and k in base and out.get(k) == base.get(k):
                out.pop(k, None)
            continue
        out[k] = _three_way(cur.get(k), base.get(k), new[k], hb and k in base, f"{new['id']}.{k}", conflicts)
    outs = out.setdefault("outfits", {})
    for sex in ("male", "female"):
        o_cur = outs.setdefault(sex, {})
        o_base = (base.get("outfits") or {}).get(sex, {})
        o_new = (new.get("outfits") or {}).get(sex, {})
        for tid in set(o_new) | set(o_base):
            if tid not in o_new:
                if o_cur.get(tid) == o_base.get(tid):
                    o_cur.pop(tid, None)
                continue
            o_cur[tid] = _three_way(o_cur.get(tid), o_base.get(tid), o_new[tid], hb and tid in o_base, f"{new['id']}.outfits.{sex}.{tid}", conflicts)
    return out


def apply_tier_patches(ppl: Dict[str, Any], patches: List[Dict[str, Any]]) -> None:
    """merge_native_overlay.main's tier_patches step, for one people"""
    q6 = Decimal("0.000001")
    dedup = {str(pt["tier_id"]): pt for pt in patches}
    plist = list(dedup.values())
    kept = [tw for tw in ppl.get("tiers", []) if str(tw[0]) not in dedup]
    pos = [[str(tw[0]), float(tw[1])] for tw in kept if float(tw[1]) > 0.0]
    zero = [[str(tw[0]), 0.0] for tw in kept if float(tw[1]) <= 0.0]
    pos_p = [pt for pt in plist if float(pt.get("share", 0.0)) > 0.0]
    if pos_p:
        s_new = sum(float(pt["share"]) for pt in pos_p)
        assert 0.0 < s_new < 0.95, f"bad positive share sum {s_new} for {ppl['id']}"
        s_old = sum(tw[1] for tw in pos)
        k = (1.0 - s_new) / s_old if s_old > 0.0 else 0.0
        comb = [[tw[0], tw[1] * k] for tw in pos] + [[str(pt["tier_id"]), float(pt["share"])] for pt in pos_p]
        dec = [Decimal(str(tw[1])).quantize(q6, rounding=ROUND_HALF_UP) for tw in comb]
        dec[max(range(len(dec)), key=lambda i: dec[i])] += Decimal("1.000000") - sum(dec)
        pos = [[comb[i][0], float(dec[i])] for i in range(len(comb))]
    for pt in plist:
        if float(pt.get("share", 0.0)) <= 0.0:
            zero.append([str(pt["tier_id"]), 0.0])
    ppl["tiers"] = pos + zero
    labels = ppl.setdefault("tier_labels", {})
    outs = ppl.setdefault("outfits", {})
    for pt in plist:
        tid = str(pt["tier_id"])
        if pt.get("label"):
            labels[tid] = str(pt["label"])
        for sex in ("male", "female"):
            if sex in pt:
                outs.setdefault(sex, {})[tid] = pt[sex]


def _write(path: Path, text: str) -> None:
    """write as the file was: its final newline kept if it had one (some were saved by hand after a merge)"""
    had_nl = path.exists() and path.read_bytes().endswith(b"\n")
    path.write_text(text + ("\n" if had_nl else ""), encoding="utf-8", newline="\n")


def upsert(lst: List[Dict[str, Any]], new: List[Dict[str, Any]], drop: set) -> List[Dict[str, Any]]:
    idx = {it["id"]: i for i, it in enumerate(lst)}
    out = list(lst)
    for it in new:
        if it["id"] in idx:
            out[idx[it["id"]]] = it
        else:
            idx[it["id"]] = len(out)
            out.append(it)
    keep_ids = {it["id"] for it in new}
    return [it for it in out if it["id"] not in drop or it["id"] in keep_ids]


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("manifests", nargs="+")
    ap.add_argument("--base-rev", default="HEAD")
    ap.add_argument("--no-gshapes", action="store_true")
    opt = ap.parse_args(argv)
    peoples_doc = json.loads((GCD / "godot_native_peoples.json").read_text(encoding="utf-8"))
    peoples = peoples_doc["peoples"]
    props = json.loads((GCD / "godot_native_props.json").read_text(encoding="utf-8"))["props"]
    kits = {b: json.loads((GCD / b / "kit_godot_native.json").read_text(encoding="utf-8")) for b in ("mpfb_male", "mpfb_female")}
    base_peoples = {p["id"]: p for p in json.loads((GCD / "peoples.json").read_text(encoding="utf-8"))["peoples"] if isinstance(p, dict)}
    conflicts: List[str] = []
    for mp_s in opt.manifests:
        mp = Path(mp_s)
        if not mp.is_absolute():
            mp = (Path.cwd() / mp) if (Path.cwd() / mp).exists() else (HERE / mp)
        new = json.loads(mp.read_text(encoding="utf-8"))
        old = _git_json(opt.base_rev, mp) or {}
        by_id = {p["id"]: i for i, p in enumerate(peoples)}
        ppl = new.get("people")
        if isinstance(ppl, dict) and ppl.get("id"):
            pid = ppl["id"]
            cur = peoples[by_id[pid]] if pid in by_id else None
            merged = patch_people(cur, old.get("people") if isinstance(old.get("people"), dict) else None, ppl, conflicts)
            if pid in by_id:
                peoples[by_id[pid]] = merged
            else:
                peoples.append(merged)
                by_id[pid] = len(peoples) - 1
        tps: Dict[str, List[Dict[str, Any]]] = {}
        for tp in new.get("tier_patches") or []:
            tps.setdefault(str(tp["people_id"]), []).append(tp)
        gone_tiers: Dict[str, set] = {}
        for tp in old.get("tier_patches") or []:
            gone_tiers.setdefault(str(tp["people_id"]), set()).add(str(tp["tier_id"]))
        for pid, pts in tps.items():
            if pid not in by_id:
                p0 = copy.deepcopy(base_peoples[pid])
                p0["godot_native"] = True
                peoples.append(p0)
                by_id[pid] = len(peoples) - 1
            p = peoples[by_id[pid]]
            stale = gone_tiers.get(pid, set()) - {str(pt["tier_id"]) for pt in pts}
            if stale:
                p["tiers"] = [tw for tw in p["tiers"] if str(tw[0]) not in stale]
                for sex in ("male", "female"):
                    for t in stale:
                        p.get("outfits", {}).get(sex, {}).pop(t, None)
            apply_tier_patches(p, pts)
        for sex, body in (("male", "mpfb_male"), ("female", "mpfb_female")):
            new_items = [{k: v for k, v in it.items() if k != "_body"} for it in new.get(f"{sex}_items", [])]
            drop = {it["id"] for it in old.get(f"{sex}_items", [])}
            kits[body]["items"] = upsert(kits[body]["items"], new_items, drop)
        props = upsert(props, new.get("props", []), {p["id"] for p in old.get("props", [])})
        print(f"applied {mp.name}: people={bool(ppl)}, tier_patches={sum(len(v) for v in tps.values())}, "
              f"items {len(new.get('male_items', []))}M + {len(new.get('female_items', []))}F, props {len(new.get('props', []))}")
    _write(GCD / "godot_native_peoples.json", json.dumps({"peoples": peoples}, indent=1))
    _write(GCD / "godot_native_props.json", json.dumps({"props": props}, indent=1))
    for body, kit in kits.items():
        _write(GCD / body / "kit_godot_native.json", json.dumps(kit, separators=(",", ":")))
        if not opt.no_gshapes:
            core_kit = json.loads((GCD / body / "kit.json").read_text(encoding="utf-8"))
            merged_items = list(core_kit["items"])
            seen = {it["id"]: i for i, it in enumerate(merged_items)}
            for nit in kit["items"]:
                if nit["id"] in seen:
                    merged_items[seen[nit["id"]]] = nit
                else:
                    seen[nit["id"]] = len(merged_items)
                    merged_items.append(nit)
            g = mno.build_base_godot_native_gshapes(body, merged_items, len(core_kit["morph"]["targets"]))
            print(f"  [{body}] {len(kit['items'])} native items, {g.name} rebuilt")
    for c in conflicts:
        print("CONFLICT (merged value kept):", c)
    return 0


if __name__ == "__main__":
    sys.exit(main())
