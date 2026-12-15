#!/usr/bin/env python3
"""
godot/tools/verify_statues_suite.py

Automated verifier for the Krator 1K PBR Multi-LOD Statue Suite (godot/data/statues/).
Asserts for every primary LOD0 and LOD1 `.glb`:
  - File exists and passes `assert_glb_100pct_pbr()` (0 untextured primitives, valid PBR maps).
  - Grounded `min_y` within ±0.005 m of 0.0000 m.
  - Non-empty geometry and collider node present on every LOD0 statue.
  - Valid LOD1 simplification (LOD1 tris < LOD0 tris for high-poly statues).
"""
from __future__ import annotations

import json
import struct
import sys
from pathlib import Path

TOOLS_DIR = Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parents[1]
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from _trailside_pbr import assert_glb_100pct_pbr  # noqa: E402


def _glb_tri_count(path: Path) -> int:
    raw = path.read_bytes()
    jlen, = struct.unpack_from("<I", raw, 12)
    g = json.loads(raw[20:20 + jlen].decode("utf-8"))
    acc = g.get("accessors", [])
    tris = 0
    for m in g.get("meshes", []):
        if m.get("name", "").endswith("_col"):
            continue
        for p in m.get("primitives", []):
            if "indices" in p:
                tris += acc[p["indices"]]["count"] // 3
            else:
                tris += acc[p["attributes"]["POSITION"]]["count"] // 3
    return tris


def main() -> None:
    mpath = REPO_ROOT / "godot" / "data" / "statues" / "manifest.json"
    assert mpath.exists(), f"Missing manifest: {mpath}"
    manifest = json.loads(mpath.read_text(encoding="utf-8"))
    statues = manifest["statues"]
    assert len(statues) == 20, f"Expected 20 statues, got {len(statues)}"

    for r in statues:
        p0 = REPO_ROOT / r["glb"]
        p1 = REPO_ROOT / r["lod1"]
        assert p0.exists(), f"Missing LOD0: {p0}"
        assert p1.exists(), f"Missing LOD1: {p1}"
        assert abs(r["min_y"]) <= 0.005, f"{r['id']}: min_y={r['min_y']} not grounded"

        g0 = assert_glb_100pct_pbr(p0, require_tangent=True)
        assert_glb_100pct_pbr(p1, require_tangent=True)

        col_nodes = [n for n in g0.get("nodes", []) if "-convcolonly" in n.get("name", "").lower() or "-colonly" in n.get("name", "").lower()]
        assert col_nodes, f"{r['id']}: missing collider node"

        t0 = _glb_tri_count(p0)
        t1 = _glb_tri_count(p1)
        assert t0 > 400, f"{r['id']}: LOD0 too sparse ({t0} tris)"
        assert t1 > 100 and t1 < t0 * 0.92, f"{r['id']}: bad LOD1 tri count ({t1} vs {t0})"
        ratio = t1 / max(1, t0)
        print(f"  PASS {r['id']:32s} LOD0={t0:5d} tris -> LOD1={t1:5d} ({ratio:.2f}x)  100% PBR + collider OK")

    print(f"ALL {len(statues)} STATUES ({len(statues)*2} GLBs) VERIFIED 100% PBR + GROUNDED + LOD1 OK")


if __name__ == "__main__":
    main()
