#!/usr/bin/env python3
"""Open the ends of the made garments' long sleeves and open cuffs in the kits as they are: the skin an eye meets inside
the rim is drawn, by the rule assemble_garment gives a new piece (make_mpfb.open_cuffs), and no piece is compiled again.

An item's `hide` bits live in four places, and a merge would bring the old ones back from any that was missed:
  mpfb_<body>/kit_godot_native.json   the native overlay, and out/*_manifest.json, which it is merged from
  mpfb_<body>/kit.json                the shared kit, its twin in core/charactermodels/data, and the core cultures' manifests
Each record is worked out from its own bits and its piece's GLB: the overlay's from godot/data/characters/pieces, the
shared kit's from core/charactermodels/pieces (or, where that folder has none and the overlay has no piece of that name, the
Godot copy). The rule only takes skin out of a hide, so a second run changes nothing. An item with no GLB here keeps its
bits and is counted; an item whose builder set the hide by hand (hide_by *_custom: a replaced arm) keeps it too.

    python godot/tools/godot_native_garments/refresh_cuff_hides.py [--check] [--body mpfb_male] [--native <dir>] [--core <dir>]
    python godot/tools/godot_native_garments/merge_native_overlay.py --base-only     # then the skin's regions, every checkout
    node core/charactermodels/tests/make-golden.js && python godot/tools/sync_core.py --take core golden-mpfb    # and kchar_test's counts of hidden skin

--check writes nothing and exits 1 when a record would change. --native and --core: folders of <body>/<id>.glb and
<body>/base.glb, when the pieces are not in this checkout.
"""
from __future__ import annotations

import argparse
import json
import os
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from typing import Any, Dict, Iterator, List, Optional, Tuple

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]
CORE_CHAR_DIR = GODOT_DIR.parent / "core" / "charactermodels"
GODOT_CHAR_DIR = GODOT_DIR / "data" / "characters"
sys.path.insert(0, str(CORE_CHAR_DIR / "tools"))

BODIES = ("mpfb_male", "mpfb_female", "mpfb_giant")
STYLES = [dict(ensure_ascii=a, indent=i, separators=s) for i, s in ((1, None), (2, None), (None, (",", ":"))) for a in (True, False)]
FIELDS = ("hide", "hides", "hide_by")
Key = Tuple[str, str, str, bool]                 # the piece's GLB, its body, the bits it has now, whether it is loose (open_ends)
_BASE: Dict[str, tuple] = {}


def files() -> List[Tuple[Path, bool]]:
    """every committed file with item records, and whether they are the overlay's"""
    out = [(GODOT_CHAR_DIR / b / "kit_godot_native.json", True) for b in BODIES]
    out += [(p, True) for p in sorted((HERE / "out").glob("*_manifest.json"))]
    out += [(d / b / "kit.json", False) for d in (GODOT_CHAR_DIR, CORE_CHAR_DIR / "data") for b in BODIES]
    out += [(p, False) for p in sorted((CORE_CHAR_DIR / "tools" / "garments" / "cultures").glob("*_manifest.json"))]
    return [(p, n) for p, n in out if p.exists()]


def records(doc: Any) -> Iterator[Dict[str, Any]]:
    """the tops and gloves with hide bits, wherever a file keeps its items"""
    if isinstance(doc, dict):
        if doc.get("slot") in ("torso", "gloves") and doc.get("hide") and doc.get("glb"):
            yield doc
        else:
            for v in doc.values():
                yield from records(v)
    elif isinstance(doc, list):
        for v in doc:
            yield from records(v)


def read(path: Path) -> Tuple[Any, str]:
    text = path.read_bytes().decode("utf-8")
    return json.loads(text), text


def write(path: Path, doc: Any, before: str) -> None:
    """the file as it was written, but for the records changed: `before` is its text, whose style is kept"""
    old = json.loads(before)
    tail = "\n" if before.endswith("\n") else ""
    style = next((s for s in STYLES if json.dumps(old, **s) + tail == before), None)
    if style is None:
        raise SystemExit(f"{path}: not written by json.dumps in a style this knows; left as it is")
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(json.dumps(doc, **style) + tail, encoding="utf-8", newline="\n")
    os.replace(tmp, path)


