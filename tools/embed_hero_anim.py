#!/usr/bin/env python3
"""Retarget and embed canonical Krator idle/action clips into a hero GLB (e.g. phil.glb).

Uses core/charactermodels/tools/make_pieces.py (retarget + elbow_limit + loop drift removal)
so hero rigs with Mixamo joints play any clip from donors/anims/ cleanly without runtime cost.
"""
import json
import os
import struct
import sys
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "core", "charactermodels", "tools"))
import glbio  # noqa: E402
import make_pieces as mp  # noqa: E402


def embed_clip(hero_path: str, clip_key: str = "idle_11") -> None:
    raw = open(hero_path, "rb").read()
    j, b = glbio.read_glb(raw)
    c_hero = mp.load(hero_path)

    all_specs = [(x[0], x[1], x[2], True) for x in (mp.CLIPS + mp.idle_clips())] + [
        (x[0], x[1], x[2], x[5]) for x in mp.action_clips()
    ]
    matches = [x for x in all_specs if x[2] == clip_key]
    if not matches:
        raise SystemExit(f"embed_hero_anim.py: clip '{clip_key}' not found in donors/anims")
    src_glb, src_clip, _, is_loop = matches[0]

    times, rots, hips = mp.elbow_limit(c_hero, mp.retarget(src_glb, src_clip, c_hero))
    if is_loop and len(times) > 1 and times[-1] > 0:
        drift = hips[-1] - hips[0]
        if np.linalg.norm(drift) > 0.02:
            hips = hips - np.outer(times / times[-1], drift)

    nodes = j["nodes"]
    skin_joints = j["skins"][0]["joints"]
    api = any(glbio.short(nodes[nd].get("name", "")) == "Spine02" for nd in skin_joints)
    by_canon = {mp.canon_name(glbio.short(nodes[nd].get("name", "")), api): nd for nd in skin_joints}

    j["animations"] = [a for a in j.get("animations", []) if a.get("name") != clip_key]
    binb = bytearray(b)

    def add_acc(arr: np.ndarray, atype: str, minmax: bool = False) -> int:
        while len(binb) % 4:
            binb.append(0)
        off = len(binb)
        raw_a = np.ascontiguousarray(arr, dtype=np.float32).tobytes()
        binb.extend(raw_a)
        j["bufferViews"].append({"buffer": 0, "byteOffset": off, "byteLength": len(raw_a)})
        acc = {
            "bufferView": len(j["bufferViews"]) - 1,
            "componentType": 5126,
            "count": len(arr),
            "type": atype,
        }
        if minmax:
            acc["min"] = [float(arr.min())]
            acc["max"] = [float(arr.max())]
        j["accessors"].append(acc)
        return len(j["accessors"]) - 1

    ia = add_acc(times, "SCALAR", minmax=True)
    chans, samps = [], []
    for n, q in rots.items():
        if n not in by_canon:
            continue
        samps.append({"input": ia, "output": add_acc(q, "VEC4"), "interpolation": "LINEAR"})
        chans.append({"sampler": len(samps) - 1, "target": {"node": by_canon[n], "path": "rotation"}})
    samps.append({"input": ia, "output": add_acc(hips, "VEC3"), "interpolation": "LINEAR"})
    chans.append({"sampler": len(samps) - 1, "target": {"node": by_canon["Hips"], "path": "translation"}})
    j["animations"].append({"name": clip_key, "channels": chans, "samplers": samps})

    while len(binb) % 4:
        binb.append(0)
    j["buffers"] = [{"byteLength": len(binb)}]
    js = json.dumps(j, separators=(",", ":")).encode()
    js += b" " * ((4 - len(js) % 4) % 4)
    glb = struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(binb))
    glb += struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(binb), 0x004E4942) + bytes(binb)
    with open(hero_path, "wb") as fh:
        fh.write(glb)
    print(f"Embedded '{clip_key}' into {hero_path} ({len(glb) / 1024:.1f} KB; anims={[a['name'] for a in j['animations']]})")


if __name__ == "__main__":
    target = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "godot", "data", "characters", "heroes", "phil.glb")
    clip = sys.argv[2] if len(sys.argv) > 2 else "idle_11"
    embed_clip(target, clip)
