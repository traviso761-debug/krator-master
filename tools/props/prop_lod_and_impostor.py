"""Organic O-Voxel Prop Bridge (`TRELLIS.2-4B` RTX hook + CPU Sparse-Voxel SDF fallback),
`MeshShears`/`heal_core.js` mesh healer, `xatlas` + `gltfpack` border-locked multi-LOD optimizer,
Collider-Raycast Setpiece Scatter Solver (`ProtonScatter`/`Gaea` pattern), and `8x8` Hemi-Octahedral
Albedo+Normal+Depth Impostor Baker for Krator (`godot/data/props/`, `settlements/`).
"""
import json
import math
import shutil
import struct
import subprocess
import tempfile
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

import manifold3d as m3d
import numpy as np
from PIL import Image
from skimage.measure import marching_cubes
import xatlas


def has_cuda_gpu() -> bool:
    """Detect whether an NVIDIA CUDA GPU is available (`rtx` lane RTX 5060 vs headless CPU VM)."""
    if shutil.which("nvidia-smi") is None:
        return False
    try:
        res = subprocess.run(["nvidia-smi", "-L"], capture_output=True, text=True, timeout=4)
        return res.returncode == 0 and "GPU " in res.stdout
    except Exception:
        return False


def run_trellis2_rtx_or_voxel_fallback(
    image_path: Optional[Path] = None,
    trellis_repo: Optional[Path] = None,
    voxel_res: int = 96,
) -> Dict[str, Any]:
    """Run local MIT `microsoft/TRELLIS.2` (`TRELLIS.2-4B` O-Voxel PBR) when an RTX CUDA GPU + local weights
    are available; otherwise sculpt an organic `O-Voxel` sparse SDF horned Kimr/Screamer mammoth-skull totem
    at `voxel_res^3` via Marching Cubes so downstream `heal_core.js` -> `xatlas` -> `gltfpack` LOD stages can be
    exercised deterministically on CPU VMs without paid APIs.
    """
    if image_path is not None and trellis_repo is not None and has_cuda_gpu() and (trellis_repo / "trellis2").exists():
        # Local RTX 5060 (`KRATOR_GPU_LANE=rtx`) execution hook for microsoft/TRELLIS.2 (MIT code + weights)
        with tempfile.TemporaryDirectory(prefix="krator_trellis2_") as td:
            out_glb = Path(td) / "trellis2_raw.glb"
            code = (
                "import sys; sys.path.insert(0, sys.argv[1]); "
                "from PIL import Image; import o_voxel; "
                "from trellis2.pipelines import Trellis2ImageTo3DPipeline; "
                "pipe = Trellis2ImageTo3DPipeline.from_pretrained('microsoft/TRELLIS.2-4B'); pipe.cuda(); "
                "mesh = pipe.run(Image.open(sys.argv[2]))[0]; "
                "glb = o_voxel.postprocess.to_glb(vertices=mesh.vertices, faces=mesh.faces, attr_volume=mesh.attrs, "
                "coords=mesh.coords, attr_layout=mesh.layout, voxel_size=mesh.voxel_size, aabb=[[-0.5,-0.5,-0.5],[0.5,0.5,0.5]], "
                "decimation_target=24000, texture_size=1024); "
                "glb.export(sys.argv[3])"
            )
            subprocess.run(["python3", "-c", code, str(trellis_repo), str(image_path), str(out_glb)], check=True)
            return {"mode": "trellis2_rtx_cuda", "glb_bytes": out_glb.read_bytes()}

    # CPU O-Voxel SDF Sculptor: Organic Carved Kimr / Screamer Horned Totem Skull on Weathered Plinth
    lin = np.linspace(-0.65, 0.65, voxel_res, dtype=np.float32)
    X, Y, Z = np.meshgrid(lin, np.linspace(0.0, 1.30, voxel_res, dtype=np.float32), lin, indexing="ij")

    # Smooth-min / smooth-max helpers for organic bone & horn fusion
    def smin(a: np.ndarray, b: np.ndarray, k: float = 0.065) -> np.ndarray:
        h = np.clip(0.5 + 0.5 * (b - a) / k, 0.0, 1.0)
        return b * (1.0 - h) + a * h - k * h * (1.0 - h)

    # 1. Cranium vault + elongated snout/nasal bridge + zygomatic cheek arches
    d_cranium = np.sqrt((X / 0.24) ** 2 + ((Y - 0.78) / 0.23) ** 2 + ((Z + 0.04) / 0.27) ** 2) - 1.0
    d_cranium *= 0.24
    snout_t = np.clip((0.76 - Y) / 0.42, 0.0, 1.0)
    snout_w = 0.15 * (1.0 - 0.38 * snout_t)
    d_snout = np.sqrt((X / np.maximum(snout_w, 0.05)) ** 2 + ((Y - 0.54) / 0.24) ** 2 + ((Z - 0.16) / 0.22) ** 2) - 1.0
    d_snout *= 0.18
    skull = smin(d_cranium, d_snout, 0.055)

    # 2. Twin sweeping curved mammoth/aurochs horns (`|X|` symmetric spiral sweep)
    ax = np.abs(X)
    # Parametric horn centerline sampled over 18 segments for exact smooth tubular SDF
    d_horns = np.full_like(skull, 10.0)
    for hs in np.linspace(0.0, 1.0, 18):
        hx = 0.16 + 0.36 * math.sin(hs * 1.45)
        hy = 0.84 + 0.28 * hs * hs - 0.05 * math.sin(hs * 3.14)
        hz = -0.02 + 0.26 * (hs ** 1.35)
        hr = 0.078 * (1.0 - 0.72 * hs) + 0.014
        # Annular horn growth ridges
        ridge = 0.0045 * math.sin(hs * 44.0)
        seg_d = np.sqrt((ax - hx) ** 2 + (Y - hy) ** 2 + (Z - hz) ** 2) - (hr + ridge)
        d_horns = np.minimum(d_horns, seg_d)
    skull = smin(skull, d_horns, 0.038)

    # 3. Pillar pedestal / cairn socket base (`min_y = 0.0` resting contact!)
    r_ped = np.hypot(X, Z)
    ped_prof = 0.21 + 0.05 * np.exp(-((Y - 0.05) / 0.07) ** 2) - 0.04 * np.clip(Y / 0.55, 0.0, 1.0)
    d_ped = np.maximum(r_ped - ped_prof, np.maximum(0.02 - Y, Y - 0.56))
    totem = smin(skull, d_ped, 0.045)

    # 4. Carve deep eye orbits, piriform nasal cavity, and weathered bone flutes (smooth subtraction)
    d_eye = np.sqrt(((ax - 0.115) / 0.068) ** 2 + ((Y - 0.73) / 0.064) ** 2 + ((Z - 0.21) / 0.09) ** 2) - 1.0
    d_eye *= 0.068
    d_nose = np.sqrt((X / 0.048) ** 2 + ((Y - 0.57) / 0.085) ** 2 + ((Z - 0.31) / 0.09) ** 2) - 1.0
    d_nose *= 0.052
    totem = np.maximum(totem, -d_eye)
    totem = np.maximum(totem, -d_nose)

    # Subtle deterministic 3D weathered bone grain & rune-groove relief
    grain = 0.005 * np.sin(19.0 * X + 11.0 * Y) * np.cos(17.0 * Z - 9.0 * Y)
    sdf = totem + grain

    verts_mc, faces_mc, norms_mc, _ = marching_cubes(sdf, level=0.0)
    # Map voxel grid indices `[0 .. voxel_res-1]` back to world meters with `min_y == 0.0`
    scale_xz = 1.30 / float(voxel_res - 1)
    scale_y = 1.30 / float(voxel_res - 1)
    P = np.zeros_like(verts_mc, dtype=np.float32)
    P[:, 0] = -0.65 + verts_mc[:, 0] * scale_xz
    P[:, 1] = verts_mc[:, 1] * scale_y
    P[:, 2] = -0.65 + verts_mc[:, 2] * scale_xz
    P[:, 1] -= float(P[:, 1].min())  # Exact `min_y = 0.0` resting base contract!
    T = faces_mc.astype(np.int32)  # `skimage.measure.marching_cubes` on negative-inside SDF already outputs outward CCW!

    N = np.zeros_like(P, dtype=np.float64)
    fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    for k in range(3):
        np.add.at(N, T[:, k], fn)
    nl = np.linalg.norm(N, axis=1, keepdims=True)
    N = (N / np.maximum(nl, 1e-12)).astype(np.float32)
    return {"mode": "ovoxel_sdf_cpu_fallback", "P": P, "N": N, "T": T}


