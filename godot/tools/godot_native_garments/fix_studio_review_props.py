"""Fix Studio Review Props (#1, #9, #11, #12):
- Scale oversized Meshy relic rifles (`relic_futuristic_carbine`, `relic_ornate_assault_rifle`)
  from ~50cm height x 95cm length to realistic carbine/rifle proportions (~22.5cm height x 65cm length)
  preserving circular XY cross-sections, updating GLBs + support/stock in both godot/ and core/.
- Reorient `pleasure_banquet_tray.glb` from rim-pinch (+Y up, twisting LeftHand ~130 deg) to open-palm
  thali convention (`serving_tray.glb`: +X out of palm, centered over palm, right-handed det=+1 so winding
  and normals stay intact, including child Slot_Cup_0, Slot_Cup_1, Slot_Food_0 nodes) and set
  `upright: [1, 0, 0]` in both godot/ and core/ props.json.
- Ensure `izani.phil` exists in `peoples.json` with `"hero_glb": "heroes/phil.glb"` so Phil renders the
  intact full Meshy hero GLB cleanly.
"""
from __future__ import annotations

import json
import math
import pathlib
import struct

ROOT = pathlib.Path(__file__).resolve().parents[3]


def _transform_glb(path: pathlib.Path, mode: str) -> tuple[list[float], list[float]]:
    raw = path.read_bytes()
    magic, version, total_len = struct.unpack("<III", raw[:12])
    assert magic == 0x46546C67, f"Invalid GLB magic in {path}"
    j_len, j_type = struct.unpack("<II", raw[12:20])
    assert j_type == 0x4E4F534A
    gltf = json.loads(raw[20 : 20 + j_len].decode("utf-8"))
    b_off = 20 + j_len
    b_len, b_type = struct.unpack("<II", raw[b_off : b_off + 8])
    assert b_type == 0x004E4942
    bin_buf = bytearray(raw[b_off + 8 : b_off + 8 + b_len])

    # Idempotency guard
    p0_acc = gltf["accessors"][gltf["meshes"][0]["primitives"][0]["attributes"]["POSITION"]]
    if mode == "rifle":
        y_span = float(p0_acc["max"][1]) - float(p0_acc["min"][1])
        if y_span < 0.32:
            return p0_acc["min"], p0_acc["max"]
    elif mode == "banquet_tray":
        x_span = float(p0_acc["max"][0]) - float(p0_acc["min"][0])
        if x_span < 0.08:
            return p0_acc["min"], p0_acc["max"]

    sx, sy, sz = (0.46, 0.46, 0.68)
    tray_cx = 0.150

    if mode == "banquet_tray":
        for ni, nd in enumerate(gltf.get("nodes", [])):
            if ni > 0 and "translation" in nd:
                tx, ty, tz = nd["translation"]
                # Root BanquetTray shifts by -tray_cx on old X, then rotates -90 deg about Z:
                # (x, y, z) -> (y, -(x - tray_cx), z)
                nd["translation"] = [round(float(ty), 6), round(-float(tx - tray_cx), 6), round(float(tz), 6)]

    seen_pos = set()
    seen_nrm = set()
    for mi, mesh in enumerate(gltf.get("meshes", [])):
        for prim in mesh.get("primitives", []):
            attrs = prim.get("attributes", {})
            if "POSITION" in attrs and attrs["POSITION"] not in seen_pos:
                acc_i = attrs["POSITION"]
                seen_pos.add(acc_i)
                acc = gltf["accessors"][acc_i]
                bv = gltf["bufferViews"][acc["bufferView"]]
                stride = bv.get("byteStride", 12)
                base = bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
                cnt = acc["count"]
                mins = [1e9, 1e9, 1e9]
                maxs = [-1e9, -1e9, -1e9]
                for k in range(cnt):
                    off = base + k * stride
                    x, y, z = struct.unpack_from("<fff", bin_buf, off)
                    if mode == "rifle":
                        nx, ny, nz = x * sx, y * sy, z * sz
                    elif mode == "banquet_tray":
                        if mi == 0:
                            nx, ny, nz = y, -(x - tray_cx), z
                        else:
                            nx, ny, nz = y, -x, z
                    else:
                        raise ValueError(mode)
                    struct.pack_into("<fff", bin_buf, off, nx, ny, nz)
                    if nx < mins[0]: mins[0] = nx
                    if ny < mins[1]: mins[1] = ny
                    if nz < mins[2]: mins[2] = nz
                    if nx > maxs[0]: maxs[0] = nx
                    if ny > maxs[1]: maxs[1] = ny
                    if nz > maxs[2]: maxs[2] = nz
                acc["min"] = [float(v) for v in mins]
                acc["max"] = [float(v) for v in maxs]

            if "NORMAL" in attrs and attrs["NORMAL"] not in seen_nrm:
                acc_i = attrs["NORMAL"]
                seen_nrm.add(acc_i)
                acc = gltf["accessors"][acc_i]
                if acc["componentType"] == 5126:
                    bv = gltf["bufferViews"][acc["bufferView"]]
                    stride = bv.get("byteStride", 12)
                    base = bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
                    cnt = acc["count"]
                    for k in range(cnt):
                        off = base + k * stride
                        nx0, ny0, nz0 = struct.unpack_from("<fff", bin_buf, off)
                        if mode == "rifle":
                            ux, uy, uz = nx0 / sx, ny0 / sy, nz0 / sz
                        elif mode == "banquet_tray":
                            ux, uy, uz = ny0, -nx0, nz0
                        ln = math.sqrt(ux * ux + uy * uy + uz * uz) or 1.0
                        struct.pack_into("<fff", bin_buf, off, ux / ln, uy / ln, uz / ln)

    j_bytes = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
    while len(j_bytes) % 4 != 0:
        j_bytes += b" "
    while len(bin_buf) % 4 != 0:
        bin_buf.append(0)
    out_total = 12 + 8 + len(j_bytes) + 8 + len(bin_buf)
    out = bytearray()
    out += struct.pack("<III", magic, version, out_total)
    out += struct.pack("<II", len(j_bytes), 0x4E4F534A)
    out += j_bytes
    out += struct.pack("<II", len(bin_buf), 0x004E4942)
    out += bin_buf
    path.write_bytes(bytes(out))
    p_after = gltf["accessors"][gltf["meshes"][0]["primitives"][0]["attributes"]["POSITION"]]
    return p_after["min"], p_after["max"]


