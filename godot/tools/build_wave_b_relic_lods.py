#!/usr/bin/env python3
"""
godot/tools/build_wave_b_relic_lods.py
Wave B Multi-LOD Sculpted Organic Relic Builder (`kimr_carved_mammoth_totem_lod0.glb` & `_lod1.glb`).

Exercises the full permissive open-source organic prop pipeline (`tools/props/prop_lod_and_impostor.py`):
  1. `O-Voxel` sparse SDF sculptor (`run_trellis2_rtx_or_voxel_fallback`, scaled to natural cart-bed relic height `0.48 m`,
     `min_y == 0.0000`, centered XZ)
  2. `MeshShears` `heal_core.js` mesh loop/pinhole healer (`heal_mesh_with_meshshears`)
  3. `xatlas` UV parameterization + `gltfpack 1.3 -slb` border-locked `LOD0` (~1,800 tris) & `LOD1` (~520 tris) sharing
     one identical `1024x1024` 3-map PBR texture set (`albedo` + `normal` + `ORM`) sampled from `core/materials/library/bone.horn`
  4. Strict Kimr cultural taboo enforcement: `metallicFactor == 0.0` and `ORM.b == 0` everywhere (zero metal), plus all 3
     packaging sockets (`Socket_Emblem_Front`, `Socket_Seal_Top`, `Socket_Flourish_Tie` + short aliases).
"""
from __future__ import annotations

import sys
from pathlib import Path
from typing import Dict, List

import numpy as np

TOOLS_DIR = Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parents[1]
PROPS_TOOLS_DIR = REPO_ROOT / "tools" / "props"
for p in (str(TOOLS_DIR), str(PROPS_TOOLS_DIR)):
    if p not in sys.path:
        sys.path.insert(0, p)

from _trailside_pbr import (  # noqa: E402
    MultiMatMeshBuilder,
    PBRMatSpec,
    SceneNodeSpec,
    assert_glb_100pct_pbr,
    export_pbr_setpieces_glb,
)
import prop_lod_and_impostor as PLOD  # noqa: E402

OUT_DIR = REPO_ROOT / "godot" / "data" / "props" / "trade"


def _scale_relic_to_cargo_envelope(P: np.ndarray, target_h: float = 0.48) -> np.ndarray:
    p = np.asarray(P, dtype=np.float32).copy()
    bmin, bmax = p.min(axis=0), p.max(axis=0)
    h_cur = max(float(bmax[1] - bmin[1]), 1e-5)
    sc = float(target_h) / h_cur
    cx = 0.5 * float(bmin[0] + bmax[0])
    cz = 0.5 * float(bmin[2] + bmax[2])
    p[:, 0] = (p[:, 0] - cx) * sc
    p[:, 2] = (p[:, 2] - cz) * sc
    p[:, 1] = (p[:, 1] - float(bmin[1])) * sc
    # Re-center XZ exactly after scaling
    bmin2, bmax2 = p.min(axis=0), p.max(axis=0)
    p[:, 0] -= 0.5 * float(bmin2[0] + bmax2[0])
    p[:, 2] -= 0.5 * float(bmin2[2] + bmax2[2])
    p[:, 1] -= float(p[:, 1].min())
    return p