def heal_mesh_with_meshshears(
    P: np.ndarray,
    T: np.ndarray,
    heal_core_js: Path = Path("/tmp/upstream_tailor/Meshtailor/heal_core.js"),
) -> Dict[str, Any]:
    """Run `MeshShears` / `MeshTailor` `heal_core.js` (`findLoops` -> `classify` -> `heal`) in Node.js
    to close stray scan/AI pinhole loops and pinch-gaps before UV parameterization.
    """
    if not heal_core_js.exists():
        return {"P": P, "T": T, "loops_found": 0, "holes_healed": 0, "added_tris": 0}

    with tempfile.TemporaryDirectory(prefix="krator_heal_") as td:
        in_json = Path(td) / "in.json"
        out_json = Path(td) / "out.json"
        in_json.write_text(
            json.dumps({
                "P": np.asarray(P, dtype=np.float32).reshape(-1).tolist(),
                "T": np.asarray(T, dtype=np.int32).reshape(-1).tolist(),
            }),
            encoding="utf-8",
        )
        js_driver = f"""
        const fs = require('fs');
        const HC = require({json.dumps(str(heal_core_js))});
        const inp = JSON.parse(fs.readFileSync({json.dumps(str(in_json))}, 'utf8'));
        const P = new Float32Array(inp.P);
        const T = new Uint32Array(inp.T);
        const found = HC.findLoops(P, T);
        const choices = HC.classify ? HC.classify(found) : found.loops.map((L, i) => ({{ loops: [i], kind: L.around < 0.35 ? 'hole' : 'opening', heal: L.around < 0.35 }}));
        const res = HC.heal(P, T, null, found, choices, {{ target: 0.022 }});
        fs.writeFileSync({json.dumps(str(out_json))}, JSON.stringify({{
          P: Array.from(res.P),
          T: Array.from(res.T),
          loops_found: found.loops.length,
          holes_healed: res.healed,
          added_tris: res.added
        }}));
        """
        subprocess.run(["node", "-e", js_driver], check=True)
        res = json.loads(out_json.read_text(encoding="utf-8"))
        return {
            "P": np.asarray(res["P"], dtype=np.float32).reshape(-1, 3),
            "T": np.asarray(res["T"], dtype=np.int32).reshape(-1, 3),
            "loops_found": int(res["loops_found"]),
            "holes_healed": int(res["holes_healed"]),
            "added_tris": int(res["added_tris"]),
        }


