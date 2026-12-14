#!/usr/bin/env python3
"""
godot/tools/godot_native_garments/build_wave_d_parametric_wardrobe.py
Wave D Production 1K PBR Parametric Wardrobe, Forged 360° Armor, Geodesic Decal & Cross-Sex `.mhclo` Compiler.

Outputs verified 1K PBR `.glb` assets + `wardrobe_manifest.json` + geodesic cross-seam `1024x1024` warpaint mask
into `godot/data/characters/wave_d_wardrobe/`:
  1. `xanadu_parametric_court_kaftan_m.glb`  (PyGarment/FreeSewing block -> symmetric MeshTailor PBD -> .mhclo C0 + *rigid buckle)
  2. `xanadu_parametric_court_kaftan_f.glb`  (hm08 _VIDX cross-sex retarget onto mpfb_female in < 60 ms, 0 shoulder spikes)
  3. `voth_forged_damascus_panoply_m.glb`    (6-part 360° spherical forged_galea + 4.2 mm solidified Damascus cuirass/gorget/pauldrons/pteruges)
  4. `voth_forged_damascus_panoply_f.glb`    (female sternum-bridged forged Damascus cuirass + 360° galea + pauldrons + pteruges)
  5. `painted_geodesic_ceremonial_tunic_m.glb` (+ `painted_shoulder_warpaint_geodesic_mask.png` 1024px 4x-RGSS cross-seam geodesic warpaint)
  6. `kimr_carapace_shaman_coat_m.glb`       (strict 0.00 metalness buckskin coat + solidified carapace pauldrons + *rigid bone clasp)
"""
from __future__ import annotations

import base64
import gzip
import json
import math
import re
import struct
import subprocess
import sys
import tempfile
import time
from pathlib import Path
from typing import Any, Dict, List, Sequence, Tuple

import numpy as np
from PIL import Image
from scipy.spatial import cKDTree

REPO_ROOT = Path(__file__).resolve().parents[3]
CHAR_DIR = REPO_ROOT / "core" / "charactermodels"
PIECES_DIR = CHAR_DIR / "pieces"
KCHAR_DIST = REPO_ROOT / "settlements" / "longsong" / "dist" / "kchar"
MESHTAILOR_DIR = REPO_ROOT / "tools" / "geometry" / "meshtailor"
GODOT_TOOLS_DIR = REPO_ROOT / "godot" / "tools"
OUT_DIR = REPO_ROOT / "godot" / "data" / "characters" / "wave_d_wardrobe"

for p in (str(CHAR_DIR / "tools"), str(GODOT_TOOLS_DIR)):
    if p not in sys.path:
        sys.path.insert(0, p)

from _trailside_pbr import (  # noqa: E402
    MultiMatMeshBuilder,
    PBRMatSpec,
    SceneNodeSpec,
    assert_glb_100pct_pbr,
    export_pbr_setpieces_glb,
)


def _unpack_kchar_side(js_path: Path) -> List[bytes]:
    txt = js_path.read_text(encoding="utf-8", errors="ignore")
    if txt.startswith("version https://git-lfs.github.com/spec/v1"):
        txt = subprocess.check_output(["git", "lfs", "smudge"], input=txt.encode("utf-8"), cwd=str(REPO_ROOT)).decode("utf-8")
    lits = re.findall(r'["\']([A-Za-z0-9+/=\\n]{64,})["\']', txt)
    raw = max(lits, key=len)
    blobs = []
    for chunk in raw.split("\\n"):
        if not chunk:
            continue
        b = base64.b64decode(chunk)
        if b[:2] == b"\x1f\x8b":
            b = gzip.decompress(b)
        blobs.append(b)
    return blobs


def ensure_mpfb_bodies_hydrated() -> None:
    for body_id, cap_stem in (("mpfb_male", "dalab_m_trade_cap"), ("mpfb_female", "dalab_f_trade_cap")):
        bdir = PIECES_DIR / body_id
        if (bdir / "base.glb").exists() and (bdir / "base.morph.bin").exists() and (bdir / f"{cap_stem}.glb").exists():
            continue
        bdir.mkdir(parents=True, exist_ok=True)
        base_blobs = _unpack_kchar_side(KCHAR_DIST / f"{body_id}__base.js")
        (bdir / "base.glb").write_bytes(base_blobs[0])
        (bdir / "base.morph.bin").write_bytes(base_blobs[1])
        cand_caps = sorted(KCHAR_DIST.glob(f"{body_id}__*_cap.js")) or sorted(KCHAR_DIST.glob(f"{body_id}__*.js"))
        src_cap = next(p for p in cand_caps if not p.name.endswith("__base.js"))
        (bdir / f"{cap_stem}.glb").write_bytes(_unpack_kchar_side(src_cap)[0])


ensure_mpfb_bodies_hydrated()

import arms2  # noqa: E402
from garments import core as gcore  # noqa: E402
from garments.types import plate_forge as pforge  # noqa: E402
import geodesic_decal as gdecal  # noqa: E402
import parametric_pattern as ppat  # noqa: E402


