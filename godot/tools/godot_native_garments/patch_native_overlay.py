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

When a tier's builder moves from one script to another, the first script's manifest gives its pieces up and nothing else in
it has changed: name it with --drops-of. The pieces and props its previous version held and it no longer holds leave the
merged files; nothing of it is applied (it may be older than what was merged since). An outfit that still wears a piece
dropped this way stops the run before anything is written.

  python godot/tools/godot_native_garments/patch_native_overlay.py out/z_bandits_cluster2_manifest.json [...] [--base-rev HEAD]
      [--drops-of out/z_outlaw_w2_desert_xanadu_manifest.json ...]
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


def _three_way_dict(cur: Optional[Dict[str, Any]], base: Optional[Dict[str, Any]], new: Dict[str, Any], has_base: bool, prefix: str, conflicts: List[str]) -> Dict[str, Any]:
    if not has_base or not isinstance(cur, dict):
        return copy.deepcopy(new)
    out = copy.deepcopy(cur)
    b = base if isinstance(base, dict) else {}
    for fk in set(new) | set(b):
        if fk not in new:
            if fk in b and out.get(fk) == b.get(fk):
                out.pop(fk, None)
            continue
        out[fk] = _three_way(cur.get(fk), b.get(fk), new[fk], fk in b, f"{prefix}.{fk}", conflicts)
    return out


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
        if k == "tier_labels" and isinstance(new.get(k), dict):
            out[k] = _three_way_dict(cur.get(k), base.get(k), new[k], hb and k in base, f"{new['id']}.tier_labels", conflicts)
        else:
            out[k] = _three_way(cur.get(k), base.get(k), new[k], hb and k in base, f"{new['id']}.{k}", conflicts)
    outs = out.setdefault("outfits", {})
    for sex in mno.ALL_SEXES:
        o_base = (base.get("outfits") or {}).get(sex, {})
        o_new = (new.get("outfits") or {}).get(sex, {})
        if sex not in ("male", "female") and sex not in outs and not o_base and not o_new:
            continue
        o_cur = outs.setdefault(sex, {})
        for tid in set(o_new) | set(o_base):
            if tid not in o_new:
                if o_cur.get(tid) == o_base.get(tid):
                    o_cur.pop(tid, None)
                continue
            if isinstance(o_new.get(tid), dict):
                o_cur[tid] = _three_way_dict(o_cur.get(tid), o_base.get(tid), o_new[tid], hb and tid in o_base, f"{new['id']}.outfits.{sex}.{tid}", conflicts)
            else:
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
        for sex in mno.ALL_SEXES:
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


def _load_nat_kit(body: str) -> Dict[str, Any]:
    p = GCD / body / "kit_godot_native.json"
    if p.exists():
        return json.loads(p.read_text(encoding="utf-8"))
    return {"body": body, "items": [], "roles": {}}


def _manifest_path(name: str) -> Path:
    mp = Path(name)
    if not mp.is_absolute():
        mp = (Path.cwd() / mp) if (Path.cwd() / mp).exists() else (HERE / mp)
    return mp


def given_up(mp: Path, base_rev: str) -> Dict[str, set]:
    """what a manifest's previous version held and it no longer holds: garment ids by body, prop ids under the key props."""
    new = json.loads(mp.read_text(encoding="utf-8"))
    old = _git_json(base_rev, mp) or {}
    ids = lambda d, key: {it["id"] for it in d.get(key) or []}
    out = {body: ids(old, f"{sex}_items") - ids(new, f"{sex}_items") for sex, body in mno.BODY_SPECS}
    out["props"] = ids(old, "props") - ids(new, "props")
    return out