def write_minimal_glb(glb_path: Path, P: np.ndarray, N: np.ndarray, UV: np.ndarray, T: np.ndarray) -> int:
    """Write a minimal valid glTF 2.0 binary `.glb` for `gltfpack` optimization & simplification."""
    P_f = np.ascontiguousarray(P, dtype=np.float32)
    N_f = np.ascontiguousarray(N, dtype=np.float32)
    UV_f = np.ascontiguousarray(UV, dtype=np.float32)
    T_u = np.ascontiguousarray(T.reshape(-1), dtype=np.uint32)

    blobs = [P_f.tobytes(), N_f.tobytes(), UV_f.tobytes(), T_u.tobytes()]
    bvs, off = [], 0
    targets = [34962, 34962, 34962, 34963]
    parts = []
    for raw, tgt in zip(blobs, targets):
        pad = (-off) % 4
        parts.append(b"\0" * pad)
        off += pad
        bvs.append({"buffer": 0, "byteOffset": off, "byteLength": len(raw), "target": tgt})
        parts.append(raw)
        off += len(raw)
    binb = b"".join(parts) + b"\0" * ((-off) % 4)

    j = {
        "asset": {"version": "2.0", "generator": "Krator Prop LOD Pipeline"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"name": "prop", "mesh": 0}],
        "meshes": [{
            "name": "prop",
            "primitives": [{
                "attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2},
                "indices": 3,
            }],
        }],
        "accessors": [
            {"bufferView": 0, "componentType": 5126, "count": len(P_f), "type": "VEC3",
             "min": [float(x) for x in P_f.min(axis=0)], "max": [float(x) for x in P_f.max(axis=0)]},
            {"bufferView": 1, "componentType": 5126, "count": len(N_f), "type": "VEC3"},
            {"bufferView": 2, "componentType": 5126, "count": len(UV_f), "type": "VEC2"},
            {"bufferView": 3, "componentType": 5125, "count": len(T_u), "type": "SCALAR"},
        ],
        "bufferViews": bvs,
        "buffers": [{"byteLength": len(binb)}],
    }
    js = json.dumps(j, separators=(",", ":")).encode("utf-8")
    js += b" " * ((-len(js)) % 4)
    raw_glb = (
        struct.pack("<III", 0x46546C67, 2, 28 + len(js) + len(binb))
        + struct.pack("<II", len(js), 0x4E4F534A) + js
        + struct.pack("<II", len(binb), 0x004E4942) + binb
    )
    glb_path.write_bytes(raw_glb)
    return len(raw_glb)