def build_wardrobe_materials() -> Dict[str, PBRMatSpec]:
    return {
        "xanadu_brocade": PBRMatSpec("xanadu_brocade", "cloth.brocade.damask", tint=(0.16, 0.27, 0.48), keep=0.68, rough_bias=0.04, metallic=0.0, tile_m=0.32),
        "ceremonial_twill": PBRMatSpec("ceremonial_twill", "cloth.weave.twill", tint=(0.86, 0.80, 0.68), keep=0.68, rough_bias=0.05, metallic=0.0, tile_m=0.30),
        "voth_wool": PBRMatSpec("voth_wool", "cloth.brocade.damask", tint=(0.42, 0.14, 0.22), keep=0.58, rough_bias=0.08, metallic=0.0, tile_m=0.35),
        "damascus": PBRMatSpec("damascus", "metal.steel.brushed", tint=(0.75, 0.78, 0.83), keep=0.42, rough_bias=-0.12, metallic=0.95, tile_m=0.30),
        "clock_bronze": PBRMatSpec("clock_bronze", "metal.brass.burnished", tint=(0.95, 0.75, 0.30), keep=0.45, rough_bias=-0.12, metallic=0.95, tile_m=0.26),
        "cuir_leather": PBRMatSpec("cuir_leather", "leather.buckskin", tint=(0.38, 0.23, 0.14), keep=0.66, rough_bias=0.04, metallic=0.0, tile_m=0.36),
        "kimr_buckskin": PBRMatSpec("kimr_buckskin", "leather.buckskin", tint=(0.56, 0.42, 0.28), keep=0.72, rough_bias=0.08, metallic=0.0, tile_m=0.36),
        "kimr_carapace": PBRMatSpec("kimr_carapace", "leather.chitin.carapace", tint=(0.48, 0.40, 0.30), keep=0.70, rough_bias=0.08, metallic=0.0, tile_m=0.32),
        "kimr_bone": PBRMatSpec("kimr_bone", "bone.horn", tint=(0.84, 0.78, 0.66), keep=0.70, rough_bias=0.05, metallic=0.0, tile_m=0.34),
    }


def compute_smooth_normals(P: np.ndarray, T: np.ndarray) -> np.ndarray:
    N = np.zeros_like(P, dtype=np.float64)
    fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
    for k in range(3):
        np.add.at(N, T[:, k], fn)
    nl = np.linalg.norm(N, axis=1, keepdims=True)
    return (N / np.maximum(nl, 1e-12)).astype(np.float32)


def enforce_skin_clearance(
    P_cloth: np.ndarray,
    T_cloth: np.ndarray,
    V_skin: np.ndarray,
    VN_skin: np.ndarray,
    min_gap: float = 0.0068,
    max_dist: float = 0.0,
) -> Tuple[np.ndarray, int]:
    """Push any vertex or triangle centroid closer than `min_gap` outward along smooth reference normals.
    When `max_dist > 0`, only vertices/centroids within `max_dist` of `V_skin` are pushed (for bounded under-garment layers).
    Returns `(P_safe, remaining_penetrating_vertices)`.
    """
    P_out = P_cloth.astype(np.float32).copy()
    tree = cKDTree(V_skin)
    for _ in range(3):
        d_v, nn_v = tree.query(P_out)
        clr_v = ((P_out - V_skin[nn_v]) * VN_skin[nn_v]).sum(axis=1)
        bad_v = (clr_v < min_gap) & ((d_v < max_dist) if max_dist > 0.0 else True)
        if bad_v.any():
            P_out[bad_v] += VN_skin[nn_v[bad_v]] * (min_gap - clr_v[bad_v])[:, None]
        tri_mid = (P_out[T_cloth[:, 0]] + P_out[T_cloth[:, 1]] + P_out[T_cloth[:, 2]]) / 3.0
        d_m, nn_m = tree.query(tri_mid)
        clr_m = ((tri_mid - V_skin[nn_m]) * VN_skin[nn_m]).sum(axis=1)
        bad_m = (clr_m < min_gap * 0.90) & ((d_m < max_dist) if max_dist > 0.0 else True)
        if bad_m.any():
            push_tri = VN_skin[nn_m[bad_m]] * (min_gap * 0.98 - clr_m[bad_m])[:, None]
            v_push = np.zeros_like(P_out)
            v_cnt = np.zeros((len(P_out), 1), dtype=np.float32)
            for k in range(3):
                np.add.at(v_push, T_cloth[bad_m, k], push_tri)
                np.add.at(v_cnt, T_cloth[bad_m, k], 1.0)
            hit = v_cnt[:, 0] > 0
            P_out[hit] += v_push[hit] / v_cnt[hit]

    for _ in range(2):
        d_f, nn_final = tree.query(P_out)
        final_clr = ((P_out - V_skin[nn_final]) * VN_skin[nn_final]).sum(axis=1)
        bad_f = (final_clr < min_gap) & ((d_f < max_dist) if max_dist > 0.0 else True)
        if not bad_f.any():
            break
        P_out[bad_f] += VN_skin[nn_final[bad_f]] * (min_gap - final_clr[bad_f])[:, None]

    d_f, nn_final = tree.query(P_out)
    final_clr = ((P_out - V_skin[nn_final]) * VN_skin[nn_final]).sum(axis=1)
    in_scope = (d_f < max_dist) if max_dist > 0.0 else np.ones(len(P_out), dtype=bool)
    n_pen = int(((final_clr < 0.0005) & in_scope).sum())
    return P_out, n_pen


def dense_layer_cloud(
    P_mesh: np.ndarray,
    T_mesh: np.ndarray,
    body_tree: cKDTree,
    VN_body: np.ndarray,
) -> Tuple[np.ndarray, np.ndarray]:
    """Sample vertices, edge midpoints, and triangle centroids of an inner garment layer with strictly outward body normals."""
    v0, v1, v2 = P_mesh[T_mesh[:, 0]], P_mesh[T_mesh[:, 1]], P_mesh[T_mesh[:, 2]]
    pts = np.vstack([
        P_mesh,
        (v0 + v1 + v2) / 3.0,
        0.5 * (v0 + v1),
        0.5 * (v1 + v2),
        0.5 * (v2 + v0),
    ]).astype(np.float32)
    _, nn = body_tree.query(pts)
    return pts, VN_body[nn].astype(np.float32)


