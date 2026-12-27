"""Refresh the skin's cover table in `pieces/<body>/base_godot_native.gshapes.bin` against the kit as it is now.

The skin is split into regions (make_mpfb.godot_shapes): per region its base triangles and `cover`, the indices in the
merged kit.items (kit.json, then kit_godot_native.json, merged as KCharNativeKits.merge_kit merges them) of the items
that hide it. The bin is git-ignored and built only by merge_native_overlay.py, while the kit JSONs are committed: a
merge or a culture's module that moves the native kit leaves the bin's indices pointing at other items. On 2026-12-07
89 indices had shifted, and the Bus Wizard's coat hid 516 regions of another item's (his hands among them) while his
trousers hid none.

This tool recomputes each region's cover from the current kit's hide bitsets over that region's triangles, and writes
it back with `cover_items` (per index the cover uses, that item's id). The blob (the shapes) is kept byte for byte. If a
current item hides only part of a region, the regions themselves are stale: the tool says so and writes nothing; rebuild
with merge_native_overlay.py.

The figure does not read this table any more (2026-12-24): kchar_figure.gd `_hidden_by` works out the same from each worn
item's own hide bits. A bin older than an outfit knew nothing of it, by id or by index, and hid no skin under it: the Beast
Riders' knees came through their trousers when they sat. It still takes the regions from the bin, so stale regions matter.

    python godot/tools/godot_native_garments/refresh_base_cover.py [--check] [--body mpfb_male] [--data <godot/data>]
--check reports and exits 1 when a bin is stale, writing nothing.
"""
from __future__ import annotations

import argparse
import base64
import json
import struct
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
GODOT_DIR = HERE.parents[1]


def merged_items(char_dir: Path, body: str) -> list:
    items = list(json.loads((char_dir / body / "kit.json").read_text(encoding="utf-8"))["items"])
    nat_p = char_dir / body / "kit_godot_native.json"
    if nat_p.exists():
        seen = {it.get("id", ""): i for i, it in enumerate(items)}
        for nit in json.loads(nat_p.read_text(encoding="utf-8")).get("items", []):
            nid = nit.get("id", "")
            if not nid:
                continue
            if nid in seen:
                items[seen[nid]] = nit
            else:
                seen[nid] = len(items)
                items.append(nit)
    return items


def read_gsh(path: Path):
    b = path.read_bytes()
    assert b[:4] == b"GSH1", path
    n = struct.unpack("<I", b[4:8])[0]
    return json.loads(b[8:8 + n]), b[8 + n:]


def write_gsh(path: Path, head: dict, blob: bytes) -> None:
    js = json.dumps(head, separators=(",", ":")).encode()
    js += b" " * ((-len(js)) % 4)
    # write in place (not a new file): the bin may be a hard link shared with another checkout, which wants it too
    with open(path, "r+b") as f:
        f.write(b"GSH1" + struct.pack("<I", len(js)) + js + blob)
        f.truncate()


def refresh(char_dir: Path, body: str, check: bool) -> bool:
    """True when the bin's cover agrees with the kit (or was made to)."""
    gsh = char_dir / "pieces" / body / "base_godot_native.gshapes.bin"
    if not gsh.exists():
        print(f"[{body}] no {gsh.name}: nothing to refresh")
        return True
    items = merged_items(char_dir, body)
    head, blob = read_gsh(gsh)
    regions = {}
    for mesh in head["meshes"].values():
        for sf in mesh["surfaces"]:
            if sf.get("region") is not None and "tris" in sf:
                off, cnt = sf["tris"]
                regions[int(sf["region"])] = np.frombuffer(blob, np.uint32, cnt, off).astype(np.int64)
    if not regions:
        print(f"[{body}] {gsh.name} has no skin regions")
        return True
    nreg = max(regions) + 1
    ntri = int(max(t.max() for t in regions.values())) + 1
    tri_reg = np.full(ntri, -1, np.int64)
    for r, tris in regions.items():
        tri_reg[tris] = r
    size = np.bincount(tri_reg[tri_reg >= 0], minlength=nreg)
    cover = [[] for _ in range(nreg)]
    split = []
    for i, it in enumerate(items):
        h = it.get("hide")
        if not h:
            continue
        bits = np.unpackbits(np.frombuffer(base64.b64decode(h), np.uint8), bitorder="little")
        bits = np.pad(bits, (0, max(0, ntri - len(bits))))[:ntri].astype(bool)
        rr = tri_reg[bits & (tri_reg >= 0)]
        if len(rr) == 0:
            continue
        cnt = np.bincount(rr, minlength=nreg)
        for r in np.nonzero(cnt)[0]:
            if cnt[r] == size[r]:
                cover[int(r)].append(i)
            else:
                split.append((it.get("id", ""), int(r), int(cnt[r]), int(size[r])))
    old = head.get("cover", [])
    old_ids = head.get("cover_items")
    ids = {str(i): items[i].get("id", "") for i in sorted({i for c in cover for i in c})}
    moved = sum(1 for r in range(nreg) if sorted(old[r] if r < len(old) else []) != sorted(cover[r]))
    if split:
        print(f"[{body}] STALE REGIONS: {len(split)} (item, region) pairs hide part of a region, e.g. {split[:3]}; "
              f"rebuild with merge_native_overlay.py --base-only")
        return False
    if moved == 0 and old_ids == ids:
        print(f"[{body}] cover current ({nreg} regions, {len(items)} items)")
        return True
    print(f"[{body}] cover stale: {moved} of {nreg} regions list other items" + (" (would refresh)" if check else " -> refreshed"))
    if check:
        return False
    head["cover"] = cover
    head.pop("cover_ids", None)
    head["cover_items"] = ids
    write_gsh(gsh, head, blob)
    return True


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--data", default=str(GODOT_DIR / "data"))
    ap.add_argument("--body", action="append")
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    char_dir = Path(a.data) / "characters"
    ok = True
    for body in a.body or ["mpfb_male", "mpfb_female", "mpfb_giant"]:
        ok = refresh(char_dir, body, a.check) and ok
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