def read_minimal_glb(glb_path: Path) -> Dict[str, Any]:
    """Read back `POSITION`, `NORMAL`, `TEXCOORD_0`, and `indices` from an unquantized `gltfpack -noq` `.glb`."""
    data = glb_path.read_bytes()
    jl = struct.unpack_from("<I", data, 12)[0]
    j = json.loads(data[20:20 + jl])
    b_off = 20 + jl + 8
    b = memoryview(data)[b_off:]

    def _acc(idx: int) -> np.ndarray:
        a = j["accessors"][idx]
        bv = j["bufferViews"][a["bufferView"]]
        dt = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}[a["componentType"]]
        cnt = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
        o = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        stride = bv.get("byteStride", 0)
        item_sz = np.dtype(dt).itemsize * cnt
        if stride and stride != item_sz:
            raw = np.frombuffer(b, dtype=np.uint8, count=stride * a["count"], offset=o).reshape(a["count"], stride)[:, :item_sz]
            arr = np.frombuffer(np.ascontiguousarray(raw).tobytes(), dtype=dt).reshape(a["count"], cnt)
        else:
            arr = np.frombuffer(b, dtype=dt, count=a["count"] * cnt, offset=o).reshape(a["count"], cnt)
        return arr.copy()

    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    P = _acc(at["POSITION"]).astype(np.float32)
    P[:, 1] -= float(P[:, 1].min())  # Enforce exact `min_y = 0.0` resting base after simplification!
    N = _acc(at["NORMAL"]).astype(np.float32)
    UV = _acc(at["TEXCOORD_0"]).astype(np.float32) if "TEXCOORD_0" in at else np.zeros((len(P), 2), dtype=np.float32)
    T = _acc(prim["indices"]).reshape(-1, 3).astype(np.int32)
    return {"P": P, "N": N, "UV": UV, "T": T, "glb_bytes": len(data)}


def compile_xatlas_gltfpack_lods(
    P: np.ndarray,
    N: np.ndarray,
    T: np.ndarray,
    ratios: Tuple[float, float] = (0.18, 0.05),
    gltfpack_bin: Path = Path("/tmp/proto_npm/node_modules/.bin/gltfpack"),
) -> Dict[str, Any]:
    """Run `xatlas` UV parameterization on `LOD_raw` (or a clean first-pass reduction) and emit border-locked
    `LOD0` & `LOD1` + `EXT_meshopt_compression` `.glb` size metrics via `gltfpack 1.3`.
    """
    with tempfile.TemporaryDirectory(prefix="krator_gltfpack_") as td:
        tdir = Path(td)
        raw_glb = tdir / "raw.glb"
        write_minimal_glb(raw_glb, P, N, np.zeros((len(P), 2), dtype=np.float32), T)

        # First simplify raw Marching-Cubes soup to clean LOD0 triangle target, then `xatlas` unwrap LOD0 once
        # and derive border-locked `-slb` LOD1 from the UV-unwrapped LOD0 so LOD0 & LOD1 share the EXACT SAME UV atlas!
        lod0_pre = tdir / "lod0_pre.glb"
        subprocess.run([str(gltfpack_bin), "-i", str(raw_glb), "-o", str(lod0_pre), "-si", str(ratios[0]), "-noq"], check=True)
        m0_pre = read_minimal_glb(lod0_pre)

        vmap, F_uv, UV0 = xatlas.parametrize(m0_pre["P"], m0_pre["T"])
        P0 = m0_pre["P"][vmap]
        N0 = m0_pre["N"][vmap]
        T0 = np.asarray(F_uv, dtype=np.int32)
        UV0_f = np.asarray(UV0, dtype=np.float32)

        lod0_unwrapped = tdir / "lod0_uv.glb"
        raw_uv_bytes = write_minimal_glb(lod0_unwrapped, P0, N0, UV0_f, T0)

        # Compressed meshopt LOD0 size benchmark (`gltfpack -cc`)
        lod0_comp = tdir / "lod0_meshopt.glb"
        subprocess.run([str(gltfpack_bin), "-i", str(lod0_unwrapped), "-o", str(lod0_comp), "-cc"], check=True)

        # Border-locked (`-slb`) LOD1 simplified from `lod0_uv.glb` preserving `xatlas` UV seams!
        rel_r1 = min(0.95, max(0.10, ratios[1] / max(ratios[0], 1e-4)))
        lod1_glb = tdir / "lod1_uv.glb"
        lod1_comp = tdir / "lod1_meshopt.glb"
        subprocess.run([str(gltfpack_bin), "-i", str(lod0_unwrapped), "-o", str(lod1_glb), "-si", str(rel_r1), "-slb", "-noq"], check=True)
        subprocess.run([str(gltfpack_bin), "-i", str(lod1_glb), "-o", str(lod1_comp), "-cc"], check=True)
        m1 = read_minimal_glb(lod1_glb)

        return {
            "raw_tris": int(len(T)),
            "lod0": {"P": P0, "N": N0, "UV": UV0_f, "T": T0, "uncompressed_bytes": raw_uv_bytes, "meshopt_bytes": lod0_comp.stat().st_size},
            "lod1": {**m1, "meshopt_bytes": lod1_comp.stat().st_size},
        }