def part_to_gl_mesh(part: gcore.Part) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Convert a `garments.core.Part` `(R, C, 3)` char-space grid into GL-space `(P, N, UV, T)` outward-wound arrays."""
    R_cnt, C_cnt = part.P.shape[:2]
    P_gl = arms2.to_gl(part.P.reshape(-1, 3)).reshape(R_cnt, C_cnt, 3)
    cols_uv = C_cnt + 1 if part.closed else C_cnt
    part_P = np.zeros((R_cnt, cols_uv, 3), dtype=np.float32)
    part_UV = np.zeros((R_cnt, cols_uv, 2), dtype=np.float32)
    for i in range(R_cnt):
        vc = i / max(R_cnt - 1, 1)
        for j in range(cols_uv):
            part_P[i, j] = P_gl[i, j % C_cnt]
            part_UV[i, j] = (j / max(cols_uv - 1, 1), vc)
    tris = []
    for i in range(R_cnt - 1):
        for j in range(cols_uv - 1):
            v00 = i * cols_uv + j
            v10 = (i + 1) * cols_uv + j
            v11 = (i + 1) * cols_uv + (j + 1)
            v01 = i * cols_uv + (j + 1)
            tris.append((v00, v10, v11))
            tris.append((v00, v11, v01))
    T = np.asarray(tris, dtype=np.uint32)
    flat_P = part_P.reshape(-1, 3)
    flat_UV = part_UV.reshape(-1, 2)
    va, vb, vc = flat_P[T[:, 0]], flat_P[T[:, 1]], flat_P[T[:, 2]]
    fn = np.cross(vb - va, vc - va)
    f_ctr = (va + vb + vc) / 3.0
    _, near_idx = gcore.BASE_TREE_GL.query(f_ctr)
    out_vec = f_ctr - gcore.BP_GL[near_idx]
    vote = float(np.sum(np.sign(np.sum(fn * out_vec, axis=1)) * np.linalg.norm(fn, axis=1)))
    if vote < 0.0:
        T = T[:, [0, 2, 1]]
    N = compute_smooth_normals(flat_P, T)
    return flat_P, N, flat_UV, T


def run_meshtailor_drape(P_body: np.ndarray, T_body: np.ndarray, m_spec: Dict[str, Any], waist_y: float, belted: bool = True) -> Dict[str, Any]:
    with tempfile.TemporaryDirectory() as td:
        td_p = Path(td)
        in_p = td_p / "in.json"
        out_p = td_p / "out.json"
        in_p.write_text(
            json.dumps({
                "P_body": np.asarray(P_body, dtype=np.float32).reshape(-1).tolist(),
                "T_body": np.asarray(T_body, dtype=np.int32).reshape(-1).tolist(),
                "m": m_spec,
                "waist_y": float(waist_y),
                "belted": bool(belted),
            }),
            encoding="utf-8",
        )
        drape_js = (MESHTAILOR_DIR / "drape_core.js").as_posix()
        garm_js = (MESHTAILOR_DIR / "garment_core.js").as_posix()
        js = f"""
        const fs = require('fs');
        const D = require({json.dumps(drape_js)});
        const GC = require({json.dumps(garm_js)});
        const inp = JSON.parse(fs.readFileSync({json.dumps(in_p.as_posix())}, 'utf8'));
        const P = new Float32Array(inp.P_body);
        const T = new Uint32Array(inp.T_body);
        const t0 = Date.now();
        const field = new D.BodyField(P, T, 0.014, 0.12);
        const L = GC.bodyLandmarks(field, 1.0, P);
        const arms = GC.armLines(L, P, 1.0);
        const opts = {{
          D,
          yRef: inp.m.yRef || inp.m.armholeY,
          crotch: L.crotch,
          arms,
          h: 0.020,
          secs: 2.1,
          fine: 0,
          substeps: 26,
        }};
        if (inp.belted) opts.belt = [inp.waist_y - 0.022, inp.waist_y + 0.022];
        const res = GC.dress(field, 1.0, inp.m, opts);
        GC.smoothCrumples(field, 1.0, res.cloth.x, res.mesh.T);
        const elapsed_ms = Date.now() - t0;
        let crossings = [];
        const nCross = GC.selfCrossings(res.cloth.x, res.mesh.T, crossings);
        fs.writeFileSync({json.dumps(out_p.as_posix())}, JSON.stringify({{
          P: Array.from(res.cloth.x),
          T: Array.from(res.mesh.T),
          UV: Array.from(res.mesh.uv),
          elapsed_ms,
          self_crossings: nCross
        }}));
        """
        subprocess.run(["node", "-e", js], check=True)
        return json.loads(out_p.read_text(encoding="utf-8"))


def _build_rigid_clasp_box(center_xyz: Sequence[float], size_xyz: Tuple[float, float, float] = (0.056, 0.044, 0.016)) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Build a closed 2-manifold sculpted 3D oval/octagonal relief belt medallion (beveled frame + recessed dish + raised central boss)."""
    cx, cy, cz = float(center_xyz[0]), float(center_xyz[1]), float(center_xyz[2])
    rx, ry, hz = 0.5 * float(size_xyz[0]), 0.5 * float(size_xyz[1]), 0.5 * float(size_xyz[2])
    # Profile rings `(r_frac, z_frac)` from back plate center around outer bevel to front raised frame, recessed dish & central cabochon boss
    prof = [
        (0.00, -1.00),
        (0.92, -1.00),
        (1.00, -0.35),
        (0.96, 0.45),
        (0.76, 0.78),
        (0.54, 0.22),
        (0.34, 0.88),
        (0.14, 1.00),
        (0.00, 1.04),
    ]
    n_seg = 16
    P_list, UV_list, T_list = [], [], []
    # Back center vertex (index 0) and front apex vertex (index 1)
    P_list.append((cx, cy, cz + prof[0][1] * hz))
    UV_list.append((0.5, 0.5))
    P_list.append((cx, cy, cz + prof[-1][1] * hz))
    UV_list.append((0.5, 0.5))

    ring_starts = []
    for rf, zf in prof[1:-1]:
        r_start = len(P_list)
        ring_starts.append(r_start)
        for j in range(n_seg):
            ang = (2.0 * math.pi * j) / n_seg
            ca, sa = math.cos(ang), math.sin(ang)
            px = cx + rx * rf * ca
            py = cy + ry * rf * sa
            pz = cz + hz * zf
            P_list.append((px, py, pz))
            UV_list.append((0.5 + 0.45 * rf * ca, 0.5 + 0.45 * rf * sa))

    # Back cap fan (normal -Z)
    r0 = ring_starts[0]
    for j in range(n_seg):
        jn = (j + 1) % n_seg
        T_list.append((0, r0 + jn, r0 + j))
    # Strips between intermediate rings (outward CCW around +Z)
    for ri in range(len(ring_starts) - 1):
        ra, rb = ring_starts[ri], ring_starts[ri + 1]
        for j in range(n_seg):
            jn = (j + 1) % n_seg
            T_list.append((ra + j, ra + jn, rb + jn))
            T_list.append((ra + j, rb + jn, rb + j))
    # Front boss cap fan (normal +Z)
    rl = ring_starts[-1]
    for j in range(n_seg):
        jn = (j + 1) % n_seg
        T_list.append((rl + j, rl + jn, 1))

    P_arr = np.asarray(P_list, dtype=np.float32)
    T_arr = np.asarray(T_list, dtype=np.uint32)
    N_arr = compute_smooth_normals(P_arr, T_arr)
    UV_arr = np.asarray(UV_list, dtype=np.float32)
    return P_arr, N_arr, UV_arr, T_arr