def reopened(job: Tuple[Key, Dict[str, Any], str]) -> Tuple[Key, Optional[Dict[str, Any]]]:
    """(its key, its new hide fields: None when they stay, {} when it hides no skin any more)"""
    import make_mpfb
    import make_pieces
    key, e, base = job
    if base not in _BASE:
        _, BP, BT = make_mpfb.body_primitive(base)
        _BASE[base] = (make_pieces.load(base), BP, BT)
    rig, BP, BT = _BASE[base]
    was = make_mpfb.hidden(e, len(BT))
    now = make_mpfb.open_ends(e, rig, BP, BT, was, key[0])
    if len(now) == len(was):
        return key, None
    make_mpfb.set_hidden(e, len(BT), now)
    return key, {k: e[k] for k in FIELDS if k in e}


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--body", action="append", choices=BODIES)
    ap.add_argument("--native", type=Path, default=GODOT_CHAR_DIR / "pieces")
    ap.add_argument("--core", type=Path, default=CORE_CHAR_DIR / "pieces")
    ap.add_argument("--workers", type=int, default=min(4, os.cpu_count() or 1))
    a = ap.parse_args()
    bodies = a.body or list(BODIES)

    docs = [(p, native, *read(p)) for p, native in files()]
    overlay = {(e["glb"].split("/")[-2], e["id"]) for _, native, d, _ in docs if native for e in records(d)}

    def piece(e: Dict[str, Any], native: bool) -> Optional[Path]:
        body, name = e["glb"].split("/")[-2:]
        p = (a.native if native else a.core) / body / name
        if not p.exists() and not native and (body, e["id"]) not in overlay:
            p = a.native / body / name
        return p if p.exists() else None

    jobs: Dict[Key, tuple] = {}
    where: List[Tuple[int, Dict[str, Any], Key]] = []
    absent, count = Counter(), Counter()
    for i, (path, native, doc, _) in enumerate(docs):
        for e in records(doc):
            body = e["glb"].split("/")[-2]
            if body not in bodies or e.get("made_by") == "mpfb":
                continue
            glb = piece(e, native)
            base = next((str(d / body / "base.glb") for d in (a.native, a.core) if (d / body / "base.glb").exists()), None)
            if glb is None or base is None:
                absent[(path.name if "kit" in path.name else "manifests", body)] += 1
                continue
            loose = bool(e.get("loose") and e.get("cloth"))
            key = (str(glb), body, e["hide"], loose)
            jobs.setdefault(key, (key, {**{k: e[k] for k in ("slot", "hide", "hide_by", "made_by") if k in e}, "loose": loose, "cloth": loose}, base))
            where.append((i, e, key))
    with ProcessPoolExecutor(max_workers=max(1, a.workers)) as pool:
        new = dict(pool.map(reopened, jobs.values(), chunksize=16))

    changed = set()
    for i, e, key in where:
        if new[key] is not None:
            path, native = docs[i][0], docs[i][1]
            count[(path.name if "kit" in path.name else ("out" if native else "cultures") + " manifests", key[1], e["slot"])] += 1
            for k in FIELDS:
                if k in new[key]:
                    e[k] = new[key][k]
                else:
                    e.pop(k, None)
            changed.add(i)
    if not a.check:
        for i in sorted(changed):
            write(docs[i][0], docs[i][2], docs[i][3])
    for (name, body, slot), n in sorted(count.items()):
        print(f"  {name:<26} {body:<12} {slot:<7} {n:>5} {'would open' if a.check else 'opened'}")
    for (name, body), n in sorted(absent.items()):
        print(f"  {name:<26} {body:<12} {n:>5} have no GLB here: left as they are")
    print(f"{len(where)} records of {len(jobs)} pieces read; {sum(count.values())} in {len(changed)} files {'would change' if a.check else 'changed'}")
    if changed and not a.check:
        print("now the skin's regions: python godot/tools/godot_native_garments/merge_native_overlay.py --base-only")
        print("and kchar_test's counts: node core/charactermodels/tests/make-golden.js && python godot/tools/sync_core.py --take core golden-mpfb")
    sys.exit(1 if a.check and changed else 0)


if __name__ == "__main__":
    main()