def build_scattered_barter_cairn_setpiece(totem_lod0: Dict[str, Any], seed: int = 42) -> Dict[str, Any]:
    """`ProtonScatter` / `Gaea`-style deterministic collider-projected setpiece composer:
    Places the horned totem atop a stepped basalt cairn mound and raycast-drops trade crates, coopered barrels,
    standing boundary stones, and clinging barnacle/moss rock clusters onto the underlying heightfield without penetration.
    """
    rng = np.random.default_rng(seed)
    parts_out: List[Dict[str, Any]] = []

    def _add_manifold(solid: m3d.Manifold, mat_kind: str, tint: Tuple[float, float, float]) -> None:
        sn = solid.calculate_normals(50.0).to_mesh()
        vp = np.asarray(sn.vert_properties, dtype=np.float32)
        tr = np.asarray(sn.tri_verts, dtype=np.int32)
        P_m = vp[:, :3]
        N_m = vp[:, 3:6]
        nl = np.linalg.norm(N_m, axis=1, keepdims=True)
        N_m = np.where(nl > 1e-8, N_m / np.maximum(nl, 1e-8), np.array([[0.0, 1.0, 0.0]], dtype=np.float32))
        # Triplanar-friendly box UV
        UV_m = np.stack([P_m[:, 0] * 0.9 + P_m[:, 2] * 0.4, P_m[:, 1] * 1.1], axis=-1).astype(np.float32)
        parts_out.append({"P": P_m, "N": N_m, "UV": UV_m, "T": tr, "kind": mat_kind, "tint": tint})

    # 1. Stepped dry-stone cairn plinth (`2` tiered octagonal basalt slabs)
    slab0 = m3d.Manifold.cylinder(0.18, 1.18, 1.04, 9).rotate([-90.0, 0.0, 0.0])
    slab1 = m3d.Manifold.cylinder(0.16, 0.78, 0.68, 8).rotate([-90.0, 0.0, 0.0]).translate([0.0, 0.17, 0.0])
    cairn_base = slab0 + slab1
    _add_manifold(cairn_base, "stone", (0.40, 0.41, 0.43))

    def _cairn_height_at(x: float, z: float) -> float:
        r = math.hypot(x, z)
        if r <= 0.66:
            return 0.33
        if r <= 1.02:
            return 0.18 * max(0.0, min(1.0, (1.16 - r) / 0.14)) if r > 1.02 else 0.18
        return 0.0

    # 2. Central Horned Totem seated atop `y = 0.33 m`
    P_tot = totem_lod0["P"].copy()
    P_tot[:, 1] += 0.325
    parts_out.append({
        "P": P_tot,
        "N": totem_lod0["N"].copy(),
        "UV": totem_lod0["UV"].copy(),
        "T": totem_lod0["T"].copy(),
        "kind": "bone",
        "tint": (0.83, 0.77, 0.65),
    })

    # 3. Collider-projected ring of weathered basalt cairn boulders & moss cushions (`14` scattered rocks)
    occupied_xz: List[Tuple[float, float, float]] = [(0.0, 0.0, 0.34)]
    for i in range(14):
        ang = (2.0 * math.pi * i / 14.0) + float(rng.uniform(-0.14, 0.14))
        rad = float(rng.uniform(0.54, 1.08))
        px, pz = rad * math.cos(ang), rad * math.sin(ang)
        rx = float(rng.uniform(0.11, 0.21))
        ry = float(rng.uniform(0.08, 0.17))
        rz = float(rng.uniform(0.10, 0.19))
        if any(math.hypot(px - ox, pz - oz) < (max(rx, rz) + orad) * 0.78 for ox, oz, orad in occupied_xz):
            continue
        occupied_xz.append((px, pz, max(rx, rz)))
        y_ground = _cairn_height_at(px, pz)
        rock = (
            m3d.Manifold.sphere(1.0, 12)
            .scale([rx, ry, rz])
            .rotate([float(rng.uniform(-12, 12)), float(rng.uniform(0, 360)), float(rng.uniform(-12, 12))])
            .translate([px, y_ground + 0.55 * ry, pz])
        )
        is_mossy = (i % 3 == 0)
        _add_manifold(rock, "moss" if is_mossy else "stone", (0.31, 0.44, 0.25) if is_mossy else (0.46, 0.45, 0.44))

    # 4. Collider-seated Trade Cargo (2 coopered trade barrels + 2 iron-strapped spice crates resting flush on cairn steps!)
    cargo_spots = [
        ("barrel", -0.62, 0.44, 0.18, 12.0),
        ("barrel", -0.82, 0.14, 0.18, -8.0),
        ("crate", 0.68, 0.36, 0.18, 28.0),
        ("crate", 0.56, -0.48, 0.18, -19.0),
    ]
    for kind_c, cx, cz, y_base, yaw_deg in cargo_spots:
        if kind_c == "barrel":
            b_core = m3d.Manifold.cylinder(0.36, 0.145, 0.165, 16).rotate([-90.0, 0.0, 0.0])
            b_top = m3d.Manifold.cylinder(0.18, 0.165, 0.142, 16).rotate([-90.0, 0.0, 0.0]).translate([0.0, 0.18, 0.0])
            barrel = (b_core + b_top).rotate([0.0, yaw_deg, 0.0]).translate([cx, y_base, cz])
            _add_manifold(barrel, "wood", (0.52, 0.35, 0.20))
        else:
            crate = m3d.Manifold.cube([0.30, 0.26, 0.28], True)
            recess = m3d.Manifold.cube([0.23, 0.19, 0.31], True)
            frame_c = (crate - recess) + m3d.Manifold.cube([0.26, 0.22, 0.25], True)
            placed = frame_c.rotate([0.0, yaw_deg, 0.0]).translate([cx, y_base + 0.13, cz])
            _add_manifold(placed, "wood", (0.58, 0.42, 0.24))

    # Merge combined setpiece triangle soup with per-vertex RGB albedo so our Octahedral Impostor Baker can bake it!
    P_list, N_list, C_list, T_list = [], [], [], []
    v_off = 0
    for prt in parts_out:
        n_v = len(prt["P"])
        P_list.append(prt["P"])
        N_list.append(prt["N"])
        c_arr = np.tile(np.asarray(prt["tint"], dtype=np.float32)[None, :], (n_v, 1))
        # Subtle height AO gradient for crisp readable impostor & 3D shading
        ao_y = np.clip(0.62 + 0.38 * (prt["P"][:, 1:2] / 0.95), 0.55, 1.08)
        C_list.append(np.clip(c_arr * ao_y, 0.0, 1.0))
        T_list.append(prt["T"] + v_off)
        v_off += n_v

    P_merged = np.vstack(P_list).astype(np.float32)
    N_merged = np.vstack(N_list).astype(np.float32)
    C_merged = np.vstack(C_list).astype(np.float32)
    T_merged = np.vstack(T_list).astype(np.int32)
    return {
        "parts": parts_out,
        "merged": {"P": P_merged, "N": N_merged, "C": C_merged, "T": T_merged},
    }