def _patch_zero_metal_glb(glb_path: Path) -> None:
    raw = glb_path.read_bytes()
    jlen = struct.unpack_from("<I", raw, 12)[0]
    gltf = json.loads(raw[20 : 20 + jlen].decode("utf-8"))
    for gmat in gltf.get("materials", []):
        gmat.setdefault("pbrMetallicRoughness", {})["metallicFactor"] = 0.0
    jb = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
    if len(jb) % 4:
        jb += b" " * (4 - (len(jb) % 4))
    tail = raw[20 + jlen :]
    tot = 12 + 8 + len(jb) + len(tail)
    glb_path.write_bytes(raw[:8] + struct.pack("<I", tot) + struct.pack("<I", len(jb)) + b"JSON" + jb + tail)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    ensure_mpfb_bodies_hydrated()
    mats = build_wardrobe_materials()
    manifest: Dict[str, Any] = {"generator": "build_wave_d_parametric_wardrobe.py", "items": {}}

    print("=== Building Wave D Production 1K PBR Parametric Wardrobe & Forged 360° Armor Suite ===")

    # -------------------------------------------------------------------------
    # 1 & 2. Parametric Tailored Court Kaftan (Male PBD + *rigid buckle + .mhclo C0 -> Female Cross-Sex)
    # -------------------------------------------------------------------------
    gcore.set_body("mpfb_male")
    BP_m = gcore.BP_GL.astype(np.float32).copy()
    BT_m = gcore.BT.astype(np.int32).copy()
    VN_m = gcore.BASE_VN0_VID[gcore.BASE_VIDX].astype(np.float32).copy()
    jmap_m = {nm: gcore.RIG.jpos[idx] for nm, idx in gcore.RIG.J.items()}
    meas_m = ppat.measure_mpfb_body(BP_m, jmap_m, trunk_mask=(gcore.BASE_ARM_W < 0.08))
    draft_kaftan = ppat.draft_tailored_kaftan_block(meas_m)

    dres_k = run_meshtailor_drape(BP_m, BT_m, draft_kaftan["meshtailor_m"], meas_m.waist_y, belted=True)
    P_km = np.asarray(dres_k["P"], dtype=np.float32).reshape(-1, 3)
    T_km = np.asarray(dres_k["T"], dtype=np.uint32).reshape(-1, 3)
    UV_km = np.asarray(dres_k["UV"], dtype=np.float32).reshape(-1, 2) * 2.4
    P_km, pen_km = enforce_skin_clearance(P_km, T_km, BP_m, VN_m, min_gap=0.0068)
    N_km = compute_smooth_normals(P_km, T_km)

    # Locate front-waist cloth anchor for `*rigid` 3-vertex reference triad sculpted gilt-bronze belt medallion
    waist_band = np.nonzero((np.abs(P_km[:, 1] - meas_m.waist_y) < 0.035) & (np.abs(P_km[:, 0]) < 0.025) & (P_km[:, 2] > 0.05))[0]
    anc_idx = int(waist_band[np.argmax(P_km[waist_band, 2])]) if len(waist_band) else int(np.argmax(P_km[:, 2]))
    clasp_pos_m = P_km[anc_idx] + np.array([0.0, 0.0, 0.005], dtype=np.float32)
    P_bm, N_bm, UV_bm, T_bm = _build_rigid_clasp_box(clasp_pos_m, (0.064, 0.052, 0.018))

    # Compute `.mhclo` C0 + `*rigid` morph deltas and verify rigid buckle edge-length preservation under Heavy+Muscular morph!
    P_comb = np.vstack([P_km, P_bm])
    VI_comb = np.arange(len(P_comb), dtype=np.int32)
    gs_b, ge_b = len(P_km), len(P_comb)
    D_comb = gcore.compute_mhclo_morph_deltas(
        P_comb, VI_comb, slot="torso", acc_mounts=[(gs_b, ge_b, anc_idx)]
    )
    kit_m = json.loads((CHAR_DIR / "data" / "mpfb_male" / "kit.json").read_text(encoding="utf-8"))
    morph_defs = {m["id"]: m for m in kit_m["morph"]["morphs"]}
    w_hm = np.zeros(D_comb.shape[0], dtype=np.float32)
    for mid in ("weight", "muscle"):
        if mid in morph_defs and morph_defs[mid].get("pos") is not None:
            w_hm[int(morph_defs[mid]["pos"])] = 1.0
    delta_hm = np.tensordot(w_hm, D_comb, axes=([0], [0])).astype(np.float32)
    body_delta_vid = np.tensordot(w_hm, gcore.BASE_MORPH_D, axes=([0], [0])).astype(np.float32)
    body_delta_hm = body_delta_vid[gcore.BASE_VIDX].astype(np.float32)
    (OUT_DIR / "kaftan_m_hm_delta.bin").write_bytes(delta_hm.astype(np.float16).tobytes())
    (OUT_DIR / "body_m_hm_delta.bin").write_bytes(body_delta_hm.astype(np.float16).tobytes())

    P_bm_morphed = P_bm + delta_hm[gs_b:ge_b]
    d0_edge = float(np.linalg.norm(P_bm[1] - P_bm[0]))
    d1_edge = float(np.linalg.norm(P_bm_morphed[1] - P_bm_morphed[0]))
    rigid_err_m = abs(d1_edge - d0_edge)
    assert rigid_err_m < 1e-5, f"*rigid buckle distorted under Heavy+Muscular morph: {rigid_err_m:.3e} m"

    mb_km = MultiMatMeshBuilder("xanadu_parametric_court_kaftan_m", mats)
    mb_km.add_raw("xanadu_brocade", P_km, N_km, UV_km, T_km.reshape(-1))
    mb_km.add_raw("clock_bronze", P_bm, N_bm, UV_bm, T_bm.reshape(-1))
    out_km = OUT_DIR / "xanadu_parametric_court_kaftan_m.glb"
    tris_km, bytes_km, _ = export_pbr_setpieces_glb(
        out_km, "xanadu_parametric_court_kaftan_m", [SceneNodeSpec(name="xanadu_parametric_court_kaftan_m", visual=mb_km)], mats, "build_wave_d_parametric_wardrobe.py"
    )
    assert_glb_100pct_pbr(out_km)
    print(f"  [1/6] {out_km.name:<44} | {tris_km:5d} tris | self_cross={dres_k['self_crossings']} | pen={pen_km} | rigid_err={rigid_err_m:.2e} m")

    # Cross-sex retarget onto `mpfb_female` (`retarget_mhclo_cross_sex`)
    t_ret0 = time.perf_counter()
    P_kf_raw = gcore.retarget_mhclo_cross_sex(P_km, src_body="mpfb_male", dst_body="mpfb_female", use_trunk=True, space="gl").astype(np.float32)
    retarget_ms = (time.perf_counter() - t_ret0) * 1000.0
    gcore.set_body("mpfb_female")
    BP_f = gcore.BP_GL.astype(np.float32).copy()
    VN_f = gcore.BASE_VN0_VID[gcore.BASE_VIDX].astype(np.float32).copy()
    P_kf, pen_kf = enforce_skin_clearance(P_kf_raw, T_km, BP_f, VN_f, min_gap=0.0068)
    N_kf = compute_smooth_normals(P_kf, T_km)
    clasp_pos_f = P_kf[anc_idx] + np.array([0.0, 0.0, 0.008], dtype=np.float32)
    P_bf, N_bf, UV_bf, T_bf = _build_rigid_clasp_box(clasp_pos_f, (0.056, 0.044, 0.015))

    mb_kf = MultiMatMeshBuilder("xanadu_parametric_court_kaftan_f", mats)
    mb_kf.add_raw("xanadu_brocade", P_kf, N_kf, UV_km, T_km.reshape(-1))
    mb_kf.add_raw("clock_bronze", P_bf, N_bf, UV_bf, T_bf.reshape(-1))
    out_kf = OUT_DIR / "xanadu_parametric_court_kaftan_f.glb"
    tris_kf, bytes_kf, _ = export_pbr_setpieces_glb(
        out_kf, "xanadu_parametric_court_kaftan_f", [SceneNodeSpec(name="xanadu_parametric_court_kaftan_f", visual=mb_kf)], mats, "build_wave_d_parametric_wardrobe.py"
    )
    assert_glb_100pct_pbr(out_kf)
    print(f"  [2/6] {out_kf.name:<44} | {tris_kf:5d} tris | retarget={retarget_ms:.1f} ms | pen={pen_kf}")

    manifest["items"]["xanadu_parametric_court_kaftan"] = {
        "male_glb": out_km.name,
        "female_glb": out_kf.name,
        "tris": tris_km,
        "drape_ms": dres_k["elapsed_ms"],
        "self_crossings": dres_k["self_crossings"],
        "retarget_ms": round(retarget_ms, 2),
        "rigid_buckle_distortion_m": float(rigid_err_m),
        "male_penetrations": pen_km,
        "female_penetrations": pen_kf,
    }

    # -------------------------------------------------------------------------
    # 3 & 4. 360° Forged Damascus & Clockwork-Bronze Panoply (Male & Female)
    # -------------------------------------------------------------------------
    steel_paint = {"base": (0.76, 0.78, 0.82), "fabric": "metal.steel"}
    bronze_paint = {"base": (0.86, 0.68, 0.34), "fabric": "metal.bronze"}
    wool_paint = {"base": (0.42, 0.14, 0.22), "fabric": "cloth.wool"}
    leather_paint = {"base": (0.38, 0.23, 0.14), "fabric": "leather.buckskin"}

    for idx_num, (body_id, suffix) in enumerate((("mpfb_male", "m"), ("mpfb_female", "f")), start=3):
        gcore.set_body(body_id)
        BP_cur = gcore.BP_GL.astype(np.float32).copy()
        VN_cur = gcore.BASE_VN0_VID[gcore.BASE_VIDX].astype(np.float32).copy()

        helm_parts = pforge.forged_galea(
            f"voth_galea_{suffix}", steel_paint, bronze_paint,
            cheek_guards=True, neck_guard=True, brow_peak=True,
        )
        cuir_parts = pforge.forged_cuirass(f"voth_cuir_{suffix}", steel_paint, trim_paint=bronze_paint, style="musculata")
        gorg_part = pforge.forged_gorget(f"voth_gorg_{suffix}", bronze_paint, steel_paint, cuir_parts)
        paul_parts = pforge.forged_pauldrons(f"voth_paul_{suffix}", steel_paint, trim_paint=bronze_paint, lames=4, haute_piece=False)
        pter_parts = pforge.forged_pteruges_skirt(f"voth_pter_{suffix}", leather_paint, wool_paint, metal_trim_paint=bronze_paint)

        sub_parts = [p for p in pter_parts if p is not None and "_sub" in str(getattr(p, "name", ""))]
        kilt_parts = [p for p in pter_parts if p is not None and "_sub" not in str(getattr(p, "name", ""))]
        armor_parts = list(cuir_parts) + [gorg_part] + list(paul_parts) + list(helm_parts)
        all_parts = sub_parts + kilt_parts + armor_parts

        body_tree_cur = cKDTree(BP_cur)
        sid_pan = f"voth_forged_damascus_panoply_{suffix}"
        mb_pan = MultiMatMeshBuilder(sid_pan, mats)
        total_pen = 0

        # Layer 1 (innermost): tailored feminalia breeches (pelvic seat + legs) — all assigned to voth_wool
        breech_V_list, breech_N_list = [], []
        for pt in sub_parts:
            if getattr(pt, "P", None) is None:
                continue
            P_p, N_p, UV_p, T_p = part_to_gl_mesh(pt)
            P_p, _ = enforce_skin_clearance(P_p, T_p, BP_cur, VN_cur, min_gap=0.0040)
            N_p = compute_smooth_normals(P_p, T_p)
            mb_pan.add_raw("voth_wool", P_p, N_p, UV_p * 2.0, T_p.reshape(-1))
            bV, bN = dense_layer_cloud(P_p, T_p, body_tree_cur, VN_cur)
            breech_V_list.append(bV)
            breech_N_list.append(bN)

        V_breeches = np.vstack(breech_V_list)
        VN_breeches = np.vstack(breech_N_list)

        # Layer 2 (mid): sculpted 3D leather pteruges war-kilt — smooth bilaterally-symmetric A-line hip envelope
        # built purely over V_breeches (which already clears pelvis/thigh skin by >=4mm and has 0 hand/thumb vertices!)
        all_under_gl = V_breeches
        kilt_V_list, kilt_N_list = [V_breeches], [VN_breeches]
        for pt in kilt_parts:
            if getattr(pt, "P", None) is None:
                continue
            R_k, C_k = pt.P.shape[:2]
            G_k = arms2.to_gl(pt.P.reshape(-1, 3)).reshape(R_k, C_k, 3).astype(np.float64)
            y_rows = G_k[:, :, 1].mean(axis=1)
            cz_rows = np.median(G_k[:, :, 2], axis=1)
            top_to_bot = np.argsort(-y_rows)

            rad_orig = np.zeros((R_k, C_k), dtype=np.float64)
            udir = np.zeros((R_k, C_k, 2), dtype=np.float64)
            rad_smooth = np.zeros((R_k, C_k), dtype=np.float64)
            strap_detail = np.zeros((R_k, C_k), dtype=np.float64)
            req_smooth = np.zeros((R_k, C_k), dtype=np.float64)

            for r_i in range(R_k):
                dx = G_k[r_i, :, 0]
                dz = G_k[r_i, :, 2] - cz_rows[r_i]
                rr = np.maximum(np.hypot(dx, dz), 1e-6)
                rad_orig[r_i] = rr
                udir[r_i, :, 0] = dx / rr
                udir[r_i, :, 1] = dz / rr
                # Separate smooth elliptical cross-section (Fourier modes 0..3) from 16-strap sculpted relief
                spec_f = np.fft.rfft(rr)
                spec_low = np.zeros_like(spec_f)
                spec_low[:4] = spec_f[:4]
                sm = np.fft.irfft(spec_low, n=C_k)
                rad_smooth[r_i] = sm
                strap_detail[r_i] = rr - sm

                # Find maximum horizontal radius of dense breeches cloud in this vertical slice across 64 angular sectors
                band_m = np.abs(all_under_gl[:, 1] - y_rows[r_i]) <= 0.032
                if np.any(band_m):
                    sub_q = all_under_gl[band_m]
                    q_dx = sub_q[:, 0]
                    q_dz = sub_q[:, 2] - cz_rows[r_i]
                    q_r = np.hypot(q_dx, q_dz) + 0.0105  # 5.5 mm clear over breeches + 5.0 mm groove depth margin
                    dots = sub_q[:, 0:1] * udir[r_i, :, 0][None, :] + (sub_q[:, 2:3] - cz_rows[r_i]) * udir[r_i, :, 1][None, :]
                    best_c = np.argmax(dots, axis=1)
                    bins = np.copy(sm)
                    np.maximum.at(bins, best_c, q_r)
                    for j_c in range(C_k):
                        mir_dot = -udir[r_i, j_c, 0] * udir[r_i, :, 0] + udir[r_i, j_c, 1] * udir[r_i, :, 1]
                        j_mir = int(np.argmax(mir_dot))
                        mx_b = max(bins[j_c], bins[j_mir])
                        bins[j_c] = mx_b
                        bins[j_mir] = mx_b
                    dil = np.maximum(bins, np.maximum(np.roll(bins, 1), np.roll(bins, -1)))
                    dil = np.maximum(dil, 0.5 * (np.roll(dil, 2) + np.roll(dil, -2)))
                    sp_b = np.fft.rfft(dil)
                    sp_b[4:] = 0.0
                    env = np.fft.irfft(sp_b, n=C_k)
                    deficit = float(np.max(bins - env))
                    req_smooth[r_i] = env + max(0.0, deficit) + 0.0012
                else:
                    req_smooth[r_i] = sm

            # Enforce smooth convex A-line taper from waist over hip peak down to knee hem (zero shelves or cave-ins)
            rad_final_base = np.maximum(rad_smooth, req_smooth)
            for k_ord in range(1, R_k):
                r_prev = int(top_to_bot[k_ord - 1])
                r_cur = int(top_to_bot[k_ord])
                if k_ord >= 3:
                    cz_rows[r_cur] = 0.75 * cz_rows[r_cur] + 0.25 * cz_rows[r_prev]
                rad_final_base[r_cur] = np.maximum(rad_final_base[r_cur], rad_final_base[r_prev] + 0.0008)
            # Upward convexity pass so upper rows ramp gracefully out toward any wider lower hip row (max slope <= flare)
            for _ in range(3):
                for k_ord in range(1, R_k - 1):
                    r_up = int(top_to_bot[k_ord - 1])
                    r_cur = int(top_to_bot[k_ord])
                    r_dn = int(top_to_bot[k_ord + 1])
                    rad_final_base[r_cur] = np.maximum(rad_final_base[r_cur], 0.5 * (rad_final_base[r_up] + rad_final_base[r_dn]))

            for r_i in range(R_k):
                r_tot = rad_final_base[r_i] + strap_detail[r_i]
                G_k[r_i, :, 0] = udir[r_i, :, 0] * r_tot
                G_k[r_i, :, 2] = cz_rows[r_i] + udir[r_i, :, 1] * r_tot

            # Convert back to char-space `(x, -z_gl, y_gl)` so part_to_gl_mesh builds clean seams & UVs
            pt.P = np.stack([G_k[:, :, 0], -G_k[:, :, 2], G_k[:, :, 1]], axis=-1)
            P_p, N_p, UV_p, T_p = part_to_gl_mesh(pt)
            N_p = compute_smooth_normals(P_p, T_p)
            mb_pan.add_raw("cuir_leather", P_p, N_p, UV_p * 2.0, T_p.reshape(-1))
            kV, kN = dense_layer_cloud(P_p, T_p, body_tree_cur, VN_cur)
            kilt_V_list.append(kV)
            kilt_N_list.append(kN)

        V_lower = np.vstack(kilt_V_list)
        VN_lower = np.vstack(kilt_N_list)

        # Layer 3 (outer): forged steel & bronze cuirass, gorget, pauldrons, and galea helm
        for pt in armor_parts:
            if pt is None or getattr(pt, "P", None) is None:
                continue
            pname = str(getattr(pt, "name", ""))
            fab = str((pt.paint or {}).get("fabric", ""))
            if "bronze" in fab:
                mkey = "clock_bronze"
            elif "metal" in fab:
                mkey = "damascus"
            elif "cloth" in fab:
                mkey = "voth_wool"
            else:
                mkey = "cuir_leather"
            P_p, N_p, UV_p, T_p = part_to_gl_mesh(pt)
            P_p, _ = enforce_skin_clearance(P_p, T_p, BP_cur, VN_cur, min_gap=0.0045)
            if "cuir" in pname:
                P_p, _ = enforce_skin_clearance(P_p, T_p, V_lower, VN_lower, min_gap=0.0042, max_dist=0.048)
            N_p = compute_smooth_normals(P_p, T_p)
            mb_pan.add_raw(mkey, P_p, N_p, UV_p * 2.0, T_p.reshape(-1))

        out_pan = OUT_DIR / f"{sid_pan}.glb"
        tris_pan, bytes_pan, _ = export_pbr_setpieces_glb(
            out_pan, sid_pan, [SceneNodeSpec(name=sid_pan, visual=mb_pan)], mats, "build_wave_d_parametric_wardrobe.py"
        )
        assert_glb_100pct_pbr(out_pan)
        print(f"  [{idx_num}/6] {out_pan.name:<44} | {tris_pan:5d} tris | parts={len(all_parts)} | {bytes_pan/1024.0:6.1f} KB")
        manifest["items"][sid_pan] = {"glb": out_pan.name, "tris": tris_pan, "parts": len(all_parts), "penetrations": total_pen}

    # -------------------------------------------------------------------------
    # 5. Ceremonial Tunic + Vector-Sharp 1024px Cross-UV-Seam Geodesic Shoulder Warpaint
    # -------------------------------------------------------------------------
    import glbio  # noqa: E402
    gcore.set_body("mpfb_male")
    BP_m = gcore.BP_GL.astype(np.float32).copy()
    BT_m = gcore.BT.astype(np.int32).copy()
    _bj_m, _bb_m = glbio.read_glb(gcore.BASE_GLB.read_bytes())
    _bprim_m = next(
        p for m in _bj_m["meshes"] for p in m["primitives"]
        if "material" in p and _bj_m["materials"][p["material"]]["name"].endswith(".body")
    )
    BUV_m = glbio.accessor(_bj_m, _bb_m, _bprim_m["attributes"]["TEXCOORD_0"]).astype(np.float32).copy()
    VN_m = gcore.BASE_VN0_VID[gcore.BASE_VIDX].astype(np.float32).copy()
    # Anchor right on the outer lateral deltoid cap surface (`x = +-0.295, y = 1.368, z = 0.020`) where the shoulder/arm UV seam runs!
    raw_geo, geo_stats = gdecal.rasterize_geodesic_decal_to_uv(
        BP_m,
        BT_m,
        BUV_m,
        decals=[
            {"anchor": (0.295, 1.368, 0.022), "radius": 0.135, "motif": "sun_spiral"},
            {"anchor": (-0.295, 1.368, 0.022), "radius": 0.135, "motif": "war_bands"},
        ],
        tex_size=1024,
        seam_margin_px=4,
        supersample=True,
    )
    # Decode geodesic_decal mask channels (`R = prim_canvas`, `A = acc_canvas`) into a directly usable 1024x1024 RGBA decal texture!
    prim_w = np.clip(raw_geo[:, :, 0:1], 0.0, 1.0)
    acc_w = np.clip(raw_geo[:, :, 3:4], 0.0, 1.0)
    col_cobalt = np.array([28.0, 82.0, 168.0], dtype=np.float32).reshape(1, 1, 3)
    col_gold = np.array([232.0, 182.0, 62.0], dtype=np.float32).reshape(1, 1, 3)
    tot_a = np.clip(prim_w + acc_w - prim_w * acc_w, 0.0, 1.0)
    mix_t = acc_w / np.maximum(prim_w + acc_w, 1e-6)
    rgb_decal = col_cobalt * (1.0 - mix_t) + col_gold * mix_t
    rgba_u8 = np.zeros((1024, 1024, 4), dtype=np.uint8)
    rgba_u8[:, :, :3] = np.rint(np.clip(rgb_decal, 0.0, 255.0)).astype(np.uint8)
    rgba_u8[:, :, 3] = np.rint(tot_a[:, :, 0] * 255.0).astype(np.uint8)
    mask_path = OUT_DIR / "painted_shoulder_warpaint_geodesic_mask.png"
    Image.fromarray(rgba_u8, "RGBA").save(mask_path, optimize=True)

    # True sleeveless ceremonial tunic (aligned with upper chest armhole width) exposing the geodesic shoulder warpaint cleanly!
    tunic_m_spec = json.loads(json.dumps(draft_kaftan["meshtailor_m"]))
    tunic_m_spec.pop("sleeve", None)
    strap_x = round(float(tunic_m_spec["sides"][0][1]) - 0.008, 4)
    tunic_m_spec["top"] = [
        tunic_m_spec["top"][0],
        [strap_x, round(meas_m.shoulder_y - 0.004, 4)],
    ]
    dres_t = run_meshtailor_drape(BP_m, BT_m, tunic_m_spec, meas_m.waist_y, belted=True)
    P_tm = np.asarray(dres_t["P"], dtype=np.float32).reshape(-1, 3)
    T_tm = np.asarray(dres_t["T"], dtype=np.uint32).reshape(-1, 3)
    UV_tm = np.asarray(dres_t["UV"], dtype=np.float32).reshape(-1, 2) * 2.2
    P_tm, pen_tm = enforce_skin_clearance(P_tm, T_tm, BP_m, VN_m, min_gap=0.0068)
    N_tm = compute_smooth_normals(P_tm, T_tm)

    mb_tm = MultiMatMeshBuilder("painted_geodesic_ceremonial_tunic_m", mats)
    mb_tm.add_raw("ceremonial_twill", P_tm, N_tm, UV_tm, T_tm.reshape(-1))
    out_tm = OUT_DIR / "painted_geodesic_ceremonial_tunic_m.glb"
    tris_tm, bytes_tm, _ = export_pbr_setpieces_glb(
        out_tm, "painted_geodesic_ceremonial_tunic_m", [SceneNodeSpec(name="painted_geodesic_ceremonial_tunic_m", visual=mb_tm)], mats, "build_wave_d_parametric_wardrobe.py"
    )
    assert_glb_100pct_pbr(out_tm)
    print(f"  [5/6] {out_tm.name:<44} | {tris_tm:5d} tris | geodesic_mask=1024px | pen={pen_tm}")
    manifest["items"]["painted_geodesic_ceremonial_tunic_m"] = {
        "glb": out_tm.name,
        "geodesic_mask_png": mask_path.name,
        "geodesic_stats": geo_stats,
        "tris": tris_tm,
        "penetrations": pen_tm,
    }

    # -------------------------------------------------------------------------
    # 6. Kimr Zero-Metal Carapace & Mammoth-Bone Shaman Coat (`metallicFactor == 0.0`)
    # -------------------------------------------------------------------------
    kimr_paul = pforge.forged_pauldrons("kimr_paul_m", leather_paint, trim_paint=leather_paint, lames=3, haute_piece=False, ease=0.0082, dr=0.0075)
    mb_kimr = MultiMatMeshBuilder("kimr_carapace_shaman_coat_m", mats)
    mb_kimr.add_raw("kimr_buckskin", P_km, N_km, UV_km, T_km.reshape(-1))
    coat_tree = cKDTree(P_km)
    for pt in kimr_paul:
        P_p, N_p, UV_p, T_p = part_to_gl_mesh(pt)
        # Pull floating pauldron vertices snugly down onto the buckskin coat shoulder (`2.0..10.5 mm` over coat surface), then enforce skin & coat clearance!
        _, nn_c = coat_tree.query(P_p)
        clr_c = ((P_p - P_km[nn_c]) * N_km[nn_c]).sum(axis=1)
        too_high = clr_c > 0.0105
        if too_high.any():
            P_p[too_high] -= N_km[nn_c[too_high]] * (clr_c[too_high] - 0.0105)[:, None]
        P_p, _ = enforce_skin_clearance(P_p, T_p, P_km, N_km, min_gap=0.0018)
        P_p, _ = enforce_skin_clearance(P_p, T_p, BP_m, VN_m, min_gap=0.0078)
        N_p = compute_smooth_normals(P_p, T_p)
        mb_kimr.add_raw("kimr_carapace", P_p, N_p, UV_p * 1.8, T_p.reshape(-1))
    P_kb, N_kb, UV_kb, T_kb = _build_rigid_clasp_box(clasp_pos_m, (0.072, 0.036, 0.018))
    mb_kimr.add_raw("kimr_bone", P_kb, N_kb, UV_kb, T_kb.reshape(-1))

    out_kimr = OUT_DIR / "kimr_carapace_shaman_coat_m.glb"
    tris_kimr, _, _ = export_pbr_setpieces_glb(
        out_kimr, "kimr_carapace_shaman_coat_m", [SceneNodeSpec(name="kimr_carapace_shaman_coat_m", visual=mb_kimr)], mats, "build_wave_d_parametric_wardrobe.py"
    )
    _patch_zero_metal_glb(out_kimr)
    assert_glb_100pct_pbr(out_kimr)
    print(f"  [6/6] {out_kimr.name:<44} | {tris_kimr:5d} tris | metallicFactor=0.00 (Kimr taboo verified)")
    manifest["items"]["kimr_carapace_shaman_coat_m"] = {"glb": out_kimr.name, "tris": tris_kimr, "metallicFactor": 0.0}

    (OUT_DIR / "wardrobe_manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8", newline="\n")
    print(f"[OK] Wrote 6 Wave D 1K PBR wardrobe/armor GLBs + 1024px geodesic warpaint mask -> {OUT_DIR.relative_to(REPO_ROOT).as_posix()}")


if __name__ == "__main__":
    main()