def _packaging_sockets(P: np.ndarray) -> List[SceneNodeSpec]:
    bmin, bmax = P.min(axis=0), P.max(axis=0)
    w, h, d = float(bmax[0] - bmin[0]), float(bmax[1] - bmin[1]), float(bmax[2] - bmin[2])
    emblem = (0.0, 0.36 * h, float(bmax[2]) * 0.72)
    seal = (0.0, float(bmax[1]), 0.0)
    tie = (0.28 * w, 0.24 * h, float(bmax[2]) * 0.65)
    return [
        SceneNodeSpec(name="Socket_Emblem_Front", translation=emblem),
        SceneNodeSpec(name="Socket_Emblem", translation=emblem),
        SceneNodeSpec(name="Socket_Seal_Top", translation=seal),
        SceneNodeSpec(name="Socket_Seal", translation=seal),
        SceneNodeSpec(name="Socket_Flourish_Tie", translation=tie),
        SceneNodeSpec(name="Socket_Flourish", translation=tie),
    ]


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    print("=== Building Wave B Multi-LOD Sculpted Organic Relic (Kimr Carved Mammoth Totem) ===")
    raw = PLOD.run_trellis2_rtx_or_voxel_fallback(voxel_res=92)
    healed = PLOD.heal_mesh_with_meshshears(raw["P"], raw["T"])
    P_healed = _scale_relic_to_cargo_envelope(healed["P"], target_h=0.48)

    # Recompute smooth vertex normals on healed & scaled mesh before xatlas + gltfpack border-locked LODs
    T_h = healed["T"]
    N_h = np.zeros_like(P_healed, dtype=np.float64)
    fn = np.cross(P_healed[T_h[:, 1]] - P_healed[T_h[:, 0]], P_healed[T_h[:, 2]] - P_healed[T_h[:, 0]])
    for k in range(3):
        np.add.at(N_h, T_h[:, k], fn)
    N_h = (N_h / np.maximum(np.linalg.norm(N_h, axis=1, keepdims=True), 1e-12)).astype(np.float32)

    # Ratios chosen so LOD0 lands strictly inside [160, 2400] (~1,750 tris) and border-locked LOD1 lands ~520 tris
    r0 = min(0.40, 1750.0 / max(len(T_h), 1))
    r1 = min(0.15, 520.0 / max(len(T_h), 1))
    lods = PLOD.compile_xatlas_gltfpack_lods(P_healed, N_h, T_h, ratios=(r0, r1))

    # Strict Kimr zero-metal bone/horn PBR specification (`metallic=0.0`)
    mats: Dict[str, PBRMatSpec] = {
        "kimr_bone": PBRMatSpec(
            "kimr_bone",
            "bone.horn",
            tint=(0.82, 0.75, 0.62),
            keep=0.66,
            rough_bias=0.06,
            metallic=0.0,
            tile_m=0.35,
            out_res=1024,
            wrap_repeat=False,
        )
    }

    for lod_key, suffix in (("lod0", "lod0"), ("lod1", "lod1")):
        m = lods[lod_key]
        P_l = _scale_relic_to_cargo_envelope(m["P"], target_h=0.48)
        N_l = np.asarray(m["N"], dtype=np.float32)
        UV_l = np.clip(np.asarray(m["UV"], dtype=np.float32), 0.0, 1.0)
        T_l = np.asarray(m["T"], dtype=np.uint32).reshape(-1)

        sid = f"kimr_carved_mammoth_totem_{suffix}"
        mb = MultiMatMeshBuilder(sid, mats)
        mb.add_raw("kimr_bone", P_l, N_l, UV_l, T_l)
        root = SceneNodeSpec(name=sid, visual=mb, children=_packaging_sockets(P_l))
        out_p = OUT_DIR / f"{sid}.glb"
        tris, nbytes, stats = export_pbr_setpieces_glb(out_p, sid, [root], mats, "build_wave_b_relic_lods.py")
        # Enforce explicit metallicFactor=0.0 in glTF JSON alongside ORM.b=0 for Kimr zero-metal taboo
        raw_glb = out_p.read_bytes()
        jlen = int.from_bytes(raw_glb[12:16], "little")
        gltf_j = __import__("json").loads(raw_glb[20 : 20 + jlen].decode("utf-8"))
        for gmat in gltf_j.get("materials", []):
            gmat.setdefault("pbrMetallicRoughness", {})["metallicFactor"] = 0.0
        jb = __import__("json").dumps(gltf_j, separators=(",", ":")).encode("utf-8")
        if len(jb) % 4:
            jb += b" " * (4 - (len(jb) % 4))
        bin_tail = raw_glb[20 + jlen :]
        total_len = 12 + 8 + len(jb) + len(bin_tail)
        out_p.write_bytes(
            raw_glb[:8]
            + total_len.to_bytes(4, "little")
            + len(jb).to_bytes(4, "little")
            + b"JSON"
            + jb
            + bin_tail
        )
        nbytes = out_p.stat().st_size
        _, _, bmin, bmax = stats[0]
        span = bmax - bmin
        assert 160 <= tris <= 2400, f"{sid}: tris={tris} outside [160, 2400]"
        assert abs(float(bmin[1])) <= 1e-4, f"{sid}: min_y={bmin[1]}"
        assert_glb_100pct_pbr(out_p)
        print(
            f"  [OK] {out_p.relative_to(REPO_ROOT).as_posix():<54} | {tris:5d} tris | "
            f"{span[0]:.3f}x{span[2]:.3f}x{span[1]:.3f} m | meshopt={m['meshopt_bytes']/1024.0:5.1f} KB | "
            f"glb={nbytes/1024.0:6.1f} KB | loops_healed={healed['holes_healed']}"
        )


if __name__ == "__main__":
    main()