def dangling(peoples: List[Dict[str, Any]], kits: Dict[str, Dict[str, Any]], props: List[Dict[str, Any]], gone: Dict[str, set]) -> List[str]:
    """the outfits that wear or hold something in `gone` that is in no kit now"""
    out: List[str] = []
    here = {p["id"] for p in props}
    for sex, body in mno.BODY_SPECS:
        kit = {it["id"] for it in kits[body]["items"]}
        for p in peoples:
            for tid, o in ((p.get("outfits") or {}).get(sex) or {}).items():
                if not isinstance(o, dict):
                    continue
                out += [f"{p['id']} {sex} {tid} {k}: {v}" for k, v in o.items() if isinstance(v, str) and v in gone[body] and v not in kit]
                out += [f"{p['id']} {sex} {tid} hold {k}: {v}" for k, v in (o.get("hold") or {}).items() if v in gone["props"] and v not in here]
    return out


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("manifests", nargs="+")
    ap.add_argument("--drops-of", nargs="+", default=[], metavar="MANIFEST", help="manifests that only gave pieces up: these pieces leave the merged files")
    ap.add_argument("--base-rev", default="HEAD")
    ap.add_argument("--no-gshapes", action="store_true")
    opt = ap.parse_args(argv)
    peoples_doc = json.loads((GCD / "godot_native_peoples.json").read_text(encoding="utf-8"))
    peoples = peoples_doc["peoples"]
    orig_props = json.loads((GCD / "godot_native_props.json").read_text(encoding="utf-8"))["props"]
    props = copy.deepcopy(orig_props)
    kits = {b: _load_nat_kit(b) for _, b in mno.BODY_SPECS}
    base_peoples = {p["id"]: p for p in json.loads((GCD / "peoples.json").read_text(encoding="utf-8"))["peoples"] if isinstance(p, dict)}
    conflicts: List[str] = []
    gone: Dict[str, set] = {body: set() for _, body in mno.BODY_SPECS}
    gone["props"] = set()
    for mp in map(_manifest_path, opt.drops_of):
        g = given_up(mp, opt.base_rev)
        for key, ids in g.items():
            gone[key] |= ids
        for _, body in mno.BODY_SPECS:
            kits[body]["items"] = [it for it in kits[body]["items"] if it["id"] not in g[body]]
        props = [p for p in props if p["id"] not in g["props"]]
        print(f"dropped what {mp.name} gave up: " + ", ".join(f"{len(ids)} {key}" for key, ids in g.items() if ids))
    for mp in map(_manifest_path, opt.manifests):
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
                for sex in mno.ALL_SEXES:
                    for t in stale:
                        p.get("outfits", {}).get(sex, {}).pop(t, None)
            apply_tier_patches(p, pts)
        dels_by_pid: Dict[str, List[Dict[str, Any]]] = {}
        for d_spec in mno.normalize_delete_outfits(new.get("delete_outfits"), str(new.get("culture") or "")):
            dels_by_pid.setdefault(str(d_spec["people_id"]), []).append(d_spec)
        n_deleted = 0
        for pid_del, d_list in dels_by_pid.items():
            if pid_del in by_id:
                n_deleted += mno.apply_delete_outfits(peoples[by_id[pid_del]], d_list)
        for sex, body in mno.BODY_SPECS:
            new_items = [{k: v for k, v in it.items() if k != "_body"} for it in new.get(f"{sex}_items", [])]
            drop = {it["id"] for it in old.get(f"{sex}_items", [])}
            kits[body]["items"] = upsert(kits[body]["items"], new_items, drop)
        props = upsert(props, new.get("props", []), {p["id"] for p in old.get("props", [])})
        g_cnt = len(new.get("giant_items", []))
        g_msg = f" + {g_cnt}G" if g_cnt else ""
        d_msg = f", deleted_outfits={n_deleted}" if n_deleted else ""
        print(f"applied {mp.name}: people={bool(ppl)}, tier_patches={sum(len(v) for v in tps.values())}{d_msg}, "
              f"items {len(new.get('male_items', []))}M + {len(new.get('female_items', []))}F{g_msg}, props {len(new.get('props', []))}")
    if any(gone.values()):
        left = dangling(peoples, kits, props, gone)
        if left:
            print("NOTHING WRITTEN: still worn or held, though given up:\n  " + "\n  ".join(left))
            return 1
    _write(GCD / "godot_native_peoples.json", json.dumps({"peoples": peoples}, indent=1))
    if props != orig_props:
        _write(GCD / "godot_native_props.json", json.dumps({"props": props}, indent=1))
    for _, body in mno.BODY_SPECS:
        kit = kits[body]
        if body == "mpfb_giant" and not kit["items"] and not (GCD / body / "kit_godot_native.json").exists():
            continue
        if not (GCD / body / "kit_godot_native.json").exists():
            (GCD / body / "kit_godot_native.json").write_text(json.dumps(kit, separators=(",", ":")) + "\n", encoding="utf-8", newline="\n")
        else:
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