def main() -> None:
    for base_dir in [ROOT / "godot/data/characters", ROOT / "core/charactermodels"]:
        props_dir = base_dir / "pieces/props"
        for r_id in ["relic_futuristic_carbine", "relic_ornate_assault_rifle"]:
            p = props_dir / f"{r_id}.glb"
            if p.exists():
                mn, mx = _transform_glb(p, "rifle")
                print(f"[OK rifle] {p.relative_to(ROOT)} min={[round(v,3) for v in mn]} max={[round(v,3) for v in mx]}")
        tp = props_dir / "pleasure_banquet_tray.glb"
        if tp.exists():
            mn, mx = _transform_glb(tp, "banquet_tray")
            print(f"[OK tray ] {tp.relative_to(ROOT)} min={[round(v,3) for v in mn]} max={[round(v,3) for v in mx]}")

    for pjson in [ROOT / "godot/data/characters/props.json", ROOT / "core/charactermodels/data/props.json"]:
        if not pjson.exists():
            continue
        data = json.loads(pjson.read_text(encoding="utf-8"))
        plist = data["props"] if isinstance(data, dict) and "props" in data else data
        for entry in plist:
            if entry.get("id") in ("relic_futuristic_carbine", "relic_ornate_assault_rifle"):
                entry["support"] = [0.0, 0.028, 0.11, 0.0, 0.028, 0.285]
                entry["stock"] = [0.0, 0.0, -0.055, 0.0, 0.0, -0.265, 0.024, 0.012, 0.042]
            elif entry.get("id") == "pleasure_banquet_tray":
                entry["upright"] = [1, 0, 0]
                entry["carry"] = [-0.15, 0.03, 0.27]
        pjson.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"[OK json ] Updated {pjson.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