def hemi_octa_grid_to_dir(ox: float, oy: float) -> np.ndarray:
    """Exact bijection from square `[-1, +1]^2` hemi-octahedral coordinates `(ox, oy)` to unit upper-hemisphere direction `(dx, dy, dz)` (`dy >= 0`)."""
    px = 0.5 * (ox - oy)
    pz = 0.5 * (ox + oy)
    py = max(0.0, 1.0 - abs(px) - abs(pz))
    v = np.array([px, py, pz], dtype=np.float64)
    return v / max(float(np.linalg.norm(v)), 1e-12)


def impostor_basis_for_dir(d: np.ndarray) -> Tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Orthonormal billboard basis `(right, up_billboard, fwd_to_cam)` matching runtime shader convention."""
    world_up = np.array([0.0, 1.0, 0.0], dtype=np.float64)
    r = np.cross(world_up, d)
    rl = float(np.linalg.norm(r))
    if rl < 1e-4:
        r = np.array([1.0, 0.0, 0.0], dtype=np.float64)
    else:
        r /= rl
    u = np.cross(d, r)
    u /= max(float(np.linalg.norm(u)), 1e-12)
    return r, u, d


def bake_hemi_octahedral_impostor(
    P: np.ndarray,
    N: np.ndarray,
    C_rgb: np.ndarray,
    T: np.ndarray,
    grid_n: int = 8,
    cell_px: int = 64,
) -> Dict[str, Any]:
    """Bake `grid_n x grid_n` (`8x8 = 64` views) Hemi-Octahedral Impostor Atlases (`512x512` RGBA):
    - `albedo_alpha_img`: sRGB Albedo + silhouette Alpha (`RGBA8`)
    - `normal_depth_img`: World-Space unit Normal (`XYZ * 0.5 + 0.5`) + normalized depth (`RGBA8`)
    Collapses a `10,000+`-triangle multi-part setpiece into a single 2-triangle dynamically relit billboard quad!
    """
    bmin = P.min(axis=0).astype(np.float64)
    bmax = P.max(axis=0).astype(np.float64)
    center = 0.5 * (bmin + bmax)
    radius = float(np.linalg.norm(P.astype(np.float64) - center[None, :], axis=1).max()) * 1.04

    atlas_px = grid_n * cell_px
    alb_atlas = np.zeros((atlas_px, atlas_px, 4), dtype=np.float32)
    nrm_atlas = np.zeros((atlas_px, atlas_px, 4), dtype=np.float32)
    nrm_atlas[:, :, :3] = 0.5

    P_rel = P.astype(np.float64) - center[None, :]
    N_f = N.astype(np.float64)
    C_f = C_rgb.astype(np.float32)

    # Pre-gather triangle corners once for fast 64-view orthographic software rasterization
    t0, t1, t2 = T[:, 0], T[:, 1], T[:, 2]
    N0, N1, N2 = N_f[t0], N_f[t1], N_f[t2]
    C0, C1, C2 = C_f[t0], C_f[t1], C_f[t2]
    fn_world = np.cross(P_rel[t1] - P_rel[t0], P_rel[t2] - P_rel[t0])

    for iy in range(grid_n):
        oy = (iy / float(grid_n - 1)) * 2.0 - 1.0
        for ix in range(grid_n):
            ox = (ix / float(grid_n - 1)) * 2.0 - 1.0
            d_cam = hemi_octa_grid_to_dir(ox, oy)
            r_ax, u_ax, f_ax = impostor_basis_for_dir(d_cam)

            # Backface cull triangles facing away from `d_cam`
            front = (fn_world @ f_ax) > -1e-7
            if not front.any():
                continue

            # Project vertices into cell pixel coordinates `[0 .. cell_px-1]` (row 0 = top `+u_ax`)
            vx = ((P_rel @ r_ax) / radius * 0.5 + 0.5) * (cell_px - 1)
            vy = (0.5 - (P_rel @ u_ax) / radius * 0.5) * (cell_px - 1)
            vz = (P_rel @ f_ax) / radius  # `[-1, +1]`, larger = closer to camera

            fi_idx = np.nonzero(front)[0]
            ax0, ay0, az0 = vx[t0[fi_idx]], vy[t0[fi_idx]], vz[t0[fi_idx]]
            bx1, by1, bz1 = vx[t1[fi_idx]], vy[t1[fi_idx]], vz[t1[fi_idx]]
            cx2, cy2, cz2 = vx[t2[fi_idx]], vy[t2[fi_idx]], vz[t2[fi_idx]]

            zbuf = np.full((cell_px, cell_px), -1e9, dtype=np.float64)
            cbuf = np.zeros((cell_px, cell_px, 4), dtype=np.float32)
            nbuf = np.zeros((cell_px, cell_px, 4), dtype=np.float32)
            nbuf[:, :, :3] = 0.5

            xmin_arr = np.maximum(0, np.floor(np.minimum(np.minimum(ax0, bx1), cx2)).astype(np.int32))
            xmax_arr = np.minimum(cell_px - 1, np.ceil(np.maximum(np.maximum(ax0, bx1), cx2)).astype(np.int32))
            ymin_arr = np.maximum(0, np.floor(np.minimum(np.minimum(ay0, by1), cy2)).astype(np.int32))
            ymax_arr = np.minimum(cell_px - 1, np.ceil(np.maximum(np.maximum(ay0, by1), cy2)).astype(np.int32))

            denom_arr = (by1 - cy2) * (ax0 - cx2) + (cx2 - bx1) * (ay0 - cy2)
            for k in range(len(fi_idx)):
                den = float(denom_arr[k])
                if abs(den) < 1e-8:
                    continue
                x0, x1 = int(xmin_arr[k]), int(xmax_arr[k])
                y0, y1 = int(ymin_arr[k]), int(ymax_arr[k])
                if x0 > x1 or y0 > y1:
                    continue
                inv_d = 1.0 / den
                xs = np.arange(x0, x1 + 1, dtype=np.float64)[None, :]
                ys = np.arange(y0, y1 + 1, dtype=np.float64)[:, None]
                w0 = ((by1[k] - cy2[k]) * (xs - cx2[k]) + (cx2[k] - bx1[k]) * (ys - cy2[k])) * inv_d
                w1 = ((cy2[k] - ay0[k]) * (xs - cx2[k]) + (ax0[k] - cx2[k]) * (ys - cy2[k])) * inv_d
                w2 = 1.0 - w0 - w1
                inside = (w0 >= -1e-4) & (w1 >= -1e-4) & (w2 >= -1e-4)
                if not inside.any():
                    continue
                z_pix = w0 * az0[k] + w1 * bz1[k] + w2 * cz2[k]
                sub_z = zbuf[y0:y1 + 1, x0:x1 + 1]
                win = inside & (z_pix > sub_z)
                if not win.any():
                    continue
                sub_z[win] = z_pix[win]
                tri_i = int(fi_idx[k])
                ww0, ww1, ww2 = w0[win][:, None], w1[win][:, None], w2[win][:, None]
                col = ww0 * C0[tri_i] + ww1 * C1[tri_i] + ww2 * C2[tri_i]
                nrm = ww0 * N0[tri_i] + ww1 * N1[tri_i] + ww2 * N2[tri_i]
                nl = np.linalg.norm(nrm, axis=1, keepdims=True)
                nrm = nrm / np.maximum(nl, 1e-12)

                sub_c = cbuf[y0:y1 + 1, x0:x1 + 1]
                sub_n = nbuf[y0:y1 + 1, x0:x1 + 1]
                sub_c[win, :3] = col.astype(np.float32)
                sub_c[win, 3] = 1.0
                sub_n[win, :3] = (nrm * 0.5 + 0.5).astype(np.float32)
                sub_n[win, 3] = np.clip(z_pix[win] * 0.5 + 0.5, 0.0, 1.0).astype(np.float32)

            # 1-px RGB edge dilation into transparent pixels to prevent dark bilinear fringes!
            mask = cbuf[:, :, 3] > 0.5
            if mask.any() and (~mask).any():
                for dy_d, dx_d in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    shifted_m = np.roll(np.roll(mask, dy_d, axis=0), dx_d, axis=1)
                    fill = (~mask) & shifted_m
                    if fill.any():
                        cbuf[fill, :3] = np.roll(np.roll(cbuf[:, :, :3], dy_d, axis=0), dx_d, axis=1)[fill]
                        nbuf[fill, :3] = np.roll(np.roll(nbuf[:, :, :3], dy_d, axis=0), dx_d, axis=1)[fill]

            # Tile `[iy, ix]`: store with row 0 at top of cell `(iy * cell_px)`
            r0, r1 = iy * cell_px, (iy + 1) * cell_px
            c0, c1 = ix * cell_px, (ix + 1) * cell_px
            alb_atlas[r0:r1, c0:c1] = cbuf
            nrm_atlas[r0:r1, c0:c1] = nbuf

    # Convert Albedo RGB to sRGB for PNG storage; keep Normal+Depth linear
    alb_srgb = alb_atlas.copy()
    alb_srgb[:, :, :3] = np.power(np.clip(alb_srgb[:, :, :3], 0.0, 1.0), 1.0 / 2.2)
    im_alb = Image.fromarray(np.rint(np.clip(alb_srgb, 0.0, 1.0) * 255.0).astype(np.uint8), "RGBA")
    im_nrm = Image.fromarray(np.rint(np.clip(nrm_atlas, 0.0, 1.0) * 255.0).astype(np.uint8), "RGBA")

    return {
        "albedo_alpha_img": im_alb,
        "normal_depth_img": im_nrm,
        "center": [round(float(x), 4) for x in center],
        "radius": round(radius, 4),
        "grid_n": grid_n,
        "cell_px": cell_px,
    }
